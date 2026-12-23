import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/features/bookshelf/widgets/bookshelf_book_tiles.dart';
import 'package:night_reader/shared/widgets/skeleton/cover_reveal.dart';

void main() {
  final book = Book(
    bookUrl: 'https://a.example/1',
    origin: 'https://a.example',
    name: '書',
    author: '作者',
  );

  Widget host({required CoverReveal reveal, required Widget child}) =>
      MaterialApp(
        home: Scaffold(
          body: CoverRevealScope(
            reveal: reveal,
            child: Center(child: child),
          ),
        ),
      );

  testWidgets('grid封面佔位有大小、不是透明空洞', (tester) async {
    final reveal = CoverReveal(CoverWait.onDevice);
    await tester.pumpWidget(
      host(
        reveal: reveal,
        child: SizedBox(width: 120, child: BookshelfGridTile(book: book)),
      ),
    );

    final placeholder = find.byKey(
      const ValueKey('bookshelf-grid-cover-placeholder'),
    );
    expect(placeholder, findsOneWidget);
    final size = tester.getSize(placeholder);
    expect(size.width, greaterThan(0));
    expect(size.height, greaterThan(0));
  });

  testWidgets('列表封面佔位有大小、不是透明空洞', (tester) async {
    final reveal = CoverReveal(CoverWait.onDevice);
    await tester.pumpWidget(
      host(
        reveal: reveal,
        child: SizedBox(width: 360, child: BookshelfListCard(book: book)),
      ),
    );

    final placeholder = find.byKey(
      const ValueKey('bookshelf-list-cover-placeholder'),
    );
    expect(placeholder, findsOneWidget);
    final size = tester.getSize(placeholder);
    expect(size.width, BookshelfListCard.coverWidth);
    expect(size.height, BookshelfListCard.coverHeight);
  });
}
