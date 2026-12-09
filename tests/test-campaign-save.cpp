#include "CampaignSave.hpp"

#include <array>
#include <cstdio>
#include <limits>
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

CampaignPlayerSave makePlayer(std::int32_t lives,
                              std::int32_t score,
                              std::int32_t coins,
                              std::uint8_t character)
{
    return {lives, score, coins, coins % 10, character, 1, 2};
}

void testFourPlayerRoundTrip()
{
    CampaignSave source{};
    source.playerCount = 4;
    for (std::uint8_t i = 0; i < 4; ++i)
        source.players[i] = makePlayer(5 + i, 1000 * i, 70000 + 10 * i, i);

    std::array<std::uint8_t, CampaignSaveBlobSize> bytes{};
    std::size_t written = 0;
    CampaignSave decoded{};

    const bool ok = encodeCampaignSave(source, bytes.data(), bytes.size(), &written) &&
                    written == CampaignSaveBlobSize &&
                    decodeCampaignSave(bytes.data(), written, &decoded);
    check(ok, "four-player save encodes and decodes");
    check(ok && decoded.playerCount == 4 &&
          decoded.players[3].score == source.players[3].score &&
          decoded.players[2].characterId == source.players[2].characterId &&
          decoded.players[3].coins == source.players[3].coins &&
          decoded.players[3].starCoins == source.players[3].starCoins,
          "all four player records preserved");
}

void testLegacyMigration()
{
    LegacyTwoPlayerSave legacy{};
    legacy.players[0] = makePlayer(9, 500, 12, 0);
    legacy.players[1] = makePlayer(8, 400, 9, 1);
    CampaignSave migrated{};

    check(migrateLegacyTwoPlayerSave(legacy, &migrated),
          "legacy two-player save migrates");
    check(migrated.playerCount == 2 &&
          migrated.players[0].lives == 9 &&
          migrated.players[1].score == 400,
          "legacy player slots 0 and 1 preserved");
    check(migrated.players[2].lives == 0 &&
          migrated.players[3].lives == 0,
          "new player slots default to zero");
}

void testCorruptionAndBounds()
{
    CampaignSave save{};
    save.playerCount = 4;
    for (std::uint8_t i = 0; i < 4; ++i)
        save.players[i] = makePlayer(3, i * 10, i, i);

    std::array<std::uint8_t, CampaignSaveBlobSize> bytes{};
    std::size_t written = 0;
    CampaignSave decoded{};
    encodeCampaignSave(save, bytes.data(), bytes.size(), &written);

    auto damaged = bytes;
    damaged[0] ^= 1;
    check(!decodeCampaignSave(damaged.data(), damaged.size(), &decoded),
          "bad save magic rejected");
    damaged = bytes;
    damaged[4] = 99;
    check(!decodeCampaignSave(damaged.data(), damaged.size(), &decoded),
          "unknown save version rejected");
    damaged = bytes;
    damaged[20] ^= 0x20;
    check(!decodeCampaignSave(damaged.data(), damaged.size(), &decoded),
          "save data corruption rejected");
    check(!decodeCampaignSave(bytes.data(), bytes.size() - 1, &decoded),
          "truncated save rejected");
    check(!encodeCampaignSave(save, bytes.data(), bytes.size() - 1, &written),
          "short output capacity rejected");
    check(!encodeCampaignSave(save, nullptr, bytes.size(), &written),
          "null output rejected");

    CampaignSave invalid{};
    invalid.playerCount = 5;
    check(!encodeCampaignSave(invalid, bytes.data(), bytes.size(), &written),
          "more than four save players rejected");
}

void testHostAuthority()
{
    PlayerRoster roster{};
    CampaignSave save{};
    save.playerCount = 2;
    save.players[0] = makePlayer(5, 100, 3, 0);
    save.players[1] = makePlayer(5, 200, 4, 1);
    std::array<std::uint8_t, CampaignSaveBlobSize> bytes{};
    std::size_t written = 0;
    encodeCampaignSave(save, bytes.data(), bytes.size(), &written);
    initializeRoster(&roster, 700, 2, 0);
    assignClient(&roster, 0, 1);

    check(decodeHostCampaignSave(roster, 2, bytes.data(), written, &save),
          "host save accepted from host AID");
    check(!decodeHostCampaignSave(roster, 0, bytes.data(), written, &save),
          "client cannot replace host-authoritative save");
}


void testSignedBoundaries()
{
    CampaignSave source{};
    source.playerCount = 4;
    source.players[0] = {
        std::numeric_limits<std::int32_t>::min(), std::numeric_limits<std::int32_t>::max(), INT32_MIN, INT32_MAX, 0, 1, 2
    };
    source.players[1] = {
        INT32_MAX, INT32_MIN, INT32_MAX, INT32_MIN, 1, 2, 3
    };
    source.players[2] = makePlayer(1, 2, 70000, 2);
    source.players[3] = makePlayer(3, 4, 90000, 3);

    std::array<std::uint8_t, CampaignSaveBlobSize> bytes{};
    std::size_t written = 0;
    CampaignSave decoded{};
    const bool ok = encodeCampaignSave(source, bytes.data(), bytes.size(), &written) &&
                    decodeCampaignSave(bytes.data(), written, &decoded);
    check(ok && decoded.players[0].lives == INT32_MIN &&
          decoded.players[0].score == INT32_MAX &&
          decoded.players[0].coins == INT32_MIN &&
          decoded.players[0].starCoins == INT32_MAX,
          "signed 32-bit save counters preserve boundary values");
}

void testSingleBitMutations()
{
    CampaignSave source{};
    source.playerCount = 4;
    for (std::uint8_t i = 0; i < 4; ++i)
        source.players[i] = makePlayer(4 + i, 100 + i, 70000 + i, i);

    std::array<std::uint8_t, CampaignSaveBlobSize> bytes{};
    std::size_t written = 0;
    encodeCampaignSave(source, bytes.data(), bytes.size(), &written);

    bool allRejected = true;
    for (std::size_t i = 0; i < bytes.size(); ++i) {
        for (std::uint8_t bit = 0; bit < 8; ++bit) {
            auto mutated = bytes;
            mutated[i] ^= static_cast<std::uint8_t>(1u << bit);
            CampaignSave decoded{};
            if (decodeCampaignSave(mutated.data(), mutated.size(), &decoded))
                allRejected = false;
        }
    }
    check(allRejected, "all single-bit mutations across the save blob rejected");
}

} // namespace

int main()
{
    testFourPlayerRoundTrip();
    testLegacyMigration();
    testCorruptionAndBounds();
    testHostAuthority();
    testSignedBoundaries();
    testSingleBitMutations();
    std::printf("\nCampaign save tests: %d passed, %d failed.\n", passes, failures);
    return failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
