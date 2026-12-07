if isServer() then return end

require "SaveYourWorld_Shared"
require "SaveYourWorld_ModOptions"
require "SaveYourWorld_IndicatorUI"

SaveYourWorld.Runtime = {
    elapsedMs = 0,
    calmMs = SaveYourWorld.SAFE_CALM_MS,
    state = "idle",          -- "idle" | "waiting_safe" | "countdown"
    countdownElapsedMs = 0,
    lastTickRealMs = nil,
    lastManualSaveMs = 0,
    lastSaveRealMs = nil,
}

-- Returns true if the local player is allowed to trigger a world save
-- (Solo player, Co-op Host, or Server Admin)
function SaveYourWorld.canControlWorldSave()
    if not isClient() then
        return true
    end
    if isCoopHost and isCoopHost() then
        return true
    end
    if isAdmin and isAdmin() then
        return true
    end
    local player = getSpecificPlayer(0) or getPlayer()
    if player and player.getRole then
        local role = player:getRole()
        if role then
            if role.hasAdminPower and role:hasAdminPower() then
                return true
            end
            if Capability and Capability.SaveWorld and role.hasCapability and role:hasCapability(Capability.SaveWorld) then
                return true
            end
        end
    end
    return false
end

-- Returns true if local client runs the primary auto-save timer (Solo or Co-op Host)
function SaveYourWorld.isLocalAutoSaveAuthority()
    if not isClient() then
        return true
    end
    if isCoopHost and isCoopHost() then
        return true
    end
    return false
end

local isLocalAutoSaveAuthority = SaveYourWorld.isLocalAutoSaveAuthority

local function isSimulationPaused()
    if isGamePaused and isGamePaused() then
        return true
    end
    if getGameSpeed and getGameSpeed() <= 0 then
        return true
    end
    if MainScreen and MainScreen.instance and MainScreen.instance.inGame and MainScreen.instance:isVisible() then
        return true
    end
    return false
end

-- Checks whether saving right now would risk a lethal microfreeze for the player
local function checkPlayerSafeInternal(player)
    if player.isDead and player:isDead() then
        return false
    end

    -- 1. Moving vehicle check
    if player.getVehicle then
        local vehicle = player:getVehicle()
        if vehicle and vehicle.getCurrentSpeedKmHour then
            local speed = math.abs(vehicle:getCurrentSpeedKmHour())
            if speed > 3.0 then
                return false
            end
        end
    end

    -- 2. Nearby / chasing zombie pressure check
    if player.getStats then
        local stats = player:getStats()
        if stats then
            if stats.getNumVeryCloseZombies and stats:getNumVeryCloseZombies() > 0 then
                return false
            end
            if stats.getNumChasingZombies and stats:getNumChasingZombies() > 0 then
                return false
            end
            if player.isAiming and player:isAiming() and stats.getNumVisibleZombies and stats:getNumVisibleZombies() > 0 then
                return false
            end
        end
    end

    -- 3. Active combat swing, climbing, vaulting, or fire check
    if player.isAttacking and player:isAttacking() then
        return false
    end
    if player.isOnFire and player:isOnFire() then
        return false
    end
    if player.isClimbOverWall and player:isClimbOverWall() then
        return false
    end
    if player.isClimbing and player:isClimbing() then
        return false
    end
    if player.getCurrentState then
        local curState = player:getCurrentState()
        if curState then
            if ClimbThroughWindowState and ClimbThroughWindowState.instance and curState == ClimbThroughWindowState.instance() then
                return false
            end
            if ClimbOverFenceState and ClimbOverFenceState.instance and curState == ClimbOverFenceState.instance() then
                return false
            end
            if ClimbSheetRopeState and ClimbSheetRopeState.instance and curState == ClimbSheetRopeState.instance() then
                return false
            end
        end
    end

    return true
end

function SaveYourWorld.isPlayerSafeToSave(player)
    if not player then
        return false
    end
    local ok, result = pcall(checkPlayerSafeInternal, player)
    if not ok then
        return true
    end
    return result
end

