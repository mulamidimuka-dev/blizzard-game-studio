# 02. ECLIPSE PROTOCOL | UX/UI & INTERFACE BIBLE
## Premium tactical sci-fi interface, original visual identity

## 1. Reference policy
Snowbreak: Containment Zone is a reference for high-level qualities: premium character presentation, clear information hierarchy, layered mission / equipment navigation, polished tactical HUD, cinematic transitions and cohesive menu-to-game flow. Eclipse Protocol must create original composition, typography, iconography, motion language, sound, colors and component design. No direct tracing, screenshots-as-layout, copied icons or replicated branded assets.

## 2. Original identity: ECLIPSE / HELIOS visual grammar
Working design direction:
- Base surfaces: deep graphite, blue-black and smoked titanium.
- Primary information: cool ice-cyan / pale silver.
- HELIOS authority layer: restrained warm amber.
- NULL anomaly warning: controlled violet / ultraviolet.
- Critical threat: red-orange, reserved for urgent combat states.
- Success / stable state: muted mint or white-cyan.
- Text: high-legibility neutral sans-serif, with a distinct condensed display face for labels and numeric telemetry.
- Shapes: clipped corners, offset rails, thin technical rules, asymmetric panels, restrained circular reticles and layered glass.
- Motif: an interrupted eclipse ring, split horizon line and three-point squad marker.
- Avoid generic neon overload. Use luminous accents only to communicate state or hierarchy.

Color tokens (working values; final contrast testing required):
- EP-INK-950 #070B12
- EP-INK-900 #0C1420
- EP-SURFACE-800 #172332
- EP-SURFACE-700 #223244
- EP-ICE-500 #72D9E8
- EP-ICE-200 #C9F5FA
- EP-HELIOS-500 #E7B65A
- EP-NULL-500 #A68BFF
- EP-ALERT-500 #FF654F
- EP-STABLE-500 #7DD6B0
- EP-TEXT-100 #EDF5F8
- EP-TEXT-300 #A9BBC6
- EP-DISABLED #63717C

## 3. Layout rules
- 8-point spacing grid.
- 4 / 8 / 12 / 16 / 24 / 32 / 48 / 64 spacing tokens.
- Panels use consistent safe margins and alignment rails.
- Primary action always has a visually dominant location.
- Secondary actions remain visually subordinate.
- Critical information must not rely on color alone.
- Use short labels and consistent terminology.
- Never place text over high-frequency moving backgrounds without a scrim.
- Respect camera safe zones and mobile notches / system bars.
- Keep touch targets comfortably large; target at least 48 dp for primary touch controls.
- On narrow screens, convert multi-column information into stacked panels instead of shrinking text below readability.

## 4. Global navigation architecture
Main navigation groups:
1. COMMAND / hub.
2. OPERATIONS / mission selection.
3. OPERATORS / roster and character detail.
4. ARMORY / weapons and equipment.
5. INTEL / codex, reports and narrative records.
6. PROGRESSION / operator and system advancement.
7. SETTINGS / accessibility, controls, graphics, audio and account-local options.

The exact menu labels may follow the approved source LOTs. This taxonomy is the expanded navigation model, not permission to remove an existing approved screen.

## 5. Screen inventory and exact responsibilities
### 5.1 Boot / startup
- Studio mark and game mark with controlled timing.
- Shader / asset prewarm state.
- Progress indicator with truthful phase labels.
- Recovery from failed asset load.
- Offline state where applicable.
- No fake percentage movement; progress must map to actual loading stages.

### 5.2 Title / authentication / continue
- Cinematic background scene with a static low-cost fallback.
- Continue, New Operation, Settings, Credits and Exit / Back as platform-appropriate.
- Save slot and last-operation summary.
- If save data is missing or corrupt, show recovery choices without deleting automatically.

### 5.3 Main command hub
- Central 3D scene or premium rendered backdrop.
- Current operation and next narrative objective.
- Three operator portraits / squad status.
- Direct entry to operations, operators, armory and intel.
- Contextual notifications with priority ordering.
- Ambient operators and environment animation must never obstruct navigation.

### 5.4 Operator roster
- Grid / list with role, rarity or classification only if approved, level and availability.
- Filters: role, weapon, element / layer if canon supports it, owned / locked.
- Search and sort.
- Compare mode.
- Clear locked state and unlock source.
- No hidden stats: show concise values and explain derived stats.

### 5.5 Operator detail
- Full-body 3D viewer with rotate, zoom and reset.
- Idle animation selection.
- Outfit / cosmetic viewer where supported.
- Role, story summary, ability set, weapon, stats and synergy.
- Ability preview with camera framing and reduced-effects option.
- Skill upgrade state and cost.
- Audio / voice sample only after user interaction.
- Preview must not start loud audio automatically.

