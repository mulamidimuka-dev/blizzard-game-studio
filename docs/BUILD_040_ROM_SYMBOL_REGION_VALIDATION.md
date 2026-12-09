# BUILD 040 — ROM Header, Overlay & Symbol Region Cross-Validation

**Status:** a machine-readable region validator has been added. It compares pinned symbol addresses with the main ARM9 load range and the ARM9 overlay table. It has only been tested against synthetic fixtures.

## Symbol groups
- Main ARM9: packet buffer/sequencer and Game player-management functions.
- ARM9 overlay 0: `Actor::spawnActor` and `StageEntity::destroy`.
- ARM9 overlay 10: Player constructor and destructor variants.

## Validator output
For each pinned symbol, the report includes:
- symbol name and reference address;
- expected region (`main_arm9`, `arm9_overlay_0` or `arm9_overlay_10`);
- detected region from the parsed ROM header/overlay RAM ranges;
- a boolean match result.

The report also includes total and matched symbol counts. A mismatch blocks the exact-image gate; it is not safe to continue with hook assumptions.

## CLI
```bash
python3 scripts/inspect-nds-rom.py --rom /absolute/path/to/clean.nds --verify-reference --validate-symbol-map
```

## Test coverage
- Synthetic main ARM9 range contains all expected main symbols.
- Synthetic overlay 0 and overlay 10 map actor/player lifecycle symbols correctly.
- Missing overlay 10 is reported as unmapped.
- Too-small main ARM9 range produces mismatches.

These tests validate range logic only. The 18-test NDS inspector suite passed in GitHub Actions run `48317632071`. The complete prototype suite reached 275 passing assertions with zero failures. They do not verify bytes, function boundaries, instruction mode, hook prologues or actual overlay decompression.

## Next
**BUILD 041 — Hook Site Original-Byte Manifest.** Define a machine-readable manifest of exact symbol names, addresses, expected regions and required instruction windows. Populate original bytes only from a checksum-verified local ROM and reject all unknown or mismatched sites.