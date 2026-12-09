# BUILD 007 — Exhaustive Player & Network Source Inventory

**Status:** static inventory from the pinned upstream source, with targeted code searches and direct file inspection. No upstream source was changed. No ROM was built. No emulator or device tests were run.

**Project repository:** `mulamidimuka-dev/blizzard-game-studio`  
**Upstream repository:** `ShaneDoyle/nsmb-coop`  
**Audited upstream revision:** `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`  
**Previous report:** `docs/BUILD_006_FOUR_PHONE_ARCHITECTURE_AUDIT.md`

## 1. Executive result

The source inventory confirms that four-player support is a cross-module change, not a single network constant change.

The strongest blockers now identified are:

1. Two-slot gameplay state in `CoopPlayer.cpp`, `CoopCamera.cpp` and `CoopStage.cpp`.
2. Explicit two-player title-session and launch logic in `TitleCoopMenu.cpp`.
3. Two-player-only lives, power-up and inventory serialization in `CoopSave.cpp`.
4. A world-map lives display that loops over exactly two players.
5. A flagpole positioning function explicitly marked as not fully prepared for more than two players.
6. Several systems that already loop over `Game::getPlayerCount()`, which are useful foundations but do not prove four-player safety.

There is also a positive networking finding: `DesyncGuard.cpp` already checks wireless console slots 0 through 3. This is a four-slot-aware part of the current code, but it is not evidence that session setup, gameplay or save synchronization support four players.

## 2. Inventory method and limitations

The inventory used targeted GitHub code searches for:

- `MaxPlayerCount`, `isPlayerDead`, `connectedConsoleCount`, `localAid`
- `Game::getPlayerCount()`, literal comparisons with 2, and fixed two-element arrays
- Packet-buffer, desync and player-identity references
- Direct inspection of the most relevant co-op source files at the pinned revision

This is a focused source inventory, not a compiler-backed whole-program data-flow proof. Assembly patches, raw memory offsets, upstream game-engine internals and generated code may contain further assumptions that cannot be exhaustively proven from these searches alone. All candidate two-element arrays must be reviewed semantically before changing them: some represent camera screens, animation states, sound channels or geometric pairs rather than player slots.

## 3. Confirmed player-slot inventory

### P0 — Core player capacity

**File:** `modules/coop/include/coop/Coop.hpp`

- `Coop::MaxPlayerCount = 2`.

**Classification:** confirmed global two-player cap.

**Required change:** define one authoritative supported player capacity and validate all dependent game memory, engine player structures and per-player arrays before increasing it. Do not change this constant in isolation.

### P1 — Stage death and alive-player logic

**Files:**
- `modules/coop/include/coop/CoopStage.hpp`
- `modules/coop/source9/CoopStage.cpp`

Confirmed findings:

- `isPlayerDead[2]` is explicitly two slots.
- `getAlivePlayerID()` checks only slots 0 and 1 and returns a special value representing the two-player case.
- Other stage code branches directly on player IDs 0 and 1 when selecting alive-player behavior.
- Entrance positioning currently adjusts two spawn vectors, not an arbitrary four-player spawn roster.
- The stage intro contains a Luigi-specific lives/head display path.

**Classification:** confirmed two-player gameplay assumptions.

**Required change:** replace binary alive-player logic with a four-slot alive/dead model; define behavior for zero, one, two, three or four living players; review every caller that expects the old special return value; design deterministic four-player spawn offsets and intro presentation.

### P2 — Player animation and transient state

**File:** `modules/coop/source9/CoopPlayer.cpp`

Confirmed fixed arrays:

- `jumpedOnAnimState[2]`
- `isLookingAtTarget[2]`
- `isFlinching[2]`
- `victoryFakePlayerDeathTimer[2]`

The same file also contains several loops using `Game::getPlayerCount()`, which are count-driven rather than visibly hard-coded to two.

**Classification:** fixed-size player-indexed state candidates; each array's indexing and lifetime must be traced before resizing.

