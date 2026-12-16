--------------------------------------------------
-- WeintCodex :: Oberflaeche - Reiter "Ausrüstung" im Auktionshaus
--------------------------------------------------
-- 1.1.18.0, Sim-Bruecke Phase 4, auf Wunsch des Besitzers (Dezember 2026:
-- "der Punkt Sim ist ziemlich unscheinbar ... ein Tab neben Auktionen ...
-- meinen Charakter sehen, auf das jeweilige Item klicken und dort einen
-- Filter einstellen, unter anderem wie viel Gold ich ausgeben will").
--
-- Ein eigener Reiter unten am Auktionshaus, rechts neben "Auktionen". Er
-- steht nicht in der Reiterliste des Spiels (AuctionHouseFrame.Tabs) und
-- ruft kein PanelTemplates auf - Kaufen und Bieten sind geschuetzt, und
-- eine fremde Zeile in dieser Liste wuerde jeden Reiterwechsel des Spiels
-- mit unserem Code beruehren. Stattdessen legt er eine eigene, deckende
-- Flaeche ueber den Inhalt; ein Klick auf einen Reiter des Spiels nimmt
-- sie wieder weg (HookScript, nur danach).
--
-- Inhalt: links der Charakter - jeder Platz mit dem Angelegten, ein
-- gruenes Zaehlerchen = Upgrades im Auktionshaus innerhalb des Limits.
-- Klick auf einen Platz: rechts dessen Filter (hoechstens so viel Gold je
-- Platz, nur aktuelle Preise) und die Angebote, die an genau diesem Platz
-- besser sind (modules/simresults.lua, SR.AuctionOffers). Klick auf ein
-- Angebot: Reiter "Kaufen" mit der Suche danach - gekauft wird mit dem
-- Knopf des Spiels.
--
-- Leeres Limit heisst "kein Limit", nie 0 Gold. Ein Preis, den niemand
-- kennt, steht als "Preis unbekannt" da und faellt durch kein Limit.
-- Gespeichert je Charakter in SavedData.sim[Name-Realm].ah.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UISimAuction = {}

local SA = WeintCodex.UISimAuction
local K = WeintCodex.UIKit
local C = WeintCodex.Colors

SA.TAB_TEXT = "Ausrüstung"
SA.SLOT = 38          -- Kantenlaenge eines Platzes
SA.GAP = 4
SA.DOLL_W = 270       -- linke Spalte
SA.ROW_H = 26
SA.MAX_ROWS = 12

-- Wie im Charakterfenster des Spiels; Hemd und Wappenrock tragen keine Werte.
SA.LEFT = { "HeadSlot", "NeckSlot", "ShoulderSlot", "BackSlot", "ChestSlot", "WristSlot" }
SA.RIGHT = { "HandsSlot", "WaistSlot", "LegsSlot", "FeetSlot",
    "Finger0Slot", "Finger1Slot", "Trinket0Slot", "Trinket1Slot" }
SA.BOTTOM = { "MainHandSlot", "SecondaryHandSlot", "RangedSlot" }

local function SR() return WeintCodex.SimResults end
local function SE() return WeintCodex.SimExport end
local function AP() return WeintCodex.UIAuctionPrices end
local function AS() return WeintCodex.UIAuctionSell end
local function GT() return _G.GameTooltip end

local function Money(c)
    local ap = AP()
    return ap and ap.Money and ap.Money(c) or tostring(c)
end

-- Gibt es fuer diesen Charakter etwas zu zeigen?
function SA.On()
    local sr = SR()
    local r = sr and sr.Active and sr.Active()
    return r and sr.File().items and true or false
end

--------------------------------------------------
-- Einstellungen je Charakter
--------------------------------------------------

function SA.Prefs(create)
    local se = SE()
    local m = se and se.Memory and se.Memory(create)
    if not m then return nil end
    if create and type(m.ah) ~= "table" then m.ah = { max = {} } end
    if type(m.ah) == "table" and type(m.ah.max) ~= "table" then m.ah.max = {} end
    return type(m.ah) == "table" and m.ah or nil
end

-- Hoechstpreis eines Platzes in Kupfer oder nil (kein Limit).
function SA.Max(slot)
    local p = SA.Prefs(false)
    local v = p and p.max[slot]
    return type(v) == "number" and v > 0 and v or nil
end

-- gold: Zahl (ganze Gold) oder nil/"" = kein Limit. Nie 0 als Limit.
function SA.SetMax(slot, gold)
    local p = SA.Prefs(true)
    if not p then return end
    gold = tonumber(gold)
    p.max[slot] = (gold and gold > 0) and math.floor(gold) * 10000 or nil
end

function SA.SetMaxAll(gold)
    local CH = WeintCodex.Charakter
    for _, s in ipairs(CH and CH.EquipSlots and CH.EquipSlots() or {}) do SA.SetMax(s.key, gold) end
end

function SA.FreshOnly()
    local p = SA.Prefs(false)
    return p and p.fresh == true or false
end
function SA.SetFreshOnly(on)
    local p = SA.Prefs(true)
    if p then p.fresh = on and true or nil end
end

--------------------------------------------------
-- Daten
--------------------------------------------------

SA.offers = nil   -- { [slot] = { j, ... } }, gilt bis neu gerechnet

function SA.Compute()
    local sr = SR()
    SA.offers = sr and sr.AuctionOffers and sr.AuctionOffers() or {}
    return SA.offers
end

-- Angebote eines Platzes nach dem Filter: shown, over (zu teuer), stale
-- (Preis nicht aktuell, nur wenn "nur aktuelle Preise").
function SA.Filtered(slot)
    local all = (SA.offers or SA.Compute())[slot] or {}
    local max, freshOnly = SA.Max(slot), SA.FreshOnly()
    local shown, over, stale, cheapestOver = {}, 0, 0, nil
    for _, j in ipairs(all) do
        if freshOnly and not j.fresh then
            stale = stale + 1
        elseif max and type(j.price) == "number" and j.price > max then
            over = over + 1
            if not cheapestOver or j.price < cheapestOver then cheapestOver = j.price end
        else
            shown[#shown + 1] = j
        end
    end
    return shown, over, stale, cheapestOver
end

-- "+1,24 % Schaden" (gemessen) oder "Wert +11,3" (Gewichte).
function SA.GainText(j)
    local sr = SR()
    if j.bulk then return sr.Signed(j.bulk.pct, 2) .. " % Schaden" end
    return "Wert " .. sr.Signed(j.gain)
end

--------------------------------------------------
-- Oberflaeche
--------------------------------------------------

local view, tab
SA.selected = nil
local slotButtons, rows = {}, {}

local function AHFrame() return _G.rawget(_G, "AuctionHouseFrame") end
local function GameTab(name) return _G.rawget(_G, name) end

local function Accent()
    local gc = WeintCodex.GameColors
    return gc and gc.frameAccent or C.accent
end

local function PaintTab()
    if not (tab and tab.kachel) then return end
    local on = view and view:IsShown()
    local c = on and Accent() or { 0, 0, 0, 1 }
    tab.kachel.border:SetColor(c[1], c[2], c[3], 1)
    local t = on and C.textBright or C.textMuted
    tab.text:SetTextColor(t[1], t[2], t[3])
end

-- Die Reiter des Spiels sehen unsere Flaeche nicht: solange sie offen ist,
-- keiner von ihnen gewaehlt (nur, wenn die Oberflaeche sie gestaltet hat).
local function PaintGameTabs(off)
    local W = WeintCodex.UIWindows
    local ah = WeintCodex.UIAuction
    local f = AHFrame()
    if not (W and W.TabSkin and W.SkinTab and ah and ah.TAB_NAMES) then return end
    for _, n in ipairs(ah.TAB_NAMES) do
        local t = GameTab(n)
        if t and W.TabSkin[t] then
            if off then W.SkinTab(t, Accent(), false) end
        end
    end
    if not off and f and ah.Update then pcall(ah.Update, f) end
end

local function SlotButton(parent, key)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(SA.SLOT, SA.SLOT)
    b.key = key
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(b)
    local s = C.surface1 or C.bgPanel
    bg:SetColorTexture(s[1], s[2], s[3], 0.9)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
    b.icon:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.border = K.Border(b, 1, 0, 0, 0, 1, "OVERLAY")
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(b)
    local t = C.textBright
    hl:SetColorTexture(t[1], t[2], t[3], 0.10)
    b.count = K.NewText(b, 11, "OVERLAY")
    b.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
    b.count:SetJustifyH("RIGHT")
    b:SetScript("OnClick", function(self)
        SA.selected = self.key
        SA.Refresh()
    end)
    b:SetScript("OnEnter", function(self)
        local gt = GT()
        if not gt then return end
        gt:SetOwner(self, "ANCHOR_RIGHT")
        local id = self.invId
        local ok = id and pcall(gt.SetInventoryItem, gt, "player", id)
        if not ok then gt:SetText(SR().SlotName(self.key)) end
        gt:AddLine("Klick: Angebote für diesen Platz", 0.7, 0.7, 0.7, true)
        gt:Show()
    end)
    b:SetScript("OnLeave", function() local gt = GT() if gt then gt:Hide() end end)
    return b
end

local function Row(parent, i)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(SA.ROW_H)
    r:SetPoint("TOPLEFT", parent.listTop, "BOTTOMLEFT", 0, -(i - 1) * SA.ROW_H)
    r:SetPoint("RIGHT", parent, "RIGHT", -12, 0)
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(r)
    local t = C.textBright
    hl:SetColorTexture(t[1], t[2], t[3], 0.06)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(22, 22)
    r.icon:SetPoint("LEFT", r, "LEFT", 0, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.price = K.NewText(r, 11)
    r.price:SetPoint("RIGHT", r, "RIGHT", -2, 0)
    r.price:SetJustifyH("RIGHT")
    r.price:SetWidth(110)
    r.gain = K.NewText(r, 11)
    r.gain:SetPoint("RIGHT", r.price, "LEFT", -8, 0)
    r.gain:SetJustifyH("RIGHT")
    r.gain:SetWidth(130)
    r.name = K.NewText(r, 12)
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 8, 0)
    r.name:SetPoint("RIGHT", r.gain, "LEFT", -8, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r:SetScript("OnClick", function(self) if self.itemID then SA.Buy(self.itemID) end end)
    r:SetScript("OnEnter", function(self)
        local gt = GT()
        if not (gt and self.itemID) then return end
        gt:SetOwner(self, "ANCHOR_RIGHT")
        gt:SetItemByID(self.itemID)
        if self.hint then gt:AddLine(self.hint, 0.7, 0.7, 0.7, true) end
        gt:Show()
    end)
    r:SetScript("OnLeave", function() local gt = GT() if gt then gt:Hide() end end)
    return r
end

-- Zum Kaufen: Reiter "Kaufen" des Spiels, dort suchen.
function SA.Buy(id)
    SA.Close()
    local buy = GameTab("AuctionHouseFrameBuyTab")
    if buy and buy.Click then pcall(buy.Click, buy) end
    local as = AS()
    if as and as.Search then as.Search(id) end
end

local function PlaceDoll(v)
    local CH = WeintCodex.Charakter
    local have = {}
    for _, s in ipairs(CH and CH.EquipSlots and CH.EquipSlots() or {}) do have[s.key] = s.id end
    local step = SA.SLOT + SA.GAP
    local function Put(list, x0, y0, dx, dy)
        local n = 0
        for _, key in ipairs(list) do
            if have[key] then
                local b = slotButtons[key] or SlotButton(v.doll, key)
                slotButtons[key] = b
                b.invId = have[key]
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", v.doll, "TOPLEFT", x0 + n * dx, y0 - n * dy)
                b:Show()
                n = n + 1
            end
        end
        return n
    end
    Put(SA.LEFT, 8, -8, 0, step)
    Put(SA.RIGHT, SA.DOLL_W - 8 - SA.SLOT, -8, 0, step)
    local nb = 0
    for _, key in ipairs(SA.BOTTOM) do if have[key] then nb = nb + 1 end end
    local x0 = math.floor((SA.DOLL_W - (nb * step - SA.GAP)) / 2)
    Put(SA.BOTTOM, x0, -8 - #SA.RIGHT * step - 6, step, 0)
end

local function Build()
    if view then return true end
    local f = AHFrame()
    if not f then return false end
    view = CreateFrame("Frame", "WeintCodexSimAuction", f)
    view:SetPoint("TOPLEFT", f, "TOPLEFT", 3, -24)
    view:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
    if view.SetFrameLevel and f.GetFrameLevel then
        local lvl = K.Plain(f:GetFrameLevel())
        if type(lvl) == "number" then view:SetFrameLevel(lvl + 60) end
    end
    if view.EnableMouse then view:EnableMouse(true) end
    local bg = view:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(view)
    local p = C.bgPanel
    bg:SetColorTexture(p[1], p[2], p[3], 1)
    view:Hide()

    -- links: der Charakter
    view.doll = CreateFrame("Frame", nil, view)
    view.doll:SetPoint("TOPLEFT", view, "TOPLEFT", 8, -34)
    view.doll:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", 8, 8)
    view.doll:SetWidth(SA.DOLL_W)
    local okM, model = pcall(CreateFrame, "PlayerModel", nil, view.doll)
    if okM and model then
        model:SetPoint("TOPLEFT", view.doll, "TOPLEFT", SA.SLOT + 16, -8)
        model:SetPoint("BOTTOMRIGHT", view.doll, "TOPRIGHT", -(SA.SLOT + 16), -8 - 8 * (SA.SLOT + SA.GAP))
        view.model = model
    end

    view.title = K.NewText(view, 14)
    view.title:SetPoint("TOPLEFT", view, "TOPLEFT", 12, -10)
    view.title:SetJustifyH("LEFT")
    view.sub = K.NewText(view, 11)
    view.sub:SetPoint("LEFT", view.title, "RIGHT", 12, 0)
    view.sub:SetPoint("RIGHT", view, "RIGHT", -12, 0)
    view.sub:SetJustifyH("LEFT")
    view.sub:SetWordWrap(false)

    -- rechts: Platz, Filter, Liste
    local right = CreateFrame("Frame", nil, view)
    right:SetPoint("TOPLEFT", view.doll, "TOPRIGHT", 16, 0)
    right:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -8, 8)
    view.right = right
    right.icon = right:CreateTexture(nil, "ARTWORK")
    right.icon:SetSize(32, 32)
    right.icon:SetPoint("TOPLEFT", right, "TOPLEFT", 0, -6)
    right.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    right.slot = K.NewText(right, 13)
    right.slot:SetPoint("TOPLEFT", right.icon, "TOPRIGHT", 10, 0)
    right.slot:SetPoint("RIGHT", right, "RIGHT", -12, 0)
    right.slot:SetJustifyH("LEFT")
    right.worn = K.NewText(right, 11)
    right.worn:SetPoint("TOPLEFT", right.slot, "BOTTOMLEFT", 0, -3)
    right.worn:SetPoint("RIGHT", right, "RIGHT", -12, 0)
    right.worn:SetJustifyH("LEFT")
    right.worn:SetWordWrap(false)

    right.maxLabel = K.NewText(right, 11)
    right.maxLabel:SetPoint("TOPLEFT", right.icon, "BOTTOMLEFT", 0, -14)
    right.maxLabel:SetText("Höchstens")
    local box = CreateFrame("EditBox", nil, right, "InputBoxTemplate")
    box:SetSize(70, 20)
    box:SetPoint("LEFT", right.maxLabel, "RIGHT", 12, 0)
    box:SetAutoFocus(false)
    if box.SetNumeric then box:SetNumeric(true) end
    if box.SetMaxLetters then box:SetMaxLetters(6) end
    local function Save(self)
        if SA.selected then SA.SetMax(SA.selected, self:GetText()) end
        self:ClearFocus()
        SA.Refresh()
    end
    box:SetScript("OnEnterPressed", Save)
    box:SetScript("OnEditFocusLost", function(self)
        if SA.selected then SA.SetMax(SA.selected, self:GetText()) end
        SA.Refresh()
    end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    right.box = box
    right.gold = K.NewText(right, 11)
    right.gold:SetPoint("LEFT", box, "RIGHT", 6, 0)
    right.gold:SetText("Gold")
    right.none = K.NewText(right, 10)
    right.none:SetPoint("LEFT", right.gold, "RIGHT", 6, 0)

    local all = CreateFrame("Button", nil, right)
    all:SetSize(120, 20)
    all:SetPoint("LEFT", right.none, "RIGHT", 10, 0)
    all.text = K.NewText(all, 10)
    all.text:SetPoint("LEFT", all, "LEFT", 0, 0)
    all.text:SetText("für alle Plätze")
    local a = Accent()
    all.text:SetTextColor(a[1], a[2], a[3])
    all:SetScript("OnClick", function()
        SA.SetMaxAll(box:GetText())
        box:ClearFocus()
        SA.Refresh()
    end)
    right.all = all

    local cb = CreateFrame("CheckButton", nil, right, "UICheckButtonTemplate")
    cb:SetSize(22, 22)
    cb:SetPoint("TOPLEFT", right.maxLabel, "BOTTOMLEFT", -4, -10)
    cb:SetScript("OnClick", function(self)
        SA.SetFreshOnly(self:GetChecked() and true or false)
        SA.Refresh()
    end)
    right.fresh = cb
    right.freshText = K.NewText(right, 11)
    right.freshText:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    right.freshText:SetText("Nur aktuelle Preise (zuletzt im Angebot gesehen)")

    right.explain = K.NewText(right, 10)
    right.explain:SetPoint("TOPLEFT", cb, "BOTTOMLEFT", 4, -10)
    right.explain:SetPoint("RIGHT", right, "RIGHT", -12, 0)
    right.explain:SetJustifyH("LEFT")
    local m = C.textMuted
    right.explain:SetTextColor(m[1], m[2], m[3])

    right.listTop = CreateFrame("Frame", nil, right)
    right.listTop:SetSize(1, 1)
    right.listTop:SetPoint("TOPLEFT", right.explain, "BOTTOMLEFT", 0, -10)
    right.empty = K.NewText(right, 11)
    right.empty:SetPoint("TOPLEFT", right.listTop, "BOTTOMLEFT", 0, -4)
    right.empty:SetPoint("RIGHT", right, "RIGHT", -12, 0)
    right.empty:SetJustifyH("LEFT")
    right.foot = K.NewText(right, 10)
    right.foot:SetPoint("BOTTOMLEFT", right, "BOTTOMLEFT", 0, 4)
    right.foot:SetPoint("RIGHT", right, "RIGHT", -12, 0)
    right.foot:SetJustifyH("LEFT")
    right.foot:SetTextColor(m[1], m[2], m[3])

    view:SetScript("OnShow", function() PaintTab() PaintGameTabs(true) end)
    view:SetScript("OnHide", function() PaintTab() PaintGameTabs(false) end)
    return true
end

-- Unser Reiter rechts neben "Auktionen".
local function BuildTab()
    if tab then return true end
    local f = AHFrame()
    local anchor = GameTab("AuctionHouseFrameAuctionsTab")
    if not (f and anchor) then return false end
    tab = CreateFrame("Button", "WeintCodexSimAuctionTab", f)
    local h = K.Plain(anchor.GetHeight and anchor:GetHeight())
    tab:SetSize(118, (type(h) == "number" and h > 0) and h or 32)
    -- Vom Spiel gestaltete Reiter ueberlappen sich (unsichtbare Raender);
    -- die flachen Reiter der Oberflaeche nicht.
    local W = WeintCodex.UIWindows
    local skinned = W and W.TabSkin and W.TabSkin[anchor]
    tab:SetPoint("TOPLEFT", anchor, "TOPRIGHT", skinned and 3 or -12, 0)
    tab.kachel = K.Kachel(tab, { shadow = 0 })
    local s1 = C.surface1 or C.bgPanel
    tab.kachel:SetBase({ s1[1], s1[2], s1[3], 0.95 })
    tab.text = K.NewText(tab, 12, "OVERLAY")
    tab.text:SetPoint("CENTER", tab, "CENTER", 0, 0)
    tab.text:SetText(SA.TAB_TEXT)
    local hl = tab:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(tab)
    local gc = WeintCodex.GameColors
    local hf = gc and gc.hoverFill or { 1, 1, 1, 0.1 }
    hl:SetColorTexture(hf[1], hf[2], hf[3], (hf[4] or 0.1) * 0.5)
    tab:SetScript("OnClick", function()
        if view and view:IsShown() then SA.Close() else SA.Open() end
    end)
    tab:SetScript("OnEnter", function(self)
        local gt = GT()
        if not gt then return end
        gt:SetOwner(self, "ANCHOR_TOP")
        gt:SetText(SA.TAB_TEXT)
        gt:AddLine("Deine Ausrüstung und was im Auktionshaus besser wäre – nach deinem Sim aus der Companion.",
            0.8, 0.8, 0.8, true)
        gt:Show()
    end)
    tab:SetScript("OnLeave", function() local gt = GT() if gt then gt:Hide() end end)
    -- Ein Reiter des Spiels nimmt unsere Flaeche weg (nach seinem Klick).
    local ah = WeintCodex.UIAuction
    for _, n in ipairs(ah and ah.TAB_NAMES or { "AuctionHouseFrameBuyTab", "AuctionHouseFrameSellTab",
        "AuctionHouseFrameAuctionsTab" }) do
        local t = GameTab(n)
        if t and t.HookScript then t:HookScript("OnClick", function() SA.Close() end) end
    end
    PaintTab()
    return true
end

function SA.Open()
    if not (SA.On() and Build()) then return false end
    SA.Compute()
    if view.model and view.model.SetUnit then pcall(view.model.SetUnit, view.model, "player") end
    view:Show()
    SA.Refresh()
    return true
end

function SA.Close()
    if view and view:IsShown() then view:Hide() end
end

function SA.IsOpen() return view and view:IsShown() and true or false end

-- Erster Platz mit Angebot, sonst Kopf.
local function DefaultSlot()
    for _, list in ipairs({ SA.LEFT, SA.RIGHT, SA.BOTTOM }) do
        for _, key in ipairs(list) do
            if slotButtons[key] and slotButtons[key]:IsShown() and #(SA.Filtered(key)) > 0 then return key end
        end
    end
    return "HeadSlot"
end

function SA.Refresh()
    if tab then tab:SetShown(SA.On()) end
    if not (view and view:IsShown()) then return end
    if not SA.On() then SA.Close() return end
    local sr = SR()
    local r = sr.Active()
    local ap = AP()
    SA.waiting = nil

    view.title:SetText("Ausrüstung – Sim: " .. (r.title or "?"))
    local st = sr.Staleness and sr.Staleness(r)
    local hasPrices = false
    sr.EachAuctionItem(function() hasPrices = true end)
    local sub = {}
    if st and st.stale then sub[#sub + 1] = WeintCodex.ColorText("warning", "Sim veraltet – Ausrüstung seitdem geändert") end
    if not hasPrices then sub[#sub + 1] = "Noch keine Auktionspreise – erst das Auktionshaus scannen" end
    view.sub:SetText(table.concat(sub, " · "))

    -- Charakter
    PlaceDoll(view)
    local accent = Accent()
    for key, b in pairs(slotButtons) do
        local tex = b.invId and K.Plain(_G.GetInventoryItemTexture and _G.GetInventoryItemTexture("player", b.invId))
        b.icon:SetTexture(tex or nil)
        b.icon:SetAlpha(tex and 1 or 0.25)
        local n = #(SA.Filtered(key))
        b.count:SetText(n > 0 and WeintCodex.ColorText("success", tostring(n)) or "")
        local c = (key == SA.selected) and accent or { 0, 0, 0, 1 }
        if b.border and b.border.SetColor then b.border:SetColor(c[1], c[2], c[3], 1) end
    end
    if not SA.selected or not slotButtons[SA.selected] then
        SA.selected = DefaultSlot()
        local b = slotButtons[SA.selected]
        if b and b.border and b.border.SetColor then b.border:SetColor(accent[1], accent[2], accent[3], 1) end
    end

    -- Platz
    local right = view.right
    local slot = SA.selected
    local b = slotButtons[slot]
    local invId = b and b.invId
    right.slot:SetText(sr.SlotName(slot))
    local tex = invId and K.Plain(_G.GetInventoryItemTexture and _G.GetInventoryItemTexture("player", invId))
    right.icon:SetTexture(tex or 134400)
    local eq = sr.ReadEquipped(slot)
    local wornText
    if eq == nil then
        wornText = "Angelegt: unbekannt"
    elseif eq == false then
        wornText = "Angelegt: nichts"
    else
        local link = K.Plain(_G.GetInventoryItemLink and _G.GetInventoryItemLink("player", invId))
        local as = AS()
        wornText = "Angelegt: " .. ((as and as.Label) and as.Label(link, eq.id) or tostring(eq.id))
        if not sr.Item(eq.id) then wornText = wornText .. " – keine Werte von wowsims, kein Vergleich" end
    end
    right.worn:SetText(wornText)

    local max = SA.Max(slot)
    if not right.box:HasFocus() then right.box:SetText(max and tostring(math.floor(max / 10000)) or "") end
    right.none:SetText(max and "" or "leer = kein Limit")
    right.fresh:SetChecked(SA.FreshOnly())
    local refName = sr.REF_NAMES[r.ref] or r.ref or "?"
    right.explain:SetText("Wert = was der Tausch an diesem Platz bringt, umgerechnet in " .. refName
        .. " (Gewichte deines Sims). „% Schaden“ = im Sim gemessen, mit Effekten und Setboni."
        .. " Klick auf ein Angebot: im Reiter „Kaufen“ suchen.")

    -- Liste
    local shown, over, stale, cheapestOver = SA.Filtered(slot)
    local fit = SA.MAX_ROWS
    local h = K.Plain(right.GetHeight and right:GetHeight())
    local top = 150
    if type(h) == "number" and h > top then
        fit = math.max(3, math.min(SA.MAX_ROWS, math.floor((h - top - 24) / SA.ROW_H)))
    end
    local as = AS()
    for i = 1, SA.MAX_ROWS do
        local j = (i <= fit) and shown[i] or nil
        local row = rows[i]
        if j and not row then row = Row(right, i) rows[i] = row end
        if row then
            if j then
                row.itemID = j.id
                local icon = _G.C_Item and _G.C_Item.GetItemIconByID and K.Plain(_G.C_Item.GetItemIconByID(j.id))
                row.icon:SetTexture(icon or 134400)
                row.name:SetText((as and as.Label) and as.Label(nil, j.id) or ("Gegenstand " .. j.id))
                if as and as.waiting then SA.waiting = true end
                local extra = (not j.bulk and (j.entry.effect or j.entry.set)) and " *" or ""
                row.gain:SetText(WeintCodex.ColorText("success", SA.GainText(j)) .. extra)
                row.price:SetText(type(j.price) == "number" and Money(j.price) or "Preis unbekannt")
                local hint = j.bulk and "Im Sim gemessen, mit Effekten und Setboni."
                    or ("Nach den Gewichten deines Sims, ±" .. sr.Num(j.sd) .. "."
                        .. ((j.entry.effect or j.entry.set) and " * Effekt/Setbonus nicht bewertet." or ""))
                -- 1.1.18.0: dieselben Gruende wie im Tooltip (dafuer/dagegen).
                if sr.ReasonLines and j.cmp then
                    for _, text in ipairs(sr.ReasonLines(j.entry, 0, j.cmp, r.ep)) do
                        hint = hint .. "\n" .. text
                    end
                end
                if not j.fresh then hint = hint .. "\nPreis nicht aktuell – zuletzt nicht im Angebot gesehen." end
                row.hint = hint .. "\nKlick: im Reiter „Kaufen“ suchen."
                row:Show()
            else
                row.itemID = nil
                row:Hide()
            end
        end
    end

    local empty
    if #shown == 0 then
        if over > 0 then
            empty = over .. " " .. (over == 1 and "Angebot ist" or "Angebote sind")
                .. " besser, aber teurer als dein Limit – das günstigste kostet " .. Money(cheapestOver) .. "."
        elseif stale > 0 then
            empty = stale .. " besser, aber nur mit altem Preis – „Nur aktuelle Preise“ ausschalten, um sie zu sehen."
        elseif eq and not sr.Item(eq.id) then
            empty = "Kein Vergleich: für das Angelegte hat die Companion keine Werte."
        else
            empty = "Im Auktionshaus liegt nichts, das an diesem Platz besser ist – soweit deine Preisliste reicht."
        end
    end
    right.empty:SetText(empty or "")
    right.empty:SetShown(empty ~= nil)
    local foot = {}
    if #shown > fit then foot[#foot + 1] = (#shown - fit) .. " weitere – Limit senken zeigt die günstigeren" end
    if #shown > 0 and over > 0 then foot[#foot + 1] = over .. " über deinem Limit" end
    if #shown > 0 and stale > 0 then foot[#foot + 1] = stale .. " mit altem Preis ausgeblendet" end
    right.foot:SetText(table.concat(foot, " · "))
end

--------------------------------------------------
-- Ereignisse
--------------------------------------------------

local ev = CreateFrame("Frame")
SA.events = ev
local function OnEvent(_, event)
    if event == "AUCTION_HOUSE_SHOW" then
        local function Go()
            if SA.On() then BuildTab() end
            if tab then tab:SetShown(SA.On()) end
        end
        Go()
        if not tab and _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0, Go) end
    elseif event == "AUCTION_HOUSE_CLOSED" then
        SA.Close()
        SA.offers = nil
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        if SA.IsOpen() then SA.Compute() SA.Refresh() else SA.offers = nil end
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        if SA.waiting and not SA.soon and SA.IsOpen() and _G.C_Timer and _G.C_Timer.After then
            SA.soon = true
            _G.C_Timer.After(0.2, function() SA.soon = nil SA.Refresh() end)
        end
    end
end
SA.OnEvent = OnEvent
ev:SetScript("OnEvent", K.Measured("Ausrüstung im Auktionshaus", OnEvent))
for _, e in ipairs({ "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "PLAYER_EQUIPMENT_CHANGED", "GET_ITEM_INFO_RECEIVED" }) do
    pcall(ev.RegisterEvent, ev, e)
end

-- /wcui speicher: interne Tabellen dieser Datei.
WeintCodex.Hold("ui/simauction.lua", function() return { slotButtons = slotButtons, rows = rows, offers = SA.offers } end)
