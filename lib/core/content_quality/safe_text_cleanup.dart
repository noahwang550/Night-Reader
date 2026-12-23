import 'book_fingerprint.dart';
import 'content_quality.dart';

/// 安全清理：只處理高信心的雜訊，不碰正文語意。
///
/// - 控制字元（保留換行、Tab）與零寬字元；
/// - 重複 3 次以上的注入行（保留第一次出現）；
/// - 已知的網站提示／廣告句子（固定樣式，可在預覽看到前後差異）。
SafeCleanupPlan previewSafeCleanup(
  String content, {
  List<RegExp> extraNoisePatterns = const <RegExp>[],
}) {
  if (content.isEmpty) {
    return SafeCleanupPlan(original: content, cleaned: content);
  }
  final edits = <ChapterCleanupEdit>[];
  var text = content;

  // 1. 控制字元與零寬字元。
  final removedRunes = <int>[];
  final runeBuffer = StringBuffer();
  for (final rune in text.runes) {
    if (isControlRune(rune) || isZeroWidthRune(rune)) {
      removedRunes.add(rune);
      continue;
    }
    if (rune == 0x0D && text.contains('\r\n')) {
      // 統一成 \n，不算雜訊。
      continue;
    }
    runeBuffer.writeCharCode(rune);
  }
  if (removedRunes.isNotEmpty) {
    final control = removedRunes.where(isControlRune).length;
    final zeroWidth = removedRunes.where(isZeroWidthRune).length;
    if (control > 0) {
      edits.add(
        ChapterCleanupEdit(
          kind: 'control',
          description: '移除 $control 個控制字元',
          count: control,
        ),
      );
    }
    if (zeroWidth > 0) {
      edits.add(
        ChapterCleanupEdit(
          kind: 'zeroWidth',
          description: '移除 $zeroWidth 個零寬字元',
          count: zeroWidth,
        ),
      );
    }
    text = runeBuffer.toString();
  }
  if (text.contains('\r')) {
    text = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  }

  // 2. 重複注入行（去空白後完全相同、長度 >= 6、出現 >= 3 次）。
  final lines = text.split('\n');
  final lineKeys = [
    for (final line in lines) line.replaceAll(RegExp(r'\s+'), ''),
  ];
  final counts = <String, int>{};
  for (final key in lineKeys) {
    if (key.length >= 6) counts[key] = (counts[key] ?? 0) + 1;
  }
  final seen = <String>{};
  final keptLines = <String>[];
  var removedLines = 0;
  for (var i = 0; i < lines.length; i++) {
    final key = lineKeys[i];
    if (key.length >= 6 && (counts[key] ?? 0) >= 3) {
      if (seen.add(key)) {
        keptLines.add(lines[i]);
      } else {
        removedLines += 1;
      }
    } else {
      keptLines.add(lines[i]);
    }
  }
  if (removedLines > 0) {
    edits.add(
      ChapterCleanupEdit(
        kind: 'repeatedLines',
        description: '移除 $removedLines 行重複注入文字',
        count: removedLines,
      ),
    );
    text = keptLines.join('\n');
  }

  // 3. 已知雜訊樣式（逐行處理，避免吃掉正文）。
  final patterns = <RegExp>[..._knownNoisePatterns, ...extraNoisePatterns];
  if (patterns.isNotEmpty) {
    var removedPatternLines = 0;
    var removedPatternChars = 0;
    final filtered = <String>[];
    for (final line in text.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty &&
          patterns.any((pattern) => pattern.hasMatch(trimmed))) {
        // 只能整行都是雜訊樣式才刪；正文裡出現網址片段不動。
        var covered = trimmed;
        for (final pattern in patterns) {
          covered = covered.replaceAll(pattern, '');
        }
        if (covered
            .replaceAll(
              RegExp(r'''[\s，。！？、,.!?;；:：\-—…"'“”‘’()（）\[\]【】<>《》]+'''),
              '',
            )
            .isEmpty) {
          removedPatternLines += 1;
          removedPatternChars += line.length;
          continue;
        }
      }
      filtered.add(line);
    }
    if (removedPatternLines > 0) {
      edits.add(
        ChapterCleanupEdit(
          kind: 'noisePattern',
          description: '移除 $removedPatternLines 行已知網站提示',
          count: removedPatternLines,
        ),
      );
      text = filtered.join('\n');
    }
    // 記錄字元數給呼叫端參考（目前只用行數）。
    assert(removedPatternChars >= 0);
  }

  // 移除清理後多出來的頭尾空行，但保留正文內段落。
  final trimmedLines = [...text.split('\n')];
  while (trimmedLines.isNotEmpty && trimmedLines.first.trim().isEmpty) {
    trimmedLines.removeAt(0);
  }
  while (trimmedLines.isNotEmpty && trimmedLines.last.trim().isEmpty) {
    trimmedLines.removeLast();
  }
  text = trimmedLines.join('\n');
  // 不要在沒改內容時動到原文的頭尾空白。
  if (edits.isEmpty) {
    return SafeCleanupPlan(original: content, cleaned: content);
  }
  return SafeCleanupPlan(original: content, cleaned: text, edits: edits);
}

final List<RegExp> _knownNoisePatterns = [
  RegExp(r'請(?:記住|收藏)本站|请(?:记住|收藏)本站'),
  RegExp(r'(?:最新|永久)(?:網址|网址|域名)[：:]\s*\S*'),
  RegExp(r'(?:一秒|一秒鐘|一秒钟)記住|一秒记住'),
  RegExp(r'(?:本章未完|本章未完成)[，,。.]?(?:請|请|點擊|点击)[^\n]{0,30}(?:下一頁|下一页|繼續閱讀|继续阅读)'),
  RegExp(r'(?:手機(?:用戶|用户)|手机(?:用户|用户))請(?:瀏覽|浏览|訪問|访问)[^\n]{0,40}'),
  RegExp(
    r'(?:更多精彩|更多好看|全本|無彈窗|无弹窗|免費閱讀|免费阅读)[^\n]{0,20}(?:盡在|尽在|請到|请到)[^\n]{0,40}',
  ),
  RegExp(r'(?:https?://|www\.)\S+'),
];
