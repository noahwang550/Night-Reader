import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';

import '../models/book/book.dart';
import '../models/recommendation/reading_status.dart';
import '../models/recommendation/recommendation_models.dart';
import '../models/recommendation/taste_profile.dart';
import '../models/reading/highlight.dart';
import '../models/reading/read_record.dart';
import '../models/source/book_source_logic.dart';
import '../source_switch/same_book.dart';

/// 本機口味分析需要的所有資料；全部由呼叫端從資料庫讀好，方便單獨測試。
class TasteBuildInput {
  const TasteBuildInput({
    required this.books,
    required this.readRecords,
    required this.statuses,
    this.feedback = const [],
    this.highlights = const [],
    this.bootstrapCategories = const [],
    this.bootstrapAuthors = const [],
  });

  final List<Book> books;
  final List<ReadRecord> readRecords;
  final List<ReadingStatusRecord> statuses;
  final List<RecommendationFeedbackRecord> feedback;
  final List<Highlight> highlights;
  final List<String> bootstrapCategories;
  final List<String> bootstrapAuthors;
}

/// 把書架、紀錄、明確狀態、回饋與畫線整理成一份本機口味。
///
/// 分數都是可重算的：每本書先算權重（讀完 1.0、80% 以上 0.8、20–80% 0.4–0.6、
/// 不到 10% 0.1、棄讀 -0.5、沒興趣 -1.0），再乘上對數飽和的閱讀時間信心與
/// 150 天半衰期的時間衰減；作者與關鍵詞比大分類權重高，常見詞再依 IDF 降權。
class TasteProfileBuilder {
  const TasteProfileBuilder({this.recencyHalfLifeDays = 150});

  final double recencyHalfLifeDays;

  static const double finishedWeight = 1.0;
  static const double highProgressWeight = 0.8;
  static const double droppedWeight = -0.5;
  static const double notInterestedWeight = -1.0;
  static const double likeWeight = 0.7;
  static const double addedToShelfWeight = 0.4;
  static const double bootstrapWeight = 0.8;

