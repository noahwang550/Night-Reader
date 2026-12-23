import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/recommendation/reading_status.dart';
import 'package:night_reader/core/models/recommendation/recommendation_models.dart';
import 'package:night_reader/core/models/recommendation/taste_profile.dart';
import 'package:night_reader/core/models/reading/highlight.dart';
import 'package:night_reader/core/models/reading/read_record.dart';
import 'package:night_reader/core/models/source/book_source_logic.dart';
import 'package:night_reader/core/recommendation/taste_profile_builder.dart';

const _builder = TasteProfileBuilder();
final _now = DateTime(2026, 12, 23, 12);
int _ms(DateTime time) => time.millisecondsSinceEpoch;

Book _book({
  required String name,
  String author = '',
  String? kind,
  String? customTag,
  String? intro,
  int chapterIndex = 0,
  int totalChapterNum = 0,
  int durChapterTime = 0,
}) => Book(
  bookUrl: 'https://example.test/${Uri.encodeComponent(name)}',
  origin: 'https://source.test',
  name: name,
  author: author,
  kind: kind,
  customTag: customTag,
  intro: intro,
  type: BookSourceKind.novel.bookType,
  chapterIndex: chapterIndex,
  totalChapterNum: totalChapterNum,
  durChapterTime: durChapterTime,
  isInBookshelf: true,
);

ReadRecord _read(
  String recordName, {
  required int seconds,
  required DateTime lastRead,
}) => ReadRecord(
  id: 1,
  deviceId: 'device',
  bookName: recordName,
  readTime: seconds,
  lastRead: _ms(lastRead),
);

TasteProfile _build({
  List<Book> books = const [],
  List<ReadRecord> readRecords = const [],
  List<ReadingStatusRecord> statuses = const [],
  List<RecommendationFeedbackRecord> feedback = const [],
  List<Highlight> highlights = const [],
  List<String> bootstrapCategories = const [],
  List<String> bootstrapAuthors = const [],
}) => _builder.build(
  TasteBuildInput(
    books: books,
    readRecords: readRecords,
    statuses: statuses,
    feedback: feedback,
    highlights: highlights,
    bootstrapCategories: bootstrapCategories,
    bootstrapAuthors: bootstrapAuthors,
  ),
  now: _now,
);

TasteTerm? _term(TasteProfile profile, TasteTermKind kind, String text) {
  for (final term in profile.terms) {
    if (term.kind == kind && term.display.contains(text)) return term;
  }
  return null;
}

