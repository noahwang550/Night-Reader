import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/chapter_integrity_service.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/core/content_quality/cross_source_verifier.dart';
import 'package:night_reader/core/content_quality/duplicate_text_detector.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/chapter_dao.dart';
import 'package:night_reader/core/database/dao/reader_chapter_content_dao.dart';
import 'package:night_reader/core/engine/web_book/content_fetch_snapshot.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source/book_source_service.dart';
import 'package:night_reader/features/reader/chapter/reader_chapter_repository.dart';

import '../../../core/content_quality/content_quality_fixtures.dart';

class _Sites extends BookSourceService {
  _Sites({required this.currentContent, required this.alternativeContent});

  final String currentContent;
  final String alternativeContent;
  Completer<void>? searchGate;
  int activeSearches = 0;

  @override
  Future<List<SearchBook>> searchBooks(
    BookSource source,
    String key, {
    int page = 1,
    bool Function(String name, String author)? filter,
    bool Function(int size)? shouldBreak,
    CancelToken? cancelToken,
  }) async {
    activeSearches += 1;
    try {
      final gate = searchGate;
      if (gate != null) {
        await _waitForGate(gate, cancelToken);
      }
      if (source.bookSourceUrl == 'https://good.example') {
        return [
          SearchBook(
            bookUrl: 'https://good.example/book/1',
            name: '文豪1879：独行法兰西',
            author: '青山',
            origin: source.bookSourceUrl,
            originName: source.bookSourceName,
            type: 0,
          ),
        ];
      }
      return const [];
    } finally {
      activeSearches -= 1;
    }
  }

  Future<void> _waitForGate(
    Completer<void> gate,
    CancelToken? cancelToken,
  ) async {
    if (cancelToken == null) {
      await gate.future;
      return;
    }
    if (cancelToken.isCancelled) throw _cancelError(cancelToken);
    final cancelled = Completer<void>();
    unawaited(
      cancelToken.whenCancel.then((_) {
        if (!cancelled.isCompleted) cancelled.complete();
      }),
    );
    await Future.any<void>([gate.future, cancelled.future]);
    if (cancelToken.isCancelled) throw _cancelError(cancelToken);
  }

  DioException _cancelError(CancelToken token) => DioException(
    requestOptions: RequestOptions(path: ''),
    type: DioExceptionType.cancel,
    error: token.cancelError,
  );

  @override
  Future<Book> getBookInfo(
    BookSource source,
    Book book, {
    CancelToken? cancelToken,
  }) async => book;

  @override
  Future<List<BookChapter>> getChapterList(
    BookSource source,
    Book book, {
    int? chapterLimit,
    int? pageConcurrency,
    CancelToken? cancelToken,
    bool requireComplete = false,
  }) async => [
    for (var i = 0; i < 10; i++)
      BookChapter(
        url: '${source.bookSourceUrl}/c/$i',
        title: '第${i + 1}章',
        bookUrl: book.bookUrl,
        index: i,
      ),
  ];

  @override
  Future<String> getContent(
    BookSource source,
    Book book,
    BookChapter chapter, {
    String? nextChapterUrl,
    int? pageConcurrency,
    CancelToken? cancelToken,
  }) async => source.bookSourceUrl == 'https://bad.example'
      ? currentContent
      : alternativeContent;

  @override
  Future<ContentFetchSnapshot> getContentWithSnapshot(
    BookSource source,
    Book book,
    BookChapter chapter, {
    String? nextChapterUrl,
    int? pageConcurrency,
    CancelToken? cancelToken,
  }) async {
    final content = await getContent(
      source,
      book,
      chapter,
      nextChapterUrl: nextChapterUrl,
      pageConcurrency: pageConcurrency,
      cancelToken: cancelToken,
    );
    return ContentFetchSnapshot(
      content: content,
      pages: [
        FetchedRawPage(
          pageUrl: chapter.url,
          body: '<div id="content">$content</div>',
        ),
      ],
    );
  }
}

Book _testBook() => Book(
  bookUrl: 'https://bad.example/book/1',
  origin: 'https://bad.example',
  originName: '舊書源',
  name: '文豪1879：独行法兰西',
  author: '青山',
  intro: '1879年的巴黎，年輕作家在法蘭西文壇奮鬥，與雨果、左拉相遇。',
  totalChapterNum: 10,
);

List<BookChapter> _testChapters(Book book) => [
  for (var i = 0; i < 10; i++)
    BookChapter(
      url: 'https://bad.example/ch/$i',
      title: '第${i + 1}章',
      bookUrl: book.bookUrl,
      index: i,
    ),
];

