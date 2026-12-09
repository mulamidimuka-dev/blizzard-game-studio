#include "PlayerSlotRegistry.hpp"

#include <array>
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

void testFourSlotRegistration()
{
    PlayerSlotRegistry registry{};
    std::array<int, 4> objects{{10, 20, 30, 40}};
    bool ok = initializePlayerRegistry(&registry, 100);
    for (std::uint8_t i = 0; i < 4 && ok; ++i)
        ok = bindPlayerObject(&registry, i, &objects[i], 100);

    check(ok, "four unique player objects register");
    check(validatePlayerRegistry(registry), "four-slot registry validates");
    check(registry.occupiedCount == 4, "occupied count reaches four");
    for (std::uint8_t i = 0; i < 4; ++i)
        check(getPlayerObject(registry, i, 100) == &objects[i],
              "slot lookup returns the correct object");
}

void testRegistrationRejections()
{
    PlayerSlotRegistry registry{};
    int objectA = 1;
    int objectB = 2;
    check(!initializePlayerRegistry(nullptr, 1), "null registry rejected");
    check(!initializePlayerRegistry(&registry, 0), "zero generation rejected");
    check(initializePlayerRegistry(&registry, 7), "registry initializes");
    check(!bindPlayerObject(&registry, 0, nullptr, 7), "null object rejected");
    check(!bindPlayerObject(&registry, 4, &objectA, 7), "invalid slot rejected");
    check(!bindPlayerObject(&registry, 0, &objectA, 8), "stale generation rejected");
    check(bindPlayerObject(&registry, 0, &objectA, 7), "valid object registered");
    check(!bindPlayerObject(&registry, 1, &objectA, 7),
          "same object cannot occupy two slots");
    check(!bindPlayerObject(&registry, 0, &objectB, 7),
          "occupied slot cannot be overwritten");
    check(getPlayerObject(registry, 0, 8) == nullptr,
          "stale generation lookup returns null");
}

void testLifecycle()
{
    PlayerSlotRegistry registry{};
    int player = 99;
    initializePlayerRegistry(&registry, 12);
    bindPlayerObject(&registry, 2, &player, 12);

    check(!activatePlayerObject(&registry, 1, 12),
          "empty slot cannot activate");
    check(activatePlayerObject(&registry, 2, 12),
          "spawned object activates");
    check(!activatePlayerObject(&registry, 2, 12),
          "active object cannot activate twice");
    check(markPlayerDead(&registry, 2, 12), "active object can enter dead state");
    check(respawnPlayerObject(&registry, 2, 12), "dead object can respawn");
    check(setPlayerSpectating(&registry, 2, 12), "active object can spectate");
    check(!getPlayerObject(registry, 2, 12) == false,
          "spectating object remains registered");
    check(beginDestroyPlayerObject(&registry, 2, 12),
          "registered object enters destroying state");
    check(getPlayerObject(registry, 2, 12) == nullptr,
          "destroying object is hidden from gameplay lookup");
    check(!unbindPlayerObject(&registry, 2, &player, 11),
          "stale generation cannot unbind object");
    check(!unbindPlayerObject(&registry, 2, &player, 12) == false,
          "object unbind succeeds only after destroy transition");
    check(registry.occupiedCount == 0, "unbind decrements occupied count");
    check(validatePlayerRegistry(registry), "registry validates after teardown");
}

void testPointerMismatch()
{
    PlayerSlotRegistry registry{};
    int expected = 1;
    int other = 2;
    initializePlayerRegistry(&registry, 3);
    bindPlayerObject(&registry, 0, &expected, 3);
    beginDestroyPlayerObject(&registry, 0, 3);
    check(!unbindPlayerObject(&registry, 0, &other, 3),
          "wrong object pointer cannot clear slot");
    check(unbindPlayerObject(&registry, 0, &expected, 3),
          "matching object pointer clears slot");
}

} // namespace

int main()
{
    testFourSlotRegistration();
    testRegistrationRejections();
    testLifecycle();
    testPointerMismatch();
    std::printf("\nPlayer registry tests: %d passed, %d failed.\n", passes, failures);
    return failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
