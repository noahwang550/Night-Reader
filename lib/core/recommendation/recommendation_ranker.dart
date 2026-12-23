import 'dart:math' as math;

import '../models/book/book.dart';
import '../models/recommendation/reading_status.dart';
import '../models/recommendation/recommendation_models.dart';
import '../models/recommendation/taste_profile.dart';
import '../models/reading/read_record.dart';
import '../models/search/search_book.dart';
import '../models/source/book_source.dart';
import '../source_switch/same_book.dart';

/// 已經算好分數、理由與訊號的候選書。
class RankedCandidate {
  const RankedCandidate({
    required this.book,
    required this.bookKey,
    required this.score,
    required this.reason,
    required this.signals,
    required this.provenance,
  });

  final SearchBook book;
  final String bookKey;
  final double score;
  final String reason;
  final List<RecommendationSignal> signals;
  final RecommendationProvenance provenance;

  RankedCandidate copyWith({
    SearchBook? book,
    String? reason,
    RecommendationProvenance? provenance,
    List<RecommendationSignal>? signals,
  }) => RankedCandidate(
    book: book ?? this.book,
    bookKey: bookKey,
    score: score,
    reason: reason ?? this.reason,
    signals: signals ?? this.signals,
    provenance: provenance ?? this.provenance,
  );

  RecommendationItemDraft toDraft(int rank) {
    final labels = book.sourceLabels;
    final urls = book.origins.toList();
    return RecommendationItemDraft(
      bookKey: bookKey,
      title: book.name,
      author: _clean(book.author),
      kind: _clean(book.kind),
      bookType: book.type,
      coverUrl: _clean(book.coverUrl),
      intro: _clean(book.intro),
      wordCount: _clean(book.wordCount),
      bookUrl: book.bookUrl,
      origin: book.origin,
      originName: _clean(book.originName),
      origins: [
        for (var i = 0; i < urls.length; i++)
          RecommendationOrigin(
            url: urls[i],
            name: i < labels.length && labels[i] != urls[i] ? labels[i] : null,
          ),
      ],
      score: score,
      reason: reason,
      signals: signals,
      provenance: provenance,
      rank: rank,
    );
  }

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

/// 不從推薦裡出現的書：書架、讀過的、放手的、按過沒興趣的。
class RecommendationExclusions {
  const RecommendationExclusions({
    required this.titleKeys,
    required this.titleAuthorKeys,
    required this.urls,
    required this.recordNames,
  });

  final Set<String> titleKeys;
  final Set<String> titleAuthorKeys;
  final Set<String> urls;
  final Set<String> recordNames;

  factory RecommendationExclusions.from({
    required List<Book> books,
    required List<ReadRecord> readRecords,
    required List<ReadingStatusRecord> statuses,
    required List<RecommendationFeedbackRecord> feedback,
  }) {
    final titleKeys = <String>{};
    final titleAuthorKeys = <String>{};
    final urls = <String>{};
    final recordNames = <String>{};

    void add({String? title, String? author, String? url, String? recordName}) {
      final titleKey = normalizeSearchText(title);
      final authorKey = normalizeSearchText(author);
      if (titleKey.isNotEmpty) titleKeys.add(titleKey);
      if (titleKey.isNotEmpty && authorKey.isNotEmpty) {
        titleAuthorKeys.add('$titleKey|$authorKey');
      }
      if ((url ?? '').trim().isNotEmpty) urls.add(url!.trim());
      if ((recordName ?? '').trim().isNotEmpty) {
        recordNames.add(normalizeSearchText(recordName));
      }
    }

    for (final book in books) {
      add(
        title: book.name,
        author: book.author,
        url: book.bookUrl,
        recordName: book.recordName,
      );
    }
    for (final read in readRecords) {
      final split = BookSourceKind.splitRecordName(read.bookName);
      add(title: split.name, recordName: read.bookName);
    }
    final dropped = {
      for (final status in statuses)
        if (status.status == BookReadingStatus.dropped) status.recordName,
    };
    for (final recordName in dropped) {
      final split = BookSourceKind.splitRecordName(recordName);
      add(title: split.name, recordName: recordName);
    }
    for (final item in feedback) {
      if (item.action == RecommendationFeedbackAction.notInterested ||
          item.action == RecommendationFeedbackAction.addedToShelf) {
        add(
          title: item.bookName,
          author: item.author,
          url: item.bookUrl,
          recordName: item.recordName,
        );
      }
    }
    return RecommendationExclusions(
      titleKeys: titleKeys,
      titleAuthorKeys: titleAuthorKeys,
      urls: urls,
      recordNames: recordNames,
    );
  }

