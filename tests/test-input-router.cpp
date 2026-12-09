#include "InputRouter.hpp"

#include <cstdio>
#include <cstdlib>

using namespace Blizzard::Coop;

namespace {
int passes = 0;
int failures = 0;

void check(bool condition, const char* name)
{
    if (condition) {
        ++passes;
        std::printf("PASS: %s\n", name);
    } else {
        ++failures;
        std::printf("FAIL: %s\n", name);
    }
}

ConsoleInputFrame makeFrame(std::uint8_t aid,
                            std::uint32_t generation,
                            std::uint16_t sequence,
                            std::uint32_t pressed)
{
    return {aid, generation, sequence, pressed, pressed, 0};
}

void testFourIndependentStreams()
{
    PlayerRoster roster{};
    InputRouterState router{};
    initializeRoster(&roster, 100, 2, 0);
    assignClient(&roster, 0, 1);
    assignClient(&roster, 3, 2);
    assignClient(&roster, 1, 3);
    check(resetInputRouter(roster, &router), "input router initializes");

    const std::uint8_t aids[4] = {2, 0, 3, 1};
    for (std::uint8_t slot = 0; slot < 4; ++slot) {
        RoutedPlayerInput output{};
        const auto frame = makeFrame(aids[slot], roster.generation, 1,
                                     static_cast<std::uint32_t>(1u << slot));
        check(routeConsoleInput(roster, &router, aids[slot], frame, &output),
              "console input frame routes");
        check(output.playerSlot == slot &&
              output.buttonsPressed == (1u << slot),
              "input reaches only its assigned player slot");
    }
}

void testIdentityAndGenerationRejections()
{
    PlayerRoster roster{};
    InputRouterState router{};
    RoutedPlayerInput output{};
    initializeRoster(&roster, 200, 0, 0);
    assignClient(&roster, 1, 1);
    resetInputRouter(roster, &router);

    auto frame = makeFrame(1, roster.generation, 1, 0x10);
    check(!routeConsoleInput(roster, &router, 0, frame, &output),
          "payload AID must match transport sender");
    check(!routeConsoleInput(roster, &router, 4,
                             makeFrame(4, roster.generation, 1, 0x10), &output),
          "out-of-range transport AID rejected");
    check(!routeConsoleInput(roster, &router, 3,
                             makeFrame(3, roster.generation, 1, 0x10), &output),
          "unassigned console rejected");
    check(!routeConsoleInput(roster, &router, 1,
                             makeFrame(1, roster.generation + 1, 2, 0x10), &output),
          "stale roster generation rejected");

    assignClient(&roster, 2, 2);
    check(!routeConsoleInput(roster, &router, 1,
                             makeFrame(1, roster.generation, 2, 0x10), &output),
          "router rejects changed roster until reset");
    check(resetInputRouter(roster, &router),
          "router resets to new roster generation");
    check(routeConsoleInput(roster, &router, 1,
                            makeFrame(1, roster.generation, 1, 0x10), &output),
          "input routes after generation reset");
}

void testSequenceOrderingAndWrap()
{
    PlayerRoster roster{};
    InputRouterState router{};
    RoutedPlayerInput output{};
    initializeRoster(&roster, 300, 3, 0);
    assignClient(&roster, 1, 1);
    resetInputRouter(roster, &router);

    check(routeConsoleInput(roster, &router, 1,
                            makeFrame(1, roster.generation, 10, 1), &output),
          "first sequence accepted");
    check(!routeConsoleInput(roster, &router, 1,
                             makeFrame(1, roster.generation, 10, 2), &output),
          "duplicate sequence rejected");
    check(!routeConsoleInput(roster, &router, 1,
                             makeFrame(1, roster.generation, 9, 2), &output),
          "older sequence rejected");
    check(routeConsoleInput(roster, &router, 1,
                            makeFrame(1, roster.generation, 11, 4), &output),
          "newer sequence accepted");

    check(resetInputRouter(roster, &router), "sequence router reset");
    check(routeConsoleInput(roster, &router, 1,
                            makeFrame(1, roster.generation, 65535, 8), &output),
          "high sequence accepted as first frame");
    check(routeConsoleInput(roster, &router, 1,
                            makeFrame(1, roster.generation, 0, 16), &output),
          "sequence wrap from 65535 to zero accepted");
}

void testDisconnectIsolation()
{
    PlayerRoster roster{};
    InputRouterState router{};
    RoutedPlayerInput output{};
    initializeRoster(&roster, 400, 2, 0);
    assignClient(&roster, 0, 1);
    resetInputRouter(roster, &router);

    check(disconnectClient(&roster, 0), "client disconnect updates roster");
    check(resetInputRouter(roster, &router), "router resets after disconnect");
    check(!routeConsoleInput(roster, &router, 0,
                             makeFrame(0, roster.generation, 1, 0x20), &output),
          "disconnected AID cannot send player input");
}

} // namespace

int main()
{
    testFourIndependentStreams();
    testIdentityAndGenerationRejections();
    testSequenceOrderingAndWrap();
    testDisconnectIsolation();
    std::printf("\nInput router tests: %d passed, %d failed.\n", passes, failures);
    return failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
