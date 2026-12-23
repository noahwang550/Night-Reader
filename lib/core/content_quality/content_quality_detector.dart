import '../network/str_response.dart';
import '../source_check/content_samples.dart' show hasPaidMarker;
import 'book_fingerprint.dart';
import 'content_quality.dart';

/// 純 Dart 的正文品質／防盜亂碼偵測。不碰網路、資料庫，也不改正文。
class ContentQualityDetector {
  const ContentQualityDetector();

  ContentQualityAssessment detect(
    String content, {
    List<int> nearbyChapterLengths = const <int>[],
    String? chapterTitle,
    bool? chapterLooksLocked,
  }) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      return const ContentQualityAssessment(
        kind: ContentQualityKind.empty,
        confidence: ContentQualityConfidence.high,
        flags: {ContentQualityFlag.emptyContent},
        reasons: ['章節內容為空'],
      );
    }

    final runes = content.runes.toList(growable: false);
    var nonSpace = 0;
    var cjk = 0;
    var rareCjk = 0;
    var pua = 0;
    var control = 0;
    var zeroWidth = 0;
    var punctuation = 0;
    for (final rune in runes) {
      if (rune == 0x20 || rune == 0x0A || rune == 0x0D || rune == 0x09) {
        continue;
      }
      nonSpace += 1;
      if (isCjkRune(rune)) {
        cjk += 1;
        if (isRareCjkRune(rune)) rareCjk += 1;
      } else if (isPuaRune(rune)) {
        pua += 1;
      } else if (isZeroWidthRune(rune)) {
        zeroWidth += 1;
      } else if (isControlRune(rune)) {
        control += 1;
      } else if (isPunctuationRune(rune)) {
        punctuation += 1;
      }
    }
    final cjkRatio = nonSpace == 0 ? 0.0 : cjk / nonSpace;
    final rareRatio = cjk == 0 ? 0.0 : rareCjk / cjk;
    final puaRatio = nonSpace == 0 ? 0.0 : pua / nonSpace;
    final punctuationRatio = nonSpace == 0 ? 0.0 : punctuation / nonSpace;
    final repeated = _repeatedInjectionCoverage(content);
    final nearbyMedian = _median(nearbyChapterLengths);

    final flags = <ContentQualityFlag>{};
    final reasons = <String>[];
    final highGarble = <String>[];
    final mediumGarble = <String>[];
    final highAnti = <String>[];
    final mediumAnti = <String>[];

    // PUA／控制字元／零寬字元。
    if (pua > 0) {
      flags.add(ContentQualityFlag.puaChars);
      reasons.add('含 $pua 個亂碼私用區字元');
      if (pua >= 5 || puaRatio >= 0.02) {
        highGarble.add('亂碼字元過多');
      } else {
        mediumGarble.add('出現亂碼字元');
      }
    }
    if (control > 0) {
      flags.add(ContentQualityFlag.controlChars);
      reasons.add('含 $control 個控制字元');
      if (control >= 3) {
        highGarble.add('控制字元過多');
      } else {
        mediumGarble.add('出現控制字元');
      }
    }
    if (zeroWidth > 0) {
      flags.add(ContentQualityFlag.zeroWidthChars);
      reasons.add('含 $zeroWidth 個零寬字元');
      if (zeroWidth >= 8 || (nonSpace > 0 && zeroWidth / nonSpace >= 0.02)) {
        highAnti.add('零寬字元過多（疑似防盜插入）');
      } else if (zeroWidth >= 2) {
        mediumAnti.add('出現零寬字元');
      }
    }

    // 中日韓比例與罕用字比例。
    if (nonSpace >= 80 && cjkRatio < 0.35) {
      flags.add(ContentQualityFlag.lowCjkRatio);
      reasons.add('漢字比例偏低（${(cjkRatio * 100).toStringAsFixed(0)}%）');
      if (cjkRatio < 0.2) {
        highGarble.add('正文幾乎不是中文');
      } else {
        mediumGarble.add('漢字比例偏低');
      }
    }
    if (cjk >= 15 && rareCjk >= 5 && rareRatio >= 0.2) {
      flags.add(ContentQualityFlag.rareChars);
      reasons.add('罕用字比例偏高（${(rareRatio * 100).toStringAsFixed(0)}%）');
      if (rareRatio >= 0.4 || rareCjk >= 12) {
        highGarble.add('罕用字／造字替換過多');
      } else {
        mediumGarble.add('罕用字偏多');
      }
    }

    // 重複注入的段落／句子／n-gram。
    if (repeated >= 0.1) {
      flags.add(ContentQualityFlag.repeatedInjection);
      reasons.add('重複段落或詞句佔 ${(repeated * 100).toStringAsFixed(0)}%');
      if (repeated >= 0.24) {
        highAnti.add('大量重複注入文字');
      } else {
        mediumAnti.add('重複文字偏多');
      }
    }

    // 標點混亂。
    final longPunctRun = _longestPunctuationRun(runes);
    if (nonSpace >= 60 &&
        (punctuationRatio >= 0.3 ||
            (longPunctRun >= 8 && punctuationRatio >= 0.18))) {
      flags.add(ContentQualityFlag.punctuationChaos);
      reasons.add('標點比例異常（${(punctuationRatio * 100).toStringAsFixed(0)}%）');
      if (punctuationRatio >= 0.42 || longPunctRun >= 16) {
        highAnti.add('標點符號混亂');
      } else {
        mediumAnti.add('標點符號偏多');
      }
    }

    // 相對附近章節的長度離群。
    var lengthOutlier = false;
    if (nearbyChapterLengths.length >= 2 && nearbyMedian > 0) {
      final nonSpaceLength = _nonSpaceLength(content);
      final tooShort =
          nonSpaceLength < nearbyMedian * 0.25 &&
          nearbyMedian - nonSpaceLength > 200;
      final tooLong =
          nonSpaceLength > nearbyMedian * 5 &&
          nonSpaceLength - nearbyMedian > 2000;
      if (tooShort || tooLong) {
        lengthOutlier = true;
        flags.add(ContentQualityFlag.lengthOutlier);
        reasons.add(
          tooShort
              ? '字數明顯少於鄰近章節（$nonSpaceLength / 中位數 ${nearbyMedian.toInt()}）'
              : '字數明顯多於鄰近章節（$nonSpaceLength / 中位數 ${nearbyMedian.toInt()}）',
        );
      }
    }

    final metrics = ContentQualityMetrics(
      length: _nonSpaceLength(content),
      cjkRatio: cjkRatio,
      rareCjkRatio: rareRatio,
      puaRatio: puaRatio,
      controlCount: control,
      zeroWidthCount: zeroWidth,
      repeatedInjectionCoverage: repeated,
      punctuationRatio: punctuationRatio,
      nearbyMedianLength: nearbyMedian.round(),
    );

    // 付費／登入牆：和亂碼分開分類。長章節裡偶爾出現「訂閱」不算。
    final paidMarkers = _paidMarkers.where(trimmed.contains).toList();
    final looksPaid =
        (trimmed.length < 220 && hasPaidMarker(trimmed)) ||
        (paidMarkers.length >= 2 && trimmed.length < 700) ||
        (chapterLooksLocked == true && trimmed.length < 500);
    if (looksPaid) {
      flags.add(ContentQualityFlag.paywallMarker);
      reasons.insert(0, '內容是付費／購買提示');
      return ContentQualityAssessment(
        kind: ContentQualityKind.paywall,
        confidence: trimmed.length < 500
            ? ContentQualityConfidence.high
            : ContentQualityConfidence.medium,
        flags: flags,
        reasons: reasons,
        metrics: metrics,
      );
    }
    final loginMarkersHit = _loginMarkers
        .where((marker) => trimmed.contains(marker))
        .toList();
    final looksLogin =
        loginMarkersHit.isNotEmpty ||
        (trimmed.length < 900 &&
            !hasPaidMarker(trimmed) &&
            StrResponse.mentionsLoginRequired(content)) ||
        (chapterLooksLocked == true && trimmed.length < 600);
    if (looksLogin) {
      flags.add(ContentQualityFlag.loginMarker);
      reasons.insert(0, '內容是登入／驗證提示');
      return ContentQualityAssessment(
        kind: ContentQualityKind.loginRequired,
        confidence: trimmed.length < 900
            ? ContentQualityConfidence.high
            : ContentQualityConfidence.medium,
        flags: flags,
        reasons: reasons,
        metrics: metrics,
      );
    }

    if (highGarble.isNotEmpty || highAnti.isNotEmpty) {
      final kind = highGarble.length >= highAnti.length && highGarble.isNotEmpty
          ? ContentQualityKind.garbled
          : ContentQualityKind.antiTheft;
      return ContentQualityAssessment(
        kind: kind,
        confidence: ContentQualityConfidence.high,
        flags: flags,
        reasons: reasons,
        metrics: metrics,
      );
    }
    if (mediumGarble.isNotEmpty || mediumAnti.isNotEmpty) {
      final kind =
          mediumGarble.length >= mediumAnti.length && mediumGarble.isNotEmpty
          ? ContentQualityKind.garbled
          : ContentQualityKind.antiTheft;
      return ContentQualityAssessment(
        kind: kind,
        confidence: ContentQualityConfidence.medium,
        flags: flags,
        reasons: reasons,
        metrics: metrics,
      );
    }
    if (lengthOutlier) {
      return ContentQualityAssessment(
        kind: ContentQualityKind.lengthOutlier,
        confidence: ContentQualityConfidence.medium,
        flags: flags,
        reasons: reasons,
        metrics: metrics,
      );
    }
    return ContentQualityAssessment(
      kind: ContentQualityKind.clean,
      confidence: ContentQualityConfidence.none,
      flags: flags,
      reasons: reasons,
      metrics: metrics,
    );
  }
}

