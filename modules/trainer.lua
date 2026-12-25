--------------------------------------------------
-- WeintCodex :: Lehrer - was es beim Klassenlehrer zu lernen gibt
--------------------------------------------------
-- Seit 6.6.0.0, nach dem Vorbild von "What's Training?": welche Zauber
-- der Lehrer jetzt lehrt, was fehlt, was in den naechsten Stufen kommt,
-- was es kostet - und welche Waffenfertigkeiten wo zu lernen sind.
--
-- ZWEI BESTAENDE, NIE VERMISCHT.
--   * WAS es gibt (Stufe, Kosten, Voraussetzung, Waffenmeister) steht in
--     data/trainer.lua und ist `community` - die Seite sagt das.
--   * OB etwas gelernt ist, fragt die Seite den Client (C_SpellBook,
--     IsPlayerSpell). Der Bestand behauptet darueber nichts.
-- Was der Client nicht beantworten kann, wird nicht geraten: die
-- Tierausbildung des Jaegers (ob der Begleiter eine Faehigkeit kennt,
-- zeigt nur der Tierausbilder) steht ohne Zustand da, nicht als
-- "nicht gelernt".
--
-- Nicht uebernommen aus der Vorlage: Hexenmeister-Grimoires (Kauf beim
-- Haendler, gelernt vom Begleiter - der Client sagt es uns nicht),
-- Rufrabatte beim Lehrer, die Ignorierliste (der Beta-Client speichert
-- nichts ueber ein Neuladen hinaus) und die Einbindung ins Zauberbuch.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.Trainer = {}

local TR = WeintCodex.Trainer
local T  = WeintCodex.TrainerData
local C  = WeintCodex.Colors

--------------------------------------------------
-- Client
--------------------------------------------------

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end

local function IsTrue(ok, v)
    return ok and Plain(v) == true
end

-- Ist der Zauber im Zauberbuch des Spielers? Mehrere Wege, weil die
-- Clientfassungen sie verschieden anbieten; keiner davon wird geraten.
function TR.Known(id)
    local sb = _G.C_SpellBook
    local bank = _G.Enum and _G.Enum.SpellBookSpellBank and _G.Enum.SpellBookSpellBank.Player
    if sb and type(bank) ~= "nil" then
        if sb.IsSpellKnown and IsTrue(pcall(sb.IsSpellKnown, id, bank)) then return true end
        if sb.IsSpellInSpellBook and IsTrue(pcall(sb.IsSpellInSpellBook, id, bank, false)) then return true end
    end
    if _G.IsPlayerSpell and IsTrue(pcall(_G.IsPlayerSpell, id)) then return true end
    if _G.IsSpellKnown and IsTrue(pcall(_G.IsSpellKnown, id)) then return true end
    return false
end

-- Gelernt - oder durch einen hoeheren Rang ersetzt, den der Spieler hat.
local function KnownOrReplaced(class, id)
    if TR.Known(id) then return true end
    local chain, pos = T.RankChain(class, id)
    if chain then
        for i = pos + 1, #chain do
            if TR.Known(chain[i]) then return true end
        end
    end
    return false
end

-- Name, Rang und Bild vom Client. Fehlt der Name noch, wird er
-- angefordert; SPELL_DATA_LOAD_RESULT zeichnet die Seite neu.
local pending = {}
TR.pending = pending
function TR.SpellInfo(id)
    local cs = _G.C_Spell
    local name, sub, icon
    if cs and cs.GetSpellName then
        local ok, n = pcall(cs.GetSpellName, id)
        if ok and type(n) == "string" and n ~= "" then name = n end
    end
    if cs and cs.GetSpellSubtext then
        local ok, s = pcall(cs.GetSpellSubtext, id)
        if ok and type(s) == "string" and s ~= "" then sub = s end
    end
    if cs and cs.GetSpellTexture then
        local ok, t = pcall(cs.GetSpellTexture, id)
        if ok and type(t) ~= "nil" then icon = t end
    end
    if not name then
        pending[id] = true
        if cs and cs.RequestLoadSpellData then pcall(cs.RequestLoadSpellData, id) end
    end
    return name, sub, icon
end

local function PlayerState()
    local class = _G.UnitClass and select(2, _G.UnitClass("player"))
    local className = _G.UnitClass and _G.UnitClass("player")
    local K = WeintCodex.UIKit
    local race = K and K.ClassicRace and K.ClassicRace("player")
    local faction = _G.UnitFactionGroup and _G.UnitFactionGroup("player")
    local level = Plain(_G.UnitLevel and _G.UnitLevel("player"))
    local money = Plain(_G.GetMoney and _G.GetMoney())
    return {
        class = type(class) == "string" and class or nil,
        className = type(className) == "string" and className or nil,
        race = type(race) == "number" and race or nil,
        faction = (faction == "Alliance" or faction == "Horde") and faction or nil,
        level = type(level) == "number" and level or nil,
        money = type(money) == "number" and money or nil,
    }
end
TR.PlayerState = PlayerState

--------------------------------------------------
-- Einordnen
--------------------------------------------------
-- Dieselben Faecher wie die Vorlage, auf Deutsch und in der Reihenfolge,
-- in der man sie liest: erst was jetzt geht, dann was bald kommt.

TR.SECTIONS = {
    { key = "now",     label = "Jetzt lernbar",      color = "successBright" },
    { key = "missing", label = "Vorstufe fehlt",     color = "warningBright" },
    { key = "soon",    label = "Nächste Stufen",     color = "infoBright", byLevel = true },
    { key = "later",   label = "Später",             color = "textMuted",  byLevel = true },
    { key = "quest",   label = "Über Quests",        color = "infoBright" },
    { key = "talent",  label = "Braucht ein Talent", color = "textMuted" },
    { key = "pet",     label = "Tierausbildung",     color = "textMuted" },
    { key = "grimoire", label = "Dämonenbücher",     color = "infoBright" },
    { key = "known",   label = "Gelernt",            color = "textDim" },
}

local SOON = 2   -- "naechste Stufen": bis zwei Stufen ueber der eigenen

