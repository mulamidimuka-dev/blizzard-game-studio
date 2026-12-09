#include "FourPlayerRuntime.hpp"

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

CampaignSave makeSave()
{
    CampaignSave save{};
    save.playerCount = 4;
    for (std::uint8_t i = 0; i < 4; ++i)
        save.players[i] = {5, static_cast<std::int32_t>(100 * i),
                           static_cast<std::int32_t>(i), 0, i, 1, 2};
    return save;
}

PlayerRoster makeRoster()
{
    PlayerRoster roster{};
    initializeRoster(&roster, 800, 2, 0);
    assignClient(&roster, 0, 1);
    assignClient(&roster, 3, 2);
    assignClient(&roster, 1, 3);
    return roster;
}

void testFourDeviceContexts()
{
    const PlayerRoster roster = makeRoster();
    const CampaignSave save = makeSave();
    const std::uint8_t aids[4] = {2, 0, 3, 1};

    for (std::uint8_t slot = 0; slot < 4; ++slot) {
        FourPlayerRuntime runtime{};
        check(initializeFourPlayerRuntime(&runtime, roster, aids[slot], 1, 0, save),
              "four-phone runtime context initializes");
        check(validateFourPlayerRuntime(runtime),
              "runtime context validates all subsystem generations");
        check(runtime.localPlayerSlot == slot,
              "local AID resolves to correct player slot");

        std::array<int, 4> players{{10, 20, 30, 40}};
        bool registered = true;
        for (std::uint8_t i = 0; i < 4; ++i)
            registered = registerRuntimePlayer(&runtime, i, &players[i]) && registered;
        check(registered && validatePlayerRegistry(runtime.playerRegistry),
              "runtime registers four world player objects");

        RoutedPlayerInput input{};
        const ConsoleInputFrame frame{
            aids[slot], roster.generation, 1,
            static_cast<std::uint32_t>(1u << slot),
            static_cast<std::uint32_t>(1u << slot), 0
        };
        check(routeRuntimeInput(&runtime, aids[slot], frame, &input) &&
              input.playerSlot == slot,
              "runtime routes local input to local player");
        check(runtimeActorCanTarget(runtime, slot),
              "runtime actor filter accepts connected local player");
    }
}

void testHostSaveAuthority()
{
    const PlayerRoster roster = makeRoster();
    const CampaignSave save = makeSave();
    FourPlayerRuntime host{};
    FourPlayerRuntime client{};
    initializeFourPlayerRuntime(&host, roster, roster.hostAid, 1, 0, save);
    initializeFourPlayerRuntime(&client, roster, roster.entries[1].aid, 1, 0, save);

    std::array<std::uint8_t, CampaignSaveBlobSize> bytes{};
    std::size_t written = 0;
    check(encodeRuntimeHostSave(host, roster.hostAid, bytes.data(),
                                bytes.size(), &written),
          "host runtime can encode campaign save");
    check(!encodeRuntimeHostSave(client, client.localAid, bytes.data(),
                                 bytes.size(), &written),
          "client runtime cannot author host save");

    CampaignSave decoded{};
    check(decodeRuntimeHostSave(client, roster.hostAid, bytes.data(),
                                written, &decoded),
          "client accepts save from current host");
    check(!decodeRuntimeHostSave(client, client.localAid, bytes.data(),
                                 written, &decoded),
          "client rejects save from another client");
}

void testStaleRuntimeInvalidation()
{
    PlayerRoster roster = makeRoster();
    CampaignSave save = makeSave();
    FourPlayerRuntime runtime{};
    check(initializeFourPlayerRuntime(&runtime, roster, roster.hostAid, 1, 0, save),
          "stale runtime fixture initializes");

    check(disconnectClient(&roster, 0), "roster membership changes");
    runtime.roster = roster;
    check(!validateFourPlayerRuntime(runtime),
          "runtime invalid when subsystem generations are stale");

    check(initializeFourPlayerRuntime(&runtime, roster, roster.hostAid, 1, 0, save),
          "runtime can be rebuilt against new roster");
    check(validateFourPlayerRuntime(runtime),
          "rebuilt runtime validates");
}

void testInvalidContexts()
{
    PlayerRoster roster = makeRoster();
    CampaignSave save = makeSave();
    FourPlayerRuntime runtime{};
    check(!initializeFourPlayerRuntime(nullptr, roster, roster.hostAid, 1, 0, save),
          "null runtime rejected");
    check(!initializeFourPlayerRuntime(&runtime, roster, 4, 1, 0, save),
          "unassigned local AID rejected");
    check(!initializeFourPlayerRuntime(&runtime, roster, roster.hostAid, 0, 0, save),
          "zero viewport count rejected");
    save.playerCount = 5;
    check(!initializeFourPlayerRuntime(&runtime, roster, roster.hostAid, 1, 0, save),
          "invalid campaign save rejected");
}

} // namespace

int main()
{
    testFourDeviceContexts();
    testHostSaveAuthority();
    testStaleRuntimeInvalidation();
    testInvalidContexts();
    std::printf("\nFour-player runtime integration tests: %d passed, %d failed.\n",
                passes, failures);
    return failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
