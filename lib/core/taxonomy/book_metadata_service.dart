import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../database/dao/book_classification_dao.dart';
import '../database/dao/book_dao.dart';
import '../database/dao/book_source_dao.dart';
import '../di/injection.dart';
import '../diagnostics/app_log_service.dart';
import '../local_book/local_book_service.dart';
import '../local_book/txt_parser.dart';
import '../models/book/book.dart';
import '../models/book/book_classification.dart';
import '../source/book_source_service.dart';
import '../utils/string_utils.dart';
import '../utils/word_count.dart';
import 'ai_book_classification.dart';
import 'book_classification_settings.dart';
import 'book_classifier.dart';
import 'book_taxonomy.dart';

/// 背景補全的結果：有寫回任何欄位或分類就回 true，呼叫端據此重讀書架。
typedef EnrichmentResult = ({
  bool changed,
  int metadataFetched,
  int classified,
  int aiClassified,
});

/// 本地/書源書的書架元資料補全、規則分類、AI 分類與手動覆寫。
///
/// 書架開啟時由 provider 呼叫 [enrichShelfBooks]：限量、限制並行、每本有
/// 逾時，並用 `metadataEnrichedAt` 做冷卻快取；網路補全在背景跑，不阻塞
/// 首屏。任何一步失敗只記 log，不影響書架。
class BookMetadataService {
  BookMetadataService({
    BookClassificationDao? classificationDao,
    BookDao? bookDao,
    BookSourceDao? sourceDao,
    BookSourceService? sourceService,
    Future<BookTaxonomy> Function()? taxonomyLoader,
    this.aiClassifier,
    BookClassificationSettings? settings,
    DateTime Function()? clock,
  }) : _classificationDaoOverride = classificationDao,
       _bookDaoOverride = bookDao,
       _sourceDaoOverride = sourceDao,
       _sourceService = sourceService ?? BookSourceService(),
       _taxonomyLoader = taxonomyLoader ?? BookTaxonomy.load,
       _settings = settings ?? BookClassificationSettings(),
       _clock = clock ?? DateTime.now;

  final BookClassificationDao? _classificationDaoOverride;
  final BookDao? _bookDaoOverride;
  final BookSourceDao? _sourceDaoOverride;
  final BookSourceService _sourceService;
  final Future<BookTaxonomy> Function() _taxonomyLoader;
  final DefaultAiBookClassifier? aiClassifier;
  final BookClassificationSettings _settings;
  final DateTime Function() _clock;

  /// 背景補全的冷卻時間：同一本書七天內不重複打書源。
  static const Duration metadataTtl = Duration(days: 7);
  static const int defaultEnrichLimit = 6;
  static const int defaultConcurrency = 2;
  static const Duration defaultFetchTimeout = Duration(seconds: 8);
  static const int maxLocalCountBytes = 40 * 1024 * 1024;

  BookClassificationDao? get _classificationDao {
    if (_classificationDaoOverride != null) return _classificationDaoOverride;
    return getIt.isRegistered<BookClassificationDao>()
        ? getIt<BookClassificationDao>()
        : null;
  }

  BookDao? get _bookDao {
    if (_bookDaoOverride != null) return _bookDaoOverride;
    return getIt.isRegistered<BookDao>() ? getIt<BookDao>() : null;
  }

  BookSourceDao? get _sourceDao {
    if (_sourceDaoOverride != null) return _sourceDaoOverride;
    return getIt.isRegistered<BookSourceDao>() ? getIt<BookSourceDao>() : null;
  }

  BookTaxonomy? _taxonomyValue;

  /// 快取已解碼的分類表值，不跨 zone 共用未完成的 Future（測試的假時鐘
  /// 各家不同，共用的 Future 會讓下一個測試等不到）。
  Future<BookTaxonomy> taxonomy() async {
    final cached = _taxonomyValue;
    if (cached != null) return cached;
    try {
      return _taxonomyValue = await _taxonomyLoader();
    } catch (error) {
      AppLog.w('載入書籍分類表失敗，分類停用：$error');
      return _taxonomyValue = BookTaxonomy.empty();
    }
  }

  Future<Map<String, BookClassification>> loadClassifications() async {
    final dao = _classificationDao;
    if (dao == null) return const {};
    try {
      return {for (final item in await dao.getAll()) item.bookKey: item};
    } catch (error) {
      AppLog.w('讀取書籍分類失敗：$error');
      return const {};
    }
  }