Future<AppDatabase> _openTestDb() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  await db.bookSourceDao.upsertAll([
    BookSource(bookSourceUrl: 'https://bad.example', bookSourceName: '舊書源'),
    BookSource(bookSourceUrl: 'https://good.example', bookSourceName: '好書源'),
  ]);
  return db;
}

void main() {
  test('閱讀器載入高信心串書時自動換源，並把品質摘要帶給畫面', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.bookSourceDao.upsertAll([
      BookSource(bookSourceUrl: 'https://bad.example', bookSourceName: '舊書源'),
      BookSource(bookSourceUrl: 'https://good.example', bookSourceName: '好書源'),
    ]);
    final book = Book(
      bookUrl: 'https://bad.example/book/1',
      origin: 'https://bad.example',
      originName: '舊書源',
      name: '文豪1879：独行法兰西',
      author: '青山',
      intro: '1879年的巴黎，年輕作家在法蘭西文壇奮鬥，與雨果、左拉相遇。',
      totalChapterNum: 10,
    );
    final chapters = [
      for (var i = 0; i < 10; i++)
        BookChapter(
          url: 'https://bad.example/ch/$i',
          title: '第${i + 1}章',
          bookUrl: book.bookUrl,
          index: i,
        ),
    ];
    final contentDao = ReaderChapterContentDao(db);
    for (final (index, content) in [(3, goodChapterOne), (4, goodChapterTwo)]) {
      final chapter = chapters[index];
      await contentDao.saveContent(
        contentKey: ReaderChapterContentDao.contentKey(
          origin: book.origin,
          bookUrl: book.bookUrl,
          chapterUrl: chapter.url,
        ),
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapter.url,
        chapterIndex: index,
        content: content,
        updatedAt: 1,
      );
      await db.contentQualityDao.upsertQualityRecord(
        ChapterQualityRecord(
          origin: book.origin,
          bookUrl: book.bookUrl,
          chapterIndex: index,
          chapterUrl: chapter.url,
          contentHash: sha256.convert(utf8.encode(content)).toString(),
          kind: ContentQualityKind.clean,
          confidence: ContentQualityConfidence.none,
          simhash: computeSimhash(content),
          detectedAt: 1,
          updatedAt: 1,
        ),
      );
    }
    final repository = ReaderChapterRepository(
      book: book,
      initialChapters: chapters,
      bookDao: BookDao(db),
      chapterDao: ChapterDao(db),
      sourceDao: db.bookSourceDao,
      contentDao: contentDao,
      service: _Sites(
        currentContent: wrongBookChapter,
        alternativeContent: goodChapterTwo,
      ),
      localQualityBudget: const Duration(seconds: 1),
    );
    addTearDown(repository.dispose);
    final updates = <ChapterQualityUpdate>[];
    repository.qualityUpdates.addListener(() {
      final update = repository.lastQualityUpdate;
      if (update != null) updates.add(update);
    });

    // 正文先出來，不被跨書源網路驗證卡住；本機判定先帶出警示。
    final content = await repository.loadContent(5);
    expect(content.plainText, contains('江未寒'));
    expect(content.quality?.kind, ContentQualityKind.wrongBook);
    expect(content.quality?.repaired, isFalse);
    expect(content.quality?.isHighConfidence, isTrue);

    await repository.waitForQualityChecks();
    final repairedUpdate = updates.last;
    expect(repairedUpdate.chapterIndex, 5);
    expect(repairedUpdate.repaired, isTrue);
    expect(repairedUpdate.summary.displayedSourceName, '好書源');

    // 閱讀器收到自動修復通知後重載這一章：換成乾淨替代內容，位置由 runtime 保留。
    final refreshed = await repository.reloadContent(5);
    expect(refreshed.plainText, isNot(contains('江未寒')));
    expect(refreshed.plainText, contains('左拉'));
    expect(refreshed.quality?.kind, ContentQualityKind.wrongBook);
    expect(refreshed.quality?.repaired, isTrue);
    expect(refreshed.quality?.displayedSourceName, '好書源');
    expect(repository.qualityFor(5)?.displayedSourceName, '好書源');

    final stored = await contentDao.getContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapters[5].url,
      ),
    );
    expect(stored, goodChapterTwo);
    final versions = await db.contentQualityDao.getContentVersions(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(
      versions.where((v) => v.role == 'original').single.content,
      wrongBookChapter,
    );
    final snapshots = await db.contentQualityDao.getRawSnapshots(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(snapshots, hasLength(1));
  });

  test('慢書源不阻塞開章，切換章節會取消背景跨書源查詢', () async {
    final db = await _openTestDb();
    addTearDown(db.close);
    final book = _testBook();
    final chapters = _testChapters(book);
    final sites = _Sites(
      currentContent: wrongBookChapter,
      alternativeContent: goodChapterTwo,
    );
    final gate = Completer<void>();
    sites.searchGate = gate;
    addTearDown(() {
      if (!gate.isCompleted) gate.complete();
    });
    final repository = ReaderChapterRepository(
      book: book,
      initialChapters: chapters,
      bookDao: BookDao(db),
      chapterDao: ChapterDao(db),
      sourceDao: db.bookSourceDao,
      contentDao: ReaderChapterContentDao(db),
      service: sites,
      localQualityBudget: const Duration(seconds: 1),
    );
    addTearDown(repository.dispose);
    final updates = <ChapterQualityUpdate>[];
    repository.qualityUpdates.addListener(() {
      final update = repository.lastQualityUpdate;
      if (update != null) updates.add(update);
    });

    final content = await repository
        .loadContent(5)
        .timeout(const Duration(seconds: 2));
    expect(content.plainText, contains('江未寒'));
    expect(content.quality?.kind, ContentQualityKind.wrongBook);
    expect(content.quality?.confidence, ContentQualityConfidence.medium);
    expect(updates, isEmpty);

    repository.setActiveChapter(6);
    await repository.waitForQualityChecks().timeout(const Duration(seconds: 1));
    for (var i = 0; i < 50 && sites.activeSearches > 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(updates.where((update) => update.repaired), isEmpty);
    expect(sites.activeSearches, 0);
  });

  test('背景跨書源逾時仍保留本機的疑似串書提示', () async {
    final db = await _openTestDb();
    addTearDown(db.close);
    final book = _testBook();
    final chapters = _testChapters(book);
    final contentDao = ReaderChapterContentDao(db);
    final sites = _Sites(
      currentContent: wrongBookChapter,
      alternativeContent: goodChapterTwo,
    );
    final gate = Completer<void>();
    sites.searchGate = gate;
    addTearDown(() {
      if (!gate.isCompleted) gate.complete();
    });
    final integrity = ChapterIntegrityService(
      dao: db.contentQualityDao,
      contentDao: contentDao,
      sourceDao: db.bookSourceDao,
      service: sites,
      verifier: CrossSourceVerifier(
        service: sites,
        sourceDao: db.bookSourceDao,
        qualityDao: db.contentQualityDao,
        totalTimeout: const Duration(milliseconds: 150),
        sourceTimeout: const Duration(milliseconds: 150),
      ),
    );
    final repository = ReaderChapterRepository(
      book: book,
      initialChapters: chapters,
      bookDao: BookDao(db),
      chapterDao: ChapterDao(db),
      sourceDao: db.bookSourceDao,
      contentDao: contentDao,
      service: sites,
      integrityService: integrity,
      localQualityBudget: const Duration(seconds: 1),
    );
    addTearDown(repository.dispose);

    final content = await repository
        .loadContent(5)
        .timeout(const Duration(seconds: 2));
    expect(content.quality?.kind, ContentQualityKind.wrongBook);
    await repository.waitForQualityChecks().timeout(const Duration(seconds: 1));
    final summary = repository.qualityFor(5);
    expect(summary?.kind, ContentQualityKind.wrongBook);
    expect(summary?.isAbnormal, isTrue);
    expect(summary?.repaired, isFalse);
  });

  test('手動重新檢查舊快取章節：重判、保留原文版本並更新品質摘要', () async {
    final db = await _openTestDb();
    addTearDown(db.close);
    final book = _testBook();
    final chapters = _testChapters(book);
    final contentDao = ReaderChapterContentDao(db);

    Future<void> store(int index, String content) => contentDao.saveContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapters[index].url,
      ),
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterUrl: chapters[index].url,
      chapterIndex: index,
      content: content,
      updatedAt: 1,
    );

    final noisy = goodChapterOne
        .replaceAll('，', '\u200B，')
        .replaceAll('。', '\u200B。');
    await store(3, goodChapterOne);
    await store(4, goodChapterTwo);
    await store(5, noisy);
    // 舊快取：先前的品質紀錄還是 clean（內容雜湊是舊版正文）。
    await db.contentQualityDao.upsertQualityRecord(
      ChapterQualityRecord(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterIndex: 5,
        chapterUrl: chapters[5].url,
        contentHash: sha256.convert(utf8.encode(goodChapterOne)).toString(),
        kind: ContentQualityKind.clean,
        confidence: ContentQualityConfidence.none,
        simhash: computeSimhash(goodChapterOne),
        detectedAt: 1,
        updatedAt: 1,
      ),
    );

    final sites = _Sites(
      currentContent: goodChapterOne,
      alternativeContent: goodChapterTwo,
    );
    final repository = ReaderChapterRepository(
      book: book,
      initialChapters: chapters,
      bookDao: BookDao(db),
      chapterDao: ChapterDao(db),
      sourceDao: db.bookSourceDao,
      contentDao: contentDao,
      service: sites,
      localQualityBudget: const Duration(seconds: 1),
    );
    addTearDown(repository.dispose);
    final updates = <ChapterQualityUpdate>[];
    repository.qualityUpdates.addListener(() {
      final update = repository.lastQualityUpdate;
      if (update != null) updates.add(update);
    });

    final outcome = await repository.recheckChapter(5);

    expect(outcome.summary.kind, ContentQualityKind.antiTheft);
    expect(outcome.summary.confidence, ContentQualityConfidence.high);
    expect(outcome.summary.hasOriginal, isTrue);
    expect(outcome.summary.hasRawSnapshot, isFalse);
    expect(outcome.repairedNow, isFalse);
    expect(sites.activeSearches, 0);
    expect(updates, hasLength(1));
    expect(updates.single.chapterIndex, 5);
    expect(updates.single.summary.kind, ContentQualityKind.antiTheft);
    expect(
      await contentDao.getContent(
        contentKey: ReaderChapterContentDao.contentKey(
          origin: book.origin,
          bookUrl: book.bookUrl,
          chapterUrl: chapters[5].url,
        ),
      ),
      noisy,
    );
    final versions = await db.contentQualityDao.getContentVersions(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(
      versions.where((version) => version.role == 'original').single.content,
      noisy,
    );
    final record = await db.contentQualityDao.getQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(record?.kind, ContentQualityKind.antiTheft);
  });

  test('手動重新檢查沒有已存正文或已取消時給出可處理錯誤', () async {
    final db = await _openTestDb();
    addTearDown(db.close);
    final book = _testBook();
    final chapters = _testChapters(book);
    final contentDao = ReaderChapterContentDao(db);
    final sites = _Sites(
      currentContent: goodChapterOne,
      alternativeContent: goodChapterTwo,
    );
    final repository = ReaderChapterRepository(
      book: book,
      initialChapters: chapters,
      bookDao: BookDao(db),
      chapterDao: ChapterDao(db),
      sourceDao: db.bookSourceDao,
      contentDao: contentDao,
      service: sites,
    );
    addTearDown(repository.dispose);

    await expectLater(
      repository.recheckChapter(5),
      throwsA(isA<ReaderContentUnavailableException>()),
    );

    await contentDao.saveContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapters[5].url,
      ),
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterUrl: chapters[5].url,
      chapterIndex: 5,
      content: goodChapterOne,
      updatedAt: 1,
    );
    final token = CancelToken()..cancel('測試取消');
    await expectLater(
      repository.recheckChapter(5, cancelToken: token),
      throwsA(isA<ChapterCheckCancelledException>()),
    );
  });

  test('手動重新檢查逾時會回報可重試的錯誤', () async {
    final db = await _openTestDb();
    addTearDown(db.close);
    final book = _testBook();
    final chapters = _testChapters(book);
    final contentDao = ReaderChapterContentDao(db);
    Future<void> store(int index, String content) => contentDao.saveContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapters[index].url,
      ),
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterUrl: chapters[index].url,
      chapterIndex: index,
      content: content,
      updatedAt: 1,
    );

    await store(3, goodChapterOne);
    await store(4, goodChapterTwo);
    await store(5, wrongBookChapter);
    final sites = _Sites(
      currentContent: wrongBookChapter,
      alternativeContent: goodChapterOne,
    );
    final gate = Completer<void>();
    sites.searchGate = gate;
    final repository = ReaderChapterRepository(
      book: book,
      initialChapters: chapters,
      bookDao: BookDao(db),
      chapterDao: ChapterDao(db),
      sourceDao: db.bookSourceDao,
      contentDao: contentDao,
      service: sites,
      localQualityBudget: const Duration(seconds: 1),
    );
    addTearDown(() {
      if (!gate.isCompleted) gate.complete();
      repository.dispose();
    });

    await expectLater(
      repository.recheckChapter(5, timeout: const Duration(milliseconds: 50)),
      throwsA(
        isA<ChapterRepairException>().having(
          (error) => error.message,
          'message',
          contains('逾時'),
        ),
      ),
    );
  });
}
