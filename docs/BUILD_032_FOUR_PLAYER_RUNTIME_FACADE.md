# BUILD 032 — Four-Player Runtime Integration Facade

**Status:** standalone integration facade implemented and GitHub Actions verified: 37 passed, 0 failed (run `48313453994`). It composes the roster, lobby, input, player registry, actor filter, camera binding and campaign save prototypes into one per-console runtime context.

## Added files
- `prototype/four-player/FourPlayerRuntime.hpp`
- `prototype/four-player/FourPlayerRuntime.cpp`
- `tests/test-four-player-runtime.cpp`

## Runtime context
Each console context contains the same session roster and campaign save, plus its own local AID, local player slot, input sequence state, player object registry, actor filter and camera binding.

Initialization succeeds only when:
- roster and save validate;
- local AID maps to a connected player slot;
- all subsystem generations match the roster;
- the requested viewport exists.

Facade operations route input, register the four logical world-player objects, test actor target eligibility, restrict save encoding to the host and accept save data only from the current host.

## Integration boundary
This is still a host-side composition layer. It does not create actual DS Player instances, call engine camera or collision functions, read console keys, persist data to the DS save system, or use the real wireless packet APIs. It is not linked to the upstream mod.

## Next
**BUILD 033 — Full Prototype CI Matrix & Final Runtime Gap Audit.** Add the integration facade to CI, run all suites together, and publish the exact boundary between verified prototype code and the unimplemented DS engine integration.