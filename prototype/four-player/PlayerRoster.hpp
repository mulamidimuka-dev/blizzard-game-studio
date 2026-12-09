#pragma once

#include <cstdint>

namespace Blizzard::Coop {

constexpr std::uint8_t MaxPlayers = 4;
constexpr std::uint8_t InvalidAid = 0xFF;

enum class RosterState : std::uint8_t {
    Empty = 0,
    Reserved = 1,
    Connected = 2,
    Disconnected = 3
};

struct PlayerRosterEntry {
    std::uint8_t aid;
    std::uint8_t slot;
    std::uint8_t characterId;
    RosterState state;
};

struct PlayerRoster {
    std::uint32_t generation;
    std::uint8_t hostAid;
    std::uint8_t playerCount;
    PlayerRosterEntry entries[MaxPlayers];
    std::uint32_t checksum;
};

// The checksum is over explicit fields in a defined byte order, not raw struct
// memory. The struct itself is an in-process representation, not a wire format.
bool initializeRoster(PlayerRoster* roster,
                      std::uint32_t generation,
                      std::uint8_t hostAid,
                      std::uint8_t hostCharacterId);

bool validateRoster(const PlayerRoster& roster);
std::uint8_t connectedPlayerCount(const PlayerRoster& roster);

bool findSlotForAid(const PlayerRoster& roster,
                    std::uint8_t aid,
                    std::uint8_t* outSlot);

bool findAidForSlot(const PlayerRoster& roster,
                    std::uint8_t slot,
                    std::uint8_t* outAid);

bool assignClient(PlayerRoster* roster,
                  std::uint8_t aid,
                  std::uint8_t characterId);

bool disconnectClient(PlayerRoster* roster, std::uint8_t aid);

// Rebinding a disconnected slot is a host-authorized operation. The caller
// must authenticate/confirm the returning participant before calling it.
bool rebindDisconnectedSlot(PlayerRoster* roster,
                            std::uint8_t slot,
                            std::uint8_t newAid);

bool isRosterMessageCurrent(const PlayerRoster& roster,
                             std::uint32_t generation,
                             std::uint32_t checksum);

} // namespace Blizzard::Coop
