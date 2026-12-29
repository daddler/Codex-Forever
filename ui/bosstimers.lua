--------------------------------------------------
-- WeintCodex :: Vorhersage aus den Kampfskripten (1.1.1.0)
--------------------------------------------------
-- Spieler: "Der Boss ist doch geskriptet - kann man das nicht messen, damit
-- der Mod eine Vorhersage macht, wenn man am Boss steht?"
--
-- Gemessen im Verlies (1.1.1.0): in Dungeons gibt das Spiel Name und Zeit der
-- Bosszauber geheim heraus - selbst lernen geht dort nicht. Die Bosse der
-- alten Dungeons laufen aber nach festen Skripten: "erster Einsatz nach 5-20 s,
-- dann alle 5-20 s", "unter 30 % Leben: Wutanfall". data/boss_timers_classic.lua
-- traegt diese Zeiten (erzeugt, Art `classic`, nur Zauber, die der Boss in
-- Forever laut Client noch hat).
--
-- Leisten zaehlen bis zum fruehesten Einsatz ("~"), dann "moeglich" bis zum
-- spaetesten. Wirkt der Boss in diesem Fenster einen Zauber - auch mit
-- geheimem Namen, das Ereignis selbst kommt -, und passt genau eine
-- Faehigkeit ins Fenster, gilt sie als gewirkt: das naechste Fenster rechnet
-- ab jetzt. Ohne Beobachtung wird das Fenster nur breiter, nie geraten enger.
-- Eigene Messung (SavedData.bossLearn) geht vor: steht eine Leiste fuer
-- denselben Zauber schon, bleibt sie.
--
-- 1.1.2.0: Schlachtzuege. data/boss_timers_live.lua traegt im Live-Spiel
-- gemessene Zeiten (`community`) und geht dem Classic-Bestand vor. Dazu
-- drei Formen: Folgezauber ("after": nach dem Ausloeser), feste Zeitpunkte
-- ab Pull ("seq") und `sync` - Raidbosse wirken viele Zauber mit geheimem
-- Namen; ein offenes Fenster darf dort nur ein Kanalisieren fangen
-- ("channel") oder gar keinen geheimen Zauber (false), sonst setzte jeder
-- Schlag die Uhr zurueck.
--
-- 1.1.3.0: data/boss_timers_logs.lua - Zeiten aus Kampfaufzeichnungen von
-- Spielern (erzeugt, `community`), fuer Raid- und Dungeonbosse. Reihenfolge:
-- von Hand (boss_timers_live) vor gemessen (boss_timers_logs) vor Classic;
-- hat ein Boss beides, ergaenzt die Messung die Zauber, die von Hand fehlen.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIBossTimers = {}

local BT = WeintCodex.UIBossTimers
local K = WeintCodex.UIKit
local Plain = K.Plain

