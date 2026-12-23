import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/core/ai_repair/ai_repair_secrets.dart';
import 'package:night_reader/core/ai_repair/repair_rule_tools.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/dao/replace_rule_dao.dart';
import 'package:night_reader/core/engine/parsers/java_regexp.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/replace_rule.dart';
import 'package:night_reader/core/models/source/book_source.dart';

import 'book_fingerprint.dart';
import 'content_quality.dart';
import 'content_quality_detector.dart';
import 'duplicate_text_detector.dart';

class SourceRuleRepairException implements Exception {
  const SourceRuleRepairException(this.message);
  final String message;
  @override
  String toString() => message;
}

class SourceRuleRepairSample {
  const SourceRuleRepairSample({
    required this.chapter,
    required this.chapterIndex,
    required this.rawHtml,
    required this.pageUrl,
    required this.badContent,
    this.qualityReasons = const [],
  });

  final BookChapter chapter;
  final int chapterIndex;
  final String rawHtml;
  final String pageUrl;
  final String badContent;
  final List<String> qualityReasons;
}

class SourceRuleReplayResult {
  const SourceRuleReplayResult({
    required this.chapterIndex,
    required this.beforeText,
    required this.afterText,
    required this.improved,
    this.error,
  });

  final int chapterIndex;
  final String beforeText;
  final String afterText;
  final bool improved;
  final String? error;

  Map<String, Object?> toJson() => {
    'chapterIndex': chapterIndex,
    'beforeText': beforeText,
    'afterText': afterText,
    'improved': improved,
    'error': error,
  };
}

class SourceRuleRepairProposal {
  const SourceRuleRepairProposal({
    required this.originalSource,
    required this.proposedSource,
    required this.perBookRules,
    required this.replayResults,
    required this.verified,
    required this.failures,
    required this.summary,
    this.fontMapping = const <String, String>{},
  });

  final BookSource originalSource;
  final BookSource proposedSource;
  final Map<String, String> fontMapping;
  final List<ReplaceRule> perBookRules;
  final List<SourceRuleReplayResult> replayResults;
  final bool verified;
  final List<String> failures;
  final String summary;

  bool get canSave => verified && failures.isEmpty;
}

typedef RuleRepairAiCall = Future<AiReply> Function(
  List<AiMessage> messages,
  List<AiTool> tools,
  CancelToken? cancelToken,
);

typedef RuleReplayFunction = Future<RepairReplayResult> Function({
  required BookSource source,
  required SourceRuleRepairSample sample,
  required Set<String> secrets,
  CancelToken? cancelToken,
});

/// 用 AI 產生書源正文規則／替換規則／字型對映，先在樣本頁上重播驗證，
/// 通過後才允許儲存。整個過程不改任何已存章節正文。
class SourceRuleRepairService {
  SourceRuleRepairService({
    AiChatClient? client,
    RuleRepairAiCall? call,
    RuleReplayFunction? replay,
    this.maxRawHtmlChars = 8000,
    this.maxBadContentChars = 2500,
  }) : _call =
           call ??
           (client == null
               ? null
               : (messages, tools, cancelToken) => client.complete(
                   messages,
                   tools: tools,
                   cancelToken: cancelToken,
                 )),
       _replay = replay ?? _defaultReplay;

  final RuleRepairAiCall? _call;
  final RuleReplayFunction _replay;
  final int maxRawHtmlChars;
  final int maxBadContentChars;
  final ContentQualityDetector _detector = const ContentQualityDetector();

  static const String toolName = 'submit_content_rule_repair';

  static Future<RepairReplayResult> _defaultReplay({
    required BookSource source,
    required SourceRuleRepairSample sample,
    required Set<String> secrets,
    CancelToken? cancelToken,
  }) => replayRepairContent(
    source,
    body: sample.rawHtml,
    pageUrl: sample.pageUrl,
    chapterTitle: sample.chapter.title,
    chapterUrl: sample.chapter.url,
    cancelToken: cancelToken,
    secrets: secrets,
  );

