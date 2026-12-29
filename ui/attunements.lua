--------------------------------------------------
-- WeintCodex :: Komfort - Einstimmungen mit Tracker
--------------------------------------------------
-- 1.0.7.0 (Wunsch nach dem Vergleich mit Naowh Forever, Verhalten
-- nachgebaut, eigener Code). Je Zugang (data/attunements.lua) die Kette
-- bis zur Quest, die ihn gibt - rueckwaerts aus der Questdatenbank ("alle
-- vorher", sonst die erste passende "eine vorher"). Stand je Schritt vom
-- Client: erledigt (IsQuestFlaggedCompleted), im Questlog, offen.
--
-- TRACKER: ein kleiner Kasten mit je Zugang dem naechsten Schritt (nur
-- Zugaenge, deren Kette fuer deine Stufe beginnt und die nicht fertig
-- sind). Klick auf eine Zeile: Questpfeil zum Geber des Schritts.
-- Schalter `attuneTracker` (Abklingzeitmanager, Erweitert); verschieben
-- im Gestaltungsmodus; /wcui einstimmung listet alles im Chat.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIAttunements = {}

local AT = WeintCodex.UIAttunements
local K = WeintCodex.UIKit

AT.MAX_STEPS = 25
AT.LEVEL_AHEAD = 3   -- Kette zeigen, wenn ihr erster Schritt bis so viele Stufen ueber dir liegt

local function QH() return WeintCodex.UIQuestHelper end
local function Data() return WeintCodex.QuestDBData end
local function Faction()
    local f = _G.UnitFactionGroup and K.Plain(_G.UnitFactionGroup("player"))
    return f == "Horde" and "H" or (f == "Alliance" and "A" or nil)
end

function AT.FinalQuest(a, side)
    if type(a.quest) == "table" then return a.quest[side or Faction() or "A"] end
    return a.quest
end

-- Quest-Datensatz (geparst) oder nil.
local function Rec(id)
    local q = QH()
    local raw = Data() and Data().q[id]
    if not (q and raw) then return nil end
    return q.Parse(raw)
end

-- Kette in Reihenfolge (erste Quest zuerst) bis zur Schlussquest.
function AT.Chain(final)
    local out, seen = {}, {}
    local function walk(id, depth)
        if seen[id] or depth > AT.MAX_STEPS then return end
        seen[id] = true
        local r = Rec(id)
        if r then
            for _, pre in ipairs(r[13] or {}) do walk(pre, depth + 1) end
            local one = r[14] or {}
            if #one > 0 and #(r[13] or {}) == 0 then walk(one[1], depth + 1) end
        end
        out[#out + 1] = { id = id, name = r and r[1] or ("Quest " .. id), level = r and r[3] or 0,
            giver = r and r[6] and r[6][1] or nil }
    end
    walk(final, 0)
    return out
end

-- Kette eines Zugangs: die eigene Reihenfolge (`chain`), wo die Quest-
-- datenbank die Vorgaenger nicht kennt, sonst rueckwaerts von der letzten.
function AT.ChainOf(a, side)
    if type(a.chain) == "table" then
        local out = {}
        for _, id in ipairs(a.chain) do
            local r = Rec(id)
            out[#out + 1] = { id = id, name = r and r[1] or ("Quest " .. id), level = r and r[3] or 0,
                giver = r and r[6] and r[6][1] or nil }
        end
        return out
    end
    local final = AT.FinalQuest(a, side)
    return final and AT.Chain(final) or {}
end

local function InLog(id)
    local ql = _G.C_QuestLog
    if not (ql and ql.GetLogIndexForQuestID) then return false end
    local ok, i = pcall(ql.GetLogIndexForQuestID, id)
    i = ok and K.Plain(i)
    return type(i) == "number" and i > 0
end

-- Stand: { done = n, total = n, next = Schritt|nil, state = "done"|"log"|"open"|"unknown" }
function AT.State(chain, done)
    done = done or function(id) local q = QH() return q and q.Done(id) end
    local st = { done = 0, total = #chain }
    for _, s in ipairs(chain) do
        local d = done(s.id)
        if d == true then st.done = st.done + 1
        elseif not st.next then
            st.next = s
            st.state = d == nil and "unknown" or (InLog(s.id) and "log" or "open")
        end
    end
    if not st.next then st.state = "done" end
    return st
end

-- Erster Ort des Gebers: map, x, y (0..1) oder nil.
function AT.GiverPlace(npc)
    local d = Data()
    local rec = npc and d and d.n[npc]
    if type(rec) ~= "string" then return nil end
    local map, x, y = rec:match("\t(%d+):([%d%.]+),([%d%.]+)")
    if not map then return nil end
    return tonumber(map), tonumber(x), tonumber(y), rec:match("^([^\t]*)")
end

-- 1.0.14.6 (Spieler: „Ich kann immer den Questgeber anvisieren, aber nicht
-- den naechsten Punkt“): steht der Schritt im Questlog, folgt der Pfeil der
-- Quest selbst - zu ihren Zielen und zur Abgabe -, nicht mehr dem Geber.
function AT.LogQuest(step)
    if not step then return nil end
    if step.id and InLog(step.id) then return step.id end
    for _, id in ipairs(step.ids or {}) do if InLog(id) then return id end end
    return nil
end
function AT.GuideText(step)
    return AT.LogQuest(step) and "Pfeil zur Quest" or "Pfeil zum Geber"
end
function AT.CanGuide(step)
    return step and (AT.LogQuest(step) or AT.GiverPlace(step.giver)) and true or false
end

function AT.Guide(step)
    local QA = WeintCodex.UIQuestArrow
    local q = AT.LogQuest(step)
    if q and QA and QA.Pick then QA.Pick(q) return true end
    local map, x, y, who = AT.GiverPlace(step and step.giver)
    if not (map and QA and QA.SetCustom) then return false end
    QA.SetCustom({ map = map, x = x, y = y, title = (who or "Questgeber") .. ": " .. step.name })
    return true
end

-- Was der Tracker zeigt: { {att, state}, ... }
function AT.Active(level)
    level = level or (_G.UnitLevel and K.Plain(_G.UnitLevel("player"))) or 0
    local out = {}
    for _, a in ipairs(WeintCodex.AttunementData.list) do
        local final = AT.FinalQuest(a)
        if final then
            local chain = AT.ChainOf(a)
            local st = AT.State(chain)
            local first = chain[1]
            if st.state ~= "done" and first and (first.level or 0) <= level + AT.LEVEL_AHEAD then
                out[#out + 1] = { att = a, st = st, chain = chain }
            end
        end
    end
    return out
end

--------------------------------------------------
-- Feine Schritte (1.1.11.0, Wunsch nach dem Addon Attune: "wie man die
-- Voraussetzungen erfuellt"). Verhalten nachgebaut, eigener Code, keine
-- Daten aus Attune (ohne Lizenz). Jede Quest der Kette wird aus der
-- Questdatenbank zerlegt: ab Stufe, Annehmen (Geber), Toeten (Ziel-NPCs),
-- Benutzen (Ziel-Objekte), Besorgen (Gegenstaende, mit dem ersten Fundort),
-- Abgeben. Stand je Schritt vom Client - true erledigt, false offen, nil
-- unbekannt; was der Client nicht sagt, wird nicht geraten.
--------------------------------------------------

AT.MAX_TARGETS = 3     -- je Quest hoechstens so viele Toeten-/Besorgen-Zeilen
-- "target": Ziel-NPC einer Quest - toeten ODER ansprechen, das sagt die
-- Questdatenbank nicht, darum nur "Ziel". "kill" nur bei eigenen Schritten.
AT.STEP_KIND = { level = "Stufe", pickup = "Annehmen", kill = "Töten", target = "Ziel", use = "Benutzen", item = "Besorgen",
                 turnin = "Abgeben", rep = "Ruf", access = "Zugang" }

local function Lvl()
    local l = _G.UnitLevel and K.Plain(_G.UnitLevel("player"))
    return type(l) == "number" and l > 0 and l or nil
end
AT.PlayerLevel = Lvl

-- Name aus n[]/o[] der Questdatenbank, sonst nil.
function AT.NpcName(id, obj)
    local d = Data()
    local rec = id and d and (obj and d.o or d.n)[id]
    if type(rec) ~= "string" then return nil end
    local name = rec:match("^([^\t]*)")
    return name ~= "" and name or nil
end
-- Erste Lage: map, x, y (0..1) eines NPCs/Objekts.
function AT.Place(id, obj)
    local d = Data()
    local rec = id and d and (obj and d.o or d.n)[id]
    if type(rec) ~= "string" then return nil end
    local map, x, y = rec:match("\t(%d+):([%d%.]+),([%d%.]+)")
    if not map then return nil end
    return tonumber(map), tonumber(x), tonumber(y)
end
function AT.ZoneName(map)
    local cm = _G.C_Map
    if not (map and cm and cm.GetMapInfo) then return nil end
    local ok, info = pcall(cm.GetMapInfo, map)
    local n = ok and type(info) == "table" and K.Plain(info.name) or nil
    return type(n) == "string" and n ~= "" and n or nil
end
-- Name eines Gegenstands vom Client (nie geraten), sonst nil.
function AT.ItemName(id)
    local ci = _G.C_Item
    local f = (ci and ci.GetItemNameByID) or (_G.GetItemInfo)
    if type(f) ~= "function" then return nil end
    local ok, n = pcall(f, id)
    n = ok and K.Plain(n) or nil
    if type(n) == "string" and n ~= "" then return n end
    -- Noch nicht im Zwischenspeicher des Clients: anfordern, beim naechsten
    -- Zeichnen steht der Name da. Bis dahin "Gegenstand <Nummer>".
    if ci and ci.RequestLoadItemDataByID then pcall(ci.RequestLoadItemDataByID, id) end
    return nil
end
-- Wer laesst ihn fallen? Erster NPC (oder Objekt) aus i[] der Questdatenbank.
function AT.ItemSource(id)
    local d = Data()
    local rec = d and d.i and d.i[id]
    if type(rec) ~= "string" then return nil end
    local npcs, objs = rec:match("^([^\t]*)\t?(.*)$")
    local n = tonumber((npcs or ""):match("^(%d+)"))
    if n then return n, false end
    local o = tonumber((objs or ""):match("^(%d+)"))
    if o then return o, true end
    return nil
end
-- Name fuer die Anzeige: Client, sonst der gelistete deutsche Name, sonst Nummer.
function AT.ItemLabel(id)
    local d = WeintCodex.AttunementData
    return AT.ItemName(id) or (d and d.itemNames and d.itemNames[id]) or ("Gegenstand " .. id)
end
function AT.Owned(id, need)
    local ci = _G.C_Item
    local f = (ci and ci.GetItemCount) or _G.GetItemCount
    if type(f) ~= "function" then return nil end
    local ok, n = pcall(f, id, true)
    n = ok and K.Plain(n) or nil
    if type(n) ~= "number" then return nil end
    return n >= (need or 1)
end
-- Quest im Log und fertig (alle Ziele): true/false/nil.
function AT.QuestComplete(id)
    if not InLog(id) then return false end
    local ql = _G.C_QuestLog
    local f = ql and ql.IsComplete
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, id)
    v = ok and K.Plain(v) or nil
    if type(v) ~= "boolean" then return nil end
    return v
end
function AT.RepStanding(fid)
    local cr = _G.C_Reputation
    if not (cr and cr.GetFactionDataByID) then return nil end
    local ok, d = pcall(cr.GetFactionDataByID, fid)
    local r = ok and type(d) == "table" and K.Plain(d.reaction) or nil
    return type(r) == "number" and r or nil
end
function AT.FactionName(fid)
    local cr = _G.C_Reputation
    if cr and cr.GetFactionDataByID then
        local ok, d = pcall(cr.GetFactionDataByID, fid)
        local n = ok and type(d) == "table" and K.Plain(d.name) or nil
        if type(n) == "string" and n ~= "" then return n end
    end
    local rn = WeintCodex.RaidRepData and WeintCodex.RaidRepData.factionNames
    if rn and rn[fid] then return rn[fid] end
    local rd = WeintCodex.RepRewardsData
    local e = rd and rd.factions and rd.factions[fid]
    return e and e.name or ("Fraktion " .. fid)
end
AT.STANDING = { "Hasserfüllt", "Feindselig", "Unfreundlich", "Neutral", "Freundlich", "Wohlwollend", "Respektvoll", "Ehrfürchtig" }

-- true, wenn yes; sonst nil, wenn unknown; sonst false. (Ein "a and nil or
-- false" ergibt in Lua immer false - darum als Funktion.)
local function Tri(yes, unknown)
    if yes then return true end
    if unknown then return nil end
    return false
end
AT.Tri = Tri

local function Where(id, obj, fallback)
    local map = AT.Place(id, obj)
    return AT.ZoneName(map) or fallback
end

-- Alles erledigt, was nach dieser Quest kommt? (Abgegeben = alle Teile fertig.)
local function QState(id)
    local d = QH() and QH().Done(id)
    return d
end

-- Schritte eines Zugangs: { quests = { { id, name, level, steps = {...} } }, flat = {...} }.
-- Ein Schritt: { kind, text, where, done, quest, npc, obj, item, guide }.
function AT.Steps(a, side, level)
    side = side or Faction()
    level = level or Lvl()
    local out = { groups = {}, flat = {} }
    local function Add(group, st)
        group.steps[#group.steps + 1] = st
        out.flat[#out.flat + 1] = st
    end
    local final = AT.FinalQuest(a, side)
    local chain = AT.ChainOf(a, side)
    local top = 0
    -- 1.1.45.0: was vor der ersten Quest zu sammeln ist. Verbraucht (der
    -- Gegenstand daraus, die Quest danach oder der Zugang ist da) = erledigt.
    if a.before then
        local bf = a.before
        local q = QState(bf.gone)
        local later = q == true or InLog(bf.gone) or AT.Owned(bf.made) == true or AT.Owned(a.key) == true
        local g = { name = bf.name, steps = {} }
        out.groups[#out.groups + 1] = g
        for _, st in ipairs(bf) do
            local have = AT.Owned(st.item)
            Add(g, { kind = "item", text = AT.ItemLabel(st.item), boss = st.where, item = st.item,
                done = Tri(later or have == true, have == nil or q == nil) })
        end
    end
    -- Tragen mehrere Quests der Kette denselben Namen, bekommen sie Nummern.
    local same, nth = {}, {}
    for _, c in ipairs(chain) do same[c.name] = (same[c.name] or 0) + 1 end
    for _, c in ipairs(chain) do
        local r = Rec(c.id)
        local title = c.name
        if same[c.name] > 1 then
            nth[c.name] = (nth[c.name] or 0) + 1
            title = title .. " (" .. nth[c.name] .. ")"
        end
        local g = { quest = c.id, name = title, level = r and r[3] or 0, steps = {} }
        out.groups[#out.groups + 1] = g
        local qd = QState(c.id)
        local inlog = (qd ~= true) and InLog(c.id) or false
        local comp = (qd ~= true) and AT.QuestComplete(c.id) or false
        local minL = r and r[3] or 0
        if minL > top then
            top = minL
            local ld
            if qd == true or (level and level >= minL) then ld = true elseif level then ld = false end
            Add(g, { kind = "level", text = "Stufe " .. minL .. " erreichen", done = ld, level = minL })
        end
        local giver, gobj = r and r[6] and r[6][1], nil
        if not giver then gobj = r and r[7] and r[7][1] end
        local gname = giver and AT.NpcName(giver) or (gobj and AT.NpcName(gobj, true))
        local starter = a.starts and a.starts[c.id]
        if starter then
            Add(g, { kind = "use", text = AT.ItemLabel(starter), done = Tri(qd == true or inlog, qd == nil), quest = c.id, item = starter })
        else Add(g, { kind = "pickup", text = c.name, who = gname, where = Where(giver or gobj, gobj ~= nil),
            done = Tri(qd == true or inlog, qd == nil),
            quest = c.id, npc = giver, obj = gobj }) end
        local function RepStep()
            local cur = AT.RepStanding(a.rep.faction)
            local rd
            if qd == true or (cur and cur >= a.rep.standing) then rd = true elseif cur then rd = false end
            Add(g, { kind = "rep", text = (AT.STANDING[a.rep.standing] or ("Stufe " .. a.rep.standing)) .. " bei " .. AT.FactionName(a.rep.faction),
                done = rd })
        end
        -- Ruf, der die Zutaten erst kaeuflich macht, steht vor ihnen.
        if a.rep and a.rep.quest == c.id then RepStep() end
        local part = Tri(qd == true or comp == true, qd == nil)
        for i, npc in ipairs(r and r[10] or {}) do
            if i > AT.MAX_TARGETS then break end
            Add(g, { kind = "target", text = AT.NpcName(npc) or ("NPC " .. npc), where = Where(npc, false),
                done = part, quest = c.id, npc = npc })
        end
        for i, obj in ipairs(r and r[11] or {}) do
            if i > AT.MAX_TARGETS then break end
            Add(g, { kind = "use", text = AT.NpcName(obj, true) or ("Objekt " .. obj), where = Where(obj, true),
                done = part, quest = c.id, obj = obj })
        end
        for i, item in ipairs(r and r[12] or {}) do
            if i > AT.MAX_TARGETS then break end
            local src, sobj = AT.ItemSource(item)
            if a.from and a.from[item] then src, sobj = a.from[item], false end
            local cnt = a.count and a.count[item]
            local have = AT.Owned(item, cnt)
            Add(g, { kind = "item", text = (cnt and (cnt .. "× ") or "") .. AT.ItemLabel(item),
                who = src and AT.NpcName(src, sobj) or nil, where = src and Where(src, sobj) or nil,
                done = (part == true or have == true) and true or part, quest = c.id, item = item,
                npc = (src and not sobj) and src or nil, obj = sobj and src or nil })
        end
        if a.rep and not a.rep.quest and c.id == final then RepStep() end
        local tnpc, tobj = r and r[8] and r[8][1], nil
        if not tnpc then tobj = r and r[9] and r[9][1] end
        Add(g, { kind = "turnin", text = c.name, who = (tnpc and AT.NpcName(tnpc)) or (tobj and AT.NpcName(tobj, true)),
            where = Where(tnpc or tobj, tobj ~= nil), done = qd, quest = c.id, npc = tnpc, obj = tobj })
    end
    if a.steps then
        local g = { name = a.name, steps = {} }
        out.groups[#out.groups + 1] = g
        for _, st in ipairs(a.steps) do
            if st.kind == "kill" then
                Add(g, { kind = "kill", text = AT.NpcName(st.npc) or ("NPC " .. st.npc), where = st.where,
                    done = AT.Owned(a.key) == true and true or false, npc = st.npc })
            elseif st.kind == "item" then
                Add(g, { kind = "item", text = AT.ItemName(st.item) or ("Gegenstand " .. st.item), where = st.where,
                    done = AT.Owned(st.item), item = st.item })
            end
        end
    end
    -- Schluss: der Zugang selbst.
    local fin
    if a.key then
        local have = AT.Owned(a.key)
        local fq = final and QState(final)
        fin = { kind = "access", text = AT.ItemName(a.key) or (WeintCodex.AttunementData.itemNames or {})[a.key] or a.name, item = a.key,
            done = Tri(have == true or fq == true, have == nil and fq == nil) }
    else
        fin = { kind = "access", text = "Eingestimmt: " .. a.name, done = final and QState(final) }
    end
    out.final = fin
    out.flat[#out.flat + 1] = fin
    -- Stand: erledigt/gesamt, naechster offener Schritt, "unknown" wenn
    -- der Client zu einem frueheren Schritt nichts sagt.
    local done, nxt, unknown = 0, nil, false
    for _, st in ipairs(out.flat) do
        if st.done == true then done = done + 1
        else
            if st.done == nil then unknown = true end
            if not nxt then nxt = st end
        end
    end
    if fin.done == true then done, nxt = #out.flat, nil end
    out.done, out.total, out.next = done, #out.flat, nxt
    -- Angefangen heisst: ein Schritt ausser "Stufe erreicht" ist erledigt.
    local real = 0
    for _, st in ipairs(out.flat) do if st.done == true and st.kind ~= "level" then real = real + 1 end end
    out.state = (fin.done == true and "done") or (unknown and real == 0 and "unknown") or (real > 0 and "progress") or "open"
    return out
end

-- Pfeil zu einem Schritt: Quest im Log -> der Quest folgen; sonst die Lage
-- des NPCs/Objekts. true, wenn gesetzt.
function AT.GuideStep(st)
    local QA = WeintCodex.UIQuestArrow
    if not (st and QA) then return false end
    if st.quest and st.kind ~= "pickup" and InLog(st.quest) and QA.Pick then QA.Pick(st.quest) return true end
    local id, obj = st.npc, false
    if not id and st.obj then id, obj = st.obj, true end
    local map, x, y = AT.Place(id, obj)
    if not (map and QA.SetCustom) then return false end
    QA.SetCustom({ map = map, x = x, y = y, title = (AT.STEP_KIND[st.kind] or "") .. ": " .. (st.who or st.text) })
    return true
end
function AT.CanGuideStep(st)
    if not st then return false end
    if st.quest and st.kind ~= "pickup" and InLog(st.quest) then return true end
    if st.npc then return AT.Place(st.npc) ~= nil end
    if st.obj then return AT.Place(st.obj, true) ~= nil end
    return false
end

--------------------------------------------------
-- Ablauf im Detailbereich (wie ein Flussdiagramm): je Quest ein Kasten,
-- darin die Schritte als Zeilen mit Haken; Kaesten durch eine Linie
-- verbunden, Stufen als Knoten dazwischen. Ein Rahmen, Kaesten und Zeilen
-- aus Pools - beim naechsten Zeichnen wiederverwendet.
--------------------------------------------------

AT.FLOW = { BOX_PAD = 8, HEAD = 20, LINE = 17, GAP = 14, RAIL = 10 }
local flow, flowFinal
local flowBoxes, boxLines = {}, {}
AT.flowBoxes = flowBoxes
local function C(n) return WeintCodex.Colors[n] or WeintCodex.Colors.textNormal end

local function FlowLine(box, i)
    local lines = boxLines[box]
    local l = lines[i]
    if l then return l end
    l = CreateFrame("Button", nil, box)
    l:SetHeight(AT.FLOW.LINE)
    l.mark = l:CreateTexture(nil, "ARTWORK")
    l.mark:SetTexture(K.MEDIA .. "disc")
    l.mark:SetSize(7, 7)
    l.mark:SetPoint("LEFT", l, "LEFT", 0, 0)
    l.text = K.NewText(l, 11)
    l.text:SetPoint("LEFT", l, "LEFT", 12, 0)
    l.text:SetPoint("RIGHT", l, "RIGHT", 0, 0)
    l.text:SetJustifyH("LEFT")
    l.text:SetWordWrap(false)
    l:SetScript("OnEnter", function(self)
        local tt = _G.GameTooltip
        if not (tt and self.step) then return end
        tt:SetOwner(self, "ANCHOR_LEFT")
        local st = self.step
        tt:AddLine((AT.STEP_KIND[st.kind] or "") .. ": " .. st.text, 1, 1, 1)
        if st.who then tt:AddLine(st.who) end
        if st.where then tt:AddLine(st.where) end
        tt:AddLine((st.done == true and "erledigt") or (st.done == nil and "Stand unbekannt") or "offen")
        if AT.CanGuideStep(st) then tt:AddLine("Klick: Questpfeil hierhin", 0.6, 0.8, 1) end
        tt:Show()
    end)
    l:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    l:SetScript("OnClick", function(self) if self.step then AT.GuideStep(self.step) end end)
    lines[i] = l
    return l
end

local function FlowBox(i)
    local b = flowBoxes[i]
    if b then return b end
    b = CreateFrame("Frame", nil, flow)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints(b)
    b.edge = b:CreateTexture(nil, "BORDER")
    b.edge:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    b.edge:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    b.edge:SetWidth(3)
    b.title = K.NewText(b, 12)
    b.title:SetPoint("TOPLEFT", b, "TOPLEFT", AT.FLOW.BOX_PAD + 2, -5)
    b.title:SetPoint("RIGHT", b, "RIGHT", -AT.FLOW.BOX_PAD, 0)
    b.title:SetJustifyH("LEFT")
    b.title:SetWordWrap(false)
    b.link = flow:CreateTexture(nil, "ARTWORK")
    b.link:SetWidth(2)
    b.node = K.NewText(flow, 10)
    boxLines[b] = {}
    flowBoxes[i] = b
    return b
end

-- Zeile: "Annehmen: Name – Wer, Wo"
function AT.StepLine(st)
    if st.boss then return st.boss .. ": " .. st.text end
    local kind = AT.STEP_KIND[st.kind] or ""
    local extra = st.who and (" – " .. st.who) or ""
    if st.where and st.kind ~= "level" then extra = extra .. (extra ~= "" and ", " or " – ") .. st.where end
    if st.kind == "pickup" or st.kind == "turnin" then
        return kind .. (st.who and (" bei " .. st.who) or "") .. (st.where and (", " .. st.where) or "")
    end
    return kind .. ": " .. st.text .. extra
end

-- Vor der ersten Quest steht noch etwas zu sammeln (`before`): dann ist nicht
-- die Quest das Naechste, sondern der erste fehlende Gegenstand. Sonst nil.
function AT.Lead(a, st)
    if not (a.before and st and st.done == 0 and st.state == "open") then return nil end
    local n = AT.Steps(a).next
    if n and n.boss then return AT.StepLine(n) end
    return nil
end

function AT.FlowWidget(parent, width, model)
    if not flow then
        flow = CreateFrame("Frame", nil, parent)
        AT.flow = flow
    end
    flow:SetParent(parent)
    flow:SetWidth(width)
    local F = AT.FLOW
    local y, used = 0, 0
    local nextStep = model.next
    for gi, g in ipairs(model.groups) do
        used = gi
        local b = FlowBox(gi)
        local n = 0
        local allDone, anyNil, cur = true, false, false
        for _, st in ipairs(g.steps) do
            if st.kind ~= "level" then
                n = n + 1
                local l = FlowLine(b, n)
                l.step = st
                l:ClearAllPoints()
                l:SetPoint("TOPLEFT", b, "TOPLEFT", F.BOX_PAD + 2, -(F.HEAD + 2 + (n - 1) * F.LINE))
                l:SetPoint("RIGHT", b, "RIGHT", -F.BOX_PAD, 0)
                local col = (st.done == true and C("success")) or (st == nextStep and C("accent")) or (st.done == nil and C("textFaint")) or C("textMuted")
                l.mark:SetVertexColor(col[1], col[2], col[3], 1)
                l.text:SetText(AT.StepLine(st))
                local tc = (st.done == true and C("textMuted")) or (st == nextStep and C("textBright")) or C("textNormal")
                l.text:SetTextColor(tc[1], tc[2], tc[3])
                l:Show()
                if st.done ~= true then allDone = false end
                if st.done == nil then anyNil = true end
                if st == nextStep then cur = true end
            elseif st == nextStep then
                cur = true
            end
        end
        for k = n + 1, #boxLines[b] do boxLines[b][k]:Hide() end
        -- Stufe als Knoten ueber dem Kasten
        local lvlStep
        for _, st in ipairs(g.steps) do if st.kind == "level" then lvlStep = st end end
        b.node:ClearAllPoints()
        if lvlStep then
            b.node:SetPoint("TOPLEFT", flow, "TOPLEFT", F.RAIL + 6, y)
            b.node:SetText("ab Stufe " .. lvlStep.level .. (lvlStep.done == true and "" or (lvlStep.done == false and " – noch nicht" or "")))
            local nc = lvlStep.done == false and C("warning") or C("textFaint")
            b.node:SetTextColor(nc[1], nc[2], nc[3])
            b.node:Show()
            y = y - 14
        else
            b.node:Hide()
        end
        local h = F.HEAD + 4 + n * F.LINE + 4
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", flow, "TOPLEFT", 0, y)
        b:SetSize(width, h)
        local bg = cur and C("surface3") or C("surface2")
        b.bg:SetColorTexture(bg[1], bg[2], bg[3], 1)
        local ec = (allDone and C("success")) or (cur and C("accent")) or (anyNil and C("textFaint")) or C("textMuted")
        b.edge:SetColorTexture(ec[1], ec[2], ec[3], 1)
        b.title:SetText((g.level and g.level > 0) and (g.name .. "  ·  Stufe " .. g.level) or g.name)
        local tc = allDone and C("textMuted") or C("textBright")
        b.title:SetTextColor(tc[1], tc[2], tc[3])
        b:Show()
        -- Linie zum naechsten Kasten
        b.link:ClearAllPoints()
        b.link:SetPoint("TOPLEFT", flow, "TOPLEFT", F.RAIL, y - h)
        b.link:SetHeight(F.GAP)
        local lc = allDone and C("success") or C("borderStrong")
        b.link:SetColorTexture(lc[1], lc[2], lc[3], 1)
        b.link:Show()
        y = y - h - F.GAP
    end
    for k = used + 1, #flowBoxes do
        flowBoxes[k]:Hide()
        flowBoxes[k].link:Hide()
        flowBoxes[k].node:Hide()
    end
    -- Schluss: der Zugang
    if not flowFinal then
        flowFinal = CreateFrame("Frame", nil, flow)
        flowFinal.bg = flowFinal:CreateTexture(nil, "BACKGROUND")
        flowFinal.bg:SetAllPoints(flowFinal)
        flowFinal.text = K.NewText(flowFinal, 12)
        flowFinal.text:SetPoint("LEFT", flowFinal, "LEFT", 10, 0)
        flowFinal.text:SetPoint("RIGHT", flowFinal, "RIGHT", -10, 0)
        flowFinal.text:SetJustifyH("LEFT")
        flowFinal.text:SetWordWrap(false)
    end
    local fin = model.final
    local fc = (fin.done == true and C("success")) or (fin.done == nil and C("textFaint")) or C("accent")
    flowFinal:ClearAllPoints()
    flowFinal:SetPoint("TOPLEFT", flow, "TOPLEFT", 0, y)
    flowFinal:SetSize(width, 26)
    flowFinal.bg:SetColorTexture(fc[1], fc[2], fc[3], fin.done == true and 0.25 or 0.12)
    flowFinal.text:SetText((fin.done == true and "Geschafft: " or "Ziel: ") .. fin.text)
    local tb = C("textBright")
    flowFinal.text:SetTextColor(tb[1], tb[2], tb[3])
    flowFinal:Show()
    AT.flowFinal = flowFinal
    y = y - 26
    flow:SetHeight(-y)
    return flow
end

--------------------------------------------------
-- Stand je Charakter (1.1.11.0, Wunsch: "mit Uebersicht pro Charakter").
-- Nur lokal, nichts wird gesendet: WeintCodex_SavedData.attune.chars[Name-
-- Realm] = { name, realm, class, faction, level, at, att = { [id] =
-- { d = erledigt, t = gesamt, s = Zustand } } }. Gelesen beim Anmelden, nach
-- Abgabe einer Quest, Stufenaufstieg und beim Oeffnen der Endgame-Seite.
-- Ein anderer Charakter zeigt den Stand vom letzten Mal, mit Datum.
--------------------------------------------------

function AT.Store(create)
    local sv = _G.WeintCodex_SavedData
    if type(sv) ~= "table" then return nil end   -- nie in eine Ersatztabelle
    local a = sv.attune
    if type(a) ~= "table" then
        if not create then return nil end
        a = {}
        sv.attune = a
    end
    if type(a.chars) ~= "table" then a.chars = {} end
    return a
end

function AT.Snapshot()
    local key = K.CharKey and K.CharKey()
    if not key then return nil end
    local st = AT.Store(true)
    if not st then return nil end
    local name, realm = key:match("^(.-)%-(.+)$")
    local class
    if _G.UnitClass then
        local ok, _, c = pcall(_G.UnitClass, "player")
        class = ok and K.Plain(c) or nil
    end
    local f = Faction()
    local c = st.chars[key] or {}
    c.name, c.realm = name or key, realm
    c.class = type(class) == "string" and class or c.class
    c.faction = f or c.faction
    c.level = Lvl() or c.level
    c.at = (_G.time and K.Plain(_G.time())) or c.at
    c.att = c.att or {}
    for _, a in ipairs(WeintCodex.AttunementData.list) do
        local m = AT.Steps(a, f)
        c.att[a.id] = { d = m.done, t = m.total, s = m.state }
    end
    st.chars[key] = c
    return c, key
end

-- { { key, name, realm, class, faction, level, at, att, me } } - eigener
-- Charakter zuerst, dann nach Realm und Name.
function AT.Characters()
    local st = AT.Store(false)
    local me = K.CharKey and K.CharKey()
    local out = {}
    for key, c in pairs(st and st.chars or {}) do
        if type(c) == "table" then
            out[#out + 1] = { key = key, name = c.name or key, realm = c.realm, class = c.class, faction = c.faction,
                level = c.level, at = c.at, att = c.att or {}, me = key == me }
        end
    end
    table.sort(out, function(a, b)
        if a.me ~= b.me then return a.me end
        if tostring(a.realm) ~= tostring(b.realm) then return tostring(a.realm) < tostring(b.realm) end
        return tostring(a.name) < tostring(b.name)
    end)
    return out
end

function AT.Forget(key)
    local st = AT.Store(false)
    if st and st.chars[key] then st.chars[key] = nil return true end
    return false
end

--------------------------------------------------
-- Tracker
--------------------------------------------------

local box
local lines = {}
AT.W, AT.LINE = 260, 18

local function On()
    local OC = WeintCodex.UIOwnCooldowns
    return OC and OC.Get and OC.Get("attuneTracker") and true or false
end

local function Line(i)
    local b = CreateFrame("Button", nil, box)
    b:SetSize(AT.W - 12, AT.LINE)
    b:SetPoint("TOPLEFT", box, "TOPLEFT", 6, -22 - (i - 1) * AT.LINE)
    b.text = K.NewText(b, 11)
    b.text:SetPoint("LEFT", b, "LEFT", 0, 0)
    b.text:SetPoint("RIGHT", b, "RIGHT", 0, 0)
    b.text:SetJustifyH("LEFT")
    b.text:SetWordWrap(false)
    b:SetScript("OnClick", function(self) if self.step then AT.Guide(self.step) end end)
    lines[i] = b
    return b
end

function AT.Update()
    if not box then return end
    local show = On() or box._unlock
    local list = show and AT.Active() or {}
    if not box._unlock and #list == 0 then box:Hide() return end
    AT.watchBags = false
    for i, e in ipairs(list) do
        local b = lines[i] or Line(i)
        local s = e.st.next
        b.step = s
        local lead = AT.Lead(e.att, e.st)
        if lead then AT.watchBags = true end
        local mark = e.st.state == "log" and " (im Log)" or ""
        b.text:SetText(lead and (e.att.name .. ": " .. lead)
            or (e.att.name .. " " .. (e.st.done + 1) .. "/" .. e.st.total .. ": " .. (s and s.name or "") .. mark))
        b:Show()
    end
    for i = #list + 1, #lines do lines[i]:Hide() end
    box:SetHeight(28 + math.max(1, #list) * AT.LINE)
    box:Show()
end

function AT.Print()
    local say = function(t) print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. t) end
    for _, a in ipairs(WeintCodex.AttunementData.list) do
        local m = AT.Steps(a)
        local n = m.next
        say(a.name .. ": " .. (m.state == "done" and "fertig" or (m.done .. "/" .. m.total .. " – als Nächstes "
            .. (n and AT.StepLine(n) or "?"))))
    end
end

function AT.Enable()
    if box then return end
    box = CreateFrame("Frame", "WeintCodexAttunements", UIParent)
    box:SetSize(AT.W, 46)
    local bg = box:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(box)
    local c = WeintCodex.Colors.bgPanel
    bg:SetColorTexture(c[1], c[2], c[3], 0.8)
    K.Border(box, 1, 0, 0, 0, 1, "BORDER")
    local title = K.NewText(box, 11)
    title:SetPoint("TOPLEFT", box, "TOPLEFT", 6, -5)
    title:SetText("Einstimmungen")
    box:Hide()
    box.WCShowForUnlock = function(self, on) self._unlock = on and true or nil AT.Update() end
    K.RegisterMover(box, "attunements", "Einstimmungen", K.Layout("attunements"))
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "QUEST_TURNED_IN", "QUEST_ACCEPTED", "QUEST_REMOVED", "PLAYER_LEVEL_UP", "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    ev:SetScript("OnEvent", K.Measured("Einstimmungen", function(_, event)
        -- Taschen nur, solange eine Zeile auf Gegenstaende wartet.
        if event == "BAG_UPDATE_DELAYED" and not AT.watchBags then return end
        if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(1, AT.Update) else AT.Update() end
    end))
end

do
    local m = K.Module("reminders")
    if m then
        local enable = m.Enable
        m.Enable = function(...)
            if enable then enable(...) end
            local ok, err = pcall(AT.Enable)
            if not ok then K.Report("einstimmungen", err) end
        end
    end
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/attunements.lua", function() return { lines = lines } end)