BT.SLACK = 1.5          -- s: so weit ausserhalb des Fensters zaehlt ein Zauber noch
-- 1.1.13.0 (Meldung: "die Faehigkeiten kommen, aber nach den ersten kommt
-- nichts mehr"): 162 Zeilen des Bestands haben ein Fenster unter 0,5 s
-- (frueh = spaet, z. B. "nach 30 s, dann alle 40 s"). Die "~"-Leiste endet
-- genau dort - die Fensterleiste hatte keine Zeit mehr, und nur deren Ende
-- rechnete das naechste Fenster. Ohne offen gemeldeten Zauber (in Dungeons
-- und Raids meist geheim) riss die Kette nach dem ersten Einsatz ab.
-- Jetzt: ein so schmales Fenster steht kurz auf "jetzt", ein verpasstes
-- Fenster rechnet sofort weiter.
BT.MIN_WINDOW = 1.5     -- s: so lange steht ein schmales Fenster mindestens
BT.NARROW = 0.5         -- s: schmaler ist "zu einem festen Zeitpunkt"
BT.DEDUP = 2            -- s: Start und Erfolg desselben Zaubers einmal
BT.state = {}           -- Faehigkeiten dieses Kampfes
BT.parked = {}          -- Faehigkeiten, fuer die eine eigene Messung laeuft (BT.Resume)
BT.follow = {}          -- Ausloeser-Zauber -> { { Zauber, frueh, spaet }, ... }
BT.stats = { started = 0, synced = 0, unmatched = 0, skipped = 0 }

local function Now() return _G.GetTime() end

local function SpellName(id)
    if _G.C_Spell and _G.C_Spell.GetSpellName then
        local ok, n = pcall(_G.C_Spell.GetSpellName, id)
        n = ok and Plain(n) or nil
        if type(n) == "string" and n ~= "" then return n end
    end
    if _G.GetSpellInfo then
        local ok, n = pcall(_G.GetSpellInfo, id)
        n = ok and Plain(n) or nil
        if type(n) == "string" and n ~= "" then return n end
    end
    return nil
end

local function SpellIcon(id)
    if _G.C_Spell and _G.C_Spell.GetSpellTexture then
        local ok, i = pcall(_G.C_Spell.GetSpellTexture, id)
        i = ok and Plain(i) or nil
        if type(i) == "number" or type(i) == "string" then return i end
    end
    return nil
end

BT.SpellName, BT.SpellIcon = SpellName, SpellIcon
BT.merged = {}

function BT.Of(codex)
    if type(codex) ~= "table" or not codex.dungeon or not codex.boss then return nil end
    local k = codex.dungeon .. "/" .. codex.boss
    local live, logs = WeintCodex.BossTimersLive, WeintCodex.BossTimersLogs
    local hand = type(live) == "table" and live[k] or nil
    local meas = type(logs) == "table" and logs[k] or nil
    if hand or meas then
        -- Von Hand geht vor (kennt Folgezauber, feste Zeitpunkte, Kanalisieren);
        -- gemessen ergaenzt nur Zauber, die dort fehlen. Lebensschwellen aus
        -- Classic bleiben: eine Zeit ab Pull fuer einen Zauber, den der Boss bei
        -- x % Leben wirkt, haengt am Schaden der Gruppe, nicht an einer Uhr.
        -- Einmal je Boss gebaut.
        local m = BT.merged[k]
        if not m then
            local classic = type(WeintCodex.BossTimers) == "table" and WeintCodex.BossTimers[k] or nil
            local hp = {}
            for _, e in ipairs(classic or {}) do if e[2] == "hp" then hp[e[1]] = e end end
            m = {}
            local have = {}
            for _, e in ipairs(hand or {}) do
                m[#m + 1] = e
                have[e[1]] = true
                if e.same then have[e.same] = true end
            end
            for _, e in ipairs(meas or {}) do
                if not have[e[1]] then m[#m + 1] = hp[e[1]] or e have[e[1]] = true end
            end
            for _, e in ipairs(classic or {}) do
                if e[2] == "hp" and not have[e[1]] then m[#m + 1] = e have[e[1]] = true end
            end
            BT.merged[k] = m
        end
        return m, "live"
    end
    local all = WeintCodex.BossTimers
    if type(all) ~= "table" then return nil end
    return all[k], "classic"
end

-- 1.1.8.0: was der Spieler je Faehigkeit eingestellt hat (Seite "Bosse"):
-- aus, Ton vorher, Vorwarnung, Herunterzaehlen, grosse Warnung.
function BT.Prefs(name)
    local BM = WeintCodex.UIBossMod
    local store = BM and BM.LearnStore and BM.LearnStore()
    local rec = type(store) == "table" and store[name]
    local e = type(rec) == "table" and type(rec.edit) == "table" and rec.edit or nil
    return e
end
local function Apply(a, e)
    if e then a.sound, a.soon, a.count, a.warn = e.sound, e.soon, e.count, e.warn end
    return a
end

-- 1.1.35.0: Abstand bis zum naechsten Einsatz. `gaps` wechselt der Reihe nach
-- ab (Del'lynar wirkt seine Kugeln paarweise), sonst immer derselbe. Der
-- Zaehler laeuft auch bei verpassten Einsaetzen weiter.
local function Gap(a)
    local g = a.gaps
    if not g then return a.rlo, a.rhi end
    local e = g[a.gi]
    a.gi = a.gi % #g + 1
    return e[1], e[2]
end

local Show
-- Das Fenster ist vorbei (gesehen oder nicht): das naechste rechnen.
local function Advance(a)
    -- Feste Zeitpunkte: der naechste, gesehen oder nicht.
    if a.seq then
        a.idx = a.idx + 1
        local t = a.seq[a.idx]
        if t then a.lo, a.hi = a.t0 + t, a.t0 + t + a.spread Show(a) end
        return
    end
    -- Nicht gesehen: wiederholt er, liegt das naechste Fenster
    -- zwischen "frueh nach dem fruehesten" und "spaet nach dem spaetesten".
    if a.rlo > 0 then
        local lo, hi = Gap(a)
        a.lo, a.hi = a.lo + lo, a.hi + hi
        Show(a)
    end
end
BT.Advance = Advance

-- Leiste fuer eine Faehigkeit: vor dem Fenster bis zum fruehesten Einsatz,
-- im Fenster "moeglich" bis zum spaetesten.
Show = function(a)
    local BM = WeintCodex.UIBossMod
    if not (BM and BM.fight) or BT.state[a.name] ~= a then return end
    local now = Now()
    local key = "nx" .. a.name
    if a.lo > now then
        local t = BM.Start(key, "~ " .. BM.Tagged(a.name, a.id), a.lo - now, a.icon, "textMuted")
        t.soon, t.learned, t.classic = true, true, true
        t.sound, t.soonSecs = a.sound, a.soon
        t.count = BM.Counts and BM.Counts(a.count) or nil
        local v = t._v
        t.onEnd = function() if t._v == v then Show(a) end end
        return
    end
    -- Schmales Fenster, gerade erreicht: kurz "jetzt" statt gar nichts.
    local narrow = a.hi - a.lo < BT.NARROW
    local hi = a.hi
    if hi - now < BT.MIN_WINDOW and now - a.lo < BT.MIN_WINDOW then hi = now + BT.MIN_WINDOW end
    if hi <= now then
        -- Verpasst (Ruckler, Leiste nicht sichtbar): gleich weiter.
        BT.stats.skipped = BT.stats.skipped + 1
        Advance(a)
        return
    end
    local t = BM.Start(key, BM.Tagged(a.name, a.id) .. (narrow and " – jetzt" or " – jederzeit"), hi - now, a.icon, "gold")
    t.classic = true
    -- Grosse Warnung: in Dungeons nennt das Spiel den Zauber oft nicht -
    -- dann warnt das Fenster der Vorhersage ("~").
    if a.warn and a.warnedAt ~= a.lo and BM.Warn then
        a.warnedAt = a.lo
        BM.Warn("~ " .. BM.Tagged(a.name, a.id), a.icon)
    end
    local v = t._v
    t.onEnd = function()
        if t._v ~= v then return end
        Advance(a)
    end
end

-- Zum Pull: Leisten aus dem Bestand, wo keine eigene Messung steht.
function BT.Start()
    local BM = WeintCodex.UIBossMod
    for k in pairs(BT.state) do BT.state[k] = nil end
    for k in pairs(BT.follow) do BT.follow[k] = nil end
    for k in pairs(BT.parked) do BT.parked[k] = nil end
    local f = BM and BM.fight
    if not (f and BM.Opt("bossLearn")) then return 0 end
    local list, kind = BT.Of(f.codex)
    if not list then return 0 end
    local n = 0
    local t0 = f.start or Now()
    local watched = {}
    for _, w in ipairs(BM.watch or {}) do if w.spell then watched[w.spell] = true end end
    -- 1.1.39.3: zwei Zaubernummern mit demselben Namen (Umbrinoth: Hoellischer
    -- Schlitzer 1295903 und 1295687) sind fuer den Spieler EINE Faehigkeit und
    -- eine Leiste. Die erste gilt - von Hand steht vor gemessen. Vorher
    -- ueberschrieb die spaetere sie. Mehrere Lebensschwellen bleiben erlaubt.
    local taken = {}
    for _, e in ipairs(list) do
        local name = SpellName(e[1])
        if name and taken[name] and e[2] ~= "hp" then name = nil end
        if name then taken[name] = true end
        local pref = name and BT.Prefs(name)
        local own = name and BM.timers["nx" .. name]
        if own and type(e[2]) == "number" and not watched[name] and not (pref and pref.mode == "off") then
            -- Eigene Messung geht vor; hoert sie auf, geht es hier weiter.
            BT.parked[name] = Apply({ id = e[1], name = name, icon = SpellIcon(e[1]), kind = kind, sync = e.sync,
                gaps = e.gaps, gi = 1,
                lo = t0 + e[2], hi = t0 + math.max(e[3], e[2]), rlo = e[4] or 0, rhi = math.max(e[5] or 0, e[4] or 0) }, pref)
        elseif name and not own and not watched[name] and not (pref and pref.mode == "off") then
            local fol = (e[2] == "after" and { e[3], e[4], e[5], phase = e.phase }) or e.after
            if fol then
                local l = BT.follow[fol[1]] or {}
                l[#l + 1] = Apply({ id = e[1], name = name, lo = fol[2], hi = math.max(fol[3] or fol[2], fol[2]), sync = e.sync,
                    phase = fol.phase }, pref)
                BT.follow[fol[1]] = l
            end
            if e[2] == "after" then
                n = n + 1
            elseif e[2] == "hp" then
                BM.watch[#BM.watch + 1] = { spell = name, kind = "hp", at = e[3], icon = SpellIcon(e[1]), armed = true,
                    sound = pref and pref.sound }
                n = n + 1
            elseif e[2] == "seq" then
                local first = type(e[3]) == "table" and e[3][1]
                if first then
                    local a = Apply({ id = e[1], name = name, icon = SpellIcon(e[1]), seq = e[3], idx = 1, t0 = t0,
                        spread = e[4] or 0, lo = t0 + first, hi = t0 + first + (e[4] or 0), rlo = 0, rhi = 0,
                        sync = e.sync, kind = kind }, pref)
                    BT.state[name] = a
                    Show(a)
                    n = n + 1
                end
            else
                local a = Apply({ id = e[1], name = name, icon = SpellIcon(e[1]), kind = kind, sync = e.sync,
                    gaps = e.gaps, gi = 1,
                    lo = t0 + e[2], hi = t0 + math.max(e[3], e[2]), rlo = e[4] or 0, rhi = math.max(e[5] or 0, e[4] or 0) }, pref)
                BT.state[name] = a
                Show(a)
                n = n + 1
            end
        end
    end
    if #list > 0 then BT.stats.started = BT.stats.started + 1 end   -- gemessen ohne Uhr: keine Vorhersage
    f._classic = n
    f._timerKind = kind
    f._timerNone = f.codex and BT.NoClock(f.codex.dungeon .. "/" .. f.codex.boss) and #list == 0
        and (WeintCodex.BossTimersLogs[f.codex.dungeon .. "/" .. f.codex.boss].n or true) or nil
    return n
end

-- 1.1.30.0: die Leiste dieser Faehigkeit ist weg (eigene Messung ohne
-- Abstand, gemerkter Ablauf zu Ende, Zauber unterbrochen) - weiter mit dem
-- Bestand. `at`: Zeit des letzten gesehenen Einsatzes, sonst rechnet das
-- Fenster ab dem Pull weiter. Nur einmalige Zauber kommen nicht wieder.
function BT.Resume(name, at)
    local BM = WeintCodex.UIBossMod
    if not (BM and BM.fight) or BM.timers["nx" .. name] then return nil end
    local a = BT.state[name] or BT.parked[name]
    if not a or a.seq then return nil end
    local now = Now()
    if at and a.at ~= at then
        a.at = at
        if a.rlo <= 0 then BT.state[name] = nil return nil end
        local lo, hi = Gap(a)
        a.lo, a.hi = at + lo, at + hi
    end
    if a.hi <= now and a.rlo <= 0 then return nil end
    while a.hi <= now do
        local lo, hi = Gap(a)
        a.lo, a.hi = a.lo + lo, a.hi + hi
    end
    BT.state[name] = a
    BT.parked[name] = nil
    Show(a)
    return true
end

-- Ein Zauber des Bosses (Name offen oder geheim). Offene Nummer: direkt die
-- Faehigkeit. Sonst: genau eine Faehigkeit, deren Fenster jetzt offen ist
-- und die einen geheimen Zauber dieser Art annimmt (`sync`). `how` (1.1.30.0):
-- "cast" mit Zauberleiste, "instant" ohne, "channel" kanalisiert - die Art
-- des Ereignisses ist offen, auch wo der Name geheim ist.
local function Follow(id, now, phase)
    local BM = WeintCodex.UIBossMod
    for _, fo in ipairs(BT.follow[id] or {}) do
        local a = BT.state[fo.name]
        if (not a or a.rlo == 0) and (not fo.phase or not phase or fo.phase == phase) then
            a = a or { id = fo.id, name = fo.name, icon = SpellIcon(fo.id), rlo = 0, rhi = 0, sync = fo.sync,
                       sound = fo.sound, soon = fo.soon, count = fo.count, warn = fo.warn }
            a.lo, a.hi, a.at = now + fo.lo, now + fo.hi, nil
            BT.state[fo.name] = a
            BM.Stop("nx" .. fo.name)
            Show(a)
        end
    end
end

function BT.Cast(spellID, channel, how)
    local BM = WeintCodex.UIBossMod
    if not (BM and BM.fight) then return nil end
    local any = false
    for _ in pairs(BT.state) do any = true break end
    if not any then return nil end
    local now = Now()
    local hit
    spellID = Plain(spellID)
    if type(spellID) == "number" then
        for _, a in pairs(BT.state) do if a.id == spellID then hit = a end end
        if not hit then
            if BT.follow[spellID] then Follow(spellID, now) end
            return nil
        end
    else
        local n = 0
        for _, a in pairs(BT.state) do
            local takes = (a.sync == nil) or (a.sync == "channel" and channel) or (type(a.sync) == "string" and a.sync == how)
            if takes and now >= a.lo - BT.SLACK and now <= a.hi + BT.SLACK and not (a.at and now - a.at < BT.DEDUP) then
                hit, n = a, n + 1
            end
        end
        if n ~= 1 then BT.stats.unmatched = BT.stats.unmatched + 1 return nil end
    end
    if hit.at and now - hit.at < BT.DEDUP then return hit end
    hit.at = now
    BT.stats.synced = BT.stats.synced + 1
    local phase = hit.gaps and hit.gi or nil
    if hit.seq then
        hit.idx = hit.idx + 1
        local t = hit.seq[hit.idx]
        if t then hit.lo, hit.hi = hit.t0 + t, hit.t0 + t + hit.spread Show(hit)
        else BT.state[hit.name] = nil BM.Stop("nx" .. hit.name) end
    elseif hit.rlo > 0 then
        local lo, hi = Gap(hit)
        hit.lo, hit.hi = now + lo, now + hi
        Show(hit)
    else
        BT.state[hit.name] = nil
        BM.Stop("nx" .. hit.name)
    end
    Follow(hit.id, now, phase)
    return hit
end

function BT.Stop()
    for k in pairs(BT.state) do BT.state[k] = nil end
    for k in pairs(BT.follow) do BT.follow[k] = nil end
    for k in pairs(BT.parked) do BT.parked[k] = nil end
end

-- 1.1.3.0: gemessen, aber kein Zauber mit fester Zeit (`{ n = Kaempfe }` in
-- data/boss_timers_logs.lua) - nicht dasselbe wie ungemessen.
function BT.NoClock(k)
    local logs = WeintCodex.BossTimersLogs
    local m = type(logs) == "table" and logs[k] or nil
    local live = WeintCodex.BossTimersLive
    return type(m) == "table" and type(m.n) == "number" and #m == 0
        and not (type(live) == "table" and live[k]) or false
end

-- Fuer /wcui bosse: Bosse mit Zeiten aus Classic, aus dem Live-Spiel
-- (von Hand und gemessen, jeder Boss einmal) und gemessen ohne feste Zeit.
function BT.Count()
    local n, l, none, seen = 0, 0, 0, {}
    for _ in pairs(WeintCodex.BossTimers or {}) do n = n + 1 end
    for _, t in ipairs({ WeintCodex.BossTimersLive or {}, WeintCodex.BossTimersLogs or {} }) do
        for k in pairs(t) do
            if not seen[k] then
                seen[k] = true
                if BT.NoClock(k) then none = none + 1 else l = l + 1 end
            end
        end
    end
    return n, l, none
end
