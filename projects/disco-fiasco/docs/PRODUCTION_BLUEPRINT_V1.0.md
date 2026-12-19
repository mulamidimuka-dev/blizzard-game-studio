**Status:** DOCUMENTED / PROPOSED BASELINE. Planning decisions are recommendations, not user-approved locks.

## 1. Production reality

The full vision (7 civilizations, 40 heroes, 16 modes, 15 mechas, 20 bosses, online social systems and multiple racing disciplines) is a long-term live game, not a realistic first release for a small phone-first team. Do not attempt all systems simultaneously.

## 2. Recommended first vertical slice

Purpose: prove visual identity, mobile performance and the four pillars (combat, exploration, racing, music) before expanding.

- One polished district in **KINSHASA GOLD** as the initial test environment.
- One playable hero: **DOMINIC-01** (existing concept) plus one enemy archetype and one elite encounter.
- One primary weapon family and a small skill kit.
- One compact PvE mission with clear start/objective/boss-or-elite/end/reward.
- One short **Disco Circuit** track and one starter vehicle.
- One safe hub/menu flow, one hero progression path and local settings/save.
- Original music loop with at least two adaptive intensity states.
- No live multiplayer, BR, persistent social hub or full open world in this first slice.

This is a proposed feasibility scope, not a deletion of the larger vision.

## 3. Expansion order

A. Feasibility and mobile benchmark.
B. Core controller/combat loop.
C. One district and mission loop.
D. Racing handling and track loop.
E. Music director and original audio.
F. Save/progression and UX integration.
G. Mecha proof-of-fun.
H. Small co-op/arena network prototype only after client performance and server budget review.
I. Additional civilizations/modes as separately budgeted content drops.

## 4. Workstreams

- Game design/narrative: rules, content, balance, mission and hero specs.
- Client engineering: engine, gameplay, UI, streaming, save and performance.
- Backend engineering: identity, authoritative progression, sessions, moderation and operations.
- Art: character, environment, vehicle, mecha, animation, VFX and UI assets.
- Audio/music: composition, recording, implementation and rights.
- QA: automation, gameplay, device, network, accessibility and regression.
- Release/operations: builds, distribution, analytics, support, privacy and incident handling.

## 5. Dependency map

Visual and gameplay feasibility precede asset-volume commitments. Controller precedes combat tuning. Vehicle physics precedes race content. Audio middleware/director precedes large soundtrack integration. Backend choice precedes online mode implementation. Moderation/privacy design precedes player communication or UGC. Performance budgets precede final asset production.

## 6. Milestones and exit gates

M0 documentation baseline: GDD/TDD/support specs reviewed.
M1 feasibility: engine/renderer decision backed by target-phone profiling.
M2 movement: stable controller, camera and touch layout.
M3 combat: weapon, enemy, hit feedback and skill loop.
M4 district: one traversable environment with interaction and streaming.
M5 racing: one vehicle, one track, checkpoint/timing and handling acceptance.
M6 audio: adaptive layers, mix and rights register.
M7 vertical slice: all pillars connected through a coherent loop.
M8 expansion decision: scope/cost/team/backend reviewed before online or content scale-up.

Each gate needs evidence, build identifier, test report and unresolved defects.

## 7. Risk register

Scope inflation; art asset volume; engine/render mismatch; device thermal/memory constraints; online hosting costs; moderation workload; music licensing; localization; save corruption; accessibility gaps; monetization/regulatory obligations. Mitigations: phase gates, early device tests, asset provenance, server cost model, staged social features and transparent economy.

## 8. Recommended project governance

Maintain a single decision register with fields: ID, decision, rationale, status (PROPOSED/APPROVED/LOCKED/REPLACED), date, source, impact and owner. Maintain separate asset, risk, defect and release registers. Never silently convert a proposal into a locked decision.

## 9. Open decisions to resolve before full production

- Minimum Android version/device class and performance target.
- Engine/renderer after benchmark.
- Offline-first versus account-required launch.
- Initial playable content scope.
- Multiplayer launch requirement and hosting budget.
- Backend provider, region and operating cost.
- Monetization model and age/rating target.
- Localization languages and voice-over scope.
- Asset sourcing budget and production capacity.
- Final game title/trademark/domain clearance.
- Distribution route and signing ownership.

## 10. Current project status

GDD V1.0 and TDD V1.0: DOCUMENTED. UX/UI, Art, Audio and this production blueprint are now separately specified. No game code/assets, runtime build, APK or test results are claimed by these documents.