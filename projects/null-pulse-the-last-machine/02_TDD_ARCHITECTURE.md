# 02 — Technical Design Document (TDD)

## 1. Authority

PHASE 02 TDD V1.0 is approved / locked and outranks this implementation guide. The requirements below fill common production gaps and must be reconciled with the exact approved TDD before code is changed. Do not silently replace its engine, renderer, networking or platform decisions.

## 2. Platform and performance targets

Primary user validation reference: Android 15, 4 GB RAM, 720×1600 physical screen, Chrome mobile as a browser reference. The game target platform must remain the one specified in the approved TDD. If Android is included, provide a scalable build and a tested installable package.

Performance tiers:
- **LOW:** stable gameplay, reduced shadow/VFX/geometry density, lower render scale, smaller texture pools.
- **BALANCED:** default profile for the reference phone.
- **HIGH:** enhanced resolution, shadows and effects on capable hardware.
- **CUSTOM:** user-controlled settings with safe bounds.

Do not promise a fixed FPS before profiling. Establish a measurable target after the first representative scene and record average frame time, 1% low, memory, CPU/GPU load, thermal behavior and battery draw.

## 3. Architecture layers

Use the architecture already locked in TDD V1.0. The following logical boundaries should exist regardless of engine:

- **Presentation:** menus, HUD, overlays, subtitles and accessibility.
- **Game flow:** title, loading, act, mission, checkpoint, results and pause state.
- **Gameplay:** player, approved abilities/actions, interactions, enemies and bosses.
- **World:** region streaming, scenes, navigation, collision and environmental state.
- **Narrative:** dialogue, act flags, mission triggers and codex/archive data.
- **Progression:** unlocks, mission records and save schema.
- **Audio:** music, ambience, dialogue, UI and dynamic mix.
- **Assets:** import, validation, catalogues, LODs and dependency tracking.
- **Platform:** input, storage, lifecycle, permissions and Android integration.
- **Diagnostics:** logging, crash context, profiler hooks and build metadata.

Modules communicate through typed interfaces or documented events. Avoid direct cross-module references that create circular dependencies.

## 4. Scene and data architecture

Use data-driven records for:
- Five regions.
- Six acts.
- Missions and checkpoints.
- Factions, characters, enemies and bosses.
- Dialogue and localization.
- Interactables.
- Approved gameplay abilities/systems.
- UI themes and accessibility options.
- Asset references and licence metadata.

Every content record needs a stable ID. Player-facing names and story content must come from approved canon data, never from hard-coded guesses.

## 5. State machines

Implement explicit state machines for:
- Application lifecycle.
- Main menu and navigation.
- Game session and mission flow.
- Player controller.
- Each approved gameplay action.
- Enemy AI and boss phases.
- Interaction targets.
- Dialogue/cinematic playback.
- Save/load and migration.
- Audio mix and pause/resume.

Every transition must define valid source states, target state, event, side effects, cancellation and recovery behavior.

## 6. Asset pipeline

- Use source assets with provenance and licence evidence.
- Keep editable source files separate from runtime exports.
- Normalize scale, orientation, pivot, naming, skeleton and material conventions.
- Import asynchronously where safe.
- Generate platform-appropriate texture compression and mesh LODs.
- Validate missing references, duplicate IDs, broken materials and unsupported formats in CI.
- Do not commit huge uncompressed binaries unless the repository strategy explicitly supports them; use Git LFS or a documented asset store where appropriate.
- Never put credentials or private download tokens in the repository.

## 7. Rendering and performance

- Prefer baked/static lighting for stable large environments where dynamic lighting is not essential.
- Use dynamic shadows selectively and cap shadow-casting lights.
- LOD geometry and materials by distance.
- Frustum and occlusion culling where beneficial.
- Texture atlases and material reuse where they reduce draw calls without harming art.
- Use GPU particles only where supported; provide lower-cost variants.
- Avoid full-screen post-processing stacks on the low profile.
- Use shader variants with clear fallback paths.
- Pool frequently spawned effects and transient objects.
- Stream region content in bounded chunks.
- Release scene resources on transition.
- Avoid loading all five regions simultaneously unless TDD explicitly requires it.

## 8. Input and camera

Support the input methods specified in TDD V1.0. If touch is supported:
- Separate movement, camera, primary action and secondary action zones.
- Allow button repositioning/scaling where feasible.
- Prevent UI buttons from stealing camera gestures.
- Support pause, focus loss, app suspension and resume.
- Keep camera smoothing configurable and avoid motion sickness.

## 9. Save architecture

Use a versioned schema with:
- `schema_version`
- `game_version`
- Stable player and profile identifiers
- Story and mission flags
- Region/act/checkpoint state
- Progression and unlocks
- Settings and control layout
- Integrity checksum or corruption detection
- Timestamp and migration metadata

Migration rules:
1. Never overwrite the source save before the migrated save validates.
2. Create a recoverable backup.
3. Migrate one schema version at a time.
4. If migration fails, restore the last valid save and report a readable error.
5. Test upgrades from every prior released schema.

## 10. Networking and security

Do not add online services unless approved by TDD. If online features are specified:
- Keep authoritative state server-side where cheating matters.
- Validate requests and bound payload sizes.
- Use secure transport.
- Never embed API secrets in the client.
- Handle offline, timeout, retry and duplicate-request cases.
- Avoid storing personal data not required by the game.
- Provide clear consent and privacy disclosures for analytics or accounts.

## 11. CI and reproducible builds

GitHub Actions is the required build executor. Claude may author code and workflows, but the cloud runner must perform the build.

Workflow requirements:
- Trigger on pull request, push to the production branch and manual dispatch.
- Pin engine/toolchain versions and dependencies.
- Cache only safe reproducible dependencies.
- Run formatting/static checks and automated tests.
- Validate content manifests and asset references.
- Export the target platform build.
- Verify output exists and is non-empty.
- Record version, commit SHA, workflow run URL, artifact name, file size and SHA-256.
- Upload artifacts with clear version names.
- Preserve logs and test reports.
- Fail loudly if any required export step is skipped.

If Android is a target, use a debug APK for initial install checks unless signing credentials are securely configured by the owner. Never commit keystores, passwords, tokens or signing keys.

## 12. Diagnostics

Provide:
- Startup and load timing.
- Scene/region transition timing.
- Frame-time sampling.
- Memory high-water mark.
- Asset load failures.
- Save/load errors.
- Crash logs with build ID and scene context.
- A developer-only diagnostics panel disabled in release builds.

## 13. Automated tests

Minimum test layers:
- Unit tests for state machines, progression and save migrations.
- Integration tests for mission flow, dialogue triggers and region transitions.
- Content validation tests for IDs, references and required fields.
- UI tests for navigation, pause, settings and accessibility.
- Runtime smoke test from launch through a representative playable sequence.
- Regression tests across V1, V2, V3 and V4.
- Package validation and checksum verification.

## 14. Definition of done

A commit is not a build. A successful build is not device validation. Each status must be supported by evidence. The release report must distinguish CI test results, emulator/simulator checks and physical-device checks.
