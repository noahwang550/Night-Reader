from __future__ import annotations

"""Backfill covers, categories and content origin for books already in the library."""

import hashlib
import json
import logging
from concurrent.futures import ThreadPoolExecutor
from typing import Callable

from .ai import (
    build_origin_ai_inputs,
    classify_origin_with_ai,
    classify_with_ai,
)
from .covers import generate_cover
from .content_origin import (
    VALID_CONTENT_ORIGINS,
    build_category_keyword_index,
    classify_content_origin,
    extract_text_signals,
    suggest_category,
)
from .db import Database, utcnow_iso
from .prepare import dedupe_tags, path_hints
from .storage import iter_blob_range, put_blob
from .taxonomy import UNCLASSIFIED, Taxonomy

logger = logging.getLogger(__name__)

_BATCH = 100
_TEXT_PROBE_BYTES = 16384
_TEXT_PROBE_FORMATS = {"txt", "fb2"}


def _json_list(raw) -> list:
    if isinstance(raw, list):
        return raw
    try:
        value = json.loads(raw or "[]")
        return value if isinstance(value, list) else []
    except (TypeError, json.JSONDecodeError):
        return []


def _parse_meta(raw) -> dict:
    try:
        meta = json.loads(raw or "{}") if isinstance(raw, str) else (raw or {})
    except (TypeError, json.JSONDecodeError):
        return {}
    return meta if isinstance(meta, dict) else {}


def _decode_probe(raw: bytes) -> str:
    try:
        return raw.decode("utf-8")
    except UnicodeDecodeError:
        return raw.decode("gb18030", errors="ignore")


def _read_text_probe(db_path, digest: str | None) -> str:
    if not digest:
        return ""
    try:
        raw = b"".join(iter_blob_range(db_path, digest, 0, _TEXT_PROBE_BYTES))
    except (KeyError, OSError, ValueError):
        return ""
    return _decode_probe(raw)


def _origin_cache_key(inputs: dict, model: str) -> str:
    payload = json.dumps({"model": model, "inputs": inputs}, ensure_ascii=False, sort_keys=True)
    return hashlib.sha256(payload.encode("utf-8")).hexdigest()


