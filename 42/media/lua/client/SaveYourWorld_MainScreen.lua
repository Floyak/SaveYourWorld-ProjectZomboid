if isServer() then return end

require "OptionScreens/MainScreen"
require "SaveYourWorld_Shared"
require "SaveYourWorld_Client"
require "SaveYourWorld_IndicatorUI"

local orig_MainScreen_instantiate = MainScreen.instantiate
local orig_MainScreen_prerender = MainScreen.prerender
local orig_MainScreen_render = MainScreen.render
local orig_MainScreen_onMenuItemMouseDownMainMenu = MainScreen.onMenuItemMouseDownMainMenu
local orig_MainScreen_onGainJoypadFocus = MainScreen.onGainJoypadFocus

local KNOWN_MENU_KEYS = {
    returnOption = true,
    saveWorldOption = true,
    scoreOption = true,
    inviteOption = true,
    optionsOption = true,
    exitOption = true,
    quitToDesktopOption = true,
    controllerLabel = true,
    controllerLabel2 = true,
}

local function layoutInGamePauseMenu(self)
    if not self or not self.inGame or not self.bottomPanel then
        return
    end

    local canSave = SaveYourWorld.canControlWorldSave()
    if self.saveWorldOption then
        self.saveWorldOption:setVisible(canSave)
        if canSave then
            if SaveYourWorld.getPauseMenuSaveLabel then
                self.saveWorldOption.name = SaveYourWorld.getPauseMenuSaveLabel()
            end
            if SaveYourWorld.getPauseMenuSaveTooltip then
                self.saveWorldOption.tooltip = SaveYourWorld.getPauseMenuSaveTooltip()
            end
            if SaveYourWorld.isManualSaveOnCooldown() then
                self.saveWorldOption:setColor(0.55, 0.85, 0.55)
            else
                self.saveWorldOption:setColor(1.0, 1.0, 1.0)
            end
        end
    end

    local labelSeparator = 16
    local y = 0

    if self.returnOption and self.returnOption:isVisible() then
        self.returnOption:setY(y)
        y = self.returnOption:getBottom() + labelSeparator
    end

    if self.saveWorldOption and self.saveWorldOption:isVisible() then
        self.saveWorldOption:setY(y)
        y = self.saveWorldOption:getBottom() + labelSeparator
    end

    if isClient() then
        if self.scoreOption and self.scoreOption:isVisible() then
            self.scoreOption:setY(y)
            y = self.scoreOption:getBottom()
        end
        if self.inviteOption and self.inviteOption:isVisible() then
            self.inviteOption:setY(y)
            y = self.inviteOption:getBottom()
        end
        if (self.scoreOption and self.scoreOption:isVisible()) or (self.inviteOption and self.inviteOption:isVisible()) then
            y = y + labelSeparator
        end
    end

    if self.optionsOption and self.optionsOption:isVisible() then
        self.optionsOption:setY(y)
        y = self.optionsOption:getBottom() + labelSeparator
    end

    -- Preserve any custom labels added to bottomPanel by other mods
    local knownRefs = {}
    for k, _ in pairs(KNOWN_MENU_KEYS) do
        if self[k] then
            knownRefs[self[k]] = true
        end
    end

    local extraLabels = {}
    local children = self.bottomPanel:getChildren()
    if children then
        for _, child in pairs(children) do
            if child and child.Type == "ISLabel" and child:isVisible() and not knownRefs[child] then
                table.insert(extraLabels, child)
            end
        end
    end
    if #extraLabels > 0 then
        table.sort(extraLabels, function(a, b)
            return (a:getY() or 0) < (b:getY() or 0)
        end)
        for _, extra in ipairs(extraLabels) do
            extra:setY(y)
            y = extra:getBottom()
        end
        y = y + labelSeparator
    end

    if self.exitOption and self.exitOption:isVisible() then
        self.exitOption:setY(y)
        y = self.exitOption:getBottom()
        if not isClient() then
            y = y + labelSeparator
        end
    end

    if self.quitToDesktopOption and self.quitToDesktopOption:isVisible() then
        self.quitToDesktopOption:setY(y)
        y = self.quitToDesktopOption:getBottom()
    end

    self.bottomPanel:setHeight(y)
