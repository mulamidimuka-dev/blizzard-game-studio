# BUILD 039 — Main ARM9 Disassembly Command Audit

**Status:** the inspector's main ARM9 disassembly command generation is now covered by synthetic tests. No real disassembler has been run against game code.

## Verified command behavior
- Requires `arm-none-eabi-objdump` to be discoverable on PATH.
- Uses the ARM9 load address from the NDS header as `--adjust-vma`.
- Bounds each disassembly window to the extracted ARM9 image.
- Produces both default ARM-mode and `force-thumb` candidate output for each selected main-ARM9 symbol.
- Skips symbols outside the main ARM9 address range instead of treating overlay addresses as ARM9 offsets.
- Writes output files only under a caller-selected directory outside the BGS worktree.

## Synthetic test coverage
- Fake `objdump` executable discovery and subprocess result.
- Both ARM and Thumb-candidate command variants.
- Correct load address, start address and bounded output windows.
- Expected output-file creation.
- Missing disassembler rejection.

These tests verify command construction and file handling only. They do not validate actual instruction decoding, ARM/Thumb mode, symbol bytes or function semantics.

## Current target layout from the pinned symbols
- Main ARM9: packet sequencer functions and `Game::spawnPlayer/getPlayer/setPlayer`.
- ARM9 overlay 0: `Actor::spawnActor` and `StageEntity::destroy`.
- ARM9 overlay 10: `Player` constructor and destructor.

## CI
GitHub Actions run `48316873133` passed all 14 NDS inspector tests and all prototype suites. Total: **271 passed, 0 failed**.

## Next
**BUILD 040 — Overlay Disassembly Command Audit.** Add the same bounded ARM/Thumb candidate output for an explicitly extracted, positively identified overlay binary. Keep decompression and symbol mapping separate so no overlay is disassembled from an unverified raw compressed file.