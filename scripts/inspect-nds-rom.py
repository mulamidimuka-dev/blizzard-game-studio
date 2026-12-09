#!/usr/bin/env python3
"""Inspect a locally owned NDS image and optionally extract/disassemble ARM9.

The ROM and all extracted outputs must remain outside the BGS Git worktree.
This tool never downloads, uploads, patches, or modifies the source ROM.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import struct
import subprocess
import sys
import zlib
from pathlib import Path

EXPECTED = {
    "size": 33_554_432,
    "crc32": "0197576a",
    "md5": "a2ddba012e5c3c2096d0be57cc273be5",
    "sha1": "a22713711b5cd58dfbafc9688dadea66c59888ce",
    "sha256": "9f67fef1b4c73e966767f6153431ada3751dc1b0da2c70f386c14a5e3017f354",
}

SYMBOLS = (
    ("PacketBuffer_create", 0x02010BB0, 0x90),
    ("PacketBuffer_send", 0x02010B34, 0x90),
    ("PacketSequencer_create", 0x02010E60, 0xA0),
    ("PacketSequencer_write", 0x02010DF8, 0x90),
    ("PacketSequencer_advance", 0x02011380, 0xA0),
    ("Packet_process_receive", 0x020114B4, 0xA0),
    ("Packet_process_send", 0x0201157C, 0xA0),
    ("Game_spawnPlayer", 0x02020590, 0xC0),
    ("Game_getPlayer", 0x02020608, 0x60),
    ("Game_setPlayer", 0x02020618, 0x60),
    ("Game_resetPlayerState", 0x02020628, 0x80),
    ("Actor_spawnActor", 0x020A0B64, 0xC0),
    ("StageEntity_destroy", 0x02099884, 0x80),
    # Player constructor/destructor symbols are in overlays, not assumed to
    # reside in the main ARM9 binary. Overlay extraction is a separate task.
)

HEADER_SIZE = 0x200


def hash_file(path: Path) -> dict[str, str | int]:
    md5 = hashlib.md5()
    sha1 = hashlib.sha1()
    sha256 = hashlib.sha256()
    crc = 0
    size = 0
    with path.open("rb") as stream:
        while True:
            block = stream.read(1024 * 1024)
            if not block:
                break
            size += len(block)
            md5.update(block)
            sha1.update(block)
            sha256.update(block)
            crc = zlib.crc32(block, crc)
    return {
        "size": size,
        "crc32": f"{crc & 0xFFFFFFFF:08x}",
        "md5": md5.hexdigest(),
        "sha1": sha1.hexdigest(),
        "sha256": sha256.hexdigest(),
    }


def inspect_header(path: Path) -> dict[str, int]:
    file_size = path.stat().st_size
    if file_size < HEADER_SIZE:
        raise ValueError("NDS image is smaller than the 0x200-byte header.")

    with path.open("rb") as stream:
        header = stream.read(HEADER_SIZE)

    arm9_offset, arm9_entry, arm9_load, arm9_size = struct.unpack_from("<IIII", header, 0x20)
    arm7_offset, arm7_entry, arm7_load, arm7_size = struct.unpack_from("<IIII", header, 0x30)

    sections = (
        ("ARM9", arm9_offset, arm9_size),
        ("ARM7", arm7_offset, arm7_size),
    )
    for name, offset, size in sections:
        if offset < HEADER_SIZE or size == 0 or offset + size > file_size:
            raise ValueError(
                f"{name} section bounds invalid: offset=0x{offset:x}, "
                f"size=0x{size:x}, file=0x{file_size:x}."
            )

    arm9_end = arm9_offset + arm9_size
    arm7_end = arm7_offset + arm7_size
    if max(arm9_offset, arm7_offset) < min(arm9_end, arm7_end):
        raise ValueError("ARM9 and ARM7 ROM sections overlap.")

    return {
        "arm9_offset": arm9_offset,
        "arm9_entry": arm9_entry,
        "arm9_load": arm9_load,
        "arm9_size": arm9_size,
        "arm7_offset": arm7_offset,
        "arm7_entry": arm7_entry,
        "arm7_load": arm7_load,
        "arm7_size": arm7_size,
    }


def find_repo_root(start: Path) -> Path | None:
    for parent in (start, *start.parents):
        if (parent / ".git").exists():
            return parent
    return None


def require_outside_repo(path: Path, repo_root: Path | None) -> Path:
    resolved = path.expanduser().resolve()
    if not resolved.is_absolute():
        raise ValueError("Output paths must be absolute.")
    if repo_root is not None:
        try:
            resolved.relative_to(repo_root)
            raise ValueError("ROM extracts and disassembly outputs must stay outside the Git worktree.")
        except ValueError as exc:
            if str(exc).startswith("ROM extracts"):
                raise
    return resolved


def extract_arm9(rom: Path, info: dict[str, int], output: Path) -> Path:
    with rom.open("rb") as source, output.open("xb") as target:
        source.seek(info["arm9_offset"])
        remaining = info["arm9_size"]
        while remaining:
            block = source.read(min(1024 * 1024, remaining))
            if not block:
                raise ValueError("Unexpected end of ROM while extracting ARM9.")
            target.write(block)
            remaining -= len(block)
    return output


def disassemble_arm9(binary: Path, info: dict[str, int], output_dir: Path, objdump: str) -> list[str]:
    tool = shutil.which(objdump)
    if tool is None:
        raise ValueError(f"Disassembler not found on PATH: {objdump}")

    load = info["arm9_load"]
    end = load + info["arm9_size"]
    written: list[str] = []

    for name, address, window in SYMBOLS:
        if not (load <= address < end):
            written.append(f"{name}: skipped, address outside main ARM9 image")
            continue

        stop = min(address + window, end)
        for mode, extra in (("arm", []), ("thumb_candidate", ["-M", "force-thumb"])):
            destination = output_dir / f"{name}.{mode}.txt"
            command = [
                tool, "-D", "-b", "binary", "-m", "arm",
                f"--adjust-vma=0x{load:x}",
                f"--start-address=0x{address:x}",
                f"--stop-address=0x{stop:x}",
                *extra,
                str(binary),
            ]
            result = subprocess.run(command, check=False, capture_output=True, text=True)
            destination.write_text(
                result.stdout + (("\nSTDERR:\n" + result.stderr) if result.stderr else ""),
                encoding="utf-8",
            )
            if result.returncode != 0:
                raise ValueError(f"objdump failed for {name} ({mode}): {result.stderr.strip()}")
            written.append(str(destination))
    return written


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rom", required=True, help="Absolute path to a locally owned .nds image.")
    parser.add_argument("--verify-reference", action="store_true",
                        help="Require the upstream-documented USA image size and hashes.")
    parser.add_argument("--extract-arm9", help="Absolute output path outside the Git worktree.")
    parser.add_argument("--disassemble-dir", help="Absolute output directory outside the Git worktree.")
    parser.add_argument("--objdump", default="arm-none-eabi-objdump")
    parser.add_argument("--json", help="Optional absolute metadata JSON path outside the Git worktree.")
    args = parser.parse_args()

    rom = Path(args.rom).expanduser().resolve()
    if not rom.is_absolute() or not rom.is_file():
        parser.error("--rom must name an existing absolute file.")

    repo_root = find_repo_root(Path(__file__).resolve().parent)
    rom = require_outside_repo(rom, repo_root)
    if not rom.is_file():
        parser.error('--rom must name an existing file outside the Git worktree.')
    hashes = hash_file(rom)
    header = inspect_header(rom)
    reference_match = hashes == EXPECTED

    report = {
        "rom_identity": hashes,
        "upstream_reference_match": reference_match,
        "nds_header": header,
    }

    print(json.dumps(report, indent=2, sort_keys=True))

    if args.verify_reference and not reference_match:
        raise ValueError("ROM does not match the upstream-documented clean USA image.")

    if args.extract_arm9 or args.disassemble_dir:
        if not args.verify_reference or not reference_match:
            raise ValueError("ARM9 extraction/disassembly requires --verify-reference to pass.")
        if not args.extract_arm9:
            raise ValueError("--disassemble-dir requires --extract-arm9.")

    extracted = None
    if args.extract_arm9:
        destination = require_outside_repo(Path(args.extract_arm9), repo_root)
        destination.parent.mkdir(parents=True, exist_ok=True)
        extracted = extract_arm9(rom, header, destination)
        print(f"ARM9 extracted locally: {extracted} ({header['arm9_size']} bytes)")

    if args.disassemble_dir:
        output_dir = require_outside_repo(Path(args.disassemble_dir), repo_root)
        output_dir.mkdir(parents=True, exist_ok=True)
        files = disassemble_arm9(extracted, header, output_dir, args.objdump)
        print(json.dumps({"disassembly_outputs": files}, indent=2))

    if args.json:
        json_path = require_outside_repo(Path(args.json), repo_root)
        if json_path == rom or (extracted is not None and json_path == extracted):
            raise ValueError("JSON output path must not overwrite the ROM or extracted ARM9 binary.")
        json_path.parent.mkdir(parents=True, exist_ok=True)
        json_path.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        raise SystemExit(2)
