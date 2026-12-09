import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_extract/title_normalizer.dart';
import 'package:night_reader/core/chinese/chinese_utils.dart';

void main() {
  setUpAll(() {
    // 繁→簡單字表：讓正規化把繁簡當同一本（含測試裡用到的字）。
    ChineseUtils.initializeFromDictionaryData([
      '',
      '',
      '',
      '詭\t诡\n祕\t秘\n後\t后\n宮\t宫\n愛\t爱\n潛\t潜\n烏\t乌\n賊\t贼\n體\t体\n',
    ]);
  });

  group('normalizeTitle', () {
    test('folds traditional, full-width, spaces and case', () {
      expect(normalizeTitle('  詭祕之主  '), normalizeTitle('诡秘之主'));
      expect(normalizeTitle('ＡＢＣ'), normalizeTitle('abc'));
      expect(normalizeTitle('三 體'), normalizeTitle('三体'));
    });

    test('keeps the part suffix so different volumes stay different', () {
      expect(normalizeTitle('斗破苍穹（第1部）'), isNot(normalizeTitle('斗破苍穹（第2部）')));
    });
  });

  group('dedupeTitles', () {
    test('drops the same normalized title+author only', () {
      final result = dedupeTitles([
        (title: '诡秘之主', author: '爱潜水的乌贼', confidence: 'certain'),
        (title: '詭祕之主', author: '愛潛水的烏賊', confidence: 'likely'),
        (title: '诡秘之主', author: '另一個作者', confidence: 'certain'),
        (title: '宿命之环', author: '爱潜水的乌贼', confidence: 'certain'),
      ]);
      // 第一、二本正規化後同書同作者 → 合併；第三本同書名不同作者 → 保留；
      // 第四本不同書 → 保留；結果共 3 本。
      expect(result.length, 3);
      expect(result.map((e) => e.title), contains('宿命之环'));
    });

    test('a likely duplicate yields to a certain one', () {
      final result = dedupeTitles([
        (title: '詭祕之主', author: '', confidence: 'likely'),
        (title: '诡秘之主', author: '', confidence: 'certain'),
      ]);
      expect(result.length, 1);
      expect(result.single.confidence, 'certain');
    });
  });
}
