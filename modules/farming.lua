--------------------------------------------------
-- WeintCodex :: Farmen - wo bekommt man was am besten (1.1.46.0)
--------------------------------------------------
-- Wunsch des Spielers (29.12.2026): "Berufe, Wege, Raid Ruf, wo am besten
-- farmen." Werkzeug "Farmen" auf der Seite "Berufe" und der Abschnitt "Wo
-- finde ich das?" der Merkliste. Bestand: data/farmspots.lua (erzeugt,
-- `community`), je Eintrag erst entpackt, wenn er gebraucht wird.
--
-- WAS DIE ZAHLEN SAGEN - und was nicht:
--   * Fundstellen sind Orte, an denen etwas stehen KANN. Nie steht alles
--     zugleich; wie schnell es wiederkommt, weiss der Bestand nicht. Darum
--     nirgends "Stueck je Stunde" oder "Gold je Stunde".
--   * Verglichen wird ueber die Dichte: Fundstellen je 100 Meter Rundweg.
--     Der Weg ist geschaetzt (0,7124 * Wurzel aus Zahl * Flaeche, die
--     Naeherung fuer kurze Rundwege), fuer jedes Gebiet gleich.
--   * Wert je Fundstelle oder Gegner nur aus eigenen Auktionspreisen. Ohne
--     Preis ist der Wert unbekannt, nie 0.
--   * Chancen stammen aus Classic; fehlt eine, steht "Chance unbekannt".
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.Farming = {}
local FM  = WeintCodex.Farming
local PT  = WeintCodex.ProfTools
local PRO = WeintCodex.Professions
local C   = WeintCodex.Colors
local FS  = WeintCodex.FarmSpots or { kinds = {}, zones = {}, items = {}, from = {}, fish = {}, mobs = {} }

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end

FM.CATS = {
    { key = "worth",   text = "Lohnt sich" },
    { key = "herb",    text = "Kräuter" },
    { key = "ore",     text = "Erz & Steine" },
    { key = "cloth",   text = "Stoff" },
    { key = "leather", text = "Leder" },
    { key = "elem",    text = "Elementares" },
    { key = "food",    text = "Kochen" },
    { key = "fish",    text = "Fisch" },
    { key = "misc",    text = "Sonstiges" },
}
FM.MAX_ZONES = 8
FM.MAX_PINS = 160
FM.OVER = 2            -- so viele Stufen ueber dir gelten noch als passend
FM.MIN_SPAWNS = 12     -- "Lohnt sich": weniger Lagen im Gebiet sind kein Farmen
FM.cat = "worth"

--------------------------------------------------
-- Bestand entpacken
--------------------------------------------------

local CODE = {}
do
    local a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+-"
    for i = 1, #a do CODE[a:byte(i)] = i - 1 end
end

-- Vier Zeichen ab Stelle i -> x, y (0..1).
local function At(s, i)
    local a, b, c, d = s:byte(i, i + 3)
    return (CODE[a] * 64 + CODE[b]) / 4095, (CODE[c] * 64 + CODE[d]) / 4095
end

