# BUILD 016 — AID/Player Slot Migration Inventory

**Status:** source-level inventory completed for the pinned upstream co-op module. No source code changed. This is a migration map, not a four-player implementation.

## 1. Scope and reproducibility
- Upstream: `ShaneDoyle/nsmb-coop` at `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`.
- Reference headers: `MammaMiaTeam/NSMB-Code-Reference` at `5ebd4318e438234f1cd9ef2686783009a6d4834f`.
- Search and full-file inspection focused on `modules/coop/`, with exact pinned file fetches for high-risk call sites.
- The inventory is source-level. It does not include an exact-ROM disassembly or runtime trace.

## 2. High-risk direct AID use
The upstream code search returned seven source files with `Net::localAid` references:

| File | Observed coupling | Required change |
|---|---|---|
| `modules/coop/source9/vanilla/titlescreen/TitleCoopMenu.cpp` | local AID selects Luigi mode; settings indexed by AID | roster handshake and AID-to-slot translation |
| `modules/coop/source9/fixes/worldmap/Worldmap.cpp` | local AID returned as local player ID and used for powerup lookup | resolve through explicit player-slot map |
| `modules/coop/source9/CoopSave.cpp` | nonzero AID treated as non-host | use elected host identity, not a hard-coded AID rule |
| `modules/coop/source9/DesyncGuard.cpp` | local AID selects sender-side save restoration | use mapped host/sender identity |
| `modules/coop/source9/scenes/DesyncScene.cpp` | local AID indexes widescreen state | index by mapped player slot or console-local display state |
| `modules/coop/source9/Packet.cpp` | local AID selects send vs receive buffer behavior | validate sender and per-peer transfer semantics for four peers |
| `modules/dsimodewarn/source9/DSiModeScene.cpp` | local AID indexes widescreen display state | verify console-local vs player-slot meaning |

Every one of these sites must be reviewed. A blanket text replacement of `Net::localAid` is unsafe because some uses are genuinely console-local while others currently assume player identity.

## 3. Lobby and identity blockers
`TitleCoopMenu.cpp` contains the strongest immediate four-player blockers:
- `receivedSettings[Coop::MaxPlayerCount][SettingsSize]` is two rows while `MaxPlayerCount` is 2.
- The settings callback writes `receivedSettings[aid]`; an AID of 2 or 3 would exceed the current two-row table.
- `syncedAidMask` is compared to `0b11`, not a four-peer acknowledgement mask.
- `updateLink()` requires `connectedConsoleCount == 2`.
- Host discovery and guest selection are written around one host plus one child.
- `launch()` copies only two players' settings and selects Mario/Luigi from local AID.

These are correctness and memory-safety blockers. The lobby cannot be upgraded by changing only the `connectedConsoleCount` comparison.

## 4. Pairwise partner assumptions
Search found explicit `playerID ^ 1` / `linkedPlayerID ^ 1` partner resolution in:
- `modules/coop/source9/CoopStage.cpp` (multiple respawn, spectate, camera-follow and partner paths);
- `modules/coop/source9/CoopPlayer.cpp`;
- `modules/coop/source9/fixes/Stage.cpp`;
- `modules/coop/source9/CoopSettings.cpp` also requires a manual full-file review for partner and ownership assumptions.

XOR with 1 is a two-player-only partner rule. Four-player behavior requires a defined relationship for each system: nearest teammate, host, same view, rescue target, or team-wide operation. These meanings are not interchangeable, so there is no safe global replacement.

