import 'dart:convert';

/// 正文品質分類。付費／登入牆和亂碼、防盜、串書分開，畫面才知道該給哪種處理。
enum ContentQualityKind {
  clean,
  empty,
  garbled,
  antiTheft,
  wrongBook,
  duplicate,
  paywall,
  loginRequired,
  lengthOutlier;

  bool get isAbnormal => this != clean;
  bool get isPaywallOrLogin => this == paywall || this == loginRequired;
  bool get isWrongBookLike => this == wrongBook || this == duplicate;
}

/// 異常種類的中文標籤（UI 共用，不可翻譯）。
String contentQualityKindLabel(ContentQualityKind kind) => switch (kind) {
  ContentQualityKind.wrongBook => '疑似串書（內容是別的書）',
  ContentQualityKind.duplicate => '與其他章節重複',
  ContentQualityKind.garbled => '亂碼／防盜字元',
  ContentQualityKind.antiTheft => '防盜注入文字',
  ContentQualityKind.paywall => '付費提示',
  ContentQualityKind.loginRequired => '需要登入',
  ContentQualityKind.lengthOutlier => '字數異常',
  ContentQualityKind.empty => '內容為空',
  ContentQualityKind.clean => '正常',
};

enum ContentQualityConfidence { none, low, medium, high }

/// 偵測到的細項。同一章可能同時有多個。
enum ContentQualityFlag {
  emptyContent,
  controlChars,
  puaChars,
  zeroWidthChars,
  lowCjkRatio,
  rareChars,
  repeatedInjection,
  punctuationChaos,
  lengthOutlier,
  paywallMarker,
  loginMarker,
  wrongBookOverlap,
  newEntityCluster,
  duplicateText,
}

class ContentQualityMetrics {
  const ContentQualityMetrics({
    this.length = 0,
    this.cjkRatio = 0,
    this.rareCjkRatio = 0,
    this.puaRatio = 0,
    this.controlCount = 0,
    this.zeroWidthCount = 0,
    this.repeatedInjectionCoverage = 0,
    this.punctuationRatio = 0,
    this.nearbyMedianLength = 0,
  });

  final int length;
  final double cjkRatio;
  final double rareCjkRatio;
  final double puaRatio;
  final int controlCount;
  final int zeroWidthCount;
  final double repeatedInjectionCoverage;
  final double punctuationRatio;
  final int nearbyMedianLength;

  Map<String, Object?> toJson() => {
    'length': length,
    'cjkRatio': double.parse(cjkRatio.toStringAsFixed(4)),
    'rareCjkRatio': double.parse(rareCjkRatio.toStringAsFixed(4)),
    'puaRatio': double.parse(puaRatio.toStringAsFixed(4)),
    'controlCount': controlCount,
    'zeroWidthCount': zeroWidthCount,
    'repeatedInjectionCoverage': double.parse(
      repeatedInjectionCoverage.toStringAsFixed(4),
    ),
    'punctuationRatio': double.parse(punctuationRatio.toStringAsFixed(4)),
    'nearbyMedianLength': nearbyMedianLength,
  };

  factory ContentQualityMetrics.fromJson(Map<String, dynamic> json) =>
      ContentQualityMetrics(
        length: (json['length'] as num?)?.toInt() ?? 0,
        cjkRatio: (json['cjkRatio'] as num?)?.toDouble() ?? 0,
        rareCjkRatio: (json['rareCjkRatio'] as num?)?.toDouble() ?? 0,
        puaRatio: (json['puaRatio'] as num?)?.toDouble() ?? 0,
        controlCount: (json['controlCount'] as num?)?.toInt() ?? 0,
        zeroWidthCount: (json['zeroWidthCount'] as num?)?.toInt() ?? 0,
        repeatedInjectionCoverage:
            (json['repeatedInjectionCoverage'] as num?)?.toDouble() ?? 0,
        punctuationRatio: (json['punctuationRatio'] as num?)?.toDouble() ?? 0,
        nearbyMedianLength: (json['nearbyMedianLength'] as num?)?.toInt() ?? 0,
      );
}

/// 書本指紋比對結果的摘要。
class FingerprintMatchSummary {
  const FingerprintMatchSummary({
    this.bigramOverlap = 0,
    this.entityOverlap = 0,
    this.metadataOverlap = 0,
    this.newEntityRatio = 0,
    this.matchedEntities = const [],
    this.newEntities = const [],
    this.hasStrongSamples = false,
    this.aligned = false,
    this.diverged = false,
  });

