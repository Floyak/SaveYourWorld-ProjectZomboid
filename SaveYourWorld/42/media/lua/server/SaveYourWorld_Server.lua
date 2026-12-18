if not isServer() then return end

require "SaveYourWorld_Shared"

local remoteBusyByUser = {}
local lastBroadcastAnyBusy = false
local BUSY_TTL_MS = 15000

local function isHostOrAdmin(player)
    if not player then return false end
    if CoopServer and CoopServer.getHostPlayer and CoopServer.getHostPlayer() == player then
        return true
    end
    if isCoopHost and isCoopHost() then
        return true
    end
    if player.getRole and player:getRole() then
        local role = player:getRole()
        if (role.hasAdminPower and role:hasAdminPower())
            or (Capability and Capability.SaveWorld and role.hasCapability and role:hasCapability(Capability.SaveWorld)) then
            return true
        end
    end
    if player.getAccessLevel and string.lower(tostring(player:getAccessLevel())) == "admin" then
        return true
    end
    return false
end

local function computeAnyRemoteBusy(nowMs)
    local anyBusy = false
    for user, entry in pairs(remoteBusyByUser) do
        if entry.busy and (not nowMs or (nowMs - entry.updatedMs) <= BUSY_TTL_MS) then
            anyBusy = true
        elseif nowMs and (nowMs - entry.updatedMs) > BUSY_TTL_MS then
            remoteBusyByUser[user] = nil
        end
    end
    return anyBusy
end

local function onClientCommand(module, command, player, args)
    if module ~= SaveYourWorld.MOD_ID or not args then return end

    if command == "BroadcastPhase" and args.phase then
        if isHostOrAdmin(player) then
            sendServerCommand(SaveYourWorld.MOD_ID, "IndicatorPhase", { phase = args.phase })
        end
        return
    end

    if command == "SafetyStatus" and player then
        -- Track combat/driving status of non-host players so the Co-op host can hold off auto-saves
        local username = (player.getUsername and player:getUsername()) or tostring(player)
        local nowMs = getTimestampMs and getTimestampMs() or 0
        remoteBusyByUser[username] = {
            busy = (args.busy == true),
            updatedMs = nowMs,
        }
        local anyBusy = computeAnyRemoteBusy(nowMs)
        if anyBusy ~= lastBroadcastAnyBusy then
            lastBroadcastAnyBusy = anyBusy
            sendServerCommand(SaveYourWorld.MOD_ID, "CoopSafetySummary", { anyBusy = anyBusy })
        end
    end
end

Events.OnClientCommand.Add(onClientCommand)
