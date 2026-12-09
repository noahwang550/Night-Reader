import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_agent/confirmation.dart';

void main() {
  group('ConfirmationCard', () {
    test('a card starts pending and carries a visible preview', () {
      final card = ConfirmationCard(
        id: 'c1',
        tool: 'add_to_shelf',
        args: {'book': '诡秘之主'},
        preview: '加入書架：詭秘之主',
      );
      expect(card.state, ConfirmState.pending);
      expect(card.preview, contains('詭秘之主'));
    });

    test('approve produces an authorized card; reject marks rejected', () {
      final card = ConfirmationCard(
        id: 'c1',
        tool: 'add_to_shelf',
        args: const {},
        preview: '加入書架',
      );
      final approved = card.approve();
      expect(approved.state, ConfirmState.approved);
      expect(card.state, ConfirmState.pending, reason: '原卡不變');
      expect(card.reject().state, ConfirmState.rejected);
    });

    test('preview never carries secrets even if args do', () {
      final card = ConfirmationCard(
        id: 'c1',
        tool: 'set_setting',
        args: {'apiKey': 'SECRET'},
        preview: '設定 AI 服務',
      );
      expect(card.safePreview(), isNot(contains('SECRET')));
      expect(card.safePreview(), contains('設定'));
    });
  });

  group('ConfirmationBatch', () {
    ConfirmationCard card(String id) => ConfirmationCard(
      id: id,
      tool: 'add_to_shelf',
      args: {},
      preview: '加入書架 $id',
    );

    test('approveAll authorizes every card in the batch', () {
      final batch = ConfirmationBatch([card('a'), card('b')]);
      final done = batch.approveAll();
      expect(done.cards.every((c) => c.state == ConfirmState.approved), isTrue);
    });

    test('execute only accepts an authorized card id', () {
      final executed = <String>[];
      bool executor(String id) {
        executed.add(id);
        return true;
      }

      final gate = ConfirmationGate(executor: executor);
      final pending = card('a');
      // 未授權：不執行。
      expect(gate.execute(pending), isFalse);
      expect(executed, isEmpty);
      // 授權後才執行。
      expect(gate.execute(pending.approve()), isTrue);
      expect(executed, ['a']);
      // 同一張卡不能執行第二次（避免重付／重複寫入）。
      expect(gate.execute(pending.approve()), isFalse);
      expect(executed, ['a']);
    });
  });
}
