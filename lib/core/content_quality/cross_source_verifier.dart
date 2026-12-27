import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/dao/content_quality_dao.dart';
import 'package:night_reader/core/diagnostics/app_log_service.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/book/chapter_alignment.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source/book_source_service.dart';
import 'package:night_reader/core/source/chapter_content_kind.dart';
import 'package:night_reader/core/source_switch/same_book.dart';
import 'package:night_reader/core/source_switch/source_switch_service.dart';

import 'book_fingerprint.dart';
import 'content_quality.dart';
import 'content_quality_detector.dart';
import 'duplicate_text_detector.dart';

/// 跨書源驗證：用既有的多書源搜尋找同一本書、對齊同一章，抓 1～2 個健康
/// 替代書源的正文，再用指紋判斷「別人都對、只有現在這個書源不對」。
class CrossSourceVerifier {
  CrossSourceVerifier({
    required this.service,
    required this.sourceDao,
    required this.qualityDao,
    DateTime Function()? clock,
    this.cacheTtl = const Duration(hours: 24),
    this.shortCacheTtl = const Duration(minutes: 10),
    this.sourceTimeout = const Duration(seconds: 10),
    this.totalTimeout = const Duration(seconds: 6),
    this.maxAlternatives = 2,
    this.maxConcurrentSources = 2,
  }) : _clock = clock ?? DateTime.now;

  final BookSourceService service;
  final BookSourceDao sourceDao;
  final ContentQualityDao qualityDao;
  final DateTime Function() _clock;
  final Duration cacheTtl;
  final Duration shortCacheTtl;
  final Duration sourceTimeout;

  /// 整次跨書源驗證（含所有候選書源）的總預算，避免背景驗證拖太久。
  final Duration totalTimeout;
  final int maxAlternatives;
  final int maxConcurrentSources;
  final ContentQualityDetector _detector = const ContentQualityDetector();

  static String cacheKeyFor({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
    required String content,
  }) {
    final digest = sha256.convert(utf8.encode(content));
    return '$origin|$bookUrl|$chapterIndex|$digest';
  }

