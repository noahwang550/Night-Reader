import 'dart:convert';

import 'package:drift/drift.dart';

import '../../models/recommendation/reading_status.dart';
import '../../models/recommendation/recommendation_models.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'recommendation_dao.g.dart';

/// 閱讀記憶與推薦需要的資料存取：明確閱讀狀態、推薦回饋、快取的推薦結果。
@DriftAccessor(
  tables: [
    ReadingStatuses,
    RecommendationFeedback,
    RecommendationRuns,
    RecommendationItems,
  ],
)
class RecommendationDao extends DatabaseAccessor<AppDatabase>
    with _$RecommendationDaoMixin {
  RecommendationDao(super.db);

  // ───────────── 閱讀狀態 ─────────────

  Future<ReadingStatusRecord?> getStatus(String recordName) async {
    final row = await (select(
      readingStatuses,
    )..where((t) => t.recordName.equals(recordName))).getSingleOrNull();
    return row == null ? null : _statusOf(row);
  }

  Future<List<ReadingStatusRecord>> getAllStatuses() async {
    final rows = await select(readingStatuses).get();
    return [for (final row in rows) _statusOf(row)];
  }

  Future<void> setStatus({
    required String recordName,
    String? bookUrl,
    required BookReadingStatus status,
    DateTime? now,
  }) async {
    final existing = await (select(
      readingStatuses,
    )..where((t) => t.recordName.equals(recordName))).getSingleOrNull();
    final time = (now ?? DateTime.now()).millisecondsSinceEpoch;
    await into(readingStatuses).insertOnConflictUpdate(
      ReadingStatusesCompanion.insert(
        recordName: recordName,
        bookUrl: Value(bookUrl ?? existing?.bookUrl),
        status: Value(status),
        updatedAt: time,
        lastChapterPromptedAt: Value(existing?.lastChapterPromptedAt),
      ),
    );
  }

  /// 記下已經在最後一章問過「讀完了嗎？」；之後同一本不再問。
  Future<void> markChapterPrompted({
    required String recordName,
    String? bookUrl,
    DateTime? now,
  }) async {
    final existing = await (select(
      readingStatuses,
    )..where((t) => t.recordName.equals(recordName))).getSingleOrNull();
    final time = (now ?? DateTime.now()).millisecondsSinceEpoch;
    await into(readingStatuses).insertOnConflictUpdate(
      ReadingStatusesCompanion.insert(
        recordName: recordName,
        bookUrl: Value(bookUrl ?? existing?.bookUrl),
        status: Value(existing?.status),
        updatedAt: existing?.updatedAt ?? time,
        lastChapterPromptedAt: Value(time),
      ),
    );
  }

  Future<void> renameRecord({required String from, required String to}) async {
    if (from == to) return;
    await transaction(() async {
      final existingTarget = await (select(
        readingStatuses,
      )..where((t) => t.recordName.equals(to))).getSingleOrNull();
      if (existingTarget != null) {
        await (delete(
          readingStatuses,
        )..where((t) => t.recordName.equals(from))).go();
      } else {
        await (update(readingStatuses)..where((t) => t.recordName.equals(from)))
            .write(ReadingStatusesCompanion(recordName: Value(to)));
      }
      await (delete(
        recommendationFeedback,
      )..where((t) => t.recordName.equals(to))).go();
      await (update(recommendationFeedback)
            ..where((t) => t.recordName.equals(from)))
          .write(RecommendationFeedbackCompanion(recordName: Value(to)));
    });
  }

  // ───────────── 推薦回饋 ─────────────

  Future<List<RecommendationFeedbackRecord>> getAllFeedback() async {
    final rows = await select(recommendationFeedback).get();
    return [for (final row in rows) _feedbackOf(row)];
  }

  Future<void> setFeedback({
    required String recordName,
    String? bookUrl,
    required String bookName,
    String? author,
    String? kind,
    required RecommendationFeedbackAction action,
    DateTime? now,
  }) async {
    final time = (now ?? DateTime.now()).millisecondsSinceEpoch;
    await transaction(() async {
      final opposite = switch (action) {
        RecommendationFeedbackAction.like =>
          RecommendationFeedbackAction.notInterested,
        RecommendationFeedbackAction.notInterested =>
          RecommendationFeedbackAction.like,
        RecommendationFeedbackAction.addedToShelf => null,
      };
      if (opposite != null) {
        await (delete(recommendationFeedback)..where(
              (t) =>
                  t.recordName.equals(recordName) &
                  t.action.equalsValue(opposite),
            ))
            .go();
      }
      await into(recommendationFeedback).insertOnConflictUpdate(
        RecommendationFeedbackCompanion.insert(
          recordName: recordName,
          bookUrl: Value(bookUrl),
          bookName: bookName,
          author: Value(author),
          kind: Value(kind),
          action: action,
          createdAt: time,
        ),
      );
    });
  }

  Future<void> removeFeedback(
    String recordName,
    RecommendationFeedbackAction action,
  ) {
    return (delete(recommendationFeedback)..where(
          (t) => t.recordName.equals(recordName) & t.action.equalsValue(action),
        ))
        .go();
  }

  // ───────────── 推薦快取 ─────────────

  Future<RecommendationCache?> loadLatestRun() async {
    final run =
        await (select(recommendationRuns)
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    if (run == null) return null;
    final itemRows =
        await (select(recommendationItems)
              ..where((t) => t.runId.equals(run.id))
              ..orderBy([(t) => OrderingTerm.asc(t.rank)]))
            .get();
    return RecommendationCache(
      run: _runOf(run),
      items: [for (final row in itemRows) _itemOf(row)],
    );
  }

  Future<void> saveRun({
    required String id,
    required DateTime createdAt,
    required DateTime expiresAt,
    required String profileHash,
    required String profileJson,
    required String seedsJson,
    required bool aiRerankEnabled,
    String? aiModel,
    String? aiError,
    required List<RecommendationItemDraft> items,
  }) async {
    final expires = expiresAt.millisecondsSinceEpoch;
    await transaction(() async {
      await delete(recommendationItems).go();
      await delete(recommendationRuns).go();
      await into(recommendationRuns).insert(
        RecommendationRunsCompanion.insert(
          id: id,
          createdAt: createdAt.millisecondsSinceEpoch,
          expiresAt: expires,
          profileHash: profileHash,
          profileJson: profileJson,
          seedsJson: Value(seedsJson),
          aiRerankEnabled: Value(aiRerankEnabled),
          aiModel: Value(aiModel),
          aiError: Value(aiError),
        ),
      );
      if (items.isEmpty) return;
      await batch((batch) {
        batch.insertAll(recommendationItems, [
          for (final item in items)
            RecommendationItemsCompanion.insert(
              runId: id,
              bookKey: item.bookKey,
              title: item.title,
              author: Value(item.author),
              kind: Value(item.kind),
              bookType: Value(item.bookType),
              coverUrl: Value(item.coverUrl),
              intro: Value(item.intro),
              wordCount: Value(item.wordCount),
              bookUrl: item.bookUrl,
              origin: item.origin,
              originName: Value(item.originName),
              originsJson: Value(
                jsonEncode([for (final o in item.origins) o.toJson()]),
              ),
              score: item.score,
              reason: item.reason,
              signalsJson: jsonEncode([
                for (final s in item.signals) s.toJson(),
              ]),
              provenance: item.provenance,
              rank: item.rank,
              expiresAt: expires,
            ),
        ]);
      });
    });
  }

  Future<void> clearCache() async {
    await transaction(() async {
      await delete(recommendationItems).go();
      await delete(recommendationRuns).go();
    });
  }

  ReadingStatusRecord _statusOf(ReadingStatusRow row) => ReadingStatusRecord(
    recordName: row.recordName,
    bookUrl: row.bookUrl,
    status: row.status,
    updatedAt: row.updatedAt,
    lastChapterPromptedAt: row.lastChapterPromptedAt,
  );

  RecommendationFeedbackRecord _feedbackOf(RecommendationFeedbackRow row) =>
      RecommendationFeedbackRecord(
        recordName: row.recordName,
        bookUrl: row.bookUrl,
        bookName: row.bookName,
        author: row.author,
        kind: row.kind,
        action: row.action,
        createdAt: row.createdAt,
      );

  RecommendationRun _runOf(RecommendationRunRow row) => RecommendationRun(
    id: row.id,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
    expiresAt: DateTime.fromMillisecondsSinceEpoch(row.expiresAt),
    profileHash: row.profileHash,
    profileJson: row.profileJson,
    seedsJson: row.seedsJson,
    aiRerankEnabled: row.aiRerankEnabled,
    aiModel: row.aiModel,
    aiError: row.aiError,
  );

  RecommendationItem _itemOf(RecommendationItemRow row) => RecommendationItem(
    bookKey: row.bookKey,
    title: row.title,
    author: row.author,
    kind: row.kind,
    bookType: row.bookType,
    coverUrl: row.coverUrl,
    intro: row.intro,
    wordCount: row.wordCount,
    bookUrl: row.bookUrl,
    origin: row.origin,
    originName: row.originName,
    origins: _originsOf(row.originsJson),
    score: row.score,
    reason: row.reason,
    signals: _signalsOf(row.signalsJson),
    provenance: row.provenance,
    rank: row.rank,
  );

  static List<RecommendationOrigin> _originsOf(String raw) {
    try {
      final value = jsonDecode(raw);
      if (value is! List) return const [];
      return [
        for (final item in value)
          if (item is Map)
            RecommendationOrigin.fromJson(Map<String, dynamic>.from(item)),
      ];
    } catch (_) {
      return const [];
    }
  }

  static List<RecommendationSignal> _signalsOf(String raw) {
    try {
      final value = jsonDecode(raw);
      if (value is! List) return const [];
      return [
        for (final item in value)
          if (item is Map)
            RecommendationSignal.fromJson(Map<String, dynamic>.from(item)),
      ];
    } catch (_) {
      return const [];
    }
  }
}
