--------------------------------------------------
-- WeintCodex :: Endgame (Seite im Codex, 1.0.10.0)
--------------------------------------------------
-- Wunsch: "eine Rubrik Level 60 oder Endgame auf der linken Seite". Vorher
-- geprueft: keines der verglichenen Addons hat einen Leitfaden fuer Stufe
-- 60 - darum zuerst KEIN Text "mach erst X, dann Y". Seit 1.0.13.0 auf
-- Wunsch doch ein "Fahrplan" (EG.Path): die in Classic uebliche Reihenfolge,
-- als solche benannt. Die Seite fuehrt zusammen, was belegt ist, und der
-- Stand kommt vom Client:
--   Einstimmungen  - Ketten aus data/attunements.lua und der Questdaten-
--                    bank (ui/attunements.lua: AT.Chain, AT.State), Stand
--                    je Schritt vom Client, Questpfeil zum Geber.
--   Tier 0         - Dungeon-Set 1 deiner Klasse (Gegenstaende aus
--                    data/loot.lua, Set je Klasse wie in Classic), was du
--                    hast (Client: Taschen, Bank, angelegt), wo der Rest
--                    faellt. Dungeon-Set 2 (Tier 0.5): laut gesammelten
--                    Daten noch nicht in Forever (data/loot_ofa.lua).
--   Dungeons       - ab Stufe 55 (data/dungeons.lua), mit dem Stand ihrer
--                    Quests (DungeonPages.QuestState).
--   Ruf            - Fraktionen mit Belohnungen beim Ruestmeister
--                    (modules/reppage.lua), Rufstufe vom Client.
-- Unbekannt bleibt unbekannt: antwortet der Client nicht, steht "?".
--------------------------------------------------

WeintCodex.Endgame = {}
local EG = WeintCodex.Endgame
local C = WeintCodex.Colors

EG.MIN_DUNGEON = 55       -- Dungeons, deren Bereich bis mindestens hierhin reicht
EG.cat = "path"
EG.sel = nil              -- Schluessel der gewaehlten Zeile

-- Dungeon-Set 1 (Tier 0) und 2 (Tier 0.5) je Klasse - Setnummern wie in
-- Classic (Art `classic`), die Gegenstaende stehen in data/loot.lua.
EG.T0 = { WARRIOR = 189, PALADIN = 188, HUNTER = 186, ROGUE = 184, PRIEST = 182,
          SHAMAN = 187, MAGE = 181, WARLOCK = 183, DRUID = 185 }
EG.T05 = { WARRIOR = 511, PALADIN = 516, HUNTER = 515, ROGUE = 512, PRIEST = 514,
           SHAMAN = 519, MAGE = 517, WARLOCK = 518, DRUID = 513 }

-- 1.1.29.0 (Wunsch: "strukturiere auch den Bereich Endgame uebersichtlicher"):
-- vier Gruppen statt neun gleicher Eintraege. `group` beginnt eine neue
-- Gruppe in der Spalte; gezeichnet wird in modules/endgameview.lua.
EG.CATS = {
    -- 1.0.15.0: "Als Naechstes" steckt im Fahrplan (Block "Jetzt").
    { key = "path", label = "Fahrplan" },
    { key = "week", label = "Wochenquests", group = "Regelmäßig" },
    -- 1.1.27.0: Reals - welcher Boss heute noch einen wirft (modules/reals.lua).
    { key = "reals", label = "Reals (täglich)" },
    { key = "att",  label = "Einstimmungen", group = "Zugänge" },
    -- 1.1.11.0 (Wunsch nach Attune: "mit Uebersicht pro Charakter").
    { key = "chars", label = "Je Charakter" },
    { key = "dung", label = "Dungeons ab Stufe 55", group = "Ausrüstung" },
    { key = "tier", label = "Tier 0" },
    { key = "t05",  label = "Tier 0.5 (Questreihe)" },
    { key = "rep",  label = "Ruf" },
}

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end
local function Col(name) return C[name] or C.textNormal end
local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if not ok then return nil end
    return Plain(v)
end

function EG.Level()
    local l = Ask(_G.UnitLevel, "player")
    return type(l) == "number" and l > 0 and l or nil
end
function EG.Class()
    if not _G.UnitClass then return nil end
    local ok, _, token = pcall(_G.UnitClass, "player")
    token = ok and Plain(token) or nil
    return type(token) == "string" and token or nil
end
local function Faction()
    local f = Ask(_G.UnitFactionGroup, "player")
    return (f == "Alliance" or f == "Horde") and f or nil
end

--------------------------------------------------
-- Einstimmungen
--------------------------------------------------

