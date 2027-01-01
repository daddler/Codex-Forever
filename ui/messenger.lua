--------------------------------------------------
-- WeintCodex :: Fluestern als Messenger
--------------------------------------------------
-- Seit 6.19.0.0 (Wunsch des Spielers, nach dem Verhalten von WIM - kein
-- Code und keine Bilder daraus, WIM ist "All Rights Reserved"): wird dir
-- etwas zugefluestert, geht ein Fenster auf wie bei einem Messenger -
-- links die Gespraeche, rechts der Verlauf, unten antworten. Eine Seite im
-- Komfort, gespeichert unter "comfort", wie jeder Komfort-Helfer von Haus
-- aus AUS; geht ohne Oberflaeche.
--
-- ENTSCHIEDEN MIT DEM SPIELER (07.10.2026):
--   * Verlauf nur fuer diese Sitzung: nichts davon landet in den
--     gespeicherten Daten - die Datei liest auch die Companion-App, und
--     private Nachrichten gehoeren da nicht hinein.
--   * Nur Fluestern und Battle.net-Fluestern, nicht Gilde oder Gruppe.
--
-- NEU ENTSCHIEDEN (6.19.1.0, Beta-Test: "Whisper sollen nicht parallel auch
-- im Chat zu sehen sein. Dafuer ist dann wirklich dieses Messenger
-- Fenster."): bis 6.19.0.1 stand alles auch im Chat. Jetzt blendet ein
-- Chatfilter des Spiels (AddMessageEventFilter) Gefluestertes im Chat aus -
-- ausgeblendet, nie umgeschrieben, und NUR, was das Fenster selbst lesen
-- konnte (MS.Capturable): Geheimes bleibt im Chat, sonst stuende es
-- nirgends. Folge, die das Spiel bestimmt: Die Taste "Antworten" (R) kennt
-- nur, was der Chat gezeigt hat - den Absender selbst eintragen hiesse,
-- die Chatzeile des Spiels zu "verunreinigen" (taint), und dann sperrt
-- das Spiel /cast & Co. aus ihr heraus. Seit 6.19.1.2 haengt WeintCodex
-- sich hinten an die Taste (MS.OnReply): Fenster beim zuletzt Fluesternden
-- auf, die Chatzeile notfalls neu mit "/w Name" - wie der Klick in die
-- Antwortzeile.
--   * Im Kampf klappt das Fenster ein (versteckt) und geht danach wieder
--     auf; das Symbol zaehlt solange die Ungelesenen.
--   * "/w Name" in der Chatzeile oder ein Klick auf einen Namen oeffnet
--     das Gespraech im Fenster. Die Chatzeile bleibt dabei unberuehrt -
--     WeintCodex liest nur ihre Attribute (chatType, tellTarget).
--   * Ein eigenes Symbol (ziehbar) oeffnet das Fenster jederzeit.
--
-- ANTWORTEN: Selbst fluestern darf ein Addon auf Forever vielleicht nicht -
-- an die Gilde ist es gemessen gesperrt (ADDON_ACTION_BLOCKED, 6.10.4.6).
-- Darum oeffnet ein Klick in die Antwortzeile ab Werk die Chatzeile des
-- Spiels mit "/w Name" - dort schreibst du, Enter sendet, und das Spiel
-- sendet selbst. "Direkt aus dem Fenster senden" (msgDirect, ab Werk aus,
-- UNGEMESSEN) versucht es selbst; meldet das Spiel ADDON_ACTION_BLOCKED,
-- schaltet WeintCodex es ab, merkt sich die Messung und gibt den Text an
-- die Chatzeile weiter.
--
-- MARKIEREN (6.19.0.1, Beta-Test: "Saetze markieren und kopieren"): das
-- Nachrichtenfeld des Spiels (ScrollingMessageFrame) kann keinen Text
-- markieren. Der Knopf "Markieren" tauscht den Verlauf gegen ein Textfeld
-- nur zum Lesen, ohne Farben und Link-Kodes - mit der Maus markieren,
-- Strg+C kopiert, Esc oder der Knopf kehrt zurueck.
--
-- SPERRE DES SPIELS: Im Kampf gegen Bosse u. a. kann der Client
-- Chatnachrichten fuer Addons geheim halten. Geheimes wird nie gelesen -
-- es steht im Chat, und das Fenster zaehlt nur, wie viele es waren.
--------------------------------------------------

local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local F = WeintCodex.Fonts
local KEY = "comfort"

WeintCodex.UIMessenger = {}
local MS = WeintCodex.UIMessenger

MS.DEFAULTS = {
    msgOn       = true,   -- der Helfer
    msgCombat   = false,  -- auch im Kampf offen (sonst einklappen, danach wieder auf)
    msgOutgoing = true,   -- auch aufgehen, wenn du selbst jemandem fluesterst
    msgStamps   = true,   -- Uhrzeit vor jeder Zeile
    msgStayTyping = false,  -- 6.30.55.7: nach Enter im Feld bleiben (ab Werk aus)
    msgEnterBack = false,   -- 1.1.6.0: Enter oeffnet nach dem Senden wieder das Gespraech (ab Werk aus)
    msgDirect   = true,   -- selbst senden; 6.30.34.0 ab Werk an (sperrt das Spiel, schaltet es sich ab)
    msgHideChat = true,   -- Gefluestertes nur im Fenster, nicht im Chat (6.19.1.0)
    msgIcon     = true,   -- Symbol zum Oeffnen (6.19.1.0)
    msgKeep     = true,   -- 6.30.43.0: Verlauf der letzten 7 Tage behalten (je Charakter)
    -- 6.30.36.0 (Wunsch: "Schriftfarbe, Schriftart etc."):
    -- 1.1.11.2 (Meldung: "im Whisper wird gefiltert, in der Gruppe nicht"):
    -- ab Werk die Schrift des Spiels - Plex Sans hat keine Zeichen wie
    -- ♥ ★ ♪ und nichts Japanisches/Koreanisches, das Spiel laesst sie weg.
    msgFont     = "game",
    msgSize     = 12,
    msgColorIn  = K.ColorDefault("textBright"),
    msgColorOut = K.ColorDefault("textNormal"),
    msgColorMe  = K.ColorDefault("accent"),
}

-- Schriften zur Wahl: Schluessel in WeintCodex.Fonts, dazu die des Spiels.
MS.FONTS = {
    { value = "game",     text = "Schrift des Spiels (Standard, alle Zeichen)" },
    { value = "sans",     text = "IBM Plex Sans" },
    { value = "hudSemi",  text = "IBM Plex Condensed" },
    { value = "inter",    text = "Inter" },
    { value = "roboto",   text = "Roboto Condensed" },
    { value = "fira",     text = "Fira Sans Condensed" },
    { value = "barlow",   text = "Barlow Condensed" },
    { value = "exo",      text = "Exo 2" },
    { value = "serif",    text = "Newsreader (Serif)" },
    { value = "mono",     text = "IBM Plex Mono" },
}
function MS.FontPath()
    local k = K.Get(KEY, "msgFont")
    if k == "game" or k == nil then
        -- die Schrift, in der das Spiel den Chat schreibt
        local obj = _G.rawget(_G, "ChatFontNormal")
        local f = type(obj) == "table" and obj.GetFont and obj:GetFont()
        if type(f) == "string" and f ~= "" then return f end
        return _G.STANDARD_TEXT_FONT or F.sans
    end
    return (type(k) == "string" and F[k]) or F.sans
end
function MS.FontSize()
    local n = tonumber(K.Get(KEY, "msgSize")) or 12
    return math.max(9, math.min(20, n))
end
local function ColorArr(key)
    local c = K.GetColor(KEY, key)
    return { c.r, c.g, c.b }
end
MS.ColorArr = ColorArr

MS.MAX_LINES = 200        -- je Gespraech, nur diese Sitzung
MS.MAX_CONV  = 80         -- so viele Gespraeche ueber alle Charaktere (1.1.32.1: 40 -> 80)
MS.KEEP_DAYS = 7          -- so lange bleibt der Verlauf (msgKeep)
MS.W, MS.H   = 470, 280
MS.LIST_W    = 170
MS.ROW_H     = 36         -- 6.30.34.0: zwei Zeilen - Name, letzte Nachricht
MS.MIN_W, MS.MIN_H = 440, 220
MS.MAX_W, MS.MAX_H = 900, 700
MS.GROUP_GAP = 120        -- so lange (s) gilt eine Folge desselben Absenders als ein Block
MS.BLOCK_WINDOW = 1
MS.SEEN_EVERY = 0.2       -- so oft fragt das offene Fenster, ob die Maus darueber liegt (s)       -- so lange nach einem Sendeversuch zaehlt eine Sperrmeldung (s)

local SETTING = { keep = "msgKeep", combat = "msgCombat", outgoing = "msgOutgoing", stamps = "msgStamps", direct = "msgDirect",
                  hide = "msgHideChat", icon = "msgIcon" }
local function Get(k) return K.Get(KEY, SETTING[k] or k) end
function MS.Active() return K.IsActive(KEY) and K.Get(KEY, "msgOn") and true or false end

local function Clock() return (_G.GetTime and K.Plain(_G.GetTime())) or 0 end
local function Time() return (_G.time and _G.time()) or 0 end
local function Say(text) print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. text) end

--------------------------------------------------
-- Gespraeche (nur im Speicher dieser Sitzung)
--------------------------------------------------

local conv = {}           -- [key] = { key, name, target, bn, class, lines, unread }
local order = {}          -- Schluessel, neuestes zuerst
MS.conv, MS.order = conv, order
MS.locked = 0             -- geheim gebliebene Nachrichten (nur im Chat)

local function MyRealm()
    local r = WeintCodex.RealmNameNormalized()
    return type(r) == "string" and r or nil
end

-- "Name-Realm" -> "Name", wenn es der eigene Realm ist.
function MS.Short(name)
    if type(name) ~= "string" then return nil end
    local n, r = name:match("^([^%-]+)%-(.+)$")
    if n and (r == MyRealm() or (MyRealm() == nil)) then return n end
    return name
end

