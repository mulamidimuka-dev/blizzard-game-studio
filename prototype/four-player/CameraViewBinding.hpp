#pragma once

#include "PlayerRoster.hpp"
#include <cstdint>

namespace Blizzard::Coop {

struct LocalCameraBinding {
    std::uint32_t generation;
    std::uint8_t localAid;
    std::uint8_t playerSlot;
    std::uint8_t viewportIndex;
};

bool bindLocalCameraView(const PlayerRoster& roster,
                         std::uint8_t localAid,
                         std::uint8_t viewportCount,
                         std::uint8_t viewportIndex,
                         LocalCameraBinding* outBinding);

bool isLocalCameraBindingCurrent(const PlayerRoster& roster,
                                 std::uint8_t viewportCount,
                                 const LocalCameraBinding& binding);

} // namespace Blizzard::Coop
