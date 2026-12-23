import 'package:path/path.dart' as p;

/// 備份檔格式版本。舊備份沒有這個欄位，視為第 1 版；第 2 版加上本地書原檔、
/// 字型與 AI 對話，並在 manifest 記下是否包含登入資料與 AI 金鑰。
const int backupFormatLegacy = 1;
const int backupFormatVersion = 2;

const String backupFormatKey = 'backupFormat';
const String includesSecretsKey = 'includesSecrets';
const String extraFilesKey = 'extraFiles';

const String assetsEntryPrefix = 'files/';
const String localBooksEntryPrefix = '${assetsEntryPrefix}InkpageBooks/';
const String fontsEntryPrefix = '${assetsEntryPrefix}fonts/';
const String aiConversationsEntryPrefix =
    '${assetsEntryPrefix}ai_conversations/';

/// 建立備份時的選項。預設保留登入資料與 AI 設定（含金鑰），因為使用者換機
/// 或更新後要能直接接著用；關掉時不帶登入 Cookie、快取通行證與 AI 金鑰。
class BackupOptions {
  const BackupOptions({this.includeSecrets = true});

  final bool includeSecrets;
}

enum BackupAssetKind { localBooks, fonts, aiConversations }

typedef BackupAsset = ({
  String entryName,
  BackupAssetKind kind,
  String relativePath,
});

abstract final class BackupFormat {
  /// 舊備份沒有 `backupFormat` 欄位，視為第 1 版。
  static int formatOf(Map<String, dynamic>? manifest) {
    final value = manifest?[backupFormatKey];
    return value is int ? value : backupFormatLegacy;
  }

  static bool isSupported(Map<String, dynamic>? manifest) =>
      formatOf(manifest) <= backupFormatVersion;

  static String entryPrefixOf(BackupAssetKind kind) => switch (kind) {
    BackupAssetKind.localBooks => localBooksEntryPrefix,
    BackupAssetKind.fonts => fontsEntryPrefix,
    BackupAssetKind.aiConversations => aiConversationsEntryPrefix,
  };

  static String manifestCategoryOf(BackupAssetKind kind) => switch (kind) {
    BackupAssetKind.localBooks => 'localBooks',
    BackupAssetKind.fonts => 'fonts',
    BackupAssetKind.aiConversations => 'aiConversations',
  };

  /// ZIP 內的路徑一律用 `/`，不讓 `\` 或 `..` 逃出還原目錄。
  static String entryNameOf(BackupAssetKind kind, String relativePath) =>
      '${entryPrefixOf(kind)}${p.posix.normalize(relativePath)}';

  static String posixRelativePath(String rootPath, String filePath) =>
      p.posix.fromUri(p.toUri(p.relative(filePath, from: rootPath)));

  static BackupAsset? parseAsset(String entryName) {
    for (final kind in BackupAssetKind.values) {
      final prefix = entryPrefixOf(kind);
      if (!entryName.startsWith(prefix)) continue;
      final relative = entryName.substring(prefix.length);
      if (!isSafeRelativePath(relative)) return null;
      return (entryName: entryName, kind: kind, relativePath: relative);
    }
    return null;
  }

  static bool isAssetEntry(String entryName) =>
      entryName.startsWith(assetsEntryPrefix);

  static bool isSafeRelativePath(String path) {
    if (path.isEmpty || path.startsWith('/') || path.contains('\\')) {
      return false;
    }
    if (RegExp(r'^[A-Za-z]:').hasMatch(path)) return false;
    return path
        .split('/')
        .every(
          (segment) => segment.isNotEmpty && segment != '.' && segment != '..',
        );
  }
}
