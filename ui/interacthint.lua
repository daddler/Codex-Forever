--------------------------------------------------
-- WeintCodex :: Mahnung „Interaktionstaste ohne Taste“ ausblenden
--------------------------------------------------
-- 1.1.13.0 (Meldung des Inhabers, Bild: „Die Interaktionstaste erlaubt
-- Interaktion mit NSCs und Objekten per Tastendruck – Weist der
-- Interaktionstaste in den Tastaturbelegungsoptionen eine Tastenbelegung
-- zu“ – „Fix das, dass das nicht mehr auftaucht. Das nervt“).
--
-- URSACHE liegt bei uns: das Glitzern an Kraeutern und Erzen
-- (ui/sparkles.lua) und das Angeln (ui/fishing.lua) schalten die weiche
-- Interaktion des Spiels ueber SoftTargetInteract ein. Ueber die Optionen
-- erlaubt das Spiel das nur mit belegter Taste (ENABLE_INTERACT_KEY_ERROR);
-- ueber die Spieleinstellung direkt gesetzt, mahnt es danach bei jedem
-- Objekt in der Naehe, die Taste zu belegen. Eine Taste belegen wir nicht -
-- die Tastenbelegung gehoert dem Spieler.
--
-- WAS: genau DIESER Hinweis (Text INTERACT_KEY_TUTORIAL_NO_INTERACT_KEY_
-- ASSIGNED des Spiels, in jeder Sprache derselbe Schluessel) wird sofort
-- wieder geschlossen - als Hinweis am Rand (HelpTip) und als Zeiger der
-- Einfuehrung (NPE_TutorialPointerFrame), je nachdem, was der Client nimmt.
-- Jeder andere Hinweis des Spiels bleibt, auch die Einfuehrung zur
-- Interaktionstaste MIT belegter Taste. Nur angehaengt (hooksecurefunc),
-- nie ersetzt. Ohne Schalter: der Hinweis entsteht nur durch Addons.
--------------------------------------------------

local K = WeintCodex.UIKit

WeintCodex.UIInteractHint = {}
local IH = WeintCodex.UIInteractHint

IH.KEY = "INTERACT_KEY_TUTORIAL_NO_INTERACT_KEY_ASSIGNED"
IH.DEPTH = 4
IH.stats = { hidden = 0, helptip = false, pointer = false }

local function Plain(v) return K and K.Plain and K.Plain(v) or v end

-- Der Text des Spiels, oder nil (Client ohne diesen Hinweis).
function IH.Text()
    local t = _G[IH.KEY]
    if type(t) == "string" and t ~= "" then return t end
    return nil
end

function IH.Matches(text)
    local t = IH.Text()
    text = Plain(text)
    return t ~= nil and type(text) == "string" and text == t
end

-- Traegt ein Rahmen (oder ein Kind bis IH.DEPTH) den Text? Nur beim
-- seltenen Anlass gerufen, nie je Bild.
local function Carries(frame, depth)
    if type(frame) ~= "table" then return false end
    if frame.GetRegions then
        for _, r in ipairs({ frame:GetRegions() }) do
            if type(r) == "table" and r.GetText and r.GetObjectType and r:GetObjectType() == "FontString"
                and IH.Matches(r:GetText()) then
                return true
            end
        end
    end
    if depth > 0 and frame.GetChildren then
        for _, c in ipairs({ frame:GetChildren() }) do
            if Carries(c, depth - 1) then return true end
        end
    end
    return false
end
IH.Carries = Carries

local function Count()
    IH.stats.hidden = IH.stats.hidden + 1
end

-- Zeiger der Einfuehrung: das Spiel gibt die Nummer nur als Rueckgabe -
-- daher den gezeigten Rahmen mit dem Text suchen und schliessen.
function IH.HidePointer(owner)
    local found = false
    if type(owner) == "table" and owner.GetChildren then
        for _, c in ipairs({ owner:GetChildren() }) do
            if c.IsShown and c:IsShown() and Carries(c, IH.DEPTH) then
                c:Hide()
                found = true
            end
        end
    end
    -- Ohne Elternrahmen: die Zeiger liegen in einem Vorrat (FramePool).
    if not found and type(owner) == "table" then
        for _, pool in pairs(owner) do
            if type(pool) == "table" and type(pool.EnumerateActive) == "function" then
                for f in pool:EnumerateActive() do
                    if type(f) == "table" and f.IsShown and f:IsShown() and Carries(f, IH.DEPTH) then
                        f:Hide()
                        found = true
                    end
                end
            end
        end
    end
    if found then Count() end
    return found
end

function IH.Hook()
    local hook = _G.hooksecurefunc
    if type(hook) ~= "function" then return end
    local HT = _G.HelpTip
    if not IH.stats.helptip and type(HT) == "table" and type(HT.Show) == "function" then
        hook(HT, "Show", function(self, parent, info)
            if type(info) == "table" and IH.Matches(info.text) then
                if type(HT.Hide) == "function" then pcall(HT.Hide, HT, parent, info.text) end
                Count()
            end
        end)
        IH.stats.helptip = true
    end
    local NP = _G.NPE_TutorialPointerFrame
    if not IH.stats.pointer and type(NP) == "table" and type(NP.Show) == "function" then
        hook(NP, "Show", function(self, content)
            if IH.Matches(content) then pcall(IH.HidePointer, self) end
        end)
        IH.stats.pointer = true
    end
end

function IH.StatusLine()
    local s = IH.stats
    if not IH.Text() then return "Mahnung Interaktionstaste: gibt es in diesem Client nicht" end
    return string.format("Mahnung Interaktionstaste ohne Taste: %d× ausgeblendet · Hinweis %s · Zeiger %s",
        s.hidden, s.helptip and "abgefangen" or "nicht da", s.pointer and "abgefangen" or "nicht da")
end

IH.Hook()

-- Die Einfuehrung des Spiels kann spaeter geladen werden.
local ev = CreateFrame("Frame")
IH.ev = ev
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN" }) do pcall(ev.RegisterEvent, ev, e) end
ev:SetScript("OnEvent", WeintCodex.Measured("Mahnung Interaktionstaste", function()
    IH.Hook()
    if IH.stats.helptip and IH.stats.pointer then ev:UnregisterAllEvents() end
end))
