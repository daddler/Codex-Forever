--------------------------------------------------
-- WeintCodex :: Komfort - Seite "Weniger Klicks" (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12: "ALLE Sachen, die die anderen Addons auch haben").
-- Verhalten wie in anderen Addons ueblich, eigener Code. Alles ab Werk aus.
--   BESCHWOERUNG   annehmen (CONFIRM_SUMMON) - im Kampf erst danach, solange
--                  die Frage des Spiels noch steht.
--   WIEDERBELEBUNG aus der eigenen Gruppe annehmen; ist der Wirkende noch im
--                  Kampf, bleibt die Frage stehen (er soll dich nicht in den
--                  Wipe holen).
--   FREILASSEN     im Schlachtfeld gleich beim Tod - nie mit Seelenstein
--                  oder Reinkarnation (HasSoulstone / GetSortedSelfResurrect).
--   EINLADUNGEN    von Freunden und der Gilde annehmen; Fremde ablehnen.
--   SEELENBINDUNG  beim Pluendern bestaetigen (nur allein: in der Gruppe
--                  koennte es Beute eines anderen sein).
--   QUESTFORTSCHRITT in den Gruppenchat. Das ist eine Chatnachricht, die der
--                  Spieler einschaltet - keine Addon-Nachricht. Nie im
--                  Schlachtzug, nie in der Chatsperre des Spiels.
-- Umschalt halten haelt alles an - wie bei den Quests.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIFewerClicks = {}

local FC = WeintCodex.UIFewerClicks
local K  = WeintCodex.UIKit
local KEY = "comfort"

FC.DEFAULTS = {
    autoSummon = false, autoRes = false, autoRelease = false,
    inviteAccept = false, inviteDecline = false,
    bopConfirm = false,
    questSay = false, questSayDone = true,
}

local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, k) and true or false end
local function P(v) return K.Plain(v) end
local function Yes(f, ...)
    if type(f) ~= "function" then return false end
    local ok, v = pcall(f, ...)
    return ok and K.Bool(P(v), false) or false
end
local function Shift() return Yes(_G.IsShiftKeyDown) end
local function InCombat() return Yes(_G.InCombatLockdown) end
local function Later(sec, fn) if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(sec, fn) else fn() end end
local function HidePopup(which) if _G.StaticPopup_Hide then pcall(_G.StaticPopup_Hide, which) end end
local function Known(name)
    local EV = WeintCodex.UIEveryday
    if type(name) ~= "string" or not EV then return false end
    return (EV.IsFriendName(name) or EV.IsGuildName(name)) and true or false
end

--------------------------------------------------
-- Beschwoerung
--------------------------------------------------
local summonWaits = false
function FC.OnSummon()
    summonWaits = false
    if not Opt("autoSummon") or Shift() then return false end
    if InCombat() then summonWaits = true return false end
    local si = _G.C_SummonInfo
    if not (si and si.ConfirmSummon) then return false end
    -- Abgelaufen oder schon beantwortet: nichts tun.
    if si.GetSummonConfirmTimeLeft then
        local ok, left = pcall(si.GetSummonConfirmTimeLeft)
        left = ok and P(left) or nil
        if type(left) == "number" and left <= 0 then return false end
    end
    pcall(si.ConfirmSummon)
    HidePopup("CONFIRM_SUMMON")
    return true
end

--------------------------------------------------
-- Wiederbelebung
--------------------------------------------------
-- Die Einheit des Wirkenden, nur aus der eigenen Gruppe. nil = fremd/unbekannt.
function FC.GroupUnit(name)
    name = P(name)
    if type(name) ~= "string" then return nil end
    local short = name:match("^[^-]+")
    local raid = Yes(_G.IsInRaid)
    for i = 1, raid and 40 or 4 do
        local u = (raid and "raid" or "party") .. i
        if Yes(_G.UnitExists, u) then
            local n = _G.UnitName and P((_G.UnitName(u)))
            if n and (n == name or n == short) then return u end
        end
    end
    return nil
end
function FC.OnResurrect(name)
    if not Opt("autoRes") or Shift() or not _G.AcceptResurrect then return false end
    local u = FC.GroupUnit(name)
    if not u or Yes(_G.UnitAffectingCombat, u) then return false end
    local wait = 0
    if _G.GetCorpseRecoveryDelay then
        local ok, d = pcall(_G.GetCorpseRecoveryDelay)
        d = ok and P(d) or 0
        wait = type(d) == "number" and d or 0
    end
    local function go()
        if not Yes(_G.UnitIsDeadOrGhost, "player") then return end
        pcall(_G.AcceptResurrect)
        HidePopup("RESURRECT_NO_TIMER") HidePopup("RESURRECT_NO_SICKNESS") HidePopup("RESURRECT")
    end
    if wait > 0 then Later(wait + 0.2, go) else go() end
    return true