  bool excludes(SearchBook book) {
    final titleKey = normalizeSearchText(book.name);
    final authorKey = normalizeSearchText(book.author);
    if (titleKey.isNotEmpty && titleKeys.contains(titleKey)) return true;
    if (titleKey.isNotEmpty &&
        authorKey.isNotEmpty &&
        titleAuthorKeys.contains('$titleKey|$authorKey')) {
      return true;
    }
    if (book.bookUrl.trim().isNotEmpty && urls.contains(book.bookUrl.trim())) {
      return true;
    }
    final record = book.bookKind.recordName(book.name);
    if (recordNames.contains(normalizeSearchText(record))) return true;
    return false;
  }
}

class _MatchedTerm {
  const _MatchedTerm({
    required this.term,
    required this.score,
    required this.signal,
  });

  final TasteTerm term;
  final double score;
  final RecommendationSignal signal;
}

/// 本地、可重算的排序：作者 > 題材 > 關鍵詞，加上書源健康／速度／多源，
/// 扣掉負面喜好，再加一點固定種子的抖動與作者、題材、書源名額。
class RecommendationRanker {
  const RecommendationRanker({
    this.defaultLimit = 20,
    this.maxPerAuthor = 2,
    this.maxPerCategory = 4,
    this.maxPerSource = 6,
  });

  final int defaultLimit;
  final int maxPerAuthor;
  final int maxPerCategory;
  final int maxPerSource;

  List<RankedCandidate> rank({
    required TasteProfile profile,
    required Iterable<SearchBook> candidates,
    required Map<String, BookSource> sources,
    required RecommendationExclusions exclusions,
    int? limit,
  }) {
    final positiveAuthors = {
      for (final term in profile.terms)
        if (term.kind == TasteTermKind.author && term.weight > 0)
          term.key: term,
    };
    final positiveCategories = {
      for (final term in profile.terms)
        if (term.kind == TasteTermKind.category && term.weight > 0)
          term.key: term,
    };
    final positiveKeywords = {
      for (final term in profile.terms)
        if (term.kind == TasteTermKind.keyword && term.weight > 0)
          term.key: term,
    };
    final negativeAuthors = {
      for (final term in profile.terms)
        if (term.kind == TasteTermKind.author && term.weight < 0)
          term.key: term,
    };
    final negativeCategories = {
      for (final term in profile.terms)
        if (term.kind == TasteTermKind.category && term.weight < 0)
          term.key: term,
    };
    final negativeKeywords = {
      for (final term in profile.terms)
        if (term.kind == TasteTermKind.keyword && term.weight < 0)
          term.key: term,
    };

    final merged = mergeCandidates(candidates);
    final scored = <RankedCandidate>[];
    for (final book in merged) {
      if (book.name.trim().isEmpty) continue;
      if (exclusions.excludes(book)) continue;
      final result = _score(
        book: book,
        sources: sources,
        positiveAuthors: positiveAuthors,
        positiveCategories: positiveCategories,
        positiveKeywords: positiveKeywords,
        negativeAuthors: negativeAuthors,
        negativeCategories: negativeCategories,
        negativeKeywords: negativeKeywords,
      );
      scored.add(result);
    }
    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0 ? byScore : a.bookKey.compareTo(b.bookKey);
    });

