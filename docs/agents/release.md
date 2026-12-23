# 發版

為什麼見 ADR 0002、0049。

## 發測試版

使用者說「發測試版」才做。

1. `git pull --ff-only`，看 `beta` 最後一次 CI：`gh run list --branch beta --workflow ci.yml -L 1`。還在跑就在同一輪裡前景等（`gh run watch <run> --exit-status`，逾時設 10 分鐘），不放背景，原因見 `plan` 技能「收尾合併清單」第 6 條。
2. 失敗就先修：開小分支修、開 PR、等 CI、照 `docs/agents/merge.md` 合併，再回到第 1 步；某個 PR 本身的邏輯一時修不好，就 `git revert` 它的合併提交推上 `beta`，告訴使用者它要回去重做。
3. 通過就 `gh workflow run android-release.yml --ref beta -f channel=test`，等它的 `Android smoke` 那一項：GitHub 的 Android 模擬器先裝最新已發布的測試版開一次，再蓋上這版，用 Maestro 照讀者的操作走過書架、我的、閱讀偏好、發現（`.maestro/smoke.yaml`），每頁沒有「這部分無法顯示」、也沒留下崩潰日誌才算過。沒過就看 artifact `android-smoke` 裡卡住那一步的截圖與畫面上的字，照第 2 步修好再回來。使用者說這次不用就跳過。
4. `gh workflow run android-release.yml --ref beta -f channel=beta`（沒有 App 改動時照常結束、不發），確認開始建置就走，不等 APK。
5. 回報這一批發了哪些 PR；其中兩兩改到同一個模組的組合列出來，請使用者試的時候特別看它們一起用的樣子。

## 發正式版

使用者說要發才做。

1. `sh tool/changelog.sh titles v<上一個正式版> origin/beta` 列出上一個正式版之後的改動，主對話自己拿 `website/index.html` 逐段對照這份清單與程式（網站是前端，不交 Codex），不符的照一般流程開 PR 修好；網站每張功能卡片維持一句，只補讀者一眼看得出的功能。
2. 在 `beta` 推一個只改版號的提交（`release: bump version to X.Y.Z`）：`pubspec.yaml` 的 `version` 升到還沒發布的版本（只寫 `X.Y.Z`，versionCode 由 CI 取提交數），`CHANGELOG.md` 最上面加 `## X.Y.Z`，從那份清單整理成一兩句介紹加最多八條平鋪條列，不寫具名書源與網址。
3. 這個提交的 CI 通過後，`git push origin <這個提交>:main` 快轉 `main`。CI 建置簽章 APK、打 `vX.Y.Z` tag、以 `## X.Y.Z` 當說明發 Release。確認 Android Release 開始建置就走。

`v*` tag 只由 CI 建，本機不建也不推。`channel=test` 的手動執行與 `internal-test/**` 分支只建測試 APK，不打 tag、不發布。

## 簽章與一次性遷移

為什麼與完整規則見 ADR 0101。

- **Secrets**：GitHub 倉庫 Secrets 要同時設好 `ANDROID_KEYSTORE_BASE64`（keystore 檔 base64）、`ANDROID_KEYSTORE_PASSWORD`、`ANDROID_KEY_ALIAS`、`ANDROID_KEY_PASSWORD` 四個；缺一個 CI 會在解碼前失敗，Gradle 沒有簽章設定時也會拒絕建 release，不再用 debug 金鑰簽。本機要驗證 release 可在 `android/key.properties` 寫 `storeFile`、`storePassword`、`keyAlias`、`keyPassword`，或以同名 `ANDROID_KEYSTORE_PATH`、`ANDROID_KEYSTORE_PASSWORD`、`ANDROID_KEY_ALIAS`、`ANDROID_KEY_PASSWORD` 環境變數提供；這些檔案與值不進版控，也不要貼到對話或 log。
- **金鑰保管**：keystore 檔與密碼由倉庫擁有者保管，離線備份一份（金鑰與密碼分開放）。每台已安裝正式版的手機都靠這把簽章才能覆蓋更新；遺失或換金鑰後只能解除安裝重裝再還原備份，資料會經過一次匯出與還原。
- **舊 debug 簽章版的一次性遷移**（只做一次，不由程式自動做）：
  1. 舊 App：「我的 → 備份與同步 → 建立備份」，維持預設「包含登入資料與 AI 金鑰」，把產生的 ZIP 分享或存到手機外。
  2. 解除安裝舊 App（簽章不同不能覆蓋）。
  3. 安裝正式簽章的 APK。
  4. 新 App：備份與同步 → 還原，選那份 ZIP，勾「設定也還原」，重開後檢查 AI 服務、書源、書架、本地書、字型與對話。
  5. 確認後刪掉那份備份（含 API 金鑰與 Cookie）。
- **更新前備份**：App 內更新按「安裝」前會先建完整備份、驗證 ZIP，再存到手機「下載/NightReader/」；備份失敗就不開安裝程式。Android 10 以下第一次可能問儲存權限。
- **本機 Gradle 檢查**：有 Android SDK 與 Gradle 快取時可跑 `sh tool/android_build_config_test.sh`，實際驗證 versionCode 取提交數、沒有簽章設定時 release 會失敗、debug 不受影響；不設定簽章金鑰也能跑。

IPA 要先過 iPhone 模擬器上的檢查（ADR 0003）。沒過時那一版只有 APK：看發版紀錄裡 `iOS simulator smoke test` 那一項，它印出卡在哪一步與當時畫面上的字，失敗時另存一張模擬器截圖（artifact `ios-smoke-screenshot`）。
