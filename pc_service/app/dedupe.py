from __future__ import annotations

import hashlib
import json
import sqlite3
import unicodedata
import re

FORMAT_PRIORITY = {
    "epub": 100,
    "txt": 85,
    "cbz": 80,
    "azw3": 75,
    "azw": 74,
    "mobi": 70,
    "fb2": 65,
    "docx": 60,
    "pdf": 55,
}

REASON_LABELS = {
    "sha256": "文件完全相同（SHA-256）",
    "text_fingerprint": "规范化文本指纹相同",
    "title_author": "规范化书名与作者相同",
}


def normalize_identity_text(value: str) -> str:
    """NFKC + casefold, keep only letters/digits/CJK characters."""
    text = unicodedata.normalize("NFKC", value or "").casefold()
    return "".join(ch for ch in text if ch.isalnum())


def normalize_title(value: str) -> str:
    return normalize_identity_text(value)


def normalize_author(value: str) -> str:
    # Multiple authors are joined with separators; normalize each separately.
    parts = re.split(r"[、,，;；/&]+", value or "")
    normalized = [normalize_identity_text(part) for part in parts]
    normalized = sorted({p for p in normalized if p})
    return "|".join(normalized)


def quality_key(book: dict) -> tuple:
    fmt = str(book.get("format") or "").lower()
    return (
        FORMAT_PRIORITY.get(fmt, 40),
        1 if book.get("cover_path") else 0,
        1 if book.get("intro") else 0,
        1 if book.get("author") else 0,
        int(book.get("word_count") or 0),
        int(book.get("file_size") or 0),
        -int(book.get("id") or 0),
    )


def select_primary(members: list[dict]) -> dict:
    locked = [m for m in members if m.get("primary_locked")]
    pool = locked or members
    return max(pool, key=quality_key)


def recompute_duplicates(conn: sqlite3.Connection) -> dict:
    rows = [dict(r) for r in conn.execute("SELECT * FROM books").fetchall()]
    parent: dict[int, int] = {row["id"]: row["id"] for row in rows}

    def find(x: int) -> int:
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a: int, b: int) -> None:
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[rb] = ra

    key_owner: dict[str, int] = {}
    row_keys: dict[int, dict[str, str]] = {}
    for row in rows:
        nt = normalize_title(row.get("title") or "")
        na = normalize_author(row.get("author") or "")
        row["norm_title"] = nt
        row["norm_author"] = na
        keys: dict[str, str] = {}
        sha = (row.get("sha256") or "").strip()
        if sha:
            keys["sha256"] = f"sha:{sha}"
        fp = (row.get("text_fingerprint") or "").strip()
        if fp:
            keys["text_fingerprint"] = f"fp:{fp}"
        if len(nt) >= 2:
            keys["title_author"] = f"ta:{nt}\x00{na}"
        row_keys[row["id"]] = keys
        for k in keys.values():
            if k in key_owner:
                union(key_owner[k], row["id"])
            else:
                key_owner[k] = row["id"]

    groups: dict[int, list[dict]] = {}
    for row in rows:
        groups.setdefault(find(row["id"]), []).append(row)

    summary = {"duplicate_groups": 0, "duplicate_books": 0, "primary_books": 0}
    updates = []
    for members in groups.values():
        if len(members) == 1:
            row = members[0]
            updates.append((None, "[]", 1, None, row["norm_title"], row["norm_author"], row["id"]))
            summary["primary_books"] += 1
            continue
        summary["duplicate_groups"] += 1
        summary["duplicate_books"] += len(members)
        all_keys = sorted({k for row in members for k in row_keys[row["id"]].values()})
        group_id = "dup_" + hashlib.sha256("|".join(all_keys).encode("utf-8")).hexdigest()[:12]
        primary = select_primary(members)
        # Count collisions per key kind.
        counts: dict[str, dict[str, int]] = {}
        for row in members:
            for kind, key in row_keys[row["id"]].items():
                counts.setdefault(kind, {})[key] = counts.setdefault(kind, {}).get(key, 0) + 1
        for row in members:
            reasons = []
            for kind, key in row_keys[row["id"]].items():
                if counts[kind].get(key, 0) > 1:
                    reasons.append(kind)
            is_primary = 1 if row["id"] == primary["id"] else 0
            duplicate_of = None if is_primary else primary["id"]
            updates.append(
                (
                    group_id,
                    json.dumps(reasons, ensure_ascii=False),
                    is_primary,
                    duplicate_of,
                    row["norm_title"],
                    row["norm_author"],
                    row["id"],
                )
            )
    conn.executemany(
        "UPDATE books SET dup_group = ?, dup_reasons = ?, is_primary = ?, duplicate_of = ?, norm_title = ?, norm_author = ? WHERE id = ?",
        updates,
    )
    conn.commit()
    return summary


def duplicate_groups(conn: sqlite3.Connection) -> list[dict]:
    rows = [dict(r) for r in conn.execute("SELECT * FROM books WHERE dup_group IS NOT NULL ORDER BY dup_group, is_primary DESC, id").fetchall()]
    grouped: dict[str, list[dict]] = {}
    for row in rows:
        grouped.setdefault(row["dup_group"], []).append(row)
    result = []
    for group_id, members in grouped.items():
        members.sort(key=lambda m: (0 if m["is_primary"] else 1, tuple(-x if isinstance(x, int) else x for x in quality_key(m))))
        for m in members:
            reasons = _load_json_list(m.get("dup_reasons"))
            m["dup_reasons"] = reasons
            m["dup_reason_labels"] = [REASON_LABELS.get(r, r) for r in reasons]
            m["tags"] = _load_json_list(m.get("tags"))
        result.append({"group_id": group_id, "size": len(members), "primary_id": next((m["id"] for m in members if m["is_primary"]), members[0]["id"]), "books": members})
    result.sort(key=lambda g: g["group_id"])
    return result


def _load_json_list(raw) -> list:
    if isinstance(raw, list):
        return raw
    if not raw:
        return []
    try:
        val = json.loads(raw)
        return val if isinstance(val, list) else []
    except (TypeError, json.JSONDecodeError):
        return []
