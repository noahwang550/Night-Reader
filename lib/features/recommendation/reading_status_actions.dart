import 'package:flutter/material.dart';

import 'package:night_reader/core/database/dao/recommendation_dao.dart';
import 'package:night_reader/core/di/injection.dart';
import 'package:night_reader/core/models/recommendation/reading_status.dart';
import 'package:night_reader/shared/widgets/popups/app_dialogs.dart';

/// 手動標記某本書的閱讀狀態；回傳使用者選的狀態，取消回 null。
Future<BookReadingStatus?> showReadingStatusSheet(
  BuildContext context, {
  required String recordName,
  String? bookUrl,
  String? bookName,
  BookReadingStatus? current,
}) async {
  final dao = getIt<RecommendationDao>();
  var selected = current;
  if (selected == null) {
    final row = await dao.getStatus(recordName);
    selected = row?.status;
  }
  if (!context.mounted) return null;
  final picked = await showAppActionSheet<BookReadingStatus>(
    context: context,
    title: '閱讀狀態',
    message: bookName == null ? null : '《$bookName》',
    actions: [
      for (final status in BookReadingStatus.values)
        AppSheetAction(
          label: status.label,
          subtitle: switch (status) {
            BookReadingStatus.reading => '正在讀這本書',
            BookReadingStatus.finished => '已看完，會依這本找相似推薦',
            BookReadingStatus.dropped => '棄讀，推薦會避開同類',
          },
          value: status,
          selected: status == selected,
        ),
    ],
  );
  if (picked == null) return null;
  await dao.setStatus(recordName: recordName, bookUrl: bookUrl, status: picked);
  return picked;
}

/// 到最後一章時問一次「讀完了嗎？」；紀錄已問過就不重複打擾，
/// 也不從進度自動推論讀完。
Future<BookReadingStatus?> maybePromptFinished(
  BuildContext context, {
  required String recordName,
  String? bookUrl,
  required String bookName,
  required int chapterIndex,
  required int chapterCount,
}) async {
  if (chapterCount <= 0 || chapterIndex < chapterCount - 1) return null;
  final dao = getIt<RecommendationDao>();
  final current = await dao.getStatus(recordName);
  if (current?.status != null) return null;
  if (current?.lastChapterPromptedAt != null) return null;
  await dao.markChapterPrompted(recordName: recordName, bookUrl: bookUrl);
  if (!context.mounted) return null;
  final picked = await showAppAlert<BookReadingStatus>(
    context: context,
    title: '讀完了嗎？',
    message: '《$bookName》已經到最後一章，要記下閱讀狀態嗎？',
    actions: [
      const AppAlertAction(label: '還在看', value: BookReadingStatus.reading),
      const AppAlertAction(
        label: '棄讀',
        value: BookReadingStatus.dropped,
        destructive: true,
      ),
      const AppAlertAction(
        label: '標記看完',
        value: BookReadingStatus.finished,
        isDefault: true,
      ),
    ],
  );
  if (picked == null) return null;
  await dao.setStatus(recordName: recordName, bookUrl: bookUrl, status: picked);
  return picked;
}
