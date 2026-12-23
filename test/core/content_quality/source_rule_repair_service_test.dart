import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/core/ai_repair/repair_rule_tools.dart';
import 'package:night_reader/core/content_quality/book_fingerprint.dart';
import 'package:night_reader/core/content_quality/source_rule_repair_service.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/reader_chapter_content_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/source/book_source.dart';

import 'content_quality_fixtures.dart';

Book _book() => Book(
  bookUrl: 'https://bad.example/book/1',
  origin: 'https://bad.example',
  originName: '舊書源',
  name: '文豪1879：独行法兰西',
  author: '青山',
  intro: '1879年的巴黎，年輕作家在法蘭西文壇奮鬥，與雨果、左拉相遇。',
);

BookSource _source() => BookSource(
  bookSourceUrl: 'https://bad.example',
  bookSourceName: '舊書源',
  ruleContent: ContentRule(content: '#bad@text', replaceRegex: '##廣告'),
);

BookChapter _chapter() => BookChapter(
  url: 'https://bad.example/ch/1',
  title: '第1章',
  bookUrl: 'https://bad.example/book/1',
  index: 0,
);

AiReply _reply(Map<String, Object?> arguments) => AiReply(
  content: '',
  toolCalls: [
    AiToolCall(
      id: 'call-1',
      name: SourceRuleRepairService.toolName,
      arguments: jsonEncode(arguments),
    ),
  ],
  reasoning: '',
  reasoningDetails: const [],
  responseItems: const [],
);