  Future<ChapterVerificationResult> verify({
    required Book book,
    required int chapterIndex,
    required String chapterTitle,
    required int chapterCount,
    required String currentContent,
    required BookFingerprint fingerprint,
    required ContentQualityAssessment currentAssessment,
    bool bypassCache = false,
    CancelToken? cancelToken,
  }) async {
    final now = _clock();
    if (cancelToken?.isCancelled ?? false) {
      return _cancelledResult(now, currentContent, fingerprint);
    }
    final cacheKey = cacheKeyFor(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
      content: currentContent,
    );
    if (!bypassCache) {
      final cached = await qualityDao.getVerificationCache(cacheKey);
      if (cached != null && cached.expiresAt.isAfter(now)) {
        return cached.result.copyWith(usedCache: true);
      }
      if (cached != null) {
        await qualityDao.deleteVerificationCache(cacheKey);
      }
    }

    final currentMatch = fingerprint.compare(currentContent);
    final sources = await _candidateSources(book: book, now: now);
    final alternatives = <AlternativeChapterMatch>[];
    var duplicatesCurrent = false;
    var anyTimedOut = false;
    var anyCancelled = false;

    if (sources.isNotEmpty) {
      final deadline = DateTime.now().add(totalTimeout);
      final sessionToken = CancelToken();
      final stop = Completer<void>();
      var stopped = false;
      var nextIndex = 0;

      void signalStop() {
        if (!stop.isCompleted) stop.complete();
      }

      if (cancelToken != null) {
        if (cancelToken.isCancelled) {
          sessionToken.cancel('cross-source verify cancelled');
          signalStop();
        } else {
          unawaited(
            cancelToken.whenCancel.then((_) {
              if (!sessionToken.isCancelled) {
                sessionToken.cancel('cross-source verify cancelled');
              }
              signalStop();
            }),
          );
        }
      }

      Future<void> worker() async {
        while (true) {
          if (stopped) return;
          if (sessionToken.isCancelled) {
            if (cancelToken?.isCancelled ?? false) {
              anyCancelled = true;
              signalStop();
            }
            return;
          }
          if (alternatives.length >= maxAlternatives) return;
          if (!deadline.isAfter(DateTime.now())) {
            anyTimedOut = true;
            return;
          }
          if (nextIndex >= sources.length) return;
          final source = sources[nextIndex++];
          final fetched = await _fetchAlternative(
            book: book,
            source: source,
            chapterIndex: chapterIndex,
            chapterTitle: chapterTitle,
            chapterCount: chapterCount,
            fingerprint: fingerprint,
            currentContent: currentContent,
            deadline: deadline,
            sessionToken: sessionToken,
            cancelToken: cancelToken,
          );
          if (fetched.cancelled || sessionToken.isCancelled) {
            if (cancelToken?.isCancelled ?? false) {
              anyCancelled = true;
              signalStop();
            }
            return;
          }
          if (fetched.timedOut) anyTimedOut = true;
          if (fetched.duplicatesCurrent) {
            // 弱指紋的本地警告較容易是誤判；只要其他書源同一章是乾淨的相同
            // 正文，就足以證明目前內容正常，不用再花時間找替代章。
            if (!fingerprint.hasStrongSamples &&
                currentAssessment.confidence != ContentQualityConfidence.high) {
              duplicatesCurrent = true;
              stopped = true;
              if (!sessionToken.isCancelled) {
                sessionToken.cancel('cross-source duplicate confirmed');
              }
              signalStop();
              return;
            }
          }
          final match = fetched.match;
          if (match != null) {
            alternatives.add(match);
            // 已經找到對得上、乾淨的替代來源，就不用再抓第二個。
            if (match.alignedWithBook && match.clean) {
              stopped = true;
              if (!sessionToken.isCancelled) {
                sessionToken.cancel('cross-source verify found');
              }
              signalStop();
              return;
            }
            if (alternatives.length >= maxAlternatives) return;
          }
        }
      }

      final workerCount = math.min(
        math.max(1, maxConcurrentSources),
        sources.length,
      );
      final workersFuture =
          Future.wait(<Future<void>>[
            for (var i = 0; i < workerCount; i++) worker(),
          ]).catchError((Object error) {
            AppLog.w('跨書源驗證背景工作失敗：$error');
            return const <void>[];
          });
      await Future.any<void>([workersFuture, stop.future]);
      if (!sessionToken.isCancelled) {
        sessionToken.cancel('cross-source verify done');
      }
    }

    if (anyCancelled || (cancelToken?.isCancelled ?? false)) {
      return _cancelledResult(now, currentContent, fingerprint);
    }

    final currentAligned = currentMatch.aligned;
    final currentDiverged =
        currentMatch.diverged ||
        (!currentAligned && currentAssessment.isWrongBookLike) ||
        (!currentAligned &&
            fingerprint.hasStrongSamples &&
            currentMatch.bigramOverlap < 0.14 &&
            currentMatch.newEntityRatio >= 0.55 &&
            currentMatch.newEntities.length >= 4);
    final alignedAlternatives = alternatives
        .where((alt) => alt.alignedWithBook && alt.clean)
        .toList(growable: false);

    final reasons = <String>[];
    final status = switch ((
      currentDiverged,
      alignedAlternatives.isNotEmpty,
      duplicatesCurrent,
      currentAligned,
    )) {
      (true, true, _, _) => ChapterVerificationStatus.confirmedWrongBook,
      (_, _, true, _) => ChapterVerificationStatus.currentLikelyGood,
      (true, _, _, _) =>
        alternatives.isEmpty
            ? ChapterVerificationStatus.noAlternative
            : ChapterVerificationStatus.inconclusive,
      (_, _, _, true) => ChapterVerificationStatus.currentLikelyGood,
      (_, _, _, _) =>
        alternatives.isEmpty
            ? ChapterVerificationStatus.noAlternative
            : ChapterVerificationStatus.inconclusive,
    };
    if (status == ChapterVerificationStatus.confirmedWrongBook) {
      reasons.add(
        '其他書源（${alignedAlternatives.map((a) => a.sourceName).join('、')}）'
        '的同一章符合本書指紋，目前書源不符合',
      );
    } else if (status == ChapterVerificationStatus.currentLikelyGood) {
      reasons.add(duplicatesCurrent ? '其他書源同一章內容與目前內容一致' : '目前內容符合本書指紋');
    } else if (status == ChapterVerificationStatus.noAlternative) {
      reasons.add(anyTimedOut ? '跨書源驗證逾時，找不到可用的替代書源或章節' : '找不到可用的替代書源或章節');
    } else {
      reasons.add('替代書源內容不足以判斷哪一邊正確');
    }

    final result = ChapterVerificationResult(
      status: status,
      checkedAt: now,
      alternatives: alternatives,
      reasons: reasons,
      currentOverlap: currentMatch.bigramOverlap,
    );
    final cacheFor =
        anyTimedOut && alignedAlternatives.isEmpty && !duplicatesCurrent
        ? shortCacheTtl
        : cacheTtl;
    await qualityDao.putVerificationCache(
      cacheKey: cacheKey,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
      result: result,
      expiresAt: now.add(cacheFor),
    );
    return result;
  }

  ChapterVerificationResult _cancelledResult(
    DateTime now,
    String currentContent,
    BookFingerprint fingerprint,
  ) {
    return ChapterVerificationResult(
      status: ChapterVerificationStatus.skipped,
      checkedAt: now,
      reasons: const <String>['跨書源驗證已取消'],
      currentOverlap: fingerprint.compare(currentContent).bigramOverlap,
    );
  }

