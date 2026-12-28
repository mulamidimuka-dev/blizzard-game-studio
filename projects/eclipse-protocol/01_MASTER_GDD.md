# 01. ECLIPSE PROTOCOL | MASTER GAME DESIGN DOCUMENT
## PLUS ULTRA+ Production Expansion

## 1. Product definition
Eclipse Protocol is a third-person tactical science-fiction action RPG / hero-shooter. It combines squad-based operator combat, mission-driven exploration, narrative progression, anomaly investigation and a layered power system. The setting is 2189, after the global ECLIPSE event.

### Core fantasy
The player is an operative coordinating a three-member field squad under the ECLIPSE unit and HELIOS DIRECTIVE, entering hostile anomaly zones, confronting NULLBORN entities, extracting intelligence and uncovering the truth behind the ECLIPSE event.

### Design pillars
1. Tactical squad mastery: three operators, readable roles, deliberate swaps and complementary abilities.
2. Kinetic third-person combat: responsive movement, readable weapon feedback, purposeful enemy telegraphs and satisfying impact.
3. Anomaly-driven science fiction: each zone has a distinct ecology, architecture, threat profile and narrative mystery.
4. Character attachment: operators have distinct silhouettes, personalities, voices, combat identities and progression.
5. Cinematic clarity: high-impact presentation without hiding gameplay information.
6. Mobile-aware ambition: scalable rendering, compact memory use, touch-first controls and short recovery paths.

## 2. Canon and story frame
- Year: 2189.
- Inciting event: the global ECLIPSE event.
- Global consequence: anomalous phenomena and NULLBORN threats.
- Human response: HELIOS DIRECTIVE and the ECLIPSE unit.
- Player activity: deploy a three-operator squad, complete tactical operations, recover information, survive anomaly conditions and progress through the central narrative.
- ORION: an established system in the project concept. Its exact diegetic role, interface permissions and narrative voice must follow the approved source LOTs.
- The story must preserve mystery. Do not explain the full origin of ECLIPSE or NULLBORN prematurely if the approved campaign structure reserves revelations for later chapters.

### Known regions
**NEW EDEN:** human settlement / operational hub candidate. Establish safe-zone logic, population activity, service spaces and visible signs of post-event adaptation according to the approved lore.

**WHITE VEIL:** anomaly region. Establish low-visibility navigation, environmental storytelling and distinct audio occlusion. Avoid making the whole zone uniformly white; preserve material contrast and navigation readability.

**ABYSS-9:** deep-threat / subterranean or enclosed operation candidate. Use vertical depth, constrained sightlines, industrial scale and oppressive spatial audio where consistent with source LOTs.

**RED FRONTIER:** exposed hostile frontier. Use long sightlines, harsh environmental exposure, damaged infrastructure and tactical cover variation.

**HELIOS ARC:** high-security HELIOS-linked region. Use precise geometry, controlled lighting, access layers and institutional visual language.

**NULL SECTOR:** highest anomaly identity. Use spatial instability and strong navigation anchors. Do not use random visual noise that harms combat readability.

These region descriptions are production proposals; exact geography, mission order and lore must be checked against the approved LOTs.

## 3. Core gameplay loop
1. Receive operation briefing at the hub.
2. Review objective, threat intelligence, recommended roles and environmental modifiers.
3. Select three operators and configure equipment.
4. Deploy into a mission zone.
5. Navigate, investigate, fight, interact and manage squad resources.
6. Complete primary objective and optional tactical objectives.
7. Extract or reach the designated mission resolution.
8. Receive mission results, rewards, narrative intel and progression.
9. Upgrade operators, weapons and squad synergies.
10. Unlock the next operation or narrative beat.

Every loop step must have a clear UI state, save boundary, failure state and return path.

## 4. Squad and operator design
- Active squad size: three operators.
- Every operator requires a readable battlefield role, primary weapon family, mobility profile, defensive option, tactical ability, ultimate ability and team synergy.
- Operator switching must be responsive and must not break animation, targeting, camera or input state.
- The player should understand why an operator is effective against a given threat without requiring hidden spreadsheet knowledge.
- Squad AI must maintain formation, avoid hazards, respond to player pings and recover from navigation failures.
- Operators must not block doors, objective interactables, narrow traversal routes or the player's camera.

### Known names requiring source reconciliation
XERØN VANTIS; DOMINIC-D; VORTAIEL; HENDRICKSEN VLAD; GATLING; GREY; BLIZZ; GLORIOL; VEIL NOCHTAR.
Do not invent their final gender, age, ethnicity, biography, role, faction allegiance or unlock condition if an approved source exists. The Art Bible contains a controlled visual proposal process for gaps.

## 5. Combat model
Combat should communicate state through animation, sound, VFX, HUD and enemy behavior simultaneously.

### Player actions
- Move, sprint, crouch or other locomotion modes only where approved.
- Aim, fire, reload, change weapon and interact.
- Evade / dash / cover actions only according to approved control LOTs.
- Use operator tactical abilities.
- Trigger ultimate abilities.
- Switch between the three active squad members.
- Issue squad commands / pings if included in the approved interaction design.

