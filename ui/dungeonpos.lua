--------------------------------------------------
-- WeintCodex :: Komfort - eigene Lage auf der Dungeonkarte (1.0.10.6)
--------------------------------------------------
-- Wunsch: "dass der Spieler sehen kann, wo man in der Dungeon gerade steht".
-- In Instanzen nennt der Client einem Addon keine Lage (UnitPosition und
-- GetPlayerMapPosition schweigen, /wcui dungeonkarte misst das). Was er
-- nennt: die Entfernung im Raum zum Ziel, das die Navigation gerade
-- verfolgt (C_Navigation.GetDistance). Verfolgt die Navigation nacheinander
-- mehrere Flugmeister, deren Lage in der Welt bekannt ist, ergibt sich aus
-- vier und mehr Entfernungen die eigene Lage (Trilateration, kleinste
-- Quadrate, danach Gauss-Newton). Die Idee stammt aus MapUtils (GPL-3.0),
-- der Code ist eigener; die Zahlen stehen in data/dungeonpos.lua.
--
-- VORSICHT, darum eng begrenzt: dafuer stellt das Modul die Zielverfolgung
-- des Spiels kurz um (C_SuperTrack). Ein solcher Aufruf aus einem Addon hat
-- 6.6.0.1 die Questverfolgung "beruehrt" (im Kampf ADDON_ACTION_BLOCKED,
-- ui/questarrow.lua). Darum:
--   * nur bei offener Dungeonkarte (ui/dungeonmap.lua fragt an), sonst nie;
--   * nie im Kampf - beginnt einer, endet die Messung sofort
--     (PLAYER_REGEN_DISABLED kommt vor der Sperre) und die vorige
--     Verfolgung (Kartenmarke, eigener Wegpunkt) kommt zurueck;
--   * nie, solange das Spiel eine Quest verfolgt - die liesse sich nur mit
--     SetSuperTrackedQuestID zurueckgeben, und das ist verboten (6.6.0.1);
--   * jede Aenderung ueber K.QuietMap (die Weltkarte hoert nicht zu);
--   * die Bildschirmmarke der Navigation ist waehrenddessen ausgeblendet;
--   * Schalter "Eigene Lage" auf der Seite "Karte".
-- Unbekannt bleibt unbekannt: weniger als vier frische Entfernungen oder ein
-- zu grosser Rest der Rechnung -> kein Punkt, nie ein geratener.
--------------------------------------------------

local next = _G.next
WeintCodex = WeintCodex or {}
WeintCodex.UIDungeonPos = {}

local DP = WeintCodex.UIDungeonPos
local K = WeintCodex.UIKit

DP.STEP = 0.05        -- s: so lange mindestens je Messpunkt
DP.TIMEOUT = 0.4      -- s: dann gilt der Messpunkt als stumm
DP.MAX_AGE = 1.6      -- s: aeltere Entfernungen zaehlen nicht mehr
DP.MIN_FIX = 4        -- so viele Entfernungen mindestens
DP.ANCHORS = 6        -- Messpunkte im Umlauf (1.0.10.10: 6 statt 10 - eine Runde ist schneller, die Geschwindigkeit frischer)
DP.RES_OK = 12        -- Yards: mittlerer Rest, darueber verworfen
DP.SHOW_AGE = 3       -- s: so lange gilt eine Lage
-- 1.0.10.7 (Spieler: "besser wieder der Spielerpfeil"): in Instanzen nennt
-- das Spiel keine Blickrichtung (GetPlayerFacing leer) - die Richtung kommt
-- aus der Bewegung zwischen zwei Lagen, erst ab so vielen Yards (darunter
-- waere es Rauschen der Messung). Drehen auf der Stelle sieht sie nicht.
DP.HEAD_MOVE = 8
-- 1.0.10.9 (im Tempel: "immer noch ein Punkt"): nach dem Wechsel des Ziels
-- nennt das Spiel noch einige Bilder lang die Entfernung zum VORIGEN Ziel.
-- Im Stehen fiel das auf (gleicher Wert), beim Laufen nicht - fast jede Lage
-- wurde verworfen. Jetzt: eine Entfernung muss zur letzten Lage passen
-- (hoechstens DP.JUMP Yards daneben plus DP.SPEED je Sekunde seither);
-- ist die letzte Lage aelter als DP.TRUST_AGE, gilt wieder nur "anders als
-- zuvor".
DP.JUMP = 15
DP.SPEED = 12
DP.TRUST_AGE = 5
DP.SETTLE = 0.25      -- s: ohne verlaessliche Lage so lange nach dem Wechsel warten
-- 1.0.10.10 (Spieler zeigte ein Addon, bei dem der Pfeil geht; Ideen
-- uebernommen, kein Code - es hat keine Lizenz): Geschwindigkeit aus der
-- AENDERUNG der Entfernungen. Laeuft man, waechst oder schrumpft jede
-- Entfernung um (Richtung zum Messpunkt . Geschwindigkeit) je Sekunde;
-- aus zwei Messungen je Messpunkt und mindestens drei Messpunkten folgt die
-- Geschwindigkeit in der Ebene (kleinste Quadrate) - und daraus die
-- Richtung, ohne erst 8 Yards abzuwarten. Dieselbe Geschwindigkeit rechnet
-- aeltere Entfernungen auf "jetzt" um, und die Lage wird ein Stueck
-- vorausgeschaetzt. Beginnt oder endet das Laufen (Ereignis des Spiels),
-- gilt die alte Geschwindigkeit nicht mehr.
DP.RATE_SPAN = 3      -- s: hoechstens so weit duerfen zwei Messungen eines Punktes auseinander liegen
DP.MIN_SPEED = 0.4    -- yd/s: darunter steht man
DP.MAX_SPEED = 45     -- yd/s: darueber war es eine Fehlmessung
DP.HEAD_SPEED = 1.5   -- yd/s: ab hier gilt die Richtung
DP.AHEAD = 0.3        -- s: so weit die Lage hoechstens vorausgeschaetzt wird
DP.TAXI = _G.Enum and _G.Enum.SuperTrackingMapPinType and _G.Enum.SuperTrackingMapPinType.TaxiNode or 2

local floor, sqrt, abs = math.floor, math.sqrt, math.abs
local state = { active = false, readings = {}, misses = {}, list = {}, saved = nil, vx = 0, vy = 0, motionSince = 0 }
DP.state = state
DP.stats = { readings = 0, misses = 0, refused = 0, fixes = 0, rejected = 0 }

local function Now()
    local f = _G.GetTime
    return type(f) == "function" and (K.Plain(f()) or 0) or 0
end

local function Data() return WeintCodex.DungeonPosData end

local function InCombat()
    return K.InCombat and K.InCombat() or (_G.InCombatLockdown and K.Bool(_G.InCombatLockdown(), false)) or false
end

-- Kann der Client das ueberhaupt? (Zielverfolgung einer Flugmeister-Marke
-- und die Entfernung dorthin.)
function DP.Available()
    local st, nav = _G.C_SuperTrack, _G.C_Navigation
    return type(st) == "table" and type(st.SetSuperTrackedMapPin) == "function"
        and type(nav) == "table" and (type(nav.GetFrame) == "function" or type(nav.GetDistance) == "function")
        and Data() ~= nil
