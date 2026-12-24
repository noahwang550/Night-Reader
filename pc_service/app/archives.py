from __future__ import annotations

import os
import re
import stat
import tarfile
import unicodedata
import zipfile
from dataclasses import dataclass, field
from pathlib import Path, PurePosixPath

import rarfile

try:
    import py7zr
    from py7zr.exceptions import Bad7zFile as SevenZipBadFile
    from py7zr.exceptions import PasswordRequired as SevenZipPasswordRequired
except Exception:  # pragma: no cover - py7zr is a declared dependency
    py7zr = None  # type: ignore
    SevenZipBadFile = Exception  # type: ignore
    SevenZipPasswordRequired = Exception  # type: ignore

COMIC_IMAGE_EXTS = {"jpg", "jpeg", "png", "webp", "gif", "bmp"}
DEFAULT_MAX_FILES = 5000
DEFAULT_MAX_BYTES = 4 * 1024 * 1024 * 1024
DEFAULT_MAX_ENTRIES = 20000
RESERVED_WINDOWS_NAMES = {
    "CON", "PRN", "AUX", "NUL",
    *(f"COM{i}" for i in range(1, 10)),
    *(f"LPT{i}" for i in range(1, 10)),
}

# Frequent Chinese characters used only to choose between candidate legacy
# encodings (GB18030 vs Big5 vs Shift-JIS) for non-UTF8 ZIP names.
_COMMON_HANZI = set(
    "的一是不了人我在有他这为之大来以个中上们到说国和地也子时道出而要于就下得可你年生自会那后能对着事其里所去行过家十用发天如然作方成者多日都三小军二无同么经法当起与好看学进种将还分此心前面又定见只主没公从"
    "的一是不了人我在有他這為之大來以個中上們到說國和地也子時道出而要於就下得可你年生自會那後能對著事其裡所去行過家十用發天如然作方成者多日都三小軍二無同麼經法當起與好看學進種將還分此心前面又定見只主沒公從"
)


class ArchiveError(Exception):
    reason = "extract_failed"


class EncryptedArchiveError(ArchiveError):
    reason = "password_protected"


class ArchiveLimitError(ArchiveError):
    reason = "limit_exceeded"


class ArchiveToolMissingError(ArchiveError):
    reason = "extract_tool_missing"


@dataclass
class ExtractionResult:
    kind: str
    files: list[Path] = field(default_factory=list)
    skipped: list[dict] = field(default_factory=list)
    total_bytes: int = 0


def archive_kind(path: Path | str) -> str | None:
    name = Path(path).name.lower()
    if name.endswith((".tar.gz", ".tgz", ".tar.bz2", ".tbz2", ".tar.xz", ".txz", ".tar")):
        return "tar"
    suffix = Path(name).suffix
    if suffix == ".zip":
        return "zip"
    if suffix == ".rar":
        return "rar"
    if suffix == ".7z":
        return "7z"
    return None


def is_archive_path(path: Path | str) -> bool:
    return archive_kind(path) is not None


def is_zip_comic(path: Path) -> bool:
    """A .zip whose entries are only images (plus optional ComicInfo.xml) is a comic."""
    try:
        with zipfile.ZipFile(path) as zf:
            files = []
            has_image = False
            for info in zf.infolist():
                if info.is_dir():
                    continue
                name = info.filename.replace("\\", "/")
                lower = name.lower()
                base = lower.rsplit("/", 1)[-1]
                if "__macosx/" in lower or base.startswith(".") or base in {"thumbs.db", "desktop.ini"}:
                    continue
                files.append(lower)
                ext = lower.rsplit(".", 1)[-1] if "." in lower else ""
                if ext in COMIC_IMAGE_EXTS:
                    has_image = True
            if not files or not has_image:
                return False
            for name in files:
                if name.rsplit("/", 1)[-1] == "comicinfo.xml":
                    continue
                ext = name.rsplit(".", 1)[-1] if "." in name else ""
                if ext not in COMIC_IMAGE_EXTS:
                    return False
            return True
    except (zipfile.BadZipFile, OSError):
        return False


def _plausibility(text: str) -> float:
    score = 0.0
    for ch in text:
        if ch in _COMMON_HANZI:
            score += 4
        elif "\u4e00" <= ch <= "\u9fff":
            score += 1
        elif ch.isascii():
            if ch.isalnum() or ch in " ._-()[]{}!@#$%^&+=~,":
                score += 1
            else:
                score -= 1
        elif ch in "，。、；：！？（）【】《》":
            score += 2
        elif ord(ch) > 0x2000:
            score += 0.2
        else:
            score -= 2
    return score


