#!/usr/bin/env python3
"""Check 16 KB page-size compatibility of Android APKs and bundled ELF files.

Two independent checks are required:

* every ELF PT_LOAD segment must use at least 16 KB alignment;
* every uncompressed ZIP entry in the APK must start on a 16 KB boundary.

Native binaries also live inside the runtime tarballs under assets/runtime, so
the checker opens .tar.xz/.tar.gz members and inspects ELF files there too.
This script needs only Python; it never modifies an APK or binary.
"""

import argparse
import io
import json
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tarfile
import zipfile

PAGE = 16384
ELF_MAGIC = b"\x7fELF"
PT_LOAD = 1
PREFIX = 4 * 1024 * 1024


class AlignmentError(Exception):
    pass


def _elf_issues(data: bytes, label: str) -> list[str]:
    if len(data) < 16 or data[:4] != ELF_MAGIC:
        return []
    klass, endian = data[4], data[5]
    if klass not in (1, 2) or endian not in (1, 2):
        return [f"{label}: invalid ELF class/endian"]
    order = "<" if endian == 1 else ">"
    if klass == 2:
        if len(data) < 64:
            return [f"{label}: truncated ELF64 header"]
        phoff, = struct.unpack_from(order + "Q", data, 32)
        phentsize, phnum = struct.unpack_from(order + "HH", data, 54)
        expected = 56
        fmt = order + "IIQQQQQQ"
    else:
        if len(data) < 52:
            return [f"{label}: truncated ELF32 header"]
        phoff, = struct.unpack_from(order + "I", data, 28)
        phentsize, phnum = struct.unpack_from(order + "HH", data, 42)
        expected = 32
        fmt = order + "IIIIIIII"
    if phentsize != expected or phnum == 0 or phoff + phentsize * phnum > len(data):
        return [f"{label}: invalid or truncated program header table"]
    issues = []
    for index in range(phnum):
        fields = struct.unpack_from(fmt, data, phoff + index * phentsize)
        if fields[0] != PT_LOAD:
            continue
        p_offset, p_vaddr, p_align = (fields[2], fields[3], fields[7]) if klass == 2 else (fields[1], fields[2], fields[7])
        if p_align < PAGE:
            issues.append(f"{label}: PT_LOAD #{index} p_align=0x{p_align:x}, needs >= 0x{PAGE:x}")
        elif p_align & (p_align - 1):
            issues.append(f"{label}: PT_LOAD #{index} p_align=0x{p_align:x} is not a power of two")
        elif (p_offset % p_align) != (p_vaddr % p_align):
            issues.append(f"{label}: PT_LOAD #{index} file/virtual offsets disagree modulo p_align")
    return issues


def _read_prefix(stream, size: int) -> bytes:
    data = stream.read(PREFIX)
    if len(data) < size:
        data += stream.read(size - len(data))
    return data


def _check_zip_entry(name: str, stream, label: str) -> list[str]:
    head = _read_prefix(stream, 64)
    if head[:4] != ELF_MAGIC:
        return []
    if len(head) >= 16:
        klass, endian = head[4], head[5]
        if klass in (1, 2) and endian in (1, 2):
            order = "<" if endian == 1 else ">"
            if klass == 2:
                phoff, = struct.unpack_from(order + "Q", head, 32)
                phentsize, phnum = struct.unpack_from(order + "HH", head, 54)
            else:
                phoff, = struct.unpack_from(order + "I", head, 28)
                phentsize, phnum = struct.unpack_from(order + "HH", head, 42)
            need = phoff + phentsize * phnum
            if need > len(head):
                head += stream.read(need - len(head))
    return _elf_issues(head, label)


def _check_tar(name: str, blob: bytes) -> list[str]:
    issues = []
    try:
        with tarfile.open(fileobj=io.BytesIO(blob), mode="r:*") as archive:
            for member in archive:
                if not member.isfile():
                    continue
                stream = archive.extractfile(member)
                if stream is None:
                    continue
                label = f"{name}::{member.name}"
                issues.extend(_check_zip_entry(member.name, stream, label))
    except (tarfile.TarError, OSError, EOFError) as error:
        issues.append(f"{name}: cannot read runtime archive: {error}")
    return issues


