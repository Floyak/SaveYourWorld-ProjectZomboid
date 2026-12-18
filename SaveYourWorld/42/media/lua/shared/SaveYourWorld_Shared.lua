SaveYourWorld = SaveYourWorld or {}

SaveYourWorld.MOD_ID = "SaveYourWorld"

-- Indicator timing constants (in real milliseconds)
SaveYourWorld.COUNTDOWN_MS = 3000
SaveYourWorld.COMPLETE_MS = 1000
SaveYourWorld.SAFE_CALM_MS = 2000
SaveYourWorld.MANUAL_COOLDOWN_MS = 2000

-- Indicator position modes (matches ComboBox indices in ModOptions)
SaveYourWorld.POS_BOTTOM_LEFT = 1
SaveYourWorld.POS_BOTTOM_RIGHT = 2
SaveYourWorld.POS_TOP_LEFT = 3
SaveYourWorld.POS_TOP_RIGHT = 4
SaveYourWorld.POS_CUSTOM = 5

-- Indicator size modes (matches ComboBox indices in ModOptions)
SaveYourWorld.SIZE_SMALL = 1   -- 128x128
SaveYourWorld.SIZE_MEDIUM = 2  -- 256x256
SaveYourWorld.SIZE_LARGE = 3   -- 512x512
SaveYourWorld.SIZE_CUSTOM = 4  -- Custom pixel size

-- Indicator icon modes (matches ComboBox indices in ModOptions)
SaveYourWorld.ICON_DEFAULT = 1
SaveYourWorld.ICON_CUSTOM = 2

-- Save sound modes (matches ComboBox indices in ModOptions)
SaveYourWorld.SOUND_OFF = 1
SaveYourWorld.SOUND_DEFAULT = 2
SaveYourWorld.SOUND_UI_CLICK = 3
SaveYourWorld.SOUND_CUSTOM = 4

-- Quick Save modifier modes (matches ComboBox indices in ModOptions)
SaveYourWorld.MOD_NONE = 1
SaveYourWorld.MOD_CTRL = 2
SaveYourWorld.MOD_SHIFT = 3
SaveYourWorld.MOD_ALT = 4

-- Maximum time (ms) Co-op host waits for remote players in combat before proceeding with auto-save
SaveYourWorld.COOP_REMOTE_WAIT_CAP_MS = 60000

-- Animated countdown sprite frames (30 frames x 100ms = 3000ms)
SaveYourWorld.COUNTDOWN_FRAME_COUNT = 30

function SaveYourWorld.getSandboxTable()
    if SandboxVars and SandboxVars.SaveYourWorld then
        return SandboxVars.SaveYourWorld
    end
    return nil
end

function SaveYourWorld.isAutoSaveEnabled()
    local sb = SaveYourWorld.getSandboxTable()
    if sb and sb.EnableAutoSave ~= nil then
        return sb.EnableAutoSave == true
    end
    return true
end

function SaveYourWorld.getIntervalMinutes()
    local sb = SaveYourWorld.getSandboxTable()
    local mins = sb and tonumber(sb.SaveIntervalMinutes) or 30
    if not mins or mins < 1 then
        mins = 1
    elseif mins > 240 then
        mins = 240
    end
    return mins
end

function SaveYourWorld.getIntervalMs()
    return SaveYourWorld.getIntervalMinutes() * 60 * 1000
end

function SaveYourWorld.isSafeModeEnabled()
    local sb = SaveYourWorld.getSandboxTable()
    if sb and sb.SafeAutoSave ~= nil then
        return sb.SafeAutoSave == true
    end
    return true
end
