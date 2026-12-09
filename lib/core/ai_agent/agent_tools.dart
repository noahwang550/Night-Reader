import 'package:night_reader/core/ai_agent/tool_registry.dart';
import 'package:night_reader/core/ai_find/ai_find_prompt.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/core/ai_repair/ai_repair_prompt.dart';

/// Agent 共用的工具登錄表（ADR 0097／0098）：把既有 AI 功能的工具一對一登記，
/// 同名用命名空間分開（修書源的 `read` 與找書的 `read`），導出給模型的名字照舊。
/// P1 只開放唯讀工具；寫入工具在表裡標 write，是確認卡的範圍。

const String findNamespace = 'find';
const String repairNamespace = 'repair';
const String writeNamespace = 'write';

/// 四個寫入工具（ADR 0098 P2）：加入書架、下載、移出書架、改書源。
/// 都標為 write，只能經確認卡執行；改設定因涉及金鑰等高風險，P2 先不開放給模型。
final List<AiTool> writeTools = [
  (
    name: 'add_to_shelf',
    description: '把一本書加入書架。uid 是搜尋或書架結果給的書編號。',
    parameters: {
      'type': 'object',
      'properties': {
        'book': {'type': 'string'},
      },
      'required': ['book'],
    },
  ),
  (
    name: 'download_book',
    description: '下載一本書的正文到本機，離線可讀。',
    parameters: {
      'type': 'object',
      'properties': {
        'book': {'type': 'string'},
      },
      'required': ['book'],
    },
  ),
  (
    name: 'remove_from_shelf',
    description: '把一本書從書架移出（不下載紀錄也一併移除）。',
    parameters: {
      'type': 'object',
      'properties': {
        'book': {'type': 'string'},
      },
      'required': ['book'],
    },
  ),
  (
    name: 'change_source',
    description: '幫一本書換一個書源。',
    parameters: {
      'type': 'object',
      'properties': {
        'book': {'type': 'string'},
        'source': {'type': 'string'},
      },
      'required': ['book', 'source'],
    },
  ),
];

/// 建一張完整的 Agent 工具表：既有唯讀工具 + 寫入工具。
AiToolRegistry buildAgentRegistry() {
  final registry = AiToolRegistry();
  for (final tool in aiFindTools) {
    registry.register(findNamespace, tool, access: AiToolAccess.readOnly);
  }
  for (final tool in aiRepairTools) {
    registry.register(repairNamespace, tool, access: AiToolAccess.readOnly);
  }
  for (final tool in writeTools) {
    registry.register(writeNamespace, tool, access: AiToolAccess.write);
  }
  return registry;
}

/// P1 只讀工具組：導出成送給模型的清單，不含任何寫入工具（不需確認）。
List<AiTool> readOnlyTools(AiToolRegistry registry) => [
  ...registry.toolsFor(findNamespace),
  ...registry.toolsFor(repairNamespace),
];
