# 04. ECLIPSE PROTOCOL | ART, CHARACTERS & WORLD ASSET BIBLE
## Character and environment production specification

## 1. Art direction
A premium, grounded science-fiction world with distinct human technology, HELIOS institutional design and NULL anomaly material language. The world should feel inhabited and physically coherent. Avoid generic all-neon cyberpunk. Use material contrast, controlled luminous accents, strong silhouettes and authored environmental storytelling.

### Visual languages
- HELIOS: precision engineering, clean industrial surfaces, modular architecture, warm status indicators, readable serial markings.
- ECLIPSE unit: field-worn tactical equipment, modular armor, repair marks, practical load-bearing design and unique squad identification.
- NULLBORN: biologically / mechanically ambiguous silhouettes, material discontinuities, unusual movement and controlled anomaly luminescence.
- Civilian / settlement spaces: repaired infrastructure, layered wear, personal objects, improvised power and clear signs of survival after the event.

## 2. Character asset specification
Each character requires a production record with:
- Character ID and canonical name.
- Canon source and approval state.
- Age range only if established.
- Role, faction, narrative function and playable status.
- Height and body proportions.
- Skin tone / complexion where human.
- Face shape, facial planes, eye shape and iris color.
- Hair style, hair color and grooming.
- Distinctive marks, scars or accessories.
- Voice profile and language.
- Personality and body-language notes.
- Silhouette at 25 m, 10 m and close-up.
- Outfit layers and material IDs.
- Primary / secondary color palette with exact color values.
- Weapon and equipment.
- Animation rig, skeleton and retargeting profile.
- Facial rig and expression library.
- Texture sets, UVs, LODs and collision.
- Cinematic and gameplay variants.
- Accessibility / readability considerations.
- Asset source, license, author and version.

## 3. Known character roster to reconcile
The recovered ECLIPSE PROTOCOL context names:
- XERØN VANTIS
- DOMINIC-D
- VORTAIEL
- HENDRICKSEN VLAD
- GATLING
- GREY
- BLIZZ
- GLORIOL
- VEIL NOCHTAR

Do not assume every listed name is a human operator. Some may be entities, support systems, callsigns or narrative presences. Reconcile role and ontology from approved source LOTs before creating final production assets.

## 4. Proposed visual direction for missing appearance details
The following are controlled concept proposals only. If the approved original character bible, reference images or source LOTs specify a different appearance, those sources override this proposal. Never silently replace a known canonical face or costume.

### XERØN VANTIS | proposed lead silhouette
- Readable silhouette: lean athletic field operative, compact tactical profile, asymmetric shoulder line.
- Working complexion proposal: medium warm-brown skin; natural skin roughness and subtle tonal variation, not plastic-smooth.
- Working hair proposal: dark charcoal, short textured cut with a controlled forward shape.
- Working eye proposal: natural dark iris; any anomaly response is a temporary effect, not permanent glowing eyes unless canon says otherwise.
- Outfit: matte graphite base suit, layered dark titanium chest / shoulder protection, ice-cyan identification seam, muted silver fasteners, small amber emergency markers.
- Materials: ballistic textile, ceramic composite, brushed metal and worn polymer.
- Distinctive feature: split eclipse insignia integrated into one shoulder plate.
- No oversized decorative armor that impairs silhouette or animation.

### DOMINIC-D | proposed heavy / technical silhouette
- Readable silhouette: broader torso and reinforced load-bearing outline, practical equipment distribution.
- Working complexion proposal: deep brown skin; preserve natural skin response under cold and warm lighting.
- Working hair proposal: close-cropped dark hair.
- Outfit: dark olive-graphite tactical layers, reinforced forearms, utility harness, subdued amber status tabs and weathered metal.
- Visual role must be reconciled before finalizing weapon, age, biography or combat class.

### VORTAIEL | proposed anomaly-linked silhouette
- Treat as unclassified until canonical ontology is confirmed.
- If humanoid: narrow vertical silhouette, layered pale mineral / dark composite surfaces, restrained violet anomaly seam.
- Do not assign human skin tone, gender or age until the source defines the character as human.

### HENDRICKSEN VLAD | proposed command / field silhouette
- Human appearance and role must be verified.
- Working visual direction if human: mature field-command presence, dark navy and graphite uniform, silver rank hardware, amber HELIOS identifiers, weathered but maintained materials.
- Face, complexion, hair, age and voice remain source-controlled.