  Future<SourceRuleRepairProposal> generateAndVerify({
    required BookSource source,
    required Book book,
    required List<SourceRuleRepairSample> samples,
    CancelToken? cancelToken,
    Set<String> secrets = const <String>{},
    BookFingerprint? fingerprint,
  }) async {
    if (samples.isEmpty) {
      throw const SourceRuleRepairException('沒有可重播驗證的樣本章節');
    }
    if (!samples.any((sample) => sample.rawHtml.trim().isNotEmpty)) {
      throw const SourceRuleRepairException('缺少原始 HTML，請先重新抓取或保存原始頁面');
    }
    final call = _call;
    if (call == null) {
      throw const SourceRuleRepairException('尚未設定 AI 服務');
    }
    final messages = [
      AiMessage.system(_systemPrompt),
      AiMessage.user(_userPrompt(source, book, samples, secrets)),
    ];
    final reply = await call(messages, [_tool], cancelToken);
    Map<String, dynamic>? arguments;
    for (final tool in reply.toolCalls) {
      if (tool.name != toolName) continue;
      final decoded = tool.arguments is Map
          ? Map<String, dynamic>.from(tool.arguments as Map)
          : _decodeMap(tool.arguments);
      if (decoded != null) arguments = decoded;
    }
    if (arguments == null) {
      throw const SourceRuleRepairException('AI 沒有提出可驗證的規則修改');
    }

    final contentRulePatch = _readContentRulePatch(arguments['contentRule']);
    final proposedSource = _applyContentRule(source, contentRulePatch);
    final fontMapping = _readFontMapping(arguments['fontMapping']);
    final fontRules = _compileFontMapping(
      fontMapping,
      book: book,
      sourceName: source.bookSourceName,
    );
    final replaceRules = _readReplaceRules(
      arguments['replaceRules'],
      book: book,
      sourceName: source.bookSourceName,
    );
    final perBookRules = [...fontRules, ...replaceRules];
    final summary = (arguments['summary'] ?? '').toString().trim();

    if (contentRulePatch.isEmpty && perBookRules.isEmpty) {
      throw const SourceRuleRepairException('AI 沒有提出可用的規則修改');
    }

    final replayResults = <SourceRuleReplayResult>[];
    final failures = <String>[];
    for (final sample in samples) {
      final replay = await _replay(
        source: proposedSource,
        sample: sample,
        secrets: secrets,
        cancelToken: cancelToken,
      );
      if (!replay.ok) {
        final error = replay.error ?? '重播失敗';
        replayResults.add(
          SourceRuleReplayResult(
            chapterIndex: sample.chapterIndex,
            beforeText: sample.badContent,
            afterText: '',
            improved: false,
            error: error,
          ),
        );
        failures.add('第 ${sample.chapterIndex + 1} 章重播失敗：$error');
        continue;
      }
      final afterRules = _applyRules(replay.content, perBookRules, book);
      final improved = _verifySample(
        sample: sample,
        beforeText: sample.badContent,
        afterText: afterRules,
        rawExtracted: replay.content,
        fingerprint: fingerprint,
      );
      replayResults.add(
        SourceRuleReplayResult(
          chapterIndex: sample.chapterIndex,
          beforeText: sample.badContent,
          afterText: afterRules,
          improved: improved,
        ),
      );
      if (!improved) {
        failures.add('第 ${sample.chapterIndex + 1} 章重播後沒有改善或仍像雜訊');
      }
    }

    return SourceRuleRepairProposal(
      originalSource: source,
      proposedSource: proposedSource,
      fontMapping: fontMapping,
      perBookRules: perBookRules,
      replayResults: replayResults,
      verified: failures.isEmpty,
      failures: failures,
      summary: summary,
    );
  }

