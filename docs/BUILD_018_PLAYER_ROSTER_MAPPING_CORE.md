# BUILD 018 — Player Roster Mapping Core & Host Unit Tests

**Status:** standalone AID-to-slot roster utility implemented. Host-side compilation and GitHub Actions validation completed: 36 passed, 0 failed. CI run `48309883664`, job `roster-and-preflight`. It is not yet linked into the upstream game module.

## Files
- `prototype/four-player/PlayerRoster.hpp`
- `prototype/four-player/PlayerRoster.cpp`
- `tests/test-player-roster.cpp`

## Implemented behavior
- Four fixed player slots; host is assigned slot 0.
- Host wireless AID is stored as data and may be any valid AID from 0 to 3.
- Clients are assigned the lowest available gameplay slot, independently of their AID.
- Duplicate and out-of-range AIDs are rejected.
- Lookups translate only connected AIDs and slots.
- Disconnected client slots are retained rather than silently renumbered.
- Every membership change advances the roster generation; generation overflow rejects the change without mutation.
- Rebinding a disconnected slot is an explicit host-authorized operation; authentication remains the caller's responsibility.
- A deterministic FNV-1a checksum is computed over explicit fields in a defined little-endian order, not raw struct memory.
- Stale generation/checksum messages and tampered roster fields are rejected.

## Important boundary
The C++ struct is an in-process representation, not a wire packet. Before network integration, a separate versioned serializer must encode each field explicitly, define byte order and length, and validate the received payload before constructing a roster.

The utility is deliberately kept under `prototype/four-player/` and is not added to the upstream module's automatic build sources. This avoids accidentally linking unreviewed code into the current two-player ROM patch.

## Test coverage
- All 24 combinations of host AID and three-client AID order.
- Null pointer, zero generation, out-of-range IDs and duplicate AIDs.
- Full roster and fifth-player rejection.
- AID/slot translation.
- Disconnection, reserved-slot behavior and explicit rebind.
- Stale generation/checksum and roster tampering.

## Verification
Host compiler command:
```bash
g++ -std=c++17 -Wall -Wextra -Werror -pedantic -Iprototype/four-player prototype/four-player/PlayerRoster.cpp tests/test-player-roster.cpp -o /tmp/test-player-roster
/tmp/test-player-roster
```

Executed with GCC 14.2.0 using `-std=c++17 -Wall -Wextra -Werror -pedantic`: 32 passed, 0 failed. The FNV-1a checksum is non-cryptographic and detects accidental/stale data changes only; it is not authentication or tamper-proof security. A passing host test proves only this isolated mapping utility. It does not prove Nintendo DS ABI compatibility, wireless transport correctness, game integration, ROM compilation or four-phone playability.

## Next
**BUILD 019 — Roster API Integration Plan & Protocol Serialization Tests.** Define the exact versioned wire packet, per-AID acknowledgement mask, checksum rules and safe integration points in the upstream lobby without changing the live two-player build yet.