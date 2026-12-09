# BUILD 011 — Runtime Allocation, ROM Symbol Map & Hook-Site Closure

**Status:** documentary audit completed with partial evidence closure. No gameplay source code modified. No ROM compiled. No emulator or phone test performed.

**Owner authorization:** the project owner has approved the planned stages through compilation. This is permission to proceed, not evidence that the build or four-player mode already works.

## 1. Fixed project target and source pins

- Goal: four separate Android phones, four independent screens, four active characters in one cooperative NSMB DS campaign, local wireless only.
- Co-op source: `ShaneDoyle/nsmb-coop`, commit `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`.
- Engine reference pin used for header inspections: `MammaMiaTeam/NSMB-Code-Reference`, commit `5ebd4318e438234f1cd9ef2686783009a6d4834f`.
- BGS repository: `mulamidimuka-dev/blizzard-game-studio`.

## 2. Runtime player API and symbol-map leads

The pinned engine-reference header `include/nsmb/game/stage/player/common.hpp` declares:
- `Game::spawnPlayer(s32 playerID, ...)`
- `Game::getPlayer(s32 playerID)`
- `Game::setPlayer(s32 playerID, Player*)`
- `Game::getPlayerCount()` and `Game::setPlayerCount(s32)`
- the legacy `Player* players[2]` array and numerous other two-entry state arrays.

A separately fetched `symbols9.x` from the engine-reference repository's **default branch** contains these named ARM9 symbol entries:

| Symbol | Address shown in that symbols9.x |
|---|---:|
| `Game::spawnPlayer` | `0x02020590` |
| `Game::getPlayer` | `0x02020608` |
| `Game::setPlayer` | `0x02020618` |
| `Actor::spawnActor` | `0x020A0B64` |
| `StageActor` constructor | `0x020A127C` |
| `StageEntity` constructor | `0x0209DEE0` |
| `Memory::gameHeapPtr` global | `0x0208B720` |
| `Memory::currentHeapPtr` global | `0x0208B72C` |
| `Memory::rootHeapPtr` global | `0x0208B730` |

**Critical provenance qualification:** this symbol file was fetched from the repository default branch, not successfully fetched at the exact locked header commit. Its blob SHA was `d78981098f65888d39c2f08bad10b4e672dbd454`. Therefore these addresses are exploratory leads only. They are not yet certified against the exact reference pin, exact supported clean ROM revision, or the upstream patch's variant. Do not write hooks or memory at these addresses on the strength of this table alone.

A symbol label provides an entry-point address. It does not reveal the complete function body, calling convention details at every call site, the actual allocation path, or whether a particular ROM revision has identical bytes.

## 3. Heap and allocator findings

The pinned header `include/nsmb/core/system/memory.hpp` exposes general heap APIs, including allocation, deallocation, maximum allocatable size and memory-left queries.

The exploratory symbols9 map also contains named functions for:
- `Heap::allocate` and `Heap::deallocate`;
- `ExpandedHeap::vAllocate`, `vDeallocate`, `vMemoryLeft` and `vMaxAllocatableSize`;
- `Memory::setupRootHeap`, `Memory::setupGameHeap` and heap pointer globals;
- NitroSDK expanded-heap allocation functions.

This establishes that heap-management routines and symbols exist in the map. It does **not** prove that the four-player extension can safely allocate two more Player objects at runtime. No live heap measurements, fragmentation measurements, allocator call trace or allocation failure test has been performed.

The two extra raw Player objects alone were previously estimated at a minimum of `0x1798` bytes (6,136 bytes), based on the verified `Player` object size `0xBCC`. This excludes all associated runtime state, animation/model resources, collision state, heap overhead and any other allocations. It is not a measured heap budget.

## 4. Collision system adds another hard two-player dependency

Pinned reference file: `include/nsmb/game/stage/entity.hpp`.

