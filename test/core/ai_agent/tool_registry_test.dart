import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_agent/tool_registry.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';

AiTool tool(String name, {Map<String, Object?> parameters = const {}}) =>
    (name: name, description: '$name 的說明', parameters: parameters);

void main() {
  test('register and export keep the fields the model sees', () {
    final registry = AiToolRegistry();
    registry.register('find', tool('search'));

    final exported = registry.toolsFor('find');
    expect(exported, hasLength(1));
    expect(exported.single.name, 'search');
    expect(exported.single.description, 'search 的說明');
    expect(exported.single.parameters, isEmpty);
  });

  test('same names in different namespaces stay apart; exported names '
      'are unchanged (ADR 0097)', () {
    final registry = AiToolRegistry();
    registry.register('repair', tool('read'));
    registry.register('find', tool('read'));
    registry.register('repair', tool('submit'));
    registry.register('find', tool('submit'));

    expect(registry.forNamespace('repair').map((t) => t.name), [
      'read',
      'submit',
    ]);
    expect(registry.forNamespace('find').map((t) => t.name), [
      'read',
      'submit',
    ]);
    expect(registry.toolsFor('find').map((t) => t.name), ['read', 'submit']);

    expect(registry.find('repair.read')?.namespace, 'repair');
    expect(registry.find('find.read')?.namespace, 'find');
    expect(registry.find('nope.read'), isNull);
    expect(registry.find('read'), isNull);
  });

  test('re-registering the same name replaces it instead of duplicating', () {
    final registry = AiToolRegistry();
    registry.register('find', tool('search'));
    registry.register(
      'find',
      tool('search', parameters: const {'type': 'object'}),
    );

    expect(registry.forNamespace('find'), hasLength(1));
    expect(registry.forNamespace('find').single.parameters, {'type': 'object'});
  });

  test('read-only and write tools are classified', () {
    final registry = AiToolRegistry();
    registry.register('find', tool('search'));
    registry.register(
      'agent',
      tool('add_to_shelf'),
      access: AiToolAccess.write,
    );

    expect(registry.forNamespace('find').single.access, AiToolAccess.readOnly);
    expect(registry.writeTools.map((t) => t.name), ['add_to_shelf']);
  });

  test('exported tools serialize exactly as before', () {
    final registry = AiToolRegistry();
    registry.register(
      'find',
      tool(
        'read',
        parameters: const {
          'type': 'object',
          'properties': {
            'book': {'type': 'string'},
          },
        },
      ),
    );

    final exported = registry.toolsFor('find');
    expect(aiToolsJson(exported), [
      {
        'type': 'function',
        'function': {
          'name': 'read',
          'description': 'read 的說明',
          'parameters': {
            'type': 'object',
            'properties': {
              'book': {'type': 'string'},
            },
          },
        },
      },
    ]);
  });
}
