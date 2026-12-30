# Asset, QA & Release Plan
## ULTRA PLANET EXPLORER

**Status:** DOCUMENTED DRAFT.

## 1. Asset sources
Primary source: Dropbox `/BGS_ASSET_LIBRARY/00_SHARED_ASSETS`. The current metadata listing includes candidate robot GLB files, character GLTF/BIN pairs, animation libraries, creature GLBs, vehicle GLBs, sci-fi weapon models, VFX archives, UI packs and audio folders. Listing metadata does not prove file integrity, license, rig compatibility or integration.

Candidate records observed:
- `bake3d-robot-animated.glb` (about 14.8 MB): candidate character asset; inspect animations, license and visual style.
- `low-poly-mech-robot.glb` (about 1.7 MB): lower-detail candidate, not automatically suitable as hero.
- `UAL1_Standard.glb` and `UAL1_Standard_RM.glb`: animation library candidates; verify compatible skeleton and redistribution terms.
- `ultimate_monsters_pack.glb`, dragon/phoenix/griffin GLBs: creature candidates, inspect species fit and licenses.
- `cyberpunk-sports-car.glb`, `supercar.glb`: vehicle candidates; verify suitability as planetary vehicles before use.
- `free_pack_-_sci_fi_weapon.glb` and Kenney blaster packs: weapon candidates.
- `gothic_architectural_structures.zip`: environment archive candidate, style fit and contents unverified.
- `kenney_particle-pack.zip`, `kenney_smoke-particles.zip`: VFX candidates.
- `kenney_ui-pack.zip`, `game-icons.net.png.zip`: UI candidates.

The Three.js RobotExpressive example remains the requested first-character candidate. It must be checked against the Dropbox robot files, and the chosen hero source must be confirmed before implementation. Do not silently replace the requested character with another robot.

## 2. Asset manifest fields
assetId, sourcePath, sourceFileName, sourceHash, fileSize, format, licenseName, licenseUrl, attribution, redistributionAllowed, commercialUseAllowed, rigType, animationClips, textureSet, triangleCount, materialCount, LODs, importStatus, optimizationStatus, targetTier, notes.

## 3. Asset processing
Download exact source bytes → hash → inspect archive safely → inspect model/scene → verify license → optimize → import → runtime smoke test → record manifest. Keep source originals in Dropbox. Do not reorganize/delete user files. Do not upload unlicensed or restricted binaries to the public repository.

## 4. QA matrix
- Static: TypeScript, lint, dependency audit and asset manifest validation.
- Unit: world math, combat, quest state, survival, recipes, save migration.
- Integration: biome transition, asset streaming, building placement, power network, crafting, quest events and save/load.
- Runtime: startup, scene changes, context loss, pause/resume, low-memory recovery.
- Mobile: touch, multi-touch, safe areas, orientation, thermal and battery behavior.
- Android: install, launch, background/resume, storage, permissions and uninstall/reinstall.
- Performance: sustained frame time, memory, draw calls, loading and thermal profile.
- Release: artifact path, APK type, package ID, version, SHA-256 and workflow logs.

## 5. Android packaging
Initial candidate: Capacitor wrapping the existing Vite output, pending proof-of-concept. CI must pin Node, package manager, JDK, Android SDK/build tools and Capacitor/Gradle versions. Keep debug and release signing separate. Do not commit keystores or credentials. Release APK requires configured signing secrets.

## 6. Milestone acceptance
M1: source import + stable startup + mobile controls + save + one polished playable tropical region.
M2: full planet loop with gathering, survival, combat, crafting and construction.
M3: spacecraft, orbit, one moon/station and navigation.
M4: five-galaxy registry and 50 primary planet definitions with streaming.
M5: deeper quest, ecology, faction, vehicle and colony systems.
M6: Android build, performance/QA gates, release APK and verified checksum.

## 7. Evidence ledger
At each release record commit SHA, workflow run URL, artifact ID/name/size, SHA-256, test names/results, device/OS if physically tested, known limitations and date. No status is upgraded without evidence.
