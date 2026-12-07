--------------------------------------------------
-- WeintCodex :: Komfort - Route und Linien auf der Weltkarte (6.32.1.0)
--------------------------------------------------
-- Auf der Weltkarte:
--   * die Route des Questpfeils (ui/route.lua): zu Fuss dem Gelaende nach
--     (ui/navmesh.lua), wo der Weg berechnet ist, sonst gerade; Fluege
--     von Flugmeister zu Flugmeister, Schiffe und Zeppeline auf ihrer Bahn;
--   * die Schiffs-, Zeppelin- und Bahnlinien (data/travel.lua, Bahn der
--     Fahrt), die der eigenen Fraktion offenstehen.
-- Eigene Linien in einer eigenen Ebene ueber den Kartenbildern - nie in die
-- Karte des Spiels geschrieben. Umgerechnet wird nur, wenn sich Karte oder
-- Route aendern (C_Map.GetMapPosFromWorldPos legt je Punkt eine Tabelle an).
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIMapRoute = {}

local MP = WeintCodex.UIMapRoute
local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors
local KEY = "questarrow"

MP.TICK = 0.5
MP.MOVE = 6            -- so weit bewegt: Route ab dem jetzigen Ort neu legen
MP.ROUTE_WIDTH, MP.LINE_WIDTH = 4, 2.5

local layer, canvasRef
local lines, used = {}, 0
local drawn = {}
MP._drawn = drawn

local function Get(k) return K.Get(KEY, k) end
function MP.WantsRoute() return K.IsActive(KEY) and Get("mapRoute") ~= false end
function MP.WantsLines() return K.IsActive(KEY) and Get("mapLines") ~= false end

--------------------------------------------------
-- Umrechnen: Welt -> Karte (0..1), oder nil
--------------------------------------------------

local vec
function MP.ToMap(mapID, c, n, w)
    local cm = _G.C_Map
    if not (cm and cm.GetMapPosFromWorldPos and _G.CreateVector2D) then return nil end
    if vec and vec.SetXY then vec:SetXY(n, w) else vec = _G.CreateVector2D(n, w) end
    local ok, id, pos = pcall(cm.GetMapPosFromWorldPos, c, vec, mapID)
    if not ok or not pos then return nil end
    local x, y = pos.x, pos.y
    if pos.GetXY then x, y = pos:GetXY() end
    x, y = K.Plain(x), K.Plain(y)
    if type(x) ~= "number" or type(y) ~= "number" then return nil end
    return x, y
end

local function Inside(x, y) return x >= -0.02 and x <= 1.02 and y >= -0.02 and y <= 1.02 end

--------------------------------------------------
-- Linien (Vorrat, wiederverwendet)
--------------------------------------------------

local function Layer(canvas)
    canvasRef = canvas
    if not layer then
        layer = CreateFrame("Frame", nil, canvas)
        MP.layer = layer
    elseif layer:GetParent() ~= canvas then
        layer:SetParent(canvas)
    end
    layer:ClearAllPoints()
    layer:SetAllPoints(canvas)
    -- 6.33.2.0: ueber den erkundeten Gebieten und der Abdunklung des
    -- Unerkundeten (ui/mapreveal.lua) - vorher lag die Route darunter.
    -- Dieselbe Ebene wie die eigenen Kartensymbole, knapp darunter.
    local ME = WeintCodex.UIMapEntrances
    local base = ME and ME.BaseLevel and ME.BaseLevel(canvas)
    if type(base) == "number" then
        layer:SetFrameLevel(math.max(0, base - 2))
    else
        local lvl = K.Plain(canvas.GetFrameLevel and canvas:GetFrameLevel())
        layer:SetFrameLevel((type(lvl) == "number" and lvl or 0) + 3)
    end
    return layer
end

function MP.NewLine(parent) return parent:CreateLine(nil, "OVERLAY") end

local function Line(x1, y1, x2, y2, width, col, alpha, sub)
    if not (Inside(x1, y1) or Inside(x2, y2)) then return end
    used = used + 1
    local l = lines[used]
    if not l then
        l = MP.NewLine(layer)
        lines[used] = l
    end
    -- Groesse der Karte selbst: die eigene Ebene hat direkt nach dem Anlegen
    -- noch keine (6.32.2.0 - die Route lag dadurch unsichtbar in der Ecke).
    local W, H = K.Plain(canvasRef:GetWidth()), K.Plain(canvasRef:GetHeight())
    if type(W) ~= "number" or W < 1 then return end
    if l.SetDrawLayer then l:SetDrawLayer("OVERLAY", sub or 0) end
    l:SetThickness(width)
    l:SetColorTexture(col[1], col[2], col[3], alpha)
    l:SetStartPoint("TOPLEFT", layer, x1 * W, -y1 * H)
    l:SetEndPoint("TOPLEFT", layer, x2 * W, -y2 * H)
    l:Show()
