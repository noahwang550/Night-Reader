import 'dart:convert';

enum TasteTermKind { author, category, keyword }

extension TasteTermKindLabel on TasteTermKind {
  String get wireName => name;

  String get label => switch (this) {
    TasteTermKind.author => '作者',
    TasteTermKind.category => '題材',
    TasteTermKind.keyword => '關鍵詞',
  };

  static TasteTermKind parse(String? value) => switch (value) {
    'author' => TasteTermKind.author,
    'category' => TasteTermKind.category,
    _ => TasteTermKind.keyword,
  };
}

class TasteSource {
  const TasteSource({
    this.bookName,
    this.finished = false,
    this.weight = 0,
    this.bootstrap = false,
  });

  final String? bookName;
  final bool finished;
  final double weight;
  final bool bootstrap;

  Map<String, dynamic> toJson() => {
    if (bookName != null) 'bookName': bookName,
    'finished': finished,
    'weight': weight,
    if (bootstrap) 'bootstrap': bootstrap,
  };

  factory TasteSource.fromJson(Map<String, dynamic> json) => TasteSource(
    bookName: json['bookName']?.toString(),
    finished: json['finished'] == true,
    weight: (json['weight'] as num?)?.toDouble() ?? 0,
    bootstrap: json['bootstrap'] == true,
  );
}

class TasteTerm {
  const TasteTerm({
    required this.kind,
    required this.key,
    required this.display,
    required this.weight,
    required this.positiveWeight,
    required this.negativeWeight,
    required this.bookCount,
    required this.sources,
  });

  final TasteTermKind kind;

  /// 比對用的正規化字（繁簡、空白、大小寫都整理過）。
  final String key;
  final String display;
  final double weight;
  final double positiveWeight;
  final double negativeWeight;
  final int bookCount;
  final List<TasteSource> sources;

  bool get isPositive => weight > 0;
  bool get isNegative => weight < 0;

