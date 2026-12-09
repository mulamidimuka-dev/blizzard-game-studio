#include "PlayerSlotRegistry.hpp"

namespace Blizzard::Coop {
namespace {

PlayerSlotEntry* findEntry(PlayerSlotRegistry* registry,
                           std::uint8_t slot,
                           std::uint32_t generation)
{
    if (registry == nullptr || slot >= RegistryPlayerCapacity ||
        registry->generation != generation ||
        !validatePlayerRegistry(*registry))
        return nullptr;
    return &registry->entries[slot];
}

} // namespace

bool initializePlayerRegistry(PlayerSlotRegistry* registry,
                               std::uint32_t generation)
{
    if (registry == nullptr || generation == 0)
        return false;

    registry->generation = generation;
    registry->occupiedCount = 0;
    for (std::uint8_t i = 0; i < RegistryPlayerCapacity; ++i) {
        registry->entries[i].object = nullptr;
        registry->entries[i].generation = generation;
        registry->entries[i].slot = i;
        registry->entries[i].state = PlayerRuntimeState::Empty;
    }
    return true;
}

bool validatePlayerRegistry(const PlayerSlotRegistry& registry)
{
    if (registry.generation == 0 ||
        registry.occupiedCount > RegistryPlayerCapacity)
        return false;

    std::uint8_t occupied = 0;
    for (std::uint8_t i = 0; i < RegistryPlayerCapacity; ++i) {
        const PlayerSlotEntry& entry = registry.entries[i];
        if (entry.slot != i || entry.generation != registry.generation)
            return false;

        if (entry.state == PlayerRuntimeState::Empty) {
            if (entry.object != nullptr)
                return false;
            continue;
        }

        if (entry.object == nullptr ||
            entry.state > PlayerRuntimeState::Destroying)
            return false;

        ++occupied;
        for (std::uint8_t j = 0; j < i; ++j) {
            const PlayerSlotEntry& previous = registry.entries[j];
            if (previous.state != PlayerRuntimeState::Empty &&
                previous.object == entry.object)
                return false;
        }
    }
    return occupied == registry.occupiedCount;
}

bool bindPlayerObject(PlayerSlotRegistry* registry,
                      std::uint8_t slot,
                      void* object,
                      std::uint32_t generation)
{
    if (object == nullptr)
        return false;

    PlayerSlotEntry* entry = findEntry(registry, slot, generation);
    if (entry == nullptr || entry->state != PlayerRuntimeState::Empty)
        return false;

    for (std::uint8_t i = 0; i < RegistryPlayerCapacity; ++i) {
        const PlayerSlotEntry& other = registry->entries[i];
        if (other.state != PlayerRuntimeState::Empty && other.object == object)
            return false;
    }

    entry->object = object;
    entry->state = PlayerRuntimeState::Spawned;
    ++registry->occupiedCount;
    return validatePlayerRegistry(*registry);
}

void* getPlayerObject(const PlayerSlotRegistry& registry,
                      std::uint8_t slot,
                      std::uint32_t generation)
{
    if (slot >= RegistryPlayerCapacity ||
        registry.generation != generation ||
        !validatePlayerRegistry(registry))
        return nullptr;

    const PlayerSlotEntry& entry = registry.entries[slot];
    if (entry.state == PlayerRuntimeState::Empty ||
        entry.state == PlayerRuntimeState::Destroying)
        return nullptr;
    return entry.object;
}

bool activatePlayerObject(PlayerSlotRegistry* registry,
                          std::uint8_t slot,
                          std::uint32_t generation)
{
    PlayerSlotEntry* entry = findEntry(registry, slot, generation);
    if (entry == nullptr || entry->state != PlayerRuntimeState::Spawned)
        return false;
    entry->state = PlayerRuntimeState::Active;
    return true;
}

bool markPlayerDead(PlayerSlotRegistry* registry,
                    std::uint8_t slot,
                    std::uint32_t generation)
{
    PlayerSlotEntry* entry = findEntry(registry, slot, generation);
    if (entry == nullptr || entry->state != PlayerRuntimeState::Active)
        return false;
    entry->state = PlayerRuntimeState::Dead;
    return true;
}

bool respawnPlayerObject(PlayerSlotRegistry* registry,
                         std::uint8_t slot,
                         std::uint32_t generation)
{
    PlayerSlotEntry* entry = findEntry(registry, slot, generation);
    if (entry == nullptr || entry->state != PlayerRuntimeState::Dead)
        return false;
    entry->state = PlayerRuntimeState::Active;
    return true;
}

bool setPlayerSpectating(PlayerSlotRegistry* registry,
                         std::uint8_t slot,
                         std::uint32_t generation)
{
    PlayerSlotEntry* entry = findEntry(registry, slot, generation);
    if (entry == nullptr ||
        (entry->state != PlayerRuntimeState::Active &&
         entry->state != PlayerRuntimeState::Dead))
        return false;
    entry->state = PlayerRuntimeState::Spectating;
    return true;
}

bool beginDestroyPlayerObject(PlayerSlotRegistry* registry,
                              std::uint8_t slot,
                              std::uint32_t generation)
{
    PlayerSlotEntry* entry = findEntry(registry, slot, generation);
    if (entry == nullptr || entry->state == PlayerRuntimeState::Empty ||
        entry->state == PlayerRuntimeState::Destroying)
        return false;
    entry->state = PlayerRuntimeState::Destroying;
    return true;
}

bool unbindPlayerObject(PlayerSlotRegistry* registry,
                        std::uint8_t slot,
                        void* expectedObject,
                        std::uint32_t generation)
{
    PlayerSlotEntry* entry = findEntry(registry, slot, generation);
    if (entry == nullptr || expectedObject == nullptr ||
        entry->state != PlayerRuntimeState::Destroying ||
        entry->object != expectedObject)
        return false;

    entry->object = nullptr;
    entry->state = PlayerRuntimeState::Empty;
    --registry->occupiedCount;
    return validatePlayerRegistry(*registry);
}

} // namespace Blizzard::Coop
