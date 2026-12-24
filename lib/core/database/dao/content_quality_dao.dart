import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';

import '../app_database.dart';
import '../tables/app_tables.dart';

part 'content_quality_dao.g.dart';

/// 正文品質、版本、原始頁面、比對快取、書源品質與書本指紋的存取。
@DriftAccessor(
  tables: [
    ChapterQualityEntries,
    ChapterContentVersions,
    ChapterRawSnapshots,
    ChapterVerificationCaches,
    SourceQualityStats,
    BookFingerprints,
  ],
)
class ContentQualityDao extends DatabaseAccessor<AppDatabase>
    with _$ContentQualityDaoMixin {
  ContentQualityDao(super.db);

  // ───────────── 品質紀錄 ─────────────

  Future<ChapterQualityRecord?> getQualityRecord({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
  }) async {
    final row =
        await (select(chapterQualityEntries)..where(
              (t) =>
                  t.origin.equals(origin) &
                  t.bookUrl.equals(bookUrl) &
                  t.chapterIndex.equals(chapterIndex),
            ))
            .getSingleOrNull();
    return row == null ? null : _mapQuality(row);
  }

  Future<List<ChapterQualityRecord>> getQualityRecordsByBook({
    required String origin,
    required String bookUrl,
  }) async {
    final rows =
        await (select(chapterQualityEntries)
              ..where(
                (t) => t.origin.equals(origin) & t.bookUrl.equals(bookUrl),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
            .get();
    return rows.map(_mapQuality).toList(growable: false);
  }

  Future<List<ChapterQualityRecord>> getAllQualityRecords() async {
    final rows = await (select(
      chapterQualityEntries,
    )..orderBy([(t) => OrderingTerm.asc(t.bookUrl)])).get();
    return rows.map(_mapQuality).toList(growable: false);
  }

  /// 這本書是否有可當指紋樣本的 clean／已修復品質紀錄。
  Future<bool> hasFingerprintSampleRecord({
    required String origin,
    required String bookUrl,
  }) async {
    final row = await customSelect(
      'SELECT 1 AS found FROM chapter_quality_entries '
      'WHERE origin = ? AND bookUrl = ? AND (kind = ? OR repaired = 1) LIMIT 1',
      variables: [
        Variable.withString(origin),
        Variable.withString(bookUrl),
        Variable.withString(ContentQualityKind.clean.name),
      ],
      readsFrom: {chapterQualityEntries},
    ).getSingleOrNull();
    return row != null;
  }

  Future<List<ChapterQualityRecord>> getAbnormalQualityRecordsByBook({
    required String origin,
    required String bookUrl,
  }) async {
    final rows =
        await (select(chapterQualityEntries)
              ..where(
                (t) =>
                    t.origin.equals(origin) &
                    t.bookUrl.equals(bookUrl) &
                    t.kind.equals(ContentQualityKind.clean.name).not(),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.chapterIndex)]))
            .get();
    return rows.map(_mapQuality).toList(growable: false);
  }

  Future<List<ChapterQualityRecord>> getDuplicateCandidates({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
    required String simhash,
    String? contentHash,
  }) async {
    final found = <String, ChapterQualityRecord>{};
    if (contentHash != null && contentHash.isNotEmpty) {
      final exactRows =
          await (select(chapterQualityEntries)
                ..where((t) => t.contentHash.equals(contentHash))
                ..limit(20))
              .get();
      for (final row in exactRows) {
        final record = _mapQuality(row);
        if (record.origin != origin || record.bookUrl != bookUrl) {
          found['${record.origin}|${record.bookUrl}|${record.chapterIndex}'] =
              record;
        }
      }
    }
    final recentQuery = select(chapterQualityEntries)
      ..where(
        (t) => (t.origin.equals(origin) & t.bookUrl.equals(bookUrl)).not(),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
      ..limit(500);
    final recentRows = await recentQuery.get();
    for (final row in recentRows) {
      final record = _mapQuality(row);
      if (record.chapterIndex == chapterIndex && record.bookUrl == bookUrl) {
        continue;
      }
      if (record.simhash.length == 16 &&
          simhash.isNotEmpty &&
          record.simhash.length == simhash.length) {
        found['${record.origin}|${record.bookUrl}|${record.chapterIndex}'] =
            record;
      }
    }
    return found.values.toList(growable: false);
  }

  Future<void> upsertQualityRecord(ChapterQualityRecord record) {
    return into(chapterQualityEntries).insertOnConflictUpdate(
      ChapterQualityEntriesCompanion.insert(
        origin: record.origin,
        bookUrl: record.bookUrl,
        chapterIndex: record.chapterIndex,
        chapterUrl: record.chapterUrl,
        contentHash: record.contentHash,
        kind: record.kind.name,
        confidence: record.confidence.name,
        flagsJson: Value(jsonEncode(record.flags.map((f) => f.name).toList())),
        reasonsJson: Value(jsonEncode(record.reasons)),
        metricsJson: Value(jsonEncode(record.metrics.toJson())),
        simhash: Value(record.simhash),
        repaired: Value(record.repaired),
        displayedSourceOrigin: Value(record.displayedSourceOrigin),
        displayedSourceName: Value(record.displayedSourceName),
        displayedChapterUrl: Value(record.displayedChapterUrl),
        displayedChapterIndex: Value(record.displayedChapterIndex),
        originalContentHash: Value(record.originalContentHash),
        originalSourceOrigin: Value(record.originalSourceOrigin),
        originalSourceName: Value(record.originalSourceName),
        detectedAt: record.detectedAt,
        updatedAt: record.updatedAt,
      ),
    );
  }

  Future<void> deleteQualityRecord({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
  }) async {
    await (delete(chapterQualityEntries)..where(
          (t) =>
              t.origin.equals(origin) &
              t.bookUrl.equals(bookUrl) &
              t.chapterIndex.equals(chapterIndex),
        ))
        .go();
  }

  Future<void> deleteQualityByBook(String origin, String bookUrl) async {
    await (delete(
      chapterQualityEntries,
    )..where((t) => t.origin.equals(origin) & t.bookUrl.equals(bookUrl))).go();
    await (delete(
      chapterContentVersions,
    )..where((t) => t.origin.equals(origin) & t.bookUrl.equals(bookUrl))).go();
    await (delete(
      chapterRawSnapshots,
    )..where((t) => t.origin.equals(origin) & t.bookUrl.equals(bookUrl))).go();
    await (delete(
      chapterVerificationCaches,
    )..where((t) => t.bookUrl.equals(bookUrl))).go();
    await (delete(
      bookFingerprints,
    )..where((t) => t.origin.equals(origin) & t.bookUrl.equals(bookUrl))).go();
  }

  Future<int> deleteNotOnShelf({Set<String> except = const {}}) {
    final books = attachedDatabase.books;
    final owner = selectOnly(books)
      ..addColumns([books.bookUrl])
      ..where(
        books.isInBookshelf.equals(true) &
            books.bookUrl.equalsExp(chapterQualityEntries.bookUrl) &
            books.origin.equalsExp(chapterQualityEntries.origin),
      );
    return (delete(
      chapterQualityEntries,
    )..where((t) => notExistsQuery(owner) & t.bookUrl.isNotIn(except))).go();
  }

  Future<void> moveOrigin(String from, String to) async {
    await (update(chapterQualityEntries)..where((t) => t.origin.equals(from)))
        .write(ChapterQualityEntriesCompanion(origin: Value(to)));
    await (update(chapterContentVersions)..where((t) => t.origin.equals(from)))
        .write(ChapterContentVersionsCompanion(origin: Value(to)));
    await (update(chapterRawSnapshots)..where((t) => t.origin.equals(from)))
        .write(ChapterRawSnapshotsCompanion(origin: Value(to)));
    await (update(bookFingerprints)..where((t) => t.origin.equals(from))).write(
      BookFingerprintsCompanion(origin: Value(to)),
    );
  }

  Future<void> replaceQualityRecordsForBackup(
    Iterable<ChapterQualityRecord> records,
  ) async {
    for (final record in records) {
      await upsertQualityRecord(record);
    }
  }

  // ───────────── 正文版本 ─────────────

  Future<void> insertContentVersion(ChapterContentVersion version) {
    return into(chapterContentVersions).insertOnConflictUpdate(
      ChapterContentVersionsCompanion.insert(
        id: version.id,
        origin: version.origin,
        bookUrl: version.bookUrl,
        chapterIndex: version.chapterIndex,
        chapterUrl: version.chapterUrl,
        role: version.role,
        content: version.content,
        contentHash: version.contentHash,
        sourceOrigin: Value(version.sourceOrigin),
        sourceName: Value(version.sourceName),
        sourceChapterUrl: Value(version.sourceChapterUrl),
        metadataJson: Value(jsonEncode(version.metadata)),
        createdAt: version.createdAt,
      ),
    );
  }

  Future<List<ChapterContentVersion>> getContentVersions({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
    String? role,
  }) async {
    final query = select(chapterContentVersions)
      ..where(
        (t) =>
            t.origin.equals(origin) &
            t.bookUrl.equals(bookUrl) &
            t.chapterIndex.equals(chapterIndex),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (role != null) {
      query.where((t) => t.role.equals(role));
    }
    final rows = await query.get();
    return rows.map(_mapVersion).toList(growable: false);
  }

  Future<ChapterContentVersion?> getLatestVersion({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
    required String role,
  }) async {
    final versions = await getContentVersions(
      origin: origin,
      bookUrl: bookUrl,
      chapterIndex: chapterIndex,
      role: role,
    );
    return versions.isEmpty ? null : versions.first;
  }

  // ───────────── 原始頁面快照 ─────────────

  Future<void> insertRawSnapshot({
    required String id,
    required String origin,
    required String bookUrl,
    required int chapterIndex,
    required String chapterUrl,
    required String? sourceOrigin,
    required RawPageSnapshot page,
    required DateTime capturedAt,
    required DateTime expiresAt,
  }) {
    return into(chapterRawSnapshots).insertOnConflictUpdate(
      ChapterRawSnapshotsCompanion.insert(
        id: id,
        origin: origin,
        bookUrl: bookUrl,
        chapterIndex: chapterIndex,
        chapterUrl: chapterUrl,
        sourceOrigin: Value(sourceOrigin),
        pageUrl: page.pageUrl,
        body: page.body,
        contentType: Value(page.contentType),
        metadataJson: Value(jsonEncode(page.metadata)),
        capturedAt: capturedAt.millisecondsSinceEpoch,
        expiresAt: expiresAt.millisecondsSinceEpoch,
      ),
    );
  }

  Future<List<ChapterRawSnapshotRow>> getRawSnapshots({
    required String origin,
    required String bookUrl,
    required int chapterIndex,
  }) {
    return (select(chapterRawSnapshots)
          ..where(
            (t) =>
                t.origin.equals(origin) &
                t.bookUrl.equals(bookUrl) &
                t.chapterIndex.equals(chapterIndex),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.capturedAt)]))
        .get();
  }

  Future<int> deleteExpiredSnapshots(DateTime now) {
    return (delete(chapterRawSnapshots)..where(
          (t) => t.expiresAt.isSmallerThanValue(now.millisecondsSinceEpoch),
        ))
        .go();
  }

  Future<int> deleteExpiredVerifications(DateTime now) {
    return (delete(chapterVerificationCaches)..where(
          (t) => t.expiresAt.isSmallerThanValue(now.millisecondsSinceEpoch),
        ))
        .go();
  }

  // ───────────── 跨書源比對快取 ─────────────

  Future<({ChapterVerificationResult result, DateTime expiresAt})?>
  getVerificationCache(String cacheKey) async {
    final row = await (select(
      chapterVerificationCaches,
    )..where((t) => t.cacheKey.equals(cacheKey))).getSingleOrNull();
    if (row == null) return null;
    final decoded = jsonDecode(row.resultJson);
    if (decoded is! Map) return null;
    final result = ChapterVerificationResult.fromJson(
      decoded.map((k, v) => MapEntry(k.toString(), v)),
    );
    return (
      result: result,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(row.expiresAt),
    );
  }

  Future<void> putVerificationCache({
    required String cacheKey,
    required String bookUrl,
    required int chapterIndex,
    required ChapterVerificationResult result,
    required DateTime expiresAt,
  }) {
    return into(chapterVerificationCaches).insertOnConflictUpdate(
      ChapterVerificationCachesCompanion.insert(
        cacheKey: cacheKey,
        bookUrl: bookUrl,
        chapterIndex: chapterIndex,
        resultJson: jsonEncode(result.toJson(includeContent: true)),
        checkedAt: result.checkedAt.millisecondsSinceEpoch,
        expiresAt: expiresAt.millisecondsSinceEpoch,
      ),
    );
  }

  Future<void> deleteVerificationCache(String cacheKey) async {
    await (delete(
      chapterVerificationCaches,
    )..where((t) => t.cacheKey.equals(cacheKey))).go();
  }

  // ───────────── 書源品質 ─────────────

  Future<SourceQualityStatRow?> getSourceQualityStat({
    required String sourceOrigin,
    required String scopeBookUrl,
  }) {
    return (select(sourceQualityStats)..where(
          (t) =>
              t.sourceOrigin.equals(sourceOrigin) &
              t.scopeBookUrl.equals(scopeBookUrl),
        ))
        .getSingleOrNull();
  }

  Future<List<SourceQualityStatRow>> getSourceQualityStats({
    required String sourceOrigin,
  }) {
    return (select(
      sourceQualityStats,
    )..where((t) => t.sourceOrigin.equals(sourceOrigin))).get();
  }

  Future<void> upsertSourceQualityStat({
    required String sourceOrigin,
    required String scopeBookUrl,
    required int mismatchCount,
    required int verifiedCount,
    required int? lastMismatchAt,
    required int? quarantinedUntil,
    required String status,
    required int updatedAt,
  }) {
    return into(sourceQualityStats).insertOnConflictUpdate(
      SourceQualityStatsCompanion.insert(
        sourceOrigin: sourceOrigin,
        scopeBookUrl: Value(scopeBookUrl),
        mismatchCount: Value(mismatchCount),
        verifiedCount: Value(verifiedCount),
        lastMismatchAt: Value(lastMismatchAt),
        quarantinedUntil: Value(quarantinedUntil),
        status: Value(status),
        updatedAt: updatedAt,
      ),
    );
  }

  /// 記一次已確認的串書；同一本書累積 2 次就降級並隔離一段時間，
  /// 整份書源清單累積 3 次也隔離。
  Future<SourceQualityStatRow> recordSourceMismatch({
    required String sourceOrigin,
    required String bookUrl,
    required DateTime now,
    Duration quarantineDuration = const Duration(hours: 24),
  }) async {
    Future<SourceQualityStatRow> bump(String scope, int threshold) async {
      final existing = await getSourceQualityStat(
        sourceOrigin: sourceOrigin,
        scopeBookUrl: scope,
      );
      final mismatch = (existing?.mismatchCount ?? 0) + 1;
      final verified = existing?.verifiedCount ?? 0;
      final quarantined = mismatch >= threshold
          ? now.add(quarantineDuration).millisecondsSinceEpoch
          : existing?.quarantinedUntil;
      final status = mismatch >= threshold
          ? 'quarantined'
          : mismatch > 0
          ? 'degraded'
          : 'healthy';
      await upsertSourceQualityStat(
        sourceOrigin: sourceOrigin,
        scopeBookUrl: scope,
        mismatchCount: mismatch,
        verifiedCount: verified,
        lastMismatchAt: now.millisecondsSinceEpoch,
        quarantinedUntil: quarantined,
        status: status,
        updatedAt: now.millisecondsSinceEpoch,
      );
      return (await getSourceQualityStat(
        sourceOrigin: sourceOrigin,
        scopeBookUrl: scope,
      ))!;
    }

    await bump(bookUrl, 2);
    return bump('', 3);
  }

  Future<void> recordSourceVerified({
    required String sourceOrigin,
    required String bookUrl,
    required DateTime now,
  }) async {
    for (final scope in [bookUrl, '']) {
      final existing = await getSourceQualityStat(
        sourceOrigin: sourceOrigin,
        scopeBookUrl: scope,
      );
      await upsertSourceQualityStat(
        sourceOrigin: sourceOrigin,
        scopeBookUrl: scope,
        mismatchCount: existing?.mismatchCount ?? 0,
        verifiedCount: (existing?.verifiedCount ?? 0) + 1,
        lastMismatchAt: existing?.lastMismatchAt,
        quarantinedUntil: existing?.quarantinedUntil,
        status: existing?.status ?? 'healthy',
        updatedAt: now.millisecondsSinceEpoch,
      );
    }
  }

  // ───────────── 書本指紋 ─────────────

  Future<BookFingerprintRow?> getBookFingerprint({
    required String origin,
    required String bookUrl,
  }) {
    return (select(bookFingerprints)
          ..where((t) => t.origin.equals(origin) & t.bookUrl.equals(bookUrl)))
        .getSingleOrNull();
  }

  Future<void> putBookFingerprint({
    required String origin,
    required String bookUrl,
    required String fingerprintJson,
    required int sampleChapterCount,
    required String? sampleHash,
    required DateTime updatedAt,
  }) {
    return into(bookFingerprints).insertOnConflictUpdate(
      BookFingerprintsCompanion.insert(
        origin: origin,
        bookUrl: bookUrl,
        fingerprintJson: fingerprintJson,
        sampleChapterCount: Value(sampleChapterCount),
        sampleHash: Value(sampleHash),
        updatedAt: updatedAt.millisecondsSinceEpoch,
      ),
    );
  }

  ChapterQualityRecord _mapQuality(ChapterQualityRow row) {
    return ChapterQualityRecord(
      origin: row.origin,
      bookUrl: row.bookUrl,
      chapterIndex: row.chapterIndex,
      chapterUrl: row.chapterUrl,
      contentHash: row.contentHash,
      kind: _kind(row.kind),
      confidence: _confidence(row.confidence),
      flags: _flags(row.flagsJson),
      reasons: _stringList(row.reasonsJson),
      metrics: ContentQualityMetrics.fromJson(_mapJson(row.metricsJson)),
      simhash: row.simhash,
      repaired: row.repaired,
      displayedSourceOrigin: row.displayedSourceOrigin,
      displayedSourceName: row.displayedSourceName,
      displayedChapterUrl: row.displayedChapterUrl,
      displayedChapterIndex: row.displayedChapterIndex,
      originalContentHash: row.originalContentHash,
      originalSourceOrigin: row.originalSourceOrigin,
      originalSourceName: row.originalSourceName,
      detectedAt: row.detectedAt,
      updatedAt: row.updatedAt,
    );
  }

  ChapterContentVersion _mapVersion(ChapterContentVersionRow row) {
    return ChapterContentVersion(
      id: row.id,
      origin: row.origin,
      bookUrl: row.bookUrl,
      chapterIndex: row.chapterIndex,
      chapterUrl: row.chapterUrl,
      role: row.role,
      content: row.content,
      contentHash: row.contentHash,
      sourceOrigin: row.sourceOrigin,
      sourceName: row.sourceName,
      sourceChapterUrl: row.sourceChapterUrl,
      metadata: _mapJson(row.metadataJson),
      createdAt: row.createdAt,
    );
  }

  static ContentQualityKind _kind(String value) {
    for (final kind in ContentQualityKind.values) {
      if (kind.name == value) return kind;
    }
    return ContentQualityKind.clean;
  }

  static ContentQualityConfidence _confidence(String value) {
    for (final confidence in ContentQualityConfidence.values) {
      if (confidence.name == value) return confidence;
    }
    return ContentQualityConfidence.none;
  }

  static Set<ContentQualityFlag> _flags(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is List) {
        return {
          for (final item in decoded)
            for (final flag in ContentQualityFlag.values)
              if (flag.name == item.toString()) flag,
        };
      }
    } catch (_) {}
    return const <ContentQualityFlag>{};
  }

  static List<String> _stringList(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is List) {
        return decoded.map((item) => item.toString()).toList(growable: false);
      }
    } catch (_) {}
    return const <String>[];
  }

  static Map<String, dynamic> _mapJson(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is Map) {
        return decoded.map((key, value) => MapEntry(key.toString(), value));
      }
    } catch (_) {}
    return const <String, dynamic>{};
  }
}
