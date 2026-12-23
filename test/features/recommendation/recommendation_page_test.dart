import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/dao/highlight_dao.dart';
import 'package:night_reader/core/database/dao/read_record_dao.dart';
import 'package:night_reader/core/database/dao/recommendation_dao.dart';
import 'package:night_reader/core/models/recommendation/taste_profile.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/recommendation/recommendation_search.dart';
import 'package:night_reader/core/recommendation/recommendation_service.dart';
import 'package:night_reader/core/recommendation/recommendation_settings.dart';
import 'package:night_reader/features/recommendation/recommendation_page.dart';
import 'package:night_reader/features/recommendation/recommendation_provider.dart';
import 'package:night_reader/shared/theme/app_style.dart';
import 'package:night_reader/shared/theme/custom_app_theme.dart';
import 'package:night_reader/shared/widgets/glass/glass.dart';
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

Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  String? reason,
}) async {
  for (var i = 0; i < 120; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 20));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail(reason ?? '找不到 $finder');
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

  Future<void> pumpPage(
    WidgetTester tester,
    RecommendationProvider provider,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppStyle.paper, Brightness.light),
        home: RecommendationPage(provider: provider),
      ),
    );
    await tester.pump();
  }

  testWidgets('cold start picker bootstraps and shows recommendation cards', (
    tester,
  ) async {
    await settings.saveBootstrap(categories: [], authors: []);
    final provider = newProvider();
    await pumpPage(tester, provider);
    await _waitFor(tester, find.text('先告訴夜讀你喜歡什麼'));

    await tester.tap(find.text('奇幻').first);
    await tester.pump();
    await tester.tap(find.text('開始推薦'));
    await tester.pump();

    await _waitFor(tester, find.text('推荐书甲'));
    expect(find.text('推荐书乙'), findsOneWidget);
    expect(find.text('題材：奇幻'), findsOneWidget);
    expect(find.text('本機推薦'), findsOneWidget);
    expect(find.textContaining('喜歡題材：奇幻'), findsWidgets);
    expect(find.text('查看'), findsWidgets);
    expect(find.text('加入書架'), findsWidgets);
    expect(find.text('喜歡'), findsWidgets);
    expect(find.text('不感興趣'), findsWidgets);
    expect(find.textContaining('上次更新'), findsOneWidget);
  });

  testWidgets('card actions update feedback, remove item, and add to shelf', (
    tester,
  ) async {
    await settings.saveBootstrap(categories: ['奇幻'], authors: []);
    final provider = newProvider();
    await pumpPage(tester, provider);
    await _waitFor(tester, find.text('推荐书甲'));

    await tester.tap(find.text('喜歡').first);
    await tester.pump();
    await _waitFor(tester, find.text('已喜歡'));
    expect(find.text('偏好有更新'), findsOneWidget);

    await tester.tap(find.text('加入書架').first);
    await tester.pump();
    await _waitFor(tester, find.text('已加入'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
    final shelf = await bookDao.getInBookshelf();
    expect(shelf.any((book) => book.name == '推荐书甲'), isTrue);

    await tester.tap(find.text('不感興趣').first);
    await tester.pump();
    await _waitFor(tester, find.text('推荐书乙'));
    await _waitFor(tester, find.textContaining('已記錄'));
    expect(find.text('推荐书甲'), findsNothing);
  });

  testWidgets('empty result shows empty state with retry', (tester) async {
    await settings.saveBootstrap(categories: ['奇幻'], authors: []);
    gateway.books = [];
    final provider = newProvider();
    await pumpPage(tester, provider);
    await _waitFor(tester, find.text('還沒有推薦'));
    expect(find.text('重新整理'), findsOneWidget);
  });

  testWidgets('offline shows cached last run and disables refresh', (
    tester,
  ) async {
    await settings.saveBootstrap(categories: ['奇幻'], authors: []);
    final provider = newProvider();
    await pumpPage(tester, provider);
    await _waitFor(tester, find.text('推荐书甲'));

    now = now.add(const Duration(hours: 25));
    gateway.fail = true;
    await tester.runAsync(() => provider.refresh(userRequested: true));
    await tester.pump();

    await _waitFor(tester, find.textContaining('目前離線'));
    expect(find.text('推荐书甲'), findsOneWidget);
    final refresh = tester.widget<GlassIconButton>(
      find.byWidgetPredicate(
        (widget) => widget is GlassIconButton && widget.tooltip == '重新整理推薦',
      ),
    );
    expect(refresh.onPressed, isNull);
  });
}
