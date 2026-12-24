--------------------------------------------------
-- Klassenquests: Abgleich mit der Questdatenbank -> data/classquests_fix.lua
--------------------------------------------------
-- Aufruf (nach import_questdb.py, aus dem Codex-Ordner):
--   lua5.1 .github/scripts/import_classquest_fix.lua <Questie-Ordner> .
--
-- data/classquests.lua stammt aus einer aelteren Sammlung (Oktober 2026).
-- Fuer Forever stimmten dort Voelker und Geber nicht immer: "Verzweifeltes
-- Gebet" stand fuer Menschen da, obwohl nur Zwerge die Quest bekommen (der
-- Client sagt dasselbe: SkillLineAbility, Zauber 13908, Voelkermaske 4).
-- data/questdb.lua ist die gepflegte Quelle; wo sie eine Quest kennt, gilt sie.
--
--   DROP   steht in unserem Bestand, ist in Forever aber gesperrt/ersetzt
--   FIX    Volk, Geber, Abgabe laut Questdatenbank
--   ADD    Klassenquests, die unserem Bestand fehlen
--   GROUP  gleichwertige Quests (schliessen sich aus, gleicher Name oder
--          gleicher Zauber): die Seite zeigt eine Zeile
-- Belohnungen ersetzter Quests (Kommentar "replaced by N on Forever") gehen
-- auf die neue Nummer ueber. Nur Fakten, kein Code.
--------------------------------------------------
local QUESTIE, ROOT = arg[1], arg[2] or "."
assert(QUESTIE, "Questie-Ordner fehlt")

WeintCodex = {}
for _, f in ipairs({ "questdb", "classquests", "classquests_ofa", "questspell_map" }) do
    dofile(ROOT .. "/data/" .. f .. ".lua")
end
local DB, Q, SPELL = WeintCodex.QuestDBData.q, WeintCodex.ClassQuestData, WeintCodex.QuestSpellMap
local CLASS = { { "WARRIOR", 1 }, { "PALADIN", 2 }, { "HUNTER", 4 }, { "ROGUE", 8 }, { "PRIEST", 16 },
                { "SHAMAN", 64 }, { "MAGE", 128 }, { "WARLOCK", 256 }, { "DRUID", 1024 } }

