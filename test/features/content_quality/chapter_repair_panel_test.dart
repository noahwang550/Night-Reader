import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/chapter_integrity_service.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/core/content_quality/source_rule_repair_service.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/reader_chapter_content_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source/book_source_service.dart';
import 'package:night_reader/features/content_quality/chapter_repair_sheet.dart';

class _NoopSite extends BookSourceService {}

ChapterQualitySummary _summary({
  ContentQualityKind kind = ContentQualityKind.antiTheft,
  bool repaired = false,
  bool hasOriginal = true,
}) => ChapterQualitySummary(
  bookUrl: 'https://bad.example/book/1',
  origin: 'https://bad.example',
  chapterIndex: 0,
  chapterUrl: 'https://bad.example/ch/0',
  contentHash: 'old',
  kind: kind,
  confidence: ContentQualityConfidence.medium,
  reasons: const ['重複段落或詞句佔 30%'],
  repaired: repaired,
  hasOriginal: hasOriginal,
);

ChapterInspectionOutcome _outcome(
  ChapterQualitySummary summary,
  String content,
) => ChapterInspectionOutcome(content: content, summary: summary);

void main() {
  late AppDatabase db;
  late ChapterIntegrityService service;
  late Book book;
  late BookChapter chapter;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.bookSourceDao.upsert(
      BookSource(bookSourceUrl: 'https://bad.example', bookSourceName: '舊書源'),
    );
    service = ChapterIntegrityService(
      dao: db.contentQualityDao,
      contentDao: db.readerChapterContentDao,
      sourceDao: db.bookSourceDao,
      service: _NoopSite(),
      clock: () => DateTime(2026, 12, 23),
    );
    book = Book(
      bookUrl: 'https://bad.example/book/1',
      origin: 'https://bad.example',
      originName: '舊書源',
      name: '夜雨聽書',
      author: '沈知秋',
    );
    chapter = BookChapter(
      url: 'https://bad.example/ch/0',
      title: '第1章',
      bookUrl: book.bookUrl,
      index: 0,
    );
  });

  tearDown(() => db.close());

  Future<void> store(String content) => db.readerChapterContentDao.saveContent(
    contentKey: ReaderChapterContentDao.contentKey(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterUrl: chapter.url,
    ),
    origin: book.origin,
    bookUrl: book.bookUrl,
    chapterUrl: chapter.url,
    chapterIndex: 0,
    content: content,
    updatedAt: 1,
  );

  testWidgets('重新抓取與換源取本章按鈕接到回呼', (tester) async {
    var refetch = 0;
    var alternative = 0;
    var changed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ChapterRepairPanel(
              book: book,
              chapter: chapter,
              chapterIndex: 0,
              chapterCount: 10,
              summary: _summary(),
              integrity: service,
              onContentChanged: () async => changed += 1,
              onRefetch: () async {
                refetch += 1;
                return _outcome(_summary(repaired: true), 'new');
              },
              onFetchAlternative: () async {
                alternative += 1;
                return _outcome(_summary(repaired: true), 'alt');
              },
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('重新抓取'));
    await tester.pumpAndSettle();
    expect(refetch, 1);
    expect(changed, 1);
    expect(find.text('重新抓取失敗：null'), findsNothing);

    await tester.tap(find.text('換源取得本章'));
    await tester.pumpAndSettle();
    expect(alternative, 1);
  });

  testWidgets('安全清理先預覽再套用，章節內容才會改', (tester) async {
    final dirty =
        '第一段正文。\u200B\u200B\n'
        '請記住本站最新網址，第一時間閱讀後續章節。\n'
        '第二段正文內容正常，讀者可以閱讀。\n'
        '請記住本站最新網址，第一時間閱讀後續章節。\n'
        '請記住本站最新網址，第一時間閱讀後續章節。\n';
    await store(dirty);
    var changed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ChapterRepairPanel(
              book: book,
              chapter: chapter,
              chapterIndex: 0,
              chapterCount: 10,
              summary: _summary(),
              integrity: service,
              onContentChanged: () async => changed += 1,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('安全清理'));
    await tester.pumpAndSettle();
    expect(find.text('安全清理預覽'), findsOneWidget);
    expect(find.textContaining('移除'), findsWidgets);
    // 預覽階段還沒改內容。
    expect(
      await service.currentStoredContent(book: book, chapter: chapter),
      dirty,
    );

    await tester.tap(find.text('套用清理'));
    await tester.pumpAndSettle();
    final cleaned = await service.currentStoredContent(
      book: book,
      chapter: chapter,
    );
    expect(cleaned, isNot(dirty));
    expect(cleaned!.contains('\u200B'), isFalse);
    expect(changed, 1);
  });

  testWidgets('AI 規則修復顯示重播結果，驗證通過才可儲存', (tester) async {
    SourceRuleRepairProposal? saved;
    final proposal = SourceRuleRepairProposal(
      originalSource: BookSource(
        bookSourceUrl: 'https://bad.example',
        bookSourceName: '舊書源',
      ),
      proposedSource: BookSource(
        bookSourceUrl: 'https://bad.example',
        bookSourceName: '舊書源',
        ruleContent: ContentRule(content: '#clean@text'),
      ),
      perBookRules: const [],
      replayResults: const [
        SourceRuleReplayResult(
          chapterIndex: 0,
          beforeText: '亂碼',
          afterText: '正常正文',
          improved: true,
        ),
      ],
      verified: true,
      failures: const [],
      summary: '改用 #clean 擷取正文',
    );
    var changed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ChapterRepairPanel(
              book: book,
              chapter: chapter,
              chapterIndex: 0,
              chapterCount: 10,
              summary: _summary(),
              integrity: service,
              onContentChanged: () async => changed += 1,
              onGenerateRuleRepair: () async => proposal,
              onSaveRuleRepair: (value) async => saved = value,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('書源規則修復（AI）'));
    await tester.pumpAndSettle();
    expect(find.textContaining('已通過重播驗證'), findsOneWidget);
    expect(find.textContaining('第 1 章：已改善'), findsOneWidget);
    await tester.tap(find.text('儲存規則'));
    await tester.pumpAndSettle();
    expect(saved, same(proposal));
    expect(changed, 1);
    expect(find.textContaining('已儲存規則'), findsOneWidget);
  });

  testWidgets('未通過驗證的規則提案沒有儲存按鈕', (tester) async {
    final proposal = SourceRuleRepairProposal(
      originalSource: BookSource(
        bookSourceUrl: 'https://bad.example',
        bookSourceName: '舊書源',
      ),
      proposedSource: BookSource(
        bookSourceUrl: 'https://bad.example',
        bookSourceName: '舊書源',
      ),
      perBookRules: const [],
      replayResults: const [
        SourceRuleReplayResult(
          chapterIndex: 0,
          beforeText: '亂碼',
          afterText: '還是亂碼',
          improved: false,
        ),
      ],
      verified: false,
      failures: const ['重播後沒有改善'],
      summary: '沒改好',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ChapterRepairPanel(
              book: book,
              chapter: chapter,
              chapterIndex: 0,
              chapterCount: 10,
              summary: _summary(),
              integrity: service,
              onContentChanged: () async {},
              onGenerateRuleRepair: () async => proposal,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('書源規則修復（AI）'));
    await tester.pumpAndSettle();
    expect(find.textContaining('未通過驗證'), findsOneWidget);
    expect(find.text('儲存規則'), findsNothing);
  });

  testWidgets('查看原始內容與整本換源', (tester) async {
    await store('原始內容');
    await db.contentQualityDao.insertContentVersion(
      const ChapterContentVersion(
        id: 'orig',
        origin: 'https://bad.example',
        bookUrl: 'https://bad.example/book/1',
        chapterIndex: 0,
        chapterUrl: 'https://bad.example/ch/0',
        role: 'original',
        content: '原始內容',
        contentHash: 'orig',
        createdAt: 1,
      ),
    );
    var switched = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ChapterRepairPanel(
              book: book,
              chapter: chapter,
              chapterIndex: 0,
              chapterCount: 10,
              summary: _summary(),
              integrity: service,
              onContentChanged: () async {},
              onWholeBookSwitch: () async => switched += 1,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('查看原始內容'));
    await tester.pumpAndSettle();
    expect(find.text('原始內容'), findsWidgets);
    await tester.tap(find.text('關閉'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('整本換源'));
    await tester.pumpAndSettle();
    expect(switched, 1);
  });
}
