if isServer() then return end

require "SaveYourWorld_Shared"

SaveYourWorld.Options = SaveYourWorld.Options or {}

function SaveYourWorld.saveModOptionsSafe()
    if not PZAPI or not PZAPI.ModOptions then return end
    if PZAPI.ModOptions.OtherOptions then
        for i, line in ipairs(PZAPI.ModOptions.OtherOptions) do
            if type(line) == "string" and not line:match("\n$") then
                PZAPI.ModOptions.OtherOptions[i] = line .. "\r\n"
            end
        end
    end
    PZAPI.ModOptions:save()
end

function SaveYourWorld.onClickDragPositionBtn()
    if SaveYourWorld.openDragOverlay then
        SaveYourWorld.openDragOverlay()
    end
end

local function openModCommonSubfolder(relSubPath)
    if not showFolderInDesktop or not getModInfoByID then return end
    local modInfo = getModInfoByID(SaveYourWorld.MOD_ID)
    if not modInfo then return end

    local sep = (getFileSeparator and getFileSeparator()) or "/"
    local baseDir = nil
    if modInfo.getCommonDir then
        baseDir = modInfo:getCommonDir()
    end
    if not baseDir or baseDir == "" then
        if modInfo.getDir then
            baseDir = modInfo:getDir() .. sep .. "common"
        end
    end
    if not baseDir or baseDir == "" then return end

    local fullPath = baseDir .. sep .. relSubPath:gsub("/", sep)
    pcall(showFolderInDesktop, fullPath)
end

function SaveYourWorld.onClickOpenSoundFolder()
    openModCommonSubfolder("media/sound/SaveYourWorld")
end

function SaveYourWorld.onClickOpenIconFolder()
    openModCommonSubfolder("media/ui/SaveYourWorld/custom")
end

local function getLiveOptionValue(optId)
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if not opts then return nil end
    local opt = opts:getOption(optId)
    if not opt then return nil end

    if MainOptions and MainOptions.instance and MainOptions.instance:isVisible() and opt.element then
        if opt.type == "combobox" and opt.element.selected then
            return opt.element.selected
        elseif opt.type == "slider" and opt.element.getCurrentValue then
            return opt.element:getCurrentValue()
        elseif opt.type == "tickbox" and opt.element.isSelected then
            return opt.element:isSelected(1) == true
        end
    end

    if opt.getValue then
        return opt:getValue()
    end
    return nil
end

function SaveYourWorld.onClickTestPreview()
    local liveSound = tonumber(getLiveOptionValue("SaveSound")) or SaveYourWorld.getSaveSoundMode()
    if SaveYourWorld.reloadCustomIcons then
        SaveYourWorld.reloadCustomIcons()
    end
    if SaveYourWorld.playSaveSound then
        SaveYourWorld.playSaveSound(liveSound)
    end
    if SaveYourWorld.startPreviewSequence then
        SaveYourWorld.startPreviewSequence()
    end
end

