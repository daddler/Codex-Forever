--------------------------------------------------
-- WeintCodex :: Oberflaeche - Questliste
--------------------------------------------------
-- Die Zielverfolgung des Spiels (Quests, Erfolge, Berufe) bekommt eine
-- eigene, abgesetzte Flaeche: dunkler Grund, feiner Rand, ohne das
-- goldene Banner "Alle Ziele". So steht die Questliste in EllesmereUI
-- vom Rest des Bildschirms getrennt.
--
-- DIE LISTE SELBST BLEIBT DIE DES SPIELS. Ihre Zeilen, Klicks und
-- Questgegenstaende laufen ueber Blizzards Code - der ist empfindlich
-- gegen Taint (Questgegenstaende im Kampf). Diese Datei legt nur einen
-- EIGENEN Rahmen dahinter und macht Hintergrundtexturen durchsichtig;
-- an die Liste selbst fasst sie nichts an.
--
-- Die Flaeche waechst mit dem Inhalt: die Hoehe des Rahmens stellt der
-- Bearbeitungsmodus ein, gefuellt ist oft nur ein Teil davon. Gemessen
-- wird nach jedem Aktualisieren der Liste die Unterkante der untersten
-- sichtbaren Zeile.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIQuestTracker = {}

local QT = WeintCodex.UIQuestTracker
local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors
local KEY = "questtracker"

