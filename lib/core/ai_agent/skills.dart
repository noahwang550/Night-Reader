/// Agent 技能（ADR 0098 P3）：技能只是「開場提示 + 可用工具組」，不是一份
/// 新的迴圈——所有技能共用 `runAgent`，只差開場與工具（ADR 0096 方向）。
final class AgentSkill {
  const AgentSkill({
    required this.id,
    required this.label,
    required this.opening,
    required this.allowedTools,
  });

  final String id;

  /// 給讀者看的技能名（界面已由 UiLanguageScope 處理繁簡）。
  final String label;

  /// 開場系統提示：技能要做什麼，接到 Agent 對話的最前面。
  final String opening;

  /// 這個技能可用的既有工具名（都來自共用登錄表的唯讀工具）。
  final List<String> allowedTools;
}

/// 摘要：分段讀正文，整理重點。
const AgentSkill skillSummary = AgentSkill(
  id: 'summary',
  label: '摘要',
  opening:
      '你是夜讀的摘要員。用 read 工具分段讀讀者正在看的書，整理出重點與脈絡，'
      '每段讀完再接下一段；只憑工具讀到的內容，不編造。',
  allowedTools: ['read', 'detail'],
);

/// 翻譯：純文字直接交模型，不需要讀書源工具。
const AgentSkill skillTranslate = AgentSkill(
  id: 'translate',
  label: '翻譯',
  opening:
      '你是夜讀的翻譯員。把讀者貼上的文字照他的要求翻譯，保留書名與人名，'
      '只回譯文，不加解釋。',
  allowedTools: [],
);

/// 整理目錄：讀書籍目錄，結構化。
const AgentSkill skillToc = AgentSkill(
  id: 'toc',
  label: '整理目錄',
  opening:
      '你是夜讀的目錄整理員。用 read 工具讀這本書的目錄與章節，'
      '整理出卷、部、章的結構與順序，標出缺號或重複。',
  allowedTools: ['read', 'detail'],
);

/// 長文問答：分段讀，回答讀者的問題。
const AgentSkill skillQa = AgentSkill(
  id: 'qa',
  label: '長文問答',
  opening:
      '你是夜讀的問答員。用 read 工具分段讀這本書，照讀者的問題回答，'
      '每個說法都要指出是根據哪一段；讀不到的就不要猜。',
  allowedTools: ['read', 'detail'],
);

/// 朗讀腳本：把正文整理成適合 TTS 的文字（既有 TTSService 的資料格式）。
const AgentSkill skillTtsScript = AgentSkill(
  id: 'tts_script',
  label: '朗讀腳本',
  opening:
      '你是夜讀的朗讀腳本編輯。用 read 工具分段讀正文，清理掉不適合朗讀的'
      '符號與書源注入的雜訊，保持句子完整，回傳可直接交 TTS 的純文字。',
  allowedTools: ['read'],
);

const List<AgentSkill> agentSkills = [
  skillSummary,
  skillTranslate,
  skillToc,
  skillQa,
  skillTtsScript,
];

AgentSkill? findSkill(String id) {
  for (final skill in agentSkills) {
    if (skill.id == id) return skill;
  }
  return null;
}
