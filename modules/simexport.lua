--------------------------------------------------
-- WeintCodex :: Sim-Anfrage fuer die Companion (1.1.18.0, Phase 1)
--------------------------------------------------
-- Wunsch des Besitzers ("geschlossener Kreislauf"): die Companion laesst
-- mit der angelegten Ausruestung einen Sim laufen (wowsims/forever, MIT),
-- gibt das Ergebnis an das Addon zurueck, und Codex zeigt danach je Platz,
-- welcher Gegenstand besser ist. Diese Datei ist der erste Schritt: sie
-- legt fest, WAS die Companion rechnen soll - sie rechnet nichts.
--
-- Weg: KEINE Nachricht in der Warteschlange (modules/companion.lua). Die
-- Companion 1.0.11 reicht unbekannte Nachrichtenarten an den Bot weiter,
-- und CompanionAtLeast kann Forever-Versionen nicht unterscheiden. Die
-- Anfrage steht deshalb in WeintCodex_SavedData.sim[Name-Realm]; die
-- Companion liest sie aus der Datei wie den Bestand (core/lua_reader.py
-- dort, wertet nichts aus). Nichts davon verlaesst den Rechner Richtung
-- Bot oder Netz. Vertrag: ../Companion-Forever/docs/sim-bridge.md.
--
-- Rueckweg: data/companion_sim.lua, geschrieben nur von der Companion (wie
-- data/companion_live.lua; WoW schreibt sie nie zurueck). Im
-- Auslieferungsstand leer. Steht dort eine Tabelle WeintCodex_CompanionSim,
-- kann die Companion rechnen - erst DANN fragt Codex den Spieler. Vorher
-- waere es eine Frage nach etwas, das noch nichts tut.
--
-- Nur auf Stufe 60: der Sim kennt keine andere Stufe (CharacterLevel = 60
-- fest in wowsims). Beim ZWEITEN Einloggen auf 60 fragt Codex einmal, ob
-- der Spieler das will; ab Werk aus. Schalter je Charakter in den
-- Einstellungen (Zugriff & Daten), Stand mit /wc sim.
--
-- unknown != leer: ein Platz, fuer den der Client eine Gegenstandsnummer
-- nennt, aber (noch) keinen Link, ist "unbekannt", nie "leer". Talente,
-- die der Client nicht beantwortet, sind nil, nie eine leere Tabelle.
--------------------------------------------------

WeintCodex.SimExport = {}
local SE = WeintCodex.SimExport

SE.VERSION = 1          -- Fassung des Vertrags (sim-bridge.md)
SE.LEVEL = 60           -- die einzige Stufe, die der Sim rechnet
SE.ASK_AT_LOGIN = 2     -- beim wievielten Einloggen auf 60 gefragt wird
SE.DEBOUNCE = 2         -- Sekunden nach dem letzten Wechsel
SE.PRINTS = 20          -- gemerkte Fingerabdruecke (Talente je Anfrage)

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end
local function Now() return (_G.time and _G.time()) or 0 end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if not ok then return nil end
    return a, b, c
end
local function SD()
    local sd = WeintCodex.SavedData
    return type(sd) == "table" and sd or nil
end

function SE.CharKey()
    local n = Plain(Call(_G.UnitName, "player"))
    if type(n) ~= "string" or n == "" then return nil end
    local r = WeintCodex.RealmName and WeintCodex.RealmName() or nil
    return n .. "-" .. (type(r) == "string" and r or "")
end

function SE.Level()
    local l = Plain(Call(_G.UnitLevel, "player"))
    return type(l) == "number" and l or nil
end

-- Der Speicher dieses Charakters (nil, wenn SavedData fehlt - nie eine
-- frische Ersatztabelle, die beim Abmelden verloren ginge).
function SE.Memory(create)
    local sd, who = SD(), SE.CharKey()
    if not (sd and who) then return nil end
    if create then
        sd.sim = sd.sim or {}
        sd.sim[who] = sd.sim[who] or {}
    end
    return sd.sim and sd.sim[who] or nil
end

-- true / false / nil (noch nicht entschieden).
function SE.Enabled()
    local m = SE.Memory(false)
    if not m then return nil end
    return m.enabled
end

-- Einschalten erst ab Stufe SE.LEVEL (unbekannte Stufe zaehlt nicht);
-- ausschalten immer. Die Stufe steht auch ohne Anfrage im Eintrag, damit
-- die Companion einen abgelehnten 60er als 60er zeigt (ihre Seite ist
-- erst ab 60 nutzbar).
function SE.SetEnabled(on)
    local lvl = SE.Level()
    if on and (type(lvl) ~= "number" or lvl < SE.LEVEL) then return false end
    local m = SE.Memory(true)
    if not m then return false end
    m.enabled = on and true or false
    if type(lvl) == "number" then m.level = lvl end
    if on then SE.Capture("schalter") else m.request, m.due, m.stock = nil, nil, nil end
    return true
end

--------------------------------------------------
-- Was die Companion braucht
--------------------------------------------------

