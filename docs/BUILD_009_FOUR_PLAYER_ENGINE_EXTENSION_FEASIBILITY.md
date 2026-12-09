# BUILD 009 — Four-Player Engine Extension Feasibility & Change Map

**Status:** documentary source and memory-layout audit. No source code modified. No ROM built. No emulator or physical-device test performed.

**Target requirement:** four separate Android phones, each running its own game instance, with four simultaneously active characters in one cooperative campaign over local wireless, without internet.

**Repositories and pins**
- Project: `mulamidimuka-dev/blizzard-game-studio`
- Co-op mod: `ShaneDoyle/nsmb-coop`
- Mod commit: `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`
- Engine reference: `MammaMiaTeam/NSMB-Code-Reference`
- Engine reference commit: `5ebd4318e438234f1cd9ef2686783009a6d4834f`

## 1. Executive decision

BUILD 008 established that the public engine reference reserves four wireless console slots while the vanilla game player data model is two-slot.

BUILD 009 finds additional two-player dependencies in stage camera globals, stage entity collision structures and the co-op camera implementation.

**Decision: four-player support requires a coordinated engine extension across player storage, stage loading, collision, camera/view routing, gameplay systems, save data and network session setup.**

The current evidence does not prove that the DS engine has sufficient free memory, object capacity, rendering capacity or safe hook space for the extension. These are hard feasibility gates, not implementation details to postpone.

No player-count constant should be changed yet.

## 2. Player storage and object model

Reference file: `include/nsmb/game/stage/player/common.hpp`

Confirmed two-entry global storage includes:
- power-up, death, inventory and character state;
- mega timer, destruction score, mini-shock timer and star timer;
- VS pipe state;
- player object pointer table `players[2]`;
- lives, battle stars, star coins, coins, score, displayed stars, deaths and collected stars;
- jump pressed and held ring buffers, each indexed by two players.

The same header declares a scalar `playerCount` and APIs including:
- `getPlayerCount()`
- `setPlayerCount(s32 count)`
- `spawnPlayer(...)`
- `getPlayer(playerID)`
- `setPlayer(playerID, player)`

**Implication:** a count setter exists, but the backing storage remains two entries in the inspected engine interface. Extending the count without replacing all dependent storage is unsafe.

Reference file: `include/nsmb/game/stage/player/player.hpp`

- `Player` has a declared size of `0xBCC` bytes.
- `PlayerBase` has a declared size of `0x7C4` bytes.
- These are layout declarations, not a measurement of free heap or proof that additional instances can be created.

Two additional Player instances would require at least 0x1798 bytes (6,136 bytes) of additional raw object storage, before accounting for any additional per-player state, actor resources, graphics, animation, stack use or allocator overhead. This is arithmetic only, not a claim that the DS has this amount of free memory.

## 3. Stage camera globals are explicitly two-slot

Reference file: `include/nsmb/game/stage/misc.hpp`

The engine exposes:
- `cameraX[2]`
- `cameraY[2]`
- `cameraWidth[2]`
- `cameraHeight[2]`

The reference associates these with fixed memory locations:
- cameraX: `0x020CAE1C`
- cameraY: `0x020CAD94`
- cameraWidth: `0x020CADA4`
- cameraHeight: `0x020CAD8C`

These are existing game memory addresses, not free memory locations.

**Implication:** adding two more entries by changing declarations would not allocate safe storage at these fixed addresses. Every routine and hook using the camera arrays must be traced. A new four-view design would need a separate, safe memory layout and compatible accessors, or a different camera strategy.

## 4. Stage entity collision is also two-slot

Reference file: `include/nsmb/game/stage/entity.hpp`

Confirmed declarations:
- `simplePlayerSpecialCollisionFlags[2]`
- `simplePlayerCollisionFlags[2]`
- `simplePlayerCollision[2]`
- `simplePlayerSpecialCollision[2]`
- `playerCollisionCooldown[2]`

The same class has:
- `assignView(position)`
- `isOutOfView(position, boundingBox, viewID)`
- a fixed `StageEntity` size of `0x3F4`.

**Implication:** player-to-entity interaction and view assignment include two-slot assumptions. Four-player support must audit every stage entity subclass and every collision path, not just the Player class.

Important distinction: some arrays represent a player index; other arrays may represent a view, collision category or fixed hardware/game concept. Their meaning must be confirmed before resizing or replacing them.

## 5. Existing co-op camera assumptions

Mod file: `modules/coop/source9/CoopCamera.cpp`

Previously inventoried two-entry state:
- `playerTarget[2]`
- `playerLerping[2]`
- `playerLerpingZoom[2]`
- `playerZoom[2])
- external `CoopSym_Stage_zoom[2])

