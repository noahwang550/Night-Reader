import '../models/book/book.dart';
import '../models/book/book_classification.dart';
import 'book_taxonomy.dart';

/// 規則/元資料分類的結果；[confidence] 是 0–1 的粗略信心，來源見 [source]。
class ClassificationResult {
  const ClassificationResult({
    this.categoryId,
    this.tags = const [],
    this.confidence,
    this.source = ClassificationSource.rule,
  });

  final String? categoryId;
  final List<String> tags;
  final double? confidence;
  final ClassificationSource source;

  bool get isEmpty => categoryId == null && tags.isEmpty;
}

/// 用書名、作者、簡介、書源 kind、EPUB subjects、檔名做規則分類。
///
/// 優先順序：書源 kind / customTag / EPUB subjects（metadata）> 檔名/書名 >
/// 簡介（rule）。不做網路請求、不猜連載狀態；同分時取較深的分類與較長的詞。
ClassificationResult classifyBookByRules({
  required Book book,
  required BookTaxonomy taxonomy,
  List<String> metadataSubjects = const [],
  String? fileName,
}) {
  if (taxonomy.categories.isEmpty && taxonomy.tags.isEmpty) {
    return const ClassificationResult();
  }

  final categoryScores =
      <String, ({double score, int length, String origin})>{};
  final tagScores = <String, ({double score, String origin})>{};

  void addCategory(String id, double score, String term, String origin) {
    final current = categoryScores[id];
    if (current == null ||
        score > current.score ||
        (score == current.score && term.length > current.length)) {
      categoryScores[id] = (score: score, length: term.length, origin: origin);
    }
  }

  void addTag(String id, double score, String origin) {
    final current = tagScores[id];
    if (current == null || score > current.score) {
      tagScores[id] = (score: score, origin: origin);
    }
  }

  // 1. metadata：書源 kind/customTag 與 EPUB subjects。
  final metadataGroups = <({String raw, double weight, String origin})>[
    if ((book.kind ?? '').trim().isNotEmpty)
      (raw: book.kind!.trim(), weight: 0.95, origin: 'kind'),
    if ((book.customTag ?? '').trim().isNotEmpty)
      (raw: book.customTag!.trim(), weight: 0.94, origin: 'customTag'),
    for (final subject in metadataSubjects)
      if (subject.trim().isNotEmpty)
        (raw: subject.trim(), weight: 0.92, origin: 'subject'),
  ];
  for (final group in metadataGroups) {
    final full = normalizeTaxonomyText(group.raw);
    if (full.isEmpty) continue;
    final tokens = _splitMetadataTokens(group.raw);
    for (final rawToken in tokens) {
      final token = normalizeTaxonomyText(rawToken);
      if (token.isEmpty) continue;
      final exactCategory = taxonomy.resolveCategoryToken(token);
      if (exactCategory != null) {
        addCategory(exactCategory, group.weight, token, group.origin);
      }
      final exactTag = taxonomy.resolveTagToken(token);
      if (exactTag != null) addTag(exactTag, group.weight, group.origin);
    }
    // 書源 kind 可能是「玄幻,东方玄幻」以外的一整串，或 subject 是「玄幻小说」。
    for (final entry in taxonomy.categoryTermEntries) {
      final term = entry.key;
      if (term.length < 2 || !full.contains(term)) continue;
      for (final id in entry.value) {
        addCategory(
          id,
          (group.weight - 0.03) + _termBonus(term),
          term,
          group.origin,
        );
      }
    }
    for (final entry in taxonomy.tagTermEntries) {
      final term = entry.key;
      if (!_shouldContainMatch(term)) continue;
      if (!full.contains(term)) continue;
      for (final id in entry.value) {
        addTag(id, group.weight - 0.04 + _termBonus(term), group.origin);
      }
    }
  }

  // 2. PC 共享規則：keywords 命中中繼資料/書名/簡介/檔名，附帶分類與標籤。
  for (final rule in taxonomy.rules) {
    final category =
        taxonomy.resolveCategoryValue(rule.category) ?? rule.category;
    var matched = false;
    var bestScore = 0.0;
    var bestOrigin = 'fileName';
    for (final keyword in rule.keywords) {
      final term = normalizeTaxonomyText(keyword);
      if (!_shouldContainMatch(term)) continue;
      for (final group in metadataGroups) {
        final full = normalizeTaxonomyText(group.raw);
        if (!full.contains(term)) continue;
        final score = group.weight + 0.02 + _termBonus(term);
        if (score > bestScore) {
          bestScore = score;
          bestOrigin = group.origin;
          matched = true;
        }
      }
      if (bestScore < 0.9) {
        // 標題/簡介/檔名稍後一起算；先用名稱與簡介。
        final title = normalizeTaxonomyText(book.name);
        if (title.contains(term)) {
          final score = 0.73 + _termBonus(term);
          if (score > bestScore) {
            bestScore = score;
            bestOrigin = 'title';
            matched = true;
          }
        }
      }
    }
    if (matched) {
      addCategory(category, bestScore, rule.id, bestOrigin);
      for (final rawTag in rule.tags) {
        final tag = taxonomy.resolveTagToken(rawTag) ?? rawTag;
        addTag(tag, bestScore - 0.02, bestOrigin);
      }
    }
  }

  // 3. 標題 / 簡介 / 檔名。
  final nameText = normalizeTaxonomyText(book.name);
  final introRaw = (book.customIntro?.trim().isNotEmpty ?? false)
      ? book.customIntro!.trim()
      : (book.intro ?? '').trim();
  final introText = normalizeTaxonomyText(
    introRaw.length > 800 ? introRaw.substring(0, 800) : introRaw,
  );
  final localFile =
      fileName ??
      (book.isLocal
          ? book.bookUrl.replaceFirst('local://', '').split('/').last
          : null);
  final fileNameText = normalizeTaxonomyText(
    localFile == null ? '' : _stripExtension(localFile),
  );

  void scanField(String text, double weight, String origin) {
    if (text.isEmpty) return;
    for (final entry in taxonomy.categoryTermEntries) {
      final term = entry.key;
      if (!_shouldContainMatch(term) || !text.contains(term)) continue;
      for (final id in entry.value) {
        addCategory(id, weight + _termBonus(term), term, origin);
      }
    }
    for (final entry in taxonomy.tagTermEntries) {
      final term = entry.key;
      if (!_shouldContainMatch(term) || !text.contains(term)) continue;
      for (final id in entry.value) {
        addTag(id, weight - 0.05 + _termBonus(term), origin);
      }
    }
  }

  for (final rule in taxonomy.rules) {
    final category =
        taxonomy.resolveCategoryValue(rule.category) ?? rule.category;
    var bestScore = 0.0;
    var bestOrigin = '';
    for (final keyword in rule.keywords) {
      final term = normalizeTaxonomyText(keyword);
      if (!_shouldContainMatch(term)) continue;
      if (fileNameText.contains(term)) {
        final score = 0.79 + _termBonus(term);
        if (score > bestScore) {
          bestScore = score;
          bestOrigin = 'fileName';
        }
      }
      if (nameText.contains(term)) {
        final score = 0.73 + _termBonus(term);
        if (score > bestScore) {
          bestScore = score;
          bestOrigin = 'title';
        }
      }
      if (introText.contains(term)) {
        final score = 0.57 + _termBonus(term);
        if (score > bestScore) {
          bestScore = score;
          bestOrigin = 'intro';
        }
      }
    }
    if (bestScore > 0) {
      addCategory(category, bestScore, rule.id, bestOrigin);
      for (final rawTag in rule.tags) {
        final tag = taxonomy.resolveTagToken(rawTag) ?? rawTag;
        addTag(tag, bestScore - 0.04, bestOrigin);
      }
    }
  }

  scanField(fileNameText, 0.78, 'fileName');
  scanField(nameText, 0.72, 'title');
  scanField(introText, 0.56, 'intro');

  String? categoryId;
  double? confidence;
  ClassificationSource source = ClassificationSource.rule;
  if (categoryScores.isNotEmpty) {
    final ranked = categoryScores.entries.toList()
      ..sort((a, b) {
        final score = b.value.score.compareTo(a.value.score);
        if (score != 0) return score;
        final depth = taxonomy
            .depthOf(b.key)
            .compareTo(taxonomy.depthOf(a.key));
        if (depth != 0) return depth;
        final length = b.value.length.compareTo(a.value.length);
        if (length != 0) return length;
        return a.key.compareTo(b.key);
      });
    final best = ranked.first;
    categoryId = best.key;
    confidence = best.value.score.clamp(0.3, 0.98);
    if (best.value.origin == 'kind' ||
        best.value.origin == 'customTag' ||
        best.value.origin == 'subject') {
      source = ClassificationSource.metadata;
    }
  }

  final orderedTags = tagScores.entries.toList()
    ..sort((a, b) {
      final score = b.value.score.compareTo(a.value.score);
      if (score != 0) return score;
      final sortA = taxonomy.tagById(a.key)?.sort ?? 0;
      final sortB = taxonomy.tagById(b.key)?.sort ?? 0;
      if (sortA != sortB) return sortA.compareTo(sortB);
      return a.key.compareTo(b.key);
    });
  final categoryNames = categoryId == null
      ? const <String>{}
      : {
          for (final name in taxonomy.categoryPathNames(categoryId))
            normalizeTaxonomyText(name),
        };
  final seenTagNames = <String>{};
  final tags = <String>[];
  for (final entry in orderedTags) {
    final name = taxonomy.tagById(entry.key)?.name ?? entry.key;
    final normalized = normalizeTaxonomyText(name);
    if (categoryNames.contains(normalized) || !seenTagNames.add(normalized)) {
      continue;
    }
    tags.add(entry.key);
    if (tags.length >= 8) break;
  }
  if (categoryId == null && tags.isNotEmpty) {
    confidence ??= orderedTags.first.value.score.clamp(0.3, 0.9);
    if (orderedTags.first.value.origin == 'kind' ||
        orderedTags.first.value.origin == 'customTag' ||
        orderedTags.first.value.origin == 'subject') {
      source = ClassificationSource.metadata;
    }
  }

  return ClassificationResult(
    categoryId: categoryId,
    tags: tags,
    confidence: confidence == null ? null : (confidence * 100).round() / 100,
    source: source,
  );
}

List<String> _splitMetadataTokens(String raw) => raw
    .split(RegExp(r'[\s,，、;；/|｜·•:：.。()（）\[\]【】]+'))
    .map((token) => token.trim())
    .where((token) => token.isNotEmpty)
    .toList(growable: false);

String _stripExtension(String value) {
  final dot = value.lastIndexOf('.');
  return dot > 0 ? value.substring(0, dot) : value;
}

double _termBonus(String term) => (term.length.clamp(2, 6) - 2) * 0.004;

bool _shouldContainMatch(String term) {
  if (term.length >= 2) {
    // 純 ASCII 短詞（HE、BE）容易在英文單字裡誤中，只接受 metadata 完全相等。
    if (RegExp(r'^[a-z0-9]+$').hasMatch(term)) return term.length >= 5;
    return true;
  }
  return false;
}
