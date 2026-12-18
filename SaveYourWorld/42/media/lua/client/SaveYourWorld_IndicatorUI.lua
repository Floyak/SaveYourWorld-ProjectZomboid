if isServer() then return end

require "ISUI/ISUIElement"
require "ISUI/ISPanel"
require "SaveYourWorld_Shared"
require "SaveYourWorld_ModOptions"

SaveYourWorld.IndicatorState = {
    mode = "none",       -- "none" | "countdown" | "complete"
    remainingMs = 0,
    totalMs = 0,
    elapsedPulseMs = 0,
    previewMode = false,
}

local textures = {
    idle = nil,
    time = nil,
    complete = nil,
    countdownFrames = nil,
}

local customTextures = {
    loaded = false,
    idle = nil,
    countdown = nil,
    complete = nil,
    countdownFrames = nil,
}

local function safeTryTexture(path)
    if tryGetTexture then
        return tryGetTexture(path)
    end
    if getTexture then
        return getTexture(path)
    end
    return nil
end

function SaveYourWorld.reloadCustomIcons()
    customTextures.loaded = false
    customTextures.idle = nil
    customTextures.countdown = nil
    customTextures.complete = nil
    customTextures.countdownFrames = nil
end

local function getCustomSprites()
    if not customTextures.loaded then
        customTextures.loaded = true
        customTextures.idle = safeTryTexture("media/ui/SaveYourWorld/custom/custom_idle.png")
        customTextures.countdown = safeTryTexture("media/ui/SaveYourWorld/custom/custom_countdown.png")
        customTextures.complete = safeTryTexture("media/ui/SaveYourWorld/custom/custom_complete.png")

        local frames = {}
        for i = 1, 60 do
            local tex = safeTryTexture(string.format("media/ui/SaveYourWorld/custom/custom_countdown_%02d.png", i))
            if not tex then
                break
            end
            table.insert(frames, tex)
        end
        customTextures.countdownFrames = frames
    end
    return customTextures
end

local function getSprites()
    if not textures.idle then
        textures.idle = getTexture("media/ui/SaveYourWorld/idle_save.png")
    end
    if not textures.time then
        textures.time = getTexture("media/ui/SaveYourWorld/time_save.png")
    end
    if not textures.complete then
        textures.complete = getTexture("media/ui/SaveYourWorld/complite_save.png")
    end
    if not textures.countdownFrames then
        local frames = {}
        local count = SaveYourWorld.COUNTDOWN_FRAME_COUNT or 30
        for i = 1, count do
            local path = string.format("media/ui/SaveYourWorld/frames/time_save_%02d.png", i)
            local tex = getTexture(path)
            if tex then
                table.insert(frames, tex)
            end
        end
        textures.countdownFrames = frames
    end
    return textures
end

-- Scales base 1920x1080 pixel dimensions proportionally to current screen/window size
function SaveYourWorld.getResolutionScale()
    local sw = getCore():getScreenWidth()
    local sh = getCore():getScreenHeight()
    if not sw or not sh or sw <= 0 or sh <= 0 then
        return 1.0
    end
    return math.min(sw / 1920.0, sh / 1080.0)
end

function SaveYourWorld.getIndicatorSize()
    local mode = SaveYourWorld.getIndicatorSizeMode()
    local baseSize = 128
    if mode == SaveYourWorld.SIZE_SMALL then
        baseSize = 128
    elseif mode == SaveYourWorld.SIZE_MEDIUM then
        baseSize = 256
    elseif mode == SaveYourWorld.SIZE_LARGE then
        baseSize = 512
    else
        baseSize = SaveYourWorld.getCustomIndicatorSize()
    end

    local sw = getCore():getScreenWidth()
    local sh = getCore():getScreenHeight()
    local scale = SaveYourWorld.getResolutionScale()
    local scaledSize = math.floor((baseSize * scale) + 0.5)
    local maxAllowed = math.max(16, math.min(sw, sh))
    return math.max(16, math.min(maxAllowed, scaledSize))
end

