import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/ai_repair/ai_chat_client.dart';
import 'package:night_reader/core/ai_repair/ai_repair_settings.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_classification_dao.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_classification.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source/book_source_service.dart';
import 'package:night_reader/core/taxonomy/ai_book_classification.dart';
import 'package:night_reader/core/taxonomy/book_metadata_service.dart';
import 'package:night_reader/core/taxonomy/book_taxonomy.dart';

BookTaxonomy _taxonomy() => BookTaxonomy.fromJson({
  'version': 1,
  'categories': [
    {
      'id': 'xuanhuan',
      'parentId': null,
      'name': '玄幻',
      'aliases': const ['玄幻'],
      'mediaType': 'novel',
      'sort': 10,
    },
    {
      'id': 'xuanhuan.dongfang',
      'parentId': 'xuanhuan',
      'name': '东方玄幻',
      'aliases': const ['东方玄幻', '東方玄幻'],
      'mediaType': 'novel',
      'sort': 10,
    },
    {
      'id': 'dushi',
      'parentId': null,
      'name': '都市',
      'aliases': const ['都市'],
      'mediaType': 'novel',
      'sort': 20,
    },
  ],
  'tags': [
    {
      'id': 'tag.xitong',
      'name': '系统',
      'aliases': const ['系统', '系統'],
      'categoryId': null,
      'sort': 10,
    },
  ],
});

Book _book(String url, {bool local = false, String? name, String? kind}) =>
    Book(
      bookUrl: url,
      origin: local ? 'loc_book' : 'https://src.example',
      originName: '测试源',
      name: name ?? '无题',
      author: '作者',
      kind: kind,
      type: 0,
      isInBookshelf: true,
      wordCountInt: local ? 100 : null,
      metadataEnrichedAt: local ? 1 : null,
    );

