--------------------------------------------------
-- WeintCodex :: Endgame, die Seite (1.1.29.0)
--------------------------------------------------
-- Wunsch: "strukturiere auch den Bereich Endgame uebersichtlicher". Vorher
-- war jede Rubrik dieselbe Liste: gleich hohe Zeilen, gleich laute Knoepfe,
-- darueber ein Absatz, der im Fahrplan in die erste Zeile lief, und Erledigtes
-- zwischen Offenem. Was gezeigt wird, sagt weiter modules/endgame.lua
-- (EG.Lines, EG.Plan) - hier steht nur, WIE:
--
--   * Eine Ansicht ist eine Folge aus Ueberschriften, Karten und Zeilen
--     (EG.View). Offenes zuerst, Erledigtes eingeklappt am Ende.
--   * Vier Sorten: `hero` (der naechste Lauf mit Bild), `row` (zwei oder drei
--     Textzeilen, Knopf), `slim` (eine Zeile mit Wert und Balken), `header`.
--   * Rechts oben im Kopf der Stand der Rubrik, sonst nirgends.
--   * Ohne Auswahl zeigt der Detailbereich die erste offene Zeile; im
--     Fahrplan, was schon geschafft ist.
--
-- Unbekannt bleibt "?" und ohne Balken - nie 0 (docs/invariants/data-integrity.md).
--------------------------------------------------

local EG = WeintCodex.Endgame
local C = WeintCodex.Colors

EG.HEAD = 84
EG.HEIGHT = { header = 30, hero = 102, row = 45, tall = 62, slim = 27 }
EG.open = {}              -- aufgeklappte Abschnitte (nur diese Sitzung)
EG.BAR_MIN_W = 440        -- schmaler: Zeile ohne Balken
EG.GO_MIN_W = 360         -- schmaler: Zeile ohne Knopf, er steht im Detailbereich
EG.WIDE = 860             -- Platz fuer Liste und Detailbereich in voller Breite
EG.DETAIL_SLIM = 290

local MEDIA = "Interface\\AddOns\\WeintCodex\\media\\ui\\"
local page
local rows, heroes = {}, {}
EG.rows, EG.heroes = rows, heroes

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end
local function Col(name) return C[name] or C.textNormal end

--------------------------------------------------
-- Ein Zeichnen, eine Rechnung
--------------------------------------------------
-- Fahrplan, Spalte, Kopf und Detailbereich fragen dasselbe (Dungeons, Tier 0,
-- Ketten) - je bis zu achtmal pro Klick. Waehrend EG.Show rechnet jede Frage
-- nur einmal; danach ist der Merker weg, der Stand kommt wieder vom Client.
local memo
for _, name in ipairs({ "Dungeons", "Attunements", "Tier05", "Tier", "Factions", "Weeklies", "AccessCount" }) do
    local raw = EG[name]
    EG[name] = function(arg)
        if not memo or arg ~= nil then return raw(arg) end
        local m = memo[name]
        if not m then m = { raw() } memo[name] = m end
        return m[1], m[2], m[3]
    end
end

--------------------------------------------------
-- Ansichten: aus Zeilen werden Abschnitte
--------------------------------------------------

