from __future__ import annotations

import base64
import io
import json
import os
import stat
import struct
import sys
import tarfile
import zipfile
from pathlib import Path

import pytest

PC_SERVICE_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = PC_SERVICE_DIR.parent
if str(PC_SERVICE_DIR) not in sys.path:
    sys.path.insert(0, str(PC_SERVICE_DIR))

from app.config import Settings  # noqa: E402
from app.main import create_app  # noqa: E402

PNG_BYTES = base64.b64decode(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
)


@pytest.fixture
def settings(tmp_path: Path) -> Settings:
    s = Settings(
        data_dir=tmp_path / "data",
        public_base_url="http://192.168.1.50:8765",
        transfer_ttl_seconds=300,
        max_archive_depth=2,
    )
    s.ensure_dirs()
    return s


@pytest.fixture
def client(settings: Settings):
    from fastapi.testclient import TestClient

    app = create_app(settings)
    with TestClient(app) as c:
        c.app_settings = settings  # type: ignore[attr-defined]
        yield c


def make_epub(
    path: Path,
    *,
    title: str = "测试之书",
    author: str = "测试作者",
    description: str = "这是一本用于测试的 EPUB 小说。",
    subjects: list[str] | None = None,
    text: str = "第一章 开始\n这是正文内容。Hello world 123。\n第二章 继续\n又一段正文。",
    cover: bytes | None = PNG_BYTES,
    status_meta: str | None = None,
) -> Path:
    subjects = subjects if subjects is not None else ["玄幻", "东方玄幻"]
    path.parent.mkdir(parents=True, exist_ok=True)
    container = """<?xml version="1.0"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
  <rootfiles><rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/></rootfiles>
</container>"""
    meta_lines = [
        f"<dc:title>{title}</dc:title>",
        f"<dc:creator>{author}</dc:creator>",
        f"<dc:description>{description}</dc:description>",
        "<dc:language>zh-CN</dc:language>",
        "<dc:publisher>测试出版社</dc:publisher>",
    ]
    for subj in subjects:
        meta_lines.append(f"<dc:subject>{subj}</dc:subject>")
    if status_meta:
        meta_lines.append(f'<meta name="status" content="{status_meta}"/>')
    manifest_lines = [
        '<item id="chap1" href="text/chap1.xhtml" media-type="application/xhtml+xml"/>',
        '<item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>',
    ]
    if cover is not None:
        meta_lines.append('<meta name="cover" content="cover-img"/>')
        manifest_lines.append('<item id="cover-img" href="images/cover.png" media-type="image/png"/>')
    opf = f"""<?xml version="1.0" encoding="utf-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="uid">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    {''.join(meta_lines)}
    <dc:identifier id="uid">urn:uuid:test-1</dc:identifier>
  </metadata>
  <manifest>
    {''.join(manifest_lines)}
  </manifest>
  <spine><itemref idref="chap1"/></spine>
</package>"""
    paragraph = "".join(f"<p>{line}</p>" for line in text.splitlines() if line.strip())
    chap = f"""<?xml version="1.0" encoding="utf-8"?>
<html xmlns="http://www.w3.org/1999/xhtml"><head><title>{title}</title><style>p{{}}</style></head>
<body><h1>{title}</h1>{paragraph}</body></html>"""
    nav = """<?xml version="1.0" encoding="utf-8"?>
<html xmlns="http://www.w3.org/1999/xhtml"><body><nav><ol><li>目录导航不应计入正文</li></ol></nav></body></html>"""
    with zipfile.ZipFile(path, "w") as zf:
        zf.writestr("mimetype", "application/epub+zip")
        zf.writestr("META-INF/container.xml", container)
        zf.writestr("OEBPS/content.opf", opf)
        zf.writestr("OEBPS/text/chap1.xhtml", chap)
        zf.writestr("OEBPS/nav.xhtml", nav)
        if cover is not None:
            zf.writestr("OEBPS/images/cover.png", cover)
    return path