function SaveYourWorld.getIndicatorScreenRect()
    local sw = getCore():getScreenWidth()
    local sh = getCore():getScreenHeight()
    local size = SaveYourWorld.getIndicatorSize()
    local scale = SaveYourWorld.getResolutionScale()
    local margin = math.max(10, math.floor((24 * scale) + 0.5))
    local posMode = SaveYourWorld.getIndicatorPositionMode()

    local x, y
    if posMode == SaveYourWorld.POS_BOTTOM_LEFT then
        x = margin
        y = sh - size - margin
    elseif posMode == SaveYourWorld.POS_BOTTOM_RIGHT then
        x = sw - size - margin
        y = sh - size - margin
    elseif posMode == SaveYourWorld.POS_TOP_LEFT then
        -- Offset slightly past the vanilla left-hand equipment/menu bar
        x = math.max(68, math.floor((76 * scale) + 0.5))
        y = margin
    elseif posMode == SaveYourWorld.POS_TOP_RIGHT then
        x = sw - size - margin
        y = margin
    else
        local pctX, pctY = SaveYourWorld.getCustomPercent()
        x = math.floor((sw - size) * (pctX / 100.0))
        y = math.floor((sh - size) * (pctY / 100.0))
    end

    x = math.max(0, math.min(sw - size, x))
    y = math.max(0, math.min(sh - size, y))
    return x, y, size
end

function SaveYourWorld.startCountdownIndicator(durationMs)
    local st = SaveYourWorld.IndicatorState
    st.mode = "countdown"
    st.totalMs = durationMs or SaveYourWorld.COUNTDOWN_MS
    st.remainingMs = st.totalMs
    st.elapsedPulseMs = 0
    st.previewMode = false
end

function SaveYourWorld.startPreviewSequence()
    local st = SaveYourWorld.IndicatorState
    st.mode = "countdown"
    st.totalMs = SaveYourWorld.COUNTDOWN_MS
    st.remainingMs = st.totalMs
    st.elapsedPulseMs = 0
    st.previewMode = true
end

function SaveYourWorld.showCompleteIndicator(durationMs)
    local st = SaveYourWorld.IndicatorState
    st.mode = "complete"
    st.totalMs = durationMs or SaveYourWorld.COMPLETE_MS
    st.remainingMs = st.totalMs
    st.elapsedPulseMs = 0
    st.previewMode = false
end

function SaveYourWorld.hideIndicator()
    local st = SaveYourWorld.IndicatorState
    st.mode = "none"
    st.remainingMs = 0
    st.totalMs = 0
    st.elapsedPulseMs = 0
    st.previewMode = false
end

