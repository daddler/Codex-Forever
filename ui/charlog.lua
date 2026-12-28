--------------------------------------------------
-- WeintCodex :: Charaktere im Vergleich und Goldbuch (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): alle Charaktere nebeneinander - Stufe, Erholung,
-- Gegenstandsstufe, Spielzeit, Gold - und woher das Gold kommt und wohin es
-- geht. Gezeigt auf der Codex-Seite "Inventar" (modules/bags.lua, zwei
-- Ansichten); gemerkt nur, solange der Bestand gemerkt wird ("invOn").
--
-- STAND, NICHT LIVE, wie der ganze Bestand: ein anderer Charakter steht so
-- da, wie er zuletzt ausgeloggt hat. Erholung waechst seitdem weiter - wie
-- schnell in Forever, ist nicht belegt; darum der gemessene Stand, keine
-- Hochrechnung.
-- Spielzeit: nur, was das Spiel auf /played sagt. WeintCodex hoert mit, wenn
-- du es eingibst - oder fragt auf Wunsch einmal beim Einloggen (Schalter auf
-- der Seite) und haelt die Antwort dabei aus dem Chat.
-- Goldbuch: jede Aenderung deines Goldes, zugeordnet nach dem Fenster, das
-- gerade offen ist, bzw. nach dem Ereignis davor. Passt nichts: "Sonstiges".
-- Je Tag und Charakter, 60 Tage.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UICharLog = {}

local CL = WeintCodex.UICharLog
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local IV = WeintCodex.UIInventory
local KEY = "comfort"

CL.DEFAULTS = { playedAsk = false }
CL.DAYS = 60
CL.WINDOW = 2         -- so lange (s) gilt ein Ereignis oder ein eben geschlossenes Fenster
CL.SOURCES = {
    { "loot",    "Beute" },
    { "quest",   "Quests" },
    { "vendor",  "Händler" },
    { "repair",  "Reparatur" },
    { "auction", "Auktionshaus" },
    { "mail",    "Post (auch Auktionserlöse)" },
    { "trainer", "Lehrer" },
    { "taxi",    "Flüge" },
    { "trade",   "Handel mit Spielern" },
    { "guild",   "Gildenbank" },
    { "other",   "Sonstiges" },
}