  Future<BookClassification?> getClassification(Book book) async {
    final dao = _classificationDao;
    if (dao == null) return null;
    try {
      return await dao.getByKey(book.bookKey);
    } catch (error) {
      AppLog.w('讀取書籍分類失敗：$error');
      return null;
    }
  }

  /// 規則/元資料分類並存檔。回傳存檔後的分類（被既有鎖定或更高優先
  /// 來源擋下時回傳既有資料）。
  Future<BookClassification?> classifyAndSave(
    Book book, {
    List<String> subjects = const [],
    String? fileName,
    bool force = false,
  }) async {
    final taxonomy = await this.taxonomy();
    if (taxonomy.categories.isEmpty) return getClassification(book);
    final result = classifyBookByRules(
      book: book,
      taxonomy: taxonomy,
      metadataSubjects: subjects,
      fileName: fileName,
    );
    if (result.isEmpty) return getClassification(book);
    final dao = _classificationDao;
    if (dao == null) return null;
    try {
      final existing = await dao.getByKey(book.bookKey);
      final incomingVersion = taxonomy.version;
      final sameVersion = existing?.taxonomyVersion == incomingVersion;
      if (!force && existing != null && sameVersion) {
        if (!classificationAcceptsAutomaticWrite(
          existing,
          incoming: result.source,
        )) {
          return existing;
        }
      }
      if (!classificationAcceptsAutomaticWrite(
        existing,
        incoming: result.source,
      )) {
        return existing;
      }
      final saved = BookClassification(
        bookKey: book.bookKey,
        categoryId: result.categoryId,
        tags: result.tags,
        source: result.source,
        confidence: result.confidence,
        locked: false,
        taxonomyVersion: taxonomy.version,
        updatedAt: _clock().millisecondsSinceEpoch,
      );
      await dao.upsert(saved);
      return saved;
    } catch (error) {
      AppLog.w('儲存規則分類失敗：$error');
      return null;
    }
  }

  /// 本地書匯入完成、拿到指紋後呼叫：分類並補上字數。
  Future<void> classifyLocalBook(
    Book book, {
    List<String> subjects = const [],
  }) async {
    await classifyAndSave(book, subjects: subjects);
  }

  /// 使用者手動改分類（詳情頁）：來源記 user 並鎖定，自動/AI/PC 都不覆蓋。
  Future<BookClassification?> saveUserClassification(
    Book book, {
    String? categoryId,
    List<String> tags = const [],
    bool locked = true,
  }) async {
    final dao = _classificationDao;
    if (dao == null) return null;
    final taxonomy = await this.taxonomy();
    final saved = BookClassification(
      bookKey: book.bookKey,
      categoryId: categoryId,
      tags: List.unmodifiable(tags),
      source: ClassificationSource.user,
      confidence: null,
      locked: locked,
      taxonomyVersion: taxonomy.version,
      updatedAt: _clock().millisecondsSinceEpoch,
    );
    try {
      await dao.upsert(saved);
      return saved;
    } catch (error) {
      AppLog.w('儲存使用者分類失敗：$error');
      return null;
    }
  }

  /// PC 上傳／未來服務寫入的分類：source=pc，優先於 rule/ai，但不覆蓋
  /// 使用者鎖定；沒有鎖定時可寫入。
  Future<BookClassification?> savePcClassification({
    required String bookKey,
    String? categoryId,
    List<String> tags = const [],
    double? confidence,
    int? taxonomyVersion,
  }) async {
    final dao = _classificationDao;
    if (dao == null) return null;
    try {
      final existing = await dao.getByKey(bookKey);
      if (existing != null &&
          (existing.locked || existing.source == ClassificationSource.user)) {
        return existing;
      }
      final saved = BookClassification(
        bookKey: bookKey,
        categoryId: categoryId,
        tags: List.unmodifiable(tags),
        source: ClassificationSource.pc,
        confidence: confidence,
        locked: false,
        taxonomyVersion: taxonomyVersion ?? (await taxonomy()).version,
        updatedAt: _clock().millisecondsSinceEpoch,
      );
      await dao.upsert(saved);
      return saved;
    } catch (error) {
      AppLog.w('儲存 PC 分類失敗：$error');
      return null;
    }
  }

  /// 使用者手動改連載狀態；預設鎖定，不再被自動補全覆蓋。
  Future<bool> setShelfStatus(
    Book book,
    ShelfStatus status, {
    bool locked = true,
  }) async {
    final dao = _bookDao;
    if (dao == null) return false;
    try {
      await dao.updateShelfMetadata(
        book.bookUrl,
        shelfStatus: status.wireValue,
        shelfStatusLocked: locked,
      );
      return true;
    } catch (error) {
      AppLog.w('設定連載狀態失敗：$error');
      return false;
    }
  }