const List<String> _loginMarkers = [
  '請先登入',
  '请先登录',
  '登入後閱讀',
  '登录后阅读',
  '需要登入',
  '需要登录',
  '需要你登入',
  '需要你登录',
  '登錄後閱讀',
  '登錄後閱讀',
];

const List<String> _paidMarkers = [
  '訂閱本章',
  '订阅本章',
  '購買本章',
  '购买本章',
  '付費章節',
  '付费章节',
  'VIP章節',
  'VIP章节',
  '請先購買',
  '请先购买',
  '充值後閱讀',
  '充值后阅读',
];

int _nonSpaceLength(String content) => content.runes
    .where(
      (rune) => rune != 0x20 && rune != 0x0A && rune != 0x0D && rune != 0x09,
    )
    .length;

double _median(List<int> values) {
  if (values.isEmpty) return 0;
  final sorted = [...values]..sort();
  final middle = sorted.length ~/ 2;
  if (sorted.length.isOdd) return sorted[middle].toDouble();
  return (sorted[middle - 1] + sorted[middle]) / 2;
}

int _longestPunctuationRun(List<int> runes) {
  var longest = 0;
  var current = 0;
  for (final rune in runes) {
    if (isPunctuationRune(rune) || rune == 0x3002) {
      current += 1;
      if (current > longest) longest = current;
    } else {
      current = 0;
    }
  }
  return longest;
}

