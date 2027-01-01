--------------------------------------------------
-- WeintCodex :: Bosskaempfe - Timer und Warnungen (Komfort, 1.10.0.0)
--------------------------------------------------
-- Wunsch des Besitzers: "In Codex muss noch sowas wie BigWigs rein." Das
-- Verhalten folgt BigWigs, der Code ist eigener - BigWigs ist "All Rights
-- Reserved". (Fuer Forever bringt BigWigs selbst kein einziges Bossmodul
-- mit; es lebt dort von dem, was das Spiel meldet - genau das nutzt auch
-- dieser Helfer.)
--
-- WAS ES KANN
--   * Pulltimer: /pull 10 (0 bricht ab). Gezaehlt wird ueber den Countdown
--     des Spiels (C_PartyInfo.DoCountdown) - das Spiel zeigt ihn der ganzen
--     Gruppe, WeintCodex sendet dafuer nichts. Die Leiste erscheint auch,
--     wenn jemand anderes den Countdown startet (START_PLAYER_COUNTDOWN).
--   * Pause: /break 5 (Minuten, 0 bricht ab) - nur fuer dich.
--   * Timer anderer Bossmods hoeren: Pull und Pause aus BigWigs (Praefix
--     "BigWigs", "P^Pull^10" / "P^Break^300") und DBM ("D5", "PT"/"BT").
--     Nur zuhoeren, nie senden.
--   * Kampftimer: ENCOUNTER_START bis ENCOUNTER_END, dazu am Ende "besiegt
--     in 3:12" mit der eigenen Bestzeit je Boss und Schwierigkeit
--     (SavedData.bossTimes) oder "Wipe nach 1:47".
--   * Faehigkeiten des Bosses als Leisten aus der Zeitleiste des Spiels
--     (ENCOUNTER_TIMELINE_EVENT_ADDED/REMOVED) und Warnungen des Spiels
--     gross in der Mitte (ENCOUNTER_WARNING).
--   * Toene je Anlass (1.10.3.0, Wunsch: "welche Toene kann ich wann wo
--     einstellen"): Pull zu Ende, Pause zu Ende, kurz vor einer Faehigkeit
--     (Vorwarnung 2-5 s), Warnung des Spiels, Sieg, Wipe - jeder aus der
--     Liste von "Raus da!" (FA.SOUNDS, mit Memes und eigenen Toenen der
--     Companion) oder "Kein Ton"; dazu "Wo" und der Lautstaerke-Kanal.
--     Ein Probekampf spielt alles einmal ab.
--
-- WAS ES NICHT KANN, mit Absicht
--   * Taktiken je Boss, eigene Warnungen "lauf raus" - fuer keinen Kampf in
--     Forever gibt es eine Quelle (CLAUDE.md, Rollen). Gezeigt wird nur, was
--     das Spiel selbst meldet.
--   * Ob Forever die Zeitleiste und die Warnungen ueberhaupt schickt, ist
--     NICHT gemessen. /wcui prüfen zaehlt, was ankam (BM.stats). Ist eine
--     Dauer geheim, entsteht keine Leiste - eine geratene Zeit waere
--     schlimmer als keine.
--------------------------------------------------

local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

WeintCodex.UIBossMod = {}
local BM = WeintCodex.UIBossMod

BM.DEFAULTS = {
    bossPull     = true,    -- Pull-/Pausenleiste und /pull, /break
    bossListen   = true,    -- Timer aus BigWigs und DBM hoeren
    bossFight    = true,    -- Kampftimer und Bestzeit
    bossTimeline = true,    -- Faehigkeiten aus der Zeitleiste des Spiels
    bossWarnings = true,    -- Warnungen des Spiels gross in der Mitte (das Spiel zeigt eigene)
    bossGameWarnOff = false, -- 1.0.8.0: die eigene Anzeige des Spiels dafuer aus (wie BigWigs)
    bossSound    = true,    -- Hauptschalter fuer alle Toene unten
    -- Toene je Anlass (1.10.3.0): Schluessel aus FA.SOUNDS oder "none".
    -- Ab Werk wie vorher: Pull-Ende mit Bereitschaftscheck, sonst still -
    -- das Spiel hat fuer seine Warnungen eigene Toene.
    bossSndPull  = "ready",
    bossSndBreak = "alarm2",
    bossSndSoon  = "none",
    bossSndWarn  = "none",
    bossSndKill  = "none",
    bossSndWipe  = "none",
    bossSndCast  = "none",  -- 1.10.6.0: ein Boss beginnt zu zaubern
    bossCasts    = true,    -- 1.10.6.0: Zauber der Bosse als Leisten
    bossCount    = "important", -- 1.10.14.0: laut von 5 herunterzaehlen: off | important | all
    bossLearn    = true,    -- 1.10.8.0: Zeiten aus eigenen Kaempfen lernen
    bossEffects  = true,    -- 1.0.6.11: Wirkung einer Faehigkeit nennen (Furcht, Rueckstoss ...)
    bossSoonSecs = 3,       -- Vorwarnung: so viele Sekunden vor der Faehigkeit
    bossWhere    = "all",   -- all | group | instance (wie bei "Raus da!")
    bossChannel  = "Master",
    -- Aussehen der Leisten (1.10.4.0, "so wie DBM oder BigWigs").
    bossBarW     = 240,     -- Breite
    bossBarH     = 20,      -- Hoehe
    bossFont     = 11,      -- Schriftgroesse
    bossMax      = 8,       -- hoechstens so viele Leisten
    bossGrow     = "down",  -- down | up
    bossIcon     = "left",  -- left | right | none
    bossFill     = "drain", -- drain (leert sich) | fill (fuellt sich)
    bossEmph     = true,    -- was gleich dran ist, gross am zweiten Anker
    bossEmphSecs = 5,       -- ab so vielen Sekunden Rest
    bossWarnSize = 24,      -- Schrift der grossen Warnung
    bossWarnTime = 4,       -- so lange steht sie (s)
    bossTrack    = false,   -- 1.10.6.0: Zeitleiste von oben nach unten
    bossTrackSecs = 30,     -- 15 | 30 | 60 s im Blick
    bossTrackH   = 300,     -- Hoehe der Zeitleiste
}

-- Die Anlaesse, in der Reihenfolge der Seite.
BM.SOUND_EVENTS = { "Pull", "Break", "Soon", "Cast", "Warn", "Kill", "Wipe" }

BM.MAX_ROWS, BM.EMPH_ROWS, BM.GAP = 10, 4, 3
BM.QUEUE_MAX = 30   -- 1.0.8.0: hoechstens so lange "jetzt" fuer eine verzoegerte Faehigkeit (s)
BM.OVERDUE = 3      -- so lange steht eine gemessene Faehigkeit auf "jetzt"
BM.EMPH_SCALE = 1.5
BM.stats = { timeline = 0, secret = 0, warnings = 0, encounters = 0, countdowns = 0, heard = 0,
    casts = 0, castSecret = 0, emotes = 0, engaged = 0 }

local next = _G.next
local function Plain(v) return K.Plain(v) end
local function Now() return (_G.GetTime and Plain(_G.GetTime())) or 0 end
local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, k) and true or false end
BM.Opt = Opt

-- Wo die Toene gelten - dieselbe Regel wie bei "Raus da!".
function BM.Here()
    local where = K.Get(KEY, "bossWhere")
    if where == "group" then
        return K.Bool(_G.IsInGroup and _G.IsInGroup(), false) or K.Bool(_G.IsInRaid and _G.IsInRaid(), false)
    elseif where == "instance" then
        if not _G.IsInInstance then return false end
        local _, kind = _G.IsInInstance()
        kind = Plain(kind)
        return type(kind) == "string" and kind ~= "none"
    end
    return true
end

-- Ton fuer einen Anlass. Ein langer Ton (Meme) wird nicht vom naechsten
-- ueberspielt: bis er zu Ende ist, bleibt jeder weitere still.
BM.busyUntil = 0
function BM.Sound(event, force, key)
    if not force and (not Opt("bossSound") or not BM.Here()) then return nil end
    -- key: eigener Ton einer Faehigkeit (Seite "Bosse"); sonst der des Anlasses.
    if type(key) ~= "string" or key == "" then key = K.Get(KEY, "bossSnd" .. event) end
    if key == "none" or type(key) ~= "string" then return nil end
    local FA = WeintCodex.UIFireAlarm
    if not (FA and FA.PlayKey) then return nil end
    FA.MergeCustom()
    if not FA.SOUNDS[key] then key = BM.DEFAULTS["bossSnd" .. event] end
    if key == "none" or not FA.SOUNDS[key] then return nil end
    local now = Now()
    if not force and now < BM.busyUntil then return nil end
    local len = FA.PlayKey(key, K.Get(KEY, "bossChannel") or "Master")
    if not len then return nil end
    BM.busyUntil = now + math.max(len, 0.3)
    return key
end

local function Say(text)
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. text)
end

function BM.Format(sec)
    sec = math.max(0, sec)
    if sec < 10 then return string.format("%.1f", sec) end
    sec = math.floor(sec + 0.5)
    if sec >= 60 then return string.format("%d:%02d", math.floor(sec / 60), sec % 60) end
    return tostring(sec)
end

--------------------------------------------------
-- Timer: eine Liste, nach Restzeit sortiert
--------------------------------------------------
-- timer = { key, label, icon, start, ends (nil = zaehlt hoch), color }

local timers = {}
BM.timers = timers

function BM.Start(key, label, duration, icon, color)
    local t = timers[key] or {}
    t.key, t.label, t.icon, t.color = key, label, icon, color
    t.onEnd, t.soon, t.warned, t.demo, t.emph, t.forceEmph = nil, nil, nil, nil, nil, nil
    t.hold, t.total = nil, nil
    t.gap, t.overAt, t.soonSecs, t.learned, t.sound = nil, nil, nil, nil, nil
    t.count, t.lastCount, t.queue = nil, nil, nil
    t.nexts, t.nextLabels, t.seqJ = nil, nil, nil
    t._v = (t._v or 0) + 1
    t.start = Now()
    t.ends = duration and (t.start + duration) or nil
    timers[key] = t
    BM.Refresh()
    return t
end

function BM.Stop(key)
    if timers[key] then timers[key] = nil BM.Refresh() end
end

-- Sortiert ohne neue Tabelle je Bild: in eine feste Liste.
local order = {}
local function ByEnd(a, b)
    local ea, eb = a.ends or math.huge, b.ends or math.huge
    if ea ~= eb then return ea < eb end
    return a.key < b.key
end
function BM.Sorted()
    for i = #order, 1, -1 do order[i] = nil end
    for _, t in pairs(timers) do order[#order + 1] = t end
    table.sort(order, ByEnd)
    return order
end

--------------------------------------------------
-- Anzeige
--------------------------------------------------

local frame        -- Hauptanker mit den Leisten
local emph         -- zweiter Anker: was gleich dran ist, groesser (wie BigWigs)
local clock        -- Takt, unabhaengig davon, welcher Anker gerade sichtbar ist
local setupOn = false
local handles = {}   -- Flaechen zum Ziehen beim Einrichten (BM.Setup)
local castStarted = {}  -- Einheit -> Zaubername der laufenden Leiste (BM.CastSucceeded)
local castStartedAt = {} -- Einheit -> Zeit des Starts
local castSpellOf = {}   -- Einheit -> Zauber der laufenden Leiste (Vorhersage danach)
local secretCast = {}    -- Einheit -> Zeit des Starts einer Zauberleiste mit geheimem Namen

local function Num(k, lo, hi)
    local v = tonumber(K.Get(KEY, k)) or BM.DEFAULTS[k]
    return math.max(lo, math.min(hi, v))
end
BM.Num = Num

-- Breite, Hoehe, Schrift, Anzahl - immer in den erlaubten Grenzen.
function BM.Look()
    return Num("bossBarW", 160, 420), Num("bossBarH", 14, 32), Num("bossFont", 9, 16), Num("bossMax", 3, BM.MAX_ROWS)
end

local function NewRow(parent)
    local r = CreateFrame("Frame", nil, parent)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.bar = K.NewBar(r)
    r.bar:SetMinMaxValues(0, 1)
    r.bg = r.bar:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints(r.bar)
    local bg = C.surface2 or { 0.1, 0.1, 0.1, 1 }
    r.bg:SetColorTexture(bg[1], bg[2], bg[3], 0.8)
    r.label = K.NewText(r.bar, 11, "OVERLAY")
    r.label:SetJustifyH("LEFT")
    r.label:SetWordWrap(false)
    r.time = K.NewText(r.bar, 11, "OVERLAY")
    r:Hide()
    return r
end

-- Groesse, Schrift, Symbol und Richtung aus den Einstellungen - jederzeit,
-- auch waehrend Leisten laufen. Die Zeilen stehen nicht fest an ihrem
-- Platz: jede hat einen Ziel-Platz (slot) und gleitet dorthin (BM.Animate).
local function RowY(f, slot) return (slot - 1) * (f._h + BM.GAP) end
local function PlaceRow(r, y)
    local f = r._owner
    r._cy = y
    r:ClearAllPoints()
    if f._up then r:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, y)
    else r:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -y) end
end

local function LayRows(f, count, w, h, font)
    local icon = K.Get(KEY, "bossIcon")
    f._up, f._h = K.Get(KEY, "bossGrow") == "up", h
    f:SetSize(w, count * (h + BM.GAP) - BM.GAP)
    for i, r in ipairs(f.rows) do
        r:SetSize(w, h)
        PlaceRow(r, RowY(f, r._slot or i))
        r.icon:ClearAllPoints()
        r.bar:ClearAllPoints()
        r.icon:SetSize(h, h)
        r._noIcon = icon == "none"
        if icon == "right" then
            r.icon:SetPoint("RIGHT", r, "RIGHT", 0, 0)
            r.bar:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
            r.bar:SetPoint("BOTTOMRIGHT", r.icon, "BOTTOMLEFT", -3, 0)
        elseif icon == "none" then
            r.bar:SetAllPoints(r)
        else
            r.icon:SetPoint("LEFT", r, "LEFT", 0, 0)
            r.bar:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 3, 0)
            r.bar:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
        end
        K.SetFont(r.label, font)
        K.SetFont(r.time, font)
        r.label:ClearAllPoints()
        r.label:SetPoint("LEFT", r.bar, "LEFT", 5, 0)
        r.label:SetPoint("RIGHT", r.bar, "RIGHT", -(font * 3 + 10), 0)
        r.time:ClearAllPoints()
        r.time:SetPoint("RIGHT", r.bar, "RIGHT", -5, 0)
    end
end

--------------------------------------------------
-- Zeitleiste von oben nach unten (1.10.6.0, Wunsch des Besitzers): eine
-- senkrechte Spur, oben "spaeter", unten "jetzt"; jede Leiste mit Dauer
-- wandert als Symbol hinunter, sobald sie im Fenster (15/30/60 s) ist.
--------------------------------------------------

BM.TRACK_N = 12
BM.TRACK_TICKS = { 5, 10, 15, 20, 30, 45, 60 }
local track

local function BuildTrack()
    track = CreateFrame("Frame", "WeintCodexBossTrack", UIParent)
    track:SetFrameStrata("MEDIUM")
    track.line = track:CreateTexture(nil, "BACKGROUND")
    track.line:SetWidth(2)
    local lc = C.border
    track.line:SetColorTexture(lc[1], lc[2], lc[3], 0.9)
    track.now = track:CreateTexture(nil, "ARTWORK")
    track.now:SetHeight(2)
    local nc = C.textMuted
    track.now:SetColorTexture(nc[1], nc[2], nc[3], 0.9)
    track.ticks = {}
    for i, sec in ipairs(BM.TRACK_TICKS) do
        local tk = track:CreateTexture(nil, "BACKGROUND")
        tk:SetSize(8, 1)
        tk:SetColorTexture(lc[1], lc[2], lc[3], 0.9)
        local lbl = K.NewText(track, 9, "OVERLAY")
        lbl:SetTextColor(unpack(C.textFaint or C.textMuted))
        lbl:SetText(tostring(sec))
        track.ticks[i] = { tex = tk, label = lbl, sec = sec }
    end
    track.hint = K.NewText(track, 10, "OVERLAY")
    track.hint:SetPoint("BOTTOMLEFT", track, "BOTTOMRIGHT", 8, 4)
    track.hint:SetWidth(170)
    track.hint:SetJustifyH("LEFT")
    track.hint:SetTextColor(unpack(C.textMuted))
    track.hint:SetText("Noch nichts angekündigt. Was der Boss wirkt, merkt sich WeintCodex für den nächsten Versuch.")
    track.hint:Hide()
    track.marks = {}
    for i = 1, BM.TRACK_N do
        local m = CreateFrame("Frame", nil, track)
        m:SetSize(22, 22)
        m.icon = m:CreateTexture(nil, "ARTWORK")
        m.icon:SetAllPoints(m)
        m.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        m.label = K.NewText(m, 11, "OVERLAY")
        m.label:SetPoint("LEFT", m, "RIGHT", 6, 0)
        m.label:SetJustifyH("LEFT")
        m.label:SetWordWrap(false)
        m.label:SetWidth(170)
        m:Hide()
        track.marks[i] = m
    end
    track.WCShowForUnlock = function(self, on)
        self._unlock = on and true or nil
        BM.Refresh()
    end
    K.RegisterMover(track, "bosstrack", "Bosskämpfe: Zeitleiste", K.Layout("bosstrack"))
    track:Hide()
    BM.track = track
end

function BM.TrackWindow()
    local v = tonumber(K.Get(KEY, "bossTrackSecs"))
    return (v == 15 or v == 30 or v == 60) and v or 30
end

local function LayTrack()
    local h = Num("bossTrackH", 160, 500)
    local win = BM.TrackWindow()
    track:SetSize(26, h)
    track._h, track._win = h, win
    track.line:ClearAllPoints()
    track.line:SetPoint("TOP", track, "TOP", 0, 0)
    track.line:SetPoint("BOTTOM", track, "BOTTOM", 0, 0)
    track.now:ClearAllPoints()
    track.now:SetPoint("BOTTOMLEFT", track, "BOTTOMLEFT", -4, 0)
    track.now:SetPoint("BOTTOMRIGHT", track, "BOTTOMRIGHT", 4, 0)
    for _, tk in ipairs(track.ticks) do
        if tk.sec <= win then
            local y = tk.sec / win * h
            tk.tex:ClearAllPoints()
            tk.tex:SetPoint("CENTER", track, "BOTTOM", 0, y)
            tk.label:ClearAllPoints()
            tk.label:SetPoint("RIGHT", track, "BOTTOMLEFT", -2, y)
            tk.tex:Show() tk.label:Show()
        else
            tk.tex:Hide() tk.label:Hide()
        end
    end
end

-- Je Bild: Symbole an ihre Hoehe. Name und Symbol nur, wenn ein Zeichen
-- einen anderen Timer bekommt.
function BM.TrackFrame(now)
    if not track or not track:IsShown() then return end
    local h, win = track._h, track._win
    local n = 0
    for i = 1, #order do
        local t = order[i]
        if n >= BM.TRACK_N then break end
        -- Gemessene Faehigkeiten mit Abstand: auch die folgenden Einsaetze.
        local k = 0
        while t.ends and not t.noTrack and n < BM.TRACK_N do
            local left
            if k > 0 and t.nexts then
                -- 1.10.17.0: Ablauf aus einem frueheren Kampf (BM.SeqPlan).
                local at = t.nexts[k]
                if not at then break end
                left = at - now
            else
                left = (t.hold or math.max(0, t.ends - now)) + k * (t.gap or 0)
            end
            if left > win or (k > 0 and not t.gap and not t.nexts) then break end
            if left >= 0 then
                n = n + 1
                local m = track.marks[n]
                if m._timer ~= t or m._k ~= k or m._v ~= t._v then
                    m._timer, m._k, m._v = t, k, t._v
                    m.label:SetText(k > 0 and t.nextLabels and t.nextLabels[k] or t.label)
                    if t.icon then
                        m.icon:SetTexture(t.icon)
                        m.icon:SetVertexColor(1, 1, 1, 1)
                    else
                        m.icon:SetColorTexture(1, 1, 1, 1)
                        local c = C[t.color or "accent"] or C.accent
                        m.icon:SetVertexColor(c[1], c[2], c[3], 1)
                    end
                    m:Show()
                end
                m:ClearAllPoints()
                m:SetPoint("CENTER", track, "BOTTOM", 0, left / win * h)
                m:SetAlpha(k == 0 and 1 or 0.55)
            end
            k = k + 1
        end
    end
    for i = n + 1, BM.TRACK_N do
        local m = track.marks[i]
        if m._timer then m._timer = nil m:Hide() end
    end
end
-- Nichts laeuft mehr: kein Zeichen bleibt stehen.
local function ClearTrack()
    for i = 1, BM.TRACK_N do
        local m = track.marks[i]
        if m._timer then m._timer = nil m:Hide() end
    end
end

-- Was neben der leeren Zeitleiste steht (1.1.30.0): warum nichts kommt.
function BM.HintText()
    local f = BM.fight
    if not f then return "" end
    if f._timerNone then
        return "Keine festen Zeiten bei diesem Boss" .. (type(f._timerNone) == "number"
            and (" – gemessen in " .. f._timerNone .. " Kämpfen.") or ".")
    end
    if (f._pred or 0) > 0 then return "Im Moment steht nichts an." end
    return "Noch nichts angekündigt. Was der Boss wirkt, merkt sich WeintCodex für den nächsten Versuch."
end

function BM.ApplyLook()
    if not frame then return end
    local w, h, font, max = BM.Look()
    LayRows(frame, max, w, h, font)
    LayRows(emph, BM.EMPH_ROWS, math.floor(w * 1.25 + 0.5), math.floor(h * BM.EMPH_SCALE + 0.5), math.floor(font * 1.3 + 0.5))
    local size = Num("bossWarnSize", 16, 40)
    K.SetFont(frame.warn.text, size)
    frame.warn:SetSize(700, size + 16)
    LayTrack()
    for _, m in ipairs(track.marks) do m._timer = nil end
    BM.Refresh()
end

local function ColorOf(name)
    local c = C[name or "accent"] or C.accent
    return c[1], c[2], c[3]
end

-- Der Takt (1.10.6.0: jedes Bild, nicht mehr zehnmal je Sekunde - das
-- ruckelte). Leisten und Zeitleiste bewegen sich jedes Bild, die Zahl
-- daneben wird alle 0,1 s neu geschrieben (Zeichenketten kosten). Werte
-- einmal je Takt gelesen, keine Tabelle und keine Funktion je Bild
-- (CLAUDE.md, "Anything that runs repeatedly").
local tNow, tText, tFill, tEmphOn, tEmphSecs, tSoonSecs, tDone, tRelayout, tSeqMiss
local function TickRow(r)
    local t = r._timer
    if not t or not r:IsShown() then return end
    if not t.ends then
        r.bar:SetValue(1)
        if tText then r.time:SetText(BM.Format(tNow - t.start)) end
        return
    end
    -- Angehalten (Zeitleiste des Spiels, Zustand "pausiert"): die Restzeit
    -- steht, die Leiste laeuft nicht ab.
    if t.hold then
        t.ends = tNow + t.hold
        local total = t.total or t.hold
        local frac = total > 0 and t.hold / total or 0
        r.bar:SetValue(tFill and (1 - frac) or frac)
        if tText then r.time:SetText(BM.Format(t.hold)) end
        return
    end
    local left = t.ends - tNow
    if left <= 0 then
        -- 1.10.13.0 (wie ein Bossmod): eine gemessene Faehigkeit mit Abstand
        -- verschwindet nicht - kurz "jetzt", dann zaehlt sie den naechsten
        -- Abstand herunter, bis der Boss sie wirklich wirkt.
        if t.seqJ then
            -- Ablauf: kam der Einsatz nicht, gilt er als ausgelassen.
            if not t.overAt then t.overAt = t.ends end
            if tNow - t.overAt >= BM.OVERDUE then tSeqMiss = tSeqMiss or t end
            r.bar:SetValue(tFill and 1 or 0)
            if tText then r.time:SetText("jetzt") end
            return
        end
        if t.learned and t.gap then
            if not t.overAt then t.overAt = t.ends end
            if tNow - t.overAt >= BM.OVERDUE then
                -- 1.10.16.0 (Beta-Test Glubtok): ein Abstand kuerzer als die
                -- Zeit auf "jetzt" lag sofort wieder hinter uns - die Leiste
                -- hing fest. Immer bis zum naechsten Einsatz in der Zukunft.
                local ends = t.overAt + t.gap
                while ends <= tNow do ends = ends + t.gap end
                t.start = ends - t.gap
                t.ends = ends
                t.overAt, t.warned, t.lastCount = nil, nil, nil
            end
            r.bar:SetValue(tFill and 1 or 0)
            if tText then r.time:SetText("jetzt") end
            return
        end
        if t.queue then
            if not t.overAt then t.overAt = t.ends end
            if tNow - t.overAt < t.queue then
                r.bar:SetValue(tFill and 1 or 0)
                if tText then r.time:SetText("jetzt") end
                return
            end
        end
        tDone = tDone or t
        r.bar:SetValue(tFill and 1 or 0)
        r.time:SetText("0")
        return
    end
    local total = t.ends - t.start
    local frac = total > 0 and left / total or 0
    r.bar:SetValue(tFill and (1 - frac) or frac)
    if tText then r.time:SetText(BM.Format(left)) end
    if t.count and left <= 5.05 then
        local n = math.ceil(left - 0.05)
        if n >= 1 and n <= 5 and n ~= t.lastCount then
            t.lastCount = n
            BM.Count(n)
        end
    end
    if t.soon and not t.warned and left <= (t.soonSecs or tSoonSecs) then
        t.warned = true
        if not t.demo or Opt("bossSound") then BM.Sound("Soon", t.demo, t.sound) end
    end
    if tEmphOn and not t.emph and not t._noEmph and left <= tEmphSecs then tRelayout = true end
