from __future__ import annotations

import hashlib
from pathlib import Path

from fastapi.testclient import TestClient

from app.config import Settings
from app.main import create_app
from conftest import calibre_cmd, make_mobi


def test_auto_convert_on_transfer_sends_epub_with_matching_sha(tmp_path: Path, fake_calibre: Path):
    settings = Settings(
        data_dir=tmp_path / "data",
        public_base_url="http://192.168.1.50:8765",
        calibre_convert=calibre_cmd(fake_calibre),
    )
    app = create_app(settings)
    client = TestClient(app)
    root = tmp_path / "lib"
    root.mkdir()
    mobi = root / "格式转换测试.mobi"
    make_mobi(mobi, title="格式转换测试", author="转换作者")
    original_bytes = mobi.read_bytes()

    assert client.post("/api/folders", json={"path": str(root)}).status_code == 201
    assert client.post("/api/scan?sync=true").status_code == 200
    book = client.get("/api/books").json()["items"][0]
    assert book["upload_state"] == "convertible"
    assert book["can_send"] is True

    r = client.post(f"/api/books/{book['id']}/transfer-token")
    assert r.status_code == 200, r.text
    data = r.json()
    assert data["converted"] is True
    assert data["filename"].endswith(".epub")
    assert data["filename"].startswith("格式转换测试")
    dl = client.get(f"/api/transfer/{data['token']}")
    assert dl.status_code == 200
    assert dl.content[:2] == b"PK"
    assert hashlib.sha256(dl.content).hexdigest() == data["sha256"]
    assert len(dl.content) == data["size"]

    detail = client.get(f"/api/books/{book['id']}").json()
    assert detail["upload_state"] == "ready"
    assert detail["converted_path"] is None
    assert detail["converted_sha256"]
    assert detail["converted_size"] > 0
    # Source file never deleted or modified.
    assert mobi.exists()
    assert mobi.read_bytes() == original_bytes


def test_conversion_endpoint_failure_marks_state_and_source_untouched(tmp_path: Path, fake_calibre_failing: Path):
    settings = Settings(
        data_dir=tmp_path / "data",
        public_base_url="http://192.168.1.50:8765",
        calibre_convert=calibre_cmd(fake_calibre_failing),
    )
    app = create_app(settings)
    client = TestClient(app)
    root = tmp_path / "lib"
    root.mkdir()
    mobi = root / "会失败的书.mobi"
    make_mobi(mobi, title="会失败的书", author="作者")
    original_bytes = mobi.read_bytes()

    assert client.post("/api/folders", json={"path": str(root)}).status_code == 201
    assert client.post("/api/scan?sync=true").status_code == 200
    book = client.get("/api/books").json()["items"][0]
    r = client.post(f"/api/books/{book['id']}/convert")
    assert r.status_code == 409
    assert r.json()["error"] == "conversion_failed"
    detail = client.get(f"/api/books/{book['id']}").json()
    assert detail["upload_state"] == "conversion_failed"
    assert "conversion exploded" in detail["upload_note"] or "转换失败" in detail["upload_note"]
    assert detail["can_send"] is False

    r = client.post(f"/api/books/{book['id']}/transfer-token")
    assert r.status_code == 409
    assert mobi.read_bytes() == original_bytes
