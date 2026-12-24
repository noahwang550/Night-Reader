import 'dart:convert';
import 'dart:math' as math;

import 'content_quality.dart';

/// 純文字工具 + 書本指紋。
///
/// 沒有一套中文分詞器，所以用：
/// - 連續漢字的 2-gram TF-IDF（風格／常用詞）；
/// - 重複出現的 2～4 字詞（人名、地名、專有名詞）；
/// - 書名／作者／簡介切出的詞（早期章節的弱指紋）。
class BookFingerprint {
  const BookFingerprint({
    required this.name,
    required this.author,
    required this.intro,
    required this.bigrams,
    required this.terms,
    required this.entities,
    required this.rareTerms,
    required this.metadataTerms,
    required this.sampleCount,
    required this.sampleHashes,
  });

  final String name;
  final String author;
  final String intro;

  /// 2-gram -> TF-IDF 權重（已 L2 正規化）。
  final Map<String, double> bigrams;

  /// 2～4 字詞 -> 權重。
  final Map<String, double> terms;

  /// 反覆出現、像人名地名的詞。
  final List<String> entities;

  /// 含罕用字或較長的專名詞。
  final List<String> rareTerms;

  /// 書名／作者／簡介的詞。
  final List<String> metadataTerms;

  final int sampleCount;
  final List<String> sampleHashes;

  bool get hasStrongSamples => sampleCount >= 2 && bigrams.length >= 20;

  Map<String, dynamic> toJson() => {
    'name': name,
    'author': author,
    'intro': intro,
    'bigrams': bigrams,
    'terms': terms,
    'entities': entities,
    'rareTerms': rareTerms,
    'metadataTerms': metadataTerms,
    'sampleCount': sampleCount,
    'sampleHashes': sampleHashes,
  };

  factory BookFingerprint.fromJson(Map<String, dynamic> json) =>
      BookFingerprint(
        name: (json['name'] ?? '').toString(),
        author: (json['author'] ?? '').toString(),
        intro: (json['intro'] ?? '').toString(),
        bigrams: _doubleMap(json['bigrams']),
        terms: _doubleMap(json['terms']),
        entities: _stringList(json['entities']),
        rareTerms: _stringList(json['rareTerms']),
        metadataTerms: _stringList(json['metadataTerms']),
        sampleCount: (json['sampleCount'] as num?)?.toInt() ?? 0,
        sampleHashes: _stringList(json['sampleHashes']),
      );

  String encode() => jsonEncode(toJson());

  factory BookFingerprint.decode(String value) => BookFingerprint.fromJson(
    (jsonDecode(value) as Map).map((k, v) => MapEntry(k.toString(), v)),
  );

  FingerprintMatchSummary compare(String chapterText) {
    final query = _QueryText.from(stripContentNoise(chapterText));
    final bigramScore = _weightedCosine(bigrams, query.bigramCounts);
    final queryTerms = extractRankedTerms(
      chapterText,
      limit: 24,
    ).where((term) => term.term.length >= 2 && term.term.length <= 3).toList();
    final queryTermsSet = {for (final term in queryTerms) term.term};

    final entitiesHit = entities.where((entity) {
      return entity.length >= 2 &&
          (query.normalized.contains(entity) || queryTermsSet.contains(entity));
    }).toList();
    final entityOverlap = entities.isEmpty
        ? 0.0
        : entitiesHit.length / entities.length;

    var metadataHits = 0;
    for (final term in metadataTerms) {
      if (query.normalized.contains(term)) metadataHits += 1;
    }
    final metadataOverlap = metadataTerms.isEmpty
        ? 0.0
        : math.min(1.0, metadataHits / math.min(metadataTerms.length, 8));

    final knownTerms = <String>{
      ...terms.keys,
      ...entities,
      ...metadataTerms,
      if (titleKey.isNotEmpty) titleKey,
      if (author.trim().isNotEmpty) normalizeLiteraryText(author),
    };
    final candidateNew = <String>[];
    var newCount = 0;
    for (final ranked in queryTerms) {
      final term = ranked.term;
      if (term.length < 2) continue;
      if (knownTerms.any(
        (known) => known.contains(term) || term.contains(known),
      )) {
        continue;
      }
      newCount += 1;
      if (candidateNew.length < 12) candidateNew.add(term);
    }
    final newEntityRatio = queryTerms.isEmpty
        ? 0.0
        : newCount / queryTerms.length;

    final strong = hasStrongSamples;
    final aligned = strong
        ? (bigramScore >= 0.2 ||
              entityOverlap >= 0.12 ||
              metadataOverlap >= 0.34)
        : metadataOverlap >= 0.16;
    // 流暢但東拼西湊的防盜章節：篇章裡混進大量不屬於這本書的新詞，
    // 同時對本書取樣章節的詞彙與專名重疊都很低。
    final mixedContamination =
        strong &&
        metadataOverlap < 0.16 &&
        entityOverlap < 0.3 &&
        bigramScore < 0.45 &&
        newEntityRatio >= 0.72 &&
        newCount >= 8;
    final diverged = strong
        ? (mixedContamination ||
              (bigramScore < 0.14 &&
                  entityOverlap < 0.08 &&
                  metadataOverlap < 0.16 &&
                  (newEntityRatio >= 0.55 || newCount >= 4)))
        : (metadataTerms.length >= 2 &&
              metadataOverlap < 0.01 &&
              queryTerms.length >= 3 &&
              newCount >= 4 &&
              newEntityRatio >= 0.7);

    return FingerprintMatchSummary(
      bigramOverlap: bigramScore,
      entityOverlap: entityOverlap,
      metadataOverlap: metadataOverlap,
      newEntityRatio: newEntityRatio,
      matchedEntities: entitiesHit,
      newEntities: candidateNew,
      hasStrongSamples: strong,
      aligned: aligned,
      diverged: diverged,
    );
  }