void main() {
  late AppDatabase db;
  late BookDao bookDao;
  late BookClassificationDao classificationDao;
  late BookTaxonomy taxonomy;
  late BookMetadataService service;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    bookDao = BookDao(db);
    classificationDao = BookClassificationDao(db);
    taxonomy = _taxonomy();
    service = BookMetadataService(
      classificationDao: classificationDao,
      bookDao: bookDao,
      taxonomyLoader: () async => taxonomy,
      clock: () => DateTime.fromMillisecondsSinceEpoch(1000000),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'rule/metadata classify persists source, confidence and taxonomy version',
    () async {
      final book = _book('https://a.example/1', kind: '玄幻,东方玄幻,系统');
      await bookDao.upsert(book);
      final saved = await service.classifyAndSave(book);
      expect(saved, isNotNull);
      expect(saved!.categoryId, '玄幻/东方玄幻');
      expect(saved.source, ClassificationSource.metadata);
      expect(saved.confidence, greaterThan(0.9));
      expect(saved.taxonomyVersion, 1);
      expect(saved.tags, ['系统']);
      expect(saved.locked, isFalse);
      final stored = await classificationDao.getByKey(book.bookUrl);
      expect(stored!.categoryId, '玄幻/东方玄幻');
    },
  );

  test(
    'manual classification and status lock against later automatic writes',
    () async {
      final book = _book('https://a.example/2', kind: '都市');
      await bookDao.upsert(book);
      final manual = await service.saveUserClassification(
        book,
        categoryId: '玄幻/东方玄幻',
        tags: const ['系统'],
      );
      expect(manual!.source, ClassificationSource.user);
      expect(manual.locked, isTrue);

      // Later metadata/rule classification must not overwrite the user's pick.
      final blocked = await service.classifyAndSave(
        book.copyWith(kind: '都市'),
        force: true,
      );
      expect(blocked!.categoryId, '玄幻/东方玄幻');
      expect(blocked.source, ClassificationSource.user);
      expect(blocked.locked, isTrue);

      // PC metadata is also lower priority than an explicit user lock.
      final pc = await service.savePcClassification(
        bookKey: book.bookUrl,
        categoryId: '都市',
        tags: const ['系统'],
        confidence: 0.99,
      );
      expect(pc!.categoryId, '玄幻/东方玄幻');
      expect(pc.source, ClassificationSource.user);

      expect(await service.setShelfStatus(book, ShelfStatus.completed), isTrue);
      var row = await bookDao.getByUrl(book.bookUrl);
      expect(row!.shelfStatus, 'completed');
      expect(row.shelfStatusValue, ShelfStatus.completed);
      expect(row.shelfStatusLocked, isTrue);

      // Enrichment/AI must not overwrite locked status or classification.
      final result = await service.enrichShelfBooks([row], allowAi: false);
      expect(result.changed, isFalse);
      row = await bookDao.getByUrl(book.bookUrl);
      expect(row!.shelfStatus, 'completed');
      expect(row.shelfStatusLocked, isTrue);
      expect(
        (await classificationDao.getByKey(book.bookUrl))!.categoryId,
        '玄幻/东方玄幻',
      );
    },
  );

  test('PC metadata beats rule when not locked', () async {
    final book = _book('https://a.example/3', kind: '都市');
    await bookDao.upsert(book);
    await service.classifyAndSave(book);
    expect(
      (await classificationDao.getByKey(book.bookUrl))!.source,
      ClassificationSource.metadata,
    );
    final saved = await service.savePcClassification(
      bookKey: book.bookUrl,
      categoryId: '玄幻/东方玄幻',
      tags: const ['系统'],
      confidence: 0.95,
    );
    expect(saved!.source, ClassificationSource.pc);
    expect(saved.categoryId, '玄幻/东方玄幻');
    // Rule classification can no longer downgrade PC metadata.
    final after = await service.classifyAndSave(book, force: true);
    expect(after!.source, ClassificationSource.pc);
    expect(after.categoryId, '玄幻/东方玄幻');
  });

  test('network enrichment fills missing intro/kind/wordCount, classifies and caches', () async {
    await BookSourceDao(db).upsert(
      BookSource(
        bookSourceUrl: 'https://src.example',
        bookSourceName: '测试源',
        enabled: true,
      ),
    );
    final book = _book('https://a.example/4');
    await bookDao.upsert(book);
    final fakeSource = _FakeSourceService(
      (source, input) async => Book(
        bookUrl: input.bookUrl,
        origin: input.origin,
        name: input.name,
        intro: '一个东方玄幻故事',
        kind: '玄幻,东方玄幻',
        wordCount: '1.2万字',
      ),
    );
    final rich = BookMetadataService(
      classificationDao: classificationDao,
      bookDao: bookDao,
      sourceDao: BookSourceDao(db),
      sourceService: fakeSource,
      taxonomyLoader: () async => taxonomy,
      clock: () => DateTime.fromMillisecondsSinceEpoch(1000000),
    );
    final result = await rich.enrichShelfBooks([book], allowAi: false);
    expect(result.metadataFetched, 1);
    expect(result.classified, 1);
    expect(result.changed, isTrue);
    expect(fakeSource.calls, 1);

    final row = await bookDao.getByUrl(book.bookUrl);
    expect(row!.intro, '一个东方玄幻故事');
    expect(row.kind, '玄幻,东方玄幻');
    expect(row.wordCountInt, 12000);
    expect(row.wordCount, '1.2万字');
    expect(row.metadataEnrichedAt, 1000000);
    expect(row.shelfStatusValue, ShelfStatus.unknown);
    final classification = await classificationDao.getByKey(book.bookUrl);
    expect(classification!.categoryId, '玄幻/东方玄幻');
    expect(classification.source, ClassificationSource.metadata);

    // Second run within TTL neither hits the source nor reclassifies.
    final second = await rich.enrichShelfBooks([row], allowAi: false);
    expect(second.changed, isFalse);
    expect(second.metadataFetched, 0);
    expect(fakeSource.calls, 1);
  });

  test('background enrichment respects limit, concurrency cap and timeout', () async {
    final books = [
      for (var i = 0; i < 5; i++) _book('https://a.example/slow-$i'),
    ];
    for (final book in books) {
      await bookDao.upsert(book);
    }
    var active = 0;
    var maxActive = 0;
    var calls = 0;
    final slow = _FakeSourceService((source, input) async {
      calls++;
      active++;
      if (active > maxActive) maxActive = active;
      await Future<void>.delayed(const Duration(milliseconds: 30));
      active--;
      return input.copyWith(intro: '简介', kind: '玄幻');
    });
    final source = BookSource(
      bookSourceUrl: 'https://src.example',
      bookSourceName: '测试源',
      enabled: true,
    );
    await BookSourceDao(db).upsert(source);
    final limited = BookMetadataService(
      classificationDao: classificationDao,
      bookDao: bookDao,
      sourceDao: BookSourceDao(db),
      sourceService: slow,
      taxonomyLoader: () async => taxonomy,
      clock: () => DateTime.fromMillisecondsSinceEpoch(1000000),
    );
    final result = await limited.enrichShelfBooks(
      books,
      limit: 4,
      concurrency: 2,
      allowAi: false,
    );
    expect(calls, 4);
    expect(maxActive, lessThanOrEqualTo(2));
    expect(result.changed, isTrue);

    // Timeout does not throw and marks the attempt so we do not hammer forever.
    final timeoutBook = _book('https://a.example/timeout');
    await bookDao.upsert(timeoutBook);
    final hanging = _FakeSourceService((source, input) async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return input.copyWith(intro: '太慢', kind: '玄幻');
    });
    final timed = BookMetadataService(
      classificationDao: classificationDao,
      bookDao: bookDao,
      sourceDao: BookSourceDao(db),
      sourceService: hanging,
      taxonomyLoader: () async => taxonomy,
      clock: () => DateTime.fromMillisecondsSinceEpoch(2000000),
    );
    final timeoutResult = await timed.enrichShelfBooks(
      [timeoutBook],
      fetchTimeout: const Duration(milliseconds: 20),
      allowAi: false,
    );
    expect(timeoutResult.metadataFetched, 0);
    final row = await bookDao.getByUrl(timeoutBook.bookUrl);
    expect(row!.metadataEnrichedAt, 2000000);
  });

  test(
    'local book with missing classification gets rule classification',
    () async {
      final book = _book(
        'local:///books/demo.txt',
        local: true,
        name: '我在都市当神医',
      );
      await bookDao.upsert(book);
      final result = await service.enrichShelfBooks([book], allowAi: false);
      expect(result.changed, isTrue);
      final classification = await classificationDao.getByKey(book.bookUrl);
      expect(classification, isNotNull);
      expect(classification!.source, ClassificationSource.rule);
    },
  );

  test(
    'AI classification writes ai source with confidence when enabled',
    () async {
      final book = _book('https://a.example/ai');
      await bookDao.upsert(book);
      final fakeAi = DefaultAiBookClassifier(
        settings: _FakeAiSettings(),
        classificationSettings: const _FakeSwitch(true),
        clientFactory: (service) => _FakeAiClient(
          service,
          '[{"bookKey":"https://a.example/ai","categoryId":"玄幻/东方玄幻","tags":["系统"],"confidence":0.86}]',
        ),
      );
      final aiService = BookMetadataService(
        classificationDao: classificationDao,
        bookDao: bookDao,
        taxonomyLoader: () async => taxonomy,
        aiClassifier: fakeAi,
        clock: () => DateTime.fromMillisecondsSinceEpoch(3000000),
      );
      final result = await aiService.enrichShelfBooks([book]);
      expect(result.aiClassified, 1);
      final stored = await classificationDao.getByKey(book.bookUrl);
      expect(stored!.source, ClassificationSource.ai);
      expect(stored.categoryId, '玄幻/东方玄幻');
      expect(stored.tags, ['系统']);
      expect(stored.confidence, 0.86);
      expect(stored.taxonomyVersion, 1);
    },
  );
}

class _FakeSourceService extends BookSourceService {
  _FakeSourceService(this.handler);

  final Future<Book> Function(BookSource source, Book book) handler;
  int calls = 0;

  @override
  Future<Book> getBookInfo(
    BookSource source,
    Book book, {
    CancelToken? cancelToken,
  }) {
    calls++;
    return handler(source, book);
  }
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

class _FakeAiClient extends AiChatClient {
  _FakeAiClient(super.service, this.reply);

  final String reply;

  @override
  Future<AiReply> complete(
    List<AiMessage> messages, {
    List<AiTool> tools = const [],
    CancelToken? cancelToken,
    AiCallLimits? limits,
  }) async => AiReply(content: reply);
}
