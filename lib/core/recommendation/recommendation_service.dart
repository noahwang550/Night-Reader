import 'dart:async';
import 'dart:convert';

import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/dao/highlight_dao.dart';
import 'package:night_reader/core/database/dao/read_record_dao.dart';
import 'package:night_reader/core/database/dao/recommendation_dao.dart';
import 'package:night_reader/core/di/injection.dart';

import '../models/book/book.dart';
import '../models/recommendation/recommendation_models.dart';
import '../models/recommendation/taste_profile.dart';
import '../models/reading/highlight.dart';
import '../models/reading/read_record.dart';
import '../models/search/search_book.dart';
import '../models/source/book_source.dart';
import 'ai_rerank.dart';
import 'recommendation_ranker.dart';
import 'recommendation_search.dart';
import 'recommendation_settings.dart';
import 'taste_profile_builder.dart';

class RecommendationNoSeedsException implements Exception {
  const RecommendationNoSeedsException();
  @override
  String toString() => '還沒有足夠的閱讀偏好，先選幾個喜歡的題材或作者';
}

class RecommendationNoSourcesException implements Exception {
  const RecommendationNoSourcesException();
  @override
  String toString() => '目前沒有可搜尋的書源';
}

class RecommendationNetworkException implements Exception {
  const RecommendationNetworkException();
  @override
  String toString() => '目前連不上書源，先顯示上次的推薦';
}

class RecommendationSnapshot {
  const RecommendationSnapshot({
    required this.profile,
    required this.cache,
    required this.seeds,
    required this.aiRerankEnabled,
    required this.expired,
    required this.profileDirty,
    required this.aiSettingChanged,
  });

  final TasteProfile profile;
  final RecommendationCache? cache;
  final List<RecommendationSeed> seeds;
  final bool aiRerankEnabled;
  final bool expired;
  final bool profileDirty;
  final bool aiSettingChanged;

  List<RecommendationItem> get items => cache?.items ?? const [];
  RecommendationRun? get run => cache?.run;
  DateTime? get lastUpdatedAt => run?.createdAt;

  bool get cacheValid =>
      cache != null && !expired && !profileDirty && !aiSettingChanged;
  bool get needsRefresh => !cacheValid;
  bool get hasSeeds => seeds.isNotEmpty;
}

class _MemoryData {
  const _MemoryData({
    required this.books,
    required this.readRecords,
    required this.statuses,
    required this.feedback,
    required this.highlights,
  });

  final List<Book> books;
  final List<ReadRecord> readRecords;
  final List<ReadingStatusRecord> statuses;
  final List<RecommendationFeedbackRecord> feedback;
  final List<Highlight> highlights;
}

class RecommendationService {
  RecommendationService({
    this.recommendationDao,
    this.bookDao,
    this.readRecordDao,
    this.highlightDao,
    this.bookSourceDao,
    RecommendationSettings? settings,
    this.gateway,
    this.aiReranker,
    TasteProfileBuilder? profileBuilder,
    RecommendationRanker? ranker,
    DateTime Function()? now,
    this.cacheTtl = const Duration(hours: 24),
    this.maxSources = 10,
    this.maxSearchSeeds = 8,
    this.maxEnrich = 24,
    this.resultLimit = 20,
    this.totalSearchLimit = const Duration(seconds: 40),
    this.exploreTimeLimit = const Duration(seconds: 8),
    this.enrichTimeout = const Duration(seconds: 6),
  }) : _settings = settings ?? RecommendationSettings(),
       _profileBuilder = profileBuilder ?? const TasteProfileBuilder(),
       _ranker = ranker ?? const RecommendationRanker(),
       _now = now ?? DateTime.now;

  final RecommendationDao? recommendationDao;
  final BookDao? bookDao;
  final ReadRecordDao? readRecordDao;
  final HighlightDao? highlightDao;
  final BookSourceDao? bookSourceDao;
  final RecommendationSettings _settings;
  final RecommendationSearchGateway? gateway;
  final RecommendationAiReranker? aiReranker;
  final TasteProfileBuilder _profileBuilder;
  final RecommendationRanker _ranker;
  final DateTime Function() _now;
  final Duration cacheTtl;
  final int maxSources;
  final int maxSearchSeeds;
  final int maxEnrich;
  final int resultLimit;
  final Duration totalSearchLimit;
  final Duration exploreTimeLimit;
  final Duration enrichTimeout;
  int _runCounter = 0;

