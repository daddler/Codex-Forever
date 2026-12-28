--------------------------------------------------
-- WeintCodex :: Welche Wochenquest ist dran? (1.0.14.0)
--------------------------------------------------
-- Wunsch: "nach dem Weekly-Reset im Client anfragen, was die Weekly ist" -
-- das kann der Client aus der Ferne nicht. Zwei Wege, beide gewuenscht:
--   1. Mitlesen: spricht der Spieler den Geber an (Gespraech, Quest-
--      begruessung, Questtext), nennt das Spiel die angebotenen Quests mit
--      Nummer. Gemerkt je Realm bis zum naechsten Wochenreset (Restzeit vom
--      Client) in SavedData.weeklyNow - gilt fuer alle Charaktere.
--   2. Stilles Teilen (NEUNTE AUSNAHME, auf Wunsch "Bau beides"): Prefix
--      WCWK, nur an die Gilde, nur "Geber-NPC|Quest|Reset" (und ein
--      blankes "Q" zum Nachfragen). Empfangenes wird geprueft: die Quest
--      muss zu diesem Geber im Bestand gehoeren, der Reset in der Zukunft
--      und hoechstens 8 Tage entfernt liegen. Eigenes gewinnt. Schalter
--      SavedData.weeklyShare, ab Werk an, auf der Seite Endgame.
--------------------------------------------------

WeintCodex.WeeklyShare = {}
local WS = WeintCodex.WeeklyShare
WS.PREFIX = "WCWK"
WS.ANSWER_EVERY = 300

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end
local function Now() return (_G.time and _G.time()) or 0 end
local function SD()
    local sd = WeintCodex.SavedData
    return type(sd) == "table" and sd or nil
end

function WS.Sharing()
    local sd = SD()
    if not sd then return false end
    if sd.weeklyShare == nil then sd.weeklyShare = true end
    return sd.weeklyShare and true or false
end
function WS.SetSharing(on)
    local sd = SD()
    if sd then sd.weeklyShare = on and true or false end
    WS.Register()
end

function WS.Realm()
    local r = _G.GetRealmName and Plain(_G.GetRealmName())
    return type(r) == "string" and r ~= "" and r or "?"
end

-- Zeitpunkt des naechsten Wochenresets (Sekunden seit 1970) oder nil.
function WS.ResetAt()
    local dt = _G.C_DateAndTime
    if not (dt and dt.GetSecondsUntilWeeklyReset) then return nil end
    local ok, s = pcall(dt.GetSecondsUntilWeeklyReset)
    s = ok and Plain(s) or nil
    if type(s) ~= "number" or s <= 0 then return nil end
    return Now() + math.floor(s)
end

