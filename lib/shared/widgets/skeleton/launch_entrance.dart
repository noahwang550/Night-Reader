import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../theme/app_tokens.dart';
import '../animation_latency.dart';
import 'painted_when.dart';
import 'skeleton.dart';
import 'skeleton_reveal.dart';
import 'snapshot_sweep.dart';

/// 開 App 的進場（ADR 0025）：系統啟動畫面只有底色，Flutter 第一幀也只畫
/// 底色；開 App 的準備工作（[prepared]）很快做完、書架內容也可以顯示時，
/// 不長骨架，直接以約 [LaunchEntranceMotion.directReveal] 的整頁淡入顯示
/// 書架（ADR 0023）。資料還沒就緒時才照 [SkeletonReveal] 的方式長出骨架
/// （[LaunchEntranceMotion.growDuration]）：書架、頁首的標題與兩側按鈕、
/// 底部分頁列（書架以外用 [LaunchSkeleton]）。長出時骨架不呼吸、長到最深；
/// 長完、書也讀到了，就在靜止的畫面上一次準備好書架與封面，把骨架畫面與
/// 換好的畫面各畫成一張圖、換回骨架，清掉建書架留下的記憶體，再停
/// [LaunchEntranceMotion.idle] 就換場，不呼吸（ADR 0035）：換場的時長見
/// [LaunchEntranceMotion.revealDuration]，只把兩張圖照每個像素的橫向位置
/// 混合（[SnapshotSweep]，ADR 0031），頁首、分頁列與書架照同一條曲線由左而
/// 右換過去。長完時書還沒讀到（或準備到一半放棄），停
/// [LaunchEntranceMotion.idle] 後由左而右呼吸一口等它（[Skeleton] 底下的
/// 呼吸看這裡的 [LaunchEntranceMotion.breathing]）；呼吸時底下不做事，收住、
/// 停在最深後才準備、拍圖，再隔 [LaunchEntranceMotion.idle] 換場。動畫在動
/// 的每一格，主執行緒都不做別的事。
///
/// 包在主頁面外面；底下的頁首（`GlassNavHeader`）、分頁列與書架用
/// [maybeOf] 取得進場的狀態。從主頁面推出去的頁面不在底下，不受影響。
/// 系統要求減少動態時骨架直接到位、換場直接換好。
class LaunchEntrance extends StatefulWidget {
  const LaunchEntrance({
    super.key,
    required this.child,
    this.onFinished,
    this.prepared,
  });

  final Widget child;

  /// 整段進場結束時呼叫一次：開 App 的背景工作從這裡才開始，不和進場搶
  /// 主執行緒（ADR 0018）。
  final VoidCallback? onFinished;

  /// 開 App 的準備工作（讀書架、載入繁簡字典）做完時完成；第一幀畫完後
  /// 呼叫。資料回來會讓畫面重建一次，等它做完才決定直接顯示書架或開始長
  /// 骨架，這次重建不會落在長出的第一格。null 時第一幀畫完就開始。
  final Future<void> Function()? prepared;

  static LaunchEntranceMotion? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_LaunchEntranceScope>()
      ?.motion;

  @override
  State<LaunchEntrance> createState() => _LaunchEntranceState();
}

/// 開 App 的骨架走到哪。
enum _Timeline {
  /// 第一幀只畫底色：等開 App 的準備工作、清記憶體、停 [LaunchEntranceMotion.idle]。
  background,

  /// 骨架長出，不呼吸、長到最深。
  growing,

  /// 長完那一格畫完起：骨架靜止，書架到了就在底下準備、拍圖，再停 [LaunchEntranceMotion.idle]。
  grown,

  /// 由左而右呼吸一口；停滿 [AppMotion.launchBreathPause] 才收得住。書架在
  /// 長完時已經準備好就不經過這一段。
  breathing,

  /// 收住呼吸：每個位置把這一口呼完、停在最深。
  settling,

  /// 收住了，最後一個位置停好的那一格也畫完，畫面靜止。
  settled,
}

/// 書架第一次換成內容走到哪。
enum _Reveal {
  /// 還沒：頁首按鈕、標題、分頁列與書架都是骨架。
  none,

