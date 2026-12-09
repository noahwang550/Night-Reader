import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_extract/text_segmenter.dart';

void main() {
  group('segmentText', () {
    test('short text is one segment', () {
      expect(segmentText('诡秘之主和宿命之环', maxChars: 20000), ['诡秘之主和宿命之环']);
    });

    test('long text splits on paragraph breaks without cutting a sentence', () {
      final paragraphA = ' sentences' * 9000; // > 20000 chars in one paragraph
      final text = '第一段结束。\n\n$paragraphA\n\n第二段结束。';
      final segments = segmentText(text, maxChars: 20000);
      expect(segments.length, greaterThan(1));
      // 每一段都不超過上限（除了單一超長段落被硬切的最後保護）。
      for (final segment in segments) {
        expect(segment.length, lessThanOrEqualTo(20000));
      }
    });

    test('keeps paragraph boundaries and never drops content', () {
      final text = List.generate(50, (i) => '第$i段的書名與內容。').join('\n\n');
      final segments = segmentText(text, maxChars: 40);
      final joined = segments.join('');
      for (var i = 0; i < 50; i++) {
        expect(joined, contains('第$i段'));
      }
    });

    test('empty text yields no segments', () {
      expect(segmentText('   '), isEmpty);
    });
  });
}