function SaveYourWorld.isManualSaveOnCooldown()
    local now = getTimestampMs and getTimestampMs() or 0
    return (now - SaveYourWorld.Runtime.lastManualSaveMs) < SaveYourWorld.MANUAL_COOLDOWN_MS
end

-- Resets auto-save timer back to 0 (called after both auto-saves and manual Esc -> SAVE)
function SaveYourWorld.resetAutoSaveCycle()
    local rt = SaveYourWorld.Runtime
    rt.elapsedMs = 0
    rt.countdownElapsedMs = 0
    rt.state = "idle"
    rt.lastTickRealMs = getTimestampMs and getTimestampMs() or nil
end

-- Performs the actual engine save for Solo or Co-op Host / Server Admin
function SaveYourWorld.performSave(isManual)
    if not SaveYourWorld.canControlWorldSave() then
        return false
    end

    local now = getTimestampMs and getTimestampMs() or 0
    if isManual then
        if (now - SaveYourWorld.Runtime.lastManualSaveMs) < SaveYourWorld.MANUAL_COOLDOWN_MS then
            return false
        end
        SaveYourWorld.Runtime.lastManualSaveMs = now
    end

    SaveYourWorld.resetAutoSaveCycle()

    if isClient() then
        -- Co-op Host or Server Admin: trigger server world + character save
        SendCommandToServer("/save")
        local player = getSpecificPlayer(0) or getPlayer()
        if player and sendClientCommand then
            sendClientCommand(player, SaveYourWorld.MOD_ID, "BroadcastPhase", { phase = "complete" })
        end
    else
        -- Singleplayer: invoke native engine save(doCharacter = true)
        local ok, err = pcall(function()
            save(true)
        end)
        if not ok then
            print("[SaveYourWorld] Error calling save(true): " .. tostring(err))
            SaveYourWorld.hideIndicator()
            return false
        end
    end

    local doneNow = getTimestampMs and getTimestampMs() or now
    SaveYourWorld.Runtime.lastSaveRealMs = doneNow
    SaveYourWorld.Runtime.lastTickRealMs = doneNow
    if isManual then
        SaveYourWorld.Runtime.lastManualSaveMs = doneNow
    end

    SaveYourWorld.showCompleteIndicator(SaveYourWorld.COMPLETE_MS)
    print("[SaveYourWorld] World saved (" .. (isManual and "Manual" or "Auto-Save") .. ").")
    return true
end

local function formatRemainingDuration(totalSec)
    if totalSec >= 3600 then
        local h = math.floor(totalSec / 3600)
        local m = math.floor((totalSec % 3600) / 60)
        local s = totalSec % 60
        return string.format("%dh %02dm %02ds", h, m, s)
    elseif totalSec >= 60 then
        local m = math.floor(totalSec / 60)
        local s = totalSec % 60
        return string.format("%dm %02ds", m, s)
    else
        return string.format("%ds", totalSec)
    end
end

