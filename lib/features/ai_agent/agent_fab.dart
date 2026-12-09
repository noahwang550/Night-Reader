import 'package:flutter/material.dart';

/// 全 App 一顆的 AI Agent 浮動按鈕（ADR 0096／0098）：直徑 56 圓形玻璃鈕，
/// 右下、✦ 圖示、只有圖示不帶文字、無障礙標籤「AI Agent」。
///
/// - [show] 讓各畫面決定避讓：閱讀器平時不顯示（D6：點一下和閱讀選單同列
///   才出現，由閱讀器頁自己決定何時把 show 設 true）；有鍵盤、模態、底部面板
///   時也由宿主隐藏。P0/P1 不做拖動。
/// - [onOpen] 由根層帶入「開 Agent 頁」的動作；null 時按了不做事（例如測試）。
class AgentFab extends StatelessWidget {
  const AgentFab({super.key, required this.onOpen, this.show = true});

  final VoidCallback? onOpen;

  /// 目前畫面是否顯示這顆鈕（避讓用）。
  final bool show;

  static const double diameter = 56;

  @override
  Widget build(BuildContext context) {
    if (!show) return const SizedBox.shrink();
    return Semantics(
      label: 'AI Agent',
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: FloatingActionButton(
          heroTag: 'ai-agent-fab',
          tooltip: 'AI Agent',
          shape: const CircleBorder(),
          onPressed: onOpen,
          child: const Icon(Icons.auto_awesome, size: 24),
        ),
      ),
    );
  }
}
