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


    def test_arm9_overlay_table_and_player_symbol_mapping(self):
        with tempfile.TemporaryDirectory() as directory:
            rom = self.make_fixture(Path(directory) / "overlay.nds", size=0x20000)
            data = bytearray(rom.read_bytes())
            struct.pack_into("<II", data, 0x48, 0x8800, 16)
            struct.pack_into("<II", data, 0x50, 0x9000, 64)
            struct.pack_into("<II", data, 0x8800, 0xA000, 0x100)
            struct.pack_into("<II", data, 0x8808, 0xA100, 0x100)
            struct.pack_into(
                "<IIIIIIII", data, 0x9000,
                0, 0x02098000, 0x10000, 0, 0, 0, 0, 0
            )
            struct.pack_into(
                "<IIIIIIII", data, 0x9020,
                10, 0x02100000, 0x10000, 0, 0, 0, 1, 0
            )
            rom.write_bytes(data)
            header = MODULE.inspect_header(rom)
            overlays = MODULE.inspect_arm9_overlays(rom, header)
            self.assertEqual(len(overlays), 2)
            self.assertEqual(overlays[0]["overlay_id"], 0)
            self.assertEqual(overlays[1]["overlay_id"], 10)
            self.assertEqual(MODULE.find_overlay_for_address(overlays, 0x020A0B64), 0)
            self.assertEqual(MODULE.find_overlay_for_address(overlays, 0x02099884), 0)
            self.assertEqual(MODULE.find_overlay_for_address(overlays, 0x021090DC), 10)
            self.assertEqual(MODULE.find_overlay_for_address(overlays, 0x02020590), None)

    def test_rejects_overlay_missing_fat_file(self):
        with tempfile.TemporaryDirectory() as directory:
            rom = self.make_fixture(Path(directory) / "bad-overlay.nds", size=0x20000)
            data = bytearray(rom.read_bytes())
            struct.pack_into("<II", data, 0x48, 0x8800, 8)
            struct.pack_into("<II", data, 0x50, 0x9000, 32)
            struct.pack_into("<II", data, 0x8800, 0xA000, 0x100)
            struct.pack_into(
                "<IIIIIIII", data, 0x9000,
                10, 0x02100000, 0x10000, 0, 0, 0, 1, 0
            )
            rom.write_bytes(data)
            header = MODULE.inspect_header(rom)
            with self.assertRaises(ValueError):
                MODULE.inspect_arm9_overlays(rom, header)


    def test_output_path_must_be_absolute_and_outside_repo(self):
        with tempfile.TemporaryDirectory() as directory:
            repo_root = Path(directory) / "repo"
            repo_root.mkdir()
            with self.assertRaises(ValueError):
                MODULE.require_outside_repo(Path("relative.bin"), repo_root)
            with self.assertRaises(ValueError):
                MODULE.require_outside_repo(repo_root / "rom.nds", repo_root)
            external = Path(directory) / "external.bin"
            self.assertEqual(
                MODULE.require_outside_repo(external, repo_root),
                external.resolve()
            )


    def test_extracts_overlay_as_raw_bytes_without_decompression(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            rom = self.make_fixture(root / "overlay.nds", size=0x20000)
            data = bytearray(rom.read_bytes())
            struct.pack_into("<II", data, 0x48, 0x8800, 8)
            struct.pack_into("<II", data, 0x50, 0x9000, 32)
            struct.pack_into("<II", data, 0x8800, 0xA000, 0x100)
            struct.pack_into(
                "<IIIIIIII", data, 0x9000,
                10, 0x02100000, 0x10000, 0, 0, 0, 0, 0
            )
            data[0xA000:0xA004] = b"\x10\x03\x00\x00"
            rom.write_bytes(data)
            header = MODULE.inspect_header(rom)
            overlay = MODULE.inspect_arm9_overlays(rom, header)[0]
            raw_metadata = MODULE.inspect_overlay_blob(rom, overlay)
            self.assertEqual(raw_metadata["head_hex"], "10030000" + "00" * 12)
            self.assertEqual(len(raw_metadata["tail_hex"]), 32)
            output = root / "overlay_0010.raw"
            MODULE.extract_overlay(rom, overlay, output)
            self.assertEqual(output.read_bytes(), bytes(data[0xA000:0xA100]))
            with self.assertRaises(FileExistsError):
                MODULE.extract_overlay(rom, overlay, output)


    def test_nitro_lz77_literals_and_backreferences(self):
        literals = b"\x10\x05\x00\x00\x00ABCDE"
        self.assertEqual(MODULE.decompress_nitro_lz77(literals, 16), b"ABCDE")

        repeated = b"\x10\x09\x00\x00\x10ABC\x30\x02"
        self.assertEqual(
            MODULE.decompress_nitro_lz77(repeated, 16),
            b"ABCABCABC"
        )

    def test_nitro_lz77_bounds_and_malformed_streams(self):
        with self.assertRaises(ValueError):
            MODULE.decompress_nitro_lz77(b"\x11\x00\x00\x00", 16)
        with self.assertRaises(ValueError):
            MODULE.decompress_nitro_lz77(b"\x10\x05", 16)
        with self.assertRaises(ValueError):
            MODULE.decompress_nitro_lz77(b"\x10\x01\x00\x00\x00", 16)
        with self.assertRaises(ValueError):
            MODULE.decompress_nitro_lz77(b"\x10\x03\x00\x00\x80\x00", 16)
        with self.assertRaises(ValueError):
            MODULE.decompress_nitro_lz77(b"\x10\x03\x00\x00\x80\x00\x00", 16)
        with self.assertRaises(ValueError):
            MODULE.decompress_nitro_lz77(b"\x10\x05\x00\x00\x00ABCDE", 4)
        with self.assertRaises(ValueError):
            MODULE.decompress_nitro_lz77(b"\x10\x05\x00\x00\x00ABCDE", 16, 6)


    def test_overlay_decompression_requires_exact_ram_size(self):
        with tempfile.TemporaryDirectory() as directory:
            rom = Path(directory) / "compressed-overlay.nds"
            stream = b"\x10\x09\x00\x00\x10ABC\x30\x02"
            rom.write_bytes(b"prefix" + stream)
            overlay = {
                "overlay_id": 10,
                "file_offset": 6,
                "file_size": len(stream),
                "ram_size": 9,
                "bss_size": 0,
            }
            self.assertEqual(
                MODULE.decompress_overlay_blob(rom, overlay, 1024),
                b"ABCABCABC"
            )
            overlay["ram_size"] = 10
            with self.assertRaises(ValueError):
                MODULE.decompress_overlay_blob(rom, overlay, 1024)


    def test_disassembly_command_generation_for_arm_and_thumb(self):
        from unittest.mock import patch
        from types import SimpleNamespace

        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            binary = root / "arm9.bin"
            binary.write_bytes(bytes(0x30000))
            output_dir = root / "disassembly"
            output_dir.mkdir()
            calls = []

            def fake_run(command, check, capture_output, text):
                calls.append(command)
                return SimpleNamespace(returncode=0, stdout="synthetic disassembly", stderr="")

            info = {"arm9_load": 0x02000000, "arm9_size": 0x30000}
            with patch.object(MODULE.shutil, "which", return_value="/usr/bin/arm-none-eabi-objdump"), \
                 patch.object(MODULE.subprocess, "run", side_effect=fake_run):
                outputs = MODULE.disassemble_arm9(
                    binary, info, output_dir, "arm-none-eabi-objdump"
                )

            self.assertEqual(len(outputs), 22)
            self.assertEqual(len(calls), 22)
            self.assertTrue(any("-M" in call and "force-thumb" in call for call in calls))
            self.assertTrue(any("--adjust-vma=0x2000000" in call for call in calls))
            self.assertTrue(any("--start-address=0x2010bb0" in call for call in calls))
            self.assertTrue((output_dir / "arm9_PacketBuffer_create.arm.txt").is_file())

    def test_disassembly_requires_objdump(self):
        from unittest.mock import patch

        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            binary = root / "arm9.bin"
            binary.write_bytes(bytes(0x100))
            output_dir = root / "disassembly"
            output_dir.mkdir()
            with patch.object(MODULE.shutil, "which", return_value=None):
                with self.assertRaises(ValueError):
                    MODULE.disassemble_arm9(
                        binary,
                        {"arm9_load": 0x02000000, "arm9_size": 0x100},
                        output_dir,
                        "arm-none-eabi-objdump",
                    )


    def test_overlay_disassembly_uses_overlay_load_address(self):
        from unittest.mock import patch
        from types import SimpleNamespace

        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            binary = root / "overlay10.dec"
            binary.write_bytes(bytes(0x10000))
            output_dir = root / "overlay-disassembly"
            output_dir.mkdir()
            calls = []

            def fake_run(command, check, capture_output, text):
                calls.append(command)
                return SimpleNamespace(returncode=0, stdout="synthetic overlay disassembly", stderr="")

            overlay = {
                "overlay_id": 10,
                "ram_address": 0x02100000,
                "ram_size": 0x10000,
            }
            with patch.object(MODULE.shutil, "which", return_value="/usr/bin/arm-none-eabi-objdump"), \
                 patch.object(MODULE.subprocess, "run", side_effect=fake_run):
                outputs = MODULE.disassemble_overlay(
                    binary, overlay, output_dir, "arm-none-eabi-objdump"
                )

            self.assertEqual(len(outputs), 6)
            self.assertTrue(any("--adjust-vma=0x2100000" in call for call in calls))
            self.assertTrue(any("--start-address=0x21090dc" in call for call in calls))
            self.assertTrue((output_dir / "overlay10_Player_constructor.arm.txt").is_file())

    def test_overlay_disassembly_rejects_wrong_size_and_unknown_id(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            binary = root / "overlay.bin"
            binary.write_bytes(bytes(0x100))
            output_dir = root / "disassembly"
            output_dir.mkdir()
            with self.assertRaises(ValueError):
                MODULE.disassemble_overlay(
                    binary,
                    {"overlay_id": 10, "ram_address": 0x02100000, "ram_size": 0x200},
                    output_dir,
                    "arm-none-eabi-objdump",
                )
            binary.write_bytes(bytes(0x200))
            with self.assertRaises(ValueError):
                MODULE.disassemble_overlay(
                    binary,
                    {"overlay_id": 99, "ram_address": 0x02100000, "ram_size": 0x200},
                    output_dir,
                    "arm-none-eabi-objdump",
                )


    def test_symbol_map_cross_validation(self):
        header = {"arm9_load": 0x02000000, "arm9_size": 0x30000}
        overlays = [
            {"overlay_id": 0, "ram_address": 0x02098000, "ram_size": 0x10000},
            {"overlay_id": 10, "ram_address": 0x02100000, "ram_size": 0x10000},
        ]
        report = MODULE.validate_symbol_map(header, overlays)
        self.assertTrue(report["all_symbols_match"])
        self.assertEqual(report["matched_symbols"], report["total_symbols"])
        self.assertEqual(report["total_symbols"], 21)

    def test_symbol_map_reports_missing_or_wrong_overlay(self):
        header = {"arm9_load": 0x02000000, "arm9_size": 0x30000}
        only_overlay_zero = [
            {"overlay_id": 0, "ram_address": 0x02098000, "ram_size": 0x10000},
        ]
        report = MODULE.validate_symbol_map(header, only_overlay_zero)
        self.assertFalse(report["all_symbols_match"])
        player = next(item for item in report["symbols"]
                      if item["symbol"] == "Player_constructor")
        self.assertEqual(player["actual_region"], "unmapped")

        wrong_main_size = MODULE.validate_symbol_map(
            {"arm9_load": 0x02000000, "arm9_size": 0x10000},
            only_overlay_zero,
        )
        self.assertFalse(wrong_main_size["all_symbols_match"])

    def test_hashing(self):
        with tempfile.TemporaryDirectory() as directory:
            rom = self.make_fixture(Path(directory) / "hash.nds")
            result = MODULE.hash_file(rom)
            self.assertEqual(result["size"], rom.stat().st_size)
            self.assertEqual(len(result["sha256"]), 64)
            self.assertEqual(len(result["crc32"]), 8)


if __name__ == "__main__":
    unittest.main(verbosity=2)