  final double bigramOverlap;
  final double entityOverlap;
  final double metadataOverlap;
  final double newEntityRatio;
  final List<String> matchedEntities;
  final List<String> newEntities;
  final bool hasStrongSamples;
  final bool aligned;
  final bool diverged;

  bool get hasOverlap =>
      bigramOverlap > 0.04 || entityOverlap > 0.12 || metadataOverlap > 0.34;

  Map<String, Object?> toJson() => {
    'bigramOverlap': double.parse(bigramOverlap.toStringAsFixed(4)),
    'entityOverlap': double.parse(entityOverlap.toStringAsFixed(4)),
    'metadataOverlap': double.parse(metadataOverlap.toStringAsFixed(4)),
    'newEntityRatio': double.parse(newEntityRatio.toStringAsFixed(4)),
    'matchedEntities': matchedEntities,
    'newEntities': newEntities,
    'hasStrongSamples': hasStrongSamples,
    'aligned': aligned,
    'diverged': diverged,
  };

  factory FingerprintMatchSummary.fromJson(Map<String, dynamic> json) =>
      FingerprintMatchSummary(
        bigramOverlap: (json['bigramOverlap'] as num?)?.toDouble() ?? 0,
        entityOverlap: (json['entityOverlap'] as num?)?.toDouble() ?? 0,
        metadataOverlap: (json['metadataOverlap'] as num?)?.toDouble() ?? 0,
        newEntityRatio: (json['newEntityRatio'] as num?)?.toDouble() ?? 0,
        matchedEntities: _stringList(json['matchedEntities']),
        newEntities: _stringList(json['newEntities']),
        hasStrongSamples: json['hasStrongSamples'] == true,
        aligned: json['aligned'] == true,
        diverged: json['diverged'] == true,
      );
}

class ContentQualityAssessment {
  const ContentQualityAssessment({
    required this.kind,
    required this.confidence,
    this.flags = const <ContentQualityFlag>{},
    this.reasons = const <String>[],
    this.metrics = const ContentQualityMetrics(),
    this.fingerprint,
  });

  final ContentQualityKind kind;
  final ContentQualityConfidence confidence;
  final Set<ContentQualityFlag> flags;
  final List<String> reasons;
  final ContentQualityMetrics metrics;
  final FingerprintMatchSummary? fingerprint;

  bool get isAbnormal => kind.isAbnormal;
  bool get isPaywallOrLogin => kind.isPaywallOrLogin;
  bool get isWrongBookLike => kind.isWrongBookLike;
  bool get isHighConfidence => confidence == ContentQualityConfidence.high;
  bool get isMediumOrHigher =>
      confidence == ContentQualityConfidence.medium ||
      confidence == ContentQualityConfidence.high;
  bool hasFlag(ContentQualityFlag flag) => flags.contains(flag);

  ContentQualityAssessment copyWith({
    ContentQualityKind? kind,
    ContentQualityConfidence? confidence,
    Set<ContentQualityFlag>? flags,
    List<String>? reasons,
    ContentQualityMetrics? metrics,
    FingerprintMatchSummary? fingerprint,
  }) => ContentQualityAssessment(
    kind: kind ?? this.kind,
    confidence: confidence ?? this.confidence,
    flags: flags ?? this.flags,
    reasons: reasons ?? this.reasons,
    metrics: metrics ?? this.metrics,
    fingerprint: fingerprint ?? this.fingerprint,
  );

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'confidence': confidence.name,
    'flags': flags.map((f) => f.name).toList(),
    'reasons': reasons,
    'metrics': metrics.toJson(),
    if (fingerprint != null) 'fingerprint': fingerprint!.toJson(),
  };

  factory ContentQualityAssessment.fromJson(Map<String, dynamic> json) =>
      ContentQualityAssessment(
        kind: _kindByName(json['kind']),
        confidence: _confidenceByName(json['confidence']),
        flags: {
          for (final item in _stringList(json['flags'])) ?_flagByName(item),
        },
        reasons: _stringList(json['reasons']),
        metrics: ContentQualityMetrics.fromJson(_mapOf(json['metrics'])),
        fingerprint: json['fingerprint'] == null
            ? null
            : FingerprintMatchSummary.fromJson(_mapOf(json['fingerprint'])),
      );
}

