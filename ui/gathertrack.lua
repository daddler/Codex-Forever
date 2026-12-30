--------------------------------------------------
-- WeintCodex :: Kraeuter und Erz zugleich suchen (Wechsel der Suche)
--------------------------------------------------
-- Seit 6.22.0.0 (Beta-Test: "Mineraliensuche und Kraeutersuche zusammen
-- ... 0,5 sec Wechsel"). Das Spiel laesst immer nur EINE Suche laufen -
-- wer die zweite waehlt, schaltet die erste ab. Dieser Teil wechselt
-- ausserhalb des Kampfes in einem festen Takt zwischen beiden.
--
-- WAS NICHT GEHT, und warum:
--   * 0,5 s: ein Wechsel ist ein Zauber und loest in Classic die globale
--     Abklingzeit aus (1,5 s). Schneller als FA.MIN wechselt nichts.
--   * Beide Punkte zugleich: die gelben Punkte zeichnet das Spiel nur fuer
--     die GERADE laufende Suche. Nach dem Wechsel sind die anderen weg -
--     jede Art steht jeden zweiten Takt auf der Minikarte.
--   * Eigene Symbole fuer Kraut und Erz: die Punkte sind ein Bild des
--     Spiels fuer alle Suchen, Addons erfahren weder Lage noch Art.
--
-- GEMESSEN 6.22.0.1 (Beta, Client 1.60.1 Build 70245): Forever laesst
-- Addons die Suche wechseln - 20 Wechsel, gesperrt 0, ohne Wirkung 0.
-- Die Wache bleibt fuer spaetere Clients: meldet
-- das Spiel ADDON_ACTION_BLOCKED/FORBIDDEN kurz nach einem Wechsel, oder
-- bleibt der Wechsel dreimal ohne Wirkung, schaltet sich der Wechsel ab
-- und sagt es; /wcui prüfen zeigt die Zaehler.
--------------------------------------------------

local K = WeintCodex.UIKit
local KEY = "comfort"

WeintCodex.UIGatherTrack = {}
local GT = WeintCodex.UIGatherTrack

GT.DEFAULTS = {
    gatherSwap  = false,
    gatherEvery = 20,      -- Zehntelsekunden
    gatherHideGcd = true,  -- 1.0.8.9: Abklingspirale des Wechsels nicht zeigen
}
GT.MIN = 15                -- globale Abklingzeit: 1,5 s
GT.SPELLS = { herb = 2383, ore = 2580 }   -- Kraeutersuche, Mineraliensuche
-- Andere Aufspuerzauber (Jaeger, Druide, Zwerg, Hexenmeister, Paladin, Fische)
-- - Nummern aus Classic. Gilt nur als Rueckfall, wenn das Spiel die Art der
-- Suche ("spell") nicht nennt.
GT.OTHER = { 1494, 19878, 19879, 19880, 19882, 19883, 19884, 19885, 2481, 5225, 5500, 5502, 43308 }
GT.BLOCK_WINDOW = 0.5
GT.ALIVE_GRACE = 3
GT.ALIVE_TRUST = 30
GT.aliveAt = -math.huge
GT.MAX_NOEFFECT = 3
GT.BACKOFF = 60

local stats = { swaps = 0, paused = 0, noEffect = 0, blocked = 0 }
GT.stats = stats
GT.stopped = nil            -- Grund, warum der Wechsel sich abgeschaltet hat
local swapAt = -math.huge
local pending              -- Index, der nach dem letzten Wechsel an sein muss
local misses = 0

local function Say(text) print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. text) end

local function Now()
    local t = _G.GetTime and K.Plain(_G.GetTime())
    return type(t) == "number" and t or 0
end

function GT.Active() return K.IsActive(KEY) and K.Get(KEY, "gatherSwap") and true or false end
function GT.Every()
    local v = tonumber(K.Get(KEY, "gatherEvery")) or GT.DEFAULTS.gatherEvery
    return math.max(GT.MIN, v) / 10
