import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/dao/chapter_dao.dart';
import 'package:night_reader/core/database/dao/reader_chapter_content_dao.dart';
import 'package:night_reader/core/di/injection.dart';
import 'package:night_reader/core/engine/web_book/cover_meta_fallback.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/book/book_classification.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source_switch/source_switch_service.dart';
import 'package:night_reader/core/storage/book_cover_storage_service.dart';
import 'package:night_reader/core/storage/reader_chapter_content_store.dart';
import 'package:night_reader/core/taxonomy/book_status_inference.dart';
import 'package:night_reader/shared/widgets/book/default_book_cover.dart';

import 'book_preflight_service.dart';
import 'book_title_validator.dart';
import 'shelf_audit_report.dart';

class ShelfAuditFixOutcome {
  const ShelfAuditFixOutcome({
    required this.fixed,
    required this.message,
    this.entry,
    this.book,
    this.bookUrl,
  });

  final bool fixed;
  final String message;
  final ShelfAuditEntry? entry;
  final Book? book;
  final String? bookUrl;
}

class ShelfAuditBulkRepairResult {
  const ShelfAuditBulkRepairResult({
    required this.report,
    required this.fixedCount,
    required this.failedCount,
    required this.outcomes,
    this.cancelled = false,
  });

  final ShelfAuditReport report;
  final int fixedCount;
  final int failedCount;
  final List<ShelfAuditFixOutcome> outcomes;
  final bool cancelled;
  int get total => outcomes.length;
}

typedef ShelfAuditCachedChapters = Future<List<BookChapter>> Function(
  String bookUrl,
);
typedef ShelfAuditCachedContent = Future<String?> Function(
  Book book,
  BookChapter chapter,
);
typedef ShelfAuditSwitchSource = Future<bool> Function(
  Book book,
  PreflightResult result,
);

class _LocalChecks {
  _LocalChecks({
    required this.problems,
    required this.source,
    this.repairedTitle,
  });
  final List<ShelfAuditProblem> problems;
  final BookSource? source;
  final String? repairedTitle;
}

class _PendingBook {
  _PendingBook(this.book, this.local, this.ignored);
  final Book book;
  final _LocalChecks local;
  final bool ignored;
}

class ShelfAuditService {
  ShelfAuditService({
    BookDao? bookDao,
    Future<BookSource?> Function(String origin)? sourceByUrl,
    Future<List<BookSource>> Function()? enabledSources,
    BookPreflightService? preflight,
    ShelfAuditStore? store,
    DateTime Function()? now,
    ShelfAuditCachedChapters? cachedChapters,
    ShelfAuditCachedContent? cachedFirstChapterContent,
    BookCoverStorageService? coverStorage,
    Future<Uint8List?> Function(Book book)? fallbackCoverBytes,
    ShelfAuditSwitchSource? switchSource,
    this.concurrency = 6,
    this.recentThreshold = const Duration(hours: 12),
    this.bookTimeout = const Duration(seconds: 30),
    this.repairTimeout = const Duration(seconds: 45),
    this.pausePollInterval = const Duration(milliseconds: 50),
    this.persistInterval = const Duration(milliseconds: 300),
  }) : _bookDao = bookDao ?? getIt<BookDao>(),
       _sourceByUrl = sourceByUrl,
       _enabledSources = enabledSources,
       _preflight =
           preflight ??
           BookPreflightService(
             sourceByUrl: sourceByUrl,
             enabledSources: enabledSources,
           ),
       _store = store ?? _defaultStore(),
       _now = now ?? DateTime.now,
       _cachedChapters = cachedChapters ?? _defaultCachedChapters,
       _cachedContent = cachedFirstChapterContent ?? _defaultCachedContent,
       _coverStorage = coverStorage ?? BookCoverStorageService(),
       _fallbackCoverBytes = fallbackCoverBytes ?? _defaultFallbackCoverBytes,
       _switchSource = switchSource ?? _defaultSwitchSource;

  static ShelfAuditStore _defaultStore() {
    if (getIt.isRegistered<SharedPreferences>()) {
      return PrefsShelfAuditStore(prefs: getIt<SharedPreferences>());
    }
    return MemoryShelfAuditStore();
  }

  static Future<List<BookChapter>> _defaultCachedChapters(
    String bookUrl,
  ) async {
    if (!getIt.isRegistered<ChapterDao>()) return const <BookChapter>[];
    try {
      return await getIt<ChapterDao>().getByBook(bookUrl);
    } catch (_) {
      return const <BookChapter>[];
    }
  }

