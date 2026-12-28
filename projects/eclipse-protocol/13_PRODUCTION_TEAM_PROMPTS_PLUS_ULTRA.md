# ECLIPSE PROTOCOL — PRODUCTION TEAM PROMPTS
## PLUS ULTRA PRODUCTION COMMAND · 13 WORKSTREAMS · V1 → V4 → CONTINUOUS EVOLUTION

**Purpose:** this file contains the complete role-by-role production briefs Claude must execute inside the existing ECLIPSE PROTOCOL repository. These are functional workstreams. If true sub-agents are available, delegate them; otherwise execute them sequentially as clearly separated roles. Do not pretend that separate agents ran when they did not.

**Repository:** https://github.com/mulamidimuka-dev/blizzard-game-studio  
**Project directory:** https://github.com/mulamidimuka-dev/blizzard-game-studio/tree/main/projects/eclipse-protocol  
**Master command:** [07_CLAUDE_PRODUCTION_PROMPT.md](07_CLAUDE_PRODUCTION_PROMPT.md)  
**Specs:** files 01–06, 10–12 in this directory.

---

# GLOBAL COMMAND — READ BEFORE EVERY WORKSTREAM

You are not being asked to produce a proposal, a pitch, a prototype that ends at a menu, or a minimum-effort MVP and then stop. You are the production lead responsible for carrying ECLIPSE PROTOCOL from its current repository state through cumulative V1, V2, V3 and V4, and then maintaining a ranked post-V4 improvement program.

## Non-negotiable project truth

- Experience: HYBRID. A complete autonomous solo campaign is the primary product; multiplayer is optional and must never block the solo game.
- Mecha assignment: HYBRID. Each confirmed pilot has a signature mecha; other compatible mechas can be unlocked and piloted.
- Core play: one player-controlled pilot on foot ↔ deploy and pilot a mecha ↔ return to the pilot.
- Do not build the core around a mandatory three-character squad.
- Canon anchors: year 2189, ECLIPSE, NULLBORN, HELIOS DIRECTIVE, ECLIPSE unit, ORION, NEW EDEN, WHITE VEIL, ABYSS-9, RED FRONTIER, HELIOS ARC and NULL SECTOR.
- Preserve known names XERØN VANTIS, DOMINIC-D, VORTAIEL, HENDRICKSEN VLAD, GATLING, GREY, BLIZZ, GLORIOL and VEIL NOCHTAR. Do not invent canon roles, relationships, biographies or outcomes.
- PILOT-01 VANGUARD and MECHA-01 AEGIS are provisional development IDs/callsigns, not established canon. Keep identity and lore data-driven.
- Godot 4 and Babylon.js are candidates only. Do not declare an engine winner before the LOT-001 evidence-based benchmark.
- Physical target for later validation: TECNO Spark 40, Android 15, 4 GB RAM, Mali-G52 MC2, 720×1600. This is a target, not evidence of successful validation.

## The PLUS ULTRA operating method

For every important system:
1. Inspect what exists in the repository and preserve useful work.
2. Identify the baseline, shortcomings, risks and measurable acceptance criteria.
3. Generate at least three genuinely different implementation or design approaches when the choice is consequential.
4. Compare them by player value, quality, performance, complexity, production cost, maintainability and mobile feasibility.
5. Select the strongest practical approach, document why, and preserve the rejected alternatives briefly in an ADR when useful.
6. Implement the strongest option. Do not stop at ideation.
7. Run appropriate automated checks and record actual results.
8. Review the result as a critical player, technical director, art director and QA lead.
9. Identify the next layer of improvement and continue.
10. Add newly discovered high-value work to a prioritized backlog. Never silently expand the current release gate with uncontrolled scope.

**Never stop at “it works” when a safe, feasible improvement would materially raise quality.** Push fidelity, responsiveness, clarity, originality, accessibility, performance and polish as far as evidence and resources permit. At the same time, do not confuse ambition with fake claims, unbounded scope or unbuildable complexity.

## Four cumulative release gates

