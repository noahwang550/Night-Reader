import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_classification.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/core/ai_repair/ai_repair_settings.dart';
import 'package:night_reader/core/taxonomy/ai_book_classification.dart';
import 'package:night_reader/core/taxonomy/book_classifier.dart';
import 'package:night_reader/core/taxonomy/book_taxonomy.dart';

Book _book({
  String name = '书',
  String author = '作者',
  String? kind,
  String? intro,
  String bookUrl = 'https://a.example/1',
}) => Book(
  bookUrl: bookUrl,
  origin: 'https://a.example',
  name: name,
  author: author,
  kind: kind,
  intro: intro,
  isInBookshelf: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BookTaxonomy taxonomy;

  setUpAll(() async {
    BookTaxonomy.clearCache();
    taxonomy = await BookTaxonomy.load();
  });

  group('shared taxonomy', () {
    test('asset loads with version, required roots, two levels and tags', () {
      expect(BookTaxonomy.assetPath, 'shared/taxonomy/book_taxonomy.json');
      expect(taxonomy.version, 1);
      final required = [
        '玄幻',
        '仙侠',
        '都市',
        '历史',
        '科幻',
        '悬疑',
        '言情',
        '游戏',
        '体育',
        '军事',
        '诸天无限',
        '轻小说',
      ];
      final rootNames = taxonomy.roots().map((c) => c.name).toSet();
      expect(rootNames, containsAll(required));
      expect(taxonomy.categories.length, 126);
      expect(taxonomy.tags.length, 100);
      expect(taxonomy.rules.length, 111);
      final paths = taxonomy.categories.map((c) => c.path).toSet();
      expect(paths.length, taxonomy.categories.length);
      for (final category in taxonomy.categories) {
        if (category.parentId != null) {
          expect(
            taxonomy.categories.any((c) => c.id == category.parentId),
            isTrue,
          );
        }
        expect(category.mediaType, isNotEmpty);
      }
      expect(
        taxonomy.categories.where((c) => c.parentId != null).length,
        greaterThan(40),
      );
      expect(taxonomy.tags.every((t) => t.id.isNotEmpty), isTrue);
      // Traditional aliases / input still resolve.
      expect(taxonomy.resolveCategoryToken('東方玄幻'), '玄幻/东方玄幻');
      expect(taxonomy.resolveCategoryToken('輕小說'), '轻小说');
      expect(taxonomy.resolveTagToken('系統'), '系统');
      expect(
        taxonomy.categoryAndDescendantIds('玄幻'),
        containsAll(['玄幻', '玄幻/东方玄幻', '玄幻/西方奇幻/剑与魔法']),
      );
    });
  });

  group('rule classifier', () {
    test('source kind and custom metadata win over title guesses', () {
      final result = classifyBookByRules(
        book: _book(name: '都市医仙', kind: '玄幻,东方玄幻,系统'),
        taxonomy: taxonomy,
      );
      expect(result.categoryId, '玄幻/东方玄幻');
      expect(result.source, ClassificationSource.metadata);
      expect(result.tags, contains('系统'));
      expect(result.tags, isNot(contains('玄幻')));
      expect(result.confidence, greaterThan(0.9));
    });

    test('EPUB subjects classify with metadata source and tags', () {
      final result = classifyBookByRules(
        book: _book(name: '无题'),
        taxonomy: taxonomy,
        metadataSubjects: const ['修仙', '剑修', '搞笑'],
      );
      expect(result.categoryId, startsWith('仙侠/'));
      expect(result.source, ClassificationSource.metadata);
      expect(result.tags, contains('修仙'));
      expect(result.tags, isNot(contains('仙侠')));
    });

    test('title, intro and filename keywords classify as rule source', () {
      final title = classifyBookByRules(
        book: _book(name: '我在末世开超市'),
        taxonomy: taxonomy,
      );
      expect(title.categoryId, '科幻/科幻末世');
      expect(title.source, ClassificationSource.rule);
      expect(title.confidence, closeTo(0.72, 0.08));

      final filename = classifyBookByRules(
        book: _book(name: '无题'),
        taxonomy: taxonomy,
        fileName: '我的修仙路.txt',
      );
      expect(filename.categoryId, startsWith('仙侠/'));
      expect(filename.source, ClassificationSource.rule);

      final intro = classifyBookByRules(
        book: _book(name: '无题', intro: '少年穿越到架空历史，靠种田争霸天下。'),
        taxonomy: taxonomy,
      );
      expect(intro.categoryId, isNotNull);
      expect(intro.source, ClassificationSource.rule);
    });

    test('unknown books return an empty result instead of guessing', () {
      final result = classifyBookByRules(
        book: _book(
          name: 'Zyzzyva',
          author: 'Nobody',
          intro: 'Lorem ipsum dolor sit amet.',
        ),
        taxonomy: taxonomy,
      );
      expect(result.isEmpty, isTrue);
      expect(result.categoryId, isNull);
      expect(result.confidence, isNull);
    });

    test('customTag legacy field is still used as metadata', () {
      final book = _book(name: '无题')..customTag = '悬疑,推理';
      final result = classifyBookByRules(book: book, taxonomy: taxonomy);
      expect(result.categoryId, '悬疑/悬疑推理');
      expect(result.source, ClassificationSource.metadata);
      expect(result.tags, contains('推理'));
      expect(result.tags, isNot(contains('悬疑')));
    });
  });

  group('classification model and merge rules', () {
    test('status and source parse aliases and default to unknown/rule', () {
      expect(ShelfStatus.parse('連載中'), ShelfStatus.ongoing);
      expect(ShelfStatus.parse('已完结'), ShelfStatus.completed);
      expect(ShelfStatus.parse('paused'), ShelfStatus.hiatus);
      expect(ShelfStatus.parse(''), ShelfStatus.unknown);
      expect(ShelfStatus.parse('weird'), ShelfStatus.unknown);
      expect(ClassificationSource.parse('pc'), ClassificationSource.pc);
      expect(ClassificationSource.parse('nope'), ClassificationSource.rule);
    });

    test('user lock blocks automatic writes; PC beats rule but not user', () {
      const locked = BookClassification(
        bookKey: 'k',
        categoryId: 'lishi',
        source: ClassificationSource.user,
        locked: true,
      );
      expect(
        classificationAcceptsAutomaticWrite(
          locked,
          incoming: ClassificationSource.metadata,
        ),
        isFalse,
      );
      expect(
        classificationAcceptsAutomaticWrite(
          locked,
          incoming: ClassificationSource.ai,
        ),
        isFalse,
      );
      expect(
        classificationAcceptsAutomaticWrite(
          locked,
          incoming: ClassificationSource.pc,
        ),
        isFalse,
      );

      const rule = BookClassification(
        bookKey: 'k',
        categoryId: 'lishi',
        source: ClassificationSource.rule,
        confidence: 0.6,
      );
      expect(
        classificationAcceptsAutomaticWrite(
          rule,
          incoming: ClassificationSource.pc,
        ),
        isTrue,
      );
      expect(
        classificationAcceptsAutomaticWrite(
          rule,
          incoming: ClassificationSource.ai,
        ),
        isTrue,
      );
      const pc = BookClassification(
        bookKey: 'k',
        categoryId: 'lishi',
        source: ClassificationSource.pc,
      );
      expect(
        classificationAcceptsAutomaticWrite(
          pc,
          incoming: ClassificationSource.ai,
        ),
        isFalse,
      );
    });

    test('JSON round-trips and tolerates old/partial payloads', () {
      final original = BookClassification(
        bookKey: 'sha256:abc',
        categoryId: 'youxi.dianjing',
        tags: const ['tag.dianjing'],
        source: ClassificationSource.ai,
        confidence: 0.84,
        locked: true,
        taxonomyVersion: 1,
        updatedAt: 123,
      );
      final round = BookClassification.fromJson(
        jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
      );
      expect(round.bookKey, original.bookKey);
      expect(round.categoryId, original.categoryId);
      expect(round.tags, original.tags);
      expect(round.source, original.source);
      expect(round.confidence, original.confidence);
      expect(round.locked, isTrue);
      expect(round.taxonomyVersion, 1);
      expect(round.updatedAt, 123);

      final old = BookClassification.fromJson({});
      expect(old.categoryId, isNull);
      expect(old.tags, isEmpty);
      expect(old.locked, isFalse);
      expect(old.source, ClassificationSource.rule);
    });
  });

  group('AI classifier', () {
    test('prompt only sends book metadata and taxonomy ids', () {
      final longIntro = '甲' * 400;
      final prompt = AiBookClassificationPrompt.build(
        books: [
          AiBookClassificationRequest(
            bookKey: 'https://a.example/1',
            name: '测试书',
            author: '作者',
            intro: longIntro,
            kind: '玄幻',
            fileName: '/private/path/book.txt',
          ),
        ],
        taxonomy: taxonomy,
      );
      final user = prompt.messages.last.content;
      final decoded = jsonDecode(user) as Map<String, dynamic>;
      final sentBook =
          (decoded['books'] as List).single as Map<String, dynamic>;
      expect(sentBook['bookKey'], 'https://a.example/1');
      expect((sentBook['intro'] as String).length, 280);
      expect(user, isNot(contains('甲' * 281)));
      expect(sentBook['fileName'], '/private/path/book.txt');
      expect(prompt.allowedKeys, {'https://a.example/1'});
      expect(prompt.allowedCategoryIds, contains('玄幻/东方玄幻'));
      expect(prompt.allowedTagIds, contains('系统'));
    });

    test('strict parser accepts only JSON array and known ids', () {
      final parsed = parseAiBookClassificationResponse(
        '[{"bookKey":"k1","categoryId":"玄幻/东方玄幻","tags":["系统","invented"],"confidence":0.87},'
        '{"bookKey":"unknown","categoryId":"玄幻"},'
        '{"bookKey":"k2","categoryId":"not-a-category","tags":["爽文"],"confidence":2}]',
        allowedKeys: const {'k1', 'k2'},
        allowedCategoryIds: const {'玄幻/东方玄幻'},
        allowedTagIds: const {'系统', '爽文'},
      );
      expect(parsed, hasLength(2));
      expect(parsed!.first.categoryId, '玄幻/东方玄幻');
      expect(parsed.first.tags, ['系统']);
      expect(parsed.first.confidence, 0.87);
      expect(parsed.last.categoryId, isNull);
      expect(parsed.last.tags, ['爽文']);
      expect(parsed.last.confidence, 1);

      expect(
        parseAiBookClassificationResponse(
          '```json\n[{"bookKey":"k1"}]\n```',
          allowedKeys: const {'k1'},
          allowedCategoryIds: const {},
          allowedTagIds: const {},
        ),
        isNull,
      );
      expect(
        parseAiBookClassificationResponse(
          '{"bookKey":"k1"}',
          allowedKeys: const {'k1'},
          allowedCategoryIds: const {},
          allowedTagIds: const {},
        ),
        isNull,
      );
      expect(
        parseAiBookClassificationResponse(
          '[not json]',
          allowedKeys: const {'k1'},
          allowedCategoryIds: const {},
          allowedTagIds: const {},
        ),
        isNull,
      );
    });

    test('disabled switch never calls the AI service', () async {
      var calls = 0;
      final classifier = DefaultAiBookClassifier(
        classificationSettings: const _FakeSwitch(false),
        clientFactory: (service) => _FakeClient(service, onCall: () => calls++),
      );
      final result = await classifier.classify(
        books: const [AiBookClassificationRequest(bookKey: 'k1', name: '书')],
        taxonomy: taxonomy,
      );
      expect(result, isEmpty);
      expect(calls, 0);
    });

    test('enabled classifier sends batch and parses reply', () async {
      List<AiMessage>? sent;
      final classifier = DefaultAiBookClassifier(
        settings: _FakeAiSettings(),
        classificationSettings: const _FakeSwitch(true),
        clientFactory: (service) => _FakeClient(
          service,
          onCall: () {},
          reply: '[{"bookKey":"k1","categoryId":"玄幻/东方玄幻","tags":["系统"],"confidence":0.9}]',
          capture: (messages) => sent = messages,
        ),
      );
      final result = await classifier.classify(
        books: const [
          AiBookClassificationRequest(bookKey: 'k1', name: '测试书', author: '作者'),
        ],
        taxonomy: taxonomy,
      );
      expect(sent, isNotNull);
      expect(result.single.bookKey, 'k1');
      expect(result.single.categoryId, '玄幻/东方玄幻');
      expect(result.single.tags, ['系统']);
      expect(result.single.confidence, 0.9);
    });
  });
}

class _FakeSwitch implements BookClassificationSettingsLike {
  const _FakeSwitch(this.value);

  final bool value;

  @override
  Future<bool> enabled() async => value;
}

class _FakeAiSettings extends AiRepairSettings {
  @override
  Future<AiService> service() async =>
      (baseUrl: 'https://ai.example/v1', apiKey: 'k', model: 'm', effort: '');
}

class _FakeClient extends AiChatClient {
  _FakeClient(
    super.service, {
    required this.onCall,
    this.reply = '[]',
    this.capture,
  });

  final void Function() onCall;
  final String reply;
  final void Function(List<AiMessage> messages)? capture;

  @override
  Future<AiReply> complete(
    List<AiMessage> messages, {
    List<AiTool> tools = const [],
    CancelToken? cancelToken,
    AiCallLimits? limits,
  }) async {
    onCall();
    capture?.call(messages);
    return AiReply(content: reply);
  }
}
