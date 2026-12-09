# BUILD 028 — Four-Slot Collision Identity & Actor Ownership Prototype

**Status:** four-bit player-slot masks and a sidecar actor/player filter are implemented and GitHub Actions verified: 30 passed, 0 failed (run `48312179154`). No vanilla `StageEntity` layout or collision routine has been modified.

## Added files
- `prototype/four-player/ActorPlayerFilter.hpp`
- `prototype/four-player/ActorPlayerFilter.cpp`
- `tests/test-actor-player-filter.cpp`

## Contract
- Four player slots map to bits 0–3 of a `uint8_t` mask.
- Any bits above bit 3 are invalid.
- Actor owner and target masks are stored outside the vanilla `StageEntity` object.
- Target checks require a connected roster slot and a matching roster generation.
- Disconnected or stale-generation players cannot pass the sidecar target filter.

## Critical boundary
This does not expand vanilla `SimplePlayerCollisionFlags`, `CollisionType`, `simplePlayerCollision[2]`, `simplePlayerSpecialCollision[2]` or `playerCollisionCooldown[2]`. Those remain two-player engine structures. The prototype only proves a four-slot identity/filter model that could be used by a future safe extension.

## Next
**BUILD 029 — Camera/View Ownership Policy Prototype.** Separate each phone's local camera owner from the global four-player roster, and test local-view selection without assuming four DS camera viewports exist.