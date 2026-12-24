import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_classification_dao.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_classification.dart';

void main() {
  test(
    'schema 26 upgrades to 27 with shelf metadata columns and classification '
    'table',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'nr-shelf-meta-migrate',
      );
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final current = AppDatabase.forTesting(NativeDatabase(file));
      await BookDao(current).upsert(
        Book(
          bookUrl: 'https://a.example/1',
          origin: 'https://a.example',
          name: '旧书',
          wordCountInt: 123456,
          shelfStatus: 'completed',
          shelfStatusLocked: true,
          metadataEnrichedAt: 42,
        ),
      );
      await BookClassificationDao(current).upsert(
        BookClassification(
          bookKey: 'https://a.example/1',
          categoryId: 'xuanhuan.dongfang',
          tags: const ['tag.xitong'],
          source: ClassificationSource.user,
          locked: true,
          taxonomyVersion: 1,
          updatedAt: 99,
        ),
      );
      await current.close();

      final old = AppDatabase.forTesting(
        NativeDatabase(
          file,
          setup: (raw) {
            raw.execute('ALTER TABLE books DROP COLUMN wordCountInt');
            raw.execute('ALTER TABLE books DROP COLUMN shelfStatus');
            raw.execute('ALTER TABLE books DROP COLUMN shelfStatusLocked');
            raw.execute('ALTER TABLE books DROP COLUMN metadataEnrichedAt');
            raw.execute('DROP TABLE book_classifications');
            raw.execute('PRAGMA user_version = 26');
          },
        ),
      );
      addTearDown(old.close);

      expect(old.schemaVersion, 27);
      final book = await BookDao(old).getByUrl('https://a.example/1');
      expect(book, isNotNull);
      expect(book!.name, '旧书');
      expect(book.wordCountInt, isNull);
      expect(book.shelfStatus, isNull);
      expect(book.shelfStatusLocked, isFalse);
      expect(book.shelfStatusValue, ShelfStatus.unknown);

      final classificationDao = BookClassificationDao(old);
      expect(await classificationDao.getAll(), isEmpty);
      await classificationDao.upsert(
        const BookClassification(
          bookKey: 'https://a.example/1',
          categoryId: 'xianxia',
          tags: ['tag.xiuxian'],
          source: ClassificationSource.rule,
          confidence: 0.8,
          taxonomyVersion: 1,
          updatedAt: 100,
        ),
      );
      final saved = await classificationDao.getByKey('https://a.example/1');
      expect(saved!.categoryId, 'xianxia');
      expect(saved.tags, ['tag.xiuxian']);
      expect(saved.confidence, 0.8);

      final version = await old.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.single, 27);
    },
  );

  test('old backup JSON without new shelf metadata fields still parses', () {
    final book = Book.fromJson({
      'bookUrl': 'u',
      'origin': 'o',
      'name': '舊備份',
      'type': 0,
      'isInBookshelf': 1,
    });
    expect(book.wordCountInt, isNull);
    expect(book.shelfStatus, isNull);
    expect(book.shelfStatusLocked, isFalse);
    expect(book.shelfStatusValue, ShelfStatus.unknown);
  });
}