end

-- Route: gelb (oder Ausweichfarbe) auf dunkler Kontur - sichtbar auf
-- jedem Grund, auch auf gelbem (6.32.3.0).
MP.OUTLINE = 3
local routeCol = C.routeYellow
local function RouteLine(x1, y1, x2, y2, width, _, alpha)
    Line(x1, y1, x2, y2, width + MP.OUTLINE, C.routeOutline, C.routeOutline[4], 1)
    Line(x1, y1, x2, y2, width, routeCol, alpha, 3)
end
MP.RouteLine = RouteLine

-- Welche Farbe die Route auf dieser Karte traegt. Die Farbe der Karte an
-- einer Stelle verraet der Client nicht; bekannt ist ihre Art: Welt- und
-- Kontinentkarten sind durchgehend gelb-orange, dort Tuerkis. Einstellbar.
MP.CONTINENT = 2   -- Enum.UIMapType.Continent: alles bis dahin ist gelb
MP.WORLD = 1       -- Enum.UIMapType.World (und Cosmic darunter)
function MP.IsWorld(mapID)
    local cm = _G.C_Map
    if not (cm and cm.GetMapInfo) then return false end
    local ok, info = pcall(cm.GetMapInfo, mapID)
    local kind = ok and type(info) == "table" and K.Plain(info.mapType)
    return type(kind) == "number" and kind <= MP.WORLD
end

function MP.RouteColor(mapID)
    local pick = Get("routeColor") or "auto"
    if pick == "yellow" then return C.routeYellow end
    if pick == "alt" then return C.routeAlt end
    local cm = _G.C_Map
    local ok, info = false, nil
    if cm and cm.GetMapInfo then ok, info = pcall(cm.GetMapInfo, mapID) end
    local kind = ok and type(info) == "table" and K.Plain(info.mapType)
    if type(kind) == "number" and kind <= MP.CONTINENT then return C.routeAlt end
    return C.routeYellow
end

local function HideFrom(i)
    for k = i, #lines do lines[k]:Hide() end
end

--------------------------------------------------
-- Was gezeichnet wird
--------------------------------------------------

local function Faction()
    local f = _G.UnitFactionGroup and K.Plain(_G.UnitFactionGroup("player"))
    return (f == "Alliance" and 1) or (f == "Horde" and 2) or nil
end

-- Geschwungen statt gerade (6.33.0.0): eine Parabel (quadratische Bezier-
-- kurve) mit dem Scheitel MP.BEND der Strecke seitlich der Mitte. Seit
-- 6.33.1.0 folgt die Biegung der Richtung: was (von links nach rechts)
-- steigt, biegt nach oben, was faellt, nach unten - vorher bogen alle
-- gleich und die Karte sah aus wie ein Christbaum. Die Seite haengt nur an
-- den Endpunkten: Hin- und Rueckweg und die Route liegen auf derselben Kurve.
MP.BEND, MP.SEG = 0.16, 14
function MP.Curve(x1, y1, x2, y2, draw, width, col, alpha)
    local W, H = K.Plain(canvasRef:GetWidth()), K.Plain(canvasRef:GetHeight())
    if type(W) ~= "number" or W < 1 then return end
    local dx, dy = (x2 - x1) * W, (y2 - y1) * H
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 3 * MP.SEG then draw(x1, y1, x2, y2, width, col, alpha) return end
    -- Normale der links-nach-rechts-Richtung zeigt auf dem Bildschirm nach unten.
    local ox, oy = dx, dy
    if x1 > x2 or (x1 == x2 and y1 > y2) then ox, oy = -dx, -dy end
    local nx, ny = -oy / len, ox / len
    local sign = (oy < 0) and -1 or 1   -- steigend: nach oben
    local cx = (x1 + x2) / 2 + sign * nx * len * MP.BEND / W
    local cy = (y1 + y2) / 2 + sign * ny * len * MP.BEND / H
    local n = math.max(6, math.min(32, math.floor(len / MP.SEG)))
    local px, py = x1, y1
    for k = 1, n do
        local t = k / n
        local u = 1 - t
        local x = u * u * x1 + 2 * u * t * cx + t * t * x2
        local y = u * u * y1 + 2 * u * t * cy + t * t * y2
        draw(px, py, x, y, width, col, alpha)
        px, py = x, y
    end
