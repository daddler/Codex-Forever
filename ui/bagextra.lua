--------------------------------------------------
-- WeintCodex :: Komfort - Behaelter oeffnen, "Material fuer" (1.1.46.0)
--------------------------------------------------
-- Zwei Luecken aus Update_29_12, beide ab Werk aus (Seite "Taschen-Helfer").
-- Verhalten wie in anderen Addons ueblich, eigener Code.
--
-- BEHAELTER OEFFNEN: Muscheln, Kisten und Beutel, von denen das Spiel selbst
-- sagt, dass etwas darin ist (`hasLoot` am Taschenplatz - keine Liste von
-- Hand). Benutzen tut immer das, was ein Rechtsklick taete: beim Haendler
-- verkaufen, an der Post anhaengen, in der Bank einlagern. Darum nur, wenn
-- wirklich nichts anderes offen ist, nie im Kampf, eins nach dem anderen und
-- nur mit freien Plaetzen. Liegen bleiben: Verschlossenes (Kisten fuer
-- Schurken), Questgegenstaende, Behaltenes und als Schrott Markiertes.
-- Sperrt das Spiel den Aufruf, schaltet sich die Funktion ab und sagt es.
-- Im Spiel noch nicht gemessen.
--
-- MATERIAL FUER: im Tooltip eines Materials, welche Berufe es brauchen und wie
-- viele Rezepte - bei deinen Berufen, wie viele davon du kannst. "Kannst" nur,
-- wenn dein Berufsfenster schon einmal offen war (PRO.Learned).
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIBagExtra = {}

local BX = WeintCodex.UIBagExtra
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

BX.DEFAULTS = { openBoxes = false, openBoxesFree = 3, usesTip = false }
BX.DELAY = 0.6          -- Ruhe nach jeder Aenderung der Taschen
BX.TRIES = 2            -- so oft wird derselbe Platz versucht
BX.BLOCK_WINDOW = 1
BX.MAX_PROFS = 4

local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, k) and true or false end
local function Num(v) v = K.Plain(v) return type(v) == "number" and v or nil end
local function Say(t) print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. t) end
local function Now() return _G.GetTime and _G.GetTime() or 0 end
-- true/false vom Client; `other`, wenn er nichts sagt.
local function Ask(fn, other, ...)
    if type(fn) ~= "function" then return other end
    local ok, v = pcall(fn, ...)
    if not ok then return other end
    return K.Bool(v, other)
end

--------------------------------------------------
-- Behaelter oeffnen
--------------------------------------------------
BX.WINDOWS = { "MerchantFrame", "MailFrame", "TradeFrame", "AuctionHouseFrame", "BankFrame", "GuildBankFrame",
    "GossipFrame", "QuestFrame", "ClassTrainerFrame", "TaxiFrame", "LootFrame" }
BX.TALKS = { "Merchant", "MailInfo", "TradePartner", "Auctioneer", "Banker", "CharacterBanker", "AccountBanker",
    "GuildBanker", "Gossip", "QuestGiver", "Trainer", "TaxiNode" }

-- Grund, warum gerade nicht geoeffnet wird, oder nil.
function BX.Busy()
    if K.InCombat() then return "Kampf" end
    for _, n in ipairs(BX.WINDOWS) do
        local f = _G[n]
        if type(f) == "table" and f.IsShown and Ask(f.IsShown, true, f) then return n end
    end
    local pim, en = _G.C_PlayerInteractionManager, _G.Enum and _G.Enum.PlayerInteractionType
    if pim and pim.IsInteractingWithNpcOfType and type(en) == "table" then
        for _, n in ipairs(BX.TALKS) do
            if en[n] and Ask(pim.IsInteractingWithNpcOfType, false, en[n]) then return n end
        end
    end
    if Ask(_G.UnitIsDeadOrGhost, false, "player") then return "tot" end
    if Ask(_G.UnitOnTaxi, false, "player") then return "Flug" end
    if Ask(_G.IsStealthed, false) then return "getarnt" end
    if Ask(_G.SpellIsTargeting, false) then return "Zauber" end
    if _G.GetCursorInfo and _G.GetCursorInfo() then return "Mauszeiger" end
    for _, fn in ipairs({ "UnitCastingInfo", "UnitChannelInfo" }) do
        if type(_G[fn]) == "function" and type((_G[fn]("player"))) ~= "nil" then return "Zauber" end
    end
    local n = _G.GetNumLootItems and Num(_G.GetNumLootItems())
    if n and n > 0 then return "Beute" end
    return nil
end