local function Ask(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    if ok then return K.Plain(v) end
end
local function Num(v) return type(v) == "number" and v or nil end
local function Now() return Num(Ask(_G.GetTime)) or 0 end
local function Clock() return Num(Ask(_G.time)) or 0 end

--------------------------------------------------
-- Stand des Charakters
--------------------------------------------------
CL.MAX_LEVEL = 60
function CL.Snapshot()
    if not IV.Active() then return false end
    local c = IV.Char(true)
    if not c then return false end
    c.level = Num(Ask(_G.UnitLevel, "player")) or c.level
    local xp, max = Num(Ask(_G.UnitXP, "player")), Num(Ask(_G.UnitXPMax, "player"))
    if xp and max and max > 0 then
        c.xp = xp / max
        -- Keine Erholung meldet der Client als nil - bei bekannter Erfahrung
        -- heisst das 0, nicht "unbekannt".
        c.rested = (Num(Ask(_G.GetXPExhaustion)) or 0) / max
    end
    c.resting = K.Bool(Ask(_G.IsResting), false)
    local CI = WeintCodex.UICharItemLevel
    local il = CI and CI.Average and Num(Ask(CI.Average))
    if il and il > 0 then c.ilvl = il end
    c.seen = Clock()
    return true
end

--------------------------------------------------
-- Spielzeit und Stufen
--------------------------------------------------
local played = {}          -- { total, level, at } dieser Sitzung
function CL.OnPlayed(total, level)
    total, level = Num(K.Plain(total)), Num(K.Plain(level))
    if not total then return end
    played.total, played.level, played.at = total, level, Now()
    local c = IV.Active() and IV.Char(true)
    if c then c.played, c.playedLevel, c.playedAt = total, level, Clock() end
end
function CL.PlayedNow()
    if not played.total then return nil end
    return played.total + (Now() - played.at), played.level and played.level + (Now() - played.at) or nil
end
-- Neue Stufe: wann, und - wenn die Spielzeit bekannt ist - wie lange die
-- alte gedauert hat.
function CL.OnLevel(level)
    level = Num(K.Plain(level))
    local c = level and IV.Active() and IV.Char(true)
    if not c then return end
    c.levels = type(c.levels) == "table" and c.levels or {}
    local total, inLevel = CL.PlayedNow()
    c.levels[level] = { at = Clock(), took = inLevel and math.floor(inLevel) or nil }
    if total then
        played.total, played.level, played.at = total, 0, Now()
        c.played, c.playedLevel, c.playedAt = math.floor(total), 0, Clock()
    end
    c.level = level
end
-- Vor dem Ausloggen die Spielzeit fortschreiben.
function CL.Save()
    CL.Snapshot()
    local total, inLevel = CL.PlayedNow()
    local c = total and IV.Active() and IV.Char(true)
    if c then c.played, c.playedLevel, c.playedAt = math.floor(total), inLevel and math.floor(inLevel), Clock() end
end
-- Einmal fragen, die Antwort nicht in den Chat: die Chatfenster hoeren so
-- lange nicht auf TIME_PLAYED_MSG.
local muted, asked = {}, false
local function Unmute()
    for i = #muted, 1, -1 do pcall(muted[i].RegisterEvent, muted[i], "TIME_PLAYED_MSG") muted[i] = nil end
end
CL.Unmute = Unmute
function CL.AskPlayed()
    if asked or type(_G.RequestTimePlayed) ~= "function" then return false end
    asked = true
    for i = 1, tonumber(_G.NUM_CHAT_WINDOWS) or 10 do
        local f = _G["ChatFrame" .. i]
        if type(f) == "table" and f.IsEventRegistered and K.Bool(Ask(f.IsEventRegistered, f, "TIME_PLAYED_MSG"), false) then
            pcall(f.UnregisterEvent, f, "TIME_PLAYED_MSG")
            muted[#muted + 1] = f
        end
    end
    pcall(_G.RequestTimePlayed)
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(5, Unmute) else Unmute() end
    return true
end
function CL.ResetAsk() asked = false end

function CL.TimeText(s)
    if type(s) ~= "number" then return "—" end
    local d, h, m = math.floor(s / 86400), math.floor(s % 86400 / 3600), math.floor(s % 3600 / 60)
    if d > 0 then return d .. " T " .. h .. " Std" end
    if h > 0 then return h .. " Std " .. m .. " Min" end
    return m .. " Min"
end
function CL.AgoText(at)
    if type(at) ~= "number" or at <= 0 then return "—" end
    local days = math.floor((Clock() - at) / 86400)
    if days <= 0 then return "heute" elseif days == 1 then return "gestern" end
    return "vor " .. days .. " Tagen"
end

--------------------------------------------------
-- Goldbuch
--------------------------------------------------
local open, hint = {}, {}          -- offene Fenster; letztes Ereignis { src, at }
CL.open = open
CL.ORDER = { "auction", "mail", "trade", "guild", "trainer", "taxi", "vendor" }
function CL.Hint(src) hint.src, hint.at = src, Now() end
function CL.SourceNow(delta)
    if hint.src and Now() - (hint.at or -99) <= CL.WINDOW then
        local s = hint.src
        -- Beute und Quests bringen nur, Reparatur und Fluege kosten nur.
        if (s == "loot" or s == "quest") and delta > 0 then return s end
        if (s == "repair" or s == "taxi") and delta < 0 then return s end
    end
    for _, s in ipairs(CL.ORDER) do
        if open[s] == true or (type(open[s]) == "number" and Now() - open[s] <= CL.WINDOW) then return s end
    end
    return "other"
end
local function DayKey(back)
    local t = Clock() - (back or 0) * 86400
    local s = _G.date and _G.date("%Y%m%d", t)
    return tonumber(s) or 0
end
CL.DayKey = DayKey
function CL.Ledger(create)
    local sd, me = WeintCodex.SavedData, IV.Me()
    if type(sd) ~= "table" then return nil end
    if type(sd.goldLog) ~= "table" then
        if not create then return nil end
        sd.goldLog = {}
    end
    if create and me then sd.goldLog[me] = sd.goldLog[me] or {} end
    return sd.goldLog, me
end
-- Aus IV.OnMoney: jede Aenderung einmal.
function CL.OnDelta(delta)
    if delta == 0 or not IV.Active() then return nil end
    local log, me = CL.Ledger(true)
    if not (log and me) then return nil end
    local src, day = CL.SourceNow(delta), DayKey()
    local d = log[me][day] or {}
    log[me][day] = d
    local e = d[src] or { 0, 0 }
    d[src] = e
    if delta > 0 then e[1] = e[1] + delta else e[2] = e[2] - delta end
    return src
end
function CL.Prune()
    local log = CL.Ledger(false)
    local oldest = DayKey(CL.DAYS)
    for who, days in pairs(log or {}) do
        for day in pairs(days) do if type(day) ~= "number" or day < oldest then days[day] = nil end end
        if _G.next(days) == nil then log[who] = nil end
    end
end
-- Summen der letzten n Tage (1 = heute), alle Charaktere oder einer:
-- { { key, label, plus, minus } }, plus, minus
function CL.Sum(n, who)
    local oldest, by = DayKey((n or 1) - 1), {}
    for key, days in pairs(CL.Ledger(false) or {}) do
        if not who or who == key then
            for day, d in pairs(days) do
                if day >= oldest then
                    for src, e in pairs(d) do
                        local b = by[src] or { 0, 0 }
                        by[src] = b
                        b[1], b[2] = b[1] + (e[1] or 0), b[2] + (e[2] or 0)
                    end
                end
            end
        end
    end
    local out, plus, minus = {}, 0, 0
    for _, s in ipairs(CL.SOURCES) do
        local b = by[s[1]]
        if b then
            out[#out + 1] = { key = s[1], label = s[2], plus = b[1], minus = b[2] }
            plus, minus = plus + b[1], minus + b[2]
        end
    end
    return out, plus, minus
end

--------------------------------------------------
-- Ansichten fuer die Seite "Inventar"
--------------------------------------------------
CL.days = 7
local function Muted(t) return { t, "textFaint" } end
local function Rebuild() local BG = WeintCodex.Bags if BG and BG.Show then BG.Show() end end

local function CharRows()
    local st = IV.Store(false)
    local BG = WeintCodex.Bags
    local list = {}
    for _, ch in ipairs(BG.Chars()) do list[#list + 1] = st.chars[ch.key] end
    table.sort(list, function(a, b)
        if (a.level or 0) ~= (b.level or 0) then return (a.level or 0) > (b.level or 0) end
        return tostring(a.name) < tostring(b.name)
    end)
    local rows = {}
    for _, c in ipairs(list) do
        local max = c.level and c.level >= CL.MAX_LEVEL
        local lvl = c.level and tostring(c.level) or nil
        if lvl and not max and c.xp then lvl = lvl .. " (" .. math.floor(c.xp * 100) .. " %)" end
        local rest = not max and c.rested and (math.floor(c.rested * 100 + 0.5) .. " %")
        local r, g, b = IV.ClassColor(c.class)
        rows[#rows + 1] = {
            { c.name or "?", { r, g, b } },
            lvl or Muted("—"),
            rest or Muted("—"),
            c.ilvl and WeintCodex.UIPlayerTip.Number(c.ilvl) or Muted("—"),
            c.played and CL.TimeText(c.played) or Muted("—"),
            c.money and IV.MoneyText(c.money) or Muted("—"),
            Muted(CL.AgoText(c.seen or c.moneyAt)),
        }
    end
    return rows
end
local function LevelLines()
    local c = IV.Char(false)
    local list = {}
    for lvl, e in pairs(c and type(c.levels) == "table" and c.levels or {}) do list[#list + 1] = { lvl, e } end
    table.sort(list, function(a, b) return a[1] > b[1] end)
    local rows = {}
    for i = 1, math.min(8, #list) do
        local lvl, e = list[i][1], list[i][2]
        rows[#rows + 1] = { label = "Stufe " .. lvl, value = (e.took and CL.TimeText(e.took) or "—") .. " · " .. CL.AgoText(e.at) }
    end
    return rows
end
CL.LevelLines = LevelLines

CL.VIEWS = {
    ["?chars"] = {
        label = "Vergleich", status = "Stufe · Spielzeit · Gold", title = "Charaktere im Vergleich", foot = "Stand: letztes Einloggen jedes Charakters. „—“ heißt: noch nicht bekannt.",
        sub = "Stufe, Erholung, Ausrüstung, Spielzeit und Gold aller Charaktere.",
        columns = { { "Name", 0.16 }, { "Stufe", 0.13 }, { "Erholt", 0.1 }, { "Ausrüstung", 0.13 }, { "Gespielt", 0.15 }, { "Gold", 0.17 }, { "Zuletzt", 0.16 } },
        rows = CharRows,
        inspector = function()
            local on = K.Get(KEY, "playedAsk")
            local out = {
                { type = "header", text = "Deine letzten Stufen" },
            }
            local lv = LevelLines()
            if #lv > 0 then out[#out + 1] = { type = "rows", rows = lv }
            else out[#out + 1] = { type = "card", lines = { "Ab dem nächsten Aufstieg steht hier,", "wie lange jede Stufe gedauert hat." } } end
            out[#out + 1] = { type = "divider" }
            out[#out + 1] = { type = "header", text = "Spielzeit" }
            out[#out + 1] = { type = "button", label = "Beim Einloggen abfragen: " .. (on and "an" or "aus"),
                onClick = function()
                    K.Set(KEY, "playedAsk", not on)
                    if not on then CL.AskPlayed() end
                    Rebuild()
                end }
            out[#out + 1] = { type = "card", lines = {
                "Das Spiel nennt sie nur auf /played.", "Eingeschaltet fragt WeintCodex einmal je", "Einloggen – ohne Zeile im Chat.", "Aus: Es hört nur mit, wenn du /played", "selbst eingibst." } }
            return out
        end,
    },
    ["?gold"] = {
        label = "Goldbuch", status = "Einnahmen · Ausgaben", title = "Goldbuch", foot = "Zugeordnet nach dem Fenster, das offen war. Gezählt wird ab dieser Version.",
        sub = "Woher dein Gold kommt und wohin es geht – alle Charaktere zusammen.",
        columns = { { "Quelle", 0.4 }, { "Einnahmen", 0.2 }, { "Ausgaben", 0.2 }, { "Saldo", 0.2 } },
        rows = function()
            local list, plus, minus = CL.Sum(CL.days)
            local rows = {}
            local function Net(p, m)
                local n = p - m
                return { (n < 0 and "−" or "+") .. IV.MoneyText(math.abs(n)), n < 0 and "red" or "green" }
            end
            for _, e in ipairs(list) do
                rows[#rows + 1] = { e.label, e.plus > 0 and IV.MoneyText(e.plus) or Muted("—"),
                    e.minus > 0 and IV.MoneyText(e.minus) or Muted("—"), Net(e.plus, e.minus) }
            end
            if #rows > 0 then rows[#rows + 1] = { { "Zusammen", "textBright" }, IV.MoneyText(plus), IV.MoneyText(minus), Net(plus, minus) } end
            return rows
        end,
        empty = "In diesem Zeitraum hat sich dein Gold nicht geändert.",
        inspector = function()
            local out = { { type = "header", text = "Zeitraum" } }
            for _, d in ipairs({ { 1, "Heute" }, { 7, "7 Tage" }, { 30, "30 Tage" }, { 60, "60 Tage" } }) do
                out[#out + 1] = { type = "button", label = d[2] .. (CL.days == d[1] and "  (gewählt)" or ""),
                    onClick = function() CL.days = d[1] Rebuild() end }
            end
            out[#out + 1] = { type = "divider" }
            out[#out + 1] = { type = "card", lines = {
                "Auktionserlöse kommen mit der Post und", "stehen deshalb dort. Was in kein Fenster", "passt, steht unter „Sonstiges“.", "Gespeichert auf deinem Rechner, 60 Tage." } }
            return out
        end,
    },
}
CL.VIEW_ORDER = { "?chars", "?gold" }

--------------------------------------------------
-- Ereignisse
--------------------------------------------------
local WIN = {
    MERCHANT_SHOW = { "vendor", true }, MERCHANT_CLOSED = { "vendor" },
    AUCTION_HOUSE_SHOW = { "auction", true }, AUCTION_HOUSE_CLOSED = { "auction" },
    MAIL_SHOW = { "mail", true }, MAIL_CLOSED = { "mail" },
    TRAINER_SHOW = { "trainer", true }, TRAINER_CLOSED = { "trainer" },
    TRADE_SHOW = { "trade", true }, TRADE_CLOSED = { "trade" },
    GUILDBANKFRAME_OPENED = { "guild", true }, GUILDBANKFRAME_CLOSED = { "guild" },
    TAXIMAP_OPENED = { "taxi", true }, TAXIMAP_CLOSED = { "taxi" },
}
function CL.OnEvent(event, a, b, c)
    local w = WIN[event]
    if w then open[w[1]] = w[2] or Now() return end
    if event == "CHAT_MSG_MONEY" then CL.Hint("loot")
    elseif event == "QUEST_TURNED_IN" then
        if (Num(K.Plain(c)) or 0) > 0 then CL.Hint("quest") end
    elseif event == "TIME_PLAYED_MSG" then
        CL.OnPlayed(a, b)
        if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0, Unmute) else Unmute() end
    elseif event == "PLAYER_LEVEL_UP" then CL.OnLevel(a)
    elseif event == "PLAYER_LOGOUT" then Unmute() CL.Save()
    elseif event == "PLAYER_ENTERING_WORLD" then
        CL.Prune()
        CL.Snapshot()
        if K.Get(KEY, "playedAsk") and IV.Active() then CL.AskPlayed() end
    elseif event == "PLAYER_UPDATE_RESTING" or event == "PLAYER_EQUIPMENT_CHANGED" then CL.Snapshot() end
end
local ev = CreateFrame("Frame")
for e in pairs(WIN) do pcall(ev.RegisterEvent, ev, e) end
for _, e in ipairs({ "CHAT_MSG_MONEY", "QUEST_TURNED_IN", "TIME_PLAYED_MSG", "PLAYER_LEVEL_UP", "PLAYER_LOGOUT",
                     "PLAYER_ENTERING_WORLD", "PLAYER_UPDATE_RESTING", "PLAYER_EQUIPMENT_CHANGED" }) do pcall(ev.RegisterEvent, ev, e) end
ev:SetScript("OnEvent", K.Measured("Goldbuch", function(_, event, ...) CL.OnEvent(event, ...) end))
if _G.hooksecurefunc then
    if type(_G.RepairAllItems) == "function" then pcall(_G.hooksecurefunc, "RepairAllItems", function() CL.Hint("repair") end) end
    if type(_G.TakeTaxiNode) == "function" then pcall(_G.hooksecurefunc, "TakeTaxiNode", function() CL.Hint("taxi") end) end
end

local mod = K.Module(KEY)
if mod then for k, v in pairs(CL.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end end
WeintCodex.Hold("ui/charlog.lua", function() return { open = open, hint = hint, muted = muted, played = played } end)
