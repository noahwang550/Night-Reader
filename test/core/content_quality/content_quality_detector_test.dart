import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/book_fingerprint.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/core/content_quality/content_quality_detector.dart';
import 'package:night_reader/core/content_quality/duplicate_text_detector.dart';
import 'package:night_reader/core/content_quality/safe_text_cleanup.dart';

import 'content_quality_fixtures.dart';

void main() {
  const detector = ContentQualityDetector();

  group('ContentQualityDetector', () {
    test('流暢的正文不報異常', () {
      final result = detector.detect(goodChapterOne);
      expect(result.kind, ContentQualityKind.clean);
      expect(result.isAbnormal, isFalse);
    });

    test('PUA、控制字元與零寬字元分成亂碼／防盜', () {
      final puaText =
          '${goodChapterOne.substring(0, 120)}'
          '${List.filled(12, '\uE123').join()}'
          '${goodChapterOne.substring(120)}';
      final pua = detector.detect(puaText);
      expect(pua.hasFlag(ContentQualityFlag.puaChars), isTrue);
      expect(pua.kind, ContentQualityKind.garbled);
      expect(pua.confidence, ContentQualityConfidence.high);

      final zeroWidthText = goodChapterOne.runes
          .map((rune) => '${String.fromCharCode(rune)}\u200B')
          .join();
      final zeroWidth = detector.detect(zeroWidthText);
      expect(zeroWidth.hasFlag(ContentQualityFlag.zeroWidthChars), isTrue);
      expect(zeroWidth.kind, ContentQualityKind.antiTheft);
      expect(zeroWidth.confidence, ContentQualityConfidence.high);

      final control = detector.detect(
        '${goodChapterOne.substring(0, 120)}\u0007\u0007\u0007'
        '${goodChapterOne.substring(120)}',
      );
      expect(control.hasFlag(ContentQualityFlag.controlChars), isTrue);
      expect(control.kind, ContentQualityKind.garbled);
    });

    test('罕用字比例高時判為亂碼', () {
      final rare = '龘靐齉爩龖虤麣' * 20;
      final result = detector.detect(
        '${goodChapterOne.substring(0, 100)}$rare${goodChapterOne.substring(100)}',
      );
      expect(result.hasFlag(ContentQualityFlag.rareChars), isTrue);
      expect(result.kind, ContentQualityKind.garbled);
      expect(result.confidence, ContentQualityConfidence.high);
    });

    test('重複注入的段落判為防盜', () {
      final injected = List.filled(6, '請記住本站最新網址，第一時間閱讀後續章節內容。').join('\n');
      final result = detector.detect(
        '${goodChapterOne.substring(0, 160)}\n$injected',
      );
      expect(result.hasFlag(ContentQualityFlag.repeatedInjection), isTrue);
      expect(result.kind, ContentQualityKind.antiTheft);
      expect(result.confidence, ContentQualityConfidence.high);
    });

    test('標點混亂判為防盜', () {
      final chaos = '${goodChapterOne.substring(0, 80)}${'！？，。' * 80}';
      final result = detector.detect(chaos);
      expect(result.hasFlag(ContentQualityFlag.punctuationChaos), isTrue);
      expect(result.kind, ContentQualityKind.antiTheft);
    });

    test('付費與登入牆分開分類，不當成亂碼', () {
      final paywall = detector.detect('本章為付費章節，請先購買後閱讀。訂閱本章即可解鎖全部內容，充值後閱讀更方便。');
      expect(paywall.kind, ContentQualityKind.paywall);
      expect(paywall.isPaywallOrLogin, isTrue);
      expect(paywall.hasFlag(ContentQualityFlag.paywallMarker), isTrue);

      final login = detector.detect('請先登入後閱讀本章內容，登入後即可繼續。');
      expect(login.kind, ContentQualityKind.loginRequired);
      expect(login.isPaywallOrLogin, isTrue);
      expect(login.hasFlag(ContentQualityFlag.loginMarker), isTrue);
    });

    test('長章節裡出現一次訂閱字樣不算付費提示', () {
      final result = detector.detect('$goodChapterOne他忽然想起報社的廣告，上面寫著訂閱本章相關活動。');
      expect(result.kind, ContentQualityKind.clean);
    });

    test('與鄰近章節字數差很多時標出長度離群', () {
      final short = detector.detect(
        '很短的一章。',
        nearbyChapterLengths: const [1400, 1500, 1480],
      );
      expect(short.hasFlag(ContentQualityFlag.lengthOutlier), isTrue);
      expect(short.kind, ContentQualityKind.lengthOutlier);
    });
  });

  group('BookFingerprint', () {
    test('同書新章節對得上，無關小說的串書章節對不上', () {
      final fingerprint = buildBookFingerprint(
        name: '文豪1879：独行法兰西',
        author: '青山',
        intro: '1879年的巴黎，年輕作家在法蘭西文壇奮鬥，與雨果、左拉相遇。',
        goodChapters: [
          (contentHash: 'c1', content: goodChapterOne),
          (contentHash: 'c2', content: goodChapterTwo),
        ],
      );
      expect(fingerprint.hasStrongSamples, isTrue);

      final matching = fingerprint.compare(goodChapterOne);
      expect(matching.aligned, isTrue);
      expect(matching.diverged, isFalse);
      expect(matching.entityOverlap, greaterThan(0));

      final diverged = fingerprint.compare(wrongBookChapter);
      expect(diverged.diverged, isTrue);
      expect(diverged.aligned, isFalse);
      expect(diverged.newEntities, isNotEmpty);
      expect(diverged.newEntityRatio, greaterThan(0.5));
    });

    test('網站頁尾等固定雜訊不會讓串書章節互相符合', () {
      const footer =
          '\nhttp://www.example.com/1/2.html\n'
          '请记住本书首发域名：www.example.com。本站小说手机版阅读网址：m.example.com';
      final fingerprint = buildBookFingerprint(
        name: '文豪1879：独行法兰西',
        author: '青山',
        intro: '1879年的巴黎，年輕作家在法蘭西文壇奮鬥，與雨果、左拉相遇。',
        goodChapters: [
          (contentHash: 'c1', content: '$goodChapterOne$footer'),
          (contentHash: 'c2', content: '$goodChapterTwo$footer'),
        ],
      );
      final diverged = fingerprint.compare('$wrongBookChapter$footer');
      expect(diverged.aligned, isFalse);
      expect(diverged.diverged, isTrue);
      expect(fingerprint.compare('$goodChapterOne$footer').aligned, isTrue);
    });

    test('早期章節沒有舊章時以書名／簡介弱指紋判斷', () {
      final early = buildBookFingerprint(
        name: '文豪1879：独行法兰西',
        author: '青山',
        intro: '1879年的巴黎，年輕作家在法蘭西文壇奮鬥，與雨果、左拉相遇。',
        goodChapters: const [],
      );
      expect(early.hasStrongSamples, isFalse);
      final wrong = early.compare(wrongBookChapter);
      expect(wrong.diverged, isTrue);
      // 弱指紋的對齊只看書名／簡介詞。
      final matching = early.compare(goodChapterOne);
      expect(matching.aligned, isTrue);
      expect(matching.metadataOverlap, greaterThan(0.3));
    });

    test('重複文本以近似簽章偵測', () {
      final hashA = computeSimhash(goodChapterOne);
      final near = goodChapterOne.replaceRange(20, 21, '人');
      expect(isNearDuplicateText(goodChapterOne, near), isTrue);
      expect(isNearDuplicateText(goodChapterOne, wrongBookChapter), isFalse);
      expect(
        simhashDistance(hashA, computeSimhash(wrongBookChapter)),
        greaterThan(12),
      );
    });
  });

  group('SafeTextCleanup', () {
    test('只清除控制／零寬字元與重複注入行，並回報差異', () {
      final dirty =
          '第一段正文。\u200B\u200B\n'
          '請記住本站最新網址，第一時間閱讀後續章節。\n'
          '第二段正文，內容正常。\n'
          '請記住本站最新網址，第一時間閱讀後續章節。\n'
          '請記住本站最新網址，第一時間閱讀後續章節。\n';
      final plan = previewSafeCleanup(dirty);
      expect(plan.changed, isTrue);
      expect(plan.cleaned, contains('第一段正文。'));
      expect(plan.cleaned, contains('第二段正文，內容正常。'));
      expect(plan.cleaned.contains('\u200B'), isFalse);
      expect('請記住本站最新網址'.allMatches(plan.cleaned).length, 1);
      expect(
        plan.edits.map((e) => e.kind),
        containsAll(['zeroWidth', 'repeatedLines']),
      );
    });

    test('正常正文預覽不會改動', () {
      final plan = previewSafeCleanup(goodChapterOne);
      expect(plan.changed, isFalse);
      expect(plan.cleaned, goodChapterOne);
      expect(plan.edits, isEmpty);
    });
  });
}
