from __future__ import annotations

"""Deterministic network-novel origin and category refinement signals."""

import json
import re
from dataclasses import dataclass, field

WEB_NOVEL = "web_novel"
NON_WEB_NOVEL = "non_web_novel"
UNKNOWN_ORIGIN = "unknown"
VALID_CONTENT_ORIGINS = (WEB_NOVEL, NON_WEB_NOVEL, UNKNOWN_ORIGIN)
ORIGIN_LABELS = {
    WEB_NOVEL: "网络小说",
    NON_WEB_NOVEL: "非网络小说",
    UNKNOWN_ORIGIN: "未知",
}

CHAPTER_RE = re.compile(
    r"(?:第\s*[0-9０-９零〇一二三四五六七八九十百千万两]{1,9}\s*[章回节節卷部集篇]|(?i:chapter)\s*\d+)"
)
_TAG_LINE_RE = re.compile(
    r"^\s*(?:内容标签|內容標籤|内容标签搜索|作品标签|小说标签|小说分类|作品分类|所属分类|分类|题材|类型|频道|keywords?|tags?)\s*[:：]\s*(.+?)\s*$",
    re.IGNORECASE | re.MULTILINE,
)
_TAG_SPLIT_RE = re.compile(r"[\s,，、/|｜;；]+")
_TAG_STOP = {
    "已完结", "完结", "完結", "连载", "連載", "连载中", "原创", "原創",
    "言情小说", "小说", "小说类型", "现代", "古代", "其他", "其它",
}

_WEB_SITE_MARKERS = [
    "晋江文学城", "晋江VIP", "晋江 VIP", "起点中文网", "起点VIP", "起点vip",
    "番茄小说", "七猫小说", "笔趣阁", "纵横中文网", "潇湘书院", "红袖添香",
    "QQ阅读", "云起书院", "17K小说网", "书旗小说", "阅文集团", "掌阅",
]
_WEB_TEXT_MARKERS = [
    "最新章节", "求收藏", "求推荐票", "求月票", "上架感言", "完本感言",
    "作者有话要说", "书友群", "内容标签", "搜索关键字", "VIP章节", "首发",
]
_NONWEB_TEXT_MARKERS = [
    "图书在版编目", "ISBN", "CIP核字", "出版社：", "出版社:", "译者序",
    "译者：", "译者:", "版权页", "版权所有违者必究", "定价：", "定价:",
    "开本：", "开本:", "印张：", "印张:", "版次：", "版次:", "印次：",
    "印次:", "Copyright", "©",
]
_NONWEB_PUBLISHER_HINTS = [
    "出版社", "出版公司", "出版集团", "书局", "书店", "读客", "新星",
    "磨铁", "果麦", "博集", "译林", "三联", "商务印书馆", "中华书局",
    "上海译文", "人民文学", "中信", "作家", "长江文艺", "北京联合",
    "百花洲", "时代文艺", "十月文艺", "凤凰文艺", "文化发展", "传媒",
    "Press", "Publishing",
]
_WEB_PUBLISHER_HINTS = [
    "阅文", "起点", "晋江", "掌阅", "番茄", "七猫", "纵横", "17K", "书旗",
    "潇湘", "红袖", "云起", "掌上书苑", "知轩", "天浪", "书连", "墨墨",
]
_NONWEB_CATEGORIES = {
    "其他/文学名著", "其他/诗歌", "其他/散文随笔", "其他/传记",
    "其他/哲学宗教", "其他/科普读物", "其他/儿童文学", "其他/工具书",
    "历史/历史传记", "历史/外国历史",
}
_WEB_CATEGORY_ROOTS = {
    "玄幻", "仙侠", "武侠", "都市", "游戏", "诸天无限", "轻小说", "体育",
    "军事", "言情", "科幻", "悬疑",
}
_WEB_HISTORY_CATEGORIES = {
    "历史/架空历史", "历史/穿越历史", "历史/历史幻想", "历史/秦汉三国",
    "历史/两宋元明", "历史/上古先秦",
}
_MISSING_AUTHORS = {"unknown", "未知", "未知作者", "作者未知", "匿名", "佚名"}

_FOREIGN_AUTHOR_RE = re.compile(r"[（(]\s*(?:英|美|法|德|日|俄|意|西|韩|加|澳|奥地利|瑞典|挪威|丹麦|荷兰|波兰|巴西|印度|土耳其|希腊)\s*[）)]")
_FOREIGN_LANG_PREFIXES = ("en", "fr", "de", "es", "it", "ru", "ja", "ko", "pt", "nl", "sv", "pl", "ar")

