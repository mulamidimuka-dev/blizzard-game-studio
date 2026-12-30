# Source import and build gate — 2026-12-30

## Source archive inspected
- Original archive: `ultra-planet-explorer-30-d-c-2026-12-40-30.zip`
- Original archive entries: 143 (including directories)
- Original regular files: 130
- Original uncompressed size: 48,359,531 bytes (about 48.3 MB)
- Local extracted source: 130 original files; source code and AISTUDIO reference images included.
- The existing engine foundation patch is already present in the extracted engine source. Its key changes include safe scene resource disposal, texture-reference replacement during biome changes, and spawn-height calculation after destination-origin assignment.

## Local packaging prepared
A separate local handoff archive was assembled with the 130 original source files plus:
- Capacitor app configuration
- Android packaging runbook
- RobotExpressive asset provenance note
- Source manifest with per-file SHA-256 hashes

This local archive is not yet uploaded to this GitHub branch.

## Android preparation
- Capacitor app ID: `com.blizzardgamestudio.ultraplanetexplorer`
- App display name: `Ultra Planet Explorer`
- Web output directory: `dist`
- Dedicated GitHub Actions workflow now includes Node 22, Java 21, TypeScript validation, core tests, Vite build, Capacitor Android sync, Gradle debug APK build and artifact upload.
- The workflow intentionally skips until `projects/ultra-planet-explorer/source/package.json` exists in the branch.

## Actual verification and blockers
- Local runtime: Node v22.16.0, npm v10.9.2.
- `npm install --no-audit --no-fund` timed out in this environment.
- Offline npm install failed because the dependency cache is incomplete.
- Direct Node TypeScript test attempt failed because extensionless TypeScript imports are not resolved by Node's native type stripping; this is not a failing application assertion.
- No dependency-complete typecheck, test suite, Vite build, Android Gradle build, APK or device validation has been completed.
- The container has Java 21 but no configured Android SDK/Gradle installation.
- The extracted source is present in the current working container, but the 130 original files have NOT yet been committed into GitHub. The current GitHub branch contains project documentation, Capacitor configuration, asset provenance and the Android CI workflow only.

## RobotExpressive
- Official Three.js example asset identified: `examples/models/gltf/RobotExpressive/RobotExpressive.glb`.
- Upstream README identifies Tomás Laulhé as creator and CC0 1.0 as the license; Don McCurdy's modifications add facial morph targets and GLTF conversion/optimization.
- Asset integration is NOT complete. The exact GLB has not yet been downloaded, pinned, hashed, bundled or connected to the player animation controller.
- Dropbox candidate `/BGS_ASSET_LIBRARY/00_SHARED_ASSETS/01_CHARACTERS/bake3d-robot-animated.glb` is a different 14,777,204-byte file and is not the official RobotExpressive model.

## Next required gate
Transfer the 130-file source tree into `projects/ultra-planet-explorer/source` on this branch. Then run the dedicated GitHub Actions workflow and fix actual dependency/type/test/build failures before proceeding to APK validation.