### 5.6 Operations / mission board
- Zone map with region identity and anomaly activity.
- Mission cards with objective, threat class, recommended squad and reward preview.
- Mission detail includes briefing, intel, environmental hazard, enemy families and objective phases.
- Difficulty and modifiers clearly separated.
- Locked missions explain prerequisite.
- No deceptive reward presentation.

### 5.7 Armory / loadout
- Weapon carousel or grid.
- 3D weapon inspection.
- Weapon stats, firing mode, ammo / resource rules and handling traits.
- Attachment slots only if supported by approved mechanics.
- Compare before equip.
- Save / cancel states.
- Invalid or incompatible loadout explanation.

### 5.8 Equipment / modules
- Slots, rarity or tier only if canonical.
- Stat deltas shown with clear before/after values.
- Set bonuses and synergy rules explained.
- No invisible stat changes.
- Confirmation for destructive or irreversible operations.

### 5.9 Intel / codex
- Regions, threats, operators, event timeline, recovered files and mission records.
- Read status and unlock condition.
- Search and filter.
- Long text uses readable line length and paragraph spacing.
- Lore spoiler warnings when needed.

### 5.10 Results / debrief
- Mission success / failure with clear state.
- Objective completion.
- Squad performance.
- Rewards and unlocks.
- New intel.
- Retry, return to hub and continue.
- Do not force a long results animation after repeated farming runs; allow skip.

### 5.11 Settings
- Graphics: quality preset, resolution scale, shadows, effects, post-processing, frame cap.
- Controls: touch layout, sensitivity, inversion, remapping where supported.
- Audio: master, music, SFX, dialogue, UI, dynamic range.
- Accessibility: subtitles, color assistance, reduced motion, camera shake, flash reduction, VFX density.
- Language.
- Data / save management.
- Restore defaults with confirmation.

## 6. Combat HUD
### Primary arrangement
- Upper-left: player / active operator health, shield or armor only if canonical, operator identity and critical status.
- Upper-center: mission objective, phase and timer only when relevant.
- Upper-right: squad status, threat / encounter indicator and minimap only if approved.
- Lower-right: ability cluster, cooldowns and ultimate / layer state.
- Lower-center: weapon, ammo, reload and interaction / swap affordance.
- Lower-left: movement zone and contextual squad command.
- Center: reticle, hit confirmation and target telegraph.

### HUD behavior
- Contextual fade when not needed.
- No HUD element may obscure a boss telegraph.
- Low-health state uses animation, sound and icon in addition to color.
- Ability cooldown must be numerically or visually legible.
- Damage direction indicator must not imply an incorrect source.
- Mobile controls must avoid accidental overlap with system gestures.
- Allow HUD scale, opacity and left-handed layout adjustments.

## 7. Component states
Every interactive component defines:
- Default.
- Focused.
- Hover (desktop only).
- Pressed.
- Selected.
- Disabled.
- Loading.
- Success.
- Warning.
- Error.
- Unavailable / locked.
- Keyboard focus-visible.
- Touch feedback.

State transitions must be consistent and must not depend on color alone.

## 8. Motion language and timing
- Micro interaction: 100–160 ms.
- Button press: 80–120 ms down, 100–160 ms release.
- Panel reveal: 180–280 ms.
- Screen transition: 280–450 ms.
- Character showcase transition: 450–750 ms.
- Major cinematic transition: 700–1200 ms, skippable where appropriate.
These are initial tuning ranges, not rigid universal constants. Use easing curves with gentle acceleration and deceleration. Avoid overshoot on critical controls.

## 9. Signature UI effects
- Eclipse ring reveal around active selection.
- Fine scanline sweep only on data panels, never across all text continuously.
- Holographic depth parallax tied to pointer / device motion only when safe.
- Data packet pulses along panel rails.
- Subtle glass refraction on major transitions.
- Threat alert uses a short pulse and distinct audio cue.
- Selected operator panel can synchronize a tiny light pulse with idle breathing.
- UI glitch is reserved for narrative/anomaly moments, never used as constant decoration.
- All effects have reduced-motion and low-performance alternatives.

## 10. Responsive rules
- Desktop: expanded multi-panel composition, keyboard navigation and mouse focus.
- Mobile landscape: combat-first HUD, thumb-safe controls and limited overlays.
- Mobile portrait: menus and management screens adapt to vertical scrolling; combat portrait mode only if explicitly supported by approved design.
- Scale typography with clamp-like responsive tokens, but preserve minimum readable sizes.
- Use safe-area insets and test 720x1600 and smaller widths.
- Avoid hover-only functionality.

## 11. UX acceptance criteria
- Every screen has a documented entry point and exit route.
- No dead buttons.
- Back navigation returns to the correct parent.
- Selection state persists where expected.
- Loading and failure states are visible.
- All key functions are reachable by touch.
- Text remains readable at target device resolution.
- Combat HUD never hides critical enemy telegraphs.
- UI animation remains smooth under the selected device performance profile.
- Keyboard and screen-reader semantics are added where platform supports them.