_CLASSIC_AUTHORS = {
    "金庸", "古龙", "梁羽生", "温瑞安", "黄易", "琼瑶", "三毛", "张爱玲",
    "鲁迅", "老舍", "巴金", "茅盾", "钱钟书", "余华", "莫言", "刘慈欣",
    "王小波", "沈从文", "萧红", "林语堂", "路遥", "陈忠实", "阿来",
}
_CLASSIC_TITLE_CUES = (
    "射雕英雄传", "神雕侠侣", "倚天屠龙记", "天龙八部", "笑傲江湖", "鹿鼎记",
    "书剑恩仇录", "碧血剑", "连城诀", "侠客行", "飞狐外传", "雪山飞狐", "越女剑",
    "红楼梦", "三国演义", "西游记", "水浒传", "聊斋志异", "儒林外史", "呐喊",
    "朝花夕拾", "骆驼祥子", "边城", "围城", "活着", "平凡的世界", "三体",
    "百年孤独", "老人与海", "简·爱", "简爱", "罪与罚", "战争与和平",
    "傲慢与偏见", "小王子", "动物农场", "人类简史",
)


def _parse_metadata(book: dict) -> dict:
    raw = book.get("metadata")
    if isinstance(raw, dict):
        return raw
    if isinstance(raw, str) and raw.strip():
        try:
            value = json.loads(raw)
            return value if isinstance(value, dict) else {}
        except (TypeError, ValueError):
            return {}
    return {}


def _as_list(value) -> list:
    if isinstance(value, list):
        return value
    if isinstance(value, str) and value.strip():
        try:
            parsed = json.loads(value)
            if isinstance(parsed, list):
                return parsed
        except (TypeError, ValueError):
            pass
    return []


def _looks_like_isbn(identifier: str) -> tuple[bool, bool]:
    """Return (is_isbn13, is_isbn10_or_asin)."""
    compact = re.sub(r"[\s\-_]", "", identifier or "").upper()
    if re.fullmatch(r"97[89]\d{10}", compact):
        return True, False
    if re.fullmatch(r"\d{9}[\dX]", compact):
        # Reject obvious placeholders such as 0000000000 / 8888888888.
        if len(set(compact[:9])) > 1:
            return False, True
    if re.fullmatch(r"B0[A-Z0-9]{8}", compact) or compact.startswith("MOBI-ASIN:") or compact.startswith("ASIN:"):
        return False, True
    return False, False


def extract_text_signals(text: str, *, limit: int = 24000, keywords: list[str] | None = None) -> dict:
    """Derive compact text-only signals from a decoded prefix of a book."""
    sample = (text or "")[:limit]
    if not sample:
        return {
            "chapter_headings": 0,
            "chapter_pattern": False,
            "web_markers": [],
            "nonweb_markers": [],
            "tags": [],
            **({"keyword_counts": {}} if keywords is not None else {}),
        }
    headings = len(CHAPTER_RE.findall(sample))
    web_markers = [marker for marker in _WEB_SITE_MARKERS + _WEB_TEXT_MARKERS if marker in sample]
    nonweb_markers = [marker for marker in _NONWEB_TEXT_MARKERS if marker in sample]
    keyword_counts: dict[str, int] = {}
    if keywords:
        for kw in keywords:
            count = sample.count(kw)
            if count:
                keyword_counts[kw] = min(count, 12)
    tags: list[str] = []
    seen: set[str] = set()
    for match in _TAG_LINE_RE.finditer(sample[:16000]):
        line = match.group(1)
        for token in _TAG_SPLIT_RE.split(line):
            clean = token.strip(" \t\r\n】[【】()（）《》")
            if not clean or len(clean) > 16 or clean in _TAG_STOP:
                continue
            key = clean.casefold()
            if key not in seen:
                seen.add(key)
                tags.append(clean)
            if len(tags) >= 16:
                break
        if len(tags) >= 16:
            break
    result = {
        "chapter_headings": headings,
        "chapter_pattern": headings >= 2,
        "web_markers": web_markers[:12],
        "nonweb_markers": nonweb_markers[:12],
        "tags": tags,
    }
    if keywords is not None:
        result["keyword_counts"] = keyword_counts
    return result


