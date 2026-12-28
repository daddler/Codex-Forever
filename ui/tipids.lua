--------------------------------------------------
-- WeintCodex :: Komfort - Nummern im Tooltip, erfuellte Wuensche (1.1.39.0)
--------------------------------------------------
-- Zwei kleine Wuensche aus Update_28_12, beide ab Werk aus (Seite "Bequem"):
--
-- NUMMERN IM TOOLTIP: Gegenstand, Zauber und NPC mit ihrer Nummer - fuer
-- Fehlermeldungen und eigene Erinnerungen. "/wcui nummer" zeigt die zuletzt
-- gesehene zum Kopieren. Geheime Werte (12.x) bleiben weg.
--
-- ERFUELLTE WUENSCHE: liegt ein Gegenstand der Wunschliste (Seite "Beute")
-- neu in der Tasche oder ist angelegt, nimmt WeintCodex ihn herunter und sagt
-- es. Neu heisst: vorher hattest du ihn nicht - was du dir auf die Liste
-- setzt, obwohl du es schon hast, bleibt stehen.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UITipIds = {}

local TI = WeintCodex.UITipIds
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

TI.DEFAULTS = { tipIDs = false, wishDone = false }
TI.LABEL = { item = "Gegenstand", spell = "Zauber", npc = "NPC" }
local last = {}

local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, k) and true or false end

function TI.NpcOf(guid)
    guid = K.Plain(guid)
    if type(guid) ~= "string" then return nil end
    local kind, id = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
    if kind == "Creature" or kind == "Vehicle" or kind == "Pet" then return tonumber(id) end
end
function TI.Add(tt, kind, id)
    if not Opt("tipIDs") or type(tt) ~= "table" or not tt.AddLine or type(id) ~= "number" then return false end
    if tt.IsForbidden and tt:IsForbidden() then return false end
    last.kind, last.id = kind, id
    local m = C.textMuted
    tt:AddLine(TI.LABEL[kind] .. " " .. id, m[1], m[2], m[3])
    return true
end
function TI.LastLines()
    if not last.id then return { "Noch keine Nummer gesehen – fahr mit der Maus über einen Gegenstand, Zauber oder NPC." } end
    return { TI.LABEL[last.kind] .. " " .. last.id }
end

--------------------------------------------------
-- Wunschliste
--------------------------------------------------
local owned = {}
TI.owned = owned
function TI.CheckWishes(quiet)
    local LB = WeintCodex.LootBook
    local count = (_G.C_Item and _G.C_Item.GetItemCount) or _G.GetItemCount
    if not (LB and LB.Store and count) then return 0 end
    local got
    for id in pairs(LB.Store().wish) do
        if type(id) == "number" then
            local ok, n = pcall(count, id)
            n = ok and K.Plain(n)
            if type(n) == "number" then
                if n > 0 and owned[id] == false and not quiet then
                    got = got or {}
                    got[#got + 1] = id
                end
                owned[id] = n > 0
            end
        end
    end
    for _, id in ipairs(got or {}) do
        if LB.IsWished(id) then
            LB.ToggleWish(id)
            local info = (_G.C_Item and _G.C_Item.GetItemInfo) or _G.GetItemInfo
            local ok, _, link = pcall(info or type, id)
            link = ok and K.Plain(link)
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Wunsch erfüllt: "
                .. (type(link) == "string" and link or ("Gegenstand " .. id)) .. " – von der Wunschliste genommen.")
        end
    end
    return got and #got or 0
end

--------------------------------------------------
-- Start
--------------------------------------------------
local hooked
local function Hook()
    if hooked then return end
    hooked = true
    local tdp, e = _G.TooltipDataProcessor, _G.Enum and _G.Enum.TooltipDataType
    if not (tdp and tdp.AddTooltipPostCall and e) then return end
    if e.Item then pcall(tdp.AddTooltipPostCall, e.Item, K.Measured("Nummern im Tooltip", function(tt, d) TI.Add(tt, "item", type(d) == "table" and K.Plain(d.id) or nil) end)) end
    if e.Spell then pcall(tdp.AddTooltipPostCall, e.Spell, K.Measured("Nummern im Tooltip", function(tt, d) TI.Add(tt, "spell", type(d) == "table" and K.Plain(d.id) or nil) end)) end
    if e.Unit then pcall(tdp.AddTooltipPostCall, e.Unit, K.Measured("Nummern im Tooltip", function(tt, d) TI.Add(tt, "npc", type(d) == "table" and TI.NpcOf(d.guid) or nil) end)) end
end
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", K.Measured("Erfüllte Wünsche", function(_, event)
    TI.CheckWishes(event == "PLAYER_ENTERING_WORLD")
end))
function TI.Apply()
    if Opt("tipIDs") then Hook() end
    local on = Opt("wishDone")
    for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED" }) do
        pcall(on and ev.RegisterEvent or ev.UnregisterEvent, ev, e)
    end
    if on then TI.CheckWishes(true) end
end
function TI.BuildRows(B)
    B:Row({ type = "toggle", label = "Nummern im Tooltip", key = "tipIDs", feature = true,
            description = "Nummer von Gegenstand, Zauber und NPC. /wcui nummer zeigt die letzte zum Kopieren." },
          { type = "toggle", label = "Erfüllte Wünsche abhaken", key = "wishDone", feature = true,
            description = "Bekommst du einen Gegenstand deiner Wunschliste (Seite „Beute“), nimmt WeintCodex ihn herunter und sagt es dir." })
end
local mod = K.Module(KEY)
if mod then for k, v in pairs(TI.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or TI.DEFAULTS[sub] ~= nil))) then TI.Apply() end
end)
WeintCodex.Hold("ui/tipids.lua", function() return { owned = owned, last = last } end)
