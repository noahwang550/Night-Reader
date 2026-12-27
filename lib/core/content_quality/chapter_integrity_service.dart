import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/content_quality_dao.dart';
import 'package:night_reader/core/database/dao/reader_chapter_content_dao.dart';
import 'package:night_reader/core/engine/web_book/content_fetch_snapshot.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/source/book_source_service.dart';
import 'package:night_reader/core/diagnostics/app_log_service.dart';
import 'package:uuid/uuid.dart';

import 'book_fingerprint.dart';
import 'content_quality.dart';
import 'content_quality_detector.dart';
import 'cross_source_verifier.dart';
import 'duplicate_text_detector.dart';
import 'safe_text_cleanup.dart';

class ChapterRepairException implements Exception {
  const ChapterRepairException(this.message);
  final String message;
  @override
  String toString() => message;
}

class BookQualityOverview {
  const BookQualityOverview({
    required this.totalChecked,
    required this.items,
    required this.updatedAt,
  });

  final int totalChecked;
  final List<ChapterQualitySummary> items;
  final DateTime updatedAt;

  int get abnormalCount => items.where((item) => item.isAbnormal).length;
  int get wrongBookCount => items.where((item) => item.isWrongBookLike).length;
  int get repairedCount => items.where((item) => item.repaired).length;
  bool get hasAbnormal => abnormalCount > 0;
  bool get shouldOfferWholeBookSwitch => wrongBookCount >= 2;
}

/// 批次重新檢查已存章節的進度。
class ChapterBatchCheckProgress {
  const ChapterBatchCheckProgress({
    required this.completed,
    required this.total,
  });

  final int completed;
  final int total;
}

/// 批次重新檢查的結果；[overview] 只列異常章節。
class ChapterBatchCheckResult {
  const ChapterBatchCheckResult({
    required this.overview,
    required this.checked,
    required this.total,
    required this.cancelled,
  });

  final BookQualityOverview overview;

  /// 實際重新判定過的章數。
  final int checked;

  /// 可重新判定的已存章數。
  final int total;

  /// 使用者中途取消；[checked] 與 [overview] 是取消前完成的部分。
  final bool cancelled;
}

/// 章節內容完整性的核心服務：偵測、指紋、跨書源驗證、保留原文與自動修復。
class ChapterIntegrityService {
  /// 指紋取樣規則或快取格式改了就加版號，讓舊的受污染指紋自動重建。
  static const String fingerprintSampleVersion = 'fp3';

  /// 舊版指紋快取沒有版號，這裡統一看目前版本格式。
  static bool isCurrentFingerprintSampleHash(String? sampleHash) =>
      sampleHash != null && sampleHash.startsWith('$fingerprintSampleVersion|');
  ChapterIntegrityService({
    required this.dao,
    required this.contentDao,
    required this.sourceDao,
    required this.service,
    DateTime Function()? clock,
    this.snapshotTtl = const Duration(days: 7),
    this.verificationTtl = const Duration(hours: 24),
    CrossSourceVerifier? verifier,
    this.autoRepairHighConfidence = true,
  }) : _clock = clock ?? DateTime.now {
    this.verifier =
        verifier ??
        CrossSourceVerifier(
          service: service,
          sourceDao: sourceDao,
          qualityDao: dao,
          clock: _clock,
          cacheTtl: verificationTtl,
        );
  }

  final ContentQualityDao dao;
  final ReaderChapterContentDao contentDao;
  final BookSourceDao sourceDao;
  final BookSourceService service;
  final DateTime Function() _clock;
  final Duration snapshotTtl;
  final Duration verificationTtl;
  final bool autoRepairHighConfidence;
  late final CrossSourceVerifier verifier;
  final ContentQualityDetector _detector = const ContentQualityDetector();
  final Uuid _uuid = const Uuid();
  DateTime? _lastPurgeAt;

  DateTime get _now => _clock();

  Future<void> _maybePurge() async {
    final now = _now;
    final last = _lastPurgeAt;
    if (last != null && now.difference(last) < const Duration(hours: 1)) {
      return;
    }
    _lastPurgeAt = now;
    await purgeExpired();
  }

  /// 清掉過期的原始頁面快照與比對快取；版本與品質紀錄不清。
  Future<void> purgeExpired({DateTime? now}) async {
    final at = now ?? _now;
    await dao.deleteExpiredSnapshots(at);
    await dao.deleteExpiredVerifications(at);
  }

