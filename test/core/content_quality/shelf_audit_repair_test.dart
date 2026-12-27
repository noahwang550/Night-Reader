import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/book_preflight_service.dart';
import 'package:night_reader/core/content_quality/shelf_audit_report.dart';
import 'package:night_reader/core/content_quality/shelf_audit_service.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source/book_source_service.dart';
import 'package:night_reader/core/storage/book_cover_storage_service.dart';

const _goodContent =
    '這是一段可以正常閱讀的小說正文內容，長度足夠通過第一章檢查，'
    '主角今天出發去冒險，遇見了許多有趣的事情，故事就這樣開始了。';

class _RepairBookDao extends Fake implements BookDao {
  _RepairBookDao(this.shelfBooks);
  final List<Book> shelfBooks;
  final List<Book> written = [];

  @override
  Future<List<Book>> getInBookshelf() async => shelfBooks;

  @override
  Future<Book?> getByUrl(String url) async {
    for (final book in shelfBooks) {
      if (book.bookUrl == url) return book;
    }
    return null;
  }

  @override
  Future<void> writeFields(Book book, BooksCompanion fields) async {
    final updated = book.copyWith(
      name: fields.name.present ? fields.name.value : null,
      author: fields.author.present ? fields.author.value : null,
      coverUrl: fields.coverUrl.present ? fields.coverUrl.value : null,
      coverLocalPath: fields.coverLocalPath.present
          ? fields.coverLocalPath.value
          : null,
      intro: fields.intro.present ? fields.intro.value : null,
      wordCount: fields.wordCount.present ? fields.wordCount.value : null,
      wordCountInt: fields.wordCountInt.present
          ? fields.wordCountInt.value
          : null,
      shelfStatus: fields.shelfStatus.present ? fields.shelfStatus.value : null,
      latestChapterTitle: fields.latestChapterTitle.present
          ? fields.latestChapterTitle.value
          : null,
      tocUrl: fields.tocUrl.present ? fields.tocUrl.value : null,
    );
    written.add(updated);
    final index = shelfBooks.indexWhere((item) => item.bookUrl == book.bookUrl);
    if (index >= 0) shelfBooks[index] = updated;
  }
}

class _RepairSourceService extends BookSourceService {
  final Map<String, Book> details = {};
  final Map<String, String> contents = {};
  final Map<String, Object> errors = {};
  final Map<String, String> searchUrls = {};
  int detailCalls = 0;
  int tocCalls = 0;
  int contentCalls = 0;
  Future<void> Function(String sourceUrl)? beforeReturn;

  @override
  Future<Book> getBookInfo(
    BookSource source,
    Book book, {
    CancelToken? cancelToken,
  }) async {
    detailCalls += 1;
    await beforeReturn?.call(source.bookSourceUrl);
    final error = errors['detail:${source.bookSourceUrl}'];
    if (error != null) throw error;
    return details[source.bookSourceUrl] ?? book.copyWith();
  }

  @override
  Future<List<BookChapter>> getChapterList(
    BookSource source,
    Book book, {
    int? chapterLimit,
    int? pageConcurrency,
    CancelToken? cancelToken,
    bool requireComplete = false,
  }) async {
    tocCalls += 1;
    await beforeReturn?.call(source.bookSourceUrl);
    final error = errors['toc:${source.bookSourceUrl}'];
    if (error != null) throw error;
    return [
      BookChapter(url: '/c1', title: '第一章', bookUrl: book.bookUrl, index: 0),
    ];
  }

  @override
  Future<String> getContent(
    BookSource source,
    Book book,
    BookChapter chapter, {
    String? nextChapterUrl,
    int? pageConcurrency,
    CancelToken? cancelToken,
  }) async {
    contentCalls += 1;
    await beforeReturn?.call(source.bookSourceUrl);
    final key = '${source.bookSourceUrl}|${book.bookUrl}';
    final error =
        errors['content:$key'] ?? errors['content:${source.bookSourceUrl}'];
    if (error != null) throw error;
    return contents[key] ?? contents[source.bookSourceUrl] ?? _goodContent;
  }

  @override
  Future<List<SearchBook>> searchBooks(
    BookSource source,
    String key, {
    int page = 1,
    bool Function(String name, String author)? filter,
    bool Function(int size)? shouldBreak,
    CancelToken? cancelToken,
  }) async {
    final bookUrl = searchUrls[source.bookSourceUrl];
    if (bookUrl == null) return const <SearchBook>[];
    return [
      SearchBook(
        bookUrl: bookUrl,
        name: key,
        author: '作者',
        origin: source.bookSourceUrl,
        originName: source.bookSourceName,
      ),
    ];
  }
}

