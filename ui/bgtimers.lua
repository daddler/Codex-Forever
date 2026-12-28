--------------------------------------------------
-- WeintCodex :: Komfort - Zeiten im Schlachtfeld (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): Leisten fuer das, worauf man im Schlachtfeld
-- wartet. Verhalten wie in anderen Addons ueblich, eigener Code.
--   Geistheiler      naechste Welle (GetAreaSpiritHealerTime, Takt 30 s)
--   Flaggen          kommen 23 s nach einem Punkt zurueck (Kriegshymnenschlucht)
--   Einladung        so lange kannst du noch beitreten
--   Beginn           der Countdown des Spiels vor dem Start
--   Eroberungen      Stuetzpunkt/Turm/Friedhof wechselt den Besitzer
--   Voraussichtlich  wer im Arathibecken bei diesem Tempo gewinnt
--
-- Eroberungen: wie lange eine dauert, nennt der Client nicht - WeintCodex
-- misst sie beim ersten Mal selbst (vom Angriff bis zum Besitzerwechsel) und
-- zeigt ab dann eine Leiste; vorher keine geratene Zeit. Gemessenes steht je
-- Schlachtfeld und Art in SavedData.bgCapture.
-- Der Sieger ist eine Hochrechnung aus zwei Punktestaenden je Zahl gehaltener
-- Stuetzpunkte - ohne zwei Staende keine Leiste, und die Zeile sagt "bei
-- diesem Tempo".
--
-- Nummern von Karten, Symbolen und Anzeigen: aus dem Client, von Spielern
-- gesammelt. Alles auf der Seite "PvP", ab Werk aus.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIBGTimers = {}

local BG = WeintCodex.UIBGTimers
local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors
local KEY = "comfort"

BG.DEFAULTS = { bgTimers = false, bgTimerGoal = true, bgTimerWin = true }
BG.W, BG.H, BG.GAP = 230, 20, 3
BG.WAVE, BG.FLAG = 30, 23
BG.MAPS = { [30] = { uiMap = 1459 }, [529] = { uiMap = 1461, resources = 7467 }, [2997] = { uiMap = 2524 } }
BG.FLAG_WIDGET = { [1891] = true, [1892] = true }
-- Symbol eines umkaempften Ziels -> Art; eines gehaltenen -> Seite.
BG.CONTESTED = { [4] = "graveyard", [14] = "graveyard", [9] = "tower", [12] = "tower" }
for _, i in ipairs({ 17, 19, 22, 24, 27, 29, 32, 34, 37, 39, 147, 149, 152, 154, 218, 219 }) do BG.CONTESTED[i] = "base" end
BG.HELD = {}
for _, i in ipairs({ 18, 23, 28, 33, 38 }) do BG.HELD[i] = "A" end
for _, i in ipairs({ 20, 25, 30, 35, 40 }) do BG.HELD[i] = "H" end
-- Nur Zeiten in diesem Rahmen gelten als gemessen (Sekunden).
BG.RANGE = { base = { 10, 180 }, tower = { 60, 600 }, graveyard = { 60, 600 } }
BG.SIDE = { A = "Allianz", H = "Horde" }

local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, k) and true or false end
local function Now() return _G.GetTime and K.Plain(_G.GetTime()) or 0 end
local function Num(v) v = K.Plain(v) return type(v) == "number" and v or nil end
local function Str(v) v = K.Plain(v) return type(v) == "string" and v ~= "" and v or nil end

--------------------------------------------------
-- Leisten: [Schluessel] = { ends, total, text, row }
--------------------------------------------------
local holder
local rows, live = {}, {}
BG.live = live
BG.ORDER = { "queue", "start", "rez", "flags", "win" }

local function Row(i)
    local r = rows[i]
    if r then return r end
    r = CreateFrame("Frame", nil, holder)
    r:SetSize(BG.W, BG.H)
    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints(r)
    local bg = C.bgPanel
    r.bg:SetColorTexture(bg[1], bg[2], bg[3], 0.85)
    r.bar = K.NewBar(r)
    r.bar:SetAllPoints(r)
    r.bar:SetMinMaxValues(0, 1)
    K.Border(r, 1, 0, 0, 0, 1, "OVERLAY")
    local top = CreateFrame("Frame", nil, r)
    top:SetAllPoints(r)
    top:SetFrameLevel((r.bar:GetFrameLevel() or 1) + 2)
    r.time = K.NewText(top, 11)
    r.time:SetPoint("RIGHT", r, "RIGHT", -6, 0)
    r.time:SetShadowOffset(1, -1)
    r.text = K.NewText(top, 11)
    r.text:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.text:SetPoint("RIGHT", r.time, "LEFT", -6, 0)
    r.text:SetJustifyH("LEFT")
    r.text:SetWordWrap(false)
    r.text:SetShadowOffset(1, -1)
    r:SetPoint("TOP", holder, "TOP", 0, -(i - 1) * (BG.H + BG.GAP))
    rows[i] = r
    return r