function FM.Points(s)
    local out = {}
    for i = 1, #s - 3, 4 do
        local x, y = At(s, i)
        out[#out + 1] = { x, y }
    end
    return out
end

function FM.Mob(npc)
    local s = FS.mobs[npc]
    if not s then return nil end
    local name, lo, hi, e, side = s:match("^(.-)\t(%d+)\t(%d+)\t(e?)\t(%a*)$")
    if not name then return nil end
    return { id = npc, name = name, lo = tonumber(lo), hi = tonumber(hi), elite = e == "e", friend = side ~= "" and side or nil }
end

local kindText = {}
local function ZoneKinds(map)
    local z = kindText[map]
    if z then return z end
    z = {}
    local e = FS.zones[map]
    for i, pts in ((e and e[3]) or ""):gmatch("(%d+):([^;]+)") do z[tonumber(i)] = pts end
    kindText[map] = z
    return z
end

local function MapName(map)
    local QM = WeintCodex.QuestMap
    return (QM and QM.MapName and QM.MapName(map)) or ("Karte " .. map)
end

function FM.ZoneLevel(map)
    local d = WeintCodex.ZoneInfoData and WeintCodex.ZoneInfoData[map]
    if d and d.lvl then return d.lvl[1], d.lvl[2] end
    return nil
end

local function Level()
    local l = _G.UnitLevel and Plain(_G.UnitLevel("player"))
    return type(l) == "number" and l > 0 and l or nil
end

local function Side()
    local f = _G.UnitFactionGroup and Plain(_G.UnitFactionGroup("player"))
    return (f == "Alliance" and "A") or (f == "Horde" and "H") or nil
end

-- Eigene Fertigkeit in Kraeuterkunde/Bergbau, oder nil.
function FM.Skill(kind)
    local s = PRO.Skills and PRO.Skills()
    s = s and s[kind == "herb" and "herbalism" or "mining"]
    return s and type(s.rank) == "number" and s.rank or nil
end

--------------------------------------------------
-- Kraeuter und Adern: Gebiete bewerten
--------------------------------------------------

-- Laenge eines kurzen Rundwegs durch n Stellen auf der belegten Flaeche.
local CELL = 300
local function LoopLength(n, cells)
    return 0.7124 * math.sqrt(n * cells * CELL * CELL)
end

-- Ein Gebiet: Zahl der Stellen (jede Lage einmal), Rundweg, Dichte, Wert je
-- Stelle. `use(i)` sagt, ob Sorte i zaehlt. Stehen an einer Lage mehrere
-- Sorten zur Wahl, zaehlt jede anteilig - es steht immer nur eine da.
function FM.ScoreZone(map, use, price)
    local e = FS.zones[map]
    if not e then return nil end
    local share, worth, known = {}, {}, {}
    local n = 0
    local kinds = {}
    for i, pts in pairs(ZoneKinds(map)) do
        local k = FS.kinds[i]
        if use(i, k) and not k[5] then
            local p = price and price(k[3])
            for j = 1, #pts - 3, 4 do
                local key = pts:sub(j, j + 3)
                if not share[key] then n = n + 1 share[key] = 0 end
                share[key] = share[key] + 1
                if p then worth[key] = (worth[key] or 0) + p known[key] = (known[key] or 0) + 1 end
            end
        end
    end
    if n == 0 then return nil end
    for i, pts in pairs(ZoneKinds(map)) do
        local k = FS.kinds[i]
        if use(i, k) then
            local w = 0
            for j = 1, #pts - 3, 4 do
                local s = share[pts:sub(j, j + 3)]
                w = w + 1 / math.max(1, s or 1)
            end
            kinds[#kinds + 1] = { i = i, item = k[3], name = k[4], n = #pts / 4, w = w, rare = k[5] }
        end
    end
    local cells, nc, sum, priced = {}, 0, 0, 0
    for key in pairs(share) do
        local x, y = At(key, 1)
        local c = math.floor(x * e[1] / CELL) * 1000 + math.floor(y * e[2] / CELL)
        if not cells[c] then cells[c] = true nc = nc + 1 end
        if known[key] then sum = sum + worth[key] / known[key] priced = priced + 1 end
    end
    table.sort(kinds, function(a, b) if a.rare ~= b.rare then return not a.rare end if a.w ~= b.w then return a.w > b.w end return a.i < b.i end)
    local len = math.max(100, LoopLength(n, nc))
    local lo, hi = FM.ZoneLevel(map)
    return { map = map, n = n, length = len, dense = n / len * 100, kinds = kinds, lo = lo, hi = hi,
             each = priced * 2 >= n and sum / priced or nil }
end

-- Alle Gebiete einer Art, das ergiebigste zuerst. `rank`: was darueber
-- liegt, zaehlt nicht. Zweites Ergebnis: nach Wert geordnet (true) oder,
-- weil Preise fehlen, nach Dichte.
function FM.GatherZones(kind, rank)
    local out, priced = {}, 0
    local use = function(_, k) return k[1] == kind and (not rank or k[2] <= rank) end
    for map in pairs(FS.zones) do
        local z = FM.ScoreZone(map, use, PT.Price)
        if z and z.n >= 15 then
            out[#out + 1] = z
            if z.each then priced = priced + 1 end
        end
    end
    local byWorth = #out > 0 and priced * 2 >= #out
    table.sort(out, function(a, b)
        local va = byWorth and (a.each or 0) * a.dense or a.dense
        local vb = byWorth and (b.each or 0) * b.dense or b.dense
        if va ~= vb then return va > vb end
        return a.map < b.map
    end)
    return out, byWorth
end

--------------------------------------------------
-- Ein Gegenstand: seine Gebiete
--------------------------------------------------

local kindsOf
local function KindsOf(id)
    if not kindsOf then
        kindsOf = {}
        for i, k in ipairs(FS.kinds) do
            kindsOf[k[3]] = kindsOf[k[3]] or {}
            table.insert(kindsOf[k[3]], i)
        end
        for item, s in pairs(FS.from) do
            local list = {}
            for i in s:gmatch("%d+") do list[#list + 1] = tonumber(i) end
            kindsOf[item] = kindsOf[item] or list
        end
    end
    return kindsOf[id]
end

-- Dichteste Stelle (Kreis von 150 m): Mittelpunkt und Zahl.
local function Hot(points, e)
    local bins = {}
    for _, p in ipairs(points) do
        local c = math.floor(p[1] * e[1] / 200) * 1000 + math.floor(p[2] * e[2] / 200)
        local b = bins[c]
        if not b then b = { 0, 0, 0 } bins[c] = b end
        b[1], b[2], b[3] = b[1] + p[1], b[2] + p[2], b[3] + 1
    end
    local best, bc
    for c, b in pairs(bins) do
        if not best or b[3] > best[3] or (b[3] == best[3] and c < bc) then best, bc = b, c end
    end
    if not best then return nil end
    return best[1] / best[3], best[2] / best[3], best[3]
end

local function NodeZones(id)
    local list = KindsOf(id)
    if not list then return nil end
    local want = {}
    for _, i in ipairs(list) do want[i] = true end
    local out = {}
    for map in pairs(FS.zones) do
        local any
        for i in pairs(ZoneKinds(map)) do if want[i] then any = true end end
        if any then
            -- Anteilig zaehlen: alle Sorten derselben Art gehen in die Teilung ein.
            local seen, share = {}, {}
            for i, pts in pairs(ZoneKinds(map)) do
                if not FS.kinds[i][5] or want[i] then
                    for j = 1, #pts - 3, 4 do
                        local key = pts:sub(j, j + 3)
                        share[key] = (share[key] or 0) + 1
                        if want[i] then seen[key] = (seen[key] or 0) + 1 end
                    end
                end
            end
            local pts, w = {}, 0
            for key, k in pairs(seen) do
                local x, y = At(key, 1)
                pts[#pts + 1] = { x, y }
                w = w + k / share[key]
            end
            table.sort(pts, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a[2] < b[2] end)
            local x, y, k = Hot(pts, FS.zones[map])
            local lo, hi = FM.ZoneLevel(map)
            local need
            for i in pairs(want) do
                if ZoneKinds(map)[i] then need = math.min(need or 999, FS.kinds[i][2]) end
            end
            out[#out + 1] = { how = "node", map = map, score = w, n = #pts, x = x, y = y, spot = k, pts = pts, lo = lo, hi = hi, skill = need }
        end
    end
    table.sort(out, function(a, b) if a.score ~= b.score then return a.score > b.score end return a.map < b.map end)
    while #out > FM.MAX_ZONES do out[#out] = nil end
    return #out > 0 and out or nil
end

local function MobZones(id)
    local s = FS.items[id]
    if not s then return nil end
    local out, cat = {}, s:match("^(%a+)|")
    local side = Side()
    for part in s:sub(#cat + 2):gmatch("[^|]+") do
        local map, score, x, y, k, mobs, pts = part:match("^(%d+),([%d.]+),([%d.]+),([%d.]+),(%d+),([^,]*),(.*)$")
        if map then
            local z = { how = "mob", map = tonumber(map), score = tonumber(score), x = tonumber(x) / 100, y = tonumber(y) / 100,
                        spot = tonumber(k), packed = pts, mobs = {} }
            for m in mobs:gmatch("[^/]+") do
                local npc, n, c, how = m:match("^(%d+)%*(%d+)%*([%d.?]+)%*(%a)$")
                local mob = npc and FM.Mob(tonumber(npc))
                if mob then
                    mob.n, mob.chance, mob.skin = tonumber(n), tonumber(c), how == "s"
                    z.mobs[#z.mobs + 1] = mob
                    if mob.lo > 0 then
                        z.lo = math.min(z.lo or 99, mob.lo)
                        z.hi = math.max(z.hi or 0, mob.hi)
                    end
                    z.elite = z.elite or mob.elite
                end
            end
            -- Deine eigene Fraktion greifst du nicht an: solche Gegner
            -- heraus, und das Gebiet mit, wenn es vor allem sie waren.
            local all, mine = 0, 0
            for j = #z.mobs, 1, -1 do
                local m = z.mobs[j]
                all = all + m.n
                if side and m.friend == side then mine = mine + m.n table.remove(z.mobs, j) end
            end
            if mine * 2 <= all and #z.mobs > 0 then out[#out + 1] = z end
        end
    end
    return #out > 0 and out or nil, cat
end

-- Fisch: Anteil am Fang je Gebiet, ohne Lage.
local function FishZones(id)
    local s = FS.fish[id]
    if not s then return nil end
    local out = {}
    for map, pct in s:gmatch("(%d+),([%d.]+)") do
        map = tonumber(map)
        local lo, hi = FM.ZoneLevel(map)
        out[#out + 1] = { how = "fish", map = map, score = tonumber(pct), pct = tonumber(pct), lo = lo, hi = hi }
    end
    while #out > FM.MAX_ZONES do out[#out] = nil end
    return #out > 0 and out or nil
end

-- Gebiete eines Gegenstands, oder nil. Erst Pflanze/Ader, dann Fisch, dann
-- Gegner; `also`: es faellt auch von Gegnern.
local itemCache, cacheSide = setmetatable({}, { __mode = "v" }), nil
function FM.Item(id)
    -- Die Gebiete haengen an deiner Fraktion (eigene Leute zaehlen nicht).
    if cacheSide ~= Side() then
        cacheSide = Side()
        for k in pairs(itemCache) do itemCache[k] = nil end
        FM.ForgetLists()
    end
    local e = itemCache[id]
    if e then return e.zones and e or nil end
    e = { id = id }
    e.zones = NodeZones(id)
    if not e.zones then e.zones = FishZones(id) end
    if e.zones then e.also = FS.items[id] ~= nil else e.zones, e.cat = MobZones(id) end
    itemCache[id] = e
    return e.zones and e or nil
end

-- Passt das Gebiet zu deiner Stufe? nil = unbekannt.
function FM.Fits(z, level)
    level = level or Level()
    if not level or not z.lo then return nil end
    if z.elite then return false end
    -- Bei Gegnern zaehlt der staerkste, bei Kraut und Fisch das Gebiet.
    local top = z.how == "mob" and z.hi or z.lo
    return top <= level + FM.OVER
end

-- Vorschlag: das ergiebigste passende Gebiet; passt keins, das leichteste.
function FM.Best(e, level)
    level = level or Level()
    for i, z in ipairs(e.zones) do
        if FM.Fits(z, level) ~= false then return i, true end
    end
    local best, bi
    for i, z in ipairs(e.zones) do
        local v = (z.hi or 99) + (z.elite and 5 or 0)
        if not best or v < best then best, bi = v, i end
    end
    return bi or 1, false
end

--------------------------------------------------
-- Lohnt sich: Wert je Gegner aus deinen Preisen
--------------------------------------------------

-- Je Gegner die Summe aus Chance x Preis ueber alle Materialien, die der
-- Bestand von ihm kennt - eine Untergrenze (Geld, Ausruestung und Plunder
-- fehlen). Leder zaehlt nur, wenn du kuerschnern kannst.
function FM.WorthMobs(level)
    level = level or Level()
    local skinner = PRO.Skills and PRO.Skills()
    skinner = skinner and skinner.skinning ~= nil
    local mobs, anyPrice = {}, false
    for id in pairs(FS.items) do
        local price = PT.Price(id)
        if price then
            anyPrice = true
            for _, z in ipairs((MobZones(id)) or {}) do
                for _, m in ipairs(z.mobs) do
                    if m.chance and not m.elite and (not m.skin or skinner)
                        and (not level or (m.hi <= level + FM.OVER and m.hi >= level - 12)) then
                        local e = mobs[m.id]
                        if not e then
                            e = { mob = m, items = {}, value = 0, zones = {} }
                            mobs[m.id] = e
                        end
                        if not e.items[id] then
                            e.items[id] = m.chance / 100 * price
                            e.value = e.value + e.items[id]
                        end
                        local q = e.zones[z.map]
                        if not q or m.n > q.n then e.zones[z.map] = { map = z.map, n = m.n, item = id, x = z.x, y = z.y } end
                    end
                end
            end
        end
    end
    local out = {}
    for _, e in pairs(mobs) do
        local best
        for _, q in pairs(e.zones) do if not best or q.n > best.n or (q.n == best.n and q.map < best.map) then best = q end end
        if best and best.n >= FM.MIN_SPAWNS then
            local top, tv
            for id, v in pairs(e.items) do if not tv or v > tv or (v == tv and id < top) then top, tv = id, v end end
            e.zone, e.top = best, top
            out[#out + 1] = e
        end
    end
    table.sort(out, function(a, b) if a.value ~= b.value then return a.value > b.value end return a.mob.id < b.mob.id end)
    return out, anyPrice
end

--------------------------------------------------
-- Listen
--------------------------------------------------

-- Gegenstaende einer Rubrik, die fuer deine Stufe leichtesten zuerst.
local listCache = {}
function FM.ForgetLists() for k in pairs(listCache) do listCache[k] = nil end end
function FM.List(cat)
    if listCache[cat] then return listCache[cat] end
    local ids, seen = {}, {}
    local function add(id) if not seen[id] and FM.Item(id) then seen[id] = true ids[#ids + 1] = id end end
    if cat == "herb" or cat == "ore" then
        for _, k in ipairs(FS.kinds) do if k[1] == cat then add(k[3]) end end
        for id, s in pairs(FS.from) do
            local k = FS.kinds[tonumber(s:match("^%d+"))]
            if k and k[1] == cat then add(id) end
        end
    elseif cat == "fish" then
        for id in pairs(FS.fish) do add(id) end
    end
    if cat ~= "fish" and cat ~= "herb" then
        for id, s in pairs(FS.items) do if s:match("^%a+") == cat then add(id) end end
    end
    local key = {}
    for _, id in ipairs(ids) do
        local e, lo = FM.Item(id), nil
        for _, z in ipairs(e.zones) do
            local v = z.skill or z.hi
            if v then lo = math.min(lo or 999, v) end
        end
        key[id] = lo or 999
    end
    table.sort(ids, function(a, b) if key[a] ~= key[b] then return key[a] < key[b] end return a < b end)
    listCache[cat] = ids
    return ids
end

function FM.Search(query)
    local q = WeintCodex.Upper(query or "")
    local out = {}
    for _, c in ipairs(FM.CATS) do
        if c.key ~= "worth" then
            for _, id in ipairs(FM.List(c.key)) do
                local n = PRO.ItemName(id)
                if type(n) == "string" and WeintCodex.Upper(n):find(q, 1, true) then out[#out + 1] = id end
            end
        end
    end
    return out
end

local function LevelText(z)
    if not z.lo then return nil end
    return "St. " .. (z.lo == z.hi and z.lo or (z.lo .. "–" .. z.hi)) .. (z.elite and " Elite" or "")
end

local function Num(v, d)
    return (string.format("%." .. (d or 1) .. "f", v):gsub("%.", ","))
end

-- Kurztext rechts in der Liste: bestes Gebiet.
local function BestText(e)
    local i = FM.Best(e)
    local z = e.zones[i]
    local t = MapName(z.map)
    if z.how == "fish" then return t .. " · " .. Num(z.pct, 0) .. " %" end
    if z.how == "node" then return t .. " · " .. z.n .. " Stellen" end
    return t .. (LevelText(z) and (" · " .. LevelText(z)) or "")
end

--------------------------------------------------
-- Farmroute (Sammel-Atlas)
--------------------------------------------------

-- Alle Stellen eines Gebiets, die du abbauen kannst (oder die einer Sorte).
function FM.RoutePoints(map, use)
    local seen, out = {}, {}
    for i, pts in pairs(ZoneKinds(map)) do
        if use(i, FS.kinds[i]) then
            for j = 1, #pts - 3, 4 do
                local key = pts:sub(j, j + 3)
                if not seen[key] then
                    seen[key] = true
                    local x, y = At(key, 1)
                    out[#out + 1] = { x, y }
                end
            end
        end
    end
    table.sort(out, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a[2] < b[2] end)
    return out
end

local ask
function FM.MakeRoute(map, points)
    local GA = WeintCodex.UIGatherAtlas
    local function Say(t) print(WeintCodex.AC .. "[WeintCodex]|r " .. t) end
    if not (GA and GA.SetRoute and GA.Active()) then
        Say("Dafür muss der Sammel-Atlas an sein (Komfort → Sammeln).")
        return false
    end
    -- Eine vorhandene Route nie still ersetzen: zweiter Klick bestaetigt.
    local now = _G.GetTime and Plain(_G.GetTime()) or 0
    if GA.Route(map) and not (ask and ask.map == map and now - ask.t < 8) then
        ask = { map = map, t = now }
        Say("In " .. MapName(map) .. " gibt es schon eine Farmroute. Noch einmal klicken ersetzt sie.")
        return nil
    end
    ask = nil
    local n = GA.SetRoute(map, points, "collected")
    if n == 0 then return false end
    GA.Follow(map)
    Say("Farmroute in " .. MapName(map) .. " mit " .. n .. " Halten angelegt. Der Questpfeil führt dich, auf der Karte siehst du sie auch.")
    return true
end

--------------------------------------------------
-- Karte mit Punkten (Detailbereich)
--------------------------------------------------

local block
local function Block(parent)
    if not block then
        block = CreateFrame("Frame", nil, parent)
        block.rows, block.pins = {}, {}
    end
    block:SetParent(parent)
    for _, r in ipairs(block.rows) do r:Hide() end
    for _, p in ipairs(block.pins) do p:Hide() end
    return block
end

local function Pin(w, i, x, y, size, col, alpha)
    local BP = WeintCodex.BooksPage
    local p = block.pins[i]
    if not p then
        p = CreateFrame("Frame", nil, w)
        p.t = p:CreateTexture(nil, "OVERLAY")
        p.t:SetAllPoints(p)
        p.t:SetTexture("Interface\\AddOns\\WeintCodex\\media\\ui\\disc")
        block.pins[i] = p
    end
    p:SetParent(w)
    p:SetFrameLevel((w:GetFrameLevel() or 1) + 2)
    p:SetSize(size, size)
    p:ClearAllPoints()
    p:SetPoint("CENTER", w, "TOPLEFT", (Plain(w:GetWidth()) or 0) * x, -(Plain(w:GetHeight()) or 0) * y)
    p.t:SetVertexColor(col[1], col[2], col[3], alpha or 1)
    p:Show()
    BP.mapExtra[#BP.mapExtra + 1] = p
end

-- Karte `map` mit den Punkten; die beste Stelle golden.
function FM.PaintMap(parent, width, map, pts, hx, hy)
    local BP = WeintCodex.BooksPage
    local w = BP.MapWidget(parent, width)
    BP.PaintMap(w, map, hx or 0.5, hy or 0.5)
    w.ring:SetShown(hx ~= nil)
    w.dot:SetShown(hx ~= nil)
    -- Bei sehr vielen gleichmaessig ausduennen statt abzuschneiden.
    local step = math.max(1, #pts / FM.MAX_PINS)
    local n, i = 0, 1
    while i <= #pts do
        n = n + 1
        local p = pts[math.floor(i)]
        Pin(w, n, p[1], p[2], 5, C.accentBright or C.accent, 0.9)
        i = i + step
    end
    if hx then Pin(w, n + 1, hx, hy, 11, C.gold, 1) end
    FM.pinsShown = n
    return w
end

local ZROW = 34
local function ZoneRow(f, i, width)
    local r = f.rows[i]
    if not r then
        r = CreateFrame("Button", nil, f)
        r:SetHeight(ZROW)
        r.sel = r:CreateTexture(nil, "BACKGROUND")
        r.sel:SetAllPoints(r)
        r.sel:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.16)
        local hl = r:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints(r)
        hl:SetColorTexture(1, 1, 1, 0.06)
        r.b = WeintCodex.Label(r, "", { size = 11, color = "textMuted", justify = "RIGHT" })
        r.b:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -4)
        r.a = WeintCodex.Label(r, "", { size = 12, color = "textBright" })
        r.a:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -3)
        r.a:SetPoint("RIGHT", r.b, "LEFT", -6, 0)
        r.a:SetWordWrap(false)
        r.c = WeintCodex.Label(r, "", { size = 10, color = "textDim" })
        r.c:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 6, 4)
        r.c:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        r.c:SetWordWrap(false)
        r:SetScript("OnClick", function(self) if self.pick then self.pick() end end)
        f.rows[i] = r
    end
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -(i - 1) * (ZROW + 2))
    r:SetWidth(width)
    r:Show()
    return r
end

local function ZoneSub(z)
    if z.how == "fish" then return Num(z.pct, 0) .. " % des Fangs im offenen Wasser" end
    if z.how == "node" then
        return z.n .. " mögliche Stellen" .. (z.score < z.n * 0.9 and (" · rechnerisch " .. math.floor(z.score + 0.5) .. " (dort wachsen auch andere Sorten)") or "")
    end
    local names = {}
    for i, m in ipairs(z.mobs) do if i <= 2 then names[#names + 1] = m.name end end
    return table.concat(names, ", ")
end

-- Gebiete eines Gegenstands zum Anklicken, darunter die Karte des gewaehlten.
function FM.ZoneBlock(parent, width, e, redraw)
    local f = Block(parent)
    f:SetWidth(width)
    local level = Level()
    for i, z in ipairs(e.zones) do
        local r = ZoneRow(f, i, width)
        local fits = FM.Fits(z, level)
        r.a:SetText(MapName(z.map))
        local lt = LevelText(z)
        r.b:SetText(lt or "")
        local c = (fits == false and C.warningBright) or C.textMuted
        r.b:SetTextColor(c[1], c[2], c[3])
        r.c:SetText(ZoneSub(z))
        r.sel:SetShown(i == e.sel)
        r.pick = function() e.sel = i if redraw then redraw() end end
    end
    local y = #e.zones * (ZROW + 2) + 6
    local z = e.zones[e.sel]
    if z and z.x and WeintCodex.BooksPage and WeintCodex.BooksPage.MapWidget then
        local w = FM.PaintMap(f, width, z.map, z.pts or FM.Points(z.packed or ""), z.x, z.y)
        w:ClearAllPoints()
        w:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -y)
        w:Show()
        y = y + (Plain(w:GetHeight()) or 0)
    end
    f:SetHeight(math.max(1, y))
    f:Show()
    return f
end

--------------------------------------------------
-- Detailbereich
--------------------------------------------------

local function ChanceText(m)
    local c = m.chance and ((m.chance >= 10 and Num(m.chance, 0) or Num(m.chance, 1)) .. " %") or "Chance unbekannt"
    if m.skin and m.chance and m.chance > 100 then c = "etwa " .. Num(m.chance / 100, 1) .. " Stück" end
    return c
end

-- Abschnitt "wo": auch auf der Merkliste. `redraw` zeichnet die Seite neu.
function FM.WhereBlocks(id, blocks, redraw)
    local e = FM.Item(id)
    if not e then return false end
    FM.current = e          -- festhalten: der Zwischenspeicher ist schwach
    if not (e.sel and e.zones[e.sel]) then e.sel = (FM.Best(e)) end
    local z = e.zones[e.sel]
    blocks[#blocks + 1] = { type = "custom", create = function(parent, width) return FM.ZoneBlock(parent, width, e, redraw) end }
    if z.how == "mob" then
        local rows = {}
        for _, m in ipairs(z.mobs) do
            rows[#rows + 1] = { label = m.name .. " (" .. (m.lo == m.hi and m.lo or (m.lo .. "–" .. m.hi)) .. (m.elite and ", Elite" or "") .. ")",
                                value = ChanceText(m) }
        end
        blocks[#blocks + 1] = { type = "rows", rows = rows }
        local skin
        for _, m in ipairs(z.mobs) do skin = skin or m.skin end
        if skin then blocks[#blocks + 1] = { type = "text", text = "Durch Kürschnern." } end
    end
    if z.x then
        blocks[#blocks + 1] = { type = "button", label = "Questpfeil zur besten Stelle", style = "primary",
            onClick = function() PT.GuideTo(z.map, z.x * 100, z.y * 100, PRO.ItemName(id) .. " · " .. MapName(z.map)) end }
    end
    if z.how == "node" then
        local want = {}
        for _, i in ipairs(KindsOf(id) or {}) do want[i] = true end
        blocks[#blocks + 1] = { type = "button", label = "Farmroute anlegen und folgen",
            onClick = function() FM.MakeRoute(z.map, FM.RoutePoints(z.map, function(i) return want[i] end)) end }
        blocks[#blocks + 1] = { type = "text", text = (z.skill and z.skill > 1 and ("Braucht Fertigkeit " .. z.skill .. ". ") or "")
            .. "Die Punkte sind mögliche Stellen – zugleich steht nur an einem Teil davon etwas." .. (e.also and " Fällt auch von Gegnern." or "") .. " Von Spielern gesammelt." }
    elseif z.how == "fish" then
        blocks[#blocks + 1] = { type = "text", text = "Im ganzen Gebiet gleich, die Stelle ist egal. Nur im offenen Wasser gerechnet, ohne Schwärme. Von Spielern gesammelt." }
    else
        blocks[#blocks + 1] = { type = "text", text = "Goldener Punkt: hier stehen die ergiebigsten Gegner am dichtesten (" .. z.spot
            .. " Plätze im Umkreis von 150 Metern). Chancen aus Classic, von Spielern gesammelt; Dungeons sind nicht dabei." }
    end
    return true
end

function FM.ItemInspector(id)
    local blocks = { { type = "header", text = PRO.ItemName(id) } }
    local rows = {}
    local mine, others = PT.Have(id)
    rows[#rows + 1] = { label = "Du hast", value = tostring(mine) .. (others > 0 and ("  (+" .. others .. " Twinks)") or "") }
    local p = PT.Price(id)
    rows[#rows + 1] = { label = "Auktionshaus", value = p and PT.MoneyText(p) or "nie gesehen" }
    blocks[#blocks + 1] = { type = "rows", rows = rows }
    FM.WhereBlocks(id, blocks, function() PT.Draw("farmen") end)
    blocks[#blocks + 1] = { type = "divider" }
    blocks[#blocks + 1] = { type = "button", label = "Auf die Merkliste", onClick = function()
        PT.AddWatchItem(id, 20)
        print(WeintCodex.AC .. "[WeintCodex]|r " .. PRO.ItemName(id) .. ": 20 auf der Merkliste (Menge dort änderbar).")
    end }
    return blocks
end

local function Usable(kind)
    local rank = FM.Skill(kind)
    return function(_, k) return k[1] == kind and (not rank or k[2] <= rank) end
end

function FM.ZoneInspector(kind, map)
    local z = FM.ScoreZone(map, Usable(kind), PT.Price)
    local blocks = { { type = "header", text = MapName(map) } }
    if not z then return blocks end
    local rows = { { label = "Mögliche Stellen", value = tostring(z.n) },
                   { label = "Je 100 m Rundweg", value = Num(z.dense) },
                   { label = "Wert je Stelle", value = z.each and PT.MoneyText(math.floor(z.each + 0.5)) or "Preise fehlen" } }
    if z.lo then table.insert(rows, 1, { label = "Gebiet", value = LevelText(z) }) end
    blocks[#blocks + 1] = { type = "rows", rows = rows }
    local pts = FM.RoutePoints(map, Usable(kind))
    blocks[#blocks + 1] = { type = "custom", create = function(parent, width) return FM.PaintMap(Block(parent), width, map, pts) end }
    blocks[#blocks + 1] = { type = "button", label = "Farmroute anlegen und folgen", style = "primary",
        onClick = function() FM.MakeRoute(map, pts) end }
    rows = {}
    for i, k in ipairs(z.kinds) do
        if i > 8 then break end
        rows[#rows + 1] = { label = PRO.ItemName(k.item) .. (k.rare and " (selten)" or ""),
                            value = k.rare and "statt anderer" or (k.w / z.n < 0.01 and "unter 1 %" or (math.floor(k.w / z.n * 100 + 0.5) .. " %")) }
    end
    blocks[#blocks + 1] = { type = "header", text = "Was dort steht" }
    blocks[#blocks + 1] = { type = "rows", rows = rows }
    blocks[#blocks + 1] = { type = "text", text = "Anteil der Stellen. Wo mehrere Sorten möglich sind, zählt jede anteilig. Zugleich steht nur an einem Teil der Stellen etwas. Von Spielern gesammelt." }
    return blocks
end

function FM.Inspector()
    if FM.selItem then return FM.ItemInspector(FM.selItem) end
    if FM.selZone and (FM.cat == "herb" or FM.cat == "ore") then return FM.ZoneInspector(FM.cat, FM.selZone) end
    return nil
end

function FM.OpenItem(id, map)
    local e = FM.Item(id)
    if e then
        e.sel = nil
        for i, z in ipairs(e.zones) do if z.map == map then e.sel = i end end
    end
    FM.current = e
    FM.selItem, FM.selZone = id, nil
    PT.Draw("farmen")
end

--------------------------------------------------
-- Seite
--------------------------------------------------

local bar, search
local function Bar(body, w)
    if bar and bar.wcW ~= w then bar:Hide() bar = nil end
    if not bar then
        local sel = 1
        for i, c in ipairs(FM.CATS) do if c.key == FM.cat then sel = i end end
        bar = WeintCodex.CreateSegmentedControl(body, { items = FM.CATS, selected = sel, backdrop = "surface2", maxWidth = w,
            onSelect = function(key)
                FM.cat, FM.selItem, FM.selZone, FM.query = key, nil, nil, ""
                if search then search:SetText("") search:ClearFocus() end
                PT.Draw("farmen")
            end })
        bar.wcW = w
        FM.bar = bar
    end
    bar:SetParent(body)
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", body, "TOPLEFT", 0, 0)
    bar:Show()
    return (Plain(bar:GetHeight()) or 38) + 10
end

FM.query = ""
local function Search(f)
    if not search then
        local eb = CreateFrame("EditBox", nil, f.Card, "InputBoxTemplate")
        eb:SetSize(180, 20)
        eb:SetAutoFocus(false)
        eb:SetPoint("TOPRIGHT", f.Card, "TOPRIGHT", -18, -14)
        eb:SetScript("OnTextChanged", function(self, user)
            if not user then return end
            FM.query = self:GetText() or ""
            PT.Draw("farmen")
            PT.KeepTyping(self)
        end)
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        search = eb
        FM.search = eb
    end
    search:Show()
end

-- PT.Draw ruft das vor jedem Zeichnen: Teile dieser Seite weg, wenn ein
-- anderes Werkzeug dran ist.
function FM.Sync(active)
    if bar and not active then bar:Hide() end
    if search and not active then search:Hide() end
end

local function ItemRows(ui, body, y, w, ids)
    for _, id in ipairs(ids) do
        local e = FM.Item(id)
        local _, fits = FM.Best(e)
        y = ui.Row(body, y, w, PRO.ItemName(id), BestText(e), { item = id,
            tone = FM.selItem == id and "accent" or "textNormal", rightTone = fits and "textMuted" or "textDim",
            onClick = function() FM.OpenItem(id) end })
    end
    return y
end

local function DrawGather(ui, body, y, w, kind)
    local rank = FM.Skill(kind)
    local level = Level()
    local list, byWorth = FM.GatherZones(kind, rank)
    local prof = kind == "herb" and "Kräuterkunde" or "Bergbau"
    if not rank then
        y = ui.Note(body, y, w, prof .. " hast du nicht gelernt – gezeigt wird, was es überhaupt gibt.")
    end
    local fit, above = {}, {}
    for _, z in ipairs(list) do
        local t = (z.lo and level and z.lo > level + FM.OVER) and above or fit
        t[#t + 1] = z
    end
    local function Zones(t, max)
        for i, z in ipairs(t) do
            if i > max then break end
            local right = z.n .. " Stellen · " .. Num(z.dense) .. " je 100 m"
            if z.each then right = right .. " · " .. PT.MoneyText(math.floor(z.each + 0.5)) end
            y = ui.Row(body, y, w, MapName(z.map) .. (LevelText(z) and WeintCodex.ColorText("textDim", "  " .. LevelText(z)) or ""), right,
                { tone = (FM.selZone == z.map and not FM.selItem) and "accent" or "textNormal",
                  onClick = function() FM.selZone, FM.selItem = z.map, nil PT.Draw("farmen") end })
        end
    end
    y = ui.Head(body, y, w, rank and ("Beste Gebiete für " .. prof .. " " .. rank) or "Gebiete", byWorth and "nach Wert" or "nach Dichte")
    if #fit == 0 then y = ui.Note(body, y, w, "Kein Gebiet auf deiner Stufe mit nennenswert vielen Stellen, die du schon abbauen kannst.") end
    Zones(fit, 8)
    if #above > 0 then
        y = ui.Head(body, y - 6, w, "Über deiner Stufe", "")
        Zones(above, 4)
    end
    y = ui.Note(body, y - 4, w, (byWorth and "Geordnet nach Wert je Meter Weg (deine Auktionspreise, ein Stück je Stelle)." or
        "Geordnet nach Dichte. Nach einem Scan im Auktionshaus ordnet Codex nach dem Wert.")
        .. " Klick: Karte und Farmroute. Gezählt sind mögliche Stellen, nie alle zugleich besetzt.")
    y = ui.Head(body, y - 4, w, "Nach Sorte", "bestes Gebiet")
    return ItemRows(ui, body, y, w, FM.List(kind))
end

local function DrawWorth(ui, body, y, w)
    local list, priced = FM.WorthMobs()
    if not priced then
        return ui.Note(body, y, w, "Dafür braucht Codex Preise: einmal das Auktionshaus scannen, dann steht hier, welche Gegner auf deiner Stufe an Material am meisten einbringen. Die anderen Reiter gehen ohne Preise.")
    end
    local lvl = Level()
    y = ui.Head(body, y, w, lvl and ("Gegner um Stufe " .. lvl) or "Gegner", "Material je Gegner")
    if #list == 0 then
        return ui.Note(body, y, w, "Auf deiner Stufe kennt der Bestand gerade keinen Gegner, für dessen Material du einen Preis hast.")
    end
    for i, e in ipairs(list) do
        if i > 15 then break end
        local m = e.mob
        y = ui.Row(body, y, w, m.name .. WeintCodex.ColorText("textDim", "  St. " .. (m.lo == m.hi and m.lo or (m.lo .. "–" .. m.hi)) .. " · " .. MapName(e.zone.map) .. " · vor allem " .. PRO.ItemName(e.top)),
            "Ø " .. PT.MoneyText(math.floor(e.value + 0.5)),
            { item = e.top, tone = "textNormal", onClick = function() FM.OpenItem(e.top, e.zone.map) end })
    end
    return ui.Note(body, y - 4, w, "Durchschnitt je Gegner: Chance mal dein Auktionspreis, über alle Materialien, die der Bestand kennt. Geld, Ausrüstung und Plunder fehlen, die Auktionsgebühr ist nicht abgezogen"
        .. ((PRO.Skills and (PRO.Skills() or {}).skinning) and "" or "; Leder ist nicht dabei, weil du nicht kürschnerst") .. ". Wie schnell die Gegner wiederkommen, weiß Codex nicht.")
end

function FM.Draw(body, w, f, ui)
    f.Title:SetText("Farmen")
    f.Action:Hide()
    if f.Orders then f.Orders:Hide() end
    Search(f)
    local y = -Bar(body, w)
    if FM.query ~= "" then
        local ids = FM.Search(FM.query)
        y = ui.Head(body, y, w, "Gefunden", tostring(#ids))
        if #ids == 0 then return ui.Note(body, y, w, "Nichts gefunden. Im Bestand sind Materialien, die ein Beruf braucht.") end
        return ItemRows(ui, body, y, w, ids)
    end
    if FM.cat == "worth" then return DrawWorth(ui, body, y, w) end
    if FM.cat == "herb" or FM.cat == "ore" then return DrawGather(ui, body, y, w, FM.cat) end
    y = ui.Head(body, y, w, "Material", FM.cat == "fish" and "Anteil am Fang" or "bestes Gebiet für dich")
    y = ItemRows(ui, body, y, w, FM.List(FM.cat))
    return ui.Note(body, y - 4, w, FM.cat == "fish" and "Was an der Angel hängt, hängt nur vom Gebiet ab. Von Spielern gesammelt."
        or "Von leicht nach schwer. Klick: Gebiete, Karte, Gegner und Chancen. Von Spielern gesammelt, Chancen aus Classic.")
end
