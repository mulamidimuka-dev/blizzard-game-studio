#include "InputRouter.hpp"

namespace Blizzard::Coop {
namespace {

bool isNewerSequence(std::uint16_t candidate, std::uint16_t previous)
{
    const std::uint16_t delta = static_cast<std::uint16_t>(candidate - previous);
    return delta != 0 && delta < 0x8000u;
}

} // namespace

bool resetInputRouter(const PlayerRoster& roster, InputRouterState* router)
{
    if (router == nullptr || !validateRoster(roster))
        return false;

    router->generation = roster.generation;
    router->sequenceSeenMask = 0;
    for (std::uint8_t slot = 0; slot < MaxPlayers; ++slot)
        router->lastSequence[slot] = 0;
    return true;
}

bool routeConsoleInput(const PlayerRoster& roster,
                       InputRouterState* router,
                       std::uint8_t transportSenderAid,
                       const ConsoleInputFrame& frame,
                       RoutedPlayerInput* outInput)
{
    if (router == nullptr || outInput == nullptr ||
        !validateRoster(roster) ||
        router->generation != roster.generation ||
        frame.generation != roster.generation ||
        transportSenderAid >= MaxPlayers ||
        frame.aid != transportSenderAid)
        return false;

    std::uint8_t slot = InvalidAid;
    if (!findSlotForAid(roster, transportSenderAid, &slot))
        return false;

    const std::uint8_t slotBit = static_cast<std::uint8_t>(1u << slot);
    if ((router->sequenceSeenMask & slotBit) != 0 &&
        !isNewerSequence(frame.sequence, router->lastSequence[slot]))
        return false;

    RoutedPlayerInput routed{};
    routed.playerSlot = slot;
    routed.generation = frame.generation;
    routed.sequence = frame.sequence;
    routed.buttonsPressed = frame.buttonsPressed;
    routed.buttonsHeld = frame.buttonsHeld;
    routed.buttonsReleased = frame.buttonsReleased;

    router->lastSequence[slot] = frame.sequence;
    router->sequenceSeenMask = static_cast<std::uint8_t>(
        router->sequenceSeenMask | slotBit);
    *outInput = routed;
    return true;
}

} // namespace Blizzard::Coop
