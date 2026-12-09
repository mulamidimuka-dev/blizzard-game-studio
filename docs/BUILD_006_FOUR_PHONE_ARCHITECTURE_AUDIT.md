# BUILD 006 — Four-Phone Local Multiplayer Architecture Audit

**Status:** static source audit and architecture proposal. No source code was modified. No ROM was built, no emulator session was launched, and no phone was tested.

**Repository:** `mulamidimuka-dev/blizzard-game-studio`  
**Upstream:** `ShaneDoyle/nsmb-coop`  
**Audited upstream revision:** `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`

## 1. Locked product requirement

The target is one cooperative New Super Mario Bros. DS campaign shared by **four separate Android phones**:

- Each phone runs its own DS emulator and local game instance.
- Each player sees their own full game screen.
- All four instances participate in the same local wireless session.
- Connection is over a shared local Wi-Fi network or compatible Wi-Fi Direct room.
- Internet access is not required for the intended local session.
- The desired player range is 1–4, with four-phone co-op as the acceptance target.

This is not split-screen and not four controllers connected to one phone.

## 2. Executive finding

**The emulator transport path is promising, but the game/mod architecture is still two-player.**

WatermelonDS Android release information documents DS local wireless over Wi-Fi Direct and reports four-device Mario Kart DS sessions. This is evidence about the emulator's local wireless layer only. It does not demonstrate four-player compatibility for NSMB Co-op.

The audited NSMB Co-op source has multiple concrete two-player assumptions. Four-player support requires coordinated changes across session setup, player state, gameplay systems, camera, UI, save/progression and recovery logic. Changing `Coop::MaxPlayerCount` alone is not a valid implementation plan.

## 3. Source evidence and confirmed constraints

### 3.1 Player capacity and state

- `modules/coop/include/coop/Coop.hpp`: `Coop::MaxPlayerCount = 2`.
- `modules/coop/include/coop/CoopStage.hpp`: `isPlayerDead[2]`.
- `modules/coop/source9/CoopStage.cpp`: `getAlivePlayerID()` checks only slots 0 and 1 and returns a two-player-specific result when both are alive.
- `playerInFlagpoleSentFlying` is sized by `Coop::MaxPlayerCount`.

**Impact:** death, alive-player selection, respawn and other stage-state consumers must be traced and generalized together. The current helper cannot represent four independent alive/dead states.

### 3.2 Wireless session and player settings

The title co-op menu uses the DS networking layer:

- `Net::PacketBuffer` is created for settings transfer.
- `onSettingsReceived(aid, ...)` stores settings by wireless AID.
- `receivedSettings` is declared as `[Coop::MaxPlayerCount][SettingsSize]`.
- The host-side opponent nickname path checks `Net::connectedConsoleCount == 2`.
- The same host path scans child AIDs 1 through 3, while the guest path scans parent slots 0 through 3.
- Launch copies settings only for `aid < Coop::MaxPlayerCount`.
- The title menu contains two character choices and uses two-player-specific UI assets.

**Impact:** the DS wireless layer exposes AID slots in a 0–3 range in this code path, but the co-op application logic still sizes and launches only two game players. AID discovery, connected-console count, player-slot assignment and gameplay player identity must be treated as separate concepts and mapped explicitly. The presence of AID slots does not itself prove that the whole mod supports four players.

### 3.3 Fixed two-player character assumptions

The title menu source declares `CoopSym_vsConsoleCharacters[2]` and initializes two character entries during launch. Settings transfer and launch logic are also bounded by the two-player constant.

**Impact:** character selection, input ownership, player settings, character presentation and save data need a four-slot design. Existing two-player graphics and menu layouts cannot simply be stretched to four without UI and asset work.

### 3.4 Flagpole completion is explicitly not ready for more than two

`modules/coop/source9/fixes/flagpole/Flagpole.cpp` contains arrays sized by `Coop::MaxPlayerCount`, including temporary player lists and score sprite bookkeeping. Its `adjustPlayerPositions()` function explicitly has a source comment saying it is not fully prepared for more than two players.

**Impact:** the flagpole is a confirmed gameplay blocker. Four-player stacking, overlap resolution, score ordering and completion conditions need a deliberate redesign and tests.

### 3.5 Camera and level systems

The source includes helpers that iterate through `Game::getPlayerCount()` for camera bounds and player-follow behavior. This is encouraging evidence of some count-driven code, but it does not prove all camera paths are four-player safe. Stage setup also contains two-slot arrays and player-specific assumptions.

**Impact:** audit every raw array, fixed player index, camera bound, view/screen mapping, area transition and warp/entrance path. Four separate phone screens do not remove the game's internal camera and stage-view constraints.

### 3.6 Packet transport and desynchronization

The co-op project uses `Net::PacketBuffer`, `Net::PacketSequencer` and a custom `Packet::transfer()` helper. A settings synchronization mask is present in the title menu. The source also includes a `DesyncGuard` module.

The current static review has not established that all gameplay packet types, transfer completion rules, sequence ownership, timeout handling or desync recovery support four peers.

