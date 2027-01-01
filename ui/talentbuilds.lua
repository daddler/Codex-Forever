--------------------------------------------------
-- WeintCodex :: Komfort - Talentplaner
--------------------------------------------------
-- 1.0.7.0 (Wunsch nach dem Vergleich mit Naowh Forever "Builds":
-- "Talentbuilds - Stufe fuer Stufe planen, teilen und beim Leveln folgen").
-- Verhalten nachgebaut, eigener Code; die Baeume sind Daten aus dem Client
-- (data/talenttrees.lua, erzeugt). Naowhs eigene Builds sind NICHT dabei -
-- sie sind seine Arbeit, und WeintCodex schreibt keine Taktik vor.
--
-- Das Fenster steht seit 1.2.0.4 in ui/talentplanner.lua.
-- PLANEN: /wcui talente oeffnet das Fenster: drei Baeume, Linksklick setzt
-- den naechsten Punkt (Stufe 10, 11, ... in dieser Reihenfolge), Rechtsklick
-- nimmt den letzten Punkt dieses Talents zurueck, wenn der Rest gueltig
-- bleibt. Regeln wie im Spiel: Raenge, 5 Punkte je Reihe im Baum,
-- Vorbedingung voll, hoechstens 51 Punkte.
-- SPEICHERN: je Konto und Klasse (WeintCodex_SavedData.talentBuilds),
-- mehrere Builds mit Namen. TEILEN: ein Text "WCTB1:KLASSE:Talent,Talent,..."
-- zum Kopieren und Einfuegen (nichts geht ins Netz).
-- FOLGEN: je Charakter ein Build; hast du freie Punkte, nennt ein Hinweis
-- das naechste Talent laut Plan (verteilte Punkte vom Client), und das
-- Talentfenster des Spiels traegt die naechsten fuenf als Nummern.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UITalentBuilds = {}

local TB = WeintCodex.UITalentBuilds
local K = WeintCodex.UIKit
local C = WeintCodex.Colors

TB.MAX_POINTS, TB.ROW_POINTS, TB.FIRST_LEVEL = 51, 5, 10
TB.PREFIX = "WCTB1"
local SPELL, RANKS, ROW, TREE, COL, NEEDS = 1, 2, 3, 4, 5, 6
local function Say(t) print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. t) end

local function Class()
    if not _G.UnitClass then return nil end
    local _, c = _G.UnitClass("player")
    c = K.Plain(c)
    return type(c) == "string" and c or nil
end
TB.PlayerClass = Class
function TB.Tree(class) return (WeintCodex.TalentTrees or {})[class or Class() or ""] end

-- nil, wenn die Reihenfolge gueltig ist, sonst der Grund (Text).
function TB.Check(class, points)
    local tree = TB.Tree(class)
    if not tree then return "Für diese Klasse gibt es keinen Talentbaum." end
    if #points > TB.MAX_POINTS then return "Mehr als " .. TB.MAX_POINTS .. " Punkte." end
    local count, spent = {}, {}
    for _, node in ipairs(points) do
        local t = tree[node]
        if not t then return "Unbekanntes Talent " .. tostring(node) .. "." end
        local rank = (count[node] or 0) + 1
        if rank > t[RANKS] then return "Schon auf höchstem Rang." end
        local need = t[NEEDS]
        if need and (count[need] or 0) < (tree[need] and tree[need][RANKS] or 1) then
            return "Erst das Talent darüber voll ausbauen."
        end
        if (spent[t[TREE]] or 0) < TB.ROW_POINTS * (t[ROW] - 1) then
            return "Erst " .. TB.ROW_POINTS * (t[ROW] - 1) .. " Punkte in diesem Baum."
        end
        count[node], spent[t[TREE]] = rank, (spent[t[TREE]] or 0) + 1
    end
    return nil
end

function TB.Ranks(points)
    local count, spent = {}, {}
    local tree = TB.Tree(TB.class)
    for _, node in ipairs(points) do
        count[node] = (count[node] or 0) + 1
        local t = tree and tree[node]
        if t then spent[t[TREE]] = (spent[t[TREE]] or 0) + 1 end
    end
    return count, spent
end

