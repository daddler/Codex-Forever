--------------------------------------------------
-- WeintCodex :: Oberflaeche - mehr ueber Spieler im Tooltip (1.1.31.0)
--------------------------------------------------
-- Wunsch: "direkt ueber einen Spieler mit der Maus gehen und da ein bisschen
-- mehr sehen. Ilvl etc. Gearscore erstmal nicht." Zeilen unter dem
-- Tooltip eines Spielers, jede einzeln abschaltbar:
--
--   Gegenstandsstufe    C_PaperDollInfo.GetInspectItemLevel (der Durchschnitt
--                       des Spiels). Schweigt der Client, der Durchschnitt der
--                       angelegten Teile - mit "~", weil anders gerechnet.
--   Spezialisierung     (1.1.32.0, Wunsch: "neben der Skillung welchen Specc")
--                       der Baum mit den meisten Punkten: Symbol, Name, Rolle
--                       des Baums (data/specs.lua). Gleichstand: beide Namen,
--                       keine Rolle. "Wilder Kampf" traegt keine (Katze oder
--                       Baer entscheidet die Gestalt).
--   Talente             die Verteilung "5/6/40", aus derselben Quelle wie das
--                       Betrachten-Fenster des Spiels (C_Traits,
--                       INSPECT_TRAIT_CONFIG_ID).
--   Verzauberungen      nur auf der Hoechststufe: wie viele Plaetze ohne.
--                       Ein Platz, den der Client nicht nennt: keine Zeile.
--
-- WIE DAS SPIEL ES HERGIBT: nur ueber "Betrachten" (NotifyInspect ->
-- INSPECT_READY), nur in der Naehe, nur einer gleichzeitig - fuer ALLE Addons
-- und das Fenster des Spiels zusammen. Deshalb:
--   * gefragt wird erst, wenn die Maus kurz stehen bleibt (PT.DELAY);
--   * nie im Kampf, nie bei offenem Betrachten-Fenster, nie kurz nachdem
--     jemand anders gefragt hat (PT.YIELD, gemerkt ueber NotifyInspect);
--   * gemerkt je Spieler fuer PT.TTL Sekunden, nur bis zum Ausloggen;
--   * ClearInspectPlayer ruft diese Datei nie - das leerte ein Fenster, das
--     gerade aufgeht.
-- Zu weit weg, keine Antwort: steht so da. Nie eine 0, nie geraten.
--
-- Auch ohne Hauptschalter der Oberflaeche: der Tooltip des Spiels bekommt nur
-- Zeilen dazu. GEMESSEN IM SPIEL: noch nicht.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIPlayerTip = {}

local PT = WeintCodex.UIPlayerTip
local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors

PT.DELAY   = 0.25    -- so lange muss die Maus auf dem Spieler bleiben
PT.WAIT    = 2       -- so lange auf die Antwort warten
PT.YIELD   = 3       -- Abstand zu Fragen anderer (Addons, Fenster des Spiels)
PT.REREAD  = 0.6     -- noch einmal lesen: Gegenstaende laden nach
PT.TTL     = 300     -- danach neu fragen (der alte Wert steht solange da)
PT.RETRY   = 10      -- nach keiner Antwort
PT.MAX     = 300     -- gemerkte Spieler

PT.LABEL = { ilvl = "Gegenstandsstufe", spec = "Spezialisierung", talents = "Talente", enchants = "Verzauberungen" }

-- Vorgaben: gespeichert unter "general" wie der uebrige Tooltip.
for k, v in pairs({ tipIlvl = true, tipTalents = true, tipEnchants = true }) do
    WeintCodex.UITooltip.DEFAULTS[k] = v
end
local function Opt(k) return K.Get("general", k) ~= false end
function PT.Any() return Opt("tipIlvl") or Opt("tipTalents") or Opt("tipEnchants") end

local cache = {}     -- [GUID] = { at, ilvl, approx, tree, points, missing, failed }
local count = 0
PT.cache = cache
PT.stats = { asked = 0, ready = 0, timeout = 0, yielded = 0 }

local shown = { guid = false, idx = {} }     -- was der Tooltip gerade zeigt
local asking, askedAt = false, -1e9
local foreignAt, notifyNo, mine = -1e9, 0, false
local waiting = false                        -- laeuft schon ein Zeitgeber?

