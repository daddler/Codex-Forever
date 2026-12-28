--------------------------------------------------
-- WeintCodex :: Komfort - Seite "Automatische Makros" (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): Makros, die immer das Beste benutzen, was in den
-- Taschen liegt - Gesundheitsstein und Heiltrank, Mana, Essen, Trinken,
-- Verband. Einmal auf die Leiste gezogen, schreibt WeintCodex den Inhalt um,
-- sobald sich die Taschen aendern. Verhalten wie in anderen Addons ueblich,
-- eigener Code.
--
-- Regeln:
--   * Geschrieben wird nur ausserhalb des Kampfes (danach sofort) und nur,
--     wenn sich der Text aendert.
--   * Nur Makros mit unserem Namen (SI.MACROS) werden angefasst. Schaltest du
--     eins aus, bleibt es im Spiel stehen - loeschen gehoert dem Spieler.
--   * Nichts Passendes in den Taschen: das Makro bleibt, wie es war (sein
--     Gegenstand steht dann mit 0 auf der Leiste) - kein leeres Makro.
-- Listen unten: Gegenstandsnummern, das Beste zuerst; Tatsachen aus dem
-- Client, von Spielern gesammelt. Mindeststufe und Namen nennt der Client.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UISmartItems = {}

local SI = WeintCodex.UISmartItems
local K  = WeintCodex.UIKit
local KEY = "comfort"

SI.STONES = { 9421, 19012, 19013, 5510, 19010, 19011, 5509, 19008, 19009, 5511, 19006, 19007, 5512, 19004, 19005 }
SI.HEAL   = { 13446, 241650, 3928, 18839, 247242, 1710, 247241, 929, 247240, 858, 247239, 118, 4596 }
SI.MANA   = { 13444, 13443, 6149, 3827, 3385, 2455 }
SI.GEMS   = { 8008, 8007, 5513, 5514 }
SI.BANDAGE = { 14530, 14529, 8545, 8544, 6451, 6450, 3531, 3530, 2581, 1251 }
-- Erste Hilfe, ab der sich der Verband benutzen laesst.
SI.BANDAGE_SKILL = { [1251] = 1, [2581] = 20, [3530] = 50, [3531] = 75, [6450] = 100, [6451] = 125,
                     [8544] = 150, [8545] = 175, [14529] = 200, [14530] = 225 }
-- Essen und Trinken erkennt der Zauber des Gegenstands (Name von 433/430,
-- dazu die naehrenden Speisen von Forever); Rum zaehlt nicht als Getraenk.
SI.FOOD_SPELLS, SI.DRINK_SPELLS = { 433, 1249500 }, { 430, 1249920 }
SI.RUM = { [21151] = true, [18269] = true, [21114] = true, [287972] = true, [17048] = true, [20709] = true }
SI.NO_MANA = { WARRIOR = true, ROGUE = true }

SI.MACROS = {
    { key = "smHeal",    name = "WC Heilung",     label = "Heilung: Gesundheitsstein, dann Heiltrank" },
    { key = "smMana",    name = "WC Mana",        label = "Mana: Manastein, dann Manatrank" },
    { key = "smFood",    name = "WC Essen",       label = "Bestes Essen" },
    { key = "smDrink",   name = "WC Trinken",     label = "Bestes Getränk" },
    { key = "smBandage", name = "WC Verband",     label = "Bester Verband auf dich selbst" },
}
SI.DEFAULTS = {}
for _, m in ipairs(SI.MACROS) do SI.DEFAULTS[m.key] = false end
SI.ICON = 134400

