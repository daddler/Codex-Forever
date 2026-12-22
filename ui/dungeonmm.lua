--------------------------------------------------
-- WeintCodex :: Komfort - Lageplan der Dungeons (1.0.11.0)
--------------------------------------------------
-- Wunsch: "Bau die Karten fuer alle Dungeons. Das soll so aussehen wie das
-- Addon, was ich dir geschickt habe" (DungeonNav - ohne Lizenz, daraus ist
-- nichts uebernommen; nur die Idee: die Minikarten-Bilder, die das Spiel
-- fuer jede Instanz mitbringt, zu einer Draufsicht zusammensetzen).
--
-- Daten: data/dungeonminimap.lua (erzeugt von
-- .github/scripts/import_dungeonminimap.py aus den Dateien des
-- Forever-Clients). Gelaende als Kacheln zu 533,33 Yards, Gebaeude als
-- Bilder je Teil mit Lage, Groesse, Drehung und Hoehe; Ebenen nach Luecken
-- in der Hoehe.
--
-- Anzeige: Ebene 0 der Dungeonkarte (ui/dungeonmap.lua), vor den Bildern
-- der Ebenen des Spiels und den Zeichnungen. Ebenen waehlbar ("Alle" oder
-- eine); mit eigener Lage (ui/dungeonpos.lua) springt die Ebene mit, bis
-- man selbst eine waehlt. Bosse, deren Lage in Weltkoordinaten umrechenbar
-- ist (Grenzen der Karte bekannt), stehen auch hier.
--
-- Bildschirm: rechts = -Welt y, unten = -Welt x (Norden oben), in Yards.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIDungeonMM = {}

local MM = WeintCodex.UIDungeonMM
local K = WeintCodex.UIKit
local C = WeintCodex.Colors

