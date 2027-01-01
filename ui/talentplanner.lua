--------------------------------------------------
-- WeintCodex :: Komfort - Fenster des Talentplaners
--------------------------------------------------
-- 1.2.0.4 (Spieler mit Bild: "Das sieht noch nicht nach Codex aus. Mach das
-- besser" und "wie verhaelt sich das, wenn ich mich verskillt haben sollte?").
-- Rechnen und Speichern: ui/talentbuilds.lua. Hier nur das Fenster:
--   links   die gespeicherten Plaene mit Name, Speichern, Folgen, Teilen
--   Mitte   drei Baeume als Karten, Verbindungen zwischen Talenten
--   unten   die Reihenfolge, ein Feld je Stufe von 10 bis 60
--   Zeile   was gerade wichtig ist - auch: was im Spiel vom Plan abweicht
--------------------------------------------------

local TB = WeintCodex.UITalentBuilds
local K = WeintCodex.UIKit
local C = WeintCodex.Colors

local SPELL, RANKS, ROW, TREE, COL, NEEDS = 1, 2, 3, 4, 5, 6
local ICON, GAP, PAD = 36, 8, 14
local LIST_W, ROW_H, PLANS = 188, 36, 9
local CARD_W = PAD * 2 + 4 * ICON + 3 * GAP
local CARD_H = 46 + 7 * ICON + 6 * GAP + PAD
local SLOT, PER_ROW = 21, 26
TB.W = 14 + LIST_W + 16 + 3 * CARD_W + 2 * 10 + 14
TB.H = 62 + CARD_H + 12 + 64 + 12 + 30 + 14
TB.CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

-- class, points: was gerade zu sehen ist; sel: der gespeicherte Plan dazu;
-- dirty: seit dem Speichern geaendert.
TB.class, TB.points, TB.sel, TB.dirty = nil, {}, nil, false
local win
local buttons = {}     -- [Talent] = Kachel
local note, sure       -- Zeile nach einem Klick; offene Rueckfrage

local function Text(parent, size, color, justify)
    local t = K.NewText(parent, size)
    t:SetTextColor(unpack(color))
    t:SetJustifyH(justify or "LEFT")
    t:SetWordWrap(false)
    return t
end
local function Fill(t, c, a) t:SetColorTexture(c[1], c[2], c[3], a or 1) end
local function Mine() return TB.class == TB.PlayerClass() end

function TB.SpellName(node)
    local t = (TB.Tree(TB.class) or {})[node]
    local cs = _G.C_Spell
    local n = t and cs and cs.GetSpellName and K.Plain(cs.GetSpellName(t[SPELL]))
    return type(n) == "string" and n ~= "" and n or ("Talent " .. tostring(node))
end
local function SpellIcon(spell)
    local cs = _G.C_Spell
    return cs and cs.GetSpellTexture and K.Plain(cs.GetSpellTexture(spell)) or 134400
end
local function ClassName(class)
    return WeintCodex.Names.ClassLabel(class) or class
end
-- "Name ×2, Name" aus { [Talent] = Anzahl }.
function TB.Names(by)
    local ids, out = {}, {}
    for node in pairs(by) do ids[#ids + 1] = node end
    table.sort(ids)
    for i, node in ipairs(ids) do out[i] = TB.SpellName(node) .. (by[node] > 1 and (" ×" .. by[node]) or "") end
    return table.concat(out, ", ")
end

-- Nicht Gespeichertes geht erst beim zweiten Klick verloren.
local function Sure(key, text)
    if sure == key then sure = nil return true end
    sure, note = key, text
    TB.Paint()
    return false
end
local function Keep(key)
    if not TB.dirty or #TB.points == 0 then return true end
    return Sure(key, "Deine Änderungen sind noch nicht gespeichert. Noch einmal klicken verwirft sie.")
end
local function Note(text) note, sure = text, nil TB.Paint() end

--------------------------------------------------
-- Was die Knoepfe tun
--------------------------------------------------
function TB.SetPoints(points, sel, dirty)
    TB.points = {}
    for i, n in ipairs(points or {}) do TB.points[i] = n end
    TB.sel, TB.dirty, note, sure = sel, dirty or false, nil, nil
    if win then win.name:SetText(sel and sel.name or "") win.name:ClearFocus() end
end
function TB.Load(plan)
    if plan == TB.sel and not TB.dirty then return end
    if not Keep(plan) then return end
    TB.SetPoints(plan.points, plan)
    TB.Paint()
end
function TB.NewPlan()
    if not Keep("new") then return end
    TB.SetPoints({})
    TB.Paint()
end
function TB.Click(node, button)
    local ok, why
    if button == "RightButton" then ok, why = TB.Remove(TB.class, TB.points, node)
    else ok, why = TB.Add(TB.class, TB.points, node) end
    note, sure = (not ok) and why or nil, nil
    if ok then TB.dirty = true end
    TB.Paint()
end
function TB.SaveAs(name)
    name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then win.name:SetFocus() return Note("Gib dem Plan links einen Namen, dann speichern.") end
    if #TB.points == 0 then return Note("Ein leerer Plan lässt sich nicht speichern.") end
    local hit
    for _, b in ipairs(TB.Builds(TB.class) or {}) do if b.name == name then hit = b end end
    if hit and hit ~= TB.sel and not Sure("save:" .. name, "„" .. name .. "“ gibt es schon. Noch einmal klicken überschreibt ihn.") then return end
    if not TB.Save(TB.class, name, TB.points) then return Note("Das ließ sich nicht speichern.") end
    for _, b in ipairs(TB.Builds(TB.class)) do if b.name == name then TB.sel = b end end
    TB.dirty = false
    win.name:ClearFocus()
    Note("Gespeichert: " .. name)
    TB.Refollow()
end
function TB.Delete()
    local plan = TB.sel
    if not plan then return Note("Wähle links einen gespeicherten Plan.") end
    if not Sure("del", "„" .. plan.name .. "“ löschen? Noch einmal klicken löscht ihn endgültig.") then return end
    local followed = Mine() and TB.Followed() == plan
    local list = TB.Builds(TB.class) or {}
    for i, b in ipairs(list) do if b == plan then table.remove(list, i) break end end
    if followed then TB.Follow(nil) end
    TB.SetPoints({})
    Note("Gelöscht: " .. plan.name)
    TB.Refollow()
end
function TB.ToggleFollow()
    if not Mine() then return Note("Folgen geht nur mit einem Plan deiner eigenen Klasse.") end
    if not TB.sel or TB.dirty then return Note("Erst speichern, dann folgen.") end
    if TB.Followed() == TB.sel then TB.Follow(nil) else TB.Follow(TB.sel.name) end
    Note(nil)
    TB.Refollow()
end
-- Ein geteilter Text im Namensfeld wird zum Plan.
function TB.Paste(text)
    if type(text) ~= "string" or not text:find("^%s*" .. TB.PREFIX .. ":") then return false end
    local class, points = TB.Import(text)
    if not class then win.name:SetText("") Note(points) return true end
    TB.class = class
    TB.Layout()
    TB.SetPoints(points, nil, true)
    Note("Plan für " .. ClassName(class) .. " eingefügt. Gib ihm einen Namen und speichere ihn.")
    return true
end
function TB.ShowClass(class)
    if class == TB.class or not TB.Tree(class) then return end
    if not Keep("class:" .. class) then return end
    TB.class = class
    TB.Layout()
    TB.SetPoints({})
    TB.Paint()
end

-- Was im Spiel gelernt ist, gegen den Plan im Fenster: Abweichung oder nil.
-- Erst wenn der Plan steht (gespeichert oder voll) - wer gerade plant, hat
-- sich nicht verskillt.
function TB.Shown()
    if not Mine() or #TB.points == 0 then return nil end
    if not ((TB.sel and not TB.dirty) or #TB.points >= TB.MAX_POINTS) then return nil end
    return TB.Drift(TB.points, TB.Learned())
end

-- Die Zeile unten: Text, Farbe, Knopf, was er tut.
function TB.Status()
    if note then return note, C.warningBright end
    local d = TB.Shown()
    if d and d.n > 0 then
        local text = "Nicht im Plan: " .. TB.Names(d.by) .. ". "
            .. (d.lost > 0 and ("Dir " .. (d.lost == 1 and "fehlt am Ende 1 Punkt" or "fehlen am Ende " .. d.lost .. " Punkte") .. ".")
                or "Der Plan geht trotzdem noch auf.")
        return text, C.dangerBright, "Plan anpassen", function()
            local new, gone = TB.Adapt(TB.class, TB.points, TB.Learned())
            if not new then return Note("Der Stand im Spiel lässt sich nicht übernehmen.") end
            local sel = TB.sel
            TB.SetPoints(new, sel, true)
            Note("Angepasst" .. (_G.next(gone) and (", dafür fällt weg: " .. TB.Names(gone)) or "") .. ". Noch nicht gespeichert.")
        end
    end
    if d and TB.HasStaged() then
        return "Vorgemerkt, aber noch nicht gelernt. Bestätige im Talentfenster " .. TB.ApplyText() .. ".", C.warningBright
    end
    if d then
        local node = TB.NextOf(TB.points, TB.Learned())
        local n = TB.Stageable(TB.points) or 0
        return ("Im Spiel gelernt: %d von %d Punkten dieses Plans."):format(d.done, #TB.points)
            .. (node and (" Als Nächstes: " .. TB.SpellName(node) .. ".") or " Fertig."), C.textMuted,
            n > 0 and "Punkte vormerken" or nil, function()
                local ok, why = TB.Stage(TB.points, function(text, good)
                    -- Der Planer liegt ueber dem Talentfenster: Platz machen.
                    if good then win:Hide() print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. text) else Note(text) end
                end)
                if not ok then Note(why) end
            end
    end
    if Mine() and #TB.points == 0 then
        local ranks = TB.Learned()
        local n = ranks and TB.SpentPoints(ranks) or 0
        if n > 0 then
            return "Du hast im Spiel schon " .. (n == 1 and "1 Punkt" or n .. " Punkte") .. " verteilt.", C.textMuted, "Stand übernehmen", function()
                local p = TB.FromRanks(TB.class, TB.Learned())
                if not p then return Note("Der Stand im Spiel lässt sich nicht übernehmen.") end
                TB.SetPoints(p, nil, true)
                TB.Paint()
            end
        end
    end
    return "Linksklick setzt einen Punkt, Rechtsklick nimmt ihn zurück.", C.textDim
end

--------------------------------------------------
-- Zeichnen
--------------------------------------------------
local function PaintTiles(count, spent, drift)
    local tree = TB.Tree(TB.class) or {}
    local full = #TB.points >= TB.MAX_POINTS
    local A, D = C.accent, C.danger
    for node, b in pairs(buttons) do
        local t = tree[node]
        local r, max = count[node] or 0, t[RANKS]
        local need = t[NEEDS]
        local met = not need or (count[need] or 0) >= (tree[need] and tree[need][RANKS] or 1)
        local open = met and not full and (spent[t[TREE]] or 0) >= TB.ROW_POINTS * (t[ROW] - 1)
        local wrong = drift and drift.by[node]
        b.icon:SetDesaturated(r == 0)
        b.icon:SetAlpha(r > 0 and 1 or open and 0.75 or 0.28)
        b.rank:SetText((r > 0 or open) and (r .. "/" .. max) or "")
        b.rank:SetTextColor(unpack(r >= max and C.accentBright or r > 0 and C.textBright or C.textMuted))
        b.chip:SetShown(r > 0 or open)
        local e = wrong and D or r > 0 and A or open and C.borderStrong or C.border
        b.edge:SetSize((wrong or r >= max) and 2 or 1)
        b.edge:SetColor(e[1], e[2], e[3], (wrong or r >= max or r == 0) and 1 or 0.65)
        b.wrong:SetShown(wrong and true or false)
        if b.line then Fill(b.line, met and A or C.borderStrong, met and 0.9 or 1) end
    end
end

local function PaintStrip()
    local tree = TB.Tree(TB.class) or {}
    local ranks = Mine() and TB.Learned() or nil
    local nextNode = ranks and TB.NextOf(TB.points, ranks)
    local want, found = {}, false
    for i, s in ipairs(win.slots) do
        local node = TB.points[i]
        s.node = node or false
        s.icon:SetShown(node and true or false)
        s.done:Hide()
        s.edge:SetColor(C.border[1], C.border[2], C.border[3], 1)
        if node then
            want[node] = (want[node] or 0) + 1
            s.rank = want[node]
            s.icon:SetTexture(SpellIcon(tree[node][SPELL]))
            local have = ranks and (ranks[node] or 0) >= want[node]
            s.done:SetShown(have and true or false)
            s.icon:SetAlpha(1)
            if node == nextNode and not have and not found then
                found = true
                s.edge:SetColor(C.accent[1], C.accent[2], C.accent[3], 1)
            end
        end
    end
end

local function PaintPlans()
    local list = TB.Builds(TB.class) or {}
    local followed = Mine() and TB.Followed() or nil
    win.off = math.max(0, math.min(win.off, #list - PLANS))
    for i, row in ipairs(win.rows) do
        local b = list[i + win.off]
        row.plan = b or false
        row:SetShown(b and true or false)
        if b then
            local on = b == TB.sel
            local _, sp = TB.Ranks(b.points)
            row.name:SetText(b.name .. (on and TB.dirty and " *" or ""))
            row.sub:SetText((sp[1] or 0) .. " / " .. (sp[2] or 0) .. " / " .. (sp[3] or 0))
            row.tag:SetShown(b == followed)
            row.mark:SetShown(on)
            Fill(row.bg, on and C.surface3 or C.surface2, on and 1 or 0.7)
        end
    end
    win.empty:SetShown(#list == 0)
    win.follow:SetText(followed and followed == TB.sel and "Nicht mehr folgen" or "Beim Leveln folgen")
end

function TB.Paint()
    if not win or not TB.class then return end
    local count, spent = TB.Ranks(TB.points)
    PaintTiles(count, spent, TB.Shown())
    for i, card in ipairs(win.cards) do
        local n = spent[i] or 0
        local spec = WeintCodex.Specs.ByIndex(TB.class, i)
        card.name:SetText(spec and spec.name or ("Baum " .. i))
        card.points:SetText(n)
        card.points:SetTextColor(unpack(n > 0 and C.accentBright or C.textFaint))
        card.meter:SetWidth(math.max(1, (CARD_W - 2 * PAD) * n / TB.MAX_POINTS))
        card.meter:SetShown(n > 0)
    end
    local n = #TB.points
    win.sub:SetText(ClassName(TB.class))
    win.total:SetText(n .. " / " .. TB.MAX_POINTS)
    win.level:SetText(n > 0 and ("Punkte · Stufe " .. (n + TB.FIRST_LEVEL - 1)) or "Punkte")
    for _, b in ipairs(win.classes) do
        b.icon:SetAlpha(b.class == TB.class and 1 or 0.35)
        b.line:SetShown(b.class == TB.class)
    end
    PaintStrip()
    PaintPlans()
    local text, color, label, act = TB.Status()
    win.status:SetText(text)
    win.status:SetTextColor(unpack(color))
    Fill(win.statusMark, color, 1)
    win.act:SetShown(label and true or false)
    if label then win.act:SetText(label) end
    win.act.run = act or false
    win.status:SetWidth(win.bar:GetWidth() - 22 - (label and win.act:GetWidth() + 10 or 0))
end

-- Der Client hat Punkte oder Talente gemeldet.
function TB.PaintOpen() if win and win:IsShown() then TB.Paint() end end

--------------------------------------------------
-- Bauen
--------------------------------------------------
local function Tile(card)
    local b = CreateFrame("Button", nil, card)
    b:SetSize(ICON, ICON)
    b.line, b.stem = false, false
    b.back = b:CreateTexture(nil, "BACKGROUND")
    b.back:SetAllPoints(b)
    Fill(b.back, C.surface1)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints(b)
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.edge = K.Border(b, 1, 0, 0, 0, 1, "BORDER")
    b.hover = b:CreateTexture(nil, "ARTWORK", nil, 2)
    b.hover:SetAllPoints(b)
    Fill(b.hover, C.textBright, 0.14)
    b.hover:Hide()
    b.chip = b:CreateTexture(nil, "ARTWORK", nil, 3)
    b.chip:SetColorTexture(0, 0, 0, 0.8)
    b.rank = K.NewText(b, 10, "OVERLAY")
    b.rank:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 1)
    b.chip:SetPoint("TOPLEFT", b.rank, "TOPLEFT", -3, 1)
    b.chip:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    b.wrong = K.NewText(b, 15, "OVERLAY")
    b.wrong:SetPoint("TOPLEFT", b, "TOPLEFT", 2, 0)
    b.wrong:SetTextColor(unpack(C.danger))
    b.wrong:SetShadowOffset(1, -1)
    b.wrong:SetText("×")
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetScript("OnClick", function(self, button) TB.Click(self.node, button) end)
    b:SetScript("OnEnter", function(self) self.hover:Show() TB.Tip(self, self.node) end)
    b:SetScript("OnLeave", function(self) self.hover:Hide() _G.GameTooltip:Hide() end)
    return b
end

-- Zauber des Spiels, darunter: wann geplant, wie viel gelernt.
function TB.Tip(owner, node, level, rank)
    local t = (TB.Tree(TB.class) or {})[node]
    local tip = _G.GameTooltip
    if not (t and tip) then return end
    tip:SetOwner(owner, "ANCHOR_RIGHT")
    pcall(tip.SetSpellByID, tip, t[SPELL])
    local m, a = C.textMuted, C.accentBright
    tip:AddLine(" ")
    if level then
        tip:AddLine("Stufe " .. level .. ": Rang " .. rank .. " von " .. t[RANKS], a[1], a[2], a[3])
    else
        local at = {}
        for i, n in ipairs(TB.points) do if n == node then at[#at + 1] = tostring(i + TB.FIRST_LEVEL - 1) end end
        if #at > 0 then tip:AddLine("Geplant auf Stufe " .. table.concat(at, ", "), a[1], a[2], a[3]) end
    end
    local ranks = Mine() and TB.Learned()
    if ranks and ranks[node] then tip:AddLine("Im Spiel gelernt: " .. ranks[node] .. " von " .. t[RANKS], m[1], m[2], m[3]) end
    local d = TB.Shown()
    if d and d.by[node] then
        local r = C.dangerBright
        tip:AddLine(d.by[node] == 1 and "1 Punkt davon steht nicht im Plan" or d.by[node] .. " Punkte davon stehen nicht im Plan", r[1], r[2], r[3])
    end
    tip:Show()
end

local function X(col) return PAD + (col - 1) * (ICON + GAP) end
local function Y(row) return -46 - (row - 1) * (ICON + GAP) end

-- Die Talente der Klasse auf die Karten legen.
function TB.Layout()
    for _, b in pairs(buttons) do b:Hide() if b.line then b.line:Hide() end end
    wipe(buttons)
    local tree = TB.Tree(TB.class) or {}
    for node, t in pairs(tree) do
        local card = win.cards[t[TREE]]
        local key = t[COL] .. "/" .. t[ROW]
        local b = card.pool[key]
        if not b then b = Tile(card) card.pool[key] = b b:SetPoint("TOPLEFT", card, "TOPLEFT", X(t[COL]), Y(t[ROW])) end
        b.node = node
        b.icon:SetTexture(SpellIcon(t[SPELL]))
        b:Show()
        buttons[node] = b
    end
    for node, t in pairs(tree) do
        local from = t[NEEDS] and tree[t[NEEDS]]
        local b = buttons[node]
        if from then
            b.stem = b.stem or win.cards[t[TREE]]:CreateTexture(nil, "ARTWORK")
            b.line = b.stem
            b.line:ClearAllPoints()
            -- Die Baeume kennen nur gerade Verbindungen: gleiche Spalte oder gleiche Reihe.
            if from[COL] == t[COL] then
                b.line:SetSize(2, (t[ROW] - from[ROW]) * (ICON + GAP) - ICON)
                b.line:SetPoint("TOPLEFT", b:GetParent(), "TOPLEFT", X(t[COL]) + ICON / 2 - 1, Y(from[ROW]) - ICON)
            else
                local l = math.min(from[COL], t[COL])
                b.line:SetSize(math.abs(t[COL] - from[COL]) * (ICON + GAP) - ICON, 2)
                b.line:SetPoint("TOPLEFT", b:GetParent(), "TOPLEFT", X(l) + ICON, Y(t[ROW]) - ICON / 2 + 1)
            end
            b.line:Show()
        else
            b.line = false
        end
    end
end

local function Btn(parent, text, kind, w, fn)
    return WeintCodex.CreateButton(parent, { text = text, kind = kind, width = w, height = 24, size = 11, radius = 0, onClick = fn })
end

local function BuildHead()
    win.head = Text(win, 16, C.textBright)
    win.head:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -12)
    win.head:SetText("Talentplaner")
    win.sub = Text(win, 11, C.textMuted)
    win.sub:SetPoint("TOPLEFT", win.head, "BOTTOMLEFT", 0, -3)
    local close = CreateFrame("Button", nil, win)
    close:SetSize(18, 18)
    close:SetPoint("TOPRIGHT", win, "TOPRIGHT", -14, -14)
    local x = close:CreateTexture(nil, "ARTWORK")
    x:SetAllPoints(close)
    x:SetTexture(K.MEDIA .. "icon_close")
    x:SetVertexColor(unpack(C.textMuted))
    close:SetScript("OnEnter", function() x:SetVertexColor(unpack(C.textBright)) end)
    close:SetScript("OnLeave", function() x:SetVertexColor(unpack(C.textMuted)) end)
    close:SetScript("OnClick", function() win:Hide() end)
    win.total = Text(win, 18, C.textBright, "RIGHT")
    win.total:SetPoint("TOPRIGHT", close, "TOPLEFT", -14, 3)
    win.level = Text(win, 10, C.textMuted, "RIGHT")
    win.level:SetPoint("TOPRIGHT", win.total, "BOTTOMRIGHT", 0, -2)
    win.classes = {}
    for i, class in ipairs(TB.CLASSES) do
        local b = CreateFrame("Button", nil, win)
        b:SetSize(24, 28)
        b:SetPoint("TOPLEFT", win, "TOPLEFT", 14 + LIST_W + 16 + (i - 1) * 32, -16)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(24, 24)
        b.icon:SetPoint("TOP", b, "TOP", 0, 0)
        b.icon:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
        local tc = (_G.CLASS_ICON_TCOORDS or {})[class]
        if type(tc) == "table" then b.icon:SetTexCoord(tc[1], tc[2], tc[3], tc[4]) end
        b.line = b:CreateTexture(nil, "ARTWORK")
        b.line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 2, 0)
        b.line:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 0)
        b.line:SetHeight(2)
        Fill(b.line, C.accent)
        b.class = class
        b:SetScript("OnClick", function(self) TB.ShowClass(self.class) end)
        b:SetScript("OnEnter", function(self)
            self.icon:SetAlpha(1)
            _G.GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            _G.GameTooltip:SetText(ClassName(self.class))
            _G.GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function(self)
            self.icon:SetAlpha(self.class == TB.class and 1 or 0.35)
            _G.GameTooltip:Hide()
        end)
        win.classes[i] = b
    end
end

local function BuildList()
    local l = CreateFrame("Frame", nil, win)
    l:SetPoint("TOPLEFT", win, "TOPLEFT", 14, -62)
    l:SetSize(LIST_W, TB.H - 62 - 14)
    local cap = Text(l, 11, C.textMuted)
    cap:SetPoint("TOPLEFT", l, "TOPLEFT", 2, -4)
    cap:SetText("Gespeicherte Pläne")
    local new = Btn(l, "Neu", "secondary", 52, function() TB.NewPlan() end)
    new:SetPoint("TOPRIGHT", l, "TOPRIGHT", 0, 2)
    win.rows = {}
    for i = 1, PLANS do
        local r = CreateFrame("Button", nil, l)
        r:SetSize(LIST_W, ROW_H - 3)
        r:SetPoint("TOPLEFT", l, "TOPLEFT", 0, -28 - (i - 1) * ROW_H)
        r.bg = r:CreateTexture(nil, "BACKGROUND")
        r.bg:SetAllPoints(r)
        r.mark = r:CreateTexture(nil, "ARTWORK")
        r.mark:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
        r.mark:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
        r.mark:SetWidth(3)
        Fill(r.mark, C.accent)
        r.name = Text(r, 12, C.textBright)
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -3)
        r.name:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        r.sub = Text(r, 10, C.textDim)
        r.sub:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 10, 3)
        r.tag = Text(r, 10, C.accentBright, "RIGHT")
        r.tag:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -6, 3)
        r.tag:SetText("folgst du")
        r:SetScript("OnClick", function(self) if self.plan then TB.Load(self.plan) end end)
        r:Hide()
        win.rows[i] = r
    end
    l:EnableMouseWheel(true)
    l:SetScript("OnMouseWheel", function(_, d) win.off = (win.off) - d TB.Paint() end)
    win.empty = Text(l, 11, C.textDim)
    win.empty:SetPoint("TOPLEFT", l, "TOPLEFT", 2, -34)
    win.empty:SetWidth(LIST_W - 4)
    win.empty:SetWordWrap(true)
    win.empty:SetText("Noch keiner. Setz rechts Punkte, gib dem Plan unten einen Namen und speichere ihn.")

    -- Unten: Name und was man mit dem Plan tut.
    local half = (LIST_W - 6) / 2
    local drop = Btn(l, "Löschen", "danger", half, function() TB.Delete() end)
    drop:SetPoint("BOTTOMRIGHT", l, "BOTTOMRIGHT", 0, 0)
    local share = Btn(l, "Teilen", "secondary", half, function()
        if #TB.points == 0 then return Note("Ein leerer Plan lässt sich nicht teilen.") end
        K.ShowReport("Talentplan teilen", { TB.Export(TB.class, TB.points) })
    end)
    share:SetPoint("BOTTOMLEFT", l, "BOTTOMLEFT", 0, 0)
    win.follow = Btn(l, "Beim Leveln folgen", "secondary", LIST_W, function() TB.ToggleFollow() end)
    win.follow:SetPoint("BOTTOMLEFT", l, "BOTTOMLEFT", 0, 30)
    local save = Btn(l, "Speichern", "primary", LIST_W, function() TB.SaveAs(win.name:GetText()) end)
    save:SetPoint("BOTTOMLEFT", l, "BOTTOMLEFT", 0, 60)
    local eb = CreateFrame("EditBox", nil, l)
    eb:SetSize(LIST_W, 26)
    eb:SetPoint("BOTTOMLEFT", l, "BOTTOMLEFT", 0, 90)
    eb:SetAutoFocus(false)
    K.SetFont(eb, 12)
    if eb.SetTextInsets then eb:SetTextInsets(8, 8, 0, 0) end
    local bg = eb:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(eb)
    Fill(bg, C.surface1)
    K.Border(eb, 1, C.borderStrong[1], C.borderStrong[2], C.borderStrong[3], 1, "BORDER")
    local hint = Text(eb, 11, C.textDim)
    hint:SetPoint("LEFT", eb, "LEFT", 8, 0)
    hint:SetText("Name oder geteilter Text")
    eb:SetScript("OnTextChanged", function(self, byUser)
        local t = self:GetText() or ""
        hint:SetShown(t == "")
        if byUser then TB.Paste(t) end
    end)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    eb:SetScript("OnEnterPressed", function(self) TB.SaveAs(self:GetText()) end)
    win.name = eb
