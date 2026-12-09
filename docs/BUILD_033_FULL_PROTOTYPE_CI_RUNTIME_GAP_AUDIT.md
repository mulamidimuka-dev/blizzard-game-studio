# BUILD 033 — Full Prototype CI Matrix & Runtime Gap Audit

**Status:** all standalone four-player prototype suites pass in GitHub Actions. This is the final prototype-level verification gate before any attempt to integrate with the original DS engine.

## 1. CI evidence
GitHub Actions run `48313453994` — `Four-player prototype checks` — completed successfully.
GitHub Actions run `48313453979` — `NSMB Workspace Checks` — completed successfully.

| Test suite | Passed | Failed |
|---|---:|---:|
| Roster mapping | 36 | 0 |
| Versioned roster protocol | 26 | 0 |
| Four-console lobby simulator | 26 | 0 |
| Player object registry | 32 | 0 |
| Four-stream input router | 26 | 0 |
| Actor/player filter | 30 | 0 |
| Per-phone camera binding | 21 | 0 |
| Four-player campaign save | 16 | 0 |
| Unified runtime facade | 37 | 0 |
| Build preflight rejection tests | 7 | 0 |

**Total: 257 passed, 0 failed.**

## 2. What is implemented and verified
- A four-slot logical roster with AID-to-slot mapping independent of wireless AID values.
- Versioned roster and ACK packet serializers with sender identity validation.
- Four-console host/client lobby state-machine simulator.
- Four-slot external player-object registry and lifecycle state model.
- Four independent input streams with sequence ordering and wrap handling.
- Four-slot actor target masks held outside vanilla `StageEntity` memory.
- Per-phone camera binding independent of player slot and viewport index.
- Four-slot campaign save sidecar with two-player migration helper and host-authority checks.
- Per-console runtime facade composing the preceding modules.
- Local build preflight script that keeps ROM and private SDK files outside the repository.

## 3. What is not implemented
- No changes to the upstream `vendor/nsmb-coop` gameplay source.
- No expansion of `Game::players[2]`, engine player-state arrays or collision arrays.
- No actual construction, registration, update or destruction of four Nintendo DS `Player` objects.
- No live lobby/network adapter connected to `Net::PacketBuffer` or `Packet::transfer`.
- No real four-player world-map, stage, boss, respawn, camera, save or HUD behavior.
- No exact-ROM disassembly, memory measurement or hook-byte verification.
- No ROM or xdelta patch compiled.
- No emulator test and no four-phone local wireless test.

## 4. Hard blockers for the real game build
1. The exact clean USA base image is not present in the workspace. Its identity must be verified locally against upstream's documented size and hashes.
2. Converted Nitro SDK/Nitro System headers are private local inputs and are not present in the workspace.
3. The complete ARM toolchain, NCPatcher 2.x and `nsmbtool` have not been configured in a compatible local build environment.
4. Exact-ROM ARM9 disassembly is required to verify the player and packet API symbol addresses against original bytes.
5. Runtime memory and actor-pool headroom must be measured before allocating two additional Player instances or extension records.
6. The user's phone-only Android/Termux environment has not been validated for the full upstream build toolchain.

These inputs must remain local. Do not upload the ROM or private Nitro headers to GitHub, Dropbox, public CI, or this chat.

## 5. Final engineering decision
**Prototype core: GO.** The host-side architecture and test matrix are implemented and green.

**Live engine integration: NO-GO for now.** The pinned engine and co-op mod remain structurally two-player. Extending the live game without exact-ROM lifecycle, packet and memory proof would be unsafe and would risk a broken ROM.

**Compilation: BLOCKED.** No build command has been run against a real ROM in this workspace. The green CI workflow compiles only the standalone prototype modules.

## 6. Next technical sequence
1. Complete BUILD 034 exact-ROM input and ARM9 extraction/disassembly readiness.
2. Trace player spawn, pointer table access, constructor/destructor, heap allocation and stage lifecycle on the exact base image.
3. Trace packet sequencer behavior and confirm four-peer send/receive semantics.
4. Implement an engine adapter only after those two traces pass.
5. Expand engine storage, input, collision, camera, stage, save and gameplay systems in dependency order.
6. Compile a private local build, capture compiler logs and verify outputs.
7. Test 2-player regression, then 3-player, then 4-player local wireless with four separate Android devices.

BUILD 033 does not mark the game complete. It marks the standalone prototype complete enough to enter the exact-ROM integration gate.