local defaults = {
    -- Im Dungeon nur die Quests dieses Dungeons verfolgen (Beta-Test
    -- 6.3.2.8: "nur noch die fuer den Dungeon, nicht alle").
    dungeonOnly = true,
    -- 1.0.8.14 (Wunsch: "Die Liste soll sich immer mit den Quests fuellen,
    -- die ich im Land habe, wo ich bin; wechsle ich das Land, aktualisiert
    -- sie sich automatisch. Optional einschaltbar."):
    zoneOnly    = false,
    bgAlpha     = 75,
    border      = true,
    hideBanner  = true,
    padding     = 8,
}

local function Opt(k) return K.Get(KEY, k) end

local panel, border

local function Tracker()
    local t = _G.ObjectiveTrackerFrame
    if type(t) == "table" and t.GetTop and not (t.IsForbidden and t:IsForbidden()) then return t end
    return nil
end

-- Hintergrundtexturen des Spiels durchsichtig machen: das Banner oben
-- und die Kopfzeilen der einzelnen Abschnitte (Quests, Erfolge ...).
-- ALLE Texturen der Kopfzeile, nicht eine mit Namen: in 6.0.0.5 hiess
-- das Banner auf Forever anders als erwartet und blieb stehen. Knoepfe
-- (Einklappen) sind Rahmen, keine Texturen, und bleiben; Text ebenso.
local function FadeTextures(frame)
    if type(frame) ~= "table" or not frame.GetRegions then return end
    for _, r in ipairs({ frame:GetRegions() }) do
        if type(r) == "table" and r.GetObjectType and r:GetObjectType() == "Texture" and r.SetAlpha then
            r:SetAlpha(0)
        end
    end
end

local function HideArt(t)
    if not Opt("hideBanner") then return end
    FadeTextures(t.Header)
    FadeTextures(t)
    for _, child in ipairs({ t:GetChildren() }) do
        if type(child) == "table" then FadeTextures(child.Header) end
    end
    -- Kopfzeilen in der Schrift von WeintCodex, hell statt gold.
    local function title(h)
        local fs = type(h) == "table" and (h.Text or h.Title)
        if type(fs) == "table" and fs.SetTextColor then
            K.SetFont(fs, 13)
            fs:SetTextColor(unpack(C.textBright))
        end
    end
    title(t.Header)
    for _, child in ipairs({ t:GetChildren() }) do
        if type(child) == "table" then title(child.Header) end
    end
    -- Der Hintergrund des ganzen Rahmens (Bearbeitungsmodus-Rahmen).
    local ns = t.NineSlice
    if type(ns) == "table" and ns.SetAlpha then ns:SetAlpha(0) end
end

-- Die Unterkante des untersten sichtbaren Teils (Bildschirmkoordinaten).
local function ContentBottom(t)
    local bottom
    for _, child in ipairs({ t:GetChildren() }) do
        if type(child) == "table" and child ~= panel and child.IsVisible and child:IsVisible() then
            local b = child.GetBottom and child:GetBottom()
            if type(b) == "number" and (not bottom or b < bottom) then bottom = b end
        end
    end
    return bottom
end

function QT.Apply()
    local t = Tracker()
    if not t or not panel then return end
    -- 6.122.2.0: folgt dem Aussehen (Holz, Transparent).
    local b = C.border
    K.LookFill(panel.bg, (Opt("bgAlpha") or 75) / 100, border, { b[1], b[2], b[3], 1 })
    border:SetShown(Opt("border"))
    HideArt(t)

    local pad = Opt("padding") or 8
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", t, "TOPLEFT", -pad, pad)
    panel:SetPoint("TOPRIGHT", t, "TOPRIGHT", pad, pad)
    local top, bottom = t:GetTop(), ContentBottom(t)
    if type(top) == "number" and type(bottom) == "number" and top > bottom then
        panel:SetHeight(top - bottom + 2 * pad)
        -- 0 % heisst: gar keine Flaeche, auch kein Rand und kein Schatten
        -- (Beta-Test: "komplett transparent").
        panel:SetShown(t:IsVisible() and (Opt("bgAlpha") or 75) > 0)
    else
        -- Nichts zu verfolgen (oder die Groesse unbekannt): keine leere
        -- Flaeche.
        panel:Hide()
    end
end

local Setup
local StartDungeonFilter   -- unten, "Im Dungeon: nur seine Quests"

local function Enable()
    StartDungeonFilter()
    if Tracker() then return Setup() end
    -- Die Zielverfolgung laedt das Spiel womoeglich erst spaeter nach.
    local wait = CreateFrame("Frame")
    wait:RegisterEvent("ADDON_LOADED")
    wait:SetScript("OnEvent", WeintCodex.Measured("questtracker", function(self, _, name)
        if name == "Blizzard_ObjectiveTracker" and Tracker() and not panel then
            self:UnregisterAllEvents()
            Setup()
        end
    end))
end

function Setup()
    local t = Tracker()
    if not t or panel then return end
    panel = CreateFrame("Frame", "WeintCodexQuestPanel", UIParent)
    panel:SetFrameStrata("BACKGROUND")
    panel.bg = panel:CreateTexture(nil, "BACKGROUND")
    panel.bg:SetAllPoints(panel)
    border = K.Border(panel, 1, 0, 0, 0, 1, "BORDER")
    K.Glow(panel, { spread = 7, shadow = true })
    panel:Hide()

    if _G.hooksecurefunc then
        for _, m in ipairs({ "Update", "UpdateHeight", "Layout" }) do
            if type(t[m]) == "function" then _G.hooksecurefunc(t, m, function() QT.Apply() end) end
        end
    end
    if t.HookScript then
        t:HookScript("OnShow", function() QT.Apply() end)
        t:HookScript("OnHide", function() if panel then panel:Hide() end end)
    end
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "QUEST_LOG_UPDATE", "QUEST_WATCH_LIST_CHANGED" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    -- Einen Takt spaeter: das Spiel ordnet seine Liste auf dasselbe
    -- Ereignis hin erst an.
    ev:SetScript("OnEvent", K.Measured("Questliste", function()
        if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0, QT.Apply) else QT.Apply() end
    end))
    QT.Apply()
end

function QT.Panel() return panel end

