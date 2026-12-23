import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:night_reader/core/ai_extract/found_book.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/recommendation_dao.dart';
import 'package:night_reader/core/di/injection.dart';
import 'package:night_reader/core/engine/app_event_bus.dart';
import 'package:night_reader/core/models/recommendation/reading_status.dart';
import 'package:night_reader/core/models/recommendation/recommendation_models.dart';
import 'package:night_reader/core/models/recommendation/taste_profile.dart';
import 'package:night_reader/core/recommendation/recommendation_service.dart';
import 'package:night_reader/core/recommendation/recommendation_settings.dart';
import 'package:night_reader/features/recommendation/widgets/recommendation_helpers.dart';

/// 推薦頁的狀態：載入快取、按需要重新找書、即時套用回饋、加入書架。
class RecommendationProvider extends ChangeNotifier {
  RecommendationProvider({
    RecommendationService? service,
    RecommendationDao? recommendationDao,
    RecommendationSettings? settings,
    BookDao? bookDao,
    DateTime Function()? now,
  }) : _serviceOverride = service,
       _daoOverride = recommendationDao,
       _settings = settings ?? RecommendationSettings(),
       _bookDaoOverride = bookDao,
       _now = now ?? DateTime.now;

  final RecommendationService? _serviceOverride;
  final RecommendationDao? _daoOverride;
  final RecommendationSettings _settings;
  final BookDao? _bookDaoOverride;
  final DateTime Function() _now;

  RecommendationService get _service =>
      _serviceOverride ?? RecommendationService(recommendationDao: _dao);
  RecommendationDao get _dao => _daoOverride ?? getIt<RecommendationDao>();
  BookDao get _bookDao => _bookDaoOverride ?? getIt<BookDao>();

  TasteProfile? _profile;
  List<RecommendationItem> _items = const [];
  RecommendationRun? _run;
  List<RecommendationSeed> _seeds = const [];
  final Set<String> _liked = {};
  final Set<String> _notInterested = {};
  final Set<String> _addedToShelf = {};

  bool _loading = true;
  bool _refreshing = false;
  bool _offline = false;
  bool _pendingRefresh = false;
  bool _stale = false;
  bool _profileDirty = false;
  bool _aiRerankEnabled = false;
  bool _coldStart = false;
  bool _started = false;
  String? _error;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  TasteProfile? get profile => _profile;
  List<RecommendationItem> get items => _items;
  RecommendationRun? get run => _run;
  List<RecommendationSeed> get seeds => _seeds;
  bool get loading => _loading;
  bool get refreshing => _refreshing;
  bool get offline => _offline;
  bool get pendingRefresh => _pendingRefresh;
  bool get stale => _stale;
  bool get profileDirty => _profileDirty;
  bool get aiRerankEnabled => _aiRerankEnabled;
  bool get coldStart => _coldStart;
  String? get error => _error;
  DateTime? get lastUpdatedAt => _run?.createdAt;
  bool get canRefresh => !_loading && !_refreshing && !_offline;
  bool get aiFallback =>
      _run?.aiRerankEnabled == true && (_run?.aiError?.isNotEmpty ?? false);
  String? get aiError => _run?.aiError;
  bool isLiked(RecommendationItem item) => _liked.contains(item.recordName);
  bool isAdded(RecommendationItem item) =>
      _addedToShelf.contains(item.recordName);

  Future<void> init() async {
    if (_started) return;
    _started = true;
    await _reload();
  }