local function initModOptions()
    if not PZAPI or not PZAPI.ModOptions then return end

    local opts = PZAPI.ModOptions:create(SaveYourWorld.MOD_ID, "UI_SaveYourWorld_OptionsTitle")
    SaveYourWorld.modOptions = opts

    opts:addDescription("UI_SaveYourWorld_OptionsDesc")
    opts:addSeparator()

    opts:addKeyBind(
        "QuickSaveKey",
        "Quick Save Hotkey",
        (Keyboard and Keyboard.KEY_F7) or 65,
        "UI_SaveYourWorld_QuickSaveKey_tooltip"
    )

    local modCombo = opts:addComboBox(
        "QuickSaveModifier",
        "UI_SaveYourWorld_QuickSaveModifier",
        "UI_SaveYourWorld_QuickSaveModifier_tooltip"
    )
    modCombo:addItem("UI_SaveYourWorld_Mod_None", true)
    modCombo:addItem("UI_SaveYourWorld_Mod_Ctrl", false)
    modCombo:addItem("UI_SaveYourWorld_Mod_Shift", false)
    modCombo:addItem("UI_SaveYourWorld_Mod_Alt", false)

    opts:addTickBox(
        "ShowPauseTimer",
        "UI_SaveYourWorld_ShowPauseTimer",
        true,
        "UI_SaveYourWorld_ShowPauseTimer_tooltip"
    )

    opts:addTickBox(
        "EnableBackupTrigger",
        "UI_SaveYourWorld_EnableBackupTrigger",
        true,
        "UI_SaveYourWorld_EnableBackupTrigger_tooltip"
    )

    opts:addSeparator()

    local soundCombo = opts:addComboBox(
        "SaveSound",
        "UI_SaveYourWorld_SaveSound",
        "UI_SaveYourWorld_SaveSound_tooltip"
    )
    soundCombo:addItem("UI_SaveYourWorld_Sound_Off", true)
    soundCombo:addItem("UI_SaveYourWorld_Sound_Default", false)
    soundCombo:addItem("UI_SaveYourWorld_Sound_VanillaClick", false)
    soundCombo:addItem("UI_SaveYourWorld_Sound_Custom", false)

    opts:addButton(
        "OpenSoundFolderBtn",
        "UI_SaveYourWorld_OpenSoundFolderBtn",
        "UI_SaveYourWorld_OpenSoundFolderBtn_tooltip",
        SaveYourWorld.onClickOpenSoundFolder
    )

    opts:addSeparator()

    opts:addTickBox(
        "ShowIndicator",
        "UI_SaveYourWorld_ShowIndicator",
        true,
        "UI_SaveYourWorld_ShowIndicator_tooltip"
    )

    local iconCombo = opts:addComboBox(
        "IndicatorIcon",
        "UI_SaveYourWorld_IndicatorIcon",
        "UI_SaveYourWorld_IndicatorIcon_tooltip"
    )
    iconCombo:addItem("UI_SaveYourWorld_Icon_Default", true)
    iconCombo:addItem("UI_SaveYourWorld_Icon_Custom", false)

    opts:addButton(
        "OpenIconFolderBtn",
        "UI_SaveYourWorld_OpenIconFolderBtn",
        "UI_SaveYourWorld_OpenIconFolderBtn_tooltip",
        SaveYourWorld.onClickOpenIconFolder
    )

    opts:addSlider(
        "IndicatorOpacity",
        "UI_SaveYourWorld_IndicatorOpacity",
        10,
        100,
        5,
        100,
        "UI_SaveYourWorld_IndicatorOpacity_tooltip"
    )

    local sizeCombo = opts:addComboBox(
        "IndicatorSize",
        "UI_SaveYourWorld_IndicatorSize",
        "UI_SaveYourWorld_IndicatorSize_tooltip"
    )
    sizeCombo:addItem("UI_SaveYourWorld_Size_Small", true)
    sizeCombo:addItem("UI_SaveYourWorld_Size_Medium", false)
    sizeCombo:addItem("UI_SaveYourWorld_Size_Large", false)
    sizeCombo:addItem("UI_SaveYourWorld_Size_Custom", false)

    opts:addSlider(
        "CustomSize",
        "UI_SaveYourWorld_CustomSize",
        16,
        512,
        1,
        128,
        "UI_SaveYourWorld_CustomSize_tooltip"
    )

    local posCombo = opts:addComboBox(
        "IndicatorPosition",
        "UI_SaveYourWorld_IndicatorPosition",
        "UI_SaveYourWorld_IndicatorPosition_tooltip"
    )
    posCombo:addItem("UI_SaveYourWorld_Pos_BottomLeft", true)
    posCombo:addItem("UI_SaveYourWorld_Pos_BottomRight", false)
    posCombo:addItem("UI_SaveYourWorld_Pos_TopLeft", false)
    posCombo:addItem("UI_SaveYourWorld_Pos_TopRight", false)
    posCombo:addItem("UI_SaveYourWorld_Pos_Custom", false)

    opts:addSlider(
        "CustomX",
        "UI_SaveYourWorld_CustomX",
        0,
        100,
        1,
        3,
        "UI_SaveYourWorld_CustomX_tooltip"
    )

    opts:addSlider(
        "CustomY",
        "UI_SaveYourWorld_CustomY",
        0,
        100,
        1,
        90,
        "UI_SaveYourWorld_CustomY_tooltip"
    )

    opts:addButton(
        "MoveCustomBtn",
        "UI_SaveYourWorld_MoveBtn",
        "UI_SaveYourWorld_MoveBtn_tooltip",
        SaveYourWorld.onClickDragPositionBtn
    )

    opts:addButton(
        "TestPreviewBtn",
        "UI_SaveYourWorld_TestPreviewBtn",
        "UI_SaveYourWorld_TestPreviewBtn_tooltip",
        SaveYourWorld.onClickTestPreview
    )
