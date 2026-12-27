# 05 — Production, QA, Build and Four Cumulative Releases

## 1. Production rule

The four versions are four cumulative deliveries of the same game. V2, V3 and V4 are additive updates. They do not replace the game with a separate experience, remove accepted content or invalidate previous saves.

## 2. Release identity

- One permanent application/package identity across all four versions.
- Monotonically increasing versionCode/build number.
- Semantic version labels: 1.0.0, 1.1.0, 1.2.0, 1.3.0 (or equivalent approved scheme).
- Same save location and profile identity.
- Versioned data migrations.
- Release notes and manifest for every release.
- Each later release must contain the complete accepted feature set of all earlier releases.

## 3. Version scope

### V1 — Complete core game

V1 is not a teaser, vertical slice or incomplete prototype. It must deliver the complete base game scope defined by the approved GDD:
- All six approved acts in their approved order.
- All five approved regions.
- All approved core gameplay systems.
- All approved factions, characters, enemies and bosses required for the base game.
- Full title/menu/navigation/mission/HUD/pause/settings/results flows.
- Complete save/load and recovery.
- Final-quality V1 art, animation, VFX and audio.
- Tutorial/onboarding for approved mechanics.
- Accessibility and localization-ready UI.
- Complete ending/credits flow as defined by canon.
- Reproducible build and verified package.

### V2 — Quality and content expansion

Add only compatible content and improvements:
- Additional region details and environmental storytelling.
- Additional optional missions/encounters if approved by the canon and GDD.
- Expanded archive/codex entries.
- Expanded accessibility and control customization.
- Additional character/animation polish.
- Better optimization and load-time improvements.
- Additional audio layers and UI polish.
All V1 content and saves remain intact.

### V3 — Systems depth and world enrichment

Add:
- Deeper optional challenge paths where compatible.
- Additional approved enemy/boss variants or encounter modifiers.
- More environmental interactions.
- Expanded replay/mission statistics.
- Additional cinematic polish and transitions.
- Improved AI readability and behavior.
- Further performance and stability improvements.
All V1 and V2 content remains intact.

### V4 — Definitive edition

Add:
- Final art, lighting, animation and VFX pass.
- Final audio mix and localization pass.
- Complete QA and regression sweep.
- Accessibility and device compatibility polish.
- Performance tuning and memory stability.
- Credits, documentation and release metadata.
- Final content consistency and save-migration verification.
V4 includes every accepted V1, V2 and V3 feature.

These are release themes, not permission to invent new canon. Exact new narrative content must be sourced from approved project material or explicitly labeled additive and non-canon until approved.

## 4. Cumulative integrity rules

- Never delete an accepted feature to make a later release easier.
- Never reset save data between updates.
- Never change a stable content ID after release.
- Never reuse a versionCode.
- Never ship a migration without a test from every prior schema.
- Maintain a release manifest listing all included features.
- Keep a regression suite for every earlier release.
- If a feature must be replaced technically, preserve its player-visible behavior and save compatibility; document the migration.
- If a regression is found, block release until fixed or explicitly documented as a known noncritical limitation.

## 5. Milestones and gates

**Gate A — Source and canon audit**
- Confirm the exact approved canon files and engine decisions.
- Build a list of source files and hashes.
- Inventory all existing assets and licences.
- Reconcile this dossier against the approved 15 LOTs.
- No canon changes.

**Gate B — Production foundation**
- Repository structure.
- Toolchain pins.
- Asset manifest.
- Scene and data architecture.
- Input and UI framework.
- Save schema and migration harness.
- CI smoke checks.

**Gate C — Vertical integration**
- One representative playable path using actual approved assets.
- HUD and interaction.
- Audio.
- Save/load.
- Profiling on representative target.
- This is an internal integration gate, not a public release.

**Gate D — V1 content completion**
- All V1 acts, regions, systems, characters, encounters and end flow.
- Final-quality assets for V1 scope.
- Full regression and packaging.

**Gate E — V2**
- Additive content and polish.
- V1 regression and save migration.

**Gate F — V3**
- Additive systems/world depth.
- V1+V2 regression and save migration.

**Gate G — V4**
- Definitive content and polish.
- Full regression from clean install and upgrade paths.
- Release candidate and final verification.

## 6. QA matrix

### Functional
- Cold launch and first run.
- Continue/new game.
- All menu paths.
- Every act and region transition.
- Mission start, completion and failure.
- Boss encounters and phase transitions.
- All approved interactions.
- Pause/resume.
- Save/load and autosave.
- App background/foreground.
- Settings persistence.
- Credits and ending.

### UI
- 360×800 logical reference.
- 320 dp narrow width.
- 412 dp wide phone.
- Portrait and landscape where supported.
- System safe areas and cutouts.
- Text scaling.
- Long translated strings.
- Touch target size.
- Reduced motion.
- High contrast and color assistance.
- Focus navigation.

### Performance
- Cold start.
- Scene transition.
- Representative combat.
- Boss encounter.
- Dense VFX scene.
- Memory high-water mark.
- Frame-time spikes.
- Thermal throttling.
- Background/resume behavior.

### Data
- New save.
- Existing save.
- Interrupted write.
- Corrupt save recovery.
- V1→V2 migration.
- V2→V3 migration.
- V3→V4 migration.
- Repeated upgrade and rollback strategy.

### Security and privacy
- No secrets in client/repository.
- No unexpected network calls.
- No unnecessary personal data.
- Validate external input if online features exist.
- Privacy disclosures match actual behavior.

## 7. Release artifact requirements

For each release, record:
- Version and versionCode.
- Commit SHA.
- Workflow run URL and ID.
- Engine/toolchain version.
- Build target and configuration.
- Test report.
- Artifact filename and type.
- Artifact size.
- SHA-256 checksum.
- Signing status.
- Known issues.
- Cloud validation status.
- Physical-device validation status.

A debug APK must be labelled debug. A CI success must be backed by an actual successful run and non-empty artifact. Do not claim physical device validation until the user has tested it.

## 8. GitHub Actions requirements

- Build on push and manual dispatch.
- Pin engine/toolchain and dependencies.
- Run automated tests.
- Validate assets and content manifests.
- Export target build.
- Verify package existence and size.
- Compute SHA-256.
- Upload artifact.
- Keep logs and test reports.
- Fail on missing export, failed tests or invalid package.
- Never expose signing secrets in logs.

## 9. Delivery report format

Each release report must contain:

`VERSION`  
`COMMIT`  
`WORKFLOW RUN`  
`BUILD STATUS`  
`TESTS EXECUTED`  
`ARTIFACT LINK`  
`FILE SIZE`  
`SHA-256`  
`SIGNING STATUS`  
`KNOWN LIMITATIONS`  
`DEVICE VALIDATION STATUS`

## 10. Final acceptance

V4 is complete only when:
- It contains the full accepted content of V1–V3.
- All required migrations pass.
- The final build succeeds.
- The exact release artifact is verified.
- QA evidence is published.
- No critical or blocker issue remains.
- The user receives a direct artifact link and concise installation instructions.