  TasteProfile build(TasteBuildInput input, {required DateTime now}) {
    final statuses = {
      for (final status in input.statuses) status.recordName: status,
    };
    final reads = {for (final read in input.readRecords) read.bookName: read};
    final feedbackByRecord = <String, List<RecommendationFeedbackRecord>>{};
    final feedbackByTitle = <String, List<RecommendationFeedbackRecord>>{};
    for (final item in input.feedback) {
      feedbackByRecord.putIfAbsent(item.recordName, () => []).add(item);
      final titleKey = normalizeSearchText(item.bookName);
      if (titleKey.isNotEmpty) {
        feedbackByTitle.putIfAbsent(titleKey, () => []).add(item);
      }
    }
    final highlightsByName = <String, List<Highlight>>{};
    for (final highlight in input.highlights) {
      final key = normalizeSearchText(highlight.bookName);
      if (key.isEmpty) continue;
      highlightsByName.putIfAbsent(key, () => []).add(highlight);
    }

    final docs = <_Doc>[];
    final seenRecords = <String>{};

    for (final book in input.books) {
      final recordName = book.recordName;
      final read = reads[recordName];
      final status = statuses[recordName];
      final feedback = <RecommendationFeedbackRecord>[];
      final seenFeedback = <RecommendationFeedbackRecord>{};
      for (final item in [
        ...?feedbackByRecord[recordName],
        ...?feedbackByTitle[normalizeSearchText(book.name)],
      ]) {
        if (seenFeedback.add(item)) feedback.add(item);
      }
      final hasEvidence =
          status?.status != null ||
          (read != null && (read.readTime > 0 || read.lastRead > 0)) ||
          book.durChapterTime > 0 ||
          book.chapterIndex > 0 ||
          feedback.isNotEmpty;
      if (!hasEvidence) continue;
      seenRecords.add(recordName);
      final progress = _progressOf(book);
      final baseWeight = _baseWeight(status?.status, progress, read, book);
      final timestamp = _latestTimestamp([
        read?.lastRead ?? 0,
        status?.updatedAt ?? 0,
        book.durChapterTime,
        for (final item in feedback) item.createdAt,
      ]);
      final highlights =
          highlightsByName[normalizeSearchText(book.name)] ?? const [];
      docs.add(
        _Doc(
          recordName: recordName,
          bookName: book.name,
          author: book.author,
          kind: book.kind,
          customTag: book.customTag,
          title: book.name,
          intro: (book.customIntro?.trim().isNotEmpty ?? false)
              ? book.customIntro
              : book.intro,
          highlights: [
            for (final highlight in highlights.take(24)) ...[
              if (highlight.quote.trim().isNotEmpty) highlight.quote,
              if (highlight.note.trim().isNotEmpty) highlight.note,
            ],
          ],
          baseWeight: baseWeight,
          confidence: confidenceOf(read?.readTime ?? 0),
          recency: recencyOf(timestamp, now),
          finished: status?.status == BookReadingStatus.finished,
          timestamp: timestamp,
        ),
      );
    }

    // 書架移除了、只剩閱讀紀錄的書：仍用書名關鍵詞與閱讀時間貢獻，不猜作者分類。
    for (final read in input.readRecords) {
      if (seenRecords.contains(read.bookName)) continue;
      final status = statuses[read.bookName];
      final feedback = feedbackByRecord[read.bookName] ?? const [];
      final hasEvidence =
          status?.status != null ||
          read.readTime > 0 ||
          read.lastRead > 0 ||
          feedback.isNotEmpty;
      if (!hasEvidence) continue;
      final split = BookSourceKind.splitRecordName(read.bookName);
      final baseWeight = status?.status != null
          ? _statusWeight(status!.status!, null)
          : (read.readTime >= 1800 ? 0.35 : 0.15);
      final timestamp = _latestTimestamp([
        read.lastRead,
        status?.updatedAt ?? 0,
        for (final item in feedback) item.createdAt,
      ]);
      docs.add(
        _Doc(
          recordName: read.bookName,
          bookName: split.name,
          author: '',
          kind: '',
          customTag: null,
          title: split.name,
          intro: null,
          highlights: const [],
          baseWeight: baseWeight,
          confidence: confidenceOf(read.readTime),
          recency: recencyOf(timestamp, now),
          finished: status?.status == BookReadingStatus.finished,
          timestamp: timestamp,
          recordOnly: true,
        ),
      );
    }

    // 推薦按讚／沒興趣／加入書架都會立刻改造口味，即使那本書還不在書架或閱讀紀錄。
    for (final item in input.feedback) {
      if (item.action == RecommendationFeedbackAction.notInterested) {
        // 對已讀過的書按沒興趣是扣在原本那筆上；不在書架的書才另外補一筆負訊號。
        // 這裡一律補一筆，負權重會和正權重相加，仍舊比只看書名準。
      }
      final base = switch (item.action) {
        RecommendationFeedbackAction.like => likeWeight,
        RecommendationFeedbackAction.notInterested => notInterestedWeight,
        RecommendationFeedbackAction.addedToShelf => addedToShelfWeight,
      };
      docs.add(
        _Doc(
          recordName: item.recordName,
          bookName: item.bookName,
          author: item.author ?? '',
          kind: item.kind ?? '',
          customTag: null,
          title: item.bookName,
          intro: null,
          highlights: const [],
          baseWeight: base,
          confidence: 1,
          recency: recencyOf(item.createdAt, now),
          finished: false,
          timestamp: item.createdAt,
          feedbackOnly: true,
        ),
      );
    }

    for (final category in input.bootstrapCategories) {
      final token = category.trim();
      if (token.isEmpty) continue;
      docs.add(
        _Doc(
          bookName: null,
          author: '',
          kind: token,
          customTag: null,
          title: null,
          intro: null,
          highlights: const [],
          baseWeight: bootstrapWeight,
          confidence: 1,
          recency: 1,
          finished: false,
          timestamp: now.millisecondsSinceEpoch,
          bootstrap: true,
        ),
      );
    }
    for (final author in input.bootstrapAuthors) {
      final token = _cleanAuthor(author);
      if (token.isEmpty) continue;
      docs.add(
        _Doc(
          bookName: null,
          author: token,
          kind: '',
          customTag: null,
          title: null,
          intro: null,
          highlights: const [],
          baseWeight: bootstrapWeight,
          confidence: 1,
          recency: 1,
          finished: false,
          timestamp: now.millisecondsSinceEpoch,
          bootstrap: true,
        ),
      );
    }

    final accum = <String, _TermAccum>{};
    for (final doc in docs) {
      if (doc.baseWeight == 0) continue;
      final contribution = doc.baseWeight * doc.confidence * doc.recency;
      if (contribution.abs() < 0.00001) continue;
      final terms = _termsForDoc(doc);
      final seenInDoc = <String>{};
      for (final entry in terms) {
        final key = '${entry.kind.index}\u0000${entry.key}';
        if (!seenInDoc.add(key)) continue;
        final termContribution = contribution * entry.weight;
        final slot = accum.putIfAbsent(
          key,
          () => _TermAccum(entry.kind, entry.key, entry.display),
        );
        slot.add(termContribution, doc);
      }
    }

    final docCount = docs.length;
    final terms = <TasteTerm>[];
    for (final slot in accum.values) {
      if (slot.rawTotal.abs() < 0.00005) continue;
      final df = slot.documents.length;
      final idf = 0.5 + math.log(1 + (docCount - df + 1) / (df + 1));
      final weight = _round(slot.rawTotal * idf);
      final positive = _round(slot.rawPositive * idf);
      final negative = _round(slot.rawNegative * idf);
      if (weight.abs() < 0.0001 && positive == 0 && negative == 0) continue;
      final sources = slot.sources.entries.toList()
        ..sort((a, b) => b.value.abs().compareTo(a.value.abs()));
      terms.add(
        TasteTerm(
          kind: slot.kind,
          key: slot.key,
          display: slot.display,
          weight: weight,
          positiveWeight: positive,
          negativeWeight: negative,
          bookCount: slot.documents.length,
          sources: [
            for (final source in sources.take(3))
              TasteSource(
                bookName: source.key,
                finished: slot.finishedBooks.contains(source.key),
                weight: _round(source.value),
                bootstrap: slot.bootstrap,
              ),
          ],
        ),
      );
    }

    terms.sort((a, b) {
      if (a.weight > 0 && b.weight > 0) return b.weight.compareTo(a.weight);
      if (a.weight < 0 && b.weight < 0) return a.weight.compareTo(b.weight);
      if (a.weight > 0) return -1;
      if (b.weight > 0) return 1;
      return 0;
    });

    final readDocs = docs.where((doc) => !doc.feedbackOnly && !doc.bootstrap);
    int finishedCount = 0;
    int droppedCount = 0;
    for (final book in input.books) {
      final status = statuses[book.recordName]?.status;
      if (status == BookReadingStatus.finished) finishedCount++;
      if (status == BookReadingStatus.dropped) droppedCount++;
    }
    for (final read in input.readRecords) {
      if (seenRecords.contains(read.bookName)) continue;
      final status = statuses[read.bookName]?.status;
      if (status == BookReadingStatus.finished) finishedCount++;
      if (status == BookReadingStatus.dropped) droppedCount++;
    }
    var totalReadSeconds = 0;
    for (final read in input.readRecords) {
      if (read.readTime > 0) totalReadSeconds += read.readTime;
    }

    final profile = TasteProfile(
      builtAt: now,
      readBookCount: readDocs.length,
      finishedCount: finishedCount,
      droppedCount: droppedCount,
      totalReadSeconds: totalReadSeconds,
      terms: terms,
      hash: _hashOf(
        readBookCount: readDocs.length,
        finishedCount: finishedCount,
        droppedCount: droppedCount,
        terms: terms,
      ),
    );
    return profile;
  }

