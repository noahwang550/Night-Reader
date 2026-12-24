from __future__ import annotations

import subprocess
import uuid
from pathlib import Path

from .config import DIRECT_UPLOAD_FORMATS, Settings, resolve_calibre_command
from .db import Database, utcnow_iso
from .storage import get_blob_bytes, put_blob

CONVERT_TIMEOUT_SECONDS = 600


class ConversionError(RuntimeError):
    """Conversion to EPUB could not be completed."""


def _materialize_source(db: Database, settings: Settings, book: dict) -> Path:
    """Restore the stored original content from the .nrlib blob into a temp file."""
    digest = book.get("sha256")
    with db.connect() as conn:
        data = get_blob_bytes(conn, digest)
    ext = str(book.get("original_ext") or f".{book.get('format') or 'bin'}").lower()
    if not ext.startswith("."):
        ext = "." + ext
    convert_tmp = settings.tmp_dir / "convert"
    convert_tmp.mkdir(parents=True, exist_ok=True)
    src = convert_tmp / f"src_{book['id']}_{uuid.uuid4().hex[:8]}{ext}"
    src.write_bytes(data)
    return src


def _cleanup_tmp(settings: Settings) -> None:
    for path in (settings.tmp_dir / "convert", settings.tmp_dir):
        try:
            path.rmdir()
        except OSError:
            pass


def _set_upload_state(db: Database, book_id: int, state: str, note: str) -> None:
    with db.connect() as conn:
        conn.execute(
            "UPDATE books SET upload_state = ?, upload_note = ?, updated_at = ? WHERE id = ?",
            (state, note, utcnow_iso(), book_id),
        )
        conn.commit()


def convert_book_to_epub(db: Database, settings: Settings, book_id: int) -> dict:
    """Convert a metadata-only book to EPUB and store the result as a blob."""
    with db.connect() as conn:
        row = conn.execute("SELECT * FROM books WHERE id = ?", (book_id,)).fetchone()
        if row is None:
            raise ConversionError("书籍不存在")
        book = dict(row)

    if book["format"] in DIRECT_UPLOAD_FORMATS:
        raise ConversionError("此格式无需转换")
    if book["format"] not in ("mobi", "azw3", "azw", "docx", "fb2", "pdf"):
        raise ConversionError("此格式无需转换")

    command = resolve_calibre_command(settings)
    if not command:
        note = "需转换/不可上传：未找到 Calibre ebook-convert"
        _set_upload_state(db, book_id, "needs_conversion", note)
        raise ConversionError(note)

    src: Path | None = None
    out: Path | None = None
    try:
        try:
            src = _materialize_source(db, settings, book)
        except (KeyError, OSError) as exc:
            raise ConversionError("源文件不存在") from exc
        convert_tmp = settings.tmp_dir / "convert"
        convert_tmp.mkdir(parents=True, exist_ok=True)
        out = convert_tmp / f"conv_{book_id}_{uuid.uuid4().hex[:8]}.epub"
        try:
            proc = subprocess.run(
                [*command, str(src), str(out)],
                capture_output=True, text=True, timeout=CONVERT_TIMEOUT_SECONDS, check=False,
            )
        except FileNotFoundError as exc:
            note = "需转换/不可上传：未找到 Calibre ebook-convert"
            _set_upload_state(db, book_id, "needs_conversion", note)
            raise ConversionError(note) from exc
        except subprocess.TimeoutExpired as exc:
            _set_upload_state(db, book_id, "conversion_failed", "转换失败：超时")
            raise ConversionError("转换失败：超时") from exc
        if proc.returncode != 0 or not out.is_file() or out.stat().st_size == 0:
            detail = (proc.stderr or proc.stdout or "").strip().splitlines()
            message = detail[-1][:300] if detail else f"exit code {proc.returncode}"
            _set_upload_state(db, book_id, "conversion_failed", f"转换失败：{message}")
            raise ConversionError(f"转换失败：{message}")
        data = out.read_bytes()
        with db.connect() as conn:
            blob = put_blob(conn, data, "epub")
            digest = blob["hash"]
            size = int(blob["raw_size"])
            conn.execute(
                """UPDATE books
                      SET upload_state = 'ready', upload_note = '已转换为 EPUB',
                          converted_path = NULL, converted_sha256 = ?, converted_size = ?,
                          updated_at = ?
                    WHERE id = ?""",
                (digest, size, utcnow_iso(), book_id),
            )
            conn.commit()
            fresh = conn.execute("SELECT * FROM books WHERE id = ?", (book_id,)).fetchone()
            return dict(fresh)
    finally:
        for p in (out, src):
            if p is not None:
                try:
                    p.unlink(missing_ok=True)
                except OSError:
                    pass
        _cleanup_tmp(settings)
