import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/chapter_integrity_service.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/source/book_source_service.dart';
import 'package:night_reader/features/content_quality/book_batch_check_sheet.dart';

class _NoopSite extends BookSourceService {}

class _FakeIntegrity extends ChapterIntegrityService {
  _FakeIntegrity(this._handler, AppDatabase db)
    : super(
        dao: db.contentQualityDao,
        contentDao: db.readerChapterContentDao,
        sourceDao: db.bookSourceDao,
        service: _NoopSite(),
      );

  final Future<ChapterBatchCheckResult> Function(
    Book book,
    void Function(ChapterBatchCheckProgress progress)? onProgress,
    CancelToken? cancelToken,
  )
  _handler;
  int calls = 0;

  @override
  Future<ChapterBatchCheckResult> recheckStoredChapters(
    Book book, {
    void Function(ChapterBatchCheckProgress progress)? onProgress,
    CancelToken? cancelToken,
  }) {
    calls += 1;
    return _handler(book, onProgress, cancelToken);
  }
}

Book _testBook() => Book(
  bookUrl: 'https://source.example/book/1',
  origin: 'https://source.example',
  originName: '來源',
  name: '測試書',
  author: '作者',
  totalChapterNum: 5,
  chapterIndex: 0,
);

ChapterQualitySummary _abnormal(int index, {bool hasRawSnapshot = false}) =>
    ChapterQualitySummary(
      bookUrl: 'https://source.example/book/1',
      origin: 'https://source.example',
      chapterIndex: index,
      chapterUrl: 'https://source.example/book/1/ch/$index',
      contentHash: 'h$index',
      kind: ContentQualityKind.antiTheft,
      confidence: ContentQualityConfidence.high,
      reasons: const ['零寬字元過多（疑似防盜插入）'],
      hasRawSnapshot: hasRawSnapshot,
    );

ChapterBatchCheckResult _result({
  required int checked,
  required int total,
  required List<ChapterQualitySummary> items,
  bool cancelled = false,
}) => ChapterBatchCheckResult(
  overview: BookQualityOverview(
    totalChecked: checked,
    items: items,
    updatedAt: DateTime(2026, 12, 28),
  ),
  checked: checked,
  total: total,
  cancelled: cancelled,
);

Future<void> _openSheet(
  WidgetTester tester,
  _FakeIntegrity integrity, {
  required Future<void> Function(ChapterQualitySummary summary) onOpenChapter,
  Future<void> Function()? onFinished,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showBookBatchCheckSheet(
              context: context,
              book: _testBook(),
              integrity: integrity,
              onOpenChapter: onOpenChapter,
              onFinished: onFinished,
            ),
            child: const Text('open-batch'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open-batch'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  testWidgets('批次檢查顯示進度、結果清單與缺少快照提示，點擊可開修復', (tester) async {
    final gate = Completer<ChapterBatchCheckResult>();
    final integrity = _FakeIntegrity((book, onProgress, cancelToken) {
      onProgress?.call(const ChapterBatchCheckProgress(completed: 1, total: 2));
      return gate.future;
    }, db);
    ChapterQualitySummary? opened;
    var finished = 0;
    await _openSheet(
      tester,
      integrity,
      onOpenChapter: (summary) async => opened = summary,
      onFinished: () async => finished += 1,
    );

    expect(find.text('批次檢查正文'), findsOneWidget);
    expect(find.text('正在檢查 1／2 章'), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);

    gate.complete(_result(checked: 2, total: 2, items: [_abnormal(4)]));
    await tester.pumpAndSettle();

    expect(find.text('已檢查 2 章，發現 1 章正文異常'), findsOneWidget);
    expect(find.text('第 5 章'), findsOneWidget);
    expect(find.textContaining('沒有原始頁面快照，可重新抓取或換源'), findsOneWidget);
    expect(finished, 1);

    await tester.tap(find.text('第 5 章'));
    await tester.pumpAndSettle();
    expect(opened?.chapterIndex, 4);
  });

  testWidgets('批次檢查進行中可按取消，顯示已取消的部分結果', (tester) async {
    final integrity = _FakeIntegrity((book, onProgress, cancelToken) async {
      onProgress?.call(const ChapterBatchCheckProgress(completed: 0, total: 2));
      while (!(cancelToken?.isCancelled ?? false)) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      return _result(
        checked: 1,
        total: 2,
        items: [_abnormal(3)],
        cancelled: true,
      );
    }, db);
    await _openSheet(tester, integrity, onOpenChapter: (_) async {});

    await tester.tap(find.text('取消'));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();

    expect(find.text('已取消，已檢查 1／2 章，發現 1 章正文異常'), findsOneWidget);
    expect(find.text('第 4 章'), findsOneWidget);
    expect(find.text('重新檢查'), findsOneWidget);
  });

  testWidgets('批次檢查失敗顯示錯誤，重新檢查後可再跑', (tester) async {
    var attempt = 0;
    final integrity = _FakeIntegrity((book, onProgress, cancelToken) async {
      attempt += 1;
      if (attempt == 1) throw StateError('讀取正文失敗');
      onProgress?.call(const ChapterBatchCheckProgress(completed: 1, total: 1));
      return _result(checked: 1, total: 1, items: const []);
    }, db);
    await _openSheet(tester, integrity, onOpenChapter: (_) async {});
    await tester.pumpAndSettle();

    expect(find.text('檢查失敗'), findsOneWidget);
    expect(find.textContaining('讀取正文失敗'), findsOneWidget);

    await tester.tap(find.text('重新檢查'));
    await tester.pumpAndSettle();
    expect(integrity.calls, 2);
    expect(find.text('已檢查 1 章，未發現正文異常'), findsOneWidget);
  });
}
