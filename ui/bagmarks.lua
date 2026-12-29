--------------------------------------------------
-- WeintCodex :: Komfort - Taschen-Helfer (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): Gegenstaende schuetzen und als Schrott markieren,
-- sehen, was man nicht benutzen kann, und was der Tascheninhalt wert ist.
-- Verhalten wie in anderen Addons ueblich, eigener Code.
--
--   Behalten  dieselbe Liste wie beim Ausmisten (ui/bagtriage.lua,
--             SavedData.triage) - es gibt nur EINE. Seit 1.1.39.0 halten
--             sich auch "Graue Gegenstaende verkaufen" und die Postregeln
--             daran.
--   Schrott   je Charakter in SavedData.bagJunk. Verkauft wird er nur mit
--             "Graue Gegenstaende verkaufen" UND eigenem Schalter.
-- Markiert wird mit Alt+Linksklick auf den Gegenstand: das Spiel ruft dabei
-- HandleModifiedItemClick auf (tut mit Alt selbst nichts); WeintCodex haengt
-- sich hinten an und fasst den Knopf des Spiels nicht an.
-- Nichts davon laeuft im Kampf nach; alles nur Anzeige und Listen.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIBagMarks = {}

local BM = WeintCodex.UIBagMarks
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

BM.DEFAULTS = { bagMarks = false, bagMarksSell = false, bagUnusable = false, bagWorth = false }
BM.TOP = 5
local EQUIP = { [2] = true, [4] = true }

local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, k) and true or false end
local function Num(v) v = K.Plain(v) return type(v) == "number" and v or nil end
local function Say(t) print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. t) end

--------------------------------------------------
-- Listen
--------------------------------------------------
function BM.JunkStore(create)
    local sd, IV = WeintCodex.SavedData, WeintCodex.UIInventory
    local me = IV and IV.Me and IV.Me()
    if type(sd) ~= "table" or not me then return nil end
    if type(sd.bagJunk) ~= "table" then
        if not create then return nil end
        sd.bagJunk = {}
    end
    if create then sd.bagJunk[me] = sd.bagJunk[me] or {} end
    return sd.bagJunk[me]
end
function BM.IsJunk(id)
    if not Opt("bagMarks") then return false end
    local s = BM.JunkStore(false)
    return s and s[id] == true or false
end
function BM.IsKept(id)
    local BT = WeintCodex.UIBagTriage
    return BT and BT.IsKept and BT.IsKept(id) or false
end
-- mark = "keep" | "junk" | nil. Beides zugleich gibt es nicht.
function BM.Set(id, mark)
    if type(id) ~= "number" then return false end
    local BT = WeintCodex.UIBagTriage
    local s = BM.JunkStore(true)
    if not s then return false end
    s[id] = mark == "junk" and true or nil
    if BT and BT.SetKept and BM.IsKept(id) ~= (mark == "keep") then BT.SetKept(id, mark == "keep") end
    local BG = WeintCodex.UIBags
    if BG and BG.Refresh and not K.InCombat() then BG.Refresh() end
    return true
end
function BM.Mark(id)
    if BM.IsKept(id) then return "keep" end
    return BM.IsJunk(id) and "junk" or nil
end
-- Alt+Klick: nichts -> behalten -> Schrott -> nichts.
BM.NEXT = { none = "keep", keep = "junk" }
BM.TEXT = { keep = "wird behalten", junk = "ist Schrott", none = "ist nicht mehr markiert" }
function BM.Cycle(link)
    local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
    if not (id and Opt("bagMarks")) or K.InCombat() then return nil end
    local new = BM.NEXT[BM.Mark(id) or "none"]
    if not BM.Set(id, new) then return nil end
    Say(link .. " " .. BM.TEXT[new or "none"] .. ".")
    return new or "none"
end
function BM.OnModifiedClick(link)
    if not Opt("bagMarks") then return end
    local alt = _G.IsAltKeyDown and K.Bool(_G.IsAltKeyDown(), false)
    local other = (_G.IsShiftKeyDown and K.Bool(_G.IsShiftKeyDown(), false))
        or (_G.IsControlKeyDown and K.Bool(_G.IsControlKeyDown(), false))
    if not alt or other then return end
    link = K.Plain(link)
    -- Nur, was in den Taschen liegt: der Haken gilt fuer jeden Gegenstandsknopf.
    local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
    local count = _G.C_Item and _G.C_Item.GetItemCount or _G.GetItemCount
    if not (id and count) then return end
    local ok, n = pcall(count, id)
    if ok and (Num(n) or 0) > 0 then BM.Cycle(link) end
