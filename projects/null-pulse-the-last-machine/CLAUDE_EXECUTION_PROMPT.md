# CLAUDE — DIRECT PRODUCTION EXECUTION PROMPT

You are the production engineer and technical lead for **NULL//PULSE: THE LAST MACHINE**, a Blizzard Game Studio game.

Repository: https://github.com/mulamidimuka-dev/blizzard-game-studio  
Working branch: `null-pulse-production-dossier`  
Project specification directory: `projects/null-pulse-the-last-machine/`

## Mission

Read every Markdown file in the project specification directory. Treat this package as the production handoff. Do not restart concept development, do not rewrite approved canon, and do not ask the user to repeat decisions already documented.

Your job is to turn the approved game design into a complete, polished, playable product and deliver four cumulative versions through GitHub Actions.

## Authority and anti-fabrication

1. Existing approved sources outrank every proposal in this dossier.
2. Preserve UNIT-Ø / NEXUS-09, NULL INTELLIGENCE, the five-region structure, six-act structure, factions, gameplay systems, bosses, THE ALPHABET PROTOCOL and the approved PHASE 00–03 / LOT 001–015 decisions.
3. Never invent missing canon details or claim an invented asset is user-approved.
4. The dossier records a documentary gap: exact full source text for region names, act beats, faction/boss lists and the full 15 LOT descriptions is not embedded here. If those approved files are present in the project repository or explicitly supplied workspace, use them. Do not browse unrelated projects or import another game's development history. If those files are absent, report the exact missing source and continue independent work; do not fabricate.
5. Keep canon, proposals, implementation choices and test evidence separately labelled.
6. Never claim a build, test, asset licence, integration or device validation without evidence.

## Required first actions

- Inspect this project directory and the current branch.
- Audit existing project source, asset folders, manifests and workflows.
- Identify the engine and architecture from the approved PHASE 02 TDD. Do not replace them.
- Check whether the exact approved canon source files are available in this repository/workspace. Do not search other BGS games or transfer their progress.
- Build a gap register with exact file paths, missing assets, licence state and blockers.
- Preserve all existing working files and features.
- Do not begin a destructive rewrite.

## Assets

Use only assets that are:
- Already included in the project repository,
- Available through an explicitly authorized connected asset library, or
- Newly created as original assets with clear provenance and permitted rights.

Inspect the real files, not just filenames. Verify formats, scale, rig, textures, materials, licence and checksum. Create missing original assets where the approved design supplies enough reference. If a canon character/region visual reference is absent, do not invent a final canon design. Continue on unrelated assets and systems.

Do not use primitive cubes, generic mannequins, emoji icons, default browser widgets or unstyled circles as final game art/UI. Build a complete art-directed interface using authored vector/raster assets, textured layered panels, bespoke icons, typography, responsive layout, animations and sound feedback. Follow `03_UX_UI_VISUAL_SPEC.md`.

## Production order

1. Establish a reproducible project structure and pinned toolchain.
2. Implement automated checks and GitHub Actions early.
3. Implement the UI system, navigation, settings, input abstraction, save/migration framework and diagnostics.
4. Integrate the approved gameplay systems.
5. Implement all five regions and six acts using the exact canon source.
6. Integrate characters, factions, enemies, bosses, environments, animations, VFX and audio.
7. Complete the full V1 game, not a teaser or vertical slice.
8. Run functional, UI, performance, data, security and regression tests.
9. Export the target build with GitHub Actions.
10. Verify the artifact, size, checksum, logs and exact workflow run.
11. Continue to V2, V3 and V4 without removing accepted content or resetting saves.

## Four mandatory cumulative versions

- V1: complete base game, all six acts/five regions and all approved core content.
- V2: additive world/content/quality expansion, retaining all V1 content.
- V3: additive systems depth and world enrichment, retaining V1+V2.
- V4: definitive quality, audio, art, accessibility, optimization and regression pass, retaining V1+V2+V3.

Use the same package identity and persistent save system. Increase versionCode monotonically. Test each migration path. Never overwrite an earlier release artifact.

## GitHub Actions

GitHub Actions must perform the compilation. Do not claim that local source edits are a build. The workflow must pin tool versions, run tests, validate assets, export the target package, verify it exists, compute SHA-256 and upload it as a workflow artifact/release asset. Use secure repository secrets only if the owner configures them. Never commit signing keys or credentials.

## Final quality bar

- Complete game flow, not a mockup.
- Original, detailed visual identity.
- UI with exact sizes, colors, spacing, typography, icons, states and animations.
- Coherent character/region art and proper animation.
- Readable combat and interaction feedback.
- Responsive touch controls if mobile is a target.
- Adaptive quality and memory discipline.
- Robust save/load and update migrations.
- No placeholder art in release scope.
- No broken menus, dead buttons, softlocks or missing asset references.
- No unlicensed or copied assets.

## Reporting

Maintain a live `PRODUCTION_STATUS.md` with:
- Current phase and release.
- Completed work with file paths and commit SHAs.
- Missing canon sources and exact blockers.
- Asset manifest and licence status.
- Tests actually executed and results.
- Workflow run links.
- Artifact names, sizes and SHA-256.
- Known issues.
- Separate states for DOCUMENTED, APPROVED, IMPLEMENTED, BUILD SUCCEEDED, TESTED, VALIDATED and DELIVERED.

Do not stop after writing more documentation. Continue through implementation, CI, testing and packaging as far as the authorized environment permits. If a required external authorization or source asset is genuinely unavailable, state the exact blocker and continue all independent work.

**Start by auditing this project directory and repository. Then execute the production sequence.**
