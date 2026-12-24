import 'package:flutter/widgets.dart';

import '../chinese/chinese_display.dart';
import '../chinese/ui_language.dart';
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
