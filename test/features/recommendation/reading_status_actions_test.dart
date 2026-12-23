import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/recommendation_dao.dart';
import 'package:night_reader/core/di/injection.dart';
import 'package:night_reader/core/models/recommendation/reading_status.dart';
import 'package:night_reader/features/recommendation/reading_status_actions.dart';
import 'package:night_reader/shared/theme/app_style.dart';
import 'package:night_reader/shared/theme/custom_app_theme.dart';

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 80; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 20));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('找不到 $finder');
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late AppDatabase db;
  late RecommendationDao dao;

  setUp(() async {
    await getIt.reset();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = RecommendationDao(db);
    getIt.registerSingleton<RecommendationDao>(dao);
  });

  tearDown(() async {
    await db.close();
    await getIt.reset();
  });

  testWidgets('last chapter prompt asks once and stores manual choice', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppStyle.paper, Brightness.light),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => maybePromptFinished(
                context,
                recordName: '书甲',
                bookUrl: 'https://a.test/book/1',
                bookName: '书甲',
                chapterIndex: 9,
                chapterCount: 10,
              ),
              child: const Text('觸發'),
            ),
          ),
        ),
      ),
    );
    // 還沒按之前沒有狀態，也不會從進度推論。
    expect(await dao.getStatus('书甲'), isNull);

    await tester.tap(find.text('觸發'));
    await tester.pump();
    await _waitFor(tester, find.text('讀完了嗎？'));
    expect(find.text('標記看完'), findsOneWidget);
    expect(find.text('還在看'), findsOneWidget);
    expect(find.text('棄讀'), findsOneWidget);
    expect(await dao.getStatus('书甲'), isNotNull);
    expect((await dao.getStatus('书甲'))?.status, isNull);

    await tester.tap(find.text('標記看完'));
    await tester.pumpAndSettle();
    expect((await dao.getStatus('书甲'))?.status, BookReadingStatus.finished);

    // 已經有明確狀態就不再問。
    await tester.tap(find.text('觸發'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
    expect(find.text('讀完了嗎？'), findsNothing);
  });

  testWidgets('manual reading status sheet sets reading/finished/dropped', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppStyle.paper, Brightness.light),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showReadingStatusSheet(
                context,
                recordName: '书乙',
                bookName: '书乙',
              ),
              child: const Text('狀態'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('狀態'));
    await tester.pumpAndSettle();
    expect(find.text('閱讀狀態'), findsOneWidget);
    expect(find.text('在讀'), findsOneWidget);
    expect(find.text('已讀完'), findsOneWidget);
    expect(find.text('已棄讀'), findsOneWidget);
    await tester.tap(find.text('已棄讀'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    expect((await dao.getStatus('书乙'))?.status, BookReadingStatus.dropped);
  });
}