local function Head(out, name, opts)
    opts = opts or {}
    out[#out + 1] = { kind = "header", header = true, name = name, note = opts.note, warn = opts.warn, fold = opts.fold }
    return out[#out]
end
local function Put(out, kind, lines)
    for _, l in ipairs(lines) do
        out[#out + 1] = { kind = kind, line = l, key = l.key }
    end
end
-- Teilt Zeilen in { offen, erledigt } nach `done(l)`.
local function Split(lines, done)
    local a, b = {}, {}
    for _, l in ipairs(lines) do
        if not l.header then
            if done(l) then b[#b + 1] = l else a[#a + 1] = l end
        end
    end
    return a, b
end
-- Erledigtes: eingeklappt, sobald es auch Offenes gibt.
local function Done(out, id, name, kind, lines)
    if #lines == 0 then return end
    if #out == 0 then
        Head(out, name, { note = tostring(#lines) })
        Put(out, kind, lines)
        return
    end
    local h = Head(out, name, { note = tostring(#lines), fold = id })
    for _, l in ipairs(lines) do if l.key ~= nil and l.key == EG.sel then EG.open[id] = true end end
    h.isOpen = EG.open[id] == true
    if h.isOpen then Put(out, kind, lines) end
end
-- Fertig heisst fertig: gruen sind auch Abgabebereites, ein eingeschalteter
-- Schalter und ein Ruf, der erst einen Teil der Belohnungen freigibt.
local function IsDone(l)
    if l.kind == "ready" or l.key == "week:share" then return false end
    if l.rep then return l.rep.standing ~= nil and l.rep.total > 0 and l.rep.reach >= l.rep.total end
    return l.color == "success"
end
EG.IsDone = IsDone

local VIEW = {}

function VIEW.path(out)
    local block, done, wk, wkDone = nil, {}, 0, 0
    for _, l in ipairs(EG.Lines("path")) do
        if l.header then
            block = l.title or l.name
            if block ~= "Meilensteine" then Head(out, block, { note = l.note }) end
        elseif block == "Meilensteine" then
            if l.state == true then done[#done + 1] = l
            else
                if #out == 0 or out[#out].block ~= "ms" then Head(out, block) end
                out[#out + 1] = { kind = "slim", line = l, key = l.key, block = "ms" }
            end
        elseif l.run then
            local first = l.key == "plan:run1"
            out[#out + 1] = { kind = first and "hero" or "row", line = l, key = l.key }
        elseif l.week then
            -- Erledigtes steht unter "Wochenquests", hier nur, was noch wartet.
            wk = wk + 1
            if l.state == true then wkDone = wkDone + 1
            else out[#out + 1] = { kind = "slim", line = l, key = l.key } end
        else
            out[#out + 1] = { kind = "row", line = l, key = l.key }
        end
    end
    if wkDone > 0 then
        for _, v in ipairs(out) do
            if v.header and v.name == "Diese Woche" then
                v.note = (wkDone == wk and "alles erledigt" or (wkDone .. " von " .. wk .. " erledigt"))
                    .. (v.note and ("  ·  " .. v.note) or "")
            end
        end
    end
    Done(out, "path", "Schon geschafft", "slim", done)
end

function VIEW.week(out)
    local reset = EG.Duration(EG.WeekReset())
    Head(out, "Diese Woche", { note = reset and ("Neustart in " .. reset) or nil })
    local share
    for _, l in ipairs(EG.Lines("week")) do
        if l.week then out[#out + 1] = { kind = "tall", line = l, key = l.key } else share = l end
    end
    if share then
        Head(out, "Teilen")
        out[#out + 1] = { kind = "row", line = share, key = share.key }
    end
end

function VIEW.att(out)
    local level = {}
    local main = {}
    for _, l in ipairs(EG.Lines("att")) do
        if not l.header then
            if l.leveling then level[#level + 1] = l else main[#main + 1] = l end
        end
    end
    local open, done = Split(main, IsDone)
    if #open > 0 then Head(out, "Offen", { note = tostring(#open) }) Put(out, "row", open) end
    Done(out, "att", "Fertig", "slim", done)
    Done(out, "attlevel", "Beim Leveln", "row", level)
end

function VIEW.chars(out)
    Put(out, "tall", EG.Lines("chars"))
end

function VIEW.tier(out)
    local open, done = Split(EG.Lines("tier"), function(l) return l.tierItem and l.tierItem.owned == true end)
    -- Nach Dungeon: dort holst du sie. Wo am meisten fehlt, steht oben.
    local by, order = {}, {}
    for i, l in ipairs(open) do
        local id = l.dungeonId or "?"
        if not by[id] then by[id] = { id = id, at = i, lines = {} } order[#order + 1] = by[id] end
        local g = by[id]
        g.lines[#g.lines + 1] = l
        if l.keyMissing then g.key = l.keyMissing end
    end
    table.sort(order, function(a, b)
        if #a.lines ~= #b.lines then return #a.lines > #b.lines end
        return a.at < b.at
    end)
    for _, g in ipairs(order) do
        local d = EG.DungeonById(g.id)
        local known = g.lines[1].tierItem.owned ~= nil
        Head(out, d and EG.DungeonName(d) or "Quelle unbekannt", {
            note = g.key and "Schlüssel fehlt" or (known and (#g.lines .. (#g.lines == 1 and " Teil" or " Teile")) or "Stand unbekannt"),
            warn = g.key ~= nil })
        Put(out, "row", g.lines)
    end
    Done(out, "tier", "Hast du", "slim", done)
end

function VIEW.t05(out)
    local open, done = Split(EG.Lines("t05"), function(l) return l.state == true end)
    if open[1] then
        Head(out, "Als Nächstes")
        Put(out, "row", { table.remove(open, 1) })
    end
    if #open > 0 then Head(out, "Danach", { note = #open .. (#open == 1 and " Schritt" or " Schritte") }) Put(out, "slim", open) end
    Done(out, "t05", "Erledigt", "slim", done)
end

function VIEW.dung(out)
    local open, done = Split(EG.Lines("dung"), IsDone)
    local ready, rest, unknown = {}, {}, {}
    for _, l in ipairs(open) do
        local t = (not l.known and unknown) or (l.ready > 0 and ready) or rest
        t[#t + 1] = l
    end
    if #ready > 0 then Head(out, "Quests abgabebereit", { note = tostring(#ready) }) Put(out, "row", ready) end
    if #rest > 0 then Head(out, "Quests offen", { note = tostring(#rest) }) Put(out, "row", rest) end
    if #unknown > 0 then Head(out, "Stand unbekannt") Put(out, "row", unknown) end
    Done(out, "dung", "Alles erledigt", "slim", done)
end

function VIEW.reals(out)
    local open, unknown, done, vendor = {}, {}, {}, {}
    for _, l in ipairs(EG.Lines("reals")) do
        local t = (l.realsVendor and vendor) or ((l.unknown or 0) > 0 and unknown) or (l.open == 0 and done) or open
        t[#t + 1] = l
    end
    if #open > 0 then Head(out, "Heute noch zu holen") Put(out, "row", open) end
    if #unknown > 0 then Head(out, "Stand heute unbekannt") Put(out, "row", unknown) end
    if #vendor > 0 then Head(out, "Eintauschen") Put(out, "row", vendor) end
    Done(out, "reals", "Heute erledigt", "slim", done)
end

function VIEW.rep(out)
    local got, none, unknown = {}, {}, {}
    for _, l in ipairs(EG.Lines("rep")) do
        local e = l.rep
        local t = (not e.standing and unknown) or (e.reach > 0 and got) or none
        t[#t + 1] = l
    end
    if #got > 0 then Head(out, "Belohnungen für dich", { note = tostring(#got) }) Put(out, "row", got) end
    if #none > 0 then Head(out, "Noch zu wenig Ruf", { note = tostring(#none) }) Put(out, "slim", none) end
    Done(out, "rep", "Ruf unbekannt", "slim", unknown)
end

-- { { kind, name, note, fold } | { kind, line, key } }
function EG.View(cat)
    local out = {}
    if VIEW[cat] then VIEW[cat](out) else Put(out, "row", EG.Lines(cat)) end
    return out
end

--------------------------------------------------
-- Kopf und Spalte: der Stand je Rubrik, einmal
--------------------------------------------------

EG.SUBS = {
    path = "Was du auf Stufe 60 als Nächstes tun kannst – aus deinem Stand im Spiel.",
    week = "Wochenquests ab Stufe 60: was dran ist und wohin du musst.",
    reals = "Einige Bosse werfen einmal am Tag einen Real – je Charakter.",
    att = "Die Wege, die Dungeons und Schlachtzüge öffnen – Schritt für Schritt.",
    chars = "Alle Zugänge deiner Charaktere, zuletzt beim Einloggen gelesen.",
    dung = "Quests in den Dungeons, die dich für Stufe 60 ausrüsten.",
    tier = "Das erste Dungeon-Set deiner Klasse – nach dem Dungeon, in dem es fällt.",
    t05 = "Aus Tier 0 wird Dungeon-Set 2: eine lange Questreihe ab Stufe 58.",
    rep = "Was die Rüstmeister dir mit deinem Ruf verkaufen.",
}

-- { text, short, done, total } - ohne Zahlen, wenn der Client schweigt.
function EG.Stat(cat)
    if cat == "path" then
        local d, p, unknown = 0, EG.Path(), 0
        for _, l in ipairs(p) do if l.state == true then d = d + 1 elseif l.state == nil then unknown = unknown + 1 end end
        return { text = d .. " von " .. #p .. " Meilensteinen", short = d .. " von " .. #p .. " geschafft", done = d, total = #p }
    elseif cat == "week" then
        local left, all, unknown = 0, 0, false
        for _, l in ipairs(EG.Lines("week")) do
            if l.week then
                all = all + 1
                if l.state == nil then unknown = true elseif not l.state then left = left + 1 end
            end
        end
        if all == 0 then return nil end
        if unknown then return { text = "Stand unbekannt", short = "?" } end
        local t = left == 0 and "alle erledigt" or (left .. " von " .. all .. " offen")
        return { text = t, short = t, done = all - left, total = all }
    elseif cat == "reals" then
        local RL = WeintCodex.Reals
        if not RL then return nil end
        local open, done, total = RL.Today()
        if not open then return { text = "Stand unbekannt", short = "?" } end
        return { text = open .. " von " .. total .. " Bossen offen", short = "heute noch " .. open, done = done, total = total }
    elseif cat == "att" then
        local d, all, unknown = EG.AccessCount()
        if all == 0 then return nil end
        if unknown then return { text = "Stand unbekannt", short = "?" } end
        local t = d .. " von " .. all .. " fertig"
        return { text = t, short = t, done = d, total = all }
    elseif cat == "chars" then
        local AT = WeintCodex.UIAttunements
        local n = AT and AT.Characters and #AT.Characters() or 0
        local t = n .. (n == 1 and " Charakter" or " Charaktere")
        return { text = t, short = t }
    elseif cat == "dung" then
        local d, all, open, known = 0, 0, 0, true
        for _, e in ipairs(EG.Dungeons()) do
            d, all = d + (e.counts.done or 0), all + #e.quests
            open = open + (e.counts.open or 0) + (e.counts.active or 0) + (e.counts.ready or 0)
            if not e.known then known = false end
        end
        if not known then return { text = all .. " Quests, Stand unbekannt", short = "?" } end
        return { text = d .. " von " .. all .. " Quests", short = open .. " Quests offen", done = d, total = all }
    elseif cat == "tier" then
        local t = EG.Tier()
        if not t then return nil end
        local text = (t.known and t.have or "?") .. " von " .. #t.items .. " Teilen"
        return { text = text, short = text, done = t.known and t.have or nil, total = #t.items }
    elseif cat == "t05" then
        local t = EG.Tier05()
        if not t then return nil end
        local text = (t.known and t.done or "?") .. " von " .. t.total .. " Schritten"
        return { text = text, short = text, done = t.known and t.done or nil, total = t.total }
    elseif cat == "rep" then
        local reach, total, any = 0, 0, false
        for _, e in ipairs(EG.Factions()) do
            total = total + (e.total or 0)
            if e.standing then any = true reach = reach + (e.reach or 0) end
        end
        if not any then return { text = "Ruf unbekannt", short = "?" } end
        return { text = reach .. " Belohnungen erreicht", short = reach .. " Belohnungen", done = reach, total = total }
    end
    return nil
end

local function SidebarItems()
    local items = {}
    for _, c in ipairs(EG.CATS) do
        if c.group then items[#items + 1] = { isGroup = true, label = c.group } end
        local st, key = EG.Stat(c.key), c.key
        local full = st and st.done and st.total and st.total > 0 and st.done >= st.total
        items[#items + 1] = { label = c.label,
            status = st and { text = st.short, color = full and "success" or (key == "path" and "accent") or "textMuted" } or nil,
            onClick = function() EG.cat, EG.sel = key, nil EG.Show() end }
    end
    return items
end
EG.SidebarItems = SidebarItems

--------------------------------------------------
-- Zeilen
--------------------------------------------------

local function Pill(parent, text, opts)
    return WeintCodex.BooksPage.Pill(parent, text, opts)
end

function EG.PaintRow(r)
    local on = r.key and r.key == EG.current
    local s = (on and C.surface3) or (r._hot and C.surface2) or C.surface1
    r.bg:SetColorTexture(s[1], s[2], s[3], (on or r._hot) and 1 or 0)
    r.edge:SetShown(on and true or false)
end

local function Bar(r)
    local bg = r:CreateTexture(nil, "ARTWORK")
    local b, a = C.surface3, C.accent
    bg:SetColorTexture(b[1], b[2], b[3], 1)
    bg:SetHeight(3)
    local fg = r:CreateTexture(nil, "ARTWORK", nil, 1)
    fg:SetColorTexture(a[1], a[2], a[3], 1)
    fg:SetHeight(3)
    fg:SetPoint("TOPLEFT", bg, "TOPLEFT", 0, 0)
    return bg, fg
end
local function PaintBar(bg, fg, prog, width)
    local ok = prog and prog[2] and prog[2] > 0 and width > 0
    bg:SetShown(ok and true or false)
    if not ok then fg:Hide() return end
    bg:SetWidth(width)
    local p = math.max(0, math.min(1, prog[1] / prog[2]))
    local c = p >= 1 and C.success or C.accent
    fg:SetColorTexture(c[1], c[2], c[3], 1)
    fg:SetWidth(math.max(1, width * p))
    fg:SetShown(p > 0)
end

local function Row(i, body)
    local r = rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, body)
    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints(r)
    r.edge = r:CreateTexture(nil, "ARTWORK")
    r.edge:SetWidth(2)
    r.edge:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -6)
    r.edge:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 6)
    r.edge:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1)
    r.dot = r:CreateTexture(nil, "ARTWORK")
    r.dot:SetTexture(MEDIA .. "disc")
    r.check = r:CreateTexture(nil, "ARTWORK")
    r.check:SetTexture(MEDIA .. "icon_check")
    r.check:SetSize(13, 13)
    r.check:SetVertexColor(C.success[1], C.success[2], C.success[3], 1)
    r.name = WeintCodex.Label(r, "", { size = 13, color = "textBright" })
    r.sub = WeintCodex.Label(r, "", { size = 11, color = "textMuted" })
    r.sub2 = WeintCodex.Label(r, "", { size = 11, color = "textDim" })
    r.value = WeintCodex.Label(r, "", { size = 11, color = "textMuted", justify = "RIGHT" })
    r.head = WeintCodex.Eyebrow(r, "", { color = "textDim" })
    -- Eine Zeile bleibt eine Zeile: der Client kuerzt, die naechste Reihe rueckt nie.
    for _, k in ipairs({ "name", "sub", "sub2", "value" }) do
        if r[k].SetWordWrap then r[k]:SetWordWrap(false) end
    end
    r.line = r:CreateTexture(nil, "ARTWORK")
    r.line:SetHeight(1)
    r.line:SetColorTexture(C.border[1], C.border[2], C.border[3], 1)
    r.barBg, r.barFg = Bar(r)
    r.go = Pill(r, "", { height = 24 })
    r.go.primary = false
    r.go:SetWidth(112)
    r.go:SetPoint("RIGHT", r, "RIGHT", -10, 0)
    r.key, r.item, r.fold = false, false, false
    r:SetScript("OnEnter", function(self)
        self._hot = true
        EG.PaintRow(self)
        local tt = _G.GameTooltip
        if self.item and tt and tt.SetItemByID then
            tt:SetOwner(self, "ANCHOR_RIGHT")
            pcall(tt.SetItemByID, tt, self.item)
            tt:Show()
        end
    end)
    r:SetScript("OnLeave", function(self)
        self._hot = nil
        EG.PaintRow(self)
        if self.item and _G.GameTooltip then _G.GameTooltip:Hide() end
    end)
    r:SetScript("OnClick", function(self)
        if self.fold then
            EG.open[self.fold] = not EG.open[self.fold] or nil
            -- Zuklappen verliert die Auswahl darin, sonst klappt sie wieder auf.
            if not EG.open[self.fold] then EG.sel = nil end
            EG.Show(true)
        elseif self.key then
            EG.sel = (EG.sel ~= self.key) and self.key or nil
            EG.Show(true)
        end
    end)
    rows[i] = r
    return r
end
EG.Row = Row

local GO_W = 132
local function FillRow(r, v, w)
    local l, kind = v.line, v.kind
    local isHead = kind == "header"
    r.key, r.item, r.fold = v.key or false, l and l.item or false, v.fold or false
    r:EnableMouse(not isHead or v.fold ~= nil)
    r:SetHeight(EG.HEIGHT[kind])
    r.name:SetShown(not isHead)
    r.head:SetShown(isHead)
    r.line:SetShown(isHead)
    r.sub:SetShown(kind == "row" or kind == "tall")
    r.sub2:SetShown(kind == "tall")
    r.value:SetShown(isHead or kind == "slim")
    r.value:ClearAllPoints()
    r.name:ClearAllPoints()
    if isHead then
        r.dot:Hide() r.check:Hide() r.go:Hide()
        WeintCodex.Pulse(r.go, false)
        PaintBar(r.barBg, r.barFg, nil, 0)
        r.head:ClearAllPoints()
        r.head:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 10, 7)
        r.head:SetText(WeintCodex.Spaced(WeintCodex.Upper(v.name)))
        r.line:ClearAllPoints()
        r.line:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 10, 1)
        r.line:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -10, 1)
        r.value:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -12, 7)
        r.value:SetWidth(math.min(300, math.floor(w * 0.62)))
        local note = v.note or ""
        if w < EG.GO_MIN_W and note:find("  ·  ", 1, true) then note = note:gsub("  ·  .*$", "") end
        if v.fold then note = note .. "  ·  " .. (v.isOpen and "ausblenden" or "zeigen") end
        r.value:SetText(WeintCodex.ColorText(v.warn and "gold" or "textDim", note))
        return
    end
    local done = IsDone(l)
    local c = Col(l.color)
    local size = (l.color == "accent") and 8 or 6
    local midY = kind == "slim" and 0 or nil
    r.dot:SetSize(size, size)
    r.dot:SetVertexColor(c[1], c[2], c[3], 1)
    r.dot:ClearAllPoints()
    r.check:ClearAllPoints()
    if midY then
        r.dot:SetPoint("CENTER", r, "LEFT", 16, 0)
        r.check:SetPoint("CENTER", r, "LEFT", 16, 0)
    else
        r.dot:SetPoint("CENTER", r, "TOPLEFT", 16, -15)
        r.check:SetPoint("CENTER", r, "TOPLEFT", 16, -15)
    end
    r.check:SetShown(done)
    r.dot:SetShown(not done)
    local nc = (done and C.textDim) or (l.color == "accent" and C.textBright) or C.textNormal
    r.name:SetTextColor(nc[1], nc[2], nc[3], 1)
    if kind == "slim" then
        local bar = w >= EG.BAR_MIN_W and l.prog and not done
        local valueW = math.min(150, math.floor(w * 0.36))
        r.value:SetPoint("RIGHT", r, "RIGHT", -12, 0)
        r.value:SetWidth(valueW)
        r.value:SetText(l.value or l.sub or "")
        r.name:SetPoint("LEFT", r, "LEFT", 28, 0)
        r.name:SetPoint("RIGHT", r, "RIGHT", -(12 + valueW + (bar and 88 or 8)), 0)
        r.name:SetText(l.short or l.title or l.name)
        r.barBg:ClearAllPoints()
        r.barBg:SetPoint("RIGHT", r, "RIGHT", -(12 + valueW + 4), 0)
        PaintBar(r.barBg, r.barFg, bar and l.prog or nil, 72)
        r.go:Hide()
        WeintCodex.Pulse(r.go, false)
        return
    end
    local go = w >= EG.GO_MIN_W and l.go or nil
    local right = go and -GO_W or -12
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 28, -7)
    r.name:SetPoint("RIGHT", r, "RIGHT", right, 0)
    r.name:SetText((l.title and l.week) and (l.title .. (l.tag and WeintCodex.ColorText("textDim", "  ·  " .. l.tag) or "")) or l.name)
    r.sub:ClearAllPoints()
    r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -3)
    r.sub:SetPoint("RIGHT", r, "RIGHT", right, 0)
    r.sub:SetText(l.boss or l.status or l.sub or "")
    r.sub2:ClearAllPoints()
    r.sub2:SetPoint("TOPLEFT", r.sub, "BOTTOMLEFT", 0, -3)
    r.sub2:SetPoint("RIGHT", r, "RIGHT", right, 0)
    r.sub2:SetText((l.have and (l.have .. " · ") or "") .. (l.task or ""))
    r.barBg:ClearAllPoints()
    r.barBg:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 28, 1)
    PaintBar(r.barBg, r.barFg, (kind == "row" and not done) and l.prog or nil, math.max(0, w - 28 + right))
    if go then
        -- Betont nur, was jetzt dran ist - nicht jeder Dungeon mit offener Quest.
        r.go.primary = l.color == "accent" and l.ready ~= 0 and not l.reals
        r.go.label:SetText(go.text)
        r.go:SetScript("OnClick", go.fn)
        r.go:Paint(false)
        r.go:Show()
        WeintCodex.Pulse(r.go, l.pulse == true)
    else
        WeintCodex.Pulse(r.go, false)
        r.go:Hide()
    end
end

--------------------------------------------------
-- Der naechste Lauf: Karte mit dem Bild des Dungeons
--------------------------------------------------

EG.HERO_CHIPS = 5
-- Gruende als Marken: was dich dort erwartet, das Wichtigste zuerst.
function EG.RunChips(run)
    local out = {}
    if run.keyOwned == false then out[#out + 1] = { "Schlüssel fehlt", "gold" } end
    if #run.week > 0 then out[#out + 1] = { "Wochenziel", "accent" } end
    if #run.tier > 0 then out[#out + 1] = { #run.tier .. " × Tier 0", "accent" } end
    if run.ready > 0 then out[#out + 1] = { run.ready .. " abgabebereit", "success" } end
    if run.active > 0 then out[#out + 1] = { run.active .. " im Questlog" } end
    if run.open > 0 then out[#out + 1] = { run.open .. (run.open == 1 and " Quest offen" or " Quests offen") } end
    return out
end

local function Hero(id, body, w)
    local h = heroes[id]
    if h then return h end
    h = WeintCodex.CreateSurface(body, { button = true, tone = "accent", radius = 12, backdrop = "cardTop" })
    h:SetHeight(EG.HEIGHT.hero - 8)
    WeintCodex.Artwork(h, WeintCodex.Art and WeintCodex.Art.Dungeon(id), {
        width = w, height = EG.HEIGHT.hero - 8, dim = 0.72, left = "artDeep", foot = 40 })
    h.eyebrow = WeintCodex.Eyebrow(h, "Nächster Lauf", { color = "accent" })
    h.eyebrow:SetPoint("TOPLEFT", h, "TOPLEFT", 16, -13)
    h.title = WeintCodex.PageTitle(h, "", { size = 21 })
    h.title:SetPoint("TOPLEFT", h.eyebrow, "BOTTOMLEFT", 0, -4)
    h.title:SetPoint("RIGHT", h, "RIGHT", -GO_W, 0)
    if h.title.SetWordWrap then h.title:SetWordWrap(false) end
    h.chips = {}
    for i = 1, EG.HERO_CHIPS do
        local c = CreateFrame("Frame", nil, h)
        c:SetHeight(18)
        c.bg = c:CreateTexture(nil, "ARTWORK")
        c.bg:SetAllPoints(c)
        c.label = WeintCodex.Label(c, "", { size = 11, color = "textNormal" })
        c.label:SetPoint("CENTER", c, "CENTER", 0, 0)
        h.chips[i] = c
    end
    h.go = Pill(h, "Zum Dungeon", { height = 26, primary = true })
    h.go:SetWidth(112)
    h.go:SetPoint("RIGHT", h, "RIGHT", -14, 0)
    h.key = false
    h:SetScript("OnClick", function(self)
        EG.sel = (EG.sel ~= self.key) and self.key or nil
        EG.Show(true)
    end)
    heroes[id] = h
    return h
end

local function FillHero(h, v, w)
    local l = v.line
    h.key = v.key
    h.title:SetText(l.title or l.name)
    h.go:SetScript("OnClick", l.go.fn)
    if h._topLine then
        local c = C.accent
        h._topLine:SetColorTexture(c[1], c[2], c[3], h.key == EG.current and 1 or 0.34)
    end
    local x, list = 16, EG.RunChips(l.run)
    for i, c in ipairs(h.chips) do
        local d = list[i]
        -- Breite gerechnet, nicht gemessen (wie WeintCodex.Paragraph).
        local cw = d and math.ceil(WeintCodex.Utf8Len(d[1]) * 11 * 0.56) + 14 or 0
        if d and x + cw <= w - 12 then
            local t = Col(d[2] or "textMuted")
            c.bg:SetColorTexture(t[1], t[2], t[3], 0.20)
            local tc = d[2] and t or C.textNormal
            c.label:SetTextColor(tc[1], tc[2], tc[3], 1)
            c.label:SetText(d[1])
            c:SetWidth(cw)
            c:ClearAllPoints()
            c:SetPoint("BOTTOMLEFT", h, "BOTTOMLEFT", x, 12)
            c:Show()
            x = x + cw + 6
        else
            c:Hide()
        end
    end
end

--------------------------------------------------
-- Seite
--------------------------------------------------

local function BuildPage()
    if page then return page end
    local cp = WeintCodex.ContentPanel
    local f = CreateFrame("Frame", nil, cp)
    f:SetAllPoints(cp)
    local M = WeintCodex.Metrics
    f.Head = WeintCodex.PageHead(f, { eyebrow = "Endgame", title = "Endgame", sub = "", height = EG.HEAD })
    -- Rechts im Kopf: der Stand der Rubrik mit Balken.
    f.Stat = WeintCodex.Label(f.Head, "", { size = 14, color = "textBright", justify = "RIGHT" })
    f.Stat:SetPoint("TOPRIGHT", f.Head, "TOPRIGHT", 0, -22)
    f.StatBg, f.StatFg = Bar(f.Head)
    f.StatBg:SetPoint("TOPRIGHT", f.Head, "TOPRIGHT", 0, -44)
    local card = WeintCodex.CreateSurface(f, { tone = "plain", radius = 14, backdrop = "bgDark" })
    card:SetPoint("TOPLEFT", f, "TOPLEFT", M.PAD_X, -(M.PAD_Y + EG.HEAD))
    card:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -M.PAD_X, M.PAD_Y)
    f.Card = card
    f.ListScroll, f.ListBody = WeintCodex.CreateScrollArea(card, 12, -10, 400, 300, true)
    f.Empty = WeintCodex.Label(card, "", { size = 12, color = "textMuted" })
    f.Empty:SetPoint("TOPLEFT", card, "TOPLEFT", 24, -24)
    f.Empty:SetPoint("RIGHT", card, "RIGHT", -24, 0)
    f:SetScript("OnSizeChanged", function(self, width)
        width = Plain(width)
        if self:IsShown() and type(width) == "number" and type(self.drawnWidth) == "number"
           and math.abs(width - self.drawnWidth) > 2 then
            EG.Show(true)
        end
    end)
    f.drawnCat = false
    page = f
    EG.page = f
    return f
end

EG.EMPTY = {
    tier = "Für deine Klasse kennt der Bestand kein Dungeon-Set.",
    t05 = "Für deine Klasse und Fraktion kennt der Bestand keine Tier-0.5-Reihe.",
    chars = "Noch kein Charakter gelesen – das passiert beim Einloggen.",
}

-- Die Zeile fuer den Detailbereich: die Auswahl, sonst die erste offene.
-- Im Fahrplan ohne Auswahl keine: dort steht, was schon geschafft ist.
-- (Vorher traf "keine Auswahl" die letzte Ueberschrift, und rechts stand nur
-- ihr Name.)
function EG.Chosen(view)
    local first
    for _, v in ipairs(view) do
        if v.line and v.key then
            if v.key == EG.sel then return v.line end
            first = first or v.line
        end
    end
    if EG.cat == "path" then return nil end
    return first
end

local function Draw(keepScroll)
    local cp = WeintCodex.ContentPanel
    for _, child in pairs({ cp:GetChildren() }) do child:Hide() end
    local nav = WeintCodex.Navigation
    if EG.cat == "chars" then
        local AT = WeintCodex.UIAttunements
        if AT and AT.Snapshot then pcall(AT.Snapshot) end
    end
    local f = BuildPage()
    f:Show()
    nav.BuildSidebar("Endgame", SidebarItems())
    local label
    for i, c in ipairs(EG.CATS) do
        if c.key == EG.cat then
            label = c.label
            local btn = nav.SidebarButtons and nav.SidebarButtons()[i]
            if btn and btn.SetActive then btn:SetActive(true) end
        end
    end
    WeintCodex.SetBreadcrumb("Endgame", label)
    f.Head.Title:SetText(label or "Endgame")
    f.Head.Sub:SetText(EG.SUBS[EG.cat] or "")
    local st = EG.Stat(EG.cat)
    f.Stat:SetText(st and st.text or "")
    PaintBar(f.StatBg, f.StatFg, st and st.done and { st.done, st.total } or nil, 150)

    local view = EG.View(EG.cat)
    local chosen = EG.Chosen(view)
    EG.current = chosen and chosen.key or nil
    -- Kleines Fenster (ab 1180 px): der Detailbereich wird schmaler, und der
    -- Fahrplan ohne Auswahl laesst ihn weg - vorher blieben der Liste 200 px.
    local host, slim = WeintCodex.ContentHost and Plain(WeintCodex.ContentHost:GetWidth()), false
    if type(host) == "number" and host > 0 and not (WeintCodex.IsCompact and WeintCodex.IsCompact()) then
        slim = host - (nav.SubNavWidth and nav.SubNavWidth() or 232) < EG.WIDE
    end
    if slim and not chosen then nav.SetInspector(nil)
    else nav.SetInspector(EG.Inspector(chosen), slim and EG.DETAIL_SLIM or nil) end

    -- Erst nach dem Detailbereich messen: er nimmt der Seite Breite.
    local w = Plain(f.Card:GetWidth())
    local h = Plain(f.Card:GetHeight())
    w = (type(w) == "number" and w or 460) - 24
    -- Titel und Stand nebeneinander nur, wo beide Platz haben; er steht auch links.
    local both = w >= EG.BAR_MIN_W
    f.Stat:SetShown(both)
    if not both then PaintBar(f.StatBg, f.StatFg, nil, 0) end
    h = (type(h) == "number" and h or 360) - 20
    f.ListScroll:SetSize(w, math.max(60, h))
    w = w - 10
    f.ListBody:SetWidth(w)
    for _, hero in pairs(heroes) do hero:Hide() end
    local y = 0
    for i, v in ipairs(view) do
        local r = Row(i, f.ListBody)
        if v.kind == "hero" then
            r:Hide()
            local hero = Hero(v.line.run.id, f.ListBody, w)
            hero:ClearAllPoints()
            hero:SetPoint("TOPLEFT", f.ListBody, "TOPLEFT", 4, -(y + 6))
            hero:SetPoint("RIGHT", f.ListBody, "RIGHT", -4, 0)
            FillHero(hero, v, w - 8)
            hero:Show()
        else
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", f.ListBody, "TOPLEFT", 0, -y)
            r:SetPoint("RIGHT", f.ListBody, "RIGHT", 0, 0)
            FillRow(r, v, w)
            EG.PaintRow(r)
            r:Show()
        end
        y = y + EG.HEIGHT[v.kind]
    end
    for i = #view + 1, #rows do rows[i]:Hide() end
    EG.viewHeight = y
    f.ListBody:SetHeight(math.max(1, y))
    f.Empty:SetText(#view == 0 and (EG.EMPTY[EG.cat] or "Hier ist nichts im Bestand.") or "")
    if not (keepScroll and f.drawnCat == EG.cat) then f.ListScroll:SetVerticalScroll(0) end
    f.drawnCat = EG.cat
    f.drawnWidth = Plain(f:GetWidth())
end

function EG.Show(keepScroll)
    memo = {}
    local ok, err = pcall(Draw, keepScroll == true)
    memo = nil
    if not ok then error(err, 0) end
end

-- Steht die Seite gerade auf dem Schirm?
function EG.IsOpen()
    return page ~= nil and (page.IsVisible and page:IsVisible() or false) and true or false
end

-- /wcui speicher: interne Tabellen dieser Datei.
WeintCodex.Hold("modules/endgameview.lua", function() return { rows = rows, heroes = heroes } end)
