# 01 — Master Game Design Specification (GDD)

## 1. Product definition

**Title:** NULL//PULSE: THE LAST MACHINE  
**Studio:** Blizzard Game Studio  
**Creative principle:** a distinctive science-fiction action experience built around the approved UNIT-Ø / NEXUS-09 and NULL INTELLIGENCE canon.  
**Status:** production specification; approved story and mechanics remain governed by the canon register.

The final game must feel like a complete authored product, not a technology demo, generic sci-fi template or collection of disconnected arenas.

## 2. Design pillars

1. **Identity before spectacle:** every region, machine, faction, interface and sound must belong to the same recognizable world.
2. **Readable intensity:** combat and danger may be visually rich, but the player must always understand threats, objectives, damage and available actions.
3. **Meaningful machine fiction:** machines, terminals, architecture, weapons, props and UI should communicate function and history through design.
4. **Tactile responsiveness:** every input receives immediate visual, audio and animation feedback.
5. **Narrative continuity:** all six approved acts and five approved regions must remain coherent and connected.
6. **Mobile-aware engineering:** scalable quality without stripping the game's identity from the low-end profile.
7. **Cumulative evolution:** each release expands the same game, not a replacement branch with incompatible saves.

## 3. Player experience targets

- The player understands the immediate objective without hunting through menus.
- The player can distinguish allies, neutral systems, hazards and enemies at a glance.
- Interactions have clear focus, range, progress and completion states.
- The game communicates why a mission begins, what changed and what the player earned.
- The player can pause, resume, adjust controls and recover from interruption.
- Death/failure and mission restart flows are clear, fair and narratively consistent.
- The player can review unlocked records and progress without losing the current mission context.

## 4. Core loop framework

Use the exact approved GDD mechanics as the source for the verbs and order. The production loop must be expressed as observable player actions:

**Prepare → enter approved mission/region → navigate and read the environment → engage with approved systems → complete objective → resolve encounter → receive results → update progression/save → unlock the next approved content.**

Do not force crafting, loot rarity, skill trees, base-building, open-world traversal, stealth, survival meters or multiplayer into the game unless the approved GDD explicitly contains them. These are not automatic requirements.

## 5. World and narrative implementation

### 5.1 Five-region structure

Create a data-driven region framework with five region records. Each record must support:

- Official name and canon ID.
- Region summary and narrative role.
- Biome/material/lighting profile.
- Traversal and combat rules.
- Landmark list.
- Mission and encounter references.
- Enemy/faction presence.
- Environmental storytelling objects.
- Audio ambience and music state.
- Streaming boundaries and performance budget.
- Collectible/archive references if approved.
- Region-specific UI accent and map legend.

Until official names and properties are available, use neutral IDs `REGION_01` through `REGION_05`. Do not expose these IDs as final player-facing names.

### 5.2 Six-act structure

Create six act records with:

- Official title and sequence.
- Opening state and closing state.
- Narrative objective.
- Mission sequence.
- Character presence.
- Region references.
- Boss/major encounter reference.
- Cinematic and dialogue triggers.
- Unlock conditions.
- Save checkpoint and recovery state.
- Music/ambience state.
- Ending/transition rules.

Use `ACT_01` through `ACT_06` as internal identifiers only until exact approved names are available. Do not invent act titles, plot events or endings.

### 5.3 Narrative delivery

Support:
- In-engine dialogue with speaker identity and subtitle timing.
- Optional subtitle background and size settings.
- Skippable cinematics only where story-critical state is still applied correctly.
- Mission briefing and debrief screens.
- Environmental narrative objects with inspect state.
- Recap logs to help players resume after a break.
- Localization-ready string tables, not text baked into textures.

### 5.4 Factions, bosses and character records

All canon entities must be imported from approved data sheets. Each record supports name, ID, biography, affiliation, visual references, rig, animation set, dialogue set, gameplay role, AI profile, mission links, VFX/audio references and unlock state. Boss records additionally support arena, phases, telegraphs, vulnerability windows, transitions and post-encounter state.

## 6. Gameplay systems framework

Only activate systems that are present in the approved GDD/TDD. For each active system, provide a complete specification:

- Player input and rebinding.
- State machine and transition conditions.
- Success/failure conditions.
- Timing, cooldown and resource rules.
- Camera response.
- Animation state and cancel rules.
- VFX and audio feedback.
- HUD representation.
- AI interactions.
- Save/persistence rules.
- Accessibility settings.
- Performance budget.
- Automated acceptance tests.

### 6.1 Combat readability

- Distinguish player, friendly, hostile, boss, interactable and environmental hazard states.
- Use silhouette, animation, material response, audio and iconography together; never rely on color alone.
- Provide a readable anticipation phase before major enemy actions.
- Use consistent hit confirmation, damage feedback and cooldown feedback.
- Avoid screen shake that obscures aim or causes discomfort; expose intensity settings.
- Make boss phase changes unmistakable through animation, arena state, sound and HUD.

### 6.2 Interaction framework

Every interactable has:
- Idle, nearby, focused, unavailable, in-progress, completed and failed states.
- A clear interaction label and input glyph.
- Range and line-of-sight rules.
- Hold/tap behavior defined per interaction.
- Progress indicator for hold actions.
- Cancel and interruption behavior.
- Audio and visual confirmation.
- Accessibility alternative where timing or dexterity is required.

### 6.3 Progression and rewards

Implement the exact progression from the approved GDD. The data architecture must support unlocks, mission completion, records, collectibles and player options without assuming a new economy. No pay-to-win, gambling mechanics, loot-box gambling, deceptive timers or pressure monetization.

## 7. Game modes and session flow

Do not invent additional modes. Implement the modes present in the approved GDD. The common shell must support:
- Continue.
- New game / approved start flow.
- Mission or chapter selection if present.
- Settings.
- Credits.
- Save selection if multiple slots are part of canon.
- Pause and resume.
- Results and progression summary.
- Error recovery and return-to-title.

## 8. Difficulty and fairness

- Difficulty changes must be explicit and understandable.
- Avoid unavoidable damage chains and invisible attack states.
- Boss telegraphs must be consistent and learnable.
- Checkpoints must prevent long repeated sections after a failure.
- The game must never trap the player in an unwinnable state because of a missed item, interrupted save or sequence trigger.
- Accessibility options must not silently alter narrative flags.

## 9. Tutorial and onboarding

Build a contextual onboarding system that teaches only mechanics actually present in the approved design:
1. Movement and camera.
2. Basic interaction.
3. Core approved action/combat loop.
4. Objective tracking.
5. Recovery, pause and settings.
6. Mission result and save confirmation.

Each lesson must be short, skippable where safe, replayable from a help menu and stored as a completion flag. Do not stack multiple instructions over active combat.

## 10. Save and continuity

- Autosave at safe checkpoints and major progression transitions.
- Manual save only where approved.
- Show a visible save indicator without blocking input unnecessarily.
- Use atomic writes and backup of the previous valid save.
- Store version, schema, act, region, mission, checkpoint, inventory/progression flags and accessibility preferences separately.
- Recover gracefully from interrupted writes.
- Never reset existing progress during a content update.

## 11. Acceptance criteria

A playable release is not complete unless:
- The complete V1 scope defined from the approved GDD is playable from start to finish.
- All six acts and five regions are represented according to approved canon.
- All approved core systems are implemented, not merely displayed.
- No critical mission can softlock.
- Save/load survives app restart.
- Menus, pause, controls, subtitles and audio settings function.
- The game has final-quality art assets for the V1 scope, not primitive stand-ins.
- All content has asset provenance and rights records.
- Automated tests, smoke tests and release checks pass.
