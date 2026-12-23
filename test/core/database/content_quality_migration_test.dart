import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/core/database/app_database.dart';

/// schema 25：新增正文品質、版本、原始頁面、比對快取、書源品質與書本指紋表。
void main() {
  test('upgrading from schema 24 creates quality tables and indexes', () async {
    final db = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('PRAGMA user_version = 24');
        },
      ),
    );
    addTearDown(db.close);

    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name IN ("
          "'chapter_quality_entries', "
          "'chapter_content_versions', "
          "'chapter_raw_snapshots', "
          "'chapter_verification_caches', "
          "'source_quality_stats', "
          "'book_fingerprints')",
        )
        .get();
    expect(tables, hasLength(6));

    final dao = db.contentQualityDao;
    await dao.upsertQualityRecord(
      ChapterQualityRecord(
        origin: 'https://s.example',
        bookUrl: 'https://s.example/b/1',
        chapterIndex: 2,
        chapterUrl: 'https://s.example/c/2',
        contentHash: 'h2',
        kind: ContentQualityKind.wrongBook,
        confidence: ContentQualityConfidence.high,
        reasons: const ['與本書指紋幾乎沒有重疊'],
        detectedAt: 1,
        updatedAt: 1,
      ),
    );
    final loaded = await dao.getQualityRecord(
      origin: 'https://s.example',
      bookUrl: 'https://s.example/b/1',
      chapterIndex: 2,
    );
    expect(loaded?.kind, ContentQualityKind.wrongBook);
    expect(loaded?.reasons, ['與本書指紋幾乎沒有重疊']);

    await dao.insertContentVersion(
      const ChapterContentVersion(
        id: 'v1',
        origin: 'https://s.example',
        bookUrl: 'https://s.example/b/1',
        chapterIndex: 2,
        chapterUrl: 'https://s.example/c/2',
        role: 'original',
        content: '原文',
        contentHash: 'h2',
        createdAt: 1,
      ),
    );
    expect(
      await dao.getContentVersions(
        origin: 'https://s.example',
        bookUrl: 'https://s.example/b/1',
        chapterIndex: 2,
      ),
      hasLength(1),
    );

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, db.schemaVersion);
  });
}
