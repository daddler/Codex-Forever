--------------------------------------------------
-- WeintCodex :: Komfort - Seite "Chatfilter" (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): Werbung in den oeffentlichen Kanaelen ausblenden -
-- Portale und Beschwoerungen, Gildenwerbung, Durchzieh- und Goldangebote,
-- Wiederholungen, eigene Woerter. Verhalten wie in anderen Addons, eigene
-- Wortlisten (deutsch und englisch), eigener Code.
--
-- Regeln, die hier gelten:
--   * AUSBLENDEN, nie umschreiben. Was weg ist, steht in "Zuletzt
--     ausgeblendet" - sonst merkt niemand einen Fehlgriff.
--   * Nur Kanaele (CHAT_MSG_CHANNEL). Fluestern, Gruppe, Gilde, Sagen
--     beruehrt der Filter nie - dort haengt auch nichts, was die Chatzeile
--     sperren koennte (ui/messenger.lua, MS.FILTER_EVENTS).
--   * Freunde, Gilde, Gruppe und du selbst werden nie ausgeblendet.
--   * Geheimes (12.x) laesst sich nicht lesen: bleibt stehen.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIChatFilter = {}

local CF = WeintCodex.UIChatFilter
local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors
local KEY = "comfort"

CF.DEFAULTS = {
    cfOn = false, cfPortals = true, cfGuilds = true, cfBoosts = true,
    cfRepeat = false, cfWords = "", cfAll = false,
}
CF.REPEAT_MIN = 5       -- Minuten
CF.KEEP = 30            -- so viele Ausgeblendete merken

local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, k) and true or false end
local function P(v) return K.Plain(v) end

-- Woerter, kleingeschrieben. "%f[%w]" = Wortanfang; Umlaute sind fuer Lua
-- keine Buchstaben, darum stehen solche Woerter als einfacher Text (plain).
CF.LISTS = {
    cfPortals = {
        words = { "portal", "portale", "portals", "ports", "summon", "summons", "summoning", "teleport" },
        plain = { "beschwörung", "beschwörer" },
        never = { "dark portal", "dunkle portal", "dunklen portal" },
    },
    cfGuilds = {
        words = { "recruiting", "recruits", "recruitment", "ginv", "gildenwerbung" },
        plain = { "sucht noch mitglieder", "suchen noch mitglieder", "sucht mitglieder", "suchen mitglieder",
                  "nimmt noch auf", "sucht verstärkung", "suchen verstärkung", "looking for members", "join our guild" },
        never = {},
    },
    cfBoosts = {
        words = { "boost", "boosts", "boosting", "carry", "carries", "wts gold" },
        plain = { "goldverkauf", "gold kaufen", "billig gold", "cheap gold", "durchziehen", "ziehe dich durch", "www." },
        never = {},
    },
}
CF.REASON = { cfPortals = "Portale", cfGuilds = "Gilde", cfBoosts = "Angebote", cfWords = "Deine Wörter", cfRepeat = "Wiederholt" }

-- Ohne Farben und Links; Gegenstandsnamen zaehlen nicht ("Portalrolle").
function CF.Bare(msg)
    msg = msg:gsub("|H.-|h.-|h", " "):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn.-:", ""):gsub("|r", "")
    return msg:lower()
end
local function HasWord(text, w) return text:find("%f[%w]" .. w .. "%f[%W]") ~= nil end
function CF.Match(key, text)
    local l = CF.LISTS[key]
    if not l then return false end
    for _, n in ipairs(l.never) do text = text:gsub(n, " ") end
    for _, w in ipairs(l.words) do if HasWord(text, w) then return true end end
    for _, w in ipairs(l.plain) do if text:find(w, 1, true) then return true end end
    return false