  RecommendationDao get _dao => recommendationDao ?? getIt<RecommendationDao>();
  BookDao get _books => bookDao ?? getIt<BookDao>();
  ReadRecordDao get _reads => readRecordDao ?? getIt<ReadRecordDao>();
  HighlightDao get _highlights => highlightDao ?? getIt<HighlightDao>();
  BookSourceDao get _sources => bookSourceDao ?? getIt<BookSourceDao>();
  RecommendationSearchGateway get _searchGateway =>
      gateway ?? DefaultRecommendationSearchGateway();
  RecommendationAiReranker get _reranker =>
      aiReranker ?? DefaultRecommendationAiReranker();

  Future<_MemoryData> _loadMemory() async {
    final booksFuture = _books.getAll();
    final readsFuture = _reads.getAll();
    final statusesFuture = _dao.getAllStatuses();
    final feedbackFuture = _dao.getAllFeedback();
    final highlightsFuture = _highlights.getAll();
    return _MemoryData(
      books: await booksFuture,
      readRecords: await readsFuture,
      statuses: await statusesFuture,
      feedback: await feedbackFuture,
      highlights: await highlightsFuture,
    );
  }

  Future<TasteProfile> _profileFrom(_MemoryData data) async {
    final bootstrapCategories = await _settings.bootstrapCategories();
    final bootstrapAuthors = await _settings.bootstrapAuthors();
    return _profileBuilder.build(
      TasteBuildInput(
        books: data.books,
        readRecords: data.readRecords,
        statuses: data.statuses,
        feedback: data.feedback,
        highlights: data.highlights,
        bootstrapCategories: bootstrapCategories,
        bootstrapAuthors: bootstrapAuthors,
      ),
      now: _now(),
    );
  }

  Future<TasteProfile> buildProfile() async =>
      _profileFrom(await _loadMemory());

  Future<RecommendationSnapshot> load() async {
    final data = await _loadMemory();
    final profile = await _profileFrom(data);
    final cache = await _dao.loadLatestRun();
    final settingsOn = await _settings.aiRerankEnabled();
    return _snapshot(
      profile: profile,
      cache: cache,
      aiRerankEnabled: settingsOn,
    );
  }

  RecommendationSnapshot _snapshot({
    required TasteProfile profile,
    required RecommendationCache? cache,
    required bool aiRerankEnabled,
  }) {
    final nowMs = _now().millisecondsSinceEpoch;
    final expired =
        cache == null || cache.run.expiresAt.millisecondsSinceEpoch <= nowMs;
    final profileDirty = cache == null || cache.run.profileHash != profile.hash;
    final aiSettingChanged =
        cache == null || cache.run.aiRerankEnabled != aiRerankEnabled;
    return RecommendationSnapshot(
      profile: profile,
      cache: cache,
      seeds: profile.seeds(max: maxSearchSeeds),
      aiRerankEnabled: aiRerankEnabled,
      expired: expired,
      profileDirty: profileDirty,
      aiSettingChanged: aiSettingChanged,
    );
  }

