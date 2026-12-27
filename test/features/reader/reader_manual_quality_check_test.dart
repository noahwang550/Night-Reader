import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/database/dao/content_quality_dao.dart';
import 'package:night_reader/core/database/dao/reader_chapter_content_dao.dart';
import 'package:night_reader/core/di/injection.dart';
import 'package:night_reader/features/reader/text_view/reader_text_view.dart';

import '../../support/app_harness.dart';
import '../../support/navigation_budget.dart';

void main() {
  testWidgets('「更多」的檢查本章正文會重檢舊快取、顯示結果與缺快照提示', (tester) async {
    setUpPhone(tester);
    await tester.runAsync(() async {
      await setUpApp();
      await seedLibrary();
    });
    await pumpApp(tester);
    await openReader(tester);
    await rest(tester);

    final runtime = tester
        .widget<ReaderTextView>(find.byType(ReaderTextView))
        .runtime;
    final index = runtime.state.visibleLocation.chapterIndex;
    for (
      var i = 0;
      i < 100 && runtime.repository.qualityFor(index) == null;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(runtime.repository.qualityFor(index), isNotNull);
    await tester.runAsync(() => runtime.repository.waitForQualityChecks());
    // 清掉開書背景檢查留下的品質紀錄與版本，讓手動檢查從舊快取正文重判。
    await tester.runAsync(
      () => getIt<ContentQualityDao>().deleteQualityByBook(kOrigin, kBookUrl),
    );

    // 模擬舊快取章節：畫面上仍是舊正文，資料庫裡的正文已混入零寬字元。
    // 手動檢查要重新判定並保留原文版本。
    final noisy = chapterText(index)
        .replaceAll('，', '\u200B，')
        .replaceAll('。', '\u200B。');
    final chapter = runtime.chapterAt(index)!;
    final beforeLocation = runtime.state.visibleLocation;
    await tester.runAsync(
      () => getIt<ReaderChapterContentDao>().saveContent(
        contentKey: ReaderChapterContentDao.contentKey(
          origin: kOrigin,
          bookUrl: kBookUrl,
          chapterUrl: chapter.url,
        ),
        origin: kOrigin,
        bookUrl: kBookUrl,
        chapterUrl: chapter.url,
        chapterIndex: index,
        content: noisy,
        updatedAt: 999,
      ),
    );

    await showReaderMenu(tester);
    final more = find.byTooltip('更多');
    await tester.tap(
      more.evaluate().isNotEmpty ? more.last : find.bySemanticsLabel('更多').last,
    );
    await settle(tester, const Duration(milliseconds: 600));
    expect(find.text('檢查本章正文'), findsOneWidget);
    expect(find.text('重新取得本章'), findsOneWidget);
    expect(find.text('換源'), findsOneWidget);

    await tester.tap(find.text('檢查本章正文'));
    final notice = find.textContaining('檢查完成：本章正文異常');
    for (var i = 0; i < 200 && notice.evaluate().isEmpty; i++) {
      await settle(tester, const Duration(milliseconds: 100));
    }
    expect(notice, findsOneWidget);
    expect(find.textContaining('缺少原始頁面快照'), findsWidgets);
    expect(find.textContaining('本章正文可能異常'), findsOneWidget);
    expect(
      runtime.state.visibleLocation.chapterIndex,
      beforeLocation.chapterIndex,
    );
    expect(runtime.state.visibleLocation.charOffset, beforeLocation.charOffset);

    // 原文版本保留，顯示正文沒有被自動覆寫。
    final versions = await tester.runAsync(
      () => getIt<ContentQualityDao>().getContentVersions(
        origin: kOrigin,
        bookUrl: kBookUrl,
        chapterIndex: index,
      ),
    );
    expect(
      versions!.where((version) => version.role == 'original').single.content,
      noisy,
    );

    // 缺原始頁面快照時，處理面板提供重新抓取與換源。
    await settle(tester, const Duration(milliseconds: 600));
    await tester.tap(find.text('處理').first);
    await settle(tester, const Duration(milliseconds: 600));
    expect(find.text('正文修復'), findsOneWidget);
    expect(find.text('重新抓取'), findsWidgets);
    expect(find.text('換源取得本章'), findsOneWidget);
    expect(find.textContaining('沒有原始頁面快照，重新抓取或換源時可補存'), findsOneWidget);
    await tearDownApp(tester);
  });
}