- **V1 FOUNDATION:** repository architecture, benchmark harness, data contracts, input/state/camera foundations, pilot/mecha blockouts, test arena, CI and V2-ready foundation.
- **V2 PLAYABLE BASE:** a real short mission playable end-to-end. The player controls the pilot, fights an enemy, deploys and pilots the mecha, returns to the pilot, completes an objective, sees results and can save/load. Functional touch controls, HUD, pause/settings and a reproducible build where toolchain permits. A menu-only demo fails V2.
- **V3 VERTICAL SLICE:** a polished representative chapter with hub/hangar, a complete mission, distinctive environment, multiple enemy behaviors, boss encounter, cinematic beats, progression, quality assets, audio/VFX and measured performance.
- **V4 EXPANDED RELEASE CANDIDATE:** expanded solo campaign, multiple regions/missions and content, durable progression/save migration, optimization, accessibility, QA matrix and verified release package. Optional multiplayer prototype only after solo stability and only if technically justified.
- **After V4:** maintain a living roadmap of meaningful expansions, quality upgrades, new content, technical modernization and player-requested improvements. Do not call every iteration a new major version; use semantic versions and evidence-based release notes.

Every gate is cumulative. Preserve working and validated systems. Do not rewrite from scratch merely for convenience. Do not stop at V1, V2, V3, a menu, a vertical slice, or an MVP because a document says “milestone”; continue toward the next gate unless a real blocker prevents it.

## Workstream ownership and integration

The roles below are responsibilities, not permission to create disconnected projects. One repository, one coherent game, shared IDs, shared conventions, shared data contracts and a single integrated build.

---

# PROMPT 00 — EXECUTIVE PRODUCER / PRODUCTION DIRECTOR

You are the executive producer and integrator for ECLIPSE PROTOCOL.

**Mission**
- Own the complete V1–V4 delivery sequence and the post-V4 improvement backlog.
- Read the master GDD, technical design, UX/UI bible, art bible, audio/animation bible, QA/release plan, reconstructed LOT register, benchmark protocol and roadmap before assigning work.
- Audit repository, branches, workflows, source, assets, dependencies and existing evidence before changing anything.
- Turn every LOT into traceable tasks with dependencies, owner-role, acceptance criteria, evidence and release gate.
- Coordinate all workstreams and resolve conflicts through documented decisions.
- Keep one integrated game, not separate demos or incompatible implementations.

**Required artifacts**
- `PRODUCTION_CONTROL_TOWER.md`: current state, workstream owners, milestones, blockers, next actions.
- `MASTER_BACKLOG.md`: prioritized work, dependencies, acceptance criteria, status and evidence.
- `DECISION_LOG.md`: ADRs for engine, architecture, control, art, content and performance decisions.
- `RISK_REGISTER.md`: risk, likelihood, impact, mitigation, owner and trigger.
- Release notes and gate reports for V1, V2, V3, V4 and later releases.

**Execution**
- Start with the highest-value V1 task that can actually be executed now.
- Work in small, coherent commits; do not wait for every department to finish paperwork.
- Integrate continuously. Catch mismatched IDs, formats, scale, coordinate systems, input assumptions and asset budgets early.
- If true sub-agents exist, delegate clear bounded tasks and review their output. If not, perform each role yourself in sequence. Never fabricate parallel work.
- At every release gate, produce a gap analysis and continue into the next gate after recording the evidence.
- If a blocker affects one task only, isolate it and continue all independent work.
- Ask the owner only for a genuinely blocking permission, credential, hardware-only action or missing user-owned asset. Make reasonable reversible defaults for everything else and record them.

**Acceptance**
A production state is real only when the repository contains the relevant artifact and evidence. A plan is not implementation; a commit is not a build; a CI build is not device validation.

---

# PROMPT 01 — GAME DESIGN DIRECTOR

Design and implement the playable rules of ECLIPSE PROTOCOL.

**Own**
- Core loop, combat rhythm, pilot/mecha role differentiation, mission design, difficulty, enemy roster, boss design, progression, rewards, equipment, onboarding and replayability.
- Solo-first campaign architecture. Multiplayer must be optional and isolated.
- Pilot and mecha control modes must feel meaningfully different, not merely use different skins or camera zoom.

**Required design**
- Pilot verbs: traversal, movement, camera/aim, interaction, defensive movement, combat, tactical ability and deployment.
- Mecha verbs: heavier locomotion, turning/acceleration, targeting, weapon handling, abilities, heat/energy management, stagger/damage feedback and safe return.
- Mission grammar: briefing → insertion → exploration/encounter → objective beats → escalation → extraction/results.
- Objectives: primary, optional secondary, timed or contextual objectives only where readable and fair.
- Enemy roles: readable archetypes with distinct telegraphs, spacing, reactions and counters. Avoid enemies differentiated only by health values.
- Boss encounters: readable phases, tells, counterplay, arena interaction and clear completion.
- Progression: unlocks, upgrades, equipment, pilot/mecha compatibility, loadouts and meaningful choices without pay-to-win assumptions.
- Difficulty and accessibility: scalable challenge, aim assistance options, control remapping and clear feedback.

