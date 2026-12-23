import 'dart:async';
import 'dart:math' as math;

import 'package:night_reader/core/models/recommendation/taste_profile.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source/book_source_service.dart';
import 'package:night_reader/features/search/search_model.dart';

class RecommendationSearchResult {
  const RecommendationSearchResult({
    required this.books,
    required this.attempted,
    required this.failed,
    required this.responded,
  });

  final List<SearchBook> books;
  final int attempted;
  final int failed;
  final Set<String> responded;

  bool get anyResponded => responded.isNotEmpty;
  bool get allFailed => attempted > 0 && failed >= attempted && books.isEmpty;
}

/// 推薦抓候選書時用到的網路操作；測試換成假的。
abstract class RecommendationSearchGateway {
  Future<RecommendationSearchResult> search({
    required List<RecommendationSeed> seeds,
    required List<BookSource> sources,
    required Duration timeLimit,
  });

  Future<List<SearchBook>> explore({
    required List<BookSource> sources,
    required Duration timeLimit,
  });

  /// 只補封面、簡介、字數這些清單規則沒給的欄位。
  Future<SearchBook> enrich(SearchBook book, BookSource source);
}

class DefaultRecommendationSearchGateway
    implements RecommendationSearchGateway {
  DefaultRecommendationSearchGateway({
    BookSourceService? service,
    this.perSeedLimit = const Duration(seconds: 12),
    this.maxSeedConcurrency = 3,
  }) : _service = service ?? BookSourceService();

  final BookSourceService _service;
  final Duration perSeedLimit;
  final int maxSeedConcurrency;

  @override
  Future<RecommendationSearchResult> search({
    required List<RecommendationSeed> seeds,
    required List<BookSource> sources,
    required Duration timeLimit,
  }) async {
    if (seeds.isEmpty || sources.isEmpty) {
      return RecommendationSearchResult(
        books: const [],
        attempted: sources.length,
        failed: 0,
        responded: const {},
      );
    }
    final queue = List<RecommendationSeed>.of(seeds);
    final allBooks = <SearchBook>[];
    final failed = <String>{};
    final responded = <String>{};
    final started = Stopwatch()..start();
    Future<void> runOne(RecommendationSeed seed) async {
      final remain = timeLimit - started.elapsed;
      if (remain <= Duration.zero) return;
      final limit = perSeedLimit < remain ? perSeedLimit : remain;
      final collector = _Collector();
      final model = SearchModel(callback: collector, persist: false);
      model.onSourceSearched = (source, books) {
        responded.add(source.bookSourceUrl);
      };
      final finished = Completer<void>();
      collector.onDone = () {
        if (!finished.isCompleted) finished.complete();
      };
      var disposed = false;
      void disposeOnce() {
        if (disposed) return;
        disposed = true;
        model.dispose();
      }

      final run = model
          .searchSources(
            key: seed.query,
            sources: sources,
            precisionSearch: false,
          )
          .catchError((Object _) {});
      await finished.future.timeout(
        limit,
        onTimeout: () {
          model.cancelSearch();
          disposeOnce();
        },
      );
      unawaited(run);
      final latest = collector.latest;
      if (latest.isNotEmpty) {
        allBooks.addAll(latest);
      }
      failed.addAll(collector.failedOrigins);
      disposeOnce();
    }

    Future<void> worker() async {
      while (queue.isNotEmpty && started.elapsed < timeLimit) {
        final seed = queue.removeAt(0);
        await runOne(seed);
      }
    }

    final workers = math.min(maxSeedConcurrency, seeds.length);
    await Future.wait([for (var i = 0; i < workers; i++) worker()]);
    final failedCount = failed.isEmpty && responded.isEmpty && allBooks.isEmpty
        ? sources.length
        : failed.length;
    return RecommendationSearchResult(
      books: allBooks,
      attempted: sources.length,
      failed: failedCount,
      responded: responded,
    );
  }

  @override
  Future<List<SearchBook>> explore({
    required List<BookSource> sources,
    required Duration timeLimit,
  }) async {
    final usable = sources
        .where((s) => s.hasExploreUrl && s.enabledExplore)
        .take(2)
        .toList();
    if (usable.isEmpty) return const [];
    final started = Stopwatch()..start();
    final books = <SearchBook>[];
    await Future.wait([
      for (final source in usable)
        () async {
          try {
            final remain = timeLimit - started.elapsed;
            if (remain <= Duration.zero) return;
            final kinds = await _service
                .exploreKinds(source.exploreUrl, source: source)
                .timeout(remain);
            final kind = kinds
                .where(
                  (k) =>
                      !k.title.startsWith('ERROR:') &&
                      (k.url ?? '').trim().isNotEmpty,
                )
                .firstOrNull;
            if (kind == null) return;
            final remainAfter = timeLimit - started.elapsed;
            if (remainAfter <= Duration.zero) return;
            books.addAll(
              await _service
                  .exploreBooks(source, kind.url!)
                  .timeout(remainAfter),
            );
          } catch (_) {
            // 發現是加分的，失敗就略過。
          }
        }(),
    ]);
    return books;
  }

  @override
  Future<SearchBook> enrich(SearchBook book, BookSource source) async {
    final info = await _service.getBookInfo(source, book.toBook());
    if (info.intro != null && info.intro!.trim().isNotEmpty) {
      book.intro = info.intro;
    }
    if ((book.coverUrl ?? '').trim().isEmpty &&
        (info.coverUrl ?? '').trim().isNotEmpty) {
      book.coverUrl = info.coverUrl;
    }
    if ((book.wordCount ?? '').trim().isEmpty &&
        (info.wordCount ?? '').trim().isNotEmpty) {
      book.wordCount = info.wordCount;
    }
    return book;
  }
}

class _Collector implements SearchModelCallback {
  List<SearchBook> latest = const [];
  final Set<String> failedOrigins = {};
  void Function()? onDone;

  @override
  void onSearchStart() {}

  @override
  void onSearchSuccess(List<SearchBook> searchBooks) {
    latest = searchBooks;
  }

  @override
  void onSearchFailure(SearchFailure failure) {
    failedOrigins.add(failure.source.bookSourceUrl);
  }

  @override
  void onSearchFinish({required bool isEmpty}) {
    onDone?.call();
  }

  @override
  void onSearchProgress({
    required List<String> waitingSources,
    required int completed,
    required int total,
    required int failed,
  }) {}
}

/// 選出推薦要搜的書源：只留能搜的，健康、回應快的排前面，取前 [limit] 個。
List<BookSource> selectRecommendationSources(
  List<BookSource> all, {
  int limit = 10,
}) {
  final usable =
      all
          .where(
            (s) =>
                s.enabled &&
                s.isOpenableSource &&
                s.runtimeHealth.allowsSearch &&
                s.ruleSearch != null,
          )
          .toList()
        ..sort((a, b) {
          final health = _healthRank(a).compareTo(_healthRank(b));
          if (health != 0) return health;
          final aTime = a.respondTime <= 0 ? 999999 : a.respondTime;
          final bTime = b.respondTime <= 0 ? 999999 : b.respondTime;
          return aTime.compareTo(bTime);
        });
  return usable.take(limit).toList();
}

int _healthRank(BookSource source) =>
    source.runtimeHealth.category == SourceHealthCategory.healthy ? 0 : 1;
