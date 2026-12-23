import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/chapter_dao.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/features/reader/chapter/reader_chapter_repository.dart';
import 'package:night_reader/features/reader/features/settings/reader_reading_mode.dart';
import 'package:night_reader/features/reader/layout/reader_layout_spec.dart';
import 'package:night_reader/features/reader/layout/reader_style_preferences.dart';
import 'package:night_reader/features/reader/session/reader_location.dart';
import 'package:night_reader/features/reader/session/reader_progress_controller.dart';
import 'package:night_reader/features/reader/session/reader_runtime.dart';
import 'package:night_reader/features/reader/text_view/text/text_preprocessor.dart';
import 'package:night_reader/features/reader/text_view/reader_text_view.dart';
import 'package:night_reader/features/reader/viewport/reader_viewport_controller.dart';

class _BookDao extends Fake implements BookDao {
  @override
  Future<int?> updateProgress(
    String bookUrl,
    int chapterIndex,
    String chapterTitle,
    int pos, {
    double visualOffsetPx = 0.0,
    String? readerAnchorJson,
  }) async => null;
}

class _ChapterDao extends Fake implements ChapterDao {
  @override
  Future<int?> indexOfUrl(String bookUrl, String url) async => null;

  @override
  Future<List<BookChapter>> getByBook(String bookUrl) async => const [];

  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) => action();
}

class _SourceDao extends Fake implements BookSourceDao {}

const Size _viewport = Size(400, 800);
const ReaderStylePreferences _style = ReaderStylePreferences(
  fontSize: 18,
  lineHeight: 1.5,
  letterSpacing: 0,
  paragraphSpacing: 0.8,
  chapterSpacing: 2,
  paddingLeft: 16,
  paddingRight: 16,
  paddingTop: 4.5,
  paddingBottom: 4.5,
  textIndent: 2,
);

String _text(int index) => [
  for (var p = 0; p < (index == 1 ? 60 : 2); p++)
    '第 $index 章第 $p 段，夜深人靜時翻開書頁，字句在燈下慢慢展開，'
        '「你說呢？」他問。風從窗外吹進來，紙頁輕輕翻動。',
].join('\n');

BookChapter _chapter(int index) => BookChapter(
  url: 'chapter_$index',
  title: '第 $index 章',
  bookUrl: 'http://paged.test',
  index: index,
);

class _Harness {
  _Harness(this.tester, this.runtime, this.controller);
  final WidgetTester tester;
  final ReaderRuntime runtime;
  final ReaderViewportController controller;
}