local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, k) and true or false end
local function Ask(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, a, b = pcall(f, ...)
    if not ok then return nil end
    return K.Plain(a), K.Plain(b)
end

--------------------------------------------------
-- Was liegt in den Taschen?
--------------------------------------------------
function SI.Count(id)
    local ci = _G.C_Item
    local n = Ask(ci and ci.GetItemCount or _G.GetItemCount, id)
    return type(n) == "number" and n or 0
end
-- Darf der Charakter das schon benutzen? Unbekannt: nein.
function SI.Allowed(id)
    local gi = _G.GetItemInfo or (_G.C_Item and _G.C_Item.GetItemInfo)
    if not gi then return false end
    local ok, _, _, _, _, need = pcall(gi, id)
    need = ok and K.Plain(need) or nil
    local lvl = Ask(_G.UnitLevel, "player")
    return type(need) == "number" and type(lvl) == "number" and need <= lvl, need
end
-- Das Beste einer Liste, das du dabeihast und benutzen darfst.
function SI.First(list, skill)
    for _, id in ipairs(list) do
        if SI.Count(id) > 0 and (not skill or (SI.BANDAGE_SKILL[id] or 0) <= skill) and SI.Allowed(id) then return id end
    end
    return nil
end
function SI.FirstAid()
    if not (_G.GetProfessions and _G.GetProfessionInfo) then return nil end
    local r = { pcall(_G.GetProfessions) }
    if not r[1] then return nil end
    for i = 2, 8 do
        if type(r[i]) == "number" then
            local ok, _, _, rank, _, _, _, line, mod = pcall(_G.GetProfessionInfo, r[i])
            line = ok and K.Plain(line)
            if line == 129 or line == 2942 then
                return (tonumber(K.Plain(rank)) or 0) + (tonumber(K.Plain(mod)) or 0)
            end
        end
    end
    return nil
end

local function Names(list)
    local out, cs = {}, _G.C_Spell
    for _, id in ipairs(list) do
        local n = Ask(cs and cs.GetSpellName, id)
        if type(n) == "string" then out[n] = true end
    end
    return out
end
-- Bestes Essen und Getraenk: hoechste Mindeststufe; bei Gleichstand das
-- Kleinere im Bestand (angebrochenes zuerst).
function SI.BestFood()
    local cc, ci = _G.C_Container, _G.C_Item
    if not (cc and cc.GetContainerNumSlots and cc.GetContainerItemID and ci and ci.GetItemSpell) then return nil, nil end
    local foods, drinks = Names(SI.FOOD_SPELLS), Names(SI.DRINK_SPELLS)
    local best = {}
    local function Take(kind, id, need)
        local n, b = SI.Count(id), best[kind]
        if not b or need > b.need or (need == b.need and n < b.n) then best[kind] = { id = id, need = need, n = n } end
    end
    for bag = 0, 4 do
        for slot = 1, tonumber(Ask(cc.GetContainerNumSlots, bag)) or 0 do
            local id = Ask(cc.GetContainerItemID, bag, slot)
            local spell = type(id) == "number" and not SI.RUM[id] and Ask(ci.GetItemSpell, id) or nil
            if spell and (foods[spell] or drinks[spell]) then
                local ok, need = SI.Allowed(id)
                if ok then
                    if foods[spell] then Take("food", id, need) end
                    if drinks[spell] then Take("drink", id, need) end
                end
            end
        end
    end
    return best.food and best.food.id, best.drink and best.drink.id
end

--------------------------------------------------
-- Der Text eines Makros - nil: nichts dabei, nichts aendern
--------------------------------------------------
local function Use(id, on) return id and ("#showtooltip\n/use " .. (on or "") .. "item:" .. id) or nil end
-- Zwei Gegenstaende: erst A, beim naechsten Druck B, nach dem Kampf von vorn.
local function Seq(a, b)
    if a and b then return "#showtooltip\n/castsequence reset=combat item:" .. a .. ", item:" .. b end
    return Use(a or b)
end
function SI.UsesMana()
    local ok, _, cls = pcall(_G.UnitClass or function() end, "player")
    cls = ok and K.Plain(cls) or nil
    return cls ~= nil and not SI.NO_MANA[cls]
end
SI.BODY = {
    smHeal    = function() return Seq(SI.First(SI.STONES), SI.First(SI.HEAL)) end,
    smMana    = function() return SI.UsesMana() and Seq(SI.First(SI.GEMS), SI.First(SI.MANA)) or nil end,
    smFood    = function() return Use((SI.BestFood())) end,
    smDrink   = function() return SI.UsesMana() and Use((select(2, SI.BestFood()))) or nil end,
    smBandage = function()
        local skill = SI.FirstAid()
        return skill and Use(SI.First(SI.BANDAGE, skill), "[@player] ") or nil
    end,
}

--------------------------------------------------
-- Schreiben
--------------------------------------------------
SI.state = {}        -- [key] = "ok" | "full" | "none" | "failed"
function SI.Write(m)
    local body = SI.BODY[m.key]()
    if not body then SI.state[m.key] = "none" return false end
    local index = Ask(_G.GetMacroIndexByName, m.name)
    if type(index) == "number" and index > 0 then
        SI.state[m.key] = "ok"
        if Ask(_G.GetMacroBody, index) == body then return false end
        return (pcall(_G.EditMacro, index, m.name, SI.ICON, body))
    end
    local used = Ask(_G.GetNumMacros)
    if type(used) == "number" and used >= (tonumber(_G.MAX_ACCOUNT_MACROS) or 120) then SI.state[m.key] = "full" return false end
    if SI.state[m.key] == "failed" then return false end
    local ok, made = pcall(_G.CreateMacro, m.name, SI.ICON, body, false)
    SI.state[m.key] = ok and type(K.Plain(made)) == "number" and "ok" or "failed"
    return SI.state[m.key] == "ok"
end
local due = false
function SI.Run()
    due = false
    if K.InCombat() then due = true return end
    if not (_G.CreateMacro and _G.EditMacro and _G.GetMacroIndexByName) then return end
    -- Solange der Spieler im Makrofenster schreibt, nicht dazwischenfunken.
    if _G.MacroFrame and _G.MacroFrame:IsShown() then due = true return end
    for _, m in ipairs(SI.MACROS) do if Opt(m.key) then SI.Write(m) end end
end
local waiting = false
function SI.Soon()
    if waiting then return end
    waiting = true
    if _G.C_Timer and _G.C_Timer.After then
        _G.C_Timer.After(0.5, function() waiting = false SI.Run() end)
    else waiting = false SI.Run() end
end
function SI.Any()
    for _, m in ipairs(SI.MACROS) do if Opt(m.key) then return true end end
    return false
end

local EVENTS = { "BAG_UPDATE_DELAYED", "PLAYER_LEVEL_UP", "SKILL_LINES_CHANGED", "PLAYER_ENTERING_WORLD", "GET_ITEM_INFO_RECEIVED" }
local ev = CreateFrame("Frame")
pcall(ev.RegisterEvent, ev, "PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", K.Measured("Automatische Makros", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" and not due then return end
    if SI.Any() then SI.Soon() end
end))
function SI.Apply()
    local on = SI.Any()
    for _, e in ipairs(EVENTS) do pcall(on and ev.RegisterEvent or ev.UnregisterEvent, ev, e) end
    if on then SI.Soon() end
end

local STATE_TEXT = { none = "Dafür liegt gerade nichts in deinen Taschen.", full = "Kein Platz: Alle allgemeinen Makros sind belegt.",
                     failed = "Das Spiel hat das Anlegen abgelehnt." }
function SI.StateText()
    local out = {}
    for _, m in ipairs(SI.MACROS) do
        local s = Opt(m.key) and STATE_TEXT[SI.state[m.key]]
        if s then out[#out + 1] = m.name .. ": " .. s end
    end
    return #out > 0 and table.concat(out, "  ") or nil
end

--------------------------------------------------
-- Seite
--------------------------------------------------
function SI.Pickup(m)
    if K.InCombat() then return false end
    local index = Ask(_G.GetMacroIndexByName, m.name)
    if type(index) ~= "number" or index == 0 or not _G.PickupMacro then return false end
    return (pcall(_G.PickupMacro, index))
end
local function Build(B)
    B:Section("Makros, die sich selbst aktualisieren",
        "WeintCodex legt das Makro an und trägt immer das Beste ein, was du dabeihast. „Aufnehmen“ hängt es an den Mauszeiger – dann auf eine Leiste legen.")
    for _, m in ipairs(SI.MACROS) do
        B:Row({ type = "toggle", label = m.label, key = m.key, feature = true },
              { type = "button", label = "Makro „" .. m.name .. "“", text = "Aufnehmen",
                disabled = function() return not K.Get(KEY, m.key) end,
                onClick = function() SI.Run() SI.Pickup(m) end })
    end
    B:Note(SI.StateText() or "Geändert wird nur außerhalb des Kampfes. Beim Heil- und Manamakro kommt mit dem ersten Druck der Stein, mit dem nächsten der Trank.")
end
SI.BuildPage = Build

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(SI.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    mod.pages[#mod.pages + 1] = { key = "automakros", label = "Automatische Makros", build = Build }
end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or SI.DEFAULTS[sub] ~= nil))) then SI.Apply() end
end)
