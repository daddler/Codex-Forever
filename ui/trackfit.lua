--------------------------------------------------
-- WeintCodex :: Erinnerungen - passende Faehrte zum Gegner (1.1.49.0)
--------------------------------------------------
-- Wunsch eines Jaegers: das Talent "Verbessertes Faehrtenlesen" erhoeht den
-- Schaden gegen die Kreaturenart, deren Faehrte gerade laeuft - im Dungeon
-- wechselt er sie je nach Gegner. Ist ein Gegner im Ziel, dessen Art eine
-- ANDERE Faehrte verlangt, nennt die Erinnerung sie; ein Klick stellt sie um.
--
-- Nur, wenn alles sicher ist: Jaeger, Talent gesetzt (C_Traits), Dungeon oder
-- Schlachtzug, Faehrte gelernt und gerade aus.
--
-- 1.1.51.0 (Bericht: "in einer Dungeon kommt kein Reminder"): UnitCreatureType
-- traegt auf Forever SecretWhenUnitIdentityRestricted - in Instanzen ist die
-- Art verschluesselt, und Lua darf mit ihr weder rechnen noch vergleichen. Eine
-- StatusBar nimmt den Wert trotzdem an (SetValue: AllowedWhenTainted). Deshalb
-- waehlt in dem Fall das Spiel die Zeile aus, nicht wir: hinter einem Fenster
-- von einer Zeile Hoehe haengt ein Streifen mit je einem Feld je Art an der
-- Fuellkante; der Stand der Leiste schiebt das passende Feld ins Fenster
-- (dasselbe Mittel wie Haken/Kreuz in ui/timetodie.lua). Felder, deren Faehrte
-- laeuft oder nicht gelernt ist, bleiben leer. WeintCodex weiss dabei nicht,
-- welches Feld zu sehen ist - ein Klick kann also nichts wirken.
-- Seitdem auch ohne "Auch im Kampf" im Kampf: anvisiert wird im Dungeon fast
-- nur dort.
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
local stats = { open = 0, secret = 0, fightOpen = 0, fightSecret = 0, hints = 0, tiles = 0, failed = 0 }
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
-- Zweiter Wert: die verschluesselte Nummer, nur zum Weiterreichen.
function TF.TargetKind()
    local ok, name, id = pcall(_G.UnitCreatureType, "target")
    if not ok then return nil end
    local fighting = K.InCombat()
    local hiddenValue = K.IsSecret(name) or K.IsSecret(id)
    local raw
    if K.IsSecret(id) then raw = id end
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
    return kind, raw
end

function TF.InDungeon()
    if not _G.IsInInstance then return false end
    local _, kind = _G.IsInInstance()
    kind = K.Plain(kind)
    return kind == "party" or kind == "raid"
end

-- Was gerade gegen den Hinweis spricht, oder nil (auch fuer /wcui prüfen).
function TF.Blocked()
    if not (K.Get(KEY, "trackFit") and K.Get(KEY, "showReminders")) then return "ausgeschaltet" end
    if not TF.IsHunter() then return "kein Jäger" end
    if not TF.InDungeon() then return "nicht in Dungeon oder Schlachtzug" end
    if _G.UnitIsDeadOrGhost and K.Bool(_G.UnitIsDeadOrGhost("player"), false) then return "tot" end
    if not R.HostileTarget() then return "kein Gegner im Ziel" end
    if TF.HasTalent() ~= true then return "Talent nicht gesetzt oder nicht lesbar" end
    return nil
end

local function Icon(spell)
    local cs = _G.C_Spell
    if not (cs and cs.GetSpellTexture) then return nil end
    local ok, t = pcall(cs.GetSpellTexture, spell)
    if ok and not K.IsSecret(t) then return t end
    return nil
end

local function Label(name) return "Passende Fährte: " .. name end

-- Die Erinnerung, oder nil. Ist die Art verschluesselt, merkt sich TF.sealed
-- den Wert fuer TF.Tile.
TF.sealed = nil
function TF.Hit()
    TF.sealed = nil
    if TF.Blocked() then return nil end
    local kind, raw = TF.TargetKind()
    if not kind then
        TF.sealed = raw
        return nil
    end
    local spell = TF.BY_KIND[kind]
    -- false = gelernt und aus; true = laeuft schon; nil = nicht gelernt.
    if not spell or GT.SpellOn(spell) ~= false then return nil end
    local name = GT.SpellName(spell)
    if not name then return nil end
    stats.hints = stats.hints + 1
    return { text = Label(name), icon = Icon(spell), pick = { spell = spell, name = name } }