  /// 背景補全書架：只挑缺少元資料/分類或分類表版本過舊的書，限量、限並行。
  Future<EnrichmentResult> enrichShelfBooks(
    List<Book> books, {
    int limit = defaultEnrichLimit,
    int concurrency = defaultConcurrency,
    Duration fetchTimeout = defaultFetchTimeout,
    bool allowAi = true,
  }) async {
    if (books.isEmpty || limit <= 0) {
      return (
        changed: false,
        metadataFetched: 0,
        classified: 0,
        aiClassified: 0,
      );
    }
    final taxonomy = await this.taxonomy();
    if (taxonomy.categories.isEmpty) {
      return (
        changed: false,
        metadataFetched: 0,
        classified: 0,
        aiClassified: 0,
      );
    }
    final dao = _classificationDao;
    Map<String, BookClassification> existing = const {};
    if (dao != null) {
      try {
        existing = {for (final c in await dao.getAll()) c.bookKey: c};
      } catch (error) {
        AppLog.w('讀取全部分類失敗：$error');
      }
    }
    final now = _clock().millisecondsSinceEpoch;
    final ttlMs = metadataTtl.inMilliseconds;
    final queue = <Book>[];
    for (final book in books) {
      final classification = existing[book.bookKey];
      final needsClassification =
          classification == null ||
          classification.taxonomyVersion != taxonomy.version ||
          (classification.source == ClassificationSource.rule &&
              taxonomy.version != classification.taxonomyVersion);
      final needsWordCount = (book.effectiveWordCount ?? 0) <= 0;
      final needsIntro =
          (book.intro ?? '').trim().isEmpty &&
          (book.customIntro ?? '').trim().isEmpty;
      final needsNetwork =
          !book.isLocal &&
          (needsWordCount || needsIntro) &&
          (book.metadataEnrichedAt == null ||
              now - book.metadataEnrichedAt! > ttlMs);
      final needsLocalMetadata =
          book.isLocal &&
          needsWordCount &&
          (book.metadataEnrichedAt == null ||
              now - book.metadataEnrichedAt! > ttlMs);
      if (!needsClassification && !needsNetwork && !needsLocalMetadata) {
        continue;
      }
      queue.add(book);
      if (queue.length >= limit) break;
    }

    var changed = false;
    var fetched = 0;
    var classified = 0;
    final updatedBooks = <String, Book>{};
    var cursor = 0;

    Future<void> work() async {
      while (true) {
        final index = cursor++;
        if (index >= queue.length) return;
        final book = queue[index];
        try {
          final result = await _enrichOne(
            book,
            taxonomy: taxonomy,
            existing: existing[book.bookKey],
            fetchTimeout: fetchTimeout,
            onMetadataChanged: () => changed = true,
            onFetched: () => fetched++,
            onClassified: () => classified++,
            updatedBooks: updatedBooks,
          );
          if (result) changed = true;
        } catch (error) {
          AppLog.w('背景補全《${book.name}》失敗：$error');
        }
      }
    }

    if (queue.isNotEmpty) {
      await Future.wait([
        for (var i = 0; i < concurrency.clamp(1, queue.length); i++) work(),
      ]);
    }

    var aiClassified = 0;
    if (allowAi) {
      try {
        final aiResult = await _classifyWithAi(
          books: [for (final book in books) updatedBooks[book.bookUrl] ?? book],
          taxonomy: taxonomy,
          existing: existing,
        );
        aiClassified = aiResult;
        if (aiClassified > 0) changed = true;
      } catch (error) {
        AppLog.w('AI 分類失敗：$error');
      }
    }

    return (
      changed: changed,
      metadataFetched: fetched,
      classified: classified,
      aiClassified: aiClassified,
    );
  }

