# BUILD 013 — Reproducible Build Environment & Local Preflight

**Status:** preflight helper and build protocol added. No ROM or private Nitro SDK material was accessed. No ROM compilation was run.

## Pinned inputs verified
- Upstream: `ShaneDoyle/nsmb-coop` at `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`.
- Code reference: `MammaMiaTeam/NSMB-Code-Reference` at `5ebd4318e438234f1cd9ef2686783009a6d4834f`, read from the pinned upstream `nsmbref.lock`.
- Private SDK headers are expected at `NSMB_NITRO_ROOT/include`.
- `ncpatcher.yaml` configures ARM7 and ARM9, and the ARM9 build includes the local Nitro headers, pinned reference headers and generated headers.

## Implemented helper
File: `scripts/preflight-build.sh`.
It defaults to preflight-only. It checks an absolute readable ROM path, the initialized upstream submodule and exact commit, local Nitro include path, required compiler/build tools, the expected ROM size, MD5, SHA-1 and SHA-256. CRC32 is additionally checked if `crc32` is installed.
It rejects ROM and private Nitro headers located inside the BGS Git worktree. It does not copy, upload or print the ROM path. It invokes `nsmbtool reference sync` and `ncpatcher build` only when `--build` is supplied.

## Usage
From the BGS repository root in Linux/Bash:
```bash
bash scripts/preflight-build.sh --rom /absolute/path/to/clean.nds --variant fr
bash scripts/preflight-build.sh --rom /absolute/path/to/clean.nds --variant fr --build
```
The second command compiles only after all preflight checks pass. The script does not install the toolchain or private SDK.

## Environment decision
The helper targets Bash on a Linux-capable environment. It does not claim Android/Termux compatibility. The complete toolchain, NCPatcher, nsmbtool and private headers have not been validated on the user's phone. No large phone installation is recommended based on an untested assumption.

## Verification limits
- Upstream config and lock inspected at the exact pinned commit.
- Helper committed; shell syntax and controlled fixture tests are pending BUILD 014.
- No real ROM preflight, toolchain invocation, ROM compilation, emulator test or four-phone test has occurred.
- No four-player code has been implemented.

## Next
**BUILD 014 — Local Build Harness Validation & Artifact Provenance:** test preflight rejection paths with fake tool fixtures and no ROM, and define a local-only build manifest. Do not simulate a successful ROM build.