end

--------------------------------------------------
-- Die Zeile bei verschluesselter Art
--------------------------------------------------

TF.CELL_H = 34      -- Hoehe des Fensters = Schritt je Art
TF.KINDS = 16       -- Ende der Leiste; die Arten des Clients gehen bis 14
TF.FAR = 8          -- Abstand ueber den uebrigen Erinnerungen
local tile, probe

local function BuildTile()
    local C, GC = WeintCodex.Colors, WeintCodex.GameColors
    tile = CreateFrame("Frame", nil, UIParent)
    tile:SetFrameStrata("LOW")
    tile:SetSize(260, TF.CELL_H)
    if tile.EnableMouse then tile:EnableMouse(false) end
    tile.clip = tile.SetClipsChildren ~= nil and pcall(tile.SetClipsChildren, tile, true) or false
    local bar = K.NewSwitchBar(tile)
    bar:SetStatusBarTexture(K.BarTexture())
    bar:SetStatusBarColor(0, 0, 0, 0)
    if bar.SetOrientation then bar:SetOrientation("VERTICAL") end
    bar:SetPoint("BOTTOM", tile, "BOTTOM", 0, 0)
    bar:SetSize(260, TF.CELL_H * TF.KINDS)
    bar:SetMinMaxValues(0, TF.KINDS)
    tile.bar = bar
    local fill = bar:GetStatusBarTexture()
    -- Die Breite wird an einem eigenen Text gemessen: was an der Fuellkante
    -- haengt, darf nach seiner Groesse nicht gefragt werden.
    probe = K.NewText(tile, 13)
    probe:SetPoint("TOPLEFT", tile, "TOPLEFT", 0, 0)
    probe:SetAlpha(0)
    tile.cells = {}
    local a, e, f = C.warning or C.accent, GC.kachelEdge or { 0, 0, 0, 1 }, GC.kachelFill
    for kind, spell in pairs(TF.BY_KIND) do
        local c = { spell = spell }
        c.edge = bar:CreateTexture(nil, "BACKGROUND")
        c.edge:SetPoint("TOP", fill, "TOP", 0, -(kind - 1) * TF.CELL_H - 2)
        c.edge:SetColorTexture(e[1], e[2], e[3], e[4])
        c.bg = bar:CreateTexture(nil, "BORDER")
        c.bg:SetPoint("TOPLEFT", c.edge, "TOPLEFT", 1, -1)
        c.bg:SetPoint("BOTTOMRIGHT", c.edge, "BOTTOMRIGHT", -1, 1)
        c.bg:SetColorTexture(f[1], f[2], f[3], f[4])
        c.strip = bar:CreateTexture(nil, "ARTWORK")
        c.strip:SetPoint("TOPLEFT", c.edge, "TOPLEFT", 0, 0)
        c.strip:SetPoint("BOTTOMLEFT", c.edge, "BOTTOMLEFT", 0, 0)
        c.strip:SetWidth(3)
        c.strip:SetColorTexture(a[1], a[2], a[3], 1)
        c.icon = bar:CreateTexture(nil, "ARTWORK")
        c.icon:SetSize(18, 18)
        c.icon:SetPoint("LEFT", c.edge, "LEFT", 10, 0)
        c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        c.text = K.NewText(bar, 13)
        c.text:SetPoint("LEFT", c.icon, "RIGHT", 8, 0)
        c.text:SetJustifyH("LEFT")
        tile.cells[kind] = c
    end
    tile:Hide()
end
TF.TileFrame = function() return tile end

local function ShowCell(c, on)
    c.edge:SetShown(on) c.bg:SetShown(on) c.strip:SetShown(on) c.icon:SetShown(on) c.text:SetShown(on)
end

