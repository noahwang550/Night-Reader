// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book_classification_dao.dart';

// ignore_for_file: type=lint
mixin _$BookClassificationDaoMixin on DatabaseAccessor<AppDatabase> {
  $BookClassificationsTable get bookClassifications =>
      attachedDatabase.bookClassifications;
  BookClassificationDaoManager get managers =>
      BookClassificationDaoManager(this);
}

class BookClassificationDaoManager {
  final _$BookClassificationDaoMixin _db;
  BookClassificationDaoManager(this._db);
  $$BookClassificationsTableTableManager get bookClassifications =>
      $$BookClassificationsTableTableManager(
        _db.attachedDatabase,
        _db.bookClassifications,
      );
}
