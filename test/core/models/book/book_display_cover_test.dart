import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/shared/widgets/book/default_book_cover.dart';

void main() {
  test('本機封面不見時退回自訂封面的遠端網址', () {
    final book = Book(
      bookUrl: 'u',
      origin: 'o',
      name: '書',
      coverUrl: 'https://source.example/cover.jpg',
      customCoverLocalPath: '/no/such/custom.jpg',
      customCoverUrl: 'https://custom.example/cover.jpg',
    );

    expect(book.getDisplayCover(), 'local:///no/such/custom.jpg');
    expect(book.getDisplayCoverFallback(), 'https://custom.example/cover.jpg');
  });

  test('書源封面存在本機而檔不見時退回遠端書源封面', () {
    final book = Book(
      bookUrl: 'u',
      origin: 'o',
      name: '書',
      coverUrl: 'https://source.example/cover.jpg',
      coverLocalPath: '/no/such/cover.jpg',
    );

    expect(book.getDisplayCover(), 'local:///no/such/cover.jpg');
    expect(book.getDisplayCoverFallback(), 'https://source.example/cover.jpg');
  });

  test('只有本機封面而沒有遠端封面時退回 null 畫預設封面', () {
    final book = Book(
      bookUrl: 'u',
      origin: 'o',
      name: '書',
      coverLocalPath: '/no/such/cover.jpg',
      customCoverUrl: 'file:///picked/on/another/phone.jpg',
    );

    expect(book.getDisplayCover(), 'local:///no/such/cover.jpg');
    expect(book.getDisplayCoverFallback(), isNull);
  });

  test('統一封面開著時書架書沒有備用封面，預設關著時有', () {
    final book = Book(
      bookUrl: 'u',
      origin: 'o',
      name: '書',
      coverUrl: 'https://source.example/cover.jpg',
      coverLocalPath: '/no/such/cover.jpg',
    )..isInBookshelf = true;

    UnifiedCovers.enabled.value = true;
    addTearDown(
      () => UnifiedCovers.enabled.value = UnifiedCovers.defaultEnabled,
    );
    expect(UnifiedCovers.coverOf(book), isNull);
    expect(UnifiedCovers.fallbackCoverOf(book), isNull);

    UnifiedCovers.enabled.value = false;
    expect(UnifiedCovers.coverOf(book), 'local:///no/such/cover.jpg');
    expect(
      UnifiedCovers.fallbackCoverOf(book),
      'https://source.example/cover.jpg',
    );
  });
}
