# 06. ECLIPSE PROTOCOL | PRODUCTION, QA & RELEASE PLAN

## 1. Project governance
Status vocabulary:
- CONCEPT: idea only.
- DOCUMENTED: written specification exists.
- APPROVED / LOCKED: explicitly approved by user.
- IMPLEMENTED: code or asset exists in the repository.
- BUILD SUCCEEDED: named CI build completed successfully.
- TESTED: named test actually ran and passed.
- VALIDATED: release checks passed; distinguish cloud validation from user-device validation.
- DELIVERED: exact artifact verified and linked.

Never collapse these states.

## 2. Existing approval baseline
- Concept Master, GDD V1.0, TDD V1.0 and Production Blueprint V1.0 were approved / locked in prior project work.
- Phase 04 LOT 002 architecture is approved.
- Phase 04 LOTs 003–015 are approved as specifications.
- Phase 04 LOT 001 benchmark protocol is approved, but the physical benchmark is still pending.
- Engine remains unselected.
- These approvals do not prove implementation or build success.

The complete original LOT text must be imported from the original approved source before implementation work changes any detailed mechanic. This dossier is an additive production expansion, not a replacement for the source LOTs.

## 3. Production workstreams
A. Canon and design reconciliation.  
B. Engine benchmark and technical foundation.  
C. Character modeling / rigging / animation.  
D. Environment art and world assembly.  
E. Combat, squad and enemy systems.  
F. Mission and narrative implementation.  
G. UI / UX and HUD.  
H. VFX, audio and cinematic direction.  
I. Save / progression / accessibility.  
J. Performance, QA and release.

## 4. Milestone gates
### Gate 0: Source recovery
- Retrieve original Concept Master, GDD, TDD, Production Blueprint and all LOTs.
- Reconcile names, systems, character details and exact acceptance criteria.
- Produce a conflict / missing-data register.
- No rewriting of locked decisions.

### Gate 1: Benchmark
- Execute LOT 001 physical benchmark.
- Build equivalent scenes on candidate engines.
- Run required repeats and thermal session on the target device.
- Publish measurements, logs and recommendation.
- Select engine only after evidence.

### Gate 2: Foundation
- Establish project repository structure.
- Pin engine / SDK / build dependencies.
- Create input, save, UI, asset and performance foundations.
- Configure CI checks.
- Build boot-to-hub and hub-to-mission shell.

### Gate 3: Vertical slice
- One representative zone.
- One playable operator with final-quality rig and animation set.
- Three-operator squad behavior where the LOT requires it.
- A representative weapon set.
- At least three enemy archetypes and one major mech / boss encounter if required by LOT 002.
- Combat, abilities, VFX, audio, mission objective, save / reload and HUD.
- Real Android build and device performance report.

### Gate 4: Content production
- Expand operator roster and enemy families.
- Produce zones and missions.
- Complete narrative and cinematics.
- Expand weapons, abilities, progression and codex.
- Maintain asset manifests and QA gates.

### Gate 5: Optimization and release
- Performance and memory profiling.
- Device compatibility.
- Save migration and recovery.
- Accessibility review.
- Release packaging.
- SHA-256 verification.
- Known limitations and delivery notes.

## 5. Asset production workflow
1. Canon / source verification.
2. Concept brief and silhouette sheet.
3. Front / side / back turnaround.
4. Material and color callouts.
5. High-poly sculpt / model.
6. Retopology and UV.
7. Texture / PBR.
8. Rig and skin.
9. Animation and facial setup.
10. LOD and collision.
11. Engine import and shader validation.
12. In-scene lighting review.
13. Performance profiling.
14. Provenance and approval record.

No asset is marked final without source file, preview, import test and license record.

## 6. QA plan
### Functional
- Boot / continue / new operation.
- Hub navigation.
- Operator selection and squad composition.
- Loadout and equipment.
- Mission briefing / start / objective progression / extraction.
- Combat, weapon handling, abilities and switching.
- Enemy states and boss phases.
- Rewards and progression.
- Save / load / recovery.
- Settings and accessibility.

### Animation / VFX
- State transition coverage.
- Root motion and foot placement.
- Weapon socket alignment.
- Reload event synchronization.
- Ability timing.
- VFX cleanup and pooling.
- No telegraph occlusion.
- Reduced-effects fallback.

### UI
- No dead controls.
- Correct back stack.
- Focus and touch handling.
- Screen safe areas.
- Contrast and text scale.
- Responsive behavior.
- Loading / empty / error states.

### Performance
- Fixed benchmark scene.
- Repeatable camera path.
- Frame-time capture.
- Memory high-water mark.
- Load / unload cycle.
- Thermal session.
- Quality profile fallback.
- Real device and browser environment clearly labelled.

### Release integrity
- Build log.
- Artifact path and size.
- Version.
- SHA-256.
- Dependency versions.
- Known issues.
- Installation / launch instructions.

## 7. GitHub workflow requirements
- Keep source, project docs and asset manifests in version control.
- Store large binary art assets through an appropriate LFS / external asset strategy; do not commit secrets.
- CI must run lint / type checks, unit tests and project validation.
- Android export workflow must pin the selected engine and SDK versions.
- Upload APK only after successful export and integrity checks.
- A commit is not proof of successful build.
- Do not claim a physical device test from a CI build.

## 8. Risks and controls
- Engine selection risk: block final engine-dependent implementation until LOT 001 evidence.
- Scope risk: vertical slice before full content multiplication.
- Art production risk: lock a consistent asset pipeline and naming scheme.
- Mobile performance risk: enforce budgets from the first scene.
- UI scope risk: screen inventory and reusable components.
- Lore drift risk: source precedence and decision log.
- Licensing risk: provenance for every external asset.
- AI-generated asset inconsistency: use approved character sheets, model sheets and reference control.

## 9. Decision log template
For every new decision:
- ID.
- Date.
- Decision statement.
- Reason.
- Source / discussion.
- Impacted documents / assets.
- Approval status.
- Supersedes.
- Owner.
- Verification evidence.

## 10. Definition of done
A release candidate is complete only when:
- Approved scope is implemented.
- No critical placeholder art remains.
- Required assets are present and licensed.
- Main gameplay loop is functional.
- Save / load works.
- QA suite passes.
- Android build succeeds.
- Artifact is verified and checksum recorded.
- Device validation status is stated honestly.
- Remaining limitations are documented.
