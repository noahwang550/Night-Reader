import 'dart:math' as math;

import 'package:night_reader/features/reader/layout/reader_layout_spec.dart';
import 'package:night_reader/features/reader/text_view/core/text_view_types.dart';

import 'reader_pagination.dart';

/// 用目前的區塊與量測結果，把一章完整的視覺行切成頁。
///
/// 任何一個 block 還缺 [BlockMetrics] 時回傳 null，呼叫端要先把整章量測
/// 補齊，不能拿半章資料分頁。
ReaderChapterPagination? buildChapterPagination({
  required ChapterBlocks blocks,
  required Map<BlockKey, BlockMetrics> metrics,
  required ReaderLayoutSpec spec,
  int firstGlobalPageIndex = 0,
}) {
  final lines = buildChapterVisualLines(
    blocks: blocks,
    metrics: metrics,
    spec: spec,
  );
  if (lines == null) return null;
  return ReaderPaginationPacker.paginate(
    chapterIndex: blocks.chapterIndex,
    chapterLength: blocks.displayText.length,
    lines: lines,
    contentHeight: spec.contentHeight,
    firstGlobalPageIndex: firstGlobalPageIndex,
  );
}

/// 把一章的 block 攤成完整的視覺行；缺量測時回傳 null。
List<ReaderVisualLine>? buildChapterVisualLines({
  required ChapterBlocks blocks,
  required Map<BlockKey, BlockMetrics> metrics,
  required ReaderLayoutSpec spec,
}) {
  final lines = <ReaderVisualLine>[];
  var top = 0.0;
  var lineIndex = 0;
  final blockList = blocks.blocks;
  for (var i = 0; i < blockList.length; i++) {
    final block = blockList[i];
    final blockMetrics = metrics[block.key];
    if (blockMetrics == null) return null;
    final blockTop = top;
    final trailingSpacing = _trailingSpacingFor(blocks, block, spec);
    final ownHeight = math.max(0.0, blockMetrics.height - trailingSpacing);
    top += blockMetrics.height;

    if (block.isIllustration) {
      lines.add(
        ReaderVisualLine(
          charStart: block.charRange.start,
          charEnd: block.charRange.start,
          top: blockTop,
          bottom: blockTop + ownHeight,
          lineIndex: lineIndex++,
          blockIndex: block.blockIndex,
          blockLineIndex: 0,
          isTitle: false,
          isIllustration: true,
        ),
      );
      continue;
    }

    final breaks = block.visualLineBreakOffsets;
    final lineCount = math.max(
      1,
      math.max(blockMetrics.lineCount, breaks.length + 1),
    );
    final lineHeight = ownHeight / lineCount;
    final textLength = block.text.length;
    for (var line = 0; line < lineCount; line++) {
      final localStart = line == 0
          ? 0
          : (line - 1 < breaks.length
                ? breaks[line - 1].clamp(0, textLength)
                : textLength);
      final localEnd = line < breaks.length
          ? breaks[line].clamp(localStart, textLength)
          : textLength;
      final clampStart = localStart.clamp(0, block.charRange.length);
      final clampEnd = localEnd.clamp(clampStart, block.charRange.length);
      lines.add(
        ReaderVisualLine(
          charStart: block.charRange.start + clampStart,
          charEnd: block.charRange.start + clampEnd,
          top: blockTop + lineHeight * line,
          bottom: blockTop + lineHeight * (line + 1),
          lineIndex: lineIndex++,
          blockIndex: block.blockIndex,
          blockLineIndex: line,
          isTitle: block.isTitle,
          isIllustration: false,
        ),
      );
    }
  }
  return lines;
}

double _trailingSpacingFor(
  ChapterBlocks blocks,
  ChapterBlock block,
  ReaderLayoutSpec spec,
) {
  final nextIndex = block.blockIndex + 1;
  final isChapterEnd = nextIndex >= blocks.blocks.length;
  if (block.isIllustration) {
    return isChapterEnd
        ? readerBlockTrailingSpacing(
            spec.style,
            isTitle: false,
            isChapterEnd: true,
          )
        : 0.0;
  }
  if (!isChapterEnd) {
    final next = blocks.blocks[nextIndex];
    if (next.isContinuation &&
        next.sourceParagraphIndex == block.sourceParagraphIndex) {
      return 0.0;
    }
  }
  return readerBlockTrailingSpacing(
    spec.style,
    isTitle: block.isTitle,
    isChapterEnd: isChapterEnd,
  );
}
