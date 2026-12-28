# UI 改版

2026-12-28 依「夜讀 UI 改版方案」與維護者拍板的四項決定實作第一階段；核心閱讀器的分頁測量與翻頁快照、現有 token／元件、動畫、骨架與幀預算架構都不動。閱讀器與書架整理的第二階段在下方，剩下的第三階段列在最後。

## 已完成（Phase 0：品牌與名稱）

- **App 圖示**：概念 A「月頁」——墨色 `#1A1612` 底板、暖紙打開的書頁、書脊上方朱紅月牙，乾淨幾何、無文字。由 `tool/generate_brand_icon.py` 產生：
  - Android：adaptive icon 前景／背景（`mipmap-anydpi-v26/ic_launcher.xml` 加 `<monochrome>`，`drawable-*/ic_launcher_foreground.png`、`ic_launcher_monochrome.png`）、舊式 `mipmap-*/ic_launcher.png`；通知欄沿用單色月牙 `ic_stat_night_reader`。
  - iOS：`AppIcon.appiconset` 全部尺寸。
  - App 內「關於夜讀」`assets/ui/app_icon.webp`、`assets/app-icon.png`、`assets/app_icon/ic_foreground.png`；網站 `website/app-icon.png`、`website/icon.webp`。
  - 圖檔改為平面幾何色塊，整體體積比舊紫橙插畫小很多。
- **命名**：閱讀器下方選單「進階」改「更多」、「外觀與排版」改「排版」；搜尋提示改「書名、作者或關鍵詞」；書架頁首按鈕提示「整理」「加入」；推薦卡次按鈕「查看」改「詳情」；全 App 浮動 ✦ 按鈕與對話頁改「夜讀助手」；相關文案同步到 `GLOSSARY.md`、`docs/design/`、`PRIVACY.md` 與 App 內隱私說明。

## 已完成（Phase 1：預設主題與核心介面）

- **預設主題**：外觀頁預設只露三套主題（紙墨／夜墨／純黑）與五個推薦強調色（朱紅／茶金／竹綠／石青／胭脂）；其餘六種風格與十二個配色收在「更多主題」「更多顏色」。`AppThemePreset` 以既有 `lightStyle`、`darkStyle`、`themeMode`、`pureBlack`、`appAccent` 儲存，舊偏好值照原樣讀回；新安裝淺色預設改紙墨，深色仍預設素色加純黑。
- **核心介面**：書架頁首按鈕命名對齊；推薦卡去掉框線、主按鈕「加入書架」實心、次按鈕「詳情」，所有操作 44dp 觸控高度、卡片用既有底色分層；空狀態與錯誤狀態統一用柔和圓形圖示區、居中文字與 44dp 主次按鈕；發現頁空狀態文案統一「還沒有…」；書籍詳情資訊卡補上連載狀態一列；搜尋提示與命名同步。沒有新增套件、模糊、漸層、陰影或每幀工作。

## 已完成（Phase 2：閱讀器與書架整理）

2026-12-28（分支 `noahwang550/ui-phase2`）：保留 fork 功能、既有 token／元件與幀預算架構，沒有新增套件、模糊、漸層、陰影或每幀工作。

- **閱讀器排版面板**：第一層收成三項：主題（正文風格色票）、字號、翻頁（左右翻頁／上下滾動）；最後一列「更多排版」推入「閱讀偏好」。行高、段距、每行字數、翻頁效果與快慢等其餘設定留在完整頁，仍共用同一份區塊定義；字號步進維持合併提交，面板只重建自己那幾列。
- **閱讀器選單**：「更多」動作表只列這本書能用的項目（本地書不列換源、單章借源、重新取得本章、檢查本章正文與反轉目錄；只有本地 TXT 列設定編碼；沒有登入的書源不列登入；書籤不可用時不列書籤）。ADR 0059 加上這條例外；`reader.md`、`screens.md`、`components.md` 同步更新。
- **書架「整理」**：改成底部面板的三個分頁「布局／分類／更多」，不再開多級選單；布局（網格、列表、統一封面、列表併成一面）、分類（六種排序、類型篩選、分組與管理分組、分類）、更多（書架檢查、選取、匯出書架）全部保留。選項選了就套用並收起面板，管理分組、分類、書架檢查、選取與匯出書架收起後接著開對應面板或動作。類型篩選的「全部」改寫「全部類型」、分組的「全部」改寫「全部分組」，同一分頁不撞名。
- **大字体／觸控／平板**：新分頁與列都沿用 `GroupedCheckRow`／`GroupedRow`／`GroupedSwitchRow`／`GlassSegmented`（列最小 44、點擊範圍 44）；更新大字体情境（`test/shared/layout/large_text/`）與既有幀預算測試。相關測試：`reader_settings_groups_test`、`bookshelf_groups_test`、`bookshelf_kind_filter_test` 與新增的書架整理面板測試。

## 已完成（Phase 3：書籍詳情、我的與全面回歸）

2026-12-28（分支 `noahwang550/ui-phase3`）：

- **書籍詳情資訊層級收斂**：資訊卡從五列收成來源、分類（右側分類，副標「連載狀態 · 字數」，沒有分類時合併成一列）、最新章節（移到副標、最多兩行，不再擠右欄被截斷）；骨架形狀同步。
- **「我的」視覺微調**：九個入口與分組不變；外觀與主題改用石青方塊，AI 服務改用 `auto_awesome_outlined` 與藕紫方塊，相鄰入口不再同色同圖示。
- **PC 本地書庫視覺對齊**：`pc_service` 的淺色改用 App 紙墨底色與朱紅強調色，側欄改墨色，封面 fallback、狀態膠囊、進度條、提示與程式碼區塊換成同一組 token；品牌標記換成月頁 SVG（墨底板、暖紙書頁、朱紅月牙）。
- **全面回歸**：`test/shared/layout/large_text` 全套（含新加的「橫向平板 1280×800」look；另以 `HEAVY_TESTS=1` 回歸書架、書籍詳情、我的、閱讀器、搜尋、書源管理、關於的平板與橫屏，及空狀態／錯誤頁）；`book_detail_page_test` 與新增 `settings_page_test` 驗證新資訊卡與九個入口的 44 高度；`tablet_text_scale_test`、`readable_width_test` 通過；PC `pytest tests` 85 項通過。
- **完整幀預算**：`FRAME_GATE=1 tool/flutter_test.sh --run-skipped -t frame_budget test/frame_budget` 31 項全過。
- **模擬器與截圖驗收**：Android x64 debug APK 裝在 `emulator-5554` 實測開書（骨架→正文）、翻頁、閱讀選單與排版面板、書架「整理」布局／分類分頁、「我的」頁；淺深截圖與 PC 首頁截圖存在本地 `.local/ui-phase3/`。
