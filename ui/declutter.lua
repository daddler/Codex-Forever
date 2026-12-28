--------------------------------------------------
-- WeintCodex :: Komfort - Seite "Aufräumen" (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12). Was das Spiel ungefragt auf den Bildschirm legt
-- oder abspielt, je Schalter weg. Alles ab Werk aus; ausschalten stellt den
-- Zustand von vorher her:
--   * Einblendungen (Gebietsname, Banner, Belohnungsfenster) werden beim
--     Erscheinen ausgeblendet - die Rahmen des Spiels bleiben unberuehrt;
--   * Spieleinstellungen laufen ueber PF.SetCVar (alter Wert gemerkt);
--   * Klaenge ueber MuteSoundFile/UnmuteSoundFile, je Dateinummer.
-- Dateinummern der Klaenge: Tatsachen aus dem Client, von Spielern gesammelt.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIDeclutter = {}

local DC = WeintCodex.UIDeclutter
local K  = WeintCodex.UIKit
local KEY = "comfort"

DC.DEFAULTS = {
    hideZoneText = false, hideToasts = false, hideAlerts = false,
    hideTutorials = false, hideShotText = false, hideDrunk = false,
    clipCombat = false,
    muteBell = false, muteFizzle = false, muteStrider = false, muteWolf = false, muteChicken = false,
}
local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, k) and true or false end
DC.Opt = Opt

--------------------------------------------------
-- Einblendungen
--------------------------------------------------
local hooked = {}
function DC.HookFrames()
    for _, n in ipairs({ "ZoneTextFrame", "SubZoneTextFrame" }) do
        local f = _G[n]
        if type(f) == "table" and f.HookScript and not hooked[n] then
            hooked[n] = true
            f:HookScript("OnShow", function(self) if Opt("hideZoneText") then self:Hide() end end)
        end
    end
    local al = _G.AlertFrame
    if type(al) == "table" and type(al.AddAlertFrame) == "function" and _G.hooksecurefunc and not hooked.alert then
        hooked.alert = true
        _G.hooksecurefunc(al, "AddAlertFrame", function(_, frame)
            if Opt("hideAlerts") and type(frame) == "table" and frame.Hide then frame:Hide() end
        end)
    end
    local et = _G.EventToastManagerFrame
    if type(et) == "table" and type(et.DisplayToast) == "function" and _G.hooksecurefunc and not hooked.toast then
        hooked.toast = true
        _G.hooksecurefunc(et, "DisplayToast", function(self)
            if not Opt("hideToasts") then return end
            _G.C_Timer.After(0.05, function()
                -- Manche Banner haben eine eigene Schaltflaeche zum Schliessen:
                -- die will gelesen werden.
                local hb = self.HideButton
                if self:IsShown() and not (hb and hb:IsShown()) and self.CloseActiveToasts then
                    pcall(self.CloseActiveToasts, self)
                end
            end)
        end)
    end
end
local shotOff = false
function DC.ApplyShot()
    local f, want = _G.ActionStatus, Opt("hideShotText")
    if type(f) ~= "table" or want == shotOff then return end
    shotOff = want
    for _, e in ipairs({ "SCREENSHOT_SUCCEEDED", "SCREENSHOT_FAILED" }) do
        pcall(want and f.UnregisterEvent or f.RegisterEvent, f, e)
    end
end

--------------------------------------------------
-- Spieleinstellungen
--------------------------------------------------
DC.CVARS = {
    hideTutorials = { showTutorials = "0", hideHelptips = "1" },
    hideDrunk     = { ffxGlow = "0" },
}
function DC.ApplyCVars()
    local PF = WeintCodex.UIProfile
    if not (PF and PF.SetCVar and PF.ReleaseOwner and PF.GetCVar) then return end
    for key, set in pairs(DC.CVARS) do
        if Opt(key) then
            for name, v in pairs(set) do
                if PF.GetCVar(name) ~= nil then PF.SetCVar(name, v, "declutter_" .. key) end
            end
        else
            PF.ReleaseOwner("declutter_" .. key)
        end
    end
end
-- Mauszeiger im Kampf im Fenster halten (mehrere Bildschirme): die
-- Spieleinstellung ClipCursor, nur waehrend des Kampfes.
function DC.Clip(on)
    local PF = WeintCodex.UIProfile
    if not (PF and PF.SetCVar and PF.GetCVar) then return end
    if on and Opt("clipCombat") and PF.GetCVar("ClipCursor") ~= nil then
        PF.SetCVar("ClipCursor", "1", "declutter_clip")
    else
        PF.ReleaseOwner("declutter_clip")
    end
