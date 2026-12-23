import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/features/reader/chapter/reader_illustration.dart';
import 'package:night_reader/features/reader/layout/reader_layout_spec.dart';
import 'package:night_reader/features/reader/pagination/chapter_pagination_builder.dart';
import 'package:night_reader/features/reader/pagination/reader_pagination.dart';
import 'package:night_reader/features/reader/text_view/core/text_view_types.dart';

ReaderVisualLine _line({
  required int index,
  required double top,
  required double bottom,
  required int charStart,
  required int charEnd,
  bool isTitle = false,
  bool isIllustration = false,
}) {
  return ReaderVisualLine(
    charStart: charStart,
    charEnd: charEnd,
    top: top,
    bottom: bottom,
    blockIndex: index,
    blockLineIndex: 0,
    lineIndex: index,
    isTitle: isTitle,
    isIllustration: isIllustration,
  );
}

ReaderLayoutStyle _style({double fontSize = 10, double lineHeight = 2}) {
  return ReaderLayoutStyle(
    fontSize: fontSize,
    lineHeight: lineHeight,
    letterSpacing: 0,
    paragraphSpacing: 1,
    chapterSpacing: 2,
    paddingTop: 0,
    paddingBottom: 0,
    paddingLeft: 0,
    paddingRight: 0,
    titleFontSize: fontSize,
    titleSpacing: 1,
  );
}

ReaderLayoutSpec _spec({
  double fontSize = 10,
  double lineHeight = 2,
  double contentHeight = 100,
  double contentWidth = 300,
}) {
  return ReaderLayoutSpec(
    viewportSize: Size(contentWidth, contentHeight),
    contentWidth: contentWidth,
    contentHeight: contentHeight,
    style: _style(fontSize: fontSize, lineHeight: lineHeight),
  );
}

ChapterBlock _textBlock({
  required int index,
  required int charStart,
  required int charEnd,
  List<int> breaks = const <int>[],
  bool isTitle = false,
  bool isContinuation = false,
  int paragraph = 0,
}) {
  return ChapterBlock(
    key: BlockKey(chapterIndex: 0, blockIndex: index),
    text: 'a' * (charEnd - charStart),
    charRange: ChapterTextRange(charStart, charEnd),
    sourceParagraphIndex: paragraph,
    isTitle: isTitle,
    isContinuation: isContinuation,
    visualLineBreakOffsets: breaks,
  );
}

ChapterBlock _illustrationBlock({required int index, required int charOffset}) {
  return ChapterBlock(
    key: BlockKey(chapterIndex: 0, blockIndex: index),
    text: '',
    charRange: ChapterTextRange(charOffset, charOffset),
    sourceParagraphIndex: 99 + index,
    illustration: ReaderIllustration(
      offset: charOffset,
      src: 'img.png',
      path: 'img.png',
      pixelWidth: 100,
      pixelHeight: 100,
    ),
  );
}

