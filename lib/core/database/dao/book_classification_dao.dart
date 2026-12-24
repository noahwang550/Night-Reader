import 'dart:convert';

import 'package:drift/drift.dart';

import '../../models/book/book_classification.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'book_classification_dao.g.dart';

@DriftAccessor(tables: [BookClassifications])
class BookClassificationDao extends DatabaseAccessor<AppDatabase>
    with _$BookClassificationDaoMixin {
  BookClassificationDao(super.db);

  Future<List<BookClassification>> getAll() async {
    final rows = await select(bookClassifications).get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<BookClassification?> getByKey(String bookKey) async {
    final row = await (select(
      bookClassifications,
    )..where((t) => t.bookKey.equals(bookKey))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<void> upsert(BookClassification classification) {
    return into(bookClassifications).insertOnConflictUpdate(
      BookClassificationsCompanion(
        bookKey: Value(classification.bookKey),
        categoryId: Value(classification.categoryId),
        tagsJson: Value(jsonEncode(classification.tags)),
        source: Value(classification.source.wireValue),
        confidence: Value(classification.confidence),
        locked: Value(classification.locked),
        taxonomyVersion: Value(classification.taxonomyVersion),
        updatedAt: Value(classification.updatedAt),
      ),
    );
  }

  Future<void> upsertAll(Iterable<BookClassification> classifications) async {
    if (classifications.isEmpty) return;
    await batch((batch) {
      batch.insertAllOnConflictUpdate(bookClassifications, [
        for (final classification in classifications)
          BookClassificationsCompanion(
            bookKey: Value(classification.bookKey),
            categoryId: Value(classification.categoryId),
            tagsJson: Value(jsonEncode(classification.tags)),
            source: Value(classification.source.wireValue),
            confidence: Value(classification.confidence),
            locked: Value(classification.locked),
            taxonomyVersion: Value(classification.taxonomyVersion),
            updatedAt: Value(classification.updatedAt),
          ),
      ]);
    });
  }

  Future<void> deleteByKey(String bookKey) {
    return (delete(
      bookClassifications,
    )..where((t) => t.bookKey.equals(bookKey))).go();
  }

  static BookClassification _fromRow(BookClassificationRow row) {
    List<String> tags = const [];
    try {
      final decoded = jsonDecode(row.tagsJson);
      if (decoded is List) {
        tags = decoded
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList(growable: false);
      }
    } on FormatException {
      tags = const [];
    }
    return BookClassification(
      bookKey: row.bookKey,
      categoryId: row.categoryId,
      tags: tags,
      source: ClassificationSource.parse(row.source),
      confidence: row.confidence,
      locked: row.locked,
      taxonomyVersion: row.taxonomyVersion,
      updatedAt: row.updatedAt,
    );
  }
}