  /// 只有 [verified] 的提案可以存；這裡只存書源規則與這本書專屬的替換規則，
  /// 不碰任何章節正文。
  Future<void> saveVerifiedProposal(
    SourceRuleRepairProposal proposal, {
    required BookSourceDao sourceDao,
    required ReplaceRuleDao replaceRuleDao,
  }) async {
    if (!proposal.canSave) {
      throw const SourceRuleRepairException('規則修改尚未通過重播驗證，不能儲存');
    }
    await sourceDao.upsert(proposal.proposedSource);
    for (final rule in proposal.perBookRules) {
      await replaceRuleDao.append(rule);
    }
  }

  bool _verifySample({
    required SourceRuleRepairSample sample,
    required String beforeText,
    required String afterText,
    required String rawExtracted,
    required BookFingerprint? fingerprint,
  }) {
    final trimmedAfter = afterText.trim();
    if (trimmedAfter.length < 20) return false;
    if (trimmedAfter == beforeText.trim()) return false;
    // 不是拿 AI 改寫的小說文字：只接受從原始 HTML 規則擷取／替換來的字。
    if (rawExtracted.trim().isEmpty) return false;
    if (sample.badContent.trim().isNotEmpty) {
      final ratio = trimmedAfter.length / sample.badContent.trim().length;
      if (ratio < 0.05 || ratio > 6) return false;
    }
    final beforeAssessment = _detector.detect(
      beforeText,
      chapterTitle: sample.chapter.title,
    );
    final afterAssessment = _detector.detect(
      afterText,
      chapterTitle: sample.chapter.title,
    );
    final afterClean =
        !afterAssessment.isAbnormal ||
        afterAssessment.kind == ContentQualityKind.lengthOutlier;
    if (beforeAssessment.isAbnormal) {
      if (afterAssessment.isAbnormal) {
        return _severity(afterAssessment) < _severity(beforeAssessment);
      }
      return !isNearDuplicateText(beforeText, afterText);
    }
    // 原本流暢的串書：靠本書指紋與「不是同一段文字」驗證有換到正確內容。
    if (fingerprint != null) {
      final match = fingerprint.compare(afterText);
      return afterClean &&
          match.aligned &&
          !isNearDuplicateText(beforeText, afterText);
    }
    return afterClean && !isNearDuplicateText(beforeText, afterText);
  }

  int _severity(ContentQualityAssessment assessment) {
    if (!assessment.isAbnormal) return 0;
    final base = switch (assessment.confidence) {
      ContentQualityConfidence.high => 30,
      ContentQualityConfidence.medium => 20,
      ContentQualityConfidence.low => 10,
      ContentQualityConfidence.none => 0,
    };
    final noisy = [
      ContentQualityFlag.puaChars,
      ContentQualityFlag.controlChars,
      ContentQualityFlag.zeroWidthChars,
      ContentQualityFlag.repeatedInjection,
      ContentQualityFlag.punctuationChaos,
      ContentQualityFlag.lowCjkRatio,
      ContentQualityFlag.rareChars,
      ContentQualityFlag.paywallMarker,
      ContentQualityFlag.loginMarker,
    ].where(assessment.hasFlag).length;
    return base + noisy * 2;
  }

  Map<String, dynamic> _readContentRulePatch(Object? raw) {
    if (raw == null) return const {};
    if (raw is! Map) {
      throw const SourceRuleRepairException('AI 回傳的正文規則格式不對');
    }
    const allowed = {
      'content',
      'nextContentUrl',
      'webJs',
      'sourceRegex',
      'replaceRegex',
      'title',
      'imageStyle',
    };
    final result = <String, dynamic>{};
    for (final entry in raw.entries) {
      final key = entry.key.toString();
      if (!allowed.contains(key)) continue;
      final value = entry.value;
      if (value == null) continue;
      if (value is! String) {
        throw SourceRuleRepairException('正文規則欄位 $key 不是文字');
      }
      if (value.length > 60000) {
        throw SourceRuleRepairException('正文規則欄位 $key 太長');
      }
      result[key] = value;
    }
    return result;
  }

