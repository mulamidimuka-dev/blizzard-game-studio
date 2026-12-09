# Build environment readiness checklist

This checklist separates the source workspace from the machine-specific inputs needed for a real ROM build.

## Public repository inputs

- [x] Upstream co-op project pinned as a Git submodule.
- [x] GPL-3.0 source reference recorded.
- [x] Build instructions documented.
- [x] Automated workspace integrity check added.
- [ ] GitHub Actions run observed and reviewed.

## Local build machine inputs

- [ ] ARM bare-metal toolchain installed (`arm-none-eabi-gcc` and companion tools).
- [ ] NCPatcher 2.x installed and available on `PATH`.
- [ ] `nsmbtool` installed and available on `PATH`.
- [ ] Converted Nitro SDK / Nitro System headers obtained through an authorized source and kept outside the public repository.
- [ ] `NSMB_NITRO_ROOT` configured locally.
- [ ] User's own clean base game image available locally.

## Build and validation

Only after every required local dependency is available:

1. Initialize the submodule.
2. Run `nsmbtool reference sync`.
3. Build one language variant using the upstream documented command.
4. Check that the expected output file exists and record its checksum.
5. Test the resulting personal build in a compatible emulator or hardware setup.

Do not upload a ROM image, extracted game assets, private SDK headers, or credentials to public repository files or public CI artifacts. The workspace check workflow deliberately does not access or build a ROM.

## Status

The automated job checks repository structure and the exact pinned upstream commit only. It is not a compiler test, ROM build, multiplayer test, or device validation.
