import 'dart:async';

import 'package:flutter/material.dart';
import 'package:night_reader/core/models/source/book_source_logic.dart';
import 'package:night_reader/features/bookshelf/bookshelf_provider.dart';
import 'package:night_reader/shared/shelf_look.dart';
import 'package:night_reader/shared/theme/app_tokens.dart';
import 'package:night_reader/shared/widgets/glass/glass_segmented.dart';
import 'package:night_reader/shared/widgets/lists/grouped_list.dart';
import 'package:night_reader/shared/widgets/popups/app_bottom_sheet.dart';

/// 「整理」面板關閉後要接著做的事；能直接改的設定選了就套用並收起面板。
enum BookshelfArrangeSheetAction {
  categories,
  manageGroups,
  shelfAudit,
  select,
  export,
}

/// 書架「整理」：布局、分類、更多三個分頁，選項直接列在同一張面板裡，
/// 不再開一層選單。
Future<BookshelfArrangeSheetAction?> showShelfArrangeSheet(
  BuildContext context,
  BookshelfProvider provider,
) {
  return AppBottomSheet.showCustom<BookshelfArrangeSheetAction>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ShelfArrangeSheet(provider: provider),
  );
}

enum _ArrangeTab { layout, classify, more }

class _ShelfArrangeSheet extends StatefulWidget {
  const _ShelfArrangeSheet({required this.provider});

  final BookshelfProvider provider;

  @override
  State<_ShelfArrangeSheet> createState() => _ShelfArrangeSheetState();
}

class _ShelfArrangeSheetState extends State<_ShelfArrangeSheet> {
  _ArrangeTab _tab = _ArrangeTab.layout;

  BookshelfProvider get _provider => widget.provider;

  void _closeWith(BookshelfArrangeSheetAction action) =>
      Navigator.of(context).pop(action);

  /// 選項和原本的選單一樣，選了就收起來，讓書架馬上照新設定顯示。
  void _pickAndClose(VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  Future<void> _selectSort(BookshelfSortMode mode) async {
    if (_provider.sortMode == mode) return;
    await Future<void>.delayed(AppMotion.viewSwitchWait);
    await _provider.setSortMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) => AppBottomSheet(
        title: '整理',
        maxHeightFactor: 0.84,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: GlassSegmented<_ArrangeTab>(
              segments: const [
                GlassSegment(_ArrangeTab.layout, '布局'),
                GlassSegment(_ArrangeTab.classify, '分類'),
                GlassSegment(_ArrangeTab.more, '更多'),
              ],
              selected: _tab,
              onChanged: (value) => setState(() => _tab = value),
            ),
          ),
          ...switch (_tab) {
            _ArrangeTab.layout => _layoutChildren(),
            _ArrangeTab.classify => _classifyChildren(),
            _ArrangeTab.more => _moreChildren(),
          },
        ],
      ),
    );
  }

  List<Widget> _layoutChildren() {
    final provider = _provider;
    return [
      GroupedSection(
        margin: EdgeInsets.zero,
        topGap: 0,
        children: [
          GroupedCheckRow(
            title: '網格',
            selected: provider.isGridView,
            onTap: () => _pickAndClose(() => provider.setGridView(true)),
          ),
          GroupedCheckRow(
            title: '列表',
            selected: !provider.isGridView,
            onTap: () => _pickAndClose(() => provider.setGridView(false)),
          ),
        ],
      ),
      GroupedSection(
        margin: EdgeInsets.zero,
        children: [
          GroupedSwitchRow(
            title: '統一封面',
            value: provider.unifiedCovers,
            onChanged: (value) =>
                _pickAndClose(() => provider.setUnifiedCovers(value)),
          ),
          GroupedSwitchRow(
            title: '列表併成一面',
            value: ShelfLook.mergedList.value,
            enabled: !provider.isGridView,
            onChanged: provider.isGridView
                ? null
                : (value) => _pickAndClose(() => provider.setMergedList(value)),
          ),
        ],
      ),
    ];
  }

  List<Widget> _classifyChildren() {
    final provider = _provider;
    return [
      GroupedSection(
        margin: EdgeInsets.zero,
        topGap: 0,
        children: [
          for (final mode in BookshelfSortMode.values)
            GroupedCheckRow(
              title: mode.label,
              selected: provider.sortMode == mode,
              onTap: () => _pickAndClose(() => unawaited(_selectSort(mode))),
            ),
        ],
      ),
      GroupedSection(
        margin: EdgeInsets.zero,
        children: [
          // 篩選一直在；書架上沒有的那一類、或書架上只有一種書時灰掉（ADR 0059）。
          for (final choice in const [
            (null, '全部類型'),
            (BookSourceKind.novel, '小說'),
            (BookSourceKind.comic, '漫畫'),
            (BookSourceKind.audio, '有聲書'),
          ])
            GroupedCheckRow(
              title: choice.$2,
              selected: provider.activeKindFilter == choice.$1,
              enabled:
                  choice.$1 == null ||
                  (provider.canFilterKinds &&
                      provider.shelfKinds.contains(choice.$1)),
              onTap: () =>
                  _pickAndClose(() => provider.setKindFilter(choice.$1)),
            ),
        ],
      ),
      GroupedSection(
        margin: EdgeInsets.zero,
        children: [
          GroupedCheckRow(
            title: '全部分組',
            selected: provider.activeGroupId == null,
            onTap: () => _pickAndClose(() => provider.setGroupFilter(null)),
          ),
          for (final group in provider.groups)
            GroupedCheckRow(
              title: group.groupName,
              translate: false,
              selected: provider.activeGroupId == group.groupId,
              onTap: () =>
                  _pickAndClose(() => provider.setGroupFilter(group.groupId)),
            ),
          GroupedRow(
            title: '管理分組',
            showChevron: true,
            onTap: () => _closeWith(BookshelfArrangeSheetAction.manageGroups),
          ),
        ],
      ),
      GroupedSection(
        margin: EdgeInsets.zero,
        children: [
          GroupedRow(
            title: provider.hasClassificationFilter ? '分類（已篩選）' : '分類',
            showChevron: true,
            onTap: () => _closeWith(BookshelfArrangeSheetAction.categories),
          ),
        ],
      ),
    ];
  }

  List<Widget> _moreChildren() {
    final hasBooks = _provider.books.isNotEmpty;
    return [
      GroupedSection(
        margin: EdgeInsets.zero,
        topGap: 0,
        children: [
          GroupedRow(
            title: '書架檢查',
            enabled: hasBooks,
            showChevron: true,
            onTap: () => _closeWith(BookshelfArrangeSheetAction.shelfAudit),
          ),
          GroupedRow(
            title: '選取',
            enabled: hasBooks,
            showChevron: true,
            onTap: () => _closeWith(BookshelfArrangeSheetAction.select),
          ),
          GroupedRow(
            title: '匯出書架',
            showChevron: true,
            onTap: () => _closeWith(BookshelfArrangeSheetAction.export),
          ),
        ],
      ),
    ];
  }
}
