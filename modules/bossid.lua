--------------------------------------------------
-- WeintCodex :: Bosse erkennen - eine Stelle fuer alle (1.1.1.0)
--------------------------------------------------
-- Wunsch: "Die Bosserkennung funktioniert immer noch nicht richtig in den
-- Dungeons. Mach das jetzt richtig." Bis hierhin fragten Bosskaempfe,
-- Bossfenster und Plaketten je ihren eigenen Bestand ab, mit Luecken:
--   * ENCOUNTER_START nannte eine Encounter-Nummer, die niemand zuordnete -
--     der Kampf hing dann am Namen, und "Die Sieben" heisst im Kompendium
--     "Truhe der Sieben";
--   * der deutsche Client nennt viele Bosse anders als Beute und Kompendium
--     (Twilight-Lord Kelris, Chefarchitekt ...);
--   * Gegner mit Allerweltsnamen konnten in einer fremden Instanz als Boss
--     gelten; Teile eines Kampfes (die Sieben, Sneed) fehlten.
--
-- Jetzt fragt jeder hier, in dieser Reihenfolge - die erste Antwort gilt:
--   1. Encounter-Nummer (ENCOUNTER_START)      data/boss_ids_nf.lua, data/boss_ids_logs.lua, gelernt
--   2. NPC-Nummer aus dem GUID (sprachfrei)    data/boss_ids_nf.lua,
--                                              data/boss_npcs*.lua
--   3. Name, nur in einer Instanz und nur unter den Bossen DIESER Instanz
--      (Instanznummer -> Dungeon, data/boss_ids_nf.lua); ist die Instanz
--      unbekannt, nur ein Name, der genau einen Boss meint.
-- Gelernt wird nur, was beide Seiten sagen: ein Kampf, der ueber Nummer
-- oder Namen einem Boss zugeordnet ist UND eine Encounter-Nummer hat, die
-- der Bestand nicht kennt (SavedData.bossEnc). Nie geraten.
--
-- Eintrag: { dungeon, boss, de, en, npc, part } - part = weiterer Gegner
-- desselben Kampfes (zaehlt fuer den Boss, ist aber nicht er selbst).
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.BossID = {}
local BID = WeintCodex.BossID

local function Plain(v)
    if type(v) == "nil" then return nil end
    local isv = _G.issecretvalue
    if isv and isv(v) then return nil end
    return v
end

-- 1.1.2.0: Schlachtzuege. Seit dem Start (09.12.2026) fuehrt data/raids.lua
-- je Boss NPC- und Encounter-Nummer, je Schlachtzug die Instanznummer
-- (gesammelt, `community`). Ein Raidboss ist ein Eintrag wie ein Dungeonboss:
-- `dungeon` = Kennung des Schlachtzugs, dazu `raid = true`.
local raidIdx
local function Raids()
    if raidIdx then return raidIdx end
    raidIdx = { npc = {}, enc = {}, inst = {}, name = {} }
    local RD = WeintCodex.RaidData
    for _, r in ipairs(RD and RD.All and RD.All() or {}) do
        if type(r.instance) == "number" then raidIdx.inst[r.instance] = { [r.id] = true } end
        for _, b in ipairs(r.bosses or {}) do
            local e = { r.id, b.id, b.name }
            if type(b.npc) == "number" then raidIdx.npc[b.npc] = e end
            -- Kaempfe aus mehreren Gegnern ohne Hauptgegner (1.1.11.3)
            for _, p in ipairs(type(b.parts) == "table" and b.parts or {}) do
                if type(p) == "number" then raidIdx.npc[p] = e end
            end
            if type(b.encounter) == "number" then raidIdx.enc[b.encounter] = e end
            raidIdx.name[r.id .. "/" .. b.id] = b.name
        end
    end
    return raidIdx
end
function BID.IsRaid(dungeon)
    if type(dungeon) ~= "string" then return false end
    for _, set in pairs(Raids().inst) do if set[dungeon] then return true end end
    return false
end

