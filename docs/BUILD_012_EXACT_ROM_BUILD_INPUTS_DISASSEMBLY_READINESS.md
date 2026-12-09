# BUILD 012 — Exact ROM Revision, Build Inputs & ARM9 Disassembly Readiness

**Status:** source/build-input audit completed; exact-ROM binary verification and disassembly remain blocked. No ROM image was accessed, uploaded or compiled. No gameplay source code modified.

**Owner authorization:** the project owner approved the planned workflow through compilation. This authorization is active. The current environment still lacks the private/local inputs required to perform the actual build.

## 1. Target remains unchanged

Four separate Android phones, each running an independent DS game instance and showing its own screen, with four simultaneously active characters in one cooperative New Super Mario Bros. DS campaign over local wireless, without internet.

The pinned upstream mod currently implements two-player co-op. Four-player support remains a separate engineering extension, not an existing upstream feature.

## 2. Repository and upstream provenance checked

BGS repository:
- `mulamidimuka-dev/blizzard-game-studio`
- Upstream is configured as Git submodule `vendor/nsmb-coop`.
- `.gitmodules` points to `https://github.com/ShaneDoyle/nsmb-coop`.
- BGS build guide pins upstream commit `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`.
- Upstream license: GPL-3.0.

The BGS guide states the build prerequisites and commands. The upstream README at the pinned source baseline describes the same two-player feature set and the build process.

The BGS GitHub Contents API does not expose the submodule's nested files as ordinary files at `vendor/nsmb-coop/...`; the submodule is a gitlink. Therefore this audit used the upstream repository directly for upstream documentation, rather than treating a 404 on the nested path as a missing upstream file.

## 3. Base ROM identification data from upstream README

The upstream README's Notes section identifies the expected clean USA base image as:

| Field | Upstream reference |
|---|---|
| Common filename | `New Super Mario Bros (USA).nds` |
| Size | `33,554,432` bytes |
| CRC32 | `0197576a` |
| MD5 | `a2ddba012e5c3c2096d0be57cc273be5` |
| SHA-1 | `a22713711b5cd58dfbafc9688dadea66c59888ce` |
| SHA-256 | `9f67fef1b4c73e966767f6153431ada3751dc1b0da2c70f386c14a5e3017f354` |

These are copied as identification checksums from the upstream README. They are not evidence that a ROM was supplied or verified in this workspace.

**Important:** do not upload a ROM to GitHub, Dropbox, public CI, or this chat. Keep any personally owned base image on the user's local machine and use it only with a lawful personal build process.

## 4. Build prerequisites confirmed by upstream documentation

Required:
- Git;
- ARM bare-metal cross-compilation toolchain, including `arm-none-eabi-gcc`;
- NCPatcher 2.x;
- `nsmbtool`;
- converted Nitro SDK / Nitro System headers, supplied locally and referenced through `NSMB_NITRO_ROOT`.

Optional:
- `xdelta3`, for generating distributable patch files.

The upstream README says the converted Nitro SDK / Nitro System headers are private and cannot be fetched by the build tooling. They are a local machine-specific prerequisite.

The documented build sequence is:

```bash
nsmbtool reference sync
ncpatcher build --variant en --rom /absolute/path/to/clean.nds
```

The all-language variant command is:

```bash
nsmbtool reference sync
ncpatcher build --all-variants --rom /absolute/path/to/clean.nds
```

Expected ROM outputs are written under `build/nds/`; optional xdelta outputs are under `build/xdelta/`.

## 5. Local environment readiness

The current BGS repository guide explicitly records:
- build environment not configured in the workspace;
- local Nitro headers unavailable in the workspace;
- no base ROM supplied to the workspace;
- ROM compilation not performed.

The user's known workflow constraints are Android phone-only, no computer, limited free storage and a zero-cost budget. No Android/Termux ARM cross-build route has been demonstrated for this exact project, its NCPatcher 2.x dependency, nsmbtool, and private Nitro headers.

