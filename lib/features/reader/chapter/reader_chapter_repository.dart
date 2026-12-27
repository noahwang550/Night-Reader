import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/dao/bookmark_dao.dart';
import 'package:night_reader/core/database/dao/chapter_dao.dart';
import 'package:night_reader/core/database/dao/highlight_dao.dart';
import 'package:night_reader/core/database/dao/replace_rule_dao.dart';
import 'package:night_reader/core/database/dao/reader_chapter_content_dao.dart';
import 'package:night_reader/core/database/dao/content_quality_dao.dart';
import 'package:night_reader/core/di/injection.dart';
import 'package:night_reader/core/engine/app_event_bus.dart';
import 'package:night_reader/core/engine/web_book/content_fetch_snapshot.dart';
import 'package:night_reader/core/exception/app_exception.dart';
import 'package:night_reader/core/local_book/local_book_formats.dart';
import 'package:night_reader/core/models/book/chapter_alignment.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/replace_rule.dart';
import 'package:night_reader/core/diagnostics/app_log_service.dart';
import 'package:night_reader/core/network/response_limits.dart';
import 'package:night_reader/core/content_quality/chapter_integrity_service.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/core/content_quality/safe_text_cleanup.dart';
import 'package:night_reader/core/storage/book_illustration_storage.dart';
import 'package:night_reader/core/storage/books_in_use.dart';
import 'package:night_reader/core/source/book_source_service.dart';
import 'package:night_reader/core/local_book/local_book_service.dart';
import 'package:night_reader/core/storage/reader_chapter_content_storage.dart';
import 'package:night_reader/core/storage/reader_chapter_content_store.dart';

import 'package:night_reader/features/reader/session/reader_location.dart';
import 'package:night_reader/features/reader/text_view/progress/reader_chapter_shares.dart';

import 'reader_content.dart';
import 'reader_content_transformer.dart';

typedef ReaderTestContentLoader = Future<String?> Function(
  int chapterIndex,
  BookChapter chapter,
);

/// 背景正文品質檢查完成後推回閱讀器的結果。
class ChapterQualityUpdate {
  const ChapterQualityUpdate({
    required this.chapterIndex,
    required this.summary,
    required this.repaired,
  });

  final int chapterIndex;
  final ChapterQualitySummary summary;
  final bool repaired;
}

/// 開書時目錄換過（本地 EPUB 重轉、TXT 重新分章），開書前拿到的位置（舊
/// 目錄的座標）換成現在目錄的（[ReaderChapterRepository.takeLocationRefresh]）。
/// [byPosition] 是照檔案裡的位置換算的（TXT），章名也跟著換了，不能再照舊
/// 章名對。
typedef ReaderLocationRefresh = ({
  ReaderLocation Function(ReaderLocation location) map,
  bool byPosition,
});

final class ReaderContentUnavailableException implements Exception {
  const ReaderContentUnavailableException(this.message, {this.cause});

  final String message;

  /// 接到的錯誤；[message] 是固定的說法，看不出是不是連不上網路。
  final Object? cause;

  @override
  String toString() => message;
}

/// 手動檢查本章時被使用者（或換章）取消。
final class ChapterCheckCancelledException implements Exception {
  const ChapterCheckCancelledException();

  @override
  String toString() => '已取消檢查';
}

class ReaderChapterRepository {
  ReaderChapterRepository({
    required this.book,
    this.inUse,
    List<BookChapter> initialChapters = const <BookChapter>[],
    BookDao? bookDao,
    ChapterDao? chapterDao,
    ReplaceRuleDao? replaceDao,
    BookSourceDao? sourceDao,
    ReaderChapterContentDao? contentDao,
    BookmarkDao? bookmarkDao,
    HighlightDao? highlightDao,
    BookSourceService? service,
    int Function()? currentChineseConvert,
    bool Function()? currentShowIllustrations,
    this.onReplaceRuleDisabled,
    this.contentLoader,
    ChapterIntegrityService? integrityService,
    this.localQualityBudget = const Duration(milliseconds: 200),
  }) : _integrityOverride = integrityService,
       bookDao = bookDao ?? getIt<BookDao>(),
       chapterDao = chapterDao ?? getIt<ChapterDao>(),
       replaceDao =
           replaceDao ??
           (getIt.isRegistered<ReplaceRuleDao>()
               ? getIt<ReplaceRuleDao>()
               : null),
       sourceDao = sourceDao ?? getIt<BookSourceDao>(),
       contentDao =
           contentDao ??
           (getIt.isRegistered<ReaderChapterContentDao>()
               ? getIt<ReaderChapterContentDao>()
               : null),
       bookmarkDao =
           bookmarkDao ??
           (getIt.isRegistered<BookmarkDao>() ? getIt<BookmarkDao>() : null),
       highlightDao =
           highlightDao ??
           (getIt.isRegistered<HighlightDao>() ? getIt<HighlightDao>() : null),
       service = service ?? BookSourceService(),
       currentChineseConvert = currentChineseConvert ?? (() => 0),
       currentShowIllustrations = currentShowIllustrations ?? (() => false),
       _chapters = List<BookChapter>.from(initialChapters),
       _origin = book.origin,
       _txtCheckedBefore = LocalBookService().txtChaptersChecked(book) {
    if (!book.isLocal) {
      _moves = AppEventBus()
          .onName(AppEventBus.sourceMoved)
          .listen((event) => _followMove(event.data as SourceMovedEvent));
    }
  }

  final Book book;
  final BookInUse? inUse;
  final BookDao bookDao;
  final ChapterDao chapterDao;
  final ReplaceRuleDao? replaceDao;
  final BookSourceDao sourceDao;
  final ReaderChapterContentDao? contentDao;

  /// 本地 TXT 重新分章時書籤與標註跟著換到新目錄。
  final BookmarkDao? bookmarkDao;
  final HighlightDao? highlightDao;
  final BookSourceService service;
  final int Function() currentChineseConvert;

  /// 「顯示插圖」開著沒（ADR 0050）。
  final bool Function() currentShowIllustrations;

  /// 套用正文時有規則跑太久、被停用了（[disableTimedOutRule]），閱讀器拿來
  /// 提示讀者。
  final void Function(ReplaceRule rule)? onReplaceRuleDisabled;

  /// Test-only seam. When absent, the production content pipeline is
  /// unchanged. A supplied loader may hold a chapter future to reproduce a
  /// deterministic in-flight state without changing rendering behaviour.
  final ReaderTestContentLoader? contentLoader;

