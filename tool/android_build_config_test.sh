#!/bin/sh
# 實際用 Android Gradle 專案驗證兩件事，需要 Android SDK 與 JDK：
# 1. 沒傳 build number 時 versionCode 等於 Git 提交數（和 CI 一致）。
# 2. 沒有簽章設定時 assembleRelease 會失敗且訊息說明缺什麼；assembleDebug 不受影響。
# 執行：sh tool/android_build_config_test.sh
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root/android"

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

expected="$(git -C "$root" rev-list --count HEAD)"
actual="$(./gradlew -q :app:printVersionCode --no-daemon | tail -n 1)"
[ "$actual" = "$expected" ] ||
  fail "versionCode $actual != git commit count $expected"

has_signing=0
[ -f "$root/android/key.properties" ] && has_signing=1
for name in ANDROID_KEYSTORE_PATH ANDROID_KEYSTORE_PASSWORD ANDROID_KEY_ALIAS ANDROID_KEY_PASSWORD; do
  eval "value=\${$name:-}"
  [ -n "$value" ] && has_signing=1
done

if [ "$has_signing" -eq 0 ]; then
  out="$(./gradlew :app:assembleRelease --dry-run --no-daemon 2>&1 || true)"
  printf '%s' "$out" | grep -q "Release signing is not configured" ||
    fail "release without signing did not fail with the expected message"
else
  echo "SKIP release signing guard failure check: signing is configured on this machine"
fi

./gradlew :app:assembleDebug --dry-run --no-daemon >/dev/null 2>&1 ||
  fail "assembleDebug --dry-run failed"

echo "android build config tests passed (versionCode $actual)"
