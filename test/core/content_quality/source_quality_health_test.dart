import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/source_quality_health.dart';
import 'package:night_reader/core/database/app_database.dart';

SourceQualityStatRow _row({
  required String scopeBookUrl,
  int mismatchCount = 0,
  int verifiedCount = 0,
  String status = 'healthy',
  int? quarantinedUntil,
}) => SourceQualityStatRow(
  sourceOrigin: 'https://source.example',
  scopeBookUrl: scopeBookUrl,
  mismatchCount: mismatchCount,
  verifiedCount: verifiedCount,
  quarantinedUntil: quarantinedUntil,
  status: status,
  updatedAt: 0,
);

void main() {
  final now = DateTime(2026, 12, 28, 12);

  test('沒有統計時不回傳摘要', () {
    expect(
      SourceQualityHealth.fromRows(
        bookUrl: 'https://source.example/b/1',
        rows: const [],
        now: now,
      ),
      isNull,
    );
    expect(
      SourceQualityHealth.fromRows(
        bookUrl: 'https://source.example/b/1',
        rows: [_row(scopeBookUrl: 'https://source.example/b/1')],
        now: now,
      ),
      isNull,
    );
  });

  test('整理本書與整份書源的串書、驗證次數與降級狀態', () {
    final until = now.add(const Duration(hours: 6));
    final health = SourceQualityHealth.fromRows(
      bookUrl: 'https://source.example/b/1',
      rows: [
        _row(
          scopeBookUrl: 'https://source.example/b/1',
          mismatchCount: 2,
          verifiedCount: 3,
          status: 'degraded',
        ),
        _row(
          scopeBookUrl: '',
          mismatchCount: 5,
          verifiedCount: 8,
          status: 'quarantined',
          quarantinedUntil: until.millisecondsSinceEpoch,
        ),
      ],
      now: now,
    )!;
    expect(health.mismatchCount, 2);
    expect(health.verifiedCount, 3);
    expect(health.sourceMismatchCount, 5);
    expect(health.sourceVerifiedCount, 8);
    expect(health.state, SourceQualityState.quarantined);
    expect(health.isQuarantined, isTrue);
    expect(health.quarantinedUntil, until);
    expect(health.shouldShow, isTrue);
  });

  test('隔離過期後降為降級，不再顯示隔離期限', () {
    final past = now.subtract(const Duration(minutes: 1));
    final health = SourceQualityHealth.fromRows(
      bookUrl: 'https://source.example/b/1',
      rows: [
        _row(
          scopeBookUrl: 'https://source.example/b/1',
          mismatchCount: 2,
          status: 'quarantined',
          quarantinedUntil: past.millisecondsSinceEpoch,
        ),
      ],
      now: now,
    )!;
    expect(health.state, SourceQualityState.degraded);
    expect(health.quarantinedUntil, isNull);
  });

  test('只有驗證正常紀錄時仍顯示書源品質', () {
    final health = SourceQualityHealth.fromRows(
      bookUrl: 'https://source.example/b/1',
      rows: [
        _row(scopeBookUrl: 'https://source.example/b/1', verifiedCount: 4),
      ],
      now: now,
    )!;
    expect(health.state, SourceQualityState.healthy);
    expect(health.mismatchCount, 0);
    expect(health.verifiedCount, 4);
    expect(health.shouldShow, isTrue);
  });
}