class _RepairCoverStorage extends Fake implements BookCoverStorageService {
  bool failEnsure = false;
  bool failStore = false;
  int ensureCalls = 0;
  int storeCalls = 0;

  @override
  Future<void> ensureBookCoverStored(Book book) async {
    ensureCalls += 1;
    if (failEnsure) throw StateError('download failed');
    book.coverLocalPath = '/covers/${book.bookUrl.hashCode}.jpg';
  }

  @override
  Future<void> storeEmbeddedCover(
    Book book,
    Uint8List bytes, {
    String extension = '.jpg',
  }) async {
    storeCalls += 1;
    if (failStore) throw StateError('store failed');
    book.coverLocalPath =
        '/covers/generated-${book.bookUrl.hashCode}$extension';
  }
}

Book _book(
  String url, {
  String name = '正常書名',
  String author = '作者',
  String origin = 's1',
  String? coverUrl = 'https://cover.test/1.jpg',
  String? intro = '簡介',
  int? wordCountInt = 1000,
  String? shelfStatus = '連載',
  int chapterIndex = 0,
  String? durChapterTitle,
}) {
  final book = Book(
    bookUrl: url,
    tocUrl: url,
    origin: origin,
    originName: origin,
    name: name,
    author: author,
    coverUrl: coverUrl,
    intro: intro,
    wordCountInt: wordCountInt,
    shelfStatus: shelfStatus,
    chapterIndex: chapterIndex,
    durChapterTitle: durChapterTitle,
  );
  book.isInBookshelf = true;
  return book;
}

class _SwitchCall {
  _SwitchCall(this.book, this.result);
  final Book book;
  final PreflightResult result;
}