  /// 本地正文品質檢查最多等多久；超過就先顯示正文，結果稍後推回。
  final Duration localQualityBudget;
  final ChapterIntegrityService? _integrityOverride;
  ChapterIntegrityService? _integrity;
  final ReaderContentTransformer _contentTransformer =
      const ReaderContentTransformer();

  /// 正文品質／串書檢查服務。本地書、沒有正文儲存或測試用 contentLoader
  /// 時為 null。
  ChapterIntegrityService? get integrityService {
    if (_integrityOverride != null) return _integrityOverride;
    final dao = contentDao;
    if (dao == null || book.isLocal || book.origin.isEmpty) return null;
    if (contentLoader != null) return null;
    return _integrity ??= ChapterIntegrityService(
      dao: ContentQualityDao(dao.attachedDatabase),
      contentDao: dao,
      sourceDao: sourceDao,
      service: service,
    );
  }

  ChapterQualitySummary? qualityFor(int chapterIndex) =>
      _contentCache[chapterIndex]?.quality;

  /// 背景正文品質檢查的結果；閱讀器用它更新橫幅、必要時重讀本章。
  ValueListenable<ChapterQualityUpdate?> get qualityUpdates => _qualityUpdates;
  final ValueNotifier<ChapterQualityUpdate?> _qualityUpdates =
      ValueNotifier<ChapterQualityUpdate?>(null);
  ChapterQualityUpdate? get lastQualityUpdate => _qualityUpdates.value;
  int get qualityRevision => _qualityRevision;
  int _qualityRevision = 0;

  final Map<int, CancelToken> _qualityTokens = <int, CancelToken>{};
  final Map<int, Future<void>> _qualityTasks = <int, Future<void>>{};
  final Map<int, String> _qualityCheckedHashes = <int, String>{};
  final Map<int, ChapterQualitySummary> _pendingQuality =
      <int, ChapterQualitySummary>{};
  int? _activeChapterIndex;

  /// 目前畫面上的章節。換章／離開閱讀器時取消其他章節的背景跨書源檢查。
  void setActiveChapter(int? chapterIndex) {
    if (_disposed) return;
    final changed = _activeChapterIndex != chapterIndex;
    _activeChapterIndex = chapterIndex;
    if (changed) {
      for (final index in _qualityTokens.keys.toList(growable: false)) {
        if (index != chapterIndex) {
          _cancelQualityTask(index, reason: 'chapter changed');
        }
      }
    }
    if (chapterIndex != null) {
      _resumeBackgroundQualityForActive(chapterIndex);
    }
  }

  /// 測試用：等目前所有背景品質檢查結束。
  Future<void> waitForQualityChecks() async {
    while (_qualityTasks.isNotEmpty) {
      final tasks = _qualityTasks.values.toList(growable: false);
      await Future.wait(
        tasks.map(
          (task) => task.then<void>(
            (_) {},
            onError: (Object error, StackTrace stackTrace) {},
          ),
        ),
      );
    }
  }

  void _publishQualityUpdate(ChapterQualityUpdate update) {
    if (_disposed) return;
    _qualityRevision += 1;
    _qualityUpdates.value = update;
  }

  void _registerQualityToken(int chapterIndex, CancelToken token) {
    final previous = _qualityTokens[chapterIndex];
    if (previous != null && !previous.isCancelled) {
      previous.cancel('replaced');
    }
    _qualityTokens[chapterIndex] = token;
  }

  void _releaseQualityToken(int chapterIndex, CancelToken token) {
    if (identical(_qualityTokens[chapterIndex], token)) {
      _qualityTokens.remove(chapterIndex);
    }
  }

  void _cancelQualityTask(int chapterIndex, {required String reason}) {
    _qualityTasks.remove(chapterIndex);
    final token = _qualityTokens.remove(chapterIndex);
    if (token != null && !token.isCancelled) token.cancel(reason);
  }

  void _trackQualityTask(
    int chapterIndex,
    CancelToken token,
    Future<void> body,
  ) {
    _qualityTokens[chapterIndex] = token;
    late final Future<void> tracked;
    tracked = body
        .then<void>(
          (_) {},
          onError: (Object error, StackTrace stackTrace) {
            AppLog.w('背景正文品質檢查失敗：$error');
          },
        )
        .whenComplete(() {
          if (identical(_qualityTasks[chapterIndex], tracked)) {
            _qualityTasks.remove(chapterIndex);
            if (identical(_qualityTokens[chapterIndex], token)) {
              _qualityTokens.remove(chapterIndex);
            }
          }
        });
    _qualityTasks[chapterIndex] = tracked;
  }

  bool _isActiveChapter(int chapterIndex) =>
      _activeChapterIndex == null || _activeChapterIndex == chapterIndex;

  void _startBackgroundVerification({
    required int chapterIndex,
    required BookChapter chapter,
    required String content,
    required ContentFetchSnapshot? rawSnapshot,
    required ChapterQualitySummary localSummary,
    CancelToken? token,
  }) {
    if (_disposed || _retired) return;
    final integrity = integrityService;
    if (integrity == null) return;
    if (!_isActiveChapter(chapterIndex)) {
      if (token != null) _releaseQualityToken(chapterIndex, token);
      return;
    }
    _activeChapterIndex ??= chapterIndex;
    if (_qualityCheckedHashes[chapterIndex] == localSummary.contentHash) {
      if (token != null) _releaseQualityToken(chapterIndex, token);
      return;
    }
    if (_qualityTasks.containsKey(chapterIndex)) {
      if (token != null) {
        _releaseQualityToken(chapterIndex, token);
        final running = _qualityTokens[chapterIndex];
        if (!identical(running, token) && !token.isCancelled) {
          token.cancel('replaced');
        }
      }
      return;
    }
    if (_qualityCheckedHashes[chapterIndex] == localSummary.contentHash) {
      if (token != null) {
        _releaseQualityToken(chapterIndex, token);
        if (!token.isCancelled) token.cancel('already checked');
      }
      return;
    }
    final taskToken = token ?? CancelToken();
    if (!identical(_qualityTokens[chapterIndex], taskToken)) {
      _registerQualityToken(chapterIndex, taskToken);
    }
    final chapterCount = _chapters.length;
    _trackQualityTask(
      chapterIndex,
      taskToken,
      _verifyInBackground(
        integrity: integrity,
        chapterIndex: chapterIndex,
        chapter: chapter,
        content: content,
        rawSnapshot: rawSnapshot,
        chapterCount: chapterCount,
        token: taskToken,
      ),
    );
  }

