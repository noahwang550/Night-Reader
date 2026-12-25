/// 書籍的連載狀態；書源沒有明確值時一律 [unknown]，不自動猜完結。
enum ShelfStatus {
  ongoing,
  completed,
  hiatus,
  unknown;

  String get wireValue => name;

  String get label => switch (this) {
    ShelfStatus.ongoing => '連載中',
    ShelfStatus.completed => '已完結',
    ShelfStatus.hiatus => '休刊中',
    ShelfStatus.unknown => '狀態未知',
  };

  static ShelfStatus parse(String? raw) {
    final value = raw?.trim().toLowerCase() ?? '';
    return switch (value) {
      'ongoing' ||
      'serializing' ||
      '連載中' ||
      '连载中' ||
      '連載' ||
      '连载' => ShelfStatus.ongoing,
      'completed' ||
      'complete' ||
      'finished' ||
      '已完結' ||
      '已完结' ||
      '完結' ||
      '完结' => ShelfStatus.completed,
      'hiatus' ||
      'paused' ||
      '休刊中' ||
      '休刊' ||
      '暫停' ||
      '暂停' => ShelfStatus.hiatus,
      _ => ShelfStatus.unknown,
    };
  }
}

/// 分類資料的來源。優先順序由 [BookClassificationStore] 統一處理。
enum ClassificationSource {
  pc,
  metadata,
  rule,
  ai,
  user;

  String get wireValue => name;

  static ClassificationSource parse(String? raw) => switch (raw?.trim()) {
    'pc' => ClassificationSource.pc,
    'metadata' => ClassificationSource.metadata,
    'ai' => ClassificationSource.ai,
    'user' => ClassificationSource.user,
    _ => ClassificationSource.rule,
  };
}

/// 一本書的分類/標籤關聯。`bookKey` 對書源書是 bookUrl，對本地書是
/// content fingerprint；[categoryId] 存共用分類表的完整路徑（如
/// `玄幻/东方玄幻`），[tags] 存標籤名稱，與 PC 服務一致。
class BookClassification {
  const BookClassification({
    required this.bookKey,
    this.categoryId,
    this.tags = const [],
    this.source = ClassificationSource.rule,
    this.confidence,
    this.locked = false,
    this.taxonomyVersion,
    this.updatedAt = 0,
  });

  final String bookKey;
  final String? categoryId;
  final List<String> tags;
  final ClassificationSource source;
  final double? confidence;

  /// 使用者手動改過後鎖定，自動分類與 AI 不得覆蓋。
  final bool locked;
  final int? taxonomyVersion;
  final int updatedAt;

  bool get isEmpty =>
      (categoryId == null || categoryId!.isEmpty) && tags.isEmpty;

  BookClassification copyWith({
    String? bookKey,
    String? categoryId,
    bool clearCategory = false,
    List<String>? tags,
    ClassificationSource? source,
    double? confidence,
    bool? locked,
    int? taxonomyVersion,
    int? updatedAt,
  }) => BookClassification(
    bookKey: bookKey ?? this.bookKey,
    categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    tags: tags ?? this.tags,
    source: source ?? this.source,
    confidence: confidence ?? this.confidence,
    locked: locked ?? this.locked,
    taxonomyVersion: taxonomyVersion ?? this.taxonomyVersion,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'bookKey': bookKey,
    'categoryId': categoryId,
    'tags': tags,
    'source': source.wireValue,
    'confidence': confidence,
    'locked': locked,
    'taxonomyVersion': taxonomyVersion,
    'updatedAt': updatedAt,
  };

  factory BookClassification.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final tags = rawTags is List
        ? rawTags
              .whereType<Object>()
              .map((tag) => tag.toString().trim())
              .where((tag) => tag.isNotEmpty)
              .toList(growable: false)
        : const <String>[];
    final rawKey = json['bookKey'];
    final rawConfidence = json['confidence'];
    return BookClassification(
      bookKey: rawKey is String ? rawKey : '',
      categoryId: (json['categoryId'] as String?)?.trim().isEmpty == true
          ? null
          : (json['categoryId'] as String?)?.trim(),
      tags: tags,
      source: ClassificationSource.parse(json['source'] as String?),
      confidence: rawConfidence is num ? rawConfidence.toDouble() : null,
      locked: json['locked'] == true || json['locked'] == 1,
      taxonomyVersion: switch (json['taxonomyVersion']) {
        int value => value,
        num value => value.toInt(),
        String value => int.tryParse(value),
        _ => null,
      },
      updatedAt: switch (json['updatedAt']) {
        int value => value,
        num value => value.toInt(),
        String value => int.tryParse(value) ?? 0,
        _ => 0,
      },
    );
  }
}

/// 判斷 [BookClassification] 的自動寫入是否可以被接受：使用者鎖定或
/// PC/使用者來源的既有資料優先，AI 不覆蓋 metadata/rule。
bool classificationAcceptsAutomaticWrite(
  BookClassification? existing, {
  required ClassificationSource incoming,
}) {
  if (existing == null) return true;
  if (existing.locked || existing.source == ClassificationSource.user) {
    return false;
  }
  if (existing.source == ClassificationSource.pc &&
      incoming != ClassificationSource.pc) {
    return false;
  }
  if (existing.source == ClassificationSource.metadata &&
      incoming == ClassificationSource.rule) {
    return false;
  }
  if (incoming == ClassificationSource.ai &&
      existing.confidence != null &&
      existing.confidence! >= 0.75) {
    return false;
  }
  return true;
}
