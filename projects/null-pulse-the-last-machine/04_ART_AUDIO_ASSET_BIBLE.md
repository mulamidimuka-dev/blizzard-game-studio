# 04 — Art, Animation, Audio and Asset Bible

## 1. Art direction

The approved concept art and canon references remain authoritative. This bible defines production quality and asset requirements, not replacement lore.

**Proposed visual treatment:** engineered post-industrial science fiction with archaeological traces of advanced machinery. The world should feel built, inhabited and worn. Avoid a generic all-neon cyberpunk treatment. Use emissive accents as functional signals, not decoration everywhere.

### 1.1 Material language

- Painted metal: layered roughness, edge wear, subtle scratches, non-uniform response.
- Ceramic/composite: controlled roughness, fine surface grain, readable panel seams.
- Glass: restrained reflections and thickness cues.
- Fabric: weave, folds, seam details and believable roughness.
- Organic materials, if present in canon: preserve believable subsurface response and microdetail.
- Emissive surfaces: localized, color-coded by function and never used as the only source of scene readability.

### 1.2 Lighting

Each region must have its own approved lighting profile. Every scene needs:
- Key/fill/rim strategy.
- Ambient contribution.
- Fog/atmosphere settings.
- Exposure range.
- Shadow budget.
- Emissive contribution limits.
- Low-profile fallback.

Do not give all five regions the same lighting setup. Do not invent the regions' identities to create these profiles.

## 2. Characters and creatures

For each canon character:
- Approved concept sheet and turnaround.
- Front/side/back silhouette.
- Face and expression sheet where relevant.
- Proportion and scale reference.
- High-resolution source mesh and optimized runtime mesh.
- UVs and texture set.
- PBR materials.
- Rig and skin weights.
- Facial rig/blendshapes where required.
- Animation state list.
- LODs and collision representation.
- Naming and export convention.
- Licence/provenance record.

No generic mannequin or cube stand-in in a release build. If a character asset is missing, create a production-ready original asset that follows the approved character sheet. If the sheet is missing, do not invent a canon appearance; continue with systems that do not depend on it.

## 3. Animation requirements

Every playable character must have the complete approved animation list, including as applicable:
- Idle variants.
- Locomotion blend space.
- Start/stop and turns.
- Jump/fall/land if present.
- Core actions and transitions.
- Hit reactions and recovery.
- Interactions.
- Dialogue and cinematic performance.
- Death/defeat or approved failure state.
- Victory/mission-end state.

Requirements:
- Consistent root motion policy.
- No foot sliding in locomotion.
- No abrupt skeleton snapping.
- Correct weapon/prop attachment.
- Layered upper-body actions only when technically valid.
- Animation events for effects and audio.
- Retarget validation across approved rigs.
- LOD-friendly animation update rates.

## 4. Environments

For each of the five approved regions:
- Landmark hero assets.
- Modular architecture kit.
- Ground/terrain materials.
- Structural props.
- Interactive props.
- Environmental storytelling props from canon.
- Collision and navigation.
- Background vista.
- Lighting and atmosphere.
- Ambient particle set.
- Region-specific audio ambience.
- LOD and streaming plan.

Create a coherent kit with shared texel density and scale. Reuse modules intelligently, but avoid obvious repetition and mirrored prop spam.

## 5. Props and machinery

Every machine/prop must have:
- Silhouette readable at gameplay distance.
- Functional panel seams and material separation.
- Interaction affordance if interactive.
- Collision and interaction volumes.
- Animation states if moving.
- VFX/audio events if active.
- LODs and texture budget.
- Stable content ID.

## 6. VFX

Required VFX categories according to approved gameplay:
- Action activation.
- Impact/hit confirmation.
- Environmental interaction.
- Damage/critical state.
- Boss phase change.
- Region atmosphere.
- Mission objective update.
- UI feedback.

VFX must:
- Have clear start/end.
- Avoid hiding critical threats.
- Use low-cost variants.
- Be readable against bright and dark backgrounds.
- Respect color accessibility.
- Avoid persistent unbounded particle emitters.

## 7. Audio bible

Build an original audio identity. Do not use unlicensed commercial music, ripped game audio, sound-alike cloning or unapproved generative assets.

Required buses:
- Master.
- Music.
- Dialogue/voice.
- SFX.
- UI.
- Ambience.
- Cinematic.

Each bus has independent volume and mute behavior. Duck music for dialogue and critical alerts. Preserve headroom; avoid clipping and harsh limiter pumping.

### 7.1 Audio deliverables

- Main theme.
- Title/menu theme.
- Region ambience and music layers.
- Mission/encounter stems.
- Boss/major encounter music where approved.
- Character/action sound set.
- Mechanical/environmental sound set.
- UI sound set.
- Dialogue/voice files where approved.
- Reverb/occlusion snapshots where supported.
- Low-memory compressed runtime versions.

Music and voice masters must remain immutable once approved. Create runtime encodes from the master; never destructively modify the source master.

## 8. Asset source and licence policy

For every asset:
- Asset ID.
- Display name.
- Source URL or storage path.
- Creator/publisher.
- Licence name and version.
- Commercial-use status.
- Attribution requirement.
- Modification permission.
- Redistribution permission.
- Download date.
- SHA-256.
- Original file path.
- Runtime path.
- Conversion settings.
- Integration commit.
- Validation status.

Allowed sources: user-owned assets, original commissioned/generated assets with permitted rights, or assets whose licence clearly permits the intended use. A search result or filename is not proof of a licence.

Do not silently substitute a low-poly asset for a realistic target. If the asset cannot meet the art target, create an original replacement or mark the dependency as blocked.

## 9. Technical asset budgets

Budgets must be measured against the approved engine and representative device:
- Character mesh LOD0/LOD1/LOD2.
- Environment mesh LODs.
- Texture resolution tiers.
- Material count per visible character.
- Shadow-casting light count.
- Particle count.
- Audio memory.
- Scene memory.
- Draw calls and GPU frame time.

Start with conservative budgets and revise only from profiling evidence. Avoid universal triangle-count promises without a measured scene.

## 10. Asset folder convention

```
assets/
  branding/
  characters/
    <character_id>/
      source/
      meshes/
      textures/
      materials/
      rigs/
      animations/
      audio/
  regions/
    region_01/
    region_02/
    region_03/
    region_04/
    region_05/
  factions/
  enemies/
  bosses/
  props/
  vfx/
  ui/
    logos/
    panels/
    buttons/
    icons/
    hud/
    typography/
    transitions/
  audio/
    music/
    dialogue/
    sfx/
    ambience/
  cinematics/
  localization/
  manifests/
```

## 11. Asset acceptance

An asset is accepted only when:
- It opens in the target toolchain.
- Its source and licence are recorded.
- Scale, pivot and orientation are correct.
- Materials and textures resolve.
- Rig/animation work as intended.
- LODs and collision are present where required.
- Runtime performance is acceptable.
- It is referenced by a stable ID.
- It is integrated into the correct scene/UI and reviewed in context.
