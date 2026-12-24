import 'package:night_reader/core/database/dao/book_classification_dao.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/di/injection.dart';
import 'package:night_reader/core/diagnostics/app_log_service.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_classification.dart';
import 'package:night_reader/core/sync/sync_kind.dart';
import 'package:night_reader/core/sync/sync_records.dart';
import 'package:night_reader/core/utils/word_count.dart';

/// 書架卡片元資料與自動分類的同步（分類表版本一起帶）。
///
/// 鍵是 `bookKey`：書源書用 bookUrl，本地書用內容指紋。合併時使用者鎖定
/// 優先；分類表版本較舊的雲端紀錄不覆蓋本機較新版本的分類。
class ShelfMetadataSync extends SyncKind {
  ShelfMetadataSync({
    BookDao? bookDao,
    BookClassificationDao? classificationDao,
  }) : _bookDaoOverride = bookDao,
       _classificationDaoOverride = classificationDao;

  final BookDao? _bookDaoOverride;
  final BookClassificationDao? _classificationDaoOverride;

  BookDao? get _bookDao {
    if (_bookDaoOverride != null) return _bookDaoOverride;
    return getIt.isRegistered<BookDao>() ? getIt<BookDao>() : null;
  }

  BookClassificationDao? get _classificationDao {
    if (_classificationDaoOverride != null) return _classificationDaoOverride;
    return getIt.isRegistered<BookClassificationDao>()
        ? getIt<BookClassificationDao>()
        : null;
  }

  @override
  String get name => 'shelfMetadata';

  @override
  bool get hasOwnTime => true;

  static Map<String, Object?> _recordData(
    String bookKey,
    BookClassification? classification,
    Book? book,
  ) => {
    'bookKey': bookKey,
    'categoryId': ?classification?.categoryId,
    'tags': classification?.tags ?? const <String>[],
    if (classification != null) 'source': classification.source.wireValue,
    if (classification?.confidence != null)
      'confidence': classification!.confidence,
    if (classification != null) 'locked': classification.locked,
    if (classification?.taxonomyVersion != null)
      'taxonomyVersion': classification!.taxonomyVersion,
    'shelfStatus': ?book?.shelfStatus,
    'shelfStatusLocked': book?.shelfStatusLocked ?? false,
    'wordCountInt': ?book?.wordCountInt,
  };

  static int _timeOf(BookClassification? classification, Book? book) {
    if (classification != null && classification.updatedAt > 0) {
      return classification.updatedAt;
    }
    if (book != null) {
      if (book.syncTime > 0) return book.syncTime;
      if (book.lastCheckTime > 0) return book.lastCheckTime;
    }
    return 0;
  }

  static SyncRecord _recordOf(
    String bookKey,
    BookClassification? classification,
    Book? book,
  ) => SyncRecord(
    time: _timeOf(classification, book),
    data: _recordData(bookKey, classification, book),
  );

  @override
  Future<Map<String, SyncRecord>> local() async {
    final classificationDao = _classificationDao;
    final bookDao = _bookDao;
    final classifications = <String, BookClassification>{};
    if (classificationDao != null) {
      for (final item in await classificationDao.getAll()) {
        classifications[item.bookKey] = item;
      }
    }
    final books = <String, Book>{};
    if (bookDao != null) {
      for (final book in await bookDao.getInBookshelf()) {
        books[book.bookKey] = book;
      }
    }
    final keys = {...classifications.keys, ...books.keys};
    return {
      for (final key in keys)
        key: _recordOf(key, classifications[key], books[key]),
    };
  }