  /// 書架要換場了，等骨架收住。
  waiting,

  /// 整個主頁面照兩張定格畫面換場。
  playing,

  /// 換好了（或書架一開始就是內容），整段進場結束。
  done,
}

/// 進場的狀態：骨架那一條（[_Timeline]）與書架換成內容那一條（[_Reveal]）
/// 同時在走，書架可以在骨架長出時就要換場（等收住），也可以在呼吸時才拿到
/// 資料。
class LaunchEntranceMotion {
  LaunchEntranceMotion._(this._controller, {required this.sweep});

  final AnimationController _controller;

  /// 骨架出現的進度（經過的時間比例，曲線由 [SkeletonReveal] 套）；完成時才
  /// 讀進書架的內容。
  Animation<double> get skeleton => _controller;

  /// 骨架出現是不是由左而右。
  final bool sweep;

  /// 整個主頁面的定格換場，書架第一次換成內容時用（[reveal]）。
  final SnapshotSweepController screen = SnapshotSweepController();

  /// 頁首按鈕、標題與分頁列已經換成真的（[LaunchSkeleton] 聽它）。換場時換
  /// 成 true 就一直是 true，之後書架重新載入不再影響它們；長完停時拍定格畫面
  /// 時（[capture]）暫時換成真的、拍好換回來。
  ValueListenable<bool> get revealed => _revealed;
  final ValueNotifier<bool> _revealed = ValueNotifier(false);

  /// 書架第一次換成內容已經開始（[reveal] 或 [revealNow]）。
  bool get revealStarted => _reveal != _Reveal.none;

  _Timeline _timeline = _Timeline.background;
  _Reveal _reveal = _Reveal.none;

  /// 開 App 的骨架呼吸由深到淺一次的時間；一口氣是它的兩倍（0.6 秒）。和
  /// 長出對稱：長出時每個位置花 0.3 秒長好、右邊晚 0.3 秒，呼吸也是每個
  /// 位置 0.3 秒變淺、右邊晚 0.3 秒（由左而右・緩的延遲是半輪）。使用者
  /// 2026-10-24 定的；閱讀器紙上與重新載入時的骨架照舊用
  /// [AppMotion.skeletonPulse]。
  static const Duration breath = Duration(milliseconds: 300);

  /// 開 App 的骨架呼吸一輪的時長。
  static Duration get breathCycle => breath * 2;

  /// 開始呼吸後多久開始收住：呼吸半輪，收住時每個位置再把這一口氣呼完，
  /// 每個位置剛好呼一口（使用者 2026-10-23 選「固定停一口氣」）。
  static const Duration pause = breath;

  /// 資料就緒直接顯示書架時，準備工作最多在首幀後等多久；超過就照資料
  /// 未就緒的骨架路徑（ADR 0023）。
  static const Duration readyBudget = Duration(milliseconds: 200);

  /// 資料未就緒時骨架長出的時長（ADR 0023，原 0.6 秒）。
  static const Duration growDuration = Duration(milliseconds: 300);

  /// 骨架長完、兩張定格畫面拍好後，定格換場的時長（ADR 0023，原 0.6 秒）。
  static const Duration revealDuration = Duration(milliseconds: 300);

  /// 資料就緒、直接顯示書架時的整頁淡入時長（ADR 0023）。
  static const Duration directReveal = Duration(milliseconds: 180);

  /// 主執行緒的一段工作做完後，隔多久才播下一段動畫：開 App 的準備工作
  /// 之後才長骨架、長完的重建之後才呼吸、拍完兩張定格畫面之後才換場。
  /// 動畫的每一格都不和工作擠在一起，手機慢的時候工作拖長，間隔照樣在
  /// （使用者 2026-10-24 定的，原本是從開始拍起至少停 0.15 秒）。開 App
  /// 的等待預算依 ADR 0023 從 0.1 秒壓到 0.05 秒。
  static const Duration idle = Duration(milliseconds: 50);

  /// 換場前收住骨架的呼吸（[reveal]）：拍定格畫面的那幾格畫面一定停住，
  /// 呼吸到一半定住就是頓一下（使用者 2026-10-23 在手機上看到的）；先讓
  /// 每個位置把這一口氣呼完、停在最深，再在靜止的畫面上拍。
  final SkeletonRest rest = SkeletonRest();

