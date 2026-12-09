# BUILD 024 — CI Coverage & Lobby-State Invariant Verification

**Status:** lobby simulator integrated into the automated prototype workflow and passed. The full prototype CI suite is green.

## 1. CI run
GitHub Actions run `48311039493` — `Four-player prototype checks` — completed its compile/test steps successfully.

## 2. Test results
| Suite | Result |
|---|---:|
| Player roster mapping | 36 passed, 0 failed |
| Versioned roster wire protocol | 26 passed, 0 failed |
| Four-console lobby simulator | 26 passed, 0 failed |
| Build preflight rejection paths | 7 passed, 0 failed |

**Total: 95 assertions passed, 0 failed.**

## 3. What the lobby simulator verifies
- All 24 possible host/client AID orderings can produce four unique gameplay slots.
- AID values are not assumed to equal player slots.
- A client accepts a roster only from the expected transport host.
- Each client ACK identifies the actual transport sender.
- The host reaches `Ready` only after every connected participant acknowledges the current roster.
- Disconnect changes the roster generation and invalidates previous ACKs.
- Rebinding a returning client preserves its gameplay slot while assigning its new AID.
- Invalid, duplicate and out-of-range participants are rejected.
- An aborted lobby rejects new joins.

## 4. What this does not verify
- Real DS wireless packet delivery or four simultaneous peers.
- NCPatcher or ARM toolchain compilation.
- Four Player objects in the game engine.
- Stage loading, collisions, cameras, saves, bosses or respawn for four players.
- WatermelonDS/SapphireRhodonite four-phone connectivity for this specific mod.

## 5. Next engineering gate
**BUILD 025 — Engine Player Lifecycle Integration Feasibility.** Map the standalone `PlayerSlot` contract onto the exact game engine's player creation, registration, update, destruction and respawn paths. Identify which routines can be extended safely and which require exact-ROM hooks or data-layout changes. Do not merge the prototype into the upstream runtime until the lifecycle and memory contracts are proven.