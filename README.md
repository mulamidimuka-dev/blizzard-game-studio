# Blizzard Game Studio

## New Super Mario Bros. DS Co-op Workspace

This repository tracks the NSMB Co-op upstream project as a pinned Git submodule at `vendor/nsmb-coop`.

### Project target
- Intended mode: **four separate Android phones**, each showing its own game screen and running its own game/emulator instance.
- Desired player range: 1 to 4 players.
- Local connection: same local Wi-Fi network or a compatible Wi-Fi Direct room; internet should not be required for the intended local mode.
- Each participant must provide their own lawful game copy / dump where required by the emulator and project.
- Important: the pinned upstream currently implements a 2-player campaign. Four-player campaign support is a separate engineering target and is not implemented or validated yet.
- Android DS emulators now exist with local wireless multiplayer support, and WatermelonDS release notes report four-device sessions for Mario Kart DS. This does not prove that the NSMB Co-op modification works with four phones.

### Current status
- Workspace documentation: committed.
- Upstream source reference: pinned to `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5` through a Git submodule.
- Reproducible build guide: `docs/NSMB_COOP_BUILD_GUIDE.md`.
- Build environment: not configured in this workspace.
- ROM compilation: not performed.
- Four-phone NSMB session: not tested.
- Playable ROM/patch output: none.
- Standalone four-player prototype: implemented under `prototype/four-player/`.
- Automated host validation: **284 assertions passed, 0 failed** in GitHub Actions run `48318175506`.
- Prototype modules are not yet integrated into the upstream DS game engine.

### Four-player engineering status

The repository contains a host-tested prototype for:
- AID-to-player-slot roster mapping and versioned roster/ACK messages
- Four-console lobby state-machine simulation
- Four-slot player object registry and lifecycle states
- Four-stream input routing
- Four-slot actor target masks and per-phone camera binding
- Versioned four-player campaign save sidecar and legacy two-player migration helper
- A unified per-console runtime facade
- Local NDS image/ARM9/overlay metadata inspection and build preflight tools

See the [BUILD 033 runtime gap audit](docs/BUILD_033_FULL_PROTOTYPE_CI_RUNTIME_GAP_AUDIT.md), [BUILD 035 ARM9 overlay mapping](docs/BUILD_035_ARM9_OVERLAY_MAPPING.md), and [BUILD 040 symbol-region validation](docs/BUILD_040_ROM_SYMBOL_REGION_VALIDATION.md), and [BUILD 042 hook-manifest verification](docs/BUILD_042_HOOK_MANIFEST_CI_CROSS_REFERENCE.md).

**Important:** the 265 passing assertions validate standalone host-side prototype code only. They do not prove a four-player DS ROM, emulator session, or four-phone campaign. The original co-op mod and game engine still contain two-player storage and behavior. Exact-ROM disassembly, private local Nitro headers, a compatible build environment, engine integration, ROM compilation and four-device testing remain outstanding.

### Get the source
Clone this repository with its submodule:

```bash
git clone --recurse-submodules https://github.com/mulamidimuka-dev/blizzard-game-studio.git
```

Or, after cloning:

```bash
git submodule update --init --recursive
```

### Legal and security requirements
The upstream co-op project is licensed under GPL-3.0. Preserve its license and notices when working with the source.

The build requires a clean, legally owned base game image and converted Nitro SDK / Nitro System headers supplied locally. Never commit game images, extracted game assets, private SDK headers, credentials, or machine-specific configuration to this public repository.

No playable ROM or patch is included in this repository at this stage.