**Impact:** inspect every packet sender/receiver and callback before changing player count. Verify whether messages are host-broadcast, peer-to-peer, or sequenced per recipient. Define explicit behavior for late joins, host loss, peer disconnect, timeout and recovery. Do not assume the existing two-console transfer pattern automatically scales.

## 4. Proposed four-phone session architecture

This is a target architecture for implementation planning, not an implemented design.

1. **Room discovery:** one phone creates a local DS wireless session; up to three additional phones discover and join it through the emulator's supported local wireless mechanism.
2. **Stable player roster:** the session establishes four unique game slots. The host is assigned one stable slot and each guest receives a stable slot. Wireless AID must be mapped to game slot explicitly.
3. **Session readiness:** each phone reports its player settings and readiness. The host starts only when the configured player count is present and all required settings are synchronized.
4. **Gameplay synchronization:** preserve the game's deterministic assumptions where possible; audit which state is locally simulated and which state must be transferred. Sequence all shared events and validate sender identity.
5. **Shared progression:** one authoritative progression state governs level start, world-map transitions, exits, boss completion, lives, collectibles and save commits.
6. **Disconnect policy:** define pause/continue behavior for a dropped guest, timeout limits, host disconnect behavior and whether reconnect is supported. No silent reassignment of a disconnected player's identity.
7. **Compatibility layer:** the ROM-side mod and emulator local-wireless implementation must agree on peer count, timing and packet semantics. The four-phone game test is a separate acceptance gate from an emulator-only four-device test.

## 5. Implementation work packages

| Work package | Required work | Current status |
|---|---|---|
| WP01 — Network/session audit | Trace discovery, parent/child lifecycle, AID mapping, connection limits and packet callbacks | Partially inspected |
| WP02 — Player roster | Replace two-slot assumptions with a validated 1–4 slot model | Not started |
| WP03 — Player state | Death, respawn, character selection, input ownership and settings | Not started |
| WP04 — Camera/stage | Camera bounds, view mapping, area transitions, warps and spawn layout | Not started |
| WP05 — Gameplay systems | Flagpole, bosses, switches, doors, collision, power-ups and shared events | Not started |
| WP06 — UI/progression | Four-player HUD/menu, world map, lives, save and progression synchronization | Not started |
| WP07 — Reliability | Disconnects, timeouts, host loss, desync recovery and session teardown | Not started |
| WP08 — Device validation | Emulator compatibility and four physical Android phones | Not started |

## 6. Validation plan

Testing must progress in controlled gates. No later gate is considered passed because an earlier one passed.

1. **Static audit:** enumerate every player-indexed array, literal player index, player-count branch, network packet and synchronization callback.
2. **One-phone baseline:** verify the unmodified two-player mod still builds and behaves as expected before introducing four-player changes.
3. **Two-phone regression:** confirm existing co-op remains functional after each networking/player-roster change.
4. **Three-phone session:** verify unique identities, settings, movement, shared events and disconnect handling.
5. **Four-phone session:** verify all four phones join, launch, play a complete level, finish a level and transition together.
6. **Campaign coverage:** test world map, representative normal levels, boss encounters, flagpoles, death/respawn, warp/area transitions and save/progression.
7. **Soak and recovery:** repeated sessions, temporary Wi-Fi loss, guest exit, host exit, timeout and rejoin policy.
8. **Device performance:** record emulator version, Android version, device model, memory pressure, frame pacing, wireless stability and battery/thermal behavior.

The emulator-only Mario Kart DS result is not a substitute for steps 4–8.

## 7. Acceptance criteria

Four-phone local co-op is not accepted until all of the following are demonstrated:

- Four separate Android phones join one local session without internet.
- Each phone controls exactly one distinct player slot.
- All four players appear in the same level and see consistent shared progression.
- Character settings, movement, collisions and shared events remain synchronized.
- Death, respawn, level exits, bosses and flagpole completion work with four players.
- A dropped guest or host follows the documented recovery policy without corrupting the session.
- A complete representative campaign path is tested on four devices.
- No ROM, private SDK headers or copyrighted game assets are committed to the repository or uploaded to CI.

## 8. Current status

| Gate | Status |
|---|---|
| Four-phone requirement clarified | Confirmed |
| Android DS local wireless option identified | Research evidence found |
| Upstream two-player constraints | Confirmed in inspected source |
| Full network packet audit | Pending |
| Full player-index/array audit | Pending |
| Four-player architecture implemented | Not started |
| ROM patch compiled | Not built |
| Four-phone NSMB session | Not tested |
| Playable four-player delivery | Not available |

## 9. Decision and next step

**Decision:** proceed with a dedicated four-player development branch only after WP01 and the complete player-index audit are finished. Preserve the upstream pin and do not modify upstream source in this audit build.

**Next step:** BUILD 007 should complete the exhaustive static inventory of player-indexed state and network packet paths, then produce a file-by-file change map. No ROM, private Nitro SDK headers or game assets are required for that documentation work.