  /// 理由用：從哪一本讀完的書來的；沒有就 null。
  TasteSource? get finishedSource {
    for (final source in sources) {
      if (source.finished &&
          source.weight > 0 &&
          (source.bookName?.isNotEmpty ?? false)) {
        return source;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'kind': kind.wireName,
    'key': key,
    'display': display,
    'weight': weight,
    'positiveWeight': positiveWeight,
    'negativeWeight': negativeWeight,
    'bookCount': bookCount,
    'sources': [for (final source in sources) source.toJson()],
  };

  factory TasteTerm.fromJson(Map<String, dynamic> json) => TasteTerm(
    kind: TasteTermKindLabel.parse(json['kind']?.toString()),
    key: json['key']?.toString() ?? '',
    display: json['display']?.toString() ?? '',
    weight: (json['weight'] as num?)?.toDouble() ?? 0,
    positiveWeight: (json['positiveWeight'] as num?)?.toDouble() ?? 0,
    negativeWeight: (json['negativeWeight'] as num?)?.toDouble() ?? 0,
    bookCount: (json['bookCount'] as num?)?.toInt() ?? 0,
    sources: [
      for (final item in (json['sources'] as List? ?? const []))
        if (item is Map) TasteSource.fromJson(Map<String, dynamic>.from(item)),
    ],
  );
}

class RecommendationSeed {
  const RecommendationSeed({
    required this.query,
    required this.kind,
    required this.display,
    required this.weight,
  });

  final String query;
  final TasteTermKind kind;
  final String display;
  final double weight;

  Map<String, dynamic> toJson() => {
    'query': query,
    'kind': kind.wireName,
    'display': display,
    'weight': weight,
  };

  factory RecommendationSeed.fromJson(Map<String, dynamic> json) =>
      RecommendationSeed(
        query: json['query']?.toString() ?? '',
        kind: TasteTermKindLabel.parse(json['kind']?.toString()),
        display: json['display']?.toString() ?? '',
        weight: (json['weight'] as num?)?.toDouble() ?? 0,
      );
}

/// 本機計算的閱讀口味。只從明確狀態、閱讀進度、閱讀時間與回饋推出來。
class TasteProfile {
  const TasteProfile({
    required this.builtAt,
    required this.readBookCount,
    required this.finishedCount,
    required this.droppedCount,
    required this.totalReadSeconds,
    required this.terms,
    required this.hash,
  });

  final DateTime builtAt;
  final int readBookCount;
  final int finishedCount;
  final int droppedCount;
  final int totalReadSeconds;
  final List<TasteTerm> terms;
  final String hash;

  Iterable<TasteTerm> get positiveTerms =>
      terms.where((term) => term.weight > 0);

  Iterable<TasteTerm> get negativeTerms =>
      terms.where((term) => term.weight < 0);

  List<TasteTerm> topPositive(TasteTermKind kind, {int limit = 5}) {
    final list =
        terms.where((term) => term.kind == kind && term.weight > 0).toList()
          ..sort((a, b) => b.weight.compareTo(a.weight));
    return list.take(limit).toList();
  }

  List<TasteTerm> get topAuthors => topPositive(TasteTermKind.author);
  List<TasteTerm> get topCategories => topPositive(TasteTermKind.category);
  List<TasteTerm> get topKeywords => topPositive(TasteTermKind.keyword);

  /// 送 AI 重排的壓縮版本：只有排序過的濃縮偏好，不帶書單、進度或個人資料。
  Map<String, dynamic> toCompactAiJson() => {
    'readBooks': readBookCount,
    'finishedBooks': finishedCount,
    'topAuthors': [
      for (final term in topPositive(TasteTermKind.author, limit: 6))
        {'name': term.display, 'weight': _round(term.weight)},
    ],
    'topCategories': [
      for (final term in topPositive(TasteTermKind.category, limit: 6))
        {'name': term.display, 'weight': _round(term.weight)},
    ],
    'topKeywords': [
      for (final term in topPositive(TasteTermKind.keyword, limit: 8))
        {'name': term.display, 'weight': _round(term.weight)},
    ],
    'avoidAuthors': [
      for (final term in _topNegative(TasteTermKind.author, limit: 3))
        term.display,
    ],
    'avoidCategories': [
      for (final term in _topNegative(TasteTermKind.category, limit: 3))
        term.display,
    ],
  };

  List<TasteTerm> _topNegative(TasteTermKind kind, {int limit = 3}) {
    final list =
        terms.where((term) => term.kind == kind && term.weight < 0).toList()
          ..sort((a, b) => a.weight.compareTo(b.weight));
    return list.take(limit).toList();
  }

  /// 4–8 個搜尋種子：先取作者、題材、關鍵詞各最多 2 個，不足 4 個再補。
  List<RecommendationSeed> seeds({int min = 4, int max = 8}) {
    final picked = <RecommendationSeed>[];
    final seen = <String>{};

    void addTerm(TasteTerm term) {
      if (picked.length >= max) return;
      final normalized = term.key.trim();
      final query = term.display.trim();
      if (normalized.isEmpty || query.isEmpty) return;
      if (!seen.add('${term.kind.name}\u0000$normalized')) return;
      picked.add(
        RecommendationSeed(
          query: query,
          kind: term.kind,
          display: term.display,
          weight: term.weight,
        ),
      );
    }

    for (final kind in const [
      TasteTermKind.author,
      TasteTermKind.category,
      TasteTermKind.keyword,
    ]) {
      for (final term in topPositive(kind, limit: 2)) {
        addTerm(term);
      }
    }

    if (picked.length < min) {
      final rest = positiveTerms.toList()
        ..sort((a, b) => b.weight.compareTo(a.weight));
      for (final term in rest) {
        if (picked.length >= min) break;
        addTerm(term);
      }
    }
    return picked;
  }

  String? get topAuthorLabel =>
      topAuthors.isEmpty ? null : topAuthors.first.display;

  String? get topCategoryLabel =>
      topCategories.isEmpty ? null : topCategories.first.display;

  /// 頁面上的口味摘要（閱讀本數與前幾名作者／題材）。
  List<String> get summaryChips {
    final chips = <String>['已讀 $readBookCount 本'];
    if (finishedCount > 0) chips.add('讀完 $finishedCount 本');
    for (final author in topAuthors.take(2)) {
      chips.add('作者：${author.display}');
    }
    for (final category in topCategories.take(2)) {
      chips.add('題材：${category.display}');
    }
    for (final keyword in topKeywords.take(1)) {
      chips.add('關鍵詞：${keyword.display}');
    }
    return chips;
  }

  Map<String, dynamic> toJson({bool includeTerms = true}) => {
    'builtAt': builtAt.millisecondsSinceEpoch,
    'readBookCount': readBookCount,
    'finishedCount': finishedCount,
    'droppedCount': droppedCount,
    'totalReadSeconds': totalReadSeconds,
    'hash': hash,
    if (includeTerms) 'terms': [for (final term in terms) term.toJson()],
  };

  factory TasteProfile.fromJson(Map<String, dynamic> json) => TasteProfile(
    builtAt: DateTime.fromMillisecondsSinceEpoch(
      (json['builtAt'] as num?)?.toInt() ?? 0,
    ),
    readBookCount: (json['readBookCount'] as num?)?.toInt() ?? 0,
    finishedCount: (json['finishedCount'] as num?)?.toInt() ?? 0,
    droppedCount: (json['droppedCount'] as num?)?.toInt() ?? 0,
    totalReadSeconds: (json['totalReadSeconds'] as num?)?.toInt() ?? 0,
    hash: json['hash']?.toString() ?? '',
    terms: [
      for (final item in (json['terms'] as List? ?? const []))
        if (item is Map) TasteTerm.fromJson(Map<String, dynamic>.from(item)),
    ],
  );

  static String encodeCompact(TasteProfile profile) =>
      jsonEncode(profile.toCompactAiJson());
}

double _round(double value) => (value * 10000).round() / 10000;
