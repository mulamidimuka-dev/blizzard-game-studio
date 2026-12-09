# NSMB Co-op build guide

## Upstream source

The upstream implementation is included as a Git submodule at `vendor/nsmb-coop`.

- Upstream: https://github.com/ShaneDoyle/nsmb-coop
- Pinned upstream commit: `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`
- Upstream license: GPL-3.0
- Release reference: v2.5

The submodule pin makes the source revision reproducible. To initialize it after cloning this workspace:

```bash
git submodule update --init --recursive
```

## What the project provides

The upstream project describes a two-player local-wireless cooperative campaign, including levels, world-map play, adapted boss encounters, respawning, desynchronization recovery and language variants.

## Build prerequisites

The current upstream README specifies:

- Git
- ARM bare-metal cross compiler: `arm-none-eabi-gcc` and related tools
- NCPatcher 2.x
- `nsmbtool`
- Converted Nitro SDK / Nitro System headers, supplied locally and referenced by `NSMB_NITRO_ROOT`
- `xdelta3` (optional, for generating patch files)

The Nitro headers are not distributed with the project. Keep them outside this public repository.

## Build command

After installing the prerequisites, setting `NSMB_NITRO_ROOT`, and obtaining a clean, legally owned base game image for personal use, run this from the upstream project directory:

```bash
nsmbtool reference sync
ncpatcher build --variant en --rom /absolute/path/to/clean.nds
```

To build all language variants:

```bash
nsmbtool reference sync
ncpatcher build --all-variants --rom /absolute/path/to/clean.nds
```

Expected output is under `build/nds/`; generated xdelta patches, when enabled by the project configuration, are under `build/xdelta/`.

## Security and distribution

- Do not commit a game image, extracted game assets, private SDK headers, credentials, or machine-specific `.ncpatcher.env` to this repository.
- Do not upload a game image to public CI artifacts or public file storage.
- Distribute only outputs you are legally permitted to share, and preserve upstream GPL-3.0 notices.
- A successful source checkout is not a successful ROM build. Record the actual compiler output and validation separately.

## Current workspace status

This repository now pins the upstream source as a submodule and documents the reproducible setup. The ROM build has **not** been run in this workspace: the required local Nitro headers and a user-supplied base image are not available here.
