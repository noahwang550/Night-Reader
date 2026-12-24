from __future__ import annotations

import hashlib
import io
import json
import os
import re
import secrets
import sqlite3
import time
import unicodedata
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import quote

from .config import CONVERTIBLE_FORMATS, DIRECT_UPLOAD_FORMATS, Settings
from .db import Database, row_to_dict
from .storage import blob_exists, get_blob_info, iter_blob_range

TOKEN_BYTES = 16  # 128-bit one-time token
TOKEN_TTL_SECONDS = 300
DEEP_LINK_SCHEME = "nightreader://receive"
DEEP_LINK_PARAMS = (
    "url",
    "name",
    "author",
    "size",
    "sha256",
    "intro",
    "wordCount",
    "status",
    "category",
    "tags",
)
_WINDOWS_RESERVED = {
    "CON",
    "PRN",
    "AUX",
    "NUL",
    *(f"COM{i}" for i in range(1, 10)),
    *(f"LPT{i}" for i in range(1, 10)),
}
_ILLEGAL_CHARS = set('<>:"|?*/\\')
_TOKEN_RE = re.compile(r"^[A-Za-z0-9_-]{16,64}$")


class TransferError(Exception):
    def __init__(self, code: str, message: str, status_code: int = 400, extra: dict | None = None):
        super().__init__(message)
        self.code = code
        self.message = message
        self.status_code = status_code
        self.extra = extra or {}

    def to_dict(self) -> dict:
        payload = {"error": self.code, "message": self.message}
        payload.update(self.extra)
        return payload


class RangeNotSatisfiable(Exception):
    def __init__(self, size: int):
        super().__init__("Range 不可满足")
        self.size = size


def _allowed_extensions(settings: Settings) -> set[str]:
    return {str(ext).lower().lstrip(".") for ext in settings.transfer_allowed_extensions if str(ext).strip()}


def sanitize_filename(name: str) -> str:
    """Make a filename safe for Content-Disposition and Windows/Android storage.

    Removes path components, control characters and Windows-illegal characters,
    prefixes reserved device names, strips leading/trailing dots/spaces and
    truncates long names while preserving the extension.
    """
    raw = unicodedata.normalize("NFKC", str(name or ""))
    raw = raw.replace("\\", "/")
    raw = raw.split("/")[-1]
    cleaned_chars = []
    for ch in raw:
        code = ord(ch)
        if code < 32 or code == 127:
            continue
        if ch in _ILLEGAL_CHARS:
            continue
        cleaned_chars.append(ch)
    cleaned = "".join(cleaned_chars)
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    cleaned = cleaned.strip(". ")
    if not cleaned:
        return "book"
    stem, ext = os.path.splitext(cleaned)
    stem = stem.strip(". ").strip()
    ext = ext.strip()
    if ext in {".", ".."}:
        ext = ""
    if not stem:
        stem = "book"
    if stem.upper() in _WINDOWS_RESERVED:
        stem = f"_{stem}"
    # Remove trailing dots/spaces from the stem (Windows). Preserve a short extension.
    if len(ext) > 16:
        # Not a plausible extension; treat as part of the name.
        stem = stem + ext
        ext = ""
    max_total = 150
    if len(stem) + len(ext) > max_total:
        max_stem = max(1, max_total - len(ext))
        stem = stem[:max_stem].rstrip(". ")
        if not stem:
            stem = "book"
    result = stem + ext
    return result or "book"


def content_disposition(filename: str) -> str:
    safe = sanitize_filename(filename)
    ascii_name = "".join(
        ch if 32 <= ord(ch) < 127 and ch not in '"\\;' else "_" for ch in safe
    )
    if not ascii_name or ascii_name.startswith("."):
        ascii_name = f"book_{ascii_name.lstrip('.')}" if ascii_name.lstrip(".") else "book"
    encoded = quote(safe, safe="")
    return f"attachment; filename=\"{ascii_name}\"; filename*=UTF-8''{encoded}"