### Combat layers
Use the approved project layers and terminology exactly. The recovered context references CORE, RUNE, RESONANCE and ECLIPSE layers. Their exact mechanics, resource rules, interactions and balance values must be imported from the approved LOTs rather than guessed. This dossier requires each layer to expose:
- Entry conditions.
- Resource costs and recovery.
- Duration and cooldown.
- Stack / refresh / overwrite rules.
- Damage or utility category.
- Enemy response.
- HUD representation.
- Audio and VFX signature.
- Accessibility and low-effects fallback.
- Test cases and telemetry.

### Weapon handling
Each weapon family must specify: class, role, firing mode, fire cadence, reload type, recoil curve, spread, projectile / hitscan behavior, effective range, weak-point interaction, animation set, audio set, muzzle VFX, impact VFX, UI icon and tuning data. Weapon names and exact family count must come from the approved TDD/GDD/LOTs.

### Enemy combat readability
Every hostile must expose a consistent readable cycle:
- Idle / patrol / investigate.
- Detect / alert.
- Telegraph.
- Attack / pressure.
- Recovery / vulnerability.
- Stagger / disruption if applicable.
- Retreat / reposition / summon if applicable.
- Defeat / death / despawn.
Bosses require phase transitions, distinct telegraphs, arena interactions, recovery windows and clear defeat confirmation.

## 6. NULLBORN threat ecology
NULLBORN must not be one repeated enemy mesh with different colors. Define threat families by silhouette, movement, sensory behavior, attack rhythm, armor, weak points, audio signature and ecological role. Each enemy record includes:
- Codename and threat tier.
- Narrative function.
- Body plan and scale.
- Surface material and damage states.
- Locomotion and traversal.
- Detection model.
- Attack patterns and telegraphs.
- Vulnerability rules.
- Group behavior.
- Encounter placement rules.
- Death / retreat / dissolution behavior.
- Performance budget and LOD rules.

Micro-threats and cybernetic insect-scale organisms may populate selected zones. They must be non-blocking ambient entities unless a mission explicitly promotes them to threat status. They may crawl through floor seams, inspect debris, swarm around anomaly residue, retreat from light or react to nearby heavy impacts. Avoid thousands of independently simulated agents; use instancing, deterministic group motion, distance culling and pooled particles.

## 7. Mission design
Each mission defines:
- Mission ID, title, narrative chapter and zone.
- Briefing and debriefing.
- Primary objective.
- Optional objectives.
- Encounter sequence.
- Navigation graph.
- Environmental modifiers.
- Threat roster.
- Squad restrictions, if any.
- Checkpoints and save boundaries.
- Extraction or mission-complete trigger.
- Failure and retry conditions.
- Reward table.
- Narrative unlocks.
- Accessibility options.
- QA acceptance criteria.

Mission archetypes may include assault, investigation, rescue, escort, containment, extraction, defense and boss operation only where compatible with approved scope. Repetition must be mitigated through different objectives, enemy compositions, environmental states and narrative discoveries.

## 8. World interaction
- Doors, terminals, lifts, switches, barriers, caches and objective devices need explicit interaction affordances.
- Interaction prompts must never overlap critical combat HUD elements.
- Objects must have states: inactive, available, focused, interacting, completed, locked, unavailable, damaged.
- Destructible props must have gameplay purpose or environmental storytelling value.
- Avoid arbitrary interactables that exist only to inflate content count.

## 9. Character progression
Progression categories:
- Operator level / mastery.
- Ability progression.
- Weapon progression.
- Equipment / modules.
- Squad synergy.
- Narrative affinity or trust only if approved.
- Codex / intel collection.
- Cosmetic customization.

Every progression system requires a clear source, cost, reward, cap, reset behavior, persistence key and balancing plan. Do not introduce pay-to-win or predatory monetization assumptions. Any monetization system must remain out of scope unless explicitly approved.

## 10. Hub and social presence
The hub must function as a real navigation space, not a static menu pretending to be 3D. It may contain command center, operator staging, mission planning, equipment access, archives and briefing spaces as supported by approved design. Operators should have subtle idle behavior, gaze targets, breathing, posture shifts and contextual interactions, all cancellable and budgeted.

## 11. Accessibility and comfort
- Full remapping where feasible.
- Adjustable camera sensitivity and inversion.
- Aim assistance options appropriate to platform.
- Adjustable motion blur, camera shake, chromatic aberration and screen flash.
- Subtitle size, background, speaker labels and timing.
- Color-safe threat and status indicators with icons/patterns in addition to hue.
- Reduced VFX mode.
- Hold/toggle options for repeated inputs.
- Touch target sizing and left/right-handed layout options.
- Clear pause, resume and disconnect recovery.

## 12. Content completeness gates
A feature is not complete because it has a menu entry. It must have:
- Functional interaction.
- Persistent state where required.
- Error and empty states.
- Controller / touch support as applicable.
- Audio and visual feedback.
- Localization-ready text.
- Accessibility behavior.
- Performance budget.
- QA coverage.
- Documentation and asset provenance.
