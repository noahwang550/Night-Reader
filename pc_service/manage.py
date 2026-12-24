#!/usr/bin/env python3
"""Manage the portable Night Reader library container (.nrlib).

Commands:
  info --library PATH             Show container stats and compression ratio
  verify --library PATH           Check SQLite integrity and required tables
  compact --library PATH          Remove orphan blobs and VACUUM the single file
  snapshot --library PATH --out PATH   Create a compact single-file snapshot
  export --library PATH --out PATH     Alias for snapshot
  import --library PATH --from SRC [--overwrite]  Copy a container into place
"""
from __future__ import annotations

import argparse
import json
import sqlite3
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from app.storage import compact_database, import_container, snapshot_database, validate_library_file


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Night Reader PC library container (.nrlib) manager")
    sub = parser.add_subparsers(dest="command", required=True)
    for name in ("info", "verify", "compact"):
        p = sub.add_parser(name)
        p.add_argument("--library", required=True, help="path to .nrlib container")
    for name in ("snapshot", "export"):
        p = sub.add_parser(name)
        p.add_argument("--library", required=True, help="source .nrlib container")
        p.add_argument("--out", required=True, help="output snapshot path (must not exist)")
    p = sub.add_parser("import")
    p.add_argument("--library", required=True, help="target .nrlib container")
    p.add_argument("--from", dest="source", required=True, help="source .nrlib container")
    p.add_argument("--overwrite", action="store_true", help="overwrite existing target")
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    library = Path(args.library).expanduser().resolve()
    try:
        if args.command == "info":
            result = validate_library_file(library)
        elif args.command == "verify":
            result = validate_library_file(library)
        elif args.command == "compact":
            result = compact_database(library)
        elif args.command in ("snapshot", "export"):
            result = snapshot_database(library, Path(args.out).expanduser().resolve())
        elif args.command == "import":
            result = import_container(args.source, library, overwrite=args.overwrite)
        else:
            raise ValueError(f"unknown command: {args.command}")
    except (OSError, ValueError, sqlite3.Error) as exc:
        print(json.dumps({"ok": False, "error": str(exc)}, ensure_ascii=False))
        return 1
    print(json.dumps({"ok": True, **result}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