end

-- Grenzen der Ebene { x min, x max, y min, y max } oder nil.
function DP.Bounds(inst, floorIndex)
    local d = Data()
    local f = d and d.FLOORS and d.FLOORS[inst]
    return f and f[floorIndex] or nil
end

-- Messpunkte fuer die Instanz: die Auswahl, dann der Ersatz; nur der
-- eigenen Fraktion oder beider.
function DP.Anchors(inst)
    local d = Data()
    local out, seen = {}, {}
    local fac = _G.UnitFactionGroup and K.Plain((_G.UnitFactionGroup("player")))
    local bit = fac == "Alliance" and 1 or (fac == "Horde" and 2 or nil)
    local function Add(list)
        for _, id in ipairs(list or {}) do
            local n = d.NODES[id]
            if n and not seen[id] and (n[4] == 3 or not bit or n[4] == bit) and #out < DP.ANCHORS then
                seen[id] = true
                out[#out + 1] = id
            end
        end
    end
    if d then Add(d.ANCHORS and d.ANCHORS[inst]) Add(d.FALLBACK) end
    return out
end

--------------------------------------------------
-- Zielverfolgung sichern und zurueckgeben
--------------------------------------------------

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = { pcall(fn, ...) }
    if not r[1] then return nil end
    return K.Plain(r[2]), K.Plain(r[3])
end

-- Jede Aenderung der Zielverfolgung ueber K.QuietMap (ui/kit.lua, 1.0.6.7):
-- die Weltkarte hoert waehrenddessen nicht zu und merkt sich keine
-- verunreinigten Werte - sonst sperrt das Spiel sie beim naechsten Oeffnen
-- im Kampf (SetPassThroughButtons).
-- 1.1.0.9: Waechter. War die Weltkarte vor dem Aufruf sauber und ist sie
-- danach verunreinigt, ruht die Messung bis zum Neuladen (DP.halted) - sonst
-- sperrt das Spiel die Karte beim naechsten Oeffnen im Kampf. Ein Knopf
-- "Neu laden" auf der Karte stellt sie wieder her (ui/dungeonmap.lua).
DP.halted = nil
DP.OnHalt = function() DP.Stop() end
local function Quiet(fn, ...)
    if type(fn) ~= "function" then return false end
    if DP.halted then return false end
    local before = K.MapTaint and K.MapTaint()
    local ok, a, b
    if K.QuietMap then ok, a, b = K.QuietMap(fn, ...) else ok, a, b = pcall(fn, ...) end
    if not before and K.MapTaint then
        local key, by = K.MapTaint()
        if key then
            DP.halted = { key = key, by = by, runs = K.quietRuns, frames = K.quietFrames }
            if DP.OnHalt then pcall(DP.OnHalt) end
        end
    end
    return ok, a, b
end
DP.Quiet = Quiet

-- Unser zuletzt gesetztes Ziel - um zu erkennen, ob der Spieler inzwischen
-- selbst etwas gewaehlt hat (DP.LateRestore).
local lastKind, lastId = nil, nil
local function SetPin(kind, id)
    lastKind, lastId = kind, id
    return Quiet(_G.C_SuperTrack.SetSuperTrackedMapPin, kind, id)
end

local function Save()
    local st = _G.C_SuperTrack
    local s = {}
    s.quest = Call(st.GetSuperTrackedQuestID)
    s.pinType, s.pinID = Call(st.GetSuperTrackedMapPin)
    s.waypoint = Call(st.IsSuperTrackingUserWaypoint)
    local f = _G.SuperTrackedFrame
    if type(f) == "table" and f.GetAlpha then
        s.alpha = Call(f.GetAlpha, f)
        pcall(f.SetAlpha, f, 0)
    end
    return s
end

local function Restore(s)
    if not s then return end
    local st = _G.C_SuperTrack
    Quiet(st.ClearAllSuperTracked)
    -- Eine Quest wird nie zurueckgegeben (Regel 6.6.0.1, load_test.lua:
    -- kein Aufruf, der die Questverfolgung setzt) - darum misst DP.Start gar
    -- nicht erst, solange eine verfolgt wird (DP.QuestTracked).
    if type(s.pinType) == "number" and type(s.pinID) == "number" then
        Quiet(st.SetSuperTrackedMapPin, s.pinType, s.pinID)
    elseif s.waypoint == true then
        Quiet(st.SetSuperTrackedUserWaypoint, true)
    end
    local f = _G.SuperTrackedFrame
    if type(f) == "table" and f.SetAlpha then pcall(f.SetAlpha, f, type(s.alpha) == "number" and s.alpha or 1) end
end

--------------------------------------------------
-- Rechnen
--------------------------------------------------

-- 3 x 3 loesen (Cramer); nil, wenn fast singulaer.
local function Solve3(a, b)
    local det = a[1] * (a[5] * a[9] - a[6] * a[8]) - a[2] * (a[4] * a[9] - a[6] * a[7]) + a[3] * (a[4] * a[8] - a[5] * a[7])
    if abs(det) < 1e-9 then return nil end
    local x = (b[1] * (a[5] * a[9] - a[6] * a[8]) - a[2] * (b[2] * a[9] - a[6] * b[3]) + a[3] * (b[2] * a[8] - a[5] * b[3])) / det
    local y = (a[1] * (b[2] * a[9] - a[6] * b[3]) - b[1] * (a[4] * a[9] - a[6] * a[7]) + a[3] * (a[4] * b[3] - b[2] * a[7])) / det
    local z = (a[1] * (a[5] * b[3] - b[2] * a[8]) - a[2] * (a[4] * b[3] - b[2] * a[7]) + b[1] * (a[4] * a[8] - a[5] * a[7])) / det
    return x, y, z
end

-- Lage aus Punkten { x, y, z } und Entfernungen d: Startwert aus der
-- linearisierten Rechnung (Differenzen der Kugelgleichungen), dann
-- Gauss-Newton. Liefert x, y, z, mittlerer Rest - oder nil.
function DP.Trilaterate(pts, dist)
    local n = #pts
    if n < DP.MIN_FIX then return nil end
    local p1, d1 = pts[1], dist[1]
    local A, B = { 0, 0, 0, 0, 0, 0, 0, 0, 0 }, { 0, 0, 0 }
    local s1 = p1[1] * p1[1] + p1[2] * p1[2] + p1[3] * p1[3]
    for i = 2, n do
        local p = pts[i]
        local r = { 2 * (p[1] - p1[1]), 2 * (p[2] - p1[2]), 2 * (p[3] - p1[3]) }
        local rhs = (p[1] * p[1] + p[2] * p[2] + p[3] * p[3]) - s1 - dist[i] * dist[i] + d1 * d1
        for j = 1, 3 do
            for k = 1, 3 do A[(j - 1) * 3 + k] = A[(j - 1) * 3 + k] + r[j] * r[k] end
            B[j] = B[j] + r[j] * rhs
        end
    end
    local x, y, z = Solve3(A, B)
    if not x then return nil end
    for _ = 1, 8 do
        local J, g = { 0, 0, 0, 0, 0, 0, 0, 0, 0 }, { 0, 0, 0 }
        for i = 1, n do
            local p = pts[i]
            local dx, dy, dz = x - p[1], y - p[2], z - p[3]
            local len = sqrt(dx * dx + dy * dy + dz * dz)
            if len > 1e-6 then
                local u = { dx / len, dy / len, dz / len }
                local r = len - dist[i]
                for j = 1, 3 do
                    for k = 1, 3 do J[(j - 1) * 3 + k] = J[(j - 1) * 3 + k] + u[j] * u[k] end
                    g[j] = g[j] - u[j] * r
                end
            end
        end
        local sx, sy, sz = Solve3(J, g)
        if not sx then break end
        x, y, z = x + sx, y + sy, z + sz
        if abs(sx) + abs(sy) + abs(sz) < 0.01 then break end
    end
    local sum = 0
    for i = 1, n do
        local p = pts[i]
        local r = sqrt((x - p[1]) ^ 2 + (y - p[2]) ^ 2 + (z - p[3]) ^ 2) - dist[i]
        sum = sum + r * r
    end
    return x, y, z, sqrt(sum / n)
end

-- Lage jetzt: die letzte, um die Geschwindigkeit hoechstens DP.AHEAD s weiter.
local function Ahead(now)
    local f = state.fix
    local t = math.min(now - f.t, DP.AHEAD)
    return f.x + state.vx * t, f.y + state.vy * t, f.z
end

-- Geschwindigkeit in der Ebene aus den Aenderungen der Entfernungen.
local function Velocity(now)
    local f = state.fix
    if not f then return end
    local d = Data()
    local s11, s12, s22, t1, t2, used = 0, 0, 0, 0, 0, 0
    for id, r in pairs(state.readings) do
        local node = d.NODES[id]
        if node and r.pt and r.pt >= state.motionSince and now - r.t <= DP.MAX_AGE
           and r.t > r.pt and r.t - r.pt <= DP.RATE_SPAN then
            local dx, dy, dz = f.x - node[1], f.y - node[2], f.z - node[3]
            local range = sqrt(dx * dx + dy * dy + dz * dz)
            if range > 0 then
                local ux, uy = dx / range, dy / range
                local rate = (r.d - r.pd) / (r.t - r.pt)
                s11, s12, s22 = s11 + ux * ux, s12 + ux * uy, s22 + uy * uy
                t1, t2 = t1 + ux * rate, t2 + uy * rate
                used = used + 1
            end
        end
    end
    local det = s11 * s22 - s12 * s12
    if used < 3 or det < 1e-6 then return end
    local vx, vy = (t1 * s22 - t2 * s12) / det, (s11 * t2 - s12 * t1) / det
    local speed = sqrt(vx * vx + vy * vy)
    if speed < DP.MIN_SPEED or speed > DP.MAX_SPEED then
        state.vx, state.vy = 0, 0
        return
    end
    state.vx, state.vy = vx, vy
    if speed >= DP.HEAD_SPEED then state.heading = math.atan2(vy, vx) % (2 * math.pi) end
end
DP.Velocity = Velocity

-- Laufen beginnt/endet: die alte Geschwindigkeit gilt nicht mehr.
function DP.Motion(now)
    state.vx, state.vy, state.motionSince = 0, 0, now or Now()
end

local pts, dist = {}, {}
local function Fix(now)
    local d = Data()
    local n = 0
    local f0 = state.fix
    local moving = f0 and (state.vx ~= 0 or state.vy ~= 0)
    for id, r in pairs(state.readings) do
        if now - r.t <= DP.MAX_AGE then
            local node = d.NODES[id]
            local use = r.d
            -- Aeltere Entfernung auf "jetzt" umrechnen.
            if moving then
                local dx, dy, dz = f0.x - node[1], f0.y - node[2], f0.z - node[3]
                local range = sqrt(dx * dx + dy * dy + dz * dz)
                if range > 0 then use = use + (dx * state.vx + dy * state.vy) / range * (now - r.t) end
            end
            n = n + 1
            pts[n], dist[n] = node, use
        end
    end
    for i = #pts, n + 1, -1 do pts[i], dist[i] = nil, nil end
    if n < DP.MIN_FIX then return end
    local x, y, z, res = DP.Trilaterate(pts, dist)
    if not x then return end
    if res > DP.RES_OK then DP.stats.rejected = DP.stats.rejected + 1 return end
    local f = state.fix or {}
    f.x, f.y, f.z, f.res, f.t, f.n = x, y, z, res, now, n
    state.fix = f
    Velocity(now)
    -- Ersatz (1.0.10.7): Richtung aus der Bewegung (x = Norden, y = Westen; 0 = Norden, gegen
    -- den Uhrzeigersinn wie GetPlayerFacing).
    if not state.refX then
        state.refX, state.refY = x, y
    else
        local dx, dy = x - state.refX, y - state.refY
        if dx * dx + dy * dy >= DP.HEAD_MOVE * DP.HEAD_MOVE then
            if state.vx == 0 and state.vy == 0 then state.heading = math.atan2(dy, dx) % (2 * math.pi) end
            state.refX, state.refY = x, y
        end
    end
    DP.stats.fixes = DP.stats.fixes + 1
end

--------------------------------------------------
-- Lage aus dem Bildschirm (1.0.17.4). Mit Client 1.60.1.71309 nennt
-- C_Navigation.GetDistance in Instanzen nichts mehr; MapUtils und
-- DungeonNav lesen seitdem, WO die Bildschirmmarke der Navigation steht
-- (C_Navigation.GetFrame, HasValidScreenPosition, WasClampedToScreen), und
-- rechnen aus mehreren bekannten Punkten die Lage der Kamera zurueck
-- (Perspektive-n-Punkt). Dasselbe Verfahren, eigener Code - MapUtils ist
-- GPL-3.0, DungeonNav "All rights reserved"; uebernommen sind nur Zahlen
-- (Messpunkte in data/dungeonpos.lua) und die Vorgaben ihres Kameramodells:
-- senkrechter Blickwinkel = cameraFov x 0,6, Brennweite aus der
-- Bildschirmhoehe, Kamera schaut auf die Spielfigur (Abstand GetCameraZoom).
-- Unbekannte: Kamera x, y, z, Drehung, Neigung (5). Jeder Punkt auf dem
-- Bildschirm gibt 2 Gleichungen - ab 3 Punkten rechenbar, die erste Lage
-- erst ab DP.SCR_BOOT Punkten. Am Rand festgeklemmte Marken zaehlen nicht.
-- Gerechnet mit Levenberg-Marquardt; ohne Vorwissen mehrere Startwerte
-- (Drehung aus jedem gesehenen Punkt). Zu grosser Rest: keine Lage.
--------------------------------------------------
DP.SCR_FRAMES = 2       -- so viele Bilder nach dem Wechsel der Marke warten
DP.SCR_FRAMES_MAX = 6   -- dann gilt die Marke als nicht zu sehen
DP.SCR_AGE = 0.4        -- s: so alt darf ein Bildpunkt sein (im Stehen)
DP.SCR_AGE_MOVING = 0.18
DP.SCR_KEEP = 6         -- so viele Punkte je Rechnung hoechstens
DP.SCR_BOOT = 4         -- erste Lage erst ab so vielen Punkten
DP.SCR_MIN = 3
DP.SCR_RMS = 2.5        -- Bildpunkte: mittlerer Rest, darueber verworfen
DP.SCR_JUMP = 80        -- yd: weiter springt eine bestaetigte Lage nicht
DP.SCR_EDGE = 0.04      -- Anteil des Bildschirms am Rand: dort nicht trauen
DP.POI = _G.Enum and _G.Enum.SuperTrackingMapPinType and _G.Enum.SuperTrackingMapPinType.AreaPOI or 0

local cos, sin, atan, atan2, tan = math.cos, math.sin, math.atan, math.atan2, math.tan

-- Mitte des Bildschirms, Brennweite (in Einheiten von UIParent), Breite, Hoehe.
function DP.Camera()
    local w = _G.GetScreenWidth and K.Plain(_G.GetScreenWidth())
    local h = _G.GetScreenHeight and K.Plain(_G.GetScreenHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 10 or h <= 10 then return nil end
    local fov
    if _G.C_CVar and _G.C_CVar.GetCVar then
        local ok, v = pcall(_G.C_CVar.GetCVar, "cameraFov")
        fov = ok and tonumber(K.Plain(v)) or nil
    end
    if not fov or fov < 40 or fov > 120 then fov = 90 end
    local f = h / (2 * tan(math.rad(fov * 0.6) / 2))
    return w / 2, h / 2, f, w, h
end

-- Punkt der Welt -> Bildschirm (u nach rechts, v nach oben) oder nil (hinter
-- der Kamera). x = Norden, y = Westen; Drehung 0 = Norden, gegen den
-- Uhrzeigersinn.
function DP.Project(p, cx0, cy0, f, x, y, z)
    local cp, sp, cy, sy = cos(p[5]), sin(p[5]), cos(p[4]), sin(p[4])
    local dx, dy, dz = x - p[1], y - p[2], z - p[3]
    local df = dx * cp * cy + dy * cp * sy + dz * sp
    if df <= 5 then return nil end
    local dr = dx * sy - dy * cy
    local du = -dx * sp * cy - dy * sp * sy + dz * cp
    return cx0 + f * dr / df, cy0 + f * du / df
end

-- n x n (Zeilen in einer Liste) loesen, Gauss mit Pivot; nil wenn singulaer.
local solveOut = {}
local function SolveN(A, b, n)
    for c = 1, n do
        local piv, best = c, abs(A[(c - 1) * n + c])
        for r = c + 1, n do
            local v = abs(A[(r - 1) * n + c])
            if v > best then piv, best = r, v end
        end
        if best < 1e-12 then return nil end
        if piv ~= c then
            for k = 1, n do
                A[(c - 1) * n + k], A[(piv - 1) * n + k] = A[(piv - 1) * n + k], A[(c - 1) * n + k]
            end
            b[c], b[piv] = b[piv], b[c]
        end
        for r = c + 1, n do
            local m = A[(r - 1) * n + c] / A[(c - 1) * n + c]
            if m ~= 0 then
                for k = c, n do A[(r - 1) * n + k] = A[(r - 1) * n + k] - m * A[(c - 1) * n + k] end
                b[r] = b[r] - m * b[c]
            end
        end
    end
    local x = solveOut
    for r = n, 1, -1 do
        local s = b[r]
        for k = r + 1, n do s = s - A[(r - 1) * n + k] * x[k] end
        x[r] = s / A[(r - 1) * n + r]
    end
    return x
end

local function Cost(p, obs, n, cx0, cy0, f)
    local s = 0
    for i = 1, n do
        local o = obs[i]
        local u, v = DP.Project(p, cx0, cy0, f, o.x, o.y, o.z)
        if not u then return math.huge end
        s = s + (u - o.u) ^ 2 + (v - o.v) ^ 2
    end
    return s
end

local EPS = { 0.05, 0.05, 0.05, 1e-4, 1e-4 }
-- Puffer: die Rechnung laeuft alle paar Bilder - keine Tabelle je Schritt.
local JtJ, Jtr, ju, jv, Abuf, bbuf, qbuf = {}, {}, {}, {}, {}, {}, {}
-- Levenberg-Marquardt ueber die 5 Unbekannten, numerische Ableitung.
function DP.FitPose(p, obs, n, cx0, cy0, f, iters)
    local lambda = 1e-3
    local cost = Cost(p, obs, n, cx0, cy0, f)
    if cost == math.huge then return nil end
    local q = qbuf
    for _ = 1, iters or 30 do
        for k = 1, 25 do JtJ[k] = 0 end
        for k = 1, 5 do Jtr[k] = 0 end
        local ok = true
        for i = 1, n do
            local o = obs[i]
            local u0, v0 = DP.Project(p, cx0, cy0, f, o.x, o.y, o.z)
            if not u0 then ok = false break end
            for k = 1, 5 do
                local keep = p[k]
                p[k] = keep + EPS[k]
                local u1, v1 = DP.Project(p, cx0, cy0, f, o.x, o.y, o.z)
                p[k] = keep
                if not u1 then ok = false break end
                ju[k], jv[k] = (u1 - u0) / EPS[k], (v1 - v0) / EPS[k]
            end
            if not ok then break end
            local ru, rv = o.u - u0, o.v - v0
            for a = 1, 5 do
                Jtr[a] = Jtr[a] + ju[a] * ru + jv[a] * rv
                for b = 1, 5 do JtJ[(a - 1) * 5 + b] = JtJ[(a - 1) * 5 + b] + ju[a] * ju[b] + jv[a] * jv[b] end
            end
        end
        if not ok then return nil end
        local improved = false
        for _ = 1, 8 do
            local A, b = Abuf, bbuf
            for k = 1, 25 do A[k] = JtJ[k] end
            for a = 1, 5 do
                A[(a - 1) * 5 + a] = A[(a - 1) * 5 + a] * (1 + lambda) + 1e-9
                b[a] = Jtr[a]
            end
            local d = SolveN(A, b, 5)
            if not d then break end
            for k = 1, 5 do q[k] = p[k] + d[k] end
            if q[5] > 1.5 then q[5] = 1.5 elseif q[5] < -1.5 then q[5] = -1.5 end
            local c = Cost(q, obs, n, cx0, cy0, f)
            if c < cost then
                for k = 1, 5 do p[k] = q[k] end
                local gain = cost - c
                cost = c
                lambda = math.max(lambda / 10, 1e-7)
                improved = gain > 1e-6
                break
            end
            lambda = lambda * 10
        end
        if not improved then break end
    end
    return p, sqrt(cost / n)
end

-- Lage der Kamera aus den Bildpunkten: mit Startwert (letzte Lage) oder aus
-- mehreren Startwerten. Liefert p, Rest (Bildpunkte) oder nil.
local bestBuf, tryBuf = {}, {}
local function Try(p0, obs, n, cx0, cy0, f, best)
    local p, rms = DP.FitPose(p0, obs, n, cx0, cy0, f, 30)
    if p and (not best.rms or rms < best.rms) then
        for k = 1, 5 do bestBuf[k] = p[k] end
        best.rms = rms
    end
end
local bestState = {}
function DP.SolveScreen(obs, n, cx0, cy0, f, start, center)
    if n < DP.SCR_MIN then return nil end
    bestState.rms = nil
    if start then
        for k = 1, 5 do tryBuf[k] = start[k] end
        Try(tryBuf, obs, n, cx0, cy0, f, bestState)
    end
    if (not bestState.rms or bestState.rms > DP.SCR_RMS) and center then
        for i = 1, n do
            local o = obs[i]
            local az = atan2(o.y - center[2], o.x - center[1])
            local yaw = az + atan((o.u - cx0) / f)
            for pi = 1, 2 do
                tryBuf[1], tryBuf[2], tryBuf[3], tryBuf[4], tryBuf[5] = center[1], center[2], center[3], yaw, pi == 1 and -0.25 or 0.05
                Try(tryBuf, obs, n, cx0, cy0, f, bestState)
            end
        end
    end
    if not bestState.rms then return nil end
    return bestBuf, bestState.rms
end

-- Grenzen der Instanz in der Welt: die der Karten des Spiels, sonst (neue
-- Forever-Dungeons, 1.1.29.0) der Rahmen um die Bosse, deren Weltlage der
-- Bestand kennt (data/dungeonpingeo.lua). Ohne beides nil. Vorher gab es fuer
-- diese Dungeons keine Bildschirm-Messung - und seit Client 1.60.1.71309 nennt
-- das Spiel drinnen keine Entfernungen mehr: gar keine Lage.
local extents = {}
function DP.Extent(inst)
    local e = extents[inst]
    if e ~= nil then return e or nil end
    local d = Data()
    local fl = d and d.FLOORS and d.FLOORS[inst]
    if fl then
        extents[inst] = fl
        return fl
    end
    local DM = WeintCodex.UIDungeonMap
    local pins = WeintCodex.DungeonPins and WeintCodex.DungeonPins[inst]
    if not (DM and DM.PinWorld and pins) then return nil end
    local x1, x2, y1, y2
    for _, p in ipairs(pins) do
        local x, y = DM.PinWorld(inst, p)
        if x then
            x1, x2 = math.min(x1 or x, x), math.max(x2 or x, x)
            y1, y2 = math.min(y1 or y, y), math.max(y2 or y, y)
        end
    end
    extents[inst] = x1 and { { x1, x2, y1, y2 } } or false
    return extents[inst] or nil
end

-- Mitte der Instanz (Welt), sonst nil.
local centers = {}
function DP.Center(inst)
    if centers[inst] then return centers[inst] end
    local fl = DP.Extent(inst)
    if not fl then return nil end
    local sx, sy, n = 0, 0, 0
    for _, b in pairs(fl) do
        sx, sy, n = sx + (b[1] + b[2]) / 2, sy + (b[3] + b[4]) / 2, n + 1
    end
    if n == 0 then return nil end
    centers[inst] = { sx / n, sy / n, 0 }
    return centers[inst]
end

-- Alle Messpunkte (Flugmeister der eigenen Fraktion und Gebietspunkte),
-- reihum nach Himmelsrichtung um die Mitte (16 Faecher), damit die ersten
-- Wechsel schon in alle Richtungen schauen.
function DP.ScreenPool(inst)
    local d = Data()
    local center = DP.Center(inst)
    if not (d and center) then return {} end
    local fac = _G.UnitFactionGroup and K.Plain((_G.UnitFactionGroup("player")))
    local bit = fac == "Alliance" and 1 or (fac == "Horde" and 2 or nil)
    local buckets = {}
    for i = 1, 16 do buckets[i] = {} end
    local function Add(kind, id, x, y, z)
        local ang = atan2(y - center[2], x - center[1])
        local b = floor((ang + math.pi) / (2 * math.pi) * 16) % 16 + 1
        local list = buckets[b]
        list[#list + 1] = { kind = kind, id = id, x = x, y = y, z = z }
    end
    local ids = {}
    for id in pairs(d.NODES or {}) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local n = d.NODES[id]
        if n[4] == 3 or not bit or n[4] == bit then Add(DP.TAXI, id, n[1], n[2], n[3]) end
    end
    ids = {}
    for id in pairs(d.POIS or {}) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local p = d.POIS[id]
        Add(DP.POI, id, p[1], p[2], p[3])
    end
    local order = { 1, 9, 5, 13, 3, 11, 7, 15, 2, 10, 6, 14, 4, 12, 8, 16 }
    local pool, idx, added = {}, 1, true
    while added do
        added = false
        for _, bi in ipairs(order) do
            local a = buckets[bi][idx]
            if a then pool[#pool + 1] = a added = true end
        end
        idx = idx + 1
    end
    return pool
end

-- Wo steht die Bildschirmmarke? u, v in Einheiten von UIParent, oder nil
-- (nicht gueltig, am Rand festgeklemmt, geheim).
function DP.ReadScreen()
    local nav = _G.C_Navigation
    if not (nav and nav.GetFrame) then return nil end
    if nav.HasValidScreenPosition then
        local ok, v = pcall(nav.HasValidScreenPosition)
        if not ok or K.IsSecret(v) or not v then return nil end
    end
    if nav.WasClampedToScreen then
        local ok, c = pcall(nav.WasClampedToScreen)
        if not ok or K.IsSecret(c) or c then return nil, "clamped" end
    end
    local ok, fr = pcall(nav.GetFrame)
    if not ok or not fr or not fr.GetCenter then return nil end
    if fr.IsAnchoringRestricted then
        local okR, r = pcall(fr.IsAnchoringRestricted, fr)
        if okR and r == true then return nil end
    end
    local okC, u, v = pcall(fr.GetCenter, fr)
    if not okC or K.IsSecret(u) or K.IsSecret(v) or type(u) ~= "number" or type(v) ~= "number" then return nil end
    local es = fr.GetEffectiveScale and K.Plain(fr:GetEffectiveScale()) or 1
    local ui = _G.UIParent and _G.UIParent.GetEffectiveScale and K.Plain(_G.UIParent:GetEffectiveScale()) or 1
    if type(es) ~= "number" or type(ui) ~= "number" or ui <= 0 then es, ui = 1, 1 end
    return u * es / ui, v * es / ui
end

function DP.CameraZoom()
    local z = _G.GetCameraZoom and K.Plain(_G.GetCameraZoom())
    return type(z) == "number" and z >= 0 and z or 0
end

-- Kamera -> Spielfigur: sie schaut auf die Figur, im Abstand des Zooms.
function DP.PlayerFromCamera(p, zoom)
    local cp = cos(p[5])
    return p[1] + zoom * cp * cos(p[4]), p[2] + zoom * cp * sin(p[4]), p[3] + zoom * sin(p[5])
end

-- Messpunkte, die nach der letzten Lage auf dem Bildschirm liegen (nicht am
-- Rand), hoechstens DP.SCR_KEEP; sonst nil.
function DP.VisibleAnchors(now)
    local p = state.pose
    if not p or now - state.poseAt > 3 then return nil end
    local cx0, cy0, f, w, h = DP.Camera()
    if not cx0 then return nil end
    local mx, my = w * DP.SCR_EDGE, h * DP.SCR_EDGE
    local vis = state.visible or {}
    for i = #vis, 1, -1 do vis[i] = nil end
    for _, a in ipairs(state.pool) do
        if not state.refused[a] then
            local u, v = DP.Project(p, cx0, cy0, f, a.x, a.y, a.z)
            if u and u > mx and u < w - mx and v > my and v < h - my then
                vis[#vis + 1] = a
                if #vis >= DP.SCR_KEEP * 2 then break end
            end
        end
    end
    state.visible = vis
    return #vis >= DP.SCR_MIN and vis or nil
end

local function ScreenHop(now)
    local list = state.visibleAt and now - state.visibleAt < 0.5 and state.visibleList or nil
    if not list then
        list = DP.VisibleAnchors(now)
        state.visibleList, state.visibleAt = list, now
    end
    local a
    if list then
        state.vidx = (state.vidx or 0) % #list + 1
        a = list[state.vidx]
    else
        local pool = state.pool
        for _ = 1, #pool do
            state.pidx = state.pidx % #pool + 1
            if not state.refused[pool[state.pidx]] then a = pool[state.pidx] break end
        end
    end
    if not a then return end
    state.anchor, state.frames, state.since = a, 0, now
    state.beforeU, state.beforeV = DP.ReadScreen()
    DP.stats.hops = (DP.stats.hops or 0) + 1
    SetPin(a.kind, a.id)
end
DP.ScreenHop = ScreenHop

local obsList = {}
local function ScreenFix(now)
    local maxAge = state.moving and DP.SCR_AGE_MOVING or DP.SCR_AGE
    local n = 0
    for a, o in pairs(state.obs) do
        if now - o.t > maxAge then
            state.obs[a] = nil
        else
            n = n + 1
            obsList[n] = o
        end
    end
    for i = #obsList, n + 1, -1 do obsList[i] = nil end
    if n > DP.SCR_KEEP then
        table.sort(obsList, function(x, y) return x.t > y.t end)
        for i = DP.SCR_KEEP + 1, n do obsList[i] = nil end
        n = DP.SCR_KEEP
    end
    local fresh = state.pose and now - state.poseAt <= 3
    if n < (fresh and DP.SCR_MIN or DP.SCR_BOOT) then return end
    local cx0, cy0, f = DP.Camera()
    if not cx0 then return end
    local center = DP.Center(state.inst)
    if center and state.fix then center[3] = state.fix.z end
    local p, rms = DP.SolveScreen(obsList, n, cx0, cy0, f, fresh and state.pose or nil, center)
    if not p or rms > DP.SCR_RMS then DP.stats.rejected = DP.stats.rejected + 1 return end
    local x, y, z = DP.PlayerFromCamera(p, DP.CameraZoom())
    -- In der Instanz? (Kartengrenzen mit 250 yd Rand)
    local fl = DP.Extent(state.inst)
    if fl then
        local inside = false
        for _, b in pairs(fl) do
            if x >= b[1] - 250 and x <= b[2] + 250 and y >= b[3] - 250 and y <= b[4] + 250 then inside = true break end
        end
        if not inside then DP.stats.rejected = DP.stats.rejected + 1 return end
    end
    local f0 = state.fix
    if f0 and fresh and now - f0.t < 3 then
        local jump = sqrt((x - f0.x) ^ 2 + (y - f0.y) ^ 2)
        if jump > DP.SCR_JUMP + DP.MAX_SPEED * (now - f0.t) then DP.stats.rejected = DP.stats.rejected + 1 return end
    end
    state.vx, state.vy = 0, 0
    state.pose = state.pose or {}
    for k = 1, 5 do state.pose[k] = p[k] end
    state.poseAt = now
    local fx = f0 or {}
    fx.x, fx.y, fx.z, fx.res, fx.t, fx.n = x, y, z, rms, now, n
    state.fix = fx
    -- Blickrichtung = Drehung der Kamera (sie steht hinter der Figur).
    state.heading = p[4] % (2 * math.pi)
    DP.stats.fixes = DP.stats.fixes + 1
    DP.stats.screenFixes = (DP.stats.screenFixes or 0) + 1
end
DP.ScreenFix = ScreenFix

local function OursScreen()
    local fn = _G.C_SuperTrack.GetSuperTrackedMapPin
    if type(fn) ~= "function" then return true end
    local ok, t, id = pcall(fn)
    if not ok then return true end
    t, id = K.Plain(t), K.Plain(id)
    if t == nil and id == nil then return true end
    local a = state.anchor
    return a and t == a.kind and id == a.id
end

function DP.ScreenStep(now)
    if not state.anchor then ScreenHop(now) return end
    state.frames = state.frames + 1
    if state.frames < DP.SCR_FRAMES then return end
    if not OursScreen() then
        DP.stats.refused = DP.stats.refused + 1
        state.refused[state.anchor] = true
        ScreenHop(now)
        return
    end
    local u, v = DP.ReadScreen()
    local moved = u and (u ~= state.beforeU or v ~= state.beforeV)
    if u and (moved or state.frames >= 4) then
        local a = state.anchor
        local o = state.obs[a] or {}
        state.obs[a] = o
        o.x, o.y, o.z, o.u, o.v, o.t = a.x, a.y, a.z, u, v, now
        DP.stats.readings = DP.stats.readings + 1
        ScreenFix(now)
        ScreenHop(now)
    elseif state.frames >= DP.SCR_FRAMES_MAX then
        DP.stats.misses = DP.stats.misses + 1
        ScreenHop(now)
    end
end

--------------------------------------------------
-- Messen (nur bei offener Dungeonkarte, nie im Kampf)
--------------------------------------------------

local frame = CreateFrame("Frame")
DP.frame = frame

local function ReadDistance()
    local nav = _G.C_Navigation
    local ok, d = pcall(nav.GetDistance)
    if not ok or K.IsSecret(d) then return nil end
    d = K.Plain(d)
    return type(d) == "number" and d > 0 and d or nil
end

-- Passt Entfernung d zu Flugpunkt id, gemessen an der letzten Lage?
function DP.Plausible(id, d, now)
    local f = state.fix
    local node = Data().NODES[id]
    if not (f and node) then return true end
    local age = now - f.t
    if age > DP.TRUST_AGE then return true end
    local x, y, z = Ahead(now)
    local expect = sqrt((x - node[1]) ^ 2 + (y - node[2]) ^ 2 + (z - node[3]) ^ 2)
    return abs(d - expect) <= DP.JUMP + DP.SPEED * age
end

local function Switch(now)
    local list = state.list
    if #list == 0 then return end
    state.idx = state.idx % #list + 1
    state.cur = list[state.idx]
    state.since = now
    SetPin(DP.TAXI, state.cur)
end

-- Im Takt: ohne Tabelle (Call legt eine an).
local function Ours()
    local fn = _G.C_SuperTrack.GetSuperTrackedMapPin
    if type(fn) ~= "function" then return true end   -- nicht abfragbar: vertrauen
    local ok, t, id = pcall(fn)
    if not ok then return true end
    t, id = K.Plain(t), K.Plain(id)
    if t == nil and id == nil then return true end
    return t == DP.TAXI and id == state.cur
end

function DP.Step()
    if not state.active then return end
    if InCombat() then DP.Stop() return end
    local now = Now()
    if state.mode == "screen" then return DP.ScreenStep(now) end
    if not state.cur then Switch(now) return end
    local age = now - state.since
    if age < DP.STEP then return end
    -- Ohne verlaessliche Lage (Karte im Laufen geoeffnet) erst nach DP.SETTLE
    -- lesen - vorher kann noch das vorige Ziel antworten.
    local f = state.fix
    if age < DP.SETTLE and not (f and now - f.t <= DP.TRUST_AGE) then return end
    local d = ReadDistance()
    if not Ours() then
        DP.stats.refused = DP.stats.refused + 1
        Switch(now)
        return
    end
    -- Gleich der vorigen Entfernung: die Navigation zeigt noch das alte Ziel.
    -- Passt sie nicht zur letzten Lage, ebenso (siehe DP.JUMP).
    if d and not DP.Plausible(state.cur, d, now) then
        DP.stats.stale = (DP.stats.stale or 0) + 1
        d = nil
    end
    if d and (d ~= state.last or age >= DP.TIMEOUT) then
        local r = state.readings[state.cur] or {}
        state.readings[state.cur] = r
        -- Die vorige Messung desselben Punktes bleibt fuer die Geschwindigkeit.
        if r.t and r.t >= state.motionSince then r.pd, r.pt = r.d, r.t else r.pd, r.pt = nil, nil end
        r.d, r.t = d, now
        state.last = d
        DP.stats.readings = DP.stats.readings + 1
        Fix(now)
        Switch(now)
    elseif age >= DP.TIMEOUT then
        DP.stats.misses = DP.stats.misses + 1
        Switch(now)
    end
end

-- Verfolgt das Spiel gerade eine Quest? Dann wird nicht gemessen: sie
-- kaeme danach nicht zurueck (siehe Restore).
function DP.HereInst()
    if not _G.GetInstanceInfo then return 0 end
    local r = { pcall(_G.GetInstanceInfo) }
    return r[1] and K.Plain(r[9]) or 0
end

function DP.QuestTracked()
    local st = _G.C_SuperTrack
    local q = st and Call(st.GetSuperTrackedQuestID)
    return type(q) == "number" and q > 0
end

-- 1.1.29.1 (Fehlerbericht Stratholme: 4x "Blockiert: SetPassThroughButtons" in
-- der Sekunde, in der der Kampf begann). Das Spiel meldet eine Aenderung der
-- Verfolgung erst im naechsten Bild (UniqueEvent) - geben wir sie zum
-- Kampfbeginn zurueck, baut die Karte ihre Questnadeln schon unter der
-- Kampfsperre neu, auch geschlossen (QuestDataProvider meldet
-- "Supertracking.OnChanged" beim Schliessen nicht ab). Sauber ist das erlaubt;
-- war die Karte in dieser Sitzung je verunreinigt (K.mapTaint), sperrt das
-- Spiel jede Nadel. Dann bleibt unser Ziel bis nach dem Kampf stehen, seine
-- Marke ist solange verborgen.
local late, lateHid = nil, false
DP.LatePending = function() return late ~= nil end

local function GiveBack(s)
    -- Laeuft auch nach dem Halt (DP.halted sperrt sonst Quiet): die alte
    -- Verfolgung muss zurueck.
    local h = DP.halted
    DP.halted = nil
    Restore(s)
    DP.halted = h or DP.halted
end

function DP.LateRestore()
    if not late or InCombat() then return false end
    local s = late
    late = nil
    local f = _G.SuperTrackedFrame
    if lateHid and type(f) == "table" and f.Show then pcall(f.Show, f) end
    lateHid = false
    local kind, id = Call(_G.C_SuperTrack.GetSuperTrackedMapPin)
    if kind == lastKind and id == lastId then
        GiveBack(s)
    elseif type(f) == "table" and f.SetAlpha then
        -- Der Spieler verfolgt inzwischen etwas anderes: seine Wahl bleibt.
        pcall(f.SetAlpha, f, type(s.alpha) == "number" and s.alpha or 1)
    end
    return true
end

function DP.Start(inst)
    if state.active and state.inst == inst then return true end
    DP.LateRestore()
    if DP.halted then return false end
    -- Schon verunreinigt (anderes Addon, frueherer Lauf): nicht weiter anfassen.
    if K.MapTaint and K.MapTaint() then
        local key, by = K.MapTaint()
        DP.halted = { key = key, by = by, runs = K.quietRuns, frames = K.quietFrames, before = true }
        return false
    end
    if not DP.Available() or InCombat() or DP.QuestTracked() then return false end
    if state.active then DP.Stop() end
    -- 1.0.17.4: Bildschirm-Messung, wo der Client sie kann; sonst Entfernungen.
    local nav = _G.C_Navigation
    local mode = (type(nav.GetFrame) == "function" and DP.Center(inst)) and "screen" or "distance"
    local list = DP.Anchors(inst)
    local pool = mode == "screen" and DP.ScreenPool(inst) or nil
    if mode == "screen" and #pool < DP.SCR_BOOT then return false end
    if mode == "distance" and #list < DP.MIN_FIX then return false end
    state.saved = Save()
    state.active, state.inst, state.list, state.idx, state.cur, state.last = true, inst, list, 0, nil, nil
    state.mode, state.pool, state.pidx, state.anchor = mode, pool, 0, nil
    state.obs, state.refused, state.pose, state.poseAt = {}, {}, nil, 0
    state.visibleList, state.visibleAt, state.vidx = nil, nil, 0
    state.fix = nil
    if DP.disp then DP.disp.t, DP.disp.fix = nil, nil end
    for k in pairs(state.readings) do state.readings[k] = nil end
    state.refX, state.refY, state.heading = nil, nil, nil
    DP.Motion(Now())
    frame:SetScript("OnUpdate", function() DP.Step() end)
    return true
end

-- 1.0.17.6: mehrere Nutzer derselben Messung (Dungeonkarte, Boss im Ziel).
-- Hold startet oder schliesst sich an, Release beendet erst, wenn keiner mehr
-- haelt. DP.Stop (Kampf, Ladebildschirm) beendet fuer alle.
DP.holders = {}
function DP.Hold(inst, who)
    if state.active and state.inst == inst then DP.holders[who] = true return true end
    if state.active and next(DP.holders) and not (DP.holders[who] and next(DP.holders, next(DP.holders)) == nil) then
        return false
    end
    if not DP.Start(inst) then return false end
    DP.holders[who] = true
    return true
end
function DP.Release(who)
    DP.holders[who] = nil
    if next(DP.holders) == nil then DP.Stop() end
end

-- `combat`: der Kampf beginnt gerade (die Sperre greift erst gleich).
function DP.Stop(combat)
    for k in pairs(DP.holders) do DP.holders[k] = nil end
    if not state.active then return end
    state.active, state.cur = false, nil
    frame:SetScript("OnUpdate", nil)
    local s = state.saved
    state.saved = nil
    if (combat == true or InCombat()) and K.mapTaint then
        late = s
        local f = _G.SuperTrackedFrame
        if type(f) == "table" and f.Hide and f.IsShown and K.Bool(f:IsShown(), false) then
            lateHid = pcall(f.Hide, f)
        end
        return
    end
    GiveBack(s)
end
-- Ruht die Messung? Text fuer Karte und Einstellungen, sonst nil.
function DP.HaltText()
    local h = DP.halted
    if not h then return nil end
    if h.before then
        return "Eigene Lage ruht: die Weltkarte war schon verunreinigt (" .. tostring(h.key) .. ", " .. tostring(h.by)
            .. "). Neu laden – dann misst WeintCodex wieder."
    end
    return "Eigene Lage ruht bis zum Neuladen: das Spiel hat die Weltkarte als verändert markiert ("
        .. tostring(h.key) .. "). Sonst sperrt es sie im Kampf. Neu laden – dann misst WeintCodex wieder."
end

-- Die eigene Lage x, y (Welt), wenn frisch und zur Instanz gehoerend; sonst nil.
-- 1.0.17.5 (Spieler: "der Spielerpfeil hakt extrem hin und her"): jede
-- Bildschirm-Lage kommt aus anderen Punkten und schwankt ein wenig; dazu
-- schaetzte die Geschwindigkeit aus zwei solchen Lagen voraus und
-- verstaerkte das Rauschen. Jetzt (wie MapUtils SmoothDisplay): keine
-- Vorausschaetzung, die Anzeige laeuft der Messung weich nach - Lage mit
-- DP.EASE s, Richtung mit DP.EASE_TURN s; ein Sprung ueber DP.EASE_SNAP yd
-- (Teleport, erste Lage) wird sofort uebernommen.
DP.EASE, DP.EASE_TURN, DP.EASE_SNAP = 0.25, 0.15, 25
local disp = { t = nil }
DP.disp = disp
local function Ease(now)
    local f = state.fix
    if not disp.t or disp.fix ~= f or (f.x - disp.x) ^ 2 + (f.y - disp.y) ^ 2 > DP.EASE_SNAP ^ 2 then
        if not disp.t or (f.x - (disp.x or 0)) ^ 2 + (f.y - (disp.y or 0)) ^ 2 > DP.EASE_SNAP ^ 2 then
            disp.x, disp.y, disp.z, disp.h = f.x, f.y, f.z, state.heading
        end
        disp.fix = f
    end
    local dt = disp.t and now - disp.t or 0
    disp.t = now
    if dt <= 0 then return end
    if dt > 1 then dt = 1 end
    local a = 1 - math.exp(-dt / DP.EASE)
    disp.x, disp.y, disp.z = disp.x + (f.x - disp.x) * a, disp.y + (f.y - disp.y) * a, disp.z + (f.z - disp.z) * a
    local h = state.heading
    if type(h) == "number" then
        if type(disp.h) ~= "number" then disp.h = h end
        local d = (h - disp.h + math.pi) % (2 * math.pi) - math.pi
        disp.h = (disp.h + d * (1 - math.exp(-dt / DP.EASE_TURN))) % (2 * math.pi)
    end
end

function DP.Get(inst)
    local f = state.fix
    local now = Now()
    if not f or state.inst ~= inst or now - f.t > DP.SHOW_AGE then return nil end
    if state.mode == "screen" then
        Ease(now)
        return disp.x, disp.y, disp.z, f.res
    end
    local x, y, z = Ahead(now)
    return x, y, z, f.res
end

-- Blickrichtung (Bogenmass wie GetPlayerFacing) oder nil.
function DP.Heading(inst)
    if not DP.Get(inst) then return nil end
    if state.mode == "screen" then return disp.h end
    return state.heading
end

-- Lage auf der Ebene als Anteil (0..1, links -> rechts, oben -> unten) oder nil.
function DP.OnFloor(inst, floorIndex)
    local b = DP.Bounds(inst, floorIndex)
    local x, y = DP.Get(inst)
    if not (b and x) then return nil end
    local u = (b[4] - y) / (b[4] - b[3])
    local v = (b[2] - x) / (b[2] - b[1])
    if u < -0.05 or u > 1.05 or v < -0.05 or v > 1.05 then return nil end
    return u, v
end

local ev = CreateFrame("Frame")
DP.events = ev
for _, e in ipairs({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", WeintCodex.Measured("Eigene Lage im Dungeon", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then DP.LateRestore() return end
    DP.Stop(event == "PLAYER_REGEN_DISABLED")
    if event == "PLAYER_ENTERING_WORLD" then DP.LateRestore() end
end))

-- 1.0.10.10: Laufen beginnt/endet - Geschwindigkeit neu.
local mv = CreateFrame("Frame")
DP.moveEvents = mv
for _, e in ipairs({ "PLAYER_STARTED_MOVING", "PLAYER_STOPPED_MOVING" }) do
    pcall(mv.RegisterEvent, mv, e)
end
mv:SetScript("OnEvent", function(_, e)
    state.moving = e == "PLAYER_STARTED_MOVING"
    if state.active then DP.Motion(Now()) end
end)

-- /wcui dungeonkarte: was die Lage-Messung gerade weiss.
function DP.StatusLines()
    local s = DP.stats
    local out = {
        "Eigene Lage: Zielverfolgung " .. (DP.Available() and "da" or "fehlt")
            .. " · misst " .. (state.active and ("ja, " .. (state.mode == "screen" and "über den Bildschirm" or "über Entfernungen")) or "nein")
            .. string.format(" · Wechsel %d, Lagen vom Bildschirm %d", s.hops or 0, s.screenFixes or 0)
            .. string.format(" · Entfernungen %d, stumm %d, abgelehnt %d, alt %d, Lagen %d, verworfen %d",
                s.readings, s.misses, s.refused, s.stale or 0, s.fixes, s.rejected),
        -- 1.0.11.6: warum nicht gemessen wird, und fuer welche Instanz.
        "Messung: " .. (state.active and ("läuft für Instanz " .. tostring(state.inst))
            or (DP.QuestTracked() and "aus – eine Quest wird verfolgt")
            or (InCombat() and "aus – im Kampf")
            or "aus – startet nur bei offener Dungeonkarte (M)")
            .. string.format(" · Anker hier: %d", #DP.Anchors(DP.HereInst and DP.HereInst() or 0)),
        "Richtung aus der Bewegung: " .. (state.heading and string.format("%.0f°", math.deg(state.heading)) or "noch keine")
            .. " · Blickrichtung vom Spiel: " .. ((_G.GetPlayerFacing and type(K.Plain(_G.GetPlayerFacing())) == "number") and "ja" or "nein"),
    }
    local f = state.fix
    if f then
        out[#out + 1] = string.format("Letzte Lage: %.1f, %.1f, %.1f (Rest %.1f yd aus %d Punkten, vor %.1f s)",
            f.x, f.y, f.z, f.res, f.n, Now() - f.t)
    end
    return out
end

WeintCodex.Hold("ui/dungeonpos.lua", function() return { state = state, pts = pts, dist = dist } end)
