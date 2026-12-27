import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:night_reader/core/content_quality/chapter_integrity_service.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/shared/widgets/glass/glass.dart';
import 'package:night_reader/shared/widgets/lists/grouped_list.dart';
import 'package:night_reader/shared/widgets/popups/app_bottom_sheet.dart';

/// 打開書詳情的批次正文檢查面板：重新判定已存章節，顯示進度與異常清單。
Future<void> showBookBatchCheckSheet({
  required BuildContext context,
  required Book book,
  required ChapterIntegrityService integrity,
  required Future<void> Function(ChapterQualitySummary summary) onOpenChapter,
  Future<void> Function()? onFinished,
}) {
  return AppBottomSheet.showCustom<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => BookBatchCheckSheet(
      book: book,
      integrity: integrity,
      onOpenChapter: onOpenChapter,
      onFinished: onFinished,
    ),
  );
}

class BookBatchCheckSheet extends StatefulWidget {
  const BookBatchCheckSheet({
    super.key,
    required this.book,
    required this.integrity,
    required this.onOpenChapter,
    this.onFinished,
  });

  final Book book;
  final ChapterIntegrityService integrity;
  final Future<void> Function(ChapterQualitySummary summary) onOpenChapter;
  final Future<void> Function()? onFinished;

  @override
  State<BookBatchCheckSheet> createState() => _BookBatchCheckSheetState();
}

class _BookBatchCheckSheetState extends State<BookBatchCheckSheet> {
  bool _running = false;
  int _done = 0;
  int _total = 0;
  ChapterBatchCheckResult? _result;
  Object? _error;
  CancelToken? _cancel;

  @override
  void initState() {
    super.initState();
    unawaited(_runCheck());
  }

  @override
  void dispose() {
    final cancel = _cancel;
    if (cancel != null && !cancel.isCancelled) {
      cancel.cancel('sheet closed');
    }
    super.dispose();
  }

  Future<void> _runCheck() async {
    if (_running) return;
    final cancel = CancelToken();
    setState(() {
      _running = true;
      _done = 0;
      _total = 0;
      _result = null;
      _error = null;
      _cancel = cancel;
    });
    try {
      final result = await widget.integrity.recheckStoredChapters(
        widget.book,
        cancelToken: cancel,
        onProgress: (progress) {
          if (!mounted) return;
          setState(() {
            _done = progress.completed;
            _total = progress.total;
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _running = false;
        _result = result;
        _done = result.checked;
        _total = result.total;
      });
      final onFinished = widget.onFinished;
      if (onFinished != null) unawaited(onFinished());
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _running = false;
        _error = error;
      });
    }
  }

  void _requestCancel() {
    final cancel = _cancel;
    if (cancel == null || cancel.isCancelled) return;
    cancel.cancel('user cancelled');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final error = _error;
    final cancel = _cancel;
    final cancelling = cancel?.isCancelled ?? false;
    final Widget trailing;
    if (_running) {
      trailing = GlassTextButton(
        label: cancelling ? '正在取消…' : '取消',
        onPressed: cancelling ? null : _requestCancel,
      );
    } else {
      trailing = GlassTextButton(
        label: '重新檢查',
        onPressed: () => unawaited(_runCheck()),
      );
    }
    return AppBottomSheet(
      title: '批次檢查正文',
      trailing: trailing,
      children: [
        if (_running)
          GroupedSection(
            topGap: 0,
            children: [
              GroupedRow(
                title: _total == 0 ? '正在準備檢查…' : '正在檢查 $_done／$_total 章',
                subtitle: '重新判定已存章節的正文，不向書源抓取',
                showChevron: false,
                translateTitle: false,
                translateSubtitle: false,
              ),
            ],
          ),
        if (_running)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: LinearProgressIndicator(
              value: _total == 0 ? null : (_done / _total).clamp(0, 1),
            ),
          ),
        if (error != null)
          GroupedSection(
            topGap: 0,
            children: [
              GroupedRow(
                title: '檢查失敗',
                subtitle: '$error',
                maxSubtitleLines: 4,
                showChevron: false,
                translateTitle: false,
                translateSubtitle: false,
              ),
            ],
          ),
        if (result != null) ...[
          GroupedSection(
            topGap: 0,
            children: [
              GroupedRow(
                title: '檢查結果',
                subtitle: _resultSummary(result),
                maxSubtitleLines: 3,
                showChevron: false,
                translateTitle: false,
                translateSubtitle: false,
              ),
            ],
          ),
          if (result.overview.items.isNotEmpty)
            GroupedSection(
              topGap: 0,
              children: [
                for (final item in result.overview.items)
                  GroupedRow(
                    title: '第 ${item.chapterIndex + 1} 章',
                    subtitle: _itemDetails(item),
                    maxSubtitleLines: 4,
                    translateTitle: false,
                    translateSubtitle: false,
                    onTap: () {
                      Navigator.of(context).pop();
                      unawaited(widget.onOpenChapter(item));
                    },
                  ),
              ],
            ),
        ],
      ],
    );
  }

  static String _resultSummary(ChapterBatchCheckResult result) {
    if (result.total == 0) return '沒有存下來的正文可以檢查';
    final checked = result.cancelled
        ? '已取消，已檢查 ${result.checked}／${result.total} 章'
        : '已檢查 ${result.checked} 章';
    final abnormal = result.overview.abnormalCount;
    return abnormal == 0 ? '$checked，未發現正文異常' : '$checked，發現 $abnormal 章正文異常';
  }

  static String _itemDetails(ChapterQualitySummary item) {
    final parts = <String>[
      contentQualityKindLabel(item.kind),
      ...item.reasons,
      if (!item.hasRawSnapshot) '沒有原始頁面快照，可重新抓取或換源',
    ];
    return parts.join('\n');
  }
}