    final cap = limit ?? defaultLimit;
    final picked = <RankedCandidate>[];
    final overflow = <RankedCandidate>[];
    final authorCounts = <String, int>{};
    final categoryCounts = <String, int>{};
    final sourceCounts = <String, int>{};
    for (final candidate in scored) {
      if (picked.length >= cap) break;
      final author = normalizeSearchText(candidate.book.author).isEmpty
          ? ''
          : normalizeSearchText(candidate.book.author);
      final categories = _categoryTokens(candidate.book.kind);
      final source = candidate.book.origin;
      final overAuthor =
          author.isNotEmpty && (authorCounts[author] ?? 0) >= maxPerAuthor;
      final overCategory = categories.any(
        (category) => (categoryCounts[category] ?? 0) >= maxPerCategory,
      );
      final overSource = (sourceCounts[source] ?? 0) >= maxPerSource;
      if (overAuthor || overCategory || overSource) {
        overflow.add(candidate);
        continue;
      }
      picked.add(candidate);
      if (author.isNotEmpty) {
        authorCounts.update(author, (value) => value + 1, ifAbsent: () => 1);
      }
      for (final category in categories) {
        categoryCounts.update(
          category,
          (value) => value + 1,
          ifAbsent: () => 1,
        );
      }
      sourceCounts.update(source, (value) => value + 1, ifAbsent: () => 1);
    }
    // 書不夠多時把被名額擋下的補回來，避免結果太少。
    for (final candidate in overflow) {
      if (picked.length >= cap) break;
      picked.add(candidate);
    }
    return picked;
  }

  RankedCandidate _score({
    required SearchBook book,
    required Map<String, BookSource> sources,
    required Map<String, TasteTerm> positiveAuthors,
    required Map<String, TasteTerm> positiveCategories,
    required Map<String, TasteTerm> positiveKeywords,
    required Map<String, TasteTerm> negativeAuthors,
    required Map<String, TasteTerm> negativeCategories,
    required Map<String, TasteTerm> negativeKeywords,
  }) {
    var score = 0.0;
    final matches = <_MatchedTerm>[];
    final signals = <RecommendationSignal>[];
    final seenSignals = <String>{};
    final titleKey = normalizeSearchText(book.name);
    final authorKey = normalizeSearchText(book.author);
    final categoryTokens = _categoryTokens(book.kind);
    final categoryFull = normalizeSearchText(book.kind);
    final text = normalizeSearchText(
      [book.name, book.kind ?? '', book.intro ?? ''].join(' '),
    );

    void addSignal(RecommendationSignal signal, double contribution) {
      final key =
          '${signal.type}\u0000${signal.value}\u0000${signal.sourceBook ?? ''}\u0000${signal.detail ?? ''}';
      if (seenSignals.add(key)) {
        signals.add(signal);
        matches.add(
          _MatchedTerm(
            term: TasteTerm(
              kind: _kindOfSignal(signal.type),
              key: normalizeSearchText(signal.value),
              display: signal.value,
              weight: contribution,
              positiveWeight: contribution,
              negativeWeight: 0,
              bookCount: 1,
              sources: const [],
            ),
            score: contribution,
            signal: signal,
          ),
        );
      } else {
        matches.add(
          _MatchedTerm(
            term: _matchedTermFor(signal, contribution),
            score: contribution,
            signal: signal,
          ),
        );
      }
    }

    if (authorKey.isNotEmpty) {
      final term =
          positiveAuthors[authorKey] ??
          _containsAuthor(positiveAuthors, authorKey);
      if (term != null) {
        final contribution = term.weight * 1.2;
        score += contribution;
        addSignal(
          RecommendationSignal(
            type: TasteTermKind.author.wireName,
            value: term.display,
            sourceBook: term.finishedSource?.bookName,
            detail: term.finishedSource != null ? 'finished' : null,
          ),
          contribution,
        );
      }
      final negative =
          negativeAuthors[authorKey] ??
          _containsAuthor(negativeAuthors, authorKey);
      if (negative != null) {
        score -= negative.weight.abs() * 1.0;
      }
    }

    for (final entry in positiveCategories.entries) {
      if (!_categoryMatches(entry.key, categoryTokens, categoryFull)) continue;
      final term = entry.value;
      final contribution = term.weight * 0.8;
      score += contribution;
      addSignal(
        RecommendationSignal(
          type: TasteTermKind.category.wireName,
          value: term.display,
          sourceBook: term.finishedSource?.bookName,
          detail: term.finishedSource != null ? 'finished' : null,
        ),
        contribution,
      );
    }
    for (final entry in negativeCategories.entries) {
      if (!_categoryMatches(entry.key, categoryTokens, categoryFull)) continue;
      score -= entry.value.weight.abs() * 0.8;
    }

    var keywordBudget = 0.0;
    final keywordMatches = <_MatchedTerm>[];
    for (final entry in positiveKeywords.entries) {
      if (entry.key.length < 2 || !text.contains(entry.key)) continue;
      final term = entry.value;
      final inTitle = titleKey.contains(entry.key);
      final contribution = term.weight * (inTitle ? 0.65 : 0.4);
      if (contribution <= 0) continue;
      keywordMatches.add(
        _MatchedTerm(
          term: term,
          score: contribution,
          signal: RecommendationSignal(
            type: TasteTermKind.keyword.wireName,
            value: term.display,
            sourceBook: term.finishedSource?.bookName,
            detail: term.finishedSource != null ? 'finished' : null,
          ),
        ),
      );
    }
    keywordMatches.sort((a, b) => b.score.compareTo(a.score));
    for (final match in keywordMatches.take(4)) {
      final contribution = math.min(match.score, 0.75 - keywordBudget);
      if (contribution <= 0) break;
      keywordBudget += contribution;
      score += contribution;
      final term = match.term;
      addSignal(
        RecommendationSignal(
          type: term.kind.wireName,
          value: term.display,
          sourceBook: term.finishedSource?.bookName,
          detail: term.finishedSource != null ? 'finished' : null,
        ),
        contribution,
      );
    }
    for (final entry in negativeKeywords.entries) {
      if (entry.key.length < 2 || !text.contains(entry.key)) continue;
      score -= entry.value.weight.abs() * 0.4;
    }

    final origins = book.origins;
    var healthySources = 0;
    for (final origin in origins) {
      final source = sources[origin];
      if (source != null &&
          source.runtimeHealth.category == SourceHealthCategory.healthy) {
        healthySources++;
      }
    }
    score += healthySources * 0.06;
    final response = book.respondTime > 0 ? book.respondTime : 0;
    if (response > 0) {
      score += 0.05 * (1 - (response / 8000).clamp(0.0, 1.0));
    } else {
      score += 0.02;
    }
    final extraOrigins = math.min(3, math.max(0, origins.length - 1));
    score += extraOrigins * 0.05;
    if (origins.length >= 2) {
      signals.add(
        RecommendationSignal(
          type: 'multiSource',
          value: '${origins.length}',
          detail: '${origins.length} 個書源',
        ),
      );
    }
    score += 0.04 * _jitter(bookKeyOf(book, titleKey, authorKey));
    score = (score * 10000).round() / 10000;

    final reason = _reasonOf(matches, origins.length);
    return RankedCandidate(
      book: book,
      bookKey: bookKeyOf(book, titleKey, authorKey),
      score: score,
      reason: reason,
      signals: signals,
      provenance: RecommendationProvenance.local,
    );
  }

  static TasteTerm _matchedTermFor(
    RecommendationSignal signal,
    double contribution,
  ) => TasteTerm(
    kind: _kindOfSignal(signal.type),
    key: normalizeSearchText(signal.value),
    display: signal.value,
    weight: contribution,
    positiveWeight: contribution,
    negativeWeight: 0,
    bookCount: 1,
    sources: const [],
  );

  static TasteTerm? _containsAuthor(
    Map<String, TasteTerm> terms,
    String authorKey,
  ) {
    for (final entry in terms.entries) {
      if (authorKey.contains(entry.key) && entry.key.length >= 2) {
        return entry.value;
      }
    }
    return null;
  }

  static bool _categoryMatches(
    String termKey,
    List<String> tokens,
    String fullText,
  ) {
    if (termKey.length < 2) return false;
    if (fullText == termKey) return true;
    for (final token in tokens) {
      if (token == termKey) return true;
      if (token.length >= 2 &&
          (termKey.contains(token) || token.contains(termKey))) {
        return true;
      }
    }
    return fullText.contains(termKey);
  }

  static List<String> _categoryTokens(String? kind) {
    if (kind == null || kind.trim().isEmpty) return const [];
    final result = <String>[];
    for (final piece in kind.split(RegExp(r'[\s,，、/|;；:：·\-_]+'))) {
      final key = normalizeSearchText(piece);
      if (key.isNotEmpty && !result.contains(key)) result.add(key);
    }
    return result;
  }

  static TasteTermKind _kindOfSignal(String type) {
    if (type == 'author') return TasteTermKind.author;
    if (type == 'category') return TasteTermKind.category;
    return TasteTermKind.keyword;
  }

  static String _reasonOf(List<_MatchedTerm> matches, int originCount) {
    final ordered = matches.toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    String? finishedBook;
    String? author;
    String? category;
    String? keyword;
    for (final match in ordered) {
      final signal = match.signal;
      if (signal.type == 'finished' || signal.detail == 'finished') {
        finishedBook ??= signal.sourceBook;
      }
      switch (signal.type) {
        case 'author':
          author ??= signal.value;
        case 'category':
          category ??= signal.value;
        case 'keyword':
          keyword ??= signal.value;
      }
    }
    if (finishedBook == null) {
      for (final match in ordered) {
        if (match.signal.sourceBook != null) {
          finishedBook ??= match.signal.sourceBook;
          break;
        }
      }
    }
    final clauses = <String>[];
    if (finishedBook != null && finishedBook.isNotEmpty) {
      clauses.add('因為你看完了《$finishedBook》');
    }
    if (author != null && author.isNotEmpty) {
      clauses.add('喜歡作者：$author');
    }
    if (category != null && category.isNotEmpty) {
      clauses.add('喜歡題材：$category');
    }
    if (originCount >= 2) {
      clauses.add('多源可讀（$originCount 個書源）');
    }
    if (keyword != null && keyword.isNotEmpty) {
      clauses.add('關鍵詞：$keyword');
    }
    if (clauses.isEmpty) return '為你探索書源';
    return clauses.take(4).join(' · ');
  }

  static String bookKeyOf(SearchBook book, String titleKey, String authorKey) {
    final kind = book.bookKind.keyPrefix;
    if (titleKey.isNotEmpty) {
      return authorKey.isNotEmpty
          ? '$kind$titleKey|$authorKey'
          : '$kind$titleKey';
    }
    return '${book.origin}|${book.bookUrl}';
  }
}

