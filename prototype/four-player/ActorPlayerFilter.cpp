#include "ActorPlayerFilter.hpp"

namespace Blizzard::Coop {

bool isValidPlayerSlotMask(PlayerSlotMask mask)
{
    return (mask & static_cast<PlayerSlotMask>(~AllPlayerSlotsMask)) == 0;
}

bool makePlayerSlotMask(std::uint8_t slot, PlayerSlotMask* outMask)
{
    if (outMask == nullptr || slot >= MaxPlayers)
        return false;
    *outMask = static_cast<PlayerSlotMask>(1u << slot);
    return true;
}

bool addPlayerSlotToMask(PlayerSlotMask* mask, std::uint8_t slot)
{
    PlayerSlotMask bit = 0;
    if (mask == nullptr || !isValidPlayerSlotMask(*mask) ||
        !makePlayerSlotMask(slot, &bit))
        return false;
    *mask = static_cast<PlayerSlotMask>(*mask | bit);
    return true;
}

bool removePlayerSlotFromMask(PlayerSlotMask* mask, std::uint8_t slot)
{
    PlayerSlotMask bit = 0;
    if (mask == nullptr || !isValidPlayerSlotMask(*mask) ||
        !makePlayerSlotMask(slot, &bit))
        return false;
    *mask = static_cast<PlayerSlotMask>(*mask & static_cast<PlayerSlotMask>(~bit));
    return true;
}

bool playerSlotMaskContains(PlayerSlotMask mask, std::uint8_t slot)
{
    PlayerSlotMask bit = 0;
    return isValidPlayerSlotMask(mask) &&
           makePlayerSlotMask(slot, &bit) &&
           (mask & bit) != 0;
}

bool initializeActorPlayerFilter(ActorPlayerFilter* filter,
                                 std::uint32_t generation)
{
    if (filter == nullptr || generation == 0)
        return false;
    filter->generation = generation;
    filter->ownerMask = 0;
    filter->targetMask = AllPlayerSlotsMask;
    return true;
}

bool setActorOwnerAllowed(ActorPlayerFilter* filter,
                          std::uint8_t slot,
                          bool allowed)
{
    if (filter == nullptr || filter->generation == 0 || slot >= MaxPlayers ||
        !isValidPlayerSlotMask(filter->ownerMask))
        return false;

    if (allowed)
        return addPlayerSlotToMask(&filter->ownerMask, slot);
    return removePlayerSlotFromMask(&filter->ownerMask, slot);
}

bool setActorTargetAllowed(ActorPlayerFilter* filter,
                           std::uint8_t slot,
                           bool allowed)
{
    if (filter == nullptr || filter->generation == 0 || slot >= MaxPlayers ||
        !isValidPlayerSlotMask(filter->targetMask))
        return false;

    if (allowed)
        return addPlayerSlotToMask(&filter->targetMask, slot);
    return removePlayerSlotFromMask(&filter->targetMask, slot);
}

bool actorCanInteractWithPlayer(const ActorPlayerFilter& filter,
                                const PlayerRoster& roster,
                                std::uint8_t slot)
{
    if (filter.generation == 0 ||
        filter.generation != roster.generation ||
        !validateRoster(roster) ||
        slot >= MaxPlayers ||
        !isValidPlayerSlotMask(filter.ownerMask) ||
        !isValidPlayerSlotMask(filter.targetMask) ||
        roster.entries[slot].state != RosterState::Connected)
        return false;

    return playerSlotMaskContains(filter.targetMask, slot);
}

} // namespace Blizzard::Coop
