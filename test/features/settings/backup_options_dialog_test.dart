import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/backup/backup_format.dart';
import 'package:night_reader/features/settings/backup_options_dialog.dart';
import 'package:night_reader/shared/theme/app_style.dart';
import 'package:night_reader/shared/theme/custom_app_theme.dart';
import 'package:night_reader/shared/widgets/lists/grouped_row.dart';

void main() {
  Future<Future<BackupOptions?>?> open(WidgetTester tester) async {
    Future<BackupOptions?>? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppStyle.paper, Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => result = confirmBackup(context),
              child: const Text('開'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('開'));
    await tester.pumpAndSettle();
    return result;
  }

  bool switchOn(WidgetTester tester) =>
      tester.widget<GroupedSwitchRow>(find.byType(GroupedSwitchRow)).value;

  testWidgets('預設包含登入資料與 AI 金鑰，直接建立就帶著', (tester) async {
    final result = await open(tester);
    expect(find.textContaining('Cookie'), findsOneWidget);
    expect(find.text('包含登入資料與 AI 金鑰'), findsOneWidget);
    expect(switchOn(tester), isTrue);
    await tester.tap(find.text('建立備份'));
    await tester.pumpAndSettle();
    expect((await result!)!.includeSecrets, isTrue);
  });

  testWidgets('關掉開關後建立備份不帶登入資料與 AI 金鑰', (tester) async {
    final result = await open(tester);
    await tester.tap(find.text('包含登入資料與 AI 金鑰'));
    await tester.pumpAndSettle();
    expect(switchOn(tester), isFalse);
    await tester.tap(find.text('建立備份'));
    await tester.pumpAndSettle();
    expect((await result!)!.includeSecrets, isFalse);
  });

  testWidgets('取消就不建立備份', (tester) async {
    final result = await open(tester);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(await result!, isNull);
  });
}
