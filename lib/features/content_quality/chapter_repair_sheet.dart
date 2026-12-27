import 'dart:async';

import 'package:flutter/material.dart';
import 'package:night_reader/shared/widgets/loading_spinner.dart';
import 'package:night_reader/core/content_quality/chapter_integrity_service.dart';
import 'package:night_reader/core/content_quality/chapter_rule_repair_flow.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/core/content_quality/safe_text_cleanup.dart';
import 'package:night_reader/core/content_quality/source_rule_repair_service.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/dao/replace_rule_dao.dart';
import 'package:night_reader/core/di/injection.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/shared/widgets/lists/grouped_list.dart';
import 'package:night_reader/shared/widgets/popups/app_bottom_sheet.dart';
import 'package:night_reader/shared/widgets/popups/app_dialogs.dart';
import 'package:night_reader/shared/widgets/text/ui_text.dart';

typedef ChapterRefetchCallback = Future<ChapterInspectionOutcome> Function();
typedef ChapterRuleRepairCallback = Future<SourceRuleRepairProposal> Function();
typedef ChapterRuleSaveCallback = Future<void> Function(
  SourceRuleRepairProposal proposal,
);

/// 打開單章修復面板（閱讀器與書詳情共用）。
Future<void> showChapterRepairSheet({
  required BuildContext context,
  required Book book,
  required BookChapter chapter,
  required int chapterIndex,
  required int chapterCount,
  required ChapterQualitySummary summary,
  required ChapterIntegrityService integrity,
  required Future<void> Function() onContentChanged,
  Future<void> Function()? onWholeBookSwitch,
  ChapterRefetchCallback? onRefetch,
  Future<ChapterInspectionOutcome> Function()? onFetchAlternative,
  ChapterRuleRepairCallback? onGenerateRuleRepair,
  ChapterRuleSaveCallback? onSaveRuleRepair,
}) {
  return AppBottomSheet.show<void>(
    context: context,
    title: '正文修復',
    children: [
      ChapterRepairPanel(
        book: book,
        chapter: chapter,
        chapterIndex: chapterIndex,
        chapterCount: chapterCount,
        summary: summary,
        integrity: integrity,
        onContentChanged: onContentChanged,
        onWholeBookSwitch: onWholeBookSwitch,
        onRefetch: onRefetch,
        onFetchAlternative: onFetchAlternative,
        onGenerateRuleRepair: onGenerateRuleRepair,
        onSaveRuleRepair: onSaveRuleRepair,
      ),
    ],
  );
}

class ChapterRepairPanel extends StatefulWidget {
  const ChapterRepairPanel({
    super.key,
    required this.book,
    required this.chapter,
    required this.chapterIndex,
    required this.chapterCount,
    required this.summary,
    required this.integrity,
    required this.onContentChanged,
    this.onWholeBookSwitch,
    this.onRefetch,
    this.onFetchAlternative,
    this.onGenerateRuleRepair,
    this.onSaveRuleRepair,
  });

  final Book book;
  final BookChapter chapter;
  final int chapterIndex;
  final int chapterCount;
  final ChapterQualitySummary summary;
  final ChapterIntegrityService integrity;
  final Future<void> Function() onContentChanged;
  final Future<void> Function()? onWholeBookSwitch;
  final ChapterRefetchCallback? onRefetch;
  final Future<ChapterInspectionOutcome> Function()? onFetchAlternative;
  final ChapterRuleRepairCallback? onGenerateRuleRepair;
  final ChapterRuleSaveCallback? onSaveRuleRepair;

  @override
  State<ChapterRepairPanel> createState() => _ChapterRepairPanelState();
}

class _ChapterRepairPanelState extends State<ChapterRepairPanel> {
  bool _busy = false;
  String? _statusMessage;

  String get _kindLabel => switch (widget.summary.kind) {
    ContentQualityKind.wrongBook => '疑似串書（內容是別的書）',
    ContentQualityKind.duplicate => '與其他章節重複',
    ContentQualityKind.garbled => '亂碼／防盜字元',
    ContentQualityKind.antiTheft => '防盜注入文字',
    ContentQualityKind.paywall => '付費提示',
    ContentQualityKind.loginRequired => '需要登入',
    ContentQualityKind.lengthOutlier => '字數異常',
    ContentQualityKind.empty => '內容為空',
    ContentQualityKind.clean => '正常',
  };

