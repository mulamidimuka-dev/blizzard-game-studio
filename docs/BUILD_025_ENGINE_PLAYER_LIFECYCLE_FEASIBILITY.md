# BUILD 025 — Engine Player Lifecycle Integration Feasibility

**Status:** exact pinned header and symbol-table lifecycle inventory completed. Four-player engine integration remains blocked by two-slot storage and unverified allocation/lifecycle implementation. No upstream code modified.

## 1. Locked evidence baseline
- NSMB Co-op: `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`.
- NSMB Code Reference: `5ebd4318e438234f1cd9ef2686783009a6d4834f`.
- `symbols9.c` and the relevant headers were fetched at the exact code-reference commit declared by upstream `nsmbref.lock`.

## 2. Exact reference symbol addresses
| Routine | Pinned reference address |
|---|---:|
| `Game::spawnPlayer` | `0x02020590` |
| `Game::getPlayer` | `0x02020608` |
| `Game::setPlayer` | `0x02020618` |
| `Game::resetPlayerState` | `0x02020628` |
| `Game::getPlayerCount` | `0x020202A0` |
| `Game::setPlayerCount` | `0x020202B0` |
| `Actor::spawnActor` | `0x020A0B64` |
| `Actor::linkPlayer` | `0x020A0B5C` |
| `Player` constructor | `0x021090DC` |
| `Player` destructor | `0x02109064` / `0x02108FE4` |
| `StageEntity` constructor | `0x0209DEE0` |
| `StageEntity::destroy` | `0x02099884` |
| `Memory::allocate(Heap*, size, align)` | `0x02044B3C` |
| `Memory::allocate(Heap*, size)` | `0x02044B2C` |
| `Memory::allocate(size, align)` | `0x02044A8C` |
| `Memory::allocate(size)` | `0x02044A6C` |
| `Memory::deallocate(ptr)` | `0x02044A50` |

These are symbol-table addresses for the pinned reference, not verified instruction bytes from the user's exact ROM. Exact-ROM matching and ARM/Thumb mode still require the local base image and disassembly.

## 3. Player object and storage constraints
The pinned headers declare:
- `sizeof(Player) = 0xBCC` (3,020 bytes).
- `sizeof(PlayerBase) = 0x7C4` (1,988 bytes).
- `Game::players[2]` is a two-entry pointer array.
- Core player state arrays such as powerup, dead state, inventory, character, timers, lives, score, coins and statistics are sized for two.
- Jump pressed/held ring buffers are `[2][4]`.
- `Game::spawnPlayer`, `getPlayer` and `setPlayer` accept a player ID, but their declarations do not imply that backing storage accepts IDs 2 and 3.

Two additional raw `Player` objects alone would require at least `2 × 0xBCC = 0x1798` bytes (6,136 bytes), before model resources, actor registration, collision records, stack/heap metadata, and any duplicated state. This is arithmetic, not a measured free-memory budget.

## 4. Actor and collision lifecycle constraints
The pinned `StageEntity` declaration has a fixed size guard of `0x3F4`. It contains two-entry player collision arrays and two-entry collision cooldown state. Its simple collision flags identify only Player0/Player1 and SpecialPlayer0/SpecialPlayer1. Other collision types include explicit player-0/player-1 mega ground-pound bits.

Adding fields to `StageEntity` or changing its layout in place is unsafe without a complete binary layout and all dependent offsets. A four-player implementation needs an extension strategy that preserves vanilla object size and safely routes new player identities.

The `Actor` and `StageEntity` symbol table exposes constructor, pre-destroy/post-destroy and destroy routines. Their symbol addresses do not establish who owns Player allocation or when `Game::players[]` is cleared.

## 5. Required lifecycle trace
Exact-ROM disassembly must answer the following before any engine patch:
1. Does `Game::spawnPlayer` allocate a new Player, reuse a preallocated instance, or select from a fixed pool?
2. Does it index `Game::players[playerID]` before or after validating playerID?
3. Which heap pointer is active at the allocation call, and what size/alignment is requested?
4. Which constructor path runs, and which resources are shared versus per-player?
5. How does `Game::setPlayer` register the object and update actor/player lists?
6. Which update/render loops enumerate players, and do they use `playerCount`, spawn mask or hard-coded 0/1 branches?
7. How are Player objects destroyed, reset and respawned during stage transitions?
8. Are collision callbacks and `StageEntity` player links stored as raw pointers, player IDs, or two-entry flags?
9. What heap space remains in a real stage after normal assets, actors and effects are loaded?

## 6. Safe integration direction
- Keep the four-slot `PlayerRoster` as a logical identity layer separate from the engine's raw player pointer table.
- Do not patch `Game::players[2]` by writing beyond the original array.
- Do not enlarge `Player`, `PlayerBase` or `StageEntity` without exact layout and binary compatibility proof.
- Evaluate an external four-slot player registry plus carefully verified hooks, or a rebuilt engine storage path, only after the allocation/lifecycle trace.
- Make every engine-facing API validate `PlayerSlot < 4` and explicitly translate to the appropriate vanilla/extension storage.
- Preserve a fallback path for existing two-player saves and content.

## 7. BUILD 025 decision
**NO-GO for engine lifecycle code changes.** The data model is demonstrably two-player and the exact allocation/destruction behavior remains unverified. The next action is exact-ROM disassembly, not speculative pointer-array expansion.

**GO for the standalone roster/session prototype**, which remains isolated and CI-verified.

## 8. Verification
- Exact pinned `common.hpp`, `entity.hpp`, `player.hpp`, `playerbase.hpp`, `memory.hpp`, `game.hpp` and `symbols9.c` inspected.
- CI run `48311039493`: roster 36/36, wire protocol 26/26, lobby simulator 26/26, preflight 7/7.
- No ROM binary or private Nitro SDK used.
- No exact-ROM disassembly, runtime heap measurement, ROM compilation or emulator test performed.

## 9. Next
**BUILD 026 — Player Spawn/Destroy Hook Disassembly Matrix.** Convert the exact symbol entries into a function-by-function disassembly worksheet for `Game::spawnPlayer`, `getPlayer`, `setPlayer`, `resetPlayerState`, Player constructor/destructor, actor spawn and StageEntity destroy. Mark each call-site's argument registers, ID bounds, allocation route, object ownership and hook safety only when the exact ROM bytes are available.