# ULTRA PLANET EXPLORER
## Cosmic Survival Odyssey — BGS

**Base project:** user-supplied AI Studio ZIP, preserved as the source of truth for the initial implementation.
**Production status:** DOCUMENTATION IN PROGRESS. The ZIP has been inspected locally; this branch currently contains the project dossier, not the full imported runtime source or a playable build.

### Vision
A third-person 3D survival, crafting, construction and space-exploration RPG. The player explores five galaxies, at least ten primary planets per galaxy, their moons, orbital spaces, stations and hidden destinations. The first playable character is the Three.js RobotExpressive model, subject to source/license verification and mobile optimization.

### Art direction
Color contrast comes from the world: tropical foliage, turquoise water, coral and ochre rock, pale sand, cloud systems, volcanic terrain, ice, forests, metallic structures and natural atmospheric light. Sci-fi architecture is cinematic and mechanical. Pink/blue/violet illumination is a limited accent for technology, energy, UI and rare phenomena, never a global color wash.

### Current ZIP baseline
- React 19 + TypeScript + Vite + Three.js 0.188.
- Procedural planet terrain and eight biome definitions.
- Procedural robot/enemy models, combat, skills, quests, audio and HUD.
- 324 generated quest definitions.
- Express server and optional Gemini companion.
- Existing source includes tests, but test execution/build success has not yet been established in this workspace.

### Production rules
- Preserve existing functionality; refactor incrementally.
- Never call a design document, mockup or source commit a finished game.
- Keep APPROVED, IMPLEMENTED, BUILD SUCCEEDED, TESTED, VALIDATED and DELIVERED separate.
- Verify every asset's bytes, format, rig/animations, license and runtime fit before integration.
- Do not commit secrets, API keys, paid assets, copyrighted game assets or private Dropbox links.
- Android target is mobile-first, initially based on the existing Three.js web runtime. Capacitor/Android packaging is a proposed path and must be validated before locking.

### Documents
- [GDD](GDD.md)
- [TDD](TDD.md)
- [WORLD_AND_ART_BIBLE](WORLD_AND_ART_BIBLE.md)
- [SURVIVAL_CRAFTING_BUILDING](SURVIVAL_CRAFTING_BUILDING.md)
- [QUESTS_AND_CONTENT](QUESTS_AND_CONTENT.md)
- [ASSET_AND_RELEASE_PLAN](ASSET_AND_RELEASE_PLAN.md)

### Scope truth
The target of “500,000+ additions” is defined as a combinatorial content/variation target across authored templates, procedural parameters, encounter compositions, structures, items, quest permutations and world-state combinations. It is not a claim that 500,000 hand-authored assets or finished quests exist. The playable release must expose a curated, tested subset, then grow cumulatively.
