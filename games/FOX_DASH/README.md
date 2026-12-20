# FOX DASH: THE LOST FOREST

**Blizzard Game Studio · Less talk, more play.**

An original, offline-first 3D endless runner for Android. The player guides Ember, a young forest fox, through a living world that shifts from the Verdant Canopy to Moonlit Ruins, the Astral Frontier and the Emberwild.

## V1.0 scope
- Three-lane endless running with lane changes, jump, slide and swipe/tap controls.
- Six original playable characters with unlock costs and distinct passive perks.
- Four rotating biomes, procedural track segments, obstacles, coin trails and power-ups.
- Magnet, shield and burst power-ups.
- Local wallet, best score, character unlocks and three persistent missions.
- Pause, resume, retry, character selection and mission screens.
- Offline local save; no account, ads, analytics or network dependency.
- Portrait Android build, arm64, Godot 4.8 GL Compatibility renderer.

## Build
The Android debug APK is built by the FOX DASH Android workflow. The workflow imports the project, runs the headless smoke test, exports the APK, checks its file signature and non-zero size, and records SHA-256.

## Asset provenance
V1.0 uses original procedural character and environment meshes generated in Godot. This keeps the initial source build self-contained and avoids republishing user-owned Dropbox/OneDrive binary assets into the public GitHub repository. The user's animated fox and creature library has been audited; binary integration can be added after a private asset-delivery route is available.

## Status vocabulary
A pushed commit is not a build. A successful CI export, an artifact download, package inspection and a real-device install are tracked separately. No device validation is claimed by cloud CI.