function SaveYourWorld.getPauseMenuTimerInfo()
    if not SaveYourWorld.canControlWorldSave() then
        return nil
    end
    if SaveYourWorld.shouldShowPauseTimer and not SaveYourWorld.shouldShowPauseTimer() then
        return nil
    end

    local rt = SaveYourWorld.Runtime
    local isRecent = false
    local lastSaveText

    if not rt.lastSaveRealMs or not getTimestampMs then
        lastSaveText = getText("UI_SaveYourWorld_Timer_LastNever")
    else
        local now = getTimestampMs() or rt.lastSaveRealMs
        local diffSec = math.max(0, math.floor((now - rt.lastSaveRealMs) / 1000))
        if diffSec < 5 then
            lastSaveText = getText("UI_SaveYourWorld_Timer_LastJustNow")
            isRecent = true
        elseif diffSec < 60 then
            lastSaveText = getText("UI_SaveYourWorld_Timer_LastSec", tostring(diffSec))
        elseif diffSec < 3600 then
            lastSaveText = getText("UI_SaveYourWorld_Timer_LastMin", tostring(math.floor(diffSec / 60)))
        else
            local hrs = math.floor(diffSec / 3600)
            local mins = math.floor((diffSec % 3600) / 60)
            lastSaveText = getText("UI_SaveYourWorld_Timer_LastHourMin", tostring(hrs), tostring(mins))
        end
    end

    local hk = SaveYourWorld.getQuickSaveKeyLabel and SaveYourWorld.getQuickSaveKeyLabel() or nil
    local line1 = lastSaveText
    if hk then
        line1 = lastSaveText .. "  |  " .. getText("UI_SaveYourWorld_Timer_Hotkey", hk)
    end

    local line2 = nil
    local accent = isRecent and "recent" or "normal"

    if isLocalAutoSaveAuthority() then
        if not SaveYourWorld.isAutoSaveEnabled() then
            line2 = getText("UI_SaveYourWorld_Timer_AutoOff")
            accent = isRecent and "recent" or "off"
        elseif rt.state == "waiting_safe" then
            line2 = getText("UI_SaveYourWorld_Timer_WaitingSafe")
            accent = "waiting"
        elseif rt.state == "countdown" then
            local remSec = math.max(1, math.ceil((SaveYourWorld.COUNTDOWN_MS - rt.countdownElapsedMs) / 1000))
            line2 = getText("UI_SaveYourWorld_Timer_SavingIn", tostring(remSec))
            accent = "waiting"
        else
            local remMs = math.max(0, SaveYourWorld.getIntervalMs() - rt.elapsedMs)
            local totalSec = math.max(0, math.ceil(remMs / 1000))
            line2 = getText("UI_SaveYourWorld_Timer_NextIn", formatRemainingDuration(totalSec))
        end
    end

    return {
        line1 = line1,
        line2 = line2,
        accent = accent,
        isRecent = isRecent,
    }
end

local function isTypingInUI()
    if getCore then
        local core = getCore()
        if core and core.isDoingTextEntry and core:isDoingTextEntry() then
            return true
        end
    end
    if ISChat and ISChat.instance and ISChat.focused then
        return true
    end
    return false
end

local function onQuickSaveKeyPressed(key)
    if type(key) ~= "number" or key <= 0 then
        return
    end
    local targetKey = SaveYourWorld.getQuickSaveKey and SaveYourWorld.getQuickSaveKey() or 0
    if targetKey <= 0 or key ~= targetKey then
        return
    end
    if not SaveYourWorld.canControlWorldSave() then
        return
    end
    if MainScreen and MainScreen.instance then
        if not MainScreen.instance.inGame or MainScreen.instance:isVisible() then
            return
        end
    end
    if MainOptions and MainOptions.instance and MainOptions.instance:isVisible() then
        return
    end
    if SaveYourWorld.dragOverlay and SaveYourWorld.dragOverlay:isVisible() then
        return
    end
    if isTypingInUI() then
        return
    end

    local player = getSpecificPlayer(0) or getPlayer()
    if not player or (player.isDead and player:isDead()) then
        return
    end
    if SaveYourWorld.isManualSaveOnCooldown() then
        return
    end

    if SaveYourWorld.performSave(true) then
        if getSoundManager then
            local sm = getSoundManager()
            if sm and sm.playUISound then
                sm:playUISound("UIActivateMainMenuItem")
            end
        end
    end
end

local function notifyCoopClientsPhase(phase)
    if isClient() and isCoopHost and isCoopHost() and sendClientCommand then
        local player = getSpecificPlayer(0) or getPlayer()
        if player then
            sendClientCommand(player, SaveYourWorld.MOD_ID, "BroadcastPhase", { phase = phase })
        end
    end
end