end

--------------------------------------------------
-- Suchen des Spiels lesen und setzen
--------------------------------------------------

local function API()
    local cm = _G.C_Minimap
    if cm and cm.GetNumTrackingTypes and cm.GetTrackingInfo and cm.SetTracking then
        return cm.GetNumTrackingTypes, cm.GetTrackingInfo, cm.SetTracking
    end
    if _G.GetNumTrackingTypes and _G.GetTrackingInfo and _G.SetTracking then
        return _G.GetNumTrackingTypes, _G.GetTrackingInfo, _G.SetTracking
    end
end
GT.API = API

local function SpellName(id)
    local cs = _G.C_Spell
    if cs and cs.GetSpellName then
        local ok, n = pcall(cs.GetSpellName, id)
        if ok and type(K.Plain(n)) == "string" then return K.Plain(n) end
    end
    if _G.GetSpellInfo then
        local ok, n = pcall(_G.GetSpellInfo, id)
        if ok and type(K.Plain(n)) == "string" then return K.Plain(n) end
    end
end

GT.SpellName = SpellName

-- name, aktiv, spellID, Art einer Suche - Tabelle (neuer Client) oder Liste.
local function Info(get, i)
    local ok, a, b, c, d, e, f = pcall(get, i)
    if not ok then return end
    if type(a) == "table" then
        return K.Plain(a.name), K.Bool(a.active, false), K.Plain(a.spellID), K.Plain(a.type)
    end
    return K.Plain(a), K.Bool(c, false), nil, K.Plain(d)
end

-- Indizes von Kraeuter- und Mineraliensuche und welche gerade an ist.
function GT.Find()
    local num, get = API()
    if not num then return nil end
    local ok, n = pcall(num)
    n = ok and K.Plain(n)
    if type(n) ~= "number" then return nil end
    local herbName, oreName = SpellName(GT.SPELLS.herb), SpellName(GT.SPELLS.ore)
    local herb, ore, on
    for i = 1, n do
        local name, active, spell = Info(get, i)
        local isHerb = spell == GT.SPELLS.herb or (herbName and name == herbName)
        local isOre = spell == GT.SPELLS.ore or (oreName and name == oreName)
        if isHerb then herb = i if active then on = i end end
        if isOre then ore = i if active then on = i end end
    end
    return herb, ore, on
end

-- 1.1.49.0 (Bericht eines Jaegers: im Dungeon laeuft "Wildtiere aufspueren"
-- fuer den Schaden aus dem Talent, und trotzdem steht die ganze Zeit
-- "Mineraliensuche ist aus" da): laeuft ein ANDERER Aufspuerzauber, hat der
-- Spieler ihn gewaehlt. Dann erinnert nichts, und der Wechsel ueberschreibt
-- ihn nicht. Gibt den Namen zurueck (oder true), sonst nil.
local otherIds
function GT.OtherActive()
    local num, get = API()
    if not num then return nil end
    local ok, n = pcall(num)
    n = ok and K.Plain(n)
    if type(n) ~= "number" then return nil end
    if not otherIds then
        otherIds = {}
        for _, id in ipairs(GT.OTHER) do otherIds[id] = true end
    end
    local herbName, oreName = SpellName(GT.SPELLS.herb), SpellName(GT.SPELLS.ore)
    for i = 1, n do
        local name, active, spell, kind = Info(get, i)
        if active and spell ~= GT.SPELLS.herb and spell ~= GT.SPELLS.ore
           and not (name and (name == herbName or name == oreName)) then
            if kind == "spell" or (spell and otherIds[spell]) then return name or true end
            if name and not spell then
                for _, id in ipairs(GT.OTHER) do
                    if name == SpellName(id) then return name end
                end
            end
        end
    end
    return nil
end

