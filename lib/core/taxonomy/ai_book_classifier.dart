import 'dart:convert';

import '../ai_repair/ai_chat_client.dart';
import '../ai_repair/ai_repair_settings.dart';
import 'book_classification_settings.dart';
import 'book_taxonomy.dart';

/// 一本要交給 AI 分類的書；只帶書名、作者、簡介、書源 kind 與檔名，不帶正文。
class AiBookClassificationRequest {
  const AiBookClassificationRequest({
    required this.bookKey,
    required this.name,
    this.author = '',
    this.intro = '',
    this.kind = '',
    this.fileName = '',
  });

  final String bookKey;
  final String name;
  final String author;
  final String intro;
  final String kind;
  final String fileName;

  Map<String, Object?> toAiJson() => {
    'bookKey': bookKey,
    'name': name,
    if (author.isNotEmpty) 'author': author,
    if (intro.isNotEmpty)
      'intro': intro.length > 280 ? intro.substring(0, 280) : intro,
    if (kind.isNotEmpty) 'kind': kind,
    if (fileName.isNotEmpty) 'fileName': fileName,
  };
}

class AiBookClassificationEntry {
  const AiBookClassificationEntry({
    required this.bookKey,
    this.categoryId,
    this.tags = const [],
    this.confidence,
  });

  final String bookKey;
  final String? categoryId;
  final List<String> tags;
  final double? confidence;
}

class AiBookClassificationPrompt {
  const AiBookClassificationPrompt({
    required this.messages,
    required this.allowedKeys,
    required this.allowedCategoryIds,
    required this.allowedTagIds,
  });

  final List<AiMessage> messages;
  final Set<String> allowedKeys;
  final Set<String> allowedCategoryIds;
  final Set<String> allowedTagIds;

  static const int maxBooks = 10;
  static const int maxPromptBooks = 10;

  factory AiBookClassificationPrompt.build({
    required List<AiBookClassificationRequest> books,
    required BookTaxonomy taxonomy,
  }) {
    final picked = books.take(maxPromptBooks).toList(growable: false);
    final allowedKeys = picked.map((book) => book.bookKey).toSet();
    // 分類值用完整路徑（與 PC 共用分類表的 README 一致）；標籤用名稱。
    final allowedCategoryIds = taxonomy.categories.map((c) => c.path).toSet();
    final allowedTagIds = taxonomy.tags.map((t) => t.name).toSet();
    final system = AiMessage.system(
      '你是夜讀的書架分類器。根據書名、作者、簡介、書源分類與檔名，'
      '把每本書歸到共用分類表的一個最合適分類，並可加最多 4 個標籤。'
      '只能使用提供清單裡的 categoryId 與 tags id，不得發明 id；'
      '判斷不了就把 categoryId 設 null、tags 留空。'
      '只回嚴格 JSON 陣列，不要 markdown、不要解說：'
      '[{"bookKey":"...","categoryId":"玄幻/东方玄幻","tags":["系统"],"confidence":0.86}]',
    );
    final user = AiMessage.user(
      jsonEncode({
        'categories': [
          for (final category in taxonomy.categories)
            {
              'id': category.path,
              'slug': category.id,
              'parentId': category.parentId,
              'name': category.name,
              if (category.aliases.isNotEmpty) 'aliases': category.aliases,
            },
        ],
        'tags': [
          for (final tag in taxonomy.tags) {'id': tag.name, 'name': tag.name},
        ],
        'books': [for (final book in picked) book.toAiJson()],
      }),
    );
    return AiBookClassificationPrompt(
      messages: [system, user],
      allowedKeys: allowedKeys,
      allowedCategoryIds: allowedCategoryIds,
      allowedTagIds: allowedTagIds,
    );
  }
}