end

--------------------------------------------------
-- Freilassen im Schlachtfeld
--------------------------------------------------
-- Kann sich der Spieler selbst wiederbeleben (Seelenstein, Reinkarnation)?
-- Antwortet der Client nicht, gilt: ja - dann laesst WeintCodex nicht frei.
function FC.SelfRes()
    local di = _G.C_DeathInfo
    if di and di.GetSelfResurrectOptions then
        local ok, list = pcall(di.GetSelfResurrectOptions)
        if not ok then return true end
        return type(list) == "table" and #list > 0
    end
    if _G.HasSoulstone then
        local ok, v = pcall(_G.HasSoulstone)
        return not ok or (P(v) and true or false)
    end
    return true
end
function FC.OnDead()
    if not Opt("autoRelease") or Shift() or not _G.RepopMe then return false end
    local ok, inside, kind = pcall(_G.IsInInstance or function() end)
    if not (ok and K.Bool(P(inside), false) and P(kind) == "pvp") then return false end
    if FC.SelfRes() then return false end
    Later(0.5, function()
        if Yes(_G.UnitIsDead, "player") and not Yes(_G.UnitIsGhost, "player") then pcall(_G.RepopMe) end
    end)
    return true
end

--------------------------------------------------
-- Einladungen
--------------------------------------------------
function FC.OnInvite(name)
    name = P(name)
    if type(name) ~= "string" or Shift() then return nil end
    if Known(name) then
        if Opt("inviteAccept") and _G.AcceptGroup and not Yes(_G.IsInGroup) then
            pcall(_G.AcceptGroup)
            -- Das Fenster schliesst sonst mit "abgelehnt".
            local d = _G.StaticPopup_FindVisible and select(2, pcall(_G.StaticPopup_FindVisible, "PARTY_INVITE"))
            if type(d) == "table" then d.inviteAccepted = 1 end
            HidePopup("PARTY_INVITE")
            return "accept"
        end
        return nil
    end
    if Opt("inviteDecline") and _G.DeclineGroup then
        pcall(_G.DeclineGroup)
        HidePopup("PARTY_INVITE")
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Einladung von " .. name .. " abgelehnt.")
        return "decline"
    end
    return nil
end

--------------------------------------------------
-- Seelengebunden beim Aufheben
--------------------------------------------------
function FC.OnBindConfirm(slot)
    slot = P(slot)
    if not Opt("bopConfirm") or Shift() or Yes(_G.IsInGroup) then return false end
    if type(slot) ~= "number" or not _G.ConfirmLootSlot then return false end
    pcall(_G.ConfirmLootSlot, slot)
    HidePopup("LOOT_BIND")
    return true
end

--------------------------------------------------
-- Questfortschritt in die Gruppe
--------------------------------------------------
-- Welche Meldungen des Spiels Fortschritt sind - an ihren Schluesseln, nicht
-- am Text (der ist uebersetzt).
FC.PROGRESS = {
    ERR_QUEST_ADD_KILL_SII = true, ERR_QUEST_ADD_ITEM_SII = true,
    ERR_QUEST_ADD_FOUND_SII = true, ERR_QUEST_ADD_PLAYER_KILL_SII = true,
    ERR_QUEST_OBJECTIVE_COMPLETE_S = true,
}
FC.SAY_GAP = 1.0      -- Sekunden zwischen zwei Zeilen
local lastSaid, lastText = 0, nil
function FC.Finished(key, text)
    if key == "ERR_QUEST_OBJECTIVE_COMPLETE_S" then return true end
    local have, need = text:match("(%d+)%D+(%d+)%D*$")
    return have ~= nil and have == need
