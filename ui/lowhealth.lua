--------------------------------------------------
-- WeintCodex :: Komfort - Seite "Wenig Leben" (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): Faellt dein Leben unter eine Grenze, erscheint gross
-- das Symbol dessen, was dich rettet - Gesundheitsstein, sonst Heiltrank -
-- mit Anzahl und Abklingzeit. Verhalten wie in anderen Addons, eigener Code.
--
-- Das Leben kann im Kampf geheim sein (12.x). WeintCodex vergleicht deshalb
-- nichts: der Client rechnet den Anteil ueber eine Stufenkurve in eine
-- Deckkraft um (UnitHealthPercent mit Kurve) und SetAlpha nimmt sie ungelesen.
-- Kennt der Client das nicht, geht es nur mit offenen Werten - sonst bleibt
-- das Symbol aus. Darum auch kein Ton: ob es zu sehen ist, weiss WeintCodex
-- nicht.
-- Kein Knopf: ein unsichtbarer Knopf in der Bildmitte finge Klicks ab. Zum
-- Druecken gibt es das Makro "WC Heilung" (ui/smartitems.lua).
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UILowHealth = {}

local LH = WeintCodex.UILowHealth
local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors
local KEY = "comfort"

LH.DEFAULTS = { lowHealth = false, lowHealthAt = 35, lowHealthSize = 56, lowHealthItem = "both" }
local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, k) and true or false end

function LH.PickItem()
    local SI = WeintCodex.UISmartItems
    if not SI then return nil end
    local mode = K.Get(KEY, "lowHealthItem")
    if mode == "stone" then return SI.First(SI.STONES) end
    if mode == "potion" then return SI.First(SI.HEAL) end
    return SI.First(SI.STONES) or SI.First(SI.HEAL)
end

-- Unter der Grenze 1, darueber 0.
local curve, curveAt
function LH.Curve()
    local at = (tonumber(K.Get(KEY, "lowHealthAt")) or 35) / 100
    if curve and curveAt == at then return curve end
    local cu, E = _G.C_CurveUtil, _G.Enum
    if not (cu and cu.CreateCurve and E and E.LuaCurveType) then return nil end
    local ok, c = pcall(function()
        local c = cu.CreateCurve()
        c:SetType(E.LuaCurveType.Step)
        c:AddPoint(0, 1)
        c:AddPoint(at, 0)
        c:AddPoint(1, 0)
        return c
    end)
    if not ok then return nil end
    curve, curveAt = c, at
    return c
end

local f
local function Dead()
    local fn = _G.UnitIsDeadOrGhost
    if not fn then return false end
    local ok, v = pcall(fn, "player")
    return ok and K.Bool(v, false) or false
end
function LH.Update()
    if not f then return end
    if f._unlock then f:SetAlpha(1) return end
    if not Opt("lowHealth") or Dead() then f:SetAlpha(0) return end
    local cv = _G.UnitHealthPercent and LH.Curve()
    if cv then
        local ok = pcall(function() f:SetAlpha(_G.UnitHealthPercent("player", true, cv)) end)
        if ok then return end
    end
    local cur, max = K.Plain(_G.UnitHealth and _G.UnitHealth("player")), K.Plain(_G.UnitHealthMax and _G.UnitHealthMax("player"))
    local low = type(cur) == "number" and type(max) == "number" and max > 0
        and cur / max < (tonumber(K.Get(KEY, "lowHealthAt")) or 35) / 100
    f:SetAlpha(low and 1 or 0)
end

function LH.UpdateItem()
    if not f then return end
    local id = LH.PickItem()
    f.itemID = id
    local icon = id and _G.C_Item and _G.C_Item.GetItemIconByID and K.Plain(_G.C_Item.GetItemIconByID(id)) or nil
    f.icon:SetTexture(icon or 134400)
    f.icon:SetDesaturated(id == nil)
    local n = id and WeintCodex.UISmartItems.Count(id) or 0
    f.count:SetText(n > 1 and tostring(n) or "")
    f.text:SetText(id and "Wenig Leben" or "Wenig Leben – nichts zum Heilen dabei")
    local cc = _G.C_Container
    if id and cc and cc.GetItemCooldown then
        pcall(function()
            local st, du = cc.GetItemCooldown(id)
            f.cd:SetCooldown(st, du)
        end)
    end
