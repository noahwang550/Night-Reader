import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/storage/app_storage_paths.dart';
import 'package:night_reader/core/storage/book_cover_storage_service.dart';

Book _book({String? coverUrl, String? customCoverUrl}) => Book(
  bookUrl: 'https://book.example/1',
  origin: 'https://src.example',
  name: '書名',
  author: '作者',
  coverUrl: coverUrl,
  customCoverUrl: customCoverUrl,
);

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('cover_storage_test_');
    AppStoragePaths.useRoots((
      documents: root.path,
      support: root.path,
      temporary: root.path,
    ));
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  test(
    'downloads through source-aware fetcher and stores local cover',
    () async {
      final seen = <(String, String?)>[];
      final storage = BookCoverStorageService.forTesting(
        fetcher: (url, origin, {book}) async {
          seen.add((url, origin));
          return Uint8List.fromList([1, 2, 3, 4]);
        },
      );
      final book = _book(coverUrl: 'https://cdn.example/cover.jpg');
      await storage.ensureBookCoverStored(book);
      expect(seen, hasLength(1));
      expect(seen.single.$1, 'https://cdn.example/cover.jpg');
      expect(seen.single.$2, 'https://src.example');
      expect(book.coverLocalPath, isNotNull);
      final file = File(book.coverLocalPath!);
      expect(await file.exists(), isTrue);
      expect(await file.readAsBytes(), [1, 2, 3, 4]);
      expect(book.getDisplayCover(), startsWith('local://'));
    },
  );

  test('custom cover takes display priority over source cover', () async {
    final calls = <String>[];
    final storage = BookCoverStorageService.forTesting(
      fetcher: (url, origin, {book}) async {
        calls.add(url);
        return Uint8List.fromList([9]);
      },
    );
    final book = _book(
      coverUrl: 'https://cdn.example/source.jpg',
      customCoverUrl: 'https://cdn.example/custom.jpg',
    );
    await storage.ensureDisplayCoverStored(book);
    expect(calls, ['https://cdn.example/custom.jpg']);
    expect(book.customCoverLocalPath, isNotNull);
    expect(book.coverLocalPath, isNull);
    expect(
      File(book.getDisplayCover()!.replaceFirst('local://', '')).existsSync(),
      isTrue,
    );
  });

  test('failed download leaves local path empty and does not throw', () async {
    final storage = BookCoverStorageService.forTesting(
      fetcher: (url, origin, {book}) async {
        throw StateError('network down');
      },
    );
    final book = _book(coverUrl: 'https://cdn.example/cover.jpg');
    await storage.ensureBookCoverStored(book);
    expect(book.coverLocalPath, isNull);
  });

  group('封面競態與舊圖不覆蓋', () {
    late Book book;
    late String old;
    late File picked;
    final covers = BookCoverStorageService();

    setUp(() async {
      final dir = await AppStoragePaths.temporaryDir();
      final first = File.fromUri(dir.uri.resolve('old.png'));
      await first.writeAsBytes([1]);
      old = first.uri.toString();
      picked = File.fromUri(dir.uri.resolve('new.png'));
      await picked.writeAsBytes([2]);
      book = Book(
        bookUrl: 'https://s.example/1',
        origin: 'https://s.example',
        name: '書',
      );
    });
    test('來源沒變時，書源和自訂封面都會存到手機', () async {
      book.coverUrl = old;
      await covers.ensureDisplayCoverStored(book);
      book.customCoverUrl = picked.uri.toString();
      await covers.ensureDisplayCoverStored(book);

      expect(await File(book.coverLocalPath!).readAsBytes(), [1]);
      expect(await File(book.customCoverLocalPath!).readAsBytes(), [2]);
    });

    test('換了自訂封面，較晚存好的舊圖不蓋掉新圖', () async {
      book.customCoverUrl = old;
      final pending = covers.ensureDisplayCoverStored(book);
      // 詳情頁把讀者選好的封面寫回同一本書，這時舊圖還沒讀完。
      book
        ..customCoverUrl = picked.uri.toString()
        ..customCoverLocalPath = picked.path;
      await pending;

      expect(book.getDisplayCover(), 'local://${picked.path}');
    });

    test('恢復預設封面後，較晚存好的自訂封面不再出現', () async {
      book
        ..coverUrl = picked.uri.toString()
        ..customCoverUrl = old;
      final pending = covers.ensureDisplayCoverStored(book);
      book.customCoverUrl = '';
      await pending;

      expect(book.getDisplayCover(), book.coverUrl);
    });

    test('書源的封面網址變了，較晚存好的舊圖不再顯示', () async {
      book.coverUrl = old;
      final pending = covers.ensureDisplayCoverStored(book);
      book.coverUrl = picked.uri.toString();
      await pending;

      expect(book.getDisplayCover(), picked.uri.toString());
    });
  });
}
