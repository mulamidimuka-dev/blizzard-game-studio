# BUILD 017 — Four-Player Core Contract & Engine Migration Design

**Status:** architecture contract drafted and checked against the BUILD 015/016 source inventory. Documentation-only. No gameplay source modified and no ROM compiled.

## 1. Non-negotiable target
Four separate DS instances on four Android phones, sharing one cooperative campaign over local wireless. Each device owns one local controller and one local player identity, while all consoles simulate the same shared stage deterministically.

Network console count, gameplay player count and rendered camera count are distinct quantities. No code may treat them as interchangeable.

## 2. Core identifiers
| Identifier | Meaning | Range | Lifetime |
|---|---|---:|---|
| `ConsoleAid` | Wireless address assigned by the DS session | 0–3 | Current wireless connection |
| `PlayerSlot` | Stable gameplay participant slot in the current co-op session | 0–3 | Session generation |
| `LocalPlayerSlot` | Slot controlled by this console | 0–3 | Session generation |
| `SessionGeneration` | Roster epoch used to reject stale messages | 32-bit unsigned | New value per new roster |
| `CharacterId` | Mario/Luigi or future allowed player appearance | engine-defined | Session generation |

**Rule:** never index player storage, player settings, player lives, input state, collision state, save state or gameplay camera state with `ConsoleAid` directly. Translate through a validated roster entry first.

## 3. Roster model
Fixed-capacity data model, avoiding heap allocation for the roster itself:

```cpp
constexpr u32 MaxPlayers = 4;
enum class RosterState : u8 { Empty, Reserved, Connected, Disconnected };

struct PlayerRosterEntry {
    u8 aid;
    u8 slot;
    u8 characterId;
    RosterState state;
};

struct PlayerRoster {
    u32 generation;
    u8 hostAid;
    u8 playerCount;
    u16 reserved;
    PlayerRosterEntry entries[MaxPlayers];
    u32 checksum;
};
```

This is a contract sketch, not a claim that the engine currently has these types. Exact packing, alignment and checksum algorithm must be locked by the implementation and compile-time size tests.

## 4. Assignment policy
- Host is assigned gameplay slot 0, but its wireless AID is stored as data and is not assumed to equal zero.
- The host assigns each accepted client the lowest unused gameplay slot 1–3.
- AID and slot uniqueness are validated independently.
- Active slots are not compacted when a peer disconnects mid-stage.
- A rejoining console must be explicitly reauthorized by the host and rebound to its reserved slot under the current session generation. If safe rejoin cannot be proven, abort to the lobby and create a new generation.
- Character choice is a separate field from both AID and slot.

## 5. Lobby handshake
1. Host creates a roster generation and reserves slot 0.
2. Each client joins through the wireless parent/child connection flow.
3. Host assigns a free slot and sends the complete roster snapshot.
4. Each console validates AID uniqueness, slot uniqueness, host identity, player count, generation and checksum.
5. Each console acknowledges the exact generation and checksum.
6. Host launches only when every connected AID has acknowledged the same roster and the roster count equals the connected console count.
7. Before stage entry, each console resolves its own AID to exactly one `LocalPlayerSlot`.

Four-peer acknowledgement is a four-bit AID mask, but the roster entries themselves are indexed by player slot. These are different data structures and must remain separate.

## 6. Runtime API contract
Proposed functions:

```cpp
bool validateRoster(const PlayerRoster& roster);
bool findSlotForAid(const PlayerRoster& roster, u8 aid, u8* outSlot);
bool findAidForSlot(const PlayerRoster& roster, u8 slot, u8* outAid);
bool isRosterMessageCurrent(const PlayerRoster& roster, u32 generation, u32 checksum);
bool assignClient(PlayerRoster& roster, u8 aid, u8 characterId);
bool disconnectClient(PlayerRoster& roster, u8 aid);
```

Functions must reject null output pointers, out-of-range identifiers, duplicate AIDs, duplicate slots, invalid player counts, absent hosts, stale generations and inconsistent checksums. No silent fallback to slot 0.

## 7. Player object and lifecycle contract
- Player storage capacity must be four before any lobby can launch four peers.
- Spawn, initialization, actor registration, stage entry, reset, destruction and respawn must all use the same validated `PlayerSlot`.
- Every slot has one lifecycle state: Empty → Reserved → Spawned → Active → Dead/Spectating → Active or Destroyed.
- Spawn/despawn must be idempotent across synchronized peers and must not leave stale actor references.
- The allocation strategy is not selected yet. Static storage, an engine-owned pool or heap allocation must be evaluated against the exact ROM memory map and measured free heap before implementation.
- Do not enlarge vanilla objects in place or overwrite fixed addresses without an exact-ROM layout and collision proof.

## 8. Input routing contract
- Read physical console input by `ConsoleAid`.
- Resolve the console to `PlayerSlot` through the roster.
- Feed the resolved slot into virtual-player input state.
- Reject input from unassigned, disconnected or stale-generation AIDs.
- Expand every two-player input table and every consumer; the four-entry `consoleKeys` array alone is insufficient.

## 9. Camera, collision and simulation contract
- Camera viewport count is not automatically equal to player count. The four-phone target means each console needs a defined local view; whether the DS's top/bottom view system can be simplified or must retain multiple view records requires a dedicated camera/graphics audit.
- Every collision flag and player ownership field must support four slots without aliasing bits or truncating IDs.
- All consoles must process player inputs and deterministic events in the same agreed order.
- Random state, timers, actor creation and stage transitions must remain synchronized across four participants.
- A desync guard must compare all connected peers and identify the roster generation involved.

## 10. Save and authority contract
- Host remains the single save authority for the session.
- Per-player persistent values are stored by `PlayerSlot`, not AID.
- Save serialization becomes versioned and explicitly supports four entries.
- A session roster is not itself a save identity; new sessions rebuild the roster from the host and current connections.
- Save transfer payload size and alignment must be validated against the DS packet APIs.

## 11. Dependency and implementation order
1. Standalone roster/mapping utility with host-side unit tests.
2. Engine player storage and lifecycle proof.
3. Four-slot virtual input and collision identity.
4. Lobby roster handshake and per-AID acknowledgement.
5. Four-player spawn, stage load and world-map behavior.
6. Camera/view architecture and HUD.
7. Save versioning and host authority.
8. Respawn, flagpole, boss, enemy and all partner interactions.
9. Runtime memory/performance and wireless stability tests.

## 12. Acceptance gates
- Unit tests prove all 4! AID-to-slot permutations map correctly.
- Duplicate AIDs, duplicate slots, stale generations and out-of-range IDs are rejected.
- Every connected console receives the same roster checksum before launch.
- No player array is indexed by raw AID.
- Four distinct player objects exist and can spawn/despawn without aliasing.
- Four independent input streams control the correct player slots.
- Save/load, stage transition, death/respawn, bosses and disconnect behavior pass four-console tests.
- Memory and frame-time budgets are measured on the actual ROM and emulator/device configuration.

## 13. BUILD 017 decision
**Contract approved for implementation as a standalone utility.** Engine storage, lifecycle, collision, camera and memory details remain gated by exact-ROM and runtime evidence. This document does not claim that the four-player game has been implemented.

## 14. Next
**BUILD 018 — Player Roster Mapping Core & Host Unit Tests.** Implement the isolated AID/slot roster utility and exhaustively test all four-player permutations and rejection cases on the host compiler, without linking or modifying the upstream game engine yet.