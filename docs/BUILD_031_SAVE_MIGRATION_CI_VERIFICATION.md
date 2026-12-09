# BUILD 031 — Save Migration, Range & Corruption Verification

**Status:** campaign save extension passed GitHub Actions with exhaustive single-bit mutation coverage and signed 32-bit boundary checks.

## 1. CI results
Run `48312986737` — `Four-player prototype checks` — completed successfully.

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
| Build preflight | 7 | 0 |

**Total: 220 assertions passed, 0 failed.**

## 2. Save-specific verification
- Four-player save round-trip.
- Legacy two-player slot 0/1 migration while initializing slots 2/3 to zero.
- 32-bit signed lives, score, coins and star-coin counter boundary preservation.
- Unknown version, bad magic, truncated length, insufficient output capacity and invalid player count rejection.
- Single-bit mutation sweep over every bit of the 88-byte blob.
- Host-authority check rejects save data from a non-host AID.

## 3. Persistence boundary
The save extension remains a separate 88-byte sidecar format. No vanilla save offsets or checksums have been patched. The actual place to store this extension, atomic write behavior, flash-save capacity and migration from a real DS save file remain unverified.

## 4. Current technical boundary
The 220 passing assertions cover host-side prototypes. They do not prove the game engine can create four Player objects, render four participants, run four-way collisions, or communicate across four Android emulators. The prototypes are not yet linked into the upstream NSMB Co-op module.

## 5. Next
**BUILD 032 — Four-Player Runtime Integration Architecture & Final Go/No-Go.** Consolidate the prototype interfaces into one engine integration design, enumerate the remaining exact-ROM and runtime dependencies, and decide whether the current two-player binary can be extended safely or requires a rebuilt engine layer.