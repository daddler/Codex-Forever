--------------------------------------------------
-- WeintCodex :: Dungeonkarte - Liste, Bosskarte, Kopf (1.1.29.0)
--------------------------------------------------
-- Wunsch: "die Dungeonkarte waere aufgehuebschter sicherlich noch
-- informativer und uebersichtlicher ... schau dir an, wie die das im
-- DungeonJournal geloest haben". Angeschaut wurde das Verhalten, der Code
-- ist eigener. Die Karte (ui/dungeonmap.lua) bekommt drei Raender:
--
--   Kopf     Name, Stufen und Ebene des Dungeons, die Ebenen als Reiter
--            (mit Namen, wenn sie passen), "Liste" und "Weltkarte";
--   rechts   Bosse in der Reihenfolge des Codex - Bild, Nummer, Haken fuer
--            "in diesem Lauf besiegt" (ui/dungeonrun.lua), Questmarke, andere
--            Ebene blass - und darunter "Deine Quests hier";
--   unten    der gewaehlte Boss: Tipp, Faehigkeiten und Beute mit den
--            Tooltips des Spiels. Ohne Wahl: worum es geht und was die
--            Zeichen auf der Karte bedeuten.
--
-- Die Karte des Spiels ist breiter als die Bilder hoch sind: rechts und unten
-- kostet das fast nichts von der Karte. "Liste" klappt beides weg.
-- Eine Farbe: das ruhige Gold der Fenster des Spiels (frameAccent).
--------------------------------------------------

WeintCodex = WeintCodex or {}

local DM = WeintCodex.UIDungeonMap
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

DM.ROW_H = 25           -- Zeile eines Bosses
DM.HEAD_ROW = 20        -- Ueberschrift in der Liste
DM.TITLE_X = 46         -- links davon liegt die Ebenenwahl der Weltkarte des Spiels
DM.ICON = 26            -- Beute und Faehigkeiten
DM.ICON_GAP = 3

local function Gold() return (WeintCodex.GameColors or {}).frameAccent or C.gold end
local function Num(v) v = K.Plain(v) return type(v) == "number" and v or nil end

local function Text(parent, size, color, justify)
    local t = K.NewText(parent, size)
    local c = color or C.textNormal
    t:SetTextColor(c[1], c[2], c[3])
    t:SetJustifyH(justify or "LEFT")
    if t.SetWordWrap then t:SetWordWrap(false) end
    return t
end
-- Dunkle Schrift auf heller Flaeche: ohne Kontur und Schatten - die Kontur
-- der Oberflaeche machte daraus einen unlesbaren Fleck (1.1.30.0).
local function Ink(fs, size, on)
    if on then
        if fs:SetFont(K.FontPath(), size, "") == false then K.SetFont(fs, size) end
        if fs.SetShadowOffset then fs:SetShadowOffset(0, 0) end
    else
        K.SetFont(fs, size)
    end
end
local function Fill(frame, color, a, layer)
    local t = frame:CreateTexture(nil, layer or "BACKGROUND")
    t:SetAllPoints(frame)
    t:SetColorTexture(color[1], color[2], color[3], a or 1)
    return t
end
local function Line(frame, p1, p2)
    local t = frame:CreateTexture(nil, "BORDER")
    local c = C.borderStrong or C.border
    t:SetColorTexture(c[1], c[2], c[3], 1)
    t:SetPoint(p1, frame, p1, 0, 0)
    t:SetPoint(p2, frame, p2, 0, 0)
    return t
end

--------------------------------------------------
-- Aufteilung
--------------------------------------------------

function DM.PanelOpen() return K.Get(KEY, "dungeonPanel") ~= false end
function DM.SetPanelOpen(on)
    K.Set(KEY, "dungeonPanel", on and true or false)
    if DM.Layout then DM.Layout() end
end

-- Breite der Liste und Hoehe der Bosskarte fuer ein Fenster w x h.
-- Ohne bekannten Boss (alte Schlachtzuege) gehoert der Platz der Karte.
function DM.Split(w, h, inst)
    if not DM.PanelOpen() or w < 480 or h < 300 then return 0, 0 end
    if inst and #DM.BossList(inst) == 0 then return 0, 0 end
    return (w >= 1150 and 290) or (w >= 860 and 250) or 200, (h >= 600 and 134) or 98
end

