--------------------------------------------------
-- WeintCodex :: Erinnerungen - Steine und falsche Ausruestung (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): was in anderen Addons noch erinnert wird und
-- WeintCodex fehlte. Zwei Schalter unter Erinnerungen -> Anzeige:
--   Steine         Hexenmeister ohne Gesundheitsstein, Magier ohne Manastein
--                  - nur, wenn der Zauber dazu gelernt ist, nie im Kampf.
--   Falsche Waffe  Angel in der Hand im Kampf oder in einer Instanz, gar
--                  keine Waffe, und der Auftrag der Argentumdaemmerung in der
--                  Tasche statt angelegt (Stratholme, Scholomance).
-- Alles aus eigenen Taschen und Plaetzen gelesen - kein Buff, keine Vermutung.
-- Antwortet der Client nicht, bleibt die Erinnerung aus.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIReminderExtra = {}

local RX = WeintCodex.UIReminderExtra
local K = WeintCodex.UIKit
local R = WeintCodex.UIReminders
local KEY = "reminders"

-- Zauber zum Herstellen (Lehrerbestand); Gegenstaende: ui/smartitems.lua.
RX.STONE_SPELLS = { 6201, 6202, 5699, 11729, 11730 }
RX.GEM_SPELLS = { 759, 3552, 10053, 10054 }
-- Schmuckstuecke gegen Untote der Argentumdaemmerung und wo sie zaehlen.
RX.COMMISSION = { 12846, 13209, 19812 }
RX.COMMISSION_MAPS = { [329] = true, [289] = true }
RX.POLE_SUB = 20

local function Ask(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    if ok then return K.Plain(v) end
end
local function Count(id)
    return Ask((_G.C_Item and _G.C_Item.GetItemCount) or _G.GetItemCount, id)
end
-- true = etwas davon dabei, false = sicher nichts, nil = der Client schweigt.
local function Have(list)
    for _, id in ipairs(list) do
        local n = Count(id)
        if type(n) ~= "number" then return nil end
        if n > 0 then return id end
    end
    return false
end
local function Icon(id)
    return Ask((_G.C_Item and _G.C_Item.GetItemIconByID) or _G.GetItemIcon, id)
end
local function Class() return _G.UnitClass and K.Plain((select(2, _G.UnitClass("player")))) end

function RX.StoneHit()
    if not K.Get(KEY, "remindStones") then return nil end
    local SI, class = WeintCodex.UISmartItems, Class()
    if not SI then return nil end
    if class == "WARLOCK" and R.LearnedAny(RX.STONE_SPELLS) == true and Have(SI.STONES) == false then
        return { text = "Kein Gesundheitsstein dabei", icon = Icon(5512) }
    elseif class == "MAGE" and R.LearnedAny(RX.GEM_SPELLS) == true and Have(SI.GEMS) == false then
        return { text = "Kein Manastein dabei", icon = Icon(5514) }
    end
end
-- Unterklasse der Waffenhand: Zahl, false (leer) oder nil (unbekannt).
function RX.MainHand()
    local id = Ask(_G.GetInventoryItemID, "player", 16)
    if type(id) ~= "number" then
        -- Leer nur, wenn der Client andere Plaetze nennt (nach dem Einloggen
        -- schweigt er zu allen).
        for _, slot in ipairs({ 5, 7, 8 }) do
            if type(Ask(_G.GetInventoryItemID, "player", slot)) == "number" then return false end
        end
        return nil
    end
    local inst = (_G.C_Item and _G.C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
    if type(inst) ~= "function" then return nil end
    local ok, _, _, _, _, _, class, sub = pcall(inst, id)
    class, sub = ok and K.Plain(class), ok and K.Plain(sub)
    if type(sub) ~= "number" then return nil end
    return class == 2 and sub or -1, id
end
function RX.GearHits(out)
    out = out or {}
    if not K.Get(KEY, "remindGear") then return out end
    local inside, kind = false, nil
    if _G.IsInInstance then
        local ok, a, b = pcall(_G.IsInInstance)
        inside, kind = ok and K.Bool(a, false), ok and K.Plain(b)
    end
    local fighting = K.InCombat()
    local sub, id = RX.MainHand()
    if sub == RX.POLE_SUB and (fighting or (inside and kind ~= "none")) then
        out[#out + 1] = { text = "Du hältst noch die Angel", icon = Icon(id) }
    elseif sub == false and (fighting or inside) then
        out[#out + 1] = { text = "Keine Waffe angelegt" }
    end
    local map = inside and _G.GetInstanceInfo and K.Plain((select(8, _G.GetInstanceInfo())))
    if not fighting and RX.COMMISSION_MAPS[map or 0] then
        local own = Have(RX.COMMISSION)
        if own then
            local worn = false
            for _, slot in ipairs({ 13, 14 }) do
                local t = Ask(_G.GetInventoryItemID, "player", slot)
                for _, c in ipairs(RX.COMMISSION) do if t == c then worn = true end end
            end
            if not worn then
                local name = R.ItemName and R.ItemName(own)
                out[#out + 1] = { text = (name or "Schmuckstück der Argentumdämmerung") .. " nicht angelegt", icon = Icon(own) }
            end
        end
    end
    return out
end