end

-- doText: Zahlen neu schreiben (ohne Angabe: ja).
function BM.Tick(doText)
    if not frame then return end
    tNow = Now()
    tText = doText ~= false
    tFill = K.Get(KEY, "bossFill") == "fill"
    tEmphOn = Opt("bossEmph")
    tEmphSecs = Num("bossEmphSecs", 2, 10)
    tSoonSecs = tonumber(K.Get(KEY, "bossSoonSecs")) or 3
    tDone, tRelayout, tSeqMiss = nil, nil, nil
    for i = 1, BM.MAX_ROWS do TickRow(frame.rows[i]) end
    for i = 1, BM.EMPH_ROWS do TickRow(emph.rows[i]) end
    BM.TrackFrame(tNow)
    if tText then
        BM.CheckWatches()
        if BM.pending and next(BM.pending) then BM.FlushStale(tNow) end
        -- Boss tot, das Ende meldet niemand (Begleiter kaempfen weiter).
        local fight = BM.fight
        if fight and fight.killedAt and tNow - fight.killedAt >= BM.KILL_WAIT then
            BM.Finish("kill")
            return
        end
    end
    if tSeqMiss and BM.seqPlay and not BM._inSeq then
        local P, miss = BM.seqPlay, tSeqMiss
        if miss.seqJ > P.pos then P.pos = miss.seqJ end
        if timers[miss.key] == miss then timers[miss.key] = nil end
        BM._inSeq = true
        BM.SeqPlan()
        BM._inSeq = nil
        BM.Refresh()
    end
    local done = tDone
    if done then
        timers[done.key] = nil
        if done.onEnd then done.onEnd() end
        BM.Refresh()
    elseif tRelayout and not BM._inRefresh then
        -- 1.10.22.0 (Fehler im Spiel: "script ran too long"): sind die Plaetze
        -- "gleich dran" voll, blieb eine Leiste unten - und jede Zeichnung
        -- verlangte eine neue. Aus Refresh heraus nie noch einmal.
        BM.Refresh()
    end
end

-- Gleiten und Einblenden: je Zeile ein Stueck naeher an ihren Platz.
BM.SLIDE, BM.FADE = 14, 6
local function AnimateRow(r, dt)
    if not r:IsShown() then return end
    local f = r._owner
    local ty = RowY(f, r._slot or 1)
    local cy = r._cy or ty
    if cy ~= ty then
        local ny = cy + (ty - cy) * math.min(1, dt * BM.SLIDE)
        if math.abs(ty - ny) < 0.5 then ny = ty end
        PlaceRow(r, ny)
    end
    local a = r._fade or 1
    if a < 1 then
        a = math.min(1, a + dt * BM.FADE)
        r._fade = a
        r:SetAlpha(a)
    end
end
function BM.Animate(dt)
    if not frame then return end
    for i = 1, BM.MAX_ROWS do AnimateRow(frame.rows[i], dt) end
    for i = 1, BM.EMPH_ROWS do AnimateRow(emph.rows[i], dt) end
end

local function Fill(r, t, slot, fresh)
    r._timer = t
    t._row = r
    r._slot = slot
    r.label:SetText(t.label)
    if t.icon and not r._noIcon then r.icon:SetTexture(t.icon) r.icon:Show() else r.icon:Hide() end
    r.bar:SetStatusBarColor(ColorOf(t.emph and "red" or t.color))
    if fresh then
        -- Neu: gleich an ihrem Platz, kurz eingeblendet.
        PlaceRow(r, RowY(r._owner, slot))
        r._fade = 0
        r:SetAlpha(0)
    end
    r:Show()
end
local function Clear(r)
    if r._timer and r._timer._row == r then r._timer._row = nil end
    r._timer = nil
    r._fade = 1
    r:SetAlpha(1)
    r:Hide()
end

local function Build()
    if frame then return frame end
    frame = CreateFrame("Frame", "WeintCodexBossBars", UIParent)
    frame:SetFrameStrata("MEDIUM")
    frame.rows = {}
    for i = 1, BM.MAX_ROWS do frame.rows[i] = NewRow(frame) frame.rows[i]._owner = frame end
    emph = CreateFrame("Frame", "WeintCodexBossEmph", UIParent)
    emph:SetFrameStrata("MEDIUM")
    emph.rows = {}
    for i = 1, BM.EMPH_ROWS do emph.rows[i] = NewRow(emph) emph.rows[i]._owner = emph end
    -- Grosse Warnung in der Mitte (eigener Platz, verschiebbar).
    local warn = CreateFrame("Frame", "WeintCodexBossWarning", UIParent)
    warn:SetSize(700, 40)
    warn.text = K.NewText(warn, 24, "OVERLAY")
    warn.text:SetAllPoints(warn)
    warn:Hide()
    frame.warn = warn
    BuildTrack()
    clock = CreateFrame("Frame", nil, UIParent)
    clock._acc = 0
    clock:SetScript("OnUpdate", function(self, el)
        el = el or 0
        self._acc = self._acc + el
        local text = self._acc >= 0.1
        if text then self._acc = 0 end
        BM.Animate(el)
        BM.Tick(text)
    end)
    clock:Hide()
    frame.WCShowForUnlock = function(self, on)
        self._unlock = on and true or nil
        BM.DemoBars(on or setupOn)
    end
    emph.WCShowForUnlock = function(self, on)
        self._unlock = on and true or nil
        BM.Refresh()
    end
    warn.WCShowForUnlock = function(self, on)
        self._unlock = on and true or nil
        if on or setupOn then self.text:SetText("Warnung des Spiels") self:Show() else self:Hide() end
    end
    K.RegisterMover(frame, "bossbars", "Bosskämpfe: Leisten", K.Layout("bossbars"))
    K.RegisterMover(emph, "bossemph", "Bosskämpfe: gleich dran", K.Layout("bossemph"))
    K.RegisterMover(warn, "bosswarn", "Bosskämpfe: Warnung", K.Layout("bosswarn"))
    frame:Hide()
    emph:Hide()
    BM.frame, BM.emph, BM.clock = frame, emph, clock
    BM.ApplyLook()
    return frame
end
BM.Build = Build

-- Hauptanker bis "Anzahl", was gleich dran ist an den zweiten - BigWigs
-- nennt das "hervorheben". Ohne Dauer (Kampftimer) nie hervorgehoben.
-- Eine Leiste behaelt ihre Zeile, solange sie am selben Anker bleibt; nur
-- ihr Platz aendert sich - und dorthin gleitet sie.
local mainSel, emphSel = {}, {}
local function Assign(f, sel, n, rowCount)
    for i = 1, rowCount do f.rows[i]._keep = nil end
    -- Erst die, die schon eine Zeile hier haben ...
    for i = 1, n do
        local t = sel[i]
        local r = t._row
        if r and r._owner == f and r._timer == t then
            r._keep = true
            Fill(r, t, i, false)
        else
            t._row = nil
        end
    end
    -- ... dann die neuen in freie Zeilen.
    for i = 1, n do
        local t = sel[i]
        if not t._row then
            for j = 1, rowCount do
                local r = f.rows[j]
                if not r._keep then
                    if r._timer and r._timer._row == r then r._timer._row = nil end
                    r._keep = true
                    Fill(r, t, i, true)
                    break
                end
            end
        end
    end
    for i = 1, rowCount do
        local r = f.rows[i]
        if not r._keep then Clear(r) end
    end
end

function BM.Refresh()
    local f = Build()
    local list = BM.Sorted()
    local now = Now()
    local useEmph = Opt("bossEmph")
    local secs = Num("bossEmphSecs", 2, 10)
    local _, _, _, max = BM.Look()
    local mi, ei = 0, 0
    for i = #mainSel, 1, -1 do mainSel[i] = nil end
    for i = #emphSel, 1, -1 do emphSel[i] = nil end
    for i = 1, #list do
        local t = list[i]
        local want = useEmph and (t.forceEmph or (t.ends and not t.hold and t.ends - now <= secs))
        local e = want and ei < BM.EMPH_ROWS
        -- Will nach oben, aber kein Platz: nicht bei jedem Takt neu fragen.
        t._noEmph = (want and not e) and true or nil
        if (e and true or nil) ~= t.emph then
            -- Wechsel des Ankers: neue Zeile am anderen.
            t.emph = e and true or nil
            if t._row then t._row = nil end
        end
        if e then
            ei = ei + 1
            emphSel[ei] = t
        elseif mi < max then
            mi = mi + 1
            mainSel[mi] = t
        end
    end
    Assign(f, mainSel, mi, BM.MAX_ROWS)
    Assign(emph, emphSel, ei, BM.EMPH_ROWS)
    if mi > 0 or setupOn or f._unlock then f:Show() else f:Hide() end
    if ei > 0 or setupOn or emph._unlock then emph:Show() else emph:Hide() end
    local trackOn = Opt("bossTrack")
    if trackOn or track._unlock then
        local any = false
        for i = 1, #list do if list[i].ends then any = true break end end
        -- 1.10.8.0: im Bosskampf bleibt sie stehen (vorher blitzte sie nur
        -- bei einem Zauber kurz auf).
        if any or setupOn or track._unlock or BM.fight then track:Show() else track:Hide() end
        if track.hint then
            if BM.fight and not any then
                local text = BM.HintText()
                if track.hint._text ~= text then track.hint._text = text track.hint:SetText(text) end
                track.hint:Show()
            else
                track.hint:Hide()
            end
        end
    else
        track:Hide()
    end
    if setupOn then
        -- Ziehen nur, wo etwas zu sehen ist (Zeitleiste aus: keine Flaeche).
        for _, h in pairs(handles) do
            if h._target and h._target:IsShown() then h:Show() else h:Hide() end
        end
    end
    -- 1.1.30.0 (Spieler, Baronin Anastari: "hier geht der Bossmod nicht
    -- weiter"): ohne Leiste blieb die Uhr stehen - mitten im Kampf. Das letzte
    -- Zeichen des vorigen Bosses stand dann fuer immer auf der Zeitleiste, und
    -- Lebensschwellen und wartende Vorhersagen (beides im Takt der Uhr) kamen
    -- nicht mehr. Sie laeuft jetzt, solange gekaempft wird.
    if #list > 0 or BM.fight then
        clock:Show()
        BM._inRefresh = true
        local ok, err = pcall(BM.Tick)
        BM._inRefresh = nil
        if not ok then _G.error(err, 0) end
    else
        ClearTrack()
        clock:Hide()
    end
end

function BM.Warn(text, icon)
    local f = Build()
    local w = f.warn
    if icon then
        w.text:SetFormattedText("|T%s:24:24:0:0|t  %s", tostring(icon), text)
    else
        w.text:SetText(text)
    end
    w:Show()
    w.until_ = Now() + Num("bossWarnTime", 2, 8)
    if not w.hider then
        w.hider = true
        w:SetScript("OnUpdate", function(self)
            if not self._unlock and not setupOn and Now() > (self.until_ or 0) then self:Hide() end
        end)
    end
end

--------------------------------------------------
-- Testleisten und Einrichten (wie BigWigs/DBM: Anker zum Ziehen,
-- Testleisten, Einstellungen direkt daneben)
--------------------------------------------------

BM.DEMO = {
    { "demo1", "Pull", 10, nil, "accent" },
    { "demo2", "Fähigkeit des Bosses", 24, 136116, "blue" },
    { "demo3", "Noch eine Fähigkeit", 15, 136116, "blue" },
    { "demo4", "Pause", 45, nil, "blue" },
}
local demoActive = false
local function DemoLoop(d)
    if not demoActive then return end
    local t = BM.Start(d[1], d[2], d[3], d[4], d[5])
    t.onEnd = function() DemoLoop(d) end
end
-- Testleisten laufen immer wieder ab - so sieht man auch, wie eine Leiste
-- in den letzten Sekunden an den zweiten Anker springt.
function BM.DemoBars(on)
    on = on and true or false
    if on == demoActive then BM.Refresh() return end
    demoActive = on
    for i, d in ipairs(BM.DEMO) do
        if on then
            DemoLoop(d)
            -- versetzt, damit nicht alle zugleich ablaufen
            local t = timers[d[1]]
            if t and t.ends then t.ends = t.ends - (i - 1) * 3 end
        else
            timers[d[1]] = nil
        end
    end
    BM.Refresh()
end

local function Handle(target, key, label)
    local h = handles[key]
    if not h then
        h = CreateFrame("Button", nil, UIParent)
        h:SetFrameStrata("DIALOG")
        local bg = h:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(h)
        local hc = K.Highlight()
        bg:SetColorTexture(hc[1], hc[2], hc[3], 0.25)
        K.Border(h, 1, hc[1], hc[2], hc[3], 0.9, "ARTWORK")
        local t = K.NewText(h, 11, "OVERLAY")
        t:SetPoint("BOTTOM", h, "TOP", 0, 3)
        t:SetText(label)
        h.text = t
        if h.RegisterForClicks then h:RegisterForClicks("RightButtonUp") end
        K.DragToMove(h, key)
        h:SetScript("OnClick", function(_, button)
            if button == "RightButton" and _G.IsShiftKeyDown and _G.IsShiftKeyDown() then BM.ResetPosition(key) end
        end)
        h:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(label, 1, 1, 1)
            GameTooltip:AddLine("Ziehen verschiebt. Umschalt+Rechtsklick: zurück an den Standardplatz.", 0.7, 0.7, 0.75, true)
            GameTooltip:Show()
        end)
        h:SetScript("OnLeave", function() GameTooltip:Hide() end)
        handles[key] = h
    end
    h._target = target
    h:ClearAllPoints()
    h:SetAllPoints(target)
    return h
end
BM.handles = handles

function BM.ResetPosition(key)
    local ui = K.Profile()
    if ui and ui.positions then ui.positions[key] = nil end
    K.ApplyPosition(key)
end

local panel
local function BuildPanel()
    if panel then return panel end
    local W, COL = 560, 250
    panel = CreateFrame("Frame", "WeintCodexBossSetup", UIParent)
    panel:SetFrameStrata("DIALOG")
    panel:SetSize(W, 500)
    panel:SetPoint("CENTER", UIParent, "CENTER", 0, -170)
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    panel:SetMovable(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", function(self) self:StartMoving() end)
    panel:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    local bg = panel:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(panel)
    bg:SetColorTexture(C.bgDark[1], C.bgDark[2], C.bgDark[3], 0.96)
    K.Border(panel, 1, C.border[1], C.border[2], C.border[3], 1, "BORDER")
    local title = K.NewText(panel, 15, "OVERLAY")
    title:SetPoint("TOPLEFT", panel, "TOPLEFT", 20, -16)
    title:SetText("Bossleisten einstellen")
    local note = K.NewText(panel, 11, "OVERLAY")
    note:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    note:SetPoint("RIGHT", panel, "RIGHT", -20, 0)
    note:SetJustifyH("LEFT")
    note:SetTextColor(unpack(C.textMuted))
    note:SetText("Zieh die farbigen Flächen an ihren Platz. Die Testleisten laufen, bis du auf „Fertig“ klickst; in den letzten Sekunden springen sie an „gleich dran“.")
    panel.widgets = {}
    local function apply(k) return function(v) K.Set(KEY, k, v) BM.ApplyLook() end end
    local function get(k) return function() return K.Get(KEY, k) end end
    local function place(w, col, y)
        w:SetWidth(COL)
        w:SetPoint("TOPLEFT", panel, "TOPLEFT", 20 + (col - 1) * (COL + 20), y)
        if w.Sync then w.Sync() end
        panel.widgets[#panel.widgets + 1] = w
    end
    local function slider(k, label, lo, hi, step, fmt)
        return WeintCodex.CreateSlider(panel, { label = label, min = lo, max = hi, step = step,
            get = get(k), set = apply(k), format = fmt })
    end
    local function dropdown(k, label, items)
        return WeintCodex.CreateDropdown(panel, { label = label, items = items, width = COL, get = get(k), set = apply(k) })
    end
    local px = function(v) return v .. " px" end
    local y0 = -78
    place(slider("bossBarW", "Breite", 160, 420, 10, px), 1, y0)
    place(slider("bossBarH", "Höhe", 14, 32, 1, px), 1, y0 - 56)
    place(slider("bossFont", "Schrift", 9, 16, 1, px), 1, y0 - 112)
    place(slider("bossMax", "Höchstens so viele Leisten", 3, BM.MAX_ROWS, 1), 1, y0 - 168)
    place(slider("bossWarnSize", "Schrift der großen Warnung", 16, 40, 2, px), 1, y0 - 224)
    place(dropdown("bossGrow", "Neue Leisten", {
        { value = "down", text = "Nach unten anhängen" },
        { value = "up",   text = "Nach oben anhängen" } }), 2, y0)
    place(dropdown("bossIcon", "Symbol", {
        { value = "left",  text = "Links" },
        { value = "right", text = "Rechts" },
        { value = "none",  text = "Ohne" } }), 2, y0 - 56)
    place(dropdown("bossFill", "Leiste", {
        { value = "drain", text = "Leert sich" },
        { value = "fill",  text = "Füllt sich" } }), 2, y0 - 112)
    place(WeintCodex.CreateToggle(panel, { label = "Was gleich dran ist, groß extra", width = COL,
        get = get("bossEmph"), set = apply("bossEmph") }), 2, y0 - 172)
    place(slider("bossEmphSecs", "Ab so vielen Sekunden Rest", 2, 10, 1, function(v) return v .. " s" end), 2, y0 - 214)
    place(slider("bossTrackH", "Höhe der Zeitleiste", 160, 500, 10, px), 1, y0 - 280)
    place(WeintCodex.CreateToggle(panel, { label = "Zeitleiste von oben nach unten", width = COL,
        get = get("bossTrack"), set = apply("bossTrack") }), 2, y0 - 270)
    place(dropdown("bossTrackSecs", "Zeitleiste zeigt", {
        { value = 15, text = "die nächsten 15 Sekunden" },
        { value = 30, text = "die nächsten 30 Sekunden" },
        { value = 60, text = "die nächste Minute" } }), 2, y0 - 310)
    local reset = WeintCodex.CreateButton(panel, { text = "Alles zurücksetzen", kind = "secondary", height = 30, size = 11,
        tooltip = "Plätze und Aussehen der Leisten wie ab Werk.",
        onClick = function()
            for k in pairs(BM.LOOK_KEYS) do K.Set(KEY, k, BM.DEFAULTS[k]) end
            BM.ResetPosition("bossbars") BM.ResetPosition("bossemph") BM.ResetPosition("bosswarn")
            for _, w in ipairs(panel.widgets) do if w.Sync then w.Sync() end end
            BM.ApplyLook()
        end })
    reset:SetSize(170, 30)
    reset:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 20, 16)
    local done = WeintCodex.CreateButton(panel, { text = "Fertig", kind = "primary", height = 30, size = 12,
        onClick = function() BM.Setup(false) end })
    done:SetSize(140, 30)
    done:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -20, 16)
    panel:Hide()
    BM.panel = panel
    return panel
end

BM.LOOK_KEYS = { bossBarW = true, bossBarH = true, bossFont = true, bossMax = true, bossGrow = true,
    bossIcon = true, bossFill = true, bossEmph = true, bossEmphSecs = true, bossWarnSize = true,
    bossTrack = true, bossTrackSecs = true, bossTrackH = true }

local hiddenOptions
-- Einrichten: Testleisten, ziehbare Flaechen an allen drei Plaetzen und
-- das Fenster mit dem Aussehen. Nie im Kampf.
function BM.Setup(on)
    on = on and true or false
    if on and K.InCombat() then Say("Im Kampf lassen sich die Leisten nicht einrichten.") return false end
    if on == setupOn then return true end
    local f = Build()
    setupOn = on
    local O = WeintCodex.UIOptions
    if on and O and O.frame and O.frame:IsShown() then
        hiddenOptions = true
        O.frame:Hide()
    end
    BM.DemoBars(on or (f._unlock and true or false))
    Handle(f, "bossbars", "Leisten – ziehen")
    Handle(emph, "bossemph", "Gleich dran – ziehen")
    Handle(f.warn, "bosswarn", "Große Warnung – ziehen")
    Handle(track, "bosstrack", "Zeitleiste – ziehen")
    for _, h in pairs(handles) do if on then h:Show() else h:Hide() end end
    if on then
        f.warn.text:SetText("Warnung des Spiels")
        f.warn:Show()
        BuildPanel():Show()
        for _, w in ipairs(panel.widgets) do if w.Sync then w.Sync() end end
    else
        if not f.warn._unlock then f.warn:Hide() end
        if panel then panel:Hide() end
        if hiddenOptions and O and O.frame then O.frame:Show() end
        hiddenOptions = nil
    end
    BM.Refresh()
    return true
end
function BM.IsSetup() return setupOn end

--------------------------------------------------
-- Pull und Pause
--------------------------------------------------

function BM.PullBar(secs, by)
    if not Opt("bossPull") then return end
    if not secs or secs <= 0 then BM.Stop("pull") return end
    local t = BM.Start("pull", by and ("Pull (" .. by .. ")") or "Pull", secs, nil, "accent")
    t.onEnd = function() BM.Sound("Pull") end
    -- 1.10.15.0 (Wunsch): der Pull zaehlt die letzten 5 Sekunden laut herunter -
    -- immer, ausser die Zaehlung ist ganz aus.
    t.count = K.Get(KEY, "bossCount") ~= "off"
end

function BM.BreakBar(secs, by)
    if not Opt("bossPull") then return end
    if not secs or secs <= 0 then BM.Stop("break") return end
    local t = BM.Start("break", by and ("Pause (" .. by .. ")") or "Pause", secs, nil, "blue")
    t.onEnd = function() Say("Die Pause ist vorbei.") BM.Sound("Break") end
end

-- /pull: ueber den Countdown des Spiels; ohne ihn nur die eigene Leiste.
function BM.Pull(secs)
    secs = tonumber(secs) or 10
    if secs < 0 or secs > 60 then Say("Pull: 1 bis 60 Sekunden, 0 bricht ab.") return false end
    local P = _G.C_PartyInfo
    local inGroup = _G.IsInGroup and K.Bool(_G.IsInGroup(), false)
    if inGroup and P and P.DoCountdown then
        -- 0 bricht den Countdown des Spiels ab.
        local ok = pcall(P.DoCountdown, secs)
        if ok then return true end
    end
    BM.PullBar(secs)
    if inGroup then Say("Der Countdown des Spiels ging nicht – die Leiste siehst nur du.") end
    return true
end

function BM.Break(mins)
    mins = tonumber(mins) or 5
    if mins < 0 or mins > 60 then Say("Pause: 1 bis 60 Minuten, 0 bricht ab.") return false end
    BM.BreakBar(mins * 60)
    return true
end

-- Nachrichten anderer Bossmods, nur gelesen.
function BM.Heard(prefix, msg, sender)
    if not Opt("bossListen") or type(msg) ~= "string" then return nil end
    local who = type(sender) == "string" and sender:match("^[^-]+") or nil
    if prefix == "BigWigs" then
        local kind, n = msg:match("^P%^(%a+)%^(%d+)")
        n = tonumber(n)
        if kind == "Pull" and n then BM.stats.heard = BM.stats.heard + 1 BM.PullBar(n, who) return "pull" end
        if kind == "Break" and n then BM.stats.heard = BM.stats.heard + 1 BM.BreakBar(n, who) return "break" end
    elseif prefix == "D5" then
        local n = tonumber(msg:match("%f[%w]PT\t(%d+)"))
        if n then BM.stats.heard = BM.stats.heard + 1 BM.PullBar(n, who) return "pull" end
        n = tonumber(msg:match("%f[%w]BT\t(%d+)"))
        if n then BM.stats.heard = BM.stats.heard + 1 BM.BreakBar(n, who) return "break" end
    end
    return nil
end

--------------------------------------------------
-- Kampf
--------------------------------------------------

function BM.Times()
    local sd = WeintCodex.SavedData
    if type(sd) ~= "table" then return nil end
    sd.bossTimes = sd.bossTimes or {}
    return sd.bossTimes
end

BM.fight = nil
function BM.InstanceName()
    if not _G.GetInstanceInfo then return nil end
    local n = Plain((_G.GetInstanceInfo()))
    return type(n) == "string" and n ~= "" and n or nil
