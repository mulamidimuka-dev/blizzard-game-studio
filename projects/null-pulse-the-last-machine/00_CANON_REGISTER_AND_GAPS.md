# 00 — Canon Register, Authority and Gap Register

## 1. Purpose

This file prevents production drift. It separates the user's approved material from additions proposed to make the game buildable and complete. It is not permission to rewrite the story or silently change locked design decisions.

## 2. Approved canon register

The following are known to be part of the approved project foundation:

| Element | Known status | Handling rule |
|---|---|---|
| NULL//PULSE: THE LAST MACHINE | Project title | Preserve exact spelling and punctuation |
| UNIT-Ø / NEXUS-09 | Central character/identity reference | Preserve both labels and their approved relationship |
| NULL INTELLIGENCE | Major world/system entity | Preserve name and approved role |
| Five regions | Core world structure | Preserve the count; do not invent region names |
| Six acts | Core narrative structure | Preserve the count and order |
| Factions | Existing canon | Preserve official names, goals, relations and insignia |
| Bosses | Existing canon | Preserve official names, mechanics, order and story function |
| Gameplay systems | Existing canon | Preserve approved rules and dependencies |
| THE ALPHABET PROTOCOL | Canon Expansion 01 | Treat as immutable canon source |
| PHASE 00 Concept Master | Approved | Source of truth |
| PHASE 01 GDD V1.0 | Approved / locked | Source of truth |
| PHASE 02 TDD V1.0 | Approved / locked | Source of truth |
| PHASE 03 Production Blueprint V1.0, LOTs 001–015 | Approved / locked | Source of truth |

## 3. Source hierarchy

When two statements conflict, use this order:

1. The latest explicit user decision for NULL//PULSE.
2. PHASE 00 Concept Master and Canon Expansion 01.
3. PHASE 01 GDD V1.0.
4. PHASE 02 TDD V1.0.
5. PHASE 03 Production Blueprint V1.0 and its 15 LOTs.
6. This production dossier's additive proposals.
7. Claude's implementation choices.

A lower source cannot overwrite a higher source. If a conflict remains unresolved, preserve both statements in a conflict log and implement neither conflicting branch until resolved.

## 4. Missing information register

The following details are known to exist in the approved source package but are not fully reproduced in this Git handoff. This is a documentary gap, not permission to invent:

- Exact names, maps, biomes, traversal rules and landmarks of all five regions.
- Exact six-act titles, sequence, mission list, plot beats, endings and cinematic transitions.
- Full character biographies, appearance sheets, dialogue, voice direction and relationships.
- Official faction names, insignia, hierarchy, alliances, conflicts and territory.
- Full boss roster, order, phases, attacks, arena mechanics and narrative outcomes.
- The exact combat/traversal/progression rules specified in GDD V1.0.
- The exact engine, renderer, networking model, architecture and dependency decisions in TDD V1.0.
- The full contents of LOTs 001–015, including acceptance criteria and locked constraints.
- Any existing approved logo, UI reference sheets, character models, environment packs, music masters and sound assets.

**Mandatory handling:** do not replace these with generated lore. Claude must treat the approved source files already supplied or explicitly linked in the active project context as authoritative. If those source files are absent from the repository and inaccessible in Claude's connected workspace, Claude must stop only the affected canon-dependent task, report the exact missing source by name, and continue independent implementation such as project scaffolding, UI framework, build automation, asset manifest tooling and test harness. It must not pretend that the complete canon is present.

## 5. Additive proposal register

The recommendations in this dossier are production proposals, not historical facts about the approved concept:

- A complete, skinnable UI component library.
- A detailed accessibility and input-remapping layer.
- A robust save system with versioned migrations.
- A tutorial and onboarding sequence that teaches existing approved mechanics.
- A codex / archive / mission recap interface, if compatible with the approved narrative.
- A diegetic mission preparation and results flow.
- Performance profiles, device diagnostics and crash recovery.
- Four cumulative release gates and a regression matrix.
- Asset provenance, licence and integrity manifests.
- Cinematic, audio-mix and localization pipelines.

Claude may implement these as additive systems where they do not alter approved canon or conflict with GDD/TDD/LOT requirements.

## 6. Change control

Every change must be tagged:

- `CANON-LOCKED`: explicitly approved existing source.
- `PROPOSED-ADDITIVE`: new compatible recommendation.
- `IMPLEMENTATION-CHOICE`: technical choice made by the implementer.
- `BLOCKED-SOURCE-MISSING`: cannot be safely finalized without missing authoritative content.
- `REJECTED`: explicitly rejected by the user or a higher source.

No implementation choice may be relabelled as user-approved canon without explicit approval.

## 7. Anti-fabrication requirements

Never invent or claim:
- A character, faction, region, boss, ending or event as existing canon.
- An asset, licence, source file, integration, test, build or device validation that does not exist.
- A completed feature because it appears in a specification.
- An online service, multiplayer backend or cross-save system that has not been implemented and tested.

## 8. Production can proceed despite gaps

The missing narrative source text must not block independent work. Claude can implement the UI shell, navigation, settings, input abstraction, save framework, asset validation scripts, scene-loading framework, profiling, build pipeline and placeholder-free environment/character import pipeline while leaving canon-specific content slots data-driven and explicitly marked.
