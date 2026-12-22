--------------------------------------------------
-- WeintCodex :: Procs deiner Klasse am Charakter (Komfort, 1.1.28.0)
--------------------------------------------------
-- Wunsch: "Eine Anzeige fuer den Schattenblitz-Proc (den muss man skillen)
-- am Charakter waere nice. Allgemein Procs fuer alle Klassen waeren super."
--
-- WIE: ein Auren-Container des Spiels am Spieler, Filter "HELPFUL" plus
-- Zauberliste (includeSpellIDs) - derselbe Weg wie die HoT-Felder der
-- Gruppenrahmen (ui/auras.lua). Lua liest dabei KEINE Aura: das Spiel
-- vergleicht selbst und fuellt die Symbole, auch im Kampf, wo der Client
-- Addons die eigenen Auren nur verschluesselt nennt (gemessen 6.3.0.2,
-- 1.1.10.2). Darum keine Zeile "Proc fehlt" und kein Raten: liegt der Proc
-- nicht an, ist schlicht nichts zu sehen.
--
-- WELCHE: je Klasse die Procs, die deine NAECHSTE Faehigkeit guenstiger,
-- schneller oder staerker machen oder sie erst freischalten - also die, auf
-- die man reagiert. Keine Dauer-Buffs (Schlaghagel, Wutanfall, Anmut der
-- Natur in der Fassung von Forever: Tempo), keine Manaregeneration.
-- Zaubernummern der Auren aus wowsims/forever (MIT; sim/<klasse>/
-- spell_data_auto_gen.go, Namen und Wirkung aus assets/database/
-- tooltips.json, Stand 12/2026), also Nummern von Forever, nicht aus
-- Classic. Ob ein Talent gelernt ist, muss niemand pruefen: ohne Talent
-- kommt die Aura nie, und das Spiel zeigt nichts. Namen nennt der Client.
--------------------------------------------------

local K = WeintCodex.UIKit
local KEY = "comfort"

WeintCodex.UIProcAlert = {}
local PA = WeintCodex.UIProcAlert

PA.DEFAULTS = { classProcs = true, classProcSize = 44 }
PA.MAX = 4
PA.SPACING = 8

-- { Zaubernummer der Aura, was sie tut (fuer Maintainer) }
PA.CLASS_PROCS = {
    WARLOCK = {
        { 17941, "Shadow Trance (Talent Nightfall): naechster Schattenblitz ohne Zauberzeit" },
        { 440873, "Decimation: Seelenfeuer 40 % schneller, ohne Splitter" },
    },
    MAGE = {
        { 12536, "Clearcasting (Arcane Concentration): naechster Schadenszauber ohne Mana" },
        { 400589, "Missile Barrage: naechste Arkane Geschosse halb so lang, ohne Mana" },
        { 400625, "Heating Up: naechster Pyroschlag 25 % schneller, bis 3 Stapel" },
        { 400669, "Fingers of Frost: naechste 2 Zauber wie gegen ein eingefrorenes Ziel" },
    },
    DRUID = {
        { 16870, "Clearcasting (Omen of Clarity): naechster Zauber/Angriff ohne Kosten" },
        { 408255, "Eclipse: naechster Sternenfeuer 0,5 s schneller" },
    },
    SHAMAN = {
        { 16246, "Clearcasting (Elemental Focus): naechster Elementarzauber ohne Mana" },
        { 408505, "Maelstrom Weapon: naechster Blitzschlag schneller, billiger, staerker (Stapel)" },
    },
    WARRIOR = {
        { 1282733, "Overpower (Offensive State/Bloodthrill): Ueberwaeltigen bereit" },
        { 402975, "Victorious: Siegesrausch nach einem Kill" },
    },
    ROGUE = {
        { 14143, "Remorseless: naechster Finsterer Stoss/Meucheln/Hinterhalt +40 % kritisch" },
        { 1329326, "Ghostly Strike: naechster Hinterhalt/Erdrosseln ohne Verstohlenheit" },
    },
    HUNTER = {
        { 1310726, "Expose Prey: Mungobiss nach Ausweichen/Parieren/Blocken bereit" },
        { 415407, "Rapid Killing: naechster Schuss +20 % Schaden" },
    },
    PALADIN = {
        { 437063, "Infusion of Light: naechstes Heiliges Licht 1 s schneller" },
        { 1311701, "Echo of Fury: naechster Nahkampfangriff mit Siegel der Wut" },
    },
    PRIEST = {
        { 1284536, "Holy Purpose (Searing Light): naechste Heilige Nova ohne Mana" },
    },
}

local function PlayerClass()
    if not _G.UnitClass then return nil end
    local _, c = _G.UnitClass("player")
    c = K.Plain(c)
    return type(c) == "string" and c or nil
