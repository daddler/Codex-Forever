--------------------------------------------------
-- WeintCodex :: Dieser Lauf - welche Bosse liegen schon? (1.1.29.0)
--------------------------------------------------
-- Fuer die Dungeonkarte: Haken an Bossen, die in DIESEM Besuch gefallen sind.
-- Gemerkt wird nur, was der Client gesagt hat:
--   * ENCOUNTER_END mit Sieg (Encounter-Nummer oder Name -> modules/bossid.lua),
--   * ein Sieg, den der Bosskampf erkannt hat (ui/bossmod.lua, BM.Finish),
--   * ein Boss als Ziel oder unter der Maus, der tot daliegt.
-- Wer spaeter dazukommt, sieht deshalb nicht jeden gefallenen Boss: fehlt
-- der Haken, heisst das "nicht gesehen", nie "lebt noch".
--
-- Ein Lauf endet, wenn die Instanz eine andere ist: andere Nummer, andere
-- Kennung in der GUID der Gegner (zoneUID), "wurde zurueckgesetzt" im Chat
-- oder laenger als RUN_GAP draussen. Gespeichert je Charakter, damit ein
-- /reload den Lauf nicht vergisst (SavedData.dungeonRun). Nichts wird gesendet.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIDungeonRun = {}

local DR = WeintCodex.UIDungeonRun
local K = WeintCodex.UIKit

DR.RUN_GAP = 1800       -- s draussen: danach ist es ein neuer Lauf

local function Time() return _G.time and _G.time() or 0 end

local function Store()
    local sd = WeintCodex.SavedData
    local char = K.CharKey and K.CharKey()
    if type(sd) ~= "table" or type(char) ~= "string" then return nil end
    sd.dungeonRun = type(sd.dungeonRun) == "table" and sd.dungeonRun or {}
    return sd.dungeonRun, char
end

-- Der laufende Lauf dieser Instanz oder nil.
function DR.Current(inst)
    local s, char = Store()
    local r = s and s[char]
    if type(r) == "table" and r.inst == inst and type(r.killed) == "table" then return r end
    return nil
end

local function Fresh(inst, uid)
    local s, char = Store()
    if not s then return nil end
    s[char] = { inst = inst, uid = uid, at = Time(), seen = Time(), killed = {} }
    return s[char]
end

