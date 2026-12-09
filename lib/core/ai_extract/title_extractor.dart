import 'dart:convert';

import 'package:dio/dio.dart';

import 'package:night_reader/core/ai_extract/title_normalizer.dart';
import 'package:night_reader/core/ai_repair/agent_loop.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';

/// 從一段文字或一張圖抽出書名（ADR 0095）。模型一律用工具 `submit_titles`
/// 回書名，不讓它自由輸出再解析。[confidence]：'certain' 明確、'likely' 可能、
/// 'no' 不是書名（照樣列出但 UI 預設不勾選）。
///
/// 模型請求做成可注入的 [AgentAsk]（與 AI 找書 `askService` 同型別），呼叫端
/// 用「找書模型」設定建 `AiChatClient(service)` 傳入；模型名走設定不寫死
/// （ADR 0096 硬邊界 7）。

const String submitTitlesToolName = 'submit_titles';

final AiTool submitTitlesTool = (
  name: submitTitlesToolName,
  description:
      '交出從圖片或文字裡認出的所有書名。逐本給書名；看得清作者就給 author；'
      '每一本給 confidence：certain 明確是書名、likely 可能是（照樣列出）、'
      'no 不是書名（不列）。書名保留原文繁簡，不要翻譯、不要改寫。'
      '忽略 App 介面、廣告、水印、章節數、更新時間與簡介。同一本只列一次，'
      '但同名不同部（第 1 部／第 2 部）要分開列。最多 50 本。',
  parameters: {
    'type': 'object',
    'properties': {
      'titles': {
        'type': 'array',
        'items': {
          'type': 'object',
          'properties': {
            'title': {'type': 'string'},
            'author': {'type': 'string'},
            'confidence': {
              'type': 'string',
              'enum': ['certain', 'likely', 'no'],
            },
          },
          'required': ['title', 'confidence'],
        },
      },
    },
    'required': ['titles'],
  },
);

const String titleExtractSystemPrompt =
    '你是夜讀的書名辨識員。從讀者給的圖片或文字裡認出所有小說、漫畫、有聲書的書名，'
    '用 submit_titles 工具交出。沒有書名號也要認：句子裡提到的作品名算書名，'
    '地名、人名、章節名、時間不算。每本給信心程度。只交工具呼叫，'
    '每次回覆都呼叫 submit_titles。';

/// 解析 submit_titles 工具呼叫的參數；格式不對回空清單，绝不拋出。
List<ExtractedTitle> parseSubmitTitles(AiToolCall call) {
  try {
    final decoded = jsonDecode(call.arguments);
    if (decoded is! Map || decoded['titles'] is! List) return const [];
    final result = <ExtractedTitle>[];
    for (final item in decoded['titles'] as List) {
      if (item is! Map) continue;
      final title = item['title'];
      if (title is! String || title.trim().isEmpty) continue;
      final confidence = switch (item['confidence']) {
        'likely' => 'likely',
        'no' => 'no',
        _ => 'certain',
      };
      if (confidence == 'no') continue;
      result.add((
        title: title.trim(),
        author: item['author'] is String
            ? (item['author'] as String).trim()
            : '',
        confidence: confidence,
      ));
    }
    return result;
  } on FormatException {
    return const [];
  }
}

/// 問模型一次，抽出書名。[text] 是濕文字輸入；[images] 是圖片輸入
/// （兩者可同時給，文字是圖片前的說明）。
Future<List<ExtractedTitle>> extractTitles({
  String text = '',
  List<AiImage> images = const [],
  required AgentAsk ask,
  CancelToken? cancelToken,
}) async {
  final cancel = cancelToken ?? CancelToken();
  final messages = <AiMessage>[
    AiMessage.system(titleExtractSystemPrompt),
    AiMessage.user(text, images: images),
  ];
  final reply = await ask(messages, cancel);
  final call = reply.toolCalls.firstWhere(
    (call) => call.name == submitTitlesToolName,
    orElse: () => const AiToolCall(id: '', name: '', arguments: '{}'),
  );
  return dedupeTitles(parseSubmitTitles(call));
}
