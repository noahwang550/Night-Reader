import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/content_quality/content_quality.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/chapter_dao.dart';
import 'package:night_reader/core/database/dao/reader_chapter_content_dao.dart';
import 'package:night_reader/core/engine/web_book/content_fetch_snapshot.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_chapter.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source.dart';
import 'package:night_reader/core/source/book_source_service.dart';
import 'package:night_reader/features/reader/chapter/reader_chapter_repository.dart';

import '../../../core/content_quality/content_quality_fixtures.dart';

class _Sites extends BookSourceService {
  _Sites({required this.currentContent, required this.alternativeContent});

  final String currentContent;
  final String alternativeContent;

  @override
  Future<List<SearchBook>> searchBooks(
    BookSource source,
    String key, {
    int page = 1,
    bool Function(String name, String author)? filter,
    bool Function(int size)? shouldBreak,
    CancelToken? cancelToken,
  }) async {
    if (source.bookSourceUrl == 'https://good.example') {
      return [
        SearchBook(
          bookUrl: 'https://good.example/book/1',
          name: '文豪1879：独行法兰西',
          author: '青山',
          origin: source.bookSourceUrl,
          originName: source.bookSourceName,
          type: 0,
        ),
      ];
    }
    return const [];
  }

  @override
  Future<Book> getBookInfo(
    BookSource source,
    Book book, {
    CancelToken? cancelToken,
  }) async => book;

  @override
  Future<List<BookChapter>> getChapterList(
    BookSource source,
    Book book, {
    int? chapterLimit,
    int? pageConcurrency,
    CancelToken? cancelToken,
    bool requireComplete = false,
  }) async => [
    for (var i = 0; i < 10; i++)
      BookChapter(
        url: '${source.bookSourceUrl}/c/$i',
        title: '第${i + 1}章',
        bookUrl: book.bookUrl,
        index: i,
      ),
  ];

  @override
  Future<String> getContent(
    BookSource source,
    Book book,
    BookChapter chapter, {
    String? nextChapterUrl,
    int? pageConcurrency,
    CancelToken? cancelToken,
  }) async => source.bookSourceUrl == 'https://bad.example'
      ? currentContent
      : alternativeContent;

  @override
  Future<ContentFetchSnapshot> getContentWithSnapshot(
    BookSource source,
    Book book,
    BookChapter chapter, {
    String? nextChapterUrl,
    int? pageConcurrency,
    CancelToken? cancelToken,
  }) async {
    final content = await getContent(
      source,
      book,
      chapter,
      nextChapterUrl: nextChapterUrl,
      pageConcurrency: pageConcurrency,
      cancelToken: cancelToken,
    );
    return ContentFetchSnapshot(
      content: content,
      pages: [
        FetchedRawPage(
          pageUrl: chapter.url,
          body: '<div id="content">$content</div>',
        ),
      ],
    );
  }
}

void main() {
  test('閱讀器載入高信心串書時自動換源，並把品質摘要帶給畫面', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.bookSourceDao.upsertAll([
      BookSource(bookSourceUrl: 'https://bad.example', bookSourceName: '舊書源'),
      BookSource(bookSourceUrl: 'https://good.example', bookSourceName: '好書源'),
    ]);
    final book = Book(
      bookUrl: 'https://bad.example/book/1',
      origin: 'https://bad.example',
      originName: '舊書源',
      name: '文豪1879：独行法兰西',
      author: '青山',
      intro: '1879年的巴黎，年輕作家在法蘭西文壇奮鬥，與雨果、左拉相遇。',
      totalChapterNum: 10,
    );
    final chapters = [
      for (var i = 0; i < 10; i++)
        BookChapter(
          url: 'https://bad.example/ch/$i',
          title: '第${i + 1}章',
          bookUrl: book.bookUrl,
          index: i,
        ),
    ];
    final contentDao = ReaderChapterContentDao(db);
    for (final (index, content) in [(3, goodChapterOne), (4, goodChapterTwo)]) {
      final chapter = chapters[index];
      await contentDao.saveContent(
        contentKey: ReaderChapterContentDao.contentKey(
          origin: book.origin,
          bookUrl: book.bookUrl,
          chapterUrl: chapter.url,
        ),
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapter.url,
        chapterIndex: index,
        content: content,
        updatedAt: 1,
      );
    }
    final repository = ReaderChapterRepository(
      book: book,
      initialChapters: chapters,
      bookDao: BookDao(db),
      chapterDao: ChapterDao(db),
      sourceDao: db.bookSourceDao,
      contentDao: contentDao,
      service: _Sites(
        currentContent: wrongBookChapter,
        alternativeContent: goodChapterTwo,
      ),
    );
    addTearDown(repository.dispose);

    final content = await repository.loadContent(5);
    expect(content.plainText, isNot(contains('江未寒')));
    expect(content.plainText, contains('左拉'));
    expect(content.quality?.kind, ContentQualityKind.wrongBook);
    expect(content.quality?.repaired, isTrue);
    expect(content.quality?.displayedSourceName, '好書源');
    expect(repository.qualityFor(5)?.displayedSourceName, '好書源');

    final stored = await contentDao.getContent(
      contentKey: ReaderChapterContentDao.contentKey(
        origin: book.origin,
        bookUrl: book.bookUrl,
        chapterUrl: chapters[5].url,
      ),
    );
    expect(stored, goodChapterTwo);
    final versions = await db.contentQualityDao.getContentVersions(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(
      versions.where((v) => v.role == 'original').single.content,
      wrongBookChapter,
    );
    final snapshots = await db.contentQualityDao.getRawSnapshots(
      origin: book.origin,
      bookUrl: book.bookUrl,
      chapterIndex: 5,
    );
    expect(snapshots, hasLength(1));
  });
}