def enrich_library(
    db: Database,
    taxonomy: Taxonomy,
    settings=None,
    *,
    progress_cb: Callable[[dict], None] | None = None,
    use_ai: bool = False,
    ai_transport=None,
    reclassify: bool = False,
    use_ai_origin: bool = False,
) -> dict:
    """Ensure every book has a cover, category and content_origin; safe to rerun."""
    stats = {
        "books_checked": 0,
        "covers_generated": 0,
        "categories_filled": 0,
        "categories_refined": 0,
        "content_origin_filled": 0,
        "content_origin_ambiguous": 0,
        "origin_ai_classified": 0,
        "origin_ai_cache_hits": 0,
        "ai_classified": 0,
        "covers_missing": 0,
        "categories_missing": 0,
    }
    keyword_index = build_category_keyword_index(taxonomy)
    category_keywords = [kw for kw, _ in keyword_index]
    with db.connect() as conn:
        rows = conn.execute(
            "SELECT id, title, author, intro, word_count, status, format, cover_hash, "
            "category, category_locked, category_source, tags, metadata, file_path, "
            "source_path, sha256, content_origin, content_origin_source FROM books ORDER BY id"
        ).fetchall()
        blob_hashes = {str(r[0]) for r in conn.execute("SELECT hash FROM blobs")}
    total = len(rows)

    def emit(processed: int, current: str = "") -> None:
        if progress_cb:
            try:
                progress_cb(
                    {
                        "processed": processed,
                        "total": total,
                        "current": current,
                    }
                )
            except Exception:
                logger.debug("enrich progress callback failed", exc_info=True)

    ai_candidates: list[dict] = []
    origin_ai_candidates: list[dict] = []
    pending_updates: list[dict] = []
    for index, row in enumerate(rows, start=1):
        book = dict(row)
        meta = _parse_meta(book.get("metadata"))
        category = book.get("category") or UNCLASSIFIED
        category_source = book.get("category_source") or "default"
        locked = bool(book.get("category_locked"))
        tags = _json_list(book.get("tags"))
        path_hint_list = path_hints(book.get("file_path") or "") + path_hints(book.get("source_path") or "")
        filename_tags = list(meta.get("filename_tags") or [])

        origin = book.get("content_origin") or "unknown"
        origin_source = book.get("content_origin_source") or "default"
        origin_needed = reclassify or origin not in VALID_CONTENT_ORIGINS or origin == "unknown" or origin_source in ("default", "")
        category_needed = not locked and (
            reclassify or category in ("", UNCLASSIFIED) or category_source in ("default", "fallback")
        )
        changed = False

        signals = meta.get("text_signals") if isinstance(meta.get("text_signals"), dict) else None
        if (origin_needed or category_needed) and signals is None:
            signals = {}
            if str(book.get("format") or "").lower() in _TEXT_PROBE_FORMATS:
                digest = meta.get("storage_blob") or book.get("sha256")
                text = _read_text_probe(db.path, digest)
                if text:
                    signals = extract_text_signals(
                        text,
                        limit=_TEXT_PROBE_BYTES,
                        keywords=category_keywords if category_needed else None,
                    )
            meta["text_signals"] = signals
            changed = True

        if category_needed:
            classification = taxonomy.classify(
                book.get("title") or "",
                book.get("author") or "",
                book.get("intro") or "",
                subjects=list(meta.get("subjects") or []),
                filename_tags=filename_tags + list((signals or {}).get("tags") or []),
                path_hints=path_hint_list,
            )
            rules_category = classification.category
            rules_source = classification.category_source
            if rules_category not in (UNCLASSIFIED, "", "其他"):
                category = rules_category
                category_source = rules_source
                tags = dedupe_tags(tags + list(classification.tags))
                stats["categories_filled"] += 1
                changed = True
            else:
                hints = list(path_hint_list)
                for hint in path_hint_list:
                    hints.extend(str(hint).split())
                category_book = dict(book)
                category_book["metadata"] = meta
                category_book["filename_tags"] = filename_tags
                category_book["subjects"] = list(meta.get("subjects") or [])
                category_book["path_hints"] = hints
                suggested, _info = suggest_category(
                    taxonomy,
                    category_book,
                    text_signals=signals,
                )
                if suggested:
                    category = suggested
                    category_source = "rules"
                    stats["categories_filled"] += 1
                    stats["categories_refined"] += 1
                    changed = True
                elif use_ai and settings is not None and settings.ai_configured():
                    fallback = taxonomy.fallback_category()
                    if category != fallback or category_source != "fallback":
                        category = fallback
                        category_source = "fallback"
                        stats["categories_filled"] += 1
                        changed = True
                    ai_candidates.append(book)
                else:
                    fallback = taxonomy.fallback_category()
                    if category != fallback or category_source != "fallback":
                        category = fallback
                        category_source = "fallback"
                        stats["categories_filled"] += 1
                        changed = True

        if origin_needed:
            origin_book = dict(book)
            origin_book["metadata"] = meta
            origin_book["filename_tags"] = filename_tags
            origin_book["subjects"] = list(meta.get("subjects") or [])
            origin_book["path_hints"] = path_hint_list
            origin_book["category"] = category
            origin_result = classify_content_origin(origin_book, text_signals=signals or {})
            origin = origin_result.content_origin
            origin_source = "rules"
            stats["content_origin_filled"] += 1
            if origin_result.ambiguous:
                stats["content_origin_ambiguous"] += 1
                if use_ai_origin and settings is not None and settings.ai_configured():
                    ai_book = dict(origin_book)
                    ai_book["_origin_result"] = origin_result.to_dict()
                    origin_ai_candidates.append(ai_book)
            changed = True

        cover_hash = book.get("cover_hash") or ""
        needs_cover = not cover_hash or cover_hash not in blob_hashes
        if needs_cover:
            cover_hash = ""
        cover_data = None
        if needs_cover:
            cover_data = generate_cover(
                book.get("title") or "未命名",
                book.get("author") or "",
                category,
                seed=book.get("file_path") or book.get("title") or "",
            )
            stats["covers_generated"] += 1
            changed = True
        if changed:
            pending_updates.append(
                {
                    "id": book["id"],
                    "category": category,
                    "category_source": category_source,
                    "category_locked": int(locked),
                    "content_origin": origin,
                    "content_origin_source": origin_source,
                    "tags": json.dumps(tags, ensure_ascii=False),
                    "metadata": json.dumps(meta, ensure_ascii=False),
                    "cover_data": cover_data,
                }
            )
        if category in ("", UNCLASSIFIED):
            stats["categories_missing"] += 1
        if needs_cover:
            stats["covers_missing"] += 1
        stats["books_checked"] = index
        if index % _BATCH == 0 or index == total:
            _flush(db, pending_updates)
            pending_updates = []
            emit(index, book.get("file_path") or "")
    _flush(db, pending_updates)

    if origin_ai_candidates and use_ai_origin and settings is not None and settings.ai_configured():
        def run_origin_ai(book: dict):
            meta = _parse_meta(book.get("metadata"))
            inputs = build_origin_ai_inputs(
                book.get("title") or "",
                book.get("author") or "",
                book.get("intro") or "",
                meta,
                settings,
                fmt=book.get("format") or "",
                word_count=int(book.get("word_count") or 0),
                category=book.get("category") or "",
                filename_tags=list(meta.get("filename_tags") or []),
            )
            cache_key = _origin_cache_key(inputs, settings.ai_model)
            cached = None
            with db.connect() as conn:
                row = conn.execute(
                    "SELECT content_origin FROM content_origin_ai_cache WHERE cache_key=?",
                    (cache_key,),
                ).fetchone()
                if row and str(row["content_origin"]) in VALID_CONTENT_ORIGINS:
                    cached = str(row["content_origin"])
            if cached:
                return book, cached, True
            result = classify_origin_with_ai(
                book.get("title") or "",
                book.get("author") or "",
                book.get("intro") or "",
                meta,
                settings,
                transport=ai_transport,
                inputs=inputs,
            )  # inputs built with the same compact metadata payload as cache key
            if not result:
                return book, None, False
            with db.connect() as conn:
                conn.execute(
                    "INSERT OR REPLACE INTO content_origin_ai_cache "
                    "(cache_key, content_origin, model, created_at) VALUES (?, ?, ?, ?)",
                    (cache_key, result, settings.ai_model, utcnow_iso()),
                )
                conn.commit()
            return book, result, False

        workers = max(1, min(4, len(origin_ai_candidates)))
        with ThreadPoolExecutor(max_workers=workers) as pool:
            for book, result, from_cache in pool.map(run_origin_ai, origin_ai_candidates):
                if from_cache:
                    stats["origin_ai_cache_hits"] += 1
                if not result:
                    continue
                with db.connect() as conn:
                    conn.execute(
                        "UPDATE books SET content_origin=?, content_origin_source='ai', updated_at=? WHERE id=?",
                        (result, utcnow_iso(), book["id"]),
                    )
                    conn.commit()
                    if not from_cache:
                        stats["origin_ai_classified"] += 1

    if ai_candidates and settings is not None and settings.ai_configured():
        def run_ai(book: dict):
            try:
                meta = _parse_meta(book.get("metadata"))
                return book, classify_with_ai(
                    book.get("title") or "",
                    book.get("author") or "",
                    book.get("intro") or "",
                    meta,
                    taxonomy,
                    settings,
                    transport=ai_transport,
                )
            except Exception:
                logger.debug("AI classification failed for book %s", book.get("id"), exc_info=True)
                return book, None

        workers = max(1, min(4, len(ai_candidates)))
        with ThreadPoolExecutor(max_workers=workers) as pool:
            for book, result in pool.map(run_ai, ai_candidates):
                if not result or not result.get("category"):
                    continue
                with db.connect() as conn:
                    row = conn.execute(
                        "SELECT category_locked FROM books WHERE id=?", (book["id"],)
                    ).fetchone()
                    if row is None or int(row["category_locked"] or 0):
                        continue
                    tags = _json_list(
                        conn.execute("SELECT tags FROM books WHERE id=?", (book["id"],)).fetchone()["tags"]
                    )
                    conn.execute(
                        "UPDATE books SET category=?, category_source='ai', tags=?, updated_at=? WHERE id=?",
                        (
                            result["category"],
                            json.dumps(dedupe_tags(tags + list(result.get("tags") or [])), ensure_ascii=False),
                            utcnow_iso(),
                            book["id"],
                        ),
                    )
                    conn.commit()
                    stats["ai_classified"] += 1

    with db.connect() as conn:
        stats["covers_missing"] = int(
            conn.execute(
                "SELECT COUNT(*) FROM books WHERE cover_hash IS NULL OR cover_hash=''"
            ).fetchone()[0]
        )
        stats["categories_missing"] = int(
            conn.execute(
                "SELECT COUNT(*) FROM books WHERE category IN ('', ?)", (UNCLASSIFIED,)
            ).fetchone()[0]
        )
        counts = {origin: 0 for origin in VALID_CONTENT_ORIGINS}
        for row in conn.execute("SELECT content_origin, COUNT(*) FROM books GROUP BY content_origin"):
            counts[str(row[0] or "unknown")] = int(row[1])
        stats["content_origin"] = counts
        stats["categories"] = int(
            conn.execute("SELECT COUNT(DISTINCT category) FROM books").fetchone()[0]
        )
    stats["ai_status"] = "AI未配置"
    if settings is not None and settings.ai_configured():
        stats["ai_status"] = "AI已配置"
    emit(total)
    return stats


def _flush(db: Database, updates: list[dict]) -> None:
    if not updates:
        return
    now = utcnow_iso()
    with db.connect() as conn:
        for item in updates:
            cover_hash = None
            cover_mime = None
            if item.get("cover_data"):
                blob = put_blob(conn, item["cover_data"], "cover")
                cover_hash = blob["hash"]
                cover_mime = "image/png"
            if cover_hash:
                conn.execute(
                    "UPDATE books SET category=?, category_source=?, content_origin=?, "
                    "content_origin_source=?, tags=?, metadata=?, cover_path=NULL, "
                    "cover_hash=?, cover_mime=?, updated_at=? WHERE id=?",
                    (
                        item["category"], item["category_source"],
                        item["content_origin"], item["content_origin_source"],
                        item["tags"], item["metadata"],
                        cover_hash, cover_mime, now, item["id"],
                    ),
                )
            else:
                conn.execute(
                    "UPDATE books SET category=?, category_source=?, content_origin=?, "
                    "content_origin_source=?, tags=?, metadata=?, updated_at=? WHERE id=?",
                    (
                        item["category"], item["category_source"],
                        item["content_origin"], item["content_origin_source"],
                        item["tags"], item["metadata"], now, item["id"],
                    ),
                )
        conn.commit()
