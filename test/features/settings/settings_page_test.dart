import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/app_update/app_version.dart';
import 'package:night_reader/shared/theme/app_chrome.dart';
import 'package:night_reader/shared/widgets/lists/grouped_row.dart';

import '../../support/app_harness.dart';
import '../../support/navigation_budget.dart';

void main() {
  testWidgets('我的：九個入口都在、列高至少 44，AI 服務用 ✦ 圖示', (tester) async {
    setUpPhone(tester);
    await tester.runAsync(() async {
      await setUpApp();
      await AppVersion.current();
      await seedLibrary();
    });
    await pumpApp(tester);
    await rest(tester);
    await tester.tap(find.text('我的').first);
    await rest(tester);

    const labels = [
      '閱讀偏好',
      '外觀與主題',
      '朗讀與語音',
      '閱讀紀錄',
      '書源管理',
      'AI 服務',
      '備份與同步',
      '檢查更新',
      '關於夜讀',
    ];
    for (final label in labels) {
      expect(find.text(label), findsOneWidget, reason: label);
      final row = find.ancestor(
        of: find.text(label),
        matching: find.byType(GroupedRow),
      );
      expect(
        tester.getSize(row).height,
        greaterThanOrEqualTo(44),
        reason: label,
      );
    }

    final aiIcon = find.descendant(
      of: find.byType(GroupedIconTile),
      matching: find.byIcon(Icons.auto_awesome_outlined),
    );
    expect(aiIcon, findsOneWidget);
    final aiTile = tester.widget<GroupedIconTile>(
      find.ancestor(of: aiIcon, matching: find.byType(GroupedIconTile)),
    );
    expect(aiTile.tint, AppTint.aubergine);
    await tearDownApp(tester);
  });
}
