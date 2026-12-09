#include "LobbySession.hpp"

namespace Blizzard::Coop {

bool startHostLobby(HostLobbySession* session,
                    std::uint32_t generation,
                    std::uint8_t hostAid,
                    std::uint8_t hostCharacterId)
{
    if (session == nullptr ||
        !initializeRoster(&session->roster, generation, hostAid, hostCharacterId) ||
        !beginRosterAcknowledgements(session->roster, &session->acknowledgementMask))
        return false;

    session->phase = LobbyPhase::CollectingAcknowledgements;
    return true;
}

bool hostAddClient(HostLobbySession* session,
                   std::uint8_t clientAid,
                   std::uint8_t characterId)
{
    if (session == nullptr ||
        session->phase != LobbyPhase::CollectingAcknowledgements ||
        !assignClient(&session->roster, clientAid, characterId))
        return false;

    return beginRosterAcknowledgements(session->roster, &session->acknowledgementMask);
}

bool hostBuildRosterPacket(const HostLobbySession& session,
                           std::uint8_t* output,
                           std::size_t capacity,
                           std::size_t* written)
{
    if (session.phase != LobbyPhase::CollectingAcknowledgements)
        return false;

    return encodeRosterMessage(session.roster, output, capacity, written);
}

bool clientAcceptRosterPacket(const std::uint8_t* packet,
                              std::size_t packetLength,
                              std::uint8_t transportSenderAid,
                              std::uint8_t localAid,
                              ClientLobbySession* outSession,
                              std::uint8_t* ackOutput,
                              std::size_t ackCapacity,
                              std::size_t* ackWritten)
{
    if (outSession == nullptr || localAid >= MaxPlayers ||
        transportSenderAid >= MaxPlayers || localAid == transportSenderAid)
        return false;

    PlayerRoster roster{};
    if (!decodeRosterMessage(packet, packetLength, transportSenderAid, &roster))
        return false;

    std::uint8_t localSlot = InvalidAid;
    if (!findSlotForAid(roster, localAid, &localSlot) ||
        !encodeRosterAck(roster, localAid, ackOutput, ackCapacity, ackWritten))
        return false;

    outSession->roster = roster;
    outSession->localAid = localAid;
    outSession->localSlot = localSlot;
    outSession->accepted = true;
    return true;
}

bool hostReceiveAcknowledgement(HostLobbySession* session,
                                const std::uint8_t* ackPacket,
                                std::size_t ackLength,
                                std::uint8_t transportSenderAid)
{
    if (session == nullptr ||
        session->phase != LobbyPhase::CollectingAcknowledgements)
        return false;

    std::uint8_t senderAid = InvalidAid;
    if (!decodeRosterAck(ackPacket, ackLength, session->roster,
                         transportSenderAid, &senderAid) ||
        !recordRosterAcknowledgement(session->roster, senderAid,
                                     session->roster.generation,
                                     session->roster.checksum,
                                     &session->acknowledgementMask))
        return false;

    if (allRosterAcknowledgementsReceived(session->roster,
                                          session->acknowledgementMask))
        session->phase = LobbyPhase::Ready;

    return true;
}

bool hostDisconnectClient(HostLobbySession* session, std::uint8_t clientAid)
{
    if (session == nullptr ||
        session->phase != LobbyPhase::CollectingAcknowledgements ||
        !disconnectClient(&session->roster, clientAid))
        return false;

    return beginRosterAcknowledgements(session->roster, &session->acknowledgementMask);
}

bool hostRebindClient(HostLobbySession* session,
                      std::uint8_t reservedSlot,
                      std::uint8_t newAid)
{
    if (session == nullptr ||
        session->phase != LobbyPhase::CollectingAcknowledgements ||
        !rebindDisconnectedSlot(&session->roster, reservedSlot, newAid))
        return false;

    return beginRosterAcknowledgements(session->roster, &session->acknowledgementMask);
}

bool hostAbortLobby(HostLobbySession* session)
{
    if (session == nullptr ||
        session->phase == LobbyPhase::Idle ||
        session->phase == LobbyPhase::Aborted)
        return false;

    session->phase = LobbyPhase::Aborted;
    return true;
}

} // namespace Blizzard::Coop