/// 合併多個書源、多個種子回來的同一本書：同名同作者（缺作者時看書名）或同網址。
List<SearchBook> mergeCandidates(Iterable<SearchBook> input) {
  final result = <SearchBook>[];
  final keys = <String, int>{};

  List<String> keysOf(SearchBook book) {
    final title = normalizeSearchText(book.name);
    final author = normalizeSearchText(book.author);
    final list = <String>[];
    if (title.isNotEmpty && author.isNotEmpty) {
      list.add('ta:${book.bookKind.keyPrefix}$title|$author');
    } else if (title.isNotEmpty) {
      list.add('t:${book.bookKind.keyPrefix}$title');
    }
    if (title.isNotEmpty) {
      list.add(
        'rn:${normalizeSearchText(book.bookKind.recordName(book.name))}',
      );
    }
    if (book.bookUrl.trim().isNotEmpty) {
      list.add('url:${book.origin}|${book.bookUrl.trim()}');
    }
    return list;
  }

  for (final incoming in input) {
    if (incoming.name.trim().isEmpty) continue;
    final incomingKeys = keysOf(incoming);
    int? existingIndex;
    for (final key in incomingKeys) {
      final index = keys[key];
      if (index != null) {
        existingIndex = index;
        break;
      }
    }
    if (existingIndex == null) {
      final copy = _copyBook(incoming);
      final index = result.length;
      result.add(copy);
      for (final key in incomingKeys) {
        keys[key] = index;
      }
      continue;
    }
    final target = result[existingIndex];
    _mergeInto(target, incoming);
    for (final key in incomingKeys) {
      keys[key] = existingIndex;
    }
  }
  return result;
}

