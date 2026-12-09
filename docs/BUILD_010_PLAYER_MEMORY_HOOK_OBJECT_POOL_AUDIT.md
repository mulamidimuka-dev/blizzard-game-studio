# BUILD 010 — Player Memory, Assembly Hooks & Object-Allocation Audit

**Status:** source-level documentary audit, partial closure. No gameplay source code modified. No ROM built. No emulator or physical-device test performed.

**Authorization:** the project owner has approved the planned work through the compilation stage. This approval authorizes preparation and implementation steps; it does not certify feasibility or claim a successful build.

**Target:** four separate Android phones, each running its own game instance, with four simultaneously active characters in one cooperative New Super Mario Bros. DS campaign over local wireless, without internet.

## 1. Pinned source baseline

- Project repository: `mulamidimuka-dev/blizzard-game-studio`
- Co-op mod: `ShaneDoyle/nsmb-coop`
- Co-op mod commit: `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`
- Engine reference: `MammaMiaTeam/NSMB-Code-Reference`
- Engine reference commit: `5ebd4318e438234f1cd9ef2686783009a6d4834f`

All findings below are scoped to these pins. The public reference contains declarations, layouts and symbol information, but not every original game implementation body.

## 2. New high-confidence findings

### 2.1 Fixed two-player relationship logic in the co-op mod

Inspected files:
- `modules/coop/source9/CoopPlayer.cpp`
- `modules/coop/source9/CoopStage.cpp`
- `modules/coop/source9/CoopCamera.cpp`
- `modules/coop/include/coop/Coop.hpp`

Confirmed examples:
- `Coop::MaxPlayerCount = 2`.
- `CoopStage.cpp` derives the other player with `playerID ^ 1` in multiple gameplay paths, including door/entrance and respawn/camera-related logic.
- `CoopPlayer.cpp` uses `self->linkedPlayerID ^ 1` to obtain the other player for player interaction logic.
- `CoopCamera.cpp` maintains `playerTarget[2]`, `playerLerping[2]`, `playerLerpingZoom[2]` and `playerZoom[2]`.
- Camera code iterates over the two-entry camera target array and redirects numerous vanilla engine call sites to the replacement zoom array.
- `CoopStage.cpp` has explicit per-player death and flagpole state sized by `Coop::MaxPlayerCount`, plus additional explicit player-0/player-1 operations.

**Consequence:** replacing the constant 2 with 4 would make some mod arrays larger but would not make partner selection, camera routing, stage transitions or vanilla engine access safe. The XOR partner rule must be replaced by a deliberate four-player relationship/group policy wherever it means “the other player”. It must not be mechanically changed to another expression.

### 2.2 Vanilla player state remains two-slot

Pinned reference file: `include/nsmb/game/stage/player/common.hpp`

Confirmed declarations include:
- `Player* players[2]`
- `playerPowerup[2]`, `playerDead[2]`, `playerInventoryPowerup[2]`, `playerCharacter[2]`
- two-entry timer, score, lives, coins, star and death state arrays
- jump pressed/held ring buffers dimensioned `[2][4]`
- a scalar `playerCount` and public APIs such as `setPlayerCount`, `spawnPlayer`, `getPlayer` and `setPlayer`.

This is direct evidence that the count variable is not proof of four-player storage capacity.

### 2.3 Level-load interface carries two character arguments

Pinned reference file: `include/nsmb/game/game.hpp`

The exposed `Game::loadLevel(...)` declaration has two explicit character arguments, `character1` and `character2`, in addition to player ID and player mask. The declaration does not expose a four-character launch contract.

**Consequence:** four-player stage launch needs a new, verified configuration and spawn path. The implementation body and complete call graph are not available from this header alone.

## 3. Memory and object allocation evidence

### 3.1 Player object sizes

Previously verified pinned reference declarations:
- `Player`: `0xBCC` bytes.
- `PlayerBase`: `0x7C4` bytes.

Two additional raw `Player` objects imply at least `0x1798` bytes (6,136 bytes) of additional raw object storage, before per-player state, resources, graphics, animation, allocator overhead or other runtime allocations.

This is a lower-bound arithmetic estimate, not a free-memory measurement.

### 3.2 General heap API exists, but no player-specific pool budget was established

Pinned reference file: `include/nsmb/core/system/memory.hpp`

The reference declares:
- abstract `Memory::Heap` allocation/deallocation operations;
- `vMaxAllocatableSize()`, `vMemoryLeft()` and related heap inspection methods;
- `ExpandedHeap` and `FrameHeap`;
- `Memory::gameHeapPtr`, `rootHeapPtr`, `currentHeapPtr`;
- generic allocation/deallocation entry points.

This establishes that the game has a general heap abstraction. It does **not** establish:
- which heap owns live player instances at runtime;
- the precise allocation path used by the original player creation routine;
- current free heap bytes during a representative stage;
- fragmentation or largest contiguous allocatable block;
- a fixed player object pool capacity;
- whether extra players can be safely constructed, updated and destroyed.

No source evidence in the inspected files identifies a dedicated four-player object pool or proves that the generic heap has enough available memory. The allocator question therefore remains open.

