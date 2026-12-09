# BUILD 008 — Engine Capacity & Net API Verification

**Status:** static verification against the exact NSMB Code Reference revision pinned by upstream. No code was modified. No ROM was compiled. No emulator or physical-device test was run.

**Project repository:** `mulamidimuka-dev/blizzard-game-studio`  
**Mod repository:** `ShaneDoyle/nsmb-coop`  
**Mod revision:** `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`  
**Pinned engine reference:** `MammaMiaTeam/NSMB-Code-Reference`  
**Engine reference revision:** `5ebd4318e438234f1cd9ef2686783009a6d4834f`  
**Pin source:** upstream `nsmbref.lock`

## 1. Executive decision

**Four-console local wireless capacity is represented in the DS networking reference, but the vanilla NSMB game engine's player data model is explicitly two-player.**

This means the target is not achievable by changing only the NSMB Co-op mod's `MaxPlayerCount` constant or by increasing a wireless peer setting.

The underlying game reference declares a large set of global player arrays with exactly two elements. It also exposes a level-loading interface with only two character parameters, and the co-op camera code relies on two view/camera slots and hard-coded two-view memory addresses.

**Decision:** a true four-character cooperative campaign requires a major engine-level rewrite of player state, player spawning/loading, camera/view management, and every consumer of those structures. This is a significantly larger project than a normal four-player mod patch. BUILD 009 must first define a realistic architecture and determine whether the engine can be safely extended without overwriting unrelated memory.

## 2. Network capacity: four consoles

### 2.1 Wireless and network constants

Pinned reference files:

- `include/nsmb/core/wifi/types.hpp`
- `include/nsmb/core/net/types.hpp`
- `include/nsmb/core/net/core.hpp`
- `include/nsmb/core/net/packet.hpp`

Confirmed declarations:

- `Wifi::MaxConsoleCount = 4`.
- `Net::MaxConsoleCount = Wifi::MaxConsoleCount`.
- `Net::Core::initialize(s8 maxConsoles)` accepts a console-count parameter.
- Network console information, state, packet sequencers and packet buffers use the four-console maximum.
- `Net::PacketSequencer::buffers` is dimensioned by `MaxConsoleCount`.
- `Net::PacketBuffer::buffers` is also dimensioned by `MaxConsoleCount`.
- Packet sequencer state arrays are dimensioned by `MaxConsoleCount`.

**Interpretation:** the reference's network data model reserves four console slots. This is consistent with one host plus up to three guests, not four guests plus a host.

**Important limitation:** the header constants do not prove that the NSMB Co-op session initialization, the emulator's implementation, or this particular mod can establish a stable four-console session. That still requires runtime testing.

## 3. Game player capacity: hard two-slot structures

Pinned reference file:

`include/nsmb/game/stage/player/common.hpp`

The vanilla engine declares the following global player arrays with exactly two entries:

- `playerPowerup[2]`
- `playerDead[2]`
- `playerInventoryPowerup[2]`
- `playerCharacter[2]`
- `playerMegaTimer[2]`
- `playerMegaDestructionScore[2]`
- `playerMiniShockedTimer[2]`
- `playerStarmanTimer[2]`
- `playerVSPipeState[2]`
- `players[2]` (player object pointers)
- `playerLives[2]`
- `playerBattleStars[2]`
- `playerStarCoins[2]`
- `playerCoins[2]`
- `playerScore[2]`
- `playerDisplayedStars[2]`
- `playerDeaths[2]`
- `playerCollectedStars[2]`
- `playerJumpPressedRingBuffer[2][4]`
- `playerJumpHeldRingBuffer[2][4]`

The same header declares `playerCount` as a scalar, and exposes functions such as `getPlayer(s32 playerID)`, `setPlayer(s32 playerID, Player*)` and `setPlayerCount(s32 count)`.

**Interpretation:** a variable player count API does not imply variable storage capacity. The engine's backing arrays are statically sized for two player records.

**Risk:** setting the count to 3 or 4 without replacing the storage and every dependent memory access risks out-of-bounds reads/writes and memory corruption.

## 4. Level-loading interface is two-character

Pinned reference file:

`include/nsmb/game/game.hpp`

The engine's `Game::loadLevel(...)` declaration takes two explicit character parameters:

- `character1`
- `character2`

It also takes a player mask and a player ID, but does not expose four character slots.

**Interpretation:** stage loading and player construction are designed around two characters. A four-player extension must change the loading contract and inspect the corresponding implementation and assembly call sites, not just the C++ declaration.

## 5. Camera and view architecture: two-slot dependency

Upstream mod file:

`modules/coop/source9/CoopCamera.cpp`

Confirmed code:

- `playerTarget[2]`
- `playerLerping[2]`
- `playerLerpingZoom[2]`
- `playerZoom[2]`
- external `CoopSym_Stage_zoom[2]`
- camera coordinates and widths read from fixed addresses using two indexed camera slots.
- shared-camera code averages `cameraPos[0]` and `cameraPos[1]`.
- initialization and reset iterate the two-entry arrays.