def make_cbz(path: Path, *, pages: int = 2, title: str = "测试漫画") -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(path, "w") as zf:
        for i in range(1, pages + 1):
            zf.writestr(f"page_{i:03d}.png", PNG_BYTES)
        zf.writestr(
            "ComicInfo.xml",
            f"<ComicInfo><Title>{title}</Title><Writer>漫画作者</Writer><Summary>漫画简介</Summary><Genre>冒险, 奇幻</Genre></ComicInfo>",
        )
    return path


def make_txt(path: Path, text: str, encoding: str = "utf-8") -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(text.encode(encoding))
    return path


def make_docx(path: Path, *, title: str = "DOCX 测试书", author: str = "文档作者", text: str = "文档正文，测试字数。") -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    core = f"""<?xml version="1.0" encoding="UTF-8"?>
<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties"
 xmlns:dc="http://purl.org/dc/elements/1.1/">
 <dc:title>{title}</dc:title><dc:creator>{author}</dc:creator><dc:subject>都市</dc:subject>
 <dc:description>文档简介</dc:description><cp:keywords>系统, 穿越</cp:keywords>
</cp:coreProperties>"""
    document = f"""<?xml version="1.0" encoding="UTF-8"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
 <w:body><w:p><w:r><w:t>{text}</w:t></w:r></w:p></w:body>
</w:document>"""
    with zipfile.ZipFile(path, "w") as zf:
        zf.writestr("[Content_Types].xml", "<Types/>")
        zf.writestr("docProps/core.xml", core)
        zf.writestr("word/document.xml", document)
    return path


def make_fb2(path: Path, *, title: str = "FB2 测试书", author: str = "FB2 作者", text: str = "FB2 正文内容。") -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    xml = f"""<?xml version="1.0" encoding="utf-8"?>
<FictionBook xmlns="http://www.gribuser.ru/xml/fictionbook/2.0" xmlns:xlink="http://www.w3.org/1999/xlink">
<description><title-info><genre>sf_fantasy</genre><author><first-name>FB2</first-name><last-name>作者</last-name></author>
<book-title>{title}</book-title><annotation><p>FB2 简介</p></annotation>
<coverpage><image xlink:href="#cover"/></coverpage></title-info></description>
<body><section><title><p>第一章</p></title><p>{text}</p></section></body>
<binary id="cover" content-type="image/png">{base64.b64encode(PNG_BYTES).decode()}</binary>
</FictionBook>"""
    path.write_text(xml, encoding="utf-8")
    return path


def make_mobi(path: Path, *, title: str = "MOBI 测试书", author: str = "MOBI 作者") -> Path:
    """Minimal PalmDB + MOBI record 0 with EXTH metadata."""
    path.parent.mkdir(parents=True, exist_ok=True)
    exth_records = []
    for rec_type, value in [(100, author), (103, "MOBI 简介"), (105, "科幻, 星际"), (503, title)]:
        raw = value.encode("utf-8") + b"\x00"
        exth_records.append(struct.pack(">II", rec_type, 8 + len(raw)) + raw)
    exth_body = b"".join(exth_records)
    exth = b"EXTH" + struct.pack(">II", 12 + len(exth_body), len(exth_records)) + exth_body
    mobi_header_len = 232
    mobi_header = b"MOBI" + struct.pack(">I", mobi_header_len) + struct.pack(">I", 2) + struct.pack(">I", 65001)
    mobi_header += b"\x00" * (mobi_header_len - len(mobi_header))
    # EXTH flags at MOBI header offset 0x80.
    flags_pos = 0x80
    mobi_header = mobi_header[:flags_pos] + struct.pack(">I", 0x40) + mobi_header[flags_pos + 4 :]
    palm_doc = struct.pack(">HHIHHI", 1, 0, 0, 1, 4096, 0)
    record0 = palm_doc + mobi_header + exth
    name = b"testbook"
    header = bytearray(78)
    header[0:len(name)] = name
    header[60:64] = b"BOOK"
    header[64:68] = b"MOBI"
    record0_offset = 78 + 8
    struct.pack_into(">H", header, 76, 1)
    header += struct.pack(">II", record0_offset, 0)
    data = bytes(header) + record0 + b"\x00\x00"
    path.write_bytes(data)
    return path


