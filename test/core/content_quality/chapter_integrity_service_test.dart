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
import 'package:night_reader/core/database/dao/reader_chapter_content_dao.dart';
import 'package:night_reader/core/engine/web_book/content_fetch_snapshot.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source/book_source_service.dart';

import 'content_quality_fixtures.dart';

class _FakeSites extends BookSourceService {
  _FakeSites({required this.alternativeContent});

  final String alternativeContent;
  int searches = 0;
  int contentFetches = 0;
  bool returnAlternative = true;
  Completer<void>? gate;

  @override
  Future<List<SearchBook>> searchBooks(
    BookSource source,
    String key, {
    int page = 1,
    bool Function(String name, String author)? filter,
    bool Function(int size)? shouldBreak,
    CancelToken? cancelToken,
  }) async {
    searches += 1;
    await gate?.future;
    if (!returnAlternative) return const [];
    return [
      SearchBook(
        bookUrl: '${source.bookSourceUrl}/book',
        name: key,
        author: '青山',
        origin: source.bookSourceUrl,
        originName: source.bookSourceName,
        type: 0,
      ),
    ];
  }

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
  }) async {
    contentFetches += 1;
    return alternativeContent;
  }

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
          pageUrl: '${source.bookSourceUrl}/raw',
          body: '<div id="content">$content</div>',
        ),
      ],
    );
  }
}

Book _book({String origin = 'https://bad.example'}) => Book(
  bookUrl: '$origin/book/1',
  origin: origin,
  originName: '舊書源',
  name: '文豪1879：独行法兰西',
  author: '青山',
  intro: '1879年的巴黎，年輕作家在法蘭西文壇奮鬥，與雨果、左拉相遇。',
  totalChapterNum: 10,
);

BookChapter _chapter(Book book, int index) => BookChapter(
  url: '${book.origin}/ch/$index',
  title: '第${index + 1}章',
  bookUrl: book.bookUrl,
  index: index,
);

