"""Tests for the pure-Python 16 KB ELF/APK alignment checker."""

from pathlib import Path
import struct
import tempfile
import unittest
import zipfile

from check_native_alignment import PAGE, check_apk, check_elf_file


def elf64(align: int, shoff: int = 0) -> bytes:
    header = bytearray(64)
    header[:4] = b"\x7fELF"
    header[4] = 2
    header[5] = 1
    struct.pack_into("<Q", header, 32, 64)
    struct.pack_into("<Q", header, 40, shoff)
    struct.pack_into("<HH", header, 54, 56, 1)
    program = struct.pack("<IIQQQQQQ", 1, 5, 0, 0, 0, 1, 1, align)
    return bytes(header + program)


class AlignmentTest(unittest.TestCase):
    def test_elf64_16k_load_segment_passes(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "ok.so"
            path.write_bytes(elf64(PAGE))
            self.assertEqual(check_elf_file(path), [])

    def test_elf64_program_header_table_is_read_from_e_phentsize(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "shoff.so"
            path.write_bytes(elf64(PAGE, shoff=0x12345678))
            self.assertEqual(check_elf_file(path), [])

    def test_elf64_4k_load_segment_is_reported(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "bad.so"
            path.write_bytes(elf64(0x1000))
            issues = check_elf_file(path)
            self.assertTrue(issues)
            self.assertIn("PT_LOAD", issues[0])
            self.assertIn("0x4000", issues[0])

    def test_apk_uncompressed_elf_uses_both_checks(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "app.apk"
            with zipfile.ZipFile(path, "w") as archive:
                info = zipfile.ZipInfo("lib/arm64-v8a/libproot.so")
                info.compress_type = zipfile.ZIP_STORED
                archive.writestr(info, elf64(0x1000))
            issues = check_apk(path)
            self.assertTrue(any("PT_LOAD" in issue for issue in issues), issues)
            self.assertTrue(any("ZIP data offset" in issue for issue in issues), issues)

    def test_stored_non_native_asset_does_not_need_page_alignment(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "app.apk"
            with zipfile.ZipFile(path, "w") as archive:
                info = zipfile.ZipInfo("assets/example.png")
                info.compress_type = zipfile.ZIP_STORED
                archive.writestr(info, b"png")
            self.assertEqual(check_apk(path), [])

    def test_compressed_native_library_still_checks_elf(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "app.apk"
            with zipfile.ZipFile(path, "w") as archive:
                archive.writestr("lib/arm64-v8a/libbad.so", elf64(PAGE), compress_type=zipfile.ZIP_DEFLATED)
            self.assertEqual(check_apk(path), [])


if __name__ == "__main__":
    unittest.main()