--------------------------------------------------
-- Im Dungeon: nur seine Quests
--------------------------------------------------
-- Die Liste gehoert dem Spiel; gefiltert wird ueber das, was das Spiel
-- dafuer anbietet: welche Quests VERFOLGT werden. Beim Betreten einer
-- Instanz nimmt WeintCodex alle anderen aus der Verfolgung und nimmt die
-- des Dungeons auf; beim Verlassen stellt es genau das wieder her, was es
-- geaendert hat - nichts sonst.
--
-- Welche Quest zum Dungeon gehoert, sagt der Client auf zwei Wegen:
--   * das Questlog gruppiert nach Gebiet - Dungeonquests stehen unter
--     einer Kopfzeile mit dem Namen des Dungeons (GetInstanceInfo);
--   * die Quests, die das Spiel auf die Karte des Dungeons zeichnet
--     (GetQuestsOnMap) - nur, wenn es dort eine Karte hat.
-- Dazu die Quests des Kompendiums zu dieser Instanz.
--
-- NIE info.isOnMap (bis 1.1.30.3): das Feld meint die Karte, auf die das
-- Questsystem des Spiels zuletzt gestellt war (SetMapForQuestPOIs) - bei
-- offener Weltkarte die ANGESEHENE, nicht die eigene. Siehe QT.ZoneQuests.
--
-- Gemerkt wird in WeintCodex_SavedData.ui.questWatch. Solange der
-- Beta-Client nichts speichert, geht das Gemerkte bei einem Neuladen IM
-- Dungeon verloren - die herausgenommenen Quests muessen dann von Hand
-- wieder verfolgt werden.

local function QL() return _G.C_QuestLog end