def decode_zip_filename(info: zipfile.ZipInfo) -> str:
    if info.flag_bits & 0x800:
        return info.filename
    try:
        raw = info.filename.encode("cp437")
    except UnicodeEncodeError:
        return info.filename
    candidates: list[tuple[float, int, str]] = []
    for preference, enc in enumerate(("utf-8", "gb18030", "big5", "shift_jis")):
        try:
            decoded = raw.decode(enc)
        except UnicodeDecodeError:
            continue
        # Reject encodings that decoded to control characters.
        if any(ord(ch) < 32 for ch in decoded):
            continue
        score = _plausibility(decoded) + (0.5 if enc == "utf-8" else 0.0) - preference * 0.001
        candidates.append((score, -preference, decoded))
    if not candidates:
        return info.filename
    candidates.sort(reverse=True)
    return candidates[0][2]


def sanitize_path_part(part: str) -> str | None:
    part = unicodedata.normalize("NFKC", part)
    part = "".join(ch for ch in part if ord(ch) >= 32)
    part = re.sub(r'[<>:"|?*]', "_", part)
    part = part.rstrip(" .")
    part = part.strip()
    if not part or part in (".", ".."):
        return None
    stem, dot, ext = part.rpartition(".")
    if dot and stem.upper() in RESERVED_WINDOWS_NAMES:
        part = f"_{stem}.{ext}"
    elif not dot and part.upper() in RESERVED_WINDOWS_NAMES:
        part = f"_{part}"
    if len(part) > 160:
        if dot:
            base = part[: max(1, 160 - len(ext) - 8)]
            part = f"{base[:150]}.{ext[-8:]}"
        else:
            part = part[:150]
    return part


def sanitize_member_path(name: str, skip_system: bool = True) -> PurePosixPath | None:
    if not name or "\x00" in name:
        return None
    normalized = name.replace("\\", "/")
    if normalized.startswith("/") or re.match(r"^[A-Za-z]:", normalized):
        return None
    raw_parts = normalized.split("/")
    parts: list[str] = []
    for raw in raw_parts:
        if raw in ("", "."):
            continue
        if raw == "..":
            return None
        if skip_system:
            lower = raw.lower()
            if lower == "__macosx" or lower in {".ds_store", "thumbs.db", "desktop.ini"}:
                return None
        safe = sanitize_path_part(raw)
        if not safe:
            return None
        parts.append(safe)
    if not parts:
        return None
    return PurePosixPath(*parts)


def _root_contains(root: Path, target: Path) -> bool:
    try:
        root_res = root.resolve()
        target_res = target.resolve()
        return os.path.commonpath([str(root_res), str(target_res)]) == str(root_res)
    except (ValueError, OSError):
        return False


def _target_for(dest_root: Path, rel: PurePosixPath, used: set[str]) -> Path:
    candidate_rel = rel.as_posix()
    if candidate_rel in used:
        stem = rel.stem
        suffix = rel.suffix
        parent = rel.parent.as_posix()
        n = 2
        while True:
            new_name = f"{stem}_{n}{suffix}"
            new_rel = new_name if parent == "." else f"{parent}/{new_name}"
            if new_rel not in used:
                candidate_rel = new_rel
                break
            n += 1
    used.add(candidate_rel)
    parts = PurePosixPath(candidate_rel).parts
    target = dest_root.joinpath(*parts)
    target.parent.mkdir(parents=True, exist_ok=True)
    if not _root_contains(dest_root, target):
        raise ArchiveError(f"路径越界：{candidate_rel}")
    return target


def _copy_stream(reader, target: Path, total: int, max_bytes: int, chunk_size: int = 64 * 1024) -> int:
    written = 0
    with open(target, "wb") as out:
        while True:
            chunk = reader.read(chunk_size)
            if not chunk:
                break
            total += len(chunk)
            if total > max_bytes:
                raise ArchiveLimitError("解压后大小超过上限")
            out.write(chunk)
            written += len(chunk)
    return total


