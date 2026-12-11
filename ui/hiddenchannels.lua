--------------------------------------------------
-- WeintCodex :: Stille Kanaele nach hinten
--------------------------------------------------
-- 1.1.5.0 (Wunsch des Spielers, Bild der Kanalliste: "1.FGLayers,
-- 2.WCBossmod, 3.Allgemein ..." - "Die Channels, die im Hintergrund senden,
-- duerfen sich nicht in den Vordergrund setzen. Das muss hinten angesiedelt
-- werden"). Das Spiel vergibt beim Beitritt die kleinste freie Nummer, und
-- beim Einloggen tritt es gemerkten Kanaelen oft bei, bevor Allgemein und
-- Handel da sind. Dann ist /1 nicht mehr Allgemein.
--
-- WAS: jeder stille Kanal (WCBossmod, ui/bossshare.lua; FGLayers, der
-- Kanal der anderen Auktions-Addons, ui/auctionshare.lua) wird hinter alle
-- anderen geschoben - ueber C_ChatInfo.SwapChatChannelsByChannelIndex, wie
-- es die Kanalliste des Spiels beim Ziehen tut. Verhalten wie MapUtils und
-- OneForAll (eigener Kanal ans Ende), eigener Code.
--
-- WANN: nach dem Einloggen, nach jedem Beitritt und wenn das Spiel die
-- Kanalliste neu meldet - jeweils kurz danach, nie im Kampf. Eine Runde
-- schiebt EINEN Kanal und sieht danach neu nach (die Liste kommt vom
-- Server, nicht sofort). Aendert eine Runde nichts, hoert das Schieben fuer
-- diese Sitzung auf: lieber /1 auf dem falschen Kanal als ein Spiel, das
-- jede Minute eine gesperrte Aktion meldet.
--------------------------------------------------

local K = WeintCodex.UIKit

WeintCodex.HiddenChannels = {}
local HC = WeintCodex.HiddenChannels

HC.DELAY = 2        -- s nach einem Anlass
HC.MAX_ROUNDS = 12  -- je Sitzung hoechstens so viele Schiebe-Runden
HC.names = {}       -- [Kleinbuchstaben] = Name
HC.count = 0
HC.stats = { rounds = 0, moved = 0, stuck = false, last = nil }

local function Plain(v) return K and K.Plain and K.Plain(v) or v end

-- Ein Modul meldet seinen stillen Kanal an.
function HC.Register(name)
    if type(name) == "string" and name ~= "" and not HC.names[name:lower()] then
        HC.names[name:lower()] = name
        HC.count = HC.count + 1
    end
end

function HC.IsHidden(name)
    name = Plain(name)
    if type(name) ~= "string" then return false end
    -- GetChannelList nennt "WCBossmod", manche Clients mit Zusatz ("WCBossmod - 1").
    local base = name:match("^(.-)%s+%-%s+%d+$") or name
    return HC.names[base:lower()] ~= nil
end

-- { { id, name, hidden }, ... } aufsteigend, oder nil.
function HC.List()
    local get = _G.GetChannelList
    if type(get) ~= "function" then return nil end
    local raw = { pcall(get) }
    if not raw[1] then return nil end
    local out = {}
    local i = 2
    while i <= #raw do
        local id, name = Plain(raw[i]), Plain(raw[i + 1])
        if type(id) == "number" and type(name) == "string" then
            out[#out + 1] = { id = id, name = name, hidden = HC.IsHidden(name) }
            i = i + 3   -- id, Name, gesperrt
        else
            i = i + 1
        end
    end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end

-- Der erste stille Kanal, der vor einem anderen steht: id, letzte id.
function HC.Misplaced(list)
    list = list or HC.List()
    if not list then return nil end
    local lastOther, last = 0, 0
    for _, c in ipairs(list) do
        if not c.hidden and c.id > lastOther then lastOther = c.id end
        if c.id > last then last = c.id end
    end
    for _, c in ipairs(list) do
        if c.hidden and c.id < lastOther then return c.id, last, c.name end
    end
    return nil
end

-- Eine Runde: hoechstens einen Kanal ans Ende. true = geschoben.
function HC.Tidy()
    if HC.stats.stuck or HC.stats.rounds >= HC.MAX_ROUNDS then return false end
    if _G.InCombatLockdown and Plain(_G.InCombatLockdown()) == true then
        HC.waitCombat = true
        return false
    end
    local cc = _G.C_ChatInfo
    local swap = cc and cc.SwapChatChannelsByChannelIndex
    if type(swap) ~= "function" then return false end
    local id, last, name = HC.Misplaced()
    if not id then HC.stats.last = nil return false end
    -- Die letzte Runde hat genau diesen Kanal schon geschoben, und er steht
    -- noch da: das Spiel laesst es nicht zu (oder die Liste kam nie neu).
    if HC.stats.last == name .. "@" .. id then
        HC.stats.stuck = true
        return false
    end
    HC.stats.rounds = HC.stats.rounds + 1
    for i = id, last - 1 do
        if not pcall(swap, i, i + 1) then break end
    end
    HC.stats.last = name .. "@" .. id
    HC.stats.moved = HC.stats.moved + 1
    HC.Later()
    return true
end

-- Kurz nach einem Anlass nachsehen (einmal geplant, nicht je Ereignis).
local pending = false
function HC.Later(delay)
    if pending then return end
    local t = _G.C_Timer
    if not (t and t.After) then return end
    pending = true
    t.After(delay or HC.DELAY, function()
        pending = false
        HC.Tidy()
    end)
end

function HC.StatusLine()
    local id, _, name = HC.Misplaced()
    local s = HC.stats
    return string.format("Stille Kanäle hinten: %s · geschoben %d%s",
        id and ("nein – " .. tostring(name) .. " auf " .. id) or "ja",
        s.moved, s.stuck and " · Spiel lässt es nicht zu" or "")
end

local ev = CreateFrame("Frame")
HC.ev = ev
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "CHANNEL_UI_UPDATE", "CHAT_MSG_CHANNEL_NOTICE", "PLAYER_REGEN_ENABLED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", WeintCodex.Measured("Stille Kanäle", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then
        if not HC.waitCombat then return end
        HC.waitCombat = false
    end
    if HC.count > 0 then HC.Later() end
end))
