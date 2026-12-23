import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:night_reader/core/models/recommendation/recommendation_models.dart';
import 'package:night_reader/core/models/recommendation/taste_profile.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/features/book_detail/book_detail_page.dart';
import 'package:night_reader/features/home/main_tab_scope.dart';
import 'package:night_reader/features/recommendation/recommendation_provider.dart';
import 'package:night_reader/features/recommendation/widgets/recommendation_card.dart';
import 'package:night_reader/features/recommendation/widgets/recommendation_cold_start.dart';
import 'package:night_reader/features/recommendation/widgets/recommendation_helpers.dart';
import 'package:night_reader/features/source_manager/ai_repair/ai_repair_settings_page.dart';
import 'package:night_reader/shared/layout/readable_width.dart';
import 'package:night_reader/shared/theme/app_chrome.dart';
import 'package:night_reader/shared/theme/app_text_styles.dart';
import 'package:night_reader/shared/theme/app_tokens.dart';
import 'package:night_reader/shared/widgets/app_state_view.dart';
import 'package:night_reader/shared/widgets/glass/glass.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';

class RecommendationPage extends StatefulWidget {
  const RecommendationPage({super.key, this.provider});

  /// 測試可以注入自己的 provider；平常由頁面建立。
  final RecommendationProvider? provider;

  @override
  State<RecommendationPage> createState() => _RecommendationPageState();
}

class _RecommendationPageState extends State<RecommendationPage>
    with WidgetsBindingObserver {
  late final RecommendationProvider _provider;
  late final bool _ownsProvider;
  final ValueNotifier<bool> _fallbackActive = ValueNotifier(true);
  final ValueNotifier<bool> _fallbackSwitching = ValueNotifier(false);
  late ValueListenable<bool> _active;
  late ValueListenable<bool> _switching;
  bool _initStarted = false;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.provider == null;
    _provider = widget.provider ?? RecommendationProvider();
    _active = _fallbackActive;
    _switching = _fallbackSwitching;
    _fallbackActive.addListener(_maybeStartInit);
    _fallbackSwitching.addListener(_maybeStartInit);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = MainTabScope.maybeOf(context);
    if (scope != null &&
        (!identical(scope.active, _active) ||
            !identical(scope.switching, _switching))) {
      _active.removeListener(_maybeStartInit);
      _switching.removeListener(_maybeStartInit);
      _active = scope.active;
      _switching = scope.switching;
      _active.addListener(_maybeStartInit);
      _switching.addListener(_maybeStartInit);
    }
    _maybeStartInit();
  }

  void _maybeStartInit() {
    if (_initStarted) return;
    if (!_active.value || _switching.value) return;
    _initStarted = true;
    unawaited(_provider.init());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _active.removeListener(_maybeStartInit);
    _switching.removeListener(_maybeStartInit);
    _fallbackActive.dispose();
    _fallbackSwitching.dispose();
    if (_ownsProvider) _provider.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_provider.onAppResumed());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecommendationProvider>.value(
      value: _provider,
      child: _RecommendationView(
        provider: _provider,
        active: _active,
        switching: _switching,
      ),
    );
  }
}

class _RecommendationView extends StatefulWidget {
  const _RecommendationView({
    required this.provider,
    required this.active,
    required this.switching,
  });

  final RecommendationProvider provider;
  final ValueListenable<bool> active;
  final ValueListenable<bool> switching;

  @override
  State<_RecommendationView> createState() => _RecommendationViewState();
}

class _RecommendationViewState extends State<_RecommendationView> {
  bool _dirty = false;

