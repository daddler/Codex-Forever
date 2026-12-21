--------------------------------------------------
-- WeintCodex :: Undermine Reals (1.1.27.0)
--------------------------------------------------
-- Einmal am Tag wirft jeder von einigen Endgame-Bossen einen "Real"; der
-- Haendler in Beutebucht nimmt sie. Hier: welcher Boss heute noch einen
-- wirft (je Charakter), wie viele du hast, was der Haendler verlangt.
--
-- Was woher kommt:
--   * Welche Bosse einen werfen: data/reals.lua (von Spielern gesammelt,
--     umstritten) - und was WeintCodex selbst sieht: steigt die Waehrung
--     kurz nach einem Sieg, wirft dieser Boss einen (SavedData.reals.seen,
--     ganzes Konto). Ein gesehener Boss steht auch dann in der Liste, wenn
--     die Sammlung ihn nicht kennt.
--   * "Heute besiegt": ENCOUNTER_END mit Erfolg, je Charakter, bis zum
--     taeglichen Neustart (C_DateAndTime.GetSecondsUntilDailyReset). Ohne
--     diese Zeit ist der Stand UNBEKANNT, nie "offen".
--   * Wie viele du hast: Waehrung und Gegenstand vom Spiel; antwortet es
--     nicht, unbekannt - nie 0.
--   * Preise: data/reals.lua; was der Haendler selbst zeigt, geht vor
--     (MERCHANT_SHOW, SavedData.reals.costs).
-- Gesendet wird nichts.
--------------------------------------------------

WeintCodex = WeintCodex or {}
local R = {}
WeintCodex.Reals = R

local DAY = 86400
-- Steigt die Waehrung so lange nach einem Sieg, gehoert der Real dem Boss.
R.LEARN_WINDOW = 300

local function Data() return WeintCodex.RealsData or {} end
local function Plain(v)
    if _G.issecretvalue and _G.issecretvalue(v) then return nil end
    return v
end
local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if not ok then return nil end
    return Plain(a), Plain(b), Plain(c)
end
local function Now() return (_G.time and _G.time()) or 0 end

local function Store()
    local sd = WeintCodex.SavedData
    if type(sd) ~= "table" then return nil end
    sd.reals = type(sd.reals) == "table" and sd.reals or {}
    local s = sd.reals
    s.seen = type(s.seen) == "table" and s.seen or {}     -- [Encounter] = true (ganzes Konto)
    s.costs = type(s.costs) == "table" and s.costs or {}  -- [Gegenstand] = Preis beim Haendler gelesen
    s.kills = type(s.kills) == "table" and s.kills or {}  -- [Name-Realm] = { [Encounter] = Zeit }
    return s
end
R.Store = Store

local function CharKey()
    local K = WeintCodex.UIKit
    return K and K.CharKey and K.CharKey() or nil
end

local function Kills()
    local s, key = Store(), CharKey()
    if not (s and key) then return nil end
    s.kills[key] = type(s.kills[key]) == "table" and s.kills[key] or {}
    return s.kills[key]
end

-- Beginn des laufenden Tages (Zeit), oder nil, wenn das Spiel es nicht sagt.
function R.DayStart()
    local dt = _G.C_DateAndTime
    local left = dt and Ask(dt.GetSecondsUntilDailyReset)
    -- (gleich nach dem Einloggen kennt der Client den Neustart manchmal nicht)
    if type(left) ~= "number" or left <= 0 or left > DAY then return nil end
    return Now() + left - DAY
end

-- Codex-Boss zu einer Encounter-Nummer: { dungeon, boss } oder nil.
local function BossOf(enc)
    for _, b in ipairs(Data().BOSSES or {}) do
        if b[3] == enc then return b[1], b[2] end
    end
    local ids = WeintCodex.BossIds
    local e = ids and ids.ENCOUNTER and ids.ENCOUNTER[enc]
    if e then return e[1], e[2] end
    return nil
end

