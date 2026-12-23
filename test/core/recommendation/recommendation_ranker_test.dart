import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/recommendation/reading_status.dart';
import 'package:night_reader/core/models/recommendation/recommendation_models.dart';
import 'package:night_reader/core/models/recommendation/taste_profile.dart';
import 'package:night_reader/core/models/reading/read_record.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/recommendation/recommendation_ranker.dart';
import 'package:night_reader/core/recommendation/taste_profile_builder.dart';

final _now = DateTime(2026, 12, 23, 12);
int _ms(DateTime time) => time.millisecondsSinceEpoch;

Book _book(
  String name,
  String author, {
  String? kind,
  String? customTag,
  String? intro,
}) => Book(
  bookUrl: 'https://example.test/$name',
  origin: 'https://source.test',
  name: name,
  author: author,
  kind: kind,
  customTag: customTag,
  intro: intro,
  type: BookSourceKind.novel.bookType,
  isInBookshelf: true,
);

SearchBook _candidate(
  String name, {
  String author = '',
  String kind = '奇幻',
  String? intro,
  String origin = 'https://s1.test',
  String? url,
  int respondTime = 500,
  List<({String url, String name})> extraOrigins = const [],
}) {
  final book = SearchBook(
    bookUrl: url ?? '$origin/book/${Uri.encodeComponent(name)}',
    name: name,
    author: author,
    kind: kind,
    intro: intro,
    origin: origin,
    originName: origin == 'https://s1.test' ? '書源一' : '書源二',
    type: BookSourceKind.novel.bookType,
    respondTime: respondTime,
  );
  book.addOrigin(origin, name: origin == 'https://s1.test' ? '書源一' : '書源二');
  for (final extra in extraOrigins) {
    book.addOrigin(extra.url, name: extra.name);
  }
  return book;
}

TasteProfile _profile() {
  final book = _book(
    '诡秘之主',
    '乌贼',
    kind: '奇幻',
    customTag: '克苏鲁',
    intro: '克苏鲁风格的蒸汽朋克奇幻故事，克苏鲁的旧日支配者。',
  );
  return const TasteProfileBuilder().build(
    TasteBuildInput(
      books: [book],
      readRecords: [
        ReadRecord(
          id: 1,
          deviceId: 'd',
          bookName: '诡秘之主',
          readTime: 72000,
          lastRead: 1798000000000,
        ),
      ],
      statuses: [
        ReadingStatusRecord(
          recordName: '诡秘之主',
          status: BookReadingStatus.finished,
          updatedAt: 1798000000000,
        ),
      ],
    ),
    now: _now,
  );
}