def _extract_zip(path: Path, dest: Path, max_files: int, max_bytes: int, max_entries: int) -> ExtractionResult:
    result = ExtractionResult(kind="zip")
    used: set[str] = set()
    with zipfile.ZipFile(path) as zf:
        infos = zf.infolist()
        if len(infos) > max_entries:
            raise ArchiveLimitError("压缩包条目数超过上限")
        file_infos = [i for i in infos if not i.is_dir()]
        if any(i.flag_bits & 0x1 for i in file_infos):
            raise EncryptedArchiveError("压缩包有密码保护")
        if len(file_infos) > max_files:
            raise ArchiveLimitError("压缩包文件数超过上限")
        if sum(int(i.file_size or 0) for i in file_infos) > max_bytes:
            raise ArchiveLimitError("解压后大小超过上限")
        count = 0
        for info in file_infos:
            name = decode_zip_filename(info)
            rel = sanitize_member_path(name)
            if rel is None:
                result.skipped.append({"entry": name, "reason": "unsafe_path"})
                continue
            mode = info.external_attr >> 16
            if mode and stat.S_ISLNK(mode):
                result.skipped.append({"entry": name, "reason": "symlink"})
                continue
            count += 1
            if count > max_files:
                raise ArchiveLimitError("压缩包文件数超过上限")
            target = _target_for(dest, rel, used)
            try:
                with zf.open(info) as src:
                    result.total_bytes = _copy_stream(src, target, result.total_bytes, max_bytes)
            except RuntimeError as exc:
                text = str(exc).lower()
                if "encrypted" in text or "password" in text:
                    raise EncryptedArchiveError("压缩包有密码保护") from exc
                raise ArchiveError(f"ZIP 解压失败：{exc}") from exc
            result.files.append(target)
    return result


def _extract_tar(path: Path, dest: Path, max_files: int, max_bytes: int, max_entries: int) -> ExtractionResult:
    result = ExtractionResult(kind="tar")
    used: set[str] = set()
    try:
        with tarfile.open(path, "r:*") as tf:
            members = tf.getmembers()
            if len(members) > max_entries:
                raise ArchiveLimitError("压缩包条目数超过上限")
            regular = [m for m in members if m.isfile()]
            if len(regular) > max_files:
                raise ArchiveLimitError("压缩包文件数超过上限")
            if sum(int(m.size or 0) for m in regular) > max_bytes:
                raise ArchiveLimitError("解压后大小超过上限")
            count = 0
            for member in regular:
                rel = sanitize_member_path(member.name)
                if rel is None:
                    result.skipped.append({"entry": member.name, "reason": "unsafe_path"})
                    continue
                count += 1
                if count > max_files:
                    raise ArchiveLimitError("压缩包文件数超过上限")
                target = _target_for(dest, rel, used)
                src = tf.extractfile(member)
                if src is None:
                    continue
                with src:
                    result.total_bytes = _copy_stream(src, target, result.total_bytes, max_bytes)
                result.files.append(target)
    except tarfile.TarError as exc:
        raise ArchiveError(f"TAR 解压失败：{exc}") from exc
    return result


def _extract_7z(path: Path, dest: Path, max_files: int, max_bytes: int, max_entries: int) -> ExtractionResult:
    if py7zr is None:
        raise ArchiveToolMissingError("缺少 py7zr")
    result = ExtractionResult(kind="7z")
    try:
        with py7zr.SevenZipFile(path, "r") as zf:
            try:
                if zf.needs_password():
                    raise EncryptedArchiveError("7Z 压缩包有密码保护")
            except PasswordRequiredAlias as exc:
                raise EncryptedArchiveError("7Z 压缩包有密码保护") from exc
            infos = zf.list()
            if len(infos) > max_entries:
                raise ArchiveLimitError("压缩包条目数超过上限")
            file_infos = [fi for fi in infos if fi.is_file]
            if len(file_infos) > max_files:
                raise ArchiveLimitError("压缩包文件数超过上限")
            if any(getattr(fi, "is_symlink", False) for fi in infos):
                result.skipped.append({"entry": "*", "reason": "symlink"})
            if sum(int(fi.uncompressed or 0) for fi in file_infos) > max_bytes:
                raise ArchiveLimitError("解压后大小超过上限")
            # Validate names before extraction. py7zr itself also sanitizes paths.
            safe_pairs: list[tuple[str, PurePosixPath]] = []
            for fi in file_infos:
                if getattr(fi, "is_symlink", False):
                    result.skipped.append({"entry": fi.filename, "reason": "symlink"})
                    continue
                rel = sanitize_member_path(fi.filename)
                if rel is None:
                    result.skipped.append({"entry": fi.filename, "reason": "unsafe_path"})
                    continue
                normalized_original = PurePosixPath(fi.filename.replace("\\", "/"))
                # If sanitization had to rename a part, skip to avoid mismatch.
                if normalized_original.as_posix().lstrip("./") != rel.as_posix():
                    result.skipped.append({"entry": fi.filename, "reason": "unsafe_path"})
                    continue
                safe_pairs.append((fi.filename, rel))
            if not safe_pairs:
                return result
            zf.extract(path=dest, targets=[original for original, _ in safe_pairs])
            used: set[str] = set()
            for _original, rel in safe_pairs:
                candidate = dest.joinpath(*rel.parts)
                if not candidate.is_file() or not _root_contains(dest, candidate):
                    continue
                target = _target_for(dest, rel, used)
                if candidate != target:
                    try:
                        candidate.replace(target)
                    except OSError:
                        pass
                result.files.append(target)
                result.total_bytes += target.stat().st_size
    except EncryptedArchiveError:
        raise
    except ArchiveLimitError:
        raise
    except SevenZipPasswordRequired as exc:
        raise EncryptedArchiveError("7Z 压缩包有密码保护") from exc
    except SevenZipBadFile as exc:
        text = str(exc).lower()
        if "password" in text or "encrypted" in text:
            raise EncryptedArchiveError("7Z 压缩包有密码保护") from exc
        raise ArchiveError(f"7Z 解压失败：{exc}") from exc
    except Exception as exc:
        text = str(exc).lower()
        if "password" in text or "encrypted" in text:
            raise EncryptedArchiveError("7Z 压缩包有密码保护") from exc
        raise ArchiveError(f"7Z 解压失败：{exc}") from exc
    return result


