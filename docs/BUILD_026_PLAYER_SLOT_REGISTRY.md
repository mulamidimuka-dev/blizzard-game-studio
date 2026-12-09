# BUILD 026 — Four-Slot Player Object Registry Prototype

**Status:** a fixed-capacity sidecar registry and lifecycle state machine have been implemented and GitHub Actions verified: 32 passed, 0 failed. It does not allocate, construct or destroy actual Nintendo DS `Player` objects and is not linked to the upstream game.

## Added files
- `prototype/four-player/PlayerSlotRegistry.hpp`
- `prototype/four-player/PlayerSlotRegistry.cpp`
- `tests/test-player-slot-registry.cpp`

## Contract
- Four logical slots, each storing one external object pointer and a session generation.
- Duplicate object pointers cannot be registered in multiple slots.
- Stale generations and invalid slots are rejected.
- Lifecycle states: Empty → Spawned → Active → Dead/Spectating → Destroying → Empty.
- Gameplay lookup hides objects in Empty or Destroying state.
- A slot can be cleared only after an explicit destroy transition and with the expected object pointer.
- The registry performs no heap allocation and does not own the pointed-to objects.

## Important boundary
This is a logical registry prototype, not an implementation of `Game::players[2]` or `Game::spawnPlayer`. It does not call the Player constructor/destructor, `Actor::spawnActor`, `Game::setPlayer`, or `StageEntity::destroy`. Those engine call paths remain blocked by the exact-ROM disassembly gate.

## Test coverage
- Four distinct object registrations and lookup.
- Null pointer, invalid slot, stale generation, duplicate pointer and occupied-slot rejection.
- Spawn/activate/dead/respawn/spectating/destroy/unbind transitions.
- Pointer mismatch and stale-generation teardown rejection.

## Next
**BUILD 027 — Input-to-Slot Router & Four-Stream Isolation Tests.** Resolve physical console AIDs through the validated roster, route input to the matching PlayerSlot, and prove no console's input can be delivered to another player's slot.