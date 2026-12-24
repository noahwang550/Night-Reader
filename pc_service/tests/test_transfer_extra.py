from __future__ import annotations

import hashlib
import sqlite3
import time
from pathlib import Path
from urllib.parse import parse_qs, urlparse

from fastapi.testclient import TestClient

from app.config import Settings
from app.main import create_app
from conftest import calibre_cmd, make_mobi
from test_transfer import _create_token, _setup_txt_library


def test_token_expiry_returns_410_everywhere(app_client: TestClient, tmp_path: Path):
    book, _ = _setup_txt_library(app_client, tmp_path)
    data = _create_token(app_client, book["id"])
    token = data["token"]
    db_path = app_client.app.state.settings.db_path
    conn = sqlite3.connect(db_path)
    conn.execute("UPDATE transfer_tokens SET expires_at = ?", (time.time() - 1,))
    conn.commit()
    conn.close()

    page = app_client.get(f"/t/{token}")
    assert page.status_code == 410
    assert "过期" in page.text
    dl = app_client.get(f"/api/transfer/{token}")
    assert dl.status_code == 410
    assert dl.json()["error"] == "token_expired"
    qr = app_client.get(f"/api/transfers/{token}/qr.svg")
    assert qr.status_code == 410

    # Expired token did not get consumed and cannot be re-validated.
    assert app_client.get(f"/api/transfer/{token}").status_code == 410


def test_size_limit_and_extension_whitelist(app_client: TestClient, tmp_path: Path):
    book, book_file = _setup_txt_library(app_client, tmp_path)
    settings = app_client.app.state.settings
    orig_size = settings.transfer_max_bytes
    orig_exts = settings.transfer_allowed_extensions
    try:
        settings.transfer_max_bytes = 4
        r = app_client.post(f"/api/books/{book['id']}/transfer-token")
        assert r.status_code == 413
        assert r.json()["error"] == "file_too_large"

        settings.transfer_max_bytes = orig_size
        settings.transfer_allowed_extensions = ("epub", "cbz")
        r = app_client.post(f"/api/books/{book['id']}/transfer-token")
        assert r.status_code == 415
        assert r.json()["error"] == "extension_not_allowed"
    finally:
        settings.transfer_max_bytes = orig_size
        settings.transfer_allowed_extensions = orig_exts

    # Restored settings work again.
    assert app_client.post(f"/api/books/{book['id']}/transfer-token").status_code == 200


def test_metadata_only_format_requires_conversion(app_client: TestClient, tmp_path: Path):
    root = tmp_path / "pdf_lib"
    root.mkdir()
    (root / "扫描资料.pdf").write_bytes(b"%PDF-1.4\n1 0 obj\n<< /Title (Scan Doc) >>\nendobj\n")
    assert app_client.post("/api/folders", json={"path": str(root)}).status_code == 201
    assert app_client.post("/api/scan?sync=true").status_code == 200
    book = app_client.get("/api/books").json()["items"][0]
    assert book["upload_state"] == "needs_conversion"
    r = app_client.post(f"/api/books/{book['id']}/transfer-token")
    assert r.status_code == 409
    body = r.json()
    assert body["error"] == "not_uploadable"
    assert "需转换/不可上传" in body["message"]


def test_xss_in_book_metadata_is_escaped(app_client: TestClient, tmp_path: Path):
    book, _ = _setup_txt_library(app_client, tmp_path)
    evil = "<script>alert(1)</script>&\"'"
    r = app_client.patch(f"/api/books/{book['id']}", json={"title": evil, "intro": "<img src=x onerror=alert(2)>"})
    assert r.status_code == 200, r.text
    data = _create_token(app_client, book["id"])
    qs = parse_qs(urlparse(data["deep_link"]).query, keep_blank_values=True)
    assert qs["name"] == [evil]
    page = app_client.get(f"/t/{data['token']}")
    assert page.status_code == 200
    assert "<script>alert(1)</script>" not in page.text
    assert "&lt;script&gt;alert(1)&lt;/script&gt;" in page.text
    assert "<img src=x" not in page.text
    # Deep link in href is attribute-escaped.
    assert "nightreader://receive?" in page.text
    assert "&amp;" in page.text or "&quot;" in page.text


def test_two_books_get_isolated_tokens(app_client: TestClient, tmp_path: Path):
    root = tmp_path / "multi"
    root.mkdir()
    (root / "第一本.txt").write_text("第一本正文", encoding="utf-8")
    (root / "第二本.txt").write_text("第二本正文，内容不同。", encoding="utf-8")
    assert app_client.post("/api/folders", json={"path": str(root)}).status_code == 201
    assert app_client.post("/api/scan?sync=true").status_code == 200
    books = {b["title"]: b for b in app_client.get("/api/books").json()["items"]}
    assert set(books) == {"第一本", "第二本"}
    d1 = _create_token(app_client, books["第一本"]["id"])
    d2 = _create_token(app_client, books["第二本"]["id"])
    assert d1["token"] != d2["token"]
    by_id = {b["id"]: b for b in app_client.get("/api/books").json()["items"]}
    r1 = app_client.get(f"/api/transfer/{d1['token']}")
    r2 = app_client.get(f"/api/transfer/{d2['token']}")
    assert r1.status_code == 200 and r2.status_code == 200
    assert r1.content == (root / "第一本.txt").read_bytes()
    assert r2.content == (root / "第二本.txt").read_bytes()
    # Cross-check URLs are bound to each book.
    q1 = parse_qs(urlparse(d1["deep_link"]).query, keep_blank_values=True)
    q2 = parse_qs(urlparse(d2["deep_link"]).query, keep_blank_values=True)
    assert q1["name"] == ["第一本"]
    assert q2["name"] == ["第二本"]
    assert by_id[books["第一本"]["id"]]["sha256"] == d1["sha256"]
