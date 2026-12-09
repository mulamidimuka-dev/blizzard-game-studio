# BUILD 036 — Overlay Extraction Method & Symbol-to-Overlay Map

**Status:** overlay extraction path and symbol-to-overlay mapping are implemented and CI-verified. No real ROM has been inspected and no overlay bytes have been extracted from a real game image.

## 1. Exact pinned symbol section mapping
At `MammaMiaTeam/NSMB-Code-Reference` commit `5ebd4318e438234f1cd9ef2686783009a6d4834f`, `symbols9.c` groups the target functions as follows:

| Function | Symbol address | Reference section |
|---|---:|---|
| `Net::PacketBuffer::send/create` | `0x02010B34` / `0x02010BB0` | main `arm9` |
| `Net::Core::createPacketSequencer` | `0x02010E60` | main `arm9` |
| `Net::Core::advancePacketSequencer` | `0x02011380` | main `arm9` |
| `Game::spawnPlayer` | `0x02020590` | main `arm9` |
| `Game::getPlayer/setPlayer` | `0x02020608` / `0x02020618` | main `arm9` |
| `Actor::spawnActor` | `0x020A0B64` | `arm9_ov0` |
| `StageEntity::destroy` | `0x02099884` | `arm9_ov0` |
| `Player` constructor | `0x021090DC` | `arm9_ov10` |
| `Player` destructor | `0x02109064` | `arm9_ov10` |
| `Player` deleting destructor | `0x02108FE4` | `arm9_ov10` |

The inspector now reports the expected overlay section and the overlay ID detected from the actual ROM's overlay RAM ranges. This mapping is still pending a real image.

## 2. Raw extraction evidence
The overlay table structure was cross-checked against `devkitPro/ndstool` commit `76e8b681bb225d945a48852821e03114e6c7ce1c` (`source/overlay.h`, `source/ndsextract.cpp`). Its extraction path copies the overlay's FAT file bytes as a raw file; it does not decompress them.

The BGS inspector follows the overlay table's explicit `file_id` field to locate the FAT entry and copies the raw file to a caller-supplied absolute path outside the repository. It does not assume that overlay ID and FAT file ID are always interchangeable.

## 3. Tool behavior
After the base ROM passes the upstream size and checksum identity gate, the inspector can:
- parse ARM9 overlay metadata;
- inspect the first and last 16 raw bytes plus file/RAM/BSS sizes for a selected overlay, without classifying or decompressing it;
- map the actor and player lifecycle symbol addresses to candidate overlay IDs;
- extract one selected overlay's raw FAT file outside the repository;
- refuse to overwrite an existing output file;
- prevent ROM, overlay and metadata outputs from being written inside the public BGS worktree.

Example for the Player code section, once the real image confirms the overlay table:
```bash
python3 scripts/inspect-nds-rom.py --rom /absolute/path/to/clean.nds --verify-reference --extract-overlay-id 10 --overlay-output /absolute/output/overlay_0010.raw
```

Overlay 0 can be extracted separately for `Actor::spawnActor` and `StageEntity::destroy`.

## 4. Compression is still unresolved
Raw extraction does not establish whether the overlay is compressed. No decompressor is enabled. The next step must inspect the actual extracted file's metadata and match it to a documented Nintendo DS overlay compression convention before attempting decompression or disassembly.

## 5. CI verification
GitHub Actions run `48315282871` (`Four-player prototype checks`) passed all suites, including nine NDS inspector tests. Workspace run `48316614021` also passed.

Current total: **266 assertions passed, 0 failed**.

## 6. Next
**BUILD 037 — Overlay Compression Identification & Safe Decompression Gate.** Determine the actual overlay encoding from the exact ROM and reliable format documentation. Implement decompression only for a positively identified format, with output-size limits and round-trip/bounds tests. Otherwise retain raw extraction only.