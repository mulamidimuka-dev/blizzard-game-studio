# Android packaging runbook

## Current project shape
The supplied project is a React + TypeScript + Vite + Three.js web application. It is not a native Android project yet. Capacitor is the selected packaging bridge for the first Android proof-of-concept.

## Application identity
- App ID: com.blizzardgamestudio.ultraplanetexplorer
- Display name: Ultra Planet Explorer
- Web output: dist
- First CI artifact: unsigned debug APK

## Build pipeline
1. Install Node 22 and Java 21.
2. Install project dependencies.
3. Install Capacitor CLI, core and Android platform.
4. Run TypeScript validation and the existing core test suite.
5. Build the Vite production bundle.
6. Add/sync the Android platform.
7. Run Gradle assembleDebug.
8. Upload app-debug.apk as a GitHub Actions artifact.

## Release gates
- A successful CI APK is a debug build, not a Play Store release.
- No signing key or credential is stored in the repository.
- A physical Android device test is required before marking the build VALIDATED.
- Check WebView/WebGL2 support, touch input, lifecycle/context restoration, memory use, and sustained frame pacing.
- Confirm all runtime assets are bundled locally for offline play. Remote-only models are not accepted for final offline release.

## Known blocker
The full runtime source tree is not yet present in this repository branch. The CI job intentionally skips until source/package.json is imported. The existence of this runbook or workflow is not evidence of an APK build.