void main() {
  test(
    'finished 1.0 > high progress > ongoing > started <10%, dropped negative',
    () {
      final finished = _book(name: '完本书', author: '作者甲', kind: '奇幻');
      final high = _book(
        name: '快完本',
        author: '作者乙',
        kind: '仙侠',
        chapterIndex: 9,
        totalChapterNum: 10,
      );
      final ongoing = _book(
        name: '连载中',
        author: '作者丙',
        kind: '言情',
        chapterIndex: 5,
        totalChapterNum: 10,
      );
      final started = _book(
        name: '刚开头',
        author: '作者丁',
        kind: '科幻',
        chapterIndex: 0,
        totalChapterNum: 20,
      );
      final dropped = _book(name: '弃书', author: '作者戊', kind: '都市');
      final profile = _build(
        books: [finished, high, ongoing, started, dropped],
        readRecords: [
          _read('完本书', seconds: 3600, lastRead: _now),
          _read('快完本', seconds: 3600, lastRead: _now),
          _read('连载中', seconds: 3600, lastRead: _now),
          _read('刚开头', seconds: 3600, lastRead: _now),
          _read('弃书', seconds: 3600, lastRead: _now),
        ],
        statuses: [
          ReadingStatusRecord(
            recordName: '完本书',
            status: BookReadingStatus.finished,
            updatedAt: _ms(_now),
          ),
          ReadingStatusRecord(
            recordName: '弃书',
            status: BookReadingStatus.dropped,
            updatedAt: _ms(_now),
          ),
        ],
      );

      final a = _term(profile, TasteTermKind.author, '作者甲')!;
      final b = _term(profile, TasteTermKind.author, '作者乙')!;
      final c = _term(profile, TasteTermKind.author, '作者丙')!;
      final d = _term(profile, TasteTermKind.author, '作者丁')!;
      final e = _term(profile, TasteTermKind.author, '作者戊')!;
      expect(a.weight, greaterThan(b.weight));
      expect(b.weight, greaterThan(c.weight));
      expect(c.weight, greaterThan(d.weight));
      expect(e.weight, lessThan(0));
      expect(profile.finishedCount, 1);
      expect(profile.droppedCount, 1);
      expect(profile.readBookCount, 5);
    },
  );

  test('author outweighs broad category and common categories lose IDF', () {
    final a = _book(name: '甲书', author: '独特作者', kind: '奇幻');
    final b = _book(name: '乙书', author: '作者二', kind: '奇幻');
    final c = _book(name: '丙书', author: '作者三', kind: '奇幻');
    final profile = _build(
      books: [a, b, c],
      readRecords: [
        _read('甲书', seconds: 7200, lastRead: _now),
        _read('乙书', seconds: 7200, lastRead: _now),
        _read('丙书', seconds: 7200, lastRead: _now),
      ],
      statuses: [
        for (final name in const ['甲书', '乙书', '丙书'])
          ReadingStatusRecord(
            recordName: name,
            status: BookReadingStatus.finished,
            updatedAt: _ms(_now),
          ),
      ],
    );
    final author = _term(profile, TasteTermKind.author, '独特作者')!;
    final category = _term(profile, TasteTermKind.category, '奇幻')!;
    expect(author.positiveWeight, greaterThan(category.positiveWeight));
    final rareProfile = _build(
      books: [
        _book(name: '甲书', author: '独特作者', kind: '奇幻'),
        _book(name: '乙书', author: '作者二', kind: '奇幻'),
      ],
      readRecords: [
        _read('甲书', seconds: 7200, lastRead: _now),
        _read('乙书', seconds: 7200, lastRead: _now),
      ],
      statuses: [
        for (final name in const ['甲书', '乙书'])
          ReadingStatusRecord(
            recordName: name,
            status: BookReadingStatus.finished,
            updatedAt: _ms(_now),
          ),
      ],
    );
    final rare = _term(rareProfile, TasteTermKind.category, '奇幻')!;
    // 同一本書分到的題材權重變小（常見題材被 IDF 壓低）。
    expect(
      category.positiveWeight / category.bookCount,
      lessThan(rare.positiveWeight / rare.bookCount),
    );
  });

  test(
    'reading time confidence saturates and recency decay lowers old books',
    () {
      final long = _book(name: '长读', author: '共同作者', kind: '奇幻');
      final short = _book(name: '短读', author: '共同作者', kind: '武侠');
      final recent = _build(
        books: [long, short],
        readRecords: [
          _read('长读', seconds: 100 * 3600, lastRead: _now),
          _read('短读', seconds: 3600, lastRead: _now),
        ],
        statuses: [
          ReadingStatusRecord(
            recordName: '长读',
            status: BookReadingStatus.finished,
            updatedAt: _ms(_now),
          ),
          ReadingStatusRecord(
            recordName: '短读',
            status: BookReadingStatus.finished,
            updatedAt: _ms(_now),
          ),
        ],
      );
      final recentAuthor = _term(recent, TasteTermKind.author, '共同作者')!;
      final shortOnly = _build(
        books: [short],
        readRecords: [_read('短读', seconds: 3600, lastRead: _now)],
        statuses: [
          ReadingStatusRecord(
            recordName: '短读',
            status: BookReadingStatus.finished,
            updatedAt: _ms(_now),
          ),
        ],
      );
      final shortAuthor = _term(shortOnly, TasteTermKind.author, '共同作者')!;
      // 100 小時不該是 1 小時的 100 倍。
      expect(
        recentAuthor.positiveWeight,
        lessThan(shortAuthor.positiveWeight * 5),
      );

      final oldBook = _book(name: '旧书', author: '旧作者', kind: '历史');
      final oldRead = _read(
        '旧书',
        seconds: 3600,
        lastRead: _now.subtract(const Duration(days: 300)),
      );
      final oldStatus = ReadingStatusRecord(
        recordName: '旧书',
        status: BookReadingStatus.finished,
        updatedAt: _ms(_now.subtract(const Duration(days: 300))),
      );
      final newBook = _book(name: '新书', author: '新作者', kind: '历史');
      final newRead = _read('新书', seconds: 3600, lastRead: _now);
      final newStatus = ReadingStatusRecord(
        recordName: '新书',
        status: BookReadingStatus.finished,
        updatedAt: _ms(_now),
      );
      final decayed = _build(
        books: [oldBook, newBook],
        readRecords: [oldRead, newRead],
        statuses: [oldStatus, newStatus],
      );
      final oldTerm = _term(decayed, TasteTermKind.author, '旧作者')!;
      final newTerm = _term(decayed, TasteTermKind.author, '新作者')!;
      expect(oldTerm.positiveWeight, lessThan(newTerm.positiveWeight * 0.6));
    },
  );

  test('not interested is negative -1.0 and stronger than dropped', () {
    final book = _book(name: '书甲', author: '作者甲', kind: '都市');
    final dropped = _build(
      books: [book],
      readRecords: [_read('书甲', seconds: 3600, lastRead: _now)],
      statuses: [
        ReadingStatusRecord(
          recordName: '书甲',
          status: BookReadingStatus.dropped,
          updatedAt: _ms(_now),
        ),
      ],
    );
    final notInterested = _build(
      books: [book],
      readRecords: [_read('书甲', seconds: 3600, lastRead: _now)],
      feedback: [
        RecommendationFeedbackRecord(
          recordName: '书甲',
          bookName: '书甲',
          author: '作者甲',
          kind: '都市',
          action: RecommendationFeedbackAction.notInterested,
          createdAt: _ms(_now),
        ),
      ],
    );
    final droppedWeight = _term(dropped, TasteTermKind.author, '作者甲')!.weight;
    final dislikeWeight = _term(
      notInterested,
      TasteTermKind.author,
      '作者甲',
    )!.weight;
    expect(droppedWeight, lessThan(0));
    expect(dislikeWeight, lessThan(droppedWeight));
  });

  test('record-only history and highlights still feed the profile', () {
    final book = _book(
      name: '深渊回响',
      author: '无名',
      kind: '奇幻',
      intro: '克苏鲁、旧日支配者与克苏鲁的呼唤。',
    );
    final profile = _build(
      books: [book],
      readRecords: [
        _read('深渊回响', seconds: 3600, lastRead: _now),
        _read('孤本书', seconds: 7200, lastRead: _now),
      ],
      highlights: [
        Highlight(
          id: 1,
          bookName: '深渊回响',
          chapterIndex: 1,
          quote: '克苏鲁在深海沉睡，克苏鲁的梦笼罩世界。',
        ),
      ],
    );
    expect(profile.readBookCount, greaterThanOrEqualTo(2));
    final keyword = _term(profile, TasteTermKind.keyword, '克苏鲁');
    expect(keyword, isNotNull);
    expect(keyword!.weight, greaterThan(0));
    final recordOnly = _term(profile, TasteTermKind.keyword, '孤本');
    expect(recordOnly, isNotNull);
    expect(recordOnly!.weight, greaterThan(0));
  });

  test('bootstrap categories and authors produce seeds on a cold start', () {
    final profile = _build(
      bootstrapCategories: ['科幻'],
      bootstrapAuthors: ['刘慈欣'],
    );
    expect(profile.readBookCount, 0);
    final seeds = profile.seeds();
    expect(seeds.map((seed) => seed.query), containsAll(['科幻', '刘慈欣']));
    expect(profile.seeds(), isNotEmpty);
    expect(profile.hash, isNotEmpty);
  });

  test('profile hash is deterministic and changes with feedback', () {
    final book = _book(name: '书甲', author: '作者甲', kind: '奇幻');
    final read = _read('书甲', seconds: 3600, lastRead: _now);
    final base = _build(books: [book], readRecords: [read]);
    final again = _build(books: [book], readRecords: [read]);
    expect(base.hash, again.hash);
    final liked = _build(
      books: [book],
      readRecords: [read],
      feedback: [
        RecommendationFeedbackRecord(
          recordName: '书甲',
          bookName: '书甲',
          author: '作者甲',
          kind: '奇幻',
          action: RecommendationFeedbackAction.like,
          createdAt: _ms(_now),
        ),
      ],
    );
    expect(liked.hash, isNot(base.hash));
  });
}