end

function LH.Build()
    if f then return f end
    f = CreateFrame("Frame", "WeintCodexLowHealth", UIParent)
    f:SetFrameStrata("HIGH")
    f:EnableMouse(false)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetAllPoints(f)
    f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local w = C.danger or C.warning or C.accent
    K.Border(f, 2, w[1], w[2], w[3], 1, "OVERLAY")
    f.cd = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
    f.cd:SetAllPoints(f)
    local top = CreateFrame("Frame", nil, f)
    top:SetAllPoints(f)
    top:SetFrameLevel((f.cd:GetFrameLevel() or 1) + 2)
    f.count = K.NewText(top, 14)
    f.count:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -2, 2)
    f.count:SetShadowOffset(1, -1)
    f.text = K.NewText(top, 14)
    f.text:SetPoint("TOP", f, "BOTTOM", 0, -4)
    f.text:SetTextColor(w[1], w[2], w[3])
    f.text:SetShadowOffset(1, -1)
    f:SetAlpha(0)
    f.WCShowForUnlock = function(self, on) self._unlock = on and true or nil LH.UpdateItem() LH.Update() end
    K.RegisterMover(f, "lowhealth", "Wenig Leben", K.Layout("lowhealth"))
    LH.frame = f
    return f
end

local EVENTS = { "UNIT_HEALTH", "UNIT_MAXHEALTH", "BAG_UPDATE_DELAYED", "BAG_UPDATE_COOLDOWN", "PLAYER_DEAD", "PLAYER_ALIVE",
                 "PLAYER_UNGHOST", "PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP" }
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", K.Measured("Wenig Leben", function(_, event, unit)
    if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
        if unit == "player" then LH.Update() end
        return
    end
    if event ~= "PLAYER_DEAD" then LH.UpdateItem() end
    LH.Update()
end))
function LH.Apply()
    local on = Opt("lowHealth")
    if not on and not f then return end
    LH.Build()
    local s = tonumber(K.Get(KEY, "lowHealthSize")) or 56
    f:SetSize(s, s)
    if K.SetMoverEnabled then K.SetMoverEnabled("lowhealth", on) end
    for _, e in ipairs(EVENTS) do pcall(on and ev.RegisterEvent or ev.UnregisterEvent, ev, e) end
    if on then LH.UpdateItem() end
    LH.Update()
end

local function off() return not K.Get(KEY, "lowHealth") end
local function Build(B)
    B:Section("Warnung bei wenig Leben", "Zeigt groß, womit du dich heilen kannst. Verschieben über „Rahmen verschieben“.")
    B:Row({ type = "toggle", label = "Bei wenig Leben warnen", key = "lowHealth", feature = true },
          { type = "dropdown", label = "Zeigen", key = "lowHealthItem", disabled = off, items = {
              { value = "both", text = "Gesundheitsstein, sonst Heiltrank" },
              { value = "stone", text = "Nur den Gesundheitsstein" },
              { value = "potion", text = "Nur den Heiltrank" } } })
    B:Row({ type = "slider", label = "Ab", key = "lowHealthAt", min = 10, max = 80, step = 5, disabled = off,
            format = function(v) return v .. " %" end },
          { type = "slider", label = "Größe", key = "lowHealthSize", min = 30, max = 120, step = 2, disabled = off })
    B:Note("Das Symbol ist nur eine Anzeige. Zum Benutzen passt das Makro „WC Heilung“ unter „Automatische Makros“ – es nimmt denselben Gegenstand.")
end
LH.BuildPage = Build

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(LH.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    mod.pages[#mod.pages + 1] = { key = "wenigleben", label = "Wenig Leben", build = Build }
end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or LH.DEFAULTS[sub] ~= nil))) then LH.Apply() end
end)
