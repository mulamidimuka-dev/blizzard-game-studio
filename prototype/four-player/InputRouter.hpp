#pragma once

#include "PlayerRoster.hpp"
#include <cstdint>

namespace Blizzard::Coop {

struct ConsoleInputFrame {
    std::uint8_t aid;
    std::uint32_t generation;
    std::uint16_t sequence;
    std::uint32_t buttonsPressed;
    std::uint32_t buttonsHeld;
    std::uint32_t buttonsReleased;
};

struct RoutedPlayerInput {
    std::uint8_t playerSlot;
    std::uint32_t generation;
    std::uint16_t sequence;
    std::uint32_t buttonsPressed;
    std::uint32_t buttonsHeld;
    std::uint32_t buttonsReleased;
};

struct InputRouterState {
    std::uint32_t generation;
    std::uint8_t sequenceSeenMask;
    std::uint16_t lastSequence[MaxPlayers];
};

bool resetInputRouter(const PlayerRoster& roster, InputRouterState* router);

bool routeConsoleInput(const PlayerRoster& roster,
                       InputRouterState* router,
                       std::uint8_t transportSenderAid,
                       const ConsoleInputFrame& frame,
                       RoutedPlayerInput* outInput);

} // namespace Blizzard::Coop
