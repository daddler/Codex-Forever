--------------------------------------------------
-- WeintCodex :: Gegenstandsstufe im Charakterfenster (6.52.0.0)
--------------------------------------------------
-- Wunsch: "Itemlevel im Charakterfenster sollte auch an den Items
-- einsehbar sein" - wie in den Taschen: Zahl oben links in der Farbe der
-- Qualitaet. Die Stufe kommt vom Client (GetCurrentItemLevel am
-- Ausruestungsplatz), nie geschaetzt; meldet er keine, steht keine Zahl.
--
-- 1.1.11.0 (Wunsch mit Bild eines anderen Charakterfensters: "so wie andere
-- es haben, gerade der Itemlevel - sowas hat ElvUI ja auch"):
--   * neben jedem Platz statt auf dem Symbol: die Stufe in der Farbe der
--     Qualitaet, darunter die Verzauberung, wie der Tooltip des Spiels sie
--     nennt ("Verzaubert: ..." - EN.EnchantText). Linke Spalte rechts
--     daneben, rechte Spalte links daneben, Waffenhand links, Distanz
--     rechts, Nebenhand weiter auf dem Symbol (dort ist kein Platz).
--     Fehlt eine Verzauberung, die die Verzauberkunst geben kann
--     (EN.state, ui/enchants.lua), steht "ohne Verzauberung" - sonst nichts.
--   * oben unter Name und Stufe: die durchschnittliche Gegenstandsstufe vom
--     Client (GetAverageItemLevel, angelegt), mit zwei Stellen; liegt in den
--     Taschen Besseres, auch das ("moeglich"). Eine 0 ist keine Antwort.
--   Verhalten nach ElvUI, kein Code daraus. Schalter `general.slotInfo`.
--
-- Die Knoepfe gehoeren dem Spiel. Kein Feld wird in sie geschrieben (das
-- macht Klicks des Spiels "tainted", siehe Taschen 6.30.51.0): die Schrift
-- liegt auf einem eigenen Kind-Rahmen, gemerkt in einer eigenen Tabelle.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UICharItemLevel = {}

local CI = WeintCodex.UICharItemLevel
local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors

CI.SLOTS = { "Head", "Neck", "Shoulder", "Back", "Chest", "Shirt", "Tabard", "Wrist",
    "Hands", "Waist", "Legs", "Feet", "Finger0", "Finger1", "Trinket0", "Trinket1",
    "MainHand", "SecondaryHand", "Ranged" }
-- Hemd und Wappenrock haben keine Stufe, die etwas sagt.
CI.SKIP = { Shirt = true, Tabard = true }
-- Wohin die Schrift neben dem Platz geht: "RIGHT" = rechts daneben (linke
-- Spalte), "LEFT" = links daneben (rechte Spalte), "ON" = auf dem Symbol.
-- Die Spalten werden am Fenster gemessen (CI.Side); das hier gilt, wenn das
-- nicht geht, und fuer die Waffenreihe immer.
CI.SIDE = {
    Head = "RIGHT", Neck = "RIGHT", Shoulder = "RIGHT", Back = "RIGHT", Chest = "RIGHT", Wrist = "RIGHT",
    Hands = "LEFT", Waist = "LEFT", Legs = "LEFT", Feet = "LEFT",
    Finger0 = "LEFT", Finger1 = "LEFT", Trinket0 = "LEFT", Trinket1 = "LEFT",
    MainHand = "LEFT", SecondaryHand = "ON", Ranged = "RIGHT",
}
CI.WEAPONS = { MainHand = true, SecondaryHand = true, Ranged = true }
CI.ENCHANT_CHARS = 20
CI.GAP = 5

local labels = {}   -- [Knopf] = { top, lvl, ench, side }
CI.labels = labels

local function Opt(k) return K.Get("general", k) ~= false end

function CI.Level(slotId)
    if not (_G.C_Item and _G.C_Item.GetCurrentItemLevel and _G.ItemLocation
            and _G.ItemLocation.CreateFromEquipmentSlot) then return nil end
    local okL, loc = pcall(_G.ItemLocation.CreateFromEquipmentSlot, _G.ItemLocation, slotId)
    if not okL or not loc then return nil end
    if loc.IsValid and not loc:IsValid() then return nil end
    if _G.C_Item.DoesItemExist and not _G.C_Item.DoesItemExist(loc) then return nil end
    local ok, v = pcall(_G.C_Item.GetCurrentItemLevel, loc)
    v = ok and K.Plain(v) or nil
    -- Keine Stufe gemeldet ist keine Stufe 0.
    if type(v) ~= "number" or v <= 1 then return nil end
    return v
end

-- Zahl mit zwei Stellen und Dezimalkomma ("62,25").
function CI.Format(v)
    return (string.format("%.2f", v):gsub("%.", ","))
end

-- Durchschnitt vom Client: angelegt, und was mit den Taschen ginge. Ohne
-- Antwort (keine Funktion, 0, geheim) nil.
function CI.Average()
    if not _G.GetAverageItemLevel then return nil end
    local ok, all, eq = pcall(_G.GetAverageItemLevel)
    if not ok then return nil end
    all, eq = K.Plain(all), K.Plain(eq)
    if type(eq) ~= "number" or eq <= 0 then return nil end
    if type(all) ~= "number" or all <= eq + 0.005 then all = nil end
    return eq, all
end

-- Seite am Fenster gemessen: Mitte des Platzes links oder rechts der Figur.
local function CenterX(f)
    if type(f) ~= "table" or not f.GetCenter then return nil end
    local ok, x = pcall(f.GetCenter, f)
    x = ok and K.Plain(x) or nil
    return type(x) == "number" and x or nil
end
function CI.Side(name, btn)
    if CI.WEAPONS[name] then return CI.SIDE[name] end
    local mid = CenterX(_G.CharacterModelScene) or CenterX(_G.PaperDollFrame)
    local x = CenterX(btn)
    if mid and x then return x < mid and "RIGHT" or "LEFT" end
    return CI.SIDE[name] or "ON"
end

local function Label(btn)
    local l = labels[btn]
    if l then return l end
    local top = CreateFrame("Frame", nil, btn)
    top:SetAllPoints(btn)
    top:SetFrameLevel((btn:GetFrameLevel() or 1) + 3)
    top:EnableMouse(false)
    l = { top = top, lvl = K.NewText(top, 11, "OVERLAY"), ench = K.NewText(top, 10, "OVERLAY") }
    for _, t in ipairs({ l.lvl, l.ench }) do
        t:SetWordWrap(false)
        if t.SetShadowOffset then t:SetShadowOffset(1, -1) end
    end
    labels[btn] = l
    return l
end

local function Place(btn, l, side)
    if l.side == side then return end
    l.side = side
    l.lvl:ClearAllPoints()
    l.ench:ClearAllPoints()
    if side == "RIGHT" then
        l.lvl:SetPoint("TOPLEFT", btn, "TOPRIGHT", CI.GAP, -1)
        l.lvl:SetJustifyH("LEFT")
        l.ench:SetPoint("TOPLEFT", l.lvl, "BOTTOMLEFT", 0, -2)
        l.ench:SetJustifyH("LEFT")
    elseif side == "LEFT" then
        l.lvl:SetPoint("TOPRIGHT", btn, "TOPLEFT", -CI.GAP, -1)
        l.lvl:SetJustifyH("RIGHT")
        l.ench:SetPoint("TOPRIGHT", l.lvl, "BOTTOMRIGHT", 0, -2)
        l.ench:SetJustifyH("RIGHT")
    else
        l.lvl:SetPoint("TOPLEFT", btn, "TOPLEFT", 2, -2)
        l.lvl:SetJustifyH("LEFT")
        l.ench:SetPoint("TOP", btn, "BOTTOM", 0, -2)
    end
end

-- Was unter der Stufe steht: Verzauberung (gruen), fehlende (Warnung) oder
-- nichts. text, Farbe.
function CI.EnchantLine(name, id)
    local EN = WeintCodex.UIEnchants
    if not EN then return "", nil end
    local text = EN.EnchantText and EN.EnchantText(id)
    if type(text) == "string" and text ~= "" then
        return WeintCodex.Truncate(text, CI.ENCHANT_CHARS), C.successBright or C.success
    end
    local st = EN.state and EN.state[name .. "Slot"]
    if st == "missing" and K.Get("general", "enchantHint") ~= false then
        return "ohne Verzauberung", (EN.AtMax and EN.AtMax()) and C.danger or C.warning
    end
    return "", nil
end

-- Unter Name und Stufe (Kopfzeile von ui/character.lua, CS.head); ohne
-- sie oben in der Szene der Figur. Entsteht die Kopfzeile spaeter, zieht
-- die Zeile einmal dorthin um.
local avg, avgOnHead
local function Hex(c)
    return string.format("%02x%02x%02x", math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
end
function CI.UpdateAverage()
    local on = Opt("slotInfo")
    local CS = WeintCodex.UICharacter
    local head = CS and CS.head
    if avg and head and not avgOnHead then avg:SetText("") avg = nil end
    if not avg then
        if not on then return nil end
        local parent = head or _G.PaperDollFrame
        if type(parent) ~= "table" then return nil end
        avg = K.NewText(parent, 12, "OVERLAY")
        avgOnHead = head and true or false
        if head and head.dot then avg:SetPoint("TOP", head.dot, "BOTTOM", 0, -5)
        elseif type(_G.CharacterModelScene) == "table" then avg:SetPoint("TOP", _G.CharacterModelScene, "TOP", 0, -4)
        else avg:SetPoint("TOP", parent, "TOP", 0, -60) end
        avg:SetJustifyH("CENTER")
        if avg.SetShadowOffset then avg:SetShadowOffset(1, -1) end
        CI.avg = avg
    end
    local eq, all = CI.Average()
    if not (on and eq) then avg:SetText("") return nil end
    local m, b = C.textMuted, C.textBright
    local txt = "|cff" .. Hex(m) .. "Gegenstandsstufe|r |cff" .. Hex(b) .. CI.Format(eq) .. "|r"
    if all then txt = txt .. "  |cff" .. Hex(m) .. "möglich " .. CI.Format(all) .. "|r" end
    avg:SetText(txt)
    return eq
end

function CI.Update()
    if not K.UIEnabled() then return end
    local beside = Opt("slotInfo")
    for _, name in ipairs(CI.SLOTS) do
        local btn = _G["Character" .. name .. "Slot"]
        if type(btn) == "table" and btn.GetID and not CI.SKIP[name] then
            local id = K.Plain(btn:GetID())
            local lvl = type(id) == "number" and CI.Level(id) or nil
            local l = Label(btn)
            Place(btn, l, beside and CI.Side(name, btn) or "ON")
            l.lvl:SetText(lvl and tostring(lvl) or "")
            if lvl and _G.GetInventoryItemQuality and _G.C_Item and _G.C_Item.GetItemQualityColor then
                local q = K.Plain(_G.GetInventoryItemQuality("player", id))
                local r, g, b
                if type(q) == "number" then r, g, b = _G.C_Item.GetItemQualityColor(q) end
                if type(r) == "number" then l.lvl:SetTextColor(r, g, b, 1) else l.lvl:SetTextColor(1, 1, 1, 1) end
            end
            local et, ec = "", nil
            if beside and l.side ~= "ON" and type(id) == "number" then et, ec = CI.EnchantLine(name, id) end
            l.ench:SetText(et)
            if ec then l.ench:SetTextColor(ec[1], ec[2], ec[3], 1) end
        end
    end
    CI.UpdateAverage()
end

-- Die Tooltipdaten (Verzauberung) und Stufen liegen beim Oeffnen nicht
-- immer schon vor: einmal kurz danach nachlesen.
local pending = false
local function Later()
    if pending or not (_G.C_Timer and _G.C_Timer.After) then return end
    pending = true
    _G.C_Timer.After(0.5, function() pending = false pcall(CI.Update) end)
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_AVG_ITEM_LEVEL_UPDATE" }) do pcall(ev.RegisterEvent, ev, e) end
local hooked = false
ev:SetScript("OnEvent", WeintCodex.Measured("Gegenstandsstufe", function(_, event)
    if event == "PLAYER_LOGIN" and not hooked then
        local cf = _G.CharacterFrame
        if type(cf) == "table" and cf.HookScript then
            hooked = true
            cf:HookScript("OnShow", function() CI.Update() Later() end)
        end
    end
    -- Geschlossen: nichts lesen (die Tooltipdaten je Platz kosten); beim
    -- Oeffnen liest OnShow alles neu.
    local cf = _G.CharacterFrame
    if event ~= "PLAYER_LOGIN" and type(cf) == "table" and cf.IsShown and not K.Bool(cf:IsShown(), true) then return end
    CI.Update()
    if event == "PLAYER_EQUIPMENT_CHANGED" then Later() end
end))
CI.events = ev

K.Listen(function(kind, key)
    if kind == "setting" and key == "general" then pcall(CI.Update) end
end)

-- Standard "an": gesetzt in ui/enchants.lua (laedt nach dem Modul
-- "general" aus ui/options.lua).

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/charilvl.lua", function() return { labels = labels } end)