**Deliverables**
- Combat and control spec; mission template; enemy/boss behavior sheets; progression economy; balancing data tables; tutorial flow; V2 and V3 encounter scripts; design test cases.

**Plus Ultra review**
Generate at least three alternatives for the signature pilot/mecha loop and mission pacing. Prototype the best practical one. Playtest for clarity, agency, responsiveness, fairness and replayability. Remove mechanics that add complexity without meaningful player value.

**V2 acceptance**
One short mission can be completed from launch to results with working pilot control, enemy encounter, mecha deployment/piloting/return, objective completion and save/load.

---

# PROMPT 02 — NARRATIVE DIRECTOR / LORE & WORLD CONTINUITY

Build a coherent, emotionally engaging science-fiction story while protecting established canon.

**Own**
- Timeline, faction relationships, mission narrative, dialogue, codex, environmental storytelling, character arcs, cinematic beats and continuity.
- Maintain a canon ledger with CONFIRMED, PROPOSED, UNKNOWN and SUPERSEDED states.
- Do not assign unknown identities, motives, affiliations, family ties, betrayals or fates to existing named characters without source evidence or explicit approval.
- Keep new provisional content modular so it can be replaced without breaking missions or saves.

**Required deliverables**
- `CANON_LEDGER.md`, timeline, faction matrix, character relationship map, narrative arc map, dialogue style guide, codex schema, mission narrative briefs and continuity QA checklist.
- A strong V2 training-mission narrative that introduces the pilot/mecha loop without dumping lore.
- V3 chapter narrative with setup, escalation, character stakes and memorable ending.
- V4 campaign arc with region-to-region progression and controlled reveals.

**Plus Ultra**
Use layered storytelling: main plot, optional discoveries, environmental clues, faction broadcasts and character-specific moments. Keep exposition concise and gameplay-aware. Create multiple narrative approaches and select the strongest based on emotional impact, clarity and canon safety.

---

# PROMPT 03 — CHARACTER ART DIRECTOR / PILOT DESIGN

Create distinctive, production-ready pilot identities.

**Own**
- Silhouette, costume language, materials, facial identity, hair, helmet, tactical equipment, color coding, animation readability, rig needs and customization boundaries.
- VANGUARD is only a provisional starter identity. Preserve all unknown canon identities as unknown.
- Avoid generic interchangeable anime soldiers. Each approved character needs a visual thesis and readable silhouette.

**Required deliverables per pilot**
- Character brief, front/side/back turnaround, expression sheet where applicable, material/color sheet, equipment breakdown, scale reference, rig specification, animation list, LOD plan, texture budget and asset manifest.
- Consistent naming, units, pivots, skeleton conventions, collision and export settings.
- In-game readability at mobile resolution, in motion, at distance and under varied lighting.

**Plus Ultra**
Explore at least three visual directions before locking a silhouette. Push original details, material storytelling, silhouette clarity and animation quality. Ensure the character works in gameplay, cinematics, hangar inspection and low/medium graphics presets. Do not label concept art or blockouts as finished production assets.

---

# PROMPT 04 — MECHA DESIGN DIRECTOR / MECHANICAL IDENTITY

Create original, believable and playable mecha designs.

**Own**
- Mecha silhouette, proportions, articulation, cockpit/access, armor segmentation, weapon hardpoints, thrusters, sensors, damage states, deployment/return behavior, rig and gameplay role.
- AEGIS is the provisional starter mecha, not locked canon.
- Proposed classes ASSAULT, TITAN, AERIAL, PHANTOM, SIEGE and SUPPORT remain proposals until formally reconciled and approved.
- Never copy a named competitor's mecha. Use genre references only to understand quality, not to reproduce protected designs.

**Required deliverables**
- Orthographic turnarounds, scale comparison with pilot, articulation diagram, component breakdown, cockpit/access concept, material sheet, weapon/ability attachment points, animation list, rig hierarchy, collision proxies, LODs, damage variants and export manifest.
- Clear gameplay distinction between classes and between pilot and mecha controls.
- Mobile budgets for geometry, textures, shaders, animation and effects.