def _merge_signals(metadata: dict, text_signals: dict | None) -> dict:
    stored = metadata.get("text_signals") if isinstance(metadata.get("text_signals"), dict) else {}
    merged = {
        "chapter_headings": 0,
        "chapter_pattern": False,
        "web_markers": [],
        "nonweb_markers": [],
        "tags": [],
    }
    for source in (stored, text_signals or {}):
        if not isinstance(source, dict):
            continue
        if source.get("chapter_headings"):
            merged["chapter_headings"] = max(int(merged["chapter_headings"] or 0), int(source.get("chapter_headings") or 0))
        if source.get("chapter_pattern"):
            merged["chapter_pattern"] = True
        for key in ("web_markers", "nonweb_markers", "tags"):
            vals = source.get(key)
            if isinstance(vals, list):
                merged[key] = list(dict.fromkeys([*merged[key], *[str(v) for v in vals if v]]))
        counts = source.get("keyword_counts")
        if isinstance(counts, dict):
            merged.setdefault("keyword_counts", {})
            for kw, count in counts.items():
                try:
                    n = int(count)
                except (TypeError, ValueError):
                    continue
                if n > 0:
                    merged["keyword_counts"][str(kw)] = max(int(merged["keyword_counts"].get(str(kw), 0)), n)
    return merged


@dataclass
class OriginResult:
    content_origin: str
    content_origin_source: str = "rules"
    confidence: float = 0.0
    ambiguous: bool = False
    web_score: float = 0.0
    non_web_score: float = 0.0
    signals: dict = field(default_factory=dict)

    def to_dict(self) -> dict:
        return {
            "content_origin": self.content_origin,
            "content_origin_source": self.content_origin_source,
            "confidence": self.confidence,
            "ambiguous": self.ambiguous,
            "web_score": self.web_score,
            "non_web_score": self.non_web_score,
            "signals": self.signals,
        }


