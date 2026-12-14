import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'package:night_reader/core/ai_agent/agent_tools.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/core/ai_repair/ai_repair_settings.dart';
import 'package:night_reader/shared/navigation/root_navigator.dart';

import 'agent_fab.dart';
import 'agent_page.dart';

/// 追蹤目前是不是閱讀器頁（ADR 0096 D6）：`BookOpenRoute` 的 route name 是
/// `reader`，在這裡設 [isReader]。掛進 `MaterialApp.navigatorObservers`。
/// 根部沒有自己的 ModalRoute，用 NavigatorObserver 比 RouteAware 可靠。
class AgentFabObserver extends NavigatorObserver {
  AgentFabObserver();

  final ValueNotifier<bool> isReader = ValueNotifier<bool>(false);
  final Set<Route<dynamic>> _routes = <Route<dynamic>>{};

  void _sync() {
    final nowReader = _routes.any((route) => route.settings.name == 'reader');
    if (isReader.value != nowReader) isReader.value = nowReader;
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    _routes.add(route);
    _sync();
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _routes.remove(route);
    _sync();
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    _routes.remove(route);
    _sync();
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    if (oldRoute != null) _routes.remove(oldRoute);
    if (newRoute != null) _routes.add(newRoute);
    _sync();
  }
}

/// 全 App 一顆 AI Agent 浮動按鈕（ADR 0096／0098）：右下 56 玻璃圓鈕，
/// 閱讀器頁（[AgentFabObserver] 追蹤）與鍵盤打開時隱藏，其餘畫面顯示。
/// 掛在根層，點擊用 rootNavigatorKey 開 [AgentPage]。
class AgentFabHost extends StatelessWidget {
  const AgentFabHost({super.key, required this.observer, required this.child});

  final AgentFabObserver observer;
  final Widget child;

  Future<AiReply> _ask(List<AiMessage> messages, CancelToken cancel) async {
    final service = await AiRepairSettings().findService();
    if (service == null) {
      throw const AiServiceException('還沒設定 AI 服務（找書模型）');
    }
    final client = AiChatClient(service);
    return client.complete(
      messages,
      tools: readOnlyTools(buildAgentRegistry()),
      cancelToken: cancel,
    );
  }

  void _open() {
    rootNavigatorKey.currentState?.push(
      MaterialPageRoute<void>(builder: (_) => AgentPage(ask: _ask)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: observer.isReader,
      builder: (context, isReader, _) {
        final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
        return Stack(
          children: [
            child,
            if (!isReader && !keyboardOpen)
              Positioned(right: 20, bottom: 20, child: AgentFab(onOpen: _open)),
          ],
        );
      },
    );
  }
}