local function onTickAutoSave()
    if not isLocalAutoSaveAuthority() then
        return
    end

    local rt = SaveYourWorld.Runtime
    local now = getTimestampMs and getTimestampMs() or nil

    if not SaveYourWorld.isAutoSaveEnabled() then
        if rt.state == "countdown" then
            SaveYourWorld.hideIndicator()
            notifyCoopClientsPhase("cancel")
        end
        rt.state = "idle"
        rt.elapsedMs = 0
        rt.countdownElapsedMs = 0
        rt.lastTickRealMs = now
        return
    end

    if isSimulationPaused() then
        rt.lastTickRealMs = now
        return
    end

    local player = getSpecificPlayer(0) or getPlayer()
    if not player or (player.isDead and player:isDead()) then
        if rt.state == "countdown" then
            SaveYourWorld.hideIndicator()
            notifyCoopClientsPhase("cancel")
        end
        rt.state = "idle"
        rt.lastTickRealMs = now
        return
    end

    local dt = 16
    if now then
        if rt.lastTickRealMs then
            dt = math.max(0, math.min(now - rt.lastTickRealMs, 250))
        end
        rt.lastTickRealMs = now
    else
        dt = math.max(0, math.min(UIManager.getMillisSinceLastRender() or 16, 250))
    end

    local safeNow = true
    if SaveYourWorld.isSafeModeEnabled() then
        safeNow = SaveYourWorld.isPlayerSafeToSave(player)
        if safeNow then
            rt.calmMs = math.min(SaveYourWorld.SAFE_CALM_MS, rt.calmMs + dt)
        else
            rt.calmMs = 0
        end
    else
        rt.calmMs = SaveYourWorld.SAFE_CALM_MS
    end

    if rt.state == "idle" then
        rt.elapsedMs = rt.elapsedMs + dt
        if rt.elapsedMs >= SaveYourWorld.getIntervalMs() then
            if safeNow and rt.calmMs >= SaveYourWorld.SAFE_CALM_MS then
                rt.state = "countdown"
                rt.countdownElapsedMs = 0
                SaveYourWorld.startCountdownIndicator(SaveYourWorld.COUNTDOWN_MS)
                notifyCoopClientsPhase("countdown")
            else
                rt.state = "waiting_safe"
            end
        end
    elseif rt.state == "waiting_safe" then
        if safeNow and rt.calmMs >= SaveYourWorld.SAFE_CALM_MS then
            rt.state = "countdown"
            rt.countdownElapsedMs = 0
            SaveYourWorld.startCountdownIndicator(SaveYourWorld.COUNTDOWN_MS)
            notifyCoopClientsPhase("countdown")
        end
    elseif rt.state == "countdown" then
        -- Abort countdown immediately if sudden danger appears during the 3s window
        if SaveYourWorld.isSafeModeEnabled() and not safeNow then
            rt.state = "waiting_safe"
            rt.countdownElapsedMs = 0
            SaveYourWorld.hideIndicator()
            notifyCoopClientsPhase("cancel")
            return
        end

        rt.countdownElapsedMs = rt.countdownElapsedMs + dt
        if rt.countdownElapsedMs >= SaveYourWorld.COUNTDOWN_MS then
            SaveYourWorld.performSave(false)
        end
    end
end

local function onServerCommand(module, command, args)
    if module ~= SaveYourWorld.MOD_ID then return end
    -- Local authority already drives its own indicator directly
    if isLocalAutoSaveAuthority() then return end

    if command == "IndicatorPhase" and args then
        if args.phase == "countdown" then
            SaveYourWorld.remoteCountdownActive = true
            SaveYourWorld.startCountdownIndicator(SaveYourWorld.COUNTDOWN_MS)
        elseif args.phase == "complete" then
            SaveYourWorld.remoteCountdownActive = false
            SaveYourWorld.showCompleteIndicator(SaveYourWorld.COMPLETE_MS)
        elseif args.phase == "cancel" then
            SaveYourWorld.remoteCountdownActive = false
            SaveYourWorld.hideIndicator()
        end
    end
end

local function onGameStartInit()
    SaveYourWorld.Runtime.lastSaveRealMs = nil
    SaveYourWorld.resetAutoSaveCycle()
    SaveYourWorld.hideIndicator()
end

Events.OnGameStart.Add(onGameStartInit)
Events.OnTick.Add(onTickAutoSave)
Events.OnServerCommand.Add(onServerCommand)
Events.OnKeyPressed.Add(onQuickSaveKeyPressed)
