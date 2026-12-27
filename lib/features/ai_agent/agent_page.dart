import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'package:night_reader/core/ai_agent/confirmation.dart';
import 'package:night_reader/core/ai_repair/agent_loop.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/shared/theme/app_chrome.dart';
import 'package:night_reader/shared/theme/app_text_styles.dart';
import 'package:night_reader/shared/theme/app_tokens.dart';
import 'package:night_reader/shared/widgets/glass/glass.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';

/// 夜讀助手對話頁（ADR 0096／0098 P1＋P2）：讀者用自然語言說要幹嘛，模型選工具。
/// 唯讀工具直接回話；寫入工具（[writeToolNames]）先出確認卡，按允許才執行。
///
/// 模型請求 [ask] 與寫入執行 [executor] 都注入，便于測試；App 裡由浮動按鈕
/// 帶入用「找書模型」建好的 `AiChatClient` 與真正的寫入動作。核心閱讀不經過
/// 這裡（硬邊界 1），模型不可用時只這一頁顯示錯誤、不影響其他地方。
class AgentPage extends StatefulWidget {
  const AgentPage({
    super.key,
    required this.ask,
    this.executor,
    this.title = '夜讀助手',
  });

  final AgentAsk ask;

  /// 執行寫入工具（收到確認卡 id）；null 時寫入工具只出卡不執行。
  final Future<bool> Function(String cardId)? executor;
  final String title;

  static const Set<String> writeToolNames = {
    'add_to_shelf',
    'download_book',
    'remove_from_shelf',
    'change_source',
  };

  @override
  State<AgentPage> createState() => _AgentPageState();
}

class _AgentPageState extends State<AgentPage> {
  final TextEditingController _input = TextEditingController();
  final List<({String role, String text})> _messages = [];
  final List<ConfirmationCard> _cards = [];
  bool _busy = false;
  String? _error;

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _messages.add((role: 'user', text: text));
      _input.clear();
      _busy = true;
      _error = null;
    });
    try {
      final reply = await widget.ask([AiMessage.user(text)], CancelToken());
      if (!mounted) return;
      setState(() {
        if (reply.content.isNotEmpty) {
          _messages.add((role: 'assistant', text: reply.content));
        }
        for (final call in reply.toolCalls) {
          if (AgentPage.writeToolNames.contains(call.name)) {
            _cards.add(
              ConfirmationCard(
                id: call.id,
                tool: call.name,
                args: const {},
                preview: '執行 ${call.name}',
              ),
            );
          }
        }
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _busy = false;
      });
    }
  }

  Future<void> _confirm(ConfirmationCard card) async {
    if (widget.executor == null) return;
    final ok = await widget.executor!(card.id);
    if (!mounted) return;
    if (ok) {
      setState(() {
        _cards.removeWhere((c) => c.id == card.id);
        _messages.add((role: 'assistant', text: '已執行 ${card.tool}'));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chrome = AppChrome.of(context);
    final topInset = AppGlass.headerBottomOf(MediaQuery.paddingOf(context).top);
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: chrome.groupedBackground,
      appBar: GlassNavHeader(title: widget.title),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppGrouped.margin,
                topInset,
                AppGrouped.margin,
                AppSpacing.lg,
              ),
              children: [
                for (final message in _messages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UiText(
                          message.role,
                          style: AppTextStyles.labelXs.copyWith(
                            color: chrome.sectionText,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        UiText(
                          message.text,
                          style: AppTextStyles.bodyMd.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final card in _cards)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: chrome.groupedSurface,
                      borderRadius: BorderRadius.circular(AppGrouped.radius),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: UiText(
                            '確認：${card.preview}',
                            style: AppTextStyles.bodySm.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        // 沒接寫入執行時不顯示可按的「允許」，避免讀者按了沒反應。
                        if (widget.executor == null)
                          UiText(
                            '尚未開放寫入',
                            style: AppTextStyles.bodySm.copyWith(
                              color: chrome.sectionText,
                            ),
                          )
                        else
                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, AppGlass.buttonSize),
                              tapTargetSize: MaterialTapTargetSize.padded,
                            ),
                            onPressed: () => _confirm(card),
                            child: const UiText('允許'),
                          ),
                      ],
                    ),
                  ),
                if (_error != null)
                  UiText(
                    _error!,
                    style: AppTextStyles.bodySm.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppGrouped.margin,
                AppSpacing.sm,
                AppGrouped.margin,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      decoration: const InputDecoration(
                        hintText: '問我任何事',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, AppGlass.buttonSize),
                    ),
                    onPressed: _busy ? null : _send,
                    child: const UiText('送出'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
