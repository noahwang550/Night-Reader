// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recommendation_dao.dart';

// ignore_for_file: type=lint
mixin _$RecommendationDaoMixin on DatabaseAccessor<AppDatabase> {
  $ReadingStatusesTable get readingStatuses => attachedDatabase.readingStatuses;
  $RecommendationFeedbackTable get recommendationFeedback =>
      attachedDatabase.recommendationFeedback;
  $RecommendationRunsTable get recommendationRuns =>
      attachedDatabase.recommendationRuns;
  $RecommendationItemsTable get recommendationItems =>
      attachedDatabase.recommendationItems;
  RecommendationDaoManager get managers => RecommendationDaoManager(this);
}

class RecommendationDaoManager {
  final _$RecommendationDaoMixin _db;
  RecommendationDaoManager(this._db);
  $$ReadingStatusesTableTableManager get readingStatuses =>
      $$ReadingStatusesTableTableManager(
        _db.attachedDatabase,
        _db.readingStatuses,
      );
  $$RecommendationFeedbackTableTableManager get recommendationFeedback =>
      $$RecommendationFeedbackTableTableManager(
        _db.attachedDatabase,
        _db.recommendationFeedback,
      );
  $$RecommendationRunsTableTableManager get recommendationRuns =>
      $$RecommendationRunsTableTableManager(
        _db.attachedDatabase,
        _db.recommendationRuns,
      );
  $$RecommendationItemsTableTableManager get recommendationItems =>
      $$RecommendationItemsTableTableManager(
        _db.attachedDatabase,
        _db.recommendationItems,
      );
}
