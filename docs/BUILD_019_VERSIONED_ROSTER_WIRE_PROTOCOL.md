# BUILD 019 — Versioned Roster Wire Protocol & ACK Tests

**Status:** versioned roster/ACK serializer implemented in the standalone prototype. GitHub Actions compiled and tested it successfully: 26 passed, 0 failed. CI run `48309883664`.

## Added files
- `prototype/four-player/RosterProtocol.hpp`
- `prototype/four-player/RosterProtocol.cpp`
- `tests/test-roster-protocol.cpp`

## Wire format
All integers are explicitly little-endian. No C++ struct is copied directly onto the network.

| Header field | Bytes |
|---|---:|
| Magic `BGS4` | 4 |
| Protocol version | 1 |
| Message type | 1 |
| Payload length | 2 |

Roster message payload is 26 bytes: generation (4), host AID (1), occupied player count (1), four entries of (AID, slot, character ID, state) (16), and roster checksum (4). Total roster message: 34 bytes.

ACK message payload is 9 bytes: generation (4), roster checksum (4), sender AID (1). Total ACK message: 17 bytes.

## ACK semantics
- Host's own AID bit is pre-set when beginning acknowledgement collection.
- Expected ACK mask is computed from connected roster entries, not player-slot indexes.
- Each ACK's payload AID must match the actual transport sender AID, must belong to a connected roster entry, and must match the current roster generation and checksum.
- Launch readiness is true only when all currently connected AID bits are acknowledged.

## Security and reliability boundary
The roster checksum is FNV-1a and is non-cryptographic. It detects accidental corruption and stale/mismatched roster data; it is not authentication, encryption or protection against a malicious peer. The wireless session and host-authorized join flow must provide the trust boundary. A production protocol still needs timeout, retry, duplicate-ACK and disconnect state handling.

## Integration boundary
These serializers remain isolated under `prototype/four-player/`. They are not yet connected to `TitleCoopMenu.cpp`, `Net::PacketBuffer`, or the live DS network code. No claim is made about four-peer packet delivery until tested against the exact emulator/ROM setup.

## Tests
- Roster packet round-trip and field preservation.
- Unexpected host, truncated length, insufficient output capacity and null pointers.
- Bad magic, unsupported version, wrong message type and corrupted payload.
- ACK encoding/decoding, transport-sender identity binding, unknown sender rejection, stale generation rejection and complete four-AID acknowledgement mask.
- All single-bit mutations across both packet types are rejected.

## Verification
Compile and run with:
```bash
g++ -std=c++17 -Wall -Wextra -Werror -pedantic -Iprototype/four-player prototype/four-player/PlayerRoster.cpp prototype/four-player/RosterProtocol.cpp tests/test-roster-protocol.cpp -o /tmp/test-roster-protocol
/tmp/test-roster-protocol
```

Passing host tests prove only the standalone byte-format and mask logic. They do not prove DS transport compatibility or a working four-phone campaign.

## Next
**BUILD 020 — Integrate Prototype Tests into CI & Cross-Check Wire Invariants.** Run both roster and protocol suites in GitHub Actions, add mutation/fuzz-style malformed-packet cases, and audit all field bounds before any upstream lobby integration.