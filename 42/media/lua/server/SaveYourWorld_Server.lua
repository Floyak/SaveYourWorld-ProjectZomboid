if not isServer() then return end

require "SaveYourWorld_Shared"

-- Relays Co-op Host / Admin save indicator phases to connected clients so everyone gets the 3s heads-up
local function onClientCommand(module, command, player, args)
    if module ~= SaveYourWorld.MOD_ID then return end
    if command ~= "BroadcastPhase" or not args or not args.phase then return end

    -- Only accept broadcasts from Co-op Host or Admins
    local allowed = false
    if player then
        if CoopServer and CoopServer.getHostPlayer and CoopServer.getHostPlayer() == player then
            allowed = true
        end
        if player.getRole and player:getRole() then
            local role = player:getRole()
            if (role.hasAdminPower and role:hasAdminPower())
                or (Capability and Capability.SaveWorld and role.hasCapability and role:hasCapability(Capability.SaveWorld)) then
                allowed = true
            end
        end
        if player.getAccessLevel and string.lower(tostring(player:getAccessLevel())) == "admin" then
            allowed = true
        end
    end

    if allowed then
        sendServerCommand(SaveYourWorld.MOD_ID, "IndicatorPhase", { phase = args.phase })
    end
end

Events.OnClientCommand.Add(onClientCommand)
