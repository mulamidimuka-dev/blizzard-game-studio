#include "PlayerRoster.hpp"

namespace Blizzard::Coop {
namespace {

std::uint32_t fnvAdd(std::uint32_t hash, std::uint8_t value)
{
    return (hash ^ value) * 16777619u;
}

std::uint32_t fnvU32(std::uint32_t hash, std::uint32_t value)
{
    hash = fnvAdd(hash, static_cast<std::uint8_t>(value));
    hash = fnvAdd(hash, static_cast<std::uint8_t>(value >> 8));
    hash = fnvAdd(hash, static_cast<std::uint8_t>(value >> 16));
    hash = fnvAdd(hash, static_cast<std::uint8_t>(value >> 24));
    return hash;
}

std::uint32_t calculateChecksum(const PlayerRoster& roster)
{
    std::uint32_t hash = 2166136261u;
    hash = fnvU32(hash, roster.generation);
    hash = fnvAdd(hash, roster.hostAid);
    hash = fnvAdd(hash, roster.playerCount);

    for (std::uint8_t i = 0; i < MaxPlayers; ++i) {
        const PlayerRosterEntry& entry = roster.entries[i];
        hash = fnvAdd(hash, entry.aid);
        hash = fnvAdd(hash, entry.slot);
        hash = fnvAdd(hash, entry.characterId);
        hash = fnvAdd(hash, static_cast<std::uint8_t>(entry.state));
    }
    return hash;
}

void refreshChecksum(PlayerRoster& roster)
{
    roster.checksum = calculateChecksum(roster);
}

bool aidAlreadyConnected(const PlayerRoster& roster, std::uint8_t aid)
{
    for (std::uint8_t i = 0; i < MaxPlayers; ++i) {
        const PlayerRosterEntry& entry = roster.entries[i];
        if (entry.state == RosterState::Connected && entry.aid == aid)
            return true;
    }
    return false;
}

} // namespace

bool initializeRoster(PlayerRoster* roster,
                      std::uint32_t generation,
                      std::uint8_t hostAid,
                      std::uint8_t hostCharacterId)
{
    if (roster == nullptr || generation == 0 || hostAid >= MaxPlayers)
        return false;

    roster->generation = generation;
    roster->hostAid = hostAid;
    roster->playerCount = 1;

    for (std::uint8_t i = 0; i < MaxPlayers; ++i) {
        roster->entries[i].aid = InvalidAid;
        roster->entries[i].slot = i;
        roster->entries[i].characterId = 0;
        roster->entries[i].state = RosterState::Empty;
    }

    PlayerRosterEntry& host = roster->entries[0];
    host.aid = hostAid;
    host.slot = 0;
    host.characterId = hostCharacterId;
    host.state = RosterState::Connected;

    refreshChecksum(*roster);
    return true;
}

bool validateRoster(const PlayerRoster& roster)
{
    if (roster.generation == 0 ||
        roster.hostAid >= MaxPlayers ||
        roster.playerCount == 0 ||
        roster.playerCount > MaxPlayers)
        return false;

    const PlayerRosterEntry& host = roster.entries[0];
    if (host.slot != 0 ||
        host.aid != roster.hostAid ||
        host.state != RosterState::Connected)
        return false;

    std::uint8_t occupied = 0;
    for (std::uint8_t i = 0; i < MaxPlayers; ++i) {
        const PlayerRosterEntry& entry = roster.entries[i];
        if (entry.slot != i)
            return false;

        switch (entry.state) {
        case RosterState::Empty:
            if (entry.aid != InvalidAid)
                return false;
            break;
        case RosterState::Reserved:
        case RosterState::Disconnected:
            if (i == 0 || entry.aid != InvalidAid)
                return false;
            ++occupied;
            break;
        case RosterState::Connected:
            if (entry.aid >= MaxPlayers)
                return false;
            ++occupied;
            for (std::uint8_t j = 0; j < i; ++j) {
                const PlayerRosterEntry& previous = roster.entries[j];
                if (previous.state == RosterState::Connected &&
                    previous.aid == entry.aid)
                    return false;
            }
            break;
        default:
            return false;
        }
    }

    return occupied == roster.playerCount &&
           roster.checksum == calculateChecksum(roster);
}

std::uint8_t connectedPlayerCount(const PlayerRoster& roster)
{
    if (!validateRoster(roster))
        return 0;

    std::uint8_t count = 0;
    for (std::uint8_t i = 0; i < MaxPlayers; ++i) {
        if (roster.entries[i].state == RosterState::Connected)
            ++count;
    }
    return count;
}

bool findSlotForAid(const PlayerRoster& roster,
                    std::uint8_t aid,
                    std::uint8_t* outSlot)
{
    if (outSlot == nullptr || aid >= MaxPlayers || !validateRoster(roster))
        return false;

    for (std::uint8_t i = 0; i < MaxPlayers; ++i) {
        const PlayerRosterEntry& entry = roster.entries[i];
        if (entry.state == RosterState::Connected && entry.aid == aid) {
            *outSlot = i;
            return true;
        }
    }
    return false;
}

bool findAidForSlot(const PlayerRoster& roster,
                    std::uint8_t slot,
                    std::uint8_t* outAid)
{
    if (outAid == nullptr || slot >= MaxPlayers || !validateRoster(roster))
        return false;

    const PlayerRosterEntry& entry = roster.entries[slot];
    if (entry.state != RosterState::Connected)
        return false;

    *outAid = entry.aid;
    return true;
}

bool assignClient(PlayerRoster* roster,
                  std::uint8_t aid,
                  std::uint8_t characterId)
{
    if (roster == nullptr || !validateRoster(*roster) ||
        aid >= MaxPlayers || aid == roster->hostAid ||
        aidAlreadyConnected(*roster, aid) ||
        roster->playerCount >= MaxPlayers)
        return false;

    for (std::uint8_t slot = 1; slot < MaxPlayers; ++slot) {
        PlayerRosterEntry& entry = roster->entries[slot];
        if (entry.state != RosterState::Empty)
            continue;

        if (roster->generation == 0xFFFFFFFFu)
            return false;
        ++roster->generation;
        entry.aid = aid;
        entry.slot = slot;
        entry.characterId = characterId;
        entry.state = RosterState::Connected;
        ++roster->playerCount;
        refreshChecksum(*roster);
        return true;
    }
    return false;
}

bool disconnectClient(PlayerRoster* roster, std::uint8_t aid)
{
    if (roster == nullptr || !validateRoster(*roster) ||
        aid >= MaxPlayers || aid == roster->hostAid)
        return false;

    for (std::uint8_t slot = 1; slot < MaxPlayers; ++slot) {
        PlayerRosterEntry& entry = roster->entries[slot];
        if (entry.state == RosterState::Connected && entry.aid == aid) {
            if (roster->generation == 0xFFFFFFFFu)
                return false;
            ++roster->generation;
            entry.aid = InvalidAid;
            entry.state = RosterState::Disconnected;
            refreshChecksum(*roster);
            return true;
        }
    }
    return false;
}

bool rebindDisconnectedSlot(PlayerRoster* roster,
                            std::uint8_t slot,
                            std::uint8_t newAid)
{
    if (roster == nullptr || !validateRoster(*roster) ||
        slot == 0 || slot >= MaxPlayers ||
        newAid >= MaxPlayers || newAid == roster->hostAid ||
        aidAlreadyConnected(*roster, newAid))
        return false;

    PlayerRosterEntry& entry = roster->entries[slot];
    if (entry.state != RosterState::Disconnected)
        return false;

    if (roster->generation == 0xFFFFFFFFu)
        return false;
    ++roster->generation;
    entry.aid = newAid;
    entry.state = RosterState::Connected;
    refreshChecksum(*roster);
    return true;
}

bool isRosterMessageCurrent(const PlayerRoster& roster,
                            std::uint32_t generation,
                            std::uint32_t checksum)
{
    return validateRoster(roster) &&
           roster.generation == generation &&
           roster.checksum == checksum;
}

} // namespace Blizzard::Coop