The implementation also uses two camera positions in shared-camera calculations and fixed two-view camera memory.

**Implication:** the current mod camera cannot be extended by simply changing array dimensions. It needs a new policy for assigning four players to camera views.

### Camera design options to investigate

1. **One shared camera for all four players.** Simplest view count, but the camera must keep all players visible and may make the level difficult to navigate.
2. **Two dynamic groups.** Two pairs of players share the two existing views. This is only useful if each phone can render the correct local view and the underlying game supports that view mapping.
3. **Four independent views.** Requires a substantial renderer, camera and stage-view rewrite. It is not supported by the inspected two-view declarations.

None of these options is implemented or validated. BUILD 010 should compare them against actual DS display and rendering constraints before selecting one.

## 6. Stage loading and spawn pipeline

Reference file: `include/nsmb/game/game.hpp`

The exposed `Game::loadLevel(...)` function accepts two explicit character arguments, `character1` and `character2`, alongside player ID and player mask parameters.

Reference file: `include/nsmb/game/stage/player/common.hpp`

The player API exposes `spawnPlayer(playerID, character, settings, position, rotation)`.

**Implication:** stage launch and character selection need a four-character data contract, and the spawn pipeline must be traced from level loading through player object creation, entrance selection, respawn and stage transition.

The reference provides declarations and memory layouts, not the complete implementation bodies for these functions. The actual call graph and assembly behavior remain unverified.

## 7. Network architecture: four slots, but session behavior still unproven

Reference files:
- `include/nsmb/core/wifi/types.hpp`
- `include/nsmb/core/net/core.hpp`
- `include/nsmb/core/net/packet.hpp`

Confirmed:
- wireless and Net maximum console count is four;
- the network core exposes a configurable `initialize(maxConsoles)`;
- local AID and connected-console count are exposed;
- packet buffers and sequencer arrays use the four-console constant;
- error-state flags include separate console 0 through console 3 desynchronization flags.

**Implication:** the network layer contains four-console-aware structures. This is encouraging, but it does not prove that the mod starts a four-console session, that every player input is routed to a unique player ID, or that four WatermelonDS Android instances can run this exact modified game reliably.

### Required network mapping

- Host AID to in-game player slot.
- Guest AID to in-game player slot.
- One-to-one mapping of four console identities and four character records.
- Input ownership and frame/tick synchronization.
- State replication for movement, power-ups, death, respawn and stage transitions.
- Disconnect, reconnect and host-loss behavior.
- Desync recovery and packet ordering under four-console load.

Do not assume AID 0–3 automatically maps to player IDs 0–3. The mapping must be explicit and tested.

## 8. Four-player change map

| System | Existing evidence | Required four-player work | Risk |
|---|---|---|---|
| Player global state | Multiple arrays of size 2 | Four-slot state store and accessor migration | Critical |
| Player object table | `players[2]` | Four safe objects and lifecycle management | Critical |
| Player creation | Two-character level-load contract | Four-player load/spawn pipeline | Critical |
| Camera globals | Four camera arrays sized 2 | New camera/view memory and routing | Critical |
| Co-op camera | Two player targets and two zoom slots | Shared/group/four-view design | Critical |
| Entity collision | Multiple two-slot collision arrays | Per-player collision and entity interaction audit | Critical |
| Input | Existing mod is two-player | Four unique input streams and ownership | Critical |
| Stage transitions | Existing two-player assumptions | Four-player entrance, warp and respawn handling | High |
| Bosses/enemies | Many count-driven loops, some fixed arrays | Full player-index audit and behavior testing | High |
| World map/HUD | Two-player UI assumptions | Four player records and clear presentation | High |
| Save system | Existing Luigi/player-2-specific packing | Four-player persistence and migration policy | High |
| Wireless session | Four console slots in reference headers | Runtime session and AID mapping proof | High |
| Memory/CPU | Not measured | Heap, object pool, frame time and graphics budgets | Critical |

## 9. Files and systems requiring a source-level audit

### Vanilla engine reference
- `include/nsmb/game/stage/player/common.hpp`
- `include/nsmb/game/stage/player/player.hpp`
- `include/nsmb/game/stage/player/playerbase.hpp`
- `include/nsmb/game/game.hpp`
- `include/nsmb/game/stage/misc.hpp`
- `include/nsmb/game/stage/camera.hpp`
- `include/nsmb/game/stage/entity.hpp`
- `include/nsmb/core/net/core.hpp`
- `include/nsmb/core/net/packet.hpp`
- `include/nsmb/core/wifi/wifi.hpp`

