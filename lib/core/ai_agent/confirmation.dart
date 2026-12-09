/// 寫入確認卡（ADR 0098 D1）：模型呼叫寫入工具時不執行，先產一張卡的
/// [preview] 給讀者看，按允許才真正執行。拒絕會回一句事實讓模型改。
///
/// 這是「唯一執行入口」：[ConfirmationGate.execute] 只接受已授權
/// （[ConfirmState.approved]）且還沒執行過的卡，繞過確認直接呼叫一律回 false。
/// card 不可變，approve/reject 回新物件，原卡保持 pending。
enum ConfirmState { pending, approved, rejected, executed }

final class ConfirmationCard {
  const ConfirmationCard({
    required this.id,
    required this.tool,
    required this.args,
    required this.preview,
    this.state = ConfirmState.pending,
  });

  /// 唯一識別（UUID），execute 用它防止同一張卡執行兩次。
  final String id;
  final String tool;
  final Map<String, Object?> args;

  /// 給讀者看的可見摘要；只放可見欄位，不放金鑰、Cookie 等秘密。
  final String preview;
  final ConfirmState state;

  ConfirmationCard approve() => ConfirmationCard(
    id: id,
    tool: tool,
    args: args,
    preview: preview,
    state: ConfirmState.approved,
  );

  ConfirmationCard reject() => ConfirmationCard(
    id: id,
    tool: tool,
    args: args,
    preview: preview,
    state: ConfirmState.rejected,
  );

  ConfirmationCard markExecuted() => ConfirmationCard(
    id: id,
    tool: tool,
    args: args,
    preview: preview,
    state: ConfirmState.executed,
  );

  /// 只回可見的 preview；即使在 args 裡塞了秘密也不會被印出（ADR 0096 硬邊界 5）。
  String safePreview() => preview;
}

final class ConfirmationBatch {
  const ConfirmationBatch(this.cards);

  final List<ConfirmationCard> cards;

  ConfirmationBatch approveAll() => ConfirmationBatch([
    for (final card in cards)
      if (card.state == ConfirmState.pending) card.approve(),
  ]);
}

/// 執行的唯一入口：只接受已授權、沒執行過的卡；執行過的 id 記住，不重複寫入。
class ConfirmationGate {
  ConfirmationGate({required this.executor});

  final bool Function(String cardId) executor;
  final Set<String> _executed = {};

  bool execute(ConfirmationCard card) {
    if (card.state != ConfirmState.approved) return false;
    if (_executed.contains(card.id)) return false;
    final ok = executor(card.id);
    if (ok) _executed.add(card.id);
    return ok;
  }
}
