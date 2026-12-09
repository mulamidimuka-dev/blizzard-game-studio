# Blizzard Game Studio

## New Super Mario Bros. DS Co-op Workspace

This repository tracks the NSMB Co-op upstream project as a pinned Git submodule at `vendor/nsmb-coop`.

### Project target
- Intended mode: local wireless cooperative campaign.
- Desired player range: 1 to 4 players.
- Important: the pinned upstream currently implements a 2-player campaign. Four-player campaign support is a separate engineering target and is not implemented or validated yet.
- The current working assumption is one local-wireless game system per player, following the upstream architecture.

### Current status
- Workspace documentation: committed.
- Upstream source reference: pinned to `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5` through a Git submodule.
- Reproducible build guide: `docs/NSMB_COOP_BUILD_GUIDE.md`.
- Build environment: not configured in this workspace.
- ROM compilation: not performed.
- Tested output: none.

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
