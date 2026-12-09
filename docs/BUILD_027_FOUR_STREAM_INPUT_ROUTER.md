# BUILD 027 — Four-Stream Input Router

**Status:** standalone console-AID-to-player-slot input router implemented and GitHub Actions verified: 26 passed, 0 failed. It is not connected to the DS input subsystem.

## Added files
- `prototype/four-player/InputRouter.hpp`
- `prototype/four-player/InputRouter.cpp`
- `tests/test-input-router.cpp`

## Behavior
- Validates the current roster generation and actual transport sender AID.
- Resolves the sender AID through the roster to a stable PlayerSlot.
- Routes pressed, held and released button bitfields to that slot.
- Tracks input sequence numbers independently by PlayerSlot.
- Rejects duplicate, old, out-of-range, unassigned and stale-generation frames.
- Handles 16-bit sequence wrap using a half-range ordering rule.
- Requires an explicit router reset whenever the roster generation changes.

## Boundary
This validates four logical input streams on a host compiler. It does not read Nintendo DS hardware keys, map to the vanilla `Input::playerMapping[2]` arrays, or prove that all game input consumers have been expanded.

## Next
**BUILD 028 — Four-Slot Collision Identity & Actor Ownership Prototype.** Define four-bit player ownership masks and safe actor-to-player resolution without modifying the vanilla `StageEntity` layout.