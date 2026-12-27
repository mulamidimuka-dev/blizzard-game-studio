# T3 Arena · PLUS ULTRA

Mobile-first, original hero-shooter training prototype inspired by the supplied interface references. The project uses an original procedural Three.js scene and does not bundle commercial game assets.

## Implemented
- 30 routed screens and quick navigation drawer.
- Exactly 500 generated typed settings across 14 categories, search/filter and JSON import/export.
- Three.js 1,000 m × 1,000 m arena with InstancedMesh city blocks, passive drones and target hitboxes.
- TPS/ADS, multi-touch joystick, independent look zone, firing, 14/20 start magazine, reload and seven abilities.
- Procedural WebAudio and user-selected local audio.
- Local GLB importer for the three Dropbox models: marteau_runique_3d.glb, monolithe_runique.glb, coeur_mecha_gyro.glb.

## Run
Open the standalone HTML in a modern browser with network access for the pinned Three.js modules. Android packaging uses Capacitor and GitHub Actions.

## Known limits
Three.js modules load from jsDelivr. The GLB models are loaded via the in-game local asset picker and are not embedded in the HTML. Matchmaking, friends, cloud save and leaderboard entries are local simulations. Physical TECNO Spark 40 validation remains outstanding.


## CI
The dedicated workflow `.github/workflows/t3-arena-plus-ultra.yml` runs the static checks and creates a debug APK artifact on project changes.

Android wrapper: landscape orientation is forced by the dedicated CI workflow.

CI landscape manifest patch corrected.

Engine modules are exposed as SCREEN_REGISTRY, SETTINGS_CATALOG, AUDIO_ENGINE and ARENA_3D.