  BookSource _applyContentRule(BookSource source, Map<String, dynamic> patch) {
    if (patch.isEmpty) return source;
    final json = Map<String, dynamic>.from(source.toJson());
    final existing = json['ruleContent'];
    final merged = existing is Map
        ? Map<String, dynamic>.from(existing)
        : <String, dynamic>{};
    merged.addAll(patch);
    json['ruleContent'] = merged;
    return BookSource.fromJson(json);
  }

  Map<String, String> _readFontMapping(Object? raw) {
    if (raw == null) return const <String, String>{};
    if (raw is! Map) {
      throw const SourceRuleRepairException('AI 回傳的字型對映格式不對');
    }
    final result = <String, String>{};
    for (final entry in raw.entries) {
      final key = entry.key.toString();
      final value = (entry.value ?? '').toString();
      if (key.isEmpty || value.isEmpty) continue;
      if (key.runes.length > 4 || value.runes.length > 4) {
        throw const SourceRuleRepairException('字型對映只能逐字或少數幾個字，不接受改寫整段');
      }
      if (key.contains('\n') || value.contains('\n')) {
        throw const SourceRuleRepairException('字型對映不能含換行');
      }
      if (result.length >= 120) {
        throw const SourceRuleRepairException('字型對映項目太多');
      }
      result[key] = value;
    }
    return result;
  }

