# BUILD 004 · Practical Build Route

## Current device and constraints

The target workflow is phone-first (Android 15, 4 GB RAM, limited free storage). The upstream NSMB Co-op build expects a Linux-like development environment plus a cross-compiler, NCPatcher, nsmbtool, and locally supplied Nitro SDK headers. A clean game image that the user is legally entitled to use is also required for the final patch operation.

The Android/Termux route is **not validated** for this project. Do not assume that installing a terminal app makes the complete toolchain compatible or that a 4 GB phone has enough working memory and storage for a reliable build.

## Recommended route

1. Keep the GitHub repository as the source workspace and documentation hub.
2. Use a trusted Linux development machine for the first actual build, if one becomes available. A Windows machine with a supported Linux environment may also work, subject to upstream tool compatibility.
3. Install the exact versions of the ARM cross-toolchain, NCPatcher, and nsmbtool documented by upstream.
4. Obtain the required Nitro SDK/header material through an authorized source and keep it local. It is not part of this repository.
5. Keep the clean game image on that same trusted machine. Never commit it, upload it to GitHub, Dropbox, chat, or CI, and never place it in a public artifact.
6. Run `bash tools/preflight.sh` first. Resolve every required missing item.
7. Follow the upstream build guide for the actual patch command. Save logs and record tool versions.
8. Test the resulting patch only against the user's own compatible game copy in an appropriate emulator or hardware setup. Record test status separately from compilation status.

## Why public CI does not build the game

The GitHub Actions workflow is intentionally limited to checking repository structure, the pinned upstream revision, and shell syntax. It does not receive a ROM or private SDK headers. This keeps copyrighted game data and non-public SDK material out of GitHub.

Do not add ROM files, Nitro SDK headers, emulator BIOS files, or other restricted material to repository secrets or workflow artifacts.

## Phone-only fallback

If no Linux-capable computer is available, pause at source preparation and documentation. We can still maintain the repository, inspect upstream changes, improve the preflight checks, and prepare a reproducible checklist from the phone. Do not label this as a compiled or playable build.

A future Termux experiment should be isolated and optional. It must first verify package availability, architecture compatibility, storage, and toolchain support without using or uploading a ROM. No Termux compatibility claim is made here.

## Acceptance gates

- **Workspace checked:** repository and pinned submodule verified by CI.
- **Preflight syntax checked:** shell parser accepts the diagnostic script.
- **Environment ready:** all local required tools and authorized headers are present.
- **Patch built:** upstream build command exits successfully and creates the expected patch file.
- **Playable tested:** patch is tested with a compatible user-owned game copy.
- **Delivered:** only a legally distributable patch artifact is shared. Never share the original game image.