def parse_range_header(header: str | None, size: int) -> tuple[int, int] | None:
    if not header:
        return None
    header = header.strip()
    if not header.lower().startswith("bytes="):
        raise RangeNotSatisfiable(size)
    spec = header[6:].strip()
    if not spec or "," in spec or "-" not in spec:
        raise RangeNotSatisfiable(size)
    start_s, end_s = spec.split("-", 1)
    start_s = start_s.strip()
    end_s = end_s.strip()
    if size <= 0:
        raise RangeNotSatisfiable(size)
    if start_s == "":
        if not end_s.isdigit():
            raise RangeNotSatisfiable(size)
        suffix = int(end_s)
        if suffix <= 0:
            raise RangeNotSatisfiable(size)
        start = max(size - suffix, 0)
        end = size - 1
    else:
        if not start_s.isdigit():
            raise RangeNotSatisfiable(size)
        start = int(start_s)
        if start >= size:
            raise RangeNotSatisfiable(size)
        if end_s == "":
            end = size - 1
        else:
            if not end_s.isdigit():
                raise RangeNotSatisfiable(size)
            end = int(end_s)
            if end < start:
                raise RangeNotSatisfiable(size)
            end = min(end, size - 1)
    return start, end


def _tags_list(raw) -> list[str]:
    if isinstance(raw, list):
        return [str(x) for x in raw if str(x).strip()]
    if isinstance(raw, str):
        try:
            parsed = json.loads(raw)
            if isinstance(parsed, list):
                return [str(x) for x in parsed if str(x).strip()]
        except json.JSONDecodeError:
            return [x.strip() for x in raw.split(",") if x.strip()]
    return []


def build_deep_link(
    base_url: str,
    token: str,
    book: dict,
    size: int,
    sha256: str,
    filename: str,
) -> str:
    api_url = f"{base_url.rstrip('/')}/api/transfer/{token}"
    name = str(book.get("title") or "").strip() or Path(filename).stem or "未命名"
    tags = ",".join(_tags_list(book.get("tags")))
    params = [
        ("url", api_url),
        ("name", name),
        ("author", str(book.get("author") or "")),
        ("size", str(int(size))),
        ("sha256", str(sha256)),
        ("intro", str(book.get("intro") or "")),
        ("wordCount", str(int(book.get("word_count") or 0))),
        ("status", str(book.get("status") or "unknown")),
        ("category", str(book.get("category") or "未分类")),
        ("tags", tags),
    ]
    query = "&".join(
        f"{quote(key, safe='')}={quote(str(value), safe='')}" for key, value in params
    )
    return f"{DEEP_LINK_SCHEME}?{query}"


def make_qr_svg(text: str) -> str:
    import qrcode
    import qrcode.image.svg

    qr = qrcode.QRCode(
        version=None,
        error_correction=qrcode.constants.ERROR_CORRECT_M,
        box_size=8,
        border=2,
    )
    qr.add_data(text)
    qr.make(fit=True)
    image = qr.make_image(image_factory=qrcode.image.svg.SvgPathImage)
    buffer = io.BytesIO()
    image.save(buffer)
    return buffer.getvalue().decode("utf-8")


def _upload_filename(book: dict, source_name: str, ext: str) -> str:
    fmt = str(book.get("format") or "").lower()
    if fmt in DIRECT_UPLOAD_FORMATS and not book.get("source_archive"):
        raw = Path(source_name).name
        if Path(raw).suffix.lower().lstrip(".") != ext:
            raw = f"{Path(raw).stem or 'book'}.{ext}"
    else:
        title = str(book.get("title") or "").strip()
        stem = sanitize_filename(title) if title else "book"
        stem = os.path.splitext(stem)[0] or "book"
        raw = f"{stem}.{ext}"
    result = sanitize_filename(raw)
    if os.path.splitext(result)[1].lower().lstrip(".") != ext:
        result = sanitize_filename(f"book.{ext}")
    return result


