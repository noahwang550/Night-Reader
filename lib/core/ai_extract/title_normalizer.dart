import 'package:night_reader/core/chinese/chinese_utils.dart';

/// 搜書抽出的書名（[confidence]：'certain' 明確、'likely' 可能是、'no' 不是）。
typedef ExtractedTitle = ({String title, String author, String confidence});

/// 書名正規化（ADR 0095 自動加入規則第 1 條）：繁簡、全形半形、空格與大小寫
/// 都不算不同。保留「（第 N 部）」這類尾綴，讓同名不同部不被併成一本。
String normalizeTitle(String title) {
  final simplified = ChineseUtils.t2s(title);
  final buffer = StringBuffer();
  for (final rune in simplified.runes) {
    // 全形 ASCII（FF01–FF5E）轉半形；全形空格轉一般空格。
    if (rune >= 0xFF01 && rune <= 0xFF5E) {
      buffer.writeCharCode(rune - 0xFEE0);
    } else if (rune == 0x3000) {
      buffer.write(' ');
    } else {
      buffer.writeCharCode(rune);
    }
  }
  // 空格不算不同（ADR 0095）：移除所有空白，英文轉小寫。
  return buffer.toString().replaceAll(RegExp(r'\s'), '').toLowerCase();
}

/// 去重鍵：正規化書名 + 正規化作者。作者為空時只用書名，但「同書名、不同作者」
/// 會得到不同鍵而各自保留（交給確認頁讓讀者挑）。
String _dedupeKey(ExtractedTitle item) =>
    '${normalizeTitle(item.title)}|${normalizeTitle(item.author)}';

/// 書名清單去重（ADR 0095）：同一本書（正規化後同書名同作者）只留一個；
/// 「明確是」覆蓋「可能是」，其餘保留第一次出現的順序。同名不同部因尾綴不同，
/// 鍵不同，照樣各自留著。
List<ExtractedTitle> dedupeTitles(List<ExtractedTitle> titles) {
  final byKey = <String, ExtractedTitle>{};
  for (final item in titles) {
    if (item.confidence == 'no') continue;
    final key = _dedupeKey(item);
    final existing = byKey[key];
    if (existing == null ||
        (existing.confidence == 'likely' && item.confidence == 'certain')) {
      byKey[key] = item;
    }
  }
  return byKey.values.toList();
}
