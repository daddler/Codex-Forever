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
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIBossTimers = {}

local BT = WeintCodex.UIBossTimers
local K = WeintCodex.UIKit
local Plain = K.Plain

BT.SLACK = 1.5          -- s: so weit ausserhalb des Fensters zaehlt ein Zauber noch
BT.DEDUP = 2            -- s: Start und Erfolg desselben Zaubers einmal
BT.state = {}           -- Faehigkeiten dieses Kampfes
BT.stats = { started = 0, synced = 0, unmatched = 0 }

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

function BT.Of(codex)
    local all = WeintCodex.BossTimers
    if type(codex) ~= "table" or type(all) ~= "table" then return nil end
    return all[codex.dungeon .. "/" .. codex.boss]
end

local Show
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
        local v = t._v
        t.onEnd = function() if t._v == v then Show(a) end end
    elseif a.hi > now then
        local t = BM.Start(key, BM.Tagged(a.name, a.id) .. " – jederzeit", a.hi - now, a.icon, "gold")
        t.classic = true
        local v = t._v
        t.onEnd = function()
            if t._v ~= v then return end
            -- Nicht gesehen: wiederholt er, liegt das naechste Fenster
            -- zwischen "frueh nach dem fruehesten" und "spaet nach dem spaetesten".
            if a.rlo > 0 then
                a.lo, a.hi = a.lo + a.rlo, a.hi + a.rhi
                Show(a)
            end
        end
    end
end

-- Zum Pull: Leisten aus dem Bestand, wo keine eigene Messung steht.
function BT.Start()
    local BM = WeintCodex.UIBossMod
    for k in pairs(BT.state) do BT.state[k] = nil end
    local f = BM and BM.fight
    if not (f and BM.Opt("bossLearn")) then return 0 end
    local list = BT.Of(f.codex)
    if not list then return 0 end
    local n = 0
    local t0 = f.start or Now()
    for _, e in ipairs(list) do
        local name = SpellName(e[1])
        if name and not BM.timers[("nx" .. name)] then
            if e[2] == "hp" then
                BM.watch[#BM.watch + 1] = { spell = name, kind = "hp", at = e[3], icon = SpellIcon(e[1]), armed = true }
                n = n + 1
            else
                local a = { id = e[1], name = name, icon = SpellIcon(e[1]),
                    lo = t0 + e[2], hi = t0 + math.max(e[3], e[2]), rlo = e[4] or 0, rhi = math.max(e[5] or 0, e[4] or 0) }
                BT.state[name] = a
                Show(a)
                n = n + 1
            end
        end
    end
    BT.stats.started = BT.stats.started + 1
    f._classic = n
    return n
end

-- Ein Zauber des Bosses (Name offen oder geheim). Offene Nummer: direkt die
-- Faehigkeit. Sonst: genau eine Faehigkeit, deren Fenster jetzt offen ist.
function BT.Cast(spellID)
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
        if not hit then return nil end
    else
        local n = 0
        for _, a in pairs(BT.state) do
            if now >= a.lo - BT.SLACK and now <= a.hi + BT.SLACK and not (a.at and now - a.at < BT.DEDUP) then
                hit, n = a, n + 1
            end
        end
        if n ~= 1 then BT.stats.unmatched = BT.stats.unmatched + 1 return nil end
    end
    if hit.at and now - hit.at < BT.DEDUP then return hit end
    hit.at = now
    BT.stats.synced = BT.stats.synced + 1
    if hit.rlo > 0 then
        hit.lo, hit.hi = now + hit.rlo, now + hit.rhi
        Show(hit)
    else
        BT.state[hit.name] = nil
        BM.Stop("nx" .. hit.name)
    end
    return hit
end

function BT.Stop()
    for k in pairs(BT.state) do BT.state[k] = nil end
end

-- Fuer /wcui bosse.
function BT.Count()
    local n = 0
    for _ in pairs(WeintCodex.BossTimers or {}) do n = n + 1 end
    return n
end