  String get titleKey => normalizeLiteraryText(name);
}

/// 由書本資料與一些「好章節」建指紋。[goodChapters] 可以是空（早期章節用弱指紋）。
BookFingerprint buildBookFingerprint({
  required String name,
  required String author,
  required String intro,
  required List<({String contentHash, String content})> goodChapters,
  int maxChapters = 8,
}) {
  final samples = goodChapters.take(maxChapters).toList(growable: false);
  final cleanedIntro = stripContentNoise(intro);
  final cleanedSamples = [
    for (final sample in samples)
      (
        contentHash: sample.contentHash,
        content: stripContentNoise(sample.content),
      ),
  ];
  final docs = <String>[
    if (cleanedSamples.isEmpty) normalizeLiteraryText(cleanedIntro),
    for (final sample in cleanedSamples) normalizeLiteraryText(sample.content),
  ]..removeWhere((doc) => doc.isEmpty);

  final documentCount = math.max(1, docs.length);
  final df = <String, int>{};
  final counts = <String, int>{};
  var totalBigrams = 0;
  for (final doc in docs) {
    final seen = <String>{};
    final bigrams = extractBigrams(doc);
    for (final bigram in bigrams) {
      counts[bigram] = (counts[bigram] ?? 0) + 1;
      totalBigrams += 1;
      if (seen.add(bigram)) df[bigram] = (df[bigram] ?? 0) + 1;
    }
  }
  final rawWeights = <String, double>{};
  for (final entry in counts.entries) {
    final term = entry.key;
    if (isGenericBigram(term)) continue;
    final tf = entry.value / math.max(1, totalBigrams);
    final idf = math.log((1 + documentCount) / (1 + (df[term] ?? 1))) + 1;
    rawWeights[term] = tf * idf;
  }
  final bigrams = _topNormalized(rawWeights, limit: 600);

  final chapterText = cleanedSamples.map((sample) => sample.content).join('\n');
  final termCounts = <String, int>{};
  final chapterFrequency = <String, int>{};
  for (final sample in cleanedSamples) {
    final normalized = normalizeLiteraryText(sample.content);
    final seen = <String>{};
    for (final term in extractCandidateTerms(normalized)) {
      termCounts[term] = (termCounts[term] ?? 0) + 1;
      if (seen.add(term)) {
        chapterFrequency[term] = (chapterFrequency[term] ?? 0) + 1;
      }
    }
  }
  // 章節少時，同章內重複出現也算；多章時偏好跨章重複。
  final recurringThreshold = cleanedSamples.length >= 2 ? 2 : 3;
  final rankedTerms = extractRankedTerms(
    chapterText,
    limit: 120,
    precomputed: termCounts,
  );
  final entities = <String>[];
  final rareTerms = <String>[];
  final terms = <String, double>{};
  for (final ranked in rankedTerms) {
    final term = ranked.term;
    final freq = chapterFrequency[term] ?? 0;
    final score = _termScore(term, ranked.count);
    terms[term] = score;
    if (entities.length < 24 &&
        term.length >= 2 &&
        term.length <= 4 &&
        (freq >= recurringThreshold ||
            (cleanedSamples.length == 1 && ranked.count >= 3)) &&
        !isStopTerm(term)) {
      entities.add(term);
    }
    if (rareTerms.length < 24 &&
        term.length >= 2 &&
        (containsRareCjk(term) || term.length >= 4) &&
        !isStopTerm(term)) {
      rareTerms.add(term);
    }
  }
  final dedupedEntities = <String>[];
  for (final entity in entities) {
    // 「江未」和「江未寒」都出現時留下較長的專名。
    if (dedupedEntities.any((other) => other.contains(entity))) continue;
    dedupedEntities.removeWhere((other) => entity.contains(other));
    dedupedEntities.add(entity);
  }

  final metadataTerms = extractMetadataTerms(
    name: name,
    author: author,
    intro: cleanedIntro,
  );
  final sampleHashes = [
    for (final sample in samples)
      sample.contentHash.isNotEmpty
          ? sample.contentHash
          : hashContentQuick(sample.content),
  ];

  return BookFingerprint(
    name: name,
    author: author,
    intro: intro,
    bigrams: bigrams,
    terms: terms,
    entities: dedupedEntities.take(20).toList(growable: false),
    rareTerms: rareTerms,
    metadataTerms: metadataTerms,
    sampleCount: samples.length,
    sampleHashes: sampleHashes,
  );
}

