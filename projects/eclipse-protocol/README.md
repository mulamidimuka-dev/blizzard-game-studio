# ECLIPSE PROTOCOL
## Master Production Dossier | BGS | PLUS ULTRA+

**Project status:** DOCUMENTATION BASELINE IN PROGRESS  
**Approved source of truth:** Concept Master, GDD V1.0, TDD V1.0, Production Blueprint V1.0, Phase 04 LOT 001–015.  
**Known approvals:** Phase 04 LOT 002 architecture approved; LOTs 003–015 specifications approved. LOT 001 benchmark protocol approved, but physical benchmark remains pending and no engine is selected.  
**Important:** Documentation approval is not implementation, testing, device validation or release approval.

## Quick navigation
- [01. Master GDD](01_MASTER_GDD.md)
- [02. UX/UI and Interface Bible](02_UX_UI_INTERFACE_BIBLE.md)
- [03. Animation, VFX and Audio Bible](03_ANIMATION_VFX_AUDIO_BIBLE.md)
- [04. Art, Characters and World Asset Bible](04_ART_CHARACTERS_WORLD_BIBLE.md)
- [05. Technical Design and Architecture](05_TECHNICAL_DESIGN.md)
- [06. Production, QA and Release Plan](06_PRODUCTION_QA_RELEASE.md)
- [07. Claude production handoff prompt](07_CLAUDE_PRODUCTION_PROMPT.md)

## Canonical project premise
Eclipse Protocol is a third-person tactical science-fiction action RPG / hero-shooter set in 2189 after the global ECLIPSE event. The event creates worldwide anomalies and the NULLBORN threat. HELIOS DIRECTIVE and the ECLIPSE unit are central to the response. The known operational zones are NEW EDEN, WHITE VEIL, ABYSS-9, RED FRONTIER, HELIOS ARC and NULL SECTOR. The player commands a three-operator squad and works through tactical missions, narrative progression and the ORION system.

Known operator/entity names in the recovered project context: XERØN VANTIS, DOMINIC-D, VORTAIEL, HENDRICKSEN VLAD, GATLING, GREY, BLIZZ, GLORIOL and VEIL NOCHTAR. This list is not proof that all are playable operators; their exact roles must be reconciled against approved source LOTs before final roster locking.

## Precedence and conflict rules
1. The original approved Concept Master, GDD, TDD, Production Blueprint and Phase 04 LOTs take precedence over this expansion.
2. This dossier adds production-level detail. It must not silently rewrite approved lore, names, systems, controls, mission structure or constraints.
3. If an exact visual detail is absent from approved source material, the proposed art direction in this dossier is a working proposal, not a retroactive approval. Preserve the gap in the decision log.
4. Snowbreak: Containment Zone is a UX quality and information-architecture reference only. Do not copy its screens, assets, icons, typography, layouts pixel-for-pixel, character designs, branding, sounds or proprietary art.
5. Do not merge ECLIPSE PROTOCOL with the separately catalogued ECLIPSE REQUIEM project.
6. Never claim an asset exists because it is specified. Never claim a build, test or device validation without evidence.

## Production principle
Build a complete, coherent vertical slice first, then expand. No primitive placeholder presentation may be passed off as final art. Temporary greybox assets are permitted only in explicitly labelled internal test scenes and must never appear in a release candidate.

## Current known technical constraint
The original TDD describes TypeScript/JavaScript, HTML/CSS, WebGL2, Babylon.js as an envisaged candidate, IndexedDB, GLB/glTF and Web Audio. Babylon.js is not a final engine decision. LOT 001 requires a real benchmark before engine selection. Primary validation device: Tecno Spark 40, Android 15, 4 GB RAM, Chrome mobile. Keep mobile performance and graceful fallback central.