local function Touch(key)
    for i = #order, 1, -1 do
        if order[i] == key then table.remove(order, i) end
    end
    table.insert(order, 1, key)
    -- 1.1.32.1: erst das aelteste, das niemand vermisst. Vorher fiel auch
    -- Angehefteten oder dem offenen Gespraech der Verlauf weg.
    while #order > MS.MAX_CONV do
        local drop
        for pass = 1, 2 do
            for i = #order, 2, -1 do
                local c = conv[order[i]]
                if not c or (not c.pinned and order[i] ~= MS.current
                    and (pass == 2 or (c.unread == 0 and not c.draft))) then drop = i break end
            end
            if drop then break end
        end
        conv[table.remove(order, drop or #order)] = nil
    end
end

-- Das gewaehlte Gespraech wechseln - nur hier (1.1.32.1). Halb Getipptes
-- gehoert dem Gespraech, in dem es steht: vorher blieb es im Feld, wenn das
-- Fenster bei jemand anderem aufging, und Enter schickte es dem Falschen.
local function Current(key)
    if key == MS.current then return end
    local box = MS.input
    if box then
        local was, new = conv[MS.current or ""], conv[key or ""]
        local text = K.Plain(box:GetText())
        text = type(text) == "string" and text or ""
        if was then was.draft = text:find("%S") and text or nil end
        local want = new and new.draft or ""
        if text ~= want then box:SetText(want) end
    end
    MS.current = key
end
MS.SetCurrent = Current

-- 6.30.46.0 (Beta-Test: "den Verlauf nur sehen, wenn ich auf Verlauf
-- klicke"): Liste und Gespraech zeigen nur diese Sitzung. Gespeichertes
-- (restored) steht erst dann in der Liste, wenn in dieser Sitzung etwas
-- dazukommt (c.live) oder es aus dem Verlauf geoeffnet wird (c.showAll);
-- im Gespraech dann nur Zeilen dieser Sitzung - ausser aus dem Verlauf.
MS.sessionStart = (_G.time and _G.time()) or 0
function MS.Visible(c) return c ~= nil and (not c.restored or c.live or c.showAll) and true or false end
local vis = {}
function MS.VisibleOrder()
    for i = #vis, 1, -1 do vis[i] = nil end
    -- Im Verlauf: alle Gespraeche, auch die gespeicherten (6.30.47.0).
    -- 1.1.0.3: Angeheftete zuerst, sonst wie zuletzt geschrieben.
    for pass = 1, 2 do
        for _, key in ipairs(order) do
            local c = conv[key]
            if (MS.historyMode or MS.Visible(c)) and ((pass == 1) == (c and c.pinned == true)) then vis[#vis + 1] = key end
        end
    end
    return vis
end
function MS.ShownLines(c, out)
    out = out or {}
    for i = #out, 1, -1 do out[i] = nil end
    for _, l in ipairs(c and c.lines or {}) do
        if c.showAll or not c.restored or (l.t or 0) >= MS.sessionStart then out[#out + 1] = l end
    end
    return out
end

-- 1.1.32.1: den Namen eines Battle.net-Freundes gibt der Client als
-- Platzhalter heraus ("|Kq12|k", in der Beschreibung des Clients
-- "kstringAuroraName"). Die Nummer darin gilt nur fuer diese Sitzung -
-- gespeichert zeigte sie spaeter auf irgendeinen Freund. Ein Platzhalter
-- beweist darum nie, dass es dieselbe Person ist.
MS.BN_UNKNOWN = "Battle.net-Freund"
function MS.IsBNToken(name)
    return type(name) ~= "string" or name == MS.BN_UNKNOWN or name:find("|K", 1, true) ~= nil
end

-- Ist das gespeicherte Gespraech `old` dieselbe Person?
local function SameFriend(old, name, target, hash)
    if type(target) == "number" and old.target == target then return true end
    if hash and old.tagHash then return hash == old.tagHash end
    return old.name == name and not MS.IsBNToken(name)
end

function MS.Ensure(key, name, target, bn)
    local c = conv[key]
    if not c and bn and name then
        -- Battle.net: die Nummer gilt nur eine Sitzung - ein gespeichertes
        -- Gespraech derselben Person wird das neue.
        local hash = type(target) == "number" and MS.TagHashOf(target) or nil
        for k, old in pairs(conv) do
            if old.bn and old.restored and SameFriend(old, name, target, hash) and (old.char == nil or old.char == MS.Me()) then
                conv[k] = nil
                for i = #order, 1, -1 do if order[i] == k then table.remove(order, i) end end
                if MS.current == k then MS.current = key end
                old.key = key
                c = old
                conv[key] = c
                break
            end
        end
    end
    if not c then
        c = { key = key, name = name, target = target, bn = bn, lines = {}, unread = 0 }
        conv[key] = c
    end
    if target ~= nil then c.target = target end
    if name then c.name = name c.stale = nil end
    if bn and type(target) == "number" and not c.tagHash then c.tagHash = MS.TagHashOf(target) end
    Touch(key)
    return c
end

-- kind: "in", "out", "sys"
-- id: die Nummer der Chatzeile (nur diese Sitzung, nie gespeichert).
function MS.Add(c, kind, text, id)
    c.live = true
    local lines = c.lines
    lines[#lines + 1] = { t = Time(), kind = kind, text = text, at = Clock(), id = id }
    while #lines > MS.MAX_LINES do table.remove(lines, 1) end
end

function MS.Close(key)
    conv[key] = nil
    for i = #order, 1, -1 do
        if order[i] == key then table.remove(order, i) end
    end
    if MS.histSel == key then MS.histSel = nil end
    if MS.current == key then Current(MS.VisibleOrder()[1]) end
    MS.Redraw()
    MS.UpdateIcon()
end

-- Das Kreuz in der Liste (1.1.32.1): nimmt das Gespraech nur aus der Liste,
-- im Verlauf steht es weiter. Vorher war mit einem Klick daneben alles weg.
-- Geloescht wird im Verlauf - oder hier, wenn kein Verlauf gefuehrt wird.
function MS.Dismiss(key)
    local c = conv[key or ""]
    if not c then return false end
    if MS.historyMode or not Get("keep") or #c.lines == 0 then MS.Close(key) return true end
    c.live, c.showAll, c.pinned, c.draft = nil, nil, nil, nil
    c.restored, c.unread = true, 0
    if MS.current == key then
        if MS.input then MS.input:SetText("") end
        Current(MS.VisibleOrder()[1])
    end
    MS.Redraw()
    MS.UpdateIcon()
    return true
end

local function ClassOf(guid)
    guid = K.Plain(guid)
    if type(guid) ~= "string" or not _G.GetPlayerInfoByGUID then return nil end
    local ok, locClass, class, locRace = pcall(_G.GetPlayerInfoByGUID, guid)
    class = ok and K.Plain(class) or nil
    locClass, locRace = ok and K.Plain(locClass) or nil, ok and K.Plain(locRace) or nil
    return type(class) == "string" and class or nil,
           type(locClass) == "string" and locClass or nil, type(locRace) == "string" and locRace or nil
end
MS.ClassOf = ClassOf

--------------------------------------------------
-- 1.1.0.3 (Spieler: "Messenger besser" - Aussehen, Liste, Schnellaktionen)
--------------------------------------------------
-- Gilde: Namen aus der Gildenliste des Spiels, gelesen ausserhalb des
-- Kampfes bei GUILD_ROSTER_UPDATE. Gruppe: UnitInParty/UnitInRaid mit
-- dem Namen. Was der Client nicht sagt, steht nicht da.
MS.guildNames = {}
function MS.ScanGuild()
    local names = MS.guildNames
    for k in pairs(names) do names[k] = nil end
    if not (_G.IsInGuild and K.Bool(K.Plain(_G.IsInGuild()), false)) then return 0 end
    local n = _G.GetNumGuildMembers and K.Plain(_G.GetNumGuildMembers()) or 0
    local count = 0
    for i = 1, (type(n) == "number" and n or 0) do
        local name = K.Plain(_G.GetGuildRosterInfo(i))
        if type(name) == "string" then
            names[name] = true
            local short = name:match("^([^%-]+)")
            if short then names[short] = true end
            count = count + 1
        end
    end
    return count
end

function MS.Relation(c)
    if type(c) ~= "table" or c.bn or type(c.target) ~= "string" then return nil end
    local t = c.target
    local function In(f) return _G[f] and K.Bool(K.Plain(_G[f](t)), false) or false end
    if In("UnitInRaid") or In("UnitInParty") then return "group" end
    if MS.guildNames[t] or MS.guildNames[c.name or ""] then return "guild" end
    return nil
end
MS.RELATION = { group = { "Gruppe", "info" }, guild = { "Gilde", "success" } }

-- Anheften: angeheftete Gespraeche stehen oben in der Liste.
function MS.TogglePin(key)
    local c = conv[key]
    if not c then return false end
    c.pinned = not c.pinned or nil
    MS.Redraw()
    return c.pinned == true
end

-- Schnellaktionen. Alles davon ist fuer Addons frei (kein geschuetzter
-- Aufruf); was fehlt, steht nicht da.
function MS.Invite(c)
    local fn = (_G.C_PartyInfo and _G.C_PartyInfo.InviteUnit) or _G.InviteUnit
    if not (c and not c.bn and type(c.target) == "string" and fn) then return false end
    return pcall(fn, c.target)
end
function MS.AddFriend(c)
    local fl = _G.C_FriendList
    if not (c and not c.bn and type(c.target) == "string" and fl and fl.AddFriend) then return false end
    return pcall(fl.AddFriend, c.target)
end
function MS.Ignore(c)
    local fl = _G.C_FriendList
    if not (c and not c.bn and type(c.target) == "string" and fl and fl.AddIgnore) then return false end
    return pcall(fl.AddIgnore, c.target)
end

-- Tagestrenner im Gespraech: "Heute", "Gestern" oder das Datum.
function MS.DaySep(t)
    if not _G.date or not t then return nil end
    local d, today = _G.date("%Y%m%d", t), _G.date("%Y%m%d", Time())
    if d == today then return "Heute" end
    if d == _G.date("%Y%m%d", Time() - 86400) then return "Gestern" end
    return _G.date("%d.%m.%Y", t)
end

--------------------------------------------------
-- Zeilen
--------------------------------------------------

local function Hex(col) return string.format("ff%02x%02x%02x", col[1] * 255, col[2] * 255, col[3] * 255) end

function MS.NameText(c)
    local cc = c.class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[c.class]
    if cc and cc.colorStr then return "|c" .. cc.colorStr .. c.name .. "|r" end
    return c.name
end

-- Der Spielerlink wie im Chat: Rechtsklick oeffnet ueber SetItemRef dasselbe
-- Menue des Spiels (Einladen, Fluestern, Ziel, Melden ...).
function MS.PlayerLink(c)
    if type(c) ~= "table" or type(c.target) == "nil" then return nil end
    if c.bn then
        return "BNplayer:" .. tostring(c.name) .. ":" .. tostring(c.target) .. ":0:BN_WHISPER:" .. tostring(c.name)
    end
    return "player:" .. tostring(c.target)
end

function MS.LinkedName(c)
    local link = MS.PlayerLink(c)
    if not link then return MS.NameText(c) end
    return "|H" .. link .. "|h" .. MS.NameText(c) .. "|h"
end

-- Kontextmenue zum Gespraech (Rechtsklick auf die Liste oder den Namen).
function MS.OpenMenu(c)
    local link = MS.PlayerLink(c)
    if not link or not _G.SetItemRef then return false end
    return WeintCodex.UIErrors.OwnMenu(tostring(c.name), _G.SetItemRef, link,
        "|H" .. link .. "|h" .. tostring(c.name) .. "|h", "RightButton")
end

-- Klick auf einen Link im Text. Namen (1.1.39.1): Rechtsklick wie in der
-- Liste. Linksklick ging bis dahin an SetItemRef - das Spiel oeffnete seine
-- Chatzeile aus WeintCodex heraus, genau das, was der Messenger nie darf
-- (s. OpenGameReply). Jetzt die Schreibmarke ins eigene Feld. Mit
-- Umschalttaste und bei allen anderen Links wie im Chat.
function MS.ClickLink(link, text, button)
    -- 1.2.0.1: "Nachricht anzeigen" bei moeglicherweise Anstoessigem.
    if type(link) == "string" then
        local id = link:match("^censoredmessage:(%d+)")
        if id then return MS.Reveal(tonumber(id)) end
        local what, held = link:match("^wccau:(%a+):(%d+)$")
        if what then return MS.Held(what, tonumber(held)) end
    end
    if not _G.SetItemRef then return end
    if type(link) == "string" and (link:find("^player:") or link:find("^BNplayer:")) then
        local c = conv[MS.current or ""]
        if button == "RightButton" then
            return WeintCodex.UIErrors.OwnMenu(tostring(c and c.name or link:match("^%a+:([^:]+)")), _G.SetItemRef, link, text, button)
        end
        if not (_G.IsModifiedClick and K.Bool(K.Plain(_G.IsModifiedClick()), false)) then
            return MS.FocusOrReply(MS.current)
        end
    end
    pcall(_G.SetItemRef, link, text, button)
end

-- prev: die Zeile davor. Schreibt dieselbe Person kurz danach weiter,
-- steht ihr Name nicht noch einmal da (wie in einem Messenger, 6.30.34.0).
-- Uhrzeit, aelter als heute mit Datum (gespeicherter Verlauf, 6.30.43.0).
function MS.Stamp(t)
    if not _G.date then return "" end
    if _G.date("%Y%m%d", t) ~= _G.date("%Y%m%d", Time()) then return _G.date("%d.%m. %H:%M", t) end
    return _G.date("%H:%M", t)
end

function MS.SameBlock(prev, line)
    return type(prev) == "table" and prev.kind == line.kind and line.kind ~= "sys"
        and (line.t or 0) - (prev.t or 0) <= MS.GROUP_GAP
end

function MS.Format(c, line, prev)
    if MS.SameBlock(prev, line) then
        local col = ColorArr(line.kind == "out" and "msgColorOut" or "msgColorIn")
        local pad = (Get("stamps") and _G.date) and "|c" .. Hex(C.textMuted) .. MS.Stamp(line.t) .. "|r  " or ""
        return pad .. "|c" .. Hex(col) .. line.text .. "|r" .. MS.HeldText(line)
    end
    local out = ""
    if Get("stamps") and _G.date then
        out = "|c" .. Hex(C.textMuted) .. MS.Stamp(line.t) .. "|r  "
    end
    if line.kind == "sys" then
        return out .. "|c" .. Hex(C.textMuted) .. line.text .. "|r"
    end
    local who = line.kind == "out" and ("|c" .. Hex(ColorArr("msgColorMe")) .. "Du|r") or MS.LinkedName(c)
    local col = ColorArr(line.kind == "out" and "msgColorOut" or "msgColorIn")
    return out .. who .. ": |c" .. Hex(col) .. line.text .. "|r" .. MS.HeldText(line)
end

--------------------------------------------------
-- Fenster
--------------------------------------------------

local win, list, smf, input, title, sub, foot, copy, copyEdit, markBtn, histBtn
local rows = {}
MS.copyMode = false

-- Eine Zeile als reiner Text (zum Kopieren): ohne Farben, Bilder, Link-Kodes.
function MS.PlainLine(c, line)
    local t = ""
    if Get("stamps") and _G.date then t = MS.Stamp(line.t) .. " " end
    local text = (line.text or ""):gsub("|H.-|h(.-)|h", "%1")
    if line.kind == "sys" then return K.PlainText(t .. text) end
    return K.PlainText(t .. (line.kind == "out" and "Du" or c.name) .. ": " .. text)
end

function MS.PlainHistory(c)
    if not c then return "" end
    local out = {}
    for i, line in ipairs(MS.ShownLines(c)) do out[i] = MS.PlainLine(c, line) end
    return table.concat(out, "\n")
end

-- Tooltip einer Listenzeile: was in der schmalen Liste keinen Platz hat.
function MS.RowTip(r)
    local c = conv[r.key or ""]
    if not c then return end
    local rel, rcv = MS.RELATION[MS.Relation(c) or ""], MS.Receiver(c)
    GameTooltip:SetOwner(r, "ANCHOR_LEFT")
    GameTooltip:SetText(MS.NameText(c), 1, 1, 1)
    local about = c.bn and "Battle.net" or "Flüstern im Spiel"
    if rel then about = about .. " · " .. rel[1] end
    if c.pinned then about = about .. " · angeheftet" end
    if rcv then about = about .. " · erhalten mit " .. rcv end
    GameTooltip:AddLine(about, 0.7, 0.7, 0.75, true)
    local last = c.lines[#c.lines]
    if last then
        GameTooltip:AddLine((last.kind == "out" and "Du: " or "") .. MS.PlainText(last.text), 0.9, 0.9, 0.92, true)
    end
    if c.draft then GameTooltip:AddLine("Entwurf: " .. MS.PlainText(c.draft), unpack(C.accent)) end
    GameTooltip:AddLine("Rechtsklick: Menü · Alt+Klick: " .. (c.pinned and "lösen" or "anheften"), 0.7, 0.7, 0.75, true)
    GameTooltip:Show()
end

-- Ohne Farben, Bilder und Link-Kodes.
function MS.PlainText(text)
    return K.PlainText(((text or ""):gsub("|H.-|h(.-)|h", "%1")))
end

-- Bildlauf (1.1.32.1). Jedes Zeichnen leerte das Feld und sprang ans Ende:
-- wer weiter oben las, verlor bei jeder Nachricht die Stelle.
function MS.ScrollOffset()
    local o = smf and smf.GetScrollOffset and K.Plain(smf:GetScrollOffset())
    return type(o) == "number" and o or 0
end

-- Sieht man die neueste Nachricht dieses Gespraechs gerade?
function MS.Watching(key)
    return (win and K.Bool(win:IsShown(), false) and key == MS.current and not MS.historyMode
        and not MS.copyMode and MS.ScrollOffset() == 0) and true or false
end

local drawn = { after = 0 }
-- line: die Nachricht dahinter (nil bei Trennern).
local function Emit(text, line)
    smf:AddMessage(text)
    drawn.after = drawn.after + 1
    if line then
        if line == drawn.tail then drawn.found, drawn.after = true, 0 end
        drawn.last = line
    end
end

local function BeginDraw()
    local view = MS.historyMode and ("h:" .. tostring(MS.histSel or "*")) or ("c:" .. tostring(MS.current))
    drawn.offset = (view == drawn.view and not MS._toBottom) and MS.ScrollOffset() or 0
    if view ~= drawn.view or MS._toBottom then drawn.new = false end
    MS._toBottom = nil
    drawn.view, drawn.tail, drawn.last, drawn.found, drawn.after = view, drawn.last, nil, false, 0
    smf:Clear()
end

local function EndDraw()
    if drawn.offset > 0 then
        local more = drawn.found and drawn.after or 0
        if more > 0 then drawn.new = true end
        if smf.SetScrollOffset then smf:SetScrollOffset(drawn.offset + more) end
    end
    MS.UpdateJump()
end

-- "Neue Nachricht": nur, wenn man weiter oben liest und unten etwas dazukam.
function MS.UpdateJump()
    if not MS.jump then return end
    if MS.ScrollOffset() == 0 then drawn.new = false end
    MS.jump:SetShown(drawn.new == true and not MS.copyMode)
end

local function NewRow(i)
    local r = CreateFrame("Button", nil, list)
    r:SetSize(MS.LIST_W, MS.ROW_H)
    r:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -(i - 1) * MS.ROW_H)
    r:EnableMouseWheel(true)
    r:SetScript("OnMouseWheel", function(_, d) MS.ScrollList(d) end)
    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints(r)
    r.mark = r:CreateTexture(nil, "ARTWORK")
    r.mark:SetSize(2, MS.ROW_H)
    r.mark:SetPoint("LEFT", r, "LEFT", 0, 0)
    local a = C.accent
    r.mark:SetColorTexture(a[1], a[2], a[3], 1)
    -- 1.1.32.1: oben Name und Zeit, unten Text und Ungelesenes - jedes hat
    -- seinen Platz. Vorher lag "angeheftet" auf dem Namen und die Zahl auf
    -- der Uhrzeit. Gilde, Gruppe und der ganze Text stehen im Tooltip.
    -- Herkunft (6.30.37.0): "BN" blau oder "W" rosa vor dem Namen.
    r.kind = K.NewText(r, 9)
    r.kind:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -7)
    r.kind:SetWidth(16)
    r.kind:SetJustifyH("LEFT")
    local pm = C.textMuted
    r.time = K.NewText(r, 10)
    r.time:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -6)
    r.time:SetJustifyH("RIGHT")
    r.time:SetTextColor(pm[1], pm[2], pm[3])
    r.label = K.NewText(r, 12)
    r.label:SetPoint("TOPLEFT", r, "TOPLEFT", 26, -5)
    r.label:SetPoint("TOPRIGHT", r, "TOPRIGHT", -52, -5)
    r.label:SetJustifyH("LEFT")
    r.label:SetWordWrap(false)
    -- Zweite Zeile: die letzte Nachricht (6.30.34.0).
    r.preview = K.NewText(r, 10)
    r.preview:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -21)
    r.preview:SetPoint("TOPRIGHT", r, "TOPRIGHT", -44, -21)
    r.preview:SetJustifyH("LEFT")
    r.preview:SetWordWrap(false)
    r.preview:SetTextColor(pm[1], pm[2], pm[3])
    -- Ungelesen als Flaeche im Akzent (1.1.0.3, vorher nur eine Zahl).
    r.pill = r:CreateTexture(nil, "ARTWORK")
    r.pill:SetSize(18, 14)
    r.pill:SetPoint("TOPRIGHT", r, "TOPRIGHT", -22, -20)
    r.pill:Hide()
    r.badge = K.NewText(r, 10)
    r.badge:SetPoint("CENTER", r.pill, "CENTER", 0, 0)
    -- Angeheftet: ein Punkt im Akzent, dort, wo sonst die Zahl steht.
    r.pin = r:CreateTexture(nil, "ARTWORK")
    r.pin:SetSize(6, 6)
    r.pin:SetPoint("CENTER", r.pill, "CENTER", 4, 0)
    r.pin:SetTexture(K.MEDIA .. "disc")
    r.pin:SetVertexColor(a[1], a[2], a[3], 1)
    r.pin:Hide()
    r.x = CreateFrame("Button", nil, r)
    r.x:SetSize(16, 16)
    r.x:SetPoint("TOPRIGHT", r, "TOPRIGHT", -3, -19)
    r.x.t = K.NewText(r.x, 12)
    r.x.t:SetPoint("CENTER", r.x, "CENTER", 0, 0)
    r.x.t:SetText("\195\151")
    r.x.t:SetTextColor(pm[1], pm[2], pm[3])
    r.x:SetScript("OnClick", function(self) MS.Dismiss(self:GetParent().key) end)
    r.x:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText((MS.historyMode or not Get("keep")) and "Gespräch löschen" or "Aus der Liste nehmen", 1, 1, 1)
        if not MS.historyMode and Get("keep") then GameTooltip:AddLine("Im Verlauf bleibt es stehen.", 0.7, 0.7, 0.75, true) end
        GameTooltip:Show()
    end)
    r.x:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r:SetScript("OnEnter", function(self) MS.RowTip(self) end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    if r.RegisterForClicks then r:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    r:SetScript("OnClick", function(self, button)
        if button == "LeftButton" and _G.IsAltKeyDown and K.Bool(K.Plain(_G.IsAltKeyDown()), false) then
            MS.TogglePin(self.key)
            return
        end
        if button == "RightButton" then
            MS.OpenMenu(conv[self.key])
        else
            if MS.historyMode then MS.HistorySelect(self.key) else MS.Select(self.key) end
        end
    end)
    rows[i] = r
    return r
end

-- 1.0.8.6 (Fehlerbericht: "Blockiert: SendChatMessage()" aus der Chatzeile
-- des Spiels, im Kampf im Dungeon, Messenger offen): oeffnet oder verlaesst
-- WeintCodex die Chatzeile des Spiels (OpenChat, Fokus nehmen), laeuft deren
-- Code aus WeintCodex heraus - sie gilt als verunreinigt, und im Kampf sperrt
-- das Spiel danach das Senden aus ihr. Im Kampf fasst der Messenger sie
-- darum nie an: Enter und R gehoeren dann allein dem Spiel, und was nicht
-- direkt gesendet werden darf, bleibt im Feld des Messengers stehen.
local function Fighting()
    return _G.InCombatLockdown and K.Bool(K.Plain(_G.InCombatLockdown()), false) or false
end
MS.Fighting = Fighting
MS.stats = MS.stats or {}

-- 1.1.12.1 (Wunsch des Inhabers: "/wcui pruefen soll mit melden, warum ihre
-- Whisper nicht richtig gehen"): kurzes Protokoll je Fluestern - Art,
-- erfasst, im Chat verborgen, Fenster gezeigt, wohin geantwortet. Nie Namen,
-- nie Text.
MS.LOG_MAX = 30
MS.log = MS.log or {}
function MS.Log(text)
    local t = _G.GetTime and K.Plain(_G.GetTime())
    MS.log[#MS.log + 1] = string.format("%8.1f  %s", type(t) == "number" and t or 0, tostring(text))
    while #MS.log > MS.LOG_MAX do table.remove(MS.log, 1) end
end
function MS.LogLines(n)
    local out = {}
    for i = math.max(1, #MS.log - (n or 12) + 1), #MS.log do out[#out + 1] = MS.log[i] end
    return out
end
local lastNote
function MS.Note(text)
    if text == lastNote then return end   -- einmal je Kampf genuegt
    lastNote = text
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. text)
end
function MS.ResetNote() lastNote = nil end

-- 1.1.7.0: was nicht in eine Nachricht passt, bleibt im Feld des Messengers
-- (K.ChatSafe schneidet nur an ganzen Stuecken), statt dass die Chatzeile
-- des Spiels es mitten in einem Link abschneidet.
function MS.Leftover(rest)
    if type(rest) ~= "string" or not rest:find("%S") or not input then return false end
    input:SetText(rest)
    MS.stats.leftover = (MS.stats.leftover or 0) + 1
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " "
        .. "Zu lang für eine Nachricht – der Rest steht noch im Messenger.")
    return true
end

-- Name eines Battle.net-Gespraechs, wie ihn die Chatzeile des Spiels als
-- Ziel braucht: vom Client zur Nummer (gilt fuer diese Sitzung), sonst der
-- Absendername der Nachricht. Nie die Nummer selbst.
function MS.BNetName(c)
    if not (c and c.bn) then return nil end
    local id = tonumber(c.target)
    local bn = _G.C_BattleNet
    if id and bn and bn.GetAccountInfoByID then
        local ok, info = pcall(bn.GetAccountInfoByID, id)
        local n = ok and type(info) == "table" and K.Plain(info.accountName) or nil
        if type(n) == "string" and n ~= "" then return n end
    end
    if type(c.name) == "string" and c.name ~= "" and not tonumber(c.name) then return c.name end
    return nil
end

-- 1.1.12.2 (Inhaber, Bild: "Svalbra: Antworten geht erst wieder, wenn eine
-- neue Nachricht kommt" - nach dem Neuladen fuer das Update): ein
-- Battle.net-Gespraech aus dem Verlauf hat keine Nummer (sie gilt nur eine
-- Sitzung und wird nie gespeichert). Jetzt sucht WeintCodex den Freund in
-- der Freundesliste des Spiels: ueber einen Pruefwert seines BattleTags
-- (gespeichert nur als Zahl, nie der BattleTag selbst), sonst ueber den
-- Kontonamen - nur, wenn genau EIN Freund passt. Sonst bleibt es beim
-- Hinweis; nie ein geratener Empfaenger.
function MS.TagHash(tag)
    if type(tag) ~= "string" or tag == "" then return nil end
    local h = 5381
    for i = 1, #tag do h = (h * 33 + tag:byte(i)) % 4294967296 end
    return string.format("%08x", h)
end

function MS.TagHashOf(id)
    local bn = _G.C_BattleNet
    id = tonumber(id)
    if not (id and bn and bn.GetAccountInfoByID) then return nil end
    local ok, info = pcall(bn.GetAccountInfoByID, id)
    local tag = ok and type(info) == "table" and K.Plain(info.battleTag) or nil
    return MS.TagHash(tag)
end

function MS.ResolveBN(c)
    if not (c and c.bn) then return false end
    if type(c.target) == "number" or (type(c.target) == "string" and c.target ~= "") then return true end
    local bn = _G.C_BattleNet
    local numF = _G.BNGetNumFriends
    if not (bn and bn.GetFriendAccountInfo and numF) then return false end
    local okN, n = pcall(numF)
    n = okN and tonumber(K.Plain(n)) or 0
    local byTag, byName, names = nil, nil, 0
    for i = 1, n do
        local ok, acc = pcall(bn.GetFriendAccountInfo, i)
        if ok and type(acc) == "table" then
            local id = K.Plain(acc.bnetAccountID)
            if type(id) == "number" then
                if c.tagHash and MS.TagHash(K.Plain(acc.battleTag)) == c.tagHash then byTag = id end
                local an = K.Plain(acc.accountName)
                if type(an) == "string" and an == c.name and not MS.IsBNToken(an) then byName, names = id, names + 1 end
            end
        end
    end
    local id = byTag or (names == 1 and byName) or nil
    MS.Log("Battle.net-Gespräch aus dem Verlauf: Freund "
        .. (byTag and "über BattleTag gefunden" or (id and "über den Namen gefunden")
            or (names > 1 and "mehrdeutig – nicht gewählt" or "nicht gefunden")))
    if not id then return false end
    c.target = id
    c.tagHash = c.tagHash or MS.TagHashOf(id)
    if c.stale or MS.IsBNToken(c.name) then
        c.stale = nil
        c.name = MS.BNetName(c) or c.name
    end
    return true
end

-- Gespeicherte Battle.net-Gespraeche ohne gueltigen Namen: den Freund ueber
-- seinen Pruefwert suchen. Beim Einloggen ist die Freundesliste oft noch
-- leer, darum erst beim Oeffnen und hoechstens alle paar Sekunden.
MS.NAMES_EVERY = 5
local namesAt = -1e9
function MS.FixNames()
    if Clock() - namesAt < MS.NAMES_EVERY then return 0 end
    namesAt = Clock()
    local n = 0
    for _, c in pairs(conv) do
        if c.stale and c.tagHash and MS.ResolveBN(c) then n = n + 1 end
    end
    return n
end

-- 1.1.18.0 (Fehlerbericht, 10x seit 14.12.: "ChatFrameUtil.lua:638: attempt
-- to compare local 'value' (a secret string value, while execution tainted by
-- 'WeintCodex')" in GetLastTellTarget, Taste R im Kampf): OEFFNET WeintCodex
-- die Chatzeile des Spiels (OpenChat, SendBNetTell), schreibt das Spiel dabei
-- LAST_ACTIVE_CHAT_EDIT_BOX/ACTIVE_CHAT_EDIT_BOX aus WeintCodex heraus. Jeder
-- spaetere Zugriff des Spiels liest sie - und schreibt sie wieder, nun selbst
-- verunreinigt. Das heilt bis zum Neuladen nicht. Im Kampf ist der Name des
-- letzten Fluesternden geheim, und ReplyTell scheitert am Vergleich (Code des
-- Spiels: ChooseBoxForSend liest LAST_ACTIVE..., GetLastTellTarget vergleicht
-- value ~= ""). Darum oeffnet der Messenger die Chatzeile des Spiels NIE
-- mehr - auch nicht ausserhalb des Kampfes. Antworten: direkt aus dem Fenster
-- oder mit R im Chat (das Spiel selbst). Was nicht gesendet werden konnte,
-- bleibt im Feld.
local function OpenGameReply(c, text)
    if Fighting() then MS.stats.combatKept = (MS.stats.combatKept or 0) + 1 end
    if text and text ~= "" and input then input:SetText(text) end
    MS.stats.chatLineKept = (MS.stats.chatLineKept or 0) + 1
    MS.Log("Antwort über die Chatzeile: nicht geöffnet (WeintCodex fasst sie nicht an)")
    if Fighting() then
        MS.Note("Im Kampf sperrt das Spiel das Senden – nach dem Kampf mit Enter senden, oder antworte mit R im Chat.")
    else
        MS.Note("Senden aus dem Fenster geht gerade nicht – antworte mit R im Chat. Dein Text steht noch im Messenger.")
    end
    return false
end
MS.OpenGameReply = OpenGameReply

-- Textknoepfe mit eigener Flaeche - auf durchsichtigem Aussehen sonst
-- kaum von der Spielwelt zu unterscheiden.
function MS.ButtonFill(b)
    if b._fill then return end
    b._fill = b:CreateTexture(nil, "BACKGROUND")
    b._fill:SetAllPoints(b)
    local s3 = C.surface3
    b._fill:SetColorTexture(s3[1], s3[2], s3[3], 0.95)
end

local function Build()
    if win then return win end
    win = CreateFrame("Frame", "WeintCodexMessenger", UIParent)
    win:SetSize(MS.W, MS.H)
    win:SetFrameStrata("HIGH")
    win:SetToplevel(true)
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:Hide()
    K.Kachel(win, { alpha = 0.96, shadow = 10 })
    MS.BuildEsc()

    list = CreateFrame("Frame", nil, win)
    list:SetPoint("TOPLEFT", win, "TOPLEFT", 1, -1)
    list:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 1, 1)
    list:SetWidth(MS.LIST_W)
    local lb = list:CreateTexture(nil, "BACKGROUND")
    lb:SetAllPoints(list)
    local s1 = C.surface1
    lb:SetColorTexture(s1[1], s1[2], s1[3], 0.9)

    title = K.NewText(win, 14)
    title:SetPoint("TOPLEFT", win, "TOPLEFT", MS.LIST_W + 12, -10)
    title:SetPoint("RIGHT", win, "RIGHT", -200, 0)   -- Platz fuer "Markieren" und x
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    sub = K.NewText(win, 10)
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
    local m = C.textMuted
    sub:SetTextColor(m[1], m[2], m[3])

    local close = CreateFrame("Button", nil, win)
    close:SetSize(24, 22)
    close:SetPoint("TOPRIGHT", win, "TOPRIGHT", -6, -6)
    local x = K.NewText(close, 14)
    x:SetPoint("CENTER", close, "CENTER", 0, 0)
    x:SetTextColor(m[1], m[2], m[3])
    x:SetText("\195\151")
    close:SetScript("OnClick", function() MS.CloseWindow("Kreuz") end)

    markBtn = CreateFrame("Button", nil, win)
    markBtn:SetSize(78, 20)
    markBtn:SetPoint("RIGHT", close, "LEFT", -4, 0)
    markBtn.t = K.NewText(markBtn, 11)
    markBtn.t:SetPoint("CENTER", markBtn, "CENTER", 0, 0)
    markBtn.t:SetTextColor(m[1], m[2], m[3])
    markBtn.t:SetText("Markieren")
    markBtn:SetScript("OnClick", function() MS.SetCopyMode(not MS.copyMode) end)
    markBtn:ClearAllPoints()

    -- Zahnrad (6.30.36.0): direkt zu den Einstellungen des Messengers.
    local gear = CreateFrame("Button", nil, win)
    gear:SetSize(18, 18)
    gear:SetPoint("RIGHT", close, "LEFT", -4, 0)
    gear.tex = gear:CreateTexture(nil, "ARTWORK")
    gear.tex:SetAllPoints(gear)
    gear.tex:SetTexture(K.MEDIA .. "icon_gear")
    gear.tex:SetVertexColor(m[1], m[2], m[3])
    gear:SetScript("OnEnter", function(self)
        local b = C.textBright
        self.tex:SetVertexColor(b[1], b[2], b[3])
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Einstellungen", 1, 1, 1)
        GameTooltip:Show()
    end)
    gear:SetScript("OnLeave", function(self)
        self.tex:SetVertexColor(m[1], m[2], m[3])
        GameTooltip:Hide()
    end)
    gear:SetScript("OnClick", function() MS.OpenSettings() end)
    MS.gear = gear
    -- Verlauf (6.30.45.0, Wunsch: "ein Button Historie, dort alles aufgelistet").
    histBtn = CreateFrame("Button", nil, win)
    histBtn:SetSize(58, 20)
    histBtn.t = K.NewText(histBtn, 11)
    histBtn.t:SetPoint("CENTER", histBtn, "CENTER", 0, 0)
    histBtn.t:SetTextColor(m[1], m[2], m[3])
    histBtn.t:SetText("Verlauf")
    histBtn:SetScript("OnClick", function() MS.SetHistoryMode(not MS.historyMode) end)
    markBtn:SetPoint("RIGHT", gear, "LEFT", -4, 0)
    histBtn:SetPoint("RIGHT", markBtn, "LEFT", -2, 0)
    -- 1.1.0.3 (Spieler: "Buttons auf transparent nicht erkennbar"): Flaeche.
    for _, b in ipairs({ markBtn, histBtn }) do MS.ButtonFill(b) end

    -- 1.1.0.3 (Aussehen): das Gespraech auf eigener, ruhiger Flaeche statt
    -- vor der durchscheinenden Spielwelt; Linie unter dem Kopf im Akzent.
    local chatBg = win:CreateTexture(nil, "BACKGROUND", nil, 2)
    chatBg:SetPoint("TOPLEFT", win, "TOPLEFT", MS.LIST_W + 2, -40)
    chatBg:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -2, 2)
    local s0 = C.bgDark
    chatBg:SetColorTexture(s0[1], s0[2], s0[3], 0.92)
    local headLine = win:CreateTexture(nil, "ARTWORK")
    headLine:SetPoint("TOPLEFT", win, "TOPLEFT", MS.LIST_W + 2, -40)
    headLine:SetPoint("TOPRIGHT", win, "TOPRIGHT", -2, -40)
    headLine:SetHeight(1)
    local hl = K.Highlight()
    headLine:SetColorTexture(hl[1], hl[2], hl[3], 0.5)
    -- Schnellaktionen rechts neben der Unterzeile.
    MS.actions = {}
    local function Action(key, label, tip, fn)
        local b = CreateFrame("Button", nil, win)
        b:SetSize(10, 16)
        b.t = K.NewText(b, 10)
        b.t:SetPoint("CENTER", b, "CENTER", 0, 0)
        b.t:SetText(label)
        b.t:SetTextColor(m[1], m[2], m[3])
        b:SetWidth(math.max(K.Plain(b.t:GetStringWidth()) or 0, WeintCodex.Utf8Len(label) * 6) + 14)
        b:SetScript("OnEnter", function(self)
            local a = C.accent
            self.t:SetTextColor(a[1], a[2], a[3])
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(tip, 1, 1, 1)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function(self) self.t:SetTextColor(m[1], m[2], m[3]) GameTooltip:Hide() end)
        b:SetScript("OnClick", function() local c = conv[MS.current] if c then fn(c) end end)
        b.key = key
        MS.ButtonFill(b)
        MS.actions[#MS.actions + 1] = b
        return b
    end
    local aIgnore = Action("ignore", "Ignorieren", "Auf die Ignorierliste des Spiels", function(c)
        if MS.Ignore(c) then MS.Note(c.name .. " wird ignoriert.") end
    end)
    -- Unten rechts neben dem Griff: oben ist bei 380 px Breite kein Platz.
    aIgnore:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -20, 6)
    local aFriend = Action("friend", "Freund", "Zur Freundesliste des Spiels hinzufügen", function(c)
        if MS.AddFriend(c) then MS.Note(c.name .. " zur Freundesliste hinzugefügt.") end
    end)
    aFriend:SetPoint("RIGHT", aIgnore, "LEFT", -6, 0)
    local aInvite = Action("invite", "Einladen", "In die Gruppe einladen", function(c) MS.Invite(c) end)
    aInvite:SetPoint("RIGHT", aFriend, "LEFT", -6, 0)
    MS.actionLeft = aInvite

    smf = CreateFrame("ScrollingMessageFrame", nil, win)
    smf:SetPoint("TOPLEFT", win, "TOPLEFT", MS.LIST_W + 12, -44)
    smf:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -10, 58)
    smf:SetFont(F.sans, 12, "")
    smf:SetJustifyH("LEFT")
    smf:SetFading(false)
    smf:SetMaxLines(2000)   -- 6.30.45.0: der Verlauf ueber alle Gespraeche
    if smf.SetHyperlinksEnabled then smf:SetHyperlinksEnabled(true) end
    smf:SetScript("OnHyperlinkClick", function(_, link, text, button)
        -- Verlauf: ein Klick auf einen Namen oeffnet das Gespraech.
        local n = type(link) == "string" and tonumber(link:match("^wcmsg:(%d+)$"))
        if n then
            local key = MS.histKeys[n]
            if key then MS.HistorySelect(key) end
            return
        end
        MS.ClickLink(link, text, button)
    end)
    smf:EnableMouseWheel(true)
    smf:SetScript("OnMouseWheel", function(self, d)
        for _ = 1, 2 do
            if d > 0 then self:ScrollUp() else self:ScrollDown() end
        end
        MS.UpdateJump()
    end)
    local jump = CreateFrame("Button", nil, win)
    jump:SetSize(120, 18)
    jump:SetPoint("BOTTOM", smf, "BOTTOM", 0, 2)
    jump:SetFrameLevel((K.Plain(smf:GetFrameLevel()) or 1) + 5)
    jump.bg = jump:CreateTexture(nil, "BACKGROUND")
    jump.bg:SetAllPoints(jump)
    local ja, ji = C.accent, C.ink or C.bgDark
    jump.bg:SetColorTexture(ja[1], ja[2], ja[3], 1)
    jump.t = K.NewText(jump, 11)
    jump.t:SetPoint("CENTER", jump, "CENTER", 0, 0)
    jump.t:SetTextColor(ji[1], ji[2], ji[3])
    jump.t:SetText("Neue Nachricht")
    jump:SetScript("OnClick", function()
        MS._toBottom = true
        MS.MarkRead(MS.current)
        MS.Redraw()
    end)
    jump:Hide()
    MS.jump = jump

    -- Markieren: ein Textfeld nur zum Lesen an derselben Stelle.
    copy = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
    copy:SetPoint("TOPLEFT", smf, "TOPLEFT", 0, 0)
    copy:SetPoint("BOTTOMRIGHT", smf, "BOTTOMRIGHT", -20, 0)
    copy:Hide()
    copyEdit = CreateFrame("EditBox", nil, copy)
    copyEdit:SetMultiLine(true)
    copyEdit:SetMaxLetters(0)
    copyEdit:SetAutoFocus(false)
    copyEdit:SetWidth(MS.W - MS.LIST_W - 52)
    copyEdit:SetFont(F.sans, 12, "")
    local tn = C.textNormal
    copyEdit:SetTextColor(tn[1], tn[2], tn[3])
    copy:SetScrollChild(copyEdit)
    copyEdit:SetScript("OnTextChanged", function(self, user)
        if user then self:SetText(MS._copyText or "") end
    end)
    copyEdit:SetScript("OnEscapePressed", function() MS.SetCopyMode(false) end)

    input = CreateFrame("EditBox", nil, win)
    input:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", MS.LIST_W + 10, 26)
    input:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -10, 26)
    input:SetHeight(24)
    input:SetAutoFocus(false)
    input:SetMaxLetters(255)
    input:SetFont(F.sans, 12, "")
    input:SetTextInsets(6, 6, 0, 0)
    local ib = input:CreateTexture(nil, "BACKGROUND")
    ib:SetAllPoints(input)
    ib:SetColorTexture(s1[1], s1[2], s1[3], 1)
    input:SetScript("OnEditFocusGained", function(self)
        MS.MarkRead(MS.current)
        -- Ohne "direkt senden": hier laesst sich nicht senden, und die
        -- Chatzeile des Spiels oeffnet WeintCodex nicht (s. OpenGameReply).
        if not Get("direct") then
            self:ClearFocus()
            MS.Note("Senden aus dem Fenster ist aus – antworte mit R im Chat.")
        end
    end)
    input:SetScript("OnEnterPressed", function(self)
        local text = self:GetText() or ""
        -- 1.0.7.20 (Rueckmeldung: "nun kann man gar nicht mehr in die Gilde
        -- schreiben, immer geht der Messenger auf"): Enter im leeren Feld
        -- gibt an die Chatzeile des Spiels weiter und beendet den Enter-Weg
        -- bis zur naechsten eigenen Fluesternachricht.
        if not text:find("%S") then
            self:SetText("")
            self:ClearFocus()
            MS.ToGameChat()
            return
        end
        self:SetText("")
        if text ~= "" then MS.Send(MS.current, text) end
        -- 6.30.55.6 (Spieler: "nach dem Senden will ich mich schnell wieder
        -- bewegen, er ist aber noch im Schreibmodus"): wie die Chatzeile des
        -- Spiels - Enter sendet und gibt die Tastatur zurueck. Weiterschreiben:
        -- ins Feld klicken oder R. 6.30.55.7: auf Wunsch bleibt das Feld
        -- aktiv (msgStayTyping); Enter auf leerem Feld gibt immer frei.
        if text ~= "" and Get("msgStayTyping") and self.SetFocus then self:SetFocus() else self:ClearFocus() end
    end)
    -- Platzhalter (6.30.34.0): woran man sieht, wohin es geht.
    input.hint = K.NewText(input, 12)
    input.hint:SetPoint("LEFT", input, "LEFT", 6, 0)
    local hm = C.textDim or C.textMuted
    input.hint:SetTextColor(hm[1], hm[2], hm[3])
    input:HookScript("OnTextChanged", function(self) MS.UpdateHint() end)
    input:HookScript("OnEditFocusLost", function() MS.UpdateHint() end)
    input:SetScript("OnEscapePressed", function(self) MS.enterKey = nil self:ClearFocus() end)
    -- 6.87.1.0 (Wunsch: "Shift-Linksklick auf einen Gegenstand verlinkt ihn
    -- wie im Spiel"): das Spiel reicht Links an die Chatzeile weiter; steht
    -- der Cursor im Messenger, landet der Link dort. Nur angehaengt, nichts
    -- des Spiels ersetzt.
    local function Insert(link)
        if type(link) == "string" and link ~= "" and input and input:HasFocus() then
            input:Insert(link)
            MS.linkedAt = _G.GetTime and _G.GetTime() or 0
        end
    end
    if _G.hooksecurefunc then
        if type(_G.ChatEdit_InsertLink) == "function" then pcall(_G.hooksecurefunc, "ChatEdit_InsertLink", Insert) end
        local CFU = _G.ChatFrameUtil
        if type(CFU) == "table" and type(CFU.InsertLink) == "function" then pcall(_G.hooksecurefunc, CFU, "InsertLink", Insert) end
    end
    MS.InsertLink = Insert
    -- 6.87.6.0 (Beta-Test mit Bild: "nach dem Verlinken will er den Stapel
    -- teilen"): ohne aktive Chatzeile des Spiels oeffnet Shift-Klick auf
    -- einen Stapel das Teilen-Fenster. Kam gerade ein Link im Messenger an,
    -- schliesst WeintCodex es gleich wieder - wie beim Verlinken in der Gilde.
    local ssf = _G.StackSplitFrame
    if type(ssf) == "table" and ssf.HookScript then
        ssf:HookScript("OnShow", function(self)
            if MS.linkedAt and (_G.GetTime and _G.GetTime() or 0) - MS.linkedAt < 0.3 then
                MS.linkedAt = nil
                -- 1.0.5.7: nicht self:Cancel() - das schriebe Felder des
                -- Teilen-Fensters aus Addon-Code, die der Klick in die Tasche liest.
                self:Hide()
            end
        end)
    end

    foot = K.NewText(win, 10)
    foot:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", MS.LIST_W + 12, 8)
    foot:SetPoint("RIGHT", win, "RIGHT", -10, 0)
    foot:SetJustifyH("LEFT")
    foot:SetWordWrap(false)
    foot:SetTextColor(m[1], m[2], m[3])

    -- Groesse aendern (6.30.34.0): Griff unten rechts, gemerkt je Profil.
    if win.SetResizable then win:SetResizable(true) end
    if win.SetResizeBounds then pcall(win.SetResizeBounds, win, MS.MIN_W, MS.MIN_H, MS.MAX_W, MS.MAX_H) end
    local grip = CreateFrame("Button", nil, win)
    grip:SetSize(14, 14)
    grip:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -2, 2)
    local gt = grip:CreateTexture(nil, "OVERLAY")
    gt:SetAllPoints(grip)
    gt:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetScript("OnMouseDown", function() if win.StartSizing then win:StartSizing("BOTTOMRIGHT") end end)
    grip:SetScript("OnMouseUp", function()
        win:StopMovingOrSizing()
        local w, h = K.Plain(win:GetWidth()), K.Plain(win:GetHeight())
        if type(w) == "number" and type(h) == "number" then
            K.Set(KEY, "msgW", math.floor(w + 0.5))
            K.Set(KEY, "msgH", math.floor(h + 0.5))
        end
        MS.Resized()
        MS.Redraw()
    end)
    MS.grip = grip
    local sw, sh = tonumber(K.Get(KEY, "msgW")), tonumber(K.Get(KEY, "msgH"))
    if sw and sh then win:SetSize(math.max(MS.MIN_W, math.min(MS.MAX_W, sw)), math.max(MS.MIN_H, math.min(MS.MAX_H, sh))) end
    win:SetScript("OnSizeChanged", function() MS.Resized() end)

    K.RegisterMover(win, "messenger", "Flüstern", K.Layout("messenger"))
    -- Ziehen am Fenster selbst (6.19.1.0), nicht nur im Gestaltungsmodus.
    K.DragToMove(win, "messenger")
    win:SetScript("OnHide", function() MS.OnWinHidden() end)
    -- Hinsehen: liegt die Maus ueber dem Fenster, ist das Gespraech gelesen.
    -- Nur solange etwas ungelesen ist; keine Tabelle, keine Closure je Bild.
    -- 1.1.16.2 (Meldung mit Bild: um 23:56 stand an einer Nachricht von
    -- 23:52 noch "jetzt"): die Zeit in der Liste ging erst beim naechsten
    -- Klick weiter. Jetzt alle MS.AGE_EVERY Sekunden nur die Vorschauzeilen
    -- (nie der Verlauf - der behielte sonst die Bildlaufstelle nicht).
    local seenAcc, ageAcc = 0, 0
    win:SetScript("OnUpdate", K.Measured("Flüstern", function(self, el)
        ageAcc = ageAcc + (el or 0)
        if ageAcc >= MS.AGE_EVERY then
            ageAcc = 0
            MS.RefreshAges()
        end
        local c = conv[MS.current or ""]
        if not c or c.unread == 0 then return end
        seenAcc = seenAcc + (el or 0)
        if seenAcc < MS.SEEN_EVERY then return end
        seenAcc = 0
        if MS.Watching(MS.current) and K.Bool(self:IsMouseOver(), false) then MS.MarkRead(MS.current) end
    end))
    win:SetScript("OnShow", function() MS.SyncEsc() MS.UpdateIcon() end)
    MS.win, MS.smf, MS.input, MS.title, MS.sub, MS.foot, MS.rows = win, smf, input, title, sub, foot, rows
    MS.copy, MS.copyEdit, MS.markBtn = copy, copyEdit, markBtn
    MS.ApplyFont()
    return win
end
MS.Build = Build

-- Schnellaktionen nur fuer ein Gespraech im Spiel (Battle.net: nur Anheften).
function MS.UpdateActions(c)
    for _, b in ipairs(MS.actions or {}) do
        b:SetShown(c ~= nil and not MS.historyMode and not MS.copyMode and not c.bn)
    end
    if foot and MS.actionLeft then
        foot:SetPoint("RIGHT", win, "RIGHT", -10, 0)
        if MS.actionLeft:IsShown() then foot:SetPoint("RIGHT", MS.actionLeft, "LEFT", -8, 0) end
    end
end

function MS.OpenSettings()
    local O = WeintCodex.UIOptions
    local m = K.Module(KEY)
    if not (O and O.Show and m) then return false end
    if O.SortPages then O.SortPages(m) end
    local idx
    for i, pg in ipairs(m.pages) do if pg.key == "fluestern" then idx = i end end
    O.Show(KEY, idx)
    return true
end

-- Schrift auf Verlauf, Eingabe und Markieren (nach jeder Einstellung).
function MS.ApplyFont()
    if not win then return end
    local path, size = MS.FontPath(), MS.FontSize()
    for _, w in ipairs({ smf, input, copyEdit }) do
        if w and w.SetFont and not pcall(w.SetFont, w, path, size, "") then pcall(w.SetFont, w, F.sans, size, "") end
    end
end

-- Breite des Textfelds zum Markieren folgt dem Fenster.
function MS.Resized()
    if not (win and copyEdit) then return end
    local w = K.Plain(win:GetWidth())
    if type(w) == "number" then copyEdit:SetWidth(math.max(100, w - MS.LIST_W - 52)) end
    -- Mehr oder weniger Platz fuer Gespraeche: die Liste folgt.
    local fit = MS.ListRows()
    if MS._fit and MS._fit ~= fit then MS.Redraw() end
end

function MS.UpdateHint()
    if not (input and input.hint) then return end
    local c = conv[MS.current or ""]
    local empty = (input:GetText() or "") == ""
    input.hint:SetShown(empty and c ~= nil)
    if c then
        input.hint:SetText(Get("direct") and ("Nachricht an " .. c.name .. " – Enter sendet")
            or "Antworten: mit R im Chat")
    end
end

-- "Du: bis gleich · 5 Min." - die letzte Zeile eines Gespraechs, kurz.
function MS.Ago(t)
    local d = Time() - (t or 0)
    if d < 60 then return "jetzt" end
    if d < 3600 then return math.floor(d / 60) .. " Min." end
    if not _G.date then return "" end
    -- Im Verlauf: aelter als heute mit Datum (vorher nur die Uhrzeit).
    if _G.date("%Y%m%d", t) ~= _G.date("%Y%m%d", Time()) then return _G.date("%d.%m.", t) end
    return _G.date("%H:%M", t)
end
MS.AGE_EVERY = 15
-- Nur die Zeit der sichtbaren Zeilen neu ("jetzt" -> "4 Min.").
function MS.RefreshAges()
    if not (win and win:IsShown()) or MS.historyMode then return 0 end
    local n = 0
    for _, r in ipairs(rows) do
        local c = r:IsShown() and r.key and conv[r.key]
        if c then
            r.time:SetText(MS.LastTime(c))
            n = n + 1
        end
    end
    return n
end
function MS.LastTime(c)
    local last = c and c.lines[#c.lines]
    return last and MS.Ago(last.t) or ""
end
function MS.Preview(c)
    local last = c and c.lines[#c.lines]
    if c and c.draft and c.key ~= MS.current then
        return "|c" .. Hex(C.accent) .. "Entwurf:|r " .. WeintCodex.Truncate(MS.PlainText(c.draft), 14)
    end
    if not last then return "" end
    local text = MS.PlainText(last.text)
    if last.kind == "out" then text = "Du: " .. text end
    return WeintCodex.Truncate(text, 24)
end

-- Bildlauf der Liste (6.30.43.0: bis zu 40 Gespraeche).
MS.listOffset = 0
function MS.ListRows()
    local h = list and K.Plain(list:GetHeight())
    return math.max(1, math.floor((type(h) == "number" and h or MS.H) / MS.ROW_H))
end
function MS.ScrollList(d)
    local maxOff = math.max(0, #MS.VisibleOrder() - MS.ListRows())
    MS.listOffset = math.max(0, math.min(maxOff, MS.listOffset - (d or 0)))
    MS.Redraw()
end

function MS.Redraw()
    if not win then return end
    local fit = MS.ListRows()
    MS._fit = fit
    local vorder = MS.VisibleOrder()
    MS.listOffset = math.max(0, math.min(MS.listOffset, #vorder - fit))
    local shown = 0
    for i = 1, math.min(fit, #vorder - MS.listOffset) do
        local key = vorder[i + MS.listOffset]
        shown = i
        local c = conv[key]
        local r = rows[i] or NewRow(i)
        r.key = key
        r.label:SetText(c.name:find("|", 1, true) and c.name or WeintCodex.Truncate(c.name, 14))
        r.time:SetText(MS.LastTime(c))
        local rcv = MS.Receiver(c)
        r.preview:SetText((rcv and ("@" .. rcv .. " · ") or "") .. MS.Preview(c))
        local kc = c.bn and C.battlenet or C.whisper
        r.kind:SetText(c.bn and "BN" or "W")
        r.kind:SetTextColor(kc[1], kc[2], kc[3])
        local sel = (MS.historyMode and key == MS.histSel) or (not MS.historyMode and key == MS.current)
        local s = sel and C.surface3 or C.surface1
        r.bg:SetColorTexture(s[1], s[2], s[3], sel and 1 or 0)
        r.mark:SetShown(sel)
        local t = sel and C.textBright or C.textNormal
        r.label:SetTextColor(t[1], t[2], t[3])
        if c.unread > 0 then
            r.badge:SetText(c.unread > 9 and "9+" or tostring(c.unread))
            local a = C.accent
            r.pill:SetColorTexture(a[1], a[2], a[3], 1)
            r.pill:Show()
            local ink = C.ink or C.bgDark
            r.badge:SetTextColor(ink[1], ink[2], ink[3])
            r.label:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
        else
            r.badge:SetText("")
            r.pill:Hide()
        end
        r.pin:SetShown(c.pinned == true and c.unread == 0)
        r:Show()
    end
    for i = shown + 1, #rows do rows[i]:Hide() end

    local c = conv[MS.current]
    if not MS.Visible(c) then c = nil end
    BeginDraw()
    local hm = C.textMuted
    local ha = MS.historyMode and C.accent or hm
    histBtn.t:SetTextColor(ha[1], ha[2], ha[3])
    histBtn.t:SetText(MS.historyMode and "Zurück" or "Verlauf")
    if MS.historyMode then
        if MS.histSel and conv[MS.histSel] then
            MS.DrawHistoryConv(conv[MS.histSel])
            foot:SetText("Ganzes Gespräch der letzten 7 Tage  ·  „Zurück“ verlässt den Verlauf")
        else
            MS.DrawHistory()
            foot:SetText("Links ein Gespräch wählen oder einen Namen anklicken")
        end
        EndDraw()
        MS.UpdateActions(nil)
        MS.DrawCopy(nil)
        MS.UpdateHint()
        return
    end
    if not c then
        MS.UpdateActions(nil)
        title:SetText("Flüstern")
        sub:SetText("Noch kein Gespräch in dieser Sitzung.")
    else
        title:SetText(MS.NameText(c))
        local kc = c.bn and C.battlenet or C.whisper
        local rcv = MS.Receiver(c)
        local who = c.locClass and (c.locClass .. (c.locRace and (" · " .. c.locRace) or "")) or nil
        local rel = MS.RELATION[MS.Relation(c) or ""]
        sub:SetText("|c" .. Hex(kc) .. (c.bn and "Battle.net" or "Flüstern im Spiel") .. "|r"
            .. (who and ("  ·  " .. who) or "")
            .. (rel and ("  ·  |c" .. Hex(C[rel[2]] or C.textMuted) .. rel[1] .. "|r") or "")
            .. (c.pinned and ("  ·  |c" .. Hex(C.accent) .. "angeheftet|r") or "")
            .. (rcv and ("  ·  erhalten mit " .. rcv) or ""))
        MS.UpdateActions(c)
        local prev
        MS._shown = MS.ShownLines(c, MS._shown)
        -- Nur wenn das Gespraech ueber mehr als heute reicht - ein Gespraech
        -- von heute bekommt keinen Trenner.
        local lastDay = "Heute"
        local first = MS._shown[1]
        if first and MS.DaySep(first.t) ~= "Heute" then lastDay = nil end
        for _, line in ipairs(MS._shown) do
            -- 1.1.0.3: Tagestrenner, sobald der Tag wechselt.
            local day = MS.DaySep(line.t)
            if day and day ~= lastDay then
                if prev then Emit(" ") end
                Emit("|c" .. Hex(C.textDim or C.textMuted) .. "——  " .. day .. "  ——|r")
                lastDay = day
                prev = nil
            end
            if prev and not MS.SameBlock(prev, line) then Emit(" ") end
            Emit(MS.Format(c, line, prev), line)
            prev = line
        end
    end
    local lock = MS.locked - (MS.lockedSeen or 0)
    if lock > 0 then
        Emit("|c" .. Hex(C.textMuted) .. (lock == 1 and "Eine Nachricht stand" or (lock .. " Nachrichten standen"))
            .. " während einer Sperre des Spiels nur im Chat.|r")
    end
    EndDraw()
    if MS.DrawCopy(c) then return end
    -- Neben den Schnellaktionen ist kein Platz: "Enter sendet" steht im Feld.
    foot:SetText((c and not c.bn) and "" or (Get("direct") and "Enter sendet" or "Antworten: mit R im Chat"))
    MS.UpdateHint()
end

-- Text zum Markieren. Steht er einmal da, bleibt er: vorher ersetzte jede
-- neue Nachricht den Text, und die Markierung war weg (1.1.32.1). Im Verlauf
-- blieb das Feld ganz leer.
function MS.CopyText(c)
    if not MS.historyMode then return MS.PlainHistory(c) end
    local out, sel = {}, conv[MS.histSel or ""]
    if sel then
        for i, line in ipairs(sel.lines) do out[i] = MS.PlainLine(sel, line) end
    else
        for i, e in ipairs(MS.HistoryLines()) do
            out[i] = K.PlainText(MS.Stamp(e.line.t) .. " " .. (e.line.kind == "out" and ("Du an " .. e.c.name) or e.c.name)
                .. ": " .. MS.PlainText(e.line.text))
        end
    end
    return table.concat(out, "\n")
end

function MS.DrawCopy(c)
    if not MS.copyMode then
        local m = C.textMuted
        markBtn.t:SetTextColor(m[1], m[2], m[3])
        MS._copyFor = nil
        return false
    end
    if MS._copyFor ~= drawn.view then
        MS._copyFor = drawn.view
        MS._copyText = MS.CopyText(c)
        copyEdit:SetText(MS._copyText)
    end
    local a = C.accent
    markBtn.t:SetTextColor(a[1], a[2], a[3])
    foot:SetText("Mit der Maus markieren, Strg+C kopiert  ·  Esc zurück")
    return true
end

-- Alles der letzten 7 Tage, ueber alle Gespraeche und Charaktere, nach
-- Zeit, mit Tagesueberschriften. Namen sind Links ins Gespraech.
MS.historyMode = false
function MS.HistoryLines()
    local all = {}
    for _, key in ipairs(order) do
        local c = conv[key]
        for _, line in ipairs(c and c.lines or {}) do
            if line.kind ~= "sys" then all[#all + 1] = { c = c, line = line } end
        end
    end
    table.sort(all, function(a, b) return (a.line.t or 0) < (b.line.t or 0) end)
    return all
end

function MS.DayLabel(t)
    if not _G.date then return "" end
    local d, today = _G.date("%Y%m%d", t), _G.date("%Y%m%d", Time())
    if d == today then return "Heute" end
    if d == _G.date("%Y%m%d", Time() - 86400) then return "Gestern" end
    return _G.date("%d.%m.%Y", t)
end

-- Links tragen eine Nummer, nicht den Schluessel: der enthaelt "|" (andere
-- Charaktere, "Char|w:Name") und zerbrach den Link (6.30.47.0, Beta-Test).
MS.histKeys = {}
local function HistLink(key, text)
    local hk = MS.histKeys
    local n = hk[key]
    if not n then
        hk[#hk + 1] = key
        n = #hk
        hk[key] = n
    end
    return "|Hwcmsg:" .. n .. "|h" .. text .. "|h"
end

function MS.DrawHistoryConv(c)
    local rcv = MS.Receiver(c)
    title:SetText("Verlauf · " .. MS.NameText(c))
    sub:SetText(#c.lines .. " Nachrichten" .. (rcv and ("  ·  erhalten mit " .. rcv) or ""))
    local prev, day
    for _, line in ipairs(c.lines) do
        local dl = MS.DayLabel(line.t)
        if dl ~= day then
            if day then Emit(" ") end
            Emit("|c" .. Hex(C.accent) .. dl .. "|r")
            day, prev = dl, nil
        elseif prev and not MS.SameBlock(prev, line) then
            Emit(" ")
        end
        Emit(MS.Format(c, line, prev), line)
        prev = line
    end
end

function MS.HistorySelect(key)
    if not conv[key] then return end
    MS.histSel = key
    Current(key)                -- antworten geht auch hier
    conv[key].unread = 0
    MS.Redraw()
end

function MS.DrawHistory()
    title:SetText("Verlauf")
    local all = MS.HistoryLines()
    local people = 0
    for _ in pairs(conv) do people = people + 1 end
    sub:SetText(#all .. " Nachrichten · " .. people .. " Gespräche · letzte " .. MS.KEEP_DAYS .. " Tage")
    if #all == 0 then Emit("|c" .. Hex(C.textMuted) .. "Noch nichts im Verlauf." .. "|r") return end
    local day
    local a = C.accent
    for _, e in ipairs(all) do
        local dl = MS.DayLabel(e.line.t)
        if dl ~= day then
            if day then Emit(" ") end
            Emit("|c" .. Hex(a) .. dl .. "|r")
            day = dl
        end
        local c = e.c
        local who = HistLink(c.key, MS.NameText(c))
        local rcv = MS.Receiver(c)
        local tag = c.bn and ("|c" .. Hex(C.battlenet) .. "BN|r ") or ("|c" .. Hex(C.whisper) .. "W|r ")
        local dir = e.line.kind == "out" and ("|c" .. Hex(ColorArr("msgColorMe")) .. "Du → |r" .. who)
            or (who .. (rcv and ("|c" .. Hex(C.textMuted) .. " → " .. rcv .. "|r") or ""))
        local col = ColorArr(e.line.kind == "out" and "msgColorOut" or "msgColorIn")
        local stamp = _G.date and _G.date("%H:%M", e.line.t) or ""
        Emit("|c" .. Hex(C.textMuted) .. stamp .. "|r  " .. tag .. dir .. ": |c" .. Hex(col) .. e.line.text .. "|r", e.line)
    end
end

function MS.SetHistoryMode(on)
    Build()
    if MS.copyMode then MS.SetCopyMode(false) end
    MS.FixNames()
    MS.historyMode = on and true or false
    MS.histSel = nil
    MS.listOffset = 0
    MS.Redraw()
end

function MS.OpenFromHistory(key)
    if not conv[key] then return end
    conv[key].showAll = true
    MS.historyMode = false
    MS.Select(key)
end

function MS.SetCopyMode(on)
    Build()
    MS.copyMode = on and true or false
    if MS.copyMode then MS.MarkRead(MS.current) end
    smf:SetShown(not MS.copyMode)
    copy:SetShown(MS.copyMode)
    if MS.copyMode then
        MS.Redraw()
        copyEdit:SetFocus()
    else
        copyEdit:ClearFocus()
        copyEdit:HighlightText(0, 0)
        MS.Redraw()
    end
end

-- Gesehen: Maus ueber dem Fenster, Klick in die Antwortzeile, Markieren.
function MS.MarkRead(key)
    local c = conv[key or ""]
    if not c or c.unread == 0 then return false end
    c.unread = 0
    MS.Redraw()
    MS.UpdateIcon()
    return true
end

function MS.Select(key)
    if not conv[key] then return end
    MS.historyMode = false
    Current(key)
    conv[key].unread = 0
    MS.Redraw()
    MS.UpdateIcon()
end

-- auto: von selbst aufgegangen (Fluestern, nach dem Kampf). Dann bleibt
-- Ungelesenes ungelesen, bis du hinsiehst (MS.MarkRead) - sonst stuende am
-- Symbol nie eine Zahl (Beta-Test 6.19.1.0: "Da muss noch ne Zahl hin").
function MS.Show(key, auto)
    Build()
    MS.FixNames()
    if key and conv[key] then
        MS.historyMode, MS.histSel = false, nil
        Current(key)
    end
    if not MS.Visible(conv[MS.current or ""]) then Current(MS.VisibleOrder()[1]) end
    if not auto and MS.current and conv[MS.current] then conv[MS.current].unread = 0 end
    MS.pending, MS.folded = nil, nil
    win:Show()
    MS.SyncEsc()
    MS.Redraw()
    MS.UpdateIcon()
end


--------------------------------------------------
-- Schliessen (1.1.32.1)
--------------------------------------------------
-- Fehlerbericht: "Flüstern nicht zu sehen (Fenster nicht offen)" - die
-- Nachricht stand im offenen Fenster, keine Sekunde spaeter war es zu, und
-- WeintCodex hielt das fuer einen Fehler. Zwei Ursachen, beide hier geloest:
--   * Das Fenster stand in UISpecialFrames. Diese Liste schliesst das Spiel
--     nicht nur bei Esc (CloseAllWindows im Code des Spiels): auch beim
--     Oeffnen eines Fensters in der Mitte oder ueber den ganzen Schirm
--     (Talente, grosse Karte), beim Tod, bei Furcht und nach jedem
--     Ladebildschirm. Jetzt steht dort ein leerer Stellvertreter; geht er
--     ohne Esc zu, bleibt der Messenger offen.
--   * Wer das Fenster selbst schliesst, waehrend gerade etwas ankommt, hat es
--     vielleicht nicht gesehen: es bleibt ungelesen (Zahl am Symbol), ist
--     aber kein Fehler.
MS.GLANCE = 1.5           -- so frisch (s) gilt beim Schliessen als nicht gesehen
MS.ESC_WINDOW = 0.3
local escFrame

-- Ist gerade die Taste fuer Esc unten? nil: der Client sagt es nicht.
function MS.EscDown()
    if Clock() - (MS.escAt or -1e9) <= MS.ESC_WINDOW then return true end
    local f = _G.IsKeyDown
    if type(f) ~= "function" then return nil end
    local ok, down = pcall(f, "ESCAPE")
    if not ok then return nil end
    if K.Bool(K.Plain(down), false) then return true end
    if type(_G.GetBindingKey) == "function" then
        local okB, a, b = pcall(_G.GetBindingKey, "TOGGLEGAMEMENU")
        if okB then
            for i = 1, 2 do
                local key = K.Plain(i == 1 and a or b)
                if type(key) == "string" then
                    local okD, d = pcall(f, key)
                    if okD and K.Bool(K.Plain(d), false) then return true end
                end
            end
        end
    end
    return false
end

-- Der Stellvertreter ist genau dann offen, wenn das Fenster es ist.
function MS.SyncEsc()
    if not (escFrame and win) then return end
    local want = K.Bool(win:IsShown(), false)
    if want == K.Bool(escFrame:IsShown(), false) then return end
    MS.escQuiet = true
    if want then escFrame:Show() else escFrame:Hide() end
    MS.escQuiet = nil
end

function MS.OnEscHidden(self)
    -- IsShown noch wahr: nur der Bildschirm (UIParent) ist weg, z. B. Alt+Z.
    if MS.escQuiet or K.Bool(self:IsShown(), false) or not (win and win:IsShown()) then return end
    local down, now = MS.EscDown(), Clock()
    -- Im Kampf liest WeintCodex keine Taste mit: sagt der Client dort
    -- faelschlich "nicht gedrueckt", schliesst das zweite Esc.
    local again = (MS.fighting or Fighting()) and now - (MS.gameCloseAt or -1e9) < 2
    if down ~= false or again then MS.CloseWindow("Esc") return end
    MS.gameCloseAt = now
    MS.stats.gameClose = (MS.stats.gameClose or 0) + 1
    MS.Log("Das Spiel schließt gerade alle Fenster – der Messenger bleibt offen")
    -- Nicht in der Schleife des Spiels ueber die Liste: ein Bild spaeter.
    local after = _G.C_Timer and _G.C_Timer.After
    if type(after) == "function" then after(0, MS.SyncEsc) else MS.SyncEsc() end
end

function MS.BuildEsc()
    if escFrame then return escFrame end
    escFrame = CreateFrame("Frame", "WeintCodexMessengerEsc", UIParent)
    escFrame:SetSize(1, 1)
    escFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
    escFrame:Hide()
    escFrame:SetScript("OnHide", MS.OnEscHidden)
    if type(_G.UISpecialFrames) == "table" then table.insert(_G.UISpecialFrames, "WeintCodexMessengerEsc") end
    MS.escFrame = escFrame
    return escFrame
end

-- WeintCodex verbirgt das Fenster selbst (Kampf, Helfer aus, Schliessen).
function MS.HideWindow()
    if not win then return end
    MS.hiding = true
    win:Hide()
    MS.hiding = nil
    MS.SyncEsc()
end

-- Verbirgt ein anderer das Fenster, steht im Protokoll, welche Datei es war.
function MS.OnWinHidden()
    if not MS.hiding and not K.Bool(win:IsShown(), false) then
        local trace = _G.debugstack and K.Plain(_G.debugstack(3, 8, 0))
        local out = {}
        for file in (type(trace) == "string" and trace or ""):gmatch("([%w_%-%.]+%.lua\"?%]?:%d+)") do
            if #out < 4 then out[#out + 1] = (file:gsub("[\"%]]", "")) end
        end
        MS.hideBy = #out > 0 and table.concat(out, " < ") or "unbekannt"
        MS.Log("Fenster von außen verborgen: " .. MS.hideBy)
    end
    MS.SyncEsc()
    MS.UpdateIcon()
end

-- Der Spieler schliesst das Fenster (Kreuz, Esc, Symbol, Befehl).
function MS.CloseWindow(how)
    if not (win and win:IsShown()) then return 0 end
    local now, fresh = Clock(), 0
    local c = conv[MS.current or ""]
    for i = #(c and c.lines or {}), 1, -1 do
        local l = c.lines[i]
        if l.kind ~= "in" or not l.at or now - l.at > MS.GLANCE then break end
        fresh = fresh + 1
    end
    if c and fresh > c.unread then c.unread = fresh end
    MS.closedAt = now
    MS.lockedSeen = MS.locked
    if MS.copyMode then MS.SetCopyMode(false) end
    MS.historyMode, MS.histSel = false, nil
    MS.HideWindow()
    MS.Log("Fenster vom Spieler geschlossen (" .. tostring(how) .. ")"
        .. (fresh > 0 and (", " .. fresh .. " gerade erst angekommen: bleibt ungelesen") or ""))
    -- Ohne Symbol saehe man die Zahl nicht: dann steht es im Chat.
    if fresh > 0 and MS.Hiding() and not Get("icon") then
        for i = #c.lines - fresh + 1, #c.lines do MS.ToChat(c, c.lines[i].text) end
    end
    -- Leere Gespraeche ("/w Name", dann doch nichts) raeumt das Schliessen weg.
    for i = #order, 1, -1 do
        local key = order[i]
        local e = conv[key]
        if e and #e.lines == 0 and not e.draft and key ~= MS.current then
            conv[key] = nil
            table.remove(order, i)
        end
    end
    MS.UpdateIcon()
    return fresh
end

function MS.ToChat(c, text)
    if not c or type(text) ~= "string" then return end
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Flüstern von " .. tostring(c.name or "?") .. ": " .. text)
end

function MS.Toggle()
    Build()
    if win:IsShown() then MS.CloseWindow("Symbol oder Befehl") else MS.Show() end
end

--------------------------------------------------
-- Symbol (6.19.1.0, Beta-Test: "die Moeglichkeit eines Icons, damit ich
-- die Whisper auch so wieder oeffnen kann")
--------------------------------------------------
-- Eine kleine Kachel mit der Sprechblase aus media/ui (icon_report,
-- eigenes Bild), die Zahl der Ungelesenen oben rechts. Klick: Fenster
-- auf/zu; ziehen verschiebt. Auch ohne Oberflaeche - wie der Helfer.

local icon

function MS.Unread()
    local n = 0
    for _, c in pairs(conv) do n = n + (c.unread or 0) end
    return n
end

function MS.ResetIconOnce()
    local ui = K.Profile and K.Profile()
    if type(ui) ~= "table" or ui.msgIconAtMap then return false end
    ui.msgIconAtMap = true
    if type(ui.positions) == "table" and ui.positions.messengerIcon then
        ui.positions.messengerIcon = nil
        return true
    end
    return false
end

local function BuildIcon()
    if icon then return icon end
    icon = CreateFrame("Button", "WeintCodexMessengerIcon", UIParent)
    icon:SetSize(26, 26)
    icon:SetFrameStrata("MEDIUM")
    icon:SetClampedToScreen(true)
    K.Kachel(icon, { shadow = 4 })
    icon.tex = icon:CreateTexture(nil, "ARTWORK")
    icon.tex:SetSize(16, 16)
    icon.tex:SetPoint("CENTER", icon, "CENTER", 0, 0)
    icon.tex:SetTexture(K.MEDIA .. "icon_report")
    -- Die Zahl der Ungelesenen auf einem Punkt im Akzent, ueber der Ecke.
    icon.dot = icon:CreateTexture(nil, "OVERLAY", nil, 1)
    icon.dot:SetSize(16, 16)
    icon.dot:SetPoint("CENTER", icon, "TOPRIGHT", -3, -3)
    icon.dot:SetTexture(K.MEDIA .. "disc")
    icon.badge = K.NewText(icon, 10, "OVERLAY", 2)
    icon.badge:SetPoint("CENTER", icon.dot, "CENTER", 0, 0)
    if icon.RegisterForClicks then icon:RegisterForClicks("LeftButtonUp") end
    icon:SetScript("OnClick", function() MS.Toggle() end)
    icon:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Flüstern", 1, 1, 1)
        local n = MS.Unread()
        if n > 0 then GameTooltip:AddLine(n .. " ungelesen", unpack(C.accent)) end
        GameTooltip:AddLine("Klick: Fenster auf/zu. Ziehen verschiebt.", 0.7, 0.7, 0.75, true)
        GameTooltip:Show()
    end)
    icon:SetScript("OnLeave", function() GameTooltip:Hide() end)
    icon:Hide()
    -- 6.27.0.7 (Beta-Test: "der Messenger-Button schwirrt immer noch
    -- irgendwo rum"): ein frueher gespeicherter Platz (relativ zum
    -- Bildschirm) wird EINMAL je Profil verworfen - das Symbol sitzt dann an
    -- der Minikarte. Wer es danach verschiebt, behaelt seinen Platz.
    MS.ResetIconOnce()
    K.RegisterMover(icon, "messengerIcon", "Flüstern-Symbol", K.Layout("messengerIcon"))
    K.DragToMove(icon, "messengerIcon")
    MS.icon = icon
    return icon
end
MS.BuildIcon = BuildIcon

function MS.UpdateIcon()
    local want = MS.Active() and Get("icon")
    if not want then
        if icon then icon:Hide() end
        return
    end
    BuildIcon()
    local n = MS.Unread()
    icon.badge:SetText(n > 99 and "99+" or (n > 0 and tostring(n)) or "")
    local a = C.accent
    icon.dot:SetVertexColor(a[1], a[2], a[3], 1)
    icon.dot:SetShown(n > 0)
    local tb = C.textBright
    icon.badge:SetTextColor(tb[1], tb[2], tb[3])
    -- Hell, solange etwas ungelesen ist oder das Fenster offen.
    local lit = n > 0 or (win and win:IsShown())
    local t = lit and C.textBright or C.textMuted
    icon.tex:SetVertexColor(t[1], t[2], t[3])
    icon:Show()
end

-- Aufgehen - oder, im Kampf, bis danach warten.
local function Pop(key)
    if win and win:IsShown() then
        MS.Redraw()
        MS.UpdateIcon()
        return
    end
    if K.InCombat() and not Get("combat") then
        MS.pending = key
        MS.UpdateIcon()
        return
    end
    MS.Show(key, true)
end

-- Im Kampf einklappen, danach wieder auf (6.19.1.0, Beta-Test: "Wenn ich
-- infight bin, soll sich das Fenster automatisch minimieren und wieder
-- aufploppen, sobald ich aus dem Kampf raus bin").
function MS.OnCombat(start)
    if not MS.Active() then return end
    if start then
        if Get("combat") or not (win and win:IsShown()) then return end
        if MS.copyMode then MS.SetCopyMode(false) end
        MS.folded = MS.current or true
        MS.HideWindow()
        return
    end
    local key = MS.pending or MS.folded
    MS.pending, MS.folded = nil, nil
    if key then MS.Show(key ~= true and key or nil, true) end
end

--------------------------------------------------
-- Senden
--------------------------------------------------

local sendAt = -1e9

function MS.Send(key, text)
    local c = conv[key]
    if not c or type(text) ~= "string" or text == "" then return false end
    if c.bn and not MS.ResolveBN(c) then
        -- Wer das ist, weiss gerade nur der andere: nie raten.
        if input then input:SetText(text) end
        MS.Note("Dieser Battle.net-Freund ist gerade nicht eindeutig zu finden – dein Text steht noch im Messenger. Schreibt er dir, geht es wieder.")
        return false
    end
    if not Get("direct") then return OpenGameReply(c, text) end
    -- 1.1.18.1: sperrt das Spiel den Chat fuer Addons gerade (Bosskampf,
    -- gewertete Instanz), gar nicht erst versuchen - der Text bleibt im Feld,
    -- und "direkt senden" bleibt an.
    if MS.ChatLockdown() then
        if input then input:SetText(text) end
        MS.stats.lockdownKept = (MS.stats.lockdownKept or 0) + 1
        MS.Note("Das Spiel sperrt den Chat für Addons gerade (Bosskampf) – dein Text steht noch hier, nach dem Kampf mit Enter senden.")
        return false
    end
    -- 1.1.7.0: ein ungueltiger |-Kode liess das direkte Senden scheitern
    -- (pcall), der Text ging dann unveraendert in die Chatzeile des Spiels -
    -- und dort kam der Fehler mit "Lua Taint: WeintCodex". Jetzt vorher
    -- bereinigt; was nicht passt, bleibt im Feld.
    local full = K.ChatSafe(text)
    local rest
    text, rest = K.ChatSafe(full, K.CHAT_MAX)
    if not text:find("%S") then return false end
    sendAt = Clock()
    MS.blockedNow = nil
    -- Sperrt das Spiel das Senden, faengt MS.OnBlocked es auf - kein Fall
    -- fuers Fehlerfenster.
    local ER = WeintCodex.UIErrors
    if ER and ER.Expect then ER.Expect(MS.BLOCK_WINDOW) end
    local ok
    if c.bn then
        local f = _G.BNSendWhisper or (_G.C_BattleNet and _G.C_BattleNet.SendWhisper)
        ok = f and pcall(f, c.target, text)
    else
        local f = (_G.C_ChatInfo and _G.C_ChatInfo.SendChatMessage) or _G.SendChatMessage
        ok = f and pcall(f, text, "WHISPER", nil, c.target)
    end
    -- Die Sperre meldet das Spiel noch im Aufruf: danach gilt wieder jede.
    if ER and ER.ExpectEnd then ER.ExpectEnd() end
    MS.Log("Direkt gesendet (" .. (c.bn and "Battle.net" or "Spieler") .. "): "
        .. ((MS.blockedNow or not ok) and "vom Spiel abgelehnt" or "ok"))
    if MS.blockedNow or not ok then
        -- Das Spiel laesst es nicht: zurueck auf die Chatzeile, mit dem Text.
        OpenGameReply(c, full)
        return false
    end
    MS.Leftover(rest)
    MS.lastDirect = "gesendet"
    -- 1.0.7.18: das naechste Enter oeffnet wieder hier (MS.OnEnterKey).
    MS.enterKey, MS.enterAt = key, Clock()
    return true
end

-- 1.0.7.18 (Wunsch: "jemanden angefluestert, er hat noch nicht geschrieben -
-- dann muss man erst wieder den Messenger oeffnen. Besser: Enter oeffnet
-- ihn"): nach dem Senden aus dem Messenger oeffnet das naechste Enter den
-- Messenger bei diesem Gespraech, solange du seitdem nicht in den Chat
-- geschrieben hast und hoechstens MS.ENTER_FOR Sekunden vergangen sind.
-- Die Taste geht trotzdem ans Spiel (nie verschluckt); seine Chatzeile
-- schliesst sich, wenn das Fenster den Fokus nimmt (MS.TakeFocus).
-- 1.1.6.0 (Rueckmeldung vieler Spieler ueber den Besitzer: "wenn sie einen
-- Whisper bekommen, eine Nachricht zurueckschicken und dann noch mal Enter
-- druecken, um in die Gruppe oder Gilde zu schreiben, sind sie weiterhin
-- im Whisper"): das war genau dieser Weg. Er bleibt fuer den, der ihn
-- wollte, als Schalter "Enter fuehrt zurueck ins Gespraech" (msgEnterBack),
-- ab Werk AUS - Enter oeffnet dann die Chatzeile des Spiels wie ohne
-- WeintCodex.
MS.ENTER_FOR = 600
-- Zur Chatzeile des Spiels, wie ein normales Enter (1.0.7.20).
-- 1.1.18.0: oeffnet sie nicht mehr selbst (s. OpenGameReply) - das naechste
-- Enter gehoert wieder dem Spiel.
function MS.ToGameChat()
    MS.enterKey = nil
end
function MS.EnterTarget(now)
    local key = MS.enterKey
    if not (key and conv[key]) then return nil end
    if (now or Clock()) - (MS.enterAt or -1e9) > MS.ENTER_FOR then MS.enterKey = nil return nil end
    return key
end
function MS.OnEnterKey()
    if not MS.Active() or Fighting() then return false end
    if not K.Get(KEY, "msgEnterBack") then MS.enterKey = nil return false end
    local key = MS.EnterTarget()
    if not key then return false end
    if input and input.HasFocus and input:HasFocus() then return false end
    MS.historyMode = false
    MS.Show(key)
    local function Hand()
        if not (MS.Active() and conv[key]) then return end
        if Get("direct") then
            local util = _G.ChatFrameUtil
            local f = (type(util) == "table" and util.GetActiveWindow) or _G.ChatEdit_GetActiveWindow
            local eb = f and f()
            if not MS.TakeFocus(eb) then MS.FocusOrReply(key) end
        end
    end
    local t = _G.C_Timer
    if type(t) == "table" and type(t.After) == "function" then t.After(0, Hand) else Hand() end
    return true
end
function MS.KeyIsOpenChat(key)
    if key ~= "ENTER" or type(_G.GetBindingAction) ~= "function" then return false end
    local ok, action = pcall(_G.GetBindingAction, key)
    return ok and K.Plain(action) == "OPENCHAT"
end

-- ADDON_ACTION_BLOCKED/FORBIDDEN kurz nach einem eigenen Sendeversuch:
-- gemessen gesperrt. Abschalten und merken.
function MS.OnBlocked(addon)
    addon = K.Plain(addon)
    if addon ~= "WeintCodex" or Clock() - sendAt > MS.BLOCK_WINDOW then return false end
    MS.blockedNow = true
    MS.lastDirect = "gesperrt"
    -- 1.1.18.1: im Kampf gesperrt sagt nichts ueber danach - nicht
    -- abschalten, der Text bleibt im Feld (MS.Send -> OpenGameReply).
    if MS.fighting or Fighting() then
        MS.stats.combatBlocked = (MS.stats.combatBlocked or 0) + 1
        return true
    end
    local ui = WeintCodex.SavedData and WeintCodex.SavedData.ui
    if type(ui) == "table" then ui.msgDirectBlocked = Time() end
    K.Set(KEY, "msgDirect", false)
    -- Ohne direktes Senden verbirgt der Chat nichts mehr (MS.WantFilter):
    -- sonst kennte R den Letzten nicht.
    local after = _G.C_Timer and _G.C_Timer.After
    if type(after) == "function" then pcall(after, 0, MS.SyncFilter) end
    Say("Das Spiel lässt WeintCodex nicht selbst flüstern – Geflüstertes steht ab jetzt wieder im Chat, antworte dort mit R.")
    return true
end

--------------------------------------------------
-- Verlauf ueber das Ausloggen hinaus (6.30.43.0)
--------------------------------------------------
-- Wunsch des Spielers: "wer mich in den letzten 7 Tagen angefluestert hat
-- und was geschrieben wurde". Bis dahin bewusst nur die Sitzung, weil die
-- Datei WeintCodex_SavedData auch die Companion-App liest. Deshalb jetzt
-- eine EIGENE Datei je Charakter (SavedVariablesPerCharacter
-- WeintCodex_Whispers) - die liest die Companion nicht, und
-- WeintCodex_SavedData bleibt frei von Gefluestertem. Schalter msgKeep;
-- aus = beim Ausloggen leer. Was aelter als MS.KEEP_DAYS ist, faellt weg.

function MS.Prune(lines, now)
    local limit = (now or Time()) - MS.KEEP_DAYS * 86400
    local out = {}
    for _, l in ipairs(lines or {}) do
        if type(l) == "table" and type(l.t) == "number" and l.t >= limit and type(l.text) == "string"
           and (l.kind == "in" or l.kind == "out" or l.kind == "sys") and not l.held then
            out[#out + 1] = { t = l.t, kind = l.kind, text = l.text }
        end
    end
    while #out > MS.MAX_LINES do table.remove(out, 1) end
    return out
end

-- 6.30.44.0 (Wunsch: "accountweit - Whisper mit einem Char einsehen, die
-- ein anderer erhalten hat", vom Spieler entschieden im Wissen, dass diese
-- Datei im Konto-Ordner liegt, den auch die Companion-App liest):
-- WeintCodex_WhispersAccount = { v = 2, chars = { ["Name-Realm"] = { conv, order } } }.
-- Jedes Gespraech merkt sich, wer es erhalten hat (c.char); Gespraeche
-- anderer Charaktere stehen mit in der Liste, Schluessel "Char|key".
-- Die Datei je Charakter (6.30.43.0) wird einmal uebernommen und geleert.

local function Me() return K.CharKey and K.CharKey() or nil end
MS.Me = Me

local function RestoreOne(charKey, store, mine)
    if type(store) ~= "table" or type(store.conv) ~= "table" then return 0 end
    local n = 0
    local keys = type(store.order) == "table" and store.order or {}
    for i = #keys, 1, -1 do
        local key = keys[i]
        local s = store.conv[key]
        local ck = mine and key or (tostring(charKey) .. "|" .. tostring(key))
        -- 1.1.32.1: die Nummer in "bn:7" gilt nur eine Sitzung - heute kann
        -- 7 ein anderer Freund sein, und dessen Fluestern landete im
        -- gespeicherten Gespraech. Darum ein eigener Schluessel.
        if mine and type(s) == "table" and s.bn then
            local k = 1
            while conv["bnalt:" .. k] do k = k + 1 end
            ck = "bnalt:" .. k
        end
        if type(key) == "string" and type(s) == "table" and type(s.name) == "string" and not conv[ck] then
            local lines = MS.Prune(s.lines)
            if #lines > 0 then
                local stale = s.bn and MS.IsBNToken(s.name) or nil
                conv[ck] = { key = ck, name = stale and MS.BN_UNKNOWN or s.name, stale = stale, target = (not s.bn) and s.target or nil, bn = s.bn and true or false,
                             tagHash = s.bn and type(s.tagHash) == "string" and s.tagHash or nil,
                             class = s.class, pinned = s.pinned and true or nil,
                             lines = lines, unread = 0, restored = true, char = charKey }
                Touch(ck)
                n = n + 1
            end
        end
    end
    return n
end

function MS.Restore(account, perChar)
    account = account or _G.WeintCodex_WhispersAccount
    perChar = perChar or _G.WeintCodex_Whispers
    if not Get("keep") then return 0 end
    local me = Me()
    local n = 0
    if type(account) == "table" and type(account.chars) == "table" then
        for charKey, store in pairs(account.chars) do
            if charKey ~= me then n = n + RestoreOne(charKey, store, false) end
        end
        if me then n = n + RestoreOne(me, account.chars[me], true) end
    end
    -- Alt (6.30.43.0, je Charakter): einmal uebernehmen.
    if type(perChar) == "table" then n = n + RestoreOne(me, perChar, true) end
    -- Neuestes zuerst - ueber alle Charaktere (1.1.32.1).
    local function Last(key)
        local c = conv[key]
        local l = c and c.lines[#c.lines]
        return l and l.t or 0
    end
    table.sort(order, function(a, b)
        local ta, tb = Last(a), Last(b)
        if ta ~= tb then return ta > tb end
        return a < b
    end)
    MS.restored = n
    return n
end

function MS.Snapshot()
    if not Get("keep") then return nil end
    local me = Me() or "?"
    local out = { v = 2, chars = {} }
    for _, key in ipairs(order) do
        local c = conv[key]
        local lines = c and MS.Prune(c.lines)
        if lines and #lines > 0 then
            local owner = c.char or me
            local raw = (owner ~= me and key:match("^.-|(.+)$")) or key
            local st = out.chars[owner]
            if not st then st = { conv = {}, order = {} } out.chars[owner] = st end
            st.conv[raw] = { name = c.name, target = (not c.bn) and c.target or nil, bn = c.bn or nil,
                             tagHash = c.bn and c.tagHash or nil,
                             class = c.class, pinned = c.pinned or nil, lines = lines }
            st.order[#st.order + 1] = raw
        end
    end
    return out
end

-- Wer hat dieses Gespraech erhalten? nil = du selbst (dieser Charakter).
function MS.Receiver(c)
    if not c or not c.char or c.char == Me() then return nil end
    return (c.char:match("^([^%-]+)")) or c.char
end

local keeper = CreateFrame("Frame")
keeper:RegisterEvent("PLAYER_LOGIN")
keeper:RegisterEvent("PLAYER_LOGOUT")
keeper:SetScript("OnEvent", WeintCodex.Measured("Flüstern", function(_, event)
    if event == "PLAYER_LOGIN" then
        local ok, err = pcall(MS.Restore)
        if not ok then K.Report("flüstern", err) end
    else
        _G.WeintCodex_WhispersAccount = MS.Snapshot()
        _G.WeintCodex_Whispers = nil
    end
end))

--------------------------------------------------
-- Ereignisse
--------------------------------------------------

local notFound, notFoundSrc   -- Muster aus ERR_CHAT_PLAYER_NOT_FOUND_S (und woraus)
local function NotFoundPattern()
    local s = K.Plain(_G.ERR_CHAT_PLAYER_NOT_FOUND_S)
    if notFound ~= nil and notFoundSrc == s then return notFound end
    notFoundSrc = s
    if type(s) ~= "string" then notFound = false return false end
    s = s:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%%%s", "(.+)")
    notFound = "^" .. s .. "$"
    return notFound
end

local function KeyFor(sender, bnID)
    if bnID then return "bn:" .. bnID end
    local name = MS.Short(sender) or sender
    local key = "w:" .. name
    if conv[key] then return key end
    -- 1.1.32.1: "/w anna" und "Anna" sind dieselbe Person - vorher standen
    -- zwei Gespraeche in der Liste, eines davon leer.
    local up = WeintCodex.Upper(name)
    for k, c in pairs(conv) do
        local old = not c.bn and k:match("^w:(.+)$")
        if old and WeintCodex.Upper(old) == up then return k end
    end
    return key
end

local BN_EVENT = { CHAT_MSG_BN_WHISPER = true, CHAT_MSG_BN_WHISPER_INFORM = true }
local WHISPER_EVENT = { CHAT_MSG_WHISPER = true, CHAT_MSG_WHISPER_INFORM = true,
                        CHAT_MSG_BN_WHISPER = true, CHAT_MSG_BN_WHISPER_INFORM = true }

-- Kann das Fenster diese Nachricht lesen? Nur dann darf der Chat sie
-- verbergen - der Filter und das Fenster fragen dieselbe Stelle.
function MS.Capturable(event, text, sender, bnID)
    if type(K.Plain(text)) ~= "string" or type(K.Plain(sender)) ~= "string" then return false end
    if BN_EVENT[event] then return type(K.Plain(bnID)) == "number" end
    return true
end

-- Verbirgt der Chat gerade Gefluestertes?
function MS.Hiding()
    return MS.Active() and Get("hide") and MS.filterApi and MS.filterOn and true or false
end

-- Der Ton des Spiels kommt aus der Chatzeile, die jetzt nicht gezeigt
-- wird - also einer von hier, hoechstens alle paar Sekunden.
MS.PING_GAP = 3
local pingAt = -1e9
function MS.Ping()
    local now = Clock()
    if now - pingAt < MS.PING_GAP then return false end
    pingAt = now
    local kit = _G.SOUNDKIT
    if _G.PlaySound then pcall(_G.PlaySound, (type(kit) == "table" and kit.TELL_MESSAGE) or 3081) end
    if _G.FlashClientIcon then pcall(_G.FlashClientIcon) end
    return true
end

-- Ein- oder ausgehendes Fluestern. Geheim: nur zaehlen.
function MS.OnWhisper(event, text, sender, guid, bnID, lineID)
    if not MS.Active() then return end
    local kindTxt = (BN_EVENT[event] and "Battle.net" or "Spieler")
        .. ((event == "CHAT_MSG_WHISPER_INFORM" or event == "CHAT_MSG_BN_WHISPER_INFORM") and ", raus" or ", rein")
    if not MS.Capturable(event, text, sender, bnID) then
        MS.Log(kindTxt .. ": nicht lesbar (Nummer " .. type(K.Plain(bnID)) .. ") – bleibt im Chat")
        MS.locked = MS.locked + 1
        if win and win:IsShown() then MS.Redraw() end
        return
    end
    text, sender, bnID = K.Plain(text), K.Plain(sender), K.Plain(bnID)
    local bn = BN_EVENT[event] or false
    local out = event == "CHAT_MSG_WHISPER_INFORM" or event == "CHAT_MSG_BN_WHISPER_INFORM"
    local key = KeyFor(sender, bn and bnID or nil)
    local c = MS.Ensure(key, bn and sender or (MS.Short(sender) or sender), bn and bnID or sender, bn)
    if not bn and not c.class then
        local cls, locClass, locRace = ClassOf(guid)
        c.class, c.locClass, c.locRace = cls, locClass, locRace
    end
    lineID = K.Plain(lineID)
    lineID = type(lineID) == "number" and lineID > 0 and lineID or nil
    MS.Add(c, out and "out" or "in", text, lineID)
    if out and lineID and MS.heldEarly[lineID] then
        MS.OnHeld(lineID, MS.heldEarly[lineID])
    end
    if not out then MS.lastIn = key end
    if not out and MS.Hiding() then MS.Ping() end
    local visible = win and win:IsShown()
    -- 1.1.32.1: gelesen gilt nur, was wirklich zu sehen ist - nicht, wenn
    -- gerade der Verlauf, "Markieren" oder eine aeltere Stelle offen ist.
    if not out and not (MS.Watching(key) and c.unread == 0) then c.unread = c.unread + 1 end
    if out and MS.current == key then MS._toBottom = true end
    if out and not visible and not Get("outgoing") then
        MS.UpdateIcon()
        return
    end
    -- Offen, aber ohne Gespraech ("Noch kein Gespraech"): dann dieses.
    if not visible or not MS.Visible(conv[MS.current or ""]) then Current(key) end
    Pop(key)
    MS.Log(kindTxt .. ": erfasst, im Chat " .. (MS.Hiding() and "verborgen" or "auch zu sehen")
        .. ", Fenster " .. ((win and win:IsShown()) and "offen" or (MS.pending and "eingeklappt (Kampf)" or "zu")))
    -- 1.1.12.1: verborgen im Chat, also muss das Fenster es zeigen.
    if not out and MS.Hiding() then MS.WatchShown(key, text) end
end

--------------------------------------------------
-- "Moeglicherweise anstoessig" (1.2.0.1)
--------------------------------------------------
-- Meldung: "Nachricht trotzdem anzeigen steht da zwar, aber ist nicht
-- anklickbar." Der Klick kam an und gab die Zeile frei - das Spiel tauscht
-- den Text danach aber nur in seinen eigenen Chatfenstern aus
-- (TransformMessages), nie hier. Darum macht der Messenger beides selbst:
-- freigeben, lesen, die eigene Zeile austauschen. SetItemRef wird dafuer
-- nicht mehr gerufen - es schriebe aus WeintCodex heraus in die Chatfenster.
--
-- Eine Nummer gilt nur, solange das Spiel sie kennt. Aus dem gespeicherten
-- Verlauf koennte sie heute eine fremde Zeile sein: dann zaehlt sie nur,
-- wenn der Absender stimmt (Battle.net: gar nicht).
local function ChatInfo(name, ...)
    local ci = _G.C_ChatInfo
    local f = type(ci) == "table" and ci[name]
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    if not ok then return nil end
    return K.Plain(v)
end

local function IsPlaceholder(text, id)
    return type(text) ~= "string" or text == "" or text:find("censoredmessage:" .. id, 1, true) ~= nil
end

local function LineOf(id, kind)
    for key, c in pairs(conv) do
        for i = #c.lines, 1, -1 do
            local line = c.lines[i]
            if line.id == id and (not kind or line.kind == kind) then return line, key, c, i end
        end
    end
end

function MS.RevealTarget(id)
    local line, key = LineOf(id, "in")
    if line then return line, key end
    for k, c in pairs(conv) do
        for i = #c.lines, 1, -1 do
            local l = c.lines[i]
            if not l.id and type(l.text) == "string" and l.text:find("censoredmessage:" .. id .. "%D") then
                if c.bn or ChatInfo("IsValidChatLine", id) ~= true or ChatInfo("IsChatLineCensored", id) ~= true then return nil end
                local who = ChatInfo("GetChatLineSenderName", id)
                if type(who) ~= "string" or (MS.Short(who) or who) ~= (MS.Short(c.target or "") or c.target) then return nil end
                return l, k
            end
        end
    end
end

function MS.Reveal(id)
    local line, key = MS.RevealTarget(id)
    if not line then
        MS.Note("Diese Nachricht gibt das Spiel nicht mehr heraus – sie stammt aus einer früheren Sitzung.")
        return false
    end
    if not IsPlaceholder(line.text, id) then return true end
    ChatInfo("UncensorChatLine", id)
    local function Read()
        local text = ChatInfo("GetChatLineText", id)
        if IsPlaceholder(text, id) then return false end
        line.text = text
        MS.stats.revealed = (MS.stats.revealed or 0) + 1
        MS.Log("anstößig: auf Klick gezeigt")
        MS.Redraw()
        return true
    end
    if Read() then return true end
    local function Fail()
        MS.stats.notRevealed = (MS.stats.notRevealed or 0) + 1
        MS.Log("anstößig: kein Text vom Spiel")
        MS.Note("Das Spiel gibt diese Nachricht gerade nicht heraus"
            .. (MS.ChatLockdown() and " – im Bosskampf ist der Chat gesperrt. Klick danach noch einmal." or "."))
    end
    local t = _G.C_Timer
    if type(t) == "table" and type(t.After) == "function" then
        t.After(0.3, function() if not Read() then Fail() end end)
    else
        Fail()
    end
    return false
end

-- Die andere Richtung: haelt das Spiel eine eigene Nachricht zurueck, fragt
-- es in der Chatzeile nach (CAUTIONARY_CHAT_MESSAGE) - "Nur im Fenster" stand
-- sie hier wie gesendet. Jetzt steht die Frage an der Zeile.
MS.heldEarly = {}
function MS.OnHeld(id, number)
    id, number = K.Plain(id), K.Plain(number)
    if type(id) ~= "number" or type(number) ~= "number" then return false end
    local line = LineOf(id, "out")
    if not line then MS.heldEarly[id] = number return false end
    MS.heldEarly[id] = nil
    line.held = number
    local text = ChatInfo("GetChatLineText", id)
    if type(text) == "string" and text ~= "" then line.text = text end
    MS.Log("eigene Nachricht vom Spiel zurückgehalten")
    if win and win:IsShown() then MS.Redraw() end
    return true
end

function MS.HeldText(line)
    if not (line.held and line.id) then return "" end
    local function L(what, text) return "|c" .. Hex(C.accent) .. "|Hwccau:" .. what .. ":" .. line.id .. "|h[" .. text .. "]|h|r" end
    return "  |c" .. Hex(C.textMuted) .. "Nicht gesendet – möglicherweise anstößig.|r " .. L("send", "Trotzdem senden") .. " " .. L("edit", "Ändern")
end

function MS.Held(what, id)
    local line, _, c, i = LineOf(id, "out")
    if not (line and line.held) then return false end
    local number = line.held
    if what == "send" then
        ChatInfo("SendCautionaryChatMessage", number)
        line.held = nil
    else
        ChatInfo("DropCautionaryChatMessage", number)
        table.remove(c.lines, i)
        if input then
            input:SetText(MS.PlainText(line.text))
            MS.SafeFocus(input)
        end
    end
    MS.Redraw()
    return true
end

-- 1.1.12.1 (Meldung: eine Spielerin bekommt Battle.net-Fluestern gar nicht
-- zu sehen, bei anderen geht es): der Chatfilter verbirgt, was das Fenster
-- zeigt. Ist das Fenster kurz danach NICHT zu sehen (und nicht absichtlich
-- im Kampf eingeklappt), geht die Nachricht nicht verloren: sie kommt als
-- eigene Zeile in den Chat, und das Fehlerfenster bietet "Melden" an - mit
-- dem Zustand des Fensters, ohne Namen und ohne Text.
MS.SHOW_CHECK = 1.0
function MS.ShownProblem()
    if not win then return "Fenster nicht gebaut" end
    if not K.Bool(win:IsShown(), false) then return "Fenster nicht offen" end
    if not K.Bool(win:IsVisible(), false) then return "Fenster offen, aber unsichtbar (Elternrahmen verborgen)" end
    local a = win.GetEffectiveAlpha and K.Plain(win:GetEffectiveAlpha())
    if type(a) == "number" and a < 0.1 then return string.format("Fenster durchsichtig (Deckkraft %.2f)", a) end
    local l, r, t, b = K.Plain(win:GetLeft()), K.Plain(win:GetRight()), K.Plain(win:GetTop()), K.Plain(win:GetBottom())
    local sw = _G.UIParent and K.Plain(_G.UIParent:GetWidth())
    local sh = _G.UIParent and K.Plain(_G.UIParent:GetHeight())
    if type(l) == "number" and type(r) == "number" and type(t) == "number" and type(b) == "number"
        and type(sw) == "number" and type(sh) == "number" and sw > 0 and sh > 0 then
        local sc = K.Plain(win:GetEffectiveScale()) or 1
        local us = K.Plain(_G.UIParent:GetEffectiveScale()) or 1
        local f = (type(sc) == "number" and type(us) == "number" and us > 0) and sc / us or 1
        if r * f < 20 or l * f > sw - 20 or t * f < 20 or b * f > sh - 20 then
            return string.format("Fenster außerhalb des Bildschirms (%d/%d bis %d/%d)", l, b, r, t)
        end
        if (r - l) * f < 40 or (t - b) * f < 40 then return "Fenster winzig" end
    end
    return nil
end

function MS.ShowStateLines()
    local out = {}
    local function v(fn, ...) if not fn then return "?" end local ok, a = pcall(fn, ...) return ok and tostring(K.Plain(a)) or "?" end
    if win then
        out[#out + 1] = "Fenster: offen " .. v(win.IsShown, win) .. ", sichtbar " .. v(win.IsVisible, win)
            .. ", Deckkraft " .. v(win.GetEffectiveAlpha, win) .. ", Größe " .. v(win.GetEffectiveScale, win)
            .. ", links " .. v(win.GetLeft, win) .. ", unten " .. v(win.GetBottom, win)
            .. ", Schicht " .. v(win.GetFrameStrata, win)
    end
    local up = _G.UIParent
    if up then out[#out + 1] = "UIParent: sichtbar " .. v(up.IsVisible, up) .. ", Deckkraft " .. v(up.GetAlpha, up) end
    out[#out + 1] = "Einstellungen: nur im Fenster " .. tostring(Get("hide")) .. ", direkt senden " .. tostring(Get("direct"))
        .. ", im Kampf zeigen " .. tostring(Get("combat")) .. ", Verlauf " .. tostring(Get("keep"))
    out[#out + 1] = "Im Kampf: " .. tostring(K.InCombat()) .. " · eingeklappt " .. tostring(MS.pending ~= nil or MS.folded ~= nil)
    return out
end

-- 1.1.32.1: erst selbst beheben, dann melden. Gibt zurueck, was danach noch
-- nicht stimmt (nil: jetzt zu sehen).
function MS.Heal(key)
    for _ = 1, 3 do
        local p = MS.ShownProblem()
        if not p then return nil end
        if not win or not K.Bool(win:IsShown(), false) then
            MS.Show(key, true)
        elseif p:find("durchsichtig", 1, true) then
            win:SetAlpha(1)
        elseif p:find("winzig", 1, true) then
            win:SetScale(1)
            win:SetSize(MS.W, MS.H)
        elseif p:find("außerhalb", 1, true) then
            local ui = K.Profile and K.Profile()
            if type(ui) == "table" and type(ui.positions) == "table" then ui.positions.messenger = nil end
            K.ApplyPosition("messenger")
        else
            return p
        end
    end
    return MS.ShownProblem()
end

-- at: wann die Nachricht kam (GetTime).
function MS.CheckShown(key, text, at)
    if not (MS.Active() and MS.Hiding()) then return nil end
    -- Absichtlich zurueckgehalten (Kampf): das Symbol zeigt es, kein Fehler.
    if MS.pending or (K.InCombat() and not Get("combat")) then return nil end
    -- Oberflaeche absichtlich weg (Alt+Z) oder fuer ein Gespraech
    -- ausgeblendet (ui/dialogue.lua): kein Fehler.
    local up = _G.UIParent
    if up and not K.Bool(up:IsShown(), true) then return nil end
    local DL = WeintCodex.UIDialogue
    if DL and DL.win and K.Bool(DL.win:IsShown(), false) then return nil end
    local problem = MS.ShownProblem()
    -- Seither selbst geschlossen: kein Fehler (MS.CloseWindow).
    if problem and MS.closedAt and MS.closedAt >= (at or (Clock() - MS.SHOW_CHECK))
        and not (win and K.Bool(win:IsShown(), false)) then
        MS.stats.closedSoon = (MS.stats.closedSoon or 0) + 1
        MS.Log("Prüfung: vom Spieler geschlossen – kein Fehler")
        return nil
    end
    if problem then
        local was = problem
        problem = MS.Heal(key)
        if not problem then
            MS.stats.healed = (MS.stats.healed or 0) + 1
            MS.stats.healedWhy = was
            MS.Log("Prüfung: " .. was .. " – wieder geöffnet")
            return nil
        end
    end
    MS.stats.shownOk = (MS.stats.shownOk or 0) + (problem and 0 or 1)
    MS.Log("Prüfung nach " .. MS.SHOW_CHECK .. " s: " .. (problem or "Fenster zu sehen"))
    if not problem then return nil end
    MS.stats.notShown = (MS.stats.notShown or 0) + 1
    MS.stats.notShownWhy = problem
    local c = conv[key or ""]
    -- Die Nachricht nicht verlieren: als eigene Zeile in den Chat.
    MS.ToChat(c, text)
    local ER = WeintCodex.UIErrors
    if ER and ER.Record and ER.Announce then
        local lines = { "Messenger: Flüstern im Chat verborgen, Fenster nicht zu sehen.",
            "Art: " .. ((c and c.bn) and "Battle.net" or "Spieler") .. " · Grund: " .. problem }
        for _, l in ipairs(MS.ShowStateLines()) do lines[#lines + 1] = l end
        if MS.hideBy then lines[#lines + 1] = "Zuletzt von außen verborgen: " .. MS.hideBy end
        lines[#lines + 1] = "Protokoll (Sekunden seit dem Laden):"
        for _, l in ipairs(MS.LogLines(15)) do lines[#lines + 1] = "  " .. l end
        local ok, e = pcall(ER.Record, "lua", "Messenger: Flüstern nicht zu sehen (" .. problem .. ")", "", table.concat(lines, "\n"))
        if ok and e then pcall(ER.Announce, e) end
    end
    return problem
end

function MS.WatchShown(key, text)
    local t = _G.C_Timer
    if type(t) == "table" and type(t.After) == "function" then
        local at = Clock()
        t.After(MS.SHOW_CHECK, function() MS.CheckShown(key, text, at) end)
    end
end

-- Abwesend/Beschaeftigt-Antworten und "nicht online": in welches Gespraech?
-- (nil: in keines - dann bleibt es auch im Chat.)
function MS.SystemTarget(event, text, sender)
    text, sender = K.Plain(text), K.Plain(sender)
    if type(text) ~= "string" then return nil end
    if event == "CHAT_MSG_SYSTEM" then
        local pat = NotFoundPattern()
        local who = pat and text:match(pat)
        -- nil, nie false: der Filter fragt "~= nil" - ohne Muster des
        -- Spiels verbarg er sonst JEDE Systemzeile.
        local c = who and conv[KeyFor(who)] or nil
        if not c then return nil end
        return c, c.name .. " ist nicht online."
    elseif type(sender) == "string" then
        local c = conv[KeyFor(sender)]
        if not c then return nil end
        return c, (event == "CHAT_MSG_AFK" and "Abwesend" or "Beschäftigt") .. (text ~= "" and (": " .. text) or "")
    end
    return nil
end

function MS.OnSystem(event, text, sender)
    if not MS.Active() then return end
    local c, line = MS.SystemTarget(event, text, sender)
    if not c then return end
    MS.Add(c, "sys", line)
    if win and win:IsShown() then MS.Redraw() end
end

--------------------------------------------------
-- Nur im Fenster: der Chatfilter (6.19.1.0)
--------------------------------------------------
-- true heisst: diese Zeile zeigt der Chat nicht. Nie veraenderte Angaben
-- zurueck - nur verbergen, und nur, was das Fenster selbst hat.

local FILTER_EVENTS = { "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM", "CHAT_MSG_BN_WHISPER",
                        "CHAT_MSG_BN_WHISPER_INFORM", "CHAT_MSG_AFK", "CHAT_MSG_DND", "CHAT_MSG_SYSTEM" }

function MS.ChatFilter(_, event, text, sender, ...)
    if not MS.Hiding() then return false end
    if WHISPER_EVENT[event] then
        -- an 13. Stelle die Nummer des Battle.net-Kontos (wie OnEvent)
        local bnID = BN_EVENT[event] and select(11, ...) or nil
        if K.IsSecret(text) or K.IsSecret(sender) then MS.SecretInFilter() end
        return MS.Capturable(event, text, sender, bnID)
    end
    return MS.SystemTarget(event, text, sender) and true or false
end

-- 1.1.16.2 (Fehlerbericht: "ChatFrameUtil.lua:638: attempt to compare
-- local 'value' (a secret string value, while execution tainted by
-- 'WeintCodex')" in GetLastTellTarget nach der Taste R): der Chat ruft
-- unseren Filter mitten in seiner Behandlung des Fluesterns auf. Danach ist
-- der Rest dieser Behandlung "von WeintCodex" - auch das Merken, wem R
-- antwortet. Bleibt die Zeile im Chat (der Filter gibt false: geheimer
-- Absender, im Kampf), merkt sich das Spiel einen geheimen Namen unter
-- unserem Namen, und R scheitert spaeter beim Vergleich. Darum ist der
-- Filter nur angemeldet, solange er etwas verbergen soll UND kein Geheimes
-- kommen kann: nicht im Kampf (Chat ist dort geheim), nicht mehr, nachdem
-- einmal ausserhalb des Kampfes Geheimes kam (bis zum Neuladen), nie bei
-- "Nur im Fenster" aus. Ohne Filter steht das Fluestern auch im Chat -
-- das Fenster bekommt es trotzdem.
MS.FILTER_EVENTS = FILTER_EVENTS

local function FilterApi()
    local util = _G.ChatFrameUtil
    if type(util) == "table" and type(util.AddMessageEventFilter) == "function" then
        return util.AddMessageEventFilter, util.RemoveMessageEventFilter, "ChatFrameUtil.AddMessageEventFilter"
    elseif type(_G.ChatFrame_AddMessageEventFilter) == "function" then
        return _G.ChatFrame_AddMessageEventFilter, _G.ChatFrame_RemoveMessageEventFilter, "ChatFrame_AddMessageEventFilter"
    end
    return nil
end

-- 1.1.18.0: dazu nur mit "direkt senden" (sonst ist R im Chat der einzige
-- Weg zu antworten, und R kennt nur, was der Chat gezeigt hat), nie in einer
-- Instanz und nie in der Chatsperre des Spiels - dort kann Geflüstertes
-- auch ausserhalb des Kampfes geheim sein. Ein geheimer Absender, den unser
-- Filter durchlaesst, merkt sich das Spiel aus WeintCodex heraus - genau der
-- Name, an dem R spaeter scheitert.
function MS.InInstance()
    local f = _G.IsInInstance
    if type(f) ~= "function" then return false end
    local ok, inside = pcall(f)
    return ok and K.Bool(K.Plain(inside), false) or false
end
function MS.ChatLockdown()
    local ci = _G.C_ChatInfo
    local f = type(ci) == "table" and ci.InChatMessagingLockdown
    if type(f) ~= "function" then return false end
    local ok, locked = pcall(f)
    return ok and K.Bool(K.Plain(locked), false) or false
end
function MS.WantFilter()
    return MS.Active() and Get("hide") and Get("direct") and not MS.fighting and not Fighting()
        and not MS.secretOutside and not MS.InInstance() and not MS.ChatLockdown() and true or false
end

local function SyncFilter()
    local add, remove, api = FilterApi()
    if not add then
        MS.filterApi, MS.filterOn = false, false
        return false
    end
    MS.filterApi = api
    local want = MS.WantFilter()
    if want and not MS.filterOn then
        for _, e in ipairs(FILTER_EVENTS) do pcall(add, e, MS.ChatFilter) end
        MS.filterOn = true
    elseif not want and MS.filterOn and type(remove) == "function" then
        for _, e in ipairs(FILTER_EVENTS) do pcall(remove, e, MS.ChatFilter) end
        MS.filterOn = false
    end
    if MS.SyncReplyKey then MS.SyncReplyKey() end
    return MS.filterOn
end
MS.SyncFilter = SyncFilter
MS.AddFilter = SyncFilter

-- Geheimes im Filter: ausserhalb des Kampfes heisst das, die Sperre kommt
-- auch dort - Filter bis zum Neuladen ab. Nie in der Schleife des Chats
-- austragen (sie laeuft gerade ueber genau diese Liste): einen Takt spaeter.
function MS.SecretInFilter()
    if MS.fighting or Fighting() or MS.secretOutside then return end
    MS.secretOutside = true
    MS.Log("Geheimes Flüstern außerhalb des Kampfes – „Nur im Fenster“ bis zum Neuladen aus")
    local after = _G.C_Timer and _G.C_Timer.After
    if type(after) == "function" then pcall(after, 0, SyncFilter) end
end

--------------------------------------------------
-- "/w Name" und Klick auf einen Namen (6.19.1.0)
--------------------------------------------------
-- Die Chatzeile des Spiels bleibt unberuehrt: WeintCodex haengt sich nur
-- hinten an (HookScript) und LIEST, an wen sie gerade fluestert. Ein
-- Gespraech geht einmal je Ziel auf, bis die Zeile wieder zu ist.

local lastEdit = setmetatable({}, { __mode = "k" })

function MS.KeyForTarget(kind, target)
    if kind == "WHISPER" then
        local key = KeyFor(target)
        -- Getippt ("/w anna") nur fuer ein neues Gespraech: den richtigen
        -- Namen kennt das bestehende schon.
        if conv[key] then Touch(key) else MS.Ensure(key, MS.Short(target) or target, target, nil) end
        return key
    end
    for key, c in pairs(conv) do
        if c.bn and c.name == target then
            Touch(key)
            return key
        end
    end
    local f = _G.BNet_GetBNetIDAccount
    if type(f) ~= "function" then return nil end
    local ok, id = pcall(f, target)
    id = ok and K.Plain(id) or nil
    if type(id) ~= "number" then return nil end
    local key = KeyFor(nil, id)
    MS.Ensure(key, target, id, true)
    return key
end

--------------------------------------------------
-- Die Taste "Antworten" (6.19.1.2, Beta-Test: "wenn ich die Taste druecke
-- zum Antworten (Standard R), soll das Fenster wieder aufgehen")
--------------------------------------------------
-- Das Spiel antwortet dem, den sein Chat zuletzt gezeigt hat - verbirgt
-- der Chat das Fluestern (msgHideChat), ist das ein ALTER Name oder gar
-- keiner. Darum: das Fenster geht beim zuletzt Fluesternden auf
-- (MS.lastIn), und zielt die Chatzeile auf jemand anderen, oeffnet
-- WeintCodex sie neu mit "/w Name" - derselbe Weg wie der Klick in die
-- Antwortzeile (OpenGameReply, seit 6.19.0.0), nie Attribute der Zeile
-- setzen und nie ChatEdit_SetLastTellTarget (taint, s. o.).

local function ActiveEdit()
    local util = _G.ChatFrameUtil
    local f = (type(util) == "table" and util.GetActiveWindow) or _G.ChatEdit_GetActiveWindow
    if type(f) ~= "function" then return nil end
    local ok, eb = pcall(f)
    return ok and type(eb) == "table" and eb or nil
end

-- Fokus ins eigene Feld (1.0.5.58, Bericht aus den Todesminen): nimmt
-- WeintCodex einer offenen Chatzeile den Fokus, schliesst das Spiel sie in
-- unserem Aufruf - im Kampf und in Instanzen rechnet es dabei mit geheimen
-- Werten und bricht ab ("secret number value, tainted by WeintCodex").
-- Dort bleibt die Chatzeile darum, wie sie ist.
-- 1.1.11.4 (Fehlerbericht aus Eisenschmiede, ohne Kampf, ohne Instanz:
-- "ChatFrameEditBox.lua:713 ... secret number value (execution tainted by
-- 'WeintCodex')", ueber SafeFocus nach der Taste R): es passiert auch
-- draussen. Darum IMMER: ist eine Chatzeile des Spiels offen, nimmt
-- WeintCodex ihr den Fokus nicht - geschrieben wird dann dort, gezielt auf
-- das Gespraech (MS.FocusOrReply). Schliessen darf sie nur der Spieler.
-- 1.1.32.1: schliessen darf die Zeile aber das Spiel selbst - siehe
-- MS.CloseGameEdit.
function MS.SafeFocus(box)
    if not (box and box.SetFocus) then return false end
    if ActiveEdit() then
        MS.stats.focusKept = (MS.stats.focusKept or 0) + 1
        return false
    end
    box:SetFocus()
    return true
end
--------------------------------------------------
-- Die Chatzeile dem Fenster uebergeben (1.1.32.1)
--------------------------------------------------
-- Meldung: "wenn man als erstes jemanden anwhispern will, oeffnet sich zwar
-- der Messenger, aber geschrieben wird die erste Nachricht unten im Chat".
-- Den Fokus selbst nehmen geht nicht (SafeFocus): das Schliessen der Zeile
-- liefe dann in unserem Aufruf und verunreinigte sie bis zum Neuladen.
-- Der SecureStateDriver des Spiels verbirgt Rahmen dagegen in SEINEM Code:
-- "[nocombat] hide" wird beim Eintragen sofort ausgefuehrt, danach wird der
-- Eintrag gleich wieder geloescht. Dass dieser Weg sauber bleibt, zeigen die
-- Gruppenrahmen: sie werden genau so im Kampf ein- und ausgeblendet.
-- Eintragen geht nur ausserhalb des Kampfes.
-- Ob es wirklich sauber bleibt, misst MS.CheckTaken (issecurevariable nennt
-- das Addon): steht dort WeintCodex, schaltet sich der Weg ab.

-- Hat WeintCodex die Chatzeile verunreinigt? nil: nicht messbar.
function MS.EditTainted(eb)
    local isv = _G.issecurevariable
    if type(isv) ~= "function" then return nil end
    for _, name in ipairs({ "ACTIVE_CHAT_EDIT_BOX", "LAST_ACTIVE_CHAT_EDIT_BOX" }) do
        local ok, secure, by = pcall(isv, name)
        if ok and not secure and by == "WeintCodex" then return true end
    end
    -- Schreibt das Spiel beim Schliessen selbst (ResetChatType).
    if eb then
        local ok, secure, by = pcall(isv, eb, "tabCompleteTableIndex")
        if ok and not secure and by == "WeintCodex" then return true end
    end
    return false
end

function MS.TakeBlocked()
    local ui = K.Profile and K.Profile()
    return type(ui) == "table" and ui.msgTakeBlocked == WeintCodex.Version or false
end

-- Nach dem Uebergeben und beim naechsten Oeffnen der Zeile.
function MS.CheckTaken(eb)
    if not MS.takeWatch then return end
    if not MS.EditTainted(eb) then
        if ActiveEdit() then MS.takeWatch = nil end   -- wieder offen und sauber
        return
    end
    MS.takeWatch = nil
    local ui = K.Profile and K.Profile()
    if type(ui) == "table" then ui.msgTakeBlocked = WeintCodex.Version end
    MS.Log("Chatzeile übergeben verunreinigt sie – ab jetzt bleibt sie offen")
end

-- Verbirgt die Chatzeile mit dem Code des Spiels. true: sie ist zu.
-- plain: Chatart, auf die sie danach steht (sonst fluesterte das naechste
-- Enter weiter und kaeme nie wieder in Gilde oder Gruppe).
function MS.CloseGameEdit(eb, plain)
    local set, unset = _G.RegisterAttributeDriver, _G.UnregisterAttributeDriver
    if type(set) ~= "function" or type(unset) ~= "function" or not eb or Fighting() or MS.fighting
        or MS.TakeBlocked() or MS.ChatLockdown() then return false end
    local before = MS.EditTainted(eb)
    local function Once(attr, value)
        pcall(set, eb, attr, "[nocombat] " .. value)
        pcall(unset, eb, attr)
    end
    local function Usable(v)
        return type(v) == "string" and v:find("^[%u_]+$") and not v:find("WHISPER", 1, true) and v or nil
    end
    local sticky = Usable(K.Plain(eb:GetAttribute("stickyType")))
    plain = sticky or Usable(plain) or "SAY"
    if not sticky then Once("stickyType", plain) end
    Once("chatType", plain)
    Once("state-visibility", "hide")
    -- Im Stil "im" steht die leere Zeile sonst blass da: wieder zeigen.
    local PF = WeintCodex.UIProfile
    if ActiveEdit() ~= eb and PF and PF.GetCVar and PF.GetCVar("chatStyle") == "im" then
        Once("state-visibility", "show")
    end
    local closed = ActiveEdit() == nil
    MS.stats[closed and "taken" or "takeFailed"] = (MS.stats[closed and "taken" or "takeFailed"] or 0) + 1
    if before == false then
        MS.takeWatch = true
        MS.CheckTaken(eb)
    end
    K.ChatTaintNote("Messenger: Zeile übergeben", eb)
    return closed
end

-- Ins eigene Feld, sonst die Chatzeile des Spiels auf das Gespraech.
-- 1.1.18.0: ist die Chatzeile des Spiels offen, bleibt sie, wie sie ist -
-- WeintCodex richtet sie nicht mehr selbst aus (s. OpenGameReply).
function MS.FocusOrReply(key)
    if input and MS.SafeFocus(input) then return true end
    -- R des Spiels oeffnet seine Zeile gerade erst: MS.OnChatEdit uebernimmt.
    local eb = ActiveEdit()
    if eb and eb.setText == 1 then return false end
    if eb and MS.EditAimsAt(key) and MS.TakeFocus(eb) then return true end
    if conv[key] and not MS.EditAimsAt(key) then
        MS.Note("Die Chatzeile des Spiels ist offen – schreib dort oder schließe sie mit Esc und antworte im Fenster.")
    end
    return false
end

-- Zielt die offene Chatzeile schon auf dieses Gespraech?
function MS.EditAimsAt(key)
    local eb = ActiveEdit()
    local c = conv[key or ""]
    if not eb or not c or not eb.GetAttribute then return false end
    local kind, target = K.Plain(eb:GetAttribute("chatType")), K.Plain(eb:GetAttribute("tellTarget"))
    if type(target) ~= "string" then return false end
    if kind == "WHISPER" then return not c.bn and KeyFor(target) == key end
    if kind == "BN_WHISPER" then return c.bn and c.name == target or false end
    return false
end

function MS.OnReply(_, src)
    if not MS.Active() then return end
    -- Haken und Tastenwaechter koennen beide feuern: einmal genuegt.
    local now = _G.GetTime and K.Plain(_G.GetTime()) or 0
    if type(now) == "number" and MS.replySrc and MS.replySrc ~= src and MS.replyAt
       and now - MS.replyAt < 0.3 then return end
    MS.replyAt, MS.replySrc = now, src
    local key = MS.lastIn
    if not (key and conv[key]) then return end
    Touch(key)
    conv[key].live = true      -- auch, wenn es aus der Liste genommen war
    -- Ausdruecklich gedrueckt: auch im Kampf auf, und gelesen.
    MS.Show(key)
    -- Erst im naechsten Bild (6.19.1.3, Beta-Test: "wenn ich r druecke,
    -- ist im Chat auch schon direkt r im Eingabefenster"): die Taste ist
    -- noch nicht fertig - ihr Zeichen landet in der Zeile, die WeintCodex
    -- im selben Augenblick oeffnet. Danach ersetzt "/w Name" alles darin.
    local function Hand()
        if not (MS.Active() and conv[key]) then return end
        if Fighting() then return end   -- Fenster ja, Chatzeile des Spiels nie
        if Get("direct") then MS.FocusOrReply(key) end
    end
    local t = _G.C_Timer
    if type(t) == "table" and type(t.After) == "function" then t.After(0, Hand) else Hand() end
end

-- Letzte Chatart ohne Fluestern und letztes Ziel je Zeile.
local lastPlain = setmetatable({}, { __mode = "k" })
local lastTell = setmetatable({}, { __mode = "k" })

function MS.OnChatEdit(eb)
    MS.CheckTaken()
    if not (MS.Active() and Get("outgoing")) or type(eb) ~= "table" or not eb.GetAttribute then return end
    local kind, target = K.Plain(eb:GetAttribute("chatType")), K.Plain(eb:GetAttribute("tellTarget"))
    if (kind ~= "WHISPER" and kind ~= "BN_WHISPER") or type(target) ~= "string" or target == "" then
        lastEdit[eb] = nil
        if type(kind) == "string" and not kind:find("WHISPER", 1, true) then lastPlain[eb] = kind end
        return
    end
    local sig = kind .. "\1" .. target
    if lastEdit[eb] == sig then return end
    lastEdit[eb] = sig
    -- Nur Enter gedrueckt, und das Spiel fluestert von selbst weiter (Stil
    -- der Zeile): wer jetzt "/g" tippt, tippt es nicht in den Messenger.
    local again = lastTell[eb] == sig and K.Plain(eb:GetAttribute("stickyType")) == kind
    lastTell[eb] = sig
    local key = MS.KeyForTarget(kind, target)
    if not key then return end
    -- 1.0.2.6 (Video einer Spielerin: Rechtsklick > Fluestern oeffnete den
    -- Messenger beim falschen Gespraech, im Verlauf): ein Gespraech nur aus
    -- dem Verlauf galt als "nicht sichtbar", das Fenster sprang aufs erste
    -- sichtbare. Wer selbst fluestern will, meint dieses Gespraech - es
    -- gilt ab jetzt als laufend, und das Fenster zeigt Gespraeche, nicht den
    -- Verlauf.
    if conv[key] then conv[key].live = true end
    MS.historyMode = false
    if win and win:IsShown() then
        MS.Select(key)
    else
        Current(key)
        -- 1.1.18.1 (Wunsch: "auch im Kampf"): selbst gefluestert heisst
        -- gewollt - auch im Kampf auf, nicht erst danach.
        if Fighting() then MS.Show(key) else Pop(key) end
    end
    -- 6.30.35.0 (Beta-Test: "Rechtsklick > Fluestern oeffnet den Messenger,
    -- aber unten ist trotzdem die Eingabe"), 1.1.32.1: mit "direkt senden"
    -- schreibt man im Fenster - auch die erste Nachricht. Schon Getipptes
    -- ("/w Name Text") kommt mit.
    if not again then MS.TakeFocus(eb) end
end

MS.TAKE_TRIES = 4
function MS.TakeFocus(eb)
    if not Get("direct") or not (win and win:IsShown()) or not input or Fighting() then return false end
    local t = _G.C_Timer
    local after = type(t) == "table" and type(t.After) == "function" and t.After or nil
    local key, tries = MS.current, 0
    local function Take()
        if not (win and win:IsShown()) or MS.current ~= key or MS.historyMode or MS.copyMode then return end
        if ActiveEdit() ~= eb or not eb then MS.SafeFocus(input) return end
        -- Das Spiel setzt den Text erst im naechsten Bild ein: abwarten.
        tries = tries + 1
        if eb.setText == 1 and after and tries < MS.TAKE_TRIES then after(0, Take) return end
        local text = eb.GetText and K.Plain(eb:GetText())
        if type(text) ~= "string" or text:find("^%s*/") then return end   -- unlesbar oder ein Befehl
        if not MS.CloseGameEdit(eb, lastPlain[eb]) then return end
        if text:find("%S") then
            local have = K.Plain(input:GetText())
            have = type(have) == "string" and have or ""
            input:SetText((have:find("%S") and (have:gsub("%s+$", "") .. " ") or "") .. text)
        end
        MS.SafeFocus(input)
    end
    if after then after(0, Take) else Take() end
    return true
end

local editHooked, headerHooked, replyHooked = {}, false, false
local function HookChatEdit()
    local function Forget(self) lastEdit[self] = nil end
    for i = 1, (_G.NUM_CHAT_WINDOWS or 10) do
        local eb = _G["ChatFrame" .. i .. "EditBox"]
        if type(eb) == "table" and eb.HookScript and not editHooked[eb] then
            editHooked[eb] = true
            pcall(eb.HookScript, eb, "OnShow", MS.OnChatEdit)
            pcall(eb.HookScript, eb, "OnTextChanged", MS.OnChatEdit)
            pcall(eb.HookScript, eb, "OnHide", Forget)
            -- In den Chat geschrieben: Enter gehoert wieder dem Chat.
            pcall(eb.HookScript, eb, "OnEnterPressed", function(self)
                local text = self.GetText and K.Plain(self:GetText())
                if type(text) == "string" and text:find("%S") then MS.enterKey = nil end
            end)
        end
    end
    if not headerHooked and type(_G.hooksecurefunc) == "function" and type(_G.ChatEdit_UpdateHeader) == "function" then
        headerHooked = true
        pcall(_G.hooksecurefunc, "ChatEdit_UpdateHeader", MS.OnChatEdit)
    end
    -- Die Taste "Antworten" (R): hinten an die Funktion des Spiels.
    if not replyHooked and type(_G.hooksecurefunc) == "function" then
        local util = _G.ChatFrameUtil
        if type(util) == "table" and type(util.ReplyTell) == "function" then
            replyHooked = pcall(_G.hooksecurefunc, util, "ReplyTell", MS.OnReply)
        end
        if type(_G.ChatFrame_ReplyTell) == "function" then
            replyHooked = pcall(_G.hooksecurefunc, "ChatFrame_ReplyTell", MS.OnReply) or replyHooked
        end
    end
end
MS.HookChatEdit = HookChatEdit

--------------------------------------------------
-- "Im Messenger fluestern" im Rechtsklickmenue (1.1.18.1)
--------------------------------------------------
-- Wunsch: "wenn ich bei jemandem auf Fluestern klicke, dass der Messenger
-- aufgeht und ich dort dann schreiben kann. Auch im Kampf." Der Eintrag
-- "Fluestern" des Spiels oeffnet immer die Chatzeile des Spiels - umlenken
-- liesse er sich nur, indem WeintCodex Code des Spiels ersetzt (verunreinigt
-- den Chat, s. OpenGameReply). Darum ein EIGENER Eintrag darunter, ueber
-- Menu.ModifyMenu (wie im Aufspuermenue, ui/gathertrack.lua): Fenster auf,
-- auch im Kampf, Schreibmarke ins eigene Feld. Die Chatzeile des Spiels
-- bleibt dabei unberuehrt.
MS.MENU_TAGS = { "MENU_UNIT_PLAYER", "MENU_UNIT_TARGET", "MENU_UNIT_FOCUS", "MENU_UNIT_PARTY", "MENU_UNIT_RAID_PLAYER",
                 "MENU_UNIT_RAID", "MENU_UNIT_FRIEND", "MENU_UNIT_BN_FRIEND", "MENU_UNIT_GUILD",
                 "MENU_UNIT_COMMUNITIES_GUILD_MEMBER", "MENU_UNIT_COMMUNITIES_WOW_MEMBER", "MENU_UNIT_CHAT_ROSTER" }
MS.MENU_LABEL = "Im Messenger flüstern"
MS.menu = { hooked = 0, built = 0, used = 0 }

local function PlainString(v)
    v = K.Plain(v)
    return (type(v) == "string" and v ~= "") and v or nil
end

-- Wen meint das Menue? Name (mit Realm) oder Battle.net-Konto - nur, was
-- der Client offen sagt; Geheimes oder Unklares: kein Eintrag.
function MS.MenuTarget(data)
    if type(data) ~= "table" then return nil end
    local bnID = K.Plain(data.bnetIDAccount)
    if type(bnID) ~= "number" and type(data.accountInfo) == "table" then bnID = K.Plain(data.accountInfo.bnetAccountID) end
    if type(bnID) == "number" then
        local name = PlainString(data.name)
            or (type(data.accountInfo) == "table" and PlainString(data.accountInfo.accountName))
        if not name then return nil end
        return { bn = true, id = bnID, name = name }
    end
    local unit = PlainString(data.unit)
    if unit then
        local isPlayer = _G.UnitIsPlayer
        if type(isPlayer) == "function" then
            local ok, yes = pcall(isPlayer, unit)
            if not (ok and K.Bool(yes, false)) then return nil end
        end
        local isMe = _G.UnitIsUnit
        if type(isMe) == "function" then
            local ok, me = pcall(isMe, unit, "player")
            if ok and K.Bool(me, true) then return nil end
        end
    end
    local name, realm = PlainString(data.name), PlainString(data.server)
    if not name and unit and type(_G.UnitName) == "function" then
        local ok, n, r = pcall(_G.UnitName, unit)
        if ok then name, realm = PlainString(n), PlainString(r) end
    end
    if not name then return nil end
    if not realm and name:find("-", 1, true) then name, realm = name:match("^(.-)%-(.+)$") end
    local full = realm and (name .. "-" .. realm) or name
    if full == MS.Me() or (name .. "-" .. (MyRealm() or "")) == MS.Me() and (not realm or realm == MyRealm()) then return nil end
    return { name = name, target = full }
end

-- Fenster beim Gespraech auf - ausdruecklich gewollt, also auch im Kampf -
-- und die Schreibmarke ins eigene Feld (im naechsten Bild: der Klick ist
-- dann fertig, das Menue zu).
function MS.WhisperTo(who)
    if not MS.Active() or type(who) ~= "table" then return false end
    local key
    if who.bn then
        key = "bn:" .. who.id
        MS.Ensure(key, who.name, who.id, true)
    else
        key = KeyFor(who.target)
        MS.Ensure(key, MS.Short(who.target) or who.name, who.target, nil)
    end
    conv[key].live = true
    MS.historyMode = false
    MS.menu.used = MS.menu.used + 1
    MS.Show(key)
    local function Focus()
        if not (MS.Active() and conv[key] and win and win:IsShown()) then return end
        if not Get("direct") then
            MS.Note("Senden aus dem Fenster ist aus – schalte „Direkt aus dem Fenster senden“ ein.")
            return
        end
        MS.FocusOrReply(key)
    end
    local t = _G.C_Timer
    if type(t) == "table" and type(t.After) == "function" then t.After(0, Focus) else Focus() end
    return true
end

function MS.FillMenu(root, data)
    if not MS.Active() or type(root) ~= "table" or type(root.CreateButton) ~= "function" then return false end
    local who = MS.MenuTarget(data)
    if not who then return false end
    pcall(WeintCodex.UIErrors.FixMenu, root, data, function() MS.WhisperTo(who) end)
    MS.menu.built = MS.menu.built + 1
    if root.CreateDivider then root:CreateDivider() end
    root:CreateButton(MS.MENU_LABEL, function() MS.WhisperTo(who) end)
    return true
end

function MS.HookMenus()
    local M = _G.Menu
    if MS.menu.hooked > 0 or type(M) ~= "table" or type(M.ModifyMenu) ~= "function" then return MS.menu.hooked end
    for _, tag in ipairs(MS.MENU_TAGS) do
        if pcall(M.ModifyMenu, tag, function(_, root, data) MS.FillMenu(root, data) end) then
            MS.menu.hooked = MS.menu.hooked + 1
        end
    end
    return MS.menu.hooked
end

-- Tastenwaechter (6.90.0.0, Wunsch: "Wenn ich auf R druecke ... soll sich
-- der Messenger auch oeffnen. Belege ich das auf eine andere Taste, dann
-- auch"): der Haken an ReplyTell feuert auf Forever nicht verlaesslich.
-- Ein unsichtbarer Rahmen liest jede Taste mit, reicht sie weiter
-- (nie verschluckt) und fragt das Spiel, welche Belegung sie hat -
-- so gilt jede Taste, die der Spieler "Auf Fluestern antworten" gibt.
function MS.KeyIsReply(key)
    if type(key) ~= "string" or type(_G.GetBindingAction) ~= "function" then return false end
    local mods = ""
    if _G.IsAltKeyDown and K.Bool(_G.IsAltKeyDown(), false) then mods = mods .. "ALT-" end
    if _G.IsControlKeyDown and K.Bool(_G.IsControlKeyDown(), false) then mods = mods .. "CTRL-" end
    if _G.IsShiftKeyDown and K.Bool(_G.IsShiftKeyDown(), false) then mods = mods .. "SHIFT-" end
    local ok, action = pcall(_G.GetBindingAction, mods .. key)
    return ok and K.Plain(action) == "REPLY"
end

-- Esc - oder die Taste, die der Spieler dem Spielmenue gegeben hat.
function MS.KeyIsMenu(key)
    if key == "ESCAPE" then return true end
    if type(key) ~= "string" or type(_G.GetBindingAction) ~= "function" then return false end
    local ok, action = pcall(_G.GetBindingAction, key)
    return ok and K.Plain(action) == "TOGGLEGAMEMENU"
end

local keyWatch = CreateFrame("Frame", "WeintCodexReplyKeyWatch", UIParent)
MS.keyWatch = keyWatch
if keyWatch.EnableKeyboard then
    pcall(keyWatch.EnableKeyboard, keyWatch, true)
    if keyWatch.SetPropagateKeyboardInput then pcall(keyWatch.SetPropagateKeyboardInput, keyWatch, true) end
    keyWatch:SetScript("OnKeyDown", function(_, key)
        if MS.KeyIsMenu(key) then MS.escAt = Clock() end
        -- Liegt R gerade auf unserem Knopf (MS.SyncReplyKey), antwortet der.
        if MS.KeyIsReply(key) then
            if not MS.replyKeys then MS.OnReply(nil, "key") end
        elseif MS.KeyIsOpenChat(key) then MS.OnEnterKey() end
    end)
end

-- 1.1.18.0: im Kampf liest WeintCodex keine Taste mit - die Taste R gehoert
-- dort ganz dem Spiel (Fehlerbericht GetLastTellTarget, s. OpenGameReply).
-- PLAYER_REGEN_DISABLED kommt vor der Sperre.
function MS.WatchKeys(on)
    if not keyWatch.EnableKeyboard then return end
    pcall(keyWatch.EnableKeyboard, keyWatch, on and true or false)
end

-- Die Taste "Antworten", solange der Chat Geflüstertes verbirgt (1.1.18.0).
-- Dann kennt das Spiel den letzten Fluesternden nicht (verborgen heisst: nie
-- gemerkt), und R zielte auf einen Alten. Statt die Chatzeile danach selbst
-- umzustellen (verunreinigt sie, s. OpenGameReply), belegt WeintCodex jede
-- Taste mit "Auf Fluestern antworten" vorrangig mit einem eigenen Knopf:
-- Fenster beim Letzten auf, Fokus ins eigene Feld. Nur ausserhalb des Kampfes
-- (Vorrang-Belegungen sind im Kampf gesperrt); vor dem Kampf (PLAYER_REGEN_
-- DISABLED, noch ohne Sperre) faellt sie weg - im Kampf verbirgt der Chat
-- nichts, und R ist wieder ganz die Taste des Spiels.
local replyButton = CreateFrame("Button", "WeintCodexReplyButton", UIParent)
MS.replyButton = replyButton
replyButton:SetScript("OnClick", function() MS.OnReply(nil, "button") end)

function MS.ReplyBindingKeys()
    local f = _G.GetBindingKey
    if type(f) ~= "function" then return {} end
    local ok, a, b = pcall(f, "REPLY")
    local out = {}
    if ok then
        a, b = K.Plain(a), K.Plain(b)
        if type(a) == "string" and a ~= "" then out[#out + 1] = a end
        if type(b) == "string" and b ~= "" then out[#out + 1] = b end
    end
    return out
end

function MS.SyncReplyKey()
    if Fighting() then return false end
    local set, clear = _G.SetOverrideBindingClick, _G.ClearOverrideBindings
    if type(set) ~= "function" or type(clear) ~= "function" then return false end
    local want = MS.filterOn and MS.WantFilter() or false
    local keys = want and MS.ReplyBindingKeys() or {}
    local sig = table.concat(keys, ",")
    if want and #keys > 0 then
        if MS.replyKeys == sig then return true end
        pcall(clear, replyButton)
        for _, key in ipairs(keys) do pcall(set, replyButton, true, key, "WeintCodexReplyButton") end
        MS.replyKeys = sig
        return true
    end
    if MS.replyKeys then
        pcall(clear, replyButton)
        MS.replyKeys = nil
    end
    return false
end

local ev = CreateFrame("Frame")
MS.events = ev
local EVENTS = { "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM", "CHAT_MSG_BN_WHISPER", "CHAT_MSG_BN_WHISPER_INFORM",
                 "CAUTIONARY_CHAT_MESSAGE",
                 "CHAT_MSG_AFK", "CHAT_MSG_DND", "CHAT_MSG_SYSTEM", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED",
                 "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN", "GUILD_ROSTER_UPDATE",
                 "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "UPDATE_BINDINGS" }

local function OnEvent(_, event, a1, a2, ...)
    if event == "CHAT_MSG_WHISPER" or event == "CHAT_MSG_WHISPER_INFORM" then
        -- Angaben des Spiels: Text, Absender, ..., an 12. Stelle die GUID.
        local guid = select(10, ...)
        MS.OnWhisper(event, a1, a2, guid, nil, (select(9, ...)))
    elseif event == "CHAT_MSG_BN_WHISPER" or event == "CHAT_MSG_BN_WHISPER_INFORM" then
        -- ... an 13. Stelle die Nummer des Battle.net-Kontos.
        local bnID = select(11, ...)
        MS.OnWhisper(event, a1, a2, nil, bnID, (select(9, ...)))
    elseif event == "CAUTIONARY_CHAT_MESSAGE" then
        MS.OnHeld(a1, a2)
    elseif event == "PLAYER_REGEN_DISABLED" then
        -- vor der Sperre: InCombatLockdown ist hier noch falsch
        MS.fighting = true
        MS.WatchKeys(false)
        SyncFilter()
        MS.OnCombat(true)
    elseif event == "PLAYER_REGEN_ENABLED" then
        MS.fighting = false
        MS.WatchKeys(true)
        SyncFilter()
        MS.ResetNote()
        MS.OnCombat(false)
    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" or event == "UPDATE_BINDINGS" then
        -- Instanz betreten/verlassen, Tasten neu belegt.
        if not Fighting() then
            if event == "UPDATE_BINDINGS" then MS.replyKeys = nil end
            SyncFilter()
        end
    elseif event == "GUILD_ROSTER_UPDATE" then
        if not Fighting() then MS.ScanGuild() end
    elseif event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
        MS.OnBlocked(a1)
    else
        MS.OnSystem(event, a1, a2)
    end
end
ev:SetScript("OnEvent", K.Measured("Flüstern", OnEvent))
MS.OnEvent = OnEvent

local function Apply()
    local on = MS.Active()
    if not on and MS.copyMode then MS.SetCopyMode(false) end
    for _, e in ipairs(EVENTS) do
        if on then pcall(ev.RegisterEvent, ev, e) else pcall(ev.UnregisterEvent, ev, e) end
    end
    SyncFilter()
    if on then HookChatEdit() MS.HookMenus() end
    MS.WatchKeys(on and not Fighting())
    if K.SetMoverEnabled and win then K.SetMoverEnabled("messenger", on) end
    if K.SetMoverEnabled and icon then K.SetMoverEnabled("messengerIcon", on and Get("icon")) end
    if not on then
        MS.pending, MS.folded = nil, nil
        MS.HideWindow()
    elseif win and win:IsShown() then
        MS.ApplyFont()
        MS.Redraw()
    end
    MS.UpdateIcon()
end
MS.Apply = Apply

--------------------------------------------------
-- Bericht (/wcui prüfen)
--------------------------------------------------

function MS.StatusLines()
    local out = {}
    local function has(f) return type(f) == "function" and "ja" or "nein" end
    local ci = type(_G.C_ChatInfo) == "table" and _G.C_ChatInfo or {}
    out[#out + 1] = "SendChatMessage: " .. has(ci.SendChatMessage or _G.SendChatMessage)
        .. " · BNSendWhisper: " .. has(_G.BNSendWhisper) .. " · Chatzeile öffnen: "
        .. has((_G.ChatFrameUtil and _G.ChatFrameUtil.OpenChat) or _G.ChatFrame_OpenChat)
    local ui = WeintCodex.SavedData and WeintCodex.SavedData.ui
    local blocked = type(ui) == "table" and ui.msgDirectBlocked
    out[#out + 1] = "Direkt senden: " .. (Get("direct") and "an" or "aus")
        .. (blocked and _G.date and (" · gemessen gesperrt am " .. _G.date("%d.%m. %H:%M", blocked)) or "")
        .. (MS.lastDirect and (" · zuletzt " .. MS.lastDirect) or "")
    out[#out + 1] = string.format("Eingehend im Fenster gezeigt: %d · nicht zu sehen: %d%s · Battle.net ohne Namen: %d",
        MS.stats.shownOk or 0, MS.stats.notShown or 0,
        MS.stats.notShownWhy and (" (zuletzt: " .. MS.stats.notShownWhy .. ")") or "", MS.stats.bnNoName or 0)
    out[#out + 1] = string.format("Offen geblieben, obwohl das Spiel alle Fenster schloss: %d · selbst wieder geöffnet: %d%s · gleich vom Spieler geschlossen: %d%s",
        MS.stats.gameClose or 0, MS.stats.healed or 0, MS.stats.healedWhy and (" (" .. MS.stats.healedWhy .. ")") or "",
        MS.stats.closedSoon or 0, MS.hideBy and (" · von außen verborgen: " .. MS.hideBy) or "")
    out[#out + 1] = string.format("Chatzeile ans Fenster übergeben: %d · ging nicht: %d%s · Chatzeile durch WeintCodex verunreinigt: %s",
        MS.stats.taken or 0, MS.stats.takeFailed or 0, MS.TakeBlocked() and " · abgeschaltet" or "",
        MS.EditTainted() == nil and "nicht messbar" or (MS.EditTainted() and "ja" or "nein"))
    for _, l in ipairs(MS.ShowStateLines()) do out[#out + 1] = l end
    out[#out + 1] = "Gespräche dieser Sitzung: " .. #order .. (MS.locked > 0 and (" · " .. MS.locked .. " während einer Sperre nur im Chat") or "")
    -- Nur im Fenster: welcher Chatfilter des Spiels da ist (6.19.1.0).
    local api = MS.filterApi
    out[#out + 1] = "Nur im Fenster: " .. (Get("hide") and "an" or "aus") .. " · Chatfilter: "
        .. (api and api or (api == false and "fehlt – Flüstern bleibt im Chat" or "noch nicht angemeldet"))
        .. (api and (MS.filterOn and " · angemeldet" or (MS.secretOutside and " · aus (Geheimes außerhalb des Kampfes)"
            or (MS.fighting and " · im Kampf aus" or " · nicht angemeldet"))) or "")
        .. (MS.InInstance() and " · in einer Instanz aus" or "") .. (MS.ChatLockdown() and " · Chatsperre" or "")
        .. (not Get("direct") and Get("hide") and " · aus, weil direkt senden aus ist" or "")
    out[#out + 1] = "Taste R auf dem Fenster: " .. (MS.replyKeys and ("ja (" .. MS.replyKeys .. ")") or "nein – R antwortet im Chat")
        .. " · Chatzeile nicht geöffnet: " .. (MS.stats.chatLineKept or 0)
        .. " · Menüeintrag „" .. MS.MENU_LABEL .. "“: " .. (MS.menu.hooked > 0 and (MS.menu.hooked .. " Menüs") or "nicht möglich")
        .. ", gezeigt " .. MS.menu.built .. "×, genutzt " .. MS.menu.used .. "×"
        .. " · im Kampf/Sperre behalten: " .. ((MS.stats.combatBlocked or 0) + (MS.stats.lockdownKept or 0))
    return out
end

--------------------------------------------------
-- Seite im Komfort
--------------------------------------------------

local function BuildPage(B)
    local off = function() return not K.Get(KEY, "msgOn") end
    B:Section("Flüstern", "Wird dir etwas zugeflüstert, geht ein Fenster auf wie bei einem Messenger. Auf Wunsch bleibt der Verlauf 7 Tage.")
    B:Row({ type = "toggle", label = "Flüstern im eigenen Fenster", key = "msgOn",
            description = "Auch Battle.net-Flüstern. Das Symbol oder /wcui flüstern öffnet es jederzeit." },
          { type = "toggle", label = "Nur im Fenster, nicht im Chat", key = "msgHideChat", disabled = off,
            description = "Nur mit „Direkt aus dem Fenster senden“. Im Kampf, in Instanzen und bei einer Sperre des Spiels steht Geflüstertes auch im Chat. Solange es nur im Fenster steht, öffnet die Taste „Antworten“ (R) das Fenster beim Letzten, der dir geflüstert hat; sonst antwortet R im Chat wie im Spiel." })
    B:Row({ type = "toggle", label = "Verlauf 7 Tage behalten", key = "msgKeep", disabled = off,
            description = "Wer dir geschrieben hat und was – für alle Charaktere des Kontos, mit dem Namen des Empfängers. Liegt in der Datei von WeintCodex im Konto-Ordner. Aus: alles Gespeicherte wird beim Ausloggen gelöscht." })
    B:Row({ type = "toggle", label = "Im Kampf offen lassen", key = "msgCombat", disabled = off,
            description = "Sonst klappt es im Kampf ein und geht danach wieder auf." },
          { type = "toggle", label = "Bei eigenem Flüstern aufgehen", key = "msgOutgoing", disabled = off,
            description = "„/w Name“ in der Chatzeile oder ein Klick auf einen Namen öffnet das Gespräch. Mit „direkt senden“ schreibst du gleich im Fenster weiter. Im Kampf bleibt die Chatzeile offen: ins Feld klicken oder Rechtsklick, „Im Messenger flüstern“." })
    B:Row({ type = "toggle", label = "Symbol zeigen", key = "msgIcon", disabled = off,
            description = "Klick öffnet das Fenster, die Zahl zeigt Ungelesenes. Ziehen verschiebt." },
          { type = "toggle", label = "Uhrzeit", key = "msgStamps", disabled = off })
    B:Row({ type = "toggle", label = "Direkt aus dem Fenster senden", key = "msgDirect", disabled = off,
            description = "Schreiben und Enter direkt im Fenster. Sperrt das Spiel es, schaltet sich das von selbst ab – Geflüstertes steht dann wieder im Chat, und du antwortest dort mit R. WeintCodex öffnet die Chatzeile des Spiels nie selbst." },
          { type = "toggle", label = "Nach dem Senden weiterschreiben", key = "msgStayTyping",
            disabled = function() return off() or not K.Get(KEY, "msgDirect") end,
            description = "Aus: Enter sendet und gibt die Tastatur frei, du kannst sofort laufen. An: das Feld bleibt aktiv für die nächste Nachricht." })
    B:Row({ type = "toggle", label = "Enter führt zurück ins Gespräch", key = "msgEnterBack",
            disabled = function() return off() or not K.Get(KEY, "msgDirect") end,
            description = "An: hast du eben aus dem Fenster geflüstert, öffnet das nächste Enter wieder dieses Gespräch (bis 10 Minuten, nicht im Kampf). Aus: Enter öffnet die Chatzeile wie gewohnt – für Gruppe, Gilde und Sagen." })
    B:Section("Schrift", "Gilt für Verlauf und Eingabe im Fenster.")
    B:Row({ type = "dropdown", label = "Schriftart", key = "msgFont", items = MS.FONTS, disabled = off },
          { type = "slider", label = "Größe", key = "msgSize", min = 9, max = 20, step = 1, disabled = off,
            format = function(v) return string.format("%d px", v) end })
    B:Row({ type = "color", label = "Text anderer", key = "msgColorIn", disabled = off },
          { type = "color", label = "Eigener Text", key = "msgColorOut", disabled = off })
    B:Row({ type = "color", label = "„Du“", key = "msgColorMe", disabled = off,
            description = "Die Namen der anderen stehen in ihrer Klassenfarbe." })
    B:Note("Fenster und Symbol lassen sich mit der Maus ziehen. Esc schließt das Fenster. Mausrad über der Liste blättert durch ältere Gespräche. × nimmt ein Gespräch aus der Liste; unter „Verlauf“ löscht es das Gespräch ganz.")
end
MS.BuildPage = BuildPage

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(MS.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
    mod.pages[#mod.pages + 1] = { key = "fluestern", label = "Flüstern", build = BuildPage }
end

K.Listen(function(kind, key)
    if (kind == "active" or kind == "setting") and key == KEY then Apply() end
end)

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/messenger.lua", function() return { conv = conv, order = order, vis = vis, rows = rows, BN_EVENT = BN_EVENT, lastEdit = lastEdit } end)
