#include "CameraViewBinding.hpp"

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

void testFourLocalDevices()
{
    PlayerRoster roster{};
    initializeRoster(&roster, 600, 1, 0);
    assignClient(&roster, 3, 1);
    assignClient(&roster, 0, 2);
    assignClient(&roster, 2, 3);

    const std::uint8_t aids[4] = {1, 3, 0, 2};
    for (std::uint8_t slot = 0; slot < 4; ++slot) {
        LocalCameraBinding binding{};
        check(bindLocalCameraView(roster, aids[slot], 1, 0, &binding),
              "device binds its local camera");
        check(binding.playerSlot == slot && binding.viewportIndex == 0,
              "camera follows local player slot, not AID");
        check(isLocalCameraBindingCurrent(roster, 1, binding),
              "local camera binding validates");
    }
}

void testViewportSeparation()
{
    PlayerRoster roster{};
    LocalCameraBinding top{};
    LocalCameraBinding bottom{};
    initializeRoster(&roster, 601, 0, 0);
    assignClient(&roster, 1, 1);

    check(bindLocalCameraView(roster, 1, 2, 0, &top),
          "first available viewport can be selected");
    check(bindLocalCameraView(roster, 1, 2, 1, &bottom),
          "second available viewport can be selected");
    check(top.playerSlot == bottom.playerSlot &&
          top.viewportIndex != bottom.viewportIndex,
          "viewport index is independent of player slot");
    check(!bindLocalCameraView(roster, 1, 0, 0, &top),
          "zero viewports rejected");
    check(!bindLocalCameraView(roster, 1, 2, 2, &top),
          "out-of-range viewport rejected");
}

void testStaleAndDisconnectedBindings()
{
    PlayerRoster roster{};
    LocalCameraBinding binding{};
    initializeRoster(&roster, 602, 2, 0);
    assignClient(&roster, 0, 1);
    bindLocalCameraView(roster, 0, 1, 0, &binding);

    check(disconnectClient(&roster, 0), "camera owner disconnects");
    check(!isLocalCameraBindingCurrent(roster, 1, binding),
          "old camera binding invalid after roster generation change");
    check(!bindLocalCameraView(roster, 0, 1, 0, &binding),
          "disconnected AID cannot own local camera");

    check(!bindLocalCameraView(roster, 3, 1, 0, nullptr),
          "null binding output rejected");
}

} // namespace

int main()
{
    testFourLocalDevices();
    testViewportSeparation();
    testStaleAndDisconnectedBindings();
    std::printf("\nCamera view binding tests: %d passed, %d failed.\n", passes, failures);
    return failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
