import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/source_quality_health.dart';
import 'package:night_reader/features/content_quality/source_health_card.dart';

void main() {
  testWidgets('顯示書源名稱、串書與驗證次數、降級提示與換源按鈕', (tester) async {
    var switched = 0;
    final health = SourceQualityHealth(
      mismatchCount: 2,
      verifiedCount: 3,
      sourceMismatchCount: 5,
      sourceVerifiedCount: 8,
      state: SourceQualityState.degraded,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SourceHealthCard(
            health: health,
            sourceName: '好書源',
            onSwitchSource: () => switched += 1,
          ),
        ),
      ),
    );
    expect(find.textContaining('目前書源：好書源'), findsOneWidget);
    expect(find.textContaining('確認串書 2 次・驗證正常 3 次'), findsOneWidget);
    expect(find.textContaining('書源品質降級，建議換源'), findsOneWidget);
    expect(find.textContaining('整個書源累計串書 5 次'), findsOneWidget);
    await tester.tap(find.text('換源'));
    expect(switched, 1);
  });

  testWidgets('隔離中顯示期限', (tester) async {
    final until = DateTime(2026, 12, 29, 8, 5);
    final health = SourceQualityHealth(
      mismatchCount: 2,
      verifiedCount: 0,
      sourceMismatchCount: 2,
      sourceVerifiedCount: 0,
      state: SourceQualityState.quarantined,
      quarantinedUntil: until,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SourceHealthCard(health: health, sourceName: '舊書源'),
        ),
      ),
    );
    expect(find.textContaining('書源已暫時隔離（至 12-29 08:05）'), findsOneWidget);
    expect(find.text('換源'), findsNothing);
  });
}
