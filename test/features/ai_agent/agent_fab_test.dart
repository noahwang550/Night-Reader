import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/features/ai_agent/agent_fab.dart';

void main() {
  testWidgets('the fab is shown by default and calls open on tap', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          floatingActionButton: AgentFab(onOpen: () => opened++),
          body: const SizedBox.shrink(),
        ),
      ),
    );
    expect(find.byTooltip('AI Agent'), findsOneWidget);
    await tester.tap(find.byTooltip('AI Agent'));
    expect(opened, 1);
  });

  testWidgets('reader pages hide the fab', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          floatingActionButton: const AgentFab(onOpen: null, show: false),
          body: const SizedBox.shrink(),
        ),
      ),
    );
    expect(find.byTooltip('AI Agent'), findsNothing);
  });

  testWidgets('the fab has the fixed 56 logical size', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          floatingActionButton: AgentFab(onOpen: () {}),
          body: const SizedBox.shrink(),
        ),
      ),
    );
    final size = tester.getSize(find.byType(AgentFab));
    expect(size.width, 56);
    expect(size.height, 56);
  });
}