-- 1.2.0.0: wer mithoeren will (ui/splits.lua) - "kill" oder "run".
local heard = {}
function DR.Listen(fn) heard[#heard + 1] = fn end
local function Tell(...)
    for _, fn in ipairs(heard) do pcall(fn, ...) end
end

local function Changed()
    local DM = WeintCodex.UIDungeonMap
    if DM and DM.view and DM.view:IsShown() and DM.PlacePins then pcall(DM.PlacePins) end
end

-- Beim Betreten (und beim Laden in der Instanz).
function DR.Enter(inst, raid)
    if type(inst) ~= "number" then return nil end
    local r = DR.Current(inst)
    -- Ein Schlachtzug bleibt, bis er zurueckgesetzt wird; ein Dungeon ist nach
    -- einer halben Stunde draussen (dann raeumt das Spiel ihn auf) ein neuer.
    if r and (raid or Time() - (r.seen or r.at or 0) < DR.RUN_GAP) then
        -- Lange draussen gewesen (ui/splits.lua): so lange stand die Uhr.
        local SP = WeintCodex.UISplits
        if r.left and SP and Time() - r.left >= SP.PAUSE_MIN then r.pause = (r.pause or 0) + Time() - r.left end
        r.left = nil
        r.seen = Time()
        return r
    end
    return Fresh(inst)
end
function DR.Leave()
    local s, char = Store()
    local r = s and s[char]
    if type(r) == "table" then r.seen = Time() r.left = r.left or Time() end
end

-- Erster eigener Kampf in der Instanz: ab hier laeuft die Uhr.
function DR.Begin()
    local BID = WeintCodex.BossID
    local r = BID and BID.InstanceID and DR.Current(BID.InstanceID())
    if not r or r.start then return false end
    r.start = Time()
    Tell("run")
    return true
end

-- Kennung der Instanz aus der GUID eines Gegners: eine andere = neuer Lauf.
function DR.SeeUID(inst, uid)
    if type(uid) ~= "string" then return end
    local r = DR.Current(inst)
    if not r then return end
    if r.uid and r.uid ~= uid then
        Fresh(inst, uid)
        Changed()
    else
        r.uid = uid
        r.seen = Time()
    end
end

function DR.Killed(inst, dungeon, boss)
    local r = DR.Current(inst)
    return r ~= nil and type(boss) == "string" and r.killed[tostring(dungeon) .. "/" .. boss] ~= nil
end

function DR.Count(inst)
    local r, n = DR.Current(inst), 0
    for _ in pairs(r and r.killed or {}) do n = n + 1 end
    return n
end

-- seen = true: nur tot gesehen - gefallen ist er irgendwann vorher.
function DR.Mark(e, seen)
    if type(e) ~= "table" or not e.dungeon or not e.boss or e.part then return false end
    local BID = WeintCodex.BossID
    local inst = BID and BID.InstanceID and BID.InstanceID()
    if not (inst and BID.InInstance()) then return false end
    local r = DR.Current(inst) or Fresh(inst)
    if not r then return false end
    local key = e.dungeon .. "/" .. e.boss
    r.seen = Time()
    if r.killed[key] then return false end
    r.killed[key] = Time()
    Changed()
    Tell("kill", inst, r, key, e, not seen)
    return true
end

-- Ein toter Boss im Ziel oder unter der Maus.
function DR.SeeUnit(unit)
    local BID = WeintCodex.BossID
    if not (BID and BID.InInstance and BID.InInstance()) then return false end
    local inst = BID.InstanceID()
    local GT = WeintCodex.UIGroupTools
    local guid = _G.UnitGUID and K.Plain(_G.UnitGUID(unit)) or nil
    if inst and GT and GT.ZoneUID and guid then DR.SeeUID(inst, GT.ZoneUID(guid)) end
    if not (_G.UnitIsDead and K.Bool(_G.UnitIsDead(unit), false)) then return false end
    return DR.Mark(BID.FromUnit(unit), true)
end

local inside = false
function DR.Check()
    local BID = WeintCodex.BossID
    local ok, isIn, kind = pcall(_G.IsInInstance or function() return false end)
    kind = ok and K.Plain(kind) or nil
    local now = ok and K.Bool(isIn, false) and (kind == "party" or kind == "raid") or false
    if now then DR.Enter(BID and BID.InstanceID and BID.InstanceID(), kind == "raid") elseif inside then DR.Leave() end
    inside = now
    Tell("run")
end

-- "%s wurde zurueckgesetzt." -> Muster, einmal gebaut.
local resetPattern
local function IsReset(msg)
    msg = K.Plain(msg)
    if type(msg) ~= "string" then return false end
    if resetPattern == nil then
        local t = _G.INSTANCE_RESET_SUCCESS
        resetPattern = type(t) == "string" and t:find("%s", 1, true)
            and ("^" .. t:gsub("[%(%)%.%+%-%*%?%[%]%^%$]", "%%%0"):gsub("%%s", ".+") .. "$") or false
    end
    return resetPattern and msg:find(resetPattern) ~= nil or false
end
DR.IsReset = IsReset

local ev = CreateFrame("Frame")
DR.events = ev
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ENCOUNTER_END", "PLAYER_TARGET_CHANGED",
                     "UPDATE_MOUSEOVER_UNIT", "CHAT_MSG_SYSTEM", "PLAYER_REGEN_DISABLED", "PLAYER_LOGOUT" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", WeintCodex.Measured("Dungeonlauf", function(_, event, a, b, _, _, success)
    if event == "ENCOUNTER_END" then
        success = K.Plain(success)
        if success == 1 or success == true then
            local BID = WeintCodex.BossID
            if BID then DR.Mark(BID.Encounter(a) or BID.FromName(b)) end
        end
    elseif event == "PLAYER_TARGET_CHANGED" then
        if inside then DR.SeeUnit("target") end
    elseif event == "PLAYER_REGEN_DISABLED" then
        if inside then DR.Begin() end
    elseif event == "PLAYER_LOGOUT" then
        if inside then DR.Leave() end
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        if inside then DR.SeeUnit("mouseover") end
    elseif event == "CHAT_MSG_SYSTEM" then
        if not inside and IsReset(a) then
            local s, char = Store()
            if s then s[char] = nil end
        end
    else
        DR.Check()
    end
end))

-- Sieg, den nur der Bosskampf erkannt hat (Bossrahmen, alte Dungeons).
local BM = WeintCodex.UIBossMod
if BM and type(BM.Finish) == "function" then
    local finish = BM.Finish
    BM.Finish = function(result)
        local e = result == "kill" and BM.fight and BM.fight.codex or nil
        local r = finish(result)
        if e then pcall(DR.Mark, e) end
        return r
    end
end
