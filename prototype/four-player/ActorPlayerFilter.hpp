#pragma once

#include "PlayerRoster.hpp"
#include <cstdint>

namespace Blizzard::Coop {

using PlayerSlotMask = std::uint8_t;
constexpr PlayerSlotMask AllPlayerSlotsMask = 0x0F;

bool isValidPlayerSlotMask(PlayerSlotMask mask);
bool makePlayerSlotMask(std::uint8_t slot, PlayerSlotMask* outMask);
bool addPlayerSlotToMask(PlayerSlotMask* mask, std::uint8_t slot);
bool removePlayerSlotFromMask(PlayerSlotMask* mask, std::uint8_t slot);
bool playerSlotMaskContains(PlayerSlotMask mask, std::uint8_t slot);

struct ActorPlayerFilter {
    std::uint32_t generation;
    PlayerSlotMask ownerMask;
    PlayerSlotMask targetMask;
};

bool initializeActorPlayerFilter(ActorPlayerFilter* filter,
                                 std::uint32_t generation);
bool setActorOwnerAllowed(ActorPlayerFilter* filter,
                          std::uint8_t slot,
                          bool allowed);
bool setActorTargetAllowed(ActorPlayerFilter* filter,
                           std::uint8_t slot,
                           bool allowed);
bool actorCanInteractWithPlayer(const ActorPlayerFilter& filter,
                                const PlayerRoster& roster,
                                std::uint8_t slot);

} // namespace Blizzard::Coop
