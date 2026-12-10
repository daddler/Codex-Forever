--------------------------------------------------
-- WeintCodex :: Meldungen des Spiels verschieben
--------------------------------------------------
-- 1.1.1.0 (Spieler: "Kann man das [Ihr habt erhalten: …] verschieben?").
-- Beute-, Erfolgs- und Berufsmeldungen haengen im Spiel an AlertFrame;
-- der Bearbeitungsmodus des Spiels bietet ihn nicht an. /wcui meldungen
-- zeigt einen ziehbaren Platzhalter, Rechtsklick setzt zurueck. Gespeichert
-- in SavedData.alertPos; nie im Kampf. Nichts wird gesendet.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIAlertMove = {}

local AM = WeintCodex.UIAlertMove
local K = WeintCodex.UIKit
local C = WeintCodex.Colors

local function SD()
    local sd = WeintCodex.SavedData
    return type(sd) == "table" and sd or nil
end

local applying = false
function AM.Apply()
    local af = _G.AlertFrame
    local sd = SD()
    local p = sd and sd.alertPos
    if not (af and type(p) == "table" and type(p.x) == "number" and type(p.y) == "number") then return false end
    if K.InCombat() or applying then return false end
    applying = true
    af:ClearAllPoints()
    af:SetPoint("BOTTOM", _G.UIParent, "BOTTOM", p.x, p.y)
    applying = false
    return true
end

local holder
local function Holder()
    if holder then return holder end
    local f = CreateFrame("Frame", "WeintCodexAlertHolder", _G.UIParent, "BackdropTemplate")
    f:SetSize(280, 60)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    if f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        f:SetBackdropColor(unpack(C.cardTop))
        f:SetBackdropBorderColor(unpack(C.accent))
    end
    local t = K.NewText(f, 12)
    t:SetPoint("CENTER")
    t:SetWidth(260)
    t:SetText("Meldungen (Beute, Erfolge)\nZiehen · Rechtsklick: zurück\n/wcui meldungen blendet aus")
    f:SetScript("OnDragStart", function(self) if not K.InCombat() then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local sd = SD()
        if not sd then return end
        local x, y = self:GetCenter()
        local ux = _G.UIParent:GetWidth() / 2
        sd.alertPos = { x = math.floor(x - ux + 0.5), y = math.floor(self:GetBottom() + 0.5) }
        AM.Apply()
    end)
    f:SetScript("OnMouseUp", function(self, button)
        if button ~= "RightButton" then return end
        local sd = SD()
        if sd then sd.alertPos = nil end
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Meldungen wieder am Platz des Spiels – nach /reload.")
        self:Hide()
    end)
    f:Hide()
    holder = f
    return f
end

function AM.Toggle()
    if K.InCombat() then return false end
    local f = Holder()
    if f:IsShown() then f:Hide() return false end
    f:ClearAllPoints()
    local sd = SD()
    local p = sd and sd.alertPos
    if type(p) == "table" and type(p.x) == "number" then
        f:SetPoint("BOTTOM", _G.UIParent, "BOTTOM", p.x, p.y)
    elseif _G.AlertFrame and _G.AlertFrame:GetBottom() then
        f:SetPoint("BOTTOM", _G.UIParent, "BOTTOM", 0, _G.AlertFrame:GetBottom())
    else
        f:SetPoint("CENTER")
    end
    f:Show()
    return true
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function()
    local ok, err = pcall(AM.Apply)
    if not ok and K.Report then K.Report("alertmove", err) end
    local af = _G.AlertFrame
    if af and not AM.hooked and _G.hooksecurefunc and af.UpdateAnchors then
        AM.hooked = true
        _G.hooksecurefunc(af, "UpdateAnchors", function() pcall(AM.Apply) end)
    end
end)