end

local order = {}
local function ByEnd(a, b) return live[a].ends < live[b].ends end
function BG.Layout()
    if not holder then return end
    for i = #order, 1, -1 do order[i] = nil end
    for k in pairs(live) do order[#order + 1] = k end
    table.sort(order, ByEnd)
    for i, k in ipairs(order) do
        local r, e = Row(i), live[k]
        r.key = k
        r.text:SetText(e.text)
        local c = e.color or C.accent
        K.PaintBar(r.bar, c[1], c[2], c[3])
        r:Show()
    end
    for i = #order + 1, #rows do rows[i].key = nil rows[i]:Hide() end
    BG.Tick()
end
function BG.Time(s)
    if s >= 60 then return string.format("%d:%02d", math.floor(s / 60), math.floor(s % 60)) end
    return string.format(s < 10 and "%.1f" or "%.0f", s)
end
function BG.Tick()
    local now, ended = Now(), false
    for _, r in ipairs(rows) do
        local e = r.key and live[r.key]
        if e then
            local left = e.ends - now
            if left <= 0 then ended = true live[r.key] = nil
            else
                r.bar:SetValue(math.min(1, left / e.total))
                r.time:SetText(BG.Time(left))
            end
        end
    end
    if ended then BG.Layout() end
end
function BG.Run(key, ends, total, text, color)
    local left = ends - Now()
    if left <= 0 or total <= 0 then return BG.Stop(key) end
    local e = live[key]
    if e and e.text == text and math.abs(e.ends - ends) < 0.3 then return end
    live[key] = { ends = ends, total = math.max(total, left), text = text, color = color }
    BG.Layout()
end
function BG.Stop(key)
    if live[key] then live[key] = nil BG.Layout() end
end
function BG.StopAll(keepQueue)
    for k in pairs(live) do if not (keepQueue and k == "queue") then live[k] = nil end end
    BG.Layout()
end

--------------------------------------------------
-- Was laeuft
--------------------------------------------------
local map, mapID, inside = nil, nil, false
local flagCount, nodes, held, score, rate = {}, {}, { A = 0, H = 0 }, { A = {}, H = {} }, {}

local function Ask(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    return ok and K.Plain(v) or nil
end

function BG.OnSpirit()
    local left = Num(Ask(_G.GetAreaSpiritHealerTime))
    if not left or left <= 0 then return BG.Stop("rez") end
    BG.Run("rez", Now() + left, math.max(left, BG.WAVE), "Geistheiler", C.success or C.accent)
end

function BG.OnQueue()
    local max = Num(Ask(_G.GetMaxBattlefieldID)) or 0
    for i = 1, max do
        local ok, status, name = pcall(_G.GetBattlefieldStatus, i)
        if ok and K.Plain(status) == "confirm" then
            local left = Num(Ask(_G.GetBattlefieldPortExpiration, i))
            if left and left > 0 then
                BG.Run("queue", Now() + left, left, "Beitreten: " .. (Str(name) or "Schlachtfeld"), C.warning or C.accent)
                return
            end
        end
    end
    BG.Stop("queue")
end

function BG.FlagCount(id)
    local w = _G.C_UIWidgetManager
    local v = Ask(w and w.GetIconAndTextWidgetVisualizationInfo, id)
    local text = type(v) == "table" and Str(v.text) or nil
    return text and tonumber(text:match("(%d+)%s*/%s*%d+")) or nil
end

local function Learned(create)
    local sd = _G.WeintCodex_SavedData
    if type(sd) ~= "table" or not mapID then return nil end
    if type(sd.bgCapture) ~= "table" then if not create then return nil end sd.bgCapture = {} end
    if type(sd.bgCapture[mapID]) ~= "table" then if not create then return nil end sd.bgCapture[mapID] = {} end
    return sd.bgCapture[mapID]
end

function BG.OnNode(name, index)
    local n = nodes[name]
    if not n then nodes[name] = { index = index } return end
    if n.index == index then n.steady = true return end
    local was, steady = n.index, n.steady
    n.index, n.steady = index, false
    local kind = BG.CONTESTED[index]
    if kind then
        -- Ein Angriff beginnt. Gemessen wird nur, wenn der Zustand davor sicher
        -- war (sonst kam WeintCodex mittendrin dazu).
        if not BG.CONTESTED[was] then n.prior = was end
        n.kind, n.from, n.learn = kind, Now(), steady
        local l = Learned(false)
        local d = l and tonumber(l[kind])
        if d and Opt("bgTimerGoal") then BG.Run("node:" .. name, n.from + d, d, name) end
        return
    end
    local took = n.from and (Now() - n.from) or nil
    local r = took and BG.RANGE[n.kind]
    -- Zurueckerobert (gleicher Besitzer wie vorher) sagt nichts ueber die Dauer.
    if took and n.learn and index ~= n.prior and r and took >= r[1] and took <= r[2] then
        local l = Learned(true)
        if l then l[n.kind] = math.floor(took + 0.5) end
    end
    n.from, n.learn = nil, nil
    BG.Stop("node:" .. name)
end

function BG.OnScore()
    if not (map and map.resources) then return end
    local w = _G.C_UIWidgetManager
    local b = Ask(w and w.GetDoubleStatusBarWidgetVisualizationInfo, map.resources)
    if type(b) ~= "table" then return end
    local val, max = { A = Num(b.leftBarValue), H = Num(b.rightBarValue) }, Num(b.leftBarMax)
    if not (val.A and val.H and max and max > 0) then return end
    local now = Now()
    local best, side
    local complete = true
    for s, v in pairs(val) do
        local seen = score[s]
        if seen.v ~= v then
            -- Punkte je Sekunde bei dieser Zahl Stuetzpunkte: aus zwei Staenden.
            if seen.v and seen.t and held[s] > 0 and held[s] == seen.held and v > seen.v and now > seen.t then
                rate[held[s]] = (v - seen.v) / (now - seen.t)
            end
            seen.v, seen.t, seen.held = v, now, held[s]
        end
        if held[s] > 0 then
            local r = rate[held[s]]
            if not r then complete = false
            else
                local eta = (max - v) / r - (now - (seen.t or now))
                if eta > 0 and (not best or eta < best) then best, side = eta, s end
            end
        end
    end
    if not (complete and best) or not Opt("bgTimerWin") then return BG.Stop("win") end
    local G = WeintCodex.GameColors or {}
    BG.Run("win", now + best, best, BG.SIDE[side] .. " gewinnt bei diesem Tempo", side == "A" and (G.alliance or C.info) or (G.horde or C.danger))
end

function BG.OnPois()
    local ap = _G.C_AreaPoiInfo
    if not (map and ap and ap.GetAreaPOIForMap and ap.GetAreaPOIInfo) then return end
    local a, h = 0, 0
    for _, id in ipairs(Ask(ap.GetAreaPOIForMap, map.uiMap) or {}) do
        local p = Ask(ap.GetAreaPOIInfo, map.uiMap, id)
        local index, name = type(p) == "table" and Num(p.textureIndex), type(p) == "table" and Str(p.name)
        if index and name then
            BG.OnNode(name, index)
            if BG.HELD[index] == "A" then a = a + 1 elseif BG.HELD[index] == "H" then h = h + 1 end
        end
    end
    held.A, held.H = a, h
    BG.OnScore()
end

function BG.OnWidget(id)
    if map and id == map.resources then return BG.OnScore() end
    if not BG.FLAG_WIDGET[id] then return end
    local n = BG.FlagCount(id)
    if not n then return end
    if flagCount[id] and n > flagCount[id] then BG.Run("flags", Now() + BG.FLAG, BG.FLAG, "Flaggen kommen zurück") end
    flagCount[id] = n
end

function BG.OnStart(kind, left, total)
    local T = _G.Enum and _G.Enum.StartTimerType
    if T and T.PvPBeginTimer ~= nil and K.Plain(kind) ~= T.PvPBeginTimer then return end
    left, total = Num(left), Num(total)
    if not left or left <= 0 then return BG.Stop("start") end
    BG.Run("start", Now() + left, math.max(total or left, left), "Der Kampf beginnt")
end

local BG_EVENTS = { "START_TIMER", "STOP_TIMER_OF_TYPE", "AREA_SPIRIT_HEALER_IN_RANGE", "AREA_SPIRIT_HEALER_OUT_OF_RANGE",
                    "PLAYER_UNGHOST", "PLAYER_ALIVE", "UPDATE_UI_WIDGET", "AREA_POIS_UPDATED" }
local ev = CreateFrame("Frame")
function BG.OnZone()
    local ok, _, kind, _, _, _, _, _, id = pcall(_G.GetInstanceInfo or function() end)
    inside = ok and K.Plain(kind) == "pvp"
    mapID = inside and Num(id) or nil
    map = mapID and BG.MAPS[mapID] or nil
    for _, t in ipairs({ flagCount, nodes, rate, score.A, score.H }) do for k in pairs(t) do t[k] = nil end end
    held.A, held.H = 0, 0
    BG.StopAll(true)
    for _, e in ipairs(BG_EVENTS) do pcall(inside and ev.RegisterEvent or ev.UnregisterEvent, ev, e) end
    if not inside then return end
    for id2 in pairs(BG.FLAG_WIDGET) do flagCount[id2] = BG.FlagCount(id2) end
    BG.OnPois()
end
ev:SetScript("OnEvent", K.Measured("Schlachtfeldzeiten", function(_, event, a, b, c)
    if event == "UPDATE_BATTLEFIELD_STATUS" then BG.OnQueue()
    elseif event == "PLAYER_ENTERING_WORLD" then BG.OnZone() BG.OnQueue()
    elseif event == "START_TIMER" then BG.OnStart(a, b, c)
    elseif event == "STOP_TIMER_OF_TYPE" then BG.Stop("start")
    elseif event == "AREA_SPIRIT_HEALER_IN_RANGE" then BG.OnSpirit()
    elseif event == "UPDATE_UI_WIDGET" then
        local id = type(a) == "table" and Num(a.widgetID)
        if id then BG.OnWidget(id) end
    elseif event == "AREA_POIS_UPDATED" then BG.OnPois()
    else BG.Stop("rez") end
end))

function BG.BuildFrame()
    if holder then return holder end
    holder = CreateFrame("Frame", "WeintCodexBGTimers", UIParent)
    holder:SetSize(BG.W, 3 * (BG.H + BG.GAP) - BG.GAP)
    local acc = 0
    holder:SetScript("OnUpdate", function(_, el)
        acc = acc + el
        if acc < 0.1 then return end
        acc = 0
        if _G.next(live) then BG.Tick() end
    end)
    holder.WCShowForUnlock = function(_, on)
        if on then
            BG.Run("demo1", Now() + 24, 30, "Geistheiler", C.success or C.accent)
            BG.Run("demo2", Now() + 48, 60, "Mine")
        else BG.Stop("demo1") BG.Stop("demo2") end
    end
    K.RegisterMover(holder, "bgtimers", "Zeiten im Schlachtfeld", K.Layout("bgtimers"))
    BG.frame = holder
    return holder
end
function BG.Apply()
    local on = Opt("bgTimers")
    if not on and not holder then return end
    BG.BuildFrame()
    holder:SetShown(on)
    if K.SetMoverEnabled then K.SetMoverEnabled("bgtimers", on) end
    for _, e in ipairs({ "UPDATE_BATTLEFIELD_STATUS", "PLAYER_ENTERING_WORLD" }) do pcall(on and ev.RegisterEvent or ev.UnregisterEvent, ev, e) end
    if on then BG.OnZone() BG.OnQueue()
    else
        for _, e in ipairs(BG_EVENTS) do pcall(ev.UnregisterEvent, ev, e) end
        BG.StopAll()
    end
end

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(BG.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    for _, page in ipairs(mod.pages) do
        if page.key == "pvp" then
            local build = page.build
            page.build = function(B)
                build(B)
                local function off() return not K.Get(KEY, "bgTimers") end
                B:Section("Zeiten im Schlachtfeld", "Leisten für den Geistheiler, die Rückkehr der Flaggen, den Beginn und die Zeit zum Beitreten.")
                B:Row({ type = "toggle", label = "Zeiten als Leisten zeigen", key = "bgTimers", feature = true },
                      { type = "toggle", label = "Eroberungen", key = "bgTimerGoal", disabled = off,
                        description = "Wie lange eine Eroberung dauert, misst WeintCodex beim ersten Mal – ab dann läuft die Leiste." })
                B:Row({ type = "toggle", label = "Voraussichtlicher Sieger", key = "bgTimerWin", disabled = off,
                        description = "Arathibecken: hochgerechnet aus dem Punktestand." },
                      { type = "empty" })
            end
        end
    end
end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or BG.DEFAULTS[sub] ~= nil))) then BG.Apply() end
end)
WeintCodex.Hold("ui/bgtimers.lua", function() return { live = live, nodes = nodes } end)
