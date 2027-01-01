--------------------------------------------------
-- WeintCodex :: Verzeichnis aller Gegenstaende
--------------------------------------------------
-- Wunsch (1.1.53.0): "alle Items durchsuchen und nicht nur die Items der
-- Klasse, mit der man online ist". Bis dahin kannte die Suche der Beute
-- nur Namen, die der Client in dieser Sitzung schon geladen hatte - also
-- praktisch das eigene Gepaeck.
--
-- data/itemindex.lua (erzeugt) ist ein langer Text. Gelesen wird er erst
-- bei der ersten Suche: je Gegenstand eine Stelle im Text und eine Zahl
-- fuer die Filter, keine Tabelle je Gegenstand. Was der Client selbst
-- ueber einen Gegenstand sagt (Name, Farbe, Bild), geht immer vor.
-- Ohne Fundort sagt die Seite "nicht bekannt" - im Client zu liegen
-- heisst nicht, dass man ihn schon bekommt.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.ItemIndex = {}

local II = WeintCodex.ItemIndex
local D  = WeintCodex.ItemIndexData

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end

-- Was Klassen tragen (Nummer der Klasse im Client): Ruestungsart, Waffen
-- mit Einhand/Zweihand, Distanz. Herkunft: die Klassentafel von wowsims
-- fuer Forever (MIT) - dieselbe, mit der die Companion Ausruestung prueft.
local ARMOR = {
    [1] = 4, [2] = 4, [3] = 3, [4] = 2, [5] = 1, [7] = 3, [8] = 1, [9] = 1, [11] = 2,
}
local function Set(...) local t = {} for _, v in ipairs({ ... }) do t[v] = true end return t end
-- Unterarten der Waffen im Client: 0/1 Axt, 2 Bogen, 3 Schusswaffe, 4/5
-- Streitkolben, 6 Stangenwaffe, 7/8 Schwert, 10 Stab, 13 Faust, 15 Dolch,
-- 16 Wurfwaffe, 18 Armbrust, 19 Zauberstab, 14 Verschiedenes, 20 Angel.
local WEAPON = {
    [1]  = Set(0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 13, 15, 16, 18),
    [2]  = Set(0, 1, 4, 5, 6, 7, 8),
    [3]  = Set(0, 1, 2, 3, 6, 7, 8, 10, 13, 15, 18),
    [4]  = Set(0, 2, 3, 4, 7, 13, 15, 16, 18),
    [5]  = Set(4, 10, 15, 19),
    [7]  = Set(0, 1, 4, 5, 10, 13, 15),
    [8]  = Set(7, 10, 15, 19),
    [9]  = Set(7, 10, 15, 19),
    [11] = Set(4, 5, 6, 10, 13, 15),
}
local SHIELD = Set(1, 2, 7)
local RELIC = { [7] = 2, [8] = 11, [9] = 7 }      -- Buchband, Goetze, Totem

