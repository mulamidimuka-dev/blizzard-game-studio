# BUILD 020 — CI Integration & Roster Protocol Invariant Verification

**Status:** CI workflow added and passed. Both standalone C++ suites and the build-preflight rejection suite run automatically on pushes to `main` and pull requests.

## 1. CI workflow
File: `.github/workflows/four-player-prototype.yml`.

Jobs compile with GCC using `-std=c++17 -Wall -Wextra -Werror -pedantic` and run:
- `tests/test-player-roster.cpp`;
- `tests/test-roster-protocol.cpp`;
- `tests/test-preflight-build.sh`.

The workflow does not download a ROM, access private Nitro headers, build a DS ROM or upload game artifacts.

## 2. Verified results
<table>
<table-row><table-cell>Player roster core</table-cell><table-cell>36 passed, 0 failed</table-cell></table-row>
<table-row><table-cell>Roster wire protocol</table-cell><table-cell>26 passed, 0 failed</table-cell></table-row>
<table-row><table-cell>Build preflight rejection tests</table-cell><table-cell>7 passed, 0 failed</table-cell></table-row>
</table>

GitHub Actions run `48310277108` (`Four-player prototype checks`) completed successfully. Its job completed all three test steps successfully.

GitHub Actions run `48310277070` (`NSMB Workspace Checks`) also completed successfully. It checked workspace structure, the pinned upstream submodule and preflight shell syntax.

## 3. Additional correctness hardening
- Roster generation now advances on every membership change.
- Membership changes are rejected at generation overflow, leaving the roster unchanged.
- A roster packet is accepted only when its declared host matches the expected host AID supplied by the transport layer.
- ACK payload sender AID must equal the actual transport sender AID and must map to a connected roster entry.
- ACK completion rejects unknown bits rather than silently ignoring them.
- Deterministic single-bit mutation tests reject all one-bit changes across the 34-byte roster packet and 17-byte ACK packet.

## 4. Scope boundary
These are host-side tests of an isolated prototype. They do not prove the upstream DS network stack delivers four-peer packets, nor that the current emulator can connect four Android phones. The prototype is not linked into `vendor/nsmb-coop` and has not changed the live two-player campaign.

## 5. Current project position
- Documentation and source audits: completed through BUILD 020.
- Local preflight script and isolated tests: implemented and CI-verified.
- Four-player roster and packet prototype: implemented and CI-verified.
- Upstream lobby integration: not started.
- Four-player Player object lifecycle, engine arrays, collision, camera, save and gameplay migration: not implemented.
- Exact ROM disassembly: blocked by absence of a local verified ROM image/build environment.
- ROM compilation: not performed.
- Emulator/four-phone validation: not performed.

## 6. Next
**BUILD 021 — Upstream Lobby Integration Surface & Packet API Compatibility Audit.** Inspect the exact pinned `Net::PacketBuffer`/`Packet` call paths, callbacks, sequencing IDs and transfer lifecycle, then map the standalone 34-byte roster and 17-byte ACK messages onto a safe transport adapter. Do not integrate into the live lobby until the four-peer transport semantics are proven.