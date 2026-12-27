import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/chapter_integrity_service.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/features/content_quality/book_quality_card.dart';

ChapterQualitySummary _item(int index, ContentQualityKind kind) =>
    ChapterQualitySummary(
      bookUrl: 'b',
      origin: 'o',
      chapterIndex: index,
      chapterUrl: 'u$index',
      contentHash: 'h$index',
      kind: kind,
      confidence: ContentQualityConfidence.high,
      reasons: const ['疑似串書'],
    );

void main() {
  testWidgets('顯示異常數與整本換源（兩章以上串書）', (tester) async {
    var opened = 0;
    var switched = 0;
    final overview = BookQualityOverview(
      totalChecked: 5,
      items: [
        _item(2, ContentQualityKind.wrongBook),
        _item(3, ContentQualityKind.wrongBook),
        _item(4, ContentQualityKind.antiTheft),
      ],
      updatedAt: DateTime(2026, 12, 23),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BookQualityCard(
            overview: overview,
            onOpen: () => opened += 1,
            onWholeBookSwitch: () => switched += 1,
          ),
        ),
      ),
    );
    expect(find.textContaining('發現 3 章正文異常'), findsOneWidget);
    expect(find.textContaining('串書／重複 2 章'), findsOneWidget);
    await tester.tap(find.text('整本換源'));
    await tester.tap(find.text('查看處理'));
    expect(switched, 1);
    expect(opened, 1);
  });

  testWidgets('只有一章時不顯示整本換源', (tester) async {
    final overview = BookQualityOverview(
      totalChecked: 2,
      items: [_item(1, ContentQualityKind.wrongBook)],
      updatedAt: DateTime(2026, 12, 23),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BookQualityCard(
            overview: overview,
            onOpen: () {},
            onWholeBookSwitch: () {},
          ),
        ),
      ),
    );
    expect(find.text('整本換源'), findsNothing);
  });

  testWidgets('有批次檢查回呼時顯示按鈕', (tester) async {
    var batch = 0;
    final overview = BookQualityOverview(
      totalChecked: 3,
      items: [_item(1, ContentQualityKind.antiTheft)],
      updatedAt: DateTime(2026, 12, 23),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BookQualityCard(
            overview: overview,
            onOpen: () {},
            onBatchCheck: () => batch += 1,
          ),
        ),
      ),
    );
    await tester.tap(find.text('批次檢查'));
    expect(batch, 1);
  });
}