  /// 檢查一章；可依設定自動跨書源驗證與修復。回傳實際應顯示的內容與摘要。
  Future<ChapterInspectionOutcome> inspectChapter({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    required String content,
    int? chapterCount,
    ContentFetchSnapshot? rawSnapshot,
    bool allowAutoRepair = true,
    bool enableCrossSource = true,
    bool bypassVerificationCache = false,
    CancelToken? cancelToken,
  }) async {
    await _maybePurge();
    final now = _now;
    final contentHash = _sha256(content);
    final existing = await dao.getQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
    if (existing != null &&
        existing.repaired &&
        existing.contentHash == contentHash &&
        existing.chapterUrl == chapter.url) {
      // 已修復而且存的就是修復版：不要重新判成壞章。
      final versions = await dao.getContentVersions(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterIndex: chapterIndex,
      );
      final snapshots = await dao.getRawSnapshots(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterIndex: chapterIndex,
      );
      return ChapterInspectionOutcome(
        content: content,
        summary: existing.toSummary(
          hasOriginal: versions.any((v) => v.role == 'original'),
          hasRawSnapshot: snapshots.isNotEmpty,
        ),
      );
    }

    // 附近章節字數：取已存正文中距離最近的幾章。
    final nearbyLengths = await _nearbyLengths(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
    var assessment = _detector.detect(
      content,
      nearbyChapterLengths: nearbyLengths,
      chapterTitle: chapter.title,
      chapterLooksLocked: chapter.isLocked,
    );

    final flags = <ContentQualityFlag>{...assessment.flags};
    final reasons = <String>[...assessment.reasons];
    var kind = assessment.kind;
    var confidence = assessment.confidence;
    FingerprintMatchSummary? fingerprintMatch;
    BookFingerprint? fingerprint;

    if (kind != ContentQualityKind.empty &&
        !kind.isPaywallOrLogin &&
        // 極短章節沒有足夠內容可比對，避免把正常短章誤判成串書。
        content.trim().runes.length >= 200 &&
        book.origin.isNotEmpty &&
        !book.isLocal) {
      fingerprint = await fingerprintFor(
        book,
        excludeChapterIndex: chapterIndex,
      );
      fingerprintMatch = fingerprint.compare(content);
      assessment = assessment.copyWith(fingerprint: fingerprintMatch);

      if (fingerprintMatch.diverged &&
          fingerprintMatch.newEntities.isNotEmpty &&
          kind != ContentQualityKind.garbled &&
          kind != ContentQualityKind.antiTheft) {
        flags.add(ContentQualityFlag.wrongBookOverlap);
        if (fingerprintMatch.newEntities.length >= 4 ||
            fingerprintMatch.newEntityRatio >= 0.6) {
          flags.add(ContentQualityFlag.newEntityCluster);
        }
        reasons.add(
          '與本書指紋幾乎沒有重疊，且出現新的角色／地名：'
          '${fingerprintMatch.newEntities.take(5).join('、')}',
        );
        if (kind == ContentQualityKind.clean ||
            kind == ContentQualityKind.lengthOutlier) {
          kind = ContentQualityKind.wrongBook;
        }
        final strongDivergence =
            fingerprintMatch.hasStrongSamples &&
            fingerprintMatch.bigramOverlap < 0.14 &&
            fingerprintMatch.entityOverlap < 0.08 &&
            fingerprintMatch.newEntityRatio >= 0.55 &&
            fingerprintMatch.newEntities.length >= 4;
        confidence = strongDivergence
            ? ContentQualityConfidence.high
            : ContentQualityConfidence.medium;
      }

      // 跨書／跨章重複文字。
      final duplicate = await _findDuplicate(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterIndex: chapterIndex,
        contentHash: contentHash,
        simhash: computeSimhash(content),
        contentLength: assessment.metrics.length,
      );
      if (duplicate != null) {
        flags.add(ContentQualityFlag.duplicateText);
        final exact =
            duplicate.record.contentHash == contentHash ||
            simhashDistance(duplicate.simhash, duplicate.record.simhash) <= 4;
        reasons.add(
          exact ? '正文與${duplicate.label}完全相同' : '正文與${duplicate.label}高度相似',
        );
        if (kind == ContentQualityKind.clean ||
            kind == ContentQualityKind.lengthOutlier ||
            kind == ContentQualityKind.wrongBook) {
          kind = ContentQualityKind.duplicate;
        }
        confidence = exact
            ? ContentQualityConfidence.high
            : ContentQualityConfidence.medium;
      }
    }

    final initialConfidence = confidence;
    var repairedNow = false;
    String displayContent = content;
    String? displayedSourceOrigin;
    String? displayedSourceName;
    String? displayedChapterUrl;
    int? displayedChapterIndex;
    String? originalHash = existing?.originalContentHash;
    String? originalSourceOrigin = existing?.originalSourceOrigin;
    String? originalSourceName = existing?.originalSourceName;
    ChapterVerificationResult? verification;

    final sourceName = await _sourceName(book);

    // 串書／重複：跨書源比對，確認後才可自動換用替代章節。
    if ((kind.isWrongBookLike || assessment.isWrongBookLike) &&
        enableCrossSource &&
        !book.isLocal &&
        book.origin.isNotEmpty) {
      final checkpoint = await fingerprintFor(
        book,
        excludeChapterIndex: chapterIndex,
      );
      try {
        verification = await verifier.verify(
          book: book,
          chapterIndex: chapterIndex,
          chapterTitle: chapter.title,
          chapterCount: chapterCount ?? chapterIndex + 1,
          currentContent: content,
          fingerprint: checkpoint,
          currentAssessment: ContentQualityAssessment(
            kind: kind,
            confidence: confidence,
            flags: flags,
            reasons: reasons,
          ),
          bypassCache: bypassVerificationCache,
          cancelToken: cancelToken,
        );
      } catch (error) {
        // 驗證服務暫時失敗不能讓閱讀器打不開正文。
        verification = null;
        reasons.add('跨書源驗證暫時失敗：$error');
        AppLog.w('跨書源驗證失敗：$error');
      }
      if (verification != null) {
        if (verification.confirmed) {
          kind = ContentQualityKind.wrongBook;
          confidence = ContentQualityConfidence.high;
          flags.add(ContentQualityFlag.wrongBookOverlap);
          reasons.addAll(verification.reasons);
          await dao.recordSourceMismatch(
            sourceOrigin: book.origin,
            bookUrl: book.bookUrl,
            now: now,
          );
          final best = verification.bestAlternative;
          if (best != null &&
              allowAutoRepair &&
              autoRepairHighConfidence &&
              (initialConfidence == ContentQualityConfidence.high ||
                  (fingerprint != null && !fingerprint.hasStrongSamples))) {
            originalHash ??= contentHash;
            originalSourceOrigin ??= book.origin;
            originalSourceName ??= sourceName;
            await _ensureVersionIfAbsent(
              book: book,
              chapter: chapter,
              chapterIndex: chapterIndex,
              role: 'original',
              content: content,
              contentHash: contentHash,
              sourceName: sourceName,
              createdAt: now,
            );
            await _saveRawSnapshotIfAny(
              book: book,
              chapter: chapter,
              chapterIndex: chapterIndex,
              rawSnapshot: rawSnapshot,
              now: now,
            );
            await _saveRepairContent(
              book: book,
              chapter: chapter,
              chapterIndex: chapterIndex,
              content: best.content,
              contentHash: _sha256(best.content),
              sourceOrigin: best.sourceOrigin,
              sourceName: best.sourceName,
              sourceChapterUrl: best.chapterUrl,
              sourceChapterIndex: best.chapterIndex,
              now: now,
            );
            displayContent = best.content;
            displayedSourceOrigin = best.sourceOrigin;
            displayedSourceName = best.sourceName;
            displayedChapterUrl = best.chapterUrl;
            displayedChapterIndex = best.chapterIndex;
            repairedNow = true;
            reasons.add('已自動從「${best.sourceName}」取得替代內容');
          }
        } else if (verification.status ==
            ChapterVerificationStatus.currentLikelyGood) {
          // 其他書源對不上目前指紋，先不當串書；仍保留其他雜訊警報。
          flags.remove(ContentQualityFlag.wrongBookOverlap);
          flags.remove(ContentQualityFlag.newEntityCluster);
          if (kind == ContentQualityKind.wrongBook ||
              kind == ContentQualityKind.duplicate) {
            kind = ContentQualityKind.clean;
            confidence = ContentQualityConfidence.none;
            reasons.clear();
          } else {
            // 只移除串書的 reason（含指紋與新角色提示）。
            reasons.removeWhere(
              (reason) => reason.contains('指紋') || reason.contains('角色'),
            );
          }
          await dao.recordSourceVerified(
            sourceOrigin: book.origin,
            bookUrl: book.bookUrl,
            now: now,
          );
        } else {
          reasons.addAll(verification.reasons);
          if (verification.status == ChapterVerificationStatus.noAlternative ||
              verification.status == ChapterVerificationStatus.inconclusive) {
            // 沒有替代來源可確認；保留警報，不把可疑內容當成正常。
            if (confidence == ContentQualityConfidence.high &&
                !(fingerprint?.hasStrongSamples ?? false)) {
              confidence = ContentQualityConfidence.medium;
            }
          }
        }
      }
    }

    final simhash = computeSimhash(displayContent);
    final finalHash = _sha256(displayContent);
    final assessmentResult = ContentQualityAssessment(
      kind: kind,
      confidence: repairedNow ? ContentQualityConfidence.high : confidence,
      flags: flags,
      reasons: reasons,
      metrics: assessment.metrics,
      fingerprint: fingerprintMatch,
    );

    var snapshotSaved = false;
    if (!repairedNow) {
      if (assessmentResult.isAbnormal) {
        originalHash ??= contentHash;
        originalSourceOrigin ??= book.origin;
        originalSourceName ??= sourceName;
        await _ensureVersionIfAbsent(
          book: book,
          chapter: chapter,
          chapterIndex: chapterIndex,
          role: 'original',
          content: content,
          contentHash: contentHash,
          sourceName: sourceName,
          createdAt: now,
        );
        snapshotSaved = await _saveRawSnapshotIfAny(
          book: book,
          chapter: chapter,
          chapterIndex: chapterIndex,
          rawSnapshot: rawSnapshot,
          now: now,
        );
      } else if (existing != null &&
          rawSnapshot != null &&
          rawSnapshot.pages.isNotEmpty) {
        // 先前被標記異常、這次重新抓到正常內容，仍留原始頁面供比對。
        snapshotSaved = await _saveRawSnapshotIfAny(
          book: book,
          chapter: chapter,
          chapterIndex: chapterIndex,
          rawSnapshot: rawSnapshot,
          now: now,
        );
      }
    } else {
      snapshotSaved = rawSnapshot != null && rawSnapshot.pages.isNotEmpty;
    }

    final keepRepaired =
        repairedNow ||
        (existing != null &&
            existing.repaired &&
            finalHash == existing.contentHash);
    final record = ChapterQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
      chapterUrl: chapter.url,
      contentHash: finalHash,
      kind: kind,
      confidence: assessmentResult.confidence,
      flags: flags,
      reasons: reasons,
      metrics: assessment.metrics,
      simhash: simhash,
      repaired: keepRepaired,
      displayedSourceOrigin:
          displayedSourceOrigin ??
          (keepRepaired ? existing?.displayedSourceOrigin : null),
      displayedSourceName:
          displayedSourceName ??
          (keepRepaired ? existing?.displayedSourceName : null),
      displayedChapterUrl:
          displayedChapterUrl ??
          (keepRepaired ? existing?.displayedChapterUrl : null),
      displayedChapterIndex:
          displayedChapterIndex ??
          (keepRepaired ? existing?.displayedChapterIndex : null),
      originalContentHash: originalHash,
      originalSourceOrigin: originalSourceOrigin,
      originalSourceName: originalSourceName,
      detectedAt: existing?.detectedAt == 0 || existing == null
          ? now.millisecondsSinceEpoch
          : existing.detectedAt,
      updatedAt: now.millisecondsSinceEpoch,
    );
    await dao.upsertQualityRecord(record);
    final snapshots = await dao.getRawSnapshots(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
    final versions = await dao.getContentVersions(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
    return ChapterInspectionOutcome(
      content: displayContent,
      summary: record.toSummary(
        hasOriginal: versions.any((v) => v.role == 'original'),
        hasRawSnapshot: snapshots.isNotEmpty,
      ),
      repairedNow: repairedNow,
      verification: verification,
      snapshotSaved: snapshotSaved,
    );
  }

  /// 自動串書修復失敗後的重試/手動「換源取本章」。
  Future<ChapterInspectionOutcome> fetchFromAlternative({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    required String currentContent,
    int? chapterCount,
    bool requireConfirmation = false,
    CancelToken? cancelToken,
  }) async {
    final now = _now;
    final fingerprint = await fingerprintFor(
      book,
      excludeChapterIndex: chapterIndex,
    );
    final existing = await dao.getQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
    final assessment = _detector.detect(
      currentContent,
      chapterTitle: chapter.title,
    );
    final verification = await verifier.verify(
      book: book,
      chapterIndex: chapterIndex,
      chapterTitle: chapter.title,
      chapterCount: chapterCount ?? chapterIndex + 1,
      currentContent: currentContent,
      fingerprint: fingerprint,
      currentAssessment: ContentQualityAssessment(
        kind: existing?.kind ?? assessment.kind,
        confidence: existing?.confidence ?? assessment.confidence,
        flags: existing?.flags ?? assessment.flags,
        reasons: existing?.reasons ?? assessment.reasons,
      ),
      bypassCache: true,
      cancelToken: cancelToken,
    );
    final best = verification.bestAlternative;
    if (best == null) {
      throw const ChapterRepairException('找不到可用的替代書源章節');
    }
    if (requireConfirmation && !verification.confirmed) {
      throw const ChapterRepairException('替代書源內容未通過比對');
    }
    final currentHash = _sha256(currentContent);
    await _ensureVersion(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      role: 'original',
      content: currentContent,
      contentHash: currentHash,
      sourceName: await _sourceName(book),
      createdAt: now,
    );
    await _saveRepairContent(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      content: best.content,
      contentHash: _sha256(best.content),
      sourceOrigin: best.sourceOrigin,
      sourceName: best.sourceName,
      sourceChapterUrl: best.chapterUrl,
      sourceChapterIndex: best.chapterIndex,
      now: now,
    );
    if (verification.confirmed) {
      await dao.recordSourceMismatch(
        sourceOrigin: book.origin,
        bookUrl: book.bookUrl,
        now: now,
      );
    }
    final reasons = [...?existing?.reasons, '已從「${best.sourceName}」取得本章替代內容'];
    final record = ChapterQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
      chapterUrl: chapter.url,
      contentHash: _sha256(best.content),
      kind: ContentQualityKind.wrongBook,
      confidence: ContentQualityConfidence.high,
      flags: {...?existing?.flags, ContentQualityFlag.wrongBookOverlap},
      reasons: reasons,
      metrics: existing?.metrics ?? assessment.metrics,
      simhash: computeSimhash(best.content),
      repaired: true,
      displayedSourceOrigin: best.sourceOrigin,
      displayedSourceName: best.sourceName,
      displayedChapterUrl: best.chapterUrl,
      displayedChapterIndex: best.chapterIndex,
      originalContentHash: existing?.originalContentHash ?? currentHash,
      originalSourceOrigin: existing?.originalSourceOrigin ?? book.origin,
      originalSourceName:
          existing?.originalSourceName ?? await _sourceName(book),
      detectedAt: existing?.detectedAt ?? now.millisecondsSinceEpoch,
      updatedAt: now.millisecondsSinceEpoch,
    );
    await dao.upsertQualityRecord(record);
    return ChapterInspectionOutcome(
      content: best.content,
      summary: record.toSummary(hasOriginal: true),
      repairedNow: true,
      verification: verification,
    );
  }

  /// 用目前書源重抓一次；舊內容先收成版本。
  Future<ChapterInspectionOutcome> refetchFromCurrentSource({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    String? previousContent,
    int? chapterCount,
  }) async {
    final source = await sourceDao.getByUrl(book.origin);
    if (source == null) {
      throw const ChapterRepairException('找不到目前書源');
    }
    final snapshot = await service.getContentWithSnapshot(
      source,
      book,
      chapter,
      nextChapterUrl: null,
    );
    final content = snapshot.content;
    if (content.trim().isEmpty) {
      throw const ChapterRepairException('重新抓取後正文是空的');
    }
    final now = _now;
    final previous =
        previousContent ??
        await contentDao.getContent(
          contentKey: ReaderChapterContentDao.contentKey(
            origin: book.origin,
            bookUrl: book.bookUrl,
            chapterUrl: chapter.url,
          ),
        );
    if (previous != null && previous.isNotEmpty && previous != content) {
      await _ensureVersion(
        book: book,
        chapter: chapter,
        chapterIndex: chapterIndex,
        role: 'pre_refetch',
        content: previous,
        contentHash: _sha256(previous),
        sourceName: await _sourceName(book),
        createdAt: now,
      );
    }
    await _saveDisplayedContent(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      content: content,
      now: now,
    );
    // 重新檢查；不再自動串書替換，免得使用者按「重新抓取」又默默換源。
    return inspectChapter(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      chapterCount: chapterCount,
      content: content,
      rawSnapshot: snapshot,
      allowAutoRepair: false,
    );
  }

  /// 只做跨書源驗證並更新品質紀錄（不改正文）；供「驗證」按鈕與測試用。
  Future<
    ({ChapterVerificationResult verification, ChapterQualityRecord record})
  >
  verifyChapter({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    required String content,
    int? chapterCount,
    bool bypassCache = false,
  }) async {
    final now = _now;
    final fingerprint = await fingerprintFor(
      book,
      excludeChapterIndex: chapterIndex,
    );
    final existing = await dao.getQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
    final stored = await currentStoredContent(book: book, chapter: chapter);
    if (existing != null && existing.repaired && stored != content) {
      // 驗證的是舊內容（例如原始版），不要把它寫回已修復的顯示紀錄。
      final result = await verifier.verify(
        book: book,
        chapterIndex: chapterIndex,
        chapterTitle: chapter.title,
        chapterCount: chapterCount ?? chapterIndex + 1,
        currentContent: content,
        fingerprint: fingerprint,
        currentAssessment: existing.assessment,
        bypassCache: bypassCache,
      );
      return (verification: result, record: existing);
    }
    final detectorResult = _detector.detect(
      content,
      chapterTitle: chapter.title,
    );
    final verification = await verifier.verify(
      book: book,
      chapterIndex: chapterIndex,
      chapterTitle: chapter.title,
      chapterCount: chapterCount ?? chapterIndex + 1,
      currentContent: content,
      fingerprint: fingerprint,
      currentAssessment: existing?.assessment ?? detectorResult,
      bypassCache: bypassCache,
    );
    var kind = existing?.kind ?? detectorResult.kind;
    var confidence = existing?.confidence ?? detectorResult.confidence;
    final flags = <ContentQualityFlag>{
      ...?existing?.flags,
      ...detectorResult.flags,
    };
    final reasons = <String>[...?existing?.reasons];
    if (verification.confirmed) {
      kind = ContentQualityKind.wrongBook;
      confidence = ContentQualityConfidence.high;
      flags.add(ContentQualityFlag.wrongBookOverlap);
      reasons.addAll(verification.reasons);
      await dao.recordSourceMismatch(
        sourceOrigin: book.origin,
        bookUrl: book.bookUrl,
        now: now,
      );
    } else if (verification.status ==
        ChapterVerificationStatus.currentLikelyGood) {
      if (kind.isWrongBookLike) {
        kind = ContentQualityKind.clean;
        confidence = ContentQualityConfidence.none;
        flags.remove(ContentQualityFlag.wrongBookOverlap);
        flags.remove(ContentQualityFlag.newEntityCluster);
        reasons.clear();
      }
      await dao.recordSourceVerified(
        sourceOrigin: book.origin,
        bookUrl: book.bookUrl,
        now: now,
      );
    } else {
      reasons.addAll(verification.reasons);
    }
    final record = ChapterQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
      chapterUrl: chapter.url,
      contentHash: _sha256(content),
      kind: kind,
      confidence: confidence,
      flags: flags,
      reasons: reasons,
      metrics: detectorResult.metrics,
      simhash: computeSimhash(content),
      repaired: existing?.repaired ?? false,
      displayedSourceOrigin: existing?.displayedSourceOrigin,
      displayedSourceName: existing?.displayedSourceName,
      displayedChapterUrl: existing?.displayedChapterUrl,
      displayedChapterIndex: existing?.displayedChapterIndex,
      originalContentHash: existing?.originalContentHash,
      originalSourceOrigin: existing?.originalSourceOrigin,
      originalSourceName: existing?.originalSourceName,
      detectedAt: existing?.detectedAt == null || existing!.detectedAt == 0
          ? now.millisecondsSinceEpoch
          : existing.detectedAt,
      updatedAt: now.millisecondsSinceEpoch,
    );
    await dao.upsertQualityRecord(record);
    return (verification: verification, record: record);
  }