## 5. Player storage, camera, and gameplay inventory
| File / subsystem | Evidence | Priority |
|---|---|---|
| `modules/coop/include/coop/Coop.hpp` | `MaxPlayerCount = 2` | P0: global contract |
| `modules/coop/source9/CoopStage.cpp` | explicit branches for IDs 0 and 1; resets player 0 and 1 individually; pairwise XOR partner logic | P0 |
| `modules/coop/include/coop/CoopStage.hpp` | per-player state sized by `MaxPlayerCount` | P0 |
| `modules/coop/source9/CoopCamera.cpp` | `playerTarget[2]`, `playerLerping[2]`, `playerLerpingZoom[2]`, `playerZoom[2]`, and external `CoopSym_Stage_zoom[2]` | P0 |
| `modules/coop/source9/fixes/worldmap/WorldmapOAM.cpp` | lives HUD loop hard-coded to two | P1 |
| `modules/coop/source9/fixes/flagpole/Flagpole.cpp` | several player arrays sized by `MaxPlayerCount`; multi-player ordering and pole-player logic needs semantic review | P1 |
| `modules/coop/source9/fixes/flagpole/Player.cpp` | uses `linkedPlayerID` for per-player flagpole state | P1 |
| `modules/coop/source9/CoopSave.cpp` | explicit Luigi/player-1 save backup and packed two-player save fields | P0 |
| `modules/coop/source9/fixes/worldmap/Worldmap.cpp` | level load passes player mask 3 and character IDs 0 and 1 | P0 |
| `modules/coop/source9/vanilla/titlescreen/TitleCoopMenu.cpp` | two-player lobby, settings and character identity | P0 |

Other boss and enemy fix modules use `linkedPlayerID` or receive player IDs. Their call sites must be audited after the player-slot API is established, especially boss controller, Bowser, Bowser Jr., Petey Piranha, Sledge Bro, Lakitu Spawner, Jumping Cheep Cheep and related actor logic.

## 6. Cross-reference constraints outside the co-op module
The pinned engine reference also declares:
- `Input::consoleKeys[4]`, but `playerMapping[2]`, `playerKeysHeld[2]`, `playerKeysPressed[2]`, and other virtual-player state arrays sized for two;
- `Wifi::MaxConsoleCount = 4` and `Net::MaxConsoleCount = 4`;
- the base game player storage and several entity/collision structures previously audited as two-player.

Therefore the co-op module migration must be coordinated with the engine-reference player storage, input routing, actor creation/destruction, collision and camera systems. Expanding the co-op constant alone would make existing arrays grow in some files while leaving base engine storage and hard-coded assembly unchanged.

## 7. Recommended dependency order
1. **P0 — Engine player-slot foundation:** four Player object slots, lifecycle, actor ownership, safe allocation and destruction, collision and stage transition contracts.
2. **P0 — Identity and roster API:** immutable session roster, explicit AID↔slot mapping, validation and generation checks.
3. **P0 — Input routing:** map each console's input to its assigned virtual player slot; expand every two-player input table and consumer.
4. **P0 — Lobby and launch:** four-player handshake, four settings rows, full acknowledgement mask, character selection and deterministic launch barrier.
5. **P0 — Stage/world map/save:** four-player spawn/load, world-map representation, host-authoritative save format and four-slot persistence.
6. **P0 — Camera/render/collision:** camera target state, multi-view policy, collision flags and stage object/player references.
7. **P1 — Gameplay systems:** respawn, partner interactions, flagpole, bosses, enemy targeting, HUD, pause and all direct player-ID assumptions.
8. **P1 — Network recovery:** disconnect/rejoin policy, desync snapshots, packet ordering and deterministic roster restoration.
9. **P2 — Performance validation:** memory budget, frame time, wireless reliability and four-phone emulator compatibility.

## 8. BUILD 016 decision
**NO-GO for editing gameplay systems yet.** The player-slot foundation and explicit AID mapping must be designed first. A source-wide mechanical `2 → 4` change or `^ 1` replacement would be unsafe.

**GO for the next architecture step:** define the engine-facing four-player identity, storage, lifecycle and input API as a versioned contract before implementation.

## 9. Verification
- Source search inventory and pinned-file inspection: completed.
- BUILD 014 preflight harness: 7 passed, 0 failed.
- No source code changed.
- No exact-ROM disassembly, compilation, emulator session or four-phone test performed.

## 10. Next
**BUILD 017 — Four-Player Core Contract & Engine Migration Design.** Specify the player-slot registry, AID mapping, spawn/despawn lifecycle, input routing, collision identity, camera/view policy and save ownership in one coherent engine-facing design. Keep it documentation-only until its interfaces and memory assumptions are internally consistent.