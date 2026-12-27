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
import 'package:night_reader/core/models/book/reader_chapter_content.dart';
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
    // 模擬已讀過並檢查過的章節（強指紋只採用有品質紀錄的樣本）。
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
        detectedAt: now.millisecondsSinceEpoch,
        updatedAt: now.millisecondsSinceEpoch,
      ),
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

  test('弱指紋（早期章節）經跨書源確認有乾淨替代章時自動換用並保留原文', () async {
    final book = _book();
    final chapter = _chapter(book, 0);
    // 尚未快取任何正常章節，指紋只有書名／作者／簡介。
    final outcome = await service.inspectChapter(
      book: book,
      chapter: chapter,
      chapterIndex: 0,
      chapterCount: 10,
      content: wrongBookChapter,
      rawSnapshot: null,
    );

    expect(outcome.verification?.confirmed, isTrue);
    expect(outcome.repairedNow, isTrue);
    expect(outcome.content, goodChapterTwo);
    expect(outcome.summary.kind, ContentQualityKind.wrongBook);
    expect(outcome.summary.isAbnormal, isTrue);
    expect(outcome.summary.repaired, isTrue);
    expect(outcome.summary.displayedSourceName, '好書源');
    final stored = await db.readerChapterContentDao.getContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapter.url,
      ),
    );
    expect(stored, goodChapterTwo);
    final versions = await db.contentQualityDao.getContentVersions(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 0,
    );
    expect(
      versions.any(
        (v) => v.role == 'original' && v.content == wrongBookChapter,
      ),
      isTrue,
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

  test('弱指紋下，流暢的混合串書正文仍標成疑似串書，沒有替代源也不靜默', () async {
    final book = _book();
    sites.returnAlternative = false;
    final outcome = await service.inspectChapter(
      book: book,
      chapter: _chapter(book, 5),
      chapterIndex: 5,
      chapterCount: 10,
      content: mixedContaminationChapter,
    );
    expect(outcome.summary.kind, ContentQualityKind.wrongBook);
    expect(outcome.summary.isHighConfidence, isFalse);
    expect(outcome.summary.isAbnormal, isTrue);
    expect(outcome.repairedNow, isFalse);
    expect(outcome.content, mixedContaminationChapter);
    expect(outcome.summary.reasons.join('；'), contains('江未寒'));
  });

  test('跨書源驗證逾時仍保留本機的串書警告，且不會拖過總預算', () async {
    final book = _book();
    sites.gate = Completer<void>();
    final quick = ChapterIntegrityService(
      dao: db.contentQualityDao,
      contentDao: db.readerChapterContentDao,
      sourceDao: db.bookSourceDao,
      service: sites,
      clock: () => now,
      verifier: CrossSourceVerifier(
        service: sites,
        sourceDao: db.bookSourceDao,
        qualityDao: db.contentQualityDao,
        clock: () => now,
        totalTimeout: const Duration(milliseconds: 120),
        sourceTimeout: const Duration(milliseconds: 120),
      ),
    );
    final watch = Stopwatch()..start();
    final outcome = await quick.inspectChapter(
      book: book,
      chapter: _chapter(book, 5),
      chapterIndex: 5,
      chapterCount: 10,
      content: mixedContaminationChapter,
    );
    watch.stop();
    sites.gate!.complete();
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    expect(outcome.summary.kind, ContentQualityKind.wrongBook);
    expect(outcome.summary.isAbnormal, isTrue);
    expect(outcome.summary.confidence, ContentQualityConfidence.medium);
    expect(outcome.repairedNow, isFalse);
    expect(outcome.verification?.confirmed ?? false, isFalse);
  });

  test('正常章節、短章節與本地書不會被指紋誤判成串書', () async {
    final book = _book();
    final normal = await service.inspectChapter(
      book: book,
      chapter: _chapter(book, 5),
      chapterIndex: 5,
      chapterCount: 10,
      content: goodChapterOne,
      enableCrossSource: false,
      allowAutoRepair: false,
    );
    expect(normal.summary.isWrongBookLike, isFalse);

    final short = await service.inspectChapter(
      book: book,
      chapter: _chapter(book, 6),
      chapterIndex: 6,
      chapterCount: 10,
      content: mixedContaminationChapter.substring(0, 120),
      enableCrossSource: false,
      allowAutoRepair: false,
    );
    expect(short.summary.isWrongBookLike, isFalse);

    final localBook = Book(
      bookUrl: 'local:///book.txt',
      origin: 'local',
      originName: '本地書',
      name: '文豪1879：独行法兰西',
      author: '青山',
      intro: '1879年的巴黎，年輕作家在法蘭西文壇奮鬥，與雨果、左拉相遇。',
      totalChapterNum: 10,
    );
    final local = await service.inspectChapter(
      book: localBook,
      chapter: _chapter(localBook, 5),
      chapterIndex: 5,
      chapterCount: 10,
      content: mixedContaminationChapter,
      enableCrossSource: false,
      allowAutoRepair: false,
    );
    expect(local.summary.isWrongBookLike, isFalse);
    expect(local.summary.isAbnormal, isFalse);
  });

  test('指紋只讀有限章節並快取，不會每次開書全量掃描快取章節', () async {
    final book = _book();
    for (var i = 0; i < 60; i++) {
      await store(book, i, goodChapterOne);
    }
    final spy = _SpyContentDao(db);
    final spyService = ChapterIntegrityService(
      dao: db.contentQualityDao,
      contentDao: spy,
      sourceDao: db.bookSourceDao,
      service: sites,
      clock: () => now,
    );
    now = now.add(const Duration(seconds: 1));
    final first = await spyService.fingerprintFor(book, excludeChapterIndex: 5);
    final scanCount = spy.boundedReadyQueries + spy.unboundedReadyQueries;
    expect(first.hasStrongSamples, isTrue);
    expect(spy.unboundedReadyQueries, 0);
    expect(spy.boundedReadyQueries, greaterThan(0));

    final second = await spyService.fingerprintFor(
      book,
      excludeChapterIndex: 5,
    );
    expect(second.sampleCount, first.sampleCount);
    expect(spy.boundedReadyQueries + spy.unboundedReadyQueries, scanCount);
    expect(spy.unboundedReadyQueries, 0);
  });

  test('沒對上書名或簡介的舊 clean 章節不會互相污染指紋', () async {
    final book = _book();
    final variantA = mixedContaminationChapter
        .replaceAll('江未寒', '沈青崖')
        .replaceAll('林初夏', '顾白露')
        .replaceAll('云弈峰', '陆长歌')
        .replaceAll('苏若雪', '谢寒衣')
        .replaceAll('叶辰', '萧远山')
        .replaceAll('庄天', '韩牧野');
    final variantB = mixedContaminationChapter
        .replaceAll('江未寒', '程砚秋')
        .replaceAll('林初夏', '温如晦')
        .replaceAll('云弈峰', '霍去尘')
        .replaceAll('苏若雪', '柳寒烟')
        .replaceAll('叶辰', '裴照野')
        .replaceAll('庄天', '顾长风');
    // 這些章節雖然有舊的 clean 紀錄，但完全沒出現書名／簡介裡的詞，
    // 不能拿來當強指紋樣本，否則同源的串書章節會互相認證成正常。
    await store(book, 3, variantA);
    await store(book, 4, variantB);
    final outcome = await service.inspectChapter(
      book: book,
      chapter: _chapter(book, 5),
      chapterIndex: 5,
      chapterCount: 10,
      content: mixedContaminationChapter,
      enableCrossSource: false,
      allowAutoRepair: false,
    );
    expect(outcome.summary.kind, ContentQualityKind.wrongBook);
    expect(outcome.summary.confidence, ContentQualityConfidence.medium);
  });

  test('批次重新檢查會重判舊 clean 快取、回報進度並保留原文', () async {
    final book = _book();
    await store(book, 3, goodChapterOne);
    await store(book, 4, goodChapterTwo);
    final noisy = cleanNoiseFreeChapter
        .replaceAll('，', '\u200B，')
        .replaceAll('。', '\u200B。');
    await store(book, 5, wrongBookChapter);
    // 正文換成防盜注入，但品質紀錄還是舊的 clean（模擬舊快取章節）。
    final chapter5 = _chapter(book, 5);
    await db.readerChapterContentDao.saveContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapter5.url,
      ),
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterUrl: chapter5.url,
      chapterIndex: 5,
      content: noisy,
      updatedAt: now.millisecondsSinceEpoch + 1,
    );

    final progress = <ChapterBatchCheckProgress>[];
    final result = await service.recheckStoredChapters(
      book,
      onProgress: progress.add,
    );

    expect(result.cancelled, isFalse);
    expect(result.checked, 3);
    expect(result.total, 3);
    expect(result.overview.abnormalCount, 1);
    final abnormal = result.overview.items.single;
    expect(abnormal.chapterIndex, 5);
    expect(abnormal.kind, ContentQualityKind.antiTheft);
    expect(abnormal.hasOriginal, isTrue);
    expect(progress.map((p) => (p.completed, p.total)).toList(), [
      (0, 3),
      (1, 3),
      (2, 3),
      (3, 3),
    ]);
    final record = await db.contentQualityDao.getQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(record?.kind, ContentQualityKind.antiTheft);
    final versions = await db.contentQualityDao.getContentVersions(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(versions.where((v) => v.role == 'original').single.content, noisy);
  });

  test('批次重新檢查可取消，保留已檢查部分的結果', () async {
    final book = _book();
    await store(book, 3, goodChapterOne);
    await store(book, 4, goodChapterTwo);
    await store(book, 5, goodChapterOne);
    final cancel = CancelToken();
    final result = await service.recheckStoredChapters(
      book,
      cancelToken: cancel,
      onProgress: (progress) {
        if (progress.completed == 1) cancel.cancel('stop');
      },
    );
    expect(result.cancelled, isTrue);
    expect(result.checked, 1);
    expect(result.total, 3);
  });
}

class _SpyContentDao extends ReaderChapterContentDao {
  _SpyContentDao(super.db);

  int unboundedReadyQueries = 0;
  int boundedReadyQueries = 0;

  @override
  Future<List<ReaderChapterContentEntry>> getReadyEntriesByBook({
    required String origin,
    required String bookUrl,
    int? minChapterIndex,
    int? maxChapterIndex,
    int? limit,
    bool newestFirst = false,
  }) {
    if (minChapterIndex == null && maxChapterIndex == null && limit == null) {
      unboundedReadyQueries += 1;
    } else {
      boundedReadyQueries += 1;
    }
    return super.getReadyEntriesByBook(
      origin: origin,
      bookUrl: bookUrl,
      minChapterIndex: minChapterIndex,
      maxChapterIndex: maxChapterIndex,
      limit: limit,
      newestFirst: newestFirst,
    );
  }
}
