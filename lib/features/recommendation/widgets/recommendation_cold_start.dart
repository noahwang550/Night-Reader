import 'package:flutter/material.dart';

import 'package:night_reader/shared/widgets/loading_spinner.dart';
import 'package:night_reader/shared/theme/app_chrome.dart';
import 'package:night_reader/shared/theme/app_text_styles.dart';
import 'package:night_reader/shared/theme/app_tokens.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';

const recommendationBootstrapGenres = <String>[
  '玄幻',
  '奇幻',
  '武俠',
  '仙俠',
  '都市',
  '歷史',
  '科幻',
  '懸疑',
  '言情',
  '輕小說',
];

class RecommendationColdStart extends StatefulWidget {
  const RecommendationColdStart({
    super.key,
    required this.busy,
    required this.onStart,
  });

  final bool busy;
  final Future<void> Function(List<String> categories, List<String> authors)
  onStart;

  @override
  State<RecommendationColdStart> createState() =>
      _RecommendationColdStartState();
}

class _RecommendationColdStartState extends State<RecommendationColdStart> {
  final Set<String> _selected = {};
  final TextEditingController _author = TextEditingController();

  @override
  void dispose() {
    _author.dispose();
    super.dispose();
  }

  bool get _canStart =>
      !widget.busy && (_selected.isNotEmpty || _author.text.trim().isNotEmpty);

  Future<void> _submit() async {
    if (!_canStart) return;
    final authors = _author.text
        .split(RegExp(r'[,，、\s]+'))
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
    await widget.onStart(_selected.toList(), authors);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chrome = AppChrome.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: chrome.groupedSurface,
        borderRadius: AppGrouped.cardRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UiText(
              '先告訴夜讀你喜歡什麼',
              style: AppTextStyles.bodyLg.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            UiText(
              '選幾個常看的題材，或輸入喜歡的作者；推薦只在本機計算。',
              style: AppTextStyles.bodySm.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final genre in recommendationBootstrapGenres)
                  _GenreChip(
                    label: genre,
                    selected: _selected.contains(genre),
                    onTap: () => setState(() {
                      if (!_selected.add(genre)) _selected.remove(genre);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _author,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: '喜歡的作者（可留空，多個用逗號分開）',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _canStart ? _submit : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, AppGlass.buttonSize),
                ),
                icon: widget.busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: LoadingSpinner(strokeWidth: 2),
                      )
                    : const Icon(Icons.explore_outlined, size: 18),
                label: UiText(widget.busy ? '正在找書…' : '開始推薦'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  const _GenreChip({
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
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppGlass.buttonSize),
      child: Material(
        color: selected ? scheme.primaryContainer : chrome.groupedBackground,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Center(
              widthFactor: 1,
              child: UiText(
                label,
                style: AppTextStyles.bodySm.copyWith(
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