  /// 骨架長完、停過 [LaunchEntranceMotion.idle] 後開始呼吸（[Skeleton] 聽它）；一旦開始就一直是
  /// true。長完那一格要把骨架從長出換成呼吸、整片重建一次，停一下讓這次
  /// 重建落在靜止的畫面上，呼吸的第一格才不會跟著重。
  ValueListenable<bool> get breathing => _breathing;
  final ValueNotifier<bool> _breathing = ValueNotifier(false);

  /// 資料在首幀後很快準備好：不長骨架，直接淡入書架（ADR 0023）。
  bool get isDirect => _direct.value;
  ValueListenable<bool> get direct => _direct;
  final ValueNotifier<bool> _direct = ValueNotifier(false);

  /// 書架內容已經可以顯示（`SkeletonSwitcher.loading` 為 false）。
  bool get contentReady => _contentReady;
  bool _contentReady = false;
  final Completer<void> _contentReadyFirst = Completer<void>();
  Future<void> get whenContentReady => _contentReadyFirst.future;

  /// `SkeletonSwitcher` 在每次建畫面時告訴進場內容是不是可以顯示了。
  void noteContentReady(bool ready) {
    if (_contentReady == ready) return;
    _contentReady = ready;
    if (ready && !_contentReadyFirst.isCompleted) _contentReadyFirst.complete();
  }

  /// 整段進場已經結束：之後才建的骨架照一般的節奏呼吸。
  bool get isFinished => _reveal == _Reveal.done;

  /// 開始呼吸、停過 [AppMotion.launchBreathPause] 時完成；書架在長完時已經準備好（不呼吸）或系統
  /// 要求減少動態時不停。
  Future<void> get _paused => _pauseOver.future;
  final Completer<void> _pauseOver = Completer<void>();

  /// 整段進場結束時完成。
  Future<void> get finished => _finished.future;
  final Completer<void> _finished = Completer<void>();

  /// 書架要在長完停時準備（[requestPreparation]）：長完那一格畫完時完成。
  Completer<void>? _preparationStart;

  /// 長完停時的準備做完（或放棄）時完成，之後才換場（拍好時）或開始呼吸。
  final Completer<void> _preparationDone = Completer<void>();

  /// 骨架長完時書架的資料已經到了：長完那一格畫完就在靜止的畫面上建好書架、
  /// 等封面、拍好兩張定格畫面（[capture]），清掉記憶體再隔 [LaunchEntranceMotion.idle] 就換場，
  /// 不呼吸；換場前不再做重的工作（ADR 0035）。回傳開始準備的時刻；太晚（已經排好呼吸）時回傳 null，
  /// 照呼吸收住後再準備（[settleBreath]）。重複呼叫回傳同一個。
  Future<void>? requestPreparation() {
    if (_timeline.index >= _Timeline.grown.index) return null;
    return (_preparationStart ??= Completer<void>()).future;
  }

  /// 正在做長完停時的準備（[requestPreparation]）。
  bool get preparing =>
      (_preparationStart?.isCompleted ?? false) &&
      !_preparationDone.isCompleted;

  /// 長完停時的準備做完或放棄（例如書架又回到載入中）：拍好了就換場，放棄了就開始呼吸。
  void donePreparing() {
    if (!_preparationDone.isCompleted) _preparationDone.complete();
  }

  /// 長完停時拍好兩張定格畫面：[change] 把書架換成內容，頁首按鈕、標題與
  /// 分頁列同時換成真的，拍下後 [restore] 換回骨架（[SnapshotSweepController.capture]）；
  /// 做完準備（[donePreparing]）。
  Future<void> capture({
    required VoidCallback change,
    required VoidCallback restore,
  }) async {
    var shown = false;
    try {
      await screen.capture(
        change: () {
          change();
          shown = true;
          _setRevealed(true);
        },
        restore: () {
          restore();
          shown = false;
          _setRevealed(false);
        },
      );
    } finally {
      // 拍到一半就放棄（書架又回到載入中、被拆掉）：頁首與分頁列換回骨架。
      if (shown) _setRevealed(false);
      donePreparing();
    }
  }

