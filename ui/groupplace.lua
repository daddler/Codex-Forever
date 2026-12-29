--------------------------------------------------
-- WeintCodex :: Oberflaeche - Platz der Symbole auf den Gruppenrahmen (1.1.43.0)
--------------------------------------------------
-- Wunsch (Heilerin): "wenn man die HoTs etc., also die Symbole auf den
-- Namen, nach seinen Wuenschen platzieren koennte - Drag & Drop mit
-- Vorschaubild". Hier steht nur, WO ein Symbol sitzt und wie gross es ist;
-- die Rahmen (ui/groupframes.lua), die Beispielgruppe und der Editor
-- (ui/groupdesigner.lua) fragen alle GP.Rect. Was der Editor zeigt, ist
-- damit das, was im Rahmen steht.
--
-- DER PLATZ ist ein Anteil des freien Wegs, nicht Bildpunkte: x = 0 heisst
-- linker Rand, 1 rechter Rand, 0.5 Mitte - das Symbol liegt bei jeder
-- Rahmengroesse ganz im Rahmen (Gruppe 120 x 40, Schlachtzug 88 x 40).
-- Ohne eigenen Platz gilt, was immer galt (hotNPos, Reihen unten): niemandes
-- Rahmen aendert sich, solange nichts gezogen wird.
--
-- JE KLASSE: HoT-Felder haengen am Zauber, und Zauber an der Klasse - Druide
-- und Priester im selben Profil teilen sich sonst die Felder. Die Schluessel
-- tragen deshalb die Klasse ("hot1_DRUID"); fehlt er, gilt der alte ohne.
--------------------------------------------------

local K = WeintCodex.UIKit
local KEY = "groupframes"

WeintCodex.UIGroupPlace = {}
local GP = WeintCodex.UIGroupPlace

GP.HOTS = 8                      -- vier bis 1.1.42.0
GP.SIZE_MIN, GP.SIZE_MAX = 8, 28
GP.INSET = 2                     -- Abstand vom Rand an den alten Plaetzen