  Future<bool> _enrichOne(
    Book book, {
    required BookTaxonomy taxonomy,
    required BookClassification? existing,
    required Duration fetchTimeout,
    required void Function() onMetadataChanged,
    required void Function() onFetched,
    required void Function() onClassified,
    required Map<String, Book> updatedBooks,
  }) async {
    var changed = false;
    var current = book;
    final now = _clock().millisecondsSinceEpoch;
    final recentlyAttempted =
        book.metadataEnrichedAt != null &&
        now - book.metadataEnrichedAt! <= metadataTtl.inMilliseconds;

    if (book.isLocal) {
      final needsCount =
          (current.effectiveWordCount ?? 0) <= 0 && !recentlyAttempted;
      if (needsCount) {
        final counted = await _countLocalWords(current);
        if (counted != null && counted > 0) {
          final dao = _bookDao;
          if (dao != null) {
            await dao.updateShelfMetadata(
              current.bookUrl,
              wordCountInt: counted,
              wordCount: WordCount.format(counted),
              metadataEnrichedAt: now,
            );
            current = current.copyWith(
              wordCountInt: counted,
              metadataEnrichedAt: now,
            );
            updatedBooks[current.bookUrl] = current;
            onMetadataChanged();
            changed = true;
          }
        } else {
          final dao = _bookDao;
          if (dao != null) {
            await dao.updateShelfMetadata(
              current.bookUrl,
              metadataEnrichedAt: now,
            );
            current = current.copyWith(metadataEnrichedAt: now);
            updatedBooks[current.bookUrl] = current;
          }
        }
      }
    } else {
      final needsNetwork =
          !recentlyAttempted &&
          ((current.effectiveWordCount ?? 0) <= 0 ||
              (current.intro ?? '').trim().isEmpty &&
                  (current.customIntro ?? '').trim().isEmpty);
      final sourceDao = _sourceDao;
      final source = needsNetwork && sourceDao != null
          ? await sourceDao.getByUrl(book.origin)
          : null;
      if (source != null && source.enabled) {
        final beforeIntro = (book.intro ?? '').trim();
        final beforeWordCount = book.effectiveWordCount ?? 0;
        try {
          final fetchedBook = await _sourceService
              .getBookInfo(source, book.copyWith())
              .timeout(fetchTimeout);
          final fetchedWordCount = StringUtils.wordCountValue(
            fetchedBook.wordCount,
            fetchedBook.kind,
          );
          final intro =
              beforeIntro.isEmpty && (fetchedBook.intro ?? '').trim().isNotEmpty
              ? fetchedBook.intro
              : null;
          final kind =
              (book.kind ?? '').trim().isEmpty &&
                  (fetchedBook.kind ?? '').trim().isNotEmpty
              ? fetchedBook.kind
              : null;
          final wordCountInt =
              beforeWordCount <= 0 && (fetchedWordCount ?? 0) > 0
              ? fetchedWordCount
              : null;
          final dao = _bookDao;
          if (dao != null) {
            await dao.updateShelfMetadata(
              book.bookUrl,
              intro: intro,
              kind: kind,
              wordCountInt: wordCountInt,
              wordCount: wordCountInt == null
                  ? null
                  : (fetchedBook.wordCount ?? WordCount.format(wordCountInt)),
              metadataEnrichedAt: _clock().millisecondsSinceEpoch,
            );
            if (intro != null || kind != null || wordCountInt != null) {
              current = current.copyWith(
                intro: intro,
                kind: kind,
                wordCountInt: wordCountInt,
                wordCount: wordCountInt == null
                    ? null
                    : (fetchedBook.wordCount ?? WordCount.format(wordCountInt)),
                metadataEnrichedAt: _clock().millisecondsSinceEpoch,
              );
              updatedBooks[current.bookUrl] = current;
              onMetadataChanged();
              onFetched();
              changed = true;
            }
          }
        } catch (error) {
          AppLog.w('補全《${book.name}》書源元資料失敗：$error');
          final dao = _bookDao;
          if (dao != null) {
            try {
              await dao.updateShelfMetadata(
                book.bookUrl,
                metadataEnrichedAt: _clock().millisecondsSinceEpoch,
              );
            } catch (_) {}
          }
        }
      }
    }

    // 規則/元資料分類：用補全後的書與現有欄位；分類表版本或資料不足時重算。
    final currentExisting = await getClassification(current);
    final needsClassification =
        currentExisting == null ||
        currentExisting.taxonomyVersion != taxonomy.version;
    if (needsClassification && !(currentExisting?.locked ?? false)) {
      final before = currentExisting;
      final saved = await classifyAndSave(
        current,
        fileName: current.isLocal ? _localFileName(current) : null,
      );
      if (saved != null && _classificationChanged(before, saved)) {
        onClassified();
        changed = true;
      }
    }
    return changed;
  }