  @override
  Future<Map<String, SyncRecord>> apply(Map<String, SyncRecord> remote) async {
    final bookDao = _bookDao;
    final classificationDao = _classificationDao;
    if (bookDao == null && classificationDao == null) return const {};
    final applied = <String, SyncRecord>{};
    for (final MapEntry(:key, :value) in remote.entries) {
      if (value.deleted) continue;
      final data = value.data;
      final bookKey = (data['bookKey'] as String?)?.trim().isNotEmpty == true
          ? (data['bookKey'] as String).trim()
          : key;
      final remoteClassification = _classificationOf(
        bookKey,
        data,
        time: value.time,
      );
      final book = bookDao == null ? null : await bookDao.getByBookKey(bookKey);

      if (classificationDao != null &&
          data.containsKey('source') &&
          remoteClassification != null) {
        try {
          final existing = await classificationDao.getByKey(bookKey);
          final existingVersion = existing?.taxonomyVersion ?? 0;
          final incomingVersion = remoteClassification.taxonomyVersion ?? 0;
          final locallyLocked =
              existing != null &&
              (existing.locked || existing.source == ClassificationSource.user);
          final incomingFromUser =
              remoteClassification.source == ClassificationSource.user ||
              remoteClassification.locked;
          final versionBlocks =
              existing != null && incomingVersion < existingVersion;
          if ((!locallyLocked || incomingFromUser) && !versionBlocks) {
            await classificationDao.upsert(remoteClassification);
          }
        } catch (error) {
          AppLog.w('同步分類 $bookKey 失敗：$error');
        }
      }

      if (book != null && bookDao != null) {
        try {
          final incomingStatus = data['shelfStatus'] as String?;
          final incomingLocked = data['shelfStatusLocked'] == true;
          final incomingWords = switch (data['wordCountInt']) {
            int value when value > 0 => value,
            num value when value > 0 => value.toInt(),
            _ => null,
          };
          var nextStatus = book.shelfStatus;
          var nextLocked = book.shelfStatusLocked;
          if (incomingStatus != null &&
              incomingStatus.trim().isNotEmpty &&
              (!book.shelfStatusLocked || incomingLocked)) {
            nextStatus = incomingStatus;
            nextLocked = incomingLocked;
          } else if (incomingLocked && incomingStatus != null) {
            nextLocked = true;
          }
          final nextWords = incomingWords ?? book.wordCountInt;
          if (nextStatus != book.shelfStatus ||
              nextLocked != book.shelfStatusLocked ||
              nextWords != book.wordCountInt) {
            await bookDao.updateShelfMetadata(
              book.bookUrl,
              shelfStatus: nextStatus == book.shelfStatus ? null : nextStatus,
              shelfStatusLocked: nextLocked == book.shelfStatusLocked
                  ? null
                  : nextLocked,
              wordCountInt: nextWords == book.wordCountInt ? null : nextWords,
              wordCount: nextWords == book.wordCountInt || nextWords == null
                  ? null
                  : WordCount.format(nextWords),
            );
          }
        } catch (error) {
          AppLog.w('同步書架元資料 $bookKey 失敗：$error');
        }
      }

      final currentClassification = classificationDao == null
          ? null
          : await classificationDao.getByKey(bookKey);
      final currentBook = bookDao == null
          ? null
          : await bookDao.getByBookKey(bookKey);
      applied[key] = _recordOf(bookKey, currentClassification, currentBook);
    }
    return applied;
  }

  static BookClassification? _classificationOf(
    String bookKey,
    Map<String, Object?> data, {
    required int time,
  }) {
    if (!data.containsKey('source')) return null;
    final rawTags = data['tags'];
    final tags = rawTags is List
        ? rawTags
              .map((tag) => tag.toString().trim())
              .where((tag) => tag.isNotEmpty)
              .toList(growable: false)
        : const <String>[];
    final rawCategory = data['categoryId'];
    final categoryId = rawCategory is String && rawCategory.trim().isNotEmpty
        ? rawCategory.trim()
        : null;
    final rawConfidence = data['confidence'];
    final taxonomyVersion = switch (data['taxonomyVersion']) {
      int value => value,
      num value => value.toInt(),
      _ => null,
    };
    return BookClassification(
      bookKey: bookKey,
      categoryId: categoryId,
      tags: tags,
      source: ClassificationSource.parse(data['source'] as String?),
      confidence: rawConfidence is num ? rawConfidence.toDouble() : null,
      locked: data['locked'] == true,
      taxonomyVersion: taxonomyVersion,
      updatedAt: time,
    );
  }
}
