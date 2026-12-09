#pragma once

#include "PlayerRoster.hpp"
#include <cstddef>
#include <cstdint>

namespace Blizzard::Coop {

constexpr std::uint8_t CampaignSaveVersion = 1;
constexpr std::size_t CampaignSaveRecordSize = 14;
constexpr std::size_t CampaignSavePayloadSize = 4 * CampaignSaveRecordSize;
constexpr std::size_t CampaignSaveBlobSize = 68;

struct CampaignPlayerSave {
    std::int32_t lives;
    std::int32_t score;
    std::uint16_t coins;
    std::uint8_t starCoins;
    std::uint8_t characterId;
    std::uint8_t powerup;
    std::uint8_t inventoryPowerup;
};

struct CampaignSave {
    std::uint8_t playerCount;
    CampaignPlayerSave players[MaxPlayers];
};

struct LegacyTwoPlayerSave {
    CampaignPlayerSave players[2];
};

bool validateCampaignSave(const CampaignSave& save);
bool migrateLegacyTwoPlayerSave(const LegacyTwoPlayerSave& legacy,
                                CampaignSave* outSave);

bool encodeCampaignSave(const CampaignSave& save,
                        std::uint8_t* output,
                        std::size_t capacity,
                        std::size_t* written);

bool decodeCampaignSave(const std::uint8_t* data,
                        std::size_t length,
                        CampaignSave* outSave);

bool decodeHostCampaignSave(const PlayerRoster& roster,
                            std::uint8_t transportSenderAid,
                            const std::uint8_t* data,
                            std::size_t length,
                            CampaignSave* outSave);

} // namespace Blizzard::Coop
