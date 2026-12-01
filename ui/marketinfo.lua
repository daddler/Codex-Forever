--------------------------------------------------
-- WeintCodex :: Oberflaeche - Marktsignale und Entzaubern (1.0.12.0)
--------------------------------------------------
-- Wunsch des Spielers nach dem VERHALTEN von Crafter's Journal (keine
-- Lizenz - kein Code, keine Daten daraus). Zwei Zeilen unter dem
-- Auktionspreis im Tooltip, beide nur, wenn es etwas zu sagen gibt:
--
--   Markt      aus dem eigenen Preisverlauf (AP.History, ein Preis je Tag,
--              hoechstens 7 Tage) und der Menge des letzten Scans:
--                faellt   Preis heute mind. MM.MOVE unter dem ersten Tag
--                steigt   mind. MM.MOVE darueber
--                steht    an mind. MM.STUCK_DAYS Tagen derselbe Preis -
--                         die guenstigsten Angebote gehen nicht weg
--                viel     mind. MM.MANY Stueck im Angebot
--              Weniger als zwei Tage Verlauf: kein Wort (unbekannt ≠ ruhig).
--   Entzaubern Durchschnittswert der Materialien zu Auktionspreisen, nach der
--              Tabelle aus CLASSIC (Qualitaet, Gegenstandsstufe, Waffe oder
--              Ruestung). Ob Forever sie geaendert hat, weiss niemand - die
--              Zeile sagt "aus Classic". Fehlt ein Materialpreis: keine Zeile.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIMarketInfo = {}

local MM = WeintCodex.UIMarketInfo
local K = WeintCodex.UIKit

MM.MOVE = 0.15
MM.STUCK_DAYS = 3
MM.MANY = 200

