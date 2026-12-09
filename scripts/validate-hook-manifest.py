#!/usr/bin/env python3
"""Validate the reference-only ARM9/overlay investigation target manifest."""
import argparse
import json
import re
import sys
from pathlib import Path

ADDRESS = re.compile(r"^0x[0-9a-fA-F]{8}$")
REGIONS = {"main_arm9", "arm9_overlay_0", "arm9_overlay_10"}
EXPECTED_REFERENCE = "5ebd4318e438234f1cd9ef2686783009a6d4834f"


def validate_manifest(data: dict) -> list[str]:
    errors = []
    if data.get("manifest_version") != 1:
        errors.append("manifest_version must be 1")
    if data.get("reference_commit") != EXPECTED_REFERENCE:
        errors.append("reference_commit does not match the pinned NSMB Code Reference")
    if data.get("status") != "reference_only_unverified":
        errors.append("top-level status must remain reference_only_unverified")
    if data.get("verified_rom_sha256") is not None:
        errors.append("verified_rom_sha256 must remain null until a local ROM is verified")

    symbols = data.get("symbols")
    if not isinstance(symbols, list) or not symbols:
        errors.append("symbols must be a non-empty array")
        return errors

    names = set()
    addresses = set()
    for index, item in enumerate(symbols):
        prefix = f"symbols[{index}]"
        if not isinstance(item, dict):
            errors.append(f"{prefix} must be an object")
            continue
        name = item.get("name")
        address = item.get("address")
        region = item.get("region")
        if not isinstance(name, str) or not name:
            errors.append(f"{prefix}.name is required")
        elif name in names:
            errors.append(f"duplicate symbol name: {name}")
        else:
            names.add(name)
        if not isinstance(address, str) or not ADDRESS.match(address):
            errors.append(f"{prefix}.address must be an 8-digit hexadecimal address")
        elif address in addresses:
            errors.append(f"duplicate symbol address: {address}")
        else:
            addresses.add(address)
        if region not in REGIONS:
            errors.append(f"{prefix}.region is not a recognized target region")
        expected_overlay = 0 if region == "arm9_overlay_0" else 10 if region == "arm9_overlay_10" else None
        if item.get("overlay_id") != expected_overlay:
            errors.append(f"{prefix}.overlay_id does not match its region")
        if item.get("inspection_window_bytes") != 16:
            errors.append(f"{prefix}.inspection_window_bytes must be 16")
        if item.get("instruction_mode") != "unknown":
            errors.append(f"{prefix}.instruction_mode must remain unknown")
        if item.get("original_bytes_hex") is not None:
            errors.append(f"{prefix}.original_bytes_hex must remain null before exact-ROM verification")
        if item.get("verified_rom_sha256") is not None:
            errors.append(f"{prefix}.verified_rom_sha256 must remain null")
        if item.get("hook_approved") is not False:
            errors.append(f"{prefix}.hook_approved must remain false")

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest", nargs="?", default="data/arm9-hook-investigation-targets.json")
    args = parser.parse_args()
    path = Path(args.manifest)
    data = json.loads(path.read_text(encoding="utf-8"))
    errors = validate_manifest(data)
    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 1
    print(f"Manifest valid: {len(data['symbols'])} reference-only targets; no hook is approved.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