  /// 書架第一次換成內容：呼吸停過 [AppMotion.launchBreathPause]、收住（[rest]）後，[change] 把
  /// 書架換成內容，頁首按鈕、標題與分頁列同時換成真的，照 [screen] 換場
  /// （[sweep] 時由左而右）；播完才算整段進場結束。兩張定格畫面長完停時已經
  /// 拍好（[capture]）時，換上「之前」那張圖的下一格就開始換場；還沒拍時
  /// 這時才拍，拍好、清掉記憶體再隔 [LaunchEntranceMotion.idle] 才換場。之後再呼叫（書架重新
  /// 載入）只做 [change]。
  Future<void> reveal({
    required VoidCallback change,
    required Duration duration,
    required bool sweep,
  }) async {
    if (_reveal != _Reveal.none) {
      change();
      return;
    }
    _reveal = _Reveal.waiting;
    if (!isDirect) await settleBreath();
    // 等的期間整個進場被拆掉了（例如 App 換掉主頁面）：不再換場。
    if (_disposed) return;
    _reveal = _Reveal.playing;
    final captured = screen.captured;
    await screen.play(
      duration: isDirect ? directReveal : duration,
      sweep: isDirect ? false : sweep,
      gap: captured ? Duration.zero : idle,
      // 換場前畫面停著時清掉建書架留下的記憶體：不清的話，換場開始後約
      // 0.15 秒 Dart 趁兩格之間的空檔回收一次，手機上一次 12～13ms，超過
      // 一格（120Hz 是 8.3ms），換場途中掉一格（2026-10-25 量到）。長完停
      // 時拍好的已經在那時清過。
      settle: captured ? null : _collectGarbage,
      change: () {
        change();
        _setRevealed(true);
      },
    );
    if (!_disposed) _finish();
  }

  /// 停頓滿了、呼吸也收住（[rest]），畫面靜止時完成。開 App 的書架等它才在
  /// 骨架底下準備內容：準備的工作全落在靜止的畫面裡，呼吸的每一格底下都
  /// 不做事（ADR 0031）。重複呼叫回傳同一個。
  Future<void> settleBreath() =>
      isDirect ? Future<void>.value() : (_breathSettling ??= _settleBreath());
  Future<void>? _breathSettling;

  /// [settleBreath] 已經完成。
  bool get breathSettled => _timeline == _Timeline.settled;

  Future<void> _settleBreath() async {
    await _paused;
    _timeline = _Timeline.settling;
    await rest.settle();
    // 最後一個位置是在某一格的動畫階段停好的，那一格還沒畫：等它畫完、畫面
    // 真的靜止了，下一格才開始準備書架。不然建書架會擠進收住的最後一格。
    await SchedulerBinding.instance.endOfFrame;
    _timeline = _Timeline.settled;
  }

  /// 書架一開始就是內容（沒有骨架可換）：按鈕也直接到位。
  /// 沒有定格換場，這一下就是整個換場：先記成換場中再通知頁首，聽通知
  /// 的人讀到已經開始。
  void revealNow() {
    if (_reveal != _Reveal.none) return;
    _reveal = _Reveal.playing;
    _setRevealed(true);
    _finish();
  }

  /// 頁首與分頁列換成真的；建畫面途中（例如書架元件 initState 呼叫
  /// [revealNow]）先記著，下一格再通知，不在 build 中要求祖先重建。
  void _setRevealed(bool value) {
    if (_disposed || _revealed.value == value) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_disposed && _revealed.value != value) _revealed.value = value;
      });
      return;
    }
    _revealed.value = value;
  }

  /// 放開收住的骨架之後才算結束：放開時接著呼吸的骨架同步通知，聽的人
  /// 讀到的 [isFinished] 和 [finished] 完成的時間一致。
  void _finish() {
    rest.release();
    _reveal = _Reveal.done;
    if (!_finished.isCompleted) _finished.complete();
  }

  /// 書架在長完時已經準備好：不呼吸，骨架停在最深，直接當作收住了
  /// （[settleBreath] 不用等呼吸）。
  void _skipBreath() {
    if (!_pauseOver.isCompleted) _pauseOver.complete();
  }

  /// 資料就緒：跳過骨架長出、呼吸與定格換場，直接淡入（ADR 0023）。
  void _enterDirect() {
    if (_direct.value) return;
    // 先換好狀態再通知書架：SkeletonSwitcher 一收到就會開始準備換場。
    _timeline = _Timeline.settled;
    _skipBreath();
    _direct.value = true;
  }

  /// 開始呼吸：骨架聽 [breathing]。
  void _breathe() {
    _timeline = _Timeline.breathing;
    _breathing.value = true;
  }

  bool _disposed = false;

  void _dispose() {
    _disposed = true;
    donePreparing();
    _revealed.dispose();
    _breathing.dispose();
    _direct.dispose();
  }
}