void main() {
  group('ReaderPaginationPacker', () {
    test('整條視覺行不會被切開，頁界精確照內容高度', () {
      final lines = [
        for (var i = 0; i < 7; i++)
          _line(
            index: i,
            top: i * 20.0,
            bottom: i * 20.0 + 20.0,
            charStart: i * 10,
            charEnd: i * 10 + 10,
          ),
      ];
      final pagination = ReaderPaginationPacker.paginate(
        chapterIndex: 0,
        chapterLength: 70,
        lines: lines,
        contentHeight: 60,
        firstGlobalPageIndex: 12,
      );

      expect(pagination.pageCount, 3);
      final first = pagination.pageAtIndex(0)!;
      expect(first.pageIndexInChapter, 0);
      expect(first.globalPageIndex, 12);
      expect(first.chapterStart, isTrue);
      expect(first.startLineIndex, 0);
      expect(first.endLineIndex, 3);
      expect(first.startCharOffset, 0);
      expect(first.endCharOffset, 30);
      expect(first.contentExtent, 60);

      final second = pagination.pageAtIndex(1)!;
      expect(second.globalPageIndex, 13);
      expect(second.chapterStart, isFalse);
      expect(second.startLineIndex, 3);
      expect(second.endLineIndex, 6);
      expect(second.startCharOffset, 30);
      expect(second.endCharOffset, 60);
      expect(second.contentExtent, 60);
      expect(second.startCharOffset, greaterThanOrEqualTo(first.endCharOffset));

      final third = pagination.pageAtIndex(2)!;
      expect(third.startLineIndex, 6);
      expect(third.endLineIndex, 7);
      expect(third.startCharOffset, 60);
      expect(third.endCharOffset, 70);
      expect(third.contentExtent, 20);
    });

    test('剛好塞滿內容高度仍算同一頁，超過一行就換頁', () {
      final lines = [
        _line(index: 0, top: 0, bottom: 50, charStart: 0, charEnd: 5),
        _line(index: 1, top: 50, bottom: 100, charStart: 5, charEnd: 10),
        _line(index: 2, top: 100, bottom: 120, charStart: 10, charEnd: 15),
      ];
      final pagination = ReaderPaginationPacker.paginate(
        chapterIndex: 0,
        chapterLength: 15,
        lines: lines,
        contentHeight: 100,
      );
      expect(pagination.pageCount, 2);
      expect(pagination.pageAtIndex(0)!.endLineIndex, 2);
      expect(pagination.pageAtIndex(1)!.startLineIndex, 2);
      expect(pagination.pageAtIndex(1)!.endLineIndex, 3);
    });

    test('高於一頁的插圖或行仍單獨成頁且不拆行', () {
      final lines = [
        _line(
          index: 0,
          top: 0,
          bottom: 160,
          charStart: 0,
          charEnd: 0,
          isIllustration: true,
        ),
        _line(index: 1, top: 160, bottom: 180, charStart: 0, charEnd: 4),
      ];
      final pagination = ReaderPaginationPacker.paginate(
        chapterIndex: 0,
        chapterLength: 4,
        lines: lines,
        contentHeight: 100,
      );
      expect(pagination.pageCount, 2);
      expect(pagination.pageAtIndex(0)!.startLineIndex, 0);
      expect(pagination.pageAtIndex(0)!.endLineIndex, 1);
      expect(pagination.pageAtIndex(0)!.contentExtent, 160);
      expect(pagination.pageAtIndex(1)!.startLineIndex, 1);
    });

    test('頁與字元偏移互相換算，章節開頭在第 0 頁', () {
      final lines = [
        for (var i = 0; i < 6; i++)
          _line(
            index: i,
            top: i * 20.0,
            bottom: (i + 1) * 20.0,
            charStart: i * 6,
            charEnd: i * 6 + 5,
          ),
      ];
      final pagination = ReaderPaginationPacker.paginate(
        chapterIndex: 3,
        chapterLength: 36,
        lines: lines,
        contentHeight: 60,
      );
      expect(pagination.pageCount, 2);
      final p0 = pagination.pageForCharOffset(0);
      expect(p0.pageIndexInChapter, 0);
      expect(p0.chapterIndex, 3);
      expect(p0.chapterStart, isTrue);
      for (final line in lines) {
        for (var offset = line.charStart; offset < line.charEnd; offset++) {
          final page = pagination.pageForCharOffset(offset);
          expect(
            page.containsCharOffset(offset),
            isTrue,
            reason: 'offset $offset should fall in its page',
          );
          expect(
            page.containsLineIndex(line.lineIndex),
            isTrue,
            reason: 'offset $offset should map to line ${line.lineIndex}',
          );
          expect(
            page.pageIndexInChapter,
            page.startCharOffset <= offset ? page.pageIndexInChapter : -1,
          );
        }
      }
      expect(pagination.pageForCharOffset(36).pageIndexInChapter, 1);
      expect(pagination.pageForLine(4).pageIndexInChapter, 1);
      expect(pagination.pageForLine(99).pageIndexInChapter, 1);
    });

    test('翻頁錨點攜帶章節、章內頁碼、全域頁碼、字元與行範圍、章首旗標', () {
      final lines = [
        _line(index: 0, top: 0, bottom: 40, charStart: 0, charEnd: 10),
        _line(index: 1, top: 40, bottom: 80, charStart: 10, charEnd: 20),
      ];
      final pagination = ReaderPaginationPacker.paginate(
        chapterIndex: 7,
        chapterLength: 20,
        lines: lines,
        contentHeight: 40,
        firstGlobalPageIndex: 40,
      );
      expect(pagination.pageCount, 2);
      final second = pagination.pageAtIndex(1)!;
      expect(second.chapterIndex, 7);
      expect(second.pageIndexInChapter, 1);
      expect(second.globalPageIndex, 41);
      expect(second.startCharOffset, 10);
      expect(second.endCharOffset, 20);
      expect(second.startLineIndex, 1);
      expect(second.endLineIndex, 2);
      expect(second.chapterStart, isFalse);
    });
  });

  group('buildChapterPagination', () {
    test('標題在第一頁最前面，插圖與段落間距照量測高度，不拆行', () {
      final spec = _spec();
      final style = spec.style;
      final lineExtent = style.fontSize * style.effectiveLineHeight; // 20
      const chapterLength = 43;
      final blocks = ChapterBlocks(
        chapterIndex: 0,
        title: '第一章',
        displayText: 'a' * 3 + 'b' * 20 + 'c' * 20,
        contentHash: 'hash-1',
        blocks: [
          _textBlock(
            index: 0,
            charStart: 0,
            charEnd: 3,
            isTitle: true,
            paragraph: 0,
          ),
          _textBlock(
            index: 1,
            charStart: 3,
            charEnd: 23,
            breaks: const [10],
            paragraph: 1,
          ),
          _illustrationBlock(index: 2, charOffset: 23),
          _textBlock(
            index: 3,
            charStart: 23,
            charEnd: 43,
            breaks: const [10],
            paragraph: 2,
          ),
        ],
      );
      final metrics = <BlockKey, BlockMetrics>{
        const BlockKey(chapterIndex: 0, blockIndex: 0): BlockMetrics(
          height: lineExtent + lineExtent * style.titleSpacing,
          lineCount: 1,
        ),
        const BlockKey(chapterIndex: 0, blockIndex: 1): BlockMetrics(
          height: lineExtent * 2 + lineExtent * style.paragraphSpacing,
          lineCount: 2,
        ),
        const BlockKey(chapterIndex: 0, blockIndex: 2): BlockMetrics(
          height: 80,
          lineCount: 0,
        ),
        const BlockKey(chapterIndex: 0, blockIndex: 3): BlockMetrics(
          height: lineExtent * 2 + lineExtent * style.chapterSpacing,
          lineCount: 2,
        ),
      };

      final lines = buildChapterVisualLines(
        blocks: blocks,
        metrics: metrics,
        spec: spec,
      );
      expect(lines, isNotNull);
      expect(lines!.length, 6);
      expect(lines.first.isTitle, isTrue);
      expect(lines.first.charStart, 0);
      expect(lines.first.charEnd, 3);
      expect(lines.first.top, 0);
      expect(lines.last.bottom, lessThanOrEqualTo(260));
      expect(lines.where((line) => line.isIllustration).length, 1);

      final pagination = buildChapterPagination(
        blocks: blocks,
        metrics: metrics,
        spec: spec,
        firstGlobalPageIndex: 0,
      );
      expect(pagination, isNotNull);
      expect(pagination!.chapterLength, chapterLength);
      expect(pagination.pageCount, greaterThanOrEqualTo(3));
      final first = pagination.pageAtIndex(0)!;
      expect(first.chapterStart, isTrue);
      expect(first.startLineIndex, 0);
      expect(first.startCharOffset, 0);
      expect(first.contentExtent, lessThanOrEqualTo(spec.contentHeight));

      // Every page boundary is a whole visual line boundary, never inside.
      final lineStarts = {for (final line in lines) line.top};
      final lineEnds = {for (final line in lines) line.bottom};
      for (final page in pagination.pages) {
        expect(
          page.contentExtent,
          lessThanOrEqualTo(spec.contentHeight + 0.01),
        );
        final startLine = lines.firstWhere(
          (line) => line.lineIndex == page.startLineIndex,
        );
        final endLine = lines.lastWhere(
          (line) => line.lineIndex == page.endLineIndex - 1,
        );
        expect(page.startCharOffset, startLine.charStart);
        expect(page.endCharOffset, endLine.charEnd);
        expect(lineStarts, contains(startLine.top));
        expect(lineEnds, contains(endLine.bottom));
      }
      // Illustration occupies exactly its measured extent and is not split.
      final illustrationLine = lines.firstWhere((line) => line.isIllustration);
      final illustrationPage = pagination.pageForLine(
        illustrationLine.lineIndex,
      );
      expect(
        illustrationPage.startLineIndex,
        lessThanOrEqualTo(illustrationLine.lineIndex),
      );
      expect(
        illustrationPage.endLineIndex,
        greaterThan(illustrationLine.lineIndex),
      );
    });

    test('字級變大或螢幕轉向改變可用高度時重算，舊字偏移仍對到所在頁', () {
      final blocks = ChapterBlocks(
        chapterIndex: 0,
        title: '第一章',
        displayText: 'a' * 60,
        contentHash: 'hash-2',
        blocks: [
          _textBlock(
            index: 0,
            charStart: 0,
            charEnd: 60,
            breaks: const [12, 24, 36, 48],
            paragraph: 0,
          ),
        ],
      );
      final smallSpec = _spec(fontSize: 10, lineHeight: 2, contentHeight: 80);
      final smallMetrics = {
        const BlockKey(chapterIndex: 0, blockIndex: 0): const BlockMetrics(
          height: 240,
          lineCount: 5,
        ),
      };
      final bigSpec = _spec(fontSize: 16, lineHeight: 2, contentHeight: 80);
      final bigMetrics = {
        const BlockKey(chapterIndex: 0, blockIndex: 0): const BlockMetrics(
          height: 384,
          lineCount: 5,
        ),
      };
      final before = buildChapterPagination(
        blocks: blocks,
        metrics: smallMetrics,
        spec: smallSpec,
      )!;
      final afterFont = buildChapterPagination(
        blocks: blocks,
        metrics: bigMetrics,
        spec: bigSpec,
      )!;
      final rotated = buildChapterPagination(
        blocks: blocks,
        metrics: smallMetrics,
        spec: _spec(
          fontSize: 10,
          lineHeight: 2,
          contentHeight: 120,
          contentWidth: 200,
        ),
      )!;

      expect(before.pageCount, lessThan(afterFont.pageCount));
      expect(rotated.pageCount, lessThan(before.pageCount));
      const currentCharOffset = 26;
      expect(
        before
            .pageForCharOffset(currentCharOffset)
            .containsCharOffset(currentCharOffset),
        isTrue,
      );
      expect(
        afterFont
            .pageForCharOffset(currentCharOffset)
            .containsCharOffset(currentCharOffset),
        isTrue,
      );
      expect(
        rotated
            .pageForCharOffset(currentCharOffset)
            .containsCharOffset(currentCharOffset),
        isTrue,
      );
    });

    test('缺少量測資料時不產生半套分頁', () {
      final spec = _spec();
      final blocks = ChapterBlocks(
        chapterIndex: 0,
        title: '第一章',
        displayText: 'abcd',
        contentHash: 'hash-3',
        blocks: [_textBlock(index: 0, charStart: 0, charEnd: 4)],
      );
      expect(
        buildChapterPagination(
          blocks: blocks,
          metrics: const <BlockKey, BlockMetrics>{},
          spec: spec,
        ),
        isNull,
      );
    });
  });
}