local function FillCells()
    local widest, any = 0, false
    for _, c in pairs(tile.cells) do
        local name = GT.SpellOn(c.spell) == false and GT.SpellName(c.spell)
        if name then
            any = true
            probe:SetText(Label(name))
            local w = K.Plain(probe:GetStringWidth())
            w = math.max(200, (type(w) == "number" and w or 200) + 48)
            if w > widest then widest = w end
            c.edge:SetSize(w, TF.CELL_H - 4)
            c.icon:SetTexture(Icon(c.spell))
            c.text:SetText(Label(name))
        end
        ShowCell(c, name and true or false)
    end
    tile.any = any
    if any then
        tile:SetSize(widest, TF.CELL_H)
        tile.bar:SetSize(widest, TF.CELL_H * TF.KINDS)
    end
end

local function HideTile()
    if tile then tile:Hide() end
end

-- Von R.UpdateBanner, nachdem TF.Hit gefragt wurde. `n` = Zeilen der uebrigen
-- Erinnerungen: mit ihnen steht das Feld darueber, sonst an ihrem Platz.
function TF.Tile(banner, n, scale, alpha)
    local raw = TF.sealed
    if type(raw) == "nil" then HideTile() return false end
    if not tile then BuildTile() end
    -- Ohne Abschneiden staenden alle Felder zugleich da - dann lieber keins.
    if not tile.clip then stats.failed = stats.failed + 1 HideTile() return false end
    -- Die Felder nur neu beschriften, wenn sich eine Faehrte aendern konnte;
    -- der Takt faengt ein verpasstes Ereignis auf.
    local now = Now()
    if tile.stale or not tile.at or now - tile.at > 2 then
        tile.stale, tile.at = nil, now
        FillCells()
    end
    if not tile.any then HideTile() return false end
    if not pcall(tile.bar.SetValue, tile.bar, raw) then
        stats.failed = stats.failed + 1
        HideTile() return false
    end
    tile:SetScale(scale or 1)
    tile:SetAlpha(alpha or 1)
    tile:ClearAllPoints()
    if (n or 0) > 0 then
        tile:SetPoint("BOTTOM", banner, "TOP", 0, TF.FAR)
    else
        tile:SetPoint("TOP", banner, "TOP", 0, 0)
    end
    if not tile:IsShown() then stats.tiles = stats.tiles + 1 end
    tile:Show()
    return true
end

function TF.StatusLines()
    local t = TF.HasTalent()
    local known, on = 0, nil
    for _, spell in pairs(TF.BY_KIND) do
        local v = GT.SpellOn(spell)
        if v ~= nil then known = known + 1 end
        if v then on = GT.SpellName(spell) end
    end
    local why = TF.Blocked()
    return {
        "Talent Verbessertes Fährtenlesen: " .. (t and "gesetzt" or t == false and "nicht gesetzt" or "nicht abfragbar"),
        string.format("Fährten in der Liste des Spiels: %d von 7 · läuft gerade: %s", known, on or "keine davon"),
        "Jetzt gerade: " .. (why and ("kein Hinweis – " .. why) or "alle Bedingungen erfüllt"),
        string.format("Art des Gegners gelesen %d× (im Kampf %d×) · verschlüsselt %d× (im Kampf %d×)",
            stats.open, stats.fightOpen, stats.secret, stats.fightSecret),
        string.format("erinnert %d× · Feld für verschlüsselte Art %d× gezeigt · gescheitert %d×",
            stats.hints, stats.tiles, stats.failed),
    }
end

local mod = K.Module(KEY)
if mod and mod.defaults.trackFit == nil then mod.defaults.trackFit = true end

-- Der Wechsel der Faehrte soll die Zeile sofort wegnehmen.
local ev = CreateFrame("Frame")
for _, e in ipairs({ "MINIMAP_UPDATE_TRACKING", "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED", "SPELLS_CHANGED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", WeintCodex.Measured("Erinnerungen: Fährte", function(_, event)
    if not TF.IsHunter() then return end
    if tile then tile.stale = true end
    if event ~= "MINIMAP_UPDATE_TRACKING" then TF.Forget() end
    if K.IsActive(KEY) then R.Schedule(true, false, false) end
end))

-- /wcui speicher: interne Tabellen dieser Datei.
WeintCodex.Hold("ui/trackfit.lua", function() return { stats = stats } end)