/// 持久化的每章品質紀錄。對應 `chapter_quality_records` 表。
class ChapterQualityRecord {
  const ChapterQualityRecord({
    required this.origin,
    required this.bookUrl,
    required this.chapterIndex,
    required this.chapterUrl,
    required this.contentHash,
    required this.kind,
    required this.confidence,
    this.flags = const <ContentQualityFlag>{},
    this.reasons = const <String>[],
    this.metrics = const ContentQualityMetrics(),
    this.simhash = '',
    this.repaired = false,
    this.displayedSourceOrigin,
    this.displayedSourceName,
    this.displayedChapterUrl,
    this.displayedChapterIndex,
    this.originalContentHash,
    this.originalSourceOrigin,
    this.originalSourceName,
    this.detectedAt = 0,
    this.updatedAt = 0,
  });

  final String origin;
  final String bookUrl;
  final int chapterIndex;
  final String chapterUrl;
  final String contentHash;
  final ContentQualityKind kind;
  final ContentQualityConfidence confidence;
  final Set<ContentQualityFlag> flags;
  final List<String> reasons;
  final ContentQualityMetrics metrics;
  final String simhash;
  final bool repaired;
  final String? displayedSourceOrigin;
  final String? displayedSourceName;
  final String? displayedChapterUrl;
  final int? displayedChapterIndex;
  final String? originalContentHash;
  final String? originalSourceOrigin;
  final String? originalSourceName;
  final int detectedAt;
  final int updatedAt;

  ContentQualityAssessment get assessment => ContentQualityAssessment(
    kind: kind,
    confidence: confidence,
    flags: flags,
    reasons: reasons,
    metrics: metrics,
  );

  ChapterQualitySummary toSummary({
    bool hasOriginal = false,
    bool hasRawSnapshot = false,
  }) => ChapterQualitySummary(
    bookUrl: bookUrl,
    origin: origin,
    chapterIndex: chapterIndex,
    chapterUrl: chapterUrl,
    contentHash: contentHash,
    kind: kind,
    confidence: confidence,
    reasons: reasons,
    repaired: repaired,
    displayedSourceName: displayedSourceName,
    displayedSourceOrigin: displayedSourceOrigin,
    hasOriginal: hasOriginal,
    hasRawSnapshot: hasRawSnapshot,
    updatedAt: updatedAt,
  );

  ChapterQualityRecord copyWith({
    String? chapterUrl,
    String? contentHash,
    ContentQualityKind? kind,
    ContentQualityConfidence? confidence,
    Set<ContentQualityFlag>? flags,
    List<String>? reasons,
    ContentQualityMetrics? metrics,
    String? simhash,
    bool? repaired,
    String? displayedSourceOrigin,
    String? displayedSourceName,
    String? displayedChapterUrl,
    int? displayedChapterIndex,
    String? originalContentHash,
    String? originalSourceOrigin,
    String? originalSourceName,
    int? detectedAt,
    int? updatedAt,
  }) => ChapterQualityRecord(
    origin: origin,
    bookUrl: bookUrl,
    chapterIndex: chapterIndex,
    chapterUrl: chapterUrl ?? this.chapterUrl,
    contentHash: contentHash ?? this.contentHash,
    kind: kind ?? this.kind,
    confidence: confidence ?? this.confidence,
    flags: flags ?? this.flags,
    reasons: reasons ?? this.reasons,
    metrics: metrics ?? this.metrics,
    simhash: simhash ?? this.simhash,
    repaired: repaired ?? this.repaired,
    displayedSourceOrigin: displayedSourceOrigin ?? this.displayedSourceOrigin,
    displayedSourceName: displayedSourceName ?? this.displayedSourceName,
    displayedChapterUrl: displayedChapterUrl ?? this.displayedChapterUrl,
    displayedChapterIndex: displayedChapterIndex ?? this.displayedChapterIndex,
    originalContentHash: originalContentHash ?? this.originalContentHash,
    originalSourceOrigin: originalSourceOrigin ?? this.originalSourceOrigin,
    originalSourceName: originalSourceName ?? this.originalSourceName,
    detectedAt: detectedAt ?? this.detectedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'origin': origin,
    'bookUrl': bookUrl,
    'chapterIndex': chapterIndex,
    'chapterUrl': chapterUrl,
    'contentHash': contentHash,
    'kind': kind.name,
    'confidence': confidence.name,
    'flags': flags.map((f) => f.name).toList(),
    'reasons': reasons,
    'metrics': metrics.toJson(),
    'simhash': simhash,
    'repaired': repaired ? 1 : 0,
    'displayedSourceOrigin': displayedSourceOrigin,
    'displayedSourceName': displayedSourceName,
    'displayedChapterUrl': displayedChapterUrl,
    'displayedChapterIndex': displayedChapterIndex,
    'originalContentHash': originalContentHash,
    'originalSourceOrigin': originalSourceOrigin,
    'originalSourceName': originalSourceName,
    'detectedAt': detectedAt,
    'updatedAt': updatedAt,
  };

