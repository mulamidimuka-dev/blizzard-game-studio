# BUILD 038 — Explicit Overlay Decompression Gate

**Status:** the local inspector now offers an explicit, bounded 0x10 LZ77 overlay decode operation. Synthetic decoder and overlay-size tests pass. No real overlay has been decoded.

## 1. Explicit decode operation
`--decompress-overlay-id`:
- requires the base image to pass the upstream size/hash identity gate;
- reads the selected overlay's raw FAT file bytes;
- accepts only the 0x10 Nitro LZ77 stream marker;
- requires the stream's declared output size to equal the overlay table's `ram_size`;
- caps decompressed output at 16 MiB;
- writes only to an absolute output path outside the BGS repository;
- refuses to overwrite an existing file.

Example:
```bash
python3 scripts/inspect-nds-rom.py --rom /absolute/path/to/clean.nds --verify-reference --decompress-overlay-id 10 --decompressed-output /absolute/output/overlay_0010.dec
```

## 2. What remains deliberately unsupported
- No automatic decompression based only on file size.
- No 0x11, Huffman, RLE, differential or custom overlay formats.
- No interpretation of undocumented overlay footer flags.
- No assumption that overlay 0 or 10 is compressed.

## 3. Verification
GitHub Actions run `48316873133` passed all prototype suites. The NDS inspector suite now has 14 passing tests, including a synthetic overlay whose decompressed size must exactly match the overlay RAM size.

Full CI total: **269 assertions passed, 0 failed**.

## 4. Actual-ROM gate remains open
The script has not been run against the real USA base image. The expected overlay IDs and RAM ranges have not been compared with a real overlay table. Therefore no claim is made that the Player or Actor overlays use 0x10 LZ77.

## 5. Next
**BUILD 039 — Main ARM9 Disassembly Output Audit.** Validate the disassembly command generation and output bounds against a synthetic ARM9 binary, then prepare separate overlay disassembly only after real overlay compression is identified.