-- Laeuft dieser Aufspuerzauber? true/false, nil = steht nicht in der Liste
-- des Spiels (nicht gelernt) oder der Client antwortet nicht.
function GT.SpellOn(id)
    local num, get = API()
    if not num then return nil end
    local ok, n = pcall(num)
    n = ok and K.Plain(n)
    if type(n) ~= "number" then return nil end
    local want = SpellName(id)
    for i = 1, n do
        local name, active, spell = Info(get, i)
        if spell == id or (want and name == want) then return active and true or false end
    end
    return nil
end

-- Dungeon, Schlachtzug, Schlachtfeld: dort sammelt niemand nebenbei.
function GT.InInstance()
    if not _G.IsInInstance then return false end
    local _, kind = _G.IsInInstance()
    kind = K.Plain(kind)
    return kind == "party" or kind == "raid" or kind == "pvp" or kind == "arena"
end

function GT.IsOn(i)
    local _, get = API()
    if not (get and i) then return false end
    local _, active = Info(get, i)
    return active and true or false
end

function GT.HostileTarget()
    local U = _G
    if not (U.UnitExists and U.UnitCanAttack) then return false end
    if not K.Bool(K.Plain(U.UnitExists("target")), false) then return false end
    if not K.Bool(K.Plain(U.UnitCanAttack("player", "target")), false) then return false end
    if U.UnitIsDead and K.Bool(K.Plain(U.UnitIsDead("target")), false) then return false end
    return true
end

-- Pause: im Kampf, tot, beim Zaubern (der Wechsel wuerde unterbrechen).
function GT.Paused()
    if _G.InCombatLockdown and K.Bool(_G.InCombatLockdown(), false) then return "Kampf" end
    if _G.UnitIsDeadOrGhost and K.Bool(_G.UnitIsDeadOrGhost("player"), false) then return "tot" end
    -- 1.10.28.0: kurz nach dem Wiederbeleben setzt das Spiel die Suche
    -- selbst zurueck - erst danach wieder wechseln.
    if Now() - GT.aliveAt < GT.ALIVE_GRACE then return "wiederbelebt" end
    -- 1.0.8.9: ein Wechsel loest die globale Abklingzeit aus - wer einen
    -- Gegner im Ziel hat, will gleich angreifen (Sturmangriff), nicht 1,5 s
    -- warten. Solange ein lebender Gegner im Ziel ist, bleibt die Suche.
    if GT.HostileTarget() then return "Gegner im Ziel" end
    -- Ohne Zauber geben beide GAR NICHTS zurueck (nicht einmal nil) -
    -- type() ohne Wert bricht ab (gemessen 6.22.0.0). Erst in eine Variable.
    local cast = _G.UnitCastingInfo and _G.UnitCastingInfo("player")
    if type(cast) ~= "nil" and cast ~= false then return "zaubert" end
    local chan = _G.UnitChannelInfo and _G.UnitChannelInfo("player")
    if type(chan) ~= "nil" and chan ~= false then return "zaubert" end
    return nil
end

local function Stop(reason, text)
    GT.stopped = reason
    GT.stoppedDead = (_G.UnitIsDeadOrGhost and K.Bool(_G.UnitIsDeadOrGhost("player"), false)) or nil
    K.Set(KEY, "gatherSwap", false)
    Say(text)
end