end

-- Verbindung zweier Anleger einer Linie: geschwungen von Anleger zu Anleger.
-- Liegt das Gegenueber auf einem anderen Kontinent, faehrt das Schiff aus
-- der Karte hinaus: bis zu dem Punkt der Fahrt, an dem es den Kontinent
-- wechselt (Bahn im Bestand), und vom ersten Punkt danach zum Ziel.
-- Die Bahn selbst (Anlegemanoever) sah auf der Karte wie Gekritzel aus.
function MP.Connect(mapID, route, a, b, draw, width, col, alpha)
    if not (a and b) then return end
    -- Auf jeder Karte, die beide zeigt: ganz durch.
    local x1, y1 = MP.ToMap(mapID, a.c, a.n, a.w)
    local x2, y2 = MP.ToMap(mapID, b.c, b.n, b.w)
    if x1 and x2 then MP.Curve(x1, y1, x2, y2, draw, width, col, alpha) return end
    if a.c == b.c then return end
    local f = route.frames or {}
    for k = 1, #f - 9, 5 do
        if f[k + 2] == a.c and f[k + 7] == b.c then
            if x1 then
                local ex, ey = MP.ToMap(mapID, a.c, f[k + 3], f[k + 4])
                if ex then draw(x1, y1, ex, ey, width, col, alpha) end
            end
            if x2 then
                local sx, sy = MP.ToMap(mapID, b.c, f[k + 8], f[k + 9])
                if sx then draw(sx, sy, x2, y2, width, col, alpha) end
            end
            return
        end
    end
end

function MP.DrawLines(mapID)
    local RT = WeintCodex.UIRoute
    if not (RT and RT.Routes and RT.DockNode) then return end
    local mine = Faction()
    local col = C.blue
    for _, route in ipairs(RT.Routes()) do
        if (route.kind == "boat" or route.kind == "zeppelin") and (route.faction == 0 or route.faction == mine) then
            local s = route.stops
            -- Zwei Halte: eine Verbindung; mehr: jeder zum naechsten, im Kreis.
            local count = #s / 3
            for i = 1, (count == 2) and 1 or count do
                local j = i % count + 1
                MP.Connect(mapID, route, RT.DockNode(s[i * 3 - 2]), RT.DockNode(s[j * 3 - 2]), Line,
                    MP.LINE_WIDTH, col, 0.7)
            end
            for i = 1, count do MP.Pin(mapID, RT.DockNode(s[i * 3 - 2]), mine) end
        end
    end
end

--------------------------------------------------
-- Anleger auf der Karte, mit Abfahrten im Tooltip (6.33.0.0)
--------------------------------------------------

local pins, pinUsed, pinSeen = {}, 0, {}
MP.PIN = 10
MP._pins = pins

-- Name des Gebiets an einem Weltpunkt, vom Client (in der Sprache des
-- Spielers); einmal je Anleger gefragt.
local zoneCache = {}
function MP.ZoneName(node)
    if not node then return nil end
    if zoneCache[node] ~= nil then return zoneCache[node] or nil end
    local cm = _G.C_Map
    local name = false
    if cm and cm.GetMapPosFromWorldPos and cm.GetMapInfo and _G.CreateVector2D then
        local ok, id = pcall(cm.GetMapPosFromWorldPos, node.c, _G.CreateVector2D(node.n, node.w))
        id = ok and K.Plain(id)
        if type(id) == "number" then
            local ok2, info = pcall(cm.GetMapInfo, id)
            local n = ok2 and type(info) == "table" and K.Plain(info.name)
            if type(n) == "string" and n ~= "" then name = n end
        end
    end
    zoneCache[node] = name
    return name or nil
end

local function Clock(sec)
    sec = math.floor(sec + 0.5)
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end
MP.Clock = Clock

