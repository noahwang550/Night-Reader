import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/features/reader/screen/reader_quality_banner.dart';

ChapterQualitySummary _summary({
  ContentQualityKind kind = ContentQualityKind.wrongBook,
  ContentQualityConfidence confidence = ContentQualityConfidence.high,
  bool repaired = false,
  bool hasOriginal = false,
  String? source,
}) => ChapterQualitySummary(
  bookUrl: 'b',
  origin: 'o',
  chapterIndex: 5,
  chapterUrl: 'u',
  contentHash: 'h',
  kind: kind,
  confidence: confidence,
  reasons: const ['與本書指紋幾乎沒有重疊'],
  repaired: repaired,
  displayedSourceName: source,
  hasOriginal: hasOriginal,
);

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('已自動修復的串書顯示來源與查看原始內容', (tester) async {
    var opened = false;
    var original = false;
    await tester.pumpWidget(
      _wrap(
        ReaderQualityBanner(
          summary: _summary(repaired: true, hasOriginal: true, source: '好書源'),
          onOpenRepair: () => opened = true,
          onViewOriginal: () => original = true,
        ),
      ),
    );
    expect(find.text('本章疑似串書，已從 好書源 書源取得'), findsOneWidget);
    await tester.tap(find.text('查看原始內容'));
    expect(original, isTrue);
    await tester.tap(find.text('處理'));
    expect(opened, isTrue);
  });

  testWidgets('未修復的串書給換源與重新抓取', (tester) async {
    var refetch = false;
    var alternative = false;
    await tester.pumpWidget(
      _wrap(
        ReaderQualityBanner(
          summary: _summary(),
          onOpenRepair: () {},
          onRefetch: () => refetch = true,
          onFetchAlternative: () => alternative = true,
        ),
      ),
    );
    expect(find.textContaining('本章疑似串書'), findsOneWidget);
    await tester.tap(find.text('換源取得本章'));
    await tester.tap(find.text('重新抓取'));
    expect(alternative, isTrue);
    expect(refetch, isTrue);
  });

  testWidgets('竄改/防盜章節顯示對應警告文案', (tester) async {
    await tester.pumpWidget(
      _wrap(
        ReaderQualityBanner(
          summary: _summary(
            kind: ContentQualityKind.antiTheft,
            confidence: ContentQualityConfidence.high,
          ),
          onOpenRepair: () {},
        ),
      ),
    );
    expect(find.textContaining('正文可能異常'), findsOneWidget);
  });

  testWidgets('正常章節不顯示', (tester) async {
    await tester.pumpWidget(
      _wrap(
        ReaderQualityBanner(
          summary: _summary(
            kind: ContentQualityKind.clean,
            confidence: ContentQualityConfidence.none,
          ),
          onOpenRepair: () {},
        ),
      ),
    );
    expect(find.textContaining('本章'), findsNothing);
  });

  testWidgets('背景跨書源確認後推回摘要，橫幅即時更新', (tester) async {
    final summary = ValueNotifier<ChapterQualitySummary?>(
      _summary(confidence: ContentQualityConfidence.medium),
    );
    addTearDown(summary.dispose);
    await tester.pumpWidget(
      _wrap(
        ValueListenableBuilder<ChapterQualitySummary?>(
          valueListenable: summary,
          builder: (context, value, _) => ReaderQualityBanner(
            summary: value,
            onOpenRepair: () {},
            onFetchAlternative: () {},
          ),
        ),
      ),
    );
    expect(find.textContaining('本章疑似串書'), findsOneWidget);
    expect(find.text('換源取得本章'), findsOneWidget);

    summary.value = _summary(repaired: true, hasOriginal: true, source: '好書源');
    await tester.pump();
    expect(find.text('本章疑似串書，已從 好書源 書源取得'), findsOneWidget);
  });
}