  static double progressWeight(double ratio) {
    if (ratio >= 0.8) return highProgressWeight;
    if (ratio >= 0.2) return 0.4 + ((ratio - 0.2) / 0.6) * 0.2;
    if (ratio >= 0.1) return 0.15;
    return 0.1;
  }

  static double statusWeight(BookReadingStatus status, double? progress) =>
      _statusWeight(status, progress);

  static double _statusWeight(BookReadingStatus status, double? progress) {
    switch (status) {
      case BookReadingStatus.finished:
        return finishedWeight;
      case BookReadingStatus.dropped:
        return droppedWeight;
      case BookReadingStatus.reading:
        if (progress == null) return 0.4;
        return math.max(progressWeight(progress), 0.4);
    }
  }

  static double _baseWeight(
    BookReadingStatus? status,
    double? progress,
    ReadRecord? read,
    Book book,
  ) {
    if (status != null) return _statusWeight(status, progress);
    if (progress != null) return progressWeight(progress);
    final readSeconds = read?.readTime ?? 0;
    if (readSeconds >= 1800) return 0.35;
    if (readSeconds > 0 || (read?.lastRead ?? 0) > 0) return 0.15;
    return 0.1;
  }

  double? _progressOf(Book book) {
    final total = book.totalChapterNum;
    if (total <= 0) return null;
    return (book.chapterIndex / total).clamp(0.0, 1.0);
  }

