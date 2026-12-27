import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/book_preflight_service.dart';
import 'package:night_reader/core/content_quality/shelf_audit_report.dart';
import 'package:night_reader/core/content_quality/shelf_audit_service.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source/book_source_service.dart';

const _goodContent =
    '這是一段可以正常閱讀的小說正文內容，長度足夠通過第一章檢查，'
    '主角今天出發去冒險，遇見了許多有趣的事情，故事就這樣開始了。';

class _SpeedBookDao extends Fake implements BookDao {
  _SpeedBookDao(this.shelfBooks);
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
    written.add(
      book.copyWith(
        name: fields.name.present ? fields.name.value : null,
        author: fields.author.present ? fields.author.value : null,
        coverUrl: fields.coverUrl.present ? fields.coverUrl.value : null,
      ),
    );
  }
}

class _SpeedSourceService extends BookSourceService {
  final Map<String, Book> details = {};
  final Map<String, String> contents = {};
  final Map<String, Object> errors = {};
  final Map<String, Duration> delays = {};
  int detailCalls = 0;
  int tocCalls = 0;
  int contentCalls = 0;
  int active = 0;
  int maxActive = 0;

  Future<T> _work<T>(
    String sourceUrl,
    String? bookUrl,
    CancelToken? cancelToken,
    FutureOr<T> Function() body,
  ) async {
    active += 1;
    if (active > maxActive) maxActive = active;
    try {
      final delay = delays['$sourceUrl|$bookUrl'] ?? delays[sourceUrl];
      if (delay != null) await Future<void>.delayed(delay);
      if (cancelToken?.isCancelled == true) {
        throw StateError('cancelled');
      }
      return await body();
    } finally {
      active -= 1;
    }
  }

  @override
  Future<Book> getBookInfo(
    BookSource source,
    Book book, {
    CancelToken? cancelToken,
  }) {
    detailCalls += 1;
    return _work(source.bookSourceUrl, book.bookUrl, cancelToken, () {
      final error = errors['detail:${source.bookSourceUrl}'];
      if (error != null) throw error;
      return details[source.bookSourceUrl] ?? book.copyWith();
    });
  }

  @override
  Future<List<BookChapter>> getChapterList(
    BookSource source,
    Book book, {
    int? chapterLimit,
    int? pageConcurrency,
    CancelToken? cancelToken,
    bool requireComplete = false,
  }) {
    tocCalls += 1;
    return _work(source.bookSourceUrl, book.bookUrl, cancelToken, () {
      final error = errors['toc:${source.bookSourceUrl}'];
      if (error != null) throw error;
      return [
        BookChapter(url: '/c1', title: '第一章', bookUrl: book.bookUrl, index: 0),
      ];
    });
  }

  @override
  Future<String> getContent(
    BookSource source,
    Book book,
    BookChapter chapter, {
    String? nextChapterUrl,
    int? pageConcurrency,
    CancelToken? cancelToken,
  }) {
    contentCalls += 1;
    return _work(source.bookSourceUrl, book.bookUrl, cancelToken, () {
      final key = '${source.bookSourceUrl}|${book.bookUrl}';
      final error =
          errors['content:$key'] ?? errors['content:${source.bookSourceUrl}'];
      if (error != null) throw error;
      return contents[key] ?? contents[source.bookSourceUrl] ?? _goodContent;
    });
  }
}

Book _book(String url, {String name = '正常書名', String origin = 's1'}) => Book(
  bookUrl: url,
  tocUrl: url,
  origin: origin,
  originName: origin,
  name: name,
  author: '作者',
  coverUrl: 'https://cover.test/$url.jpg',
  intro: '簡介',
  shelfStatus: '連載',
  wordCountInt: 1000,
);

BookChapter _chapter(String bookUrl) =>
    BookChapter(url: '/c1', title: '第一章', bookUrl: bookUrl, index: 0);

