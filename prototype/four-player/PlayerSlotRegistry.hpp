#pragma once

#include <cstdint>

namespace Blizzard::Coop {

constexpr std::uint8_t RegistryPlayerCapacity = 4;

enum class PlayerRuntimeState : std::uint8_t {
    Empty = 0,
    Spawned = 1,
    Active = 2,
    Dead = 3,
    Spectating = 4,
    Destroying = 5
};

struct PlayerSlotEntry {
    void* object;
    std::uint32_t generation;
    std::uint8_t slot;
    PlayerRuntimeState state;
};

struct PlayerSlotRegistry {
    std::uint32_t generation;
    std::uint8_t occupiedCount;
    PlayerSlotEntry entries[RegistryPlayerCapacity];
};

bool initializePlayerRegistry(PlayerSlotRegistry* registry,
                              std::uint32_t generation);
bool validatePlayerRegistry(const PlayerSlotRegistry& registry);

bool bindPlayerObject(PlayerSlotRegistry* registry,
                      std::uint8_t slot,
                      void* object,
                      std::uint32_t generation);

void* getPlayerObject(const PlayerSlotRegistry& registry,
                      std::uint8_t slot,
                      std::uint32_t generation);

bool activatePlayerObject(PlayerSlotRegistry* registry,
                          std::uint8_t slot,
                          std::uint32_t generation);
bool markPlayerDead(PlayerSlotRegistry* registry,
                    std::uint8_t slot,
                    std::uint32_t generation);
bool respawnPlayerObject(PlayerSlotRegistry* registry,
                         std::uint8_t slot,
                         std::uint32_t generation);
bool setPlayerSpectating(PlayerSlotRegistry* registry,
                         std::uint8_t slot,
                         std::uint32_t generation);
bool beginDestroyPlayerObject(PlayerSlotRegistry* registry,
                              std::uint8_t slot,
                              std::uint32_t generation);
bool unbindPlayerObject(PlayerSlotRegistry* registry,
                        std::uint8_t slot,
                        void* expectedObject,
                        std::uint32_t generation);

} // namespace Blizzard::Coop