function TB.Add(class, points, node)
    points[#points + 1] = node
    local why = TB.Check(class, points)
    if why then points[#points] = nil return false, why end
    return true
end

-- Den letzten Punkt dieses Talents nehmen - nur wenn der Rest gueltig bleibt.
function TB.Remove(class, points, node)
    for i = #points, 1, -1 do
        if points[i] == node then
            table.remove(points, i)
            local why = TB.Check(class, points)
            if why then table.insert(points, i, node) return false, "Andere Punkte hängen daran." end
            return true
        end
    end
    return false
end

function TB.Export(class, points)
    local ids = {}
    for i, n in ipairs(points) do ids[i] = tostring(n) end
    return TB.PREFIX .. ":" .. class .. ":" .. table.concat(ids, ",")
end
-- class, points oder nil, Grund.
function TB.Import(text)
    if type(text) ~= "string" then return nil, "Kein Text." end
    local class, list = text:match("^%s*" .. TB.PREFIX .. ":(%u+):([%d,]*)%s*$")
    if not class then return nil, "Das ist kein Talentbuild von WeintCodex." end
    if not TB.Tree(class) then return nil, "Unbekannte Klasse." end
    local points = {}
    for id in list:gmatch("%d+") do points[#points + 1] = tonumber(id) end
    local why = TB.Check(class, points)
    if why then return nil, "Ungültig: " .. why end
    return class, points
end

--------------------------------------------------
-- Gespeichert
--------------------------------------------------

function TB.Builds(class)
    local sd = _G.WeintCodex_SavedData
    if type(sd) ~= "table" then return nil end
    sd.talentBuilds = sd.talentBuilds or {}
    sd.talentBuilds[class] = sd.talentBuilds[class] or {}
    return sd.talentBuilds[class]
end
function TB.Save(class, name, points)
    local list = TB.Builds(class)
    if not list then return false end
    local copy = {}
    for i, n in ipairs(points) do copy[i] = n end
    for _, b in ipairs(list) do
        if b.name == name then b.points = copy return true end
    end
    list[#list + 1] = { name = name, points = copy }
    return true
end
-- Aktive Talentspezialisierung: 1 oder 2 (Forever hat zwei, Reiter im
-- Talentfenster). Ohne Antwort des Clients: die erste.
function TB.SpecGroup()
    local f = (_G.C_SpecializationInfo or {}).GetActiveSpecGroup or _G.GetActiveSpecGroup
    local ok, g = pcall(f or function() return 1 end)
    return ok and K.Plain(g) == 2 and 2 or 1
end
-- 1.2.0.5: je Spezialisierung ein eigener Plan - sonst waere nach dem
-- Wechsel die halbe Skillung "nicht im Plan".
local function Slot(key) return TB.SpecGroup() == 2 and key .. "2" or key end

function TB.Follow(name)
    local st = K.CharState and K.CharState()
    if st then st[Slot("followBuild")] = name end
end
function TB.Followed()
    local st = K.CharState and K.CharState()
    local name = st and st[Slot("followBuild")]
    if not name then return nil end
    for _, b in ipairs(TB.Builds(Class() or "") or {}) do
        if b.name == name then return b end
    end
    return nil
end

local function Ask(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    return ok and v or nil
end

-- Gelernte Raenge je Talent aus dem aktiven Baum: { [Talent] = Rang } oder
-- nil, wenn der Client nicht antwortet. 1.2.0.0: bis dahin fragte der
-- Hinweis GetTalentTabInfo - Forever hat heutige Talente (C_Traits), die
-- alte Funktion nennt dort nichts (gemessen 6.8.0.x fuer die Namen), und
-- der Hinweis konnte nie kommen. currentRank: auch vorgemerkte, noch nicht
-- angewendete Punkte - so springt die Markierung beim Klicken weiter.
local learned = {}
-- Die Nummer der aktiven Talente. Wie das Fenster des Spiels: erst die
-- aktive, sonst die der aktiven Spezialisierung.
function TB.Config()
    local cfg = K.Plain(Ask((_G.C_ClassTalents or {}).GetActiveConfigID))
    if type(cfg) ~= "number" then
        cfg = K.Plain(Ask((_G.C_SpecializationInfo or {}).GetCombatConfigIDForSpecGroup, TB.SpecGroup()))
    end
    return type(cfg) == "number" and cfg or nil
end
function TB.Learned()
    local tr = _G.C_Traits
    local tree, cfg = TB.Tree(), TB.Config()
    if not (tree and tr and cfg) then return nil end
    wipe(learned)
    local any = false
    for node in pairs(tree) do
        local info = Ask(tr.GetNodeInfo, cfg, node)
        local r = type(info) == "table" and K.Plain(info.currentRank)
        if type(r) ~= "number" then r = type(info) == "table" and K.Plain(info.activeRank) end
        if type(r) == "number" then learned[node], any = r, true end
    end
    return any and learned or nil
end

-- Verteilte Punkte vom Client (alle drei Baeume) oder nil.
function TB.SpentPoints(ranks)
    ranks = ranks or TB.Learned()
    if ranks then
        local sum = 0
        for _, r in pairs(ranks) do sum = sum + r end
        return sum
    end
    if type(_G.GetTalentTabInfo) ~= "function" then return nil end
    local sum, any = 0, false
    for t = 1, 3 do
        local ok, _, _, c, _, e = pcall(_G.GetTalentTabInfo, t)
        c, e = ok and K.Plain(c), ok and K.Plain(e)
        local n = type(c) == "number" and c or (type(e) == "number" and e or nil)
        if n then sum, any = sum + n, true end
    end
    return any and sum or nil
end

-- Freie Punkte: ein Punkt je Stufe ab 10 (hoechstens 51) minus verteilte.
function TB.Unspent(ranks)
    local spent = TB.SpentPoints(ranks)
    local lvl = K.Plain(Ask(_G.UnitLevel, "player"))
    if spent and type(lvl) == "number" and lvl > 0 then
        return math.max(0, math.min(TB.MAX_POINTS, lvl - TB.FIRST_LEVEL + 1) - spent)
    end
    local f = _G.GetUnspentTalentPoints or _G.UnitCharacterPoints
    if not f then return nil end
    local ok, n = pcall(f, f == _G.UnitCharacterPoints and "player" or nil)
    n = ok and K.Plain(n)
    return type(n) == "number" and n or nil
end

-- Die naechsten Punkte des gefolgten Builds: Liste { Talent, ... } in der
-- Reihenfolge des Plans, oder nil. Verglichen wird Rang gegen Rang - wer
-- anders geskillt hat als geplant, bekommt trotzdem das erste, was fehlt.
function TB.Upcoming(n, ranks)
    local b, tree = TB.Followed(), TB.Tree()
    if not (b and tree) then return nil end
    ranks = ranks or TB.Learned()
    local out = {}
    if not ranks then
        local spent = TB.SpentPoints()
        if not spent then return nil end
        for i = spent + 1, math.min(#b.points, spent + n) do out[#out + 1] = b.points[i] end
        return out
    end
    local want = {}
    for _, node in ipairs(b.points) do
        want[node] = (want[node] or 0) + 1
        if tree[node] and (ranks[node] or 0) < want[node] then
            out[#out + 1] = node
            if #out >= n then break end
        end
    end
    return out
end

-- Das erste Talent eines Plans, das noch fehlt.
function TB.NextOf(points, ranks)
    if not ranks then return nil end
    local want = {}
    for _, node in ipairs(points) do
        want[node] = (want[node] or 0) + 1
        if (ranks[node] or 0) < want[node] then return node end
    end
    return nil
end

--------------------------------------------------
-- Verskillt (1.2.0.4)
--------------------------------------------------
-- Spieler: "wie verhaelt sich das, wenn ich mich verskillt haben sollte?"
-- Verskillt ist ein Punkt, den der ganze Plan nicht vorsieht - nicht einer,
-- der nur frueher gesetzt wurde als geplant. Der naechste fehlende Punkt
-- des Plans bleibt trotzdem setzbar: alles davor ist ja gelernt.

-- nil ohne Antwort des Clients, sonst { n = falsche Punkte, by = { [Talent]
-- = Anzahl }, done = Punkte des Plans, die gelernt sind, lost = Punkte des
-- Plans, fuer die bis Stufe 60 keiner mehr uebrig ist }.
function TB.Drift(points, ranks)
    if not ranks then return nil end
    local want = {}
    for _, node in ipairs(points) do want[node] = (want[node] or 0) + 1 end
    local d = { n = 0, by = {}, done = 0 }
    for node, r in pairs(ranks) do
        local w = want[node] or 0
        d.done = d.done + math.min(r, w)
        if r > w then d.by[node], d.n = r - w, d.n + r - w end
    end
    d.lost = math.max(0, #points + d.n - TB.MAX_POINTS)
    -- Ein kurzer Plan ist erfuellt: was danach kommt, ist frei.
    if d.lost == 0 and d.done >= #points then d.n, d.by = 0, {} end
    return d
end

-- Gelernte Raenge als gueltige Reihenfolge (Reihe fuer Reihe), oder nil,
-- wenn sie nach unseren Regeln nicht aufgeht.
function TB.FromRanks(class, ranks)
    local tree = TB.Tree(class)
    if not (tree and ranks) then return nil end
    local ids, left, total = {}, {}, 0
    for node in pairs(tree) do
        local r = ranks[node] or 0
        if r > 0 then ids[#ids + 1], left[node], total = node, r, total + r end
    end
    table.sort(ids, function(a, b)
        local x, y = tree[a], tree[b]
        if x[ROW] ~= y[ROW] then return x[ROW] < y[ROW] end
        if x[TREE] ~= y[TREE] then return x[TREE] < y[TREE] end
        return x[COL] < y[COL]
    end)
    local out, moved = {}, true
    while moved and #out < total do
        moved = false
        for _, node in ipairs(ids) do
            while left[node] > 0 and TB.Add(class, out, node) do left[node], moved = left[node] - 1, true end
        end
    end
    return #out == total and out or nil
end

-- Den Plan auf den Stand im Spiel umstellen: erst was gelernt ist, dann der
-- Rest des Plans, solange Punkte da sind. Dazu, was dafuer wegfaellt.
function TB.Adapt(class, points, ranks)
    local out = TB.FromRanks(class, ranks)
    if not out then return nil end
    local have, gone = {}, {}
    for node, r in pairs(ranks) do have[node] = r end
    for _, node in ipairs(points) do
        if (have[node] or 0) > 0 then have[node] = have[node] - 1
        elseif not TB.Add(class, out, node) then gone[node] = (gone[node] or 0) + 1 end
    end
    return out, gone
end

-- Einmal sagen, wenn ein neuer Punkt nicht im gefolgten Plan steht. Der
-- Stand liegt je Charakter: beim Einloggen wird nichts wiederholt.
-- currentRank zaehlt auch vorgemerkte Punkte - die Meldung kommt also, bevor
-- die Talente angewendet sind.
function TB.CheckDrift(quiet)
    local b, st = TB.Followed(), K.CharState and K.CharState()
    if not (b and st) then return nil end
    local d = TB.Drift(b.points, TB.Learned())
    if not d then return nil end
    local plan, num = Slot("driftPlan"), Slot("driftN")
    local before = st[plan] == b.name and st[num] or nil
    st[plan], st[num] = b.name, d.n
    if quiet or d.n == 0 or (before and d.n <= before) then return d end
    local tree, cs, names = TB.Tree(), _G.C_Spell, {}
    for node in pairs(d.by) do
        local name = cs and cs.GetSpellName and K.Plain(cs.GetSpellName(tree[node][SPELL]))
        names[#names + 1] = type(name) == "string" and name or ("Talent " .. node)
    end
    table.sort(names)
    Say("Nicht in deinem Talentplan „" .. b.name .. "“: " .. table.concat(names, ", ") .. ". "
        .. (d.lost > 0 and "Damit geht er bis Stufe 60 nicht mehr ganz auf." or "Er geht trotzdem noch auf.")
        .. " Im Talentplaner kannst du ihn anpassen.")
    return d
end
function TB.Refollow()
    TB.CheckDrift(true)
    TB.Hint()
    TB.QueueMark()
end

-- Das naechste Talent laut gefolgtem Build: node, Name oder nil.
function TB.Next()
    local up, tree = TB.Upcoming(1), TB.Tree()
    local node = up and up[1]
    if not (node and tree and tree[node]) then return nil end
    local cs = _G.C_Spell
    local name = cs and cs.GetSpellName and K.Plain(cs.GetSpellName(tree[node][SPELL]))
    return node, type(name) == "string" and name or ("Talent " .. node)
end

--------------------------------------------------
-- Markierung im Talentfenster des Spiels (1.2.0.0)
--------------------------------------------------
-- Folgst du einem Build, tragen die naechsten Talente im Fenster des Spiels
-- ihre Nummer, das erste dazu einen Rand in der Akzentfarbe - er atmet,
-- solange ein Punkt frei ist. Nur gezeichnet: gelernt wird von dir.
TB.DEFAULTS = { talentMark = true }
TB.MARKS = 5
TB.markStats = { shown = 0, missing = 0 }
local marks = {}
TB.marks = marks
local wrongs = {}      -- rote Kreuze an Talenten, die nicht im Plan stehen
TB.wrongs = wrongs

function TB.TalentsFrame()
    local f = _G.PlayerSpellsFrame
    local t = type(f) == "table" and _G.rawget(f, "TalentsFrame")
    return type(t) == "table" and t or nil
end
-- Zeigt das Fenster gerade die eigenen, aktiven Talente - nicht die eines
-- betrachteten Spielers und nicht den Reiter der anderen Spezialisierung?
function TB.WindowReady()
    local t = TB.TalentsFrame()
    if not (t and K.Bool(t:IsVisible(), false)) then return nil end
    if Ask(t.IsInspecting, t) == true then return nil end
    local shown, cfg = K.Plain(Ask(t.GetConfigID, t)), TB.Config()
    if type(shown) == "number" and cfg and shown ~= cfg then return nil end
    return t
end
function TB.ButtonOf(t, node)
    local b = Ask(t.GetTalentButtonByNodeID, t, node)
    if type(b) ~= "table" and type(t.nodeIDToButton) == "table" then b = t.nodeIDToButton[node] end
    return type(b) == "table" and b or nil
end

local function NewMark(i)
    local m = CreateFrame("Frame", nil, UIParent)
    m:Hide()
    m.edge = false
    local A = WeintCodex.Colors.accent
    m.bg = m:CreateTexture(nil, "ARTWORK")
    m.bg:SetColorTexture(0, 0, 0, 0.85)
    m.num = K.NewText(m, 11, "OVERLAY")
    m.num:SetPoint("TOPLEFT", m, "TOPLEFT", -3, 3)
    m.bg:SetPoint("TOPLEFT", m.num, "TOPLEFT", -3, 1)
    m.bg:SetPoint("BOTTOMRIGHT", m.num, "BOTTOMRIGHT", 3, -1)
    if i == 1 then
        m.edge = K.Border(m, 2, A[1], A[2], A[3], 1, "OVERLAY")
        m.edge:SetSize(2)
        local ag = m:CreateAnimationGroup()
        local a = ag:CreateAnimation("Alpha")
        a:SetFromAlpha(1) a:SetToAlpha(0.35) a:SetDuration(0.8)
        ag:SetLooping("BOUNCE")
        m.pulse = ag
    end
    m.num:SetTextColor(A[1], A[2], A[3])
    return m
end

local function NewWrong()
    local m = CreateFrame("Frame", nil, UIParent)
    m:Hide()
    local D = WeintCodex.Colors.danger
    K.Border(m, 2, D[1], D[2], D[3], 1, "OVERLAY"):SetSize(2)
    m.num = K.NewText(m, 16, "OVERLAY")
    m.num:SetPoint("TOPRIGHT", m, "TOPRIGHT", 2, 4)
    m.num:SetTextColor(D[1], D[2], D[3])
    m.num:SetShadowOffset(1, -1)
    m.num:SetText("×")
    return m
end
local function Put(m, btn)
    m:SetParent(btn)
    m:ClearAllPoints()
    m:SetAllPoints(btn)
    m:SetFrameLevel(math.min((K.Plain(btn:GetFrameLevel()) or 1) + 10, 9000))
end

function TB.HideMarks()
    for _, m in ipairs(wrongs) do m:Hide() end
    for _, m in ipairs(marks) do
        if m.edge then m.pulse:Stop() end
        m:Hide()
    end
end

function TB.Mark()
    local t = TB.WindowReady()
    if not (t and K.IsActive("comfort") and K.Get("comfort", "talentMark")) then
        TB.HideMarks()
        return 0
    end
    local ranks = TB.Learned()
    local up = TB.Upcoming(TB.MARKS, ranks)
    if not up then TB.HideMarks() return 0 end
    local d, w = TB.Drift(TB.Followed().points, ranks), 0
    for node in pairs(d and d.by or {}) do
        local btn = TB.ButtonOf(t, node)
        if btn then
            w = w + 1
            wrongs[w] = wrongs[w] or NewWrong()
            Put(wrongs[w], btn)
            wrongs[w]:Show()
        end
    end
    for i = w + 1, #wrongs do wrongs[i]:Hide() end
    local free, used, n = TB.Unspent(ranks) or 0, {}, 0
    for i, node in ipairs(up) do
        -- Mehrere Raenge desselben Talents: eine Nummer, die erste.
        local btn = not used[node] and TB.ButtonOf(t, node)
        if btn then
            used[node], n = true, n + 1
            local m = marks[n] or NewMark(n)
            marks[n] = m
            Put(m, btn)
            m.num:SetText(tostring(i))
            m:SetAlpha(1)
            if m.edge then
                m.pulse:Stop()
                if free > 0 then m.pulse:Play() end
            end
            m:Show()
        elseif not used[node] then
            TB.markStats.missing = TB.markStats.missing + 1
        end
    end
    for i = n + 1, #marks do
        if marks[i].edge then marks[i].pulse:Stop() end
        marks[i]:Hide()
    end
    TB.markStats.shown = n
    return n
end

--------------------------------------------------
-- Vormerken (1.2.0.5)
--------------------------------------------------
-- Spieler: "Ich habe extra meine Talente verlernt und er skillt nichts neu."
-- Ein Klick setzt die fehlenden Punkte des Plans im Talentfenster des
-- Spiels als Vormerkung (C_Traits.PurchaseRank). Gelernt ist damit nichts:
-- bestaetigen (CommitConfig) tut nur der Spieler im Fenster des Spiels,
-- zuruecknehmen ebenso. WeintCodex ruft das Bestaetigen nie auf.
--
-- Die Schnittstelle des Spiels nennt keine Sperre fuer Addons; im Spiel ist
-- das UNGEMESSEN. Meldet das Spiel ADDON_ACTION_BLOCKED/FORBIDDEN waehrend
-- des Vormerkens, sagt WeintCodex es und bietet den Knopf nicht mehr an.
TB.TRIES, TB.WAIT = 15, 0.1
TB.stage = { runs = 0, asked = 0, got = 0 }

-- Wie viele Punkte dieses Plans liessen sich jetzt vormerken? 0 oder mehr;
-- nil, wenn der Client nicht antwortet.
function TB.Stageable(points, ranks)
    ranks = ranks or TB.Learned()
    if not ranks or TB.stage.blocked then return nil end
    local want, missing = {}, 0
    for _, node in ipairs(points) do
        want[node] = (want[node] or 0) + 1
        if (ranks[node] or 0) < want[node] then missing = missing + 1 end
    end
    return math.min(missing, TB.Unspent(ranks) or 0)
end
function TB.HasStaged()
    local cfg = TB.Config()
    return cfg and Ask((_G.C_Traits or {}).ConfigHasStagedChanges, cfg) == true or false
end
-- "mit „Änderungen anwenden“" - die Beschriftung des Spiels, wenn es sie nennt.
function TB.ApplyText()
    local t = K.Plain(_G.TALENT_FRAME_APPLY_BUTTON_TEXT)
    return type(t) == "string" and t ~= "" and ("mit „" .. t .. "“") or "dort"
end

local function Sum(ranks)
    local n = 0
    for _, r in pairs(ranks or {}) do n = n + r end
    return n
end
-- Ein Durchgang in der Reihenfolge des Plans, hoechstens left Punkte:
-- angenommene Punkte, dazu das Talent, an dem das Spiel abgelehnt hat.
local function Pass(cfg, points, left)
    local ranks = TB.Learned()
    if not ranks then return 0 end
    local have, want, n = {}, {}, 0
    for node, r in pairs(ranks) do have[node] = r end
    for _, node in ipairs(points) do
        if n >= left then return n end
        want[node] = (want[node] or 0) + 1
        if (have[node] or 0) < want[node] then
            local ok, yes = pcall(_G.C_Traits.PurchaseRank, cfg, node)
            if TB.stage.blocked or not ok or not K.Bool(K.Plain(yes), false) then return n, node end
            have[node], n = (have[node] or 0) + 1, n + 1
        end
    end
    return n
end

-- points vormerken. Gibt false, Grund zurueck, wenn es gar nicht anfaengt;
-- sonst kommt das Ergebnis ueber done(Text, geklappt).
function TB.Stage(points, done)
    local st = TB.stage
    if st.running then return false, "Das Vormerken läuft noch." end
    if st.blocked then return false, "Das Spiel lässt WeintCodex keine Talente vormerken. Folge den Nummern im Talentfenster." end
    if K.InCombat() then return false, "Im Kampf geht das nicht." end
    local cfg = TB.Config()
    if not (cfg and _G.C_Traits and _G.C_Traits.PurchaseRank) then return false, "Das Spiel nennt deine Talente gerade nicht." end
    if not TB.WindowReady() then return false, "Öffne das Talentfenster des Spiels mit deinen aktiven Talenten und klick dann noch einmal." end
    local free = TB.Stageable(points)
    if not free or free == 0 then return false, "Gerade gibt es nichts vorzumerken." end
    local before = Sum(TB.Learned())
    points = { unpack(points) }
    st.running, st.runs, st.asked, st.got, st.stop = true, st.runs + 1, free, 0, nil
    local tries, left = 0, free
    local function Finish(node)
        local after = TB.Learned()
        st.running, st.got, st.stop = false, after and Sum(after) - before or 0, node
        local text
        if st.blocked then
            text = "Das Spiel lässt WeintCodex keine Talente vormerken. Folge den Nummern im Talentfenster."
        elseif st.got <= 0 then
            text = "Das Spiel hat keinen Punkt angenommen. Folge den Nummern im Talentfenster."
        else
            text = (st.got == 1 and "1 Punkt" or st.got .. " Punkte") .. " vorgemerkt"
            if node then
                local name = Ask((_G.C_Spell or {}).GetSpellName, TB.Tree()[node][SPELL])
                text = text .. ", bei " .. (type(name) == "string" and "„" .. name .. "“" or "einem Talent") .. " hat das Spiel abgelehnt"
            end
            text = text .. ". Gelernt ist noch nichts: Sieh es dir an und bestätige im Talentfenster " .. TB.ApplyText() .. "."
        end
        TB.QueueMark(true)
        if done then done(text, st.got > 0 and not st.blocked) end
    end
    local function Step()
        tries = tries + 1
        local n, node = Pass(cfg, points, left)
        left = left - n
        -- Abgelehnt, aber vorher ging etwas: der Client zieht vielleicht erst
        -- nach (Reihe freigeschaltet) - gleich noch einmal.
        local again = node and n > 0 and not st.blocked and tries < TB.TRIES and not K.InCombat() and TB.Config() == cfg
        local T = _G.C_Timer
        if again and T and T.After then T.After(TB.WAIT, Step)
        elseif T and T.After then T.After(TB.WAIT, function() Finish(node) end)
        else Finish(node) end
    end
    Step()
    return true
end

-- Den gefolgten Plan vormerken (Knopf am Talentfenster).
function TB.StageFollowed()
    local b = TB.Followed()
    if not b then Say("Folge erst einem Plan im Talentplaner.") return false end
    local ok, why = TB.Stage(b.points, Say)
    if not ok then Say(why) end
    return ok
end
-- Fuer den Knopf: Zahl oder nil. Nur am Fenster mit den eigenen Talenten.
function TB.StageCount()
    local b = TB.WindowReady() and TB.Followed()
    local n = b and TB.Stageable(b.points)
    return n and n > 0 and n or nil
end
function TB.RefreshLink()
    local CL = WeintCodex.UICodexLinks
    if CL and CL.RefreshHost then CL.RefreshHost("PlayerSpellsFrame.TalentsFrame") end
end

local stageEv = CreateFrame("Frame")
TB.stageEvents = stageEv
for _, e in ipairs({ "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN" }) do pcall(stageEv.RegisterEvent, stageEv, e) end
stageEv:SetScript("OnEvent", K.Measured("Talente vormerken", function(_, event, addon, what)
    if not TB.stage.running or K.Plain(addon) ~= "WeintCodex" then return end
    what = K.Plain(what)
    TB.stage.blocked = event .. " " .. (type(what) == "string" and what or "?")
end))

-- Zeilen fuer /wcui pruefen.
function TB.CheckLines()
    local ranks, cfg, st = TB.Learned(), TB.Config(), TB.stage
    local out = {}
    if not ranks then
        out[1] = cfg and "Der Client nennt zu keinem Talent einen Rang." or "Der Client nennt keine aktiven Talente."
        return out, false
    end
    local n, all = 0, 0
    for _ in pairs(TB.Tree()) do all = all + 1 end
    for _ in pairs(ranks) do n = n + 1 end
    local b = TB.Followed()
    out[1] = ("%d von %d Talenten beantwortet, %d Punkte verteilt, %s frei, Spezialisierung %d, Plan: %s"):format(n, all, Sum(ranks),
        tostring(TB.Unspent(ranks) or "unbekannt"), TB.SpecGroup(), b and ("„" .. b.name .. "“ (" .. #b.points .. " Punkte)") or "keiner")
    out[2] = st.blocked and ("Vormerken gesperrt: " .. st.blocked)
        or st.runs == 0 and "Vormerken noch nicht versucht"
        or ("Vormerken: %d verlangt, %d angenommen%s"):format(st.asked, st.got, st.stop and (", abgelehnt bei Talent " .. st.stop) or "")
    return out, n == all and not st.blocked and (st.runs == 0 or st.got > 0)
end

local queued, withHint = false, false
local function Later()
    queued = false
    if withHint then withHint = false TB.Hint() TB.CheckDrift() end
    TB.Mark()
    TB.RefreshLink()
    if TB.PaintOpen then TB.PaintOpen() end
end
function TB.QueueMark(hint)
    if hint == true then withHint = true end
    if queued then return end
    queued = true
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0, Later) else Later() end
end

local hookedFrame
function TB.HookWindow()
    local t = TB.TalentsFrame()
    if not t or hookedFrame == t or not t.HookScript then return end
    hookedFrame = t
    t:HookScript("OnShow", function() TB.QueueMark() end)
    -- Reiter der anderen Spezialisierung: andere Talente im selben Fenster.
    if _G.hooksecurefunc and type(t.SetConfigID) == "function" then
        pcall(_G.hooksecurefunc, t, "SetConfigID", function() TB.QueueMark() end)
    end
    TB.QueueMark()
end

--------------------------------------------------
-- Folgen: Hinweis bei freien Punkten
--------------------------------------------------

local hint
function TB.Hint()
    if not hint then
        hint = CreateFrame("Button", "WeintCodexTalentHint", UIParent)
        hint:SetSize(300, 24)
        hint.text = K.NewText(hint, 13)
        hint.text:SetPoint("CENTER", hint, "CENTER", 0, 0)
        hint.text:SetShadowOffset(1, -1)
        hint:SetScript("OnClick", function() TB.Open() end)
        hint:Hide()
        hint.WCShowForUnlock = function(self, on) self._unlock = on and true or nil TB.Hint() end
        K.RegisterMover(hint, "talenthint", "Talent-Hinweis", K.Layout("talenthint"))
    end
    local free = TB.Unspent()
    local node, name = TB.Next()
    if hint._unlock then hint.text:SetText("Nächstes Talent: …") hint:Show() return end
    if free and free > 0 and node then
        hint.text:SetText("Nächstes Talent laut Plan: " .. name)
        hint:Show()
    else
        hint:Hide()
    end
end

function TB.Enable()
    if TB.enabled then return end
    TB.enabled = true
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "PLAYER_LEVEL_UP", "CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE", "PLAYER_ENTERING_WORLD",
        "TRAIT_CONFIG_UPDATED", "TRAIT_NODE_CHANGED", "TRAIT_TREE_CURRENCY_INFO_UPDATED", "ADDON_LOADED" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    ev:SetScript("OnEvent", K.Measured("Talentplaner", function(_, event, name)
        if event == "ADDON_LOADED" then
            if name == "Blizzard_PlayerSpells" then TB.HookWindow() end
            return
        end
        TB.HookWindow()
        -- Gesammelt: ein Klick im Talentfenster meldet viele Knoten zugleich.
        TB.QueueMark(true)
    end))
end

do
    local m = K.Module("comfort")
    if m then
        for k, v in pairs(TB.DEFAULTS) do if m.defaults[k] == nil then m.defaults[k] = v end end
        local enable = m.Enable
        m.Enable = function(...)
            if enable then enable(...) end
            local ok, err = pcall(TB.Enable)
            if not ok then K.Report("talentplaner", err) end
        end
    end
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/talentbuilds.lua", function() return { learned = learned, marks = marks, wrongs = wrongs } end)