Therefore the immediate build blocker is not simply a missing compiler executable. It is the absence of a validated, complete and compatible build environment plus the required private/local inputs.

No request is made for the user to upload the ROM or private Nitro headers. No copyrighted game image or proprietary SDK material is stored in the BGS repository.

## 6. Exact-ROM disassembly status

The upstream README's checksum data gives a reproducible target-image identity for local verification. It does not itself provide:
- the actual target ROM bytes;
- an ARM9 binary extracted from that ROM;
- an overlay table verified against that image;
- a matching symbol/map file proven to correspond to that exact image;
- original instruction bytes at the co-op patch sites.

The earlier `symbols9.x` exploratory file was fetched from the engine-reference repository's default branch, not proven to be identical to the locked engine-reference revision and not yet matched against the expected base image. Its addresses remain leads only.

Consequently this build does not claim to have disassembled the exact ROM or verified any hook address.

## 7. Player lifecycle trace: evidence and remaining gaps

The pinned reference header exposes `Game::spawnPlayer`, `Game::getPlayer`, `Game::setPlayer`, and `Actor::spawnActor` declarations/symbol leads. However, declaration and symbol names do not establish:
- the exact allocation implementation;
- whether Player instances are heap allocated, pool allocated or statically owned;
- how destruction/reinitialization is performed;
- how the engine updates and unregisters player actors;
- the available heap budget in a real stage;
- whether extra Player instances can safely pass through all vanilla lifecycle routines.

These must be answered using exact-ROM disassembly, available implementation bodies or controlled runtime instrumentation. No such runtime measurement has been performed.

## 8. BUILD 012 gate decision

| Gate | Status |
|---|---|
| Upstream repository and pinned mod commit | Confirmed |
| Submodule path and URL | Confirmed |
| Upstream base-image checksum reference | Confirmed from README |
| User's local ROM checksum | Not supplied or verified |
| Local Nitro SDK headers | Not available in workspace |
| Complete local build toolchain | Not configured or validated |
| Exact-ROM ARM9 extraction | Not performed |
| Exact-ROM overlay/symbol correspondence | Not verified |
| Player allocation implementation | Not traced |
| Player destruction/lifecycle implementation | Not traced |
| Runtime heap budget | Not measured |
| Hook original-byte validation | Not performed |
| Compilation | Not performed |
| Four-phone test | Not performed |

**Decision:** proceed toward compilation as authorized, but do not bypass exact-ROM and build-input gates. First establish a reproducible local build environment that keeps the ROM and private SDK headers local. Then verify the image checksum locally and capture the actual build log. Only after that should the exact-ROM disassembly and hook-site validation be marked complete.

## 9. Next step — BUILD 013

**BUILD 013 — Reproducible Build Environment & Local Preflight Design**

Scope:
1. Define a minimal, reproducible build environment for the pinned upstream commit.
2. Separate public source/tool installation from private local inputs.
3. Add preflight checks for tool versions, `NSMB_NITRO_ROOT`, reference lock, ROM size and checksum.
4. Ensure the preflight never copies the ROM or private headers into Git, CI artifacts or public storage.
5. Define a build log and artifact manifest that records variant, commit, tool versions, checksums and output paths without embedding copyrighted content.
6. Determine whether the phone-only constraint can be supported without claiming an untested Termux workflow; otherwise document the minimum external build environment required.

No actual ROM or private SDK material is needed in the public repository to implement safe preflight documentation and scripts.

## 10. Final status

BUILD 012 closes the public-documentation question of the expected base-image identity and confirms the build prerequisites. It does not close exact-ROM disassembly, memory allocation or hook safety.

- Code changes: none.
- ROM image handled: no.
- ROM compilation: not performed.
- CI: not run for this audit.
- Emulator/device tests: not performed.

The four-player objective remains the engineering target. Two-player upstream behavior must not be represented as four-player functionality.
