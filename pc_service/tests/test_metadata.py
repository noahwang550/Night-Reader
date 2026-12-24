from __future__ import annotations

from pathlib import Path

from conftest import (
    PNG_BYTES,
    make_cbz,
    make_docx,
    make_epub,
    make_fb2,
    make_mobi,
    make_txt,
)

from app.metadata import (
    extract_metadata,
    parse_filename,
    text_stats,
)


def test_text_stats_cjk_and_latin():
    stats = text_stats("你好世界 hello world 123")
    assert stats.word_count == 7  # 4 CJK chars + 3 latin/digit tokens
    assert stats.fingerprint is not None
    normalized = text_stats("你好，世界！\nHello   world 123")
    assert normalized.fingerprint == stats.fingerprint
    assert normalized.word_count == 7
    assert text_stats("……,,,   ").fingerprint is None
    assert text_stats("").word_count == 0


def test_text_stats_nfkc_and_cjk_extensions():
    # Full-width Latin/digits normalize to one token each; 〇 and Ext-B ideograph count as CJK chars.
    stats = text_stats("ＡＢＣ　１２３ 〇 𠀀")
    assert stats.word_count == 4
    assert text_stats("𠀀").word_count == 1
    assert text_stats("ＡＢＣ　１２３").word_count == 2


def test_parse_filename_tags_status_author():
    result = parse_filename(Path("《斗破苍穹》作者：天蚕土豆 [完结] [玄幻].txt"), known_terms={"玄幻"})
    assert result["title"] == "斗破苍穹"
    assert result["author"] == "天蚕土豆"
    assert result["status"] == "completed"
    assert "玄幻" in result["tags"]

    result2 = parse_filename(Path("我的小说 - 张三（连载中）.epub"))
    assert result2["title"] == "我的小说"
    assert result2["author"] == "张三"
    assert result2["status"] == "serializing"

    result3 = parse_filename(Path("未完结的坑.txt"))
    assert result3["status"] == "serializing"


def test_txt_gbk_head_metadata_sidecar_cover(tmp_path: Path):
    book = tmp_path / "原文件名.txt"
    text = "书名：青云之路\n作者：李四\n简介：少年踏上修行路。\n\n第一章\n天地玄黄，宇宙洪荒。Hello 123。"
    make_txt(book, text, encoding="gbk")
    # Sidecar cover with png bytes; sniffed by content.
    (tmp_path / "原文件名.jpg").write_bytes(PNG_BYTES)

    meta = extract_metadata(book, "txt")
    assert meta.title == "青云之路"
    assert meta.author == "李四"
    assert "少年踏上修行路" in meta.intro
    assert meta.cover == PNG_BYTES
    assert meta.cover_ext == "png"
    assert meta.word_count > 0
    assert meta.text_fingerprint
    assert meta.metadata["word_count_source"] == "txt_text"


def test_epub_metadata_cover_description_subjects_status(tmp_path: Path):
    book = make_epub(
        tmp_path / "epubbook.epub",
        title="星海征途",
        author="王五",
        description="<p>一段星际冒险。</p>",
        subjects=["科幻", "星际文明"],
        status_meta="completed",
    )
    meta = extract_metadata(book, "epub")
    assert meta.title == "星海征途"
    assert meta.author == "王五"
    assert "一段星际冒险" in meta.intro
    assert meta.cover == PNG_BYTES
    assert meta.cover_ext == "png"
    assert "科幻" in meta.tags and "星际文明" in meta.tags
    assert meta.status == "completed"
    assert meta.metadata["status_hints"]
    assert meta.metadata["language"] == "zh-CN"
    assert meta.metadata["publisher"] == "测试出版社"
    # Navigation document must not leak into content text.
    assert "目录导航不应计入正文" not in str(meta.metadata)


def test_epub_and_txt_same_text_fingerprint(tmp_path: Path):
    title = "同书异格式"
    body = "第一章 起点\n同样的正文内容。Hello world 123。\n第二章 终点\n另一段正文。"
    epub = make_epub(tmp_path / "a.epub", title=title, text=body)
    txt = make_txt(tmp_path / "a.txt", title + "\n" + body)
    m_epub = extract_metadata(epub, "epub")
    m_txt = extract_metadata(txt, "txt")
    assert m_epub.text_fingerprint == m_txt.text_fingerprint
    assert m_epub.word_count == m_txt.word_count


def test_cbz_comic_metadata(tmp_path: Path):
    book = make_cbz(tmp_path / "漫画.cbz", title="热血冒险")
    meta = extract_metadata(book, "cbz")
    assert meta.title == "热血冒险"
    assert meta.author == "漫画作者"
    assert "漫画简介" in meta.intro
    assert meta.cover == PNG_BYTES
    assert meta.metadata["page_count"] == 2
    assert meta.word_count == 0
    assert "冒险" in meta.tags


def test_docx_metadata_and_text(tmp_path: Path):
    book = make_docx(tmp_path / "doc.docx", text="这是 DOCX 正文，测试 123。")
    meta = extract_metadata(book, "docx")
    assert meta.title == "DOCX 测试书"
    assert meta.author == "文档作者"
    assert "文档简介" in meta.intro
    assert meta.word_count > 0
    assert meta.text_fingerprint
    assert "系统" in meta.tags


def test_fb2_metadata_cover_and_text(tmp_path: Path):
    book = make_fb2(tmp_path / "fb2.fb2")
    meta = extract_metadata(book, "fb2")
    assert meta.title == "FB2 测试书"
    assert "作者" in meta.author
    assert meta.cover == PNG_BYTES
    assert meta.word_count > 0
    assert "sf_fantasy" in meta.tags


def test_mobi_exth_metadata(tmp_path: Path):
    book = make_mobi(tmp_path / "mobi.mobi")
    meta = extract_metadata(book, "mobi")
    assert meta.title == "MOBI 测试书"
    assert meta.author == "MOBI 作者"
    assert "MOBI 简介" in meta.intro
    assert "科幻" in meta.tags
    assert meta.word_count == 0


def test_mobi_garbage_falls_back_to_filename(tmp_path: Path):
    book = tmp_path / "《坏文件》作者：某人.mobi"
    book.write_bytes(b"not a real mobi file")
    meta = extract_metadata(book, "mobi")
    assert meta.title == "坏文件"
    assert meta.author == "某人"


def test_metadata_missing_file_raises(tmp_path: Path):
    import pytest

    with pytest.raises(FileNotFoundError):
        extract_metadata(tmp_path / "nope.epub", "epub")
