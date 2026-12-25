import 'string_utils.dart';

/// 夜讀全 App 共用的字數規則。
///
/// 中文（CJK 表意文字、假名、諺文）逐字算 1；連續的拉丁字母或數字算 1 個字；
/// 空白、標點與其他符號不算。與書源 detail 的字數欄位分開：書源給的字數
/// 只信它自己標明「字」的數字，本地書與 EPUB 則用這個規則算。
abstract final class WordCount {
  /// 計算 [text] 的字數；規則見類別註解。
  static int count(String text) {
    if (text.isEmpty) return 0;
    var words = 0;
    var inWord = false;
    final units = text.codeUnits;
    for (var i = 0; i < units.length; i++) {
      final unit = units[i];
      if (_isCjkUnit(unit)) {
        words++;
        inWord = false;
        continue;
      }
      if (unit >= 0xD800 && unit <= 0xDBFF && i + 1 < units.length) {
        final next = units[i + 1];
        if (next >= 0xDC00 && next <= 0xDFFF) {
          final codePoint = 0x10000 + ((unit - 0xD800) << 10) + (next - 0xDC00);
          i++;
          if (_isCjkCodePoint(codePoint)) {
            words++;
            inWord = false;
            continue;
          }
        }
      }
      if (_isAsciiWord(unit)) {
        if (!inWord) {
          words++;
          inWord = true;
        }
      } else {
        inWord = false;
      }
    }
    return words;
  }

  /// 格式化字數；沒有值或 0 時回傳 null，由畫面顯示「字數未知」。
  static String? format(int? words) {
    if (words == null || words <= 0) return null;
    return StringUtils.formatWordCountInt(words);
  }

  static bool _isCjkUnit(int unit) =>
      (unit >= 0x3400 && unit <= 0x4DBF) ||
      (unit >= 0x4E00 && unit <= 0x9FFF) ||
      (unit >= 0xF900 && unit <= 0xFAFF) ||
      (unit >= 0x3040 && unit <= 0x30FF) ||
      (unit >= 0xAC00 && unit <= 0xD7A3);

  static bool _isCjkCodePoint(int codePoint) =>
      (codePoint >= 0x20000 && codePoint <= 0x2FA1F) ||
      (codePoint >= 0x30000 && codePoint <= 0x323AF);

  static bool _isAsciiWord(int unit) =>
      (unit >= 0x30 && unit <= 0x39) ||
      (unit >= 0x41 && unit <= 0x5A) ||
      (unit >= 0x61 && unit <= 0x7A);

  /// 不算空白以外的內容；主要是給呼叫端讀取長檔案時分段計算用的輔助。
  static int countChunks(Iterable<String> chunks) =>
      chunks.fold(0, (sum, chunk) => sum + count(chunk));
}
