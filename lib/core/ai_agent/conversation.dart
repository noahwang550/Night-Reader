import 'dart:convert';
import 'dart:io';

import 'package:night_reader/core/ai_repair/agent_loop.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/core/diagnostics/app_log_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 一段 Agent 對話的本機存檔（ADR 0097）：只存這台裝置，30 天後過期，
/// 不同步、不進備份，讀者可以手動刪。對話可能含書架、章節、書源與圖片，
/// 落在 App Support 的獨立目錄，不在資料庫也不在 SharedPreferences。
///
/// - 一段對話一個檔：檔名是 [id]（UUID），內容是 [toJson] 的 JSON。
/// - 寫入先寫暫存檔再改名，寫到一半被收掉也留著上一份完整的。
/// - [list] 只回還沒過期的對話；過期的檔在 [list] 時清掉。
/// - 圖片 base64 會跟著對話存到這個檔，但這個檔不進備份、不同步，也不進
///   日誌（[read] 失敗只記 id，不記內容）。
class AiConversation {
  AiConversation({
    required this.id,
    required this.updatedAt,
    required this.messages,
  });

  factory AiConversation.newConversation() => AiConversation(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    updatedAt: DateTime.now(),
    messages: const [],
  );

  final String id;
  final DateTime updatedAt;
  final List<AiMessage> messages;

  Map<String, Object?> toJson() => {
    'id': id,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'messages': [for (final message in messages) agentMessageToJson(message)],
  };

  factory AiConversation.fromJson(Object? json) {
    if (json case {
      'id': final String id,
      'updatedAt': final String updated,
      'messages': final List<Object?> messages,
    }) {
      return AiConversation(
        id: id,
        updatedAt: DateTime.parse(updated).toLocal(),
        messages: [
          for (final message in messages) agentMessageFromJson(message),
        ],
      );
    }
    throw const FormatException('對話存檔格式不對');
  }
}

/// 對話本機保存的讀寫（ADR 0097）。[directory] 可注入，測試用暫存目錄，
/// App 裡落在 `App Support/ai_conversations`。
class AiConversationStore {
  AiConversationStore({Future<Directory> Function()? directory})
    : _directory = directory ?? _defaultDirectory;

  static const int retentionDays = 30;

  final Future<Directory> Function() _directory;

  Future<Directory> _dir() async {
    final dir = await _directory();
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _file(String id) async =>
      File(p.join((await _dir()).path, '$id.json'));

  /// 存（或更新）一段對話：先寫暫存再改名。
  Future<void> save(AiConversation conversation) async {
    final file = await _file(conversation.id);
    final temp = File('${file.path}.${identityHashCode(conversation)}.tmp');
    await temp.writeAsString(jsonEncode(conversation.toJson()), flush: true);
    await temp.rename(file.path);
  }

  /// 讀一段對話；沒有或讀不到是 null（只記 id，不記內容，避免圖片進日誌）。
  Future<AiConversation?> read(String id) async {
    try {
      final file = await _file(id);
      if (!await file.exists()) return null;
      return AiConversation.fromJson(jsonDecode(await file.readAsString()));
    } catch (error) {
      AppLog.w('AiConversationStore: 讀不到 $id：$error');
      return null;
    }
  }

  /// 未過期的對話，新的在前；順手清掉過期的檔。
  Future<List<AiConversation>> list({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final dir = await _dir();
    final found = <AiConversation>[];
    await for (final entity in dir.list()) {
      if (entity is! File || !entity.path.endsWith('.json')) continue;
      try {
        final conversation = AiConversation.fromJson(
          jsonDecode(await entity.readAsString()),
        );
        if (at.difference(conversation.updatedAt).inDays >= retentionDays) {
          await entity.delete();
          continue;
        }
        found.add(conversation);
      } catch (error) {
        AppLog.w('AiConversationStore: 讀不到 ${p.basename(entity.path)}：$error');
      }
    }
    found.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return found;
  }

  /// 讀者手動刪一段對話。
  Future<void> delete(String id) async {
    final file = await _file(id);
    if (await file.exists()) await file.delete();
  }

  /// 清掉全部對話。
  Future<void> clear() async {
    final dir = await _dir();
    await for (final entity in dir.list()) {
      if (entity is File && entity.path.endsWith('.json')) {
        await entity.delete();
      }
    }
  }

  static Future<Directory> _defaultDirectory() async => Directory(
    '${(await getApplicationSupportDirectory()).path}/ai_conversations',
  );
}

/// 對話級的迴圈預算（ADR 0097）：自由對話沒有明確的交件條件，比技能任務
/// 的 36 輪早收住；其餘上限沿用 [AiAgentKnobs]，不另立一套值。
abstract final class AiConversationBudget {
  /// 一段 Agent 對話最多幾個工具迴圈。
  static const int maxRounds = 24;
}