Confirmed declarations include:
- `SimplePlayerCollisionFlags::Player0` and `Player1`;
- `SpecialPlayer0` and `SpecialPlayer1`;
- `simplePlayerSpecialCollisionFlags[2]`;
- `simplePlayerCollisionFlags[2]`;
- `simplePlayerCollision[2]`;
- `simplePlayerSpecialCollision[2]`;
- `playerCollisionCooldown[2]`;
- player-specific collision methods and player-ID parameters.

The file also guards `StageEntity` size as `0x3F4`. The two-slot collision flags are embedded into a legacy entity layout. Enlarging these fields in-place would change the class layout and risk breaking all existing engine objects and binary offsets. A four-player implementation must use a compatibility strategy and audited hooks, not casually enlarge the vanilla class.

## 5. Patch-hook inventory measured in the pinned co-op source

Counted direct invocations of `ncp_jump`, `ncp_call`, `ncp_set_call` and `ncp_repl` in four source files at the pinned co-op commit:

| File | Patch macro invocations |
|---|---:|
| `CoopStage.cpp` | 91 |
| `CoopPlayer.cpp` | 33 |
| `CoopCamera.cpp` | 29 |
| `CoopSave.cpp` | 13 |
| **Total in these four files** | **166** |

These are macro invocation counts, not 166 independently verified binary-safe sites. This is not a complete project-wide hook count: other source files may contain patch macros, and macro calls may expand to multiple writes or instruction sequences.

The next binary audit must associate each site with:
- exact ROM region/revision and overlay;
- original bytes and instruction boundaries;
- ARM/Thumb mode;
- overwritten instruction count;
- register/stack preservation and calling convention;
- target function and data dependencies;
- player-ID assumptions and array bounds;
- interaction with other patches.

## 6. Confirmed four-player hazards that need code-level closure

1. The vanilla global player storage remains two entries.
2. Many player state arrays remain two entries.
3. Entity collision flags and collision bookkeeping remain two entries.
4. Level loading exposes two explicit character parameters.
5. Co-op source contains pairwise `playerID ^ 1` assumptions.
6. Camera and save paths are designed around two players.
7. The source contains many binary patch sites whose safety depends on the exact ROM revision.

## 7. What is not yet proven

- Exact match between the fetched symbols9 file and the pinned engine-reference commit.
- Exact match between symbol addresses and the clean ROM image the user will legally supply locally.
- Function bodies/disassembly for player spawn, actor spawn, player destruction and stage object lifecycle.
- Whether `Game::spawnPlayer` allocates a new object, reuses a fixed object, or delegates to a separate pool in the target ROM.
- Actual runtime heap used by player objects and remaining free memory.
- A safe extension memory region.
- Full patch-site/overlay inventory for the entire mod.
- Four-console session stability for this exact NSMB co-op mod.

No ROM, private Nitro SDK headers or proprietary source assets were requested or uploaded.

## 8. BUILD 012 — recommended next gate

**BUILD 012 — Exact ROM Revision, ARM9 Disassembly & Player Lifecycle Trace**

The next stage must close provenance and binary facts before implementation:
1. Identify the exact ROM revision supported by the upstream patch and compare it with the symbol/map assumptions.
2. Obtain a lawful local build/disassembly route without uploading or committing the ROM.
3. Disassemble the player spawn, get/set player, actor spawn and destruction/lifecycle routines for the exact ROM.
4. Trace object allocation and deallocation from those routines into the actual heap APIs.
5. Inspect the player and collision consumers for IDs 2 and 3, including relevant assembly paths.
6. Build a machine-readable hook register with expected original bytes and variant mapping.
7. Decide whether four active player instances can fit safely within the target game's memory and object lifecycle.

If the required ROM and local toolchain are not available, the report must remain a source-level/metadata audit and must not pretend the disassembly or runtime measurement was performed.

## 9. Current status

**BUILD 011: documentary audit completed and ready for publication.**

- Code changes: none.
- ROM patch: none.
- Compilation: not performed.
- CI: not yet checked for the report commit.
- Emulator test: not performed.
- Four-phone test: not performed.

Decision: continue toward compilation, with exact-ROM provenance, player lifecycle, allocation and hook safety remaining hard gates.