  /// 閱讀時間換成 0.2–1 的信心：每本書最多一份，讀得再久也不能蓋過其他本。
  static double confidenceOf(int readSeconds) {
    const baseSeconds = 900.0;
    const saturationSeconds = 20 * 3600.0;
    final seconds = math.max(0, readSeconds).toDouble();
    final value =
        math.log(1 + (seconds + baseSeconds) / 3600) /
        math.log(1 + saturationSeconds / 3600);
    return value.clamp(0.2, 1.0).toDouble();
  }

  double recencyOf(int timestampMs, DateTime now) {
    if (timestampMs <= 0) return 1;
    final ageDays =
        math.max(0.0, now.millisecondsSinceEpoch - timestampMs) /
        Duration.millisecondsPerDay;
    final factor = math.pow(0.5, ageDays / recencyHalfLifeDays).toDouble();
    return factor.clamp(0.1, 1.0).toDouble();
  }

  static int _latestTimestamp(Iterable<int> values) {
    var latest = 0;
    for (final value in values) {
      if (value > latest) latest = value;
    }
    return latest;
  }

  static String _cleanAuthor(String value) {
    var author = value.trim();
    author = author.replaceAll(RegExp(r'[\s（(]*(?:著|作者)[)）]?\s*$'), '');
    return author.trim();
  }

  static List<_TermDraft> _termsForDoc(_Doc doc) {
    final result = <_TermDraft>[];
    final author = _cleanAuthor(doc.author);
    if (author.isNotEmpty) {
      final key = normalizeSearchText(author);
      if (key.isNotEmpty) {
        result.add(_TermDraft(TasteTermKind.author, key, author, 2.0));
      }
    }
    final categories = _categoriesOf(doc.kind, doc.customTag);
    for (final category in categories) {
      final key = normalizeSearchText(category);
      if (key.isNotEmpty && key.length <= 24) {
        result.add(_TermDraft(TasteTermKind.category, key, category, 0.85));
      }
    }
    if (doc.title != null && doc.title!.trim().isNotEmpty) {
      for (final entry in _extractKeywords(
        doc.title!,
        maxTerms: 8,
        minFrequency: 1,
      ).entries) {
        result.add(
          _TermDraft(
            TasteTermKind.keyword,
            entry.key,
            entry.key,
            2.6 * entry.value,
          ),
        );
      }
    }
    final intro = doc.intro;
    if (intro != null && intro.trim().isNotEmpty) {
      for (final entry in _extractKeywords(
        _plainText(intro, maxChars: 700),
        maxTerms: 10,
        minFrequency: 2,
      ).entries) {
        result.add(
          _TermDraft(
            TasteTermKind.keyword,
            entry.key,
            entry.key,
            0.65 * entry.value,
          ),
        );
      }
    }
    for (final quote in doc.highlights) {
      for (final entry in _extractKeywords(
        _plainText(quote, maxChars: 400),
        maxTerms: 8,
        minFrequency: 1,
      ).entries) {
        result.add(
          _TermDraft(
            TasteTermKind.keyword,
            entry.key,
            entry.key,
            1.25 * entry.value,
          ),
        );
      }
    }
    return result;
  }

  static List<String> _categoriesOf(String? kind, String? customTag) {
    final tokens = <String>[];
    void add(String? raw) {
      if (raw == null) return;
      for (final piece in raw.split(RegExp(r'[\s,，、/|;；:：·\-_]+'))) {
        final token = piece.trim();
        if (token.isEmpty || token.length > 24) continue;
        if (!tokens.any(
          (item) => normalizeSearchText(item) == normalizeSearchText(token),
        )) {
          tokens.add(token);
        }
      }
    }

    add(kind);
    add(customTag);
    return tokens;
  }

  static String _plainText(String text, {required int maxChars}) {
    final stripped = text
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'&[a-zA-Z#0-9]+;'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return stripped.length <= maxChars
        ? stripped
        : stripped.substring(0, maxChars);
  }

