import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_classification_dao.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_classification.dart';
import 'package:night_reader/core/sync/shelf_metadata_sync.dart';
import 'package:night_reader/core/sync/sync_records.dart';

Book _book(String url) => Book(
  bookUrl: url,
  origin: 'https://src.example',
  name: '書',
  author: '作者',
  isInBookshelf: true,
);

void main() {
  late AppDatabase db;
  late BookDao bookDao;
  late BookClassificationDao classificationDao;
  late ShelfMetadataSync sync;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    bookDao = BookDao(db);
    classificationDao = BookClassificationDao(db);
    sync = ShelfMetadataSync(
      bookDao: bookDao,
      classificationDao: classificationDao,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'local exports classification and book shelf metadata keyed by bookKey',
    () async {
      final book = _book('https://a.example/1');
      await bookDao.upsert(book);
      await bookDao.updateShelfMetadata(
        book.bookUrl,
        shelfStatus: 'ongoing',
        shelfStatusLocked: true,
        wordCountInt: 32100,
        wordCount: '3.2萬字',
      );
      await classificationDao.upsert(
        BookClassification(
          bookKey: book.bookUrl,
          categoryId: 'xuanhuan.dongfang',
          tags: const ['tag.xitong'],
          source: ClassificationSource.pc,
          confidence: 0.92,
          taxonomyVersion: 1,
          updatedAt: 555,
        ),
      );
      final local = await sync.local();
      final record = local[book.bookUrl]!;
      expect(record.time, 555);
      expect(record.data['categoryId'], 'xuanhuan.dongfang');
      expect(record.data['tags'], ['tag.xitong']);
      expect(record.data['source'], 'pc');
      expect(record.data['locked'], isFalse);
      expect(record.data['taxonomyVersion'], 1);
      expect(record.data['shelfStatus'], 'ongoing');
      expect(record.data['shelfStatusLocked'], true);
      expect(record.data['wordCountInt'], 32100);
    },
  );

  test(
    'apply writes classification and status/wordCount to matching book',
    () async {
      final book = _book('https://a.example/2');
      await bookDao.upsert(book);
      final remote = {
        book.bookUrl: SyncRecord(
          time: 900,
          data: {
            'bookKey': book.bookUrl,
            'categoryId': 'lishi.jiakong',
            'tags': ['tag.zhongtian'],
            'source': 'rule',
            'confidence': 0.66,
            'locked': false,
            'taxonomyVersion': 1,
            'shelfStatus': 'completed',
            'shelfStatusLocked': false,
            'wordCountInt': 88888,
          },
        ),
      };
      final applied = await sync.apply(remote);
      expect(applied, contains(book.bookUrl));

      final stored = await classificationDao.getByKey(book.bookUrl);
      expect(stored!.categoryId, 'lishi.jiakong');
      expect(stored.tags, ['tag.zhongtian']);
      expect(stored.updatedAt, 900);
      final row = await bookDao.getByUrl(book.bookUrl);
      expect(row!.shelfStatus, 'completed');
      expect(row.shelfStatusLocked, isFalse);
      expect(row.wordCountInt, 88888);
      expect(row.wordCount, isNotNull);
    },
  );

  test('apply protects local user lock and newer taxonomy version', () async {
    final book = _book('https://a.example/3');
    await bookDao.upsert(book);
    await bookDao.updateShelfMetadata(
      book.bookUrl,
      shelfStatus: 'completed',
      shelfStatusLocked: true,
    );
    await classificationDao.upsert(
      BookClassification(
        bookKey: book.bookUrl,
        categoryId: 'xianxia',
        tags: const ['tag.xiuxian'],
        source: ClassificationSource.user,
        locked: true,
        taxonomyVersion: 2,
        updatedAt: 1000,
      ),
    );
    final remote = {
      book.bookUrl: SyncRecord(
        time: 2000,
        data: {
          'bookKey': book.bookUrl,
          'categoryId': 'dushi',
          'tags': ['tag.jianbao'],
          'source': 'rule',
          'confidence': 0.7,
          'locked': false,
          'taxonomyVersion': 1,
          'shelfStatus': 'ongoing',
          'shelfStatusLocked': false,
          'wordCountInt': 10,
        },
      ),
    };
    await sync.apply(remote);
    final stored = await classificationDao.getByKey(book.bookUrl);
    expect(stored!.categoryId, 'xianxia');
    expect(stored.source, ClassificationSource.user);
    expect(stored.locked, isTrue);
    expect(stored.taxonomyVersion, 2);
    final row = await bookDao.getByUrl(book.bookUrl);
    expect(row!.shelfStatus, 'completed');
    expect(row.shelfStatusLocked, isTrue);
    expect(row.wordCountInt, 10);
  });

  test(
    'remote user lock can replace a non-locked local classification',
    () async {
      final book = _book('https://a.example/4');
      await bookDao.upsert(book);
      await classificationDao.upsert(
        const BookClassification(
          bookKey: 'https://a.example/4',
          categoryId: 'dushi',
          source: ClassificationSource.rule,
          taxonomyVersion: 1,
          updatedAt: 1,
        ),
      );
      await sync.apply({
        book.bookUrl: SyncRecord(
          time: 3000,
          data: {
            'bookKey': book.bookUrl,
            'categoryId': 'xianxia',
            'tags': ['tag.xiuxian'],
            'source': 'user',
            'locked': true,
            'taxonomyVersion': 1,
            'shelfStatus': 'ongoing',
            'shelfStatusLocked': true,
            'wordCountInt': 500,
          },
        ),
      });
      final stored = await classificationDao.getByKey(book.bookUrl);
      expect(stored!.categoryId, 'xianxia');
      expect(stored.source, ClassificationSource.user);
      expect(stored.locked, isTrue);
      final row = await bookDao.getByUrl(book.bookUrl);
      expect(row!.shelfStatus, 'ongoing');
      expect(row.shelfStatusLocked, isTrue);
    },
  );

  test(
    'local book keyed by content fingerprint syncs across bookUrl changes',
    () async {
      final oldPathBook = Book(
        bookUrl: 'local:///old/path/book.epub',
        origin: 'loc_book',
        name: '本地書',
        author: '作者',
        isInBookshelf: true,
        fileFingerprint: 'fingerprint-abc',
        metadataEnrichedAt: 1,
      );
      await bookDao.upsert(oldPathBook);
      final local = await sync.local();
      expect(local.keys, contains('fingerprint-abc'));

      final restored = Book(
        bookUrl: 'local:///new/path/book.epub',
        origin: 'loc_book',
        name: '本地書',
        author: '作者',
        isInBookshelf: true,
        fileFingerprint: 'fingerprint-abc',
      );
      await bookDao.upsert(restored);
      // Remove old row so only the restored path remains.
      await bookDao.deleteByUrl(oldPathBook.bookUrl);
      await sync.apply({
        'fingerprint-abc': SyncRecord(
          time: 4000,
          data: {
            'bookKey': 'fingerprint-abc',
            'categoryId': 'dushi',
            'tags': ['tag.shenyi'],
            'source': 'pc',
            'taxonomyVersion': 1,
            'shelfStatus': 'completed',
            'shelfStatusLocked': true,
            'wordCountInt': 123,
          },
        ),
      });
      final classification = await classificationDao.getByKey(
        'fingerprint-abc',
      );
      expect(classification!.categoryId, 'dushi');
      final row = await bookDao.getByBookKey('fingerprint-abc');
      expect(row!.bookUrl, 'local:///new/path/book.epub');
      expect(row.shelfStatus, 'completed');
      expect(row.wordCountInt, 123);
    },
  );
}