void main() {
  late BookSource s1;
  late _SpeedSourceService sourceService;
  late _SpeedBookDao bookDao;
  late MemoryShelfAuditStore store;

  ShelfAuditService build({
    int concurrency = 4,
    Duration bookTimeout = const Duration(seconds: 2),
    Duration recentThreshold = const Duration(hours: 12),
    DateTime Function()? now,
    Future<List<BookChapter>> Function(String)? cachedChapters,
    Future<String?> Function(Book, BookChapter)? cachedContent,
  }) => ShelfAuditService(
    bookDao: bookDao,
    sourceByUrl: (origin) async => origin == 's1' ? s1 : null,
    enabledSources: () async => [s1],
    preflight: BookPreflightService(
      service: sourceService,
      sourceByUrl: (origin) async => origin == 's1' ? s1 : null,
      enabledSources: () async => [s1],
    ),
    store: store,
    now: now ?? () => DateTime(2026, 12, 28, 12),
    concurrency: concurrency,
    bookTimeout: bookTimeout,
    recentThreshold: recentThreshold,
    cachedChapters: cachedChapters ?? (url) async => const <BookChapter>[],
    cachedFirstChapterContent: cachedContent ?? (book, chapter) async => null,
    fallbackCoverBytes: (book) async => null,
  );

  setUp(() {
    s1 = BookSource(bookSourceUrl: 's1', bookSourceName: '來源一');
    sourceService = _SpeedSourceService();
    bookDao = _SpeedBookDao([]);
    store = MemoryShelfAuditStore();
  });

  test('runs network preflight with bounded concurrency', () async {
    final books = [for (var i = 0; i < 6; i++) _book('https://s1.test/$i')];
    bookDao.shelfBooks.addAll(books);
    sourceService.delays['s1'] = const Duration(milliseconds: 100);
    final service = build(concurrency: 3);

    final stopwatch = Stopwatch()..start();
    final report = await service.auditAll();
    stopwatch.stop();

    expect(report.entries.length, 6);
    expect(report.problems, isEmpty);
    expect(sourceService.maxActive, lessThanOrEqualTo(3));
    expect(sourceService.maxActive, greaterThan(1));
    expect(stopwatch.elapsedMilliseconds, lessThan(650));
  });

  test(
    'checks local metadata first and reports progress immediately',
    () async {
      bookDao.shelfBooks.addAll([
        _book('https://local.test/1', origin: 'local'),
        _book('https://s1.test/slow'),
      ]);
      final localBook = bookDao.shelfBooks.first;
      // local 書沒有封面/簡介檢查，但書名檢查是本地完成。
      localBook.name = '全文检索 关键字：本地書';
      sourceService.delays['s1'] = const Duration(milliseconds: 120);
      final service = build(concurrency: 1);
      final progress = <int>[];
      final firstReportAt = <int>[];
      ShelfAuditReport? seenPartial;
      await service.auditAll(
        onProgress: (done, total) {
          progress.add(done);
          firstReportAt.add(done);
        },
        onReport: (report) {
          if (seenPartial == null && report.entries.isNotEmpty) {
            seenPartial = report;
          }
        },
      );
      expect(progress, [1, 2]);
      expect(seenPartial, isNotNull);
      expect(seenPartial!.entries.first.bookUrl, 'https://local.test/1');
      expect(firstReportAt.length, 2);
    },
  );

  test('per-book timeout does not block the rest of the audit', () async {
    bookDao.shelfBooks.addAll([
      _book('https://s1.test/slow'),
      _book('https://s1.test/fast'),
    ]);
    sourceService.delays['s1|https://s1.test/slow'] = const Duration(
      milliseconds: 300,
    );
    final service = build(
      concurrency: 2,
      bookTimeout: const Duration(milliseconds: 120),
    );
    final stopwatch = Stopwatch()..start();
    final report = await service.auditAll();
    stopwatch.stop();

    expect(stopwatch.elapsedMilliseconds, lessThan(400));
    expect(report.entries.length, 2);
    final slow = report.entries.firstWhere(
      (entry) => entry.bookUrl == 'https://s1.test/slow',
    );
    expect(
      slow.problems.map((problem) => problem.kind),
      contains(ShelfAuditIssue.network),
    );
    expect(slow.problems.single.message, contains('逾時'));
    final fast = report.entries.firstWhere(
      (entry) => entry.bookUrl == 'https://s1.test/fast',
    );
    expect(fast.problems, isEmpty);
  });

  test(
    'uses cached detail, TOC and first chapter without network calls',
    () async {
      final book = _book('https://s1.test/cached');
      bookDao.shelfBooks.add(book);
      final service = build(
        cachedChapters: (url) async => [_chapter(url)],
        cachedContent: (book, chapter) async => _goodContent,
      );
      final report = await service.auditAll();

      expect(report.entries.single.problems, isEmpty);
      expect(sourceService.detailCalls, 0);
      expect(sourceService.tocCalls, 0);
      expect(sourceService.contentCalls, 0);
    },
  );

  test(
    'unusable cached content falls back to network and still flags failure',
    () async {
      final book = _book('https://s1.test/cached-bad');
      bookDao.shelfBooks.add(book);
      sourceService.contents['s1'] = '';
      var contentCalls = 0;
      final service = build(
        cachedChapters: (url) async => [_chapter(url)],
        cachedContent: (book, chapter) async {
          contentCalls += 1;
          return '空的';
        },
      );
      final report = await service.auditAll();

      expect(contentCalls, 1);
      expect(sourceService.contentCalls, 1);
      expect(
        report.entries.single.problems.map((p) => p.kind),
        contains(ShelfAuditIssue.contentEmpty),
      );
    },
  );

  test('skips recently verified books unless forceRecheck is true', () async {
    final book = _book('https://s1.test/recent');
    bookDao.shelfBooks.add(book);
    var clock = DateTime(2026, 12, 28, 12);
    final service = build(now: () => clock);
    await service.auditAll();
    expect(sourceService.contentCalls, 1);

    await service.auditAll();
    expect(sourceService.contentCalls, 1);

    await service.auditAll(forceRecheck: true);
    expect(sourceService.detailCalls, 1);
    expect(sourceService.contentCalls, 2);

    clock = clock.add(const Duration(hours: 13));
    await service.auditAll();
    expect(sourceService.contentCalls, 3);
  });

  test('cancels in-flight and pending network checks', () async {
    bookDao.shelfBooks.addAll([
      for (var i = 0; i < 5; i++) _book('https://s1.test/$i'),
    ]);
    sourceService.delays['s1'] = const Duration(milliseconds: 200);
    final service = build(concurrency: 2);
    var calls = 0;
    final report = await service.auditAll(
      isCancelled: () {
        calls += 1;
        return calls > 12;
      },
    );
    expect(report.entries.length, lessThan(5));
    expect(report.entries.length, lessThanOrEqualTo(2));
  });

  test('pause holds workers until resumed', () async {
    bookDao.shelfBooks.addAll([
      _book('https://s1.test/0'),
      _book('https://s1.test/1'),
    ]);
    var paused = true;
    final service = build(concurrency: 2);
    final future = service.auditAll(isPaused: () => paused);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(sourceService.contentCalls, 0);
    paused = false;
    final report = await future;
    expect(report.entries.length, 2);
    expect(sourceService.contentCalls, 2);
  });

  test('persists partial reports before completion', () async {
    bookDao.shelfBooks.addAll([
      _book('https://s1.test/0'),
      _book('https://s1.test/1'),
    ]);
    sourceService.delays['s1'] = const Duration(milliseconds: 80);
    final service = build(concurrency: 1);
    final savedCounts = <int>[];
    var sawPartial = false;
    await service.auditAll(
      onReport: (report) {
        if (report.entries.isNotEmpty && report.entries.length < 2) {
          sawPartial = true;
        }
        savedCounts.add(report.entries.length);
      },
    );
    expect(sawPartial, isTrue);
    expect(store.report?.entries.length, 2);
    expect(savedCounts.first, 1);
  });

  test('deduplicates concurrent audit of the same book', () async {
    final book = _book('https://s1.test/dup');
    bookDao.shelfBooks.add(book);
    sourceService.delays['s1'] = const Duration(milliseconds: 50);
    final service = build();
    final results = await Future.wait([
      service.auditBook(book),
      service.auditBook(book),
    ]);
    expect(results.length, 2);
    expect(sourceService.contentCalls, 1);
  });
}
