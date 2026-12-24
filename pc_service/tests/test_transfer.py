from __future__ import annotations

import hashlib
import html
import sqlite3
import time
import zipfile
from pathlib import Path
from urllib.parse import parse_qs, urlparse

from fastapi.testclient import TestClient

from app.config import Settings
from app.main import create_app
from app.transfer import (
    RangeNotSatisfiable,
    content_disposition,
    parse_range_header,
    sanitize_filename,
)
from conftest import calibre_cmd, make_mobi


def _setup_txt_library(client: TestClient, tmp_path: Path, content: str = "第一章 开始。\n这是测试正文，包含一些汉字和 English words。"):
    root = tmp_path / "lib"
    root.mkdir(exist_ok=True)
    book_file = root / "《测试书》作者：作者甲 [完结].txt"
    book_file.write_text(content, encoding="utf-8")
    r = client.post("/api/folders", json={"path": str(root)})
    assert r.status_code == 201, r.text
    r = client.post("/api/scan?sync=true")
    assert r.status_code == 200, r.text
    items = client.get("/api/books").json()["items"]
    book = next(b for b in items if b["title"] == "测试书")
    return book, book_file


def _create_token(client: TestClient, book_id: int):
    r = client.post(f"/api/books/{book_id}/transfer-token")
    assert r.status_code == 200, r.text
    return r.json()


def test_token_format_qr_page_and_deep_link(app_client: TestClient, tmp_path: Path):
    book, book_file = _setup_txt_library(app_client, tmp_path)
    data = _create_token(app_client, book["id"])

    token = data["token"]
    assert len(token) == 22  # 16 random bytes -> 128 bits -> 22 urlsafe chars
    assert all(c.isalnum() or c in "-_" for c in token)
    assert data["ttl_seconds"] == 300
    assert data["base_url"] == "http://192.168.1.50:8765"
    assert data["transfer_page_url"] == f"http://192.168.1.50:8765/t/{token}"
    assert data["api_url"] == f"http://192.168.1.50:8765/api/transfer/{token}"
    assert data["qr_url"] == f"/api/transfers/{token}/qr.svg"
    assert data["filename"] == "《测试书》作者作者甲 [完结].txt"
    assert data["size"] == book_file.stat().st_size
    assert data["sha256"] == hashlib.sha256(book_file.read_bytes()).hexdigest()
    assert data["converted"] is False

    # QR code is generated offline and served as SVG.
    qr = app_client.get(data["qr_url"])
    assert qr.status_code == 200
    assert "image/svg+xml" in qr.headers["content-type"]
    assert b"<svg" in qr.content

    # Deep link follows the agreed App protocol.
    parsed = urlparse(data["deep_link"])
    assert parsed.scheme == "nightreader"
    assert parsed.netloc == "receive"
    qs = parse_qs(parsed.query, keep_blank_values=True)
    assert qs["url"] == [data["api_url"]]
    assert qs["name"] == ["测试书"]
    assert qs["author"] == ["作者甲"]
    assert qs["size"] == [str(book_file.stat().st_size)]
    assert qs["sha256"] == [data["sha256"]]
    assert qs["intro"][0] == book["intro"]
    assert qs["wordCount"] == [str(book["word_count"])]
    assert qs["status"] == ["completed"]
    assert qs["category"] == [book["category"]]
    assert "tags" in qs
    assert list(qs.keys()) == [
        "url", "name", "author", "size", "sha256", "intro",
        "wordCount", "status", "category", "tags",
    ]
    # url parameter must be percent-encoded inside the deep link.
    assert "url=http%3A%2F%2F" in data["deep_link"]

    page = app_client.get(f"/t/{token}")
    assert page.status_code == 200
    assert "测试书" in page.text
    assert data["deep_link"] in html.unescape(page.text)
    assert f"/api/transfer/{token}" in page.text
    assert "用夜读打开" in page.text

    # Token is stored hashed, bound to the book, and not consumed by viewing the page.
    conn = sqlite3.connect(app_client.app.state.settings.db_path)
    rows = conn.execute("SELECT token_hash, book_id, expires_at, used_at FROM transfer_tokens").fetchall()
    conn.close()
    assert len(rows) == 1
    assert rows[0][0] == hashlib.sha256(token.encode()).hexdigest()
    assert rows[0][0] != token
    assert rows[0][1] == book["id"]
    assert rows[0][3] is None