  Future<void> _verifyInBackground({
    required ChapterIntegrityService integrity,
    required int chapterIndex,
    required BookChapter chapter,
    required String content,
    required ContentFetchSnapshot? rawSnapshot,
    required int chapterCount,
    required CancelToken token,
  }) async {
    final watch = Stopwatch()..start();
    try {
      if (_disposed || token.isCancelled) return;
      final outcome = await integrity.inspectChapter(
        book: book,
        chapter: chapter,
        chapterIndex: chapterIndex,
        content: content,
        rawSnapshot: rawSnapshot,
        chapterCount: chapterCount,
        enableCrossSource: true,
        allowAutoRepair: true,
        cancelToken: token,
      );
      if (_disposed || token.isCancelled) return;
      watch.stop();
      AppLog.d(
        '背景品質檢查 ch=$chapterIndex ${watch.elapsedMilliseconds}ms '
        'kind=${outcome.summary.kind.name} '
        'confidence=${outcome.summary.confidence.name} '
        'repaired=${outcome.repairedNow}',
      );
      _applyBackgroundOutcome(chapterIndex, outcome);
    } catch (error) {
      if (!token.isCancelled && !_disposed) {
        AppLog.w('背景正文品質檢查失敗：$error');
      }
    }
  }

  void _applyLocalSummary(int chapterIndex, ChapterQualitySummary summary) {
    if (_disposed) return;
    final cached = _contentCache[chapterIndex];
    if (cached == null) {
      _pendingQuality[chapterIndex] = summary;
    } else {
      _contentCache[chapterIndex] = cached.withQuality(summary);
    }
    _publishQualityUpdate(
      ChapterQualityUpdate(
        chapterIndex: chapterIndex,
        summary: summary,
        repaired: false,
      ),
    );
  }

  void _applyBackgroundOutcome(
    int chapterIndex,
    ChapterInspectionOutcome outcome,
  ) {
    if (_disposed) return;
    final summary = outcome.summary;
    if (outcome.repairedNow) {
      _pendingQuality.remove(chapterIndex);
      _qualityCheckedHashes[chapterIndex] = summary.contentHash;
      // 先保留舊正文與舊位置資訊給 [ReaderRuntime.reloadContentPreservingLocation]
      // 對照，重讀後才會換成修復後的內容並把閱讀位置映回同一段文字。
      final cached = _contentCache[chapterIndex];
      if (cached != null) {
        _contentCache[chapterIndex] = cached.withQuality(summary);
      }
      _publishQualityUpdate(
        ChapterQualityUpdate(
          chapterIndex: chapterIndex,
          summary: summary,
          repaired: true,
        ),
      );
      return;
    }
    _qualityCheckedHashes[chapterIndex] = summary.contentHash;
    final cached = _contentCache[chapterIndex];
    if (cached == null) {
      _pendingQuality[chapterIndex] = summary;
    } else {
      _contentCache[chapterIndex] = cached.withQuality(summary);
    }
    _publishQualityUpdate(
      ChapterQualityUpdate(
        chapterIndex: chapterIndex,
        summary: summary,
        repaired: false,
      ),
    );
  }

  void _resumeBackgroundQualityForActive(int chapterIndex) {
    if (_disposed || _qualityTasks.containsKey(chapterIndex)) return;
    final cached = _contentCache[chapterIndex];
    final quality = cached?.quality;
    final raw = _rawContents[chapterIndex];
    final chapter = chapterAt(chapterIndex);
    if (cached == null ||
        quality == null ||
        !quality.isWrongBookLike ||
        quality.repaired ||
        raw == null ||
        chapter == null) {
      return;
    }
    if (_qualityCheckedHashes[chapterIndex] == quality.contentHash) return;
    _startBackgroundVerification(
      chapterIndex: chapterIndex,
      chapter: chapter,
      content: raw.raw,
      rawSnapshot: null,
      localSummary: quality,
    );
  }

  List<BookChapter> _chapters;

  /// 目錄換過幾次（載入、重新整理、同步進來的）。閱讀頁靠它知道什麼時候
  /// 要換一份目錄給面板，不必跟著每次跳章重建。
  int _chaptersRevision = 0;
  int get chaptersRevision => _chaptersRevision;

  /// 換掉整份目錄，並記一次版本。
  void _replaceChapters(List<BookChapter> chapters) {
    _chapters = chapters;
    _chaptersRevision += 1;
  }

  BookSource? _source;

  /// 別處換了這本書的書源網址、這裡也換上之後呼叫（[_followMove]）：正文裡
  /// 的插圖照書本資料夾的路徑排好，閱讀器照新網址重排畫面上的章。
  void Function()? onOriginMoved;

  /// 這裡抓章、讀正文用的書源網址。書可能和其他頁面共用、那邊先改了
  /// [book] 的網址，照這個比對是不是這本書的書源搬家。
  String _origin;
  StreamSubscription<AppEvent>? _moves;
  static const int _maxContentCacheSize = 20;
  final Map<int, ReaderContent> _contentCache = <int, ReaderContent>{};
  final Map<int, Future<ReaderContent>> _contentInFlight =
      <int, Future<ReaderContent>>{};
  int _contentCacheGeneration = 0;
  int _contentGeneration = 0;
  final Map<int, String> _materializedContentIdentities = <int, String>{};
  List<ReplaceRule>? _enabledRules;
  Future<List<ReplaceRule>>? _enabledRulesInFlight;

  /// 這本書要換目錄了（改編碼）：已經在讀的章照樣排給畫面，但不再存回正文
  /// 表，免得把舊編碼的正文寫回剛清掉的目錄底下。
  bool _retired = false;

  /// 目錄要換掉之前呼叫（[changeCharset]）：停止存正文；停止寫進度。
  void retire() {
    _retired = true;
  }

  /// 換目錄失敗、閱讀器照舊時恢復。
  void resume() {
    _retired = false;
  }

  /// 替換規則表每改一次就加一（[_forgetEnabledRules]）：快取的規則清單只在
  /// 讀的期間沒改過時留著，重載失敗也不放回改之前的那份。
  int _rulesRevision = 0;
  StreamSubscription<void>? _ruleChanges;
  // reloadContent owns destructive semantic-cache refreshes. Keep one
  // repository transaction active at a time so a successor can only
  // snapshot a fully committed or fully rolled-back world.
  Future<void> _reloadTail = Future<void>.value();

  List<BookChapter> get chapters => List<BookChapter>.unmodifiable(_chapters);
  int get chapterCount => _chapters.length;

