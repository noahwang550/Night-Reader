import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_reader/core/app_update/app_update_installer.dart';
import 'package:night_reader/core/app_update/update_backup.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('pre_update_backup_');
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  test(
    'creates the backup, verifies it, then saves it with a timestamped name',
    () async {
      final archive = File(p.join(root.path, 'backup.zip'))
        ..writeAsBytesSync([1, 2, 3]);
      final calls = <String>[];
      final guard = PreUpdateBackup(
        createBackup: () async {
          calls.add('create');
          return archive;
        },
        verifyBackup: (file) async {
          calls.add('verify:${p.basename(file.path)}');
          return true;
        },
        saveBackup: (file, fileName) async {
          calls.add('save:$fileName');
          return UpdateBackupSaved(
            location: 'Downloads/NightReader/$fileName',
            bytes: await file.length(),
          );
        },
        clock: () => DateTime(2026, 12, 23, 15, 30, 5),
      );

      final saved = await guard.prepare();

      expect(calls, [
        'create',
        'verify:backup.zip',
        'save:night-reader-pre-update-20261223-153005.zip',
      ]);
      expect(
        saved.location,
        'Downloads/NightReader/night-reader-pre-update-20261223-153005.zip',
      );
      expect(saved.bytes, 3);
    },
  );

  test('creation failure stops before verification or saving', () async {
    final calls = <String>[];
    final guard = PreUpdateBackup(
      createBackup: () async {
        calls.add('create');
        return null;
      },
      verifyBackup: (_) async {
        calls.add('verify');
        return true;
      },
      saveBackup: (_, _) async {
        calls.add('save');
        return const UpdateBackupSaved(location: 'x', bytes: 0);
      },
    );

    await expectLater(
      guard.prepare(),
      throwsA(
        isA<UpdateBackupException>().having(
          (e) => e.message,
          'message',
          contains('無法建立更新前備份'),
        ),
      ),
    );
    expect(calls, ['create']);
  });

  test('a backup that fails verification is not saved', () async {
    final archive = File(p.join(root.path, 'backup.zip'))
      ..writeAsBytesSync([1]);
    var saved = false;
    final guard = PreUpdateBackup(
      createBackup: () async => archive,
      verifyBackup: (_) async => false,
      saveBackup: (_, _) async {
        saved = true;
        return const UpdateBackupSaved(location: 'x', bytes: 1);
      },
    );

    await expectLater(
      guard.prepare(),
      throwsA(
        isA<UpdateBackupException>().having(
          (e) => e.message,
          'message',
          contains('沒有通過檢查'),
        ),
      ),
    );
    expect(saved, isFalse);
  });

  test('a save failure forbids the update and explains why', () async {
    final archive = File(p.join(root.path, 'backup.zip'))
      ..writeAsBytesSync([1]);
    final guard = PreUpdateBackup(
      createBackup: () async => archive,
      verifyBackup: (_) async => true,
      saveBackup: (_, _) async {
        throw PlatformException(
          code: 'storage_permission_denied',
          message: '需要儲存權限',
        );
      },
    );

    await expectLater(
      guard.prepare(),
      throwsA(
        isA<UpdateBackupException>().having(
          (e) => e.message,
          'message',
          contains('沒有儲存空間權限'),
        ),
      ),
    );
  });

  test(
    'installer backs up and remembers the location before opening installer',
    () async {
      final calls = <String>[];
      const channel = MethodChannel('night_reader/app_installer');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add('channel:${call.method}');
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final apk = File(p.join(root.path, 'update.apk'))
        ..writeAsStringSync('apk');
      final archive = File(p.join(root.path, 'backup.zip'))
        ..writeAsBytesSync([1, 2]);
      final installer = AppUpdateInstaller(
        dio: Dio(),
        preUpdateBackup: PreUpdateBackup(
          createBackup: () async => archive,
          verifyBackup: (_) async => true,
          saveBackup: (file, fileName) async {
            calls.add('save:$fileName');
            return UpdateBackupSaved(
              location: 'Downloads/NightReader/$fileName',
              bytes: await file.length(),
            );
          },
          clock: () => DateTime(2026, 12, 23, 15, 30, 5),
        ),
      );

      await installer.install(apk);

      expect(calls, [
        'save:night-reader-pre-update-20261223-153005.zip',
        'channel:installApk',
      ]);
      expect(
        installer.lastBackupLocation,
        'Downloads/NightReader/night-reader-pre-update-20261223-153005.zip',
      );
    },
  );

  test(
    'installer never opens the system installer when the backup fails',
    () async {
      final calls = <String>[];
      const channel = MethodChannel('night_reader/app_installer');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add('channel:${call.method}');
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final apk = File(p.join(root.path, 'update.apk'))
        ..writeAsStringSync('apk');
      final installer = AppUpdateInstaller(
        dio: Dio(),
        preUpdateBackup: PreUpdateBackup(createBackup: () async => null),
      );

      await expectLater(
        installer.install(apk),
        throwsA(isA<UpdateBackupException>()),
      );
      expect(calls, isEmpty);
      expect(installer.lastBackupLocation, isNull);
    },
  );
}