-- Advances visual timer using UI render frame delta (clamped so synchronous save freeze doesn't eat the 1s complete icon)
local lastUpdateRenderStamp = nil

local function tickIndicatorVisuals()
    local st = SaveYourWorld.IndicatorState
    if st.mode == "none" then
        lastUpdateRenderStamp = nil
        return
    end

    local rawDt = UIManager.getMillisSinceLastRender() or 16
    local nowMs = getTimestampMs and getTimestampMs() or nil
    if nowMs then
        if lastUpdateRenderStamp == nowMs then
            -- Avoid double-advancing if called twice in the exact same render pass
            return
        end
        lastUpdateRenderStamp = nowMs
    end

    local dt = math.max(0, math.min(rawDt, 100))
    st.elapsedPulseMs = st.elapsedPulseMs + dt

    -- During "countdown", SaveYourWorld_Client controls transition to "complete",
    -- except for remote server broadcasts or Mod Options test previews.
    if st.mode == "complete" or st.previewMode or SaveYourWorld.remoteCountdownActive then
        st.remainingMs = st.remainingMs - dt
        if st.remainingMs <= 0 then
            if st.mode == "countdown" and st.previewMode then
                SaveYourWorld.showCompleteIndicator(SaveYourWorld.COMPLETE_MS)
                return
            end
            if st.mode == "countdown" and SaveYourWorld.remoteCountdownActive then
                SaveYourWorld.remoteCountdownActive = false
            end
            SaveYourWorld.hideIndicator()
        end
    end
end

function SaveYourWorld.drawIndicatorOnElement(uiElem)
    tickIndicatorVisuals()

    local st = SaveYourWorld.IndicatorState
    if st.mode == "none" then return end
    if not st.previewMode and not SaveYourWorld.shouldShowIndicator() then return end
    if SaveYourWorld.dragOverlay and SaveYourWorld.dragOverlay:isVisible() then return end

    local spr = getSprites()
    local useCustom = SaveYourWorld.getIndicatorIconMode and (SaveYourWorld.getIndicatorIconMode() == SaveYourWorld.ICON_CUSTOM)
    local cspr = useCustom and getCustomSprites() or nil
    local tex = nil
    local alpha = 1.0

    if st.mode == "countdown" then
        if cspr and cspr.countdownFrames and #cspr.countdownFrames > 0 then
            local frameDuration = (SaveYourWorld.COUNTDOWN_MS or 3000) / #cspr.countdownFrames
            local frameIdx = (math.floor(st.elapsedPulseMs / frameDuration) % #cspr.countdownFrames) + 1
            tex = cspr.countdownFrames[frameIdx]
        elseif cspr and cspr.countdown then
            tex = cspr.countdown
            local wave = math.sin((st.elapsedPulseMs / 1000.0) * math.pi * 2.5)
            alpha = 0.86 + 0.14 * wave
        else
            local frames = spr.countdownFrames
            if frames and #frames > 0 then
                local frameIdx = (math.floor(st.elapsedPulseMs / 100.0) % #frames) + 1
                tex = frames[frameIdx]
            else
                tex = spr.time
            end
        end
    elseif st.mode == "complete" then
        tex = (cspr and cspr.complete) or spr.complete
        if st.remainingMs < 200 then
            alpha = math.max(0.0, st.remainingMs / 200.0)
        end
    end

    if not tex then return end

    local opacity = SaveYourWorld.getIndicatorOpacity and SaveYourWorld.getIndicatorOpacity() or 1.0
    alpha = math.max(0.0, math.min(1.0, alpha * opacity))

    local x, y, size = SaveYourWorld.getIndicatorScreenRect()
    uiElem:drawTextureScaled(tex, x, y, size, size, alpha, 1.0, 1.0, 1.0)
end

-- ============================================================================
-- In-Game Passive HUD Element (mouse click-through)
-- ============================================================================
local SaveYourWorld_HUD = ISUIElement:derive("SaveYourWorld_HUD")

function SaveYourWorld_HUD:new()
    -- Keep 0x0 size so UIManager.isOverElement / UIElement.isPointOver never hit this HUD
    -- (UIElement.onRightMouseDown/Up ignore setConsumeMouseEvents(false) when Lua returns nil,
    -- and UIElement.isPointOver blocks hover/scroll on UI panels underneath).
    local o = ISUIElement:new(0, 0, 0, 0)
    setmetatable(o, self)
    self.__index = self
    o.anchorLeft = true
    o.anchorRight = false
    o.anchorTop = true
    o.anchorBottom = false
    return o
end

function SaveYourWorld_HUD:instantiate()
    ISUIElement.instantiate(self)
    if self.javaObject then
        self.javaObject:setConsumeMouseEvents(false)
    end
end

function SaveYourWorld_HUD:onMouseDown() return false end
function SaveYourWorld_HUD:onMouseUp() return false end
function SaveYourWorld_HUD:onRightMouseDown() return false end
function SaveYourWorld_HUD:onRightMouseUp() return false end
function SaveYourWorld_HUD:onMouseWheel() return false end

function SaveYourWorld_HUD:render()
    if MainScreen and MainScreen.instance and MainScreen.instance:isVisible() then
        return
    end
    SaveYourWorld.drawIndicatorOnElement(self)
end

local function createHudInstance()
    if SaveYourWorld.hudElement then
        SaveYourWorld.hudElement:removeFromUIManager()
        SaveYourWorld.hudElement = nil
    end
    local hud = SaveYourWorld_HUD:new()
    hud:initialise()
    hud:addToUIManager()
    SaveYourWorld.hudElement = hud
end

local function onResolutionChangeHud(oldw, oldh, neww, newh)
    if SaveYourWorld.dragOverlay then
        SaveYourWorld.dragOverlay:onResolutionChange(oldw, oldh, neww, newh)
    end
end

Events.OnGameStart.Add(createHudInstance)
Events.OnResolutionChange.Add(onResolutionChangeHud)

-- Called by SaveYourWorld_MainScreen inside MainScreen:render() so indicator & test preview render over menus
function SaveYourWorld.renderOnMainScreen(mainScreen)
    if not mainScreen then return end
    SaveYourWorld.drawIndicatorOnElement(mainScreen)
end

-- ============================================================================
-- Interactive Custom Position Drag Overlay
-- ============================================================================
local SaveYourWorld_DragOverlay = ISPanel:derive("SaveYourWorld_DragOverlay")

function SaveYourWorld_DragOverlay:new()
    local sw = getCore():getScreenWidth()
    local sh = getCore():getScreenHeight()
    local o = ISPanel:new(0, 0, sw, sh)
    setmetatable(o, self)
    self.__index = self
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0.22 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    o.iconSize = SaveYourWorld.getIndicatorSize()

    local pctX, pctY = SaveYourWorld.getCustomPercent()
    o.iconX = math.floor((sw - o.iconSize) * (pctX / 100.0))
    o.iconY = math.floor((sh - o.iconSize) * (pctY / 100.0))
    o.dragging = false
    o.dragOffsetX = 0
    o.dragOffsetY = 0
    return o
end

function SaveYourWorld_DragOverlay:onResolutionChange(oldw, oldh, neww, newh)
    local prevW = math.max(1, (oldw or self:getWidth()) - self.iconSize)
    local prevH = math.max(1, (oldh or self:getHeight()) - self.iconSize)
    local ratioX = math.max(0.0, math.min(1.0, self.iconX / prevW))
    local ratioY = math.max(0.0, math.min(1.0, self.iconY / prevH))

    self:setWidth(neww)
    self:setHeight(newh)
    self.iconSize = SaveYourWorld.getIndicatorSize()
    self.iconX = math.floor(math.max(0, neww - self.iconSize) * ratioX + 0.5)
    self.iconY = math.floor(math.max(0, newh - self.iconSize) * ratioY + 0.5)
end

function SaveYourWorld_DragOverlay:isOverIcon(x, y)
    return x >= self.iconX and x <= (self.iconX + self.iconSize)
       and y >= self.iconY and y <= (self.iconY + self.iconSize)
end

function SaveYourWorld_DragOverlay:onMouseDown(x, y)
    self.dragging = true
    if self:isOverIcon(x, y) then
        self.dragOffsetX = x - self.iconX
        self.dragOffsetY = y - self.iconY
    else
        self.dragOffsetX = math.floor(self.iconSize / 2)
        self.dragOffsetY = math.floor(self.iconSize / 2)
        self:updateIconPos(x, y)
    end
    return true
end

function SaveYourWorld_DragOverlay:updateIconPos(mouseX, mouseY)
    local sw = self:getWidth()
    local sh = self:getHeight()
    self.iconX = math.max(0, math.min(sw - self.iconSize, mouseX - self.dragOffsetX))
    self.iconY = math.max(0, math.min(sh - self.iconSize, mouseY - self.dragOffsetY))
end

function SaveYourWorld_DragOverlay:onMouseMove(dx, dy)
    if self.dragging then
        self:updateIconPos(self:getMouseX(), self:getMouseY())
    end
end

function SaveYourWorld_DragOverlay:onMouseMoveOutside(dx, dy)
    if self.dragging then
        self:updateIconPos(self:getMouseX(), self:getMouseY())
    end
end

function SaveYourWorld_DragOverlay:onMouseUp(x, y)
    self.dragging = false
    return true
end

function SaveYourWorld_DragOverlay:onMouseUpOutside(x, y)
    self.dragging = false
    return true
end

function SaveYourWorld_DragOverlay:onRightMouseUp(x, y)
    self:commitAndClose()
    return true
end

function SaveYourWorld_DragOverlay:commitAndClose()
    local sw = math.max(1, self:getWidth() - self.iconSize)
    local sh = math.max(1, self:getHeight() - self.iconSize)
    local pctX = (self.iconX / sw) * 100.0
    local pctY = (self.iconY / sh) * 100.0

    SaveYourWorld.setCustomPercentAndSave(pctX, pctY)
    getSoundManager():playUISound("UIActivateMainMenuItem")

    self:setCapture(false)
    self:setVisible(false)
    self:removeFromUIManager()
    SaveYourWorld.dragOverlay = nil

    -- Show 1s complete icon at the new custom position to confirm!
    SaveYourWorld.showCompleteIndicator(SaveYourWorld.COMPLETE_MS)
end

function SaveYourWorld_DragOverlay:render()
    ISPanel.render(self)

    local hint = getText("UI_SaveYourWorld_DragHint")
    local font = UIFont.Medium
    local textW = getTextManager():MeasureStringX(font, hint)
    local textH = getTextManager():getFontHeight(font)
    local boxW = textW + 32
    local boxH = textH + 16
    local boxX = (self:getWidth() - boxW) / 2
    local boxY = 28

    self:drawRect(boxX, boxY, boxW, boxH, 0.85, 0.08, 0.08, 0.08)
    self:drawRectBorder(boxX, boxY, boxW, boxH, 0.9, 0.4, 0.9, 0.4)
    self:drawTextCentre(hint, self:getWidth() / 2, boxY + 8, 1.0, 1.0, 1.0, 1.0, font)

    -- Draw highlight frame and idle SD card sprite
    self:drawRect(self.iconX - 4, self.iconY - 4, self.iconSize + 8, self.iconSize + 8, 0.35, 0.1, 0.3, 0.1)
    self:drawRectBorder(self.iconX - 4, self.iconY - 4, self.iconSize + 8, self.iconSize + 8, 0.95, 0.35, 1.0, 0.35)

    local spr = getSprites()
    local useCustom = SaveYourWorld.getIndicatorIconMode and (SaveYourWorld.getIndicatorIconMode() == SaveYourWorld.ICON_CUSTOM)
    local cspr = useCustom and getCustomSprites() or nil
    local idleTex = (cspr and cspr.idle) or spr.idle
    if idleTex then
        self:drawTextureScaled(idleTex, self.iconX, self.iconY, self.iconSize, self.iconSize, 1.0, 1.0, 1.0, 1.0)
    end
end

local function onDragOverlayKeyPressed(key)
    if not SaveYourWorld.dragOverlay or not SaveYourWorld.dragOverlay:isVisible() then
        return
    end
    if key == Keyboard.KEY_RETURN or key == Keyboard.KEY_NUMPADENTER or key == Keyboard.KEY_ESCAPE then
        SaveYourWorld.dragOverlay:commitAndClose()
    end
end

Events.OnKeyPressed.Add(onDragOverlayKeyPressed)

function SaveYourWorld.openDragOverlay()
    -- Apply & close Options screen and Pause Menu if currently in-game so player sees live HUD
    if MainOptions and MainOptions.instance and MainOptions.instance:isVisible() then
        MainOptions.instance:apply(true)
    end
    if MainScreen and MainScreen.instance and MainScreen.instance.inGame and MainScreen.instance:isVisible() then
        ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU))
    end

    if SaveYourWorld.dragOverlay then
        SaveYourWorld.dragOverlay:removeFromUIManager()
        SaveYourWorld.dragOverlay = nil
    end

    local overlay = SaveYourWorld_DragOverlay:new()
    overlay:initialise()
    overlay:instantiate()
    overlay:addToUIManager()
    overlay:setAlwaysOnTop(true)
    overlay:bringToTop()
    overlay:setCapture(true)
    SaveYourWorld.dragOverlay = overlay
end
