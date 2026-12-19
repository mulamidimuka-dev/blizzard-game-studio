# BESTIAL DOMINION — P0 Combat Lab

Blizzard Game Studio · PLUS ULTRA

## Current scope

A first technical combat loop for Android-first development:
- Local offline 1v1.
- Player fighter and simple rival AI.
- Open test arena and adaptive framing camera.
- Keyboard and touch movement.
- Stylized contact attack, energy burst and temporary transformation.
- Health HUD, match result and rematch.

## Important art status

The character silhouettes and arena geometry in this P0 scene are procedural test stand-ins. They are **not final character models**, not approved production art, and not a claim that the animal-character asset audit is complete. No third-party model is integrated in this commit.

## Engine baseline

- Godot 4.8 stable
- GDScript
- Compatibility renderer (GL Compatibility)
- Landscape 1280×720 reference viewport
- Android debug APK target, arm64-v8a

The engine/renderer choice is provisional until import, export and profiling are completed on the target Android device.

## Run locally

Open this folder in Godot 4.8 and run the main scene.

Keyboard:
- WASD / arrow keys: move
- J / Space: attack
- K: energy burst
- L: temporary transformation

Touch:
- D-pad on the lower-left
- HIT, BURST and SHIFT buttons on the lower-right

## Build status

P0 source and the Android CI workflow are committed. Workflow attempt 1 stopped during Android SDK setup because the action requested a retired SDK package; the workflow was corrected and attempt 2 is running. No successful APK build or device test is claimed until the workflow produces an artifact and the APK is checked.
