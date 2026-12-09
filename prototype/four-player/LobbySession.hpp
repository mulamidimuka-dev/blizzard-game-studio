#pragma once

#include "RosterProtocol.hpp"

namespace Blizzard::Coop {

enum class LobbyPhase : std::uint8_t {
    Idle = 0,
    CollectingAcknowledgements = 1,
    Ready = 2,
    Aborted = 3
};

struct HostLobbySession {
    PlayerRoster roster;
    std::uint8_t acknowledgementMask;
    LobbyPhase phase;
};

struct ClientLobbySession {
    PlayerRoster roster;
    std::uint8_t localAid;
    std::uint8_t localSlot;
    bool accepted;
};

bool startHostLobby(HostLobbySession* session,
                    std::uint32_t generation,
                    std::uint8_t hostAid,
                    std::uint8_t hostCharacterId);

bool hostAddClient(HostLobbySession* session,
                   std::uint8_t clientAid,
                   std::uint8_t characterId);

bool hostBuildRosterPacket(const HostLobbySession& session,
                           std::uint8_t* output,
                           std::size_t capacity,
                           std::size_t* written);

bool clientAcceptRosterPacket(const std::uint8_t* packet,
                              std::size_t packetLength,
                              std::uint8_t transportSenderAid,
                              std::uint8_t localAid,
                              ClientLobbySession* outSession,
                              std::uint8_t* ackOutput,
                              std::size_t ackCapacity,
                              std::size_t* ackWritten);

bool hostReceiveAcknowledgement(HostLobbySession* session,
                                const std::uint8_t* ackPacket,
                                std::size_t ackLength,
                                std::uint8_t transportSenderAid);

bool hostDisconnectClient(HostLobbySession* session, std::uint8_t clientAid);
bool hostRebindClient(HostLobbySession* session,
                      std::uint8_t reservedSlot,
                      std::uint8_t newAid);

bool hostAbortLobby(HostLobbySession* session);

} // namespace Blizzard::Coop