end

--------------------------------------------------
-- Verkaufen und Post: fragen hier nach
--------------------------------------------------
-- Darf "Graue Gegenstaende verkaufen" dieses Stueck verkaufen?
-- true = ja, obwohl nicht grau; false = nie; nil = keine Markierung.
function BM.SellRule(id)
    if type(id) ~= "number" then return nil end
    if BM.IsKept(id) then return false end
    if Opt("bagMarksSell") and BM.IsJunk(id) then return true end
    return nil
end

--------------------------------------------------
-- Zeichnen (aus ui/bags.lua, PaintSlot): nur eigene Texturen
--------------------------------------------------
-- true = kannst du nicht benutzen (falsche Klasse, Ruestungsart, Stufe),
-- false = kannst du, nil = der Client weiss es noch nicht.
local usable = {}
function BM.Unusable(id)
    if usable[id] ~= nil then return usable[id] end
    local pi, inst = _G.C_PlayerInfo, (_G.C_Item and _G.C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
    if not (pi and pi.CanUseItem and inst) then return nil end
    local ok, _, _, _, _, _, class = pcall(inst, id)
    class = ok and Num(class)
    if not class then return nil end
    if not EQUIP[class] then usable[id] = false return false end
    -- Erst wenn der Gegenstand geladen ist, sagt der Client die Wahrheit.
    local cached = _G.C_Item and _G.C_Item.IsItemDataCachedByID
    if cached then
        local okC, yes = pcall(cached, id)
        if not (okC and K.Bool(yes, false)) then return nil end
    end
    local ok2, can = pcall(pi.CanUseItem, id)
    can = ok2 and K.Plain(can)
    if type(can) ~= "boolean" then return nil end
    usable[id] = not can
    return usable[id]
end
function BM.Forget() wipe(usable) end

BM.COLOR = { keep = "green", junk = "textMuted" }
function BM.Paint(s, info)
    local d = s and s.d
    if not (d and d.ilvl) then return end
    local id = info and Num(info.itemID)
    local mark = id and Opt("bagMarks") and BM.Mark(id) or nil
    local red = id and Opt("bagUnusable") and BM.Unusable(id) == true or false
    if not d.markBar and not (mark or red) then return end
    if not d.markBar then
        local top = d.ilvl:GetParent()
        d.redTint = top:CreateTexture(nil, "ARTWORK", nil, -2)
        d.redTint:SetAllPoints(top)
        local r = C.danger or C.red
        d.redTint:SetColorTexture(r[1], r[2], r[3], 0.38)
        d.markBar = top:CreateTexture(nil, "OVERLAY")
        d.markBar:SetPoint("BOTTOMLEFT", top, "BOTTOMLEFT", 2, 2)
        d.markBar:SetSize(12, 3)
    end
    d.redTint:SetShown(red)
    d.markBar:SetShown(mark ~= nil)
    if mark then
        local c = C[BM.COLOR[mark]] or C.textMuted
        d.markBar:SetColorTexture(c[1], c[2], c[3], 1)
    end
end

--------------------------------------------------
-- Was die Taschen wert sind
--------------------------------------------------
-- Summe und die teuersten Stuecke; was keinen bekannten Wert hat, wird
-- gezaehlt, nicht als 0 gerechnet. { sum, unknown, top = { {name, value, src} } }
function BM.Worth()
    local BT = WeintCodex.UIBagTriage
    local cc = _G.C_Container
    if not (BT and cc and cc.GetContainerNumSlots and cc.GetContainerItemInfo) then return nil end
    local out, byId = { sum = 0, unknown = 0, top = {} }, {}
    for bag = 0, tonumber(_G.NUM_BAG_SLOTS) or 4 do
        local ok, n = pcall(cc.GetContainerNumSlots, bag)
        for slot = 1, ok and Num(n) or 0 do
            local ok2, info = pcall(cc.GetContainerItemInfo, bag, slot)
            local id = ok2 and type(info) == "table" and Num(info.itemID)
            if id then
                local name, quality, _, sell = BT.ItemInfo(id)
                local value, src
                if name then
                    value, src = BT.Worth(id, Num(info.stackCount) or 1, Num(sell), Num(info.quality) or Num(quality),
                        K.Bool(info.isBound, true))
                end
                if value then
                    out.sum = out.sum + value
                    local e = byId[id]
                    if not e then e = { name = name, value = 0, src = src } byId[id] = e out.top[#out.top + 1] = e end
                    e.value = e.value + value
                else
                    out.unknown = out.unknown + 1
                end
            end
        end
    end
    table.sort(out.top, function(a, b) if a.value ~= b.value then return a.value > b.value end return a.name < b.name end)
    for i = #out.top, BM.TOP + 1, -1 do out.top[i] = nil end
    return out
end
-- Zeilen fuer den Goldtooltip (IV.MoneyLines).
function BM.MoneyLines(out)
    if not Opt("bagWorth") then return out end
    local w = BM.Worth()
    local IV = WeintCodex.UIInventory
    if not w then return out end
    out[#out + 1] = { "In den Taschen", nil, "head" }
    out[#out + 1] = { "Geschätzter Wert", IV.MoneyText(w.sum), "total" }
    for _, e in ipairs(w.top) do
        if e.value > 0 then out[#out + 1] = { e.name .. (e.src == "Auktion" and " (Auktion)" or ""), IV.MoneyText(e.value) } end
    end
    if w.unknown > 0 then
        out[#out + 1] = { w.unknown .. (w.unknown == 1 and " Gegenstand" or " Gegenstände") .. " ohne bekannten Wert", nil, "note" }
    end
    return out
end

--------------------------------------------------
-- Start und Seite
--------------------------------------------------
local hooked
function BM.Apply()
    if Opt("bagMarks") and not hooked and _G.hooksecurefunc and type(_G.HandleModifiedItemClick) == "function" then
        hooked = pcall(_G.hooksecurefunc, "HandleModifiedItemClick", BM.OnModifiedClick)
    end
    local BG = WeintCodex.UIBags
    if BG and BG.Refresh and not K.InCombat() then BG.Refresh() end
end
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LEVEL_UP", "SKILL_LINES_CHANGED" }) do pcall(ev.RegisterEvent, ev, e) end
ev:SetScript("OnEvent", K.Measured("Taschen-Helfer", function() BM.Forget() end))

local function Build(B)
    B:Section("Gegenstände markieren", "Alt+Linksklick auf einen Gegenstand in deiner Tasche: einmal behalten, noch einmal Schrott, noch einmal ohne Markierung.")
    B:Row({ type = "toggle", label = "Mit Alt+Klick markieren", key = "bagMarks", feature = true,
            description = "Behaltenes verkauft, verschickt und löscht WeintCodex nie. In der WeintCodex-Tasche zeigt ein Strich am Symbol die Markierung: grün behalten, grau Schrott." },
          { type = "toggle", label = "Markierten Schrott mitverkaufen", key = "bagMarksSell",
            disabled = function() return not K.Get(KEY, "bagMarks") end,
            description = "Beim Händler, zusammen mit „Graue Gegenstände verkaufen“ – egal welche Qualität. Zurückkaufen geht, solange das Fenster offen ist." })
    B:Section("In der Tasche sehen")
    B:Row({ type = "toggle", label = "Nicht Benutzbares rot", key = "bagUnusable",
            description = "Waffen und Rüstung, die deine Klasse oder deine Stufe nicht tragen kann. Nur in der WeintCodex-Tasche." },
          { type = "toggle", label = "Wert der Taschen am Gold", key = "bagWorth",
            description = "Mit der Maus über deinem Gold: geschätzter Wert und die fünf wertvollsten Gegenstände. Auktionspreise nur, wenn du welche gesammelt hast." })
    -- 1.1.46.0: Behälter oeffnen, "Material fuer" (ui/bagextra.lua).
    if WeintCodex.UIBagExtra then WeintCodex.UIBagExtra.BuildRows(B) end
    B:Note("Ausrüstungssets als eigene Abteilung und die Reihenfolge der Abteilungen stellst du unter Taschen → Kategorien ein.")
end
BM.BuildPage = Build

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(BM.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    mod.pages[#mod.pages + 1] = { key = "taschenhelfer", label = "Taschen-Helfer", build = Build }
end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or BM.DEFAULTS[sub] ~= nil))) then BM.Apply() end
end)