--------------------------------------------------
-- Was die erzeugte Questdatenbank noch nicht kennt (1.1.34.0)
--------------------------------------------------
-- Traegt fehlende Wochenquests nach, damit auch Karte, Questhilfe und
-- Dungeonkarte sie zeigen. Kennt die Datenbank die Quest, bekommt sie nur, was
-- ihr noch fehlt (deutscher Name, weitere Gegner).
function WS.MergeFacts()
    local Q, BQ = WeintCodex.QuestDBData, WeintCodex.DungeonBossQuests
    if not (Q and Q.q) then return 0 end
    local n = 0
    for id, f in pairs(WeintCodex.WeeklyQuestFacts or {}) do
        local like = Q.q[f.like]
        if not Q.q[id] and like then
            local c = {}
            for v in (like .. "\t"):gmatch("([^\t]*)\t") do c[#c + 1] = v end
            local items = {}
            for _, it in ipairs(f.items) do
                items[#items + 1] = tostring(it[1])
                if Q.i and not Q.i[it[1]] then Q.i[it[1]] = table.concat(it, ",", 4) .. "\t" end
                if Q.qi and not Q.qi[it[1]] then Q.qi[it[1]] = tostring(id) end
                local list = BQ and BQ[it[2]]
                if list then
                    list[it[3]] = list[it[3]] or {}
                    table.insert(list[it[3]], { id, "i", it[1], "", 0, tonumber(c[3]) or 60 })
                end
            end
            -- Feld 15: schliesst aus. Beide Richtungen, sonst bietet die Karte
            -- die Geschwister weiter an, waehrend diese im Questlog steht.
            local others = { tostring(f.like) }
            for v in c[15]:gmatch("%d+") do others[#others + 1] = v end
            c[1], c[12], c[15] = f.name, table.concat(items, ","), table.concat(others, ",")
            Q.q[id] = table.concat(c, "\t")
            for _, o in ipairs(others) do
                o = tonumber(o)
                local rec, i = Q.q[o], 0
                if rec then
                    Q.q[o] = ((rec .. "\t"):gsub("([^\t]*)\t", function(v)
                        i = i + 1
                        if i == 15 then v = (v ~= "" and (v .. ",") or "") .. id end
                        return v .. "\t"
                    end)):sub(1, -2)
                end
            end
            if type(Q.rq) == "string" then Q.rq = Q.rq .. "," .. id end
            n = n + 1
        elseif Q.q[id] then
            -- 1.1.39.0: die Datenbank kennt die Quest inzwischen, aber nur mit
            -- englischem Namen und je Gegenstand einem Gegner: beides ergaenzen.
            local name, rest = Q.q[id]:match("^([^\t]*)(\t.*)$")
            if name and name ~= f.name and f.name then Q.q[id] = f.name .. rest end
            for _, it in ipairs(f.items) do
                if Q.i then Q.i[it[1]] = table.concat(it, ",", 4) .. "\t" end
                local list = BQ and BQ[it[2]]
                local boss, there = list and list[it[3]], false
                for _, e in ipairs(boss or {}) do if e[1] == id then there = true end end
                if list and not there then
                    list[it[3]] = boss or {}
                    table.insert(list[it[3]], { id, "i", it[1], "", 0, tonumber(rest:match("^\t%d+\t(%d+)")) or 60 })
                end
            end
        end
    end
    return n
end
WS.merged = WS.MergeFacts()

--------------------------------------------------
-- Quests einer Reihe, auch solche, die noch niemand gesammelt hat
--------------------------------------------------
-- 1.1.34.0: "Gefragt: Seuchenaufzeichnungen" stand im Questlog, WeintCodex
-- kannte die Nummer nicht und bot die Reihe weiter als offen an. Eine
-- unbekannte Quest mit dem Namen der Reihe ("Gefragt: ...") - beim Geber oder
-- im Questlog - merkt sich WeintCodex darum selbst: SavedData.weeklyExtra
-- [Reihe][Quest] = Name. Gesendet werden sie wie bekannte; angenommen nur, was
-- man selbst kennt.
function WS.Series(name)
    if type(name) ~= "string" then return nil end
    for _, w in ipairs(WeintCodex.Weeklies or {}) do
        local pre = w.title .. ": "
        if w.pick == "one" and name:sub(1, #pre) == pre then return w end
    end
    return nil
end

local function Extra(w)
    local sd = SD()
    local x = sd and sd.weeklyExtra
    return type(x) == "table" and x[w.title] or nil
end

-- { { id, goal, name }, ... }: der Bestand, dahinter die selbst gesehenen.
function WS.QuestsOf(w)
    local x = Extra(w)
    if not x then return w.quests end
    local out, known, ids = {}, {}, {}
    for _, q in ipairs(w.quests) do out[#out + 1], known[q.id] = q, true end
    for id in pairs(x) do if not known[id] then ids[#ids + 1] = id end end
    table.sort(ids)
    for _, id in ipairs(ids) do out[#out + 1] = { id = id, name = x[id] } end
    return out
end

local index
-- Merkt sich eine Quest der Reihe, die im Bestand fehlt. true, wenn neu.
function WS.Learn(id, name)
    local w = type(id) == "number" and WS.Series(name)
    if not w then return false end
    for _, q in ipairs(WS.QuestsOf(w)) do if q.id == id then return false end end
    local sd = SD()
    if not sd then return false end
    if type(sd.weeklyExtra) ~= "table" then sd.weeklyExtra = {} end
    sd.weeklyExtra[w.title] = sd.weeklyExtra[w.title] or {}
    sd.weeklyExtra[w.title][id] = name
    index = nil
    return true
end

-- Das Questlog nach unbekannten Quests der Reihen durchsehen.
function WS.ReadLog()
    local ql = _G.C_QuestLog
    if not (ql and ql.GetNumQuestLogEntries and ql.GetInfo) then return end
    local ok, n = pcall(ql.GetNumQuestLogEntries)
    n = ok and Plain(n) or nil
    for i = 1, type(n) == "number" and n or 0 do
        local ok2, info = pcall(ql.GetInfo, i)
        if ok2 and type(info) == "table" and not Plain(info.isHeader) then
            WS.Learn(Plain(info.questID), Plain(info.title))
        end
    end
end

-- Die Reihen je Geber: giver -> { [quest] = true } (nur Reihen mit pick "one").
function WS.Index()
    if index then return index end
    index = {}
    for _, w in ipairs(WeintCodex.Weeklies or {}) do
        if w.pick == "one" then
            local t = index[w.giver] or {}
            for _, q in ipairs(WS.QuestsOf(w)) do t[q.id] = true end
            index[w.giver] = t
        end
    end
    return index
end

local function Store(create)
    local sd = SD()
    if not sd then return nil end
    if create then sd.weeklyNow = sd.weeklyNow or {} end
    local all = sd.weeklyNow
    if not all then return nil end
    local key = WS.Realm()
    if create then all[key] = all[key] or {} end
    return all[key]
end

-- Die bekannte Quest dieser Woche fuer einen Geber: quest, von wem ("" = selbst).
function WS.Current(giver)
    local st = Store(false)
    local e = st and st[giver]
    if not e then return nil end
    if (e.reset or 0) <= Now() then st[giver] = nil return nil end
    return e.quest, e.from
end

-- Merken. from = nil: selbst gesehen. Gibt true zurueck, wenn neu.
function WS.Remember(giver, quest, reset, from)
    local ok = WS.Index()[giver]
    if not (ok and ok[quest]) then return false end
    local now = Now()
    if type(reset) ~= "number" or reset <= now or reset > now + 8 * 86400 then return false end
    local st = Store(true)
    if not st then return false end
    local old = st[giver]
    if old and old.reset > now and old.quest == quest then
        if not from and old.from then old.from = nil end
        return false
    end
    -- Selbst Gesehenes wird von Gehoertem nicht ueberschrieben.
    if from and old and old.reset > now and not old.from then return false end
    st[giver] = { quest = quest, reset = reset, from = from }
    return true
end

local function NpcId(unit)
    local g = _G.UnitGUID and Plain(_G.UnitGUID(unit))
    if type(g) ~= "string" then return nil end
    local kind, id = g:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
    if kind ~= "Creature" then return nil end
    return tonumber(id)
end

-- Beim Geber: angebotene und laufende Quests aus dem Gespraech lesen.
function WS.Seen(questIds)
    local giver = NpcId("npc")
    local list = giver and WS.Index()[giver]
    if not list then return nil end
    local reset = WS.ResetAt()
    if not reset then return nil end
    for _, id in ipairs(questIds) do
        if list[id] then
            if WS.Remember(giver, id, reset, nil) then WS.Send(giver, id, reset) end
            return id
        end
    end
    return nil
end

local idsBuf = {}
function WS.ReadGossip(event)
    for i = #idsBuf, 1, -1 do idsBuf[i] = nil end
    local gi = _G.C_GossipInfo
    if event == "GOSSIP_SHOW" and gi then
        for _, fn in ipairs({ gi.GetAvailableQuests, gi.GetActiveQuests }) do
            if type(fn) == "function" then
                local ok, t = pcall(fn)
                if ok and type(t) == "table" then
                    for _, q in ipairs(t) do
                        local id = type(q) == "table" and Plain(q.questID)
                        if type(id) == "number" then
                            idsBuf[#idsBuf + 1] = id
                            WS.Learn(id, Plain(q.title))
                        end
                    end
                end
            end
        end
    elseif event == "QUEST_DETAIL" or event == "QUEST_PROGRESS" or event == "QUEST_COMPLETE" then
        local id = _G.GetQuestID and Plain(_G.GetQuestID())
        if type(id) == "number" then
            idsBuf[1] = id
            WS.Learn(id, _G.GetTitleText and Plain(_G.GetTitleText()))
        end
    elseif event == "QUEST_GREETING" then
        local n = _G.GetNumAvailableQuests and Plain(_G.GetNumAvailableQuests()) or 0
        local fn = _G.GetAvailableQuestInfo
        for i = 1, type(n) == "number" and n or 0 do
            if fn then
                local ok, _, _, _, _, id = pcall(fn, i)
                id = ok and Plain(id) or nil
                if type(id) == "number" then idsBuf[#idsBuf + 1] = id end
            end
        end
    end
    if #idsBuf > 0 then return WS.Seen(idsBuf) end
    return nil
end

--------------------------------------------------
-- Teilen mit der Gilde
--------------------------------------------------

function WS.Register()
    local cc = _G.C_ChatInfo
    if WS.Sharing() and cc and cc.RegisterAddonMessagePrefix then pcall(cc.RegisterAddonMessagePrefix, WS.PREFIX) end
end

local function InGuild() return _G.IsInGuild and Plain(_G.IsInGuild()) and true or false end

function WS.Raw(text)
    if not (WS.Sharing() and InGuild()) then return false end
    local C = WeintCodex.Comm
    if C and C.Send then
        local ok = pcall(C.Send, WS.PREFIX, text, "GUILD")
        return ok
    end
    return false
end

function WS.Send(giver, quest, reset)
    return WS.Raw(giver .. "|" .. quest .. "|" .. reset)
end

local lastAnswer = 0
function WS.OnAddonMessage(prefix, text, channel, sender)
    if prefix ~= WS.PREFIX or channel ~= "GUILD" or type(text) ~= "string" or type(sender) ~= "string" then return end
    if not WS.Sharing() then return end
    local me = _G.UnitName and Plain(_G.UnitName("player"))
    local name = sender:match("^([^-]+)") or sender
    if name == me then return end
    if text == "Q" then
        local t = Now()
        if t - lastAnswer < WS.ANSWER_EVERY then return end
        lastAnswer = t
        local st = Store(false)
        for giver, e in pairs(st or {}) do
            if e.reset > t then WS.Send(giver, e.quest, e.reset) end
        end
        return
    end
    local g, q, r = text:match("^(%d+)|(%d+)|(%d+)$")
    if not g then return end
    WS.Remember(tonumber(g), tonumber(q), tonumber(r), name)
end

-- Nach dem Anmelden: fehlt eine Quest dieser Woche, einmal nachfragen.
function WS.AskIfMissing()
    for giver in pairs(WS.Index()) do
        if not WS.Current(giver) then return WS.Raw("Q") end
    end
    return false
end

local ev = CreateFrame("Frame")
WS.events = ev
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "CHAT_MSG_ADDON", "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE" }) do
    pcall(ev.RegisterEvent, ev, e)
end
local started = false
ev:SetScript("OnEvent", WeintCodex.Measured("Wochenquests", function(_, event, a, b, c, d)
    if event == "CHAT_MSG_ADDON" then
        WS.OnAddonMessage(a, b, c, d)
    elseif event == "PLAYER_ENTERING_WORLD" then
        if started then return end
        started = true
        WS.Register()
        if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(45, WS.AskIfMissing) end
    else
        WS.ReadGossip(event)
    end
end))
