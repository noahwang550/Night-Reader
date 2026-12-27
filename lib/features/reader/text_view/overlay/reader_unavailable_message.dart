import 'package:flutter/material.dart';
import 'package:night_reader/shared/widgets/app_state_view.dart';

/// 開書取不到正文時紙中間的原因與動作。
final class ReaderUnavailableMessage extends StatelessWidget {
  const ReaderUnavailableMessage({
    super.key,
    this.message = '閱讀內容暫時無法顯示，請稍後再試',
    this.description,
    this.detail,
    this.actions = const [],
  });

  final String message;
  final String? description;
  final List<AppStateAction> actions;

  /// 診斷出的可能原因與建議動作（例如書源連不上、需要登入）。
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final text = [
      if (description != null && description!.isNotEmpty) description!,
      if (detail != null && detail!.isNotEmpty) detail!,
    ].join('\n');
    return AppStateView(
      icon: Icons.error_outline_rounded,
      title: message,
      description: text.isEmpty ? null : text,
      tone: AppStateTone.error,
      actions: actions,
    );
  }
}
