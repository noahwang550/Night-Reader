import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_extract/find_state.dart';
import 'package:night_reader/core/ai_extract/title_normalizer.dart';

void main() {
  group('FindState', () {
    ExtractedTitle title(String t, {String confidence = 'certain'}) =>
        (title: t, author: '', confidence: confidence);

    test('confirming titles enters searching with all selected ones', () {
      final state = FindState.confirming([
        title('诡秘之主'),
        title('宿命之环', confidence: 'likely'),
        title('三体'),
      ]);
      expect(state.phase, FindPhase.confirming);
      // likely 預設不勾選。
      expect(state.selected, ['诡秘之主', '三体']);
    });

    test('selection can be toggled; likely titles can be opted in', () {
      var state = FindState.confirming([title('甲'), title('乙')]);
      state = state.toggle('甲');
      expect(state.selected, ['乙']);
      state = state.toggle('甲');
      expect(state.selected, ['乙', '甲']);
    });

    test('start caps the batch at the search limit', () {
      final many = List.generate(40, (i) => title('书$i'));
      final state = FindState.confirming(many);
      final searching = state.start(limit: 30);
      expect(searching.phase, FindPhase.searching);
      expect(searching.queue.length, 30);
    });

    test('progress advances and finishing reaches results', () {
      var state = FindState.confirming([title('甲'), title('乙')]).start();
      expect(state.done, 0);
      state = state.markDone('甲', added: true);
      expect(state.done, 1);
      expect(state.added, ['甲']);
      state = state.markDone('乙', added: false);
      expect(state.phase, FindPhase.results);
      expect(state.done, 2);
    });

    test('stop keeps completed results and ends', () {
      var state = FindState.confirming([title('甲'), title('乙')]).start();
      state = state.markDone('甲', added: true);
      state = state.stop();
      expect(state.phase, FindPhase.results);
      expect(state.added, ['甲']);
      expect(state.queue, isEmpty);
    });
  });
}
