# BUILD 037 — Bounded Nitro LZ77 Decoder & Overlay Compression Gate

**Status:** a standalone decoder for the 0x10 Nitro LZ77 stream format has been added to the local inspector and verified in GitHub Actions run `48316873133`. Fourteen NDS inspector tests passed. No extracted game overlay has been decompressed.

## Decoder behavior
`decompress_nitro_lz77()`:
- accepts only the 0x10 stream marker;
- reads the 24-bit little-endian decompressed size;
- enforces a caller-supplied maximum output size;
- optionally checks an expected output size;
- handles literal bytes and 12-bit-distance back-references;
- rejects truncated headers, flag groups, literals and back-references;
- rejects references before the beginning of output;
- caps a final back-reference to the remaining declared output size.

## Critical safety boundary
The decoder is a reusable format helper, not an overlay auto-detection system. The inspector does not automatically call it when an overlay is extracted. An explicit `--decompress-overlay-id` operation is available only after the base ROM checksum passes, and it requires a 0x10 header plus a declared decompressed size exactly equal to the overlay table's `ram_size`, with a 16 MiB output cap. Other formats, overlay footers and platform-specific compression flags remain unsupported.


Explicit local decode, only after raw metadata inspection confirms the 0x10 header and expected RAM size:
```bash
python3 scripts/inspect-nds-rom.py --rom /absolute/path/to/clean.nds --verify-reference --decompress-overlay-id 10 --decompressed-output /absolute/output/overlay_0010.dec
```

This command has not been run against the real game overlay. A successful synthetic test is not evidence that overlay 10 uses this format.

## Test coverage
- Literal-only stream.
- Repeated data via back-reference.
- Unsupported marker.
- Truncated header, literal and back-reference.
- Back-reference before output start.
- Maximum output size and expected-size mismatch.

## Current evidence
- The pinned reference symbol table places Player code in ARM9 overlay 10 and actor/StageEntity lifecycle functions in overlay 0.
- The local inspector can parse overlay metadata, map symbol addresses, inspect raw head/tail bytes and extract raw FAT file bytes after ROM checksum verification.
- `devkitPro/ndstool` raw extraction behavior was inspected at commit `76e8b681bb225d945a48852821e03114e6c7ce1c`; it copies overlay files and does not provide evidence that this target overlay uses 0x10 compression.
- No real ROM or overlay bytes have been inspected.

## Next
**BUILD 038 — Exact Overlay Format Identification.** Use the local inspector against the verified base image, examine overlays 0 and 10, compare file size/RAM size and signatures, and only run the decoder when the actual stream header and decompressed size validate. If the overlays are uncompressed or use another format, keep the 0x10 decoder unused.