-- Name zum Vergleich: klein, ohne Satzzeichen und Leerraum, ohne Artikel.
local UPPER = { ["Ä"] = "ä", ["Ö"] = "ö", ["Ü"] = "ü" }
function BID.Norm(s)
    if type(s) ~= "string" or s == "" then return nil end
    s = s:gsub("\195[\132\150\156]", UPPER):lower()
    s = s:gsub("^the ", ""):gsub("^der ", ""):gsub("^die ", ""):gsub("^das ", "")
    s = s:gsub("[%s%p]", "")
    return s ~= "" and s or nil
end

-- Deutscher Name eines Bosses (wie im Client), sonst der des Bestands.
local deOf
function BID.DeName(dungeon, boss)
    if not deOf then
        deOf = {}
        local ids = WeintCodex.BossIds
        for npc, e in pairs(ids and ids.NPC or {}) do
            local n = ids.NAME_DE and ids.NAME_DE[npc]
            local k = e[1] .. "/" .. e[2]
            if n and not e[3] and not deOf[k] then deOf[k] = n end
        end
        -- Beute nennt bei Kaempfen aus mehreren Gegnern einen davon ("Grizzle")
        -- oder die Truhe ("Truhe der Sieben") - dort der Name des Kompendiums.
        for npc, e in pairs(WeintCodex.BossNpcs or {}) do
            local k = e[1] .. "/" .. e[2]
            local p = ids and ids.NPC and ids.NPC[npc]
            if not deOf[k] and not (p and p[3]) then deOf[k] = e[5] or e[3] or e[4] end
        end
        for _, list in ipairs({ _G.WeintCodex_Dungeons or {}, _G.WeintCodex_ClassicDungeons or {} }) do
            for _, d in ipairs(list) do
                for _, b in ipairs(type(d.bosses) == "table" and d.bosses or {}) do
                    local k = tostring(d.id) .. "/" .. tostring(b.id)
                    if not deOf[k] and type(b.name) == "string" then deOf[k] = b.name end
                end
            end
        end
    end
    local k = (dungeon or "") .. "/" .. (boss or "")
    return deOf[k] or Raids().name[k]
end

local function Entry(dungeon, boss, npc, part)
    local B = WeintCodex.BossNpcs
    local main = npc and B and B[npc]
    local en = main and main[2] == boss and main[4] or nil
    local raid = BID.IsRaid(dungeon) or nil
    if raid and not en then en = Raids().name[dungeon .. "/" .. boss] end
    return { dungeon = dungeon, boss = boss, de = BID.DeName(dungeon, boss), en = en, npc = npc,
             part = part and true or nil, raid = raid }
end

-- 2. NPC-Nummer -> Eintrag. Die Clienttabellen (boss_ids_nf) vor der Beute.
function BID.Npc(npc)
    if type(npc) ~= "number" then return nil end
    local ids = WeintCodex.BossIds
    local e = ids and ids.NPC and ids.NPC[npc]
    if e then return Entry(e[1], e[2], npc, e[3]) end
    e = Raids().npc[npc]
    if e then return Entry(e[1], e[2], npc) end
    e = WeintCodex.BossNpcs and WeintCodex.BossNpcs[npc]
    if e then return Entry(e[1], e[2], npc, false) end
    e = WeintCodex.BossNpcParts and WeintCodex.BossNpcParts[npc]
    if e then return Entry(e[1], e[2], npc, true) end
    -- Neue Dungeons: { Dungeon, englischer Name } -> ueber den Namen in diesem Dungeon.
    e = WeintCodex.ForeverBossNpcs and WeintCodex.ForeverBossNpcs[npc]
    if e then
        local hit = BID.FromName(e[2], { [e[1]] = true })
        if hit then hit.npc = npc return hit end
    end
    return nil
end

function BID.NpcOf(unit)
    local g = _G.UnitGUID and Plain(_G.UnitGUID(unit))
    if type(g) ~= "string" then return nil, nil end
    local kind, npc = g:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
    if kind ~= "Creature" and kind ~= "Vehicle" then return nil, g end
    return tonumber(npc), g
end

