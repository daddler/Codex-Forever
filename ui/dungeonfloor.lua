--------------------------------------------------
-- WeintCodex :: Dungeonkarte - auf welcher Ebene bist du? (1.1.30.0)
--------------------------------------------------
-- Spieler in Stratholme, Karte offen: "Aber ich bin gerade im
-- Dienstboteneingang." Die Karte begann immer mit Ebene 1. Eine eigene Lage gibt
-- der Client in Instanzen meist nicht heraus - die Unterzone an der Minikarte
-- schon. Drei Hinweise, der juengste gilt:
--   1. die Unterzone jetzt (data/dungeonfloors.lua, Namen des Clients),
--   2. die letzte erkannte Unterzone dieses Besuchs,
--   3. die Ebene des zuletzt gefallenen Bosses (ui/dungeonrun.lua).
-- Ohne Hinweis: nil - unbekannt, nichts geraten, die Karte bleibt wie vorher.
--
-- Von Hand gewaehlte Ebenen gehen vor, bis die Karte zugeht oder du die Ebene
-- wechselst. Nichts wird gesendet, nichts gespeichert.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIDungeonFloor = {}

local DF = WeintCodex.UIDungeonFloor
local DM = WeintCodex.UIDungeonMap
local K = WeintCodex.UIKit

DF.inst = false         -- Instanz, zu der DF.seen gehoert
DF.seen = false         -- zuletzt an der Unterzone erkannte Ebene
DF.seenAt = 0           -- wann (time(), wie die Siege des Laufs)
DF.taken = false        -- Ebene, die die offene Karte von hier uebernommen hat
DF.asked = false        -- Instanz, deren Ebene der Codex ausdruecklich verlangt hat

local function Time() return _G.time and _G.time() or 0 end

-- Wie .github/scripts/import_dungeonfloors.py: ohne Artikel, ASCII klein
-- (string.lower fasst Umlaute nicht an - beide Seiten gleich).
local ARTICLES = { "der ", "die ", "das ", "the " }
function DF.Key(text)
    if type(text) ~= "string" then return nil end
    local s = text:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%u", string.lower)
    for _, a in ipairs(ARTICLES) do
        if s:sub(1, #a) == a then return s:sub(#a + 1) end
    end
    return s ~= "" and s or nil
end

local index = {}
function DF.OfText(inst, text)
    local data = WeintCodex.DungeonFloors and WeintCodex.DungeonFloors[inst]
    local key = data and DF.Key(text)
    if not key then return nil end
    if not index[inst] then
        local ix = {}
        for floor, names in pairs(data) do
            for _, n in ipairs(names) do ix[n] = floor end
        end
        index[inst] = ix
    end
    return index[inst][key]
end

function DF.Label(inst, floor)
    local data = WeintCodex.DungeonFloors and WeintCodex.DungeonFloors[inst]
    local f = data and data[floor]
    return f and f.de or nil
end

-- In welcher Instanz bist du wirklich (nicht: welche Karte ist offen)?
local function Inside()
    local m, id = DM.Current()
    return m and id or nil
end

-- Die Unterzone jetzt lesen. Nur gelesen, nie im Bild-Takt.
function DF.Look()
    local inst = Inside()
    if inst ~= DF.inst then DF.inst, DF.seen, DF.seenAt = inst or false, false, 0 end
    if not inst then return nil end
    for _, fn in ipairs({ "GetSubZoneText", "GetMinimapZoneText" }) do
        local ok, text = pcall(_G[fn] or function() return nil end)
        local floor = ok and DF.OfText(inst, K.Plain(text)) or nil
        if floor then
            DF.seen, DF.seenAt = floor, Time()
            return floor
        end
    end
    -- Unbekannte Unterzone in einer Instanz, deren Ebenen nicht alle Namen
    -- haben: du kannst auf einer der namenlosen sein - die alte gilt nicht mehr.
    if DF.seen and not DF.AllNamed(inst) then DF.seen, DF.seenAt = false, 0 end
    return nil
end
function DF.AllNamed(inst)
    local data = WeintCodex.DungeonFloors and WeintCodex.DungeonFloors[inst]
    local m = WeintCodex.DungeonMapData and WeintCodex.DungeonMapData.MAPS[inst]
    for i = 1, m and #m.floors or 0 do if not (data and data[i]) then return false end end
    return true
end

local function KillFloor(inst)
    local DR = WeintCodex.UIDungeonRun
    local run = DR and DR.Current(inst)
    if not run then return nil end
    local key, at = nil, -1
    for k, t in pairs(run.killed) do
        if type(t) == "number" and t > at then key, at = k, t end
    end
    if not key then return nil end
    for _, e in ipairs(DM.BossList(inst)) do
        if e.boss and e.dungeon .. "/" .. e.boss == key then return DM.SideOf(e), at end
    end
    return nil
end

-- Ebene, auf der du bist, oder nil (unbekannt oder nicht in dieser Instanz).
function DF.Floor(inst)
    if type(inst) ~= "number" or Inside() ~= inst then return nil end
    local now = DF.Look()
    if now then return now end
    local kill, at = KillFloor(inst)
    if DF.seen and not (kill and at > DF.seenAt) then return DF.seen end
    return kill or nil
end

-- Beim Zeichnen der Karte: welche Ebene von selbst zeigen? nil = keine Aenderung.
function DF.Take(inst, plan)
    local asked = DF.asked == inst
    DF.asked = false
    local mine = DF.Floor(inst)
    if not mine then return nil end
    if asked or DF.taken == mine then DF.taken = mine return nil end
    DF.taken = mine
    if plan then return nil end      -- wer den Lageplan will, behaelt ihn
    return mine
end

-- Karte zu: beim naechsten Oeffnen wieder dort, wo du stehst.
function DF.Closed() DF.taken = false end

-- Unterzone gewechselt: die offene Karte geht mit, wenn sie noch auf der Ebene
-- steht, die sie selbst gewaehlt hat.
function DF.Moved()
    local before = DF.taken
    local floor = DF.Look()
    local v = DM.view
    if not floor or not v or not v:IsShown() or v.inst ~= DF.inst or floor == before then return false end
    DF.taken = floor
    if before and v.floor ~= before then
        if DM.FillHead then DM.FillHead() end      -- nur der Punkt "Hier bist du"
        return false
    end
    if v.floor == 0 or v.floor == floor then
        if DM.PlacePins then DM.PlacePins() end
        return false
    end
    return DM.ShowFloor(floor)
end

local ev = CreateFrame("Frame")
DF.events = ev
for _, e in ipairs({ "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", WeintCodex.Measured("Dungeonkarten", function() DF.Moved() end))