end

--------------------------------------------------
-- Klaenge
--------------------------------------------------
DC.SOUNDS = {
    muteBell    = { 567482, 567499 },
    muteFizzle  = { 569772, 569773, 569774, 569775, 569776 },
    muteStrider = { 555123, 555124, 555125, 555126, 555127, 555128, 555129, 555130, 555131, 555132, 555133,
                    550498, 550501, 550504, 550507, 550511, 550514 },
    muteWolf    = { 569026, 564211, 564217 },
    muteChicken = { 539805, 539884, 540270, 540272, 540538, 540738, 540867, 540948, 541159, 541229, 542517, 542609,
                    542805, 542903, 543086, 543087, 8036411, 8036413, 8036415, 8062211, 8062213, 8062215 },
}
local muted = {}
function DC.ApplySounds()
    if not (_G.MuteSoundFile and _G.UnmuteSoundFile) then return end
    for key, files in pairs(DC.SOUNDS) do
        local want = Opt(key)
        if want ~= (muted[key] or false) then
            for _, id in ipairs(files) do pcall(want and _G.MuteSoundFile or _G.UnmuteSoundFile, id) end
            muted[key] = want or nil
        end
    end
end

-- Fragt ui/profile.lua (PF.OwnerWants): braucht der Schalter seine
-- Spieleinstellung noch? Die Mausklammer nie ueber ein Laden hinweg.
function DC.OwnerWants(owner)
    local key = tostring(owner):match("^declutter_(.+)$")
    return DC.CVARS[key or ""] ~= nil and Opt(key)
end

function DC.Apply()
    DC.HookFrames()
    DC.ApplyShot()
    DC.ApplyCVars()
    DC.ApplySounds()
    if not Opt("clipCombat") then DC.Clip(false) end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_REGEN_DISABLED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(_, event)
    if not Opt("clipCombat") then return end
    DC.Clip(event == "PLAYER_REGEN_DISABLED")
end)

--------------------------------------------------
-- Seite
--------------------------------------------------
local function Build(B)
    B:Section("Vom Bildschirm", "Was das Spiel von selbst einblendet. Ausschalten bringt es zurück.")
    B:Row({ type = "toggle", label = "Gebietsnamen beim Reisen ausblenden", key = "hideZoneText", feature = true },
          { type = "toggle", label = "Banner ausblenden", key = "hideToasts", feature = true,
            description = "Stufenaufstieg, neue Gebiete und Ereignisse." })
    B:Row({ type = "toggle", label = "Meldefenster unten ausblenden", key = "hideAlerts", feature = true,
            description = "Erfolge, gewonnene Beute und Ähnliches." },
          { type = "toggle", label = "Einführungen und Hilfetipps aus", key = "hideTutorials", feature = true })
    B:Row({ type = "toggle", label = "„Bildschirmfoto gespeichert“ ausblenden", key = "hideShotText", feature = true },
          { type = "toggle", label = "Kein Verschwimmen beim Trinken", key = "hideDrunk", feature = true,
            description = "Schaltet dafür auch das Leuchten des ganzen Bildes ab." })
    B:Row({ type = "toggle", label = "Maus im Kampf im Fenster halten", key = "clipCombat", feature = true,
            description = "Hilft bei mehreren Bildschirmen: Der Zeiger verlässt das Spiel erst nach dem Kampf wieder." },
          { type = "empty" })
    B:Section("Klänge stumm schalten")
    B:Row({ type = "toggle", label = "Glocke im Auktionshaus", key = "muteBell", feature = true },
          { type = "toggle", label = "Zischen abgebrochener Zauber", key = "muteFizzle", feature = true })
    B:Row({ type = "toggle", label = "Roboschreiter", key = "muteStrider", feature = true },
          { type = "toggle", label = "Heulen des Geisterwolfs", key = "muteWolf", feature = true })
    B:Row({ type = "toggle", label = "Rufe bei /huhn", key = "muteChicken", feature = true },
          { type = "empty" })
end
DC.BuildPage = Build

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(DC.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    mod.pages[#mod.pages + 1] = { key = "aufraeumen", label = "Aufräumen", build = Build }
end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or DC.DEFAULTS[sub] ~= nil))) then DC.Apply() end
end)
