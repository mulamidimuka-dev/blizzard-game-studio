#!/usr/bin/env python3
import importlib.util
import struct
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "inspect-nds-rom.py"
SPEC = importlib.util.spec_from_file_location("inspect_nds_rom", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
assert SPEC and SPEC.loader
SPEC.loader.exec_module(MODULE)


class NdsInspectorTests(unittest.TestCase):
    def make_fixture(self, path: Path, size: int = 0x10000) -> Path:
        data = bytearray(size)
        struct.pack_into("<IIII", data, 0x20, 0x4000, 0x02000000, 0x02000000, 0x1000)
        struct.pack_into("<IIII", data, 0x30, 0x8000, 0x037F8000, 0x037F8000, 0x0800)
        path.write_bytes(data)
        return path

    def test_header_fields(self):
        with tempfile.TemporaryDirectory() as directory:
            rom = self.make_fixture(Path(directory) / "fixture.nds")
            header = MODULE.inspect_header(rom)
            self.assertEqual(header["arm9_offset"], 0x4000)
            self.assertEqual(header["arm9_load"], 0x02000000)
            self.assertEqual(header["arm9_size"], 0x1000)
            self.assertEqual(header["arm7_offset"], 0x8000)
            self.assertEqual(header["arm7_size"], 0x0800)

    def test_rejects_short_header(self):
        with tempfile.TemporaryDirectory() as directory:
            rom = Path(directory) / "short.nds"
            rom.write_bytes(b"short")
            with self.assertRaises(ValueError):
                MODULE.inspect_header(rom)

    def test_rejects_out_of_bounds_section(self):
        with tempfile.TemporaryDirectory() as directory:
            rom = self.make_fixture(Path(directory) / "bad.nds")
            data = bytearray(rom.read_bytes())
            struct.pack_into("<I", data, 0x2C, 0xFFFFFFFF)
            rom.write_bytes(data)
            with self.assertRaises(ValueError):
                MODULE.inspect_header(rom)

    def test_rejects_overlapping_sections(self):
        with tempfile.TemporaryDirectory() as directory:
            rom = self.make_fixture(Path(directory) / "overlap.nds")
            data = bytearray(rom.read_bytes())
            struct.pack_into("<I", data, 0x30, 0x4800)
            rom.write_bytes(data)
            with self.assertRaises(ValueError):
                MODULE.inspect_header(rom)

    def test_hashing(self):
        with tempfile.TemporaryDirectory() as directory:
            rom = self.make_fixture(Path(directory) / "hash.nds")
            result = MODULE.hash_file(rom)
            self.assertEqual(result["size"], rom.stat().st_size)
            self.assertEqual(len(result["sha256"]), 64)
            self.assertEqual(len(result["crc32"]), 8)


if __name__ == "__main__":
    unittest.main(verbosity=2)