List<String> extractMetadataTerms({
  required String name,
  required String author,
  required String intro,
}) {
  final result = <String>[];
  void addTerm(String term) {
    if (term.length < 2 || isStopTerm(term) || containsFunctionChar(term)) {
      return;
    }
    if (result.contains(term)) return;
    result.add(term);
  }

  void addFromText(String text) {
    final normalized = normalizeLiteraryText(text);
    if (normalized.isEmpty) return;
    final counts = extractTermCounts(normalized);
    for (final entry in counts.entries) {
      if (entry.key.length < 2 || entry.key.length > 3) continue;
      addTerm(entry.key);
    }
    for (final match in RegExp(r'\d{2,}').allMatches(text)) {
      addTerm(match.group(0)!);
    }
  }

  addFromText(name);
  addFromText(author);
  final cleanIntro = stripContentNoise(intro);
  final introHead = cleanIntro.length > 80
      ? cleanIntro.substring(0, 80)
      : cleanIntro;
  addFromText(introHead);
  return result.take(28).toList(growable: false);
}

/// 抽出連續漢字的 2-gram（去掉只有虛詞的組合）。
List<String> extractBigrams(String normalized) {
  final chars = normalized.runes.toList(growable: false);
  final result = <String>[];
  for (var i = 0; i + 1 < chars.length; i++) {
    if (!isCjkRune(chars[i]) || !isCjkRune(chars[i + 1])) continue;
    final bigram = String.fromCharCodes([chars[i], chars[i + 1]]);
    if (isBothFunctionChars(bigram) || isStopTerm(bigram)) continue;
    result.add(bigram);
  }
  return result;
}

/// 抽 2～4 字候選詞（含重複次數），供人名／地名與新詞叢集比對。
List<({String term, int count})> extractRankedTerms(
  String text, {
  int limit = 20,
  Map<String, int>? precomputed,
}) {
  final normalized = normalizeLiteraryText(text);
  final counts = precomputed ?? extractTermCounts(normalized);
  final visible = counts.entries.where((entry) {
    final term = entry.key;
    if (term.length < 2 || term.length > 4) return false;
    if (isStopTerm(term) || containsFunctionChar(term)) return false;
    return entry.value >= 2 ||
        (term.length >= 3 && entry.value >= 1 && containsRareCjk(term));
  }).toList();
  visible.sort((a, b) {
    final scoreA = _termScore(a.key, a.value);
    final scoreB = _termScore(b.key, b.value);
    final compare = scoreB.compareTo(scoreA);
    if (compare != 0) return compare;
    return b.key.length.compareTo(a.key.length);
  });
  final picked = <String>[];
  final result = <({String term, int count})>[];
  for (final entry in visible) {
    if (_isRedundantSubstring(entry.key, picked)) continue;
    picked.add(entry.key);
    result.add((term: entry.key, count: entry.value));
    if (result.length >= limit) break;
  }
  return result;
}

