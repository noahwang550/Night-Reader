import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/recommendation/recommendation_settings.dart';
import 'package:night_reader/features/recommendation/widgets/recommendation_ai_rerank_tile.dart';
import 'package:night_reader/shared/theme/app_style.dart';
import 'package:night_reader/shared/theme/custom_app_theme.dart';
import 'package:night_reader/shared/widgets/lists/grouped_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'AI rerank tile is off by default and requires explicit consent',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final settings = RecommendationSettings(
        await SharedPreferences.getInstance(),
      );
      expect(await settings.aiRerankEnabled(), isFalse);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(AppStyle.paper, Brightness.light),
          home: Scaffold(
            body: GroupedListView(
              ready: true,
              children: [
                GroupedSection(
                  children: [RecommendationAiRerankTile(settings: settings)],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('推薦 AI 重排'), findsOneWidget);

      // 開啟時先跳同意，取消不會打開。
      await tester.tap(find.text('推薦 AI 重排'));
      await tester.pumpAndSettle();
      expect(find.text('開啟 AI 重排？'), findsOneWidget);
      expect(find.textContaining('不會送完整閱讀歷史'), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(await settings.aiRerankEnabled(), isFalse);

      await tester.tap(find.text('推薦 AI 重排'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('同意並開啟'));
      await tester.pumpAndSettle();
      expect(await settings.aiRerankEnabled(), isTrue);

      await tester.tap(find.text('推薦 AI 重排'));
      await tester.pumpAndSettle();
      expect(await settings.aiRerankEnabled(), isFalse);
    },
  );
}
