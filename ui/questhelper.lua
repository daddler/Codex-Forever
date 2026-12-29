--------------------------------------------------
-- WeintCodex :: Questhilfe auf der Weltkarte
--------------------------------------------------
-- Seit 6.30.0.0 (Wunsch des Spielers: "so etwas wie Questie, inklusive der
-- Anzeige auf der Karte - mit einem Filter, was man sehen will"). Nach dem
-- VERHALTEN von Questie, ohne seinen Code (GPL-3.0; WeintCodex steht unter
-- MIT - dieselbe Regel wie bei WIM, DialogueUI, MoveAny).
--
-- WOHER: data/questdb.lua, erzeugt von .github/scripts/import_questdb.py aus
-- der Questdatenbank der Community fuer Forever - nur Namen, Stufen und
-- Lagen. Herkunft `community`: jeder Tooltip sagt "Unbestätigt".
--
-- WAS GEZEIGT WIRD, je Filter (Leiste unter dem Kartenfenster, dieselben
-- Schalter auf der Seite "Questhilfe" im Komfort):
--   Neue Quests  "!" am Geber jeder Quest, die du annehmen kannst: Stufe
--                erreicht, Rasse/Klasse passt, nicht erledigt, nicht im
--                Questlog, Voraussetzungen erledigt, nichts schliesst sie aus.
--   Graue        dazu die, die fuer dich grau (zu leicht) sind - blass.
--   Abgabe       "?" an der Abgabe jeder Quest im Questlog - gold, wenn sie
--                fertig ist, sonst blass.
--   Ziele        Punkte, wo die Gegner, Objekte und Beute einer Quest im
--                Questlog zu finden sind (noch nicht fertige Quests).
-- Was der Client beantwortet (erledigt, im Log, fertig, Stufe), fragt die
-- Hilfe den Client - nie geraten. Fehlt eine Abfrage, wird nichts gezeigt.
--
-- WIE: dieselben Regeln wie Geistheiler und Eingaenge (ui/mapmarks.lua) -
-- eigene Rahmen auf der Flaeche der Karte (QM.Canvas), alle in EINEM
-- Halter, nie AddDataProvider, nie SetMapID. Nur auf der Karte einer Zone.
-- Die Liste je Karte wird nur nach Ereignissen neu gerechnet, nie im Takt.
--------------------------------------------------

local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors
local KEY = "comfort"

WeintCodex.UIQuestHelper = {}
local QH = WeintCodex.UIQuestHelper

QH.DEFAULTS = {
    qhOn      = true,    -- Questhilfe auf der Karte
    qhAvail   = true,    -- neue Quests
    qhLow     = true,    -- auch graue
    qhTurnin  = true,    -- Abgabe
    qhTargets = true,    -- Ziele
    -- 6.30.1.0 (Beta-Test mit Bild: "es wird immer alles angezeigt, egal
    -- welche Quest ich als erstes machen will"): Ziele ab Werk nur der
    -- gewaehlten Quest; alle nur auf Wunsch.
    qhAllTargets = false,
    qhBar     = true,    -- Filterleiste auf der Karte
    qhMinimap = true,    -- dieselben Symbole auf der Minikarte (6.30.7.0)
    -- 6.37.0.0 (Beta-Test: "Urahne Rumblerock" stand ausserhalb des
    -- Mondfests auf der Karte): Quests der Feste nur, solange ihr Fest laut
    -- Kalender des Spiels laeuft - oder auf Wunsch alle.
    qhEvents    = true,  -- Feste: Quests laufender Feste zeigen
    qhEventsAll = false, -- auch Feste, die gerade nicht laufen
    qhBooks     = true,  -- 6.57.0.0: Buecher der Bibliothek, die noch fehlen
    qhTooltip   = true,  -- 1.0.14.4: Quests im Tooltip von Gegnern und NPCs
    qhLinkDone  = true,  -- 1.1.12.0: Klick auf einen Questlink im Chat sagt, ob erledigt
}
QH.FILTERS = {
    { key = "qhAvail",   text = "Neue Quests" },
    { key = "qhLow",     text = "Graue" },
    { key = "qhTurnin",  text = "Abgabe" },
    { key = "qhTargets", text = "Ziele" },
    { key = "qhAllTargets", text = "Alle Ziele" },
    { key = "qhEvents",  text = "Feste" },
    { key = "qhBooks",   text = "Bücher" },
}
QH.SIZE = 20          -- "!" und "?" (so gross wie die des Spiels)
QH.DOT = 16           -- Ziel (Bild: Schwert, Beutel, Zahnrad)
QH.TICK = 0.05
QH.GRAY_DIFF = 8      -- Ersatz, wenn der Client keinen Bereich nennt

local function Get(k) return K.Get(KEY, k) end
function QH.Active() return K.IsActive(KEY) and Get("qhOn") and true or false end
local function Data() return WeintCodex.QuestDBData or { q = {}, n = {}, o = {}, i = {} } end
local function QM() return WeintCodex.QuestMap end

--------------------------------------------------
-- Was der Client sagt
--------------------------------------------------

local log, logDone = {}, {}     -- Quest im Log / dort fertig
QH.log, QH.logDone = log, logDone

-- 1.0.8.0 (Speicherbericht: "Karte: Questhilfe 501 KB/s, Minikarte 462 KB/s,
-- Einzelaufrufe 69 ms"): QUEST_LOG_UPDATE kommt staendig, auch ohne dass
-- sich am Log etwas aendert - und jedes Mal wurde alles neu gerechnet.
-- Jetzt erst in Zwischentabellen lesen (wiederverwendet, nichts Neues
-- angelegt) und vergleichen. Zweiter Rueckgabewert: hat sich etwas geaendert.
local nextLog, nextDone = {}, {}
local function Same(a, b)
    for k in pairs(a) do if not b[k] then return false end end
    for k in pairs(b) do if not a[k] then return false end end
    return true
end
function QH.ReadLog()
    for k in pairs(nextLog) do nextLog[k] = nil end
    for k in pairs(nextDone) do nextDone[k] = nil end
    local ql = _G.C_QuestLog
    if not (ql and ql.GetNumQuestLogEntries and ql.GetInfo) then return false, false end
    local n = K.Plain(ql.GetNumQuestLogEntries())
    if type(n) ~= "number" then return false, false end
    for i = 1, n do
        local ok, info = pcall(ql.GetInfo, i)
        if ok and type(info) == "table" and not K.Plain(info.isHeader) then
            local id = K.Plain(info.questID)
            if type(id) == "number" and id > 0 then
                nextLog[id] = true
                local done = ql.IsComplete and K.Plain(ql.IsComplete(id))
                if done == true then nextDone[id] = true end
            end
        end
    end
    if Same(log, nextLog) and Same(logDone, nextDone) then return true, false end
    for k in pairs(log) do log[k] = nil end
    for k in pairs(logDone) do logDone[k] = nil end
    for k in pairs(nextLog) do log[k] = true end
    for k in pairs(nextDone) do logDone[k] = true end
    return true, true
end

-- true erledigt, false nicht, nil weiss nicht.
function QH.Done(id)
    local ql = _G.C_QuestLog
    local f = ql and ql.IsQuestFlaggedCompleted or _G.IsQuestFlaggedCompleted
    if not f then return nil end
    local ok, v = pcall(f, id)
    if not ok then return nil end
    v = K.Plain(v)
    if type(v) ~= "boolean" then return nil end
    return v
end

local function Bit(mask, n)
    if not mask or mask == 0 then return true end
    local b = 2 ^ (n - 1)
    return math.floor(mask / b) % 2 == 1
end

-- Volk passt: ueber die klassische Nummer, sonst - Volk unbekannt - ob die
-- Quest irgendein Volk der eigenen Fraktion zulaesst (1.0.5.27).
QH.FACTION_RACES = { Alliance = { 1, 3, 4, 7, 11, 33 }, Horde = { 2, 5, 6, 8, 10, 34 } }
function QH.RaceOK(mask, me)
    if not mask or mask == 0 then return true end
    if me.race then return Bit(mask, me.race) end
    for _, r in ipairs(QH.FACTION_RACES[me.faction or ""] or {}) do
        if Bit(mask, r) then return true end
    end
    return false
end

function QH.Me()
    local lvl = _G.UnitLevel and K.Plain(_G.UnitLevel("player"))
    local race = K.RaceBit("player")
    local fac = _G.UnitFactionGroup and K.Plain(_G.UnitFactionGroup("player"))
    local class = _G.UnitClass and K.Plain(select(3, _G.UnitClass("player")))
    local gray = QH.GRAY_DIFF
    if _G.UnitQuestTrivialLevelRange then
        local r = K.Plain(_G.UnitQuestTrivialLevelRange("player"))
        if type(r) == "number" and r > 0 then gray = r end
    end
    return { level = type(lvl) == "number" and lvl or nil,
             race = type(race) == "number" and race or nil,
             faction = (fac == "Alliance" or fac == "Horde") and fac or nil,
             class = type(class) == "number" and class or nil, gray = gray }
end

-- Die gewaehlte Quest: eigener Klick auf ein Symbol, sonst die Quest, die
-- das Spiel verfolgt (Klick im Questlog), sonst die des Questpfeils - nur,
-- solange sie im Questlog steht.
QH.focus = nil
function QH.Focus()
    if QH.focus and log[QH.focus] then return QH.focus end
    local st = _G.C_SuperTrack
    local game = st and st.GetSuperTrackedQuestID and K.Plain(st.GetSuperTrackedQuestID())
    if type(game) == "number" and log[game] then return game end
    local QA = WeintCodex.UIQuestArrow
    local qa = QA and (QA.manual or QA.Chosen)
    if type(qa) == "number" and log[qa] then return qa end
    return nil
end

-- Eine Quest waehlen (nil: Wahl loesen). Der Questpfeil folgt mit.
function QH.SetFocus(id)
    local QA = WeintCodex.UIQuestArrow
    -- 6.60.1.0: eine Quest waehlen loest den Pfeil vom Buch.
    if id and QA then if QA.ClearCustom then QA.ClearCustom() else QA.custom = nil end end
    -- Loesen gibt den Pfeil nur frei, wenn er noch unserer Wahl folgt.
    if QA and QH.focus and QA.manual == QH.focus then QA.manual = nil end
    QH.focus = id
    if QA and id then QA.manual = id end
    QH.Forget()
    QH.PaintBar()
end

-- Hat der Charakter den Beruf (Fertigkeit-ID wie im Spiel) auf Stufe min?
-- Nur ja, wenn der Client es sagt.
function QH.HasSkill(line, min)
    local PRO = WeintCodex.Professions
    local P = WeintCodex.ProfessionData
    if not (PRO and PRO.Skills and P and P.PROFS) then return false end
    local key
    for _, p in ipairs(P.PROFS) do if p.line == line then key = p.key break end end
    if not key then return false end
    local ok, skills = pcall(PRO.Skills)
    local s = ok and type(skills) == "table" and skills[key] or nil
    return type(s) == "table" and type(s.rank) == "number" and s.rank >= (min or 0)
end

-- 1.1.36.0: Quests einer spaeteren Phase (Geschmolzener Kern, Zul'Gurub,
-- Naxxramas ...) stehen im Bestand, das Spiel bietet sie noch nicht an.
local notYet
function QH.NotYet(id)
    if not notYet then
        notYet = {}
        for v in (Data().np or ""):gmatch("%d+") do notYet[tonumber(v)] = true end
    end
    return notYet[id] or false
end

QH.ABOVE = 10

--------------------------------------------------
-- 1.1.47.0 (Spieler: "Quests auf der Map, die erst freigeschaltet werden,
-- wenn man einen gewissen Ruf hat"): der Bestand nennt je Quest den Ruf
-- (Feld 24, "Fraktion:ab:unter", mehrere durch ";"), der Client deinen.
-- Bis dahin waren bekannte Rufquests immer weg, unbekannte immer da.
-- Antwortet der Client nicht, gilt die Quest nicht als annehmbar.
--------------------------------------------------
-- Untergrenze je Stufe (hasserfuellt .. ehrfuerchtig), ab Neutral gezaehlt.
QH.REP_FLOOR = { -42000, -6000, -3000, 0, 3000, 9000, 21000, 42000 }

-- Dein Ruf: Punkte (oder nil), Stufe (oder nil).
function QH.Rep(fid)
    local RR = WeintCodex.RaidRep
    local r = RR and RR.Rep and RR.Rep(fid)
    if not r then return nil end
    return r.cur, r.reaction
end

local function RepAtLeast(value, reaction, need)
    if value then return value >= need end
    if not reaction then return nil end
    if QH.REP_FLOOR[reaction] >= need then return true end
    -- Nur die Stufe bekannt: unter der Schwelle sicher erst, wenn schon die
    -- naechste Stufe nicht darueber liegt.
    local top = QH.REP_FLOOR[reaction + 1]
    if top and top <= need then return false end
    return nil
end

-- true: Ruf reicht (oder keiner verlangt). false: reicht nicht. nil: unbekannt.
-- Dahinter bei false/nil die Fraktion und was verlangt ist (ab, unter).
function QH.RepOK(text)
    if not text or text == "" then return true end
    for fid, low, high in text:gmatch("(%d+):(%-?%d*):(%-?%d*)") do
        fid, low, high = tonumber(fid), tonumber(low), tonumber(high)
        local value, reaction = QH.Rep(fid)
        local ok = true
        if low then ok = RepAtLeast(value, reaction, low) end
        if ok and high then
            local over = RepAtLeast(value, reaction, high)
            if over == nil then ok = nil else ok = not over end
        end
        if not ok then return ok, fid, low, high end
    end
    return true
end

-- "Freundlich", "Freundlich (+1.500)" - Name der Stufe zu einem Rufwert.
function QH.RepWord(value)
    local step = 1
    for i, floor in ipairs(QH.REP_FLOOR) do if value >= floor then step = i end end
    local RR = WeintCodex.RaidRep
    local name = RR and RR.StandingName and RR.StandingName(step) or tostring(step)
    local more = value - QH.REP_FLOOR[step]
    if more <= 0 then return name end
    return string.format("%s (+%d)", name, more)
end

-- Zeile fuer Tooltips: "Erst ab Freundlich bei Holzschlundfeste - du: Neutral".
-- nil, wenn der Ruf reicht oder keiner verlangt ist.
function QH.RepLine(q)
    local ok, fid, low, high = QH.RepOK(q and q[24])
    if ok then return nil end
    local RR = WeintCodex.RaidRep
    local name = RR and RR.FactionName and RR.FactionName(fid) or ("Fraktion " .. fid)
    local value, reaction = QH.Rep(fid)
    local mine = reaction and RR and RR.StandingName and RR.StandingName(reaction) or "unbekannt"
    local tooMuch = high and (not low or RepAtLeast(value, reaction, low))
    return string.format(tooMuch and "Nur unter %s bei %s – du: %s" or "Erst ab %s bei %s – du: %s",
        QH.RepWord(tooMuch and high or low), name, mine)
end

-- Schwellen aller Fraktionen, die im Bestand eine Quest sperren. Fuer die
-- neuen Fraktionen von Forever dazu jede Stufe: ihre Geber bieten manches
-- erst spaeter an, ohne dass der Bestand es weiss (QH.NotOffered).
QH.REP_WATCH = { 2740, 2747, 2758, 2765, 2782, 2787, 2798, 2799, 2819, 2826, 2827 }
local repSteps, repRank = nil, {}
local function RepSteps()
    if repSteps then return repSteps end
    repSteps = {}
    local function add(fid, v)
        local s = repSteps[fid]
        if not s then s = {} repSteps[fid] = s end
        for _, o in ipairs(s) do if o == v then return end end
        s[#s + 1] = v
    end
    for _, raw in pairs(Data().q) do
        local rep = type(raw) == "string" and raw:match("\t(%d+:%-?%d*:%-?[%d:;%-]*)$")
        for fid, low, high in (rep or ""):gmatch("(%d+):(%-?%d*):(%-?%d*)") do
            if tonumber(low) then add(tonumber(fid), tonumber(low)) end
            if tonumber(high) then add(tonumber(fid), tonumber(high)) end
        end
    end
    for _, fid in ipairs(QH.REP_WATCH) do
        for i = 3, 8 do add(fid, QH.REP_FLOOR[i]) end
    end
    return repSteps
end

-- Gibt zwei Antworten: ist etwas neu zu rechnen (Schwelle ueberschritten oder
-- Ruf erstmals bekannt), und war es eine Schwelle? Die erste Antwort je
-- Fraktion ist der Ausgangspunkt - was ein Geber nicht anbot, bleibt gemerkt.
function QH.RepChanged()
    local changed, crossed = false, false
    for fid, steps in pairs(RepSteps()) do
        local value, reaction = QH.Rep(fid)
        if value or reaction then
            local rank = 0
            for i = 1, #steps do if RepAtLeast(value, reaction, steps[i]) then rank = rank + 1 end end
            if repRank[fid] ~= rank then
                changed = true
                if repRank[fid] ~= nil then crossed = true end
                repRank[fid] = rank
            end
        end
    end
    return changed, crossed
end

-- "avail", "low" oder nil: kann ich die Quest annehmen?
function QH.Offer(id, q, me)
    if not (me.level and (me.race or me.faction) and me.class) then return nil end
    if log[id] then return nil end
    if QH.NotOffered(id) or QH.NotYet(id) then return nil end
    if (q[3] or 0) > me.level then return nil end
    -- 1.0.7.25 (Spieler, Stufe 44: "Your Reward has Arrived!" als neue
    -- Quest beim Gastwirt, nicht annehmbar): Stufe 0 heisst im Bestand
    -- "unbekannt" - Belohnungs-, Wochen- und Sonderquests, die das Spiel
    -- nur unter Bedingungen anbietet, die der Bestand nicht kennt.
    -- Unbekannt ist kein "!" - steht sie im Log, zeigt das Log sie.
    if (q[2] or 0) <= 0 then return nil end
    -- 1.0.0.8 (Bericht: "in Ironforge viele Quests auf Stufe 60, ich bin 6"):
    -- eine Quest weit ueber der eigenen Stufe, deren "ab Stufe" fehlt oder 1
    -- ist, ist ein Loch in den Daten, kein Angebot. Wie Questie ab Werk
    -- (hoechstens die eigene Stufe): mehr als QH.ABOVE Stufen darueber nie.
    if (q[2] or 0) > me.level + QH.ABOVE then return nil end
    if not QH.RaceOK(q[4], me) or not Bit(q[5], me.class) then return nil end
    -- 1.0.0.3 (Bericht zum Start: "viele Quests auf der Minikarte, die noch
    -- nicht angenommen werden koennen"): wie Questie auch Hoechststufe,
    -- Beruf, Ruf und Zauber. Was der Client nicht beantworten kann (Ruf,
    -- Zauber), gilt nicht als annehmbar - unbekannt ist kein "!".
    if (q[18] or 0) > 0 and me.level > q[18] then return nil end
    if q[20] and q[20] ~= "" then return nil end
    if not QH.RepOK(q[24]) then return nil end
    if (q[16] or 0) > 0 and not QH.HasSkill(q[16], q[17] or 0) then return nil end
    for _, n in ipairs(q[19] or {}) do
        if QH.Done(n) == true or log[n] then return nil end
    end
    -- Wie Questie (QuestieDB.IsDoable): Elternquest muss im Log stehen,
    -- "ab Quest" erledigt oder im Log, Brotkrumen im Log sperren.
    for _, n in ipairs(q[21] or {}) do if not log[n] then return nil end end
    for _, n in ipairs(q[22] or {}) do if not (log[n] or QH.Done(n) == true) then return nil end end
    for _, n in ipairs(q[23] or {}) do if log[n] then return nil end end
    local done = QH.Done(id)
    if done ~= false then return nil end
    for _, p in ipairs(q[13] or {}) do
        if QH.Done(p) ~= true then return nil end
    end
    local single = q[14]
    if single and #single > 0 then
        local any = false
        for _, p in ipairs(single) do
            -- 6.61.4.0 (Beta-Test: "Quests, die ich noch nicht annehmen
            -- kann" - Waldweberei, solange Waldwebergift im Log stand):
            -- Voraussetzung heisst ABGEGEBEN, im Log genuegt nicht.
            if QH.Done(p) == true then any = true break end
        end
        if not any then return nil end
    end
    for _, x in ipairs(q[15] or {}) do
        if log[x] or QH.Done(x) == true then return nil end
    end
    local lvl = q[2] or 0
    if lvl > 0 and lvl < me.level - me.gray then return "low" end
    return "avail"
end

--------------------------------------------------
-- Feste (6.37.0.0)
--------------------------------------------------
-- Welche Quest zu welchem Fest gehoert: data/questevents.lua (Classic).
-- Welches Fest laeuft: der Kalender des Spiels, Feiertage des heutigen
-- Tages. Kann der Client das nicht sagen, gilt keines als laufend - eine
-- Festquest ausserhalb ihres Fests waere eine Quest, die es nicht gibt.

local eventOf
function QH.EventOf(id)
    if not eventOf then
        eventOf = {}
        for _, ev in ipairs(WeintCodex.QuestEvents or {}) do
            for _, q in ipairs(ev.quests) do eventOf[q] = ev end
        end
    end
    return eventOf[id]
end

QH.fest = { known = false, active = {}, titles = {} }
function QH.ReadCalendar()
    local E = QH.fest
    local cal, dt = _G.C_Calendar, _G.C_DateAndTime
    if not (cal and cal.GetNumDayEvents and cal.GetDayEvent and dt and dt.GetCurrentCalendarTime) then
        E.known = false
        return E
    end
    local ok, now = pcall(dt.GetCurrentCalendarTime)
    if not ok or type(now) ~= "table" then E.known = false return E end
    -- Monat 0 ist der, den der Kalender gerade zeigt: auf heute stellen,
    -- aber nicht, waehrend der Spieler darin blaettert.
    -- 6.37.0.1 (/wcui speicher: Questhilfe 36 MB/s): SetAbsMonth loest selbst
    -- CALENDAR_UPDATE_EVENT_LIST aus - darauf wurde neu gelesen, wieder
    -- gestellt ... eine Schleife, und die Minikarte rechnete jedes Bild alle
    -- Quests neu. Jetzt nur stellen, wenn der Kalender einen anderen Monat
    -- zeigt, und nie, waehrend er offen ist.
    local cf = _G.CalendarFrame
    local shown = cal.GetMonthInfo and select(2, pcall(cal.GetMonthInfo, 0))
    local month = type(shown) == "table" and K.Plain(shown.month)
    if cal.SetAbsMonth and month ~= now.month and not (type(cf) == "table" and cf.IsShown and cf:IsShown()) then
        pcall(cal.SetAbsMonth, now.month, now.year)
    end
    local okN, n = pcall(cal.GetNumDayEvents, 0, now.monthDay)
    n = okN and K.Plain(n)
    if type(n) ~= "number" then E.known = false return E end
    local before = E.sig
    for k in pairs(E.active) do E.active[k] = nil end
    for i = #E.titles, 1, -1 do E.titles[i] = nil end
    for i = 1, n do
        local okE, ev = pcall(cal.GetDayEvent, 0, now.monthDay, i)
        local title = okE and type(ev) == "table" and K.Plain(ev.title)
        if type(title) == "string" and (ev.calendarType == "HOLIDAY" or ev.calendarType == nil) then
            E.titles[#E.titles + 1] = title
            local low = title:lower()
            for _, def in ipairs(WeintCodex.QuestEvents or {}) do
                for _, w in ipairs(def.words) do
                    if low:find(w, 1, true) then E.active[def.key] = true end
                end
            end
        end
    end
    E.known = true
    local sig = ""
    for _, def in ipairs(WeintCodex.QuestEvents or {}) do
        if E.active[def.key] then sig = sig .. def.key .. " " end
    end
    E.sig, E.changed = sig, sig ~= before
    return E
end

-- Darf eine Festquest als neue Quest erscheinen?
function QH.EventAllowed(ev)
    if not ev then return true end
    if not Get("qhEvents") then return false end
    if Get("qhEventsAll") then return true end
    return QH.fest.active[ev.key] and true or false
end

--------------------------------------------------
-- Liste je Karte
--------------------------------------------------

--------------------------------------------------
-- Bestand lesen (6.30.5.0)
--------------------------------------------------
-- Jeder Eintrag ist EIN Text (data/questdb.lua): als Tabellen belegte der
-- Bestand 7 MB, als Text 1,6 MB. Gelesen wird ein Eintrag erst, wenn die
-- Karte ihn braucht, und nicht aufbewahrt. Tabellen (Pruefung) gehen durch.

local function List(text)
    local out = {}
    if text and text ~= "" then
        for v in text:gmatch("[^,]+") do out[#out + 1] = tonumber(v) end
    end
    return out
end

local fields = {}
function QH.Parse(raw)
    if type(raw) ~= "string" then return raw end
    local n = 0
    for f in (raw .. "\t"):gmatch("([^\t]*)\t") do
        n = n + 1
        fields[n] = f
    end
    local q = { fields[1] }
    for i = 2, 5 do q[i] = tonumber(fields[i]) or 0 end
    for i = 6, 15 do q[i] = List(fields[i]) end
    -- 1.0.0.3: Beruf (Fertigkeit-ID, ab), hoechstens Stufe, Folgequest, Sperren.
    for i = 16, 18 do q[i] = tonumber(fields[i]) or 0 end
    q[19] = List(fields[19])
    q[20] = fields[20] or ""
    for i = 21, 23 do q[i] = List(fields[i]) end
    q[24] = fields[24] or ""
    for i = 16, 24 do fields[i] = nil end
    return q
end
function QH.Quest(id) return QH.Parse(Data().q[id]) end

-- 1.0.29.0 (Spieler: "bei Vorquests sehen, wo die Questreihe beginnt und
-- welche Voraussetzungen"): vom Bestand rueckwaerts bis zur ersten Quest
-- ("alle vorher", sonst "eine vorher"). Gibt nil, wenn es keine Vorquest
-- gibt, sonst { root, name, steps, npc, npcName, map, x, y, level, prof, locked }.
function QH.ChainStart(id)
    local d = Data()
    if not (d and d.q and d.q[id]) then return nil end
    local cur, seen, steps = id, { [id] = true }, 0
    for _ = 1, 30 do
        local q = QH.Quest(cur)
        local pre = q and ((q[13] and q[13][1]) or (q[14] and q[14][1]))
        if not pre or seen[pre] or not d.q[pre] then break end
        seen[pre] = true
        cur, steps = pre, steps + 1
    end
    if cur == id then return nil end
    local r = QH.Quest(cur)
    local out = { root = cur, name = r[1], steps = steps, level = r[3] or 0,
                  prof = (r[16] or 0) > 0 and r[16] or nil, profMin = r[17] or 0,
                  locked = (r[20] or "") ~= "", rep = QH.RepLine(r) }
    local npc = r[6] and r[6][1]
    local rec = npc and d.n and d.n[npc]
    if rec then
        out.npc, out.npcName = npc, QH.Name(rec)
        local m, x, y = tostring(rec):match("\t(%d+):([%d%.]+),([%d%.]+)")
        if m then out.map, out.x, out.y = tonumber(m), tonumber(x), tonumber(y) end
    end
    return out
end

function QH.Name(rec)
    if type(rec) == "table" then return rec[1] end
    if type(rec) == "string" then return rec:match("^([^\t]*)") end
    return nil
end

-- Wer einen Gegenstand fallen laesst: {NPCs}, {Objekte}.
function QH.Item(raw)
    if type(raw) ~= "string" then return raw end
    local a, b = raw:match("^([^\t]*)\t(.*)$")
    return { List(a), List(b) }
end

-- Lagen eines NPC/Objekts auf `mapID`: ruft add(x, y) je Lage.
function QH.Places(rec, mapID, add)
    if type(rec) == "string" then
        local key = mapID .. ":"
        local at = rec:find("\t" .. key, 1, true) or rec:find(";" .. key, 1, true)
        if not at then return 0 end
        local seg = rec:match("^[^;]*", at + 1 + #key)
        local count, x = 0, nil
        for v in seg:gmatch("[^,]+") do
            if x then
                add(x, tonumber(v))
                count, x = count + 1, nil
            else
                x = tonumber(v)
            end
        end
        return count
    end
    if type(rec) ~= "table" then return 0 end
    local i, n = 2, #rec
    local count = 0
    while i <= n do
        local map = rec[i]
        local j = i + 1
        while j < n and rec[j] ~= 0 do
            if map == mapID then
                add(rec[j], rec[j + 1])
                count = count + 1
            end
            j = j + 2
        end
        i = j + 1
    end
    return count
end

-- 1.1.10.3: alle Lagen eines NPC/Objekts, auf jeder Karte: ruft
-- add(map, x, y) je Lage, hoechstens `cap` Mal. Zahl.
function QH.EachPlace(rec, add, cap)
    cap = cap or 400
    local count = 0
    if type(rec) == "string" then
        local body = rec:match("^[^\t]*\t(.*)$")
        if not body then return 0 end
        for seg in body:gmatch("[^;]+") do
            local m, coords = seg:match("^(%d+):(.*)$")
            local map, x = tonumber(m), nil
            if map then
                for v in coords:gmatch("[^,]+") do
                    if x then
                        local y = tonumber(v)
                        if y then add(map, x, y) count = count + 1 end
                        if count >= cap then return count end
                        x = nil
                    else
                        x = tonumber(v)
                    end
                end
            end
        end
        return count
    end
    if type(rec) ~= "table" then return 0 end
    local i, n = 2, #rec
    while i <= n do
        local map = rec[i]
        local j = i + 1
        while j < n and rec[j] ~= 0 do
            add(map, rec[j], rec[j + 1])
            count = count + 1
            if count >= cap then return count end
            j = j + 2
        end
        i = j + 1
    end
    return count
end

-- Wo eine Quest im Bestand liegt, ohne Karte: erfuellt beim Abgabe-NPC
-- (oder -Objekt), offen bei den Zielen. Ruft add(map, x, y) je Lage. Zahl.
-- Gelesen vom Questpfeil, wenn der Client fuer eine Quest keinen Ort nennt
-- (1.1.10.3, "Das Grossdrachenauge": Haleh auf dem Gipfel von Mazthoril).
function QH.QuestPlaces(questID, done, add)
    local d = Data()
    local q = type(questID) == "number" and QH.Parse(d.q[questID])
    if type(q) ~= "table" then return 0 end
    local n = 0
    if done then
        for _, npc in ipairs(q[8] or {}) do n = n + QH.EachPlace(d.n[npc], add) end
        for _, ob in ipairs(q[9] or {}) do n = n + QH.EachPlace(d.o[ob], add) end
        return n
    end
    for _, npc in ipairs(q[10] or {}) do n = n + QH.EachPlace(d.n[npc], add) end
    for _, ob in ipairs(q[11] or {}) do n = n + QH.EachPlace(d.o[ob], add) end
    for _, item in ipairs(q[12] or {}) do
        local src = QH.Item(d.i[item])
        if src then
            for _, npc in ipairs(src[1]) do n = n + QH.EachPlace(d.n[npc], add) end
            for _, ob in ipairs(src[2]) do n = n + QH.EachPlace(d.o[ob], add) end
        end
    end
    return n
end

-- Fundorte der Ziele einer Quest auf `mapID` (Gegner, Objekte, wer die
-- Gegenstaende fallen laesst): ruft fn(x, y) je Lage, x/y 0..1. Zahl.
-- Gelesen von der Zielmarke des Questpfeils (6.75.3.0): "bin ich im Gebiet".
function QH.TargetSpots(questID, mapID, fn)
    local d = Data()
    local q = type(questID) == "number" and QH.Parse(d.q[questID])
    if type(q) ~= "table" or type(mapID) ~= "number" then return 0 end
    local n = 0
    for _, npc in ipairs(q[10] or {}) do n = n + QH.Places(d.n[npc], mapID, fn) end
    for _, ob in ipairs(q[11] or {}) do n = n + QH.Places(d.o[ob], mapID, fn) end
    for _, item in ipairs(q[12] or {}) do
        local src = QH.Item(d.i[item])
        if src then
            for _, npc in ipairs(src[1]) do n = n + QH.Places(d.n[npc], mapID, fn) end
            for _, ob in ipairs(src[2]) do n = n + QH.Places(d.o[ob], mapID, fn) end
        end
    end
    return n
end

--------------------------------------------------
-- Angebote des Spiels selbst (1.0.5.25)
--------------------------------------------------
-- Wunsch: "Alles, was die Minikarte anzeigt, will ich vorher schon auf der
-- Karte sehen." Die "!" der Minikarte kommen vom Spiel (C_QuestLine). Dieselbe
-- Abfrage fuer die offene Karte: was das Spiel dort anbietet, mit Lage. Es
-- ergaenzt den Bestand - eine Quest, die der Bestand schon zeigt, kommt nicht
-- doppelt. Fehlt die Abfrage, bleibt es beim Bestand.
QH.gameNames = {}
QH.gameStats = { asked = 0, got = 0, api = nil }
function QH.GameOffers(mapID)
    local ql = _G.C_QuestLine
    local out = {}
    if not (ql and ql.GetAvailableQuestLines) then QH.gameStats.api = false return out end
    QH.gameStats.api = true
    -- Anfragen hoechstens einmal je Karte und Minute: die Antwort kommt als
    -- QUESTLINE_UPDATE, das rechnet neu - und jede Rechnung fragte sonst
    -- wieder (Schleife).
    local now = _G.GetTime and K.Plain(_G.GetTime()) or 0
    if type(now) ~= "number" then now = 0 end
    QH.gameAsked = QH.gameAsked or {}
    local last = QH.gameAsked[mapID]
    if ql.RequestQuestLinesForMap and (not last or now - last > 60) then
        QH.gameAsked[mapID] = now
        pcall(ql.RequestQuestLinesForMap, mapID)
    end
    local ok, lines = pcall(ql.GetAvailableQuestLines, mapID)
    QH.gameStats.asked = QH.gameStats.asked + 1
    if not ok or type(lines) ~= "table" then return out end
    for _, info in ipairs(lines) do
        if type(info) == "table" then
            local id = K.Plain(info.questID)
            local x, y = K.Plain(info.x), K.Plain(info.y)
            if type(id) == "number" and type(x) == "number" and type(y) == "number" and x > 0 and y > 0 then
                local name = K.Plain(info.questName)
                if type(name) == "string" and name ~= "" then QH.gameNames[id] = name end
                out[#out + 1] = { id = id, x = x, y = y, hidden = K.Plain(info.isHidden) == true }
            end
        end
    end
    QH.gameStats.got = #out
    return out
end

local forMap = {}
QH.stats = { built = 0, avail = 0, turnin = 0, target = 0, book = 0 }

local function Add(out, seen, kind, who, isObj, quest, x, y, faint, sub)
    local key = kind .. (isObj and "o" or "n") .. who .. ":" .. x .. ":" .. y
    local e = seen[key]
    if e then
        e.quests[#e.quests + 1] = quest
        if not faint then e.faint = false end
        return
    end
    e = { kind = kind, who = who, obj = isObj, x = x, y = y, quests = { quest }, faint = faint, sub = sub }
    seen[key] = e
    out[#out + 1] = e
end

-- 6.61.7.0 (Beta-Test: Minikarte und Karte voller Ziel-Punkte - jede
-- Fundstelle eines Pilzes ein eigener Punkt, "sieht scheisse aus, man
-- erkennt nichts mehr"): Ziele derselben Quest und Art, die naeher als
-- QH.CLUSTER (Anteil der Kartenbreite) beieinander liegen, werden EIN
-- Punkt in ihrer Mitte; e.count sagt, wie viele Stellen er vertritt.
QH.CLUSTER = 0.06
-- Questgebiete einer Quest auf dieser Karte (Text "Karte,x,y;...").
function QH.Camps(out, seen, id, mapID)
    local raw = WeintCodex.QuestSpotsNF and WeintCodex.QuestSpotsNF[id]
    if type(raw) ~= "string" then return 0 end
    local n = 0
    for m, x, y in raw:gmatch("(%d+),([%d%.]+),([%d%.]+)") do
        if tonumber(m) == mapID then
            Add(out, seen, "target", 0, false, id, tonumber(x) / 100, tonumber(y) / 100, nil, "camp")
            n = n + 1
        end
    end
    return n
end

function QH.Cluster(list)
    local out, groups = {}, {}
    local r2 = QH.CLUSTER * QH.CLUSTER
    for _, e in ipairs(list) do
        if e.kind ~= "target" then
            out[#out + 1] = e
        else
            local key = (e.quests[1] or 0) .. (e.sub or "")
            local g = groups[key]
            if not g then g = {} groups[key] = g end
            local hit
            for _, c in ipairs(g) do
                local dx, dy = c.x - e.x, c.y - e.y
                if dx * dx + dy * dy <= r2 then hit = c break end
            end
            if hit then
                local n = hit.count
                hit.x = (hit.x * n + e.x) / (n + 1)
                hit.y = (hit.y * n + e.y) / (n + 1)
                hit.count = n + 1
                for _, q in ipairs(e.quests) do
                    local known = false
                    for _, h in ipairs(hit.quests) do if h == q then known = true break end end
                    if not known then hit.quests[#hit.quests + 1] = q end
                end
            else
                e.count = 1
                g[#g + 1] = e
                out[#out + 1] = e
            end
        end
    end
    return out
end

-- 1.0.8.26 (/wcui speicher: "Karte: Questhilfe" 515 KB/s, ein Aufruf
-- 65 ms): jeder Neuaufbau zerlegte alle 5600 Quests des Bestands - rund
-- 11 MB Abfall, auch auf einer Karte ohne ein einziges Symbol. Jetzt EIN
-- Verzeichnis Karte -> Quests, die dort einen Geber, eine Abgabe, ein Ziel
-- oder ein Questgebiet haben (einmal je Sitzung, beim Anmelden); der
-- Neuaufbau liest nur noch diese. Was es nicht kennt, haette auf der Karte
-- ohnehin nichts gezeichnet (QH.Places/QH.Camps fanden dort nichts).
local mapIndex, mapIndexFor
local function MapsOfRec(rec, mark)
    if type(rec) == "string" then
        for m in rec:gmatch("[\t;](%d+):") do mark(tonumber(m)) end
    elseif type(rec) == "table" then
        local i, n = 2, #rec
        while i <= n do
            mark(rec[i])
            local j = i + 1
            while j < n and rec[j] ~= 0 do j = j + 2 end
            i = j + 1
        end
    end
end

function QH.MapIndex()
    local d = Data()
    if mapIndex and mapIndexFor == d then return mapIndex end
    local idx = {}
    local spots = WeintCodex.QuestSpotsNF
    local id, seen = nil, {}
    local function mark(m)
        if type(m) ~= "number" or seen[m] then return end
        seen[m] = true
        local l = idx[m]
        if not l then l = {} idx[m] = l end
        l[#l + 1] = id
    end
    for qid, raw in pairs(d.q) do
        id = qid
        for k in pairs(seen) do seen[k] = nil end
        local q = QH.Parse(raw)
        if type(q) == "table" then
            for _, f in ipairs({ 6, 8, 10 }) do
                for _, npc in ipairs(q[f] or {}) do MapsOfRec(d.n[npc], mark) end
            end
            for _, f in ipairs({ 7, 9, 11 }) do
                for _, ob in ipairs(q[f] or {}) do MapsOfRec(d.o[ob], mark) end
            end
            for _, item in ipairs(q[12] or {}) do
                local src = QH.Item(d.i[item])
                if src then
                    for _, npc in ipairs(src[1]) do MapsOfRec(d.n[npc], mark) end
                    for _, ob in ipairs(src[2]) do MapsOfRec(d.o[ob], mark) end
                end
            end
        end
        local sp = type(spots) == "table" and spots[qid]
        if type(sp) == "string" then
            for m in sp:gmatch("(%d+),[%d%.]+,[%d%.]+") do mark(tonumber(m)) end
        end
    end
    mapIndex, mapIndexFor = idx, d
    QH.stats.indexed = (QH.stats.indexed or 0) + 1
    return idx
end

local NONE = {}
-- 1.0.14.4 (Spieler: Quests, die erst eine Folgequest freischaltet): was
-- der Geber im Gespraech NICHT anbietet, ist fuer diesen Charakter nicht
-- annehmbar - wie Questie bei Tagesquests (ValidateAvailableQuestsFromGossipShow),
-- hier fuer alle. Der Client hat das letzte Wort; die Datenbank kennt nicht
-- jede Voraussetzung. Nur aus dem Gespraechsfenster mit Quest-IDs, nur fuer
-- den erkannten NPC. Zurueck kommt alles beim Stufenaufstieg, die eines
-- Gebers, sobald bei ihm eine Quest abgegeben wird, und jede, die er wieder
-- anbietet. Gespeichert je Charakter (Stufe dabei).
local notOffered      -- [Quest] = NPC
local function NOStore()
    if notOffered then return notOffered end
    local st = K.CharState and K.CharState()
    local lvl = _G.UnitLevel and K.Plain(_G.UnitLevel("player"))
    if st then
        if type(st.qhNotOffered) ~= "table" or st.qhNotOffered.level ~= lvl then
            st.qhNotOffered = { level = lvl, q = {} }
        end
        notOffered = st.qhNotOffered.q
    else
        notOffered = {}
    end
    return notOffered
end
function QH.NotOffered(id)
    return NOStore()[id] ~= nil
end
function QH.ForgetNotOffered(npc)
    local t = NOStore()
    local any = false
    for q, n in pairs(t) do
        if npc == nil or n == npc then t[q] = nil any = true end
    end
    if npc == nil then
        local st = K.CharState and K.CharState()
        if st then st.qhNotOffered = nil end
        notOffered = nil
    end
    return any
end

local function DialogNpc(unit)
    local g = _G.UnitGUID and _G.UnitGUID(unit)
    g = K.Plain(g)
    if type(g) ~= "string" then return nil end
    local kind, id = g:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
    if kind ~= "Creature" then return nil end
    return tonumber(id)
end
QH.DialogNpc = DialogNpc

-- Liest das Gespraech: angebotene und laufende Quests mit Nummer. nil, wenn
-- der Client keine vollstaendige Liste mit Nummern gibt.
function QH.ReadGossip()
    local gi = _G.C_GossipInfo
    if not (gi and gi.GetAvailableQuests and gi.GetActiveQuests) then return nil end
    local seen = {}
    for _, fn in ipairs({ gi.GetAvailableQuests, gi.GetActiveQuests }) do
        local ok, list = pcall(fn)
        if not ok or type(list) ~= "table" then return nil end
        for _, e in ipairs(list) do
            local id = type(e) == "table" and K.Plain(e.questID) or nil
            if type(id) ~= "number" or id <= 0 then return nil end
            seen[id] = true
        end
    end
    return seen
end

local giversOf     -- [NPC] = { Quest, ... } (lazy)
function QH.QuestsOfGiver(npc)
    if not giversOf then
        giversOf = {}
        local d = Data()
        for id, raw in pairs(d.q) do
            local f6 = type(raw) == "string" and raw:match("^[^\t]*\t[^\t]*\t[^\t]*\t[^\t]*\t[^\t]*\t([^\t]*)") or nil
            for v in (f6 or ""):gmatch("%d+") do
                local n = tonumber(v)
                giversOf[n] = giversOf[n] or {}
                table.insert(giversOf[n], id)
            end
        end
    end
    return giversOf[npc]
end

function QH.LearnFromGossip()
    local npc = DialogNpc("npc")
    if not npc then return 0 end
    local offered = QH.ReadGossip()
    if not offered then return 0 end
    local t, changed = NOStore(), 0
    for id in pairs(offered) do
        if t[id] then t[id] = nil changed = changed + 1 end
    end
    local me = QH.Me()
    for _, id in ipairs(QH.QuestsOfGiver(npc) or NONE) do
        if not offered[id] and not t[id] then
            local offer = QH.Offer(id, QH.Quest(id), me)
            if offer then t[id] = npc changed = changed + 1 end
        end
    end
    if changed > 0 then QH.Forget() end
    return changed
end

-- 1.0.14.4 (Spieler: „immer noch Quests auf der Karte, die nicht annehmbar
-- sind“; wie Questie, AvailableQuests._AddStarter): ein Geber, der nur der
-- anderen Fraktion freundlich ist, bietet dir nichts an - auch wenn die Quest
-- selbst kein Volk vorschreibt. Fraktion unbekannt: kein Filter.
local onlyFaction
function QH.FriendlyGiver(npc, me)
    if not me.faction then return true end
    if not onlyFaction then
        onlyFaction = {}
        local nf = Data().nf or {}
        for _, side in ipairs({ "A", "H" }) do
            for v in (nf[side] or ""):gmatch("%d+") do onlyFaction[tonumber(v)] = side end
        end
    end
    local side = onlyFaction[npc]
    return side == nil or side == (me.faction == "Alliance" and "A" or "H")
end

function QH.ForMap(mapID)
    if type(mapID) ~= "number" then return {} end
    local cached = forMap[mapID]
    if cached then return cached end
    local out, seen = {}, {}
    local d = Data()
    local me = QH.Me()
    local wantA, wantL = Get("qhAvail"), Get("qhLow")
    local wantT, wantZ = Get("qhTurnin"), Get("qhTargets")
    local focus = QH.Focus()
    QH.builtFocus = focus
    local allZ = Get("qhAllTargets")
    for _, id in ipairs(QH.MapIndex()[mapID] or NONE) do
        local q = QH.Parse(d.q[id])
        if wantA and QH.EventAllowed(QH.EventOf(id)) then
            local offer = not QH.IsHidden(id) and QH.Offer(id, q, me)
            if offer == "avail" or (offer == "low" and wantL) then
                for _, npc in ipairs(q[6]) do
                    if QH.FriendlyGiver(npc, me) then
                        QH.Places(d.n[npc], mapID, function(x, y) Add(out, seen, "avail", npc, false, id, x, y, offer == "low") end)
                    end
                end
                for _, ob in ipairs(q[7]) do
                    QH.Places(d.o[ob], mapID, function(x, y) Add(out, seen, "avail", ob, true, id, x, y, offer == "low") end)
                end
            end
        end
        if log[id] then
            local done = logDone[id] and true or false
            if wantT then
                for _, npc in ipairs(q[8]) do
                    QH.Places(d.n[npc], mapID, function(x, y) Add(out, seen, "turnin", npc, false, id, x, y, not done) end)
                end
                for _, ob in ipairs(q[9]) do
                    QH.Places(d.o[ob], mapID, function(x, y) Add(out, seen, "turnin", ob, true, id, x, y, not done) end)
                end
            end
            if wantZ and not done and (allZ or id == focus) then
                local before = #out
                for _, npc in ipairs(q[10]) do
                    QH.Places(d.n[npc], mapID, function(x, y) Add(out, seen, "target", npc, false, id, x, y, nil, "slay") end)
                end
                for _, ob in ipairs(q[11]) do
                    QH.Places(d.o[ob], mapID, function(x, y) Add(out, seen, "target", ob, true, id, x, y, nil, "object") end)
                end
                for _, item in ipairs(q[12]) do
                    local src = QH.Item(d.i[item])
                    if src then
                        for _, npc in ipairs(src[1]) do
                            QH.Places(d.n[npc], mapID, function(x, y) Add(out, seen, "target", npc, false, id, x, y, nil, "loot") end)
                        end
                        for _, ob in ipairs(src[2]) do
                            QH.Places(d.o[ob], mapID, function(x, y) Add(out, seen, "target", ob, true, id, x, y, nil, "loot") end)
                        end
                    end
                end
                -- 1.0.7.29: kennt der Questbestand keine Ziellage, die
                -- Questgebiete aus data/questspots_nf.lua (von Spielern
                -- gesammelt) - z. B. Gegenstaende, deren Objekt keine Lage hat.
                if #out == before then QH.Camps(out, seen, id, mapID) end
            end
        end
    end
    if wantA then
        local have = {}
        for _, e in ipairs(out) do
            if e.kind == "avail" then for _, id in ipairs(e.quests) do have[id] = true end end
        end
        for _, g in ipairs(QH.GameOffers(mapID)) do
            if not have[g.id] and not log[g.id] and not QH.IsHidden(g.id) and (not g.hidden or wantL) then
                have[g.id] = true
                Add(out, seen, "avail", 0, false, g.id, g.x, g.y, g.hidden)
                out[#out].game = true
            end
        end
    end
    out = QH.Cluster(out)
    -- 6.57.0.0: Buecher der Bibliothek, die noch fehlen (modules/library.lua).
    local LB = WeintCodex.Library
    if Get("qhBooks") and LB and LB.Missing then
        for _, b in ipairs(LB.Missing()) do
            if b[5] == mapID then
                out[#out + 1] = { kind = "book", book = b, x = b[6] / 100, y = b[7] / 100, quests = {} }
            end
        end
    end
    for _, e in ipairs(out) do e.map = mapID end
    -- Ziele unten, Geber oben.
    local order = { target = 1, book = 2, turnin = 3, avail = 4 }
    table.sort(out, function(a, b)
        if a.kind ~= b.kind then return order[a.kind] < order[b.kind] end
        if a.x ~= b.x then return a.x < b.x end
        return a.y < b.y
    end)
    local st = QH.stats
    st.built, st.avail, st.turnin, st.target, st.book = st.built + 1, 0, 0, 0, 0
    for _, e in ipairs(out) do st[e.kind] = st[e.kind] + 1 end
    forMap[mapID] = out
    return out
end

-- 1.1.39.0 (Update_28_12): Quests, die du nicht machen willst, von der Karte
-- nehmen - je Charakter, zurueck ueber die Einstellungsseite.
local function HiddenStore(create)
    local sd, IV = WeintCodex.SavedData, WeintCodex.UIInventory
    local me = IV and IV.Me and IV.Me()
    if type(sd) ~= "table" or not me then return nil end
    if type(sd.questHidden) ~= "table" then
        if not create then return nil end
        sd.questHidden = {}
    end
    if create then sd.questHidden[me] = sd.questHidden[me] or {} end
    return sd.questHidden[me]
end
function QH.IsHidden(id)
    local s = HiddenStore(false)
    return s ~= nil and s[id] == true
end
function QH.HiddenCount()
    local n = 0
    for _ in pairs(HiddenStore(false) or NONE) do n = n + 1 end
    return n
end
function QH.Hide(quests)
    local s = HiddenStore(true)
    if not s then return 0 end
    for _, id in ipairs(quests) do s[id] = true end
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. (#quests == 1 and "Eine Quest" or (#quests .. " Quests"))
        .. " auf der Karte ausgeblendet. Zurückholen: Einstellungen → Questhilfe.")
    QH.Forget()
    QH.Place()
    return #quests
end
function QH.ShowHidden()
    local s = HiddenStore(false)
    for id in pairs(s or NONE) do s[id] = nil end
    QH.Forget()
    QH.Place()
end

function QH.Forget()
    for k in pairs(forMap) do forMap[k] = nil end
end

--------------------------------------------------
-- Symbole
--------------------------------------------------

local pins = {}
QH.pins = pins

-- 6.55.0.0 (Wunsch: "Questhilfe insgesamt viel besser und
-- professioneller"): Tooltip mit Ordnung - Name, Art, je Quest Stufe in
-- der Schwierigkeitsfarbe des Spiels, bei Quests im Log der Stand der
-- Ziele vom Client ("3/8"), Erledigtes gedaempft mit Haken.
local MEDIA_UI = "Interface\\AddOns\\WeintCodex\\media\\ui\\"
local CHECK = "|T" .. MEDIA_UI .. "icon_check:12:12:0:0|t "

function QH.Hue(id)
    local GC = WeintCodex.GameColors
    return GC["questHue" .. ((tonumber(id) or 0) % 6 + 1)] or C.textBright
end

local function LevelColor(lvl)
    -- 1.0.5.9: dieselbe klassische Regel wie fuer Gegner (K.DifficultyColor).
    local dc = type(lvl) == "number" and lvl > 0 and WeintCodex.UIKit.DifficultyColor(lvl)
    if dc then return dc[1], dc[2], dc[3] end
    if type(lvl) == "number" and lvl > 0 and _G.GetQuestDifficultyColor then
        local ok, c = pcall(_G.GetQuestDifficultyColor, lvl)
        if ok and type(c) == "table" and type(c.r) == "number" then return c.r, c.g, c.b end
    end
    local n = C.textNormal
    return n[1], n[2], n[3]
end

-- Ziele einer Quest im Log, vom Client: { { text, done } ... } oder nil.
function QH.Objectives(id)
    local ql = _G.C_QuestLog
    if not (log[id] and ql and ql.GetQuestObjectives) then return nil end
    local ok, objs = pcall(ql.GetQuestObjectives, id)
    if not ok or type(objs) ~= "table" then return nil end
    local out = {}
    for _, o in ipairs(objs) do
        local text = type(o) == "table" and K.Plain(o.text)
        if type(text) == "string" and text ~= "" then
            out[#out + 1] = { text = text, done = K.Bool(o.finished, false) }
        end
    end
    return #out > 0 and out or nil
end

local function QuestLine(id)
    local q = QH.Quest(id)
    if not q then return QH.gameNames[id] or "?" end
    local lvl = q[2] or 0
    return (lvl > 0 and ("[" .. lvl .. "] ") or "") .. q[1]
end

QH.KIND_TEXT = { avail = "Neue Quest", turnin = "Abgabe", target = "Questziel" }

local function Tooltip(self)
    local gt = _G.GameTooltip
    local e = self.entry
    if not (gt and e) then return end
    local d = Data()
    gt:SetOwner(self, "ANCHOR_RIGHT")
    if e.kind == "book" then
        local LB = WeintCodex.Library
        local b = e.book
        local t, m, g = C.textBright, C.textMuted, C.gold
        gt:SetText(LB.BookName(b), t[1], t[2], t[3])
        gt:AddLine("Buch der Bibliothek · noch nicht abgegeben", g[1], g[2], g[3])
        local line = LB.Line(LB.Progress())
        if line then gt:AddLine(line, C.textNormal[1], C.textNormal[2], C.textNormal[3]) end
        gt:AddLine(string.format("%s %.1f, %.1f", LB.ZoneName(b[5]) or "", b[6], b[7]), m[1], m[2], m[3])
        gt:AddLine(" ")
        gt:AddLine("Klick: Questpfeil dorthin", m[1], m[2], m[3])
        gt:AddLine("Von Spielern gesammelt.", m[1], m[2], m[3], true)
        gt:Show()
        return
    end
    local rec = e.obj and d.o[e.who] or d.n[e.who]
    local t, n, m = C.textBright, C.textNormal, C.textMuted
    gt:SetText(QH.Name(rec) or (e.game and "Questgeber") or (e.sub == "camp" and "Questgebiet") or "?", t[1], t[2], t[3])
    local head = QH.KIND_TEXT[e.kind] or "Quest"
    if e.kind == "target" then
        head = ({ slay = "Gegner", loot = "Beute", object = "Gegenstand in der Welt", camp = "Ziel in diesem Gebiet" })[e.sub or "slay"] or head
    end
    local hc = e.kind == "avail" and C.gold or (e.kind == "turnin" and C.green) or C.infoBright
    gt:AddLine(head, hc[1], hc[2], hc[3])
    if (e.count or 1) > 1 then
        gt:AddLine("Gebiet · " .. e.count .. " Fundstellen in der Nähe", m[1], m[2], m[3])
    end
    gt:AddLine(" ")
    for i, id in ipairs(e.quests) do
        if i > 6 then
            gt:AddLine("… und " .. (#e.quests - 6) .. " weitere", m[1], m[2], m[3])
            break
        end
        local q = QH.Quest(id)
        local r, g, b = LevelColor(q and q[2])
        local right, rr, rg, rb = "", m[1], m[2], m[3]
        if e.kind == "turnin" then
            if logDone[id] then right, rr, rg, rb = "fertig", C.green[1], C.green[2], C.green[3]
            else right = "noch offen" end
        end
        local ev = QH.EventOf(id)
        if ev then right = (right ~= "" and (right .. " · ") or "") .. ev.name end
        if e.kind == "target" then
            local hue = QH.Hue(id)
            gt:AddDoubleLine("|cff" .. string.format("%02x%02x%02x", hue[1] * 255, hue[2] * 255, hue[3] * 255)
                .. "●|r " .. QuestLine(id), right, r, g, b, rr, rg, rb)
        else
            gt:AddDoubleLine(QuestLine(id), right, r, g, b, rr, rg, rb)
        end
        if e.kind ~= "avail" then
            for _, o in ipairs(QH.Objectives(id) or {}) do
                if o.done then
                    gt:AddLine("    " .. CHECK .. o.text, m[1], m[2], m[3])
                else
                    gt:AddLine("    " .. o.text, n[1], n[2], n[3])
                end
            end
        end
    end
    gt:AddLine(" ")
    if e.kind == "avail" then
        gt:AddLine("Klick: Questpfeil zu diesem Questgeber · Umschalt+Rechtsklick: ausblenden", m[1], m[2], m[3], true)
    else
        gt:AddLine("Klick: diese Quest verfolgen · Rechtsklick: lösen", m[1], m[2], m[3], true)
    end
    if e.game then
        gt:AddLine("Angabe des Spiels.", m[1], m[2], m[3], true)
    else
        gt:AddLine("Von Spielern gesammelt.", m[1], m[2], m[3], true)
    end
    gt:Show()
end

function QH.GuideTo(e)
    local QA = WeintCodex.UIQuestArrow
    if not (e and e.map and QA and QA.SetCustom) then return false end
    local d = Data()
    local rec = e.obj and d.o[e.who] or d.n[e.who]
    local quests = e.quests
    QA.SetCustom({ map = e.map, x = e.x, y = e.y,
        title = "Questgeber: " .. (QH.Name(rec) or (e.game and QH.gameNames[quests[1]]) or "?"),
        done = function()
            for _, id in ipairs(quests) do if log[id] then return true end end
            return false
        end })
    return true
end

local function NewPin(holder)
    local p = CreateFrame("Frame", nil, holder)
    p:EnableMouse(true)
    -- Ein Bild je Symbol (6.30.6.0): "!" und "?" vom Spiel, Ziele aus
    -- media/questhelper (siehe QH.ICONS).
    -- 6.55.0.0: "!" und "?" auf weichem Schatten (lesbar auf heller
    -- Karte); Ziele als runde Marke - dunkler Grund, Ring in der Farbe der
    -- Quest, Zeichen hell. Unter der Maus waechst die Marke etwas.
    p.halo = p:CreateTexture(nil, "BACKGROUND")
    p.halo:SetPoint("CENTER")
    p.halo:SetTexture(MEDIA_UI .. "halo")
    p.ring = p:CreateTexture(nil, "BORDER")
    p.ring:SetAllPoints(p)
    p.ring:SetTexture(MEDIA_UI .. "disc")
    p.disc = p:CreateTexture(nil, "BORDER", nil, 1)
    p.disc:SetPoint("TOPLEFT", p, "TOPLEFT", 2, -2)
    p.disc:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -2, 2)
    p.disc:SetTexture(MEDIA_UI .. "disc")
    local pd = WeintCodex.GameColors.pinDisc
    p.disc:SetVertexColor(pd[1], pd[2], pd[3], pd[4])
    p.icon = p:CreateTexture(nil, "ARTWORK")
    p.icon:SetPoint("CENTER")
    p:SetScript("OnEnter", function(self)
        self.icon:SetSize(self._glyph * 1.2, self._glyph * 1.2)
        Tooltip(self)
    end)
    -- Links: diese Quest waehlen (mehrere: bei jedem Klick die naechste);
    -- rechts: Wahl loesen. Nur Quests aus dem Questlog.
    p:SetScript("OnMouseUp", function(self, button)
        local e = self.entry
        if not e then return end
        if e.kind == "book" then
            if button == "LeftButton" and WeintCodex.Library then WeintCodex.Library.Guide(e.book) end
            return
        end
        -- 1.1.39.0: Umschalt+Rechtsklick blendet die Quests dieses Gebers aus.
        if button == "RightButton" and e.kind == "avail" and _G.IsShiftKeyDown and K.Bool(_G.IsShiftKeyDown(), false) then
            QH.Hide(e.quests)
            if _G.GameTooltip then _G.GameTooltip:Hide() end
            return
        end
        if button == "RightButton" then QH.SetFocus(nil) return end
        -- 6.61.4.0 (Wunsch: "mit einem Klick diesen Questgeber anwaehlen,
        -- damit mich der Pfeil hinleitet"): Pfeil zum Geber, bis eine
        -- seiner Quests im Questlog steht.
        if e.kind == "avail" then
            QH.GuideTo(e)
            Tooltip(self)
            return
        end
        local mine = {}
        for _, id in ipairs(e.quests) do if log[id] then mine[#mine + 1] = id end end
        if #mine == 0 then return end
        local pick = mine[1]
        for i, id in ipairs(mine) do
            if id == QH.focus then pick = mine[i % #mine + 1] break end
        end
        QH.SetFocus(pick)
        Tooltip(self)
    end)
    p:SetScript("OnLeave", function(self)
        self.icon:SetSize(self._glyph, self._glyph)
        if _G.GameTooltip then _G.GameTooltip:Hide() end
    end)
    p._glyph = QH.SIZE
    p:Hide()
    return p
end

-- 6.30.6.0 (Beta-Test mit Bild: "die Symbole sehen richtig scheisse aus -
-- nutz, was Blizzard zur Verfuegung stellt"). "!" und "?" sind die
-- Questsymbole des Spiels: zuerst als Atlas (nur, wenn der Client ihn
-- kennt - C_Texture.GetAtlasInfo), sonst die Bilder des Gespraechsfensters,
-- die es seit dem ersten Tag gibt. Grau = entsaettigt (zu leicht, nicht
-- fertig). Die Ziele zeigen, was zu tun ist - Schwert (toeten), Beutel
-- (Beute), Zahnrad (Objekt): Bilder aus pfQuest unter MIT
-- (media/questhelper/LICENSE-pfQuest.txt), weiss, hier eingefaerbt.
QH.ICONS = {
    avail  = { atlas = "QuestNormal",  file = "Interface\\GossipFrame\\AvailableQuestIcon" },
    turnin = { atlas = "QuestTurnin",  file = "Interface\\GossipFrame\\ActiveQuestIcon" },
    slay   = { file = "Interface\\AddOns\\WeintCodex\\media\\questhelper\\slay_mono" },
    loot   = { file = "Interface\\AddOns\\WeintCodex\\media\\questhelper\\loot_mono" },
    object = { file = "Interface\\AddOns\\WeintCodex\\media\\questhelper\\object_mono" },
    camp   = { file = "Interface\\AddOns\\WeintCodex\\media\\questhelper\\object_mono" },
    book   = { file = "Interface\\AddOns\\WeintCodex\\media\\ui\\icon_book" },
}

local function HasAtlas(name)
    local ct = _G.C_Texture
    if not (name and ct and ct.GetAtlasInfo) then return false end
    local ok, info = pcall(ct.GetAtlasInfo, name)
    return ok and type(info) == "table"
end

function QH.SetIcon(tex, which)
    local d = QH.ICONS[which]
    if d.atlas and tex.SetAtlas and HasAtlas(d.atlas) then
        tex:SetAtlas(d.atlas)
        return "atlas"
    end
    tex:SetTexture(d.file)
    tex:SetTexCoord(0, 1, 0, 1)
    return "file"
end

local function Has(list, v)
    for _, x in ipairs(list) do if x == v then return true end end
    return false
end

QH.GLYPH = 10         -- Zeichen in der Zielmarke
QH.DIM = 0.5          -- Ziele anderer Quests, wenn eine gewaehlt ist

local function Dress(p, e)
    local focus = QH.focus
    if p.entry == e and p._focus == focus then return end
    p.entry, p._focus = e, focus
    local book = e.kind == "book"
    local target = e.kind == "target" or book
    local size = target and QH.DOT or QH.SIZE
    if book then size = QH.DOT + 2 end
    p:SetSize(size, size)
    local which = book and "book" or (e.kind == "target" and (e.sub or "slay")) or e.kind
    QH.SetIcon(p.icon, which)
    if p.icon.SetDesaturated then p.icon:SetDesaturated(e.faint and true or false) end
    p.ring:SetShown(target)
    p.disc:SetShown(target)
    p.halo:SetShown(not target)
    local alpha = 1
    if target then
        p._glyph = QH.GLYPH
        local hue = book and C.gold or QH.Hue((focus and Has(e.quests, focus)) and focus or e.quests[1])
        p.ring:SetVertexColor(hue[1], hue[2], hue[3], 1)
        local t = C.textBright
        p.icon:SetVertexColor(t[1], t[2], t[3], 1)
        if not book and focus and not Has(e.quests, focus) then alpha = QH.DIM end
    else
        p._glyph = size
        p.halo:SetSize(size * 1.9, size * 1.9)
        p.halo:SetVertexColor(0, 0, 0, 0.55)
        local v = e.faint and 0.85 or 1
        p.icon:SetVertexColor(v, v, v, 1)
        if e.faint then alpha = 0.75 end
    end
    p.icon:SetSize(p._glyph, p._glyph)
    p:SetAlpha(alpha)
end

local holders = setmetatable({}, { __mode = "k" })
local function Holder(canvas)
    local h = holders[canvas]
    if not h then
        h = CreateFrame("Frame", nil, canvas)
        h:SetAllPoints(canvas)
        holders[canvas] = h
    end
    return h
end

local function HideAll(from)
    for i = from or 1, #pins do pins[i]:Hide() end
end

local shownMap, shownCount = nil, 0
function QH.Place()
    local qm = QM()
    local wm = _G.WorldMapFrame
    if not (QH.Active() and qm and type(wm) == "table" and wm.IsShown and wm:IsShown()) then
        HideAll()
        shownMap, shownCount = nil, 0
        return 0
    end
    local mapID = qm.CurrentMap and qm.CurrentMap()
    local canvas = qm.Canvas and qm.Canvas()
    if not (mapID and canvas) then HideAll() return 0 end
    -- Die Wahl kann sich ohne Ereignis aendern (Questpfeil, Questlog).
    if QH.Focus() ~= QH.builtFocus then QH.Forget() QH.PaintBar() end
    local list = QH.ForMap(mapID)
    local w, h = K.Plain(canvas:GetWidth()), K.Plain(canvas:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 1 or h <= 1 then return 0 end
    local s = 1
    local cs = K.Plain(canvas.GetEffectiveScale and canvas:GetEffectiveScale())
    local ms = K.Plain(wm.GetEffectiveScale and wm:GetEffectiveScale())
    if type(cs) == "number" and type(ms) == "number" and cs > 0 and ms > 0 then s = cs / ms end
    local ME = WeintCodex.UIMapEntrances
    local lvl = ME and ME.BaseLevel and ME.BaseLevel(canvas) or 0
    local holder = Holder(canvas)
    for i, e in ipairs(list) do
        local p = pins[i]
        if not p then
            p = NewPin(holder)
            pins[i] = p
        end
        if p:GetParent() ~= holder then p:SetParent(holder) end
        Dress(p, e)
        p:SetScale(1 / s)
        p:SetFrameLevel(lvl + (e.kind == "target" and 1 or 3))
        p:ClearAllPoints()
        p:SetPoint("CENTER", canvas, "TOPLEFT", w * e.x * s, -h * e.y * s)
        p:Show()
    end
    HideAll(#list + 1)
    shownMap, shownCount = mapID, #list
    return #list
end

--------------------------------------------------
-- Filterleiste auf der Karte
--------------------------------------------------

local bar
function QH.BuildBar()
    if bar then return bar end
    local wm = _G.WorldMapFrame
    if type(wm) ~= "table" then return nil end
    -- 6.30.2.0 (Beta-Test mit Bild: "die Leiste verdeckt meinen
    -- Charakterpfeil"): nicht mehr auf der Karte, sondern unter dem
    -- Fenster - sie verdeckt nichts von der Karte. Am unteren Bildrand
    -- haelt das Spiel sie im Bild (ClampedToScreen).
    bar = CreateFrame("Frame", "WeintCodexQuestFilter", wm)
    bar:SetPoint("TOPLEFT", wm, "BOTTOMLEFT", 0, -4)
    if bar.SetClampedToScreen then bar:SetClampedToScreen(true) end
    bar:SetHeight(28)
    bar:SetFrameStrata("HIGH")
    bar.kachel = K.Kachel(bar, { shadow = 3 })
    bar.mark = bar:CreateTexture(nil, "ARTWORK")
    bar.mark:SetSize(16, 16)
    bar.mark:SetPoint("LEFT", bar, "LEFT", 8, 0)
    QH.SetIcon(bar.mark, "avail")
    bar.title = K.NewText(bar, 12)
    bar.title:SetFont(WeintCodex.Fonts.sansSemi, 12, "")
    bar.title:SetPoint("LEFT", bar.mark, "RIGHT", 4, 0)
    bar.title:SetText("Quests")
    local tc = C.textBright
    bar.title:SetTextColor(tc[1], tc[2], tc[3], 1)
    bar.chips = {}
    local x = 8 + 16 + 4 + 50
    for _, f in ipairs(QH.FILTERS) do
        local b = CreateFrame("Button", nil, bar)
        b.key = f.key
        b.text = K.NewText(b, 11)
        b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
        b.text:SetText(f.text)
        local tw = K.Plain(b.text.GetStringWidth and b.text:GetStringWidth())
        local bw = (type(tw) == "number" and tw > 0 and tw or 60) + 20
        b:SetSize(bw, 18)
        b:SetPoint("LEFT", bar, "LEFT", x, 0)
        x = x + bw + 4
        -- 6.55.0.0: Pille (zwei runde Kappen, Mittelstueck), an = Akzent.
        b.fill = b:CreateTexture(nil, "BACKGROUND")
        b.fill:SetPoint("TOPLEFT", b, "TOPLEFT", 9, 0)
        b.fill:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -9, 0)
        b.capL = b:CreateTexture(nil, "BACKGROUND")
        b.capL:SetSize(18, 18)
        b.capL:SetPoint("LEFT", b, "LEFT", 0, 0)
        b.capL:SetTexture(MEDIA_UI .. "disc")
        b.capR = b:CreateTexture(nil, "BACKGROUND")
        b.capR:SetSize(18, 18)
        b.capR:SetPoint("RIGHT", b, "RIGHT", 0, 0)
        b.capR:SetTexture(MEDIA_UI .. "disc")
        function b:Paint(r, g, bl, a)
            self.fill:SetColorTexture(r, g, bl, a)
            self.capL:SetVertexColor(r, g, bl, a)
            self.capR:SetVertexColor(r, g, bl, a)
        end
        b:SetScript("OnEnter", function(self) self._hot = true QH.PaintBar() end)
        b:SetScript("OnLeave", function(self) self._hot = nil QH.PaintBar() end)
        b:SetScript("OnClick", function(self)
            K.Set(KEY, self.key, not Get(self.key))
        end)
        bar.chips[#bar.chips + 1] = b
    end
    bar.focus = K.NewText(bar, 11)
    bar.focus:SetPoint("LEFT", bar, "LEFT", x + 6, 0)
    bar.focus:SetJustifyH("LEFT")
    bar.base = x + 4
    bar:SetWidth(x + 4)
    QH.bar = bar
    QH.HookLayout()
    if bar.HookScript then
        bar:HookScript("OnShow", function() QH.layoutMode = nil QH.LayoutBars() end)
        bar:HookScript("OnHide", function() QH.layoutMode = nil QH.LayoutBars() end)
    end
    return bar
end

-- 1.0.4.4 (Bild eines Spielers: grosse Karte, Quest- und Farmleiste
-- uebereinander gequetscht): unter dem Fenster ist bei grosser Karte kein
-- Platz, und das Spiel schob beide an den Bildrand, aufeinander. Reicht
-- der Platz unter der Karte nicht fuer beide, liegen sie IN der Karte,
-- unten links, die Farmleiste unter der Questleiste. QH.inside sagt der
-- Gebietszeile (ui/zoneinfo.lua), dass sie hoeher stehen muss.
QH.BAR_H, QH.BAR_GAP = 28, 4
function QH.LayoutBars()
    local wm = _G.WorldMapFrame
    if type(wm) ~= "table" or not wm.GetBottom then return end
    local GA = WeintCodex.UIGatherAtlas
    local farm = GA and GA.bar
    local quest = bar
    local qOn = quest and quest:IsShown()
    local fOn = farm and farm:IsShown()
    local n = (qOn and 1 or 0) + (fOn and 1 or 0)
    local bottom = K.Plain(wm:GetBottom())
    local scale = K.Plain(wm.GetEffectiveScale and wm:GetEffectiveScale() or 1) or 1
    local need = n * (QH.BAR_H + QH.BAR_GAP) + 4
    local inside = type(bottom) == "number" and bottom * scale < need * scale and n > 0
    local parent = wm.ScrollContainer or wm
    local mode = (inside and "in" or "out") .. n
    if QH.layoutMode == mode then return end
    QH.layoutMode, QH.inside = mode, inside and n or nil
    if inside then
        local y = 8
        if fOn then farm:ClearAllPoints() farm:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 8, y) y = y + QH.BAR_H + QH.BAR_GAP end
        if qOn then quest:ClearAllPoints() quest:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 8, y) end
    else
        if qOn then quest:ClearAllPoints() quest:SetPoint("TOPLEFT", wm, "BOTTOMLEFT", 0, -QH.BAR_GAP) end
        if fOn then
            farm:ClearAllPoints()
            farm:SetPoint("TOPLEFT", qOn and quest or wm, "BOTTOMLEFT", 0, -QH.BAR_GAP)
        end
    end
    if farm then farm._below = nil end
    local ZI = WeintCodex.UIZoneInfo
    if ZI and ZI.Place then pcall(ZI.Place) end
end
local layoutHooked = false
function QH.HookLayout()
    local wm = _G.WorldMapFrame
    if layoutHooked or type(wm) ~= "table" then return end
    layoutHooked = true
    local function later()
        QH.layoutMode = nil
        if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0, QH.LayoutBars) else QH.LayoutBars() end
    end
    if wm.HookScript then
        pcall(wm.HookScript, wm, "OnShow", later)
        pcall(wm.HookScript, wm, "OnSizeChanged", later)
    end
    if _G.hooksecurefunc then
        for _, m in ipairs({ "Maximize", "Minimize" }) do
            if type(wm[m]) == "function" then pcall(_G.hooksecurefunc, wm, m, later) end
        end
    end
end

function QH.PaintBar()
    if not bar then return end
    local a, m, n = K.Highlight(), C.textMuted, C.textNormal
    local focus = QH.Focus()
    local q = focus and QH.Quest(focus)
    if Get("qhTargets") and not Get("qhAllTargets") then
        bar.focus:SetText(q and ("Ziele von: " .. q[1]) or "Klick auf ein „?“: Ziele dieser Quest")
    else
        bar.focus:SetText("")
    end
    local tw = K.Plain(bar.focus.GetStringWidth and bar.focus:GetStringWidth())
    bar:SetWidth(bar.base + ((type(tw) == "number" and tw > 0) and (tw + 14) or 0))
    local fc = q and C.textBright or m
    bar.focus:SetTextColor(fc[1], fc[2], fc[3], 1)
    for _, b in ipairs(bar.chips) do
        local on = Get(b.key) and true or false
        if b.key == "qhLow" then b:SetEnabled(Get("qhAvail") and true or false) end
        if b.key == "qhAllTargets" then b:SetEnabled(Get("qhTargets") and true or false) end
        local enabled = not (b.IsEnabled and not b:IsEnabled())
        -- 6.55.1.0 (Beta-Test mit Bild: "die Buttons muessen schoener"):
        -- halb durchsichtig ueberlappten Kappen und Mittelstueck - helle
        -- Ringe an den Enden. Jetzt deckend gemischt (Akzent auf dem Grund
        -- der Leiste), Kappen und Mitte sind eine Flaeche.
        local base = WeintCodex.GameColors.kachelFill
        if on then
            local k = b._hot and 0.55 or 0.40
            b:Paint(base[1] + (a[1] - base[1]) * k, base[2] + (a[2] - base[2]) * k,
                base[3] + (a[3] - base[3]) * k, 1)
        else
            local s1 = b._hot and (C.borderStrong or C.surface3) or C.surface3
            b:Paint(s1[1], s1[2], s1[3], 1)
        end
        local tc = on and C.textBright or n
        b.text:SetTextColor(tc[1], tc[2], tc[3], enabled and (on and 1 or 0.8) or 0.35)
    end
end

function QH.ShowBar()
    local want = QH.Active() and Get("qhBar")
    if want then QH.BuildBar() end
    if bar then
        bar:SetShown(want and true or false)
        QH.PaintBar()
    end
end

--------------------------------------------------
-- Taktgeber und Ereignisse
--------------------------------------------------

local driver
local function EnsureDriver()
    if driver then return driver end
    local wm = _G.WorldMapFrame
    if type(wm) ~= "table" then return nil end
    driver = CreateFrame("Frame", nil, wm)
    local acc = 0
    driver:SetScript("OnUpdate", K.Measured("Karte: Questhilfe", function(_, el)
        acc = acc + (el or 0)
        if acc < QH.TICK then return end
        acc = 0
        QH.Place()
    end))
    driver:SetScript("OnHide", function() HideAll() end)
    QH.driver = driver
    QH.ShowBar()
    return driver
end

--------------------------------------------------
-- Minikarte (6.30.7.0, Wunsch: "die Questhilfe auch auf der Minikarte")
--------------------------------------------------
-- Dieselbe Liste wie auf der Weltkarte, fuer die Karte, auf der du stehst
-- (K.BestMap). Jede Lage wird einmal in Weltkoordinaten umgerechnet
-- (K.ToWorld, im Eintrag gemerkt); im Takt nur der Abstand zum Spieler,
-- in Bildpunkte ueber den Halbmesser der Minikarte in Metern je Zoomstufe.
-- Dreht sich die Minikarte mit (rotateMinimap), dreht der Abstand mit.
-- Was ausserhalb liegt, ist nicht da. Seit 6.61.4.0 nehmen die Symbole
-- auch Klicks (Pfeil zum Geber) - der Ping geht daneben weiter.
QH.MM_RADIUS = {
    outside = { [0] = 233.33, 200, 166.67, 133.33, 100, 66.67 },
    inside  = { [0] = 150, 120, 90, 60, 40, 25 },
}
QH.MM_SCALE = 0.75
QH.MM_TICK = 0.1     -- 1.0.8.0: 10 mal je Sekunde reicht (vorher 20)

local mmPins = {}
QH.mmPins = mmPins
QH.mmLast = {}     -- Lage beim letzten Setzen (QH.PlaceMinimap)
local function MMHide(from)
    if not from then QH.mmKey = nil end
    for i = from or 1, #mmPins do mmPins[i]:Hide() end
end

function QH.MinimapActive() return QH.Active() and Get("qhMinimap") and true or false end

-- Halbmesser der Minikarte in Metern (Spieleinheiten), oder nil.
function QH.MinimapYards()
    local mm = _G.Minimap
    if type(mm) ~= "table" or not mm.GetZoom then return nil end
    local z = K.Plain(mm:GetZoom())
    if type(z) ~= "number" then return nil end
    local indoors = _G.IsIndoors and K.Plain(_G.IsIndoors())
    local t = indoors and QH.MM_RADIUS.inside or QH.MM_RADIUS.outside
    return t[z] or t[0]
end

-- Lage eines Eintrags auf der Minikarte in Bildpunkten vom Mittelpunkt,
-- oder nil (andere Welt, ausserhalb). `pc, pn, pw`: Spieler in der Welt.
-- 1.0.7.5 (Bild: "der Spielerpfeil muss ueber den Symbolen sein"): den Pfeil
-- zeichnet die Minikarte selbst, jedes Kind liegt darueber - also bleibt um
-- die Mitte jedes eigene Symbol weg (Questhilfe, Karte, Sammel-Atlas).
QH.MM_CLEAR = 12
function QH.UnderArrow(dx, dy)
    return dx ~= nil and dy ~= nil and dx * dx + dy * dy < QH.MM_CLEAR * QH.MM_CLEAR
end

function QH.MinimapOffset(e, mapID, pc, pn, pw, yards, half, facing, square)
    if e.wc == nil then
        local c, n, w = K.ToWorld(mapID, e.x, e.y)
        e.wc, e.wn, e.ww = c or false, n, w
    end
    if e.wc ~= pc then return nil end
    local east, north = pw - e.ww, e.wn - pn
    if facing then
        local cs, sn = math.cos(-facing), math.sin(-facing)
        east, north = east * cs - north * sn, east * sn + north * cs
    end
    local f = half / yards
    local dx, dy = east * f, north * f
    if square then
        if math.abs(dx) > half or math.abs(dy) > half then return nil end
    elseif dx * dx + dy * dy > half * half then
        return nil
    end
    return dx, dy
end

function QH.PlaceMinimap()
    local mm = _G.Minimap
    if not (QH.MinimapActive() and type(mm) == "table" and mm.IsShown and mm:IsShown()) then
        MMHide()
        return 0
    end
    local mapID = K.BestMap and K.BestMap()
    local yards = QH.MinimapYards()
    local pc, pn, pw = K.PlayerWorld()
    local w = K.Plain(mm:GetWidth())
    if not (mapID and yards and pc and type(w) == "number" and w > 1) then MMHide() return 0 end
    local facing
    if _G.GetCVar and K.Plain(_G.GetCVar("rotateMinimap")) == "1" and _G.GetPlayerFacing then
        facing = K.Plain(_G.GetPlayerFacing())
        if type(facing) ~= "number" then MMHide() return 0 end
    end
    local square = K.IsActive("minimap") and K.Get("minimap", "square") and true or false
    local half = w / 2
    local list = QH.ForMap(mapID)
    -- 1.0.8.0: steht alles still (Spieler auf 0,1 m, Blick, Zoom, Karte,
    -- Liste), bleibt jedes Symbol, wo es ist - nichts zu tun.
    local L = QH.mmLast
    if QH.mmKey and L.list == list and L.map == mapID and L.yards == yards and L.w == w
        and L.square == square and L.c == pc and L.facing == facing and L.focus == QH.focus
        and math.abs(L.n - pn) < 0.1 and math.abs(L.wx - pw) < 0.1 then
        return QH.mmShown or 0
    end
    L.list, L.map, L.yards, L.w, L.square, L.c, L.n, L.wx, L.facing = list, mapID, yards, w, square, pc, pn, pw, facing
    L.focus = QH.focus
    QH.mmKey = true
    local n = 0
    for _, e in ipairs(list) do
        -- 6.30.19.0 (Beta-Test: "graues Fragezeichen beim Questgeber auf der
        -- Minimap irritiert - grau heisst dort sonst Abgabe im Gebaeude"):
        -- auf der Minikarte nur abgabebereite Quests, kein graues "?".
        local dx, dy
        if not (e.kind == "turnin" and e.faint) then
            dx, dy = QH.MinimapOffset(e, mapID, pc, pn, pw, yards, half, facing, square)
        end
        -- 1.0.7.26 (Spieler: "vor dem Questgeber, Quest fertig - auf der
        -- Minikarte nur ein Ausrufezeichen"): die freie Mitte um den Pfeil
        -- (1.0.7.5) schluckte das "?" genau dann, wenn man davorsteht. Eine
        -- fertige Abgabe bleibt; der Pfeil liegt ohnehin darueber.
        if e.kind ~= "turnin" and QH.UnderArrow(dx, dy) then dx = nil end
        if dx then
            n = n + 1
            local p = mmPins[n]
            if not p then
                p = NewPin(mm)
                -- 6.61.4.0: anklickbar (Pfeil zum Geber, Quest waehlen).
                p:SetScale(QH.MM_SCALE)
                mmPins[n] = p
            end
            Dress(p, e)
            p:SetFrameLevel((K.Plain(mm:GetFrameLevel()) or 0) + (e.kind == "target" and 5 or 7))
            p:ClearAllPoints()
            p:SetPoint("CENTER", mm, "CENTER", dx / QH.MM_SCALE, dy / QH.MM_SCALE)
            p:Show()
        end
    end
    MMHide(n + 1)
    QH.mmShown = n
    return n
end

local mmAcc = 0
local mmTicker = CreateFrame("Frame")
mmTicker:Hide()
mmTicker:SetScript("OnUpdate", K.Measured("Minikarte: Questhilfe", function(_, el)
    mmAcc = mmAcc + (el or 0)
    if mmAcc < QH.MM_TICK then return end
    mmAcc = 0
    QH.PlaceMinimap()
end))
QH.mmTicker = mmTicker

-- force: auch ohne Aenderung im Log neu rechnen (Stufe, Questreihen des
-- Spiels, Einschalten). Sonst nur, wenn das Log anders ist.
local function Refresh(force)
    local _, changed = QH.ReadLog()
    if not (force or changed) then QH.stats.kept = (QH.stats.kept or 0) + 1 return false end
    QH.Forget()
    for _, p in ipairs(pins) do p.entry = nil end
    for _, p in ipairs(mmPins) do p.entry = nil end
    QH.mmKey = nil
    return true
end
QH.Refresh = function() return Refresh(true) end   -- von aussen: immer neu
QH.RefreshIfChanged = Refresh

local REFRESH = { "QUESTLINE_UPDATE", "QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED", "PLAYER_LEVEL_UP",
                  "SUPER_TRACKING_CHANGED", "GOSSIP_SHOW", "UPDATE_FACTION" }
local pending, repPending = false, false
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", WeintCodex.Measured("questhelper", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name == "Blizzard_WorldMap" and QH.Active() then EnsureDriver() end
        return
    end
    -- Kalender: nur neu rechnen, wenn sich die laufenden Feste aendern.
    if event == "CALENDAR_UPDATE_EVENT_LIST" then
        if QH.ReadCalendar().changed then QH.Forget() end
        return
    end
    if event == "GOSSIP_SHOW" then
        QH.LearnFromGossip()
        return
    end
    -- Ruf: kommt mit jedem Gegner - hoechstens einmal je zwei Sekunden
    -- nachsehen und nur neu rechnen, wenn eine Schwelle ueberschritten ist.
    if event == "UPDATE_FACTION" then
        if repPending then return end
        repPending = true
        local function look()
            repPending = false
            if not QH.Active() then return end
            local changed, crossed = QH.RepChanged()
            if crossed then QH.ForgetNotOffered() end
            if changed then Refresh(true) end
        end
        if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(2, look) else look() end
        return
    end
    if event == "PLAYER_LEVEL_UP" then QH.ForgetNotOffered() end
    if event == "QUEST_TURNED_IN" and type(name) == "number" then
        local q = QH.Quest(name)
        for _, n in ipairs(q and q[8] or NONE) do QH.ForgetNotOffered(n) end
        for _, n in ipairs(q and q[6] or NONE) do QH.ForgetNotOffered(n) end
    end
    if event == "PLAYER_LOGIN" then
        -- Der Kalender liefert erst nach einer Anfrage (CALENDAR_UPDATE_EVENT_LIST).
        local cal = _G.C_Calendar
        if QH.Active() and cal and cal.OpenCalendar then pcall(cal.OpenCalendar) end
        if QH.Active() then
            -- Verzeichnis Karte -> Quests jetzt, unter dem Ladebildschirm.
            QH.MapIndex()
            QH.RepChanged()
            Refresh(true) EnsureDriver() mmTicker:SetShown(QH.MinimapActive())
        end
        return
    end
    -- QUEST_LOG_UPDATE kommt in Schauern - einmal je Bild genuegt.
    if event == "PLAYER_LEVEL_UP" or event == "QUESTLINE_UPDATE" then QH.forceNext = true end
    if pending then return end
    pending = true
    local t = _G.C_Timer
    local function run() pending = false local f = QH.forceNext QH.forceNext = nil Refresh(f) end
    if t and t.After then t.After(0.2, run) else run() end
end))
ev:RegisterEvent("PLAYER_LOGIN")
QH.events = ev

local function Apply()
    Refresh(true)
    if QH.Active() then
        pcall(ev.RegisterEvent, ev, "ADDON_LOADED")
        for _, e in ipairs(REFRESH) do pcall(ev.RegisterEvent, ev, e) end
        pcall(ev.RegisterEvent, ev, "CALENDAR_UPDATE_EVENT_LIST")
        EnsureDriver()
        QH.Place()
        mmTicker:SetShown(QH.MinimapActive())
        if not QH.MinimapActive() then MMHide() end
    else
        mmTicker:Hide()
        MMHide()
        pcall(ev.UnregisterEvent, ev, "ADDON_LOADED")
        for _, e in ipairs(REFRESH) do pcall(ev.UnregisterEvent, ev, e) end
        HideAll()
        shownMap, shownCount = nil, 0
    end
    QH.ShowBar()
end
QH.Apply = Apply

--------------------------------------------------
-- Bericht und Seite
--------------------------------------------------

-- 1.0.5.25 (Bericht: "auf der grossen Karte keine Quests", Rotkammgebirge,
-- Stufe 24, nichts gemacht - offline mit denselben Daten 20 "!"): was das
-- Spiel hier wirklich antwortet. /wcui questhilfe, Karte offen oder zu.
function QH.Diagnose()
    local out = {}
    local function say(s) out[#out + 1] = s end
    local qm = QM()
    local shown = qm and qm.CurrentMap and qm.CurrentMap()
    local best = K.BestMap and K.BestMap()
    local me = QH.Me()
    say(string.format("Questhilfe %s · Neue %s · Graue %s · Feste %s", QH.Active() and "an" or "AUS",
        tostring(Get("qhAvail")), tostring(Get("qhLow")), tostring(Get("qhEvents"))))
    say(string.format("Karte offen: %s · Spieler auf Karte: %s · Stufe %s Volk %s Klasse %s Grau %s",
        tostring(shown), tostring(best), tostring(me.level), tostring(me.race), tostring(me.class), tostring(me.gray)))
    local ql = _G.C_QuestLog
    local f = ql and ql.IsQuestFlaggedCompleted or _G.IsQuestFlaggedCompleted
    local raw = "fehlt"
    if f then
        local ok, v = pcall(f, 92)
        raw = ok and (type(v) .. " " .. tostring(K.Plain(v))) or ("Fehler " .. tostring(v))
    end
    say("Erledigt-Abfrage (Quest 92): " .. raw .. " · Questlog gelesen: " .. tostring(QH.ReadLog()))
    local mapID = shown or best
    if type(mapID) ~= "number" then say("Keine Karte bekannt.") return out end
    local d = Data()
    local why, total = {}, 0
    local function count(k) why[k] = (why[k] or 0) + 1 end
    for id, rawq in pairs(d.q) do
        local q = QH.Parse(rawq)
        local here = false
        for _, npc in ipairs(q[6] or {}) do
            if QH.Places(d.n[npc], mapID, function() end) > 0 then here = true break end
        end
        if here then
            total = total + 1
            local offer = QH.Offer(id, q, me)
            if offer then count(offer)
            elseif log[id] then count("im Log")
            elseif (q[3] or 0) > (me.level or 0) then count("Stufe zu niedrig")
            elseif not QH.RaceOK(q[4], me) or not Bit(q[5], me.class or 0) then count("Volk/Klasse")
            elseif QH.Done(id) == true then count("erledigt")
            elseif QH.Done(id) == nil then count("erledigt unbekannt")
            elseif not QH.RepOK(q[24]) then count("Ruf reicht nicht")
            else count("Voraussetzung/Sperre") end
        end
    end
    local parts = {}
    for k, v in pairs(why) do parts[#parts + 1] = k .. " " .. v end
    table.sort(parts)
    say(string.format("Karte %d: %d Quests mit Geber hier – %s", mapID, total, table.concat(parts, ", ")))
    local list = QH.ForMap(mapID)
    local kinds = {}
    for _, e in ipairs(list) do kinds[e.kind] = (kinds[e.kind] or 0) + 1 end
    local gs = QH.gameStats
    say(string.format("Angebote des Spiels (C_QuestLine): %s · zuletzt %d", gs.api == false and "Abfrage fehlt"
        or (gs.api and "da" or "noch nicht gefragt"), gs.got or 0))
    say(string.format("Symbole: neu %d, Abgabe %d, Ziele %d · zuletzt gezeichnet Karte %s: %d",
        kinds.avail or 0, kinds.turnin or 0, kinds.target or 0, tostring(shownMap), shownCount))
    return out
end

function QH.StatusLines()
    local d = Data()
    local nq = 0
    for _ in pairs(d.q) do nq = nq + 1 end
    local st = QH.stats
    local out = { string.format("Questhilfe: %s · %d Quests im Bestand · zuletzt Karte %s: %d neu, %d Abgabe, %d Ziele",
        QH.Active() and "an" or "aus", nq, tostring(shownMap), st.avail, st.turnin, st.target) }
    local ql = _G.C_QuestLog
    out[#out + 1] = "Erledigt abfragen (IsQuestFlaggedCompleted): "
        .. ((ql and ql.IsQuestFlaggedCompleted or _G.IsQuestFlaggedCompleted) and "ja" or "fehlt – dann keine „!“")
        .. " · Minikarte: " .. (QH.MinimapActive() and "an" or "aus")
        .. " · Halbmesser " .. tostring(QH.MinimapYards())
    local E = QH.ReadCalendar()
    local act = {}
    for _, def in ipairs(WeintCodex.QuestEvents or {}) do if E.active[def.key] then act[#act + 1] = def.name end end
    out[#out + 1] = "Feste: " .. (E.known and ((#act > 0 and table.concat(act, ", ") or "keines läuft")
        .. " · Kalender heute: " .. (#E.titles > 0 and table.concat(E.titles, ", ") or "nichts")) or "Kalender gibt nichts heraus – Festquests aus")
    return out
end

local function Build(B)
    B:Section("Questhilfe", "Auf der Weltkarte: wo neue Quests warten, wo du abgibst und wo die Ziele deiner Quests sind. Unter dem Kartenfenster schaltest du, was du sehen willst.")
    B:Row({ type = "toggle", label = "Questhilfe auf der Karte", key = "qhOn",
            description = "Von Spielern gesammelt. Auf der Karte einer Zone und auf der Minikarte." },
          { type = "toggle", label = "Filterleiste auf der Karte", key = "qhBar",
            disabled = function() return not K.Get(KEY, "qhOn") end })
    B:Row({ type = "toggle", label = "Auch auf der Minikarte", key = "qhMinimap",
            description = "Dieselben Symbole und Filter, solange sie auf der Minikarte liegen.",
            disabled = function() return not K.Get(KEY, "qhOn") end },
          { type = "empty" })
    B:Row({ type = "toggle", label = "Neue Quests", key = "qhAvail",
            description = "Ein „!“ am Geber jeder Quest, die du jetzt annehmen kannst.",
            disabled = function() return not K.Get(KEY, "qhOn") end },
          { type = "toggle", label = "Auch graue Quests", key = "qhLow",
            description = "Quests, die für dich zu leicht sind – blass.",
            disabled = function() return not (K.Get(KEY, "qhOn") and K.Get(KEY, "qhAvail")) end })
    B:Row({ type = "toggle", label = "Abgabe", key = "qhTurnin",
            description = "Ein „?“, wo du eine Quest aus dem Questlog abgibst – gold, wenn sie fertig ist.",
            disabled = function() return not K.Get(KEY, "qhOn") end },
          { type = "toggle", label = "Ziele", key = "qhTargets",
            description = "Blaue Punkte, wo Gegner, Objekte und Beute der gewählten Quest sind. Wählen: Klick auf ihr „?“ oder im Questlog.",
            disabled = function() return not K.Get(KEY, "qhOn") end })
    B:Row({ type = "toggle", label = "Ziele aller Quests", key = "qhAllTargets",
            description = "Statt nur der gewählten Quest die Ziele jeder offenen Quest im Questlog – wird schnell voll.",
            disabled = function() return not (K.Get(KEY, "qhOn") and K.Get(KEY, "qhTargets")) end },
          { type = "toggle", label = "Quests im Tooltip", key = "qhTooltip",
            description = "Am Gegner oder NPC: für welche deiner Quests er Ziel ist, was du bei ihm abgibst und was er dir anbietet.",
            disabled = function() return not K.Get(KEY, "qhOn") end })
    B:Row({ type = "toggle", label = "Questlinks: schon erledigt?", key = "qhLinkDone",
            description = "Klick auf eine Quest im Chat (Gilde, Gruppe …): darunter steht, ob du sie abgeschlossen hast, sie im Questlog hast oder noch nicht." },
          -- 1.1.39.0: ui/questlead.lua.
          { type = "toggle", label = "Warnen, wenn eine Quest eine andere schließt", key = "questLead", feature = true,
            description = "Manche Quests führen nur zu einer anderen hin und verschwinden, wenn du die gleich annimmst. WeintCodex nennt sie dir vorher." })
    local n = QH.HiddenCount()
    if n > 0 then
        B:Row({ type = "button", label = n == 1 and "Eine ausgeblendete Quest" or (n .. " ausgeblendete Quests"), text = "Wieder zeigen",
                description = "Ausgeblendet mit Umschalt+Rechtsklick auf ein „!“ der Karte.",
                onClick = function() QH.ShowHidden() if WeintCodex.UIOptions then WeintCodex.UIOptions.Rebuild() end end }, { type = "empty" })
    end
end

--------------------------------------------------
-- 1.0.14.4 (Wunsch nach Update_02_12, wie Questie): Quests im Tooltip
-- eines Gegners oder NPCs - fuer welche deiner Quests er Ziel ist (selbst
-- oder weil er die Beute fallen laesst), welche du bei ihm abgibst und
-- welche er dir anbietet. Nur Quests im Log und, beim Anbieten, was
-- QH.Offer fuer annehmbar haelt. Objekte haben keinen Tooltip mit Nummer.
--------------------------------------------------

-- Ziel, das zum Gegner passt: die Zeile, die seinen Namen oder den der
-- Beute nennt; sonst keine.
local function ObjectiveFor(id, words)
    local ql = _G.C_QuestLog
    if not (ql and ql.GetQuestObjectives) then return nil end
    local ok, objs = pcall(ql.GetQuestObjectives, id)
    if not ok or type(objs) ~= "table" then return nil end
    for _, o in ipairs(objs) do
        local t = type(o) == "table" and K.Plain(o.text) or nil
        if type(t) == "string" then
            for _, w in ipairs(words) do
                if w ~= "" and t:find(w, 1, true) then return t, K.Plain(o.finished) == true end
            end
        end
    end
    return nil
end

function QH.TooltipLines(npc)
    local out = {}
    if type(npc) ~= "number" then return out end
    local d = Data()
    local nrec = d.n[npc]
    local npcName = type(nrec) == "string" and nrec:match("^([^\t]*)") or ""
    for id in pairs(log) do
        local q = QH.Quest(id)
        if q then
            local done = logDone[id] and true or false
            if Has(q[8] or NONE, npc) then
                out[#out + 1] = { (done and "Abgeben: " or "Abgabe: ") .. (q[1] or ""), done and "gold" or "textMuted" }
            elseif not done then
                local words, hit = { npcName }, Has(q[10] or NONE, npc)
                for _, item in ipairs(q[12] or NONE) do
                    local src = QH.Item(d.i[item])
                    if src and Has(src[1] or NONE, npc) then
                        hit = true
                        local nm = _G.GetItemInfo and K.Plain(_G.GetItemInfo(item))
                        if type(nm) == "string" then words[#words + 1] = nm end
                    end
                end
                if hit then
                    local obj, fin = ObjectiveFor(id, words)
                    if not fin then
                        out[#out + 1] = { q[1] or "", "accent", q[1] }
                        if obj then out[#out + 1] = { "  " .. obj, "textNormal", q[1] } end
                    end
                end
            end
        end
    end
    local me = QH.Me()
    for _, id in ipairs(QH.QuestsOfGiver(npc) or NONE) do
        local q = QH.Quest(id)
        local offer = q and QH.Offer(id, q, me)
        if offer then out[#out + 1] = { "Neue Quest: " .. (q[1] or ""), offer == "low" and "textMuted" or "gold" } end
    end
    return out
end

local function OnUnitTip(tt)
    if not (QH.Active() and Get("qhTooltip")) then return end
    if tt ~= _G.GameTooltip then return end
    if not tt.GetUnit then return end
    local _, unit = tt:GetUnit()
    unit = K.Plain(unit)
    if type(unit) ~= "string" then return end
    local npc = DialogNpc(unit)
    if not npc then return end
    local lines = QH.TooltipLines(npc)
    if #lines == 0 then return end
    -- 1.0.16.1 (Bericht: "Das ist jetzt doppelt im Tooltip"): das Spiel
    -- nennt Quest und Ziel bei Gegnern selbst. Steht der Titel schon da,
    -- fehlen unsere Zeilen zu dieser Quest.
    local have = QH.TipTexts(tt)
    for _, l in ipairs(lines) do
        local title = l[3]
        if not (title and have[title]) then
            local c = C[l[2]] or C.textMuted
            tt:AddLine(l[1], c[1], c[2], c[3])
        end
    end
end

-- Texte, die schon im Tooltip stehen (links), als Menge. Ein Speicher.
local tipSeen = {}
function QH.TipTexts(tt)
    wipe(tipSeen)
    local name = tt.GetName and tt:GetName()
    local n = K.Plain(tt.NumLines and tt:NumLines())
    if type(name) ~= "string" or type(n) ~= "number" then return tipSeen end
    for i = 1, n do
        local fs = _G[name .. "TextLeft" .. i]
        local t = fs and fs.GetText and K.Plain(fs:GetText())
        if type(t) == "string" and t ~= "" then
            tipSeen[t] = true
            -- auch ohne Farbcodes und Einrueckung
            tipSeen[(t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("^%s+", ""))] = true
        end
    end
    return tipSeen
end
QH.OnUnitTip = OnUnitTip

function QH.HookTooltip()
    if QH._tipHooked then return end
    QH._tipHooked = true
    local tdp, e = _G.TooltipDataProcessor, _G.Enum and _G.Enum.TooltipDataType
    if tdp and tdp.AddTooltipPostCall and e and e.Unit then
        pcall(tdp.AddTooltipPostCall, e.Unit, K.Measured("Questhilfe: Tooltip", OnUnitTip))
    elseif _G.GameTooltip and _G.GameTooltip.HookScript then
        _G.GameTooltip:HookScript("OnTooltipSetUnit", function(self) OnUnitTip(self) end)
    end
end
QH.HookTooltip()

--------------------------------------------------
-- 1.1.12.0 (Spielerin: "Wenn jemand eine Quest postet in der Gilde oder in
-- der Gruppe, mit einem Klick sehen, ob man diese Quest schon abgeschlossen
-- hat"): Klick auf einen Questlink oeffnet den Tooltip des Spiels; darunter
-- eine Zeile. Was gilt, sagt nur der Client (erledigt, im Questlog) -
-- antwortet er nicht, steht da nichts. Unabhaengig von der Karte.
--------------------------------------------------
QH.LINK_TEXT = {
    done   = { "Bereits abgeschlossen", "success" },
    ready  = { "Im Questlog – fertig zum Abgeben", "gold" },
    log    = { "Im Questlog", "gold" },
    open   = { "Noch nicht abgeschlossen", "textMuted" },
}
QH.linkStats = { links = 0, shown = 0, unknown = 0 }

-- "done", "ready", "log", "open" oder nil (weiss nicht).
function QH.LinkState(id)
    local done = QH.Done(id)
    if done == true then return "done" end
    local ql = _G.C_QuestLog
    if ql and ql.GetLogIndexForQuestID then
        local ok, idx = pcall(ql.GetLogIndexForQuestID, id)
        idx = ok and K.Plain(idx) or nil
        if type(idx) == "number" and idx > 0 then
            local okC, fin = false, nil
            if ql.IsComplete then okC, fin = pcall(ql.IsComplete, id) end
            return (okC and K.Plain(fin) == true) and "ready" or "log"
        end
    end
    if done == false then return "open" end
    return nil
end

function QH.QuestIdOfLink(link)
    if type(link) ~= "string" then return nil end
    return tonumber(link:match("^quest:(%d+)") or link:match("|Hquest:(%d+)"))
end

function QH.OnLinkTip(tt, link)
    if not (K.IsActive(KEY) and Get("qhLinkDone")) then return end
    if tt.IsForbidden and tt:IsForbidden() then return end
    local id = QH.QuestIdOfLink(link)
    if not id then return end
    local st = QH.linkStats
    st.links = st.links + 1
    local state = QH.LinkState(id)
    if not state then st.unknown = st.unknown + 1 return end
    local t = QH.LINK_TEXT[state]
    local c = C[t[2]] or C.textMuted
    tt:AddLine(t[1], c[1], c[2], c[3])
    -- 1.1.47.0: verlangt die Quest Ruf, den du nicht hast, steht er dabei.
    local rep = state == "open" and QH.RepLine(QH.Quest(id))
    if rep then tt:AddLine(rep, C.gold[1], C.gold[2], C.gold[3]) end
    st.shown = st.shown + 1
    if tt.Show then tt:Show() end
end

function QH.HookLinks()
    if QH._linkHooked or not _G.hooksecurefunc then return end
    QH._linkHooked = true
    for _, n in ipairs({ "ItemRefTooltip", "GameTooltip" }) do
        local tt = _G[n]
        if tt and type(tt.SetHyperlink) == "function" then
            pcall(_G.hooksecurefunc, tt, "SetHyperlink", K.Measured("Questhilfe: Questlink", QH.OnLinkTip))
        end
    end
end
QH.HookLinks()

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(QH.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
    mod.pages[#mod.pages + 1] = { key = "questhilfe", label = "Questhilfe", build = Build }
end

K.Listen(function(kind, key)
    if (kind == "active" or kind == "setting") and key == KEY then Apply() end
end)

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/questhelper.lua", function() return { fields = fields, forMap = forMap, NONE = NONE, pins = pins, holders = holders, mmPins = mmPins } end)
