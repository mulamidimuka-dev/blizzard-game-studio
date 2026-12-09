#include "ActorPlayerFilter.hpp"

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

void testFourBitMasks()
{
    PlayerSlotMask mask = 0;
    for (std::uint8_t slot = 0; slot < 4; ++slot)
        check(addPlayerSlotToMask(&mask, slot), "player slot bit can be added");
    check(mask == 0x0F, "four slots occupy exactly the low four bits");
    check(isValidPlayerSlotMask(mask), "four-bit mask validates");
    check(!isValidPlayerSlotMask(0x10), "fifth player bit rejected");

    for (std::uint8_t slot = 0; slot < 4; ++slot)
        check(playerSlotMaskContains(mask, slot), "mask contains each slot");

    check(removePlayerSlotFromMask(&mask, 2), "slot bit can be removed");
    check(!playerSlotMaskContains(mask, 2), "removed slot bit is absent");
    check(!addPlayerSlotToMask(&mask, 4), "invalid slot cannot be added");
    check(!removePlayerSlotFromMask(&mask, 4), "invalid slot cannot be removed");
    check(!playerSlotMaskContains(mask, 4), "invalid slot lookup rejected");
}

void testActorFilter()
{
    PlayerRoster roster{};
    ActorPlayerFilter filter{};
    initializeRoster(&roster, 500, 3, 0);
    assignClient(&roster, 0, 1);
    assignClient(&roster, 2, 2);

    check(initializeActorPlayerFilter(&filter, roster.generation),
          "actor filter initializes");
    check(filter.targetMask == AllPlayerSlotsMask,
          "new actor filter targets all four logical slots");
    check(setActorOwnerAllowed(&filter, 2, true),
          "actor owner slot can be set");
    check(playerSlotMaskContains(filter.ownerMask, 2),
          "actor owner mask stores slot identity");
    check(setActorTargetAllowed(&filter, 1, false),
          "actor target slot can be excluded");
    check(!actorCanInteractWithPlayer(filter, roster, 1),
          "excluded target slot is blocked");
    check(actorCanInteractWithPlayer(filter, roster, 0),
          "connected allowed player remains targetable");
    check(actorCanInteractWithPlayer(filter, roster, 2),
          "second connected player remains targetable");
    check(!actorCanInteractWithPlayer(filter, roster, 3),
          "empty player slot is not targetable");

    check(disconnectClient(&roster, 0), "client disconnects");
    check(!actorCanInteractWithPlayer(filter, roster, 0),
          "disconnected player is not targetable");
    check(!actorCanInteractWithPlayer(filter, roster, 2),
          "old filter generation is stale after roster update");
    check(initializeActorPlayerFilter(&filter, roster.generation),
          "actor filter can be rebound to new generation");
    check(actorCanInteractWithPlayer(filter, roster, 2),
          "current connected player is targetable after refresh");
}

} // namespace

int main()
{
    testFourBitMasks();
    testActorFilter();
    std::printf("\nActor player filter tests: %d passed, %d failed.\n", passes, failures);
    return failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
