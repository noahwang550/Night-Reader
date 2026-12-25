import 'package:flutter/widgets.dart';

import '../chinese/chinese_display.dart';
import '../chinese/ui_language.dart';
import '../models/book/book_classification.dart';
import 'book_taxonomy.dart';

/// 分類表存簡體，依 App 介面語言顯示：簡體介面原樣，繁體介面轉繁體。
String taxonomyText(BuildContext context, String simplified) {
  if (simplified.isEmpty || UiLanguageScope.isSimplified(context)) {
    return simplified;
  }
  return ChineseDisplay.convert(simplified, convertType: 1);
}

/// 分類名稱；找不到分類時回傳 null。
String? taxonomyCategoryLabel(
  BuildContext context,
  BookTaxonomy taxonomy,
  String? id,
) {
  final category = taxonomy.categoryById(id);
  if (category == null) return null;
  return taxonomyText(context, category.name);
}

/// 標籤名稱；tags 存的是分類表 id，舊資料或未來 PC 傳來的原始字串也照顯示。
String taxonomyTagLabel(
  BuildContext context,
  BookTaxonomy taxonomy,
  String tag,
) {
  final resolved = taxonomy.tagById(tag);
  return taxonomyText(context, resolved?.name ?? tag);
}

/// 分類路徑顯示：父子同名只留一次，例如 `武俠/武俠` 畫成「武俠」。
String taxonomyCategoryPathLabel(
  BuildContext context,
  BookTaxonomy taxonomy,
  String? categoryId,
) {
  final seen = <String>{};
  final labels = <String>[];
  for (final name in taxonomy.categoryPathNames(categoryId)) {
    final key = normalizeTaxonomyText(name);
    if (!seen.add(key)) continue;
    labels.add(taxonomyText(context, name));
  }
  return labels.join(' / ');
}

/// 書架卡片的分類與標籤顯示：分類只取末段、路徑同名去重；標籤與分類同名
/// （或重複標籤）不再重複列出；`古典仙俠` 同時在分類與標籤也只出現一次。
({String? categoryLabel, List<String> tags}) shelfClassificationLabels(
  BuildContext context,
  BookTaxonomy taxonomy,
  BookClassification? classification,
) {
  if (classification == null) {
    return (categoryLabel: null, tags: const <String>[]);
  }
  final pathLabels = <String>[];
  final seenPath = <String>{};
  for (final name in taxonomy.categoryPathNames(classification.categoryId)) {
    final key = normalizeTaxonomyText(name);
    if (seenPath.add(key)) pathLabels.add(name);
  }
  final categoryRaw = pathLabels.isEmpty ? null : pathLabels.last;
  final categoryLabel = categoryRaw == null
      ? null
      : taxonomyText(context, categoryRaw);

  final seenTags = <String>{
    if (categoryRaw != null) normalizeTaxonomyText(categoryRaw),
    if (classification.categoryId case final id?) normalizeTaxonomyText(id),
  };
  final tags = <String>[];
  for (final rawTag in classification.tags) {
    final resolved = taxonomy.tagById(rawTag);
    final name = resolved?.name ?? rawTag;
    final key = normalizeTaxonomyText(name);
    if (key.isEmpty || !seenTags.add(key)) continue;
    tags.add(taxonomyText(context, name));
  }
  return (categoryLabel: categoryLabel, tags: tags);
}
