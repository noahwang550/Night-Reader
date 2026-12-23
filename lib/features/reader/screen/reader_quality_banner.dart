import 'package:flutter/material.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';

/// 閱讀器上方的非阻擋式提示：本章可能有亂碼／防盜／串書，或已自動修復。
class ReaderQualityBanner extends StatelessWidget {
  const ReaderQualityBanner({
    super.key,
    required this.summary,
    required this.onOpenRepair,
    this.onViewOriginal,
    this.onRefetch,
    this.onFetchAlternative,
  });

  final ChapterQualitySummary? summary;
  final VoidCallback onOpenRepair;
  final VoidCallback? onViewOriginal;
  final VoidCallback? onRefetch;
  final VoidCallback? onFetchAlternative;

  @override
  Widget build(BuildContext context) {
    final quality = summary;
    if (quality == null || !quality.isAbnormal) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final source = quality.displayedSourceName;
    final String message;
    if (quality.repaired) {
      if (quality.isWrongBookLike && source != null && source.isNotEmpty) {
        message = '本章疑似串書，已從 $source 書源取得';
      } else if (quality.isPaywallOrLogin) {
        message = '本章是付費／登入提示，內容可能不完整';
      } else {
        message = '本章正文已安全清理';
      }
    } else if (quality.isWrongBookLike) {
      message = '本章疑似串書：${quality.primaryReason}';
    } else if (quality.kind == ContentQualityKind.paywall) {
      message = '本章疑似付費章節，內容可能不完整';
    } else if (quality.kind == ContentQualityKind.loginRequired) {
      message = '本章需要登入後閱讀';
    } else {
      message = '本章正文可能異常：${quality.primaryReason}';
    }

    final actions = <Widget>[];
    if (quality.repaired && quality.hasOriginal && onViewOriginal != null) {
      actions.add(_BannerAction(label: '查看原始內容', onPressed: onViewOriginal!));
    }
    if (!quality.repaired) {
      if (quality.isWrongBookLike && onFetchAlternative != null) {
        actions.add(
          _BannerAction(label: '換源取得本章', onPressed: onFetchAlternative!),
        );
      }
      if (onRefetch != null) {
        actions.add(_BannerAction(label: '重新抓取', onPressed: onRefetch!));
      }
    }
    actions.add(_BannerAction(label: '處理', onPressed: onOpenRepair));

    return Material(
      elevation: 2,
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant),
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.warning_amber_rounded, size: 20, color: scheme.error),
            const SizedBox(width: 8),
            Expanded(
              child: UiText(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurface),
              ),
            ),
            const SizedBox(width: 4),
            Wrap(spacing: 2, children: actions),
          ],
        ),
      ),
    );
  }
}

class _BannerAction extends StatelessWidget {
  const _BannerAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: UiText(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color),
          ),
        ),
      ),
    );
  }
}
