import 'package:night_reader/core/ai_repair/ai_chat_client.dart';

/// 一個登記在共用登錄表的 AI 工具（ADR 0097）：[name] 是送給模型的名字，
/// [namespace] 只用來在同名的工具之間區分（例如修書源的 `read` 與找書的
/// `read`），不會送到模型。[access] 區分唯讀／寫入，讓 Agent 日後對寫入工具
/// 先出確認卡；P0 只登記與查詢，不改工具的執行。
typedef RegisteredAiTool = ({
  String namespace,
  String name,
  String description,
  Map<String, Object?> parameters,
  AiToolAccess access,
});

/// 工具的權限：唯讀的查詢、會改資料或花費的寫入。
enum AiToolAccess { readOnly, write }

/// AI 工具的共用登錄表（ADR 0097）：各技能的工具在同一處登記、查詢，
/// 之前散在各功能裡，同名工具的意義只能靠程式碼分辨。
///
/// - 登錄表只是目錄：[register] 收的是既有的 [AiTool] 定義，一對一複製
///   名稱、說明與參數；不改工具邏輯，導出給模型的名字照舊。
/// - 同名用 [namespace] 區分；[forNamespace] 只回某個技能的工具，剛好對應
///   今天每個任務只送自己那一份工具清單的做法。
/// - [toolsFor] 把某個命名空間的工具轉回 [AiTool]，欄位與原本完全相同，
///   既有 AI 功能接上登錄表後送給模型的 JSON 不會變。
class AiToolRegistry {
  final List<RegisteredAiTool> _tools = [];

  /// 登記一份工具；同名同命名空間視為同一個，後登記的覆蓋前面的（重複
  /// 呼叫 [register] 不會長出兩份）。
  void register(
    String namespace,
    AiTool tool, {
    AiToolAccess access = AiToolAccess.readOnly,
  }) {
    _tools.removeWhere(
      (registered) =>
          registered.namespace == namespace && registered.name == tool.name,
    );
    _tools.add((
      namespace: namespace,
      name: tool.name,
      description: tool.description,
      parameters: tool.parameters,
      access: access,
    ));
  }

  /// 這個命名空間登記過的工具（照登記順序）。
  List<RegisteredAiTool> forNamespace(String namespace) => [
    for (final tool in _tools)
      if (tool.namespace == namespace) tool,
  ];

  /// 照完整名稱 `namespace.name` 找工具；找不到是 null。
  RegisteredAiTool? find(String qualifiedName) {
    final dot = qualifiedName.indexOf('.');
    if (dot < 1 || dot == qualifiedName.length - 1) return null;
    final namespace = qualifiedName.substring(0, dot);
    final name = qualifiedName.substring(dot + 1);
    for (final tool in _tools) {
      if (tool.namespace == namespace && tool.name == name) return tool;
    }
    return null;
  }

  /// 導出成送給模型的工具清單：欄位與 [AiTool] 完全一致，不含命名空間。
  List<AiTool> toolsFor(String namespace) => [
    for (final tool in forNamespace(namespace))
      (
        name: tool.name,
        description: tool.description,
        parameters: tool.parameters,
      ),
  ];

  /// 會改資料或花費的工具（Agent 的確認卡範圍）；P0 只查詢，不執行。
  List<RegisteredAiTool> get writeTools => [
    for (final tool in _tools)
      if (tool.access == AiToolAccess.write) tool,
  ];
}
