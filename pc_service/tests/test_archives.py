from __future__ import annotations

import io
import tarfile
import zipfile
from pathlib import Path

import py7zr
import pytest

from conftest import make_zip_with_gbk_name, patch_zip_encrypted

from app.archives import (
    ArchiveError,
    ArchiveLimitError,
    EncryptedArchiveError,
    archive_kind,
    decode_zip_filename,
    extract_archive,
    is_zip_comic,
    sanitize_member_path,
)


def test_sanitize_member_name_rejects_traversal_and_abs():
    assert sanitize_member_path("../evil.txt") is None
    assert sanitize_member_path("a/../../b.txt") is None
    assert sanitize_member_path("/etc/passwd") is None
    assert sanitize_member_path("C:\\windows\\evil.txt") is None
    assert sanitize_member_path("dir/./book.epub").as_posix() == "dir/book.epub"
    assert sanitize_member_path("a\\b\\c.txt").as_posix() == "a/b/c.txt"
    assert sanitize_member_path("__MACOSX/._book.epub") is None


def test_archive_kind_detection():
    assert archive_kind(Path("a.zip")) == "zip"
    assert archive_kind(Path("a.tar.gz")) == "tar"
    assert archive_kind(Path("a.tgz")) == "tar"
    assert archive_kind(Path("a.tar.xz")) == "tar"
    assert archive_kind(Path("a.7z")) == "7z"
    assert archive_kind(Path("a.rar")) == "rar"
    assert archive_kind(Path("a.cbz")) is None
    assert archive_kind(Path("a.txt")) is None


def test_zip_chinese_gbk_filename_decoded(tmp_path: Path):
    archive = make_zip_with_gbk_name(tmp_path / "gbk.zip", gbk_name="中文书")
    with zipfile.ZipFile(archive) as zf:
        info = zf.infolist()[0]
        assert not (info.flag_bits & 0x800)
        assert decode_zip_filename(info) == "中文书.txt"
    dest = tmp_path / "out"
    result = extract_archive(archive, dest)
    assert len(result.files) == 1
    out_file = result.files[0]
    assert out_file.name == "中文书.txt"
    assert out_file.read_text(encoding="utf-8") == "hello"
    assert out_file.is_relative_to(dest)


def test_zip_extracts_nested_dirs_and_skips_traversal(tmp_path: Path):
    archive = tmp_path / "mixed.zip"
    with zipfile.ZipFile(archive, "w") as zf:
        zf.writestr("book/one.txt", "one")
        zf.writestr("../evil.txt", "evil")
        zf.writestr("/abs.txt", "abs")
        zf.writestr("__MACOSX/._one.txt", "junk")
    dest = tmp_path / "out"
    result = extract_archive(archive, dest)
    names = sorted(p.relative_to(dest).as_posix() for p in result.files)
    assert names == ["book/one.txt"]
    assert not (tmp_path / "evil.txt").exists()
    assert not (tmp_path / "abs.txt").exists()


def test_zip_encrypted_reports_encrypted(tmp_path: Path):
    archive = tmp_path / "secret.zip"
    with zipfile.ZipFile(archive, "w") as zf:
        zf.writestr("book.txt", "secret")
    patch_zip_encrypted(archive)
    with pytest.raises(EncryptedArchiveError):
        extract_archive(archive, tmp_path / "out")


def test_zip_limits_enforced(tmp_path: Path):
    archive = tmp_path / "many.zip"
    with zipfile.ZipFile(archive, "w") as zf:
        for i in range(4):
            zf.writestr(f"{i}.txt", "x" * 10)
    with pytest.raises(ArchiveLimitError):
        extract_archive(archive, tmp_path / "out1", max_files=2)
    with pytest.raises(ArchiveLimitError):
        extract_archive(archive, tmp_path / "out2", max_bytes=20)


