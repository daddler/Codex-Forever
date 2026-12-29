--------------------------------------------------
-- WeintCodex :: Oberflaeche - Symbole auf den Gruppenrahmen anordnen (1.1.43.0)
--------------------------------------------------
-- Der Editor zu ui/groupplace.lua: ein Gruppenrahmen in gross, daneben die
-- Werkzeuge fuer das gewaehlte Symbol, darunter Zauber und Symbole zum
-- Hineinziehen. Der Rahmen ist ein echter (GF.PreviewButton), nur
-- vergroessert - gezeichnet wird mit derselben Lage wie im Spiel (GP.Rect).
--
-- ZAUBER AUF ZAUBER tauscht die Plaetze (1.1.44.0); in der Reihe ruecken die
-- anderen zur Seite. GP.preview gilt dabei nur waehrend eines Aufrufs.
--
-- ZIEHEN laeuft ohne RegisterForDrag: ein Symbol soll dem Zeiger ab dem
-- ersten Bildpunkt folgen und beim Loslassen liegen, wo der Schatten liegt.
-- Ein einziger Schatten (w.ghost) dient Zauber, Symbol und Reihe. Gerechnet
-- wird in Einheiten des Rahmens; je Bild entsteht keine Tabelle.
--------------------------------------------------

local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local GP = WeintCodex.UIGroupPlace
local GF = WeintCodex.UIGroupFrames
local KEY = "groupframes"

WeintCodex.UIGroupDesigner = {}
local GD = WeintCodex.UIGroupDesigner

GD.STAGE_H = 206
GD.TOOLS_W = 204
GD.TILE, GD.TILE_GAP, GD.TILE_ROWS = 30, 4, 2
GD.SNAP = 2.5          -- Einheiten des Rahmens
GD.OUT = 10            -- so weit neben dem Rahmen heisst: weg damit
GD.UNDO = 20
GD.HEIGHT = 30 + 8 + GD.STAGE_H + 10 + 20 + GD.TILE_ROWS * (GD.TILE + GD.TILE_GAP) + 8 + 30 + 8 + 34

local TIP = {
    buffs   = "Alle Buffs, die kein eigenes Feld haben – als Reihe.",
    debuffs = "Schwächungszauber auf dem Mitspieler – als Reihe.",
    role    = "Tank, Heiler oder Schaden, wenn eine Rolle zugewiesen ist.",
    leader  = "Krone beim Gruppenleiter.",
    mark    = "Totenkopf, Kreuz und die anderen Zielmarkierungen.",
    missing = "Rot: wem dein Gruppenbuff fehlt. Gelesen außerhalb des Kampfes.",
}
local ICON = {
    role = K.MEDIA .. "icon_plus", leader = K.MEDIA .. "icon_leader",
    mark = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8",
}

local function Opt(k) return K.Get(KEY, k) end

function GD.Label(id)
    if id == "row" then return "Reihe deiner Zauber" end
    if GP.FIXED[id] then return GP.FIXED[id].label end
    local s = GF.HotSpell(GP.HotIndex(id))
    return s and (GF.SpellName(s) or ("Zauber " .. s)) or "Leer"
end