  bool get _open => widget.active.value && !widget.switching.value;

  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_onProvider);
    widget.active.addListener(_onVisibility);
    widget.switching.addListener(_onVisibility);
  }

  @override
  void didUpdateWidget(covariant _RecommendationView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.provider, widget.provider)) {
      oldWidget.provider.removeListener(_onProvider);
      widget.provider.addListener(_onProvider);
    }
    if (!identical(oldWidget.active, widget.active)) {
      oldWidget.active.removeListener(_onVisibility);
      widget.active.addListener(_onVisibility);
    }
    if (!identical(oldWidget.switching, widget.switching)) {
      oldWidget.switching.removeListener(_onVisibility);
      widget.switching.addListener(_onVisibility);
    }
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProvider);
    widget.active.removeListener(_onVisibility);
    widget.switching.removeListener(_onVisibility);
    super.dispose();
  }

  void _onProvider() {
    if (!_open) {
      _dirty = true;
      return;
    }
    if (mounted) setState(() {});
  }

  void _onVisibility() {
    if (!_open || !_dirty) return;
    _dirty = false;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final chrome = AppChrome.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: chrome.groupedBackground,
      appBar: GlassNavHeader(
        title: '推薦',
        actions: [
          GlassIconButton(
            icon: Icons.settings_outlined,
            tooltip: '推薦設定',
            onPressed: () => _openSettings(context),
          ),
          GlassIconButton(
            icon: Icons.refresh_rounded,
            tooltip: '重新整理推薦',
            onPressed: provider.canRefresh ? () => _refresh(context) : null,
          ),
        ],
      ),
      body: Builder(
        builder: (bodyContext) {
          final padding = MediaQuery.paddingOf(bodyContext);
          return ListView(
            padding:
                EdgeInsets.only(
                  top: padding.top + AppSpacing.sm,
                  bottom: padding.bottom + AppGrouped.sectionGap,
                ) +
                ReadableWidth.insetOf(bodyContext),
            children: [
              if (provider.loading)
                const _LoadingState()
              else ...[
                if (provider.profile case final profile?)
                  _ProfileSummary(profile: profile, provider: provider),
                if (provider.refreshing) const _RefreshingRow(),
                if (provider.offline) const _OfflineBanner(),
                if (provider.error case final error?) _ErrorState(error: error),
                if (provider.coldStart)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: RecommendationColdStart(
                      busy: provider.refreshing,
                      onStart: (categories, authors) => provider.saveBootstrap(
                        categories: categories,
                        authors: authors,
                      ),
                    ),
                  )
                else if (provider.items.isEmpty && !provider.refreshing)
                  _EmptyState(provider: provider)
                else ...[
                  if (provider.aiFallback)
                    _AiFallbackBanner(provider: provider),
                  const SizedBox(height: AppSpacing.md),
                  for (final item in provider.items)
                    RecommendationCard(
                      item: item,
                      liked: provider.isLiked(item),
                      added: provider.isAdded(item),
                      onView: () => _openDetail(context, item),
                      onAddToShelf: () => _addToShelf(context, item),
                      onLike: () => _toggleLike(context, item),
                      onNotInterested: () => _notInterested(context, item),
                    ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 120),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.lg),
          UiText(
            '正在整理你的閱讀偏好…',
            style: AppTextStyles.bodySm.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.profile, required this.provider});

  final TasteProfile profile;
  final RecommendationProvider provider;

  @override
  Widget build(BuildContext context) {
    final chrome = AppChrome.of(context);
    final scheme = Theme.of(context).colorScheme;
    final chips = <String>[
      '已讀 ${profile.readBookCount} 本',
      if (profile.finishedCount > 0) '讀完 ${profile.finishedCount} 本',
      for (final author in profile.topAuthors.take(2)) '作者：${author.display}',
      for (final category in profile.topCategories.take(2))
        '題材：${category.display}',
      if (profile.topKeywords.isNotEmpty)
        '關鍵詞：${profile.topKeywords.first.display}',
    ];
    final updated = formatRecommendationUpdatedAt(provider.lastUpdatedAt);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 15,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: UiText(
                    '偏好只在本機計算 · $updated',
                    style: AppTextStyles.bodySm.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final chip in chips) _SummaryChip(text: chip),
              _SummaryChip(
                text: provider.aiRerankEnabled ? 'AI 重排：開' : '本機推薦',
                emphasized: provider.aiRerankEnabled,
              ),
              if (provider.stale && !provider.refreshing)
                const _SummaryChip(text: '偏好有更新', emphasized: true),
            ],
          ),
          if (provider.profileDirty && !provider.refreshing)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: UiText(
                '偏好改過了，按右上角重新整理套用新的推薦。',
                style: AppTextStyles.bodySm.copyWith(color: chrome.sectionText),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.text, this.emphasized = false});
  final String text;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chrome = AppChrome.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: emphasized
            ? scheme.primaryContainer.withValues(alpha: 0.7)
            : chrome.groupedSurface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: emphasized
              ? scheme.primary.withValues(alpha: 0.35)
              : chrome.separator.withValues(alpha: 0.6),
        ),
      ),
      child: UiText(
        text,
        style: AppTextStyles.bodySm.copyWith(
          color: emphasized ? scheme.onPrimaryContainer : scheme.onSurface,
          fontWeight: emphasized ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}

class _RefreshingRow extends StatelessWidget {
  const _RefreshingRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: AppSpacing.sm),
          UiText(
            '正在從書源找書並整理推薦…',
            style: AppTextStyles.bodySm.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: UiText(
                '目前離線，先顯示上次的推薦；連上網路後會自動再試。',
                style: AppTextStyles.bodySm.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiFallbackBanner extends StatelessWidget {
  const _AiFallbackBanner({required this.provider});
  final RecommendationProvider provider;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: UiText(
              'AI 重排這次沒有套用：${provider.aiError ?? '先用本機排序'}',
              style: AppTextStyles.bodySm.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer
              .withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: UiText(
                error,
                style: AppTextStyles.bodySm.copyWith(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.provider});
  final RecommendationProvider provider;

  @override
  Widget build(BuildContext context) {
    return AppStateView(
      icon: Icons.auto_awesome_outlined,
      title: '還沒有推薦',
      description: provider.offline
          ? '目前離線，連上網路後再試；偏好仍保留在本機。'
          : '按重新整理找找看，或先標記幾本看完的書讓偏好更準。',
      primaryAction: AppStateAction(
        label: '重新整理',
        icon: Icons.refresh_rounded,
        onPressed: provider.canRefresh ? () => _refresh(context) : null,
      ),
    );
  }
}

Future<void> _refresh(BuildContext context) async {
  final provider = context.read<RecommendationProvider>();
  await provider.refresh(userRequested: true);
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  if (provider.offline) {
    messenger.showSnackBar(
      SnackBar(
        content: UiText(
          provider.items.isEmpty ? '目前離線，連上網路後再試' : '目前離線，先顯示上次的推薦',
        ),
      ),
    );
  } else if (provider.error != null) {
    messenger.showSnackBar(SnackBar(content: UiText(provider.error!)));
  }
}

Future<void> _openSettings(BuildContext context) async {
  final provider = context.read<RecommendationProvider>();
  await Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const AiRepairSettingsPage()));
  await provider.reloadAfterSettingsChange();
}

void _openDetail(BuildContext context, RecommendationItem item) {
  final book = searchBookOfItem(item);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BookDetailPage(
        searchBook: AggregatedSearchBook(
          book: book,
          sources: item.sourceLabels,
        ),
      ),
    ),
  );
}

Future<void> _addToShelf(BuildContext context, RecommendationItem item) async {
  final provider = context.read<RecommendationProvider>();
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await provider.addToShelf(item);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: UiText('《${item.title}》已加入書架')));
  } catch (_) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: UiText('目前無法加入書架')));
  }
}

Future<void> _toggleLike(BuildContext context, RecommendationItem item) async {
  final provider = context.read<RecommendationProvider>();
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await provider.toggleLike(item);
  } catch (_) {
    messenger?.showSnackBar(const SnackBar(content: UiText('回饋儲存失敗')));
  }
}

Future<void> _notInterested(
  BuildContext context,
  RecommendationItem item,
) async {
  final provider = context.read<RecommendationProvider>();
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await provider.markNotInterested(item);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: UiText('已記錄，會調整之後的推薦')));
  } catch (_) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: UiText('回饋儲存失敗')));
  }
}
