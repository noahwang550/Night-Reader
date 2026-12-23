// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_quality_dao.dart';

// ignore_for_file: type=lint
mixin _$ContentQualityDaoMixin on DatabaseAccessor<AppDatabase> {
  $ChapterQualityEntriesTable get chapterQualityEntries =>
      attachedDatabase.chapterQualityEntries;
  $ChapterContentVersionsTable get chapterContentVersions =>
      attachedDatabase.chapterContentVersions;
  $ChapterRawSnapshotsTable get chapterRawSnapshots =>
      attachedDatabase.chapterRawSnapshots;
  $ChapterVerificationCachesTable get chapterVerificationCaches =>
      attachedDatabase.chapterVerificationCaches;
  $SourceQualityStatsTable get sourceQualityStats =>
      attachedDatabase.sourceQualityStats;
  $BookFingerprintsTable get bookFingerprints =>
      attachedDatabase.bookFingerprints;
  ContentQualityDaoManager get managers => ContentQualityDaoManager(this);
}

class ContentQualityDaoManager {
  final _$ContentQualityDaoMixin _db;
  ContentQualityDaoManager(this._db);
  $$ChapterQualityEntriesTableTableManager get chapterQualityEntries =>
      $$ChapterQualityEntriesTableTableManager(
        _db.attachedDatabase,
        _db.chapterQualityEntries,
      );
  $$ChapterContentVersionsTableTableManager get chapterContentVersions =>
      $$ChapterContentVersionsTableTableManager(
        _db.attachedDatabase,
        _db.chapterContentVersions,
      );
  $$ChapterRawSnapshotsTableTableManager get chapterRawSnapshots =>
      $$ChapterRawSnapshotsTableTableManager(
        _db.attachedDatabase,
        _db.chapterRawSnapshots,
      );
  $$ChapterVerificationCachesTableTableManager get chapterVerificationCaches =>
      $$ChapterVerificationCachesTableTableManager(
        _db.attachedDatabase,
        _db.chapterVerificationCaches,
      );
  $$SourceQualityStatsTableTableManager get sourceQualityStats =>
      $$SourceQualityStatsTableTableManager(
        _db.attachedDatabase,
        _db.sourceQualityStats,
      );
  $$BookFingerprintsTableTableManager get bookFingerprints =>
      $$BookFingerprintsTableTableManager(
        _db.attachedDatabase,
        _db.bookFingerprints,
      );
}