local function Fields(id)
    if not DB[id] then return nil end
    local o = {}
    for f in (DB[id] .. "\t"):gmatch("([^\t]*)\t") do o[#o + 1] = f end
    return o
end
local function Ids(text)
    local o = {}
    for v in (text or ""):gmatch("%d+") do o[#o + 1] = tonumber(v) end
    return o
end
-- Volk fehlt in der Datenbank, der Geber steht aber nur im Startgebiet der
-- Skyborne (Karte 2521): nur fuer sie (Bits 32 und 33).
local SKY_MAP, SKY = "2521", 2 ^ 32 + 2 ^ 33
local function Race(f)
    local ra = tonumber(f[4]) or 0
    local g = Ids(f[6])[1]
    local rec = g and WeintCodex.QuestDBData.n[g]
    if ra == 0 and rec and rec:match("\t(%d+):") == SKY_MAP and not rec:find(";", 1, true) then return SKY end
    return ra
end
local function Has(l, v) for _, x in ipairs(l) do if x == v then return true end end return false end

-- Alte -> neue Nummer.
local replaced = {}
for line in io.lines(QUESTIE .. "/Database/Corrections/QuestieQuestBlacklist.lua") do
    local old, new = line:match("%[(%d+)%] = .*replaced by (%d+) on Forever")
    if old then replaced[tonumber(old)] = tonumber(new) end
end

-- Nicht aufgenommen: Quests, von denen niemand weiss, ob Forever sie
-- anbietet - Zul'Gurub (8184-8192, 7669), Quests der Saison der Entdeckungen
-- (78000-84146, 84211-84999, 90789), und Eintraege ohne Stufe
-- oder ohne Geber.
local function Doubtful(id, f)
    if id == 7669 or (id >= 8184 and id <= 8192) or id == 90789 then return true end
    if (id >= 78000 and id <= 84146) or (id >= 84211 and id <= 84999) then return true end
    -- Ohne Geber und ohne Objekt: niemand weiss, wo sie beginnt.
    if f[6] == "" and f[7] == "" then return true end
    return (tonumber(f[2]) or 0) <= 0
end

local out = {}
local function W(...) out[#out + 1] = string.format(...) end
local function List(l) return "{ " .. table.concat(l, ", ") .. " }" end

local drop, fix, add, final, reward = {}, {}, {}, {}, {}
local n = { drop = 0, fix = 0, add = 0, group = 0 }
for _, c in ipairs(CLASS) do
    local have = {}
    for _, q in ipairs(Q.CLASSES[c[1]] or {}) do
        have[q.id] = true
        local f = Fields(q.id)
        if not f then
            if not q.ofa then
                drop[#drop + 1] = q.id
                if replaced[q.id] and (q.items or q.choice or q.money) then reward[replaced[q.id]] = q end
            end
        else
            final[#final + 1] = q.id
            local x = {}
            local ra = Race(f)
            if ra ~= (q.ra or 0) then x[#x + 1] = string.format("ra = %.0f", ra) end
            local g, t = Ids(f[6]), Ids(f[8])
            if not q.start and #g > 0 and not Has(g, q.giver) then x[#x + 1] = "giver = " .. g[1] end
            if #t > 0 and not Has(t, q.turnin) then x[#x + 1] = "turnin = " .. t[1] end
            if #x > 0 then fix[#fix + 1] = { q.id, table.concat(x, ", ") } end
        end
    end
    local new = {}
    for id in pairs(DB) do
        if not have[id] then
            local f = Fields(id)
            if tonumber(f[5]) == c[2] and not Doubtful(id, f) then new[#new + 1] = id end
        end
    end
    table.sort(new)
    add[c[1]] = new
    for _, id in ipairs(new) do final[#final + 1] = id end
end
table.sort(drop)
table.sort(fix, function(a, b) return a[1] < b[1] end)

-- Gruppen: verbunden, was sich ausschliesst und dasselbe ist.
local parent, isFinal = {}, {}
for _, id in ipairs(final) do parent[id], isFinal[id] = id, true end
local function Root(id) while parent[id] ~= id do id = parent[id] end return id end
for _, id in ipairs(final) do
    local f = Fields(id)
    for _, o in ipairs(Ids(f[15])) do
        if isFinal[o] then
            local g = Fields(o)
            if f[1] == g[1] or (SPELL[id] and SPELL[id] == SPELL[o]) then
                local a, b = Root(id), Root(o)
                if a ~= b then parent[math.max(a, b)] = math.min(a, b) end
            end
        end
    end
end
local groups = {}
for _, id in ipairs(final) do
    local r = Root(id)
    if r ~= id then groups[#groups + 1] = { id, r } end
end
table.sort(groups, function(a, b) return a[1] < b[1] end)

W("--------------------------------------------------")
W("-- WeintCodex :: Klassenquests - Abgleich mit der Questdatenbank (1.1.36.0)")
W("--------------------------------------------------")
W("-- ERZEUGT von .github/scripts/import_classquest_fix.lua - nicht von Hand")
W("-- aendern. Herkunft (nur fuer Betreuer): data/questdb.lua (QuestieDB Forever)")
W("-- und die Sperrliste von Questie. Nur Fakten, Art `community`.")
W("--   DROP  in Forever gesperrt oder durch eine neue Nummer ersetzt")
W("--   FIX   Volk (ra), Geber, Abgabe laut Questdatenbank")
W("--   ADD   fehlte im Bestand")
W("--   GROUP gleichwertige Quests [Nummer] = kleinste Nummer der Gruppe")
W("--------------------------------------------------")
W("")
W("local Q = WeintCodex and WeintCodex.ClassQuestData")
W("if not Q then return end")
W("local DROP = {}")
W("for _, id in ipairs(%s) do DROP[id] = true end", List(drop))
W("local FIX = {")
for _, x in ipairs(fix) do W("    [%d] = { %s },", x[1], x[2]) end
W("}")
W("local ADD = {")
for _, c in ipairs(CLASS) do
    if #add[c[1]] > 0 then
        W("    %s = {", c[1])
        for _, id in ipairs(add[c[1]]) do
            local f = Fields(id)
            local x = { "id = " .. id, string.format("name = %q", f[1]), "lv = " .. f[2],
                        "rl = " .. (tonumber(f[3]) > 0 and f[3] or f[2]) }
            local ra = Race(f)
            if ra > 0 then x[#x + 1] = string.format("ra = %.0f", ra) end
            local g, t = Ids(f[6]), Ids(f[8])
            if g[1] then x[#x + 1] = "giver = " .. g[1]
            elseif f[7] ~= "" then x[#x + 1] = 'start = "object"' end
            if t[1] then x[#x + 1] = "turnin = " .. t[1] end
            if SPELL[id] then x[#x + 1] = "spell = " .. SPELL[id] end
            local pre = Ids(f[13] ~= "" and f[13] or f[14])
            if #pre > 0 then x[#x + 1] = "pre = " .. List(pre) end
            local r = reward[id]
            if r then
                if r.items then x[#x + 1] = "items = " .. List(r.items) end
                if r.choice then x[#x + 1] = "choice = " .. List(r.choice) end
                if r.money then x[#x + 1] = "money = " .. r.money end
            end
            W("        { %s },", table.concat(x, ", "))
            n.add = n.add + 1
        end
        W("    },")
    end
end
W("}")
W("Q.GROUP = {")
for _, g in ipairs(groups) do W("    [%d] = %d,", g[1], g[2]) end
W("}")
W("")
W([[
-- Gebaut wird je Klasse erst beim ersten Zugriff (wie data/classquests.lua).
local mt = getmetatable(Q.CLASSES)
local build = mt and mt.__index
if type(build) == "function" then
    mt.__index = function(t, class)
        local list = build(t, class)
        if type(list) ~= "table" then return list end
        for i = #list, 1, -1 do
            local q = list[i]
            if DROP[q.id] then
                table.remove(list, i)
            elseif FIX[q.id] then
                for k, v in pairs(FIX[q.id]) do q[k] = v end
                if q.ra == 0 then q.ra = nil end
            end
        end
        for _, q in ipairs(ADD[class] or {}) do list[#list + 1] = q end
        ADD[class] = nil
        return list
    end
end]])
local fh = assert(io.open(ROOT .. "/data/classquests_fix.lua", "w"))
fh:write(table.concat(out, "\n"), "\n")
fh:close()
print(string.format("weg %d, berichtigt %d, neu %d, zusammengefasst %d", #drop, #fix, n.add, #groups))