--------------------------------------------------
-- Zauber zum Hineinziehen
--------------------------------------------------
-- Zuerst die Vorschlaege der Klasse, dann, was im Zauberbuch hilfreich ist:
-- Forever hat eigene Zauber, die keine Liste aus Classic kennt.
function GD.Spells()
    local out, seen = {}, {}
    local function add(id, own)
        if type(id) ~= "number" then return end
        local name = GF.SpellName(id)
        local k = name or id
        if seen[k] then return end
        seen[k] = true
        out[#out + 1] = { id = id, name = name or ("Zauber " .. id), own = own }
    end
    for _, id in ipairs(GF.ClassHots()) do add(id, true) end
    local CC = WeintCodex.UIClickCast
    local book = CC and CC.Spellbook and CC.Spellbook(true) or {}
    for _, sp in ipairs(book) do add(sp.id, false) end
    return out
end

--------------------------------------------------
-- Einrasten
--------------------------------------------------
-- Kanten, Mitte, der alte Abstand ueber der Kraftleiste - und die Kanten der
-- anderen Symbole. best/guide stehen ausserhalb: kein Garbage je Bild.
local bestD, bestV, bestG
local function Try(v, target, guide)
    local d = math.abs(v - target)
    if d < bestD then bestD, bestV, bestG = d, target, guide end
end

-- Liefert links, oben und die Hilfslinien (nil = keine).
function GD.Snap(id, left, top, bw, bh, w, h)
    local pad = GP.INSET
    bestD, bestV, bestG = GD.SNAP, nil, nil
    Try(left, pad, 0)
    Try(left, w - bw - pad, w)
    Try(left, (w - bw) / 2, w / 2)
    -- Die Reihe rastet nicht an sich selbst ein.
    local function Other(o) return o ~= id and GP.Active(o) and not (id == "row" and GP.InRow(o)) end
    for _, o in ipairs(GP.IDS) do
        if Other(o) then
            local l, _, ow = GP.Rect(o, w, h)
            Try(left, l, l)
            Try(left, l + ow - bw, l + ow)
            Try(left, l + ow + 1, l + ow)
            Try(left, l - bw - 1, l)
        end
    end
    local x, gx = bestV or left, bestG
    bestD, bestV, bestG = GD.SNAP, nil, nil
    Try(top, pad, 0)
    Try(top, h - bh - pad, h)
    Try(top, h - bh - GP.PowerHeight() - 3, h - GP.PowerHeight())
    Try(top, (h - bh) / 2, h / 2)
    for _, o in ipairs(GP.IDS) do
        if Other(o) then
            local _, t, _, oh = GP.Rect(o, w, h)
            Try(top, t, t)
            Try(top, t + oh - bh, t + oh)
            Try(top, t + oh + 1, t + oh)
            Try(top, t - bh - 1, t)
        end
    end
    return x, bestV or top, gx, bestG
end

-- Erster freier Platz fuer einen Klick statt Ziehen: rechts, links, Mitte,
-- dann die Ecken. Ist alles belegt, die Mitte.
local SPOTS = { { 1, 0.5 }, { 0, 0.5 }, { 0.5, 0.5 }, { 1, 0 }, { 0.25, 0.5 }, { 0.75, 0.5 }, { 1, 1 }, { 0, 1 }, { 0.5, 0 }, { 0.5, 1 }, { 0, 0 } }
function GD.FreeSpot(id, w, h)
    local bw, bh = GP.Extent(id)
    local pad = GP.INSET
    for _, s in ipairs(SPOTS) do
        local l = pad + s[1] * math.max(0, w - bw - 2 * pad)
        local t = pad + s[2] * math.max(0, h - bh - 2 * pad - GP.PowerHeight() - 1)
        local free = true
        for _, o in ipairs(GP.IDS) do
            if o ~= id and GP.Active(o) then
                local ol, ot, ow, oh = GP.Rect(o, w, h)
                if l < ol + ow and ol < l + bw and t < ot + oh and ot < t + bh then free = false break end
            end
        end
        if free then return l, t end
    end
    return (w - bw) / 2, (h - bh) / 2
end

--------------------------------------------------
-- Hinweis, wenn das Angeordnete gar nicht zu sehen waere
--------------------------------------------------
function GD.Warning()
    if not K.IsActive(KEY) then
        return "Die Gruppenrahmen von WeintCodex sind aus – was du hier anordnest, siehst du erst, wenn sie an sind."
    end
    if Opt("source") == "game" then
        return "Du nutzt die Rahmen des Spiels; dort bestimmt das Spiel die Plätze. Umstellen: „Allgemein“ → Rahmen → „Eigene Rahmen“."
    end
    if K.InCombat() then return "Im Kampf ändert sich nichts an den Rahmen – es greift danach." end
    return nil
end

--------------------------------------------------
-- Bau
--------------------------------------------------

local function Flat(f, col, radius, backdrop)
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(f)
    bg:SetColorTexture(unpack(col))
    WeintCodex.CutCorners(f, radius or 8, backdrop or "bgDark")
    return bg
end

function GD.Build(parent, width)
    local w = CreateFrame("Frame", nil, parent)
    w:SetSize(width, GD.HEIGHT)
    w.tiles, w.chips, w.handles = {}, {}, {}
    -- Zustand in einer eigenen Tabelle, nicht am Rahmen: sel = gewaehltes
    -- Symbol, kind = Gruppe oder Schlachtzug, undo = fruehere Staende.
    local st = { kind = "party", undo = {} }
    w.state = st
    local ac = C.accent

    ------------------------------------------------ Kopf
    local function Head(text, tip, x, fn, wide)
        local b = WeintCodex.CreateButton(w, { text = text, kind = "secondary", height = 28, size = 11, width = wide, tooltip = tip, onClick = fn })
        b:SetPoint("TOPRIGHT", w, "TOPRIGHT", x, 0)
        return b
    end
    w.kinds = {}
    for i, k in ipairs({ { "party", "Gruppe" }, { "raid", "Schlachtzug" } }) do
        local b = WeintCodex.CreateButton(w, { text = k[2], kind = "secondary", height = 28, size = 11, width = 104,
            tooltip = "Derselbe Platz, andere Rahmengröße – so sieht es dort aus.",
            onClick = function() st.kind = k[1] w.Sync() end })
        b:SetPoint("TOPLEFT", w, "TOPLEFT", (i - 1) * 110, 0)
        b._line = b:CreateTexture(nil, "ARTWORK")
        b._line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 10, 0)
        b._line:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -10, 0)
        b._line:SetHeight(2)
        b._line:SetColorTexture(ac[1], ac[2], ac[3], 1)
        w.kinds[k[1]] = b
    end
    w.reset = Head("Zurücksetzen", "Alle Plätze, Größen und Felder wie ausgeliefert. „Rückgängig“ holt deine Anordnung zurück.", 0,
        function() w.Remember() GP.Reset() st.sel = nil w.Sync() end, 112)
    w.back = Head("Rückgängig", "Den letzten Schritt zurücknehmen.", -118, function() w.Undo() end, 104)
    w.show = Head("Beispielgruppe", "Fünf Beispielspieler an deinen echten Rahmen – nur solange du allein bist. Noch ein Klick: wieder weg.", -228,
        function()
            local on = not GF.TestShown()
            GF.ShowTest(on, 5)
            st.test = GF.TestShown()
            if on and not st.test then w.Say("Geht nur allein und mit den eigenen Gruppenrahmen.") else w.Sync() end
        end, 124)

    ------------------------------------------------ Buehne
    local stage = CreateFrame("Frame", nil, w)
    w.stage = stage
    stage:SetPoint("TOPLEFT", w, "TOPLEFT", 0, -38)
    stage:SetSize(width - GD.TOOLS_W - 10, GD.STAGE_H)
    Flat(stage, C.surface1, 12)
    stage:EnableMouse(true)
    stage:SetScript("OnMouseDown", function() st.sel = nil w.Sync() end)
    w.btn = GF.PreviewButton(stage)
    w.btn:SetPoint("CENTER", stage, "CENTER", 0, 0)
    -- Hilfslinien ueber den ganzen Rahmen hinaus.
    local over = CreateFrame("Frame", nil, w.btn)
    over:SetAllPoints(w.btn)
    over:SetFrameLevel((K.Plain(w.btn:GetFrameLevel()) or 1) + 14 + 8 * (#GP.IDS + 2))
    over:EnableMouse(false)
    w.over = over
    local function Line()
        local t = over:CreateTexture(nil, "OVERLAY")
        t:SetColorTexture(ac[1], ac[2], ac[3], 0.9)
        t:Hide()
        return t
    end
    w.gx, w.gy = Line(), Line()
    w.gx:SetWidth(0.5)
    w.gy:SetHeight(0.5)
    w.stageText = K.NewText(stage, 11)
    w.stageText:SetPoint("BOTTOM", stage, "BOTTOM", 0, 8)
    w.stageText:SetWidth(stage:GetWidth() - 20)
    w.stageText:SetWordWrap(false)
    w.stageText:SetTextColor(unpack(C.textDim))

    ------------------------------------------------ Schatten beim Ziehen
    w.ghost = CreateFrame("Frame", nil, UIParent)
    w.ghost:SetFrameStrata("TOOLTIP")
    w.ghost:EnableMouse(false)
    w.ghost:Hide()

    ------------------------------------------------ Werkzeuge
    local tools = CreateFrame("Frame", nil, w)
    tools:SetPoint("TOPRIGHT", w, "TOPRIGHT", 0, -38)
    tools:SetSize(GD.TOOLS_W, GD.STAGE_H)
    Flat(tools, C.surface2, 12)
    w.tools = tools
    tools.title = K.NewText(tools, 13)
    tools.title:SetPoint("TOPLEFT", tools, "TOPLEFT", 14, -12)
    tools.title:SetWidth(GD.TOOLS_W - 28)
    tools.title:SetJustifyH("LEFT")
    tools.title:SetWordWrap(false)
    tools.hint = K.NewText(tools, 11)
    tools.hint:SetPoint("TOPLEFT", tools, "TOPLEFT", 14, -34)
    tools.hint:SetWidth(GD.TOOLS_W - 28)
    tools.hint:SetJustifyH("LEFT")
    tools.hint:SetJustifyV("TOP")
    tools.hint:SetTextColor(unpack(C.textMuted))
    tools.hint:SetText("Klick auf ein Symbol im Bild wählt es aus.\n\nZiehen verschiebt es und rastet ein, mit Umschalt frei.\n\nZauber auf Zauber: Plätze tauschen.\n\nAus dem Rahmen gezogen oder rechts geklickt: weg.")
    -- Platz: neun Felder, wie sie im Rahmen liegen.
    tools.spots = {}
    for i = 1, 9 do
        local b = CreateFrame("Button", nil, tools)
        b:SetSize(26, 20)
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        b:SetPoint("TOPLEFT", tools, "TOPLEFT", 14 + col * 29, -56 - row * 23)
        b.bg = b:CreateTexture(nil, "BACKGROUND")
        b.bg:SetAllPoints(b)
        b.dot = b:CreateTexture(nil, "ARTWORK")
        b.dot:SetSize(6, 6)
        b.dot:SetPoint(GF.HOT_POSITIONS[i], b, GF.HOT_POSITIONS[i], col == 0 and 3 or (col == 2 and -3 or 0), row == 0 and -3 or (row == 2 and 3 or 0))
        b:SetScript("OnClick", function() w.MoveTo(i) end)
        b:SetScript("OnEnter", function(self)
            _G.GameTooltip:SetOwner(self, "ANCHOR_TOP")
            _G.GameTooltip:SetText(GF.HOT_POS_TEXT[GF.HOT_POSITIONS[i]], 1, 1, 1)
            _G.GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() _G.GameTooltip:Hide() end)
        tools.spots[i] = b
    end
    tools.spotText = K.NewText(tools, 11)
    tools.spotText:SetPoint("TOPLEFT", tools, "TOPLEFT", 14, -38)
    tools.spotText:SetTextColor(unpack(C.textDim))
    tools.spotText:SetText("Platz")
    tools.sizeText = K.NewText(tools, 11)
    tools.sizeText:SetPoint("TOPLEFT", tools, "TOPLEFT", 14, -138)
    tools.sizeText:SetTextColor(unpack(C.textDim))
    local function Step(text, x, d)
        local b = WeintCodex.CreateButton(tools, { text = text, kind = "secondary", height = 24, width = 28, size = 13, radius = 6,
            backdrop = "surface2", onClick = function() w.Resize(d) end })
        b:SetPoint("TOPRIGHT", tools, "TOPRIGHT", x, -132)
        return b
    end
    tools.minus, tools.plus = Step("–", -46, -1), Step("+", -14, 1)
    tools.remove = WeintCodex.CreateButton(tools, { text = "Vom Rahmen nehmen", kind = "danger", border = false, height = 28,
        width = GD.TOOLS_W - 28, size = 11, backdrop = "surface2", onClick = function() if st.sel then w.Remove(st.sel) end end })
    tools.remove:SetPoint("BOTTOMLEFT", tools, "BOTTOMLEFT", 14, 12)

    ------------------------------------------------ Schritte
    function w.Remember()
        st.undo[#st.undo + 1] = GP.Snapshot()
        if #st.undo > GD.UNDO then table.remove(st.undo, 1) end
    end
    function w.Undo()
        local s = table.remove(st.undo)
        if not s then return end
        GP.Restore(s)
        if st.sel and not GP.Active(st.sel) then st.sel = nil end
        w.Sync()
    end
    function w.Size() return w.btn:GetWidth(), w.btn:GetHeight() end
    function w.Remove(id)
        w.Remember()
        GP.Batch(function()
            if id == "row" then GP.RowSplit(w.Size()) else GP.Turn(id, false) end
        end)
        if st.sel == id then st.sel = nil end
        w.Sync()
    end
    function w.Resize(d)
        if not st.sel then return end
        local s = GP.Size(st.sel)
        if s + d < GP.SIZE_MIN or s + d > GP.SIZE_MAX then return end
        w.Remember()
        GP.Batch(function() GP.SetSize(st.sel, s + d) end)
        w.Sync()
    end
    -- Eines der neun Felder: an der Kante mit dem gewohnten Abstand.
    function w.MoveTo(i)
        if not st.sel then return end
        local fw, fh = w.Size()
        -- Ein Zauber der Reihe hat keinen eigenen Platz: es wandert die Reihe.
        local id = GP.InRow(st.sel) and "row" or st.sel
        local bw, bh = GP.Extent(id, fw)
        local col, row, pad = (i - 1) % 3, math.floor((i - 1) / 3), GP.INSET
        local l = col == 0 and pad or (col == 2 and fw - bw - pad or (fw - bw) / 2)
        local t = row == 0 and pad or (row == 2 and fh - bh - GP.PowerHeight() - 3 or (fh - bh) / 2)
        -- Fuellt es den Rahmen fast aus, zaehlt der Rand mehr als der Abstand:
        -- sonst laege "links" im breiteren oder schmaleren Rahmen rechts.
        local x, y = GP.ToShare(id, l, t, fw, fh)
        if fw - bw < 2 * pad + 1 then x = col / 2 end
        if fh - bh < 2 * pad + 1 then y = row / 2 end
        w.Remember()
        GP.Batch(function() GP.Place(id, x, y) end)
        w.Sync()
    end
    -- Ablegen. id nil: der Zauber kommt in ein freies Feld. Liefert die Kennung.
    function w.Put(id, spell, left, top)
        local known = spell and GP.HotOf(spell)
        if not id then
            id = known or GP.FreeHot()
            if not id then w.Say("Alle acht Felder sind belegt – nimm erst eines vom Rahmen.") return nil end
        end
        w.Remember()
        GP.Batch(function()
            if spell and not known then GP.SetHot(id, spell)
            elseif id == "row" then -- nur der Platz
            elseif GP.HotIndex(id) then K.Set(KEY, "hots", true)
            else GP.Turn(id, true) end
            if known and not left then return end   -- nur wieder eingeschaltet
            local fw, fh = w.Size()
            if not left and GP.Active("row") then   -- es gibt eine Reihe: hinten anstellen
                GP.SetRow(GP.RowWith(GP.HotIndex(id), 99))
                return
            end
            GP.RowDrop(id)
            if not left then left, top = GD.FreeSpot(id, fw, fh) end
            GP.Place(id, GP.ToShare(id, left, top, fw, fh))
        end)
        st.sel = id
        w.Sync()
        return id
    end
    -- In die Reihe, an die Stelle, die beim Ziehen frei wurde.
    function w.PutRow(id, spell, order)
        local text = table.concat(order, ",")
        st.sel = id
        if not spell and text == table.concat(GP.RowShown(), ",") then w.Sync() return id end
        w.Remember()
        GP.Batch(function()
            if spell and not GP.HotOf(spell) then GP.SetHot(id, spell) end
            GP.SetRow(order)
        end)
        w.Sync()
        return id
    end
    -- Auf einen anderen Zauber gelegt: tauschen - oder ersetzen, wenn der
    -- gezogene noch keinen Platz hat.
    function w.PutOn(id, spell, target)
        w.Remember()
        GP.Batch(function()
            if id then GP.Swap(id, target) else GP.SetHot(target, spell) end
        end)
        st.sel = target
        w.Sync()
        return target
    end
    function w.Row()
        if GP.Active("row") then w.Remove("row") return end
        w.Remember()
        local ok
        GP.Batch(function() ok = GP.RowMake(w.Size()) end)
        if not ok then
            table.remove(st.undo)
            w.Say("Leg zuerst einen Zauber auf den Rahmen.")
            return
        end
        st.sel = "row"
        w.Sync()
    end
    function w.Say(text) st.note = text w.Sync() st.note = nil end

    ------------------------------------------------ Ziehen
    local drag = {}
    w.drag = drag
    -- Zeiger in Einheiten des Rahmens, von oben links.
    function w.Cursor()
        local b = w.btn
        local s, l, t = K.Plain(b:GetEffectiveScale()), K.Plain(b:GetLeft()), K.Plain(b:GetTop())
        local x, y = _G.GetCursorPosition()
        x, y = K.Plain(x), K.Plain(y)
        if not (s and s > 0 and l and t and x and y) then return nil end
        return x / s - l, t - y / s
    end
    local function Guide(tex, vertical, at)
        if not at then tex:Hide() return end
        tex:ClearAllPoints()
        if vertical then
            tex:SetPoint("TOP", over, "TOPLEFT", at, 8)
            tex:SetPoint("BOTTOM", over, "BOTTOMLEFT", at, -8)
        else
            tex:SetPoint("LEFT", over, "TOPLEFT", -8, -at)
            tex:SetPoint("RIGHT", over, "TOPRIGHT", 8, -at)
        end
        tex:Show()
    end
    -- Griffe der eigenen Zauber (und der Reihe) an ihren Platz, auch waehrend
    -- des Ziehens. l, t: die Reihe haengt gerade am Zeiger.
    function w.PlaceHots(l, t)
        local fw, fh = w.Size()
        for i = 1, GP.HOTS do
            local id = GP.IDS[i]
            local h = w.handles[id]
            if h and GP.Active(id) then
                local x, y = GP.Rect(id, fw, fh)
                if l and GP.InRow(id) then
                    local cx, cy = GP.RowCell(i)
                    x, y = l + cx, t + cy
                end
                h:ClearAllPoints()
                h:SetPoint("TOPLEFT", w.btn, "TOPLEFT", x, -y)
            end
        end
        w.grip:SetShown(GP.Active("row"))
        if GP.Active("row") then
            local x, _, bw = GP.Rect("row", fw, fh)
            w.grip:ClearAllPoints()
            w.grip:SetPoint("BOTTOM", w.btn, "TOPLEFT", ((l or x) + bw / 2) * (st.scale or 1), 5)
        end
    end

    -- Beim Losziehen eines Zaubers: wo die Plaetze der Reihe liegen, wenn er
    -- dabei ist. Steht fuer die ganze Bewegung fest, sonst zittert es.
    local function RowSlots()
        drag.slots, drag.field = nil, nil
        if not GP.Active("row") or not (drag.spell or GP.HotIndex(drag.id)) then return end
        local id = drag.id or GP.FreeHot()
        if not id then return end
        local n = GP.HotIndex(id)
        drag.field = n
        local base = GP.InRow(id) and GP.RowShown() or GP.RowWith(n, 99)
        GP.preview, GP.guest = base, n
        local fw, fh = w.Size()
        local l, t, bw, bh = GP.Rect("row", fw, fh)
        local s = {}
        for k, i in ipairs(base) do
            local cx, cy = GP.RowCell(i)
            local half = GP.Size(GP.IDS[i]) / 2
            s[k] = { l + cx + half, t + cy + half }
        end
        GP.preview, GP.guest = nil, nil
        drag.slots, drag.rl, drag.rt, drag.rr, drag.rb = s, l, t, l + bw, t + bh
        drag.without = GP.RowWith(n)
    end
    -- Naechster Platz der Reihe unter dem Mittelpunkt, nil = daneben.
    local function RowSlot(cx, cy)
        if not drag.slots then return nil end
        if cx < drag.rl - 5 or cx > drag.rr + 5 or cy < drag.rt - 2 or cy > drag.rb + 2 then return nil end
        local best, at = math.huge, nil
        for k, s in ipairs(drag.slots) do
            local d = (cx - s[1]) ^ 2 + (cy - s[2]) ^ 2
            if d < best then best, at = d, k end
        end
        return at
    end
    -- Freier Zauber unter dem Mittelpunkt: Kandidat zum Tauschen.
    local function Under(cx, cy, fw, fh)
        if not (drag.spell or GP.HotIndex(drag.id)) then return nil end
        for i = 1, GP.HOTS do
            local o = GP.IDS[i]
            if o ~= drag.id and GP.Active(o) and not GP.InRow(o) then
                local l, t, bw, bh = GP.Rect(o, fw, fh)
                if cx >= l and cx <= l + bw and cy >= t and cy <= t + bh then return o, l + bw / 2, t + bh / 2 end
            end
        end
    end
    -- Reihe umgruppieren, waehrend gezogen wird (nur bei Wechsel der Stelle).
    local function Shuffle(k)
        if not drag.slots or drag.k == k and drag.order then return end
        drag.k = k
        local order = {}
        for _, i in ipairs(drag.without) do order[#order + 1] = i end
        if k then table.insert(order, k, drag.field) end
        drag.order = order
        GP.preview, GP.guest = order, drag.field
        w.PlaceHots()
        GP.preview, GP.guest = nil, nil
        if drag.handle then drag.handle:SetAlpha(k and 0.3 or 0) end
    end
    local function SayDrag(what)
        if what == drag.said then return end
        drag.said = what
        local text = "Loslassen: hier ablegen"
        if what == "out" then text = drag.handle and "Loslassen: vom Rahmen nehmen" or "Auf den Rahmen ziehen"
        elseif what == "row" then text = "Loslassen: an dieser Stelle der Reihe"
        elseif what == "move" then text = "Ganze Reihe verschieben"
        elseif what ~= "free" then
            text = drag.id and ("Loslassen: Platz tauschen mit " .. GD.Label(what)) or ("Loslassen: ersetzt " .. GD.Label(what))
        end
        w.stageText:SetText(text)
    end

    local function Move()
        local x, y = w.Cursor()
        if not x then return end
        if not drag.on then
            if math.abs(x - drag.x0) + math.abs(y - drag.y0) < 1.5 then return end
            drag.on = true
            local e = K.Plain(w.btn:GetEffectiveScale()) or 1
            local u = K.Plain(UIParent:GetEffectiveScale()) or 1
            w.ghost:SetScale(e / u)
            GP.Draw(w.ghost, drag.id or GP.FreeHot() or "hot1", drag.spell, 0, "RIGHT")
            w.ghost:Show()
            RowSlots()
            if drag.handle and drag.id ~= "row" then drag.handle:SetAlpha(0.15) end
            _G.GameTooltip:Hide()
        end
        local fw, fh = w.Size()
        local bw, bh = w.ghost:GetWidth(), w.ghost:GetHeight()
        local l, t = x - drag.dx, y - drag.dy
        local whole = drag.id == "row"
        drag.out = not whole and (x < -GD.OUT or y < -GD.OUT or x > fw + GD.OUT or y > fh + GD.OUT)
        local free = _G.IsShiftKeyDown and K.Bool(_G.IsShiftKeyDown(), false)
        local gx, gy
        drag.over, drag.overK = nil, nil
        if not drag.out and not free and not whole then
            local cx, cy = l + bw / 2, t + bh / 2
            drag.overK = RowSlot(cx, cy)
            if not drag.overK then
                local o, ox, oy = Under(cx, cy, fw, fh)
                if o then drag.over, l, t = o, ox - bw / 2, oy - bh / 2 end
            end
        end
        if not drag.out and not drag.overK and not drag.over then
            l = math.max(0, math.min(math.max(0, fw - bw), l))
            t = math.max(0, math.min(math.max(0, fh - bh), t))
            if not free then
                l, t, gx, gy = GD.Snap(drag.id or "", l, t, bw, bh, fw, fh)
                l = math.max(0, math.min(math.max(0, fw - bw), l))
                t = math.max(0, math.min(math.max(0, fh - bh), t))
            end
        end
        drag.l, drag.t = l, t
        w.ghost:ClearAllPoints()
        w.ghost:SetPoint("TOPLEFT", w.btn, "TOPLEFT", l, -t)
        w.ghost:SetAlpha(drag.out and 0.45 or 1)
        Guide(w.gx, true, gx)
        Guide(w.gy, false, gy)
        Shuffle(drag.overK)
        if whole then w.PlaceHots(l, t) end
        if drag.over ~= drag.lit then
            local a, b = drag.lit and w.handles[drag.lit], drag.over and w.handles[drag.over]
            if a then a.ring:SetShown(st.sel == drag.lit) end
            if b then b.ring:SetShown(true) end
            drag.lit = drag.over
        end
        SayDrag(whole and "move" or (drag.out and "out") or (drag.overK and "row") or drag.over or "free")
    end
    w.Move = Move
    function w.Begin(id, spell, handle)
        local x, y = w.Cursor()
        if not x then return end
        drag.id, drag.spell, drag.handle, drag.active = id, spell, handle, true
        drag.on, drag.out, drag.said, drag.x0, drag.y0 = false, false, nil, x, y
        drag.over, drag.overK, drag.lit, drag.k, drag.order, drag.slots = nil, nil, nil, nil, nil, nil
        if handle then
            local l, t = GP.Rect(id, w.Size())
            drag.dx, drag.dy = x - l, y - t
        else
            local bw, bh = GP.Extent(id or GP.FreeHot() or "hot1")
            drag.dx, drag.dy = bw / 2, bh / 2
        end
        w:SetScript("OnUpdate", Move)
    end
    -- Liefert true, wenn wirklich gezogen wurde (sonst war es ein Klick).
    function w.Finish(cancel)
        w:SetScript("OnUpdate", nil)
        if not drag.active then return false end
        drag.active = false
        w.ghost:Hide()
        w.gx:Hide()
        w.gy:Hide()
        if not drag.on then return false end
        if drag.handle then drag.handle:SetAlpha(1) end
        if cancel then w.Sync() return true end
        if drag.out then
            if drag.handle then w.Remove(drag.id) else w.Sync() end
        elseif drag.overK then
            w.PutRow(GP.IDS[drag.field], drag.spell, drag.order)
        elseif drag.over then
            w.PutOn(drag.id, drag.spell, drag.over)
        else
            w.Put(drag.id, drag.spell, drag.l, drag.t)
        end
        return true
    end
    w:SetScript("OnHide", function()
        w.Finish(true)
        if st.test then st.test = nil GF.ShowTest(false) end
    end)

    ------------------------------------------------ Griffe im Bild
    local function Handle(id)
        local h = CreateFrame("Frame", nil, w.btn)
        -- Je Symbol eigene Ebenen: sonst stuende die Restzeit des einen im Bild
        -- des anderen.
        for i, x in ipairs(GP.IDS) do
            if x == id then h:SetFrameLevel((K.Plain(w.btn:GetFrameLevel()) or 1) + 14 + 8 * (#GP.IDS - i)) end
        end
        h:EnableMouse(true)
        h.wcId = id
        h.mark = CreateFrame("Frame", nil, h)
        h.mark:SetAllPoints(h)
        h.mark:SetFrameLevel((K.Plain(h:GetFrameLevel()) or 1) + 7)
        h.mark:EnableMouse(false)
        h.ring = K.Border(h.mark, 1, ac[1], ac[2], ac[3], 1, "OVERLAY")
        h.ring:SetShown(false)
        h:SetScript("OnMouseDown", function(_, button)
            if button == "RightButton" then w.Remove(id) return end
            st.sel = id
            w.Sync()
            w.Begin(id, nil, h)
        end)
        h:SetScript("OnMouseUp", function() w.Finish() end)
        h:SetScript("OnEnter", function(self)
            if drag.active then return end
            self.ring:SetShown(true)
            local tip = _G.GameTooltip
            tip:SetOwner(self, "ANCHOR_TOP")
            tip:SetText(GD.Label(id), 1, 1, 1)
            local d = C.textMuted
            tip:AddLine(TIP[id] or "Dein Zauber, solange er auf dem Mitspieler liegt.", d[1], d[2], d[3], true)
            tip:AddLine(GP.InRow(id) and "Ziehen: Reihenfolge ändern · aus der Reihe ziehen: eigener Platz · Rechtsklick: vom Rahmen nehmen"
                or "Ziehen: verschieben · Rechtsklick: vom Rahmen nehmen", ac[1], ac[2], ac[3], true)
            tip:Show()
        end)
        h:SetScript("OnLeave", function(self) self.ring:SetShown(st.sel == id) _G.GameTooltip:Hide() end)
        w.handles[id] = h
        return h
    end

    ------------------------------------------------ Griff der ganzen Reihe
    -- Ueber dem Rahmen, nicht darauf: er soll keinem Symbol im Weg sein.
    w.grip = CreateFrame("Frame", nil, stage)
    w.grip:SetSize(74, 17)
    w.grip:SetFrameLevel((K.Plain(stage:GetFrameLevel()) or 1) + 4)
    w.grip.bg = Flat(w.grip, C.surface3, 6, "surface1")
    w.grip.text = K.NewText(w.grip, 10)
    w.grip.text:SetPoint("CENTER", w.grip, "CENTER", 0, 0)
    w.grip.text:SetText("Reihe ziehen")
    w.grip:EnableMouse(true)
    w.grip:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        st.sel = "row"
        w.Sync()
        w.Begin("row", nil, w.grip)
    end)
    w.grip:SetScript("OnMouseUp", function() w.Finish() end)
    w.grip:SetScript("OnEnter", function(self)
        if drag.active then return end
        local tip = _G.GameTooltip
        tip:SetOwner(self, "ANCHOR_TOP")
        tip:SetText("Ganze Reihe", 1, 1, 1)
        tip:AddLine("Ziehen: alle Zauber zusammen verschieben · Klick: Platz und Größe für alle", ac[1], ac[2], ac[3], true)
        tip:Show()
    end)
    w.grip:SetScript("OnLeave", function() _G.GameTooltip:Hide() end)

    ------------------------------------------------ Zauber
    local y0 = 38 + GD.STAGE_H + 10
    w.spellText = K.NewText(w, 12)
    w.spellText:SetPoint("TOPLEFT", w, "TOPLEFT", 0, -y0)
    w.spellText:SetWidth(width - 134)
    w.rowBtn = WeintCodex.CreateButton(w, { text = "In eine Reihe", kind = "secondary", height = 22, size = 11, width = 124, radius = 6,
        tooltip = "Legt alle eigenen Zauber nebeneinander. Die Reihenfolge änderst du durch Ziehen, die anderen rücken zur Seite. Noch ein Klick löst die Reihe auf.",
        onClick = function() w.Row() end })
    w.rowBtn:SetPoint("TOPRIGHT", w, "TOPRIGHT", 0, -(y0 - 3))
    w.spellText:SetJustifyH("LEFT")
    w.spellText:SetWordWrap(false)
    local perRow = math.floor((width + GD.TILE_GAP) / (GD.TILE + GD.TILE_GAP))
    w.cap = perRow * GD.TILE_ROWS
    local function Tile(i)
        local t = CreateFrame("Button", nil, w)
        t:SetSize(GD.TILE, GD.TILE)
        t:SetPoint("TOPLEFT", w, "TOPLEFT", ((i - 1) % perRow) * (GD.TILE + GD.TILE_GAP),
            -(y0 + 20 + math.floor((i - 1) / perRow) * (GD.TILE + GD.TILE_GAP)))
        t.icon = t:CreateTexture(nil, "ARTWORK")
        t.icon:SetAllPoints(t)
        t.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        t.ring = K.Border(t, 2, ac[1], ac[2], ac[3], 1, "OVERLAY")
        t:SetScript("OnMouseDown", function(self, button)
            if button == "LeftButton" and self.spell then w.Begin(GP.HotOf(self.spell.id), self.spell.id) end
        end)
        t:SetScript("OnMouseUp", function(self, button)
            if button ~= "LeftButton" or w.Finish() or not self.spell then return end
            -- Klick: schon auf dem Rahmen = auswaehlen, sonst an den ersten freien Platz.
            local id = Opt("hots") and GP.HotOf(self.spell.id)
            if id then st.sel = id w.Sync() else w.Put(nil, self.spell.id) end
        end)
        t:SetScript("OnEnter", function(self)
            if drag.active or not self.spell then return end
            local tip = _G.GameTooltip
            tip:SetOwner(self, "ANCHOR_TOP")
            if tip.SetSpellByID then tip:SetSpellByID(self.spell.id) else tip:SetText(self.spell.name, 1, 1, 1) end
            local d = C.textMuted
            if not self.spell.own then
                tip:AddLine("Zu sehen ist nur, was auf dem Mitspieler liegen bleibt – eine reine Heilung zeigt nichts.", d[1], d[2], d[3], true)
            end
            tip:AddLine("Auf den Rahmen ziehen – oder klicken", ac[1], ac[2], ac[3])
            tip:Show()
        end)
        t:SetScript("OnLeave", function() _G.GameTooltip:Hide() end)
        return t
    end

    ------------------------------------------------ Symbole des Rahmens
    local n = #GP.FIXED_ORDER
    local cw = math.floor((width - (n - 1) * 6) / n)
    for _, id in ipairs(GP.FIXED_ORDER) do
        local b = CreateFrame("Button", nil, w)
        b:SetSize(cw, 30)
        b.bg = Flat(b, C.surface2, 8)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(16, 16)
        b.icon:SetPoint("LEFT", b, "LEFT", 8, 0)
        b.text = K.NewText(b, 11)
        b.text:SetPoint("LEFT", b, "LEFT", 29, 0)
        b.text:SetPoint("RIGHT", b, "RIGHT", -4, 0)
        b.text:SetJustifyH("LEFT")
        b.text:SetWordWrap(false)
        b.text:SetText(GP.FIXED[id].label)
        b:SetScript("OnMouseDown", function(_, button) if button == "LeftButton" then w.Begin(id) end end)
        b:SetScript("OnMouseUp", function(_, button)
            if button ~= "LeftButton" or w.Finish() then return end
            if not GP.Active(id) then
                w.Remember()
                GP.Batch(function() GP.Turn(id, true) end)
            end
            st.sel = id
            w.Sync()
        end)
        b:SetScript("OnEnter", function(self)
            if drag.active then return end
            local tip, d = _G.GameTooltip, C.textMuted
            tip:SetOwner(self, "ANCHOR_TOP")
            tip:SetText(GP.FIXED[id].label, 1, 1, 1)
            tip:AddLine(TIP[id], d[1], d[2], d[3], true)
            tip:AddLine(GP.Active(id) and "Klick: auswählen · Ziehen: verschieben" or "Klick: anzeigen · Ziehen: ablegen", ac[1], ac[2], ac[3])
            tip:Show()
        end)
        b:SetScript("OnLeave", function() _G.GameTooltip:Hide() end)
        w.chips[id] = b
    end
    w.foot = K.NewText(w, 11)
    w.foot:SetWidth(width)
    w.foot:SetJustifyH("LEFT")

    ------------------------------------------------ Zeichnen
    function w.Sync()
        if (drag.active and drag.on) or GF.hold then return end
        local fw, fh = GF.PreviewPaint(w.btn, st.kind)
        local scale = math.min(4, (stage:GetWidth() - 40) / fw, (GD.STAGE_H - 56) / fh)
        w.btn:SetScale(scale)
        st.scale = scale
        for k, b in pairs(w.kinds) do b._line:SetShown(k == st.kind) end
        for _, id in ipairs(GP.IDS) do
            local h = w.handles[id]
            if GP.Active(id) then
                h = h or Handle(id)
                local l, t, _, _, grow = GP.Rect(id, fw, fh)
                GP.Draw(h, id, nil, 0, grow, true)
                h:SetAlpha((id == "mark" or id == "missing") and st.sel ~= id and 0.5 or 1)
                h:ClearAllPoints()
                h:SetPoint("TOPLEFT", w.btn, "TOPLEFT", l, -t)
                h.ring:SetShown(st.sel == id)
                h:Show()
            elseif h then
                h:Hide()
            end
        end
        w.PlaceHots()
        if st.sel and not GP.Active(st.sel) then st.sel = nil end
        w.stageText:SetText(string.format("%d × %d im Spiel, hier vergrößert · blass: nur manchmal zu sehen", fw, fh))

        local id = st.sel
        local row = id and (id == "row" or GP.InRow(id)) or false
        for i = 1, GP.HOTS do   -- ganze Reihe gewaehlt: alle umrandet
            local h = w.handles[GP.IDS[i]]
            if h and id == "row" and GP.InRow(GP.IDS[i]) then h.ring:SetShown(true) end
        end
        local g = id == "row" and C.accentBright or C.textMuted
        w.grip.text:SetTextColor(g[1], g[2], g[3])
        w.rowBtn:SetText(GP.Active("row") and "Reihe auflösen" or "In eine Reihe")
        tools.spotText:SetText(row and "Platz der ganzen Reihe" or "Platz")
        tools.remove:SetText(id == "row" and "Reihe auflösen" or "Vom Rahmen nehmen")
        tools.hint:SetShown(not id)
        tools.title:SetText(id and GD.Label(id) or "Symbole anordnen")
        for i, b in ipairs(tools.spots) do
            b:SetShown(id and true or false)
            if id then
                local l, t, bw, bh = GP.Rect(row and "row" or id, fw, fh)
                local cx, cy = (l + bw / 2) / fw, (t + bh / 2) / fh
                local here = math.min(2, math.floor(cx * 3)) + 3 * math.min(2, math.floor(cy * 3)) + 1 == i
                local s = here and C.accentDim or C.surface3
                b.bg:SetColorTexture(s[1], s[2], s[3], 1)
                local d = here and C.textBright or C.textDim
                b.dot:SetColorTexture(d[1], d[2], d[3], 1)
            end
        end
        tools.spotText:SetShown(id and true or false)
        tools.sizeText:SetShown(id and true or false)
        tools.minus:SetShown(id and true or false)
        tools.plus:SetShown(id and true or false)
        tools.remove:SetShown(id and true or false)
        if id then tools.sizeText:SetText("Größe  " .. GP.Size(id) .. " px") end

        local spells = GD.Spells()
        w.spellText:SetText("Deine Zauber – auf den Rahmen ziehen oder anklicken"
            .. (#spells > w.cap and string.format(" (%d weitere passen nicht hierher)", #spells - w.cap) or ""))
        -- Die Symbole ruecken an die Zauber heran, wenn eine Reihe reicht.
        local rows = math.max(1, math.min(GD.TILE_ROWS, math.ceil(#spells / perRow)))
        local y1 = y0 + 20 + rows * (GD.TILE + GD.TILE_GAP) + 8
        for i, fid in ipairs(GP.FIXED_ORDER) do
            w.chips[fid]:ClearAllPoints()
            w.chips[fid]:SetPoint("TOPLEFT", w, "TOPLEFT", (i - 1) * (cw + 6), -y1)
        end
        w.foot:ClearAllPoints()
        w.foot:SetPoint("TOPLEFT", w, "TOPLEFT", 0, -(y1 + 38))
        for i = 1, math.min(#spells, w.cap) do
            local t = w.tiles[i] or Tile(i)
            w.tiles[i] = t
            t.spell = spells[i]
            t.icon:SetTexture(GP.SpellTexture(spells[i].id))
            local on = Opt("hots") and GP.HotOf(spells[i].id) and true or false
            t.ring:SetShown(on)
            t.icon:SetAlpha(on and 1 or 0.75)
            t:Show()
        end
        for i = math.min(#spells, w.cap) + 1, #w.tiles do w.tiles[i]:Hide() w.tiles[i].spell = nil end
        for fid, b in pairs(w.chips) do
            local on = GP.Active(fid)
            local list = GP.SAMPLE[fid]
            b.icon:SetTexture(ICON[fid] or GP.SpellTexture(list[1]))
            local a = on and C.surface3 or C.surface2
            b.bg:SetColorTexture(a[1], a[2], a[3], 1)
            local tc = st.sel == fid and C.accentBright or (on and C.textBright or C.textDim)
            b.text:SetTextColor(tc[1], tc[2], tc[3])
            b.icon:SetAlpha(on and 1 or 0.4)
            local G = WeintCodex.GameColors
            local ic = fid == "role" and G.roleHeal or (fid == "leader" and G.leader) or nil
            if ic then b.icon:SetVertexColor(ic[1], ic[2], ic[3], 1) end
        end
        w.back:SetAlpha(#st.undo > 0 and 1 or 0.4)
        local warn = st.note or GD.Warning()
        local fc = warn and C.warningBright or C.textDim
        w.foot:SetTextColor(fc[1], fc[2], fc[3])
        w.foot:SetText(warn or "Plätze gelten für Gruppe, Schlachtzug und Tanks. Zauber merkt sich jede Klasse für sich.")
    end
    w.Sync()
    return w
end

--------------------------------------------------
-- Seite „Symbole“ und der Weg von den Klickzaubern
--------------------------------------------------

function GD.BuildPage(B)
    B:Section("Symbole auf den Rahmen", "Was wo auf dem Namen deiner Mitspieler steht: Zauber oder Symbol in das Bild ziehen, verschieben, fertig. Bis zu acht eigene Zauber, auch im Kampf zu sehen.")
    B:Row({ type = "custom", height = GD.HEIGHT, create = function(parent, width) return GD.Build(parent, width) end }, nil)
    B:Section("Zauber")
    B:Row({ type = "toggle", label = "Zauber anzeigen", key = "hots",
            description = "Alle Ränge und die Gruppenfassung zählen. Intelligenz, Seelenstärke, Willen, Schattenschutz und Mal der Wildnis von jedem, alles andere nur von dir." },
          { type = "slider", label = "Größe der Zauber ohne eigene Größe", key = "hotSize", min = GP.SIZE_MIN, max = GP.SIZE_MAX, step = 1,
            format = function(v) return string.format("%d px", v) end, disabled = function() return not Opt("hots") end })
end

function GD.Open()
    local O = WeintCodex.UIOptions
    if O and O.Show then O.Show(KEY, O.PageIndex(KEY, "symbole")) end
end
