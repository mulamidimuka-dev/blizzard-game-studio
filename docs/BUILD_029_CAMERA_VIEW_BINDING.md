# BUILD 029 — Per-Phone Local Camera/View Ownership

**Status:** local camera binding helper implemented and GitHub Actions verified: 21 passed, 0 failed (run `48312986737`). No engine camera arrays or render hooks modified.

## Added files
- `prototype/four-player/CameraViewBinding.hpp`
- `prototype/four-player/CameraViewBinding.cpp`
- `tests/test-camera-view-binding.cpp`

## Camera policy
- The global game roster contains up to four player slots.
- Each phone binds its local wireless AID to one PlayerSlot through the roster.
- A camera binding stores both the local player slot and a separate viewport index.
- Viewport count is supplied by the engine adapter; the helper never assumes there are four camera viewports.
- A stale roster generation or disconnected local AID invalidates the binding.

## Why this separation matters
The existing co-op source has two camera target records. Four phones do not automatically require four camera records inside one DS instance: each phone owns a separate game instance and should follow its local player. The exact relationship between the DS top/bottom screens, the existing two camera records and the emulator's presentation still requires exact-engine/runtime validation.

## Verification boundary
This is a mapping policy test, not camera rendering. It does not prove that the game engine can render four players or that camera hooks work on the exact ROM.

## Next
**BUILD 030 — Four-Player Save Data Serialization & Host Authority.** Define versioned four-slot persistent data, preserve two-player save compatibility, and test corruption and migration without writing into a real ROM save.