  /// 同時有好幾處要目錄（開書排版、讀每章長度）時共用同一次載入，不會
  /// 向書源抓兩次。
  ///
  /// 本地書開書時一定先對一次目錄（[_syncLocalChapters]：EPUB 的轉法版本、
  /// TXT 的分章版本），帶著目錄開書（書籍詳情傳進來的）也一樣，讀章前章節
  /// 範圍已經是新的。
  Future<List<BookChapter>> ensureChapters() {
    if (_chapters.isNotEmpty && (!book.isLocal || _localChaptersChecked)) {
      return Future.value(chapters);
    }
    return _chaptersInFlight ??=
        (_chapters.isNotEmpty
                ? _syncLocalChapters().then((_) => chapters)
                : _loadChapters())
            .whenComplete(() => _chaptersInFlight = null);
  }

  Future<List<BookChapter>>? _chaptersInFlight;
  bool _localChaptersChecked = false;

  Future<List<BookChapter>> _loadChapters() async {
    _replaceChapters(await chapterDao.getByBook(book.bookUrl));
    if (_chapters.isNotEmpty) {
      if (book.isLocal) await _syncLocalChapters();
      return chapters;
    }
    final source = await _ensureSource();
    if (source == null) {
      if (book.isLocal) {
        throw const ReaderContentUnavailableException('本地書籍章節目錄不存在，請重新匯入');
      }
      throw const ReaderContentUnavailableException('章節目錄載入失敗: 找不到書源');
    }
    final fetched = await _loadChapterListFromSource(source);
    if (fetched.isEmpty) {
      throw ReaderContentUnavailableException(
        '章節目錄載入失敗: 目錄為空',
        cause: TocEmptyException('目錄為空'),
      );
    }
    for (var i = 0; i < fetched.length; i++) {
      fetched[i].index = i;
      fetched[i].bookUrl = book.bookUrl;
    }
    _replaceChapters(
      await chapterDao.fillMissingChapters(
        book.bookUrl,
        fetched,
        revision: await inUse?.revision,
      ),
    );
    return chapters;
  }

  /// 開書時 EPUB 重轉、換掉的舊目錄（[_syncEpubChapters]），開書的位置照它
  /// 對到新目錄一次（[takeLocationRefresh]）。
  List<BookChapter>? _replacedChapters;

  /// 開書時 TXT 重新分章的對照（[_syncTxtChapters]），開書的位置照它換算
  /// 一次（[takeLocationRefresh]）。
  TxtChapterRemap? _txtRemap;

  /// 建立時這本 TXT 這次 App 執行期間已經對過分章版本：開書拿到的位置都是
  /// 現在目錄的座標，之後拿到的對照不再套用。
  final bool _txtCheckedBefore;

  /// 開書前拿到的位置（開書的位置、開書前的跳章）換成現在目錄的座標：開書
  /// 時目錄換過才有，只拿一次；沒換過是 null。EPUB 重轉、目錄變了（例如多了
  /// 分卷）照章名對過去；TXT 重新分章照檔案裡的位置換算章與章內字數，錨點
  /// 清掉，畫面上的位移歸零（換算前後都在章首時照舊，例如照章節開書）。
  ReaderLocationRefresh? takeLocationRefresh() {
    final remap = _txtRemap;
    final old = _replacedChapters;
    _txtRemap = null;
    _replacedChapters = null;
    if (remap != null) {
      return (
        map: (location) {
          final mapped = remap.map(location.chapterIndex, location.charOffset);
          final atStart = location.charOffset == 0 && mapped.charOffset == 0;
          return location.copyWith(
            chapterIndex: mapped.index,
            charOffset: mapped.charOffset,
            visualOffsetPx: atStart ? location.visualOffsetPx : 0.0,
            clearContentIdentity: true,
          );
        },
        byPosition: true,
      );
    }
    if (old != null) {
      return (
        map: (location) => location.copyWith(
          chapterIndex: _alignToRefreshed(old, location.chapterIndex),
        ),
        byPosition: false,
      );
    }
    return null;
  }

  int _alignToRefreshed(List<BookChapter> old, int index) {
    if (old.isEmpty || _chapters.isEmpty) return index;
    final safe = index.clamp(0, old.length - 1);
    return alignChapterIndex(
      oldIndex: safe,
      oldTitle: old[safe].title,
      oldTotalCount: old.length,
      newChapters: _chapters,
    );
  }

  bool get _isLocalTxt =>
      localBookExtensionFromPath(LocalBookService.filePathOf(book)) == 'txt';

  /// 本地書的目錄對上現在的原檔：TXT 照分章版本
  /// （[LocalBookService.ensureTxtChapters]），EPUB 照轉好的文字
  /// （[LocalBookService.syncEpubChapters]）。
  Future<void> _syncLocalChapters() async {
    try {
      if (_isLocalTxt) {
        await _syncTxtChapters();
      } else {
        await _syncEpubChapters();
      }
    } finally {
      _localChaptersChecked = true;
    }
  }

  Future<void> _syncTxtChapters() async {
    try {
      final synced = await LocalBookService().ensureTxtChapters(
        book,
        bookDao: bookDao,
        chapterDao: chapterDao,
        bookmarkDao: bookmarkDao,
        highlightDao: highlightDao,
        contentDao: contentDao,
      );
      if (synced.chapters.isNotEmpty) _replaceChapters(synced.chapters);
      if (!_txtCheckedBefore) _txtRemap = synced.remap ?? _txtRemap;
    } catch (error, stackTrace) {
      // 對不了就照現有的目錄開書，下次開書再對。
      AppLog.e('TXT 重新分章失敗', error: error, stackTrace: stackTrace);
    }
  }

  /// 本地 EPUB 的目錄對上現在轉好的文字（[LocalBookService.syncEpubChapters]）。
  Future<void> _syncEpubChapters() async {
    try {
      final synced = await LocalBookService().syncEpubChapters(
        book,
        _chapters,
        bookDao: bookDao,
        chapterDao: chapterDao,
        contentDao: contentDao,
      );
      _replaceChapters(synced.chapters);
      _replacedChapters = synced.replaced ?? _replacedChapters;
    } on FileSystemException catch (error) {
      // 對不了就照現有的目錄開書，下次開書再對。
      AppLog.w('EPUB 章節範圍對不上檔案：$error');
    }
  }

  /// 每章佔全書多少（全書進度用）。本地書照每章在檔案裡的位元組範圍；
  /// 網路書照下載好的正文的位元組數，還沒下載的章照已下載的平均。分卷
  /// 即使有卷首語也不計入進度。
  Future<ReaderChapterShares> loadChapterShares() async {
    final chapters = _chapters;
    if (chapters.isEmpty) return const ReaderChapterShares.even(0);
    Map<String, int> stored = const <String, int>{};
    if (!book.isLocal) {
      stored =
          await contentDao?.getStoredContentBytes(
            origin: book.origin,
            bookUrl: book.bookUrl,
          ) ??
          const <String, int>{};
    }
    return ReaderChapterShares.fromLengths([
      for (final chapter in chapters)
        if (chapter.isVolume)
          0
        else if (chapter.start != null && chapter.end != null)
          chapter.end! - chapter.start!
        else
          stored[chapter.url],
    ]);
  }