end

initModOptions()

function SaveYourWorld.getQuickSaveKey()
    local defaultKey = (Keyboard and Keyboard.KEY_F7) or 65
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local opt = opts:getOption("QuickSaveKey")
        if opt and opt.getValue then
            local val = tonumber(opt:getValue())
            if val ~= nil then
                return math.max(0, math.floor(val))
            end
        end
    end
    return defaultKey
end

function SaveYourWorld.getQuickSaveModifier()
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local opt = opts:getOption("QuickSaveModifier")
        if opt and opt.getValue then
            local val = tonumber(opt:getValue()) or SaveYourWorld.MOD_NONE
            if val >= 1 and val <= 4 then
                return val
            end
        end
    end
    return SaveYourWorld.MOD_NONE
end

function SaveYourWorld.isQuickSaveModifierHeld()
    local mod = SaveYourWorld.getQuickSaveModifier()
    if mod == SaveYourWorld.MOD_NONE then
        return true
    end
    if not Keyboard or not Keyboard.isKeyDown then
        return false
    end
    if mod == SaveYourWorld.MOD_CTRL then
        return (Keyboard.KEY_LCONTROL and Keyboard.isKeyDown(Keyboard.KEY_LCONTROL))
            or (Keyboard.KEY_RCONTROL and Keyboard.isKeyDown(Keyboard.KEY_RCONTROL))
            or false
    elseif mod == SaveYourWorld.MOD_SHIFT then
        return (Keyboard.KEY_LSHIFT and Keyboard.isKeyDown(Keyboard.KEY_LSHIFT))
            or (Keyboard.KEY_RSHIFT and Keyboard.isKeyDown(Keyboard.KEY_RSHIFT))
            or false
    elseif mod == SaveYourWorld.MOD_ALT then
        return (Keyboard.KEY_LMENU and Keyboard.isKeyDown(Keyboard.KEY_LMENU))
            or (Keyboard.KEY_RMENU and Keyboard.isKeyDown(Keyboard.KEY_RMENU))
            or false
    end
    return true
end

function SaveYourWorld.getQuickSaveKeyLabel()
    local key = SaveYourWorld.getQuickSaveKey()
    if not key or key <= 0 then
        return nil
    end
    if Keyboard and Keyboard.KEY_NONE and key == Keyboard.KEY_NONE then
        return nil
    end
    if getKeyName then
        local name = getKeyName(key)
        if type(name) == "string" and name ~= "" and name:upper() ~= "NONE" then
            local mod = SaveYourWorld.getQuickSaveModifier()
            if mod == SaveYourWorld.MOD_CTRL then
                return "Ctrl+" .. name
            elseif mod == SaveYourWorld.MOD_SHIFT then
                return "Shift+" .. name
            elseif mod == SaveYourWorld.MOD_ALT then
                return "Alt+" .. name
            end
            return name
        end
    end
    return nil
end

function SaveYourWorld.shouldShowPauseTimer()
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local opt = opts:getOption("ShowPauseTimer")
        if opt and opt.getValue then
            return opt:getValue() == true
        end
    end
    return true
end

function SaveYourWorld.shouldWriteBackupTrigger()
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local opt = opts:getOption("EnableBackupTrigger")
        if opt and opt.getValue then
            return opt:getValue() == true
        end
    end
    return true