MM.MARGIN = 40          -- Yards Rand um die Gebaeude
MM.TILE = 533.333333    -- Gelaendekachel
MM.FADE = 0.18          -- andere Ebenen, wenn eine gewaehlt ist
MM.LEVEL_BTN = 26
-- 1.0.11.0 (Wunsch: "Dann mach du das doch auch so" - Ebenen schraeg
-- uebereinander gestapelt): Ansicht um MM.ANGLE gedreht, nach hinten auf
-- MM.TILT gestaucht, jede hoehere Ebene um einen Abstand angehoben.
-- Schalter "Gestapelt"/"Flach" neben den Ebenen.
MM.ANGLE = math.rad(30)
MM.TILT = 0.55
MM.SPREAD = 0.42        -- Abstand der Ebenen: Anteil der gestauchten Hoehe, verteilt
-- 1.0.16.7 (Wunsch: "in einem Dungeon direkt die flache Karte als erstes
-- statt verschoben"): ab Werk flach; "Gestapelt" auf Knopfdruck.
MM.stacked = false

local function Data() return WeintCodex.DungeonMinimap end

-- Hat die Instanz einen Lageplan?
function MM.Has(inst)
    local d = Data()
    local m = d and d.MAPS and d.MAPS[inst]
    return m ~= nil and ((m.g and #m.g > 0) or (m.t and #m.t > 0))
end

function MM.Map(inst)
    local d = Data()
    return d and d.MAPS and d.MAPS[inst] or nil
end

-- Ausschnitt in Yards: Gebaeude mit Rand, sonst das Gelaende.
-- Ergebnis zwischengespeichert in der Kartentabelle (einmal je Sitzung).
function MM.Extent(m)
    if m._ext then return m._ext end
    -- Vom Import vorgegeben (um die grossen Gebaeude des Dungeons).
    if type(m.ext) == "table" and #m.ext == 4 then
        m._ext = { x0 = m.ext[1], y0 = m.ext[2], x1 = m.ext[3], y1 = m.ext[4] }
        return m._ext
    end
    local x0, y0, x1, y1
    local function Add(cx, cy, w, h)
        local r = math.sqrt(w * w + h * h) / 2
        x0 = x0 and math.min(x0, cx - r) or cx - r
        x1 = x1 and math.max(x1, cx + r) or cx + r
        y0 = y0 and math.min(y0, cy - r) or cy - r
        y1 = y1 and math.max(y1, cy + r) or cy + r
    end
    local g = m.g or {}
    for i = 1, #g, 9 do Add(g[i + 1], g[i + 2], g[i + 3], g[i + 4]) end
    if x0 then
        x0, y0, x1, y1 = x0 - MM.MARGIN, y0 - MM.MARGIN, x1 + MM.MARGIN, y1 + MM.MARGIN
    else
        local t = m.t or {}
        for i = 1, #t, 3 do Add(t[i + 1], t[i + 2], MM.TILE / 1.4143, MM.TILE / 1.4143) end
    end
    m._ext = { x0 = x0 or 0, y0 = y0 or 0, x1 = x1 or 1, y1 = y1 or 1 }
    return m._ext
end

-- Welt (x Norden, y Westen) -> Bildschirm in Yards.
function MM.WorldToScreen(x, y) return -y, -x end

-- Ebene zu einer Lage (Welt x, y, z): Teil, in dem man steht, sonst nil.
function MM.LevelAt(m, x, y, z)
    local sx, sy = MM.WorldToScreen(x, y)
    local g = m.g or {}
    local best, bestD
    for i = 1, #g, 9 do
        local cx, cy, w, h, rot = g[i + 1], g[i + 2], g[i + 3], g[i + 4], g[i + 5]
        local zmin, zmax = g[i + 6], g[i + 7]
        if type(z) ~= "number" or (z >= zmin - 3 and z <= zmax + 3) then
            -- in das ungedrehte Bild zurueckdrehen (Bild ist um rot gegen
            -- den Uhrzeigersinn gedreht; Bildschirm-y zeigt nach unten)
            local dx, dy = sx - cx, sy - cy
            local c, s = math.cos(rot), math.sin(rot)
            local ux, uy = dx * c - dy * s, dx * s + dy * c
            if math.abs(ux) <= w / 2 and math.abs(uy) <= h / 2 then
                local d = type(z) == "number" and math.abs(z - (zmin + zmax) / 2) or (zmax - zmin)
                if not bestD or d < bestD then best, bestD = g[i + 8], d end
            end
        end
    end
    return best
end

--------------------------------------------------
-- Zeichnen
--------------------------------------------------

local canvas, pool, levelBtns = nil, {}, {}
MM.pool = pool

local function Tex(i)
    local t = pool[i]
    if t then return t end
    t = canvas:CreateTexture(nil, "ARTWORK")
    pool[i] = t
    return t
end

-- Leinwand im Rahmen der Dungeonkarte (view.page), einmal.
function MM.Canvas(view)
    if canvas then return canvas end
    canvas = CreateFrame("Frame", nil, view.page)
    canvas:SetAllPoints(view.page)
    canvas:SetFrameLevel((K.Plain(view.page:GetFrameLevel()) or 1) + 1)
    if canvas.SetClipsChildren then canvas:SetClipsChildren(true) end
    if view.port.SetClipsChildren then view.port:SetClipsChildren(true) end
    canvas.bg = canvas:CreateTexture(nil, "BACKGROUND")
    canvas.bg:SetAllPoints(canvas)
    local s0 = C.surface0 or C.surface1
    canvas.bg:SetColorTexture(s0[1] * 0.6, s0[2] * 0.6, s0[3] * 0.6, 1)
    canvas:Hide()
    MM.canvas = canvas
    return canvas
end

-- Leiste der Ebenen unten links: "Alle", 1 .. n.
local function LevelBar(view, n)
    for i = 1, math.max(#levelBtns, n + 1) do
        local b = levelBtns[i]
        if i <= n + 1 and n > 1 then
            if not b then
                b = CreateFrame("Button", nil, view)
                b:SetSize(i == 1 and 44 or MM.LEVEL_BTN, 22)
                b.bg = b:CreateTexture(nil, "BACKGROUND")
                b.bg:SetAllPoints(b)
                b.text = K.NewText(b, 12)
                b.text:SetPoint("CENTER")
                b:SetScript("OnClick", function(self)
                    MM.SetLevel(self.level, true)
                end)
                levelBtns[i] = b
            end
            b.level = i - 1
            b.text:SetText(i == 1 and "Alle" or tostring(i - 1))
            b:ClearAllPoints()
            if i == 1 then
                b:SetPoint("BOTTOMLEFT", view.port, "BOTTOMLEFT", 8, 22)
            else
                b:SetPoint("LEFT", levelBtns[i - 1], "RIGHT", 4, 0)
            end
            b:SetFrameLevel((K.Plain(view:GetFrameLevel()) or 1) + 30)
            b:Show()
        elseif b then
            b:Hide()
        end
    end
end

local function PaintBar()
    local cur = MM.level or 0
    for _, b in ipairs(levelBtns) do
        if b:IsShown() then
            local on = b.level == cur
            -- Gold wie der Rest der Karte: ein Fenster des Spiels, eine Farbe.
            local a = on and ((WeintCodex.GameColors or {}).frameAccent or C.accent) or (C.surface2 or C.surface1)
            b.bg:SetColorTexture(a[1], a[2], a[3], on and 0.9 or 0.8)
            local tc = on and (C.ink or C.textNormal) or (C.textMuted or C.textNormal)
            b.text:SetTextColor(tc[1], tc[2], tc[3])
        end
    end
end

-- Ebene waehlen (0 = alle). by = true: vom Spieler (dann kein Mitspringen).
function MM.SetLevel(lv, byPlayer)
    MM.level = lv or 0
    if byPlayer then MM.manual = true end
    MM.Paint()
    PaintBar()
end

-- Farbe/Deckkraft je Teil nach gewaehlter Ebene.
function MM.Paint()
    local m = MM.cur
    if not (m and canvas) then return end
    local nT = #(m.t or {}) / 3
    local nl = #(m.levels or {})
    local cur = MM.level or 0
    for k = 1, nT do
        local t = pool[k]
        if t then t:SetVertexColor(0.55, 0.55, 0.55, cur == 0 and 1 or 0.6) end
    end
    local g = m.g or {}
    local k = nT
    for i = 1, #g, 9 do
        k = k + 1
        local t = pool[k]
        if t then
            local lv = g[i + 8]
            local shade = nl > 1 and (0.6 + 0.4 * lv / nl) or 1
            if cur == 0 then
                t:SetVertexColor(shade, shade, shade, 1)
                t:SetShown(true)
            elseif lv == cur then
                t:SetVertexColor(1, 1, 1, 1)
                t:SetShown(true)
            else
                t:SetVertexColor(0.5, 0.5, 0.5, MM.FADE)
                t:SetShown(lv < cur)
            end
        end
    end
end

-- Zeigen (oder neu setzen, wenn sich die Groesse aendert).
function MM.Show(view, inst)
    local m = MM.Map(inst)
    if not m then return false end
    MM.inst = inst
    MM.Canvas(view)
    if MM.cur ~= m then
        MM.cur, MM.level, MM.manual = m, 0, false
        MM.zoom, MM.panX, MM.panY = 1, 0, 0
    end
    canvas:Show()
    MM.Layout(view)
    LevelBar(view, #(m.levels or {}))
    PaintBar()
    if not MM.modeBtn then
        local b = CreateFrame("Button", nil, view)
        b:SetSize(76, 22)
        b.bg = b:CreateTexture(nil, "BACKGROUND")
        b.bg:SetAllPoints(b)
        local a = C.surface2 or C.surface1
        b.bg:SetColorTexture(a[1], a[2], a[3], 0.8)
        b.text = K.NewText(b, 12)
        b.text:SetPoint("CENTER")
        b:SetScript("OnClick", function() MM.SetStacked(not MM.stacked, view) if WeintCodex.UIDungeonMap.PlacePins then WeintCodex.UIDungeonMap.PlacePins() end end)
        MM.modeBtn = b
    end
    MM.modeBtn:ClearAllPoints()
    -- Darunter sitzt "Wo bin ich?" (ui/dungeonmap.lua).
    MM.modeBtn:SetPoint("BOTTOMRIGHT", view.port, "BOTTOMRIGHT", -8, 34)
    MM.modeBtn:SetFrameLevel((K.Plain(view:GetFrameLevel()) or 1) + 30)
    MM.modeBtn.text:SetText(MM.stacked and "Flach" or "Gestapelt")
    MM.modeBtn:SetShown(#(m.levels or {}) > 1)
    return true
end

--------------------------------------------------
-- Wege und NPCs auf dem Lageplan (1.0.12.2)
--------------------------------------------------
-- Daten: data/dungeonroutes.lua (erzeugt; Wege von "Forever Dungeon Routes",
-- MIT, NPCs aus CMaNGOS - beides ueber OneForAll). Lageplan-Yards (rechts,
-- unten) -> Welt (x = -unten, y = -rechts) -> Seite ueber MM.WorldToPage,
-- damit Zoom, Verschieben und gestapelte Ansicht stimmen. Ein Weg auf einer
-- eingepassten Karte (approx) ist blasser.
MM.ROUTE_W = 2
MM.ROUTE_A = { 0.55, 0.3 }     -- Hauptweg, Nebenweg
MM.NPC_SIZE = 12
local lines, npcPins = {}, {}
MM.lines, MM.npcPins = lines, npcPins

local function Want(k)
    return K.Get and K.Get("comfort", k) ~= false
end

local function NpcTip(self)
    local gt = _G.GameTooltip
    local n = self.npc
    if not (gt and n) then return end
    gt:SetOwner(self, "ANCHOR_RIGHT")
    local t, nrm, m = C.textBright, C.textNormal, C.textMuted
    local kind = n[3] == "r" and "Seltener Gegner" or (n[3] == "o" and "Gegenstand in der Welt" or "Questgeber")
    gt:SetText(n[2], t[1], t[2], t[3])
    gt:AddLine(kind .. ((n[6] or 0) > 0 and (" · Stufe " .. n[6]) or ""), nrm[1], nrm[2], nrm[3])
    local ql = _G.C_QuestLog
    local function Titles(ids)
        local out = {}
        for _, id in ipairs(ids or {}) do
            local ok, title = pcall(ql and ql.GetTitleForQuestID or function() return nil end, id)
            title = ok and K.Plain(title) or nil
            out[#out + 1] = "„" .. (type(title) == "string" and title ~= "" and title or ("Quest " .. id)) .. "“"
        end
        return table.concat(out, ", ")
    end
    if #(n[7] or {}) > 0 then gt:AddLine("Beginnt: " .. Titles(n[7]), nrm[1], nrm[2], nrm[3], true) end
    if #(n[8] or {}) > 0 then gt:AddLine("Beendet: " .. Titles(n[8]), nrm[1], nrm[2], nrm[3], true) end
    gt:AddLine("Von Spielern gesammelt.", m[1], m[2], m[3], true)
    gt:Show()
end

local function Page(sx, sy)
    return MM.WorldToPage(-sy, -sx)
end

function MM.DrawExtras(view)
    for _, l in ipairs(lines) do l:Hide() end
    for _, p in ipairs(npcPins) do p:Hide() end
    if not canvas then return end
    local inst = MM.inst
    local nl = 0
    local routes = Want("dungeonRoutes") and WeintCodex.DungeonRoutes and WeintCodex.DungeonRoutes[inst]
    if routes and canvas.CreateLine then
        local col = C.textBright
        local dim = routes.approx and 0.6 or 1
        for _, r in ipairs(routes) do
            local a = (MM.ROUTE_A[r[1]] or MM.ROUTE_A[2]) * dim
            local px, py = Page(r[2], r[3])
            for i = 4, #r - 1, 2 do
                local qx, qy = Page(r[i], r[i + 1])
                if px and qx then
                    nl = nl + 1
                    local l = lines[nl]
                    if not l then
                        l = canvas:CreateLine(nil, "OVERLAY")
                        lines[nl] = l
                    end
                    if not l then nl = nl - 1 break end
                    l:SetColorTexture(col[1], col[2], col[3], a)
                    l:SetThickness(MM.ROUTE_W)
                    l:SetStartPoint("TOPLEFT", canvas, px, py)
                    l:SetEndPoint("TOPLEFT", canvas, qx, qy)
                    l:Show()
                end
                px, py = qx, qy
            end
        end
    end
    local npcs = Want("dungeonNpcs") and WeintCodex.DungeonMapNpcs and WeintCodex.DungeonMapNpcs[inst]
    for i, n in ipairs(npcs or {}) do
        local p = npcPins[i]
        if not p then
            p = CreateFrame("Frame", nil, canvas)
            p:SetSize(MM.NPC_SIZE, MM.NPC_SIZE)
            p:EnableMouse(true)
            p.rim = p:CreateTexture(nil, "OVERLAY", nil, 1)
            p.rim:SetPoint("TOPLEFT", -1, 1)
            p.rim:SetPoint("BOTTOMRIGHT", 1, -1)
            p.rim:SetTexture(K.MEDIA .. "disc")
            p.rim:SetVertexColor(0, 0, 0, 0.9)
            p.dot = p:CreateTexture(nil, "OVERLAY", nil, 2)
            p.dot:SetAllPoints(p)
            p.dot:SetTexture(K.MEDIA .. "disc")
            p:SetScript("OnEnter", NpcTip)
            p:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
            npcPins[i] = p
        end
        local x, y = Page(n[4], n[5])
        if x then
            local c = n[3] == "r" and C.dangerBright or C.goldBright
            p.dot:SetVertexColor(c[1], c[2], c[3], 1)
            p.npc = n
            p:SetFrameLevel((K.Plain(canvas:GetFrameLevel()) or 1) + 6)
            p:ClearAllPoints()
            p:SetPoint("CENTER", canvas, "TOPLEFT", x, y)
            p:Show()
        end
    end
    MM.extraLines = nl
end

function MM.Hide()
    for _, l in ipairs(lines) do l:Hide() end
    for _, p in ipairs(npcPins) do p:Hide() end
    if canvas then canvas:Hide() end
    if MM.modeBtn then MM.modeBtn:Hide() end
    for _, b in ipairs(levelBtns) do b:Hide() end
end

-- Ein Viereck mit den Kanten a (Bild nach rechts) und b (Bild nach unten),
-- beides Vektoren auf dem Bildschirm (y nach unten): Rahmen = umschliessendes
-- Rechteck, die Ecken der Textur dorthin zurueckgerechnet (SetRotation dreht
-- nur die Textur im Rahmen - bei nicht quadratischen Bildern verzerrt; so
-- gehen Drehung und Stauchung zusammen). Ausserhalb des Bildes: durchsichtig.
function MM.Quad(ax, ay, bx, by)
    local bw = math.abs(ax) + math.abs(bx)
    local bh = math.abs(ay) + math.abs(by)
    local det = ax * by - ay * bx
    if math.abs(det) < 1e-9 then return 1, 1, 0, 0, 0, 1, 1, 0, 1, 1 end
    local function UV(px, py)
        -- p = (u - 0.5) * a + (v - 0.5) * b
        return 0.5 + (px * by - py * bx) / det, 0.5 + (ax * py - ay * px) / det
    end
    local ulx, uly = UV(-bw / 2, -bh / 2)
    local llx, lly = UV(-bw / 2, bh / 2)
    local urx, ury = UV(bw / 2, -bh / 2)
    local lrx, lry = UV(bw / 2, bh / 2)
    return bw, bh, ulx, uly, llx, lly, urx, ury, lrx, lry
end

-- Flach: ein Bild wd x hd, um phi gegen den Uhrzeigersinn gedreht.
function MM.Corners(wd, hd, phi)
    local c, s = math.cos(phi), math.sin(phi)
    return MM.Quad(wd * c, -wd * s, hd * s, hd * c)
end

-- Ansicht: Drehung und Stauchung (gestapelt) oder nichts (flach).
local VA, VB, VC, VD = 1, 0, 0, 1          -- lineare Abbildung (x', y') = (VA x + VB y, VC x + VD y)
local function SetView()
    if MM.stacked then
        local c, s = math.cos(MM.ANGLE), math.sin(MM.ANGLE)
        -- gegen den Uhrzeigersinn (y nach unten), dann y stauchen
        VA, VB, VC, VD = c, s, -s * MM.TILT, c * MM.TILT
    else
        VA, VB, VC, VD = 1, 0, 0, 1
    end
end
local function V(x, y) return VA * x + VB * y, VC * x + VD * y end

-- Versatz einer Ebene nach oben (gestapelt), in Yards der Ansicht.
local function Lift(m, lv)
    if not MM.stacked then return 0 end
    local n = #(m.levels or {})
    if n < 2 or not lv then return 0 end
    return -(lv - 1 - (n - 1) / 2) * (MM.lift or 0)
end

-- Plan (Yards, rechts/unten) -> Ansicht, um die Mitte des Ausschnitts.
local function ToView(m, sx, sy, lv)
    local e = MM.Extent(m)
    local x, y = V(sx - (e.x0 + e.x1) / 2, sy - (e.y0 + e.y1) / 2)
    return x, y + Lift(m, lv)
end
MM.ToView = ToView

-- Seite einpassen und alle Bilder setzen.
function MM.Layout(view)
    local m = MM.cur
    if not (m and canvas) then return end
    local w, h = K.Plain(view.port:GetWidth()), K.Plain(view.port:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return end
    SetView()
    local e = MM.Extent(m)
    local nl = #(m.levels or {})
    -- Abstand der Ebenen nach der gestauchten Hoehe des Ausschnitts.
    local hx = (e.x1 - e.x0) / 2
    local hy = (e.y1 - e.y0) / 2
    local _, ch1 = V(hx, hy)
    local _, ch2 = V(hx, -hy)
    local ch = math.max(math.abs(ch1), math.abs(ch2)) * 2
    MM.lift = nl > 1 and (ch * MM.SPREAD / (nl - 1)) or 0
    -- Rahmen der Ansicht: die vier Ecken des Ausschnitts je Ebene.
    local vx0, vy0, vx1, vy1
    for lv = 1, math.max(1, nl) do
        for _, c in ipairs({ { e.x0, e.y0 }, { e.x1, e.y0 }, { e.x0, e.y1 }, { e.x1, e.y1 } }) do
            local x, y = ToView(m, c[1], c[2], nl > 1 and lv or nil)
            vx0 = vx0 and math.min(vx0, x) or x
            vx1 = vx1 and math.max(vx1, x) or x
            vy0 = vy0 and math.min(vy0, y) or y
            vy1 = vy1 and math.max(vy1, y) or y
        end
    end
    local ew, eh = vx1 - vx0, vy1 - vy0
    local s = math.min(w / ew, (h - 16) / eh) * (MM.zoom or 1)
    view.page:SetSize(ew * s, eh * s)
    MM.Pan(view, 0, 0)
    MM.scale, MM.vx0, MM.vy0 = s, vx0, vy0
    local function Place(tex, x, y, ax, ay, bx, by)
        local bw, bh, a1, a2, a3, a4, a5, a6, a7, a8 = MM.Quad(ax * s, ay * s, bx * s, by * s)
        tex:SetTexCoord(a1, a2, a3, a4, a5, a6, a7, a8)
        tex:SetSize(math.max(1, bw), math.max(1, bh))
        tex:ClearAllPoints()
        tex:SetPoint("CENTER", canvas, "TOPLEFT", (x - vx0) * s, -(y - vy0) * s)
        tex:Show()
    end
    local t = m.t or {}
    local k = 0
    -- Gelaende: unter der untersten Ebene.
    local T = MM.TILE
    local tax, tay = V(T, 0)
    local tbx, tby = V(0, T)
    for i = 1, #t, 3 do
        k = k + 1
        local tex = Tex(k)
        tex:SetDrawLayer("BACKGROUND", 1)
        tex:SetTexture(t[i], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        local x, y = ToView(m, t[i + 1], t[i + 2], nl > 1 and 1 or nil)
        Place(tex, x, y, tax, tay, tbx, tby)
    end
    local g = m.g or {}
    for i = 1, #g, 9 do
        k = k + 1
        local tex = Tex(k)
        -- hoehere Ebenen ueber tieferen
        tex:SetDrawLayer("ARTWORK", math.min(7, g[i + 8]))
        tex:SetTexture(g[i], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        -- Das Bild liegt um 90 Grad gedreht in der Datei: ungedreht ist es
        -- so breit wie der Teil hoch ist; gezeichnet um rot - 90 Grad.
        local wd, hd, phi = g[i + 4], g[i + 3], g[i + 5] - math.pi / 2
        local c, sn = math.cos(phi), math.sin(phi)
        local ax, ay = V(wd * c, -wd * sn)
        local bx, by = V(hd * sn, hd * c)
        local x, y = ToView(m, g[i + 1], g[i + 2], g[i + 8])
        Place(tex, x, y, ax, ay, bx, by)
    end
    for j = k + 1, #pool do pool[j]:Hide() end
    MM.count = k
    MM.Paint()
    MM.DrawExtras(view)
end

-- Welt -> Punkt auf der Seite (links oben = 0, 0; y nach unten negativ).
-- lv: Ebene (gestapelt angehoben), sonst die unterste.
function MM.WorldToPage(x, y, lv)
    local m, s = MM.cur, MM.scale
    if not (m and s and MM.vx0) then return nil end
    local e = MM.Extent(m)
    local sx, sy = MM.WorldToScreen(x, y)
    if sx < e.x0 or sx > e.x1 or sy < e.y0 or sy > e.y1 then return nil end
    lv = lv or MM.LevelAt(m, x, y, nil)
    local vx, vy = ToView(m, sx, sy, lv)
    return (vx - MM.vx0) * s, -(vy - MM.vy0) * s
end

-- 1.0.11.1: Zoomen (Mausrad, um den Zeiger) und Verschieben (Ziehen).
MM.ZOOM_MAX = 8
MM.zoom, MM.panX, MM.panY = 1, 0, 0

-- Seite verschieben, nie weiter als ihr Rand ueber den Ausschnitt reicht.
function MM.Pan(view, dx, dy)
    local w, h = K.Plain(view.port:GetWidth()), K.Plain(view.port:GetHeight())
    local pw, ph = K.Plain(view.page:GetWidth()), K.Plain(view.page:GetHeight())
    if type(w) ~= "number" or type(pw) ~= "number" then return end
    local mx, my = math.max(0, (pw - w) / 2), math.max(0, (ph - h) / 2)
    MM.panX = math.max(-mx, math.min(mx, (MM.panX or 0) + dx))
    MM.panY = math.max(-my, math.min(my, (MM.panY or 0) + dy))
    view.page:ClearAllPoints()
    view.page:SetPoint("CENTER", view.port, "CENTER", MM.panX, MM.panY)
end

-- Zeiger relativ zur Mitte des Ausschnitts (y nach oben), in Punkten der Seite.
local function Cursor(view)
    local gc = _G.GetCursorPosition
    if type(gc) ~= "function" then return nil end
    local cx, cy = gc()
    local sc = K.Plain(view.port:GetEffectiveScale()) or 1
    local l, b = K.Plain(view.port:GetLeft()), K.Plain(view.port:GetBottom())
    local w, h = K.Plain(view.port:GetWidth()), K.Plain(view.port:GetHeight())
    if type(cx) ~= "number" or type(l) ~= "number" or type(w) ~= "number" then return nil end
    return cx / sc - l - w / 2, cy / sc - b - h / 2
end

function MM.Wheel(view, delta)
    local z0 = MM.zoom or 1
    local z1 = math.max(1, math.min(MM.ZOOM_MAX, z0 * (delta > 0 and 1.25 or 0.8)))
    if z1 == z0 then return end
    local cx, cy = Cursor(view)
    cx, cy = cx or 0, cy or 0
    -- Punkt unter dem Zeiger bleibt stehen.
    local f = z1 / z0
    MM.zoom = z1
    MM.panX = cx - (cx - (MM.panX or 0)) * f
    MM.panY = cy - (cy - (MM.panY or 0)) * f
    if z1 == 1 then MM.panX, MM.panY = 0, 0 end
    MM.Layout(view)
end

function MM.DragStart(view)
    local x, y = Cursor(view)
    MM.dragX, MM.dragY = x, y
end
function MM.DragStop() MM.dragX, MM.dragY = nil, nil end
-- Im Takt (OnUpdate): legt keine Tabelle an.
function MM.DragStep(view)
    if not MM.dragX then return end
    local x, y = Cursor(view)
    if not x then return end
    MM.Pan(view, x - MM.dragX, y - MM.dragY)
    MM.dragX, MM.dragY = x, y
end

-- Gestapelt <-> flach.
function MM.SetStacked(on, view)
    MM.stacked = on and true or false
    if view then MM.Layout(view) end
    if MM.modeBtn then MM.modeBtn.text:SetText(MM.stacked and "Flach" or "Gestapelt") end
end

-- Eigene Lage: Ebene mitnehmen, solange der Spieler keine gewaehlt hat.
function MM.Follow(x, y, z)
    local m = MM.cur
    if not m or MM.manual or type(z) ~= "number" then return end
    local lv = MM.LevelAt(m, x, y, z)
    if lv and lv ~= MM.level and #(m.levels or {}) > 1 then MM.SetLevel(lv, false) end
end

WeintCodex.Hold("ui/dungeonmm.lua", function() return { pool = pool, levelBtns = levelBtns } end)
