import 'dart:async';
import 'dart:convert';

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
    this.sourceTimeout = const Duration(seconds: 10),
    this.maxAlternatives = 2,
  }) : _clock = clock ?? DateTime.now;

  final BookSourceService service;
  final BookSourceDao sourceDao;
  final ContentQualityDao qualityDao;
  final DateTime Function() _clock;
  final Duration cacheTtl;
  final Duration sourceTimeout;
  final int maxAlternatives;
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
  }) async {
    final now = _clock();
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
    if (sources.isNotEmpty) {
      for (final source in sources) {
        if (alternatives.length >= maxAlternatives) break;
        final match = await _fetchAlternative(
          book: book,
          source: source,
          chapterIndex: chapterIndex,
          chapterTitle: chapterTitle,
          chapterCount: chapterCount,
          fingerprint: fingerprint,
          currentContent: currentContent,
        );
        if (match != null) {
          alternatives.add(match);
          // 已經找到對得上、乾淨的替代來源，不用再抓第二個。
          if (match.alignedWithBook && match.clean) break;
        }
      }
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
      currentAligned,
      currentDiverged,
      alignedAlternatives.isNotEmpty,
      alternatives.isNotEmpty,
    )) {
      (_, true, true, _) => ChapterVerificationStatus.confirmedWrongBook,
      (true, _, _, _) => ChapterVerificationStatus.currentLikelyGood,
      (_, _, _, false) => ChapterVerificationStatus.noAlternative,
      _ => ChapterVerificationStatus.inconclusive,
    };
    if (status == ChapterVerificationStatus.confirmedWrongBook) {
      reasons.add(
        '其他書源（${alignedAlternatives.map((a) => a.sourceName).join('、')}）'
        '的同一章符合本書指紋，目前書源不符合',
      );
    } else if (status == ChapterVerificationStatus.currentLikelyGood) {
      reasons.add('目前內容符合本書指紋');
    } else if (status == ChapterVerificationStatus.noAlternative) {
      reasons.add('找不到可用的替代書源或章節');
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
    await qualityDao.putVerificationCache(
      cacheKey: cacheKey,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
      result: result,
      expiresAt: now.add(cacheTtl),
    );
    return result;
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

  Future<AlternativeChapterMatch?> _fetchAlternative({
    required Book book,
    required BookSource source,
    required int chapterIndex,
    required String chapterTitle,
    required int chapterCount,
    required BookFingerprint fingerprint,
    required String currentContent,
  }) async {
    final token = CancelToken();
    try {
      final deadline = DateTime.now().add(sourceTimeout);
      Future<T> bounded<T>(Future<T> future) {
        final remaining = deadline.difference(DateTime.now());
        return future.timeout(
          remaining.isNegative ? Duration.zero : remaining,
          onTimeout: () {
            token.cancel('cross-source verify timeout');
            throw TimeoutException('書源 ${source.bookSourceName} 逾時');
          },
        );
      }

      final candidate = await bounded(
        _findSameBook(source: source, book: book, cancelToken: token),
      );
      if (candidate == null) return null;
      final toc = await bounded(
        loadSourceToc(service, source, candidate, cancelToken: token),
      );
      if (toc.chapters.isEmpty) return null;
      final aligned = alignChapter(
        oldIndex: chapterIndex,
        oldTitle: chapterTitle,
        oldTotalCount: chapterCount,
        newChapters: toc.chapters,
      );
      final targetIndex = aligned.index.clamp(0, toc.chapters.length - 1);
      final targetChapter = toc.chapters[targetIndex];
      if (targetChapter.isVolume || targetChapter.url.isEmpty) return null;
      final nextChapterUrl = targetIndex + 1 < toc.chapters.length
          ? toc.chapters[targetIndex + 1].url
          : null;
      final fetched = await bounded(
        service.getContentWithSnapshot(
          source,
          toc.book,
          targetChapter,
          nextChapterUrl: nextChapterUrl,
          cancelToken: token,
        ),
      );
      return _assessAlternative(
        source: source,
        tocBook: toc.book,
        chapter: targetChapter,
        chapterIndex: targetIndex,
        content: fetched.content,
        fingerprint: fingerprint,
        currentContent: currentContent,
        titleMatched: aligned.matched,
      );
    } on TimeoutException catch (error) {
      AppLog.w('跨書源驗證逾時（${source.bookSourceName}）：$error');
      return null;
    } on Exception catch (error) {
      AppLog.w('跨書源驗證失敗（${source.bookSourceName}）：$error');
      return null;
    } finally {
      if (!token.isCancelled) {
        token.cancel('done');
      }
    }
  }

  AlternativeChapterMatch? _assessAlternative({
    required BookSource source,
    required Book tocBook,
    required BookChapter chapter,
    required int chapterIndex,
    required String content,
    required BookFingerprint fingerprint,
    required String currentContent,
    required bool titleMatched,
  }) {
    if (!chapterContentUsable(tocBook.bookKind, content)) return null;
    if (isNearDuplicateText(currentContent, content)) {
      return null;
    }
    final assessment = _detector.detect(content, chapterTitle: chapter.title);
    final clean =
        !assessment.isAbnormal ||
        assessment.kind == ContentQualityKind.lengthOutlier;
    final match = fingerprint.compare(content);
    final alignedWithBook =
        titleMatched &&
        match.aligned &&
        (fingerprint.hasStrongSamples ||
            match.metadataOverlap >= 0.16 ||
            fingerprint.entities.isEmpty);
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