### Existing co-op mod
- `modules/coop/include/coop/Coop.hpp`
- `modules/coop/include/coop/CoopStage.hpp`
- `modules/coop/source9/Coop.cpp`
- `modules/coop/source9/CoopStage.cpp`
- `modules/coop/source9/CoopPlayer.cpp`
- `modules/coop/source9/CoopCamera.cpp`
- `modules/coop/source9/DesyncGuard.cpp`
- `modules/coop/source9/vanilla/titlescreen/TitleCoopMenu.cpp`
- `modules/coop/source9/fixes/flagpole/Flagpole.cpp`
- `modules/coop/source9/fixes/Stage.cpp`
- `modules/coop/source9/CoopSave.cpp` (verify exact path in the pinned source tree before editing)

The source-level inventory in BUILD 007 remains the basis for this list. The engine reference headers do not contain enough information to declare all implementation call sites understood.

## 10. Critical unknowns and feasibility gates

The following cannot be settled from the inspected public headers alone:

1. **Absolute memory map:** all player globals, camera structures, hooks and adjacent memory regions must be mapped from the exact supported game revision.
2. **Player object allocation:** identify the allocator, active object manager, pool limits and per-frame update capacity.
3. **Assembly hooks:** identify every vanilla routine that assumes player IDs 0 or 1, and every hook that would need to preserve registers and calling conventions.
4. **Renderer/display:** determine whether each console's local game instance can render its assigned player correctly with the existing DS two-screen architecture.
5. **Wireless runtime:** verify four-console local sessions using the target Android emulator and the exact modified game.
6. **Private SDK:** the upstream build requires user-supplied converted Nitro SDK/Nitro System headers. These were not available for this audit.
7. **ROM-specific behavior:** the engine reference is not a substitute for inspecting and testing the exact user-owned ROM build. No ROM was supplied or inspected.

Until these gates are closed, a complete four-player implementation cannot responsibly be declared feasible.

## 11. Architecture recommendation

**Recommended research direction: a four-slot gameplay abstraction layer with a carefully controlled compatibility bridge to the original two-player engine.**

This is a research direction, not an approved implementation design.

The abstraction should define:
- four stable logical player IDs;
- four network AID mappings;
- four player-state records;
- explicit adapters for legacy two-slot engine functions;
- a camera/view policy chosen after display research;
- collision and stage-entity adapters;
- four-player save serialization;
- explicit failure handling when a vanilla subsystem cannot process a third or fourth player.

A compatibility bridge must never pass player IDs 2 or 3 into an unmodified two-entry engine array. If a subsystem cannot be safely extended, it must be replaced or redesigned, not silently routed to player 0 or 1.

## 12. Recommended BUILD 010

**BUILD 010 — Player Memory Map, Assembly Hook & Object-Pool Audit**

Deliverables:
1. Enumerate every known player-related global and fixed memory address.
2. Map all two-slot arrays and classify them as player, view, hardware, audio, or unrelated.
3. Trace the relevant player creation, update, destruction, spawn and respawn call paths.
4. Identify assembly hooks and vanilla functions with fixed two-player assumptions.
5. Determine the object allocator and memory-pool limits from available source/reference evidence.
6. Produce a safe four-slot memory layout proposal, or document a hard blocker if no safe region or extension path exists.

**No code changes until BUILD 010 establishes a defensible memory and hook strategy.**

## 13. Acceptance status

| Gate | Status |
|---|---|
| Four-console network constants | Confirmed in reference headers |
| Two-slot global player storage | Confirmed |
| Two-slot camera globals | Confirmed |
| Two-slot stage entity collision structures | Confirmed |
| Two-character level-load interface | Confirmed |
| Complete absolute player memory map | Pending |
| Complete assembly-hook inventory | Pending |
| Player object allocator and pool limits | Pending |
| Four-player camera design | Not selected |
| Four-console NSMB emulator session | Not tested |
| Four-player gameplay implementation | Not started |
| ROM build | Not built |
| Four-phone test | Not tested |

## 14. Final decision

BUILD 009 confirms that a four-player extension touches more than the co-op module. The vanilla engine exposes two-slot player state, two camera slots and two-slot entity collision structures.

**The project remains a research-stage engine extension.** The four-console network constants are promising but do not cancel the game-engine limits.

Proceed to BUILD 010 as a source and memory-map audit. Do not modify player capacity or claim four-player support until the critical memory, hook, object-pool and runtime gates are resolved.

No ROM, copyrighted game asset or private Nitro SDK header is required for this documentation-only step. Keep those materials out of GitHub and public CI.