end
function FC.OnInfo(kind, text)
    if not Opt("questSay") then return false end
    kind, text = P(kind), P(text)
    if type(text) ~= "string" or type(kind) ~= "number" or not _G.GetGameMessageInfo then return false end
    local ok, key = pcall(_G.GetGameMessageInfo, kind)
    key = ok and P(key) or nil
    if not (key and FC.PROGRESS[key]) then return false end
    if K.Get(KEY, "questSayDone") and not FC.Finished(key, text) then return false end
    if not Yes(_G.IsInGroup) or Yes(_G.IsInRaid) then return false end
    local ci = _G.C_ChatInfo
    if not (ci and ci.SendChatMessage) then return false end
    if ci.InChatMessagingLockdown and Yes(ci.InChatMessagingLockdown) then return false end
    local now = _G.GetTime and _G.GetTime() or 0
    if text == lastText or now - lastSaid < FC.SAY_GAP then return false end
    lastSaid, lastText = now, text
    local home = _G.LE_PARTY_CATEGORY_INSTANCE
    local chan = home and Yes(_G.IsInGroup, home) and "INSTANCE_CHAT" or "PARTY"
    pcall(ci.SendChatMessage, text, chan)
    return true
end

--------------------------------------------------
-- Ereignisse
--------------------------------------------------
local EVENTS = {
    CONFIRM_SUMMON = { "autoSummon" }, PLAYER_REGEN_ENABLED = { "autoSummon" },
    RESURRECT_REQUEST = { "autoRes" }, PLAYER_DEAD = { "autoRelease" },
    PARTY_INVITE_REQUEST = { "inviteAccept", "inviteDecline" },
    LOOT_BIND_CONFIRM = { "bopConfirm" }, UI_INFO_MESSAGE = { "questSay" },
}
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", function(_, event, a, b)
    if event == "CONFIRM_SUMMON" then FC.OnSummon()
    elseif event == "PLAYER_REGEN_ENABLED" then if summonWaits then FC.OnSummon() end
    elseif event == "RESURRECT_REQUEST" then FC.OnResurrect(a)
    elseif event == "PLAYER_DEAD" then FC.OnDead()
    elseif event == "PARTY_INVITE_REQUEST" then FC.OnInvite(a)
    elseif event == "LOOT_BIND_CONFIRM" then FC.OnBindConfirm(a)
    elseif event == "UI_INFO_MESSAGE" then FC.OnInfo(a, b) end
end)
function FC.Apply()
    for name, keys in pairs(EVENTS) do
        local want = false
        for _, k in ipairs(keys) do if Opt(k) then want = true end end
        if want then pcall(ev.RegisterEvent, ev, name) else pcall(ev.UnregisterEvent, ev, name) end
    end
end

--------------------------------------------------
-- Seite
--------------------------------------------------
local function off(k) return function() return not K.Get(KEY, k) end end
local function Build(B)
    B:Section("Annehmen und bestätigen", "Nichts davon ist ab Werk an. Hältst du Umschalt, bleibt jede Frage des Spiels stehen.")
    B:Row({ type = "toggle", label = "Beschwörungen annehmen", key = "autoSummon", feature = true,
            description = "Bist du im Kampf, wartet WeintCodex bis danach." },
          { type = "toggle", label = "Wiederbelebung annehmen", key = "autoRes", feature = true,
            description = "Nur von jemandem aus deiner Gruppe, der selbst nicht mehr kämpft." })
    B:Row({ type = "toggle", label = "Im Schlachtfeld gleich freilassen", key = "autoRelease", feature = true,
            description = "Nicht, wenn du dich selbst wiederbeleben kannst." },
          { type = "toggle", label = "Seelenbindung beim Plündern bestätigen", key = "bopConfirm", feature = true,
            description = "Nur wenn du allein bist – in der Gruppe fragt das Spiel weiter." })
    B:Section("Einladungen in eine Gruppe")
    B:Row({ type = "toggle", label = "Von Freunden und Gilde annehmen", key = "inviteAccept", feature = true },
          { type = "toggle", label = "Von Fremden ablehnen", key = "inviteDecline", feature = true,
            description = "Wen WeintCodex abgelehnt hat, steht im Chat." })
    B:Section("Questfortschritt")
    B:Row({ type = "toggle", label = "Fortschritt in den Gruppenchat", key = "questSay", feature = true,
            description = "Schreibt deinen Questfortschritt in den Gruppenchat – für alle in der Gruppe sichtbar. Nie im Schlachtzug." },
          { type = "toggle", label = "Nur fertige Ziele", key = "questSayDone", disabled = off("questSay") })
end
FC.BuildPage = Build

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(FC.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    mod.pages[#mod.pages + 1] = { key = "klicks", label = "Weniger Klicks", build = Build }
end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or FC.DEFAULTS[sub] ~= nil))) then FC.Apply() end
end)