def patch_zip_encrypted(path: Path) -> None:
    """Set encrypted flag bit in local and central headers of every entry."""
    data = bytearray(path.read_bytes())
    # Local headers: PK\x03\x04, flag at offset 6.
    idx = 0
    while True:
        idx = data.find(b"PK\x03\x04", idx)
        if idx < 0:
            break
        flags = struct.unpack_from("<H", data, idx + 6)[0]
        struct.pack_into("<H", data, idx + 6, flags | 0x1)
        idx += 4
    # Central directory headers: PK\x01\x02, flag at offset 8.
    idx = 0
    while True:
        idx = data.find(b"PK\x01\x02", idx)
        if idx < 0:
            break
        flags = struct.unpack_from("<H", data, idx + 8)[0]
        struct.pack_into("<H", data, idx + 8, flags | 0x1)
        idx += 4
    path.write_bytes(bytes(data))


def make_zip_with_gbk_name(path: Path, gbk_name: str, content: bytes = b"hello") -> Path:
    """Create a ZIP whose filename bytes are GBK and UTF-8 flag is cleared."""
    utf8_name = "甲乙.txt"  # 6 bytes + .txt
    gbk_bytes = (gbk_name + ".txt").encode("gbk")
    placeholder = utf8_name.encode("utf-8")
    assert len(gbk_bytes) == len(placeholder), "GBK and UTF-8 placeholder must have equal byte length"
    path.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(path, "w") as zf:
        zf.writestr(utf8_name, content)
    data = bytearray(path.read_bytes())
    # Clear UTF-8 flag in local header.
    idx = data.find(b"PK\x03\x04")
    flags = struct.unpack_from("<H", data, idx + 6)[0] & ~0x800
    struct.pack_into("<H", data, idx + 6, flags)
    # Clear UTF-8 flag in central directory header.
    idx = data.find(b"PK\x01\x02")
    flags = struct.unpack_from("<H", data, idx + 8)[0] & ~0x800
    struct.pack_into("<H", data, idx + 8, flags)
    # Overwrite placeholder filename bytes in both headers with GBK bytes.
    data = bytearray(bytes(data).replace(placeholder, gbk_bytes))
    path.write_bytes(bytes(data))
    return path


def make_tar_with(path: Path, files: dict[str, bytes]) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    with tarfile.open(path, "w") as tf:
        for name, content in files.items():
            info = tarfile.TarInfo(name)
            info.size = len(content)
            tf.addfile(info, io.BytesIO(content))
    return path


def make_fake_calibre_script(path: Path) -> Path:
    """Python script used as fake ebook-convert: fake-convert <src> <dst>."""
    script = path / "fake_convert.py"
    script.parent.mkdir(parents=True, exist_ok=True)
    script.write_text(
        "import sys, zipfile\n"
        "src, dst = sys.argv[1], sys.argv[2]\n"
        "with zipfile.ZipFile(dst, 'w') as z:\n"
        "    z.writestr('mimetype', 'application/epub+zip')\n"
        "    z.writestr('META-INF/container.xml', '<container/>')\n"
        "    z.writestr('OEBPS/ch1.xhtml', '<html><body>converted from ' + src + '</body></html>')\n"
        "print('converted')\n",
        encoding="utf-8",
    )
    if os.name != "nt":
        script.chmod(script.stat().st_mode | stat.S_IEXEC)
    return script


def calibre_cmd(script: Path) -> str:
    return f'"{sys.executable}" "{script}"'


@pytest.fixture
def app_client(client):
    return client


@pytest.fixture
def fake_calibre(tmp_path: Path) -> Path:
    return make_fake_calibre_script(tmp_path / "tool")


@pytest.fixture
def fake_calibre_failing(tmp_path: Path) -> Path:
    script = tmp_path / "tool" / "fake_convert_fail.py"
    script.parent.mkdir(parents=True, exist_ok=True)
    script.write_text("import sys\nsys.stderr.write('conversion exploded\\n')\nsys.exit(2)\n", encoding="utf-8")
    return script
