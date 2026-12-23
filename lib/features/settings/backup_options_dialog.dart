import 'package:flutter/material.dart';
import 'package:night_reader/core/backup/backup_format.dart';
import 'package:night_reader/shared/widgets/lists/grouped_row.dart';
import 'package:night_reader/shared/widgets/popups/app_dialogs.dart';

/// 建立備份前的確認框：提醒備份檔含 API 金鑰與登入 Cookie，並讓讀者選
/// 要不要帶著走。預設保留 AI 設定與登入資料，換機或重裝後才能直接接著用。
Future<BackupOptions?> confirmBackup(BuildContext context) async {
  var includeSecrets = true;
  final confirmed = await showStatefulAppAlert<bool>(
    context: context,
    builder: (context, setState, _) => AppAlert<bool>(
      title: '備份資料',
      message:
          '備份包含書架、書源、閱讀進度、設定、閱讀統計、書籤與標註、本地書原檔、字型與 AI 對話。'
          '預設也會包含書源的登入 Cookie 與 AI 服務金鑰，請妥善保存，不要分享給別人。',
      content: AlertGroupedCard(
        rows: [
          GroupedSwitchRow(
            title: '包含登入資料與 AI 金鑰',
            value: includeSecrets,
            onChanged: (value) => setState(() => includeSecrets = value),
          ),
        ],
      ),
      actions: const [
        AppAlertAction(label: '取消', value: false),
        AppAlertAction(label: '建立備份', value: true, isDefault: true),
      ],
    ),
  );
  return confirmed == true
      ? BackupOptions(includeSecrets: includeSecrets)
      : null;
}
