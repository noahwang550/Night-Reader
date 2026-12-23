import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/core/ai_repair/ai_repair_settings.dart';

import '../models/recommendation/reading_status.dart';
import '../models/recommendation/recommendation_models.dart';
import '../models/recommendation/taste_profile.dart';
import 'recommendation_ranker.dart';

class AiRerankException implements Exception {
  const AiRerankException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AiRerankEntry {
  const AiRerankEntry({required this.candidateId, required this.reason});
  final String candidateId;
  final String reason;
}

class AiRerankResult {
  const AiRerankResult({required this.entries, required this.model});
  final List<AiRerankEntry> entries;
  final String model;
}

/// 只把精簡偏好與候選 ID 交給使用者設定的 AI，要求它回排序與短理由；
/// 讀不懂、多了不在清單裡的 ID 一律丟掉，不新增書。
abstract class RecommendationAiReranker {
  Future<AiRerankResult?> rerank({
    required TasteProfile profile,
    required List<RankedCandidate> candidates,
  });
}

class AiRerankPrompt {
  const AiRerankPrompt({required this.messages, required this.allowedIds});

  final List<AiMessage> messages;
  final Set<String> allowedIds;

  static const int maxCandidates = 20;

  factory AiRerankPrompt.build({
    required TasteProfile profile,
    required List<RankedCandidate> candidates,
    int limit = maxCandidates,
  }) {
    final picked = candidates.take(limit).toList();
    final allowed = <String>{};
    final candidateRows = <Map<String, Object?>>[];
    for (var i = 0; i < picked.length; i++) {
      final id = 'c${i + 1}';
      allowed.add(id);
      final book = picked[i].book;
      final intro = _plain(book.intro ?? '').trim();
      candidateRows.add({
        'id': id,
        'title': _plain(book.name).trim(),
        if ((book.author ?? '').trim().isNotEmpty)
          'author': book.author!.trim(),
        if ((book.kind ?? '').trim().isNotEmpty) 'kind': book.kind!.trim(),
        if (intro.isNotEmpty)
          'intro': intro.length > 140 ? intro.substring(0, 140) : intro,
        'origins': book.origins.length,
      });
    }
    final system = AiMessage.system(
      '你是夜讀的推薦排序器。根據使用者的精簡閱讀偏好，只重新排序提供的候選書。'
      '只能使用清單裡的 id，不得新增書、不得改寫書名作者；'
      '只回 JSON：{"ranking":[{"id":"c1","reason":"不超過24字的簡短理由"}]}，'
      '依推薦程度排序，最多 ${math.min(limit, picked.length)} 本。',
    );
    final user = AiMessage.user(
      jsonEncode({
        'profile': profile.toCompactAiJson(),
        'candidates': candidateRows,
      }),
    );
    return AiRerankPrompt(messages: [system, user], allowedIds: allowed);
  }

  static String _plain(String value) =>
      value.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ');
}

/// 解析 AI 回覆；只接受 candidateIds 裡有的 id，發明的 id 與亂碼都丟掉。
AiRerankResult? parseAiRerankResponse(
  String content, {
  required Set<String> allowedIds,
  required String model,
}) {
  final trimmed = content.trim();
  final start = trimmed.indexOf('{');
  final end = trimmed.lastIndexOf('}');
  if (start < 0 || end <= start) return null;
  Object? decoded;
  try {
    decoded = jsonDecode(trimmed.substring(start, end + 1));
  } catch (_) {
    return null;
  }
  if (decoded is! Map) return null;
  final ranking = decoded['ranking'];
  if (ranking is! List) return null;
  final seen = <String>{};
  final entries = <AiRerankEntry>[];
  for (final item in ranking) {
    if (item is! Map) continue;
    final id = item['id']?.toString().trim() ?? '';
    if (!allowedIds.contains(id) || !seen.add(id)) continue;
    final reason = (item['reason'] ?? '').toString().trim();
    entries.add(
      AiRerankEntry(
        candidateId: id,
        reason: reason.length > 60 ? reason.substring(0, 60) : reason,
      ),
    );
  }
  if (entries.isEmpty) return null;
  return AiRerankResult(entries: entries, model: model);
}

/// 用使用者自己的 OpenAI 相容服務重排。呼叫有字數、候選數、時間上限，
/// 不送整段正文、完整閱讀歷史、Cookie 或金鑰。
class DefaultRecommendationAiReranker implements RecommendationAiReranker {
  DefaultRecommendationAiReranker({
    AiRepairSettings? settings,
    AiChatClient Function(AiService service)? clientFactory,
    this.timeout = const Duration(seconds: 35),
  }) : _settings = settings ?? AiRepairSettings(),
       _clientFactory = clientFactory ?? AiChatClient.new;

  final AiRepairSettings _settings;
  final AiChatClient Function(AiService service) _clientFactory;
  final Duration timeout;

  @override
  Future<AiRerankResult?> rerank({
    required TasteProfile profile,
    required List<RankedCandidate> candidates,
  }) async {
    final service = await _settings.service();
    if (service == null) {
      throw const AiRerankException('尚未設定 AI 服務');
    }
    final prompt = AiRerankPrompt.build(
      profile: profile,
      candidates: candidates,
    );
    if (prompt.allowedIds.isEmpty) return null;
    final client = _clientFactory(service);
    final reply = await client
        .complete(
          prompt.messages,
          limits: (
            stall: const Duration(seconds: 15),
            total: timeout,
            maxOutputChars: 4000,
            repeatedSentences: 20,
          ),
        )
        .timeout(timeout + const Duration(seconds: 2));
    return parseAiRerankResponse(
      reply.content,
      allowedIds: prompt.allowedIds,
      model: service.model,
    );
  }
}

/// 把 AI 的有效排序套回本地候選：有效的照 AI 順序排前面，其他照原地順序
/// 補在後面；未知 id 早已被 parser 擋掉。
List<RankedCandidate> applyAiRerank({
  required List<RankedCandidate> local,
  required AiRerankResult result,
}) {
  if (local.isEmpty) return local;
  final indexById = <String, int>{
    for (var i = 0; i < local.length; i++) 'c${i + 1}': i,
  };
  final used = <int>{};
  final out = <RankedCandidate>[];
  for (final entry in result.entries) {
    final index = indexById[entry.candidateId];
    if (index == null || !used.add(index)) continue;
    final base = local[index];
    final signals = [
      ...base.signals,
      RecommendationSignal(
        type: 'ai',
        value: entry.reason.isEmpty ? 'AI 重排' : entry.reason,
      ),
    ];
    out.add(
      base.copyWith(
        reason: entry.reason.isEmpty ? base.reason : entry.reason,
        provenance: RecommendationProvenance.ai,
        signals: signals,
      ),
    );
  }
  for (var i = 0; i < local.length; i++) {
    if (!used.contains(i)) out.add(local[i]);
  }
  return out;
}
