# ULTRA PLANET EXPLORER — Foundation pass 0.1

## Changes prepared locally
- Biome changes set the destination planet origin before calculating spawn height.
- Biome texture replacement updates existing scene material references before disposing the old texture pack.
- Biome/sky group clearing disposes unique geometries and materials instead of only dropping child references.
- Engine disposal releases unique scene geometries/materials and renderer render lists.

## Verification
- User-supplied source ZIP inspected: 143 entries, 48.3 MB uncompressed.
- The patch passes a local `patch --dry-run` against the original engine.ts.
- Dependency installation attempted with npm; it timed out.
- No TypeScript check, unit test, Vite build, Android export or APK build is claimed.
- The patch is committed at `patches/ENGINE_FOUNDATION_FIXES.patch`.
- Full runtime source has not yet been imported into GitHub. This branch currently contains the project dossier and patch only.

## Next gate
Import the source tree into `projects/ultra-planet-explorer/source`, run a reproducible dependency install, typecheck and unit tests, then add Android packaging only after the web runtime and touch controls pass.
