--------------------------------------------------
-- WeintCodex :: Oberflaeche - Reichen meine DoTs? (Haken/Kreuz an der Plakette)
--------------------------------------------------
-- Wunsch des Besitzers (1.8.0.0): "Does it die" - toeten die eigenen
-- DoTs das Ziel, wenn man nichts mehr tut?
--
-- 1.0.16.0: Die STERBEZEIT ist raus (Besitzer: "Sterbezeit kannst du
-- rausnehmen"). Gemessen auf Priester und Jaeger: das Leben von Gegnern
-- ist im Kampf geheim ("0 Lebensstaende, 30 geheim") - Lua darf damit
-- nicht rechnen, eine Zeit ueber den Verlauf geht nicht.
--
-- DAS URTEIL OHNE RECHNEN (Verhalten wie DoesItDie, MIT, eigener Code):
-- eine Statusleiste darf ein geheimes Maximum bekommen. Maximum = Leben
-- des Ziels (geheim), Wert = Restschaden der eigenen DoTs (offen). Nur
-- bei Wert >= Leben reicht die Fuellung bis ans rechte Ende. Am Ende der
-- Fuellung haengt ein Haken mit eigenem Grund; ein Fenster so gross wie
-- ein Symbol zeigt nur das rechte Ende der sehr langen Leiste. Darunter
-- liegt das Kreuz: reicht es, deckt der Haken das Kreuz zu - sonst steht
-- das Kreuz. Lua erfaehrt das Urteil nie, nur der Spieler sieht es.
-- Keine Markierung am Gegner (Besitzer: "als Gruppenfuehrer ... fatal"),
-- nichts gesendet, nur auf dem eigenen Bildschirm.
--
-- DER RESTSCHADEN. Ohne Kampflog: das eigene Wirken
-- (UNIT_SPELLCAST_SUCCEEDED) und die Beschreibung des Zaubers.
-- 1.0.16.0 (Bericht: "0 DoTs gewirkt" mit Schlangenbiss): der Leser kannte
-- nur "im Verlauf von 18 Sek. 66 ...schaden"; deutsch steht oft
-- "15 Sek. lang 40 Punkt(e) Naturschaden" - jetzt beide Stellungen, auch
-- "ueber N Sek.". Beschreibungen werden ausserhalb des Kampfes aus dem
-- Zauberbuch vorgelesen (im Kampf koennen sie geheim sein).
-- Restschaden = Gesamtschaden x Restzeit / Dauer. Ohne Kritische und
-- ohne Talente: eine Schaetzung, so steht es in der Einstellung.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UITimeToDie = {}

local TD = WeintCodex.UITimeToDie
local K = WeintCodex.UIKit

TD.BAR_LEN = 2000    -- Leiste = so viele Symbolbreiten (ab 99,95 % schiebt sich der Haken herein)
TD.ICON    = 14      -- Symbolgroesse in Bildpunkten (skaliert mit der Schrift)
TD.CHECK   = "Interface\\RaidFrame\\ReadyCheck-Ready"
TD.CROSS   = "Interface\\RaidFrame\\ReadyCheck-NotReady"
TD.stats = { dots = 0, unknownSpell = 0, read = 0, shown = 0, failed = 0 }

-- guid -> { [spellId] = Ablauf }
local dots = {}
-- spellId -> { total, dur } | false (kein DoT laut Beschreibung)
local spellCache = {}
local channeled = {}

local function Now() return K.Plain(_G.GetTime and _G.GetTime()) or 0 end

--------------------------------------------------
-- Beschreibung lesen
--------------------------------------------------

local function Num(s)
    if not s then return nil end
    -- Tausender: "1.200" (de) bzw. "1,200" (en); Dauer "1,5" gibt es bei DoTs nicht.
    return tonumber((s:gsub("[%.,]", "")))
end

-- Liest Gesamtschaden und Dauer aus der Beschreibung des Clients. Der
-- letzte passende Satzteil gewinnt (Feuerbrand: erst Direkt-, dann DoT-Schaden).
TD.DE_BEFORE = {   -- Dauer vor dem Betrag
    "[Ii]m Verlauf von (%d+) Sek%a*%.?",
    "(%d+) Sek%a*%.? lang",
    "[Üü]ber (%d+) Sek%a*%.?",
}
TD.DE_AFTER = {    -- Betrag vor der Dauer
    "(%d[%d%.]*)%s+[^%d\n]-[Ss]chaden%s+im Verlauf von (%d+) Sek",
    "(%d[%d%.]*)%s+[^%d\n]-[Ss]chaden%s+über (%d+) Sek",
}
function TD.ParseDot(desc)
    if type(desc) ~= "string" or desc == "" then return nil end
    local bestAt, total, dur
    for _, pat in ipairs(TD.DE_AFTER) do
        for at, amount, secs in desc:gmatch("()" .. pat) do
            if not bestAt or at > bestAt then bestAt, total, dur = at, Num(amount), tonumber(secs) end
        end
    end
    for _, pat in ipairs(TD.DE_BEFORE) do
        for at, secs, e in desc:gmatch("()" .. pat .. "()") do
            -- Der Betrag direkt danach: "… 40 Punkt(e) Schattenschaden", "… weitere 12 Arkanschaden",
            -- "… lang bluten und fügt damit 15 Punkt(e) Schaden zu" - nur bis zum Satzende.
            local rest = desc:sub(e)
            local cut = rest:find("%.%s") or rest:find("%.$")
            if cut then rest = rest:sub(1, cut) end
            local amount = rest:match("(%d[%d%.]*)%s+[^%d]-[Ss]chaden")
            if amount and (not bestAt or at > bestAt) then bestAt, total, dur = at, Num(amount), tonumber(secs) end
        end
    end
    -- en: "66 Shadow damage over 18 sec"
    for at, amount, secs in desc:gmatch("()(%d[%d,]*)%s+[%a ]-damage over (%d+) sec") do
        if not bestAt or at > bestAt then bestAt, total, dur = at, Num(amount), tonumber(secs) end
    end
    if total and dur and total > 0 and dur > 0 then return total, dur end
    return nil
end

local function DotOf(id)
    local c = spellCache[id]
    if c ~= nil then return c end
    local cs = _G.C_Spell
    if not (cs and cs.GetSpellDescription) then return false end
    local ok, desc = pcall(cs.GetSpellDescription, id)
    desc = ok and K.Plain(desc) or nil
    -- Noch nicht geladen oder geheim: nicht als "kein DoT" merken.
    if type(desc) ~= "string" or desc == "" then return false end
    local total, dur = TD.ParseDot(desc)
    c = (total and dur) and { total = total, dur = dur } or false
    spellCache[id] = c
    TD.stats.read = TD.stats.read + 1
    return c
end
TD.DotOf = DotOf

-- Ausserhalb des Kampfes alle Zauber des Zauberbuchs einmal lesen.
function TD.Preload()
    if K.Bool(_G.InCombatLockdown and _G.InCombatLockdown(), true) then return 0 end
    local sb, bank = _G.C_SpellBook, _G.Enum and _G.Enum.SpellBookSpellBank and _G.Enum.SpellBookSpellBank.Player
    if not (sb and sb.GetNumSpellBookSkillLines and sb.GetSpellBookSkillLineInfo and sb.GetSpellBookItemInfo) then return 0 end
    local n = 0
    local okN, lines = pcall(sb.GetNumSpellBookSkillLines)
    for li = 1, (okN and K.Plain(lines) or 0) do
        local okL, info = pcall(sb.GetSpellBookSkillLineInfo, li)
        local off = okL and type(info) == "table" and K.Plain(info.itemIndexOffset)
        local cnt = okL and type(info) == "table" and K.Plain(info.numSpellBookItems)
        if type(off) == "number" and type(cnt) == "number" then
            for idx = off + 1, off + cnt do
                local okI, it = pcall(sb.GetSpellBookItemInfo, idx, bank)
                local id = okI and type(it) == "table" and K.Plain(it.spellID)
                if type(id) == "number" and spellCache[id] == nil then DotOf(id) n = n + 1 end
            end
        end
    end
    return n
end

--------------------------------------------------
-- Eigene DoTs
--------------------------------------------------

-- Schluessel des Ziels: GUID, in Instanzen notfalls "target" (GUID geheim).
local function TargetKey()
    local g = _G.UnitGUID and _G.UnitGUID("target")
    if type(g) == "string" and not K.IsSecret(g) then return g end
    if K.Bool(_G.UnitExists and _G.UnitExists("target"), true) then return "target" end
    return nil
end

function TD.OnCast(id)
    id = K.Plain(id)
    if type(id) ~= "number" or channeled[id] then return end
    local d = DotOf(id)
    if not d then
        if spellCache[id] == nil then TD.stats.unknownSpell = TD.stats.unknownSpell + 1 end
        return
    end
    -- Nur ein klares "nein" haelt auf; geheim zaehlt als ja.
    if not K.Bool(_G.UnitCanAttack and _G.UnitCanAttack("player", "target"), true) then return end
    local key = TargetKey()
    if not key then return end
    local list = dots[key]
    if not list then list = {} dots[key] = list end
    list[id] = Now() + d.dur
    TD.stats.dots = TD.stats.dots + 1
end

-- Restschaden der eigenen DoTs auf `key`, oder nil ohne laufenden DoT.
function TD.DotRemaining(key, now)
    local list = key and dots[key]
    if not list then return nil end
    local sum, any = 0, false
    for id, expires in pairs(list) do
        local left = expires - now
        local d = spellCache[id]
        if left <= 0 or not d then
            list[id] = nil
        else
            any = true
            sum = sum + d.total * math.min(left, d.dur) / d.dur
        end
    end
    if not any then dots[key] = nil return nil end
    return sum
end

--------------------------------------------------
-- Haken / Kreuz
--------------------------------------------------

local shown = {}   -- p -> true, solange ein Symbol steht (Takt zieht nach)
local wins = {}    -- p -> Fenster mit Haken/Kreuz (Plaketten werden wiederverwendet)
TD.wins = wins

-- Einmal je Plakette angelegt, neben dem Platz der frueheren Sterbezeit.
function TD.Ensure(p)
    if wins[p] then return wins[p] end
    local w = CreateFrame("Frame", nil, p)
    w:SetSize(TD.ICON, TD.ICON)
    w:SetPoint("LEFT", p.ttd, "LEFT", 0, 0)
    if w.SetClipsChildren then w:SetClipsChildren(true) end
    w.cross = w:CreateTexture(nil, "ARTWORK")
    w.cross:SetTexture(TD.CROSS)
    w.cross:SetAllPoints(w)
    local bar = CreateFrame("StatusBar", nil, w)
    bar:SetSize(TD.ICON * TD.BAR_LEN, TD.ICON)
    bar:SetPoint("RIGHT", w, "RIGHT", 0, 0)
    bar:SetStatusBarTexture("Interface\\AddOns\\WeintCodex\\media\\ui\\bar")
    bar:SetStatusBarColor(0, 0, 0, 0)
    local fill = bar:GetStatusBarTexture()
    local bg = WeintCodex.Colors.bgDark
    w.cover = bar:CreateTexture(nil, "OVERLAY", nil, 1)
    w.cover:SetColorTexture(bg[1], bg[2], bg[3], 1)
    w.cover:SetSize(TD.ICON, TD.ICON)
    if fill then w.cover:SetPoint("RIGHT", fill, "RIGHT", 0, 0) end
    w.check = bar:CreateTexture(nil, "OVERLAY", nil, 2)
    w.check:SetTexture(TD.CHECK)
    w.check:SetAllPoints(w.cover)
    w.bar = bar
    w:Hide()
    wins[p] = w
    return w
end

function TD.Size(p, size)
    local w = wins[p]
    if not w or type(size) ~= "number" then return end
    w:SetSize(size, size)
    w.bar:SetSize(size * TD.BAR_LEN, size)
    w.cover:SetSize(size, size)
end

local function Hide(p)
    if wins[p] then wins[p]:Hide() end
    if p.ttd then p.ttd:Hide() end
    shown[p] = nil
end

-- Leiste setzen: Maximum geheim erlaubt, Wert offen. false bei Fehler.
local function Draw(p, now)
    local key = p._dotKey
    local rest = key and TD.DotRemaining(key, now)
    if not rest then Hide(p) return end
    local w = TD.Ensure(p)
    local hp = _G.UnitHealth and _G.UnitHealth(p.unit)
    local ok = pcall(w.bar.SetMinMaxValues, w.bar, 0, hp)
    ok = ok and pcall(w.bar.SetValue, w.bar, rest)
    if not ok then TD.stats.failed = TD.stats.failed + 1 Hide(p) return end
    if not w:IsShown() then TD.stats.shown = TD.stats.shown + 1 end
    w:Show()
    shown[p] = true
end

--------------------------------------------------
-- Restschaden auf dem Lebensbalken (1.1.53.0)
--------------------------------------------------
-- Ein heller Abschnitt am Ende des Lebens: so viel nehmen die laufenden
-- eigenen DoTs noch. Gerechnet wird nichts: eine zweite Leiste, so breit
-- wie der Lebensbalken, Maximum = hoechstes Leben (darf geheim sein), Wert
-- = Restschaden (offen), von rechts gefuellt, ihr rechtes Ende haengt an
-- der Kante der Lebensfuellung. Reichen die DoTs, liegt der Abschnitt ueber
-- dem ganzen Leben; was links hinausragt, schneidet die Klammer ab.
local rests = setmetatable({}, { __mode = "k" })   -- Lebensbalken -> Markierung
TD.rests = rests
function TD.EnsureRest(health)
    local m = rests[health]
    if m then return m end
    local fill = health.GetStatusBarTexture and health:GetStatusBarTexture()
    if not fill then return nil end
    local G = WeintCodex.GameColors
    m = CreateFrame("Frame", nil, health)
    m:SetAllPoints(health)
    m:SetFrameLevel((K.Plain(health:GetFrameLevel()) or 1) + 1)
    if m.SetClipsChildren then pcall(m.SetClipsChildren, m, true) end
    local bar = CreateFrame("StatusBar", nil, m)
    bar:SetStatusBarTexture("Interface\\AddOns\\WeintCodex\\media\\ui\\bar")
    bar:SetStatusBarColor(G.dotRest[1], G.dotRest[2], G.dotRest[3], G.dotRest[4])
    bar:SetReverseFill(true)
    bar:SetPoint("TOPRIGHT", fill, "TOPRIGHT", 0, 0)
    bar:SetPoint("BOTTOMRIGHT", fill, "BOTTOMRIGHT", 0, 0)
    bar:SetWidth(100)
    local edge = bar:CreateTexture(nil, "OVERLAY")
    edge:SetColorTexture(G.dotRestEdge[1], G.dotRestEdge[2], G.dotRestEdge[3], G.dotRestEdge[4])
    edge:SetWidth(1)
    local own = bar:GetStatusBarTexture()
    if own then
        edge:SetPoint("TOPLEFT", own, "TOPLEFT", 0, 0)
        edge:SetPoint("BOTTOMLEFT", own, "BOTTOMLEFT", 0, 0)
    end
    m.bar, m.edge, m._unit, m._key = bar, edge, false, false
    m:Hide()
    rests[health] = m
    return m
end

function TD.HideRest(health)
    local m = rests[health]
    if m then m:Hide() m._key = false end
end

local function DrawRest(health, m, now)
    local rest = m._key and TD.DotRemaining(m._key, now)
    -- Kein DoT: weg, aber das Ziel bleibt gemerkt - der Takt zeigt den
    -- naechsten, auch wenn sich das Leben noch nicht geaendert hat.
    if not rest then m:Hide() return false end
    local w = K.Plain(health:GetWidth())
    if type(w) == "number" and w > 0 then m.bar:SetWidth(w) end
    local max = _G.UnitHealthMax and _G.UnitHealthMax(m._unit)
    local ok = pcall(m.bar.SetMinMaxValues, m.bar, 0, max)
    ok = ok and pcall(m.bar.SetValue, m.bar, rest)
    if not ok then TD.stats.failed = TD.stats.failed + 1 TD.HideRest(health) return false end
    if not m:IsShown() then TD.stats.rest = (TD.stats.rest or 0) + 1 end
    m:Show()
    return true
end

-- key wie TargetKey: GUID oder "target". nil = nichts zeigen.
function TD.ShowRest(health, unit, key)
    if not (health and unit and key) then if health then TD.HideRest(health) end return false end
    local m = TD.EnsureRest(health)
    if not m then return false end
    m._unit, m._key = unit, key
    return DrawRest(health, m, Now())
end

-- Eigener Zielrahmen (ui/unitframes.lua).
function TD.TargetRest(health, on)
    if not on or not K.Bool(_G.UnitCanAttack and _G.UnitCanAttack("player", "target"), true) then TD.HideRest(health) return false end
    return TD.ShowRest(health, "target", TargetKey())
end

-- Aus ui/nameplates.lua: bei jedem UNIT_HEALTH und Zielwechsel.
function TD.Update(p, S)
    TD.UpdateIcon(p, S)
    if not p.health then return end
    local on = S.ttdBar and not p._friendly and p.unit and (not S.ttdTargetOnly or p._isTarget == true)
    if not on then TD.HideRest(p.health) return end
    local g = _G.UnitGUID and _G.UnitGUID(p.unit)
    local key = type(g) == "string" and not K.IsSecret(g) and g or (p._isTarget == true and "target") or nil
    TD.ShowRest(p.health, p.unit, key)
end

function TD.UpdateIcon(p, S)
    if not p.ttd then return end
    if not S.ttdDots or p._friendly or not p.unit
        or (S.ttdTargetOnly and p._isTarget ~= true) then
        Hide(p) return
    end
    local g = _G.UnitGUID and _G.UnitGUID(p.unit)
    if type(g) == "string" and not K.IsSecret(g) then
        p._dotKey = g
    elseif p._isTarget == true then
        p._dotKey = "target"
    else
        p._dotKey = nil
    end
    Draw(p, Now())
end

-- Takt: der Restschaden sinkt, die Leiste zieht nach.
function TD.Tick()
    local now = Now()
    for p in pairs(shown) do
        if p.unit and wins[p] and wins[p]:IsShown() then Draw(p, now) else shown[p] = nil end
    end
    for health, m in pairs(rests) do
        if m._key then DrawRest(health, m, now) end
    end
end

function TD.Reset()
    wipe(dots) wipe(shown)
    for health in pairs(rests) do TD.HideRest(health) end
end

local frame = CreateFrame("Frame")
local function Listen(name) pcall(frame.RegisterEvent, frame, name) end
frame:SetScript("OnEvent", WeintCodex.Measured("Reichen meine DoTs", function(_, event, unit, _, spellId)
    if event == "PLAYER_REGEN_ENABLED" then
        local now = Now()
        for g in pairs(dots) do TD.DotRemaining(g, now) end
        dots.target = nil
        TD.Preload()
        return
    elseif event == "PLAYER_ENTERING_WORLD" or event == "SPELLS_CHANGED" then
        TD.Preload()
        return
    elseif event == "PLAYER_TARGET_CHANGED" then
        dots.target = nil   -- ohne GUID gehoert "target" nur zum alten Ziel
        return
    end
    if unit ~= "player" then return end
    if event == "UNIT_SPELLCAST_CHANNEL_START" then
        spellId = K.Plain(spellId)
        if type(spellId) == "number" then channeled[spellId] = true end
    else
        TD.OnCast(spellId)
    end
end))
Listen("UNIT_SPELLCAST_SUCCEEDED")
Listen("UNIT_SPELLCAST_CHANNEL_START")
Listen("PLAYER_REGEN_ENABLED")
Listen("PLAYER_ENTERING_WORLD")
Listen("SPELLS_CHANGED")
Listen("PLAYER_TARGET_CHANGED")

if _G.C_Timer and _G.C_Timer.NewTicker then
    TD.ticker = _G.C_Timer.NewTicker(0.5, TD.Tick)
end

-- Fuer /wcui pruefen.
function TD.Report()
    local s = TD.stats
    local known = 0
    for _, c in pairs(spellCache) do if c then known = known + 1 end end
    return string.format("Reichen meine DoTs: %d DoTs gewirkt · %d Zauber gelesen, davon %d DoTs · Symbol gezeigt %d× · Balken markiert %d× · Fehler %d",
        s.dots, s.read, known, s.shown, s.rest or 0, s.failed)
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/timetodie.lua", function() return { dots = dots, spellCache = spellCache, channeled = channeled, shown = shown, wins = wins } end)