Map<String, int> extractTermCounts(String normalized) {
  final chars = normalized.runes.toList(growable: false);
  final counts = <String, int>{};
  for (var start = 0; start < chars.length; start++) {
    if (!isCjkRune(chars[start])) continue;
    for (var length = 2; length <= 4; length++) {
      final end = start + length;
      if (end > chars.length) break;
      var allCjk = true;
      for (var i = start; i < end; i++) {
        if (!isCjkRune(chars[i])) {
          allCjk = false;
          break;
        }
      }
      if (!allCjk) break;
      if (length == 4 && end < chars.length && isCjkRune(chars[end])) {
        // 5 字以上連續字串仍抽 4-gram，但降低短詞重疊；保留。
      }
      final term = String.fromCharCodes(chars.sublist(start, end));
      counts[term] = (counts[term] ?? 0) + 1;
    }
  }
  return counts;
}

List<String> extractCandidateTerms(String normalized) => [
  for (final entry in extractTermCounts(normalized).entries) entry.key,
];

class _QueryText {
  _QueryText._({required this.normalized, required this.bigramCounts});

  factory _QueryText.from(String text) {
    final normalized = normalizeLiteraryText(text);
    final counts = <String, int>{};
    for (final bigram in extractBigrams(normalized)) {
      counts[bigram] = (counts[bigram] ?? 0) + 1;
    }
    return _QueryText._(normalized: normalized, bigramCounts: counts);
  }

  final String normalized;
  final Map<String, int> bigramCounts;
}

double _weightedCosine(
  Map<String, double> fingerprint,
  Map<String, int> queryCounts,
) {
  if (fingerprint.isEmpty || queryCounts.isEmpty) return 0;
  var queryTotal = 0;
  for (final count in queryCounts.values) {
    queryTotal += count;
  }
  var dot = 0.0;
  var queryNorm = 0.0;
  for (final entry in queryCounts.entries) {
    final tf = entry.value / queryTotal;
    final weight = fingerprint[entry.key];
    if (weight == null) continue;
    dot += tf * weight * weight;
    queryNorm += tf * tf * weight * weight;
  }
  var fpNorm = 0.0;
  for (final weight in fingerprint.values) {
    fpNorm += weight * weight;
  }
  if (dot <= 0 || queryNorm <= 0 || fpNorm <= 0) return 0;
  return dot / (math.sqrt(queryNorm) * math.sqrt(fpNorm));
}

Map<String, double> _topNormalized(
  Map<String, double> raw, {
  required int limit,
}) {
  final entries = raw.entries.where((e) => e.value > 0).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final top = entries.take(limit).toList(growable: false);
  var norm = 0.0;
  for (final entry in top) {
    norm += entry.value * entry.value;
  }
  final sqrtNorm = math.sqrt(norm);
  if (sqrtNorm <= 0) return const <String, double>{};
  return {for (final entry in top) entry.key: entry.value / sqrtNorm};
}

double _termScore(String term, int count) =>
    count *
    (term.length == 2
        ? 1.0
        : term.length == 3
        ? 1.6
        : 2.0) *
    (containsRareCjk(term) ? 1.4 : 1.0);

bool _isRedundantSubstring(String candidate, List<String> picked) {
  for (final other in picked) {
    if (other.contains(candidate) && other.length > candidate.length) {
      return true;
    }
  }
  return false;
}

final RegExp _noiseLinePattern = RegExp(
  r'请记住本|請記住本|首发域名|首發域名|首发网址|首發網址|手机版阅读|手機版閱讀|'
  r'最新章节|最新章節|无弹窗|無彈窗|阅读网址|閱讀網址|推荐地址|推薦地址|'
  r'本章未完|请收藏|請收藏',
);
final RegExp _urlPattern = RegExp(
  r'https?://\S+|www\.\S+|m\.[\w.-]+',
  caseSensitive: false,
);
final RegExp _domainOnlyPattern = RegExp(
  r'^[\s\W]*(?:[a-z0-9-]+\.)+[a-z]{2,}[\s\W]*$',
  caseSensitive: false,
);

