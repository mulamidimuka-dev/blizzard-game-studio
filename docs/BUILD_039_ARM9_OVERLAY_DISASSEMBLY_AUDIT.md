# BUILD 039 — Main ARM9 & Overlay Disassembly Command Audit

**Status:** command generation for both main ARM9 and explicitly identified overlays is covered by synthetic tests. No real game binary has been disassembled.

## Main ARM9
- Uses the NDS header ARM9 load address.
- Bounds symbol windows to the extracted ARM9 image.
- Generates ARM-mode and Thumb-candidate disassembly for pinned main-ARM9 symbols.
- Skips symbols outside the main ARM9 range.

## Overlay images
`disassemble_overlay()`:
- accepts only an overlay binary whose file size exactly matches the overlay table's declared `ram_size`;
- selects only symbols assigned to that overlay ID in the pinned reference section map;
- uses the overlay's own RAM load address;
- emits ARM-mode and Thumb-candidate windows for each selected symbol;
- rejects unknown overlay IDs and size mismatches.

Overlay input must already be a valid decompressed or uncompressed image. The helper does not decide compression format and must not be pointed at a raw compressed overlay.

## CI evidence
GitHub Actions run `48317295853` passed all 16 NDS inspector tests. The full prototype workflow passed with **273 assertions, 0 failures**. Workspace run `48317295952` also passed.

## Remaining limits
- No actual `arm-none-eabi-objdump` binary was run against game instructions in CI; tests mock subprocess output and validate command construction.
- ARM/Thumb mode remains a candidate output, not automatically classified.
- No real ARM9 or overlay file has been extracted or disassembled.
- No hook original bytes have been verified.

## Next
**BUILD 040 — ROM Header, Overlay and Symbol Cross-Validation Report.** Once a real verified base image is available locally, compare all parsed ARM9/ARM7/FAT/overlay ranges with the pinned symbol section map and produce a machine-readable mismatch report before any hook work.