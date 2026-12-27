import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/shelf_audit_report.dart';
import 'package:night_reader/core/content_quality/shelf_audit_service.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/features/bookshelf/bookshelf_provider.dart';
import 'package:night_reader/features/bookshelf/shelf_audit_sheet.dart';

class _FakeProvider extends Fake implements BookshelfProvider {
  _FakeProvider(this.books);
  @override
  final List<Book> books;
  int loadCalls = 0;
  @override
  Future<void> loadBooks() async {
    loadCalls += 1;
  }
}

class _FakeAuditService extends Fake implements ShelfAuditService {
  _FakeAuditService(this.report);
  ShelfAuditReport report;
  int auditCalls = 0;
  int repairAllCalls = 0;
  int autoFixCalls = 0;
  ShelfAuditEntry? fixedEntry;

  @override
  Future<ShelfAuditReport?> loadReport() async => report;

  @override
  Future<Set<String>> loadIgnored() async => <String>{};

  @override
  Future<ShelfAuditReport> auditAll({
    void Function(int done, int total)? onProgress,
    void Function(ShelfAuditReport report)? onReport,
    bool Function()? isCancelled,
    bool Function()? isPaused,
    bool forceRecheck = false,
  }) async {
    auditCalls += 1;
    onProgress?.call(report.entries.length, report.entries.length);
    onReport?.call(report);
    return report;
  }

  @override
  Future<void> saveReport(ShelfAuditReport report) async {
    this.report = report;
  }

  @override
  Future<void> setIgnored(String bookUrl, bool ignored) async {}

  @override
  Future<ShelfAuditFixOutcome> autoFix(
    Book book, {
    ShelfAuditEntry? entry,
    dynamic cancelToken,
  }) async {
    autoFixCalls += 1;
    final updated = (entry ?? report.entries.first).copyWith(
      problems: const <ShelfAuditProblem>[],
    );
    fixedEntry = updated;
    return ShelfAuditFixOutcome(
      fixed: true,
      message: '已修復並通過重新檢查',
      entry: updated,
      book: book,
      bookUrl: book.bookUrl,
    );
  }

  @override
  Future<ShelfAuditBulkRepairResult> repairAll(
    ShelfAuditReport report, {
    void Function(int done, int total)? onProgress,
    void Function(ShelfAuditReport report)? onReport,
    bool Function()? isCancelled,
    bool Function()? isPaused,
  }) async {
    repairAllCalls += 1;
    final entries = [
      for (final entry in report.entries)
        entry.copyWith(problems: const <ShelfAuditProblem>[]),
    ];
    final updated = ShelfAuditReport(
      startedAt: report.startedAt,
      finishedAt: report.finishedAt,
      total: report.total,
      entries: entries,
    );
    onProgress?.call(entries.length, entries.length);
    onReport?.call(updated);
    return ShelfAuditBulkRepairResult(
      report: updated,
      fixedCount: entries.length,
      failedCount: 0,
      outcomes: const [],
    );
  }
}

Book _book(String url, String name) => Book(
  bookUrl: url,
  tocUrl: url,
  origin: 's1',
  originName: '來源',
  name: name,
  author: '作者',
);

ShelfAuditEntry _entry(String url, String name) => ShelfAuditEntry(
  bookUrl: url,
  name: name,
  author: '作者',
  originName: '來源',
  checkedAt: DateTime(2026, 12, 28).millisecondsSinceEpoch,
  problems: const [
    ShelfAuditProblem(
      kind: ShelfAuditIssue.coverMissing,
      message: '缺少封面',
      severity: ShelfAuditSeverity.warning,
      canAutoFix: true,
    ),
  ],
);

void main() {
  testWidgets('shows one-click repair all and reports counts', (tester) async {
    final book = _book('https://s1.test/1', '缺封面');
    final report = ShelfAuditReport(
      startedAt: 1,
      finishedAt: 2,
      total: 1,
      entries: [_entry(book.bookUrl, book.name)],
    );
    final provider = _FakeProvider([book]);
    final service = _FakeAuditService(report);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => unawaited(
                showShelfAuditSheet(context, provider, service: service),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('書架檢查'), findsOneWidget);
    expect(find.textContaining('全部自動修復'), findsOneWidget);
    await tester.tap(find.textContaining('全部自動修復'));
    await tester.pumpAndSettle();

    expect(service.repairAllCalls, 1);
    expect(find.textContaining('成功 1 本'), findsWidgets);
    expect(find.textContaining('缺少封面'), findsNothing);
  });

  testWidgets('per-item auto fix shows failure reason instead of success', (
    tester,
  ) async {
    final book = _book('https://s1.test/2', '壞書名');
    final failedEntry = ShelfAuditEntry(
      bookUrl: book.bookUrl,
      name: book.name,
      author: '作者',
      originName: '來源',
      checkedAt: 1,
      problems: const [
        ShelfAuditProblem(
          kind: ShelfAuditIssue.invalidTitle,
          message: '書名無效',
          canAutoFix: true,
          repairError: '找不到有效書名',
        ),
      ],
    );
    final report = ShelfAuditReport(
      startedAt: 1,
      finishedAt: 2,
      total: 1,
      entries: [failedEntry],
    );
    final provider = _FakeProvider([book]);
    final service = _FakeAuditService(report);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => unawaited(
                showShelfAuditSheet(context, provider, service: service),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.textContaining('修復失敗：找不到有效書名'), findsOneWidget);
    expect(find.text('自動修復'), findsOneWidget);
  });
}
