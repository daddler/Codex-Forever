--------------------------------------------------
-- WeintCodex :: Erinnerungen - passende Faehrte zum Gegner (1.1.49.0)
--------------------------------------------------
-- Wunsch eines Jaegers: das Talent "Verbessertes Faehrtenlesen" erhoeht den
-- Schaden gegen die Kreaturenart, deren Faehrte gerade laeuft - im Dungeon
-- wechselt er sie je nach Gegner. Ist ein Gegner im Ziel, dessen Art eine
-- ANDERE Faehrte verlangt, nennt die Erinnerung sie; ein Klick stellt sie um.
--
-- Nur, wenn alles sicher ist: Jaeger, Talent gesetzt (C_Traits), Dungeon oder
-- Schlachtzug, Art des Gegners offen lesbar, Faehrte gelernt und gerade aus.
-- Schweigt der Client oder nennt er die Art nur verschluesselt, bleibt die
-- Erinnerung aus. Im Kampf nur mit dem Schalter "Auch im Kampf": ein Wechsel
-- kostet dort die globale Abklingzeit.
--
-- Art -> Zauber aus den Daten des Clients (SpellEffect, Aura 44 "Kreaturen
-- aufspueren", Art im ersten Zusatzwert; Build 1.60.1.71619). "Verborgenes
-- aufspueren" gehoert zu keiner Art, Tier/Mechanisch/Totem haben keine.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UITrackFit = {}

local TF = WeintCodex.UITrackFit
local K = WeintCodex.UIKit
local R = WeintCodex.UIReminders
local GT = WeintCodex.UIGatherTrack
local KEY = "reminders"

TF.TALENT = 24293
TF.BY_KIND = {
    [1] = 1494,    -- Wildtier
    [2] = 19879,   -- Drachkin
    [3] = 19878,   -- Daemon
    [4] = 19880,   -- Elementar
    [5] = 19882,   -- Riese
    [6] = 19884,   -- Untoter
    [7] = 19883,   -- Humanoid
}
local KIND_ID = { Beast = 1, Dragonkin = 2, Demon = 3, Elemental = 4, Giant = 5, Undead = 6, Humanoid = 7 }
TF.TALENT_EVERY = 10

-- Gemessen fuer /wcui prüfen: verraet Forever die Art im Kampf?
local stats = { open = 0, secret = 0, fightOpen = 0, fightSecret = 0, hints = 0 }
TF.stats = stats

local function Now()
    local t = _G.GetTime and K.Plain(_G.GetTime())
    return type(t) == "number" and t or 0
end

function TF.IsHunter()
    return _G.UnitClass and K.Plain((select(2, _G.UnitClass("player")))) == "HUNTER" or false
end

-- true/false, nil = der Client antwortet nicht. Hoechstens alle
-- TF.TALENT_EVERY s gelesen; ein Talentwechsel liest neu.
local talentAt, talent
local function IsTalent(id) return id == TF.TALENT end
function TF.HasTalent()
    local now = Now()
    if talentAt and now - talentAt < TF.TALENT_EVERY then return talent end
    talentAt = now
    local ok, v = pcall(R.HasTrait, IsTalent)
    talent = nil
    if ok then talent = v end
    return talent
end
function TF.Forget() talentAt, talent = nil, nil end

-- Kreaturenart des Ziels als Nummer, nil = unbekannt oder verschluesselt.
function TF.TargetKind()
    local ok, name, id = pcall(_G.UnitCreatureType, "target")
    if not ok then return nil end
    local fighting = K.InCombat()
    local hiddenValue = K.IsSecret(name) or K.IsSecret(id)
    name, id = K.Plain(name), K.Plain(id)
    local kind
    if type(id) == "number" and id > 0 then kind = id
    elseif type(name) == "string" then
        local AB = WeintCodex.UIActionBars
        kind = AB and AB.CREATURE and KIND_ID[AB.CREATURE[name] or ""] or nil
    end
    if kind then
        stats.open = stats.open + 1
        if fighting then stats.fightOpen = stats.fightOpen + 1 end
    elseif hiddenValue then
        stats.secret = stats.secret + 1
        if fighting then stats.fightSecret = stats.fightSecret + 1 end
    end
    return kind
end

function TF.InDungeon()
    if not _G.IsInInstance then return false end
    local _, kind = _G.IsInInstance()
    kind = K.Plain(kind)
    return kind == "party" or kind == "raid"
end

-- Die Erinnerung, oder nil.
function TF.Hit()
    if not (K.Get(KEY, "trackFit") and K.Get(KEY, "showReminders")) then return nil end
    if not (TF.IsHunter() and TF.InDungeon()) then return nil end
    if _G.UnitIsDeadOrGhost and K.Bool(_G.UnitIsDeadOrGhost("player"), false) then return nil end
    if not R.HostileTarget() then return nil end
    local spell = TF.BY_KIND[TF.TargetKind() or 0]
    if not spell or (R.Fighting() and not K.Get(KEY, "remindInCombat")) then return nil end
    if TF.HasTalent() ~= true then return nil end
    -- false = gelernt und aus; true = laeuft schon; nil = nicht gelernt.
    if GT.SpellOn(spell) ~= false then return nil end
    local name = GT.SpellName(spell)
    if not name then return nil end
    stats.hints = stats.hints + 1
    local cs, icon = _G.C_Spell, nil
    if cs and cs.GetSpellTexture then
        local ok, t = pcall(cs.GetSpellTexture, spell)
        if ok and not K.IsSecret(t) then icon = t end
    end
    return { text = "Passende Fährte: " .. name, icon = icon, pick = { spell = spell, name = name } }
end

function TF.StatusLines()
    local t = TF.HasTalent()
    return {
        "Talent Verbessertes Fährtenlesen: " .. (t and "gesetzt" or t == false and "nicht gesetzt" or "nicht abfragbar"),
        string.format("Art des Gegners gelesen %d× (im Kampf %d×) · verschlüsselt %d× (im Kampf %d×) · erinnert %d×",
            stats.open, stats.fightOpen, stats.secret, stats.fightSecret, stats.hints),
    }
end

local mod = K.Module(KEY)
if mod and mod.defaults.trackFit == nil then mod.defaults.trackFit = true end

-- Der Wechsel der Faehrte soll die Zeile sofort wegnehmen.
local ev = CreateFrame("Frame")
for _, e in ipairs({ "MINIMAP_UPDATE_TRACKING", "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", WeintCodex.Measured("Erinnerungen: Fährte", function(_, event)
    if not TF.IsHunter() then return end
    if event ~= "MINIMAP_UPDATE_TRACKING" then TF.Forget() end
    if K.IsActive(KEY) then R.Schedule(true, false, false) end
end))

-- /wcui speicher: interne Tabellen dieser Datei.
WeintCodex.Hold("ui/trackfit.lua", function() return { stats = stats } end)
