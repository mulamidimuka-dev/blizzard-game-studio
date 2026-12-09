#include "PlayerRoster.hpp"

#include <array>
#include <cstdio>
#include <cstdlib>

using namespace Blizzard::Coop;

namespace {

int failures = 0;
int passes = 0;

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

bool nextPermutation(std::array<std::uint8_t, 3>& values)
{
    int i = 1;
    while (i >= 0 && values[i] >= values[i + 1])
        --i;
    if (i < 0)
        return false;

    int j = 2;
    while (values[j] <= values[i])
        --j;

    const auto tmp = values[i];
    values[i] = values[j];
    values[j] = tmp;

    for (int left = i + 1, right = 2; left < right; ++left, --right) {
        const auto swap = values[left];
        values[left] = values[right];
        values[right] = swap;
    }
    return true;
}

void testAllAidPermutations()
{
    std::uint32_t cases = 0;
    for (std::uint8_t hostAid = 0; hostAid < MaxPlayers; ++hostAid) {
        std::array<std::uint8_t, 3> clients{};
        std::uint8_t at = 0;
        for (std::uint8_t aid = 0; aid < MaxPlayers; ++aid) {
            if (aid != hostAid)
                clients[at++] = aid;
        }

        do {
            PlayerRoster roster{};
            bool ok = initializeRoster(&roster, 100u + cases, hostAid, 0);
            for (std::uint8_t i = 0; i < 3 && ok; ++i)
                ok = assignClient(&roster, clients[i], static_cast<std::uint8_t>(i + 1));

            ok = ok && validateRoster(roster) &&
                 connectedPlayerCount(roster) == 4;

            std::uint8_t slot = InvalidAid;
            ok = ok && findSlotForAid(roster, hostAid, &slot) && slot == 0;

            for (std::uint8_t i = 0; i < 3 && ok; ++i) {
                slot = InvalidAid;
                ok = findSlotForAid(roster, clients[i], &slot) && slot == i + 1;
            }

            ++cases;
            if (!ok) {
                check(false, "all host/client AID permutations map uniquely");
                return;
            }
        } while (nextPermutation(clients));
    }
    check(cases == 24, "all 24 host/client AID permutations map uniquely");
}

void testRejections()
{
    PlayerRoster roster{};
    check(!initializeRoster(nullptr, 1, 0, 0), "null roster rejected");
    check(!initializeRoster(&roster, 0, 0, 0), "zero generation rejected");
    check(!initializeRoster(&roster, 1, 4, 0), "out-of-range host AID rejected");

    check(initializeRoster(&roster, 7, 2, 0), "valid host roster initialized");
    check(!assignClient(&roster, 2, 1), "host AID cannot be assigned twice");
    check(!assignClient(&roster, 4, 1), "out-of-range client AID rejected");
    check(assignClient(&roster, 0, 1), "client AID independent of host AID accepted");
    check(!assignClient(&roster, 0, 2), "duplicate connected AID rejected");
    check(!assignClient(&roster, 1, 2) ? false : true, "second distinct client accepted");
    check(assignClient(&roster, 3, 3), "fourth participant fills final slot");
    check(!assignClient(&roster, 1, 4), "fifth participant rejected");
    check(validateRoster(roster), "full four-player roster validates");

    std::uint8_t slot = 0;
    check(!findSlotForAid(roster, 4, &slot), "lookup rejects out-of-range AID");
    check(!findSlotForAid(roster, 0, nullptr), "lookup rejects null output pointer");
    check(!findAidForSlot(roster, 4, &slot), "lookup rejects out-of-range slot");
    check(!isRosterMessageCurrent(roster, 6, roster.checksum), "stale generation rejected");
    check(!isRosterMessageCurrent(roster, roster.generation, roster.checksum ^ 1u),
          "stale checksum rejected");
}

void testDisconnectAndRebind()
{
    PlayerRoster roster{};
    bool ok = initializeRoster(&roster, 42, 3, 0) &&
              assignClient(&roster, 1, 1) &&
              assignClient(&roster, 0, 2);

    check(ok, "disconnect fixture initialized");
    check(!disconnectClient(&roster, 3), "host disconnect cannot preserve active roster");
    const std::uint32_t beforeDisconnectGeneration = roster.generation;
    const std::uint32_t beforeDisconnectChecksum = roster.checksum;
    check(disconnectClient(&roster, 1), "client disconnect marks its slot reserved");
    check(roster.generation == beforeDisconnectGeneration + 1,
          "membership change advances roster generation");
    check(!isRosterMessageCurrent(roster, beforeDisconnectGeneration,
                                  beforeDisconnectChecksum),
          "pre-disconnect roster message becomes stale");
    check(validateRoster(roster), "roster remains valid after disconnect");
    check(connectedPlayerCount(roster) == 2, "connected count excludes disconnected slot");

    std::uint8_t slot = InvalidAid;
    check(!findSlotForAid(roster, 1, &slot), "disconnected AID no longer maps to active slot");
    check(!findAidForSlot(roster, 1, &slot), "disconnected slot has no active AID");
    check(assignClient(&roster, 2, 3), "new client fills free slot without stealing reserved slot");
    check(rebindDisconnectedSlot(&roster, 1, 1), "host-authorized rebind fills reserved slot");
    check(validateRoster(roster), "roster validates after rebind");
    check(findSlotForAid(roster, 1, &slot) && slot == 1, "rebound AID maps to original slot");
    check(!rebindDisconnectedSlot(&roster, 0, 1), "host slot cannot be rebound as a client");

    PlayerRoster exhausted{};
    initializeRoster(&exhausted, 0xFFFFFFFFu, 0, 0);
    check(!assignClient(&exhausted, 1, 1),
          "generation overflow prevents unsafe membership change");
    check(validateRoster(exhausted) && exhausted.playerCount == 1,
          "overflow rejection leaves roster unchanged");
}

void testCorruptionDetection()
{
    PlayerRoster roster{};
    initializeRoster(&roster, 9, 0, 0);
    roster.entries[0].characterId = 2;
    check(!validateRoster(roster), "tampered roster field fails checksum validation");

    initializeRoster(&roster, 10, 0, 0);
    roster.entries[1].slot = 0;
    check(!validateRoster(roster), "slot/index mismatch rejected");
}

} // namespace

int main()
{
    testAllAidPermutations();
    testRejections();
    testDisconnectAndRebind();
    testCorruptionDetection();

    std::printf("\nRoster tests: %d passed, %d failed.\n", passes, failures);
    return failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