  Future<void> _run(String label, Future<String?> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final message = await action();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = message ?? '已完成';
      });
      await widget.onContentChanged();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = '$label失敗：$error';
      });
    }
  }

  Future<void> _refetch() => _run('重新抓取', () async {
    final outcome = widget.onRefetch != null
        ? await widget.onRefetch!()
        : await widget.integrity.refetchFromCurrentSource(
            book: widget.book,
            chapter: widget.chapter,
            chapterIndex: widget.chapterIndex,
            chapterCount: widget.chapterCount,
            previousContent: await widget.integrity.currentStoredContent(
              book: widget.book,
              chapter: widget.chapter,
            ),
          );
    return outcome.summary.isAbnormal
        ? '已重新抓取，仍有警告：${outcome.summary.primaryReason}'
        : '已重新抓取';
  });

  Future<void> _fetchAlternative() => _run('換源取得本章', () async {
    final outcome = widget.onFetchAlternative != null
        ? await widget.onFetchAlternative!()
        : await widget.integrity.fetchFromAlternative(
            book: widget.book,
            chapter: widget.chapter,
            chapterIndex: widget.chapterIndex,
            chapterCount: widget.chapterCount,
            currentContent:
                await widget.integrity.currentStoredContent(
                  book: widget.book,
                  chapter: widget.chapter,
                ) ??
                '',
          );
    final source = outcome.summary.displayedSourceName ?? '替代書源';
    return '已從「$source」取得本章';
  });

  Future<void> _previewCleanup() async {
    if (_busy) return;
    final current = await widget.integrity.currentStoredContent(
      book: widget.book,
      chapter: widget.chapter,
    );
    if (!mounted) return;
    if (current == null || current.isEmpty) {
      setState(() => _statusMessage = '目前沒有可清理的內容');
      return;
    }
    final plan = previewSafeCleanup(current);
    if (!plan.changed) {
      setState(() => _statusMessage = '沒有找到可安全清理的雜訊');
      return;
    }
    final confirmed = await showAppAlert<bool>(
      context: context,
      title: '安全清理預覽',
      message: plan.edits.map((edit) => edit.description).join('；'),
      content: _BeforeAfterPreview(before: current, after: plan.cleaned),
      actions: const [
        AppAlertAction(label: '取消', value: false),
        AppAlertAction(label: '套用清理', value: true),
      ],
    );
    if (confirmed != true || !mounted) return;
    await _applyCleanup(plan);
  }

  Future<void> _applyCleanup(SafeCleanupPlan plan) => _run('安全清理', () async {
    await widget.integrity.applySafeCleanup(
      book: widget.book,
      chapter: widget.chapter,
      chapterIndex: widget.chapterIndex,
      plan: plan,
    );
    return '已安全清理，可撤銷';
  });

  Future<void> _undoCleanup() => _run('撤銷清理', () async {
    await widget.integrity.undoSafeCleanup(
      book: widget.book,
      chapter: widget.chapter,
      chapterIndex: widget.chapterIndex,
    );
    return '已還原清理前的內容';
  });

  Future<void> _viewOriginal() async {
    if (_busy) return;
    final original = await widget.integrity.getOriginalContent(
      origin: widget.book.origin,
      bookUrl: widget.book.bookUrl,
      chapterIndex: widget.chapterIndex,
    );
    if (!mounted) return;
    if (original == null) {
      setState(() => _statusMessage = '找不到原始內容');
      return;
    }
    await showAppAlert<void>(
      context: context,
      title: '原始內容',
      content: _ScrollableText(text: original),
      actions: const [AppAlertAction(label: '關閉', value: null)],
    );
  }

  Future<void> _restoreOriginal() => _run('還原原始內容', () async {
    await widget.integrity.restoreOriginal(
      book: widget.book,
      chapter: widget.chapter,
      chapterIndex: widget.chapterIndex,
    );
    return '已還原原始內容';
  });

  Future<void> _wholeBookSwitch() async {
    final callback = widget.onWholeBookSwitch;
    if (callback == null || _busy) return;
    Navigator.of(context).maybePop();
    await Future<void>.delayed(Duration.zero);
    await callback();
  }

  Future<void> _repairRules() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _statusMessage = '正在用 AI 產生並重播驗證規則…';
    });
    try {
      final proposal = widget.onGenerateRuleRepair != null
          ? await widget.onGenerateRuleRepair!()
          : await generateChapterRuleRepairProposal(
              book: widget.book,
              chapter: widget.chapter,
              chapterIndex: widget.chapterIndex,
              integrity: widget.integrity,
            );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = null;
      });
      final shouldSave = await showAppAlert<bool>(
        context: context,
        title: proposal.canSave ? '規則修復預覽（已通過重播驗證）' : '規則修復預覽（未通過驗證）',
        message: proposal.summary.isEmpty
            ? (proposal.canSave ? '所有樣本都改善' : proposal.failures.join('；'))
            : proposal.summary,
        content: _ProposalPreview(proposal: proposal),
        actions: [
          const AppAlertAction(label: '關閉', value: false),
          if (proposal.canSave)
            const AppAlertAction(label: '儲存規則', value: true),
        ],
      );
      if (shouldSave != true || !mounted) return;
      if (widget.onSaveRuleRepair != null) {
        await widget.onSaveRuleRepair!(proposal);
      } else {
        await saveChapterRuleRepairProposal(
          proposal,
          sourceDao: getIt<BookSourceDao>(),
          replaceRuleDao: getIt<ReplaceRuleDao>(),
        );
      }
      if (!mounted) return;
      setState(() => _statusMessage = '已儲存規則（不會改動已存章節，重新抓取後套用）');
      await widget.onContentChanged();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage = '書源規則修復失敗：$error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final details = <String>[
      _kindLabel,
      ...summary.reasons,
      if (summary.repaired)
        summary.displayedSourceName == null
            ? '已修復'
            : '顯示來源：${summary.displayedSourceName}',
      if (!summary.hasRawSnapshot) '沒有原始頁面快照，重新抓取或換源時可補存',
      ?_statusMessage,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupedSection(
          topGap: 0,
          children: [
            GroupedRow(
              title: '本章狀態',
              subtitle: details.join('\n'),
              value: _busy ? '處理中…' : null,
              maxSubtitleLines: 8,
              translateTitle: false,
              translateSubtitle: false,
            ),
            if (summary.hasOriginal)
              GroupedRow(
                title: '查看原始內容',
                subtitle: '保留原始正文與版本，不覆蓋銷毀',
                onTap: _busy ? null : () => unawaited(_viewOriginal()),
              ),
            GroupedRow(
              title: '重新抓取',
              subtitle: '用目前書源重抓本章，舊內容會留版本',
              onTap: _busy ? null : () => unawaited(_refetch()),
            ),
            GroupedRow(
              title: '換源取得本章',
              subtitle: '找其他書源同一章替換顯示內容',
              onTap: _busy ? null : () => unawaited(_fetchAlternative()),
            ),
            GroupedRow(
              title: '安全清理',
              subtitle: '只移除控制／零寬字元、重複注入行與已知雜訊，先預覽',
              onTap: _busy ? null : () => unawaited(_previewCleanup()),
            ),
            if (summary.repaired)
              GroupedRow(
                title: '撤銷安全清理',
                subtitle: '還原最近一次清理前的正文',
                onTap: _busy ? null : () => unawaited(_undoCleanup()),
              ),
            GroupedRow(
              title: '書源規則修復（AI）',
              subtitle: '讀原始 HTML 產生 content／replaceRegex／字型對映，先重播驗證才可存',
              onTap: _busy ? null : () => unawaited(_repairRules()),
            ),
            if (summary.repaired && summary.hasOriginal)
              GroupedRow(
                title: '還原原始內容',
                subtitle: '把顯示內容換回原始版本並重新檢查',
                onTap: _busy ? null : () => unawaited(_restoreOriginal()),
              ),
            if (widget.onWholeBookSwitch != null)
              GroupedRow(
                title: '整本換源',
                subtitle: '多章串書時一次換到另一個書源',
                onTap: _busy ? null : () => unawaited(_wholeBookSwitch()),
              ),
          ],
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: LoadingSpinner()),
          ),
      ],
    );
  }
}