  Future<void> _reload() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      await _loadFeedbackFlags();
      final snapshot = await _service.load();
      _apply(snapshot);
      _loading = false;
      _notify();
      if (!_coldStart && snapshot.needsRefresh && !_offline) {
        unawaited(refresh());
      }
    } catch (error) {
      _loading = false;
      _error = '讀取推薦失敗';
      _notify();
    }
  }

  Future<void> _loadFeedbackFlags() async {
    final entries = await _dao.getAllFeedback();
    _liked.clear();
    _notInterested.clear();
    _addedToShelf.clear();
    for (final entry in entries) {
      switch (entry.action) {
        case RecommendationFeedbackAction.like:
          _liked.add(entry.recordName);
        case RecommendationFeedbackAction.notInterested:
          _notInterested.add(entry.recordName);
        case RecommendationFeedbackAction.addedToShelf:
          _addedToShelf.add(entry.recordName);
      }
    }
  }

  void _apply(RecommendationSnapshot snapshot) {
    _profile = snapshot.profile;
    _seeds = snapshot.seeds;
    _run = snapshot.run;
    _aiRerankEnabled = snapshot.aiRerankEnabled;
    _stale = snapshot.needsRefresh;
    _profileDirty = snapshot.profileDirty;
    _items = [
      for (final item in snapshot.items)
        if (!_notInterested.contains(item.recordName)) item,
    ];
    _coldStart = snapshot.seeds.isEmpty && _items.isEmpty;
  }

  /// 使用者按重新整理（或在偏好變更後要求重新產生）。
  Future<void> refresh({bool userRequested = false}) async {
    if (_refreshing) return;
    if (_offline && !userRequested) return;
    _refreshing = true;
    _error = null;
    _pendingRefresh = false;
    _notify();
    try {
      final snapshot = await _service.refresh(force: userRequested);
      _offline = false;
      _apply(snapshot);
    } on RecommendationNetworkException {
      _offline = true;
      _pendingRefresh = true;
      if (_items.isEmpty) {
        _error = '目前離線，連上網路後再試';
      }
    } on RecommendationNoSeedsException {
      _coldStart = true;
      _stale = false;
    } on RecommendationNoSourcesException {
      _error = '目前沒有可搜尋的書源';
    } catch (_) {
      _error = '推薦整理失敗，請稍後再試';
    } finally {
      _refreshing = false;
      _notify();
    }
  }

  /// App 回到前景時，如果離線時有排隊的重新整理就再試一次。
  Future<void> onAppResumed() async {
    if (!_offline && !_pendingRefresh) return;
    final hadItems = _items.isNotEmpty;
    _offline = false;
    await refresh(userRequested: true);
    if (!hadItems && _items.isNotEmpty) _notify();
  }

  /// 從設定頁回來後重讀 AI 重排設定與快取；設定變了就在背景重新整理。
  Future<void> reloadAfterSettingsChange() async {
    try {
      final snapshot = await _service.load();
      _apply(snapshot);
      _notify();
      if (!_coldStart && snapshot.needsRefresh && !_offline) {
        unawaited(refresh());
      }
    } catch (_) {
      // 讀不到就維持目前畫面。
    }
  }

  Future<void> saveBootstrap({
    required List<String> categories,
    required List<String> authors,
  }) async {
    await _settings.saveBootstrap(categories: categories, authors: authors);
    final snapshot = await _service.load();
    _apply(snapshot);
    _coldStart = false;
    _notify();
    await refresh(userRequested: true);
  }

  Future<void> _rebuildProfileAfterFeedback() async {
    final profile = await _service.buildProfile();
    _profile = profile;
    _seeds = profile.seeds();
    _stale = true;
    _profileDirty = true;
  }

  Future<void> toggleLike(RecommendationItem item) async {
    final recordName = item.recordName;
    if (_liked.contains(recordName)) {
      await _dao.removeFeedback(recordName, RecommendationFeedbackAction.like);
      _liked.remove(recordName);
    } else {
      await _dao.setFeedback(
        recordName: recordName,
        bookUrl: item.bookUrl,
        bookName: item.title,
        author: item.author,
        kind: item.kind,
        action: RecommendationFeedbackAction.like,
        now: _now(),
      );
      _liked.add(recordName);
    }
    await _rebuildProfileAfterFeedback();
    _notify();
  }

  Future<void> markNotInterested(RecommendationItem item) async {
    final recordName = item.recordName;
    await _dao.setFeedback(
      recordName: recordName,
      bookUrl: item.bookUrl,
      bookName: item.title,
      author: item.author,
      kind: item.kind,
      action: RecommendationFeedbackAction.notInterested,
      now: _now(),
    );
    _notInterested.add(recordName);
    _liked.remove(recordName);
    _items = [
      for (final value in _items)
        if (value != item) value,
    ];
    await _rebuildProfileAfterFeedback();
    _notify();
  }

  Future<void> addToShelf(RecommendationItem item) async {
    final searchBook = searchBookOfItem(item);
    final book = prepareFoundBook(searchBook);
    await writeFoundBookToShelf(_bookDao, book);
    await _dao.setFeedback(
      recordName: item.recordName,
      bookUrl: item.bookUrl,
      bookName: item.title,
      author: item.author,
      kind: item.kind,
      action: RecommendationFeedbackAction.addedToShelf,
      now: _now(),
    );
    _addedToShelf.add(item.recordName);
    AppEventBus().fire(AppEventBus.upBookshelf);
    await _rebuildProfileAfterFeedback();
    _notify();
  }
}
