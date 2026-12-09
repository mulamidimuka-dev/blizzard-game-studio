# BUILD 005 — Android and four-player feasibility

**Status:** research and source inspection only. No Android installation, compilation, ROM patching, emulator run, or hardware test was performed.

## 1. Confirmed device arrangement

The intended experience is now clarified:

- Four separate Android smartphones.
- Each player sees the game on their own phone screen.
- Each phone runs its own emulator and its own local game instance.
- Phones connect through the same local Wi-Fi network or a compatible Wi-Fi Direct room.
- The desired mode is local play, without requiring internet access.

This is not four controllers sharing one phone, and not a split-screen game.

## 2. Android DS local wireless: emulator path exists

WatermelonDS for Android documents local DS multiplayer over Wi-Fi Direct. Its release notes report cross-play with SeedlessDS and four-device Mario Kart DS sessions. This is encouraging evidence that four Android handhelds can exchange emulated DS local-wireless traffic.

However, emulator-level support is only one part of the requirement. It does **not** establish that the NSMB Co-op patch supports four players, nor that this particular game/mod combination is stable. The actual four-phone NSMB session remains untested.

The standard melonDS Android port has historically documented local multiplayer limitations, so emulator choice and exact version matter. Do not assume every DS emulator APK supports local wireless.

## 3. Four-player feasibility: major upstream limitation

The pinned NSMB Co-op upstream revision is explicitly a two-player co-op campaign. Source inspection found concrete two-player limits:

- `modules/coop/include/coop/Coop.hpp` defines `Coop::MaxPlayerCount = 2`.
- `modules/coop/include/coop/CoopStage.hpp` declares `isPlayerDead[2]`.
- The title co-op menu sizes received player settings using `Coop::MaxPlayerCount`.
- The upstream README describes its full campaign as two-player local wireless.

Changing the constant from 2 to 4 would be unsafe and insufficient. A proper four-player extension needs a broader audit and implementation covering at least:

1. Wireless session discovery, joining, player identity and host lifecycle for four peers.
2. Packet formats, synchronization masks, timeouts, disconnect/rejoin handling and desync recovery.
3. Every fixed-size player array, player-index assumption and hard-coded two-player branch.
4. Spawn positions, camera tracking, world map, level transitions, respawn and player collision.
5. Bosses, switches, doors, flagpole logic, score displays, UI and save synchronization.
6. Memory use, wireless stability and performance on actual hardware.

No four-player code has been implemented. Four-player support remains a **target requirement**, not a current feature.

## 4. Android / Termux build assessment

Termux is a possible experimental shell environment on Android, but the complete NSMB build chain is not proven to work on the user's phone.

The upstream build still depends on several separate pieces:

- an ARM bare-metal cross-compilation toolchain;
- NCPatcher and nsmbtool binaries that run correctly in the chosen environment;
- locally supplied converted Nitro SDK / Nitro System headers;
- Git and the pinned code reference;
- the user's own clean, compatible base game image, kept local.

The available public documentation does not prove that all dependencies can be installed and run together under Termux on this Android 15 / 4 GB device. The private Nitro headers remain a hard prerequisite. Storage pressure, memory limits, process termination and package compatibility are also unmeasured.

**Decision:** do not install a large toolchain or download large dependencies yet. First perform a small, reversible environment check and verify package availability. Treat any Termux route as experimental until the complete toolchain and a local build are demonstrated. A Linux-capable computer remains the more dependable build environment if the phone route fails.

## 5. Safe repository and build boundaries

- Keep the upstream source pinned; do not silently rewrite its history.
- Develop any four-player work on a dedicated branch after the complete player/network audit.
- Keep game images, extracted game assets and private SDK headers out of GitHub and CI.
- CI may validate repository structure and scripts, but must not claim ROM compilation or gameplay validation.
- Each phone needs a compatible emulator and its own local game instance/copy as required. No game image is included in this repository.
- Do not call the project playable until the four-player patch is built and tested on four separate devices.

## 6. Acceptance gates

| Gate | Status |
|---|---|
| Workspace and upstream pin | Previously checked |
| Android DS local-wireless emulator option identified | Research evidence found |
| Four-phone NSMB emulator compatibility | Not tested |
| Android/Termux complete build toolchain | Not tested |
| Four-player source architecture audit | Initial blockers identified; full audit pending |
| Four-player implementation | Not started |
| ROM patch built | Not built |
| 1–4 player local wireless tested | Not tested |
| Delivered playable output | Not available |

## 7. Next technical step

Prepare a four-player architecture audit and a small compatibility test plan for four Android devices using DS local wireless. Keep the phone-side build feasibility as a separate, read-only diagnostic. No game image or private SDK files are needed for these documentation tasks.
