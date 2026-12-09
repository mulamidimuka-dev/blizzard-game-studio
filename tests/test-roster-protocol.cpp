#include "RosterProtocol.hpp"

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

void testRosterWireRoundTrip()
{
    PlayerRoster source{};
    PlayerRoster decoded{};
    std::array<std::uint8_t, RosterMessageSize> bytes{};
    std::size_t written = 0;

    bool ok = initializeRoster(&source, 0x12345678u, 2, 1) &&
              assignClient(&source, 0, 2) &&
              assignClient(&source, 3, 3) &&
              encodeRosterMessage(source, bytes.data(), bytes.size(), &written) &&
              written == RosterMessageSize &&
              decodeRosterMessage(bytes.data(), written, 2, &decoded);

    check(ok, "roster packet encodes and decodes");
    check(ok && decoded.generation == source.generation &&
          decoded.checksum == source.checksum &&
          decoded.hostAid == source.hostAid &&
          decoded.playerCount == source.playerCount,
          "decoded roster preserves identity and checksum");
    check(!decodeRosterMessage(bytes.data(), written, 0, &decoded),
          "roster packet rejects unexpected host");
    check(!decodeRosterMessage(bytes.data(), written - 1, 2, &decoded),
          "roster packet rejects truncated length");
    check(!encodeRosterMessage(source, bytes.data(), bytes.size() - 1, &written),
          "roster encoder rejects insufficient capacity");
    check(!encodeRosterMessage(source, nullptr, bytes.size(), &written),
          "roster encoder rejects null output");
    check(!encodeRosterMessage(source, bytes.data(), bytes.size(), nullptr),
          "roster encoder rejects null length output");
}

void testWireCorruption()
{
    PlayerRoster source{};
    PlayerRoster decoded{};
    std::array<std::uint8_t, RosterMessageSize> bytes{};
    std::size_t written = 0;
    initializeRoster(&source, 88, 1, 0);
    encodeRosterMessage(source, bytes.data(), bytes.size(), &written);

    auto damaged = bytes;
    damaged[0] ^= 0x01;
    check(!decodeRosterMessage(damaged.data(), damaged.size(), 1, &decoded),
          "bad magic rejected");

    damaged = bytes;
    damaged[4] = 99;
    check(!decodeRosterMessage(damaged.data(), damaged.size(), 1, &decoded),
          "unknown protocol version rejected");

    damaged = bytes;
    damaged[5] = 2;
    check(!decodeRosterMessage(damaged.data(), damaged.size(), 1, &decoded),
          "wrong message type rejected");

    damaged = bytes;
    damaged[8] ^= 0x40;
    check(!decodeRosterMessage(damaged.data(), damaged.size(), 1, &decoded),
          "tampered roster payload rejected by checksum");
}

void testAckWireAndMask()
{
    PlayerRoster roster{};
    initializeRoster(&roster, 91, 3, 0);
    assignClient(&roster, 0, 1);
    assignClient(&roster, 2, 2);

    std::array<std::uint8_t, RosterAckMessageSize> ackBytes{};
    std::size_t written = 0;
    std::uint8_t senderAid = InvalidAid;

    check(encodeRosterAck(roster, 0, ackBytes.data(), ackBytes.size(), &written),
          "connected client ACK encodes");
    check(written == RosterAckMessageSize &&
          decodeRosterAck(ackBytes.data(), written, roster, 0, &senderAid) &&
          senderAid == 0,
          "ACK decodes with sender AID");

    check(!encodeRosterAck(roster, 1, ackBytes.data(), ackBytes.size(), &written),
          "unknown AID cannot encode ACK");
    check(!decodeRosterAck(ackBytes.data(), written, roster, 2, &senderAid),
          "ACK sender must match transport AID");
    check(!decodeRosterAck(ackBytes.data(), written - 1, roster, 0, &senderAid),
          "truncated ACK rejected");

    std::uint8_t mask = 0;
    check(beginRosterAcknowledgements(roster, &mask) && mask == (1u << 3),
          "host ACK bit is initialized");
    check(!allRosterAcknowledgementsReceived(roster, mask),
          "host alone cannot complete four-peer roster");

    check(recordRosterAcknowledgement(roster, 0, roster.generation,
                                      roster.checksum, &mask),
          "first client ACK recorded");
    check(recordRosterAcknowledgement(roster, 2, roster.generation,
                                      roster.checksum, &mask),
          "second client ACK recorded");
    check(allRosterAcknowledgementsReceived(roster, mask),
          "all connected AIDs complete roster ACK mask");
    check(!allRosterAcknowledgementsReceived(roster,
                                              static_cast<std::uint8_t>(mask | 0x80)),
          "unknown acknowledgement bits rejected");

    check(!recordRosterAcknowledgement(roster, 1, roster.generation,
                                       roster.checksum, &mask),
          "unassigned AID ACK rejected");
    check(!recordRosterAcknowledgement(roster, 0, roster.generation + 1,
                                       roster.checksum, &mask),
          "stale generation ACK rejected");
}


void testSingleBitMutations()
{
    PlayerRoster roster{};
    PlayerRoster decoded{};
    initializeRoster(&roster, 0xAABBCCDDu, 2, 0);
    assignClient(&roster, 0, 1);
    assignClient(&roster, 3, 2);

    std::array<std::uint8_t, RosterMessageSize> rosterBytes{};
    std::size_t written = 0;
    encodeRosterMessage(roster, rosterBytes.data(), rosterBytes.size(), &written);

    bool rosterMutationsRejected = true;
    for (std::size_t i = 0; i < rosterBytes.size(); ++i) {
        for (std::uint8_t bit = 0; bit < 8; ++bit) {
            auto mutated = rosterBytes;
            mutated[i] ^= static_cast<std::uint8_t>(1u << bit);
            if (decodeRosterMessage(mutated.data(), mutated.size(), 2, &decoded))
                rosterMutationsRejected = false;
        }
    }
    check(rosterMutationsRejected, "all single-bit roster packet mutations rejected");

    std::array<std::uint8_t, RosterAckMessageSize> ackBytes{};
    encodeRosterAck(roster, 0, ackBytes.data(), ackBytes.size(), &written);
    bool ackMutationsRejected = true;
    for (std::size_t i = 0; i < ackBytes.size(); ++i) {
        for (std::uint8_t bit = 0; bit < 8; ++bit) {
            auto mutated = ackBytes;
            mutated[i] ^= static_cast<std::uint8_t>(1u << bit);
            std::uint8_t senderAid = InvalidAid;
            if (decodeRosterAck(mutated.data(), mutated.size(), roster, 0, &senderAid))
                ackMutationsRejected = false;
        }
    }
    check(ackMutationsRejected, "all single-bit ACK packet mutations rejected");
}

} // namespace

int main()
{
    testRosterWireRoundTrip();
    testWireCorruption();
    testAckWireAndMask();
    testSingleBitMutations();
    std::printf("\nRoster protocol tests: %d passed, %d failed.\n", passes, failures);
    return failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
