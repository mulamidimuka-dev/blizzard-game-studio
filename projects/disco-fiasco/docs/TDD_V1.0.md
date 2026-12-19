## TECHNICAL DESIGN DOCUMENT — V1.0

**Status:** DOCUMENTED, technical proposal for review. Not yet APPROVED / LOCKED.
**Project status:** CONCEPT / DESIGN. No code, assets, build, deployment, tests or device validation are claimed.
**Primary target:** Android; reference device profile: Tecno Spark 40, Android 15, 4 GB RAM, 720×1600.

## 1. Technical objectives

Support third-person combat, hero progression, streamed world regions, racing, mecha, adaptive music, social hubs, co-op/competitive online play, safe account systems and reproducible Android builds. Architecture must allow a small vertical slice to ship without implementing the entire multiverse.

## 2. Proposed technology

**Provisional client recommendation: Godot 4.x**, with renderer and settings selected only after a representative mobile benchmark. It offers a modular scene/resource workflow and Android export path, but this is not a final engine lock. If the visual target cannot be reached within memory, thermal and frame-time limits, revise scope or reassess the engine before large-scale content production.

**Backend:** server-authoritative services for identity, progression, inventory, matchmaking, results, social features and events. Provider, hosting regions and costs remain undecided. No service is represented as provisioned.

## 3. High-level architecture

**Client layers**

1. Presentation: scenes, UI, camera, animation, VFX and audio.
2. Gameplay: movement, combat, weapons, abilities, racing, mecha and missions.
3. Domain/state: profile, hero data, progression, inventory, quests and world state.
4. Online adapter: auth, matchmaking, sessions, replication and reconnect.
5. Persistence cache: local settings and safe temporary state.
6. Platform layer: Android lifecycle, input, permissions, audio focus, connectivity and diagnostics.

**Server services**

- Identity/session.
- Player profile/progression.
- Inventory/reward validation.
- Matchmaking/party.
- Dedicated authoritative match simulation where required.
- Race result validation/leaderboards.
- Social/club/moderation.
- Live event/configuration.
- Telemetry/audit.

The client may predict presentation and local movement for responsiveness, but must not authoritatively award premium currency, competitive results, inventory or progression.

## 4. Runtime module boundaries

| Module | Responsibility |
| --- | --- |
| Core | bootstrap, config, service registry, event bus |
| Input | touch/controller abstraction and remapping |
| Character | locomotion, traversal and camera hooks |
| Combat | weapons, damage requests, abilities and cooldowns |
| Hero | hero definitions, loadouts and growth |
| AI | navigation, perception, behavior and encounters |
| World | region streaming, interactions and world state |
| Mission | objectives, rewards and mission state |
| Racing | vehicle physics, tracks, rules and results |
| Mecha | frames, modules, transformation and pilot linkage |
| Audio | adaptive music, spatial audio and mixing |
| UI | HUD, menus, accessibility and navigation |
| Online | auth, party, matchmaking, replication and reconnect |
| Social | clubs, presence, moderation and player controls |
| Save | local cache and server synchronization |
| Telemetry | performance/gameplay metrics with consent |

Use typed interfaces and domain events rather than fragile direct scene references.

## 5. Scene and world architecture

Scenes: boot, authentication/profile, main hub, civilization regions, missions/arenas, racing tracks, mecha encounters, social venues and results.

**World streaming:** divide large worlds into cells or bounded regions; load near the player and likely travel direction; unload distant content safely; separate persistent world state from transient scene objects; use frustum/occlusion culling, LODs and impostors where useful. Do not load all seven civilizations into memory. A seamless global world is not assumed; region-based travel is the safer initial mobile design.

## 6. Rendering and performance

PBR materials with mobile-conscious texture sizes/compression; baked lighting for static elements where appropriate; limited dynamic lights; GPU particle budgets; LOD chains for characters, creatures, vehicles, mechas and environment assets; sensible material reuse; culling; reduced shadow range/resolution on lower tiers; adaptive resolution and effect scaling after profiling.

**Provisional targets, not verified performance:** aim for sustained 30 FPS on the minimum supported profile. Higher frame-rate modes only on devices that pass sustained tests. Establish memory, download-size, loading and thermal budgets from the vertical slice. Quality tiers: Low (reduced resolution/shadows/particles/lights), Balanced, High (only when hardware headroom is measured). The game must remain playable without maximum settings.

## 7. Controls and camera

Touch layout: left movement stick; right camera swipe; contextual jump/traverse/dodge/interact; attack/aim; ability buttons and ultimate meter. Vehicle and mecha layouts adapt by mode while preserving consistent placement.