### GATLING | proposed high-impact silhouette
- Role and human / nonhuman status must be verified.
- Visual direction: strong mechanical readability, reinforced silhouette and clearly visible equipment anchors.
- No weapon family or body augmentation is canonical until confirmed.

### GREY | proposed low-profile silhouette
- Role and human / nonhuman status must be verified.
- Visual direction: low-contrast field palette, compact silhouette, high readability through one signature accessory or shape.
- Do not default to a generic black hood.

### BLIZZ / GLORIOL / VEIL NOCHTAR
- Preserve names exactly.
- Establish whether each is operator, AI, entity, faction, codename or narrative system from the approved LOTs.
- Do not invent bodies, voices or playable status before ontology is resolved.
- If a nonphysical intelligence, define its representation across UI, audio, hologram, environmental manifestation and narrative boundaries.

## 5. Character modeling standards
- Hero characters: high-quality sculpt, clean retopology, deformation-aware topology, consistent texel density.
- PBR maps: base color, normal, roughness, metallic, ambient occlusion and optional emissive / subsurface maps.
- Face: separate skin response, eye wetness, lashes, brows and mouth cavity.
- Hair: strand cards or engine-appropriate groom, with mobile fallback.
- Cloth: authored folds and seams; avoid excessive simulation.
- Armor: layered pieces with controlled material separation.
- Rig: humanoid baseline only where compatible; special anatomy uses dedicated rigs.
- LODs: silhouette-preserving LOD0 / LOD1 / LOD2 / LOD3 with measurable screen-size thresholds.
- Collision: simple gameplay proxies separate from render mesh.
- No final character may be represented by a cube, capsule or untextured mannequin.

## 6. Environment production bible
Every zone must have:
- Zone overview and map.
- Primary / secondary color scripts.
- Architecture language.
- Material library.
- Lighting and time-of-day.
- Weather / atmosphere.
- Traversal and cover logic.
- Landmark silhouettes.
- Mission route and combat spaces.
- Environmental storytelling.
- Ambient population and microfauna.
- Audio palette.
- Destruction / damage states.
- Navigation readability.
- Mobile LOD and streaming plan.

### NEW EDEN
Settlement hub language: repaired concrete, composite panels, modular shelters, power conduits, visible human adaptation and clear wayfinding. Distinguish public, restricted, medical, command and residential spaces.

### WHITE VEIL
Use layered atmospheric depth, broken visibility and strong foreground / midground / background anchors. Surfaces may carry frost, dust or anomaly film only if consistent with the zone's canon.

### ABYSS-9
Industrial / enclosed scale language, heavy structural supports, access shafts, warning lamps, moisture / dust layers and controlled echo. Maintain readable combat silhouettes.

### RED FRONTIER
Wide exterior spaces, fractured infrastructure, exposed terrain, wind-driven particles and deliberate cover intervals. Distant landmarks should guide navigation.

### HELIOS ARC
Precision-engineered geometry, secure access, clean modular surfaces, service corridors and institutional color coding. Avoid sterile sameness through wear, repair and human traces.

### NULL SECTOR
Anomaly-dominant visual language, stable navigational anchors, unusual but authored geometry and carefully bounded distortion. Keep player orientation legible.

## 7. Micro-environment detail standard
Small details are authored in layers:
- Macro: architecture, terrain, large machinery and skyline.
- Meso: doors, cables, vents, debris, signs, furniture, vegetation and cover props.
- Micro: fasteners, scratches, chipped paint, dust, condensation, cable ties, small warning labels, tiny organisms and surface residue.
- Ambient motion: loose cables, fabric, vents, floating dust, dripping water, distant lights and cybernetic insect clusters.

Every micro detail must have a reason to exist, an asset budget and a visibility range. Avoid scattering unique high-poly assets across every square meter.

## 8. Asset naming and provenance
Naming: EP_[CATEGORY]_[ZONE/CHARACTER]_[ASSET]_[VARIANT]_V###.
Store source, license, author, import settings, scale, pivot, material slots, LODs and checksum in the asset manifest. No asset may enter a release candidate without provenance and license status.

## 9. Quality gates
- Correct scale and pivot.
- Clean topology and UVs.
- Correct material response.
- No missing textures.
- No rig deformation failures.
- No animation clipping at key poses.
- LOD transitions are not visually distracting.
- Collision does not block intended movement.
- Lighting preserves skin, material and enemy readability.
- Mobile fallback retains the authored silhouette and color identity.