-- Alle Bosse, die einen werfen: Sammlung, dann Gesehenes.
-- { { dungeon, boss, enc, npc, listed = true/false, seen = true/false } }
function R.Bosses()
    local out, have = {}, {}
    local s = Store()
    for _, b in ipairs(Data().BOSSES or {}) do
        out[#out + 1] = { dungeon = b[1], boss = b[2], enc = b[3], npc = b[4], listed = true,
                          seen = (s and s.seen[b[3]]) == true }
        have[b[3]] = true
    end
    for enc in pairs(s and s.seen or {}) do
        if not have[enc] then
            local d, b = BossOf(enc)
            if d then out[#out + 1] = { dungeon = d, boss = b, enc = enc, listed = false, seen = true } end
        end
    end
    return out
end

-- Heute schon besiegt? true/false; nil = unbekannt (Tag oder Charakter).
function R.KilledToday(enc)
    local start, k = R.DayStart(), Kills()
    if not (start and k) then return nil end
    local t = k[enc]
    return type(t) == "number" and t >= start
end

-- Wie viele Reals du hast (Waehrung + Gegenstand); nil = das Spiel sagt es nicht.
function R.Count()
    local d = Data()
    local n, known = 0, false
    local ci = _G.C_CurrencyInfo
    local info = ci and Ask(ci.GetCurrencyInfo, d.CURRENCY)
    if type(info) == "table" then
        local q = Plain(info.quantity)
        if type(q) == "number" then n, known = n + q, true end
    end
    local f = (_G.C_Item and _G.C_Item.GetItemCount) or _G.GetItemCount
    local c = Ask(f, d.ITEM, true)
    if type(c) == "number" then n, known = n + c, true end
    return known and n or nil
end

-- Preis: zuerst, was der Haendler zeigte (true), sonst die Sammlung (false).
function R.Cost(item)
    local s = Store()
    local c = s and s.costs[item]
    if type(c) == "number" then return c, true end
    c = (Data().COSTS or {})[item]
    if type(c) == "number" then return c, false end
    return nil
end

-- { { item, cost, read } } nach Preis, dann Nummer.
function R.Wares()
    local seen, out = {}, {}
    local s = Store()
    for item in pairs(Data().COSTS or {}) do seen[item] = true end
    for item in pairs(s and s.costs or {}) do seen[item] = true end
    for item in pairs(seen) do
        local c, read = R.Cost(item)
        out[#out + 1] = { item = item, cost = c, read = read }
    end
    table.sort(out, function(a, b)
        if (a.cost or 0) ~= (b.cost or 0) then return (a.cost or 0) < (b.cost or 0) end
        return a.item < b.item
    end)
    return out
end

-- Je Dungeon: { id, bosses = {...mit today}, open, done, unknown }, in der
-- Reihenfolge der Sammlung.
function R.ByDungeon()
    local by, out = {}, {}
    for _, b in ipairs(R.Bosses()) do
        local e = by[b.dungeon]
        if not e then
            e = { id = b.dungeon, bosses = {}, open = 0, done = 0, unknown = 0 }
            by[b.dungeon] = e
            out[#out + 1] = e
        end
        b.today = R.KilledToday(b.enc)
        e.bosses[#e.bosses + 1] = b
        if b.today == true then e.done = e.done + 1
        elseif b.today == false then e.open = e.open + 1
        else e.unknown = e.unknown + 1 end
    end
    return out
end

-- Summe ueber alle: open, done, total; open = nil, wenn unbekannt.
function R.Today()
    local open, done, total, unknown = 0, 0, 0, false
    for _, e in ipairs(R.ByDungeon()) do
        open, done, total = open + e.open, done + e.done, total + #e.bosses
        if e.unknown > 0 then unknown = true end
    end
    return (not unknown) and open or nil, done, total
end

--------------------------------------------------
-- Beobachten
--------------------------------------------------

local lastEnc, lastAt = nil, 0

function R.OnEncounterEnd(enc, success)
    enc = Plain(enc)
    if type(enc) ~= "number" or Plain(success) ~= 1 then return end
    if not BossOf(enc) then return end
    local k = Kills()
    if k then k[enc] = Now() end
    lastEnc, lastAt = enc, Now()
end

function R.OnCurrency(currency, change)
    currency, change = Plain(currency), Plain(change)
    if currency ~= Data().CURRENCY or type(change) ~= "number" or change <= 0 then return end
    if lastEnc and Now() - lastAt <= R.LEARN_WINDOW then
        local s = Store()
        if s then s.seen[lastEnc] = true end
        lastEnc = nil
    end
end

-- Beim Haendler: die Preise, die er zeigt (nur in Reals).
function R.ReadMerchant()
    local s, d = Store(), Data()
    local n = Ask(_G.GetMerchantNumItems)
    if not (s and type(n) == "number") then return 0 end
    local read = 0
    for i = 1, n do
        local link = Ask(_G.GetMerchantItemLink, i)
        local item = type(link) == "string" and tonumber(link:match("item:(%d+)"))
        local costs = Ask(_G.GetMerchantItemCostInfo, i)
        if item and type(costs) == "number" then
            for c = 1, costs do
                local _, value, clink = Ask(_G.GetMerchantItemCostItem, i, c)
                if type(clink) == "string" and type(value) == "number"
                    and (clink:find("currency:" .. d.CURRENCY, 1, true) or clink:find("item:" .. d.ITEM .. ":", 1, true)) then
                    s.costs[item] = value
                    read = read + 1
                end
            end
        end
    end
    return read
end

do
    local ev = _G.CreateFrame and _G.CreateFrame("Frame")
    if ev then
        ev:RegisterEvent("ENCOUNTER_END")
        ev:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
        ev:RegisterEvent("MERCHANT_SHOW")
        ev:SetScript("OnEvent", function(_, event, ...)
            if event == "ENCOUNTER_END" then
                -- encounterID, encounterName, difficultyID, groupSize, success
                local enc, _, _, _, success = ...
                R.OnEncounterEnd(enc, success)
            elseif event == "CURRENCY_DISPLAY_UPDATE" then
                -- currencyType, quantity, quantityChange
                local cur, _, change = ...
                R.OnCurrency(cur, change)
            elseif event == "MERCHANT_SHOW" then
                R.ReadMerchant()
            end
        end)
    end
end
