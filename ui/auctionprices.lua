--------------------------------------------------
-- WeintCodex :: Auktionspreise - Scan und Preis im Tooltip
--------------------------------------------------
-- Seit 6.17.0.0 (Wunsch des Spielers, nach dem Verhalten des Addons
-- ForeverGuide - kein Code daraus, es hat keine Lizenz): ein Knopf am
-- Auktionshaus liest die Angebote, und danach nennt jeder Tooltip eines
-- Gegenstands das guenstigste Angebot je Stueck. Eine Seite im Komfort,
-- gespeichert unter "comfort", wie jeder Komfort-Helfer von Haus aus AUS;
-- geht ohne Oberflaeche.
--
-- WAS DIE ZAHL IST: das guenstigste Sofortkauf-Angebot je Stueck, als du
-- zuletzt hingeschaut hast - kein "Wert", kein Durchschnitt. Ein einzelnes
-- billiges Angebot macht sie klein; darum stehen Menge und Tag daneben.
-- Herkunft: dein eigener Blick ins Auktionshaus. Kein Eintrag heisst "weiss
-- nicht" - dann schweigt der Tooltip, statt einen Preis zu erfinden.
--
-- DREI WEGE ZU DEN PREISEN, der Reihe nach:
--   1. Vollscan (C_AuctionHouse.ReplicateItems): alle Angebote auf einmal,
--      hoechstens alle 15 Minuten. Laut ForeverGuide antwortet der Server
--      von Forever darauf nicht immer - nach AP.REPLICATE_WAIT s ohne
--      Antwort geht es mit 2. weiter, und drei Tage lang gleich mit 2.
--   2. Suche (SendBrowseQuery mit leerem Text, Seite um Seite, jede erst,
--      wenn das Auktionshaus wieder Anfragen nimmt). Schickt der Server
--      AP.STALL s keine Seite mehr, gilt der Scan als unvollstaendig.
--   3. Nebenbei: was deine eigene Suche im Auktionshaus ohnehin zeigt.
-- GEMESSEN (6.18.0.1, Beta-Test): der Vollscan antwortet auf Forever mit
-- REPLICATE_ITEM_LIST_UPDATE - 66.155 Angebote, 2.982 Gegenstaende, ohne
-- Fehler. Die Suche als Rueckfall ist ungemessen. /wcui prüfen und
-- /wcui auktion sagen, welcher lief und was er brachte.
--
-- Gespeichert je Realm und Seite (Allianz, Horde, neutral: Gadgetzan,
-- Beutebucht, Ewige Warte) in WeintCodex_SavedData.auction - EINE Zahl je
-- Gegenstand: Preis, Menge, Tag und "von Spielern" zusammen (AP.Pack); eine
-- Tabelle je Gegenstand haette das Dreifache gekostet. Was AP.KEEP_DAYS Tage
-- nicht gesehen wurde, faellt heraus.
--
-- Seit 6.18.0.0 kommen Preise auch von anderen Spielern (ui/auctionshare.lua:
-- Gilde, ForeverGuide) - im Tooltip "von Spielern", dein Scan geht vor.
--
-- 1.1.3.0 (Wunsch: "dass der Auktionshausscan besser laeuft und vielleicht
-- auch fuer alle aktueller wird"), nach dem Verhalten von Naowh Forever und
-- OneForAll (kein Code daraus; beide haben es auf Forever gemessen):
--   * Der Vollscan darf AP.REPLICATE_WAIT = 60 s brauchen (OneForAll,
--     22.11.2026: nach dem Einloggen am neuen Tag laenger als 15 s). Kommt
--     die Antwort spaeter, wird sie trotzdem gelesen (AP.lateUntil) - auch
--     mitten in der Suche, die dann endet.
--   * Die 15 Minuten gelten fuer ALLE Addons zusammen. Ruft ein anderes
--     Addon ReplicateItems, merkt WeintCodex sich die Zeit (sonst fragte es
--     selbst, bekam keine Antwort und hielt den Server fuer stumm) und liest
--     den Vollscan mit (AP.Capture).
--   * Schweigen sperrt den Vollscan nicht mehr drei Tage, sondern erst nach
--     AP.SILENT_MAX Mal hintereinander einen Tag (AP.SILENT_PAUSE).
--   * Eine andere Suche mitten in der seitenweisen Suche (der Spieler tippt,
--     Favoriten) beendet sie als unvollstaendig - vorher las WeintCodex deren
--     Treffer als "alles", und jeder andere Gegenstand galt als "nicht mehr
--     im Angebot". Ebenso AUCTION_HOUSE_BROWSE_FAILURE.
--   * Beim Oeffnen scannt WeintCodex selbst (ahAutoScan), wenn der letzte
--     Stand - eigener oder von der Gilde - aelter als AP.AUTO_AGE ist, nur
--     ueber den Vollscan; der neue Stand geht an die Gilde.
--
-- 1.1.31.2 (Meldung: "Der Scan dauert manchmal echt schon ziemlich lang").
-- Gemessen von anderen Addons auf Forever (CheapUpgrades 14./15.12.2026,
-- CraftersJournal; nur die Zahlen, kein Code): rund 450.000 Auktionen; der
-- Server schickt sie STUECKWEISE ueber etwa 50 s, die erste Meldung kommt
-- nach rund 20 s mit etwa 40 %; an vollen Tagen dauert es Minuten, bis er
-- ueberhaupt anfaengt.
--   * Bis 1.1.31.1 las WeintCodex bei der ersten Meldung und hielt das fuer
--     alles: gut die Haelfte fehlte und galt als "nicht mehr im Angebot".
--     Jetzt endet der Scan erst, wenn die Zahl der Auktionen still steht
--     (AP.STILL, AP.STILL_SHORT). Gelesen wird schon waehrend des Ankommens,
--     danach ist nichts mehr zu tun. Stichproben (s.marks) pruefen am Ende,
--     dass die gelesenen Zeilen noch dieselben sind; sonst noch einmal.
--   * Die Zeilen des vorigen Scans liegen noch im Client. Ohne Vergleich
--     mit der Zahl VOR der Anfrage (s.startN) galten sie nach 3 s als neu.
--   * Die langsame Suche laeuft nur noch, wenn nichts Brauchbares bekannt
--     ist, oder auf einen zweiten Klick (AP.WantsSlow). Vorher sprang jeder
--     Klick innerhalb der 15 Minuten in sie.
--   * Die Anfrage wartet, bis das Auktionshaus Anfragen nimmt, und geht noch
--     einmal hinaus, wenn das Spiel sie verworfen hat - sonst wartete man
--     auf eine Antwort, die nie kommt.
--------------------------------------------------

local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

WeintCodex.UIAuctionPrices = {}
local AP = WeintCodex.UIAuctionPrices

AP.DEFAULTS = {
    ahPrices  = true,    -- der Helfer: Knopf am Auktionshaus, Preise im Tooltip (1.10.28.0: ab Werk an, Wunsch)
    ahStack   = true,    -- in den Taschen auch der Preis des ganzen Stapels
    ahPassive = true,    -- auch merken, was deine eigene Suche zeigt
    ahAutoScan = true,   -- 1.1.3.0: beim Oeffnen selbst scannen, wenn der Stand alt ist
    -- 6.18.0.0 (ui/auctionshare.lua): Preise von anderen Spielern.
    ahShareGuild = true,  -- mit der Gilde teilen (senden und empfangen); seit 6.26.12.0 an
                          -- (Beta-Test: "standardmaessig aktiv, wenn Auktion an")
    ahListenFG   = true,  -- aus dem Kanal von ForeverGuide nur empfangen; seit 6.26.12.0 an
}

AP.REPLICATE_WAIT  = 60          -- so lange auf den Vollscan warten (s), wenn noch keine Preise da sind - dann die Suche
AP.REPLICATE_MAX   = 300         -- 1.1.31.2: sonst im Hintergrund so lange weiter
AP.SEND_WAIT       = 10          -- so lange warten, bis das Auktionshaus Anfragen nimmt
AP.SEND_TRIES      = 3           -- so oft fragen, wenn das Spiel die Anfrage verwirft ...
AP.DROP_WINDOW     = 2           -- ... in den ersten Sekunden danach
AP.STILL           = 4           -- so lange keine neue Auktion: alle da
AP.STILL_SHORT     = 20          -- ... aber so lange, wenn es weniger als halb so viele sind wie zuletzt
AP.ARRIVE_MAX      = 300         -- laenger als das kommt nichts mehr an: unvollstaendig
AP.RECENT          = 86400       -- so alte Preise sind besser als eine lange Suche
AP.CONFIRM         = 20          -- zweiter Klick innerhalb dieser Zeit: die Suche trotzdem
AP.REPLICATE_EVERY = 15 * 60     -- das Spiel erlaubt ihn hoechstens so oft - allen Addons zusammen
AP.NO_REPLICATE    = 3 * 86400   -- Vollscan da, aber nicht lesbar (geheim): so lange gleich die Suche
AP.SILENT_MAX      = 3           -- 1.1.3.0: so oft hintereinander ohne Antwort ...
AP.SILENT_PAUSE    = 86400       -- ... dann so lange gleich die Suche
AP.LATE            = 600         -- eine spaete Antwort auf den Vollscan so lange noch lesen (s)
AP.STALL           = 30          -- Suche: so lange ohne neue Seite, dann Schluss (1.1.3.0: 30 statt 15)
AP.AUTO_AGE        = 30 * 60     -- beim Oeffnen scannen, wenn der Stand aelter ist
AP.AUTO_DELAY      = 2           -- ... erst so viele Sekunden nach dem Oeffnen
AP.BATCH           = 4000        -- Vollscan: hoechstens so viele Angebote je Bild ...
AP.CHUNK           = 250         -- ... in solchen Stuecken ...
AP.FRAME_MS        = 5           -- ... und nicht laenger als so viele Millisekunden
AP.KEEP_DAYS       = 30
-- 1.0.5.11 (Feedback: "viele Preise sind nicht aktuell und so nicht
-- brauchbar"): ein Preis gilt im Tooltip nur so viele Tage als Preis ("ab");
-- aelter steht er gedaempft als "zuletzt gesehen", nicht als Angebot.
AP.FRESH_DAYS      = 3
-- Preis * 1e7 + Menge * 1e4 + Tag muss unter 2^53 bleiben: hoechstens
-- ~90.000 Gold je Stueck (mehr wird gekappt), 999 Stueck. Der Tag (bis
-- AP.DAY_MAX, also bis 2039) traegt + AP.SHARED, wenn der Preis von anderen
-- Spielern kam.
AP.PRICE_MAX = 899999999
AP.QTY_MAX   = 999
AP.DAY_MAX   = 4999
AP.SHARED    = 5000

-- Die neutralen Auktionshaeuser: Tanaris (Gadgetzan), Schlingendorntal
-- (Beutebucht), Winterquell (Ewige Warte) - Kartennummern wie in data/.
AP.NEUTRAL_MAPS = { [1446] = true, [1434] = true, [1452] = true }

local SETTING = { stack = "ahStack", passive = "ahPassive", auto = "ahAutoScan" }
local function Get(k) return K.Get(KEY, SETTING[k] or k) end
function AP.Active() return K.IsActive(KEY) and K.Get(KEY, "ahPrices") and true or false end

local function Time() return (_G.time and _G.time()) or 0 end

local function Say(text)
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. text)
end

-- "12.345"
local function Thousands(n)
    local s = tostring(math.floor(n))
    local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
    return (out:gsub("^%.", ""))
end
AP.Thousands = Thousands

--------------------------------------------------
-- Eine Zahl je Gegenstand
--------------------------------------------------

-- Tagesnummer nach Kalender (Ortszeit), gezaehlt ab dem 1.1.2026.
local function JDN(y, m, d)
    local a = math.floor((14 - m) / 12)
    local yy, mm = y + 4800 - a, m + 12 * a - 3
    return d + math.floor((153 * mm + 2) / 5) + 365 * yy + math.floor(yy / 4)
        - math.floor(yy / 100) + math.floor(yy / 400) - 32045
end
local BASE = JDN(2026, 1, 1)

function AP.Day(t)
    local d = _G.date and _G.date("*t", t or Time())
    if type(d) ~= "table" then return 0 end
    local n = JDN(d.year, d.month, d.day) - BASE
    if n < 0 then return 0 end
    return n > AP.DAY_MAX and AP.DAY_MAX or n
end

function AP.Pack(price, qty, day, shared)
    price = math.floor(price)
    if price > AP.PRICE_MAX then price = AP.PRICE_MAX end
    qty = math.floor(qty or 0)
    if qty > AP.QTY_MAX then qty = AP.QTY_MAX elseif qty < 0 then qty = 0 end
    day = math.floor(day or 0)
    if day > AP.DAY_MAX then day = AP.DAY_MAX elseif day < 0 then day = 0 end
    return price * 1e7 + qty * 1e4 + day + (shared and AP.SHARED or 0)
end

-- Preis, Menge, Tag. v / 1e7 rundet nie auf die naechste ganze Zahl: der
-- Abstand dorthin ist mindestens 1e-7, ein halber Schritt der Gleitkommazahl
-- unter 2^30 (> AP.PRICE_MAX) nur 6e-8. Viertens: von anderen Spielern.
function AP.Unpack(v)
    local price = math.floor(v / 1e7)
    local rest = v - price * 1e7
    local qty = math.floor(rest / 1e4)
    local day = rest - qty * 1e4
    if day >= AP.SHARED then return price, qty, day - AP.SHARED, true end
    return price, qty, day, false
end

--------------------------------------------------
-- Ablage je Realm und Seite
--------------------------------------------------

function AP.Realm()
    local r = WeintCodex.RealmNameNormalized()
    if type(r) ~= "string" or r == "" then r = WeintCodex.RealmName() end
    return (type(r) == "string" and r ~= "") and r or "?"
end

function AP.Faction()
    local f = _G.UnitFactionGroup and K.Plain(_G.UnitFactionGroup("player"))
    return (f == "Alliance" or f == "Horde") and f or "Neutral"
end

-- Die Seite des Auktionshauses, an dem du stehst.
function AP.SideHere()
    local map = K.BestMap and K.BestMap()
    if map and AP.NEUTRAL_MAPS[map] then return "Neutral" end
    return AP.Faction()
end

function AP.Store(side, create)
    local sd = WeintCodex.SavedData
    if type(sd) ~= "table" then return nil end
    local key = AP.Realm() .. "|" .. (side or AP.Faction())
    if not create then return sd.auction and sd.auction[key] end
    sd.auction = sd.auction or {}
    local s = sd.auction[key]
    if not s then
        s = { items = {} }
        sd.auction[key] = s
    end
    return s
end

-- Was AP.KEEP_DAYS Tage nicht gesehen wurde, faellt heraus.
function AP.Prune(store, today)
    today = today or AP.Day()
    local n = 0
    for id, v in pairs(store.items) do
        local _, _, day = AP.Unpack(v)
        if today - day > AP.KEEP_DAYS then store.items[id] = nil else n = n + 1 end
    end
    for id in pairs(store.hist or {}) do
        if not store.items[id] then store.hist[id] = nil end
    end
    for id in pairs(store.names or {}) do
        if not store.items[id] then store.names[id] = nil end
    end
    return n
end

-- Gesammeltes in die Ablage: price[id] = Stueckpreis, qty[id] = Menge.
-- names[id] (1.8.1.0): der Name, wie ihn der Client beim Scan nannte - fuer
-- die Preisverlaeufe der Companion, die sonst nur Nummern haette. Das Spiel
-- selbst braucht ihn nicht (der Tooltip kennt seinen Gegenstand).
function AP.Merge(store, price, qty, day, names)
    day = day or AP.Day()
    local n = 0
    if names then
        store.names = store.names or {}
        for id, nm in pairs(names) do
            if price[id] then store.names[id] = nm end
        end
    end
    for id, p in pairs(price) do
        store.items[id] = AP.Pack(p, qty[id], day)
        AP.Remember(store, id, p, day)
        n = n + 1
    end
    return n
end

-- 6.134.0.0 (Wunsch: "Preisentwicklung der letzten 7 Tage"): je Gegenstand
-- der niedrigste Preis je Tag, als kurzer Text "Tag:Preis,Tag:Preis" (eine
-- Tabelle je Gegenstand kostete im Speicher ein Vielfaches). Nur
-- AP.HIST_DAYS Tage; was aelter ist, faellt beim naechsten Eintrag heraus.
AP.HIST_DAYS = 7
function AP.Remember(store, id, price, day)
    store.hist = store.hist or {}
    local old = store.hist[id]
    local parts, have = {}, false
    if type(old) == "string" then
        for d, pr in old:gmatch("(%d+):(%d+)") do
            d, pr = tonumber(d), tonumber(pr)
            if day - d < AP.HIST_DAYS then
                if d == day then pr = math.min(pr, math.floor(price)) have = true end
                parts[#parts + 1] = d .. ":" .. pr
            end
        end
    end
    if not have then parts[#parts + 1] = day .. ":" .. math.floor(price) end
    store.hist[id] = table.concat(parts, ",")
end

-- { {day, price}, ... } aufsteigend, oder leer. Seite wie AP.Lookup.
function AP.History(id)
    local out = {}
    local side = AP.side or AP.Faction()
    local store = AP.Store(side)
    local h = store and store.hist and store.hist[id]
    if not h and side ~= "Neutral" then
        store = AP.Store("Neutral")
        h = store and store.hist and store.hist[id]
    end
    if type(h) ~= "string" then return out end
    local today = AP.Day()
    for d, pr in h:gmatch("(%d+):(%d+)") do
        d = tonumber(d)
        if today - d < AP.HIST_DAYS then out[#out + 1] = { d, tonumber(pr) } end
    end
    table.sort(out, function(a, b) return a[1] < b[1] end)
    return out
end

-- Preis eines Gegenstands: zuerst das Auktionshaus, an dem du stehst (sonst
-- das deiner Fraktion), dann das neutrale. Nichts gefunden: nil.
-- { price, qty, day, shared, neutral, missing } - missing: beim letzten
-- vollstaendigen Scan nicht im Angebot (der Preis ist der zuletzt gesehene).
local found = {}
local function Entry(side, id)
    local store = AP.Store(side)
    local v = store and store.items[id]
    if not v then return nil end
    local price, qty, day, shared = AP.Unpack(v)
    return { price = price, qty = qty, day = day, shared = shared, store = store }
end
function AP.Lookup(id)
    if type(id) ~= "number" then return nil end
    local side = AP.side or AP.Faction()
    local e, neutral = Entry(side, id), side == "Neutral"
    -- 1.0.5.11: ist der Preis der eigenen Seite alt und der neutrale
    -- frischer, gilt der neutrale (vorher schlug ein Preis von vor drei
    -- Wochen den von heute).
    if side ~= "Neutral" then
        local n = Entry("Neutral", id)
        if n and (not e or (AP.Day() - e.day > AP.FRESH_DAYS and n.day > e.day)) then e, neutral = n, true end
    end
    if not e then return nil end
    found.price, found.qty, found.day, found.shared = e.price, e.qty, e.day, e.shared
    found.neutral = neutral
    found.missing = e.store.full ~= nil and found.day < AP.Day(e.store.full)
    found.fresh = AP.Day() - found.day <= AP.FRESH_DAYS and not found.missing
    return found
end

--------------------------------------------------
-- Geld und Alter als Text
--------------------------------------------------

-- Die Muenzen des Spiels (dieselben Bilder wie am Verkaufspreis).
AP.COIN = {
    gold   = "|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t",
    silver = "|TInterface\\MoneyFrame\\UI-SilverIcon:0:0:2:0|t",
    copper = "|TInterface\\MoneyFrame\\UI-CopperIcon:0:0:2:0|t",
}

function AP.Money(copper)
    if type(copper) ~= "number" then return "—" end
    if _G.GetCoinTextureString then
        local ok, s = pcall(_G.GetCoinTextureString, copper)
        if ok and type(s) == "string" then return s end
    end
    -- 6.27.4.0 (Beta-Test: "oben das Silber als Muenze, unten K und S -
    -- wirkt nicht stimmig"): Forever kennt GetCoinTextureString offenbar
    -- nicht - dann die Muenzen selbst, als Bild im Text, wie das Spiel.
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = Thousands(g) .. AP.COIN.gold end
    if s > 0 then parts[#parts + 1] = s .. AP.COIN.silver end
    if c > 0 or #parts == 0 then parts[#parts + 1] = c .. AP.COIN.copper end
    return table.concat(parts, " ")
end

function AP.AgeText(day, today)
    local d = (today or AP.Day()) - day
    if d <= 0 then return "heute" end
    if d == 1 then return "gestern" end
    return "vor " .. d .. " Tagen"
end

function AP.QtyText(qty)
    if qty >= AP.QTY_MAX then return Thousands(AP.QTY_MAX) .. "+ Stück im Angebot" end
    if qty <= 0 then return nil end
    return qty .. " Stück im Angebot"
end

--------------------------------------------------
-- Tooltip
--------------------------------------------------

-- Wie viele in dem Taschenplatz liegen, auf den der Tooltip zeigt - oder nil.
function AP.StackCount(tt)
    local bag, slot
    if tt.GetPrimaryTooltipInfo then
        local ok, info = pcall(tt.GetPrimaryTooltipInfo, tt)
        if ok and type(info) == "table" and info.getterName == "GetBagItem" and type(info.getterArgs) == "table" then
            bag, slot = K.Plain(info.getterArgs[1]), K.Plain(info.getterArgs[2])
        end
    end
    if type(bag) ~= "number" then
        local owner = tt.GetOwner and tt:GetOwner()
        if type(owner) == "table" and owner.GetBagID and owner.GetID then
            local ok, b = pcall(owner.GetBagID, owner)
            bag, slot = ok and K.Plain(b) or nil, K.Plain(owner:GetID())
        end
    end
    if type(bag) ~= "number" or type(slot) ~= "number" then return nil end
    local cc = _G.C_Container
    if not (cc and cc.GetContainerItemInfo) then return nil end
    local ok, info = pcall(cc.GetContainerItemInfo, bag, slot)
    local n = ok and type(info) == "table" and K.Plain(info.stackCount)
    return type(n) == "number" and n or nil
end

local function ItemIdOf(tt, data)
    local id = type(data) == "table" and K.Plain(data.id)
    if type(id) == "number" then return id end
    if not tt.GetItem then return nil end
    local ok, _, link = pcall(tt.GetItem, tt)
    link = ok and K.Plain(link) or nil
    if type(link) ~= "string" then return nil end
    return tonumber(link:match("item:(%d+)"))
end
AP.ItemIdOf = ItemIdOf

-- Zeilen fuer einen Gegenstand: { links, rechts } oder { text } - oder nil.
function AP.TooltipLines(id, stack)
    local e = AP.Lookup(id)
    if not e then return nil end
    local lines = {}
    local from = e.shared and " (von Spielern)" or ""
    local where = e.neutral and "Auktionshaus (neutral)" or "Auktionshaus"
    -- 1.0.5.11: nur ein frischer Preis steht als Angebot ("ab"). Ein alter
    -- oder einer, der beim letzten Scan nicht mehr im Angebot war, steht
    -- gedaempft als "zuletzt" - mit Alter, ohne Stapelpreis.
    if not e.fresh then
        local why = e.missing and "nicht mehr im Angebot" or "veraltet"
        lines[1] = { where .. ": " .. why, "zuletzt " .. AP.Money(e.price), dim = true }
        lines[2] = { "Preis von " .. AP.AgeText(e.day) .. from .. " – neu scannen", dim = true }
        return lines
    end
    lines[1] = { where, "ab " .. AP.Money(e.price) }
    if stack and stack > 1 then
        lines[#lines + 1] = { "Stapel (" .. stack .. ")", AP.Money(e.price * stack) }
    end
    -- Weniger lesen (6.27.4.0): eine Zeile zum Alter nur, wenn der Preis
    -- nicht von heute ist oder von anderen Spielern kam.
    if e.shared or AP.AgeText(e.day) ~= "heute" then
        lines[#lines + 1] = { "Preis von " .. AP.AgeText(e.day) .. from }
    end
    return lines
end

local function OnItem(tt, data)
    if not AP.Active() then return end
    if tt ~= _G.GameTooltip and tt ~= _G.ItemRefTooltip then return end
    if tt.IsForbidden and tt:IsForbidden() then return end
    local id = ItemIdOf(tt, data)
    if not id then return end
    local stack = Get("stack") and AP.StackCount(tt) or nil
    local lines = AP.TooltipLines(id, stack)
    -- 1.0.12.0: Marktsignale und Entzaubern (ui/marketinfo.lua).
    local MI = WeintCodex.UIMarketInfo
    if MI and MI.Lines then lines = MI.Lines(id, lines or {}) end
    if not lines or #lines == 0 then return end
    local m, b = C.textMuted, C.textBright
    for _, l in ipairs(lines) do
        local lm, lb = m, b
        if l.dim then lm, lb = C.textFaint or m, C.textMuted or m end
        if l[2] then
            tt:AddDoubleLine(l[1], l[2], lm[1], lm[2], lm[3], lb[1], lb[2], lb[3])
        elseif l.dim then
            tt:AddLine(l[1], lm[1], lm[2], lm[3])
        else
            tt:AddLine(l[1], m[1], m[2], m[3])
        end
    end
    AP.lastTooltip = id
end
AP.OnItem = OnItem

function AP.HookTooltips()
    if AP._hooked then return end
    AP._hooked = true
    local tdp, e = _G.TooltipDataProcessor, _G.Enum and _G.Enum.TooltipDataType
    if tdp and tdp.AddTooltipPostCall and e and e.Item then
        pcall(tdp.AddTooltipPostCall, e.Item, K.Measured("Auktionspreise", OnItem))
        AP.hookedVia = "TooltipDataProcessor"
    else
        for _, n in ipairs({ "GameTooltip", "ItemRefTooltip" }) do
            local tt = _G[n]
            if type(tt) == "table" and tt.HookScript then
                tt:HookScript("OnTooltipSetItem", function(self) OnItem(self) end)
            end
        end
        AP.hookedVia = "OnTooltipSetItem"
    end
end

--------------------------------------------------
-- Scan
--------------------------------------------------

AP.log = {}
local function Log(msg)
    local log = AP.log
    if #log >= 10 then table.remove(log, 1) end
    log[#log + 1] = msg
end

local scan            -- nil, oder der laufende Scan
local drv = CreateFrame("Frame")
drv:Hide()
AP.driver = drv

function AP.Scanning() return scan ~= nil end
function AP.Phase() return scan and scan.phase or nil end

local function NumReplicate()
    local ah = _G.C_AuctionHouse
    if not (ah and ah.GetNumReplicateItems) then return 0 end
    local ok, n = pcall(ah.GetNumReplicateItems)
    n = ok and K.Plain(n)
    return type(n) == "number" and n or 0
end

local function ThrottleReady()
    local ah = _G.C_AuctionHouse
    if not (ah and ah.IsThrottledMessageSystemReady) then return true end
    local ok, r = pcall(ah.IsThrottledMessageSystemReady)
    return not ok or K.Bool(r, true)
end

local function Record(s, id, unit, qty)
    local p = s.price[id]
    if not p or unit < p then s.price[id] = unit end
    s.qty[id] = (s.qty[id] or 0) + qty
end

local function Count(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

local function Progress()
    local b = AP.button
    if not b then return end
    local text
    if not scan then text = "Preise scannen"
    elseif scan.phase == "replicate" then text = "Wartet … " .. math.floor(scan.wait) .. " s"
    elseif scan.phase == "read" then
        -- Wie viele es werden, sagt niemand; der letzte Scan ist der Massstab.
        local rows = scan.store.rows
        if rows and rows > 0 then text = "Lädt … " .. math.min(99, math.floor(scan.i * 100 / rows)) .. " %"
        else text = "Lädt … " .. Thousands(scan.i) end
    else text = "Sucht … Seite " .. (scan.pages + 1) end
    if b._text ~= text then
        b._text = text
        b:SetText(text)
    end
end
AP.Progress = Progress

local function Stop()
    scan = nil
    drv:Hide()
    Progress()
end

-- Die Meldung nach dem Scan. 1.1.11.1 (Bild eines Spielers: "34.908
-- Angebote" im Chat, im Auktionshaus aber 187.334 Stueck EINES Geschosses):
-- gezaehlt werden Auktionen, nicht Stueck - eine Auktion traegt einen ganzen
-- Stapel, und "Verfuegbar" im Auktionshaus zaehlt Stueck. Die Suche liest
-- je Gegenstand eine Zeile, keine Auktionen - dort nur die Gegenstaende.
function AP.DoneText(via, lots, n, full, closed)
    local t
    if via == "Vollscan" then
        t = "Auktionshaus gelesen: " .. Thousands(n) .. " Gegenstände aus " .. Thousands(lots)
            .. " Auktionen (eine Auktion ist ein ganzer Stapel – „Verfügbar“ im Auktionshaus zählt Stück)"
    else
        t = "Auktionshaus gelesen: " .. Thousands(n) .. " Gegenstände"
    end
    if closed and not full then return t .. " – unvollständig, das Auktionshaus wurde vorher geschlossen." end
    return t .. (full and "." or " – unvollständig, der Server hat nicht alles geschickt.")
end

local function Finish(full, closed)
    local s = scan
    if not s then return end
    Stop()
    local n = Count(s.price)
    if n == 0 then
        Log(s.via .. ": nichts erhalten")
        -- 1.0.5.19 (Bericht eines Spielers: "Vollscan angefragt, Auktionshaus
        -- geschlossen, nichts erhalten" - sah aus wie ein Fehler): zu frueh
        -- geschlossen ist kein Fehler; sagen, was zu tun ist.
        if closed then
            -- Kommt die Antwort noch, liest sie das naechste Oeffnen.
            if s.via == "Vollscan" then AP.lateUntil, AP.baseN = Time() + AP.LATE, s.startN end
            AP.last = { ok = false, via = s.via, at = Time(), why = "abgebrochen – Auktionshaus geschlossen, bevor das Spiel die Preise geschickt hat" }
            if not s.auto then
                Say("Auktionshaus: Scan abgebrochen – das Fenster wurde geschlossen. Der Server braucht etwa eine Minute, manchmal länger; lass das Auktionshaus so lange offen. Handeln kannst du währenddessen.")
            end
            return
        end
        AP.last = { ok = false, via = s.via, at = Time() }
        if s.auto or s.capture then return end
        Say("Auktionshaus: keine Preise erhalten. Versuch es gleich noch einmal; /wcui auktion zeigt, was passiert ist.")
        return
    end
    local store = s.store
    if not full and s.via == "Vollscan" then AP.KeepLower(store, s.price) end
    AP.Merge(store, s.price, s.qty, nil, s.names)
    if full then store.full, store.via, store.lots, store.n = Time(), s.via, s.lots, n end
    if s.via == "Vollscan" then
        store.silent, AP.lateUntil = nil, nil
        if full then store.rows, store.took = s.n, s.asked and Time() - s.asked or store.took end
        -- Die Meldungen koennen Pause machen und der Rest danach kommen.
        AP.restUntil, AP.baseN = Time() + AP.LATE, s.n
        if s.asked then Log("Fertig nach " .. (Time() - s.asked) .. " s") end
    end
    local kept = AP.Prune(store)
    if full and AP.OnOwnScanHook then AP.OnOwnScanHook(s.side) end
    AP.last = { ok = true, full = full, via = s.via, lots = s.lots, n = n, kept = kept, at = Time(), side = s.side }
    Log(s.via .. ": " .. s.lots .. " Angebote, " .. n .. " Gegenstände" .. (full and "" or ", unvollständig"))
    if not s.rest then Say(AP.DoneText(s.via, s.lots, n, full, closed)) end
end
AP.Finish = Finish

-- Ein halber Vollscan sagt nicht, was am guenstigsten ist: das billigere
-- Angebot kann in der fehlenden Haelfte stehen. Ein frischer, niedrigerer
-- Preis bleibt.
function AP.KeepLower(store, price)
    local today = AP.Day()
    for id, p in pairs(price) do
        local v = store.items[id]
        if v then
            local old, _, day = AP.Unpack(v)
            if today - day <= AP.FRESH_DAYS and old <= p then price[id] = nil end
        end
    end
end

local function Fail(why)
    Log(why)
    if scan and Count(scan.price) > 0 then return Finish(false) end
    local via = scan and scan.via or "?"
    Stop()
    AP.last = { ok = false, via = via, at = Time(), why = why }
    Say("Auktionshaus: kein Scan möglich – " .. why .. ".")
end

-- Suche: leerer Text; zwei Formen der Anfrage, falls der Client die erste
-- nicht annimmt.
function AP.Query(variant)
    if variant == 1 then
        local E = _G.Enum and _G.Enum.AuctionHouseSortOrder
        local sorts = {}
        if E and E.Price then sorts[1] = { sortOrder = E.Price, reverseSort = false } end
        if E and E.Name then sorts[#sorts + 1] = { sortOrder = E.Name, reverseSort = false } end
        -- 1.1.3.0: alle Qualitaeten ausdruecklich (so fragt auch Naowh
        -- Forever); fehlt die Aufzaehlung, ohne Filter wie bisher.
        local F, filters = _G.Enum and _G.Enum.AuctionHouseFilter, {}
        if F then
            for _, q in ipairs({ "PoorQuality", "CommonQuality", "UncommonQuality", "RareQuality", "EpicQuality", "LegendaryQuality" }) do
                if type(F[q]) == "number" then filters[#filters + 1] = F[q] end
            end
        end
        return { searchString = "", sorts = sorts, filters = filters, itemClassFilters = {} }
    end
    return { searchString = "", sorts = {} }
end

local function TrySend()
    local s = scan
    if not (s and s.pending) or not ThrottleReady() then return end
    local ah = _G.C_AuctionHouse
    local what = s.pending
    s.pending, s.wait = nil, 0
    if what == "query" then
        AP.sendingQuery = true
        local ok, err = pcall(ah.SendBrowseQuery, AP.Query(s.variant))
        AP.sendingQuery = nil
        if ok then Log("Suche angefragt (Form " .. s.variant .. ")") return end
        Log("Suche, Form " .. s.variant .. ": " .. tostring(err))
        if s.variant < 2 then
            s.variant, s.pending = s.variant + 1, "query"
            return TrySend()
        end
        return Fail("die Suche nimmt der Client nicht an")
    end
    if not (ah.RequestMoreBrowseResults and pcall(ah.RequestMoreBrowseResults)) then
        Log("Suche: weitere Seiten gibt es nicht")
        return Finish(false)
    end
end
AP.TrySend = TrySend

function AP.StartBrowse()
    local ah = _G.C_AuctionHouse
    if not (ah and ah.SendBrowseQuery and ah.GetBrowseResults) then
        return Fail("weder Vollscan noch Suche stehen zur Verfügung")
    end
    scan.phase, scan.via, scan.wait = "browse", "Suche", 0
    scan.variant, scan.seen, scan.pages, scan.pending = 1, 0, 0, "query"
    drv:Show()
    TrySend()
    Progress()
    return true
end

-- Eine Seite der Suche ist da (Ereignis). Jede Zeile nur einmal.
-- `added`: nur die neue Seite, wie das Ereignis sie mitgibt - GetBrowseResults
-- baut jedes Mal die ganze Liste neu und wird mit jeder Seite langsamer.
local function CollectBrowse(added)
    local s = scan
    local ah = _G.C_AuctionHouse
    local results, from, total = added, 1, 0
    if type(added) == "table" then
        total = s.seen + #added
    else
        local ok
        ok, results = pcall(ah.GetBrowseResults)
        if not ok or type(results) ~= "table" then return end
        if #results < s.seen then s.seen = 0 end
        from, total = s.seen + 1, #results
    end
    for k = from, #results do
        local r = results[k]
        local key = type(r) == "table" and r.itemKey
        local id = type(key) == "table" and K.Plain(key.itemID)
        local price, qty = type(r) == "table" and K.Plain(r.minPrice), type(r) == "table" and K.Plain(r.totalQuantity)
        if type(id) == "number" and type(price) == "number" and price > 0 then
            qty = type(qty) == "number" and qty or 0
            local nm = _G.C_Item and _G.C_Item.GetItemNameByID and K.Plain(_G.C_Item.GetItemNameByID(id))
            if type(nm) == "string" and nm ~= "" then s.names[id] = nm end
            Record(s, id, price, qty)
            s.lots = s.lots + 1
        end
    end
    s.seen, s.wait = total, 0
    s.pages = s.pages + 1
    local okf, full = pcall(ah.HasFullBrowseResults)
    if okf and K.Bool(full, false) then
        Log("Suche: " .. s.pages .. " Seiten, vollständig")
        return Finish(true)
    end
    s.pending = "more"
    TrySend()
    Progress()
end

-- Von vorn lesen: am Anfang, und wenn die Zeilen im Client andere wurden.
local function Rewind(s)
    s.price, s.qty, s.names, s.lots = {}, {}, {}, 0
    s.i, s.secret, s.errors, s.marks = 0, nil, nil, {}
end

local function BeginRead(how)
    local s = scan
    Rewind(s)
    s.phase, s.via, s.n = "read", "Vollscan", NumReplicate()
    s.poll, s.still, s.reading = 0, 0, 0
    Log("Vollscan: erste Auktionen da" .. (s.asked and " nach " .. (Time() - s.asked) .. " s" or "") .. ", " .. s.n .. " (" .. how .. ")")
    Progress()
end

-- Zeile i, so weit sie lesbar ist: Nummer, Sofortkauf, Anzahl, Name, geheim.
local function Row(i)
    local ok, name, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, itemID = pcall(_G.C_AuctionHouse.GetReplicateItemInfo, i)
    if not ok then return nil end
    local id, buy = K.Plain(itemID), K.Plain(buyout)
    local secret = (type(itemID) ~= "nil" and type(id) == "nil") or (type(buyout) ~= "nil" and type(buy) == "nil")
    return true, id, buy, count, name, secret
end

-- Je Bild lesen, was in AP.FRAME_MS passt.
local function ReadSome(s)
    local clock = _G.debugprofilestop
    local t0 = clock and clock() or 0
    local stop = math.min(s.i + AP.BATCH, s.n)
    local mark = true          -- die erste Zeile je Bild als Stichprobe
    while s.i < stop do
        for i = s.i, math.min(s.i + AP.CHUNK, stop) - 1 do
            local ok, id, buy, count, name, secret = Row(i)
            if mark then
                mark = false
                s.marks[#s.marks + 1] = i
                s.marks[#s.marks + 1] = id or 0
                s.marks[#s.marks + 1] = buy or 0
            end
            if not ok then
                s.errors = (s.errors or 0) + 1
            elseif type(id) == "number" and type(buy) == "number" and buy > 0 then
                if not s.names[id] then
                    name = K.Plain(name)
                    if type(name) == "string" and name ~= "" then s.names[id] = name end
                end
                count = K.Plain(count)
                count = (type(count) == "number" and count > 0) and count or 1
                Record(s, id, math.floor(buy / count), count)
                s.lots = s.lots + 1
            elseif secret then
                s.secret = (s.secret or 0) + 1   -- da, aber geheim
            end
        end
        s.i = math.min(s.i + AP.CHUNK, stop)
        if clock and clock() - t0 >= AP.FRAME_MS then return end
    end
end

-- Stehen die gelesenen Zeilen noch da, wo sie standen?
local function SameRows(s)
    for k = 1, #s.marks, 3 do
        local _, id, buy = Row(s.marks[k])
        if (id or 0) ~= s.marks[k + 1] or (buy or 0) ~= s.marks[k + 2] then return false end
    end
    return true
end

-- So lange muss die Zahl still stehen. Viel weniger als beim letzten Mal
-- sieht nach einer Pause mitten im Senden aus, nicht nach dem Ende.
local function StillNeeded(s)
    local rows = s.store.rows
    return (rows and s.n < rows * 0.5) and AP.STILL_SHORT or AP.STILL
end

local function ReadStep(el)
    local s = scan
    if not (_G.C_AuctionHouse and _G.C_AuctionHouse.GetReplicateItemInfo) then return Fail("Vollscan nicht lesbar") end
    s.poll, s.still, s.reading = s.poll + el, s.still + el, s.reading + el
    if s.poll >= 0.5 then
        s.poll = 0
        local n = NumReplicate()
        if n ~= s.n then
            if n < s.i then Rewind(s) end      -- die Liste wurde ersetzt
            s.n, s.still = n, 0
        end
        Progress()
    end
    if s.i < s.n then ReadSome(s) end
    if s.reading >= AP.ARRIVE_MAX then
        Log("Vollscan: nach " .. AP.ARRIVE_MAX .. " s kommt noch immer etwas – unvollständig")
        return Finish(false)
    end
    if s.i < s.n or s.still < StillNeeded(s) then return end
    if not SameRows(s) then
        if s.twice then
            Log("Vollscan: die Liste ändert sich beim Lesen – unvollständig")
            return Finish(false)
        end
        Log("Vollscan: die Liste wurde beim Lesen ersetzt – noch einmal")
        s.twice = true
        return Rewind(s)
    end
    -- 1.0.8.7 (Meldung nach dem Patch des Clients: "Auktionshaus-Scan geht
    -- nicht mehr"): Angebote da, aber keines lesbar (geheim oder Fehler)
    -- - dann nicht "keine Preise", sondern die Suche, und den Vollscan
    -- eine Weile nicht mehr versuchen.
    if Count(s.price) == 0 and s.n > 0 then
        s.store.noReplicate = Time() + AP.NO_REPLICATE
        Log(string.format("Vollscan: %d Angebote, keines lesbar (geheim %d, Fehler %d)%s", s.n, s.secret or 0, s.errors or 0,
            (s.auto or s.capture) and "" or " – weiter mit der Suche"))
        if s.auto or s.capture then return Stop() end
        return AP.StartBrowse()
    end
    return Finish(s.n > 0)
end

-- Den Vollscan anfragen, sobald das Auktionshaus Anfragen nimmt. Wer zu frueh
-- fragt (das Fenster sucht beim Oeffnen selbst), dessen Anfrage verwirft das
-- Spiel womoeglich ohne ein Wort.
local function SendReplicate()
    local s = scan
    s.send = nil
    s.tries, s.wait, s.poll, s.asked = (s.tries or 0) + 1, 0, 0, Time()
    s.startN = NumReplicate()
    s.store.replicateAt, AP.lateUntil = s.asked, nil
    AP.sendingReplicate = true
    local ok, err = pcall(_G.C_AuctionHouse.ReplicateItems)
    AP.sendingReplicate = nil
    if ok then
        Log("Vollscan angefragt" .. (s.tries > 1 and " (noch einmal)" or ""))
        Progress()
        return true
    end
    Log("Vollscan: " .. tostring(err))
    if s.auto then Stop() return false end
    return AP.StartBrowse()
end

-- Brauchbare Preise: eigener vollstaendiger Scan oder einer von Spielern.
function AP.KnownAt(store)
    local sh = store and type(store.shared) == "table" and store.shared.at or 0
    return math.max(store and store.full or 0, sh)
end

local function WaitStep(el)
    local s = scan
    if s.send then
        s.sendWait = (s.sendWait or 0) + el
        if ThrottleReady() or s.sendWait >= AP.SEND_WAIT then SendReplicate() end
        return
    end
    s.wait, s.poll = s.wait + el, s.poll + el
    if s.poll >= 1 then
        s.poll = 0
        -- Auch ohne Meldung kommen die Auktionen an: die Zahl aendert sich.
        local n = NumReplicate()
        if n ~= s.startN then
            if n > 0 then return BeginRead("ohne Meldung") end
            s.startN = 0
        end
        Progress()
    end
    local known = AP.KnownAt(s.store) > Time() - AP.RECENT
    if s.wait < ((known or s.auto) and AP.REPLICATE_MAX or AP.REPLICATE_WAIT) then return end
    -- 1.1.3.0: Schweigen heisst oft nur "ein anderes Addon war vor
    -- weniger als 15 Minuten dran" oder "der Server ist langsam" -
    -- gesperrt wird erst nach AP.SILENT_MAX Mal hintereinander.
    local st = s.store
    st.silent = (st.silent or 0) + 1
    if st.silent >= AP.SILENT_MAX then
        st.noReplicate, st.silent = Time() + AP.SILENT_PAUSE, nil
    end
    AP.lateUntil, AP.baseN = Time() + AP.LATE, s.startN
    local goOn = not (known or s.auto)
    Log("Vollscan: keine Antwort nach " .. math.floor(s.wait) .. " s" .. (goOn and " – weiter mit der Suche" or "") .. "; kommt sie noch, wird sie gelesen")
    if goOn then return AP.StartBrowse() end
    local quiet = s.auto
    Stop()
    AP.last = { ok = false, via = "Vollscan", at = Time(), why = "der Server hat nicht geantwortet" }
    if not quiet then
        Say("Auktionshaus: Der Server hat " .. math.floor(AP.REPLICATE_MAX / 60) .. " Minuten lang nicht geantwortet. Deine bisherigen Preise bleiben; kommt die Antwort noch, liest WeintCodex sie von selbst.")
    end
end

-- Der Taktgeber, solange ein Scan laeuft. `el` in Sekunden.
function AP.Step(el)
    local s = scan
    if not s then return end
    el = el or 0
    if s.phase == "read" then return ReadStep(el) end
    if s.phase == "replicate" then return WaitStep(el) end
    s.wait = s.wait + el
    -- Suche: auch das Warten auf "bereit" zaehlt mit.
    if s.wait >= AP.STALL then
        Log("Suche: " .. AP.STALL .. " s keine neue Seite")
        return Finish(false)
    end
    if s.pending then return TrySend() end
end
drv:SetScript("OnUpdate", K.Measured("Auktionspreise", function(_, el) AP.Step(el) end))

-- Darf jetzt ein Vollscan angefragt werden? true, oder false und der Grund.
function AP.CanReplicate(store, now)
    local ah = _G.C_AuctionHouse
    if not (type(ah) == "table" and ah.ReplicateItems) then return false, "Vollscan gibt es nicht" end
    now = now or Time()
    if (store and store.noReplicate or 0) > now then return false, "Vollscan: der Server antwortete zuletzt nicht – gleich die Suche" end
    local last = math.max(store and store.replicateAt or 0, AP.foreignAt or 0)
    local left = AP.REPLICATE_EVERY - (now - last)
    if left > 0 then return false, "Vollscan: keine 15 Minuten seit dem letzten – die Suche", left end
    return true
end

local function Minutes(sec)
    local m = math.max(1, math.ceil(sec / 60))
    return m == 1 and "einer Minute" or (m .. " Minuten")
end
AP.Minutes = Minutes

-- Der Vollscan geht gerade nicht. Die Suche Seite um Seite dauert lange: nur,
-- wenn keine brauchbaren Preise da sind, oder auf den zweiten Klick.
function AP.WantsSlow(store, now, left)
    local at = AP.KnownAt(store)
    if at <= now - AP.RECENT then return true end
    if AP.askedSlow and now - AP.askedSlow <= AP.CONFIRM then
        AP.askedSlow = nil
        return true
    end
    AP.askedSlow = now
    local age = now - at
    local old = age < 7200 and Minutes(age) or (math.floor(age / 3600) .. " Stunden")
    Say("Auktionshaus: Deine Preise sind von vor " .. old .. ". "
        .. (left and ("Den nächsten Vollscan erlaubt das Spiel in " .. Minutes(left) .. ".") or "Der Vollscan antwortet gerade nicht.")
        .. " Klick noch einmal, wenn du trotzdem jetzt Seite für Seite lesen willst – das dauert deutlich länger.")
    return false
end

-- Scan starten (Knopf, /wcui auktion scan; `auto` beim Oeffnen: nur Vollscan, leise).
function AP.Start(auto)
    if not AP.Active() then
        Say("Auktionspreise sind aus (Handel & Gespräche → Auktionshaus).")
        return false
    end
    if not AP.open then
        Say("Erst das Auktionshaus öffnen.")
        return false
    end
    if scan then
        -- Klick, waehrend der Scan vom Oeffnen noch wartet: jetzt ist es deiner
        -- (Meldungen, und ohne Preise nach einer Minute die Suche).
        if not auto then scan.auto = nil end
        return false
    end
    local ah = _G.C_AuctionHouse
    if type(ah) ~= "table" then
        Say("Dieser Client hat kein Auktionshaus, das Addons lesen dürfen.")
        return false
    end
    local store = AP.Store(AP.side, true)
    local now = Time()
    local can, why, left = AP.CanReplicate(store, now)
    if not can and (auto or not AP.WantsSlow(store, now, left)) then return false end
    scan = { store = store, side = AP.side, price = {}, qty = {}, names = {}, lots = 0, wait = 0, poll = 0, pages = 0, auto = auto or nil }
    AP.log = {}
    if auto then Log("Beim Öffnen: der letzte Stand ist älter als " .. math.floor(AP.AUTO_AGE / 60) .. " Minuten") end
    if not can then
        Log(why)
        return AP.StartBrowse()
    end
    scan.phase, scan.via, scan.send = "replicate", "Vollscan", true
    drv:Show()
    if ThrottleReady() then return SendReplicate() end
    Log("Das Auktionshaus ist beschäftigt – die Anfrage wartet")
    Progress()
    return true
end

-- 1.1.3.0: beim Oeffnen, wenn der letzte Stand (eigener vollstaendiger Scan
-- oder ein ganzer Scan von der Gilde) aelter als AP.AUTO_AGE ist - nur ueber
-- den Vollscan, nie seitenweise (die Suche stoert, was der Spieler tippt).
function AP.AutoScan()
    if not (AP.open and AP.Active() and Get("auto")) or scan then return false end
    if _G.InCombatLockdown and K.Bool(_G.InCombatLockdown(), true) then return false end
    local st = AP.Store(AP.side)
    local last = st and st.full or 0
    local sh = st and type(st.shared) == "table" and st.shared.at or 0
    if math.max(last, sh) > Time() - AP.AUTO_AGE then return false end
    return AP.Start(true)
end

-- Eine Antwort auf den Vollscan, die kein laufender Scan erwartet: die
-- eigene, nach der Wartezeit (AP.lateUntil), oder die auf die Anfrage eines
-- anderen Addons (AP.foreignPending). Gelesen wie ein eigener Vollscan.
local function Expected(now)
    return (AP.lateUntil or 0) >= now or (AP.foreignPending or 0) >= now
end
-- `told`: das Spiel hat es gemeldet. Ohne Meldung muss sich die Zahl der
-- Zeilen geaendert haben - sonst sind es die von vorher (AP.baseN).
-- Nach einem eigenen Vollscan (AP.restUntil) zaehlt nur, was dazukam.
function AP.Capture(how, told)
    if scan or not (AP.open and AP.Active()) then return false end
    local now, n = Time(), NumReplicate()
    if n <= 0 then return false end
    local rest = false
    if not (Expected(now) and (told or n ~= AP.baseN)) then
        rest = (AP.restUntil or 0) >= now and n > (AP.baseN or 0)
        if not rest then return false end
    end
    AP.lateUntil, AP.foreignPending = nil, nil
    local store = AP.Store(AP.side, true)
    scan = { store = store, side = AP.side, price = {}, qty = {}, names = {}, lots = 0, wait = 0, poll = 0, pages = 0,
             via = "Vollscan", capture = true, rest = rest or nil }
    BeginRead(rest and "der Rest" or how or "mitgelesen")
    drv:Show()
    return true
end

-- Eine spaete Antwort auf den Vollscan mitten in der Suche: die Suche endet,
-- gelesen wird der Vollscan (er ist vollstaendig, die Suche noch nicht).
local function SwitchToReplicate()
    local s = scan
    s.pending = nil
    AP.lateUntil, AP.foreignPending = nil, nil
    BeginRead("späte Antwort, Suche beendet")
end

-- Haken (1.1.3.0): ein anderes Addon fragt den Vollscan an, oder eine andere
-- Suche ersetzt die seitenweise Suche.
local function OnForeignReplicate()
    if AP.sendingReplicate then return end
    local now = Time()
    AP.foreignAt, AP.foreignPending, AP.baseN, AP.restUntil = now, now + AP.LATE, NumReplicate(), nil
    local st = AP.side and AP.Store(AP.side, true)
    if st then st.replicateAt = now end
    Log("Vollscan von einem anderen Addon angefragt – wird mitgelesen")
end
local function OnForeignQuery()
    if AP.sendingQuery or not (scan and scan.phase == "browse") then return end
    Log("Suche: eine andere Suche hat übernommen")
    if Count(scan.price) > 0 then return Finish(false) end
    Stop()
    AP.last = { ok = false, via = "Suche", at = Time(), why = "eine andere Suche hat übernommen" }
    Say("Auktionshaus: Scan abgebrochen – eine andere Suche hat übernommen. Klick noch einmal auf „Preise scannen“, wenn du fertig bist.")
end
AP.OnForeignReplicate, AP.OnForeignQuery = OnForeignReplicate, OnForeignQuery

function AP.HookClient()
    local ah, hook = _G.C_AuctionHouse, _G.hooksecurefunc
    if type(ah) ~= "table" or type(hook) ~= "function" or AP._hookedAH == ah then return end
    AP._hookedAH = ah
    if ah.ReplicateItems then pcall(hook, ah, "ReplicateItems", OnForeignReplicate) end
    for _, f in ipairs({ "SendBrowseQuery", "SearchForFavorites", "SearchForItemKeys" }) do
        if ah[f] then pcall(hook, ah, f, OnForeignQuery) end
    end
end

--------------------------------------------------
-- Nebenbei: was deine Suche zeigt
--------------------------------------------------

local passive = { price = {}, qty = {}, seen = 0 }
function AP.CollectPassive(reset)
    local ah = _G.C_AuctionHouse
    if not (ah and ah.GetBrowseResults) then return 0 end
    local ok, results = pcall(ah.GetBrowseResults)
    if not ok or type(results) ~= "table" then return 0 end
    if reset or #results < passive.seen then passive.seen = 0 end
    local price, qty = passive.price, passive.qty
    for id in pairs(price) do price[id], qty[id] = nil, nil end
    for k = passive.seen + 1, #results do
        local r = results[k]
        local key = type(r) == "table" and r.itemKey
        local id = type(key) == "table" and K.Plain(key.itemID)
        local p = type(r) == "table" and K.Plain(r.minPrice)
        if type(id) == "number" and type(p) == "number" and p > 0 then
            local q = K.Plain(r.totalQuantity)
            Record(passive, id, p, type(q) == "number" and q or 0)
        end
    end
    passive.seen = #results
    local store = AP.Store(AP.side, true)
    local n = store and AP.Merge(store, price, qty) or 0
    -- 1.0.5.11: auch das an die Gilde (ui/auctionshare.lua, "Live-Preise").
    if n > 0 and AP.OnPassiveHook then
        for id, p in pairs(price) do AP.OnPassiveHook(AP.side, id, p, qty[id]) end
    end
    return n
end

-- 6.113.0.0 (Beta-Test: Tooltip „45 Kupfer“, im Auktionshaus 1 Silber 80 -
-- das billige Angebot war gekauft, die Zahl blieb bis zum naechsten Scan):
-- die Angebotsliste beim Kaufen ist der genaueste Blick, den es gibt. Ihr
-- guenstigstes Angebot ersetzt den gemerkten Preis - auch nach jedem Kauf,
-- weil das Spiel die Liste dann neu schickt. Leere Liste: nichts geaendert
-- (kein Angebot ist kein Preis).
function AP.CollectSearch(event, arg)
    local ah = _G.C_AuctionHouse
    if not ah then return nil end
    local id, best, total = nil, nil, 0
    if event == "COMMODITY_SEARCH_RESULTS_UPDATED" then
        id = K.Plain(arg)
        if type(id) ~= "number" or not (ah.GetNumCommoditySearchResults and ah.GetCommoditySearchResultInfo) then return nil end
        local ok, n = pcall(ah.GetNumCommoditySearchResults, id)
        n = ok and K.Plain(n) or 0
        for i = 1, (type(n) == "number" and n or 0) do
            local ok2, r = pcall(ah.GetCommoditySearchResultInfo, id, i)
            local p = ok2 and type(r) == "table" and K.Plain(r.unitPrice)
            local q = ok2 and type(r) == "table" and K.Plain(r.quantity)
            if type(p) == "number" and p > 0 then
                if not best or p < best then best = p end
                if type(q) == "number" then total = total + q end
            end
        end
    elseif event == "ITEM_SEARCH_RESULTS_UPDATED" then
        local key = arg
        id = type(key) == "table" and K.Plain(key.itemID)
        if type(id) ~= "number" or not (ah.GetNumItemSearchResults and ah.GetItemSearchResultInfo) then return nil end
        local ok, n = pcall(ah.GetNumItemSearchResults, key)
        n = ok and K.Plain(n) or 0
        for i = 1, (type(n) == "number" and n or 0) do
            local ok2, r = pcall(ah.GetItemSearchResultInfo, key, i)
            local b = ok2 and type(r) == "table" and K.Plain(r.buyoutAmount)
            local q = ok2 and type(r) == "table" and K.Plain(r.quantity)
            q = (type(q) == "number" and q > 0) and q or 1
            if type(b) == "number" and b > 0 then
                local p = math.floor(b / q + 0.5)
                if not best or p < best then best = p end
                total = total + q
            end
        end
    else
        return nil
    end
    if not best then return nil end
    local store = AP.Store(AP.side, true)
    if not store then return nil end
    store.items[id] = AP.Pack(best, total, AP.Day())
    if AP.OnPassiveHook then AP.OnPassiveHook(AP.side, id, best, total) end
    return best
end

--------------------------------------------------
-- Knopf am Auktionshaus
--------------------------------------------------

local function ButtonTooltip(self)
    local gt = _G.GameTooltip
    if not gt then return end
    gt:SetOwner(self, "ANCHOR_BOTTOM")
    gt:AddLine("Preise scannen")
    for _, line in ipairs(AP.StatusLines()) do gt:AddLine(line, 1, 1, 1, true) end
    gt:Show()
end

function AP.EnsureButton()
    local host = _G.AuctionHouseFrame
    if AP.button or type(host) ~= "table" then return AP.button end
    local b = CreateFrame("Button", "WeintCodexAuctionScan", host, "UIPanelButtonTemplate")
    b:SetSize(140, 20)
    -- UNGEMESSEN: in der Titelzeile links vom Schliessen-Knopf.
    b:SetPoint("TOPRIGHT", host, "TOPRIGHT", -28, -1)
    b:SetScript("OnClick", function() AP.Start() end)
    b:SetScript("OnEnter", ButtonTooltip)
    b:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    AP.button = b
    Progress()
    -- 1.0.8.7: der Codex-Knopf der Titelleiste reiht sich links davon ein.
    local CL = WeintCodex.UICodexLinks
    if CL and CL.Arrange then pcall(CL.Arrange, host) end
    return b
end

--------------------------------------------------
-- Bericht: /wcui auktion, Knopf, Selbstpruefung
--------------------------------------------------

local SIDE_LABEL = { Alliance = "Allianz", Horde = "Horde", Neutral = "neutral" }

function AP.StatusLines(side)
    side = side or AP.side or AP.Faction()
    local out = {}
    local store = AP.Store(side)
    local label = "Auktionshaus " .. (SIDE_LABEL[side] or side)
    if not store then
        out[1] = label .. ": noch nie gelesen."
        return out
    end
    local n = Count(store.items)
    if store.full and _G.date then
        out[1] = label .. ": " .. Thousands(n) .. " Gegenstände, zuletzt vollständig "
            .. _G.date("%d.%m. %H:%M", store.full) .. " (" .. (store.via or "?") .. ", "
            .. Thousands(store.lots or 0) .. " Angebote)"
    else
        out[1] = label .. ": " .. Thousands(n) .. " Gegenstände, noch kein vollständiger Scan"
    end
    if store.took then out[#out + 1] = "Der letzte Vollscan dauerte " .. store.took .. " s – die meiste Zeit schickt der Server." end
    local _, _, left = AP.CanReplicate(store)
    if left then out[#out + 1] = "Nächster Vollscan möglich in " .. Minutes(left) .. "." end
    local sh = store.shared
    if type(sh) == "table" and sh.at and _G.date then
        out[#out + 1] = "Zuletzt von Spielern: " .. Thousands(sh.n or 0) .. " Gegenstände von " .. (sh.from or "?")
            .. " (" .. (WeintCodex.UIAuctionShare and WeintCodex.UIAuctionShare.ViaName(sh.via) or tostring(sh.via or "?")) .. "), Scan vom " .. _G.date("%d.%m. %H:%M", sh.at)
    end
    if K.Get(KEY, "ahAutoScan") then
        out[#out + 1] = "Beim Öffnen scannt WeintCodex selbst, wenn der Stand älter als " .. math.floor(AP.AUTO_AGE / 60) .. " Minuten ist."
    end
    if (store.noReplicate or 0) > Time() then
        out[#out + 1] = "Der Vollscan blieb zuletzt ohne Antwort – bis " .. (_G.date and _G.date("%d.%m.", store.noReplicate) or "?")
            .. " gleich die Suche."
    end
    return out
end

function AP.Report()
    local out = {}
    local sides = { AP.Faction() }
    if sides[1] ~= "Neutral" then sides[2] = "Neutral" end
    for _, side in ipairs(sides) do
        for _, l in ipairs(AP.StatusLines(side)) do out[#out + 1] = l end
    end
    if AP.last then
        local l = AP.last
        out[#out + 1] = "Letzter Scan: " .. (l.ok and ((l.full and "vollständig" or "unvollständig") .. " über " .. l.via
            .. ", " .. Thousands(l.lots) .. " Angebote, " .. Thousands(l.n) .. " Gegenstände")
            or ("ohne Ergebnis (" .. (l.why or l.via) .. ")"))
    end
    if #AP.log > 0 then
        out[#out + 1] = "Schritte:"
        for _, m in ipairs(AP.log) do out[#out + 1] = "  " .. m end
    end
    if AP.ShareLines then
        for _, l in ipairs(AP.ShareLines()) do out[#out + 1] = l end
    end
    out[#out + 1] = "Der Preis ist das günstigste Sofortkauf-Angebot je Stück, als du zuletzt hingeschaut hast – kein Durchschnitt."
    return out
end

--------------------------------------------------
-- Modul
--------------------------------------------------

local ev = CreateFrame("Frame")
AP.events = ev
local AH_EVENTS = { "REPLICATE_ITEM_LIST_UPDATE", "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED",
                    "AUCTION_HOUSE_BROWSE_RESULTS_ADDED", "AUCTION_HOUSE_THROTTLED_SYSTEM_READY",
                    "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_FAILURE",
                    "AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED" }

local function SetAHEvents(on)
    for _, e in ipairs(AH_EVENTS) do
        if on then pcall(ev.RegisterEvent, ev, e) else pcall(ev.UnregisterEvent, ev, e) end
    end
end

local function OnEvent(_, event, arg)
    if event == "COMMODITY_SEARCH_RESULTS_UPDATED" or event == "ITEM_SEARCH_RESULTS_UPDATED" then
        if AP.open then AP.CollectSearch(event, arg) end
        return
    end
    if event == "AUCTION_HOUSE_SHOW" then
        AP.open, AP.side = true, AP.SideHere()
        passive.seen = 0
        SetAHEvents(true)
        -- Das Fenster laedt das Spiel erst beim Ansprechen - womoeglich
        -- erst nach diesem Ereignis.
        if not AP.EnsureButton() and _G.C_Timer and _G.C_Timer.After then
            _G.C_Timer.After(0, function()
                if AP.open and AP.Active() then AP.EnsureButton() end
            end)
        end
        if AP.button then AP.button:Show() end
        AP.HookClient()
        -- 1.1.3.0: eine Antwort, die nach dem Schliessen kam, und der Scan
        -- beim Oeffnen - beides einen Moment spaeter (das Fenster laedt).
        if _G.C_Timer and _G.C_Timer.After then
            _G.C_Timer.After(AP.AUTO_DELAY, function()
                if not (AP.open and AP.Active()) or scan then return end
                if not AP.Capture("Antwort von vorhin") then AP.AutoScan() end
            end)
        end
    elseif event == "AUCTION_HOUSE_CLOSED" then
        AP.open = nil
        if scan then
            Log("Auktionshaus geschlossen")
            Finish(false, true)
        end
        AP.side = nil
        SetAHEvents(false)
    elseif event == "REPLICATE_ITEM_LIST_UPDATE" then
        if scan and scan.phase == "replicate" and scan.asked then BeginRead("gemeldet")
        elseif scan and scan.phase == "browse" and Expected(Time()) then SwitchToReplicate()
        elseif not scan then AP.Capture(nil, true) end
    elseif event == "AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED" then
        -- Das Spiel hat eine Anfrage verworfen, gerade eben - wohl unsere.
        if scan and scan.phase == "replicate" and not scan.send and scan.wait <= AP.DROP_WINDOW and scan.tries < AP.SEND_TRIES then
            Log("Vollscan: das Spiel hat die Anfrage verworfen")
            scan.send, scan.sendWait = true, 0
        end
    elseif event == "AUCTION_HOUSE_BROWSE_FAILURE" then
        if scan and scan.phase == "browse" then Fail("das Auktionshaus hat die Suche abgelehnt") end
    elseif event == "AUCTION_HOUSE_THROTTLED_SYSTEM_READY" then
        if scan then TrySend() end
    elseif scan and scan.phase == "browse" then
        CollectBrowse(event == "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" and arg or nil)
    elseif Get("passive") and AP.open then
        AP.CollectPassive(event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
    end
end
ev:SetScript("OnEvent", K.Measured("Auktionspreise", OnEvent))
AP.OnEvent = OnEvent

local function Apply()
    local on = AP.Active()
    for _, e in ipairs({ "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED" }) do
        if on then pcall(ev.RegisterEvent, ev, e) else pcall(ev.UnregisterEvent, ev, e) end
    end
    if on then AP.HookTooltips() AP.HookClient() end
    if not on then
        if scan then Stop() end
        SetAHEvents(false)
        AP.open, AP.side = nil, nil
    end
    if AP.button then AP.button:SetShown(on) end
end
AP.Apply = Apply

local function Build(B)
    local off = function() return not K.Get(KEY, "ahPrices") end
    B:Section("Auktionshaus", "Ein Knopf oben am Auktionshaus liest alle Angebote. Danach steht in jedem Tooltip das günstigste Angebot je Stück – mit dem Tag, an dem du es gesehen hast.")
    B:Row({ type = "toggle", label = "Auktionspreise", key = "ahPrices",
            description = "Knopf „Preise scannen“ am Auktionshaus, Preis im Tooltip." },
          { type = "toggle", label = "Preis des Stapels", key = "ahStack", disabled = off,
            description = "In den Taschen: was der ganze Stapel kostet." })
    B:Row({ type = "toggle", label = "Auch beim Stöbern merken", key = "ahPassive", disabled = off,
            description = "Was deine eigene Suche im Auktionshaus zeigt, ohne Scan." },
          { type = "toggle", label = "Beim Öffnen scannen", key = "ahAutoScan", disabled = off,
            description = "Liest das Auktionshaus beim Öffnen selbst, wenn dein Stand älter als 30 Minuten ist – nur über den schnellen Vollscan. Der neue Stand geht an die Gilde." })
    B:Section("Verkaufen", "Neben dem Auktionshaus deine Taschen, die wertvollsten zuerst – Klick legt den Gegenstand in den Verkauf. Eingestellt wird mit dem Knopf des Spiels.")
    B:Row({ type = "toggle", label = "Verkaufsliste", key = "ahSell",
            description = "Liste deiner Taschen neben dem Auktionshaus, nach Wert sortiert." },
          { type = "toggle", label = "Automatisch unterbieten", key = "ahUndercut",
            description = "Setzt den Preis 1 Silber unter das günstigste Angebot, das nicht deins ist." })
    B:Section("Preise von anderen Spielern", "Dein eigener Scan geht immer vor. Fremde Preise stehen im Tooltip als „von Spielern“; einer, der mehr als dreimal so hoch oder niedrig ist wie der bekannte, zählt erst, wenn ein zweiter Spieler ihn bestätigt.")
    B:Row({ type = "toggle", label = "Mit der Gilde teilen", key = "ahShareGuild", disabled = off,
            description = "Hat ein Gildenmitglied mit WeintCodex frischere Preise, kommen sie zu dir – und deine zu ihm." },
          { type = "toggle", label = "Preise von anderen Auktionshaus-Addons, die wie WeintCodex arbeiten, übernehmen",
            key = "ahListenFG", disabled = off,
            description = "Nur zuhören: tritt ihrem gemeinsamen, versteckten Kanal bei und sendet nie etwas." })
    B:Note("Gemerkt wird je Realm und Auktionshaus (Allianz, Horde, neutral), höchstens 30 Tage. Was zuletzt passiert ist: /wcui auktion.")
end

-- An den Komfort haengen: Standardwerte und eine Seite.
local mod = K.Module(KEY)
if mod then
    for k, v in pairs(AP.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
    mod.pages[#mod.pages + 1] = { key = "auktion", label = "Auktionshaus", build = Build }
end

K.Listen(function(kind, key)
    if (kind == "active" or kind == "setting") and key == KEY then Apply() end
end)

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/auctionprices.lua", function() return { SETTING = SETTING, found = found, SIDE_LABEL = SIDE_LABEL } end)
