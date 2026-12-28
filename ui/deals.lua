--------------------------------------------------
-- WeintCodex :: Schnaeppchen aus dem letzten Auktionsscan (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): was im Auktionshaus weniger kostet, als der
-- Haendler dafuer zahlt - und, fuer Verzauberkuenstler, weniger, als die
-- Materialien beim Entzaubern bringen. Ansicht auf der Codex-Seite
-- "Inventar" (ui/charlog.lua).
--
-- Gerechnet wird mit dem guenstigsten Angebot des letzten Scans
-- (ui/auctionprices.lua, nur frische Preise). Das Angebot kann laengst weg
-- sein - die Seite sagt das. Gekauft wird nichts von selbst.
-- Entzaubern: Tabelle aus Classic (ui/marketinfo.lua), abzueglich der
-- Gebuehr des Auktionshauses; ein Durchschnitt, kein Versprechen.
-- Gegenstaende, die der Client noch nicht geladen hat, werden gezaehlt und
-- portionsweise angefragt, nie mit 0 gerechnet.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIDeals = {}

local DE = WeintCodex.UIDeals
local K = WeintCodex.UIKit
local IV = WeintCodex.UIInventory
local CL = WeintCodex.UICharLog

DE.MAX = 40
DE.LOAD = 150          -- so viele fehlende Gegenstaende je Aufruf anfragen
DE.CUT = 0.05          -- Gebuehr des Auktionshauses beim Verkauf der Materialien
DE.MIN = 100           -- unter 1 Silber Gewinn: nicht der Rede wert
DE.CACHE = 60

local function Num(v) v = K.Plain(v) return type(v) == "number" and v or nil end
local function Enchanter()
    local PRO = WeintCodex.Professions
    local skills = PRO and PRO.Skills and PRO.Skills()
    return skills and skills.enchanting and true or false
end

local last, lastAt, lastDay
-- { list = { { id, name, price, qty, gain, via } }, unloaded = n }
function DE.Find()
    local AP, MM = WeintCodex.UIAuctionPrices, WeintCodex.UIMarketInfo
    local side = AP and (AP.side or AP.Faction())
    local store = side and AP.Store(side)
    if not (store and type(store.items) == "table") then return nil end
    local now = _G.GetTime and Num(_G.GetTime()) or 0
    if last and now - lastAt < DE.CACHE and lastDay == store.full then return last end
    local ci = _G.C_Item or {}
    local info = ci.GetItemInfo or _G.GetItemInfo
    if not info then return nil end
    local ench = Enchanter()
    local out, asked = { list = {}, unloaded = 0 }, 0
    local today = AP.Day()
    for id, v in pairs(store.items) do
        local price, qty, day = AP.Unpack(v)
        if type(price) == "number" and price > 0 and type(day) == "number" and today - day <= AP.FRESH_DAYS
            and not (store.full and day < AP.Day(store.full)) then
            local cached = true
            if ci.IsItemDataCachedByID then
                local ok, yes = pcall(ci.IsItemDataCachedByID, id)
                cached = ok and K.Bool(yes, false)
            end
            local name, sell
            if cached then
                local ok, n, _, _, _, _, _, _, _, _, _, s = pcall(info, id)
                name, sell = ok and K.Plain(n), ok and Num(s)
            end
            if type(name) ~= "string" then
                out.unloaded = out.unloaded + 1
                if asked < DE.LOAD and ci.RequestLoadItemDataByID then
                    asked = asked + 1
                    pcall(ci.RequestLoadItemDataByID, id)
                end
            else
                local count = type(qty) == "number" and qty > 0 and qty or 1
                local gain, via
                if sell and sell > price then gain, via = (sell - price), "Händler" end
                local mats = ench and MM and MM.DisenchantValue(id)
                if mats then
                    local g = math.floor(mats * (1 - DE.CUT)) - price
                    -- Ein Durchschnittswert braucht Luft: mindestens ein Zehntel.
                    if g >= price * 0.1 and g > (gain or 0) then gain, via = g, "Entzaubern" end
                end
                if gain and gain * (via == "Händler" and count or 1) >= DE.MIN then
                    out.list[#out.list + 1] = { id = id, name = name, price = price, qty = count, gain = gain, via = via }
                end
            end
        end
    end
    table.sort(out.list, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.name < b.name end)
    for i = #out.list, DE.MAX + 1, -1 do out.list[i] = nil end
    last, lastAt, lastDay = out, now, store.full
    return out
end
function DE.Reset() last = nil end

local view = {
    label = "Schnäppchen", status = "aus dem letzten Scan", title = "Schnäppchen im Auktionshaus",
    foot = "Günstigstes Angebot des letzten Scans – es kann inzwischen verkauft sein. Preis und Gewinn je Stück.",
    sub = "Was weniger kostet, als der Händler zahlt oder die Materialien beim Entzaubern bringen.",
    columns = { { "Gegenstand", 0.4 }, { "Angebot", 0.2 }, { "Gewinn", 0.2 }, { "Über", 0.2 } },
    empty = "Nichts gefunden – entweder ist der letzte Scan zu alt, oder es gibt gerade kein Schnäppchen.",
}
view.rows = function()
    local r = DE.Find()
    local rows = {}
    for _, e in ipairs(r and r.list or {}) do
        rows[#rows + 1] = { { e.name, "textBright" }, IV.MoneyText(e.price), { "+" .. IV.MoneyText(e.gain), "green" }, { e.via, "textMuted" } }
    end
    view.note = r
    return rows
end
view.inspector = function()
    local r = DE.Find()
    local out = {
        { type = "header", text = "So wird gerechnet" },
        { type = "card", lines = {
            "Händler: Verkaufspreis über dem Angebot.", "Entzaubern: Durchschnitt der Materialien zu", "Auktionspreisen, abzüglich 5 % Gebühr –", "nur, wenn du Verzauberkunst kannst.",
            "Die Entzauberungstabelle stammt aus Classic." } },
        { type = "divider" },
        { type = "header", text = "Neue Preise" },
        { type = "card", lines = { "Im Auktionshaus auf „Preise scannen“.", "Preise älter als ein paar Tage zählen nicht." } },
    }
    if r and r.unloaded > 0 then
        out[#out + 1] = { type = "card", lines = { r.unloaded .. " Gegenstände hat das Spiel noch nicht", "geladen – sieh gleich noch einmal nach." } }
    end
    out[#out + 1] = { type = "button", label = "Neu rechnen", onClick = function() DE.Reset() WeintCodex.Bags.Show() end }
    return out
end
if CL then
    CL.VIEWS["?deals"] = view
    CL.VIEW_ORDER[#CL.VIEW_ORDER + 1] = "?deals"
end
WeintCodex.Hold("ui/deals.lua", function() return { last = last } end)