def classify_content_origin(book: dict, *, text_signals: dict | None = None) -> OriginResult:
    """Classify a book as web_novel / non_web_novel / unknown with deterministic rules."""
    metadata = _parse_metadata(book)
    signals = _merge_signals(metadata, text_signals)
    fmt = str(book.get("format") or "").lower()
    title = str(book.get("title") or "")
    author = str(book.get("author") or "")
    intro = str(book.get("intro") or "")
    category = str(book.get("category") or "")
    file_path = str(book.get("file_path") or "")
    source_path = str(book.get("source_path") or "")
    path_text = f"{file_path} {source_path}"
    lower_path = path_text.casefold()
    word_count = int(book.get("word_count") or 0)
    subjects = [str(s) for s in (_as_list(book.get("subjects")) or _as_list(metadata.get("subjects"))) if str(s).strip()]
    filename_tags = [str(s) for s in (_as_list(book.get("filename_tags")) or _as_list(metadata.get("filename_tags"))) if str(s).strip()]
    path_hints_list = _as_list(book.get("path_hints"))

    web_reasons: list[tuple[str, float]] = []
    nonweb_reasons: list[tuple[str, float]] = []

    def add_web(reason: str, points: float) -> None:
        if points > 0:
            web_reasons.append((reason, float(points)))

    def add_nonweb(reason: str, points: float) -> None:
        if points > 0:
            nonweb_reasons.append((reason, float(points)))

    # Filename / directory web production cues.
    path_cues = [
        ("精校", 4), ("校对", 3), ("整理版", 3), ("全本", 3), ("完结", 2),
        ("完本", 2), ("男频", 2), ("女频", 2), ("书单", 2), ("爆款", 2),
        ("新文", 2), ("VIP", 2), ("起点", 4), ("晋江", 4), ("番茄", 4),
        ("笔趣阁", 4), ("阅文", 4), ("掌阅", 2), ("七猫", 3), ("下载", 1),
        ("番外", 1), ("合集", 1), ("微信热门", 2),
    ]
    cue_points = 0.0
    cue_hits: list[str] = []
    for cue, points in path_cues:
        if cue.casefold() in lower_path:
            cue_points += points
            cue_hits.append(cue)
    if cue_points:
        add_web("filename_cues:" + ",".join(cue_hits[:8]), min(cue_points, 10.0))
    if re.search(r"作者\s*[:：_]", path_text):
        add_web("filename_author_marker", 2.0)
    if "txt" in lower_path:
        add_web("filename_txt", 1.0)
    for hint in filename_tags + path_hints_list:
        if any(cue in str(hint) for cue in ("精校", "全本", "完结", "起点", "晋江", "男频", "女频", "VIP")):
            add_web("path_hint:" + str(hint)[:24], 2.0)
            break

    if fmt == "txt":
        add_web("format_txt", 1.0)
    elif fmt in ("epub", "mobi", "azw3", "pdf"):
        if fmt == "mobi" and metadata.get("original_extension") not in ("", ".mobi", ".azw3"):
            add_web("converted_mobi", 1.0)

    # Text probe signals.
    headings = int(signals.get("chapter_headings") or 0)
    if signals.get("chapter_pattern"):
        add_web("serial_chapter_pattern", 4.0 if headings < 8 else 5.0)
    web_markers = list(signals.get("web_markers") or [])
    if web_markers:
        add_web("text_web_markers:" + ",".join(web_markers[:4]), 3.0)
        if any(m in _WEB_SITE_MARKERS for m in web_markers):
            add_web("text_web_site", 1.0)
    nonweb_markers = list(signals.get("nonweb_markers") or [])
    if nonweb_markers:
        add_nonweb("text_nonweb_markers:" + ",".join(nonweb_markers[:4]), 3.0)
    parsed_tags = list(signals.get("tags") or [])
    if parsed_tags:
        add_web("parsed_web_tags", 2.0)

    # E-book metadata signals.
    publisher = str(metadata.get("publisher") or "").strip()
    if publisher:
        plower = publisher.casefold()
        if any(h.casefold() in plower for h in _WEB_PUBLISHER_HINTS):
            add_web("publisher:" + publisher[:24], 3.0)
        elif any(h.casefold() in plower for h in _NONWEB_PUBLISHER_HINTS):
            add_nonweb("publisher:" + publisher[:24], 5.0)
        else:
            add_nonweb("publisher_other:" + publisher[:24], 2.0)
    identifier = str(metadata.get("identifier") or "").strip()
    is_isbn13, is_isbn10 = _looks_like_isbn(identifier)
    if is_isbn13:
        add_nonweb("isbn13", 5.0)
    elif is_isbn10:
        add_nonweb("isbn10_or_asin", 3.0)
    elif identifier:
        ilower = identifier.casefold()
        if any(h.casefold() in ilower for h in ("douban", "net", "com/", "http")):
            add_web("ebook_web_id", 1.0)
    language = str(metadata.get("language") or "").strip().casefold()
    if language and not language.startswith(("zh", "chi", "zho", "cmn")):
        if language.startswith(_FOREIGN_LANG_PREFIXES):
            add_nonweb("foreign_language:" + language[:12], 4.0)
    if subjects:
        add_nonweb("subjects", 3.0)
        nonweb_subject_terms = (
            "文学", "名著", "传记", "历史", "哲学", "宗教", "科普", "教材",
            "教育", "心理", "经济", "管理", "社会", "艺术", "诗歌", "散文",
            "翻译", "经典", "儿童", "外语", "工具书", "少儿",
        )
        if any(term in " ".join(subjects) for term in nonweb_subject_terms):
            add_nonweb("subjects_nonfiction", 2.0)
    if str(metadata.get("series") or "").strip():
        add_nonweb("series_metadata", 1.0)

    # Title / author cues.
    if author.strip().casefold() not in _MISSING_AUTHORS and author.strip():
        if not re.search(r"[\u3400-\u9fff]", author):
            add_nonweb("foreign_author", 2.0)
        elif _FOREIGN_AUTHOR_RE.search(author):
            add_nonweb("translated_author", 3.0)
    if re.search(r"(?:译注|全译|译本|原著|作者简介|内容简介|图书在版编目)", intro):
        add_nonweb("intro_publishing_marks", 1.0)
    if re.search(r"(?:史记|红楼梦|西游记|水浒传|三国演义|聊斋志异|儒林外史|呐喊|朝花夕拾|骆驼祥子|边城|围城|活着|平凡的世界|百年孤独|战争与和平|罪与罚|傲慢与偏见|简爱|呼啸山庄|老人与海|小王子|1984|动物农场|局外人)", title):
        add_nonweb("classic_title", 2.0)
    if re.search(r"^(?:[（(](?:英|美|法|德|日|俄)[）)])?(?:.{0,12})(?:译|全集|文集|选集)$", title):
        add_nonweb("translated_title", 1.0)
    if author.strip() in _CLASSIC_AUTHORS:
        add_nonweb("classic_author", 3.0)
    if any(title.strip().startswith(cue) for cue in _CLASSIC_TITLE_CUES):
        add_nonweb("classic_title", 4.0)
    if word_count:
        if word_count >= 800_000:
            add_web("long_word_count", 3.0)
        elif word_count >= 300_000:
            add_web("medium_word_count", 2.0)
        elif word_count >= 100_000:
            add_web("short_web_length", 1.0)
        if fmt in ("epub", "mobi", "azw3", "pdf") and word_count <= 30_000:
            add_nonweb("short_ebook_length", 1.0)

    # Genre taxonomy signal.
    if category:
        if category in _NONWEB_CATEGORIES:
            add_nonweb("category:" + category, 3.0)
        elif category in _WEB_HISTORY_CATEGORIES:
            add_web("category:" + category, 2.0)
        elif category.split("/", 1)[0] in _WEB_CATEGORY_ROOTS:
            add_web("category:" + category, 2.0)
        elif category.startswith("历史/"):
            add_web("category:" + category, 1.0)
        elif category.startswith("现实/") and any(c in category for c in ("青春文学", "生活百态")):
            add_web("category:" + category, 1.0)

    web_score = round(sum(p for _, p in web_reasons), 3)
    non_web_score = round(sum(p for _, p in nonweb_reasons), 3)
    net = round(web_score - non_web_score, 3)
    if web_score == 0 and non_web_score == 0:
        origin = UNKNOWN_ORIGIN
        ambiguous = True
    elif net >= 3:
        origin = WEB_NOVEL
        ambiguous = False
    elif net <= -3:
        origin = NON_WEB_NOVEL
        ambiguous = False
    elif net > 0:
        origin = WEB_NOVEL
        ambiguous = True
    elif net < 0:
        origin = NON_WEB_NOVEL
        ambiguous = True
    else:
        origin = UNKNOWN_ORIGIN
        ambiguous = True
    return OriginResult(
        content_origin=origin,
        content_origin_source="rules",
        confidence=abs(net),
        ambiguous=ambiguous,
        web_score=web_score,
        non_web_score=non_web_score,
        signals={
            "web": web_reasons[:16],
            "non_web": nonweb_reasons[:16],
            "chapter_headings": headings,
            "tags": parsed_tags[:10],
            "web_markers": web_markers[:6],
            "nonweb_markers": nonweb_markers[:6],
        },
    )