function TR.Categorize(state)
    state = state or PlayerState()
    local out = { sections = {}, total = {}, missingReq = {} }
    for _, s in ipairs(TR.SECTIONS) do out.sections[s.key] = {} ; out.total[s.key] = 0 end
    if not (state.class and state.level) then return out end
    for _, sp in ipairs(T.Spells(state.class, state.race, state.faction)) do
        local key
        if sp.pet then
            key = "pet"
        elseif KnownOrReplaced(state.class, sp.id) then
            key = "known"
        elseif sp.requiredTalentId and not TR.Known(sp.requiredTalentId) then
            key = "talent"
        elseif sp.level > state.level then
            key = sp.level <= state.level + SOON and "soon" or "later"
        else
            local ok = true
            for _, req in ipairs(sp.requiredIds or {}) do
                if not KnownOrReplaced(state.class, req) then
                    ok = false
                    out.missingReq[sp.id] = req   -- welche Vorstufe genau
                    break
                end
            end
            key = ok and "now" or "missing"
        end
        -- 1.0.7.0: der Preis, den DEIN Lehrer genannt hat (Ruf-Rabatt
        -- drin), geht vor dem Preis aus dem Bestand.
        local seen = TR.SeenPrice and TR.SeenPrice(sp.id)
        if seen then sp.cost, sp.seenPrice = seen, true end
        table.insert(out.sections[key], sp)
        out.total[key] = out.total[key] + sp.cost
    end
    -- 1.0.7.0: Daemonenbuecher (Hexenmeister) des gerufenen Daemons.
    if state.class == "WARLOCK" and TR.GrimoireBooks then
        for _, sp in ipairs(TR.GrimoireBooks(state.level)) do table.insert(out.sections.grimoire, sp) end
    end
    -- 1.0.7.0 (Abgleich mit Naowh): Zauber, die kein Lehrer lehrt, sondern
    -- eine Quest belohnt (data/trainer_quests.lua, `community`). Kosten 0,
    -- gezeigt mit "Quest" statt Preis; gelernt fragt den Client.
    for _, q in ipairs((T.QUEST_SPELLS or {})[state.class] or {}) do
        local okRace = true
        if q[3] then
            okRace = false
            for _, r in ipairs(q[3]) do if r == state.race then okRace = true end end
        end
        if okRace then
            local sp = { id = q[2], level = q[1], cost = 0, quest = true }
            local key = KnownOrReplaced(state.class, sp.id) and "known" or "quest"
            table.insert(out.sections[key], sp)
        end
    end
    table.sort(out.sections.quest, function(a, b)
        if a.level ~= b.level then return a.level < b.level end
        return a.id < b.id
    end)
    return out
end

-- Waffenfertigkeiten: gelernt / jetzt / ab Stufe N, mit den Meistern
-- der eigenen Fraktion.
function TR.WeaponState(state)
    state = state or PlayerState()
    local out = {}
    if not state.class then return out end
    for _, w in ipairs(T.Weapons(state.class)) do
        local key
        if TR.Known(w.id) then
            key = "known"
        elseif state.level and w.level > state.level then
            key = "later"
        else
            key = "now"
        end
        out[#out + 1] = { id = w.id, level = w.level, cost = w.cost, key = key,
                          masters = state.faction and T.MastersFor(w.id, state.faction) or {} }
    end
    -- Lernbare zuerst, Gelerntes zuletzt; innerhalb in der Reihenfolge der Vorlage.
    local rank = { now = 1, later = 2, known = 3 }
    table.sort(out, function(a, b)
        if rank[a.key] ~= rank[b.key] then return rank[a.key] < rank[b.key] end
        return (T.WEAPONS[a.id].order or 99) < (T.WEAPONS[b.id].order or 99)
    end)
    return out
end