  factory ChapterQualityRecord.fromJson(Map<String, dynamic> json) =>
      ChapterQualityRecord(
        origin: json['origin']?.toString() ?? '',
        bookUrl: json['bookUrl']?.toString() ?? '',
        chapterIndex: (json['chapterIndex'] as num?)?.toInt() ?? 0,
        chapterUrl: json['chapterUrl']?.toString() ?? '',
        contentHash: json['contentHash']?.toString() ?? '',
        kind: _kindByName(json['kind']),
        confidence: _confidenceByName(json['confidence']),
        flags: {
          for (final item in _stringList(json['flags'])) ?_flagByName(item),
        },
        reasons: _stringList(json['reasons']),
        metrics: ContentQualityMetrics.fromJson(_mapOf(json['metrics'])),
        simhash: json['simhash']?.toString() ?? '',
        repaired:
            json['repaired'] == true ||
            json['repaired'] == 1 ||
            json['repaired'] == '1',
        displayedSourceOrigin: json['displayedSourceOrigin'] as String?,
        displayedSourceName: json['displayedSourceName'] as String?,
        displayedChapterUrl: json['displayedChapterUrl'] as String?,
        displayedChapterIndex: (json['displayedChapterIndex'] as num?)?.toInt(),
        originalContentHash: json['originalContentHash'] as String?,
        originalSourceOrigin: json['originalSourceOrigin'] as String?,
        originalSourceName: json['originalSourceName'] as String?,
        detectedAt: (json['detectedAt'] as num?)?.toInt() ?? 0,
        updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
      );
}

/// 給閱讀器與書詳情畫面看的摘要，不帶正文。
class ChapterQualitySummary {
  const ChapterQualitySummary({
    required this.bookUrl,
    required this.origin,
    required this.chapterIndex,
    required this.chapterUrl,
    required this.contentHash,
    required this.kind,
    required this.confidence,
    this.reasons = const <String>[],
    this.repaired = false,
    this.displayedSourceName,
    this.displayedSourceOrigin,
    this.hasOriginal = false,
    this.hasRawSnapshot = false,
    this.updatedAt = 0,
  });

  final String bookUrl;
  final String origin;
  final int chapterIndex;
  final String chapterUrl;
  final String contentHash;
  final ContentQualityKind kind;
  final ContentQualityConfidence confidence;
  final List<String> reasons;
  final bool repaired;
  final String? displayedSourceName;
  final String? displayedSourceOrigin;
  final bool hasOriginal;
  final bool hasRawSnapshot;
  final int updatedAt;

  bool get isAbnormal => kind.isAbnormal;
  bool get isWrongBookLike => kind.isWrongBookLike;
  bool get isPaywallOrLogin => kind.isPaywallOrLogin;
  bool get isHighConfidence => confidence == ContentQualityConfidence.high;

  String get primaryReason => reasons.isEmpty ? '正文可能異常' : reasons.first;