  /// 安全清理預覽。
  SafeCleanupPlan previewCleanup(String content) => previewSafeCleanup(content);

  /// 套用安全清理：先存清理前版本，可 [undoSafeCleanup]。
  Future<ChapterInspectionOutcome> applySafeCleanup({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    required SafeCleanupPlan plan,
  }) async {
    if (!plan.changed) {
      throw const ChapterRepairException('沒有可安全清理的內容');
    }
    final now = _now;
    final previousRecord = await dao.getQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
    final current = await contentDao.getContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapter.url,
      ),
    );
    final original = current ?? plan.original;
    await _ensureVersion(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      role: 'pre_cleanup',
      content: original,
      contentHash: _sha256(original),
      sourceName: await _sourceName(book),
      createdAt: now,
    );
    await _ensureVersionIfAbsent(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      role: 'original',
      content: plan.original,
      contentHash: _sha256(plan.original),
      sourceName: await _sourceName(book),
      createdAt: now,
    );
    await _saveDisplayedContent(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      content: plan.cleaned,
      now: now,
    );
    final residual = _detector.detect(
      plan.cleaned,
      chapterTitle: chapter.title,
    );
    final previousKind = previousRecord?.kind;
    final kind =
        previousKind == ContentQualityKind.wrongBook ||
            previousKind == ContentQualityKind.duplicate
        ? previousKind!
        : (residual.isAbnormal
              ? residual.kind
              : (previousKind ?? residual.kind));
    final reasons = [
      ...?previousRecord?.reasons,
      '已安全清理：${plan.edits.map((e) => e.description).join('、')}',
    ];
    final hash = _sha256(plan.cleaned);
    final record = ChapterQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
      chapterUrl: chapter.url,
      contentHash: hash,
      kind: kind,
      confidence: residual.isHighConfidence
          ? ContentQualityConfidence.high
          : ContentQualityConfidence.medium,
      flags: residual.flags,
      reasons: reasons,
      metrics: residual.metrics,
      simhash: computeSimhash(plan.cleaned),
      repaired: true,
      displayedSourceOrigin: previousRecord?.displayedSourceOrigin,
      displayedSourceName: previousRecord?.displayedSourceName,
      displayedChapterUrl: previousRecord?.displayedChapterUrl,
      displayedChapterIndex: previousRecord?.displayedChapterIndex,
      originalContentHash:
          previousRecord?.originalContentHash ?? _sha256(plan.original),
      originalSourceOrigin: previousRecord?.originalSourceOrigin ?? book.origin,
      originalSourceName:
          previousRecord?.originalSourceName ?? await _sourceName(book),
      detectedAt:
          previousRecord?.detectedAt == null || previousRecord?.detectedAt == 0
          ? now.millisecondsSinceEpoch
          : previousRecord!.detectedAt,
      updatedAt: now.millisecondsSinceEpoch,
    );
    await dao.upsertQualityRecord(record);
    return ChapterInspectionOutcome(
      content: plan.cleaned,
      summary: record.toSummary(hasOriginal: true),
      repairedNow: true,
    );
  }

  /// 還原最近一次安全清理。
  Future<ChapterInspectionOutcome> undoSafeCleanup({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
  }) async {
    final version = await dao.getLatestVersion(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
      role: 'pre_cleanup',
    );
    if (version == null) {
      throw const ChapterRepairException('找不到可還原的清理前版本');
    }
    final now = _now;
    await _saveDisplayedContent(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      content: version.content,
      now: now,
    );
    // 還原後重新檢查，不自動再修。
    return inspectChapter(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      content: version.content,
      allowAutoRepair: false,
      enableCrossSource: false,
    );
  }

  /// 取得原始內容（被自動修復或清理前保留的版本）。
  Future<String?> getOriginalContent({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
  }) async {
    final version = await dao.getLatestVersion(
      origin: origin,
      bookUrl: bookUrl,
      chapterIndex: chapterIndex,
      role: 'original',
    );
    return version?.content;
  }

  /// 使用者按一般「重新抓取」前，先把目前正文收成版本（不覆蓋原版本）。
  Future<void> preserveCurrentVersion({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    String role = 'pre_refetch',
  }) async {
    final current = await currentStoredContent(book: book, chapter: chapter);
    if (current == null || current.isEmpty) return;
    final latest = await dao.getLatestVersion(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
      role: role,
    );
    if (latest != null && latest.content == current) return;
    await _ensureVersion(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      role: role,
      content: current,
      contentHash: _sha256(current),
      sourceName: await _sourceName(book),
      createdAt: _now,
    );
  }

  /// 取得前一個版本（清理／重抓前）。
  Future<ChapterContentVersion?> getLatestVersion({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
    required String role,
  }) => dao.getLatestVersion(
    origin: origin,
    bookUrl: bookUrl,
    chapterIndex: chapterIndex,
    role: role,
  );

  Future<List<dynamic>> getRawSnapshots({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
  }) => dao.getRawSnapshots(
    origin: origin,
    bookUrl: bookUrl,
    chapterIndex: chapterIndex,
  );

  /// 還原成原始內容（不刪除其他版本）。
  Future<ChapterInspectionOutcome> restoreOriginal({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
  }) async {
    final original = await getOriginalContent(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
    if (original == null) {
      throw const ChapterRepairException('找不到原始內容');
    }
    final current = await contentDao.getContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapter.url,
      ),
    );
    final now = _now;
    if (current != null && current != original) {
      await _ensureVersion(
        book: book,
        chapter: chapter,
        chapterIndex: chapterIndex,
        role: 'pre_restore',
        content: current,
        contentHash: _sha256(current),
        sourceName: await _sourceName(book),
        createdAt: now,
      );
    }
    await _saveDisplayedContent(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      content: original,
      now: now,
    );
    // 清除「已修復」紀錄，讓原始內容被重新檢查與標記。
    await dao.deleteQualityRecord(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
    return inspectChapter(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      content: original,
      allowAutoRepair: false,
      enableCrossSource: false,
    );
  }

  /// 取得目前存著的正文（不經閱讀器轉換），給清理預覽與規則修復樣本用。
  Future<String?> currentStoredContent({
    required Book book,
    required BookChapter chapter,
  }) => contentDao.getContent(
    contentKey: ReaderChapterContentDao.contentKey(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterUrl: chapter.url,
    ),
  );

  /// 取得目前書源名稱（給顯示用）。
  Future<String> currentSourceName(Book book) => _sourceName(book);

  /// 確認某書源在這本書／清單上是否已被隔離。
  Future<bool> isSourceQuarantined(String sourceOrigin, String bookUrl) async {
    final now = _now;
    final bookStat = await dao.getSourceQualityStat(
      sourceOrigin: sourceOrigin,
      scopeBookUrl: bookUrl,
    );
    final listStat = await dao.getSourceQualityStat(
      sourceOrigin: sourceOrigin,
      scopeBookUrl: '',
    );
    for (final stat in [bookStat, listStat]) {
      if (stat?.quarantinedUntil != null &&
          stat!.quarantinedUntil! > now.millisecondsSinceEpoch) {
        return true;
      }
    }
    return false;
  }

  /// 建／讀這本書的指紋；沒有好章節時退成書名／作者／簡介弱指紋。
  Future<BookFingerprint> fingerprintFor(
    Book book, {
    int? excludeChapterIndex,
  }) async {
    final cached = await dao.getBookFingerprint(
      origin: book.origin,
      bookUrl: book.bookUrl,
    );
    if (cached != null &&
        cached.fingerprintJson.isNotEmpty &&
        isCurrentFingerprintSampleHash(cached.sampleHash)) {
      try {
        final saved = BookFingerprint.decode(cached.fingerprintJson);
        final latest = await contentDao.getLatestReadyUpdatedAt(
          origin: book.origin,
          bookUrl: book.bookUrl,
        );
        final sameMetadata =
            saved.name == book.name &&
            saved.author == book.author &&
            saved.intro == (book.intro ?? '');
        // 弱指紋快取在有新的 clean 章節紀錄後要重算，避免永遠停在弱指紋。
        final canUseCached =
            saved.hasStrongSamples ||
            !(await dao.hasFingerprintSampleRecord(
              origin: book.origin,
              bookUrl: book.bookUrl,
            ));
        if (sameMetadata && cached.updatedAt > latest && canUseCached) {
          return saved;
        }
      } catch (_) {
        // 壞掉就重建。
      }
    }

    final anchor = excludeChapterIndex ?? 0;
    var entries = await contentDao.getReadyEntriesByBook(
      origin: book.origin,
      bookUrl: book.bookUrl,
      minChapterIndex: anchor - 24,
      maxChapterIndex: anchor + 24,
      limit: 32,
    );
    if (entries.length < 2) {
      final recent = await contentDao.getReadyEntriesByBook(
        origin: book.origin,
        bookUrl: book.bookUrl,
        limit: 16,
        newestFirst: true,
      );
      if (recent.length > entries.length) entries = recent;
    }
    final records = await dao.getQualityRecordsByBook(
      origin: book.origin,
      bookUrl: book.bookUrl,
    );
    final byIndex = {for (final record in records) record.chapterIndex: record};
    // 同一時間預載的多章，內容都先寫進 DB、品質紀錄還沒到齊；不能拿這些
    // 還沒檢查過的章節互相當指紋樣本，否則同源的串書章節會互相「認證」成
    // 正常，把真正的書本指紋污染成另一本小說的詞。
    final weakReference = buildBookFingerprint(
      name: book.name,
      author: book.author,
      intro: book.intro ?? '',
      goodChapters: const [],
    );
    final metadataTerms = weakReference.metadataTerms;

    final candidates = entries.where((entry) {
      if (entry.chapterIndex == excludeChapterIndex) return false;
      final content = entry.content;
      if (content == null || content.trim().isEmpty) return false;
      final record = byIndex[entry.chapterIndex];
      if (record == null) return false;
      final contentHash = _sha256(content);
      if (record.contentHash != contentHash) return false;
      if (record.kind.isAbnormal && !record.repaired) return false;
      if (record.repaired) return true;
      // 舊版留下的 clean 紀錄可能來自被污染的指紋；只有真的對上書名／
      // 作者／簡介詞的章節才能當樣本。
      if (metadataTerms.isNotEmpty &&
          weakReference.compare(content).metadataOverlap < 0.01) {
        return false;
      }
      return true;
    }).toList();

    // 靠近目前章節的好章節優先，最多 8 章。
    final effectiveAnchor =
        excludeChapterIndex ??
        (entries.isEmpty ? 0 : entries.last.chapterIndex);
    candidates.sort((a, b) {
      final da = (a.chapterIndex - effectiveAnchor).abs();
      final db = (b.chapterIndex - effectiveAnchor).abs();
      final compare = da.compareTo(db);
      if (compare != 0) return compare;
      return b.chapterIndex.compareTo(a.chapterIndex);
    });
    final samples = candidates.take(8).toList(growable: false);
    final sampleHash =
        '$fingerprintSampleVersion|${hashContentQuick([book.name, book.author, book.intro ?? '', for (final sample in samples) '${sample.chapterIndex}:${_sha256(sample.content ?? '')}'].join('|'))}';
    if (cached != null &&
        cached.sampleHash == sampleHash &&
        cached.fingerprintJson.isNotEmpty) {
      try {
        return BookFingerprint.decode(cached.fingerprintJson);
      } catch (_) {
        // 壞掉就重建。
      }
    }
    final fingerprint = buildBookFingerprint(
      name: book.name,
      author: book.author,
      intro: book.intro ?? '',
      goodChapters: [
        for (final sample in samples)
          (
            contentHash: _sha256(sample.content ?? ''),
            content: sample.content ?? '',
          ),
      ],
    );
    await dao.putBookFingerprint(
      origin: book.origin,
      bookUrl: book.bookUrl,
      fingerprintJson: fingerprint.encode(),
      sampleChapterCount: fingerprint.sampleCount,
      sampleHash: sampleHash,
      updatedAt: _now,
    );
    return fingerprint;
  }

  /// 整本檢查（書詳情用）：不觸發跨書源網路查詢，只做本機判斷與統計。
  Future<BookQualityOverview> scanBook(Book book) async {
    await _maybePurge();
    final entries = await contentDao.getReadyEntriesByBook(
      origin: book.origin,
      bookUrl: book.bookUrl,
    );
    final found = <int, ChapterQualitySummary>{};
    for (final entry in entries) {
      final content = entry.content;
      if (content == null || content.trim().isEmpty) continue;
      final existing = await dao.getQualityRecord(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterIndex: entry.chapterIndex,
      );
      if (existing != null && existing.contentHash == _sha256(content)) {
        final versions = await dao.getContentVersions(
          origin: book.origin,
          bookUrl: book.bookUrl,
          chapterIndex: entry.chapterIndex,
        );
        final snapshots = await dao.getRawSnapshots(
          origin: book.origin,
          bookUrl: book.bookUrl,
          chapterIndex: entry.chapterIndex,
        );
        found[entry.chapterIndex] = existing.toSummary(
          hasOriginal: versions.any((v) => v.role == 'original'),
          hasRawSnapshot: snapshots.isNotEmpty,
        );
        continue;
      }
      final chapter = BookChapter(
        url: entry.chapterUrl,
        title: '第 ${entry.chapterIndex + 1} 章',
        bookUrl: entry.bookUrl,
        index: entry.chapterIndex,
      );
      final outcome = await inspectChapter(
        book: book,
        chapter: chapter,
        chapterIndex: entry.chapterIndex,
        content: content,
        allowAutoRepair: false,
        enableCrossSource: false,
      );
      found[entry.chapterIndex] = outcome.summary;
    }
    // 有品質紀錄但內文不在快取裡的異常章也要列出。
    final records = await dao.getAbnormalQualityRecordsByBook(
      origin: book.origin,
      bookUrl: book.bookUrl,
    );
    for (final record in records) {
      found.putIfAbsent(
        record.chapterIndex,
        () => record.toSummary(hasOriginal: true),
      );
    }
    final items = found.values.toList()
      ..sort((a, b) => a.chapterIndex.compareTo(b.chapterIndex));
    return BookQualityOverview(
      totalChecked: entries.length,
      items: items.where((item) => item.isAbnormal).toList(growable: false),
      updatedAt: _now,
    );
  }

  /// 批次重新檢查已存章節（書詳情用）：不看先前品質紀錄的快取，逐章重新判定，
  /// 不自動覆蓋內容、不觸發跨書源網路查詢；回報進度並可中途取消。
  Future<ChapterBatchCheckResult> recheckStoredChapters(
    Book book, {
    void Function(ChapterBatchCheckProgress progress)? onProgress,
    CancelToken? cancelToken,
  }) async {
    await _maybePurge();
    final entries = await contentDao.getReadyEntriesByBook(
      origin: book.origin,
      bookUrl: book.bookUrl,
    );
    final inspectable = entries
        .where(
          (entry) => entry.content != null && entry.content!.trim().isNotEmpty,
        )
        .toList(growable: false);
    final total = inspectable.length;
    onProgress?.call(ChapterBatchCheckProgress(completed: 0, total: total));
    final found = <int, ChapterQualitySummary>{};
    var done = 0;
    var cancelled = false;
    for (final entry in inspectable) {
      if (cancelToken?.isCancelled ?? false) {
        cancelled = true;
        break;
      }
      final chapter = BookChapter(
        url: entry.chapterUrl,
        title: '第 ${entry.chapterIndex + 1} 章',
        bookUrl: entry.bookUrl,
        index: entry.chapterIndex,
      );
      final outcome = await inspectChapter(
        book: book,
        chapter: chapter,
        chapterIndex: entry.chapterIndex,
        content: entry.content!,
        allowAutoRepair: false,
        enableCrossSource: false,
        bypassVerificationCache: true,
      );
      found[entry.chapterIndex] = outcome.summary;
      done += 1;
      onProgress?.call(
        ChapterBatchCheckProgress(completed: done, total: total),
      );
      if (done < total) {
        if (cancelToken?.isCancelled ?? false) {
          cancelled = true;
          break;
        }
        // 讓每一章的進度有機會畫到畫面上，也讓取消鈕即時收到點擊。
        await Future<void>.delayed(Duration.zero);
      }
    }
    if (!cancelled) {
      // 有品質紀錄但內文不在快取裡的異常章也要列出（同 [scanBook]）。
      final records = await dao.getAbnormalQualityRecordsByBook(
        origin: book.origin,
        bookUrl: book.bookUrl,
      );
      for (final record in records) {
        found.putIfAbsent(
          record.chapterIndex,
          () => record.toSummary(hasOriginal: true),
        );
      }
    }
    final items = found.values.toList()
      ..sort((a, b) => a.chapterIndex.compareTo(b.chapterIndex));
    return ChapterBatchCheckResult(
      overview: BookQualityOverview(
        totalChecked: done,
        items: items.where((item) => item.isAbnormal).toList(growable: false),
        updatedAt: _now,
      ),
      checked: done,
      total: total,
      cancelled: cancelled,
    );
  }

  /// 抓取／重抓原始頁面存證（AI 規則修復前確保有原始 HTML）。
  Future<bool> captureRawSnapshot({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
  }) async {
    final source = await sourceDao.getByUrl(book.origin);
    if (source == null) return false;
    try {
      final snapshot = await service.getContentWithSnapshot(
        source,
        book,
        chapter,
        nextChapterUrl: null,
      );
      return await _saveRawSnapshotIfAny(
        book: book,
        chapter: chapter,
        chapterIndex: chapterIndex,
        rawSnapshot: snapshot,
        now: _now,
      );
    } catch (_) {
      return false;
    }
  }

  Future<List<ChapterRawSnapshotRow>> rawSnapshotsFor({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
  }) => dao.getRawSnapshots(
    origin: origin,
    bookUrl: bookUrl,
    chapterIndex: chapterIndex,
  );

  // ───────────── 內部 ─────────────

  Future<String> _sourceName(Book book) async {
    if (book.originName.trim().isNotEmpty) return book.originName;
    final source = await sourceDao.getByUrl(book.origin);
    return source?.bookSourceName ?? book.origin;
  }

  Future<List<int>> _nearbyLengths({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
  }) async {
    var entries = await contentDao.getReadyEntriesByBook(
      origin: origin,
      bookUrl: bookUrl,
      minChapterIndex: chapterIndex - 8,
      maxChapterIndex: chapterIndex + 8,
      limit: 16,
    );
    if (entries.length < 2) {
      final recent = await contentDao.getReadyEntriesByBook(
        origin: origin,
        bookUrl: bookUrl,
        limit: 12,
        newestFirst: true,
      );
      if (recent.length > entries.length) entries = recent;
    }
    final others =
        entries
            .where(
              (entry) =>
                  entry.chapterIndex != chapterIndex &&
                  entry.content != null &&
                  entry.content!.trim().isNotEmpty,
            )
            .toList()
          ..sort((a, b) {
            final da = (a.chapterIndex - chapterIndex).abs();
            final db = (b.chapterIndex - chapterIndex).abs();
            return da.compareTo(db);
          });
    return [
      for (final entry in others.take(6))
        entry.content!.replaceAll(RegExp(r'\s+'), '').runes.length,
    ];
  }

  Future<({ChapterQualityRecord record, String simhash, String label})?>
  _findDuplicate({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
    required String contentHash,
    required String simhash,
    required int contentLength,
  }) async {
    bool matches(ChapterQualityRecord other) {
      if (other.contentHash == contentHash) return true;
      // 近似重複要夠長、長度相近才比 SimHash，避免極短正文或同模板章節誤判。
      if (contentLength < 200 || other.metrics.length < 200) return false;
      final longer = contentLength > other.metrics.length
          ? contentLength
          : other.metrics.length;
      final shorter = contentLength < other.metrics.length
          ? contentLength
          : other.metrics.length;
      if (longer / shorter > 1.4) return false;
      return other.simhash.length == 16 &&
          simhash.length == 16 &&
          simhashDistance(simhash, other.simhash) <= 6;
    }

    // 同書其他章。
    final sameBook = await dao.getQualityRecordsByBook(
      origin: origin,
      bookUrl: bookUrl,
    );
    for (final other in sameBook) {
      if (other.chapterIndex == chapterIndex) continue;
      if (matches(other)) {
        return (
          record: other,
          simhash: other.simhash,
          label: '本書第 ${other.chapterIndex + 1} 章',
        );
      }
    }
    // 其他書：短章節不做跨書近似重複掃描，省去每次開章都查一大圈品質紀錄。
    if (contentLength < 200) return null;
    final candidates = await dao.getDuplicateCandidates(
      origin: origin,
      bookUrl: bookUrl,
      chapterIndex: chapterIndex,
      simhash: simhash,
      contentHash: contentHash,
    );
    for (final other in candidates) {
      if (matches(other)) {
        return (
          record: other,
          simhash: other.simhash,
          label: '其他書籍第 ${other.chapterIndex + 1} 章',
        );
      }
    }
    return null;
  }

  Future<bool> _saveRawSnapshotIfAny({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    required ContentFetchSnapshot? rawSnapshot,
    required DateTime now,
  }) async {
    if (rawSnapshot == null || rawSnapshot.pages.isEmpty) return false;
    final sourceName = await _sourceName(book);
    for (final page in rawSnapshot.pages) {
      final id = '${book.origin}|${book.bookUrl}|$chapterIndex|${page.pageUrl}';
      final stableId = _sha256(id).substring(0, 24);
      await dao.insertRawSnapshot(
        id: stableId,
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterIndex: chapterIndex,
        chapterUrl: chapter.url,
        sourceOrigin: book.origin,
        page: RawPageSnapshot(
          pageUrl: page.pageUrl,
          body: page.body,
          contentType: page.contentType,
          metadata: {...page.metadata, 'sourceName': sourceName},
        ),
        capturedAt: now,
        expiresAt: now.add(snapshotTtl),
      );
    }
    return true;
  }

  Future<void> _ensureVersion({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    required String role,
    required String content,
    required String contentHash,
    required String sourceName,
    required DateTime createdAt,
    String? sourceOrigin,
    String? sourceChapterUrl,
    Map<String, Object?> metadata = const {},
  }) async {
    await dao.insertContentVersion(
      ChapterContentVersion(
        id: _uuid.v4(),
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterIndex: chapterIndex,
        chapterUrl: chapter.url,
        role: role,
        content: content,
        contentHash: contentHash,
        sourceOrigin: sourceOrigin ?? book.origin,
        sourceName: sourceName,
        sourceChapterUrl: sourceChapterUrl ?? chapter.url,
        metadata: metadata,
        createdAt: createdAt.millisecondsSinceEpoch,
      ),
    );
  }

  Future<void> _ensureVersionIfAbsent({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    required String role,
    required String content,
    required String contentHash,
    required String sourceName,
    required DateTime createdAt,
  }) async {
    final existing = await dao.getLatestVersion(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
      role: role,
    );
    if (existing != null) return;
    await _ensureVersion(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      role: role,
      content: content,
      contentHash: contentHash,
      sourceName: sourceName,
      createdAt: createdAt,
    );
  }

  Future<void> _saveRepairContent({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    required String content,
    required String contentHash,
    required String sourceOrigin,
    required String sourceName,
    required String sourceChapterUrl,
    required int sourceChapterIndex,
    required DateTime now,
  }) async {
    await _ensureVersion(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      role: 'repair',
      content: content,
      contentHash: contentHash,
      sourceName: sourceName,
      sourceOrigin: sourceOrigin,
      sourceChapterUrl: sourceChapterUrl,
      createdAt: now,
      metadata: {'sourceChapterIndex': sourceChapterIndex},
    );
    await _saveDisplayedContent(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      content: content,
      now: now,
    );
  }

  Future<void> _saveDisplayedContent({
    required Book book,
    required BookChapter chapter,
    required int chapterIndex,
    required String content,
    required DateTime now,
  }) {
    return contentDao.saveContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapter.url,
      ),
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterUrl: chapter.url,
      chapterIndex: chapterIndex,
      content: content,
      updatedAt: now.millisecondsSinceEpoch,
    );
  }

  static String _sha256(String content) =>
      sha256.convert(utf8.encode(content)).toString();
}