def test_tar_extract_and_skip_symlink_and_traversal(tmp_path: Path):
    archive = tmp_path / "books.tar.gz"
    with tarfile.open(archive, "w:gz") as tf:
        info = tarfile.TarInfo("a/book.epub")
        data = b"epub-data"
        info.size = len(data)
        tf.addfile(info, io.BytesIO(data))
        bad = tarfile.TarInfo("../escape.txt")
        bad.size = 3
        tf.addfile(bad, io.BytesIO(b"bad"))
        link = tarfile.TarInfo("link")
        link.type = tarfile.SYMTYPE
        link.linkname = "/etc/passwd"
        tf.addfile(link)
    dest = tmp_path / "out"
    result = extract_archive(archive, dest, max_files=10, max_bytes=1000)
    assert [p.relative_to(dest).as_posix() for p in result.files] == ["a/book.epub"]
    assert not (tmp_path / "escape.txt").exists()


def test_7z_extract(tmp_path: Path):
    src = tmp_path / "src"
    src.mkdir()
    (src / "第一章.txt").write_text("七z内容", encoding="utf-8")
    (src / "sub").mkdir()
    (src / "sub" / "b.txt").write_text("b", encoding="utf-8")
    archive = tmp_path / "book.7z"
    with py7zr.SevenZipFile(archive, "w") as zf:
        zf.write(src / "第一章.txt", "第一章.txt")
        zf.write(src / "sub" / "b.txt", "sub/b.txt")
    dest = tmp_path / "out"
    result = extract_archive(archive, dest)
    names = sorted(p.relative_to(dest).as_posix() for p in result.files)
    assert names == ["sub/b.txt", "第一章.txt"]
    assert (dest / "第一章.txt").read_text(encoding="utf-8") == "七z内容"


def test_7z_encrypted_reports_encrypted(tmp_path: Path):
    src = tmp_path / "src"
    src.mkdir()
    (src / "a.txt").write_text("secret", encoding="utf-8")
    archive = tmp_path / "secret.7z"
    with py7zr.SevenZipFile(archive, "w", password="pw") as zf:
        zf.write(src / "a.txt", "a.txt")
    with pytest.raises(EncryptedArchiveError):
        extract_archive(archive, tmp_path / "out")


def test_7z_encrypted_header_reports_encrypted(tmp_path: Path):
    src = tmp_path / "src"
    src.mkdir()
    (src / "a.txt").write_text("secret", encoding="utf-8")
    archive = tmp_path / "header.7z"
    with py7zr.SevenZipFile(archive, "w", password="pw") as zf:
        zf.set_encrypted_header(True)
        zf.write(src / "a.txt", "a.txt")
    with pytest.raises(EncryptedArchiveError):
        extract_archive(archive, tmp_path / "out")


def test_rar_invalid_or_missing_tool_reports_archive_error(tmp_path: Path):
    archive = tmp_path / "fake.rar"
    archive.write_bytes(b"not a rar file")
    with pytest.raises(ArchiveError):
        extract_archive(archive, tmp_path / "out")


def test_is_zip_comic(tmp_path: Path):
    comic_zip = tmp_path / "comic.zip"
    with zipfile.ZipFile(comic_zip, "w") as zf:
        zf.writestr("001.jpg", b"x")
        zf.writestr("002.jpg", b"y")
    assert is_zip_comic(comic_zip) is True

    mixed = tmp_path / "mixed.zip"
    with zipfile.ZipFile(mixed, "w") as zf:
        zf.writestr("001.jpg", b"x")
        zf.writestr("book.txt", "text")
    assert is_zip_comic(mixed) is False

    cbz = tmp_path / "a.cbz"
    with zipfile.ZipFile(cbz, "w") as zf:
        zf.writestr("p1.png", b"x")
    assert detect_archive_kind_is_book(cbz)


def detect_archive_kind_is_book(path: Path) -> bool:
    # CBZ is handled as a book format, not a generic archive.
    return archive_kind(path) is None
