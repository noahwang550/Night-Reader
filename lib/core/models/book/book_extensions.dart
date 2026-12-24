import 'dart:convert';

import 'package:night_reader/core/config/app_config.dart';
import 'package:night_reader/core/constant/book_type.dart';
import 'package:night_reader/core/models/book/book_group.dart';
import 'package:night_reader/core/models/search/search_book.dart';
import 'package:night_reader/core/models/source/book_source_logic.dart';
import 'package:night_reader/core/engine/book/book_help.dart';
import 'package:night_reader/core/utils/html_formatter.dart';

import 'book_base.dart';
import 'book_classification.dart';
import '../../utils/string_utils.dart';

/// 網站原文裡寫成字面的換行（反斜線加 n／r／t，或實際 CRLF）。
final RegExp _literalLineBreak = RegExp(r'\\r\\n|\\r|\\n');
final RegExp _literalTab = RegExp(r'\\t');
final RegExp _introInlineSpace = RegExp(r'[ \t\u3000]+');

String _normalizeIntroLineBreaks(String raw) => raw
    .replaceAll(_literalLineBreak, '\n')
    .replaceAll(_literalTab, ' ')
    .replaceAll('\r\n', '\n')
    .replaceAll('\r', '\n');

String _tidyIntroLines(String raw) => raw
    .split('\n')
    .map((line) => line.replaceAll(_introInlineSpace, ' ').trim())
    .where((line) => line.isNotEmpty)
    .join('\n');

/// Book 擴展 - 類型感知與業務屬性
/// (原 Android BookExtensions.kt)
extension BookExtensions on BookBase {
  // --- 延遲加載變數 Map ---
  Map<String, String> get variableMap {
    if (variable != null && variable!.isNotEmpty) {
      try {
        final decoded = jsonDecode(variable!);
        if (decoded is Map) {
          return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
        }
      } catch (_) {}
    }
    return {};
  }

  /// 這本書是小說、漫畫還是有聲（ADR 0053）：問這一個，不自己看 `type`。
  /// 加入書架與換源時照書源的類別寫進 `type`，書源的類型改了也跟著改。
  BookSourceKind get bookKind => BookSourceKind.ofBookType(type);

  /// 閱讀統計、書籤、標註記的書名：小說就是書名，漫畫、有聲加上前綴
  /// （[BookSourceKind.recordName]）。
  String get recordName => bookKind.recordName(name);

  bool get isLocal =>
      origin == BookType.localOrigin ||
      origin == BookType.localTag ||
      origin.startsWith('loc_');
  bool get isUpdate => lastCheckCount > 0;

  /// 連載狀態；沒有值或看不懂都是 unknown，不猜。
  ShelfStatus get shelfStatusValue => ShelfStatus.parse(shelfStatus);

  /// 書在分類/同步裡的鍵：書源書用 bookUrl，本地書用內容指紋（沒有指紋時
  /// 退回 bookUrl，至少同一台裝置上仍一致）。
  String get bookKey {
    if (isLocal) {
      final fingerprint = fileFingerprint?.trim();
      if (fingerprint != null && fingerprint.isNotEmpty) return fingerprint;
    }
    return bookUrl;
  }

  /// 顯示與排序用的字數：結構化字數優先，舊資料從 wordCount/kind 解析。
  int? get effectiveWordCount {
    final structured = wordCountInt;
    if (structured != null && structured > 0) return structured;
    final legacy = StringUtils.wordCountValue(wordCount, kind);
    return legacy != null && legacy > 0 ? legacy : null;
  }

  // --- 顯示輔助 ---
  String getRealAuthor() => BookHelp.formatBookAuthor(author);
  String? getDisplayCover() {
    if (customCoverLocalPath != null && customCoverLocalPath!.isNotEmpty) {
      return 'local://$customCoverLocalPath';
    }
    // 從相簿選的封面網址是選的那台手機的檔（`file://`）：只用上面存好的
    // 那份。同步、還原到另一台時那台讀不到，改用書源的封面；網址照留，
    // 同步時原樣送回，不蓋掉選的那台。
    if (customCoverUrl case final url?
        when url.isNotEmpty && !url.startsWith('file://')) {
      return url;
    }
    if (coverLocalPath != null && coverLocalPath!.isNotEmpty) {
      return 'local://$coverLocalPath';
    }
    return coverUrl;
  }

  /// [getDisplayCover] 是本機檔時，檔不見了改試的遠端封面：自訂封面的
  /// 遠端網址優先，其次書源封面；沒有就回 null（改畫預設封面）。
  String? getDisplayCoverFallback() {
    final custom = customCoverUrl?.trim() ?? '';
    if (custom.isNotEmpty && !custom.startsWith('file://')) return custom;
    final source = coverUrl?.trim() ?? '';
    return source.isEmpty ? null : source;
  }

  String? getDisplayIntro() =>
      (customIntro == null || customIntro!.isEmpty) ? intro : customIntro;

  /// 書籍詳情／書架卡片顯示的簡介：讀者自己寫的（[customIntro]）照原樣
  /// （只去頭尾空白），沒有就是 [getShownSourceIntro]。
  String getShownIntro() {
    final custom = customIntro?.trim() ?? '';
    return custom.isNotEmpty ? custom : getShownSourceIntro();
  }

  /// 書源的簡介（[intro]）整理成一行一段的文字，沒有就是空字串。詳情頁抓到
  /// 時已經照 Legado 整理過，這裡再整理一次，資料庫裡早先存下、帶 HTML 標籤
  /// 的簡介也乾淨；網站原文寫成字面 `\n`（反斜線加 n）的換成換行，這點
  /// Legado 沒有處理。每段開頭的縮排拿掉。
  String getShownSourceIntro() {
    final raw = intro;
    if (raw == null) return '';
    return _tidyIntroLines(
      HtmlFormatter.format(_normalizeIntroLineBreaks(raw)),
    );
  }

  /// 轉換為 SearchBook (對標 Android Book.toSearchBook)
  SearchBook toSearchBook() {
    return SearchBook(
      bookUrl: bookUrl,
      name: name,
      author: author,
      kind: kind,
      coverUrl: coverUrl,
      intro: intro,
      latestChapterTitle: latestChapterTitle,
      tocUrl: tocUrl,
      origin: origin,
      originName: originName,
      originOrder: originOrder,
      type: type,
      variable: variable,
      wordCount: wordCount,
      infoHtml: infoHtml,
      tocHtml: tocHtml,
    );
  }

  /// 是否使用淨化替換規則
  bool getUseReplaceRule() {
    final explicitValue = readConfig?.useReplaceRule;
    if (explicitValue != null) return explicitValue;
    // 漫畫、有聲書預設關閉淨化
    if (bookKind != BookSourceKind.novel) return false;
    return AppConfig.replaceEnableDefault;
  }

  bool getReSegment() => readConfig?.reSegment ?? false;

  /// 這本書的目錄反轉了沒（「反轉目錄」，[BookTocReverser]）。
  bool getReverseToc() => readConfig?.reverseToc ?? false;
}

/// Book 位元運算擴展
extension BookBitwiseExtension on BookBase {
  bool isType(int typeMask) => (type & typeMask) != 0;
  void addType(int typeMask) => type |= typeMask;
  void removeType(int typeMask) => type &= ~typeMask;

  bool hasGroup(int groupIdMask) {
    if (!BookGroup.isUserGroupId(groupIdMask)) return true;
    return (group & groupIdMask) != 0;
  }

  void addGroup(int groupIdMask) => group |= groupIdMask;
  void removeGroup(int groupIdMask) => group &= ~groupIdMask;
}
