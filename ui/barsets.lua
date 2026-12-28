--------------------------------------------------
-- WeintCodex :: Komfort - Leistenbelegung sichern (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): die Belegung der Aktionsleisten unter einem Namen
-- sichern und zurueckholen - etwa nach dem Umskillen. Je Charakter in
-- SavedData.barSets. Zauber, Gegenstaende, Makros (ueber den Namen) und
-- Ausruestungssets; was WeintCodex nicht kennt (Reittier, Begleiter ...),
-- merkt es sich als "nicht anfassen" - der Platz bleibt, wie er ist.
--
-- Zuruecklegen nur ausserhalb des Kampfes und nur auf Klick, mit den
-- Funktionen, mit denen auch das Zauberbuch Zauber auf die Leiste legt.
-- Was du inzwischen nicht mehr kannst oder hast, bleibt weg und wird genannt.
-- Vor jedem Zuruecklegen sichert WeintCodex den Stand davor ("Vor dem
-- letzten Laden") - ein falscher Klick ist damit nie verloren.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIBarSets = {}

local BS = WeintCodex.UIBarSets
local K = WeintCodex.UIKit
local KEY = "comfort"

BS.SLOTS = 180
BS.MAX = 8
BS.UNDO = "Vor dem letzten Laden"

local function Ask(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, a, b, c = pcall(f, ...)
    if not ok then return nil end
    return K.Plain(a), K.Plain(b), K.Plain(c)
end
local function Say(t) print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. t) end

function BS.Store(create)
    local sd, IV = WeintCodex.SavedData, WeintCodex.UIInventory
    local me = IV and IV.Me and IV.Me()
    if type(sd) ~= "table" or not me then return nil end
    if type(sd.barSets) ~= "table" then
        if not create then return nil end
        sd.barSets = {}
    end
    if create then sd.barSets[me] = sd.barSets[me] or {} end
    return sd.barSets[me]
end

-- Was liegt auf dem Platz? "s:Zauber", "i:Gegenstand", "m:Makroname",
-- "e:Set", "?" (kennt WeintCodex nicht) oder nil (leer).
function BS.Read(slot)
    local kind, id = Ask(_G.GetActionInfo, slot)
    if kind == nil then return nil end
    if kind == "macro" then
        local name = Ask(_G.GetActionText, slot)
        return type(name) == "string" and name ~= "" and ("m:" .. name) or "?"
    end
    if kind == "spell" and type(id) == "number" then return "s:" .. id end
    if kind == "item" and type(id) == "number" then return "i:" .. id end
    if kind == "equipmentset" and type(id) == "string" then return "e:" .. id end
    return "?"
end
function BS.Scan()
    local out, n = {}, 0
    for slot = 1, BS.SLOTS do
        out[slot] = BS.Read(slot) or false
        if out[slot] then n = n + 1 end
    end
    return out, n
end
-- Gespeichert wird nur, was belegt ist: Text "platz=wert" je Zeile waere
-- schwer zu lesen, eine Tabelle je Platz reicht.
local function Pack(scan)
    local t = {}
    for slot = 1, BS.SLOTS do if scan[slot] then t[slot] = scan[slot] end end
    return t
end

function BS.Names()
    local out = {}
    for name in pairs(BS.Store(false) or {}) do if name ~= BS.UNDO then out[#out + 1] = name end end
    table.sort(out)
    return out
end
function BS.Save(name)
    name = type(name) == "string" and name:gsub("|", ""):gsub("^%s+", ""):gsub("%s+$", "") or ""
    if name == "" then return false, "Bitte einen Namen eingeben." end
    if name == BS.UNDO then return false, "Diesen Namen nutzt WeintCodex selbst." end
    local s = BS.Store(true)
    if not s then return false, "WeintCodex erkennt diesen Charakter gerade nicht." end
    if not s[name] and #BS.Names() >= BS.MAX then return false, "Mehr als " .. BS.MAX .. " Belegungen gehen nicht – lösch eine alte." end
    local scan, n = BS.Scan()
    if n == 0 then return false, "Deine Leisten sind leer – nichts gesichert." end
    s[name] = { at = _G.time and _G.time() or 0, n = n, slots = Pack(scan) }
    return true, n .. " Plätze als „" .. name .. "“ gesichert."
end
function BS.Remove(name)
    local s = BS.Store(false)
    if s then s[name] = nil end
end

-- Auf den Mauszeiger nehmen; true, wenn dort etwas liegt.
local function Pick(v)
    local kind, id = v:match("^(%a):(.*)$")
    local n = tonumber(id)
    if kind == "s" then
        local cs = _G.C_Spell
        local known = _G.IsPlayerSpell or _G.IsSpellKnown
        if known and Ask(known, n) == false then return false end
        pcall(cs and cs.PickupSpell or _G.PickupSpell, n)
    elseif kind == "i" then
        local ci = _G.C_Item
        pcall(ci and ci.PickupItem or _G.PickupItem, n)
    elseif kind == "m" then
        local index = Ask(_G.GetMacroIndexByName, id)
        if type(index) ~= "number" or index == 0 then return false end
        pcall(_G.PickupMacro, index)
    elseif kind == "e" then
        local es = _G.C_EquipmentSet
        local set = es and Ask(es.GetEquipmentSetID, id)
        if type(set) ~= "number" then return false end
        pcall(es.PickupEquipmentSet, set)
    end
    if type(_G.GetCursorInfo) ~= "function" then return true end
    return Ask(_G.GetCursorInfo) ~= nil
end

-- { changed, missing } oder nil + Grund.
function BS.Load(name)
    if K.InCombat() then return nil, "Im Kampf lassen sich Leisten nicht ändern." end
    if not (_G.PlaceAction and _G.PickupAction and _G.ClearCursor and _G.GetActionInfo) then
        return nil, "Das Spiel lässt WeintCodex die Leisten nicht ändern."
    end
    local s = BS.Store(true)
    local set = s and s[name]
    if type(set) ~= "table" or type(set.slots) ~= "table" then return nil, "Diese Belegung gibt es nicht." end
    local before, n = BS.Scan()
    local want = set.slots
    if name ~= BS.UNDO then s[BS.UNDO] = { at = _G.time and _G.time() or 0, n = n, slots = Pack(before) } end
    local r = { changed = 0, missing = 0 }
    _G.ClearCursor()
    for slot = 1, BS.SLOTS do
        local now, to = before[slot] or nil, want[slot]
        if now ~= to and now ~= "?" and to ~= "?" then
            if to == nil then
                pcall(_G.PickupAction, slot)
                r.changed = r.changed + 1
            elseif Pick(to) then
                pcall(_G.PlaceAction, slot)
                r.changed = r.changed + 1
            else
                r.missing = r.missing + 1
            end
            _G.ClearCursor()
        end
    end
    return r
end
function BS.LoadText(name)
    local r, why = BS.Load(name)
    if not r then return why end
    if r.changed == 0 and r.missing == 0 then return "Deine Leisten sind schon so belegt." end
    return "„" .. name .. "“ geladen: " .. r.changed .. (r.changed == 1 and " Platz" or " Plätze") .. " geändert"
        .. (r.missing > 0 and (", " .. r.missing .. " übersprungen (nicht gelernt, nicht dabei oder Makro gelöscht)") or "") .. "."
end

--------------------------------------------------
-- Abschnitt auf der Seite "Automatische Makros & Leisten"
--------------------------------------------------
local draft = ""
local function Rebuild() local O = WeintCodex.UIOptions if O and O.Rebuild then O.Rebuild() end end
function BS.Section(B)
    B:Section("Leistenbelegung sichern", "Für diesen Charakter: alles, was auf deinen Aktionsleisten liegt, unter einem Namen. Praktisch vor dem Umskillen.")
    B:Row({ type = "input", label = "Name", get = function() return draft end, set = function(v) draft = v end },
          { type = "button", label = " ", text = "Belegung sichern",
            onClick = function()
                local ok, text = BS.Save(draft)
                Say(text)
                if ok then draft = "" Rebuild() end
            end })
    local list = BS.Names()
    for _, name in ipairs(list) do
        B:Row({ type = "button", label = WeintCodex.Truncate(name, 40), text = "Laden", feature = true,
                onClick = function() Say(BS.LoadText(name)) Rebuild() end },
              { type = "button", label = " ", text = "Löschen", onClick = function() BS.Remove(name) Rebuild() end })
    end
    local s = BS.Store(false)
    if s and s[BS.UNDO] then
        B:Row({ type = "button", label = "Stand vor dem letzten Laden", text = "Zurückholen",
                onClick = function() Say(BS.LoadText(BS.UNDO)) end }, { type = "empty" })
    end
end
local mod = K.Module(KEY)
if mod then mod.pages[#mod.pages + 1] = { key = "belegung", label = "Leistenbelegung", build = BS.Section } end