-- Verschlossen? true, wenn der Tooltip des Platzes es sagt - oder der Client
-- gar nichts sagt: dann bleibt die Kiste lieber liegen.
function BX.Locked(bag, slot)
    local ti = _G.C_TooltipInfo
    if ti and ti.GetBagItem and type(_G.LOCKED) == "string" then
        local ok, d = pcall(ti.GetBagItem, bag, slot)
        if ok and type(d) == "table" and type(d.lines) == "table" then
            for _, l in ipairs(d.lines) do
                if K.Plain(l.leftText) == _G.LOCKED then return true end
            end
            return false
        end
    end
    return true
end

function BX.FreeSlots()
    local cc, n = _G.C_Container, 0
    if not (cc and cc.GetContainerNumFreeSlots) then return 0 end
    for bag = 0, (_G.NUM_BAG_SLOTS or 4) do
        local ok, free, family = pcall(cc.GetContainerNumFreeSlots, bag)
        if ok and (Num(family) or 0) == 0 then n = n + (Num(free) or 0) end
    end
    return n
end

local tries = {}
BX.tries = tries
function BX.Next()
    local cc = _G.C_Container
    if not (cc and cc.GetContainerNumSlots and cc.GetContainerItemInfo) then return nil end
    local BM, BT = WeintCodex.UIBagMarks, WeintCodex.UIBagTriage
    for bag = 0, (_G.NUM_BAG_SLOTS or 4) do
        for slot = 1, (Num(cc.GetContainerNumSlots(bag)) or 0) do
            local info = cc.GetContainerItemInfo(bag, slot)
            local id = type(info) == "table" and Num(info.itemID)
            if id and K.Bool(info.hasLoot, false) and not K.Bool(info.isLocked, true)
                and (tries[id] or 0) < BX.TRIES
                and not (BM and BM.Mark(id)) and not (BT and BT.IsKept and BT.IsKept(id)) then
                local quest = false
                if cc.GetContainerItemQuestInfo then
                    local ok, q = pcall(cc.GetContainerItemQuestInfo, bag, slot)
                    quest = ok and type(q) == "table" and (K.Bool(q.isQuestItem, false) or Num(q.questID) ~= nil)
                end
                if not quest and not BX.Locked(bag, slot) then return bag, slot, id, info.hyperlink end
            end
        end
    end
    return nil
end

local usedAt, pending = -100, false
local counts = {}
local function CountOf(id)
    local fn = (_G.C_Item and _G.C_Item.GetItemCount) or _G.GetItemCount
    local ok, n = pcall(fn or type, id)
    return ok and Num(n) or nil
end
function BX.Step()
    pending = false
    if not Opt("openBoxes") or BX.stopped or BX.Busy() then return false end
    if BX.FreeSlots() < math.max(1, K.Get(KEY, "openBoxesFree") or 3) then return false end
    local bag, slot, id = BX.Next()
    if not bag then return false end
    -- Zaehlt je Gegenstand und wird geleert, sobald sich die Zahl aendert:
    -- eine Kiste, die nicht aufgeht, wird nicht ewig versucht.
    tries[id] = (tries[id] or 0) + 1
    counts[id] = CountOf(id)
    usedAt = Now()
    pcall(_G.C_Container.UseContainerItem, bag, slot)
    return true
end
function BX.Queue()
    if pending or not Opt("openBoxes") or BX.stopped then return end
    pending = true
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(BX.DELAY, BX.Step) else pending = false end
end
function BX.OnBlocked(addon)
    if K.Plain(addon) ~= "WeintCodex" or Now() - usedAt > BX.BLOCK_WINDOW then return false end
    BX.stopped = true
    Say("Das Spiel lässt WeintCodex keine Behälter öffnen – die Funktion ist für diese Sitzung aus.")
    return true
end

local function Forget()
    for id in pairs(tries) do
        if CountOf(id) ~= counts[id] then tries[id], counts[id] = nil, nil end
    end
end

BX.EVENTS = { "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED", "LOOT_CLOSED", "PLAYER_INTERACTION_MANAGER_FRAME_HIDE",
    "TRADE_CLOSED", "UPDATE_STEALTH", "PLAYER_UNGHOST", "PLAYER_CONTROL_GAINED", "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN" }
local ev = CreateFrame("Frame")
BX.events = ev
ev:SetScript("OnEvent", K.Measured("Behälter öffnen", function(_, event, addon)
    if event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then BX.OnBlocked(addon) return end
    if event == "BAG_UPDATE_DELAYED" then Forget() end
    BX.Queue()
end))

