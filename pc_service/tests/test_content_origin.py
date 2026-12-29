from __future__ import annotations

import json
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

import app.ai as ai_module
from app.config import Settings
from app.content_origin import (
    NON_WEB_NOVEL,
    UNKNOWN_ORIGIN,
    WEB_NOVEL,
    classify_content_origin,
    extract_text_signals,
    suggest_category,
)
from app.db import Database, utcnow_iso
from app.enrich import enrich_library
from app.storage import put_blob
from app.taxonomy import Taxonomy

REPO_ROOT = Path(__file__).resolve().parents[2]
TAXONOMY_PATH = REPO_ROOT / "shared" / "taxonomy" / "book_taxonomy.json"


def _taxonomy() -> Taxonomy:
    return Taxonomy.load(TAXONOMY_PATH)


def _insert_book(
    conn,
    *,
    title: str,
    author: str = "",
    fmt: str = "txt",
    path: str,
    intro: str = "",
    word_count: int = 0,
    category: str = "未分类",
    category_source: str = "default",
    metadata: dict | None = None,
    sha: str = "",
    content_origin: str = "unknown",
    content_origin_source: str = "default",
) -> int:
    now = utcnow_iso()
    cur = conn.execute(
        """INSERT INTO books (title, author, intro, format, file_path, source_path, sha256,
               word_count, category, category_source, content_origin, content_origin_source,
               metadata, created_at, updated_at)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
        (
            title, author, intro, fmt, path, path, sha,
            word_count, category, category_source, content_origin, content_origin_source,
            json.dumps(metadata or {}, ensure_ascii=False), now, now,
        ),
    )
    return int(cur.lastrowid)


def _attach_text_blob(conn, path: Path, text: str, fmt: str = "txt") -> tuple[str, dict]:
    blob = put_blob(conn, text.encode("utf-8"), fmt)
    return blob["hash"], {"storage_blob": blob["hash"], "has_text": True, "sniffed_format": fmt}


def test_extract_text_signals_detects_serial_patterns_and_tags():
    text = (
        "《测试书》作者：某某\n晋江VIP2020-01-01完结\n"
        "内容标签： 都市情缘 情有独钟 婚恋 甜文\n"
        "第1章 开始\n正文\n第2章 继续\n正文\n第3章 结束\n"
    )
    sig = extract_text_signals(text)
    assert sig["chapter_pattern"] is True
    assert sig["chapter_headings"] >= 3
    assert "晋江VIP" in sig["web_markers"]
    assert "都市情缘" in sig["tags"]
    assert sig["nonweb_markers"] == []


def test_origin_rules_web_nonweb_and_unknown():
    web = classify_content_origin(
        {
            "title": "一剑飞仙",
            "author": "流浪的蛤蟆",
            "format": "txt",
            "word_count": 1_800_000,
            "category": "仙侠/幻想修仙",
            "file_path": r"C:\book\精校完结6783部小说合集TXT\《一剑飞仙》【精校】作者：流浪的蛤蟆.txt",
            "metadata": {"storage_blob": "x"},
        },
        text_signals={"chapter_pattern": True, "chapter_headings": 3, "web_markers": ["内容标签"], "tags": ["古典仙侠"]},
    )
    assert web.content_origin == WEB_NOVEL
    assert web.ambiguous is False

    nonweb = classify_content_origin(
        {
            "title": "Nineteen Eighty-Four",
            "author": "George Orwell",
            "format": "epub",
            "word_count": 80_000,
            "category": "其他/文学名著",
            "metadata": {
                "publisher": "人民文学出版社",
                "identifier": "9787020002207",
                "language": "en",
                "subjects": ["文学", "小说"],
                "series": "世界文学名著",
            },
        }
    )
    assert nonweb.content_origin == NON_WEB_NOVEL
    assert any("isbn13" == reason for reason, _ in nonweb.signals["non_web"])

    classic = classify_content_origin(
        {
            "title": "射雕英雄传",
            "author": "金庸",
            "format": "mobi",
            "category": "武侠/传统武侠",
            "metadata": {},
        }
    )
    assert classic.content_origin == NON_WEB_NOVEL

    unknown = classify_content_origin(
        {"title": "无题", "author": "", "format": "txt", "word_count": 0, "metadata": {}}
    )
    assert unknown.content_origin in (WEB_NOVEL, UNKNOWN_ORIGIN)
    assert unknown.ambiguous is True


def test_suggest_category_refines_fallback_with_tags_title_and_text():
    tax = _taxonomy()
    tagged = suggest_category(
        tax,
        {"title": "随便一个名字", "author": "某作者", "metadata": {"filename_tags": []}},
        text_signals={"tags": ["都市情缘", "婚恋", "情有独钟", "甜文"], "keyword_counts": {}},
    )
    assert tagged[0] == "言情/现代言情"

    title_hit = suggest_category(
        tax,
        {"title": "星际飞船", "author": "", "metadata": {}},
        text_signals={"keyword_counts": {}},
    )
    assert title_hit[0] is not None

    text_hit = suggest_category(
        tax,
        {"title": "某本冷门书", "author": "", "metadata": {}},
        text_signals={
            "keyword_counts": {"元婴": 4, "金丹": 4, "修仙": 4, "渡劫": 4},
            "tags": [],
        },
    )
    assert text_hit[0] == "仙侠/幻想修仙"

    none_hit = suggest_category(
        tax,
        {"title": "完全无关的名字XYZ", "author": "", "metadata": {}},
        text_signals={"keyword_counts": {}},
    )
    assert none_hit[0] is None


def test_enrich_backfills_origin_and_categories_and_keeps_books(tmp_path: Path):
    settings = Settings(data_dir=tmp_path / "data")
    settings.ensure_dirs()
    db = Database(settings.db_path)
    db.init()
    tax = _taxonomy()
    with db.connect() as conn:
        sha1, meta1 = _attach_text_blob(
            conn,
            tmp_path / "a.txt",
            "《仙路》作者：某某\n内容标签： 古典仙侠 已完结\n第1章 开始\n正文\n第2章 继续\n正文\n",
        )
        web_id = _insert_book(
            conn,
            title="仙路",
            author="某某",
            path=r"C:\book\精校完结6783部小说合集TXT\《仙路》【精校】作者：某某.txt",
            word_count=500_000,
            category="其他",
            category_source="fallback",
            metadata={**meta1, "filename_tags": ["精校"]},
            sha=sha1,
        )
        nonweb_id = _insert_book(
            conn,
            title="西方名著",
            author="George Orwell",
            fmt="epub",
            path=r"C:\books\published\book.epub",
            word_count=90_000,
            metadata={
                "publisher": "人民文学出版社",
                "identifier": "9787020002207",
                "language": "en",
                "subjects": ["文学", "小说"],
            },
        )
        other_id = _insert_book(
            conn,
            title="完全无关书籍",
            author="",
            path=r"C:\books\misc\unknown.txt",
            metadata={},
        )
        conn.commit()
        stats = enrich_library(db, tax, settings)
        rows = {
            r["id"]: dict(r)
            for r in conn.execute("SELECT * FROM books").fetchall()
        }
    assert stats["books_checked"] == 3
    assert rows[web_id]["content_origin"] == WEB_NOVEL
    assert rows[nonweb_id]["content_origin"] == NON_WEB_NOVEL
    assert rows[other_id]["content_origin"] in (WEB_NOVEL, UNKNOWN_ORIGIN)
    assert stats["content_origin"][WEB_NOVEL] >= 1
    assert stats["content_origin"][NON_WEB_NOVEL] == 1
    assert sum(stats["content_origin"].values()) == 3
    assert stats["ai_status"] == "AI未配置"
    assert len(rows) == 3
    # category refinement reduced fallback
    assert rows[web_id]["category"] != "其他"
    assert stats["content_origin_filled"] == 3


def test_origin_ai_strict_json_validation_cache_and_fallback(tmp_path: Path, monkeypatch: pytest.MonkeyPatch):
    settings = Settings(data_dir=tmp_path / "data")
    settings.ensure_dirs()
    settings.ai_enabled = True
    settings.ai_base_url = "http://127.0.0.1:9/v1"
    settings.ai_api_key = "test-key"
    settings.ai_model = "test-model"
    db = Database(settings.db_path)
    db.init()
    tax = _taxonomy()
    secret = "SECRET_FULL_TEXT_SHOULD_NOT_BE_SENT"
    with db.connect() as conn:
        sha1, meta1 = _attach_text_blob(conn, tmp_path / "a.txt", secret)
        book_id = _insert_book(
            conn,
            title="无题小说",
            author="作者甲",
            path=r"C:\secret\path\book.txt",
            metadata=meta1,
            sha=sha1,
        )
        conn.execute(
            "UPDATE books SET category='其他', category_source='rules', category_locked=1 WHERE id=?",
            (book_id,),
        )
        conn.commit()
    calls: list[dict] = []

    def fake_post(url, headers, payload, timeout):
        calls.append({"url": url, "payload": payload})
        user = payload["messages"][1]["content"]
        return {"choices": [{"message": {"content": json.dumps({"content_origin": NON_WEB_NOVEL})}}]}

    monkeypatch.setattr(ai_module, "_post_json", fake_post)
    stats = enrich_library(db, tax, settings, use_ai=True, use_ai_origin=True, reclassify=True)
    assert stats["origin_ai_classified"] == 1
    assert len(calls) == 1
    serialized = json.dumps(calls[0]["payload"], ensure_ascii=False)
    assert secret not in serialized
    assert r"C:\secret\path" not in serialized
    with db.connect() as conn:
        row = dict(conn.execute("SELECT * FROM books WHERE id=?", (book_id,)).fetchone())
    assert row["content_origin"] == NON_WEB_NOVEL
    assert row["content_origin_source"] == "ai"
    assert row["content_origin_source"] != "default"

    # Second reclassify should use cache and not call the LLM again.
    stats2 = enrich_library(db, tax, settings, use_ai=True, use_ai_origin=True, reclassify=True)
    assert len(calls) == 1
    assert stats2["origin_ai_cache_hits"] == 1

    # Invalid JSON / invalid origin falls back to rules.
    with db.connect() as conn:
        sha2, meta2 = _attach_text_blob(conn, tmp_path / "b.txt", "普通内容")
        bad_id = _insert_book(
            conn,
            title="另一本无题",
            author="作者乙",
            path=r"C:\books\b.txt",
            metadata=meta2,
            sha=sha2,
        )
        conn.execute(
            "UPDATE books SET category='其他', category_source='rules', category_locked=1 WHERE id=?",
            (bad_id,),
        )
        conn.commit()
    bad_calls = []

    def bad_post(url, headers, payload, timeout):
        bad_calls.append(payload)
        return {"choices": [{"message": {"content": json.dumps({"content_origin": "definitely_not_valid"})}}]}

    monkeypatch.setattr(ai_module, "_post_json", bad_post)
    stats3 = enrich_library(db, tax, settings, use_ai=True, use_ai_origin=True, reclassify=True)
    assert len(bad_calls) == 1
    assert stats3["origin_ai_classified"] == 0
    with db.connect() as conn:
        row = dict(conn.execute("SELECT * FROM books WHERE id=?", (bad_id,)).fetchone())
    assert row["content_origin"] in (WEB_NOVEL, NON_WEB_NOVEL, UNKNOWN_ORIGIN)
    assert row["content_origin_source"] == "rules"


def test_reclassify_api_origin_filter_stats_and_ui(app_client: TestClient, settings: Settings, tmp_path: Path):
    db = Database(settings.db_path)
    with db.connect() as conn:
        sha1, meta1 = _attach_text_blob(
            conn,
            tmp_path / "web.txt",
            "《书名》作者：甲\n第一章 开始\n第二章 继续\n内容标签： 玄幻 已完结\n",
        )
        web_id = _insert_book(
            conn,
            title="网络书",
            author="甲",
            path=r"C:\book\精校完结\《网络书》作者：甲.txt",
            metadata={**meta1, "filename_tags": ["精校"]},
            sha=sha1,
        )
        nonweb_id = _insert_book(
            conn,
            title="非网书",
            author="Foreign Author",
            fmt="epub",
            path=r"C:\book\published\nonweb.epub",
            metadata={
                "publisher": "人民文学出版社",
                "identifier": "9787020002207",
                "subjects": ["文学"],
                "language": "en",
            },
        )
        conn.commit()
    resp = app_client.post("/api/library/reclassify?sync=true", json={"use_ai": False})
    assert resp.status_code == 200, resp.text
    body = resp.json()
    assert body["status"] == "completed"
    assert body["stats"]["content_origin"][WEB_NOVEL] >= 1
    status = app_client.get("/api/library/reclassify").json()
    assert status["status"] == "completed"

    stats = app_client.get("/api/stats").json()
    assert stats["by_content_origin"][WEB_NOVEL] >= 1
    assert stats["by_content_origin"][NON_WEB_NOVEL] >= 1

    web_list = app_client.get("/api/books?page_size=20&content_origin=web_novel").json()
    assert web_list["items"]
    assert all(item["content_origin"] == WEB_NOVEL for item in web_list["items"])
    detail = app_client.get(f"/api/books/{web_id}").json()
    assert detail["content_origin"] == WEB_NOVEL
    assert detail["content_origin_label"] == "网络小说"
    nonweb = app_client.get(f"/api/books/{nonweb_id}").json()
    assert nonweb["content_origin"] == NON_WEB_NOVEL

    tax_api = app_client.get("/api/taxonomy").json()
    assert WEB_NOVEL in tax_api["content_origins"]
    html = app_client.get("/").text
    assert "origin-filter-chips" in html
    assert "btn-reclassify" in html
    js = app_client.get("/static/core.js").text
    assert "originBadge" in js
    assert "content_origin" in js
