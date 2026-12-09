# BUILD 003 · Environment Preflight

## Purpose

Provide a local, read-only readiness check before attempting a New Super Mario Bros. DS Co-op patch build.

The script is `tools/preflight.sh`. It checks for the required command-line tools, confirms that `NSMB_NITRO_ROOT` points to a local directory, and optionally checks whether a user-supplied ROM path exists and is readable.

## Run locally

From the repository root:

```sh
bash tools/preflight.sh
```

To include the path to a clean game image that you are legally entitled to use:

```sh
bash tools/preflight.sh "/absolute/path/to/your/clean.nds"
```

Keep the ROM on your own trusted device. Do not commit it, upload it to GitHub, or place it in a shared cloud folder.

## Checks

Required:
- `git`
- `arm-none-eabi-gcc`
- `ncpatcher`
- `nsmbtool`
- `NSMB_NITRO_ROOT` set to a locally supplied, authorized Nitro SDK/header directory

Optional:
- `xdelta3`

The script does not inspect ROM contents, validate SDK compatibility, download dependencies, invoke NCPatcher, generate a patch, or produce an `.nds` file. A READY result only means the basic local prerequisites appear present.

## Next build step

After a READY result, follow the upstream build guide and use the documented NCPatcher command manually. Record the exact tool versions and any build errors before declaring a patch artifact complete.