end

function MainScreen:instantiate(...)
    orig_MainScreen_instantiate(self, ...)

    if self.inGame and self.bottomPanel then
        local labelHgt = getTextManager():getFontHeight(UIFont.Large) + 8 * 2
        local saveLabel = ISLabel:new(0, 0, labelHgt, getText("UI_SaveYourWorld_MenuSave"), 1, 1, 1, 1, UIFont.Large, true)
        saveLabel.internal = "SAVEYOURWORLD"
        saveLabel:initialise()
        saveLabel.onMouseDown = MainScreen.onMenuItemMouseDownMainMenu
        saveLabel.fade = UITransition.new()
        saveLabel.fade:setFadeIn(false)
        saveLabel.prerender = MainScreen.prerenderBottomPanelLabel
        self.bottomPanel:addChild(saveLabel)
        self.saveWorldOption = saveLabel

        self.maxMenuItemWidth = math.max(self.maxMenuItemWidth or 0, saveLabel:getWidth())
        saveLabel:setWidth(self.bottomPanel:getWidth())

        layoutInGamePauseMenu(self)
    end
end

function MainScreen:prerender(...)
    if self.inGame then
        layoutInGamePauseMenu(self)
    end
    orig_MainScreen_prerender(self, ...)
    if self.inGame and self.bottomPanel and self.saveWorldOption and self.saveWorldOption:isVisible() then
        local tm = getTextManager()
        local textW = 0
        if tm and tm.MeasureStringX then
            textW = tm:MeasureStringX(self.saveWorldOption.font or UIFont.Large, self.saveWorldOption.name)
        end
        local targetW = math.max(self.bottomPanel:getWidth(), textW)
        self.saveWorldOption:setWidth(targetW)
        self.bottomPanel:setWidth(targetW)
    end
end

function MainScreen:render(...)
    orig_MainScreen_render(self, ...)
    if self.inGame then
        layoutInGamePauseMenu(self)
    end
    SaveYourWorld.renderOnMainScreen(self)
end

MainScreen.onMenuItemMouseDownMainMenu = function(item, x, y)
    if item and item.internal == "SAVEYOURWORLD" then
        if MainScreen.instance then
            if MainScreen.instance.delay and MainScreen.instance.delay > 0 then
                return
            end
            if MainScreen.instance.checkSavefileModal then
                return
            end
        end

        if SaveYourWorld.isManualSaveOnCooldown() then
            return
        end

        getSoundManager():playUISound("UIActivateMainMenuItem")
        SaveYourWorld.performSave(true)
        -- Stay inside the Pause Menu so the player sees the 1-second complite_save indicator
        return
    end

    return orig_MainScreen_onMenuItemMouseDownMainMenu(item, x, y)
end

function MainScreen:onGainJoypadFocus(joypadData, ...)
    orig_MainScreen_onGainJoypadFocus(self, joypadData, ...)

    if self.inGame and self.saveWorldOption and self.saveWorldOption:isVisible() and self.joypadButtonsY then
        self.saveWorldOption:setJoypadFocused(false)
        local inserted = false
        for i, row in ipairs(self.joypadButtonsY) do
            if row[1] == self.returnOption then
                table.insert(self.joypadButtonsY, i + 1, { self.saveWorldOption })
                inserted = true
                break
            end
        end
        if not inserted then
            table.insert(self.joypadButtonsY, 1, { self.saveWorldOption })
        end

        if self.defaultJoypadOption then
            for k, v in ipairs(self.joypadButtonsY) do
                if v[1] == self.defaultJoypadOption then
                    self.joypadIndexY = k
                    self.joypadIndex = 1
                    self.joypadButtons = self.joypadButtonsY[k]
                    break
                end
            end
        end
    end
end