def resolve_upload_info(conn: sqlite3.Connection, book: dict, settings: Settings) -> dict:
    """Resolve the blob that will be sent to the phone and validate it."""
    fmt = str(book.get("format") or "").lower()
    allowed = _allowed_extensions(settings)
    converted = False
    blob_hash: str | None = None
    ext = fmt
    source_name = ""

    if fmt in DIRECT_UPLOAD_FORMATS:
        blob_hash = book.get("sha256")
        if fmt == "cbz":
            ext = "cbz"
        source_path = str(book.get("source_path") or book.get("file_path") or "")
        if book.get("source_archive") or fmt == "cbz":
            source_name = f"{book.get('title') or 'book'}.{ext}"
        else:
            source_name = Path(source_path).name or f"book.{ext}"
    else:
        conv_sha = book.get("converted_sha256")
        if conv_sha and blob_exists(conn, conv_sha):
            blob_hash = conv_sha
            ext = "epub"
            converted = True
        else:
            message = str(book.get("upload_note") or "需转换/不可上传")
            raise TransferError(
                "not_uploadable", message, 409,
                {
                    "upload_state": book.get("upload_state") or "needs_conversion",
                    "format": fmt,
                },
            )

    info = get_blob_info(conn, blob_hash) if blob_hash else None
    if info is None:
        if fmt in DIRECT_UPLOAD_FORMATS:
            raise TransferError("file_missing", "书库容器中没有这本书的内容", 404)
        raise TransferError("file_missing", "转换后的文件不存在", 404)

    if ext not in allowed:
        raise TransferError(
            "extension_not_allowed",
            f"扩展名 .{ext} 不在传输白名单中（允许: {', '.join(sorted(allowed))}）",
            415,
            {"extension": ext, "allowed": sorted(allowed)},
        )
    size = int(info["raw_size"])
    if size > int(settings.transfer_max_bytes):
        raise TransferError(
            "file_too_large",
            f"文件大小 {size} 字节超过传输上限 {settings.transfer_max_bytes} 字节",
            413,
            {"size": size, "max_bytes": int(settings.transfer_max_bytes)},
        )
    sha = str(blob_hash)
    filename = _upload_filename(book, source_name, ext)
    disposition = content_disposition(filename)
    return {
        "blob_hash": sha,
        "size": size,
        "sha256": sha,
        "filename": filename,
        "content_disposition": disposition,
        "extension": ext,
        "converted": converted,
    }


def _iso_from_ts(ts: float) -> str:
    return datetime.fromtimestamp(ts, tz=timezone.utc).isoformat()


def get_token_row(db: Database, token: str) -> dict | None:
    token = str(token or "")
    if not _TOKEN_RE.match(token):
        return None
    token_hash = hashlib.sha256(token.encode("utf-8")).hexdigest()
    with db.connect() as conn:
        row = conn.execute(
            "SELECT * FROM transfer_tokens WHERE token_hash=?", (token_hash,)
        ).fetchone()
        return row_to_dict(row)


def lookup_active_transfer(db: Database, token: str, *, now: float | None = None) -> tuple[dict, dict]:
    token = str(token or "")
    row = get_token_row(db, token)
    if not row:
        raise TransferError("token_not_found", "传输链接不存在", 404)
    now = time.time() if now is None else now
    if row.get("used_at") is not None:
        raise TransferError("token_used", "传输链接已使用（一次性）", 410)
    if float(row["expires_at"]) <= now:
        raise TransferError("token_expired", "传输链接已过期", 410)
    with db.connect() as conn:
        book = row_to_dict(
            conn.execute("SELECT * FROM books WHERE id=?", (row["book_id"],)).fetchone()
        )
    if not book:
        raise TransferError("book_not_found", "书籍不存在", 404)
    return row, book