-- "item:19019:1900:0:0:0:0:0:..." aus einem Link - genau so, wie ihn der
-- Client nennt (Verzauberung Feld 3, Zufallssuffix Feld 8, Bonusliste
-- dahinter). Ausgelegt wird er erst in der Companion.
function SE.ItemString(link)
    link = Plain(link)
    if type(link) ~= "string" then return nil end
    return link:match("item:[%-%d:]*")
end

-- 1.1.22.0: was das Spiel selbst ueber einen angelegten Gegenstand sagt -
-- fuer die Charakteransicht der Companion, die sonst nur englische Namen
-- aus wowsims haette. { n = Name, q = Qualitaet, l = Gegenstandsstufe,
-- e = Text der Verzauberung }; was der Client nicht beantwortet, fehlt
-- (nie 0, nie ein geratener Name).
function SE.LinkInfo(link)
    link = Plain(link)
    if type(link) ~= "string" then return nil end
    local out = {}
    local name = link:match("|h%[(.-)%]|h") or link:match("%[(.-)%]")
    if type(name) == "string" and name ~= "" then out.n = name end
    local ci = _G.C_Item
    -- Call() reicht nur drei Werte durch; die Stufe ist der vierte.
    local quality, baseLevel
    if type(_G.GetItemInfo) == "function" then
        local ok, _, _, q, l = pcall(_G.GetItemInfo, link)
        if ok then quality, baseLevel = Plain(q), Plain(l) end
    end
    if type(quality) ~= "number" and ci and ci.GetItemQualityByID then
        quality = Plain(Call(ci.GetItemQualityByID, link))
    end
    if type(quality) == "number" and quality >= 0 then out.q = quality end
    local level = Plain(Call((ci and ci.GetDetailedItemLevelInfo) or _G.GetDetailedItemLevelInfo, link))
    if type(level) ~= "number" or level <= 0 then level = baseLevel end
    if type(level) == "number" and level > 0 then out.l = level end
    -- 1.1.49.0: wohin das Teil gehoert ("INVTYPE_FINGER"), wie der Client es nennt.
    local loc = SE.EquipLoc(link)
    if loc and loc ~= "" then out.loc = loc end
    return next(out) and out or nil
end

