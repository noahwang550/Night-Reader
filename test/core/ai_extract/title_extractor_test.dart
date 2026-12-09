import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_extract/title_extractor.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';

void main() {
  group('submitTitlesTool', () {
    test('declares a titles array with title + confidence', () {
      expect(submitTitlesTool.name, 'submit_titles');
      final props = submitTitlesTool.parameters['properties'] as Map;
      expect(props.containsKey('titles'), isTrue);
    });
  });

  group('parseSubmitTitles', () {
    AiToolCall call(String args) =>
        AiToolCall(id: 'c1', name: 'submit_titles', arguments: args);

    test('reads titles with per-item confidence, skips "no"', () {
      final result = parseSubmitTitles(
        call(
          '{"titles":['
          '{"title":"诡秘之主","author":"乌贼","confidence":"certain"},'
          '{"title":"宿命之环","confidence":"likely"},'
          '{"title":"之后","confidence":"no"}'
          ']}',
        ),
      );
      expect(result.length, 2);
      expect(result.first.title, '诡秘之主');
      expect(result.first.author, '乌贼');
      expect(result.first.confidence, 'certain');
      expect(result.last.confidence, 'likely');
    });

    test('defaults missing confidence to certain and author to empty', () {
      final result = parseSubmitTitles(call('{"titles":[{"title":"三体"}]}'));
      expect(result.single.confidence, 'certain');
      expect(result.single.author, '');
    });

    test('malformed args yield empty, never throw', () {
      expect(parseSubmitTitles(call('not json')), isEmpty);
      expect(parseSubmitTitles(call('{}')), isEmpty);
    });
  });

  group('extractTitles', () {
    test(
      'builds a user message and returns parsed titles from the tool call',
      () async {
        List<AiMessage>? sent;
        Future<AiReply> ask(List<AiMessage> messages, _) async {
          sent = messages;
          return AiReply(
            content: '',
            toolCalls: [
              AiToolCall(
                id: 'c1',
                name: 'submit_titles',
                arguments:
                    '{"titles":[{"title":"诡秘之主","confidence":"certain"}]}',
              ),
            ],
          );
        }

        final titles = await extractTitles(text: '最近在看诡秘之主', ask: ask);
        expect(titles.length, 1);
        expect(titles.single.title, '诡秘之主');
        expect(sent!.last.role, 'user');
        expect(sent!.last.content, contains('最近在看诡秘之主'));
      },
    );
  });
}
