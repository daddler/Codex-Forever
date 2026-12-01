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

-- Die Reihen je Geber: giver -> { [quest] = true } (nur Reihen mit pick "one").
local index
function WS.Index()
    if index then return index end
    index = {}
    for _, w in ipairs(WeintCodex.Weeklies or {}) do
        if w.pick == "one" then
            local t = index[w.giver] or {}
            for _, q in ipairs(w.quests) do t[q.id] = true end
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
                        if type(id) == "number" then idsBuf[#idsBuf + 1] = id end
                    end
                end
            end
        end
    elseif event == "QUEST_DETAIL" or event == "QUEST_PROGRESS" or event == "QUEST_COMPLETE" then
        local id = _G.GetQuestID and Plain(_G.GetQuestID())
        if type(id) == "number" then idsBuf[1] = id end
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
