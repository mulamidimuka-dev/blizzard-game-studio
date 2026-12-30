# Survival, Crafting & Building Specification
## ULTRA PLANET EXPLORER

**Status:** DOCUMENTED DRAFT.

## 1. Survival model
Environmental systems: oxygen, temperature, atmospheric toxicity, pressure, radiation, storms, water depth and local gravity. Use equipment and shelter to mitigate conditions. Survival should reward preparation and exploration, not require constant menu babysitting.

Player status model:
- Health and stamina/energy.
- Oxygen reserve where environment requires it.
- Temperature exposure and protection.
- Hazard exposure with clear warning tiers.
- Equipment durability and repair state.
- Status effects with duration, source and countermeasure.

## 2. Resources
Categories: common structural materials, refined alloys, conductive minerals, crystalline energy, biological samples, aquatic resources, atmospheric compounds, rare anomaly materials and faction-specific components. Each resource has location/biome tags, extraction tool, rarity, stack rules, processing chain and use cases.

## 3. Gathering
Hand tool, mining tool, scanner, harvesting tool, underwater tool and automated extractor. Nodes expose interaction prompts, extraction feedback, yield rules and respawn/persistence behavior. Avoid endless identical node tapping: mix deposits, survey tasks, environmental puzzles and dangerous extraction sites.

## 4. Crafting and research
Workstations: field fabricator, materials processor, chemistry/biology lab, weapon bench, armor bench, vehicle bay, shipyard and research terminal. Recipes are data-driven and include inputs, outputs, station, unlocks, craft time, energy cost and by-products. Research consumes discoveries/samples to unlock technology trees.

## 5. Building
Placement modes:
- Snap-to-grid for modular rooms and industrial systems.
- Free placement/rotation for props and selected structures.
- Surface placement for foundations and terrain-compatible modules.
- Blueprint ghost with collision and terrain validation.
- Undo/redo before confirmation.

Structure families: foundations, floors, walls, windows, doors, roofs, ramps, stairs, storage, workstations, power, lighting, farms, water treatment, oxygen/life support, landing pads, defensive systems, decorations and habitat modules.

## 6. Functional connectivity
Power network: generator → cable/connector → consumer; capacity, demand, battery buffer and outage states. Utility network: water/oxygen/processing lines as separate typed connections. Buildings expose ports and operational states. A base must report why a module is offline.

## 7. Colonization
Outposts are persistent and have a purpose: research, mining, farming, refueling, defense, trade or habitation. Colony progression is based on infrastructure and discoveries, not arbitrary clicks. NPC presence and automated production are staged after the basic base loop works.

## 8. Vehicle and ship crafting
Ship modules: engine, reactor, shield, scanner, cargo, life support, landing gear, navigation and weapon/tool hardpoints. Vehicle upgrades must change measurable handling or utility. Crafting and upgrade costs are data-driven.

## 9. Save and recovery
Placed structures, container contents, power state, crop state, resource depletion and colony modules persist. Saves use stable IDs and schema migration. If a structure becomes invalid after terrain regeneration, move it to a recovery inventory rather than deleting it.

## 10. Acceptance tests
- Build, rotate, validate, place, save and reload a multi-part habitat.
- Invalid placement is blocked with a clear reason.
- Power network supplies consumers and reports shortages.
- Crafting rejects missing ingredients and consumes inputs exactly once.
- Survival hazard rises/falls correctly with protection and shelter.
- Reload restores player, structures, inventory and world deltas.
