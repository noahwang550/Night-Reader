import 'package:night_reader/core/database/app_database.dart';

/// 書源在正文檢查上的整體狀態（對應 [SourceQualityStats.status]）。
enum SourceQualityState { healthy, degraded, quarantined }

/// 一本書目前書源的正文品質統計：本書與整份書源清單的串書／驗證次數。
class SourceQualityHealth {
  const SourceQualityHealth({
    required this.mismatchCount,
    required this.verifiedCount,
    required this.sourceMismatchCount,
    required this.sourceVerifiedCount,
    required this.state,
    this.quarantinedUntil,
  });

  /// 本書範圍：已確認串書次數。
  final int mismatchCount;

  /// 本書範圍：跨書源驗證正常次數。
  final int verifiedCount;

  /// 整份書源清單累計：已確認串書次數。
  final int sourceMismatchCount;

  /// 整份書源清單累計：驗證正常次數。
  final int sourceVerifiedCount;

  /// 本書與整份清單中較嚴重的狀態。
  final SourceQualityState state;

  /// 仍在生效的隔離期限。
  final DateTime? quarantinedUntil;

  bool get isDegraded => state != SourceQualityState.healthy;
  bool get isQuarantined => state == SourceQualityState.quarantined;

  /// 有沒有值得顯示的品質紀錄（避免從未出錯的書源多一張卡）。
  bool get shouldShow =>
      mismatchCount > 0 ||
      verifiedCount > 0 ||
      sourceMismatchCount > 0 ||
      state != SourceQualityState.healthy;

  /// 從 DAO 的兩列統計（本書範圍＋清單範圍）整理成畫面用摘要。
  static SourceQualityHealth? fromRows({
    required String bookUrl,
    required List<SourceQualityStatRow> rows,
    DateTime? now,
  }) {
    SourceQualityStatRow? bookRow;
    SourceQualityStatRow? listRow;
    for (final row in rows) {
      if (row.scopeBookUrl == bookUrl) {
        bookRow = row;
      } else if (row.scopeBookUrl.isEmpty) {
        listRow = row;
      }
    }
    if (bookRow == null && listRow == null) return null;
    final at = now ?? DateTime.now();
    final nowMs = at.millisecondsSinceEpoch;
    final bookState = _stateOf(bookRow, nowMs);
    final listState = _stateOf(listRow, nowMs);
    DateTime? quarantinedUntil;
    for (final row in [bookRow, listRow]) {
      final until = row?.quarantinedUntil;
      if (until == null || until <= nowMs) continue;
      final value = DateTime.fromMillisecondsSinceEpoch(until);
      if (quarantinedUntil == null || value.isAfter(quarantinedUntil)) {
        quarantinedUntil = value;
      }
    }
    final health = SourceQualityHealth(
      mismatchCount: bookRow?.mismatchCount ?? 0,
      verifiedCount: bookRow?.verifiedCount ?? 0,
      sourceMismatchCount: listRow?.mismatchCount ?? 0,
      sourceVerifiedCount: listRow?.verifiedCount ?? 0,
      state: _worse(bookState, listState),
      quarantinedUntil: quarantinedUntil,
    );
    return health.shouldShow ? health : null;
  }

  static SourceQualityState _stateOf(SourceQualityStatRow? row, int nowMs) {
    if (row == null) return SourceQualityState.healthy;
    final until = row.quarantinedUntil;
    if (until != null && until > nowMs) return SourceQualityState.quarantined;
    if (row.status == 'quarantined' || row.status == 'degraded') {
      return SourceQualityState.degraded;
    }
    return SourceQualityState.healthy;
  }

  static SourceQualityState _worse(
    SourceQualityState a,
    SourceQualityState b,
  ) => a.index >= b.index ? a : b;
}