-- Alles ausser den HoT-Feldern. on = Schalter, size = Schluessel der
-- Groesse, def = Groesse ohne Eintrag, max = Schluessel der Anzahl.
GP.FIXED = {
    buffs   = { label = "Buffs",            on = "buffs",           size = "buffSize",   def = 14, max = "buffMax" },
    debuffs = { label = "Debuffs",          on = "debuffs",         size = "debuffSize", def = 16, max = "debuffMax" },
    role    = { label = "Rolle",            on = "roleIcon",        size = "roleSize",   def = 15 },
    leader  = { label = "Krone",            on = "leaderIcon",      size = "leaderSize", def = 15 },
    mark    = { label = "Markierung",       on = "raidMark",        size = "markSize",   def = 14 },
    missing = { label = "Fehlende Buffs",   on = "groupOtherBuffs", size = "missingSize", def = 12, count = 2 },
}
GP.FIXED_ORDER = { "buffs", "debuffs", "role", "leader", "mark", "missing" }
GP.IDS = {}
for i = 1, GP.HOTS do GP.IDS[i] = "hot" .. i end
for _, id in ipairs(GP.FIXED_ORDER) do GP.IDS[#GP.IDS + 1] = id end

GP.DEFAULTS = { hot5 = 0, hot6 = 0, hot7 = 0, hot8 = 0,
    hot5Pos = "BOTTOMRIGHT", hot6Pos = "BOTTOMLEFT", hot7Pos = "TOP", hot8Pos = "BOTTOM", raidMark = true }

local function Opt(k) return K.Get(KEY, k) end

function GP.Class()
    if not _G.UnitClass then return nil end
    local _, c = _G.UnitClass("player")
    c = K.Plain(c)
    return type(c) == "string" and c or nil
end

-- "hot3" -> 3, sonst nil.
local HOT = {}
for i = 1, GP.HOTS do HOT["hot" .. i] = i end
function GP.HotIndex(id) return HOT[id] end

-- Schluessel eines HoT-Felds fuer die eigene Klasse. Einmal gebaut: Layout
-- fragt fuer vierzig Rahmen.
local keys, keyClass = {}, nil
function GP.HotKey(id, what)
    local class = GP.Class() or "?"
    if class ~= keyClass then keys, keyClass = {}, class end
    local k = keys[id]
    if not k then
        k = { [""] = id .. "_" .. class, Pos = id .. "Pos_" .. class, At = id .. "At_" .. class, Size = id .. "Size_" .. class }
        keys[id] = k
    end
    return k[what]
end

-- Zauber im Feld wie gespeichert: -1 = Vorschlag der Klasse, 0 = leer.
function GP.HotValue(i)
    local id = "hot" .. i
    local v = Opt(GP.HotKey(id, ""))
    if v == nil then v = Opt(id) end
    return tonumber(v) or 0
end

function GP.AtKey(id)
    if id == "row" then return GP.HotKey("hotRow", "At") end
    return HOT[id] and GP.HotKey(id, "At") or (id .. "At")
end
function GP.SizeKey(id) return HOT[id] and GP.HotKey(id, "Size") or GP.FIXED[id].size end

function GP.At(id)
    local at = Opt(GP.AtKey(id))
    if type(at) == "table" and type(at.x) == "number" and type(at.y) == "number" then return at end
    return nil
end

function GP.Size(id)
    if id == "row" then
        local s = GP.SIZE_MIN
        for _, i in ipairs(GP.RowShown()) do s = math.max(s, GP.Size(GP.IDS[i])) end
        return s
    end
    local v = tonumber(Opt(GP.SizeKey(id)))
    if v then return v end
    if HOT[id] then return Opt("hotSize") or 14 end
    return GP.FIXED[id].def
end

function GP.Count(id)
    local e = GP.FIXED[id]
    if not e then return 1 end
    if e.max then return tonumber(Opt(e.max)) or 1 end
    return e.count or 1
end

-- Zeigt der Rahmen es ueberhaupt?
function GP.Active(id)
    local i = HOT[id]
    if id == "row" then return #GP.RowShown() > 0 end
    if i then return Opt("hots") and WeintCodex.UIGroupFrames.HotSpell(i) ~= nil or false end
    return Opt(GP.FIXED[id].on) and true or false
end

local function PowerH() return Opt("power") and Opt("powerHeight") or 0 end
GP.PowerHeight = PowerH

--------------------------------------------------
-- Die Reihe der eigenen Zauber (1.1.44.0)
--------------------------------------------------
-- Rueckfrage der Heilerin: "die Reihenfolge kann ich nicht aendern, oder?".
-- Gespeichert ist je Klasse die Folge der Felder ("2,1,3") und EIN Platz fuer
-- die ganze Reihe; wo ein Feld steht, folgt daraus. Passt sie nicht in den
-- Rahmen (Schlachtzug), bricht sie um. Laeuft ein Zauber gerade nicht, bleibt
-- sein Platz leer - jeder steht immer an derselben Stelle.
-- "row" ist die Kennung der ganzen Reihe (nicht in GP.IDS: kein Symbol).
--
-- preview/guest: nur waehrend des Ziehens im Editor und nur fuer die Dauer
-- eines Aufrufs gesetzt - die echten Rahmen sehen sie nie.
local rowText, rowList = nil, {}
local function RowStored()
    if GP.preview then return GP.preview end
    local s = Opt(GP.HotKey("hotRow", ""))
    if type(s) ~= "string" or s == "" then return nil end
    if s ~= rowText then
        rowText, rowList = s, {}
        for n in s:gmatch("%d+") do
            n = tonumber(n)
            if n >= 1 and n <= GP.HOTS then rowList[#rowList + 1] = n end
        end
    end
    return rowList
end

local EMPTY = {}
local function RowHas(i) return i == GP.guest or (Opt("hots") and WeintCodex.UIGroupFrames.HotSpell(i) ~= nil) end
-- Felder der Reihe, die etwas zeigen, in ihrer Reihenfolge (neue Tabelle).
function GP.RowShown()
    local list = RowStored()
    if not list then return EMPTY end
    local out = {}
    for _, i in ipairs(list) do if RowHas(i) then out[#out + 1] = i end end
    return out
end
function GP.InRow(id)
    local n = HOT[id]
    local list = n and RowStored()
    if not list then return false end
    for _, i in ipairs(list) do if i == n then return RowHas(i) end end
    return false
end

-- Rechnet die Reihe in einen Rahmen der Breite w: Lage je Feld (RX, RY),
-- unten buendig; liefert Breite und Hoehe. Tabellen bleiben dieselben.
local RX, RY, RL, LH = {}, {}, {}, {}
local function RowLayout(w)
    for i = 1, GP.HOTS do RX[i] = nil end
    local list = RowStored()
    local x, y, line, bw = 0, 0, 1, 0
    LH[1] = 0
    for _, i in ipairs(list or EMPTY) do
        if RowHas(i) then
            local s = GP.Size(GP.IDS[i])
            if x > 0 and x + s > w then
                y = y + LH[line] + 1
                x, line = 0, line + 1
                LH[line] = 0
            end
            RX[i], RY[i], RL[i] = x, y, line
            LH[line] = math.max(LH[line], s)
            bw = math.max(bw, x + s)
            x = x + s + 1
        end
    end
    for i = 1, GP.HOTS do
        if RX[i] then RY[i] = RY[i] + LH[RL[i]] - GP.Size(GP.IDS[i]) end
    end
    return bw, y + LH[line]
end
GP.RowLayout = RowLayout
-- Nach RowLayout/Rect("row"): Lage eines Felds innerhalb der Reihe.
function GP.RowCell(i) return RX[i], RY[i] end

-- Wie breit und hoch (eine Reihe zaehlt mit allen Symbolen). w: nur fuer die
-- Reihe der eigenen Zauber, die umbrechen kann.
function GP.Extent(id, w)
    if id == "row" then return RowLayout(w or 120) end
    local size, n = GP.Size(id), GP.Count(id)
    return n * size + (n - 1), size
end

-- Lage im Rahmen w x h: links, oben (nach unten gezaehlt), Breite, Hoehe,
-- Richtung einer Reihe, eigener Platz ja/nein.
function GP.Rect(id, w, h)
    if HOT[id] and GP.InRow(id) then
        local left, top = GP.Rect("row", w, h)
        local i, s = HOT[id], GP.Size(id)
        return left + RX[i], top + RY[i], s, s, "RIGHT", true
    end
    local bw, bh = GP.Extent(id, w)
    local at = GP.At(id)
    if at then
        local left = math.floor(at.x * math.max(0, w - bw) + 0.5)
        local top = math.floor(at.y * math.max(0, h - bh) + 0.5)
        return left, top, bw, bh, (at.x > 0.5 and GP.Count(id) > 1) and "LEFT" or "RIGHT", true
    end
    local ph, pad = PowerH(), GP.INSET
    if HOT[id] then
        local pos = Opt(GP.HotKey(id, "Pos")) or Opt(id .. "Pos") or "CENTER"
        local left = pos:find("LEFT") and pad or (pos:find("RIGHT") and w - bw - pad or (w - bw) / 2)
        local top = pos:find("TOP") and pad or (pos:find("BOTTOM") and h - bh - ph - 3 or (h - bh) / 2)
        return left, top, bw, bh, "RIGHT", false
    end
    if id == "buffs" then return pad, h - bh - ph - 3, bw, bh, "RIGHT", false end
    if id == "debuffs" then return w - bw - pad, h - bh - ph - 3, bw, bh, "LEFT", false end
    if id == "role" then return 3, 3, bw, bh, "RIGHT", false end
    if id == "leader" then
        -- Hinter der Rolle, solange die noch an ihrem alten Platz ist.
        local x = 3
        if Opt("roleIcon") and not GP.At("role") then x = 3 + GP.Size("role") + 1 end
        return x, 3, bw, bh, "RIGHT", false
    end
    if id == "missing" then return w - bw - 3, 16, bw, bh, "LEFT", false end
    return (w - bw) / 2, (h - bh) / 2, bw, bh, "RIGHT", false
end

-- Aus Links/Oben der gespeicherte Anteil. Drei Stellen: ein Tausendstel ist
-- im breitesten Rahmen weniger als ein Viertel Bildpunkt.
local function Share(v, room)
    if room <= 0 then return 0.5 end
    return math.floor(math.max(0, math.min(1, v / room)) * 1000 + 0.5) / 1000
end
function GP.ToShare(id, left, top, w, h)
    local bw, bh = GP.Extent(id, w)
    return Share(left, w - bw), Share(top, h - bh)
end

-- Behaelter des Spiels (HoT-Feld, Buff- und Debuffreihe) an seinen Platz.
function GP.Anchor(o, c, id, w, h)
    local left, top, bw, bh, grow = GP.Rect(id, w, h)
    o:ClearAllPoints()
    if HOT[id] then
        o:SetPoint("TOPLEFT", c, "TOPLEFT", left, -top)
    elseif grow == "LEFT" then
        o:SetPoint("BOTTOMRIGHT", c, "TOPLEFT", left + bw, -(top + bh))
    else
        o:SetPoint("BOTTOMLEFT", c, "TOPLEFT", left, -(top + bh))
    end
end

-- Waechst eine Reihe nach links oder rechts? (Anker des Behaelters)
function GP.Grow(id, w)
    local at = GP.At(id)
    if at then return at.x > 0.5 and GP.Count(id) > 1 and "LEFT" or "RIGHT" end
    return id == "debuffs" and "LEFT" or "RIGHT"
end

--------------------------------------------------
-- Aendern (nur der Editor)
--------------------------------------------------

-- Mehrere Einstellungen auf einmal: die Rahmen bauen danach einmal neu.
function GP.Batch(fn)
    local GF = WeintCodex.UIGroupFrames
    GF.hold = true
    local ok, err = pcall(fn)
    GF.hold = nil
    if not ok then K.Report(KEY, err) end
    GF.Changed()
end

local function PutKey(key, value)
    local cur = Opt(key)
    if type(cur) == "table" and type(value) == "table" and cur.x == value.x and cur.y == value.y then return end
    if cur == value then return end
    K.Set(KEY, key, value)
end

function GP.Place(id, x, y) PutKey(GP.AtKey(id), { x = x, y = y }) end
function GP.SetSize(id, size)
    if id == "row" then
        for _, i in ipairs(GP.RowShown()) do GP.SetSize(GP.IDS[i], size) end
        return
    end
    PutKey(GP.SizeKey(id), math.max(GP.SIZE_MIN, math.min(GP.SIZE_MAX, math.floor(size + 0.5))))
end

function GP.FreeHot()
    for i = 1, GP.HOTS do
        if not WeintCodex.UIGroupFrames.HotSpell(i) then return "hot" .. i end
    end
    return nil
end

-- In welchem Feld steht dieser Zauber (gleich welcher Rang)?
function GP.HotOf(spell)
    local GF = WeintCodex.UIGroupFrames
    for i = 1, GP.HOTS do
        local s = GF.HotSpell(i)
        if s and (s == spell or (GF.RankSet(s) or {})[spell]) then return "hot" .. i end
    end
    return nil
end

function GP.SetHot(id, spell)
    PutKey("hots", true)
    PutKey(GP.HotKey(id, ""), spell)
end

-- list: Felder in ihrer Reihenfolge; leer = keine Reihe.
function GP.SetRow(list)
    PutKey(GP.HotKey("hotRow", ""), #list > 0 and table.concat(list, ",") or nil)
    if #list == 0 then PutKey(GP.AtKey("row"), nil) end
end
-- Reihe ohne Feld n - oder mit ihm an der Stelle k (k groesser: ans Ende).
function GP.RowWith(n, k)
    local out = {}
    for _, i in ipairs(GP.RowShown()) do if i ~= n then out[#out + 1] = i end end
    if k then table.insert(out, math.max(1, math.min(#out + 1, k)), n) end
    return out
end
function GP.RowDrop(id)
    if GP.InRow(id) then GP.SetRow(GP.RowWith(HOT[id])) end
end

-- Alle eigenen Zauber nebeneinander: Reihenfolge und Platz so, wie sie jetzt
-- von links nach rechts liegen.
function GP.RowMake(w, h)
    local list, at = {}, {}
    for i = 1, GP.HOTS do
        if RowHas(i) then
            local l, t = GP.Rect(GP.IDS[i], w, h)
            list[#list + 1] = i
            at[i] = { l, t }
        end
    end
    if #list == 0 then return false end
    table.sort(list, function(a, b)
        if at[a][1] ~= at[b][1] then return at[a][1] < at[b][1] end
        if at[a][2] ~= at[b][2] then return at[a][2] < at[b][2] end
        return a < b
    end)
    GP.SetRow(list)
    GP.Place("row", GP.ToShare("row", at[list[1]][1], at[list[1]][2], w, h))
    return true
end
-- Aufloesen: jeder bleibt liegen, wo er gerade steht.
function GP.RowSplit(w, h)
    local at = {}
    for _, i in ipairs(GP.RowShown()) do
        local l, t = GP.Rect(GP.IDS[i], w, h)
        at[i] = { l, t }
    end
    GP.SetRow({})
    for i, p in pairs(at) do GP.Place(GP.IDS[i], GP.ToShare(GP.IDS[i], p[1], p[2], w, h)) end
end

-- Zwei Zauber tauschen die Plaetze. Getauscht wird der INHALT der Felder
-- (Zauber und Groesse), nicht die Lage: so stimmt es in jeder Rahmengroesse,
-- auch an den Plaetzen ab Werk und in der Reihe.
function GP.Swap(a, b)
    local GF = WeintCodex.UIGroupFrames
    local sa, sb = GF.HotSpell(HOT[a]) or 0, GF.HotSpell(HOT[b]) or 0
    local za, zb = Opt(GP.SizeKey(a)), Opt(GP.SizeKey(b))
    PutKey(GP.HotKey(a, ""), sb)
    PutKey(GP.HotKey(b, ""), sa)
    PutKey(GP.SizeKey(a), zb)
    PutKey(GP.SizeKey(b), za)
end

function GP.Turn(id, on)
    if HOT[id] then
        if not on then
            GP.RowDrop(id)
            PutKey(GP.HotKey(id, ""), 0)
            PutKey(GP.HotKey(id, "At"), nil)
            PutKey(GP.HotKey(id, "Size"), nil)
        end
        return
    end
    PutKey(GP.FIXED[id].on, on and true or false)
end

-- Alle Schluessel, die der Editor schreibt - fuer "Rueckgaengig".
function GP.Keys()
    local out = { "hots", GP.HotKey("hotRow", ""), GP.AtKey("row") }
    for _, id in ipairs(GP.IDS) do
        out[#out + 1] = GP.AtKey(id)
        out[#out + 1] = GP.SizeKey(id)
        if HOT[id] then
            out[#out + 1] = GP.HotKey(id, "")
            out[#out + 1] = GP.HotKey(id, "Pos")
        else
            out[#out + 1] = GP.FIXED[id].on
        end
    end
    return out
end

local NONE = {}
function GP.Snapshot()
    local s = {}
    for _, k in ipairs(GP.Keys()) do
        local v = Opt(k)
        if v == nil then v = NONE elseif type(v) == "table" then v = { x = v.x, y = v.y } end
        s[k] = v
    end
    return s
end
function GP.Restore(s)
    GP.Batch(function()
        for k, v in pairs(s) do
            if v == NONE then v = nil end
            PutKey(k, v)
        end
    end)
end

-- Wie ausgeliefert - nur fuer die eigene Klasse, was an der Klasse haengt.
function GP.Reset()
    GP.Batch(function()
        local d = K.Module(KEY).defaults
        GP.SetRow({})
        for _, id in ipairs(GP.IDS) do
            PutKey(GP.AtKey(id), nil)
            if HOT[id] then
                PutKey(GP.HotKey(id, ""), d[id])
                PutKey(GP.HotKey(id, "Pos"), d[id .. "Pos"])
                PutKey(GP.HotKey(id, "Size"), nil)
            else
                local e = GP.FIXED[id]
                PutKey(e.on, d[e.on])
                PutKey(e.size, d[e.size])
            end
        end
        PutKey("hots", d.hots)
        PutKey("hotSize", d.hotSize)
    end)
end

--------------------------------------------------
-- Zeichnen (Beispielgruppe und Editor)
--------------------------------------------------
-- Der Behaelter des Spiels zeigt ohne echte Aura nichts - ein Beispiel
-- braucht eigene Symbole. Bilder kommen vom Client ueber die Zaubernummer.

GP.SAMPLE = {
    buffs   = { 1459, 1243, 1126, 19740, 467, 976, 14752, 20217 },
    debuffs = { 589, 118, 348, 172, 122, 5782 },
    missing = { 1459, 1243 },
}
GP.LEFT = { 1440, 3480, 240, 45, 900, 12, 7, 1800 }
GP.LEFT_HOT = { 9, 14, 1740, 21, 6, 12, 45, 900 }
local QUESTION = 134400

function GP.SpellTexture(id)
    local cs = _G.C_Spell
    local t
    if cs and cs.GetSpellTexture then
        local ok, v = pcall(cs.GetSpellTexture, id)
        t = ok and K.Plain(v) or nil
    elseif _G.GetSpellTexture then
        t = K.Plain((_G.GetSpellTexture(id)))
    end
    return t or QUESTION
end

local function Cell(f, n, size, plain)
    local k = n * 100 + size
    local c = f.wcCells[k]
    if c then return c end
    c = CreateFrame("Frame", nil, f)
    c:SetSize(size, size)
    c:EnableMouse(false)
    if plain then
        c.back = c:CreateTexture(nil, "BACKGROUND")
        c.back:SetPoint("CENTER", c, "CENTER", 0, 0)
        c.back:SetSize(size + 2, size + 2)
        c.icon = c:CreateTexture(nil, "ARTWORK")
        c.icon:SetAllPoints(c)
    else
        c.icon, c.cd, c.count, c.dur = WeintCodex.UIAuras.StyleIcon(c, size, { timer = true, small = true })
    end
    f.wcCells[k] = c
    return c
end

-- Symbole von `id` in f zeichnen; f bekommt die Groesse. spell: Zauber eines
-- HoT-Felds, das es noch nicht gibt (beim Hineinziehen). shift: andere
-- Restzeiten je Beispielspieler. room: eine Reihe zeigt ihren ganzen Platz,
-- ab dem zweiten Symbol blass - voll ist sie selten.
local PLAIN = { role = true, leader = true, mark = true }
function GP.Draw(f, id, spell, shift, grow, room)
    f.wcCells = _G.rawget(f, "wcCells") or {}
    for _, c in pairs(f.wcCells) do c:Hide() end
    local size, n = GP.Size(id), GP.Count(id)
    local bw, bh = GP.Extent(id)
    f:SetSize(bw, bh)
    if id == "row" then return end   -- ihre Zauber zeichnet jeder selbst
    local G = WeintCodex.GameColors
    for i = 1, n do
        local c = Cell(f, i, size, PLAIN[id])
        c:ClearAllPoints()
        if grow == "LEFT" then
            c:SetPoint("TOPRIGHT", f, "TOPRIGHT", -(i - 1) * (size + 1), 0)
        else
            c:SetPoint("TOPLEFT", f, "TOPLEFT", (i - 1) * (size + 1), 0)
        end
        if PLAIN[id] then
            local tex, col = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8", nil
            if id == "role" then tex, col = K.MEDIA .. "icon_plus", G.roleHeal
            elseif id == "leader" then tex, col = K.MEDIA .. "icon_leader", G.leader end
            c.icon:SetTexture(tex)
            c.back:SetTexture(tex)
            c.back:SetVertexColor(0, 0, 0, id == "mark" and 0 or 0.95)
            if col then c.icon:SetVertexColor(col[1], col[2], col[3], 1) else c.icon:SetVertexColor(1, 1, 1, 1) end
        else
            local list = GP.SAMPLE[id]
            local s = spell or (list and list[(i - 1) % #list + 1]) or WeintCodex.UIGroupFrames.HotSpell(HOT[id] or 0)
            c.icon:SetTexture(s and GP.SpellTexture(s) or QUESTION)
            if id == "missing" then c.icon:SetVertexColor(1, 0.45, 0.45, 1) else c.icon:SetVertexColor(1, 1, 1, 1) end
            local at, left = (HOT[id] or i) + (shift or 0) - 1, HOT[id] and GP.LEFT_HOT or GP.LEFT
            c.dur:SetText(WeintCodex.UIAuras.FormatRemaining(left[at % #left + 1]))
            c.dur:SetShown(Opt("auraTime") and id ~= "missing" and id ~= "debuffs")
        end
        c:SetAlpha(room and i > 1 and 0.35 or 1)
        c:SetShown(room or i <= 2)
    end
end
