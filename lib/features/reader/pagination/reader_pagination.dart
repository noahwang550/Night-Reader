import 'dart:math' as math;

/// 一行完整的視覺行（或一張插圖）在章節內的排版資料。
///
/// [top] / [bottom] 是章節內的垂直座標，[charStart] / [charEnd] 是章節
/// 顯示文字裡的字元區間（[charEnd] 不含）。插圖沒有字，兩者相同。
final class ReaderVisualLine {
  const ReaderVisualLine({
    required this.charStart,
    required this.charEnd,
    required this.top,
    required this.bottom,
    required this.lineIndex,
    required this.blockIndex,
    required this.blockLineIndex,
    required this.isTitle,
    required this.isIllustration,
  }) : assert(blockIndex >= 0),
       assert(lineIndex >= 0),
       assert(blockLineIndex >= 0);

  final int charStart;
  final int charEnd;
  final double top;
  final double bottom;
  final int lineIndex;
  final int blockIndex;
  final int blockLineIndex;
  final bool isTitle;
  final bool isIllustration;

  double get height => math.max(0.0, bottom - top);
}

/// 一頁在章節內的位置；對外仍以既有字元位移座標定位。
final class ReaderPageAnchor {
  const ReaderPageAnchor({
    required this.chapterIndex,
    required this.pageIndexInChapter,
    required this.globalPageIndex,
    required this.startCharOffset,
    required this.endCharOffset,
    required this.startLineIndex,
    required this.endLineIndex,
    required this.chapterStart,
    required this.startTop,
    required this.endBottom,
    required this.contentExtent,
  });

  final int chapterIndex;
  final int pageIndexInChapter;
  final int globalPageIndex;

  /// 本章顯示文字的字元區間，[endCharOffset] 不含。
  final int startCharOffset;
  final int endCharOffset;

  /// 視覺行索引，[endLineIndex] 不含。
  final int startLineIndex;
  final int endLineIndex;

  /// 是否為章節第一頁（一定是章節標題開頭）。
  final bool chapterStart;

  final double startTop;
  final double endBottom;

  /// 這一頁實際畫面的高度：從第一行頂端到最後一行底端。
  final double contentExtent;

  bool containsCharOffset(int offset) =>
      offset >= startCharOffset && offset < endCharOffset;

  bool containsLineIndex(int lineIndex) =>
      lineIndex >= startLineIndex && lineIndex < endLineIndex;
}

/// 一個章節依內容高度分頁後的結果。
final class ReaderChapterPagination {
  ReaderChapterPagination({
    required this.chapterIndex,
    required this.chapterLength,
    required this.chapterExtent,
    required this.firstGlobalPageIndex,
    required List<ReaderPageAnchor> pages,
  }) : pages = List<ReaderPageAnchor>.unmodifiable(pages);

  final int chapterIndex;
  final int chapterLength;
  final double chapterExtent;
  final int firstGlobalPageIndex;
  final List<ReaderPageAnchor> pages;

  int get pageCount => pages.length;

  ReaderPageAnchor? pageAtIndex(int index) {
    if (index < 0 || index >= pages.length) return null;
    return pages[index];
  }

  /// 找出包含 [charOffset] 的那一頁；超出範圍時夾到首／末頁。
  ReaderPageAnchor pageForCharOffset(int charOffset) {
    if (pages.isEmpty) {
      throw StateError('ReaderChapterPagination has no pages.');
    }
    final offset = charOffset.clamp(0, math.max(0, chapterLength)).toInt();
    for (final page in pages) {
      if (page.containsCharOffset(offset)) return page;
      if (page.startCharOffset > offset) return page;
    }
    final last = pages.last;
    if (last.endCharOffset > 0 && offset == last.endCharOffset) return last;
    return last;
  }

  /// 找出包含視覺行 [lineIndex] 的那一頁。
  ReaderPageAnchor pageForLine(int lineIndex) {
    if (pages.isEmpty) {
      throw StateError('ReaderChapterPagination has no pages.');
    }
    for (final page in pages) {
      if (page.containsLineIndex(lineIndex)) return page;
      if (page.startLineIndex > lineIndex) return page;
    }
    return pages.last;
  }
}

/// 把整章完整的視覺行包成頁。
///
/// 每頁從第一行的頂端開始算，只收「底端仍在 [contentHeight] 內」的完整
/// 行；絕不切開一行。行與行之間的段落／章節間距會保留在換頁前，換頁後
/// 不再重複空行。跨章不分頁。
final class ReaderPaginationPacker {
  const ReaderPaginationPacker._();

  static const double _fitEpsilon = 0.01;

  static ReaderChapterPagination paginate({
    required int chapterIndex,
    required int chapterLength,
    required List<ReaderVisualLine> lines,
    required double contentHeight,
    int firstGlobalPageIndex = 0,
  }) {
    if (!contentHeight.isFinite || contentHeight <= 0) {
      throw ArgumentError.value(
        contentHeight,
        'contentHeight',
        'must be finite and positive',
      );
    }
    final sorted = List<ReaderVisualLine>.of(lines)
      ..sort((a, b) => a.top.compareTo(b.top));
    if (sorted.isEmpty) {
      return ReaderChapterPagination(
        chapterIndex: chapterIndex,
        chapterLength: chapterLength,
        chapterExtent: 0,
        firstGlobalPageIndex: firstGlobalPageIndex,
        pages: <ReaderPageAnchor>[
          ReaderPageAnchor(
            chapterIndex: chapterIndex,
            pageIndexInChapter: 0,
            globalPageIndex: firstGlobalPageIndex,
            startCharOffset: 0,
            endCharOffset: 0,
            startLineIndex: 0,
            endLineIndex: 0,
            chapterStart: true,
            startTop: 0,
            endBottom: 0,
            contentExtent: 0,
          ),
        ],
      );
    }

    final pages = <ReaderPageAnchor>[];
    var first = 0;
    while (first < sorted.length) {
      final firstLine = sorted[first];
      var last = first;
      while (last + 1 < sorted.length) {
        final candidate = sorted[last + 1];
        if (candidate.bottom - firstLine.top <= contentHeight + _fitEpsilon) {
          last += 1;
        } else {
          break;
        }
      }
      final lastLine = sorted[last];
      final rawStart = firstLine.charStart.clamp(0, chapterLength).toInt();
      final rawEnd = lastLine.charEnd.clamp(0, chapterLength).toInt();
      final start = math.min(rawStart, chapterLength);
      final end = math.max(start, rawEnd);
      pages.add(
        ReaderPageAnchor(
          chapterIndex: chapterIndex,
          pageIndexInChapter: pages.length,
          globalPageIndex: firstGlobalPageIndex + pages.length,
          startCharOffset: start,
          endCharOffset: end,
          startLineIndex: firstLine.lineIndex,
          endLineIndex: lastLine.lineIndex + 1,
          chapterStart: pages.isEmpty,
          startTop: firstLine.top,
          endBottom: lastLine.bottom,
          contentExtent: math.max(0.0, lastLine.bottom - firstLine.top),
        ),
      );
      first = last + 1;
    }

    return ReaderChapterPagination(
      chapterIndex: chapterIndex,
      chapterLength: chapterLength,
      chapterExtent: sorted.last.bottom,
      firstGlobalPageIndex: firstGlobalPageIndex,
      pages: pages,
    );
  }
}