PasswordRequiredAlias = SevenZipPasswordRequired


def _extract_rar(path: Path, dest: Path, max_files: int, max_bytes: int, max_entries: int) -> ExtractionResult:
    result = ExtractionResult(kind="rar")
    used: set[str] = set()
    try:
        with rarfile.RarFile(path) as rf:
            infos = rf.infolist()
            if rf.needs_password() or any(getattr(i, "needs_password", lambda: False)() for i in infos):
                raise EncryptedArchiveError("RAR 压缩包有密码保护")
            if len(infos) > max_entries:
                raise ArchiveLimitError("压缩包条目数超过上限")
            file_infos = [i for i in infos if not i.is_dir()]
            if len(file_infos) > max_files:
                raise ArchiveLimitError("压缩包文件数超过上限")
            if sum(int(i.file_size or 0) for i in file_infos) > max_bytes:
                raise ArchiveLimitError("解压后大小超过上限")
            for info in file_infos:
                if getattr(info, "is_symlink", lambda: False)():
                    result.skipped.append({"entry": info.filename, "reason": "symlink"})
                    continue
                rel = sanitize_member_path(info.filename)
                if rel is None:
                    result.skipped.append({"entry": info.filename, "reason": "unsafe_path"})
                    continue
                target = _target_for(dest, rel, used)
                try:
                    with rf.open(info) as src:
                        result.total_bytes = _copy_stream(src, target, result.total_bytes, max_bytes)
                except rarfile.PasswordRequired as exc:
                    raise EncryptedArchiveError("RAR 压缩包有密码保护") from exc
                result.files.append(target)
    except EncryptedArchiveError:
        raise
    except ArchiveLimitError:
        raise
    except rarfile.PasswordRequired as exc:
        raise EncryptedArchiveError("RAR 压缩包有密码保护") from exc
    except (rarfile.RarCannotExec, rarfile.RarExecError) as exc:
        raise ArchiveToolMissingError("RAR 解压需要安装 UnRAR、7-Zip 或 bsdtar") from exc
    except (rarfile.Error, OSError, EOFError) as exc:
        raise ArchiveError(f"RAR 解压失败：{exc}") from exc
    return result


def extract_archive(
    path: Path | str,
    dest: Path | str,
    *,
    max_files: int = DEFAULT_MAX_FILES,
    max_bytes: int = DEFAULT_MAX_BYTES,
    max_entries: int = DEFAULT_MAX_ENTRIES,
) -> ExtractionResult:
    path = Path(path)
    dest = Path(dest)
    kind = archive_kind(path)
    if not kind:
        raise ArchiveError(f"不支持的压缩格式：{path.name}")
    dest.mkdir(parents=True, exist_ok=True)
    try:
        if kind == "zip":
            return _extract_zip(path, dest, max_files, max_bytes, max_entries)
        if kind == "tar":
            return _extract_tar(path, dest, max_files, max_bytes, max_entries)
        if kind == "7z":
            return _extract_7z(path, dest, max_files, max_bytes, max_entries)
        if kind == "rar":
            return _extract_rar(path, dest, max_files, max_bytes, max_entries)
    except ArchiveError:
        raise
    except zipfile.BadZipFile as exc:
        raise ArchiveError(f"ZIP 解压失败：{exc}") from exc
    except OSError as exc:
        raise ArchiveError(f"解压失败：{exc}") from exc
    raise ArchiveError(f"不支持的压缩格式：{kind}")