  Future<List<BookChapter>> _loadChapterListFromSource(
    BookSource source,
  ) async {
    try {
      return await service.getChapterList(source, book);
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel) rethrow;
      // 回應太大是夜讀自己的上限，不是連線問題（#693）。
      if (responseLimitOf(error) case final limit?) {
        throw ReaderContentUnavailableException('章節目錄載入失敗: ${limit.message}');
      }
      final status = error.response?.statusCode;
      throw ReaderContentUnavailableException(
        status == null ? '章節目錄載入失敗: 網路錯誤' : '章節目錄載入失敗: 伺服器回應 $status',
        cause: error,
      );
    } on AppException catch (error) {
      throw ReaderContentUnavailableException(
        '章節目錄載入失敗: ${error.message}',
        cause: error,
      );
    } on TimeoutException catch (error) {
      // 規則等網站等過時限（RuleJsStageTimeoutException）：網站太慢，和
      // 連線逾時一樣給重試、換源，不讓開書停在骨架。
      throw ReaderContentUnavailableException('章節目錄載入失敗: 連線逾時', cause: error);
    }
  }

  BookChapter? chapterAt(int chapterIndex) {
    if (chapterIndex < 0 || chapterIndex >= _chapters.length) return null;
    return _chapters[chapterIndex];
  }

  String titleFor(int chapterIndex) {
    return chapterAt(chapterIndex)?.title ?? '';
  }

  /// 已經載好的這一章排好的章名：套過標題規則與繁簡轉換（同 Legado 頁首
  /// 頁尾與選單用的章名）；還沒載入時傳回 null。
  String? displayTitleFor(int chapterIndex) {
    final title = _contentCache[chapterIndex]?.title;
    return title == null || title.isEmpty ? null : title;
  }

  Future<ReaderContent> loadContent(int chapterIndex) async {
    await ensureChapters();
    final safeIndex = _normalizeChapterIndex(chapterIndex);
    final cached = _contentCache.remove(safeIndex);
    if (cached != null) {
      _contentCache[safeIndex] = cached;
      return cached;
    }
    final inFlight = _contentInFlight[safeIndex];
    if (inFlight != null) return inFlight;
    return _startLoad(safeIndex, refetch: false);
  }

  Future<ReaderContent> _startLoad(
    int safeIndex, {
    required bool refetch,
  }) async {
    final task = _loadContentUncached(
      safeIndex,
      _contentCacheGeneration,
      refetch: refetch,
    );
    _contentInFlight[safeIndex] = task;
    try {
      return await task;
    } finally {
      if (identical(_contentInFlight[safeIndex], task)) {
        unawaited(_contentInFlight.remove(safeIndex));
      }
    }
  }

  ReaderContent? cachedContent(int chapterIndex) => _contentCache[chapterIndex];

  /// 排出第 [chapterIndex] 章、身分是 [contentHash] 的那份正文時用的原文
  /// （規則套用前、存著的樣子）；那份正文已經不在快取裡或換過了時是 null。
  /// 選字「隱藏」「替換」照它找原文：存著的正文換過（單章借源、重新取得
  /// 本章）而畫面還沒換時，不會拿新的原文去對舊的字。
  String? rawContentOf(int chapterIndex, String contentHash) {
    final raw = _rawContents[chapterIndex];
    return raw != null &&
            raw.contentHash == contentHash &&
            _contentCache[chapterIndex]?.contentHash == contentHash
        ? raw.raw
        : null;
  }

  /// 快取裡每一章正文是照哪份原文排的（[rawContentOf]）。
  final Map<int, ({String contentHash, String raw})> _rawContents = {};

  /// Monotonic generation for the committed semantic document.
  ///
  /// This is intentionally separate from [_contentCacheGeneration], which is
  /// an internal async/cache fence and may advance during a failed refresh.
  /// Consumers must only invalidate semantic coordinates when this committed
  /// generation changes.
  int get contentGeneration => _contentGeneration;

  /// Refreshes semantic content without destroying the last committed world
  /// if the replacement cannot be materialized.
  ///
  /// [_contentCacheGeneration] remains monotonic even on rollback so abandoned
  /// async work cannot become current later. [contentGeneration] advances after
  /// a successful explicit refresh, or when a reacquired materialized chapter
  /// proves that its committed identity changed outside this repository.
  ///
  /// [refetch] 先向書源重抓這一章、成功才換掉存著的正文（書源回了擋爬蟲頁
  /// 或不完整的正文時用）；抓不到就丟出 [ReaderContentUnavailableException]，
  /// 存著的正文與閱讀中的內容都不變。
  Future<ReaderContent> reloadContent(
    int chapterIndex, {
    bool refetch = false,
  }) {
    final result = Completer<ReaderContent>();
    _reloadTail = _reloadTail.then((_) async {
      try {
        result.complete(
          await _reloadContentTransaction(chapterIndex, refetch: refetch),
        );
      } catch (error, stackTrace) {
        result.completeError(error, stackTrace);
      }
    });
    return result.future;
  }

  Future<ReaderContent> _reloadContentTransaction(
    int chapterIndex, {
    required bool refetch,
  }) async {
    await ensureChapters();
    final safeIndex = _normalizeChapterIndex(chapterIndex);
    final previousCache = Map<int, ReaderContent>.from(_contentCache);
    final previousRaw = Map<int, ({String contentHash, String raw})>.from(
      _rawContents,
    );
    final previousSource = _source;
    final previousRules = _enabledRules;
    final previousRulesRevision = _rulesRevision;
    final previousIdentities = Map<int, String>.from(
      _materializedContentIdentities,
    );

    _contentCacheGeneration += 1;
    final refreshGeneration = _contentCacheGeneration;
    _source = null;
    _contentCache.clear();
    _rawContents.clear();
    _pendingQuality.clear();
    _contentInFlight.clear();
    _materializedContentIdentities.clear();
    _enabledRules = null;
    _enabledRulesInFlight = null;

    var materialized = false;
    try {
      // 直接排出重抓結果。空卷首不落盤，再讀一次會重發請求。
      final content = refetch
          ? await _startLoad(safeIndex, refetch: true)
          : await loadContent(safeIndex);
      materialized = true;
      if (_contentCacheGeneration == refreshGeneration) {
        _contentGeneration += 1;
      }
      return content;
    } finally {
      if (!materialized && _contentCacheGeneration == refreshGeneration) {
        // Invalidate every async task started by the failed refresh before
        // restoring the last committed semantic world.
        _contentCacheGeneration += 1;
        _source = previousSource;
        _contentCache
          ..clear()
          ..addAll(previousCache);
        _rawContents
          ..clear()
          ..addAll(previousRaw);
        _contentInFlight.clear();
        _materializedContentIdentities
          ..clear()
          ..addAll(previousIdentities);
        // 重載途中規則改過（例如跑太久被停用）就重新讀，不放回舊的。
        _enabledRules = previousRulesRevision == _rulesRevision
            ? previousRules
            : null;
        _enabledRulesInFlight = null;
      }
    }
  }

  Future<ReaderContent> _loadContentUncached(
    int chapterIndex,
    int cacheGeneration, {
    required bool refetch,
  }) async {
    final chapter = chapterAt(chapterIndex);
    if (chapter == null) {
      throw const ReaderContentUnavailableException('章節內容載入失敗: 找不到章節');
    }
    final testLoader = contentLoader;
    if (testLoader != null) {
      final rawContent = await testLoader(chapterIndex, chapter);
      final raw = rawContent ?? chapter.content ?? '';
      final content = ReaderContent.fromRaw(
        chapterIndex: chapterIndex,
        title: chapter.title,
        rawText: raw,
      );
      if (cacheGeneration == _contentCacheGeneration) {
        _writeToContentCache(chapterIndex, content, raw: raw);
      }
      return content;
    }
    final loaded = await _loadViaContentPipeline(
      chapterIndex,
      chapter,
      cacheGeneration,
      refetch: refetch,
    );
    if (loaded != null) {
      if (cacheGeneration == _contentCacheGeneration) {
        _writeToContentCache(chapterIndex, loaded.content, raw: loaded.raw);
      }
      return loaded.content;
    }

    final raw = (chapter.content ?? '').trim();
    final content = ReaderContent.fromRaw(
      chapterIndex: chapterIndex,
      title: chapter.title,
      rawText: raw,
    );
    if (cacheGeneration == _contentCacheGeneration) {
      _writeToContentCache(chapterIndex, content, raw: raw);
    }
    return content;
  }

  void _writeToContentCache(
    int chapterIndex,
    ReaderContent content, {
    required String raw,
  }) {
    final previousIdentity = _materializedContentIdentities[chapterIndex];
    if (previousIdentity != null && previousIdentity != content.contentHash) {
      // Persistent acquisition can change outside the active Reader (for
      // example a downloader refresh). The content owner recognizes that
      // identity transition here; the text view must never infer it from layout.
      _contentGeneration += 1;
    }
    _materializedContentIdentities[chapterIndex] = content.contentHash;

    _contentCache.remove(chapterIndex);
    if (_contentCache.length >= _maxContentCacheSize) {
      _rawContents.remove(_contentCache.keys.first);
      _contentCache.remove(_contentCache.keys.first);
    }
    _contentCache[chapterIndex] = content;
    _rawContents[chapterIndex] = (contentHash: content.contentHash, raw: raw);
    final pending = _pendingQuality.remove(chapterIndex);
    if (pending != null && content.quality == null) {
      _contentCache[chapterIndex] = content.withQuality(pending);
      if (pending.isAbnormal && !_disposed) {
        _publishQualityUpdate(
          ChapterQualityUpdate(
            chapterIndex: chapterIndex,
            summary: pending,
            repaired: false,
          ),
        );
      }
    }
  }

  Future<List<ReplaceRule>> _ensureEnabledReplaceRules() {
    final dao = replaceDao;
    if (dao == null || !book.getUseReplaceRule()) {
      return Future<List<ReplaceRule>>.value(const <ReplaceRule>[]);
    }
    _ruleChanges ??= dao.watchChanges().listen((_) => _forgetEnabledRules());
    final cached = _enabledRules;
    if (cached != null) return Future<List<ReplaceRule>>.value(cached);
    final inFlight = _enabledRulesInFlight;
    if (inFlight != null) return inFlight;
    final cacheGeneration = _contentCacheGeneration;
    final rulesRevision = _rulesRevision;
    late final Future<List<ReplaceRule>> task;
    task = () async {
      try {
        final rules = await dao.getEnabledForBookUrl(
          book.name,
          book.origin,
          book.bookUrl,
        );
        if (cacheGeneration == _contentCacheGeneration &&
            rulesRevision == _rulesRevision) {
          _enabledRules = rules;
        }
        return rules;
      } finally {
        if (identical(_enabledRulesInFlight, task)) {
          _enabledRulesInFlight = null;
        }
      }
    }();
    _enabledRulesInFlight = task;
    return task;
  }

  Future<BookSource?> _ensureSource() async {
    if (_source != null) return _source;
    if (book.origin.isEmpty || book.isLocal) return null;
    final cacheGeneration = _contentCacheGeneration;
    final source = await sourceDao.getByUrl(book.origin);
    if (cacheGeneration == _contentCacheGeneration) {
      _source = source;
    }
    return source;
  }

  ReaderChapterContentStorage? _contentStorage(int cacheGeneration) {
    final contentDao = this.contentDao;
    if (contentDao == null) return null;
    return ReaderChapterContentStorage.withMaterializer(
      book: book,
      contentStore: ReaderChapterContentStore(
        inUse: inUse,
        chapterDao: chapterDao,
        contentDao: contentDao,
      ),
      sourceDao: sourceDao,
      service: service,
      getSource: () =>
          cacheGeneration == _contentCacheGeneration ? _source : null,
      setSource: (source) {
        if (cacheGeneration == _contentCacheGeneration) {
          _source = source;
        }
      },
      resolveNextChapterUrl: (index) => chapterAt(index + 1)?.url,
      shouldStore: () => !_retired,
    );
  }

  Future<({ReaderContent content, String raw})?> _loadViaContentPipeline(
    int chapterIndex,
    BookChapter chapter,
    int cacheGeneration, {
    required bool refetch,
  }) async {
    final localExtension = localBookExtensionFromPath(book.bookUrl);
    if (book.isLocal &&
        book.bookUrl.startsWith('local://') &&
        localExtension.isNotEmpty &&
        !isSupportedLocalBookPath(book.bookUrl)) {
      throw const ReaderContentUnavailableException(
        '本地書格式不受支援，請使用 TXT 或 EPUB 檔案',
      );
    }
    final totalWatch = Stopwatch()..start();
    final storage = _contentStorage(cacheGeneration);
    if (storage == null) return null;
    final integrity = integrityService;
    if (refetch && integrity != null) {
      try {
        await integrity.preserveCurrentVersion(
          book: book,
          chapter: chapter,
          chapterIndex: chapterIndex,
        );
      } catch (error, stackTrace) {
        AppLog.e('重抓前保存舊版本失敗', error: error, stackTrace: stackTrace);
      }
    }
    final prepared = await storage.read(
      chapterIndex: chapterIndex,
      chapter: chapter,
      forceRefresh: refetch,
      saveChapterMetadata: !book.isLocal,
    );
    final storageMs = totalWatch.elapsedMilliseconds;
    if (prepared.isFailed) {
      throw ReaderContentUnavailableException(
        (prepared.failureMessage ?? prepared.content).trim(),
        cause: prepared.failureCause,
      );
    }
    var rawContent = prepared.content;
    ChapterQualitySummary? quality;
    var localQualityMs = 0;
    var localTimedOut = false;
    if (integrity != null) {
      _activeChapterIndex ??= chapterIndex;
      _cancelQualityTask(chapterIndex, reason: 'reload');
      _pendingQuality.remove(chapterIndex);
      final token = CancelToken();
      _registerQualityToken(chapterIndex, token);
      final localFuture = integrity.inspectChapter(
        book: book,
        chapter: chapter,
        chapterIndex: chapterIndex,
        chapterCount: chapterCount,
        content: prepared.content,
        rawSnapshot: prepared.rawSnapshot,
        allowAutoRepair: false,
        enableCrossSource: false,
        cancelToken: token,
      );
      ChapterInspectionOutcome? localOutcome;
      var localFailed = false;
      final qualityWatch = Stopwatch()..start();
      try {
        localOutcome = await localFuture.timeout(localQualityBudget);
      } on TimeoutException {
        localOutcome = null;
        localTimedOut = true;
      } catch (error, stackTrace) {
        localFailed = true;
        AppLog.e('正文品質檢查失敗', error: error, stackTrace: stackTrace);
      }
      localQualityMs = qualityWatch.elapsedMilliseconds;
      if (localOutcome != null) {
        rawContent = localOutcome.content;
        quality = localOutcome.summary;
        _releaseQualityToken(chapterIndex, token);
        if (quality.isWrongBookLike && !quality.repaired) {
          _startBackgroundVerification(
            chapterIndex: chapterIndex,
            chapter: chapter,
            content: localOutcome.content,
            rawSnapshot: prepared.rawSnapshot,
            localSummary: quality,
          );
        }
      } else if (localFailed || token.isCancelled || _disposed) {
        _releaseQualityToken(chapterIndex, token);
      } else {
        // 本地檢查超過短預算：先讓正文顯示，完成後再補摘要與背景跨書源驗證。
        unawaited(
          localFuture.then(
            (local) {
              if (_disposed || token.isCancelled) {
                _releaseQualityToken(chapterIndex, token);
                return;
              }
              _releaseQualityToken(chapterIndex, token);
              _applyLocalSummary(chapterIndex, local.summary);
              if (local.summary.isWrongBookLike && !local.summary.repaired) {
                _startBackgroundVerification(
                  chapterIndex: chapterIndex,
                  chapter: chapter,
                  content: local.content,
                  rawSnapshot: prepared.rawSnapshot,
                  localSummary: local.summary,
                );
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              _releaseQualityToken(chapterIndex, token);
              if (!token.isCancelled && !_disposed) {
                AppLog.w('正文品質檢查失敗：$error');
              }
            },
          ),
        );
      }
    }
    final enabledRules = await _ensureEnabledReplaceRules();
    final transformWatch = Stopwatch()..start();
    try {
      final content = await _contentTransformer.process(
        chapterIndex: chapterIndex,
        book: book,
        chapter: chapter,
        rawContent: rawContent,
        enabledRules: enabledRules,
        chineseConvertType: currentChineseConvert(),
        illustrationsDir: currentShowIllustrations()
            ? await BookIllustrationStorage.dirFor(book)
            : null,
        onRuleTimedOut: disableTimedOutRule,
      );
      transformWatch.stop();
      totalWatch.stop();
      if (totalWatch.elapsedMilliseconds >= 400) {
        AppLog.d(
          '開章耗時 ch=$chapterIndex 總=${totalWatch.elapsedMilliseconds}ms '
          '取文=${storageMs}ms 本機品質=${localQualityMs}ms'
          '${localTimedOut ? '（逾時改背景）' : ''} '
          '轉換=${transformWatch.elapsedMilliseconds}ms',
        );
      }
      return (content: content.withQuality(quality), raw: rawContent);
    } on ReaderContentTransformException catch (error) {
      throw ReaderContentUnavailableException(error.message);
    }
  }

  /// 書源從舊網址搬家（[AppEventBus.sourceMoved]）：資料庫裡這本書、已下載
  /// 的正文與書本資料夾都已經改記新網址。照資料庫換上，之後的章照新書源抓、
  /// 照新網址讀已下載的正文；照舊網址讀的書源與替換規則作廢。
  Future<void> _followMove(SourceMovedEvent event) async {
    if (_disposed || event.fromUrl != _origin) return;
    _origin = event.toUrl;
    final stored = await bookDao.getByUrl(book.bookUrl);
    if (_disposed) return;
    if (stored != null) {
      book
        ..origin = stored.origin
        ..originName = stored.originName
        ..coverLocalPath = stored.coverLocalPath
        ..customCoverLocalPath = stored.customCoverLocalPath;
    } else {
      book.origin = event.toUrl;
    }
    _origin = book.origin;
    _source = null;
    _forgetEnabledRules();
    onOriginMoved?.call();
  }

  /// 規則表改過了：快取的規則清單作廢，下一章重新讀。
  void _forgetEnabledRules() {
    _rulesRevision += 1;
    _enabledRules = null;
    _enabledRulesInFlight = null;
  }

  /// 不再用了（閱讀器關掉）：停止跟著規則表的變動與書源搬家。
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _retired = true;
    for (final token in _qualityTokens.values) {
      if (!token.isCancelled) token.cancel('reader closed');
    }
    _qualityTokens.clear();
    _qualityTasks.clear();
    _pendingQuality.clear();
    unawaited(_ruleChanges?.cancel());
    _ruleChanges = null;
    unawaited(_moves?.cancel());
    _moves = null;
    _qualityUpdates.dispose();
  }

  bool _disposed = false;

  /// 套用正文時跑超過逾時的規則照 Legado 停用：開關關掉、存進資料庫，之後
  /// 的章不再帶它；這一章照其他規則處理完（[ReaderContentTransformWorker]）。
  /// 快取當下就作廢：重新讀規則排在停用之後，讀到的是停用後的。
  ///
  /// 停用一定要讓讀者看到提示（[onReplaceRuleDisabled]）。閱讀器已經關掉
  /// 時（還在預載的章才逾時）說不了，就先不停用：下次開書再逾時時，在畫面
  /// 上停用並提示。選字與替換規則面板找原文時規則逾時，也照這樣停用
  /// （和畫面上那次一樣，`ReaderContentTransformer.ruleStageParagraphs`）。
  void disableTimedOutRule(ReplaceRule rule) {
    if (_disposed) return;
    _forgetEnabledRules();
    final dao = replaceDao;
    if (dao != null) {
      unawaited(
        dao.updateEnabled(rule.id, false).catchError((
          Object error,
          StackTrace stackTrace,
        ) {
          AppLog.e('停用跑太久的替換規則失敗', error: error, stackTrace: stackTrace);
        }),
      );
    }
    onReplaceRuleDisabled?.call(rule);
  }

  ChapterIntegrityService _requireIntegrity() {
    final service = integrityService;
    if (service == null) {
      throw const ReaderContentUnavailableException('找不到內容檢查服務');
    }
    return service;
  }

  Future<String?> _storedChapterContent(int chapterIndex) async {
    final chapter = chapterAt(chapterIndex);
    final dao = contentDao;
    if (chapter == null || dao == null) return null;
    return dao.getContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapter.url,
      ),
    );
  }

  /// 手動重新檢查一章：不看先前的檢查結果與跨書源比對快取，重新判定已存正文。
  /// 尊重既有信心門檻（高信心才自動換用替代內容），保留原文版本與目前頁面
  /// 位置；需要時由 [qualityUpdates] 通知閱讀器原地重載。
  Future<ChapterInspectionOutcome> recheckChapter(
    int chapterIndex, {
    CancelToken? cancelToken,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final chapter = chapterAt(chapterIndex);
    if (chapter == null) {
      throw const ReaderContentUnavailableException('找不到章節');
    }
    final integrity = _requireIntegrity();
    final stored = await _storedChapterContent(chapterIndex);
    if (stored == null || stored.trim().isEmpty) {
      throw const ReaderContentUnavailableException('這一章還沒有存下來的正文，請重新取得本章或換源');
    }
    final token = cancelToken ?? CancelToken();
    _cancelQualityTask(chapterIndex, reason: 'manual recheck');
    _registerQualityToken(chapterIndex, token);
    try {
      if (token.isCancelled) throw const ChapterCheckCancelledException();
      final ChapterInspectionOutcome outcome;
      try {
        outcome = await integrity
            .inspectChapter(
              book: book,
              chapter: chapter,
              chapterIndex: chapterIndex,
              content: stored,
              chapterCount: chapterCount,
              allowAutoRepair: true,
              enableCrossSource: true,
              bypassVerificationCache: true,
              cancelToken: token,
            )
            .timeout(
              timeout,
              onTimeout: () {
                if (!token.isCancelled) token.cancel('manual recheck timeout');
                throw const ChapterRepairException('檢查本章逾時，請稍後再試');
              },
            );
      } on ChapterRepairException {
        rethrow;
      } catch (error) {
        if (token.isCancelled) {
          throw const ChapterCheckCancelledException();
        }
        rethrow;
      }
      if (token.isCancelled) throw const ChapterCheckCancelledException();
      if (_disposed) return outcome;
      AppLog.d(
        '手動正文檢查 ch=$chapterIndex kind=${outcome.summary.kind.name} '
        'repaired=${outcome.repairedNow}',
      );
      _applyBackgroundOutcome(chapterIndex, outcome);
      return outcome;
    } finally {
      _releaseQualityToken(chapterIndex, token);
    }
  }

  Future<ChapterInspectionOutcome> refetchCurrentChapter(
    int chapterIndex,
  ) async {
    final chapter = chapterAt(chapterIndex);
    if (chapter == null) {
      throw const ReaderContentUnavailableException('找不到章節');
    }
    final service = _requireIntegrity();
    final previous = await _storedChapterContent(chapterIndex);
    return service.refetchFromCurrentSource(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      chapterCount: chapterCount,
      previousContent: previous,
    );
  }

  Future<ChapterInspectionOutcome> fetchAlternativeForChapter(
    int chapterIndex,
  ) async {
    final chapter = chapterAt(chapterIndex);
    if (chapter == null) {
      throw const ReaderContentUnavailableException('找不到章節');
    }
    final service = _requireIntegrity();
    final current =
        await _storedChapterContent(chapterIndex) ??
        _rawContents[chapterIndex]?.raw ??
        '';
    return service.fetchFromAlternative(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      chapterCount: chapterCount,
      currentContent: current,
    );
  }

  Future<SafeCleanupPlan> previewCleanupForChapter(int chapterIndex) async {
    final current =
        await _storedChapterContent(chapterIndex) ??
        _rawContents[chapterIndex]?.raw ??
        '';
    return previewSafeCleanup(current);
  }

  Future<ChapterInspectionOutcome> applySafeCleanupForChapter(
    int chapterIndex,
    SafeCleanupPlan plan,
  ) async {
    final chapter = chapterAt(chapterIndex);
    if (chapter == null) {
      throw const ReaderContentUnavailableException('找不到章節');
    }
    return _requireIntegrity().applySafeCleanup(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
      plan: plan,
    );
  }

  Future<ChapterInspectionOutcome> undoSafeCleanupForChapter(
    int chapterIndex,
  ) async {
    final chapter = chapterAt(chapterIndex);
    if (chapter == null) {
      throw const ReaderContentUnavailableException('找不到章節');
    }
    return _requireIntegrity().undoSafeCleanup(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
    );
  }

  Future<String?> originalContentForChapter(int chapterIndex) {
    final service = _requireIntegrity();
    return service.getOriginalContent(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: chapterIndex,
    );
  }

  Future<ChapterInspectionOutcome> restoreOriginalForChapter(
    int chapterIndex,
  ) async {
    final chapter = chapterAt(chapterIndex);
    if (chapter == null) {
      throw const ReaderContentUnavailableException('找不到章節');
    }
    return _requireIntegrity().restoreOriginal(
      book: book,
      chapter: chapter,
      chapterIndex: chapterIndex,
    );
  }

  int _normalizeChapterIndex(int chapterIndex) {
    if (_chapters.isEmpty) return chapterIndex < 0 ? 0 : chapterIndex;
    return chapterIndex.clamp(0, _chapters.length - 1).toInt();
  }
}