  static final RegExp _cjkRun = RegExp(r'[\u4e00-\u9fff]+');
  static final RegExp _latinRun = RegExp(r'[A-Za-z][A-Za-z0-9]{2,}');
  static final RegExp _edgeParticles = RegExp(
    r'^[的了著过過吗嗎呢吧啊呀哦嗯]|[的了著过過吗嗎呢吧啊呀哦嗯]$',
  );

  static const Set<String> _stopwords = {
    '一个',
    '一個',
    '一种',
    '一種',
    '一些',
    '一样',
    '一樣',
    '一直',
    '一起',
    '我们',
    '我們',
    '你们',
    '你們',
    '他们',
    '他們',
    '她们',
    '她們',
    '它们',
    '自己',
    '这个',
    '這個',
    '那个',
    '那個',
    '这些',
    '這些',
    '那些',
    '这里',
    '這裡',
    '那里',
    '那裡',
    '什么',
    '什麼',
    '怎么',
    '怎麼',
    '为什么',
    '為什麼',
    '时候',
    '時候',
    '知道',
    '已经',
    '已經',
    '但是',
    '可是',
    '因为',
    '因為',
    '所以',
    '如果',
    '虽然',
    '雖然',
    '然后',
    '然後',
    '起来',
    '起來',
    '出来',
    '出來',
    '一下',
    '一点',
    '一點',
    '不是',
    '就是',
    '只是',
    '还是',
    '還是',
    '没有',
    '沒有',
    '不能',
    '不会',
    '不會',
    '可以',
    '可能',
    '应该',
    '應該',
    '需要',
    '看到',
    '看着',
    '看著',
    '说道',
    '說道',
    '心中',
    '眼中',
    '脸上',
    '臉上',
    '手里',
    '手裡',
    '身上',
    '开始',
    '開始',
    '最后',
    '最後',
    '突然',
    '仿佛',
    '似乎',
    '其实',
    '其實',
    '当然',
    '當然',
    '而且',
    '并且',
    '並且',
    '或者',
    '以及',
    '对于',
    '對於',
    '关于',
    '關於',
    '通过',
    '通過',
    '所有',
    '一切',
    '这样的',
    '這樣的',
    '那样',
    '那樣',
    '这么',
    '這麼',
    '那么',
    '那麼',
    'the',
    'and',
    'for',
    'with',
    'that',
    'this',
    'from',
    'have',
    'has',
    'was',
    'were',
    'are',
    'you',
    'your',
    'his',
    'her',
    'their',
    'they',
    'she',
    'him',
    'not',
    'but',
    'all',
    'can',
  };

  /// 中文用 2–4 字片段、英文用 3 字以上的詞；回傳 key 是正規化字，value 是 0.4–1 的權重。
  static Map<String, double> _extractKeywords(
    String text, {
    required int maxTerms,
    required int minFrequency,
  }) {
    final normalized = normalizeSearchText(text);
    if (normalized.isEmpty) return const {};
    final counts = <String, int>{};
    for (final match in _cjkRun.allMatches(normalized)) {
      final run = match.group(0)!;
      for (var length = 2; length <= 4; length++) {
        if (run.length < length) break;
        for (var i = 0; i + length <= run.length; i++) {
          final term = run.substring(i, i + length);
          if (_stopwords.contains(term)) continue;
          if (_edgeParticles.hasMatch(term)) continue;
          if (_allSameChar(term)) continue;
          counts.update(term, (value) => value + 1, ifAbsent: () => 1);
        }
      }
    }
    for (final match in _latinRun.allMatches(normalized)) {
      final word = match.group(0)!.toLowerCase();
      if (word.length < 3 || _stopwords.contains(word)) continue;
      counts.update(word, (value) => value + 1, ifAbsent: () => 1);
    }
    // 先把長詞留下來，再丟掉被長詞包住、次數差不多的短詞，避免「诡秘」「诡秘之」「诡秘之主」全進榜。
    final selected = <MapEntry<String, int>>[];
    final sortedByLength =
        counts.entries.where((entry) => entry.value >= minFrequency).toList()
          ..sort((a, b) {
            final byLength = b.key.length.compareTo(a.key.length);
            if (byLength != 0) return byLength;
            final byCount = b.value.compareTo(a.value);
            if (byCount != 0) return byCount;
            return a.key.compareTo(b.key);
          });
    for (final candidate in sortedByLength) {
      if (selected.length >= maxTerms) break;
      final contained = selected.any(
        (kept) =>
            kept.key.length > candidate.key.length &&
            kept.key.contains(candidate.key) &&
            kept.value >= candidate.value,
      );
      if (contained) continue;
      selected.add(candidate);
    }
    final maxCount = selected.fold<int>(
      0,
      (value, entry) => math.max(value, entry.value),
    );
    return {
      for (final entry in selected)
        entry.key: 0.4 + 0.6 * (entry.value / math.max(1, maxCount)),
    };
  }