/// 趁畫面靜止時清掉記憶體，不讓回收落在接下來的動畫裡：長骨架前清開 App
/// 留下的，書架換場前清建書架留下的（[SnapshotSweepController.play] 的
/// settle）。故意產生一批用完即丟的小物件，讓 Dart 的
/// 記憶體回收在還沒開始動畫時跑幾次。開 App 建好的畫面與讀進來的資料都還
/// 在新生區，第一次回收要把它們整批搬走，最貴；不先清，這次回收會落在
/// 呼吸開始後約 0.18 秒（呼吸每格重畫骨架會產生物件，新生區很快就滿），
/// 一格多花十幾毫秒（2026-10-24 量到）。Dart 沒有「現在回收」的 API。
///
/// 每塞約 1MB 看一次探針：一個沒人引用的物件被清掉，就是剛回收過一次；
/// 回收 [collections] 次就停，不照固定的大小塞，換手機（新生區大小不同）
/// 也剛好清夠。小實驗：回收 2 次（約 17MB）時呼吸還剩一格 7～10ms，
/// 4 次（約 50MB，電腦 debug 約 40ms）時呼吸每格都在 5ms 內。[maxBytes]
/// 只是保險，正常不會到。
void _collectGarbage({int collections = 4, int maxBytes = 256 << 20}) {
  const perCheck = 16 * 1024; // 每個 4 格的 List 約 64 位元組，一次約 1MB
  final ring = List<Object?>.filled(1024, null);
  var probe = WeakReference(Object());
  var seen = 0;
  for (var bytes = 0; seen < collections && bytes < maxBytes;) {
    for (var i = 0; i < perCheck; i++) {
      ring[i & 1023] = List<int>.filled(4, i);
    }
    bytes += perCheck * 64;
    if (probe.target == null) {
      seen++;
      probe = WeakReference(Object());
    }
  }
}

