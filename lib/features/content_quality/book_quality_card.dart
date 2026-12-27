import 'package:flutter/material.dart';
import 'package:night_reader/core/content_quality/chapter_integrity_service.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';

/// 書詳情頁的「正文檢查」卡片：顯示異常章數與狀態，點開處理或批次檢查。
class BookQualityCard extends StatelessWidget {
  const BookQualityCard({
    super.key,
    required this.overview,
    required this.onOpen,
    this.onBatchCheck,
    this.onWholeBookSwitch,
  });

  final BookQualityOverview overview;
  final VoidCallback onOpen;
  final VoidCallback? onBatchCheck;
  final VoidCallback? onWholeBookSwitch;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final parts = <String>[
      '發現 ${overview.abnormalCount} 章正文異常',
      if (overview.wrongBookCount > 0) '串書／重複 ${overview.wrongBookCount} 章',
      if (overview.repairedCount > 0) '已修復 ${overview.repairedCount} 章',
    ];
    return Material(
      color: scheme.errorContainer.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.fact_check_outlined, color: scheme.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const UiText('正文檢查'),
                      const SizedBox(height: 2),
                      UiText(parts.join('・')),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (overview.shouldOfferWholeBookSwitch &&
                    onWholeBookSwitch != null)
                  TextButton(
                    onPressed: onWholeBookSwitch,
                    child: const UiText('整本換源'),
                  ),
                if (onBatchCheck != null)
                  TextButton(
                    onPressed: onBatchCheck,
                    child: const UiText('批次檢查'),
                  ),
                TextButton(onPressed: onOpen, child: const UiText('查看處理')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