_TITLE_GENRE_KEYWORDS = {
    "仙侠/幻想修仙": ("修仙", "修真", "飞仙", "剑仙", "仙帝", "仙尊", "仙王", "仙君", "仙界", "飞升", "渡劫", "元婴", "筑基", "金丹", "练气", "炼丹", "丹道", "符箓", "阵法", "宗门", "问道", "成仙", "凡人修仙"),
    "仙侠/古典仙侠": ("古典仙侠", "蜀山", "剑宗", "玄门", "道门"),
    "玄幻/东方玄幻": ("神帝", "神王", "武帝", "武神", "战神", "杀神", "至尊", "主宰", "无敌", "斗罗", "魂师", "武魂", "斗气", "异火", "灵气复苏", "玄幻", "东方玄幻", "神魔", "妖魔", "洪荒", "封神", "西游", "天庭", "神话"),
    "玄幻/异世大陆": ("异世", "异界", "转生异界", "领主", "领地"),
    "玄幻/西方奇幻": ("西方奇幻", "魔法", "巫师", "法师", "骑士", "精灵", "矮人", "兽人", "龙族", "魔王", "勇者", "大法师", "奥术"),
    "玄幻/高武世界": ("高武", "武道", "武学", "大宗师", "练武", "武者"),
    "武侠/传统武侠": ("武侠", "江湖", "武林", "门派", "帮派", "剑客", "刀客", "侠客", "大侠", "镖局", "掌门", "轻功", "内力"),
    "武侠/国术武侠": ("国术", "武术", "拳法", "形意", "太极", "八极", "咏春", "八卦掌"),
    "都市/都市生活": ("都市", "神豪", "赘婿", "校花", "校草", "美食", "神医", "兵王", "总裁", "豪门", "千金", "大小姐", "年代", "军嫂", "官场", "仕途"),
    "都市/都市异能": ("异能", "超能力", "觉醒", "透视", "鉴宝", "都市修仙", "医仙", "毒医", "相师", "风水", "玄学", "算命", "中医"),
    "都市/青春校园": ("校园", "青春", "大学", "高中", "同桌", "学霸", "学渣", "初恋", "暗恋", "校霸", "学神", "竹马", "青梅"),
    "都市/娱乐明星": ("娱乐圈", "明星", "影帝", "影后", "导演", "演员", "歌手", "选秀", "综艺", "主播", "网红", "娱乐"),
    "都市/商战职场": ("商战", "职场", "创业", "投资", "金融", "地产", "律师", "法官", "秘书"),
    "都市/豪门世家": ("豪门", "世家", "财阀", "继承人", "千金"),
    "历史/秦汉三国": ("三国", "大秦", "大汉", "秦朝", "汉朝", "秦皇", "汉武"),
    "历史/两宋元明": ("大宋", "宋朝", "北宋", "南宋", "大明", "明朝", "元朝", "万历", "嘉靖", "崇祯", "锦衣卫"),
    "历史/穿越历史": ("穿越历史", "穿越古代", "回到明朝", "回到宋朝", "回到唐朝", "回到古代", "权臣", "辅佐", "夺嫡"),
    "历史/架空历史": ("架空历史", "架空王朝", "虚构王朝", "争霸", "问鼎", "权谋"),
    "军事/历史军事": ("军事", "军旅", "战争", "抗战", "抗日", "烽火", "特种兵", "兵王", "狙击手", "间谍", "特工", "谍战"),
    "科幻/科幻末世": ("末世", "末日", "丧尸", "废土", "灾变", "冰河", "病毒"),
    "科幻/星际文明": ("星际", "宇宙", "飞船", "银河", "星海", "星球", "太空", "机甲"),
    "科幻/赛博朋克": ("赛博", "义体", "黑客", "霓虹"),
    "科幻/时空穿梭": ("时空", "穿梭", "平行世界"),
    "悬疑/灵异鬼怪": ("灵异", "鬼怪", "阴阳", "风水", "道士", "僵尸", "妖怪", "捉鬼", "驱魔"),
    "悬疑/民俗恐怖": ("民俗", "恐怖", "惊悚", "诡异", "怪谈", "邪灵"),
    "悬疑/悬疑推理": ("悬疑", "推理", "侦探", "凶手", "谋杀", "谜案", "诡案"),
    "悬疑/刑事侦查": ("刑警", "刑侦", "法医", "破案", "警察", "警探", "重案"),
    "悬疑/探险解密": ("探险", "盗墓", "古墓", "寻宝", "解密", "考古"),
    "游戏/虚拟网游": ("网游", "游戏", "虚拟", "副本", "公会", "玩家", "电竞", "战队", "职业选手"),
    "体育/篮球": ("篮球", "NBA", "CBA", "扣篮", "灌篮"),
    "体育/足球": ("足球", "世界杯", "英超", "西甲", "射门"),
    "诸天无限/无限流": ("无限流", "诸天", "位面", "主神", "轮回世界"),
    "诸天无限/综漫": ("综漫", "二次元", "动漫", "同人"),
    "轻小说/异世界": ("轻小说", "异世界", "转生"),
    "轻小说/二次元": ("二次元", "动漫"),
    "言情/现代言情": ("婚恋", "情有独钟", "甜文", "欢喜冤家", "边缘恋歌", "军婚", "虐恋", "先婚后爱", "现代言情", "现言", "都市爱情"),
    "言情/穿越重生": ("穿越", "重生", "穿书", "快穿", "空间", "种田", "神医嫡女", "毒妃"),
    "言情/古代言情": ("古代言情", "古言", "王妃", "嫡女", "庶女", "侯府", "将军夫人", "皇后", "贵妃", "嫡妃", "医妃"),
    "言情/豪门总裁": ("豪门总裁", "总裁", "契约", "替身", "隐婚", "萌宝", "娇妻"),
    "言情/宫斗宅斗": ("宫斗", "宅斗", "后宫", "宅门", "嫡庶", "皇妃", "皇后"),
    "言情/青春甜宠": ("青春甜宠", "甜宠", "校园爱情"),
    "现实/青春文学": ("青春文学", "成长", "少年"),
    "现实/生活百态": ("生活百态", "家庭", "婚姻", "婆媳", "亲情"),
    "其他/诗歌": ("诗集", "诗歌", "诗词"),
    "其他/散文随笔": ("散文", "随笔", "杂文"),
    "其他/文学名著": ("名著", "经典文学"),
}