local function Now() return (_G.GetTime and _G.GetTime()) or 0 end
local function Later(sec, fn) if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(sec, fn) end end
-- Ein Wert des Clients oder nil (Fehler, geheim, Funktion fehlt).
local function Ask(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    if not ok then return nil end
    return K.Plain(v)
end

local function Entry(guid)
    local r = cache[guid]
    if not r then
        if count >= PT.MAX then wipe(cache) count = 0 end
        r = { at = false }
        cache[guid], count = r, count + 1
    end
    return r
end

--------------------------------------------------
-- Lesen
--------------------------------------------------

-- "58,3", glatte Zahlen ohne Komma.
function PT.Number(v)
    return (string.format("%.1f", v):gsub("%.0$", ""):gsub("%.", ","))
end

PT.ROLE = { tank = "Tank", healer = "Heiler", dps = "Schaden" }

local function ClassOf(unit)
    if not _G.UnitClass then return nil end
    local ok, _, token = pcall(_G.UnitClass, unit)
    token = ok and K.Plain(token) or nil
    return type(token) == "string" and token or nil
end

-- Spezialisierung einer Talentkonfiguration: "Schutz · Tank" mit Symbol, und
-- die Punkte "5/6/40". Keine Antwort oder noch kein Punkt: nil.
-- `class` nennt die Rolle und den Namen, wenn der Client keinen hat.
local function ByOrder(a, b) return a.order < b.order end
function PT.Trees(config, class)
    local tr = _G.C_Traits
    if type(tr) ~= "table" or type(config) ~= "number" then return nil end
    local info = Ask(tr.GetConfigInfo, config)
    local tree = type(info) == "table" and type(info.treeIDs) == "table" and K.Plain(info.treeIDs[1])
    if type(tree) ~= "number" then return nil end
    local display = Ask(tr.GetGroupDisplayInfoByTreeID, tree)
    if type(display) ~= "table" then return nil end
    local list, ids = {}, {}
    for _, d in ipairs(display) do
        local id, name, order = K.Plain(d.groupID), K.Plain(d.displayName), K.Plain(d.orderIndex)
        if type(id) ~= "number" then return nil end
        list[#list + 1] = { id = id, name = type(name) == "string" and name ~= "" and name or nil, icon = K.Plain(d.icon), order = type(order) == "number" and order or #list }
    end
    if #list == 0 then return nil end
    table.sort(list, ByOrder)
    for i, t in ipairs(list) do ids[i] = t.id end
    local groups = Ask(tr.GetGroupCurrencyInfo, config, ids)
    if type(groups) ~= "table" then return nil end
    local spent = {}
    for _, g in ipairs(groups) do
        local id = K.Plain(g.traitNodeGroupID)
        local cur = type(g.currencyInfos) == "table" and g.currencyInfos[1]
        local n = type(cur) == "table" and K.Plain(cur.spent)
        if type(id) == "number" and type(n) == "number" then spent[id] = n end
    end
    local best, second, bestN, sum, parts = nil, nil, -1, 0, {}
    local Specs = WeintCodex.Specs
    -- 1.1.32.2 (Bild eines Spielers: "Feingefühl gibt es nicht in WoW"): der
    -- Client nennt Baeume, wie sie nie hiessen; unser Name geht dann vor.
    local names = {}
    for i, t in ipairs(list) do names[i] = t.name end
    local specs = Specs.Match(class, names, #list)
    for i, t in ipairs(list) do
        -- Einen Baum, den der Client nicht nennt, zeigt sein eigenes Fenster
        -- als 0. Nennt er KEINEN, ist nichts bekannt (sum bleibt 0 -> nil).
        local n = spent[t.id] or 0
        parts[i], sum = tostring(n), sum + n
        t.spec = specs[i]
        t.name = Specs.Label(t.spec, t.name)
        if n > bestN then best, second, bestN = t, nil, n
        elseif n == bestN then second = second or t end
    end
    if sum <= 0 then return nil end
    local points = table.concat(parts, "/")
    if not best.name then return nil, points end
    if second then return second.name and (best.name .. " / " .. second.name) or nil, points end
    local role = best.spec and PT.ROLE[best.spec.role]
    local icon = type(best.icon) == "number" and best.icon > 0 and ("|T" .. best.icon .. ":14:14:0:0:64:64:5:59:5:59|t ") or ""
    return icon .. best.name .. (role and (" · " .. role) or ""), points
end

local function InspectConfig()
    local tr = _G.C_Traits
    if type(tr) ~= "table" then return nil end
    if tr.HasValidInspectData and Ask(tr.HasValidInspectData) ~= true then return nil end
    local c = _G.Constants and _G.Constants.TraitConsts
    return type(c) == "table" and c.INSPECT_TRAIT_CONFIG_ID or nil
end

-- Plaetze ohne Verzauberung: Zahl, oder nil (nicht Hoechststufe, oder ein
-- Platz blieb unbekannt - dann waere jede Zahl geraten).
function PT.Missing(unit)
    local EN = WeintCodex.UIEnchants
    if not (EN and EN.SLOTS and EN.Kinds) then return nil end
    local level = Ask(_G.UnitLevel, unit)
    if type(level) ~= "number" or level < EN.MAX_LEVEL then return nil end
    local kinds = EN.Kinds()
    if not kinds then return nil end
    local n, seen = 0, 0
    for _, s in ipairs(EN.SLOTS) do
        local id = Ask(_G.GetInventorySlotInfo, s[1])
        if type(id) ~= "number" then return nil end
        local link = Ask(_G.GetInventoryItemLink, unit, id)
        if type(link) == "string" then
            seen = seen + 1
            local applies = EN.Applies(s, link, kinds)
            if applies == nil then return nil end
            if applies then
                local has = EN.HasEnchant(link)
                if has == nil then return nil end
                if not has then n = n + 1 end
            end
        elseif type(Ask(_G.GetInventoryItemID, unit, id)) == "number" then
            return nil     -- da liegt etwas, der Link fehlt noch
        end
    end
    if seen == 0 then return nil end
    return n
end

-- true, wenn der Client irgendetwas gesagt hat.
function PT.Read(unit, r)
    local pd, any = _G.C_PaperDollInfo, false
    local v = type(pd) == "table" and Ask(pd.GetInspectItemLevel, unit) or nil
    if type(v) == "number" and v > 0 then
        r.ilvl, r.approx, any = v, false, true
    else
        local GC = WeintCodex.GroupCheck
        v = GC and GC.ItemLevelOf and GC.ItemLevelOf(unit) or nil
        if v then r.ilvl, r.approx, any = v, true, true end
    end
    local tree, points = PT.Trees(InspectConfig(), ClassOf(unit))
    if points then r.tree, r.points, any = tree, points, true end
    local missing = PT.Missing(unit)
    if missing then r.missing, any = missing, true end
    if any then r.at, r.failed = Now(), false end
    return any
end

function PT.ReadOwn(r)
    local CI = WeintCodex.UICharItemLevel
    r.ilvl, r.approx = CI and CI.Average and CI.Average() or nil, false
    local ct = _G.C_ClassTalents
    r.tree, r.points = PT.Trees(type(ct) == "table" and Ask(ct.GetActiveConfigID) or nil, ClassOf("player"))
    r.missing = PT.Missing("player")
    r.at, r.failed = Now(), false
end

--------------------------------------------------
-- Zeigen
--------------------------------------------------

-- Eine Zeile schreiben - oder ihre rechte Seite aendern, wenn sie in diesem
-- Aufbau des Tooltips schon steht (die Antwort kommt spaeter als die Zeile).
local function Put(tt, key, value, color)
    local c = C[color or "textBright"] or C.textBright
    local i = shown.idx[key]
    if i then
        local name = tt.GetName and tt:GetName()
        local left  = type(name) == "string" and _G[name .. "TextLeft" .. i]
        local right = type(name) == "string" and _G[name .. "TextRight" .. i]
        if left and right and K.Plain(left:GetText()) == PT.LABEL[key] then
            right:SetText(value)
            right:SetTextColor(c[1], c[2], c[3])
            return
        end
    end
    local m = C.textMuted
    tt:AddDoubleLine(PT.LABEL[key], value, m[1], m[2], m[3], c[1], c[2], c[3])
    local n = tt.NumLines and K.Plain(tt:NumLines())
    shown.idx[key] = type(n) == "number" and n or nil
end

function PT.Paint(tt, r)
    if Opt("tipIlvl") and r.ilvl then
        Put(tt, "ilvl", (r.approx and "~" or "") .. PT.Number(r.ilvl))
    elseif Opt("tipIlvl") and r.at then
        -- Der Client nannte Talente, aber keine Stufe.
        Put(tt, "ilvl", "unbekannt", "textDim")
    end
    if Opt("tipTalents") and r.points then
        if r.tree then Put(tt, "spec", r.tree) end
        Put(tt, "talents", r.points, "textNormal")
    end
    if Opt("tipEnchants") and r.missing then
        if r.missing == 0 then Put(tt, "enchants", "vollständig", "textNormal")
        else Put(tt, "enchants", r.missing == 1 and "1 Platz ohne" or (r.missing .. " Plätze ohne"), "warning") end
    end
end

-- Wen zeigt der Tooltip? guid, unit - oder nil.
local function Who(tt)
    if not (tt and tt.GetUnit) then return nil end
    local ok, _, unit = pcall(tt.GetUnit, tt)
    unit = ok and K.Plain(unit) or nil
    if type(unit) ~= "string" then return nil end
    if Ask(_G.UnitIsPlayer, unit) ~= true then return nil end
    local guid = Ask(_G.UnitGUID, unit)
    if type(guid) ~= "string" then return nil end
    return guid, unit
end
local function Visible(tt) return tt and tt.IsShown and K.Bool(tt:IsShown(), false) end

--------------------------------------------------
-- Fragen
--------------------------------------------------

local function WindowOpen()
    local f = _G.InspectFrame
    if type(f) == "table" and f.IsShown and K.Bool(f:IsShown(), false) then return true end
    -- Die Talente eines anderen liest das Spiel aus derselben Antwort.
    local p = _G.PlayerSpellsFrame
    return type(p) == "table" and p.IsShown and p.IsInspecting and K.Bool(p:IsShown(), false)
        and Ask(p.IsInspecting, p) == true or false
end

-- true, "far", oder nil (gerade nicht / gar nicht).
function PT.Can(unit)
    -- CheckInteractDistance ist im Kampf geschuetzt: erst der Kampf.
    if K.InCombat() or WindowOpen() or not _G.NotifyInspect or not _G.CanInspect then return nil end
    if Ask(_G.UnitIsUnit, unit, "player") == true then return nil end
    if Ask(_G.UnitCanAttack, "player", unit) == true then return nil end
    if _G.UnitIsVisible and Ask(_G.UnitIsVisible, unit) == false then return "far" end
    if _G.CheckInteractDistance and Ask(_G.CheckInteractDistance, unit, 1) == false then return "far" end
    -- Das zweite false: das Spiel soll keine Fehlermeldung zeigen.
    if Ask(_G.CanInspect, unit, false) ~= true then return nil end
    return true
end

local function Stale(r)
    if not r or not r.at then return not (r and r.failed) or Now() - r.failed > PT.RETRY end
    return Now() - r.at > PT.TTL
end

local Try
local function Schedule(sec)
    if waiting then return end
    waiting = true
    Later(sec, Try)
end

local function Timeout()
    if not asking or Now() - askedAt < PT.WAIT - 0.05 then return end
    PT.stats.timeout = PT.stats.timeout + 1
    local r = Entry(asking)
    if not r.at then r.failed = Now() end
    local guid = asking
    asking = false
    PT.Update(guid)
end

Try = function()
    waiting = false
    local tt = _G.GameTooltip
    if not (PT.Any() and Visible(tt)) then return end
    local guid, unit = Who(tt)
    if not guid or guid ~= shown.guid or guid == asking or not Stale(cache[guid]) then return end
    if asking and Now() - askedAt < PT.WAIT then return Schedule(0.5) end
    if Now() - foreignAt < PT.YIELD then
        PT.stats.yielded = PT.stats.yielded + 1
        return Schedule(0.5)
    end
    if PT.Can(unit) ~= true then return end
    asking, askedAt = guid, Now()
    PT.stats.asked = PT.stats.asked + 1
    mine = true
    pcall(_G.NotifyInspect, unit)
    mine = false
    Later(PT.WAIT, Timeout)
end
PT.Try = Try

-- Jede Frage im Spiel geht hier durch (nur gemerkt, nichts geaendert).
function PT.OnNotify()
    notifyNo = notifyNo + 1
    if not mine then foreignAt = Now() end
end

local function UnitOf(guid)
    local g, unit = Who(_G.GameTooltip)
    if g == guid then return unit end
    unit = Ask(_G.UnitTokenFromGUID, guid)
    if type(unit) == "string" and Ask(_G.UnitGUID, unit) == guid then return unit end
    return nil
end

-- Antwort - auch auf Fragen anderer: was ohnehin da ist, wird gemerkt.
function PT.OnReady(guid)
    guid = K.Plain(guid)
    if type(guid) ~= "string" then return end
    local own = guid == asking
    if own then asking = false end
    if not PT.Any() then return end
    local unit = UnitOf(guid)
    if not unit or Ask(_G.UnitIsUnit, unit, "player") == true then return end
    PT.stats.ready = PT.stats.ready + 1
    local r = Entry(guid)
    if not PT.Read(unit, r) and own and not r.at then r.failed = Now() end
    PT.Update(guid)
    -- Noch nicht geladene Gegenstaende: einmal nachlesen, solange niemand
    -- inzwischen nach jemand anderem gefragt hat.
    local no = notifyNo
    Later(PT.REREAD, function()
        if no ~= notifyNo or K.InCombat() then return end
        local u = UnitOf(guid)
        if u and PT.Read(u, r) then PT.Update(guid) end
    end)
end

-- Der Tooltip steht noch auf diesem Spieler: Zeilen nachtragen.
function PT.Update(guid)
    local tt = _G.GameTooltip
    if shown.guid ~= guid or not Visible(tt) or Who(tt) ~= guid then return end
    local r = cache[guid]
    if not r then return end
    if r.at then
        PT.Paint(tt, r)
    elseif r.failed and Opt("tipIlvl") then
        Put(tt, "ilvl", "keine Antwort", "textDim")
    end
    tt:Show()
end

--------------------------------------------------
-- Der Tooltip des Spiels wurde aufgebaut
--------------------------------------------------

local own = { at = false }
function PT.OnUnit(tt)
    if tt ~= _G.GameTooltip then return end
    shown.guid = false
    wipe(shown.idx)
    if not PT.Any() then return end
    local guid, unit = Who(tt)
    if not guid then return end
    shown.guid = guid
    if Ask(_G.UnitIsUnit, unit, "player") == true then
        -- Der Rahmen baut den Tooltip mehrmals je Sekunde neu auf.
        if not own.at or Now() - own.at > 2 then PT.ReadOwn(own) end
        PT.Paint(tt, own)
        return
    end
    local r = cache[guid]
    if r and r.at then PT.Paint(tt, r) end
    if guid == asking or Stale(r) then
        local can = guid == asking or PT.Can(unit)
        if not (r and r.at) and Opt("tipIlvl") then
            if can == true then Put(tt, "ilvl", "…", "textDim")
            elseif can == "far" then Put(tt, "ilvl", "zu weit weg", "textDim") end
        end
        if can == true and guid ~= asking then Schedule(PT.DELAY) end
    elseif r and r.failed and not r.at and Opt("tipIlvl") then
        Put(tt, "ilvl", "keine Antwort", "textDim")
    end
end

--------------------------------------------------
-- Start
--------------------------------------------------

function PT.Enable()
    if PT.enabled then return end
    PT.enabled = true
    local onUnit = K.Measured("Tooltip: Spieler", PT.OnUnit)
    local tdp, e = _G.TooltipDataProcessor, _G.Enum and _G.Enum.TooltipDataType
    if tdp and tdp.AddTooltipPostCall and e and e.Unit then
        pcall(tdp.AddTooltipPostCall, e.Unit, onUnit)
    elseif _G.GameTooltip and _G.GameTooltip.HookScript then
        _G.GameTooltip:HookScript("OnTooltipSetUnit", onUnit)
    end
    if _G.hooksecurefunc and _G.NotifyInspect then pcall(_G.hooksecurefunc, "NotifyInspect", PT.OnNotify) end
    local ev = CreateFrame("Frame")
    pcall(ev.RegisterEvent, ev, "INSPECT_READY")
    ev:SetScript("OnEvent", K.Measured("Tooltip: Spieler", function(_, _, guid) PT.OnReady(guid) end))
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function() PT.Enable() end)

-- /wcui speicher: interne Tabellen dieser Datei.
WeintCodex.Hold("ui/playertip.lua", function() return { cache = cache, shown = shown, own = own } end)

-- Fuer den Prueflauf.
function PT.State() return asking, shown, waiting end
function PT.Reset()
    wipe(cache) wipe(shown.idx)
    count, shown.guid, asking, askedAt, foreignAt, waiting, own.at = 0, false, false, -1e9, -1e9, false, false
end