  ChapterQualitySummary copyWith({
    String? contentHash,
    ContentQualityKind? kind,
    ContentQualityConfidence? confidence,
    List<String>? reasons,
    bool? repaired,
    String? displayedSourceName,
    String? displayedSourceOrigin,
    bool? hasOriginal,
    bool? hasRawSnapshot,
    int? updatedAt,
  }) => ChapterQualitySummary(
    bookUrl: bookUrl,
    origin: origin,
    chapterIndex: chapterIndex,
    chapterUrl: chapterUrl,
    contentHash: contentHash ?? this.contentHash,
    kind: kind ?? this.kind,
    confidence: confidence ?? this.confidence,
    reasons: reasons ?? this.reasons,
    repaired: repaired ?? this.repaired,
    displayedSourceName: displayedSourceName ?? this.displayedSourceName,
    displayedSourceOrigin: displayedSourceOrigin ?? this.displayedSourceOrigin,
    hasOriginal: hasOriginal ?? this.hasOriginal,
    hasRawSnapshot: hasRawSnapshot ?? this.hasRawSnapshot,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// 正文版本（原始、修復、清理前…）。一個版本一列，不覆蓋銷毀。
class ChapterContentVersion {
  const ChapterContentVersion({
    required this.id,
    required this.origin,
    required this.bookUrl,
    required this.chapterIndex,
    required this.chapterUrl,
    required this.role,
    required this.content,
    required this.contentHash,
    this.sourceOrigin,
    this.sourceName,
    this.sourceChapterUrl,
    this.metadata = const <String, Object?>{},
    this.createdAt = 0,
  });

  final String id;
  final String origin;
  final String bookUrl;
  final int chapterIndex;
  final String chapterUrl;
  final String role;
  final String content;
  final String contentHash;
  final String? sourceOrigin;
  final String? sourceName;
  final String? sourceChapterUrl;
  final Map<String, Object?> metadata;
  final int createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'origin': origin,
    'bookUrl': bookUrl,
    'chapterIndex': chapterIndex,
    'chapterUrl': chapterUrl,
    'role': role,
    'content': content,
    'contentHash': contentHash,
    'sourceOrigin': sourceOrigin,
    'sourceName': sourceName,
    'sourceChapterUrl': sourceChapterUrl,
    'metadata': metadata,
    'createdAt': createdAt,
  };
}

/// 抓取時留下的原始頁面（HTML/回應），給規則修復與日後重抓用。
class RawPageSnapshot {
  const RawPageSnapshot({
    required this.pageUrl,
    required this.body,
    this.contentType = 'text/html',
    this.metadata = const <String, Object?>{},
  });

  final String pageUrl;
  final String body;
  final String contentType;
  final Map<String, Object?> metadata;
}

/// 一頁抓取結果連原始頁面。
class ContentRawSnapshot {
  const ContentRawSnapshot({
    required this.content,
    this.pages = const <RawPageSnapshot>[],
  });

  final String content;
  final List<RawPageSnapshot> pages;

  bool get isEmpty => pages.isEmpty;
}

enum ChapterVerificationStatus {
  confirmedWrongBook,
  currentLikelyGood,
  inconclusive,
  noAlternative,
  skipped,
}

class AlternativeChapterMatch {
  const AlternativeChapterMatch({
    required this.sourceOrigin,
    required this.sourceName,
    required this.chapterIndex,
    required this.chapterTitle,
    required this.chapterUrl,
    required this.content,
    required this.alignedWithBook,
    required this.fingerprintOverlap,
    required this.clean,
    this.reasons = const <String>[],
  });

  final String sourceOrigin;
  final String sourceName;
  final int chapterIndex;
  final String chapterTitle;
  final String chapterUrl;
  final String content;
  final bool alignedWithBook;
  final double fingerprintOverlap;
  final bool clean;
  final List<String> reasons;