**Required change:** confirm each array is indexed by game player ID, then resize and audit all readers/writers. Check that any assembly hooks or fixed offsets do not assume exactly two players.

### P3 — Camera and view tracking

**File:** `modules/coop/source9/CoopCamera.cpp`

Confirmed two-slot state:

- `playerTarget[2]`
- `playerLerping[2]`
- `playerLerpingZoom[2]`
- `playerZoom[2]`
- External stage zoom storage is declared as `CoopSym_Stage_zoom[2]`.

The file also loops over `Game::getPlayerCount()` for some shared-camera and update operations, but it iterates fixed arrays using `NTR_ARRAY_SIZE(playerTarget)` in initialization/reset paths.

**Classification:** confirmed two-slot camera state mixed with count-driven logic.

**Required change:** first establish whether the underlying vanilla engine camera arrays and view count can represent four players. If not, a game-engine-level redesign is required; resizing only the mod's arrays would not be enough. Define four-player spectator targets, view transitions, zoom and shared-camera behavior.

### P4 — Flagpole and end-of-level state

**Files:**
- `modules/coop/source9/fixes/flagpole/Flagpole.cpp`
- `modules/coop/source9/fixes/flagpole/Player.cpp`
- `modules/coop/include/coop/fixes/flagpole/Flagpole.hpp`

Confirmed findings:

- Player ordinal, score sprite and render bookkeeping arrays are sized by `Coop::MaxPlayerCount`.
- Temporary player pointer arrays are also sized by the same constant.
- `adjustPlayerPositions()` explicitly contains the comment: “this function is not fully prepared for more than 2 players”.
- Player stacking and ordinal calculations are based on the active players grabbing the pole.

**Classification:** confirmed known four-player blocker.

**Required change:** implement stable ordering for up to four players, non-overlapping vertical stacking, score sprite capacity, missed-pole handling, simultaneous grab/slide completion and all-dead/partially-dead cases. Test every combination of players grabbing the pole.

### P5 — World-map lives presentation

**File:** `modules/coop/source9/fixes/worldmap/WorldmapOAM.cpp`

Confirmed finding:

- Lives UI iterates `for (u32 i = 0; i < 2; i++)`.

**Classification:** confirmed two-entry world-map HUD.

**Required change:** design a readable four-player lives presentation that fits the DS screen and does not overwrite other UI. Confirm whether four-player save data is available before displaying it.

### P6 — Save and progression state

**File:** `modules/coop/source9/CoopSave.cpp`

Confirmed findings:

- Luigi's backup lives, power-up and inventory power-up are saved separately.
- The save packing functions encode only player slots 0 and 1 into two halves of a 32-bit value.
- Lives and power-up restore functions explicitly set player 0 and player 1.
- Host-only save writing is currently gated by `Net::localAid != 0`.

**Classification:** confirmed two-player serialization and host-authority assumptions.

**Required change:** define a versioned four-player save representation, migration behavior for existing two-player saves, per-player lives/power-up/inventory persistence and a single authoritative save owner. Avoid silently reinterpreting the current packed save fields.

### P7 — Title session, settings and launch

**File:** `modules/coop/source9/vanilla/titlescreen/TitleCoopMenu.cpp`

Confirmed findings:

- Received player settings are dimensioned by `Coop::MaxPlayerCount`.
- Host nickname display is gated by `Net::connectedConsoleCount == 2`.
- Guest/host identity lookup uses wireless AID slots, but game player settings are copied only up to `Coop::MaxPlayerCount`.
- Launch initializes only two character entries through `CoopSym_vsConsoleCharacters[2]`.
- `Game::luigiMode` is assigned from `Net::localAid`.
- Existing UI assets and menu layout are explicitly two-player assets.

**Classification:** confirmed two-player session and launch flow.

**Required change:** implement a four-member roster with stable mapping between wireless AID and game player ID, readiness state for every peer, four character choices, timeout and disconnect policy, and a redesigned selection UI. Validate the maximum wireless peer count and parent/child roles against the emulator implementation.

