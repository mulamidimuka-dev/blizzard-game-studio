# BUILD 021 — Upstream Lobby Integration Surface & Packet API Compatibility Audit

**Status:** exact pinned reference declarations and symbol entries inspected. Transport adapter remains blocked pending exact-ROM disassembly and runtime packet tests. No upstream networking code modified.

## 1. Exact reference pin
- Upstream mod: `92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5`.
- Engine reference: `MammaMiaTeam/NSMB-Code-Reference` commit `5ebd4318e438234f1cd9ef2686783009a6d4834f`, matching the upstream `nsmbref.lock`.
- The symbol names and addresses below are from `symbols9.c` at that exact reference commit. They are reference symbol entries, not verified original bytes from a supplied ROM.

## 2. Packet API declarations
The pinned `include/nsmb/core/net/packet.hpp` declares:
- `Net::MaxPacketSequencers = 4`;
- `Net::PacketSequencer::buffers[MaxConsoleCount]`;
- `Net::PacketBuffer::buffers[MaxConsoleCount]`;
- `Net::PacketBuffer::create(u8 size, callback, arg)`;
- `Net::PacketBuffer::send(const u8*)`;
- `Net::Core::createPacketSequencer(u8** consoleBuffers, u8 bufferSize, callback, arg)`;
- `Net::Core::deletePacketSequencer(id)` and `writePacketSequencer(id, size, data)`;
- `Net::Core::advancePacketSequencer(aid, byte)`.

`Wifi::MaxConsoleCount = 4`, and `Net::MaxConsoleCount` aliases that value. `Net::PacketBuffer` has a declared size guard of `0x18`; `Net::PacketSequencer` has a size guard of `0x1C`. These are four-console-shaped declarations, not proof of four-peer delivery.

The header comment for `PacketBuffer` explicitly warns that it needs more debugging and that the game only uses it to transmit two bytes. The co-op title menu uses a four-byte settings transfer, but that still does not validate arbitrary four-peer payload behavior.

## 3. Reference symbol addresses
| Function | Address in pinned `symbols9.c` |
|---|---:|
| `Net::PacketBuffer::create` | `0x02010BB0` |
| `Net::PacketBuffer::send` | `0x02010B34` |
| `Net::PacketBuffer` constructor | `0x02010CC8` |
| `Net::PacketBuffer` destructor | `0x02010C74` |
| `Net::Core::createPacketSequencer` | `0x02010E60` |
| `Net::Core::deletePacketSequencer` | `0x02010E40` |
| `Net::Core::writePacketSequencer` | `0x02010DF8` |
| `Net::Core::advancePacketSequencer` | `0x02011380` |
| `Net::Core::processRecvPacket` | `0x020114B4` |
| `Net::Core::processSendPacket` | `0x0201157C` |

These addresses are useful leads for the exact-ROM disassembly gate. They must not be patched or treated as verified hook sites until the supplied base image is confirmed against the upstream checksums and its ARM9/overlay layout is extracted.

## 4. Existing co-op transport behavior
`TitleCoopMenu.cpp`:
- constructs a `Net::PacketBuffer` before connecting, with a comment that both consoles need the same sequencer ID;
- creates a four-byte settings transfer;
- receives the callback's `aid` and indexes `receivedSettings[aid]`;
- uses `syncedAidMask` to track completion;
- destroys the buffer after launch.

The callback buffer is sized for two players and the lobby waits for mask `0b11`; therefore the existing use is still explicitly two-peer.

`modules/coop/source9/Packet.cpp` contains a separate custom transfer wrapper. It allocates a local `u8* consoleBuffers[4]`, assigns only `consoleBuffers[senderAid]`, and passes the array to `createPacketSequencer`. The engine implementation is not present as C++ source in the pinned reference checkout. Without exact-ROM disassembly, it is not possible to prove whether the engine reads only the sender entry or expects every pointer initialized. Treat this as an unresolved compatibility risk, not as a confirmed defect.

## 5. Proposed adapter constraints
Before connecting `RosterProtocol` to the live lobby:
1. Determine the exact semantics of `PacketBuffer::create`, `send`, callback AID, and sequencer lifecycle from exact-ROM disassembly.
2. Verify whether one send reaches every connected peer or only a designated peer.
3. Verify whether a 34-byte roster packet and 17-byte ACK fit the actual transfer limits and chunking rules.
4. Initialize every pointer in any four-entry buffer table unless disassembly proves unused entries are never read.
5. Ensure concurrent roster, ACK, save and desync transfers cannot exhaust the four sequencer slots.
6. Handle completion, timeout, cancellation, disconnect and sequencer deletion without reusing an active ID.
7. Validate callback AID against the transport's actual sender AID before parsing the payload.

## 6. Current safe decision
**NO-GO for live lobby integration.** The declarations and symbol addresses establish where the APIs are, not their runtime semantics. A speculative adapter could corrupt packet state or cause cross-console desynchronization.

**GO for isolated roster/protocol prototype.** BUILD 018–020 are implemented and CI-verified; their code remains outside the upstream game build.

## 7. Verification
- Exact pinned packet/Wi-Fi/input headers inspected.
- Exact pinned `symbols9.c` inspected and symbol addresses extracted.
- Four-player prototype CI run `48310277108`: roster 36/36, protocol 26/26, preflight 7/7.
- Workspace CI run `48310277070`: success, including upstream pin and preflight syntax.
- No exact ROM binary supplied or disassembled.
- No packet runtime test, ROM build, emulator test or four-phone session performed.

## 8. Next
**BUILD 022 — Exact-ROM Packet Sequencer Disassembly Plan & Memory/Buffer Safety Gate.** Define the instruction-level observations needed at the pinned addresses, buffer initialization, sequencer allocation/release, callback sender semantics and maximum transfer length. Do not claim the packet API is four-peer-safe until those observations are verified against the exact base ROM.