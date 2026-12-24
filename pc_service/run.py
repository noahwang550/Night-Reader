from __future__ import annotations

import argparse
import sys
from pathlib import Path

import uvicorn

from app.config import Settings, detect_lan_ip
from app.db import Database, utcnow_iso
from app.main import create_app


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="夜读 PC 本地书库服务")
    parser.add_argument("--host", default=None, help="监听地址，默认 0.0.0.0（局域网 + 本机）")
    parser.add_argument("--port", type=int, default=None, help="监听端口，默认 8765")
    parser.add_argument("--data-dir", default=None, help="数据目录，默认 pc_service/.data")
    parser.add_argument("--library", default=None, help="书库容器 .nrlib 路径，默认 <data-dir>/library.nrlib")
    parser.add_argument("--public-base-url", default=None, help="生成二维码/深链用的基础 URL，例如 http://192.168.1.10:8765")
    parser.add_argument("--folder", action="append", default=[], help="启动时确保加入书库的文件夹，可重复")
    parser.add_argument("--log-level", default="info")
    args = parser.parse_args(argv)

    settings = Settings.from_env(data_dir=args.data_dir)
    if args.library:
        settings.library_path = Path(args.library).expanduser().resolve()
    if args.host:
        settings.host = args.host
    if args.port:
        settings.port = args.port
    if args.public_base_url:
        settings.public_base_url = args.public_base_url
    settings.ensure_dirs()

    db = Database(settings.db_path)
    db.init()
    for folder in args.folder:
        p = Path(folder).expanduser().resolve()
        if not p.is_dir():
            print(f"跳过不存在的文件夹: {p}", file=sys.stderr)
            continue
        with db.connect() as conn:
            exists = conn.execute("SELECT id FROM folders WHERE path = ?", (str(p),)).fetchone()
            if not exists:
                conn.execute(
                    "INSERT INTO folders (path, added_at) VALUES (?, ?)",
                    (str(p), utcnow_iso()),
                )

    app = create_app(settings)
    lan = detect_lan_ip()
    print("", flush=True)
    print("夜读 · PC 本地书库服务", flush=True)
    print(f"本机访问:   http://127.0.0.1:{settings.port}", flush=True)
    print(f"局域网访问: http://{lan}:{settings.port}", flush=True)
    print(f"数据目录:   {settings.data_dir}", flush=True)
    print(f"书库容器:   {settings.db_path}", flush=True)
    print(
        "手机访问需要 Windows 防火墙允许 Python 在「专用网络」的入站连接（首次启动通常会弹窗）。",
        flush=True,
    )
    uvicorn.run(app, host=settings.host, port=settings.port, log_level=args.log_level)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