-- "1 G 20 S 5 K" - kurz, weil es in einer Zeile rechts steht.
function TR.Money(copper)
    if type(copper) ~= "number" then return "—" end
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = g .. " G" end
    if s > 0 then parts[#parts + 1] = s .. " S" end
    if c > 0 or #parts == 0 then parts[#parts + 1] = c .. " K" end
    return table.concat(parts, " ")
end

--------------------------------------------------
-- Die Rechnung (6.6.2.1, Beta-Test: "Kosten sind aufgelistet, aber eine
-- Rechnung, ob man ueberhaupt so viel Gold besitzt")
--------------------------------------------------
-- Jetzt lernbar, dein Gold, was danach bleibt oder fehlt - und wie weit
-- das Gold reicht, wenn man die Liste von oben nach unten kauft (sie
-- steht nach Stufe; der Lehrer bietet sie in derselben Reihenfolge an).
-- Dazu, was die naechsten Stufen zusammen kosten. Meldet der Client kein
-- Gold, gibt es kein Urteil: `money = nil` ist "weiss nicht", nicht 0.

function TR.Budget(state, cat, weapons)
    state = state or PlayerState()
    cat = cat or TR.Categorize(state)
    local b = { money = state.money, now = cat.total.now or 0, soon = cat.total.soon or 0,
                count = #cat.sections.now, weapons = 0, weaponCount = 0 }
    for _, wp in ipairs(weapons or {}) do
        if wp.key == "now" then
            b.weapons = b.weapons + (wp.cost or 0)
            b.weaponCount = b.weaponCount + 1
        end
    end
    b.upcoming = b.now + b.soon
    if type(b.money) == "number" then
        b.rest = b.money - b.now                 -- < 0: so viel fehlt
        b.restUpcoming = b.money - b.upcoming
        -- Wie viele der jetzt lernbaren reicht das Gold, der Reihe nach?
        local sum, n = 0, 0
        for _, sp in ipairs(cat.sections.now) do
            sum = sum + sp.cost
            if sum > b.money then break end
            n = n + 1
        end
        b.affordable = n
    end
    return b
end

-- "fehlen 40 S" / "bleiben 1 G 2 S" - fuer Zeilen und Detailbereich.
function TR.Verdict(rest)
    if type(rest) ~= "number" then return "—", "textFaint" end
    if rest < 0 then return "fehlen " .. TR.Money(-rest), "dangerBright" end
    return "bleiben " .. TR.Money(rest), "successBright"
end

--------------------------------------------------
-- Seite
--------------------------------------------------
-- Zwei Karten: links die Zauber, nach Faechern, rechts die Waffen-
-- fertigkeiten mit ihren Meistern. Beide rollen; alles andere steht
-- still. Der Detailbereich fasst zusammen und nennt die Herkunft.

local page
local rows = {}
local showKnown = false
local ROW_H, HEAD_H, LEVEL_H = 26, 30, 20

local function ClearRows()
    for _, r in ipairs(rows) do r:Hide() end
    wipe(rows)
end

local function Keep(r) rows[#rows + 1] = r return r end

-- Die Rechnung oben in der Zauberkarte: drei Zellen (jetzt lernbar, dein
-- Gold, bleibt/fehlt), darunter eine Zeile fuer die naechsten Stufen.
local BILL_H = 58
TR.BILL_H = BILL_H

function TR.BuildBill(parent)
    local bill = CreateFrame("Frame", nil, parent)
    bill:SetHeight(BILL_H)
    local bg = bill:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bill)
    bg:SetColorTexture(C.surface2[1], C.surface2[2], C.surface2[3], 0.7)
    bill.cells = {}
    for i = 1, 3 do
        local cell = CreateFrame("Frame", nil, bill)
        cell:SetHeight(36)
        cell.cap = WeintCodex.Eyebrow(cell, "", { size = 9 })
        cell.cap:SetPoint("TOPLEFT", cell, "TOPLEFT", 0, 0)
        cell.val = WeintCodex.Label(cell, "", { size = 13, color = "textBright", font = WeintCodex.Fonts.monoBold })
        cell.val:SetPoint("TOPLEFT", cell.cap, "BOTTOMLEFT", 0, -4)
        cell.val:SetWordWrap(false)
        bill.cells[i] = cell
    end
    bill.note = WeintCodex.Label(bill, "", { size = 11, color = "textDim" })
    bill.note:SetPoint("BOTTOMLEFT", bill, "BOTTOMLEFT", 12, 6)
    bill.note:SetPoint("BOTTOMRIGHT", bill, "BOTTOMRIGHT", -12, 6)
    bill.note:SetWordWrap(false)
    -- Drei gleich breite Zellen; die Breite steht erst nach dem Layout fest.
    local function place()
        local w = Plain(bill:GetWidth())
        if type(w) ~= "number" or w <= 0 then return end
        -- 1.1.29.0: die erste Zelle traegt Zahl und Betrag und ist breiter -
        -- "21 · 6 G 63 S 10 K" lief sonst in "Dein Gold" hinein.
        local x = 12
        for i, cell in ipairs(bill.cells) do
            local cw = (w - 24) * (i == 1 and 0.42 or 0.29)
            cell:ClearAllPoints()
            cell:SetPoint("TOPLEFT", bill, "TOPLEFT", x, -8)
            cell:SetWidth(cw - 8)
            x = x + cw
        end
    end
    bill:SetScript("OnSizeChanged", place)
    bill.Place = place
    return bill
end

-- Zahlen in die Rechnung. Liefert die Texte zurueck (fuer den Prueflauf).
function TR.FillBill(bill, b, state)
    local verdict, vColor = TR.Verdict(b.rest)
    local cells = {
        { "Jetzt lernbar", b.count .. " · " .. TR.Money(b.now), "textBright" },
        { "Dein Gold", TR.Money(b.money), "textBright" },
        { (type(b.rest) == "number" and b.rest < 0) and "Es fehlen" or "Danach",
          type(b.rest) == "number" and TR.Money(math.abs(b.rest)) or "—",
          vColor },
    }
    for i, c in ipairs(cells) do
        local cell = bill.cells[i]
        cell.cap:SetText(WeintCodex.Spaced and WeintCodex.Spaced(WeintCodex.Upper(c[1])) or c[1])
        cell.val:SetText(c[2])
        local col = C[c[3]] or C.textBright
        cell.val:SetTextColor(col[1], col[2], col[3])
    end
    local note
    if type(b.money) ~= "number" then
        note = "Dein Gold meldet der Client gerade nicht – keine Rechnung."
    elseif b.count == 0 and b.soon == 0 then
        note = "Gerade gibt es nichts zu bezahlen."
    else
        local parts = {}
        if b.count > 0 and b.affordable < b.count then
            parts[#parts + 1] = string.format("Reicht für %d von %d", b.affordable, b.count)
        end
        if b.soon > 0 and state and state.level then
            local v = TR.Verdict(b.restUpcoming)
            parts[#parts + 1] = string.format("Bis Stufe %d zusammen %s – %s", state.level + SOON,
                TR.Money(b.upcoming), v)
        end
        if b.weaponCount > 0 then
            parts[#parts + 1] = "Waffen extra " .. TR.Money(b.weapons)
        end
        note = #parts > 0 and table.concat(parts, "  ·  ") or "Das Gold reicht für alles, was jetzt ansteht."
    end
    bill.note:SetText(note)
    if bill.Place then bill.Place() end
    return cells, note
end

local function BuildPage()
    if page then return page end
    local cp = WeintCodex.ContentPanel
    local f = CreateFrame("Frame", nil, cp)
    f:SetAllPoints(cp)
    local PAD_X, PAD_Y, GAP = WeintCodex.Metrics.PAD_X, WeintCodex.Metrics.PAD_Y, WeintCodex.Metrics.GAP

    f.Head = WeintCodex.PageHead(f, {
        eyebrow = "Fortschritt",
        title   = "Lehrer",
        sub     = "Was dir dein Klassenlehrer beibringt, was es kostet – und wo du Waffen lernst.",
        height  = 84,
    })

    local spellCard = WeintCodex.CreateSurface(f, { tone = "plain", radius = 14, backdrop = "bgDark" })
    spellCard:SetPoint("TOPLEFT",    f, "TOPLEFT",    PAD_X, -(PAD_Y + 84))
    spellCard:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", PAD_X, PAD_Y)
    spellCard:SetWidth(460)
    f.SpellCard = spellCard
    local st = WeintCodex.Label(spellCard, "Zauber", { size = 14, color = "textBright", font = WeintCodex.Fonts.sansSemi })
    st:SetPoint("TOPLEFT", spellCard, "TOPLEFT", 20, -16)
    f.SpellTitle = st
    f.KnownButton = WeintCodex.CreateButton(spellCard, { kind = "ghost", text = "Gelernte zeigen", height = 24,
        size = 11, padding = 20, radius = 0, onClick = function()
            showKnown = not showKnown
            TR.DrawSpells()
        end })
    f.KnownButton:SetPoint("TOPRIGHT", spellCard, "TOPRIGHT", -16, -12)
    f.Bill = TR.BuildBill(spellCard)
    f.Bill:SetPoint("TOPLEFT", spellCard, "TOPLEFT", 20, -46)
    f.Bill:SetPoint("TOPRIGHT", spellCard, "TOPRIGHT", -20, -46)
    f.SpellScroll, f.SpellBody = WeintCodex.CreateScrollArea(spellCard, 20, -(46 + BILL_H + 10), 420, 300, true)

    local weaponCard = WeintCodex.CreateSurface(f, { tone = "plain", radius = 14, backdrop = "bgDark" })
    weaponCard:SetPoint("TOPLEFT",     spellCard, "TOPRIGHT", GAP, 0)
    weaponCard:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -PAD_X, PAD_Y)
    f.WeaponCard = weaponCard
    local wt = WeintCodex.Label(weaponCard, "Waffenfertigkeiten", { size = 14, color = "textBright", font = WeintCodex.Fonts.sansSemi })
    wt:SetPoint("TOPLEFT", weaponCard, "TOPLEFT", 20, -16)
    f.WeaponTitle = wt
    f.WeaponScroll, f.WeaponBody = WeintCodex.CreateScrollArea(weaponCard, 20, -46, 300, 260, true)

    -- Aendert sich die Breite (Fenster gezogen, Detailbereich auf/zu),
    -- neu zeichnen - die Zeilen haengen an gemessenen Breiten.
    f:SetScript("OnSizeChanged", function(self, width)
        width = Plain(width)
        if self:IsShown() and type(width) == "number" and type(self.drawnWidth) == "number"
           and math.abs(width - self.drawnWidth) > 2 then
            TR.Redraw()
        end
    end)

    page = f
    return f
end

local function SpellRow(body, y, w, sp, opts)
    local row = Keep(CreateFrame("Button", nil, body))
    row:SetHeight(ROW_H)
    row:SetPoint("TOPLEFT", body, "TOPLEFT", 0, y)
    row:SetWidth(w)
    local hl = row:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(row)
    hl:SetColorTexture(C.textBright[1], C.textBright[2], C.textBright[3], 0.05)
    local name, sub, icon = TR.SpellInfo(sp.id)
    local ic = row:CreateTexture(nil, "ARTWORK")
    ic:SetSize(20, 20)
    ic:SetPoint("LEFT", row, "LEFT", 2, 0)
    ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    if icon then ic:SetTexture(icon) else ic:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1) end
    if opts.dim then ic:SetDesaturated(true) end

    local cost = WeintCodex.Label(row, sp.quest and ("Quest · Stufe " .. sp.level) or TR.Money(sp.cost), { size = 11, justify = "RIGHT",
        color = opts.costColor or "textMuted", font = WeintCodex.Fonts.mono })
    cost:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    local label = name or ("Zauber " .. sp.id)
    local nm = WeintCodex.Label(row, label, { size = 12, color = opts.dim and "textDim" or "textNormal",
        font = WeintCodex.Fonts.sansMedium })
    local hasSub = sub or opts.need
    nm:SetPoint("LEFT", ic, "RIGHT", 8, hasSub and 6 or 0)
    nm:SetPoint("RIGHT", cost, "LEFT", -10, hasSub and 6 or 0)
    nm:SetWordWrap(false)
    if opts.need then sub = (sub and (sub .. " · ") or "") .. opts.need end
    if sub then
        local rk = WeintCodex.Label(row, sub, { size = 10, color = "textFaint" })
        rk:SetPoint("TOPLEFT", nm, "BOTTOMLEFT", 0, -1)
        rk:SetPoint("RIGHT", cost, "LEFT", -10, 0)
        rk:SetWordWrap(false)
    end
    row.spellID = sp.id
    row:SetScript("OnEnter", function(self)
        local gt = _G.GameTooltip
        if not gt then return end
        gt:SetOwner(self, "ANCHOR_RIGHT")
        if gt.SetSpellByID then gt:SetSpellByID(self.spellID) else gt:SetText(label) end
        if opts.note then gt:AddLine(opts.note, C.textMuted[1], C.textMuted[2], C.textMuted[3], true) end
        gt:Show()
    end)
    row:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    -- 6.104.0.0: gewaehlt (Klick) - Flaeche wie beim Ueberfahren, kraeftiger.
    if TR.selSpell == sp.id and not opts.noSelect then
        local sel = row:CreateTexture(nil, "BACKGROUND")
        sel:SetAllPoints(row)
        sel:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.14)
    end
    row:SetScript("OnClick", function(self)
        local cs = _G.C_Spell
        if _G.IsModifiedClick and _G.IsModifiedClick("CHATLINK") and _G.ChatEdit_InsertLink then
            local link = cs and cs.GetSpellLink and cs.GetSpellLink(self.spellID)
            if type(link) == "string" then WeintCodex.UIKit.ChatTouch("Link aus Codex", _G.ChatEdit_InsertLink, link) end
            return
        end
        -- 6.104.0.0 (Wunsch: "auf den Zauber klicken, rechts wie bei den
        -- Berufen eine kleine Karte des naechsten Klassenlehrers, Pin
        -- setzen"): waehlen, noch einmal klicken waehlt ab.
        if opts.noSelect then return end
        TR.selSpell = (TR.selSpell ~= self.spellID) and self.spellID or nil
        TR.selCost, TR.selLevel = sp.cost, sp.level
        TR.Redraw()
    end)
    TR.drawnRows = (TR.drawnRows or 0) + 1
    return y - ROW_H
end

-- Welche Vorstufe fehlt, als Zeile unter dem Zauber ("erst Wucherwurzeln
-- (Rang 2)") - die Vorstufe ist nicht immer der Rang davor: Griff der
-- Natur Rang 2 braucht auch Wucherwurzeln Rang 2 (Feedback 1.0.5.19).
function TR.NeedText(req)
    if not req then return nil end
    local name, sub = TR.SpellInfo(req)
    if not name then return nil end
    return "erst " .. name .. (sub and (" (" .. sub .. ")") or "")
end

-- 1.0.16.9 (Naowh 1.8.0, TrainingQuests): welche Quest diesen Zauber lehrt,
-- fuer das eigene Volk. Ohne bekanntes Volk nur, wenn alle dieselbe haben.
function TR.QuestText(spell)
    local T = WeintCodex.TrainerData
    local rows = T and T.QUEST_OF and T.QUEST_OF[spell]
    if not rows then return nil end
    local race
    if _G.UnitRace then
        local ok, _, _, id = pcall(_G.UnitRace, "player")
        if ok and type(id) == "number" then race = id end
    end
    local pick
    for _, r in ipairs(rows) do
        for _, id in ipairs(r[1]) do if id == race then pick = r end end
    end
    if not pick and #rows == 1 then pick = rows[1] end
    if not pick then return nil end
    local q = pick[2][1]
    local name
    local get = _G.C_QuestLog and _G.C_QuestLog.GetTitleForQuestID
    if get then
        local ok, t = pcall(get, q)
        if ok and type(t) == "string" and t ~= "" then name = t end
    end
    name = name or (T.QUEST_NAMES and T.QUEST_NAMES[q])
    if not name then return nil end
    local more = #pick[2] - 1
    return "Quest „" .. name .. "“" .. (more > 0 and (" (oder eine von " .. more .. " weiteren)") or "")
end

local SECTION_NOTE = {
    missing = "Erst die Vorstufe lernen – das kann auch ein anderer Zauber sein. Der Lehrer zeigt diesen Rang sonst nicht an.",
    talent  = "Der Lehrer lehrt das erst, wenn du das Talent dazu hast.",
    pet     = "Lehrt der Tierausbilder deinem Begleiter. Ob er es schon kann, weiß nur der Tierausbilder.",
    grimoire = "Bücher für deinen gerufenen Dämon, die er noch nicht kann (bis zwei Stufen über deiner) – zu kaufen beim Dämonenlehrer. Ruf einen anderen Dämon, um seine zu sehen.",
    quest   = "Lehrt kein Lehrer – du bekommst sie als Belohnung einer Quest, meist einer Klassenquest (Reiter „Klassenquests“).",
}

local function SectionHead(body, y, w, sec, count, cost)
    local head = Keep(CreateFrame("Frame", nil, body))
    head:SetHeight(HEAD_H)
    head:SetPoint("TOPLEFT", body, "TOPLEFT", 0, y)
    head:SetWidth(w)
    local eb = WeintCodex.Eyebrow(head, sec.label, { color = sec.color, size = 10 })
    eb:SetPoint("BOTTOMLEFT", head, "BOTTOMLEFT", 0, 8)
    local info = count .. (count == 1 and " Zauber" or " Zauber")
    if sec.key ~= "pet" and sec.key ~= "known" and sec.key ~= "quest" and sec.key ~= "grimoire" then info = info .. " · " .. TR.Money(cost) end
    local right = WeintCodex.Label(head, info, { size = 11, color = "textDim", justify = "RIGHT" })
    right:SetPoint("BOTTOMRIGHT", head, "BOTTOMRIGHT", -4, 7)
    local line = head:CreateTexture(nil, "ARTWORK")
    line:SetHeight(1)
    line:SetPoint("BOTTOMLEFT", head, "BOTTOMLEFT", 0, 2)
    line:SetPoint("BOTTOMRIGHT", head, "BOTTOMRIGHT", 0, 2)
    line:SetColorTexture(C.border[1], C.border[2], C.border[3], 1)
    return y - HEAD_H - 4
end

local function LevelHead(body, y, level)
    local fs = Keep(WeintCodex.Label(body, "Stufe " .. level, { size = 11, color = "textMuted",
        font = WeintCodex.Fonts.sansSemi }))
    fs:SetPoint("TOPLEFT", body, "TOPLEFT", 2, y - 4)
    return y - LEVEL_H
end

local function DrawSpells(body, w, cat, state)
    local y = 0
    local shown = 0
    for _, sec in ipairs(TR.SECTIONS) do
        local list = cat.sections[sec.key]
        if #list > 0 and (sec.key ~= "known" or showKnown) then
            shown = shown + 1
            y = SectionHead(body, y, w, sec, #list, cat.total[sec.key])
            if SECTION_NOTE[sec.key] then
                local fs, h = WeintCodex.Paragraph(body, SECTION_NOTE[sec.key], { width = w, size = 11, color = "textDim" })
                fs:SetPoint("TOPLEFT", body, "TOPLEFT", 0, y)
                Keep(fs)
                y = y - h - 4
            end
            local lastLevel
            local running = 0
            for _, sp in ipairs(list) do
                if sec.byLevel and sp.level ~= lastLevel then
                    y = LevelHead(body, y, sp.level)
                    lastLevel = sp.level
                end
                -- Rot, sobald das Gold der Reihe nach nicht mehr reicht -
                -- nicht erst, wenn ein einzelner Zauber zu teuer ist.
                local costColor, note
                if sec.key == "now" and state.money then
                    running = running + sp.cost
                    if running > state.money then
                        costColor = "dangerBright"
                        note = "Mit deinem Gold reicht es nicht mehr bis hierher (der Reihe nach gekauft)."
                    end
                end
                local need
                if sec.key == "missing" then need = TR.NeedText(cat.missingReq[sp.id]) end
                if sec.key == "quest" then need = TR.QuestText(sp.id) end
                y = SpellRow(body, y, w, sp, { dim = sec.key == "known", costColor = costColor, note = note, need = need })
            end
            y = y - 10
        end
    end
    if shown == 0 then
        local text = state.class and "Für deine Klasse ist nichts hinterlegt." or "Deine Klasse meldet der Client gerade nicht."
        if (cat.sections.known and #cat.sections.known > 0) then
            text = "Du hast alles gelernt, was der Lehrer bis Stufe 60 lehrt."
        end
        local fs = Keep(WeintCodex.Label(body, text, { size = 12, color = "textMuted" }))
        fs:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -4)
        y = -30
    end
    body:SetHeight(math.max(1, -y))
end

local WEAPON_TAG = {
    now   = { "Lernbar", "successBright" },
    later = { nil, "textMuted" },
    known = { "Gelernt", "textDim" },
}

local function MasterRow(body, y, w, m, skillName)
    local row = Keep(CreateFrame("Frame", nil, body))
    row:SetHeight(22)
    row:SetPoint("TOPLEFT", body, "TOPLEFT", 28, y)
    row:SetWidth(w - 28)
    local zone = WeintCodex.QuestMap and WeintCodex.QuestMap.MapName(m.map)
    local fs = WeintCodex.Label(row, m.name .. (zone and ("  ·  " .. zone) or ""), { size = 11, color = "textMuted" })
    fs:SetPoint("LEFT", row, "LEFT", 0, 0)
    local QM = WeintCodex.QuestMap
    if QM then
        local b = WeintCodex.CreateButton(row, { kind = "secondary", text = "Karte", height = 20, size = 10,
            padding = 18, radius = 0, onClick = function()
                QM.Show({ map = m.map, x = m.x / 100, y = m.y / 100, who = m.name }, nil, "Lehrt: " .. skillName)
            end })
        WeintCodex.DrawSlimBorder(b, "accentDim", 1, 1)
        b:SetPoint("RIGHT", row, "RIGHT", -4, 0)
        TR.mapButtons = (TR.mapButtons or 0) + 1
    end
    return y - 24
end

local function DrawWeapons(body, w, list)
    local y = 0
    for _, wp in ipairs(list) do
        if wp.key ~= "known" or showKnown then
            local sp = { id = wp.id, cost = wp.cost, level = wp.level }
            local tag = WEAPON_TAG[wp.key]
            local label = tag[1] or ("ab Stufe " .. wp.level)
            local costColor = wp.key ~= "now" and "textFaint" or nil
            y = SpellRow(body, y, w, sp, { dim = wp.key == "known", costColor = costColor, noSelect = true })
            local fs = Keep(WeintCodex.Label(body, label, { size = 10, color = tag[2], justify = "RIGHT" }))
            fs:SetPoint("TOPRIGHT", body, "TOPRIGHT", -80, y + ROW_H - 7)
            if wp.key ~= "known" then
                local skillName = TR.SpellInfo(wp.id) or ("Waffe " .. wp.id)
                if #wp.masters == 0 then
                    local n = Keep(WeintCodex.Label(body, "Kein Waffenmeister deiner Fraktion bekannt.", { size = 11, color = "textFaint" }))
                    n:SetPoint("TOPLEFT", body, "TOPLEFT", 28, y)
                    y = y - 20
                end
                for _, m in ipairs(wp.masters) do y = MasterRow(body, y, w, m, skillName) end
            end
            y = y - 8
        end
    end
    if y == 0 then
        local fs = Keep(WeintCodex.Label(body, "Alle Waffenfertigkeiten deiner Klasse sind gelernt.", { size = 12, color = "textMuted" }))
        fs:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -4)
        y = -30
    end
    body:SetHeight(math.max(1, -y))
end

-- Der naechste Lehrer deiner Klasse und Fraktion (Klassenquest-Daten,
-- CQ.Trainers: gleicher Kontinent nach Entfernung, sonst die eigene Karte).
function TR.NearestTrainer(state)
    local CQ = WeintCodex.ClassQuests
    if not (CQ and CQ.Trainers and state and state.class) then return nil end
    for _, n in ipairs(CQ.Trainers(state.class, state.faction)) do
        if n.map and n.x and n.y then return n end
    end
    return nil
end

function TR.GuideToTrainer(n, spellName)
    local QA = WeintCodex.UIQuestArrow
    if not (n and n.map and QA and QA.SetCustom) then return false end
    QA.SetCustom({ map = n.map, x = n.x / 100, y = n.y / 100,
        title = (spellName and (spellName .. " bei ") or "Lehrer: ") .. n.name })
    return true
end

-- Ein gewaehlter Zauber: wo lernen (Karte, Pin, Pfeil), was er kostet.
function TR.SpellBlocks(id, state)
    local name, sub = TR.SpellInfo(id)
    name = name or ("Zauber " .. id)
    local blocks = { { type = "header", text = name .. (sub and ("  ·  " .. sub) or "") } }
    local rows = {}
    if TR.selLevel then rows[#rows + 1] = { label = "Ab Stufe", value = tostring(TR.selLevel) } end
    if TR.selCost then rows[#rows + 1] = { label = "Kosten", value = TR.Money(TR.selCost) } end
    local n = TR.NearestTrainer(state)
    local BP, QM = WeintCodex.BooksPage, WeintCodex.QuestMap
    if not n then
        blocks[#blocks + 1] = { type = "rows", rows = rows }
        blocks[#blocks + 1] = { type = "text", text = "Kein Lehrer deiner Klasse mit bekannter Lage." }
        return blocks
    end
    rows[#rows + 1] = { label = "Nächster Lehrer", value = n.name }
    local zone = QM and QM.MapName and QM.MapName(n.map)
    if zone then rows[#rows + 1] = { label = "Gebiet", value = zone } end
    if n.dist then rows[#rows + 1] = { label = "Entfernung", value = string.format("%d m", math.floor(n.dist + 0.5)) } end
    if BP and BP.MapWidget and BP.PaintMap then
        blocks[#blocks + 1] = { type = "custom", create = function(parent, width)
            local w = BP.MapWidget(parent, width)
            BP.PaintMap(w, n.map, n.x / 100, n.y / 100)
            return w
        end }
    end
    blocks[#blocks + 1] = { type = "rows", rows = rows }
    if BP and BP.Pill and WeintCodex.UIQuestArrow then
        blocks[#blocks + 1] = { type = "custom", create = function(parent, width)
            if not TR.guideBtn then TR.guideBtn = BP.Pill(parent, "Questpfeil hierhin", { height = 32, size = 12, primary = true }) end
            local g = TR.guideBtn
            g:SetParent(parent)
            g:SetWidth(width)
            g:SetScript("OnClick", function() TR.GuideToTrainer(n, name) end)
            g:Paint(false)
            return g
        end }
    end
    blocks[#blocks + 1] = { type = "text", text = "Lage des Lehrers: von Spielern gesammelt." }
    blocks[#blocks + 1] = { type = "divider" }
    return blocks
end

local function InspectorBlocks(state, cat, weapons)
    local b = TR.Budget(state, cat, weapons)
    local verdict, vColor = TR.Verdict(b.rest)
    local vUp, vUpColor = TR.Verdict(b.restUpcoming)
    local withWeapons = type(b.money) == "number" and (b.money - b.now - b.weapons) or nil
    local vW, vWColor = TR.Verdict(withWeapons)
    local rows = {
        { label = "Klasse", value = state.className or "—" },
        { label = "Stufe", value = state.level and tostring(state.level) or "—" },
    }
    local bill = {
        { label = "Dein Gold", value = TR.Money(b.money) },
        { label = "Jetzt lernbar", value = b.count .. " · " .. TR.Money(b.now) },
        { label = "Danach", value = verdict, valueColor = vColor },
    }
    if b.weaponCount > 0 then
        bill[#bill + 1] = { label = "Waffen dazu", value = b.weaponCount .. " · " .. TR.Money(b.weapons) }
        bill[#bill + 1] = { label = "Mit Waffen", value = vW, valueColor = vWColor }
    end
    if b.soon > 0 and state.level then
        bill[#bill + 1] = { label = "Bis Stufe " .. (state.level + SOON), value = TR.Money(b.upcoming) }
        bill[#bill + 1] = { label = "Danach", value = vUp, valueColor = vUpColor }
    end
    local out = TR.selSpell and TR.SpellBlocks(TR.selSpell, state) or {}
    for _, blk in ipairs({
        { type = "header", text = "Beim Lehrer" },
        { type = "rows", rows = rows },
        { type = "divider" },
        { type = "header", text = "Rechnung" },
        { type = "rows", rows = bill },
        { type = "divider" },
        { type = "header", text = "Woher das stammt" },
        { type = "card", lines = {
            "Stufen, Kosten und Voraussetzungen:",
            "von Spielern gesammelt.",
            "Ob du etwas schon kannst, sagt dein Client.",
            "Rufrabatte beim Lehrer sind nicht eingerechnet.",
        }},
    }) do out[#out + 1] = blk end
    return out
end

-- Zwei Reiter (6.15.0.0): "Zauber und Waffen" (diese Seite) und
-- "Klassenquests" (modules/classquests.lua). TR.view merkt sich den Reiter.
TR.view = "spells"

-- Dritter Reiter "Wildtierkunde" (modules/beasts.lua), nur fuer Jaeger.
function TR.Show(view)
    local BL = WeintCodex.Beasts
    local hunter = BL and BL.IsHunter and BL.IsHunter() or false
    local mage = TR.IsMage()
    if view == "quests" or view == "spells" or (view == "beasts" and hunter) or (view == "portals" and mage) then TR.view = view end
    if TR.view == "beasts" and not hunter then TR.view = "spells" end
    if TR.view == "portals" and not mage then TR.view = "spells" end
    local nav = WeintCodex.Navigation
    local items = {
        { label = "Zauber und Waffen", onClick = function() TR.view = "spells" TR.DrawView() end },
        { label = "Klassenquests", onClick = function() TR.view = "quests" TR.DrawView() end },
    }
    if hunter then
        items[3] = { label = "Wildtierkunde", onClick = function() TR.view = "beasts" TR.DrawView() end }
    end
    if mage then
        items[#items + 1] = { label = "Teleport & Portale", onClick = function() TR.view = "portals" TR.DrawView() end }
    end
    nav.BuildSidebar("Lehrer", items)
    nav.ActivateIndex((TR.view == "beasts" or TR.view == "portals") and 3 or TR.view == "quests" and 2 or 1)
end

function TR.DrawView()
    local CQ = WeintCodex.ClassQuests
    local BL = WeintCodex.Beasts
    if TR.view == "beasts" and BL and BL.Draw then
        BL.Draw()
    elseif TR.view == "portals" then
        TR.DrawPortals()
    elseif TR.view == "quests" and CQ and CQ.Draw then
        CQ.Draw()
    else
        TR.DrawSpells()
    end
end

function TR.DrawSpells()
    local cp = WeintCodex.ContentPanel
    for _, child in pairs({ cp:GetChildren() }) do child:Hide() end
    local f = BuildPage()
    f:Show()
    WeintCodex.SetBreadcrumb("Lehrer", "Zauber und Waffen")
    f.SpellTitle:SetText("Zauber")
    f.WeaponTitle:SetText("Waffenfertigkeiten")
    f.KnownButton:Show()
    f.Bill:Show()
    f.SpellScroll:ClearAllPoints()
    f.SpellScroll:SetPoint("TOPLEFT", f.SpellCard, "TOPLEFT", 20, -(46 + BILL_H + 10))

    local state = PlayerState()
    local cat = TR.Categorize(state)
    local weapons = TR.WeaponState(state)
    if f.Head and f.Head.Title then
        f.Head.Title:SetText(state.className and ("Lehrer · " .. state.className) or "Lehrer")
    end
    f.KnownButton:SetText(showKnown and "Gelernte ausblenden" or ("Gelernte zeigen (" .. #cat.sections.known .. ")"))
    TR.lastBill = { TR.FillBill(f.Bill, TR.Budget(state, cat, weapons), state) }

    -- ERST der Detailbereich, DANN messen (6.6.0.1): der Detailbereich
    -- macht die Inhaltsflaeche schmaler. Umgekehrt stand in 6.6.0.0 alles,
    -- was rechtsbuendig in der Waffenkarte haengt (Stand, Kosten, "Karte"),
    -- ausserhalb der Karte im Detailbereich (Beta-Test).
    WeintCodex.Navigation.SetInspector(InspectorBlocks(state, cat, weapons))

    -- Breite teilen: die Zauber bekommen gut die Haelfte.
    local total = Plain(f:GetWidth())
    if type(total) == "number" and total > 400 then
        f.SpellCard:SetWidth(math.floor((total - 2 * WeintCodex.Metrics.PAD_X - WeintCodex.Metrics.GAP) * 0.56))
    end
    local sw = (Plain(f.SpellCard:GetWidth()) or 460) - 40
    local ww = (Plain(f.WeaponCard:GetWidth()) or 340) - 40
    local sh = (Plain(f.SpellCard:GetHeight()) or 360) - 62 - BILL_H - 10
    local wh = (Plain(f.WeaponCard:GetHeight()) or 360) - 62
    f.SpellScroll:SetSize(sw, math.max(60, sh))
    f.SpellBody:SetWidth(sw - 10)
    f.WeaponScroll:SetSize(ww, math.max(60, wh))
    f.WeaponBody:SetWidth(ww - 10)

    ClearRows()
    wipe(pending)
    TR.drawnRows, TR.mapButtons = 0, 0
    DrawSpells(f.SpellBody, sw - 14, cat, state)
    DrawWeapons(f.WeaponBody, ww - 14, weapons)
    f.drawnWidth = total
end

--------------------------------------------------
-- Teleport & Portale (1.0.5.36, nur Magier)
--------------------------------------------------
-- Welche Zauber: die Magierzauber mit `faction` im Lehrerbestand (Stufe,
-- Kosten). Wer sie lehrt und wo: data/portaltrainers.lua.

function TR.IsMage()
    if not _G.UnitClass then return false end
    local _, class = _G.UnitClass("player")
    return class == "MAGE"
end

-- { id, level, cost, known, kind = "teleport"|"portal" } der eigenen Fraktion, nach Stufe.
function TR.PortalSpells(state)
    local out = {}
    local data = WeintCodex.TrainerData and WeintCodex.TrainerData.CLASSES and WeintCodex.TrainerData.CLASSES.MAGE
    if not (data and state and state.faction) then return out end
    for lvl, list in pairs(data.spells or {}) do
        for _, sp in ipairs(list) do
            if sp.faction == state.faction then
                out[#out + 1] = { id = sp.id, level = lvl, cost = sp.cost, known = TR.Known(sp.id) and true or false }
            end
        end
    end
    for _, e in ipairs(WeintCodex.TrainerData.PORTAL_EXTRA or {}) do
        if e.faction == state.faction then
            out[#out + 1] = { id = e.id, level = e.level, cost = nil, where = e.where,
                known = TR.Known(e.id) and true or false }
        end
    end
    table.sort(out, function(a, b) if a.level ~= b.level then return a.level < b.level end return a.id < b.id end)
    return out
end

function TR.PortalTrainers(state)
    local out = {}
    local list = WeintCodex.TrainerData and WeintCodex.TrainerData.PORTAL_TRAINERS or {}
    for _, n in ipairs(list) do
        if state and n.faction == state.faction then out[#out + 1] = n end
    end
    -- Naechster zuerst, wenn die eigene Lage auf derselben Karte bekannt ist.
    local QM = WeintCodex.QuestMap
    local here = _G.C_Map and _G.C_Map.GetBestMapForUnit and Plain(_G.C_Map.GetBestMapForUnit("player"))
    if type(here) == "number" then
        table.sort(out, function(a, b)
            if (a.map == here) ~= (b.map == here) then return a.map == here end
            return a.name < b.name
        end)
    end
    return out
end

local function PortalTrainerRow(body, y, w, n)
    local row = Keep(CreateFrame("Frame", nil, body))
    row:SetHeight(40)
    row:SetPoint("TOPLEFT", body, "TOPLEFT", 0, y)
    row:SetWidth(w)
    local zone = WeintCodex.QuestMap and WeintCodex.QuestMap.MapName and WeintCodex.QuestMap.MapName(n.map)
    local nm = WeintCodex.Label(row, n.name, { size = 12, color = "textNormal", font = WeintCodex.Fonts.sansMedium })
    nm:SetPoint("TOPLEFT", row, "TOPLEFT", 2, -4)
    local sub = WeintCodex.Label(row, (zone or ("Karte " .. n.map)) .. string.format("  ·  %.1f, %.1f", n.x, n.y),
        { size = 10, color = "textFaint" })
    sub:SetPoint("TOPLEFT", nm, "BOTTOMLEFT", 0, -2)
    local arrow = WeintCodex.CreateButton(row, { kind = "primary", text = "Pfeil", height = 22, size = 10,
        padding = 16, radius = 0, onClick = function() TR.GuideToTrainer(n, "Teleport & Portale") end })
    arrow:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    local QM = WeintCodex.QuestMap
    if QM and QM.Show then
        local b = WeintCodex.CreateButton(row, { kind = "secondary", text = "Karte", height = 22, size = 10,
            padding = 16, radius = 0, onClick = function()
                QM.Show({ map = n.map, x = n.x / 100, y = n.y / 100, who = n.name }, nil, "Lehrt: Teleport & Portale")
            end })
        WeintCodex.DrawSlimBorder(b, "accentDim", 1, 1)
        b:SetPoint("RIGHT", arrow, "LEFT", -6, 0)
    end
    TR.portalRows = (TR.portalRows or 0) + 1
    return y - 44
end

function TR.DrawPortals()
    local cp = WeintCodex.ContentPanel
    for _, child in pairs({ cp:GetChildren() }) do child:Hide() end
    local f = BuildPage()
    f:Show()
    WeintCodex.SetBreadcrumb("Lehrer", "Teleport & Portale")
    if f.Head and f.Head.Title then f.Head.Title:SetText("Lehrer · Teleport & Portale") end
    f.SpellTitle:SetText("Teleport & Portale")
    f.WeaponTitle:SetText("Wo du sie lernst")
    f.KnownButton:Hide()
    f.Bill:Hide()
    f.SpellScroll:ClearAllPoints()
    f.SpellScroll:SetPoint("TOPLEFT", f.SpellCard, "TOPLEFT", 20, -46)

    local state = PlayerState()
    local spells = TR.PortalSpells(state)
    local trainers = TR.PortalTrainers(state)
    WeintCodex.Navigation.SetInspector({
        { type = "header", text = "Teleport & Portale" },
        { type = "card", lines = {
            "Teleports und Portale lehrt nicht der Klassenlehrer,",
            "sondern ein Portallehrer in den Hauptstädten deiner",
            "Fraktion. „Pfeil“ setzt den Questpfeil hin.",
        }},
        { type = "divider" },
        { type = "header", text = "Woher das stammt" },
        { type = "card", lines = {
            "Stufen und Kosten aus dem Lehrerbestand,",
            "Lehrer und Lage von Spielern gesammelt. Dass jeder",
            "Portallehrer alles lehrt, ist die Regel aus Classic.",
            "Ob du etwas schon kannst, sagt dein Client.",
        }},
    })

    local total = Plain(f:GetWidth())
    if type(total) == "number" and total > 400 then
        f.SpellCard:SetWidth(math.floor((total - 2 * WeintCodex.Metrics.PAD_X - WeintCodex.Metrics.GAP) * 0.56))
    end
    local sw = (Plain(f.SpellCard:GetWidth()) or 460) - 40
    local ww = (Plain(f.WeaponCard:GetWidth()) or 340) - 40
    local sh = (Plain(f.SpellCard:GetHeight()) or 360) - 62
    local wh = (Plain(f.WeaponCard:GetHeight()) or 360) - 62
    f.SpellScroll:SetSize(sw, math.max(60, sh))
    f.SpellBody:SetWidth(sw - 10)
    f.WeaponScroll:SetSize(ww, math.max(60, wh))
    f.WeaponBody:SetWidth(ww - 10)

    ClearRows()
    TR.drawnRows, TR.mapButtons, TR.portalRows = 0, 0, 0
    local y = 0
    if #spells == 0 then
        local fs = Keep(WeintCodex.Label(f.SpellBody, state.faction and "Für deine Fraktion ist nichts hinterlegt."
            or "Deine Fraktion meldet der Client gerade nicht.", { size = 12, color = "textMuted" }))
        fs:SetPoint("TOPLEFT", f.SpellBody, "TOPLEFT", 0, -4)
        y = -30
    end
    local lastLevel
    for _, sp in ipairs(spells) do
        if sp.level ~= lastLevel then y = LevelHead(f.SpellBody, y, sp.level) lastLevel = sp.level end
        local ready = not sp.known and state.level and state.level >= sp.level
        local tag = sp.known and { "Gelernt", "textDim" } or ready and { "Lernbar", "successBright" }
            or { "ab Stufe " .. sp.level, "textMuted" }
        if sp.where and not sp.known then tag = { "Lehrer unbekannt", "warningBright" } end
        y = SpellRow(f.SpellBody, y, sw - 14, sp, { dim = sp.known, noSelect = true, note = sp.where,
            costColor = (not ready and not sp.known) and "textFaint" or nil })
        local fs = Keep(WeintCodex.Label(f.SpellBody, tag[1], { size = 10, color = tag[2], justify = "RIGHT" }))
        fs:SetPoint("TOPRIGHT", f.SpellBody, "TOPRIGHT", -80, y + ROW_H - 7)
    end
    f.SpellBody:SetHeight(math.max(1, -y))

    local wy = 0
    for _, n in ipairs(trainers) do wy = PortalTrainerRow(f.WeaponBody, wy, ww - 14, n) end
    if #trainers == 0 then
        local fs = Keep(WeintCodex.Label(f.WeaponBody, "Kein Portallehrer deiner Fraktion bekannt.", { size = 11, color = "textFaint" }))
        fs:SetPoint("TOPLEFT", f.WeaponBody, "TOPLEFT", 0, -4)
        wy = -24
    end
    f.WeaponBody:SetHeight(math.max(1, -wy))
    f.drawnWidth = total
    TR.lastPortals = { spells = #spells, trainers = #trainers }
end

function TR.ShowKnown(v) showKnown = v and true or false end
function TR.Page() return page end

--------------------------------------------------
-- Neu zeichnen, wenn sich etwas aendert
--------------------------------------------------
-- Nur bei offener Seite; mehrere Ereignisse kurz hintereinander (Stufen-
-- aufstieg lernt oft mehrere Raenge) fassen sich zu einem Neuzeichnen.

local redrawQueued = false
local function Redraw()
    if redrawQueued or not (page and page:IsShown()) then return end
    local main = WeintCodex.MainFrame
    if type(main) == "table" and main.IsShown and not main:IsShown() then return end
    redrawQueued = true
    local function run()
        redrawQueued = false
        if page and page:IsShown() then
            if TR.view == "portals" then TR.DrawPortals() else TR.DrawSpells() end
        end
    end
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0.2, run) else run() end
end
TR.Redraw = Redraw

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LEVEL_UP", "LEARNED_SPELL_IN_SKILL_LINE", "SPELLS_CHANGED", "PLAYER_MONEY",
                     "SKILL_LINES_CHANGED", "SPELL_DATA_LOAD_RESULT" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", WeintCodex.Measured("Lehrer", function(_, event, id)
    if event == "SPELL_DATA_LOAD_RESULT" and not pending[id] then return end
    Redraw()
end))
TR.events = ev

--------------------------------------------------
-- Preise beim Lehrer (1.0.7.0, Abgleich mit Naowh Forever)
--------------------------------------------------
-- Am Lehrer nennt der Client den echten Preis jedes Dienstes (mit dem
-- Rabatt deines Rufs). WeintCodex ordnet ihn ueber Name und Rang dem Zauber
-- im Bestand zu und merkt ihn je Charakter (K.CharState().trainerPrices).
-- Danach zeigt die Lehrerseite diesen Preis statt des Bestands.

local function PriceStore()
    local K = WeintCodex.UIKit
    local st = K and K.CharState and K.CharState()
    if not st then return nil end
    st.trainerPrices = st.trainerPrices or {}
    return st.trainerPrices
end
function TR.SeenPrice(id)
    local s = PriceStore()
    return s and s[id] or nil
end

-- "Name|Rang" -> Zauber, fuer die eigene Klasse.
local function NameIndex(class)
    local idx = {}
    local cs = _G.C_Spell
    if not (cs and cs.GetSpellName) then return idx end
    for _, sp in ipairs(T.Spells(class)) do
        local ok, n = pcall(cs.GetSpellName, sp.id)
        n = ok and Plain(n)
        if type(n) == "string" then
            local sub = cs.GetSpellSubtext and Plain(select(2, pcall(cs.GetSpellSubtext, sp.id)))
            idx[n .. "|" .. (type(sub) == "string" and sub or "")] = sp.id
            idx[n .. "|*"] = idx[n .. "|*"] or sp.id
        end
    end
    return idx
end

-- Liest den offenen Lehrer. Gibt die Zahl gemerkter Preise zurueck.
function TR.ReadTrainer()
    local n = _G.GetNumTrainerServices and Plain(_G.GetNumTrainerServices())
    if type(n) ~= "number" or n <= 0 or not _G.GetTrainerServiceCost then return 0 end
    local state = PlayerState()
    if not state.class then return 0 end
    local store = PriceStore()
    if not store then return 0 end
    local idx = NameIndex(state.class)
    local got = 0
    for i = 1, n do
        local ok, name, rank = pcall(_G.GetTrainerServiceInfo, i)
        local okC, cost = pcall(_G.GetTrainerServiceCost, i)
        name, rank, cost = ok and Plain(name), ok and Plain(rank), okC and Plain(cost)
        if type(name) == "string" and type(cost) == "number" then
            local id = idx[name .. "|" .. (type(rank) == "string" and rank or "")]
            if id then store[id] = cost got = got + 1 end
        end
    end
    TR.lastRead = got
    return got
end

do
    local ev = CreateFrame("Frame")
    pcall(ev.RegisterEvent, ev, "TRAINER_SHOW")
    pcall(ev.RegisterEvent, ev, "TRAINER_UPDATE")
    ev:SetScript("OnEvent", function() pcall(TR.ReadTrainer) end)
end

--------------------------------------------------
-- Daemonenbuecher (1.0.7.0, Abgleich mit Naowh Forever)
--------------------------------------------------
-- data/grimoires.lua (erzeugt, `community`). Welcher Daemon gerufen ist,
-- sagt nur, welche Begleiterzauber der Client kennt (IsSpellKnown(id, true));
-- ohne Daemon keine Liste. Gezeigt: was er noch nicht kann, bis zwei Stufen
-- ueber deiner.
TR.DEMON_NAME = { [188] = "Wichtel", [204] = "Leerwandler", [205] = "Sukkubus", [189] = "Teufelsjäger" }
local function PetKnows(id)
    if not _G.IsSpellKnown then return false end
    local ok, v = pcall(_G.IsSpellKnown, id, true)
    return ok and Plain(v) == true
end
function TR.ActiveDemon()
    for _, d in ipairs(WeintCodex.GrimoireData or {}) do
        for _, b in ipairs(d.books) do
            -- Auch die Grundzauber (Vorstufe der Buecher), die jeder Daemon von Anfang an kann.
            if PetKnows(b[2]) or (b.needs and PetKnows(b.needs)) then return d end
        end
    end
    return nil
end
function TR.GrimoireBooks(level)
    local out = {}
    local d = TR.ActiveDemon()
    if not d or type(level) ~= "number" then return out end
    for _, b in ipairs(d.books) do
        if b[1] <= level + SOON and not PetKnows(b[2]) then
            out[#out + 1] = { id = b[2], level = b[1], cost = b[3], book = b.item, grimoire = true,
                demon = TR.DEMON_NAME[d.line] or d.name }
        end
    end
    return out
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("modules/trainer.lua", function() return { pending = pending, rows = rows } end)