--------------------------------------------------
-- "Material fuer"
--------------------------------------------------
local byReagent
local function Index()
    if byReagent then return byReagent end
    byReagent = {}
    local PRO, P = WeintCodex.Professions, WeintCodex.ProfessionData
    for _, p in ipairs(PRO and P and P.PROFS or {}) do
        for _, r in ipairs(PRO.Recipes(p.key)) do
            for _, e in ipairs(r.reagents) do
                local t = byReagent[e[1]]
                if not t then t = {} byReagent[e[1]] = t end
                t[#t + 1] = r
            end
        end
    end
    return byReagent
end
-- { { key, name, n, known = Zahl|nil, mine } … }, deine Berufe zuerst.
function BX.Uses(id)
    local PRO = WeintCodex.Professions
    local rs = PRO and Index()[id]
    if not rs then return nil end
    local skills, answered = PRO.Skills()
    local m = PRO.Memory()
    local out, at = {}, {}
    for _, r in ipairs(rs) do
        local e = at[r.key]
        if not e then
            e = { key = r.key, name = PRO.ProfName(r.key), n = 0, mine = answered and skills[r.key] and true or false }
            at[r.key] = e
            out[#out + 1] = e
        end
        e.n = e.n + 1
        if e.mine then
            local l = PRO.Learned(r, m)
            if l == nil then e.unsure = true elseif l then e.known = (e.known or 0) + 1 end
        end
    end
    table.sort(out, function(a, b)
        if a.mine ~= b.mine then return a.mine end
        if a.n ~= b.n then return a.n > b.n end
        return a.name < b.name
    end)
    return out
end
function BX.UsesLines(id)
    local us = BX.Uses(id)
    if not us then return nil end
    local lines, rest = {}, {}
    for _, e in ipairs(us) do
        local n = e.n .. (e.n == 1 and " Rezept" or " Rezepte")
        if e.mine then
            local how = e.unsure and (e.known and (", mindestens " .. e.known .. " gelernt") or "") or (", " .. (e.known or 0) .. " gelernt")
            lines[#lines + 1] = "Material für " .. e.name .. ": " .. n .. how
        elseif #rest < BX.MAX_PROFS then
            rest[#rest + 1] = e.name .. " (" .. e.n .. ")"
        end
    end
    if #rest > 0 then lines[#lines + 1] = (#lines > 0 and "Auch für " or "Material für ") .. table.concat(rest, ", ") end
    return lines
end
local function OnItem(tt, data)
    if not Opt("usesTip") then return end
    if tt ~= _G.GameTooltip and tt ~= _G.ItemRefTooltip then return end
    if tt.IsForbidden and tt:IsForbidden() then return end
    local AP = WeintCodex.UIAuctionPrices
    local id
    if AP and AP.ItemIdOf then id = AP.ItemIdOf(tt, data) else id = type(data) == "table" and K.Plain(data.id) or nil end
    local lines = type(id) == "number" and BX.UsesLines(id)
    if not lines then return end
    local m = C.textMuted
    for _, l in ipairs(lines) do tt:AddLine(l, m[1], m[2], m[3], true) end
end
BX.OnItem = OnItem
local hooked
local function Hook()
    if hooked then return end
    hooked = true
    local tdp, e = _G.TooltipDataProcessor, _G.Enum and _G.Enum.TooltipDataType
    if tdp and tdp.AddTooltipPostCall and e and e.Item then
        pcall(tdp.AddTooltipPostCall, e.Item, K.Measured("Material für", OnItem))
    end
end

--------------------------------------------------
-- Start und Zeilen
--------------------------------------------------
function BX.Apply()
    local on = Opt("openBoxes")
    for _, e in ipairs(BX.EVENTS) do pcall(on and ev.RegisterEvent or ev.UnregisterEvent, ev, e) end
    if on then BX.Queue() end
    if Opt("usesTip") then Hook() end
end
function BX.BuildRows(B)
    B:Section("Weniger Handgriffe")
    B:Row({ type = "toggle", label = "Behälter von selbst öffnen", key = "openBoxes", feature = true,
            description = "Muscheln, Kisten und Beutel in deinen Taschen, eins nach dem anderen – nie im Kampf und nie, solange ein Fenster wie Händler, Post oder Bank offen ist. Verschlossenes, Behaltenes und Questgegenstände bleiben zu." },
          { type = "slider", label = "Freie Plätze behalten", key = "openBoxesFree", min = 1, max = 20, step = 1,
            disabled = function() return not K.Get(KEY, "openBoxes") end })
    B:Row({ type = "toggle", label = "„Material für“ im Tooltip", key = "usesTip", feature = true,
            description = "Welche Berufe ein Material brauchen und wie viele Rezepte davon du schon kannst." }, { type = "empty" })
end
local mod = K.Module(KEY)
if mod then for k, v in pairs(BX.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or BX.DEFAULTS[sub] ~= nil))) then
        if sub == "openBoxes" then BX.stopped = nil end
        BX.Apply()
    end
end)
WeintCodex.Hold("ui/bagextra.lua", function() return { tries = tries, byReagent = byReagent or {} } end)
