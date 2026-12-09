#pragma once

#include "PlayerRoster.hpp"
#include <cstddef>
#include <cstdint>

namespace Blizzard::Coop {

constexpr std::uint8_t RosterProtocolVersion = 1;
constexpr std::size_t RosterMessageSize = 34;
constexpr std::size_t RosterAckMessageSize = 17;

bool encodeRosterMessage(const PlayerRoster& roster,
                        std::uint8_t* output,
                        std::size_t capacity,
                        std::size_t* written);

bool decodeRosterMessage(const std::uint8_t* data,
                         std::size_t length,
                         std::uint8_t expectedHostAid,
                         PlayerRoster* outRoster);

bool encodeRosterAck(const PlayerRoster& roster,
                     std::uint8_t senderAid,
                     std::uint8_t* output,
                     std::size_t capacity,
                     std::size_t* written);

bool decodeRosterAck(const std::uint8_t* data,
                     std::size_t length,
                     const PlayerRoster& roster,
                     std::uint8_t transportSenderAid,
                     std::uint8_t* outSenderAid);

std::uint8_t expectedRosterAckMask(const PlayerRoster& roster);
bool beginRosterAcknowledgements(const PlayerRoster& roster,
                                 std::uint8_t* outAckMask);
bool recordRosterAcknowledgement(const PlayerRoster& roster,
                                 std::uint8_t senderAid,
                                 std::uint32_t generation,
                                 std::uint32_t checksum,
                                 std::uint8_t* ackMask);
bool allRosterAcknowledgementsReceived(const PlayerRoster& roster,
                                       std::uint8_t ackMask);

} // namespace Blizzard::Coop
