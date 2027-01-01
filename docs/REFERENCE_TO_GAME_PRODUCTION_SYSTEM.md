# BGS REFERENCE-TO-GAME PRODUCTION SYSTEM

Status: APPROVED PROCESS BASELINE (this document defines the workflow; it does not claim a game has been built).

## Mission

Turn a user-provided brief and reference pack into a coherent, original, production-oriented game. References must be inspected systematically, translated into measurable requirements, implemented, compared, and refined. Never jump straight from a moodboard to unverified code.

## 1. Intake and source classification

For every supplied image, video, document, model, audio file, or URL, create one entry in `docs/reference/REFERENCE_MANIFEST.md` (copy the template if needed).

Classify each source:
- **USER_ORIGINAL**: supplied by the user or generated specifically for the user, with rights confirmed or reasonably established.
- **USER_OWNED_ASSET**: a model, texture, sound, or document the user owns or is authorized to use.
- **LICENSED_ASSET**: third-party asset with a recorded license and permitted use.
- **PUBLIC_DOMAIN_OR_CC**: record exact source, author, license, attribution, and restrictions.
- **THIRD_PARTY_REFERENCE**: visual or gameplay inspiration only; do not extract or reuse protected expressive assets.
- **UNKNOWN_RIGHTS**: do not ship or modify into a derivative asset until rights are clarified.

Do not assume that an image being uploaded means its rights are cleared. Never remove watermarks, bypass access restrictions, or use leaked game assets.

## 2. Reference analysis

Inspect every source at full available resolution. For image boards, identify panels and assign stable IDs (REF-001, REF-002...). Do not silently ignore small panels.

For each relevant reference, record:
- Subject and role in the game
- Silhouette, proportions, pose, camera, composition, and perspective
- Materials, surface response, texture scale, lighting, shadows, palette, atmosphere
- Environment layout, landmarks, terrain, architecture, sky, weather, and scale cues
- UI hierarchy, typography category, spacing, icon meaning, feedback, and readability
- Animation states and transitions when visible
- Gameplay implications, player verbs, hazards, objectives, and interaction affordances
- What must match, what may vary, and what must be newly designed
- Confidence and unresolved ambiguity

Create a **reference-to-requirement map**. Every important feature in the brief must point to a reference ID, an approved written decision, or a clearly labelled original design choice.

## 3. Fidelity rules

### User-original references
When rights and provenance are clear, preserve the intended identity and important visual details: silhouette, composition, proportions, palette, costume design, material language, environment landmarks, and distinctive motifs. Improvements may increase realism, resolution, material quality, lighting, animation quality, readability, and technical polish. Do not silently redesign the core identity. Record every intentional change.

### Third-party commercial references
Extract high-level design principles only: genre conventions, camera behavior, pacing, readability, progression structure, broad mood, and general production techniques. Create new characters, names, silhouettes, maps, symbols, UI artwork, dialogue, music, and story expression. Never trace or recreate a commercial game's exact character, map, logo, skin, UI screen, or distinctive artwork.

### Mixed reference boards
Classify each panel independently. A single board can contain user-original concepts, licensed assets, and third-party inspiration. Never apply one rights classification to the whole board without checking.

## 4. Production breakdown

Convert the approved requirements into a dependency-aware task graph:
1. Core pillars, game loop, player verbs, win/lose conditions.
2. World, levels, missions, narrative, progression and economy.
3. Player characters, enemies, bosses, NPCs, vehicles and equipment.
4. Controls, camera, combat, movement, AI, physics and interactions.
5. UI/UX, menus, HUD, accessibility and input feedback.
6. Art direction, asset list, materials, lighting, VFX, animation and audio.
7. Save/load, networking, backend, security and privacy where required.
8. Performance budgets, platform adaptation, build and QA.

Create a vertical slice proving the core loop before scaling content. A vertical slice must use representative production-quality assets and systems, not placeholder cubes presented as final art.

## 5. Asset and implementation pipeline

For each asset, record:
- Asset ID and intended in-game use
- Source reference IDs
- Rights classification and license
- Target engine, format, dimensions, poly/texture budget where relevant
- Required LODs, collision, rig, animation, material slots and variants
- Current status: MISSING / BLOCKED / SOURCE_READY / CREATED / INTEGRATED / VERIFIED
- File path, version, and hash only when actually available

Prefer existing approved assets before creating duplicates. Use procedural generation only where it serves the art direction. Do not invent asset availability.

For 3D work, inspect mesh topology, scale, UVs, texture maps, PBR material setup, rigging, animation, collision, LODs, and mobile draw-call/memory budgets. For environments, validate navigation, landmarks, streaming, occlusion, lighting, and collision. For UI, validate safe areas, touch targets, scaling, localization, and contrast.

## 6. Automated comparison and refinement

For every major reference-driven feature:
- Capture or render a current implementation from a comparable camera and scale.
- Compare against the target reference using a written checklist.
- Record mismatch severity: BLOCKER / MAJOR / MINOR.
- Fix the highest-impact mismatch first.
- Repeat until acceptance criteria pass or a concrete blocker is documented.

Use image-difference or embedding similarity only as supporting signals. They do not prove visual correctness, rights clearance, playability, or artistic quality. Human review remains required for subjective visual acceptance.

Refinement must be bounded and purposeful:
- Work in named iterations (R1, R2, R3...).
- Each iteration must have a goal, measurable checks, and a stop condition.
- Never run an endless self-modification loop or spend resources without a defined limit.
- Once all acceptance criteria pass, stop and report optional improvements separately.

## 7. Game quality gates

- G0 INTAKE: sources inventoried, rights classified, missing inputs identified.
- G1 SPEC: GDD, TDD, UX/UI, asset plan, acceptance criteria and risks drafted.
- G2 APPROVED: user-approved decisions recorded; scope is locked for the current milestone.
- G3 VERTICAL_SLICE: core loop playable with representative quality.
- G4 CONTENT_COMPLETE: required levels, characters, systems and content integrated.
- G5 TESTED: named tests/builds run; logs and results retained.
- G6 VALIDATED: acceptance criteria checked against actual builds and target devices.
- G7 DELIVERED: installable/build artifacts, instructions, size and hashes verified.

Never claim a gate is passed without evidence. A polished screenshot is not proof of a playable game.

## 8. Required deliverables

Before implementation:
- Complete GDD and TDD
- Reference analysis and reference-to-requirement map
- Rights-aware asset manifest
- UX flow and screen inventory
- Technical architecture and dependency graph
- Performance and build plan
- Milestones, acceptance criteria and risk register

At each milestone:
- Working source changes
- Asset integration report
- Tests actually run and logs
- Visual comparison report
- Known defects and blockers
- Next milestone

At final delivery:
- Verified build artifact and exact download location
- Platform and installation instructions
- File size and SHA-256 when computed
- Test and device matrix
- Known limitations
- Final gate status

## 9. Agent conduct

- Read this protocol and the project brief before touching implementation.
- Inspect repository history and existing systems before replacing anything.
- Ask only when a missing decision blocks safe progress; otherwise make reversible assumptions and label them.
- Do not overwrite user assets, delete source files, change credentials, merge PRs, publish releases, or deploy without authorization.
- Do not claim that an agent can inspect an attachment unless it is actually accessible in its execution environment.
- If an issue attachment cannot be downloaded, state the exact missing file and request a repository path or accessible attachment URL.
- Keep the work moving through the next safe, useful task. Do not stop at a plan when implementation is possible.
