# NULL//PULSE: THE LAST MACHINE
## Production Dossier · Claude Handoff · V1.0

**Studio:** Blizzard Game Studio  
**Project status:** Existing canon and design foundations are approved; this dossier adds production detail and clearly labels new proposals.  
**Branch:** `null-pulse-production-dossier`  
**Project folder:** `projects/null-pulse-the-last-machine/`

> **Important truth boundary:** This folder is a production handoff package, not proof of implementation, compilation, testing, or validation. No game source code, asset integration, APK, or successful build is claimed here.

## Start here

1. [00 — Canon, authority and gap register](00_CANON_REGISTER_AND_GAPS.md)
2. [01 — Master game design specification](01_MASTER_GDD.md)
3. [02 — Technical design and architecture](02_TDD_ARCHITECTURE.md)
4. [03 — Complete UX/UI visual specification](03_UX_UI_VISUAL_SPEC.md)
5. [04 — Art, animation, audio and asset bible](04_ART_AUDIO_ASSET_BIBLE.md)
6. [05 — Production, QA and four cumulative releases](05_PRODUCTION_QA_AND_FOUR_RELEASES.md)
7. [Claude execution prompt](CLAUDE_EXECUTION_PROMPT.md)

## Canon known to be approved

- UNIT-Ø / NEXUS-09
- NULL INTELLIGENCE
- Five regions
- Six narrative acts
- Factions, gameplay systems and bosses
- PHASE 00 Concept Master
- Canon Expansion 01: THE ALPHABET PROTOCOL
- PHASE 01 GDD V1.0
- PHASE 02 TDD V1.0
- PHASE 03 Production Blueprint V1.0, LOTs 001–015, reported APPROVED / LOCKED

The complete names and detailed content of the five regions, factions, bosses, all 15 LOTs and the full narrative beats are not reproduced in this handoff because their full source text was not available in the repository audit. They must not be fabricated. The gap register identifies exactly how to handle this without rewriting canon.

## How to use this handoff

Claude should read every file in this directory before production. It must treat approved canon as immutable, use proposals only as additive production detail, and never label proposed content as historical canon. It should not restart concept design or ask the user to repeat already-approved decisions.

The requested release strategy is four cumulative versions. V2, V3 and V4 must retain all accepted content and save data from earlier releases. See the release plan.

## UI quality bar

The UI must be a fully art-directed game interface, not a collection of generic HTML/CSS circles or unstyled controls. It should have custom vector/raster assets, layered surfaces, texture, depth, precise typography, bespoke iconography, state-specific animation, sound feedback and responsive touch geometry. T3 Arena is a quality benchmark for polish and readability only; no screen, icon, layout, character, color identity or asset may be copied.

## Device and performance reference

Primary user test reference: Android 15, 4 GB RAM, 720 × 1600 physical display, mobile Chrome. Design for a 360 × 800 logical reference viewport at DPR 2, then adapt to other aspect ratios. This is a design target, not evidence of physical validation.

## Current status

- DOCUMENTED: this dossier and its production requirements.
- APPROVED / LOCKED: existing project canon only, as described in the source history.
- PROPOSED: additive production recommendations in these documents.
- IMPLEMENTED: not claimed.
- BUILD SUCCEEDED: not claimed.
- TESTED / VALIDATED / DELIVERED: not claimed.