function DM.Arrange()
    local f = DM.view
    if not (f and f.side) then return end
    local w, h = Num(f:GetWidth()), Num(f:GetHeight())
    if not (w and h) or w <= 0 or h <= 0 then return end
    local side, strip = DM.Split(w, h, f.inst)
    f.sideW, f.stripH, f.wide = side, strip, w >= 860
    f.port:ClearAllPoints()
    f.port:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -DM.HEAD)
    f.port:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -side, strip)
    f.side:SetWidth(math.max(1, side))
    f.side:ClearAllPoints()
    f.side:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -DM.HEAD)
    f.side:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, strip)
    f.side:SetShown(side > 0)
    f.strip:SetHeight(math.max(1, strip))
    f.strip:SetShown(strip > 0)
    f.sideH = h - DM.HEAD - strip
    f.list:SetShown(#DM.BossList(f.inst) > 0)
    f.list.text:SetText(DM.PanelOpen() and "Nur Karte" or "Liste")
    DM.FillHead()
end

--------------------------------------------------
-- Welche Bosse?
--------------------------------------------------

-- Alle Bosse der Instanz in der Reihenfolge des Codex:
-- { { head = Name } | { dungeon, boss, b = Eintrag, floor, x, y }, ... }.
-- Mehrere Dungeons in einer Instanz (Blackrockspitze): je eine Ueberschrift.
local listOf = {}
function DM.BossList(inst)
    if inst == nil then return {} end
    if listOf[inst] then return listOf[inst] end
    local ids, seen, pins = {}, {}, {}
    local function Add(id)
        if id and not seen[id] then seen[id] = true ids[#ids + 1] = id end
    end
    for _, src in ipairs({ WeintCodex.DungeonPins or {}, WeintCodex.RaidPins or {} }) do
        for _, p in ipairs(type(src[inst]) == "table" and src[inst] or {}) do
            Add(p[1])
            pins[p[1] .. "/" .. p[2]] = p
        end
    end
    -- Instanz ohne Bosspunkte: ueber den Namen, Schlachtzuege ueber die Nummer.
    local D, R = WeintCodex.DungeonData, WeintCodex.RaidData
    if #ids == 0 then
        for _, d in ipairs(D and D.AllInstances and D.AllInstances() or {}) do
            if DM.InstOf(d.id) == inst then Add(d.id) end
        end
    end
    for _, r in ipairs(R and R.All and R.All() or {}) do
        if r.instance == inst then Add(r.id) end
    end
    local order = {}
    for _, d in ipairs(D and D.AllInstances and D.AllInstances() or {}) do order[#order + 1] = d.id end
    local rank = {}
    for i, id in ipairs(order) do rank[id] = i end
    table.sort(ids, function(a, b) return (rank[a] or 999) < (rank[b] or 999) end)
    local out = {}
    for _, id in ipairs(ids) do
        local d = (D and D.Get and D.Get(id)) or (R and R.Get and R.Get(id))
        if d and d.bosses and #d.bosses > 0 then
            if #ids > 1 then out[#out + 1] = { head = d.name } end
            for _, b in ipairs(d.bosses) do
                local p = pins[id .. "/" .. b.id]
                out[#out + 1] = { dungeon = id, boss = b.id, b = b, floor = p and p[3] or false, x = p and p[4] or false, y = p and p[5] or false }
            end
        end
    end
    out.dungeons = ids
    listOf[inst] = out
    return out
end

--------------------------------------------------
-- 1.1.30.0: erst die Bosse der Ebene, auf der du bist
--------------------------------------------------

-- Ebene, nach der die Liste ordnet: die gezeigte; auf dem Lageplan die, auf der
-- du stehst (sonst 0 = keine).
function DM.ShownFloor()
    local v = DM.view
    if not v then return 0 end
    if v.floor ~= 0 then return v.floor or 0 end
    local DF = WeintCodex.UIDungeonFloor
    return DF and DF.Floor(v.inst) or 0
end

-- Ebene eines Bosses: sein Punkt auf der Karte; ohne Punkt die Ebene, auf der
-- die meisten seines Fluegels liegen; sonst nil (unbekannt).
local wingOf = {}
function DM.SideOf(e)
    if e.floor then return e.floor end
    local wing = e.b and e.b.wing
    if not wing then return nil end
    local key = e.dungeon .. "/" .. wing
    if wingOf[key] == nil then
        local d, count, best = DM.Dungeon(e.dungeon), {}, false
        for _, o in ipairs(d and DM.BossList(DM.InstOf(e.dungeon)) or {}) do
            if o.floor and o.dungeon == e.dungeon and o.b.wing == wing then
                count[o.floor] = (count[o.floor] or 0) + 1
                if not best or count[o.floor] > count[best] then best = o.floor end
            end
        end
        wingOf[key] = best
    end
    return wingOf[key] or nil
end

-- Die Liste, wie sie dasteht. Umgeordnet nur, wo ein Dungeon mehrere Ebenen hat
-- und auf der gezeigten wie auf einer anderen Bosse liegen. Einmal je Ebene gebaut.
local shownOf = {}
function DM.ShownList(inst)
    local list = DM.BossList(inst)
    local v = DM.view
    local floors = v and v.map and #v.map.floors or 1
    local on = DM.ShownFloor()
    if on == 0 or floors < 2 or not list.dungeons or #list.dungeons ~= 1 then return list end
    local DF = WeintCodex.UIDungeonFloor
    local me = DF and DF.Floor(inst) == on or false
    local key = inst .. "/" .. on .. (me and "/hier" or "")
    if shownOf[key] then return shownOf[key] end
    local here, other, lost = {}, {}, {}
    for _, e in ipairs(list) do
        local at = DM.SideOf(e)
        local t = (at == on and here) or (at and other) or lost
        t[#t + 1] = e
    end
    if #here == 0 or #other == 0 then shownOf[key] = list return list end
    local out = { dungeons = list.dungeons }
    local function Part(head, part)
        if #part == 0 then return end
        out[#out + 1] = { head = head }
        for _, e in ipairs(part) do out[#out + 1] = e end
    end
    local name = DM.FloorName(on) or ("Ebene " .. on)
    Part(me and ("Hier bist du: " .. name) or name, here)
    Part(floors == 2 and (DM.FloorName(3 - on) or ("Ebene " .. (3 - on))) or "Andere Ebenen", other)
    Part("Ort nicht bekannt", lost)
    shownOf[key] = out
    return out
end

-- Von einer Seite des Codex aus geoeffnet: genau diese Ebene.
function DM.AskFloor(inst, floor)
    DM.floorOf[inst] = floor
    local DF = WeintCodex.UIDungeonFloor
    if DF then DF.asked = inst end
end

function DM.Dungeon(id)
    local D, R = WeintCodex.DungeonData, WeintCodex.RaidData
    return (D and D.Get and D.Get(id)) or (R and R.Get and R.Get(id)) or nil
end

function DM.IsPicked(dungeon, boss)
    local p = DM.pick
    return p and p.dungeon == dungeon and p.boss == boss or false
end

-- Boss waehlen (noch einmal: abwaehlen): Ebene, Aufleuchten, Karte unten.
function DM.PickBoss(dungeon, boss, keep)
    if DM.IsPicked(dungeon, boss) and not keep then
        DM.pick = nil
        DM.PlacePins()
        return false
    end
    local e
    for _, r in ipairs(DM.BossList(DM.view and DM.view.inst)) do
        if r.dungeon == dungeon and r.boss == boss then e = r break end
    end
    if not e then return false end
    DM.pick = e
    local v = DM.view
    if e.floor and v.floor ~= 0 and e.floor ~= v.floor then DM.ShowFloor(e.floor) else DM.PlacePins() end
    DM.FlashBoss(dungeon, boss)
    return true
end

function DM.FlashBoss(dungeon, boss)
    for _, b in ipairs(DM.pinList) do
        if b:IsShown() and b.dungeon == dungeon and b.boss == boss and b.px then
            DM.FlashAt(b.px, b.py)
            return true
        end
    end
    return false
end

-- Maus auf einer Zeile oder einem Punkt: das Gegenstueck hebt sich ab.
function DM.Hover(dungeon, boss, on)
    for _, b in ipairs(DM.pinList) do
        if b.halo then b.halo:SetShown((on and b.dungeon == dungeon and b.boss == boss) or DM.IsPicked(b.dungeon, b.boss)) end
    end
    local v = DM.view
    for _, r in ipairs(v and v.side and v.side.rows or {}) do
        if r.over then r.over:SetShown(on and r.e and r.e.dungeon == dungeon and r.e.boss == boss or false) end
    end
end

local function Killed(e)
    local DR = WeintCodex.UIDungeonRun
    return DR and DM.view and DR.Killed(DM.view.inst, e.dungeon, e.boss) or false
end

--------------------------------------------------
-- Liste der Bosse
--------------------------------------------------

local function RowTip(self)
    local e = self.e
    if not (e and e.boss) then return end
    DM.Hover(e.dungeon, e.boss, true)
    local gt = _G.GameTooltip
    gt:SetOwner(self, "ANCHOR_LEFT")
    DM.BossTip(gt, e.dungeon, e.boss)
    local m = C.textMuted
    if not e.floor then gt:AddLine("Ort auf der Karte nicht bekannt", m[1], m[2], m[3]) end
    gt:AddLine("Klick: zeigen und Beute · Rechtsklick: im Codex öffnen", m[1], m[2], m[3])
    gt:Show()
end

local function BossRow(side, i)
    local r = side.rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, side)
    r:SetHeight(DM.ROW_H)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local g = Gold()
    r.on = Fill(r, g, 0.16)
    r.bar = r:CreateTexture(nil, "ARTWORK")
    r.bar:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
    r.bar:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
    r.bar:SetWidth(2)
    r.bar:SetColorTexture(g[1], g[2], g[3], 1)
    r.over = r:CreateTexture(nil, "BORDER")
    r.over:SetAllPoints(r)
    r.over:SetColorTexture(1, 1, 1, 0.06)
    r.over:Hide()
    r.num = Text(r, 11, C.textMuted, "RIGHT")
    r.num:SetWidth(16)
    r.num:SetPoint("LEFT", r, "LEFT", 4, 0)
    r.art = r:CreateTexture(nil, "ARTWORK")
    r.art:SetSize(20, 20)
    r.art:SetPoint("LEFT", r, "LEFT", 24, 0)
    r.quest = r:CreateTexture(nil, "ARTWORK")
    r.quest:SetTexture(K.MEDIA .. "disc_hd")
    r.quest:SetSize(14, 14)
    r.qtext = Text(r, 10, C.surface0, "CENTER")
    r.qtext:SetPoint("CENTER", r.quest, "CENTER", 0, 0)
    Ink(r.qtext, 10, true)
    r.done = r:CreateTexture(nil, "ARTWORK")
    r.done:SetTexture(K.MEDIA .. "icon_check")
    r.done:SetSize(13, 13)
    local ok = C.successBright
    r.done:SetVertexColor(ok[1], ok[2], ok[3], 1)
    r.tag = Text(r, 10, C.textFaint, "RIGHT")
    r.name = Text(r, 11, C.textBright)
    r.head = Text(r, 10, C.textMuted)
    r.head:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 8, 4)
    r:SetScript("OnEnter", RowTip)
    r:SetScript("OnLeave", function(self)
        if self.e and self.e.boss then DM.Hover(self.e.dungeon, self.e.boss, false) end
        if _G.GameTooltip then _G.GameTooltip:Hide() end
    end)
    r:SetScript("OnClick", function(self, button)
        local e = self.e
        if not (e and e.boss) then return end
        if button == "RightButton" then DM.OpenBoss(e.dungeon, e.boss) else DM.PickBoss(e.dungeon, e.boss) end
    end)
    side.rows[i] = r
    return r
end

local function PaintRow(r, e, floors)
    local isHead = e.head ~= nil
    r.e = e
    r.head:SetShown(isHead)
    r.name:SetShown(not isHead)
    r.num:SetShown(not isHead)
    r.art:SetShown(not isHead)
    local picked = not isHead and DM.IsPicked(e.dungeon, e.boss)
    r.on:SetShown(picked)
    r.bar:SetShown(picked)
    r.over:Hide()
    if isHead then
        r.head:SetText(e.head)
        r.quest:Hide() r.qtext:Hide() r.done:Hide() r.tag:Hide()
        return
    end
    local dead = Killed(e)
    local on = DM.ShownFloor()
    local at = DM.SideOf(e)
    local here = not at or on == 0 or at == on
    r.num:SetText(e.b.order and tostring(e.b.order) or "")
    local file = DM.ArtFile(e.dungeon, e.boss)
    if file then
        r.art:SetTexture(file)
        r.art:SetVertexColor(1, 1, 1, 1)
    else
        r.art:SetTexture(K.MEDIA .. "disc_hd")
        local s2 = C.surface2 or C.border
        r.art:SetVertexColor(s2[1], s2[2], s2[3], 1)
    end
    if r.art.SetDesaturated then r.art:SetDesaturated(dead) end
    r.art:SetAlpha((dead or not here) and 0.55 or 1)
    -- Rechts, von aussen nach innen: Haken, Questmarke, Ebene oder "optional".
    local x = -6
    r.done:SetShown(dead)
    if dead then
        r.done:ClearAllPoints()
        r.done:SetPoint("RIGHT", r, "RIGHT", x, 0)
        x = x - 17
    end
    local active, open = DM.QuestCount(e.dungeon, e.boss)
    local mark = active > 0 or open > 0
    r.quest:SetShown(mark)
    r.qtext:SetShown(mark)
    if mark then
        local col = active > 0 and C.blueBright or C.textMuted
        r.quest:SetVertexColor(col[1], col[2], col[3], 1)
        r.quest:ClearAllPoints()
        r.quest:SetPoint("RIGHT", r, "RIGHT", x, 0)
        r.qtext:SetText(active > 1 and tostring(active) or "!")
        x = x - 18
    end
    -- Wo ohne Punkt auf der Karte: sagt der Tooltip. In der schmalen Liste frass
    -- "Ort unbekannt" den Namen ("Fras ...").
    local tag = (floors > 2 and not here and ("Ebene " .. at)) or (e.b.optional and DM.view.wide and "optional") or ""
    r.tag:SetText(tag)
    r.tag:SetShown(tag ~= "")
    if tag ~= "" then
        r.tag:ClearAllPoints()
        r.tag:SetPoint("RIGHT", r, "RIGHT", x, 0)
        x = x - (Num(r.tag:GetStringWidth()) or 40) - 6
    end
    r.name:ClearAllPoints()
    r.name:SetPoint("LEFT", r, "LEFT", 50, 0)
    r.name:SetPoint("RIGHT", r, "RIGHT", x, 0)
    r.name:SetText(e.b.name)
    local col = (dead and C.textDim) or (picked and C.textBright) or (here and C.textNormal) or C.textMuted
    r.name:SetTextColor(col[1], col[2], col[3])
end

DM.bossOff = 0
function DM.FillBossPanel()
    local v = DM.view
    local side = v and v.side
    if not side or not side:IsShown() then return 0 end
    local list = DM.ShownList(v.inst)
    local floors = v.map and #v.map.floors or 1
    local qh = v.qpanel:IsShown() and (Num(v.qpanel:GetHeight()) or 0) or 0
    local room = (v.sideH or 400) - DM.HEAD_ROW - 6 - qh
    local fit = math.max(1, math.floor(room / DM.ROW_H))
    DM.bossOff = math.max(0, math.min(DM.bossOff, #list - fit))
    local off = DM.bossOff
    local bosses, dead = 0, 0
    for _, e in ipairs(list) do
        if e.boss then
            bosses = bosses + 1
            if Killed(e) then dead = dead + 1 end
        end
    end
    side.head:SetText(string.format("Bosse (%d)", bosses))
    side.count:SetText(dead > 0 and string.format("%d besiegt", dead) or "")
    side.none:SetShown(#list == 0)
    for i = 1, math.max(#side.rows, math.min(fit, #list - off)) do
        local e = i <= fit and list[off + i] or nil
        if e then
            local r = BossRow(side, i)
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", side, "TOPLEFT", 1, -DM.HEAD_ROW - 4 - (i - 1) * DM.ROW_H)
            r:SetPoint("TOPRIGHT", side, "TOPRIGHT", -4, -DM.HEAD_ROW - 4 - (i - 1) * DM.ROW_H)
            PaintRow(r, e, floors)
            r:Show()
        elseif side.rows[i] then
            side.rows[i].e = nil
            side.rows[i]:Hide()
        end
    end
    -- Schmaler Schieber: nur eine Anzeige, geblaettert wird mit dem Mausrad.
    local more = #list > fit
    side.track:SetShown(more)
    side.thumb:SetShown(more)
    if more then
        local h = fit * DM.ROW_H
        side.track:SetHeight(h)
        side.thumb:SetHeight(math.max(18, h * fit / #list))
        side.thumb:ClearAllPoints()
        side.thumb:SetPoint("TOPRIGHT", side, "TOPRIGHT", -1, -DM.HEAD_ROW - 4 - (h - math.max(18, h * fit / #list)) * off / (#list - fit))
    end
    return #list
end

--------------------------------------------------
-- Bosskarte unten
--------------------------------------------------

local function ItemIcon(id)
    local ci = _G.C_Item
    local ok, tex = pcall(ci and ci.GetItemIconByID or _G.GetItemIcon or function() return nil end, id)
    tex = ok and K.Plain(tex) or nil
    return tex or "Interface\\Icons\\INV_Misc_QuestionMark"
end
local function SpellIcon(id)
    local cs = _G.C_Spell
    local ok, tex = pcall(cs and cs.GetSpellTexture or function() return nil end, id)
    tex = ok and K.Plain(tex) or nil
    return tex or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function IconTip(self)
    local gt = _G.GameTooltip
    gt:SetOwner(self, "ANCHOR_TOP")
    local n, m = C.textNormal, C.textMuted
    if self.item then
        local ok = gt.SetItemByID and pcall(gt.SetItemByID, gt, self.item)
        if not ok then gt:SetText(self.name or ("Gegenstand " .. self.item), 1, 1, 1) end
        if self.chance then gt:AddLine(string.format("Fällt in %s %% der Fälle", tostring(self.chance)), n[1], n[2], n[3]) end
        gt:AddLine("Umschalt-Klick: in den Chat", m[1], m[2], m[3])
    elseif self.spell then
        local name, desc = WeintCodex.DungeonPages.AbilityText(self.spell)
        gt:SetText(name or "Unbekannte Fähigkeit", 1, 1, 1)
        if desc then gt:AddLine(desc, n[1], n[2], n[3], true) end
        local BM = WeintCodex.UIBossMod
        local eff = desc and BM and BM.EffectIn and BM.EffectIn(desc)
        if eff then local w = C.warningBright gt:AddLine(eff.label, w[1], w[2], w[3]) end
    elseif self.more then
        gt:SetText(self.more, 1, 1, 1)
        gt:AddLine("Klick: im Codex öffnen", m[1], m[2], m[3])
    end
    gt:Show()
end

local function Icon(strip, i)
    local b = strip.icons[i]
    if b then return b end
    b = CreateFrame("Button", nil, strip)
    b:SetSize(DM.ICON, DM.ICON)
    b.rim = Fill(b, C.borderStrong or C.border)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetPoint("TOPLEFT", b, "TOPLEFT", 1, -1)
    b.tex:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
    b.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.text = Text(b, 11, C.textNormal, "CENTER")
    b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(b)
    hl:SetColorTexture(1, 1, 1, 0.12)
    b:SetScript("OnEnter", IconTip)
    b:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    b:SetScript("OnClick", function(self)
        if self.item and _G.IsShiftKeyDown and _G.IsShiftKeyDown() then
            local gi = _G.C_Item and _G.C_Item.GetItemInfo or _G.GetItemInfo
            local ok, _, link = pcall(gi, self.item)
            link = ok and K.Plain(link) or nil
            if link and _G.ChatEdit_InsertLink then WeintCodex.UIKit.ChatTouch("Link aus Codex", _G.ChatEdit_InsertLink, link) end
        elseif DM.pick then
            DM.OpenBoss(DM.pick.dungeon, DM.pick.boss)
        end
    end)
    strip.icons[i] = b
    return b
end

-- Eine Reihe Symbole: kind = "spell"/"item". Rueckgabe: naechste Nummer, y.
local function IconRows(strip, n, x, y, cols, rows, list, kind)
    local cap = cols * rows
    local many = #list > cap
    for i = 1, math.min(#list, cap) do
        n = n + 1
        local b = Icon(strip, n)
        local e = list[i]
        b.item, b.spell, b.more, b.chance, b.name = false, false, false, false, false
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", strip, "TOPLEFT", x + ((i - 1) % cols) * (DM.ICON + DM.ICON_GAP),
            y - math.floor((i - 1) / cols) * (DM.ICON + DM.ICON_GAP))
        local rim = C.borderStrong or C.border
        if many and i == cap then
            b.tex:Hide()
            b.text:SetText("+" .. (#list - cap + 1))
            b.more = (#list - cap + 1) .. (kind == "item" and " weitere Gegenstände" or " weitere Fähigkeiten")
        else
            b.text:SetText("")
            b.tex:Show()
            if kind == "item" then
                b.item, b.name, b.chance = e[1], e[2] or false, e.chance or false
                b.tex:SetTexture(ItemIcon(e[1]))
                local q = _G.ITEM_QUALITY_COLORS and type(e[4]) == "number" and e[4] >= 2 and _G.ITEM_QUALITY_COLORS[e[4]]
                if q and type(q.r) == "number" then rim = { q.r, q.g, q.b } end
            else
                b.spell = e
                b.tex:SetTexture(SpellIcon(e))
            end
        end
        b.rim:SetColorTexture(rim[1], rim[2], rim[3], 1)
        b:Show()
    end
    return n, y - math.ceil(math.min(#list, cap) / cols) * (DM.ICON + DM.ICON_GAP)
end

local raidLoot = {}
function DM.LootOf(dungeon, boss)
    local J = WeintCodex.DungeonJournal
    local loot = J and J.Loot and J.Loot(dungeon, boss) or {}
    if #loot > 0 then return loot end
    -- Schlachtzuege: Bestand der Beute-Seite (data/loot.lua), Boss ueber die
    -- NPC-Nummer, sonst den Namen.
    local R, LB = WeintCodex.RaidData, WeintCodex.LootBook
    local r = R and R.Get and R.Get(dungeon)
    if not (r and r.lootKey and LB) then return loot end
    local key = dungeon .. "/" .. boss
    if raidLoot[key] then return raidLoot[key] end
    local b = DM.Boss(dungeon, boss)
    local out = {}
    local n = LB.FindInstance(r.lootKey)
    for _, e in ipairs(n and LB.Bosses(n) or {}) do
        if b and ((e.npc and e.npc == b.npc) or R.IsNamed(b, e.name)) then
            for _, it in ipairs(e.items) do out[#out + 1] = { it.id, false, false, false, chance = it.rate } end
            break
        end
    end
    raidLoot[key] = out
    return out
end

function DM.AbilitiesOf(dungeon, boss)
    local J, R = WeintCodex.DungeonJournal, WeintCodex.RaidData
    local ids = J and J.Abilities and J.Abilities(dungeon, boss) or {}
    if #ids == 0 and R and R.Get and R.Get(dungeon) then
        local b = DM.Boss(dungeon, boss)
        ids = b and type(b.abilities) == "table" and b.abilities or ids
    end
    local out = {}
    for _, id in ipairs(ids) do
        if type(id) == "number" and WeintCodex.DungeonPages.AbilityText(id) then out[#out + 1] = id end
    end
    return out
end

-- "Boss 3 von 8 · optional · Stufe 22" - die Nummer nur, wo die Reihenfolge feststeht.
function DM.BossSub(e)
    local parts = {}
    local d = DM.Dungeon(e.dungeon)
    if e.b.order then parts[1] = "Boss " .. e.b.order .. " von " .. #(d and d.bosses or {}) end
    if e.b.optional then parts[#parts + 1] = "optional" end
    if type(e.b.summon) == "table" then parts[#parts + 1] = "nur auf Beschwörung" end
    local J = WeintCodex.DungeonJournal
    local lv = J and J.BossLevel and J.BossLevel(e.dungeon, e.boss)
    if lv then parts[#parts + 1] = "Stufe " .. lv end
    local v = DM.view
    if e.floor and v and v.map and #v.map.floors > 1 then parts[#parts + 1] = "Ebene " .. e.floor end
    if not e.floor then parts[#parts + 1] = "Ort nicht bekannt" end
    if Killed(e) then parts[#parts + 1] = WeintCodex.ColorText("successBright", "in diesem Lauf besiegt") end
    return table.concat(parts, "  ·  ")
end

-- Zeichen, die auf dieser Karte wirklich vorkommen.
DM.LEGEND = {
    { "boss",     "ring",  "Boss" },
    { "quest",    "blue",  "Boss für deine Quest" },
    { "start",    "!",     "neue Quest" },
    { "ready",    "?",     "Quest abgeben" },
    { "use",      "dot",   "hier etwas tun" },
    { "entrance", "gate",  "Eingang" },
    { "stairs",   "stair", "Weg zur Ebene mit dieser Zahl – Klick wechselt" },
    { "also",     "pale",  "Boss kann auch hier stehen" },
    { "off",      "ring",  "Raum nur auf dem Lageplan" },
    { "dead",     "check", "in diesem Lauf besiegt" },
}
DM.seen = {}

local function LegendItem(strip, i)
    local l = strip.legend[i]
    if l then return l end
    l = { tex = strip:CreateTexture(nil, "ARTWORK"), glyph = Text(strip, 11, C.textNormal, "CENTER"), text = Text(strip, 11, C.textMuted) }
    l.tex:SetSize(13, 13)
    l.glyph:SetPoint("CENTER", l.tex, "CENTER", 0, 0)
    l.text:SetPoint("LEFT", l.tex, "RIGHT", 6, 0)
    strip.legend[i] = l
    return l
end

local function PaintLegend(strip, x, w)
    local n = 0
    local cols = w >= 520 and 3 or 2
    local cw = math.floor(w / cols)
    for _, row in ipairs(DM.LEGEND) do
        if DM.seen[row[1]] then
            n = n + 1
            local l = LegendItem(strip, n)
            local kind, g = row[2], Gold()
            local col, file, glyph = g, "disc_hd", ""
            if kind == "blue" or kind == "dot" then col = C.blueBright
            elseif kind == "!" or kind == "?" then col, glyph = C.surface2 or C.border, kind
            elseif kind == "gate" then file = "icon_gate"
            elseif kind == "stair" then file, col = "icon_stairs", C.textBright
            elseif kind == "check" then file, col = "icon_check", C.successBright end
            l.tex:SetTexture(K.MEDIA .. file)
            l.tex:SetVertexColor(col[1], col[2], col[3], kind == "pale" and 0.45 or 1)
            l.glyph:SetText(glyph)
            local wb = C.warningBright
            l.glyph:SetTextColor(wb[1], wb[2], wb[3])
            l.tex:ClearAllPoints()
            l.tex:SetPoint("TOPLEFT", strip, "TOPLEFT", x + ((n - 1) % cols) * cw, -52 - math.floor((n - 1) / cols) * 18)
            l.text:SetWidth(cw - 26)
            l.text:SetText(row[3])
            l.tex:Show() l.glyph:Show() l.text:Show()
        end
    end
    for i = n + 1, #strip.legend do
        local l = strip.legend[i]
        l.tex:Hide() l.glyph:Hide() l.text:Hide()
    end
end

function DM.FillStrip()
    local v = DM.view
    local strip = v and v.strip
    if not strip or not strip:IsShown() then return false end
    for _, b in ipairs(strip.icons) do b:Hide() end
    local W, H = Num(strip:GetWidth()) or 700, v.stripH or 98
    local e = DM.pick
    -- Die Wahl gilt nur in ihrer Instanz.
    if e then
        local ok = false
        for _, r in ipairs(DM.BossList(v.inst)) do if r == e then ok = true break end end
        if not ok then e, DM.pick = nil, nil end
    end
    if e then
        strip.close:ClearAllPoints()
        strip.codex:ClearAllPoints()
    end
    strip.codex:SetShown(e ~= nil)
    strip.close:SetShown(e ~= nil)
    strip.sLabel:Hide()
    strip.iLabel:Hide()
    if not e then
        local d = DM.Dungeon(DM.BossList(v.inst).dungeons and DM.BossList(v.inst).dungeons[1])
        local art = d and WeintCodex.Art and WeintCodex.Art.Dungeon(d.id)
        local x = 12
        if art and art.file then
            -- Kopfbild 1024 x 256, davon das mittlere Stueck.
            local aw = math.floor((H - 16) * 1.9)
            strip.art:SetTexture(DM.ART_ROOT .. art.file:gsub("/", "\\"))
            strip.art:SetTexCoord(0.27, 0.27 + 0.25 * 1.9, 0, 1)
            strip.art:SetSize(aw, H - 16)
            strip.art:Show()
            x = aw + 22
        else
            strip.art:Hide()
        end
        strip.face:Hide()
        strip.name:ClearAllPoints()
        strip.name:SetPoint("TOPLEFT", strip, "TOPLEFT", x, -10)
        strip.name:SetWidth(W - x - 12)
        strip.name:SetText(#DM.BossList(v.inst) > 0 and "Klick auf einen Boss: Tipp, Fähigkeiten und Beute" or "Zu diesem Dungeon ist kein Boss bekannt")
        strip.sub:SetWidth(W - x - 12)
        local lost = 0
        for _, r in ipairs(DM.BossList(v.inst)) do if r.b and not r.floor then lost = lost + 1 end end
        strip.sub:SetText(v.floor == 0 and "Lageplan: Mausrad zoomt, ziehen verschiebt."
            or (v.map and #v.map.floors > 1 and "Punkte auf der Karte und Zeilen rechts gehören zusammen. Mausrad: Ebene wechseln.")
            or "Punkte auf der Karte und Zeilen rechts gehören zusammen.")
        if lost > 0 and v.floor ~= 0 then
            strip.sub:SetText(lost == #DM.BossList(v.inst) and "Wo die Bosse hier stehen, ist noch nicht bekannt – deshalb keine Punkte auf der Karte."
                or (lost == 1 and "Ein Boss fehlt auf der Karte: Sein Ort ist nicht bekannt." or lost .. " Bosse fehlen auf der Karte: Ihr Ort ist nicht bekannt."))
        end
        strip.tip:SetText("")
        PaintLegend(strip, x, W - x - 12)
        return true
    end
    for _, l in ipairs(strip.legend) do l.tex:Hide() l.glyph:Hide() l.text:Hide() end
    strip.art:Hide()
    local file = DM.ArtFile(e.dungeon, e.boss)
    local x = 12
    strip.face:SetShown(file ~= nil)
    if file then
        local s = H - 26
        strip.face:SetSize(s, s)
        strip.face:SetTexture(file)
        x = s + 24
    end
    local step = DM.ICON + DM.ICON_GAP
    local cols = math.max(5, math.floor(W * 0.42 / step))
    local rx = W - cols * step - 8
    local tw = rx - x - 14
    strip.name:ClearAllPoints()
    strip.name:SetPoint("TOPLEFT", strip, "TOPLEFT", x, -10)
    strip.name:SetWidth(tw - 98)
    strip.close:SetPoint("TOPLEFT", strip, "TOPLEFT", x + tw - 20, -9)
    strip.codex:SetPoint("RIGHT", strip.close, "LEFT", -4, 0)
    strip.name:SetText(e.b.name)
    strip.sub:SetWidth(tw)
    strip.sub:SetText(DM.BossSub(e))
    strip.tip:SetWidth(tw)
    strip.tip:SetHeight(H - 48)
    local J = WeintCodex.DungeonJournal
    local tip = J and J.Tip and J.Tip(e.dungeon, e.boss)
    strip.tip:SetText(tip or "")
    strip.tipFull = tip or false
    -- Rechts: Faehigkeiten (eine Reihe), Beute (der Rest).
    local spells, loot = DM.AbilitiesOf(e.dungeon, e.boss), DM.LootOf(e.dungeon, e.boss)
    local tall = H >= 130
    local n, y = 0, tall and -6 or -8
    local rows = math.floor((H - (tall and 32 or 8)) / (step + 1))
    local function Label(fs, text)
        if not tall then return end
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", strip, "TOPLEFT", rx, y)
        fs:SetText(text)
        fs:Show()
        y = y - 14
    end
    if #spells > 0 then
        Label(strip.sLabel, "Fähigkeiten")
        n, y = IconRows(strip, n, rx, y, cols, 1, spells, "spell")
        y = y - 3
        rows = rows - 1
    end
    if #loot > 0 and rows > 0 then
        Label(strip.iLabel, "Beute")
        n = IconRows(strip, n, rx, y, cols, rows, loot, "item")
    end
    if n == 0 then
        strip.iLabel:ClearAllPoints()
        strip.iLabel:SetPoint("TOPLEFT", strip, "TOPLEFT", rx, -12)
        strip.iLabel:SetText("Beute noch nicht bekannt")
        strip.iLabel:Show()
    end
    return true
end

--------------------------------------------------
-- Kopf: Name, Stufen, Ebenen
--------------------------------------------------

local function Chip(f, i)
    local b = f.chips[i]
    if b then return b end
    b = CreateFrame("Button", nil, f)
    b:SetHeight(20)
    b.bg = Fill(b, C.surface2 or C.surface1)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(b)
    hl:SetColorTexture(1, 1, 1, 0.08)
    b.text = Text(b, 11, C.textNormal, "CENTER")
    b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.dot = b:CreateTexture(nil, "OVERLAY")
    b.dot:SetTexture(K.MEDIA .. "disc_hd")
    b.dot:SetSize(7, 7)
    b.dot:SetPoint("CENTER", b, "TOPRIGHT", -1, -1)
    local ok = C.successBright
    b.dot:SetVertexColor(ok[1], ok[2], ok[3], 1)
    b.dot:Hide()
    b:SetScript("OnClick", function(self)
        K.Set(KEY, "dungeonPlan", self.floor == 0)
        DM.ShowFloor(self.floor)
    end)
    b:SetScript("OnEnter", function(self)
        local gt = _G.GameTooltip
        gt:SetOwner(self, "ANCHOR_BOTTOM")
        gt:SetText(self.tip or "", 1, 1, 1)
        local m = C.textMuted
        if self.here then local ok = C.successBright gt:AddLine("Hier bist du", ok[1], ok[2], ok[3]) end
        if self.floor == 0 then gt:AddLine("Aus den Kartenbildern der Minikarte: zeigt auch deine eigene Lage, Wege und Zoom.", m[1], m[2], m[3], true) end
        gt:Show()
    end)
    b:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    f.chips[i] = b
    return b
end

function DM.FloorName(i)
    local v = DM.view
    -- 1.1.30.0: der Name, den das deutsche Spiel dort anzeigt.
    local DF = WeintCodex.UIDungeonFloor
    local own2 = DF and v and DF.Label(v.inst, i)
    if own2 then return own2 end
    local fl = v and v.map and v.map.floors[i]
    local n = fl and fl.name
    if type(n) ~= "string" then return nil end
    -- Der Name des Dungeons, eine blosse Nummer ("City of Dalaran (2)") oder
    -- der Vorspann ("The Temple of ... – Entrance") sagt nichts ueber die Ebene.
    local own = v.map.name or ""
    if own ~= "" and n:sub(1, #own) == own then n = n:sub(#own + 1):gsub("^[%s–:%-]+", "") end
    n = n:gsub("^%(%d+%)$", ""):gsub("^%d+$", "")
    if n == "" then return nil end
    return n
end

function DM.FillHead()
    local f = DM.view
    if not (f and f.map and f.floor and f.chips) then return end
    local MMm = WeintCodex.UIDungeonMM
    local n = #f.map.floors
    local plan = MMm and MMm.Has(f.inst) or false
    local W = Num(f:GetWidth()) or 800
    local right = 8 + 84 + 6 + 80 + 14
    local count = n + (plan and 1 or 0)
    -- Name links, dahinter klein Stufen und Ebene.
    local list = DM.BossList(f.inst)
    local d = DM.Dungeon(list.dungeons and list.dungeons[1])
    f.title:SetText((d and #list.dungeons == 1 and d.name) or f.map.name or (d and d.name) or "Dungeon")
    local parts = {}
    local D = WeintCodex.DungeonData
    local lv = d and #list.dungeons == 1 and D and D.LevelRange and D.LevelRange(d)
    if lv then parts[1] = "Stufe " .. (lv:gsub(" ", "")) end
    if f.floor == 0 then parts[#parts + 1] = "Lageplan"
    elseif n > 1 then parts[#parts + 1] = "Ebene " .. f.floor .. " von " .. n end
    f.sub:SetText(table.concat(parts, "  ·  "))
    -- Reiter der Ebenen: mit Namen, wenn alle nebeneinander passen.
    for _, b in ipairs(f.chips) do b:Hide() end
    if count < 2 then f.chipsW = 0 DM.HeadWidth(W, right, 0) return end
    local total = 0
    local function Label(i, long)
        if i == 0 then return "Lageplan" end
        return long and DM.FloorName(i) or tostring(i)
    end
    local function Place(long)
        total = 0
        local k = 0
        for i = 1, n + 1 do
            local fl = i <= n and i or 0
            if fl ~= 0 or plan then
                k = k + 1
                local b = Chip(f, k)
                b.floor = fl
                b.tip = fl == 0 and "Lageplan" or ("Ebene " .. fl .. (DM.FloorName(fl) and (": " .. DM.FloorName(fl)) or ""))
                b.text:SetText(n == 1 and fl == 1 and "Karte" or Label(fl, long))
                local bw = math.max(24, (Num(b.text:GetStringWidth()) or 20) + 14)
                b:SetWidth(bw)
                total = total + bw + 3
            end
        end
        return k
    end
    local room = W - right - 230
    local k = Place(true)
    if total > room then
        k = Place(false)
        -- Nur Nummern in den Reitern: den Namen der Ebene nennt die Unterzeile.
        local fname = f.floor > 0 and DM.FloorName(f.floor)
        if fname then f.sub:SetText(table.concat(parts, "  ·  ") .. ": " .. fname) end
    end
    local x = -right
    local DF = WeintCodex.UIDungeonFloor
    local me = DF and DF.Floor(f.inst)
    for i = k, 1, -1 do
        local b = f.chips[i]
        b:ClearAllPoints()
        b:SetPoint("RIGHT", f.headBar, "RIGHT", x, 0)
        x = x - (Num(b:GetWidth()) or 24) - 3
        local on = b.floor == f.floor
        local g, s = Gold(), C.surface2 or C.surface1
        local bg, tc = on and g or s, on and (C.ink or C.surface0) or C.textMuted
        b.bg:SetColorTexture(bg[1], bg[2], bg[3], on and 1 or 0.9)
        b.text:SetTextColor(tc[1], tc[2], tc[3])
        Ink(b.text, 11, on)
        b.here = me ~= nil and me == b.floor
        b.dot:SetShown(b.here)
        b:Show()
    end
    f.chipsW = total
    DM.HeadWidth(W, right, total)
end

-- Name und Unterzeile teilen sich, was die Reiter uebrig lassen.
function DM.HeadWidth(W, right, chips)
    local f = DM.view
    local room = math.max(80, W - right - chips - 20 - (DM.TITLE_X - 12))
    local tw = math.min(room, (Num(f.title:GetStringWidth()) or 100) + 2)
    f.title:SetWidth(tw)
    f.sub:SetWidth(math.max(1, room - tw - 12))
    f.sub:SetShown(room - tw > 60)
end

--------------------------------------------------
-- Bauen
--------------------------------------------------

function DM.BuildPanel(f, Button)
    local s1 = C.surface1 or C.bgMid
    local lvl = Num(f:GetFrameLevel()) or 1
    local head = CreateFrame("Frame", nil, f)
    head:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    head:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
    head:SetHeight(DM.HEAD)
    head:SetFrameLevel(lvl + 1)
    Fill(head, s1)
    Line(head, "BOTTOMLEFT", "BOTTOMRIGHT"):SetHeight(1)
    f.headBar = head
    f.chips = {}

    local b = C.textBright
    f.title = K.NewText(head, 14)
    f.title:SetPoint("LEFT", head, "LEFT", DM.TITLE_X, 0)
    f.title:SetJustifyH("LEFT")
    f.title:SetTextColor(b[1], b[2], b[3])
    if f.title.SetWordWrap then f.title:SetWordWrap(false) end
    f.sub = Text(head, 11, C.textMuted)
    f.sub:SetPoint("LEFT", f.title, "RIGHT", 10, -1)

    f.world = Button(f, "Weltkarte", function() DM.StepAside() end)
    f.world:SetSize(84, 20)
    f.world:SetPoint("RIGHT", head, "RIGHT", -8, 0)
    f.list = Button(f, "Nur Karte", function() DM.SetPanelOpen(not DM.PanelOpen()) end)
    f.list:SetSize(80, 20)
    f.list:SetPoint("RIGHT", f.world, "LEFT", -6, 0)
    f.world:SetFrameLevel(lvl + 3)
    f.list:SetFrameLevel(lvl + 3)

    -- Rechts: Bosse, darunter die Quests (view.qpanel, ui/dungeonmap.lua).
    local side = CreateFrame("Frame", nil, f)
    side:SetFrameLevel(lvl + 20)
    side:EnableMouse(true)
    side:EnableMouseWheel(true)
    Fill(side, s1)
    Line(side, "TOPLEFT", "BOTTOMLEFT"):SetWidth(1)
    side.head = Text(side, 12, C.textBright)
    side.head:SetPoint("TOPLEFT", side, "TOPLEFT", 10, -7)
    side.count = Text(side, 10, C.successBright, "RIGHT")
    side.count:SetPoint("TOPRIGHT", side, "TOPRIGHT", -8, -8)
    side.none = Text(side, 11, C.textMuted)
    side.none:SetPoint("TOPLEFT", side.head, "BOTTOMLEFT", 0, -10)
    side.none:SetText("Kein Boss bekannt")
    side.none:Hide()
    local bs, g = C.border, Gold()
    side.track = side:CreateTexture(nil, "ARTWORK")
    side.track:SetColorTexture(bs[1], bs[2], bs[3], 1)
    side.track:SetWidth(2)
    side.track:SetPoint("TOPRIGHT", side, "TOPRIGHT", -1, -DM.HEAD_ROW - 4)
    side.thumb = side:CreateTexture(nil, "OVERLAY")
    side.thumb:SetColorTexture(g[1], g[2], g[3], 0.8)
    side.thumb:SetWidth(2)
    side.rows = {}
    side:SetScript("OnMouseWheel", function(_, delta)
        DM.bossOff = DM.bossOff - (delta or 0)
        DM.FillBossPanel()
    end)
    f.side = side

    -- Unten: der gewaehlte Boss.
    local strip = CreateFrame("Frame", nil, f)
    strip:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
    strip:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
    strip:SetFrameLevel(lvl + 21)
    strip:EnableMouse(true)
    strip:EnableMouseWheel(true)
    strip:SetScript("OnMouseWheel", function() end)
    Fill(strip, s1)
    Line(strip, "TOPLEFT", "TOPRIGHT"):SetHeight(1)
    strip.face = strip:CreateTexture(nil, "ARTWORK")
    strip.face:SetPoint("LEFT", strip, "LEFT", 12, 0)
    strip.art = strip:CreateTexture(nil, "ARTWORK")
    strip.art:SetPoint("LEFT", strip, "LEFT", 8, 0)
    strip.name = Text(strip, 14, C.textBright)
    strip.sub = Text(strip, 11, C.textMuted)
    strip.sub:SetPoint("TOPLEFT", strip.name, "BOTTOMLEFT", 0, -3)
    strip.tip = Text(strip, 11, C.textNormal)
    strip.tip:SetPoint("TOPLEFT", strip.sub, "BOTTOMLEFT", 0, -5)
    strip.tip:SetJustifyV("TOP")
    if strip.tip.SetWordWrap then strip.tip:SetWordWrap(true) end
    strip.sLabel = Text(strip, 11, C.textMuted)
    strip.iLabel = Text(strip, 11, C.textMuted)
    strip.legend, strip.icons = {}, {}
    strip.tipFull = false
    strip:SetScript("OnEnter", function(self)
        if not (self.tipFull and DM.pick) then return end
        local gt, n, m = _G.GameTooltip, C.textNormal, C.textMuted
        gt:SetOwner(self, "ANCHOR_TOP")
        gt:SetText(DM.pick.b.name, 1, 1, 1)
        gt:AddLine(self.tipFull, n[1], n[2], n[3], true)
        gt:AddLine("Tipp von Spielern gesammelt", m[1], m[2], m[3])
        gt:Show()
    end)
    strip:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    strip.codex = Button(strip, "Im Codex", function()
        if DM.pick then DM.OpenBoss(DM.pick.dungeon, DM.pick.boss) end
    end)
    strip.codex:SetSize(70, 18)
    strip.close = Button(strip, "×", function()
        DM.pick = nil
        DM.PlacePins()
    end)
    strip.close:SetSize(20, 18)
    f.strip = strip
end

-- Alles, was an der Karte haengt, neu fuellen (nach jedem Setzen der Punkte).
function DM.FillPanels()
    if not (DM.view and DM.view.side) then return end
    DM.FillQuestPanel()
    DM.FillBossPanel()
    DM.FillStrip()
end

--------------------------------------------------
-- Kleine Karte fuer die Seiten des Codex (Dungeon: Reiter "Karte", Schlachtzug)
--------------------------------------------------
-- Dieselben Bilder und Bosspunkte wie die grosse Karte, nur zum Ansehen:
-- Klick auf einen Boss ruft onBoss, Klick auf die Karte oeffnet die grosse.
-- Farbe: der Akzent der Codex-Seiten, nicht das Gold der Spielfenster.
-- Rueckgabe: Rahmen und seine Hoehe, oder nil (keine Karte).
DM.previewFloor = {}
function DM.Preview(parent, inst, maxW, maxH, onBoss)
    local maps = WeintCodex.DungeonMapData and WeintCodex.DungeonMapData.MAPS
    local map = maps and maps[inst]
    if not map or #map.floors == 0 or maxW < 200 or maxH < 120 then return nil end
    local n = #map.floors
    local foot = 18 + (n > 1 and 26 or 0)
    local f = CreateFrame("Button", nil, parent)
    f.page = CreateFrame("Frame", nil, f)
    f.tiles, f.pins, f.chips = {}, {}, {}
    f.credit = Text(f, 10, C.textFaint)
    f:SetScript("OnClick", function()
        DM.AskFloor(inst, f.floor)
        DM.ShowInstance(inst)
    end)
    -- Ueber der Karte, unter Bosspunkten und Ebenen (lift 1; die liegen hoeher).
    DM.AttachOpen(f, inst, function() DM.AskFloor(inst, f.floor) end, 1)

    local function PinAt(i)
        local b = f.pins[i]
        if b then return b end
        b = CreateFrame("Button", nil, f.page)
        b.ring = b:CreateTexture(nil, "BACKGROUND")
        b.ring:SetTexture(K.MEDIA .. "disc_hd")
        b.ring:SetAllPoints(b)
        b.art = b:CreateTexture(nil, "ARTWORK")
        b.art:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
        b.art:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
        b.num = Text(b, 10, C.textBright, "CENTER")
        b.num:SetPoint("CENTER", b, "CENTER", 0, 0)
        b:SetScript("OnEnter", function(self)
            local gt = _G.GameTooltip
            gt:SetOwner(self, "ANCHOR_RIGHT")
            DM.BossTip(gt, self.dungeon, self.boss)
            gt:Show()
        end)
        b:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
        b:SetScript("OnClick", function(self) if onBoss then onBoss(self.dungeon, self.boss) end end)
        f.pins[i] = b
        return b
    end

    -- Die Groesse gilt fuer alle Ebenen, damit die Seite beim Blaettern steht.
    local s = math.min(maxW / DM.PIC_W, (maxH - foot) / DM.PIC_H)
    local w, h = math.floor(DM.PIC_W * s), math.floor(DM.PIC_H * s)
    f:SetSize(w, h + foot)
    f.page:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    f.page:SetSize(w, h)

    function f.SetFloor(i)
        f.floor = i
        DM.previewFloor[inst] = i
        local fl = map.floors[i]
        local list = fl.files or fl.tiles or fl.place or {}
        local fw, fh = (fl.files and 1024) or (fl.place and fl.w) or DM.PIC_W, (fl.files and (fl.h or 684)) or (fl.place and fl.h) or DM.PIC_H
        local k = math.min(w / fw, h / fh)
        local ox = (w - fw * k) / 2
        for j = 1, math.max(#f.tiles, #list) do
            local t = f.tiles[j]
            if not t then
                t = f.page:CreateTexture(nil, "ARTWORK")
                f.tiles[j] = t
            end
            local e = list[j]
            t:SetShown(e ~= nil)
            if e then
                t:ClearAllPoints()
                if fl.files then
                    local th = j == 1 and 512 or (fh - 512)
                    pcall(t.SetTexture, t, e)
                    t:SetSize(1024 * k, th * k)
                    t:SetPoint("TOPLEFT", f.page, "TOPLEFT", ox, j == 1 and 0 or -512 * k)
                    t:SetTexCoord(0, 1, 0, j == 1 and 1 or th / 256)
                elseif fl.place then
                    pcall(t.SetTexture, t, e[1])
                    t:SetSize(e[4] * k, e[5] * k)
                    t:SetPoint("TOPLEFT", f.page, "TOPLEFT", ox + e[2] * k, -e[3] * k)
                    if fl.flip then t:SetTexCoord(1, 0, 1, 0) else t:SetTexCoord(0, 1, 0, 1) end
                else
                    local col, row = (j - 1) % 4, math.floor((j - 1) / 4)
                    local tw, th = math.min(256, DM.PIC_W - col * 256), math.min(256, DM.PIC_H - row * 256)
                    pcall(t.SetTexture, t, e)
                    t:SetSize(tw * k, th * k)
                    t:SetPoint("TOPLEFT", f.page, "TOPLEFT", ox + col * 256 * k, -row * 256 * k)
                    t:SetTexCoord(0, tw / 256, 0, th / 256)
                end
            end
        end
        for _, b in ipairs(f.pins) do b:Hide() end
        local m, size = 0, math.max(16, math.floor(30 * math.min(1, k)))
        for _, p in ipairs(DM.Pins(inst, i)) do
            local boss = DM.Boss(p[1], p[2])
            if boss then
                m = m + 1
                local b = PinAt(m)
                b.dungeon, b.boss = p[1], p[2]
                b:SetSize(size, size)
                b:ClearAllPoints()
                b:SetPoint("CENTER", f.page, "TOPLEFT", ox + p[4] * fw * k, -p[5] * fh * k)
                b:SetFrameLevel((Num(f.page:GetFrameLevel()) or 1) + 5)
                local quest = DM.QuestCount(p[1], p[2]) > 0
                local c = quest and C.blueBright or C.accent
                b.ring:SetVertexColor(c[1], c[2], c[3], 1)
                local file = DM.ArtFile(p[1], p[2])
                b.art:SetTexture(file or (K.MEDIA .. "disc_hd"))
                local d = C.surface0
                if file then b.art:SetVertexColor(1, 1, 1, 1) else b.art:SetVertexColor(d[1], d[2], d[3], 1) end
                b.num:SetText(file and "" or tostring(boss.order or ""))
                b:Show()
            end
        end
        f.count = m
        f.credit:ClearAllPoints()
        f.credit:SetPoint("TOPLEFT", f.page, "BOTTOMLEFT", 0, -4)
        f.credit:SetText(fl.credit and (fl.credit .. "  ·  Klick: groß öffnen") or "Klick: groß öffnen")
        for j, b in ipairs(f.chips) do
            local on = j == i
            local bg, tc = on and C.accent or C.surface2, on and C.surface0 or C.textMuted
            b.bg:SetColorTexture(bg[1], bg[2], bg[3], 1)
            b.text:SetTextColor(tc[1], tc[2], tc[3])
            Ink(b.text, 11, on)
        end
    end
    if n > 1 then
        local label = Text(f, 11, C.textMuted)
        label:SetPoint("TOPLEFT", f.page, "BOTTOMLEFT", 0, -24)
        label:SetText("Ebene")
        for i = 1, n do
            local b = CreateFrame("Button", nil, f)
            b:SetFrameLevel((Num(f:GetFrameLevel()) or 1) + 6)
            b:SetSize(24, 20)
            b:SetPoint("TOPLEFT", f.page, "BOTTOMLEFT", 42 + (i - 1) * 27, -21)
            b.bg = Fill(b, C.surface2)
            b.text = Text(b, 11, C.textMuted, "CENTER")
            b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
            b.text:SetText(tostring(i))
            b:SetScript("OnClick", function() f.SetFloor(i) end)
            f.chips[i] = b
        end
    end
    f.SetFloor(math.min(n, DM.previewFloor[inst] or 1))
    return f, h + foot
end
