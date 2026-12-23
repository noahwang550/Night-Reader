import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/recommendation_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/recommendation/reading_status.dart';
import 'package:night_reader/core/models/recommendation/recommendation_models.dart';
import 'package:night_reader/core/models/source/book_source_logic.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test(
    'upgrading to schema 25 creates reading memory tables and keeps books',
    () async {
      final dir = await Directory.systemTemp.createTemp('nr-recommendation');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');

      final current = AppDatabase.forTesting(NativeDatabase(file));
      await BookDao(current).upsertAll([
        Book(
          bookUrl: 'https://a.test/book/1',
          origin: 'https://a.test',
          name: '旧书',
          author: '旧作者',
          type: BookSourceKind.novel.bookType,
          isInBookshelf: true,
        ),
      ]);
      await current.close();

      final old = AppDatabase.forTesting(
        NativeDatabase(
          file,
          setup: (raw) => raw
            ..execute('DROP INDEX IF EXISTS idx_recommendation_items_run')
            ..execute('DROP TABLE recommendation_items')
            ..execute('DROP TABLE recommendation_runs')
            ..execute('DROP TABLE recommendation_feedback')
            ..execute('DROP TABLE reading_statuses')
            ..execute('PRAGMA user_version = 24'),
        ),
      );
      addTearDown(old.close);

      expect((await BookDao(old).getInBookshelf()).single.name, '旧书');
      final dao = RecommendationDao(old);
      expect(await dao.getAllStatuses(), isEmpty);
      await dao.setStatus(
        recordName: '旧书',
        bookUrl: 'https://a.test/book/1',
        status: BookReadingStatus.finished,
      );
      final row = await dao.getStatus('旧书');
      expect(row?.status, BookReadingStatus.finished);
      await dao.markChapterPrompted(recordName: '旧书');
      expect((await dao.getStatus('旧书'))?.lastChapterPromptedAt, isNotNull);
      await dao.setFeedback(
        recordName: '旧书',
        bookName: '旧书',
        action: RecommendationFeedbackAction.like,
      );
      expect(
        (await dao.getAllFeedback()).single.action,
        RecommendationFeedbackAction.like,
      );
      await dao.saveRun(
        id: 'run',
        createdAt: DateTime(2026, 12, 23),
        expiresAt: DateTime(2026, 12, 24),
        profileHash: 'h',
        profileJson: '{}',
        seedsJson: '[]',
        aiRerankEnabled: false,
        items: [
          RecommendationItemDraft(
            bookKey: 'k',
            title: '推荐书',
            bookType: BookSourceKind.novel.bookType,
            bookUrl: 'https://a.test/book/2',
            origin: 'https://a.test',
            originName: '甲',
            origins: const [
              RecommendationOrigin(url: 'https://a.test', name: '甲'),
            ],
            score: 1,
            rank: 1,
            reason: '因為你看完了《旧书》',
            signals: const [],
            provenance: RecommendationProvenance.local,
          ),
        ],
      );
      final cache = await dao.loadLatestRun();
      expect(cache?.items.single.title, '推荐书');
      expect(cache?.run.profileHash, 'h');
    },
  );
}
