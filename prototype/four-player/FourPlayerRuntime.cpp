#include "FourPlayerRuntime.hpp"

namespace Blizzard::Coop {

bool initializeFourPlayerRuntime(FourPlayerRuntime* runtime,
                                 const PlayerRoster& roster,
                                 std::uint8_t localAid,
                                 std::uint8_t viewportCount,
                                 std::uint8_t viewportIndex,
                                 const CampaignSave& save)
{
    if (runtime == nullptr || !validateRoster(roster) ||
        !validateCampaignSave(save))
        return false;

    std::uint8_t localSlot = InvalidAid;
    if (!findSlotForAid(roster, localAid, &localSlot))
        return false;

    FourPlayerRuntime initialized{};
    initialized.roster = roster;
    initialized.campaignSave = save;
    initialized.localAid = localAid;
    initialized.localPlayerSlot = localSlot;
    initialized.viewportCount = viewportCount;
    initialized.initialized = false;

    if (!resetInputRouter(initialized.roster, &initialized.inputRouter) ||
        !initializePlayerRegistry(&initialized.playerRegistry, roster.generation) ||
        !initializeActorPlayerFilter(&initialized.actorFilter, roster.generation) ||
        !bindLocalCameraView(initialized.roster, localAid, viewportCount,
                             viewportIndex, &initialized.camera))
        return false;

    initialized.initialized = true;
    if (!validateFourPlayerRuntime(initialized))
        return false;

    *runtime = initialized;
    return true;
}

bool validateFourPlayerRuntime(const FourPlayerRuntime& runtime)
{
    if (!runtime.initialized ||
        !validateRoster(runtime.roster) ||
        !validateCampaignSave(runtime.campaignSave) ||
        runtime.inputRouter.generation != runtime.roster.generation ||
        !validatePlayerRegistry(runtime.playerRegistry) ||
        runtime.playerRegistry.generation != runtime.roster.generation ||
        runtime.actorFilter.generation != runtime.roster.generation ||
        !isLocalCameraBindingCurrent(runtime.roster,
                                     runtime.viewportCount,
                                     runtime.camera))
        return false;

    std::uint8_t slot = InvalidAid;
    return findSlotForAid(runtime.roster, runtime.localAid, &slot) &&
           slot == runtime.localPlayerSlot;
}

bool routeRuntimeInput(FourPlayerRuntime* runtime,
                       std::uint8_t transportSenderAid,
                       const ConsoleInputFrame& frame,
                       RoutedPlayerInput* outInput)
{
    if (runtime == nullptr || !validateFourPlayerRuntime(*runtime))
        return false;
    return routeConsoleInput(runtime->roster, &runtime->inputRouter,
                             transportSenderAid, frame, outInput);
}

bool registerRuntimePlayer(FourPlayerRuntime* runtime,
                           std::uint8_t slot,
                           void* playerObject)
{
    if (runtime == nullptr || !validateFourPlayerRuntime(*runtime))
        return false;
    return bindPlayerObject(&runtime->playerRegistry, slot, playerObject,
                            runtime->roster.generation);
}

bool runtimeActorCanTarget(const FourPlayerRuntime& runtime,
                           std::uint8_t playerSlot)
{
    return validateFourPlayerRuntime(runtime) &&
           actorCanInteractWithPlayer(runtime.actorFilter,
                                      runtime.roster, playerSlot);
}

bool encodeRuntimeHostSave(const FourPlayerRuntime& runtime,
                           std::uint8_t localTransportAid,
                           std::uint8_t* output,
                           std::size_t capacity,
                           std::size_t* written)
{
    if (!validateFourPlayerRuntime(runtime) ||
        runtime.localAid != runtime.roster.hostAid ||
        localTransportAid != runtime.roster.hostAid)
        return false;

    return encodeCampaignSave(runtime.campaignSave, output, capacity, written);
}

bool decodeRuntimeHostSave(const FourPlayerRuntime& runtime,
                           std::uint8_t transportSenderAid,
                           const std::uint8_t* data,
                           std::size_t length,
                           CampaignSave* outSave)
{
    if (!validateFourPlayerRuntime(runtime))
        return false;
    return decodeHostCampaignSave(runtime.roster, transportSenderAid,
                                  data, length, outSave);
}

} // namespace Blizzard::Coop
