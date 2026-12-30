# Game Design Document (GDD)
## ULTRA PLANET EXPLORER — Cosmic Survival Odyssey

**Version:** 0.1 — working specification
**Status:** DOCUMENTED DRAFT; not APPROVED/LOCKED until explicit user approval.

## 1. Product promise
Explore a vast original science-fiction universe, survive on hostile and beautiful worlds, build a home and industrial network, master action combat, pilot spacecraft and vehicles, discover civilizations and shape a persistent interplanetary frontier.

## 2. Design pillars
1. **Exploration with purpose:** every region offers landmarks, resources, discoveries, threats, secrets or story clues.
2. **Survival without busywork:** environmental pressure creates meaningful preparation and choices; avoid repetitive hunger-bar chores.
3. **Build anywhere, build intelligently:** modular structures, power, storage, production, habitat and defenses work as connected systems.
4. **Action combat with readable mastery:** clear enemy telegraphs, dodge/parry timing, role builds, boss phases and satisfying impact feedback.
5. **A living interplanetary frontier:** ships, orbital stations, colonies, expeditions and discoveries connect into a persistent progression.
6. **Original visual identity:** reference games inform design patterns only; all characters, locations, UI composition, art assets and fiction remain original or properly licensed.

## 3. Core loop
Prepare at ship/base → select destination and loadout → travel → scan and land → explore / gather / investigate / fight → recover resources and discoveries → craft / research / build / upgrade → unlock harder regions, technologies and routes → return to the frontier.

Secondary loops:
- Survey loop: scan → classify → sample → catalogue → research → unlock.
- Survival loop: assess conditions → equip protection → manage resources → establish shelter → extract safely.
- Construction loop: blueprint → gather materials → place modules → connect utilities → power/test → expand.
- Combat loop: observe telegraph → reposition/evade/parry → exploit opening → manage cooldowns/resources → claim rewards.
- Expedition loop: prepare ship → plot route → travel event → orbit → landing → return/continue.

## 4. Universe structure
Five named galaxies, ten primary planets each:
- Lactus Vox
- Andromeris
- Nyxara
- Solméria
- Eryndor

Each galaxy must have a distinct astronomical identity, navigation layout, threat profile, civilization history and resource economy. Each primary planet receives its own biome mix, gravity, atmosphere, day length, weather, ecology, landmarks, dungeon/POI set, settlement opportunities and quest pool. Moons, orbital stations, asteroid fields and hidden destinations extend the count beyond the 50 primary planets.

The 50-planet target is a content roadmap, not a claim that all worlds are already authored or playable. Planet production is staged: one complete vertical-slice planet first, then one representative planet per galaxy, then the wider catalogue.

## 5. Player and progression
- First playable: Three.js RobotExpressive candidate. Verify upstream source, license, file integrity, animation clips and compatibility before release integration.
- Movement: walk, run, jump, dodge, climb/traverse where supported, swim, interact, use tools and enter vehicles.
- Progression: character level, technology research, exploration rank, equipment tiers, crafting mastery, ship modules and colony development.
- Builds: exploration/scanning, engineering/construction, combat, survival/biology and piloting.
- Progression must be saved locally with versioned migrations. Cloud sync is optional and must not be required for offline play.

## 6. Gameplay systems
### Exploration
Third-person default camera; optional first-person mode only if controls and interaction remain coherent. Planetary map, local compass, scanner, points of interest, discovered fauna/flora/minerals, anomaly detection, caves, ruins, underwater regions and orbital activities.

### Survival
Environmental conditions include temperature, toxicity, pressure, radiation, oxygen and hazardous weather. Use readable warnings, equipment protection, shelters and consumables. Avoid punitive timers and softlocks. Recovery routes and accessible difficulty settings are required.

### Combat
Melee, ranged tools/weapons, skills, shield, dash, timed evade, parry where animation support allows, enemy stagger and boss phases. Preserve existing nine-skill foundation while balancing roles and readability. Enemy archetypes need distinct movement, attack telegraphs, resistances and rewards.

### Crafting and research
Resource tiers, recipes, workstations, schematics, research unlocks, equipment upgrades, repair and recycling. All recipes need clear ingredient, output, station and unlock metadata.

### Building and colonization
Grid-assisted modular placement with free rotation and snapping options; foundations, walls, floors, roofs, doors, windows, storage, power, production, farms, water systems, life support, defenses, landing pads and decorative modules. Building must have collision, save/load, resource costs and power connectivity.

### Spaceflight
Ship hangar and launch sequence, cockpit/third-person camera, throttle, pitch/yaw/roll, boost, landing approach, orbit transitions, route map, fuel/energy and ship upgrades. Start with a controlled flight sandbox before claiming seamless planetary-to-space travel.

### Vehicles
Rovers, aquatic craft and specialized exo/mecha units as staged systems. Each vehicle requires handling, camera, entry/exit, damage, repair, storage and terrain compatibility.

## 7. Quests and narrative
Use authored story arcs plus systemic contracts. Quest categories: main story, faction, exploration survey, survival rescue, ecology, engineering, construction, mining, delivery, bounty, dungeon, anomaly, boss, ship operations, colony support and emergent world events. Every quest needs a unique objective structure, context, location constraints, prerequisites, failure/recovery path, rewards and state persistence.

Do not create superficial text variations and count them as unique quests. Variation must affect objectives, locations, hazards, enemy composition, routes, decisions or outcomes.

## 8. Multiplayer
No multiplayer promise in the first release. Architecture should avoid blocking future co-op, but networking, authority, persistence, anti-cheat and synchronization require a separate design and test programme.

## 9. Modes
- Expedition / main progression.
- Free exploration (after unlock or from a test profile).
- Building sandbox with configurable resources.
- Training / combat simulation.
- Developer diagnostics hidden behind a development build flag.

## 10. UX requirements
Main menu, profile/save slots, galaxy map, planet briefing, ship hangar, inventory, equipment, crafting, research, build mode, quest log, codex, map, settings, pause, accessibility, loading, error/recovery and results screens. Touch targets must remain usable at 720×1600 and landscape gameplay. HUD must support safe areas and be configurable.

## 11. Scope and milestones
- M1 Foundation: source import, engine stability, mobile controls, save migration, one complete tropical test biome and RobotExpressive integration.
- M2 Planet slice: one full planet with surface, underwater/cave POIs, survival, gathering, combat, crafting and base building.
- M3 Space loop: ship hangar, controlled flight, orbit scene, one moon/station and route map.
- M4 Galaxy expansion: five galaxies, 50 primary planet records, streaming and curated playable content.
- M5 Content depth: quests, factions, creatures, bosses, vehicles, research, colonies and polish.
- M6 Release: performance, accessibility, QA, APK packaging, artifact verification and release notes.

## 12. Acceptance criteria
A milestone is accepted only when its systems are implemented in the repository, run in a reproducible build, have named automated/manual tests, pass target-device performance gates, and have no known critical progression blockers. A list of planet records or quest templates alone does not satisfy playable-content acceptance.