Future<_Harness> _mount(
  WidgetTester tester, {
  required Future<String> Function(int index, BookChapter chapter) load,
}) async {
  tester.view.physicalSize = _viewport;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final book = Book(
    bookUrl: 'http://paged.test',
    name: '分頁量測',
    author: '作者',
    origin: 'local',
    originName: '本地',
  );
  final bookDao = _BookDao();
  final repository = ReaderChapterRepository(
    book: book,
    initialChapters: List<BookChapter>.generate(6, _chapter),
    contentLoader: load,
    bookDao: bookDao,
    chapterDao: _ChapterDao(),
    sourceDao: _SourceDao(),
  );
  final runtime = ReaderRuntime(
    book: book,
    repository: repository,
    progressController: ReaderProgressController(
      book: book,
      repository: repository,
      bookDao: bookDao,
    ),
    initialLayoutSpec: ReaderLayoutSpec.fromViewport(
      viewportSize: _viewport,
      style: ReaderLayoutStyle(
        fontSize: _style.fontSize,
        lineHeight: _style.lineHeight,
        letterSpacing: _style.letterSpacing,
        paragraphSpacing: _style.paragraphSpacing,
        paddingTop: _style.paddingTop,
        paddingBottom: _style.paddingBottom,
        paddingLeft: _style.paddingLeft,
        paddingRight: _style.paddingRight,
        textIndent: _style.textIndent,
      ),
    ),
    initialLocation: const ReaderLocation(chapterIndex: 1, charOffset: 0),
  );
  addTearDown(runtime.dispose);
  final controller = ReaderViewportController();
  await tester.pumpWidget(
    MaterialApp(
      home: ReaderTextView(
        runtime: runtime,
        backgroundColor: Colors.white,
        textColor: Colors.black,
        style: _style,
        readingMode: ReaderReadingMode.horizontal,
        viewportController: controller,
        enableDiskCache: false,
        preprocessor: const TextPreprocessor(useIsolate: false),
      ),
    ),
  );
  unawaited(runtime.openBook());
  for (var f = 0; f < 3000 && !runtime.state.hasStableWorld; f++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(runtime.state.hasStableWorld, isTrue, reason: '開書沒有排好');
  for (var f = 0; f < 300; f++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  return _Harness(tester, runtime, controller);
}

Future<bool> _drain(
  WidgetTester tester,
  Future<bool> command, {
  int maxFrames = 900,
}) async {
  var done = false;
  var result = false;
  unawaited(
    command.then((value) {
      result = value;
      done = true;
    }),
  );
  for (var f = 0; f < maxFrames && !done; f++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(done, isTrue, reason: 'paged command did not finish');
  return result;
}

Future<void> _reachChapter3(
  _Harness h,
  WidgetTester tester,
  ReaderRuntime runtime,
) async {
  for (var i = 0; i < 60; i++) {
    if (runtime.state.visibleLocation.chapterIndex == 3) return;
    expect(await _drain(tester, h.controller.moveToNextPage!()), isTrue);
  }
  expect(runtime.state.visibleLocation.chapterIndex, 3);
}

void main() {
  testWidgets('章末預取下一章；未就緒時顯示載入，完成後落到下一章第 0 頁', (tester) async {
    final gate = Completer<String>();
    var armGate = false;
    final loaded = <int>[];
    final h = await _mount(
      tester,
      load: (index, chapter) {
        loaded.add(index);
        if (index == 4 && armGate) return gate.future;
        return Future<String>.value(_text(index));
      },
    );
    final runtime = h.runtime;
    expect(loaded, isNot(contains(4)), reason: 'initial loaded=$loaded');
    armGate = true;
    await _reachChapter3(h, tester, runtime);
    for (var f = 0; f < 120; f++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(loaded, contains(4), reason: '接近章末應預取下一章');

    var done = false;
    var result = false;
    unawaited(
      h.controller.moveToNextPage!().then((value) {
        result = value;
        done = true;
      }),
    );
    for (var f = 0; f < 240; f++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find.byType(CircularProgressIndicator).evaluate().isNotEmpty) break;
    }
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    gate.complete(_text(4));
    for (var f = 0; f < 900 && !done; f++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(result, isTrue);
    expect(runtime.state.visibleLocation.chapterIndex, 4);
    expect(runtime.state.visibleLocation.charOffset, 0);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    expect(await _drain(tester, h.controller.moveToPrevPage!()), isTrue);
    expect(runtime.state.visibleLocation.chapterIndex, 3);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 16));
  });

  testWidgets('下一章取不到時顯示重試，重試後落到下一章第 0 頁', (tester) async {
    var allowChapter4 = false;
    var calls4 = 0;
    final h = await _mount(
      tester,
      load: (index, chapter) async {
        if (index == 4) calls4 += 1;
        if (index == 4 && !allowChapter4) {
          throw const ReaderContentUnavailableException('章節內容為空');
        }
        return _text(index);
      },
    );
    final runtime = h.runtime;
    await _reachChapter3(h, tester, runtime);

    await _drain(tester, h.controller.moveToNextPage!());
    expect(runtime.state.visibleLocation.chapterIndex, 3);
    expect(find.text('重試'), findsOneWidget);
    final beforeRetry = calls4;

    allowChapter4 = true;
    await tester.tap(find.text('重試'));
    for (var f = 0; f < 900; f++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (runtime.state.visibleLocation.chapterIndex == 4) break;
    }
    expect(calls4, greaterThan(beforeRetry));
    expect(runtime.state.visibleLocation.chapterIndex, 4);
    expect(runtime.state.visibleLocation.charOffset, 0);
    expect(find.text('重試'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 16));
  });
}