  /// 只有快取過期、偏好改過、AI 設定換過，或使用者要求時才真的搜尋。
  Future<RecommendationSnapshot> refresh({bool force = false}) async {
    final data = await _loadMemory();
    final profile = await _profileFrom(data);
    final cache = await _dao.loadLatestRun();
    final settingsOn = await _settings.aiRerankEnabled();
    final current = _snapshot(
      profile: profile,
      cache: cache,
      aiRerankEnabled: settingsOn,
    );
    if (!force && current.cacheValid) return current;

    final seeds = current.seeds;
    if (seeds.isEmpty) throw const RecommendationNoSeedsException();

    final allSources = await _sources.getAll();
    final sources = selectRecommendationSources(allSources, limit: maxSources);
    if (sources.isEmpty) throw const RecommendationNoSourcesException();
    final sourcesByUrl = {
      for (final source in sources) source.bookSourceUrl: source,
    };

    final search = await _searchGateway.search(
      seeds: seeds,
      sources: sources,
      timeLimit: totalSearchLimit,
    );
    List<SearchBook> explored = const [];
    try {
      explored = await _searchGateway.explore(
        sources: sources,
        timeLimit: exploreTimeLimit,
      );
    } catch (_) {
      // 探索只是補充，失敗不影響以偏好找書的結果。
    }
    if (search.allFailed && explored.isEmpty) {
      throw const RecommendationNetworkException();
    }
    final merged = mergeCandidates([...search.books, ...explored]);
    final exclusions = RecommendationExclusions.from(
      books: data.books,
      readRecords: data.readRecords,
      statuses: data.statuses,
      feedback: data.feedback,
    );

    var ranked = _ranker.rank(
      profile: profile,
      candidates: merged,
      sources: sourcesByUrl,
      exclusions: exclusions,
      limit: maxEnrich,
    );
    ranked = await _enrichTop(ranked, sourcesByUrl);
    if (ranked.isNotEmpty) {
      ranked = _ranker.rank(
        profile: profile,
        candidates: [for (final candidate in ranked) candidate.book],
        sources: sourcesByUrl,
        exclusions: exclusions,
        limit: resultLimit,
      );
    }

    String? aiModel;
    String? aiError;
    if (settingsOn && ranked.isNotEmpty) {
      try {
        final limited = ranked
            .take(AiRerankPrompt.maxCandidates)
            .toList(growable: false);
        final result = await _reranker.rerank(
          profile: profile,
          candidates: limited,
        );
        if (result == null || result.entries.isEmpty) {
          aiError = 'AI 沒有給出可用的排序，先用本機排序';
        } else {
          aiModel = result.model;
          ranked = applyAiRerank(local: limited, result: result);
        }
      } catch (error) {
        aiError = error is AiRerankException ? error.message : 'AI 重排失敗，先用本機排序';
      }
    }

    final now = _now();
    final runId = '${now.microsecondsSinceEpoch}-${_runCounter++}';
    final run = RecommendationRun(
      id: runId,
      createdAt: now,
      expiresAt: now.add(cacheTtl),
      profileHash: profile.hash,
      profileJson: jsonEncode(profile.toJson()),
      seedsJson: jsonEncode([for (final seed in seeds) seed.toJson()]),
      aiRerankEnabled: settingsOn,
      aiModel: aiModel,
      aiError: aiError,
    );
    final drafts = <RecommendationItemDraft>[
      for (var i = 0; i < ranked.length; i++) ranked[i].toDraft(i + 1),
    ];
    await _dao.saveRun(
      id: run.id,
      createdAt: run.createdAt,
      expiresAt: run.expiresAt,
      profileHash: run.profileHash,
      profileJson: run.profileJson,
      seedsJson: run.seedsJson,
      aiRerankEnabled: run.aiRerankEnabled,
      aiModel: run.aiModel,
      aiError: run.aiError,
      items: drafts,
    );
    final saved = await _dao.loadLatestRun();
    return _snapshot(
      profile: profile,
      cache: saved,
      aiRerankEnabled: settingsOn,
    );
  }

  Future<List<RankedCandidate>> _enrichTop(
    List<RankedCandidate> ranked,
    Map<String, BookSource> sourcesByUrl,
  ) async {
    if (ranked.isEmpty) return ranked;
    final queue = List<RankedCandidate>.of(ranked.take(maxEnrich));
    final enriched = <String, SearchBook>{};
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final candidate = queue.removeAt(0);
        final book = candidate.book;
        final source =
            sourcesByUrl[book.origin] ?? _firstSource(book, sourcesByUrl);
        if (source == null) continue;
        try {
          final result = await _searchGateway
              .enrich(book, source)
              .timeout(enrichTimeout);
          enriched[candidate.bookKey] = result;
        } catch (_) {
          // 補不到詳情就用清單的資料。
        }
      }
    }

    final workers = queue.length < 4 ? queue.length : 4;
    await Future.wait([for (var i = 0; i < workers; i++) worker()]);
    if (enriched.isEmpty) return ranked;
    return [
      for (final candidate in ranked)
        if (enriched[candidate.bookKey] case final book?)
          candidate.copyWith(book: book)
        else
          candidate,
    ];
  }

  static BookSource? _firstSource(
    SearchBook book,
    Map<String, BookSource> sourcesByUrl,
  ) {
    for (final origin in book.origins) {
      final source = sourcesByUrl[origin];
      if (source != null) return source;
    }
    return null;
  }
}
