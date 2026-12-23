# 發布簽章、完整備份與更新前備份

使用者 2026-12-23 要求：每次安裝新版 APK 都要保留手機上的資料，包括 AI 服務設定與金鑰（`ai_repair.service`）、書源（含匯入的 JSON）、書架、閱讀進度、設定、閱讀統計、書籤與標註、書源登入資料與 Cookie 等。這份 ADR 定案簽章與備份的修正，並改寫 ADR 0097「對話不進備份」那一句：對話仍不同步，但會進本機備份與 Android 系統備份。

## 背景

- release 建置在沒有簽章設定時退回 debug 金鑰簽。同樣的套件名換了簽章，Android 不允許覆蓋安裝，只能先解除安裝；解除安裝會清掉 App 私有資料，包含 AI 金鑰、書源、書架與登入 Cookie。
- 本機建 APK 沒有傳 `--build-number` 時 versionCode 是 1，會比手機上已安裝的測試版低，無法覆蓋安裝。
- 手動備份原本只帶資料庫匯出的 JSON 與設定，沒帶本地書原檔（`InkpageBooks/`）、下載的字型與 AI Agent 對話。
- App 內更新直接開系統安裝程式。跨簽章或安裝失敗時，手機上的最新資料沒有先存到 App 外面。
- Android 系統備份規則沒有明寫，雲端備份與換機傳輸的範圍隨系統預設變動。

## 決定

### 簽章與版號

- `applicationId` 維持 `com.inkpage.reader`；debug 與 profile 維持 `.debug` 後綴，可與正式版並存。
- release 不再默默退回 debug 金鑰。沒有 `android/key.properties` 的 `storeFile`、`storePassword`、`keyAlias`、`keyPassword`，也沒有 `ANDROID_KEYSTORE_PATH`、`ANDROID_KEYSTORE_PASSWORD`、`ANDROID_KEY_ALIAS`、`ANDROID_KEY_PASSWORD` 四個環境變數時，真正要建 release 的 Gradle 工作會以清楚的錯誤失敗；debug/profile 不受影響。沒有另外開測試 flavor。
- CI 建 release 前先檢查四個 GitHub Secrets 都有值，再解碼 keystore；缺任何一個就失敗，不產出未簽章或 debug 簽章的 APK。
- versionCode 照 ADR 0049 用提交數：CI 照原本規則傳 `--build-number`；本機沒有傳（或 Flutter 給 1）時，Gradle 用 `git rev-list --count HEAD`，和 CI 同一條序列。有傳 `--build-number`（含 pubspec 的 `+N`）就照傳的。versionName 行為不變。
- keystore 與密碼只由倉庫擁有者保管：一份離線備份（金鑰檔與密碼分開放），四個 GitHub Secrets 設定成同一份金鑰。金鑰遺失或更換後，已安裝的手機無法覆蓋安裝新版，只能解除安裝重裝再用備份還原；不把金鑰提交進版控，也不由 agent 產生或上傳。

### 一次性從 debug 簽章換到正式簽章

舊手機上若是 debug 簽章的 App，換成正式簽章前要手動做一次（不由程式自動做）：

1. 在舊 App 的「我的 → 備份與同步 → 建立備份」，選包含登入資料與 AI 金鑰（預設），把備份 ZIP 分享或存到手機外（雲端硬碟、電腦）。
2. 解除安裝舊 App（簽章不同，不能直接覆蓋；解除安裝會清掉舊資料）。
3. 安裝正式簽章的 APK。
4. 用「還原備份」選那份 ZIP，勾「設定也還原」；還原後重新啟動 App，檢查 AI 服務、書源、書架、本地書、字型與 AI 對話都在。
5. 確認後刪掉舊備份；備份含 API 金鑰與 Cookie，不要留在共用位置。

### 備份格式第 2 版與內容

