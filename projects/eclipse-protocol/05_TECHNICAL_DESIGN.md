# 05. ECLIPSE PROTOCOL | TECHNICAL DESIGN DOCUMENT
## Architecture, runtime, data and performance

## 1. Decision status
The original TDD identifies TypeScript / JavaScript, HTML / CSS, WebGL2, IndexedDB, GLB / glTF and Web Audio. Babylon.js was envisaged as a candidate, not selected as final engine. LOT 001 benchmark protocol is approved, but the physical benchmark is pending. Do not declare an engine selected until the benchmark report is complete.

## 2. Platform targets
- Primary initial target: Android Chrome / WebGL2.
- Primary physical test device: Tecno Spark 40, Android 15, 4 GB RAM.
- Desktop browser support: development and comparison target.
- WebGPU: optional enhancement only where available and validated.
- Offline solo behavior and local save support follow original concept.
- Wi-Fi LAN mode only if explicitly included in approved architecture / LOTs; preserve its existing requirements rather than silently adding online services.

## 3. Proposed modular architecture
Separate modules by domain:
- app-shell: boot, routing, settings and lifecycle.
- world-runtime: scenes, streaming, environment and navigation.
- camera-runtime: third-person camera, aim, collision and camera modes.
- character-runtime: operator rigs, animation graphs and state.
- squad-runtime: three-operator state, switching, AI and formation.
- combat-runtime: weapons, damage, status, targeting and combat events.
- ability-runtime: tactical abilities and ultimate / layer systems.
- enemy-runtime: NULLBORN behavior and encounter orchestration.
- mission-runtime: objectives, checkpoints, extraction and results.
- ui-runtime: screen navigation, HUD, input focus and transitions.
- vfx-runtime: pooled effects and quality tiers.
- audio-runtime: spatial sound, event routing and adaptive music.
- progression-runtime: unlocks, upgrades and rewards.
- save-runtime: schema, migrations, backup and recovery.
- telemetry-runtime: local diagnostics and opt-in performance logs.
- platform-runtime: touch, keyboard, gamepad and browser lifecycle.

Use event-driven interfaces with explicit ownership. Avoid circular imports and global mutable state.

## 4. Rendering and asset pipeline
- WebGL2 baseline.
- WebGPU path optional and feature-detected.
- GLB / glTF for character, environment and prop delivery where suitable.
- Texture compression and mipmaps.
- Material variants and shared atlases.
- Instancing for repeated props and microfauna.
- Frustum, occlusion and distance culling.
- LOD / impostor system.
- Asynchronous loading and staged asset prewarm.
- Scene streaming by mission segment.
- No synchronous loading of large asset packs on the main thread.
- Shader compilation warm-up for critical combat materials.
- Fallback materials for unsupported GPU features.

## 5. Performance profiles
Define at least four profiles: HIGH, BALANCED, PERFORMANCE and EMERGENCY.
Each profile controls:
- Internal render scale.
- Frame cap.
- Shadow quality / distance.
- Dynamic light count.
- Post-processing.
- Particle budgets.
- Texture resolution.
- LOD distances.
- Animation update frequency.
- Crowd / microfauna count.
- Audio voice count.
- Streaming concurrency.
- Memory ceiling.

The profile manager should monitor frame time, memory pressure, device capability and sustained thermal behavior. Change settings gradually and avoid rapid oscillation. Never disable essential enemy telegraphs, hit feedback or objective cues.

## 6. Input abstraction
Provide a single action map independent of device:
- Move.
- Look.
- Aim.
- Fire.
- Reload.
- Interact.
- Evade / traversal action where canon supports it.
- Operator ability.
- Ultimate / layer action.
- Switch operator.
- Open mission / pause menu.
- Squad command / ping if included.

Touch, keyboard and gamepad adapters map to the same actions. Support remapping where practical. Resolve pointer capture, touch cancellation, focus loss and browser pause safely.

## 7. Save data
IndexedDB local persistence with:
- Versioned schema.
- Atomic write pattern.
- Migration path.
- Checksum / integrity metadata.
- Last-known-good snapshot.
- Recovery path for corrupt or interrupted writes.
- Explicit save boundaries.
- No secret or credential storage.
- Local export / import only if included in approved scope.

Save profile, campaign state, unlocked content, operator progression, inventory, settings, mission completion and codex state. Avoid storing derived values when they can be recomputed safely.

## 8. Combat architecture
Use deterministic gameplay events for:
- Fire request.
- Hit resolution.
- Damage application.
- Status application / removal.
- Ability activation.
- Cooldown start / finish.
- Operator switch.
- Enemy phase transition.
- Objective progress.
- Mission completion.

Damage pipeline order must be explicit: validation, source attribution, hit zone, resistance / mitigation, status modifiers, final damage, feedback event, persistence / telemetry. Exact formulas are sourced from approved LOTs and balancing sheets.

## 9. AI architecture
Squad AI:
- Follow / hold / regroup.
- Maintain formation.
- Avoid player camera obstruction.
- Respond to tactical markers.
- Respect mission boundaries.
- Recover from navigation failure.
- Avoid friendly fire and collision griefing.

Enemy AI:
- Perception.
- Investigation.
- Threat selection.
- Telegraph.
- Attack.
- Recovery.
- Reposition.
- Phase logic.
- Encounter director constraints.

AI update rates should be distance- and importance-based. Use deterministic state transitions for reproducible tests.

## 10. UI implementation
- Data-driven screen definitions.
- Reusable component library.
- Central theme tokens.
- Input focus manager.
- Navigation stack.
- Modal / overlay manager.
- Accessibility settings.
- Responsive breakpoints.
- Localization keys, never hardcoded user-facing text in logic.
- Reduced-motion switch.
- UI event sounds routed through audio manager.

## 11. Security and privacy
- No hardcoded secrets.
- No external analytics by default.
- Validate imported save data.
- Sanitize user-generated text if any.
- Avoid unnecessary network permissions.
- Provide transparent offline / online state.
- Do not transmit gameplay or personal data without explicit product scope and disclosure.

## 12. Testing architecture
- Unit tests for damage, cooldown, save schema, mission state and input mapping.
- Integration tests for squad switching, ability activation, objective state and save/load.
- Browser smoke tests for boot, menu navigation, mission start and pause.
- Performance tests with fixed scenes and repeatable workload.
- Device tests on real Android hardware.
- Visual regression for critical UI screens.
- Accessibility checks for contrast, focus and touch target size.

## 13. Engine benchmark gate
Compare Unity, Unreal and Godot only as prescribed by LOT 001, using the same controlled test scene and equivalent feature workload. Required evidence includes real Android builds, device measurements, three repeated runs and a thermal session. Record:
- Build size.
- Cold / warm load.
- Average, median and 1% low frame rate.
- Frame-time distribution.
- Peak and sustained memory.
- Thermal behavior.
- Battery / power proxy if available.
- Crash / hang rate.
- Shader compile behavior.
- Asset pipeline productivity.
- UI responsiveness.
- VFX / animation scalability.
- Offline packaging and save behavior.

No engine is selected until the measured report is reviewed against the approved decision criteria. A simulated browser benchmark is not a substitute for a physical Android benchmark.

## 14. Technical acceptance
- Stable boot and scene lifecycle.
- No unhandled errors in critical flows.
- No corrupted save after interruption tests.
- No persistent resource leaks across mission reloads.
- No input deadlocks after focus loss.
- All quality tiers preserve gameplay-critical cues.
- Asset provenance and dependency versions recorded.
- Engine selection evidence attached to LOT 001 result.
