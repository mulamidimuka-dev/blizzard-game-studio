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
)


MAIN_ARM9_SYMBOLS = (
    ("PacketBuffer_send", 0x02010B34),
    ("PacketBuffer_create", 0x02010BB0),
    ("PacketBuffer_constructor", 0x02010CC8),
    ("PacketBuffer_destructor", 0x02010C74),
    ("PacketSequencer_write", 0x02010DF8),
    ("PacketSequencer_delete", 0x02010E40),
    ("PacketSequencer_create", 0x02010E60),
    ("PacketSequencer_advance", 0x02011380),
    ("Packet_process_receive", 0x020114B4),
    ("Packet_process_send", 0x0201157C),
    ("Game_getPlayerCount", 0x020202A0),
    ("Game_setPlayerCount", 0x020202B0),
    ("Game_spawnPlayer", 0x02020590),
    ("Game_getPlayer", 0x02020608),
    ("Game_setPlayer", 0x02020618),
    ("Game_resetPlayerState", 0x02020628),
)

OVERLAY_SYMBOLS = (
    ("Actor_spawnActor", 0x020A0B64, 0),
    ("StageEntity_destroy", 0x02099884, 0),
    ("Player_constructor", 0x021090DC, 10),
    ("Player_destructor", 0x02109064, 10),
    ("Player_deleting_destructor", 0x02108FE4, 10),
)

HEADER_SIZE = 0x200



def decompress_nitro_lz77(data: bytes, max_output_size: int,
                          expected_output_size: int | None = None) -> bytes:
    """Decode a 0x10 Nitro LZ77 stream with strict bounds.

    This helper is not automatically applied to extracted overlays. The caller
    must positively identify the stream format first.
    """
    if len(data) < 4 or data[0] != 0x10:
        raise ValueError("Input is not a supported 0x10 Nitro LZ77 stream.")
    if max_output_size < 0:
        raise ValueError("Maximum output size cannot be negative.")

    output_size = data[1] | (data[2] << 8) | (data[3] << 16)
    if output_size > max_output_size:
        raise ValueError("Decompressed output exceeds the configured size limit.")
    if expected_output_size is not None and output_size != expected_output_size:
        raise ValueError("Decompressed size does not match the expected size.")

    output = bytearray()
    position = 4
    while len(output) < output_size:
        if position >= len(data):
            raise ValueError("Truncated Nitro LZ77 flag group.")
        flags = data[position]
        position += 1

        for bit in range(7, -1, -1):
            if len(output) >= output_size:
                break

            if flags & (1 << bit):
                if position + 2 > len(data):
                    raise ValueError("Truncated Nitro LZ77 back-reference.")
                first = data[position]
                second = data[position + 1]
                position += 2

                count = (first >> 4) + 3
                distance = (((first & 0x0F) << 8) | second) + 1
                if distance > len(output):
                    raise ValueError("Nitro LZ77 back-reference precedes output start.")

                count = min(count, output_size - len(output))
                for _ in range(count):
                    output.append(output[-distance])
            else:
                if position >= len(data):
                    raise ValueError("Truncated Nitro LZ77 literal.")
                output.append(data[position])
                position += 1

    return bytes(output)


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
    fat_offset, fat_size = struct.unpack_from("<II", header, 0x48)
    arm9_overlay_offset, arm9_overlay_size = struct.unpack_from("<II", header, 0x50)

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

    for name, offset, size, entry_size in (
        ("FAT", fat_offset, fat_size, 8),
        ("ARM9 overlay table", arm9_overlay_offset, arm9_overlay_size, 32),
    ):
        if (offset == 0) != (size == 0):
            raise ValueError(f"{name} offset/size must both be zero or both be nonzero.")
        if size and (size % entry_size != 0 or offset < HEADER_SIZE or offset + size > file_size):
            raise ValueError(f"{name} bounds or entry size invalid.")

    return {
        "arm9_offset": arm9_offset,
        "arm9_entry": arm9_entry,
        "arm9_load": arm9_load,
        "arm9_size": arm9_size,
        "arm7_offset": arm7_offset,
        "arm7_entry": arm7_entry,
        "arm7_load": arm7_load,
        "arm7_size": arm7_size,
        "fat_offset": fat_offset,
        "fat_size": fat_size,
        "arm9_overlay_offset": arm9_overlay_offset,
        "arm9_overlay_size": arm9_overlay_size,
    }


