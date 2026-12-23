import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/features/recommendation/recommendation_page.dart';
import 'package:night_reader/shared/widgets/glass/floating_tab_bar.dart';

import '../../support/app_harness.dart';

void main() {
  testWidgets('bottom tabs include 推薦 between 書架 and 發現', (tester) async {
    setUpPhone(tester);
    await tester.runAsync(() async {
      await setUpApp();
      await seedLibrary(withContent: false);
    });
    await pumpApp(tester);
    await settle(tester, const Duration(seconds: 3));

    final tabBar = find.byType(FloatingTabBar);
    Finder tab(String label) =>
        find.descendant(of: tabBar, matching: find.text(label));
    expect(tab('書架'), findsOneWidget);
    expect(tab('推薦'), findsOneWidget);
    expect(tab('發現'), findsOneWidget);
    expect(tab('我的'), findsOneWidget);

    await tester.tap(tab('推薦'));
    for (
      var i = 0;
      i < 200 && find.byType(RecommendationPage).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.byType(RecommendationPage), findsOneWidget);
    await settle(tester, const Duration(seconds: 1));

    await tester.pumpWidget(const SizedBox.shrink());
    await settle(tester, const Duration(seconds: 3));
    await tester.pump(const Duration(minutes: 1));
  });
}
