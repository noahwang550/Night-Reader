import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_extract/find_state.dart';
import 'package:night_reader/core/ai_extract/title_normalizer.dart';
import 'package:night_reader/features/search/image_find/image_find_page.dart';

void main() {
  ExtractedTitle title(String t, {String confidence = 'certain'}) =>
      (title: t, author: '', confidence: confidence);

  Widget wrap(Widget child) => MaterialApp(home: child);

  testWidgets('starts at input, shows the extract button', (tester) async {
    await tester.pumpWidget(
      wrap(ImageFindPage(extract: (_) async => [title('诡秘之主')])),
    );
    expect(find.byType(ImageFindPage), findsOneWidget);
    expect(find.textContaining('貼上'), findsWidgets);
  });

  testWidgets(
    'extracting titles shows the confirm list with likely unchecked',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          ImageFindPage(
            initialText: '最近在看诡秘之主和宿命之环',
            extract: (_) async => [
              title('诡秘之主'),
              title('宿命之环', confidence: 'likely'),
            ],
          ),
        ),
      );
      // 點「辨識書名」。
      await tester.tap(find.textContaining('辨識'));
      await tester.pumpAndSettle();
      expect(find.text('诡秘之主'), findsWidgets);
      expect(find.text('宿命之环'), findsWidgets);
      // 狀態機：likely 預設不勾選。
      final state = FindState.confirming([
        title('诡秘之主'),
        title('宿命之环', confidence: 'likely'),
      ]);
      expect(state.selected, ['诡秘之主']);
    },
  );

  testWidgets('the extracted state alone drives progress and results', (
    tester,
  ) async {
    var state = FindState.confirming([title('诡秘之主'), title('三体')]).start();
    state = state.markDone('诡秘之主', added: true);
    expect(state.done, 1);
    state = state.markDone('三体', added: false);
    expect(state.phase, FindPhase.results);
    expect(state.added, ['诡秘之主']);
    expect(state.needsConfirm, ['三体']);
  });
}
