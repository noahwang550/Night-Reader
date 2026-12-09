import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/features/ai_agent/agent_page.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: child);

  testWidgets('shows the greeting and lets the reader type', (tester) async {
    await tester.pumpWidget(
      wrap(AgentPage(ask: (_, _) async => AiReply(content: '你好'))),
    );
    expect(find.byType(AgentPage), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('sending appends the question and the answer', (tester) async {
    await tester.pumpWidget(
      wrap(AgentPage(ask: (_, _) async => AiReply(content: '找到三本書'))),
    );
    await tester.enterText(find.byType(TextField), '幫我找書');
    await tester.tap(find.text('送出'));
    await tester.pumpAndSettle();
    expect(find.text('幫我找書'), findsWidgets);
    expect(find.text('找到三本書'), findsOneWidget);
  });

  testWidgets('model failure shows an error without breaking core pages', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        AgentPage(
          ask: (_, _) async {
            throw const AiServiceException('金鑰無效');
          },
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '找書');
    await tester.tap(find.text('送出'));
    await tester.pumpAndSettle();
    expect(find.textContaining('金鑰無效'), findsOneWidget);
    // 頁面還在，沒崩潰。
    expect(find.byType(AgentPage), findsOneWidget);
  });

  testWidgets(
    'a write tool call renders a confirmation card that is not yet executed',
    (tester) async {
      var executed = 0;
      await tester.pumpWidget(
        wrap(
          AgentPage(
            ask: (_, _) async => AiReply(
              content: '',
              toolCalls: [
                AiToolCall(
                  id: 'c1',
                  name: 'add_to_shelf',
                  arguments: '{"book":"b1"}',
                ),
              ],
            ),
            executor: (id) async {
              executed++;
              return true;
            },
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '加入書架');
      await tester.tap(find.text('送出'));
      await tester.pumpAndSettle();
      expect(find.textContaining('確認'), findsWidgets);
      expect(executed, 0, reason: '未按允許前不能執行');
      await tester.tap(find.text('允許'));
      await tester.pumpAndSettle();
      expect(executed, 1);
    },
  );
}