-- Ein Takt: hat der letzte Wechsel gewirkt? Dann zur anderen Suche.
function GT.Swap()
    if not GT.Active() then return false end
    -- 1.1.49.0: eine andere, selbst gewaehlte Suche bleibt. Nur wer den
    -- Wechsel gerade eingeschaltet hat, will ihn jetzt (GT.force, einmal).
    if not GT.force and GT.OtherActive() then
        pending, misses = nil, 0
        stats.other = (stats.other or 0) + 1
        return false
    end
    if pending then
        if GT.IsOn(pending) then misses = 0
        else
            misses = misses + 1
            stats.noEffect = stats.noEffect + 1
            -- Kurz nach dem Wiederbeleben ist "ohne Wirkung" das Spiel, kein Fehler.
            if misses >= GT.MAX_NOEFFECT and Now() - GT.aliveAt < GT.ALIVE_TRUST then misses = 0 end
            if misses >= GT.MAX_NOEFFECT then
                -- 1.0.5.69 (Bericht: "die Suche verschwindet auch ohne Tod"):
                -- dreimal ohne Wirkung hiess bisher "Wechsel fuer immer aus".
                -- Es gibt aber harmlose Gruende (Gestalt des Druiden, Reittier
                -- im Flug, Abklingzeit) - jetzt eine Pause von GT.BACKOFF s,
                -- dann wieder; der Schalter bleibt an. Ganz aus nur noch,
                -- wenn das Spiel den Wechsel sperrt (GT.OnBlocked).
                pending, misses = nil, 0
                stats.backoff = (stats.backoff or 0) + 1
                GT.backoffUntil = Now() + GT.BACKOFF
                return false
            end
        end
        pending = nil
    end
    if GT.Paused() then stats.paused = stats.paused + 1 return false end
    if GT.backoffUntil and Now() < GT.backoffUntil then return false end
    GT.backoffUntil = nil
    local herb, ore, on = GT.Find()
    -- 6.30.17.0: ohne beide Suchen (kein Kraeuter- UND Bergbau) gibt es
    -- nichts zu wechseln - dann nur noch alle GT.IDLE s nachsehen statt
    -- alle 1,5 s die Suchliste des Spiels zu lesen (Speicher).
    if not (herb and ore) then GT.idle = true return false end
    GT.idle = false
    local target = (on == herb) and ore or herb
    local _, _, set = API()
    swapAt = Now()
    local ok = pcall(set, target, true)
    if not ok then return false end
    pending, GT.force = target, nil
    stats.swaps = stats.swaps + 1
    GT.HideGcd()
    return true
end

-- 1.0.8.9 (Rueckmeldung einer Kriegerin: "der Inhalt der Leisten bewegt
-- sich die ganze Zeit, wie ein Timer, der immer wieder anspringt" - weg,
-- sobald der Wechsel aus ist): jeder Wechsel ist ein Zauber, das Spiel
-- zeigt seine globale Abklingzeit als Spirale auf JEDEM Knopf der
-- Aktionsleisten, alle zwei Sekunden. Jetzt verbirgt WeintCodex nach dem
-- eigenen Wechsel die kurzen Spiralen (hoechstens GT.GCD_MAX s) bis zum
-- Ende der globalen Abklingzeit. Lange Abklingzeiten bleiben sichtbar.
-- Nur ausserhalb des Kampfes (der Wechsel laeuft nie im Kampf); die
-- Abklingzeit selbst bleibt - sie gehoert dem Spiel.
GT.GCD_MAX = 1.6
GT.GCD_SCAN = { 0, 0.05, 0.2 }
GT.BUTTONS = {
    { "ActionButton", 12 }, { "MultiBarBottomLeftButton", 12 }, { "MultiBarBottomRightButton", 12 },
    { "MultiBarRightButton", 12 }, { "MultiBarLeftButton", 12 }, { "MultiBar5Button", 12 },
    { "MultiBar6Button", 12 }, { "MultiBar7Button", 12 }, { "StanceButton", 10 },
}
local hidden = {}
GT.hidden = hidden
local function Later(sec, fn)
    local t = _G.C_Timer
    if t and t.After then t.After(sec, fn) else fn() end
end
local function CooldownOf(b)
    local cd = b.cooldown or b.Cooldown
    if type(cd) ~= "table" and b.GetName then cd = _G[(b:GetName() or "") .. "Cooldown"] end
    return type(cd) == "table" and cd or nil
