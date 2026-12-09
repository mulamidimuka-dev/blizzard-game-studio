#include "RosterProtocol.hpp"

namespace Blizzard::Coop {
namespace {

constexpr std::uint8_t Magic[4] = {'B', 'G', 'S', '4'};
constexpr std::uint8_t RosterMessageType = 1;
constexpr std::uint8_t AckMessageType = 2;
constexpr std::size_t HeaderSize = 8;
constexpr std::size_t RosterPayloadSize = 26;
constexpr std::size_t AckPayloadSize = 9;

void writeU16(std::uint8_t* out, std::uint16_t value)
{
    out[0] = static_cast<std::uint8_t>(value);
    out[1] = static_cast<std::uint8_t>(value >> 8);
}

void writeU32(std::uint8_t* out, std::uint32_t value)
{
    out[0] = static_cast<std::uint8_t>(value);
    out[1] = static_cast<std::uint8_t>(value >> 8);
    out[2] = static_cast<std::uint8_t>(value >> 16);
    out[3] = static_cast<std::uint8_t>(value >> 24);
}

std::uint16_t readU16(const std::uint8_t* in)
{
    return static_cast<std::uint16_t>(in[0]) |
           static_cast<std::uint16_t>(static_cast<std::uint16_t>(in[1]) << 8);
}

std::uint32_t readU32(const std::uint8_t* in)
{
    return static_cast<std::uint32_t>(in[0]) |
           (static_cast<std::uint32_t>(in[1]) << 8) |
           (static_cast<std::uint32_t>(in[2]) << 16) |
           (static_cast<std::uint32_t>(in[3]) << 24);
}

bool writeHeader(std::uint8_t type,
                 std::uint16_t payloadSize,
                 std::uint8_t* output,
                 std::size_t capacity,
                 std::size_t totalSize,
                 std::size_t* written)
{
    if (output == nullptr || written == nullptr || capacity < totalSize)
        return false;

    for (std::size_t i = 0; i < 4; ++i)
        output[i] = Magic[i];

    output[4] = RosterProtocolVersion;
    output[5] = type;
    writeU16(output + 6, payloadSize);
    *written = totalSize;
    return true;
}

bool validateHeader(const std::uint8_t* data,
                    std::size_t length,
                    std::uint8_t type,
                    std::size_t payloadSize)
{
    if (data == nullptr || length != HeaderSize + payloadSize)
        return false;

    for (std::size_t i = 0; i < 4; ++i) {
        if (data[i] != Magic[i])
            return false;
    }

    return data[4] == RosterProtocolVersion &&
           data[5] == type &&
           readU16(data + 6) == payloadSize;
}

} // namespace

bool encodeRosterMessage(const PlayerRoster& roster,
                         std::uint8_t* output,
                         std::size_t capacity,
                         std::size_t* written)
{
    if (!validateRoster(roster) ||
        !writeHeader(RosterMessageType, RosterPayloadSize,
                     output, capacity, RosterMessageSize, written))
        return false;

    std::uint8_t* payload = output + HeaderSize;
    writeU32(payload, roster.generation);
    payload[4] = roster.hostAid;
    payload[5] = roster.playerCount;

    std::size_t offset = 6;
    for (std::uint8_t i = 0; i < MaxPlayers; ++i) {
        const PlayerRosterEntry& entry = roster.entries[i];
        payload[offset++] = entry.aid;
        payload[offset++] = entry.slot;
        payload[offset++] = entry.characterId;
        payload[offset++] = static_cast<std::uint8_t>(entry.state);
    }

    writeU32(payload + offset, roster.checksum);
    return true;
}

bool decodeRosterMessage(const std::uint8_t* data,
                         std::size_t length,
                         std::uint8_t expectedHostAid,
                         PlayerRoster* outRoster)
{
    if (outRoster == nullptr || expectedHostAid >= MaxPlayers ||
        !validateHeader(data, length, RosterMessageType, RosterPayloadSize))
        return false;

    const std::uint8_t* payload = data + HeaderSize;
    PlayerRoster decoded{};
    decoded.generation = readU32(payload);
    decoded.hostAid = payload[4];
    decoded.playerCount = payload[5];

    std::size_t offset = 6;
    for (std::uint8_t i = 0; i < MaxPlayers; ++i) {
        decoded.entries[i].aid = payload[offset++];
        decoded.entries[i].slot = payload[offset++];
        decoded.entries[i].characterId = payload[offset++];
        decoded.entries[i].state = static_cast<RosterState>(payload[offset++]);
    }

    decoded.checksum = readU32(payload + offset);
    if (decoded.hostAid != expectedHostAid || !validateRoster(decoded))
        return false;

    *outRoster = decoded;
    return true;
}

bool encodeRosterAck(const PlayerRoster& roster,
                     std::uint8_t senderAid,
                     std::uint8_t* output,
                     std::size_t capacity,
                     std::size_t* written)
{
    std::uint8_t slot = InvalidAid;
    if (!validateRoster(roster) ||
        !findSlotForAid(roster, senderAid, &slot) ||
        !writeHeader(AckMessageType, AckPayloadSize,
                     output, capacity, RosterAckMessageSize, written))
        return false;

    std::uint8_t* payload = output + HeaderSize;
    writeU32(payload, roster.generation);
    writeU32(payload + 4, roster.checksum);
    payload[8] = senderAid;
    return true;
}

bool decodeRosterAck(const std::uint8_t* data,
                     std::size_t length,
                     const PlayerRoster& roster,
                     std::uint8_t transportSenderAid,
                     std::uint8_t* outSenderAid)
{
    if (outSenderAid == nullptr || !validateRoster(roster) ||
        !validateHeader(data, length, AckMessageType, AckPayloadSize))
        return false;

    const std::uint8_t* payload = data + HeaderSize;
    const std::uint32_t generation = readU32(payload);
    const std::uint32_t checksum = readU32(payload + 4);
    const std::uint8_t senderAid = payload[8];

    std::uint8_t slot = InvalidAid;
    if (senderAid != transportSenderAid ||
        !isRosterMessageCurrent(roster, generation, checksum) ||
        !findSlotForAid(roster, senderAid, &slot))
        return false;

    *outSenderAid = senderAid;
    return true;
}

std::uint8_t expectedRosterAckMask(const PlayerRoster& roster)
{
    if (!validateRoster(roster))
        return 0;

    std::uint8_t mask = 0;
    for (std::uint8_t slot = 0; slot < MaxPlayers; ++slot) {
        const PlayerRosterEntry& entry = roster.entries[slot];
        if (entry.state == RosterState::Connected)
            mask = static_cast<std::uint8_t>(mask | (1u << entry.aid));
    }
    return mask;
}

bool beginRosterAcknowledgements(const PlayerRoster& roster,
                                 std::uint8_t* outAckMask)
{
    if (outAckMask == nullptr || !validateRoster(roster))
        return false;

    *outAckMask = static_cast<std::uint8_t>(1u << roster.hostAid);
    return true;
}

bool recordRosterAcknowledgement(const PlayerRoster& roster,
                                 std::uint8_t senderAid,
                                 std::uint32_t generation,
                                 std::uint32_t checksum,
                                 std::uint8_t* ackMask)
{
    std::uint8_t slot = InvalidAid;
    if (ackMask == nullptr ||
        !isRosterMessageCurrent(roster, generation, checksum) ||
        !findSlotForAid(roster, senderAid, &slot))
        return false;

    *ackMask = static_cast<std::uint8_t>(*ackMask | (1u << senderAid));
    return true;
}

bool allRosterAcknowledgementsReceived(const PlayerRoster& roster,
                                       std::uint8_t ackMask)
{
    if (!validateRoster(roster))
        return false;

    const std::uint8_t expected = expectedRosterAckMask(roster);
    return expected != 0 && ackMask == expected;
}

} // namespace Blizzard::Coop