/// 重複段落、重複句子、重複 8-gram 覆蓋率的最大值（0..1）。
double _repeatedInjectionCoverage(String content) {
  final nonSpaceTotal = _nonSpaceLength(content);
  if (nonSpaceTotal < 40) return 0;

  // 重複行（至少 6 字、出現 3 次以上）。
  final lines = content
      .split(RegExp(r'\r?\n'))
      .map((line) => line.replaceAll(RegExp(r'\s+'), ''))
      .where((line) => line.length >= 6)
      .toList(growable: false);
  var lineCoverage = 0.0;
  if (lines.isNotEmpty) {
    final counts = <String, int>{};
    for (final line in lines) {
      counts[line] = (counts[line] ?? 0) + 1;
    }
    var repeatedChars = 0;
    for (final entry in counts.entries) {
      if (entry.value >= 3) {
        repeatedChars += entry.key.length * entry.value;
      }
    }
    lineCoverage = repeatedChars / nonSpaceTotal;
  }

  // 重複句子（至少 12 字、出現 3 次以上）。
  var sentenceCoverage = 0.0;
  final sentences = content
      .split(RegExp(r'[。！？!?；;\r\n]+'))
      .map((sentence) => sentence.replaceAll(RegExp(r'\s+'), ''))
      .where((sentence) => sentence.length >= 12)
      .toList(growable: false);
  if (sentences.isNotEmpty) {
    final counts = <String, int>{};
    for (final sentence in sentences) {
      counts[sentence] = (counts[sentence] ?? 0) + 1;
    }
    var repeatedChars = 0;
    for (final entry in counts.entries) {
      if (entry.value >= 3) {
        repeatedChars += entry.key.length * entry.value;
      }
    }
    sentenceCoverage = repeatedChars / nonSpaceTotal;
  }

  // 重複 n-gram（去掉空白後每 8 字一片，出現 4 次以上）。
  final compact = content.replaceAll(RegExp(r'\s+'), '');
  var ngramCoverage = 0.0;
  if (compact.length >= 32) {
    const k = 8;
    final counts = <String, int>{};
    final keys = List<String>.filled(compact.length, '');
    for (var i = 0; i + k <= compact.length; i++) {
      final key = compact.substring(i, i + k);
      keys[i] = key;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final mask = List<bool>.filled(compact.length, false);
    for (var i = 0; i + k <= compact.length; i++) {
      if ((counts[keys[i]] ?? 0) >= 4) {
        for (var j = i; j < i + k; j++) {
          mask[j] = true;
        }
      }
    }
    final repeated = mask.where((value) => value).length;
    ngramCoverage = repeated / compact.length;
  }

  return [
    lineCoverage,
    sentenceCoverage,
    ngramCoverage,
  ].reduce((a, b) => a > b ? a : b);
}