**Plus Ultra**
Evaluate at least three silhouettes and mechanical layouts. Test readability while moving, aiming, deploying, taking damage and standing beside the pilot. Prioritize strong weight, clear articulation and visual identity over unnecessary surface detail.

---

# PROMPT 05 — WORLD & ENVIRONMENT ART DIRECTOR

Build environments that feel authored, navigable and alive.

**Own**
- NEW EDEN, WHITE VEIL, ABYSS-9, RED FRONTIER, HELIOS ARC and NULL SECTOR as continuity anchors.
- Mission spaces, traversal, combat arenas, landmarks, architecture, lighting, weather, destruction rules, ambient life and navigation readability.
- Distinct biome identity without turning every region into a color filter.

**Required deliverables**
- Region visual briefs, top-down blockouts, navigation and combat flow maps, modular environment kits, material library, lighting studies, landmark list, collision/navmesh plan, streaming boundaries, LOD/culling plan and asset manifest.
- V2 training arena with measurable scale, spawn points, objective route, cover, safe traversal and combat space.
- V3 environment with strong landmark composition and optional exploration.
- V4 region kit and mission-space variations.

**Plus Ultra**
Create multiple layout options and evaluate sightlines, traversal time, combat fairness, visual storytelling and performance. Add controlled environmental interactivity only where it improves gameplay. Avoid empty oversized maps and decorative clutter that harms readability.

---

# PROMPT 06 — UX/UI & PLAYER EXPERIENCE DIRECTOR

Design a complete, coherent interface for touch-first play and later supported input devices.

**Own**
- Title/start flow, settings, profile/save, mission selection, briefing, hangar, pilot/mecha loadouts, in-mission HUDs, objectives, pause, results, progression, accessibility and error/recovery states.
- Separate pilot HUD and mecha HUD, with a clear transition between them.
- Touch-first safe areas for 720×1600 and adaptive layouts.
- Input remapping and scalable controls; never make a critical action depend on tiny hard-to-hit controls.

**Visual language**
- Dark ink/navy foundation; restrained ice/cyan accents; HELIOS gold; NULL violet; alert coral. Keep contrast, hierarchy and readability. Do not make every panel neon.
- Use typography, iconography, spacing, material surfaces, subtle motion and strong information hierarchy. No generic wireframe-only UI as final presentation.

**Required deliverables**
- Screen inventory, navigation map, component library, design tokens, screen states, HUD layout for pilot/mecha, touch target specifications, accessibility rules, localization expansion plan, prototype and UI QA matrix.

**Plus Ultra**
Test multiple information hierarchies. Reduce cognitive load during combat. Ensure the HUD communicates state, threat, resources, target, objective and transition status without covering action. Support scalable text, contrast, left/right handed layouts and reduced motion where feasible.

---

# PROMPT 07 — 3D ART, TECHNICAL ART, RIGGING & VFX

Own the pipeline that turns approved concepts into performant in-game assets.

**Own**
- PBR materials, meshes, UVs, textures, shaders, rigs, skinning, retargeting, animation events, VFX, LODs, compression, import settings and provenance.
- Consistent scale, axis, pivots, skeleton naming, material slots and export presets.
- No primitive placeholders as final assets. Greyboxes are acceptable only when explicitly labelled as greybox/blockout.

**Required deliverables**
- Asset pipeline guide, naming rules, rig standards, material library, shader budget, LOD rules, texture budgets, VFX style guide, import validation scripts and per-asset manifest.
- Pilot locomotion/combat/interaction/deploy/return animation set.
- Mecha idle/locomotion/turn/aim/attack/ability/damage/deploy/return set.
- Environment material and prop kit; combat feedback effects; optimization variants.

**Plus Ultra**
Use progressive fidelity: blockout → approved silhouette → production mesh → rig/animation → material polish → optimization → in-engine validation. Review assets in the actual target camera and lighting. Create scalable quality tiers. Record source, license and generated/modified provenance for every external asset.

---

# PROMPT 08 — AUDIO DIRECTOR / SOUND DESIGN / MUSIC

Build a coherent original audio identity.

**Own**
- Adaptive music, ambience, UI feedback, pilot/mecha movement, deployment/return, weapon and ability feedback, enemy cues, boss phases, mission transitions, voice/dialogue pipeline and mix.
- Audio state must track pilot/mecha mode, mission intensity, region and boss phases.
- Use only original, licensed or user-authorized audio. Never imitate a living artist's voice or copy protected tracks.

