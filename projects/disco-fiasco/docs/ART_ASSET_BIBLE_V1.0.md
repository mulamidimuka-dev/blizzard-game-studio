**Status:** DOCUMENTED / PROPOSED BASELINE. No production assets are claimed.

## 1. Visual north star

Colorful retro-futurist science fantasy with the bright, playful energy of pop music videos: saturated but controlled color, pastel accents, warm daylight, golden-hour sunsets, glossy chrome, expressive fashion and richly designed public spaces. Neon is a selective technology/venue accent, never a full-screen filter. No uniform dark cyberpunk treatment, voxel/cube look or primitive final models.

## 2. Color and lighting language

- Kinshasa Gold: sunlit ochre, cream, emerald, copper, river blues and vivid textile accents.
- Seoul Nova: clean whites, candy pink, sky blue, lilac, silver and stage color.
- Miami Vega: coral, turquoise, citrus yellow, palm green and sunset magenta.
- Tokyo Chrome: lacquer red, pearl white, cobalt, chrome and arcade color.
- Paris Étoile: warm stone, rose, champagne, ink blue and couture accents.
- Orbital 7: deep space blue balanced by habitat warmth, white ceramic and aurora color.
- Silent Zero: unusual spectral color, but preserve focal readability and contrast.
Lighting: physically plausible key/fill/rim balance; bake static illumination where suitable; reserve dynamic lights for gameplay-significant elements.

## 3. Shape language

Readable silhouettes, layered materials, purposeful asymmetry, designed seams and functional detail. Heroes should be identifiable at gameplay distance by silhouette, stance, palette and signature VFX. Avoid noisy surface detail that competes with aiming.

## 4. Character asset specification

Each hero deliverable: concept sheets (front/side/back), expression sheet, color/material callouts, approved proportions, high-poly/source, optimized runtime mesh, UVs, texture set, skeleton, retargeting profile, facial solution, locomotion set, combat animation set, emotes, LODs, collision, VFX attachment sockets, audio hooks, thumbnails and provenance/license record.
Animation minimum categories: idle, locomotion directions, start/stop, jump/fall/land, dodge, weapon ready/fire/reload, hit/react, skill, ultimate, interaction, victory/defeat and emotes. Exact counts per hero are budgeted after vertical slice.

## 5. Environment asset specification

World kit: modular architecture, landmark kit, street props, vegetation, signage, interiors, crowds/NPCs, navigation/collision, lighting profiles, ambient audio zones, LODs, occlusion strategy and streaming bounds. Each civilization needs a visual landmark readable from a distance and at least one distinctive interior/social venue.

## 6. Vehicles and mechas

Vehicles: exterior design, cockpit/dashboard where visible, wheel/hover/flight rigs, suspension/hover response, damage states if used, customization sockets, paint masks, LODs, collision and audio. Mechas: full silhouette sheet, articulated rig, transform states, hardpoints, module sockets, pilot interaction, animation and scale references. Transformations must be readable and mechanically coherent.

## 7. VFX principles

Effects communicate attack origin, danger, hit, shield, status, cooldown and ultimate. Distinguish ally/enemy/neutral effects by shape, motion and iconography as well as color. Establish per-device particle, transparency and overdraw budgets. Provide reduced-intensity mode.

## 8. Asset technical standards

Define per-platform polygon/texture budgets after profiling. Use consistent real-world scale, naming conventions, pivots, collision layers, skeleton naming, material channels, texture compression, LOD thresholds and import presets. Every asset enters an Asset Register with owner, source, license, version, file hash, dependencies, status and target usage.

## 9. Outsource and rights policy

No unlicensed character likenesses, logos, clothing replicas, music-video frames or extracted game assets. Record original work, purchased licenses and attribution requirements. Reject assets with unclear provenance.

## 10. Art acceptance gate

Silhouette/readability review → style review → technical import review → animation/material review → mobile performance review → final sign-off. Concept art or store-page images do not count as runtime assets.