class _LaunchEntranceState extends State<LaunchEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  LaunchEntranceMotion? _motion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motion != null) return;
    // 方式與時長在第一次建畫面時定下來，播放中改設定不影響這一次。
    final reveal = SkeletonReveal.of(context);
    _controller.duration = LaunchEntranceMotion.growDuration;
    final motion = _motion = LaunchEntranceMotion._(
      _controller,
      sweep: reveal.sweeps,
    );
    // 進場整段（含長骨架前的停頓）都開著低延遲模式：幀與幀之間的空檔裡
    // Dart 不做舊生區回收，收尾不會落在長骨架與換場中（ADR 0036）。播完後由
    // [AnimationLatency] 等畫面靜止才放開。
    _latency = AnimationLatency.request();
    // 換場最後一幀還在畫時就會完成；等這一幀畫完才開始背景工作，最後一幀
    // 不必跟著等它同步的那一段。
    unawaited(
      motion.finished.then((_) => SchedulerBinding.instance.endOfFrame).then((
        _,
      ) {
        _releaseLatency();
        if (mounted) widget.onFinished?.call();
      }),
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      // 沒有長出與呼吸，也就沒有呼吸前的準備：書架到了直接換成內容。
      motion._breathe();
      motion._pauseOver.complete();
      return;
    }
    // 骨架長完，這一格整片重建：等它畫完，書架的資料已經到了就先準備書架、
    // 拍好兩張定格畫面（[LaunchEntranceMotion.requestPreparation]），清掉
    // 留下的記憶體，再停 [LaunchEntranceMotion.idle] 才開始呼吸（長完的通知在這一格建畫面之前，從
    // 那時就算的話，這一格越重、停得越短），開始呼吸才算停頓。
    void onStatus(AnimationStatus status) {
      if (!status.isCompleted || motion.isDirect) return;
      _controller.removeStatusListener(onStatus);
      SchedulerBinding.instance.endOfFrame.then((_) async {
        if (!mounted) return;
        motion._timeline = _Timeline.grown;
        final start = motion._preparationStart;
        if (start != null) {
          start.complete();
          await motion._preparationDone.future;
          if (!mounted) return;
          _collectGarbage();
        }
        _timer = Timer(LaunchEntranceMotion.idle, () {
          // 書架已經在底下建好、兩張定格畫面也拍好：不呼吸，停完就換場
          // （ADR 0035）。
          if (motion.screen.captured) {
            motion._skipBreath();
            return;
          }
          motion._breathe();
          _timer = Timer(AppMotion.launchBreathPause, () {
            if (!motion._pauseOver.isCompleted) motion._pauseOver.complete();
          });
        });
      });
    }

    _controller.addStatusListener(onStatus);
    // 第一幀只畫底色、和系統啟動畫面一樣；畫完、準備工作也做完：內容已經
    // 可以顯示而且很快完成就跳過骨架直接淡入（ADR 0023），否則清掉開 App
    // 留下的記憶體，再隔 idle 才開始長骨架。
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final budget = _readyBudget = Completer<void>();
      _readyTimer = Timer(LaunchEntranceMotion.readyBudget, () {
        if (!budget.isCompleted) budget.complete();
      });
      try {
        try {
          await widget.prepared?.call();
        } catch (error, stackTrace) {
          // 準備工作失敗也照常進場：書架自己會顯示讀不到，不能停在底色。
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'launch entrance',
              context: ErrorDescription('開 App 的準備工作失敗'),
            ),
          );
        }
        // 資料回來排的那次重建：等它畫完。
        await SchedulerBinding.instance.endOfFrame;
        if (!mounted) return;
        if (!budget.isCompleted) {
          if (!motion.contentReady) {
            await Future.any([motion.whenContentReady, budget.future]);
          }
          if (!mounted) return;
          if (motion.contentReady && !budget.isCompleted) {
            motion._enterDirect();
            return;
          }
        }
      } finally {
        _readyTimer?.cancel();
        _readyTimer = null;
        if (identical(_readyBudget, budget)) _readyBudget = null;
      }
      if (!mounted || motion.isDirect) return;
      _collectGarbage();
      _timer = Timer(LaunchEntranceMotion.idle, () {
        if (!mounted) return;
        _motion!._timeline = _Timeline.growing;
        _controller.forward();
      });
    });
  }

  /// 長骨架前的間隔、長完到呼吸的間隔與停頓，同一時間只有一個。
  Timer? _timer;

  /// 直出等待預算的計時器與訊號：進場被拆掉時一起結束。
  Timer? _readyTimer;
  Completer<void>? _readyBudget;

  /// 進場期間的低延遲模式。
  VoidCallback? _latency;

  void _releaseLatency() {
    _latency?.call();
    _latency = null;
  }

  @override
  void dispose() {
    _releaseLatency();
    _timer?.cancel();
    _readyTimer?.cancel();
    _readyTimer = null;
    final budget = _readyBudget;
    _readyBudget = null;
    if (budget != null && !budget.isCompleted) budget.complete();
    _controller.dispose();
    _motion?._dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = _motion!;
    return _LaunchEntranceScope(
      motion: motion,
      child: SnapshotSweep(controller: motion.screen, child: widget.child),
    );
  }
}

class _LaunchEntranceScope extends InheritedWidget {
  const _LaunchEntranceScope({required this.motion, required super.child});

  final LaunchEntranceMotion motion;

  @override
  bool updateShouldNotify(_LaunchEntranceScope oldWidget) =>
      !identical(motion, oldWidget.motion);
}

