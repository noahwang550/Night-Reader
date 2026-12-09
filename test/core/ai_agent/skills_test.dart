import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_agent/skills.dart';

void main() {
  group('skills', () {
    test('all five P3 skills are defined', () {
      expect(
        agentSkills.map((s) => s.id),
        containsAll(['summary', 'translate', 'toc', 'qa', 'tts_script']),
      );
    });

    test('each skill is an opening prompt plus a tool group, no own loop', () {
      for (final skill in agentSkills) {
        expect(skill.opening, isNotEmpty);
        // 技能不重寫迴圈：只列它需要哪些既有只讀工具（翻譯純文字，不需要）。
        if (skill.id != 'translate') {
          expect(skill.allowedTools, contains('read'));
        }
      }
    });

    test('translation needs no book-source read', () {
      final translate = agentSkills.firstWhere((s) => s.id == 'translate');
      expect(translate.allowedTools, isEmpty);
    });

    test('findSkill resolves an id; unknown id is null', () {
      expect(findSkill('summary'), isNotNull);
      expect(findSkill('nope'), isNull);
    });
  });
}
