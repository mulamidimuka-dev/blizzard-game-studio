#include "LobbySession.hpp"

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

void testAllLobbyPermutations()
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
            HostLobbySession host{};
            bool ok = startHostLobby(&host, 1000 + cases, hostAid, 0);
            for (std::uint8_t i = 0; i < 3 && ok; ++i)
                ok = hostAddClient(&host, clients[i], static_cast<std::uint8_t>(i + 1));

            std::array<std::uint8_t, RosterMessageSize> rosterPacket{};
            std::size_t rosterLength = 0;
            ok = ok && hostBuildRosterPacket(host, rosterPacket.data(),
                                             rosterPacket.size(), &rosterLength);

            std::uint8_t expectedMask = static_cast<std::uint8_t>(1u << hostAid);
            for (std::uint8_t i = 0; i < 3 && ok; ++i) {
                ClientLobbySession client{};
                std::array<std::uint8_t, RosterAckMessageSize> ack{};
                std::size_t ackLength = 0;
                ok = clientAcceptRosterPacket(rosterPacket.data(), rosterLength,
                                              hostAid, clients[i], &client,
                                              ack.data(), ack.size(), &ackLength);
                ok = ok && client.accepted && client.localSlot == i + 1 &&
                     hostReceiveAcknowledgement(&host, ack.data(), ackLength, clients[i]);
                expectedMask = static_cast<std::uint8_t>(expectedMask | (1u << clients[i]));
            }

            ok = ok && host.phase == LobbyPhase::Ready &&
                 host.acknowledgementMask == expectedMask;
            ++cases;
            if (!ok) {
                check(false, "all host/client lobby permutations complete");
                return;
            }
        } while (nextPermutation(clients));
    }
    check(cases == 24, "all 24 four-console lobby permutations complete");
}

void testIdentityAndCapacityRejections()
{
    HostLobbySession host{};
    check(!startHostLobby(nullptr, 1, 0, 0), "null host session rejected");
    check(startHostLobby(&host, 1, 2, 0), "host lobby starts");
    check(!hostAddClient(&host, 2, 1), "host cannot join itself as client");
    check(hostAddClient(&host, 0, 1), "first client joins");
    check(!hostAddClient(&host, 0, 2), "duplicate AID rejected");
    check(hostAddClient(&host, 1, 2), "second client joins");
    check(hostAddClient(&host, 3, 3), "fourth console fills lobby");
    check(!hostAddClient(&host, 4, 4), "out-of-range fifth console rejected");

    std::array<std::uint8_t, RosterMessageSize> packet{};
    std::size_t length = 0;
    check(hostBuildRosterPacket(host, packet.data(), packet.size(), &length),
          "host can publish roster snapshot");

    ClientLobbySession client{};
    std::array<std::uint8_t, RosterAckMessageSize> ack{};
    std::size_t ackLength = 0;
    check(!clientAcceptRosterPacket(packet.data(), length, 0, 2, &client,
                                    ack.data(), ack.size(), &ackLength),
          "wrong transport host AID rejected");
    check(!clientAcceptRosterPacket(packet.data(), length, 2, 2, &client,
                                    ack.data(), ack.size(), &ackLength),
          "client cannot claim host AID as its own");
    check(!clientAcceptRosterPacket(packet.data(), length, 2, 1, &client,
                                    ack.data(), 1, &ackLength),
          "client rejects undersized ACK output buffer");
}

void testDisconnectRebindAndStaleAck()
{
    HostLobbySession host{};
    startHostLobby(&host, 55, 3, 0);
    hostAddClient(&host, 0, 1);
    hostAddClient(&host, 2, 2);

    std::array<std::uint8_t, RosterMessageSize> oldRoster{};
    std::size_t oldRosterLength = 0;
    hostBuildRosterPacket(host, oldRoster.data(), oldRoster.size(), &oldRosterLength);

    ClientLobbySession oldClient{};
    std::array<std::uint8_t, RosterAckMessageSize> oldAck{};
    std::size_t oldAckLength = 0;
    check(clientAcceptRosterPacket(oldRoster.data(), oldRosterLength, 3, 0,
                                   &oldClient, oldAck.data(), oldAck.size(),
                                   &oldAckLength),
          "client accepts initial roster");

    check(hostDisconnectClient(&host, 2), "host removes disconnected client");
    check(host.phase == LobbyPhase::CollectingAcknowledgements,
          "disconnect returns lobby to acknowledgement phase");
    check(!hostReceiveAcknowledgement(&host, oldAck.data(), oldAckLength, 0),
          "ACK from previous roster generation rejected");

    check(hostRebindClient(&host, 2, 1), "host rebinds reserved player slot");
    std::array<std::uint8_t, RosterMessageSize> newRoster{};
    std::size_t newRosterLength = 0;
    check(hostBuildRosterPacket(host, newRoster.data(), newRoster.size(),
                                &newRosterLength),
          "host publishes updated roster");

    ClientLobbySession reboundClient{};
    std::array<std::uint8_t, RosterAckMessageSize> reboundAck{};
    std::size_t reboundAckLength = 0;
    check(clientAcceptRosterPacket(newRoster.data(), newRosterLength, 3, 1,
                                   &reboundClient, reboundAck.data(),
                                   reboundAck.size(), &reboundAckLength) &&
          reboundClient.localSlot == 2,
          "rejoining AID receives the reserved gameplay slot");
    check(hostReceiveAcknowledgement(&host, reboundAck.data(),
                                     reboundAckLength, 1),
          "host accepts current-generation rejoin ACK");
}

void testAbort()
{
    HostLobbySession host{};
    check(!hostAbortLobby(&host), "idle lobby cannot be aborted as active");
    check(startHostLobby(&host, 9, 0, 0), "abort fixture starts");
    check(hostAbortLobby(&host), "active lobby can be aborted");
    check(host.phase == LobbyPhase::Aborted, "aborted phase is terminal");
    check(!hostAddClient(&host, 1, 1), "aborted lobby rejects new clients");
}

} // namespace

int main()
{
    testAllLobbyPermutations();
    testIdentityAndCapacityRejections();
    testDisconnectRebindAndStaleAck();
    testAbort();
    std::printf("\nLobby simulator tests: %d passed, %d failed.\n", passes, failures);
    return failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