-- "INVTYPE_..." / "" (nicht anlegbar) / nil (der Client sagt nichts).
function SE.EquipLoc(link)
    local fn = (_G.C_Item and _G.C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
    if type(fn) ~= "function" then return nil end
    local ok, _, _, _, loc = pcall(fn, link)
    loc = ok and Plain(loc) or nil
    if type(loc) ~= "string" then return nil end
    return loc == "INVTYPE_NON_EQUIP_IGNORE" and "" or loc
end

-- Angelegt: dazu der Text der Verzauberung.
function SE.ItemInfo(slotId, link)
    local out = SE.LinkInfo(link)
    if not out then return nil end
    local EN = WeintCodex.UIEnchants
    if EN and EN.EnchantText then
        local ok, text = pcall(EN.EnchantText, slotId)
        text = ok and Plain(text) or nil
        if type(text) == "string" and text ~= "" then out.e = text end
    end
    return out
end

--------------------------------------------------
-- 1.1.49.0: was in Taschen und Bank liegt
--------------------------------------------------
-- Wunsch: "verschiedene Teile im Inventar anklicken und durchsimmen ... wie
-- bei Raidbots". Angeklickt und gerechnet wird in der Companion; der
-- Bestand (ui/inventory.lua) kennt aber nur Nummern - ohne Verzauberung
-- und ohne Zufallswerte ("des Affen") laesst sich nichts rechnen. Also
-- liegen die anlegbaren Teile hier mit vollem Itemstring:
--   stock = { v = 1, at, dual, bags = { Teil, ... }, bank = { ... }, bankAt }
--   Teil  = { i = Itemstring, n, q, l, loc, c = Anzahl (fehlt = 1),
--             no = true (der Client sagt: nicht benutzbar) }
-- bank fehlt = die Bank war nie offen (nicht "leer"). Neben der Anfrage,
-- nicht darin: beim Ausloggen antwortet der Client nicht mehr, und ein
-- neues Teil in der Tasche macht keinen Sim veraltet.

SE.STOCK_VERSION = 1
SE.STOCK_MAX = 150        -- Teile je Ort
SE.STOCK_DELAY = 3        -- Sekunden nach der letzten Aenderung
SE.STOCK_BANK_DELAY = 0.5 -- bei offener Bank: sie ist oft gleich wieder zu

-- Was im Sim keinen Platz hat.
local NOT_GEAR = { INVTYPE_BAG = true, INVTYPE_QUIVER = true, INVTYPE_TABARD = true, INVTYPE_BODY = true,
                   INVTYPE_AMMO = true, INVTYPE_PROFESSION_TOOL = true, INVTYPE_PROFESSION_GEAR = true }
local known = {}          -- Link -> Teil (ohne Anzahl), solange die Sitzung laeuft

local function Piece(link)
    local str = SE.ItemString(link)
    if not str then return nil end
    local have = known[str]
    if have ~= nil then return have or nil end
    local loc = SE.EquipLoc(link)
    -- Ohne Antwort des Clients nicht raten - und auch nicht merken.
    if loc == nil then return nil end
    if loc == "" or NOT_GEAR[loc] then
        known[str] = false
        return nil
    end
    local info = SE.LinkInfo(link) or {}
    local out = { i = str, n = info.n, q = info.q, l = info.l, loc = loc }
    local cp = _G.C_PlayerInfo
    local id = tonumber(str:match("^item:(%d+)"))
    if cp and cp.CanUseItem and id then
        if Plain(Call(cp.CanUseItem, id)) == false then out.no = true end
    end
    if out.n and out.q and out.l then known[str] = out end
    return out
end

-- Liste der Teile in diesen Taschen; nil, wenn der Client nicht antwortet.
function SE.ReadGear(bags)
    local cc = _G.C_Container
    if not (cc and cc.GetContainerNumSlots and cc.GetContainerItemInfo) then return nil end
    local list, at, answered = {}, {}, false
    for _, bag in ipairs(bags) do
        local n = Plain(Call(cc.GetContainerNumSlots, bag))
        n = type(n) == "number" and n or 0
        if n > 0 then answered = true end
        for slot = 1, n do
            local info = Call(cc.GetContainerItemInfo, bag, slot)
            local p = type(info) == "table" and Piece(Plain(info.hyperlink)) or nil
            if p then
                local have = at[p.i]
                if have then
                    have.c = (have.c or 1) + 1
                elseif #list < SE.STOCK_MAX then
                    have = { i = p.i, n = p.n, q = p.q, l = p.l, loc = p.loc, no = p.no }
                    at[p.i] = have
                    list[#list + 1] = have
                end
            end
        end
    end
    return answered and list or nil
end

function SE.ScanStock()
    if SE.Enabled() ~= true then return false end
    local lvl = SE.Level()
    if type(lvl) ~= "number" or lvl < SE.LEVEL then return false end
    local m, IV = SE.Memory(true), WeintCodex.UIInventory
    if not (m and IV and IV.BagList) then return false end
    local bags = SE.ReadGear(IV.BagList())
    if not bags then return false end
    local old = type(m.stock) == "table" and m.stock or {}
    local dual = Plain(Call(_G.CanDualWield))
    m.stock = { v = SE.STOCK_VERSION, at = Now(), bags = bags, bank = old.bank, bankAt = old.bankAt }
    if type(dual) == "boolean" then m.stock.dual = dual end
    if SE.bankOpen then
        local bank = SE.ReadGear(IV.BankList())
        if bank then m.stock.bank, m.stock.bankAt = bank, Now() end
    end
    return true
end

local stockQueued, stockDirty = false, false
function SE.StockSoon()
    if SE.Enabled() ~= true then return end
    stockDirty = true
    local K = WeintCodex.UIKit
    if stockQueued or (K and K.InCombat and K.InCombat()) then return end
    local function run()
        stockQueued = false
        if K and K.InCombat and K.InCombat() then return end   -- PLAYER_REGEN_ENABLED holt es nach
        stockDirty = false
        SE.ScanStock()
    end
    local t = _G.C_Timer
    if t and t.After then
        stockQueued = true
        t.After(SE.bankOpen and SE.STOCK_BANK_DELAY or SE.STOCK_DELAY, run)
    else
        run()
    end
end

-- gear = { [Platzname] = Itemstring }, empty / unknown = { Platzname, ... },
-- info = { [Platzname] = SE.ItemInfo(...) }.
-- Die Plaetze nennt der Client (GetInventorySlotInfo ueber
-- Charakter.EquipSlots), nicht eine Liste hier.
function SE.Gear()
    local C = WeintCodex.Charakter
    local slots = C and C.EquipSlots and C.EquipSlots() or {}
    local gear, empty, unknown, info = {}, {}, {}, {}
    local idFn, linkFn = _G.GetInventoryItemID, _G.GetInventoryItemLink
    if #slots == 0 or type(idFn) ~= "function" or type(linkFn) ~= "function" then
        return nil
    end
    for _, s in ipairs(slots) do
        local id = Plain(Call(idFn, "player", s.id))
        local link = Call(linkFn, "player", s.id)
        local str = SE.ItemString(link)
        if str then
            gear[s.key] = str
            info[s.key] = SE.ItemInfo(s.id, link)
        elseif type(id) == "number" then
            unknown[#unknown + 1] = s.key
        else
            empty[#empty + 1] = s.key
        end
    end
    return gear, empty, unknown, info
end

-- { [definitionID] = Rang } aus dem aktiven Talentbaum (C_Traits), nil
-- wenn der Client nicht antwortet. Die Companion legt die Nummern auf die
-- Talentbaeume von wowsims (dort "definitionId").
function SE.Talents()
    local ct, tr = _G.C_ClassTalents, _G.C_Traits
    if not (ct and tr and ct.GetActiveConfigID and tr.GetConfigInfo and tr.GetTreeNodes
            and tr.GetNodeInfo and tr.GetEntryInfo) then return nil end
    local cfg = Plain(Call(ct.GetActiveConfigID))
    if type(cfg) ~= "number" then return nil end
    local info = Call(tr.GetConfigInfo, cfg)
    if type(info) ~= "table" or type(info.treeIDs) ~= "table" then return nil end
    local out, answered = {}, false
    for _, tree in ipairs(info.treeIDs) do
        local nodes = Call(tr.GetTreeNodes, tree)
        if type(nodes) == "table" then answered = true end
        for _, node in ipairs(type(nodes) == "table" and nodes or {}) do
            local ni = Call(tr.GetNodeInfo, cfg, node)
            local rank = type(ni) == "table" and Plain(ni.activeRank) or nil
            if type(rank) ~= "number" and type(ni) == "table" then rank = Plain(ni.ranksPurchased) end
            if type(rank) == "number" and rank > 0 then
                local entry = ni.activeEntry and Plain(ni.activeEntry.entryID)
                if type(entry) == "number" then
                    local ei = Call(tr.GetEntryInfo, cfg, entry)
                    local def = type(ei) == "table" and Plain(ei.definitionID) or nil
                    if type(def) == "number" then out[def] = rank end
                end
            end
        end
    end
    if not answered then return nil end
    return out
end

-- 1.1.22.0: Name und Beschreibung aller Talente der Klasse, wie das Spiel
-- sie nennt - fuer die Talentansicht der Companion (dort sonst englisch aus
-- wowsims). { [definitionID] = { n = Name, d = Beschreibung } }; nur was der
-- Client beantwortet. Einmal je Sitzung gelesen: die Klasse wechselt nicht.
local talentInfo

local function TalentText(tr, cs, entry, def)
    local d
    if tr.GetTraitDescription then
        d = Plain(Call(tr.GetTraitDescription, entry, 1))
    end
    if (type(d) ~= "string" or d == "") and type(def) == "table" and cs and cs.GetSpellDescription then
        local sid = Plain(def.spellID)
        if type(sid) == "number" then d = Plain(Call(cs.GetSpellDescription, sid)) end
    end
    return type(d) == "string" and d ~= "" and d or nil
end

function SE.TalentInfo()
    if talentInfo then return talentInfo end
    local ct, tr, cs = _G.C_ClassTalents, _G.C_Traits, _G.C_Spell
    if not (ct and tr and ct.GetActiveConfigID and tr.GetConfigInfo and tr.GetTreeNodes
            and tr.GetNodeInfo and tr.GetEntryInfo and tr.GetDefinitionInfo) then return nil end
    local cfg = Plain(Call(ct.GetActiveConfigID))
    if type(cfg) ~= "number" then return nil end
    local info = Call(tr.GetConfigInfo, cfg)
    if type(info) ~= "table" or type(info.treeIDs) ~= "table" then return nil end
    local out = {}
    for _, tree in ipairs(info.treeIDs) do
        local nodes = Call(tr.GetTreeNodes, tree)
        for _, node in ipairs(type(nodes) == "table" and nodes or {}) do
            local ni = Call(tr.GetNodeInfo, cfg, node)
            for _, eid in ipairs(type(ni) == "table" and type(ni.entryIDs) == "table" and ni.entryIDs or {}) do
                eid = Plain(eid)
                local ei = type(eid) == "number" and Call(tr.GetEntryInfo, cfg, eid) or nil
                local defID = type(ei) == "table" and Plain(ei.definitionID) or nil
                if type(defID) == "number" and not out[defID] then
                    local def = Call(tr.GetDefinitionInfo, defID)
                    local name = type(def) == "table" and Plain(def.overrideName) or nil
                    if (type(name) ~= "string" or name == "") and type(def) == "table" then
                        local sid = Plain(def.spellID)
                        if type(sid) == "number" and cs and cs.GetSpellName then name = Plain(Call(cs.GetSpellName, sid)) end
                    end
                    local rec = {
                        n = type(name) == "string" and name ~= "" and name or nil,
                        d = TalentText(tr, cs, eid, def),
                    }
                    if rec.n or rec.d then out[defID] = rec end
                end
            end
        end
    end
    if not next(out) then return nil end
    talentInfo = out
    return out
end

function SE.Professions()
    local PRO = WeintCodex.Professions
    if not (PRO and PRO.Skills) then return nil end
    local ok, skills, answered = pcall(PRO.Skills)
    if not ok or not answered then return nil end
    return skills
end

--------------------------------------------------
-- 1.1.23.0: Begleiter, Munition und Koecher des Jaegers
--------------------------------------------------
-- Spieler (Dezember 2026, Jaeger mit Tier und ohne „Einsamer Wolf“): die
-- Vorlage von wowsims rechnete ohne Tier - der Sim war deutlich zu
-- niedrig. Die Companion setzt deshalb, was hier steht, in die Vorlage:
--   pet   = { f = Familie (englischer Schluessel aus data/beasts.lua),
--             n = Name der Familie, wie der Client ihn nennt,
--             away = true, wenn gerade keines draussen ist (dann das
--             zuletzt gesehene) } - nil: nie eines gesehen (unbekannt).
--   ammo  = Gegenstandsnummer im Munitionsplatz (Platz 0), false = leer,
--           nil = der Client antwortet nicht.
--   quiver = Gegenstandsnummer des angelegten Koechers/Munitionsbeutels,
--           false = keiner angelegt, nil = der Client antwortet nicht.
-- Nur fuer Jaeger: nur dort kennt wowsims diese Angaben.
SE.AMMO_SLOT = 0
SE.QUIVER_CLASS = 11            -- Gegenstandsklasse „Köcher“ (auch Munitionsbeutel)

local function FamilyKey(name)
    local D = WeintCodex.BeastData
    if type(name) ~= "string" or name == "" or not (D and D.F) then return nil end
    for _, f in ipairs(D.F) do
        if f[1] == name or f[2] == name then return f[1] end
    end
    return nil
end

-- Die Familie des Tieres, das gerade draussen ist; merkt sie sich je
-- Charakter. nil, wenn keines draussen ist oder der Client sie nicht nennt.
-- Eine Familie, die data/beasts.lua nicht kennt, kommt nur mit Namen (ohne
-- `f`) - die Companion sagt dann, dass sie sie nicht rechnen kann.
function SE.PetNow()
    if Plain(Call(_G.UnitExists, "pet")) ~= true then return nil end
    local name = Plain(Call(_G.UnitCreatureFamily, "pet"))
    if type(name) ~= "string" or name == "" then return nil end
    local rec = { f = FamilyKey(name), n = name }
    local m = SE.Memory(true)
    if m then m.pet = { f = rec.f, n = rec.n } end
    return rec
end

function SE.Pet()
    local now = SE.PetNow()
    if now then return now end
    local m = SE.Memory(false)
    local was = m and type(m.pet) == "table" and m.pet or nil
    if was and (type(was.f) == "string" or type(was.n) == "string") then
        return { f = type(was.f) == "string" and was.f or nil, n = type(was.n) == "string" and was.n or nil, away = true }
    end
    return nil
end

function SE.Ammo()
    if type(_G.GetInventoryItemID) ~= "function" then return nil end
    local ok, id = pcall(_G.GetInventoryItemID, "player", SE.AMMO_SLOT)
    if not ok then return nil end
    id = Plain(id)
    if type(id) == "number" and id > 0 then return id end
    return false
end

function SE.Quiver()
    local cc, ci = _G.C_Container, _G.C_Item
    local toInv = cc and cc.ContainerIDToInventoryID
    local idFn = _G.GetInventoryItemID
    local instant = (ci and ci.GetItemInfoInstant) or _G.GetItemInfoInstant
    if type(toInv) ~= "function" or type(idFn) ~= "function" or type(instant) ~= "function" then
        return nil
    end
    local answered = false
    for bag = 1, (_G.NUM_BAG_SLOTS or 4) do
        local inv = Plain(Call(toInv, bag))
        if type(inv) == "number" then
            answered = true
            local id = Plain(Call(idFn, "player", inv))
            if type(id) == "number" then
                local ok, _, _, _, _, _, classID = pcall(instant, id)
                if ok and Plain(classID) == SE.QUIVER_CLASS then return id end
            end
        end
    end
    if not answered then return nil end
    return false
end

local function ItemName(id)
    if type(id) ~= "number" then return nil end
    local ci = _G.C_Item
    local n = ci and ci.GetItemNameByID and Plain(Call(ci.GetItemNameByID, id)) or nil
    if type(n) ~= "string" or n == "" then n = Plain(Call(_G.GetItemInfo, id)) end
    return type(n) == "string" and n ~= "" and n or nil
end

-- { pet, ammo, quiver, ammoN, quiverN } fuer Jaeger, sonst nil. Die Namen
-- nur zum Anzeigen, wie der Client sie nennt (sonst fehlen sie).
function SE.Hunter(classFile)
    if classFile ~= "HUNTER" then return nil end
    local ammo, quiver = SE.Ammo(), SE.Quiver()
    return { pet = SE.Pet(), ammo = ammo, quiver = quiver, ammoN = ItemName(ammo), quiverN = ItemName(quiver) }
end

-- Kurzer Fingerabdruck aus Ausruestung und Talenten: aendert er sich,
-- ist ein Ergebnis zu dieser Anfrage veraltet (Phase 3 zeigt das an).
-- 1.1.23.0: beim Jaeger auch Tier, Munition und Koecher (`hunter`) -
-- sie aendern das Ergebnis. Ohne `hunter` bleibt er wie vorher.
function SE.Fingerprint(gear, talents, hunter)
    local parts = {}
    for k, v in pairs(gear or {}) do parts[#parts + 1] = k .. "=" .. v end
    if type(hunter) == "table" then
        local pet = type(hunter.pet) == "table" and (hunter.pet.f or hunter.pet.n) or "-"
        parts[#parts + 1] = "~pet=" .. pet
        parts[#parts + 1] = "~ammo=" .. tostring(hunter.ammo or "-")
        parts[#parts + 1] = "~quiver=" .. tostring(hunter.quiver or "-")
    end
    local defs = {}
    for d, r in pairs(talents or {}) do defs[#defs + 1] = d .. ":" .. r end
    table.sort(parts)
    table.sort(defs)
    local s = table.concat(parts, ";") .. "|" .. table.concat(defs, ";")
    local h = 5381
    for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
    return string.format("%08x", h)
end

function SE.BuildRequest()
    local gear, empty, unknown, info = SE.Gear()
    if not gear then return nil end
    local _, classFile = Call(_G.UnitClass, "player")
    local _, raceFile = Call(_G.UnitRace, "player")
    local faction = Call(_G.UnitFactionGroup, "player")
    local talents = SE.Talents()
    classFile, raceFile, faction = Plain(classFile), Plain(raceFile), Plain(faction)
    local hunter = SE.Hunter(classFile)
    return {
        v = SE.VERSION,
        updated = Now(),
        level = SE.Level(),
        class = type(classFile) == "string" and classFile or nil,
        race = type(raceFile) == "string" and raceFile or nil,
        faction = type(faction) == "string" and faction or nil,
        gear = gear,
        -- 1.1.22.0: Name, Qualitaet, Stufe, Verzauberung - nur zum Anzeigen,
        -- nicht im Fingerabdruck (dieselbe Ausruestung bleibt dieselbe).
        items = next(info or {}) and info or nil,
        empty = empty,
        unknown = unknown,
        talents = talents,
        -- 1.1.22.0: Namen/Beschreibungen aller Talente, nicht im Fingerabdruck.
        talentInfo = SE.TalentInfo(),
        professions = SE.Professions(),
        -- 1.1.23.0: Tier, Munition, Koecher (nur Jaeger), im Fingerabdruck.
        hunter = hunter,
        fingerprint = SE.Fingerprint(gear, talents, hunter),
        -- 1.1.24.0: Abdruck nur der Talente - damit waehlt SR.Result das
        -- Sim-Profil, das zur gerade gelernten Skillung passt.
        tfp = talents and SE.Fingerprint({}, talents) or nil,
        -- Phase 4: Gegenstaende fuer den Bulk-Sim (Taschen, Auktionshaus);
        -- nicht im Fingerabdruck - neue Kandidaten machen das Ergebnis
        -- nicht veraltet. Nur mit Ergebnis und nur fuer Schaden.
        candidates = SE.Candidates(),
    }
end

function SE.Candidates()
    local SR = WeintCodex.SimResults
    if not (SR and SR.Candidates) then return nil end
    local ok, list = pcall(SR.Candidates)
    return ok and list or nil
end

-- Kann die Companion damit rechnen? (Ausruestung und Talente beantwortet.)
function SE.Complete(req)
    return type(req) == "table" and type(req.gear) == "table" and next(req.gear) ~= nil
        and type(req.talents) == "table" or false
end

-- 1.1.32.2 (Bild des Besitzers: "Ich kann mich nicht simmen", Companion:
-- "Die Talente hat der Client nicht genannt. Keine Ausrüstung in der
-- Anfrage."): beim Ausloggen beantwortet der Client Ausruestung und Talente
-- nicht mehr, Stufe und Klasse schon. Das Schreiben beim Abmelden legte
-- diese leere Antwort ueber die gute Anfrage. Keine Antwort ist nie "leer":
-- die letzte vollstaendige Anfrage bleibt stehen.
local function Worse(new, old)
    if not SE.Complete(old) then return false end
    if not SE.Complete(new) then return true end
    -- Baum beantwortet, aber kein einziger Rang: beim Ausloggen ebenso.
    return new.why == "abmelden" and next(new.talents) == nil and next(old.talents) ~= nil
end

-- Schreibt die Anfrage, wenn eingeschaltet und auf Stufe 60. Gibt den
-- Grund zurueck, warum nicht ("aus", "stufe", "client").
function SE.Capture(why)
    if SE.Enabled() ~= true then return false, "aus" end
    local lvl = SE.Level()
    if type(lvl) ~= "number" or lvl < SE.LEVEL then return false, "stufe" end
    local req = SE.BuildRequest()
    if not req then return false, "client" end
    local m = SE.Memory(true)
    if not m then return false, "client" end
    if why ~= "abmelden" then pcall(SE.ScanStock) end
    -- 1.1.24.0: von Hand bereitgelegt (Knopf im Hinweisfenster, /wc sim
    -- bereit) - bleibt stehen, auch wenn beim Abmelden neu geschrieben wird.
    -- Die Companion meldet daran eine Anfrage, die sie schon kennt.
    if type(m.asked) == "number" then req.asked = m.asked end
    req.why = why
    if Worse(req, m.request) then
        SE.kept = (SE.kept or 0) + 1
        return false, "client"
    end
    req.why = nil
    m.request = req
    -- Phase 3: welche Talente zu welchem Fingerabdruck gehoerten. Damit
    -- erkennt modules/simresults.lua neue Talente, ohne dass die Companion
    -- sie zurueckmelden muss. Hoechstens SE.PRINTS Eintraege.
    m.prints = type(m.prints) == "table" and m.prints or {}
    if not m.prints[req.fingerprint] then
        local n = 0
        for _ in pairs(m.prints) do n = n + 1 end
        if n >= SE.PRINTS then m.prints = {} end
        m.prints[req.fingerprint] = SE.Fingerprint({}, req.talents)
    end
    -- 1.1.24.0: ebenso Tier/Munition/Koecher des Jaegers je Fingerabdruck.
    if type(req.hunter) == "table" then
        m.hprints = type(m.hprints) == "table" and m.hprints or {}
        if not m.hprints[req.fingerprint] then
            local n = 0
            for _ in pairs(m.hprints) do n = n + 1 end
            if n >= SE.PRINTS then m.hprints = {} end
            m.hprints[req.fingerprint] = SE.Fingerprint({}, nil, req.hunter)
        end
    end
    SE.lastWhy = why
    -- 1.1.29.0: ob und warum ein neuer Sim faellig ist (modules/simprompt.lua).
    local SP = WeintCodex.SimPrompt
    if SP and SP.UpdateDue then pcall(SP.UpdateDue) end
    return true
end

-- Antwortet der Client (noch) nicht, fragt WeintCodex ein paarmal nach.
SE.RETRY, SE.RETRIES = 5, 5
local pending = false
function SE.Schedule(why, try)
    if pending then return end
    if SE.Enabled() ~= true then return end
    pending = true
    try = try or 0
    local t = _G.C_Timer
    if t and t.After then
        t.After(try > 0 and SE.RETRY or SE.DEBOUNCE, function()
            pending = false
            local ok, reason = SE.Capture(why)
            local m = SE.Memory(false)
            local open = reason == "client" or (ok and not SE.Complete(m and m.request))
            if open and try < SE.RETRIES then SE.Schedule(why, try + 1) end
        end)
    else
        pending = false
        SE.Capture(why)
    end
end

--------------------------------------------------
-- Die Frage beim zweiten Einloggen auf Stufe 60
--------------------------------------------------

-- 1.1.18.0 (Fehlerbericht eines Spielers, Jaeger, Gadgetzan): die Tabelle
-- des Spiels NIE neu zuweisen ("StaticPopupDialogs = StaticPopupDialogs or
-- {}"). Schon dieselbe Tabelle neu zugewiesen verunreinigt die globale
-- Variable; das Spielmenue liest sie bei jedem Escape, und danach blockiert
-- das Spiel SpellStopCasting/SpellStopTargeting (ADDON_ACTION_BLOCKED, 12x).
-- Nur einen eigenen Eintrag hineinschreiben, wie die anderen Dialoge.
local POPUPS = _G.StaticPopupDialogs
if type(POPUPS) == "table" then POPUPS["WEINTCODEX_SIM_OPTIN"] = {
    text = "Du bist auf Stufe 60.\n\nSoll WeintCodex deine angelegte Ausrüstung"
        .. " und Talente für die Companion bereitlegen? Die Companion rechnet daraus"
        .. " einen Sim und zeigt dir danach im Spiel, welcher Gegenstand je Platz"
        .. " besser ist.\n\nDie Daten bleiben auf deinem Rechner. Du kannst das"
        .. " jederzeit unter Einstellungen → Zugriff & Daten ändern.",
    button1 = "Einschalten",
    button2 = "Nein danke",
    OnAccept = function() SE.SetEnabled(true) end,
    OnCancel = function(_, _, reason)
        -- Nur ein Klick entscheidet; Escape oder ein anderes Fenster
        -- darueber laesst die Frage offen - beim naechsten Einloggen wieder.
        if reason == "clicked" then SE.SetEnabled(false) end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
} end

-- Hat eine Companion den Rueckweg angelegt? Nur dann kann sie rechnen.
function SE.CompanionCanSim()
    local cs = _G.WeintCodex_CompanionSim
    return type(cs) == "table" and type(cs.v) == "number"
end

function SE.Ask()
    if SE.Enabled() ~= nil then return false end
    if not SE.CompanionCanSim() then return false end
    -- 1.1.40.0: erst die Anleitung (modules/simguide.lua) - sie erklaert, worum
    -- es geht, und schaltet auf Wunsch ein. Danach fragt das hier wie bisher.
    local SG = WeintCodex.SimGuide
    if SG and (SG.IsShown() or SG.Pending()) then return false end
    if Plain(Call(_G.InCombatLockdown)) == true then return false end
    if type(_G.StaticPopup_Show) ~= "function" or type(POPUPS) ~= "table" then return false end
    _G.StaticPopup_Show("WEINTCODEX_SIM_OPTIN")
    return true
end

-- Zaehlt echte Anmeldungen (kein /reload) auf Stufe 60 und fragt beim
-- zweiten, solange nicht entschieden.
function SE.OnLogin(isInitialLogin)
    local lvl = SE.Level()
    if isInitialLogin and type(lvl) == "number" and lvl >= SE.LEVEL then
        local m = SE.Memory(true)
        if m then
            m.logins60 = (tonumber(m.logins60) or 0) + 1
            if m.enabled == nil and m.logins60 >= SE.ASK_AT_LOGIN then
                local t = _G.C_Timer
                if t and t.After then t.After(12, SE.Ask) else SE.Ask() end
            end
        end
    end
    SE.Schedule("anmeldung")
end

--------------------------------------------------
-- Stand fuer /wc sim und die Einstellungen
--------------------------------------------------

function SE.StatusLines()
    local lines = {}
    local on = SE.Enabled()
    local lvl = SE.Level()
    lines[#lines + 1] = "Sim-Anfrage: " .. (on == true and "an" or on == false and "aus" or "noch nicht entschieden (aus)")
    if type(lvl) == "number" and lvl < SE.LEVEL then
        lines[#lines + 1] = "Erst ab Stufe " .. SE.LEVEL .. " – der Sim rechnet nur diese Stufe."
    end
    if not SE.CompanionCanSim() then
        lines[#lines + 1] = "Deine Companion kann noch keinen Sim rechnen – ab Companion 1.0.12 unter „Sim“."
    end
    local m = SE.Memory(false)
    local r = m and m.request
    if type(r) == "table" then
        local n = 0
        for _ in pairs(r.gear or {}) do n = n + 1 end
        lines[#lines + 1] = string.format("Bereitgelegt: %d Gegenstände, %d leer, %d unbekannt, Talente %s.",
            n, #(r.empty or {}), #(r.unknown or {}), r.talents and "gelesen" or "unbekannt")
        if not SE.Complete(r) then
            lines[#lines + 1] = "Damit kann die Companion noch nicht rechnen – kurz warten, dann neu laden (/reload)."
        end
        if _G.date and type(r.updated) == "number" then
            lines[#lines + 1] = "Stand: " .. _G.date("%d.%m.%Y %H:%M", r.updated)
        end
    elseif on == true then
        lines[#lines + 1] = "Noch nichts bereitgelegt."
    end
    local st = m and m.stock
    if type(st) == "table" and type(st.bags) == "table" then
        lines[#lines + 1] = string.format("Zum Vergleichen in der Companion: %d Teile in den Taschen, %s.", #st.bags,
            type(st.bank) == "table" and (#st.bank .. " in der Bank") or "Bank unbekannt (einmal öffnen)")
    end
    -- 1.1.18.0: was zurueckkam (modules/simresults.lua).
    local SR = WeintCodex.SimResults
    if SR and SR.StatusLines then
        for _, l in ipairs(SR.StatusLines()) do lines[#lines + 1] = l end
    end
    return lines
end

function SE.Print()
    for _, l in ipairs(SE.StatusLines()) do
        print(WeintCodex.AC .. "[WeintCodex]|r " .. l)
    end
end

--------------------------------------------------
-- Ereignisse
--------------------------------------------------

local ev = CreateFrame("Frame")
SE.events = ev
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP",
                     "TRAIT_CONFIG_UPDATED", "ACTIVE_COMBAT_CONFIG_CHANGED", "PLAYER_TALENT_UPDATE",
                     "PLAYER_LOGOUT", "UNIT_PET", "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED",
                     "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
local started = false
ev:SetScript("OnEvent", WeintCodex.Measured("Sim-Anfrage", function(_, event, a)
    if event == "BAG_UPDATE_DELAYED" or event == "PLAYERBANKSLOTS_CHANGED" then
        SE.StockSoon()
    elseif event == "PLAYER_REGEN_ENABLED" then
        if stockDirty then SE.StockSoon() end
    elseif event == "BANKFRAME_OPENED" then
        SE.bankOpen = true
        SE.StockSoon()
    elseif event == "BANKFRAME_CLOSED" then
        -- Beim Schliessen antwortet der Client womoeglich schon mit leeren
        -- Faechern - gelesen wird nur bei offener Bank.
        SE.bankOpen = false
    elseif event == "PLAYER_ENTERING_WORLD" then
        if started then return end
        started = true
        local t = _G.C_Timer
        if t and t.After then t.After(8, function() SE.OnLogin(a) end) else SE.OnLogin(a) end
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        SE.Schedule("ausruestung")
    elseif event == "PLAYER_LEVEL_UP" then
        SE.Schedule("stufe")
    elseif event == "UNIT_PET" then
        -- 1.1.23.0: anderes Tier gerufen - nur beim Jaeger und nur fuer
        -- den Spieler selbst.
        if a ~= "player" then return end
        local _, cf = Call(_G.UnitClass, "player")
        if Plain(cf) == "HUNTER" then SE.Schedule("begleiter") end
    elseif event == "PLAYER_LOGOUT" then
        -- Gespeichert wird erst jetzt: die Kandidaten aus den Taschen von
        -- dieser Sitzung kommen so mit (Phase 4). Sofort, ohne Timer.
        SE.Capture("abmelden")
    else
        SE.Schedule("talente")
    end
end))
