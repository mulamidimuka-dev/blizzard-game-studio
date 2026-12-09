#pragma once

#include "ActorPlayerFilter.hpp"
#include "CameraViewBinding.hpp"
#include "CampaignSave.hpp"
#include "InputRouter.hpp"
#include "LobbySession.hpp"
#include "PlayerSlotRegistry.hpp"

namespace Blizzard::Coop {

struct FourPlayerRuntime {
    PlayerRoster roster;
    InputRouterState inputRouter;
    PlayerSlotRegistry playerRegistry;
    ActorPlayerFilter actorFilter;
    LocalCameraBinding camera;
    CampaignSave campaignSave;
    std::uint8_t localAid;
    std::uint8_t localPlayerSlot;
    std::uint8_t viewportCount;
    bool initialized;
};

bool initializeFourPlayerRuntime(FourPlayerRuntime* runtime,
                                 const PlayerRoster& roster,
                                 std::uint8_t localAid,
                                 std::uint8_t viewportCount,
                                 std::uint8_t viewportIndex,
                                 const CampaignSave& save);

bool validateFourPlayerRuntime(const FourPlayerRuntime& runtime);

bool routeRuntimeInput(FourPlayerRuntime* runtime,
                       std::uint8_t transportSenderAid,
                       const ConsoleInputFrame& frame,
                       RoutedPlayerInput* outInput);

bool registerRuntimePlayer(FourPlayerRuntime* runtime,
                           std::uint8_t slot,
                           void* playerObject);

bool runtimeActorCanTarget(const FourPlayerRuntime& runtime,
                           std::uint8_t playerSlot);

bool encodeRuntimeHostSave(const FourPlayerRuntime& runtime,
                           std::uint8_t localTransportAid,
                           std::uint8_t* output,
                           std::size_t capacity,
                           std::size_t* written);

bool decodeRuntimeHostSave(const FourPlayerRuntime& runtime,
                           std::uint8_t transportSenderAid,
                           const std::uint8_t* data,
                           std::size_t length,
                           CampaignSave* outSave);

} // namespace Blizzard::Coop