def inspect_arm9_overlays(path: Path, header: dict[str, int]) -> list[dict[str, int]]:
    if header["arm9_overlay_size"] == 0:
        return []

    fat_count = header["fat_size"] // 8
    overlays = []
    with path.open("rb") as stream:
        for index in range(header["arm9_overlay_size"] // 32):
            stream.seek(header["arm9_overlay_offset"] + index * 32)
            raw = stream.read(32)
            if len(raw) != 32:
                raise ValueError("Unexpected end of ARM9 overlay table.")
            overlay_id, ram_address, ram_size, bss_size, init_start, init_end, file_id, reserved = struct.unpack("<IIIIIIII", raw)
            if file_id >= fat_count:
                raise ValueError(f"ARM9 overlay {overlay_id} references missing FAT file ID {file_id}.")
            stream.seek(header["fat_offset"] + file_id * 8)
            fat_entry = stream.read(8)
            if len(fat_entry) != 8:
                raise ValueError("Unexpected end of FAT while resolving overlay file.")
            file_offset, file_size = struct.unpack("<II", fat_entry)
            if file_size == 0 or file_offset + file_size > path.stat().st_size:
                raise ValueError(f"ARM9 overlay {overlay_id} file bounds invalid.")
            overlays.append({
                "overlay_id": overlay_id,
                "ram_address": ram_address,
                "ram_size": ram_size,
                "bss_size": bss_size,
                "static_init_start": init_start,
                "static_init_end": init_end,
                "file_id": file_id,
                "file_offset": file_offset,
                "file_size": file_size,
                "reserved": reserved,
            })
    return overlays


def find_overlay_for_address(overlays: list[dict[str, int]], address: int) -> int | None:
    matches = [
        item["overlay_id"] for item in overlays
        if item["ram_address"] <= address < item["ram_address"] + item["ram_size"]
    ]
    return matches[0] if len(matches) == 1 else None



def validate_symbol_map(header: dict[str, int],
                        overlays: list[dict[str, int]]) -> dict[str, object]:
    main_start = header["arm9_load"]
    main_end = main_start + header["arm9_size"]
    results = []

    for name, address in MAIN_ARM9_SYMBOLS:
        in_main = main_start <= address < main_end
        overlay_id = find_overlay_for_address(overlays, address)
        actual_region = "main_arm9" if in_main else (
            f"arm9_overlay_{overlay_id}" if overlay_id is not None else "unmapped"
        )
        results.append({
            "symbol": name,
            "address": f"0x{address:08x}",
            "expected_region": "main_arm9",
            "actual_region": actual_region,
            "matches": in_main and overlay_id is None,
        })

    for name, address, expected_overlay_id in OVERLAY_SYMBOLS:
        detected_id = find_overlay_for_address(overlays, address)
        results.append({
            "symbol": name,
            "address": f"0x{address:08x}",
            "expected_region": f"arm9_overlay_{expected_overlay_id}",
            "actual_region": f"arm9_overlay_{detected_id}" if detected_id is not None else "unmapped",
            "matches": detected_id == expected_overlay_id,
        })

    return {
        "all_symbols_match": all(item["matches"] for item in results),
        "matched_symbols": sum(1 for item in results if item["matches"]),
        "total_symbols": len(results),
        "symbols": results,
    }


def find_repo_root(start: Path) -> Path | None:
    for parent in (start, *start.parents):
        if (parent / ".git").exists():
            return parent
    return None


def require_outside_repo(path: Path, repo_root: Path | None) -> Path:
    expanded = path.expanduser()
    if not expanded.is_absolute():
        raise ValueError("Output paths must be absolute.")
    resolved = expanded.resolve()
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


def inspect_overlay_blob(rom: Path, overlay: dict[str, int]) -> dict[str, str | int]:
    with rom.open("rb") as stream:
        stream.seek(overlay["file_offset"])
        head = stream.read(min(16, overlay["file_size"]))
        stream.seek(overlay["file_offset"] + max(0, overlay["file_size"] - 16))
        tail = stream.read(min(16, overlay["file_size"]))
    return {
        "overlay_id": overlay["overlay_id"],
        "file_id": overlay["file_id"],
        "file_size": overlay["file_size"],
        "ram_size": overlay["ram_size"],
        "bss_size": overlay["bss_size"],
        "head_hex": head.hex(),
        "tail_hex": tail.hex(),
    }


def decompress_overlay_blob(rom: Path, overlay: dict[str, int],
                            max_output_size: int) -> bytes:
    with rom.open("rb") as stream:
        stream.seek(overlay["file_offset"])
        raw = stream.read(overlay["file_size"])
    return decompress_nitro_lz77(
        raw,
        max_output_size=min(max_output_size, overlay["ram_size"]),
        expected_output_size=overlay["ram_size"],
    )


def extract_overlay(rom: Path, overlay: dict[str, int], output: Path) -> Path:
    with rom.open("rb") as source, output.open("xb") as target:
        source.seek(overlay["file_offset"])
        remaining = overlay["file_size"]
        while remaining:
            block = source.read(min(1024 * 1024, remaining))
            if not block:
                raise ValueError("Unexpected end of ROM while extracting overlay.")
            target.write(block)
            remaining -= len(block)
    return output


def disassemble_symbols(binary: Path, load_address: int, image_size: int,
                        output_dir: Path, objdump: str,
                        symbols: tuple[tuple[str, int, int], ...],
                        prefix: str, image_label: str) -> list[str]:
    tool = shutil.which(objdump)
    if tool is None:
        raise ValueError(f"Disassembler not found on PATH: {objdump}")

    end = load_address + image_size
    written: list[str] = []

    for name, address, window in symbols:
        if not (load_address <= address < end):
            written.append(f"{name}: skipped, address outside {image_label}")
            continue

        stop = min(address + window, end)
        for mode, extra in (("arm", []), ("thumb_candidate", ["-M", "force-thumb"])):
            destination = output_dir / f"{prefix}_{name}.{mode}.txt"
            command = [
                tool, "-D", "-b", "binary", "-m", "arm",
                f"--adjust-vma=0x{load_address:x}",
                f"--start-address=0x{address:x}",
                f"--stop-address=0x{stop:x}",
                *extra,
                str(binary),
            ]
            result = subprocess.run(command, check=False, capture_output=True, text=True)
            destination.write_text(
                result.stdout + (("\\nSTDERR:\\n" + result.stderr) if result.stderr else ""),
                encoding="utf-8",
            )
            if result.returncode != 0:
                raise ValueError(f"objdump failed for {name} ({mode}): {result.stderr.strip()}")
            written.append(str(destination))
    return written


def disassemble_arm9(binary: Path, info: dict[str, int],
                     output_dir: Path, objdump: str) -> list[str]:
    return disassemble_symbols(
        binary, info["arm9_load"], info["arm9_size"], output_dir,
        objdump, SYMBOLS, "arm9", "main ARM9 image",
    )


def disassemble_overlay(binary: Path, overlay: dict[str, int],
                        output_dir: Path, objdump: str) -> list[str]:
    if binary.stat().st_size != overlay["ram_size"]:
        raise ValueError("Overlay binary size must exactly match its declared RAM size.")

    symbols = tuple(
        (name, address, 0xA0)
        for name, address, expected_id in OVERLAY_SYMBOLS
        if expected_id == overlay["overlay_id"]
    )
    if not symbols:
        raise ValueError(f"No pinned lifecycle symbols are assigned to overlay {overlay['overlay_id']}.")

    return disassemble_symbols(
        binary, overlay["ram_address"], overlay["ram_size"], output_dir,
        objdump, symbols, f"overlay{overlay['overlay_id']}",
        f"overlay {overlay['overlay_id']} image",
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rom", required=True, help="Absolute path to a locally owned .nds image.")
    parser.add_argument("--verify-reference", action="store_true",
                        help="Require the upstream-documented USA image size and hashes.")
    parser.add_argument("--extract-arm9", help="Absolute output path outside the Git worktree.")
    parser.add_argument("--disassemble-dir", help="Absolute output directory outside the Git worktree.")
    parser.add_argument("--validate-symbol-map", action="store_true",
                        help="Cross-check pinned main/overlay symbol regions against the ROM header.")
    parser.add_argument("--inspect-overlay-id", type=int, help="Print raw header/trailer metadata for this ARM9 overlay.")
    parser.add_argument("--extract-overlay-id", type=int, help="Extract this ARM9 overlay as raw bytes.")
    parser.add_argument("--overlay-output", help="Absolute raw overlay output path outside the Git worktree.")
    parser.add_argument("--decompress-overlay-id", type=int, help="Decode this overlay only if it is a size-matching 0x10 stream.")
    parser.add_argument("--decompressed-output", help="Absolute decompressed output path outside the Git worktree.")
    parser.add_argument("--objdump", default="arm-none-eabi-objdump")
    parser.add_argument("--json", help="Optional absolute metadata JSON path outside the Git worktree.")
    args = parser.parse_args()

    raw_rom = Path(args.rom).expanduser()
    if not raw_rom.is_absolute():
        parser.error("--rom must be an absolute path.")
    rom = raw_rom.resolve()
    if not rom.is_file():
        parser.error("--rom must name an existing file.")

    repo_root = find_repo_root(Path(__file__).resolve().parent)
    rom = require_outside_repo(rom, repo_root)
    if not rom.is_file():
        parser.error('--rom must name an existing file outside the Git worktree.')
    hashes = hash_file(rom)
    header = inspect_header(rom)
    reference_match = hashes == EXPECTED

    overlays = inspect_arm9_overlays(rom, header)
    symbol_validation = validate_symbol_map(header, overlays) if args.validate_symbol_map else None
    if args.validate_symbol_map:
        if not args.verify_reference or not reference_match:
            raise ValueError("--validate-symbol-map requires the upstream reference checksum to pass.")
        print(json.dumps({"symbol_map_validation": symbol_validation},
                         indent=2, sort_keys=True))
    overlay_candidates = {
        name: {
            "address": address,
            "expected_overlay_id_from_symbols9": expected_id,
            "detected_overlay_id_from_rom": find_overlay_for_address(overlays, address),
        }
        for name, address, expected_id in OVERLAY_SYMBOLS
    }
    report = {
        "rom_identity": hashes,
        "upstream_reference_match": reference_match,
        "nds_header": header,
        "arm9_overlays": overlays,
        "player_overlay_candidates": overlay_candidates,
    }
    if symbol_validation is not None:
        report["symbol_map_validation"] = symbol_validation

    print(json.dumps(report, indent=2, sort_keys=True))

    if args.verify_reference and not reference_match:
        raise ValueError("ROM does not match the upstream-documented clean USA image.")

    if (args.extract_arm9 or args.disassemble_dir or
            args.extract_overlay_id is not None or args.inspect_overlay_id is not None or
            args.decompress_overlay_id is not None):
        if not args.verify_reference or not reference_match:
            raise ValueError("ARM9/overlay extraction and disassembly require --verify-reference to pass.")
    if args.disassemble_dir and not args.extract_arm9:
        raise ValueError("--disassemble-dir requires --extract-arm9.")
    if args.inspect_overlay_id is not None:
        overlay = next((item for item in overlays
                        if item["overlay_id"] == args.inspect_overlay_id), None)
        if overlay is None:
            raise ValueError(f"ARM9 overlay ID {args.inspect_overlay_id} was not found.")
        print(json.dumps({"overlay_raw_metadata": inspect_overlay_blob(rom, overlay)},
                         indent=2, sort_keys=True))

    if args.extract_overlay_id is not None and not args.overlay_output:
        raise ValueError("--extract-overlay-id requires --overlay-output.")
    if args.overlay_output and args.extract_overlay_id is None:
        raise ValueError("--overlay-output requires --extract-overlay-id.")
    if args.decompress_overlay_id is not None and not args.decompressed_output:
        raise ValueError("--decompress-overlay-id requires --decompressed-output.")
    if args.decompressed_output and args.decompress_overlay_id is None:
        raise ValueError("--decompressed-output requires --decompress-overlay-id.")

    extracted = None
    extracted_overlay = None
    decompressed_overlay = None
    if args.extract_overlay_id is not None:
        overlay = next((item for item in overlays
                        if item["overlay_id"] == args.extract_overlay_id), None)
        if overlay is None:
            raise ValueError(f"ARM9 overlay ID {args.extract_overlay_id} was not found.")
        overlay_path = require_outside_repo(Path(args.overlay_output), repo_root)
        overlay_path.parent.mkdir(parents=True, exist_ok=True)
        extracted_overlay = extract_overlay(rom, overlay, overlay_path)
        print(f"Raw ARM9 overlay {args.extract_overlay_id} extracted locally: "
              f"{overlay_path} ({overlay['file_size']} bytes). No decompression performed.")

    if args.decompress_overlay_id is not None:
        overlay = next((item for item in overlays
                        if item["overlay_id"] == args.decompress_overlay_id), None)
        if overlay is None:
            raise ValueError(f"ARM9 overlay ID {args.decompress_overlay_id} was not found.")
        decompressed_path = require_outside_repo(Path(args.decompressed_output), repo_root)
        decompressed_path.parent.mkdir(parents=True, exist_ok=True)
        decoded = decompress_overlay_blob(rom, overlay, max_output_size=16 * 1024 * 1024)
        with decompressed_path.open("xb") as output:
            output.write(decoded)
        decompressed_overlay = decompressed_path
        print(f"ARM9 overlay {args.decompress_overlay_id} decoded as 0x10 LZ77: "
              f"{decompressed_path} ({len(decoded)} bytes).")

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
        if (json_path == rom or
                (extracted is not None and json_path == extracted) or
                (extracted_overlay is not None and json_path == extracted_overlay) or
                (decompressed_overlay is not None and json_path == decompressed_overlay)):
            raise ValueError("JSON output path must not overwrite the ROM or extracted code binaries.")
        json_path.parent.mkdir(parents=True, exist_ok=True)
        json_path.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8")

    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        raise SystemExit(2)
