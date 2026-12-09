#include "CampaignSave.hpp"

namespace Blizzard::Coop {
namespace {

constexpr std::uint8_t Magic[4] = {'B', 'G', 'S', '4'};
constexpr std::size_t HeaderSize = 8;
constexpr std::size_t ChecksumSize = 4;

void writeU32(std::uint8_t* out, std::uint32_t value)
{
    out[0] = static_cast<std::uint8_t>(value);
    out[1] = static_cast<std::uint8_t>(value >> 8);
    out[2] = static_cast<std::uint8_t>(value >> 16);
    out[3] = static_cast<std::uint8_t>(value >> 24);
}

void writeU16(std::uint8_t* out, std::uint16_t value)
{
    out[0] = static_cast<std::uint8_t>(value);
    out[1] = static_cast<std::uint8_t>(value >> 8);
}

std::uint16_t readU16(const std::uint8_t* in)
{
    return static_cast<std::uint16_t>(in[0]) |
           static_cast<std::uint16_t>(static_cast<std::uint16_t>(in[1]) << 8);
}

std::uint32_t readU32(const std::uint8_t* in)
{
    return static_cast<std::uint32_t>(in[0]) |
           (static_cast<std::uint32_t>(in[1]) << 8) |
           (static_cast<std::uint32_t>(in[2]) << 16) |
           (static_cast<std::uint32_t>(in[3]) << 24);
}

std::uint32_t fnvAdd(std::uint32_t hash, std::uint8_t value)
{
    return (hash ^ value) * 16777619u;
}

std::uint32_t calculateChecksum(const std::uint8_t* data, std::size_t length)
{
    std::uint32_t hash = 2166136261u;
    for (std::size_t i = 0; i < length; ++i)
        hash = fnvAdd(hash, data[i]);
    return hash;
}

bool isZeroRecord(const CampaignPlayerSave& player)
{
    return player.lives == 0 && player.score == 0 && player.coins == 0 &&
           player.starCoins == 0 && player.characterId == 0 &&
           player.powerup == 0 && player.inventoryPowerup == 0;
}

} // namespace

bool validateCampaignSave(const CampaignSave& save)
{
    if (save.playerCount < 1 || save.playerCount > MaxPlayers)
        return false;

    for (std::uint8_t i = save.playerCount; i < MaxPlayers; ++i) {
        if (!isZeroRecord(save.players[i]))
            return false;
    }
    return true;
}

bool migrateLegacyTwoPlayerSave(const LegacyTwoPlayerSave& legacy,
                                CampaignSave* outSave)
{
    if (outSave == nullptr)
        return false;

    CampaignSave migrated{};
    migrated.playerCount = 2;
    migrated.players[0] = legacy.players[0];
    migrated.players[1] = legacy.players[1];
    *outSave = migrated;
    return validateCampaignSave(*outSave);
}

bool encodeCampaignSave(const CampaignSave& save,
                        std::uint8_t* output,
                        std::size_t capacity,
                        std::size_t* written)
{
    if (!validateCampaignSave(save) || output == nullptr ||
        written == nullptr || capacity < CampaignSaveBlobSize)
        return false;

    for (std::size_t i = 0; i < 4; ++i)
        output[i] = Magic[i];
    output[4] = CampaignSaveVersion;
    output[5] = save.playerCount;
    writeU16(output + 6, static_cast<std::uint16_t>(CampaignSavePayloadSize));

    std::size_t offset = HeaderSize;
    for (std::uint8_t i = 0; i < MaxPlayers; ++i) {
        const CampaignPlayerSave& player = save.players[i];
        writeU32(output + offset, static_cast<std::uint32_t>(player.lives)); offset += 4;
        writeU32(output + offset, static_cast<std::uint32_t>(player.score)); offset += 4;
        writeU32(output + offset, static_cast<std::uint32_t>(player.coins)); offset += 4;
        writeU32(output + offset, static_cast<std::uint32_t>(player.starCoins)); offset += 4;
        output[offset++] = player.characterId;
        output[offset++] = player.powerup;
        output[offset++] = player.inventoryPowerup;
    }

    writeU32(output + offset, calculateChecksum(output, offset));
    *written = CampaignSaveBlobSize;
    return true;
}

bool decodeCampaignSave(const std::uint8_t* data,
                        std::size_t length,
                        CampaignSave* outSave)
{
    if (data == nullptr || outSave == nullptr ||
        length != CampaignSaveBlobSize)
        return false;

    for (std::size_t i = 0; i < 4; ++i) {
        if (data[i] != Magic[i])
            return false;
    }

    if (data[4] != CampaignSaveVersion ||
        readU16(data + 6) != CampaignSavePayloadSize)
        return false;

    CampaignSave decoded{};
    decoded.playerCount = data[5];
    std::size_t offset = HeaderSize;

    for (std::uint8_t i = 0; i < MaxPlayers; ++i) {
        decoded.players[i].lives = static_cast<std::int32_t>(readU32(data + offset)); offset += 4;
        decoded.players[i].score = static_cast<std::int32_t>(readU32(data + offset)); offset += 4;
        decoded.players[i].coins = static_cast<std::int32_t>(readU32(data + offset)); offset += 4;
        decoded.players[i].starCoins = static_cast<std::int32_t>(readU32(data + offset)); offset += 4;
        decoded.players[i].characterId = data[offset++];
        decoded.players[i].powerup = data[offset++];
        decoded.players[i].inventoryPowerup = data[offset++];
    }

    const std::uint32_t storedChecksum = readU32(data + offset);
    if (storedChecksum != calculateChecksum(data, offset) ||
        !validateCampaignSave(decoded))
        return false;

    *outSave = decoded;
    return true;
}

bool decodeHostCampaignSave(const PlayerRoster& roster,
                            std::uint8_t transportSenderAid,
                            const std::uint8_t* data,
                            std::size_t length,
                            CampaignSave* outSave)
{
    if (!validateRoster(roster) || transportSenderAid != roster.hostAid)
        return false;
    return decodeCampaignSave(data, length, outSave);
}

} // namespace Blizzard::Coop
