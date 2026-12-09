#include "CameraViewBinding.hpp"

namespace Blizzard::Coop {

bool bindLocalCameraView(const PlayerRoster& roster,
                         std::uint8_t localAid,
                         std::uint8_t viewportCount,
                         std::uint8_t viewportIndex,
                         LocalCameraBinding* outBinding)
{
    if (outBinding == nullptr || !validateRoster(roster) ||
        viewportCount == 0 || viewportIndex >= viewportCount)
        return false;

    std::uint8_t slot = InvalidAid;
    if (!findSlotForAid(roster, localAid, &slot))
        return false;

    outBinding->generation = roster.generation;
    outBinding->localAid = localAid;
    outBinding->playerSlot = slot;
    outBinding->viewportIndex = viewportIndex;
    return true;
}

bool isLocalCameraBindingCurrent(const PlayerRoster& roster,
                                 std::uint8_t viewportCount,
                                 const LocalCameraBinding& binding)
{
    if (!validateRoster(roster) ||
        binding.generation != roster.generation ||
        viewportCount == 0 ||
        binding.viewportIndex >= viewportCount)
        return false;

    std::uint8_t currentSlot = InvalidAid;
    return findSlotForAid(roster, binding.localAid, &currentSlot) &&
           currentSlot == binding.playerSlot;
}

} // namespace Blizzard::Coop
