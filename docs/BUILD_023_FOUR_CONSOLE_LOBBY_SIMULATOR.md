# BUILD 023 — Four-Console Lobby State-Machine Simulator

**Status:** host-side lobby simulator implemented and GitHub Actions verified: 26 passed, 0 failed. It composes the roster core and wire protocol but does not connect to the DS wireless stack.

## Added files
- `prototype/four-player/LobbySession.hpp`
- `prototype/four-player/LobbySession.cpp`
- `tests/test-lobby-session.cpp`

## Simulated lifecycle
- Host session creation with any AID from 0 to 3.
- Three clients joining and receiving stable gameplay slots.
- Host roster packet publication.
- Client validation of the transport host, roster and local AID mapping.
- Client ACK generation and host validation against the actual transport sender AID.
- Host launch readiness only after every connected AID acknowledges the current roster.
- Disconnect invalidation, roster generation change, explicit slot rebind and stale ACK rejection.
- Explicit lobby abort and rejection of new joins after abort.

## Acceptance scenarios
- All 24 host/client AID permutations.
- Duplicate and out-of-range AID rejection.
- Fifth-console rejection.
- Wrong host identity and undersized ACK buffer rejection.
- Stale acknowledgement after disconnect.
- Rejoin into the original gameplay slot under the new roster generation.
- Terminal abort behavior.

## Verification boundary
This simulator proves deterministic host-side state transitions only. It does not emulate timing, radio interference, packet loss, emulator networking, DS task scheduling or actual game execution. It must not be represented as a successful four-phone session.

## Run
```bash
g++ -std=c++17 -Wall -Wextra -Werror -pedantic -Iprototype/four-player prototype/four-player/PlayerRoster.cpp prototype/four-player/RosterProtocol.cpp prototype/four-player/LobbySession.cpp tests/test-lobby-session.cpp -o /tmp/test-lobby-session
/tmp/test-lobby-session
```

## Next
**BUILD 024 — CI Coverage & Lobby-State Mutation Tests.** Add the simulator to GitHub Actions, run malformed/stale message cases through the full state machine, and lock the host/client launch barrier invariants.