def create_transfer_token(
    db: Database,
    settings: Settings,
    book_id: int,
    *,
    now: float | None = None,
) -> dict:
    with db.connect() as conn:
        book = row_to_dict(conn.execute("SELECT * FROM books WHERE id=?", (book_id,)).fetchone())
        if not book:
            raise TransferError("book_not_found", "书籍不存在", 404)
        upload = resolve_upload_info(conn, book, settings)
    now = time.time() if now is None else now
    ttl = int(settings.transfer_ttl_seconds)
    expires_at = now + ttl
    token = secrets.token_urlsafe(TOKEN_BYTES)
    token_hash = hashlib.sha256(token.encode("utf-8")).hexdigest()
    base_url = settings.public_base_url_resolved().rstrip("/")
    with db.connect() as conn:
        # Opportunistic cleanup of old tokens; one-time tokens are tiny.
        conn.execute(
            "DELETE FROM transfer_tokens WHERE expires_at < ? OR (used_at IS NOT NULL AND used_at < ?)",
            (now - 3600, now - 3600),
        )
        conn.execute(
            """INSERT INTO transfer_tokens (token_hash, book_id, base_url, created_at, expires_at)
               VALUES (?, ?, ?, ?, ?)""",
            (token_hash, int(book["id"]), base_url, now, expires_at),
        )
        conn.commit()
    transfer_page_url = f"{base_url}/t/{token}"
    api_url = f"{base_url}/api/transfer/{token}"
    deep_link = build_deep_link(
        base_url, token, book, upload["size"], upload["sha256"], upload["filename"]
    )
    return {
        "token": token,
        "book_id": int(book["id"]),
        "title": book.get("title") or "",
        "author": book.get("author") or "",
        "filename": upload["filename"],
        "size": upload["size"],
        "sha256": upload["sha256"],
        "format": book.get("format"),
        "converted": upload["converted"],
        "created_at": _iso_from_ts(now),
        "expires_at": _iso_from_ts(expires_at),
        "ttl_seconds": ttl,
        "base_url": base_url,
        "transfer_page_url": transfer_page_url,
        "api_url": api_url,
        "qr_url": f"/api/transfers/{token}/qr.svg",
        "qr_svg_url": transfer_page_url,
        "deep_link": deep_link,
        "book": public_book_summary(book),
    }


def public_book_summary(book: dict) -> dict:
    return {
        "id": int(book["id"]),
        "title": book.get("title") or "",
        "author": book.get("author") or "",
        "intro": book.get("intro") or "",
        "word_count": int(book.get("word_count") or 0),
        "status": book.get("status") or "unknown",
        "category": book.get("category") or "未分类",
        "tags": _tags_list(book.get("tags")),
        "format": book.get("format") or "",
        "upload_state": book.get("upload_state") or "",
        "upload_note": book.get("upload_note") or "",
    }


def consume_token_for_download(
    db: Database,
    settings: Settings,
    token: str,
    *,
    now: float | None = None,
) -> dict:
    """Validate token + upload file, atomically mark token used, return download spec."""
    now = time.time() if now is None else now
    row, book = lookup_active_transfer(db, token, now=now)
    token_hash = row["token_hash"]
    with db.connect() as conn:
        upload = resolve_upload_info(conn, book, settings)
        cur = conn.execute(
            """UPDATE transfer_tokens SET used_at=?
               WHERE token_hash=? AND used_at IS NULL AND expires_at > ?""",
            (now, token_hash, now),
        )
        if cur.rowcount != 1:
            conn.rollback()
            fresh = row_to_dict(
                conn.execute("SELECT * FROM transfer_tokens WHERE token_hash=?", (token_hash,)).fetchone()
            )
            if fresh and fresh.get("used_at") is not None:
                raise TransferError("token_used", "传输链接已使用（一次性）", 410)
            raise TransferError("token_expired", "传输链接已过期", 410)
        conn.commit()
    return {"token_row": row, "book": book, "upload": upload, "used_at": now}
