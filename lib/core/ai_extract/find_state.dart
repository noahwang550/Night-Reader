import 'package:night_reader/core/ai_extract/title_normalizer.dart';

enum FindPhase { confirming, searching, results }

/// 以圖／文字搜書的狀態機（ADR 0095）：選輸入 → 確認書名 → 逐本搜尋 → 結果。
/// 保留不可變，方便測試與 UI 重建。
///
/// - 確認頁：每本可改可刪可加；「可能是書名」（likely）照樣列出但預設不勾選。
/// - 搜尋：最多 [start] 的 limit 本；每本最多 50 秒、同時 2 本，由 UI 層照
///   [parallel] / [perBookTimeout] 調度（這裡只管狀態與進度）。
/// - 隨時可 [stop]；已完成的仍陳列，未搜的不補。
final class FindState {
  FindState._({
    required this.phase,
    required this.titles,
    required this.selected,
    required this.queue,
    required this.done,
    required this.added,
    required this.needsConfirm,
    required this.notFound,
  });

  factory FindState.confirming(List<ExtractedTitle> titles) => FindState._(
    phase: FindPhase.confirming,
    titles: titles,
    selected: [
      for (final t in titles)
        if (t.confidence != 'likely') t.title,
    ],
    queue: const [],
    done: 0,
    added: const [],
    needsConfirm: const [],
    notFound: const [],
  );

  final FindPhase phase;
  final List<ExtractedTitle> titles;

  /// 確認頁勾選的書名（照使用者選的順序）。
  final List<String> selected;

  /// 還沒搜的書名；搜完（或停止）後清空。
  final List<String> queue;
  final int done;

  /// 已自動加入／需確認／沒找到的書名，照完成順序。
  final List<String> added;
  final List<String> needsConfirm;
  final List<String> notFound;

  /// 每本最多等 50 秒、同時 2 本（ADR 0095 上限，UI 調度用）。
  static const Duration perBookTimeout = Duration(seconds: 50);
  static const int parallel = 2;
  static const int defaultLimit = 30;

  FindState toggle(String title) {
    if (phase != FindPhase.confirming) return this;
    final next = [...selected];
    if (next.contains(title)) {
      next.remove(title);
    } else {
      next.add(title);
    }
    return FindState._(
      phase: phase,
      titles: titles,
      selected: next,
      queue: queue,
      done: done,
      added: added,
      needsConfirm: needsConfirm,
      notFound: notFound,
    );
  }

  FindState start({int? limit}) {
    if (phase != FindPhase.confirming || selected.isEmpty) return this;
    final cap = limit ?? defaultLimit;
    return FindState._(
      phase: FindPhase.searching,
      titles: titles,
      selected: selected,
      queue: selected.take(cap).toList(),
      done: 0,
      added: added,
      needsConfirm: needsConfirm,
      notFound: notFound,
    );
  }

  FindState markDone(String title, {required bool added}) {
    if (phase != FindPhase.searching) return this;
    final queue = [...this.queue]..remove(title);
    final nextAdded = added ? [...this.added, title] : this.added;
    final finished = queue.isEmpty;
    return FindState._(
      phase: finished ? FindPhase.results : FindPhase.searching,
      titles: titles,
      selected: selected,
      queue: queue,
      done: done + 1,
      added: nextAdded,
      needsConfirm: added ? needsConfirm : [...needsConfirm, title],
      notFound: notFound,
    );
  }

  FindState stop() => FindState._(
    phase: FindPhase.results,
    titles: titles,
    selected: selected,
    queue: const [],
    done: done,
    added: added,
    needsConfirm: needsConfirm,
    notFound: notFound,
  );
}