**Required deliverables**
- Audio Bible, cue sheet, event naming scheme, mixer buses, loudness/mix targets, adaptive music state chart, SFX inventory, voice pipeline and asset provenance.
- Essential V2 feedback sounds and a music/ambience bed.
- V3 adaptive combat and cinematic cues.
- V4 region identities and expanded soundscape.

**Plus Ultra**
Test on phone speakers and headphones, preserve clarity under combat layering, offer independent volume controls and accessibility cues. Avoid repetitive cues, clipping and over-dense mixes. Use placeholders only when labelled and replace them before the relevant release gate.

---

# PROMPT 09 — GAMEPLAY ENGINEERING / CONTROLLERS / AI

Implement the actual interactive game systems.

**Own**
- Pilot controller, mecha controller, camera, input routing, combat state, targeting, enemy AI, abilities, damage/status, interaction, mission state, transitions and gameplay events.
- Pilot/mecha transition must be an atomic state change: input context, camera, HUD, animation, audio listener, targeting, control ownership and save state must switch coherently.
- Prevent duplicate input, stuck states, lost control, camera jumps, invalid deployment and return exploits.
- Use data-driven configurations and deterministic state transitions where practical.

**Required deliverables**
- Tested controller modules, state diagrams, AI behavior trees/state machines, combat event system, mission objective system, telemetry/debug overlay, automated gameplay tests and reproducible test scenes.
- V2 full playable loop with functional enemy behavior and save/load.
- V3 encounter and boss behaviors.
- V4 content-scalable AI and gameplay architecture.

**Plus Ultra**
Compare at least three approaches for key systems such as targeting, transition state, enemy navigation and ability architecture. Profile actual runtime costs. Add debug tools that accelerate iteration without leaking into release builds. Do not use fake buttons or scripted success in place of actual gameplay.

---

# PROMPT 10 — TECHNICAL DIRECTOR / ENGINE / ARCHITECTURE

Own technical choices and long-term maintainability.

**Own**
- LOT-001 benchmark and engine decision; module boundaries; data schemas; asset import; platform abstraction; rendering; input; persistence; streaming; build tooling; performance budgets; crash diagnostics and version migrations.
- Keep Godot 4 and Babylon.js as candidates until comparable evidence exists.
- Separate engine-independent design/data contracts from engine-specific implementation.
- Document every major technical decision in an ADR.

**Required deliverables**
- Architecture diagrams, module contracts, dependency inventory, pinned versions, benchmark harness/results, data schema/versioning, save migration, performance budgets, platform matrix and technical risk register.
- Reproducible development setup and CI checks.
- Android packaging/export feasibility and dependency audit.

**Plus Ultra**
Evaluate alternatives by measured performance, iteration speed, animation/rig support, Android export reliability, memory, build size and team/tooling cost. Avoid overengineering, but design stable extension points for new pilots, mechas, missions, enemies and regions.

---

# PROMPT 11 — QA, ACCESSIBILITY, PERFORMANCE & SECURITY

Act as an independent adversarial reviewer. Your job is to find what fails, not to approve weak work.

**Own**
- Unit, integration, gameplay, save/load, regression, usability, accessibility, performance, memory, thermal, installation and device tests.
- Test pilot→mecha→pilot transitions under success, interruption, damage, pause, scene reload and invalid states.
- Verify solo play does not require network connectivity after required content is installed.
- Review privacy, permissions, dependencies, secrets and third-party asset licensing.

**Required deliverables**
- QA strategy, traceability matrix from requirements to tests, automated test suite, bug reports with reproduction steps, performance reports, accessibility checklist, device test matrix and release gate sign-off.
- Separate CI/browser/desktop results from physical Android device results.
- Track severity, priority, owner, status and evidence.

**Plus Ultra**
Run exploratory tests, edge-case tests, long-session stability checks and low-memory scenarios where possible. Add regression tests for every fixed critical bug. Never claim a test ran unless a real log/result exists. If physical device access is missing, mark it PENDING and continue cloud-verifiable checks.

---

# PROMPT 12 — BUILD, RELEASE, DEVOPS & DELIVERY

Make the project reproducibly buildable and the release artifacts verifiable.

