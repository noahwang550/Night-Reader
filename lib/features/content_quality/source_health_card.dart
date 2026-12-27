import 'package:flutter/material.dart';
import 'package:night_reader/core/content_quality/source_quality_health.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';

/// 書詳情的「書源品質」卡片：本書／整份書源的串書與驗證統計，
/// 降級或隔離時提示換源。
class SourceHealthCard extends StatelessWidget {
  const SourceHealthCard({
    super.key,
    required this.health,
    required this.sourceName,
    this.onSwitchSource,
  });

  final SourceQualityHealth health;
  final String sourceName;
  final VoidCallback? onSwitchSource;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final degraded = health.isDegraded;
    final lines = <String>[
      if (sourceName.trim().isNotEmpty) '目前書源：$sourceName',
      '確認串書 ${health.mismatchCount} 次・驗證正常 ${health.verifiedCount} 次',
      if (health.isQuarantined)
        '書源已暫時隔離${_quarantineUntil(health.quarantinedUntil)}，建議換源'
      else if (degraded)
        '書源品質降級，建議換源',
      if (health.sourceMismatchCount > health.mismatchCount)
        '整個書源累計串書 ${health.sourceMismatchCount} 次',
    ];
    return Material(
      color: degraded
          ? scheme.errorContainer.withValues(alpha: 0.35)
          : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: degraded
                ? scheme.error.withValues(alpha: 0.35)
                : scheme.outlineVariant,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          children: [
            Icon(
              Icons.verified_user_outlined,
              color: degraded ? scheme.error : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const UiText('書源品質'),
                  const SizedBox(height: 2),
                  UiText(lines.join('\n')),
                ],
              ),
            ),
            if (onSwitchSource != null)
              TextButton(onPressed: onSwitchSource, child: const UiText('換源')),
          ],
        ),
      ),
    );
  }

  static String _quarantineUntil(DateTime? until) {
    if (until == null) return '';
    final local = until.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '（至 ${two(local.month)}-${two(local.day)} ${two(local.hour)}:${two(local.minute)}）';
  }
}