/// 去掉書源頁尾的網址與「請記住本書」等宣傳行，避免它們在指紋裡變成
/// 每章都相同的「共同詞」，把不同書的正文誤認成同一本。
String stripContentNoise(String input) {
  if (input.isEmpty) return input;
  final kept = <String>[];
  for (final line in input.split('\n')) {
    final text = line.trim();
    if (text.isEmpty) continue;
    final withoutUrls = text.replaceAll(_urlPattern, '').trim();
    if (withoutUrls.isEmpty) continue;
    if (_domainOnlyPattern.hasMatch(text)) continue;
    final hasPromo = _noiseLinePattern.hasMatch(text);
    if (hasPromo && text.length < 140) continue;
    kept.add(text);
  }
  return kept.join('\n');
}

/// 去掉標點與空白，只留漢字、拉丁字母、數字（小寫）。
String normalizeLiteraryText(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (isCjkRune(rune) || (rune >= 0x30 && rune <= 0x39)) {
      buffer.writeCharCode(rune);
    } else if (rune >= 0x41 && rune <= 0x5A) {
      buffer.writeCharCode(rune + 0x20);
    } else if (rune >= 0x61 && rune <= 0x7A) {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

bool isCjkRune(int rune) =>
    (rune >= 0x4E00 && rune <= 0x9FFF) ||
    (rune >= 0x3400 && rune <= 0x4DBF) ||
    (rune >= 0xF900 && rune <= 0xFAFF) ||
    (rune >= 0x20000 && rune <= 0x2FA1F) ||
    (rune >= 0x30000 && rune <= 0x323AF);

bool isPuaRune(int rune) =>
    (rune >= 0xE000 && rune <= 0xF8FF) ||
    (rune >= 0xF0000 && rune <= 0xFFFFD) ||
    (rune >= 0x100000 && rune <= 0x10FFFD);

bool isZeroWidthRune(int rune) =>
    (rune >= 0x200B && rune <= 0x200F) ||
    (rune >= 0x202A && rune <= 0x202E) ||
    (rune >= 0x2060 && rune <= 0x206F) ||
    rune == 0xFEFF ||
    rune == 0x180E;

bool isControlRune(int rune) =>
    (rune >= 0x00 && rune <= 0x08) ||
    rune == 0x0B ||
    rune == 0x0C ||
    (rune >= 0x0E && rune <= 0x1F) ||
    (rune >= 0x7F && rune <= 0x9F);

bool isPunctuationRune(int rune) =>
    (rune >= 0x3000 && rune <= 0x303F) ||
    (rune >= 0xFF00 && rune <= 0xFF0F) ||
    (rune >= 0xFF1A && rune <= 0xFF20) ||
    (rune >= 0xFF3B && rune <= 0xFF40) ||
    (rune >= 0xFF5B && rune <= 0xFF65) ||
    (rune >= 0x2010 && rune <= 0x2027) ||
    (rune >= 0x2030 && rune <= 0x205E) ||
    (rune >= 0x21 && rune <= 0x2F) ||
    (rune >= 0x3A && rune <= 0x40) ||
    (rune >= 0x5B && rune <= 0x60) ||
    (rune >= 0x7B && rune <= 0x7E);

const String _rareHanzi =
    '龘靐齉爩齾灪麤龖虤麣籲龗龕龜龝龠鰻鱻麤饢驫羴猋毳淼焱垚壵掱犇'
    '顟顠顡顢顣顤顥顦顧顨顩顪顫顬顭顮顯颰颱颲颳颴颵颶颷颸颹颺颻颼颽颾颿'
    '駜駝駞駟駠駡駢駣駤駥駦駧駨駩駪駫駬駭駮駯駰駱駲駳駴駵駶駷駸駹駺駻駼駽駾駿';

/// 粗略的常用字集合：夠判斷整段是否被罕見字／亂碼灌滿，不追求完整字頻表。

final Set<int> _explicitRareRunes = _rareHanzi.runes.toSet();

bool isRareCjkRune(int rune) {
  if (!isCjkRune(rune)) return false;
  if (_explicitRareRunes.contains(rune)) return true;
  if ((rune >= 0x3400 && rune <= 0x4DBF) ||
      (rune >= 0xF900 && rune <= 0xFAFF) ||
      rune >= 0x20000) {
    return true;
  }
  // 沒有完整字頻表時，只用明確的罕用字與擴充區判斷，避免把一般繁體字誤判。
  return false;
}

bool containsRareCjk(String text) => text.runes.any(isRareCjkRune);

bool isBothFunctionChars(String bigram) {
  for (final rune in bigram.runes) {
    if (!_functionRunes.contains(rune)) return false;
  }
  return true;
}

const String _functionChars =
    '的了是在我你他她它這这那有和就不人都也很到說说要去會会著着看过來来上下中為为與与及等把被讓让給给而但卻却又再才只還还將将時时之地得了一起沒没無无個个些'
    '嗎吗呢吧啊哦嗯嘛呀啦哇第自於于';
final Set<int> _functionRunes = _functionChars.runes.toSet();

final Set<String> _stopTerms = <String>{
  '一個',
  '一些',
  '一樣',
  '一直',
  '一起',
  '一切',
  '一次',
  '一種',
  '一聲',
  '一眼',
  '我們',
  '你們',
  '他們',
  '她們',
  '它們',
  '自己',
  '大家',
  '有人',
  '別人',
  '眾人',
  '這個',
  '那個',
  '這些',
  '那些',
  '這樣',
  '那樣',
  '這裡',
  '那裡',
  '這時',
  '那時',
  '什麼',
  '怎麼',
  '為什麼',
  '怎麼會',
  '是不是',
  '不是',
  '就是',
  '也是',
  '還是',
  '但是',
  '可是',
  '不過',
  '然而',
  '因為',
  '所以',
  '如果',
  '雖然',
  '只是',
  '只有',
  '已經',
  '正在',
  '剛剛',
  '剛才',
  '忽然',
  '突然',
  '終於',
  '於是',
  '然後',
  '接著',
  '最後',
  '第一',
  '第二',
  '第三',
  '心中',
  '眼中',
  '心裡',
  '臉上',
  '身上',
  '手中',
  '面前',
  '身後',
  '周圍',
  '四周',
  '附近',
  '聲音',
  '時候',
  '時間',
  '瞬間',
  '片刻',
  '不久',
  '很快',
  '慢慢',
  '立刻',
  '馬上',
  '頓時',
  '漸漸',
  '知道',
  '看著',
  '說道',
  '笑道',
  '問道',
  '答道',
  '點頭',
  '搖頭',
  '轉身',
  '起來',
  '出來',
  '下來',
  '過來',
  '上去',
  '下去',
  '進去',
  '回去',
  '東西',
  '事情',
  '問題',
  '地方',
  '世界',
  '天地',
  '天下',
  '人間',
  '可能',
  '應該',
  '可以',
  '需要',
  '覺得',
  '認為',
  '似乎',
  '彷彿',
  '好像',
  '真的',
  '確實',
  '果然',
  '居然',
  '竟然',
  '難道',
  '如何',
  '哪裡',
  '一邊',
  '一面',
  '同時',
  '此時',
  '此刻',
  '一時間',
  '不一會',
  '一會兒',
  '良久',
  '許久',
  '半晌',
};

bool isStopTerm(String term) => _stopTerms.contains(term);

bool containsFunctionChar(String term) =>
    term.runes.any(_functionRunes.contains);

bool isGenericBigram(String bigram) =>
    isStopTerm(bigram) || isBothFunctionChars(bigram);

/// 快速穩定的內容雜湊（只做去重鍵與快取，不用於安全用途）。
String hashContentQuick(String content) {
  var h1 = 0x811c9dc5;
  var h2 = 0x9e3779b9;
  for (final unit in content.codeUnits) {
    h1 ^= unit;
    h1 = (h1 * 0x01000193) & 0xffffffff;
    h2 ^= unit + 0x9e37;
    h2 = (h2 * 0x85ebca6b) & 0xffffffff;
  }
  return '${h1.toRadixString(16).padLeft(8, '0')}'
      '${h2.toRadixString(16).padLeft(8, '0')}';
}

Map<String, double> _doubleMap(Object? value) {
  if (value is Map) {
    return {
      for (final entry in value.entries)
        entry.key.toString(): (entry.value as num?)?.toDouble() ?? 0,
    };
  }
  return const <String, double>{};
}

List<String> _stringList(Object? value) => value is List
    ? value.map((item) => item.toString()).toList(growable: false)
    : const <String>[];
