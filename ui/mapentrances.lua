--------------------------------------------------
-- WeintCodex :: Instanzeingaenge auf der Weltkarte
--------------------------------------------------
-- Seit 6.20.0.0 (Wunsch des Spielers: "wenn ich die Karte normal aufmache,
-- schon auch sehen, wo die Instanz ist, mit einem Instanzsymbol"). Die
-- Marke aus dem Codex ("Eingang auf der Karte", modules/questmap.lua)
-- bleibt, wie sie ist; dies ist das Zweite: jede Karte zeigt von selbst
-- ein Symbol an jedem bekannten Eingang. Eine Seite im Komfort ("Karte"),
-- gespeichert unter "comfort", wie jeder Komfort-Helfer von Haus aus AUS;
-- geht ohne Oberflaeche.
--
-- WOHER: J.ENTRANCES (data/dungeon_journal_fg.lua, erzeugt aus dem Abgleich
-- mit ForeverGuide, 6.14.0.0) - `community`, der Tooltip sagt das. Was
-- dort nicht steht, bekommt kein Symbol; geraten wird keins.
-- SCHLACHTZUEGE (1.1.4.0, Wunsch: "dasselbe Symbol wie fuer die Dungeons,
-- allerdings in gruen"): `entrances` je Schlachtzug in data/raids.lua,
-- Herkunft dort. Eigene Stellen (nie mit einem Dungeon zusammengefasst),
-- dasselbe Bild entsaettigt und gruen (C.green), Klick oeffnet die
-- Schlachtzugseite.
--
-- WIE (dieselbe Regel wie die Marke, 6.6.0.1): eigene Rahmen auf der
-- Flaeche der Weltkarte, nie AddDataProvider, nie etwas in Rahmen des
-- Spiels geschrieben - was ein Addon dort schreibt, lesen Blizzards
-- Questmarken spaeter, und im Kampf blockiert das Spiel dann. Ein
-- Taktgeber als Kind der Karte laeuft nur, solange sie offen ist; die
-- Liste der Symbole entsteht nur beim Wechsel der Karte, im Takt wird nur
-- gestellt (keine Tabelle, keine Closure je Bild).
--
-- AUF DER KONTINENTKARTE: ueber C_Map.GetMapRectOnMap (wo die Zone auf
-- dem Kontinent liegt) - nur, wenn der Client das Rechteck nennt.
--
-- ZEIGT DAS SPIEL SELBST EINGAENGE (C_EncounterJournal.
-- GetDungeonEntrancesForMap liefert etwas), bleiben unsere auf dieser
-- Karte weg - zwei Symbole an einer Stelle waeren eins zu viel.
--------------------------------------------------

local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

WeintCodex.UIMapEntrances = {}
local ME = WeintCodex.UIMapEntrances

ME.DEFAULTS = {
    mapEntrances  = false,   -- Symbole an den Eingaengen
    mapContinent  = true,    -- auch auf der Kontinentkarte
}

ME.ATLAS = "Dungeon"
ME.PIN = 24          -- Groesse des Symbols in Bildpunkten, bei jedem Zoom
ME.TICK = 0.05       -- so oft stellt der Taktgeber die Symbole (s)
ME.CONTINENT = 2     -- Enum.UIMapType.Continent

local SETTING = { continent = "mapContinent" }
local function Get(k) return K.Get(KEY, SETTING[k] or k) end
function ME.Active() return K.IsActive(KEY) and K.Get(KEY, "mapEntrances") and true or false end

local function QM() return WeintCodex.QuestMap end
local function J() return WeintCodex.DungeonJournal end
local function D() return WeintCodex.DungeonData end
local function R() return WeintCodex.RaidData end

--------------------------------------------------
-- Bestand: Eingaenge, je Stelle zusammengefasst
--------------------------------------------------
-- Blackrock-Tiefen und die Spitze teilen sich einen Eingang - ein Symbol,
-- im Tooltip alle drei.

local spots

function ME.Spots()
    if spots then return spots end
    spots = {}
    local j, d = J(), D()
    local list = j and j.ENTRANCES or {}
    local at = {}
    local ids = {}
    for id in pairs(list) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local dungeon = d and d.Get and d.Get(id)
        if dungeon then
            for _, e in ipairs(list[id]) do
                if type(e.map) == "number" and type(e.x) == "number" and type(e.y) == "number" then
                    local key = string.format("%d:%.3f:%.3f", e.map, e.x, e.y)
                    local s = at[key]
                    if not s then
                        s = { map = e.map, x = e.x, y = e.y, entries = {} }
                        at[key] = s
                        spots[#spots + 1] = s
                    end
                    s.entries[#s.entries + 1] = { dungeon = dungeon, label = e.label }
                end
            end
        end
    end
    -- Schlachtzuege: eigene Stellen ("r:"), in der Reihenfolge des Bestands.
    local r = R()
    for _, raid in ipairs(r and r.All and r.All() or {}) do
        for _, e in ipairs(raid.entrances or {}) do
            if type(e.map) == "number" and type(e.x) == "number" and type(e.y) == "number" then
                local key = string.format("r:%d:%.3f:%.3f", e.map, e.x, e.y)
                local s = at[key]
                if not s then
                    s = { map = e.map, x = e.x, y = e.y, raid = true, entries = {} }
                    at[key] = s
                    spots[#spots + 1] = s
                end
                s.entries[#s.entries + 1] = { raid = raid, label = e.label }
            end
        end
    end
    -- Im Tooltip nach Stufe, wie jede Dungeonliste im Codex.
    for _, s in ipairs(spots) do
        if not s.raid then table.sort(s.entries, function(a, b)
            local la, lb = a.dungeon.minLevel or 0, b.dungeon.minLevel or 0
            if la ~= lb then return la < lb end
            return a.dungeon.name < b.dungeon.name
        end) end
    end
    return spots
end

--------------------------------------------------
-- Welche Symbole auf welcher Karte, und wo
--------------------------------------------------

local function MapInfo(mapID)
    local cm = _G.C_Map
    if not (cm and cm.GetMapInfo) then return nil end
    local ok, info = pcall(cm.GetMapInfo, mapID)
    return ok and type(info) == "table" and info or nil
end

-- Liegt `mapID` (Zone) unter `top` (Kontinent)?
local function Under(mapID, top)
    local seen = 0
    local id = mapID
    while type(id) == "number" and id > 0 and seen < 8 do
        if id == top then return true end
        local info = MapInfo(id)
        id = info and K.Plain(info.parentMapID)
        seen = seen + 1
    end
    return false
end

-- Wo liegt die Zone auf dem Kontinent? minX, maxX, minY, maxY oder nil.
local function Rect(zone, top)
    local cm = _G.C_Map
    if not (cm and cm.GetMapRectOnMap) then return nil end
    local ok, a, b, c, d = pcall(cm.GetMapRectOnMap, zone, top)
    if not ok then return nil end
    a, b, c, d = K.Plain(a), K.Plain(b), K.Plain(c), K.Plain(d)
    if type(a) ~= "number" or type(b) ~= "number" or type(c) ~= "number" or type(d) ~= "number" then return nil end
    if b <= a or d <= c then return nil end
    return a, b, c, d
end

-- Zeigt das Spiel auf dieser Karte selbst Eingaenge?
function ME.GameShows(mapID)
    local ej = _G.C_EncounterJournal
    if not (ej and type(ej.GetDungeonEntrancesForMap) == "function") then return false end
    local ok, list = pcall(ej.GetDungeonEntrancesForMap, mapID)
    return ok and type(list) == "table" and #list > 0 or false
end

-- { { spot, x, y }, ... } fuer diese Karte; gemerkt je Karte.
local forMap = {}

function ME.ForMap(mapID)
    if type(mapID) ~= "number" then return {} end
    local cached = forMap[mapID]
    if cached then return cached end
    local out = {}
    if not ME.GameShows(mapID) then
        local info = MapInfo(mapID)
        local continent = Get("continent") and info and K.Plain(info.mapType) == ME.CONTINENT
        for _, s in ipairs(ME.Spots()) do
            if s.map == mapID then
                out[#out + 1] = { spot = s, x = s.x, y = s.y }
            elseif continent and Under(s.map, mapID) then
                local x0, x1, y0, y1 = Rect(s.map, mapID)
                if x0 then
                    out[#out + 1] = { spot = s, x = x0 + s.x * (x1 - x0), y = y0 + s.y * (y1 - y0), continent = true }
                end
            end
        end
    end
    forMap[mapID] = out
    return out
end

ME.MapInfo, ME.Under, ME.Rect = MapInfo, Under, Rect

function ME.Forget()
    for k in pairs(forMap) do forMap[k] = nil end
end

--------------------------------------------------
-- Symbole
--------------------------------------------------
-- Eigene Bilder (media/ui: disc, icon_gate - "Ein Tor mit Rundbogen:
-- Eingang zum Dungeon"), in neutralen Farben: die Karte ist mit der
-- Oberflaeche ein Fenster in Gold, und der Akzent der Klasse gehoert
-- nicht daneben.

local pins = {}
ME.pins = pins

local function Tooltip(self)
    local gt = _G.GameTooltip
    local s = self.spot
    if not (gt and s) then return end
    gt:SetOwner(self, "ANCHOR_RIGHT")
    local d = D()
    for i, e in ipairs(s.entries) do
        local inst = e.dungeon or e.raid
        local name = inst.name .. (e.label and (" – " .. e.label) or "")
        local range = e.dungeon and d and d.LevelRange and d.LevelRange(e.dungeon)
        if i == 1 then
            gt:SetText(name, C.textBright[1], C.textBright[2], C.textBright[3])
        else
            gt:AddLine(name, C.textBright[1], C.textBright[2], C.textBright[3])
        end
        if e.raid then
            local g = C.green or C.textNormal
            local size = type(e.raid.size) == "number" and (" · " .. e.raid.size .. " Spieler") or ""
            gt:AddLine("Schlachtzug" .. size, g[1], g[2], g[3])
        end
        if range then gt:AddLine("Stufe " .. range, C.textNormal[1], C.textNormal[2], C.textNormal[3]) end
    end
    gt:AddLine("Eingang: von Spielern gesammelt.", C.textMuted[1], C.textMuted[2], C.textMuted[3], true)
    if not self.continent then
        gt:AddLine("Klick: im Codex öffnen", C.textMuted[1], C.textMuted[2], C.textMuted[3])
        gt:AddLine("Rechtsklick: Questpfeil und Zielmarke hierhin", C.textMuted[1], C.textMuted[2], C.textMuted[3])
    end
    gt:Show()
end

-- Klick: den Dungeon (Schlachtzug) im Codex aufschlagen (bei mehreren den ersten).
function ME.Open(spot)
    local e = spot and spot.entries and spot.entries[1]
    if not e then return false end
    local main = WeintCodex.MainFrame
    if type(main) ~= "table" then return false end
    main:Show()
    if e.raid then
        local RP = WeintCodex.RaidPages
        if RP and RP.Select then RP.Select(e.raid.id) end
        local nav = WeintCodex.Navigation
        if nav and nav.GoToTab then nav.GoToTab("raids") end
        return true
    end
    local DP = WeintCodex.DungeonPages
    if DP and DP.Select then DP.Select(e.dungeon.id) end
    local nav = WeintCodex.Navigation
    if nav and nav.GoToTab then nav.GoToTab("dungeons") end
    return true
end

-- 6.73.0.0: Rechtsklick fuehrt hin - Questpfeil und, wo der Client es
-- kann, die Zielmarke im Raum (QA.SetCustom setzt den Wegpunkt des Spiels).
function ME.Guide(spot)
    local QA = WeintCodex.UIQuestArrow
    local e = spot and spot.entries and spot.entries[1]
    if not (e and QA and QA.SetCustom and spot.map and spot.x and spot.y) then return false end
    local inst = e.dungeon or e.raid
    local name = inst and (inst.name or inst.id) or "Eingang"
    QA.SetCustom({ map = spot.map, x = spot.x, y = spot.y, title = "Eingang: " .. tostring(name) })
    return true
end

-- Stufen unter dem Portal: kleinste bis groesste der Dungeons dort, nur
-- wenn beide bekannt sind (unbekannt ist keine Zahl).
function ME.LevelText(fs, spot)
    local lo, hi
    for _, en in ipairs(spot and spot.entries or {}) do
        local d = en.dungeon or {}
        if type(d.minLevel) == "number" and type(d.maxLevel) == "number" then
            lo = lo and math.min(lo, d.minLevel) or d.minLevel
            hi = hi and math.max(hi, d.maxLevel) or d.maxLevel
        end
    end
    local g = C.green or C.textBright
    fs:SetTextColor(g[1], g[2], g[3], 1)
    fs:SetText(lo and (lo .. "–" .. hi) or "")
end

-- 1.1.4.0 (Wunsch: "wenn man ein kleines Land anwaehlen moechte, kommt man
-- direkt in Codex rein statt erstmal in das Land einzuzoomen"): auf der
-- Kontinentkarte lassen die Symbole jeden Klick zur Karte durch - sie
-- zoomt in die Zone. Die Maus darueber zeigt weiter den Tooltip. Ohne
-- SetMouseClickEnabled (aelterer Client) ist das Symbol dort ganz taub,
-- lieber kein Tooltip als ein verschluckter Klick.
function ME.Clickable(p, yes)
    p.continent = not yes
    if type(p.SetMouseClickEnabled) == "function" then
        p:EnableMouse(true)
        pcall(p.SetMouseClickEnabled, p, yes and true or false)
    else
        p:EnableMouse(yes and true or false)
    end
end

-- Schlachtzug: dasselbe Bild, entsaettigt und gruen (Wunsch des Spielers);
-- Dungeon: wie es ist. Die Symbole werden je Karte neu vergeben, darum
-- bei jedem Stellen gesetzt.
function ME.Tint(icon, raid)
    if not icon then return end
    if icon.SetDesaturated then icon:SetDesaturated(raid and true or false) end
    if icon.SetVertexColor then
        local g = raid and C.green
        if g then icon:SetVertexColor(g[1], g[2], g[3], 1) else icon:SetVertexColor(1, 1, 1, 1) end
    end
    icon.wcRaid = raid and true or false
end

local function NewPin(canvas)
    local p = CreateFrame("Button", nil, canvas)
    p:SetSize(ME.PIN, ME.PIN)
    p:EnableMouse(true)
    if p.RegisterForClicks then p:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    -- 1.0.7.27 (Wunsch: "Symbole professionell"): gemaltes Portal aus
    -- media/mapicons (make_map_icons.py), darunter die Stufen.
    local icon = p:CreateTexture(nil, "ARTWORK", nil, 3)
    -- Das Dungeon-Symbol des Spiels, wenn der Client es kennt (gefragt,
    -- nicht geraten); sonst das eigene Portal.
    local T = _G.C_Texture
    local okA, atlas = false, nil
    if T and T.GetAtlasInfo and icon.SetAtlas then
        okA, atlas = pcall(T.GetAtlasInfo, ME.ATLAS)
    end
    if okA and type(atlas) == "table" then icon:SetAtlas(ME.ATLAS)
    else icon:SetTexture("Interface\\AddOns\\WeintCodex\\media\\mapicons\\portal") end
    icon:SetAllPoints(p)
    p.icon = icon
    local lv = K.NewText(p, 10, "OVERLAY")
    lv:SetPoint("TOP", p, "BOTTOM", 0, 1)
    lv:SetShadowOffset(1, -1)
    p.levels = lv
    local function Paint(hover) p:SetAlpha(hover and 1 or 0.92) end
    Paint(false)
    p:SetScript("OnEnter", function(self) Paint(true) Tooltip(self) end)
    p:SetScript("OnLeave", function()
        Paint(false)
        if _G.GameTooltip then _G.GameTooltip:Hide() end
    end)
    p:SetScript("OnClick", function(self, button)
        if self.continent then return end
        if button == "RightButton" then ME.Guide(self.spot) else ME.Open(self.spot) end
    end)
    p:Hide()
    return p
end

local shownMap, shownCount = nil, 0

local function HideAll(from)
    for i = from or 1, #pins do pins[i]:Hide() end
end

--------------------------------------------------
-- Ebene ueber den erkundeten Gebieten (6.22.0.2)
--------------------------------------------------
-- Beta-Test 6.22.0.1: Geistheiler mitten in Eschental unsichtbar, der
-- Tooltip kam trotzdem. Sichtbar waren nur die am Rand der Karte, wo kein
-- Gebietsbild liegt - die Bilder der erkundeten Gebiete (Kartennadel
-- "MapExplorationPinTemplate") liegen auf einer HOEHEREN Ebene als Flaeche
-- + 1500. Darum: ueber der hoechsten dieser Nadeln (und ueber der eigenen
-- Schicht von "Ganze Karte"), hoechstens einmal je Sekunde nachgesehen.
ME.LEVEL_GAP = 20
ME.LEVEL_MAX = 9900
ME.level = { canvas = nil, explore = nil, base = nil }
local levelAt, levelCanvas = -math.huge, nil
local scanTop

local function ScanExplore()
    local wm = _G.WorldMapFrame
    if not (type(wm) == "table" and wm.EnumeratePinsByTemplate) then return end
    for pin in wm:EnumeratePinsByTemplate("MapExplorationPinTemplate") do
        local l = pin.GetFrameLevel and K.Plain(pin:GetFrameLevel())
        if type(l) == "number" and (not scanTop or l > scanTop) then scanTop = l end
    end
end

-- Grundebene fuer eigene Symbole (Geistheiler & Co.); Eingaenge +10.
function ME.BaseLevel(canvas)
    local now = _G.GetTime and K.Plain(_G.GetTime()) or 0
    if type(now) ~= "number" then now = 0 end
    if levelCanvas == canvas and ME.level.base and now - levelAt < 1 then return ME.level.base end
    levelAt, levelCanvas = now, canvas
    local cl = K.Plain(canvas.GetFrameLevel and canvas:GetFrameLevel())
    cl = type(cl) == "number" and cl or 0
    scanTop = nil
    pcall(ScanExplore)
    local top = scanTop
    local MR = WeintCodex.UIMapReveal
    local ml = MR and MR.layer and K.Plain(MR.layer:GetFrameLevel())
    if type(ml) == "number" and (not top or ml > top) then top = ml end
    local base = cl + 1490
    if top and top + ME.LEVEL_GAP > base then base = top + ME.LEVEL_GAP end
    base = math.min(ME.LEVEL_MAX, base)
    ME.level.canvas, ME.level.explore, ME.level.base = cl, top, base
    return base
end

-- Symbole stellen: auf die Karte, die gerade offen ist.
function ME.Place()
    local qm = QM()
    local wm = _G.WorldMapFrame
    if not (ME.Active() and qm and type(wm) == "table" and wm.IsShown and wm:IsShown()) then
        HideAll()
        shownMap, shownCount = nil, 0
        return 0
    end
    local mapID = qm.CurrentMap and qm.CurrentMap()
    local canvas = qm.Canvas and qm.Canvas()
    if not (mapID and canvas) then
        HideAll()
        return 0
    end
    local list = ME.ForMap(mapID)
    local w, h = K.Plain(canvas:GetWidth()), K.Plain(canvas:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 1 or h <= 1 then return 0 end
    -- Wie die Marke (modules/questmap.lua): die Flaeche ist beim Zoomen
    -- skaliert, das Symbol nimmt den Kehrwert und bleibt gleich gross.
    local s = 1
    local cs = K.Plain(canvas.GetEffectiveScale and canvas:GetEffectiveScale())
    local ms = K.Plain(wm.GetEffectiveScale and wm:GetEffectiveScale())
    if type(cs) == "number" and type(ms) == "number" and cs > 0 and ms > 0 then s = cs / ms end
    local lvl = ME.BaseLevel(canvas) + 10
    for i, e in ipairs(list) do
        local p = pins[i]
        if not p then
            p = NewPin(canvas)
            pins[i] = p
        end
        if p:GetParent() ~= canvas then p:SetParent(canvas) end
        p.spot = e.spot
        ME.Clickable(p, not e.continent)
        ME.Tint(p.icon, e.spot.raid)
        ME.LevelText(p.levels, e.spot)
        p:SetScale(1 / s)
        p:SetFrameLevel(lvl)
        p:ClearAllPoints()
        p:SetPoint("CENTER", canvas, "TOPLEFT", w * e.x * s, -h * e.y * s)
        p:Show()
    end
    HideAll(#list + 1)
    shownMap, shownCount = mapID, #list
    return #list
end

--------------------------------------------------
-- Taktgeber (Kind der Weltkarte: laeuft nur, solange sie offen ist)
--------------------------------------------------

local driver
local function EnsureDriver()
    if driver then return driver end
    local wm = _G.WorldMapFrame
    if type(wm) ~= "table" then return nil end
    driver = CreateFrame("Frame", nil, wm)
    local acc = 0
    driver:SetScript("OnUpdate", K.Measured("Karte: Eingänge", function(_, el)
        acc = acc + (el or 0)
        if acc < ME.TICK then return end
        acc = 0
        ME.Place()
    end))
    driver:SetScript("OnHide", function() HideAll() end)
    ME.driver = driver
    return driver
end
ME.EnsureDriver = EnsureDriver

-- Die Weltkarte kann spaeter geladen werden (Blizzard_WorldMap).
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", WeintCodex.Measured("Karte: Eingänge", function(_, event, name)
    if event == "ADDON_LOADED" and name ~= "Blizzard_WorldMap" then return end
    if ME.Active() then EnsureDriver() end
end))

local function Apply()
    ME.Forget()
    if ME.Active() then
        pcall(ev.RegisterEvent, ev, "ADDON_LOADED")
        EnsureDriver()
        ME.Place()
    else
        pcall(ev.UnregisterEvent, ev, "ADDON_LOADED")
        HideAll()
        shownMap, shownCount = nil, 0
    end
end
ME.Apply = Apply

--------------------------------------------------
-- Bericht (/wcui prüfen)
--------------------------------------------------

function ME.StatusLines()
    local out = {}
    local n, places = 0, #ME.Spots()
    for _, s in ipairs(ME.Spots()) do n = n + #s.entries end
    out[#out + 1] = "Eingänge im Bestand: " .. n .. " an " .. places .. " Stellen"
    local cm = _G.C_Map
    local ej = _G.C_EncounterJournal
    out[#out + 1] = "Kontinent (GetMapRectOnMap): " .. ((cm and type(cm.GetMapRectOnMap) == "function") and "ja" or "nein")
        .. " · Eingänge des Spiels (GetDungeonEntrancesForMap): "
        .. ((ej and type(ej.GetDungeonEntrancesForMap) == "function") and "ja" or "nein")
    local L = ME.level
    if L.base then
        out[#out + 1] = "Ebenen: Fläche " .. L.canvas .. " · erkundete Gebiete "
            .. (L.explore and tostring(L.explore) or "nicht gefunden") .. " · Symbole " .. L.base
    end
    if shownMap then
        out[#out + 1] = "Zuletzt gezeigt: " .. shownCount .. " auf Karte " .. shownMap
            .. (ME.GameShows(shownMap) and " (das Spiel zeigt hier eigene)" or "")
    end
    return out
end

--------------------------------------------------
-- Seite im Komfort
--------------------------------------------------

local function BuildPage(B)
    local off = function() return not K.Get(KEY, "mapEntrances") end
    B:Section("Karte", "Instanzeingänge, Geistheiler und Übergänge als Symbole auf der Weltkarte, und auf Wunsch die ganze Karte. Die Marke aus dem Codex („Eingang auf der Karte“) bleibt, wie sie ist.")
    B:Row({ type = "toggle", label = "Instanzeingänge auf der Karte", key = "mapEntrances",
            description = "Ein Symbol an jedem Eingang, den der Codex kennt – Schlachtzüge in Grün. Maus darauf: welcher Dungeon, welche Stufe. Klick in der Zone: im Codex öffnen." },
          { type = "toggle", label = "Auch auf der Kontinentkarte", key = "mapContinent", disabled = off,
            description = "Kalimdor und die Östlichen Königreiche im Ganzen. Ein Klick dort zoomt in die Zone, der Codex öffnet sich nicht." })
    B:Note("Die Lagen sind von Spielern gesammelt. Wo der Codex keinen Eingang kennt, steht kein Symbol.")
    local MC = WeintCodex.UIMinimapClick
    if MC and MC.BuildRows then MC.BuildRows(B) end
    local MK = WeintCodex.UIMapMarks
    if MK and MK.BuildRows then MK.BuildRows(B) end
    local ZI = WeintCodex.UIZoneInfo
    if ZI and ZI.BuildRows then ZI.BuildRows(B) end
    local MR = WeintCodex.UIMapReveal
    if MR and MR.BuildRows then MR.BuildRows(B) end
    local DM = WeintCodex.UIDungeonMap
    if DM and DM.BuildRows then DM.BuildRows(B) end
end
ME.BuildPage = BuildPage

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(ME.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
    mod.pages[#mod.pages + 1] = { key = "karte", label = "Karte", build = BuildPage }
end

K.Listen(function(kind, key)
    if (kind == "active" or kind == "setting") and key == KEY then Apply() end
end)

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/mapentrances.lua", function() return { SETTING = SETTING, forMap = forMap, pins = pins } end)
