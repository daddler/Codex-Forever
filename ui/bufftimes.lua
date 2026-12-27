--------------------------------------------------
-- WeintCodex :: Oberflaeche - Buffzeiten aus Zaubern
--------------------------------------------------
-- Beta-Test (Paladin): "Siegel des Kreuzfahrers" bietet der
-- Abklingzeitmanager des Spiels nicht an - "bau das fuer alle Klassen".
--
-- WARUM AUS ZAUBERN, NICHT AUS AUREN. Im Kampf gibt der Client die eigenen
-- Auren nicht heraus (CLAUDE.md, "Aurenleisten"). Was ein Addon weiter
-- sieht, ist das Wirken: UNIT_SPELLCAST_SUCCEEDED("player", guid, id).
-- Kennt WeintCodex den Zauber und seine Dauer, rechnet es die Uhr selbst -
-- eigene Zahlen, nie geheime. Ausserhalb des Kampfes wird gegen die echte
-- Aura abgeglichen (Rest korrigiert, Verschwundenes entfernt).
--
-- WAS NICHT GERATEN WIRD.
--   * Nennt der Client die Zauber-ID im Kampf nur geheim, wird der Zauber
--     NICHT verglichen - der letzte bekannte Stand bleibt, die Zaehlung
--     (BT.stats.secret) sagt es in /wcui pruefen.
--   * Haengt die Dauer an etwas Unbekanntem (Kombopunkte bei Zerhaeckseln),
--     zeigt das Symbol "laeuft" ohne Uhr.
--   * Ohne Dauer (Aspekte, Gestalten) heisst es "an", bis ein anderer
--     Zauber der Gruppe kommt.
--   * Buffs, die man auch auf andere wirkt (`others`), zaehlen nur, wenn
--     das Ziel klar man selbst ist (kein freundliches fremdes Ziel); kann
--     der Client es nicht sagen, zaehlt der Zauber nicht.
--
-- KEIN BESTAND OHNE HERKUNFT. IDs und Dauern aus Classic (Art `classic`);
-- jede ID steht im Lehrerbestand der Klasse (data/trainer.lua) - der
-- Ladetest haelt das fest. Rang 1, den kein Lehrer lehrt (Siegel der
-- Rechtschaffenheit 21084/20154, Frostruestung 168, Daemonenhaut 687,
-- Haltungen des Kriegers), fehlt deshalb bewusst: ihr Wirken bleibt ohne
-- Symbol, bis der Abgleich ausserhalb des Kampfes es findet - auch der
-- fragt nur nach IDs der Liste.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIBuffTimes = {}

local BT = WeintCodex.UIBuffTimes
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "reminders"

local MIN, SEC = 60, 1