end
function BM.EncounterStart(id, name, difficulty)
    BM.stats.encounters = BM.stats.encounters + 1
    id, name, difficulty = Plain(id), Plain(name), Plain(difficulty)
    local old = BM.fight
    -- Schon ueber die Bossrahmen erkannt: dieselbe Startzeit behalten.
    local start = (old and (old.src == "engage" or old.src == "codex") and Now() - old.start < 15) and old.start or Now()
    BM.fight = { id = id, name = type(name) == "string" and name or (old and old.name), diff = difficulty, start = start, src = "encounter",
        instance = BM.InstanceName() }
    -- 1.1.1.0: zuerst die Encounter-Nummer (Bestand oder gelernt), dann
    -- was der Kampf schon wusste, der Bossrahmen, der Name in DIESER Instanz.
    local BID = WeintCodex.BossID
    local byId = BID and BID.Encounter(id)
    local byName = BID and BID.FromName(BM.fight.name)
    local byUnit = BM.CodexBoss("boss1")
    BM.fight.codex = byId or (old and old.codex) or byUnit or byName or BM.CodexFind(BM.fight.name) or nil
    BM.fight.codexBy = (byId and "encounter") or nil
    -- Lernen nur, wenn zwei Wege dasselbe sagen: Name und Bossrahmen/Kampf.
    local c = BM.fight.codex
    -- Geheimer Name (Instanz): der Kampf heisst wie der Boss des Kompendiums.
    if not BM.fight.name and type(c) == "table" then BM.fight.name = c.de or c.en end
    BM.lastEnc = { id = id, name = BM.fight.name, codex = c,
        how = (byId and "Encounter-Nummer") or (old and old.codex and "schon erkannt") or (byUnit and "Bossrahmen")
            or (byName and "Name") or (c and "Ziel/Plakette") or nil }
    local BT = WeintCodex.UIBossTarget
    if BT and BT.OnEncounter then pcall(BT.OnEncounter, c) end
    if BID and not byId and type(c) == "table" and byName and byName.dungeon == c.dungeon and byName.boss == c.boss then
        if BID.Learn(id, c) then BM.stats.learnedEnc = (BM.stats.learnedEnc or 0) + 1 end
    elseif BID and not byId and type(c) == "table" and byUnit and not byUnit.part
        and byUnit.dungeon == c.dungeon and byUnit.boss == c.boss then
        if BID.Learn(id, c) then BM.stats.learnedEnc = (BM.stats.learnedEnc or 0) + 1 end
    end
    -- 1.0.17.0 (Spieler: "beim zweiten Kampf kommen keine Faehigkeiten"):
    -- was der Kampf schon wusste, bleibt - Gegner, Ablauf, Zaehler.
    local same = old and (old.src == "engage" or old.src == "codex") and start == old.start
    if same then
        BM.fight.guid = old.guid
        BM.fight._seqS, BM.fight._seqT, BM.fight.pwMin = old._seqS, old._seqT, old.pwMin
        BM.fight._casts, BM.fight._hidden, BM.fight._pred = old._casts, old._hidden, old._pred
    end
    -- 1.1.30.0: ein anderer Kampf, der nie sein Ende meldete - seine Leisten
    -- gehoeren nicht in diesen (die Zeitleiste des Spiels holt CatchUp nach).
    if old and not same then BM.DropTimers() end
    BM.Stop("pull")
    BM.CatchUp()
    -- Neu vorhersagen, wenn der Kampf erst jetzt seinen festen Schluessel
    -- bekam (Bossrahmen ohne Kompendium, dann ENCOUNTER_START mit).
    if not same or BM.FightKey(old) ~= BM.FightKey(BM.fight) then BM.LearnStart() end
    if old and old.effectsSaid then BM.fight.effectsSaid = true end
    BM.EffectAnnounce()
    BM.Refresh()
end

-- Alle Leisten eines Kampfes weg (Zeitleiste, Zauber, Vorhersage).
function BM.DropTimers()
    for k in pairs(timers) do
        if type(k) == "string" and (k:find("^tl") or k:find("^cast") or k:find("^nx")) then timers[k] = nil end
    end
    for u in pairs(secretCast) do secretCast[u] = nil end
    for u in pairs(castSpellOf) do castSpellOf[u] = nil end
    local BTM = WeintCodex.UIBossTimers
    if BTM then BTM.Stop() end
end

-- Ende eines Kampfes: result = "kill" | "wipe" | nil (unbekannt - weder
-- Sieg noch Wipe, und keine Bestzeit).
function BM.Finish(result)
    if BM.LearnEnd then BM.LearnEnd() end
    local f = BM.fight
    local store = f and BM.LearnStore(false)
    if f then
        local n = 0
        for k in pairs(store or {}) do if type(k) == "string" and k:sub(1, 1) ~= "_" then n = n + 1 end end
        BM.last = { key = BM.FightKey(f), src = f.src, casts = f._casts or 0, hidden = f._hidden or 0, pred = f._pred or 0, known = n }
    end
    BM.fight = nil
    BM.Stop("fight")
    BM.DropTimers()
    BM.Refresh()
    if not f then return nil end
    local secs = Now() - f.start
    BM.ShareAfter(f)
    -- 1.2.0.0: der Kampfbericht der Schadensanzeige braucht Name und Ausgang.
    local DR = WeintCodex.UIDamageReport
    if DR and K.IsActive("damagemeter") then DR.BossEnd(f.name, BM.FightKey(f), (result == "kill" or result == "wipe") and result or nil, secs) end
    -- 1.10.13.0 (wie DBM): Siege und Wipes je Charakter und Boss.
    local tally = (result == "kill" or result == "wipe") and BM.Tally(f, result) or nil
    if not Opt("bossFight") then return result end
    local label = f.name or "Boss"
    if result == "wipe" then
        BM.Sound("Wipe")
        Say(label .. ": Wipe nach " .. BM.Format(secs) .. (tally and (" – " .. tally.w .. ". Wipe mit diesem Charakter") or "") .. ".")
        return "wipe"
    elseif result ~= "kill" then
        Say(label .. ": Kampf vorbei nach " .. BM.Format(secs) .. ".")
        return nil
    end
    local text = label .. " besiegt in " .. BM.Format(secs)
    local times = BM.Times()
    local key = (type(f.id) == "number" and (f.id .. ":" .. tostring(f.diff or 0)))
        or (type(f.name) == "string" and ("n:" .. f.name)) or nil
    if times and key then
        local best = times[key]
        if type(best) == "number" then
            text = text .. (secs < best and (" – neue Bestzeit (vorher " .. BM.Format(best) .. ")") or (" (Bestzeit " .. BM.Format(best) .. ")"))
        else
            text = text .. " – erste Bestzeit"
        end
        if type(best) ~= "number" or secs < best then times[key] = math.floor(secs + 0.5) end
    end
    if store and (not store._best or secs < store._best) then store._best = math.floor(secs + 0.5) end
    if tally then
        text = text .. ". " .. (tally.k == 1 and "Erster Sieg mit diesem Charakter" or (tally.k .. ". Sieg mit diesem Charakter"))
            .. (tally.w > 0 and (", " .. tally.w .. (tally.w == 1 and " Wipe" or " Wipes") .. " davor") or "")
    end
    BM.Sound("Kill")
    Say(text .. ".")
    return "kill"
end

-- Nach jedem Kampf (Sieg, Wipe, unbekannt): die eigene Messung still teilen.
local function ShareAfter(f)
    local BS = WeintCodex.UIBossShare
    local key = BM.FightKey(f)
    if BS and BS.ShareBoss and key then BS.ShareBoss(key) end
end
BM.ShareAfter = ShareAfter

-- Schluessel eines Kampfes: Boss des Kompendiums, sonst Encounter, sonst Name.
function BM.FightKey(f)
    if type(f) ~= "table" then return nil end
    return (type(f.codex) == "table" and f.codex.dungeon and ("c:" .. f.codex.dungeon .. "/" .. f.codex.boss))
        or (type(f.id) == "number" and ("e" .. f.id)) or (type(f.name) == "string" and ("n:" .. f.name)) or nil
end

-- Siege/Wipes je Charakter (SavedData.bossKills[Name-Realm][Boss] = { k, w }).
function BM.Tally(f, result)
    local sd = WeintCodex.SavedData
    local key = BM.FightKey(f)
    local char = K.CharKey and K.CharKey()
    if type(sd) ~= "table" or not key or type(char) ~= "string" then return nil end
    sd.bossKills = sd.bossKills or {}
    sd.bossKills[char] = sd.bossKills[char] or {}
    local t = sd.bossKills[char][key] or { k = 0, w = 0 }
    sd.bossKills[char][key] = t
    if result == "kill" then t.k = (t.k or 0) + 1 else t.w = (t.w or 0) + 1 end
    return t
end
function BM.TallyOf(key)
    local sd = WeintCodex.SavedData
    local char = K.CharKey and K.CharKey()
    local t = type(sd) == "table" and sd.bossKills and char and sd.bossKills[char] and sd.bossKills[char][key]
    return type(t) == "table" and t or nil
end

function BM.EncounterEnd(id, name, difficulty, size, success)
    local f = BM.fight
    if f and not f.name then
        local n = Plain(name)
        if type(n) == "string" then f.name = n end
    end
    local won = Plain(success)
    won = won == 1 or won == true
    return BM.Finish(won and "kill" or "wipe")
end

-- Ohne ENCOUNTER_START (alte Dungeons, Classic-Clients): ein Boss in den
-- Bossrahmen des Spiels, der kaempft, ist ein Bosskampf. So macht es DBM
-- auch (INSTANCE_ENCOUNTER_ENGAGE_UNIT).
function BM.BossUnit(i)
    local u = "boss" .. i
    if _G.UnitExists and K.Bool(_G.UnitExists(u), false) then return u end
    return nil
end
-- 1.1.30.0: ein Kampf, der eigentlich vorbei ist (Boss tot, oder du warst
-- seitdem einmal aus dem Kampf), aber nie sein Ende meldete, versperrte dem
-- naechsten Boss den Platz. Ein ANDERER Boss loest ihn ab; derselbe nicht
-- (Totstellen des Jaegers).
BM.KILL_WAIT = 5
function BM.MaybeOver()
    local f = BM.fight
    return not f or f.killed or f.regen or false
end
local function GiveWay(codex)
    local f = BM.fight
    if not f then return true end
    if not (f.killed or f.regen) then return false end
    local c = f.codex
    if type(codex) ~= "table" then return false end
    if type(c) == "table" and c.dungeon == codex.dungeon and c.boss == codex.boss then
        if not f.killed then f.regen = nil end
        return false
    end
    BM.Finish(f.killed and "kill" or nil)
    return true
end

function BM.Engage()
    if not BM.MaybeOver() then return nil end
    for i = 1, 5 do
        local u = BM.BossUnit(i)
        if u and _G.UnitAffectingCombat and K.Bool(_G.UnitAffectingCombat(u), false) then
            local n = _G.UnitName and Plain(_G.UnitName(u))
            if BM.fight and not GiveWay(BM.CodexBoss(u) or BM.CodexFind(type(n) == "string" and n or nil)) then return nil end
            BM.stats.engaged = BM.stats.engaged + 1
            BM.fight = { name = type(n) == "string" and n or nil, start = Now(), src = "engage", instance = BM.InstanceName(),
                codex = BM.CodexBoss(u) or BM.CodexFind(type(n) == "string" and n or nil) }
            local c = BM.fight.codex
            if not BM.fight.name and type(c) == "table" then BM.fight.name = c.de or c.en end
            BM.Stop("pull")
            BM.LearnStart()
            BM.Refresh()
            return true
        end
    end
    return nil
end
--------------------------------------------------
-- War das ein Boss? Abgleich mit dem Dungeonkompendium (1.10.10.0,
-- Beta-Test: "Omokk getoetet, steht nicht unter Bosse"). Alte Dungeons
-- melden oft weder ENCOUNTER_START noch Bossrahmen. Ein Gegner gilt als
-- Boss, wenn seine NPC-Nummer (aus dem GUID, haengt an keiner Sprache) in
-- data/boss_npcs.lua steht - oder, ohne Nummer, sein Name der deutsche oder
-- englische Name eines Bosses des Kompendiums ist.
--------------------------------------------------