class _BeforeAfterPreview extends StatelessWidget {
  const _BeforeAfterPreview({required this.before, required this.after});

  final String before;
  final String after;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const UiText('清理前'),
          Expanded(
            child: SingleChildScrollView(
              child: UiText(before, maxLines: 999, overflow: TextOverflow.fade),
            ),
          ),
          const SizedBox(height: 8),
          const UiText('清理後'),
          Expanded(
            child: SingleChildScrollView(
              child: UiText(after, maxLines: 999, overflow: TextOverflow.fade),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProposalPreview extends StatelessWidget {
  const _ProposalPreview({required this.proposal});

  final SourceRuleRepairProposal proposal;

  @override
  Widget build(BuildContext context) {
    final failures = proposal.failures;
    return SizedBox(
      height: 280,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (failures.isNotEmpty) ...[
              UiText('未通過：${failures.join('；')}'),
              const SizedBox(height: 8),
            ],
            if (proposal.fontMapping.isNotEmpty) ...[
              UiText(
                '字型對映：${proposal.fontMapping.entries.map((e) => '${e.key}→${e.value}').join('、')}',
              ),
              const SizedBox(height: 8),
            ],
            if (proposal.perBookRules.isNotEmpty) ...[
              UiText('這本書專屬替換規則：${proposal.perBookRules.length} 條'),
              const SizedBox(height: 8),
            ],
            for (final replay in proposal.replayResults) ...[
              UiText(
                '第 ${replay.chapterIndex + 1} 章：${replay.improved ? '已改善' : '未改善'}',
              ),
              if (replay.error != null) UiText('錯誤：${replay.error}'),
              const SizedBox(height: 4),
              UiText(
                '擷取後（前 500 字）：${replay.afterText.length > 500 ? replay.afterText.substring(0, 500) : replay.afterText}',
              ),
              const Divider(),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScrollableText extends StatelessWidget {
  const _ScrollableText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: SingleChildScrollView(child: UiText(text)),
    );
  }
}