  static Future<String?> _defaultCachedContent(
    Book book,
    BookChapter chapter,
  ) async {
    try {
      if (getIt.isRegistered<BookDao>()) {
        final contentDao = ReaderChapterContentDao(
          getIt<BookDao>().appDatabase,
        );
        final key = ReaderChapterContentStore.contentKeyFor(
          book: book,
          chapter: chapter,
        );
        final entry = await contentDao.getEntry(contentKey: key);
        if (entry != null && entry.isReady && entry.hasDisplayContent) {
          return entry.content;
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<Uint8List?> _defaultFallbackCoverBytes(Book book) async {
    try {
      return await DefaultBookCover.renderPng(
        book.name,
        width: 600,
        height: 900,
        kind: book.bookKind,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<bool> _defaultSwitchSource(
    Book book,
    PreflightResult result,
  ) async {
    final candidate = result.candidate;
    if (candidate == null) return false;
    final switcher = SourceSwitchService();
    final prepared = await switcher.prepareSwitch(
      book,
      candidate,
      targetChapterIndex: book.chapterIndex,
      targetChapterTitle: book.durChapterTitle,
      toc: SourceToc(result.book, result.chapters),
    );
    return switcher.commitSwitch(book, prepared);
  }

  final BookDao _bookDao;
  final Future<BookSource?> Function(String origin)? _sourceByUrl;
  final Future<List<BookSource>> Function()? _enabledSources;
  final BookPreflightService _preflight;
  final ShelfAuditStore _store;
  final DateTime Function() _now;
  final ShelfAuditCachedChapters _cachedChapters;
  final ShelfAuditCachedContent _cachedContent;
  final BookCoverStorageService _coverStorage;
  final Future<Uint8List?> Function(Book book) _fallbackCoverBytes;
  final ShelfAuditSwitchSource _switchSource;

  final int concurrency;
  final Duration recentThreshold;
  final Duration bookTimeout;
  final Duration repairTimeout;
  final Duration pausePollInterval;
  final Duration persistInterval;

  static const BookTitleValidator _titleValidator = BookTitleValidator();
  final Map<String, Future<ShelfAuditEntry>> _inFlightAudit =
      <String, Future<ShelfAuditEntry>>{};
  final Map<String, Future<ShelfAuditFixOutcome>> _inFlightRepair =
      <String, Future<ShelfAuditFixOutcome>>{};

  ShelfAuditReport? _pendingPersist;
  Future<void> _persistChain = Future<void>.value();
  Timer? _persistTimer;

  void _schedulePersist(ShelfAuditReport report) {
    _pendingPersist = report;
    _persistTimer ??= Timer(persistInterval, () {
      _persistTimer = null;
      _enqueuePendingPersist();
    });
  }

  void _enqueuePendingPersist() {
    final next = _pendingPersist;
    if (next == null) return;
    _pendingPersist = null;
    _persistChain = _persistChain.then((_) async {
      try {
        await _store.saveReport(next);
      } catch (_) {}
    });
  }

  Future<void> _flushPersist() async {
    _persistTimer?.cancel();
    _persistTimer = null;
    _enqueuePendingPersist();
    try {
      await _persistChain;
    } catch (_) {}
    if (_pendingPersist != null) {
      _enqueuePendingPersist();
      try {
        await _persistChain;
      } catch (_) {}
    }
  }

  Future<BookSource?> _sourceFor(String origin) async {
    if (_sourceByUrl != null) return _sourceByUrl(origin);
    if (!getIt.isRegistered<BookSourceDao>()) return null;
    return getIt<BookSourceDao>().getByUrl(origin);
  }

  Future<List<BookSource>> _enabled() async {
    if (_enabledSources != null) return _enabledSources();
    if (!getIt.isRegistered<BookSourceDao>()) return const <BookSource>[];
    return getIt<BookSourceDao>().getEnabled();
  }

  Future<void> _waitForTurn(
    bool Function()? isCancelled,
    bool Function()? isPaused,
  ) async {
    while (isPaused?.call() == true && isCancelled?.call() != true) {
      await Future<void>.delayed(pausePollInterval);
    }
  }

  Future<List<BookSource>> enabledSourcesSnapshot() => _enabled();

  Future<ShelfAuditReport> auditAll({
    void Function(int done, int total)? onProgress,
    void Function(ShelfAuditReport report)? onReport,
    bool Function()? isCancelled,
    bool Function()? isPaused,
    bool forceRecheck = false,
  }) async {
    final startedAt = _now().millisecondsSinceEpoch;
    final books = await _bookDao.getInBookshelf();
    final ignored = await _store.loadIgnored();
    final previous = forceRecheck ? null : await _store.loadReport();
    final previousByUrl = <String, ShelfAuditEntry>{
      if (previous != null)
        for (final entry in previous.entries) entry.bookUrl: entry,
    };
    final entriesByUrl = <String, ShelfAuditEntry>{};
    var completed = 0;

    ShelfAuditReport partial() => ShelfAuditReport(
      startedAt: startedAt,
      finishedAt: _now().millisecondsSinceEpoch,
      total: books.length,
      entries: books
          .map((book) => entriesByUrl[book.bookUrl])
          .whereType<ShelfAuditEntry>()
          .toList(),
    );

    void emit(ShelfAuditEntry entry) {
      entriesByUrl[entry.bookUrl] = entry;
      completed += 1;
      onProgress?.call(completed, books.length);
      final report = partial();
      _schedulePersist(report);
      onReport?.call(report);
    }

    final pending = <_PendingBook>[];
    final nowMs = _now().millisecondsSinceEpoch;
    for (final book in books) {
      if (isCancelled?.call() == true) break;
      await _waitForTurn(isCancelled, isPaused);
      if (isCancelled?.call() == true) break;
      final local = await _localChecks(book);
      final prior = previousByUrl[book.bookUrl];
      if (prior != null &&
          !forceRecheck &&
          _canReuseRecent(prior, book, nowMs)) {
        emit(_reuseRecent(prior, book, local, ignored));
        continue;
      }
      if (book.isLocal || local.source == null || !local.source!.enabled) {
        emit(_entryFromLocal(book, local, ignored.contains(book.bookUrl)));
        continue;
      }
      pending.add(_PendingBook(book, local, ignored.contains(book.bookUrl)));
    }

    if (pending.isNotEmpty && isCancelled?.call() != true) {
      var nextIndex = 0;
      Future<void> worker() async {
        while (true) {
          await _waitForTurn(isCancelled, isPaused);
          if (isCancelled?.call() == true) return;
          if (nextIndex >= pending.length) return;
          final item = pending[nextIndex++];
          final entry = await _auditNetworkBook(
            item,
            useCaches: !forceRecheck,
            isCancelled: isCancelled,
            isPaused: isPaused,
          );
          if (entry == null || isCancelled?.call() == true) return;
          emit(entry);
        }
      }

      final workers = concurrency < 1
          ? 1
          : (concurrency > pending.length ? pending.length : concurrency);
      await Future.wait([for (var i = 0; i < workers; i++) worker()]);
    }

    final report = ShelfAuditReport(
      startedAt: startedAt,
      finishedAt: _now().millisecondsSinceEpoch,
      total: books.length,
      entries: books
          .map((book) => entriesByUrl[book.bookUrl])
          .whereType<ShelfAuditEntry>()
          .toList(),
    );
    _schedulePersist(report);
    await _flushPersist();
    onReport?.call(report);
    return report;
  }

  Future<ShelfAuditEntry> auditBook(
    Book book, {
    bool ignored = false,
    bool forceRecheck = false,
  }) {
    final existing = _inFlightAudit[book.bookUrl];
    if (existing != null) return existing;
    final future = _auditBookInternal(
      book,
      ignored: ignored,
      forceRecheck: forceRecheck,
      useCaches: !forceRecheck,
    );
    _inFlightAudit[book.bookUrl] = future;
    return future.whenComplete(() {
      if (identical(_inFlightAudit[book.bookUrl], future)) {
        _inFlightAudit.remove(book.bookUrl);
      }
    });
  }

  Future<ShelfAuditEntry> _auditBookInternal(
    Book book, {
    required bool ignored,
    required bool forceRecheck,
    required bool useCaches,
    CancelToken? cancelToken,
  }) async {
    final stopwatch = Stopwatch()..start();
    final local = await _localChecks(book);
    if (book.isLocal || local.source == null || !local.source!.enabled) {
      return _entryFromLocal(book, local, ignored, stopwatch: stopwatch);
    }
    final entry = await _auditNetworkBook(
      _PendingBook(book, local, ignored),
      useCaches: useCaches,
      cancelToken: cancelToken,
      stopwatch: stopwatch,
    );
    return entry ?? _entryFromLocal(book, local, ignored, stopwatch: stopwatch);
  }

  bool _canReuseRecent(ShelfAuditEntry prior, Book book, int nowMs) {
    if (recentThreshold <= Duration.zero) return false;
    if (prior.checkedAt <= 0) return false;
    final age = nowMs - prior.checkedAt;
    if (age < 0 || age > recentThreshold.inMilliseconds) return false;
    if (prior.name != book.name ||
        prior.author != book.author ||
        prior.originName != book.originName) {
      return false;
    }
    return true;
  }

  ShelfAuditEntry _reuseRecent(
    ShelfAuditEntry prior,
    Book book,
    _LocalChecks local,
    Set<String> ignored,
  ) {
    final remoteProblems = <ShelfAuditProblem>[];
    for (final problem in prior.problems) {
      if (_isRemoteKind(problem.kind)) {
        remoteProblems.add(_reusedProblem(problem));
      } else if (problem.kind == ShelfAuditIssue.repairableTitle &&
          prior.repairedTitle != null &&
          prior.repairedTitle != book.name.trim() &&
          !local.problems.any(
            (item) =>
                item.kind == ShelfAuditIssue.repairableTitle ||
                item.kind == ShelfAuditIssue.invalidTitle,
          )) {
        remoteProblems.add(_reusedProblem(problem));
      }
    }
    return ShelfAuditEntry(
      bookUrl: book.bookUrl,
      name: book.name,
      author: book.author,
      originName: book.originName,
      checkedAt: prior.checkedAt,
      problems: [...local.problems, ...remoteProblems],
      repairedTitle: local.repairedTitle ?? prior.repairedTitle,
      ignored: ignored.contains(book.bookUrl),
      suggestedSourceName: prior.suggestedSourceName,
      durationMs: 0,
    );
  }

  ShelfAuditProblem _reusedProblem(ShelfAuditProblem problem) =>
      ShelfAuditProblem(
        kind: problem.kind,
        message: problem.message,
        severity: problem.severity,
        canAutoFix: true,
        canChangeSource: problem.canChangeSource,
      );

  bool _isRemoteKind(ShelfAuditIssue kind) => switch (kind) {
    ShelfAuditIssue.detailFailed ||
    ShelfAuditIssue.tocFailed ||
    ShelfAuditIssue.tocEmpty ||
    ShelfAuditIssue.chapterFailed ||
    ShelfAuditIssue.contentEmpty ||
    ShelfAuditIssue.contentUnusable ||
    ShelfAuditIssue.loginRequired ||
    ShelfAuditIssue.paywall ||
    ShelfAuditIssue.antiTheft ||
    ShelfAuditIssue.wrongBook ||
    ShelfAuditIssue.garbled ||
    ShelfAuditIssue.network => true,
    _ => false,
  };

  Future<_LocalChecks> _localChecks(Book book) async {
    final problems = <ShelfAuditProblem>[];
    final validation = _titleValidator.validate(book.name);
    String? repairedTitle;
    if (!validation.isValid) {
      problems.add(
        ShelfAuditProblem(
          kind: ShelfAuditIssue.invalidTitle,
          message: validation.reason,
          canAutoFix: true,
        ),
      );
    } else if (validation.repaired != book.name.trim() ||
        validation.issues.isNotEmpty) {
      repairedTitle = validation.repaired;
      problems.add(
        ShelfAuditProblem(
          kind: ShelfAuditIssue.repairableTitle,
          message: '書名格式異常，可自動修正為「${validation.repaired}」',
          severity: ShelfAuditSeverity.warning,
          canAutoFix: true,
        ),
      );
    }
    BookSource? source;
    if (!book.isLocal) {
      if (!_hasCover(book)) {
        problems.add(
          const ShelfAuditProblem(
            kind: ShelfAuditIssue.coverMissing,
            message: '缺少封面',
            severity: ShelfAuditSeverity.warning,
            canAutoFix: true,
          ),
        );
      }
      if (!_hasMetadata(book)) {
        problems.add(
          const ShelfAuditProblem(
            kind: ShelfAuditIssue.metadataMissing,
            message: '缺少簡介、字數或連載狀態',
            severity: ShelfAuditSeverity.warning,
            canAutoFix: true,
          ),
        );
      }
      source = await _sourceFor(book.origin);
      if (source == null) {
        problems.add(
          const ShelfAuditProblem(
            kind: ShelfAuditIssue.sourceMissing,
            message: '找不到原本的書源',
            canAutoFix: true,
          ),
        );
      } else if (!source.enabled) {
        problems.add(
          const ShelfAuditProblem(
            kind: ShelfAuditIssue.sourceDisabled,
            message: '書源已停用',
            canAutoFix: true,
          ),
        );
      }
    }
    return _LocalChecks(
      problems: problems,
      source: source,
      repairedTitle: repairedTitle,
    );
  }

  ShelfAuditEntry _entryFromLocal(
    Book book,
    _LocalChecks local,
    bool ignored, {
    Stopwatch? stopwatch,
  }) => ShelfAuditEntry(
    bookUrl: book.bookUrl,
    name: book.name,
    author: book.author,
    originName: book.originName,
    checkedAt: _now().millisecondsSinceEpoch,
    problems: local.problems,
    repairedTitle: local.repairedTitle,
    ignored: ignored,
    durationMs: stopwatch?.elapsedMilliseconds ?? 0,
  );

  Future<ShelfAuditEntry?> _auditNetworkBook(
    _PendingBook item, {
    required bool useCaches,
    CancelToken? cancelToken,
    Stopwatch? stopwatch,
    bool Function()? isCancelled,
    bool Function()? isPaused,
  }) async {
    final book = item.book;
    final source = item.local.source!;
    final watch = stopwatch ?? (Stopwatch()..start());
    final cachedChapters = useCaches
        ? await _safeCachedChapters(book.bookUrl)
        : const <BookChapter>[];
    final firstCached = firstReadableChapter(cachedChapters);
    final cachedContent = useCaches && firstCached != null
        ? await _safeCachedContent(book, firstCached)
        : null;
    final token = cancelToken ?? CancelToken();
    final result = await _checkWithBudget(
      source: source,
      book: book,
      cachedChapters: cachedChapters,
      cachedContent: cachedContent,
      useCaches: useCaches,
      token: token,
      isCancelled: isCancelled,
    );
    if (result == null) return null;

    final problems = <ShelfAuditProblem>[...item.local.problems];
    var repairedTitle = item.local.repairedTitle;
    if (!result.ok) {
      final mapped = _mapPreflightFailure(result.failure);
      final duplicateTitle =
          mapped == ShelfAuditIssue.invalidTitle &&
          problems.any(
            (problem) => problem.kind == ShelfAuditIssue.invalidTitle,
          );
      if (!duplicateTitle) {
        problems.add(
          ShelfAuditProblem(
            kind: mapped,
            message: result.reason ?? result.displayReason,
            canAutoFix: true,
          ),
        );
      }
    } else if (repairedTitle == null &&
        result.book.name.trim().isNotEmpty &&
        result.book.name.trim() != book.name.trim()) {
      repairedTitle = result.book.name.trim();
      problems.add(
        ShelfAuditProblem(
          kind: ShelfAuditIssue.repairableTitle,
          message: '來源詳情書名為「$repairedTitle」，可自動修正',
          severity: ShelfAuditSeverity.warning,
          canAutoFix: true,
        ),
      );
    }
    return ShelfAuditEntry(
      bookUrl: book.bookUrl,
      name: book.name,
      author: book.author,
      originName: book.originName,
      checkedAt: _now().millisecondsSinceEpoch,
      problems: problems,
      repairedTitle: repairedTitle,
      ignored: item.ignored,
      durationMs: watch.elapsedMilliseconds,
    );
  }

  Future<List<BookChapter>> _safeCachedChapters(String bookUrl) async {
    try {
      return await _cachedChapters(bookUrl);
    } catch (_) {
      return const <BookChapter>[];
    }
  }

  Future<String?> _safeCachedContent(Book book, BookChapter chapter) async {
    try {
      final content = await _cachedContent(book, chapter);
      return content == null || content.trim().isEmpty ? null : content;
    } catch (_) {
      return null;
    }
  }

  static BookChapter? firstReadableChapter(List<BookChapter> chapters) {
    for (final chapter in chapters) {
      if (!chapter.isSkippedWhenReading) return chapter;
    }
    return null;
  }

  Future<PreflightResult?> _checkWithBudget({
    required BookSource source,
    required Book book,
    required List<BookChapter> cachedChapters,
    required String? cachedContent,
    required bool useCaches,
    required CancelToken token,
    bool Function()? isCancelled,
  }) {
    final completer = Completer<PreflightResult?>();
    final timeoutSeconds = bookTimeout.inSeconds > 0
        ? bookTimeout.inSeconds
        : 1;
    final budgetTimer = Timer(bookTimeout, () {
      if (completer.isCompleted) return;
      token.cancel('timeout');
      completer.complete(
        PreflightResult(
          ok: false,
          book: book,
          source: source,
          failure: PreflightFailureKind.network,
          reason: '檢查逾時（$timeoutSeconds 秒）',
        ),
      );
    });
    Timer? cancelTimer;
    if (isCancelled != null) {
      cancelTimer = Timer.periodic(pausePollInterval, (_) {
        if (completer.isCompleted) return;
        if (isCancelled()) {
          token.cancel('cancelled');
          completer.complete(null);
        }
      });
    }
    unawaited(() async {
      try {
        final result = await _preflight.checkSource(
          source,
          book,
          cancelToken: token,
          allowDetailFailure: true,
          cachedChapters: cachedChapters,
          preferCachedDetail: useCaches,
          preferCachedToc: useCaches,
          cachedFirstChapterContent: useCaches ? cachedContent : null,
        );
        if (!completer.isCompleted) completer.complete(result);
      } catch (error) {
        if (!completer.isCompleted) {
          completer.complete(
            PreflightResult(
              ok: false,
              book: book,
              source: source,
              failure: PreflightFailureKind.network,
              reason: '檢查失敗：$error',
            ),
          );
        }
      }
    }());
    return completer.future.whenComplete(() {
      budgetTimer.cancel();
      cancelTimer?.cancel();
    });
  }

  bool _hasCover(Book book) =>
      (book.customCoverLocalPath?.trim().isNotEmpty ?? false) ||
      (book.coverLocalPath?.trim().isNotEmpty ?? false) ||
      (book.customCoverUrl?.trim().isNotEmpty ?? false) ||
      (book.coverUrl?.trim().isNotEmpty ?? false);

  bool _hasMetadata(Book book) =>
      (book.intro?.trim().isNotEmpty ?? false) ||
      (book.customIntro?.trim().isNotEmpty ?? false) ||
      book.wordCountInt != null ||
      (book.wordCount?.trim().isNotEmpty ?? false) ||
      (book.shelfStatus?.trim().isNotEmpty ?? false);

  ShelfAuditIssue _mapPreflightFailure(PreflightFailureKind failure) =>
      switch (failure) {
        PreflightFailureKind.invalidTitle => ShelfAuditIssue.invalidTitle,
        PreflightFailureKind.sourceMissing => ShelfAuditIssue.sourceMissing,
        PreflightFailureKind.sourceDisabled => ShelfAuditIssue.sourceDisabled,
        PreflightFailureKind.detailFailed => ShelfAuditIssue.detailFailed,
        PreflightFailureKind.tocFailed => ShelfAuditIssue.tocFailed,
        PreflightFailureKind.tocEmpty => ShelfAuditIssue.tocEmpty,
        PreflightFailureKind.chapterFailed => ShelfAuditIssue.chapterFailed,
        PreflightFailureKind.contentEmpty => ShelfAuditIssue.contentEmpty,
        PreflightFailureKind.loginRequired => ShelfAuditIssue.loginRequired,
        PreflightFailureKind.paywall => ShelfAuditIssue.paywall,
        PreflightFailureKind.antiTheft => ShelfAuditIssue.antiTheft,
        PreflightFailureKind.wrongBook => ShelfAuditIssue.wrongBook,
        PreflightFailureKind.garbled => ShelfAuditIssue.garbled,
        PreflightFailureKind.network => ShelfAuditIssue.network,
        PreflightFailureKind.allSourcesFailed =>
          ShelfAuditIssue.contentUnusable,
        PreflightFailureKind.contentUnusable => ShelfAuditIssue.contentUnusable,
        PreflightFailureKind.none => ShelfAuditIssue.contentUnusable,
      };

  Future<ShelfAuditFixOutcome> autoFix(
    Book book, {
    ShelfAuditEntry? entry,
    CancelToken? cancelToken,
  }) {
    final existing = _inFlightRepair[book.bookUrl];
    if (existing != null) return existing;
    final future = _autoFixInternal(
      book,
      entry: entry,
      cancelToken: cancelToken,
    );
    _inFlightRepair[book.bookUrl] = future;
    return future.whenComplete(() {
      if (identical(_inFlightRepair[book.bookUrl], future)) {
        _inFlightRepair.remove(book.bookUrl);
      }
    });
  }

  Future<ShelfAuditFixOutcome> _autoFixInternal(
    Book book, {
    ShelfAuditEntry? entry,
    CancelToken? cancelToken,
  }) async {
    final targetEntry =
        entry ??
        await _auditBookInternal(
          book,
          ignored: false,
          forceRecheck: false,
          useCaches: true,
        );
    if (targetEntry.problems.isEmpty) {
      return ShelfAuditFixOutcome(
        fixed: true,
        message: '沒有需要修復的問題',
        entry: targetEntry,
        book: book,
        bookUrl: book.bookUrl,
      );
    }
    final token = cancelToken ?? CancelToken();
    final outcome = await _repairWithBudget(book, targetEntry, token);
    return outcome ?? _failureOutcome(book, targetEntry, '修復已取消');
  }

  Future<ShelfAuditBulkRepairResult> repairAll(
    ShelfAuditReport report, {
    void Function(int done, int total)? onProgress,
    void Function(ShelfAuditReport report)? onReport,
    bool Function()? isCancelled,
    bool Function()? isPaused,
  }) async {
    final books = await _bookDao.getInBookshelf();
    final bookByUrl = <String, Book>{
      for (final book in books) book.bookUrl: book,
    };
    final targets = <ShelfAuditEntry>[];
    final seen = <String>{};
    for (final entry in report.entries) {
      if (entry.ignored || entry.problems.isEmpty) continue;
      if (seen.add(entry.bookUrl)) targets.add(entry);
    }
    final replaced = <String, ShelfAuditEntry>{
      for (final entry in report.entries) entry.bookUrl: entry,
    };
    ShelfAuditReport buildReport() => ShelfAuditReport(
      startedAt: report.startedAt,
      finishedAt: _now().millisecondsSinceEpoch,
      total: report.total,
      entries: [
        for (final entry in report.entries) replaced[entry.bookUrl] ?? entry,
      ],
    );
    final outcomes = <ShelfAuditFixOutcome>[];
    var completed = 0;
    var nextIndex = 0;
    if (targets.isNotEmpty && isCancelled?.call() != true) {
      Future<void> worker() async {
        while (true) {
          await _waitForTurn(isCancelled, isPaused);
          if (isCancelled?.call() == true) return;
          if (nextIndex >= targets.length) return;
          final entry = targets[nextIndex++];
          final book = bookByUrl[entry.bookUrl];
          final ShelfAuditFixOutcome? outcome;
          if (book == null) {
            outcome = _failureOutcomeForEntry(entry, '找不到這本書，無法修復', null);
          } else {
            final token = CancelToken();
            outcome = await _repairWithBudget(
              book,
              entry,
              token,
              isCancelled: isCancelled,
            );
          }
          if (outcome == null) return;
          outcomes.add(outcome);
          replaced[entry.bookUrl] = outcome.entry ?? entry;
          completed += 1;
          onProgress?.call(completed, targets.length);
          final partial = buildReport();
          _schedulePersist(partial);
          onReport?.call(partial);
        }
      }

      final workers = concurrency < 1
          ? 1
          : (concurrency > targets.length ? targets.length : concurrency);
      await Future.wait([for (var i = 0; i < workers; i++) worker()]);
    }
    final finalReport = buildReport();
    _schedulePersist(finalReport);
    await _flushPersist();
    onReport?.call(finalReport);
    return ShelfAuditBulkRepairResult(
      report: finalReport,
      fixedCount: outcomes.where((item) => item.fixed).length,
      failedCount: outcomes.where((item) => !item.fixed).length,
      outcomes: outcomes,
      cancelled: isCancelled?.call() == true,
    );
  }

  Future<ShelfAuditFixOutcome?> _repairWithBudget(
    Book book,
    ShelfAuditEntry entry,
    CancelToken token, {
    bool Function()? isCancelled,
  }) async {
    final completer = Completer<ShelfAuditFixOutcome?>();
    final timeoutSeconds = repairTimeout.inSeconds > 0
        ? repairTimeout.inSeconds
        : 1;
    final budgetTimer = Timer(repairTimeout, () {
      if (completer.isCompleted) return;
      token.cancel('timeout');
      completer.complete(
        _failureOutcome(book, entry, '修復逾時（$timeoutSeconds 秒）'),
      );
    });
    Timer? cancelTimer;
    if (isCancelled != null) {
      cancelTimer = Timer.periodic(pausePollInterval, (_) {
        if (completer.isCompleted) return;
        if (isCancelled()) {
          token.cancel('cancelled');
          completer.complete(null);
        }
      });
    }
    unawaited(() async {
      try {
        final outcome = await _repairBook(book, entry, token);
        if (!completer.isCompleted) completer.complete(outcome);
      } catch (error) {
        if (!completer.isCompleted) {
          completer.complete(_failureOutcome(book, entry, '修復失敗：$error'));
        }
      }
    }());
    try {
      return await completer.future;
    } finally {
      budgetTimer.cancel();
      cancelTimer?.cancel();
    }
  }

  ShelfAuditFixOutcome _failureOutcome(
    Book book,
    ShelfAuditEntry entry,
    String reason,
  ) => _failureOutcomeForEntry(entry, reason, book);

  ShelfAuditFixOutcome _failureOutcomeForEntry(
    ShelfAuditEntry entry,
    String reason,
    Book? book,
  ) {
    final problems = entry.problems.isEmpty
        ? <ShelfAuditProblem>[
            ShelfAuditProblem(
              kind: ShelfAuditIssue.network,
              message: reason,
              canAutoFix: true,
              repairError: reason,
            ),
          ]
        : [
            for (final problem in entry.problems)
              problem.copyWith(repairError: reason),
          ];
    final failedEntry = entry.copyWith(problems: problems);
    return ShelfAuditFixOutcome(
      fixed: false,
      message: '修復失敗：$reason',
      entry: failedEntry,
      book: book,
      bookUrl: book?.bookUrl ?? entry.bookUrl,
    );
  }

  Future<ShelfAuditFixOutcome> _repairBook(
    Book book,
    ShelfAuditEntry entry,
    CancelToken token,
  ) async {
    final kinds = entry.problems.map((problem) => problem.kind).toSet();
    final hasTitleProblem =
        kinds.contains(ShelfAuditIssue.invalidTitle) ||
        kinds.contains(ShelfAuditIssue.repairableTitle);
    final hasCoverProblem = kinds.contains(ShelfAuditIssue.coverMissing);
    final hasMetadataProblem = kinds.contains(ShelfAuditIssue.metadataMissing);
    final remoteProblems = entry.problems
        .where((problem) => _isRemoteKind(problem.kind))
        .toList();
    final hasSourceProblem =
        kinds.contains(ShelfAuditIssue.sourceMissing) ||
        kinds.contains(ShelfAuditIssue.sourceDisabled);
    final needsAlternative = remoteProblems.isNotEmpty || hasSourceProblem;
    final localTitle = _bestTitle(book);
    final needsDetail =
        !book.isLocal &&
        (hasCoverProblem ||
            hasMetadataProblem ||
            remoteProblems.isNotEmpty ||
            (hasTitleProblem && localTitle == null));
    final errors = <String>[];
    PreflightResult? preflight;
    BookSource? source;
    if (!book.isLocal && (needsDetail || needsAlternative)) {
      source = await _sourceFor(book.origin);
      if (token.isCancelled) {
        return _failureOutcome(book, entry, '修復已取消');
      }
      try {
        if (source != null && source.enabled) {
          preflight = await _preflight.prepare(
            book,
            currentSource: source,
            allowFallback: needsAlternative,
            allowDetailFailure: false,
            preferCachedDetail: false,
            preferCachedToc: false,
            cancelToken: token,
          );
        } else if (needsAlternative) {
          preflight = await _preflight.findAlternative(
            book,
            cancelToken: token,
          );
        }
      } catch (error) {
        errors.add('讀取書源失敗：$error');
      }
      if (token.isCancelled) {
        return _failureOutcome(book, entry, '修復已取消');
      }
    }

    String? chosenTitle = _bestTitle(book, preflight: preflight);
    if (hasTitleProblem && chosenTitle == null) {
      final validation = _titleValidator.validate(book.name);
      errors.add(
        validation.reason.isEmpty
            ? '無法從詳情、目錄或檔名修正書名'
            : '書名無法自動修復：${validation.reason}',
      );
    }

    var switched = false;
    if (needsAlternative && preflight != null && preflight.ok) {
      if (preflight.candidate != null) {
        var switchOk = false;
        try {
          switchOk = await _switchSource(book, preflight);
        } catch (error) {
          errors.add('切換書源失敗：$error');
        }
        if (switchOk) {
          switched = true;
        } else if (!errors.any((message) => message.startsWith('切換書源失敗'))) {
          errors.add('切換書源失敗');
        }
      }
    } else if (needsAlternative &&
        (preflight == null || !preflight.ok) &&
        errors.isEmpty) {
      errors.add(_sourceFailureReason(preflight));
    }

    var target = book.copyWith();
    var detail = preflight?.book;
    if (switched && preflight != null) {
      final stored = await _getBookByUrl(preflight.book.bookUrl);
      target = (stored ?? preflight.book).copyWith();
      detail = preflight.book;
      chosenTitle = _bestTitle(target, preflight: preflight) ?? chosenTitle;
    }

    if (detail != null &&
        preflight?.failure != PreflightFailureKind.invalidTitle) {
      final detailTitle = _validTitle(detail.name);
      if (detailTitle != null &&
          (hasTitleProblem || !_titleValidator.validate(target.name).isValid)) {
        chosenTitle = chosenTitle ?? detailTitle;
      }
      target = target.copyWith(
        coverUrl: _nonEmpty(detail.coverUrl),
        intro: _nonEmpty(detail.intro) ?? _nonEmpty(detail.customIntro),
        wordCount: _nonEmpty(detail.wordCount),
        wordCountInt: detail.wordCountInt,
        latestChapterTitle: _nonEmpty(detail.latestChapterTitle),
        tocUrl: _nonEmpty(detail.tocUrl),
      );
      final detailInfoHtml = _nonEmpty(detail.infoHtml);
      if (detailInfoHtml != null) target.infoHtml = detailInfoHtml;
      final detailTocHtml = _nonEmpty(detail.tocHtml);
      if (detailTocHtml != null) target.tocHtml = detailTocHtml;
      if (_authorValid(detail.author) &&
          (!_authorValid(target.author) || switched)) {
        target = target.copyWith(author: detail.author);
      }
    }
    if (chosenTitle != null && hasTitleProblem) {
      target = target.copyWith(name: chosenTitle);
    }
    if (!_authorValid(target.author) && detail != null) {
      final cleaned = _cleanAuthor(detail.author);
      if (cleaned != null) target = target.copyWith(author: cleaned);
    }
    if (!target.shelfStatusLocked &&
        ShelfStatus.parse(target.shelfStatus) == ShelfStatus.unknown) {
      final inferred = BookStatusInference.infer(target);
      if (inferred != ShelfStatus.unknown) {
        target = target.copyWith(shelfStatus: inferred.wireValue);
      }
    }
    if (hasCoverProblem) {
      final coverError = await _repairCover(target);
      if (coverError != null) errors.add(coverError);
    }
    if (hasMetadataProblem && !_hasMetadata(target)) {
      final reason = preflight != null && !preflight.ok
          ? preflight.displayReason
          : '找不到書源或詳情';
      errors.add('無法補全簡介、字數或連載狀態：$reason');
    }
    if (token.isCancelled) {
      return _failureOutcome(book, entry, '修復已取消');
    }
    final changed = _bookChanged(book, target);
    if (changed) {
      try {
        await _bookDao.writeFields(
          target,
          BooksCompanion(
            name: Value(target.name),
            author: Value(target.author),
            coverUrl: Value(target.coverUrl),
            coverLocalPath: Value(target.coverLocalPath),
            intro: Value(target.intro),
            wordCount: Value(target.wordCount),
            wordCountInt: Value(target.wordCountInt),
            shelfStatus: Value(target.shelfStatus),
            latestChapterTitle: Value(target.latestChapterTitle),
            tocUrl: Value(target.tocUrl),
            metadataEnrichedAt: preflight != null
                ? Value(_now().millisecondsSinceEpoch)
                : const Value.absent(),
          ),
        );
      } catch (error) {
        errors.add('儲存修復結果失敗：$error');
      }
    }

    final verifiedNetwork =
        switched ||
        (remoteProblems.isNotEmpty && preflight != null && preflight.ok);
    ShelfAuditEntry postEntry;
    if (verifiedNetwork) {
      try {
        postEntry = await _auditBookInternal(
          target,
          ignored: entry.ignored,
          forceRecheck: true,
          useCaches: false,
        );
      } catch (error) {
        postEntry = entry.copyWith();
        errors.add('修復後重新檢查失敗：$error');
      }
    } else {
      final local = await _localChecks(target);
      final problems = <ShelfAuditProblem>[...local.problems];
      for (final problem in entry.problems) {
        if (!_isRemoteKind(problem.kind)) continue;
        if (!problems.any((item) => item.kind == problem.kind)) {
          problems.add(problem);
        }
      }
      postEntry = ShelfAuditEntry(
        bookUrl: target.bookUrl,
        name: target.name,
        author: target.author,
        originName: target.originName,
        checkedAt: _now().millisecondsSinceEpoch,
        problems: problems,
        repairedTitle: local.repairedTitle,
        ignored: entry.ignored,
      );
    }
    return _finishRepair(entry, postEntry, target, errors);
  }

  ShelfAuditFixOutcome _finishRepair(
    ShelfAuditEntry original,
    ShelfAuditEntry postEntry,
    Book target,
    List<String> errors,
  ) {
    var problems = List<ShelfAuditProblem>.of(postEntry.problems);
    final explicitError = errors.isEmpty ? null : errors.join('；');
    if (explicitError != null) {
      if (problems.isEmpty) {
        final kind = original.problems.isNotEmpty
            ? original.problems.first.kind
            : ShelfAuditIssue.contentUnusable;
        problems = [
          ShelfAuditProblem(
            kind: kind,
            message: explicitError,
            canAutoFix: true,
            repairError: explicitError,
          ),
        ];
      } else {
        problems = [
          for (final problem in problems)
            problem.copyWith(repairError: explicitError),
        ];
      }
    } else if (problems.isNotEmpty) {
      final reason =
          '修復後重新檢查仍有問題：${problems.map((item) => item.displayMessage).join('；')}';
      problems = [
        for (final problem in problems) problem.copyWith(repairError: reason),
      ];
    }
    final fixed = problems.isEmpty;
    final updated = ShelfAuditEntry(
      bookUrl: target.bookUrl,
      name: target.name,
      author: target.author,
      originName: target.originName,
      checkedAt: _now().millisecondsSinceEpoch,
      problems: problems,
      repairedTitle: postEntry.repairedTitle,
      ignored: original.ignored,
      suggestedSourceName: postEntry.suggestedSourceName,
      durationMs: postEntry.durationMs,
    );
    final message = fixed
        ? '已修復並通過重新檢查'
        : '修復失敗：${problems.first.displayMessage}';
    return ShelfAuditFixOutcome(
      fixed: fixed,
      message: message,
      entry: updated,
      book: target,
      bookUrl: target.bookUrl,
    );
  }

  String _sourceFailureReason(PreflightResult? preflight) {
    if (preflight == null) return '找不到可用書源';
    final base = preflight.reason ?? preflight.displayReason;
    final attempts = preflight.attempts
        .where((attempt) => !attempt.ok)
        .map(
          (attempt) =>
              '${attempt.sourceName.isEmpty ? attempt.sourceUrl : attempt.sourceName}：${attempt.reason}',
        )
        .toList();
    if (attempts.isEmpty) return base;
    return '$base（${attempts.join('；')}）';
  }

  Future<String?> _repairCover(Book target) async {
    var coverUrl = target.coverUrl?.trim() ?? '';
    if (coverUrl.isEmpty) {
      coverUrl =
          extractCoverUrlFromHtml(target.infoHtml, target.bookUrl) ??
          extractCoverUrlFromHtml(target.tocHtml, target.bookUrl) ??
          '';
      if (coverUrl.isNotEmpty) target.coverUrl = coverUrl;
    }
    final hasLocal = target.coverLocalPath?.trim().isNotEmpty ?? false;
    if (coverUrl.isNotEmpty && !hasLocal) {
      try {
        await _coverStorage.ensureBookCoverStored(target);
      } catch (_) {}
    }
    if (target.coverLocalPath?.trim().isNotEmpty ?? false) return null;
    try {
      final bytes = await _fallbackCoverBytes(target);
      if (bytes != null && bytes.isNotEmpty) {
        await _coverStorage.storeEmbeddedCover(
          target,
          bytes,
          extension: '.png',
        );
      }
    } catch (_) {}
    if (target.coverLocalPath?.trim().isNotEmpty ?? false) return null;
    if (coverUrl.isEmpty) return '找不到封面且無法產生預設封面';
    return '封面下載失敗，且無法儲存預設封面';
  }

  Future<Book?> _getBookByUrl(String bookUrl) async {
    try {
      return await _bookDao.getByUrl(bookUrl);
    } catch (_) {
      return null;
    }
  }

  bool _bookChanged(Book before, Book after) =>
      before.name != after.name ||
      before.author != after.author ||
      before.coverUrl != after.coverUrl ||
      before.coverLocalPath != after.coverLocalPath ||
      before.intro != after.intro ||
      before.wordCount != after.wordCount ||
      before.wordCountInt != after.wordCountInt ||
      before.shelfStatus != after.shelfStatus ||
      before.latestChapterTitle != after.latestChapterTitle ||
      before.tocUrl != after.tocUrl ||
      before.infoHtml != after.infoHtml ||
      before.tocHtml != after.tocHtml;

  String? _bestTitle(Book book, {PreflightResult? preflight}) {
    final candidates = <String?>[
      book.name,
      preflight?.book.name,
      ..._htmlTitleCandidates(book.infoHtml),
      ..._htmlTitleCandidates(book.tocHtml),
      if (book.isLocal) _localFileName(book),
    ];
    for (final candidate in candidates) {
      final valid = _validTitle(candidate);
      if (valid != null) return valid;
    }
    return null;
  }

  String? _validTitle(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final validation = _titleValidator.validate(raw);
    if (!validation.isValid || validation.repaired.trim().isEmpty) {
      return null;
    }
    return validation.repaired.trim();
  }

  List<String> _htmlTitleCandidates(String? html) {
    if (html == null || html.isEmpty) return const <String>[];
    final matches = RegExp(
      r'<title[^>]*>([\s\S]*?)</title>',
      caseSensitive: false,
    ).allMatches(html);
    return [
      for (final match in matches)
        if (match.group(1)?.trim().isNotEmpty ?? false) match.group(1)!.trim(),
    ];
  }

  String? _localFileName(Book book) {
    final source = book.originName.trim().isNotEmpty
        ? book.originName.trim()
        : book.bookUrl.trim();
    if (source.isEmpty) return null;
    final name = source.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    if (dot > 0) return name.substring(0, dot);
    return name;
  }

  bool _authorValid(String? author) {
    final cleaned = _cleanAuthor(author);
    if (cleaned == null ||
        cleaned == '未知' ||
        cleaned == '作者未知' ||
        cleaned == '作者') {
      return false;
    }
    return _titleValidator.validate(cleaned).isValid;
  }

  String? _cleanAuthor(String? raw) {
    if (raw == null) return null;
    var text = raw
        .trim()
        .replaceFirst(RegExp(r'^\s*(?:作者|作\s*者)\s*[:：]\s*'), '')
        .replaceAll(RegExp(r'[:：]+$'), '')
        .trim();
    if (text.isEmpty) return null;
    final validation = _titleValidator.validate(text);
    if (validation.isValid && validation.repaired.trim().isNotEmpty) {
      return validation.repaired.trim();
    }
    return null;
  }

  String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Future<void> setIgnored(String bookUrl, bool ignored) =>
      _store.setIgnored(bookUrl, ignored);

  Future<void> saveReport(ShelfAuditReport report) => _store.saveReport(report);

  Future<ShelfAuditReport?> loadReport() => _store.loadReport();

  Future<Set<String>> loadIgnored() => _store.loadIgnored();
}
