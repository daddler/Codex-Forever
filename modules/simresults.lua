--------------------------------------------------
-- WeintCodex :: Sim-Ergebnis im Spiel (1.1.18.0, Phase 3)
--------------------------------------------------
-- Liest, was die Companion mit wowsims gerechnet hat
-- (data/companion_sim.lua, WeintCodex_CompanionSim), und zeigt es dort,
-- wo der Spieler entscheidet: im Tooltip eines Gegenstands - in den
-- Taschen, bei Questbelohnungen, Beute, im Auktionshaus, in Chatlinks.
-- Vertrag: ../Companion-Forever/docs/sim-bridge.md.
--
-- Woher die Werte eines Gegenstands kommen: NICHT aus dem Client. Welche
-- Schluessel GetItemStats auf Forever liefert, hat niemand gelesen, und
-- Tooltiptexte zu deuten waere Raten. Die Companion schreibt die Werte
-- aus derselben Datenbank, mit der wowsims gerechnet hat (items,
-- suffixes). Was dort fehlt, bekommt keine Zeile - kein geschaetzter Wert.
--
-- Was eine Zeile sagt: Gewinn gegenueber dem Angelegten, ausgedrueckt als
-- Gegenwert des Bezugswerts ("entspricht +12 Angriffskraft"), mit
-- Unsicherheit. Liegt der Unterschied innerhalb von zwei
-- Standardfehlern, steht dort "kein messbarer Unterschied" - nie ein
-- gruener Pfeil fuer Rauschen. Effekte (Procs, Benutzen) und Setboni
-- stecken in keinem Gewicht; das steht dabei, statt bewertet zu werden.
--
-- Tanks: Bedrohung und Ueberleben getrennt (split.off/def). Das
-- Ueberleben ist auf Ruestung bezogen wie im wowsims-Server -
-- Entscheidung des Besitzers, Dezember 2026.
--
-- Veraltet: weicht der Fingerabdruck der aktuellen Ausruestung und
-- Talente vom gesimten ab, steht "veraltet" im Tooltip.
--
-- Faellig (1.1.29.0, Spieler: "2 Teile gewechselt ueber einen laengeren
-- Zeitraum, allerdings kam nichts"): ab SR.STALE_SLOTS gewechselten Teilen
-- sofort, davor sobald ein neues Teil SR.WORN_SECS getragen wurde
-- (Spielzeit, je Teil gemerkt in SavedData.sim[...].worn) - so meldet sich
-- nichts wegen eines kurz angelegten Teils. Vertauschte Ringe/Schmuck und
-- eine Angel sind kein Wechsel. Gesagt wird es hoechstens einmal am Tag
-- (SR.MayTell), nicht mehr nach jedem Neuladen.
--------------------------------------------------

WeintCodex.SimResults = {}
local SR = WeintCodex.SimResults
local SE = WeintCodex.SimExport
local C = WeintCodex.Colors

SR.STALE_SLOTS = 3   -- ab so vielen gewechselten Teilen sofort: neuer Sim empfohlen
SR.WORN_SECS = 30 * 60   -- weniger Teile: erst, wenn eines so lange getragen wurde
SR.WORN_TICK = 60        -- so oft wird die Tragezeit gezaehlt
SR.QUIET_SECS = 20 * 3600   -- dieselben Gruende fruehestens nach so vielen Sekunden wieder
SR.SIGMA = 2         -- Unterschied erst ab so vielen Standardfehlern

-- Klassen von wowsims (Bit der Klassenmaske in items)
SR.CLASS_IDS = {
    WARRIOR = 1, PALADIN = 2, HUNTER = 3, ROGUE = 4, PRIEST = 5,
    SHAMAN = 7, MAGE = 8, WARLOCK = 9, DRUID = 11,
}

-- ItemType von wowsims -> Plaetze, die er belegen kann
SR.TYPE_SLOTS = {
    [1] = { "HeadSlot" }, [2] = { "NeckSlot" }, [3] = { "ShoulderSlot" }, [4] = { "BackSlot" },
    [5] = { "ChestSlot" }, [6] = { "WristSlot" }, [7] = { "HandsSlot" }, [8] = { "WaistSlot" },
    [9] = { "LegsSlot" }, [10] = { "FeetSlot" },
    [11] = { "Finger0Slot", "Finger1Slot" }, [12] = { "Trinket0Slot", "Trinket1Slot" },
    [14] = { "RangedSlot" },
}

-- Bezugswerte, wie das Spiel sie nennt. Was fehlt, steht so da, wie
-- wowsims es nennt - kein erfundenes Wort.
SR.REF_NAMES = {
    Strength = "Stärke", Agility = "Beweglichkeit", AttackPower = "Angriffskraft",
    SpellDamage = "Zauberschaden", HealingPower = "Heilung", Intellect = "Intelligenz",
}

-- Werte im Tooltip, mit den Woertern des Spiels. Was fehlt, steht so da,
-- wie wowsims es nennt.
SR.STAT_NAMES = {
    Strength = "Stärke", Agility = "Beweglichkeit", Stamina = "Ausdauer",
    Intellect = "Intelligenz", Spirit = "Willenskraft",
    AttackPower = "Angriffskraft", RangedAttackPower = "Distanzangriffskraft",
    HitRating = "Trefferchance", CritRating = "kritische Treffer", HasteRating = "Tempo",
    SpellDamage = "Zauberschaden", HealingPower = "Heilung", SpellPiercing = "Zauberdurchschlag",
    Armor = "Rüstung", BonusArmor = "Rüstung", DefenseRating = "Verteidigung",
    DodgeRating = "Ausweichen", ParryRating = "Parieren", BlockRating = "Blocken",
    BlockValue = "Blockwert", ExpertiseRating = "Waffenkunde", MP5 = "Mana alle 5 Sek.",
    FireDamage = "Feuerschaden", FrostDamage = "Frostschaden", ShadowDamage = "Schattenschaden",
    ArcaneDamage = "Arkanschaden", NatureDamage = "Naturschaden", HolyDamage = "Heiligschaden",
    FireResistance = "Feuerwiderstand", FrostResistance = "Frostwiderstand",
    ShadowResistance = "Schattenwiderstand", ArcaneResistance = "Arkanwiderstand",
    NatureResistance = "Naturwiderstand",
    MainHandDps = "Waffenschaden (DPS)", OffHandDps = "Schildhand-Waffe (DPS)",
    RangedDps = "Distanzwaffe (DPS)",
}

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if not ok then return nil end
    return a, b, c
end

-- 12,4 statt 12.4
function SR.Num(x, digits)
    local s = string.format("%." .. (digits or 1) .. "f", x)
    return (s:gsub("%.", ","))
end

local function Signed(x, digits)
    if x > 0 then return "+" .. SR.Num(x, digits) end
    if x < 0 then return "−" .. SR.Num(-x, digits) end
    return SR.Num(0, digits)
end
SR.Signed = Signed

--------------------------------------------------
-- Ergebnis lesen
--------------------------------------------------

function SR.File()
    local cs = _G.WeintCodex_CompanionSim
    if type(cs) == "table" and type(cs.v) == "number" then return cs end
    return nil
end

local function Valid(r) return type(r) == "table" and type(r.ep) == "table" end

-- 1.1.24.0: alle Sim-Profile des eingeloggten Charakters und der Standard
-- (`results[key]`). Ohne `profiles` (Companion vor 1.6.0 oder nur eines)
-- ist der Standard das einzige.
function SR.Profiles()
    local cs = SR.File()
    local key = SE and SE.CharKey and SE.CharKey()
    if not (cs and key) then return {}, nil end
    local active = type(cs.results) == "table" and cs.results[key] or nil
    if not Valid(active) then active = nil end
    local list = {}
    local own = type(cs.profiles) == "table" and cs.profiles[key] or nil
    if type(own) == "table" then
        for _, r in ipairs(own) do
            if Valid(r) then list[#list + 1] = r end
        end
    end
    if #list == 0 and active then list[1] = active end
    return list, active
end

-- Talentabdruck eines Ergebnisses: aus der Companion (`tfp`), sonst der,
-- den das Addon zur Anfrage gemerkt hat (`prints`), sonst unbekannt.
function SR.PrintOf(r)
    if type(r) ~= "table" then return nil end
    if type(r.tfp) == "string" and r.tfp ~= "" then return r.tfp end
    local m = SE and SE.Memory and SE.Memory(false)
    return m and type(m.prints) == "table" and m.prints[r.fingerprint] or nil
end

-- Talentabdruck jetzt; nil, wenn der Client die Talente nicht nennt.
function SR.TalentPrint()
    if not (SE and SE.Talents) then return nil end
    local t = SE.Talents()
    if not t then return nil end
    return SE.Fingerprint({}, t)
end

local function SameName(a, b)
    return type(a) == "string" and type(b) == "string" and a:lower() == b:lower()
end

-- Ergebnis des eingeloggten Charakters oder nil. Seit 1.1.24.0 das
-- Profil, das zu den gerade gelernten Talenten passt: genau eines ->
-- dieses; mehrere -> der Standard, falls darunter, sonst das neueste;
-- keines oder Talente unbekannt -> der Standard. Dieselbe Regel steht in
-- der Companion (core/sim/profiles.py, for_request).
function SR.Result()
    local list, active = SR.Profiles()
    if #list <= 1 then return list[1] end
    local now = SR.TalentPrint()
    if now then
        local hits = {}
        for _, r in ipairs(list) do
            if SR.PrintOf(r) == now then hits[#hits + 1] = r end
        end
        if #hits == 1 then return hits[1] end
        if #hits > 1 then
            for _, r in ipairs(hits) do
                if active and SameName(r.profile, active.profile) then return r end
            end
            table.sort(hits, function(a, b) return (tonumber(a.at) or 0) > (tonumber(b.at) or 0) end)
            return hits[1]
        end
    end
    return active or list[1]
end

-- Namen der Profile ausser `r` (fuer Hinweise).
function SR.OtherProfiles(r)
    local out = {}
    for _, p in ipairs((SR.Profiles())) do
        if p ~= r and type(p.profile) == "string" then out[#out + 1] = p.profile end
    end
    return out
end

-- Darf im Tooltip etwas stehen? Ergebnis da, Sim nicht ausgeschaltet,
-- Stufe 60 (andere Stufen rechnet wowsims nicht).
function SR.Active()
    if not SE or SE.Enabled() == false then return nil end
    local lvl = SE.Level and SE.Level()
    if type(lvl) ~= "number" or lvl < SE.LEVEL then return nil end
    return SR.Result()
end

--------------------------------------------------
-- Gegenstandswerte (aus der Companion, nicht aus dem Client)
--------------------------------------------------

local cache, suffixCache, cacheOf = {}, {}, nil

-- Zwischenspeicher gilt fuer genau eine Rueckweg-Tabelle.
local function Fresh(cs)
    if cs ~= cacheOf then
        cache, suffixCache, cacheOf = {}, {}, cs
    end
end

local function ParseStats(text)
    local out = {}
    for name, amount in string.gmatch(text or "", "([%a_]+)=([%-%d%.]+)") do
        out[name] = tonumber(amount)
    end
    return out
end

-- { mask, type, hand, dps, rpp, effect, set, stats } oder nil.
function SR.Item(id)
    if type(id) ~= "number" then return nil end
    local cs = SR.File()
    Fresh(cs)
    local hit = cache[id]
    if hit ~= nil then return hit or nil end
    local text = cs and type(cs.items) == "table" and (cs.items[tostring(id)] or cs.items[id])
    if type(text) ~= "string" then
        cache[id] = false
        return nil
    end
    local m, t, h, w, r, f, st = text:match("^(%d*)|(%d*)|(%d*)|([%d%.]*)|(%d*)|(%a*)|(.*)$")
    if not m then
        cache[id] = false
        return nil
    end
    local e = {
        mask = tonumber(m) or 0, type = tonumber(t) or 0, hand = tonumber(h) or 0,
        dps = tonumber(w), rpp = tonumber(r),
        effect = f:find("e", 1, true) ~= nil, set = f:find("s", 1, true) ~= nil,
        stats = ParseStats(st),
    }
    cache[id] = e
    return e
end

local function Suffix(sid)
    if type(sid) ~= "number" or sid == 0 then return nil end
    local cs = SR.File()
    Fresh(cs)
    local hit = suffixCache[sid]
    if hit ~= nil then return hit or nil end
    local s = cs and type(cs.suffixes) == "table" and cs.suffixes
    -- Wie in der Companion (core/sim/build.py): beide Vorzeichen.
    local text = s and (s[tostring(sid)] or s[tostring(-sid)])
    suffixCache[sid] = type(text) == "string" and ParseStats(text) or false
    return suffixCache[sid] or nil
end

-- Werte eines Gegenstands samt Zufallssuffix, wie wowsims sie rechnet:
-- round(Anteil * Punkte / 10000). unknownSuffix = Suffix gesetzt, aber
-- nicht in der Tabelle: dann zaehlen nur die festen Werte.
function SR.Stats(entry, suffixId)
    local out, unknownSuffix = {}, false
    for k, v in pairs(entry.stats) do out[k] = v end
    if entry.rpp and type(suffixId) == "number" and suffixId ~= 0 then
        local s = Suffix(suffixId)
        if s then
            for k, alloc in pairs(s) do
                out[k] = (out[k] or 0) + math.floor(alloc * entry.rpp / 10000 + 0.5)
            end
        else
            unknownSuffix = true
        end
    elseif entry.rpp then
        -- Gegenstand mit Zufallswerten ohne Suffix im Link (z. B. Vorschau
        -- im Beutebuch): die Werte stehen erst fest, wenn er faellt.
        unknownSuffix = true
    end
    return out, unknownSuffix
end

-- Nummer und Suffix aus einem Link ("item:id:ench:g1:g2:g3:g4:suffix:...").
function SR.ParseLink(link)
    if type(link) ~= "string" then return nil end
    local s = link:match("item:([%-%d:]+)")
    if not s then return nil end
    local f = {}
    for part in (s .. ":"):gmatch("([^:]*):") do f[#f + 1] = part end
    -- 1.1.18.0: dazu die Verzauberung (Feld 2) - nur ob eine drauf ist,
    -- ihre Werte kennt die Tabelle der Companion nicht.
    return tonumber(f[1]), tonumber(f[7]) or 0, tonumber(f[2]) or 0
end

--------------------------------------------------
-- Bewerten
--------------------------------------------------

local WEAPON_EP = { main = "MainHandDps", off = "OffHandDps", ranged = "RangedDps" }

-- Punkte und Varianz eines Gegenstands fuer eine Gewichtstabelle.
-- role: "main", "off", "ranged" oder nil (Waffen-DPS zaehlt nur dort).
function SR.Score(entry, suffixId, ep, se, role)
    local stats, unknownSuffix = SR.Stats(entry, suffixId)
    local score, var = 0, 0
    for name, amount in pairs(stats) do
        local w = ep[name]
        if type(w) == "number" then
            score = score + w * amount
            local e = se and se[name]
            if type(e) == "number" then var = var + (e * amount) ^ 2 end
        end
    end
    local key = role and WEAPON_EP[role]
    if key and entry.dps then
        local w = ep[key]
        if type(w) == "number" then
            score = score + w * entry.dps
            local e = se and se[key]
            if type(e) == "number" then var = var + (e * entry.dps) ^ 2 end
        end
    end
    return score, var, unknownSuffix
end

-- Was gerade an einem Platz liegt: { id, suffix } / false (leer) / nil (unbekannt).
function SR.Equipped(slotKey)
    -- Waehrend einer Liste (SR.Upgrades) fragt jeder Platz den Client nur
    -- einmal. "?" haelt "unbekannt" fest - false heisst "leer", nie dasselbe.
    local memo = SR._eqMemo
    local m = memo and memo[slotKey]
    if m ~= nil then
        if m == "?" then return nil end
        return m
    end
    local v = SR.ReadEquipped(slotKey)
    if memo then
        if v == nil then memo[slotKey] = "?" else memo[slotKey] = v end
    end
    return v
end
function SR.ReadEquipped(slotKey)
    local id = Plain(Call(_G.GetInventorySlotInfo, slotKey))
    if type(id) ~= "number" then return nil end
    local itemId = Plain(Call(_G.GetInventoryItemID, "player", id))
    if type(itemId) ~= "number" then return false end
    local link = Plain(Call(_G.GetInventoryItemLink, "player", id))
    local lid, suffix, enchant = SR.ParseLink(link)
    return { id = lid or itemId, suffix = suffix or 0, enchant = enchant or 0 }
end

local function SlotName(slotKey)
    local CH = WeintCodex.Charakter
    for _, s in ipairs(CH and CH.EquipSlots and CH.EquipSlots() or {}) do
        if s.key == slotKey then return s.name end
    end
    return slotKey
end
SR.SlotName = SlotName

local function CanDualWield()
    local v = Plain(Call(_G.CanDualWield))
    if type(v) == "boolean" then return v end
    -- Ohne Antwort des Clients: traegt die Schildhand eine Waffe?
    local oh = SR.Equipped("SecondaryHandSlot")
    local e = oh and SR.Item(oh.id)
    return e and e.type == 13 and (e.hand == 1 or e.hand == 2) or false
end

-- Wert einer Belegung: Liste von { slot, role }. nil = unbekannt.
local function SetScore(parts, ep, se)
    local score, var, note = 0, 0, nil
    for _, p in ipairs(parts) do
        local eq = SR.Equipped(p.slot)
        if eq == nil then return nil end
        if eq then
            local e = SR.Item(eq.id)
            if not e then return nil, nil, eq.id end
            local s, v, us = SR.Score(e, eq.suffix, ep, se, p.role)
            if us then note = "suffix" end
            score, var = score + s, var + v
        end
    end
    return score, var, note
end

-- Vergleich eines Gegenstands mit dem Angelegten fuer eine Gewichtstabelle.
-- Ergebnis: { gain, var, base, slot, same } oder nil, why.
-- onlySlot: nur die Belegung, die diesen Platz ersetzt (Liste je Platz am
-- Auktionshaus); sonst die beste aller Moeglichkeiten.
function SR.CompareWith(entry, itemId, suffixId, ep, se, onlySlot)
    local options = {}
    if entry.type == 13 then
        if entry.hand == 4 then
            options[1] = { cand = "main", parts = { { slot = "MainHandSlot", role = "main" },
                                                    { slot = "SecondaryHandSlot", role = "off" } } }
        elseif entry.hand == 1 then
            options[1] = { cand = "main", parts = { { slot = "MainHandSlot", role = "main" } } }
        elseif entry.hand == 3 then
            options[1] = { cand = "off", parts = { { slot = "SecondaryHandSlot", role = "off" } } }
        else
            options[1] = { cand = "main", parts = { { slot = "MainHandSlot", role = "main" } } }
            if CanDualWield() then
                options[2] = { cand = "off", parts = { { slot = "SecondaryHandSlot", role = "off" } } }
            end
        end
    else
        local slots = SR.TYPE_SLOTS[entry.type]
        if not slots then return nil, "typ" end
        local role = entry.type == 14 and "ranged" or nil
        for _, slot in ipairs(slots) do
            options[#options + 1] = { cand = role, parts = { { slot = slot, role = role } } }
        end
    end

    if onlySlot then
        local keep = {}
        for _, o in ipairs(options) do
            for _, p in ipairs(o.parts) do
                if p.slot == onlySlot then keep[#keep + 1] = o break end
            end
        end
        options = keep
        if #options == 0 then return nil, "platz" end
    end

    -- Ringe, Schmuck, Einhand mit zwei Haenden: gegen den schwaecheren
    -- Platz - dorthin wuerde man ihn legen.
    local best
    for _, o in ipairs(options) do
        local same = false
        for _, p in ipairs(o.parts) do
            local eq = SR.Equipped(p.slot)
            if eq and eq.id == itemId and (eq.suffix or 0) == (suffixId or 0) then same = true end
        end
        local base, bvar, missing = SetScore(o.parts, ep, se)
        if base == nil then
            if not best then best = { unknown = missing or true, slot = o.parts[1].slot } end
        else
            local cand, cvar, us = SR.Score(entry, suffixId, ep, se, o.cand)
            local r = { gain = cand - base, var = cvar + bvar, base = base, cand = cand,
                        slot = o.parts[1].slot, same = same, suffix = us, unknown = nil,
                        parts = o.parts, role = o.cand }
            if same then return r end
            if not best or best.unknown or r.gain > best.gain then best = r end
        end
    end
    return best
end

-- Woher der Unterschied kommt: je Wert der Anteil am Gewinn, in Einheiten
-- des Bezugswerts (Gewicht x Unterschied der Menge). Sortiert nach Betrag.
-- Werte des Gegenstands minus Werte dessen, was er ersetzt - ein Wert, den
-- der Gegenstand gar nicht hat, steht so mit seinem Verlust da.
-- Wertungen (Trefferchance usw.) zaehlt wowsims in eigenen Punkten, das
-- Spiel zeigt sie in Prozent: dort steht nur der Wert, keine Menge.
SR.RATINGS = { HitRating = true, CritRating = true, HasteRating = true, DefenseRating = true,
    DodgeRating = true, ParryRating = true, BlockRating = true, ExpertiseRating = true }

-- Zweites Ergebnis (1.1.18.0, Rueckmeldung „warum besser?“): die Werte, die
-- sich beim Tausch aendern, fuer diesen Sim aber nichts (unter 0,05) zaehlen
-- - { stat, name, amount }. Sonst stuende +22 Willenskraft im Tooltip des
-- Spiels und bei WeintCodex kein Wort dazu.
function SR.Breakdown(entry, suffixId, cmp, ep)
    if type(cmp) ~= "table" or type(cmp.parts) ~= "table" then return {}, {} end
    local sum, raw = {}, {}
    local function Add(e, sid, role, sign)
        local stats = SR.Stats(e, sid)
        for name, amount in pairs(stats) do
            if amount ~= 0 then
                local w = ep[name]
                if type(w) == "number" and w ~= 0 then
                    sum[name] = (sum[name] or 0) + sign * w * amount
                end
                raw[name] = (raw[name] or 0) + sign * amount
            end
        end
        local key = role and WEAPON_EP[role]
        local w = key and ep[key]
        if type(w) == "number" and e.dps then
            sum[key] = (sum[key] or 0) + sign * w * e.dps
            raw[key] = (raw[key] or 0) + sign * e.dps
        end
    end
    Add(entry, suffixId, cmp.role, 1)
    for _, p in ipairs(cmp.parts) do
        local eq = SR.Equipped(p.slot)
        local e = eq and SR.Item(eq.id)
        if e then Add(e, eq.suffix, p.role, -1) end
    end
    -- Ruestung und Bonusruestung heissen im Spiel gleich: zusammen.
    if sum.BonusArmor or raw.BonusArmor then
        sum.Armor = (sum.Armor or 0) + (sum.BonusArmor or 0)
        raw.Armor = (raw.Armor or 0) + (raw.BonusArmor or 0)
        sum.BonusArmor, raw.BonusArmor = nil, nil
    end
    local out, ignored = {}, {}
    for name, v in pairs(sum) do
        if math.abs(v) >= 0.05 then
            out[#out + 1] = { stat = name, name = SR.STAT_NAMES[name] or name, value = v,
                              amount = not SR.RATINGS[name] and raw[name] or nil }
        end
    end
    for name, amount in pairs(raw) do
        local v = sum[name] or 0
        -- Nur Werte mit deutschem Namen: ein Name von wowsims im Tooltip
        -- waere keine Erklaerung.
        if math.abs(v) < 0.05 and math.abs(amount) > 1e-6 and SR.STAT_NAMES[name] then
            ignored[#ignored + 1] = { stat = name, name = SR.STAT_NAMES[name],
                                      amount = not SR.RATINGS[name] and amount or nil }
        end
    end
    table.sort(out, function(a, b)
        if math.abs(a.value) ~= math.abs(b.value) then return math.abs(a.value) > math.abs(b.value) end
        return a.stat < b.stat
    end)
    table.sort(ignored, function(a, b)
        local x, y = math.abs(a.amount or 0), math.abs(b.amount or 0)
        if x ~= y then return x > y end
        return a.stat < b.stat
    end)
    return out, ignored
end

-- "Distanzwaffe (DPS) +3,6 (Wert +9,1) · Distanzangriffskraft +6 (Wert +2,4)
-- · Trefferchance (Wert −0,8)" - erst die Menge, wie das Spiel sie nennt,
-- dann was sie umgerechnet bringt. Nie nur der Wert hinter einem Namen:
-- "Stärke +20" las sich als 20 Stärke.
local function AmountText(e)
    local text = e.name
    if type(e.amount) == "number" and e.amount ~= 0 then
        local whole = math.abs(e.amount - math.floor(e.amount + 0.5)) < 1e-6
        text = text .. " " .. Signed(e.amount, whole and 0 or 1)
    end
    return text
end

function SR.BreakdownText(list, max, noValue)
    max = max or 3
    local bits = {}
    for i = 1, math.min(#list, max) do
        local e = list[i]
        if noValue or type(e.value) ~= "number" then
            bits[#bits + 1] = AmountText(e)
        else
            bits[#bits + 1] = AmountText(e) .. " (Wert " .. Signed(e.value) .. ")"
        end
    end
    local text = table.concat(bits, " · ")
    if #list > max then text = text .. " · " .. (#list - max) .. " weitere" end
    return text
end

-- Die Gruende in Zeilen (1.1.18.0, Rueckmeldung: „was genau besser ist bzw
-- warum“): was fuer den Tausch spricht, was dagegen, und was sich zwar
-- aendert, fuer diesen Sim aber nichts zaehlt. what = "deinen Schaden" usw.
function SR.ReasonLines(entry, suffixId, cmp, ep, what)
    local list, ignored = SR.Breakdown(entry, suffixId, cmp, ep)
    local pro, con = {}, {}
    for _, e in ipairs(list) do
        if e.value > 0 then pro[#pro + 1] = e else con[#con + 1] = e end
    end
    local out = {}
    if #pro > 0 then out[#out + 1] = "Dafür: " .. SR.BreakdownText(pro, 3) end
    if #con > 0 then out[#out + 1] = "Dagegen: " .. SR.BreakdownText(con, 3) end
    if what and #ignored > 0 then
        out[#out + 1] = "Zählt nicht für " .. what .. ": " .. SR.BreakdownText(ignored, 4, true)
    end
    return out
end

-- Liegt auf einem der ersetzten Plaetze eine Verzauberung? Sie zaehlt im
-- Vergleich nicht mit (ihre Werte kennt die Tabelle nicht) - das muss
-- dastehen, sonst vergleicht der Spieler mit dem Tooltip des Spiels.
function SR.ReplacedEnchanted(cmp)
    for _, p in ipairs(type(cmp) == "table" and cmp.parts or {}) do
        local eq = SR.Equipped(p.slot)
        if eq and (eq.enchant or 0) ~= 0 then return true end
    end
    return false
end

-- Kann diese Klasse den Gegenstand tragen? (Klassenmaske der Companion)
function SR.Wearable(entry)
    local _, classFile = Call(_G.UnitClass, "player")
    local cid = SR.CLASS_IDS[Plain(classFile) or ""]
    if not cid then return false end
    return math.floor(entry.mask / 2 ^ cid) % 2 == 1
end

--------------------------------------------------
-- Veraltet?
--------------------------------------------------

-- Plaetze, deren zwei Teile austauschbar sind: vertauscht ist nicht gewechselt.
SR.PAIRS = { Finger0Slot = "Finger1Slot", Trinket0Slot = "Trinket1Slot" }

-- Gewechselte Plaetze gegenueber der gesimten Ausruestung, in der
-- Reihenfolge des Charakterfensters: { { key, id = Nummer oder false } }.
-- Was der Client nicht beantwortet, zaehlt nicht als gewechselt.
function SR.ChangedSlots(r)
    local out = {}
    if type(r) ~= "table" or type(r.gear) ~= "table" then return out end
    local CH = WeintCodex.Charakter
    local slots = CH and CH.EquipSlots and CH.EquipSlots() or {}
    local now, known = {}, {}
    for _, s in ipairs(slots) do
        local eq = SR.Equipped(s.key)
        if eq ~= nil then
            known[s.key] = true
            now[s.key] = eq and eq.id or false
        end
    end
    -- Eine Angel ist ein Werkzeug: Haupt- und Schildhand sagen dann nichts.
    local FI = WeintCodex.UIFishing
    if FI and FI.PoleEquipped then
        local ok, pole = pcall(FI.PoleEquipped)
        if ok and pole == true then known.MainHandSlot, known.SecondaryHandSlot = nil, nil end
    end
    local was = {}
    for _, s in ipairs(slots) do was[s.key] = tonumber(r.gear[s.key]) or false end
    for a, b in pairs(SR.PAIRS) do
        if known[a] and known[b] then
            local straight = (now[a] == was[a] and 0 or 1) + (now[b] == was[b] and 0 or 1)
            local crossed = (now[a] == was[b] and 0 or 1) + (now[b] == was[a] and 0 or 1)
            if crossed < straight then was[a], was[b] = was[b], was[a] end
        end
    end
    for _, s in ipairs(slots) do
        if known[s.key] and now[s.key] ~= was[s.key] then
            out[#out + 1] = { key = s.key, id = now[s.key] }
        end
    end
    return out
end

-- Tragezeiten je Ergebnis: { ["<Platz>:<Nummer>"] = Sekunden }.
local function WornKey(r) return tostring(r.fingerprint or "?") .. "@" .. tostring(r.at or 0) end
local function WornOf(r)
    local m = SE and SE.Memory and SE.Memory(false)
    local w = m and type(m.worn) == "table" and m.worn[WornKey(r)]
    return type(w) == "table" and w or nil
end

-- { stale, slots, talents, ... } fuer ein Ergebnis. slots = gewechselte
-- Plaetze, list = welche, lasting = davon lange genug getragen, fresh =
-- davon mit einem Gegenstand belegt (leer ist kein neues Teil).
function SR.Staleness(r)
    r = r or SR.Result()
    if not r then return nil end
    local list = SR.ChangedSlots(r)
    local changed, lasting, fresh = #list, 0, 0
    local worn = WornOf(r)
    for _, c in ipairs(list) do
        if c.id then fresh = fresh + 1 end
        local secs = worn and worn[c.key .. ":" .. tostring(c.id or 0)]
        if type(secs) == "number" and secs >= SR.WORN_SECS then lasting = lasting + 1 end
    end
    local talents = false
    local m = SE and SE.Memory and SE.Memory(false)
    local printThen = SR.PrintOf(r)
    if printThen and SE.Talents then
        local t = SE.Talents()
        if t then talents = SE.Fingerprint({}, t) ~= printThen end
    end
    local req = m and m.request
    local stale = type(req) == "table" and req.fingerprint ~= nil and req.fingerprint ~= r.fingerprint
    -- 1.1.24.0: Jaeger - Tier, Munition, Koecher. "changed" = anders als
    -- beim gesimten Fingerabdruck; "unknown" = zu diesem Ergebnis ist nicht
    -- gemerkt, womit es rechnete: kein Fingerabdruck hier (Ergebnis vor
    -- 1.1.24.0) und kein `hunter` in der Datei (reicht die Companion erst
    -- ab 1.6.0 durch).
    local hunter = false
    if m and type(req) == "table" and type(req.hunter) == "table" and SE.Hunter then
        local printH = type(m.hprints) == "table" and m.hprints[r.fingerprint] or nil
        if printH then
            local now = SE.Hunter("HUNTER")
            if now and SE.Fingerprint({}, nil, now) ~= printH then hunter = "changed" end
        elseif stale and r.hunter == nil then
            hunter = "unknown"
        end
    end
    return { stale = stale or changed > 0 or talents or hunter ~= false, slots = changed, talents = talents,
             hunter = hunter, list = list, lasting = lasting, fresh = fresh }
end

-- Reichen die gewechselten Teile fuer einen neuen Sim?
function SR.GearDue(s)
    if type(s) ~= "table" then return false end
    return (s.fresh or 0) >= SR.STALE_SLOTS or (s.lasting or 0) > 0
end

-- „2 Teile gewechselt (Kopf, Finger 1)“
function SR.SlotText(s, max)
    local names = {}
    for i, c in ipairs(s.list or {}) do
        if i > (max or 4) then names[#names + 1] = "…" break end
        names[#names + 1] = SlotName(c.key)
    end
    return s.slots .. (s.slots == 1 and " Teil" or " Teile") .. " gewechselt"
        .. (#names > 0 and (" (" .. table.concat(names, ", ") .. ")") or "")
end

-- Zaehlt die Tragezeit der gewechselten Teile weiter. Gibt true zurueck,
-- wenn dabei ein Teil die Grenze erreicht hat.
function SR.TrackWorn(secs)
    local r = SR.Active()
    if not r or SE.Enabled() ~= true then return false end
    if Plain(Call(_G.UnitIsAFK, "player")) == true then return false end
    local list = SR.ChangedSlots(r)
    if #list == 0 then return false end
    local m = SE.Memory(true)
    if not m then return false end
    m.worn = type(m.worn) == "table" and m.worn or {}
    local key = WornKey(r)
    if type(m.worn[key]) ~= "table" then
        -- Nur Ergebnisse behalten, die es noch gibt.
        local keep = {}
        for _, p in ipairs((SR.Profiles())) do keep[WornKey(p)] = true end
        for k in pairs(m.worn) do if not keep[k] then m.worn[k] = nil end end
        m.worn[key] = {}
    end
    local w, crossed = m.worn[key], false
    for _, c in ipairs(list) do
        local k = c.key .. ":" .. tostring(c.id or 0)
        local before = tonumber(w[k]) or 0
        if before < SR.WORN_SECS then
            w[k] = before + secs
            if w[k] >= SR.WORN_SECS then crossed = true end
        end
    end
    return crossed
end

function SR.ShouldRecommend(r)
    local s = SR.Staleness(r)
    return s and (SR.GearDue(s) or s.talents) or false, s
end

-- Darf der Hinweis jetzt kommen? Gemerkt je Charakter (SavedData.sim[...].told):
-- dieselben Gruende erst nach SR.QUIET_SECS wieder - frueher nur mit einem
-- neuen Grund (Talente, Tier, wowsims) oder SR.STALE_SLOTS weiteren Teilen.
-- `why` ist die Liste der Gruende (SP.Reasons), nil = nur Teile/Talente.
function SR.MayTell(why, slots)
    local m = SE and SE.Memory and SE.Memory(false)
    local t = m and m.told
    if type(t) ~= "table" then return true end
    local r = SR.Result()
    if t.of ~= (r and WornKey(r) or "-") then return true end
    local age = ((_G.time and _G.time()) or 0) - (tonumber(t.at) or 0)
    if age < 0 or age >= SR.QUIET_SECS then return true end
    if (slots or 0) >= (tonumber(t.slots) or 0) + SR.STALE_SLOTS then return true end
    local had = type(t.why) == "table" and t.why or {}
    for _, w in ipairs(why or {}) do
        local known = false
        for _, h in ipairs(had) do if h == w then known = true end end
        if not known and w ~= "gear" then return true end
    end
    return false
end

function SR.MarkTold(why, slots)
    local m = SE and SE.Memory and SE.Memory(true)
    if not m then return end
    local r = SR.Result()
    m.told = { at = (_G.time and _G.time()) or 0, of = r and WornKey(r) or "-", why = why or {}, slots = slots or 0 }
end

SR._resetRemind = function()   -- nur fuer den Ladetest
    local m = SE and SE.Memory and SE.Memory(false)
    if m then m.told = nil end
end
function SR.Remind()
    -- 1.1.24.0: statt der Chatzeile das Hinweisfenster (modules/simprompt.lua),
    -- solange der Spieler es nicht abgeschaltet hat.
    local SP = WeintCodex.SimPrompt
    if SP and SP.UpdateDue then SP.UpdateDue() end
    if SP and SP.Enabled() then return SP.Offer() end
    if not SR.Active() then return false end
    local yes, s = SR.ShouldRecommend()
    if not yes then return false end
    local kinds = {}
    if s.talents then kinds[#kinds + 1] = "talents" end
    if SR.GearDue(s) then kinds[#kinds + 1] = "gear" end
    if not SR.MayTell(kinds, s.slots) then return false end
    SR.MarkTold(kinds, s.slots)
    local why = s.talents and "deine Talente geändert"
        or ("seit deinem letzten Sim " .. SR.SlotText(s))
    print(WeintCodex.AC .. "[WeintCodex]|r Du hast " .. why
        .. ". Rechne in der Companion unter „Sim“ neu, damit die Vergleiche im Tooltip stimmen.")
    return true
end

--------------------------------------------------
-- Phase 4: gemessen im Bulk-Sim, Upgrades, Kandidaten
--------------------------------------------------
-- Die Companion misst Gegenstaende, die das Addon vorschlaegt, im
-- Bulk-Sim von wowsims gegen die gesimte Ausruestung (gleiche
-- Zufallszahlen, Effekte und Setboni eingeschlossen) und schreibt den
-- Unterschied in Prozent Schaden zurueck (r.bulk["<id>:<suffix>"]). Nur
-- fuer Schaden: der Bulk-Sim ordnet nach DPS - Tanks und Heiler bekommen
-- keine Kandidaten.

SR.BULK_MAX = 16     -- so viele nimmt die Companion (core/sim/build.py BULK_MAX)
SR.UPGRADES = 14     -- Zeilen der Liste am Auktionshaus

-- Gemessener Unterschied: { pct, se, slot } oder nil.
function SR.Bulk(itemId, suffixId, r)
    r = r or SR.Result()
    local b = r and type(r.bulk) == "table" and r.bulk[tostring(itemId) .. ":" .. tostring(suffixId or 0)]
    if type(b) ~= "table" or type(b.pct) ~= "number" then return nil end
    return b
end

-- Ordnet der Bulk-Sim fuer dieses Ergebnis? (nur reine Schadensvorlagen)
function SR.BulkFits(r)
    r = r or SR.Result()
    if not r then return false end
    if type(r.split) == "table" or r.variant == "tank" then return false end
    return r.ref ~= "HealingPower"
end

-- Steht der Gegenstand in der Anfrage, die die Companion als Naechstes misst?
function SR.Queued(itemId, suffixId)
    local m = SE and SE.Memory and SE.Memory(false)
    local list = m and type(m.request) == "table" and m.request.candidates
    if type(list) ~= "table" then return false end
    for _, c in ipairs(list) do
        local id, suffix = SR.ParseLink(c.item)
        if id == itemId and (suffix or 0) == (suffixId or 0) then return true end
    end
    return false
end

-- Eine Bewertung fuer Listen: { id, suffix, slot, gain, sd, bulk, entry }
-- oder nil, wenn der Gegenstand nichts bringt oder nicht vergleichbar ist.
local function Judge(r, cid, id, suffix)
    local entry = SR.Item(id)
    if not entry or math.floor(entry.mask / 2 ^ cid) % 2 ~= 1 then return nil end
    local cmp = SR.CompareWith(entry, id, suffix, r.ep, r.se)
    if not cmp or cmp.unknown or cmp.same then return nil end
    return { id = id, suffix = suffix or 0, slot = cmp.slot, gain = cmp.gain,
             sd = math.sqrt(cmp.var or 0), unknownSuffix = cmp.suffix, entry = entry,
             bulk = SR.Bulk(id, suffix, r) }
end

-- Besser als angelegt? Gemessen geht vor geschaetzt.
function SR.IsUpgrade(j)
    if j.bulk then return j.bulk.pct > 0 and j.bulk.pct > SR.SIGMA * (j.bulk.se or 0) end
    return j.gain > 0 and j.gain > SR.SIGMA * j.sd
end

local function ClassId()
    local _, classFile = Call(_G.UnitClass, "player")
    return SR.CLASS_IDS[Plain(classFile) or ""]
end

-- Gegenstaende in den Taschen: Aufruf fn(id, suffix, link, bag, slot).
function SR.EachBagItem(fn)
    local ci = _G.C_Container
    if not (ci and ci.GetContainerNumSlots and ci.GetContainerItemInfo) then return end
    for bag = 0, 4 do
        local n = Plain(Call(ci.GetContainerNumSlots, bag))
        for slot = 1, (type(n) == "number" and n or 0) do
            local info = Call(ci.GetContainerItemInfo, bag, slot)
            if type(info) == "table" then
                local link = Plain(info.hyperlink)
                local id, suffix = SR.ParseLink(link)
                id = id or Plain(info.itemID)
                if type(id) == "number" then fn(id, suffix or 0, link, bag, slot) end
            end
        end
    end
end

-- Gegenstaende mit bekanntem Preis im Auktionshaus (ui/auctionprices.lua):
-- fn(id). Ein Preis gilt je Nummer, nicht je Zufallssuffix.
function SR.EachAuctionItem(fn)
    local AP = WeintCodex.UIAuctionPrices
    if not (AP and AP.Store) then return end
    local seen = {}
    for _, side in ipairs({ AP.side or (AP.Faction and AP.Faction()), "Neutral" }) do
        local store = side and AP.Store(side)
        if store and type(store.items) == "table" then
            for id in pairs(store.items) do
                if type(id) == "number" and not seen[id] then
                    seen[id] = true
                    fn(id)
                end
            end
        end
    end
end

-- Je Platz der beste Fund, gemessen vor geschaetzt.
local function Better(a, b)
    if (a.bulk ~= nil) ~= (b.bulk ~= nil) then return a.bulk ~= nil end
    if a.bulk then return a.bulk.pct > b.bulk.pct end
    return a.gain > b.gain
end

-- Upgrades aus "bags" oder "auction": je Platz der beste, sortiert.
-- Gegenstaende mit Zufallswerten zaehlen im Auktionshaus nicht mit: der
-- Preis gilt fuer die Nummer, welche Werte dort liegen, weiss niemand.
function SR.Upgrades(where)
    local out = {}
    local r = SR.Active()
    local cid = ClassId()
    if not (r and cid and SR.File().items) then return out end
    local best = {}
    local function Take(j, extra)
        if not j or not SR.IsUpgrade(j) then return end
        for k, v in pairs(extra or {}) do j[k] = v end
        local have = best[j.slot]
        if not have or Better(j, have) then best[j.slot] = j end
    end
    SR._eqMemo = {}
    if where == "auction" then
        local AP = WeintCodex.UIAuctionPrices
        SR.EachAuctionItem(function(id)
            local entry = SR.Item(id)
            if entry and not entry.rpp then
                local e = AP.Lookup and AP.Lookup(id)
                Take(Judge(r, cid, id, 0), { price = e and e.price or nil, fresh = e and e.fresh or nil })
            end
        end)
    else
        SR.EachBagItem(function(id, suffix, link, bag, slot)
            Take(Judge(r, cid, id, suffix), { link = link, bag = bag, bagSlot = slot })
        end)
    end
    SR._eqMemo = nil
    for _, j in pairs(best) do out[#out + 1] = j end
    table.sort(out, function(a, b)
        if Better(a, b) ~= Better(b, a) then return Better(a, b) end
        return a.id < b.id
    end)
    return out
end

-- Plaetze, an die ein Gegenstand passt (fuer die Liste je Platz).
function SR.SlotsOf(entry)
    if entry.type == 13 then
        if entry.hand == 3 then return { "SecondaryHandSlot" } end
        if entry.hand == 2 and CanDualWield() then return { "MainHandSlot", "SecondaryHandSlot" } end
        return { "MainHandSlot" }
    end
    return SR.TYPE_SLOTS[entry.type] or {}
end

-- Angebote im Auktionshaus je Platz (Reiter "Ausrüstung", ui/simauction.lua):
-- { [slot] = { j, j, ... } }, jedes j wie in Judge plus price/fresh, nur
-- Upgrades, bestes zuerst. Verglichen wird je Platz mit genau dem, was dort
-- liegt - ein Ring fuer "Finger 2" gegen den Ring in Finger 2. Gemessen
-- (Bulk-Sim) zaehlt nur, wenn er an diesem Platz gemessen wurde.
-- Gegenstaende mit Zufallswerten zaehlen nicht (Preis je Nummer, Werte
-- unbekannt), Preis unbekannt bleibt unbekannt (price = nil, nie 0).
function SR.AuctionOffers()
    local out = {}
    local r = SR.Active()
    local cid = ClassId()
    local AP = WeintCodex.UIAuctionPrices
    if not (r and cid and SR.File().items) then return out end
    SR._eqMemo = {}
    SR.EachAuctionItem(function(id)
        local entry = SR.Item(id)
        if not entry or entry.rpp or math.floor(entry.mask / 2 ^ cid) % 2 ~= 1 then return end
        local e = AP and AP.Lookup and AP.Lookup(id)
        for _, slot in ipairs(SR.SlotsOf(entry)) do
            local cmp = SR.CompareWith(entry, id, 0, r.ep, r.se, slot)
            if cmp and not cmp.unknown and not cmp.same then
                local b = SR.Bulk(id, 0, r)
                if b and b.slot and b.slot ~= slot then b = nil end
                local j = { id = id, suffix = 0, slot = slot, gain = cmp.gain, sd = math.sqrt(cmp.var or 0),
                            entry = entry, bulk = b, cmp = cmp,
                            price = e and e.price or nil, fresh = e and e.fresh or nil }
                if SR.IsUpgrade(j) then
                    out[slot] = out[slot] or {}
                    table.insert(out[slot], j)
                end
            end
        end
    end)
    SR._eqMemo = nil
    for _, list in pairs(out) do
        table.sort(list, function(a, b)
            if Better(a, b) ~= Better(b, a) then return Better(a, b) end
            return a.id < b.id
        end)
    end
    return out
end

-- Vorschlaege fuer den Bulk-Sim der Companion (in die Anfrage,
-- modules/simexport.lua). Zuerst je Platz der beste Gegenstand mit Effekt
-- oder Setbonus (den kein Gewicht bewertet), dann je Platz der beste nach
-- Gewichten, solange er nicht klar schlechter ist. Hoechstens SR.BULK_MAX.
function SR.Candidates()
    local r = SR.Result()
    local cid = ClassId()
    local cs = SR.File()
    if not (r and cid and cs and cs.items and SR.BulkFits(r)) then return nil end
    local special, plain = {}, {}
    local function Consider(j, link)
        if not j then return end
        j.link = link
        local pool = (j.entry.effect or j.entry.set) and special or plain
        if pool == plain and j.gain < -SR.SIGMA * j.sd then return end
        local have = pool[j.slot]
        if not have or j.gain > have.gain then pool[j.slot] = j end
    end
    SR._eqMemo = {}
    SR.EachBagItem(function(id, suffix, link) Consider(Judge(r, cid, id, suffix), link) end)
    SR.EachAuctionItem(function(id)
        local entry = SR.Item(id)
        if entry and not entry.rpp then Consider(Judge(r, cid, id, 0), nil) end
    end)
    SR._eqMemo = nil
    local list, seen = {}, {}
    local function Add(pool)
        local sorted = {}
        for _, j in pairs(pool) do sorted[#sorted + 1] = j end
        table.sort(sorted, function(a, b)
            if a.gain ~= b.gain then return a.gain > b.gain end
            return a.id < b.id
        end)
        for _, j in ipairs(sorted) do
            local key = j.id .. ":" .. j.suffix .. ":" .. j.slot
            if #list < SR.BULK_MAX and not seen[key] then
                seen[key] = true
                local item = (SE and SE.ItemString and SE.ItemString(j.link)) or ("item:" .. j.id)
                local clear = (j.entry.type == 13 and j.entry.hand == 4) and "SecondaryHandSlot" or nil
                list[#list + 1] = { item = item, slot = j.slot, clear = clear }
            end
        end
    end
    Add(special)
    Add(plain)
    return #list > 0 and list or nil
end

--------------------------------------------------
-- Tooltip
--------------------------------------------------

local function Line(tt, text, col)
    col = col or C.textMuted
    tt:AddLine(text, col[1], col[2], col[3], true)
end

-- Eine Bewertungszeile: Gewinn mit Unsicherheit, oder "kein messbarer
-- Unterschied". label = "Bedrohung" usw. (Tanks) oder nil.
-- Ergebnis: true, wenn ein klarer Unterschied dasteht.
-- Der Wert steht als Zahl da, umgerechnet in den Bezugswert - nicht als
-- "entspricht +11 Beweglichkeit": das las sich, als haette der Gegenstand
-- Beweglichkeit (Rueckmeldung des Besitzers, Dezember 2026).
-- Name des Ersetzten, nur bei genau einem Platz und nur vom Client.
local function ReplacedName(cmp)
    if type(cmp.parts) ~= "table" or #cmp.parts ~= 1 then return nil end
    local eq = SR.Equipped(cmp.parts[1].slot)
    if not eq then return nil end
    local name = Plain(Call(_G.C_Item and _G.C_Item.GetItemNameByID, eq.id))
    if type(name) ~= "string" or name == "" then name = Plain(Call(_G.GetItemInfo, eq.id)) end
    if type(name) ~= "string" or name == "" then return nil end
    return name
end

local function VerdictLine(tt, cmp, label)
    local prefix = label and (label .. ": ") or ""
    local sd = math.sqrt(cmp.var or 0)
    local slot = cmp.slot and ("statt " .. SlotName(cmp.slot)) or ""
    if cmp.same then
        Line(tt, prefix .. "angelegt")
        return false
    end
    if math.abs(cmp.gain) <= SR.SIGMA * sd then
        Line(tt, prefix .. "kein messbarer Unterschied (" .. slot .. ")")
        return false
    end
    local better = cmp.gain > 0
    local col = better and (C.greenBright or C.green) or (C.redBright or C.red)
    -- 1.1.18.0: wogegen verglichen wird, mit dem Namen aus dem Client
    -- ("Besser als Stolperläufer-Latzhose (Beine)"); ohne Namen wie bisher.
    local against = ReplacedName(cmp)
    local text = prefix .. (better and "Besser" or "Schlechter") .. " als "
    if against then
        text = text .. against .. " (" .. SlotName(cmp.slot) .. ")"
    else
        text = text .. "angelegt"
        if slot ~= "" then text = text .. " (" .. slot .. ")" end
    end
    text = text .. ": Wert " .. Signed(cmp.gain)
    if sd > 0 then text = text .. " (±" .. SR.Num(sd) .. ")" end
    Line(tt, text, col)
    return true
end

-- Zwei Zeilen darunter: was die Zahl bedeutet und woher sie kommt.
-- 1.1.18.0, zweite Rueckmeldung: erst die Gruende (dafuer, dagegen, was
-- nicht zaehlt), dann in einem Satz, was die Zahl ist.
local function ExplainLines(tt, entry, suffixId, cmp, ep, refName, what)
    for _, text in ipairs(SR.ReasonLines(entry, suffixId, cmp, ep, what)) do Line(tt, text) end
    Line(tt, "Wert " .. Signed(cmp.gain) .. " = so viel " .. (what == "deine Heilung" and "Heilung" or "Schaden")
        .. " wie " .. SR.Num(math.abs(cmp.gain)) .. " " .. refName
        .. (cmp.gain >= 0 and " mehr" or " weniger") .. ".")
    if SR.ReplacedEnchanted(cmp) then
        Line(tt, "Verzauberung des Angelegten nicht mitgerechnet.")
    end
end

function SR.TooltipLines(tt, itemId, suffixId)
    local r = SR.Active()
    if not r then return false end
    local entry = SR.Item(itemId)
    if not entry or not SR.Wearable(entry) then return false end

    local st = SR.Staleness(r)
    -- 1.1.24.0: mit Profilen nennt die Kopfzeile, welches gilt.
    local head = "Sim: " .. (r.title or "?")
    if type(r.profile) == "string" and #SR.OtherProfiles(r) > 0 then
        head = "Sim „" .. r.profile .. "“: " .. (r.title or "?")
    end
    if st and st.stale then head = head .. " – veraltet" end
    Line(tt, head, (st and st.stale) and (C.goldBright or C.gold) or C.textMuted)

    local refName = SR.REF_NAMES[r.ref] or r.ref or "?"
    local split = type(r.split) == "table" and type(r.split.off) == "table" and type(r.split.def) == "table"
    local first
    if split then
        local a = SR.CompareWith(entry, itemId, suffixId, r.split.off, r.split.offSe)
        local b = SR.CompareWith(entry, itemId, suffixId, r.split.def, r.split.defSe)
        first = a or b
        local clear = false
        if a and not a.unknown and VerdictLine(tt, a, "Bedrohung") then
            clear = true
            for _, text in ipairs(SR.ReasonLines(entry, suffixId, a, r.split.off)) do Line(tt, text) end
        end
        if b and not b.unknown and VerdictLine(tt, b, "Überleben") then
            clear = true
            for _, text in ipairs(SR.ReasonLines(entry, suffixId, b, r.split.def)) do Line(tt, text) end
        end
        if clear then
            Line(tt, "Wert = Bedrohung gerechnet in " .. refName .. ", Überleben in "
                .. (SR.STAT_NAMES.Armor) .. ".")
            if SR.ReplacedEnchanted(a or b) then
                Line(tt, "Verzauberung des Angelegten nicht mitgerechnet.")
            end
        end
    else
        first = SR.CompareWith(entry, itemId, suffixId, r.ep, r.se)
        if first and not first.unknown and VerdictLine(tt, first, nil) then
            ExplainLines(tt, entry, suffixId, first, r.ep, refName,
                r.ref == "HealingPower" and "deine Heilung" or "deinen Schaden")
        end
    end
    if not first or first.unknown then
        Line(tt, "Angelegt: keine Werte von wowsims – kein Vergleich")
    end
    if first and first.suffix then
        Line(tt, "Zufallswerte unbekannt – nur die festen Werte gezählt")
    end
    local b = SR.Bulk(itemId, suffixId, r)
    if b then
        local se = type(b.se) == "number" and b.se or 0
        if math.abs(b.pct) <= SR.SIGMA * se then
            Line(tt, "Im Sim gemessen: kein messbarer Unterschied (mit Effekten und Setboni)")
        else
            local better = b.pct > 0
            local text = "Im Sim gemessen: " .. Signed(b.pct, 2) .. " % Schaden"
            if se > 0 then text = text .. " (±" .. SR.Num(se, 2) .. ")" end
            Line(tt, text .. " – mit Effekten und Setboni",
                better and (C.greenBright or C.green) or (C.redBright or C.red))
        end
    elseif entry.effect or entry.set then
        local what = (entry.effect and entry.set) and "Effekt und Setbonus"
            or (entry.effect and "Effekt" or "Setbonus")
        if SR.Queued(itemId, suffixId) then
            Line(tt, what .. " nicht bewertet – der nächste Sim in der Companion misst ihn mit")
        else
            Line(tt, what .. " nicht bewertet")
        end
    end
    return true
end

local function OnItem(tt, data)
    if tt ~= _G.GameTooltip and tt ~= _G.ItemRefTooltip then return end
    if tt.IsForbidden and tt:IsForbidden() then return end
    local link
    if tt.GetItem then
        local ok, _, l = pcall(tt.GetItem, tt)
        link = ok and Plain(l) or nil
    end
    local id, suffix = SR.ParseLink(link)
    if not id then
        id = type(data) == "table" and Plain(data.id) or nil
        suffix = 0
    end
    if type(id) ~= "number" then return end
    SR.TooltipLines(tt, id, suffix)
end
SR.OnItem = OnItem

function SR.HookTooltips()
    if SR._hooked then return end
    SR._hooked = true
    local tdp, e = _G.TooltipDataProcessor, _G.Enum and _G.Enum.TooltipDataType
    if tdp and tdp.AddTooltipPostCall and e and e.Item then
        pcall(tdp.AddTooltipPostCall, e.Item, WeintCodex.Measured("Sim im Tooltip", OnItem))
    else
        for _, n in ipairs({ "GameTooltip", "ItemRefTooltip" }) do
            local tt = _G[n]
            if type(tt) == "table" and tt.HookScript then
                tt:HookScript("OnTooltipSetItem", function(self) OnItem(self) end)
            end
        end
    end
end

--------------------------------------------------
-- Stand fuer /wc sim und die Einstellungen
--------------------------------------------------

function SR.StatusLines()
    local lines = {}
    local r = SR.Result()
    if not r then
        if SR.File() then lines[1] = "Noch kein Sim-Ergebnis für diesen Charakter." end
        return lines
    end
    local when = (_G.date and type(r.at) == "number") and _G.date("%d.%m.%Y %H:%M", r.at) or "?"
    local others = SR.OtherProfiles(r)
    if #others > 0 and type(r.profile) == "string" then
        lines[#lines + 1] = "Sim-Profil „" .. r.profile .. "“: " .. (r.title or "?") .. ", " .. when .. "."
        lines[#lines + 1] = "Weitere Profile: " .. table.concat(others, ", ")
            .. " – gewählt wird nach deinen gelernten Talenten."
    else
        lines[#lines + 1] = "Letzter Sim: " .. (r.title or "?") .. ", " .. when .. "."
    end
    local s = SR.Staleness(r)
    if s and s.stale then
        local bits = {}
        if s.slots > 0 then bits[#bits + 1] = SR.SlotText(s, 6) end
        if s.talents then bits[#bits + 1] = "Talente geändert" end
        if s.hunter == "changed" then bits[#bits + 1] = "Tier, Munition oder Köcher geändert" end
        -- Der Fingerabdruck weicht ab, Teile und Talente nicht: dann sind es
        -- die Angaben am Gegenstand selbst.
        if #bits == 0 and s.hunter == false then bits[#bits + 1] = "Verzauberung oder Zufallswerte geändert" end
        lines[#lines + 1] = "Veraltet" .. (#bits > 0 and (": " .. table.concat(bits, ", ")) or "")
            .. " – in der Companion unter „Sim“ neu rechnen."
    end
    if not SR.File().items then
        lines[#lines + 1] = "Die Companion hat keine Gegenstandswerte mitgeschickt – Tooltip-Vergleiche erst nach einem neuen Sim."
    end
    return lines
end

--------------------------------------------------
-- Ereignisse
--------------------------------------------------

local ev = CreateFrame("Frame")
SR.events = ev
pcall(ev.RegisterEvent, ev, "PLAYER_ENTERING_WORLD")
pcall(ev.RegisterEvent, ev, "PLAYER_EQUIPMENT_CHANGED")
-- 1.1.24.0: neue Talente sind ein Grund fuer den Hinweis (modules/simprompt.lua).
pcall(ev.RegisterEvent, ev, "TRAIT_CONFIG_UPDATED")
pcall(ev.RegisterEvent, ev, "CHARACTER_POINTS_CHANGED")
-- 1.1.29.0: zaehlt mit, wie lange neue Teile getragen werden. Erreicht eines
-- die Grenze, kommt der Hinweis mitten in der Sitzung - vorher nur beim
-- Einloggen oder im Moment des Anlegens.
function SR.Tick()
    if SR.TrackWorn(SR.WORN_TICK) then SR.Remind() end
end
SR.ticker = false
local pending = false
ev:SetScript("OnEvent", WeintCodex.Measured("Sim-Ergebnis", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then
        SR.HookTooltips()
        local tm = _G.C_Timer
        if not SR.ticker and tm and tm.NewTicker then
            SR.ticker = tm.NewTicker(SR.WORN_TICK, WeintCodex.Measured("Sim-Tragezeit", SR.Tick)) or true
        end
    end
    if pending then return end
    pending = true
    local t = _G.C_Timer
    -- Spaeter als die Anfrage (8 s + 2 s), damit der Fingerabdruck steht.
    local delay = event == "PLAYER_ENTERING_WORLD" and 20 or 5
    if t and t.After then
        t.After(delay, function() pending = false; SR.Remind() end)
    else
        pending = false
        SR.Remind()
    end
end))