end
PA.PlayerClass = PlayerClass

-- Menge {[id] = true} je Klasse - dieselbe Tabelle fuer dieselbe Klasse
-- (der Baustein baut nur bei einer neuen Tabelle neu).
local sets = {}
function PA.Spells(class)
    class = class or PlayerClass()
    local list = class and PA.CLASS_PROCS[class]
    if not list then return nil end
    if not sets[class] then
        local s = {}
        for _, e in ipairs(list) do s[e[1]] = true end
        sets[class] = s
    end
    return sets[class]
end

function PA.On()
    return K.IsActive(KEY) and K.Get(KEY, "classProcs") and true or false
end

function PA.Size()
    local s = tonumber(K.Get(KEY, "classProcSize")) or PA.DEFAULTS.classProcSize
    return math.max(24, math.min(96, s))
end

function PA.Options()
    return { filter = "HELPFUL", max = PA.MAX, size = PA.Size(), spacing = PA.SPACING,
             anchor = "BOTTOMLEFT", growth = "RIGHT", growthV = "UP", perRow = PA.MAX,
             spells = PA.Spells(), timer = true, glow = true }
end

local host, obj

-- Vorschau im Gestaltungsmodus: die Symbole der eigenen Procs, vom Client.
local function Preview(on)
    local s = PA.Size()
    local list = PA.CLASS_PROCS[PlayerClass() or ""] or {}
    for i = 1, PA.MAX do
        local t = host.preview[i]
        if not t then
            t = host:CreateTexture(nil, "ARTWORK")
            if t.SetTexCoord then t:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
            host.preview[i] = t
        end
        local e = list[i]
        if on and e then
            local icon = _G.C_Spell and _G.C_Spell.GetSpellTexture and K.Plain(_G.C_Spell.GetSpellTexture(e[1]))
            t:SetTexture(icon or 136116)
            t:SetSize(s, s)
            t:ClearAllPoints()
            t:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", (i - 1) * (s + PA.SPACING), 0)
            t:Show()
        else
            t:Hide()
        end
    end
end

function PA.Build()
    if host then return host end
    host = CreateFrame("Frame", "WeintCodexClassProcs", _G.UIParent)
    host:SetFrameStrata("MEDIUM")
    local s = PA.Size()
    host:SetSize(PA.MAX * (s + PA.SPACING), s)
    host.preview = {}
    host._unlock = false
    host.WCShowForUnlock = function(self, on)
        self._unlock = on and true or false
        PA.Update()
    end
    K.RegisterMover(host, "procs_class", "Procs deiner Klasse", K.Layout("procs_class"))
    PA.host = host
    return host
end

-- Anlegen, Groesse, Sichtbarkeit. Container werden nie im Kampf gebaut.
function PA.Update()
    if K.InCombat() then
        K.AfterCombat(PA.Update)
        return
    end
    local set = PA.Spells()
    local want = PA.On() and set ~= nil
    if not want and not (host and host._unlock) then
        if obj then obj:SetShown(false) end
        if host then
            Preview(false)
            host:Hide()
            K.SetMoverEnabled("procs_class", false)
        end
        return
    end
    PA.Build()
    K.SetMoverEnabled("procs_class", want)
    local s = PA.Size()
    host:SetSize(PA.MAX * (s + PA.SPACING), s)
    host:Show()
    Preview(host._unlock and true or false)
    if not set then return end
    local A = WeintCodex.UIAuras
    if not A then return end
    if not obj then
        obj = A.Create(host, PA.Options())
        obj:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, 0)
        obj:SetUnit("player")
        PA.obj = obj
    else
        obj:ApplyLayout(PA.Options())
    end
    obj:SetShown(not host._unlock)
end

-- Fuer /wcui pruefen und den Prueflauf.
function PA.DiagLine()
    local class = PlayerClass()
    local list = PA.CLASS_PROCS[class or ""] or {}
    local ids = {}
    for i, e in ipairs(list) do ids[i] = tostring(e[1]) end
    local A = WeintCodex.UIAuras
    return string.format("Procs am Charakter: an %s, Klasse %s, Auren %s, Weg %s",
        tostring(PA.On()), tostring(class), #ids > 0 and table.concat(ids, "/") or "keine",
        obj and (obj.engine and "Container des Spiels" or "selbst lesen (im Kampf leer)") or "nicht gebaut")
end

local ev = CreateFrame("Frame")
pcall(ev.RegisterEvent, ev, "PLAYER_LOGIN")
pcall(ev.RegisterEvent, ev, "PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", WeintCodex.Measured("Procs am Charakter", function() PA.Update() end))
PA.ev = ev

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(PA.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
end