**Interpretation:** the existing mod supports two camera/player views and contains fixed assumptions about the two DS display/view contexts. Four phones each having their own screen does not automatically create four independent player views inside the same game instance.

**Required research:** map the exact engine memory layout for camera positions, camera bounds, screen/view IDs, stage layout, bottom-screen rendering and player view ownership. No safe four-camera expansion can be proposed from the current header declarations alone.

## 6. Player object capacity and API

Pinned reference file:

`include/nsmb/game/stage/player/common.hpp`

The global `players[2]` array stores pointers to the active player objects. Many engine functions index player state by a numeric player ID.

**Interpretation:** creating two additional Player objects requires more than allocating memory for two extra C++ objects. Every engine subsystem that reads the global player table must understand the new slots, including update loops, rendering, collision, input, animation, stage transitions, actor targeting, player death and save state.

The current static audit has not proven that the engine's process manager, actor pools, graphics resources or memory heaps have spare capacity for two additional active player objects.

## 7. What the four-console network finding does and does not prove

| Question | Finding |
|---|---|
| Does the pinned network reference define four console slots? | Yes |
| Does this prove one host plus three guests can connect in this exact mod? | No, runtime test required |
| Does vanilla NSMB store four player objects? | No, the exposed global player array has two entries |
| Does vanilla NSMB store four lives/power-up/character records? | No, the inspected arrays have two entries |
| Does the level loader expose four character parameters? | No, two explicit character parameters |
| Does the current co-op camera support four player views? | No evidence; inspected code has two-slot state and fixed two-view logic |
| Can a simple `MaxPlayerCount = 4` change safely enable four-player gameplay? | No |

## 8. Feasibility conclusion

### Network layer

**Promising, not validated.** Four console slots exist in the pinned network reference. Emulator compatibility and the mod's runtime session setup remain to be tested.

### Game player model

**Not four-player capable in its current form.** Core player storage and multiple player records are statically sized for two.

### Camera/view model

**Two-view design in the inspected implementation.** A four-phone arrangement does not remove the need to rewrite internal view ownership and stage camera logic.

### Overall project

A true four-player NSMB DS campaign is technically a major engine-reverse-engineering and engine-extension project. It may be possible, but the inspected public declarations do not establish that it can be done safely within the existing mod architecture or within the constraints of the user's phone-only build environment.

No guarantee of feasibility or delivery date is made at this stage.

## 9. Recommended architecture decision for BUILD 009

Before writing code, compare two implementation strategies:

### Strategy A — Extend the original game engine to four active players

Required work:

1. Create four-slot replacements for all global player records.
2. Trace every absolute memory address and assembly hook that indexes player state.
3. Extend player creation, stage loading, character selection and spawn masks.
4. Redesign camera/view ownership and screen rendering.
5. Rework collision, actors, bosses, transitions, world map, lives and saves.
6. Validate heap, object pool, graphics and per-frame CPU/memory budgets.
7. Preserve two-player compatibility as a regression target.

**Risk:** very high. This is a substantial engine fork, not a small mod update.

### Strategy B — Keep the original two-player engine and redesign the multiplayer experience

This does not meet the user's exact requirement of four simultaneously active characters in one shared level. It may be useful as a technical prototype, but it must not be marketed as four-player co-op.

**Decision:** Strategy A is the only one of these two strategies that can satisfy the locked requirement. BUILD 009 should produce a detailed feasibility/change map for Strategy A and explicitly list any engine-level blockers before implementation authorization.

## 10. Required BUILD 009 investigations

- Trace every global player array and its absolute memory address.
- Locate implementations of `Game::setPlayerCount`, `Game::spawnPlayer`, `Game::getPlayer` and `Game::loadLevel`.
- Trace all assembly hooks that read/write player IDs, player pointers and player-indexed arrays.
- Map camera and stage view memory, including all fixed two-slot addresses used by the mod.
- Determine the actual wireless initialization count and emulator local-wireless peer limit.
- Determine whether four Player objects fit in the DS memory/heap/object-pool budget.
- Produce a complete four-slot migration map before any source edit.

## 11. Current status

| Gate | Status |
|---|---|
| Pinned engine reference identified | Confirmed |
| Four console slots in network headers | Confirmed |
| Vanilla player global arrays are two-slot | Confirmed |
| Level loader exposes two character parameters | Confirmed |
| Mod camera has two-slot dependencies | Confirmed |
| Complete engine memory map | Pending |
| Four-player object/heap budget | Pending |
| Emulator four-console NSMB session | Not tested |
| Four-player engine extension implemented | Not started |
| ROM patch compiled | Not built |
| Four-phone gameplay tested | Not tested |

## 12. Final decision

**BUILD 008 confirms a major engine-level blocker.** The network reference reserves four console slots, but the game's active player model is built around two. Do not increase the mod's player count yet.

Next step: **BUILD 009 — Four-Player Engine Extension Feasibility & Change Map.** It must trace implementations and memory dependencies, then determine whether four active Player objects can be supported safely before implementation begins.

No ROM, private Nitro SDK headers or copyrighted game assets are needed for this documentation task. Keep them out of GitHub and CI.