end
function GT.ScanGcd(now)
    if K.InCombat() then return 0 end
    now = now or Now()
    local n = 0
    for _, fam in ipairs(GT.BUTTONS) do
        for i = 1, fam[2] do
            local b = _G[fam[1] .. i]
            local cd = type(b) == "table" and CooldownOf(b)
            if cd and not hidden[cd] and cd.GetCooldownTimes and cd.SetAlpha then
                local ok, start, dur = pcall(cd.GetCooldownTimes, cd)
                start, dur = ok and K.Plain(start), ok and K.Plain(dur)
                -- Millisekunden; nur, was mit dem Wechsel begann und kurz ist
                if type(start) == "number" and type(dur) == "number" and dur > 0
                   and dur <= GT.GCD_MAX * 1000 and math.abs(start / 1000 - swapAt) < 0.5 then
                    local ok2, a = pcall(cd.GetAlpha, cd)
                    hidden[cd] = (ok2 and type(K.Plain(a)) == "number") and K.Plain(a) or 1
                    pcall(cd.SetAlpha, cd, 0)
                    n = n + 1
                end
            end
        end
    end
    return n
end
function GT.ShowGcd()
    for cd, a in pairs(hidden) do
        pcall(cd.SetAlpha, cd, a)
        hidden[cd] = nil
    end
end
function GT.HideGcd()
    if not K.Get(KEY, "gatherHideGcd") then return false end
    for _, t in ipairs(GT.GCD_SCAN) do Later(t, function() GT.ScanGcd() end) end
    Later(GT.GCD_MAX, GT.ShowGcd)
    return true
end