  Future<List<BookSource>> _candidateSources({
    required Book book,
    required DateTime now,
  }) async {
    final enabled = await sourceDao.getEnabled();
    final candidates = <({BookSource source, int priority})>[];
    for (final source in enabled) {
      if (source.bookSourceUrl == book.origin) continue;
      if (!source.isSearchableFor(book.bookKind, includeAggregates: true)) {
        continue;
      }
      final bookStat = await qualityDao.getSourceQualityStat(
        sourceOrigin: source.bookSourceUrl,
        scopeBookUrl: book.bookUrl,
      );
      final listStat = await qualityDao.getSourceQualityStat(
        sourceOrigin: source.bookSourceUrl,
        scopeBookUrl: '',
      );
      final quarantinedUntil = [
        bookStat?.quarantinedUntil,
        listStat?.quarantinedUntil,
      ].whereType<int>().fold<int>(0, (a, b) => a > b ? a : b);
      if (quarantinedUntil > now.millisecondsSinceEpoch) continue;
      final degraded =
          bookStat?.status == 'degraded' ||
          bookStat?.status == 'quarantined' ||
          listStat?.status == 'degraded' ||
          listStat?.status == 'quarantined';
      candidates.add((source: source, priority: degraded ? 1 : 0));
    }
    candidates.sort((a, b) => a.priority.compareTo(b.priority));
    return [for (final item in candidates) item.source];
  }

  Future<
    ({
      AlternativeChapterMatch? match,
      bool duplicatesCurrent,
      bool timedOut,
      bool cancelled,
    })
  >
  _fetchAlternative({
    required Book book,
    required BookSource source,
    required int chapterIndex,
    required String chapterTitle,
    required int chapterCount,
    required BookFingerprint fingerprint,
    required String currentContent,
    required DateTime deadline,
    required CancelToken sessionToken,
    required CancelToken? cancelToken,
  }) async {
    final callToken = CancelToken();
    void cancelCall(String reason) {
      if (!callToken.isCancelled) callToken.cancel(reason);
    }

    bool isCancelled() =>
        callToken.isCancelled ||
        sessionToken.isCancelled ||
        (cancelToken?.isCancelled ?? false);
    bool isExternallyCancelled() =>
        sessionToken.isCancelled || (cancelToken?.isCancelled ?? false);
    var localTimedOut = false;

    if (isCancelled()) cancelCall('cancelled');
    unawaited(
      sessionToken.whenCancel.then((_) => cancelCall('session cancelled')),
    );
    if (cancelToken != null) {
      unawaited(cancelToken.whenCancel.then((_) => cancelCall('cancelled')));
    }

    final sourceDeadline = DateTime.now().add(sourceTimeout);
    final effectiveDeadline = sourceDeadline.isBefore(deadline)
        ? sourceDeadline
        : deadline;
    try {
      Future<T> bounded<T>(Future<T> future) {
        final remaining = effectiveDeadline.difference(DateTime.now());
        return future.timeout(
          remaining.isNegative ? Duration.zero : remaining,
          onTimeout: () {
            localTimedOut = true;
            cancelCall('cross-source verify timeout');
            throw TimeoutException('書源 ${source.bookSourceName} 逾時');
          },
        );
      }

      final candidate = await bounded(
        _findSameBook(source: source, book: book, cancelToken: callToken),
      );
      if (isCancelled()) {
        return (
          match: null,
          duplicatesCurrent: false,
          timedOut: false,
          cancelled: true,
        );
      }
      if (candidate == null) {
        return (
          match: null,
          duplicatesCurrent: false,
          timedOut: false,
          cancelled: false,
        );
      }
      final toc = await bounded(
        loadSourceToc(
          service,
          source,
          candidate,
          requireComplete: true,
          cancelToken: callToken,
        ),
      );
      if (isCancelled()) {
        return (
          match: null,
          duplicatesCurrent: false,
          timedOut: false,
          cancelled: true,
        );
      }
      if (toc.chapters.isEmpty) {
        return (
          match: null,
          duplicatesCurrent: false,
          timedOut: false,
          cancelled: false,
        );
      }
      final aligned = alignChapter(
        oldIndex: chapterIndex,
        oldTitle: chapterTitle,
        oldTotalCount: chapterCount,
        newChapters: toc.chapters,
      );
      final targetIndex = aligned.index.clamp(0, toc.chapters.length - 1);
      final targetChapter = toc.chapters[targetIndex];
      if (targetChapter.isVolume || targetChapter.url.isEmpty) {
        return (
          match: null,
          duplicatesCurrent: false,
          timedOut: false,
          cancelled: false,
        );
      }
      final nextChapterUrl = targetIndex + 1 < toc.chapters.length
          ? toc.chapters[targetIndex + 1].url
          : null;
      final fetched = await bounded(
        service.getContentWithSnapshot(
          source,
          toc.book,
          targetChapter,
          nextChapterUrl: nextChapterUrl,
          cancelToken: callToken,
        ),
      );
      if (isCancelled()) {
        return (
          match: null,
          duplicatesCurrent: false,
          timedOut: false,
          cancelled: true,
        );
      }
      if (!chapterContentUsable(toc.book.bookKind, fetched.content)) {
        return (
          match: null,
          duplicatesCurrent: false,
          timedOut: false,
          cancelled: false,
        );
      }
      final assessment = _detector.detect(
        fetched.content,
        chapterTitle: targetChapter.title,
      );
      final clean =
          !assessment.isAbnormal ||
          assessment.kind == ContentQualityKind.lengthOutlier;
      if (isNearDuplicateText(currentContent, fetched.content)) {
        return (
          match: null,
          duplicatesCurrent: clean,
          timedOut: false,
          cancelled: false,
        );
      }
      final match = _assessAlternative(
        source: source,
        tocBook: toc.book,
        chapter: targetChapter,
        chapterIndex: targetIndex,
        content: fetched.content,
        fingerprint: fingerprint,
        assessment: assessment,
        clean: clean,
        titleMatched: aligned.matched,
      );
      return (
        match: match,
        duplicatesCurrent: false,
        timedOut: false,
        cancelled: false,
      );
    } on TimeoutException catch (error) {
      if (isExternallyCancelled()) {
        return (
          match: null,
          duplicatesCurrent: false,
          timedOut: false,
          cancelled: true,
        );
      }
      AppLog.w('跨書源驗證逾時（${source.bookSourceName}）：$error');
      return (
        match: null,
        duplicatesCurrent: false,
        timedOut: true,
        cancelled: false,
      );
    } on DioException catch (error) {
      if (isExternallyCancelled() ||
          (!localTimedOut && CancelToken.isCancel(error))) {
        return (
          match: null,
          duplicatesCurrent: false,
          timedOut: false,
          cancelled: true,
        );
      }
      AppLog.w('跨書源驗證失敗（${source.bookSourceName}）：$error');
      return (
        match: null,
        duplicatesCurrent: false,
        timedOut: false,
        cancelled: false,
      );
    } on Exception catch (error) {
      if (isCancelled()) {
        return (
          match: null,
          duplicatesCurrent: false,
          timedOut: false,
          cancelled: true,
        );
      }
      AppLog.w('跨書源驗證失敗（${source.bookSourceName}）：$error');
      return (
        match: null,
        duplicatesCurrent: false,
        timedOut: false,
        cancelled: false,
      );
    } finally {
      if (!callToken.isCancelled) callToken.cancel('done');
    }
  }

