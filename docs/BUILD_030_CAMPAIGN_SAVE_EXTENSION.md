# BUILD 030 — Four-Player Campaign Save Extension

**Status:** standalone versioned four-slot save extension implemented and GitHub Actions verified: 16 passed, 0 failed (run `48312986737`). It does not write into the original DS save file or change the vanilla save format.

## Added files
- `prototype/four-player/CampaignSave.hpp`
- `prototype/four-player/CampaignSave.cpp`
- `tests/test-campaign-save.cpp`

## Data format
- Magic: `BGS4`.
- Version: 1.
- Player count: 1–4.
- Four fixed records, each 19 bytes: 32-bit lives, score, coins and star-coin counters, plus 8-bit character ID, powerup and inventory powerup.
- Explicit little-endian serialization.
- Total blob size: 88 bytes.
- FNV-1a checksum detects accidental corruption; it is not cryptographic authentication.

## Compatibility strategy
- The extension is stored separately from the original two-player save until a real integration path is proven.
- `LegacyTwoPlayerSave` migration copies legacy player slots 0 and 1 into the new format and initializes slots 2 and 3 to zero.
- No vanilla save offsets, checksum fields or Nintendo save structures are overwritten.
- Actual extraction of legacy save fields and safe persistence location remain unverified.

## Host authority
`decodeHostCampaignSave` accepts a save payload only when its transport sender AID matches the current roster's host AID. The persistent save blob contains no transient wireless AID.

## Next
**BUILD 031 — Save Migration, Range and Corruption Tests in CI.** Integrate the save suite into the host CI matrix and add exhaustive byte-mutation checks, legacy migration invariants and version rejection cases.