-- Erinnerung "Suche aus" (1.0.5.69, Vorschlag des Spielers: "eine
-- Erinnerung, Bergbau oder Kraeuterkunde zu aktivieren"). Warum die Suche
-- des Spiels ausgeht (Tod, und laut Bericht auch ohne), laesst sich von
-- hier nicht sicher sagen - dass sie aus ist, schon: kennt der Charakter
-- Kraeuter- oder Mineraliensuche und laeuft keine davon laenger als
-- GT.OFF_GRACE s, gibt es eine Erinnerung. Tot nie; der Wechsel selbst
-- stellt sie im naechsten Takt wieder an (darum die Frist). Seit 1.1.49.0
-- nie in Instanzen und nie, solange ein anderer Aufspuerzauber laeuft.
GT.OFF_GRACE = 6
function GT.TrackHit(now)
    if _G.UnitIsDeadOrGhost and K.Bool(_G.UnitIsDeadOrGhost("player"), false) then GT.offSince = nil return nil end
    local herb, ore, on = GT.Find()
    if not (herb or ore) or on or GT.InInstance() or GT.OtherActive() then GT.offSince = nil return nil end
    now = now or Now()
    GT.offSince = GT.offSince or now
    if now - GT.offSince < GT.OFF_GRACE then return nil, GT.OFF_GRACE - (now - GT.offSince) end
    local text = (herb and ore) and "Kräuter- und Mineraliensuche sind aus"
        or herb and "Kräutersuche ist aus" or "Mineraliensuche ist aus"
    local cs = _G.C_Spell
    local icon
    if cs and cs.GetSpellTexture then
        local ok, t = pcall(cs.GetSpellTexture, herb and GT.SPELLS.herb or GT.SPELLS.ore)
        if ok and not K.IsSecret(t) then icon = t end
    end
    return { text = text, icon = icon }
end

-- ADDON_ACTION_BLOCKED/FORBIDDEN kurz nach einem eigenen Wechsel.
function GT.OnBlocked(addon)
    if K.Plain(addon) ~= "WeintCodex" or Now() - swapAt > GT.BLOCK_WINDOW then return false end
    stats.blocked = stats.blocked + 1
    pending = nil
    Stop("gesperrt", "Das Spiel lässt WeintCodex die Suche nicht wechseln – der Wechsel ist wieder aus.")
    return true
end

--------------------------------------------------
-- Takt
--------------------------------------------------

GT.IDLE = 30
local ticker = CreateFrame("Frame")
ticker:Hide()
local acc = 0
ticker:SetScript("OnUpdate", K.Measured("Suche wechseln", function(_, el)
    acc = acc + (el or 0)
    if acc < (GT.idle and GT.IDLE or GT.Every()) then return end
    acc = 0
    GT.Swap()
end))
GT.ticker = ticker

local ev = CreateFrame("Frame")
local Apply
-- 1.10.28.0 (Beta-Test: "beim Farmen gestorben, nach dem Wiederbeleben
-- ist die Suche aus"): der Tod schaltet die Suche des Spiels ab. Die Wache
-- "dreimal ohne Wirkung" zaehlte das als Fehlschlag und schaltete den
-- Wechsel ganz aus. Tod und Wiederbeleben setzen die Zaehler zurueck; nach
-- dem Wiederbeleben stellt der naechste Takt die Suche selbst wieder an.
function GT.OnLife(event)
    misses, pending, acc = 0, nil, 0
    if event ~= "PLAYER_DEAD" then GT.aliveAt = Now() end
    if event ~= "PLAYER_DEAD" and GT.stopped == "ohne Wirkung" and GT.stoppedDead then
        GT.stopped, GT.stoppedDead = nil, nil
        K.Set(KEY, "gatherSwap", true)
        Apply()
    end
end

ev:SetScript("OnEvent", WeintCodex.Measured("Suche wechseln", function(_, event, addon)
    if event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then GT.OnLife(event) return end
    if event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then GT.OnBlocked(addon)
    elseif event == "PLAYER_LOGIN" then GT.wasOn = GT.Active() GT.HookMenu() end
end))
pcall(ev.RegisterEvent, ev, "PLAYER_LOGIN")
for _, e in ipairs({ "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST" }) do pcall(ev.RegisterEvent, ev, e) end

Apply = function()
    if GT.Active() then
        GT.stopped, misses, pending, acc = nil, 0, nil, 0
        pcall(ev.RegisterEvent, ev, "ADDON_ACTION_BLOCKED")
        pcall(ev.RegisterEvent, ev, "ADDON_ACTION_FORBIDDEN")
        ticker:Show()
    else
        pcall(ev.UnregisterEvent, ev, "ADDON_ACTION_BLOCKED")
        pcall(ev.UnregisterEvent, ev, "ADDON_ACTION_FORBIDDEN")
        ticker:Hide()
    end
end
GT.Apply = Apply

--------------------------------------------------
-- Eintrag im Aufspuermenue des Spiels
--------------------------------------------------
-- 6.25.0.0 (Beta-Test: "schneller zugaenglich ... in Aufspuermodus einen
-- Extrapunkt mit dem Hinweis, dass es von WeintCodex kommt"). Das Menue an
-- der Minikarte ist ein Menue des Spiels (Menu, Kennung
-- MENU_MINIMAP_TRACKING); Menu.ModifyMenu haengt unten eine Ueberschrift
-- "WeintCodex" und einen Haken an - es aendert nichts an den Eintraegen
-- des Spiels. Gibt es Menu.ModifyMenu nicht, bleibt nur die Seite.
GT.MENU_TAG = "MENU_MINIMAP_TRACKING"
GT.menu = { hooked = false, built = 0 }

function GT.FillMenu(root)
    if type(root) ~= "table" or not root.CreateCheckbox then return false end
    GT.menu.built = GT.menu.built + 1
    if root.CreateDivider then root:CreateDivider() end
    if root.CreateTitle then root:CreateTitle("WeintCodex") end
    root:CreateCheckbox("Kräuter + Erz im Wechsel",
        function() return K.Get(KEY, "gatherSwap") and true or false end,
        function() K.Set(KEY, "gatherSwap", not K.Get(KEY, "gatherSwap")) end)
    return true
end

function GT.HookMenu()
    local M = _G.Menu
    if GT.menu.hooked or type(M) ~= "table" or type(M.ModifyMenu) ~= "function" then return GT.menu.hooked end
    local ok = pcall(M.ModifyMenu, GT.MENU_TAG, function(_, root)
        if K.IsActive(KEY) and GT.API() then GT.FillMenu(root) end
    end)
    GT.menu.hooked = ok and true or false
    return GT.menu.hooked
end

--------------------------------------------------
-- Bericht und Seite
--------------------------------------------------

function GT.StatusLines()
    local out = {}
    local num = API()
    local herb, ore, on = GT.Find()
    out[#out + 1] = "Suchen lesen/setzen: " .. (num and "ja" or "nein")
        .. " · Kräutersuche: " .. (herb and "gelernt" or "nicht gefunden")
        .. " · Mineraliensuche: " .. (ore and "gelernt" or "nicht gefunden")
        .. (on and (" · an: " .. (on == herb and "Kräuter" or "Erz")) or "")
    out[#out + 1] = string.format("Gewechselt %d · pausiert %d · ohne Wirkung %d · gesperrt %d",
        stats.swaps, stats.paused, stats.noEffect, stats.blocked)
    local other = GT.OtherActive()
    out[#out + 1] = "Andere Suche: " .. (other and ("läuft" .. (type(other) == "string" and (" (" .. other .. ")") or "")) or "keine")
        .. " · dem Wechsel vorgegangen " .. (stats.other or 0) .. "×"
    if GT.stopped then out[#out + 1] = "Abgeschaltet: " .. GT.stopped end
    out[#out + 1] = "Eintrag im Aufspürmenü: " .. (GT.menu.hooked and "angehängt" or "nicht möglich")
        .. " · gezeigt " .. GT.menu.built .. "×"
    return out
end

local function Build(B)
    local off = function() return not K.Get(KEY, "gatherSwap") end
    B:Section("Kräuter und Erz", "Das Spiel lässt nur eine Suche zugleich laufen. WeintCodex wechselt zwischen Kräuter- und Mineraliensuche – auf der Minikarte steht jede Art jeden zweiten Takt. Im Kampf wechselt nichts: dort bleibt die Suche, die gerade an ist. Schneller an und aus: unten im Aufspürmenü an der Minikarte, Eintrag „WeintCodex“.")
    B:Row({ type = "toggle", label = "Kräuter- und Mineraliensuche wechseln", key = "gatherSwap",
            description = "Kein Wechsel im Kampf, tot, beim Zaubern, mit einem Gegner im Ziel oder solange eine andere Suche läuft, etwa Wildtiere aufspüren." },
          { type = "empty" })
    -- Seit 1.3.0.0 unter "Erweitert": die Seite ist voll (Angeln mit
    -- einer Taste, ui/fishing.lua), und der Takt ist eine Feinheit.
    B:Advanced()
    B:Row({ type = "slider", label = "Wechsel alle", key = "gatherEvery", min = GT.MIN, max = 100, step = 5,
            format = function(v) return string.format("%.1f s", v / 10) end, disabled = off },
          { type = "toggle", label = "Abklingspirale des Wechsels verbergen", key = "gatherHideGcd", disabled = off,
            description = "Jeder Wechsel löst die globale Abklingzeit aus – ohne das läuft alle paar Sekunden eine Spirale über alle Aktionsleisten." })
    B:EndAdvanced()
    B:Note("Jeder Wechsel ist ein Zauber mit globaler Abklingzeit – darum nicht schneller als 1,5 s, und solange ein Gegner im Ziel ist, wechselt nichts (damit du sofort angreifen kannst). Die Punkte bleiben gelb: welcher Punkt Kraut und welcher Erz ist, verrät das Spiel Addons nicht.")
end

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(GT.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
    mod.pages[#mod.pages + 1] = { key = "sammeln", label = "Sammeln", build = Build }
end

K.Listen(function(kind, key)
    if (kind == "active" or kind == "setting") and key == KEY then
        local on = GT.Active()
        if kind == "setting" and on and GT.wasOn == false then GT.force = true end
        if not on then GT.force = nil end
        GT.wasOn = on
        Apply()
    end
end)

GT.HookMenu()

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/gathertrack.lua", function() return { stats = stats, hidden = hidden } end)
