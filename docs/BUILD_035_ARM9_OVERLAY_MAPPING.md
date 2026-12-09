# BUILD 035 — ARM9 Overlay Table Mapping & Exact-Image Readiness

**Status:** the local NDS inspector parses ARM9 overlay metadata, resolves Player lifecycle symbol addresses to candidate overlays and can extract a verified overlay as raw bytes. Nine synthetic tests passed in CI run `48314852986`. No real ROM has been inspected.

## 1. Overlay metadata support
`scripts/inspect-nds-rom.py` now reads:
- FAT offset and size from the NDS header;
- ARM9 overlay table offset and size;
- each 32-byte ARM9 overlay record;
- the associated FAT file ID, file offset and file size;
- RAM address, initialized size, BSS size and static initializer range.

It rejects invalid table bounds, invalid entry sizing, missing FAT file IDs and overlay files outside the ROM image.

## 2. Player symbol mapping
The inspector checks these pinned symbol addresses against ARM9 overlay RAM ranges. The exact pinned `symbols9.c` groups the symbols into these overlay sections:
- `arm9_ov0`: `Actor::spawnActor` (`0x020A0B64`) and `StageEntity::destroy` (`0x02099884`).
- `arm9_ov10`: `Player` constructor (`0x021090DC`), destructor (`0x02109064`) and deleting destructor (`0x02108FE4`).
- Main `arm9`: `Game::spawnPlayer/getPlayer/setPlayer` and the packet sequencer functions.

When the exact ROM is supplied locally, the report will identify the overlay ID whose RAM range contains each address and compare it with the pinned symbol-section expectation. This is metadata mapping only; it does not extract or decompress overlay binaries yet.

## 3. Full CI results
GitHub Actions run `48314852986` (`Four-player prototype checks`) passed:

| Suite | Passed | Failed |
|---|---:|---:|
| Roster mapping | 36 | 0 |
| Roster wire protocol | 26 | 0 |
| Lobby simulator | 26 | 0 |
| Player object registry | 32 | 0 |
| Input router | 26 | 0 |
| Actor/player filter | 30 | 0 |
| Camera binding | 21 | 0 |
| Campaign save | 16 | 0 |
| Unified runtime facade | 37 | 0 |
| NDS inspector | 8 | 0 |
| Build preflight | 7 | 0 |

**Total: 266 passed, 0 failed.**

Workspace workflow `48314853227` also passed.

## 4. Remaining overlay work
- Identify whether the target overlay files are compressed and determine the exact decompression format from the real image/tooling.
- Extract the relevant ARM9 overlays to local paths outside the repository.
- Disassemble Player constructor/destructor candidates in both ARM and Thumb modes.
- Match each candidate to original bytes and validate the reference symbol table against the exact ROM.

## 5. Current blocker
The inspector has only been exercised against synthetic NDS headers. It has not been run against a real base image because no ROM is present in the workspace. No ARM9 or overlay binary has been extracted, no hook bytes have been verified, and no ROM build has occurred.

## 6. Next
**BUILD 036 — Overlay Extraction & Decompression Readiness.** Add a conservative local-only overlay extraction path after determining the exact overlay compression conventions, with strict file bounds and no writes inside the public repository. If the format cannot be established from reliable evidence, keep extraction disabled rather than guessing.