-- Was ein Anleger zu einer Linie weiss: Zeilen links/rechts. Ohne Takt
-- steht dort, dass noch keiner gemessen ist - nie eine erfundene Zeit.
function MP.DockLines(node, mine)
    local RT = WeintCodex.UIRoute
    local out = {}
    for _, route in ipairs(node.routes or {}) do
        if (route.kind == "boat" or route.kind == "zeppelin") and (route.faction == 0 or route.faction == mine) then
            local s, count = route.stops, #route.stops / 3
            local here
            for i = 1, count do if RT.DockNode(s[i * 3 - 2]) == node then here = i end end
            if here then
                local names = {}
                for k = 1, count - 1 do
                    local other = RT.DockNode(s[((here + k - 1) % count + 1) * 3 - 2])
                    names[#names + 1] = MP.ZoneName(other) or "?"
                end
                local left = "nach " .. table.concat(names, ", dann ")
                local right
                local anchor = RT.Anchor(route)
                if anchor then
                    local phase = (RT.ServerMs() - anchor.epoch) % route.period
                    local toArrive = ((s[here * 3 - 1] - phase) % route.period) / 1000
                    local toDepart = ((s[here * 3] - phase) % route.period) / 1000
                    if toDepart < toArrive then
                        right = "liegt an · fährt in " .. Clock(toDepart)
                    else
                        right = "kommt in " .. Clock(toArrive) .. " · fährt in " .. Clock(toDepart)
                    end
                    -- 1.0.17.0: nach der Uhr berechnet, nicht gemessen.
                    if anchor.from == "clock" then right = right .. " · nach Fahrplan" end
                else
                    right = "noch nicht gemessen"
                end
                out[#out + 1] = { left = left, right = right, known = anchor ~= nil, anchor = anchor }
            end
        end
    end
    return out
end

function MP.DockTooltip(pin)
    local tt = _G.GameTooltip
    local node = pin.node
    if not (tt and node) then return end
    local RT = WeintCodex.UIRoute
    tt:SetOwner(pin, "ANCHOR_RIGHT")
    local kind = node.kind2 == "zeppelin" and "Zeppelin" or "Schiff"
    tt:SetText(kind .. (MP.ZoneName(node) and (" · " .. MP.ZoneName(node)) or ""), 1, 1, 1)
    MP.AddDockLines(tt, node, pin.mine)
    tt:Show()
end

-- Zeilen eines Anlegers in einen Tooltip (auch fuer das Reise-Symbol von
-- ui/mapmarks.lua, das ueber dem Anleger liegt - 1.0.17.6).
function MP.AddDockLines(tt, node, mine)
    local RT = WeintCodex.UIRoute
    local newest
    for _, row in ipairs(MP.DockLines(node, mine)) do
        local g = row.known and C.green or C.textMuted
        tt:AddDoubleLine(row.left, row.right, C.gold[1], C.gold[2], C.gold[3], g[1], g[2], g[3])
        if row.anchor and (not newest or (row.anchor.seen or 0) > (newest.seen or 0)) then newest = row.anchor end
    end
    if newest and RT then
        local ago = math.max(0, math.floor((RT.ServerMs() / 1000 - (newest.seen or 0)) / 60))
        local who = newest.from == "shared" and "geteilt" or "von dir"
        tt:AddLine("Gemessen vor " .. ago .. " min, " .. who, C.textMuted[1], C.textMuted[2], C.textMuted[3])
    else
        tt:AddLine("Fahr einmal mit, dann kennt der Codex den Fahrplan.", C.textMuted[1], C.textMuted[2], C.textMuted[3], true)
    end
end

-- Sichtbarer Anleger hoechstens r Bildpunkte neben einem Rahmen, oder nil.
function MP.DockNear(frame, r)
    if not (frame and frame.GetCenter) then return nil end
    local fx, fy = frame:GetCenter()
    fx, fy = K.Plain(fx), K.Plain(fy)
    if type(fx) ~= "number" or type(fy) ~= "number" then return nil end
    local fs = K.Plain(frame:GetEffectiveScale()) or 1
    local best, bestD
    for k = 1, pinUsed do
        local p = pins[k]
        if p and p.node and p:IsShown() then
            local px, py = p:GetCenter()
            px, py = K.Plain(px), K.Plain(py)
            local ps = K.Plain(p:GetEffectiveScale()) or 1
            if type(px) == "number" and type(py) == "number" then
                local dx, dy = px * ps - fx * fs, py * ps - fy * fs
                local d = dx * dx + dy * dy
                if d <= (r * fs) ^ 2 and (not bestD or d < bestD) then best, bestD = p, d end
            end
        end
    end
    return best
end

local function PinEnter(pin)
    MP.DockTooltip(pin)
    pin.acc = 0
    pin:SetScript("OnUpdate", function(self, el)
        self.acc = self.acc + (el or 0)
        if self.acc >= 1 then self.acc = 0 MP.DockTooltip(self) end
    end)
end
local function PinLeave(pin)
    pin:SetScript("OnUpdate", nil)
    if _G.GameTooltip then _G.GameTooltip:Hide() end
end

function MP.Pin(mapID, node, mine)
    if not node or pinSeen[node] then return end
    pinSeen[node] = true
    local x, y = MP.ToMap(mapID, node.c, node.n, node.w)
    if not (x and x >= 0 and x <= 1 and y >= 0 and y <= 1) then return end
    local W, H = K.Plain(canvasRef:GetWidth()), K.Plain(canvasRef:GetHeight())
    if type(W) ~= "number" or W < 1 then return end
    pinUsed = pinUsed + 1
    local pin = pins[pinUsed]
    if not pin then
        pin = CreateFrame("Button", nil, layer)
        pin.ring = pin:CreateTexture(nil, "ARTWORK", nil, 1)
        pin.ring:SetAllPoints(pin)
        pin.dot = pin:CreateTexture(nil, "ARTWORK", nil, 2)
        pin.dot:SetPoint("TOPLEFT", pin, "TOPLEFT", 2, -2)
        pin.dot:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -2, 2)
        pin:SetScript("OnEnter", PinEnter)
        pin:SetScript("OnLeave", PinLeave)
        pins[pinUsed] = pin
    end
    pin.node, pin.mine = node, mine
    local o, a = C.routeOutline, C.routeAlt
    pin.ring:SetColorTexture(o[1], o[2], o[3], o[4])
    pin.dot:SetColorTexture(a[1], a[2], a[3], 1)
    pin:SetSize(MP.PIN, MP.PIN)
    pin:ClearAllPoints()
    pin:SetPoint("CENTER", layer, "TOPLEFT", x * W, -y * H)
    pin:SetFrameLevel((K.Plain(layer:GetFrameLevel()) or 0) + 1)
    pin:Show()
end

local function HidePins()
    for k = pinUsed + 1, #pins do pins[k]:Hide() end
end

-- Laufweg in Kartenkoordinaten, einmal je Karte und Weg umgerechnet: beim
-- Mitlaufen wird nur neu gelegt, nicht neu umgerechnet.
local navCache = { xs = {}, ys = {} }
local function NavOnMap(mapID, c, navPath)
    if navCache.path == navPath and navCache.map == mapID then return navCache end
    navCache.path, navCache.map, navCache.n = navPath, mapID, #navPath / 2
    for i = 1, navCache.n do
        navCache.xs[i], navCache.ys[i] = MP.ToMap(mapID, c, navPath[i * 2 - 1], navPath[i * 2])
    end
    return navCache
end

-- Die Route: vom Spieler (jetzt, nicht vom Start der Planung) ueber alle
-- Etappen bis zum Ziel. Der erste Laufweg beginnt am Spieler und folgt dem
-- Gelaende ab dem Stueck, auf dem er steht (6.32.4.0).
function MP.DrawRoute(mapID, route, navPath, nowC, nowN, nowW)
    routeCol = MP.RouteColor(mapID)
    local col = routeCol
    local s, g = route.start, route.goal
    if not (s and g) then return end
    local pc, pn, pw = s[1], s[2], s[3]
    if nowC == pc then pn, pw = nowN, nowW end
    for idx, leg in ipairs(route.legs) do
        local node = leg.node
        local tc, tn, tw
        if node then tc, tn, tw = node.c, node.n, node.w else tc, tn, tw = g[1], g[2], g[3] end
        if leg.mode == "walk" then
            local NV = WeintCodex.UINav
            if idx == 1 and navPath and #navPath >= 4 and NV then
                local nc = NavOnMap(mapID, pc, navPath)
                local _, _, _, at = NV.Steer(navPath, pn, pw)
                local px, py = MP.ToMap(mapID, pc, pn, pw)
                for k = (at + 1) / 2 + 1, nc.n do
                    local x, y = nc.xs[k], nc.ys[k]
                    if x and px then RouteLine(px, py, x, y, MP.ROUTE_WIDTH, col, 0.95) end
                    px, py = x, y
                end
            elseif pc == tc then
                local x1, y1 = MP.ToMap(mapID, pc, pn, pw)
                local x2, y2 = MP.ToMap(mapID, tc, tn, tw)
                if x1 and x2 then RouteLine(x1, y1, x2, y2, MP.ROUTE_WIDTH, col, 0.95) end
            end
        elseif leg.mode == "flight" or leg.mode == "portal" then
            if pc == tc then
                local x1, y1 = MP.ToMap(mapID, pc, pn, pw)
                local x2, y2 = MP.ToMap(mapID, tc, tn, tw)
                if x1 and x2 then RouteLine(x1, y1, x2, y2, MP.ROUTE_WIDTH - 1, col, 0.9) end
            end
        elseif leg.info and leg.info.stops then
            -- Schiff, Zeppelin, Bahn: von Anleger zu Anleger.
            MP.Connect(mapID, leg.info, leg.from, node, RouteLine, MP.ROUTE_WIDTH, col, 0.95)
        end
        if node then pc, pn, pw = node.c, node.n, node.w end
    end
end

--------------------------------------------------
-- Takt: nur neu zeichnen, wenn sich etwas geaendert hat
--------------------------------------------------

function MP.Update()
    local QM = WeintCodex.QuestMap
    local wm = _G.WorldMapFrame
    local QA = WeintCodex.UIQuestArrow
    local wantR, wantL = MP.WantsRoute(), MP.WantsLines()
    if not ((wantR or wantL) and QM and type(wm) == "table" and wm.IsShown and wm:IsShown()) then
        if used > 0 then HideFrom(1) used = 0 end
        if pinUsed > 0 then pinUsed = 0 HidePins() end
        drawn.map = nil
        return 0
    end
    local mapID, canvas = QM.CurrentMap(), QM.Canvas()
    if not (mapID and canvas) then return 0 end
    -- 6.33.1.0: auf der Weltkarte (alle Kontinente) keine Route - erst ab
    -- der Kontinent- und Gebietskarte.
    local route = wantR and QA and not MP.IsWorld(mapID) and QA.route or nil
    local navPath = wantR and QA and QA.navPath or nil
    local colorPick = Get("routeColor")
    -- Mitlaufen: wer sich MP.MOVE weit bewegt hat, bekommt die Route ab
    -- seinem jetzigen Ort neu gelegt.
    local nowC, nowN, nowW = K.PlayerWorld()
    if not nowC and K.PlayerWorldRaw then nowC, nowN, nowW = K.PlayerWorldRaw() end
    local moved = route and nowC and (drawn.pc ~= nowC or not drawn.pN
        or (nowN - drawn.pN) ^ 2 + (nowW - drawn.pW) ^ 2 >= MP.MOVE ^ 2)
    if drawn.map == mapID and drawn.canvas == canvas and drawn.route == route and drawn.nav == navPath
       and drawn.lines == wantL and drawn.color == colorPick and not moved then
        return used
    end
    drawn.map, drawn.canvas, drawn.route, drawn.nav, drawn.lines = mapID, canvas, route, navPath, wantL
    drawn.color = colorPick
    drawn.pc, drawn.pN, drawn.pW = nowC, nowN, nowW
    Layer(canvas)
    used, pinUsed = 0, 0
    for k in pairs(pinSeen) do pinSeen[k] = nil end
    if wantL then MP.DrawLines(mapID) end
    if route then MP.DrawRoute(mapID, route, navPath, nowC, nowN, nowW) end
    HideFrom(used + 1)
    HidePins()
    layer:Show()
    return used
end

function MP.Forget() drawn.map = nil end

local driver
function MP.EnsureDriver()
    if driver then return driver end
    local wm = _G.WorldMapFrame
    if type(wm) ~= "table" then return nil end
    driver = CreateFrame("Frame", nil, wm)
    local acc = 0
    driver:SetScript("OnUpdate", K.Measured("Karte: Route", function(_, el)
        acc = acc + (el or 0)
        if acc < MP.TICK then return end
        acc = 0
        MP.Update()
    end))
    MP.driver = driver
    return driver
end

local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", WeintCodex.Measured("Karte: Route", function(_, event, name)
    if event == "ADDON_LOADED" and name == "Blizzard_WorldMap" then MP.EnsureDriver() end
end))
pcall(ev.RegisterEvent, ev, "ADDON_LOADED")
-- Schon geladen (Weltkarte gehoert bei manchen Clients zum Grundbestand).
if _G.WorldMapFrame then MP.EnsureDriver() end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/maproute.lua", function() return { drawn = drawn, zoneCache = zoneCache } end)