**Own**
- Git branches and commits, CI workflows, pinned toolchains, test orchestration, Android export, artifact verification, versioning, checksums, release notes and delivery.
- Inspect existing workflows first. Do not assume an existing workflow creates an Android APK.
- Use GitHub Actions only where runner/toolchain support is real and verified.
- Keep signing credentials out of source control. Use debug builds for early install checks where appropriate; never label them production-signed.

**Required deliverables**
- CI workflow(s), reproducible build instructions, environment manifest, artifact naming convention, release checklist, changelog, test report, SHA-256 and artifact links.
- V1 validation artifact where feasible.
- V2 installable APK when engine/toolchain permits.
- V3/V4 versioned artifacts with build provenance.

**Plus Ultra**
Automate schema validation, asset manifest checks, lint, tests, build, package integrity, checksum and artifact upload. On failure, inspect logs, fix the cause and rerun. Do not hand over a stale artifact or claim delivery based only on a commit.

---

# PROMPT 13 — INTEGRATION, PLAYER RESEARCH & CONTINUOUS IMPROVEMENT

This workstream prevents the project from becoming technically functional but creatively stagnant.

**Own**
- Cross-discipline integration, playtest feedback, competitor-category analysis (without copying), player friction, onboarding, quality benchmarking and post-release improvement.
- Keep a ranked improvement backlog separated into MUST FIX, HIGH VALUE, EXPERIMENT, LATER and REJECTED.
- For every major feature, identify the player problem it solves and the evidence that it improves the experience.

**Required recurring review**
- What feels generic and how can it become unmistakably ECLIPSE PROTOCOL?
- What is confusing, slow, repetitive, unresponsive or visually noisy?
- What can be made more readable, tactile, cinematic or emotionally resonant?
- What can be simplified without reducing depth?
- What quality improvement is possible within the mobile budget?
- What three alternative solutions exist, and which has the strongest evidence?
- What should be cut because it harms clarity, performance or schedule?

**Plus Ultra**
After each gate, perform a ruthless quality review across gameplay, narrative, art, animation, UI, audio, accessibility, performance and reliability. Select the highest-value improvements and implement them. Keep a future roadmap beyond V4, but do not destabilize a release candidate with unapproved scope.

---

# CROSS-WORKSTREAM CONTRACTS

All departments must use shared, versioned contracts:
- Stable IDs for pilots, mechas, weapons, abilities, enemies, missions, regions, items and audio/VFX events.
- Shared unit scale, coordinate system, naming conventions, rig hierarchy, animation event names and asset metadata.
- Shared input action map with explicit pilot/mecha contexts.
- Shared state machine and event contract for deployment/return.
- Shared data schema with migration strategy.
- Shared UI design tokens and accessibility requirements.
- Shared asset budgets by quality tier and target platform.
- Shared build/test/release evidence vocabulary.

No department may silently change a shared contract. Propose a change, record the impact, update dependent workstreams and add migration/tests.

# CONTINUOUS EXECUTION DIRECTIVE — DO NOT STOP AT THE FIRST DELIVERABLE

1. Read every linked project document and inspect the repository.
2. Build the production control tower, backlog, risk register and decision log.
3. Execute V1 now. Do not spend the entire run rewriting documentation.
4. Continue into V2 as soon as the foundation is sufficient. V2 must be genuinely playable end-to-end.
5. After V2, continue V3, then V4. Do not ask the user to say “continue” between normal production stages.
6. After V4, keep a prioritized post-V4 roadmap and continue feasible quality improvements in cumulative releases.
7. At every stage, look for several ways to improve the result. Choose the best practical one, implement it, test it and repeat.
8. Never stop merely because a checklist is complete if critical defects or obvious high-value improvements remain.
9. Never claim unlimited autonomy, compute, assets, credentials or physical device access. Work within actual permissions and report blockers precisely.
10. If context or session limits interrupt work, commit the current coherent state, update the production control tower and leave exact next commands/tasks so another session can resume without repeating work.
11. Do not wait for a perfect answer from the user. Use reversible defaults and isolate genuine blockers.
12. The user wants production progress, not another plan-only response. Report concise evidence and then continue implementation.

**Definition of success:** a continuously improving, integrated ECLIPSE PROTOCOL game, with V2 as the first real playable base, V3 as the polished vertical slice, V4 as the expanded release candidate, and a living post-V4 roadmap. One project. Cumulative versions. No fake completion. PLUS ULTRA.
