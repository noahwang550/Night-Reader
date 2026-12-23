import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('release 沒有簽章設定時失敗，不退回 debug 金鑰', () {
    final gradle = _read('android/app/build.gradle.kts');
    expect(gradle, contains('Release signing is not configured'));
    expect(gradle, contains('ANDROID_KEYSTORE_PATH'));
    expect(gradle, contains('ANDROID_KEYSTORE_PASSWORD'));
    expect(gradle, contains('ANDROID_KEY_ALIAS'));
    expect(gradle, contains('ANDROID_KEY_PASSWORD'));
    expect(gradle, isNot(contains('Release signing is falling back')));
    expect(gradle, isNot(contains('signingConfigs.getByName("debug")')));
    expect(gradle, contains('if (hasReleaseSigning)'));
  });

  test('本機沒有 build number 時 versionCode 用 git 提交數', () {
    final gradle = _read('android/app/build.gradle.kts');
    expect(gradle, contains('"git", "rev-list", "--count", "HEAD"'));
    expect(gradle, contains('versionCode = resolvedVersionCode'));
    expect(gradle, contains('if (flutter.versionCode > 1)'));
    expect(gradle, contains('applicationId = "com.inkpage.reader"'));
    expect(gradle, contains('applicationIdSuffix = ".debug"'));
  });

  test('CI 建 release 前檢查四個簽章 secrets', () {
    final workflow = _read('.github/workflows/android-release.yml');
    for (final name in [
      'ANDROID_KEYSTORE_BASE64',
      'ANDROID_KEYSTORE_PASSWORD',
      'ANDROID_KEY_ALIAS',
      'ANDROID_KEY_PASSWORD',
    ]) {
      expect(workflow, contains(name));
    }
    expect(workflow, contains('Check Android release signing secrets'));
    expect(workflow, contains('--build-number "\$BUILD_NUMBER"'));
  });

  test('Android 系統備份規則明列且排除快取與暫存', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');
    expect(manifest, contains('android:allowBackup="true"'));
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    expect(manifest, contains('android:hasFragileUserData="true"'));

    final rules = _read('android/app/src/main/res/xml/backup_rules.xml');
    expect(rules, contains('domain="root" path="app_flutter/"'));
    expect(rules, contains('domain="file" path="."'));
    expect(rules, contains('domain="sharedpref" path="."'));
    expect(rules, contains('<exclude domain="file" path="hybrid_metrics/"'));
    // cache/ 與 code_cache/ 不在 include 路徑內，Android 預設就不備份；
    // 寫 exclude 會被 lintVitalRelease 當成無效規則報錯。
    expect(rules, isNot(contains('domain="root" path="cache/"')));
    expect(rules, isNot(contains('domain="root" path="code_cache/"')));

    final extraction = _read(
      'android/app/src/main/res/xml/data_extraction_rules.xml',
    );
    expect(extraction, contains('<cloud-backup>'));
    expect(extraction, contains('<device-transfer>'));
    expect(extraction, contains('domain="file" path="paused_work/"'));
    expect(extraction, isNot(contains('domain="root" path="cache/"')));
    expect(extraction, isNot(contains('domain="root" path="code_cache/"')));
  });
}