  AlternativeChapterMatch? _assessAlternative({
    required BookSource source,
    required Book tocBook,
    required BookChapter chapter,
    required int chapterIndex,
    required String content,
    required BookFingerprint fingerprint,
    required ContentQualityAssessment assessment,
    required bool clean,
    required bool titleMatched,
  }) {
    final match = fingerprint.compare(content);
    final alignedWithBook =
        titleMatched &&
        (fingerprint.hasStrongSamples
            ? match.aligned
            : (match.aligned || match.metadataOverlap >= 0.16));
    final reasons = <String>[
      if (titleMatched) '章節對齊成功' else '章節只照序號估計',
      if (match.aligned) '內容符合本書指紋' else '內容與本書指紋不符',
      if (clean) '正文乾淨' else '替代內容也有異常：${assessment.reasons.join('；')}',
    ];
    return AlternativeChapterMatch(
      sourceOrigin: source.bookSourceUrl,
      sourceName: source.bookSourceName,
      chapterIndex: chapterIndex,
      chapterTitle: chapter.title,
      chapterUrl: chapter.url,
      content: content,
      alignedWithBook: alignedWithBook,
      fingerprintOverlap: match.bigramOverlap,
      clean: clean,
      reasons: reasons,
    );
  }

  Future<SearchBook?> _findSameBook({
    required BookSource source,
    required Book book,
    required CancelToken cancelToken,
  }) async {
    final checkAuthor = book.author.trim().isNotEmpty;
    final filter = changeSourceFilter(
      book.name,
      book.author,
      checkAuthor: checkAuthor,
    );
    for (final key in searchKeyVariants(book.name)) {
      if (cancelToken.isCancelled) return null;
      final results = await service.searchBooks(
        source,
        key,
        filter: filter,
        shouldBreak: stopAtFirstSearchResult,
        cancelToken: cancelToken,
      );
      for (final result in results) {
        if (isChangeSourceMatch(
          result.name,
          result.author,
          book.name,
          book.author,
          checkAuthor: checkAuthor,
        )) {
          return result;
        }
      }
    }
    return null;
  }
}