-- 1. Encounter-Nummer -> Eintrag (Bestand, sonst gelernt).
function BID.Encounter(id)
    id = Plain(id)
    if type(id) ~= "number" then return nil end
    local ids = WeintCodex.BossIds
    local e = ids and ids.ENCOUNTER and ids.ENCOUNTER[id]
    if e then return Entry(e[1], e[2]) end
    -- 1.1.3.0: Nummern aus Kampfaufzeichnungen (erzeugt, nur wo der Bestand schweigt).
    local logs = WeintCodex.BossIdsLogs
    e = type(logs) == "table" and type(logs.ENCOUNTER) == "table" and logs.ENCOUNTER[id]
    if e then return Entry(e[1], e[2]) end
    e = Raids().enc[id]
    if e then return Entry(e[1], e[2]) end
    local sd = WeintCodex.SavedData
    local l = type(sd) == "table" and type(sd.bossEnc) == "table" and sd.bossEnc[id]
    if type(l) == "string" then
        local d, b = l:match("^([%w_]+)/([%w_]+)$")
        if d then return Entry(d, b) end
    end
    return nil
end

-- Gelerntes: nur Nummern, die der Bestand nicht kennt, nur mit Boss.
function BID.Learn(id, e)
    id = Plain(id)
    if type(id) ~= "number" or type(e) ~= "table" or not e.dungeon or not e.boss then return false end
    local ids = WeintCodex.BossIds
    if ids and ids.ENCOUNTER and ids.ENCOUNTER[id] then return false end
    local logs = WeintCodex.BossIdsLogs
    if type(logs) == "table" and type(logs.ENCOUNTER) == "table" and logs.ENCOUNTER[id] then return false end
    if Raids().enc[id] then return false end
    local sd = WeintCodex.SavedData
    if type(sd) ~= "table" then return false end
    sd.bossEnc = type(sd.bossEnc) == "table" and sd.bossEnc or {}
    sd.bossEnc[id] = e.dungeon .. "/" .. e.boss
    return true
end

-- Instanz -> Dungeons des Codex (nil: draussen oder unbekannt), dazu die
-- Instanznummer. Je Nummer dieselbe Menge (keine Tabelle je Aufruf).
local hereSets = {}
function BID.InstanceID()
    if not _G.GetInstanceInfo then return nil end
    -- Ohne Tabelle je Aufruf (Plaketten fragen oft).
    local ok, _, _, _, _, _, _, _, id = pcall(_G.GetInstanceInfo)
    id = ok and Plain(id) or nil
    return type(id) == "number" and id or nil
end
function BID.Here()
    local id = BID.InstanceID()
    local ids = WeintCodex.BossIds
    local list = id and ids and ids.INSTANCE and ids.INSTANCE[id]
    if not list then
        if id and Raids().inst[id] then return Raids().inst[id], id end
        return nil, id
    end
    if not hereSets[id] then
        local set = {}
        for _, d in ipairs(list) do set[d] = true end
        hereSets[id] = set
    end
    return hereSets[id], id
end

function BID.InInstance()
    if not _G.IsInInstance then return false end
    local ok, inside = pcall(_G.IsInInstance)
    return ok and Plain(inside) == true
end

