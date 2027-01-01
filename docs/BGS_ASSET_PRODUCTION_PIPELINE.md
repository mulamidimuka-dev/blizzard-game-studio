# BGS Asset Production and Quality Pipeline

## Asset families
- Characters: hero, enemies, bosses, NPCs, outfits, rigs, facial systems, locomotion and combat animations.
- Environments: terrain, buildings, props, foliage, skies, planets, interiors, landmarks, decals and lighting setups.
- Gameplay: weapons, tools, vehicles, pickups, projectiles, destructibles, interactables and VFX.
- UI: HUD, menus, icons, maps, inventory, settings, accessibility and localization.
- Audio: ambience, Foley, UI feedback, original music, dialogue and spatial audio.

## Per-asset lifecycle
1. Brief and reference IDs assigned.
2. Rights/source checked.
3. Concept and target dimensions defined.
4. Model / texture / audio / UI produced.
5. Technical checks run (format, scale, topology, UV, rig, material, compression, license).
6. Integrated into the target engine.
7. Runtime and visual checks performed.
8. Optimized for target hardware.
9. Versioned, hashed when possible, and recorded in the manifest.

## Art quality review
- Silhouette and proportions read at gameplay distance.
- Materials respond consistently to lighting.
- Texture resolution is appropriate and not wastefully high.
- Lighting supports gameplay readability.
- Animation has weight, anticipation, follow-through and transitions.
- VFX communicate gameplay state without obscuring targets.
- Environments have navigable collision and recognizable landmarks.
- UI is legible on the target screen and touch targets are usable.

## Mobile performance review
Record actual measurements, not guesses:
- Device and OS
- Average and 1% low FPS when available
- Frame time
- CPU/GPU load where measurable
- Peak memory
- Loading time
- Thermal behavior
- Battery impact where measured
- Resolution and quality settings

Create scalable quality tiers only after profiling. Never claim mobile readiness based only on desktop screenshots.
