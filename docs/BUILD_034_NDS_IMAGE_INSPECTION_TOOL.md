# BUILD 034 — Exact NDS Image Inspection & ARM9 Extraction Tool

**Status:** local inspection utility added; all eighteen synthetic-header, overlay-table, raw extraction, path-safety, LZ77 decoder, disassembly-command and symbol-region validation tests passed in GitHub Actions run `48317632071`. It has not been run against a real ROM in this workspace.

## Added files
- `scripts/inspect-nds-rom.py`
- `tests/test-nds-inspector.py`

## Utility behavior
- Computes file size, CRC32, MD5, SHA-1 and SHA-256 locally.
- Cross-validates all pinned main ARM9 and overlay symbol regions against the parsed ROM header and overlay table.
- Parses the NDS header's ARM9/ARM7 ROM offsets, entry points, load addresses and sizes.
- Parses the ARM9 overlay table and FAT file entries, and maps known Player constructor/destructor symbol addresses to candidate overlay IDs.
- Rejects truncated headers, out-of-range sections and overlapping ARM9/ARM7 regions.
- Optionally verifies the upstream-documented clean USA base image.
- Only after checksum verification, optionally extracts the ARM9 binary to an absolute output path outside the BGS Git worktree.
- Optionally emits both ARM-mode and Thumb-candidate disassembly windows for selected pinned main-ARM9 symbol addresses when `arm-none-eabi-objdump` is available.
- Optionally extracts an ARM9 overlay by ID as raw bytes after checksum verification. It deliberately does not decompress overlay data.
- Does not modify, patch, upload or commit the ROM.

## Local usage
Inspection only:
```bash
python3 scripts/inspect-nds-rom.py --rom /absolute/path/to/clean.nds
```

Verify and extract ARM9 outside the repository:
```bash
python3 scripts/inspect-nds-rom.py --rom /absolute/path/to/clean.nds --verify-reference --extract-arm9 /absolute/output/arm9.bin
```

Verify, extract and generate disassembly candidates:
```bash
python3 scripts/inspect-nds-rom.py --rom /absolute/path/to/clean.nds --verify-reference --extract-arm9 /absolute/output/arm9.bin --disassemble-dir /absolute/output/disassembly
```



Cross-check the pinned symbol regions after exact base-image verification:
```bash
python3 scripts/inspect-nds-rom.py --rom /absolute/path/to/clean.nds --verify-reference --validate-symbol-map
```

The report marks each main ARM9 and overlay symbol as matched or mismatched. It is a region check only, not a check of original instruction bytes.

Inspect the raw signature bytes and size metadata of a verified overlay without extracting it:
```bash
python3 scripts/inspect-nds-rom.py --rom /absolute/path/to/clean.nds --verify-reference --inspect-overlay-id 10
```

This reports the first/last 16 bytes, file size, RAM size and BSS size. It does not classify compression or decompress the data.

Extract a verified ARM9 overlay as raw bytes (replace the overlay ID and output path after the inspector identifies the target overlay):
```bash
python3 scripts/inspect-nds-rom.py --rom /absolute/path/to/clean.nds --verify-reference --extract-overlay-id 10 --overlay-output /absolute/output/overlay_0010.raw
```

The overlay file may be compressed. Raw extraction is not disassembly readiness; no decompression is attempted by this script.

ARM/Thumb outputs are candidates for manual inspection. The script does not infer instruction mode or certify hook bytes. Symbols belonging to overlays are skipped because this tool extracts only the main ARM9 binary.

## Safety
ROM and extracted ARM9 code must remain local and outside the public repository. The extraction/disassembly options require the upstream reference checksum to pass. Do not upload the ROM, ARM9 binary, extracted game assets or private SDK headers.

## Next
**BUILD 035 — NDS Inspector CI Tests & Exact-Image Gate Integration.** Run the synthetic parser tests in CI, connect the inspector's reference-hash logic to the build preflight protocol, and document the overlay extraction work still required for Player constructor/destructor symbols.