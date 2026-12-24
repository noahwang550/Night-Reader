import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/book_fingerprint.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/core/content_quality/cross_source_verifier.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source/book_source_service.dart';

class _WaitSites extends BookSourceService {
  _WaitSites({required this.delay});

  final Duration delay;
  int active = 0;
  int maxActive = 0;
  int searches = 0;

  @override
  Future<List<SearchBook>> searchBooks(
    BookSource source,
    String key, {
    int page = 1,
    bool Function(String name, String author)? filter,
    bool Function(int size)? shouldBreak,
    CancelToken? cancelToken,
  }) async {
    active += 1;
    if (active > maxActive) maxActive = active;
    searches += 1;
    try {
      await _wait(Future<void>.delayed(delay), cancelToken);
      return const <SearchBook>[];
    } finally {
      active -= 1;
    }
  }

  Future<void> _wait(Future<void> work, CancelToken? token) async {
    if (token == null) {
      await work;
      return;
    }
    if (token.isCancelled) throw _cancelled(token);
    final done = Completer<void>();
    unawaited(
      token.whenCancel.then((_) {
        if (!done.isCompleted) done.complete();
      }),
    );
    await Future.any<void>([work, done.future]);
    if (token.isCancelled) throw _cancelled(token);
  }

  DioException _cancelled(CancelToken token) => DioException(
    requestOptions: RequestOptions(path: ''),
    type: DioExceptionType.cancel,
    error: token.cancelError,
  );
}

Book _book() => Book(
  bookUrl: 'https://bad.example/book/1',
  name: '文豪1879：独行法兰西',
  author: '青山',
  origin: 'https://bad.example',
  intro: '1879年的巴黎，年輕作家在法蘭西文壇奮鬥，與雨果、左拉相遇。',
);

const _current =
    '夜色沉沉，江未寒站在码头上，望着远处忽明忽暗的灯火。'
    '林初夏握着信笺，压低声音说云弈峰已经带人先走了，我们不能再等。';

void main() {
  late AppDatabase db;
  late _WaitSites sites;
  final now = DateTime(2026, 12, 23, 12);

  Future<void> seedSources(int count) async {
    await db.bookSourceDao.upsertAll([
      BookSource(bookSourceUrl: 'https://bad.example', bookSourceName: '舊書源'),
      for (var i = 0; i < count; i++)
        BookSource(
          bookSourceUrl: 'https://s$i.example',
          bookSourceName: '書源$i',
        ),
    ]);
  }

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  CrossSourceVerifier verifier({
    Duration totalTimeout = const Duration(seconds: 2),
    Duration sourceTimeout = const Duration(seconds: 2),
  }) => CrossSourceVerifier(
    service: sites,
    sourceDao: db.bookSourceDao,
    qualityDao: db.contentQualityDao,
    clock: () => now,
    totalTimeout: totalTimeout,
    sourceTimeout: sourceTimeout,
    maxConcurrentSources: 2,
  );

  test('跨書源驗證最多同時查 2 個書源', () async {
    await seedSources(6);
    sites = _WaitSites(delay: const Duration(milliseconds: 40));
    final book = _book();
    final fingerprint = buildBookFingerprint(
      name: book.name,
      author: book.author,
      intro: book.intro ?? '',
      goodChapters: const [],
    );
    final result = await verifier().verify(
      book: book,
      chapterIndex: 10,
      chapterTitle: '第11章',
      chapterCount: 20,
      currentContent: _current,
      fingerprint: fingerprint,
      currentAssessment: const ContentQualityAssessment(
        kind: ContentQualityKind.wrongBook,
        confidence: ContentQualityConfidence.medium,
        flags: {},
        reasons: [],
      ),
    );
    expect(sites.searches, 6);
    expect(sites.maxActive, lessThanOrEqualTo(2));
    expect(result.status, isNot(ChapterVerificationStatus.confirmedWrongBook));
  });

  test('跨書源驗證有嚴格總預算，逾時很快返回並只快取短時間', () async {
    await seedSources(4);
    sites = _WaitSites(delay: const Duration(seconds: 5));
    final book = _book();
    final fingerprint = buildBookFingerprint(
      name: book.name,
      author: book.author,
      intro: book.intro ?? '',
      goodChapters: const [],
    );
    final stopwatch = Stopwatch()..start();
    final result =
        await verifier(
          totalTimeout: const Duration(milliseconds: 150),
          sourceTimeout: const Duration(seconds: 5),
        ).verify(
          book: book,
          chapterIndex: 10,
          chapterTitle: '第11章',
          chapterCount: 20,
          currentContent: _current,
          fingerprint: fingerprint,
          currentAssessment: const ContentQualityAssessment(
            kind: ContentQualityKind.wrongBook,
            confidence: ContentQualityConfidence.medium,
            flags: {},
            reasons: [],
          ),
        );
    stopwatch.stop();
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
    expect(result.status, isNot(ChapterVerificationStatus.confirmedWrongBook));
    final cacheKey = CrossSourceVerifier.cacheKeyFor(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 10,
      content: _current,
    );
    final cached = await db.contentQualityDao.getVerificationCache(cacheKey);
    expect(cached, isNotNull);
    expect(
      cached!.expiresAt.difference(now),
      lessThan(const Duration(hours: 1)),
    );
  });

  test('取消跨書源驗證會中止查詢且不寫入快取', () async {
    await seedSources(3);
    sites = _WaitSites(delay: const Duration(seconds: 5));
    final book = _book();
    final fingerprint = buildBookFingerprint(
      name: book.name,
      author: book.author,
      intro: book.intro ?? '',
      goodChapters: const [],
    );
    final cancelToken = CancelToken();
    final stopwatch = Stopwatch()..start();
    final future = verifier().verify(
      book: book,
      chapterIndex: 10,
      chapterTitle: '第11章',
      chapterCount: 20,
      currentContent: _current,
      fingerprint: fingerprint,
      currentAssessment: const ContentQualityAssessment(
        kind: ContentQualityKind.wrongBook,
        confidence: ContentQualityConfidence.medium,
        flags: {},
        reasons: [],
      ),
      cancelToken: cancelToken,
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
    cancelToken.cancel('leave chapter');
    final result = await future;
    stopwatch.stop();
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
    expect(result.status, ChapterVerificationStatus.skipped);
    final cacheKey = CrossSourceVerifier.cacheKeyFor(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 10,
      content: _current,
    );
    expect(await db.contentQualityDao.getVerificationCache(cacheKey), isNull);
  });
}
