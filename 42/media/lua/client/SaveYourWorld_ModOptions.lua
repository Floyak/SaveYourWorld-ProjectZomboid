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

    opts:addTickBox(
        "ShowPauseTimer",
        "UI_SaveYourWorld_ShowPauseTimer",
        true,
        "UI_SaveYourWorld_ShowPauseTimer_tooltip"
    )

    opts:addSeparator()

    opts:addTickBox(
        "ShowIndicator",
        "UI_SaveYourWorld_ShowIndicator",
        true,
        "UI_SaveYourWorld_ShowIndicator_tooltip"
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

function SaveYourWorld.shouldShowIndicator()
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local opt = opts:getOption("ShowIndicator")
        if opt and opt.getValue then
            return opt:getValue() == true
        end
    end
    return true
end

function SaveYourWorld.getIndicatorSizeMode()
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local opt = opts:getOption("IndicatorSize")
        if opt and opt.getValue then
            local val = tonumber(opt:getValue()) or SaveYourWorld.SIZE_SMALL
            if val >= 1 and val <= 4 then
                return val
            end
        end
    end
    return SaveYourWorld.SIZE_SMALL
end

function SaveYourWorld.getCustomIndicatorSize()
    local px = 128
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local opt = opts:getOption("CustomSize")
        if opt and opt.getValue then
            px = tonumber(opt:getValue()) or px
        end
    end
    return math.max(16, math.min(512, math.floor(px + 0.5)))
end

function SaveYourWorld.getIndicatorPositionMode()
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local opt = opts:getOption("IndicatorPosition")
        if opt and opt.getValue then
            local val = tonumber(opt:getValue()) or SaveYourWorld.POS_BOTTOM_LEFT
            if val >= 1 and val <= 5 then
                return val
            end
        end
    end
    return SaveYourWorld.POS_BOTTOM_LEFT
end

function SaveYourWorld.getCustomPercent()
    local pctX, pctY = 3, 90
    local opts = SaveYourWorld.modOptions or (PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(SaveYourWorld.MOD_ID))
    if opts then
        local optX = opts:getOption("CustomX")
        local optY = opts:getOption("CustomY")
        if optX and optX.getValue then
            pctX = tonumber(optX:getValue()) or pctX
        end
        if optY and optY.getValue then
            pctY = tonumber(optY:getValue()) or pctY
        end
    end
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