-- Namen aller Bosse: Norm(Name) -> { Eintrag, ... } (je Boss einmal).
local byName
local function AddName(n, dungeon, boss, part)
    local k = BID.Norm(n)
    if not k or not dungeon or not boss then return end
    byName[k] = byName[k] or {}
    for _, e in ipairs(byName[k]) do
        if e[1] == dungeon and e[2] == boss then
            if not part then e[3] = nil end
            return
        end
    end
    byName[k][#byName[k] + 1] = { dungeon, boss, part and true or nil }
end
function BID.Names()
    if byName then return byName end
    byName = {}
    local ids = WeintCodex.BossIds
    for npc, e in pairs(ids and ids.NPC or {}) do
        AddName(ids.NAME_DE and ids.NAME_DE[npc], e[1], e[2], e[3])
    end
    for _, e in pairs(WeintCodex.BossNpcs or {}) do
        AddName(e[3], e[1], e[2]) AddName(e[4], e[1], e[2]) AddName(e[5], e[1], e[2])
    end
    for _, e in pairs(WeintCodex.BossNpcParts or {}) do AddName(e[3], e[1], e[2], true) end
    for _, list in ipairs({ _G.WeintCodex_Dungeons or {}, _G.WeintCodex_ClassicDungeons or {} }) do
        for _, d in ipairs(list) do
            for _, b in ipairs(type(d.bosses) == "table" and d.bosses or {}) do
                AddName(b.name, d.id, b.id) AddName(b.nameAlt, d.id, b.id) AddName(b.alt, d.id, b.id)
            end
        end
    end
    -- Schlachtzuege: deutsch, englisch, Sammlungen und Beta (`was`).
    local RD = WeintCodex.RaidData
    for _, r in ipairs(RD and RD.All and RD.All() or {}) do
        for _, b in ipairs(r.bosses or {}) do AddName(b.name, r.id, b.id) AddName(b.en, r.id, b.id) AddName(b.alt, r.id, b.id) AddName(b.was, r.id, b.id) end
    end
    return byName
end

-- 3. Name -> Eintrag. `where` = Menge von Dungeons (nil: BID.Here()). Ohne
-- bekannte Instanz nur ein Name, der genau einen Boss meint.
function BID.FromName(name, where)
    local k = BID.Norm(Plain(name))
    local list = k and BID.Names()[k]
    if not list then return nil end
    where = where or BID.Here()
    local hit
    for _, e in ipairs(list) do
        if not where or where[e[1]] then
            if hit then return nil end   -- zwei Bosse, ein Name: nicht raten
            hit = e
        end
    end
    return hit and Entry(hit[1], hit[2], nil, hit[3]) or nil
end

-- Einheit -> Eintrag, GUID. Nummer zuerst; Name nur in einer Instanz.
function BID.FromUnit(unit)
    if type(unit) ~= "string" or not (_G.UnitExists and Plain(_G.UnitExists(unit))) then return nil end
    local npc, guid = BID.NpcOf(unit)
    local e = BID.Npc(npc)
    if e then return e, guid end
    -- Spieler und Begleiter sind nie Bosse.
    if _G.UnitIsPlayer and Plain(_G.UnitIsPlayer(unit)) then return nil, guid end
    -- Bossrahmen gibt es nur in Bosskaempfen - dort zaehlt der Name auch so.
    if not BID.InInstance() and not unit:match("^boss[1-5]$") then return nil, guid end
    e = BID.FromName(_G.UnitName and _G.UnitName(unit))
    if e and npc then e.npc = npc end
    return e, guid
end

-- Was der Client ueber eine Einheit offen sagt - fuer /wcui bosse. In
-- Instanzen gibt er Name und GUID der Gegner oft geheim heraus (gemessen
-- 1.0.17.6 bei Targorr); dann bleibt nur die Encounter-Nummer.
function BID.Probe(unit)
    local r = { unit = unit }
    r.exists = _G.UnitExists and Plain(_G.UnitExists(unit)) and true or false
    if not r.exists then return r end
    local g = _G.UnitGUID and _G.UnitGUID(unit)
    r.guid = (type(g) == "nil" and "keine") or (Plain(g) and "offen") or "geheim"
    local n = _G.UnitName and _G.UnitName(unit)
    r.name = (type(n) == "nil" and "keiner") or (Plain(n) and "offen") or "geheim"
    r.npc = (BID.NpcOf(unit))
    r.level = _G.UnitLevel and Plain(_G.UnitLevel(unit))
    r.class = _G.UnitClassification and Plain(_G.UnitClassification(unit))
    if _G.UnitIsBossMob then
        local ok, v = pcall(_G.UnitIsBossMob, unit)
        r.bossMob = ok and Plain(v)
    end
    local e = BID.FromUnit(unit)
    r.entry = e
    r.how = e and ((e.npc and BID.Npc(e.npc)) and "Nummer" or "Name") or nil
    return r
end

-- Fuer /wcui prüfen und Tests: wie viel der Bestand kennt.
function BID.Counts()
    local ids = WeintCodex.BossIds or {}
    local n, e, i = 0, 0, 0
    for _ in pairs(ids.NPC or {}) do n = n + 1 end
    for _ in pairs(ids.ENCOUNTER or {}) do e = e + 1 end
    local logs = WeintCodex.BossIdsLogs
    for _ in pairs(type(logs) == "table" and logs.ENCOUNTER or {}) do e = e + 1 end
    for _ in pairs(ids.INSTANCE or {}) do i = i + 1 end
    return n, e, i
end
