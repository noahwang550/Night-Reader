import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/dao/highlight_dao.dart';
import 'package:night_reader/core/database/dao/read_record_dao.dart';
import 'package:night_reader/core/database/dao/recommendation_dao.dart';
import 'package:night_reader/core/models/recommendation/reading_status.dart';
import 'package:night_reader/core/models/recommendation/taste_profile.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/recommendation/ai_rerank.dart';
import 'package:night_reader/core/recommendation/recommendation_ranker.dart';
import 'package:night_reader/core/recommendation/recommendation_search.dart';
import 'package:night_reader/core/recommendation/recommendation_service.dart';
import 'package:night_reader/core/recommendation/recommendation_settings.dart';
import 'package:night_reader/core/recommendation/taste_profile_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeGateway implements RecommendationSearchGateway {
  _FakeGateway(this.books);
  List<SearchBook> books;
  bool fail = false;
  int searchCalls = 0;
  int enrichCalls = 0;

  @override
  Future<RecommendationSearchResult> search({
    required List<RecommendationSeed> seeds,
    required List<BookSource> sources,
    required Duration timeLimit,
  }) async {
    searchCalls++;
    if (fail) {
      return RecommendationSearchResult(
        books: const [],
        attempted: sources.length,
        failed: sources.length,
        responded: const {},
      );
    }
    return RecommendationSearchResult(
      books: List.of(books),
      attempted: sources.length,
      failed: 0,
      responded: {sources.first.bookSourceUrl},
    );
  }

  @override
  Future<List<SearchBook>> explore({
    required List<BookSource> sources,
    required Duration timeLimit,
  }) async => const [];

  @override
  Future<SearchBook> enrich(SearchBook book, BookSource source) async {
    enrichCalls++;
    book.intro ??= '補到的簡介';
    return book;
  }
}

class _FakeReranker implements RecommendationAiReranker {
  int calls = 0;

  @override
  Future<AiRerankResult?> rerank({
    required TasteProfile profile,
    required List<RankedCandidate> candidates,
  }) async {
    calls++;
    return const AiRerankResult(
      model: 'fake-model',
      entries: [
        AiRerankEntry(candidateId: 'c2', reason: 'AI 覺得第二本更合口味'),
        AiRerankEntry(candidateId: 'c99', reason: '發明的書'),
        AiRerankEntry(candidateId: 'c1', reason: 'AI 次選'),
      ],
    );
  }
}