end

function SaveYourWorld.getSaveSoundMode()
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local opt = opts:getOption("SaveSound")
        if opt and opt.getValue then
            local val = tonumber(opt:getValue()) or SaveYourWorld.SOUND_OFF
            if val >= 1 and val <= 4 then
                return val
            end
        end
    end
    return SaveYourWorld.SOUND_OFF
end

function SaveYourWorld.playSaveSound(modeOverride)
    local mode = modeOverride or SaveYourWorld.getSaveSoundMode()
    if mode == SaveYourWorld.SOUND_OFF then
        return false
    end

    local soundName = nil
    if mode == SaveYourWorld.SOUND_DEFAULT then
        soundName = "SaveYourWorld_Save"
    elseif mode == SaveYourWorld.SOUND_UI_CLICK then
        soundName = "UIActivateMainMenuItem"
    elseif mode == SaveYourWorld.SOUND_CUSTOM then
        soundName = "SaveYourWorld_Custom"
    end
    if not soundName then
        return false
    end

    if getSoundManager then
        local sm = getSoundManager()
        if sm and sm.playUISound then
            local ok = pcall(function()
                sm:playUISound(soundName)
            end)
            return ok
        end
    end
    return false
end

function SaveYourWorld.shouldShowIndicator()
    local live = getLiveOptionValue("ShowIndicator")
    if live ~= nil then
        return live == true
    end
    return true
end

function SaveYourWorld.getIndicatorIconMode()
    local val = tonumber(getLiveOptionValue("IndicatorIcon")) or SaveYourWorld.ICON_DEFAULT
    if val >= 1 and val <= 2 then
        return val
    end
    return SaveYourWorld.ICON_DEFAULT
end

function SaveYourWorld.getIndicatorOpacity()
    local pct = tonumber(getLiveOptionValue("IndicatorOpacity")) or 100
    pct = math.max(10, math.min(100, pct))
    return pct / 100.0
end

function SaveYourWorld.getIndicatorSizeMode()
    local val = tonumber(getLiveOptionValue("IndicatorSize")) or SaveYourWorld.SIZE_SMALL
    if val >= 1 and val <= 4 then
        return val
    end
    return SaveYourWorld.SIZE_SMALL
end

function SaveYourWorld.getCustomIndicatorSize()
    local px = tonumber(getLiveOptionValue("CustomSize")) or 128
    return math.max(16, math.min(512, math.floor(px + 0.5)))
end

function SaveYourWorld.getIndicatorPositionMode()
    local val = tonumber(getLiveOptionValue("IndicatorPosition")) or SaveYourWorld.POS_BOTTOM_LEFT
    if val >= 1 and val <= 5 then
        return val
    end
    return SaveYourWorld.POS_BOTTOM_LEFT
end

function SaveYourWorld.getCustomPercent()
    local pctX = tonumber(getLiveOptionValue("CustomX")) or 3
    local pctY = tonumber(getLiveOptionValue("CustomY")) or 90
    pctX = math.max(0, math.min(100, pctX))
    pctY = math.max(0, math.min(100, pctY))
    return pctX, pctY
end

function SaveYourWorld.setCustomPercentAndSave(pctX, pctY)
    pctX = math.max(0, math.min(100, math.floor(pctX + 0.5)))
    pctY = math.max(0, math.min(100, math.floor(pctY + 0.5)))

    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local posOpt = opts:getOption("IndicatorPosition")
        if posOpt and posOpt.setValue then
            posOpt:setValue(SaveYourWorld.POS_CUSTOM)
        end
        local optX = opts:getOption("CustomX")
        if optX and optX.setValue then
            optX:setValue(pctX)
            if optX.element and optX.element.label then
                optX.element.label:setName(tostring(pctX))
            end
        end
        local optY = opts:getOption("CustomY")
        if optY and optY.setValue then
            optY:setValue(pctY)
            if optY.element and optY.element.label then
                optY.element.label:setName(tostring(pctY))
            end
        end
    end

    SaveYourWorld.saveModOptionsSafe()
end