-- Je Klasse Gruppen. Eine Gruppe ist EIN Platz: ein neuer Zauber der
-- Gruppe ersetzt den alten (Siegel, Aspekte, Ruestungen, Schilde).
--   spells    IDs aller Raenge (Lehrerbestand der Klasse)
--   duration  Sekunden aus Classic; nil = ohne Ende ("an")
--   variable  Dauer haengt an Unbekanntem: "laeuft", keine Uhr
--   consumedBy  diese Zauber beenden die Gruppe (Richturteil)
--   toggle    derselbe Zauber noch einmal schaltet aus (Gestalten)
--   others    auch auf andere wirkbar - nur mit klarem Selbstziel
--   weapon    Waffenverzauberung: Abgleich ueber GetWeaponEnchantInfo
--   remind    im Kampf "fehlt" zeigen, wenn gelernt und nicht aktiv
--   procs     Nummern, die GENAUSO heissen wie der Zauber, aber nur seine
--             Wirkung sind (Treffer): starten die Uhr nie (1.1.38.0)
--   echoes    Auren, deren Stapel am Symbol stehen (BT.DrawEcho)
BT.CLASSES = {
    PALADIN = {
        { key = "seal", label = "Siegel", remind = true,
          duration = 30 * SEC,          -- Siegel: 30 s (Classic)
          -- 6.87.3.0 (Beta-Test mit Bildern der Tooltips): auf Forever
          -- "entfesselt" Richturteil die Energie des Siegels - das Siegel
          -- bleibt 30 s stehen (Classic: verbraucht). Kein Verbraucher mehr.
          spells = {
            21082, 20162, 20305, 20306, 20307, 20308,          -- Siegel des Kreuzfahrers 1-6
            21084,                                             -- der Rechtschaffenheit 1 (Start)
            20287, 20288, 20289, 20290, 20291, 20292, 20293,   -- der Rechtschaffenheit 2-8
            20164,                                             -- der Gerechtigkeit
            20165, 20347, 20348, 20349,                        -- des Lichts 1-4
            20166, 20356, 20357,                               -- der Weisheit 1-3
            20915, 20918, 20919, 20920,                        -- des Befehls 2-5
            20163,                                             -- des Furors (Forever)
          },
          -- 1.1.38.0 (Bild: am Symbol 29 s, in der Buffleiste 18 s): der
          -- Treffer von "Siegel des Befehls" (20424) heisst wie das Siegel.
          -- Ueber den Namen erkannt, stellte jeder Treffer die Uhr auf 30 s.
          -- Nummern aus wowsims/forever (MIT, SealOf...Triggered,
          -- sealOfRighteousnessProcIDs), Namen im Client gegengeprueft.
          procs = {
            20424,                                                      -- Befehl
            25741, 25740, 25739, 25738, 25737, 25736, 25735, 25713, 25742,   -- Rechtschaffenheit
            20231, 20415, 20416, 20417, 20418, 1311647, 1311654,        -- Furor
            20167, 20333, 20334, 20340,                                 -- Licht
            20168, 20350, 20351,                                        -- Weisheit
          },
          -- 1.1.38.0 (Wunsch: "bei 3 Stapeln soll er sein Siegel wechseln,
          -- das muesste man auch links im Symbol sehen"): das Talent Unsealed
          -- Wrath (1310735) sammelt je Nahkampftreffer eine Kopie des
          -- aktiven Siegels, 15 s, bis 3; ein Treffer mit einem ANDEREN
          -- Siegel loest sie aus. Auren und Zuordnung aus wowsims/forever
          -- (MIT, sim/paladin/seals.go, echoOf...ID). Das Siegel des
          -- Kreuzfahrers hat keins. Ohne Talent kommt die Aura nie.
          echoes = {
            { aura = 1311703, ids = { 20375, 20915, 20918, 20919, 20920 } },                          -- Befehl
            { aura = 1311704, ids = { 21084, 20287, 20288, 20289, 20290, 20291, 20292, 20293 } },     -- Rechtschaffenheit
            { aura = 1311701, ids = { 20163, 1311649, 1311656, 20419, 20421, 20422, 20423 } },        -- Furor
            { aura = 1311705, ids = { 20164 } },                                                      -- Gerechtigkeit
            { aura = 1328198, ids = { 20165, 20347, 20348, 20349 } },                                 -- Licht
            { aura = 1328206, ids = { 20166, 20356, 20357 } },                                        -- Weisheit
          } },
        -- 6.103.1.0 (Beta-Test: Erinnerung "Zorn der Gerechtigkeit fehlt"
        -- kam beim Auslaufen nicht - im Kampf sind die Auren blind).
        { key = "fury", label = "Zorn der Gerechtigkeit",
          duration = 30 * MIN,          -- 30 min (Classic)
          spells = { 25780 } },
    },
    HUNTER = {
        { key = "aspect", label = "Aspekt", remind = true,   -- ohne Dauer (Classic)
          spells = {
            13165, 14318, 14319, 14320, 14321, 14322,   -- des Falken 1-6
            13163,                                      -- des Affen
            5118,                                       -- des Geparden
            13159,                                      -- des Rudels
            13161,                                      -- des Wildtiers
            20043, 20190,                               -- der Wildnis 1-2
          } },
        -- 1.0.6.23 (Spieler mit Bild des Tooltips): "Falke beschwoeren", neu
        -- auf Forever, Nummer unbekannt - erkannt ueber den Namen. 18 s laut
        -- Tooltip, bis zu zwei Falken; Restzeit als Zahl. noAura: keine Aura
        -- auf dem Spieler, der Abgleich darf ihn nie wegnehmen.
        { key = "falcon", label = "Falke", duration = 18 * SEC, showLeft = true, noAura = true, ownRow = true,
          stack = 2, spells = {}, names = { "Falke beschwören" } },
    },
    MAGE = {
        { key = "armor", label = "Rüstung", remind = true,
          duration = 30 * MIN,          -- Frost-, Eis-, Magierruestung: 30 min
          spells = {
            168,                        -- Frostruestung 1 (Start)
            7300, 7301,                 -- Frostruestung 2-3
            7302, 7320, 10219, 10220,   -- Eisruestung 1-4
            6117, 22782, 22783,         -- Magische Ruestung 1-3
          } },
        { key = "intellect", label = "Arkane Intelligenz", others = true,
          duration = 60 * MIN,          -- 60 min (Forever, Client 1.60.1; Classic 30)
          spells = { 1459, 1460, 1461, 10156, 10157 },
          -- 1.1.30.2: Arkane Brillanz (aus einem Buch, darum ueber den Namen).
          names = { "Arkane Brillanz", "Arcane Brilliance" } },
    },
    WARLOCK = {
        { key = "armor", label = "Dämonenrüstung", remind = true,
          duration = 30 * MIN,          -- Daemonenhaut/-ruestung: 30 min
          spells = {
            687,                                -- Daemonenhaut 1 (Start)
            696,                                -- Daemonenhaut 2
            706, 1086, 11733, 11734, 11735,     -- Daemonenruestung 1-5
          } },
        -- 1.0.17.4 (Hexer: "2 min vorher wissen und angeschrien werden,
        -- mit Ton wie bei der Daemonenhaut"): der Seelenstein liegt auf
        -- einem anderen (anyTarget), seine Aura nie auf dir (noAura). Erkannt
        -- am Namen des Zaubers beim Benutzen (kein Lehrerzauber, darum keine
        -- Nummer); 30 min (Classic). Ab Werk: 2 min vorher, grosse Meldung,
        -- Ton wie bei der Daemonenruestung (sonst "Raus da").
        { key = "soulstone", label = "Seelenstein", anyTarget = true, noAura = true,
          duration = 30 * MIN,
          spells = {}, names = { "Seelenstein-Auferstehung", "Soulstone Resurrection" },
          warnMax = 300, defaults = { warn = 120, big = true, snd = "same:armor" } },
    },
    PRIEST = {
        -- Ladungen unbekannt (im Kampf nicht lesbar) - nur die Zeit.
        { key = "innerfire", label = "Inneres Feuer", remind = true,
          duration = 10 * MIN,          -- 10 min
          spells = { 588, 7128, 602, 1006, 10951, 10952 } },
        { key = "fortitude", label = "Machtwort: Seelenstärke", others = true,
          duration = 60 * MIN,          -- 60 min (Forever, Client 1.60.1; Classic 30)
          spells = { 1243, 1244, 1245, 2791, 10937, 10938 },
          -- 1.0.17.1: Gebet der Seelenstaerke (aus einem Buch, nicht vom
          -- Lehrer - darum ueber den Namen) zaehlt mit.
          names = { "Gebet der Seelenstärke", "Prayer of Fortitude" } },
    },
    SHAMAN = {
        { key = "shield", label = "Blitzschlagschild", remind = true,
          duration = 10 * MIN,          -- 10 min (Ladungen unbekannt)
          spells = { 324, 325, 905, 945, 8134, 10431, 10432 },
          -- 1.1.38.0: die Blitze des Schilds heissen wie der Schild (s. Siegel).
          procs = { 26363, 26364, 26365, 26366, 26367, 26369, 26370, 26545 } },
        -- Haupthand; die Nebenhand bleibt den Erinnerungen (Waffe).
        { key = "imbue", label = "Waffe (Haupthand)", remind = true, weapon = true,
          duration = 5 * MIN,           -- Waffenverzauberungen: 5 min
          spells = {
            8017, 8018, 8019, 10399, 16314, 16315, 16316,   -- Felsbeisser 1-7
            8024, 8027, 8030, 16339, 16341, 16342,          -- Flammenzunge 1-6
            8033, 8038, 10456, 16355, 16356,                -- Frostbrand 1-5
            8232, 8235, 10486, 16362,                       -- Windzorn 1-4
          },
          procs = { 8233, 8236, 10484, 16361 } },           -- Windzorn, die Wirkung (1.1.38.0)
    },
    WARRIOR = {
        -- Haltungen lehrt kein Lehrer (Kampfhaltung angeboren, Verteidigung
        -- und Berserker aus Quests) - nicht im Bestand, darum BT.STARTER.
        { key = "stance", label = "Haltung", remind = true,   -- ohne Dauer
          spells = { 2457, 71, 2458 } },  -- Kampf-, Verteidigungs-, Berserkerhaltung (Start/Quest)
        { key = "shout", label = "Schlachtruf",
          duration = 3 * MIN,           -- 1.0.7.44: auf Forever 3 min (Meldung eines Kriegers; Classic: 2 min)
          spells = { 6673, 5242, 6192, 11549, 11550, 11551 } },
    },
    ROGUE = {
        { key = "snd", label = "Zerhäckseln", variable = true,  -- Dauer je Kombopunkt
          spells = { 5171, 6774 } },
    },
    DRUID = {
        -- Baer und Katze lehrt kein Lehrer (Quest) - BT.STARTER.
        { key = "form", label = "Gestalt", toggle = true,   -- ohne Dauer
          spells = { 9634, 783, 5487, 768, 1066 } },   -- Terrorbaer, Reise; Baer, Katze, Wasser (Quest)
        { key = "mark", label = "Mal der Wildnis", others = true,
          duration = 60 * MIN,          -- 60 min (Forever, Client 1.60.1; Classic 30)
          spells = { 1126, 5232, 6756, 5234, 8907, 9884, 9885 },
          names = { "Gabe der Wildnis", "Gift of the Wild" } },
        { key = "thorns", label = "Dornen", others = true,
          duration = 10 * MIN,          -- 10 min
          spells = { 467, 782, 1075, 8914, 9756, 9910 } },
    },
}

-- 1.0.7.63 (Wunsch eines Kriegers: "Schlachtruf individuell einstellen,
-- z. B. mit Toenen"): je Gruppe zeigen ja/nein, Vorwarnung vor dem Ablauf
-- (Sekunden, 0 = beim Ablauf), Ton aus der Liste von "Raus da!" und eine
-- grosse Meldung auf dem Bildschirm. Schluessel bt_<Gruppe>_<was> im Modul
-- "reminders"; ab Werk alles wie bisher (zeigen, still).
BT.GROUP_DEFAULTS = { show = true, warn = 0, snd = "none", big = false }
function BT.GroupKey(g, what) return "bt_" .. g.key .. "_" .. what end
do
    local m = K.modules and K.modules[KEY]
    if m and m.defaults then
        for _, list in pairs(BT.CLASSES) do
            for _, g in ipairs(list) do
                for what, v in pairs(BT.GROUP_DEFAULTS) do
                    if g.defaults and g.defaults[what] ~= nil then v = g.defaults[what] end
                    if m.defaults[BT.GroupKey(g, what)] == nil then m.defaults[BT.GroupKey(g, what)] = v end
                end
            end
        end
    end
end
local function GOpt(g, what)
    local v = K.Get(KEY, BT.GroupKey(g, what))
    if v == nil then v = (g.defaults and g.defaults[what]) end
    if v == nil then v = BT.GROUP_DEFAULTS[what] end
    -- "same:<Gruppe>": derselbe Ton wie dort (ohne einen dort: "Raus da").
    if what == "snd" and type(v) == "string" and v:sub(1, 5) == "same:" then
        local other = v:sub(6)
        v = "raus"
        for _, g2 in ipairs(BT.Groups()) do
            if g2.key == other then
                local o = K.Get(KEY, BT.GroupKey(g2, "snd"))
                if type(o) == "string" and o ~= "none" and o:sub(1, 5) ~= "same:" then v = o end
            end
        end
    end
    return v
end
BT.GOpt = GOpt
-- Hat die Gruppe eine Uhr (feste Dauer)?
function BT.Timed(g) return g.duration ~= nil and not g.variable end

-- 6.87.0.0: Zauber, die kein Lehrer lehrt (angeboren oder aus Klassen-
-- quests) - Classic-IDs, Art `classic`. Ohne sie fehlte dem Paladin auf
-- Stufe 1 sein einziges Siegel, dem Krieger jede Haltung.
BT.STARTER = { [21084] = true, [168] = true, [687] = true, [2457] = true, [71] = true,
               [2458] = true, [5487] = true, [768] = true, [1066] = true }

-- Was gemessen wurde (fuer /wcui pruefen).
BT.stats = { casts = 0, tracked = 0, secret = 0, secretInCombat = 0, plainInCombat = 0,
             notSelf = 0, reconciled = 0, removed = 0, found = 0 }

-- Laufzeit: je Gruppe { spell, start, duration } oder nil.
BT.active = {}
BT.class = nil
BT.byId, BT.consumers = {}, {}
BT.procs = {}           -- [Nummer] = true: Wirkung mit dem Namen des Zaubers
local echoOf = {}       -- [Siegel] = Nummer der Echo-Aura oder false
local nameGroup = {}    -- [Zaubername] = Gruppe (aus den Nummern der Listen)
local function SpellName(id)
    local cs = _G.C_Spell
    if cs and cs.GetSpellName then
        local ok, n = pcall(cs.GetSpellName, id)
        if ok and not K.IsSecret(n) and type(n) == "string" and n ~= "" then return n end
    end
    if _G.GetSpellInfo then
        local ok, n = pcall(_G.GetSpellInfo, id)
        if ok and not K.IsSecret(n) and type(n) == "string" and n ~= "" then return n end
    end
end
local EMPTY_NAMES = {}
local function NameMap()
    if _G.next(nameGroup) == nil then
        for _, gr in ipairs(BT.Groups and BT.Groups() or {}) do
            for _, sid in ipairs(gr.spells) do
                local sn = SpellName(sid)
                if sn and not nameGroup[sn] then nameGroup[sn] = gr end
            end
            for _, sn in ipairs(gr.names or EMPTY_NAMES) do
                if not nameGroup[sn] then nameGroup[sn] = gr end
            end
        end
    end
    return nameGroup
end
function BT.ByName(id)
    local n = SpellName(id)
    if not n then return nil end
    return NameMap()[n]
end

-- 6.87.9.0 (Beta-Test: "Siegel des Furors vor dem Kampf aktiv - nichts; im
-- Kampf grau mit !"): der Abgleich suchte die Aura nur unter den Nummern
-- der Liste; Forever fuehrt dieses Siegel unter einer anderen - der Abgleich
-- nahm es darum weg. Jetzt auch ueber die Namen der eigenen Buffs (nur
-- ausserhalb des Kampfes, wie jeder Abgleich). Fuellt `found` je Gruppe.
local byNameFound = {}
local EMPTY = {}
-- BT.readable: wie viele eigene Buffs die Abfrage ueberhaupt nannte. Null
-- heisst "der Client sagt nichts" (gesperrt), nicht "alles weg".
BT.readable = 0
function BT.ScanAuraNames()
    for k in pairs(byNameFound) do byNameFound[k] = nil end
    BT.readable = 0
    local ua = _G.C_UnitAuras
    -- Ohne die Abfrage nach Index weiss niemand, ob der Client schweigt.
    if not (ua and ua.GetAuraDataByIndex) then BT.readable = nil return byNameFound end
    local map = NameMap()
    for i = 1, 40 do
        local ok, d = pcall(ua.GetAuraDataByIndex, "player", i, "HELPFUL")
        if not ok or type(d) ~= "table" then break end
        BT.readable = i
        local n, sid = K.Plain(d.name), K.Plain(d.spellId)
        local g = type(n) == "string" and map[n]
        if g and not byNameFound[g.key] then
            byNameFound[g.key] = d
            if type(sid) == "number" then BT.byId[sid] = BT.byId[sid] or g end
        end
    end
    return byNameFound
end

local function Opt(k) return K.Get(KEY, k) end
local function Now() return _G.GetTime and _G.GetTime() or 0 end

function BT.Groups(class) return BT.CLASSES[class or BT.class] or {} end

-- Nachschlagen aufbauen (einmal je Klasse).
function BT.SetClass(class)
    BT.class = class
    wipe(BT.byId) wipe(BT.consumers) wipe(BT.active) wipe(nameGroup)
    wipe(BT.procs) wipe(echoOf)
    for _, g in ipairs(BT.Groups(class)) do
        for _, id in ipairs(g.spells) do BT.byId[id] = g end
        for _, id in ipairs(g.procs or EMPTY) do BT.procs[id] = true end
        for _, id in ipairs(g.consumedBy or {}) do
            local list = BT.consumers[id] or {}
            list[#list + 1] = g
            BT.consumers[id] = list
        end
    end
end

-- Klar auf sich selbst gewirkt? true / false / nil (unbekannt).
function BT.SelfTarget()
    if not (_G.UnitExists and _G.UnitIsUnit and _G.UnitCanAssist) then return nil end
    local ex = _G.UnitExists("target")
    if K.IsSecret(ex) then return nil end
    if not ex then return true end
    local me = _G.UnitIsUnit("target", "player")
    if K.IsSecret(me) then return nil end
    if me then return true end
    local friend = _G.UnitCanAssist("player", "target")
    if K.IsSecret(friend) then return nil end
    return not friend
end

-- Ein Wirken. Gibt zurueck, was geschah ("secret", "start", "consume",
-- "off", nil = nicht verfolgt).
function BT.OnCast(spellID, now, fighting)
    local st = BT.stats
    st.casts = st.casts + 1
    if K.IsSecret(spellID) then
        st.secret = st.secret + 1
        if fighting then st.secretInCombat = st.secretInCombat + 1 end
        return "secret"
    end
    if fighting then st.plainInCombat = st.plainInCombat + 1 end
    if type(spellID) ~= "number" then return nil end
    if BT.procs[spellID] then st.procs = (st.procs or 0) + 1 return "proc" end
    now = now or Now()
    local result
    local eaten = BT.consumers[spellID]
    if eaten then
        for _, g in ipairs(eaten) do BT.active[g.key] = nil end
        result = "consume"
    end
    local g = BT.byId[spellID]
    -- 6.87.6.0 (Beta-Test: "Siegel des Furors geht noch nicht"): Forever
    -- wirkt manche Zauber unter einer anderen Nummer als Classic. Dann
    -- ueber den Namen des Zaubers (vom Client, einmal je Nummer gemerkt).
    if not g then
        g = BT.ByName(spellID)
        if not g then
            st.unknownLast = spellID
            return result
        end
        BT.byId[spellID] = g
        st.byName = (st.byName or 0) + 1
    end
    if g.others and not g.anyTarget and BT.SelfTarget() ~= true then
        st.notSelf = st.notSelf + 1
        return result
    end
    local cur = BT.active[g.key]
    if g.toggle and cur and cur.spell == spellID then
        BT.active[g.key] = nil
        return "off"
    end
    st.tracked = st.tracked + 1
    -- Mehrere gleichzeitig (Falken): zaehlen, solange der vorige laeuft.
    -- Mehrere gleichzeitig (Falken): je einer mit eigener Uhr. Der neue
    -- ersetzt den aeltesten, wenn schon alle Plaetze laufen.
    -- 1.0.6.26 (Bild: erster Falke 14 s, nach dem zweiten beide 17 s): das
    -- Spiel meldet eine Beschwoerung zweimal (Zauber und Beschwoerung mit
    -- demselben Namen). Eine Wiederholung binnen einer halben Sekunde ist
    -- derselbe Falke.
    if g.stack and cur and cur.start and now - cur.start < 0.5 then return "start" end
    local prevStart = cur and cur.duration and cur.start + cur.duration > now and cur.start or nil
    cur = cur or {}
    if g.stack then
        local old = cur.earlier or {}
        for i = #old, 1, -1 do
            if old[i] + g.duration <= now then table.remove(old, i) end
        end
        if prevStart then old[#old + 1] = prevStart end
        while #old > g.stack - 1 do table.remove(old, 1) end
        cur.earlier = old
    end
    cur.spell, cur.start = spellID, now
    cur.warned = nil
    cur.duration = (not g.variable) and g.duration or nil
    BT.active[g.key] = cur
    BT.last[g.key] = spellID
    return "start"
end

-- Abgelaufenes entfernen; Rest in Sekunden oder nil (ohne Uhr).
function BT.Remaining(key, now)
    local a = BT.active[key]
    if not a then return nil end
    if not a.duration then return nil end
    local left = a.start + a.duration - (now or Now())
    if left <= 0 then BT.active[key] = nil return nil end
    return left
end

-- 6.103.1.0: Zustand eines Zaubers nach der eigenen Uhr - "running",
-- "expired" (selbst gewirkt und abgelaufen) oder nil (weiss nicht).
function BT.ClockState(spellID, now)
    if type(spellID) ~= "number" then return nil end
    for _, g in ipairs(BT.Groups()) do
        for _, id in ipairs(g.spells or {}) do
            if id == spellID then
                if not g.duration or g.variable then return nil end
                if BT.active[g.key] then
                    BT.Remaining(g.key, now)      -- entfernt Abgelaufenes
                    -- Noch da (auch ohne lesbare Dauer): laeuft.
                    if BT.active[g.key] then return "running" end
                end
                return BT.last[g.key] and "expired" or nil
            end
        end
    end
    return nil
end

function BT.Expire(now)
    now = now or Now()
    for _, g in ipairs(BT.Groups()) do BT.Remaining(g.key, now) end
end

function BT.Clear() wipe(BT.active) end

-- Aura des Spielers zu einer ID: Tabelle, false (sicher nicht da) oder
-- nil (nicht lesbar - geheim oder ohne Schnittstelle).
function BT.Aura(id)
    local ua = _G.C_UnitAuras
    if not (ua and ua.GetPlayerAuraBySpellID) then return nil end
    local ok, a = pcall(ua.GetPlayerAuraBySpellID, id)
    if not ok or K.IsSecret(a) then return nil end
    if type(a) ~= "table" then return false end
    return a
end

-- Haupthand verzaubert? Rest in Sekunden, false oder nil (unbekannt).
function BT.MainHandEnchant()
    -- 1.1.10.0: nur Verzauberungen der Art "Imbue" (Schamanenbuff) - ein Oel
    -- daneben verlaengerte sonst die Uhr des Buffs.
    local R = WeintCodex.UIReminders
    if R and R.WeaponHas then
        local has, ms = R.WeaponHas("main", "imbue")
        if type(has) == "nil" or K.IsSecret(ms) then return nil end
        if not has then return false end
        return type(ms) == "number" and ms / 1000 or nil
    end
    if not _G.GetWeaponEnchantInfo then return nil end
    local ok, has, ms = pcall(_G.GetWeaponEnchantInfo)
    if not ok or K.IsSecret(has) or K.IsSecret(ms) then return nil end
    if not has then return false end
    return type(ms) == "number" and ms / 1000 or nil
end

-- Abgleich ausserhalb des Kampfes. Im Kampf: nichts (keine Auskunft ist
-- nicht "weg").
function BT.Reconcile(now, fighting)
    if fighting then return false end
    now = now or Now()
    local st = BT.stats
    local named = BT.ScanAuraNames()
    for _, g in ipairs(BT.Groups()) do
        local a = BT.active[g.key]
        if g.noAura then
            -- nur die eigene Uhr
        elseif g.weapon then
            local left = BT.MainHandEnchant()
            if left == false then
                if a then BT.active[g.key] = nil st.removed = st.removed + 1 end
            elseif type(left) == "number" and a then
                a.start, a.duration = now, left
                st.reconciled = st.reconciled + 1
            end
        else
            local seen, seenId, unknown = nil, nil, false
            if named[g.key] then
                seen, seenId = named[g.key], K.Plain(named[g.key].spellId)
                if type(seenId) ~= "number" then seenId = a and a.spell or g.spells[1] end
            end
            for _, id in ipairs(seen and EMPTY or g.spells) do
                local aura = BT.Aura(id)
                if aura == nil then unknown = true
                elseif aura then seen, seenId = aura, id break end
            end
            if seen then
                local d, e = K.Plain(seen.duration), K.Plain(seen.expirationTime)
                if not a then a = {} st.found = st.found + 1 end
                a.spell = seenId
                if type(d) == "number" and type(e) == "number" and d > 0 then
                    a.start, a.duration = e - d, d
                elseif g.variable or not g.duration then
                    -- Aura ohne lesbare Dauer: "laeuft"/"an", nie geraten.
                    a.start, a.duration = a.start or now, nil
                else
                    a.start = a.start or now
                    a.duration = a.duration or g.duration
                end
                BT.active[g.key] = a
                if a.spell then BT.last[g.key] = a.spell end
                st.reconciled = st.reconciled + 1
            elseif a and not unknown and BT.readable ~= 0 then
                -- 1.0.8.0 (Meldung: "Mal der Wildnis fehlt" in jedem Kampf,
                -- obwohl er da war): direkt nach dem Kampf nennt der Client
                -- noch keine Auren - die Abfrage sagt "nichts", nicht
                -- "geheim". Das nahm die Uhr weg, und im naechsten Kampf
                -- hiess es "abgelaufen". Weg nur, wenn der Client ueberhaupt
                -- Buffs nennt und dieser nicht darunter ist.
                BT.active[g.key] = nil
                st.removed = st.removed + 1
            end
        end
    end
    return true
end

-- Hat der Charakter einen Zauber der Gruppe? (Erinnerungen fragen den
-- Client; "weiss nicht" zaehlt nicht als gelernt - kein geratenes "fehlt".)
function BT.Learned(g)
    local R = WeintCodex.UIReminders
    if not (R and R.Learned) then return false end
    return R.Learned({ any = g.spells }) == true
end

-- Was die Reihe zeigt: Liste von { group, state = "time"|"on"|"runs"|"missing", left }.
-- Eintraege aus einem Vorrat (je Gruppe einer) - der Takt legt nichts neu an.
local entries, pool = {}, {}
BT.last = BT.last or {}     -- [Gruppe] = zuletzt gewirkter Zauber (fuer "fehlt")
local function Put(g, spell, state, left)
    local n = #entries + 1
    local e = pool[n] or {}
    pool[n] = e
    e.group, e.spell, e.state, e.left, e.start = g, spell, state, left, nil
    entries[n] = e
end
-- own: true = nur Gruppen mit eigener Reihe (Falken), sonst alle anderen.
-- Der Abklingzeitmanager fragt ohne own: Beschwoerungen bleiben draussen.
function BT.Entries(now, fighting, showMissing, sample, own)
    for i = #entries, 1, -1 do entries[i] = nil end
    now = now or Now()
    for _, g in ipairs(BT.Groups()) do
      -- 1.0.7.0: Beschwoerungen (Falken) nur mit Schalter summonTimes (ab Werk aus).
      if (g.ownRow and true or false) == (own and true or false) and (not g.ownRow or sample or Opt("summonTimes"))
         and (sample or GOpt(g, "show") ~= false) then
        local left = BT.Remaining(g.key, now)
        local a = BT.active[g.key]
        if a then
            -- Fruehere, noch laufende (Falken) zuerst, jeder mit eigener Uhr.
            if a.earlier and left then
                for _, st0 in ipairs(a.earlier) do
                    local l0 = st0 + a.duration - now
                    if l0 > 0 then
                        Put(g, a.spell, "time", l0)
                        entries[#entries].start = st0
                    end
                end
            end
            Put(g, a.spell, left and "time" or (g.variable and "runs") or "on", left)
        elseif fighting and showMissing and g.remind and BT.Learned(g) then
            -- 6.87.2.0 (Beta-Test mit Bild: nach Richturteil ein weisses
            -- Feld mit "!"): Rang 1 des Siegels hat der Charakter oft gar
            -- nicht, das Spiel liefert dafuer kein Bild. Jetzt das zuletzt
            -- gewirkte Siegel der Gruppe, grau mit "!".
            Put(g, BT.last[g.key] or g.spells[1], "missing", nil)
        elseif sample then
            Put(g, g.spells[1], "on", nil)
        end
      end
    end
    return entries
end

--------------------------------------------------
-- Anzeige
--------------------------------------------------

local row
BT.fighting = false
-- 1.0.8.0: wie R.Fighting - das Ereignis gilt nur kurz, danach die Sperre
-- (ein verpasstes PLAYER_REGEN_ENABLED liess den Abgleich sonst ruhen).
function BT.Fighting()
    if K.InCombat() then return true end
    if not BT.fighting then return false end
    local now = K.Plain(Now())
    if BT.fightingAt and type(now) == "number" and now - BT.fightingAt >= 3 then BT.fighting = false return false end
    return true
end

local function Texture(id)
    local cs = _G.C_Spell
    if cs and cs.GetSpellTexture then
        local ok, t = pcall(cs.GetSpellTexture, id)
        if ok and not K.IsSecret(t) and t then return t end
    end
    if _G.GetSpellTexture then
        local ok, t = pcall(_G.GetSpellTexture, id)
        if ok and not K.IsSecret(t) and t then return t end
    end
    return 134400   -- Fragezeichen des Spiels
end

local function Icon(parent)
    local b = CreateFrame("Frame", nil, parent)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints(b)
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    b.cd:SetAllPoints(b)
    if b.cd.SetDrawEdge then b.cd:SetDrawEdge(false) end
    if b.cd.SetReverse then b.cd:SetReverse(true) end
    -- 1.0.7.10 (Bilder: Falke mit zwei Zahlen, "1"/"12", "17"/"18", "9"/"9"):
    -- die Uhr zeigte ihre eigene Zahl UND unsere Sekunden darunter. Die Zahl
    -- der Uhr ist immer aus; die Sekunden sind die eine Zahl.
    if b.cd.SetHideCountdownNumbers then b.cd:SetHideCountdownNumbers(true) end
    local top = CreateFrame("Frame", nil, b)
    top:SetAllPoints(b)
    top:SetFrameLevel((b.cd:GetFrameLevel() or 1) + 2)
    K.Border(top, 1, 0, 0, 0, 1, "OVERLAY")
    b.state = K.NewText(top, 10)
    b.state:SetPoint("BOTTOM", b, "BOTTOM", 0, 2)
    b.mark = K.NewText(top, 16)
    b.mark:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.mark:SetTextColor(unpack(C.warning))
    b:Hide()
    return b
end

--------------------------------------------------
-- Stapel des Echos am Siegel (1.1.38.0)
--------------------------------------------------
-- Die Zahl der Stapel ist im Kampf geheim. Darum liegt je Echo ein Behaelter
-- des Spiels (ui/auras.lua, countOnly) ueber dem Symbol; das Spiel schreibt
-- die Zahl und zeigt ab drei Stapeln Rand und Schein. WeintCodex waehlt nur,
-- WELCHER sichtbar ist - der des laufenden Siegels, das es aus dem Wirken
-- kennt. Nach dem Wechsel ist die Zahl also weg, bis neue Stapel kommen.
-- Gebaut wird nie im Kampf, im Kampf nur Deckkraft und Lage unseres Rahmens.
BT.ECHO_FULL = 3
local marks = setmetatable({}, { __mode = "k" })   -- [Reihe] = Rahmen
BT.echoMarks = marks

function BT.EchoGroup()
    for _, g in ipairs(BT.Groups()) do if g.echoes then return g end end
    return nil
end

-- Echo-Aura zu einem Siegel (jeder Rang, sonst ueber den Namen) oder nil.
function BT.EchoFor(g, id)
    if not (g and g.echoes) or type(id) ~= "number" then return nil end
    local known = echoOf[id]
    if known ~= nil then return known or nil end
    for _, e in ipairs(g.echoes) do
        for _, x in ipairs(e.ids) do if x == id then echoOf[id] = e.aura return e.aura end end
    end
    local name = SpellName(id)
    if not name then return nil end
    for _, e in ipairs(g.echoes) do
        if SpellName(e.ids[1]) == name then echoOf[id] = e.aura return e.aura end
    end
    echoOf[id] = false
    return nil
end

-- Echo des laufenden Siegels oder nil.
function BT.ActiveEcho()
    local g = BT.EchoGroup()
    local a = g and BT.active[g.key]
    if not a or not BT.Remaining(g.key) then return nil end
    return BT.EchoFor(g, a.spell)
end

local function EchoOpts(aura, size, level)
    return { filter = "HELPFUL", max = 1, size = size, spacing = 0, spells = { [aura] = true },
             countOnly = true, fullAt = BT.ECHO_FULL, glowLevel = level }
end

-- icon: das Symbol des laufenden Siegels in dieser Reihe, nil = keins.
function BT.DrawEcho(row, icon, aura, size)
    local m = marks[row]
    if Opt("echoStacks") == false then icon = nil end
    if not m then
        local g = BT.EchoGroup()
        local A = WeintCodex.UIAuras
        if not (g and A) or Opt("echoStacks") == false or K.InCombat() then return end
        m = CreateFrame("Frame", nil, row)
        local level = row:GetFrameLevel() or 1
        m:SetFrameLevel(level + 8)
        m:SetSize(size, size)
        m:SetPoint("CENTER", row, "CENTER", 0, 0)
        m.size, m.level, m.fields = size, level, {}
        for _, e in ipairs(g.echoes) do
            local h = CreateFrame("Frame", nil, m)
            h:SetAllPoints(m)
            h:SetAlpha(0)
            h.auras = A.Create(h, EchoOpts(e.aura, size, level))
            h.auras:SetPoint("BOTTOMLEFT", h, "BOTTOMLEFT", 0, 0)
            h.auras:SetUnit("player")
            m.fields[e.aura] = h
        end
        marks[row] = m
    end
    if m.size ~= size and not K.InCombat() then
        m.size = size
        m:SetSize(size, size)
        for id, h in pairs(m.fields) do h.auras:ApplyLayout(EchoOpts(id, size, m.level)) end
    end
    if icon and m.icon ~= icon then
        if K.InCombat() and m.IsProtected and K.Bool(m:IsProtected()) then
            icon = nil   -- nicht versetzbar: lieber keine Zahl als am falschen Symbol
        else
            m.icon = icon
            m:ClearAllPoints()
            m:SetPoint("CENTER", icon, "CENTER", 0, 0)
        end
    end
    local want = icon and aura or nil
    if m.want ~= want then
        m.want = want
        for id, h in pairs(m.fields) do h:SetAlpha(id == want and 1 or 0) end
    end
end

local row2
local function Draw(row, own)
    -- Der eigene Abklingzeitmanager zeigt dieselben Buffs in seiner Reihe
    -- (nicht die Beschwoerungen der eigenen Reihe).
    local OC = WeintCodex.UIOwnCooldowns
    if not own and OC and OC.OwnsBuffs and OC.OwnsBuffs() and not row._unlock then
        for _, b in ipairs(row.icons) do b:Hide() end
        row:SetSize(28, 28)
        if marks[row] then BT.DrawEcho(row, nil, nil, marks[row].size) end
        return
    end
    local on = Opt("castTimes") ~= false
    -- Im Gestaltungsmodus zeigt jede Gruppe ein Symbol (wo die Reihe steht).
    local list = BT.Entries(Now(), BT.Fighting(), Opt("castMissing") ~= false, row._unlock, own)
    if not on and not row._unlock then for i = #list, 1, -1 do list[i] = nil end end
    local s = tonumber(Opt("castSize")) or 28
    local gap = 4
    for i = #row.icons + 1, #list do row.icons[i] = Icon(row) end
    row:SetSize(math.max(s, #list * s + math.max(0, #list - 1) * gap), s)
    local R = WeintCodex.UIReminders
    row:SetAlpha(R and R.Alpha and R.Alpha() or 1)
    local echoIcon, echo
    for i, b in ipairs(row.icons) do
        local e = list[i]
        if e then
            b:SetSize(s, s)
            b:ClearAllPoints()
            b:SetPoint("LEFT", row, "LEFT", (i - 1) * (s + gap), 0)
            b.icon:SetTexture(Texture(e.spell))
            local a = BT.active[e.group.key]
            if e.state == "time" and a then
                b.cd:SetCooldown(e.start or a.start, a.duration)
            else
                b.cd:Clear()
            end
            b.icon:SetDesaturated(e.state == "missing")
            b.mark:SetText(e.state == "missing" and "!" or "")
            local g = e.group
            -- Wie der Abklingzeitmanager: "Restzeit in Zahlen" gilt auch hier.
            local OCm = WeintCodex.UIOwnCooldowns
            local numbers = not (OCm and OCm.Get) or OCm.Get("numbers") and true or false
            if b.cd.GetCountdownFontString then
                local okF, fs = pcall(b.cd.GetCountdownFontString, b.cd)
                if okF and type(fs) == "table" and fs.SetAlpha then fs:SetAlpha(0) end
            end
            if e.state == "time" and g.showLeft and e.left and numbers then
                b.state:SetText(string.format("%d", math.ceil(e.left)))
            elseif e.state == "time" then
                b.state:SetText("")
            else
                b.state:SetText(e.state == "on" and "an" or e.state == "runs" and "läuft" or "")
            end
            if g.echoes and e.state == "time" then echo = BT.EchoFor(g, e.spell) echoIcon = echo and b end
            b:Show()
        else
            b:Hide()
        end
    end
    if not own and on then BT.DrawEcho(row, echoIcon, echo, s)
    elseif marks[row] then BT.DrawEcho(row, nil, nil, s) end
end

function BT.Update()
    if row then Draw(row, false) end
    if row2 then Draw(row2, true) end
end

-- Vorwarnung je Gruppe: einmal je Wirken, wenn die Restzeit die Schwelle
-- erreicht (0 = beim Ablauf). Gibt die Zahl der Meldungen zurueck.
function BT.Alert(g, left)
    local snd = GOpt(g, "snd")
    local FA = WeintCodex.UIFireAlarm
    if type(snd) == "string" and snd ~= "none" and FA and FA.PlayKey then pcall(FA.PlayKey, snd, "Master") end
    if GOpt(g, "big") and _G.RaidNotice_AddMessage and _G.RaidWarningFrame then
        local text = (left and left >= 1) and (g.label .. " läuft in " .. math.ceil(left) .. " s ab")
            or (g.label .. " ist abgelaufen")
        local col = C.warning
        pcall(_G.RaidNotice_AddMessage, _G.RaidWarningFrame, text, { r = col[1], g = col[2], b = col[3] })
    end
end
function BT.CheckAlerts(now)
    now = now or Now()
    local n = 0
    for _, g in ipairs(BT.Groups()) do
        local a = BT.active[g.key]
        if a and a.duration and BT.Timed(g) and GOpt(g, "show") ~= false
           and (GOpt(g, "snd") ~= "none" or GOpt(g, "big")) then
            local left = a.start + a.duration - now
            local at = tonumber(GOpt(g, "warn")) or 0
            if left > at + 1 then
                a.warned = nil
            elseif not a.warned and left <= at then
                a.warned = true
                BT.Alert(g, left)
                n = n + 1
            end
        end
    end
    return n
end

-- Ein ruhiger Takt (eine Sekunde): Ablauf und Abgleich. Keine Tabelle,
-- keine Closure je Lauf.
local acc = 0
local function Tick(_, el)
    acc = acc + (el or 0)
    if acc < 1 then return end
    acc = 0
    -- 1.0.5.68: laeuft dabei ein Buff ab, die Erinnerungen gleich neu
    -- pruefen - im Kampf kommt sonst kein Ereignis, das es taete.
    BT.CheckAlerts()
    local before = 0
    for _ in pairs(BT.active) do before = before + 1 end
    BT.Expire()
    local after = 0
    for _ in pairs(BT.active) do after = after + 1 end
    if after < before then
        local R = WeintCodex.UIReminders
        if R and R.Schedule then pcall(R.Schedule, true, false, false) end
    end
    BT.Update()
end

local function OnEvent(_, event, unit, _, spellID)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if K.IsSecret(unit) or unit ~= "player" then return end
        BT.OnCast(spellID, Now(), BT.Fighting())
    elseif event == "PLAYER_REGEN_DISABLED" then
        BT.fighting, BT.fightingAt = true, K.Plain(Now())
    elseif event == "PLAYER_REGEN_ENABLED" then
        BT.fighting = false
        BT.Reconcile(Now(), false)
        -- Die Auren kommen oft erst einen Augenblick nach dem Kampf zurueck.
        if _G.C_Timer and _G.C_Timer.After then
            _G.C_Timer.After(1.5, function()
                if BT.Fighting() then return end
                BT.Reconcile(Now(), false)
                BT.Update()
                local R = WeintCodex.UIReminders
                if R and R.Schedule then pcall(R.Schedule, true, false, false) end
            end)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        BT.fighting = false
        BT.Reconcile(Now(), BT.Fighting())
    elseif event == "PLAYER_DEAD" then
        BT.Clear()
    elseif event == "UNIT_AURA" or event == "UNIT_INVENTORY_CHANGED" then
        if K.IsSecret(unit) or unit ~= "player" then return end
        BT.Reconcile(Now(), BT.Fighting())
    else
        BT.Reconcile(Now(), BT.Fighting())
    end
    BT.Update()
end

function BT.Enable()
    if row then return end
    local class
    if _G.UnitClass then
        local _, c = _G.UnitClass("player")
        class = K.Plain(c)
    end
    BT.SetClass(class)
    row = CreateFrame("Frame", "WeintCodexBuffTimes", UIParent)
    row:SetSize(28, 28)
    row.icons = {}
    row.WCShowForUnlock = function(self, on) self._unlock = on and true or nil BT.Update() end
    K.RegisterMover(row, "bufftimes", "Buffzeiten", K.Layout("bufftimes"))
    -- 1.0.6.26 (Wunsch: Laufzeiten vom Aspekt abkoppeln): Beschwoerungen
    -- (Falken) in einer eigenen, eigens verschiebbaren Reihe.
    row2 = CreateFrame("Frame", "WeintCodexSummonTimes", UIParent)
    row2:SetSize(28, 28)
    row2.icons = {}
    row2.WCShowForUnlock = function(self, on) self._unlock = on and true or nil BT.Update() end
    K.RegisterMover(row2, "summontimes", "Beschwörungen", K.Layout("summontimes"))
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
        "PLAYER_DEAD", "UNIT_AURA", "UNIT_INVENTORY_CHANGED", "PLAYER_ENTERING_WORLD" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    ev:SetScript("OnEvent", K.Measured("Buffzeiten", OnEvent))
    ev:SetScript("OnUpdate", K.Measured("Buffzeiten", Tick))
    BT.Reconcile(Now(), K.InCombat())
    BT.Update()
end

-- Zeilen fuer /wcui pruefen.
function BT.StatusLines()
    local s = BT.stats
    local out = {}
    out[#out + 1] = string.format("Klasse %s: %d Gruppen", tostring(BT.class or "unbekannt"), #BT.Groups())
    out[#out + 1] = string.format("Zauber gesehen: %d, verfolgt: %d, nicht sicher auf dich: %d",
        s.casts, s.tracked, s.notSelf)
    local secret
    if s.secretInCombat > 0 then secret = "ja (" .. s.secretInCombat .. "×)"
    elseif s.plainInCombat > 0 then secret = "nein (" .. s.plainInCombat .. " offen gelesen)"
    else secret = "ungemessen – einmal im Kampf zaubern" end
    out[#out + 1] = "Zauber-ID im Kampf geheim: " .. secret
    out[#out + 1] = string.format("Abgleich mit Auren: %d, gefunden: %d, entfernt: %d",
        s.reconciled, s.found, s.removed)
    if s.procs then out[#out + 1] = "Treffer mit dem Namen des Zaubers übergangen: " .. s.procs end
    local g = BT.EchoGroup()
    if g then
        local n = 0
        for _ in pairs(marks) do n = n + 1 end
        out[#out + 1] = string.format("Stapel am Siegel: %s · Reihen: %d · laufendes Echo: %s",
            Opt("echoStacks") ~= false and "an" or "aus", n, tostring(BT.ActiveEcho() or "–"))
    end
    out[#out + 1] = string.format("Über den Namen erkannt: %d · zuletzt unbekannter Zauber: %s",
        s.byName or 0, tostring(s.unknownLast or "–"))
    return out
end

function BT.BuildPage(B)
    B:Section("Buffzeiten aus Zaubern", "Eigene Buffs mit fester Dauer – Siegel, Aspekte, Rüstungen, Schilde – zeigt WeintCodex aus deinem Zauber, auch im Kampf, wo der Client die Aura nicht herausgibt. Dauern aus Classic; außerhalb des Kampfes wird mit der echten Aura abgeglichen.")
    B:Row({ type = "toggle", label = "Buffzeiten zeigen", key = "castTimes" },
          { type = "toggle", label = "Fehlt im Kampf zeigen", key = "castMissing",
            disabled = function() return Opt("castTimes") == false end,
            description = "Im Kampf grau mit „!“, wenn z. B. kein Siegel aktiv ist – nur für Zauber, die du gelernt hast." })
    B:Row({ type = "slider", label = "Größe", key = "castSize", min = 20, max = 56, step = 2,
            format = function(v) return string.format("%d px", v) end },
          { type = "toggle", label = "Beschwörungen (Falken)", key = "summonTimes",
            description = "Jäger: jeder Falke mit seinen Sekunden, in eigener Reihe („Beschwörungen“ im Gestaltungsmodus)." })
    B:Note("Verschieben im Gestaltungsmodus. Dauer unbekannt (Zerhäckseln): „läuft“ ohne Uhr; ohne Dauer (Aspekt, Gestalt): „an“.")
    -- Je Buff der eigenen Klasse (1.0.7.63).
    local class = BT.class
    if not class and _G.UnitClass then
        local _, c = _G.UnitClass("player")
        class = K.Plain(c)
    end
    local list = BT.Groups(class)
    if #list == 0 then return end
    B:Section("Je Buff", "Für jeden Buff deiner Klasse einzeln: zeigen, wann gewarnt wird, mit welchem Ton (Liste von „Raus da!“) und ob groß auf dem Bildschirm.")
    local FA = WeintCodex.UIFireAlarm
    local sounds = FA and FA.Items and FA.Items(true) or { { value = "none", text = "Kein Ton" } }
    for _, g in ipairs(list) do
        local function off() return Opt("castTimes") == false or GOpt(g, "show") == false end
        if BT.Timed(g) then
            B:Row({ type = "toggle", label = g.label .. " zeigen", key = BT.GroupKey(g, "show") },
                  { type = "slider", label = "Warnen vor Ablauf", key = BT.GroupKey(g, "warn"),
                    min = 0, max = g.warnMax or 60, step = 5, disabled = off,
                    format = function(v) return v == 0 and "beim Ablauf" or string.format("%d s vorher", v) end })
            local items = sounds
            local same = g.defaults and type(g.defaults.snd) == "string" and g.defaults.snd:sub(1, 5) == "same:" and g.defaults.snd or nil
            if same then
                local label
                for _, g2 in ipairs(list) do if g2.key == same:sub(6) then label = g2.label end end
                items = { { value = same, text = "Wie " .. (label or "andere") } }
                for _, it in ipairs(sounds) do items[#items + 1] = it end
            end
            B:Row({ type = "dropdown", label = "Ton", key = BT.GroupKey(g, "snd"), items = items, disabled = off },
                  { type = "toggle", label = "Groß auf dem Bildschirm", key = BT.GroupKey(g, "big"), disabled = off })
        else
            B:Row({ type = "toggle", label = g.label .. " zeigen", key = BT.GroupKey(g, "show"),
                    description = "Ohne feste Dauer – keine Warnung vor dem Ablauf." })
        end
        if g.echoes then
            B:Row({ type = "toggle", label = "Stapel am Siegel zeigen", key = "echoStacks",
                    description = "Mit dem Talent, das Kopien deines Siegels sammelt: die Zahl steht am Symbol, bei 3 leuchtet es – Zeit, das Siegel zu wechseln." })
        end
    end
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/bufftimes.lua", function() return { nameGroup = nameGroup, EMPTY_NAMES = EMPTY_NAMES, byNameFound = byNameFound, EMPTY = EMPTY } end)