### P8 — Widescreen per-player settings

**Files:**
- `modules/widescreen/include/widescreen/widescreen.hpp`
- `modules/widescreen/source9/widescreen.cpp`
- `modules/coop/source9/VSConnect.cpp`

The widescreen module contains two-slot arrays such as `enabled[2]` and `shouldApply[2]`, while the VSConnect packet extension stores a single extra setting byte for the existing two-player flow.

**Classification:** likely player-indexed two-slot feature state, requiring compatibility and packet review.

**Required change:** if four-player widescreen is supported, resize the correct per-player state and redesign settings transfer. If it is not supported, explicitly define a consistent fallback for players 3 and 4.

## 4. Networking and synchronization inventory

### N1 — Wireless AID and game player identity

**File:** `TitleCoopMenu.cpp`

The source uses `Net::localAid`, parent/child lookup functions and wireless AID-indexed received settings. The title code demonstrates that AID slots are not automatically equivalent to a complete game-player roster: the current game launch path copies only two player settings.

**Required change:** introduce and validate an explicit mapping:

- wireless AID → stable session member
- stable session member → game player slot
- game player slot → character, input owner and save record

Never use an AID as an unchecked array index in a four-player gameplay system.

### N2 — Desynchronization guard

**File:** `modules/coop/source9/DesyncGuard.cpp`

Positive finding:

- `checkMarkerDesync()` loops over AIDs 0 through 3.
- It skips slots not marked connected and compares marker bits from connected peers.

**Classification:** existing four-slot-aware check, not a complete four-player proof.

**Required change:** verify the underlying Net API's semantics for four peers, packet-byte availability, marker synchronization, timing and behavior when peers join/leave. Confirm that all four peers enter and exit desync recovery scenes on the same deterministic frame.

### N3 — Packet transfer helper

**Files:**
- `modules/coop/include/coop/Packet.hpp`
- `modules/coop/source9/Packet.cpp`

The custom packet helper accepts a sender AID, send/receive buffers, packet size and completion callback. The current audit has not proven that every packet use is broadcast to all peers or that transfer sequencing is safe with three guests.

**Required change:** enumerate every call site, identify sender/recipient semantics, maximum packet size, sequencing, retransmission and callback behavior. Build a packet matrix before changing transfer code.

### N4 — Session teardown and host lifecycle

**File:** `TitleCoopMenu.cpp`

The title flow has a central network shutdown path that destroys the packet buffer, stops the connection and shuts down wireless. The current audit does not establish four-peer host migration or guest rejoin support.

**Required change:** define explicit host-loss and guest-loss policies. Initially, a safe four-player implementation may terminate the session cleanly on host loss rather than attempt unsafe host migration. Rejoin should be deferred until session identity and state restoration are proven.

## 5. Two-element arrays that must not be blindly resized

The code search also surfaced two-element arrays that may not be player-slot arrays:

- `CoopFixes::Player::sendFlyingVelocities[2]`: likely directional velocity values for two launch directions.
- `CoopFixes::Stage::forcedHCameraScroll[2]`: likely two camera/view values; verify against engine view semantics.
- `Widescreen::affineBgMtx[2]` and related arrays: may map to DS display engines or view transforms rather than player count.
- Sound decoder arrays such as `pred[2]` and `stage[2][8]`: audio-channel state, not game-player slots.
- Debug-only `draggingPlayer[2]`: developer tool state; still needs review if debug builds are expected to inspect four players.

These are review candidates, not confirmed four-player bugs. A mechanical global replacement of every `[2]` is explicitly rejected.

## 6. Existing count-driven code worth preserving

Searches found multiple loops based on `Game::getPlayerCount()`, including examples in:

- `CoopCamera.cpp`
- `CoopStage.cpp`
- `CoopPlayer.cpp`
- `fixes/flagpole/Flagpole.cpp`
- Boss and enemy fixes such as `BowserJr.cpp`, `MontyTank.cpp`, `Whomp.cpp`, `Thwomp.cpp`, `SledgeBro.cpp`
- `WarpCannon.cpp` and `RedRing.cpp`

These are promising foundations. Each still needs testing for assumptions elsewhere in the called functions, fixed arrays, camera count, event ordering and collision behavior.

## 7. File-by-file change map

| Priority | File / area | Finding | Planned work |
|---|---|---|---|
| P0 | `Coop.hpp` | Global capacity is 2 | Capacity and invariant design |
| P0 | `TitleCoopMenu.cpp` | Session, settings and launch are 2P | Four-peer roster and menu |
| P0 | `CoopStage.hpp/.cpp` | Two-slot death state and binary alive logic | Generalize stage state |
| P0 | `CoopPlayer.cpp` | Several two-slot transient arrays | Trace and resize player state |
| P0 | `CoopCamera.cpp` | Two-slot camera state and external 2-view dependency | Engine camera feasibility |
| P0 | `CoopSave.cpp` | Two-player packed save format | Versioned 4P save model |
| P0 | `Flagpole.cpp` / `Player.cpp` | Explicit TODO for >2 players | Redesign and test |
| P1 | `WorldmapOAM.cpp` | HUD loop fixed at 2 | Four-player HUD |
| P1 | `widescreen.cpp/.hpp`, `VSConnect.cpp` | Two-slot settings/packet extension | Four-slot settings or fallback |
| P1 | `Packet.cpp/.hpp` | Sender-AID transfer helper | Call-site and peer semantics audit |
| P1 | `DesyncGuard.cpp` | Already checks AIDs 0–3 | Validate timing and four-peer behavior |
| P2 | Boss/enemy fixes | Many count-driven loops | Regression coverage |
| P2 | Debug tools | Some two-slot developer state | Optional four-player debug support |

## 8. Recommended implementation sequence

1. **BUILD 008 — Engine Capacity & Net API Verification:** inspect the pinned NSMB engine headers and implementation for player arrays, player count, local wireless peer limits, AID lifecycle and camera/view structures. This is the critical feasibility gate.
2. **BUILD 009 — Four-Slot Session/Roster Design:** define player identity, host authority, readiness, settings and disconnect behavior without gameplay changes.
3. **BUILD 010 — Four-Slot Core State:** implement a four-slot state model on a dedicated branch, only after engine capacity is proven.
4. **BUILD 011 — Stage/Camera/Respawn:** implement and test four-player stage behavior.
5. **BUILD 012 — Save/UI/Flagpole:** implement persistent player state and four-player end-of-level behavior.
6. **BUILD 013 — Packet/Desync Reliability:** verify packet semantics and recovery with 2, 3 and 4 peers.
7. **BUILD 014 — Emulator/Device Compatibility:** test the exact NSMB Co-op build with four separate Android phones.

The exact scope may change if BUILD 008 discovers a hard limit in the vanilla DS engine or emulator wireless layer.

## 9. Acceptance gates and current truth

| Gate | Status |
|---|---|
| Upstream commit pinned | Confirmed |
| Global two-player cap located | Confirmed |
| Major player-indexed source areas inventoried | Initial inventory completed |
| All engine/assembly player limits proven | Pending |
| Four-peer Net API capacity proven | Pending |
| Four-player architecture implemented | Not started |
| Four-player patch compiled | Not built |
| Four-phone NSMB session tested | Not tested |
| Playable four-player delivery | Not available |

## 10. Decision

**Do not begin changing the global player count yet.** The next mandatory step is BUILD 008, verifying the underlying game engine's actual player capacity, camera/view structures and DS wireless peer constraints. If the engine itself cannot support four active players safely, the project will need a deeper engine-level approach rather than a superficial mod patch.

No ROM, private Nitro SDK headers or copyrighted game assets are needed for this source-inventory report. Keep them out of GitHub and CI.
