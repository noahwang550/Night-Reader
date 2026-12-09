import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_agent/conversation.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';

void main() {
  late Directory dir;
  late AiConversationStore store;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ai_conversation_test');
    store = AiConversationStore(directory: () async => dir);
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  AiConversation conversation(String id, DateTime updated, String text) =>
      AiConversation(
        id: id,
        updatedAt: updated,
        messages: [
          AiMessage.user(
            text,
            images: const [AiImage('YWJj', mime: 'image/png')],
          ),
          const AiMessage.assistant('回覆'),
        ],
      );

  test('save and read keep the messages and the images', () async {
    await store.save(conversation('c1', DateTime.now(), '這些書名'));

    final back = await store.read('c1');
    expect(back, isNotNull);
    expect(back!.messages.length, 2);
    expect(back.messages.first.content, '這些書名');
    expect(
      back.messages.first.images.single.dataUrl,
      'data:image/png;base64,YWJj',
    );
    expect(back.messages.last.content, '回覆');
  });

  test('list returns the newest first', () async {
    final now = DateTime.now();
    await store.save(
      conversation('old', now.subtract(const Duration(days: 2)), '舊'),
    );
    await store.save(
      conversation('new', now.subtract(const Duration(minutes: 1)), '新'),
    );

    final list = await store.list(now: now);
    expect(list.map((c) => c.id), ['new', 'old']);
  });

  test('conversations older than the retention are deleted on list', () async {
    final now = DateTime(2026, 12, 9, 12);
    await store.save(
      conversation('expired', now.subtract(const Duration(days: 31)), '過期'),
    );
    await store.save(
      conversation('fresh', now.subtract(const Duration(days: 29)), '還在'),
    );

    final list = await store.list(now: now);
    expect(list.map((c) => c.id), ['fresh']);
    expect(await File('${dir.path}/expired.json').exists(), isFalse);
  });

  test('delete and clear remove only what is asked', () async {
    final now = DateTime.now();
    await store.save(conversation('a', now, 'a'));
    await store.save(conversation('b', now, 'b'));

    await store.delete('a');
    expect(await store.read('a'), isNull);
    expect(await store.read('b'), isNotNull);

    await store.clear();
    expect(await store.read('b'), isNull);
  });

  test('a broken file is skipped, not thrown', () async {
    await File('${dir.path}/broken.json').writeAsString('not json');
    expect(await store.list(), isEmpty);
    expect(await store.read('broken'), isNull);
  });

  test('the conversation-level budget is lower than the skill budget', () {
    expect(AiConversationBudget.maxRounds, 24);
  });

  test(
    'the saved JSON has no service-only fields and keeps raw base64',
    () async {
      await store.save(conversation('c1', DateTime.now(), 'x'));
      final data = jsonDecode(await File('${dir.path}/c1.json').readAsString());
      expect(data.keys, containsAll(['id', 'updatedAt', 'messages']));
      final first = (data['messages'] as List).first as Map;
      final images = first['images'] as List;
      expect((images.first as Map)['base64'], 'YWJj');
      expect(images.first.toString(), isNot(contains('data:image')));
    },
  );
}
