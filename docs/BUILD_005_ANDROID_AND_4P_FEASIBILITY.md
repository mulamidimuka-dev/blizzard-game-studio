# BUILD 005 — Android and four-player feasibility

**Status:** research and source inspection only. No Android installation, compilation, ROM patching, emulator run, or hardware test was performed.

## 1. Updated product requirement

The requested target is a local-wireless cooperative campaign supporting **1–4 players**. The current working assumption is one DS-family game system per participant, matching the existing upstream project's local-wireless model. If the intended setup is four people sharing one device, that would be a different architecture and is not covered by this assessment.

## 2. Four-player feasibility: major upstream limitation

The pinned upstream revision is explicitly a two-player co-op campaign. Source inspection found concrete two-player limits:

- `modules/coop/include/coop/Coop.hpp` defines `Coop::MaxPlayerCount = 2`.
- `modules/coop/include/coop/CoopStage.hpp` declares `isPlayerDead[2]`.
- The title co-op menu sizes received player settings using `Coop::MaxPlayerCount`.
- The upstream README describes its full campaign as two-player local wireless.

This means changing the constant from 2 to 4 would be unsafe and insufficient. A proper four-player extension needs a broader audit and implementation covering at least:

1. Wireless session discovery, joining, player identity and host lifecycle for four peers.
2. Packet formats, synchronization masks, timeouts, disconnect/rejoin handling and desync recovery.
3. Every fixed-size player array, player-index assumption and hard-coded two-player branch.
4. Spawn positions, camera tracking, world map, level transitions, respawn and player collision.
5. Bosses, switches, doors, flagpole logic, score displays, UI and save synchronization.
6. Memory use, wireless stability and performance on actual hardware.

No four-player code has been implemented. Four-player support remains a **target requirement**, not a current feature.

## 3. Android / Termux assessment

Termux is a possible experimental shell environment on Android, and NCPatcher release notes mention ARM64 device support. These facts do not establish that the complete NSMB build chain works on this phone.

The upstream build still depends on several separate pieces:

- an ARM bare-metal cross-compilation toolchain;
- NCPatcher and nsmbtool binaries that run correctly in the chosen environment;
- locally supplied converted Nitro SDK / Nitro System headers;
- Git and the pinned code reference;
- the user's own clean, compatible base game image, kept local.

The available public documentation does not prove that all dependencies can be installed and run together under Termux on this Android 15 / 4 GB device. The private Nitro headers remain a hard prerequisite. Storage pressure, memory limits, process termination and package compatibility are also unmeasured.

**Decision:** do not install a large toolchain or download large dependencies yet. First perform a small, reversible environment check and verify package availability. Treat any Termux route as experimental until the complete toolchain and a local build are demonstrated. A Linux-capable computer remains the more dependable build environment if the phone route fails.

## 4. Safe repository and build boundaries

- Keep the upstream source pinned; do not silently rewrite its history.
- Develop any four-player work on a dedicated branch after the complete player/network audit.
- Keep game images, extracted game assets and private SDK headers out of GitHub and CI.
- CI may validate repository structure and scripts, but must not claim ROM compilation or gameplay validation.
- Do not call the project playable until a patch is built from the user's own compatible local copy and tested.

## 5. Acceptance gates

| Gate | Status |
|---|---|
| Workspace and upstream pin | Previously checked |
| Android/Termux complete toolchain | Not tested |
| Four-player source architecture audit | Initial blockers identified; full audit pending |
| Four-player implementation | Not started |
| ROM patch built | Not built |
| 1–4 player local wireless tested | Not tested |
| Delivered playable output | Not available |

## 6. Next technical step

Create a four-player architecture audit before changing upstream code. In parallel, keep Android feasibility to a read-only, low-storage diagnostic. No ROM or private SDK files are needed for either documentation task.