### 3.3 No safe new memory region has been identified

The previously recorded camera globals use fixed addresses in the existing game memory map. Those addresses are occupied engine state, not free extension space. This audit does not designate any adjacent address range as safe for four-player data.

A safe extension layout must be based on the exact target ROM revision, full symbol/map data, runtime heap behavior and verified hook/overlay constraints. No arbitrary address reservation is approved.

## 4. Assembly-hook and patch-site inventory

The co-op source contains many explicit patch sites using `ncp_jump`, `ncp_call`, `ncp_set_call` and `ncp_repl`.

Examples observed in the pinned files:
- `CoopPlayer.cpp`: hooks around player jump/interactions, reset, power-up and player state routines.
- `CoopStage.cpp`: hooks around stage transitions, door/entrance handling, respawn, stage layout, HUD, lives and actor spawning.
- `CoopCamera.cpp`: replacement of zoom-array references at multiple engine call sites, including stage layout, rendering, scrolling and transition routines.
- `CoopSave.cpp`: save read/write hooks packing player 0 and player 1 lives, power-ups and inventory values into two-player fields.

These are examples, not a complete binary patch inventory. A complete inventory requires cross-referencing every patch macro with the exact supported ROM revision, overwritten instructions, calling convention, register preservation, overlay identity and all consumers of the patched data.

The source includes hand-written ARM/Thumb assembly. A four-player patch must preserve each original site's ABI and must not redirect IDs 2 or 3 into legacy two-entry storage.

## 5. Additional two-player gameplay assumptions

The source audit found:
- partner lookup using `playerID ^ 1`;
- two-player entrance positioning and transition handling;
- two-player camera targets and zoom state;
- two-player save packing;
- two-player HUD/lives presentation;
- fixed player-0/player-1 branches and comments in stage logic.

This confirms that the change surface extends beyond the main player array. Bosses, entities, power-ups, doors, flags, stage transitions, HUD and save logic each need their own index and behavior audit.

## 6. Four-player memory architecture proposal

The following is a proposed design direction only. It is not implemented or validated.

1. Introduce four stable logical player slots, IDs 0–3.
2. Keep network AIDs and gameplay player IDs as separate identifiers, with an explicit validated mapping.
3. Store extension-owned four-player metadata in a dedicated structure allocated from a verified heap, not by extending fixed-address vanilla arrays in place.
4. Replace direct reads/writes of legacy two-slot globals with audited accessors or subsystem adapters.
5. Treat every unmodified vanilla function accepting only player IDs 0–1 as unsafe for IDs 2–3 until proven otherwise.
6. Replace pairwise assumptions with explicit group/partner selection rules.
7. Select the camera policy only after renderer, view and DS display constraints are verified.
8. Add runtime bounds checks and fail safely when an unsupported legacy path is reached.

A compatibility layer cannot manufacture extra vanilla player instances merely by returning a larger player count. It must be connected to real object creation, update, destruction, collision, animation and stage lifecycle paths.

## 7. Feasibility gates still open

| Gate | Evidence/status |
|---|---|
| Mod's declared maximum | Two players confirmed |
| Fixed pairwise logic | Confirmed in stage/player paths |
| Vanilla player arrays | Multiple two-entry arrays confirmed |
| Two-character level-load interface | Confirmed |
| General heap API | Confirmed in reference declarations |
| Actual player allocation call graph | Not established |
| Live free heap / fragmentation | Not measured |
| Dedicated player object pool size | Not established |
| Full ARM/Thumb hook inventory | Partial inventory only |
| Complete exact-ROM memory map | Not established |
| Safe extension memory region | Not established |
| Four-player camera/render design | Not selected |
| Four-console NSMB session | Not tested |
| ROM build | Not built |
| Four-phone gameplay test | Not tested |

## 8. BUILD 011 recommendation

**BUILD 011 — Runtime Allocation, ROM Symbol Map & Hook-Site Closure**

Before implementation, the next audit should:
1. Trace the original player creation and destruction functions from the exact engine symbols and available disassembly/reference material.
2. Identify the active heap and measure runtime allocation only in a controlled emulator build, if a lawful build environment becomes available.
3. Resolve the exact target ROM revision and its symbol/map correspondence.
4. Enumerate every patch site in the pinned mod and classify its original instructions, ABI, overlay and player-index assumptions.
5. Identify a safe allocation strategy for extension-owned four-player state.
6. Produce an implementation-ready risk register and a go/no-go decision.

Do not claim an object-pool capacity, free-memory budget or safe hook region until it is measured or established from authoritative source/disassembly evidence.

## 9. Current decision

BUILD 010 confirms several more hard two-player dependencies and confirms the existence of a general heap API. It does not close the player allocation, memory budget, full hook inventory or exact-ROM memory-map questions.

**Decision: continue toward compilation, but keep the memory and hook feasibility gates active.** No source code or ROM patch has been changed in this build. No ROM was compiled. No emulator or phone test was performed.

The owner's authorization is recorded as approval to proceed through the planned stages up to compilation, subject to honest reporting of blockers and test status.