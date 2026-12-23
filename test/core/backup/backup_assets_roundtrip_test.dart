import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:night_reader/core/ai_repair/ai_repair_settings.dart';
import 'package:night_reader/core/backup/backup_format.dart';
import 'package:night_reader/core/backup/backup_service.dart';
import 'package:night_reader/core/backup/login_data_backup.dart';
import 'package:night_reader/core/backup/restore_service.dart';
import 'package:night_reader/core/database/app_database.dart';
import 'package:night_reader/core/database/dao/ai_find_dao.dart';
import 'package:night_reader/core/database/dao/book_dao.dart';
import 'package:night_reader/core/database/dao/book_group_dao.dart';
import 'package:night_reader/core/database/dao/book_source_dao.dart';
import 'package:night_reader/core/database/dao/bookmark_dao.dart';
import 'package:night_reader/core/database/dao/cache_dao.dart';
import 'package:night_reader/core/database/dao/chapter_dao.dart';
import 'package:night_reader/core/database/dao/cookie_dao.dart';
import 'package:night_reader/core/database/dao/download_dao.dart';
import 'package:night_reader/core/database/dao/highlight_dao.dart';
import 'package:night_reader/core/database/dao/read_record_dao.dart';
import 'package:night_reader/core/database/dao/reader_chapter_content_dao.dart';
import 'package:night_reader/core/database/dao/replace_rule_dao.dart';
import 'package:night_reader/core/models/book/book.dart';
import 'package:night_reader/core/network/network_service.dart';
import 'package:night_reader/core/storage/app_storage_paths.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late Directory rootA;
  late Directory rootB;
  late StorageRoots rootsA;
  late StorageRoots rootsB;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: '夜讀',
      packageName: 'com.inkpage.reader',
      version: '0.4.4',
      buildNumber: '1',
      buildSignature: '',
    );
    final getIt = GetIt.instance;
    await getIt.reset();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    getIt
      ..registerSingleton<AppDatabase>(db)
      ..registerSingleton<BookDao>(BookDao(db))
      ..registerSingleton<BookSourceDao>(BookSourceDao(db))
      ..registerSingleton<ChapterDao>(ChapterDao(db))
      ..registerSingleton<ReplaceRuleDao>(ReplaceRuleDao(db))
      ..registerSingleton<BookGroupDao>(BookGroupDao(db))
      ..registerSingleton<DownloadDao>(DownloadDao(db))
      ..registerSingleton<ReadRecordDao>(ReadRecordDao(db))
      ..registerSingleton<BookmarkDao>(BookmarkDao(db))
      ..registerSingleton<HighlightDao>(HighlightDao(db))
      ..registerSingleton<AiFindDao>(AiFindDao(db))
      ..registerSingleton<ReaderChapterContentDao>(ReaderChapterContentDao(db))
      ..registerSingleton<CacheDao>(CacheDao(db))
      ..registerSingleton<CookieDao>(CookieDao(db));
    await NetworkService().init(ephemeral: true);
  });

  tearDownAll(() async {
    await db.close();
    await GetIt.instance.reset();
    if (await rootA.exists()) await rootA.delete(recursive: true);
    if (await rootB.exists()) await rootB.delete(recursive: true);
  });

  Future<void> prepareRootA() async {
    final dir = await Directory.systemTemp.createTemp('backup_assets_a_');
    rootA = dir;
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    rootsA = (
      documents: p.join(rootA.path, 'documents'),
      support: p.join(rootA.path, 'support'),
      temporary: p.join(rootA.path, 'temporary'),
    );
    AppStoragePaths.useRoots(rootsA);
  }

  Future<({File localBook, File font, File conversation})> writeAssets() async {
    final localDir = await AppStoragePaths.localBooksDir(ensureExists: true);
    final localBook = File(p.join(localDir.path, 'book one.txt'))
      ..writeAsBytesSync([10, 20, 30]);
    final fontsDir = await AppStoragePaths.fontsDir(ensureExists: true);
    final font = File(p.join(fontsDir.path, 'NotoSans.otf'))
      ..writeAsBytesSync([1, 2, 3, 4]);
    final conversationsDir = await AppStoragePaths.aiConversationsDir(
      ensureExists: true,
    );
    final conversation = File(p.join(conversationsDir.path, 'conv-1.json'))
      ..writeAsStringSync('{"id":"conv-1"}');
    return (localBook: localBook, font: font, conversation: conversation);
  }

  Future<Book> addLocalBook(File localFile) async {
    final book = Book(
      bookUrl: 'local://${localFile.path}',
      origin: 'local',
      name: '本地書',
      isInBookshelf: true,
    );
    await BookDao(db).upsert(book);
    return book;
  }

  test(
    'backup includes local books, fonts, conversations and secrets by default',
    () async {
      await prepareRootA();
      await db.customStatement('DELETE FROM books');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AiRepairSettings.serviceKey,
        jsonEncode({
          'baseUrl': 'https://ai.example',
          'apiKey': 'sk-secret',
          'model': 'm',
        }),
      );
      await prefs.setString('reader.fontSize', '20');
      final assets = await writeAssets();
      final book = await addLocalBook(assets.localBook);

      final zip = await BackupService().createBackupZip();

      expect(zip, isNotNull);
      final archive = ZipDecoder().decodeBytes(await zip!.readAsBytes());
      List<int> bytesOf(String name) =>
          archive.findFile(name)!.content as List<int>;
      Object? jsonOf(String name) => jsonDecode(utf8.decode(bytesOf(name)));
      final manifest = jsonOf('manifest.json') as Map<String, dynamic>;
      expect(manifest['appVersion'], '0.4.4');
      expect(manifest[backupFormatKey], backupFormatVersion);
      expect(manifest[includesSecretsKey], isTrue);
      expect(manifest[extraFilesKey], {
        'localBooks': 1,
        'fonts': 1,
        'aiConversations': 1,
      });
      expect(bytesOf('files/InkpageBooks/book one.txt'), [10, 20, 30]);
      expect(bytesOf('files/fonts/NotoSans.otf'), [1, 2, 3, 4]);
      expect(
        utf8.decode(bytesOf('files/ai_conversations/conv-1.json')),
        '{"id":"conv-1"}',
      );
      final config = jsonOf('config.json') as Map<String, dynamic>;
      expect(config[AiRepairSettings.serviceKey], isNotNull);
      expect(archive.findFile('cache.json'), isNotNull);
      expect(book.bookUrl, startsWith('local://'));
      final verification = await RestoreService().verifyBackupZip(zip);
      expect(verification.ok, isTrue, reason: verification.reason);
    },
  );

  test('backup can leave out secrets, AI config and cookies', () async {
    await prepareRootA();
    await db.customStatement('DELETE FROM books');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AiRepairSettings.serviceKey,
      jsonEncode({'baseUrl': 'https://ai.example', 'apiKey': 'sk-secret'}),
    );
    final assets = await writeAssets();
    await addLocalBook(assets.localBook);

    final zip = await BackupService().createBackupZip(
      options: const BackupOptions(includeSecrets: false),
    );
    final archive = ZipDecoder().decodeBytes(await zip!.readAsBytes());
    Object? jsonOf(String name) =>
        jsonDecode(utf8.decode(archive.findFile(name)!.content as List<int>));

    final manifest = jsonOf('manifest.json') as Map<String, dynamic>;
    expect(manifest[backupFormatKey], backupFormatVersion);
    expect(manifest[includesSecretsKey], isFalse);
    for (final file in LoginDataBackup.files) {
      expect(archive.findFile(file), isNull, reason: file);
    }
    final config = jsonOf('config.json') as Map<String, dynamic>;
    expect(config.keys, isNot(contains(AiRepairSettings.serviceKey)));
    expect(archive.findFile('files/InkpageBooks/book one.txt'), isNotNull);
    expect(archive.findFile('files/fonts/NotoSans.otf'), isNotNull);
    expect(archive.findFile('files/ai_conversations/conv-1.json'), isNotNull);
    final verification = await RestoreService().verifyBackupZip(zip);
    expect(verification.ok, isTrue, reason: verification.reason);
  });

  test(
    'restore brings back local files, fonts, conversations and local books',
    () async {
      await prepareRootA();
      await db.customStatement('DELETE FROM books');
      final prefs = await SharedPreferences.getInstance();
      final aiConfig = jsonEncode({
        'baseUrl': 'https://ai.example',
        'apiKey': 'sk-secret',
        'model': 'm',
      });
      await prefs.setString(AiRepairSettings.serviceKey, aiConfig);
      await prefs.setString('reader.fontSize', '20');
      final assets = await writeAssets();
      await addLocalBook(assets.localBook);
      final zip = await BackupService().createBackupZip();

      rootB = await Directory.systemTemp.createTemp('backup_assets_b_');
      rootsB = (
        documents: p.join(rootB.path, 'documents'),
        support: p.join(rootB.path, 'support'),
        temporary: p.join(rootB.path, 'temporary'),
      );
      addTearDown(() async {
        if (await rootB.exists()) await rootB.delete(recursive: true);
      });
      AppStoragePaths.useRoots(rootsB);
      await db.customStatement('DELETE FROM books');
      await prefs.setString(
        AiRepairSettings.serviceKey,
        jsonEncode({'baseUrl': 'https://other.example', 'apiKey': 'sk-other'}),
      );
      await prefs.setString('reader.fontSize', '12');

      final result = await RestoreService().restoreFromZip(zip!);

      expect(result.failedFiles, isEmpty);
      expect(result.restoredAny, isTrue);
      final localDirB = await AppStoragePaths.localBooksDir();
      final restoredBookFile = File(p.join(localDirB.path, 'book one.txt'));
      expect(await restoredBookFile.readAsBytes(), [10, 20, 30]);
      final fontB = File(
        p.join((await AppStoragePaths.fontsDir()).path, 'NotoSans.otf'),
      );
      expect(await fontB.readAsBytes(), [1, 2, 3, 4]);
      final convB = File(
        p.join(
          (await AppStoragePaths.aiConversationsDir()).path,
          'conv-1.json',
        ),
      );
      expect(await convB.readAsString(), '{"id":"conv-1"}');
      expect(prefs.getString(AiRepairSettings.serviceKey), aiConfig);
      expect(prefs.getString('reader.fontSize'), '20');
      final restoredBook = (await BookDao(
        db,
      ).getAll()).singleWhere((book) => book.name == '本地書');
      expect(restoredBook.bookUrl, 'local://${restoredBookFile.path}');
    },
  );
}
