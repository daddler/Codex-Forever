--------------------------------------------------
-- WeintCodex :: Berufe - Werkzeuge (Gilde, Planer, Merkliste, Abklingzeiten)
--------------------------------------------------
-- Seit 6.129.0.0, Wunsch des Spielers ("sowas wie Profession Master"). Nach
-- dem VERHALTEN von Profession Master gebaut, ohne dessen Code - das Addon
-- ist "All Rights Reserved". Vier Werkzeuge auf der Codex-Seite "Berufe",
-- unter den Berufen in der Seitenleiste:
--
--   Gilde          wer (Gilde und eigene Twinks) welches Rezept kann. Dafuer
--                  teilt WeintCodex die eigenen GELERNTEN Rezepte still als
--                  Addon-Nachricht mit der Gilde (Prefix WCPR, nur GUILD;
--                  Schalter SavedData.profShare, an). Gesendet werden nur
--                  Beruf, Fertigkeit und Zaubernummern - nichts sonst.
--   Planer         guenstigster Weg bis zur Obergrenze der Fertigkeit, mit
--                  Einkaufsliste. Preise nur aus den eigenen Auktionspreisen;
--                  ein Rezept mit unbekanntem Preis ist "unbekannt", nie 0.
--   Merkliste      vorgemerkte Rezepte, was an Reagenzien fehlt (gezaehlt
--                  ueber alle eigenen Charaktere, wenn der Bestand an ist).
--   Abklingzeiten  welche Rezepte gerade abklingen, je Charakter. Welche
--                  Rezepte eine haben, sagt der Client beim Herstellen -
--                  keine feste Liste.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.ProfTools = {}

local PT  = WeintCodex.ProfTools
local PRO = WeintCodex.Professions
local P   = WeintCodex.ProfessionData
local C   = WeintCodex.Colors

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end

local function Now() return (_G.time and _G.time()) or 0 end

local function Me()
    local n = _G.UnitName and Plain(_G.UnitName("player"))
    local r = WeintCodex.RealmName()
    if type(n) ~= "string" then return nil end
    return n .. "-" .. (type(r) == "string" and r or ""), n
end

local function SD()
    local sd = WeintCodex.SavedData
    return type(sd) == "table" and sd or nil
end

PT.TOOLS = {
    { key = "gilde",    label = "Gilde" },
    { key = "planer",   label = "Planer" },
    { key = "merkliste", label = "Merkliste" },
    { key = "cooldowns", label = "Abklingzeiten" },
    -- 1.3.0.0: das Angel-Logbuch (modules/fishlog.lua).
    { key = "angeln",    label = "Angeln" },
    -- 1.4.0.0: was Herstellen nach dem Auktionshaus-Scan einbringt.
    { key = "gewinn",    label = "Gewinn" },
    -- 1.0.12.0: Kisten fuer die Haendlergunst (Wunsch nach Crafter's Journal,
    -- eigener Code; Daten data/favorcrates.lua).
    { key = "kisten",    label = "Kisten" },
}

--------------------------------------------------
-- Rezepte nach Zauber und nach Gegenstand
--------------------------------------------------

local bySpellR, byItem, byBook
local function Index()
    if bySpellR then return end
    bySpellR, byItem, byBook = {}, {}, {}
    for _, p in ipairs(P and P.PROFS or {}) do
        for _, r in ipairs(PRO.Recipes(p.key)) do
            bySpellR[r.spell] = r
            if r.recipeItem then byBook[r.recipeItem] = byBook[r.recipeItem] or r end
            if r.item then
                byItem[r.item] = byItem[r.item] or {}
                table.insert(byItem[r.item], r)
            end
        end
    end
end
function PT.RecipeBySpell(id) Index() return bySpellR[id] end
function PT.RecipesForItem(id) Index() return byItem[id] end
-- Das Rezept, das ein Rezept-Gegenstand (Plaene, Muster, Formel) lehrt.
function PT.RecipeOfBook(id) Index() return byBook[id] end