- 備份 manifest 加 `backupFormat: 2`、`includesSecrets` 與 `extraFiles` 數量；沒有 `backupFormat` 的舊備份視為第 1 版，仍可還原。高於 2 的版本拒絕。舊版 App 讀第 2 版時忽略不認識的欄位與 `files/` 下的原檔，資料庫 JSON 照舊。
- 新增的附帶原檔放在 ZIP 的 `files/InkpageBooks/`、`files/fonts/`、`files/ai_conversations/`；還原前先檢查相對路徑不跳脫目標資料夾。還原時把書架的本地書網址 `local://` 換到這台還原後的原檔路徑。備份整包上限從 700 MiB 調到 2 GiB，單一檔案仍 128 MiB。
- 建立備份前先跳警告：備份含書源登入 Cookie、AI 服務金鑰等敏感資料，請妥善保存、不要分享；可關掉「包含登入資料與 AI 金鑰」，關掉後不寫入登入資料檔，也略過 `ai_repair.service`。預設保持包含 AI 服務設定（使用者要求保留金鑰）。
- 還原確認框註明本地書原檔、字型、AI 對話會一起還原，備份含登入資料時也會蓋過目前的 Cookie 與 AI 金鑰。

### 更新前自動備份

- 按下 App 內更新的「安裝」後、開啟系統安裝程式前，先用預設選項建立完整備份（含 AI 服務設定與登入資料，不做額外關閉選項）。
- 備份 ZIP 先驗證格式、manifest、schema/format 版本、必要 JSON 與附帶原檔數量都對得上；驗證失敗就停，不開安裝程式。
- 驗證通過後存到 App 私有目錄外：Android 10 以上用 MediaStore 寫到 `Downloads/NightReader/night-reader-pre-update-<時間>.zip`；Android 9 以下先要儲存權限再寫到公開的下載資料夾。複製後核對位元組數，寫入失敗就停。
- 備份建立、驗證或儲存失敗時，更新視窗顯示原因並停在失敗狀態，不默默繼續更新。成功時更新視窗顯示備份位置。更新流程只在按下安裝時做，背景下載 APK 不先備份。

### Android 系統備份規則

- Manifest 明寫 `android:allowBackup="true"`、`android:fullBackupContent="@xml/backup_rules"`、`android:dataExtractionRules="@xml/data_extraction_rules"`（Android 12+）與 `android:hasFragileUserData="true"`（解除安裝時請系統讓使用者選擇保留資料）。
- 雲端備份與換機傳輸都包含 `app_flutter/`（本地書、`.cookies` 等）、`files/`（資料庫、字型、AI 對話、同步基底等）與 `sharedpref/`；排除 `app_flutter/book_assets/`、`app_flutter/book_cache/`、`hybrid_metrics/`、`hybrid_plans/`、`paused_work/`、`resource_cache/`、`ai_repair_previous.json`、`updates/`、`tmp/` 這些快取、可重抓內容與單次復原檔；`cache/` 與 `code_cache/` 不在 include 路徑內，Android 預設就不備份，不另寫無效的 exclude。系統備份不取代上面的一次性遷移，因為換簽章仍要先解除安裝。

## 為什麼

- 使用者要的是每次安裝新版都保留資料；簽章一致是 Android 能直接覆蓋安裝的前提，所以寧可建置失敗也不能默默用 debug 金鑰簽。
- 更新前備份要放在 App 私有目錄外，因為解除安裝或安裝失敗時私有目錄會一起消失；存到下載資料夾讓使用者看得到、找得到，也方便手動還原。
- 本地書、字型與對話是既有備份漏掉的耐久資料；對話原本不進備份是隱私考量（ADR 0097），但手機換簽章重裝時使用者也要求保留，因此改成預設進手動與系統備份，仍不同步，並在隱私說明寫明。

## 後果與風險

- 備份檔不加密，含登入資料與 AI 金鑰時風險由保存位置決定；UI 與隱私說明都要提醒，使用者可選不包含。
- 更新前備份會多花時間與下載資料夾空間（含本地書原檔）；大份備份可能讓按下安裝到開安裝程式變慢。失敗時使用者要手動處理後再重試。
- 正式簽章金鑰遺失就無法更新已安裝的正式版；必須離線備份金鑰與密碼，遺失時的復原方式只有解除安裝重裝再還原備份。
- 使用者若在沒有 Git 的原始碼壓縮包建置且沒傳 `--build-number`，versionCode 仍會退回 1；正常 clone 與 CI 不受影響。
- Android 系統自動備份有每支 App 25 MB 的雲端配額，本地書或字型很多時可能放不進去；換機與重裝仍以手動備份或更新前備份為準。