-- Die Liste links: Gruppen nach Platz und Art. f = Filter (Art, Unterart, Platz).
local function Slot(...) local s = Set(...) return function(class, _, inv) return class == 4 and s[inv] == true end end
local function Weap(...) local s = Set(...) return function(class, sub) return class == 2 and s[sub] == true end end
local function Class(...) local s = Set(...) return function(class) return s[class] == true end end
II.KINDS = {
    { key = "all", label = "Alles" },
    { key = "weapon", label = "Waffen", f = Class(2) },
    { key = "axe", label = "Äxte", f = Weap(0, 1), indent = true },
    { key = "sword", label = "Schwerter", f = Weap(7, 8), indent = true },
    { key = "mace", label = "Streitkolben", f = Weap(4, 5), indent = true },
    { key = "dagger", label = "Dolche", f = Weap(15), indent = true },
    { key = "fist", label = "Faustwaffen", f = Weap(13), indent = true },
    { key = "pole", label = "Stangenwaffen", f = Weap(6), indent = true },
    { key = "staff", label = "Stäbe", f = Weap(10), indent = true },
    { key = "ranged", label = "Bögen, Armbrüste, Gewehre", f = Weap(2, 3, 18), indent = true },
    { key = "thrown", label = "Wurfwaffen", f = Weap(16), indent = true },
    { key = "wand", label = "Zauberstäbe", f = Weap(19), indent = true },
    { key = "armor", label = "Rüstung", f = function(class, _, inv) return class == 4 and inv ~= 4 and inv ~= 19 and inv ~= 0 end },
    { key = "head", label = "Kopf", f = Slot(1), indent = true },
    { key = "neck", label = "Hals", f = Slot(2), indent = true },
    { key = "shoulder", label = "Schulter", f = Slot(3), indent = true },
    { key = "back", label = "Rücken", f = Slot(16), indent = true },
    { key = "chest", label = "Brust", f = Slot(5, 20), indent = true },
    { key = "wrist", label = "Handgelenke", f = Slot(9), indent = true },
    { key = "hands", label = "Hände", f = Slot(10), indent = true },
    { key = "waist", label = "Taille", f = Slot(6), indent = true },
    { key = "legs", label = "Beine", f = Slot(7), indent = true },
    { key = "feet", label = "Füße", f = Slot(8), indent = true },
    { key = "finger", label = "Ringe", f = Slot(11), indent = true },
    { key = "trinket", label = "Schmuckstücke", f = Slot(12), indent = true },
    { key = "offhand", label = "Schilde, Nebenhand", f = Slot(14, 23), indent = true },
    { key = "relic", label = "Relikte", f = Slot(28), indent = true },
    { key = "look", label = "Hemden, Wappenröcke", f = Slot(4, 19), indent = true },
    { key = "use", label = "Verbrauch", f = Class(0) },
    { key = "recipe", label = "Rezepte, Bücher", f = Class(9) },
    { key = "mats", label = "Handwerkswaren", f = Class(5, 7) },
    { key = "bags", label = "Taschen, Köcher, Munition", f = Class(1, 6, 11) },
    { key = "quest", label = "Questgegenstände", f = Class(12, 13) },
    { key = "misc", label = "Verschiedenes", f = Class(15, 18, 10) },
}

-- Art in Worten, solange der Client nichts nennt.
local WEAPON_NAME = { [0] = "Einhandaxt", [1] = "Zweihandaxt", [2] = "Bogen", [3] = "Schusswaffe", [4] = "Einhandstreitkolben",
    [5] = "Zweihandstreitkolben", [6] = "Stangenwaffe", [7] = "Einhandschwert", [8] = "Zweihandschwert", [10] = "Stab",
    [13] = "Faustwaffe", [15] = "Dolch", [16] = "Wurfwaffe", [18] = "Armbrust", [19] = "Zauberstab", [20] = "Angelrute" }
local SLOT_NAME = { [1] = "Kopf", [2] = "Hals", [3] = "Schulter", [4] = "Hemd", [5] = "Brust", [6] = "Taille", [7] = "Beine",
    [8] = "Füße", [9] = "Handgelenke", [10] = "Hände", [11] = "Finger", [12] = "Schmuck", [14] = "Schild", [16] = "Rücken",
    [19] = "Wappenrock", [20] = "Brust", [23] = "Nebenhand", [28] = "Relikt" }
local ARMOR_NAME = { [1] = "Stoff", [2] = "Leder", [3] = "Kette", [4] = "Platte" }
local CLASS_NAME = { [0] = "Verbrauchbar", [1] = "Tasche", [5] = "Reagenz", [6] = "Munition", [7] = "Handwerkswaren", [9] = "Rezept",
    [11] = "Köcher", [12] = "Questgegenstand", [13] = "Schlüssel", [15] = "Verschiedenes" }

--------------------------------------------------
-- Lesen
--------------------------------------------------