end

local function BuildTrees()
    local x0 = 14 + LIST_W + 16
    win.cards = {}
    for i = 1, 3 do
        local c = CreateFrame("Frame", nil, win)
        c:SetSize(CARD_W, CARD_H)
        c:SetPoint("TOPLEFT", win, "TOPLEFT", x0 + (i - 1) * (CARD_W + 10), -62)
        local bg = c:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(c)
        Fill(bg, C.surface2)
        K.Border(c, 1, C.border[1], C.border[2], C.border[3], 1, "BORDER")
        c.name = Text(c, 13, C.textBright)
        c.name:SetPoint("TOPLEFT", c, "TOPLEFT", PAD, -10)
        c.points = Text(c, 16, C.textFaint, "RIGHT")
        c.points:SetPoint("TOPRIGHT", c, "TOPRIGHT", -PAD, -8)
        local track = c:CreateTexture(nil, "BORDER")
        track:SetPoint("TOPLEFT", c, "TOPLEFT", PAD, -32)
        track:SetSize(CARD_W - 2 * PAD, 3)
        Fill(track, C.surface1)
        c.meter = c:CreateTexture(nil, "ARTWORK")
        c.meter:SetPoint("TOPLEFT", track, "TOPLEFT", 0, 0)
        c.meter:SetHeight(3)
        Fill(c.meter, C.accent)
        c.pool = {}
        win.cards[i] = c
    end

    -- Reihenfolge: ein Feld je Stufe.
    local w = 3 * CARD_W + 20
    local s = CreateFrame("Frame", nil, win)
    s:SetPoint("TOPLEFT", win, "TOPLEFT", x0, -62 - CARD_H - 12)
    s:SetSize(w, 64)
    local cap = Text(s, 11, C.textMuted)
    cap:SetPoint("TOPLEFT", s, "TOPLEFT", 0, 0)
    cap:SetText("Reihenfolge, Stufe 10 bis 60")
    local step = (w - SLOT) / (PER_ROW - 1)
    win.slots = {}
    for i = 1, TB.MAX_POINTS do
        local f = CreateFrame("Frame", nil, s)
        f:SetSize(SLOT, SLOT)
        local col, row = (i - 1) % PER_ROW, math.floor((i - 1) / PER_ROW)
        f:SetPoint("TOPLEFT", s, "TOPLEFT", math.floor(col * step + 0.5), -17 - row * (SLOT + 4))
        local bg = f:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(f)
        Fill(bg, C.surface1)
        f.edge = K.Border(f, 1, C.border[1], C.border[2], C.border[3], 1, "BORDER")
        f.icon = f:CreateTexture(nil, "ARTWORK")
        f.icon:SetAllPoints(f)
        f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        f.done = f:CreateTexture(nil, "OVERLAY")
        f.done:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
        f.done:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
        f.done:SetHeight(3)
        Fill(f.done, C.success)
        f:EnableMouse(true)
        f:SetScript("OnEnter", function(self)
            if self.node then
                TB.Tip(self, self.node, i + TB.FIRST_LEVEL - 1, self.rank)
                if buttons[self.node] then buttons[self.node].hover:Show() end
            end
        end)
        f:SetScript("OnLeave", function(self)
            _G.GameTooltip:Hide()
            if self.node and buttons[self.node] then buttons[self.node].hover:Hide() end
        end)
        win.slots[i] = f
    end

    -- Die Zeile darunter.
    local bar = CreateFrame("Frame", nil, win)
    bar:SetPoint("TOPLEFT", s, "BOTTOMLEFT", 0, -12)
    bar:SetSize(w, 30)
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    Fill(bg, C.surface2)
    win.statusMark = bar:CreateTexture(nil, "ARTWORK")
    win.statusMark:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    win.statusMark:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, 0)
    win.statusMark:SetWidth(3)
    win.status = Text(bar, 11, C.textMuted)
    win.status:SetPoint("LEFT", bar, "LEFT", 12, 0)
    win.act = Btn(bar, "", "secondary", nil, function(self) if self.run then self.run() end end)
    win.act:SetPoint("RIGHT", bar, "RIGHT", -3, 0)
    win.act:Hide()
    -- Lange Zeilen stehen ganz im Tooltip.
    bar:EnableMouse(true)
    bar:SetScript("OnEnter", function(self)
        _G.GameTooltip:SetOwner(self, "ANCHOR_TOP")
        _G.GameTooltip:SetText(win.status:GetText() or "", 1, 1, 1, 1, true)
        _G.GameTooltip:Show()
    end)
    bar:SetScript("OnLeave", function() _G.GameTooltip:Hide() end)
    win.bar = bar