-- 1.0.3.6 (Spieler: "beim Druiden ist die Questliste weg, bei den anderen
-- nicht"): das Gemerkte lag fuer das ganze Konto in ui.questWatch. Wer im
-- Dungeon ausloggte, bekam die herausgenommenen Quests nie zurueck - der
-- naechste Charakter draussen "stellte" sie bei sich wieder her (fremde
-- questIDs) und loeschte das Gemerkte. Jetzt je Charakter; das alte
-- gemeinsame Gemerkte gehoert keinem sicher und wird verworfen.
local function Memory()
    local ui = K.Root()
    local who = K.CharKey()
    if not (ui and who) then return nil end
    ui.questWatch = nil
    ui.questWatchChars = ui.questWatchChars or {}
    local m = ui.questWatchChars[who]
    if not m then
        m = { removed = {}, added = {}, active = false }
        ui.questWatchChars[who] = m
    end
    return m
end
QT.Memory = Memory

-- Instanz, in der man steht: Name, oder nil draussen.
local function InstanceName()
    if not _G.IsInInstance then return nil end
    local inside, kind = _G.IsInInstance()
    kind = K.Plain(kind)
    if not (kind == "party" or kind == "raid" or kind == "scenario") then return nil end
    if not K.Bool(inside, true) then return nil end
    local name = _G.GetInstanceInfo and K.Plain((_G.GetInstanceInfo()))
    return type(name) == "string" and name or nil
end
QT.InstanceName = InstanceName

-- Karten, auf denen der Spieler steht: die beste und ihre Eltern bis zum
-- Gebiet (Hoehle, Startgebiet -> Gebiet). { [mapID] = true }, dazu die Namen.
-- Nie ein Kontinent.
QT.MAP_ZONE, QT.MAP_DUNGEON = 3, 4        -- Enum.UIMapType
local function MapInfo(id)
    local cm = _G.C_Map
    if not (cm and cm.GetMapInfo) then return nil end
    local ok, info = pcall(cm.GetMapInfo, id)
    if not ok or type(info) ~= "table" then return nil end
    return K.Plain(info.mapType), K.Plain(info.parentMapID), K.Plain(info.name)
end
function QT.PlayerMaps()
    local maps, names = {}, {}
    local id = K.BestMap()
    for _ = 1, 4 do
        if type(id) ~= "number" or id <= 0 or maps[id] then break end
        local kind, parent, name = MapInfo(id)
        if type(kind) == "number" and kind < QT.MAP_ZONE then break end
        maps[id] = true
        if type(name) == "string" and name ~= "" then names[name] = true end
        if type(kind) ~= "number" or kind == QT.MAP_ZONE then break end
        id = parent
    end
    return maps, names
end

-- Was das Spiel auf diese Karten zeichnet: { [questID] = true }.
local function DrawnOn(maps)
    local ql, out = QL(), {}
    if not (ql and ql.GetQuestsOnMap) then return out end
    for map in pairs(maps) do
        local ok, list = pcall(ql.GetQuestsOnMap, map)
        for _, q in ipairs(ok and type(list) == "table" and list or {}) do
            local id = type(q) == "table" and K.Plain(q.questID)
            if type(id) == "number" then out[id] = true end
        end
    end
    return out
end

-- Ruft fn(questID, Ueberschrift) je Quest im Log. false: der Client sagt nichts
-- (oder das Log ist noch leer - dann nichts herausnehmen).
local function EachQuest(fn)
    local ql = QL()
    if not (ql and ql.GetNumQuestLogEntries and ql.GetInfo) then return false end
    local n = K.Plain(ql.GetNumQuestLogEntries())
    if type(n) ~= "number" or n < 1 then return false end
    local header
    for i = 1, n do
        local ok, info = pcall(ql.GetInfo, i)
        if ok and type(info) == "table" then
            if K.Bool(info.isHeader, false) then
                header = K.Plain(info.title)
            elseif not K.Bool(info.isHidden, false) then
                local id = K.Plain(info.questID)
                if type(id) == "number" and id > 0 then fn(id, header) end
            end
        end
    end
    return true
end

-- Quests des Kompendiums zu der Instanz, in der man steht.
local function JournalQuests()
    local BID, J = WeintCodex.BossID, WeintCodex.DungeonJournal
    local out = {}
    local here = BID and BID.Here and BID.Here()
    for d in pairs(type(here) == "table" and here or {}) do
        for _, q in ipairs(J and J.Quests and J.Quests(d) or {}) do if q.id then out[q.id] = true end end
    end
    return out
end

-- Die Quests des Dungeons (questID -> Grund) - oder nil, wenn der Client
-- keine Auskunft gibt.
function QT.DungeonQuests(instance)
    local set, book = {}, JournalQuests()
    local map = K.BestMap()
    local drawn = DrawnOn(map and MapInfo(map) == QT.MAP_DUNGEON and { [map] = true } or {})
    if not EachQuest(function(id, header)
        set[id] = header == instance and "Überschrift" or drawn[id] and "Karte" or book[id] and "Kompendium" or nil
    end) then return nil end
    return set
end

local function Watched()
    local ql = QL()
    local out = {}
    if not (ql and ql.GetNumQuestWatches and ql.GetQuestIDForQuestWatchIndex) then return out end
    local n = K.Plain(ql.GetNumQuestWatches()) or 0
    for i = 1, n do
        local id = K.Plain(ql.GetQuestIDForQuestWatchIndex(i))
        if id then out[#out + 1] = id end
    end
    return out
end

function QT.EnterDungeon(instance)
    local mem, ql = Memory(), QL()
    if not mem or mem.active or not (ql and ql.AddQuestWatch and ql.RemoveQuestWatch) then return end
    local wanted = QT.DungeonQuests(instance)
    if not wanted then return end
    mem.active, mem.removed, mem.added = instance, {}, {}
    local watched = {}
    for _, id in ipairs(Watched()) do
        watched[id] = true
        if not wanted[id] then
            K.QuietMap(ql.RemoveQuestWatch, id)
            mem.removed[#mem.removed + 1] = id
        end
    end
    for id in pairs(wanted) do
        if not watched[id] then
            K.QuietMap(ql.AddQuestWatch, id)
            mem.added[#mem.added + 1] = id
        end
    end
end

function QT.LeaveDungeon()
    local mem, ql = Memory(), QL()
    if not mem or not mem.active or not ql then return end
    for _, id in ipairs(mem.added or {}) do K.QuietMap(ql.RemoveQuestWatch, id) end
    for _, id in ipairs(mem.removed or {}) do K.QuietMap(ql.AddQuestWatch, id) end
    mem.active, mem.removed, mem.added = false, {}, {}
end

-- Einmal je Charakter (1.0.3.6): wer draussen ohne eine einzige verfolgte
-- Quest steht, aber Quests im Log hat, war sehr wahrscheinlich vom Fehler
-- oben betroffen - alle Quests wieder verfolgen (soweit das Spiel laesst).
function QT.RepairWatches()
    local mem, ql = Memory(), QL()
    if not mem or mem.repaired or mem.active or InstanceName() then return end
    if not (ql and ql.AddQuestWatch and ql.GetNumQuestLogEntries and ql.GetInfo) then return end
    mem.repaired = true
    if #Watched() > 0 then return end
    local n = K.Plain(ql.GetNumQuestLogEntries())
    if type(n) ~= "number" then return end
    local added = 0
    for i = 1, n do
        local ok, info = pcall(ql.GetInfo, i)
        if ok and type(info) == "table" and not info.isHeader and not info.isHidden and info.questID then
            local id = K.Plain(info.questID)
            if id and K.QuietMap(ql.AddQuestWatch, id) then added = added + 1 end
        end
    end
    return added
end

--------------------------------------------------
-- Quests des Gebiets (1.0.8.14)
--------------------------------------------------
-- Mit "Nur Quests des Gebiets" verfolgt die Liste genau die Quests, die zum
-- Gebiet gehoeren, in dem man steht (QT.ZoneQuests, 1.1.31.1). Zaehlt eins:
--   Überschrift  im Questlog = Gebiet (so ordnet das Spiel sein Log);
--   Karte        das Spiel zeichnet die Quest auf die Karte, auf der man
--                STEHT (GetQuestsOnMap);
--   Fortschritt  hier ging es in dieser Sitzung voran (QUEST_WATCH_UPDATE);
--   Ort          Abgabe (fertig) oder Ziele (offen) liegen laut Bestand der
--                Questhilfe hier. Ziele auf mehr als QT.MAX_MAPS Karten
--                zaehlen nicht - Wolfsfleisch gibt es ueberall.
-- Bis 1.1.31.0 stand statt "Karte" info.isOnMap - das meint die zuletzt
-- ANGESEHENE Karte (Meldung: "Quests des Gebiets funktioniert nicht richtig"):
-- wer auf der Weltkarte ein anderes Gebiet offen hatte, bekam dessen Quests,
-- und die eigenen fehlten.
-- Beim Wechsel des Gebiets, beim Annehmen und
-- Abgeben neu. Was vorher verfolgt war, merkt sich WeintCodex EINMAL beim
-- Einschalten (je Charakter) und stellt es beim Ausschalten wieder her.
-- Verfolgt wird nur ausserhalb des Kampfes; im Dungeon hat "Nur Quests des
-- Dungeons" Vorrang.
function QT.ZoneName()
    local z = _G.GetRealZoneText and K.Plain(_G.GetRealZoneText())
    if type(z) ~= "string" or z == "" then z = _G.GetZoneText and K.Plain(_G.GetZoneText()) end
    return type(z) == "string" and z ~= "" and z or nil
end

QT.MAX_MAPS = 3
QT.progress = {}         -- [questID] = Gebiet, in dem es zuletzt voranging

-- Liegt die Quest laut Bestand auf einer dieser Karten?
local placeMaps, placeN, placeHit, placeWant = {}, 0, false, nil
local function OnePlace(map)
    if placeMaps[map] then return end
    placeMaps[map], placeN = true, placeN + 1
    if placeWant[map] then placeHit = true end
end
local function PlacedOn(id, maps)
    local QH, ql = WeintCodex.UIQuestHelper, QL()
    if not (QH and QH.QuestPlaces) then return false end
    wipe(placeMaps)
    placeN, placeHit, placeWant = 0, false, maps
    local done = ql.IsComplete and K.Bool(ql.IsComplete(id), false) or false
    if not pcall(QH.QuestPlaces, id, done, OnePlace) then return false end
    return placeHit and placeN <= QT.MAX_MAPS
end

-- questID -> Grund je Quest des Gebiets, oder nil (Client sagt nichts).
function QT.ZoneQuests(zone)
    if not zone then return nil end
    local maps, names = QT.PlayerMaps()
    local drawn, set = DrawnOn(maps), {}
    if not EachQuest(function(id, header)
        set[id] = (header == zone or header and names[header]) and "Überschrift" or drawn[id] and "Karte"
            or QT.progress[id] == zone and "Fortschritt" or PlacedOn(id, maps) and "Ort" or nil
    end) then return nil end
    return set
end

function QT.ApplyZone()
    local mem, ql = Memory(), QL()
    if not (mem and ql and ql.AddQuestWatch and ql.RemoveQuestWatch) then return end
    if not Opt("zoneOnly") then
        -- Ausgeschaltet: was vorher verfolgt war, zurueck.
        if mem.zoneBefore then
            local keep = {}
            for _, id in ipairs(mem.zoneBefore) do keep[id] = true end
            for _, id in ipairs(Watched()) do
                if not keep[id] then K.QuietMap(ql.RemoveQuestWatch, id) end
            end
            for _, id in ipairs(mem.zoneBefore) do K.QuietMap(ql.AddQuestWatch, id) end
            mem.zoneBefore, mem.zone = nil, nil
        end
        return
    end
    if mem.active then return end                  -- Dungeonfilter hat Vorrang
    local zone = QT.ZoneName()
    local wanted = QT.ZoneQuests(zone)
    if not wanted then return end
    local watched = Watched()
    if not mem.zoneBefore then mem.zoneBefore = watched end
    local have = {}
    for _, id in ipairs(watched) do
        have[id] = true
        if not wanted[id] then K.QuietMap(ql.RemoveQuestWatch, id) end
    end
    local ids = {}
    for id in pairs(wanted) do if not have[id] then ids[#ids + 1] = id end end
    table.sort(ids)
    for _, id in ipairs(ids) do K.QuietMap(ql.AddQuestWatch, id) end
    mem.zone, QT.lastMap = zone, K.BestMap()
    QT.zoneCount = 0
    for _ in pairs(wanted) do QT.zoneCount = QT.zoneCount + 1 end
end

function QT.CheckDungeon()
    local instance = InstanceName()
    local mem = Memory()
    if not instance and not Opt("zoneOnly") then QT.RepairWatches() end
    if instance and K.Get(KEY, "dungeonOnly") then
        -- In einen anderen Dungeon gewechselt: erst zurueck, dann neu.
        if mem and mem.active and mem.active ~= instance then QT.LeaveDungeon() end
        QT.EnterDungeon(instance)
    else
        if mem and mem.active then QT.LeaveDungeon() end
        QT.ApplyZone()
    end
end

local dungeonEvents = CreateFrame("Frame")
QT.SETTLE = 6        -- zweiter Blick nach einem Gebietswechsel (Karte laedt nach)
local due, again = false, false
local function RunFilter()
    due = false
    K.AfterCombat(QT.CheckDungeon)
    -- Waehrend des Wartens kam noch etwas: nicht verlieren.
    if again then again = false QT.Soon(0.5) end
end
function QT.Soon(delay)
    if due then again = true return end
    due = true
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(delay, RunFilter) else RunFilter() end
end
function QT.ResetWait() due, again = false, false end      -- fuer den Prueflauf
local function Settle() if Opt("zoneOnly") then QT.Soon(0.5) end end

function QT.OnEvent(event, id)
    if event == "QUEST_WATCH_UPDATE" then
        -- Das Spiel meldet Fortschritt und nimmt die Quest dabei selbst in die
        -- Liste. Ging es HIER voran, gehoert sie hierher.
        id = K.Plain(id)
        if type(id) == "number" then QT.progress[id] = QT.ZoneName() end
        return
    end
    if event:find("^QUEST_") then
        if Opt("zoneOnly") then QT.Soon(0.5) end
        return
    end
    if event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" then
        -- Unterzone: nur, wenn sich dabei Gebiet oder Karte aenderte.
        if not Opt("zoneOnly") then return end
        local mem = Memory()
        if mem and mem.zone == QT.ZoneName() and QT.lastMap == K.BestMap() then return end
        QT.Soon(0.5)
        return
    end
    -- Das Questlog steht beim Betreten erst einen Moment spaeter; und die
    -- Verfolgung aendert sich nicht im Kampf.
    QT.Soon(2)
    if Opt("zoneOnly") and _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(QT.SETTLE, Settle) end
end

function StartDungeonFilter()
    for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS",
                         -- 1.0.8.14: Quests des Gebiets - neue Quest, abgegeben, abgebrochen.
                         "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "QUEST_WATCH_UPDATE" }) do
        pcall(dungeonEvents.RegisterEvent, dungeonEvents, e)
    end
    dungeonEvents:SetScript("OnEvent", K.Measured("Questliste", function(_, event, id) QT.OnEvent(event, id) end))
end

-- 1.0.3.6: /wcui questliste - was mit der Liste des Spiels los ist
-- (Spieler: "beim Druiden weg, bei anderen da").
function QT.Report()
    local out = {}
    local function add(k, v) out[#out + 1] = k .. ": " .. tostring(v) end
    local function call(o, m, ...)
        if type(o) ~= "table" or type(o[m]) ~= "function" then return "?" end
        local ok, a, b, c, d, e = pcall(o[m], o, ...)
        if not ok then return "Fehler" end
        if m == "GetPoint" then
            local rel = type(b) == "table" and b.GetName and b:GetName() or tostring(b)
            return tostring(a) .. " " .. tostring(rel) .. " " .. tostring(c) .. " " .. tostring(K.Plain(d)) .. " " .. tostring(K.Plain(e))
        end
        return tostring(K.Plain(a))
    end
    add("Charakter", K.CharKey())
    add("Modul an", K.IsActive and K.IsActive(KEY))
    local t = _G.ObjectiveTrackerFrame
    add("Rahmen", type(t) == "table" and "da" or "fehlt")
    if type(t) == "table" then
        for _, m in ipairs({ "IsShown", "IsVisible", "GetAlpha", "GetEffectiveScale", "GetLeft", "GetTop",
                             "GetWidth", "GetHeight", "GetPoint", "IsForbidden" }) do
            add(m, call(t, m))
        end
        local p = t.GetParent and t:GetParent()
        add("Eltern", type(p) == "table" and ((p.GetName and p:GetName()) or "?") .. " sichtbar=" .. call(p, "IsVisible") or "keine")
        add("eingeklappt", tostring(t.isCollapsed) .. " / Kopf " .. tostring(type(t.Header) == "table" and t.Header.isCollapsed))
        local n = 0
        for _, c in ipairs({ t:GetChildren() }) do
            if type(c) == "table" and c ~= panel then
                n = n + 1
                if n <= 12 then
                    add("  Teil " .. ((c.GetName and c:GetName()) or "?"), "sichtbar=" .. call(c, "IsVisible") .. " h=" .. call(c, "GetHeight"))
                end
            end
        end
    end
    local ql = QL()
    add("Verfolgte Quests", ql and ql.GetNumQuestWatches and K.Plain(ql.GetNumQuestWatches()) or "?")
    add("Einträge im Log", ql and ql.GetNumQuestLogEntries and K.Plain(ql.GetNumQuestLogEntries()) or "?")
    add("Fläche", panel and (call(panel, "IsShown") .. " h=" .. call(panel, "GetHeight")) or "keine")
    local mem = Memory()
    add("Dungeonfilter", mem and tostring(mem.active) or "?")
    add("Nur Quests des Gebiets", Opt("zoneOnly") and ("an – " .. tostring(mem and mem.zone) .. ", " .. tostring(QT.zoneCount or 0) .. " Quests") or "aus")
    add("Instanz", tostring(InstanceName()))
    -- 1.1.31.1: je Quest, warum sie (nicht) zum Gebiet zaehlt.
    local zone = QT.ZoneName()
    local maps = QT.PlayerMaps()
    local list = {}
    for m in pairs(maps) do list[#list + 1] = tostring(m) end
    add("Gebiet", tostring(zone) .. " · Karte " .. (#list > 0 and table.concat(list, ", ") or "keine"))
    local why, on = QT.ZoneQuests(zone) or {}, {}
    for _, id in ipairs(Watched()) do on[id] = true end
    EachQuest(function(id, header)
        local title = ql.GetTitleForQuestID and K.Plain(ql.GetTitleForQuestID(id))
        out[#out + 1] = string.format("  %s (%d) · unter „%s“ · hier: %s · verfolgt: %s", tostring(title or "?"), id,
            tostring(header), why[id] or "nein", on[id] and "ja" or "nein")
    end)
    return out
end

local function px(v) return string.format("%d px", v) end

K.Register({
    key = KEY, group = "ui", order = 60,
    title = "Questliste",
    description = "Die Zielverfolgung des Spiels auf einer eigenen, abgesetzten Fläche – ohne das goldene Banner.",
    defaults = defaults,
    Enable = Enable,
    OnSetting = function(key)
        QT.Apply()
        if key == "dungeonOnly" or key == "zoneOnly" then K.AfterCombat(QT.CheckDungeon) end
    end,
    pages = {
        { key = "allgemein", label = "Allgemein", build = function(B)
            B:Section("Fläche")
            B:Row({ type = "slider", label = "Deckkraft", key = "bgAlpha", min = 0, max = 100, step = 5,
                    format = function(v) return string.format("%d %%", v) end },
                  { type = "slider", label = "Innenabstand", key = "padding", min = 0, max = 20, step = 1, format = px })
            B:Row({ type = "toggle", label = "Rand", key = "border" },
                  { type = "toggle", label = "Goldenes Banner ausblenden", key = "hideBanner", reload = true })
            B:Section("Unterwegs")
            B:Row({ type = "toggle", label = "Nur Quests des Gebiets", key = "zoneOnly", feature = true,
                    description = "Die Liste zeigt immer die Quests des Gebiets, in dem du gerade bist, und wechselt mit dem Gebiet von selbst. Neue Quests kommen dazu, abgegebene gehen. Ausschalten stellt deine vorherige Auswahl wieder her." },
                  { type = "empty" })
            B:Section("Im Dungeon")
            B:Row({ type = "toggle", label = "Nur Quests des Dungeons", key = "dungeonOnly", feature = true,
                    description = "Beim Betreten verfolgt die Liste nur die Quests dieses Dungeons; beim Verlassen kommt alles zurück." },
                  { type = "empty" })
            B:Note("Deckkraft 0 % blendet die Fläche ganz aus, samt Rand und Schatten. Die Liste selbst bleibt die des Spiels: Quests anklicken, verfolgen und Questgegenstände benutzen funktionieren wie gewohnt.")
            B:GameEditMode("Wo die Liste steht und wie hoch sie sein darf: Bearbeitungsmodus des Spiels → Zielverfolgung anklicken → „Höhe“. Was nicht passt, blendet das Spiel aus; mit dem Minus an einer Überschrift klappst du Abschnitte zu. Scrollen kann die Liste nicht – sie trägt die Knöpfe der Questgegenstände, und die darf ein Addon im Kampf nicht verschieben. Die Einrichtung (/wcui einrichten) stellt eine Höhe ein, die bis über den Tooltip unten rechts reicht.")
        end },
    },
})
