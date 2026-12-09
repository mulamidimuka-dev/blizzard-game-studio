# BUILD 015 — Wireless AID Mapping & Four-Player Session Protocol Audit

**Status:** pinned-source and pinned-header audit completed. Protocol design documented. No networking code modified; no four-console session run.

## 1. Evidence baseline
- NSMB Co-op source: `ShaneDoyle/nsmb-coop` commit `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`.
- NSMB Code Reference: `MammaMiaTeam/NSMB-Code-Reference` commit `5ebd4318e438234f1cd9ef2686783009a6d4834f`, matching the upstream `nsmbref.lock`.

## 2. Wireless layer capacity is four
The pinned reference defines `Wifi::MaxConsoleCount = 4`; `Net::MaxConsoleCount` aliases it. The network headers declare four-console arrays for console keys, packet sequencer state, per-console receive buffers and related transport data. `Net::localAid`, `connectedConsoleCount`, `expectedConsoleCount` and `consoleStates` are network-level concepts.

This establishes a four-console-sized data model in parts of the DS wireless/network layer. It does **not** establish that the complete game, emulator implementation, co-op lobby or gameplay supports four players.

## 3. Existing co-op lobby is explicitly two-console
In `TitleCoopMenu.cpp` at the pinned upstream commit:
- `updateLink()` rejects any session where `Net::connectedConsoleCount != 2`.
- The lobby waits for `state.syncedAidMask == 0b11`, so its settings handshake expects exactly the two low AID bits.
- `State::receivedSettings` is sized `[Coop::MaxPlayerCount][SettingsSize]`.
- `Coop::MaxPlayerCount` is a compile-time constant equal to `2` in `Coop.hpp`.
- The host/guest flow uses one parent broadcast and child scan, followed by host acceptance and a two-party settings exchange.
- `launch()` loops only to `Coop::MaxPlayerCount`, loads settings by `aid`, and uses `Net::localAid` to choose the Mario/Luigi identity.

These are hard two-player assumptions, not just a menu display limitation. Extending only the lobby count would risk out-of-bounds settings writes and incorrect player identity/state mapping.

## 4. Existing AID-to-player coupling
Observed source paths use the network AID directly in gameplay-related decisions:
- `Game::luigiMode = Net::localAid` in lobby launch.
- World-map hooks return or use `Net::localAid` as the local player identifier.
- The world-map level-load assembly passes `Net::localAid` as a player ID and hard-codes `playerMask = 3`, character IDs 0 and 1.
- Save ownership is host-only (`localAid != 0` returns without writing the backup), and the custom save extension stores Luigi-specific values for player slot 1.

Therefore a four-player extension must not assume that a wireless AID is a stable gameplay slot. AID 0..3 is a transport address; game slot 0..3 must be assigned through an explicit, synchronized session mapping.

## 5. Input and packet capacity distinction
The pinned reference declares `Input::consoleKeys[4]`, but virtual-player structures such as `playerMapping[2]`, `playerKeysHeld[2]`, `playerKeysPressed[2]`, repeat timers and directional flags are sized for two game players. This is another concrete split between four console input records and two virtual game-player records.

The network packet API exposes `MaxConsoleCount = 4`, `PacketSequencer::buffers[MaxConsoleCount]`, `PacketBuffer::buffers[MaxConsoleCount]`, and per-console sequencer state arrays. However, upstream `Packet.cpp` builds a four-entry local pointer array and assigns only the sender's buffer before calling the engine sequencer. Its full callback and transfer semantics have not been runtime-validated for four peers. Header capacity alone is not proof that the current helper can broadcast a new four-peer gameplay protocol safely.

## 6. Proposed four-player lobby protocol
Before gameplay, implement an explicit host-authoritative roster:
1. Host starts the local wireless session and reserves gameplay slot 0.
2. Up to three clients join; the host records each connected AID and assigns one unused gameplay slot.
3. Every console receives the same roster table: session generation, AID, gameplay slot, character choice and connection state.
4. All peers acknowledge the exact roster generation and checksum before the host permits launch.
5. Gameplay code resolves AID-to-slot through the roster table; no gameplay module may use `localAid` directly as a player array index unless the value has first been translated and range-checked.
6. On disconnect, pause the session and negotiate a controlled rejoin or abort. Do not silently renumber active player slots mid-level.
7. Save writes remain host-authoritative; save payloads and per-player data must be expanded to four slots with versioned serialization.

Suggested invariants:
- Exactly one host and one unique slot per connected participant.
- AID values are unique within the active session; gameplay slots are unique and in `[0, 3]`.
- Roster checksum and generation match on every console before launch.
- A packet from an unknown AID or stale generation is rejected.
- A missing peer cannot be interpreted as a valid default player.

This is a design proposal only. No packet format, handshake, rejoin logic or four-player roster has been implemented yet.

## 7. Required code migration map
| Area | Current evidence | Four-player work required |
|---|---|---|
| Lobby | exact count 2; `0b11` mask | accept 2–4 consoles; full roster ACK mask |
| Player identity | AID used as player ID | explicit AID↔slot table |
| Player arrays | numerous two-slot arrays | expand and audit every consumer |
| Input | 4 console records, 2 virtual-player records | route four physical inputs into four virtual players |
| Packets | transport structures sized for 4 | prove transfer semantics and four-peer delivery |
| World map | hard-coded two-player mask/characters | four-player level-load and world-map behavior |
| Saves | host-only write; Mario/Luigi packing | versioned four-player save state |
| Camera/collision | prior audits show two-view/two-player assumptions | four-player camera, collision and rendering architecture |

## 8. BUILD 015 decision
**GO** for a four-console session-layer design and implementation investigation, because the pinned wireless headers define four-console capacity.

**NO-GO** for claiming the existing NSMB Co-op mod is four-player capable. The co-op lobby, settings, input/game-player arrays, identity mapping, world map, save system and gameplay remain two-player.

## 9. Verification
- Exact pinned upstream lobby source inspected.
- Exact pinned network, packet, Wi-Fi and input headers inspected.
- BUILD 014 preflight fixture suite: 7 passed, 0 failed.
- No ROM or private SDK files used.
- No wireless packet runtime test, emulator test or four-phone test performed.
- No gameplay source code changed.

## 10. Next
**BUILD 016 — AID/Player Slot Migration Inventory.** Enumerate every direct use of `Net::localAid`, every two-player array and every fixed player-0/player-1 branch across the complete co-op module, then produce a source-file-level migration matrix and dependency order before editing gameplay code.