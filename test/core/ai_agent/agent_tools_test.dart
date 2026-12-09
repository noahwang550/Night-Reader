import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_agent/agent_tools.dart';
import 'package:night_reader/core/ai_agent/tool_registry.dart';

void main() {
  group('agent tool registry', () {
    test(
      'find tools are registered read-only and keep their exported names',
      () {
        final registry = buildAgentRegistry();
        final find = registry.forNamespace('find');
        expect(
          find.map((t) => t.name),
          containsAll(['search', 'detail', 'read', 'submit']),
        );
        expect(find.every((t) => t.access == AiToolAccess.readOnly), isTrue);
        // 導出給模型的名字與原本完全一致（向後相容）。
        expect(
          registry.toolsFor('find').map((t) => t.name),
          containsAll(['search', 'submit']),
        );
      },
    );

    test(
      'search and find tools with the same name are separated by namespace',
      () {
        // 修書源的 read（讀網頁）與找書的 read（讀章節）同名不同義。
        final registry = buildAgentRegistry();
        expect(registry.find('find.read'), isNotNull);
        expect(registry.find('repair.read'), isNotNull);
        expect(registry.find('find.read')!.namespace, 'find');
        expect(registry.find('repair.read')!.namespace, 'repair');
      },
    );

    test('write tools are marked write, and are the confirmation scope', () {
      final registry = buildAgentRegistry();
      final writes = registry.writeTools;
      expect(writes.map((t) => t.name), contains('add_to_shelf'));
      expect(writes.every((t) => t.access == AiToolAccess.write), isTrue);
      // 只讀工具不在確認範圍。
      expect(writes.map((t) => t.name), isNot(contains('search')));
    });

    test('P1 read-only set excludes every write tool', () {
      final readOnly = readOnlyTools(buildAgentRegistry());
      expect(readOnly.map((t) => t.name), contains('search'));
      expect(readOnly.map((t) => t.name), isNot(contains('add_to_shelf')));
    });
  });
}
