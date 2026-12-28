# 03. ECLIPSE PROTOCOL | ANIMATION, VFX & AUDIO BIBLE
## PLUS ULTRA+ Motion and spectacle specification

## 1. Global motion philosophy
Motion must communicate weight, intention, state and impact. Every animation must have a gameplay purpose, a readable start and end, interruption rules and a performance budget. Do not use animation as decoration when it delays input or hides a threat telegraph.

## 2. Character animation system
### 2.1 Locomotion set
For every humanoid operator, create:
- Idle A / Idle B / alert idle.
- Start walk, walk loop, stop walk.
- Start jog, jog loop, stop jog.
- Sprint start, sprint loop, sprint stop.
- Directional starts and stops.
- 8-way or 4-way directional locomotion as engine and rig permit.
- Pivot left / right.
- Turn-in-place.
- Crouch enter / loop / exit if canon.
- Jump start / apex / fall / land if canon.
- Evade / dash start / travel / recovery if canon.
- Slope adaptation and foot placement.
- Stair / step handling.
- Weapon-ready and weapon-lowered locomotion.
- Hit-react locomotion recovery.

### 2.2 Combat animation
- Aim enter / idle / exit.
- Fire loop per weapon family.
- Single-shot anticipation and recovery.
- Recoil variation by weapon class.
- Reload start / action / insert / chamber / finish, with interruption and partial reload rules.
- Weapon equip / holster / swap.
- Melee / close-range actions only where supported.
- Tactical ability anticipation, execution and recovery.
- Ultimate anticipation, active phase and end.
- Stagger, knockback, guard break and recovery.
- Interaction start / loop / complete / cancel.
- Revive / assist only if supported by canon.
- Victory / defeat / extraction reactions.

### 2.3 Facial and body performance
- Neutral, focused, alert, pain, effort, relief, anger, fear, confidence and fatigue expressions.
- Eye saccades, blink timing, gaze target and focus shift.
- Jaw and lip-sync visemes.
- Breathing and subtle posture shift.
- Hand / finger animation for weapon handling and interaction.
- Cloth, hair, straps, pouches and accessory secondary motion.
- Character-specific idle behavior without exaggerated loops.
- Facial animation must remain readable at dialogue camera distance and budgeted at gameplay distance.

### 2.4 Animation graph requirements
Each clip / state includes:
- Stable animation ID.
- Character / skeleton compatibility.
- Duration and sample rate.
- Root motion policy.
- Additive / full-body classification.
- Blend-in and blend-out.
- Interrupt priority.
- Gameplay event markers.
- Foot IK / hand IK requirements.
- Weapon socket and prop attachment data.
- LOD variant.
- Mobile compression profile.
- QA scene and expected state transitions.

## 3. Camera and cinematic motion
- Gameplay camera: stable third-person follow with configurable shoulder offset and sensitivity.
- Camera collision: prevent clipping through walls and character meshes.
- Camera recovery: smooth return after obstruction.
- Aim camera: controlled zoom / shoulder shift, never sudden unexplained jumps.
- Ability camera: short framing assist only when it does not remove player control unexpectedly.
- Boss camera: prioritize readable attack tells and player location.
- Dialogue camera: deliberate shot-reverse-shot or single-character framing, not random cuts.
- Cinematics: establish, reveal, reaction, action, transition. Every cinematic has a skip path and resume-safe state.
- Screen shake must be bounded, optional and reduced by accessibility settings.

## 4. VFX system
Every VFX asset must have:
- Unique ID and owning system.
- Trigger condition.
- Duration.
- Spawn budget.
- Particle count by quality tier.
- Material / shader.
- Transparency and overdraw budget.
- Light contribution.
- Audio event link.
- Gameplay readability note.
- Low-quality fallback.
- Disable / reduced-motion behavior.
- Pooling and cleanup behavior.

### 4.1 Core VFX families
- Muzzle flash per weapon class.
- Projectile trail / tracer.
- Bullet impact by material.
- Armor hit / shield hit if supported.
- Surface decal and impact dust.
- Ricochet / sparks.
- Smoke, debris and dust.
- Ability cast and travel.
- Energy beam / arc.
- Shockwave / radial pulse.
- Explosion and pressure wave.
- Anomaly distortion.
- NULLBORN material reaction.
- Environmental particles.
- Weather particles.
- UI-linked combat confirmation.
- Boss phase transition.
- Extraction / mission completion.
- Healing / support / buff / debuff feedback if supported by mechanics.

