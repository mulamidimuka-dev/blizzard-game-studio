**Status:** DOCUMENTED / PROPOSED BASELINE. Requires user approval before LOCKED. Applies to Android-first design.

## 1. UX goals

- Immediate readability during fast third-person combat and racing.
- One consistent navigation model across seven worlds and all activity families.
- Touch-first, configurable controls; no essential action hidden behind tiny targets.
- Strong visual identity: warm retro-futurist color, restrained neon accents, clear contrast.
- Avoid manipulative engagement loops, pay-to-win and gambling-style rewards.

## 2. Global navigation

Primary hub navigation: **Explore / Heroes / Garage / Mecha / Music / Social / Events / Profile**. A persistent activity launcher opens PvE, arena, racing, training and social destinations. The player always sees current world, selected activity, party state and return-to-hub action.

## 3. Screen inventory

1. Boot / legal / accessibility / loading.
2. Sign-in, guest or local profile decision (final account policy TBD).
3. Main hub: featured activity, world map, daily/weekly objectives, party, event banner.
4. World map: seven civilization nodes, unlock state, recommended activity and travel.
5. World HUD: compass/objective, minimap toggle, interaction prompt, party status.
6. Hero roster: role, origin, owned/locked state, loadout, mastery and story.
7. Hero detail: skills, weapon, passive, ultimate, animation preview and cosmetics.
8. Loadout: weapons, relics, skills and preset slots.
9. Matchmaking/party: mode, region/latency, roles, ready state, cancel and reconnect.
10. Combat HUD: HP/shield, reticle, weapon/ammo, skills/cooldowns, Groove Sync, objective, minimap.
11. Results: outcome, objective contribution, rewards, progression and report/block controls.
12. Garage: vehicle class, handling stats, tuning, paint, parts, track preview.
13. Race HUD: speed, lap, position, checkpoint, boost, timer, route and reset.
14. Mecha hangar: frame, role, modules, pilot, transformation and loadout.
15. Music hub: groups, tracks, albums, playlists, concerts and audio settings.
16. Social spaces: apartment, club, cruise, venue, player card, privacy and moderation.
17. Inventory / progression / achievements.
18. Settings: graphics, controls, audio, accessibility, language, privacy, account.
19. Events / season / reward track (non-randomized presentation).
20. Support, report, block, mute and account data controls.

## 4. Combat HUD rules

- Left lower quadrant: movement stick.
- Right side: camera swipe and contextual action cluster.
- Attack/aim and skill buttons separated by spacing; ultimate is visually distinct.
- Top edge: health/shield and compact objective/party information.
- Reticle center remains unobstructed; damage indicators do not obscure enemies.
- HUD scales for 720×1600 and smaller aspect ratios; support left-handed layout and user resizing.
- Cooldowns use both shape and numeric/visual state, not color alone.

## 5. Racing and mecha HUD

Racing prioritizes route, checkpoint, speed, lap, position and boost. Controls support steering mode selection, sensitivity and optional assist. Mecha mode retains recognizable action placement but adds heat/energy, frame integrity and transform state. Avoid stacking all HUD elements simultaneously.

## 6. Navigation and interaction states

Every screen defines: initial, loading, success, empty, error, offline, locked, confirmation, interrupted and reconnect states. Back navigation must be deterministic. Destructive or paid actions require confirmation and clear cost disclosure.

## 7. Accessibility

Scalable text; subtitle size/background; remappable controls; left-handed mode; independent audio sliders; reduced camera shake; reduced flashing/particle intensity; aim-assist settings; color-vision-safe indicators; hold/toggle options; readable font and contrast; haptic intensity controls. Essential audio cues also have visual indicators.

## 8. UX acceptance tests

- All critical flows reachable in no more than 3 deliberate navigation steps from hub where practical.
- Touch targets and spacing validated on target phone.
- HUD does not overlap notches/system bars or hide objectives.
- Every async action has loading, timeout and retry/cancel behavior.
- Disconnect, purchase confirmation, reward and account flows cannot silently lose state.
- Accessibility settings persist and apply consistently.

## 9. Wireframe package still required

High-fidelity screens, component library, responsive breakpoints, interaction prototypes, icon set and usability test results. This specification defines behavior, not completed UI artwork.