-- 1.0.7.13 (Wunsch eines Spielers: "bei Rezepten anzeigen, ob Charakter xy
-- es noch lernen kann oder schon hat"): je eigenem Charakter mit dem Beruf
-- eine Zeile. Nie geraten: wer das Berufsfenster nie offen hatte, ist
-- "noch nicht gelesen" - ausser die Fertigkeit reicht sicher nicht.
-- Liefert { { name, text, colorKey }, ... } oder nil.
function PT.BookStatus(id, me)
    local r = PT.RecipeOfBook(id)
    local sd = WeintCodex.SavedData
    if not (r and r.spell and type(sd) == "table" and type(sd.professions) == "table") then return nil end
    local out = {}
    for who, m in pairs(sd.professions) do
        local sk = type(m) == "table" and type(m.skills) == "table" and m.skills[r.key]
        if sk and type(sk.rank) == "number" then
            local text, col
            local known = type(m.known) == "table" and m.known[r.spell]
            local scanned = type(m.scanned) == "table" and m.scanned[r.key]
            if known then text, col = "Gelernt", "success"
            elseif r.learn and sk.rank < r.learn then
                text, col = "Braucht " .. r.learn .. " (hat " .. sk.rank .. ")", "warning"
            elseif not scanned then text, col = "Noch nicht gelesen", "textFaint"
            else text, col = "Kann es lernen", "goldBright" end
            out[#out + 1] = { name = who:match("^([^-]+)") or who, full = who, text = text, color = col }
        end
    end
    if #out == 0 then return nil end
    table.sort(out, function(a, b)
        if (a.full == me) ~= (b.full == me) then return a.full == me end
        return a.name < b.name
    end)
    return out, r
end

--------------------------------------------------
-- Gilde: wer kann was
--------------------------------------------------

PT.PREFIX = "WCPR"
PT.MSG_MAX = 250
PT.SEND_GAP = 1.5
PT.KEEP_DAYS = 45
PT.ANSWER_EVERY = 600     -- hoechstens alle 10 Minuten auf eine Frage antworten
PT.RATE_MAX = 40          -- Nachrichten je Absender und Minute

function PT.Sharing()
    local sd = SD()
    if not sd then return false end
    if sd.profShare == nil then sd.profShare = true end
    return sd.profShare and true or false
end

function PT.SetSharing(on)
    local sd = SD()
    if sd then sd.profShare = on and true or false end
    PT.ApplyShare()
end

function PT.Guild()
    local sd = SD()
    if not sd then return nil end
    sd.guildProfs = sd.guildProfs or {}
    return sd.guildProfs
end

-- 36er-Zahlen halten die Nachrichten kurz.
local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"
function PT.B36(n)
    if n == 0 then return "0" end
    local s = ""
    while n > 0 do
        local d = n % 36
        s = DIGITS:sub(d + 1, d + 1) .. s
        n = math.floor(n / 36)
    end
    return s
end

-- Nachrichten fuer einen Beruf: "D|Beruf|Rang|Max|Teil|Teile|id,id,...".
function PT.Encode(prof, rank, max, ids)
    table.sort(ids)
    local chunks, cur = {}, {}
    local headLen = #prof + 24
    local len = headLen
    for _, id in ipairs(ids) do
        local s = PT.B36(id)
        if len + #s + 1 > PT.MSG_MAX and #cur > 0 then
            chunks[#chunks + 1] = cur
            cur, len = {}, headLen
        end
        cur[#cur + 1] = s
        len = len + #s + 1
    end
    if #cur > 0 or #chunks == 0 then chunks[#chunks + 1] = cur end
    local out = {}
    for i, c in ipairs(chunks) do
        out[i] = "D|" .. prof .. "|" .. rank .. "|" .. (max or 0) .. "|" .. i .. "|" .. #chunks .. "|" .. table.concat(c, ",")
    end
    return out
end

-- Eine empfangene Zeile pruefen. Gibt prof, rank, max, part, parts, ids zurueck - oder nil.
function PT.Decode(text)
    if type(text) ~= "string" or #text > 255 then return nil end
    local prof, rank, max, part, parts, list = text:match("^D|(%a+)|(%d+)|(%d+)|(%d+)|(%d+)|([%w,]*)$")
    if not (prof and PRO.byKey[prof]) then return nil end
    rank, max, part, parts = tonumber(rank), tonumber(max), tonumber(part), tonumber(parts)
    if rank > 1000 or max > 1000 or part < 1 or parts < 1 or part > parts or parts > 40 then return nil end
    local ids = {}
    for w in list:gmatch("[^,]+") do
        local id = tonumber(w, 36)
        if not id or id > 10000000 then return nil end
        ids[#ids + 1] = id
    end
    return prof, rank, max, part, parts, ids
end

local queue = {}
PT.queue = queue
local lastQueued = 0

-- Die eigenen Berufe in die Warteschlange (nur gelesene Berufe: was nie im
-- Berufsfenster war, ist unbekannt und wird nicht als "kann nichts" geteilt).
function PT.QueueOwn()
    if not (PT.Sharing() and _G.IsInGuild and Plain(_G.IsInGuild())) then return 0 end
    local m = PRO.Memory()
    if not m then return 0 end
    local skills = PRO.Skills()
    -- Nur die eigenen Berufszeilen ersetzen; Haendler (V|) bleiben drin.
    for i = #queue, 1, -1 do if queue[i]:sub(1, 2) == "D|" then table.remove(queue, i) end end
    for key, s in pairs(skills) do
        if m.scanned[key] then
            local ids = {}
            for _, r in ipairs(PRO.Recipes(key)) do
                if m.known[r.spell] then ids[#ids + 1] = r.spell end
            end
            for _, line in ipairs(PT.Encode(key, s.rank, s.max, ids)) do queue[#queue + 1] = line end
        end
    end
    lastQueued = Now()
    if #queue > 0 and PT.sender then PT.sender:Show() end
    return #queue
end

local nextSend = 0
function PT.SendNext(now)
    if #queue == 0 then return true end
    if now < nextSend then return false end
    if _G.InCombatLockdown and Plain(_G.InCombatLockdown()) then return false end
    local cc = _G.C_ChatInfo
    if not (cc and cc.SendAddonMessage and PT.Sharing()) then
        for i = #queue, 1, -1 do queue[i] = nil end
        return true
    end
    local ok, res = WeintCodex.Comm.Send(PT.PREFIX, queue[1], "GUILD")
    if ok and (res == nil or res == true or res == 0) then
        table.remove(queue, 1)
        nextSend = now + PT.SEND_GAP
    else
        nextSend = now + 5
    end
    return #queue == 0
end

local senders = {}
local staging = {}
function PT.OnAddonMessage(prefix, text, channel, sender)
    if prefix ~= PT.PREFIX or channel ~= "GUILD" or type(sender) ~= "string" then return end
    local me, short = Me()
    local name = sender:match("^([^-]+)") or sender
    if sender == me or name == short then return end
    local t = Now()
    local s = senders[sender]
    if not s or t - s[1] > 60 then s = { t, 0 } senders[sender] = s end
    s[2] = s[2] + 1
    if s[2] > PT.RATE_MAX then return end
    if text == "Q" then
        -- Jemand fragt nach: hoechstens alle 10 Minuten antworten, zeitversetzt.
        if t - lastQueued > PT.ANSWER_EVERY and _G.C_Timer and _G.C_Timer.After then
            lastQueued = t
            -- 6.144.0.0: auch die eigenen Haendler - wer spaeter einloggt,
            -- bekommt sie so ebenfalls.
            _G.C_Timer.After(5 + math.random() * 20, function() PT.QueueOwn() PT.QueueOwnVendors() end)
        end
        return
    end
    if text:sub(1, 2) == "V|" then
        local id, e = PT.DecodeVendor(text)
        if id then e.s, e.by = true, name PT.StoreVendor(id, e) end
        return
    end
    local prof, rank, max, part, parts, ids = PT.Decode(text)
    if not prof then return end
    local key = sender .. "|" .. prof
    local st = staging[key]
    if part == 1 or not st or st.parts ~= parts then st = { parts = parts, got = 0, ids = {} } staging[key] = st end
    st.got = st.got + 1
    for _, id in ipairs(ids) do st.ids[id] = true end
    if st.got < parts then return end
    staging[key] = nil
    local g = PT.Guild()
    if not g then return end
    g[name] = g[name] or {}
    g[name][prof] = { rank = rank, max = max > 0 and max or nil, known = st.ids, at = t }
end

-- Alte Eintraege (laenger nicht gehoert) raus.
function PT.Prune()
    local g = PT.Guild()
    if not g then return end
    local limit = Now() - PT.KEEP_DAYS * 86400
    for name, profs in pairs(g) do
        local any = false
        for prof, e in pairs(profs) do
            if (e.at or 0) < limit then profs[prof] = nil else any = true end
        end
        if not any then g[name] = nil end
    end
end

-- Wer ein Rezept kann: eigene Charaktere (aus dem Berufsfenster gemerkt) und
-- die Gilde. Liste von { name, own }.
function PT.Crafters(spell)
    local out = {}
    local sd = SD()
    local me = Me()
    for char, m in pairs(sd and sd.professions or {}) do
        if type(m) == "table" and m.known and m.known[spell] then
            out[#out + 1] = { name = (char:match("^([^-]+)") or char), own = true, me = char == me }
        end
    end
    for name, profs in pairs(PT.Guild() or {}) do
        for _, e in pairs(profs) do
            if e.known and e.known[spell] then out[#out + 1] = { name = name } break end
        end
    end
    table.sort(out, function(a, b)
        if (a.own or false) ~= (b.own or false) then return a.own and true or false end
        return a.name < b.name
    end)
    return out
end

function PT.CraftersText(spell, max)
    local list = PT.Crafters(spell)
    if #list == 0 then return nil end
    local names = {}
    for i, c in ipairs(list) do
        if i > (max or 6) then break end
        names[#names + 1] = c.me and "du" or c.name
    end
    local more = #list - #names
    return table.concat(names, ", ") .. (more > 0 and (" und " .. more .. " weitere") or "")
end

-- Tooltip eines Gegenstands: "Herstellbar von …".
local function OnItem(tt, data)
    if tt ~= _G.GameTooltip and tt ~= _G.ItemRefTooltip then return end
    if tt.IsForbidden and tt:IsForbidden() then return end
    local AP = WeintCodex.UIAuctionPrices
    local id
    if AP and AP.ItemIdOf then id = AP.ItemIdOf(tt, data)
    else id = type(data) == "table" and Plain(data.id) or nil end
    if type(id) ~= "number" then return end
    -- 6.135.0.0: steht er auf der Merkliste und fehlt noch?
    local sd = SD()
    local w = sd and (next(sd.profWatchItems or {}) or next(sd.profWatch or {})) and PT.Missing()[id]
    if w then
        local g = C.goldBright or C.accent
        tt:AddLine("Merkliste: dir fehlen noch " .. w, g[1], g[2], g[3])
    end
    local bs = PT.BookStatus(id, (Plain(_G.UnitName and _G.UnitName("player")) or "") .. "-" .. (WeintCodex.RealmName() or ""))
    if bs then
        for _, b in ipairs(bs) do
            local c = C[b.color] or C.textMuted
            local n = C.textMuted
            tt:AddDoubleLine(b.name, b.text, n[1], n[2], n[3], c[1], c[2], c[3])
        end
    end
    local rs = PT.RecipesForItem(id)
    if not rs then return end
    for _, r in ipairs(rs) do
        local text = PT.CraftersText(r.spell, 5)
        if text then
            local m = C.textMuted
            tt:AddLine("Herstellbar von: " .. text, m[1], m[2], m[3], true)
            return
        end
    end
end
PT.OnItem = OnItem

function PT.HookTooltips()
    if PT._hooked then return end
    PT._hooked = true
    local tdp, e = _G.TooltipDataProcessor, _G.Enum and _G.Enum.TooltipDataType
    if tdp and tdp.AddTooltipPostCall and e and e.Item then
        pcall(tdp.AddTooltipPostCall, e.Item, OnItem)
    else
        for _, n in ipairs({ "GameTooltip", "ItemRefTooltip" }) do
            local tt = _G[n]
            if type(tt) == "table" and tt.HookScript then
                tt:HookScript("OnTooltipSetItem", function(self) OnItem(self) end)
            end
        end
    end
end

--------------------------------------------------
-- Planer
--------------------------------------------------

-- Preis eines Reagenz aus den eigenen Auktionspreisen, sonst nil.
function PT.Price(id)
    local AP = WeintCodex.UIAuctionPrices
    local f = AP and AP.Lookup and AP.Lookup(id)
    return f and type(f.price) == "number" and f.price or nil
end

-- Kosten eines Herstellens; nil, wenn ein Preis fehlt.
function PT.CraftCost(r)
    local sum = 0
    for _, e in ipairs(r.reagents) do
        -- 1.0.7.38: Haendler oder Auktion, was billiger ist (nicht nur Auktion).
        local p = PT.BuyPrice and PT.BuyPrice(e[1]) or PT.Price(e[1])
        if not p then return nil end
        sum = sum + p * e[2]
    end
    return sum
end

--------------------------------------------------
-- Gewinn je Rezept (1.4.0.0, Wunsch: "anzeigen lassen, wie profitabel das
-- Herstellen eines Items ist - nach dem Scannen des Auktionshauses"; nach
-- dem Verhalten von Naowh Forever Professions, eigener Code).
--   Erloes  = Auktionspreis des Erzeugnisses × Stueckzahl, minus 5 % Gebuehr
--   Kosten  = je Reagenz der guenstigste bekannte Einkauf: selbst gesehener
--             Haendler, Haendlerpreis aus dem Bestand, Auktionshaus
--   Stueckzahl je Herstellen sagt der Client (GetRecipeSchematic). Fehlt
--   eine Zahl, gibt es keinen Gewinn - nie einen geschaetzten.
-- Die Ablage der Gebuehr fuer das Einstellen ist nicht eingerechnet (haengt
-- an Dauer und Verkaufspreis beim Haendler).
--------------------------------------------------

PT.AH_CUT = 0.05

-- Guenstigster Haendlerpreis je Stueck, oder nil.
function PT.VendorPrice(id)
    local best
    for _, v in ipairs(PT.Vendors(id)) do
        if type(v.p) == "number" and v.p > 0 then
            local each = v.p / math.max(1, v.q or 1)
            if not best or each < best then best = each end
        end
    end
    local d = WeintCodex.VendorPrices
    local fixed = d and d[id]
    if type(fixed) == "number" and (not best or fixed < best) then best = fixed end
    return best
end

-- Einkauf eines Reagenz: Preis je Stueck und woher ("Händler"/"Auktion").
function PT.BuyPrice(id)
    local v, a = PT.VendorPrice(id), PT.Price(id)
    if v and (not a or v <= a) then return v, "Händler" end
    if a then return a, "Auktion" end
    return nil
end

-- Stueckzahl je Herstellen (Client), oder nil.
local madeCache = {}
function PT.Made(r)
    if madeCache[r.spell] ~= nil then return madeCache[r.spell] or nil end
    local tsu = _G.C_TradeSkillUI
    local n
    if tsu and tsu.GetRecipeSchematic then
        local ok, sch = pcall(tsu.GetRecipeSchematic, r.spell, false)
        if ok and type(sch) == "table" then
            local lo, hi = Plain(sch.quantityMin), Plain(sch.quantityMax)
            if type(lo) == "number" and lo > 0 then
                n = (type(hi) == "number" and hi > lo) and (lo + hi) / 2 or lo
            end
        end
    end
    madeCache[r.spell] = n or false
    return n
end
PT.madeCache = madeCache

-- { sale, cost, profit, roi, made, missing = Grund } fuer ein Rezept.
-- 1.0.12.0 (nach Crafter's Journal, eigener Code): usable = gelernte
-- Rezepte - Zwischenprodukte (Stoffballen, Barren) dann kaufen ODER selbst
-- herstellen, was billiger ist. Dazu: Verkauf an den Haendler, wenn der mehr
-- bringt, und wie viele man herstellen sollte, ohne den Markt zu fluten.
PT.BATCH_SHARE = 0.25     -- hoechstens ein Viertel dessen, was im Angebot ist
PT.BATCH_MAX = 20
PT.BATCH_TEST = 3         -- wenig im Angebot oder Signal: erst ein paar probieren

local function VendorSell(id)
    local gi = (_G.C_Item and _G.C_Item.GetItemInfo) or _G.GetItemInfo
    if not gi then return nil end
    local ok, name, _, _, _, _, _, _, _, _, _, sell = pcall(gi, id)
    sell = ok and Plain(sell) or nil
    return type(sell) == "number" and sell > 0 and sell or nil
end

function PT.Profit(r, usable)
    local out = {}
    if not r.item then out.missing = "kein Erzeugnis" return out end
    local each = PT.Price(r.item)
    local vend = VendorSell(r.item)
    if not each and not vend then out.missing = "Erzeugnis nie im Auktionshaus gesehen" return out end
    local made = PT.Made(r)
    if not made then out.missing = "Stückzahl unbekannt" return out end
    local cost, crafted = 0, false
    for _, e in ipairs(r.reagents) do
        local p, how
        if usable then p, how = PT.UnitCost(e[1], usable) else p = PT.BuyPrice(e[1]) end
        if not p then out.missing = "Preis von " .. PRO.ItemName(e[1]) .. " unbekannt" return out end
        if how == "herstellen" then crafted = true end
        cost = cost + p * e[2]
    end
    out.made = made
    local ah = each and math.floor(each * made * (1 - PT.AH_CUT)) or nil
    local vs = vend and math.floor(vend * made) or nil
    if vs and (not ah or vs >= ah) then out.sale, out.toVendor = vs, true else out.sale = ah end
    out.cost = math.floor(cost + 0.5)
    out.crafted = crafted
    out.profit = out.sale - out.cost
    out.roi = out.cost > 0 and (out.profit / out.cost * 100) or nil
    -- Wie viele: an den Haendler beliebig; sonst nach dem Angebot.
    if out.profit > 0 then
        if out.toVendor then
            out.batch = nil
        else
            local AP = WeintCodex.UIAuctionPrices
            local e = AP and AP.Lookup and AP.Lookup(r.item)
            local qty = e and type(e.qty) == "number" and e.qty or nil
            local MI = WeintCodex.UIMarketInfo
            out.signal = MI and MI.Signal and MI.Signal(r.item) or nil
            if qty and qty >= 8 and not out.signal then
                out.batch = math.max(1, math.min(PT.BATCH_MAX, math.floor(qty * PT.BATCH_SHARE / made)))
            else
                out.batch = PT.BATCH_TEST
            end
        end
    end
    return out
end

-- Chance auf einen Punkt bei Fertigkeit s (Regel aus Classic): orange sicher,
-- ab gelb faellt sie bis grau auf 0.
function PT.Chance(r, s)
    if not (r.learn and r.grey) or s < r.learn or s >= r.grey then return 0 end
    local yellow = r.yellow or r.learn
    if s < yellow then return 1 end
    local span = r.grey - yellow
    if span <= 0 then return 0 end
    return (r.grey - s) / span
end

-- Rezepte, mit denen geplant wird: gelernte und solche vom Lehrer.
function PT.Usable(key)
    local m = PRO.Memory()
    local out = {}
    for _, r in ipairs(PRO.Recipes(key)) do
        if r.learn and r.grey and #r.reagents > 0 then
            local learned = PRO.Learned(r, m)
            -- 6.133.0.0: auch Lehrer- und Haendlerrezepte, die du noch
            -- lernen musst - der Weg sagt dann "lernen"/"kaufen".
            if learned then r._how = "known"
            elseif r.trainer then r._how = "trainer"
            elseif #PRO.Vendors(r) > 0 then r._how = "vendor"
            else r._how = nil end
            if r._how then out[#out + 1] = r end
        end
    end
    return out
end

-- Farbe eines Rezepts bei Fertigkeit s, wie im Berufsfenster.
function PT.Color(r, s)
    if not (r.learn and r.grey) or s < r.learn or s >= r.grey then return "grey" end
    if s < (r.yellow or r.learn) then return "orange" end
    if s < (r.green or r.grey) then return "yellow" end
    return "green"
end

-- Weg von rank bis target. 6.131.0.0 (Beta-Test: "wenn nur noch ein Rezept
-- gruen ist, ist kein Punkt garantiert, grau gibt gar keinen"): erst
-- orange und gelb, darunter das mit den geringsten Kosten je erwartetem
-- Punkt. Gruen nur, wenn es kein oranges oder gelbes gibt - als Wagnis
-- markiert. Grau nie. Abschnitte wechseln auch mit der Farbe.
PT.RANK_STEP = 75
PT.STICKY = 0.7
PT.RANK_NAMES = { [75] = "Geselle", [150] = "Experte", [225] = "Fachmann" }
-- 1.9.0.0: so sicher soll die Anzahl je Schritt reichen. Mit dem Durchschnitt
-- reichte die Einkaufsliste bei gelben und gruenen Schritten in etwa jedem
-- zweiten Fall nicht - Pech ist beim Skillen die Regel, nicht die Ausnahme.
PT.CONFIDENCE = 0.9

-- Wie viele Herstellungen reichen mit PT.CONFIDENCE fuer alle Punkte eines
-- Schritts, wenn der i-te Punkt mit chances[i] kommt (je Versuch, unabhaengig).
-- Gerechnet ueber die Verteilung der erreichten Punkte nach n Versuchen.
function PT.Covered(chances, conf)
    conf = conf or PT.CONFIDENCE
    local need = #chances
    if need == 0 then return 0 end
    local all = true
    for i = 1, need do if chances[i] < 1 then all = false break end end
    if all then return need end
    local odds, nxt = { [0] = 1 }, {}
    local n = 0
    while (odds[need] or 0) < conf and n < 5000 do
        n = n + 1
        for k in pairs(nxt) do nxt[k] = nil end
        nxt[need] = odds[need] or 0
        for k = 0, need - 1 do
            local p = odds[k]
            if p and p > 0 then
                local c = chances[k + 1]
                nxt[k] = (nxt[k] or 0) + p * (1 - c)
                nxt[k + 1] = (nxt[k + 1] or 0) + p * c
            end
        end
        odds, nxt = nxt, odds
    end
    return n
end

-- Die Raenge eines Berufs ueber Lehrling (data/professions_su.lua, Art
-- `classic`): Obergrenze -> { how = trainer|book|quest, req, level, book, quest }.
function PT.Ranks(key)
    local P = WeintCodex.ProfessionData
    local line = PRO.Line and PRO.Line(key)
    local rows = line and P and P.RANKS and P.RANKS[line]
    if not rows then return nil end
    local out = {}
    local horde = _G.UnitFactionGroup and Plain(_G.UnitFactionGroup("player")) == "Horde"
    for _, r in ipairs(rows) do
        local q = horde and r[7] or r[6]
        out[r[1]] = { cap = r[1], how = r[2], req = r[3], level = r[4],
            book = r[5] ~= 0 and r[5] or nil, quest = q ~= 0 and q or nil }
    end
    return out
end

-- 1.0.7.38 (Wunsch: "Berufe skillen - welchen Weg man nehmen soll, so gut
-- beschrieben wie in OneForAll"; nach dem VERHALTEN von OneForAll, eigener
-- Code - es steht unter GPL-3):
--   * Preis je Material: der guenstigere von Haendler und Auktionshaus
--     (bis hierher nur Auktion - Garn, Phiolen, Farben waren "unbekannt"),
--     oder selbst herstellen, wenn das billiger ist (Zwischenprodukte).
--   * Was du hast (Taschen, Bank, Twinks), zaehlt als schon bezahlt - in
--     zwei Durchgaengen: erst rechnen, dann den eigenen Anteil abziehen.
--   * Der ganze Weg auf einmal: fuer jede Fertigkeit das guenstigste Stueck
--     (dynamische Programmierung ueber die Punkte), einmalige Kosten (Rezept
--     beim Haendler, Gebuehr beim Lehrer) eingerechnet - statt Punkt fuer
--     Punkt das gerade Billigste.
--   * Derselbe Weg bleibt, bis du "Neu berechnen" klickst (PT.planCache).
PT.UNKNOWN_PRICE = 5000     -- Kupfer je Stueck, wenn kein Preis bekannt: teuer, aber moeglich
PT.planCache = {}

local function OneTime(r)
    if r._how == "known" then return 0 end
    local nf = PRO.NFSources and PRO.NFSources(r.spell)
    if r._how == "trainer" then return (nf and nf.cost) or 0 end
    if r._how == "vendor" then
        local best
        for _, v in ipairs(PRO.Vendors(r)) do
            local p = v.price
            if type(p) == "number" and (not best or p < best) then best = p end
        end
        return best or PT.UNKNOWN_PRICE * 4
    end
    return 0
end

-- Preis je Stueck eines Materials fuer den Weg: kaufen oder herstellen
-- (eine Stufe tief, nur mit Rezepten, die du kannst), abzueglich des Anteils,
-- den du schon hast (cover 0..1). Zweiter Wert: woher.
function PT.UnitCost(id, usable, cover, depth)
    local own = cover and cover[id] or 0
    local buy, src = PT.BuyPrice(id)
    local best, how = buy, src
    if (depth or 0) < 1 then
        for _, r in ipairs(usable) do
            if r.item == id and r._how == "known" then
                local made = PT.Made(r) or 1
                local sum, ok = 0, true
                for _, e in ipairs(r.reagents) do
                    local c = PT.UnitCost(e[1], usable, cover, (depth or 0) + 1)
                    if not c then ok = false break end
                    sum = sum + c * e[2]
                end
                if ok and (not best or sum / made < best) then best, how = sum / made, "herstellen" end
            end
        end
    end
    if not best then return nil, nil end
    return best * (1 - math.min(1, own)), how
end

local function CraftUnit(r, usable, cover)
    local sum, guess = 0, false
    for _, e in ipairs(r.reagents) do
        local c = PT.UnitCost(e[1], usable, cover)
        if not c then c, guess = PT.UNKNOWN_PRICE, true end
        sum = sum + c * e[2]
    end
    return sum, guess
end

-- Der guenstigste Weg rank -> target als Abschnitte { r, from, to }.
function PT.Route(usable, rank, target, cover)
    local n = target - rank
    if n <= 0 then return {} end
    local unit, once = {}, {}
    for i, r in ipairs(usable) do unit[i] = CraftUnit(r, usable, cover) once[i] = OneTime(r) end
    -- best[k] = guenstigste Kosten, um rank+k zu erreichen
    local best, back = { [0] = 0 }, {}
    for k = 0, n - 1 do
        if PT._tick then PT._tick(k, n) end
        local base = best[k]
        if base then
            local s = rank + k
            for i, r in ipairs(usable) do
                local acc = base + once[i]
                local e = s
                while e < target do
                    local ch = PT.Chance(r, e)
                    if ch <= 0 then break end
                    acc = acc + unit[i] / ch
                    e = e + 1
                    local kk = e - rank
                    if not best[kk] or acc < best[kk] - 1e-6 then best[kk], back[kk] = acc, { i, k } end
                end
            end
        end
    end
    -- So weit es geht (ab dort ist alles grau).
    local reach = n
    while reach > 0 and not best[reach] do reach = reach - 1 end
    local segs = {}
    local k = reach
    while k > 0 do
        local b = back[k]
        local r = usable[b[1]]
        local prev = segs[1]
        if prev and prev.r == r then prev.from = rank + b[2]
        else table.insert(segs, 1, { r = r, from = rank + b[2], to = rank + k }) end
        k = b[2]
    end
    return segs, rank + reach
end

function PT.Plan(key, rank, target, cap, fresh)
    local usable = PT.Usable(key)
    -- Durchgang 1 ohne eigenes Material, Durchgang 2 mit dem Anteil, den
    -- du vom Bedarf des ersten schon hast.
    local cacheKey = key .. ":" .. target
    local cached = not fresh and PT.planCache[cacheKey]
    local segs, reach
    if cached and cached.from <= rank then
        local ok = true
        for _, sg in ipairs(cached.segs) do
            local still = false
            for _, r in ipairs(usable) do if r == sg.r then still = true break end end
            if not still then ok = false break end
        end
        if ok then
            segs = {}
            for _, sg in ipairs(cached.segs) do
                if sg.to > rank then segs[#segs + 1] = { r = sg.r, from = math.max(sg.from, rank), to = sg.to } end
            end
            reach = cached.reach
        end
    end
    if not segs then
        PT._pass = 1
        local first = PT.Route(usable, rank, target, nil)
        local need = {}
        for _, sg in ipairs(first) do
            local crafts = 0
            for x = sg.from, sg.to - 1 do crafts = crafts + 1 / math.max(0.01, PT.Chance(sg.r, x)) end
            for _, e in ipairs(sg.r.reagents) do need[e[1]] = (need[e[1]] or 0) + e[2] * crafts end
        end
        local cover = {}
        for id, nd in pairs(need) do
            local mine, others = PT.Have(id)
            local have = (mine or 0) + (others or 0)
            if nd > 0 and have > 0 then cover[id] = math.min(1, have / nd) end
        end
        PT._pass = 2
        segs, reach = PT.Route(usable, rank, target, cover)
        PT._pass = nil
        PT.planCache[cacheKey] = { from = rank, segs = segs, reach = reach }
    end

    local steps, shop = {}, {}
    local announced = {}
    local ranks = PT.Ranks(key)
    local stop, gap
    local RANKC = { orange = 1, yellow = 2, green = 3 }
    local cur
    for _, sg in ipairs(segs) do
        local r = sg.r
        for s = sg.from, sg.to - 1 do
            if cap and s >= cap and cap < target then
                local nextRank = ranks and ranks[cap + PT.RANK_STEP]
                if ranks and not nextRank then stop = s break end
                steps[#steps + 1] = { kind = "rank", at = s, cap = cap, name = PT.RANK_NAMES[cap], rank = nextRank }
                cap = cap + PT.RANK_STEP
                cur = nil
            end
            if r._how ~= "known" and not announced[r] then
                announced[r] = true
                steps[#steps + 1] = { kind = r._how == "vendor" and "buy" or "learn", at = s, recipe = r, fee = OneTime(r) }
                cur = nil
            end
            local col, ch = PT.Color(r, s), PT.Chance(r, s)
            if cur and cur.recipe == r then
                cur.to, cur.crafts = s + 1, cur.crafts + 1 / ch
                cur.chances[#cur.chances + 1] = ch
                cur.minChance = math.min(cur.minChance, ch)
                if (RANKC[col] or 0) > (RANKC[cur.color] or 0) then cur.color = col end
                if col == "green" then cur.risky = true end
            else
                cur = { kind = "craft", from = s, to = s + 1, recipe = r, crafts = 1 / ch, color = col,
                        minChance = ch, risky = col == "green", chances = { ch } }
                steps[#steps + 1] = cur
            end
        end
        if stop then break end
    end
    if not stop and reach and reach < target then gap = reach end
    local total, unknown = 0, 0
    for _, st in ipairs(steps) do
        if st.kind == "craft" then
            st.mean = math.ceil(st.crafts - 0.001)
            st.crafts = math.max(st.mean, PT.Covered(st.chances))
            for _, e in ipairs(st.recipe.reagents) do shop[e[1]] = (shop[e[1]] or 0) + e[2] * st.crafts end
        elseif (st.kind == "learn" or st.kind == "buy") and st.fee and st.fee < PT.UNKNOWN_PRICE * 4 then
            total = total + st.fee
        end
    end
    local list = {}
    for id, n in pairs(shop) do
        local mine, others = PT.Have(id)
        local have = (mine or 0) + (others or 0)
        local missing = math.max(0, n - have)
        local p, from = PT.BuyPrice(id)
        if missing > 0 then
            if p then total = total + p * missing else unknown = unknown + 1 end
        end
        list[#list + 1] = { id = id, count = n, price = p, from = from, have = have, missing = missing }
    end
    table.sort(list, function(a, b)
        if (a.missing > 0) ~= (b.missing > 0) then return a.missing > 0 end
        return a.count > b.count
    end)
    return { key = key, steps = steps, shop = list, total = total, unknown = unknown, gap = gap, stop = stop }
end

-- 1.0.13.0 (Wunsch: "wie im Crafter's Journal" - erst AH scannen, dann auf
-- Knopfdruck rechnen, mit Ladebalken): der Weg wird in einer Coroutine
-- gerechnet, je Bild hoechstens PT.JOB_BUDGET ms, der Balken zeigt den
-- Fortschritt beider Durchgaenge. Fertig steht er in PT.planCache - danach
-- ist PT.Plan billig und rechnet nicht neu.
PT.JOB_BUDGET = 8
PT.job = nil              -- { key, co, progress, cacheKey, err }

local function Clock()
    local f = _G.debugprofilestop
    return type(f) == "function" and f() or ((_G.GetTime and _G.GetTime() or 0) * 1000)
end

function PT.JobRunning(cacheKey)
    local j = PT.job
    return j and j.cacheKey == cacheKey and not j.done and j or nil
end

-- Startet die Rechnung; onDone() nach dem Ende (auch nach Fehler).
function PT.StartPlan(key, rank, target, cap, onDone)
    local cacheKey = key .. ":" .. target
    PT.planCache[cacheKey] = nil
    local job = { key = key, cacheKey = cacheKey, progress = 0, onDone = onDone }
    job.co = coroutine.create(function()
        PT.Plan(key, rank, target, cap, true)
    end)
    PT.job = job
    local frame = PT.jobFrame
    if not frame and _G.CreateFrame then
        frame = CreateFrame("Frame")
        PT.jobFrame = frame
        frame:SetScript("OnUpdate", function() PT.StepJob() end)
    end
    if frame then frame:Show() else PT.StepJob(true) end
    return job
end

-- Ein Bild weiterrechnen; all = bis zum Ende (Tests, ohne Rahmen).
function PT.StepJob(all)
    local j = PT.job
    if not j or j.done then
        if PT.jobFrame then PT.jobFrame:Hide() end
        return
    end
    local stop = Clock() + PT.JOB_BUDGET
    PT._tick = function(k, n)
        j.progress = (((PT._pass or 1) - 1) + k / math.max(1, n)) / 2
        if not all and Clock() > stop then coroutine.yield() end
    end
    local ok, err = coroutine.resume(j.co)
    PT._tick = nil
    if not ok then j.err = tostring(err) end
    if not ok or coroutine.status(j.co) == "dead" then
        j.done, j.progress, PT._pass = true, 1, nil
        if PT.jobFrame then PT.jobFrame:Hide() end
        if j.onDone then j.onDone(j) end
    elseif PT.OnJobProgress then
        PT.OnJobProgress(j)
    end
end

-- Herstellzeit (1.0.13.0, Wunsch: "wie viel Zeit fuer das komplette
-- Crafting"): Zauberzeit je Rezept vom Client. Antwortet er nicht, gilt
-- PT.CAST_GUESS - und der Plan sagt, wie viele Rezepte geschaetzt sind.
-- Sofortige Rezepte zaehlen mit der globalen Abklingzeit (1,5 s).
PT.CAST_GUESS = 3
PT.CAST_MIN = 1.5
function PT.CastSeconds(spell)
    local cs = _G.C_Spell
    local ms
    if cs and cs.GetSpellInfo then
        local ok, info = pcall(cs.GetSpellInfo, spell)
        info = ok and Plain(info) or nil
        if type(info) == "table" then ms = Plain(info.castTime) end
    elseif _G.GetSpellInfo then
        local ok, _, _, _, ct = pcall(_G.GetSpellInfo, spell)
        ms = ok and Plain(ct) or nil
    end
    if type(ms) ~= "number" then return nil end
    return math.max(PT.CAST_MIN, ms / 1000)
end

-- Sekunden fuer alle Herstell-Schritte eines Plans, Anzahl geschaetzter Rezepte.
function PT.PlanTime(plan)
    local sec, guessed, seen = 0, 0, {}
    for _, st in ipairs(plan.steps) do
        if st.kind == "craft" then
            local c = PT.CastSeconds(st.recipe.spell)
            if not c then
                c = PT.CAST_GUESS
                if not seen[st.recipe] then seen[st.recipe] = true guessed = guessed + 1 end
            end
            sec = sec + c * st.crafts
        end
    end
    return sec, guessed
end

function PT.DurationText(sec)
    sec = math.floor(sec + 0.5)
    if sec < 60 then return sec .. " s" end
    local m = math.floor(sec / 60 + 0.5)
    if m < 60 then return m .. " Min." end
    local h = math.floor(m / 60)
    m = m - h * 60
    return h .. " Std." .. (m > 0 and (" " .. m .. " Min.") or "")
end

-- Wie alt sind die Preise des Auktionshauses? Satz fuer den Planer.
function PT.PriceAge()
    local AP = WeintCodex.UIAuctionPrices
    local store = AP and AP.Store and AP.Store()
    if not store then return nil, "Das Auktionshaus wurde auf diesem Realm noch nie gelesen." end
    local now = Now()
    local at = store.full
    local sh = type(store.shared) == "table" and store.shared.at
    if sh and (not at or sh > at) then at = sh end
    if not at then return nil, "Noch kein vollständiger Scan des Auktionshauses." end
    local hours = math.max(0, (now - at) / 3600)
    local txt = hours < 1 and "vor weniger als einer Stunde"
        or hours < 48 and ("vor " .. math.floor(hours) .. " Std.")
        or ("vor " .. math.floor(hours / 24) .. " Tagen")
    return hours, "Letzter vollständiger Scan " .. txt .. "."
end

-- Ziel und Obergrenze fuer "den Beruf maxen": bis zum hoechsten Grau
-- der Rezepte (hoechstens 300), Raenge alle 75 Punkte beim Lehrer.
function PT.Goal(key, s)
    local top = 0
    for _, r in ipairs(PRO.Recipes(key)) do if r.grey and r.grey > top then top = r.grey end end
    local target = math.min(300, math.max(top, s.rank))
    local cap = s.max
    if not cap or cap <= s.rank then cap = nil end
    if cap and cap % PT.RANK_STEP ~= 0 then cap = nil end
    -- 1.9.0.0: nicht ueber den letzten Rang hinaus, den es zu lernen gibt.
    local ranks = cap and PT.Ranks(key)
    if ranks then
        local ceiling = cap
        while ranks[ceiling + PT.RANK_STEP] do ceiling = ceiling + PT.RANK_STEP end
        target = math.max(s.rank, math.min(target, ceiling))
    end
    return target, cap
end

-- Ein Rang als Zeile: Lehrer, Buch beim Haendler oder Quest (1.9.0.0).
local function QuestTitle(id)
    local q = _G.C_QuestLog and _G.C_QuestLog.GetTitleForQuestID
    local t = q and Plain(q(id))
    return (type(t) == "string" and t ~= "") and t or nil
end
-- 1.0.5.50: bei wem das Rangbuch liegt (data/recipe_sources.lua).
function PT.BookWhere(item)
    local vs = PRO.Vendors and PRO.Vendors({ recipeItem = item }) or {}
    local QM = WeintCodex.QuestMap
    local names = {}
    for _, v in ipairs(vs) do
        local zone = v[2] and QM and QM.MapName(v[2])
        names[#names + 1] = v[1] .. (zone and (" (" .. zone .. ")") or "")
    end
    return #names > 0 and ("bei " .. table.concat(names, " oder ")) or "beim Händler"
end
function PT.RankLine(st)
    local r, name = st.rank, st.name or ""
    local need = ""
    if r then
        if r.req > 0 then need = "ab Fertigkeit " .. r.req end
        if (r.level or 0) > 0 then need = need .. (need ~= "" and ", " or "ab ") .. "Stufe " .. r.level end
    end
    local from = "\nAus Classic."
    local hint = "Deine Obergrenze ist " .. st.cap .. "."
    if r and r.how == "book" and r.book then
        return { left = "→ Händler: Buch für Rang " .. name .. " kaufen", right = "bei " .. st.at, tone = "goldBright", item = r.book,
            hint = hint .. " Den Rang lehrt ein Buch: " .. PRO.ItemName(r.book) .. " – "
                .. PT.BookWhere(r.book) .. " kaufen und benutzen"
                .. (need ~= "" and (" (" .. need .. ")") or "") .. "." .. from }
    elseif r and r.how == "quest" then
        local title = r.quest and QuestTitle(r.quest)
        return { left = "→ Quest: Rang " .. name .. (title and (" („" .. title .. "“)") or ""), right = "bei " .. st.at, tone = "accent",
            hint = hint .. " Den Rang gibt es über eine Quest" .. (r.quest and (" (Nummer " .. r.quest .. ")") or "")
                .. (need ~= "" and (", " .. need) or "") .. ", nicht beim Lehrer." .. from }
    end
    return { left = "→ Lehrer: Rang " .. name .. " lernen", right = "bei " .. st.at, tone = "accent",
        hint = hint .. " Beim Berufslehrer den nächsten Rang lernen" .. (need ~= "" and (" – " .. need) or "")
            .. "." .. (r and from or "") }
end

-- Der Weg als Zeilen fuer beide Ansichten: { left, right, tone, recipe, hint, crafts }.
local LTONE = { orange = "skillOrange", yellow = "skillYellow", green = "skillGreen" }
-- 1.0.13.2 (Wunsch: "einsehen koennen inkl. Questpfeil, wo der Lehrer fuer
-- das Rezept steht"): der naechste Lehrer deiner Fraktion, der den Rang des
-- Rezepts lehrt (Lehrling bis 74, Geselle bis 149, ...). Ohne Rang im
-- Bestand zaehlt der Lehrer als moeglich, nachrangig. Lage aus dem Bestand.
function PT.TrainerFor(key, r)
    if not (key and r and PRO.Trainers) then return nil end
    local need = math.min(4, math.floor((r.learn or 1) / PT.RANK_STEP) + 1)
    local fac = _G.UnitFactionGroup and Plain(_G.UnitFactionGroup("player"))
    if fac ~= "Alliance" and fac ~= "Horde" then fac = nil end
    local maybe
    for _, t in ipairs(PRO.Trainers(key, fac) or {}) do
        if t.map and t.x and t.y then
            if t.rank and t.rank >= need then return t end
            if not t.rank and not maybe then maybe = t end
        end
    end
    return maybe
end

function PT.PlaceText(map, x, y)
    local cm = _G.C_Map
    local name
    if cm and cm.GetMapInfo then
        local ok, info = pcall(cm.GetMapInfo, map)
        name = ok and type(info) == "table" and Plain(info.name) or nil
    end
    return (type(name) == "string" and name or ("Karte " .. map)) .. string.format(" (%.1f, %.1f)", x, y)
end

function PT.GuideTo(map, x, y, title)
    local QA = WeintCodex.UIQuestArrow
    if not (map and QA and QA.SetCustom) then return false end
    QA.SetCustom({ map = map, x = x / 100, y = y / 100, title = title })
    print(WeintCodex.AC .. "[WeintCodex]|r Pfeil: " .. title)
    return true
end

function PT.PlanLines(plan)
    local out = {}
    for _, st in ipairs(plan.steps) do
        if st.kind == "rank" then
            local l = PT.RankLine(st)
            if l.left:find("Lehrer", 1, true) then
                local t = PT.TrainerFor(plan.key, { learn = st.cap })
                if t then
                    l.right = t.name .. " · " .. l.right
                    l.hint = l.hint .. "\nBei " .. t.name .. ", " .. PT.PlaceText(t.map, t.x, t.y) .. ".\nKlick: Questpfeil zum Lehrer."
                    l.go = function() PT.GuideTo(t.map, t.x, t.y, "Lehrer " .. t.name .. ": Rang " .. (st.name or "")) end
                end
            end
            out[#out + 1] = l
        elseif st.kind == "learn" then
            local t = PT.TrainerFor(plan.key, st.recipe)
            local place = t and PT.PlaceText(t.map, t.x, t.y)
            out[#out + 1] = { left = "→ Lehrer: " .. PRO.RecipeName(st.recipe) .. " lernen", right = (t and (t.name .. " · ") or "") .. "bei " .. st.at,
                tone = "accent", recipe = st.recipe, hint = (t and ("Bei " .. t.name .. ", " .. place .. (t.rank and "" or " (Rang dort unbekannt)") .. ".\nKlick: Questpfeil zum Lehrer.")
                        or "Beim Berufslehrer lernen – welcher es lehrt, kennt der Bestand nicht.")
                    .. ((st.fee and st.fee > 0) and ("\nGebühr: " .. PT.MoneyText(st.fee)) or ""),
                go = t and function() PT.GuideTo(t.map, t.x, t.y, "Lehrer " .. t.name .. ": " .. PRO.RecipeName(st.recipe)) end or nil }
        elseif st.kind == "buy" then
            local v = PRO.Vendors(st.recipe)[1]
            out[#out + 1] = { left = "→ Händler: Rezept " .. PRO.RecipeName(st.recipe) .. " kaufen", right = "bei " .. st.at,
                tone = "goldBright", recipe = st.recipe, hint = (v and ("Bei " .. v[1] .. (v[2] and v[3] and (", " .. PT.PlaceText(v[2], v[3], v[4]) .. ".\nKlick: Questpfeil zum Händler.") or ".")) or "Händler unbekannt.")
                    .. ((st.fee and st.fee < PT.UNKNOWN_PRICE * 4) and ("\nPreis: " .. PT.MoneyText(st.fee)) or ""),
                go = (v and v[2] and v[3] and v[4]) and function() PT.GuideTo(v[2], v[3], v[4], "Rezept bei " .. v[1]) end or nil }
        else
            local pct = math.floor(st.minChance * 100 + 0.5)
            local sure = st.mean == st.crafts
            out[#out + 1] = {
                left = (sure and "" or "bis zu ") .. st.crafts .. "× " .. PRO.RecipeName(st.recipe) .. (st.risky and " (Glückssache)" or ""),
                right = st.from .. "–" .. st.to, tone = LTONE[st.color], recipe = st.recipe, crafts = st.crafts, step = st,
                hint = (st.color == "orange" and "Orange: jedes Herstellen bringt einen Punkt."
                    or st.color == "yellow" and ("Gelb: meist ein Punkt, zuletzt etwa " .. pct .. " %.")
                    or ("Grün: nur etwa " .. pct .. " % – kein Punkt garantiert."))
                    .. (sure and "" or ("\n" .. st.crafts .. "× reichen in 9 von 10 Fällen, im Schnitt sind es " .. st.mean .. "×.")),
            }
        end
    end
    return out
end

--------------------------------------------------
-- Merkliste
--------------------------------------------------

function PT.Watch()
    local sd = SD()
    if not sd then return nil end
    sd.profWatch = sd.profWatch or {}
    return sd.profWatch
end

function PT.AddWatch(spell, n)
    local w = PT.Watch()
    if not w then return end
    local v = (w[spell] or 0) + (n or 1)
    w[spell] = v > 0 and v or nil
end

-- 6.134.0.0: auch einzelne Gegenstaende (aus der Einkaufsliste).
function PT.WatchItems()
    local sd = SD()
    if not sd then return nil end
    sd.profWatchItems = sd.profWatchItems or {}
    return sd.profWatchItems
end

function PT.AddWatchItem(id, n)
    local w = PT.WatchItems()
    if not w then return end
    local v = (w[id] or 0) + (n or 1)
    w[id] = v > 0 and v or nil
end

-- Wie viele ein Charakter hat: eigener Client (Taschen + Bank), dazu die
-- anderen Charaktere aus dem Bestand (wenn an).
function PT.Have(id)
    local mine = 0
    local gic = (_G.C_Item and _G.C_Item.GetItemCount) or _G.GetItemCount
    if gic then
        local ok, n = pcall(gic, id, true)
        n = ok and Plain(n) or nil
        if type(n) == "number" then mine = n end
    end
    local others = 0
    local IV = WeintCodex.UIInventory
    if IV and IV.Holders then
        local ok, hs = pcall(IV.Holders, id)
        for _, h in ipairs(ok and hs or {}) do
            if not h.me and type(h.total) == "number" then others = others + h.total end
        end
    end
    return mine, others
end

-- Alles, was fuer die Merkliste gebraucht wird: { id, need, mine, others, missing, price }.
function PT.Needs()
    local need = {}
    for spell, n in pairs(PT.Watch() or {}) do
        local r = PT.RecipeBySpell(spell)
        if r then
            for _, e in ipairs(r.reagents) do need[e[1]] = (need[e[1]] or 0) + e[2] * n end
        end
    end
    for id, n in pairs(PT.WatchItems() or {}) do need[id] = (need[id] or 0) + n end
    local out = {}
    for id, n in pairs(need) do
        local mine, others = PT.Have(id)
        out[#out + 1] = { id = id, need = n, mine = mine, others = others,
            missing = math.max(0, n - mine), price = PT.Price(id) }
    end
    table.sort(out, function(a, b)
        if (a.missing > 0) ~= (b.missing > 0) then return a.missing > 0 end
        return a.id < b.id
    end)
    return out
end

--------------------------------------------------
-- Abklingzeiten
--------------------------------------------------

PT.CD_MIN = 600   -- alles darunter ist die globale oder eine kurze Abklingzeit

function PT.CDStore()
    local sd = SD()
    if not sd then return nil end
    sd.profCD = sd.profCD or {}
    local s = sd.profCD
    s.spells, s.chars = s.spells or {}, s.chars or {}
    return s
end

-- Abklingzeit eines Zaubers laut Client: Restsekunden oder nil.
function PT.SpellRemaining(spell)
    local start, dur
    local cs = _G.C_Spell
    if cs and cs.GetSpellCooldown then
        local ok, info = pcall(cs.GetSpellCooldown, spell)
        if ok and type(info) == "table" then start, dur = Plain(info.startTime), Plain(info.duration) end
    elseif _G.GetSpellCooldown then
        local ok, a, b = pcall(_G.GetSpellCooldown, spell)
        if ok then start, dur = Plain(a), Plain(b) end
    end
    if type(start) ~= "number" or type(dur) ~= "number" or not _G.GetTime then return nil end
    if dur < PT.CD_MIN or start <= 0 then return 0 end
    return math.max(0, start + dur - _G.GetTime())
end

-- Alle gelernten Rezepte pruefen, die schon einmal eine Abklingzeit hatten
-- (oder - beim Herstellen - das eine).
function PT.CheckCooldowns(onlySpell)
    local s = PT.CDStore()
    local m = PRO.Memory()
    local me = Me()
    if not (s and m and me) then return end
    s.chars[me] = s.chars[me] or {}
    local mine = s.chars[me]
    local function check(spell)
        local rem = PT.SpellRemaining(spell)
        if rem == nil then return end
        if rem > 0 then
            s.spells[spell] = true
            mine[spell] = Now() + math.floor(rem)
        elseif s.spells[spell] then
            mine[spell] = Now()
        end
    end
    if onlySpell then check(onlySpell) return end
    for spell in pairs(s.spells) do
        if m.known[spell] then check(spell) end
    end
end

function PT.Remaining(at)
    local left = (at or 0) - Now()
    if left <= 0 then return nil end
    local d, h, mi = math.floor(left / 86400), math.floor(left % 86400 / 3600), math.floor(left % 3600 / 60)
    if d > 0 then return d .. " T " .. h .. " Std" end
    if h > 0 then return h .. " Std " .. mi .. " Min" end
    return math.max(1, mi) .. " Min"
end

--------------------------------------------------
-- Seite
--------------------------------------------------

local page
local ROW_H, HEAD_H = 24, 30
local rowPool, headPool, notePool = {}, {}, {}
local used = { row = 0, head = 0, note = 0 }

local function ResetPools()
    for _, pool in ipairs({ rowPool, headPool, notePool }) do
        for _, f in ipairs(pool) do f:Hide() end
    end
    if PT.bar then PT.bar:Hide() end
    used.row, used.head, used.note = 0, 0, 0
end

local function Tip(row)
    local gt = _G.GameTooltip
    if not gt then return end
    if row.item then
        gt:SetOwner(row, "ANCHOR_RIGHT")
        if gt.SetItemByID then pcall(gt.SetItemByID, gt, row.item) end
        gt:Show()
    elseif row.recipe then
        gt:SetOwner(row, "ANCHOR_RIGHT")
        if gt.SetSpellByID then pcall(gt.SetSpellByID, gt, row.recipe.spell) end
        if row.hint then gt:AddLine(row.hint, C.accent[1], C.accent[2], C.accent[3], true) end
        gt:Show()
    end
end

local editRows = setmetatable({}, { __mode = "k" })
local function Row(body, y, w, left, right, opts)
    opts = opts or {}
    used.row = used.row + 1
    local row = rowPool[used.row]
    if not row then
        row = CreateFrame("Button", nil, body)
        row:SetHeight(ROW_H)
        local hl = row:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints(row)
        hl:SetColorTexture(C.textBright[1], C.textBright[2], C.textBright[3], 0.05)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(18, 18)
        row.icon:SetPoint("LEFT", row, "LEFT", 2, 0)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        row.right = WeintCodex.Label(row, "", { size = 11, justify = "RIGHT", font = WeintCodex.Fonts.mono })
        row.right:SetPoint("RIGHT", row, "RIGHT", -4, 0)
        row.left = WeintCodex.Label(row, "", { size = 12, font = WeintCodex.Fonts.sansMedium })
        row.left:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
        row.left:SetPoint("RIGHT", row.right, "LEFT", -8, 0)
        row.left:SetWordWrap(false)
        row:SetScript("OnEnter", Tip)
        row:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
        row:SetScript("OnClick", function(self, button) if self.onClick then self.onClick(button) end end)
        if row.RegisterForClicks then row:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
        rowPool[used.row] = row
    end
    row:SetParent(body)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", body, "TOPLEFT", opts.indent or 0, y)
    row:SetWidth(w - (opts.indent or 0))
    row.item, row.recipe, row.hint, row.onClick = opts.item, opts.recipe, opts.hint, opts.onClick
    local tex
    local ci = _G.C_Item
    if opts.item and ci and ci.GetItemIconByID then
        local ok, t = pcall(ci.GetItemIconByID, opts.item)
        tex = ok and Plain(t) or nil
    elseif opts.recipe then
        local r = opts.recipe
        if r.item and ci and ci.GetItemIconByID then
            local ok, t = pcall(ci.GetItemIconByID, r.item)
            tex = ok and Plain(t) or nil
        end
        -- Verzauberungen stellen keinen Gegenstand her: Symbol des Zaubers.
        local cs = _G.C_Spell
        if not tex and cs and cs.GetSpellTexture then
            local ok, t = pcall(cs.GetSpellTexture, r.spell)
            tex = ok and Plain(t) or nil
        end
    end
    if tex then row.icon:SetTexture(tex) row.icon:Show()
    elseif opts.item or opts.recipe then row.icon:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1) row.icon:Show()
    else row.icon:Hide() end
    if row.icon:IsShown() then
        row.left:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
    else
        row.left:SetPoint("LEFT", row, "LEFT", 4, 0)
    end
    row.left:SetText(left)
    local c = opts.rgb or C[opts.tone or "textNormal"] or C.textNormal
    row.left:SetTextColor(c[1], c[2], c[3])
    -- 6.140.0.0 (Beta-Test: "60x vorgeschlagen - 60 mal klicken zum
    -- Loeschen"): Menge direkt eintippen, × loescht.
    if opts.edit then
        if not editRows[row] then
            editRows[row] = true
            row.wcDel = CreateFrame("Button", nil, row)
            row.wcDel:SetSize(18, 18)
            row.wcDel:SetPoint("RIGHT", row, "RIGHT", -2, 0)
            row.wcDel.t = WeintCodex.Label(row.wcDel, "×", { size = 14, color = "dangerBright", justify = "CENTER" })
            row.wcDel.t:SetPoint("CENTER", row.wcDel, "CENTER", 0, 1)
            row.wcDel:SetScript("OnClick", function(self) local r = self:GetParent() if r.edit then r.edit(0) end end)
            row.wcDel:SetScript("OnEnter", function(self)
                local gt = _G.GameTooltip
                if gt then gt:SetOwner(self, "ANCHOR_RIGHT") gt:SetText("Von der Merkliste nehmen") gt:Show() end
            end)
            row.wcDel:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
            local eb = CreateFrame("EditBox", nil, row)
            eb:SetSize(44, 18)
            eb:SetPoint("RIGHT", row.wcDel, "LEFT", -6, 0)
            eb:SetAutoFocus(false)
            if eb.SetNumeric then eb:SetNumeric(true) end
            if eb.SetMaxLetters then eb:SetMaxLetters(4) end
            eb:SetFont(WeintCodex.Fonts.mono, 11, "")
            eb:SetJustifyH("CENTER")
            eb:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
            local bg = eb:CreateTexture(nil, "BACKGROUND")
            bg:SetAllPoints(eb)
            bg:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1)
            local function commit(self)
                local r = self:GetParent()
                local n = tonumber(self:GetText())
                self:ClearFocus()
                if r.edit and n then r.edit(n) end
            end
            eb:SetScript("OnEnterPressed", commit)
            eb:SetScript("OnEditFocusLost", function(self)
                local r = self:GetParent()
                if r.editValue and tonumber(self:GetText()) ~= r.editValue then commit(self) end
            end)
            eb:SetScript("OnEscapePressed", function(self)
                local r = self:GetParent()
                self:SetText(tostring(r.editValue or ""))
                self:ClearFocus()
            end)
            row.wcBox = eb
        end
        row.edit, row.editValue = opts.edit, opts.editValue
        row.wcBox:SetText(tostring(opts.editValue or ""))
        row.wcBox:Show()
        row.wcDel:Show()
        row.right:ClearAllPoints()
        row.right:SetPoint("RIGHT", row.wcBox, "LEFT", -8, 0)
    else
        if editRows[row] then row.wcBox:Hide() row.wcDel:Hide() end
        row.edit, row.editValue = nil, nil
        row.right:ClearAllPoints()
        row.right:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    end
    row.right:SetText(right or "")
    local rc = C[opts.rightTone or "textMuted"] or C.textMuted
    row.right:SetTextColor(rc[1], rc[2], rc[3])
    row:Show()
    return y - ROW_H
end

local function Note(body, y, w, text)
    used.note = used.note + 1
    local fs = notePool[used.note]
    if not fs then
        fs = WeintCodex.Paragraph(body, "", { size = 11, color = "textDim" })
        notePool[used.note] = fs
    end
    fs:SetParent(body)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", body, "TOPLEFT", 0, y)
    fs:SetWidth(w)
    fs:SetText(text)
    local h = WeintCodex.EstimateLines(text, math.floor(w / (11 * 0.60))) * (11 + 3)
    fs:SetHeight(h)
    fs:Show()
    return y - h - 6
end

local function Head(body, y, w, label, right)
    used.head = used.head + 1
    local head = headPool[used.head]
    if not head then
        head = CreateFrame("Frame", nil, body)
        head:SetHeight(HEAD_H)
        head.eb = WeintCodex.Eyebrow(head, "", { size = 10 })
        head.eb:SetPoint("BOTTOMLEFT", head, "BOTTOMLEFT", 0, 8)
        head.right = WeintCodex.Label(head, "", { size = 11, color = "textDim", justify = "RIGHT" })
        head.right:SetPoint("BOTTOMRIGHT", head, "BOTTOMRIGHT", -4, 7)
        local line = head:CreateTexture(nil, "ARTWORK")
        line:SetHeight(1)
        line:SetPoint("BOTTOMLEFT", head, "BOTTOMLEFT", 0, 2)
        line:SetPoint("BOTTOMRIGHT", head, "BOTTOMRIGHT", 0, 2)
        line:SetColorTexture(C.border[1], C.border[2], C.border[3], 1)
        headPool[used.head] = head
    end
    head:SetParent(body)
    head:ClearAllPoints()
    head:SetPoint("TOPLEFT", body, "TOPLEFT", 0, y)
    head:SetWidth(w)
    head.eb:SetText(WeintCodex.Spaced and WeintCodex.Spaced(WeintCodex.Upper(label)) or label)
    head.right:SetText(right or "")
    head:Show()
    return y - HEAD_H - 4
end

local function Money(c)
    local AP = WeintCodex.UIAuctionPrices
    if AP and AP.Money then return AP.Money(c) end
    return type(c) == "number" and (math.floor(c / 10000) .. "g") or "—"
end
PT.MoneyText = function(c) return Money(c) end

local SUBS = {
    gilde     = "Wer in deiner Gilde und unter deinen Charakteren welches Rezept kann.",
    planer    = "Der günstigste Weg bis zur Obergrenze deiner Fertigkeit – mit Einkaufsliste.",
    merkliste = "Vorgemerkte Rezepte und was dir an Reagenzien noch fehlt.",
    cooldowns = "Welche Rezepte gerade abklingen – für alle deine Charaktere.",
    angeln    = "Was du wo geangelt hast – je Gebiet, mit Würfen und Fängen.",
    gewinn    = "Was Herstellen einbringt: Auktionspreis abzüglich Gebühr minus Reagenzien.",
    kisten    = "Kisten für die Händlergunst: die günstigste Füllung je Kiste und die Rezepte, die du dir mit Gunst kaufen kannst.",
}

local function BuildPage()
    if page then return page end
    local cp = WeintCodex.ContentPanel
    local f = CreateFrame("Frame", nil, cp)
    f:SetAllPoints(cp)
    local PAD_X, PAD_Y = WeintCodex.Metrics.PAD_X, WeintCodex.Metrics.PAD_Y
    f.Head = WeintCodex.PageHead(f, { eyebrow = "Fortschritt", title = "Berufe", sub = SUBS.gilde, height = 84 })
    PT.AttachBar(f, "gilde")
    local card = WeintCodex.CreateSurface(f, { tone = "plain", radius = 14, backdrop = "bgDark" })
    card:SetPoint("TOPLEFT", f.BarHolder, "BOTTOMLEFT", 0, 0)
    card:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -PAD_X, PAD_Y)
    f.Card = card
    f.Title = WeintCodex.Label(card, "", { size = 14, color = "textBright", font = WeintCodex.Fonts.sansSemi })
    f.Title:SetPoint("TOPLEFT", card, "TOPLEFT", 20, -16)
    f.Action = WeintCodex.CreateButton(card, { kind = "ghost", text = "", height = 24, size = 11, padding = 20, radius = 0,
        onClick = function() if f.Action.run then f.Action.run() end end })
    f.Action:SetPoint("TOPRIGHT", card, "TOPRIGHT", -16, -12)
    -- Design 12/2026 (Inventur A6, Teil F4): das Fenster der Auftraege
    -- bleibt; hier zusaetzlich ein Knopf dorthin, mit Anzahl.
    f.Orders = WeintCodex.CreateButton(card, { kind = "secondary", text = "Aufträge", height = 24, size = 11, padding = 16,
        onClick = function() local CO = WeintCodex.CraftOrders if CO and CO.Show then CO.Show() end end })
    f.Orders:SetPoint("RIGHT", f.Action, "LEFT", -8, 0)
    function f.PaintOrders()
        local CO = WeintCodex.CraftOrders
        local n = CO and CO.OpenCount and CO.OpenCount() or 0
        f.Orders:SetText(n > 0 and ("Aufträge (" .. n .. ")") or "Aufträge")
        f.Orders:SetShown(CO ~= nil and CO.Show ~= nil)
    end
    f.PaintOrders()
    f.Scroll, f.Body = WeintCodex.CreateScrollArea(card, 20, -46, 600, 300, true)
    page = f
    PT.page = f
    return f
end

local function Skills()
    local skills = PRO.Skills()
    local order = {}
    for _, p in ipairs(P and P.PROFS or {}) do
        if skills[p.key] then order[#order + 1] = p.key end
    end
    return skills, order
end

-- 6.145.0.0 (Wunsch: Namen in der Klassenfarbe): Klasse aus der
-- Gildenliste des Clients, eigene Charaktere aus dem Bestand.
function PT.ClassMap()
    local out = {}
    -- Die Liste fuellt der Client erst auf Anfrage; beim naechsten Zeichnen ist sie da.
    local gi = _G.C_GuildInfo
    if gi and gi.GuildRoster then pcall(gi.GuildRoster) elseif _G.GuildRoster then pcall(_G.GuildRoster) end
    local n = _G.GetNumGuildMembers and Plain(_G.GetNumGuildMembers())
    for i = 1, (type(n) == "number" and n or 0) do
        local ok, name, _, _, _, _, _, _, _, _, _, class = pcall(_G.GetGuildRosterInfo, i)
        name, class = ok and Plain(name), ok and Plain(class)
        if type(name) == "string" and type(class) == "string" then out[name:match("^([^-]+)") or name] = class end
    end
    local sd = SD()
    for _, c in pairs(sd and sd.inventory and sd.inventory.chars or {}) do
        if type(c) == "table" and type(c.name) == "string" and type(c.class) == "string" then out[c.name] = c.class end
    end
    return out
end

function PT.ClassRGB(class)
    local cc = class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[class]
    if type(cc) == "table" and type(cc.r) == "number" then return { cc.r, cc.g, cc.b } end
    return nil
end

-- 1.0.5.40 (Wunsch: „auf den Beruf klicken und es öffnet sich das
-- Berufebuch mit den Rezepten, die der Spieler kann“): Rezepte einer Person.
PT.book, PT.bookQuery = nil, ""
local bookSearch

-- { spell = true } der Person in diesem Beruf, oder nil.
function PT.BookKnown(b)
    local sd = SD()
    if b.char then
        local m = sd and sd.professions and sd.professions[b.char]
        return m and m.known
    end
    local e = (PT.Guild() or {})[b.name]
    e = e and e[b.key]
    return e and e.known
end

-- Rezepte der Person, nach Fertigkeit, gefiltert nach der Suche.
function PT.BookList(b, query)
    local known = PT.BookKnown(b) or {}
    local q = (query or ""):lower()
    local out = {}
    for _, r in ipairs(PRO.Recipes(b.key)) do
        if known[r.spell] then
            local name = PRO.RecipeName(r) or r.name or ""
            if q == "" or name:lower():find(q, 1, true) or (r.name or ""):lower():find(q, 1, true) then
                out[#out + 1] = { r = r, name = name }
            end
        end
    end
    table.sort(out, function(a, c)
        local la, lc = a.r.learn or a.r.yellow or 0, c.r.learn or c.r.yellow or 0
        if la ~= lc then return la > lc end
        return a.name < c.name
    end)
    return out
end

function PT.OpenBook(b)
    PT.book, PT.bookQuery, PT.bookSel = b, "", nil
    if bookSearch then bookSearch:SetText("") end
    PT.Draw("gilde")
end

-- Weiter tippen koennen: Fokus nur zurueckholen, wenn er fehlt, dann die
-- Markierung der Vorlage aufheben und den Zeiger ans Ende setzen.
function PT.KeepTyping(eb)
    local has = eb.HasFocus and eb:HasFocus() == true
    if not has and eb.SetFocus then eb:SetFocus() end
    if eb.HighlightText then pcall(eb.HighlightText, eb, 0, 0) end
    if eb.SetCursorPosition then pcall(eb.SetCursorPosition, eb, #(eb:GetText() or "")) end
end

local function SearchBox(f)
    if bookSearch then return bookSearch end
    local eb = CreateFrame("EditBox", nil, f.Card, "InputBoxTemplate")
    eb:SetSize(180, 20)
    eb:SetAutoFocus(false)
    -- links vom Knopf "Auftraege" (1.1.41.3: er lag darueber)
    eb:SetPoint("RIGHT", f.Orders, "LEFT", -12, 0)
    eb:SetScript("OnTextChanged", function(self, user)
        if not user then return end
        PT.bookQuery = self:GetText() or ""
        -- 1.0.8.0 (Meldung: "nach dem ersten Buchstaben ist die Eingabe
        -- weg"): PT.Draw versteckt kurz die ganze Seite - ein verstecktes
        -- Feld verliert den Fokus. Danach zurueck ins Feld, Zeiger ans Ende.
        PT.Draw("gilde")
        PT.KeepTyping(self)
    end)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    bookSearch = eb
    PT.bookSearch = eb
    return eb
end

-- 1.1.41.2: Rezeptbuch von jemandem ohne WeintCodex.
-- 1.1.41.3 (Meldung mit Bild: "Laramos hat aber Stufe 300" - die Gildenliste
-- des Spiels nannte 1): ueber die Person ist nur der Beruf bekannt (aus dem
-- Link), die Fertigkeit der Gildenliste stimmt nicht. Darum alle Rezepte
-- des Berufs zum Nachschlagen, nichts nach Fertigkeit ausgesiebt und nichts
-- als "gelernt" bezeichnet.
function PT.AllList(b, query)
    local q = (query or ""):lower()
    local trainer, recipe = {}, {}
    for _, r in ipairs(PRO.Recipes(b.key)) do
        local name = PRO.RecipeName(r) or r.name or ""
        if q == "" or name:lower():find(q, 1, true) or (r.name or ""):lower():find(q, 1, true) then
            local t = r.trainer and trainer or recipe
            t[#t + 1] = { r = r, name = name, lvl = r.learn or r.yellow }
        end
    end
    local function order(a, c)
        local la, lc = a.lvl or 0, c.lvl or 0
        if la ~= lc then return la > lc end
        return a.name < c.name
    end
    table.sort(trainer, order)
    table.sort(recipe, order)
    return trainer, recipe
end

function PT.DrawAll(body, w)
    local b = PT.book
    local trainer, recipe = PT.AllList(b, PT.bookQuery)
    local y = Note(body, 0, w, "Welche davon " .. b.name .. " kann, verrät das Spiel nicht. Hier stehen alle Rezepte für " .. PRO.ProfName(b.key) .. " zum Nachschlagen – such dir etwas aus und frag nach.")
    local function Part(title, list)
        if #list == 0 then return end
        y = Head(body, y, w, title, tostring(#list))
        for _, x in ipairs(list) do
            y = Row(body, y, w, x.name, x.lvl and ("Stufe " .. x.lvl) or "", { recipe = x.r, onClick = function()
                PT.bookSel = (PT.bookSel ~= x.r) and x.r or nil
                PT.Draw("gilde")
            end })
        end
        y = y - 8
    end
    Part("Beim Lehrer lernbar", trainer)
    Part("Nur mit gefundenem oder gekauftem Rezept", recipe)
    if #trainer + #recipe == 0 then
        y = Note(body, y, w, PT.bookQuery ~= "" and "Kein Rezept passt zur Suche." or "Für diesen Beruf ist kein Rezept bekannt.")
    end
    PT.lastBook = { name = b.name, key = b.key, all = true, rows = #trainer + #recipe }
    return y
end

function PT.DrawBook(body, w)
    local f, b = page, PT.book
    f.Title:SetText(b.all and (PRO.ProfName(b.key) .. " · alle Rezepte") or (b.name .. " · " .. PRO.ProfName(b.key)))
    f.Action:SetText("‹ Zurück")
    f.Action.run = function()
        PT.book, PT.bookSel, PT.bookQuery = nil, nil, ""
        if bookSearch then bookSearch:SetText("") end
        PT.Draw("gilde")
    end
    f.Action:Show()
    SearchBox(f):Show()
    if b.all then return PT.DrawAll(body, w) end
    local list = PT.BookList(b, PT.bookQuery)
    local y = 0
    local known = PT.BookKnown(b)
    if not known then
        return Note(body, y, w, "Von " .. b.name .. " ist für diesen Beruf nichts mehr bekannt.")
    end
    local total = 0
    for _ in pairs(known) do total = total + 1 end
    y = Note(body, y, w, (PT.bookQuery ~= "" and (#list .. " Treffer für „" .. PT.bookQuery .. "“") or (#list .. " Rezepte"))
        .. (b.rank and ("  ·  Fertigkeit " .. b.rank .. (b.max and (" / " .. b.max) or "")) or "")
        .. ((b.at and _G.date) and ("  ·  Stand " .. _G.date("%d.%m. %H:%M", b.at)) or "")
        .. (PT.FromLink(b) and "  ·  aus dem Berufslink gemerkt" or ""))
    for _, x in ipairs(list) do
        local lvl = x.r.learn or x.r.yellow
        y = Row(body, y, w, x.name, lvl and ("Stufe " .. lvl) or "", { recipe = x.r, onClick = function()
            -- Klick: Details des Rezepts (Reagenzien, wer es kann) rechts.
            PT.bookSel = (PT.bookSel ~= x.r) and x.r or nil
            PT.Draw("gilde")
        end })
    end
    if #list == 0 and PT.bookQuery ~= "" then y = Note(body, y, w, "Kein Rezept passt zur Suche.") end
    PT.lastBook = { name = b.name, key = b.key, rows = #list }
    return y
end

-- 1.0.5.40: Suche über alle (eigene Charaktere und Gilde): Rezept -> wer.
PT.SEARCH_MAX = 60
function PT.GuildSearch(query)
    local q = (query or ""):lower()
    local out = {}
    if q == "" then return out end
    local sd = SD()
    local g = PT.Guild() or {}
    for _, p in ipairs(P and P.PROFS or {}) do
        local who = {}
        for char, m in pairs(sd and sd.professions or {}) do
            if type(m) == "table" and m.scanned and m.scanned[p.key] and m.known then
                who[#who + 1] = { name = char:match("^([^-]+)") or char, known = m.known, char = char, own = true }
            end
        end
        for name, profs in pairs(g) do
            local e = profs[p.key]
            if e and e.known then who[#who + 1] = { name = name, known = e.known, rank = e.rank, max = e.max, at = e.at } end
        end
        if #who > 0 then
            for _, r in ipairs(PRO.Recipes(p.key)) do
                local name = PRO.RecipeName(r) or r.name or ""
                if name:lower():find(q, 1, true) or (r.name or ""):lower():find(q, 1, true) then
                    local names = {}
                    for _, x in ipairs(who) do if x.known[r.spell] then names[#names + 1] = x end end
                    if #names > 0 then out[#out + 1] = { r = r, name = name, key = p.key, who = names } end
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

function PT.DrawGuildSearch(body, w, query)
    local list = PT.GuildSearch(query)
    local y = Note(body, 0, w, #list == 0 and ("Niemand, den WeintCodex kennt, kann ein Rezept mit „" .. query .. "“.")
        or (#list .. (#list == 1 and " Rezept" or " Rezepte") .. " mit „" .. query .. "“ – darunter, wer es kann (Klick öffnet dessen Rezeptbuch)."))
    for i, x in ipairs(list) do
        if i > PT.SEARCH_MAX then
            y = Note(body, y, w, "… und " .. (#list - PT.SEARCH_MAX) .. " weitere – genauer suchen.")
            break
        end
        y = Row(body, y, w, x.name, PRO.ProfName(x.key), { recipe = x.r, onClick = function()
            PT.bookSel = (PT.bookSel ~= x.r) and x.r or nil
            PT.Draw("gilde")
        end })
        for _, who in ipairs(x.who) do
            local key = x.key
            y = Row(body, y, w, who.name .. (who.own and "  (dein Charakter)" or ""), "›",
                { indent = 24, tone = "textMuted", onClick = function()
                    PT.OpenBook({ name = who.name, key = key, char = who.char, rank = who.rank, max = who.max, at = who.at })
                end })
        end
    end
    PT.lastSearch = { query = query, rows = #list }
    return y
end

function PT.DrawGuild(body, w)
    local classes = PT.ClassMap()
    local y = 0
    local g = PT.Guild() or {}
    local f = page
    if PT.book then return PT.DrawBook(body, w) end
    SearchBox(f):Show()
    if PT.bookQuery ~= "" then
        f.Title:SetText("Berufe der Gilde")
        f.Action:Hide()
        return PT.DrawGuildSearch(body, w, PT.bookQuery)
    end
    f.Title:SetText("Berufe der Gilde")
    f.Action:SetText(PT.Sharing() and "Teilen: an" or "Teilen: aus")
    f.Action.run = function() PT.SetSharing(not PT.Sharing()) PT.Draw("gilde") end
    if f.PaintOrders then f.PaintOrders() end
    f.Action:Show()
    if not PT.Sharing() then
        y = Note(body, y, w, "Teilen ist aus: deine Rezepte gehen nicht an die Gilde. Was andere teilen, siehst du trotzdem.")
    end
    -- Je Beruf: wer, mit Fertigkeit und Zahl der Rezepte.
    local any = false
    local sd = SD()
    for _, p in ipairs(P and P.PROFS or {}) do
        local people = {}
        for char, m in pairs(sd and sd.professions or {}) do
            if type(m) == "table" and m.scanned and m.scanned[p.key] then
                local n = 0
                for _, r in ipairs(PRO.Recipes(p.key)) do if m.known[r.spell] then n = n + 1 end end
                people[#people + 1] = { name = char:match("^([^-]+)") or char, own = true, n = n, char = char }
            end
        end
        for name, profs in pairs(g) do
            local e = profs[p.key]
            if e then
                local n = 0
                for _ in pairs(e.known or {}) do n = n + 1 end
                people[#people + 1] = { name = name, rank = e.rank, max = e.max, n = n, at = e.at }
            end
        end
        if #people > 0 then
            any = true
            table.sort(people, function(a, b) return (a.rank or 0) > (b.rank or 0) end)
            y = Head(body, y, w, PRO.ProfName(p.key), #people == 1 and "1 Person" or (#people .. " Personen"))
            for _, x in ipairs(people) do
                local right = (x.rank and (x.rank .. (x.max and (" / " .. x.max) or "")) or "") .. "   " .. x.n .. " Rezepte"
                local key = p.key
                y = Row(body, y, w, x.name .. (x.own and "  (dein Charakter)" or ""), right .. "   ›",
                    { tone = x.own and "textBright" or "textNormal", rgb = PT.ClassRGB(classes[x.name]),
                      hint = "Klick: Rezepte ansehen und durchsuchen",
                      onClick = function() PT.OpenBook({ name = x.name, key = key, char = x.char,
                          rank = x.rank, max = x.max, at = x.at }) end })
            end
            y = y - 8
        end
    end
    if not any then
        y = Note(body, y, w, "Noch niemand bekannt. Öffne einmal dein Berufsfenster – dann kennt WeintCodex deine Rezepte. Was die Gilde kann, kommt von Mitgliedern, die WeintCodex nutzen, nach und nach herein.")
    end
    y = Note(body, y - 6, w, "Wer ein bestimmtes Rezept kann, steht im Tooltip des Gegenstands („Herstellbar von …“) und in den Details eines Rezepts. Geteilt werden nur Beruf, Fertigkeit, gelernte Rezepte und gesehene Händler für Handwerkswaren (Name, Ort, Preis).")
    return y
end

-- Ladebalken des Planers: zwei Flaechen, einmal gebaut.
function PT.DrawBar(body, y, w, frac)
    local b = PT.bar
    if not b then
        b = CreateFrame("Frame", nil, body)
        b:SetHeight(10)
        b.bg = b:CreateTexture(nil, "BACKGROUND")
        b.bg:SetAllPoints(b)
        b.bg:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1)
        b.fill = b:CreateTexture(nil, "ARTWORK")
        b.fill:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
        b.fill:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
        PT.bar = b
    end
    b:SetParent(body)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", body, "TOPLEFT", 0, y - 4)
    b:SetWidth(w)
    b.w = w
    local a = C.accent
    b.fill:SetColorTexture(a[1], a[2], a[3], 1)
    b.fill:SetWidth(math.max(1, w * math.min(1, frac or 0)))
    b:Show()
    return y - 22
end

-- Waehrend der Rechnung nur den Balken nachziehen, nicht die Seite.
function PT.OnJobProgress(j)
    local b = PT.bar
    if b and b:IsShown() and b.w then b.fill:SetWidth(math.max(1, b.w * math.min(1, j.progress))) end
    local h = PT.barHead
    if b and b:IsShown() and h and h:IsShown() and h.right then h.right:SetText(math.floor(j.progress * 100) .. " %") end
end

function PT.DrawPlanner(body, w)
    local y = 0
    local f = page
    f.Title:SetText("Planer")
    f.Action:Hide()
    local skills, order = Skills()
    if #order == 0 then
        return Note(body, y, w, "Du hast noch keinen Beruf gelernt.")
    end
    local sel = PRO.Selected and PRO.Selected()
    if sel and skills[sel] then PT.planKey = sel end
    PT.planKey = (PT.planKey and skills[PT.planKey]) and PT.planKey or order[1]
    if #order > 1 then
        f.Action:SetText("Beruf wechseln")
        f.Action.run = function()
            local i = 1
            for k, key in ipairs(order) do if key == PT.planKey then i = k end end
            PT.planKey = order[i % #order + 1]
            PRO.Select(PT.planKey)
            PRO.Show()
        end
        f.Action:Show()
    end
    local key = PT.planKey
    if sel and not skills[sel] then
        y = Note(body, y, w, PRO.ProfName(sel) .. " hast du nicht gelernt – geplant wird " .. PRO.ProfName(key) .. ".")
    end
    local s = skills[key]
    -- 1.0.12.1: Sammelberufe haben keine Rezepte - dort die Anleitung.
    if WeintCodex.GatherGuide and WeintCodex.GatherGuide[key] then
        return PT.DrawGatherGuide(body, y, w, key, s)
    end
    local maxTarget, cap = PT.Goal(key, s)
    -- 1.0.7.38: Ziel waehlbar (naechster Rang, ... , alles), wie OneForAll.
    PT.planTarget = PT.planTarget or {}
    local target = PT.planTarget[key]
    if not target or target <= s.rank or target > maxTarget then target = maxTarget end
    f.Title:SetText("Planer · " .. PRO.ProfName(key) .. "  " .. s.rank .. " → " .. target)
    if s.rank >= maxTarget then return Note(body, y, w, "Nichts mehr zu planen.") end
    local goals = {}
    for g = math.floor(s.rank / PT.RANK_STEP + 1) * PT.RANK_STEP, maxTarget, PT.RANK_STEP do goals[#goals + 1] = g end
    if goals[#goals] ~= maxTarget then goals[#goals + 1] = maxTarget end
    y = Row(body, y, w, "Ziel: " .. target .. (target == maxTarget and " (so weit es geht)" or ""), "ändern", { tone = "accent",
        hint = "Klick: nächstes Ziel – " .. table.concat(goals, ", "),
        onClick = function()
            local nxt = goals[1]
            for i, g in ipairs(goals) do if g == target then nxt = goals[i % #goals + 1] end end
            PT.planTarget[key] = nxt
            PRO.Show()
        end })
    -- 1.0.13.0: wie im Crafter's Journal - erst Preise, dann auf Knopfdruck
    -- rechnen, mit Ladebalken. Ein fertiger Weg bleibt bis "Neu berechnen".
    local cacheKey = key .. ":" .. target
    local function Start()
        PT.StartPlan(key, s.rank, target, cap, function() PRO.Show() end)
        PRO.Show()
    end
    local hours, ageText = PT.PriceAge()
    local job = PT.JobRunning(cacheKey)
    if job then
        y = Head(body, y, w, "Berechne den besten Weg", math.floor(job.progress * 100) .. " %")
        PT.barHead = headPool[used.head]
        y = PT.DrawBar(body, y, w, job.progress)
        return Note(body, y, w, "Alle Rezepte, die du kannst, lernen oder kaufen kannst, gegen jeden Punkt bis " .. target .. " – mit den Preisen von Händler und Auktionshaus und dem, was du schon hast.")
    end
    if not PT.planCache[cacheKey] then
        y = Head(body, y, w, "Preise zuerst", hours and (hours < 24 and "aktuell" or "alt") or "fehlen")
        y = Note(body, y, w, WeintCodex.ColorText("accent", "Für aktuelle Preise erst das Auktionshaus scannen:") .. " Am Auktionator den Knopf „Preise scannen“ (WeintCodex) drücken und warten, bis er fertig ist. Danach hier rechnen lassen. " .. ageText
            .. (hours and hours >= 24 and " Die Preise sind älter als ein Tag – ein neuer Scan lohnt sich." or ""))
        y = Row(body, y, w, "Besten Weg berechnen", PRO.ProfName(key) .. " " .. s.rank .. " → " .. target, { tone = "accent",
            hint = "Rechnet den günstigsten Weg über alle Punkte – mit Ladebalken.", onClick = Start })
        return Note(body, y - 4, w, "Ohne Scan rechnet der Planer mit Händlerpreisen und dem, was andere Spieler geteilt haben; unbekannte Preise zählen als teuer, nie als umsonst.")
    end
    if PT.job and PT.job.cacheKey == cacheKey and PT.job.err then
        y = Note(body, y, w, "Die Rechnung ist abgebrochen: " .. PT.job.err)
    end
    y = Row(body, y, w, "Neu berechnen", ageText, { tone = "accent",
        hint = "Der Weg bleibt sonst derselbe, damit er sich nicht nach jedem Einkauf ändert. Vorher am besten das Auktionshaus neu scannen.",
        onClick = Start })
    local plan = PT.Plan(key, s.rank, target, cap)
    local secs, guessed = PT.PlanTime(plan)
    local crafts = 0
    for _, st in ipairs(plan.steps) do if st.kind == "craft" then crafts = crafts + st.crafts end end
    y = Row(body, y, w, "Zeit fürs Herstellen", (guessed > 0 and "ca. " or "") .. PT.DurationText(secs) .. " · " .. crafts .. "× herstellen", {
        hint = "Summe der Zauberzeiten aller Herstell-Schritte (sofortige zählen mit 1,5 s)."
            .. (guessed > 0 and ("\nBei " .. guessed .. " Rezepten nennt das Spiel keine Zauberzeit – dort " .. PT.CAST_GUESS .. " s angenommen.") or "")
            .. "\nOhne Wege zu Lehrer, Händler und Auktionshaus und ohne Sammeln." })
    local lines = PT.PlanLines(plan)
    y = Head(body, y, w, "Weg", #lines .. " Schritte")
    -- 6.141.0.0 (Beta-Test: "es muss irgendwo stehen, dass man das anklicken kann").
    y = Note(body, y, w, WeintCodex.ColorText("accent", "Tipp:") .. " Klick auf einen Herstell-Schritt setzt das Rezept mit dieser Anzahl auf die Merkliste – die Materialien dafür stehen dann dort. Klick auf einen Lehrer- oder Händler-Schritt setzt den Questpfeil dorthin.")
    local risky = false
    for _, l in ipairs(lines) do
        local right = l.right
        if l.crafts then
            local cost = PT.CraftCost(l.recipe)
            right = right .. "   " .. (cost and Money(cost * l.crafts) or "Preis unbekannt")
            if l.step.risky then risky = true end
        end
        y = Row(body, y, w, l.left, right,
            { recipe = l.recipe, item = l.item, tone = l.tone, hint = l.hint .. (l.crafts and ("\nKlick: auf die Merkliste (" .. l.crafts .. "×)") or ""),
              onClick = (l.crafts and function() PT.AddWatch(l.recipe.spell, l.crafts) end) or l.go or nil })
    end
    if risky then
        y = Note(body, y, w, "Grüne Schritte sind Glückssache: die Zahl reicht in 9 von 10 Fällen, mit Pech werden es mehr. Besser: ein neues Rezept beim Lehrer oder Händler suchen, das dort noch orange oder gelb ist.")
    end
    if plan.stop then
        y = Note(body, y, w, "Ab " .. plan.stop .. " gibt es keinen höheren Rang, den du lernen kannst – hier endet der Weg.")
    end
    if plan.gap then
        y = Note(body, y, w, "Ab " .. plan.gap .. " ist jedes deiner Rezepte grau und bringt keinen Punkt mehr – vielleicht gibt es eins beim Händler oder als Fundstück (siehe Rezepte des Berufs).")
    end
    y = y - 8
    y = Head(body, y, w, "Einkaufsliste", plan.unknown > 0 and ("ab " .. Money(plan.total)) or Money(plan.total))
    y = Note(body, y, w, WeintCodex.ColorText("accent", "Tipp:") .. " Klick auf einen Gegenstand setzt ihn auf die Merkliste – oder alles auf einmal:")
    y = Row(body, y, w, "+ Ganze Einkaufsliste auf die Merkliste", "", { tone = "accent",
        onClick = function()
            for _, e in ipairs(plan.shop) do PT.AddWatchItem(e.id, e.count) end
            print(WeintCodex.AC .. "[WeintCodex]|r " .. #plan.shop .. " Gegenstände auf der Merkliste.")
        end })
    local gskills = PRO.Skills()
    for _, e in ipairs(plan.shop) do
        local right
        if e.missing == 0 then right = "hast alles (" .. e.have .. ")"
        else
            right = (e.have > 0 and ("hast " .. e.have .. " · ") or "") .. "fehlen " .. e.missing .. "   "
                .. (e.price and (Money(e.price * e.missing) .. (e.from and (" · " .. e.from) or "")) or "Preis unbekannt")
        end
        -- 1.0.12.0: selbst sammeln statt kaufen, wenn du den Sammelberuf hast.
        local gk, gzone = PT.GatherInfo(e.id)
        local ghint
        if gk and e.missing > 0 and gskills[gk] then
            right = right .. " · selbst sammelbar"
            ghint = "Kannst du selbst sammeln (" .. PRO.ProfName(gk) .. ")" .. (gzone and (", z. B. in " .. gzone) or "") .. "."
        end
        y = Row(body, y, w, e.count .. "× " .. PRO.ItemName(e.id), right,
            { item = e.id, hint = ghint, onClick = function()
                PT.AddWatchItem(e.id, e.count)
                print(WeintCodex.AC .. "[WeintCodex]|r " .. e.count .. "× " .. PRO.ItemName(e.id) .. " auf der Merkliste.")
            end })
    end
    y = Note(body, y - 6, w, "Gerechnet wird der günstigste Weg über alle Punkte: Rezepte, die du kannst, beim Lehrer lernst oder beim Händler kaufst – Gebühr und Rezeptpreis eingerechnet. Chance auf einen Punkt wie in Classic: orange immer, gelb meist, grün selten, grau nie. Material zum günstigeren Preis von Händler oder Auktionshaus, oder selbst hergestellt, wenn das billiger ist; was du schon hast (Taschen, Bank, Twinks), zählt als bezahlt. Die Anzahl reicht in 9 von 10 Fällen. „Preis unbekannt“ heißt: nie gesehen, nicht umsonst.")
    return y
end

-- Sammelberuf und ein Gebiet fuer einen Gegenstand (data/zonegather.lua):
-- "herbalism"/"mining", Gebietsname - oder nil.
local gatherIdx
function PT.GatherInfo(id)
    if not gatherIdx then
        gatherIdx = {}
        for map, t in pairs(WeintCodex.ZoneGather or {}) do
            for _, it in ipairs(t.herbs or {}) do gatherIdx[it] = gatherIdx[it] or { "herbalism", map } end
            for _, it in ipairs(t.ore or {}) do gatherIdx[it] = gatherIdx[it] or { "mining", map } end
        end
    end
    local g = gatherIdx[id]
    if not g then return nil end
    local name
    local cm = _G.C_Map
    if cm and cm.GetMapInfo then
        local ok, info = pcall(cm.GetMapInfo, g[2])
        name = ok and type(info) == "table" and Plain(info.name) or nil
    end
    return g[1], type(name) == "string" and name or nil
end

-- Sammelberufe skillen (data/gatherguide.lua): je Bereich Gegenstaende und
-- Gebiete der eigenen Fraktion; der Bereich, in dem du stehst, oben.
function PT.DrawGatherGuide(body, y, w, key, s)
    local g = WeintCodex.GatherGuide[key]
    local rank = s and s.rank or 0
    page.Title:SetText("Planer · " .. PRO.ProfName(key) .. (s and ("  " .. rank .. "/" .. (s.max or "?")) or ""))
    if g.rule then y = Note(body, y, w, g.rule) end
    if g.tool then
        local mine = PT.Have(g.tool)
        y = Row(body, y, w, "Werkzeug: " .. PRO.ItemName(g.tool), (mine or 0) > 0 and "hast du" or "fehlt",
            { item = g.tool, tone = (mine or 0) > 0 and "textMuted" or "warningBright" })
    end
    local fac = _G.UnitFactionGroup and Plain(_G.UnitFactionGroup("player"))
    -- 1.0.13.0 (Wunsch: "das bestmoegliche Land nennen"): je Bereich das
    -- zuerst genannte Gebiet deiner Fraktion - so ordnet der Leitfaden.
    local function Zones(st)
        local zones = {}
        for _, z in ipairs((fac == "Alliance" and st.A) or (fac == "Horde" and st.H) or {}) do zones[#zones + 1] = z end
        for _, z in ipairs(st.B or {}) do zones[#zones + 1] = z end
        return zones
    end
    for _, st in ipairs(g.steps) do
        if s and rank >= st[1] and rank < st[2] then
            local z = Zones(st)[1]
            if z then
                y = Row(body, y, w, "Jetzt am besten: " .. z, rank .. " → " .. st[2], { tone = "accent",
                    hint = "Das erste Gebiet des Leitfadens für deinen Bereich und deine Fraktion." })
            end
        end
    end
    for _, st in ipairs(g.steps) do
        local here = rank >= st[1] and rank < st[2]
        local done = rank >= st[2]
        local zones = Zones(st)
        local items = {}
        for _, id in ipairs(st.items or {}) do items[#items + 1] = PRO.ItemName(id) end
        y = Head(body, y - 4, w, st[1] .. "–" .. st[2] .. (here and "  · du bist hier" or (done and "  · geschafft" or "")),
            zones[1] or "")
        local text = (zones[1] and (WeintCodex.ColorText("accent", "Am besten: " .. zones[1])
            .. (#zones > 1 and (" · sonst " .. table.concat(zones, ", ", 2)) or "") .. "\n") or "")
            .. table.concat(items, ", ")
        if st.mobs then text = text .. "\n" .. st.mobs end
        if st.note then text = text .. "\n" .. st.note end
        y = Note(body, y, w, text)
    end
    if g.smelt then
        y = Head(body, y - 4, w, "Verhütten", "bringt auch Punkte")
        for _, sm in ipairs(g.smelt) do
            y = Row(body, y, w, sm[4] .. "× " .. PRO.ItemName(sm[3]), sm[1] .. "–" .. sm[2], { item = sm[3],
                tone = (rank >= sm[1] and rank < sm[2]) and "accent" or nil })
        end
        if g.smeltNote then y = Note(body, y, w, g.smeltNote) end
    end
    return Note(body, y - 6, w, "Von Spielern gesammelt. Gebiete nach Fertigkeitsbereich, wie in Classic üblich; Forever kann einzelne Vorkommen verschoben haben.")
end

function PT.DrawProfit(body, w)
    local y = 0
    local f = page
    f.Title:SetText("Gewinn")
    f.Action:Hide()
    local skills, order = Skills()
    local crafting = {}
    for _, key in ipairs(order) do
        for _, p in ipairs(P.PROFS) do if p.key == key and p.cat ~= 2 then crafting[#crafting + 1] = key end end
    end
    if #crafting == 0 then
        return Note(body, y, w, "Du hast keinen herstellenden Beruf gelernt.")
    end
    local sel = PRO.Selected and PRO.Selected()
    local key = PT.profitKey
    for _, k in ipairs(crafting) do if k == sel then key = sel end end
    local okKey = false
    for _, k in ipairs(crafting) do if k == key then okKey = true end end
    if not okKey then key = crafting[1] end
    PT.profitKey = key
    if #crafting > 1 then
        f.Action:SetText("Beruf wechseln")
        f.Action.run = function()
            local i = 1
            for k, kk in ipairs(crafting) do if kk == PT.profitKey then i = k end end
            PT.profitKey = crafting[i % #crafting + 1]
            PRO.Select(PT.profitKey)
            PT.Draw("gewinn")
        end
        f.Action:Show()
    end
    f.Title:SetText("Gewinn · " .. PRO.ProfName(key))
    local AP = WeintCodex.UIAuctionPrices
    local store = AP and AP.Store and AP.Store(AP.side or AP.Faction())
    if not (store and next(store.items or {})) then
        return Note(body, y, w, "Noch keine Auktionspreise. Scanne einmal das Auktionshaus (Knopf „Preise scannen“ dort) – danach steht hier, was jedes deiner Rezepte einbringt.")
    end
    local m = PRO.Memory()
    local good, unknown = {}, {}
    local usable = PT.KnownUsable()
    for _, r in ipairs(PRO.Recipes(key)) do
        if r.item and #r.reagents > 0 and PRO.Learned(r, m) then
            local pr = PT.Profit(r, usable)
            if pr.profit then good[#good + 1] = { r = r, p = pr } else unknown[#unknown + 1] = { r = r, p = pr } end
        end
    end
    table.sort(good, function(a, b) return a.p.profit > b.p.profit end)
    if #good == 0 and #unknown == 0 then
        return Note(body, y, w, "Keine gelernten Rezepte bekannt. Öffne einmal dein Berufsfenster – dann kennt WeintCodex sie.")
    end
    if store.full and AP.AgeText then
        y = Note(body, y, w, "Letzter vollständiger Scan: " .. AP.AgeText(store.full) .. ".")
    end
    y = Head(body, y, w, "Mit Preis", #good .. " Rezepte")
    for _, e in ipairs(good) do
        local pr = e.p
        local sign = pr.profit >= 0 and "+" or "−"
        local tone = pr.profit > 0 and "successBright" or (pr.profit < 0 and "dangerBright" or "textMuted")
        local roi = pr.roi and string.format("  %d %%", math.floor(pr.roi + 0.5)) or ""
        local hint = "Erlös " .. Money(pr.sale) .. (pr.toVendor and " (an den Händler – bringt mehr als das Auktionshaus)" or " (nach 5 % Gebühr)")
            .. "\nKosten " .. Money(pr.cost) .. (pr.crafted and " (Zwischenprodukte selbst hergestellt, wo billiger)" or "")
        if pr.profit > 0 then
            if pr.toVendor then hint = hint .. "\nWie viele: so viele du willst – der Händler nimmt alles."
            elseif pr.batch then
                hint = hint .. "\nWie viele: etwa " .. pr.batch .. (pr.batch == PT.BATCH_TEST and " zum Ausprobieren" or "") .. " – mehr flutet den Markt."
            end
        end
        if pr.signal then hint = hint .. "\nMarkt: " .. pr.signal end
        local left = (pr.made ~= 1 and (pr.made .. "× ") or "") .. PRO.ItemName(e.r.item)
        if pr.profit > 0 and pr.batch and not pr.toVendor then left = left .. "  · " .. pr.batch .. "×" end
        if pr.toVendor then left = left .. "  · Händler" end
        y = Row(body, y, w, left,
            WeintCodex.ColorText(tone, sign .. Money(math.abs(pr.profit))) .. roi,
            { recipe = e.r, hint = hint })
    end
    if #unknown > 0 then
        y = y - 8
        y = Head(body, y, w, "Ohne Preis", #unknown .. " Rezepte")
        for _, e in ipairs(unknown) do
            y = Row(body, y, w, PRO.ItemName(e.r.item), e.p.missing, { recipe = e.r, tone = "textMuted" })
        end
    end
    y = Note(body, y - 6, w, "Erlös: dein zuletzt gesehener Auktionspreis × Stückzahl, minus 5 % Gebühr – oder der Händler, wenn er mehr zahlt; die Einstellgebühr ist nicht eingerechnet. Reagenzien zum günstigsten bekannten Weg – Händler, Auktionshaus oder selbst hergestellt. „· 5×“: so viele etwa, ohne den Markt zu fluten. Fehlt eine Zahl, steht kein Gewinn da.")
    return y
end

--------------------------------------------------
-- Kisten fuer die Haendlergunst (1.0.12.0)
--------------------------------------------------
-- Jede Kiste wird mit EINER ihrer Fuellungen gefuellt (data/favorcrates.lua).
-- Je Fuellung: was du schon hast (alle Charaktere) zaehlt als bezahlt, der
-- Rest zum guenstigsten Weg wie im Planer - Haendler, Auktion oder selbst
-- herstellen mit einem Rezept, das du kannst. Fehlt ein Preis, hat die
-- Fuellung keine Kosten (unbekannt, nie 0).

-- Alle gelernten Rezepte aller herstellenden Berufe (fuer "herstellen").
function PT.KnownUsable()
    local out = {}
    local m = PRO.Memory()
    for _, p in ipairs(P.PROFS) do
        for _, r in ipairs(PRO.Recipes(p.key)) do
            if r.item and #r.reagents > 0 and PRO.Learned(r, m) then
                r._how = "known"
                out[#out + 1] = r
            end
        end
    end
    return out
end

-- { cost, have, bundle = { item, count }, how, missing } - die guenstigste Fuellung.
function PT.CrateBest(crate, usable)
    local best, firstMissing
    for _, b in ipairs(crate[6]) do
        local id, count = b[1], b[2]
        local mine, others = PT.Have(id)
        local have = (mine or 0) + (others or 0)
        local rest = math.max(0, count - have)
        local unit, how = nil, nil
        if rest > 0 then unit, how = PT.UnitCost(id, usable) end
        if rest == 0 or unit then
            local cost = math.floor(rest * (unit or 0) + 0.5)
            if not best or cost < best.cost then
                best = { cost = cost, have = math.min(have, count), bundle = b, how = rest == 0 and "vorrätig" or how }
            end
        elseif not firstMissing then
            firstMissing = PRO.ItemName(id)
        end
    end
    return best or { missing = firstMissing and ("Preis von " .. firstMissing .. " unbekannt") or "keine Füllung bekannt" }
end

function PT.FavorNow()
    local ci = _G.C_CurrencyInfo
    local d = WeintCodex.FavorCrates
    if not (ci and ci.GetCurrencyInfo and d) then return nil end
    local ok, info = pcall(ci.GetCurrencyInfo, d.CURRENCY)
    local q = ok and type(info) == "table" and Plain(info.quantity) or nil
    return type(q) == "number" and q or nil, ok and type(info) == "table" and Plain(info.name) or nil
end

PT.CRATE_TIERS = { "Lehrling", "Geselle", "Experte", "Fachmann" }

function PT.DrawCrates(body, w)
    local y = 0
    page.Title:SetText("Kisten")
    page.Action:Hide()
    local d = WeintCodex.FavorCrates
    if not d then return Note(body, y, w, "Keine Kisten bekannt.") end
    local fav, favName = PT.FavorNow()
    if fav then y = Note(body, y, w, (favName or "Händlergunst") .. ": " .. fav .. " – so viel hast du gerade.") end
    local usable = PT.KnownUsable()
    local rows = {}
    for _, c in ipairs(d) do
        local mine = PT.Have(c[1])
        local b = PT.CrateBest(c, usable)
        rows[#rows + 1] = { c = c, b = b, own = mine or 0, per = b.cost and (b.cost / math.max(1, c[4])) or nil }
    end
    -- Kisten im Gepaeck zuerst, dann die guenstigste Gunst; ohne Preis zuletzt.
    table.sort(rows, function(a, b)
        if (a.own > 0) ~= (b.own > 0) then return a.own > 0 end
        if (a.per ~= nil) ~= (b.per ~= nil) then return a.per ~= nil end
        if a.per and b.per and a.per ~= b.per then return a.per < b.per end
        return a.c[1] < b.c[1]
    end)
    y = Head(body, y, w, "Günstigste Füllung", #rows .. " Kisten")
    for _, e in ipairs(rows) do
        local c, b = e.c, e.b
        local name = PRO.ItemName(c[1])
        local left = (e.own > 0 and (e.own .. "× im Gepäck · ") or "") .. name
        local right, hint
        if b.cost then
            local bid, cnt = b.bundle[1], b.bundle[2]
            right = Money(b.cost) .. " · " .. c[4] .. " Gunst"
            hint = "Füllung: " .. cnt .. "× " .. PRO.ItemName(bid)
                .. (b.have > 0 and ("\nDavon hast du schon " .. b.have .. " (alle Charaktere).") or "")
                .. (b.how and b.how ~= "vorrätig" and ("\nRest: " .. b.how) or "")
                .. "\nJe Gunst: " .. Money(math.floor(e.per + 0.5))
                .. "\nStufe: " .. (PT.CRATE_TIERS[c[2]] or c[2]) .. " · " .. (c[3] == "c" and "hergestellt" or "gesammelt")
            local alts = {}
            for _, x in ipairs(c[6]) do if x ~= b.bundle then alts[#alts + 1] = x[2] .. "× " .. PRO.ItemName(x[1]) end end
            if #alts > 0 then hint = hint .. "\nOder: " .. table.concat(alts, ", ") end
        else
            right = "unbekannt"
            hint = b.missing
        end
        y = Row(body, y, w, left, right, { item = c[1], hint = hint, tone = b.cost and nil or "textMuted" })
    end
    y = Note(body, y - 6, w, "Eine Kiste wird mit einer ihrer Füllungen gefüllt. Was du schon hast, zählt als bezahlt; der Rest zum günstigsten Weg – Händler, Auktionshaus oder selbst herstellen. "
        .. (d.SOURCE and d.SOURCE.label or "") .. ".")
    return PT.DrawFavorRecipes(body, y + 8, w, fav)
end

-- 1.0.14.4 (Wunsch: „Rezepte für die Händlerdevisen“): was die Gunst kaufen
-- kann, je eigenem herstellenden Beruf - noch nicht gelernt, nach Kosten.
-- Gelernt: nur was der Speicher sicher weiss (PRO.Learned true); unbekannt
-- bleibt in der Liste, nie als „gelernt“ geraten.
function PT.FavorRecipeList(key, m)
    local out = {}
    for _, r in ipairs(PRO.Recipes(key)) do
        if r.favor and PRO.Learned(r, m) ~= true then out[#out + 1] = r end
    end
    table.sort(out, function(a, b)
        if a.favor ~= b.favor then return a.favor < b.favor end
        if (a.learn or 0) ~= (b.learn or 0) then return (a.learn or 0) < (b.learn or 0) end
        return a.spell < b.spell
    end)
    return out
end

function PT.DrawFavorRecipes(body, y, w, fav)
    local skills, order = Skills()
    local m = PRO.Memory()
    local any = false
    for _, key in ipairs(order) do
        local list = PT.FavorRecipeList(key, m)
        if #list > 0 then
            any = true
            local sk = skills[key]
            local rank = sk and type(sk.rank) == "number" and sk.rank or nil
            y = Head(body, y, w, "Gegen Gunst · " .. PRO.ProfName(key), #list .. " Rezepte")
            for _, r in ipairs(list) do
                local tooLow = rank and r.learn and rank < r.learn
                local poor = fav and fav < r.favor
                local right = r.favor .. " Gunst" .. (r.learn and (" · ab " .. r.learn) or "")
                local hint = "Für " .. r.favor .. " Händlergunst beim Händler."
                    .. (tooLow and ("\nBraucht Fertigkeit " .. r.learn .. " (du hast " .. rank .. ").") or "")
                    .. (poor and ("\nDir fehlen noch " .. (r.favor - fav) .. " Gunst.") or "")
                    .. (PRO.Learned(r, m) == nil and "\nOb du es schon kannst, weiß WeintCodex erst nach einem Blick ins Berufsfenster." or "")
                y = Row(body, y, w, PRO.RecipeName(r), right, { recipe = r, hint = hint,
                    tone = (tooLow or poor) and "textMuted" or nil })
            end
        end
    end
    if not any and #order > 0 then
        y = Note(body, y, w, "Für deine Berufe kennt WeintCodex kein Rezept gegen Händlergunst, das du noch nicht hast.")
    end
    return y
end

function PT.DrawWatch(body, w)
    local y = 0
    local f = page
    f.Title:SetText("Merkliste")
    local watch = PT.Watch() or {}
    local witems = PT.WatchItems() or {}
    f.Action:SetText("Leeren")
    f.Action.run = function() local sd = SD() if sd then sd.profWatch, sd.profWatchItems = {}, {} end PT.selItem = nil PT.Draw("merkliste") end
    f.Action:SetShown(next(watch) ~= nil or next(witems) ~= nil)
    if next(watch) == nil and next(witems) == nil then
        return Note(body, y, w, "Noch nichts vorgemerkt. In den Details eines Rezepts, im Planer (Schritt oder Einkaufsliste) mit einem Klick hinzufügen.")
    end
    local list = {}
    for spell, n in pairs(watch) do
        local r = PT.RecipeBySpell(spell)
        if r then list[#list + 1] = { r = r, n = n } end
    end
    table.sort(list, function(a, b) return a.r.spell < b.r.spell end)
    if #list > 0 then
        y = Head(body, y, w, "Rezepte", #list .. "")
        for _, e in ipairs(list) do
            y = Row(body, y, w, PRO.RecipeName(e.r), PRO.ProfName(e.r.key),
                { recipe = e.r, hint = "Menge rechts eintippen (Enter), × nimmt es heraus. Linksklick: eins mehr · Rechtsklick: eins weniger",
                  editValue = e.n,
                  edit = function(n) PT.AddWatch(e.r.spell, n - (watch[e.r.spell] or 0)) PT.Draw("merkliste") end,
                  onClick = function(button)
                      PT.AddWatch(e.r.spell, button == "RightButton" and -1 or 1)
                      PT.Draw("merkliste")
                  end })
        end
    end
    y = y - 8
    local needs = PT.Needs()
    local cost, unknown = 0, 0
    for _, e in ipairs(needs) do
        if e.missing > 0 then
            if e.price then cost = cost + e.price * e.missing else unknown = unknown + 1 end
        end
    end
    y = Head(body, y, w, "Gegenstände", unknown > 0 and ("fehlt: ab " .. Money(cost)) or ("fehlt: " .. Money(cost)))
    for _, e in ipairs(needs) do
        local right = e.mine .. " / " .. e.need
        if e.others > 0 then right = right .. "  (+" .. e.others .. " Twinks)" end
        if e.missing > 0 then right = right .. "   " .. (e.price and Money(e.price * e.missing) or "Preis unbekannt") end
        y = Row(body, y, w, PRO.ItemName(e.id), right,
            { item = e.id, tone = e.missing > 0 and "textNormal" or "textDim", rightTone = e.missing > 0 and "dangerBright" or "successBright",
              editValue = witems[e.id],
              edit = witems[e.id] and function(n) PT.AddWatchItem(e.id, n - (witems[e.id] or 0)) PT.Draw("merkliste") end or nil,
              onClick = function(button)
                  if button == "RightButton" and witems[e.id] then
                      PT.AddWatchItem(e.id, -witems[e.id])
                      PT.Draw("merkliste")
                      return
                  end
                  PT.SelectItem(e.id)
              end })
    end
    y = Note(body, y - 6, w, "Klick auf einen Gegenstand: Preis, Preisverlauf und Fundorte rechts. Menge eintippen und Enter ändert sie, × nimmt sie heraus. Gezählt: Taschen und Bank dieses Charakters; was deine anderen Charaktere haben, steht in Klammern (Bestand aller Charaktere muss dafür an sein).")
    return y
end

-- Detailbereich eines Gegenstands: Auktionspreis, Verlauf, Fundorte.
local chart
local function Chart(parent, width, hist)
    if not chart then
        chart = CreateFrame("Frame", nil, parent)
        chart.bars, chart.labels = {}, {}
        for i = 1, 7 do
            chart.bars[i] = chart:CreateTexture(nil, "ARTWORK")
            chart.labels[i] = WeintCodex.Label(chart, "", { size = 9, color = "textDim", justify = "CENTER" })
        end
    end
    chart:SetParent(parent)
    chart:SetSize(width, 80)
    local AP = WeintCodex.UIAuctionPrices
    local today = AP and AP.Day and AP.Day() or 0
    local byDay, max = {}, 0
    for _, e in ipairs(hist) do byDay[e[1]] = e[2] if e[2] > max then max = e[2] end end
    local bw = math.floor((width - 6 * 6) / 7)
    for i = 1, 7 do
        local d = today - 7 + i
        local v = byDay[d]
        local b, l = chart.bars[i], chart.labels[i]
        local h = (v and max > 0) and math.max(3, math.floor(56 * v / max)) or 2
        b:ClearAllPoints()
        b:SetPoint("BOTTOMLEFT", chart, "BOTTOMLEFT", (i - 1) * (bw + 6), 16)
        b:SetSize(bw, h)
        local c = v and C.accent or C.surface3
        b:SetColorTexture(c[1], c[2], c[3], v and 0.9 or 0.6)
        l:ClearAllPoints()
        l:SetPoint("TOP", b, "BOTTOM", 0, -3)
        l:SetText(i == 7 and "heute" or ("-" .. (7 - i)))
    end
    chart:Show()
    return chart
end

-- Haendlerliste mit Karte: eine Zeile je Haendler, alle auf der Karte des
-- gewaehlten; Maus ueber eine Zeile laesst ihren Punkt pulsieren.
local vblock
function PT.VendorBlock(parent, width, vs)
    local BP = WeintCodex.BooksPage
    local QM = WeintCodex.QuestMap
    if not vblock then
        vblock = CreateFrame("Frame", nil, parent)
        vblock.rows, vblock.pins = {}, {}
    end
    local f = vblock
    f:SetParent(parent)
    f:SetWidth(width)
    for _, r in ipairs(f.rows) do r:Hide() end
    for _, p in ipairs(f.pins) do p:Hide() end
    local y = 0
    local sel = vs[PT.selVendor] or vs[1]
    local function pinFor(i)
        local p = f.pins[i]
        if not p then
            p = CreateFrame("Frame", nil, f)
            p:SetSize(14, 14)
            p.dot = p:CreateTexture(nil, "OVERLAY")
            p.dot:SetAllPoints(p)
            p.dot:SetTexture("Interface\\AddOns\\WeintCodex\\media\\ui\\disc")
            if p.CreateAnimationGroup then
                local ag = p:CreateAnimationGroup()
                local sc = ag:CreateAnimation("Scale")
                if sc and sc.SetScale then
                    sc:SetScale(1.8, 1.8) sc:SetDuration(0.45)
                    ag:SetLooping("BOUNCE")
                    p.anim = ag
                end
            end
            f.pins[i] = p
        end
        return p
    end
    for i, v in ipairs(vs) do
        local r = f.rows[i]
        if not r then
            r = CreateFrame("Button", nil, f)
            r:SetHeight(34)
            r.sel = r:CreateTexture(nil, "BACKGROUND")
            r.sel:SetAllPoints(r)
            r.sel:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.16)
            local hl = r:CreateTexture(nil, "HIGHLIGHT")
            hl:SetAllPoints(r)
            hl:SetColorTexture(1, 1, 1, 0.06)
            r.a = WeintCodex.Label(r, "", { size = 11, color = "textBright" })
            r.a:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -3)
            r.a:SetPoint("RIGHT", r, "RIGHT", -6, 0)
            r.a:SetWordWrap(false)
            r.b = WeintCodex.Label(r, "", { size = 10, color = "textMuted" })
            r.b:SetPoint("TOPLEFT", r.a, "BOTTOMLEFT", 0, -2)
            r:SetScript("OnEnter", function(self)
                local p = self.pin
                if p and p:IsShown() and p.anim then p.anim:Play() end
            end)
            r:SetScript("OnLeave", function(self)
                local p = self.pin
                if p and p.anim then p.anim:Stop() end
            end)
            r:SetScript("OnClick", function(self)
                PT.selVendor = self.index
                PT.Draw("merkliste")
            end)
            f.rows[i] = r
        end
        r.index = i
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -y)
        r:SetWidth(width)
        local zone = v.m and QM and QM.MapName and QM.MapName(v.m)
        r.a:SetText(v.n .. (v.t and (" <" .. v.t .. ">") or "") .. (v.s and WeintCodex.ColorText("textDim", "  · von " .. (v.by or "der Gilde")) or ""))
        r.b:SetText((zone or "Ort unbekannt") .. (v.x and string.format(" (%.0f, %.0f)", v.x * 100, v.y * 100) or "")
            .. (v.p and ("  ·  " .. Money(v.p) .. ((v.q and v.q > 1) and (" für " .. v.q) or "")) or ""))
        r.sel:SetShown(v == sel)
        r.pin = nil
        r:Show()
        y = y + 36
    end
    if sel and sel.m and sel.x and BP and BP.MapWidget then
        local w = BP.MapWidget(f, width)
        w:ClearAllPoints()
        w:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -(y + 4))
        BP.PaintMap(w, sel.m, sel.x, sel.y)
        w.ring:Hide()
        w.dot:Hide()
        local W, H = Plain(w:GetWidth()) or width, Plain(w:GetHeight()) or 0
        for i, v in ipairs(vs) do
            if v.m == sel.m and v.x then
                local p = pinFor(i)
                p:SetParent(w)
                p:SetFrameLevel((w:GetFrameLevel() or 1) + 3)
                p:ClearAllPoints()
                p:SetPoint("CENTER", w, "TOPLEFT", W * v.x, -H * v.y)
                local c = (v == sel) and C.gold or C.textBright
                p.dot:SetVertexColor(c[1], c[2], c[3], 1)
                p:Show()
                BP.mapExtra[#BP.mapExtra + 1] = p
                f.rows[i].pin = p
            end
        end
        y = y + 4 + H
    end
    f:SetHeight(math.max(1, y))
    f:Show()
    PT.vendorShown = #vs
    return f
end

function PT.ItemBlocks(id)
    local blocks = { { type = "header", text = PRO.ItemName(id) } }
    local rows = {}
    local mine, others = PT.Have(id)
    rows[#rows + 1] = { label = "Du hast", value = tostring(mine) }
    if others > 0 then rows[#rows + 1] = { label = "Twinks", value = tostring(others) } end
    local AP = WeintCodex.UIAuctionPrices
    local f = AP and AP.Lookup and AP.Lookup(id)
    if f and type(f.price) == "number" then
        rows[#rows + 1] = { label = "Auktionshaus", value = Money(f.price) }
        if AP.AgeText then rows[#rows + 1] = { label = "Gesehen", value = AP.AgeText(f.day) } end
    else
        rows[#rows + 1] = { label = "Auktionshaus", value = "nie gesehen" }
    end
    blocks[#blocks + 1] = { type = "rows", rows = rows }
    local hist = AP and AP.History and AP.History(id) or {}
    blocks[#blocks + 1] = { type = "divider" }
    blocks[#blocks + 1] = { type = "header", text = "Preis der letzten 7 Tage" }
    if #hist >= 1 then
        blocks[#blocks + 1] = { type = "custom", create = function(parent, width) return Chart(parent, width, hist) end }
        local lo, hi = math.huge, 0
        for _, e in ipairs(hist) do lo = math.min(lo, e[2]) hi = math.max(hi, e[2]) end
        blocks[#blocks + 1] = { type = "text", text = "Niedrigster Preis je Tag, an dem du gescannt hast: " .. Money(lo) .. " bis " .. Money(hi) .. ". Leere Tage: kein Scan." }
    else
        blocks[#blocks + 1] = { type = "text", text = "Noch kein Verlauf – er entsteht mit jedem Scan im Auktionshaus (ab dieser Fassung)." }
    end
    -- Fundorte: Haendler, eigene Sammelstellen, Dungeonbeute aus dem Bestand.
    blocks[#blocks + 1] = { type = "divider" }
    blocks[#blocks + 1] = { type = "header", text = "Wo finde ich das?" }
    local any = false
    local QM0 = WeintCodex.QuestMap
    local BP0 = WeintCodex.BooksPage
    local vs = PT.Vendors(id)
    if vs[1] then
        any = true
        -- 6.138.0.0 (Beta-Test: "beide Haendler auf die Karte, Maus drueber
        -- pulsiert, Klick waehlt fuer den Questpfeil").
        if not (PT.selVendor and vs[PT.selVendor] and PT.selVendorItem == id) then PT.selVendor, PT.selVendorItem = 1, id end
        blocks[#blocks + 1] = { type = "text", text = "Beim Händler – gesehen von dir oder der Gilde (Maus drüber: auf der Karte, Klick: wählen):" }
        blocks[#blocks + 1] = { type = "custom", create = function(parent, width) return PT.VendorBlock(parent, width, vs) end }
        local v = vs[PT.selVendor]
        local QA = WeintCodex.UIQuestArrow
        if v.m and v.x and QA and QA.SetCustom and BP0 and BP0.Pill then
            blocks[#blocks + 1] = { type = "custom", create = function(parent, width)
                if not PT.vendorBtn then PT.vendorBtn = BP0.Pill(parent, "Questpfeil hierhin", { height = 30, size = 12, primary = true }) end
                local b = PT.vendorBtn
                b:SetParent(parent)
                b:SetWidth(width)
                b.label:SetText("Questpfeil zu " .. v.n)
                b:SetScript("OnClick", function() QA.SetCustom({ map = v.m, x = v.x, y = v.y, title = v.n }) end)
                b:Paint(false)
                return b
            end }
        end
    end
    local GA = WeintCodex.UIGatherAtlas
    local where = GA and GA.WhereItem and GA.WhereItem(id) or {}
    local QM = WeintCodex.QuestMap
    local BP = WeintCodex.BooksPage
    if where[1] then
        any = true
        local lines = {}
        for i, e in ipairs(where) do
            if i > 4 then break end
            lines[#lines + 1] = ((QM and QM.MapName and QM.MapName(e.mapID)) or ("Karte " .. e.mapID)) .. ": " .. e.count .. " Fundstellen"
        end
        blocks[#blocks + 1] = { type = "card", lines = lines }
        local e = where[1]
        if BP and BP.MapWidget and not (vs[1] and vs[1].m) then
            blocks[#blocks + 1] = { type = "custom", create = function(parent, width)
                local wdg = BP.MapWidget(parent, width)
                BP.PaintMap(wdg, e.mapID, e.x, e.y)
                return wdg
            end }
        end
        blocks[#blocks + 1] = { type = "text", text = "Aus deinem Sammel-Atlas: Stellen, an denen du (oder deine Gilde) das gesammelt hast." }
    end
    local LB = WeintCodex.LootBook
    if LB and LB.SourceOf then
        local n, bi = LB.SourceOf(id)
        if n then
            any = true
            local inst = LB.Instance(n)
            local b = LB.Bosses(n)[bi]
            blocks[#blocks + 1] = { type = "text", text = "Beute: " .. LB.InstanceName(inst) .. (b and (" – " .. LB.BossName(b)) or "") .. " (aus Classic)." }
        end
    end
    if not any then
        blocks[#blocks + 1] = { type = "text", text = "Kein Fundort im Bestand. Sammelst du es selbst, merkt sich der Sammel-Atlas die Stellen; Stoff und Fleisch fallen von Gegnern – wo genau, weiß WeintCodex nicht." }
    end
    return blocks
end

function PT.SelectItem(id)
    PT.selItem = id
    PT.Draw("merkliste")
end

function PT.DrawCooldowns(body, w)
    local y = 0
    local f = page
    f.Title:SetText("Abklingzeiten")
    f.Action:Hide()
    PT.CheckCooldowns()
    local s = PT.CDStore()
    local sd = SD()
    local any = false
    if s then
        local chars = {}
        for char in pairs(s.chars) do chars[#chars + 1] = char end
        table.sort(chars)
        for _, char in ipairs(chars) do
            local m = sd and sd.professions and sd.professions[char]
            local list = {}
            for spell, at in pairs(s.chars[char]) do
                local r = PT.RecipeBySpell(spell)
                if r and (not m or not m.known or m.known[spell]) then list[#list + 1] = { r = r, at = at } end
            end
            if #list > 0 then
                any = true
                table.sort(list, function(a, b) return a.at < b.at end)
                y = Head(body, y, w, char:match("^([^-]+)") or char, "")
                for _, e in ipairs(list) do
                    local left = PT.Remaining(e.at)
                    y = Row(body, y, w, PRO.RecipeName(e.r), left and ("noch " .. left) or "bereit",
                        { recipe = e.r, rightTone = left and "textMuted" or "successBright" })
                end
                y = y - 8
            end
        end
    end
    if not any then
        y = Note(body, y, w, "Noch keine Abklingzeit gesehen. Sobald du ein Rezept mit Abklingzeit herstellst (etwa Transmutieren oder Mondstoff), merkt sich WeintCodex sie – und zeigt sie hier für alle deine Charaktere.")
    end
    return y
end

-- Angel-Logbuch (1.3.0.0): je Gebiet Wuerfe, Faenge und was dabei war.
function PT.DrawFishing(body, w)
    local y = 0
    local f = page
    local FL = WeintCodex.FishLog
    f.Title:SetText("Angel-Logbuch")
    local zones = FL and FL.Zones() or {}
    if #zones > 0 then
        f.Action:SetText("Logbuch leeren")
        f.Action.run = function()
            -- Zweiter Klick binnen weniger Sekunden bestaetigt.
            local now = _G.GetTime and Plain(_G.GetTime()) or 0
            if PT.clearAsk and now - PT.clearAsk < 4 then
                PT.clearAsk = nil
                FL.Clear()
            else
                PT.clearAsk = now
                f.Action:SetText("Wirklich leeren?")
                return
            end
            PT.Draw("angeln")
        end
        f.Action:Show()
    else
        f.Action:Hide()
    end
    if #zones == 0 then
        return Note(body, y, w, "Noch nichts geangelt. Sobald du die Angel auswirfst, merkt sich WeintCodex je Gebiet, wie oft du geworfen hast und was am Haken war. Tipp: Angeln mit einer Taste findest du im Komfort unter „Sammeln“.")
    end
    for _, z in ipairs(zones) do
        y = Head(body, y, w, z.name, FL.ZoneLine(z))
        if #z.items == 0 then
            y = Note(body, y, w, "Noch kein Fang in diesem Gebiet.")
        end
        for i, it in ipairs(z.items) do
            if i > FL.MAX_ROWS then
                y = Note(body, y, w, "… und " .. (#z.items - FL.MAX_ROWS) .. " weitere.")
                break
            end
            local share = z.total > 0 and string.format("%d × · %d %%", it.qty, math.floor(it.qty / z.total * 100 + 0.5)) or (it.qty .. " ×")
            y = Row(body, y, w, PRO.ItemName(it.id), share, { item = it.id })
        end
        y = y - 8
    end
    return y
end

-- Die Seite "Berufe" mit diesem Werkzeug (nil = Rezepte).
function PT.Show(key)
    PRO.view = key
    PRO.Show()
end

-- Umschalter unter dem Kopf beider Seiten. Die Spalte links ist voll (der
-- Prueflauf haelt sie gegen 780 px), deshalb stehen die Werkzeuge hier.
PT.BAR_H = 46
PT.BAR_ITEMS = { { key = "rezepte", text = "Rezepte" } }
for _, t in ipairs(PT.TOOLS) do PT.BAR_ITEMS[#PT.BAR_ITEMS + 1] = { key = t.key, text = t.label } end
-- 1.4.0.0: die Leiste bricht um, wenn sie nicht passt (sieben Eintraege;
-- schon sechs liefen bei kleinem Fenster mit Detailbereich ueber den Rand).
-- Sie liegt in einem Halter, an dessen Unterkante die Karten haengen - eine
-- zweite Zeile schiebt sie mit nach unten (PT.FitBar vor jedem Zeichnen).
local function BuildBar(f, sel, maxW)
    local bar = WeintCodex.CreateSegmentedControl(f.BarHolder, { items = PT.BAR_ITEMS, selected = sel, backdrop = "bgDark",
        maxWidth = maxW, onSelect = function(key) PT.Show(key ~= "rezepte" and key or nil) end })
    bar:SetPoint("TOPLEFT", f.BarHolder, "TOPLEFT", 0, 0)
    bar._maxW, bar._sel = maxW, sel
    local sel0 = bar.Select
    bar.Select = function(self, i) self._sel = i return sel0(self, i) end
    f.BarHolder:SetHeight((Plain(bar:GetHeight()) or 38) + (PT.BAR_H - 38))
    f.ToolBar = bar
    return bar
end

function PT.AttachBar(f, active)
    local sel = 1
    for i, it in ipairs(PT.BAR_ITEMS) do if it.key == active then sel = i end end
    local holder = CreateFrame("Frame", nil, f)
    holder:SetPoint("TOPLEFT", f, "TOPLEFT", WeintCodex.Metrics.PAD_X, -(WeintCodex.Metrics.PAD_Y + 84))
    holder:SetSize(1, PT.BAR_H)
    f.BarHolder = holder
    local bar = BuildBar(f, sel, nil)
    f.BarNatural = Plain(bar:GetWidth())
    return bar
end

-- Passt die Leiste in die Breite der Seite? Sonst neu, umgebrochen.
function PT.FitBar(f)
    local bar = f and f.ToolBar
    -- Die Seite fuellt den Inhaltsbereich - seine Breite zaehlt (sie
    -- schrumpft mit dem Detailbereich).
    local w = Plain(WeintCodex.ContentPanel:GetWidth())
    if not (bar and f.BarHolder and type(w) == "number" and w > 0) then return end
    local avail = math.floor(w - 2 * WeintCodex.Metrics.PAD_X)
    local want = (type(f.BarNatural) == "number" and f.BarNatural > avail) and avail or nil
    if bar._maxW == want then return end
    bar:Hide()
    BuildBar(f, bar._sel or 1, want)
end

PT.view = nil
function PT.Draw(key)
    PT.view = key
    PRO.view = key
    local cp = WeintCodex.ContentPanel
    -- 1.0.8.0 (Meldung: "im Suchfeld der Gilde ersetzt jeder neue Buchstabe
    -- den alten"): die eigene Seite nicht kurz verstecken - ein verstecktes
    -- Suchfeld verliert den Fokus, und beim Zurueckholen markiert die Vorlage
    -- (InputBoxTemplate) den ganzen Text; der naechste Buchstabe ersetzte ihn.
    for _, child in pairs({ cp:GetChildren() }) do
        if child ~= page then child:Hide() end
    end
    local f = BuildPage()
    f:Show()
    local label = key
    for _, t in ipairs(PT.TOOLS) do if t.key == key then label = t.label end end
    WeintCodex.SetBreadcrumb("Berufe", label)
    if f.Head and f.Head.Title then f.Head.Title:SetText("Berufe · " .. label) end
    if f.Head and f.Head.Sub and SUBS[key] then f.Head.Sub:SetText(SUBS[key]) end
    local nav = WeintCodex.Navigation
    if nav and nav.ClearInspector then nav.ClearInspector() end
    -- 6.134.0.1 (Beta-Test: "das ueberlappt"): erst der Detailbereich, dann
    -- messen - er macht die Karte schmaler.
    if key == "merkliste" and PT.selItem and nav and nav.SetInspector then
        nav.SetInspector(PT.ItemBlocks(PT.selItem))
    end
    if key == "gilde" and PT.bookSel and PRO.RecipeInspector and nav and nav.SetInspector then
        nav.SetInspector(PRO.RecipeInspector(PT.bookSel))
    end
    PT.FitBar(f)
    for i, it in ipairs(PT.BAR_ITEMS) do if it.key == key and f.ToolBar then f.ToolBar:Select(i) end end
    local cw = (Plain(f.Card:GetWidth()) or 640) - 40
    local ch = (Plain(f.Card:GetHeight()) or 360) - 62
    f.Scroll:SetSize(cw, math.max(60, ch))
    f.Body:SetWidth(cw - 10)
    ResetPools()
    local w = cw - 14
    local y
    if key == "planer" then y = PT.DrawPlanner(f.Body, w)
    elseif key == "merkliste" then y = PT.DrawWatch(f.Body, w)
    elseif key == "cooldowns" then y = PT.DrawCooldowns(f.Body, w)
    elseif key == "angeln" then y = PT.DrawFishing(f.Body, w)
    elseif key == "gewinn" then y = PT.DrawProfit(f.Body, w)
    elseif key == "kisten" then y = PT.DrawCrates(f.Body, w)
    else y = PT.DrawGuild(f.Body, w) end
    f.Body:SetHeight(math.max(1, -(y or 0)))
    PT.lastDraw = { key = key, rows = used.row }
end

-- Bloecke fuer die Details eines Rezepts (modules/professions.lua).
function PT.RecipeBlocks(r, blocks)
    local text = PT.CraftersText(r.spell, 8)
    blocks[#blocks + 1] = { type = "divider" }
    blocks[#blocks + 1] = { type = "header", text = "Wer es kann" }
    blocks[#blocks + 1] = { type = "text", text = text or "Niemand bekannt – weder deine Charaktere noch die Gilde." }
    local BP = WeintCodex.BooksPage
    if BP and BP.Pill then
        blocks[#blocks + 1] = { type = "custom", create = function(parent, width)
            if not PT.watchBtn then PT.watchBtn = BP.Pill(parent, "Auf die Merkliste", { height = 32, size = 12 }) end
            local b = PT.watchBtn
            b:SetParent(parent)
            b:SetWidth(width)
            b:SetScript("OnClick", function()
                PT.AddWatch(r.spell, 1)
                local n = (PT.Watch() or {})[r.spell] or 0
                print(WeintCodex.AC .. "[WeintCodex]|r " .. PRO.RecipeName(r) .. " auf der Merkliste (" .. n .. "×).")
            end)
            b:Paint(false)
            return b
        end }
    end
end

--------------------------------------------------
-- Ereignisse
--------------------------------------------------

local sender = CreateFrame("Frame")
sender:Hide()
PT.sender = sender
local acc = 0
sender:SetScript("OnUpdate", WeintCodex.Measured("Berufe-Werkzeuge", function(self, el)
    acc = acc + el
    if acc < 0.25 then return end
    acc = 0
    if PT.SendNext(_G.GetTime and _G.GetTime() or 0) then self:Hide() end
end))

function PT.ApplyShare()
    local cc = _G.C_ChatInfo
    if PT.Sharing() then
        if cc and cc.RegisterAddonMessagePrefix then pcall(cc.RegisterAddonMessagePrefix, PT.PREFIX) end
    else
        for i = #queue, 1, -1 do queue[i] = nil end
    end
end

local ev = CreateFrame("Frame")
PT.events = ev
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "CHAT_MSG_ADDON", "UNIT_SPELLCAST_SUCCEEDED", "TRADE_SKILL_SHOW", "CRAFT_SHOW" }) do
    pcall(ev.RegisterEvent, ev, e)
end
local started = false
local shareQueued = false
ev:SetScript("OnEvent", WeintCodex.Measured("Berufe-Werkzeuge", function(_, event, a, b, c, d)
    if event == "CHAT_MSG_ADDON" then
        PT.OnAddonMessage(a, b, c, d)
    elseif event == "PLAYER_ENTERING_WORLD" then
        if started then return end
        started = true
        -- 1.0.8.26 (/wcui speicher: "Berufe-Werkzeuge" 40 ms in einem
        -- Aufruf): das Verzeichnis Zauber -> Beruf entstand beim ersten
        -- eigenen Zauber nach dem Anmelden - oft im Kampf. Jetzt hier, unter
        -- dem Ladebildschirm.
        pcall(PRO.SpellIndex)
        PT.ApplyShare()
        PT.HookTooltips()
        PT.Prune()
        if _G.C_Timer and _G.C_Timer.After then
            _G.C_Timer.After(10, function() PT.CheckCooldowns() end)
            _G.C_Timer.After(60, function()
                if not (PT.Sharing() and _G.IsInGuild and Plain(_G.IsInGuild())) then return end
                PT.QueueOwn()
                PT.QueueOwnVendors()
                local cc = _G.C_ChatInfo
                if cc and cc.SendAddonMessage then queue[#queue + 1] = "Q" sender:Show() end
            end)
        end
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        local spell = Plain(c)
        if a ~= "player" or type(spell) ~= "number" or not PRO.SpellIndex()[spell] then return end
        if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(1, function() PT.CheckCooldowns(spell) end) end
    elseif event == "TRADE_SKILL_SHOW" or event == "CRAFT_SHOW" then
        -- Nach dem Lesen des Berufsfensters die eigenen Rezepte neu teilen
        -- (gebuendelt, hoechstens alle 10 Minuten).
        if shareQueued or Now() - lastQueued < PT.ANSWER_EVERY then return end
        shareQueued = true
        if _G.C_Timer and _G.C_Timer.After then
            _G.C_Timer.After(30, function() shareQueued = false PT.QueueOwn() PT.CheckCooldowns() end)
        end
    end
end))

--------------------------------------------------
-- Weg am Berufsfenster
--------------------------------------------------
-- 6.132.0.0 (Beta-Test: "am Berufsfenster selbst den Weg, was man am besten
-- skillen soll"): neben dem Berufsfenster des Spiels derselbe Plan wie auf
-- der Codex-Seite, fuer den offenen Beruf. Eigene Flaeche, nichts im
-- Fenster des Spiels geaendert; per Knopf ein- und ausklappbar.

PT.SIDE_ROWS = 14
local side

-- Welcher Beruf ist offen? Erst der Client, sonst der letzte Lesedurchgang.
function PT.OpenProfession()
    local ts = _G.C_TradeSkillUI
    if ts and ts.GetBaseProfessionInfo then
        local ok, info = pcall(ts.GetBaseProfessionInfo)
        if ok and type(info) == "table" then
            local id = Plain(info.professionID)
            for _, p in ipairs(P and P.PROFS or {}) do
                if p.line == id then return p.key end
            end
            local key = PRO.KeyByName(Plain(info.professionName))
            if key then return key end
        end
    end
    if _G.GetTradeSkillLine then
        local ok, name = pcall(_G.GetTradeSkillLine)
        local key = ok and PRO.KeyByName(Plain(name)) or nil
        if key then return key end
    end
    local seen = PRO.lastScan and PRO.lastScan.professions
    if seen then for k in pairs(seen) do return k end end
    return nil
end

-- 6.144.1.0 (Beta-Test: "beim naechsten Oeffnen wieder da"): × blendet nur
-- bis zum Schliessen des Berufsfensters aus, nicht dauerhaft.
PT.sideClosed = false
-- 1.1.11.4 (Wunsch eines Spielers: "wenn man in einem Beruf auf 300 ist,
-- braucht der Skillweg nicht mehr eingeblendet zu werden"): ist der offene
-- Beruf ausgelernt (hoechste Stufe von PRO.RANK_CAP), bleibt der Planer zu;
-- der Knopf "Skill-Weg" oeffnet ihn bis zum Schliessen des Fensters.
-- Fertigkeit unbekannt = nicht ausgelernt (der Planer kommt wie bisher).
PT.sideOpened = false
function PT.Maxed(key)
    key = key or PT.OpenProfession()
    local s = key and PRO.Skills()[key]
    local top = PRO.RANK_CAP and PRO.RANK_CAP[#PRO.RANK_CAP]
    return type(s) == "table" and type(s.rank) == "number" and type(top) == "number" and s.rank >= top or false
end
local function SideHidden()
    if PT.sideClosed then return true end
    if PT.sideOpened then return false end
    return PT.Maxed()
end
PT.SideHidden = SideHidden

local function BuildSide(host)
    if side then return side end
    local f = CreateFrame("Frame", nil, host)
    f:SetWidth(300)
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(f)
    local c = C.bgDark or C.surface1
    bg:SetColorTexture(c[1], c[2], c[3], 0.94)
    -- 6.132.0.1: in der Optik der Oberflaeche (Transparent, Holz ...).
    local K = WeintCodex.UIKit
    if K and K.LookFill and K.Border then
        pcall(K.LookFill, bg, 0.94, K.Border(f, 1, 0, 0, 0, 1, "BORDER"))
    end
    f.title = WeintCodex.Label(f, "", { size = 13, color = "textBright", font = WeintCodex.Fonts.sansSemi })
    f.title:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -12)
    f.title:SetPoint("RIGHT", f, "RIGHT", -14, 0)
    f.rows = {}
    for i = 1, PT.SIDE_ROWS do
        local r = CreateFrame("Button", nil, f)
        r:SetHeight(20)
        r:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -36 - (i - 1) * 21)
        r:SetPoint("RIGHT", f, "RIGHT", -14, 0)
        r.right = WeintCodex.Label(r, "", { size = 11, justify = "RIGHT", font = WeintCodex.Fonts.mono })
        r.right:SetPoint("RIGHT", r, "RIGHT", 0, 0)
        r.left = WeintCodex.Label(r, "", { size = 11 })
        r.left:SetPoint("LEFT", r, "LEFT", 0, 0)
        r.left:SetPoint("RIGHT", r.right, "LEFT", -6, 0)
        r.left:SetWordWrap(false)
        r:SetScript("OnEnter", function(self)
            local gt = _G.GameTooltip
            if not (gt and self.hint) then return end
            gt:SetOwner(self, "ANCHOR_RIGHT")
            if self.spell and gt.SetSpellByID then pcall(gt.SetSpellByID, gt, self.spell) end
            gt:AddLine(self.hint, C.textMuted[1], C.textMuted[2], C.textMuted[3], true)
            gt:Show()
        end)
        r:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
        f.rows[i] = r
    end
    f.note = WeintCodex.Paragraph(f, "", { size = 10, color = "textDim" })
    f.note:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 14, 12)
    f.note:SetWidth(272)
    f.close = WeintCodex.CreateButton(f, { kind = "ghost", text = "×", height = 20, size = 13, padding = 10, radius = 0,
        onClick = function() PT.sideClosed = true PT.RefreshSide() end })
    f.close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, -8)
    -- Knopf am Fenster des Spiels, um den Weg wieder zu zeigen.
    f.open = WeintCodex.CreateButton(host, { kind = "ghost", text = "Skill-Weg", height = 22, size = 11, padding = 14, radius = 0,
        onClick = function() PT.sideClosed, PT.sideOpened = false, true PT.RefreshSide() end })
    f.open:SetPoint("BOTTOMRIGHT", host, "TOPRIGHT", 0, 4)
    f._host = host
    side = f
    PT.side = f
    return f
end

local TONES = { orange = "skillOrange", yellow = "skillYellow", green = "skillGreen" }

function PT.FillSide(f, key)
    for _, r in ipairs(f.rows) do r:Hide() end
    local skills = PRO.Skills()
    local s = key and skills[key]
    if not s then
        f.title:SetText("Skill-Weg")
        f.note:SetText("Welcher Beruf offen ist, sagt das Spiel noch nicht – einmal blättern oder neu öffnen.")
        return false
    end
    local target, cap = PT.Goal(key, s)
    f.title:SetText(PRO.ProfName(key) .. " · " .. s.rank .. " → " .. target)
    if s.rank >= target then
        f.note:SetText("Nichts mehr zu planen.")
        return true
    end
    local plan = PT.Plan(key, s.rank, target, cap)
    local lines = PT.PlanLines(plan)
    local n = 0
    for _, l in ipairs(lines) do
        if n >= PT.SIDE_ROWS then break end
        n = n + 1
        local r = f.rows[n]
        r.left:SetText(l.left)
        local c = C[l.tone or "textNormal"] or C.textNormal
        r.left:SetTextColor(c[1], c[2], c[3])
        r.right:SetText(l.right)
        r.spell = l.recipe and l.recipe.spell or nil
        local hint = l.hint
        if l.crafts then
            local need = {}
            for _, e in ipairs(l.recipe.reagents) do need[#need + 1] = (e[2] * l.crafts) .. "× " .. PRO.ItemName(e[1]) end
            hint = hint .. "\nBraucht: " .. table.concat(need, ", ")
        end
        r.hint = hint
        r:Show()
    end
    plan.steps = lines
    local more = #plan.steps - n
    local note = more > 0 and (more .. " weitere Schritte auf der Codex-Seite „Berufe“ → Planer.") or ""
    if plan.gap then
        note = note .. (note ~= "" and " " or "") .. "Ab " .. plan.gap .. " ist jedes deiner Rezepte grau – neues Rezept beim Lehrer oder Händler holen."
    elseif n == 0 then
        note = "Kein Rezept bringt gerade Punkte."
    end
    f.note:SetText(note ~= "" and note or "Orange: sicher ein Punkt. Gelb: meist. Grün: Glückssache.")
    return true
end

-- 6.132.0.1 (Beta-Test: "die Liste muss rechts neben die Unterpunkte"):
-- rechts neben allem, was am Fenster heraussteht (Reiter der Berufe).
PT.TAB_W = 58
function PT.PlaceSide(f, host)
    local right = Plain(host:GetRight())
    local extra = 0
    if type(right) == "number" and host.GetChildren then
        for _, ch in ipairs({ host:GetChildren() }) do
            if ch ~= f and ch ~= f.open and ch.IsShown and ch:IsShown() and ch.GetRight then
                local r = Plain(ch:GetRight())
                if type(r) == "number" and r - right > extra and r - right < 150 then extra = r - right end
            end
        end
    end
    -- Haengen die Reiter nicht am Fenster, Platz fuer sie lassen (im Bild ~56 px).
    if extra < PT.TAB_W then extra = PT.TAB_W end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", host, "TOPRIGHT", extra + 6, 0)
    f:SetPoint("BOTTOMLEFT", host, "BOTTOMRIGHT", extra + 6, 0)
    PT.sideOffset = extra + 6
end

-- 1.10.27.0 (Beta-Test: "Planer weggeklickt, taucht nicht mehr auf"):
-- Zuruecksetzen hing allein an TRADE_SKILL_SHOW/CLOSE. Jetzt zusaetzlich am
-- Fenster selbst (OnShow/OnHide), und der Planer zieht mit, falls das
-- Berufsfenster des Spiels erst spaeter entsteht (ProfessionsFrame laedt
-- bei Bedarf) - vorher blieb er am ersten, nie gezeigten Fenster haengen.
local hooked = {}
function PT.HookHost(host)
    if hooked[host] or not host.HookScript then return end
    hooked[host] = true
    host:HookScript("OnShow", function()
        PT.sideClosed, PT.sideOpened = false, false
        PT.RefreshSide()
    end)
    host:HookScript("OnHide", function() PT.sideClosed, PT.sideOpened = false, false end)
end

function PT.RefreshSide()
    local host = _G.ProfessionsFrame or _G.TradeSkillFrame
    if type(host) ~= "table" or not host.IsShown then return end
    PT.HookHost(host)
    local f = BuildSide(host)
    if f._host ~= host then
        f:SetParent(host)
        f.open:SetParent(host)
        f.open:ClearAllPoints()
        f.open:SetPoint("BOTTOMRIGHT", host, "TOPRIGHT", 0, 4)
        f._host = host
    end
    PT.PlaceSide(f, host)
    -- Der Knopf zum Wiederoeffnen steht dort, wo der Planer stand - oben
    -- ueber dem Fenster lag er oft unter anderen Rahmen.
    f.open:ClearAllPoints()
    f.open:SetPoint("TOPLEFT", host, "TOPRIGHT", PT.sideOffset or 6, 0)
    -- Das Buch eines anderen hat keinen Skill-Weg fuer dich (1.1.41.3).
    if PRO.Foreign() then f.open:Hide() f:Hide() return end
    local hidden = SideHidden()
    f.open:SetShown(hidden and host:IsShown())
    if hidden or not host:IsShown() then f:Hide() return end
    f:Show()
    PT.FillSide(f, PT.OpenProfession())
end

do
    local sev = CreateFrame("Frame")
    for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "SKILL_LINES_CHANGED" }) do
        pcall(sev.RegisterEvent, sev, e)
    end
    local queued = false
    pcall(sev.RegisterEvent, sev, "TRADE_SKILL_CLOSE")
    sev:SetScript("OnEvent", WeintCodex.Measured("Berufe-Werkzeuge", function(_, event)
        if event == "TRADE_SKILL_CLOSE" or event == "TRADE_SKILL_SHOW" then
            if event == "TRADE_SKILL_CLOSE" then PT.sideClosed, PT.sideOpened = false, false return end
            PT.sideClosed, PT.sideOpened = false, false
        end
        if queued then return end
        queued = true
        local function run() queued = false PT.RefreshSide() end
        if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0.5, run) else run() end
    end))
end

--------------------------------------------------
-- Merkliste beim Haendler
--------------------------------------------------
-- 6.135.0.0 (Wunsch: "Handwerksmaterial vom Haendler im Haendlerfenster
-- markieren, damit man es nicht uebersieht"): was auf der Merkliste noch
-- fehlt, leuchtet im Haendlerfenster, und der Tooltip sagt, wie viele.

PT.MERCHANT_SLOTS = 12

-- [Gegenstand] = fehlende Menge (nur > 0).
function PT.Missing()
    local out = {}
    for _, e in ipairs(PT.Needs()) do
        if e.missing > 0 then out[e.id] = e.missing end
    end
    return out
end

local marks = {}
local function Mark(btn)
    local m = marks[btn]
    if m then return m end
    -- 6.137.0.0 (Beta-Test: "muesste noch besser zu sehen sein"): um den
    -- ganzen Platz (Symbol und Name), 3 px Rand, goldener Schimmer darin.
    local area = btn.wcArea or btn
    m = CreateFrame("Frame", nil, area)
    m:SetPoint("TOPLEFT", area, "TOPLEFT", -4, 4)
    m:SetPoint("BOTTOMRIGHT", area, "BOTTOMRIGHT", 4, -4)
    m:SetFrameLevel((area:GetFrameLevel() or 1) + 8)
    local c = C.goldBright or C.accent
    m.fill = m:CreateTexture(nil, "ARTWORK")
    m.fill:SetAllPoints(m)
    m.fill:SetColorTexture(c[1], c[2], c[3], 0.16)
    m.edges = {}
    for i, pt in ipairs({ { "TOPLEFT", "TOPRIGHT", 0, 2 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 2 },
                          { "TOPLEFT", "BOTTOMLEFT", 2, 0 }, { "TOPRIGHT", "BOTTOMRIGHT", 2, 0 } }) do
        local t = m:CreateTexture(nil, "OVERLAY")
        t:SetPoint(pt[1], m, pt[1], 0, 0)
        t:SetPoint(pt[2], m, pt[2], 0, 0)
        if pt[3] > 0 then t:SetWidth(3) else t:SetHeight(3) end
        t:SetColorTexture(c[1], c[2], c[3], 1)
        m.edges[i] = t
    end
    m.tagBg = m:CreateTexture(nil, "OVERLAY", nil, -1)
    m.tagBg:SetColorTexture(c[1], c[2], c[3], 1)
    m.tag = WeintCodex.Label(m, "", { size = 11, color = "bgDark", font = WeintCodex.Fonts.sansSemi })
    m.tag:SetTextColor(0.08, 0.06, 0.03)
    m.tag:SetPoint("TOPRIGHT", m, "TOPRIGHT", -4, -1)
    m.tagBg:SetPoint("TOPLEFT", m.tag, "TOPLEFT", -4, 2)
    m.tagBg:SetPoint("BOTTOMRIGHT", m.tag, "BOTTOMRIGHT", 4, -2)
    -- Pulsieren, damit es nicht uebersehen wird.
    if m.CreateAnimationGroup then
        local ag = m:CreateAnimationGroup()
        local a = ag:CreateAnimation("Alpha")
        if a and a.SetFromAlpha then
            a:SetFromAlpha(1) a:SetToAlpha(0.35) a:SetDuration(0.8) a:SetSmoothing("IN_OUT")
            ag:SetLooping("BOUNCE")
            m.anim = ag
        end
    end
    marks[btn] = m
    return m
end

-- 6.137.0.0 (Beta-Test: "rechts muesste stehen, wo das Holz gekauft
-- wurde, mit Map-Pin"): beim Oeffnen eines Haendlers merken, wer welche
-- Handwerkswaren (Reagenzien eines Rezepts oder Vorgemerktes) verkauft -
-- Name, Titel, Karte und Lage (deine Lage am Haendler), Preis.
PT.VENDOR_KEEP = 3
local reagentSet
local function IsReagent(id)
    if not reagentSet then
        reagentSet = {}
        for _, p in ipairs(P and P.PROFS or {}) do
            for _, r in ipairs(PRO.Recipes(p.key)) do
                for _, e in ipairs(r.reagents) do reagentSet[e[1]] = true end
            end
        end
    end
    return reagentSet[id] or (PT.WatchItems() or {})[id] ~= nil
end
PT.IsReagent = IsReagent

function PT.NpcTitle()
    local ti = _G.C_TooltipInfo
    if not (ti and ti.GetUnit) then return nil end
    local ok, data = pcall(ti.GetUnit, "npc")
    local lines = ok and type(data) == "table" and data.lines
    local l2 = type(lines) == "table" and lines[2] and Plain(lines[2].leftText)
    if type(l2) == "string" and l2 ~= "" and not l2:find("%d") then return l2 end
    return nil
end

function PT.RecordMerchant()
    local sd = SD()
    local name = _G.UnitName and Plain(_G.UnitName("npc"))
    if not (sd and type(name) == "string") then return 0 end
    local K = WeintCodex.UIKit
    local map, x, y
    if K and K.MapPosSlow then map, x, y = K.MapPosSlow() end
    local title = PT.NpcTitle()
    local num = _G.GetMerchantNumItems and Plain(_G.GetMerchantNumItems()) or 0
    sd.vendorSeen = sd.vendorSeen or {}
    local n = 0
    for i = 1, (type(num) == "number" and num or 0) do
        local id
        if _G.GetMerchantItemID then local ok, v = pcall(_G.GetMerchantItemID, i) id = ok and Plain(v) or nil end
        if type(id) == "number" and IsReagent(id) then
            local price, qty
            local cm = _G.C_MerchantFrame
            if cm and cm.GetItemInfo then
                local ok, info = pcall(cm.GetItemInfo, i)
                if ok and type(info) == "table" then price, qty = Plain(info.price), Plain(info.stackCount) end
            elseif _G.GetMerchantItemInfo then
                local ok, _, _, p, q = pcall(_G.GetMerchantItemInfo, i)
                if ok then price, qty = Plain(p), Plain(q) end
            end
            local e = { n = name, t = title, m = map, x = x and math.floor(x * 10000) / 10000,
                y = y and math.floor(y * 10000) / 10000, p = type(price) == "number" and price or nil,
                q = type(qty) == "number" and qty or nil, at = Now() }
            if PT.StoreVendor(id, e) then PT.ShareVendor(id, e) end
            n = n + 1
        end
    end
    return n
end

-- Einen Haendler zu einem Gegenstand ablegen. Eigenes ersetzt alles mit
-- demselben Namen; Geteiltes (e.s) ueberschreibt nie Eigenes. Gibt true
-- zurueck, wenn sich etwas Teilenswertes geaendert hat (neu, Lage, Preis).
function PT.StoreVendor(id, e)
    local sd = SD()
    if not sd then return false end
    sd.vendorSeen = sd.vendorSeen or {}
    local list = sd.vendorSeen[id] or {}
    local changed = true
    for k = #list, 1, -1 do
        local o = list[k]
        if o.n == e.n then
            if e.s and not o.s then return false end
            changed = not (o.m == e.m and o.p == e.p and o.x and e.x and math.abs(o.x - e.x) < 0.01
                and math.abs(o.y - e.y) < 0.01)
            table.remove(list, k)
        end
    end
    table.insert(list, 1, e)
    -- Eigene zuerst behalten, wenn es zu viele werden.
    while #list > PT.VENDOR_KEEP do
        local drop = #list
        for k = #list, 1, -1 do if list[k].s then drop = k break end end
        table.remove(list, drop)
    end
    sd.vendorSeen[id] = list
    return changed
end

-- 6.143.0.0 (Wunsch: "die gefundenen Haendler still auch den anderen
-- mitteilen"): Prefix WCPR wie die Berufe, nur Gilde, mit demselben
-- Schalter (profShare). Nur Gegenstand, Karte, Lage, Preis, Menge, Name
-- und Titel des Haendlers.
PT.VENDOR_QUEUE_MAX = 60
function PT.EncodeVendor(id, e)
    if not (e.m and e.x and e.y and e.n) then return nil end
    if e.n:find("[|%c]") or #e.n > 40 or (e.t and (e.t:find("[|%c]") or #e.t > 40)) then return nil end
    return "V|" .. id .. "|" .. e.m .. "|" .. math.floor(e.x * 10000 + 0.5) .. "|" .. math.floor(e.y * 10000 + 0.5)
        .. "|" .. (e.p or "") .. "|" .. (e.q or "") .. "|" .. e.n .. "|" .. (e.t or "")
end

function PT.DecodeVendor(text)
    if type(text) ~= "string" or #text > 255 then return nil end
    local id, m, x, y, p, q, n, t = text:match("^V|(%d+)|(%d+)|(%d+)|(%d+)|(%d*)|(%d*)|([^|]+)|([^|]*)$")
    id, m, x, y = tonumber(id), tonumber(m), tonumber(x), tonumber(y)
    if not (id and m and x and y) or x > 10000 or y > 10000 or #n > 40 or #t > 40 or n:find("%c") or t:find("%c") then return nil end
    if id > 10000000 or m > 100000 then return nil end
    return id, { n = n, t = t ~= "" and t or nil, m = m, x = x / 10000, y = y / 10000,
        p = tonumber(p), q = tonumber(q), at = Now() }
end

function PT.ShareVendor(id, e)
    if not (PT.Sharing() and _G.IsInGuild and Plain(_G.IsInGuild())) then return false end
    if #queue >= PT.VENDOR_QUEUE_MAX then return false end
    local line = PT.EncodeVendor(id, e)
    if not line then return false end
    queue[#queue + 1] = line
    if PT.sender then PT.sender:Show() end
    return true
end

-- Eigene Haendler in die Warteschlange (nach dem Einloggen, auf Nachfrage).
PT.VENDOR_BACKLOG = 40
function PT.QueueOwnVendors()
    local sd, k = SD(), 0
    for i = #queue, 1, -1 do if queue[i]:sub(1, 2) == "V|" then table.remove(queue, i) end end
    for vid, list in pairs(sd and sd.vendorSeen or {}) do
        for _, e in ipairs(list) do
            if not e.s and k < PT.VENDOR_BACKLOG and PT.ShareVendor(vid, e) then k = k + 1 end
        end
    end
    return k
end

function PT.Vendors(id)
    local sd = SD()
    return sd and sd.vendorSeen and sd.vendorSeen[id] or {}
end

function PT.MarkMerchant()
    local missing = PT.Missing()
    local n = 0
    for i = 1, PT.MERCHANT_SLOTS do
        local slot = _G["MerchantItem" .. i]
        local btn = _G["MerchantItem" .. i .. "ItemButton"] or slot
        local id
        if type(btn) == "table" and slot and slot.IsShown and slot:IsShown() and btn.GetID then
            local index = Plain(btn:GetID())
            if type(index) ~= "number" or index < 1 then index = i end
            if _G.GetMerchantItemID then
                local ok, v = pcall(_G.GetMerchantItemID, index)
                id = ok and Plain(v) or nil
            end
            if not id and _G.GetMerchantItemLink then
                local ok, link = pcall(_G.GetMerchantItemLink, index)
                link = ok and Plain(link) or nil
                id = type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
            end
        end
        local need = id and missing[id]
        if type(btn) == "table" and type(slot) == "table" and btn ~= slot then btn.wcArea = slot end
        if type(btn) == "table" then
            if need then
                local m = Mark(btn)
                m.tag:SetText("Merkliste · fehlt " .. need)
                m:Show()
                if m.anim then m.anim:Play() end
                n = n + 1
            elseif marks[btn] then
                if marks[btn].anim then marks[btn].anim:Stop() end
                marks[btn]:Hide()
            end
        end
    end
    PT.merchantMarks = n
    return n
end

do
    local mev = CreateFrame("Frame")
    for _, e in ipairs({ "MERCHANT_SHOW", "MERCHANT_UPDATE", "BAG_UPDATE_DELAYED" }) do pcall(mev.RegisterEvent, mev, e) end
    local hooked = false
    mev:SetScript("OnEvent", WeintCodex.Measured("Berufe-Werkzeuge", function(_, event)
        if not hooked and _G.hooksecurefunc and type(_G.MerchantFrame_UpdateMerchantInfo) == "function" then
            hooked = true
            _G.hooksecurefunc("MerchantFrame_UpdateMerchantInfo", function() pcall(PT.MarkMerchant) end)
        end
        if event == "BAG_UPDATE_DELAYED" and not (_G.MerchantFrame and _G.MerchantFrame:IsShown()) then return end
        if event == "MERCHANT_SHOW" then pcall(PT.RecordMerchant) end
        if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0.1, function() pcall(PT.MarkMerchant) end)
        else pcall(PT.MarkMerchant) end
    end))
end

--------------------------------------------------
-- Berufslinks im Chat (1.0.7.44)
--------------------------------------------------
-- Meldung: "[Schmiedekunst] verlinkt - Klick darauf oeffnet nichts, der
-- Link ist still". WeintCodex faengt diesen Klick nirgends ab. Es ist ein
-- Fehler des Spiels (Fehlerforum von Forever: auch ohne Addons, kommt und
-- geht, nicht an einen Kanal gebunden; Blizzard untersucht ihn).
-- 1.1.41.2 (Wunsch: "Laramos nutzt kein WeintCodex. Aber trotzdem muss das
-- doch irgendwie gehen") - nach dem Klick der Reihe nach:
--   1. kurz warten, ob das Spiel sein Berufsfenster oeffnet;
--   2. Gildenmitglied: das Spiel selbst nach dessen Rezepten fragen
--      (C_GuildInfo.QueryGuildMemberRecipes, die Abfrage der Gildenliste -
--      keine Addon-Nachricht; ob Forever antwortet, ist nicht gemessen);
--   3. was die Person ueber WeintCodex geteilt hat;
--   4. sonst bei Gildenmitgliedern alle Rezepte des Berufs zum
--      Nachschlagen. Die Fertigkeit der Gildenliste zaehlt nicht: sie nannte
--      1 bei jemandem mit 300 (1.1.41.3). Sie steht nur im Bericht.
PT.linkLog = {}
PT.LINK_WAIT = 0.6     -- so lange darf das Spiel selbst brauchen
PT.LINK_QUERY = 1.8    -- so lange danach die Abfrage der Gildenliste
function PT.LinkGUID(link)
    return type(link) == "string" and link:match("(Player%-[%w%-]+)") or nil
end
-- Mitglied der eigenen Gilde mit dieser GUID (Bestand des Clients), oder nil.
function PT.GuildMember(guid)
    local cl = _G.C_Club
    if not (guid and cl and cl.GetGuildClubId and cl.GetClubMembers and cl.GetMemberInfo) then return nil end
    local ok, club = pcall(cl.GetGuildClubId)
    club = ok and Plain(club) or nil
    if type(club) == "nil" then return nil end
    local ok2, ids = pcall(cl.GetClubMembers, club)
    if not ok2 or type(ids) ~= "table" then return nil end
    -- Nebenbei fuer den Bericht gezaehlt (nur Zahlen, keine Namen): taugt
    -- die Fertigkeit der Gildenliste ueberhaupt?
    local found
    local c = { members = #ids, one = 0, more = 0, top = 0 }
    for _, id in ipairs(ids) do
        local ok3, info = pcall(cl.GetMemberInfo, club, id)
        if ok3 and type(info) == "table" then
            if Plain(info.guid) == guid then found = info end
            for i = 1, 2 do
                local rank = Plain(info["profession" .. i .. "Rank"])
                if type(rank) == "number" and rank > 0 then
                    if rank == 1 then c.one = c.one + 1 else c.more = c.more + 1 end
                    if rank > c.top then c.top = rank end
                end
            end
        end
    end
    PT.rankCount = c
    return found
end
-- Fertigkeit eines Mitglieds laut Gildenliste, oder nil. Nur fuer den
-- Bericht - sie stimmt nicht (1 statt 300, gemessen am 29.12.2026).
function PT.MemberRank(info, key)
    if type(info) ~= "table" or not key then return nil end
    local line
    for _, p in ipairs(P and P.PROFS or {}) do if p.key == key then line = p.line end end
    for i = 1, 2 do
        local id, name = Plain(info["profession" .. i .. "ID"]), Plain(info["profession" .. i .. "Name"])
        if (line and id == line) or (type(name) == "string" and PRO.KeyByName(name) == key) then
            local rank = Plain(info["profession" .. i .. "Rank"])
            if type(rank) == "number" and rank > 0 then return rank end
        end
    end
    return nil
end
-- 1.1.41.3: geht das Buch eines anderen auf (Link, Gildenliste), merkt sich
-- WeintCodex die Rezepte - nur von Gildenmitgliedern, unter demselben Namen
-- wie geteilte. Danach hilft es auch, wenn der Link nicht aufgeht. Teilt die
-- Person spaeter selbst, ersetzt das den Eintrag. Nichts wird gesendet.
function PT.FromLink(b)
    local e = b and not b.char and (PT.Guild() or {})[b.name]
    return e and e[b.key] and e[b.key].link or false
end
function PT.GuildMemberByName(name)
    local first = PT.FirstName(name)
    local n = _G.GetNumGuildMembers and Plain(_G.GetNumGuildMembers())
    if not (first and _G.GetGuildRosterInfo) then return nil end
    for i = 1, (type(n) == "number" and n or 0) do
        local ok, full = pcall(_G.GetGuildRosterInfo, i)
        full = ok and PT.FirstName(Plain(full)) or nil
        if full and full:lower() == first:lower() then return full end
    end
    return nil
end
function PT.ReadForeign(kind, owner)
    local ts = _G.C_TradeSkillUI
    local rec = { kind = kind, owner = owner, ids = 0, learned = 0 }
    PT.lastForeign = rec
    if type(ts) ~= "table" or not ts.GetAllRecipeIDs or not ts.GetRecipeInfo then return rec end
    local ok, list = pcall(ts.GetAllRecipeIDs)
    if not ok or type(list) ~= "table" then return rec end
    local index, by, count = PRO.SpellIndex(), {}, {}
    for _, id in ipairs(list) do
        id = Plain(id)
        rec.ids = rec.ids + 1
        local k = type(id) == "number" and index[id] or nil
        local ok2, info = pcall(ts.GetRecipeInfo, id)
        if k and ok2 and type(info) == "table" and Plain(info.learned) == true then
            by[k] = by[k] or {}
            by[k][id] = true
            count[k] = (count[k] or 0) + 1
        end
    end
    local key
    for k, n in pairs(count) do if not key or n > count[key] then key = k end end
    rec.key, rec.learned = key, key and count[key] or 0
    if not key then return rec end
    if kind == "member" then owner = PT.askedOwner end
    if kind ~= "linked" and kind ~= "member" or not owner then return rec end
    -- In der Gilde? Erst die GUID des Links (eindeutig), sonst der Name.
    local first = PT.FirstName(owner)
    local click = PT.linkClick
    local member
    if click and click.first and first and click.first:lower() == first:lower() then
        member = PT.GuildMember(click.guid) and first or nil
    else
        member = PT.GuildMemberByName(owner)
    end
    rec.guild = member ~= nil
    local g = PT.Guild()
    if not (member and g) then return rec end
    local rank, max
    if ts.GetBaseProfessionInfo then
        local ok3, info = pcall(ts.GetBaseProfessionInfo)
        if ok3 and type(info) == "table" then rank, max = Plain(info.skillLevel), Plain(info.maxSkillLevel) end
    end
    rank = type(rank) == "number" and rank > 0 and rank or nil
    max = type(max) == "number" and max > 0 and max or nil
    g[member] = g[member] or {}
    local old, had = g[member][key], 0
    for _ in pairs(old and old.known or {}) do had = had + 1 end
    g[member][key] = { rank = rank, max = max, known = by[key], at = Now(), link = true }
    rec.saved = member
    if had ~= rec.learned then
        print(string.format("%s[WeintCodex]|r %s von %s gemerkt: %d Rezepte. Du findest sie unter Berufe · Gilde, auch wenn der Link nicht aufgeht.",
            WeintCodex.AC, PRO.ProfName(key), member, rec.learned))
    end
    return rec
end
-- Warum ein Berufslink nicht aufgeht, sagt das Spiel nicht. Beobachtet: im
-- Handelschannel derselben Nummer geht er, quer ueber die Welt oft nicht -
-- die Nummer nennt offenbar den Server, auf dem man steht.
function PT.TradeChannel()
    if type(_G.GetChannelList) ~= "function" then return nil end
    local r = { pcall(_G.GetChannelList) }
    if not r[1] then return nil end
    for i = 3, #r, 3 do
        local name = Plain(r[i])
        if type(name) == "string" and (name:find("^Handel") or name:find("^Trade")) then return name end
    end
    return nil
end
function PT.WhereText(member, who)
    local out = {}
    local PR = _G.Enum and _G.Enum.ClubMemberPresence
    local pres = type(member) == "table" and Plain(member.presence)
    if PR and pres ~= nil and pres == PR.Offline then return who .. " ist gerade nicht online." end
    local zone = type(member) == "table" and Plain(member.zone)
    if type(zone) == "string" and zone ~= "" then out[#out + 1] = who .. " ist gerade hier: " .. zone .. "." end
    local ch = PT.TradeChannel()
    if ch then out[#out + 1] = "Du bist im Channel „" .. ch .. "“." end
    return table.concat(out, " ")
end
-- Das Spiel nach den Rezepten des Mitglieds fragen. true: gefragt.
function PT.AskGame(guid, key)
    local gi = _G.C_GuildInfo
    if not (guid and key and gi and type(gi.QueryGuildMemberRecipes) == "function") then return false end
    -- Hat das Spiel die Gildenberufe abgeschaltet oder schon einmal nicht
    -- geantwortet, wartet niemand noch einmal darauf.
    local ts = _G.C_TradeSkillUI
    if ts and type(ts.IsGuildTradeSkillsEnabled) == "function" then
        local ok, on = pcall(ts.IsGuildTradeSkillsEnabled)
        PT.guildProfsOn = ok and Plain(on) or nil
        if PT.guildProfsOn == false then return false end
    end
    if PT.askSilent then return false end
    for _, p in ipairs(P and P.PROFS or {}) do
        if p.key == key and p.line then
            local ok, err = pcall(gi.QueryGuildMemberRecipes, guid, p.line)
            if PT.Flow then PT.Flow("Gildenliste gefragt" .. (ok and "" or (": " .. tostring(err)))) end
            return ok
        end
    end
    return false
end
function PT.TradeOwner(link)
    -- trade:<GUID>:<Zauber>:<Fertigkeitslinie> (Reihenfolge je Client
    -- verschieden - die GUID ist das Feld, das mit "Player-" beginnt)
    local guid = PT.LinkGUID(link)
    if not guid or not _G.GetPlayerInfoByGUID then return nil end
    local ok, _, _, _, _, _, name, realm = pcall(_G.GetPlayerInfoByGUID, guid)
    name = ok and Plain(name) or nil
    if type(name) ~= "string" or name == "" then return nil end
    realm = ok and Plain(realm) or nil
    return name, (type(realm) == "string" and realm ~= "") and realm or nil
end
-- 1.1.16.1 (Meldung mit Bild: "Von Laramos Runenstein kennt WeintCodex
-- Verzauberkunst nicht"): Forever nennt den Besitzer mit Nachnamen, geteilt
-- wird aber unter dem Namen des Absenders ("Laramos"). Ein Charaktername hat
-- kein Leerzeichen - gesucht wird mit dem ersten Wort, ohne Gross/Klein,
-- in der Gilde und unter den eigenen Charakteren.
function PT.FirstName(name)
    if type(name) ~= "string" then return nil end
    local first = name:match("^%s*([^%s%-]+)")
    return first
end
function PT.FindOwner(name, key)
    local first = PT.FirstName(name)
    if not (first and key) then return nil end
    local want = first:lower()
    for n, profs in pairs(PT.Guild() or {}) do
        local nf = PT.FirstName(n)
        if nf and nf:lower() == want and type(profs) == "table" and profs[key] then
            return { name = n, key = key, rank = profs[key].rank, max = profs[key].max, at = profs[key].at }, profs[key].known
        end
    end
    local sd = SD()
    for char, m in pairs(sd and sd.professions or {}) do
        local nf = PT.FirstName(char)
        if nf and nf:lower() == want and type(m) == "table" and m.known and m.scanned and m.scanned[key] then
            return { name = char:match("^([^-]+)") or char, key = key, char = char }, m.known
        end
    end
    return nil
end
-- Rezeptbuch der Person auf der Seite "Berufe" (Gilde) oeffnen.
function PT.OpenBookPage(b)
    PT.book, PT.bookQuery, PT.bookSel = b, "", nil
    if PT.bookSearch then PT.bookSearch:SetText("") end
    PRO.view = "gilde"
    local main, nav = WeintCodex.MainFrame, WeintCodex.Navigation
    if not (main and nav and nav.GoToTab) then return false end
    main:Show()
    PT.lastBook = nil
    nav.GoToTab("berufe")
    -- 1.1.41.3: Stand "Berufe" schon offen, zeichnet GoToTab nichts neu.
    if not PT.lastBook then PT.Draw("gilde") end
    return true
end
function PT.GameTradeShown()
    for _, n in ipairs({ "ProfessionsFrame", "TradeSkillFrame", "CraftFrame" }) do
        local f = _G[n]
        if type(f) == "table" and f.IsShown and f:IsShown() then return n end
    end
    return nil
end
function PT.OnTradeLink(link, text)
    local profName = type(text) == "string" and text:match("%[(.-)%]") or nil
    local key = profName and PRO.KeyByName and PRO.KeyByName(profName) or nil
    local name, realm = PT.TradeOwner(link)
    local rec = { link = tostring(link):sub(1, 60), prof = profName, owner = name }
    local guid = PT.LinkGUID(link)
    PT.linkClick = { guid = guid, first = PT.FirstName(name) }
    PT.lastLinkAt = _G.GetTime and Plain(_G.GetTime()) or 0
    local clickAt = PT.lastLinkAt
    -- Stand das Berufsfenster schon vorher offen (das eigene), zaehlt es nur
    -- als Antwort, wenn das Spiel es seit dem Klick neu gemeldet hat.
    local before = PT.GameTradeShown()
    local function Opened()
        local shown = PT.GameTradeShown()
        if shown and before and not (PT.tradeShowAt and PT.tradeShowAt >= clickAt) then return nil end
        return shown
    end
    PT.linkSerial = (PT.linkSerial or 0) + 1
    local serial = PT.linkSerial
    PT.flow = {}
    if PT.Flow then PT.Flow("Klick " .. tostring(profName)) end
    if PT.HookPF then PT.HookPF() end
    table.insert(PT.linkLog, 1, rec)
    if #PT.linkLog > 5 then table.remove(PT.linkLog) end
    local member
    local function Finish()
        if serial ~= PT.linkSerial then return end   -- inzwischen neu geklickt
        local shown = Opened()
        rec.game = shown and (shown .. (rec.asked and " (über die Gildenliste)" or "")) or "nichts geöffnet"
        local it = _G.ItemRefTooltip
        if type(it) == "table" and it.IsShown then
            local n = it.NumLines and Plain(it:NumLines())
            local l1 = _G.ItemRefTooltipTextLeft1
            local t1 = type(l1) == "table" and l1.GetText and Plain(l1:GetText()) or nil
            if PT.Flow then PT.Flow(string.format("Tooltip %s · Zeilen %s · %s", it:IsShown() and "offen" or "zu", tostring(n), tostring(t1))) end
        end
        local ER = WeintCodex.UIErrors
        for _, e in ipairs(ER and ER.foreign or {}) do if PT.Flow then PT.Flow("Fehler: " .. e) end end
        if shown then return end
        local b, known = PT.FindOwner(name, key)
        local who = PT.FirstName(name) or "dem Spieler"
        rec.found = b and b.name or false
        local msg
        if b then
            local n = 0
            for _ in pairs(known or {}) do n = n + 1 end
            local opened = PT.OpenBookPage(b)
            msg = string.format("%s von %s: %s%d Rezepte bekannt%s.",
                profName or "Beruf", b.name, b.rank and ("Fertigkeit " .. b.rank .. (b.max and ("/" .. b.max) or "") .. ", ") or "",
                n, opened and " – das Rezeptbuch ist geöffnet" or "")
        else
            rec.rank = PT.MemberRank(member, key) or false
            if rec.asked then PT.askSilent = true end
            local where = PT.WhereText(member, who)
            local tip = string.format("Berufslinks gehen offenbar nur, wenn ihr auf demselben Server steht: Trefft euch in derselben Stadt mit gleicher Nummer im Handelschannel und klick dann noch einmal.%s",
                where ~= "" and (" " .. where) or "")
            if member and key and PT.OpenBookPage({ name = who, key = key, all = true }) then
                msg = string.format("Das Spiel hat diesen Berufslink nicht geöffnet. %s Geht er einmal auf, merkt sich WeintCodex die Rezepte von %s. Bis dahin sind alle Rezepte für %s zum Nachschlagen geöffnet.",
                    tip, who, PRO.ProfName(key))
            else
                msg = "Das Spiel hat diesen Berufslink nicht geöffnet. " .. tip
            end
        end
        print(WeintCodex.AC .. "[WeintCodex]|r " .. msg)
    end
    local function Ask()
        if serial ~= PT.linkSerial then return end
        if Opened() then return Finish() end
        member = PT.GuildMember(guid)
        rec.member = member and true or false
        rec.asked = member and PT.AskGame(guid, key) or false
        PT.askedOwner = rec.asked and name or nil
        if rec.asked and _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(PT.LINK_QUERY, Finish) else Finish() end
    end
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(PT.LINK_WAIT, Ask) else Ask() end
    return rec
end
if _G.hooksecurefunc and type(_G.SetItemRef) == "function" then
    _G.hooksecurefunc("SetItemRef", function(link, text, button)
        if type(link) == "string" and link:sub(1, 6) == "trade:" and button ~= "RightButton" then
            -- Umschalt-Klick reicht den Link nur in den Chat weiter.
            if _G.IsModifiedClick and Plain(_G.IsModifiedClick()) == true then return end
            pcall(PT.OnTradeLink, link, text)
        end
    end)
end
-- 1.0.7.45 (Meldung: "Im Standard UI geht das ganz normal"): Protokoll des
-- ganzen Ablaufs nach einem Klick - Ereignisse des Spiels, Oeffnen und
-- Schliessen des Berufsfensters mit Aufrufer (Datei:Zeile), blockierte
-- Aktionen jedes Addons. Nur gelesen, nichts geaendert.
PT.flow = {}
local function Flow(s)
    local f = PT.flow
    if #f >= 30 then table.remove(f, 1) end
    local t = _G.GetTime and math.floor((Plain(_G.GetTime()) or 0) * 10) / 10 or 0
    f[#f + 1] = tostring(s) .. " @" .. t
end
PT.Flow = Flow
local function Caller()
    if type(_G.debugstack) ~= "function" then return "?" end
    local ok, st = pcall(_G.debugstack, 2, 10, 0)
    if not ok or type(st) ~= "string" then return "?" end
    for line in st:gmatch("[^\n]+") do
        if not line:find("proftools") and not line:find("%[C%]") and not line:find("hooksecurefunc") then
            local file, ln = line:match("AddOns[/\\](.-)%.lua\"?%]?:(%d+)")
            if file then return file .. ":" .. ln end
        end
    end
    return "Spiel"
end
local hookedPF = false
local function HookPF()
    if hookedPF then return end
    for _, n in ipairs({ "ProfessionsFrame", "TradeSkillFrame" }) do
        local f = _G[n]
        if type(f) == "table" and f.HookScript and _G.hooksecurefunc then
            hookedPF = true
            pcall(f.HookScript, f, "OnShow", function() Flow(n .. " gezeigt") end)
            pcall(f.HookScript, f, "OnHide", function() Flow(n .. " geschlossen") end)
            pcall(_G.hooksecurefunc, f, "Hide", function() Flow(n .. ":Hide ← " .. Caller()) end)
            pcall(_G.hooksecurefunc, f, "SetShown", function(_, v) if not v then Flow(n .. ":SetShown(false) ← " .. Caller()) end end)
        end
    end
end
PT.HookPF = HookPF
do
    local fe = CreateFrame("Frame")
    for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_CLOSE", "TRADE_SKILL_DATA_SOURCE_CHANGED",
        "TRADE_SKILL_LIST_UPDATE", "ADDON_LOADED", "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN", "UI_ERROR_MESSAGE" }) do
        pcall(fe.RegisterEvent, fe, e)
    end
    local lastList = 0
    fe:SetScript("OnEvent", function(_, e, a1, a2)
        if e == "ADDON_LOADED" then
            if a1 == "Blizzard_Professions" or a1 == "Blizzard_TradeSkillUI" then Flow("geladen " .. tostring(a1)) HookPF() end
            return
        end
        -- nur rund um einen Klick (10 s) mitschreiben
        local t = _G.GetTime and Plain(_G.GetTime()) or 0
        if e == "TRADE_SKILL_SHOW" then PT.tradeShowAt = t end
        if not PT.lastLinkAt or t - PT.lastLinkAt > 10 then return end
        if e == "TRADE_SKILL_LIST_UPDATE" then
            if t - lastList < 1 then return end
            lastList = t
        end
        local extra = ""
        if e == "TRADE_SKILL_SHOW" then
            local ts = _G.C_TradeSkillUI
            local linked = ts and ts.IsTradeSkillLinked and select(2, pcall(ts.IsTradeSkillLinked))
            extra = " verlinkt " .. tostring(Plain(linked))
        elseif e == "ADDON_ACTION_BLOCKED" or e == "ADDON_ACTION_FORBIDDEN" then
            extra = " " .. tostring(a1) .. " " .. tostring(a2)
        elseif e == "UI_ERROR_MESSAGE" then
            extra = " " .. tostring(a2)
        end
        Flow(e .. extra)
    end)
end

-- Ist der Weg eines Klicks auf einen Link "sauber"? Der Client oeffnet einen
-- Berufslink ueber ItemRefTooltip:SetHyperlink (Blizzard-Quelltext: kein
-- eigener Link-Handler fuer "trade"). Hat ein Addon eine Funktion auf
-- diesem Weg ersetzt oder ein Feld daran geschrieben, laeuft der Klick
-- "verunreinigt", und der Client verweigert still. issecurevariable nennt
-- das Addon.
PT.TAINT_CHECKS = {
    { nil, "SetItemRef" }, { nil, "ShowUIPanel" }, { nil, "HideUIPanel" },
    { "LinkUtil", "ProcessLink" }, { "ItemRefTooltip", "SetHyperlink" },
    { "ItemRefTooltip", "ItemRefSetHyperlink" }, { "ItemRefTooltip", "ProcessInfo" },
    { "ItemRefTooltip", "SetOwner" }, { "ItemRefTooltip", "SetPadding" }, { "ItemRefTooltip", "Show" },
    { "ItemRefTooltip", "CloseButton" }, { "ItemRefTooltip", "shoppingTooltips" },
    { "ChatFrame1", "OnHyperlinkClick" }, { nil, "ChatFrame_OnHyperlinkShow" },
    { "ChatFrameUtil", "OnHyperlinkClick" }, { nil, "IsModifiedClick" }, { nil, "HandleModifiedItemClick" },
}
function PT.TaintLines()
    local out = {}
    local isv = _G.issecurevariable
    if type(isv) ~= "function" then return { "issecurevariable fehlt" } end
    for _, c in ipairs(PT.TAINT_CHECKS) do
        local t, k = c[1], c[2]
        local tbl = t and _G[t]
        if not t or type(tbl) == "table" then
            local ok, secure, by
            if t then ok, secure, by = pcall(isv, tbl, k) else ok, secure, by = pcall(isv, k) end
            if ok and not secure then out[#out + 1] = string.format("VERUNREINIGT: %s%s durch %s", t and (t .. ".") or "", k, tostring(by)) end
        end
    end
    if #out == 0 then out[1] = "Klickweg sauber (" .. #PT.TAINT_CHECKS .. " Stellen geprüft)" end
    return out
end

function PT.LinkLines()
    local out = {}
    for _, r in ipairs(PT.linkLog) do
        out[#out + 1] = string.format("Berufslink %s · %s · Besitzer %s · Spiel: %s · in der Gilde %s · Gildenliste gefragt %s · Fertigkeit laut Gildenliste %s",
            tostring(r.prof), r.link, tostring(r.owner), tostring(r.game or "…"),
            r.member == nil and "–" or (r.member and "ja" or "nein"), r.asked and "ja" or "nein",
            r.rank and tostring(r.rank) or "–")
    end
    local lf = PT.lastForeign
    if lf then
        out[#out + 1] = string.format("Fremdes Berufsbuch gelesen: %s · Besitzer %s · Beruf %s · %d Rezepte, davon %d gelernt · in der Gilde %s · gemerkt %s",
            tostring(lf.kind), lf.owner and "genannt" or "nicht genannt", tostring(lf.key), lf.ids, lf.learned,
            lf.guild == nil and "–" or (lf.guild and "ja" or "nein"), lf.saved and "ja" or "nein")
    end
    local c = PT.rankCount
    if c then
        out[#out + 1] = string.format("Gildenliste: %d Mitglieder, Fertigkeit 1 bei %d Berufen, höher bei %d (höchste %d) · Gildenberufe im Spiel %s · Abfrage ohne Antwort %s",
            c.members, c.one, c.more, c.top, tostring(PT.guildProfsOn), PT.askSilent and "ja" or "nein")
    end
    for _, l in ipairs(PT.TaintLines()) do out[#out + 1] = l end
    if #PT.flow > 0 then out[#out + 1] = "Ablauf nach dem letzten Klick:" end
    for _, l in ipairs(PT.flow) do out[#out + 1] = "  " .. l end
    return out
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("modules/proftools.lua", function() return { queue = queue, senders = senders, staging = staging, madeCache = madeCache, LTONE = LTONE, used = used, editRows = editRows, TONES = TONES, hooked = hooked, marks = marks } end)
