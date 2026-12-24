from __future__ import annotations

import json
from pathlib import Path

from app.config import Settings
from app.db import Database, utcnow_iso
from app.dedupe import (
    normalize_author,
    normalize_title,
    quality_key,
    recompute_duplicates,
    select_primary,
)


def test_normalize_title_author():
    assert normalize_title("《斗破 苍穹》！") == normalize_title("斗破苍穹")
    assert normalize_title("ＡＢＣ") == "abc"
    assert normalize_author("天蚕 土豆") == normalize_author("天蚕土豆")
    assert normalize_title("   ") == ""


def test_quality_prefers_epub_then_txt_then_cbz():
    epub = {"id": 1, "format": "epub", "cover_path": None, "intro": "", "author": "a", "word_count": 10, "file_size": 10}
    txt = {"id": 2, "format": "txt", "cover_path": None, "intro": "", "author": "a", "word_count": 100000, "file_size": 100000}
    cbz = {"id": 3, "format": "cbz", "cover_path": None, "intro": "", "author": "a", "word_count": 0, "file_size": 100000}
    assert quality_key(epub) > quality_key(txt) > quality_key(cbz)
    assert select_primary([txt, epub, cbz])["id"] == 1


def test_select_primary_honors_manual_lock():
    a = {"id": 1, "format": "epub", "primary_locked": 0, "cover_path": None, "intro": "", "author": "", "word_count": 0, "file_size": 0}
    b = {"id": 2, "format": "txt", "primary_locked": 1, "cover_path": None, "intro": "", "author": "", "word_count": 0, "file_size": 0}
    assert select_primary([a, b])["id"] == 2


def _insert_book(conn, *, title: str, author: str, fmt: str, sha: str, fp: str | None = None, path: str, locked: int = 0) -> int:
    now = utcnow_iso()
    cur = conn.execute(
        """INSERT INTO books (title, author, format, file_path, source_path, sha256, text_fingerprint,
               norm_title, norm_author, word_count, file_size, primary_locked, created_at, updated_at)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
        (title, author, fmt, str(path), str(path), sha, fp, normalize_title(title), normalize_author(author), 100 if fmt != "cbz" else 0, 100, locked, now, now),
    )
    return int(cur.lastrowid)


def test_recompute_groups_exact_fingerprint_and_title_author(tmp_path: Path):
    settings = Settings(data_dir=tmp_path)
    settings.ensure_dirs()
    db = Database(settings.db_path)
    db.init()
    with db.connect() as conn:
        exact_a = _insert_book(conn, title="甲书", author="张三", fmt="txt", sha="same", path=tmp_path / "a.txt")
        exact_b = _insert_book(conn, title="甲书", author="张三", fmt="epub", sha="same", path=tmp_path / "b.epub")
        fp_a = _insert_book(conn, title="乙书", author="李四", fmt="txt", sha="s1", fp="fp1", path=tmp_path / "c.txt")
        fp_b = _insert_book(conn, title="乙书", author="李四", fmt="epub", sha="s2", fp="fp1", path=tmp_path / "d.epub")
        ta_a = _insert_book(conn, title="《丙书》", author="王五", fmt="txt", sha="s3", path=tmp_path / "e.txt")
        ta_b = _insert_book(conn, title="丙书", author="王五", fmt="cbz", sha="s4", path=tmp_path / "f.cbz")
        lone = _insert_book(conn, title="独立", author="赵六", fmt="txt", sha="s5", path=tmp_path / "g.txt")
        conn.commit()
        summary = recompute_duplicates(conn)
        conn.commit()
        rows = {r["id"]: dict(r) for r in conn.execute("SELECT * FROM books").fetchall()}
    assert summary["duplicate_groups"] == 3
    assert rows[exact_b]["is_primary"] == 1
    assert rows[exact_a]["duplicate_of"] == exact_b
    assert set(json.loads(rows[exact_a]["dup_reasons"])) == {"sha256", "title_author"}
    assert rows[exact_a]["dup_group"] == rows[exact_b]["dup_group"]

    assert rows[fp_b]["is_primary"] == 1
    assert rows[fp_a]["duplicate_of"] == fp_b
    assert "text_fingerprint" in json.loads(rows[fp_a]["dup_reasons"])

    assert rows[ta_a]["is_primary"] == 1
    assert rows[ta_b]["duplicate_of"] == ta_a
    assert "title_author" in json.loads(rows[ta_b]["dup_reasons"])

    assert rows[lone]["dup_group"] is None
    assert rows[lone]["is_primary"] == 1
    assert rows[lone]["duplicate_of"] is None


def test_recompute_respects_manual_primary_lock(tmp_path: Path):
    settings = Settings(data_dir=tmp_path)
    settings.ensure_dirs()
    db = Database(settings.db_path)
    db.init()
    with db.connect() as conn:
        txt = _insert_book(conn, title="书", author="作者", fmt="txt", sha="same", path=tmp_path / "a.txt", locked=1)
        epub = _insert_book(conn, title="书", author="作者", fmt="epub", sha="same", path=tmp_path / "b.epub")
        conn.commit()
        recompute_duplicates(conn)
        conn.commit()
        rows = {r["id"]: dict(r) for r in conn.execute("SELECT * FROM books").fetchall()}
    assert rows[txt]["is_primary"] == 1
    assert rows[epub]["duplicate_of"] == txt