end

local function Build()
    if win then return win end
    win = CreateFrame("Frame", "WeintCodexTalentPlanner", UIParent)
    win.off = 0
    win:SetSize(TB.W, TB.H)
    win:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    win:SetFrameStrata("DIALOG")
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", function(self) self:StartMoving() end)
    win:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    win.kachel = K.Kachel(win, { shadow = 10, solid = true })
    BuildHead()
    BuildList()
    BuildTrees()
    win:Hide()
    if type(_G.UISpecialFrames) == "table" then table.insert(_G.UISpecialFrames, "WeintCodexTalentPlanner") end
    TB.win = win
    return win
end

function TB.Open(class)
    class = class or TB.PlayerClass()
    if not TB.Tree(class) then
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Für deine Klasse gibt es keinen Talentbaum.")
        return
    end
    Build()
    if TB.class ~= class then TB.class = class TB.SetPoints({}) end
    TB.Layout()
    -- Nichts offen: mit dem Plan beginnen, dem man folgt.
    local f = Mine() and #TB.points == 0 and TB.Followed()
    if f then TB.SetPoints(f.points, f) end
    note, sure = nil, nil
    TB.Paint()
    win:Show()
end

-- /wcui speicher: interne Tabellen dieser Datei.
WeintCodex.Hold("ui/talentplanner.lua", function() return { buttons = buttons } end)