SearchBook _candidate(
  String title, {
  String author = '作者',
  String origin = 'https://s1.test',
}) {
  final book = SearchBook(
    bookUrl: '$origin/book/$title',
    name: title,
    author: author,
    kind: '奇幻',
    origin: origin,
    originName: '書源一',
    type: BookSourceKind.novel.bookType,
    respondTime: 300,
  );
  book.addOrigin(origin, name: '書源一');
  return book;
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late AppDatabase db;
  late RecommendationDao dao;
  late BookDao bookDao;
  late ReadRecordDao readDao;
  late HighlightDao highlightDao;
  late BookSourceDao sourceDao;
  late RecommendationSettings settings;
  late _FakeGateway gateway;
  late _FakeReranker reranker;
  late DateTime now;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = RecommendationDao(db);
    bookDao = BookDao(db);
    readDao = ReadRecordDao(db);
    highlightDao = HighlightDao(db);
    sourceDao = BookSourceDao(db);
    settings = RecommendationSettings(await SharedPreferences.getInstance());
    gateway = _FakeGateway([_candidate('第一本'), _candidate('第二本')]);
    reranker = _FakeReranker();
    now = DateTime(2026, 12, 23, 12);
    await sourceDao.upsertAll([
      BookSource(
        bookSourceUrl: 'https://s1.test',
        bookSourceName: '書源一',
        searchUrl: 'https://s1.test/search?q={{key}}',
        ruleSearch: SearchRule(bookList: 'li'),
      ),
    ]);
    await settings.saveBootstrap(categories: ['奇幻'], authors: []);
  });

  tearDown(() async {
    await db.close();
  });

  RecommendationService newService() => RecommendationService(
    recommendationDao: dao,
    bookDao: bookDao,
    readRecordDao: readDao,
    highlightDao: highlightDao,
    bookSourceDao: sourceDao,
    settings: settings,
    gateway: gateway,
    aiReranker: reranker,
    now: () => now,
  );

  test('caches run, refreshes only when expired/dirty/forced', () async {
    final service = newService();
    final initial = await service.load();
    expect(initial.items, isEmpty);
    expect(initial.needsRefresh, isTrue);
    expect(initial.seeds.map((s) => s.query), contains('奇幻'));

    final first = await service.refresh();
    expect(gateway.searchCalls, 1);
    expect(first.items.map((i) => i.title), containsAll(['第一本', '第二本']));
    expect(first.cacheValid, isTrue);

    final second = await service.refresh();
    expect(gateway.searchCalls, 1);
    expect(second.cacheValid, isTrue);

    // 過期後才重新找書
    now = now.add(const Duration(hours: 25));
    final expired = await service.load();
    expect(expired.expired, isTrue);
    await service.refresh();
    expect(gateway.searchCalls, 2);

    // 偏好改過（冷啟動偏好設定）也算 dirty
    await settings.saveBootstrap(categories: ['科幻'], authors: []);
    final dirty = await service.load();
    expect(dirty.profileDirty, isTrue);
    await service.refresh();
    expect(gateway.searchCalls, 3);

    // 使用者要求時即使快取有效也重新找
    await service.refresh(force: true);
    expect(gateway.searchCalls, 4);
  });

  test('offline refresh throws but keeps cached last run', () async {
    final service = newService();
    await service.refresh();
    now = now.add(const Duration(hours: 25));
    gateway.fail = true;
    await expectLater(
      service.refresh(),
      throwsA(isA<RecommendationNetworkException>()),
    );
    final loaded = await service.load();
    expect(loaded.items.map((i) => i.title), containsAll(['第一本', '第二本']));
    expect(loaded.cacheValid, isFalse);
  });

  test('enriches only bounded top candidates, not every hit', () async {
    gateway.books = [
      for (var i = 0; i < 30; i++) _candidate('候选$i', author: '作者$i'),
    ];
    final service = newService();
    final snap = await service.refresh();
    expect(snap.items, hasLength(20));
    expect(gateway.enrichCalls, inInclusiveRange(1, 24));
  });

  test('AI rerank is off by default; enabled requires consent and rejects invented ids', () async {
    final service = newService();
    final local = await service.refresh();
    expect(reranker.calls, 0);
    expect(
      local.items.every((i) => i.provenance == RecommendationProvenance.local),
      isTrue,
    );

    // 沒同意就不算開啟
    await settings.setAiRerank(enabled: true, consent: false);
    expect(await settings.aiRerankEnabled(), isFalse);

    await settings.setAiRerank(enabled: true, consent: true);
    expect(await settings.aiRerankEnabled(), isTrue);
    final secondBefore = local.items[1].title;
    final reranked = await service.refresh(force: true);
    expect(reranker.calls, 1);
    expect(reranked.items, hasLength(2));
    expect(reranked.items.first.title, secondBefore);
    expect(reranked.items.first.provenance, RecommendationProvenance.ai);
    expect(reranked.items.first.reason, 'AI 覺得第二本更合口味');
    expect(reranked.items.any((i) => i.title.contains('發明')), isFalse);
    expect(reranked.run?.aiModel, 'fake-model');
  });

  test('AI rerank failure falls back to local ranking with error', () async {
    await settings.setAiRerank(enabled: true, consent: true);
    final service = RecommendationService(
      recommendationDao: dao,
      bookDao: bookDao,
      readRecordDao: readDao,
      highlightDao: highlightDao,
      bookSourceDao: sourceDao,
      settings: settings,
      gateway: gateway,
      aiReranker: _ThrowingReranker(),
      now: () => now,
    );
    final snap = await service.refresh();
    expect(snap.items, isNotEmpty);
    expect(
      snap.items.every((i) => i.provenance == RecommendationProvenance.local),
      isTrue,
    );
    expect(snap.run?.aiRerankEnabled, isTrue);
    expect(snap.run?.aiError, isNotEmpty);
  });

  test('parseAiRerankResponse rejects invented ids and bad JSON', () {
    final result = parseAiRerankResponse(
      '```json\n{"ranking":[{"id":"c1","reason":"ok"},{"id":"c404","reason":"invented"}]}\n```',
      allowedIds: {'c1', 'c2'},
      model: 'm',
    );
    expect(result, isNotNull);
    expect(result!.entries.map((e) => e.candidateId), ['c1']);
    expect(
      parseAiRerankResponse('不是 JSON', allowedIds: {'c1'}, model: 'm'),
      isNull,
    );
    final onlyUnknown = parseAiRerankResponse(
      '{"ranking":[{"id":"c404","reason":"invented"}]}',
      allowedIds: {'c1'},
      model: 'm',
    );
    expect(onlyUnknown, isNull);
  });

  test('AI prompt sends compact profile and candidate ids only', () {
    final profile = const TasteProfileBuilderForTest().build();
    final prompt = AiRerankPrompt.build(
      profile: profile,
      candidates: [
        RankedCandidate(
          book: _candidate('候选书')..intro = '简介 SECRET_CHAPTER_TEXT',
          bookKey: 'k1',
          score: 1,
          reason: '本地',
          signals: const [],
          provenance: RecommendationProvenance.local,
        ),
      ],
    );
    final content = prompt.messages.map((m) => m.content).join('\n');
    expect(content, contains('"id":"c1"'));
    expect(content, isNot(contains('cookies')));
    expect(content, isNot(contains('apiKey')));
    expect(prompt.allowedIds, {'c1'});
  });
}

class _ThrowingReranker implements RecommendationAiReranker {
  @override
  Future<AiRerankResult?> rerank({
    required TasteProfile profile,
    required List<RankedCandidate> candidates,
  }) async {
    throw const AiRerankException('AI 服務太久沒回應');
  }
}

class TasteProfileBuilderForTest {
  const TasteProfileBuilderForTest();
  TasteProfile build() => const TasteProfileBuilder().build(
    TasteBuildInput(
      books: const [],
      readRecords: const [],
      statuses: const [],
      bootstrapCategories: const ['奇幻'],
    ),
    now: DateTime(2026, 12, 23),
  );
}
