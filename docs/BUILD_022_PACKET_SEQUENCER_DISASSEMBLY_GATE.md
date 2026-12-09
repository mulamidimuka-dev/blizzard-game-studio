# BUILD 022 — Packet Sequencer Disassembly & Buffer Safety Gate

**Status:** exact reference-level capacities and symbol addresses documented. Binary disassembly and runtime transport proof remain blocked because no verified local base ROM/ARM9 image is available. No networking code modified.

## 1. Reference-level packet dimensions
From the pinned reference `include/nsmb/core/net/types.hpp` and `packet.hpp`:
- Shared wireless packet size: `0x3E` = 62 bytes.
- Packet header size: `0x08` = 8 bytes.
- Shared packet data area: `0x36` = 54 bytes.
- `MaxConsoleCount`: 4.
- `MaxPacketSequencers`: 4 concurrent sequencer records.
- `PacketSequenceBuilder::MaxPackets`: 4 queued packet entries.

Pure size arithmetic: the prototype roster message is 34 bytes and its ACK is 17 bytes, both smaller than the declared 54-byte shared packet data area. This is only a theoretical size comparison. It does not prove that `PacketBuffer::send` accepts either size, that it uses one shared packet payload directly, or that all peers receive the message.

`Packet::transfer` in the mod uses a custom `maxChunkSize` of 252 bytes. That constant is not interchangeable with the 54-byte shared packet data area; the sequencer implementation must be disassembled to understand fragmentation and buffering.

## 2. Exact pinned reference symbols
At `symbols9.c` from `MammaMiaTeam/NSMB-Code-Reference` commit `5ebd4318e438234f1cd9ef2686783009a6d4834f`:

| Function | Reference address |
|---|---:|
| `Net::PacketBuffer::send` | `0x02010B34` |
| `Net::PacketBuffer::create` | `0x02010BB0` |
| `Net::PacketBuffer` constructor | `0x02010CC8` |
| `Net::PacketBuffer` destructor | `0x02010C74` |
| `Net::Core::writePacketSequencer` | `0x02010DF8` |
| `Net::Core::deletePacketSequencer` | `0x02010E40` |
| `Net::Core::createPacketSequencer` | `0x02010E60` |
| `Net::Core::advancePacketSequencer` | `0x02011380` |
| `Net::Core::processRecvPacket` | `0x020114B4` |
| `Net::Core::processSendPacket` | `0x0201157C` |

These are exact symbol entries for the locked code-reference revision. They are not proof that the user's base ROM has matching bytes at those addresses.

## 3. Required exact-ROM disassembly observations
At minimum, the disassembly must establish:
1. `PacketBuffer::create`: how `bufferSize`, callback, callback argument, and all four buffer pointers are initialized.
2. `PacketBuffer::send`: whether it copies to one peer or broadcasts, how it chooses buffers, whether it rejects oversized data, and when it returns true.
3. `createPacketSequencer`: whether it reads all four `consoleBuffers` pointers or only connected/sender entries; how it allocates one of four sequencer IDs; and what happens when all are occupied.
4. `writePacketSequencer`: actual maximum chunk size, queueing behavior and return-value semantics.
5. `advancePacketSequencer`: sender AID handling, per-peer cursor updates, callback AID and completion behavior.
6. `processSendPacket` / `processRecvPacket`: packet ordering, recipient selection, buffer bounds and failure handling.
7. `deletePacketSequencer`: whether deletion is immediate, safe during callback, and idempotent.
8. `PacketBuffer` destruction: whether it releases outstanding sequencers and how disconnect/reset is handled.

## 4. Specific unresolved risk in the mod wrapper
`modules/coop/source9/Packet.cpp` declares `u8* consoleBuffers[4]` and assigns only `consoleBuffers[senderAid]` before passing it to `createPacketSequencer`. Other entries are not initialized in that function. The engine may intentionally consult only the sender entry, but the reference headers do not prove that. Do not copy this pattern into a new four-peer adapter until exact disassembly confirms the contract.

## 5. Required runtime measurements after disassembly
- Create and complete one transfer for each sender AID 0, 1, 2 and 3.
- Verify the payload received by each connected peer and confirm no disconnected slot is dereferenced.
- Occupy all four sequencer IDs, then request a fifth; confirm a clean failure without memory corruption.
- Interleave roster, ACK, save and desync transfers and verify callback order.
- Disconnect a peer mid-transfer and verify cleanup, timeout and roster generation invalidation.
- Exercise minimum, maximum and boundary payload sizes, including the 34-byte roster and 17-byte ACK.

## 6. Gate decision
**NO-GO for live adapter integration** until exact-ROM disassembly and runtime tests establish the API contract. The current prototype's packet sizes are plausible by header arithmetic, but not transport-validated.

## 7. Verification
- Exact pinned packet/Wi-Fi headers inspected.
- Exact pinned reference symbol entries extracted.
- CI run `48310277108`: roster 36/36, protocol 26/26, preflight 7/7.
- Workspace CI run `48310277070`: success.
- No local base ROM, ARM9 binary, private Nitro headers or emulator session used.
- No ROM compiled and no four-phone test performed.

## 8. Next
**BUILD 023 — Four-Console Lobby State-Machine Simulator.** Build a host-side deterministic model of roster distribution, client acceptance, ACK collection, timeout, disconnect and rejoin. This validates the session protocol independently of the unverified DS transport.