  Future<int> _classifyWithAi({
    required List<Book> books,
    required BookTaxonomy taxonomy,
    required Map<String, BookClassification> existing,
  }) async {
    final classifier =
        aiClassifier ??
        DefaultAiBookClassifier(
          classificationSettings: _AiClassificationSwitch(_settings),
        );
    if (!await classifier.enabled) return 0;
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      prefs = null;
    }
    String attemptKey(String bookKey) =>
        'shelf.aiChecked.$bookKey.${taxonomy.version}';
    final candidates = <Book>[];
    for (final book in books) {
      final classification = existing[book.bookKey];
      if (classification != null &&
          (classification.locked ||
              classification.source == ClassificationSource.user)) {
        continue;
      }
      if (classification != null &&
          classification.source == ClassificationSource.ai &&
          classification.taxonomyVersion == taxonomy.version) {
        continue;
      }
      if (classification != null &&
          classification.confidence != null &&
          classification.confidence! >= 0.75 &&
          classification.source != ClassificationSource.ai) {
        continue;
      }
      if (prefs?.getBool(attemptKey(book.bookKey)) == true) continue;
      candidates.add(book);
      if (candidates.length >= AiBookClassificationPrompt.maxBooks) break;
    }
    if (candidates.isEmpty) return 0;
    final requests = [
      for (final book in candidates)
        AiBookClassificationRequest(
          bookKey: book.bookKey,
          name: book.name,
          author: book.author,
          intro: (book.customIntro ?? '').trim().isNotEmpty
              ? book.customIntro!.trim()
              : (book.intro ?? '').trim(),
          kind: book.kind ?? '',
          fileName: book.isLocal ? _localFileName(book) : '',
        ),
    ];
    // 按「書目 + 分類表版本」記下已問過 AI，失敗或空結果也不在每次書架
    // 載入重送；分類表版本更新後才會再問。
    List<AiBookClassificationEntry> entries;
    try {
      entries = await classifier.classify(books: requests, taxonomy: taxonomy);
    } finally {
      if (prefs != null) {
        for (final book in candidates) {
          try {
            await prefs.setBool(attemptKey(book.bookKey), true);
          } catch (_) {}
        }
      }
    }
    if (entries.isEmpty) return 0;
    final dao = _classificationDao;
    if (dao == null) return 0;
    var savedCount = 0;
    for (final entry in entries) {
      final book = candidates
          .where((b) => b.bookKey == entry.bookKey)
          .firstOrNull;
      if (book == null) continue;
      final current = await dao.getByKey(book.bookKey);
      if (!classificationAcceptsAutomaticWrite(
        current,
        incoming: ClassificationSource.ai,
      )) {
        continue;
      }
      if (entry.categoryId == null && entry.tags.isEmpty) continue;
      await dao.upsert(
        BookClassification(
          bookKey: book.bookKey,
          categoryId: entry.categoryId,
          tags: entry.tags,
          source: ClassificationSource.ai,
          confidence: entry.confidence,
          locked: false,
          taxonomyVersion: taxonomy.version,
          updatedAt: _clock().millisecondsSinceEpoch,
        ),
      );
      savedCount++;
    }
    return savedCount;
  }

  Future<int?> _countLocalWords(Book book) async {
    final path = LocalBookService.filePathOf(book);
    final ext = p.extension(path).toLowerCase();
    try {
      if (ext == '.epub') {
        final textPath = await LocalBookService.epubTextPath(book);
        final file = File(textPath);
        if (!await file.exists()) return null;
        return await Isolate.run(() async {
          final text = await File(textPath).readAsString();
          return WordCount.count(text);
        });
      }
      if (ext == '.txt') {
        final file = File(path);
        if (!await file.exists()) return null;
        final length = await file.length();
        if (length > maxLocalCountBytes) return null;
        return await Isolate.run(() async {
          final result = await TxtParser(
            File(path),
            maxBytes: maxLocalCountBytes,
          ).splitChapters();
          return result.wordCount;
        });
      }
    } catch (error) {
      AppLog.w('計算本地書字數失敗：$error');
    }
    return null;
  }

  static bool _classificationChanged(
    BookClassification? before,
    BookClassification after,
  ) {
    if (before == null) return true;
    if (before.categoryId != after.categoryId) return true;
    if (before.tags.length != after.tags.length) return true;
    for (var i = 0; i < before.tags.length; i++) {
      if (before.tags[i] != after.tags[i]) return true;
    }
    return before.source != after.source ||
        before.confidence != after.confidence ||
        before.locked != after.locked;
  }

  static String _localFileName(Book book) {
    final path = LocalBookService.filePathOf(book);
    return p.basename(path);
  }
}

class _AiClassificationSwitch implements BookClassificationSettingsLike {
  const _AiClassificationSwitch(this._settings);

  final BookClassificationSettings _settings;

  @override
  Future<bool> enabled() => _settings.aiClassificationEnabled();
}