void main() {
  late BookSource s1;
  late BookSource s2;
  late _RepairSourceService sourceService;
  late _RepairBookDao bookDao;
  late MemoryShelfAuditStore store;
  late _RepairCoverStorage coverStorage;
  late List<_SwitchCall> switchCalls;
  late bool switchSucceeds;
  late Uint8List? fallbackBytes;

  ShelfAuditService build({
    Future<bool> Function(Book, PreflightResult)? switchSource,
    int concurrency = 4,
  }) {
    final sources = [s1, s2];
    Future<BookSource?> lookup(String origin) async {
      for (final source in sources) {
        if (source.bookSourceUrl == origin) return source;
      }
      return null;
    }

    return ShelfAuditService(
      bookDao: bookDao,
      sourceByUrl: lookup,
      enabledSources: () async => sources,
      preflight: BookPreflightService(
        service: sourceService,
        sourceByUrl: lookup,
        enabledSources: () async => sources,
      ),
      store: store,
      now: () => DateTime(2026, 12, 28, 12),
      concurrency: concurrency,
      cachedChapters: (url) async => const <BookChapter>[],
      cachedFirstChapterContent: (book, chapter) async => null,
      coverStorage: coverStorage,
      fallbackCoverBytes: (book) async => fallbackBytes,
      switchSource:
          switchSource ??
          (book, result) async {
            switchCalls.add(_SwitchCall(book, result));
            if (!switchSucceeds) return false;
            final alt = result.book;
            bookDao.shelfBooks.removeWhere(
              (item) => item.bookUrl == book.bookUrl,
            );
            bookDao.shelfBooks.add(
              alt.copyWith(
                origin: result.source?.bookSourceUrl ?? alt.origin,
                originName: result.source?.bookSourceName ?? alt.originName,
              ),
            );
            return true;
          },
    );
  }

  setUp(() {
    s1 = BookSource(bookSourceUrl: 's1', bookSourceName: '來源一');
    s2 = BookSource(bookSourceUrl: 's2', bookSourceName: '來源二');
    sourceService = _RepairSourceService();
    bookDao = _RepairBookDao([]);
    store = MemoryShelfAuditStore();
    coverStorage = _RepairCoverStorage();
    switchCalls = [];
    switchSucceeds = true;
    fallbackBytes = Uint8List.fromList([1, 2, 3]);
  });

  test('repairs bad title and author from detail and persists them', () async {
    final book = _book('https://s1.test/1', name: '全文检索 关键字', author: '作者：');
    bookDao.shelfBooks.add(book);
    sourceService.details['s1'] = _book('https://s1.test/1').copyWith(
      name: '原来我是仙道天骄',
      author: '作者甲',
      intro: '新簡介',
      wordCountInt: 12000,
      shelfStatus: '連載',
    );
    final service = build();
    final entry = await service.auditBook(book);
    expect(
      entry.problems.map((p) => p.kind),
      contains(ShelfAuditIssue.invalidTitle),
    );

    final outcome = await service.autoFix(book, entry: entry);
    expect(outcome.fixed, isTrue);
    expect(outcome.entry?.problems, isEmpty);
    expect(bookDao.written.last.name, '原来我是仙道天骄');
    expect(bookDao.written.last.author, '作者甲');
  });

  test('repairs search-query title without any network request', () async {
    final book = _book('https://s1.test/query', name: '全文检索 关键字：原来我是仙道天骄');
    bookDao.shelfBooks.add(book);
    final service = build();
    final entry = await service.auditBook(book);
    final callsBefore = sourceService.contentCalls;

    final outcome = await service.autoFix(book, entry: entry);
    expect(outcome.fixed, isTrue);
    expect(bookDao.written.last.name, '原来我是仙道天骄');
    expect(sourceService.contentCalls, callsBefore);
  });

  test('fails clearly when title cannot be repaired', () async {
    final book = _book('https://s1.test/bad-title', name: '全文检索');
    bookDao.shelfBooks.add(book);
    sourceService.details['s1'] = book.copyWith(name: '全文检索');
    final service = build();
    final entry = await service.auditBook(book);
    expect(
      entry.problems.map((p) => p.kind),
      contains(ShelfAuditIssue.invalidTitle),
    );

    final outcome = await service.autoFix(book, entry: entry);
    expect(outcome.fixed, isFalse);
    expect(outcome.message, contains('修復失敗'));
    expect(outcome.entry?.problems, isNotEmpty);
    expect(
      outcome.entry!.problems.every((p) => (p.repairError ?? '').isNotEmpty),
      isTrue,
    );
    expect(bookDao.written, isEmpty);
  });

  test('handles missing detail when title cannot be repaired', () async {
    final book = _book('https://s1.test/no-detail', name: '全文检索');
    bookDao.shelfBooks.add(book);
    sourceService.errors['detail:s1'] = Exception('詳情頁壞了');
    final service = build();
    final entry = await service.auditBook(book);
    final outcome = await service.autoFix(book, entry: entry);

    expect(outcome.fixed, isFalse);
    expect(outcome.message, contains('修復失敗'));
    expect(outcome.entry?.problems.first.repairError, isNotNull);
    expect(bookDao.written, isEmpty);
  });

  test(
    'switches to healthy alternative source and preserves reading progress',
    () async {
      final book = _book(
        'https://s1.test/alt',
        chapterIndex: 42,
        durChapterTitle: '第43章',
      );
      bookDao.shelfBooks.add(book);
      sourceService.contents['s1'] = '';
      sourceService.contents['s2'] = _goodContent;
      sourceService.searchUrls['s2'] = 'https://s2.test/alt';
      sourceService.details['s2'] = _book(
        'https://s2.test/alt',
        origin: 's2',
        name: '正常書名',
        author: '作者',
      );
      final service = build();
      final entry = await service.auditBook(book);
      expect(
        entry.problems.map((p) => p.kind),
        contains(ShelfAuditIssue.contentEmpty),
      );

      final outcome = await service.autoFix(book, entry: entry);

      expect(outcome.fixed, isTrue);
      expect(switchCalls, hasLength(1));
      expect(switchCalls.single.book.chapterIndex, 42);
      expect(switchCalls.single.book.durChapterTitle, '第43章');
      expect(switchCalls.single.result.candidate?.origin, 's2');
      expect(switchCalls.single.result.ok, isTrue);
      expect(outcome.entry?.problems, isEmpty);
      expect(outcome.entry?.bookUrl, 'https://s2.test/alt');
    },
  );

  test('reports exact reason when all alternative sources fail', () async {
    final book = _book('https://s1.test/all-bad');
    bookDao.shelfBooks.add(book);
    sourceService.contents['s1'] = '';
    sourceService.contents['s2'] = '';
    sourceService.searchUrls['s2'] = 'https://s2.test/all-bad';
    sourceService.details['s2'] = _book(
      'https://s2.test/all-bad',
      origin: 's2',
      name: '正常書名',
      author: '作者',
    );
    final service = build();
    final entry = await service.auditBook(book);
    switchCalls.clear();

    final outcome = await service.autoFix(book, entry: entry);

    expect(outcome.fixed, isFalse);
    expect(switchCalls, isEmpty);
    expect(outcome.message, contains('修復失敗'));
    expect(outcome.entry?.problems.first.repairError, isNotNull);
    expect(outcome.message, anyOf(contains('內容'), contains('書源')));
  });

  test('repairs missing cover from detail and saves it locally', () async {
    final book = _book('https://s1.test/cover', coverUrl: null);
    bookDao.shelfBooks.add(book);
    sourceService.details['s1'] = _book('https://s1.test/cover')
        .copyWith(coverUrl: 'https://cover.test/new.jpg');
    final service = build();
    final entry = await service.auditBook(book);
    expect(
      entry.problems.map((p) => p.kind),
      contains(ShelfAuditIssue.coverMissing),
    );

    final outcome = await service.autoFix(book, entry: entry);

    expect(outcome.fixed, isTrue);
    expect(bookDao.written.last.coverUrl, 'https://cover.test/new.jpg');
    expect(bookDao.written.last.coverLocalPath, isNotEmpty);
    expect(coverStorage.ensureCalls, 1);
  });

  test('falls back to generated cover when downloading cover fails', () async {
    final book = _book('https://s1.test/cover-fallback', coverUrl: null);
    bookDao.shelfBooks.add(book);
    sourceService.details['s1'] = _book('https://s1.test/cover-fallback')
        .copyWith(coverUrl: 'https://cover.test/new.jpg');
    coverStorage.failEnsure = true;
    final service = build();
    final entry = await service.auditBook(book);

    final outcome = await service.autoFix(book, entry: entry);

    expect(outcome.fixed, isTrue);
    expect(coverStorage.ensureCalls, 1);
    expect(coverStorage.storeCalls, 1);
    expect(bookDao.written.last.coverLocalPath, contains('generated'));
  });

  test(
    'reports failure when cover download and generated fallback both fail',
    () async {
      final book = _book('https://s1.test/cover-fail', coverUrl: null);
      bookDao.shelfBooks.add(book);
      sourceService.details['s1'] = _book('https://s1.test/cover-fail')
          .copyWith(coverUrl: 'https://cover.test/new.jpg');
      coverStorage.failEnsure = true;
      coverStorage.failStore = true;
      final service = build();
      final entry = await service.auditBook(book);

      final outcome = await service.autoFix(book, entry: entry);

      expect(outcome.fixed, isFalse);
      expect(outcome.entry?.problems, isNotEmpty);
      expect(outcome.entry!.problems.first.repairError, contains('封面'));
    },
  );

  test('fills metadata and infers status from detail', () async {
    final book = _book(
      'https://s1.test/meta',
      intro: null,
      wordCountInt: null,
      shelfStatus: null,
    );
    bookDao.shelfBooks.add(book);
    sourceService.details['s1'] = _book(
      'https://s1.test/meta',
    ).copyWith(intro: '本書已完結，講述一段冒險。', wordCountInt: 99999, shelfStatus: null);
    final service = build();
    final entry = await service.auditBook(book);
    expect(
      entry.problems.map((p) => p.kind),
      contains(ShelfAuditIssue.metadataMissing),
    );

    final outcome = await service.autoFix(book, entry: entry);

    expect(outcome.fixed, isTrue);
    expect(bookDao.written.last.intro, contains('已完結'));
    expect(bookDao.written.last.wordCountInt, 99999);
    expect(bookDao.written.last.shelfStatus, 'completed');
  });

  test(
    'post-repair recheck gate rejects a switch that still cannot read',
    () async {
      final book = _book('https://s1.test/gate');
      bookDao.shelfBooks.add(book);
      sourceService.contents['s1'] = '';
      sourceService.contents['s2'] = _goodContent;
      sourceService.searchUrls['s2'] = 'https://s2.test/gate';
      sourceService.details['s2'] = _book(
        'https://s2.test/gate',
        origin: 's2',
        name: '正常書名',
        author: '作者',
      );
      final service = build(
        switchSource: (book, result) async {
          switchCalls.add(_SwitchCall(book, result));
          // 換過去了，但新書源同時開始回空內容：後檢查不可放行。
          sourceService.contents['s2'] = '';
          bookDao.shelfBooks.removeWhere(
            (item) => item.bookUrl == book.bookUrl,
          );
          bookDao.shelfBooks.add(result.book);
          return true;
        },
      );
      final entry = await service.auditBook(book);

      final outcome = await service.autoFix(book, entry: entry);

      expect(outcome.fixed, isFalse);
      expect(outcome.message, contains('修復失敗'));
      expect(outcome.entry?.problems, isNotEmpty);
      expect(outcome.entry!.problems.first.repairError, contains('重新檢查'));
    },
  );

  test(
    'bulk repair fixes all fixable books, reports counts and stores failures',
    () async {
      final goodTitleBook = _book(
        'https://s1.test/bulk-title',
        name: '全文检索 关键字：原来我是仙道天骄',
      );
      final badSourceBook = _book('https://s1.test/bulk-source');
      final unfixableBook = _book(
        'https://s1.test/bulk-unfixable',
        name: '全文检索',
      );
      bookDao.shelfBooks.addAll([goodTitleBook, badSourceBook, unfixableBook]);
      sourceService.contents['s1'] = _goodContent;
      sourceService.contents['s1|https://s1.test/bulk-source'] = '';
      sourceService.contents['s2'] = _goodContent;
      sourceService.searchUrls['s2'] = 'https://s2.test/bulk-source';
      sourceService.details['s2'] = _book(
        'https://s2.test/bulk-source',
        origin: 's2',
        name: '正常書名',
        author: '作者',
      );
      sourceService.details['s1'] = _book('https://s1.test/bulk-unfixable')
          .copyWith(name: '全文检索');
      final service = build();
      var auditCalls = 0;
      final report = await service.auditAll(
        onProgress: (done, total) => auditCalls += 1,
      );
      expect(auditCalls, 3);

      final progress = <int>[];
      final outcome = await service.repairAll(
        report,
        onProgress: (done, total) => progress.add(done),
      );

      expect(progress, [1, 2, 3]);
      expect(outcome.outcomes, hasLength(3));
      expect(outcome.fixedCount, 2);
      expect(outcome.failedCount, 1);
      expect(outcome.total, 3);
      expect(outcome.cancelled, isFalse);
      expect(outcome.report.problemCount, 1);
      final failedEntry = outcome.report.problems.single;
      expect(failedEntry.problems.first.kind, ShelfAuditIssue.invalidTitle);
      expect(failedEntry.problems.first.repairError, isNotNull);
      expect(store.report?.problemCount, 1);
    },
  );

  test('bulk repair can be cancelled', () async {
    bookDao.shelfBooks.addAll([
      for (var i = 0; i < 5; i++)
        _book('https://s1.test/cancel-$i', name: '全文检索 关键字：書名$i'),
    ]);
    final service = build(concurrency: 1);
    final report = await service.auditAll();
    var progressCalls = 0;
    final outcome = await service.repairAll(
      report,
      isCancelled: () => progressCalls >= 1,
      onProgress: (done, total) => progressCalls += 1,
    );

    expect(outcome.cancelled, isTrue);
    expect(outcome.outcomes.length, lessThan(5));
    expect(outcome.report.entries, isNotEmpty);
  });

  test('repairs local book title from filename', () async {
    final book = _book(
      'local://book',
      name: '全文检索',
      origin: 'local',
      coverUrl: null,
      intro: null,
      wordCountInt: null,
      shelfStatus: null,
    );
    book.originName = '西遊記.txt';
    bookDao.shelfBooks.add(book);
    final service = build();
    final entry = await service.auditBook(book);
    expect(
      entry.problems.map((p) => p.kind),
      contains(ShelfAuditIssue.invalidTitle),
    );

    final outcome = await service.autoFix(book, entry: entry);

    expect(outcome.fixed, isTrue);
    expect(bookDao.written.last.name, '西遊記');
  });

  test('repairs bad title from cached TOC html title', () async {
    final book = _book('https://s1.test/toc-title', name: '全文检索');
    book.tocHtml = '<html><head><title>凡人修仙傳之重生</title></head></html>';
    bookDao.shelfBooks.add(book);
    sourceService.details['s1'] = book.copyWith(name: '全文检索');
    final service = build();
    final entry = await service.auditBook(book);

    final outcome = await service.autoFix(book, entry: entry);

    expect(outcome.fixed, isTrue);
    expect(bookDao.written.last.name, '凡人修仙傳之重生');
  });
}