SearchBook _copyBook(SearchBook book) {
  final copy = SearchBook(
    bookUrl: book.bookUrl,
    name: book.name,
    author: book.author,
    kind: book.kind,
    coverUrl: book.coverUrl,
    intro: book.intro,
    wordCount: book.wordCount,
    latestChapterTitle: book.latestChapterTitle,
    origin: book.origin,
    originName: book.originName,
    originOrder: book.originOrder,
    type: book.type,
    addTime: book.addTime,
    variable: book.variable,
    tocUrl: book.tocUrl,
    respondTime: book.respondTime,
  );
  copy.infoHtml = book.infoHtml;
  copy.tocHtml = book.tocHtml;
  final labels = book.sourceLabels;
  final urls = book.origins.toList();
  for (var i = 0; i < urls.length; i++) {
    copy.addOrigin(
      urls[i],
      name: i < labels.length && labels[i] != urls[i] ? labels[i] : null,
    );
  }
  return copy;
}

void _mergeInto(SearchBook target, SearchBook other) {
  final targetLabels = target.sourceLabels;
  final targetUrls = target.origins.toList();
  final otherLabels = other.sourceLabels;
  final otherUrls = other.origins.toList();
  for (var i = 0; i < otherUrls.length; i++) {
    target.addOrigin(
      otherUrls[i],
      name: i < otherLabels.length && otherLabels[i] != otherUrls[i]
          ? otherLabels[i]
          : null,
    );
  }
  if (targetUrls.isEmpty && targetLabels.isEmpty) {
    target.addOrigin(target.origin, name: target.originName);
  }
  if ((target.author ?? '').trim().isEmpty) {
    target.author = other.author;
  }
  if ((target.kind ?? '').trim().isEmpty) {
    target.kind = other.kind;
  }
  if ((target.coverUrl ?? '').trim().isEmpty) {
    target.coverUrl = other.coverUrl;
  }
  if ((other.intro ?? '').trim().length > (target.intro ?? '').trim().length) {
    target.intro = other.intro;
  }
  if ((target.wordCount ?? '').trim().isEmpty) {
    target.wordCount = other.wordCount;
  }
  if (target.respondTime <= 0 ||
      (other.respondTime > 0 && other.respondTime < target.respondTime)) {
    target.respondTime = other.respondTime;
  }
}

/// 固定的 FNV-1a 小數，讓同一本書每次排序的抖動一樣。
double _jitter(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return (hash & 0xffff) / 0xffff;
}
