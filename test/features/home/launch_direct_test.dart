// 開 App 資料就緒就直出書架（ADR 0023）：整個 App（記憶體資料庫）跑一次。
// 資料已經讀到、準備工作很快完成，就不長骨架、直接淡入；背景檢查更新等
// 進場播完才開始。

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/app_providers.dart';
import 'package:night_reader/features/bookshelf/bookshelf_page.dart';
import 'package:night_reader/features/bookshelf/bookshelf_provider.dart';
import 'package:night_reader/main.dart';
import 'package:night_reader/shared/widgets/skeleton/launch_entrance.dart';
import 'package:provider/provider.dart';

import '../../support/app_harness.dart';

void main() {
  testWidgets('data ready fades the shelf in directly and starts the shelf '
      'check only after the entrance', (tester) async {
    setUpPhone(tester);
    await tester.runAsync(() async {
      await setUpApp();
      await seedLibrary(withContent: false);
    });
    await tester.pumpWidget(
      MultiProvider(
        providers: AppProviders.providers,
        child: const NightReaderApp(),
      ),
    );

    LaunchEntranceMotion? entrance;
    BookshelfProvider? provider;
    var finished = false;
    var grewSkeleton = false;
    var checkedBeforeFinished = false;
    var checkedAfterFinished = false;
    void onChecking() {
      if (provider?.checkingShelf.value != true) return;
      if (entrance?.isFinished ?? false) {
        checkedAfterFinished = true;
      } else {
        checkedBeforeFinished = true;
      }
    }

    for (var i = 0; i < 300 && !finished; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 16));
      final shelf = find.byType(BookshelfPage).evaluate();
      if (shelf.isEmpty) continue;
      entrance ??= LaunchEntrance.maybeOf(shelf.first);
      if (provider == null) {
        final loaded = Provider.of<BookshelfProvider>(
          shelf.first,
          listen: false,
        );
        provider = loaded;
        loaded.checkingShelf.addListener(onChecking);
      }
      final motion = entrance;
      if (motion == null) continue;
      if (motion.skeleton.value > 0) grewSkeleton = true;
      if (motion.isFinished) finished = true;
    }
    addTearDown(() => provider?.checkingShelf.removeListener(onChecking));

    expect(entrance, isNotNull);
    expect(entrance!.isDirect, isTrue, reason: '資料就緒直接顯示，不長骨架');
    expect(grewSkeleton, isFalse, reason: '整段進場都沒有長骨架');
    expect(entrance.isFinished, isTrue, reason: '進場要播完');
    expect(find.text('夜雨聽書'), findsOneWidget, reason: '書架內容直接顯示');
    expect(checkedBeforeFinished, isFalse, reason: '進場中不檢查書架更新');

    for (var i = 0; i < 200 && !checkedAfterFinished; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(checkedAfterFinished, isTrue, reason: '進場播完才開始檢查更新');

    await tester.pumpWidget(const SizedBox.shrink());
    await settle(tester, const Duration(seconds: 3));
    await tester.pump(const Duration(minutes: 1));
  });
}
