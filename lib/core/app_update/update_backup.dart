import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:night_reader/core/backup/backup_service.dart';
import 'package:night_reader/core/backup/restore_service.dart';
import 'package:night_reader/core/diagnostics/app_log_service.dart';

/// 更新前備份失敗：安裝程式不能繼續開，訊息要原樣告訴讀者。
class UpdateBackupException implements Exception {
  const UpdateBackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UpdateBackupSaved {
  const UpdateBackupSaved({required this.location, required this.bytes});

  /// 給讀者看的位置，例如「下載/NightReader/night-reader-pre-update-….zip」。
  final String location;
  final int bytes;
}

typedef UpdateBackupCreator = Future<File?> Function();
typedef UpdateBackupVerifier = Future<bool> Function(File archive);
typedef UpdateBackupSaver = Future<UpdateBackupSaved> Function(
  File archive,
  String fileName,
);

/// 開啟系統安裝程式前，先建立完整備份、檢查壓縮檔可還原，再存到 App 私有
/// 空間以外（Android 的「下載」資料夾）。任何一步失敗都丟
/// [UpdateBackupException]，呼叫端不能接著安裝。
class PreUpdateBackup {
  PreUpdateBackup({
    UpdateBackupCreator? createBackup,
    UpdateBackupVerifier? verifyBackup,
    UpdateBackupSaver? saveBackup,
    DateTime Function()? clock,
    MethodChannel? channel,
  }) : _createBackup =
           createBackup ?? (() => BackupService().createBackupZip()),
       _verifyBackup =
           verifyBackup ??
           ((archive) async =>
               (await RestoreService().verifyBackupZip(archive)).ok),
       _saveBackup =
           saveBackup ??
           ((archive, fileName) => _saveToDownloads(
             archive,
             fileName,
             channel ?? const MethodChannel('night_reader/backup_export'),
           )),
       _clock = clock ?? DateTime.now;

  final UpdateBackupCreator _createBackup;
  final UpdateBackupVerifier _verifyBackup;
  final UpdateBackupSaver _saveBackup;
  final DateTime Function() _clock;

  Future<UpdateBackupSaved> prepare() async {
    final File? archive;
    try {
      archive = await _createBackup();
    } catch (error, stack) {
      AppLog.e('建立更新前備份失敗', error: error, stackTrace: stack);
      throw UpdateBackupException('無法建立更新前備份，已停止更新。請稍後再試。');
    }
    if (archive == null || !await archive.exists()) {
      throw const UpdateBackupException('無法建立更新前備份，已停止更新。請稍後再試。');
    }

    final bool verified;
    try {
      verified = await _verifyBackup(archive);
    } catch (error, stack) {
      AppLog.e('檢查更新前備份失敗', error: error, stackTrace: stack);
      throw const UpdateBackupException('無法檢查更新前備份，已停止更新。請稍後再試。');
    }
    if (!verified) {
      throw const UpdateBackupException(
        '更新前備份沒有通過檢查，已停止更新。請先用「備份與同步」手動備份後再更新。',
      );
    }

    final fileName = 'night-reader-pre-update-${_stamp(_clock())}.zip';
    try {
      final saved = await _saveBackup(archive, fileName);
      if (saved.location.trim().isEmpty) {
        throw StateError('沒有回傳儲存位置');
      }
      return saved;
    } on UpdateBackupException {
      rethrow;
    } catch (error, stack) {
      AppLog.e('儲存更新前備份失敗', error: error, stackTrace: stack);
      if (error is PlatformException &&
          error.code == 'storage_permission_denied') {
        throw const UpdateBackupException(
          '沒有儲存空間權限，無法把更新前備份存到下載資料夾，已停止更新。請允許夜讀儲存檔案後再試。',
        );
      }
      final detail = error is PlatformException
          ? (error.message ?? error.code)
          : '$error';
      throw UpdateBackupException('無法把更新前備份存到下載資料夾，已停止更新：$detail');
    }
  }

  static Future<UpdateBackupSaved> _saveToDownloads(
    File archive,
    String fileName,
    MethodChannel channel,
  ) async {
    final location = await channel.invokeMethod<String>('saveToDownloads', {
      'path': archive.path,
      'fileName': fileName,
    });
    if (location == null || location.trim().isEmpty) {
      throw StateError('系統沒有回傳儲存位置');
    }
    return UpdateBackupSaved(location: location, bytes: await archive.length());
  }

  static String _stamp(DateTime now) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}-'
        '${two(now.hour)}${two(now.minute)}${two(now.second)}';
  }
}