  Map<String, Object?> toJson({bool includeContent = false}) => {
    'sourceOrigin': sourceOrigin,
    'sourceName': sourceName,
    'chapterIndex': chapterIndex,
    'chapterTitle': chapterTitle,
    'chapterUrl': chapterUrl,
    'contentHash': _hashForCache(content),
    if (includeContent) 'content': content,
    'alignedWithBook': alignedWithBook,
    'fingerprintOverlap': fingerprintOverlap,
    'clean': clean,
    'reasons': reasons,
  };
}

String _hashForCache(String value) {
  // 只用於摘要 key，不需要密碼學用途；呼叫端要密碼學雜湊時自己算。
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

class ChapterVerificationResult {
  const ChapterVerificationResult({
    required this.status,
    required this.checkedAt,
    this.alternatives = const <AlternativeChapterMatch>[],
    this.reasons = const <String>[],
    this.currentOverlap = 0,
    this.usedCache = false,
  });

  final ChapterVerificationStatus status;
  final DateTime checkedAt;
  final List<AlternativeChapterMatch> alternatives;
  final List<String> reasons;
  final double currentOverlap;
  final bool usedCache;

  bool get confirmed => status == ChapterVerificationStatus.confirmedWrongBook;
  AlternativeChapterMatch? get bestAlternative {
    for (final alt in alternatives) {
      if (alt.alignedWithBook && alt.clean && alt.content.trim().isNotEmpty) {
        return alt;
      }
    }
    return null;
  }

  ChapterVerificationResult copyWith({bool? usedCache}) =>
      ChapterVerificationResult(
        status: status,
        checkedAt: checkedAt,
        alternatives: alternatives,
        reasons: reasons,
        currentOverlap: currentOverlap,
        usedCache: usedCache ?? this.usedCache,
      );

  Map<String, dynamic> toJson({bool includeContent = false}) => {
    'status': status.name,
    'checkedAt': checkedAt.millisecondsSinceEpoch,
    'currentOverlap': currentOverlap,
    'reasons': reasons,
    'alternatives': [
      for (final alt in alternatives)
        alt.toJson(includeContent: includeContent),
    ],
  };

  factory ChapterVerificationResult.fromJson(Map<String, dynamic> json) =>
      ChapterVerificationResult(
        status: _verificationStatusByName(json['status']),
        checkedAt: DateTime.fromMillisecondsSinceEpoch(
          (json['checkedAt'] as num?)?.toInt() ?? 0,
        ),
        currentOverlap: (json['currentOverlap'] as num?)?.toDouble() ?? 0,
        reasons: _stringList(json['reasons']),
        alternatives: [
          for (final item in (json['alternatives'] as List? ?? const []))
            if (item is Map)
              AlternativeChapterMatch(
                sourceOrigin: (item['sourceOrigin'] ?? '').toString(),
                sourceName: (item['sourceName'] ?? '').toString(),
                chapterIndex: (item['chapterIndex'] as num?)?.toInt() ?? 0,
                chapterTitle: (item['chapterTitle'] ?? '').toString(),
                chapterUrl: (item['chapterUrl'] ?? '').toString(),
                content: (item['content'] ?? '').toString(),
                alignedWithBook: item['alignedWithBook'] == true,
                fingerprintOverlap:
                    (item['fingerprintOverlap'] as num?)?.toDouble() ?? 0,
                clean: item['clean'] == true,
                reasons: _stringList(item['reasons']),
              ),
        ],
      );
}

class ChapterInspectionOutcome {
  const ChapterInspectionOutcome({
    required this.content,
    required this.summary,
    this.repairedNow = false,
    this.verification,
    this.snapshotSaved = false,
  });

  final String content;
  final ChapterQualitySummary summary;
  final bool repairedNow;
  final ChapterVerificationResult? verification;
  final bool snapshotSaved;
}

class ChapterCleanupEdit {
  const ChapterCleanupEdit({
    required this.kind,
    required this.description,
    required this.count,
  });

  final String kind;
  final String description;
  final int count;
}

class SafeCleanupPlan {
  const SafeCleanupPlan({
    required this.original,
    required this.cleaned,
    this.edits = const <ChapterCleanupEdit>[],
  });

  final String original;
  final String cleaned;
  final List<ChapterCleanupEdit> edits;

  bool get changed => cleaned != original;
}

List<String> _stringList(Object? value) {
  if (value is List) {
    return value.map((item) => item.toString()).toList(growable: false);
  }
  return const <String>[];
}

Map<String, dynamic> _mapOf(Object? value) {
  if (value is Map) {
    return value.map((key, val) => MapEntry(key.toString(), val));
  }
  if (value is String && value.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map) {
        return decoded.map((key, val) => MapEntry(key.toString(), val));
      }
    } catch (_) {}
  }
  return const <String, dynamic>{};
}

ContentQualityKind _kindByName(Object? value) {
  for (final item in ContentQualityKind.values) {
    if (item.name == value) return item;
  }
  return ContentQualityKind.clean;
}

ContentQualityConfidence _confidenceByName(Object? value) {
  for (final item in ContentQualityConfidence.values) {
    if (item.name == value) return item;
  }
  return ContentQualityConfidence.none;
}

ContentQualityFlag? _flagByName(Object? value) {
  for (final item in ContentQualityFlag.values) {
    if (item.name == value) return item;
  }
  return null;
}

ChapterVerificationStatus _verificationStatusByName(Object? value) {
  for (final item in ChapterVerificationStatus.values) {
    if (item.name == value) return item;
  }
  return ChapterVerificationStatus.skipped;
}