  List<ReplaceRule> _compileFontMapping(
    Map<String, String> mapping, {
    required Book book,
    required String sourceName,
  }) {
    final rules = <ReplaceRule>[];
    final keys = mapping.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final key in keys) {
      rules.add(
        ReplaceRule(
          name: '字型對映「$key」($sourceName)',
          pattern: key,
          replacement: mapping[key]!,
          isRegex: false,
          scope: book.bookUrl,
          scopeTitle: false,
          scopeContent: true,
          isEnabled: true,
          order: 0,
        ),
      );
    }
    return rules;
  }

  List<ReplaceRule> _readReplaceRules(
    Object? raw, {
    required Book book,
    required String sourceName,
  }) {
    if (raw == null) return const <ReplaceRule>[];
    if (raw is! List) {
      throw const SourceRuleRepairException('AI 回傳的替換規則格式不對');
    }
    final result = <ReplaceRule>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final pattern = (item['pattern'] ?? '').toString();
      final replacement = (item['replacement'] ?? '').toString();
      if (pattern.trim().isEmpty) continue;
      if (replacement.length > 200) {
        throw const SourceRuleRepairException('替換規則不能塞入大段文字（不接受 AI 改寫正文）');
      }
      if (replacement.startsWith('@js:')) {
        throw const SourceRuleRepairException('這本書專屬的替換規則不接受 JS 改寫');
      }
      final isRegex = item['isRegex'] != false;
      if (isRegex) {
        try {
          javaRegExp(pattern);
        } catch (error) {
          throw SourceRuleRepairException('替換規則的正規表示式不合法：$error');
        }
      }
      if (result.length >= 10) {
        throw const SourceRuleRepairException('替換規則太多');
      }
      final name = (item['name'] ?? '').toString().trim();
      result.add(
        ReplaceRule(
          name: name.isEmpty ? '書源規則修復（$sourceName）' : name,
          pattern: pattern,
          replacement: replacement,
          isRegex: isRegex,
          scope: book.bookUrl,
          scopeTitle: false,
          scopeContent: true,
          isEnabled: true,
          order: 0,
        ),
      );
    }
    return result;
  }

  String _applyRules(String text, List<ReplaceRule> rules, Book book) {
    var result = text;
    for (final rule in rules) {
      if (!rule.appliesToContent(
        bookName: book.name,
        bookOrigin: book.origin,
        bookUrl: book.bookUrl,
      )) {
        continue;
      }
      try {
        result = rule.apply(result);
      } catch (_) {
        // 這條規則在樣本上跑不動就不套，留給呼叫端看 before/after。
      }
    }
    return result;
  }

  String _userPrompt(
    BookSource source,
    Book book,
    List<SourceRuleRepairSample> samples,
    Set<String> secrets,
  ) {
    final buffer = StringBuffer()
      ..writeln('書名：${book.name}')
      ..writeln('作者：${book.author}')
      ..writeln('書源：${source.bookSourceName}')
      ..writeln('目前正文規則：')
      ..writeln(
        redactAiRepairSecrets(
          jsonEncode(source.ruleContent?.toJson() ?? const {}),
          secrets,
        ),
      )
      ..writeln('問題樣本：');
    for (final sample in samples) {
      final raw = sample.rawHtml.length > maxRawHtmlChars
          ? sample.rawHtml.substring(0, maxRawHtmlChars)
          : sample.rawHtml;
      final bad = sample.badContent.length > maxBadContentChars
          ? sample.badContent.substring(0, maxBadContentChars)
          : sample.badContent;
      buffer
        ..writeln(
          '--- 第 ${sample.chapterIndex + 1} 章 ${sample.chapter.title} ---',
        )
        ..writeln('問題：${sample.qualityReasons.join('；')}')
        ..writeln('目前抓到的正文（可能有亂碼／防盜／串書）：')
        ..writeln(redactAiRepairSecrets(bad, secrets))
        ..writeln('原始 HTML（${sample.pageUrl}）：')
        ..writeln(redactAiRepairSecrets(raw, secrets));
    }
    return buffer.toString();
  }

  static const String _systemPrompt = '''
你在修復中文網路小說的書源正文規則，只處理「規則」：正文選擇器 content、nextContentUrl、
webJs、sourceRegex、replaceRegex、字型對映 fontMapping、以及這本書專屬的 replaceRules。

規則：
1. 只能從原始 HTML 擷取或轉換正文，絕不改寫、續寫、摘要或潤飾小說內容。
2. 不要把小說正文放進 replacement；replacement 最長 200 字，不接受 @js:。
3. 不知道怎麼改的欄位就不要填；不要清空原本正常的規則。
4. 字型對映只能逐字或 2～4 字詞（例如把被替換的字形對回原字），不要用來改寫句子。
5. 一次只提出能在樣本原始 HTML 重播驗證的修改，最後呼叫 submit_content_rule_repair。
''';

  static final AiTool _tool = (
    name: toolName,
    description: '提出書源正文規則、字型對映與這本書專屬的替換規則，之後會逐頁重播驗證。',
    parameters: <String, Object?>{
      'type': 'object',
      'properties': {
        'contentRule': {
          'type': 'object',
          'properties': {
            'content': {'type': 'string'},
            'nextContentUrl': {'type': 'string'},
            'webJs': {'type': 'string'},
            'sourceRegex': {'type': 'string'},
            'replaceRegex': {'type': 'string'},
            'title': {'type': 'string'},
            'imageStyle': {'type': 'string'},
          },
          'additionalProperties': false,
        },
        'fontMapping': {
          'type': 'object',
          'description': '被替換的字形 -> 原字；只接受逐字或少數幾個字。',
          'additionalProperties': {'type': 'string'},
        },
        'replaceRules': {
          'type': 'array',
          'items': {
            'type': 'object',
            'properties': {
              'name': {'type': 'string'},
              'pattern': {'type': 'string'},
              'replacement': {'type': 'string'},
              'isRegex': {'type': 'boolean'},
            },
            'required': ['pattern', 'replacement'],
            'additionalProperties': false,
          },
        },
        'summary': {'type': 'string'},
      },
      'required': ['contentRule', 'fontMapping', 'replaceRules', 'summary'],
      'additionalProperties': false,
    },
  );
}

Map<String, dynamic>? _decodeMap(Object? value) {
  if (value is Map) {
    return value.map((key, val) => MapEntry(key.toString(), val));
  }
  if (value is String) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map) {
        return decoded.map((key, val) => MapEntry(key.toString(), val));
      }
    } catch (_) {}
  }
  return null;
}