/// 開 App 進場時，頁首與分頁列的一個元件先畫成骨架，和書架的骨架一起
/// 出現、一起呼吸；書架換場時整個畫面一起換成真的（[LaunchEntrance]）。
/// 骨架出現由左而右時照元件中心的橫向位置決定先後，和書架的掃動對齊。
///
/// - 玻璃（頁首按鈕、分頁列、搜尋鈕）：骨架照它的大小與 [borderRadius] 畫
///   （圓鈕就是最窄的膠囊）。
/// - 一行字（[LaunchSkeleton.text]，頁首標題）：骨架是和字同寬、和字一樣高
///   的長條（同 [SkeletonLine]）。
///
/// 換成真的之前 [child] 不畫（玻璃不取樣背景）、不接點擊、不給讀屏念，但
/// 一直在元件樹裡，按鈕的狀態不丟。不在進場底下，或進場結束後才建的（例如
/// 之後才打開的分頁），直接畫 [child]。
class LaunchSkeleton extends StatefulWidget {
  const LaunchSkeleton({
    super.key,
    this.backdrop,
    this.borderRadius = AppRadius.pillShape,
    required this.child,
  }) : textStyle = null;

  const LaunchSkeleton.text({
    super.key,
    required TextStyle this.textStyle,
    required this.child,
  }) : borderRadius = AppRadius.cardXs,
       backdrop = null;

  /// 墊在骨架輪廓內的底色。底下有書卡時，只有骨架隨進場與呼吸變淡。
  final Color? backdrop;

  final BorderRadius borderRadius;

  /// [child] 是一行這個樣式的字；null 時 [child] 是一塊玻璃。
  final TextStyle? textStyle;
  final Widget child;

  @override
  State<LaunchSkeleton> createState() => _LaunchSkeletonState();
}

class _LaunchSkeletonState extends State<LaunchSkeleton> {
  /// 這個元件中心在螢幕上的橫向位置（0 左緣、1 右緣）；量到之前骨架還沒
  /// 開始出現，先取中央。
  double _u = 0.5;

  LaunchEntranceMotion? _motion;

  /// 建立時進場已經換成真的（或不在進場底下）：一直直接畫。建立時定下的
  /// 模式，之後不變；拍定格畫面時頁首暫時換成真的，這時才建的也一直直接畫，
  /// 換回骨架後不跟著變回骨架。
  bool _passThrough = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = LaunchEntrance.maybeOf(context);
    if (_motion == null) {
      _motion = motion;
      _passThrough = motion == null || motion.revealed.value;
    }
    if (_passThrough || _motion!.revealed.value) return;
    // 螢幕大小改變時（登記在這裡）重新量位置。
    MediaQuery.sizeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final box = context.findRenderObject();
    final width = MediaQuery.sizeOf(context).width;
    if (box is! RenderBox || !box.hasSize || width <= 0) return;
    final center = box.localToGlobal(box.size.center(Offset.zero));
    _u = (center.dx / width).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final motion = _motion;
    if (_passThrough || motion == null) return widget.child;
    final style = widget.textStyle;
    // 字的骨架是一條和字一樣高的長條，置中在那一行上。
    final barHeight = style == null
        ? null
        : MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
              Skeleton.barHeightFactor;
    return ValueListenableBuilder<bool>(
      valueListenable: motion.revealed,
      child: widget.child,
      builder: (context, revealed, child) {
        final hidden = !revealed;
        // 元件樹一直相同，換成真的時按鈕的狀態不丟。
        return Stack(
          fit: StackFit.passthrough,
          children: [
            PaintedWhen(
              shown: revealed,
              child: IgnorePointer(
                ignoring: hidden,
                child: ExcludeSemantics(excluding: hidden, child: child),
              ),
            ),
            if (hidden && widget.backdrop != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.backdrop,
                      borderRadius: widget.borderRadius,
                    ),
                  ),
                ),
              ),
            if (hidden)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: motion.skeleton,
                      builder: (context, _) {
                        final appeared = SkeletonReveal.incomingOpacityAt(
                          motion.skeleton.value,
                          _u,
                          sweep: motion.sweep,
                        );
                        final base = Skeleton.colorOf(context);
                        return Skeleton(
                          child: SkeletonBox(
                            width: double.infinity,
                            height: barHeight ?? double.infinity,
                            borderRadius: widget.borderRadius,
                            color: base.withValues(alpha: base.a * appeared),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
