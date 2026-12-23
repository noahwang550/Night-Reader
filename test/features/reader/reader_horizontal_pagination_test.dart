import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/constant/prefer_key.dart';
import 'package:night_reader/features/reader/features/menu/reader_tap_action.dart';
import 'package:night_reader/features/reader/session/reader_location.dart';
import 'package:night_reader/features/reader/text_view/reader_text_view.dart';

import '../../support/app_harness.dart';
import '../../support/navigation_budget.dart';

// 左右翻頁：預設閱讀模式；點擊、橫向滑動與進度/書籤都按整頁換算，章末
// 下一頁是下一章第 0 頁（章名）。
void main() {
  // 左欄上一頁、中欄喚起選單、右欄下一頁。
  final pagingGrid = [
    for (var row = 0; row < 3; row++) ...[
      ReaderTapAction.prevPage.code,
      ReaderTapAction.menu.code,
      ReaderTapAction.nextPage.code,
    ],
  ].join(',');

  Future<({ScrollPosition Function() position, ReaderTextView reader})> open(
    WidgetTester tester, [
    Map<String, Object> prefs = const <String, Object>{},
  ]) async {
    setUpPhone(tester);
    await tester.runAsync(() async {
      await setUpApp(
        prefs: {PreferKey.readerClickActions: pagingGrid, ...prefs},
      );
      await seedLibrary();
    });
    await pumpApp(tester);
    await openReader(tester);
    await rest(tester);
    return (
      position: () =>
          tester.state<ScrollableState>(find.byType(Scrollable).first).position,
      reader: tester.widget<ReaderTextView>(find.byType(ReaderTextView)),
    );
  }

  Future<void> tapNext(WidgetTester tester) async {
    await tester.tapAt(const Offset(340, 420));
    await tester.pump(const Duration(milliseconds: 20));
    await rest(tester);
  }

  Future<void> tapPrev(WidgetTester tester) async {
    await tester.tapAt(const Offset(50, 420));
    await tester.pump(const Duration(milliseconds: 20));
    await rest(tester);
  }

  testWidgets('預設左右翻頁：點擊與橫向滑動一次翻一整頁', (tester) async {
    final (:position, :reader) = await open(tester);
    final runtime = reader.runtime;
    final start = position().pixels;
    final startLocation =
        runtime.captureVisibleLocation() ?? runtime.state.visibleLocation;
    expect(startLocation.charOffset, 0);

    await tapNext(tester);
    final afterTap = position().pixels;
    final delta = afterTap - start;
    expect(delta, greaterThan(0));
    expect(delta, lessThanOrEqualTo(position().viewportDimension));
    final page1Location =
        runtime.captureVisibleLocation() ?? runtime.state.visibleLocation;
    expect(page1Location.chapterIndex, startLocation.chapterIndex);
    expect(page1Location.charOffset, greaterThan(0));

    await tester.fling(
      find.byType(ReaderTextView),
      const Offset(-260, 0),
      1200,
    );
    await tester.pump(const Duration(milliseconds: 20));
    await rest(tester);
    final afterSwipeLeft = position().pixels;
    expect(afterSwipeLeft, greaterThan(afterTap));
    expect(
      afterSwipeLeft - afterTap,
      lessThanOrEqualTo(position().viewportDimension),
    );

    await tester.fling(find.byType(ReaderTextView), const Offset(260, 0), 1200);
    await tester.pump(const Duration(milliseconds: 20));
    await rest(tester);
    expect(position().pixels, closeTo(afterTap, 0.5));

    await tester.tapAt(const Offset(50, 420));
    await tester.pump(const Duration(milliseconds: 20));
    await rest(tester);
    expect(position().pixels, closeTo(start, 0.5));

    await tearDownApp(tester);
  });

  testWidgets('章末翻下一頁進到下一章第 0 頁，上一頁回到前一章末頁', (tester) async {
    final (:position, :reader) = await open(tester);
    final runtime = reader.runtime;
    final openChapter = runtime.state.visibleLocation.chapterIndex;
    final openOffset = runtime.state.visibleLocation.charOffset;

    var enteredNextChapter = false;
    for (var i = 0; i < 40; i++) {
      await tapNext(tester);
      final location =
          runtime.captureVisibleLocation() ?? runtime.state.visibleLocation;
      if (location.chapterIndex != openChapter) {
        enteredNextChapter = true;
        expect(location.chapterIndex, openChapter + 1);
        expect(location.charOffset, 0);
        break;
      }
    }
    expect(enteredNextChapter, isTrue, reason: '翻了 40 頁還沒到下一章');
    final nextChapterStart = position().pixels;

    await tester.tapAt(const Offset(50, 420));
    await tester.pump(const Duration(milliseconds: 20));
    await rest(tester);
    final backLocation =
        runtime.captureVisibleLocation() ?? runtime.state.visibleLocation;
    expect(backLocation.chapterIndex, openChapter);
    expect(backLocation.charOffset, greaterThan(openOffset));
    expect(position().pixels, lessThan(nextChapterStart));

    await tearDownApp(tester);
  });

  testWidgets('章節進度條跳字元與跳章都落到對應頁', (tester) async {
    final opened = await open(tester);
    final position = opened.position;
    final reader = opened.reader;
    final runtime = reader.runtime;
    final openChapter = runtime.state.visibleLocation.chapterIndex;
    final startPixels = position().pixels;
    final targetOffset = (chapterText(openChapter).length * 0.65).round();

    var done = false;
    bool? jumped;
    unawaited(
      runtime
          .jumpToLocation(
            ReaderLocation(chapterIndex: openChapter, charOffset: targetOffset),
          )
          .then((value) {
            jumped = value;
            done = true;
          }),
    );
    for (var f = 0; f < 900 && !done; f++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(jumped, isTrue);
    await rest(tester);
    final after =
        runtime.captureVisibleLocation() ?? runtime.state.visibleLocation;
    expect(after.chapterIndex, openChapter);
    expect(after.charOffset, greaterThan(0));
    expect(position().pixels, isNot(closeTo(startPixels, 0.5)));

    done = false;
    bool? chapterJumped;
    unawaited(
      runtime.jumpToChapter(openChapter + 1).then((_) {
        chapterJumped = true;
        done = true;
      }),
    );
    for (var f = 0; f < 900 && !done; f++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(chapterJumped, isTrue);
    await rest(tester);
    expect(runtime.state.visibleLocation.chapterIndex, openChapter + 1);
    expect(runtime.state.visibleLocation.charOffset, 0);

    await tearDownApp(tester);
  });

  testWidgets('進度與書籤用字元位置：記下頁首再回到那個字元所在頁', (tester) async {
    final (:position, :reader) = await open(tester);
    final runtime = reader.runtime;

    await tapNext(tester);
    final savedOffset = position().pixels;
    final saved =
        runtime.captureVisibleLocation() ?? runtime.state.visibleLocation;
    expect(saved.charOffset, greaterThan(0));

    await tapNext(tester);
    expect(position().pixels, greaterThan(savedOffset));

    var done = false;
    bool? restored;
    unawaited(
      runtime.restoreFromLocation(saved).then((value) {
        restored = value;
        done = true;
      }),
    );
    for (var f = 0; f < 900 && !done; f++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(restored, isTrue);
    await rest(tester);
    final afterRestore =
        runtime.captureVisibleLocation() ?? runtime.state.visibleLocation;
    expect(afterRestore.chapterIndex, saved.chapterIndex);
    expect(afterRestore.charOffset, saved.charOffset);
    // 還原會把目標段落重新置中，捲動像素不是跨還原可比的座標；翻一頁再
    // 回來仍回到同一個頁首，代表頁與字元位置對得起。
    final restoredPixels = position().pixels;
    await tapNext(tester);
    expect(position().pixels, isNot(closeTo(restoredPixels, 0.5)));
    await tapPrev(tester);
    expect(position().pixels, closeTo(restoredPixels, 0.5));

    await tearDownApp(tester);
  });
}