void main() {
  final sources = {
    'https://s1.test': BookSource(
      bookSourceUrl: 'https://s1.test',
      bookSourceName: '書源一',
    ),
    'https://s2.test': BookSource(
      bookSourceUrl: 'https://s2.test',
      bookSourceName: '書源二',
    ),
  };

  test(
    'ranks author/category/keyword matches, records reasons and provenance',
    () {
      final profile = _profile();
      final match = _candidate(
        '新奇幻之书',
        author: '乌贼',
        kind: '奇幻',
        intro: '克苏鲁题材',
        extraOrigins: [(url: 'https://s2.test', name: '書源二')],
      );
      final unrelated = _candidate('都市人生', author: '别人', kind: '都市');
      final ranked = const RecommendationRanker().rank(
        profile: profile,
        candidates: [unrelated, match],
        sources: sources,
        exclusions: const RecommendationExclusions(
          titleKeys: {},
          titleAuthorKeys: {},
          urls: {},
          recordNames: {},
        ),
        limit: 5,
      );
      expect(ranked.first.book.name, '新奇幻之书');
      expect(ranked.first.reason, contains('因為你看完了《诡秘之主》'));
      expect(ranked.first.reason, contains('喜歡作者：乌贼'));
      expect(ranked.first.reason, contains('喜歡題材：奇幻'));
      expect(ranked.first.reason, contains('多源可讀（2 個書源）'));
      expect(
        ranked.first.signals.map((s) => s.type),
        containsAll(['author', 'category', 'multiSource']),
      );
      expect(ranked.first.provenance, RecommendationProvenance.local);
      expect(ranked.first.score, greaterThan(ranked[1].score));
    },
  );

  test('excludes shelf, read history, dropped and not-interested books', () {
    final exclusions = RecommendationExclusions.from(
      books: [_book('书架上', '甲', kind: '奇幻')],
      readRecords: [
        ReadRecord(
          id: 1,
          deviceId: 'd',
          bookName: '只剩纪录',
          readTime: 100,
          lastRead: _ms(_now),
        ),
      ],
      statuses: const [],
      feedback: const [
        RecommendationFeedbackRecord(
          recordName: '没兴趣的书',
          bookName: '没兴趣的书',
          author: '乙',
          kind: '奇幻',
          action: RecommendationFeedbackAction.notInterested,
          createdAt: 0,
        ),
      ],
    );
    final profile = _profile();
    final ranked = const RecommendationRanker().rank(
      profile: profile,
      candidates: [
        _candidate('书架上', author: '甲'),
        _candidate('只剩纪录'),
        _candidate('没兴趣的书', author: '乙'),
        _candidate('可以推', author: '丙'),
      ],
      sources: sources,
      exclusions: exclusions,
      limit: 10,
    );
    expect(ranked.map((item) => item.book.name), ['可以推']);
  });

  test('dedupes by normalized title/author and URL, merging origins', () {
    final a = _candidate(
      '诡秘 之主',
      author: '乌贼',
      origin: 'https://s1.test',
      url: 'https://s1.test/book/1',
    );
    final b = _candidate(
      '诡秘之主',
      author: '乌贼',
      origin: 'https://s2.test',
      url: 'https://s2.test/book/2',
    );
    final sameUrl = _candidate(
      '另一个标题',
      author: '另一人',
      origin: 'https://s1.test',
      url: 'https://s1.test/book/1',
    );
    final merged = mergeCandidates([a, b, sameUrl]);
    expect(merged, hasLength(1));
    expect(merged.single.origins, hasLength(2));
  });

  test('diversity cap keeps one author from filling the list', () {
    final profile = _profile();
    final candidates = [
      for (var i = 0; i < 3; i++) _candidate('甲书$i', author: '同一作者'),
      for (var i = 0; i < 3; i++) _candidate('乙书$i', author: '不同作者$i'),
    ];
    final ranked = const RecommendationRanker().rank(
      profile: profile,
      candidates: candidates,
      sources: sources,
      exclusions: const RecommendationExclusions(
        titleKeys: {},
        titleAuthorKeys: {},
        urls: {},
        recordNames: {},
      ),
      limit: 4,
    );
    final sameAuthor = ranked.where((item) => item.book.author == '同一作者');
    expect(sameAuthor.length, lessThanOrEqualTo(2));
    expect(ranked, hasLength(4));
  });

  test('dropped author penalizes candidates', () {
    final profile = const TasteProfileBuilder().build(
      TasteBuildInput(
        books: [
          _book('弃书', '坏作者', kind: '都市'),
          _book('好书', '好作者', kind: '奇幻'),
        ],
        readRecords: [
          ReadRecord(
            id: 1,
            deviceId: 'd',
            bookName: '弃书',
            readTime: 3600,
            lastRead: _ms(_now),
          ),
          ReadRecord(
            id: 2,
            deviceId: 'd',
            bookName: '好书',
            readTime: 3600,
            lastRead: _ms(_now),
          ),
        ],
        statuses: [
          ReadingStatusRecord(
            recordName: '弃书',
            status: BookReadingStatus.dropped,
            updatedAt: _ms(_now),
          ),
          ReadingStatusRecord(
            recordName: '好书',
            status: BookReadingStatus.finished,
            updatedAt: _ms(_now),
          ),
        ],
      ),
      now: _now,
    );
    final ranked = const RecommendationRanker().rank(
      profile: profile,
      candidates: [
        _candidate('坏作者新书', author: '坏作者', kind: '都市'),
        _candidate('好作者新书', author: '好作者', kind: '奇幻'),
      ],
      sources: sources,
      exclusions: const RecommendationExclusions(
        titleKeys: {},
        titleAuthorKeys: {},
        urls: {},
        recordNames: {},
      ),
      limit: 5,
    );
    expect(ranked.first.book.author, '好作者');
  });
}
