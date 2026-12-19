# BESTIAL DOMINION

**Blizzard Game Studio**  
**Status:** concept approved; documentation recorded; implementation not started.

## Master documentation

Notion source of truth: https://app.notion.com/p/43b99b5d9c7481c78f8bc95e928cb2a7

- GDD: https://app.notion.com/p/43b99b5d9c748161b653cae784243960
- TDD: https://app.notion.com/p/43b99b5d9c748103b8f8fac057497a98
- Character & Roster Bible: https://app.notion.com/p/43b99b5d9c748141b886e392647df345
- Art, Animation & Audio Bible: https://app.notion.com/p/43b99b5d9c748101a156ffc76f9b5c85
- UX/UI & Game Modes: https://app.notion.com/p/43b99b5d9c7481329bd8c945e8a54ecd
- Production, QA & Android Release Plan: https://app.notion.com/p/43b99b5d9c7481c7bb08c4381ac63876
- Initial Asset Audit: https://app.notion.com/p/43b99b5d9c748129bdbbc7bf7f392bbb

## Approved direction

- 3D open-arena fighting game featuring humanoid animal combatants.
- Hybrid intelligent camera.
- Hybrid technical/arcade combat.
- Permanent progression and in-match transformations.
- Expandable animal roster.
- Modes from 1v1 through 5v5, maximum five fighters per team.
- Android-first delivery target.

## Production status

- Concept: APPROVED / LOCKED.
- Design documents: DOCUMENTED in Notion.
- Repository project folder: documentation index added on this branch.
- Code/assets: not implemented or integrated.
- Android build/tests: not run.

## Next gate

Audit and verify candidate assets and licenses, select the engine based on a measured Android combat prototype, then implement P0: one complete fighter, one AI opponent, one arena, and a playable duel.

Do not treat the master BGS workspace or its unrelated NSMB Co-op code as the game implementation.

## P0 implementation

- Godot project: [games/BESTIAL_DOMINION](https://github.com/mulamidimuka-dev/blizzard-game-studio/tree/project/bestial-dominion-docs/games/BESTIAL_DOMINION)
- P0 scope: unarmed fantasy 1v1 combat lab, simple rival AI, adaptive framing camera, touch HUD, energy ability and temporary transformation.
- Art status: procedural stand-ins only; no external model integrated or licensed asset validated.
- Code status: IMPLEMENTED as an initial P0 source commit; Godot import and headless smoke test passed; Android export is being retried after correcting the output path.
- CI: first run failed at Android SDK setup because an obsolete package was requested; corrected workflow is being retried.
