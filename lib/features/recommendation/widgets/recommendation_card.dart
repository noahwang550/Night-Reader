import 'package:flutter/material.dart';

import 'package:night_reader/core/models/recommendation/reading_status.dart';
import 'package:night_reader/core/models/recommendation/recommendation_models.dart';
import 'package:night_reader/core/models/source/book_source_logic.dart';
import 'package:night_reader/shared/theme/app_chrome.dart';
import 'package:night_reader/shared/theme/app_text_styles.dart';
import 'package:night_reader/shared/theme/app_tokens.dart';
import 'package:night_reader/shared/widgets/book/book_cover_widget.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';

class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    super.key,
    required this.item,
    required this.liked,
    required this.added,
    required this.onView,
    required this.onAddToShelf,
    required this.onLike,
    required this.onNotInterested,
  });

  final RecommendationItem item;
  final bool liked;
  final bool added;
  final VoidCallback onView;
  final VoidCallback onAddToShelf;
  final VoidCallback onLike;
  final VoidCallback onNotInterested;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chrome = AppChrome.of(context);
    final scheme = theme.colorScheme;
    final subtitle = [
      if ((item.author ?? '').trim().isNotEmpty) item.author!.trim(),
      if ((item.kind ?? '').trim().isNotEmpty) item.kind!.trim(),
    ].join(' · ');
    final labels = item.sourceLabels;
    final sourceLine = labels.length > 3
        ? '${labels.take(3).join(' · ')} 等 ${labels.length} 個書源'
        : labels.join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: chrome.groupedSurface,
          borderRadius: AppGrouped.cardRadius,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BookCoverWidget(
                    bookName: item.title,
                    bookUrl: item.bookUrl,
                    origin: item.origin,
                    coverUrl: item.coverUrl,
                    kind: BookSourceKind.ofBookType(item.bookType),
                    author: item.author,
                    width: 58,
                    height: 80,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: UiText(
                                item.title,
                                style: AppTextStyles.bodyBase.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.provenance == RecommendationProvenance.ai)
                              _Tag(text: 'AI 重排', color: scheme.primary),
                          ],
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          UiText(
                            subtitle,
                            style: AppTextStyles.bodySm.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (sourceLine.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          UiText(
                            sourceLine,
                            style: AppTextStyles.bodySm.copyWith(
                              color: scheme.onSurfaceVariant.withValues(
                                alpha: 0.85,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    size: 16,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: UiText(
                      item.reason,
                      style: AppTextStyles.bodySm.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  FilledButton.icon(
                    onPressed: added ? null : onAddToShelf,
                    icon: Icon(
                      added ? Icons.check_rounded : Icons.add_rounded,
                      size: 18,
                    ),
                    label: UiText(added ? '已加入' : '加入書架'),
                    style: _primaryButtonStyle,
                  ),
                  TextButton.icon(
                    onPressed: onView,
                    icon: const Icon(Icons.menu_book_outlined, size: 18),
                    label: const UiText('詳情'),
                    style: _buttonStyle,
                  ),
                  TextButton.icon(
                    onPressed: onLike,
                    icon: Icon(
                      liked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 18,
                    ),
                    label: UiText(liked ? '已喜歡' : '喜歡'),
                    style: _buttonStyle.copyWith(
                      foregroundColor: WidgetStatePropertyAll(
                        liked ? scheme.primary : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onNotInterested,
                    icon: const Icon(Icons.visibility_off_outlined, size: 18),
                    label: const UiText('不感興趣'),
                    style: _buttonStyle.copyWith(
                      foregroundColor: WidgetStatePropertyAll(
                        scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static final ButtonStyle _primaryButtonStyle = FilledButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    minimumSize: const Size(0, AppGlass.buttonSize),
    iconSize: 18,
  );

  static final ButtonStyle _buttonStyle = TextButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    minimumSize: const Size(0, AppGlass.buttonSize),
    iconSize: 18,
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: UiText(
        text,
        style: AppTextStyles.micro.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