void main() {
  late AppDatabase db;
  late Book book;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    book = _book();
  });

  tearDown(() => db.close());

  SourceRuleRepairService serviceWith({
    required Map<String, Object?> arguments,
    required Future<RepairReplayResult> Function(BookSource source) replay,
  }) {
    return SourceRuleRepairService(
      call: (messages, tools, cancelToken) async {
        expect(tools.single.name, SourceRuleRepairService.toolName);
        expect(messages.last.content, contains('原始 HTML'));
        return _reply(arguments);
      },
      replay: ({
        required source,
        required sample,
        required secrets,
        cancelToken,
      }) => replay(source),
    );
  }

  test('AI 規則提案先在樣本重播驗證，通過才能存；存規則不動章節正文', () async {
    final source = _source();
    final sample = SourceRuleRepairSample(
      chapter: _chapter(),
      chapterIndex: 0,
      rawHtml: '<div id="clean">正文</div>',
      pageUrl: 'https://bad.example/ch/1',
      badContent: '${goodChapterOne.substring(0, 80)}${'龘' * 20}',
      qualityReasons: const ['罕用字過多'],
    );
    final service = serviceWith(
      arguments: {
        'contentRule': {'content': '#clean@text'},
        'fontMapping': {'龘': '的'},
        'replaceRules': [
          {
            'name': '移除站點廣告',
            'pattern': '廣告',
            'replacement': '',
            'isRegex': false,
          },
        ],
        'summary': '改用 #clean 擷取正文',
      },
      replay: (candidate) async {
        expect(candidate.ruleContent?.content, '#clean@text');
        return RepairReplayResult(ok: true, content: goodChapterOne);
      },
    );

    final proposal = await service.generateAndVerify(
      source: source,
      book: book,
      samples: [sample],
    );
    expect(proposal.verified, isTrue);
    expect(proposal.canSave, isTrue);
    expect(proposal.replayResults.single.improved, isTrue);
    expect(proposal.replayResults.single.afterText, goodChapterOne);
    expect(proposal.proposedSource.ruleContent?.content, '#clean@text');
    expect(proposal.fontMapping, {'龘': '的'});
    expect(proposal.perBookRules, hasLength(2));

    // 全部規則都限定這本書，不能影響別本書。
    for (final rule in proposal.perBookRules) {
      expect(rule.scope, book.bookUrl);
      expect(
        rule.appliesToContent(
          bookName: book.name,
          bookOrigin: book.origin,
          bookUrl: book.bookUrl,
        ),
        isTrue,
      );
      expect(
        rule.appliesToContent(
          bookName: '別的書',
          bookOrigin: 'https://other.example',
          bookUrl: 'https://other.example/book/2',
        ),
        isFalse,
      );
    }
    // 儲存前資料庫沒有這些規則。
    expect(await db.replaceRuleDao.getAll(), isEmpty);

    await service.saveVerifiedProposal(
      proposal,
      sourceDao: db.bookSourceDao,
      replaceRuleDao: db.replaceRuleDao,
    );
    final savedSource = await db.bookSourceDao.getByUrl(source.bookSourceUrl);
    expect(savedSource?.ruleContent?.content, '#clean@text');
    final savedRules = await db.replaceRuleDao.getAll();
    expect(savedRules, hasLength(2));
    expect(
      await db.replaceRuleDao.getEnabledContentForBookUrl(
        book.name,
        book.origin,
        book.bookUrl,
      ),
      hasLength(2),
    );
    expect(
      await db.replaceRuleDao.getEnabledContentForBookUrl(
        '別的書',
        'https://other.example',
        'https://other.example/book/2',
      ),
      isEmpty,
    );
    // 章節正文完全沒有被碰到。
    expect(
      await db.readerChapterContentDao.getContent(
        contentKey: ReaderChapterContentDao.contentKey(
          origin: book.origin,
          bookUrl: book.bookUrl,
          chapterUrl: _chapter().url,
        ),
      ),
      isNull,
    );
  });

  test('重播後沒有改善就不算通過，不能儲存', () async {
    final source = _source();
    final bad = '${goodChapterOne.substring(0, 80)}${'龘' * 20}';
    final service = serviceWith(
      arguments: {
        'contentRule': {'content': '#same@text'},
        'fontMapping': const <String, String>{},
        'replaceRules': const [],
        'summary': '沒改好',
      },
      replay: (candidate) async => RepairReplayResult(ok: true, content: bad),
    );
    final proposal = await service.generateAndVerify(
      source: source,
      book: book,
      samples: [
        SourceRuleRepairSample(
          chapter: _chapter(),
          chapterIndex: 0,
          rawHtml: '<div id="same">bad</div>',
          pageUrl: 'https://bad.example/ch/1',
          badContent: bad,
        ),
      ],
    );
    expect(proposal.verified, isFalse);
    expect(proposal.failures, isNotEmpty);
    await expectLater(
      service.saveVerifiedProposal(
        proposal,
        sourceDao: db.bookSourceDao,
        replaceRuleDao: db.replaceRuleDao,
      ),
      throwsA(isA<SourceRuleRepairException>()),
    );
  });

  test('串書的流暢錯內容要靠指紋驗證換到對的正文才算改善', () async {
    final fingerprint = buildBookFingerprint(
      name: book.name,
      author: book.author,
      intro: book.intro ?? '',
      goodChapters: [
        (contentHash: 'a', content: goodChapterOne),
        (contentHash: 'b', content: goodChapterTwo),
      ],
    );
    final source = _source();
    final service = serviceWith(
      arguments: {
        'contentRule': {'content': '#clean@text'},
        'fontMapping': const <String, String>{},
        'replaceRules': const [],
        'summary': '換正文選擇器',
      },
      replay: (candidate) async =>
          RepairReplayResult(ok: true, content: goodChapterTwo),
    );
    final proposal = await service.generateAndVerify(
      source: source,
      book: book,
      samples: [
        SourceRuleRepairSample(
          chapter: _chapter(),
          chapterIndex: 0,
          rawHtml: '<div id="clean">correct</div><div id="bad">wrong</div>',
          pageUrl: 'https://bad.example/ch/1',
          badContent: wrongBookChapter,
          qualityReasons: const ['與本書指紋幾乎沒有重疊'],
        ),
      ],
      fingerprint: fingerprint,
    );
    expect(proposal.verified, isTrue);
    expect(proposal.replayResults.single.afterText, goodChapterTwo);
  });

  test('不接受 AI 把小說正文塞進替換規則或大段字型對映', () async {
    final source = _source();
    final sample = SourceRuleRepairSample(
      chapter: _chapter(),
      chapterIndex: 0,
      rawHtml: '<div>raw</div>',
      pageUrl: 'https://bad.example/ch/1',
      badContent: '${goodChapterOne.substring(0, 80)}${'龘' * 20}',
    );
    Future<RepairReplayResult> replay(BookSource _) async =>
        RepairReplayResult(ok: true, content: goodChapterOne);

    final proseRule = serviceWith(
      arguments: {
        'contentRule': {'content': '#x@text'},
        'fontMapping': const <String, String>{},
        'replaceRules': [
          {'pattern': '.*', 'replacement': goodChapterOne * 3, 'isRegex': true},
        ],
        'summary': '改寫正文',
      },
      replay: replay,
    );
    await expectLater(
      proseRule.generateAndVerify(
        source: source,
        book: book,
        samples: [sample],
      ),
      throwsA(isA<SourceRuleRepairException>()),
    );

    final jsRule = serviceWith(
      arguments: {
        'contentRule': {'content': '#x@text'},
        'fontMapping': const <String, String>{},
        'replaceRules': [
          {
            'pattern': 'a',
            'replacement': '@js:return "long prose"',
            'isRegex': false,
          },
        ],
        'summary': 'JS 改寫',
      },
      replay: replay,
    );
    await expectLater(
      jsRule.generateAndVerify(source: source, book: book, samples: [sample]),
      throwsA(isA<SourceRuleRepairException>()),
    );

    final hugeFont = serviceWith(
      arguments: {
        'contentRule': {'content': '#x@text'},
        'fontMapping': {'整段句子': goodChapterOne},
        'replaceRules': const [],
        'summary': '字型改寫',
      },
      replay: replay,
    );
    await expectLater(
      hugeFont.generateAndVerify(source: source, book: book, samples: [sample]),
      throwsA(isA<SourceRuleRepairException>()),
    );
  });
}