  static bool _allSameChar(String term) {
    if (term.isEmpty) return false;
    final first = term[0];
    return term.split('').every((char) => char == first);
  }

  static String _hashOf({
    required int readBookCount,
    required int finishedCount,
    required int droppedCount,
    required List<TasteTerm> terms,
  }) {
    final canonical = terms.toList()
      ..sort((a, b) {
        final byKind = a.kind.index.compareTo(b.kind.index);
        return byKind != 0 ? byKind : a.key.compareTo(b.key);
      });
    final data = {
      'read': readBookCount,
      'finished': finishedCount,
      'dropped': droppedCount,
      'terms': [
        for (final term in canonical)
          {
            'k': term.kind.wireName,
            'n': term.key,
            'w': _round(term.weight),
            'p': _round(term.positiveWeight),
            'm': _round(term.negativeWeight),
          },
      ],
    };
    return sha1.convert(utf8.encode(jsonEncode(data))).toString();
  }
}

double _round(double value) => (value * 10000).round() / 10000;

class _Doc {
  const _Doc({
    this.recordName,
    this.bookName,
    required this.author,
    required this.kind,
    required this.customTag,
    required this.title,
    required this.intro,
    required this.highlights,
    required this.baseWeight,
    required this.confidence,
    required this.recency,
    required this.finished,
    required this.timestamp,
    this.recordOnly = false,
    this.feedbackOnly = false,
    this.bootstrap = false,
  });

  final String? recordName;
  final String? bookName;
  final String author;
  final String? kind;
  final String? customTag;
  final String? title;
  final String? intro;
  final List<String> highlights;
  final double baseWeight;
  final double confidence;
  final double recency;
  final bool finished;
  final int timestamp;
  final bool recordOnly;
  final bool feedbackOnly;
  final bool bootstrap;
}

class _TermDraft {
  const _TermDraft(this.kind, this.key, this.display, this.weight);

  final TasteTermKind kind;
  final String key;
  final String display;
  final double weight;
}

class _TermAccum {
  _TermAccum(this.kind, this.key, this.display);

  final TasteTermKind kind;
  final String key;
  String display;
  double rawTotal = 0;
  double rawPositive = 0;
  double rawNegative = 0;
  final Set<String> documents = {};
  final Set<String> finishedBooks = {};
  final Map<String, double> sources = {};
  bool bootstrap = false;

  void add(double weight, _Doc doc) {
    rawTotal += weight;
    if (weight >= 0) {
      rawPositive += weight;
    } else {
      rawNegative += weight;
    }
    documents.add(doc.recordName ?? doc.bookName ?? doc.title ?? key);
    if (doc.bootstrap) {
      bootstrap = true;
    }
    final sourceName = doc.bookName;
    if (sourceName != null && sourceName.trim().isNotEmpty) {
      sources.update(
        sourceName,
        (value) => value + weight,
        ifAbsent: () => weight,
      );
      if (doc.finished && weight > 0) finishedBooks.add(sourceName);
    }
    if (rawPositive >= rawNegative.abs()) {
      // 保留從正權重來的那個寫法（作者名大小寫、分類寫法）。
      if (doc.author.isNotEmpty && kind == TasteTermKind.author) {
        display = doc.author;
      } else if (kind == TasteTermKind.category && doc.kind != null) {
        final piece = doc.kind!
            .split(RegExp(r'[\s,，、/|;；:：·\-_]+'))
            .firstWhere(
              (value) => normalizeSearchText(value) == key,
              orElse: () => display,
            )
            .trim();
        if (piece.isNotEmpty) display = piece;
      }
    }
  }
}