-- Text fuer den Markt eines Gegenstands, oder nil.
function MM.Signal(id)
    local AP = WeintCodex.UIAuctionPrices
    if not (AP and AP.History and AP.Lookup) then return nil end
    local h = AP.History(id)
    local parts = {}
    if #h >= 2 then
        local first, last = h[1], h[#h]
        local days = last[1] - first[1]
        if days >= 1 and first[2] > 0 then
            local q = last[2] / first[2]
            if q <= 1 - MM.MOVE then
                parts[#parts + 1] = string.format("Preis fällt (−%d %% in %d Tagen)", math.floor((1 - q) * 100 + 0.5), days)
            elseif q >= 1 + MM.MOVE then
                parts[#parts + 1] = string.format("Preis steigt (+%d %% in %d Tagen)", math.floor((q - 1) * 100 + 0.5), days)
            end
        end
        local same = 1
        for i = #h - 1, 1, -1 do
            if h[i][2] == last[2] then same = same + 1 else break end
        end
        if same >= MM.STUCK_DAYS then parts[#parts + 1] = "Preis steht seit " .. same .. " Tagen" end
    end
    local e = AP.Lookup(id)
    local qty = e and e.fresh and type(e.qty) == "number" and e.qty or nil
    if qty and qty >= MM.MANY then parts[#parts + 1] = "viel Angebot (" .. qty .. ")" end
    if #parts == 0 then return nil end
    return table.concat(parts, " · ")
end

--------------------------------------------------
-- Entzaubern (Tabelle aus Classic)
--------------------------------------------------
-- Staub, Essenzen (gering/gross), Splitter je Stufenbereich bis max. Stufe.
-- 1.0.12.1 gegen die Tabelle in OneForAll 6.6.0 (Data/Disenchant.lua, GPL-3.0,
-- dort ebenfalls aus Classic) abgeglichen: bis Stufe 15 ein Bereich.
-- { bis Stufe, Staub, min, max, geringe Essenz, grosse Essenz, Essenz min, max, Splitter }
MM.DE_BANDS = {
    { 15, 10940, 1, 2, 10938, nil, 1, 2, nil },
    { 20, 10940, 2, 3, nil, 10939, 1, 2, 10978 },
    { 25, 10940, 4, 6, 10998, nil, 1, 2, 10978 },
    { 30, 11083, 1, 2, nil, 11082, 1, 2, 11084 },
    { 35, 11083, 2, 5, 11134, nil, 1, 2, 11138 },
    { 40, 11137, 1, 2, nil, 11135, 1, 2, 11139 },
    { 45, 11137, 2, 5, 11174, nil, 1, 2, 11177 },
    { 50, 11176, 1, 2, nil, 11175, 1, 2, 11178 },
    { 55, 11176, 2, 5, 16202, nil, 1, 2, 14343 },
    { 60, 16204, 1, 2, nil, 16203, 1, 2, 14344 },
    { 65, 16204, 2, 5, nil, 16203, 2, 3, 14344 },
}
-- Gruen: Ruestung 75 % Staub / 20 % Essenz / 5 % Splitter (ohne Splitter 80/20),
-- Waffe Staub und Essenz getauscht. Blau: ein Splitter. Lila: siehe unten.
MM.DE_NEXUS = 20725

local function Band(level)
    for _, b in ipairs(MM.DE_BANDS) do if level <= b[1] then return b end end
    return nil
end

-- Liste { {Gegenstand, erwartete Menge}, ... } oder nil.
function MM.Disenchant(quality, level, classID)
    if type(quality) ~= "number" or type(level) ~= "number" or (classID ~= 2 and classID ~= 4) then return nil end
    local b = Band(level)
    if quality == 2 and b then
        local weapon = classID == 2
        local main = b[9] and 0.75 or 0.8
        local dustP, essP = weapon and 0.20 or main, weapon and main or 0.20
        local out = { { b[2], dustP * (b[3] + b[4]) / 2 }, { b[5] or b[6], essP * (b[7] + b[8]) / 2 } }
        if b[9] then out[#out + 1] = { b[9], 0.05 } end
        return out
    elseif quality == 3 and b and b[9] then
        return { { b[9], 1 } }
    elseif quality == 4 and level >= 41 then
        -- 1.0.12.1: wie die Tabelle in OneForAll 6.6.0 (Data/Disenchant.lua,
        -- dort ebenfalls aus Classic): 41-55 zwei bis vier Splitter, 56-60
        -- ein Nexuskristall, darueber einer bis zwei.
        if level <= 45 then return { { 11177, 3 } }
        elseif level <= 50 then return { { 11178, 3 } }
        elseif level <= 55 then return { { 14344, 3 } }
        elseif level <= 60 then return { { MM.DE_NEXUS, 1 } } end
        return { { MM.DE_NEXUS, 1.5 } }
    end
    return nil
end

-- Durchschnittswert (Kupfer) oder nil, wenn ein Preis fehlt.
function MM.DisenchantValue(id)
    local gi = (_G.C_Item and _G.C_Item.GetItemInfo) or _G.GetItemInfo
    if not gi then return nil end
    local ok, name, _, quality, level, _, _, _, _, _, _, _, classID = pcall(gi, id)
    if not ok or type(K.Plain(name)) ~= "string" then return nil end
    local mats = MM.Disenchant(K.Plain(quality), K.Plain(level), K.Plain(classID))
    if not mats then return nil end
    local AP = WeintCodex.UIAuctionPrices
    local sum = 0
    for _, m in ipairs(mats) do
        local e = AP and AP.Lookup and AP.Lookup(m[1])
        local p = e and type(e.price) == "number" and e.price or nil
        if not p then return nil end
        sum = sum + p * m[2]
    end
    return math.floor(sum + 0.5)
end

-- Zusaetzliche Tooltipzeilen (an AP.OnItem): { links, rechts } oder { text }.
function MM.Lines(id, out)
    out = out or {}
    local sig = MM.Signal(id)
    if sig then out[#out + 1] = { "Markt: " .. sig } end
    local de = MM.DisenchantValue(id)
    if de then
        local AP = WeintCodex.UIAuctionPrices
        out[#out + 1] = { "Entzaubern (Schnitt, aus Classic)", "≈ " .. AP.Money(de) }
    end
    return out
end