Requirements: adjustable button position/size, sensitivity, aim assist, optional user-enabled gyroscope after testing, input buffering, Android back/lifecycle handling and distinct combat/driving/social schemes.

Third-person camera needs collision handling, target framing and mode-specific tuning. Avoid camera shake that obscures aim or causes discomfort.

## 8. Combat implementation

Use explicit character states: grounded, airborne, sprinting, dodging, attacking, stunned, interacting and vehicle/mecha states. Animation is not the source of gameplay truth.

Hero/weapon/ability data should be versioned resources containing IDs/localization keys, damage type/values, cooldowns, costs, durations, ranges, targeting rules, animation/VFX/audio references and upgrade curves.

Centralize hit validation, damage, shields, resistance, crowd control, invulnerability windows and combat logs. Separate local hit presentation from authoritative multiplayer confirmation.

AI uses bounded state machines/behavior trees, perception and navigation budgets. Bosses need phase controllers, telegraph events, arena-state hooks and recovery windows.

## 9. Racing subsystem

Keep vehicle simulation separate from character movement. Components: vehicle controller/handling profiles; wheel, hover, flight or transform adapters; track splines/checkpoints; lap/timing/penalty/finish validation; drift/boost state; collision/reset; AI opponents; optional replay/ghost data; garage customization.

Competitive races require server-validated checkpoints and finish order. Client physics may be predicted for feel, but results must be checked against plausible movement, route and timing. Battle Racing abilities need server-side cooldown/effect validation and anti-cheat checks for speed, teleport and checkpoint manipulation.

## 10. Mecha subsystem

Mecha data includes frame/class, movement profile, mass/handling/energy, weapon sockets, modules, abilities, transformation states, pilot compatibility, animation/VFX/audio references. Use explicit movement modes and transition rules. **Mecha Symphony** is a cooperative state interaction with server validation, cooldowns and clear failure recovery.

## 11. Audio system

Audio manager reacts to civilization/district, exploration, combat, boss phase, race, social/victory, Groove Sync and Superstar Overdrive. Use layered stems or synchronized segments with transition rules. Define priority groups for dialogue, gameplay alerts, UI, music and ambience. Include independent volume controls, subtitles for essential cues and reduced-intensity options.

Every track needs ownership/license status, stems metadata, loop points, sample rate, loudness targets and platform compression settings.

## 12. Multiplayer and networking

Different modes need different network topology: solo exploration/training, small co-op, arena matches, racing sessions and large social/BR modes should not all inherit one untested model.

Principles: server-authoritative outcomes/rewards; client prediction where useful; interpolation/reconciliation for remote entities; interest management; rate limits; message validation; protocol versioning; reconnect flow; region-aware matchmaking and latency display.

**Scale warning:** 40-player BR, 6v6 mecha, persistent social hubs and cross-world live events require dedicated capacity, moderation, operations and recurring cost. These are later-stage features, not assumed launch capabilities.

## 13. Data and persistence

Core entities: account/profile; hero ownership/progression/loadouts; inventory/currency/grants; quest/mission state; world unlocks/exploration; vehicles/tuning/racing records; mechas/modules/pilot links; club membership/social preferences; music/cosmetic collections; events and achievements.

Use stable IDs and schema versions. Server records are canonical for account progression and valuable inventory. Local storage is a cache for settings and safe temporary state, never the trusted source for competitive rewards.

Autosave at transaction boundaries; idempotent reward requests; bounded retry/backoff; conflict resolution for offline/online state; schema migration tests. Never log secrets or auth tokens.

## 14. Security, privacy and player safety

TLS; secure platform token storage; server validation of currency/inventory/rewards/match results; rate limiting and anti-replay; least-privilege credentials; no hardcoded secrets; data minimization/retention policy; account deletion/export process as applicable; report/block/mute; moderation for names/text/voice/UGC; privacy-conscious telemetry and consent; age-appropriate communication defaults.

Voice chat and unrestricted user-generated music are not assumed for the first release. If introduced later, they need dedicated moderation, privacy and abuse-response design.

## 15. Backend API boundaries

Typed client service interfaces for authentication/session, profile, inventory/progression, missions, matchmaking/party, match session/results, race sessions/results, clubs/social, events/configuration and telemetry.

Every request requires schema validation, versioning, timeout behavior, retry policy and error mapping. API contract and provider remain undecided until backend selection.

## 16. Build, repository and CI/CD

Proposed repository:

- /game — engine project/runtime.
- /assets — source assets or managed references.
- /data — hero, weapon, vehicle, mecha, mission and localization data.
- /docs — GDD, TDD, UX, art/audio bibles, QA and release notes.
- /tools — import, validation and packaging scripts.
- /.github/workflows — CI and Android export.

Use Git LFS or deliberate asset storage for large binaries; record checksums and provenance; exclude generated caches and secrets.

CI: formatting/static checks; schema/data validation; missing asset checks; import/resource checks; unit tests; headless smoke tests where supported; Android export; APK existence/non-empty/package/version verification; SHA-256 and artifact upload; retain logs/run ID.

Pin engine, export templates, JDK, Android SDK/build-tools and dependencies. Signing credentials belong in secure CI secrets supplied by the owner. Label debug APKs accurately.

## 17. QA and acceptance strategy

Test layers:

1. Unit: damage, cooldowns, progression, race scoring, reward validation and parsing.
2. Integration: save/load, mission completion, inventory grants, matchmaking, reconnect and event transitions.
3. Gameplay smoke: boot, profile flow, enter region, move, fight, finish mission, race and return to hub.
4. Network: latency, packet loss, disconnect/reconnect, duplicate requests and invalid result rejection.
5. Performance: frame-time distribution, memory, thermal behavior, loading, streaming and long sessions.
6. Compatibility: screen sizes, Android versions, touch layouts, audio focus and lifecycle interruptions.
7. Security: authorization, tampered requests, rate limits and sensitive-data handling.
8. Regression: repeat core flows after significant changes.

Reference test device: Tecno Spark 40, Android 15, 4 GB RAM, 720×1600. Add low/mid/high Android devices after minimum requirements are chosen. Desktop editor/CI success does not prove mobile performance.

Acceptance gates: no blocker crash in smoke path; no duplicate rewards; no critical save corruption during interruption tests; performance within agreed frame/memory budgets; network modes pass reconnect/result validation; APK package/version/checksum verified. A test only passes after it has actually run and been recorded.

## 18. Technical milestones

| Gate | Deliverable | Exit evidence |
| --- | --- | --- |
| T0 Feasibility | representative mobile scene | engine/renderer, frame time, memory and thermal profile measured |
| T1 Controller | one hero, camera, touch | responsive movement and Android smoke test |
| T2 Combat | one weapon, enemy and ability loop | combat state/hit logic tested |
| T3 World | one small district | streaming and memory behavior measured |
| T4 Racing | one vehicle and track | handling, checkpoints and timing verified |
| T5 Mecha | one frame and encounter | transitions and mobile performance checked |
| T6 Online | account/profile and one small session | authority, reconnect and security checks |
| T7 Vertical slice | polished combined experience | acceptance checklist passes |
| T8 Expansion | further regions/modes/content | each new system passes its own QA/performance gate |

Schedules, team size and budget cannot be responsibly estimated until feasibility and scope are approved.

## 19. Risks and mitigations

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Scope too large | unfinished systems | phased scope and vertical-slice gate |
| Mobile hardware limits | poor performance/crashes | early device profiling, LOD, streaming, quality tiers |
| Multiplayer cost | unsustainable operations | defer large modes; load/cost testing |
| Content volume | asset bottleneck | modular pipelines and staged content |
| Racing/combat physics complexity | tuning risk | separate simulation modules |
| Live-service obligations | ongoing support burden | no cadence promise before readiness |
| UGC abuse | player safety/legal risk | moderation and staged rollout |
| Licensing gaps | takedowns/rework | provenance and rights register |
| Engine mismatch | visual target missed | benchmark before engine lock |

## 20. Open technical decisions

Final engine/renderer; backend provider and budget; topology per mode; minimum Android requirements; frame-rate/memory/download/thermal budgets; offline-online boundaries; account provider; voice/UGC policy; asset storage/patch delivery; analytics/crash reporting/retention; localization pipeline; signing and distribution.

## 21. TDD acceptance checklist

- [ ] Engine/renderer backed by target-device benchmark.
- [ ] Client/server responsibilities explicit.
- [ ] Modules and data boundaries documented.
- [ ] Streaming and memory strategy testable.
- [ ] Combat, racing and mecha boundaries defined.
- [ ] Multiplayer authority and reconnect defined.
- [ ] Persistence/schema migration planned.
- [ ] Security, privacy and moderation included.
- [ ] CI produces a verifiable Android artifact.
- [ ] QA includes target-device performance/regression.
- [ ] No unsupported build/test/deployment claim.

**Source:** consolidated user decisions plus clearly labeled engineering recommendations. This TDD remains DOCUMENTED until explicitly approved.