_TAG_GENRE_MAP = {
    "都市情缘": "言情/现代言情",
    "婚恋": "言情/现代言情",
    "情有独钟": "言情/现代言情",
    "甜文": "言情/现代言情",
    "欢喜冤家": "言情/现代言情",
    "边缘恋歌": "言情/现代言情",
    "军婚": "言情/现代言情",
    "现代重生": "言情/穿越重生",
    "虐恋": "言情/现代言情",
    "年下": "言情/现代言情",
    "婆媳": "现实/婚姻家庭",
    "职场": "都市/商战职场",
    "复仇": "悬疑/悬疑推理",
    "美男": "言情/古代言情",
    "权谋": "历史/架空历史",
    "帝王": "历史/两宋元明",
    "宫廷": "言情/宫斗宅斗",
    "宫斗": "言情/宫斗宅斗",
    "宅斗": "言情/宫斗宅斗",
    "豪门": "言情/豪门总裁",
    "娱乐圈": "都市/娱乐明星",
    "娱乐明星": "都市/娱乐明星",
    "校园": "都市/青春校园",
    "谍战特工": "军事/历史军事",
    "虚拟网游": "游戏/虚拟网游",
    "游戏生涯": "游戏/虚拟网游",
    "奇幻修真": "仙侠/幻想修仙",
    "灵异神怪": "悬疑/灵异鬼怪",
    "穿越历史": "历史/穿越历史",
    "古武机甲": "科幻/古武机甲",
    "悬疑探险": "悬疑/探险解密",
    "东方玄幻": "玄幻/东方玄幻",
    "异世大陆": "玄幻/异世大陆",
    "西方奇幻": "玄幻/西方奇幻",
    "古典仙侠": "仙侠/古典仙侠",
    "都市异能": "都市/都市异能",
    "都市生活": "都市/都市生活",
    "现代都市": "都市/都市生活",
    "灵异小说": "悬疑/灵异鬼怪",
    "烧脑": "悬疑/悬疑推理",
    "男主向": "都市/都市生活",
    "女主": "言情/现代言情",
}