-- { { att, chain, st } } in der Reihenfolge des Bestands.
function EG.Attunements()
    local AT, d = WeintCodex.UIAttunements, WeintCodex.AttunementData
    local out = {}
    if not (AT and d) then return out end
    for _, a in ipairs(d.list) do
        -- 1.0.10.1: Zugaenge beim Leveln (Maraudon, 46-55) gehoeren nicht hierher.
        if not a.leveling then
            local chain = AT.ChainOf(a)
            out[#out + 1] = { att = a, chain = chain, st = AT.State(chain) }
        end
    end
    return out
end

local STATE_TEXT = { done = "fertig", log = "im Questlog", open = "offen", unknown = "Stand unbekannt" }
local QUEST_TEXT = { done = "erledigt", ready = "abgabebereit", active = "im Questlog", open = "offen", later = "später" }
function EG.AttLine(e)
    local st = e.st
    if st.state == "done" then return "Fertig – " .. st.total .. " von " .. st.total .. " Schritten" end
    local n = st.next
    return st.done .. " von " .. st.total .. " · als Nächstes: " .. (n and n.name or "?")
        .. (n and n.level and n.level > 0 and (" (Stufe " .. n.level .. ")") or "")
        .. (st.state == "log" and " – im Questlog" or "")
end

-- Fertige Zugaenge fuer Stufe 60: fertig, gesamt, unbekannt?
-- Zaehlt wie die Rubrik selbst (feine Schritte): fertig ist, wer hineinkommt -
-- nicht erst, wer jede Quest der Kette gemacht hat.
function EG.AccessCount()
    local AT, d = WeintCodex.UIAttunements, WeintCodex.AttunementData
    local done, all, unknown = 0, 0, false
    if not (AT and AT.Steps and d) then return 0, 0, false end
    for _, a in ipairs(d.list) do
        if not a.leveling then
            all = all + 1
            local st = AT.Steps(a).state
            if st == "done" then done = done + 1 elseif st == "unknown" then unknown = true end
        end
    end
    return done, all, unknown
end

-- 1.1.11.0: Zeile eines Zugangs aus den feinen Schritten.
function EG.AccessLine(m)
    local AT = WeintCodex.UIAttunements
    if m.state == "done" then return "Fertig – " .. m.total .. " von " .. m.total .. " Schritten" end
    local n = m.next
    return m.done .. " von " .. m.total .. " · als Nächstes: " .. (n and AT and AT.StepLine(n) or "?")
end

-- Uebersicht je Charakter (1.1.11.0)
function EG.CharTitle(ch)
    local name = ch.name or "?"
    local cc = _G.RAID_CLASS_COLORS and ch.class and _G.RAID_CLASS_COLORS[ch.class]
    if type(cc) == "table" and cc.colorStr then name = "|c" .. cc.colorStr .. name .. "|r" end
    return name .. (ch.realm and (" – " .. ch.realm) or "") .. (ch.level and ("  ·  Stufe " .. ch.level) or "")
        .. (ch.me and "  ·  du" or "")
end
function EG.CharCell(e)
    if not e then return "?" end
    if e.s == "done" then return "fertig" end
    if e.s == "unknown" then return "?" end
    if (e.d or 0) > 0 then return e.d .. "/" .. (e.t or "?") end
    return "offen"
end
function EG.CharLine(ch)
    local d = WeintCodex.AttunementData
    local parts = {}
    for _, a in ipairs(d and d.list or {}) do
        if not a.leveling or (ch.att[a.id] and ch.att[a.id].s ~= "done" and (ch.level or 0) < 60) then
            local e = ch.att[a.id]
            local cell = EG.CharCell(e)
            parts[#parts + 1] = (a.short or a.name) .. " " .. (e and e.s == "done" and WeintCodex.ColorText("green", cell) or cell)
        end
    end
    return table.concat(parts, " · ")
end
function EG.Ago(t)
    local now = _G.time and Plain(_G.time())
    if type(t) ~= "number" or type(now) ~= "number" then return "unbekannt" end
    local d = math.floor((now - t) / 86400)
    if d <= 0 then return "heute" elseif d == 1 then return "gestern" end
    return "vor " .. d .. " Tagen"
end

--------------------------------------------------
-- Tier 0.5: die Questreihe zu Dungeon-Set 2 (data/tier05.lua, ab 1.0.10.0)
--------------------------------------------------
-- Ein Schritt ist erledigt, wenn der Client eine seiner Quests als
-- abgeschlossen meldet (bei "einer von" reicht eine, bei Klassenquests die
-- von Forever oder die aus Classic). Namen: Client, sonst Questdatenbank.

local function QuestRec(id)
    local QH = WeintCodex.UIQuestHelper
    return QH and QH.Quest and QH.Quest(id) or nil
end
function EG.QuestTitle(id, fallback)
    local ql = _G.C_QuestLog
    local t = ql and Ask(ql.GetTitleForQuestID, id)
    if type(t) == "string" and t ~= "" then return t end
    local r = QuestRec(id)
    return r and r[1] or fallback or ("Quest " .. id)
end
local function Side()
    local f = Faction()
    return f == "Horde" and "H" or (f == "Alliance" and "A") or nil
end

-- { { ids = {..}, any = bool, name, level, giver } } fuer Klasse und Seite.
function EG.Tier05Steps(class, side)
    local d = WeintCodex.Tier05Data
    class, side = class or EG.Class(), side or Side()
    if not (d and class and side) then return nil end
    local mine = d.class[side] and d.class[side][class]
    local out = {}
    for _, s in ipairs(d.steps) do
        local ids, any
        if type(s) == "number" then ids = { s }
        elseif type(s) == "string" then ids = mine and mine[s] or nil any = true
        elseif s.any then ids, any = s.any, true
        elseif s[side] then ids = { s[side] } end
        if ids and #ids > 0 then
            local r = QuestRec(ids[1])
            out[#out + 1] = { ids = ids, any = any and #ids > 1 and type(s) == "table" and s.any ~= nil,
                name = EG.QuestTitle(ids[1]), level = r and r[3] or nil,
                giver = r and r[6] and r[6][1] or nil }
        end
    end
    return out
end

-- Stand eines Schritts: true/false/nil (Client antwortet nicht).
function EG.StepDone(step)
    local QH = WeintCodex.UIQuestHelper
    if not (QH and QH.Done) then return nil end
    local any = false
    for _, id in ipairs(step.ids) do
        local v = QH.Done(id)
        if v == true then return true end
        if v == false then any = true end
    end
    if any then return false end
    return nil
end

-- { steps, done, total, next, index, known }
function EG.Tier05()
    local steps = EG.Tier05Steps()
    if not steps then return nil end
    local st = { steps = steps, done = 0, total = #steps, known = true }
    for i, s in ipairs(steps) do
        local d = EG.StepDone(s)
        s.state = d
        if d == true then st.done = st.done + 1
        else
            if d == nil then st.known = false end
            if not st.next then st.next, st.index = s, i end
        end
    end
    return st
end

function EG.GuideStep(step)
    local AT = WeintCodex.UIAttunements
    if not (AT and step) then return false end
    return AT.Guide({ giver = step.giver, name = step.name, id = step.id, ids = step.ids })
end

--------------------------------------------------
-- Tier 0
--------------------------------------------------

local function LootBook() return WeintCodex.LootBook end

-- Teile eines Sets: { id, ... } aus der Beute, oder nil.
function EG.SetItems(setId)
    local LB = LootBook()
    if not (LB and setId) then return nil end
    local n = LB.FindInstance("DungeonSets")
    if not n then return nil end
    for _, b in ipairs(LB.Bosses(n)) do
        if b.set == setId then
            local ids = {}
            for _, it in ipairs(b.items) do ids[#ids + 1] = it.id end
            return ids, b.name
        end
    end
    return nil
end

-- Hast du den Gegenstand (Taschen, Bank, angelegt)? true/false/nil.
function EG.Owned(id)
    local ci = _G.C_Item
    local f = (ci and ci.GetItemCount) or _G.GetItemCount
    if type(f) ~= "function" then return nil end
    local ok, n = pcall(f, id, true)
    n = ok and Plain(n) or nil
    if type(n) ~= "number" then return nil end
    return n > 0
end

-- Wo faellt er? "Dungeon · Boss" aus der Beute, sonst nil.
function EG.DropText(id)
    local LB = LootBook()
    if not (LB and LB.SourceOf) then return nil end
    local n, bi = LB.SourceOf(id)
    local inst = n and LB.Instance(n)
    if not inst or inst.cat == "s" then return nil end
    local b = LB.Bosses(n)[bi]
    return LB.InstanceName(inst) .. " · " .. LB.BossName(b), inst
end

-- { set, name, items = { { id, owned, drop } }, have, known, status }
function EG.Tier(class)
    class = class or EG.Class()
    local setId = class and EG.T0[class]
    local ids, setName = EG.SetItems(setId)
    if not ids then return nil end
    local out = { set = setId, name = setName, items = {}, have = 0, known = true }
    for _, id in ipairs(ids) do
        local o = EG.Owned(id)
        if o == nil then out.known = false elseif o then out.have = out.have + 1 end
        out.items[#out.items + 1] = { id = id, owned = o, drop = EG.DropText(id) }
    end
    local D = WeintCodex.LootData
    out.status = D and D.SET_STATUS and D.SET_STATUS[setId]
    return out
end

local function ItemName(id)
    local ci = _G.C_Item
    local n = ci and Ask(ci.GetItemNameByID, id)
    if type(n) == "string" and n ~= "" then return n end
    return nil
end

--------------------------------------------------
-- Dungeons ab Stufe 55
--------------------------------------------------

-- { { dungeon, quests, counts = { done, ready, active, open, later }, known } }
function EG.Dungeons()
    local D, J, DP = WeintCodex.DungeonData, WeintCodex.DungeonJournal, WeintCodex.DungeonPages
    local out = {}
    if not (D and D.All) then return out end
    local faction = Faction()
    -- 1.0.15.0: auch die klassischen Dungeons (Blackrocktiefen, Stratholme,
    -- Scholomance, Duesterbruch ...) - vorher las die Liste nur die neuen
    -- Forever-Dungeons, obwohl Fahrplan und Tier 0 genau jene nennen.
    for _, d in ipairs((D.AllInstances and D.AllInstances()) or D.All()) do
        if (d.maxLevel or 0) >= EG.MIN_DUNGEON and (not D.ForFaction or D.ForFaction(d, faction) ~= false) then
            local quests = (J and J.Quests and J.Quests(d.id, faction)) or {}
            local counts, known = {}, true
            for _, q in ipairs(quests) do
                local s = DP and DP.QuestState and DP.QuestState(q)
                if s then counts[s] = (counts[s] or 0) + 1 else known = false end
            end
            out[#out + 1] = { dungeon = d, quests = quests, counts = counts, known = known }
        end
    end
    table.sort(out, function(a, b)
        if (a.dungeon.minLevel or 0) ~= (b.dungeon.minLevel or 0) then return (a.dungeon.minLevel or 0) < (b.dungeon.minLevel or 0) end
        return tostring(a.dungeon.id) < tostring(b.dungeon.id)
    end)
    return out
end

-- 1.1.29.0: deutsch, wie Tier 0 und Einstimmungen auf derselben Seite sie
-- nennen (vorher "Dire Maul" neben "Düsterbruch"). Der Name kommt aus dem
-- Bestand der Beute, nicht aus dem Gebiet des Clients: dort heissen Untere und
-- Obere Schwarzfelsspitze gleich.
local german
function EG.DungeonName(d)
    if not d then return "?" end
    local LB = WeintCodex.LootBook
    if not german and LB and LB.Count then
        german = {}
        for i = 1, LB.Count() do
            local inst = LB.Instance(i)
            local id = inst and inst.cat == "d" and inst.kind == "classic" and EG.LootDungeonId(inst.key)
            if id and inst.fallback and not german[id] then german[id] = (inst.fallback:gsub(":.*$", "")) end
        end
    end
    return (german and german[d.id]) or d.name or d.id
end

function EG.QuestLine(e)
    if #e.quests == 0 then return "Keine Quests im Bestand" end
    if not e.known then return #e.quests .. " Quests · Stand unbekannt" end
    local c = e.counts
    local parts = {}
    if (c.ready or 0) > 0 then parts[#parts + 1] = c.ready .. " abgabebereit" end
    if (c.active or 0) > 0 then parts[#parts + 1] = c.active .. " im Questlog" end
    if (c.open or 0) > 0 then parts[#parts + 1] = c.open .. " offen" end
    if (c.later or 0) > 0 then parts[#parts + 1] = c.later .. " später" end
    if (c.done or 0) > 0 then parts[#parts + 1] = c.done .. " erledigt" end
    return table.concat(parts, " · ")
end

--------------------------------------------------
-- Ruf
--------------------------------------------------

function EG.Factions()
    local BP = WeintCodex.BooksPage
    if not (BP and BP.RepFactions and WeintCodex.RepRewardsData) then return {} end
    return (BP.RepFactions())
end

--------------------------------------------------
-- Als Naechstes: aus dem Stand im Spiel, das Dringendste zuerst
--------------------------------------------------
-- Keine Ratschlaege, nur Folgerungen aus Daten und Client: was abgabebereit
-- ist, was im Questlog steht, der naechste Schritt jeder begonnenen Kette,
-- fehlende Teile und Belohnungen, die du schon kaufen kannst.

EG.T05_NOTES = {
    [8961] = "Auf Forever verlangt dieser Schritt einen anderen Gegenstand als in Classic: ihn lässt Asharell fallen, in einer Höhle in der Brennenden Steppe (72.4, 68.5).",
}
EG.NEXT_MAX = 8

function EG.Next()
    local out = {}
    local lvl = EG.Level() or 0
    local AT = WeintCodex.UIAttunements
    local function Add(l) if #out < EG.NEXT_MAX then l.key = "next:" .. (#out + 1) out[#out + 1] = l end end
    -- 1. Abgabebereite Dungeonquests
    for _, e in ipairs(EG.Dungeons()) do
        local n = e.counts.ready or 0
        if n > 0 then
            local d = e.dungeon
            Add({ kind = "ready", dungeonId = d.id, dungeonName = EG.DungeonName(d), count = n, name = n .. (n == 1 and " Quest" or " Quests") .. " abgeben: " .. EG.DungeonName(d), sub = "erledigt, wartet beim Geber",
                color = "success", why = "Diese Quests sind fertig – beim Geber abgeben bringt Erfahrung oder Belohnung.",
                go = { text = "Zum Dungeon", fn = function() EG.GoDungeon(d.id) end } })
        end
    end
    -- 2./4. Einstimmungen: erst was im Questlog steht, dann was beginnen kann
    local att = EG.Attunements()
    for pass = 1, 2 do
        for _, e in ipairs(att) do
            local st, nx = e.st, e.st.next
            local inLog = st.state == "log"
            local fits = st.state == "open" and nx and (nx.level or 0) <= lvl + 2
            if nx and ((pass == 1 and inLog) or (pass == 2 and fits)) then
                local lead = AT.Lead(e.att, st)   -- 1.1.45.0: erst sammeln, dann die Quest
                Add({ kind = "att", name = (st.done > 0 and "Weiter: " or "Beginnen: ") .. e.att.name,
                    sub = lead or ("Schritt " .. (st.done + 1) .. " von " .. st.total .. ": " .. nx.name .. (inLog and " – im Questlog" or "")),
                    color = "accent", entry = e, why = "Die Einstimmung öffnet " .. e.att.name .. ". Rechts die ganze Kette.",
                    go = (AT and AT.CanGuide(nx)) and { text = AT.GuideText(nx), fn = function() AT.Guide(nx) end } or nil })
            end
        end
        -- 3. Tier 0.5 nach den Einstimmungen im Questlog
        if pass == 1 then
            local t5 = EG.Tier05()
            if t5 and t5.next and lvl >= 58 then
                local nx = t5.next
                Add({ kind = "t05", name = "Tier 0.5: Schritt " .. t5.index .. " von " .. t5.total, sub = nx.name,
                    color = "accent", why = "Die Questreihe zu Dungeon-Set 2 deiner Klasse. Alle Schritte unter „Tier 0.5“.",
                    go = (AT and AT.CanGuide(nx)) and { text = AT.GuideText(nx), fn = function() EG.GuideStep(nx) end } or nil })
            end
        end
    end
    -- 5. Tier 0: was fehlt, und wo das erste davon faellt
    local t = EG.Tier()
    if t and t.known and t.have < #t.items then
        local first
        for _, it in ipairs(t.items) do if it.owned == false and it.drop then first = it break end end
        Add({ kind = "tier", name = "Tier 0: " .. (#t.items - t.have) .. " von " .. #t.items .. " Teilen fehlen",
            sub = first and ("z. B. " .. (ItemName(first.id) or ("Gegenstand " .. first.id)) .. " – " .. first.drop) or (t.name or ""),
            color = "textNormal", why = "Dein Dungeon-Set 1. Unter „Tier 0“ jedes Teil mit Fundort.",
            go = { text = "Tier 0 zeigen", fn = function() EG.cat, EG.sel = "tier", nil EG.Show() end } })
    end
    -- 6. Ruf: Belohnungen, die du schon kaufen kannst
    for _, e in ipairs(EG.Factions()) do
        if e.reach > 0 then
            local fid = e.fid
            Add({ kind = "rep", name = "Ruf: " .. e.name, sub = e.reach .. " von " .. e.total .. " Belohnungen mit deinem Ruf erhältlich",
                color = "textNormal", why = "Was der Rüstmeister dir mit deiner Rufstufe schon verkauft.",
                go = { text = "Belohnungen", fn = function() EG.GoRep(fid) end } })
        end
    end
    return out
end

--------------------------------------------------
-- Fahrplan (1.0.13.0, Wunsch: "einen roten Faden, wie man das Endgame am
-- besten bestreitet")
--------------------------------------------------
-- Die Reihenfolge ist die in Classic uebliche (Stufe 60, ausruesten in den
-- Dungeons ab 55, Schluessel, Tier 0, Tier 0.5, Ruf, Einstimmungen) - fuer
-- Forever gibt es keinen eigenen Leitfaden, das sagt die Seite auch. Der
-- Stand jedes Schritts kommt vom Client; was er nicht sagt, bleibt "?".

-- Beute-Instanz (data/loot.lua) -> Dungeon mit Schluessel (data/dungeonkeys.lua).
EG.KEY_OF = {
    Scholomance = "scholomance", UpperBlackrockSpire = "upper_blackrock_spire",
    DireMaulWest = "dire_maul", DireMaulNorth = "dire_maul",
    ScarletMonasteryArmory = "scarlet_monastery", ScarletMonasteryCathedral = "scarlet_monastery",
}
EG.PATH_KEYS = { "upper_blackrock_spire", "scholomance", "dire_maul" }

-- Der noetige Schluessel einer Beute-Instanz: Eintrag, Dungeon-ID - oder nil.
function EG.NeededKey(inst)
    local dk = inst and EG.KEY_OF[inst.key]
    local list = dk and WeintCodex.DungeonKeys and WeintCodex.DungeonKeys[dk]
    for _, k in ipairs(list or {}) do if k.need then return k, dk end end
    return nil
end

-- Stand eines Schluessels: owned (true/false/nil), Quests erledigt/gesamt/bekannt.
function EG.KeyState(k)
    local st = { owned = EG.Owned(k.item), done = 0, total = 0, known = true }
    local side = Faction()
    local ids = k.steps and ((side == "Alliance" and k.steps.A) or (side == "Horde" and k.steps.H) or k.steps.B or k.steps.A)
    st.ids = ids
    local ql = _G.C_QuestLog
    for _, id in ipairs(ids or {}) do
        st.total = st.total + 1
        local d = ql and Ask(ql.IsQuestFlaggedCompleted, id)
        if d == true then st.done = st.done + 1 elseif d == nil then st.known = false end
        if d ~= true and not st.next then st.next = id end
    end
    return st
end

function EG.DungeonById(id)
    local D = WeintCodex.DungeonData
    for _, d in ipairs((D and D.All and D.All()) or {}) do if d.id == id then return d end end
    -- 1.0.13.1: die klassischen Dungeons stehen in einer eigenen Liste.
    for _, d in ipairs((D and D.AllClassic and D.AllClassic()) or {}) do if d.id == id then return d end end
    return nil
end

-- Wie viele fehlende Tier-0-Teile liegen hinter diesem Schluessel?
function EG.TierBehindKey(dk)
    local t = EG.Tier()
    local n = 0
    for _, it in ipairs(t and t.items or {}) do
        if it.owned ~= true then
            local _, inst = EG.DropText(it.id)
            local _, need = EG.NeededKey(inst)
            if need == dk then n = n + 1 end
        end
    end
    return n
end

-- true/false, oder nil wenn unbekannt (unknown ~= false).
local function Tri(known, done)
    if not known then return nil end
    return done and true or false
end

function EG.Path()
    local out = {}
    local lvl = EG.Level()
    local cur
    local function Add(l)
        l.key = "path:" .. (#out + 1)
        l.name = (#out + 1) .. ". " .. l.name
        if l.state == true then l.color = "success"
        elseif l.state == nil then l.color = "textMuted"
        -- 1.0.15.0: was nebenbei laeuft (ausruesten, Ruf), haelt den Faden
        -- nicht an - vorher stand "jetzt" fuer immer bei "Ausruesten".
        elseif l.ongoing then l.color = "textNormal" l.sub = "nebenbei · " .. l.sub
        elseif not cur then cur = l l.color = "accent" l.sub = "jetzt · " .. l.sub
        else l.color = "textNormal" end
        out[#out + 1] = l
    end
    -- `short`, `value`, `prog`: dieselbe Zeile knapp, fuer den Fahrplan.
    Add({ name = "Stufe 60 erreichen", state = Tri(lvl ~= nil, lvl and lvl >= 60),
        short = "Stufe 60 erreichen", value = lvl and (lvl >= 60 and "geschafft" or ("Stufe " .. lvl)) or "?",
        sub = lvl and (lvl >= 60 and "geschafft" or ("noch " .. (60 - lvl) .. " Stufen")) or "Stufe unbekannt",
        why = "Die Dungeon-Sets und Einstimmungen setzen Stufe 58 bis 60 voraus. Quests der Dungeons ab 55 bringen viel Erfahrung und erste Ausrüstung." })
    -- Ausruesten: offene Dungeonquests ab 55
    local open, known = 0, true
    for _, e in ipairs(EG.Dungeons()) do
        open = open + (e.counts.open or 0) + (e.counts.active or 0) + (e.counts.ready or 0)
        if not e.known then known = false end
    end
    Add({ name = "Ausrüsten: Dungeons ab Stufe 55", state = Tri(known, open == 0), ongoing = true,
        short = "In den Dungeons ausrüsten", value = known and (open == 0 and "alle Quests erledigt" or (open .. " Quests offen")) or "?",
        sub = known and (open == 0 and "alle Quests erledigt" or (open .. " Dungeonquests offen")) or "Stand der Quests unbekannt",
        why = "Schwarzfelstiefen, Untere Schwarzfelsspitze, Stratholme, Scholomance und Düsterbruch: die Quests dort bringen gute Belohnungen, die Bosse die ersten Teile von Tier 0. Wer Schmuckstücke und Waffen von dort hat, ist bereit für den nächsten Schritt.",
        go = { text = "Dungeons", fn = function() EG.cat, EG.sel = "dung", nil EG.Show() end } })
    -- Schluessel vor den Dungeons, die Tier 0 und Einstimmungen brauchen
    for _, dk in ipairs(EG.PATH_KEYS) do
        for _, k in ipairs((WeintCodex.DungeonKeys or {})[dk] or {}) do
            if k.need then
                local ks = EG.KeyState(k)
                local d = EG.DungeonById(dk)
                local dname = d and EG.DungeonName(d) or dk
                local behind = EG.TierBehindKey(dk)
                local parts = {}
                if ks.owned == true then parts[1] = "hast du"
                else
                    if ks.total > 0 then parts[#parts + 1] = (ks.known and ks.done or "?") .. " von " .. ks.total .. " Quests" end
                    if behind > 0 then parts[#parts + 1] = "dahinter " .. behind .. " Teile von Tier 0" end
                end
                Add({ name = "Schlüssel für " .. dname .. ": " .. (ItemName(k.item) or ("Gegenstand " .. k.item)),
                    state = ks.owned, item = k.item, keyEntry = k, keyState = ks,
                    short = "Schlüssel: " .. dname,
                    value = (ks.owned == true and "hast du") or (ks.total > 0 and ((ks.known and ks.done or "?") .. " von " .. ks.total .. " Quests"))
                        or (ks.owned == false and "fehlt") or "?",
                    prog = (ks.total > 0 and ks.known) and { ks.done, ks.total } or nil,
                    sub = #parts > 0 and table.concat(parts, " · ") or "ohne ihn kein Zutritt",
                    why = k.text,
                    go = { text = "Zum Dungeon", fn = function() EG.GoDungeon(dk) end } })
            end
        end
    end
    local t = EG.Tier()
    if t then
        Add({ name = "Tier 0 sammeln: " .. (t.name or "Dungeon-Set 1"), state = Tri(t.known, t.have == #t.items),
            sub = (t.known and t.have or "?") .. " von " .. #t.items .. " Teilen",
            short = "Tier 0 sammeln", value = (t.known and t.have or "?") .. " von " .. #t.items .. " Teilen",
            prog = t.known and { t.have, #t.items } or nil,
            why = "Dein Dungeon-Set 1. Die Teile fallen in den Dungeons ab 55 – unter „Tier 0“ jedes Teil mit Fundort und dem Schlüssel, den der Dungeon braucht.",
            go = { text = "Tier 0", fn = function() EG.cat, EG.sel = "tier", nil EG.Show() end } })
    end
    local t5 = EG.Tier05()
    if t5 then
        Add({ name = "Tier 0.5: die Questreihe", state = Tri(t5.known, t5.done == t5.total),
            sub = (t5.known and t5.done or "?") .. " von " .. t5.total .. " Schritten",
            short = "Tier 0.5: die Questreihe", value = (t5.known and t5.done or "?") .. " von " .. t5.total .. " Schritten",
            prog = t5.known and { t5.done, t5.total } or nil,
            why = "Aus Tier 0 wird Dungeon-Set 2 – eine lange Questreihe ab Stufe 58 mit Tier 0 als Voraussetzung.",
            go = { text = "Tier 0.5", fn = function() EG.cat, EG.sel = "t05", nil EG.Show() end } })
    end
    local fac = EG.Factions()
    if #fac > 0 then
        -- Nennt der Client keinen einzigen Ruf, ist das "?", nicht 0.
        local reach, known = 0, false
        for _, e in ipairs(fac) do
            reach = reach + (e.reach or 0)
            if e.standing then known = true end
        end
        Add({ name = "Ruf aufbauen", state = false, ongoing = true,
            sub = known and (reach .. " Belohnungen mit deinem Ruf erhältlich") or "Ruf unbekannt",
            short = "Ruf aufbauen", value = known and (reach .. (reach == 1 and " Belohnung" or " Belohnungen") .. " erreicht") or "?",
            why = "Ruf nebenbei: was die Rüstmeister mit deinem Ruf schon verkaufen. Ruf hört nie ganz auf – dieser Schritt bleibt offen.",
            go = { text = "Ruf", fn = function() EG.cat, EG.sel = "rep", nil EG.Show() end } })
    end
    local done, nAtt, unknown = EG.AccessCount()
    if nAtt > 0 then
        Add({ name = "Einstimmungen für die Schlachtzüge", state = Tri(not unknown, done == nAtt),
            sub = (unknown and "?" or done) .. " von " .. nAtt .. " fertig",
            short = "Einstimmungen für die Schlachtzüge", value = (unknown and "?" or done) .. " von " .. nAtt .. " fertig",
            prog = not unknown and { done, nAtt } or nil,
            why = "Die Ketten, die die Schlachtzüge öffnen. Viele führen durch dieselben Dungeons – nimm sie mit, wenn du dort bist.",
            go = { text = "Einstimmungen", fn = function() EG.cat, EG.sel = "att", nil EG.Show() end } })
    end
    return out
end

--------------------------------------------------
-- Der rote Faden (1.0.15.0, Wunsch: "ich brauche einen besseren roten
-- Faden sobald man das Endlevel erreicht hat ... abgeglichen mit dem Stand,
-- den man vor 60 schon gemacht hat. Naechste sinnvolle Schritte, Weekly")
--------------------------------------------------
-- Der Fahrplan hat jetzt drei Bloecke:
--   Jetzt       - der naechste Dungeonlauf, der am meisten auf einmal
--                 erledigt (EG.Runs: Quests, fehlende Tier-0-Teile,
--                 Wochenziele, Schluessel), dazu das Dringendste aus EG.Next.
--   Diese Woche - die Wochenquests mit Stand und Zeit bis zum Neustart.
--   Meilensteine- EG.Path; was nebenbei laeuft, haelt den Faden nicht an.
-- Oben steht, was schon geschafft ist - auch das, was vor 60 passiert ist
-- (Quests, Schluessel, Teile: der Client sagt es, nicht ein Zeitpunkt).
-- Keine Wertung von Ausruestung: Gewichte gibt es nur als Zaehlung des
-- Erledigbaren, und die Gruende stehen in der Zeile.

-- Beute-Instanz (data/loot.lua, "BlackrockDepths") -> Dungeon-ID ("blackrock_depths").
EG.LOOT_DUNGEON = {
    ScarletMonasteryGraveyard = "scarlet_monastery", ScarletMonasteryLibrary = "scarlet_monastery",
    ScarletMonasteryArmory = "scarlet_monastery", ScarletMonasteryCathedral = "scarlet_monastery",
    DireMaulEast = "dire_maul", DireMaulWest = "dire_maul", DireMaulNorth = "dire_maul",
    ["TheTempleOfAtal'Hakkar"] = "sunken_temple", Ragefire = "ragefire_chasm", ExcavationSiteWetlands = "excavation_site",
}
function EG.LootDungeonId(key)
    if type(key) ~= "string" then return nil end
    if EG.LOOT_DUNGEON[key] then return EG.LOOT_DUNGEON[key] end
    local id = key:gsub("^The", ""):gsub("(%l)(%u)", "%1_%2"):lower()
    if EG.DungeonById(id) then return id end
    if EG.DungeonById("the_" .. id) then return "the_" .. id end
    return nil
end

EG.RUN_W = { ready = 2, active = 3, open = 1, tier = 3, week = 4 }

-- { { dungeon, id, ready, active, open, tier = {ids}, week = {names}, key, keyOwned, score, parts } }
-- Nur Dungeons, deren Stufe passt (Mindeststufe hoechstens eine ueber deiner).
function EG.Runs()
    local lvl = EG.Level()
    local by, out = {}, {}
    for _, e in ipairs(EG.Dungeons()) do
        local d = e.dungeon
        if not lvl or (d.minLevel or 0) <= lvl + 1 then
            local r = { dungeon = d, id = d.id, ready = e.counts.ready or 0, active = e.counts.active or 0,
                        open = e.counts.open or 0, tier = {}, week = {} }
            by[d.id] = r
            out[#out + 1] = r
        end
    end
    local t = EG.Tier()
    for _, it in ipairs(t and t.items or {}) do
        if it.owned == false then
            local _, inst = EG.DropText(it.id)
            local r = by[EG.LootDungeonId(inst and inst.key) or ""]
            if r then r.tier[#r.tier + 1] = it.id end
        end
    end
    if (lvl or 0) >= 60 then
        for _, e in ipairs(EG.Weeklies()) do
            local a = e.active
            if not (a and a.state == "done") then
                local qs = (a and { a }) or (e.current and { e.current }) or (e.entry.pick ~= "one" and e.quests) or {}
                for _, q in ipairs(qs) do
                    if q.state ~= "done" then
                        local seen = {}
                        for _, tg in ipairs(q.targets) do
                            for _, b in ipairs(tg.bosses) do
                                local r = by[b.dungeon]
                                if r and not seen[b.dungeon] then
                                    seen[b.dungeon] = true
                                    r.week[#r.week + 1] = q.name
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    local W = EG.RUN_W
    for _, r in ipairs(out) do
        r.score = r.ready * W.ready + r.active * W.active + r.open * W.open + #r.tier * W.tier + #r.week * W.week
        for _, k in ipairs((WeintCodex.DungeonKeys or {})[r.id] or {}) do
            if k.need then r.key, r.keyOwned = k, EG.Owned(k.item) end
        end
        -- Ohne Schluessel ist nur ein Teil erreichbar: halb so viel wert.
        if r.keyOwned == false then r.score = r.score / 2 end
        local parts = {}
        if #r.week > 0 then parts[#parts + 1] = "Wochenziel" end
        if #r.tier > 0 then parts[#parts + 1] = #r.tier .. (#r.tier == 1 and " Teil" or " Teile") .. " von Tier 0" end
        if r.active > 0 then parts[#parts + 1] = r.active .. " im Questlog" end
        if r.ready > 0 then parts[#parts + 1] = r.ready .. " abgeben" end
        if r.open > 0 then parts[#parts + 1] = r.open .. (r.open == 1 and " Quest offen" or " Quests offen") end
        r.parts = parts
    end
    table.sort(out, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return tostring(a.id) < tostring(b.id)
    end)
    local keep = {}
    for _, r in ipairs(out) do if r.score > 0 then keep[#keep + 1] = r end end
    return keep
end

-- Sekunden bis zum Wochenneustart, oder nil.
function EG.WeekReset()
    local dt = _G.C_DateAndTime
    local s = dt and Ask(dt.GetSecondsUntilWeeklyReset)
    return type(s) == "number" and s or nil
end

function EG.Duration(sec)
    if type(sec) ~= "number" then return nil end
    local d, h = math.floor(sec / 86400), math.floor((sec % 86400) / 3600)
    if d > 0 then return d .. " T " .. h .. " Std" end
    local m = math.floor((sec % 3600) / 60)
    if h > 0 then return h .. " Std " .. m .. " Min" end
    return math.max(1, m) .. " Min"
end

-- Was schon geschafft ist (auch vor Stufe 60): Zeilen fuer den Detailbereich
-- und dieselben als kurze Teile.
function EG.AchievedRows()
    local out = {}
    local function Add(label, value, part) out[#out + 1] = { label = label, value = tostring(value), part = part } end
    local done = 0
    for _, e in ipairs(EG.Dungeons()) do done = done + (e.counts.done or 0) end
    if done > 0 then Add("Dungeonquests ab 55", done, done .. (done == 1 and " Dungeonquest" or " Dungeonquests")) end
    local keys = 0
    for _, dk in ipairs(EG.PATH_KEYS) do
        for _, k in ipairs((WeintCodex.DungeonKeys or {})[dk] or {}) do
            if k.need and EG.Owned(k.item) == true then keys = keys + 1 end
        end
    end
    if keys > 0 then Add("Schlüssel", keys, keys .. " Schlüssel") end
    local t = EG.Tier()
    if t and t.known and t.have > 0 then Add("Tier 0", t.have .. " von " .. #t.items, "Tier 0 " .. t.have .. "/" .. #t.items) end
    local t5 = EG.Tier05()
    if t5 and t5.known and t5.done > 0 then Add("Tier 0.5", t5.done .. " von " .. t5.total, "Tier 0.5 " .. t5.done .. "/" .. t5.total) end
    local steps = 0
    for _, e in ipairs(EG.Attunements()) do steps = steps + (e.st.done or 0) end
    if steps > 0 then Add("Schritte von Einstimmungen", steps, steps .. " Schritte von Einstimmungen") end
    return out
end
function EG.Achieved()
    local parts = {}
    for _, r in ipairs(EG.AchievedRows()) do parts[#parts + 1] = r.part end
    return parts
end

EG.PLAN_NOW = 3   -- Zeilen unter "Jetzt" neben dem Lauf

function EG.RunLine(r, key)
    local d = r.dungeon
    local keyNote = ""
    if r.keyOwned == false then keyNote = " · Schlüssel fehlt: " .. (ItemName(r.key.item) or ("Gegenstand " .. r.key.item)) end
    local why = {}
    if #r.week > 0 then why[#why + 1] = "Wochenquest: " .. table.concat(r.week, ", ") .. "." end
    if #r.tier > 0 then
        local names = {}
        for _, id in ipairs(r.tier) do names[#names + 1] = ItemName(id) or ("Gegenstand " .. id) end
        why[#why + 1] = "Tier 0 fällt hier: " .. table.concat(names, ", ") .. "."
    end
    if r.active + r.ready + r.open > 0 then
        why[#why + 1] = "Quests: " .. r.active .. " im Questlog, " .. r.ready .. " abgabebereit, " .. r.open .. " noch nicht angenommen – Geber und Ziele auf der Dungeonseite."
    end
    if r.keyOwned == false then why[#why + 1] = "Ohne Schlüssel kommst du nur in einen Teil. Den Weg dahin zeigen die Meilensteine." end
    why[#why + 1] = "Gezählt, nicht bewertet: was du dort auf einmal erledigen kannst. Dein Stand kommt aus dem Spiel."
    return { key = key, name = "Nächster Lauf: " .. EG.DungeonName(d), title = EG.DungeonName(d), sub = table.concat(r.parts, " · ") .. keyNote,
        color = "accent", why = table.concat(why, "\n\n"), run = r,
        go = { text = "Zum Dungeon", fn = function() EG.GoDungeon(d.id) end } }
end

-- Die Zeilen des Fahrplans (mit Ueberschriften).
function EG.Plan()
    local out = {}
    local lvl = EG.Level()
    local function Head(text) out[#out + 1] = { header = true, name = text } end
    Head("Jetzt")
    local runs = EG.Runs()
    local nNow = 0
    if runs[1] then
        out[#out + 1] = EG.RunLine(runs[1], "plan:run1")
        nNow = 1
        if runs[2] then
            local l = EG.RunLine(runs[2], "plan:run2")
            l.name = "Danach: " .. EG.DungeonName(runs[2].dungeon)
            l.color = "textNormal"
            out[#out + 1] = l
        end
    end
    -- 1.1.29.0: mehrere Dungeons mit fertigen Quests sind eine Zeile, nicht drei.
    local nxt, ready = EG.Next(), {}
    for _, l in ipairs(nxt) do
        if l.kind == "ready" and not (runs[1] and runs[1].id == l.dungeonId) then ready[#ready + 1] = l end
    end
    if #ready > 1 then
        local n, names, rest = 0, {}, {}
        for _, l in ipairs(ready) do n = n + (l.count or 0) names[#names + 1] = l.dungeonName end
        rest[1] = { kind = "ready", name = n .. " Quests abgeben", sub = table.concat(names, ", "), color = "success",
            why = "Diese Quests sind fertig – beim Geber abgeben bringt Erfahrung oder Belohnung. Welche es sind, steht je Dungeon unter „Dungeons ab Stufe 55“.",
            go = { text = "Dungeons", fn = function() EG.cat, EG.sel = "dung", "dung:" .. ready[1].dungeonId EG.Show() end } }
        for _, l in ipairs(nxt) do if l.kind ~= "ready" then rest[#rest + 1] = l end end
        nxt = rest
    end
    for _, l in ipairs(nxt) do
        if nNow >= EG.PLAN_NOW then break end
        -- Tier 0 und Ruf stecken im Lauf und in den Meilensteinen;
        -- Abgaben im Lauf desselben Dungeons.
        local dup = l.kind == "tier" or l.kind == "rep"
            or (l.kind == "ready" and runs[1] and runs[1].id == l.dungeonId)
        if not dup then
            l.key = "plan:now" .. nNow
            out[#out + 1] = l
            nNow = nNow + 1
        end
    end
    if nNow == 0 then
        out[#out + 1] = { key = "plan:none", name = (lvl and lvl < 55) and "Erst leveln" or "Gerade nichts Dringendes",
            sub = (lvl and lvl < 55) and ("Die Dungeons fürs Endgame beginnen bei Stufe 55 – du bist " .. lvl .. ".")
                or "Kein Lauf mit offenen Quests, Teilen oder Wochenzielen – sieh dir die Meilensteine an.",
            color = "textMuted" }
    end
    if (lvl or 0) >= 60 then
        local reset = EG.Duration(EG.WeekReset())
        Head("Diese Woche" .. (reset and (" · Neustart in " .. reset) or ""))
        out[#out].title, out[#out].note = "Diese Woche", reset and ("Neustart in " .. reset) or nil
        local wk = EG.Lines("week")
        for _, l in ipairs(wk) do
            if l.week then out[#out + 1] = l end
        end
        if #wk == 0 then out[#out + 1] = { name = "Keine Wochenquests im Bestand", color = "textMuted" } end
    end
    Head("Meilensteine")
    for _, l in ipairs(EG.Path()) do out[#out + 1] = l end
    return out
end

--------------------------------------------------
-- Wochenquests (1.0.13.0, data/weeklies.lua)
--------------------------------------------------

local function QField(rec, n)
    local i = 0
    for f in (rec .. "\t"):gmatch("([^\t]*)\t") do
        i = i + 1
        if i == n then return f end
    end
    return nil
end

-- Wer laesst den Gegenstand fallen? { npc, boss, dungeon } je Gegenstand.
function EG.ItemBosses(item)
    local Q, B = WeintCodex.QuestDBData, WeintCodex.BossNpcs
    local rec = Q and Q.i and Q.i[item]
    local out = {}
    for npc in tostring(rec or ""):match("^([^\t]*)"):gmatch("%d+") do
        local b = B and B[tonumber(npc)]
        if b then out[#out + 1] = { npc = tonumber(npc), boss = b[3], dungeon = b[1] } end
    end
    return out
end

function EG.MapName(map)
    local cm = _G.C_Map
    local info = cm and Ask(cm.GetMapInfo, map)
    return type(info) == "table" and Plain(info.name) or nil
end

-- 1.1.0.3 (Spieler: "es ist eine neue ID - die Wochenquest muss wieder
-- annehmbar sein"): WeintCodex merkt sich je Charakter, bis wann eine
-- erledigte Wochenquest gilt (Ende der Woche, als sie erledigt wurde).
-- Ist diese Woche vorbei, gilt sie als wieder annehmbar - auch wenn der
-- Client sie noch als erledigt meldet. Ohne Merker gilt, was der Client sagt,
-- und ab jetzt wird gemerkt.
local function WeekStore()
    local sd = WeintCodex.SavedData
    local key = WeintCodex.UIKit and WeintCodex.UIKit.CharKey and WeintCodex.UIKit.CharKey()
    if type(sd) ~= "table" or not key then return nil end
    sd.weekDone = sd.weekDone or {}
    sd.weekDone[key] = sd.weekDone[key] or {}
    return sd.weekDone[key]
end
EG.WeekStore = WeekStore
local function Now() return (_G.time and _G.time()) or 0 end
function EG.WeekEnd()
    local s = EG.WeekReset()
    return s and (Now() + s) or nil
end
function EG.NoteWeekDone(id)
    local st, wend = WeekStore(), EG.WeekEnd()
    if st and wend then st[id] = wend end
end
function EG.IsWeeklyId(id)
    for _, w in ipairs(WeintCodex.Weeklies or {}) do
        local WS = WeintCodex.WeeklyShare
        for _, q in ipairs(WS and WS.QuestsOf(w) or w.quests or {}) do if q.id == id then return true end end
    end
    return false
end
-- Wann ist die laufende Woche angebrochen? (fuer "neue ID seit ...")
function EG.WeekStartedAt()
    local wend = EG.WeekEnd()
    -- Auf die Minute: die Restzeit ist abgerundet, sonst stand da "04:59".
    return wend and (math.floor((wend + 30) / 60) * 60 - 7 * 86400) or nil
end

-- Stand einer Quest diese Woche: "done", "log", "open" oder "new" (wieder
-- annehmbar nach dem Wochenneustart); nil = unbekannt.
function EG.WeekState(id)
    local ql = _G.C_QuestLog
    if not ql then return nil end
    local d = Ask(ql.IsQuestFlaggedCompleted, id)
    local li0 = Ask(ql.GetLogIndexForQuestID, id)
    if type(li0) == "number" and li0 > 0 then return "log" end
    local st = WeekStore()
    local until_ = st and st[id]
    if type(until_) == "number" and until_ <= Now() then return "new" end
    if d == true then
        if st and not until_ then EG.NoteWeekDone(id) end
        return "done"
    end
    if st and until_ and d == false then st[id] = nil end
    local li = Ask(ql.GetLogIndexForQuestID, id)
    if type(li) == "number" and li > 0 then return "log" end
    if d == false then return "open" end
    return nil
end

-- { { entry, quests = { { id, name, state, targets = { {item, bosses} } } }, map, x, y, who, place, phase } }
-- phase (1.1.34.0) gilt fuer die ganze Reihe und an jeder Stelle: "log", "done",
-- "wait" (Kosten nicht in der Tasche), "new", "open" oder nil = unbekannt.
function EG.Weeklies()
    local out = {}
    if WeintCodex.WeeklyShare then WeintCodex.WeeklyShare.ReadLog() end
    local AT, Q = WeintCodex.UIAttunements, WeintCodex.QuestDBData
    for _, w in ipairs(WeintCodex.Weeklies or {}) do
        local map, x, y, who
        if AT and AT.GiverPlace then map, x, y, who = AT.GiverPlace(w.giver) end
        local e = { entry = w, quests = {}, map = map, x = x, y = y, who = who,
                    place = map and ((EG.MapName(map) or ("Karte " .. map)) .. string.format(" (%.1f, %.1f)", x * 100, y * 100)) or nil }
        local done = {}
        for _, qd in ipairs(WeintCodex.WeeklyShare and WeintCodex.WeeklyShare.QuestsOf(w) or w.quests) do
            local id = qd.id
            local rec = Q and Q.q and Q.q[id]
            local q = { id = id, goal = qd.goal, name = EG.QuestTitle(id, qd.name), state = EG.WeekState(id), targets = {} }
            for item in tostring(rec and QField(rec, 12) or ""):gmatch("%d+") do
                q.targets[#q.targets + 1] = { item = tonumber(item), bosses = EG.ItemBosses(tonumber(item)) }
            end
            if q.state == "log" then e.active = q end
            if q.state == "done" then done[#done + 1] = q end
            if q.state == "new" then e.renewed = true end
            if q.state == nil then e.unknown = true end
            e.quests[#e.quests + 1] = q
        end
        -- 1.0.14.0: welche Quest diese Woche dran ist (beim Geber gesehen oder aus der Gilde).
        local WS = WeintCodex.WeeklyShare
        if w.pick == "one" and WS then
            local qid, from = WS.Current(w.giver)
            for _, q in ipairs(e.quests) do if q.id == qid then e.current, e.currentFrom = q, from end end
        end
        -- Meldet der Client mehrere der Reihe als erledigt, ist nicht bekannt,
        -- welche es war - dann steht kein Name da.
        if not e.active and #done > 0 then
            e.active, e.vague = done[1], #done > 1
            for _, q in ipairs(done) do if q == e.current then e.active, e.vague = q, false end end
        end
        if w.cost then
            local ci = _G.C_Item
            local n = Ask((ci and ci.GetItemCount) or _G.GetItemCount, w.cost, true)
            e.have = type(n) == "number" and n or nil
        end
        e.phase = (e.active and e.active.state) or (e.have == 0 and "wait") or (e.renewed and "new")
            or ((e.current or not e.unknown) and "open") or nil
        out[#out + 1] = e
    end
    return out
end

-- Was diese Woche zu tun ist: bei bekannter Quest ihr Ziel und die
-- Dungeons der Bosse; sonst die Moeglichkeiten. nil, wenn nichts bekannt.
function EG.WeekTodo(e)
    local q = e.active or e.current
    if not q and #e.quests == 1 then q = e.quests[1] end
    if q then
        local where = EG.WeekDungeons(q)
        return (q.goal or "") .. (where and (" Dungeons: " .. where) or "")
    end
    local all = {}
    for _, qq in ipairs(e.quests) do
        local where = EG.WeekDungeons(qq)
        if where then all[#all + 1] = where end
    end
    if #all > 0 then return "Eine davon: " .. table.concat(all, " | ") end
    return nil
end

-- Die Dungeons zu den Zielen einer Quest, ohne Doppelte.
function EG.WeekDungeons(q)
    local seen, out = {}, {}
    for _, t in ipairs(q.targets or {}) do
        local b = t.bosses and t.bosses[1]
        if b and not seen[b.dungeon] then
            seen[b.dungeon] = true
            local d = EG.DungeonById(b.dungeon)
            out[#out + 1] = d and EG.DungeonName(d) or tostring(b.dungeon)
        end
    end
    return #out > 0 and table.concat(out, ", ") or nil
end

function EG.WeekTargetsText(q)
    local parts = {}
    for _, t in ipairs(q.targets) do
        local b = t.bosses[1]
        if b then
            local d = EG.DungeonById(b.dungeon)
            parts[#parts + 1] = b.boss .. " (" .. (d and EG.DungeonName(d) or b.dungeon) .. ")"
        end
    end
    return table.concat(parts, ", ")
end

function EG.GoDungeon(id)
    local DP, nav = WeintCodex.DungeonPages, WeintCodex.Navigation
    if nav and nav.GoToTab then nav.GoToTab("dungeons") end
    if DP and DP.Select then DP.Select(id) end
end
function EG.GoRep(fid)
    local BP, nav = WeintCodex.BooksPage, WeintCodex.Navigation
    if BP then BP.cat, BP.repSel = "rep", fid end
    if nav and nav.GoToTab then nav.GoToTab("buecher") end
end

--------------------------------------------------
-- Zusammenfassung oben
--------------------------------------------------

function EG.Summary()
    local parts = {}
    local done, nAtt, unknown = EG.AccessCount()
    if nAtt > 0 then parts[#parts + 1] = "Einstimmungen " .. (unknown and "?" or tostring(done)) .. "/" .. nAtt end
    local t5 = EG.Tier05()
    if t5 then parts[#parts + 1] = "Tier 0.5 " .. (t5.known and tostring(t5.done) or "?") .. "/" .. t5.total end
    local t = EG.Tier()
    if t then parts[#parts + 1] = "Tier 0 " .. (t.known and tostring(t.have) or "?") .. "/" .. #t.items end
    return table.concat(parts, "  ·  ")
end

--------------------------------------------------
-- Zeilen je Rubrik (gezeichnet in modules/endgameview.lua)
--------------------------------------------------

-- Die Zeilen der gewaehlten Rubrik: { key, name, sub, color, go = { text, fn }, item }
function EG.Lines(cat)
    local out = {}
    if cat == "path" then
        return EG.Plan()
    elseif cat == "next" then
        return EG.Next()
    elseif cat == "t05" then
        local t5 = EG.Tier05()
        for i, st in ipairs(t5 and t5.steps or {}) do
            local cur = t5.next == st
            local AT = WeintCodex.UIAttunements
            out[#out + 1] = { key = "t05:" .. i, name = i .. ". " .. st.name .. (st.any and " (eine von " .. #st.ids .. ")" or ""),
                state = st.state, current = cur, value = (st.state == nil and "?") or (st.level and ("Stufe " .. st.level)) or "",
                sub = ((st.state == true and "erledigt") or (st.state == nil and "Stand unbekannt") or (cur and "als Nächstes") or "offen")
                    .. (st.level and (" · Stufe " .. st.level) or "") .. (EG.T05_NOTES[st.ids[1]] and " · Hinweis rechts" or ""),
                color = (st.state == true and "success") or (cur and "accent") or "textMuted", t05 = st,
                go = (st.state ~= true and AT and AT.CanGuide(st)) and { text = AT.GuideText(st), fn = function() EG.GuideStep(st) end } or nil }
        end
        return out
    elseif cat == "week" then
        for wi, e in ipairs(EG.Weeklies()) do
            local w, a = e.entry, e.active
            local st, sub = e.phase, nil
            local pick = "eine von " .. #e.quests .. ", der Geber zeigt, welche"
            if st == "log" then sub = "im Questlog: " .. a.name
            elseif st == "done" then sub = "diese Woche erledigt" .. (e.vague and "" or (": " .. a.name))
            elseif st == "wait" then sub = "erst mit einem Undermine-Real"
            elseif st == "new" then
                sub = "Neue ID – " .. ((e.current and "diese Woche dran: " .. e.current.name) or (w.pick == "one" and pick) or "wieder annehmbar")
                    .. (EG.WeekStartedAt() and _G.date and (" (seit " .. _G.date("%d.%m. %H:%M", EG.WeekStartedAt()) .. ")") or "")
            elseif e.current then sub = "diese Woche: " .. e.current.name .. (e.currentFrom and (" (laut " .. e.currentFrom .. ")") or "")
            elseif st == nil then sub = "Stand unbekannt"
            elseif w.pick == "one" then sub = "diese Woche " .. pick
            else sub = "offen" end
            -- Fuer die Seite: Stand und Aufgabe in eigenen Zeilen, der Titel
            -- nicht doppelt ("Gefragt: Relikte" unter "Gefragt").
            local function Short(q)
                local pre = w.title .. ": "
                return (q.name:sub(1, #pre) == pre) and q.name:sub(#pre + 1) or q.name
            end
            local status = (st == "log" and "Im Questlog: " .. Short(a)) or (st == "done" and "Diese Woche erledigt")
                or (st == "wait" and "Erst mit einem Undermine-Real – du hast keinen")
                or (st == "new" and not e.current and sub) or (e.current and "Diese Woche dran: " .. Short(e.current) .. (e.currentFrom and (" (laut " .. e.currentFrom .. ")") or ""))
                or (st == nil and "Stand unbekannt") or (w.pick == "one" and ("Eine von " .. #e.quests .. " – welche, zeigt der Geber")) or "Offen"
            if w.cost then
                sub = sub .. " · " .. (e.have and (e.have .. " Real in der Tasche") or "Real: ?")
            end
            -- 1.1.0.3 (Spieler: "was man machen muss, PvE oder PvP, welche
            -- Dungeons diese Woche"): Art und Aufgabe der Quest dieser Woche.
            local todo = EG.WeekTodo(e)
            if w.kind or todo then sub = (w.kind and (w.kind .. " · ") or "") .. sub .. (todo and (" · " .. todo) or "") end
            local where = (e.who or "?") .. (e.place and (", " .. e.place) or "")
            local value = (st == "done" and "erledigt") or (st == "log" and "im Questlog") or (st == "new" and "wieder da")
                or (st == "wait" and "kein Real") or (st == "open" and "offen") or "?"
            out[#out + 1] = { key = "week:" .. wi, title = w.title, tag = w.kind, status = status, value = value,
                state = st and st == "done",
                task = (st == "wait" and "Einmal am Tag von jedem der 56 Dungeonbosse") or ((e.active or e.current) and todo) or ("Geber: " .. where),
                have = (w.cost and st ~= "done" and st ~= "wait") and ((e.have or "?") .. (e.have == 1 and " Real" or " Reals") .. " in der Tasche") or nil,
                name = w.title .. " – " .. (e.who or "?") .. (e.place and (", " .. e.place) or ""),
                sub = sub, color = (st == "done" and "success") or ((st == "log" or st == "new") and "accent") or ((st == nil or st == "wait") and "textMuted") or "textNormal",
                pulse = st == "new" or nil,
                week = e, why = w.note,
                go = (st == "wait" and { text = "Zu den Reals", fn = function() EG.cat, EG.sel = "reals", nil EG.Show() end })
                    or (st ~= "done" and e.map) and { text = (st == "log") and "Pfeil zur Quest" or "Pfeil zum Geber", fn = function()
                    local AT = WeintCodex.UIAttunements
                    local ids = {}
                    for _, q in ipairs(e.quests or {}) do ids[#ids + 1] = q.id end
                    if AT then AT.Guide({ giver = w.giver, name = (e.current and e.current.name) or w.title, ids = ids }) end
                end } or nil }
        end
        local WS = WeintCodex.WeeklyShare
        if WS then
            local on = WS.Sharing()
            out[#out + 1] = { key = "week:share", name = "Mit der Gilde teilen: " .. (on and "an" or "aus"),
                sub = "Wer den Geber anspricht, sagt der Gilde still, welche Quest diese Woche dran ist",
                color = on and "success" or "textMuted",
                why = "Gesendet wird nur an die Gilde: Geber, Quest-Nummer und das Ende der Woche – sonst nichts. Wer Codex hat, sieht danach hier die richtige Quest, ohne selbst hinzugehen.",
                go = { text = on and "Ausschalten" or "Einschalten", fn = function() WS.SetSharing(not on) EG.Show() end } }
        end
        return out
    elseif cat == "att" then
        -- 1.1.11.0: feine Schritte (AT.Steps) statt nur der Questkette; die
        -- Zugaenge beim Leveln in eigener Gruppe darunter.
        local AT, d = WeintCodex.UIAttunements, WeintCodex.AttunementData
        if not (AT and AT.Steps and d) then return out end
        local function AddAccess(a)
            local m = AT.Steps(a)
            local nxt = m.next
            out[#out + 1] = { key = "att:" .. a.id, name = a.name, sub = EG.AccessLine(m),
                leveling = a.leveling, value = m.done .. " von " .. m.total, prog = m.state ~= "unknown" and { m.done, m.total } or nil,
                color = (m.state == "done" and "success") or (m.state == "progress" and "accent")
                    or (m.state == "unknown" and "textMuted") or "textNormal",
                access = { att = a, model = m },
                go = (nxt and m.state ~= "done" and AT.CanGuideStep(nxt)) and
                    { text = "Pfeil zum Schritt", fn = function() AT.GuideStep(nxt) end } or nil }
        end
        for _, a in ipairs(d.list) do if not a.leveling then AddAccess(a) end end
        local lv = {}
        for _, a in ipairs(d.list) do if a.leveling then lv[#lv + 1] = a end end
        if #lv > 0 then
            out[#out + 1] = { header = true, name = "Beim Leveln" }
            for _, a in ipairs(lv) do AddAccess(a) end
        end
    elseif cat == "chars" then
        local AT, d = WeintCodex.UIAttunements, WeintCodex.AttunementData
        if not (AT and AT.Characters and d) then return out end
        for _, ch in ipairs(AT.Characters()) do
            local done, total, going = 0, 0, {}
            for _, a in ipairs(d.list) do
                local e = ch.att[a.id]
                if e then
                    total = total + 1
                    if e.s == "done" then done = done + 1
                    elseif (e.d or 0) > 0 and e.s ~= "unknown" then
                        going[#going + 1] = (a.short or a.name) .. " " .. e.d .. "/" .. (e.t or "?")
                    end
                end
            end
            out[#out + 1] = { status = done .. " von " .. total .. " Zugängen fertig" .. (ch.me and "" or (" · Stand " .. EG.Ago(ch.at))),
                task = #going > 0 and ("Angefangen: " .. table.concat(going, ", ")) or "Nichts angefangen",
                prog = total > 0 and { done, total } or nil, key = "char:" .. ch.key, name = EG.CharTitle(ch), sub = EG.CharLine(ch),
                color = (total > 0 and done == total and "success") or (ch.me and "accent") or "textNormal",
                char = ch }
        end
    elseif cat == "tier" then
        local t = EG.Tier()
        if t then
            for _, it in ipairs(t.items) do
                local color = (it.owned == true and "success") or (it.owned == nil and "textMuted") or "textNormal"
                local _, inst = EG.DropText(it.id)
                local did = inst and EG.LootDungeonId(inst.key)
                local nk = it.owned ~= true and EG.NeededKey(inst)
                local keyNote = ""
                if nk and EG.Owned(nk.item) ~= true then
                    keyNote = " · erst Schlüssel: " .. (ItemName(nk.item) or ("Gegenstand " .. nk.item))
                end
                out[#out + 1] = { key = "item:" .. it.id, item = it.id, name = ItemName(it.id) or ("Gegenstand " .. it.id),
                    sub = (it.owned == true and "hast du" or it.owned == false and "fehlt" or "Stand unbekannt")
                        .. " · " .. (it.drop or "Quelle unbekannt") .. keyNote, needKey = nk or nil,
                    color = color, tierItem = it, dungeonId = did or nil,
                    boss = it.drop and it.drop:match("^.- · (.+)$") or nil,
                    keyMissing = (nk and EG.Owned(nk.item) ~= true) and nk.item or nil,
                    go = (it.owned ~= true and inst) and { text = "Zur Beute", fn = function()
                        local LB = LootBook()
                        if LB and LB.Open then LB.Open(inst.key, it.id) end
                        local nav = WeintCodex.Navigation
                        if nav and nav.GoToTab then nav.GoToTab("beute") end
                    end } or nil }
            end
        end
    elseif cat == "dung" then
        for _, e in ipairs(EG.Dungeons()) do
            local d = e.dungeon
            local open = (e.counts.open or 0) + (e.counts.active or 0) + (e.counts.ready or 0)
            out[#out + 1] = { key = "dung:" .. d.id, name = EG.DungeonName(d),
                sub = "Stufe " .. (d.minLevel or "?") .. "–" .. (d.maxLevel or "?") .. " · " .. EG.QuestLine(e),
                color = (not e.known and "textMuted") or (open > 0 and "accent") or "success", entry = e,
                open = open, known = e.known, ready = e.counts.ready or 0,
                prog = (e.known and #e.quests > 0) and { e.counts.done or 0, #e.quests } or nil,
                go = { text = "Zum Dungeon", fn = function()
                    local DP = WeintCodex.DungeonPages
                    local nav = WeintCodex.Navigation
                    if nav and nav.GoToTab then nav.GoToTab("dungeons") end
                    if DP and DP.Select then DP.Select(d.id) end
                end } }
        end
    elseif cat == "reals" then
        local RL = WeintCodex.Reals
        if not RL then return out end
        for _, e in ipairs(RL.ByDungeon()) do
            local d = EG.DungeonById(e.id)
            local n = #e.bosses
            local sub
            if e.unknown > 0 then
                sub = n .. (n == 1 and " Boss" or " Bosse") .. " · heute: Stand unbekannt"
            elseif e.open == 0 then
                sub = "heute alle " .. n .. " besiegt"
            else
                sub = e.open .. " von " .. n .. " werfen heute noch einen"
            end
            out[#out + 1] = { key = "reals:" .. e.id, name = d and EG.DungeonName(d) or e.id, sub = sub,
                color = (e.unknown > 0 and "textMuted") or (e.open > 0 and "accent") or "success",
                open = e.open, unknown = e.unknown, prog = e.unknown == 0 and { e.done, n } or nil,
                reals = e, go = { text = "Zum Dungeon", fn = function() EG.GoDungeon(e.id) end } }
        end
        local wares = RL.Wares()
        if #wares > 0 then
            out[#out + 1] = { key = "reals:vendor", name = "Händler in Beutebucht",
                sub = #wares .. " Angebote · du hast " .. (RL.Count() and tostring(RL.Count()) or "?"),
                color = "textNormal", realsVendor = true }
        end
    elseif cat == "rep" then
        local BP = WeintCodex.BooksPage
        for _, e in ipairs(EG.Factions()) do
            local fid = e.fid
            out[#out + 1] = { key = "rep:" .. fid, name = e.name, rep = e,
                value = (BP and BP.StandingName(e.standing) or "?"), prog = e.total > 0 and e.standing and { e.reach, e.total } or nil,
                sub = (BP and BP.StandingName(e.standing) or "?") .. " · " .. e.reach .. " von " .. e.total .. " Belohnungen erreichbar",
                color = (e.reach > 0 and "success") or (e.standing and "textNormal") or "textMuted",
                go = { text = "Belohnungen", fn = function()
                    if BP then BP.cat, BP.repSel = "rep", fid end
                    local nav = WeintCodex.Navigation
                    if nav and nav.GoToTab then nav.GoToTab("buecher") end
                end } }
        end
    end
    return out
end

-- Detailbereich: die gewaehlte Zeile.
function EG.Inspector(line)
    if not line then
        local got = EG.AchievedRows()
        local blocks = { { type = "header", text = "Schon geschafft" } }
        if #got > 0 then blocks[2] = { type = "rows", rows = got }
        else blocks[2] = { type = "text", text = "Noch nichts, was der Bestand kennt – oder das Spiel antwortet gerade nicht." } end
        blocks[#blocks + 1] = { type = "header", text = "So liest du den Fahrplan" }
        blocks[#blocks + 1] = { type = "text", text = "Oben der Dungeon, in dem du am meisten auf einmal erledigst: gezählt, nicht bewertet. Darunter die Woche und die Meilensteine in der Reihenfolge, die in Classic üblich ist." }
        blocks[#blocks + 1] = { type = "text", text = "Dein Stand kommt aus dem Spiel. Ketten, Sets und Fundorte: wie in Classic oder von Spielern gesammelt." }
        return blocks
    end
    if line.access then return EG.AccessInspector(line) end
    if line.char then return EG.CharInspector(line) end
    local blocks = { { type = "header", text = line.title or line.short or line.name } }
    if line.why then blocks[#blocks + 1] = { type = "text", text = line.why } end
    if line.sub and line.kind then blocks[#blocks + 1] = { type = "text", text = line.sub } end
    if line.entry and line.entry.chain then
        local e = line.entry
        local items = {}
        for i, s in ipairs(e.chain) do
            local QH = WeintCodex.UIQuestHelper
            local d = QH and QH.Done and QH.Done(s.id)
            items[#items + 1] = { label = i .. ". " .. s.name,
                value = (d == true and "erledigt") or (e.st.next == s and "als Nächstes")
                    or (s.level and s.level > 0 and ("Stufe " .. s.level)) or "",
                labelColor = d == true and "textMuted" or (e.st.next == s and "textBright" or "textNormal"),
                valueColor = d == true and "green" or (e.st.next == s and "accent" or "textDim") }
        end
        blocks[#blocks + 1] = { type = "rows", rows = {
            { label = "Stand", value = STATE_TEXT[e.st.state] or "?" },
            { label = "Schritte", value = e.st.done .. " von " .. e.st.total },
        }}
        blocks[#blocks + 1] = { type = "list", title = "Die Kette", items = items }
    elseif line.t05 then
        local st = line.t05
        local AT = WeintCodex.UIAttunements
        local who
        if AT then who = select(4, AT.GiverPlace(st.giver)) end
        local rows = {
            { label = "Stand", value = (st.state == true and "erledigt") or (st.state == nil and "unbekannt") or "offen" },
            { label = "Stufe", value = st.level and tostring(st.level) or "?" },
            { label = "Geber", value = who or "unbekannt" },
        }
        blocks[#blocks + 1] = { type = "rows", rows = rows }
        if st.any then
            local items = {}
            for _, id in ipairs(st.ids) do items[#items + 1] = { label = EG.QuestTitle(id) } end
            blocks[#blocks + 1] = { type = "list", title = "Eine davon – je nachdem, was Bodley dir gibt", items = items }
        end
        if EG.T05_NOTES[st.ids[1]] then blocks[#blocks + 1] = { type = "text", text = EG.T05_NOTES[st.ids[1]] } end
    elseif line.week then
        local e = line.week
        blocks[#blocks + 1] = { type = "rows", rows = {
            { label = "Geber", value = e.who or "unbekannt" },
            { label = "Wo", value = e.place or "unbekannt" },
            { label = "Stufe", value = "60" },
            { label = "Art", value = (e.entry.kind == "PvP" and "PvP – Schlachtfeld oder Duelle") or (e.entry.kind == "PvE" and "PvE – Dungeons") or "unbekannt" },
        }}
        -- Ist bekannt, welche dran ist, steht nur sie da; die anderen als Namen.
        local only = e.active or e.current
        local rest = {}
        if e.vague then
            blocks[#blocks + 1] = { type = "text", text = "Für diese Woche ist die Reihe erledigt." }
        end
        for _, q in ipairs(e.quests) do if only and not e.vague and q ~= only then rest[#rest + 1] = q.name end end
        -- 1.1.34.0 (Spieler: "es werden irgendwie mehrere Weeklys angezeigt,
        -- aber ich finde nur eine"): ist offen, welche dran ist, stehen sie als
        -- Moeglichkeiten da - nicht jede fuer sich als "wieder annehmbar".
        local choice = not only and e.entry.pick == "one" and #e.quests > 1
        if choice then
            blocks[#blocks + 1] = { type = "text", text = WeintCodex.ColorText("textBright", "Nur eine davon gibt es diese Woche:")
                .. "\nSprich den Geber an, dann steht hier nur noch die richtige." }
            local plain = {}
            for _, q in ipairs(e.quests) do
                local pre = e.entry.title .. ": "
                local short = (q.name:sub(1, #pre) == pre) and q.name:sub(#pre + 1) or q.name
                local items = {}
                for _, t in ipairs(q.targets) do
                    local b = t.bosses[1]
                    local d = b and EG.DungeonById(b.dungeon)
                    items[#items + 1] = { label = b and b.boss or (ItemName(t.item) or ("Gegenstand " .. t.item)),
                        value = b and (d and EG.DungeonName(d) or b.dungeon) or "?" }
                end
                if #items > 0 then blocks[#blocks + 1] = { type = "list", title = short, items = items }
                else plain[#plain + 1] = short .. " – " .. (q.goal or "Ziel noch von niemandem gesammelt.") end
            end
            if #plain > 0 then blocks[#blocks + 1] = { type = "text", text = table.concat(plain, "\n") } end
        end
        for _, q in ipairs((choice or e.vague) and {} or only and { only } or e.quests) do
            local st = (q.state == "done" and "erledigt") or (q.state == "log" and "im Questlog") or (q.state == "open" and "offen")
                or (q.state == "new" and "neue ID – wieder annehmbar") or "?"
            if e.phase == "wait" then st = "erst mit einem Undermine-Real" end
            if q == e.current and q.state ~= "done" and q.state ~= "log" then st = "diese Woche dran" end
            local text = WeintCodex.ColorText((q == e.active or q == e.current) and "accent" or "textBright", q.name) .. " – " .. st
                .. "\n" .. (q.goal or "Ziel noch von niemandem gesammelt.")
            blocks[#blocks + 1] = { type = "text", text = text }
            if #q.targets > 0 then
                local items = {}
                for _, t in ipairs(q.targets) do
                    local b = t.bosses[1]
                    local d = b and EG.DungeonById(b.dungeon)
                    items[#items + 1] = { label = b and b.boss or (ItemName(t.item) or ("Gegenstand " .. t.item)),
                        value = b and (d and EG.DungeonName(d) or b.dungeon) or "?" }
                end
                blocks[#blocks + 1] = { type = "list", title = "Wohin", items = items }
            end
        end
        if #rest > 0 then
            blocks[#blocks + 1] = { type = "text", text = "In anderen Wochen: " .. table.concat(rest, ", ") .. "." }
        end
        blocks[#blocks + 1] = { type = "text", text = "Welche Quest diese Woche dran ist, merkt sich Codex, sobald du oder jemand aus der Gilde den Geber anspricht – bis zum Wochenreset. Erledigt oder im Questlog sagt das Spiel." }
    elseif line.keyState then
        local ks = line.keyState
        blocks[#blocks + 1] = { type = "rows", rows = {
            { label = "Schlüssel", value = (ks.owned == true and "hast du") or (ks.owned == false and "fehlt") or "unbekannt" },
            { label = "Quests", value = ks.total > 0 and ((ks.known and ks.done or "?") .. " von " .. ks.total) or "keine" },
        }}
        if ks.ids and #ks.ids > 0 then
            local items = {}
            local ql = _G.C_QuestLog
            for i, id in ipairs(ks.ids) do
                local d = ql and Ask(ql.IsQuestFlaggedCompleted, id)
                items[#items + 1] = { label = i .. ". " .. EG.QuestTitle(id),
                    value = (d == true and "erledigt") or (ks.next == id and "als Nächstes") or (d == nil and "?") or "",
                    labelColor = d == true and "textMuted" or "textNormal",
                    valueColor = d == true and "green" or (ks.next == id and "accent" or "textDim") }
            end
            blocks[#blocks + 1] = { type = "list", title = "Der Weg zum Schlüssel", items = items }
        end
    elseif line.tierItem then
        local t = EG.Tier()
        blocks[#blocks + 1] = { type = "rows", rows = {
            { label = "Set", value = t and t.name or "?" },
            { label = "Stand", value = line.tierItem.owned == true and "hast du" or line.tierItem.owned == false and "fehlt" or "unbekannt" },
            { label = "Fällt bei", value = line.tierItem.drop or "unbekannt" },
        }}
        if line.needKey then
            blocks[#blocks + 1] = { type = "text", text = "Der Dungeon braucht einen Schlüssel: " .. (ItemName(line.needKey.item) or ("Gegenstand " .. line.needKey.item))
                .. (EG.Owned(line.needKey.item) == true and " – hast du." or " – fehlt dir. Den Weg dahin zeigt der „Fahrplan“.") }
        end
    elseif line.reals then
        local e = line.reals
        local d = EG.DungeonById(e.id)
        local names = {}
        for _, b in ipairs(d and d.bosses or {}) do names[b.id] = b.name end
        local items = {}
        for _, b in ipairs(e.bosses) do
            items[#items + 1] = { label = names[b.boss] or b.boss,
                value = (b.today == true and "heute besiegt") or (b.today == false and "wirft heute einen") or "?",
                labelColor = b.today == true and "textMuted" or "textNormal",
                valueColor = (b.today == true and "green") or (b.today == false and "accent") or "textDim" }
        end
        blocks[#blocks + 1] = { type = "list", title = "Bosse", items = items }
        local seen, listed = 0, 0
        for _, b in ipairs(e.bosses) do
            if b.seen then seen = seen + 1 end
            if b.listed then listed = listed + 1 end
        end
        blocks[#blocks + 1] = { type = "text", text = "Welche Bosse einen werfen: von Spielern gesammelt"
            .. (seen > 0 and ("; bei " .. seen .. " von dir gesehen") or "")
            .. (listed < #e.bosses and ("; " .. (#e.bosses - listed) .. " nur von dir gesehen") or "")
            .. ". „Heute besiegt“ zählt je Charakter bis zum täglichen Neustart." }
    elseif line.realsVendor then
        local RL = WeintCodex.Reals
        local items = {}
        for _, w in ipairs(RL and RL.Wares() or {}) do
            items[#items + 1] = { label = ItemName(w.item) or ("lädt … (" .. w.item .. ")"),
                value = w.cost and (w.cost .. (w.read and "" or " ~")) or "?",
                valueColor = w.read and "accent" or "textDim" }
        end
        local count = RL and RL.Count()
        blocks[#blocks + 1] = { type = "rows", rows = {
            { label = "Wo", value = "Pix Xizzix, Beutebucht" },
            { label = "Du hast", value = count and tostring(count) or "unbekannt" },
        }}
        blocks[#blocks + 1] = { type = "list", title = "Angebote (Preis in Reals)", items = items }
        blocks[#blocks + 1] = { type = "text", text = "„~“: von Spielern gesammelt. Ohne „~“: so beim Händler gelesen – sprich einmal mit ihm, dann stimmen alle." }
    elseif line.entry and line.entry.quests then
        local items = {}
        for _, q in ipairs(line.entry.quests) do
            local J = WeintCodex.DungeonJournal
            local DP = WeintCodex.DungeonPages
            local s = DP and DP.QuestState and DP.QuestState(q)
            local name = (J and J.QuestName and J.QuestName(q.id)) or q.name or ("Quest " .. tostring(q.id))
            items[#items + 1] = { label = name, value = s and QUEST_TEXT[s] or "?",
                labelColor = s == "done" and "textMuted" or "textNormal",
                valueColor = (s == "done" and "green") or (s == "ready" and "accent") or "textDim" }
        end
        blocks[#blocks + 1] = { type = "list", title = "Quests", items = items }
    end
    if line.rep then
        local e, BP = line.rep, WeintCodex.BooksPage
        blocks[#blocks + 1] = { type = "rows", rows = {
            { label = "Dein Ruf", value = BP and BP.StandingName(e.standing) or "?" },
            { label = "Belohnungen", value = (e.standing and e.reach or "?") .. " von " .. e.total .. " erreicht" },
        }}
    end
    if line.go then
        blocks[#blocks + 1] = { type = "button", label = line.go.text, style = "primary", onClick = line.go.fn }
    end
    return blocks
end

-- 1.1.11.0: ein Zugang als Ablauf (Kaesten je Quest, Schritte darin).
EG.ACCESS_STATE = { done = "fertig", progress = "angefangen", open = "offen", unknown = "Stand unbekannt" }
function EG.AccessInspector(line)
    local AT = WeintCodex.UIAttunements
    local a, m = line.access.att, line.access.model
    local blocks = { { type = "header", text = a.name } }
    if a.use then blocks[#blocks + 1] = { type = "text", text = a.use } end
    blocks[#blocks + 1] = { type = "rows", rows = {
        { label = "Stand", value = EG.ACCESS_STATE[m.state] or "?" },
        { label = "Schritte", value = m.done .. " von " .. m.total },
    }}
    if m.next and m.state ~= "done" then
        blocks[#blocks + 1] = { type = "text", text = WeintCodex.ColorText("accent", "Als Nächstes: ") .. AT.StepLine(m.next) }
        if AT.CanGuideStep(m.next) then
            blocks[#blocks + 1] = { type = "button", label = "Questpfeil zum nächsten Schritt", style = "primary",
                onClick = function() AT.GuideStep(m.next) end }
        end
    end
    blocks[#blocks + 1] = { type = "header", text = "Der Weg" }
    blocks[#blocks + 1] = { type = "custom", create = function(parent, width) return AT.FlowWidget(parent, width, m) end }
    blocks[#blocks + 1] = { type = "text", text = "Klick auf einen Schritt: Questpfeil dorthin. Erledigt und im Questlog sagt das Spiel; Schritte und Orte stammen aus der Questdatenbank (von Spielern gesammelt)." }
    return blocks
end

function EG.CharInspector(line)
    local AT, d = WeintCodex.UIAttunements, WeintCodex.AttunementData
    local ch = line.char
    local blocks = { { type = "header", text = (ch.name or "?") .. (ch.realm and (" – " .. ch.realm) or "") } }
    blocks[#blocks + 1] = { type = "rows", rows = {
        { label = "Stufe", value = ch.level and tostring(ch.level) or "unbekannt" },
        { label = "Fraktion", value = (ch.faction == "Alliance" and "Allianz") or (ch.faction == "Horde" and "Horde") or "unbekannt" },
        { label = "Stand vom", value = ch.me and "jetzt" or EG.Ago(ch.at) },
    }}
    local items = {}
    for _, a in ipairs(d and d.list or {}) do
        local e = ch.att[a.id]
        local cell = (e and e.s == "done" and "fertig") or (e and e.s == "unknown" and "unbekannt")
            or (e and (e.d or 0) > 0 and (e.d .. " von " .. (e.t or "?"))) or (e and "offen") or "nie gesehen"
        items[#items + 1] = { label = a.name .. (a.leveling and " (Leveln)" or ""), value = cell,
            labelColor = (e and e.s == "done") and "textMuted" or "textNormal",
            valueColor = (e and e.s == "done" and "green") or ((e and (e.d or 0) > 0) and "accent") or "textDim" }
    end
    blocks[#blocks + 1] = { type = "list", title = "Zugänge", items = items }
    if ch.me then
        blocks[#blocks + 1] = { type = "text", text = "Dein Stand kommt jetzt aus dem Spiel. Die anderen Charaktere zeigen den Stand vom letzten Einloggen – gespeichert nur bei dir, nichts wird gesendet." }
    else
        blocks[#blocks + 1] = { type = "text", text = "Stand vom letzten Einloggen dieses Charakters. Er wird neu gelesen, sobald du mit ihm spielst." }
        blocks[#blocks + 1] = { type = "button", label = "Aus der Liste nehmen", onClick = function()
            if AT and AT.Forget(ch.key) then EG.sel = nil EG.Show() end
        end }
    end
    return blocks
end

-- 1.1.0.3: abgegebene Wochenquest merken (bis zum Ende dieser Woche).
do
    local ev = CreateFrame("Frame")
    pcall(ev.RegisterEvent, ev, "QUEST_TURNED_IN")
    -- 1.1.11.0: Stand der Zugaenge je Charakter merken (nur lokal).
    pcall(ev.RegisterEvent, ev, "PLAYER_LOGIN")
    pcall(ev.RegisterEvent, ev, "PLAYER_LEVEL_UP")
    local pending = false
    function EG.SnapshotSoon(delay)
        local AT = WeintCodex.UIAttunements
        if not (AT and AT.Snapshot) or pending then return end
        local t = _G.C_Timer
        if not (t and t.After) then pcall(AT.Snapshot) return end
        pending = true
        t.After(delay or 2, function() pending = false pcall(AT.Snapshot) end)
    end
    -- 1.1.34.0: angenommen, abgebrochen, abgegeben - die offene Seite zeigt
    -- es gleich, nicht erst beim naechsten Oeffnen.
    pcall(ev.RegisterEvent, ev, "QUEST_ACCEPTED")
    pcall(ev.RegisterEvent, ev, "QUEST_REMOVED")
    local drawing = false
    function EG.RedrawSoon()
        local t = _G.C_Timer
        if drawing or not (t and t.After and EG.IsOpen()) then return end
        drawing = true
        t.After(0.5, function()
            drawing = false
            if EG.IsOpen() then EG.Show(true) end
        end)
    end
    ev:SetScript("OnEvent", function(_, event, qid)
        if event:sub(1, 6) == "QUEST_" then EG.RedrawSoon() end
        if event == "QUEST_ACCEPTED" or event == "QUEST_REMOVED" then return end
        if event == "PLAYER_LOGIN" then EG.SnapshotSoon(8) return end
        if event == "PLAYER_LEVEL_UP" then EG.SnapshotSoon(2) return end
        qid = Plain(qid)
        if type(qid) == "number" and EG.IsWeeklyId(qid) then EG.NoteWeekDone(qid) end
        EG.SnapshotSoon(2)
    end)
    EG.turnInEvents = ev
end

-- Wochenquests, die nach dem Neustart wieder annehmbar sind (Titel).
function EG.RenewedWeeklies()
    local out = {}
    local ok, list = pcall(EG.Weeklies)
    for _, e in ipairs(ok and list or {}) do
        if e.phase == "new" then out[#out + 1] = e.entry.title end
    end
    return out
end
