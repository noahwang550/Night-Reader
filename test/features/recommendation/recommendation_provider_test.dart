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
import 'package:night_reader/core/recommendation/recommendation_search.dart';
import 'package:night_reader/core/recommendation/recommendation_service.dart';
import 'package:night_reader/core/recommendation/recommendation_settings.dart';
import 'package:night_reader/features/recommendation/recommendation_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeGateway implements RecommendationSearchGateway {
  _FakeGateway(this.books);
  List<SearchBook> books;
  bool fail = false;

  @override
  Future<RecommendationSearchResult> search({
    required List<RecommendationSeed> seeds,
    required List<BookSource> sources,
    required Duration timeLimit,
  }) async {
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
  Future<SearchBook> enrich(SearchBook book, BookSource source) async => book;
}

SearchBook _candidate(
  String title, {
  String author = '作者',
  String kind = '奇幻',
}) {
  final book = SearchBook(
    bookUrl: 'https://s1.test/book/$title',
    name: title,
    author: author,
    kind: kind,
    origin: 'https://s1.test',
    originName: '書源一',
    type: BookSourceKind.novel.bookType,
    respondTime: 300,
  );
  book.addOrigin('https://s1.test', name: '書源一');
  return book;
}

Future<void> _settleProvider(RecommendationProvider provider) async {
  for (var i = 0; i < 200; i++) {
    if (!provider.loading && !provider.refreshing) return;
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
  fail('provider did not settle');
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late AppDatabase db;
  late RecommendationDao dao;
  late BookDao bookDao;
  late BookSourceDao sourceDao;
  late RecommendationSettings settings;
  late _FakeGateway gateway;
  late DateTime now;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = RecommendationDao(db);
    bookDao = BookDao(db);
    sourceDao = BookSourceDao(db);
    settings = RecommendationSettings(await SharedPreferences.getInstance());
    gateway = _FakeGateway([
      _candidate('推荐书甲', author: '乌贼'),
      _candidate('推荐书乙', author: '别人', kind: '都市'),
    ]);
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

  RecommendationProvider newProvider() {
    final service = RecommendationService(
      recommendationDao: dao,
      bookDao: bookDao,
      readRecordDao: ReadRecordDao(db),
      highlightDao: HighlightDao(db),
      bookSourceDao: sourceDao,
      settings: settings,
      gateway: gateway,
      now: () => now,
    );
    return RecommendationProvider(
      service: service,
      recommendationDao: dao,
      settings: settings,
      bookDao: bookDao,
      now: () => now,
    );
  }

  test(
    'feedback updates profile immediately and shelf add uses shelf flow',
    () async {
      final provider = newProvider();
      await provider.init();
      await _settleProvider(provider);
      expect(provider.items.map((i) => i.title), containsAll(['推荐书甲', '推荐书乙']));
      expect(provider.aiRerankEnabled, isFalse);

      final first = provider.items.firstWhere((i) => i.title == '推荐书甲');
      await provider.toggleLike(first);
      expect(provider.isLiked(first), isTrue);
      expect(provider.stale, isTrue);
      expect(
        provider.profile!.topAuthors.any((t) => t.display == '乌贼'),
        isTrue,
      );
      expect(
        (await dao.getAllFeedback()).any(
          (f) =>
              f.recordName == first.recordName &&
              f.action == RecommendationFeedbackAction.like,
        ),
        isTrue,
      );

      final second = provider.items.firstWhere((i) => i.title == '推荐书乙');
      await provider.addToShelf(second);
      expect(provider.isAdded(second), isTrue);
      final shelf = await bookDao.getInBookshelf();
      expect(shelf.any((b) => b.name == '推荐书乙'), isTrue);
      expect(
        (await dao.getAllFeedback()).any(
          (f) =>
              f.recordName == second.recordName &&
              f.action == RecommendationFeedbackAction.addedToShelf,
        ),
        isTrue,
      );

      await provider.markNotInterested(first);
      expect(provider.items.any((i) => i.title == '推荐书甲'), isFalse);
      expect(
        (await dao.getAllFeedback()).any(
          (f) =>
              f.recordName == first.recordName &&
              f.action == RecommendationFeedbackAction.notInterested,
        ),
        isTrue,
      );
    },
  );

  test('offline keeps cached items and queues a retry on resume', () async {
    final provider = newProvider();
    await provider.init();
    await _settleProvider(provider);
    expect(provider.items, isNotEmpty);

    now = now.add(const Duration(hours: 25));
    gateway.fail = true;
    await provider.refresh(userRequested: true);
    expect(provider.offline, isTrue);
    expect(provider.pendingRefresh, isTrue);
    expect(provider.canRefresh, isFalse);
    expect(provider.items, isNotEmpty);

    gateway.fail = false;
    await provider.onAppResumed();
    await _settleProvider(provider);
    expect(provider.offline, isFalse);
    expect(provider.pendingRefresh, isFalse);
    expect(provider.items, isNotEmpty);
  });

  test('bootstrap from cold start makes seeds and finds books', () async {
    await settings.saveBootstrap(categories: [], authors: []);
    final provider = newProvider();
    await provider.init();
    await _settleProvider(provider);
    expect(provider.coldStart, isTrue);
    expect(provider.items, isEmpty);

    await provider.saveBootstrap(categories: ['科幻'], authors: ['刘慈欣']);
    await _settleProvider(provider);
    expect(provider.coldStart, isFalse);
    expect(provider.seeds.map((s) => s.query), containsAll(['科幻', '刘慈欣']));
    expect(provider.items, isNotEmpty);
  });
}