BM.CODEX_UNITS = { "target", "focus", "mouseover", "boss1", "boss2", "boss3", "boss4", "boss5" }
for i = 1, 40 do BM.CODEX_UNITS[#BM.CODEX_UNITS + 1] = "nameplate" .. i end
local function Lower(s) return type(s) == "string" and s:lower() or nil end
-- 1.1.1.0: Namen kennt nur noch modules/bossid.lua (deutsch, englisch,
-- Client) - hier bleibt der alte Zugriff fuer Aufrufer, die einen Namen haben.
function BM.BossIndex()
    local BID = WeintCodex.BossID
    return setmetatable({}, { __index = function(_, k) return BID and BID.FromName(k) or nil end })
end

function BM.NpcOf(unit)
    local BID = WeintCodex.BossID
    if BID then return BID.NpcOf(unit) end
    return nil, nil
end

-- Eintrag des Kompendiums fuer eine Einheit, oder nil (modules/bossid.lua:
-- NPC-Nummer, sonst Name nur unter den Bossen dieser Instanz).
function BM.CodexBoss(unit)
    local BID = WeintCodex.BossID
    if not BID then return nil end
    return BID.FromUnit(unit)
end

-- Boss des Kompendiums ueber Ziel, Fokus, Bossrahmen und Plaketten - bei
-- einem Namen nur die Einheit dieses Namens (sonst die erste, die passt).
function BM.CodexFind(name)
    for _, u in ipairs(BM.CODEX_UNITS) do
        if _G.UnitExists and K.Bool(_G.UnitExists(u), false) then
            local n = _G.UnitName and Plain(_G.UnitName(u))
            if not name or n == name then
                local e = BM.CodexBoss(u)
                if e then return e end
            end
        end
    end
    return nil
end

-- Kampf beginnen, wenn diese Einheit ein kaempfender Boss des Kompendiums ist.
BM.notBoss, BM.notBossN = {}, 0
function BM.CodexEngage(unit)
    if not BM.MaybeOver() then return nil end
    if not (_G.UnitAffectingCombat and K.Bool(_G.UnitAffectingCombat(unit), false)) then return nil end
    if not (_G.UnitCanAttack and K.Bool(_G.UnitCanAttack("player", unit), false)) then return nil end
    -- 1.1.1.0: nur, wenn du selbst kaempfst - ein Boss, der gegen andere
    -- kaempft, waehrend du vorbeilaeufst, ist nicht dein Kampf (und ohne
    -- eigenen Kampf kaeme nie das Ende).
    if not (K.Bool(_G.UnitAffectingCombat("player"), false) or K.InCombat()) then return nil end
    -- 1.0.5.43 (/wcui speicher): Bedrohung und Plaketten melden dieselben
    -- Gegner viele Male - wer kein Boss ist, wird nur einmal nachgesehen.
    local g0 = _G.UnitGUID and Plain(_G.UnitGUID(unit))
    if type(g0) == "string" and BM.notBoss[g0] then return nil end
    local e, guid = BM.CodexBoss(unit)
    if not e then
        if type(g0) == "string" then
            BM.notBossN = BM.notBossN + 1
            if BM.notBossN > 2000 then BM.notBoss, BM.notBossN = {}, 0 end
            BM.notBoss[g0] = true
        end
        return nil
    end
    if BM.fight and not GiveWay(e) then return nil end
    local n = _G.UnitName and Plain(_G.UnitName(unit))
    BM.stats.codex = (BM.stats.codex or 0) + 1
    BM.fight = { name = (not e.part and type(n) == "string" and n) or e.de or e.en or n, start = Now(), src = "codex",
        codex = e, guid = guid, instance = BM.InstanceName(), seen = {} }
    if type(guid) == "string" then BM.fight.seen[guid] = { part = e.part and true or false } end
    BM.Stop("pull")
    BM.LearnStart()
    BM.EffectAnnounce()
    BM.Refresh()
    return true
end

-- Bei Kampfbeginn: Ziel, Fokus und Plaketten durchsehen.
-- 1.0.8.0 (wie DBM): auch die Ziele der Gruppe - wer selbst nichts
-- anvisiert und ohne Plaketten spielt, erkennt den Boss so trotzdem.
BM.GROUP_TARGETS = {}
for i = 1, 4 do BM.GROUP_TARGETS[#BM.GROUP_TARGETS + 1] = "party" .. i .. "target" end
for i = 1, 40 do BM.GROUP_TARGETS[#BM.GROUP_TARGETS + 1] = "raid" .. i .. "target" end
function BM.CodexScan()
    if not BM.MaybeOver() then return nil end
    if BM.CodexEngage("target") or BM.CodexEngage("focus") then return true end
    for i = 1, 40 do
        local u = "nameplate" .. i
        if _G.UnitExists and K.Bool(_G.UnitExists(u), false) and BM.CodexEngage(u) then return true end
    end
    local raid = _G.IsInRaid and K.Bool(Plain(_G.IsInRaid()), false)
    for _, u in ipairs(BM.GROUP_TARGETS) do
        if (raid == (u:sub(1, 4) == "raid")) and _G.UnitExists and K.Bool(_G.UnitExists(u), false) and BM.CodexEngage(u) then
            return true
        end
    end
    return nil
end

-- 1.0.8.0 (wie DBM): beim Kampfbeginn ist der Boss oft noch nicht "im
-- Kampf" (der Spieler war schneller) - zweimal kurz danach noch einmal sehen.
function BM.ScanSoon()
    local T = _G.C_Timer
    if not (T and T.After) then return end
    local function again()
        if not BM.MaybeOver() or not K.IsActive(KEY) or not K.InCombat() then return end
        if not BM.Engage() then BM.CodexScan() end
    end
    T.After(0.5, again)
    T.After(2, again)
end

-- Tod des Bosses: an seinem GUID erkannt (Ziel, Plakette, Bossrahmen).
-- 1.1.1.0: Kaempfe aus mehreren Gegnern (die Sieben, Sneed, Ring des
-- Gesetzes): jeder Gegner des Kampfes wird gemerkt. Sieg ist der Tod des
-- Bosses selbst; hat der Kampf keinen Hauptgegner (nur Teile), entscheidet
-- das Ende: alle gesehenen tot.
function BM.CodexHealth(unit)
    local f = BM.fight
    if not f or f.killed or type(unit) ~= "string" then return nil end
    local g = _G.UnitGUID and Plain(_G.UnitGUID(unit))
    if type(g) ~= "string" then return nil end
    f.seen = f.seen or {}
    local s = f.seen[g]
    if not s then
        if g ~= f.guid and not BM.IsFightUnit(unit) then return nil end
        local npc = BM.NpcOf(unit)
        local BID = WeintCodex.BossID
        local e = BID and BID.Npc(npc)
        s = { part = (e and e.part) and true or false }
        f.seen[g] = s
    end
    if _G.UnitIsDead and K.Bool(_G.UnitIsDead(unit), false) then
        s.dead = true
        if not s.part then f.killed, f.killedAt = true, Now() return true end
    end
    return nil
end

-- Ende ohne ENCOUNTER_END: beim Verlassen des Kampfes. Sieg nur, wenn das
-- Spiel es sagt (BOSS_KILL) oder ein Boss tot ist; lebt einer, Wipe; sonst
-- unbekannt.
function BM.EngageEnd()
    local f = BM.fight
    if not f or (f.src ~= "engage" and f.src ~= "codex") then return nil end
    if f.killed then return BM.Finish("kill") end
    if f.src == "codex" then
        -- Der Boss selbst, wo er noch zu sehen ist: tot = Sieg, lebt = Wipe.
        local main = f.seen and f.guid and f.seen[f.guid]
        if not (main and main.part) then
            for _, u in ipairs(f.guid and BM.CODEX_UNITS or {}) do
                if _G.UnitGUID and Plain(_G.UnitGUID(u)) == f.guid then
                    if _G.UnitIsDead and K.Bool(_G.UnitIsDead(u), false) then return BM.Finish("kill") end
                    return BM.Finish("wipe")
                end
            end
            return BM.Finish(nil)
        end
        -- Nur Teile gesehen (die Sieben): lebt einer, Wipe; alle tot, Sieg.
        for _, u in ipairs(BM.CODEX_UNITS) do BM.CodexHealth(u) end
        local any, alive = false, false
        for g, st in pairs(f.seen) do
            any = true
            if not st.dead then
                local seenNow = false
                for _, u in ipairs(BM.CODEX_UNITS) do
                    if _G.UnitGUID and Plain(_G.UnitGUID(u)) == g then seenNow = true break end
                end
                if seenNow then alive = true end
            end
        end
        local allDead = any
        for _, st in pairs(f.seen) do if not st.dead then allDead = false end end
        if f.killed or allDead then return BM.Finish("kill") end
        if alive then return BM.Finish("wipe") end
        return BM.Finish(nil)
    end
    local alive, dead = false, false
    for i = 1, 5 do
        local u = BM.BossUnit(i)
        if u then
            if _G.UnitIsDead and K.Bool(_G.UnitIsDead(u), false) then dead = true else alive = true end
        end
    end
    if dead and not alive then return BM.Finish("kill") end
    if alive then return BM.Finish("wipe") end
    return BM.Finish(nil)
end
function BM.BossKill()
    if BM.fight then BM.fight.killed, BM.fight.killedAt = true, Now() end
end

-- 1.1.10.2 (Spieler, Blackrocktiefen, Dagran Thaurissan: "Der Bossmod blieb
-- nach dem Kampf weiterhin aktiv, links die Leiste mit den ablaufenden
-- Faehigkeiten"): ein Kampf aus ENCOUNTER_START endete NUR mit ENCOUNTER_END
-- - kam das nie, liefen die Leisten weiter. Jetzt auch: BM.STALE_WAIT
-- Sekunden nach dem Verlassen des Kampfes, wenn niemand der Gruppe mehr
-- kaempft und kein lebender Boss in den Bossrahmen kaempft (Totstellen des
-- Jaegers beendet den eigenen Kampf kurz, nicht den der Gruppe). Sieg nur
-- mit BOSS_KILL oder totem Boss, sonst unbekannt (nie ein erfundener Wipe).
BM.STALE_WAIT = 8
local function AnyoneFighting()
    if K.InCombat() then return true end
    local n = _G.GetNumGroupMembers and Plain(_G.GetNumGroupMembers()) or 0
    local raid = _G.IsInRaid and K.Bool(_G.IsInRaid(), false)
    for i = 1, (type(n) == "number" and n or 0) do
        local u = raid and ("raid" .. i) or (i < 5 and ("party" .. i) or nil)
        if u and _G.UnitAffectingCombat and K.Bool(_G.UnitAffectingCombat(u), false) then return true end
    end
    return false
end
-- Nirgends ein lebender Gegner dieses Kampfes zu sehen?
local function BossGone(f)
    for i = 1, 5 do if BM.BossUnit(i) then return false end end
    for _, u in ipairs(BM.CODEX_UNITS) do
        if BM.IsFightUnit(u) and not (_G.UnitIsDead and K.Bool(_G.UnitIsDead(u), false)) then return false end
    end
    return true
end
local function StaleLater(f)
    if _G.C_Timer and _G.C_Timer.After then
        _G.C_Timer.After(BM.STALE_WAIT, function() BM.EncounterStale(f) end)
    end
end
function BM.EncounterStale(fight)
    local f = BM.fight
    if not f or f ~= fight or f.src ~= "encounter" or not f.regen then return nil end
    if AnyoneFighting() then
        -- 1.1.30.0: frueher war das der einzige Versuch. Kaempft die Gruppe
        -- gleich weiter, lief der alte Bosskampf bis zum naechsten Neuladen.
        -- Kaempfst du selbst wieder und vom Boss ist nichts mehr zu sehen,
        -- ist es ein anderer Kampf; sonst spaeter noch einmal nachsehen.
        if not (K.InCombat() and BossGone(f)) then StaleLater(f) return nil end
    end
    local dead = false
    for i = 1, 5 do
        local u = BM.BossUnit(i)
        if u then
            if _G.UnitIsDead and K.Bool(_G.UnitIsDead(u), false) then
                dead = true
            elseif _G.UnitAffectingCombat and K.Bool(_G.UnitAffectingCombat(u), false) then
                return nil
            end
        end
    end
    BM.stats.stale = (BM.stats.stale or 0) + 1
    return BM.Finish((f.killed or dead) and "kill" or nil)
end
function BM.RegenEnabled()
    local f = BM.fight
    if f and f.src == "encounter" then
        if not f.regen then f.regen = Now() StaleLater(f) end
        return nil
    end
    return BM.EngageEnd()
end

--------------------------------------------------
-- Zeitleiste und Warnungen des Spiels
--------------------------------------------------

-- Die Zeitleiste meldet je Faehigkeit eine Tabelle; gelesen wird nur, was
-- offen ist. Name und Symbol gehen roh an Text und Bild (das darf geheim).
-- 1.10.6.0 nach dem Verhalten von DBM: zweiter Wert ist die Restzeit, die
-- gilt vor der Dauer; ein pausiertes Ereignis steht still. Zustaende (laut
-- Client): 0 laeuft, 1 pausiert, 2 fertig, 3 abgebrochen.
function BM.TimelineAdded(info, remaining)
    if type(info) ~= "table" then return nil end
    BM.stats.timeline = BM.stats.timeline + 1
    if not Opt("bossTimeline") then return nil end
    local id = Plain(info.id)
    local dur = Plain(remaining)
    if type(dur) ~= "number" or dur <= 0 then dur = Plain(info.duration) end
    if type(id) ~= "number" or type(dur) ~= "number" or dur <= 0 then
        BM.stats.secret = BM.stats.secret + 1
        return nil
    end
    -- 1.0.8.0 (nach dem Verhalten von BigWigs): Eintraege, die ein Addon
    -- selbst in die Zeitleiste setzt (Quelle 1, "Script"), sind dessen
    -- Leisten - nicht noch einmal. Quelle 2 ist die Probe des Bearbeitungs-
    -- modus: alle mit demselben Namen, darum als Probe benannt.
    local src = Plain(info.source)
    if src == 1 then BM.stats.script = (BM.stats.script or 0) + 1 return nil end
    local name = info.spellName
    if src == 2 then name = "Probe des Spiels" end
    if type(name) == "nil" then name = "Fähigkeit" end
    local t = BM.Start("tl" .. id, name, dur, info.iconFileID, "blue")
    -- Spielraum, um den der Boss die Faehigkeit verzoegern darf: so lange
    -- steht die Leiste auf "jetzt", statt bei 0 zu verschwinden.
    local q = Plain(info.maxQueueDuration)
    if type(q) == "number" and q > 0 then t.queue = math.min(q, BM.QUEUE_MAX) end
    t.soon = true
    t.count = BM.Counts(false)
    if BM.EventState(id) == 1 then t.hold, t.total = dur, dur end
    return true
end

function BM.EventState(id)
    local ET = _G.C_EncounterTimeline
    if not (ET and ET.GetEventState) then return nil end
    local ok, st = pcall(ET.GetEventState, id)
    st = ok and Plain(st) or nil
    return type(st) == "number" and st or nil
end

function BM.TimelineState(id)
    id = Plain(id)
    if type(id) ~= "number" then return nil end
    local t = timers["tl" .. id]
    local st = BM.EventState(id)
    if not t or not st then return nil end
    if st == 2 or st == 3 then BM.Stop("tl" .. id) return "stop" end
    if st == 1 and not t.hold then
        local left = (t.ends or Now()) - Now()
        t.hold, t.total = math.max(0, left), (t.ends or Now()) - t.start
        BM.Refresh()
        return "pause"
    end
    if st == 0 and t.hold then
        local ET = _G.C_EncounterTimeline
        local ok, rem = false, nil
        if ET and ET.GetEventTimeRemaining then ok, rem = pcall(ET.GetEventTimeRemaining, id) end
        rem = ok and Plain(rem) or nil
        local left = type(rem) == "number" and rem or t.hold
        local total = t.total or left
        t.hold, t.total = nil, nil
        t.ends = Now() + left
        t.start = t.ends - total
        BM.Refresh()
        return "resume"
    end
    return nil
end

-- Nach /reload mitten im Kampf: was die Zeitleiste schon hat, nachholen.
function BM.CatchUp()
    local ET = _G.C_EncounterTimeline
    if not (ET and ET.HasActiveEvents and ET.GetEventList and ET.GetEventInfo) then return 0 end
    local ok, has = pcall(ET.HasActiveEvents)
    if not ok or not K.Bool(has, false) then return 0 end
    local okL, list = pcall(ET.GetEventList)
    if not okL or type(list) ~= "table" then return 0 end
    local n = 0
    for _, id in ipairs(list) do
        local okI, info = pcall(ET.GetEventInfo, id)
        local rem
        if ET.GetEventTimeRemaining then
            local okR, r = pcall(ET.GetEventTimeRemaining, id)
            rem = okR and r or nil
        end
        if okI and BM.TimelineAdded(info, rem) then n = n + 1 end
    end
    return n
end

function BM.TimelineRemoved(id)
    id = Plain(id)
    if type(id) == "number" then BM.Stop("tl" .. id) end
end

--------------------------------------------------
-- Zauber der Bosse (1.10.6.0) - was der Client selbst sagt: Name und
-- Dauer des Zaubers. Gibt es auch, wo keine Zeitleiste kommt (Classic,
-- alte Dungeons). Bossrahmen boss1-5; ohne Bossrahmen das Ziel, wenn es
-- ein feindlicher Elitegegner in einer Instanz ist. Gold = unterbrechbar.
--------------------------------------------------

-- 1.0.8.0: gehoert diese Einheit zum laufenden Kampf? Bossrahmen; sonst
-- derselbe GUID wie der erkannte Boss oder eine NPC-Nummer, die zum selben
-- Boss des Kompendiums gehoert (Kaempfe aus mehreren Gegnern: die Sieben,
-- Sneed und sein Schredder). Nur offene Werte - geheim ist "nein".
function BM.IsFightUnit(unit)
    local f = BM.fight
    if not f or type(unit) ~= "string" then return false end
    if unit:match("^boss[1-5]$") then return true end
    if not (_G.UnitExists and K.Bool(_G.UnitExists(unit), false)) then return false end
    local npc, guid = BM.NpcOf(unit)
    if f.guid and guid == f.guid then return true end
    local c = f.codex
    if not (type(c) == "table") then return false end
    if not npc then return BM.LooksLikeBoss(unit, c) end
    local BID = WeintCodex.BossID
    local e = BID and BID.Npc(npc)
    return (e and e.dungeon == c.dungeon and e.boss == c.boss) and true or false
end

-- 1.1.1.0 (Spieler: "Faehigkeiten werden nicht in der Timeline gezeigt"):
-- in Instanzen sind GUID und Name geheim, alte Dungeons haben keine Bossrahmen
-- - der Boss war fuer das Lernen unsichtbar. Ohne Nummer zaehlt eine Einheit
-- als der Boss des laufenden Kampfes, wenn das Spiel sie Boss nennt
-- (UnitIsBossMob) oder sie angreifbar, Elite und genau auf der Stufe dieses
-- Bosses ist (J.BOSS_LEVEL, Bereich ohne Spielraum). Preis: ein Begleiter
-- derselben Stufe zaehlt mit. Adds anderer Stufe (Hamhocks Aufruehrer) nicht.
function BM.LooksLikeBoss(unit, c)
    if _G.UnitIsPlayer and K.Bool(_G.UnitIsPlayer(unit), false) then return false end
    if not (_G.UnitCanAttack and K.Bool(_G.UnitCanAttack("player", unit), false)) then return false end
    if _G.UnitIsBossMob then
        local ok, v = pcall(_G.UnitIsBossMob, unit)
        if ok and Plain(v) == true then return true end
    end
    -- 1.1.2.0: Raidbosse tragen den Totenkopf (Stufe -1); Stufe und
    -- Feindschaft gibt der Client offen heraus, auch wo Name und GUID geheim sind.
    if c.raid then
        local lv = _G.UnitLevel and Plain(_G.UnitLevel(unit))
        return lv == -1
    end
    local J = WeintCodex.DungeonJournal
    local l = J and J.BOSS_LEVEL and J.BOSS_LEVEL[c.dungeon] and J.BOSS_LEVEL[c.dungeon][c.boss]
    if not l then return false end
    local cls = _G.UnitClassification and Plain(_G.UnitClassification(unit))
    if cls ~= "elite" and cls ~= "worldboss" and cls ~= "rareelite" then return false end
    local lv = _G.UnitLevel and Plain(_G.UnitLevel(unit))
    if type(lv) ~= "number" then return false end
    if lv == -1 then return cls == "worldboss" end
    return lv >= l[1] and lv <= (l[2] or l[1])
end

-- Dieselbe Einheit unter zwei Namen (Plakette = Ziel oder Bossrahmen):
-- nur einmal - sonst stuenden zwei Leisten fuer einen Zauber da.
local function Twin(unit)
    if not _G.UnitIsUnit then return false end
    if K.Bool(_G.UnitIsUnit(unit, "target"), false) then return true end
    for i = 1, 5 do
        local u = BM.BossUnit(i)
        if u and K.Bool(_G.UnitIsUnit(unit, u), false) then return true end
    end
    return false
end

function BM.CastUnit(unit)
    if type(unit) ~= "string" then return false end
    if unit:match("^boss[1-5]$") then return true end
    -- 1.0.8.0: der erkannte Boss auch ohne Ziel - ueber Plakette oder Fokus
    -- (vorher nur das eigene Ziel: wer den Boss nicht anvisierte, etwa als
    -- Heiler, sah keine Zauberleiste und lernte keine Zeiten).
    if unit ~= "target" then
        if not (unit:match("^nameplate%d+$") or unit == "focus") then return false end
        return BM.IsFightUnit(unit) and not Twin(unit)
    end
    if BM.IsFightUnit("target") then
        for i = 1, 5 do
            local u = BM.BossUnit(i)
            if u and _G.UnitIsUnit and K.Bool(_G.UnitIsUnit("target", u), false) then return false end
        end
        return true
    end
    if not _G.UnitExists or not K.Bool(_G.UnitExists("target"), false) then return false end
    for i = 1, 5 do
        local u = BM.BossUnit(i)
        if u and _G.UnitIsUnit and K.Bool(_G.UnitIsUnit("target", u), false) then return false end
    end
    if not (_G.UnitCanAttack and K.Bool(_G.UnitCanAttack("player", "target"), false)) then return false end
    if not _G.IsInInstance then return false end
    local _, kind = _G.IsInInstance()
    kind = Plain(kind)
    if kind ~= "party" and kind ~= "raid" then return false end
    local c = _G.UnitClassification and Plain(_G.UnitClassification("target"))
    return c == "worldboss" or c == "elite" or c == "rareelite"
end

--------------------------------------------------
-- WIRKUNG EINER FAEHIGKEIT (1.0.6.11, Wunsch: "dass man irgendwas angezeigt
-- bekommt. Rueckstoesse, Fear etc."). Was ein Zauber tut, sagt der Client in
-- seiner Beschreibung (C_Spell.GetSpellDescription) - WeintCodex liest nur
-- nach, ob dort eines der Worte unten steht. Keine Taktik, keine eigene
-- Angabe: fehlt die Beschreibung oder nennt sie nichts davon, steht nichts
-- da. Reihenfolge = Vorrang; `warn`: gross in der Mitte, wenn der Boss es
-- wirkt (was einen aus dem Spiel nimmt oder wegschiebt).
--------------------------------------------------
BM.EFFECTS = {
    { key = "fear",      label = "Furcht",       warn = true,
      words = { "furcht", "flieh", "entsetzen", "fear", "flee", "horrif", "terrif" } },
    { key = "knockback", label = "Rückstoß",     warn = true,
      words = { "zurückgesto", "zurückgeworfen", "zurückschleuder", "zurückwirft", "zurückstö", "zurückgeschleudert",
                "wegsto", "wegschleuder", "in die luft", "knock", "into the air" } },
    { key = "charm",     label = "Übernahme",    warn = true,
      words = { "bezauber", "gedankenkontrolle", "kontrolle über", "charm", "mind control" } },
    { key = "sleep",     label = "Schlaf",       warn = true, words = { "schlaf", "sleep" } },
    { key = "polymorph", label = "Verwandlung",  warn = true, words = { "verwandelt", "polymorph", "transforms the" } },
    { key = "stun",      label = "Betäubung",    warn = true, words = { "betäub", "stun" } },
    { key = "silence",   label = "Stille",       warn = true, words = { "zum schweigen", "verstumm", "silenc" } },
    { key = "root",      label = "Festgehalten", words = { "bewegungsunfähig", "festgewurzelt", "wurzeln", "immobil", "root" } },
    { key = "disarm",    label = "Entwaffnen",   words = { "entwaffn", "disarm" } },
    { key = "enrage",    label = "Raserei",      words = { "raserei", "wutanfall", "enrag", "frenzy" } },
    { key = "heal",      label = "Heilung",      words = { "heilt", "heals" } },
    { key = "slow",      label = "Verlangsamung", words = { "verlangsamt", "bewegungsgeschwindigkeit", "slow" } },
}
local effectOf = {}      -- [Zauber-ID] = Eintrag aus BM.EFFECTS oder false
BM._effectOf = effectOf

function BM.EffectIn(desc)
    desc = Lower(desc)
    if not desc then return nil end
    for _, e in ipairs(BM.EFFECTS) do
        for _, w in ipairs(e.words) do
            if desc:find(w, 1, true) then return e end
        end
    end
    return nil
end

-- Wirkung eines Zaubers: Eintrag oder nil. Gemerkt wird erst, wenn der
-- Client die Beschreibung nennt (sie laedt manchmal nach).
function BM.EffectOf(spellID)
    if type(spellID) ~= "number" then return nil end
    local hit = effectOf[spellID]
    if type(hit) ~= "nil" then return hit or nil end
    local cs = _G.C_Spell
    if not (cs and cs.GetSpellDescription) then return nil end
    local ok, d = pcall(cs.GetSpellDescription, spellID)
    d = ok and Plain(d) or nil
    if type(d) ~= "string" or d == "" then return nil end
    local e = BM.EffectIn(d)
    effectOf[spellID] = e or false
    return e
end

-- Name mit Wirkung dahinter ("Kriegsdonner · Betäubung").
function BM.Tagged(name, spellID)
    if not Opt("bossEffects") then return name end
    local e = BM.EffectOf(spellID)
    return e and (name .. " · " .. e.label) or name
end

-- Gross warnen, wenn die Wirkung es wert ist. Hoechstens alle 3 s je Zauber.
local effectWarned = {}
function BM.EffectWarn(name, spellID, icon)
    if not (Opt("bossEffects") and Opt("bossWarnings")) then return nil end
    local e = BM.EffectOf(spellID)
    if not (e and e.warn) or type(name) ~= "string" then return nil end
    local now = Now()
    if effectWarned[name] and now - effectWarned[name] < 3 then return nil end
    effectWarned[name] = now
    BM.Warn(e.label .. ": " .. name, icon)
    return e
end

-- Zum Pull: was die bekannten Faehigkeiten dieses Bosses tun, in einer Zeile.
-- Welcher Boss welche Faehigkeit hat, ist Wissensstand aus der Beta - die
-- Wirkung selbst liest der Client.
function BM.EffectSummary(codex)
    local J = WeintCodex.DungeonJournal
    if not (type(codex) == "table" and J and J.Abilities) then return nil end
    local have, out = {}, {}
    for _, id in ipairs(J.Abilities(codex.dungeon, codex.boss) or {}) do
        local e = BM.EffectOf(id)
        if e and not have[e.key] then
            have[e.key] = true
            out[#out + 1] = e.label
        end
    end
    if #out == 0 then return nil end
    return table.concat(out, ", ")
end
function BM.EffectAnnounce()
    local f = BM.fight
    if not (f and f.codex and not f.effectsSaid and Opt("bossEffects") and Opt("bossWarnings")) then return nil end
    f.effectsSaid = true
    local text = BM.EffectSummary(f.codex)
    if not text then return nil end
    BM.Warn("Achtung: " .. text)
    return text
end

function BM.CastStart(unit, channel)
    if not Opt("bossCasts") or not BM.CastUnit(unit) then return nil end
    local fn = channel and _G.UnitChannelInfo or _G.UnitCastingInfo
    if not fn then return nil end
    local name, _, icon, startMS, endMS, a6, a7, a8, a9 = fn(unit)
    BM.stats.casts = BM.stats.casts + 1
    startMS, endMS = Plain(startMS), Plain(endMS)
    if type(name) == "nil" or type(startMS) ~= "number" or type(endMS) ~= "number" or endMS <= startMS then
        BM.stats.castSecret = BM.stats.castSecret + 1
        -- 1.1.1.0: geheim - das Ereignis zaehlt trotzdem fuer die Fenster aus Classic.
        local BTM = WeintCodex.UIBossTimers
        if not channel then secretCast[unit] = Now() end
        if BTM then BTM.Cast(nil, channel, channel and "channel" or "cast") end
        return nil
    end
    -- Kanalisiert: 7. Wert, sonst der 8.: "nicht unterbrechbar".
    local locked = Plain(channel and a7 or a8)
    local left = endMS / 1000 - Now()
    if left <= 0 then return nil end
    -- 1.10.8.0: der Zauber, nicht der Boss - ein langer Bossname frass
    -- sonst den ganzen Platz ("Kriegshaeuptling Rend Schwarzf...").
    local spellID = Plain(channel and a8 or a9)
    local t = BM.Start("cast" .. unit, BM.Tagged(Plain(name), spellID), left, Plain(icon), locked == true and "blue" or "gold")
    t.start = startMS / 1000
    castStarted[unit], castStartedAt[unit] = Plain(name), Now()
    castSpellOf[unit] = Plain(name)
    local rec = BM.LearnCast(unit, Plain(name), Plain(icon), type(spellID) == "number" and spellID or nil, true)
    -- Je Faehigkeit (Seite "Bosse"): eigener Ton beim Wirken, grosse Warnung.
    local e = type(rec) == "table" and type(rec.edit) == "table" and rec.edit or nil
    if not (e and e.mode == "off") then
        BM.Sound("Cast", nil, e and e.castSound)
        if e and e.warn then BM.Warn(BM.Tagged(Plain(name), spellID), Plain(icon))
        else BM.EffectWarn(Plain(name), spellID, Plain(icon)) end
    end
    return true
end

--------------------------------------------------
-- Zeiten aus eigenen Kaempfen (1.10.8.0). BigWigs und DBM bringen je Boss
-- hinterlegte Zeiten mit, von Hand aus Kampfaufzeichnungen - fuer Forever
-- gibt es keine, und ihre sind "All Rights Reserved". WeintCodex misst
-- selbst: je Boss und Zauber der frueheste erste Einsatz nach dem Pull und
-- der kuerzeste Abstand, den der Spieler gesehen hat (SavedData.bossLearn).
-- Daraus Leisten mit "~" - eine eigene Messung, keine Angabe des Spiels.
-- Nur Zauber des Bosses (Bossrahmen oder derselbe Name wie der Kampf),
-- nur offene Namen; Abstaende unter 2 s zaehlen nicht (Doppelmeldungen).
--------------------------------------------------

BM.LEARN_MIN, BM.LEARN_MAX = 2, 30   -- Mindestabstand (s), Faehigkeiten je Boss
BM.SAMPLES = 6                       -- so viele Lebens-/Energiewerte je Faehigkeit
BM.HP_PRE, BM.POWER_PRE = 5, 90      -- "gleich": 5 % vor der Schwelle, ab 90 % Energie
local seen, seenCount = {}, {}       -- Zauber -> letzte Zeit / Anzahl, nur im Kampf
BM.watch = {}                        -- Schwellen dieses Kampfes (Leben, Energie)

-- Leben und Energie des Bosses in Prozent - nur, wenn der Client sie offen
-- herausgibt (12.x verdeckt sie im Kampf womoeglich: dann nil, nie geraten).
function BM.BossVitals()
    local f = BM.fight
    local unit = BM.BossUnit(1)
    if not unit and f and f.name and _G.UnitName and Plain(_G.UnitName("target")) == f.name then unit = "target" end
    -- 1.0.8.0: ohne Ziel der erkannte Boss ueber Fokus oder Plakette.
    if not unit and f and f.guid then
        for _, u in ipairs(BM.CODEX_UNITS) do
            if _G.UnitGUID and Plain(_G.UnitGUID(u)) == f.guid then unit = u break end
        end
    end
    if not unit then return nil, nil end
    local hp, pw
    if _G.UnitHealth and _G.UnitHealthMax then
        local h, m = Plain(_G.UnitHealth(unit)), Plain(_G.UnitHealthMax(unit))
        if type(h) == "number" and type(m) == "number" and m > 0 then hp = h / m * 100 end
    end
    if _G.UnitPower and _G.UnitPowerMax then
        local p, m = Plain(_G.UnitPower(unit)), Plain(_G.UnitPowerMax(unit))
        if type(p) == "number" and type(m) == "number" and m > 0 then pw = p / m * 100 end
    end
    -- Tiefster Stand im Kampf: volle Energie beim Wirken sagt nur etwas,
    -- wenn sie zwischendurch auch leer war (1.10.11.0, Vosh'gajin: immer
    -- volles Mana, 19 Verhexungen - kein Ausloeser).
    if pw and f and (not f.pwMin or pw < f.pwMin) then f.pwMin = pw end
    if not hp then BM.stats.vitalsHidden = (BM.stats.vitalsHidden or 0) + 1 end
    return hp, pw
end

-- 1.0.17.0: Vor 1.0.17.0 lag derselbe Boss je nach Startweg unter
-- "e<Encounter>", "n:<Name>" oder "c:<Dungeon>/<Boss>" - gelernt unter dem
-- einen, gesucht unter dem anderen. Unter dem Schluessel des Kompendiums
-- wird zusammengefuehrt: fruehester Einsatz, kuerzester Abstand, eigene
-- Einstellungen des festen Schluessels gehen vor.
function BM.MergeAlias(all, key, f)
    if type(key) ~= "string" or key:sub(1, 2) ~= "c:" then return 0 end
    local moved = 0
    local alts = { type(f.id) == "number" and ("e" .. f.id) or nil, type(f.name) == "string" and ("n:" .. f.name) or nil }
    for i = 1, 2 do
        local alt = alts[i]
        local src = alt and all[alt]
        if type(src) == "table" then
            local dst = all[key] or {}
            all[key] = dst
            for spell, rec in pairs(src) do
                local have = dst[spell]
                if spell == "_pulls" then
                    -- unten addiert
                elseif type(have) ~= "table" or type(rec) ~= "table" then
                    if have == nil then dst[spell] = rec end
                elseif spell:sub(1, 1) ~= "_" then
                    if rec.first and (not have.first or rec.first < have.first) then have.first = rec.first end
                    if rec.gap and (not have.gap or rec.gap < have.gap) then have.gap = rec.gap end
                    have.n = (have.n or 0) + (rec.n or 0)
                    have.id, have.icon = have.id or rec.id, have.icon or rec.icon
                    if rec.cast then have.cast = true end
                    if have.edit == nil then have.edit = rec.edit end
                end
            end
            if type(src._pulls) == "number" then dst._pulls = (tonumber(dst._pulls) or 0) + src._pulls end
            all[alt] = nil
            moved = moved + 1
        end
    end
    return moved
end

function BM.LearnStore(create)
    local sd = WeintCodex.SavedData
    local f = BM.fight
    if type(sd) ~= "table" or not f then return nil end
    -- Ein Boss des Kompendiums hat einen festen Schluessel - egal, ob der
    -- Kampf ueber ENCOUNTER_START, Bossrahmen oder den Abgleich begann.
    local key = BM.FightKey(f)
    if not key then return nil end
    if type(sd.bossLearn) == "table" then BM.MergeAlias(sd.bossLearn, key, f) end
    if create then
        sd.bossLearn = sd.bossLearn or {}
        local st = sd.bossLearn[key] or {}
        sd.bossLearn[key] = st
        if type(f.name) == "string" then st._name = f.name end
        if type(f.instance) == "string" then st._inst = f.instance end
        if type(f.codex) == "table" then st._codex = f.codex.dungeon .. "/" .. f.codex.boss end
        if _G.time then st._last = _G.time() end
    end
    return sd.bossLearn and sd.bossLearn[key]
end

local function Keep(list, v)
    v = math.floor(v + 0.5)
    list[#list + 1] = v
    while #list > BM.SAMPLES do table.remove(list, 1) end
end

-- Vorschlag aus den Messungen - nur ein Vorschlag, der Spieler legt fest.
--   power: jedes Mal bei (fast) voller Energie/Mana
--   hp:    hoechstens einmal je Kampf, immer bei etwa demselben Leben
--   timer: sonst
function BM.Suggest(rec, st)
    if type(rec) ~= "table" then return "timer" end
    local pw, hp = rec.pw, rec.hp
    local drains = type(st) == "table" and type(st._pwMin) == "number" and st._pwMin < 50
    if drains and type(pw) == "table" and #pw >= 2 then
        local all = true
        for _, v in ipairs(pw) do if v < 95 then all = false break end end
        if all then return "power" end
    end
    if type(hp) == "table" and #hp >= 2 and (rec.maxPull or 99) <= 1 then
        local lo, hi = 100, 0
        for _, v in ipairs(hp) do lo, hi = math.min(lo, v), math.max(hi, v) end
        if hi - lo <= 6 and hi < 97 then return "hp", hi end
    end
    return "timer"
end

-- Was gilt: Festgelegtes vor Gemessenem.
function BM.Effective(rec, st)
    local e = type(rec) == "table" and type(rec.edit) == "table" and rec.edit or nil
    local mode = e and e.mode or "auto"
    local sugMode, sugHp = BM.Suggest(rec, st)
    if mode == "auto" then mode = sugMode end
    local hp = e and e.hp or sugHp
    if mode == "hp" and not hp then mode = "timer" end
    -- Reihenfolge: eigene Einstellung, eigene Messung, Messung anderer (1.10.13.0).
    local sh = BM.SharedOf(rec, st)
    local first = (e and e.first) or rec.first or (sh and sh.first)
    local gap = (e and e.gap) or rec.gap or (sh and sh.gap)
    return mode, first, gap, hp, e and e.sound
end

-- Was andere Spieler fuer diese Faehigkeit gemessen haben (ui/bossshare.lua).
function BM.SharedOf(rec, st)
    local BS = WeintCodex.UIBossShare
    if not (BS and BS.Shared) or type(rec) ~= "table" or type(rec.id) ~= "number" or type(st) ~= "table" then return nil end
    return BS.Shared(st._codex, rec.id)
end

-- 1.10.14.0 (Wunsch): wichtige Faehigkeiten laut von 5 herunterzaehlen.
-- Eigene Aufnahmen (media/sounds/count_N.ogg, .github/scripts/make_count_sounds.py).
BM.COUNT_PATH = "Interface\\AddOns\\WeintCodex\\media\\sounds\\count_"
function BM.Count(n)
    if not Opt("bossSound") or not BM.Here() then return nil end
    if not _G.PlaySoundFile then return nil end
    pcall(_G.PlaySoundFile, BM.COUNT_PATH .. n .. ".ogg", K.Get(KEY, "bossChannel") or "Master")
    return n
end
-- Zaehlt diese Faehigkeit? Grundeinstellung "alle", sonst nur "wichtig" markierte.
function BM.Counts(important)
    local m = K.Get(KEY, "bossCount")
    if m == "all" then return true end
    return m == "important" and important and true or false
end

-- 1.10.16.0: was oefter als alle 8 s kommt (Faeuste, Treffer einer Aura),
-- ist Dauerfeuer, kein Timer - keine Leiste, keine Zeitleiste.
BM.SPAM_GAP = 8
local function Predict(spell, secs, icon, sound, gap, soonSecs, important)
    if not secs or secs <= 0 then return end
    if gap and gap < BM.SPAM_GAP then return end
    local st = BM.LearnStore()
    local rec = type(st) == "table" and st[spell] or nil
    local t = BM.Start("nx" .. spell, "~ " .. BM.Tagged(spell, type(rec) == "table" and rec.id or nil), secs, icon, "textMuted")
    t.soon, t.learned, t.sound, t.gap, t.soonSecs = true, true, sound, gap, soonSecs
    t.count = BM.Counts(important)
    -- 1.1.30.0: erster Einsatz selbst gemessen, der Abstand noch nicht - danach
    -- kam nichts mehr. Jetzt uebernimmt der Bestand (ui/bosstimers.lua).
    if not gap then
        local v = t._v
        t.onEnd = function() if t._v == v then BM.Resume(spell) end end
    end
end
BM.Predict = Predict
-- Die Faehigkeit hat keine Leiste mehr: gibt es eine Vorhersage aus dem Bestand?
function BM.Resume(spell, at)
    local BTM = WeintCodex.UIBossTimers
    return BTM and BTM.Resume(spell, at) or nil
end

-- 1.10.13.0 (Beta-Test: "~ und wirklicher Cast doppelt"): waehrend der Boss
-- wirkt, steht nur die echte Zauberleiste. Die Vorhersage fuer den
-- naechsten Einsatz wartet, bis der Zauber zu Ende ist (BM.CastStop).
local pending = {}       -- Zauber -> { at, gap, icon, sound, soon }
BM.pending = pending
-- 1.1.13.0: kam das Ende der Zauberleiste nie (Plakette verschwunden,
-- Ereignis fuer eine andere Einheit), wartete die Vorhersage dieser
-- Faehigkeit bis zum Kampfende - und im Ablauf auch alles danach. So
-- lange laeuft keine Zauberleiste eines Bosses.
BM.PENDING_MAX = 15
function BM.FlushPending(spell)
    local p = spell and pending[spell]
    if not p then return nil end
    pending[spell] = nil
    if p.seq then BM.SeqPlan() return true end
    Predict(spell, p.gap - (Now() - p.at), p.icon, p.sound, p.gap, p.soon, p.count)
    return true
end
-- Im Takt der Zahlen: haengengebliebene Wartende freigeben (keine Tabelle).
function BM.FlushStale(now)
    local spell = next(pending)
    while spell do
        local p = pending[spell]
        local nxt = next(pending, spell)
        if p and now - (p.since or now) >= BM.PENDING_MAX then
            BM.stats.stale = (BM.stats.stale or 0) + 1
            BM.FlushPending(spell)
        end
        spell = nxt
    end
end

local function Spells(store)
    local n = 0
    for k, v in pairs(store) do if type(v) == "table" and type(k) == "string" and k:sub(1, 1) ~= "_" then n = n + 1 end end
    return n
end

function BM.LearnCast(unit, spell, icon, spellID, casting)
    local f = BM.fight
    if f and type(spell) ~= "string" then f._hidden = (f._hidden or 0) + 1 BM.stats.learnHidden = (BM.stats.learnHidden or 0) + 1 end
    if not f or not Opt("bossLearn") or type(spell) ~= "string" or spell == "" or spell:sub(1, 1) == "_" then return nil end
    local isBoss = type(unit) == "string" and (unit:match("^boss[1-5]$") or BM.IsFightUnit(unit))
    if not isBoss then
        local who = _G.UnitName and Plain(_G.UnitName(unit))
        if type(who) ~= "string" or who ~= f.name then return nil end
    end
    local store = BM.LearnStore(true)
    if not store then return nil end
    f._casts = (f._casts or 0) + 1
    local rec = store[spell]
    if type(rec) ~= "table" then
        if Spells(store) >= BM.LEARN_MAX then return nil end
        rec = {}
        store[spell] = rec
    end
    if type(icon) == "number" then rec.icon = icon end
    if type(spellID) == "number" and spellID > 0 then rec.id = spellID end
    -- 1.10.18.0 (Beta-Test Glubtok, "doppelt und dreifach"): hat die
    -- Faehigkeit eine Zauberleiste, zaehlt nur die Leiste. Ein Sofort-
    -- "Erfolg" gleichen Namens danach sind Treffer der Aura, kein Einsatz.
    if casting then rec.cast = true elseif rec.cast then return rec end
    local now = Now()
    local last = seen[spell]
    -- Derselbe Zauber ueber mehrere Einheiten (boss1, target, Plakette) oder
    -- sein Treffer kurz danach: einmal gezaehlt.
    if last and now - last < BM.LEARN_MIN then return rec end
    if not last then
        local off = math.floor((now - f.start) * 10 + 0.5) / 10
        if off >= 0 and (not rec.first or off < rec.first) then rec.first = off end
    else
        local gap = math.floor((now - last) * 10 + 0.5) / 10
        if gap >= BM.LEARN_MIN and (not rec.gap or gap < rec.gap) then rec.gap = gap end
    end
    seen[spell] = now
    seenCount[spell] = (seenCount[spell] or 0) + 1
    -- 1.10.17.0: Ablauf des Kampfes (welcher Zauber wann), fuer den naechsten Pull.
    f._seqS = f._seqS or {}
    f._seqT = f._seqT or {}
    if #f._seqS < BM.SEQ_MAX then
        f._seqS[#f._seqS + 1] = spell
        f._seqT[#f._seqT + 1] = math.floor((now - f.start) * 10 + 0.5) / 10
    end
    rec.n = (rec.n or 0) + 1
    local hp, pw = BM.BossVitals()
    if hp then rec.hp = rec.hp or {} Keep(rec.hp, hp) end
    if pw then rec.pw = rec.pw or {} Keep(rec.pw, pw) end
    local mode, _, gap, _, sound = BM.Effective(rec, store)
    local e = type(rec.edit) == "table" and rec.edit or nil
    if mode == "timer" and BM.SeqCast(spell, now) then
        BM.Stop("nx" .. spell)
        if casting then pending[spell] = { seq = true, since = now } else BM.SeqPlan() end
    elseif mode == "timer" then
        if casting then
            BM.Stop("nx" .. spell)
            if gap then pending[spell] = { at = now, since = now, gap = gap, icon = rec.icon, sound = sound, soon = e and e.soon, count = e and e.count } end
        elseif gap then
            Predict(spell, gap, rec.icon, sound, gap, e and e.soon, e and e.count)
        else
            BM.Stop("nx" .. spell)
            BM.Resume(spell, now)
        end
    else
        BM.Stop("nx" .. spell)
        for _, w in ipairs(BM.watch) do
            if w.spell == spell and w.kind == "power" then w.armed = false end
        end
    end
    return rec
end

-- Zum Pull: was von frueheren Kaempfen gegen diesen Boss bekannt ist -
-- Zeit, Lebensschwelle oder volle Energie, je Faehigkeit.
function BM.LearnStart()
    for k in pairs(seen) do seen[k] = nil end
    for k in pairs(seenCount) do seenCount[k] = nil end
    for k in pairs(pending) do pending[k] = nil end
    for i = #BM.watch, 1, -1 do BM.watch[i] = nil end
    BM.seqPlay = nil
    if not Opt("bossLearn") then return 0 end
    -- Angelegt schon zum Pull: auch ein Boss, der nichts wirkt, steht danach
    -- unter "Bosse".
    local store = BM.LearnStore(true)
    if not store then return 0 end
    local BS = WeintCodex.UIBossShare
    if BS and BS.MergeInto then BS.MergeInto(store) end
    local n = BM.SeqStart(store)
    for spell, rec in pairs(store) do
        if type(rec) == "table" and type(spell) == "string" and spell:sub(1, 1) ~= "_" then
            local mode, first, gap, hp, sound = BM.Effective(rec, store)
            local e = type(rec.edit) == "table" and rec.edit or nil
            if mode == "timer" and BM.seqPlay and BM.seqPlay.has[spell] then
                -- schon im Ablauf
            elseif mode == "timer" and first then
                Predict(spell, first - (Now() - BM.fight.start), rec.icon, sound, gap, e and e.soon, e and e.count)
                n = n + 1
            elseif mode == "hp" or mode == "power" then
                BM.watch[#BM.watch + 1] = { spell = spell, kind = mode, at = hp, icon = rec.icon, sound = sound, armed = true }
                n = n + 1
            end
        end
    end
    -- 1.1.1.0: was der Spieler noch nicht gemessen hat, aus den Skripten von Classic.
    local BTM = WeintCodex.UIBossTimers
    if BTM and BM.fight then n = n + BTM.Start() end
    if BM.fight then BM.fight._pred = n end
    return n
end

-- Ende des Kampfes: wie oft je Kampf, Zahl der Kaempfe.
function BM.LearnEnd()
    if not BM.fight then return end
    local store = BM.LearnStore(false)
    if not store then return end
    store._pulls = (store._pulls or 0) + 1
    local f = BM.fight
    if f.pwMin and (not store._pwMin or f.pwMin < store._pwMin) then store._pwMin = math.floor(f.pwMin + 0.5) end
    for spell, c in pairs(seenCount) do
        local rec = store[spell]
        if type(rec) == "table" then rec.maxPull = math.max(rec.maxPull or 0, c) end
    end
    -- Der laengste Kampf zeigt den meisten Ablauf.
    local dur = Now() - f.start
    if f._seqS and #f._seqS >= BM.SEQ_MIN then
        local old = type(store._seq) == "table" and tonumber(store._seq.d) or 0
        local old_v = type(store._seq) == "table" and store._seq.v
        if old_v ~= BM.SEQ_V then old = 0 end
        if dur >= old then store._seq = { v = BM.SEQ_V, d = math.floor(dur + 0.5), s = f._seqS, t = f._seqT } end
    end
    BM.seqPlay = nil
end

--------------------------------------------------
-- 1.10.17.0 (Wunsch): Ablauf eines frueheren Kampfes von oben nach unten -
-- wechseln sich Faehigkeiten ab (Glubtok: Frost-/Flammenfaeuste), steht jede
-- mit ihrem Zaehler da, "Frostfäuste (3)". Jeder wirkliche Einsatz richtet
-- den Ablauf neu aus (Verschiebung), ein ausgelassener wird uebersprungen.
--------------------------------------------------
BM.SEQ_MAX, BM.SEQ_MIN, BM.SEQ_AHEAD = 200, 3, 6
-- 2 seit 1.10.18.0: aeltere Ablaeufe zaehlten Aura-Treffer mit und gelten nicht.
BM.SEQ_V = 2

-- Eigener Ablauf vor dem anderer Spieler (ui/bossshare.lua).
function BM.SeqOf(store)
    if type(store) ~= "table" then return nil end
    local q = store._seq
    if type(q) == "table" and q.v == BM.SEQ_V then return q, "own" end
    local BS = WeintCodex.UIBossShare
    if BS and BS.SharedSeq then
        local sh = BS.SharedSeq(store._codex, store)
        if sh then return sh, "shared" end
    end
    return nil
end

function BM.SeqStart(store)
    local q = BM.SeqOf(store)
    if type(q) ~= "table" or type(q.s) ~= "table" or type(q.t) ~= "table" or #q.s < BM.SEQ_MIN then return 0 end
    local has = {}
    for i = 1, #q.s do
        local sp = q.s[i]
        local rec = store[sp]
        local e = type(rec) == "table" and type(rec.edit) == "table" and rec.edit or nil
        -- Eigene Zeiten (zuerst/Abstand) gelten vor dem Ablauf.
        if type(sp) == "string" and type(q.t[i]) == "number" and type(rec) == "table"
            and not (e and (e.first or e.gap)) and BM.Effective(rec, store) == "timer" then
            has[sp] = true
        end
    end
    local n = 0
    for _ in pairs(has) do n = n + 1 end
    if n == 0 then return 0 end
    BM.seqPlay = { s = q.s, t = q.t, shift = 0, pos = 0, has = has, store = store }
    BM.SeqPlan()
    return n
end

-- Ein wirklicher Einsatz: passender naechster Eintrag im Ablauf.
function BM.SeqCast(spell, now)
    local P, f = BM.seqPlay, BM.fight
    if not P or not f or not P.has[spell] then return false end
    for j = P.pos + 1, #P.s do
        if P.s[j] == spell then
            P.pos = j
            P.shift = (now - f.start) - P.t[j]
            return true
        end
    end
    return false
end

-- Je Faehigkeit der naechste Eintrag als Leiste, die weiteren fuer die Zeitleiste.
function BM.SeqPlan()
    local P, f = BM.seqPlay, BM.fight
    if not P or not f then return 0 end
    local now, base = Now(), f.start + P.shift
    local made = 0
    for spell in pairs(P.has) do
        local t
        local occ = 0
        for j = 1, P.pos do if P.s[j] == spell then occ = occ + 1 end end
        for j = P.pos + 1, #P.s do
            if P.s[j] == spell then
                occ = occ + 1
                local label = "~ " .. spell .. " (" .. occ .. ")"
                if not t then
                    if pending[spell] then break end
                    local rec = P.store[spell]
                    local e = type(rec.edit) == "table" and rec.edit or nil
                    local _, _, _, _, sound = BM.Effective(rec, P.store)
                    t = BM.Start("nx" .. spell, label, math.max(0.1, base + P.t[j] - now), rec.icon, "textMuted")
                    t.soon, t.learned, t.sound, t.soonSecs = true, true, sound, e and e.soon
                    t.count = BM.Counts(e and e.count)
                    t.seqJ, t.nexts, t.nextLabels = j, {}, {}
                    made = made + 1
                elseif #t.nexts < BM.SEQ_AHEAD then
                    t.nexts[#t.nexts + 1] = base + P.t[j]
                    t.nextLabels[#t.nextLabels + 1] = label
                else
                    break
                end
            end
        end
        if not t and not pending[spell] then
            -- 1.1.30.0: der gemerkte Ablauf ist zu Ende (der Kampf dauert laenger
            -- als der gemerkte): weiter mit dem eigenen Abstand, sonst mit
            -- dem Bestand - vorher verschwanden hier alle Leisten.
            local cur = timers["nx" .. spell]
            if cur and cur.seqJ then BM.Stop("nx" .. spell) cur = nil end
            if not cur then
                local rec = P.store[spell]
                local e = type(rec) == "table" and type(rec.edit) == "table" and rec.edit or nil
                local _, _, gap, _, sound = BM.Effective(rec, P.store)
                if gap and gap >= BM.SPAM_GAP then
                    local at = (seen[spell] or now) + gap
                    while at <= now do at = at + gap end
                    Predict(spell, at - now, type(rec) == "table" and rec.icon or nil, sound, gap, e and e.soon, e and e.count)
                else
                    BM.Resume(spell, seen[spell])
                end
            end
        end
    end
    return made
end

-- Im Takt der Zahlen (0,1 s): Schwellen pruefen. Keine Tabelle je Takt.
function BM.CheckWatches()
    if not BM.fight or #BM.watch == 0 then return end
    local hp, pw = BM.BossVitals()
    for _, w in ipairs(BM.watch) do
        local fire
        if w.kind == "hp" and hp and w.armed and hp <= w.at + BM.HP_PRE then
            w.armed, fire = false, string.format("~ %s (%d %%)", w.spell, w.at)
        elseif w.kind == "power" and pw then
            if w.armed and pw >= BM.POWER_PRE then
                w.armed, fire = false, "~ " .. w.spell .. " (Energie voll)"
            elseif not w.armed and pw < 50 then
                w.armed = true
            end
        end
        if fire then
            local t = BM.Start("nx" .. w.spell, fire, 8, w.icon, "textMuted")
            t.forceEmph, t.noTrack, t.learned = true, true, true
            BM.Sound("Soon", nil, w.sound)
        end
    end
end

function BM.LearnForget(key)
    local sd = WeintCodex.SavedData
    if type(sd) == "table" then
        if key and sd.bossLearn then sd.bossLearn[key] = nil else sd.bossLearn = nil end
    end
    for k in pairs(timers) do if type(k) == "string" and k:find("^nx") then timers[k] = nil end end
    BM.Refresh()
end

-- Sofortzauber (ohne Zauberleiste): UNIT_SPELLCAST_SUCCEEDED. Ein Zauber
-- mit Leiste meldet am Ende auch "erfolgreich" - der zaehlt schon beim Start.
function BM.CastSucceeded(unit, spellID)
    if type(unit) ~= "string" or not BM.fight then return nil end
    local name
    spellID = Plain(spellID)
    if type(spellID) == "number" then
        if _G.C_Spell and _G.C_Spell.GetSpellName then
            local ok, n = pcall(_G.C_Spell.GetSpellName, spellID)
            name = ok and Plain(n) or nil
        elseif _G.GetSpellInfo then
            local ok, n = pcall(_G.GetSpellInfo, spellID)
            name = ok and Plain(n) or nil
        end
    end
    local BTM = WeintCodex.UIBossTimers
    if type(name) ~= "string" then
        if BM.CastUnit(unit) then
            BM.LearnCast(unit, nil)
            -- Ende einer Zauberleiste mit geheimem Namen: beim Start gezaehlt.
            local at = secretCast[unit]
            secretCast[unit] = nil
            if at and Now() - at < 15 then return nil end
            if BTM then BTM.Cast(spellID, nil, "instant") end
        end
        return nil
    end
    if BTM and BM.CastUnit(unit) then BTM.Cast(spellID) end
    -- Dieselbe Leiste, die gerade lief (Ende eines gewirkten Zaubers): schon
    -- gezaehlt. Nach 15 s gilt der Vermerk nicht mehr (unterbrochen o. ae.).
    if castStarted[unit] == name and Now() - (castStartedAt[unit] or 0) < 15 then
        castStarted[unit] = nil
        return nil
    end
    local icon
    if _G.C_Spell and _G.C_Spell.GetSpellTexture then
        local ok, i = pcall(_G.C_Spell.GetSpellTexture, spellID)
        icon = ok and Plain(i) or nil
    end
    local rec = BM.LearnCast(unit, name, icon, spellID)
    -- Sofortzauber des Bosses (keine Leiste): die Wirkung wenigstens nennen.
    if rec and not rec.cast and not (type(rec.edit) == "table" and rec.edit.mode == "off") then
        BM.EffectWarn(name, spellID, icon)
    end
    return rec
end
BM.castStarted = castStarted

function BM.CastStop(unit)
    if type(unit) ~= "string" then return nil end
    local spell = castSpellOf[unit]
    castSpellOf[unit] = nil
    secretCast[unit] = nil
    if spell then
        BM.FlushPending(spell)
        -- Ohne eigenen Abstand (auch: unterbrochen) weiter mit dem Bestand.
        if BM.fight and not timers["nx" .. spell] then BM.Resume(spell, castStartedAt[unit]) end
    end
    if timers["cast" .. unit] then BM.Stop("cast" .. unit) return true end
    return nil
end

-- Emotes und Fluestern der Bosse (RAID_BOSS_EMOTE/WHISPER) - der Text des
-- Spiels, "%s" mit dem Namen gefuellt, wo er offen ist.
function BM.Emote(text, who)
    BM.stats.emotes = BM.stats.emotes + 1
    if type(text) == "nil" then return nil end
    local plain = Plain(text)
    if type(plain) == "string" then
        plain = plain:gsub("|T.-|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        if plain:find("%s", 1, true) then
            local n = Plain(who)
            local ok, out = pcall(string.format, plain, type(n) == "string" and n or "")
            if ok then plain = out end
        end
        text = plain
    end
    BM.Sound("Warn")
    if not Opt("bossWarnings") then return nil end
    BM.Warn(text)
    return true
end

-- 1.0.8.0 (nach dem Verhalten von BigWigs): die eigene Anzeige der
-- Warnungen im Spiel aus, solange WeintCodex sie gross zeigt - ueber
-- PF.SetCVar (alter Wert gemerkt, beim Abschalten zurueck, nur wenn noch
-- unserer steht). Kennt der Client die Einstellung nicht: nichts.
BM.GAME_WARN_CVAR = "encounterWarningsEnabled"
function BM.ApplyGameWarnings()
    local PF = WeintCodex.UIProfile
    if not (PF and PF.SetCVar and PF.Release) then return nil end
    if K.IsActive(KEY) and Opt("bossWarnings") and Opt("bossGameWarnOff") then
        return PF.SetCVar(BM.GAME_WARN_CVAR, "0", KEY)
    end
    if PF.Record and PF.Record(BM.GAME_WARN_CVAR) then return PF.Release(BM.GAME_WARN_CVAR) end
    return false
end

-- Der Ton kommt auch ohne die grosse Anzeige - beides ist einzeln
-- einstellbar.
function BM.Warning(info)
    BM.stats.warnings = BM.stats.warnings + 1
    if type(info) ~= "table" then return nil end
    BM.Sound("Warn")
    if not Opt("bossWarnings") then return nil end
    local text = info.text
    if type(text) == "nil" then text = info.spellName end
    if type(text) == "nil" then return nil end
    BM.Warn(text, Plain(info.iconFileID))
    return true
end

-- Probekampf: Pull, Faehigkeit mit Vorwarnung, Warnung, Sieg - jeder Ton
-- so, wie er eingestellt ist (auch wenn "Wo" gerade nicht passt; der
-- Hauptschalter gilt). Nichts wird gesendet, kein Countdown des Spiels.
function BM.Demo()
    local function play(event) if Opt("bossSound") then BM.Sound(event, true) end end
    local pull = BM.Start("demoPull", "Pull (Probe)", 4, nil, "accent")
    pull.onEnd = function()
        play("Pull")
        local ab = BM.Start("demoSkill", "Fähigkeit des Bosses (Probe)", 6, 136116, "blue")
        ab.soon, ab.demo = true, true
        ab.onEnd = function()
            BM.Warn("Warnung des Spiels (Probe)", 136116)
            play("Warn")
            local fin = BM.Start("demoEnd", "Kampf (Probe)", 4, nil, "textMuted")
            fin.onEnd = function()
                play("Kill")
                Say("Probe zu Ende – so klingt ein Sieg. Ein Wipe hätte seinen eigenen Ton.")
            end
        end
    end
    BM.Refresh()
    return true
end

--------------------------------------------------
-- /wcui bosse (1.1.1.0): was der Client offen sagt und wie erkannt wurde.
--------------------------------------------------
local function EntryText(e)
    if type(e) ~= "table" then return "kein Boss" end
    return string.format("%s/%s (%s)%s", tostring(e.dungeon), tostring(e.boss), tostring(e.de or e.en or "?"),
        e.part and " · Teil des Kampfes" or "")
end
function BM.Report()
    local out = {}
    local function add(t) out[#out + 1] = t end
    local BID = WeintCodex.BossID
    if not BID then add("Boss-Erkennung nicht geladen.") return out end
    local set, iid = BID.Here()
    local list = {}
    for d in pairs(set or {}) do list[#list + 1] = d end
    table.sort(list)
    add(string.format("Bosse-Bericht · Instanz %s · Nummer %s → %s", tostring(BM.InstanceName()), tostring(iid),
        #list > 0 and table.concat(list, ", ") or "keine Instanz des Codex"))
    local n, e, i = BID.Counts()
    local learned = 0
    local sd = WeintCodex.SavedData
    for _ in pairs(type(sd) == "table" and type(sd.bossEnc) == "table" and sd.bossEnc or {}) do learned = learned + 1 end
    add(string.format("Bestand: %d NPC-Nummern, %d Encounter-Nummern (+%d gelernt), %d Instanzen", n, e, learned, i))
    add(string.format("Bosskämpfe aktiv: %s · ENCOUNTER_START gezählt: %d", K.IsActive(KEY) and "ja" or "nein",
        BM.stats.encounters or 0))
    -- 1.1.10.2: haengt das Spiel im Bosskampf (kein ENCOUNTER_END)?
    local prog = "unbekannt"
    if type(_G.IsEncounterInProgress) == "function" then
        local ok, v = pcall(_G.IsEncounterInProgress)
        prog = ok and tostring(K.Plain(v)) or "Fehler"
    end
    add(string.format("Bosskampf laut Spiel: %s · eigener Kampf: %s · ohne ENCOUNTER_END beendet: %d", prog,
        BM.fight and (BM.fight.src or "?") or "keiner", BM.stats.stale or 0))
    local le = BM.lastEnc
    if le then
        add(string.format("Letzter ENCOUNTER_START: Nummer %s · Name %s · %s · über %s", tostring(le.id),
            tostring(le.name), EntryText(le.codex), tostring(le.how or "nichts")))
    else
        add("Letzter ENCOUNTER_START: keiner seit dem Laden")
    end
    local f = BM.fight
    add("Laufender Kampf: " .. (f and string.format("%s · Schlüssel %s · Quelle %s", tostring(f.name),
        tostring(BM.FightKey(f)), tostring(f.src)) or "keiner"))
    for _, u in ipairs({ "target", "focus", "mouseover", "boss1", "boss2", "boss3" }) do
        local r = BID.Probe(u)
        if r.exists then
            add(string.format("%s: GUID %s · Name %s · NPC %s · Stufe %s · %s%s → %s%s", u, r.guid, r.name,
                tostring(r.npc), tostring(r.level), tostring(r.class),
                type(r.bossMob) == "boolean" and (" · Boss laut Client: " .. (r.bossMob and "ja" or "nein")) or "",
                EntryText(r.entry), r.how and (" über " .. r.how) or ""))
        end
    end
    local BTM = WeintCodex.UIBossTimers
    if BTM then
        local nc, nl, nn = BTM.Count()
        add(string.format("Zeiten: %d Bosse aus Classic, %d aus dem Live-Spiel, %d gemessen ohne feste Zeit · Kämpfe mit Vorhersage: %d · Zauber zugeordnet: %d · nicht eindeutig: %d · Fenster verpasst, weitergerechnet: %d%s",
            nc, nl or 0, nn or 0, BTM.stats.started, BTM.stats.synced, BTM.stats.unmatched, BTM.stats.skipped or 0,
            f and string.format(" · dieser Kampf: %d Fähigkeiten (%s)", f._classic or 0,
                f._timerNone and "Live, gemessen: keine feste Zeit"
                or (f._timerKind == "live" and "Live" or (f._timerKind and "Classic" or "keine"))) or ""))
    end
    add(string.format("Zauber gesehen: %d · davon ohne offene Zeit: %d · ohne offenen Namen: %d%s", BM.stats.casts or 0,
        BM.stats.castSecret or 0, BM.stats.learnHidden or 0,
        f and string.format(" · in diesem Kampf gelernt: %d", f._casts or 0) or ""))
    local BT = WeintCodex.UIBossTarget
    for _, line in ipairs(BT and BT.Report and BT.Report() or {}) do add(line) end
    if not BID.Probe("target").exists then add("Kein Ziel – für den Abgleich einen Boss anvisieren.") end
    return out
end

--------------------------------------------------
-- Ereignisse
--------------------------------------------------

local ev = CreateFrame("Frame")
for _, e in ipairs({ "START_PLAYER_COUNTDOWN", "CANCEL_PLAYER_COUNTDOWN", "CHAT_MSG_ADDON",
        "ENCOUNTER_START", "ENCOUNTER_END", "ENCOUNTER_TIMELINE_EVENT_ADDED",
        "ENCOUNTER_TIMELINE_EVENT_REMOVED", "ENCOUNTER_WARNING", "PLAYER_LOGIN", "PLAYER_REGEN_DISABLED",
        "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED", "INSTANCE_ENCOUNTER_ENGAGE_UNIT", "BOSS_KILL",
        "PLAYER_REGEN_ENABLED", "RAID_BOSS_EMOTE", "RAID_BOSS_WHISPER", "PLAYER_TARGET_CHANGED",
        "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED",
        "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_SUCCEEDED",
        "UNIT_THREAT_LIST_UPDATE", "NAME_PLATE_UNIT_ADDED", "UNIT_HEALTH" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", WeintCodex.Measured("Bosskämpfe", function(_, event, a1, a2, a3, a4, a5)
    if event == "PLAYER_LOGIN" then
        local CI = _G.C_ChatInfo
        local reg = (CI and CI.RegisterAddonMessagePrefix) or _G.RegisterAddonMessagePrefix
        if reg then pcall(reg, "BigWigs") pcall(reg, "D5") end
        pcall(BM.ApplyGameWarnings)
        return
    end
    if event == "PLAYER_REGEN_DISABLED" then
        if setupOn then BM.Setup(false) end
        -- Bossrahmen, die schon vor dem Kampf da waren: jetzt kaempft er.
        -- Sonst: ein Boss des Kompendiums im Ziel oder auf einer Plakette?
        if K.IsActive(KEY) then
            if not BM.Engage() and not BM.CodexScan() then BM.ScanSoon() end
        end
        return
    end
    if not K.IsActive(KEY) then return end
    if event == "START_PLAYER_COUNTDOWN" then
        BM.stats.countdowns = BM.stats.countdowns + 1
        local left = Plain(a2)
        local by = Plain(a5)
        BM.PullBar(type(left) == "number" and left or nil, type(by) == "string" and by:match("^[^-]+") or nil)
    elseif event == "CANCEL_PLAYER_COUNTDOWN" then
        BM.Stop("pull")
    elseif event == "CHAT_MSG_ADDON" then
        BM.Heard(Plain(a1), Plain(a2), Plain(a4))
    elseif event == "ENCOUNTER_START" then
        BM.EncounterStart(a1, a2, a3)
    elseif event == "ENCOUNTER_END" then
        BM.EncounterEnd(a1, a2, a3, a4, a5)
    elseif event == "ENCOUNTER_TIMELINE_EVENT_ADDED" then
        BM.TimelineAdded(a1, a2)
    elseif event == "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED" then
        BM.TimelineState(a1)
    elseif event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        BM.Engage()
    elseif event == "BOSS_KILL" then
        BM.BossKill()
    elseif event == "PLAYER_REGEN_ENABLED" then
        BM.RegenEnabled()
    elseif event == "RAID_BOSS_EMOTE" or event == "RAID_BOSS_WHISPER" then
        BM.Emote(a1, a2)
    elseif event == "PLAYER_TARGET_CHANGED" then
        BM.CastStop("target")
        if BM.MaybeOver() then BM.CodexEngage("target") end
    elseif event == "UNIT_THREAT_LIST_UPDATE" or event == "NAME_PLATE_UNIT_ADDED" then
        if BM.MaybeOver() then BM.CodexEngage(a1) end
    elseif event == "UNIT_HEALTH" then
        if BM.fight and BM.fight.src == "codex" then BM.CodexHealth(a1) end
    elseif event == "UNIT_SPELLCAST_START" then
        BM.CastStart(a1, false)
    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        BM.CastStart(a1, true)
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        BM.CastSucceeded(a1, a3)
    elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_FAILED"
        or event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        BM.CastStop(a1)
    elseif event == "ENCOUNTER_TIMELINE_EVENT_REMOVED" then
        BM.TimelineRemoved(a1)
    elseif event == "ENCOUNTER_WARNING" then
        BM.Warning(a1)
    end
end))
BM.ev = ev

-- /pull und /break - nur, wenn kein anderes Addon (BigWigs, DBM) sie hat.
function BM.RegisterSlash()
    local hash = _G.hash_SlashCmdList
    local list = _G.SlashCmdList
    if type(list) ~= "table" then return end
    if not (hash and hash["/PULL"]) and not list.BIGWIGSPULL and not list.DEADLYBOSSMODSPULL then
        _G.SLASH_WEINTCODEXPULL1 = "/pull"
        list.WEINTCODEXPULL = function(msg) if K.IsActive(KEY) and Opt("bossPull") then BM.Pull(msg ~= "" and msg or nil) end end
    end
    if not (hash and hash["/BREAK"]) and not list.BIGWIGSBREAK then
        _G.SLASH_WEINTCODEXBREAK1 = "/break"
        list.WEINTCODEXBREAK = function(msg) if K.IsActive(KEY) and Opt("bossPull") then BM.Break(msg ~= "" and msg or nil) end end
    end
    -- Immer frei: eigene Namen.
    _G.SLASH_WEINTCODEXPULL2 = "/wcpull"
    list.WEINTCODEXPULL = list.WEINTCODEXPULL or function(msg) if K.IsActive(KEY) and Opt("bossPull") then BM.Pull(msg ~= "" and msg or nil) end end
    _G.SLASH_WEINTCODEXBREAK2 = "/wcbreak"
    list.WEINTCODEXBREAK = list.WEINTCODEXBREAK or function(msg) if K.IsActive(KEY) and Opt("bossPull") then BM.Break(msg ~= "" and msg or nil) end end
end
BM.RegisterSlash()

-- Fuer /wcui prüfen.
function BM.StatusLine()
    local s = BM.stats
    return string.format("Bosskämpfe: %d Kämpfe (+%d über Bossrahmen, +%d über das Kompendium), %d Fähigkeiten aus der Zeitleiste (%d ohne offene Dauer), %d Zauber von Bossen (%d verdeckt), %d Warnungen, %d Emotes, %d Countdowns, %d Timer anderer Bossmods",
        s.encounters, s.engaged, s.codex or 0, s.timeline, s.secret, s.casts, s.castSecret, s.warnings, s.emotes, s.countdowns, s.heard)
        .. BM.LastLine()
end

-- Letzter Kampf, fuer /wcui pruefen: unter welchem Schluessel, wie begonnen,
-- was gelernt und was zum Pull vorhergesagt wurde.
function BM.LastLine()
    local l = BM.last
    if not l then return ". Noch kein Kampf seit dem Laden" end
    return string.format(". Letzter Kampf: %s über %s, %d Zauber gelernt, %d verdeckt, %d vorhergesagt, %d Fähigkeiten bekannt",
        tostring(l.key or "ohne Schlüssel"), tostring(l.src), l.casts, l.hidden, l.pred, l.known)
end

--------------------------------------------------
-- Einstellungen
--------------------------------------------------

local function off(k) return function() return not K.Get(KEY, k) end end
local SOUND_NONE = { { value = "none", text = "Kein Ton" } }
local function SoundItems() local FA = WeintCodex.UIFireAlarm return FA and FA.Items(true) or SOUND_NONE end
local function Preview(v)
    local FA = WeintCodex.UIFireAlarm
    if v ~= "none" and v ~= "" and FA then FA.Preview(v, K.Get(KEY, "bossChannel") or "Master") end
end
-- Eine Auswahl spielt den Ton einmal vor - so hoert man, was man waehlt.
local function Sound(event, label, description)
    local key = "bossSnd" .. event
    return { type = "dropdown", label = label, key = key, items = SoundItems, disabled = off("bossSound"),
             tooltip = description, set = function(v) K.Set(KEY, key, v) Preview(v) end }
end

-- Reiter 1: was angezeigt wird.
local function BuildGeneral(B)
    B:Section("Pull und Pause", "/pull 10 startet den Countdown des Spiels – die ganze Gruppe sieht ihn, auch ohne WeintCodex. /break 5 ist eine Pause von fünf Minuten, nur für dich. 0 bricht ab. Haben BigWigs oder DBM die Befehle schon, heißen sie /wcpull und /wcbreak.")
    B:Row({ type = "toggle", label = "Pull- und Pausenleiste", key = "bossPull" },
          { type = "toggle", label = "Timer von BigWigs und DBM zeigen", key = "bossListen", disabled = off("bossPull"),
            description = "Startet jemand mit diesen Addons einen Pull oder eine Pause, erscheint die Leiste auch bei dir. WeintCodex hört nur zu." })
    B:Section("Kampf", "Wie lange der Bosskampf läuft, und am Ende „besiegt in 3:12“ mit deiner Bestzeit für diesen Boss – oder „Wipe nach …“.")
    B:Row({ type = "toggle", label = "Bestzeit und Kampfdauer im Chat", key = "bossFight" },
          { type = "button", label = "Probe", text = "Probekampf abspielen", onClick = BM.Demo,
            tooltip = "Pull, Fähigkeit mit Vorwarnung, Warnung und Sieg – mit deinen Tönen, in gut 14 Sekunden. Nur bei dir." })
    local SP = WeintCodex.UISplits
    if SP then SP.BuildSection(B) end
    B:Section("Was das Spiel meldet", "Nur, was das Spiel selbst sagt – eigene Taktiken gibt es nicht. Die Zeitleiste der Fähigkeiten kommt nur bei Kämpfen, für die das Spiel eine hat; in alten Dungeons und auf Classic-Servern bleiben die Zauber, die ein Boss gerade wirkt, und seine Emotes. Was ankam, zeigt /wcui prüfen.")
    B:Row({ type = "toggle", label = "Fähigkeiten als Leisten", key = "bossTimeline",
            description = "Aus der Zeitleiste des Spiels – mit Pausen, wie das Spiel sie meldet." },
          { type = "toggle", label = "Zauber der Bosse als Leisten", key = "bossCasts",
            description = "Was ein Boss gerade wirkt, mit Restzeit. Ohne Bossrahmen auch dein Ziel, wenn es ein Elitegegner in einer Instanz ist. Gold heißt: unterbrechbar." })
    B:Row({ type = "toggle", label = "Warnungen groß in der Mitte", key = "bossWarnings",
            description = "Warnungen und Emotes der Bosse – das Spiel zeigt sie auch selbst; das hier ist eine zweite, größere Anzeige." },
          { type = "toggle", label = "Zeiten aus eigenen Kämpfen lernen", key = "bossLearn",
            description = "Wann ein Boss was wirkt, gemessen in deinen Kämpfen. Solche Leisten tragen ein „~“. Einstellen je Boss unter „Bosse“." })
    B:Row({ type = "toggle", label = "Warnungen des Spiels ausblenden", key = "bossGameWarnOff", disabled = off("bossWarnings"),
            set = function(v) K.Set(KEY, "bossGameWarnOff", v) BM.ApplyGameWarnings() end,
            description = "Dann stehen sie nur einmal da – groß von WeintCodex. Ausschalten stellt die Einstellung des Spiels zurück." },
          { type = "toggle", label = "Wirkung nennen (Furcht, Rückstoß …)", key = "bossEffects",
            description = "Hinter dem Namen einer Fähigkeit steht, was sie tut – gelesen aus der Beschreibung des Spiels. Furcht, Rückstoß, Betäubung und Ähnliches erscheinen zusätzlich groß in der Mitte, und zum Pull eine Zeile mit dem, was dieser Boss kann." })
end

-- Reiter 2: Leisten und Zeitleiste.
local function BuildBars(B)
    local function look(k) return function(v) K.Set(KEY, k, v) BM.ApplyLook() end end
    B:Section("Leisten", "Am einfachsten direkt an den Leisten: Testleisten laufen, du ziehst sie an ihren Platz und stellst daneben ein – wie bei BigWigs und DBM.")
    B:Row({ type = "button", label = "Einrichten", text = "Leisten einstellen", kind = "primary",
            onClick = function() BM.Setup(true) end },
          { type = "toggle", label = "Was gleich dran ist, groß extra", key = "bossEmph", set = look("bossEmph"),
            description = "In den letzten Sekunden springt eine Leiste größer und rot an einen eigenen Platz." })
    B:Row({ type = "slider", label = "Breite", key = "bossBarW", min = 160, max = 420, step = 10, set = look("bossBarW") },
          { type = "slider", label = "Höhe", key = "bossBarH", min = 14, max = 32, step = 1, set = look("bossBarH") })
    B:Row({ type = "dropdown", label = "Neue Leisten", key = "bossGrow", set = look("bossGrow"), items = {
                { value = "down", text = "Nach unten anhängen" }, { value = "up", text = "Nach oben anhängen" } } },
          { type = "dropdown", label = "Symbol", key = "bossIcon", set = look("bossIcon"), items = {
                { value = "left", text = "Links" }, { value = "right", text = "Rechts" }, { value = "none", text = "Ohne" } } })
    B:Section("Zeitleiste", "Eine senkrechte Spur neben den Leisten: jede Fähigkeit wandert als Symbol nach unten, unten ist „jetzt“. Im Bosskampf bleibt sie stehen.")
    B:Row({ type = "toggle", label = "Zeitleiste von oben nach unten", key = "bossTrack", set = look("bossTrack") },
          { type = "dropdown", label = "Zeitleiste zeigt", key = "bossTrackSecs", set = look("bossTrackSecs"), items = {
                { value = 15, text = "die nächsten 15 Sekunden" }, { value = 30, text = "die nächsten 30 Sekunden" },
                { value = 60, text = "die nächste Minute" } } })
    B:Advanced()
    B:Row({ type = "slider", label = "Schrift", key = "bossFont", min = 9, max = 16, step = 1, set = look("bossFont") },
          { type = "slider", label = "Höchstens so viele Leisten", key = "bossMax", min = 3, max = BM.MAX_ROWS, step = 1, set = look("bossMax") })
    B:Row({ type = "dropdown", label = "Leiste", key = "bossFill", set = look("bossFill"), items = {
                { value = "drain", text = "Leert sich" }, { value = "fill", text = "Füllt sich" } } },
          { type = "slider", label = "„Gleich dran“ ab Sekunden", key = "bossEmphSecs", min = 2, max = 10, step = 1, set = look("bossEmphSecs") })
    B:Row({ type = "slider", label = "Höhe der Zeitleiste", key = "bossTrackH", min = 160, max = 500, step = 10, set = look("bossTrackH") },
          { type = "slider", label = "Schrift der großen Warnung", key = "bossWarnSize", min = 16, max = 40, step = 2, set = look("bossWarnSize") })
    B:Row({ type = "slider", label = "Große Warnung steht", key = "bossWarnTime", min = 2, max = 8, step = 1,
            format = function(v) return v .. " s" end },
          { type = "empty" })
    B:EndAdvanced()
end

-- Reiter 3: Toene.
local function BuildSounds(B)
    B:Section("Töne", "Für jeden Anlass ein eigener Ton – oder „Kein Ton“. Eine Auswahl spielt ihn einmal vor; dabei sind die Memes, deine eigenen Töne aus der Companion und Töne des Spiels. Ein langer Ton wird nicht vom nächsten unterbrochen. Einzelne Fähigkeiten bekommen eigene Töne unter „Bosse“.")
    B:Row({ type = "toggle", label = "Töne bei Bosskämpfen", key = "bossSound",
            description = "Schaltet alle Töne auf einmal." },
          { type = "dropdown", label = "Wo", key = "bossWhere", disabled = off("bossSound"), items = {
                { value = "all",      text = "Überall" },
                { value = "group",    text = "Nur in einer Gruppe" },
                { value = "instance", text = "Nur in Dungeons und Schlachtzügen" } } })
    B:Row(Sound("Pull", "Wenn der Pull endet"), Sound("Break", "Wenn die Pause endet"))
    B:Row(Sound("Soon", "Kurz vor einer Fähigkeit", "Wenn die Leiste einer Fähigkeit fast abgelaufen ist – aus der Zeitleiste oder aus deinen Messungen."),
          { type = "dropdown", label = "So früh vorher", key = "bossSoonSecs", disabled = off("bossSound"), items = {
                { value = 2, text = "2 Sekunden vorher" }, { value = 3, text = "3 Sekunden vorher" },
                { value = 5, text = "5 Sekunden vorher" } } })
    B:Row(Sound("Cast", "Wenn ein Boss zu zaubern beginnt", "Bei jedem Zauber mit Leiste – bei Bossen, die viel wirken, oft."),
          Sound("Warn", "Bei Warnung oder Emote", "Kommt auch ohne die große Anzeige. Das Spiel hat oft schon einen eigenen Ton dafür."))
    B:Row(Sound("Kill", "Wenn der Boss fällt"), Sound("Wipe", "Bei einem Wipe"))
    B:Row({ type = "dropdown", label = "Laut herunterzählen (5 … 1)", key = "bossCount", disabled = off("bossSound"), items = {
                { value = "off",       text = "Aus" },
                { value = "important", text = "Nur wichtige Fähigkeiten" },
                { value = "all",       text = "Alle Fähigkeiten" } },
            tooltip = "Wichtig markierst du je Fähigkeit unter „Bosse“.",
            set = function(v) K.Set(KEY, "bossCount", v) if v ~= "off" then BM.Count(3) end end },
          { type = "empty" })
    B:Row({ type = "dropdown", label = "Lautstärke über", key = "bossChannel", disabled = off("bossSound"), items = {
                { value = "Master", text = "Gesamtlautstärke" },
                { value = "SFX",    text = "Effekte" },
                { value = "Dialog", text = "Dialog" } },
            tooltip = "Welcher Regler in den Toneinstellungen des Spiels diese Töne lauter oder leiser macht. Gesamtlautstärke hört man auch, wenn Effekte stumm sind." },
          { type = "empty" })
end

--------------------------------------------------
-- Reiter 4: Bosse - je Boss und Faehigkeit festlegen, wann und wie sie
-- angekuendigt wird. Grundlage ist die eigene Messung (SavedData.bossLearn);
-- was der Spieler eintraegt (rec.edit), gilt davor.
-- 1.1.8.0 (Wunsch: "wie DBM oder BigWigs: nach der Bossauswahl eine
-- Auflistung der Faehigkeiten, individuell einstellen - Toene, wichtige
-- Meldung, Countdown"): Bereich -> Instanz -> Boss aus dem Kompendium, auch
-- ohne eigenen Kampf; die Faehigkeiten kommen zusaetzlich aus dem Bestand
-- (data/boss_abilities.lua, `abilities` in data/raids.lua, die Zeiten in
-- data/boss_timers_*.lua) - nur Zaubernummern, Name und Symbol vom Client.
-- Eine Faehigkeit, die noch nie gesehen wurde, steht erst mit der ersten
-- Einstellung in SavedData.bossLearn (BM.RecOf).
--------------------------------------------------

BM.sel = { band = nil, inst = nil, boss = nil, spell = nil }
BM.listPage = 1
local NO_INST = "Ohne Instanz"

local function SpellName(id)
    local BTM = WeintCodex.UIBossTimers
    return BTM and BTM.SpellName and BTM.SpellName(id) or nil
end
local function SpellIcon(id)
    local BTM = WeintCodex.UIBossTimers
    return BTM and BTM.SpellIcon and BTM.SpellIcon(id) or nil
end
local function DeName(code)
    local BID = WeintCodex.BossID
    local d, b
    if type(code) == "string" then d, b = code:match("^([^/]+)/(.+)$") end
    return d and BID and BID.DeName and BID.DeName(d, b) or nil
end

BM.BANDS = {
    { value = "low",   text = "Dungeons bis Stufe 29" },
    { value = "mid",   text = "Dungeons Stufe 30–49" },
    { value = "high",  text = "Dungeons ab Stufe 50" },
    { value = "raid",  text = "Schlachtzüge" },
    { value = "other", text = "Weitere – selbst gemessen" },
}

-- Alle Instanzen des Kompendiums mit ihren Bossen, einmal gebaut.
local catalog
function BM.Catalog()
    if catalog then return catalog end
    catalog = { inst = {}, byId = {}, boss = {} }
    local function Add(id, name, bosses, band, lvl)
        if type(id) ~= "string" or catalog.byId[id] or type(bosses) ~= "table" or #bosses == 0 then return end
        local inst = { value = "d:" .. id, id = id, name = type(name) == "string" and name or id, band = band, lvl = lvl, bosses = {} }
        for i, b in ipairs(bosses) do
            if type(b) == "table" and type(b.id) == "string" then
                local code = id .. "/" .. b.id
                inst.bosses[#inst.bosses + 1] = { value = "c:" .. code, code = code,
                    text = DeName(code) or b.name or b.id, order = tonumber(b.order) or i }
                catalog.boss[code] = inst
            end
        end
        table.sort(inst.bosses, function(a, b) if a.order ~= b.order then return a.order < b.order end return a.text < b.text end)
        catalog.byId[id] = inst
        catalog.inst[#catalog.inst + 1] = inst
    end
    for _, list in ipairs({ _G.WeintCodex_Dungeons or {}, _G.WeintCodex_ClassicDungeons or {} }) do
        for _, d in ipairs(list) do
            local lvl = tonumber(d.minLevel) or 0
            Add(d.id, d.name, d.bosses, lvl < 30 and "low" or lvl < 50 and "mid" or "high", lvl)
        end
    end
    local RD = WeintCodex.RaidData
    for _, r in ipairs(RD and RD.All and RD.All() or {}) do Add(r.id, r.name, r.bosses, "raid", 60) end
    table.sort(catalog.inst, function(a, b) if a.lvl ~= b.lvl then return a.lvl < b.lvl end return a.name < b.name end)
    return catalog
end

function BM.Bosses()
    local sd = WeintCodex.SavedData
    return type(sd) == "table" and type(sd.bossLearn) == "table" and sd.bossLearn or {}
end
-- "Dungeon/Boss" eines gemessenen Bosses (oder eines Schluessels "c:...").
function BM.CodeOf(key, st)
    if type(st) == "table" and type(st._codex) == "string" then return st._codex end
    return type(key) == "string" and key:match("^c:(.+)$") or nil
end
-- Name im Client -> Instanz des Kompendiums: aus gemessenen Bossen, die
-- beides kennen, und aus der Instanz, in der du gerade bist.
local function InstMap()
    local m, rev, votes = {}, {}, {}
    -- Mehrheit der Bosse je Name (ein falsch erkannter Boss kippt nichts),
    -- bei Gleichstand die kleinere Kennung - nie die Reihenfolge von pairs.
    for _, st in pairs(BM.Bosses()) do
        if type(st) == "table" and type(st._inst) == "string" then
            local d = type(st._codex) == "string" and st._codex:match("^([^/]+)/")
            if d and BM.Catalog().byId[d] then
                local v = votes[st._inst] or {}
                votes[st._inst] = v
                v[d] = (v[d] or 0) + 1
            end
        end
    end
    for name, v in pairs(votes) do
        local best, bn
        for d, n in pairs(v) do
            if not bn or n > bn or (n == bn and d < best) then best, bn = d, n end
        end
        m[name] = best
        if not rev[best] or name < rev[best] then rev[best] = name end
    end
    local here = BM.InstanceName()
    local BID = WeintCodex.BossID
    if type(here) == "string" and not m[here] and BID and BID.Here then
        local ok, set = pcall(BID.Here)
        if ok and type(set) == "table" then
            for _, inst in ipairs(BM.Catalog().inst) do
                if set[inst.id] then m[here] = inst.id rev[inst.id] = rev[inst.id] or here break end
            end
        end
    end
    return m, rev
end
local function InstOf(st, map)
    local code = BM.CodeOf(nil, st)
    local d = code and code:match("^([^/]+)/")
    if d and BM.Catalog().byId[d] then return "d:" .. d end
    local i = type(st._inst) == "string" and st._inst or NO_INST
    if map and map[i] then return "d:" .. map[i] end
    return "i:" .. i
end
BM.InstOf = InstOf
-- Anzeigename einer Instanz: wie im Client, wenn bekannt, sonst das Kompendium.
function BM.InstText(value, rev)
    if type(value) ~= "string" then return "" end
    local d = value:match("^d:(.+)$")
    if not d then return value:sub(3) end
    if not rev then local _ _, rev = InstMap() end
    local inst = BM.Catalog().byId[d]
    return rev[d] or (inst and inst.name) or d
end
function BM.HereInst()
    local here = BM.InstanceName()
    if type(here) ~= "string" then return nil end
    local map = InstMap()
    return map[here] and ("d:" .. map[here]) or ("i:" .. here)
end
local function BandOf(value)
    local d = type(value) == "string" and value:match("^d:(.+)$")
    local inst = d and BM.Catalog().byId[d]
    return inst and inst.band or "other"
end
BM.BandOf = BandOf

function BM.BandItems()
    local out = {}
    for _, b in ipairs(BM.BANDS) do
        local any = b.value ~= "other"
        if not any then
            local map = InstMap()
            for _, st in pairs(BM.Bosses()) do
                if type(st) == "table" and InstOf(st, map):sub(1, 2) == "i:" then any = true break end
            end
        end
        if any then out[#out + 1] = { value = b.value, text = b.text } end
    end
    return out
end
-- Instanzen des gewaehlten Bereichs: das Kompendium nach Stufe; unter
-- "Weitere" was gemessen wurde und zu keiner Instanz des Kompendiums passt,
-- zuletzt besucht zuerst. Wo du gerade bist, steht "(hier)".
function BM.InstItems()
    local band = BM.sel.band
    local map, rev = InstMap()
    local here = BM.HereInst()
    local out = {}
    if band == "other" then
        local last = {}
        for _, st in pairs(BM.Bosses()) do
            if type(st) == "table" then
                local v = InstOf(st, map)
                if v:sub(1, 2) == "i:" then last[v] = math.max(last[v] or 0, tonumber(st._last) or 0) end
            end
        end
        for v, t in pairs(last) do
            out[#out + 1] = { value = v, text = (v == here) and (v:sub(3) .. " (hier)") or v:sub(3), last = (v == here) and math.huge or t }
        end
        table.sort(out, function(a, b) if a.last ~= b.last then return a.last > b.last end return a.value < b.value end)
        return out
    end
    for _, inst in ipairs(BM.Catalog().inst) do
        if inst.band == band then
            local text = BM.InstText(inst.value, rev)
            out[#out + 1] = { value = inst.value, text = (inst.value == here) and (text .. " (hier)") or text }
        end
    end
    return out
end
-- Bosse einer Instanz: die des Kompendiums in seiner Reihenfolge, dazu
-- gemessene, die das Kompendium nicht kennt.
function BM.BossItems()
    local out, have = {}, {}
    local d = type(BM.sel.inst) == "string" and BM.sel.inst:match("^d:(.+)$")
    local inst = d and BM.Catalog().byId[d]
    for _, b in ipairs(inst and inst.bosses or {}) do
        local st = BM.Bosses()[b.value]
        out[#out + 1] = { value = b.value, text = (type(st) == "table" and type(st._name) == "string") and st._name or b.text, order = b.order }
        have[b.value] = true
    end
    local map = InstMap()
    for key, st in pairs(BM.Bosses()) do
        if type(st) == "table" and not have[key] and InstOf(st, map) == BM.sel.inst then
            local code = BM.CodeOf(key, st)
            if not (code and BM.Catalog().boss[code]) then
                out[#out + 1] = { value = key, text = type(st._name) == "string" and st._name or key, order = 999 }
            end
        end
    end
    table.sort(out, function(a, b) if a.order ~= b.order then return a.order < b.order end return a.text < b.text end)
    return out
end

-- Zaubernummern aus dem Bestand fuer einen Boss: Zeiten (boss_timers_*),
-- Faehigkeiten der Dungeons (boss_abilities) und der Schlachtzuege (raids).
local raidAbil
function BM.CatalogSpells(code)
    local out, seen = {}, {}
    if type(code) ~= "string" then return out end
    local function add(id) if type(id) == "number" and id > 0 and not seen[id] then seen[id] = true out[#out + 1] = id end end
    local BTM = WeintCodex.UIBossTimers
    local d, b = code:match("^([^/]+)/(.+)$")
    local list = BTM and BTM.Of and d and BTM.Of({ dungeon = d, boss = b })
    for _, e in ipairs(type(list) == "table" and list or {}) do add(e[1]) end
    for _, id in ipairs((WeintCodex.BossAbilities or {})[code] or {}) do add(id) end
    if not raidAbil then
        raidAbil = {}
        local RD = WeintCodex.RaidData
        for _, r in ipairs(RD and RD.All and RD.All() or {}) do
            for _, rb in ipairs(r.bosses or {}) do
                if type(rb.abilities) == "table" then raidAbil[r.id .. "/" .. rb.id] = rb.abilities end
            end
        end
    end
    for _, id in ipairs(raidAbil[code] or {}) do add(id) end
    return out
end
-- Was der Bestand ueber die Zeit eines Zaubers weiss (ein Eintrag aus
-- ui/bosstimers.lua) und woher ("live" = von Spielern gesammelt, "classic").
function BM.CatalogEntry(code, id)
    local BTM = WeintCodex.UIBossTimers
    local d, b
    if type(code) == "string" then d, b = code:match("^([^/]+)/(.+)$") end
    if not (d and BTM and BTM.Of and type(id) == "number") then return nil end
    local list, kind = BTM.Of({ dungeon = d, boss = b })
    for _, e in ipairs(type(list) == "table" and list or {}) do
        if e[1] == id then return e, kind end
    end
    return nil
end
local function Span(lo, hi)
    local function s(v) return (string.format("%.1f", v):gsub("%.0$", ""):gsub("%.", ",")) end
    if not hi or hi <= lo then return s(lo) .. " s" end
    return s(lo) .. "–" .. s(hi) .. " s"
end
-- Die Vorhersage in Worten ("zuerst nach 5–20 s, dann alle 6–30 s").
function BM.CatalogText(e)
    if type(e) ~= "table" then return nil end
    if e[2] == "hp" then return "unter " .. tostring(e[3]) .. " % Leben" end
    if e[2] == "after" then
        local n = SpellName(e[3])
        return "nach " .. (n or "einem anderen Zauber") .. " (" .. Span(e[4] or 0, e[5]) .. ")"
    end
    if e[2] == "seq" then return "zu festen Zeiten nach dem Pull" end
    if type(e[2]) ~= "number" then return nil end
    local t = "zuerst nach " .. Span(e[2], e[3])
    if (e[4] or 0) > 0 then t = t .. ", dann alle " .. Span(e[4], e[5]) end
    return t
end
BM.KIND_TEXT = { live = "von Spielern gesammelt", classic = "aus Classic" }

function BM.SpellItems()
    local key = BM.sel.boss
    local st = key and BM.Bosses()[key]
    local out, have = {}, {}
    if type(st) == "table" then
        for spell, rec in pairs(st) do
            if type(rec) == "table" and type(spell) == "string" and spell:sub(1, 1) ~= "_" then
                out[#out + 1] = { value = spell, text = spell, id = rec.id, first = rec.first or 9999 }
                have[spell] = true
            end
        end
    end
    local code = BM.CodeOf(key, st)
    for _, id in ipairs(BM.CatalogSpells(code)) do
        local name = SpellName(id)
        if name and not have[name] then
            have[name] = true
            local e = BM.CatalogEntry(code, id)
            out[#out + 1] = { value = name, text = name, id = id, catalog = true,
                first = (e and type(e[2]) == "number" and e[2]) or 9999.5 }
        end
    end
    table.sort(out, function(a, b) if a.first ~= b.first then return a.first < b.first end return a.text < b.text end)
    return out
end

-- Speicher eines Bosses; `create` legt ihn an (Boss des Kompendiums mit
-- Schluessel und Namen - der erste Kampf ergaenzt Instanz und Zeit).
function BM.StoreOf(key, create)
    local sd = WeintCodex.SavedData
    if type(sd) ~= "table" or type(key) ~= "string" then return nil end
    local st = type(sd.bossLearn) == "table" and sd.bossLearn[key] or nil
    if st or not create then return st end
    sd.bossLearn = sd.bossLearn or {}
    st = {}
    local code = key:match("^c:(.+)$")
    if code then st._codex, st._name = code, DeName(code) end
    sd.bossLearn[key] = st
    return st
end
-- Eine Faehigkeit: gemessen oder eingestellt aus dem Speicher; aus dem
-- Bestand, nie gesehen, als Entwurf, der erst mit der ersten Einstellung
-- gespeichert wird (Edit(rec, true)).
local draftOf = setmetatable({}, { __mode = "k" })
local drafts = {}
function BM.RecOf(boss, spell, create)
    if type(boss) ~= "string" or type(spell) ~= "string" then return nil end
    local st = BM.Bosses()[boss]
    local rec = type(st) == "table" and st[spell]
    if type(rec) == "table" then return rec, st end
    local id
    for _, sid in ipairs(BM.CatalogSpells(BM.CodeOf(boss, st))) do
        if SpellName(sid) == spell then id = sid break end
    end
    if not id then return nil, st end
    local dk = boss .. "\1" .. spell
    rec = drafts[dk]
    if not rec then
        rec = { id = id, icon = SpellIcon(id) }
        drafts[dk], draftOf[rec] = rec, { boss, spell, dk }
    end
    if create then BM.Keep(rec) return rec, BM.Bosses()[boss] end
    return rec, st
end
-- Entwurf -> Speicher.
function BM.Keep(rec)
    local o = rec and draftOf[rec]
    if not o then return false end
    local st = BM.StoreOf(o[1], true)
    if not st then return false end
    if type(st[o[2]]) ~= "table" then st[o[2]] = rec end
    draftOf[rec], drafts[o[3]] = nil, nil
    return true
end
function BM.IsDraft(rec) return rec ~= nil and draftOf[rec] ~= nil end

-- Vorbelegt: die Instanz, in der du bist, sonst die des zuletzt gekaempften
-- Bosses, sonst die erste des Kompendiums; darin der zuletzt gekaempfte
-- Boss, sonst der erste. Eine gueltige Wahl bleibt.
function BM.FixSelection()
    local function has(items, v) for _, it in ipairs(items) do if it.value == v then return true end end return false end
    local map = InstMap()
    if not BM.sel.inst then
        local here, best, bestT = BM.HereInst(), nil, nil
        if here and here:sub(1, 2) == "d:" then
            best = here
        elseif here then
            for _, st in pairs(BM.Bosses()) do
                if type(st) == "table" and InstOf(st, map) == here then best = here break end
            end
        end
        if not best then
            for _, st in pairs(BM.Bosses()) do
                local t = type(st) == "table" and tonumber(st._last) or nil
                if t and (not bestT or t > bestT) then best, bestT = InstOf(st, map), t end
            end
        end
        if not best and BM.Catalog().inst[1] then best = BM.Catalog().inst[1].value end
        BM.sel.inst, BM.sel.boss, BM.sel.spell = best, nil, nil
    end
    BM.sel.band = BandOf(BM.sel.inst)
    if not has(BM.InstItems(), BM.sel.inst) then
        local insts = BM.InstItems()
        BM.sel.inst, BM.sel.boss, BM.sel.spell = insts[1] and insts[1].value, nil, nil
    end
    local bosses = BM.BossItems()
    if not has(bosses, BM.sel.boss) then
        local best, bestT
        for _, it in ipairs(bosses) do
            local st = BM.Bosses()[it.value]
            local t = type(st) == "table" and tonumber(st._last) or nil
            if t and (not bestT or t > bestT) then best, bestT = it.value, t end
        end
        BM.sel.boss, BM.sel.spell, BM.listPage = best or (bosses[1] and bosses[1].value), nil, 1
    end
    local BS = WeintCodex.UIBossShare
    local st = BM.sel.boss and BM.Bosses()[BM.sel.boss]
    if BS and BS.MergeInto and type(st) == "table" then BS.MergeInto(st) end
    local spells = BM.SpellItems()
    if not has(spells, BM.sel.spell) then BM.sel.spell = spells[1] and spells[1].value or nil end
end
function BM.SelRec()
    local rec, st = BM.RecOf(BM.sel.boss, BM.sel.spell)
    return rec, st
end
-- Bereich gewaehlt: erste Instanz darin (die, in der du bist, wenn sie dazu gehoert).
function BM.SelectBand(v)
    BM.sel.band = v
    local here = BM.HereInst()
    local insts = BM.InstItems()
    local pick = insts[1] and insts[1].value
    for _, it in ipairs(insts) do if it.value == here then pick = here end end
    BM.sel.inst, BM.sel.boss, BM.sel.spell, BM.listPage = pick, nil, nil, 1
end

local function Secs(v) return v and (string.format("%.1f", v):gsub("%.0$", ""):gsub("%.", ",")) .. " s" or "–" end
local function IsEmpty(t) for _ in pairs(t) do return false end return true end
local function Times(n) return (n == 1) and "1 Kampf" or (tostring(n or 0) .. " Kämpfe") end
local function Range(list, unit)
    if type(list) ~= "table" or #list == 0 then return nil end
    local lo, hi = 100, 0
    for _, v in ipairs(list) do lo, hi = math.min(lo, v), math.max(hi, v) end
    return (lo == hi) and (lo .. unit) or (lo .. "–" .. hi .. unit)
end
-- Alle Messdaten einer Faehigkeit (1.10.13.0: auch die anderer Spieler).
function BM.Measured(rec, st)
    if not rec then return "" end
    local lines = {}
    if (rec.n or 0) > 0 then
        local parts = { "Du: " .. tostring(rec.n) .. "× gesehen in " .. Times(st and st._pulls or 0) }
        parts[#parts + 1] = "zuerst nach " .. Secs(rec.first)
        parts[#parts + 1] = rec.gap and ("frühestens alle " .. Secs(rec.gap)) or "Abstand noch unbekannt"
        if rec.maxPull then parts[#parts + 1] = "bis " .. rec.maxPull .. "× je Kampf" end
        local hp, pw = Range(rec.hp, " %"), Range(rec.pw, " %")
        parts[#parts + 1] = hp and ("Leben beim Wirken " .. hp) or "Leben nicht offen gemeldet"
        if pw then parts[#parts + 1] = "Energie/Mana " .. pw end
        if rec.id then parts[#parts + 1] = "Zauber " .. rec.id end
        lines[#lines + 1] = table.concat(parts, " · ") .. "."
    else
        lines[#lines + 1] = "Du hast diese Fähigkeit noch nicht gesehen."
    end
    -- 1.1.8.0: was der Bestand ueber sie weiss.
    local code = BM.CodeOf(BM.sel.boss, st)
    local e, kind = BM.CatalogEntry(code, rec.id)
    local ct = BM.CatalogText(e)
    if ct then
        lines[#lines + 1] = "Vorhersage (" .. (BM.KIND_TEXT[kind] or "von Spielern gesammelt") .. "): " .. ct .. "."
    elseif (rec.n or 0) == 0 then
        lines[#lines + 1] = "Keine Zeit bekannt: angekündigt wird sie, sobald der Boss sie wirkt und das Spiel den Namen nennt (in Dungeons oft nicht)."
    end
    local sh = BM.SharedOf(rec, st)
    if sh then
        lines[#lines + 1] = "Andere Spieler (" .. sh.players .. "): zuerst nach " .. Secs(sh.first)
            .. (sh.gap and (" · alle " .. Secs(sh.gap)) or "") .. " · zusammen " .. sh.n .. "× gesehen (Median)."
    end
    return table.concat(lines, "\n")
end

-- Kopfzeile eines Bosses: Siege/Wipes dieses Charakters, Bestzeit, Kaempfe.
function BM.BossSummary(key, st)
    if type(st) ~= "table" or (not st._pulls and not BM.TallyOf(key)) then
        -- 1.1.8.0: Boss aus dem Kompendium, noch nie gekaempft.
        return "Noch kein Kampf gegen diesen Boss gemessen. Die Fähigkeiten sind von Spielern gesammelt, Namen und Symbole kommen vom Spiel; Zeiten, wo bekannt, als Vorhersage mit „~“."
    end
    local t = BM.TallyOf(key)
    local parts = {}
    parts[#parts + 1] = t and ((t.k or 0) .. ((t.k or 0) == 1 and " Sieg" or " Siege") .. ", " .. (t.w or 0) .. ((t.w or 0) == 1 and " Wipe" or " Wipes") .. " mit diesem Charakter")
        or "Mit diesem Charakter noch kein Ergebnis"
    if st._best then parts[#parts + 1] = "Bestzeit " .. BM.Format(st._best) end
    parts[#parts + 1] = Times(st._pulls or 0) .. " gemessen"
    return table.concat(parts, " · ") .. "."
end
-- Erster Eintrag unter "Ankuendigen": was ohne eigene Wahl gilt.
function BM.AutoText(rec, st)
    if (rec.n or 0) > 0 then return "Wie gemessen (" .. BM.SuggestText(rec, st) .. ")" end
    local ct = BM.CatalogText((BM.CatalogEntry(BM.CodeOf(BM.sel.boss, st), rec.id)))
    if ct then return "Wie vorhergesagt (" .. ct .. ")" end
    return "Automatisch (beim Wirken)"
end
function BM.SuggestText(rec, st)
    local m, hp = BM.Suggest(rec, st)
    if m == "power" then return "bei voller Energie/Mana" end
    if m == "hp" then return "bei " .. hp .. " % Leben" end
    return "nach Zeit"
end
-- Eine Zeile der Tabelle: wie die Faehigkeit gerade angekuendigt wird.
function BM.HowText(rec, st)
    local mode, first, gap, hp = BM.Effective(rec, st)
    local own = type(rec.edit) == "table" and not IsEmpty(rec.edit)
    local t
    if mode == "off" then t = "nicht angekündigt"
    elseif mode == "hp" then t = "bei " .. hp .. " % Leben"
    elseif mode == "power" then t = "bei voller Energie"
    elseif gap and first then t = "nach " .. Secs(first) .. ", dann alle " .. Secs(gap)
    elseif first then t = "nach " .. Secs(first)
    else
        -- 1.1.8.0: ohne eigene Zeit die Vorhersage des Bestands, sonst beim Wirken.
        local e = BM.CatalogEntry(BM.CodeOf(BM.sel.boss, st), rec.id)
        local ct = BM.CatalogText(e)
        t = ct and ("~ " .. ct) or "beim Wirken"
    end
    return own and (t .. " – eingestellt") or t
end

local function Edit(rec, create)
    if not rec then return nil end
    if create then
        BM.Keep(rec)   -- 1.1.8.0: eine nie gesehene Faehigkeit wird jetzt gespeichert
        if type(rec.edit) ~= "table" then rec.edit = {} end
    end
    return rec.edit
end
local function Num(text)
    if type(text) ~= "string" then return nil end
    local v = tonumber((text:gsub(",", ".")))
    return v and v >= 0 and v or nil
end
local function NumText(v) return v and (string.format("%.1f", v):gsub("%.0$", ""):gsub("%.", ",")) or "" end
local function Rebuild() local O = WeintCodex.UIOptions if O and O.Rebuild then O.Rebuild() end end

-- Die Tabelle aller Faehigkeiten eines Bosses: Haken = ankuendigen,
-- Klick auf die Zeile = darunter einstellen. Feste Hoehe, Seiten statt
-- Rollen (BM.LIST_ROWS je Seite).
BM.LIST_ROWS, BM.LIST_ROW_H = 8, 26
function BM.ToggleSpell(spell)
    local rec = BM.RecOf(BM.sel.boss, spell)
    if type(rec) ~= "table" then return nil end
    local e = Edit(rec, true)
    if e.mode == "off" then e.mode = nil else e.mode = "off" end
    if IsEmpty(e) then rec.edit = nil end
    return e.mode ~= "off"
end
-- Was je Faehigkeit eingestellt ist, kurz fuer die Tabelle.
function BM.Tags(rec)
    local e = type(rec) == "table" and type(rec.edit) == "table" and rec.edit or nil
    if not e then return "" end
    local t = {}
    if e.sound or e.castSound then t[#t + 1] = "Ton" end
    if e.warn then t[#t + 1] = "Warnung" end
    if e.count then t[#t + 1] = "5…1" end
    if e.soon then t[#t + 1] = e.soon .. " s" end
    return table.concat(t, " · ")
end
local function CreateSpellList(parent, width)
    local H = BM.LIST_ROW_H
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(width, 22 + BM.LIST_ROWS * H + 34)
    local head = K.NewText(f, 11, "OVERLAY")
    head:SetPoint("TOPLEFT", f, "TOPLEFT", 56, -2)
    head:SetTextColor(unpack(C.textMuted))
    head:SetText("Fähigkeit")
    local head2 = K.NewText(f, 11, "OVERLAY")
    head2:SetPoint("TOPLEFT", f, "TOPLEFT", math.floor(width * 0.42), -2)
    head2:SetTextColor(unpack(C.textMuted))
    head2:SetText("Kommt")
    f.rows = {}
    for i = 1, BM.LIST_ROWS do
        local r = CreateFrame("Button", nil, f)
        r:SetSize(width, H - 2)
        r:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -(20 + (i - 1) * H))
        r.bg = r:CreateTexture(nil, "BACKGROUND")
        r.bg:SetAllPoints(r)
        r.check = CreateFrame("Button", nil, r)
        r.check:SetSize(16, 16)
        r.check:SetPoint("LEFT", r, "LEFT", 8, 0)
        r.box = r.check:CreateTexture(nil, "ARTWORK")
        r.box:SetAllPoints(r.check)
        -- 1.1.8.0: Symbol der Faehigkeit wie bei BigWigs/DBM (vom Client).
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(18, 18)
        r.icon:SetPoint("LEFT", r, "LEFT", 32, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.name = K.NewText(r, 12, "OVERLAY")
        r.name:SetPoint("LEFT", r, "LEFT", 56, 0)
        r.name:SetWidth(math.floor(width * 0.42) - 62)
        r.name:SetJustifyH("LEFT")
        r.name:SetWordWrap(false)
        r.how = K.NewText(r, 11, "OVERLAY")
        r.how:SetPoint("LEFT", r, "LEFT", math.floor(width * 0.42), 0)
        r.how:SetWidth(math.floor(width * 0.36))
        r.how:SetJustifyH("LEFT")
        r.how:SetWordWrap(false)
        r.seen = K.NewText(r, 11, "OVERLAY")
        r.seen:SetPoint("RIGHT", r, "RIGHT", -8, 0)
        r.seen:SetTextColor(unpack(C.textMuted))
        r:SetScript("OnClick", function(self)
            if self._spell then BM.sel.spell = self._spell Rebuild() end
        end)
        r.check:SetScript("OnClick", function(self)
            local spell = self:GetParent()._spell
            if spell then BM.ToggleSpell(spell) f.Sync() end
        end)
        r:Hide()
        f.rows[i] = r
    end
    f.prev = WeintCodex.CreateButton(f, { text = "‹ Zurück", kind = "secondary", height = 26, size = 11,
        onClick = function() BM.listPage = math.max(1, BM.listPage - 1) f.Sync() end })
    f.prev:SetSize(100, 26)
    f.prev:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
    f.next = WeintCodex.CreateButton(f, { text = "Weiter ›", kind = "secondary", height = 26, size = 11,
        onClick = function() BM.listPage = BM.listPage + 1 f.Sync() end })
    f.next:SetSize(100, 26)
    f.next:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
    f.pageText = K.NewText(f, 11, "OVERLAY")
    f.pageText:SetPoint("BOTTOM", f, "BOTTOM", 0, 7)
    f.pageText:SetTextColor(unpack(C.textMuted))
    f.Sync = function()
        local items = BM.SpellItems()
        local st = BM.sel.boss and BM.Bosses()[BM.sel.boss]
        local pages = math.max(1, math.ceil(#items / BM.LIST_ROWS))
        -- Die gewaehlte Faehigkeit auf ihrer Seite zeigen.
        if f._for ~= BM.sel.spell then
            f._for = BM.sel.spell
            for idx, it in ipairs(items) do
                if it.value == BM.sel.spell then BM.listPage = math.ceil(idx / BM.LIST_ROWS) break end
            end
        end
        BM.listPage = math.min(math.max(1, BM.listPage), pages)
        local base = (BM.listPage - 1) * BM.LIST_ROWS
        for i, r in ipairs(f.rows) do
            local it = items[base + i]
            local rec = it and BM.RecOf(BM.sel.boss, it.value)
            if rec then
                r._spell = it.value
                local on = BM.Effective(rec, st) ~= "off"
                local sel = it.value == BM.sel.spell
                local bg = sel and C.surface3 or C.surface2
                r.bg:SetColorTexture(bg[1], bg[2], bg[3], sel and 1 or 0.5)
                local bc = on and C.accent or C.surface3
                r.box:SetColorTexture(bc[1], bc[2], bc[3], 1)
                r.name:SetText((type(rec.edit) == "table" and rec.edit.count) and ("! " .. it.value) or it.value)
                r.name:SetTextColor(unpack(on and C.textBright or C.textMuted))
                r.how:SetText(BM.HowText(rec, st))
                r.how:SetTextColor(unpack(on and C.textNormal or C.textMuted))
                local sh = BM.SharedOf(rec, st)
                -- Eingestellt (Ton, Warnung, Zaehlen) vor gesehen.
                local tags = BM.Tags(rec)
                if tags ~= "" then
                    r.seen:SetText(tags)
                    r.seen:SetTextColor(unpack(on and C.accent or C.textMuted))
                else
                    r.seen:SetText(((rec.n or 0) > 0 or sh) and ((rec.n or 0) .. "×" .. (sh and (" · +" .. sh.players) or "")) or "neu")
                    r.seen:SetTextColor(unpack(C.textMuted))
                end
                local icon = rec.icon or (rec.id and SpellIcon(rec.id))
                if icon then r.icon:SetTexture(icon) r.icon:Show() else r.icon:Hide() end
                r:Show()
            else
                r._spell = nil
                r:Hide()
            end
        end
        f.pageText:SetText(#items == 0 and "Keine Fähigkeit bekannt – nach dem ersten Kampf steht hier, was der Boss wirkt."
            or string.format("%d–%d von %d", base + 1, math.min(base + BM.LIST_ROWS, #items), #items))
        if BM.listPage > 1 then f.prev:Show() else f.prev:Hide() end
        if BM.listPage < pages then f.next:Show() else f.next:Hide() end
    end
    f.Sync()
    BM.spellList = f
    return f
end
BM.CreateSpellList = CreateSpellList

--------------------------------------------------
-- Suche (1.10.12.0, Wunsch): Instanzen und Bosse, Klick springt hin.
-- Verglichen wird ohne Gross/Klein mit Instanz, Name im Client und dem
-- englischen Namen des Kompendiums.
--------------------------------------------------

BM.SEARCH_MAX = 8
local enNames
local function EnglishName(code)
    if not enNames then
        enNames = {}
        for _, list in ipairs({ _G.WeintCodex_Dungeons or {}, _G.WeintCodex_ClassicDungeons or {} }) do
            for _, d in ipairs(list) do
                for _, b in ipairs(type(d.bosses) == "table" and d.bosses or {}) do
                    enNames[tostring(d.id) .. "/" .. tostring(b.id)] = b.name
                end
            end
        end
    end
    return type(code) == "string" and enNames[code] or nil
end
BM.EnglishName = EnglishName
function BM.Search(text)
    local out = {}
    if type(text) ~= "string" then return out end
    local q = text:lower():gsub("^%s+", ""):gsub("%s+$", "")
    if q == "" then return out end
    local function hit(s) return type(s) == "string" and s:lower():find(q, 1, true) end
    local map, rev = InstMap()
    -- 1.1.8.0: das ganze Kompendium, nicht nur Gemessenes.
    for _, inst in ipairs(BM.Catalog().inst) do
        local it = BM.InstText(inst.value, rev)
        if hit(it) or hit(inst.name) then
            out[#out + 1] = { inst = inst.value, text = it, sort = "0" .. it }
        end
        for _, b in ipairs(inst.bosses) do
            local st = BM.Bosses()[b.value]
            local name = (type(st) == "table" and type(st._name) == "string") and st._name or b.text
            if hit(name) or hit(b.text) or hit(EnglishName(b.code)) then
                out[#out + 1] = { inst = inst.value, boss = b.value, text = name .. " – " .. it, sort = "1" .. name }
            end
        end
    end
    local instSeen = {}
    for key, st in pairs(BM.Bosses()) do
        if type(st) == "table" then
            local v = InstOf(st, map)
            local code = BM.CodeOf(key, st)
            if v:sub(1, 2) == "i:" then
                if hit(v:sub(3)) and not instSeen[v] then
                    instSeen[v] = true
                    out[#out + 1] = { inst = v, text = v:sub(3), sort = "0" .. v:sub(3) }
                end
            end
            if not (code and BM.Catalog().boss[code]) then
                local name = type(st._name) == "string" and st._name or key
                if hit(name) then
                    out[#out + 1] = { inst = v, boss = key, text = name .. " – " .. BM.InstText(v, rev), sort = "1" .. name }
                end
            end
        end
    end
    table.sort(out, function(a, b) if a.sort ~= b.sort then return a.sort < b.sort end return a.text < b.text end)
    for i = #out, BM.SEARCH_MAX + 1, -1 do out[i] = nil end
    return out
end
function BM.Jump(hit)
    if type(hit) ~= "table" then return end
    BM.sel.inst, BM.sel.band = hit.inst, BandOf(hit.inst)
    BM.sel.boss, BM.sel.spell, BM.listPage = hit.boss, nil, 1
end

local function CreateSearch(parent, width)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(width, 52)
    local lbl = K.NewText(f, 13, "OVERLAY")
    lbl:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -2)
    lbl:SetTextColor(unpack(C.textMuted))
    lbl:SetText("Suchen – Instanz oder Boss")
    local eb = CreateFrame("EditBox", nil, f)
    eb:SetSize(width, 26)
    eb:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 2)
    eb:SetAutoFocus(false)
    if eb.SetTextInsets then eb:SetTextInsets(8, 8, 0, 0) end
    K.SetFont(eb, 12)
    local bg = eb:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(eb)
    bg:SetColorTexture(unpack(C.surface3))
    -- Treffer schweben ueber dem, was darunter steht.
    local list = CreateFrame("Frame", nil, f)
    list:SetFrameStrata("DIALOG")
    list:SetFrameLevel((f:GetFrameLevel() or 1) + 50)
    list:SetPoint("TOPLEFT", eb, "BOTTOMLEFT", 0, -2)
    list:SetSize(width, 10)
    local lbg = list:CreateTexture(nil, "BACKGROUND")
    lbg:SetAllPoints(list)
    lbg:SetColorTexture(C.bgDark[1], C.bgDark[2], C.bgDark[3], 0.98)
    list.rows = {}
    for i = 1, BM.SEARCH_MAX do
        local r = CreateFrame("Button", nil, list)
        r:SetSize(width, 24)
        r:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -(i - 1) * 24)
        r.hl = r:CreateTexture(nil, "BACKGROUND")
        r.hl:SetAllPoints(r)
        r.hl:SetColorTexture(1, 1, 1, 0)
        r.text = K.NewText(r, 12, "OVERLAY")
        r.text:SetPoint("LEFT", r, "LEFT", 10, 0)
        r.text:SetWidth(width - 20)
        r.text:SetJustifyH("LEFT")
        r.text:SetWordWrap(false)
        r:SetScript("OnEnter", function(self) self.hl:SetColorTexture(1, 1, 1, 0.06) end)
        r:SetScript("OnLeave", function(self) self.hl:SetColorTexture(1, 1, 1, 0) end)
        r:SetScript("OnClick", function(self)
            BM.Jump(self._hit)
            eb:SetText("")
            eb:ClearFocus()
            list:Hide()
            Rebuild()
        end)
        r:Hide()
        list.rows[i] = r
    end
    list:Hide()
    f.list, f.edit = list, eb
    f.Show_ = function(text)
        local hits = BM.Search(text)
        for i, r in ipairs(list.rows) do
            local h = hits[i]
            r._hit = h
            if h then
                r.text:SetText(h.boss and h.text or (h.text .. "  ·  Instanz"))
                r:Show()
            else
                r:Hide()
            end
        end
        if #hits > 0 then list:SetHeight(#hits * 24) list:Show()
        elseif text and text ~= "" then
            list.rows[1].text:SetText("Nichts gefunden.") list.rows[1]._hit = nil list.rows[1]:Show()
            list:SetHeight(24) list:Show()
        else list:Hide() end
        return hits
    end
    eb:SetScript("OnTextChanged", function(self) K.MatchFont(self, 12, self:GetText()) f.Show_(self:GetText()) end)
    eb:SetScript("OnEnterPressed", function(self)
        local first = list.rows[1]._hit
        if first then BM.Jump(first) self:SetText("") self:ClearFocus() list:Hide() Rebuild() end
    end)
    eb:SetScript("OnEscapePressed", function(self) self:SetText("") self:ClearFocus() list:Hide() end)
    f:SetScript("OnHide", function() list:Hide() end)
    f.Sync = function() end
    BM.search = f
    return f
end
BM.CreateSearch = CreateSearch

--------------------------------------------------
-- Zeitstrahl (1.10.12.0, Wunsch: "wie beim Toene schneiden in der
-- Companion"): waagerecht die Kampfzeit; der erste Griff ist der erste
-- Einsatz, der zweite der naechste (legt den Abstand fest). Ziehen rastet
-- auf 0,5 s; die Messung steht blass dahinter. Gilt fuer "nach Zeit".
--------------------------------------------------

BM.TL_SNAP, BM.TL_MIN_GAP = 0.5, 2
-- Laenge der Achse: genug fuer drei Einsaetze, in 30-s-Schritten, 60-600 s.
function BM.AxisMax(first, gap, mFirst, mGap)
    local need = math.max((first or 0) + (gap or 0) * 3, (mFirst or 0) + (mGap or 0) * 2, 60)
    return math.max(60, math.min(600, math.ceil(need / 30) * 30))
end
function BM.TimeToX(t, width, axis) return math.max(0, math.min(width, t / axis * width)) end
function BM.XToTime(x, width, axis)
    local t = math.max(0, math.min(axis, x / width * axis))
    return math.floor(t / BM.TL_SNAP + 0.5) * BM.TL_SNAP
end
-- Ein Griff an eine Zeit: "first" verschiebt alles, "next" aendert den Abstand.
function BM.DragTo(rec, st, which, t)
    if not rec then return nil end
    local _, first, gap = BM.Effective(rec, st)
    first = first or 0
    local e = Edit(rec, true)
    if which == "first" then
        e.first = math.max(0, t)
    else
        local g = math.max(BM.TL_MIN_GAP, t - (e.first or first))
        e.gap = math.floor(g / BM.TL_SNAP + 0.5) * BM.TL_SNAP
    end
    if e.mode == nil and BM.Suggest(rec, st) ~= "timer" then e.mode = "timer" end
    return e.first or first, e.gap or gap
end

local function SetMoveCursor(on)
    if on then
        if _G.SetCursor then pcall(_G.SetCursor, "Interface\\CURSOR\\UI-Cursor-Move") end
    elseif _G.ResetCursor then
        pcall(_G.ResetCursor)
    end
end

BM.TL_REPEATS = 12
local function CreateTimeline(parent, width)
    local f = CreateFrame("Frame", nil, parent)
    local H = 96
    f:SetSize(width, H)
    local lbl = K.NewText(f, 13, "OVERLAY")
    lbl:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -2)
    lbl:SetTextColor(unpack(C.textMuted))
    lbl:SetText("Zeitstrahl – Griffe ziehen")
    f.info = K.NewText(f, 12, "OVERLAY")
    f.info:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -2)
    local track = CreateFrame("Frame", nil, f)
    track:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -30)
    track:SetSize(width - 16, 28)
    local tbg = track:CreateTexture(nil, "BACKGROUND")
    tbg:SetAllPoints(track)
    tbg:SetColorTexture(unpack(C.surface3))
    f.track = track
    f.ticks = {}
    for i = 1, 21 do
        local tk = track:CreateTexture(nil, "BORDER")
        tk:SetSize(1, 6)
        local c = C.border
        tk:SetColorTexture(c[1], c[2], c[3], 1)
        local tl = K.NewText(f, 10, "OVERLAY")
        tl:SetTextColor(unpack(C.textMuted))
        f.ticks[i] = { tex = tk, label = tl }
    end
    local function Mark(w, h, color, alpha, layer)
        local m = track:CreateTexture(nil, layer or "ARTWORK")
        m:SetSize(w, h)
        local c = C[color] or C.accent
        m:SetColorTexture(c[1], c[2], c[3], alpha or 1)
        return m
    end
    f.ghost1, f.ghost2 = Mark(2, 28, "textMuted", 0.6, "BORDER"), Mark(2, 28, "textMuted", 0.6, "BORDER")
    f.repeats = {}
    for i = 1, BM.TL_REPEATS do f.repeats[i] = Mark(2, 16, "accent", 0.55) end
    local function Handle(which, w)
        local h = CreateFrame("Button", nil, track)
        h:SetSize(w, 34)
        h.fill = h:CreateTexture(nil, "OVERLAY")
        h.fill:SetPoint("CENTER", h, "CENTER", 0, 0)
        h.fill:SetSize(w - 4, 30)
        local c = which == "first" and C.textBright or C.accent
        h.fill:SetColorTexture(c[1], c[2], c[3], 1)
        h._which = which
        h:SetScript("OnEnter", function(self)
            SetMoveCursor(true)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(which == "first" and "Erster Einsatz" or "Nächster Einsatz", 1, 1, 1)
            GameTooltip:AddLine(which == "first" and "Ziehen verschiebt alle Einsätze." or "Ziehen ändert den Abstand.", 0.7, 0.7, 0.75, true)
            GameTooltip:Show()
        end)
        h:SetScript("OnLeave", function() if not f._drag then SetMoveCursor(false) end GameTooltip:Hide() end)
        h:SetScript("OnMouseDown", function(self) f._drag = self._which end)
        h:SetScript("OnMouseUp", function()
            if f._drag then
                f._drag = nil
                SetMoveCursor(false)
                track:SetScript("OnUpdate", nil)
                Rebuild()
            end
        end)
        return h
    end
    f.hFirst, f.hNext = Handle("first", 12), Handle("next", 12)
    -- Waehrend gezogen wird: je Bild die Maus lesen (keine Tabelle je Bild).
    local function OnDrag()
        if not f._drag then return end
        local rec, st = BM.SelRec()
        if not rec or not _G.GetCursorPosition then return end
        local cx = _G.GetCursorPosition()
        local scale = track:GetEffectiveScale() or 1
        local left = track:GetLeft() or 0
        BM.DragTo(rec, st, f._drag, BM.XToTime(cx / scale - left, track:GetWidth(), f._axis or 60))
        f.Sync(true)
    end
    f.hFirst:HookScript("OnMouseDown", function() track:SetScript("OnUpdate", OnDrag) end)
    f.hNext:HookScript("OnMouseDown", function() track:SetScript("OnUpdate", OnDrag) end)
    f.Sync = function(keepAxis)
        local rec, st = BM.SelRec()
        local tw = track:GetWidth()
        if not rec then f:Hide() return end
        f:Show()
        local _, first, gap = BM.Effective(rec, st)
        first = first or rec.first or 0
        if not keepAxis or not f._axis then f._axis = BM.AxisMax(first, gap, rec.first, rec.gap) end
        local axis = f._axis
        -- Achse: Striche alle 10 s, Zahlen alle 30 s (bei langer Achse 60 s).
        local step = axis <= 120 and 10 or 30
        local lab = axis <= 120 and 30 or (axis <= 300 and 60 or 120)
        for i, tk in ipairs(f.ticks) do
            local t = (i - 1) * step
            if t <= axis then
                local x = BM.TimeToX(t, tw, axis)
                tk.tex:ClearAllPoints() tk.tex:SetPoint("BOTTOMLEFT", track, "BOTTOMLEFT", x, 0) tk.tex:Show()
                if t % lab == 0 then
                    tk.label:ClearAllPoints()
                    tk.label:SetPoint("TOP", track, "BOTTOMLEFT", x + 8, -3)
                    tk.label:SetText(t >= 60 and string.format("%d:%02d", math.floor(t / 60), t % 60) or (t .. " s"))
                    tk.label:Show()
                else tk.label:Hide() end
            else
                tk.tex:Hide() tk.label:Hide()
            end
        end
        local function At(tex, t, yoff)
            tex:ClearAllPoints()
            tex:SetPoint("CENTER", track, "LEFT", BM.TimeToX(t, tw, axis), yoff or 0)
        end
        if rec.first then At(f.ghost1, rec.first) f.ghost1:Show() else f.ghost1:Hide() end
        if rec.first and rec.gap then At(f.ghost2, rec.first + rec.gap) f.ghost2:Show() else f.ghost2:Hide() end
        At(f.hFirst, first)
        if gap then
            At(f.hNext, first + gap) f.hNext:Show()
            for i, m in ipairs(f.repeats) do
                local t = first + gap * (i + 1)
                if t <= axis then At(m, t) m:Show() else m:Hide() end
            end
        else
            f.hNext:Hide()
            for _, m in ipairs(f.repeats) do m:Hide() end
        end
        f.info:SetText(gap and ("zuerst " .. Secs(first) .. " · dann alle " .. Secs(gap)) or ("zuerst " .. Secs(first) .. " · danach unbekannt"))
    end
    f.Sync()
    BM.timeline = f
    return f
end
BM.CreateTimeline = CreateTimeline

local function BuildBosses(B)
    BM.FixSelection()
    B:Section("Bosse", "Wähle einen Boss: darunter stehen seine Fähigkeiten. Haken weg = nicht ankündigen. Klick auf eine Zeile: Töne, große Warnung, Herunterzählen und Zeit dieser Fähigkeit einstellen.")
    if not BM.sel.boss then
        B:Row({ type = "toggle", label = "Zeiten aus eigenen Kämpfen lernen", key = "bossLearn" },
              { type = "empty" })
        B:Note("Kein Boss bekannt. Nach dem ersten Bosskampf steht er hier.")
        return
    end
    B:Row({ type = "custom", height = 52, create = CreateSearch })
    B:Row({ type = "dropdown", label = "Bereich", items = BM.BandItems,
            get = function() return BM.sel.band end,
            set = function(v) BM.SelectBand(v) Rebuild() end },
          { type = "dropdown", label = "Instanz", items = BM.InstItems,
            get = function() return BM.sel.inst end,
            set = function(v) BM.sel.inst, BM.sel.boss, BM.sel.spell, BM.listPage = v, nil, nil, 1 Rebuild() end })
    B:Row({ type = "dropdown", label = "Boss", items = BM.BossItems,
            get = function() return BM.sel.boss end,
            set = function(v) BM.sel.boss, BM.sel.spell, BM.listPage = v, nil, 1 Rebuild() end },
          { type = "empty" })
    B:Note(BM.BossSummary(BM.sel.boss, BM.Bosses()[BM.sel.boss]))
    B:Row({ type = "custom", height = 22 + BM.LIST_ROWS * BM.LIST_ROW_H + 34, create = CreateSpellList })
    local rec, st = BM.SelRec()
    if not rec then return end
    B:Section(BM.sel.spell, BM.Measured(rec, st))
    B:Row({ type = "dropdown", label = "Ankündigen", items = function() return {
                { value = "auto",  text = BM.AutoText(rec, st) },
                { value = "timer", text = "Nach Zeit" },
                { value = "hp",    text = "Bei Leben des Bosses" },
                { value = "power", text = "Bei voller Energie/Mana" },
                { value = "off",   text = "Nicht ankündigen" } } end,
            get = function() local e = Edit(rec) return e and e.mode or "auto" end,
            set = function(v) local e = Edit(rec, true) e.mode = (v ~= "auto") and v or nil Rebuild() end,
            tooltip = "Leben und Energie gehen nur, wenn das Spiel sie im Kampf offen meldet – sonst bleibt nur „nach Zeit“." },
          { type = "dropdown", label = "Vorwarnung", items = {
                { value = 0, text = "Wie bei „Töne“ eingestellt" },
                { value = 2, text = "2 Sekunden vorher" }, { value = 3, text = "3 Sekunden vorher" },
                { value = 5, text = "5 Sekunden vorher" }, { value = 8, text = "8 Sekunden vorher" } },
            get = function() local e = Edit(rec) return e and e.soon or 0 end,
            set = function(v) local e = Edit(rec, true) e.soon = (v ~= 0) and v or nil end })
    -- 1.10.13.0: je Faehigkeit eigene Toene und eine grosse Warnung.
    local function SoundList(first)
        return function()
            local list = { { value = "", text = first } }
            for _, it in ipairs(SoundItems()) do list[#list + 1] = it end
            return list
        end
    end
    B:Row({ type = "dropdown", label = "Ton vorher", items = SoundList("Wie bei „Kurz vor einer Fähigkeit“"),
            get = function() local e = Edit(rec) return e and e.sound or "" end,
            set = function(v) local e = Edit(rec, true) e.sound = (v ~= "") and v or nil Preview(v) end },
          { type = "dropdown", label = "Ton beim Wirken", items = SoundList("Wie bei „Wenn ein Boss zu zaubern beginnt“"),
            get = function() local e = Edit(rec) return e and e.castSound or "" end,
            set = function(v) local e = Edit(rec, true) e.castSound = (v ~= "") and v or nil Preview(v) end })
    B:Row({ type = "toggle", label = "Große Warnung beim Wirken",
            description = "Der Name der Fähigkeit groß in der Mitte, sobald der Boss sie wirkt.",
            get = function() local e = Edit(rec) return e and e.warn and true or false end,
            set = function(v) local e = Edit(rec, true) e.warn = v and true or nil end },
          { type = "toggle", label = "Wichtig: laut von 5 herunterzählen",
            description = "„Fünf, vier, drei, zwei, eins“ bis zur Fähigkeit – gilt, solange unter „Töne“ nicht „aus“ steht.",
            get = function() local e = Edit(rec) return e and e.count and true or false end,
            set = function(v) local e = Edit(rec, true) e.count = v and true or nil if v then BM.Count(5) end end })
    local mode = BM.Effective(rec, st)
    if mode == "hp" then
        B:Row({ type = "input", label = "Bei Leben des Bosses (%)",
                get = function() local e = Edit(rec) return NumText(e and e.hp) end,
                set = function(v) local e = Edit(rec, true) local n = Num(v) e.hp = n and math.min(100, n) or nil end },
              { type = "button", label = "Diese Fähigkeit", text = "Auf Messung zurücksetzen",
                onClick = function() rec.edit = nil Rebuild() end })
    elseif mode ~= "off" and mode ~= "power" then
        B:Row({ type = "custom", height = 96, create = CreateTimeline })
        B:Row({ type = "input", label = "Zuerst nach dem Pull (s) – leer: " .. Secs(rec.first),
                get = function() local e = Edit(rec) return NumText(e and e.first) end,
                set = function(v) local e = Edit(rec, true) e.first = Num(v) end },
              { type = "input", label = "Danach alle (s) – leer: " .. Secs(rec.gap),
                get = function() local e = Edit(rec) return NumText(e and e.gap) end,
                set = function(v) local e = Edit(rec, true) e.gap = Num(v) end })
        B:Row({ type = "button", label = "Diese Fähigkeit", text = "Auf Messung zurücksetzen",
                onClick = function() rec.edit = nil Rebuild() end },
              { type = "empty" })
    else
        B:Row({ type = "button", label = "Diese Fähigkeit", text = "Auf Messung zurücksetzen",
                onClick = function() rec.edit = nil Rebuild() end },
              { type = "empty" })
    end
    B:Advanced()
    B:Row({ type = "toggle", label = "Messdaten still mit anderen teilen", key = "bossShare",
            description = "Nur deine Messung (erster Einsatz, Abstand, wie oft) je Boss und Fähigkeit – an Gilde, Gruppe und alle mit WeintCodex, nie im Kampf. Deine Einstellungen bleiben bei dir." },
          { type = "empty" })
    B:Row({ type = "toggle", label = "Zeiten aus eigenen Kämpfen lernen", key = "bossLearn" },
          { type = "button", label = "Diesen Boss", text = "Messung und Einstellungen löschen",
            onClick = function() BM.LearnForget(BM.sel.boss) BM.sel.boss, BM.sel.spell = nil, nil Rebuild() end })
    B:Row({ type = "button", label = "Alle Bosse", text = "Alles vergessen",
            onClick = function() BM.LearnForget() BM.sel.inst, BM.sel.boss, BM.sel.spell = nil, nil, nil Rebuild() end,
            tooltip = "Löscht alle Messungen und Einstellungen aller Bosse." },
          { type = "empty" })
    B:EndAdvanced()
end

BM.BuildGeneral, BM.BuildBars, BM.BuildSounds, BM.BuildBosses = BuildGeneral, BuildBars, BuildSounds, BuildBosses
BM.BuildPage = BuildGeneral

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(BM.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
    -- 1.10.9.0 (Wunsch: "eigene Rubrik links, eine Registerkarte genuegt
    -- nicht"): vier Reiter im eigenen Eintrag "Bosskaempfe" (seit 1.0.19.0 O.PLACE).
    local pages = {
        { key = "boss",        label = "Allgemein", build = BuildGeneral, rank = 16 },
        { key = "boss_bars",   label = "Leisten",   build = BuildBars,    rank = 16.1 },
        { key = "boss_sounds", label = "Töne",      build = BuildSounds,  rank = 16.2 },
        { key = "boss_bosses", label = "Bosse",     build = BuildBosses,  rank = 16.3 },
    }
    for _, p in ipairs(pages) do
        mod.pages[#mod.pages + 1] = { key = p.key, label = p.label, build = p.build }
        if type(mod.pageOrder) == "table" then mod.pageOrder[p.key] = p.rank end
    end
end

-- Warnungen des Spiels folgen den Schaltern (und dem Komfort insgesamt).
K.Listen(function(kind, module, key)
    if (kind == "setting" and module == KEY and (key == "bossWarnings" or key == "bossGameWarnOff"))
        or (kind == "active" and module == KEY) then
        pcall(BM.ApplyGameWarnings)
    end
end)

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/bossmod.lua", function() return { timers = timers, order = order, handles = handles, castStarted = castStarted, castStartedAt = castStartedAt, castSpellOf = castSpellOf, effectOf = effectOf, effectWarned = effectWarned, pending = pending } end)