end
function CF.OwnWords()
    local out = {}
    for w in tostring(K.Get(KEY, "cfWords") or ""):gmatch("[^,]+") do
        w = w:match("^%s*(.-)%s*$"):lower()
        if w ~= "" then out[#out + 1] = w end
    end
    return out
end

local seen, seenN = {}, 0
function CF.Repeated(who, text)
    local key, now = who .. "\t" .. text, _G.GetTime and _G.GetTime() or 0
    local last = seen[key]
    if not last then
        if seenN >= 400 then for k in pairs(seen) do seen[k] = nil end seenN = 0 end
        seenN = seenN + 1
    end
    seen[key] = now
    return last ~= nil and now - last < CF.REPEAT_MIN * 60
end

-- Warum ausblenden? Schluessel oder nil.
function CF.Reason(who, msg)
    local text = CF.Bare(msg)
    for _, key in ipairs({ "cfPortals", "cfGuilds", "cfBoosts" }) do
        if K.Get(KEY, key) and CF.Match(key, text) then return key end
    end
    for _, w in ipairs(CF.OwnWords()) do if text:find(w, 1, true) then return "cfWords" end end
    if K.Get(KEY, "cfRepeat") and CF.Repeated(who, text) then return "cfRepeat" end
    return nil
end

-- Kanal 2 = Handel (zoneChannelID); auf Wunsch auch 1 (Allgemein) und die
-- Gruppensuche (26).
function CF.Watched(zone, base)
    if zone == 2 then return true end
    if type(base) == "string" and (base:find("^Handel") or base:find("^Trade")) then return true end
    return Opt("cfAll") and (zone == 1 or zone == 26) or false
end

function CF.Trusted(author, guid)
    local EV = WeintCodex.UIEveryday
    local short = author:match("^[^-]+")
    local me = _G.UnitName and P((_G.UnitName("player")))
    if short == me then return true end
    if EV and (EV.IsFriendName(author) or EV.IsGuildName(author)) then return true end
    local FC = WeintCodex.UIFewerClicks
    if FC and FC.GroupUnit(author) then return true end
    local bn = _G.C_BattleNet
    if type(guid) == "string" and guid ~= "" and bn and bn.GetGameAccountInfoByGUID then
        local ok, acc = pcall(bn.GetGameAccountInfoByGUID, guid)
        if ok and acc then return true end
    end
    return false
end

CF.hidden, CF.total = {}, 0
local lastLine, lastHide
-- Argumente wie CHAT_MSG_CHANNEL: Text, Absender, ... , [7] zoneChannelID,
-- [9] channelBaseName, [11] lineID, [12] guid.
function CF.Filter(_, _, msg, author, _, _, _, _, zone, _, base, _, line, guid)
    msg, author = P(msg), P(author)
    if type(msg) ~= "string" or type(author) ~= "string" then return false end
    zone, base, line, guid = P(zone), P(base), P(line), P(guid)
    -- Jedes Chatfenster fragt einzeln: dieselbe Zeile, dieselbe Antwort.
    if line ~= nil and line == lastLine then return lastHide end
    lastLine, lastHide = line, false
    if not CF.Watched(zone, base) or CF.Trusted(author, guid) then return false end
    local why = CF.Reason(author, msg)
    if not why then return false end
    lastHide = true
    CF.total = CF.total + 1
    if #CF.hidden >= CF.KEEP then table.remove(CF.hidden, 1) end
    CF.hidden[#CF.hidden + 1] = { at = _G.date and _G.date("%H:%M") or "", who = author:match("^[^-]+") or author, msg = msg, why = why }
    return true
end

function CF.Show()
    local say = function(t) if _G.DEFAULT_CHAT_FRAME then _G.DEFAULT_CHAT_FRAME:AddMessage(t) else print(t) end end
    local tag = WeintCodex.ColorText("accent", "[WeintCodex]")
    if #CF.hidden == 0 then say(tag .. " Seit dem Einloggen ist nichts ausgeblendet.") return end
    say(tag .. " Ausgeblendet seit dem Einloggen: " .. CF.total .. ". Die letzten " .. #CF.hidden .. ":")
    for _, h in ipairs(CF.hidden) do
        say(WeintCodex.ColorText("textMuted", h.at .. " · " .. (CF.REASON[h.why] or "")) .. "  " .. h.who .. ": " .. h.msg)
    end
end

local on = false
function CF.Apply()
    local util = _G.ChatFrameUtil
    local add = type(util) == "table" and util.AddMessageEventFilter or _G.ChatFrame_AddMessageEventFilter
    local rem = type(util) == "table" and util.RemoveMessageEventFilter or _G.ChatFrame_RemoveMessageEventFilter
    local want = Opt("cfOn")
    if want == on or not (add and rem) then return end
    on = want
    pcall(want and add or rem, "CHAT_MSG_CHANNEL", CF.Filter)
end

local function off() return not K.Get(KEY, "cfOn") end
local function Build(B)
    B:Section("Werbung ausblenden", "Blendet Nachrichten im Handelskanal aus – nur bei dir. Freunde, Gilde und Gruppe siehst du immer.")
    B:Row({ type = "toggle", label = "Werbung im Handelskanal ausblenden", key = "cfOn", feature = true },
          { type = "toggle", label = "Auch in Allgemein und Gruppensuche", key = "cfAll", disabled = off })
    B:Row({ type = "toggle", label = "Portale und Beschwörungen", key = "cfPortals", disabled = off },
          { type = "toggle", label = "Gildenwerbung", key = "cfGuilds", disabled = off })
    B:Row({ type = "toggle", label = "Durchziehen und Goldverkauf", key = "cfBoosts", disabled = off },
          { type = "toggle", label = "Gleiches innerhalb von 5 Minuten", key = "cfRepeat", disabled = off })
    B:Row({ type = "input", label = "Eigene Wörter, mit Komma", key = "cfWords", disabled = off },
          { type = "button", label = "Zuletzt ausgeblendet", text = "Im Chat zeigen", onClick = CF.Show })
end
CF.BuildPage = Build

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(CF.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    mod.pages[#mod.pages + 1] = { key = "chatfilter", label = "Chatfilter", build = Build }
end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or sub == "cfOn"))) then CF.Apply() end
end)
WeintCodex.Hold("ui/chatfilter.lua", function() return { seen = seen, hidden = CF.hidden } end)
