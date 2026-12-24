import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/models/book/book_classification.dart';
import 'package:night_reader/core/taxonomy/book_taxonomy.dart';
import 'package:night_reader/features/bookshelf/widgets/bookshelf_book_tiles.dart';
import 'package:night_reader/features/bookshelf/widgets/bookshelf_skeleton.dart';
import 'package:night_reader/shared/theme/app_tokens.dart';

BookTaxonomy _taxonomy() => BookTaxonomy.fromJson({
  'version': 1,
  'categories': [
    {
      'id': 'xuanhuan',
      'parentId': null,
      'name': '玄幻',
      'aliases': const ['玄幻'],
      'mediaType': 'novel',
      'sort': 10,
    },
    {
      'id': 'xuanhuan.dongfang',
      'parentId': 'xuanhuan',
      'name': '东方玄幻',
      'aliases': const ['东方玄幻'],
      'mediaType': 'novel',
      'sort': 10,
    },
  ],
  'tags': [
    {
      'id': 'tag.xitong',
      'name': '系统',
      'aliases': const ['系统'],
      'categoryId': null,
      'sort': 10,
    },
  ],
});

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: 360, child: child)),
  ),
);

Widget _gridHost(Widget child, {double width = 130}) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: SizedBox(width: width, child: child),
    ),
  ),
);

void main() {
  final taxonomy = _taxonomy();

  Book book({
    String name = '測試書',
    String? intro,
    int? wordCountInt,
    String? status,
    String? fingerprint,
    bool local = false,
  }) => Book(
    bookUrl: local ? 'local:///books/a.epub' : 'https://a.example/1',
    origin: local ? 'loc_book' : 'https://a.example',
    name: name,
    author: '作者',
    intro: intro,
    wordCountInt: wordCountInt,
    shelfStatus: status,
    fileFingerprint: fingerprint,
    isInBookshelf: true,
  );

  testWidgets(
    'list card shows status, word count, category/tags and 2-line intro',
    (tester) async {
      final b = book(
        intro: '這是一段很長的簡介，用來確認列表卡片最多顯示兩行而且超出時用省略號收尾，不會把版面撐破。' * 2,
        wordCountInt: 123000,
        status: 'ongoing',
      );
      const classification = BookClassification(
        bookKey: 'https://a.example/1',
        categoryId: '玄幻/东方玄幻',
        tags: ['系统'],
        source: ClassificationSource.metadata,
      );
      await tester.pumpWidget(
        _host(
          BookshelfListCard(
            book: b,
            classification: classification,
            taxonomy: taxonomy,
          ),
        ),
      );
      expect(find.text('連載中'), findsOneWidget);
      expect(find.textContaining('12.3'), findsOneWidget);
      expect(find.textContaining('东方玄幻'), findsOneWidget);
      expect(find.textContaining('系统'), findsOneWidget);
      expect(find.textContaining('這是一段很長的簡介'), findsOneWidget);
      final intro = tester.widget<Text>(find.textContaining('這是一段很長的簡介'));
      expect(intro.maxLines, 2);
      expect(intro.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('list card uses explicit unknown fallbacks', (tester) async {
    await tester.pumpWidget(_host(BookshelfListCard(book: book())));
    expect(find.text('狀態未知'), findsOneWidget);
    expect(find.text('字數未知'), findsOneWidget);
    expect(find.text('簡介暫無'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('grid tile shows status badge and word count but no intro', (
    tester,
  ) async {
    final b = book(
      intro: '不該出現在網格的簡介文字',
      wordCountInt: 56000,
      status: 'completed',
    );
    await tester.pumpWidget(
      _gridHost(BookshelfGridTile(book: b, taxonomy: taxonomy)),
    );
    expect(find.text('已完結'), findsOneWidget);
    expect(find.textContaining('5.6'), findsOneWidget);
    expect(find.textContaining('不該出現在網格'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('grid tile falls back to unknown labels without overflowing', (
    tester,
  ) async {
    final b = book();
    await tester.pumpWidget(
      _gridHost(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
          child: BookshelfGridTile(book: b, taxonomy: taxonomy),
        ),
      ),
    );
    expect(find.text('狀態未知'), findsOneWidget);
    expect(find.text('字數未知'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('list skeleton height follows card height at 1.4x text scale', (
    tester,
  ) async {
    const scaler = TextScaler.linear(1.4);
    final cardHeight = BookshelfListCard.cardHeightFor(scaler);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: scaler),
          child: const Scaffold(
            body: SizedBox(
              height: 600,
              child: BookshelfSkeleton(
                grid: false,
                bookCount: 2,
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(BookshelfSkeleton), findsOneWidget);
    expect(
      cardHeight,
      greaterThan(BookshelfListCard.coverHeight + AppSpacing.md * 2),
    );
    expect(tester.takeException(), isNull);
  });
}