_TEXT_STOP_KEYWORDS = set(
    "都市生活 都市 校园 生活 日常 故事 世界 时间 自己 问题 事情 时候 东西 地方 可以 不是 知道 起来 出来 看到 已经 这个 那个 因为 所以 但是 如果 然后 现在 一个 什么 他们 我们 你们 没有 开始 继续 突然 发现 觉得 似乎 仿佛 好像 只是 还是 就是 或者 而且 不过 虽然 这样 那样 一样 一些 很多 许多 非常 十分 特别 真正 完全 全部 所有 有些 这些 那些 为什么 怎么样 哪里 这里 那里 此时 这时 那时 当天 今天 明天 昨天 今年 去年 明年 早上 晚上 中午 下午 上午 之后 之前 以后 以前 里面 外面 上面 下面 前面 后面 中间 旁边 附近 周围 家里 房间 门口 路上 身上 手里 心里 眼里 脸上 头上 口中 声音 目光 脸色 笑容 身体 力量 速度 空间 能力 情况 结果 原因 办法 方式 答案 机会 希望 梦想 目标 计划 任务 系统 游戏 玩家 副本 装备 属性 技能 等级 经验 金钱 金币 城市 国家 世界 大陆 帝国 王朝 皇帝 将军 士兵 军队 战争 战斗 敌人 朋友 兄弟 姐妹 父亲 母亲 哥哥 姐姐 弟弟 妹妹 老师 同学 学生 医生 护士 警察 记者 律师 演员 导演 歌手 作家 作者 读者 主人 公主 王子 国王 女王 小姐 少爷 夫人 太太 老爷 管家 仆人 太监 宫女 妃子 皇后 元帅 首领 帮主 掌门 长老 弟子 师傅 徒弟 师兄 师姐 师弟 师妹 对手 英雄 反派 主角 配角 路人 少女 少年 女子 男子 女孩 男孩 女人 男人 老人 孩子 家人 亲人 爱情 感情 友情 亲情 婚姻 结婚 离婚 恋爱 喜欢 生死 死亡 生命 鲜血 尸体 灵魂 鬼魂 神仙 妖怪 魔鬼 天使 恶魔 魔法 法术 仙术 武功 内力 真气 灵气 元力 斗气 魂力 精神力 神识 法宝 法器 丹药 药材 灵石 银两 铜钱 王爷 世子 公子 丫鬟 侍卫 护卫 杀手 刺客 佣兵 冒险者 公会 商会 家族 宗门 门派 帮派 势力 联盟 王国 小镇 村庄 山林 森林 沙漠 海洋 天空 星空 宇宙 星球 位面 轮回 重生 穿越 转世 夺舍 奖励 惩罚 签到 兑换 抽奖 商城 背包 宠物 坐骑 灵宠 妖兽 魔兽 神兽 仙兽 修士 修真者 修仙者 武者 魔法师 战士 骑士 法师 牧师 盗贼 弓手 猎人 德鲁伊 萨满 术士 圣骑士 龙族 精灵 矮人 兽人 魔族 人族 神族 妖族 鬼族 巫族 血族 狼人 吸血鬼 僵尸 丧尸 亡灵 骷髅 恶魔 神明 仙帝 仙尊 仙王 仙君 仙人 仙子 仙女 妖帝 妖王 妖皇 魔王 魔帝 魔尊 武帝 武神 剑仙 剑神 剑圣 剑尊 刀皇 枪神 神医 医仙 毒医 兵王 战神 杀神 邪神 死神 厨神 食神 书神 画神 琴仙 乐仙 诗仙 酒仙 赌神 车神 股神 首富 神豪 总裁 豪门 世家 千金 大小姐 校花 校草 学霸 学渣 校长 警花 警探 侦探 法医 律师 法官 检察官 主播 网红 明星 影帝 影后 综艺 制片人 经纪人 助理 秘书 老板 员工 同事 上司 下属 客户 合作 竞争 商业 企业 集团 工厂 店铺 超市 酒店 餐厅 服务员 厨师 司机 农民 工人 军人 特种兵 狙击手 间谍 特工 保镖 保安 快递员 外卖员 程序员 工程师 设计师 科学家 教授 博士 研究生 大学生 高中生 初中生 小学生 幼儿园".split()
)