-- Je Gegenstand: Nummer, Stelle im Text, Stelle im gefalteten Namenstext.
local ids, at, fat, fold
local function Fold(s)
    local SR = WeintCodex.Search
    if SR and SR.Fold then return SR.Fold(s) end
    return tostring(s or ""):lower()
end

function II.Available() return type(D) == "table" and type(D.items) == "string" end
function II.Count() return II.Available() and D.count or 0 end
function II.Built() return ids ~= nil end

local function Build()
    if ids or not II.Available() then return ids ~= nil end
    local t = D.items
    local i, a, names, n, pos = {}, {}, {}, 0, 1
    while true do
        local s, e, id, name = t:find("(%d+)\t([^\t\n]*)", pos)
        if not s then break end
        n = n + 1
        i[n], a[n], names[n] = tonumber(id), s, name
        local nl = t:find("\n", e, true)
        if not nl then break end
        pos = nl + 1
    end
    local whole = Fold(table.concat(names, "\n"))
    local f, p = {}, 1
    for k = 1, n do
        f[k] = p
        p = (whole:find("\n", p, true) or #whole) + 1
    end
    ids, at, fat, fold = i, a, f, whole .. "\n"
    return true
end

-- Nummer -> Zeile (die Nummern stehen aufsteigend).
local function RowOf(id)
    if type(id) ~= "number" or not Build() then return nil end
    local lo, hi = 1, #ids
    while lo <= hi do
        local m = math.floor((lo + hi) / 2)
        if ids[m] == id then return m end
        if ids[m] < id then lo = m + 1 else hi = m - 1 end
    end
    return nil
end

local LINE = "^(%d+)\t([^\t\n]*)\t(%d*)\t(%d*)\t(%d*)\t(%d*)\t(%d*)\t(%d*)\t(%d*)\t([^\n]*)"
-- Ein Gegenstand als Tabelle (nur fuer das, was die Seite zeigt).
function II.Get(id)
    local k = RowOf(id)
    if not k then return nil end
    local _, _, num, name, q, req, ilvl, class, sub, inv, mask, src = D.items:find(LINE, at[k])
    if not num then return nil end
    return { id = id, name = name, quality = tonumber(q), req = tonumber(req) or 0, ilvl = tonumber(ilvl) or 0,
             class = tonumber(class) or -1, sub = tonumber(sub) or -1, inv = tonumber(inv) or 0,
             mask = tonumber(mask), src = src ~= "" and src or nil }
end

function II.Name(id)
    local k = RowOf(id)
    if not k then return nil end
    local _, _, name = D.items:find("^%d+\t([^\t\n]*)", at[k])
    return name
end

-- Passt ein Name zu einem gefalteten Suchwort? (fuer die Listen der Beute)
function II.Matches(id, q)
    local k = RowOf(id)
    if not k then return false end
    local e = (fat[k + 1] or (#fold + 1)) - 1
    local s = fold:find(q, fat[k], true)
    return s ~= nil and s < e
end

--------------------------------------------------
-- Filtern
--------------------------------------------------

function II.ClassId()
    if not _G.UnitClass then return nil end
    local ok, _, _, cid = pcall(_G.UnitClass, "player")
    cid = ok and Plain(cid) or nil
    if type(cid) == "number" then return cid end
    local SR = WeintCodex.SimResults
    local ok2, _, file = pcall(_G.UnitClass, "player")
    file = ok2 and Plain(file) or nil
    return SR and SR.CLASS_IDS and file and SR.CLASS_IDS[file] or nil
end

-- Kann die Klasse ihn benutzen? Nur was feststeht, schliesst aus: die
-- Klassen auf dem Gegenstand, Ruestungsart, Waffenart.
function II.Fits(cid, class, sub, inv, mask)
    if not cid then return true end
    if mask and math.floor(mask / 2 ^ (cid - 1)) % 2 == 0 then return false end
    if class == 4 then
        if sub == 6 then return SHIELD[cid] == true end
        if RELIC[sub] then return RELIC[sub] == cid end
        if sub >= 1 and sub <= 4 and inv ~= 16 then return sub <= (ARMOR[cid] or 4) end
    elseif class == 2 then
        if sub == 14 or sub == 20 then return true end
        return not WEAPON[cid] or WEAPON[cid][sub] == true
    end
    return true
end

function II.Kind(key)
    for _, k in ipairs(II.KINDS) do if k.key == key then return k end end
    return II.KINDS[1]
end

-- opt = { q = gefaltetes Suchwort, kind, class = Klassennummer oder nil,
--         quality = mindestens, level = hoechstens ab Stufe, known = nur mit
--         Fundort, skip = function(id), max }
-- Ergebnis: Liste { { id, quality, req, pos }, ... } (hoechstens max, die
-- besten zuerst) und die Zahl aller Treffer.
local cache = {}
function II.Search(opt)
    if not Build() then return {}, 0 end
    local key = table.concat({ opt.q or "", opt.kind or "all", tostring(opt.class or 0), tostring(opt.quality or 0),
                               tostring(opt.level or 0), opt.known and 1 or 0, opt.skip and 1 or 0, opt.max or 0 }, "|")
    if cache.key == key then return cache.list, cache.total end
    local kind = II.Kind(opt.kind)
    local q = opt.q ~= "" and opt.q or nil
    local t, hits = D.items, {}
    local function Test(k, pos)
        local _, _, ql, req, ilvl, class, sub, inv, mask, more = t:find("^%d+\t[^\t\n]*\t(%d*)\t(%d*)\t(%d*)\t(%d*)\t(%d*)\t(%d*)\t(%d*)\t([^\n]?)", at[k])
        ql, req, class, sub, inv = tonumber(ql) or 0, tonumber(req) or 0, tonumber(class) or -1, tonumber(sub) or -1, tonumber(inv) or 0
        if kind.f and not kind.f(class, sub, inv) then return end
        if opt.quality and ql < opt.quality then return end
        if opt.level and req > opt.level then return end
        local known = more ~= "" or (II.KnownElsewhere and II.KnownElsewhere(ids[k])) and true or false
        if opt.known and not known then return end
        if opt.class and not II.Fits(opt.class, class, sub, inv, tonumber(mask)) then return end
        if opt.skip and opt.skip(ids[k]) then return end
        -- Artefakte und Erbstuecke des Clients nicht vornean.
        if ql > 5 then ql = 0 end
        hits[#hits + 1] = { ids[k], ql, req, pos, tonumber(ilvl) or 0, known and 0 or 1 }
    end
    if q then
        -- Treffer im Namenstext, dann die Zeile dazu (beide aufsteigend).
        local p, k = 1, 1
        while true do
            local s = fold:find(q, p, true)
            if not s then break end
            local lo, hi = k, #ids
            while lo < hi do
                local m = math.ceil((lo + hi) / 2)
                if fat[m] <= s then lo = m else hi = m - 1 end
            end
            k = lo
            Test(k, s - fat[k])
            k = k + 1
            if k > #ids then break end
            p = fat[k]
        end
    else
        for k = 1, #ids do Test(k, 0) end
    end
    table.sort(hits, function(a, b)
        if q and (a[4] == 0) ~= (b[4] == 0) then return a[4] == 0 end   -- faengt damit an
        if a[6] ~= b[6] then return a[6] < b[6] end                      -- mit Fundort zuerst
        if a[2] ~= b[2] then return a[2] > b[2] end
        if a[3] ~= b[3] then return a[3] > b[3] end
        if a[5] ~= b[5] then return a[5] > b[5] end
        return a[1] < b[1]
    end)
    local total = #hits
    for i = total, (opt.max or 240) + 1, -1 do hits[i] = nil end
    cache = { key = key, list = hits, total = total }
    return hits, total
end

--------------------------------------------------
-- In Worte fassen
--------------------------------------------------

function II.KindText(e)
    if not e then return "" end
    if e.class == 2 then return WEAPON_NAME[e.sub] or "Waffe" end
    if e.class == 4 then
        local slot, mat = SLOT_NAME[e.inv], ARMOR_NAME[e.sub]
        if slot and mat and e.inv ~= 16 and e.inv ~= 4 and e.inv ~= 19 then return slot .. " · " .. mat end
        return slot or "Rüstung"
    end
    return CLASS_NAME[e.class] or ""
end

local function Line(blob, id)
    if type(blob) ~= "string" then return nil end
    local s = blob:find("\n" .. id .. "\t", 1, true)
    local from
    if s then from = s + 1
    elseif blob:sub(1, #tostring(id) + 1) == id .. "\t" then from = 1
    else return nil end
    return blob:sub(from, (blob:find("\n", from, true) or #blob + 1) - 1)
end

function II.Npc(id)
    local l = Line(D and D.npcs, id)
    if not l then return nil end
    local name, map, x, y, side = l:match("^%d+\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)")
    if not name then return nil end
    return { name = name, map = tonumber(map), x = tonumber(x), y = tonumber(y), side = side ~= "" and side or nil }
end
local function NameIn(blob, id)
    local l = Line(blob, id)
    return l and l:match("^%d+\t(.*)$") or nil
end

local function ProfName(key)
    for _, p in ipairs(WeintCodex.ProfessionData and WeintCodex.ProfessionData.PROFS or {}) do
        if p.key == key then return p.name end
    end
    return key
end

local LABEL = { q = "Quest", v = "Händler", c = "Hergestellt", w = "Weltbeute", d = "Gegner", o = "Objekt", b = "Behälter" }
-- Fundorte: { { tag, label, name, map, x, y, side }, ... }, dazu je Art,
-- wie viele weitere es gibt: more[tag].
function II.Sources(e)
    local out, more = {}, {}
    for part in tostring(e and e.src or ""):gmatch("[^;]+") do
        local tag, rest = part:sub(1, 1), part:sub(2)
        if tag == "c" then
            out[#out + 1] = { tag = tag, label = LABEL.c, name = ProfName(rest) }
        elseif tag == "w" then
            out[#out + 1] = { tag = tag, label = LABEL.w, name = rest .. " verschiedene Gegner" }
        else
            local list, plus = rest:match("^([%d,]+)%+?(%d*)$")
            more[tag] = tonumber(plus)
            for num in tostring(list or ""):gmatch("%d+") do
                local s = { tag = tag, label = LABEL[tag] or "" }
                if tag == "v" or tag == "d" then
                    local n = II.Npc(num)
                    if n then s.name, s.map, s.x, s.y, s.side = n.name, n.map, n.x, n.y, n.side end
                elseif tag == "o" then s.name = NameIn(D.objects, num)
                elseif tag == "b" then s.name = II.Name(tonumber(num))
                elseif tag == "q" then s.name, s.quest = NameIn(D.quests, num), tonumber(num) end
                if s.name then out[#out + 1] = s end
            end
        end
    end
    return out, more
end

-- Kurz fuer die Zeile unter dem Namen.
function II.SourceShort(e)
    local list, more = II.Sources(e)
    local s = list[1]
    if not s then return nil end
    if s.tag == "w" then return LABEL.w end
    local n = 0
    for _, x in ipairs(list) do if x.tag == s.tag then n = n + 1 end end
    n = n + (more[s.tag] or 0)
    return s.label .. ": " .. s.name .. (n > 1 and (" +" .. (n - 1)) or "")
end

WeintCodex.Hold("modules/itemindex.lua", function() return { ids = ids, at = at, fat = fat, fold = fold, cache = cache } end)