### 4.2 Eclipse signature effect
Working signature motif: a split circular horizon with a narrow dark core and a controlled spectral rim. On major anomaly events:
1. Local lights attenuate briefly.
2. A thin eclipse boundary appears.
3. Space distortion travels outward with a bounded radius.
4. Dust / particles react to the pulse.
5. Audio shifts from high-frequency tension to a short low-frequency impact.
6. The environment returns to baseline with residual motes.
This effect must not obscure the player, enemy telegraphs or objective markers. It must have a low-effects version.

### 4.3 NULL anomaly effects
- Refraction / displacement localized to anomaly volumes.
- Surface shimmer with temporal stability.
- Floating particulate matter with directional flow.
- Light absorption or emission controlled by zone art direction.
- Spatial audio occlusion / filtering.
- Local gravity or debris response only where supported by gameplay.
- Avoid full-screen permanent chromatic aberration, heavy noise or random camera distortion.

### 4.4 Destruction and physical response
- Material-specific break states.
- Debris size tiers.
- Collision proxy and lifetime.
- Dust burst and settling.
- Persistent damage only where memory budget permits.
- Reuse pooled debris and decal atlases.
- Destruction must not create unfair collision blockers.
- Critical navigation geometry remains intact unless a mission explicitly changes it.

## 5. Microfauna and cybernetic insect life
Microfauna are environmental storytelling assets:
- Scale classes: tiny floor crawler, small scavenger, clustered worker, rare observer.
- Surface: ceramic-black shell, worn metallic joints, subtle bioluminescent seams or anomaly residue.
- Motion: six-leg gait or other approved body plan; body bob kept minimal; antenna / sensor movement; short stop-and-inspect behavior.
- Behavior: follow cracks, inspect fragments, gather around heat / energy traces, scatter from heavy footsteps or sudden light, disappear into environmental gaps.
- Spawn: deterministic clusters near authored anchor points.
- Avoid blocking the player, objective interactions or navigation.
- Rendering: GPU instancing, low-poly silhouette at distance, animated material / impostor beyond near range.
- AI: finite state machine or simple steering, not full navigation mesh per insect.
- Counts must be budgeted by platform and zone.
- Never simulate large swarms as thousands of independent high-cost agents.

## 6. Audio direction
- Original score, no copied melodies or soundalikes.
- Music layers adapt to exploration, alert, combat, boss, extraction and narrative reveal.
- Weapon sounds must distinguish fire, reload, mechanical handling, impact material and distance.
- Enemy sounds must communicate location and threat state.
- UI sounds are short, restrained and non-fatiguing.
- Spatial audio uses occlusion, distance attenuation and priority mixing.
- Dialogue ducking and subtitle timing must be consistent.
- Provide independent volume controls for master, music, SFX, dialogue and UI.
- No mandatory loud auto-play on menu entry.

## 7. Animation and VFX performance tiers
**High:** full secondary motion, high particle counts, dynamic lights where supported, high-resolution trails and selected post effects.

**Balanced:** reduced particles, fewer dynamic lights, shorter decals, simpler secondary motion, reduced post-processing.

**Performance:** low overdraw, pooled particles, no nonessential screen distortion, simplified shadows, lower update frequency for distant actors.

**Emergency fallback:** critical combat cues remain visible; decorative VFX disabled; HUD and telegraphs preserved.

## 8. VFX readability rules
- Enemy attack telegraphs have a distinct shape and timing.
- Player damage feedback differs from enemy damage feedback.
- Critical objectives cannot be hidden by explosions.
- Colorblind-safe cues combine color, shape and animation.
- Effects do not obscure reticles or weak points.
- Boss phase changes have a clear visual and audio confirmation.
- Reduced-effects mode preserves gameplay information.

## 9. Audio/VFX synchronization
All major actions use shared event IDs so animation, particles, audio, camera and HUD trigger from the same gameplay event. Avoid independent timers that drift. Use event queues and deterministic event payloads.

## 10. Acceptance criteria
- No animation state locks player input unintentionally.
- Reloads and weapon swaps cannot desynchronize ammo state.
- VFX pools clean up after scene transitions.
- No runaway particle accumulation.
- Audio events do not duplicate after repeated triggers.
- Boss telegraphs remain readable at all supported quality levels.
- Mobile performance tier preserves essential cues.
- All major animations and VFX have documented ownership and provenance.