void main() {
  late AppDatabase db;
  late _FakeSites sites;
  late ChapterIntegrityService service;
  late DateTime now;

  setUp(() async {
    now = DateTime(2026, 12, 23, 12);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sites = _FakeSites(alternativeContent: goodChapterTwo);
    await db.bookSourceDao.upsertAll([
      BookSource(bookSourceUrl: 'https://bad.example', bookSourceName: '舊書源'),
      BookSource(bookSourceUrl: 'https://good.example', bookSourceName: '好書源'),
    ]);
    service = ChapterIntegrityService(
      dao: db.contentQualityDao,
      contentDao: db.readerChapterContentDao,
      sourceDao: db.bookSourceDao,
      service: sites,
      clock: () => now,
    );
  });

  tearDown(() => db.close());

  Future<void> store(Book book, int index, String content) async {
    final chapter = _chapter(book, index);
    await db.readerChapterContentDao.saveContent(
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
      updatedAt: now.millisecondsSinceEpoch,
    );
  }

  test('高信心串書：跨書源驗證後自動換源、保留原文與原始 HTML、記下來源品質', () async {
    final book = _book();
    await store(book, 3, goodChapterOne);
    await store(book, 4, goodChapterTwo);
    final chapter = _chapter(book, 5);
    final raw = ContentFetchSnapshot(
      content: wrongBookChapter,
      pages: [FetchedRawPage(pageUrl: chapter.url, body: '<p>原始頁面</p>')],
    );

    final outcome = await service.inspectChapter(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
      chapterCount: 10,
      content: wrongBookChapter,
      rawSnapshot: raw,
    );

    expect(outcome.repairedNow, isTrue);
    expect(outcome.content, goodChapterTwo);
    expect(outcome.summary.kind, ContentQualityKind.wrongBook);
    expect(outcome.summary.repaired, isTrue);
    expect(outcome.summary.displayedSourceName, '好書源');
    expect(outcome.summary.hasOriginal, isTrue);
    expect(outcome.summary.hasRawSnapshot, isTrue);

    final stored = await db.readerChapterContentDao.getContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapter.url,
      ),
    );
    expect(stored, goodChapterTwo);
    expect(
      await service.getOriginalContent(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterIndex: 5,
      ),
      wrongBookChapter,
    );
    final snapshots = await service.rawSnapshotsFor(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(snapshots, hasLength(1));
    expect(snapshots.single.body, '<p>原始頁面</p>');
    expect(snapshots.single.expiresAt, greaterThan(now.millisecondsSinceEpoch));

    final stat = await db.contentQualityDao.getSourceQualityStat(
      sourceOrigin: 'https://bad.example',
      scopeBookUrl: book.bookUrl,
    );
    expect(stat?.mismatchCount, 1);
    expect(stat?.status, 'degraded');
    // 快取寫入後，同一內容再驗證不會再搜一次。
    final searchesBefore = sites.searches;
    final cached = await service.verifyChapter(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
      content: wrongBookChapter,
      chapterCount: 10,
    );
    expect(cached.verification.usedCache, isTrue);
    expect(cached.verification.confirmed, isTrue);
    expect(sites.searches, searchesBefore);

    // 還原原始內容後會重新標成異常，不再說已修復。
    final restored = await service.restoreOriginal(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
    );
    expect(restored.content, wrongBookChapter);
    expect(restored.summary.repaired, isFalse);
    expect(restored.summary.kind.isWrongBookLike, isTrue);
  });

  test('中等信心（早期弱指紋）不自動覆蓋，仍保留警示與替代內容', () async {
    final book = _book();
    final chapter = _chapter(book, 0);
    final outcome = await service.inspectChapter(
      book: book,
      chapter: chapter,
      chapterIndex: 0,
      chapterCount: 10,
      content: wrongBookChapter,
      rawSnapshot: null,
    );

    expect(outcome.repairedNow, isFalse);
    expect(outcome.content, wrongBookChapter);
    expect(outcome.summary.isAbnormal, isTrue);
    expect(outcome.summary.repaired, isFalse);
    expect(outcome.verification?.confirmed, isTrue);
    final stored = await db.readerChapterContentDao.getContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapter.url,
      ),
    );
    // 沒存內容時不會被測試寫入，確認服務沒有寫入替代內容。
    expect(stored, isNull);
    expect(
      await db.readerChapterContentDao.getContent(
        contentKey: ReaderChapterContentDao.contentKey(
          origin: book.origin,
          bookUrl: book.bookUrl,
          chapterUrl: chapter.url,
        ),
      ),
      isNull,
    );
  });

  test('沒有替代書源時保留警告、不把壞內容當正常', () async {
    sites.returnAlternative = false;
    final book = _book();
    await store(book, 3, goodChapterOne);
    await store(book, 4, goodChapterTwo);
    final chapter = _chapter(book, 5);
    final outcome = await service.inspectChapter(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
      chapterCount: 10,
      content: wrongBookChapter,
    );
    expect(outcome.repairedNow, isFalse);
    expect(outcome.summary.kind, ContentQualityKind.wrongBook);
    expect(outcome.summary.isHighConfidence, isTrue);
    expect(
      outcome.verification?.status,
      ChapterVerificationStatus.noAlternative,
    );
    expect(outcome.content, wrongBookChapter);
  });

  test('手動換源取本章保留原文、寫入替代來源與版本', () async {
    final book = _book();
    final chapter = _chapter(book, 5);
    await store(book, 5, wrongBookChapter);
    final outcome = await service.fetchFromAlternative(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
      currentContent: wrongBookChapter,
      chapterCount: 10,
      requireConfirmation: false,
    );
    expect(outcome.repairedNow, isTrue);
    expect(outcome.content, goodChapterTwo);
    expect(
      await service.getOriginalContent(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterIndex: 5,
      ),
      wrongBookChapter,
    );
    final versions = await db.contentQualityDao.getContentVersions(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(versions.map((v) => v.role), containsAll(['original', 'repair']));
  });

  test('重新抓取會先留下重抓前版本，成功後更新顯示內容', () async {
    final book = _book();
    await store(book, 3, goodChapterOne);
    await store(book, 4, goodChapterTwo);
    final chapter = _chapter(book, 5);
    await store(book, 5, wrongBookChapter);
    await service.inspectChapter(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
      content: wrongBookChapter,
      allowAutoRepair: false,
      enableCrossSource: false,
    );
    // 測試用的假書源抓到好內容。
    final outcome = await service.refetchFromCurrentSource(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
      previousContent: wrongBookChapter,
    );
    expect(outcome.content, goodChapterTwo);
    expect(outcome.summary.isAbnormal, isFalse);
    final latest = await db.contentQualityDao.getLatestVersion(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
      role: 'pre_refetch',
    );
    expect(latest?.content, wrongBookChapter);
  });

  test('安全清理先預覽、可套用與還原，原始內容不被銷毀', () async {
    final book = _book();
    final chapter = _chapter(book, 5);
    final dirty =
        '第一段正文。\u200B\u200B\n'
        '請記住本站最新網址，第一時間閱讀後續章節。\n'
        '${goodChapterTwo.substring(0, 120)}\n'
        '請記住本站最新網址，第一時間閱讀後續章節。\n'
        '請記住本站最新網址，第一時間閱讀後續章節。\n';
    await store(book, 5, dirty);
    final inspected = await service.inspectChapter(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
      content: dirty,
      allowAutoRepair: false,
      enableCrossSource: false,
    );
    expect(inspected.summary.isAbnormal, isTrue);

    final plan = service.previewCleanup(dirty);
    expect(plan.changed, isTrue);
    final applied = await service.applySafeCleanup(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
      plan: plan,
    );
    expect(applied.content, plan.cleaned);
    expect(applied.summary.repaired, isTrue);

    final undone = await service.undoSafeCleanup(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
    );
    expect(undone.content, dirty);
    expect(
      await service.getOriginalContent(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterIndex: 5,
      ),
      dirty,
    );
    final versions = await db.contentQualityDao.getContentVersions(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(
      versions.map((v) => v.role),
      containsAll(['original', 'pre_cleanup']),
    );
  });

  test('重複串書兩次後書源被降級／隔離，且不再當替代來源', () async {
    await db.contentQualityDao.recordSourceMismatch(
      sourceOrigin: 'https://bad.example',
      bookUrl: 'https://bad.example/book/1',
      now: now,
    );
    await db.contentQualityDao.recordSourceMismatch(
      sourceOrigin: 'https://bad.example',
      bookUrl: 'https://bad.example/book/1',
      now: now,
    );
    final stat = await db.contentQualityDao.getSourceQualityStat(
      sourceOrigin: 'https://bad.example',
      scopeBookUrl: 'https://bad.example/book/1',
    );
    expect(stat?.mismatchCount, 2);
    expect(stat?.status, 'quarantined');
    expect(
      await service.isSourceQuarantined(
        'https://bad.example',
        'https://bad.example/book/1',
      ),
      isTrue,
    );
  });

  test('同書重複章節會被標成 duplicate', () async {
    final book = _book();
    await store(book, 3, goodChapterOne);
    await service.inspectChapter(
      book: book,
      chapter: _chapter(book, 3),
      chapterIndex: 3,
      content: goodChapterOne,
      allowAutoRepair: false,
      enableCrossSource: false,
    );
    final outcome = await service.inspectChapter(
      book: book,
      chapter: _chapter(book, 4),
      chapterIndex: 4,
      content: goodChapterOne,
      allowAutoRepair: false,
      enableCrossSource: false,
    );
    expect(outcome.summary.kind, ContentQualityKind.duplicate);
    expect(outcome.summary.isAbnormal, isTrue);
  });

  test('同時存有原始頁面時，到期清理只刪過期快照', () async {
    final book = _book();
    await service.inspectChapter(
      book: book,
      chapter: _chapter(book, 5),
      chapterIndex: 5,
      content: wrongBookChapter,
      rawSnapshot: ContentFetchSnapshot(
        content: wrongBookChapter,
        pages: [FetchedRawPage(pageUrl: 'https://bad.example/p', body: 'html')],
      ),
      allowAutoRepair: false,
      enableCrossSource: false,
    );
    final before = await service.rawSnapshotsFor(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(before, hasLength(1));
    await service.purgeExpired(now: now.add(const Duration(days: 8)));
    final after = await service.rawSnapshotsFor(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(after, isEmpty);
  });

  test('目前內容符合指紋時跨書源驗證回 currentLikelyGood', () async {
    final book = _book();
    final chapter = _chapter(book, 5);
    final fingerprint = await service.fingerprintFor(
      book,
      excludeChapterIndex: 5,
    );
    // 先把好章節寫進去，指紋才夠強。
    expect(fingerprint.sampleCount, 0);
    await store(book, 3, goodChapterOne);
    await store(book, 4, goodChapterTwo);
    final strong = await service.fingerprintFor(book, excludeChapterIndex: 5);
    expect(strong.hasStrongSamples, isTrue);
    final result = await service.verifier.verify(
      book: book,
      chapterIndex: 5,
      chapterTitle: chapter.title,
      chapterCount: 10,
      currentContent: goodChapterOne,
      fingerprint: strong,
      currentAssessment: const ContentQualityAssessment(
        kind: ContentQualityKind.clean,
        confidence: ContentQualityConfidence.none,
      ),
    );
    expect(result.status, ChapterVerificationStatus.currentLikelyGood);
    expect(result.alternatives, isNotEmpty);
    final cached = await service.verifier.verify(
      book: book,
      chapterIndex: 5,
      chapterTitle: chapter.title,
      chapterCount: 10,
      currentContent: goodChapterOne,
      fingerprint: strong,
      currentAssessment: const ContentQualityAssessment(
        kind: ContentQualityKind.clean,
        confidence: ContentQualityConfidence.none,
      ),
    );
    expect(cached.usedCache, isTrue);
  });

  test('被隔離的替代書源不會被跨書源驗證拿來用', () async {
    final book = _book();
    await store(book, 3, goodChapterOne);
    await store(book, 4, goodChapterTwo);
    await db.contentQualityDao.upsertSourceQualityStat(
      sourceOrigin: 'https://good.example',
      scopeBookUrl: book.bookUrl,
      mismatchCount: 3,
      verifiedCount: 0,
      lastMismatchAt: now.millisecondsSinceEpoch,
      quarantinedUntil: now
          .add(const Duration(hours: 24))
          .millisecondsSinceEpoch,
      status: 'quarantined',
      updatedAt: now.millisecondsSinceEpoch,
    );
    final chapter = _chapter(book, 5);
    final outcome = await service.inspectChapter(
      book: book,
      chapter: chapter,
      chapterIndex: 5,
      chapterCount: 10,
      content: wrongBookChapter,
    );
    expect(outcome.repairedNow, isFalse);
    expect(
      outcome.verification?.status,
      ChapterVerificationStatus.noAlternative,
    );
    expect(outcome.content, wrongBookChapter);
  });

  test('跨書重複內容會被偵測成 duplicate 並保留原因', () async {
    final hash = sha256.convert(utf8.encode(wrongBookChapter)).toString();
    await db.contentQualityDao.upsertQualityRecord(
      ChapterQualityRecord(
        origin: 'https://other.example',
        bookUrl: 'https://other.example/book/9',
        chapterIndex: 12,
        chapterUrl: 'https://other.example/ch/12',
        contentHash: hash,
        kind: ContentQualityKind.clean,
        confidence: ContentQualityConfidence.none,
        simhash: computeSimhash(wrongBookChapter),
        detectedAt: 1,
        updatedAt: 1,
      ),
    );
    final book = _book();
    final outcome = await service.inspectChapter(
      book: book,
      chapter: _chapter(book, 5),
      chapterIndex: 5,
      chapterCount: 10,
      content: wrongBookChapter,
      enableCrossSource: false,
      allowAutoRepair: false,
    );
    expect(outcome.summary.kind, ContentQualityKind.duplicate);
    expect(outcome.summary.isHighConfidence, isTrue);
    expect(outcome.summary.reasons.join('；'), contains('其他書籍'));
  });

  test('CrossSourceVerifier 快取 key 跟內容雜湊有關', () {
    final a = CrossSourceVerifier.cacheKeyFor(
      origin: 'o',
      bookUrl: 'b',
      chapterIndex: 1,
      content: '甲',
    );
    final b = CrossSourceVerifier.cacheKeyFor(
      origin: 'o',
      bookUrl: 'b',
      chapterIndex: 1,
      content: '乙',
    );
    expect(a, isNot(b));
  });
}