def build_category_keyword_index(taxonomy) -> list[tuple[str, tuple[str, ...]]]:
    cached = getattr(taxonomy, "_content_origin_keywords", None)
    if cached is not None:
        return cached
    mapping: dict[str, set[str]] = {}
    for rule in getattr(taxonomy, "rules", []) or []:
        category = str(rule.get("category") or "")
        if not category:
            continue
        for kw in rule.get("keywords") or []:
            kw = str(kw).strip()
            if len(kw) < 2 or kw in _TEXT_STOP_KEYWORDS:
                continue
            if re.fullmatch(r"[A-Za-z0-9]+", kw) and len(kw) < 3:
                continue
            mapping.setdefault(kw, set()).add(category)
    index = [(kw, tuple(sorted(cats))) for kw, cats in mapping.items()]
    taxonomy._content_origin_keywords = index
    return index


def suggest_category(taxonomy, book: dict, *, text_signals: dict | None = None) -> tuple[str | None, dict]:
    """Refine an otherwise unclassified book using title/tag cues and compact text keyword counts."""
    metadata = _parse_metadata(book)
    signals = _merge_signals(metadata, text_signals)
    title = str(book.get("title") or "")
    author = str(book.get("author") or "")
    intro = str(book.get("intro") or "")
    subjects = [str(s) for s in (_as_list(book.get("subjects")) or _as_list(metadata.get("subjects"))) if str(s).strip()]
    filename_tags = [str(s) for s in (_as_list(book.get("filename_tags")) or _as_list(metadata.get("filename_tags"))) if str(s).strip()]
    parsed_tags = [str(s) for s in signals.get("tags", []) if str(s).strip()]
    path_hints_list = _as_list(book.get("path_hints"))
    scores: dict[str, float] = {}
    matched: dict[str, list[str]] = {}
    strong: set[str] = set()

    def add(category: str, points: float, term: str, is_strong: bool = False) -> None:
        scores[category] = scores.get(category, 0.0) + points
        bucket = matched.setdefault(category, [])
        if term and term not in bucket:
            bucket.append(term)
        if is_strong:
            strong.add(category)

    title_cf = title.casefold()
    for category, keywords in _TITLE_GENRE_KEYWORDS.items():
        for kw in keywords:
            if kw.casefold() in title_cf:
                add(category, 8.0 + min(len(kw), 4), kw, True)

    tokens: list[str] = []
    for item in [*parsed_tags, *filename_tags, *path_hints_list]:
        tokens.extend(part for part in _TAG_SPLIT_RE.split(str(item)) if part)
    for token in tokens:
        for tag_key, category in _TAG_GENRE_MAP.items():
            if tag_key == token or tag_key in token:
                add(category, 10.0, tag_key, True)

    keyword_counts = signals.get("keyword_counts") if isinstance(signals.get("keyword_counts"), dict) else {}
    for kw, cats in build_category_keyword_index(taxonomy):
        count = int(keyword_counts.get(kw) or 0)
        if count <= 0:
            continue
        if kw in _TEXT_STOP_KEYWORDS and count < 2:
            continue
        if len(kw) <= 2 and count < 2:
            continue
        weight = 1.0 if len(kw) <= 2 else 1.5 if len(kw) == 3 else 2.5
        points = min(count, 4) * weight
        for category in cats:
            add(category, points, kw)

    if not scores:
        return None, {}
    ranked = sorted(scores.items(), key=lambda item: (-item[1], item[0]))
    top_category, top_score = ranked[0]
    second_score = ranked[1][1] if len(ranked) > 1 else 0.0
    if top_score < 8.0:
        return None, {"scores": ranked[:3]}
    if top_category not in strong:
        if top_score < 10.0 or len(matched.get(top_category, [])) < 2:
            return None, {"scores": ranked[:3]}
        if top_score - second_score < 2.0:
            return None, {"scores": ranked[:3]}
    elif top_score - second_score < 1.0 and len(ranked) > 1:
        return None, {"scores": ranked[:3]}
    return top_category, {
        "source": "rules",
        "score": round(top_score, 2),
        "matched": matched.get(top_category, [])[:8],
    }