def _zip_alignment(archive: zipfile.ZipFile, path: Path) -> list[str]:
    issues = []
    with path.open("rb") as stream:
        for entry in archive.infolist():
            if entry.is_dir() or entry.compress_type != zipfile.ZIP_STORED:
                continue
            # Android's 16 KB requirement page-aligns uncompressed native
            # libraries. Stored resources and assets keep ordinary alignment.
            if not entry.filename.endswith(".so"):
                continue
            stream.seek(entry.header_offset)
            header = stream.read(30)
            if len(header) != 30 or header[:4] != b"PK\x03\x04":
                issues.append(f"{path.name}::{entry.filename}: invalid local ZIP header")
                continue
            name_len, extra_len = struct.unpack_from("<HH", header, 26)
            data_offset = entry.header_offset + 30 + name_len + extra_len
            if data_offset % PAGE:
                issues.append(f"{path.name}::{entry.filename}: ZIP data offset 0x{data_offset:x} is not 16 KB aligned")
    return issues


def _zipalign_issues(path: Path, required: bool = False) -> list[str]:
    executable = shutil.which("zipalign")
    if not executable:
        return [f"{path.name}: zipalign not found (required for this release check)"] if required else []
    try:
        result = subprocess.run(
            [executable, "-c", "-P", "16", "-v", "4", str(path)],
            capture_output=True, text=True, timeout=120, check=False,
        )
    except (OSError, subprocess.TimeoutExpired) as error:
        return [f"{path.name}: zipalign failed to run: {error}"]
    if result.returncode == 0:
        return []
    detail = (result.stdout + result.stderr).strip().splitlines()
    return [f"{path.name}: zipalign -P 16 verification failed: {line}" for line in detail[-5:]]


def check_apk(path: Path, *, use_zipalign: bool = False, require_zipalign: bool = False) -> list[str]:
    issues = []
    try:
        with zipfile.ZipFile(path) as archive:
            for entry in archive.infolist():
                if entry.is_dir():
                    continue
                name = entry.filename
                if name.endswith((".so", ".tar.xz", ".tar.gz")):
                    with archive.open(entry) as stream:
                        blob = stream.read() if name.endswith((".tar.xz", ".tar.gz")) else _read_prefix(stream, PREFIX)
                    if name.endswith(".tar.xz") or name.endswith(".tar.gz"):
                        issues.extend(_check_tar(f"{path.name}::{name}", blob))
                    else:
                        issues.extend(_check_zip_entry(name, io.BytesIO(blob), f"{path.name}::{name}"))
            issues.extend(_zip_alignment(archive, path))
        if use_zipalign:
            issues.extend(_zipalign_issues(path, required=require_zipalign))
    except (zipfile.BadZipFile, OSError) as error:
        raise AlignmentError(f"{path}: cannot read APK: {error}") from error
    return issues


def check_elf_file(path: Path) -> list[str]:
    try:
        with path.open("rb") as stream:
            data = _read_prefix(stream, PREFIX)
    except OSError as error:
        raise AlignmentError(f"{path}: cannot read file: {error}") from error
    return _elf_issues(data, str(path))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("paths", nargs="+", type=Path, help="APK files or standalone ELF files")
    parser.add_argument("--json", action="store_true", help="emit machine-readable diagnostics")
    parser.add_argument("--zipalign", action="store_true", help="also run Android SDK zipalign -P 16 -c")
    parser.add_argument("--require-zipalign", action="store_true", help="fail when --zipalign is requested but unavailable")
    args = parser.parse_args()
    issues = []
    checked = []
    for path in args.paths:
        try:
            if path.is_dir():
                raise AlignmentError(f"{path}: pass APK/ELF files, not a directory")
            if path.suffix.lower() == ".apk":
                checked.append(str(path))
                issues.extend(check_apk(path, use_zipalign=args.zipalign, require_zipalign=args.require_zipalign))
            else:
                checked.append(str(path))
                issues.extend(check_elf_file(path))
        except AlignmentError as error:
            issues.append(str(error))
    if args.json:
        print(json.dumps({"checked": checked, "issues": issues}, indent=2))
    elif issues:
        for issue in issues:
            print(f"native alignment: {issue}", file=sys.stderr)
    else:
        print(f"native alignment: OK ({len(checked)} input(s))")
    return 1 if issues else 0


if __name__ == "__main__":
    sys.exit(main())