/// 嚴格解析 AI 回覆：必須是純 JSON 陣列（允許前後空白），逐筆驗證
/// bookKey、categoryId、tags；不合法的整筆丟掉，完全不是 JSON 回 null。
List<AiBookClassificationEntry>? parseAiBookClassificationResponse(
  String content, {
  required Set<String> allowedKeys,
  required Set<String> allowedCategoryIds,
  required Set<String> allowedTagIds,
}) {
  final trimmed = content.trim();
  if (!trimmed.startsWith('[') || !trimmed.endsWith(']')) return null;
  Object? decoded;
  try {
    decoded = jsonDecode(trimmed);
  } on FormatException {
    return null;
  }
  if (decoded is! List) return null;
  final seen = <String>{};
  final out = <AiBookClassificationEntry>[];
  for (final item in decoded) {
    if (item is! Map) continue;
    final bookKey = item['bookKey']?.toString().trim() ?? '';
    if (!allowedKeys.contains(bookKey) || !seen.add(bookKey)) continue;
    final rawCategory = item['categoryId'];
    final categoryId =
        rawCategory is String &&
            rawCategory.trim().isNotEmpty &&
            allowedCategoryIds.contains(rawCategory.trim())
        ? rawCategory.trim()
        : null;
    final tags = <String>[];
    final rawTags = item['tags'];
    if (rawTags is List) {
      for (final rawTag in rawTags) {
        final tag = rawTag?.toString().trim() ?? '';
        if (tag.isEmpty || !allowedTagIds.contains(tag)) continue;
        if (tags.contains(tag)) continue;
        tags.add(tag);
        if (tags.length >= 4) break;
      }
    }
    if (categoryId == null && tags.isEmpty) continue;
    final rawConfidence = item['confidence'];
    final confidence = rawConfidence is num
        ? rawConfidence.toDouble().clamp(0.0, 1.0)
        : null;
    out.add(
      AiBookClassificationEntry(
        bookKey: bookKey,
        categoryId: categoryId,
        tags: tags,
        confidence: confidence,
      ),
    );
  }
  return out;
}

/// 用使用者自己的 OpenAI 相容服務做書架分類；呼叫有輸出上限與時間上限。
class DefaultAiBookClassifier {
  DefaultAiBookClassifier({
    AiRepairSettings? settings,
    AiChatClient Function(AiService service)? clientFactory,
    BookClassificationSettingsLike? classificationSettings,
    this.timeout = const Duration(seconds: 40),
  }) : _settings = settings ?? AiRepairSettings(),
       _clientFactory = clientFactory ?? AiChatClient.new,
       _classificationSettings =
           classificationSettings ?? const _PrefsAiClassificationSwitch();

  final AiRepairSettings _settings;
  final AiChatClient Function(AiService service) _clientFactory;
  final BookClassificationSettingsLike _classificationSettings;
  final Duration timeout;

  Future<bool> get enabled => _classificationSettings.enabled();

  Future<List<AiBookClassificationEntry>> classify({
    required List<AiBookClassificationRequest> books,
    required BookTaxonomy taxonomy,
  }) async {
    if (books.isEmpty || taxonomy.categories.isEmpty) return const [];
    if (!await enabled) return const [];
    final service = await _settings.service();
    if (service == null) return const [];
    final prompt = AiBookClassificationPrompt.build(
      books: books,
      taxonomy: taxonomy,
    );
    if (prompt.allowedKeys.isEmpty) return const [];
    final client = _clientFactory(service);
    final reply = await client
        .complete(
          prompt.messages,
          limits: (
            stall: const Duration(seconds: 15),
            total: timeout,
            maxOutputChars: 8000,
            repeatedSentences: 20,
          ),
        )
        .timeout(timeout + const Duration(seconds: 2));
    return parseAiBookClassificationResponse(
          reply.content,
          allowedKeys: prompt.allowedKeys,
          allowedCategoryIds: prompt.allowedCategoryIds,
          allowedTagIds: prompt.allowedTagIds,
        ) ??
        const [];
  }
}

/// 給測試或服務注入的開關介面。
abstract interface class BookClassificationSettingsLike {
  Future<bool> enabled();
}

class _PrefsAiClassificationSwitch implements BookClassificationSettingsLike {
  const _PrefsAiClassificationSwitch();

  @override
  Future<bool> enabled() async {
    return BookClassificationSettings().aiClassificationEnabled();
  }
}
