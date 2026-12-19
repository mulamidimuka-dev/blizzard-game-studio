**Status:** DOCUMENTED / PROPOSED BASELINE. No tests have been executed for this project.

## 1. Quality strategy

Quality is verified per feature and per release. A desktop editor opening successfully is not proof of Android performance. Every defect has severity, reproduction steps, build ID, device/OS, logs, expected/actual result and resolution evidence.

## 2. Test matrix

- Unit: movement/state transitions, damage, cooldowns, rewards, progression, race scoring, save serialization and music-state selection.
- Integration: mission lifecycle, inventory grant, settings persistence, world transition, audio focus and save migration.
- Functional: hub → mission → combat → result → reward → hub; hub → garage → race → result; hero loadout → combat.
- Performance: frame-time percentiles, memory, thermal throttling, battery draw, loading, streaming, shader compilation and long-session stability.
- Compatibility: target Tecno Spark 40 Android 15, then agreed low/mid/high device matrix, aspect ratios, notches, touch and audio routes.
- Accessibility: remapping, left-handed HUD, text scaling, contrast, reduced VFX, subtitles and volume sliders.
- Network (future gate): latency, packet loss, reconnect, duplicate requests, server authority, malformed payloads and result tampering.
- Security/privacy: token storage, authorization, data minimization, deletion/export, rate limits, moderation and abuse handling.
- Regression: all previously passed critical flows after changes.

## 3. Acceptance thresholds

Set numeric CPU/GPU/memory/thermal/download budgets only after profiling the first representative scene. Provisional target is sustained 30 FPS on the agreed minimum device, but it is not a measured result. Blocker crash, data loss, duplicate reward, unbounded progression exploit or unhandled account/privacy issue blocks release.

## 4. Defect severity

S0: security/privacy breach, data loss, install failure or widespread crash. S1: core loop blocked, exploit or repeatable crash. S2: major feature impaired or severe performance issue. S3: minor visual/audio/usability issue. Release requires zero open S0/S1 and an explicit disposition for S2.

## 5. Test evidence

Each test record: case ID, requirement, build/commit, device, OS, steps, expected, actual, pass/fail, logs/video, date and tester. Keep automated CI logs and artifact links. User-device checks are separate from cloud CI.

## 6. Release pipeline

1. Tag source commit and version.
2. Pin engine, templates, SDK, JDK and dependencies.
3. Run formatting, static, data/schema and asset checks.
4. Run unit/integration/headless smoke tests.
5. Export Android package.
6. Verify APK exists, non-zero size, package ID, version code/name and signature type.
7. Compute SHA-256; store build logs, run ID and artifact.
8. Install/smoke test on available Android emulator/device.
9. Deliver exact artifact with install steps and known limitations.
10. Record user-device validation separately.

## 7. Release channels

Development debug build; internal QA build; candidate build; release build. Never label debug-signed as production-signed. Signing keys remain user-owned secrets and are never committed to source.

## 8. Privacy and player safety gate

Before accounts/social: privacy notice, retention/deletion process, secure auth, report/block/mute, moderation ownership and escalation. Voice, open chat and UGC are excluded from first slice unless separately approved and moderated.

## 9. Release checklist

- [ ] Scope and build version identified.
- [ ] Required tests passed and evidence stored.
- [ ] No open S0/S1 defects.
- [ ] Performance budgets met on agreed device matrix.
- [ ] Rights/provenance checked for all shipped assets.
- [ ] Privacy/security review completed for enabled features.
- [ ] APK signature/package/version/hash verified.
- [ ] Install instructions and known issues published.
- [ ] Rollback and support route documented.