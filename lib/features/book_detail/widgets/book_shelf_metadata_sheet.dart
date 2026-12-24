import 'package:flutter/material.dart';

import 'package:night_reader/core/chinese/ui_language.dart';
import 'package:night_reader/core/models/book/book_classification.dart';
import 'package:night_reader/core/taxonomy/book_status_inference.dart';
import 'package:night_reader/core/taxonomy/book_taxonomy.dart';
import 'package:night_reader/core/taxonomy/taxonomy_display.dart';
import 'package:night_reader/features/book_detail/book_detail_provider.dart';
import 'package:night_reader/shared/theme/app_chrome.dart';
import 'package:night_reader/shared/theme/app_tokens.dart';
import 'package:night_reader/shared/theme/app_text_styles.dart';
import 'package:night_reader/shared/widgets/glass/glass.dart';
import 'package:night_reader/shared/widgets/glass/glass_segmented.dart';
import 'package:night_reader/shared/widgets/lists/grouped_list.dart';
import 'package:night_reader/shared/widgets/popups/app_bottom_sheet.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';

/// 詳情頁的分類與連載狀態編輯面板；儲存後標記為使用者鎖定。
Future<void> showBookShelfMetadataSheet(
  BuildContext context,
  BookDetailProvider provider,
) async {
  // 開面板前先確認目前的分類已讀進來，避免在載入完成前打開把舊分類清掉。
  if (provider.classification == null) {
    await provider.loadClassificationMetadata(notify: false);
    if (!context.mounted) return;
  }
  return AppBottomSheet.showCustom<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _BookShelfMetadataSheet(provider: provider),
  );
}

class _CategoryPick {
  const _CategoryPick(this.id);

  final String? id;
}

class _BookShelfMetadataSheet extends StatefulWidget {
  const _BookShelfMetadataSheet({required this.provider});

  final BookDetailProvider provider;

  @override
  State<_BookShelfMetadataSheet> createState() =>
      _BookShelfMetadataSheetState();
}

class _BookShelfMetadataSheetState extends State<_BookShelfMetadataSheet> {
  late ShelfStatus _status;
  String? _categoryId;
  late Set<String> _tags;
  bool _saving = false;

  BookTaxonomy get _taxonomy => widget.provider.taxonomy;

  @override
  void initState() {
    super.initState();
    final classification = widget.provider.classification;
    _status = BookStatusInference.statusOf(
      widget.provider.book,
      tags: classification?.tags ?? const [],
      taxonomy: widget.provider.taxonomy,
    );
    _categoryId = classification?.categoryId;
    final categoryNames = {
      for (final name in widget.provider.taxonomy.categoryPathNames(
        _categoryId,
      ))
        normalizeTaxonomyText(name),
    };
    _tags = {
      for (final tag in classification?.tags ?? const <String>[])
        if (!categoryNames.contains(
          normalizeTaxonomyText(
            widget.provider.taxonomy.tagById(tag)?.name ?? tag,
          ),
        ))
          tag,
    };
  }

  Future<void> _pickCategory() async {
    final picked = await AppBottomSheet.showCustom<_CategoryPick>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) =>
          _CategoryPickerSheet(taxonomy: _taxonomy, selectedId: _categoryId),
    );
    if (picked == null || !mounted) return;
    setState(() => _categoryId = picked.id);
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final tags = [
      for (final tag in _taxonomy.tags)
        if (_tags.contains(tag.id)) tag.id,
      for (final tag in _tags)
        if (_taxonomy.tagById(tag) == null) tag,
    ];
    final result = await widget.provider.updateShelfMetadata(
      categoryId: _categoryId,
      tags: tags,
      status: _status,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (result.success) {
      Navigator.pop(context);
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: UiText(result.message)));
  }

  @override
  Widget build(BuildContext context) {
    final categoryPath = taxonomyCategoryPathLabel(
      context,
      _taxonomy,
      _categoryId,
    );
    return PopScope(
      canPop: !_saving,
      child: IgnorePointer(
        ignoring: _saving,
        child: AppBottomSheet(
          title: '分類與狀態',
          showDragHandle: false,
          trailing: GlassTextButton(
            label: _saving ? '儲存中…' : '儲存',
            emphasized: true,
            onPressed: _saving ? null : _save,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppGrouped.margin,
              ),
              child: UiText(
                '手動儲存後會鎖定這本書的分類與狀態，自動分類、背景補全與 AI 都不會覆蓋。',
                style: AppTextStyles.bodyXs.copyWith(
                  color: AppChrome.of(context).sectionText,
                ),
              ),
            ),
            GroupedSection(
              margin: EdgeInsets.zero,
              topGap: AppSpacing.md,
              children: [
                const GroupedRow(title: '連載狀態', showChevron: false),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppGrouped.margin,
                    vertical: AppSpacing.sm,
                  ),
                  child: GlassSegmented<ShelfStatus>(
                    segments: [
                      for (final status in const [
                        ShelfStatus.ongoing,
                        ShelfStatus.completed,
                        ShelfStatus.hiatus,
                        ShelfStatus.unknown,
                      ])
                        GlassSegment(status, status.label),
                    ],
                    selected: _status,
                    onChanged: (value) => setState(() => _status = value),
                  ),
                ),
              ],
            ),
            GroupedSection(
              margin: EdgeInsets.zero,
              children: [
                GroupedRow(
                  title: '書架分類',
                  value: categoryPath.isNotEmpty
                      ? categoryPath
                      : context.ui('未分類'),
                  translateValue: false,
                  showChevron: true,
                  onTap: _pickCategory,
                ),
              ],
            ),
            if (_taxonomy.tags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppGrouped.margin,
                  AppSpacing.lg,
                  AppGrouped.margin,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UiText(
                      '標籤（可複選）',
                      style: AppTextStyles.uiSm.copyWith(
                        color: AppChrome.of(context).sectionText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final tag in _taxonomy.tags)
                          _TagChoice(
                            label: taxonomyText(context, tag.name),
                            selected: _tags.contains(tag.id),
                            onTap: () => setState(() {
                              if (!_tags.remove(tag.id)) _tags.add(tag.id);
                            }),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPickerSheet extends StatelessWidget {
  const _CategoryPickerSheet({
    required this.taxonomy,
    required this.selectedId,
  });

  final BookTaxonomy taxonomy;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    void addRows(String? parentId, int depth) {
      for (final category in taxonomy.childrenOf(parentId)) {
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
              taxonomy.childrenOf(category.id).isNotEmpty
                  ? Icons.folder_rounded
                  : Icons.label_outline_rounded,
              tint: selectedId == category.path
                  ? AppTint.gold
                  : AppTint.azurite,
            ),
            trailing: selectedId == category.path
                ? Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
            showChevron: false,
            onTap: () => Navigator.pop(context, _CategoryPick(category.path)),
          ),
        );
        addRows(category.id, depth + 1);
      }
    }

    addRows(null, 0);
    return AppBottomSheet(
      title: '選擇書架分類',
      maxHeightFactor: 0.84,
      children: [
        GroupedSection(
          margin: EdgeInsets.zero,
          topGap: 0,
          children: [
            GroupedRow(
              title: '未分類',
              leading: const GroupedIconTile(
                Icons.remove_circle_outline_rounded,
                tint: AppTint.gold,
              ),
              trailing: selectedId == null
                  ? Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
              showChevron: false,
              onTap: () => Navigator.pop(context, const _CategoryPick(null)),
            ),
            ...rows,
          ],
        ),
      ],
    );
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