def test_download_full_stream_and_one_time_token(app_client: TestClient, tmp_path: Path):
    book, book_file = _setup_txt_library(app_client, tmp_path)
    content = book_file.read_bytes()
    data = _create_token(app_client, book["id"])
    token = data["token"]

    resp = app_client.get(f"/api/transfer/{token}")
    assert resp.status_code == 200
    assert resp.content == content
    assert resp.headers["content-length"] == str(len(content))
    assert resp.headers["accept-ranges"] == "bytes"
    assert resp.headers["cache-control"] == "no-store"
    assert resp.headers["x-content-type-options"] == "nosniff"
    cd = resp.headers["content-disposition"]
    assert cd.startswith('attachment; filename="')
    assert "filename*=UTF-8''" in cd
    assert "\r" not in cd and "\n" not in cd

    # Second download fails: one-time token.
    again = app_client.get(f"/api/transfer/{token}")
    assert again.status_code == 410
    assert again.json()["error"] == "token_used"
    page = app_client.get(f"/t/{token}")
    assert page.status_code == 410

    missing = app_client.get("/api/transfer/" + "A" * 22)
    assert missing.status_code == 404
    assert missing.json()["error"] == "token_not_found"


def test_range_requests_and_416(app_client: TestClient, tmp_path: Path):
    book, book_file = _setup_txt_library(app_client, tmp_path)
    content = book_file.read_bytes()
    assert len(content) > 10

    token = _create_token(app_client, book["id"])["token"]
    r = app_client.get(f"/api/transfer/{token}", headers={"Range": "bytes=2-6"})
    assert r.status_code == 206
    assert r.content == content[2:7]
    assert r.headers["content-range"] == f"bytes 2-6/{len(content)}"
    assert r.headers["content-length"] == "5"
    assert r.headers["accept-ranges"] == "bytes"
    assert app_client.get(f"/api/transfer/{token}").status_code == 410

    token = _create_token(app_client, book["id"])["token"]
    r = app_client.get(f"/api/transfer/{token}", headers={"Range": "bytes=-5"})
    assert r.status_code == 206
    assert r.content == content[-5:]
    assert r.headers["content-range"] == f"bytes {len(content) - 5}-{len(content) - 1}/{len(content)}"

    token = _create_token(app_client, book["id"])["token"]
    r = app_client.get(f"/api/transfer/{token}", headers={"Range": "bytes=3-99999"})
    assert r.status_code == 206
    assert r.content == content[3:]

    # Invalid range: 416 and token stays unused.
    token = _create_token(app_client, book["id"])["token"]
    r = app_client.get(f"/api/transfer/{token}", headers={"Range": "bytes=999999-"})
    assert r.status_code == 416
    assert r.headers["content-range"] == f"bytes */{len(content)}"
    # Multi-range unsupported -> 416.
    r = app_client.get(f"/api/transfer/{token}", headers={"Range": "bytes=0-1,3-4"})
    assert r.status_code == 416
    ok = app_client.get(f"/api/transfer/{token}")
    assert ok.status_code == 200
    assert ok.content == content


def test_range_parser_and_filename_sanitizer_units():
    assert parse_range_header(None, 10) is None
    assert parse_range_header("bytes=0-0", 10) == (0, 0)
    assert parse_range_header("bytes=5-", 10) == (5, 9)
    assert parse_range_header("bytes=-20", 10) == (0, 9)
    for bad in ("items=0-1", "bytes=10-", "bytes=5-2", "bytes=-0", "bytes=0-1,2-3", "bytes=abc"):
        try:
            parse_range_header(bad, 10)
            raise AssertionError(f"should reject {bad}")
        except RangeNotSatisfiable as exc:
            assert exc.size == 10

    assert sanitize_filename("../../evil\r\n.txt") == "evil.txt"
    assert sanitize_filename('a/b\\c<d>:"|?*.epub') == "cd.epub"
    assert sanitize_filename("CON.txt") == "_CON.txt"
    assert sanitize_filename("  ..  ") == "book"
    assert sanitize_filename("") == "book"
    long_name = sanitize_filename("长" * 300 + ".txt")
    assert len(long_name) <= 150
    assert long_name.endswith(".txt")
    cd = content_disposition("中文书名.epub")
    assert "filename*=UTF-8''%E4%B8%AD%E6%96%87%E4%B9%A6%E5%90%8D.epub" in cd
    assert "\n" not in cd
