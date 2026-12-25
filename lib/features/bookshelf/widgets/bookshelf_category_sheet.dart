import 'package:flutter/material.dart';

import 'package:night_reader/core/chinese/ui_language.dart';
import 'package:night_reader/core/taxonomy/book_taxonomy.dart';
import 'package:night_reader/core/taxonomy/taxonomy_display.dart';
import 'package:night_reader/features/bookshelf/bookshelf_provider.dart';
import 'package:night_reader/shared/theme/app_chrome.dart';
import 'package:night_reader/shared/theme/app_tokens.dart';
import 'package:night_reader/shared/theme/app_text_styles.dart';
import 'package:night_reader/shared/widgets/glass/glass.dart';
import 'package:night_reader/shared/widgets/lists/grouped_list.dart';
import 'package:night_reader/shared/widgets/popups/app_bottom_sheet.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';

/// 書架的分類瀏覽面板：多層分類樹（可展開子分類）與標籤，與使用者分組並存。
Future<void> showShelfCategorySheet(
  BuildContext context,
  BookshelfProvider provider,
) {
  return AppBottomSheet.showCustom<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ShelfCategorySheet(provider: provider),
  );
}

class _ShelfCategorySheet extends StatefulWidget {
  const _ShelfCategorySheet({required this.provider});

  final BookshelfProvider provider;

  @override
  State<_ShelfCategorySheet> createState() => _ShelfCategorySheetState();
}

class _ShelfCategorySheetState extends State<_ShelfCategorySheet> {
  final Set<String> _expanded = {};

  @override
  void initState() {
    super.initState();
    // 預設展開目前選取分類的祖先，讓目前位置看得到。
    final active = widget.provider.activeCategoryFilter;
    if (active != null) {
      var current = widget.provider.taxonomy.categoryById(active);
      var guard = 0;
      while (current?.parentId != null && guard++ < 16) {
        _expanded.add(current!.parentId!);
        current = widget.provider.taxonomy.categoryById(current.parentId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) {
        final provider = widget.provider;
        final taxonomy = provider.taxonomy;
        final hasFilter = provider.hasClassificationFilter;
        return AppBottomSheet(
          title: '分類篩選',
          maxHeightFactor: 0.84,
          trailing: GlassTextButton(
            label: '重設',
            onPressed: hasFilter ? provider.clearClassificationFilters : null,
          ),
          children: [
            if (taxonomy.categories.isEmpty)
              const GroupedSection(
                topGap: 0,
                children: [
                  GroupedRow(
                    title: '分類表尚未載入',
                    subtitle: '稍後再開一次，或先改用書架分組。',
                    showChevron: false,
                  ),
                ],
              )
            else ...[
              GroupedSection(
                topGap: 0,
                children: [
                  GroupedRow(
                    title: '全部書籍',
                    translateTitle: false,
                    leading: const GroupedIconTile(
                      Icons.select_all_rounded,
                      tint: AppTint.gold,
                    ),
                    trailing: !hasFilter
                        ? Icon(
                            Icons.check_rounded,
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    showChevron: false,
                    onTap: provider.clearClassificationFilters,
                  ),
                  ..._categoryRows(
                    context,
                    provider,
                    taxonomy,
                    taxonomy.roots(),
                    0,
                  ),
                ],
              ),
              if (taxonomy.tags.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppGrouped.margin,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UiText(
                        '標籤',
                        style: AppTextStyles.uiSm.copyWith(
                          color: AppChrome.of(context).sectionText,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final tag in taxonomy.tags)
                            _TagChoice(
                              label: taxonomyText(context, tag.name),
                              selected: provider.activeTagFilter == tag.name,
                              onTap: () => provider.setTagFilter(
                                provider.activeTagFilter == tag.name
                                    ? null
                                    : tag.name,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        );
      },
    );
  }

  List<Widget> _categoryRows(
    BuildContext context,
    BookshelfProvider provider,
    BookTaxonomy taxonomy,
    List<TaxonomyCategory> categories,
    int depth,
  ) {
    final active = provider.activeCategoryFilter;
    final rows = <Widget>[];
    for (final category in categories) {
      final children = taxonomy.childrenOf(category.id);
      final expanded = _expanded.contains(category.id);
      final selected = active == category.path;
      final hasChildren = children.isNotEmpty;
      rows.add(
        GroupedRow(
          title: taxonomyText(context, category.name),
          translateTitle: false,
          titleWidget: Padding(
            padding: EdgeInsets.only(left: depth * 16.0),
            child: UiText(
              taxonomyText(context, category.name),
              translate: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          leading: GroupedIconTile(
            hasChildren ? Icons.folder_rounded : Icons.label_outline_rounded,
            tint: selected ? AppTint.gold : AppTint.azurite,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected)
                Icon(
                  Icons.check_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
              if (hasChildren)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  tooltip: context.ui(expanded ? '收合子分類' : '展開子分類'),
                  icon: Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 20,
                    color: AppChrome.of(context).sectionText,
                  ),
                  onPressed: () {
                    setState(() {
                      if (!_expanded.remove(category.id)) {
                        _expanded.add(category.id);
                      }
                    });
                  },
                ),
            ],
          ),
          showChevron: false,
          onTap: () =>
              provider.setCategoryFilter(selected ? null : category.path),
        ),
      );
      if (hasChildren && expanded) {
        rows.addAll(
          _categoryRows(context, provider, taxonomy, children, depth + 1),
        );
      }
    }
    return rows;
  }
}

class _TagChoice extends StatelessWidget {
  const _TagChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chrome = AppChrome.of(context);
    return Material(
      color: selected
          ? scheme.primary.withValues(alpha: 0.16)
          : chrome.groupedSurface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? scheme.primary.withValues(alpha: 0.7)
              : chrome.sectionText.withValues(alpha: 0.18),
          width: 0.6,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: UiText(
            label,
            translate: false,
            style: AppTextStyles.bodyXs.copyWith(
              color: selected ? scheme.primary : chrome.sectionText,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
