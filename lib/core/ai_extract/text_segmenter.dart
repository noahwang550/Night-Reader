/// 長文本分段（ADR 0095 文本輸入）：按段落切、不在句子中間切斷。
/// 單一段落超過 [maxChars] 時，在標點（句號、問號、嘆號、換行）後硬切，
/// 盡量不拆句；實在沒有標點才照字數切，避免一次請求過長。
///
/// 回傳的段落相加等於原文去掉純空白的段落（不丟內容）。
List<String> segmentText(String text, {int maxChars = 20000}) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return const [];
  if (trimmed.length <= maxChars) return [trimmed];

  final paragraphs = trimmed.split(RegExp(r'\n\s*\n'));
  final segments = <String>[];
  final buffer = StringBuffer();

  void flush() {
    final value = buffer.toString().trim();
    if (value.isNotEmpty) segments.add(value);
    buffer.clear();
  }

  for (final paragraph in paragraphs) {
    final piece = paragraph.trim();
    if (piece.isEmpty) continue;
    if (piece.length > maxChars) {
      flush();
      segments.addAll(_hardSplit(piece, maxChars));
      continue;
    }
    if (buffer.length + piece.length + 1 > maxChars) flush();
    if (buffer.isNotEmpty) buffer.write('\n\n');
    buffer.write(piece);
  }
  flush();
  return segments;
}

/// 超長單段落：優先在標點後切，其次照字數硬切。
List<String> _hardSplit(String piece, int maxChars) {
  final result = <String>[];
  var start = 0;
  while (start < piece.length) {
    var end = (start + maxChars).clamp(0, piece.length);
    if (end < piece.length) {
      // 在 [start, end) 裡找最後一個句子邊界，往回收一點點以免切在句中。
      final window = piece.substring(start, end);
      final boundary = window.lastIndexOf(RegExp(r'[。！？!?\n]'));
      if (boundary > maxChars ~/ 2) end = start + boundary + 1;
    }
    final chunk = piece.substring(start, end).trim();
    if (chunk.isNotEmpty) result.add(chunk);
    start = end;
  }
  return result;
}
