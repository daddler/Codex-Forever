--------------------------------------------------
-- WeintCodex :: Oberflaeche - Erinnerungen
--------------------------------------------------
-- Was frueher WeakAuras konnte, soweit der 12.x-Client es noch zulaesst
-- (Beta-Test: "wie damals WeakAuras, heute Reminder"). WeakAuras selbst
-- ist fuer Midnight eingestellt: Bedingungen, Aktionen und Ausloeser
-- lassen sich mit geheimen Werten nicht mehr bauen.
--
-- VIER TEILE, EIN REGELWERK. Jede Regel ist eine kleine Tabelle
-- ({ kind = ..., spell = ... }); was sie tut, haengt an ihrer Art:
--
--   buff      "Kampfschrei fehlt"      - Erinnerung, solange der Buff fehlt
--   weapon    "Waffengift fehlt"       - Waffe ohne Verzauberung / laeuft ab
--   pet       "Begleiter fehlt"        - er war da und ist weg
--   happy     "Begleiter unglücklich"  - Laune des Jaegerbegleiters unter
--                                        der Schwelle (6.13.1.0)
--   proc      Symbol, solange ein eigener Buff/Proc laeuft
--   cooldown  Symbol mit Abklingzeit einer Faehigkeit
--   ammo      "Munition knapp"         - angelegte Munition unter der Menge
--   item      "Vorrat knapp"           - ein Gegenstand unter der Menge
--
-- WAS GEHT UND WAS NICHT. Ausserhalb des Kampfes ist alles lesbar -
-- Erinnerungen sind deshalb zuverlaessig. Im Kampf kann der Client Auren
-- und Abklingzeiten geheim nennen: Symbole und Uhren bekommen den Wert
-- durchgereicht (der Client zeichnet ihn), aber Lua entscheidet nichts
-- danach. Heisst: Erinnerungen ruhen im Kampf (einstellbar), Procs und
-- Abklingzeiten zeigen, was der Client herausgibt - nennt er eine Aura
-- nur geheim, bleibt ihr Symbol aus, statt zu raten.
--
-- KEIN BESTAND OHNE HERKUNFT. Bis 6.26.12.0 gab es keine eingebaute Liste
-- von Zauber-IDs. Seit 6.26.13.0 (Beta-Test: "fuer alle Klassen
-- vernuenftige Reminder") schlaegt jede Klasse ihre Dauerbuffs vor
-- (R.CLASS_BUFFS) - IDs aus Classic, dieselben wie im Lehrerbestand
-- (data/trainer.lua, Art `classic`). Sie gelten nur, wenn der Client sagt,
-- dass der Charakter einen davon gelernt hat (`learned`); kennt der Client
-- die ID nicht, gilt die Regel nicht - nie eine geratene Erinnerung.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIReminders = {}

local R = WeintCodex.UIReminders
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "reminders"

local defaults = {
    showReminders = true,
    showProcs     = true,
    showCooldowns = true,
    remindInCombat = false,   -- Erinnerungen auch im Kampf (wenn lesbar)
    where         = "all",    -- all | group | instance
    iconSize      = 36,       -- Procs
    cdSize        = 32,       -- Abklingzeiten
    weaponMinutes = 5,        -- "laeuft ab" ab so vielen Minuten Rest
    rules         = nil,      -- nil: Vorschlaege der Klasse
    -- 6.27.0.0 (Beta-Test: "Essensbuff 5 % EP in der Levelphase ... items in
    -- der Tasche scannen, die einen nuetzlichen Buff haben"):
    bagFood       = true,     -- Essen mit Buff in der Tasche, Buff fehlt
    -- 1.0.5.18 (Wunsch: eigene Kategorie "Essen", ab Werk an; "in einer
    -- Ruhezone funktioniert es nicht richtig"): eigene Schalter, unabhaengig
    -- von den allgemeinen Sperren der Erinnerungen.
    foodResting   = true,     -- auch in Stadt und Gasthaus (ruhend)
    foodWhere     = "all",    -- all | group | instance
    foodOnTarget  = false,    -- erst mit Gegner im Ziel
    foodPreferXp  = true,     -- beim Leveln Erfahrungsessen nennen
    bagElixir     = false,    -- Elixiere, Flaeschchen, Rollen in der Tasche
    -- 6.27.3.0 (Beta-Test: "Skalierung geht nicht ... Transparenz ... an
    -- ruhigen Orten wie Stadt, Gasthaus nichts sichtbar"):
    bannerScale   = 100,      -- Groesse der Erinnerungen in Prozent
    alpha         = 100,      -- Deckkraft von Erinnerungen und Symbolen in Prozent
    hideResting   = false,    -- in Stadt und Gasthaus (ruhend) nichts zeigen
    -- Buffzeiten aus Zaubern (ui/bufftimes.lua, Beta-Test Paladin: Siegel):
    castTimes     = true,     -- eigene Buffs aus dem Wirken mit Uhr
    castMissing   = true,     -- im Kampf "fehlt" (grau mit "!")
    castSize      = 28,       -- Symbolgroesse
    echoStacks    = true,     -- 1.1.38.0: Paladin, Stapel des Echos am Siegel
    summonTimes   = false,    -- 1.0.7.0: Beschwoerungen (Falken) in eigener Reihe, ab Werk aus
    -- 1.0.3.9 (Spielerwunsch: "Erinnerung, wenn ich einen Talentpunkt
    -- vergeben kann"):
    talentPoints  = true,
    trackRemind   = true,    -- Kraeuter-/Mineraliensuche aus (1.0.5.69)
    groupBuffs    = true,
    soulstone     = true,    -- 1.0.16.5: Hexenmeister in Gruppe, kein Seelenstein vergeben    -- dein Gruppenbuff fehlt einem Mitspieler (1.0.5.69)
    -- 1.0.4.1 (Wunsch: "Buff-Erinnerungen erst, wenn man einen Gegner ins
    -- Visier nimmt"): Buffs und Essen nur mit angreifbarem Ziel.
    buffsOnTarget = false,
    -- 1.1.39.0 (ui/reminderextra.lua), ab Werk aus:
    remindStones  = false,    -- kein Gesundheits-/Manastein dabei
    remindGear    = false,    -- Angel oder keine Waffe in der Hand, Argentumdaemmerung
}
R.DEFAULTS = defaults

local function Opt(k) return K.Get(KEY, k) end

--------------------------------------------------
-- Regeln
--------------------------------------------------

R.KINDS = {
    { value = "buff",     text = "Buff fehlt" },
    { value = "weapon",   text = "Waffe ohne Verzauberung" },
    { value = "oil",      text = "Zauberöl auf der Waffe" },
    { value = "stone",    text = "Feuer- oder Zauberstein auf der Waffe" },
    { value = "pet",      text = "Begleiter fehlt" },
    { value = "happy",    text = "Begleiter nicht glücklich" },
    { value = "proc",     text = "Buff/Proc anzeigen" },
    { value = "cooldown", text = "Abklingzeit anzeigen" },
    { value = "ammo",     text = "Munition knapp" },
    { value = "item",     text = "Vorrat knapp (Gegenstand)" },
}
local KIND_TEXT = {}
for _, k in ipairs(R.KINDS) do KIND_TEXT[k.value] = k.text end
R.KIND_TEXT = KIND_TEXT

-- Braucht die Art einen Zauber?
function R.NeedsSpell(kind)
    return kind == "buff" or kind == "proc" or kind == "cooldown"
end

-- Braucht die Art einen Gegenstand / eine Mindestmenge? (6.6.0.6)
function R.NeedsItem(kind) return kind == "item" end
function R.NeedsAmount(kind) return kind == "ammo" or kind == "item" end
-- Ohne Angabe: ein Stapel Pfeile/Kugeln (200), bei Vorrat "gar keiner mehr".
R.DEFAULT_MIN = { ammo = 200, item = 1 }

-- Laune des Begleiters (6.13.1.0, Beta-Test als Jaeger: "sehen, wie
-- gluecklich mein Pet ist ... am besten als Reminder"). `below`: erinnern,
-- solange die Laune darunter liegt - 3 "nicht gluecklich" (Standard),
-- 2 "ungluecklich". Die Laune selbst: UIKit.PetHappiness.
R.HAPPY_BELOW = {
    { value = 3, text = "nicht glücklich" },
    { value = 2, text = "unglücklich" },
}
R.DEFAULT_BELOW = 3
local function Below(rule)
    local b = tonumber(rule.below)
    return (b == 2 or b == 3) and b or R.DEFAULT_BELOW
end

local function PlayerClass()
    -- Nicht `_G.UnitClass and _G.UnitClass(...)`: das `and` kappt auf EINEN
    -- Rueckgabewert, die Klasse (der zweite) kam nie an.
    if not _G.UnitClass then return nil end
    local _, class = _G.UnitClass("player")
    return K.Plain(class)
end

-- Dauerbuffs je Klasse (6.26.13.0). `any`: einer davon genuegt (Raenge
-- heissen gleich - die Aura wird auch ueber den Namen gefunden; bei
-- Ruestungen, Aspekten, Segen und Auren zaehlt jede der Reihe). `label`:
-- der Text der Erinnerung, wenn es mehrere gibt. Krieger und Schurke haben
-- keinen Buff, den man ausserhalb des Kampfes halten koennte (Schlachtruf
-- kostet Wut) - sie bekommen nur, was ohne Zauber geht.
R.CLASS_BUFFS = {
    MAGE    = { { any = { 1459 } },
                { any = { 6117, 7302, 168 }, label = "Rüstung (Frost, Eis oder Magie)" } },
    PRIEST  = { { any = { 1243 } }, { any = { 588 } } },
    DRUID   = { { any = { 1126 } } },
    PALADIN = { { any = { 19740, 19742, 20217 }, label = "Segen" },
                { any = { 465, 7294, 19746, 19876, 19888, 19891 }, label = "Aura" } },
    WARLOCK = { { any = { 706, 687 }, label = "Dämonenrüstung oder Dämonenhaut" } },
    HUNTER  = { { any = { 13165, 13163, 5118, 13159, 20043, 13161 }, label = "Aspekt" } },
    -- 6.27.2.1 (Beta-Test: "Wasserschild wird nicht erkannt, verlangt
    -- Blitzschlagschild"): eines der beiden Schilde genuegt (R.ALSO).
    SHAMAN  = { { any = { 324 }, label = "Blitzschlagschild oder Wasserschild" } },
}
-- 6.117.0.0: Zorn der Gerechtigkeit nur fuer den Paladin als Tank.
table.insert(R.CLASS_BUFFS.PALADIN, { any = { 25780 }, role = "TANK" })

-- 6.117.0.0 (Beta-Test: "Aspekt des Falken fehlt" beim frischen Jaeger -
-- erst ab Stufe 10 lernbar): Waffe und Begleiter erinnern erst, wenn der
-- Charakter das Noetige kann. `any`: einer der Zauber gelernt (IDs aus
-- Classic, Art classic; auch ueber den Namen), `level`: ab dieser Stufe
-- (Gifte des Schurken kommen in Classic mit Stufe 20 ueber eine Quest).
R.KIND_NEEDS = {
    HUNTER  = { pet = { any = { 883, 1515 } }, happy = { any = { 883, 1515 } } },
    WARLOCK = { pet = { any = { 688, 697, 712, 691 } } },
    SHAMAN  = { weapon = { any = { 8017, 8024, 8033, 8232 } } },
    ROGUE   = { weapon = { level = 20 } },
}

-- Zauberoele (Verzauberkunst), staerkstes zuerst. IDs aus Classic
-- (Art classic) - auf Forever nicht gemessen; ein Oel, das der Client nicht
-- kennt, zaehlt schlicht nicht (GetItemCount 0).
R.OILS = {
    20749, -- Hervorragendes Zauberoel
    20748, -- Hervorragendes Manaoel
    20750, -- Zauberoel
    20747, -- Geringes Manaoel
    20746, -- Geringes Zauberoel
    20745, -- Schwaches Manaoel
    20744, -- Schwaches Zauberoel
}
R.OIL_CLASSES = { MAGE = true, PRIEST = true, WARLOCK = true, DRUID = true, PALADIN = true }

-- Vorschlaege je Klasse.
function R.Suggestions(class)
    class = class or PlayerClass()
    local out = {}
    if class == "ROGUE" then
        out = { { kind = "weapon", hand = "main" }, { kind = "weapon", hand = "off" } }
    elseif class == "SHAMAN" then
        out = { { kind = "weapon", hand = "main" } }
    elseif class == "HUNTER" then
        out = { { kind = "pet" }, { kind = "ammo", min = R.DEFAULT_MIN.ammo },
                { kind = "happy", below = R.DEFAULT_BELOW } }
    elseif class == "WARLOCK" then
        out = { { kind = "pet" }, { kind = "weapon", hand = "main", stone = true } }
    end
    -- 6.33.3.0 (Beta-Test): Zauberoele der Verzauberer staerken Schaden
    -- und Heilung - fuer Zauberwirker eine Waffenverzauberung wie Gifte.
    -- Erinnert wird nur, wenn ein Oel in der Tasche liegt (R.OILS).
    if R.OIL_CLASSES[class] then
        out[#out + 1] = { kind = "weapon", hand = "main", oil = true }
    end
    for _, b in ipairs(R.CLASS_BUFFS[class] or {}) do
        local any = {}
        for i, id in ipairs(b.any) do any[i] = tostring(id) end
        out[#out + 1] = { kind = "buff", spell = any[1], any = any, label = b.label, learned = true, role = b.role }
    end
    for _, r in ipairs(out) do r.class = class end
    return out
end

--------------------------------------------------
-- Fuer wen gilt eine Regel?
--------------------------------------------------
-- 6.6.0.5, Beta-Test: "Ich habe auf meinen Jaeger eingeloggt und bekomme
-- weiterhin den Reminder, meinen Schlachtruf zu setzen." Die Einstellungen
-- gelten fuer den ganzen Account - eine Regel des Kriegers erinnerte also
-- jeden Twink. Seitdem traegt jede neue Regel die Klasse, auf der sie
-- angelegt wurde (`class`), oder R.ALL ("alle Klassen", etwa fuer einen
-- Buff, den andere geben).
--
-- Regeln von vorher haben keine Klasse. Fuer sie entscheidet, was der
-- Client sagt: ein Zauber gilt, wenn der Charakter ihn kennt; einer, den
-- er nicht kennt (oder der sich nicht einmal aufloesen laesst - Namen
-- loest der Client nur fuer bekannte Zauber auf), gilt nicht. Waffe,
-- Begleiter, Laune und Munition gelten, wo sie Vorschlag der Klasse sind
-- (bis 6.13.1.0 galt der Begleiter ueberall - Beta-Test: "Begleiter fehlt"
-- stand auch beim Krieger in der Liste). Kann der Client gar nicht sagen,
-- was bekannt ist, gilt die Regel - "weiss nicht" ist nicht "gilt nicht".
R.ALL = "*"
-- Arten, die an der Klasse haengen: ohne `class` gelten sie nur dort, wo
-- die Klasse sie vorschlaegt.
R.CLASS_KINDS = { weapon = true, pet = true, happy = true, ammo = true }

local function CanAskSpells()
    local sb = _G.C_SpellBook
    local TR = WeintCodex.Trainer
    return ((sb and (sb.IsSpellKnown or sb.IsSpellInSpellBook)) or _G.IsPlayerSpell or _G.IsSpellKnown)
        and TR and TR.Known and true or false
end

-- true / false / nil (der Client kann es nicht sagen).
local function SpellKnown(id)
    if not CanAskSpells() then return nil end
    return WeintCodex.Trainer.Known(id)
end
R._SpellKnown = SpellKnown

-- Hat der Charakter einen Zauber der Regel gelernt? true / false / nil.
-- 6.69.2.0 (Beta-Test: "Es wird nicht an Daemonenhaut erinnert"): die
-- Regel nennt Rang 1 (687); wer Rang 2 (696) gelernt hat, "kennt" Rang 1
-- fuer das Spiel nicht mehr - die Regel galt als nicht gelernt und
-- schwieg. Darum auch ueber den Namen: das Spiel loest einen Zaubernamen
-- nur zu einem Zauber auf, den der Charakter hat (hoechster Rang).
function R.KnownByName(id)
    local cs = _G.C_Spell
    if not (cs and cs.GetSpellInfo) then return false end
    local ok, info = pcall(cs.GetSpellInfo, id)
    local name = ok and type(info) == "table" and K.Plain(info.name) or nil
    if type(name) ~= "string" or name == "" then return false end
    local ok2, mine = pcall(cs.GetSpellInfo, name)
    local mid = ok2 and type(mine) == "table" and K.Plain(mine.spellID) or nil
    return type(mid) == "number" and SpellKnown(mid) == true
end

-- 6.117.0.0: ein Zauber, den der Lehrer erst ab einer hoeheren Stufe
-- lehrt, ist nicht gelernt - egal, was der Client sagt (das Zauberbuch
-- zeigt kuenftige Zauber schon an; "Aspekt des Falken fehlt" auf Stufe 1).
local function PlayerLevel()
    local l = K.Plain(_G.UnitLevel and _G.UnitLevel("player"))
    return type(l) == "number" and l or nil
end

function R.TooLow(id, class)
    local T = WeintCodex.TrainerData
    local need = T and T.SpellLevel and T.SpellLevel(class or PlayerClass(), id)
    local lvl = PlayerLevel()
    return type(need) == "number" and type(lvl) == "number" and lvl < need
end

function R.LearnedAny(list, class)
    if not CanAskSpells() then return nil end
    for _, t in ipairs(list) do
        local id = tonumber(t)
        if id and not R.TooLow(id, class) and (SpellKnown(id) or R.KnownByName(id)) then return true end
    end
    return false
end

function R.Learned(rule)
    return R.LearnedAny(rule.any or { rule.spell }, rule.class)
end

-- Kann der Charakter, was Waffe/Begleiter voraussetzen? false = nein.
function R.KindReady(rule, class)
    class = class or rule.class or PlayerClass()
    local need = R.KIND_NEEDS[class] and R.KIND_NEEDS[class][rule.kind]
    if not need or rule.oil or rule.stone then return true end
    if need.level then
        local lvl = PlayerLevel()
        if type(lvl) == "number" and lvl < need.level then return false end
    end
    if need.any and R.LearnedAny(need.any, class) == false then return false end
    return true
end

-- Ab welcher Stufe eine Regel der eigenen Klasse greift, wenn es nur an
-- der Stufe liegt (6.118.0.0: in der Liste ausgegraut "ab Stufe N").
-- nil = Stufe reicht schon oder ist unbekannt.
function R.UnlockLevel(rule, class)
    class = class or PlayerClass()
    if rule.class and rule.class ~= R.ALL and rule.class ~= class then return nil end
    local lvl = PlayerLevel()
    if type(lvl) ~= "number" then return nil end
    local T = WeintCodex.TrainerData
    local function MinLevel(list)
        local best
        for _, t in ipairs(list or {}) do
            local id = tonumber(t) or R.TrainerIdByName(t, class)
            local n = id and T and T.SpellLevel and T.SpellLevel(class, id)
            if type(n) == "number" and (not best or n < best) then best = n end
        end
        return best
    end
    local need
    if rule.kind == "buff" and (rule.learned or R.AllTooLow(rule, class)) then
        need = MinLevel(rule.any or { rule.spell })
    elseif R.CLASS_KINDS[rule.kind] and not rule.oil and not rule.stone then
        local kn = R.KIND_NEEDS[class] and R.KIND_NEEDS[class][rule.kind]
        need = kn and (kn.level or MinLevel(kn.any))
    end
    if type(need) == "number" and lvl < need then return need end
    return nil
end

-- 1.0.14.8 (Beta-Test: "Inneres Feuer fehlt" auf Stufe 8, gelehrt ab
-- 12): die Stufe gilt fuer jede Buff-Regel, nicht nur fuer Vorschlaege
-- mit `learned` - auch eigene und aeltere Regeln. Nur wenn der
-- Lehrerbestand der eigenen Klasse ALLE genannten Zauber erst spaeter
-- lehrt; unbekannte Zauber oder fremde Buffs bleiben unberuehrt.
-- Name -> Nummer ueber den Lehrerbestand der Klasse (der Client loest
-- Namen nur fuer bekannte Zauber auf - genau die fehlen hier). Fester
-- Speicher je Klasse, einmal gebaut; Namen, die noch nicht geladen sind,
-- bleiben unbekannt (kein Eintrag, naechster Blick fragt wieder).
local nameIds = {}
function R.TrainerIdByName(name, class)
    class = class or PlayerClass()
    local T = WeintCodex.TrainerData
    local c = T and T.CLASSES and class and T.CLASSES[class]
    local cs = _G.C_Spell
    if type(name) ~= "string" or not c or not (cs and cs.GetSpellName) then return nil end
    local map = nameIds[class]
    if not map then map = {} nameIds[class] = map end
    local hit = map[name]
    if hit ~= nil then return hit or nil end
    -- niedrigster Rang je Name (alle Raenge heissen gleich)
    local lv, missing = {}, false
    for level, list in pairs(c.spells) do
        for _, sp in ipairs(list) do
            local ok, n = pcall(cs.GetSpellName, sp.id)
            n = ok and K.Plain(n) or nil
            if type(n) == "string" and n ~= "" then
                if not lv[n] or level < lv[n] then lv[n] = level map[n] = sp.id end
            else
                missing = true
            end
        end
    end
    -- kein Lehrerzauber dieses Namens: merken, aber nur wenn alle Namen da waren
    if not map[name] and not missing then map[name] = false end
    return map[name] or nil
end

function R.AllTooLow(rule, class)
    if rule.kind ~= "buff" then return false end
    if rule.class == R.ALL then return false end
    local any = 0
    for _, t in ipairs(rule.any or { rule.spell }) do
        local id = tonumber(t) or R.TrainerIdByName(t, class)
        if not (id and R.TooLow(id, class)) then return false end
        any = any + 1
    end
    return any > 0
end

function R.Applies(rule, class)
    if rule.learned and R.Learned(rule) == false then return false end
    if R.AllTooLow(rule, class) then return false end
    if R.CLASS_KINDS[rule.kind] and not R.KindReady(rule, class) then return false end
    if rule.role then
        local PB = WeintCodex.UIPaladinBuffs
        local role = PB and PB.RoleOf and PB.RoleOf("player", class or PlayerClass())
        if role and role ~= rule.role then return false end
    end
    if rule.class == R.ALL then return true end
    class = class or PlayerClass()
    if rule.class then return class == nil or rule.class == class end
    if R.NeedsSpell(rule.kind) then
        local sp = R.Resolve(rule.spell)
        local id = sp and sp.id
        if not id then return not CanAskSpells() end
        return SpellKnown(id) ~= false
    elseif R.CLASS_KINDS[rule.kind] then
        for _, sg in ipairs(R.Suggestions(class)) do
            if sg.kind == rule.kind and (rule.kind ~= "weapon" or (sg.hand == rule.hand
                and (sg.oil and true or false) == (rule.oil and true or false)
                and (sg.stone and true or false) == (rule.stone and true or false))) then return true end
        end
        return false
    end
    return true
end

-- Die Regeln, die fuer diesen Charakter gelten.
function R.Here()
    local out = {}
    for _, rule in ipairs(R.Rules()) do
        if R.Applies(rule) then out[#out + 1] = rule end
    end
    return out
end

function R.Rules()
    local r = Opt("rules")
    if type(r) == "table" then return r end
    return R.Suggestions()
end

-- 6.118.1.0 (Beta-Test: neuer Schamane, "keine Erinnerungen in der Liste"):
-- die Regeln gelten fuer den Account; wer schon Regeln hatte, bekam die
-- Vorschlaege einer neuen Klasse nie. Einmal je Klasse kommen sie dazu,
-- wenn es fuer sie noch keine Regel gibt - geloeschte bleiben geloescht.
function R.SeedClass(list, class)
    if type(list) ~= "table" then return false end
    class = class or PlayerClass()
    if not class then return false end
    local seeded = Opt("seeded")
    if type(seeded) == "table" and seeded[class] then return false end
    seeded = type(seeded) == "table" and seeded or {}
    local has = false
    for _, rule in ipairs(list) do if rule.class == class then has = true break end end
    if not has then
        for _, sg in ipairs(R.Suggestions(class)) do list[#list + 1] = sg end
    end
    seeded[class] = true
    K.Set(KEY, "seeded", seeded)
    K.Set(KEY, "rules", list)
    return not has
end

-- 1.1.10.0 (Hexenmeister: "Feuerstein ... die Namen vertauscht"; Wunsch:
-- "dass alles separat gemessen wird"): die Regel "Feuer- oder Zauberstein"
-- kommt einmal je Account zu den Regeln eines Hexenmeisters, der schon
-- Regeln hat (SeedClass greift fuer ihn nicht mehr). Geloescht bleibt sie
-- geloescht.
function R.SeedStone(list, class)
    if type(list) ~= "table" then return false end
    class = class or PlayerClass()
    if class ~= "WARLOCK" or Opt("seededStone") then return false end
    local has = false
    for _, rule in ipairs(list) do
        if rule.kind == "weapon" and rule.stone then has = true break end
    end
    if not has then list[#list + 1] = { kind = "weapon", hand = "main", stone = true, class = "WARLOCK" } end
    K.Set(KEY, "seededStone", true)
    K.Set(KEY, "rules", list)
    return not has
end

local function CopyRules(list)
    local out = {}
    for i, rule in ipairs(list) do
        local c = {}
        for k, v in pairs(rule) do c[k] = v end
        out[i] = c
    end
    return out
end

function R.SetRules(list) K.Set(KEY, "rules", CopyRules(list)) end

function R.AddRule(rule)
    local list = CopyRules(R.Rules())
    list[#list + 1] = rule
    R.SetRules(list)
end

-- Vorschlaege ERGAENZEN, nie ersetzen: in 6.4.0.1 loeschte "Für meine
-- Klasse" beim Krieger (keine Vorschlaege) den selbst angelegten
-- Schlachtruf. Was schon da ist (gleiche Art, gleiche Hand), kommt nicht
-- doppelt. Gibt zurueck, wie viele neu dazukamen und wie viele die Klasse
-- ueberhaupt hat.
local function SameRule(a, b)
    -- Eine alte Regel ohne Klasse zaehlt als dieselbe (sonst kaeme die
    -- Waffe des Schurken doppelt).
    return a.kind == b.kind and a.hand == b.hand and a.spell == b.spell and a.item == b.item
        and (a.oil and true or false) == (b.oil and true or false)
        and (a.stone and true or false) == (b.stone and true or false)
        and (a.class == b.class or a.class == nil or b.class == nil)
end

function R.AddSuggestions(class)
    local sugg = R.Suggestions(class)
    local list = CopyRules(R.Rules())
    local added = 0
    for _, s in ipairs(sugg) do
        local found = false
        for _, r in ipairs(list) do
            if SameRule(r, s) then found = true break end
        end
        if not found then
            list[#list + 1] = s
            added = added + 1
        end
    end
    if added > 0 then R.SetRules(list) end
    return added, #sugg
end

function R.RemoveRule(i)
    local list = CopyRules(R.Rules())
    table.remove(list, i)
    R.SetRules(list)
end

--------------------------------------------------
-- Zauber: Name oder ID -> { id, name, icon }
--------------------------------------------------

-- Aufgeloeste Zauber merken: jede Aufloesung kostet einen Text (trim),
-- eine Abfrage beim Client (eine neue Tabelle) und das Ergebnis - und
-- sie lief bei jedem Ereignis fuer jede Regel. Gemerkt wird nur, was der
-- Client kennt; SPELLS_CHANGED (neu gelernt) und das Laden leeren.
local resolved = {}
function R.ClearCache() wipe(resolved) end

function R.Resolve(text)
    if type(text) ~= "string" or text == "" then return nil end
    local hit = resolved[text]
    if hit then return hit end
    local sp = R.ResolveUncached(text)
    if sp and sp.id then resolved[text] = sp end
    return sp
end

function R.ResolveUncached(text)
    if type(text) ~= "string" or text == "" then return nil end
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    local key = text:match("^%d+$") and (text + 0) or text
    local ok, info = pcall(function()
        if _G.C_Spell and _G.C_Spell.GetSpellInfo then return _G.C_Spell.GetSpellInfo(key) end
        if _G.GetSpellInfo then
            local name, _, icon, _, _, _, id = _G.GetSpellInfo(key)
            if name then return { name = name, iconID = icon, spellID = id } end
        end
        return nil
    end)
    if not ok or type(info) ~= "table" then
        -- Unbekannt: der eingegebene Name bleibt, als Name einer Aura
        -- (Buffs heissen oft wie ihr Zauber, sind aber nicht immer einer).
        return { name = type(key) == "string" and key or nil, id = type(key) == "number" and key or nil }
    end
    return { id = K.Plain(info.spellID) or (type(key) == "number" and key or nil),
             name = K.Plain(info.name) or text, icon = K.Plain(info.iconID) }
end

--------------------------------------------------
-- Was der Client sagt
--------------------------------------------------

-- Die Aura einer Regel am Spieler: Tabelle, false (sicher nicht da) oder
-- nil (der Client sagt es nicht - geheim oder Fehler).
-- Was zusaetzlich zaehlt, wenn eine Regel einen dieser Zauber nennt - auch
-- fuer schon gespeicherte Regeln (6.27.2.1). Wasserschild gibt es in Classic
-- nicht; IDs aus TBC/WotLK, dazu der Name, den der Client fuer die Aura
-- nennt (gefragt mit GetAuraDataBySpellName - braucht keine ID).
R.ALSO = {
    ["324"] = { ids = { "24398", "52127" }, names = { "Wasserschild", "Water Shield" },
                label = "Blitzschlagschild oder Wasserschild" },
    -- 1.0.6.8 (Meldung: "Lagerfeuerbuffs ersetzen die Klassenbuffs, die
    -- Erinnerung geht nicht weg"): die Gruppenfassung eines Klassenbuffs
    -- heisst anders und ersetzt die einfache. IDs aus Classic (Art
    -- classic), dazu die Namen - gefragt wird auch ueber den Namen.
    ["1459"] = { ids = { "23028" }, names = { "Arkane Brillanz", "Arcane Brilliance" } },
    ["1243"] = { ids = { "21562", "21564" }, names = { "Gebet der Seelenstärke", "Prayer of Fortitude" } },
    ["1126"] = { ids = { "21849", "21850" }, names = { "Gabe der Wildnis", "Gift of the Wild" } },
    ["19740"] = { ids = { "25782", "25916", "25894", "25918", "25898", "25895", "25890", "25899",
                          "1038", "19977", "20911" },
                  names = { "Großer Segen der Macht", "Großer Segen der Weisheit", "Großer Segen der Könige",
                            "Großer Segen der Rettung", "Großer Segen des Lichts", "Großer Segen des Refugiums",
                            "Segen der Rettung", "Segen des Lichts", "Segen des Refugiums",
                            "Greater Blessing of Might", "Greater Blessing of Wisdom", "Greater Blessing of Kings",
                            "Greater Blessing of Salvation", "Greater Blessing of Light",
                            "Greater Blessing of Sanctuary", "Blessing of Salvation", "Blessing of Light",
                            "Blessing of Sanctuary" } },
}
-- 1.0.10.5 (Meldung mit Bild, Druide in der Gruppe mit Hexer: "der Wichtel
-- castet automatisch Feuerschild auf mich, das ueberschreibt meine Dornen -
-- die Erinnerung steht die ganze Instanz im Bild"): Feuerschild des
-- Wichtels gilt fuer Dornen mit. Alle Raenge (IDs aus Classic, Art classic)
-- und die Namen - auch fuer selbst angelegte Regeln, die den Zauber als Text
-- tragen (R.Also prueft Nummer, Text und aufgeloesten Namen).
do
    local fireShield = { ids = { "2947", "8316", "8317", "11770", "11771" }, names = { "Feuerschild", "Fire Shield" } }
    for _, k in ipairs({ "467", "782", "1075", "8914", "9756", "9910", "Dornen", "Thorns" }) do R.ALSO[k] = fireShield end
end

-- 1.0.17.1 (Spieler: "Gebet der Seelenstaerke gewirkt, trotzdem kommt
-- immer wieder Machtwort: Seelenstaerke fehlt"): der Ersatz hing nur an
-- Rang 1. Eine Regel mit hoeherem Rang (oder als Text angelegt) fand ihn
-- nicht. Jetzt gilt er fuer alle Raenge und die Namen (IDs aus Classic).
do
    local ranks = {
        ["1459"] = { "1460", "1461", "10156", "10157", "Arkane Intelligenz", "Arcane Intellect" },
        ["1243"] = { "1244", "1245", "2791", "10937", "10938", "Machtwort: Seelenstärke", "Power Word: Fortitude" },
        ["1126"] = { "5232", "6756", "5234", "8907", "9884", "9885", "Mal der Wildnis", "Mark of the Wild" },
    }
    for base, keys in pairs(ranks) do
        for _, k in ipairs(keys) do R.ALSO[k] = R.ALSO[base] end
    end
end

-- DAS SPIEL SAGT NEIN, auch bei Zaubern (1.0.6.8): wirkt der Spieler den
-- Buff einer Regel auf sich und das Spiel antwortet "Ein maechtigerer
-- Zauber ist bereits aktiv", liegt ein staerkerer Buff an, den WeintCodex
-- nicht beim Namen kennt (Lagerfeuer). Die Regel schweigt, bis einer der
-- Buffs von dem Moment endet. Nur gelesen: UNIT_SPELLCAST_SENT und die
-- Fehlermeldung des Spiels.
R.lastCast = { name = nil, t = 0 }
R.bouncedSpell = {}     -- [Zaubername klein] = { Buffnamen beim Abweisen }
function R.NoteCast(id, target)
    id = K.Plain(id)
    target = K.Plain(target)
    if type(id) ~= "number" then return end
    if type(target) == "string" and target ~= "" then
        local me = _G.UnitName and K.Plain((_G.UnitName("player")))
        if type(me) == "string" and target ~= me then R.lastCast.name = nil return end
    end
    local sp = R.Resolve(tostring(id))
    R.lastCast.name = sp and type(sp.name) == "string" and sp.name:lower() or nil
    R.lastCast.t = (_G.GetTime and K.Plain(_G.GetTime())) or 0
end
function R.SpellBounced(rule, names)
    for _, t in ipairs(rule.any or { rule.spell }) do
        local sp = R.Resolve(tostring(t))
        local key = sp and type(sp.name) == "string" and sp.name:lower() or nil
        local snap = key and R.bouncedSpell[key]
        if snap then
            if type(names) ~= "table" then return true end
            local still = true
            for _, n in ipairs(snap) do
                if not R.ExactName(names, n) then still = false break end
            end
            if still then return true end
            R.bouncedSpell[key] = nil
        end
    end
    return false
end

local function AuraByName(name)
    local ua = _G.C_UnitAuras
    if not (ua and ua.GetAuraDataBySpellName) then return nil end
    local ok, a = pcall(ua.GetAuraDataBySpellName, "player", name, "HELPFUL")
    if not ok or K.IsSecret(a) then return nil end
    -- 1.1.10.0: auch unter allen eigenen Buffs (die Namensabfrage fand auf
    -- Forever nicht jeden).
    if not a and R.OwnAuras then
        local own = R.OwnAuras()
        a = own and own.names[name:lower()]
    end
    return a or false
end

function R.Also(rule)
    for _, t in ipairs(rule.any or { rule.spell }) do
        local x = R.ALSO[tostring(t)]
        if x then return x end
        -- Selbst angelegt: Text oder ein anderer Rang - ueber den aufgeloesten Zauber.
        local sp = t ~= nil and R.Resolve(t)
        if sp then
            x = (sp.id and R.ALSO[tostring(sp.id)]) or (type(sp.name) == "string" and R.ALSO[sp.name])
            if x then return x end
        end
    end
    return nil
end

-- 1.1.10.0 (Bild eines Jaegers: "Aspekt fehlt" und "Aura des Volltreffers
-- fehlt", beide Buffs oben in der Leiste): gefragt wurde nach Rang 1
-- (13165, 19506) - der Jaeger traegt Rang 6 und 3. Die Abfrage nach dem
-- Namen fand sie auf Forever auch nicht. Jetzt zwei weitere Wege:
--   R.Ranks: alle Raenge aus dem Lehrerbestand (Rangkette, sonst die Kette
--     der requiredIds - verknuepft nur, wo der Client beiden Zaubern
--     denselben Namen gibt; eine Voraussetzung wie das Talent zaehlt nicht).
--   R.ScanAura: alle eigenen Buffs nach Index (wie BT.ScanAuraNames), Treffer
--     ueber Nummer oder Namen. Sagt der Client nichts: nil ("weiss nicht").
local rankCache = {}
R._rankCache = rankCache
local function NameOf(id)
    local sp = R.ResolveUncached(tostring(id))
    local n = sp and sp.name
    if type(n) ~= "string" or n == tostring(id) then return nil end
    return n
end
function R.Ranks(id)
    id = tonumber(id)
    if not id then return nil end
    local hit = rankCache[id]
    if hit then return hit end
    local set, out = { [id] = true }, {}
    local T, class = WeintCodex.TrainerData, PlayerClass()
    local c = T and T.CLASSES and class and T.CLASSES[class]
    local chain = c and T.RankChain and T.RankChain(class, id)
    for _, x in ipairs(chain or {}) do set[x] = true end
    local name = NameOf(id)
    if name and c and type(c.spells) == "table" then
        -- Nur, was der Lehrer selbst lehrt: das Talent vor der Aura des
        -- Volltreffers heisst im Client genauso (gemessen 1.1.10.0:
        -- "Raenge 19506,20905,20906,1299346,1299348").
        local taught = {}
        for _, list in pairs(c.spells) do
            for _, sp in ipairs(list) do taught[sp.id] = true end
        end
        -- Nennt der Client fuer den Namen das Talent, gelten die gelehrten
        -- Zauber gleichen Namens - das Talent selbst nie.
        if R.OnlyPrereq(id) then
            set[id] = nil
            for tid in pairs(taught) do
                if NameOf(tid) == name then set[tid] = true end
            end
        end
        local grown = true
        while grown do
            grown = false
            for _, list in pairs(c.spells) do
                for _, sp in ipairs(list) do
                    for _, r in ipairs(sp.requiredIds or {}) do
                        if taught[r] and ((set[r] and not set[sp.id]) or (set[sp.id] and not set[r])) then
                            local other = set[r] and sp.id or r
                            if NameOf(other) == name then set[other] = true grown = true end
                        end
                    end
                end
            end
        end
    end
    for x in pairs(set) do out[#out + 1] = x end
    table.sort(out)
    -- Ohne Namen vom Client nicht merken - spaeter kennt er ihn vielleicht.
    if name then rankCache[id] = out end
    return out
end

-- Ist die Nummer im Lehrerbestand ein Talent (`requiredTalentId`), nie ein
-- gelehrter Zauber? Dann ist sie kein Rang - ihre (passive) Aura zaehlt nicht.
-- 1.1.40.0 (Bild eines frischen Magiers: "Ruestung fehlt", Frostruestung lag
-- an): hier zaehlte auch, was nur in `requiredIds` steht. Das sind aber die
-- Startzauber (Frostruestung 168, Daemonenhaut 687 ...) - kein Lehrer lehrt
-- sie, Rang 2 setzt sie voraus. Ihre Aura wurde deshalb nie gesehen.
local prereq = {}
R._prereq = prereq
function R.OnlyPrereq(id)
    local T, class = WeintCodex.TrainerData, PlayerClass()
    local c = T and T.CLASSES and class and T.CLASSES[class]
    if not (c and type(c.spells) == "table") then return false end
    if prereq.class ~= class then
        wipe(prereq)
        prereq.class = class
        local taught = {}
        for _, list in pairs(c.spells) do
            for _, sp in ipairs(list) do
                taught[sp.id] = true
                if sp.requiredTalentId then prereq[sp.requiredTalentId] = true end
            end
        end
        for tid in pairs(taught) do prereq[tid] = nil end
    end
    return prereq[id] == true
end

-- Eigene Buffs, je Moment einmal gelesen. nil = nicht lesbar; R._own.why
-- sagt, warum (fuer /wcui pruefen). Drei Wege, der erste lesbare gilt:
-- nach Index (C_UnitAuras.GetAuraDataByIndex), nach Platz
-- (GetAuraSlots/GetAuraDataBySlot) und das alte UnitBuff.
-- Gemessen 1.1.10.0 (Jaeger, Gruppe, ausser Kampf): "Eigene Buffs: nicht
-- lesbar" - welcher Weg woran scheiterte, sagte der Bericht noch nicht.
R._own = { at = nil, ids = {}, names = {}, list = {}, why = nil, via = nil }
local function OwnAdd(own, a)
    own.list[#own.list + 1] = a
    local sid, n = K.Plain(a.spellId), K.Plain(a.name)
    -- Passive Aura eines Talents (heisst wie der Zauber): nur gelistet.
    if type(sid) == "number" and R.OnlyPrereq(sid) then return end
    if type(sid) == "number" then own.ids[sid] = a end
    if type(n) == "string" then own.names[n:lower()] = a end
end
local function Clear(own) wipe(own.ids) wipe(own.names) wipe(own.list) end
local OWN_WAYS = {
    { "Index", function(own, ua)
        if not (ua and ua.GetAuraDataByIndex) then return "fehlt" end
        for i = 1, 40 do
            local ok, a = pcall(ua.GetAuraDataByIndex, "player", i, "HELPFUL")
            if not ok then return "Fehler: " .. tostring(a) end
            if K.IsSecret(a) then return "geheim" end
            if type(a) ~= "table" then break end
            OwnAdd(own, a)
        end
        return true
    end },
    { "Platz", function(own, ua)
        if not (ua and ua.GetAuraSlots and ua.GetAuraDataBySlot) then return "fehlt" end
        local ok, r = pcall(function() return { ua.GetAuraSlots("player", "HELPFUL") } end)
        if not ok then return "Fehler: " .. tostring(r) end
        for i = 2, #r do
            if K.IsSecret(r[i]) then return "geheim" end
            local ok2, a = pcall(ua.GetAuraDataBySlot, "player", r[i])
            if not ok2 then return "Fehler: " .. tostring(a) end
            if K.IsSecret(a) then return "geheim" end
            if type(a) == "table" then OwnAdd(own, a) end
        end
        return true
    end },
    { "UnitBuff", function(own)
        if type(_G.UnitBuff) ~= "function" then return "fehlt" end
        for i = 1, 40 do
            local ok, name, icon, _, _, _, _, _, _, _, sid = pcall(_G.UnitBuff, "player", i)
            if not ok then return "Fehler: " .. tostring(name) end
            if K.IsSecret(name) or K.IsSecret(sid) then return "geheim" end
            if type(name) ~= "string" then break end
            OwnAdd(own, { name = name, icon = icon, spellId = sid })
        end
        return true
    end },
}
function R.OwnAuras()
    local ua = _G.C_UnitAuras
    local now = _G.GetTime and K.Plain(_G.GetTime()) or nil
    local own = R._own
    if now ~= nil and own.at == now then return own.ok and own or nil end
    own.at, own.ok, own.via = now, false, nil
    local why = {}
    for _, way in ipairs(OWN_WAYS) do
        Clear(own)
        local ok, r = pcall(way[2], own, ua)
        if ok and r == true then
            own.ok, own.via, own.why = true, way[1], table.concat(why, " · ")
            return own
        end
        why[#why + 1] = way[1] .. ": " .. tostring(ok and r or ("Fehler: " .. tostring(r)))
    end
    Clear(own)
    own.why = table.concat(why, " · ")
    return nil
end

-- Ein Buff der Regel unter den eigenen: Aura, false oder nil.
-- 1.1.10.0 (zweite Messung): zuerst jeder Rang direkt
-- (GetPlayerAuraBySpellID - fragt nach EINER Nummer, das beantwortet der
-- Client auch, wenn er die Liste nicht herausgibt), dazu die Nummer, die der
-- Client fuer den Namen nennt (der hoechste gelernte Rang), dann die Liste.
R._scanHow = nil
function R.ScanAura(sp, text)
    R._scanHow = nil
    local ids = {}
    for _, id in ipairs(sp and sp.id and R.Ranks(sp.id) or {}) do ids[#ids + 1] = id end
    for _, n in ipairs({ text, sp and sp.name }) do
        if type(n) == "string" and not n:match("^%d+$") then
            local cur = R.ResolveUncached(n)
            if cur and type(cur.id) == "number" and not R.OnlyPrereq(cur.id) then ids[#ids + 1] = cur.id end
        end
    end
    local ua = _G.C_UnitAuras
    if ua and ua.GetPlayerAuraBySpellID then
        for _, id in ipairs(ids) do
            local ok, a = pcall(ua.GetPlayerAuraBySpellID, id)
            if ok and a and not K.IsSecret(a) then R._scanHow = "Nummer " .. id return a end
        end
    end
    local own = R.OwnAuras()
    if not own then return false end
    for _, id in ipairs(ids) do
        if own.ids[id] then R._scanHow = "Liste, Nummer " .. id return own.ids[id] end
        local n = NameOf(id)
        if n and own.names[n:lower()] then R._scanHow = "Liste, Name" return own.names[n:lower()] end
    end
    for _, n in ipairs({ text, sp and sp.name }) do
        if type(n) == "string" and not n:match("^%d+$") and own.names[n:lower()] then
            R._scanHow = "Liste, Name" return own.names[n:lower()]
        end
    end
    return false
end

-- 1.1.10.2 (Pruefbericht des Jaegers, Gruppe in den Blackrocktiefen, AUSSER
-- Kampf: "GetAuraDataByIndex(): Auras cannot be accessed when secret while
-- tainted by 'WeintCodex'"): der Client sperrt die eigenen Auren auch
-- ausserhalb des Kampfes. Die Frage nach einer Nummer
-- (GetPlayerAuraBySpellID) antwortet dann "nichts" statt "gesperrt" - das
-- las sich als "fehlt". Sagt die Liste "gesperrt", ist jeder Buff
-- "weiss nicht".
function R.AurasLocked()
    if R.OwnAuras() then return false end
    local why = R._own and R._own.why
    return type(why) == "string" and (why:find("secret", 1, true) or why:find("geheim", 1, true)) and true or false
end

R.alsoSeen = setmetatable({}, { __mode = "k" })
function R.PlayerAura(rule)
    if R.AurasLocked() then return nil end
    -- 1.0.10.5: auch eine einzelne (selbst angelegte) Regel kennt ihren Ersatz.
    if type(rule.any) ~= "table" and not rule.plain and rule.spell ~= nil and R.Also(rule) then
        return R.PlayerAura({ any = { rule.spell } })
    end
    if type(rule.any) == "table" then
        -- Einer der Reihe genuegt; "weiss nicht" schlaegt "fehlt".
        local result = false
        local also = R.Also(rule)
        local list = rule.any
        local fight = R.Fighting and R.Fighting()
        if also then
            list = {}
            for _, t in ipairs(rule.any) do list[#list + 1] = t end
            for _, t in ipairs(also.ids) do list[#list + 1] = t end
            for _, n in ipairs(also.names) do
                local a = AuraByName(n)
                if a then if not fight then R.alsoSeen[also] = true end return a end
            end
            for _, t in ipairs(also.ids) do
                local a = R.PlayerAura({ spell = t, plain = true })
                if a then if not fight then R.alsoSeen[also] = true end return a end
            end
        end
        for _, t in ipairs(list) do
            local a = R.PlayerAura({ spell = t, plain = true })
            if a then
                if also and not fight then R.alsoSeen[also] = nil end
                return a
            end
            if a == nil and R.Resolve(t) and R.Resolve(t).name then result = nil end
        end
        -- 1.0.14.7 (Meldung: Druidentank mit Hexer-Wichtel - „Dornen fehlt“
        -- steht im Kampf die ganze Zeit): im Kampf gibt der Client die Aura,
        -- die ein ANDERER (der Wichtel) gewirkt hat, nicht heraus - die
        -- Abfrage sagt "nichts da". Lag der Ersatz vor dem Kampf an, gilt er
        -- bis zum Ende des Kampfes weiter: "weiss nicht" statt "fehlt".
        -- 1.1.16.3 (dieselbe Meldung zum dritten Mal, 29.11. und 12.12.:
        -- "Das Problem besteht immer noch"): die Luecke war der Wichtel, der
        -- Feuerschild erst IM Kampf wirkt - dann lag vorher Dornen an, der
        -- Ersatz war nie "gesehen", und "Dornen fehlt" stand den ganzen Kampf.
        -- Im Kampf kann WeintCodex einen Buff, den ein anderer wirkt, gar
        -- nicht sehen. Darum gilt fuer jede Regel mit Ersatz im Kampf: fehlt
        -- der eigene Buff, heisst das "weiss nicht", nie "fehlt". Erinnert
        -- wird ausserhalb des Kampfes - dort ist der Ersatz lesbar.
        if also and result == false then
            if fight then return nil end
            R.alsoSeen[also] = nil
        end
        return result
    end
    local sp = R.Resolve(rule.spell)
    if not sp then return nil end
    local ua = _G.C_UnitAuras
    -- Ohne eine Moeglichkeit zu fragen: "weiss nicht", nie "fehlt".
    local canAsk = (ua and (ua.GetPlayerAuraBySpellID or ua.GetAuraDataBySpellName))
        or (_G.AuraUtil and _G.AuraUtil.FindAuraByName)
    if not canAsk then return nil end
    local ok, aura = pcall(function()
        if ua and sp.id and ua.GetPlayerAuraBySpellID and not R.OnlyPrereq(sp.id) then
            local a = ua.GetPlayerAuraBySpellID(sp.id)
            if a then return a end
        end
        -- Nach Namen: der eingegebene Text, dann der aufgeloeste Name.
        if ua and ua.GetAuraDataBySpellName then
            for _, n in ipairs({ rule.spell, sp.name }) do
                if type(n) == "string" then
                    local a = ua.GetAuraDataBySpellName("player", n, "HELPFUL")
                    local sid = a and not K.IsSecret(a) and K.Plain(a.spellId)
                    if a and not (type(sid) == "number" and R.OnlyPrereq(sid)) then return a end
                end
            end
        elseif _G.AuraUtil and _G.AuraUtil.FindAuraByName and sp.name then
            local name, icon, count, _, duration, expires = _G.AuraUtil.FindAuraByName(sp.name, "player", "HELPFUL")
            if name then return { icon = icon, applications = count, duration = duration, expirationTime = expires } end
        end
        return false
    end)
    if not ok or K.IsSecret(aura) then return nil end
    -- 1.1.10.0: nicht gefunden - noch alle Raenge und alle eigenen Buffs.
    if aura == false then
        local hit = R.ScanAura(sp, rule.spell)
        if hit then return hit end
    end
    return aura
end

local function InGroup()
    return K.Bool(_G.IsInGroup and _G.IsInGroup(), false) or K.Bool(_G.IsInRaid and _G.IsInRaid(), false)
end

local function InInstance()
    if not _G.IsInInstance then return false end
    local _, kind = _G.IsInInstance()
    kind = K.Plain(kind)
    return type(kind) == "string" and kind ~= "none"
end

local petSeen = false

-- Talent "Einsamer Wolf" (6.30.22.0, Beta-Test: wer ihn nimmt, laesst den
-- Begleiter absichtlich weg - dann ist "Begleiter fehlt" falsch).
-- 6.30.29.0 (Beta-Test: "klappt immer noch nicht"): die alte Abfrage
-- GetTalentInfo(Baum, Talent) beantwortet Forever nicht - die Talente sind
-- die des heutigen Spiels (C_ClassTalents/C_Traits, gemessen schon in
-- 6.8.0.x: GetTalentTabInfo liefert keine Namen). Gefragt wird jetzt auf
-- drei Wegen, der erste Treffer gilt:
--   1. die aktiven Talente (C_Traits): ein Knoten mit Rang > 0, dessen
--      Zauber so heisst
--   2. der Zauber selbst: der Name loest sich zu einer ID auf und der
--      Spieler kann ihn (IsPlayerSpell)
--   3. eine Aura dieses Namens auf dir
-- Hoechstens alle 5 s; R.petlessFrom sagt, welcher Weg traf (/wcui wolf).
R.PETLESS = { ["Einsamer Wolf"] = true, ["Lone Wolf"] = true }
local petlessAt, petless = -10, false
R.petlessFrom = nil

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a = pcall(fn, ...)
    if not ok then return nil end
    return a
end

local function SpellName(id)
    local cs = _G.C_Spell
    local n = cs and Call(cs.GetSpellName, id)
    if type(K.Plain(n)) ~= "string" then n = Call(_G.GetSpellInfo, id) end
    n = K.Plain(n)
    return type(n) == "string" and n or nil
end

-- Ist ein Talent gesetzt, dessen Zauber `match(spellID)` bejaht? nil = der
-- Client antwortet nicht.
function R.HasTrait(match)
    local ct, tr = _G.C_ClassTalents, _G.C_Traits
    if not (ct and tr and ct.GetActiveConfigID and tr.GetConfigInfo and tr.GetTreeNodes and tr.GetNodeInfo
            and tr.GetEntryInfo and tr.GetDefinitionInfo) then return nil end
    local cfg = K.Plain(Call(ct.GetActiveConfigID))
    if type(cfg) ~= "number" then return nil end
    local info = Call(tr.GetConfigInfo, cfg)
    if type(info) ~= "table" or type(info.treeIDs) ~= "table" then return nil end
    for _, tree in ipairs(info.treeIDs) do
        local nodes = Call(tr.GetTreeNodes, tree)
        for _, node in ipairs(type(nodes) == "table" and nodes or {}) do
            local ni = Call(tr.GetNodeInfo, cfg, node)
            local rank = type(ni) == "table" and K.Plain(ni.activeRank)
            if type(rank) == "number" and rank > 0 then
                local entry = ni.activeEntry and K.Plain(ni.activeEntry.entryID)
                local ids = type(entry) == "number" and { entry } or ni.entryIDs or {}
                for _, eid in ipairs(ids) do
                    local ei = Call(tr.GetEntryInfo, cfg, eid)
                    local def = type(ei) == "table" and Call(tr.GetDefinitionInfo, ei.definitionID)
                    local sid = type(def) == "table" and K.Plain(def.spellID)
                    if type(sid) == "number" and match(sid) then return true end
                end
            end
        end
    end
    return false
end

local function PetlessSpell(sid)
    local n = SpellName(sid)
    return n and R.PETLESS[n] or false
end
function R.PetlessByTraits() return R.HasTrait(PetlessSpell) end

function R.PetlessBySpell()
    local cs = _G.C_Spell
    for name in pairs(R.PETLESS) do
        local id
        if cs and cs.GetSpellInfo then
            local si = Call(cs.GetSpellInfo, name)
            id = type(si) == "table" and K.Plain(si.spellID) or nil
        elseif _G.GetSpellInfo then
            local ok, _, _, _, _, _, _, sid = pcall(_G.GetSpellInfo, name)
            id = ok and K.Plain(sid) or nil
        end
        if type(id) == "number" and K.Bool(Call(_G.IsPlayerSpell, id), false) then return true end
    end
    return false
end

function R.PetlessByAura()
    local ua = _G.C_UnitAuras
    if not (ua and ua.GetAuraDataByIndex) then return false end
    for i = 1, 40 do
        local a = Call(ua.GetAuraDataByIndex, "player", i, "HELPFUL")
        if type(a) ~= "table" or K.IsSecret(a) then break end
        local n = K.Plain(a.name)
        if type(n) == "string" and R.PETLESS[n] then return true end
    end
    return false
end

function R.Petless()
    local now = (_G.GetTime and K.Plain(_G.GetTime())) or 0
    if type(now) ~= "number" then now = 0 end
    if now - petlessAt < 5 then return petless end
    petlessAt, petless, R.petlessFrom = now, false, nil
    for _, way in ipairs({ { "Talente", R.PetlessByTraits }, { "Zauber", R.PetlessBySpell },
                           { "Aura", R.PetlessByAura } }) do
        local ok, v = pcall(way[2])
        if ok and v == true then petless, R.petlessFrom = true, way[1] return true end
    end
    return false
end

-- /wcui wolf: was jeder Weg sagt.
function R.PetlessReport()
    petlessAt = -10
    local out = {}
    for _, way in ipairs({ { "Talente (C_Traits)", R.PetlessByTraits }, { "Zauber (IsPlayerSpell)", R.PetlessBySpell },
                           { "Aura", R.PetlessByAura } }) do
        local ok, v = pcall(way[2])
        out[#out + 1] = way[1] .. ": " .. (not ok and ("Fehler " .. tostring(v)) or v == nil and "nicht abfragbar"
            or v and "Einsamer Wolf gefunden" or "nicht gefunden")
    end
    out[#out + 1] = "Begleiter-Erinnerung " .. (R.Petless() and "schweigt" or "aktiv")
    return out
end
R._petSeen = function(v) if v ~= nil then petSeen = v end return petSeen end

local function WeaponText(hand)
    return hand == "off" and "Nebenhand" or "Haupthand"
end

-- Traegt die Hand eine Waffe (keinen Schild, kein Nebenhand-Buch)?
local function HasWeapon(hand)
    local slot = hand == "off" and 17 or 16
    local id = _G.GetInventoryItemID and K.Plain(_G.GetInventoryItemID("player", slot))
    if not id then return false end
    local info = _G.C_Item and _G.C_Item.GetItemInfoInstant or _G.GetItemInfoInstant
    if not info then return true end
    local ok, _, _, _, _, _, classID = pcall(info, id)
    if not ok then return true end
    classID = K.Plain(classID)
    return classID == nil or classID == 2   -- 2 = Waffe
end

--------------------------------------------------
-- Munition und Vorrat (6.6.0.6, Beta-Test: "Erinnerung, wenn ich zu
-- wenig Munition habe")
--------------------------------------------------
-- Auch hier keine eingebaute Liste: die Munition ist, was im
-- Munitionsplatz steckt (Platz 0), ein Vorrat der Gegenstand, den der
-- Spieler nennt. Was der Client nicht beantwortet, ist "weiss nicht" -
-- keine Erinnerung, nie "0 uebrig".

-- Gegenstand: Name oder ID -> { id, name, icon } oder nil. Namen kennt
-- der Client nur fuer Gegenstaende, die er schon gesehen hat.
function R.ResolveItem(text)
    if type(text) ~= "string" or text == "" then return nil end
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    local key = text:match("^%d+$") and (text + 0) or text
    local ci = _G.C_Item
    local instant = (ci and ci.GetItemInfoInstant) or _G.GetItemInfoInstant
    local id, icon
    if instant then
        local ok, i, _, _, _, ic = pcall(instant, key)
        if ok then id, icon = K.Plain(i), K.Plain(ic) end
    end
    if type(key) == "number" then id = id or key end
    local name
    local info = (ci and ci.GetItemInfo) or _G.GetItemInfo
    if info and id then
        local ok, n = pcall(info, id)
        if ok then name = K.Plain(n) end
    end
    return { id = id, name = name or (type(key) == "string" and key or nil), icon = icon }
end

-- Wie viele traegt der Spieler? Zahl oder nil (weiss nicht).
local function ItemCount(id)
    if not id then return nil end
    local ci = _G.C_Item
    local count = (ci and ci.GetItemCount) or _G.GetItemCount
    if not count then return nil end
    local ok, n = pcall(count, id)
    n = ok and K.Plain(n) or nil
    return type(n) == "number" and n or nil
end

local AMMO_SLOT = 0
local ammoSeen     -- die zuletzt angelegte Munition
R._ammoSeen = function(v) if v ~= nil then ammoSeen = v or nil end return ammoSeen end

-- Angelegte Munition: id, Anzahl - oder nil (kein Platz, nichts gesehen).
-- Ist der Platz leer, nachdem Munition drin war, zaehlt dieselbe Sorte in
-- den Taschen (verschossen: 0).
function R.Ammo()
    if not _G.GetInventoryItemID then return nil end
    local ok, id = pcall(_G.GetInventoryItemID, "player", AMMO_SLOT)
    id = ok and K.Plain(id) or nil
    if id then
        ammoSeen = id
        local n
        if _G.GetInventoryItemCount then
            local okC, c = pcall(_G.GetInventoryItemCount, "player", AMMO_SLOT)
            n = okC and K.Plain(c) or nil
        end
        -- 6.30.55.5 (Spieler: "neue Munition gekauft, der Reminder
        -- funktioniert nicht mehr"): die Zahl des Platzes und die der
        -- Taschen koennen auseinanderliegen - es gilt die groessere.
        local bagN = ItemCount(id)
        if type(n) ~= "number" or (type(bagN) == "number" and bagN > n) then n = bagN end
        return id, n
    end
    if ammoSeen then
        local n = ItemCount(ammoSeen) or 0
        -- Alte Sorte verschossen, neue in der Tasche, aber nicht angelegt:
        -- das ist keine leere Munition, sondern ein Handgriff.
        if n == 0 then
            local other = R.BagAmmo(ammoSeen)
            if other then return other, ItemCount(other) or 0, true end
        end
        return ammoSeen, n
    end
    return nil
end

-- Andere Munition (Gegenstandsklasse 6, Projektil) in den Taschen, oder nil.
function R.BagAmmo(except)
    local cc, ci = _G.C_Container, _G.C_Item
    local instant = (ci and ci.GetItemInfoInstant) or _G.GetItemInfoInstant
    if not (cc and cc.GetContainerNumSlots and cc.GetContainerItemID and instant) then return nil end
    for bag = 0, tonumber(_G.NUM_BAG_SLOTS) or 4 do
        local okN, n = pcall(cc.GetContainerNumSlots, bag)
        n = okN and K.Plain(n)
        for slot = 1, type(n) == "number" and n or 0 do
            local okI, id = pcall(cc.GetContainerItemID, bag, slot)
            id = okI and K.Plain(id)
            if type(id) == "number" and id ~= except then
                local ok, _, _, _, _, _, classID = pcall(instant, id)
                if ok and K.Plain(classID) == 6 then return id end
            end
        end
    end
    return nil
end

local function ItemIcon(id)
    if not id then return nil end
    local ci = _G.C_Item
    local f = (ci and ci.GetItemIconByID) or _G.GetItemIcon
    if not f then return nil end
    local ok, ic = pcall(f, id)
    return ok and K.Plain(ic) or nil
end

-- Das staerkste Zauberoel in den Taschen, oder nil.
function R.OilInBags()
    for _, id in ipairs(R.OILS) do
        local n = ItemCount(id)
        if n and n > 0 then return id end
    end
end

-- Feuer- und Zaubersteine (1.1.10.0), staerkster zuerst; Gegenstaende und
-- "herstellen"-Zauber aus Classic (Art classic). Auf Forever liegen sie
-- nicht in der Nebenhand, sondern werden auf die Waffe gelegt - eine
-- Verzauberung der Art "Imbue" (wie Gifte und Schamanenbuffs), neben der
-- ein Oel oder Wetzstein ("Temporary") liegen kann. So steht es in der
-- Beschreibung von Naowh Forever (Zauber- und Verzauberungstabellen des
-- Clients 1.60.1.71037); im Spiel nicht selbst gemessen.
R.STONES = { 13701, 13700, 13699, 1254, 13603, 13602, 5522 }
R.STONE_CREATE = { 17953, 17952, 17951, 6366, 17728, 17727, 2362 }
function R.StoneInBags()
    for _, id in ipairs(R.STONES) do
        local n = ItemCount(id)
        if n and n > 0 then return id end
    end
end

-- Alle Verzauberungen einer Waffe: { { kind = "imbue"|"temp"|nil, left = ms }, ... }
-- und ob die Art bekannt ist. nil = der Client sagt nichts (oder geheim).
-- 1.1.10.0: Die alte Abfrage GetWeaponEnchantInfo() nennt je Hand nur die
-- ERSTE Verzauberung - lagen Feuerstein und Oel zusammen, sah die
-- Erinnerung nur eine davon, und "Oel laeuft ab" blieb nach neuem Oel
-- stehen. C_Item.GetWeaponEnchantInfo(0|1) nennt alle mit ihrer Art.
function R.WeaponEnchants(hand)
    local ci = _G.C_Item
    if ci and ci.GetWeaponEnchantInfo then
        local ok, list = pcall(ci.GetWeaponEnchantInfo, hand == "off" and 1 or 0)
        if ok and type(list) == "table" and not K.IsSecret(list) then
            local E = _G.Enum and _G.Enum.ItemEnchantType
            local imbue, temp = E and K.Plain(E.Imbue), E and K.Plain(E.Temporary)
            local out = {}
            for _, e in pairs(list) do
                if type(e) == "table" then
                    local has = K.Plain(e.hasEnchant)
                    if type(has) == "nil" then return nil end
                    if has then
                        local et, left = K.Plain(e.enchantType), K.Plain(e.timeLeft)
                        local kind = (type(et) == "number" and et == imbue and "imbue")
                            or (type(et) == "number" and et == temp and "temp") or nil
                        out[#out + 1] = { kind = kind, left = type(left) == "number" and left or nil }
                    end
                end
            end
            return out, true
        end
    end
    if not _G.GetWeaponEnchantInfo then return nil end
    local ok, hasMain, mainExp, _, _, hasOff, offExp = pcall(_G.GetWeaponEnchantInfo)
    if not ok then return nil end
    local has, exp
    if hand == "off" then has, exp = K.Plain(hasOff), K.Plain(offExp)
    else has, exp = K.Plain(hasMain), K.Plain(mainExp) end
    if type(has) == "nil" then return nil end
    if not has then return {}, false end
    return { { left = type(exp) == "number" and exp or nil } }, false
end

-- Welche Art eine Waffenregel misst: Oel -> "temp", Stein -> "imbue",
-- Gift/Schamanenbuff -> "imbue", sonst jede.
R.IMBUE_CLASSES = { ROGUE = true, SHAMAN = true }
function R.EnchantKind(rule)
    if rule.oil then return "temp" end
    if rule.stone then return "imbue" end
    local class = (rule.class ~= R.ALL and rule.class) or PlayerClass()
    if R.IMBUE_CLASSES[class] then return "imbue" end
    return nil
end

-- Liegt eine Verzauberung dieser Art? has, laengste Restzeit (ms), Art bekannt.
function R.WeaponHas(hand, want)
    local list, typed = R.WeaponEnchants(hand)
    if not list then return nil end
    local has, exp = false, nil
    for _, e in ipairs(list) do
        -- Unbekannte Art (alter Client) zaehlt fuer jede Regel - wie bisher.
        if not want or not e.kind or e.kind == want then
            has = true
            if type(e.left) == "number" and (not exp or e.left > exp) then exp = e.left end
        end
    end
    return has, exp, typed
end

function R.ItemName(id)
    local ci = _G.C_Item
    local f = (ci and ci.GetItemNameByID) or (ci and ci.GetItemInfo) or _G.GetItemInfo
    if not f then return nil end
    local ok, name = pcall(f, id)
    name = ok and K.Plain(name)
    return type(name) == "string" and name ~= "" and name or nil
end

-- Was sich auf eine Waffe auftragen laesst (6.39.0.0, Wunsch aus dem
-- Forum: "bei fehlendem Gift die Gifte zur Auswahl, Links Haupthand, Rechts
-- Nebenhand"): Verbrauchsgut (Klasse 0) in den Taschen, dessen Name Gift,
-- Oel, Wetz- oder Gewichtsstein nennt - so heisst es der Client selbst,
-- keine eingebaute Liste. Zauberoele (R.OILS) immer. Je Sorte einmal.
R.WEAPON_ITEM_WORDS = { "gift", "poison", "öl", "oil", "wetzstein", "sharpening", "gewichtsstein", "weightstone" }
local weaponItemCache = {}
function R.IsWeaponItem(id)
    local c = weaponItemCache[id]
    if c ~= nil then return c end
    for _, o in ipairs(R.OILS) do if o == id then weaponItemCache[id] = true return true end end
    local ci = _G.C_Item
    local instant = (ci and ci.GetItemInfoInstant) or _G.GetItemInfoInstant
    local name = R.ItemName(id)
    if not (instant and name) then return false end   -- noch nicht geladen: spaeter wieder fragen
    local ok, _, _, _, _, _, classID = pcall(instant, id)
    local hit = false
    if ok and K.Plain(classID) == 0 then
        local low = name:lower()
        for _, w in ipairs(R.WEAPON_ITEM_WORDS) do
            if low:find(w, 1, true) then hit = true break end
        end
    end
    weaponItemCache[id] = hit
    return hit
end

-- Alle Gegenstaende der Taschen, fuer die test(id) wahr ist, je Sorte einmal.
function R.BagItems(test, limit)
    local out, seen = {}, {}
    local cc = _G.C_Container
    if not (cc and cc.GetContainerNumSlots and cc.GetContainerItemID) then return out end
    for bag = 0, tonumber(_G.NUM_BAG_SLOTS) or 4 do
        local okN, n = pcall(cc.GetContainerNumSlots, bag)
        n = okN and K.Plain(n)
        for slot = 1, type(n) == "number" and n or 0 do
            local okI, id = pcall(cc.GetContainerItemID, bag, slot)
            id = okI and K.Plain(id)
            if type(id) == "number" and not seen[id] and test(id) then
                seen[id] = true
                out[#out + 1] = id
                if #out >= (limit or 8) then return out end
            end
        end
    end
    return out
end

-- Waffenbuffs des Schamanen (6.27.0.4, Beta-Test: "Verzauberung Waffe
-- fehlt" - gewuenscht ist "Waffe der Flammenzunge" / "des Felsbeissers").
-- IDs aus Classic wie im Lehrerbestand (Art `classic`): Felsbeisser,
-- Flammenzunge, Frostbrand, Windzorn. Genannt werden nur die gelernten,
-- mit dem Namen, den der Client sagt.
R.SHAMAN_IMBUES = { 8017, 8024, 8033, 8232 }

-- Namen der gelernten Waffenbuffs, oder nil (kein Schamane, nichts gelernt).
function R.ImbueNames()
    if PlayerClass() ~= "SHAMAN" then return nil end
    local names = {}
    for _, id in ipairs(R.SHAMAN_IMBUES) do
        if SpellKnown(id) ~= false then
            local sp = R.Resolve(tostring(id))
            if sp and type(sp.name) == "string" then names[#names + 1] = sp.name end
        end
    end
    return #names > 0 and names or nil
end

-- Kern eines Namens fuer den Tooltip der Waffe: dort steht der Buff ohne
-- "Waffe des/der" und ohne Genitiv ("Felsbeißer 3", nicht "Waffe des
-- Felsbeißers") - 6.27.0.4 suchte den vollen Namen und fand ihn nie.
function R.ImbueStem(name)
    local stem = name:gsub("^Waffe de[rs] ", ""):gsub(" Weapon$", "")
    if stem ~= name and stem:sub(-1) == "s" then stem = stem:sub(1, -2) end
    return stem
end

-- Liegt ein Waffenbuff an? (6.27.0.5, gemessen 6.27.0.4: "Waffe des
-- Felsbeißers ist aktiv", trotzdem Erinnerung.) Drei Wege, jeder genuegt:
-- eine Aura gleichen Namens auf dir (so fuehren neuere Clients die Buffs),
-- der Kern des Namens im Tooltip der Waffe, oder dort eine Zeile mit
-- Restzeit ("(30 Min.)") - die hat nur eine zeitweise Verzauberung.
function R.WeaponTipHas(slot, names, namesOnly)
    if names then
        local any = {}
        for i, id in ipairs(R.SHAMAN_IMBUES) do any[i] = tostring(id) end
        if R.PlayerAura({ any = any }) then return true end
        local ua = _G.C_UnitAuras
        if ua and ua.GetAuraDataBySpellName then
            for _, n in ipairs(names) do
                local ok, a = pcall(ua.GetAuraDataBySpellName, "player", n, "HELPFUL")
                if ok and a and not K.IsSecret(a) then return true end
            end
        end
    end
    local ti = _G.C_TooltipInfo
    if not (ti and ti.GetInventoryItem) then return false end
    local ok, data = pcall(ti.GetInventoryItem, "player", slot)
    if not ok or type(data) ~= "table" or type(data.lines) ~= "table" then return false end
    for i, l in ipairs(data.lines) do
        local t = K.Plain(l.leftText)
        if type(t) == "string" and i > 1 then
            if not namesOnly and (t:find("%(%d+ [Mm]in") or t:find("%(%d+ [Ss]ek") or t:find("%(%d+ sec")) then return true end
            for _, n in ipairs(names or {}) do
                if t:find(R.ImbueStem(n), 1, true) then return true end
            end
        end
    end
    return false
end

-- Eine Erinnerung: { text, icon } oder nil.
function R.Check(rule)
    local kind = rule.kind
    if kind == "buff" then
        local aura = R.PlayerAura(rule)
        if aura == false then
            if R.anyBounced and R.SpellBounced(rule, R.HelpfulNames()) then return nil end
            local sp = R.Resolve(rule.spell) or {}
            local also = R.Also(rule)
            return { text = (rule.label or (also and also.label) or sp.name or rule.spell or "?") .. " fehlt", icon = sp.icon }
        end
        return nil
    elseif kind == "weapon" then
        if not HasWeapon(rule.hand) then return nil end
        local want = R.EnchantKind(rule)
        local has, exp, typed = R.WeaponHas(rule.hand, want)
        if type(has) == "nil" then return nil end
        local imbues = R.ImbueNames()
        -- Mit bekannter Art zaehlt im Tooltip nur der Name des Buffs - eine
        -- Zeile "(30 Min.)" kann auch das Oel sein.
        if not has and want ~= "temp" and not rule.stone
           and R.WeaponTipHas(rule.hand == "off" and 17 or 16, imbues, typed) then return nil end
        local function Oils(id)
            for _, o in ipairs(R.OILS) do if o == id then return true end end
            return false
        end
        local function Stones(id)
            for _, o in ipairs(R.STONES) do if o == id then return true end end
            return false
        end
        if not has and rule.oil then
            local oil = R.OilInBags()
            if not oil then return nil end
            return { text = (R.ItemName(oil) or "Zauberöl") .. " auftragen", icon = ItemIcon(oil),
                     pick = { hand = rule.hand, items = R.BagItems(Oils) } }
        end
        if not has and rule.stone then
            local stone = R.StoneInBags()
            if stone then
                return { text = (R.ItemName(stone) or "Feuerstein") .. " auf die Waffe legen", icon = ItemIcon(stone),
                         pick = { hand = rule.hand, items = R.BagItems(Stones) } }
            end
            -- Ohne Stein: nur, wenn das Herstellen sicher gelernt ist.
            if R.LearnedAny(R.STONE_CREATE) ~= true then return nil end
            return { text = "Kein Feuer- oder Zauberstein auf der Waffe – erst einen herstellen",
                     icon = ItemIcon(R.STONES[1]) }
        end
        if not has then
            if imbues then
                local sp = R.Resolve(tostring(R.SHAMAN_IMBUES[2]))
                return { text = table.concat(imbues, " oder ") .. " fehlt", icon = sp and sp.icon }
            end
            local items = R.BagItems(R.IsWeaponItem)
            return { text = "Waffe (" .. WeaponText(rule.hand) .. ") ohne Verzauberung",
                     icon = items[1] and ItemIcon(items[1]) or nil,
                     pick = #items > 0 and { hand = rule.hand, items = items } or nil }
        end
        local limit = (Opt("weaponMinutes") or 5) * 60000
        if type(exp) == "number" and exp < limit then
            local mins = math.max(1, math.floor(exp / 60000 + 0.5))
            -- Je Art ein eigener Name - "noch 3 min" sagt, WAS ablaeuft.
            if rule.oil then
                local items = R.BagItems(Oils)
                return { text = string.format("Zauberöl: noch %d min", mins),
                         icon = items[1] and ItemIcon(items[1]) or nil,
                         pick = #items > 0 and { hand = rule.hand, items = items } or nil }
            elseif rule.stone then
                local items = R.BagItems(Stones)
                return { text = string.format("Feuer-/Zauberstein: noch %d min", mins),
                         icon = items[1] and ItemIcon(items[1]) or nil,
                         pick = #items > 0 and { hand = rule.hand, items = items } or nil }
            end
            local items = R.BagItems(R.IsWeaponItem)
            return { text = string.format("Waffe (%s): noch %d min", WeaponText(rule.hand), mins),
                     pick = #items > 0 and { hand = rule.hand, items = items } or nil }
        end
        return nil
    elseif kind == "pet" then
        local has = K.Bool(_G.UnitExists and _G.UnitExists("pet"), true)
        if has then petSeen = true return nil end
        if not petSeen or R.Petless() then return nil end
        if K.Bool(_G.IsMounted and _G.IsMounted(), false) or K.Bool(_G.UnitOnTaxi and _G.UnitOnTaxi("player"), false)
           or K.Bool(_G.UnitIsDeadOrGhost and _G.UnitIsDeadOrGhost("player"), false) then
            return nil
        end
        return { text = "Begleiter fehlt" }
    elseif kind == "happy" then
        -- Nur, was der Client sagt: ohne Laune (kein Jaegerbegleiter, keine
        -- Abfrage, geheim) keine Erinnerung - "weiss nicht" ist nicht
        -- "ungluecklich".
        local h = K.PetHappiness()
        if not h or h >= Below(rule) then return nil end
        return { text = "Begleiter " .. K.HAPPINESS[h].text .. " – füttern" }
    elseif kind == "ammo" then
        local id, n, loose = R.Ammo()
        if not id or type(n) ~= "number" then return nil end
        if loose then return { text = "Neue Munition in der Tasche – nicht angelegt", icon = ItemIcon(id) } end
        local min = tonumber(rule.min) or R.DEFAULT_MIN.ammo
        if n >= min then return nil end
        if n == 0 then return { text = "Munition leer", icon = ItemIcon(id) } end
        return { text = string.format("Munition knapp: noch %d", n), icon = ItemIcon(id) }
    elseif kind == "item" then
        local it = R.ResolveItem(rule.item)
        local n = it and ItemCount(it.id)
        if type(n) ~= "number" then return nil end
        local min = tonumber(rule.min) or R.DEFAULT_MIN.item
        if n >= min then return nil end
        local name = it.name or rule.item or "?"
        if n == 0 then return { text = name .. " fehlt", icon = it.icon or ItemIcon(it.id) } end
        return { text = string.format("%s: noch %d", name, n), icon = it.icon or ItemIcon(it.id) }
    end
    return nil
end

--------------------------------------------------
-- Buffs aus der Tasche (6.27.0.0)
--------------------------------------------------
-- Auch hier keine eingebaute Liste von Gegenstaenden: was in der Tasche
-- liegt, sagt der Client, und was es tut, sein Tooltip. Essen zaehlt nur,
-- wenn sein Tooltip "Wohlgenaehrt" oder Erfahrung nennt (also einen Buff
-- gibt, nicht nur Leben); Elixier, Flaeschchen und Rolle (Verbrauchsgut,
-- Unterklasse 2-4) nennen ihren Zauber selbst (GetItemSpell). Gilt einer
-- davon schon, keine Erinnerung. Wie der Erfahrungsbuff von Forever heisst,
-- ist ungemessen - erkannt wird er an "Erfahrung"/"Experience" im Namen
-- einer Aura auf dir, oder an "Wohlgenaehrt"/"Well Fed".

-- "satt" (6.27.0.1, gemeldet vom Spieler: so heisst der Essensbuff auf
-- Forever) nur als ganzes Wort - "Sattel" ist keiner.
R.FED_WORDS = { "wohlgenährt", "well fed", "%f[%a]satt%f[%A]", "gesättigt", "gut genährt", "genährt" }
-- 1.0.2.3 (Bericht: "es fehlen einige Erinnerungen fuer Buff-Essen"):
-- viele Speisen nennen den Buff gar nicht beim Namen, nur "Wenn Ihr
-- mindestens 10 Sek. lang esst, erhaltet Ihr ... fuer 15 Min." - Essen,
-- das waehrend des Essens einen Buff mit Dauer gibt, zaehlt deshalb auch.
R.EAT_TIP_WORDS = { "%f[%a]esst%f[%A]", "zu essen", "beim essen", "spent eating", "while eating", "eating for" }
-- Hoechststufe fuer das Erfahrungsessen (1.0.16.4, Spieler: "Erinnerung
-- fuer Chars mit Level 60 immer noch vorhanden"). Der 12.x-Client nennt
-- ueber GetMaxPlayerLevel offenbar nicht die Stufe von Forever, sondern
-- eine hoehere - auf 60 galt man so weiter als "beim Leveln". Es zaehlt
-- die kleinste genannte Stufe, hoechstens 60 (Forever, wie FW.MAX_LEVEL).
R.MAX_LEVEL = 60
function R.MaxLevel()
    local best = R.MAX_LEVEL
    for _, f in ipairs({ _G.GetMaxLevelForPlayerExpansion, _G.GetMaxPlayerLevel }) do
        if type(f) == "function" then
            local ok, v = pcall(f)
            v = ok and K.Plain(v)
            if type(v) == "number" and v > 0 and v < best then best = v end
        end
    end
    return best
end

R.XP_WORDS = { "erfahrung", "experience" }
R.EATING_WORDS = { "essen", "food", "trinken", "drink" }

local function HasWord(text, words)
    if type(text) ~= "string" then return false end
    text = text:lower()
    for _, w in ipairs(words) do
        if w:find("%", 1, true) then
            if text:find(w) then return true end
        elseif text:find(w, 1, true) then return true end
    end
    return false
end

local bagCache = {}
R._bagCache = bagCache
-- 1.0.8.13 (Spieler: "Buff-Essen-Erinnerung funktioniert nicht in der
-- offenen Welt", /wcui essen zeigte die Fische aber als "xp"): ein "kein
-- Buff" blieb die ganze Sitzung stehen. Frisch Gelootetes (Angeln!) hat
-- im ersten Moment oft nur einen Tooltip ohne die Zeile "Benutzen:" - so
-- wurde Buff-Essen bis zum naechsten Einloggen zu "nichts". Jetzt:
--   * ohne Zeile "Benutzen:"/"Use:" ist das Urteil "noch unbekannt" (nil,
--     naechster Takt fragt wieder),
--   * jedes "nichts" aus dem Tooltip gilt nur R.BAG_NO_TTL Sekunden.
local bagNoAt = {}
R._bagNoAt = bagNoAt
R.BAG_NO_TTL = 60
R.USE_WORDS = { "benutzen:", "use:" }

-- Schriftrollen (6.30.55.2, Spieler: "es muss unterschieden werden, was
-- die Schriftrolle kann, ob es sich fuer die Klasse lohnt, ob schon eine
-- aktiv ist - und mit Dolch keine Erinnerung, eine Rolle auf den Stab zu
-- setzen"). Erkannt am Tooltip, nicht an einer Liste von Gegenstaenden.
R.SCROLL_WORDS = { "rolle", "scroll" }
-- Ein Buff haelt Minuten oder Stunden; "8 Sek." (Wiederherstellung ueber
-- Zeit) ist keiner.
R.DURATION_WORDS = { "%d%s*min", "%d%s*std", "stunde", "%d%s*hour", "%d%s*hr" }
R.STAT_WORDS = {
    str = { "stärke", "strength" },
    agi = { "beweglichkeit", "agility" },
    int = { "intelligenz", "intellect" },
    spi = { "willenskraft", "spirit" },
    sta = { "ausdauer", "stamina" },
    arm = { "rüstung", "armor" },
}
-- Wem welcher Wert nuetzt - Wissensstand aus Classic (Art `classic`), fuer
-- Forever nicht bestaetigt. Ausdauer und Ruestung nuetzen jedem; eine
-- Klasse, die hier fehlt, wird nicht gefiltert.
R.STAT_CLASSES = {
    str = { WARRIOR = true, PALADIN = true, SHAMAN = true, DRUID = true },
    agi = { ROGUE = true, HUNTER = true, DRUID = true, SHAMAN = true, WARRIOR = true },
    int = { MAGE = true, PRIEST = true, WARLOCK = true, PALADIN = true, SHAMAN = true, DRUID = true, HUNTER = true },
    spi = { MAGE = true, PRIEST = true, WARLOCK = true, PALADIN = true, SHAMAN = true, DRUID = true },
}
R.KNOWN_CLASSES = { WARRIOR = true, PALADIN = true, HUNTER = true, ROGUE = true, PRIEST = true,
    SHAMAN = true, MAGE = true, WARLOCK = true, DRUID = true }
-- Waffenart im Tooltip -> Unterklassen (Klasse 2). Zauberstab vor Stab.
R.WEAPON_WORDS = {
    { { "zauberstab", "zauberstäbe", "wand" }, { 19 } },
    { { "stab%f[%A]", "stäbe", "staff", "staves" }, { 10 } },
    { { "dolch", "dagger" }, { 15 } },
    { { "axt%f[%A]", "äxte", "%f[%a]axe" }, { 0, 1 } },
    { { "streitkolben", "%f[%a]mace" }, { 4, 5 } },
    { { "schwert", "sword" }, { 7, 8 } },
    { { "stangenwaffe", "polearm" }, { 6 } },
    { { "faustwaffe", "fist weapon" }, { 13 } },
}

function R.TipStats(tip)
    local out
    for k, words in pairs(R.STAT_WORDS) do
        if HasWord(tip, words) then out = out or {} out[k] = true end
    end
    return out
end

function R.TipWeapons(tip)
    local out
    for _, w in ipairs(R.WEAPON_WORDS) do
        if HasWord(tip, w[1]) then
            out = out or {}
            for _, sub in ipairs(w[2]) do out[sub] = true end
            -- "Zauberstab" enthaelt "stab" nicht als ganzes Wort - trotzdem
            -- den Rest ohne ihn pruefen.
            for _, word in ipairs(w[1]) do if not word:find("%", 1, true) then tip = tip:gsub(word, "") end end
        end
    end
    return out
end

-- Nuetzt die Rolle dieser Klasse? Unbekannte Werte oder Klasse: ja.
function R.StatsUseful(stats, class)
    if not stats or not class or not R.KNOWN_CLASSES[class] then return true end
    for k in pairs(stats) do
        local cs = R.STAT_CLASSES[k]
        if not cs or cs[class] then return true end
    end
    return false
end

-- Welche Hand traegt eine Waffe der verlangten Art? "main"/"off" oder nil.
function R.WeaponHandFor(weapons)
    local info = _G.C_Item and _G.C_Item.GetItemInfoInstant or _G.GetItemInfoInstant
    if not (info and _G.GetInventoryItemID) then return nil end
    for _, h in ipairs({ { 16, "main" }, { 17, "off" } }) do
        local id = K.Plain(_G.GetInventoryItemID("player", h[1]))
        if type(id) == "number" then
            local ok, _, _, _, _, _, classID, subID = pcall(info, id)
            if ok and K.Plain(classID) == 2 and weapons[K.Plain(subID)] then return h[2] end
        end
    end
    return nil
end

-- Liegt auf dieser Hand schon eine zeitweise Verzauberung?
-- 1.1.10.0: nur Verzauberungen der Art "Temporary" (Oel, Wetzstein) -
-- ein Feuerstein oder Gift belegt diesen Platz nicht.
local function HandEnchanted(hand)
    local has = R.WeaponHas(hand, "temp")
    return has == true
end

local function TooltipText(id)
    local ti = _G.C_TooltipInfo
    if not (ti and ti.GetItemByID) then return nil end
    local ok, data = pcall(ti.GetItemByID, id)
    if not ok or type(data) ~= "table" or type(data.lines) ~= "table" then return nil end
    local parts = {}
    for _, l in ipairs(data.lines) do
        local t = K.Plain(l.leftText)
        if type(t) == "string" then parts[#parts + 1] = t end
    end
    if #parts == 0 then return nil end
    return table.concat(parts, "\n")
end

-- Was ein Gegenstand gibt: { kind = "food"|"xp"|"elixir", spell, name }
-- oder false (nichts Nuetzliches). nil: der Client weiss es noch nicht.
function R.BagItemKind(id)
    local c = bagCache[id]
    if c == false and bagNoAt[id] then
        local now = _G.GetTime and K.Plain(_G.GetTime())
        if type(now) == "number" and now - bagNoAt[id] >= R.BAG_NO_TTL then
            bagCache[id], bagNoAt[id] = nil, nil
            c = nil
        end
    end
    if c ~= nil then return c end
    local ci = _G.C_Item
    local instant = (ci and ci.GetItemInfoInstant) or _G.GetItemInfoInstant
    if not instant then return nil end
    local ok, _, _, _, _, _, classID, subID = pcall(instant, id)
    classID, subID = ok and K.Plain(classID), ok and K.Plain(subID)
    if classID ~= 0 or type(subID) ~= "number" then bagCache[id] = false return false end
    local getSpell = (ci and ci.GetItemSpell) or _G.GetItemSpell
    local spell
    if getSpell then
        local okS, sp = pcall(getSpell, id)
        spell = okS and K.Plain(sp) or nil
    end
    local info = (ci and ci.GetItemInfo) or _G.GetItemInfo
    local name, minLevel
    if info then
        local okI, n, _, _, _, ml = pcall(info, id)
        if okI then name, minLevel = K.Plain(n), K.Plain(ml) end
    end
    if type(name) ~= "string" then return nil end
    local entry = false
    if subID >= 2 and subID <= 4 and type(spell) == "string" then
        -- 6.30.55.2: was die Rolle kann, steht in ihrem Tooltip - Werte und,
        -- wenn sie auf eine Waffe gehoert, welche. Ohne Tooltip-API bleibt
        -- beides leer (unbekannt, nicht "nichts").
        local tip = ""
        if _G.C_TooltipInfo and _G.C_TooltipInfo.GetItemByID then
            tip = TooltipText(id)
            if not tip then return nil end
        end
        tip = tip:lower()
        -- 6.30.55.3 (Spieler: Magier voll Mana, Erinnerung an die "Rolle der
        -- geringen Hervorrufung"): wirkt etwas sofort (Mana, Leben) statt
        -- als Buff ueber Minuten, ist es kein fehlender Buff. Ohne Tooltip
        -- (tip leer) unbekannt - dann wie bisher.
        -- 6.30.55.4 (gemessen: "Stellt im Verlauf von 4 Sek. 300 Mana wieder
        -- her. (8 Min. Abklingzeit)"): die Abklingzeit ist keine Wirkdauer.
        local effect = tip:gsub("%d+[^%d\n]-abklingzeit", ""):gsub("%d+[^%d\n]-cooldown", "")
        if tip ~= "" and not HasWord(effect, R.DURATION_WORDS) then bagCache[id] = false return false end
        entry = { kind = "elixir", spell = spell, scroll = subID == 4 or HasWord(name, R.SCROLL_WORDS),
                  stats = R.TipStats(tip), weapons = R.TipWeapons(tip) }
    elseif type(spell) == "string" or subID == 5 then
        -- 6.30.28.0 (Beta-Test: "Kraeutergebackenes Ei" und das Essen fuer
        -- mehr Erfahrung fehlten): Essen steht auf Forever nicht immer in
        -- Unterklasse 5 (Classic: 0 "Verbrauchbar"). Jedes benutzbare
        -- Verbrauchsgut ausser Elixier/Flaeschchen/Rolle zaehlt, wenn sein
        -- Tooltip satt macht oder Erfahrung gibt.
        local tip = TooltipText(id)
        if not tip then return nil end
        if HasWord(tip, R.XP_WORDS) then entry = { kind = "xp" }
        elseif HasWord(tip, R.FED_WORDS) then entry = { kind = "food" }
        elseif HasWord(tip, R.EAT_TIP_WORDS) and HasWord(tip, R.DURATION_WORDS) then entry = { kind = "food" }
        elseif not HasWord(tip:lower(), R.USE_WORDS) then return nil end   -- Tooltip noch unvollstaendig
        if not entry then
            local now = _G.GetTime and K.Plain(_G.GetTime())
            bagNoAt[id] = type(now) == "number" and now or nil
        end
    end
    if entry then entry.name, entry.minLevel = name, type(minLevel) == "number" and minLevel or 0 end
    bagCache[id] = entry
    return entry
end

-- Namen der eigenen hilfreichen Auren, oder nil (der Client sagt es nicht).
-- Dazu (6.27.0.2) je Aura ihr Tooltiptext: "Satt" sagt im Namen nichts
-- von Erfahrung, sein Tooltip schon ("Durch Siege erhaltene Erfahrung um
-- 5 % erhoeht"). So gilt jeder Buff, der Erfahrung gibt, egal wie er heisst.
local auraTips = {}
R._auraTips = auraTips
local function AuraTip(a)
    local sid = K.Plain(a.spellId)
    if type(sid) == "number" and auraTips[sid] ~= nil then return auraTips[sid] or nil end
    local ti = _G.C_TooltipInfo
    local inst = K.Plain(a.auraInstanceID)
    if not (ti and ti.GetUnitBuffByAuraInstanceID and type(inst) == "number") then return nil end
    local ok, data = pcall(ti.GetUnitBuffByAuraInstanceID, "player", inst)
    if not ok or type(data) ~= "table" or type(data.lines) ~= "table" then return nil end
    local parts = {}
    for _, l in ipairs(data.lines) do
        local t = K.Plain(l.leftText)
        if type(t) == "string" then parts[#parts + 1] = t end
    end
    local text = #parts > 0 and table.concat(parts, "\n"):lower() or nil
    if type(sid) == "number" and text then auraTips[sid] = text end
    return text
end

local function HelpfulNames()
    local ua = _G.C_UnitAuras
    if not (ua and ua.GetAuraDataByIndex) then return nil end
    -- 1.0.4.7 (Meldung: "vor den Todesminen kein Buff-Essen drin, aber keine
    -- Erinnerung"): jeder Buff, dessen Tooltip "Erfahrung" nennt, galt als
    -- satt - auch dauerhafte (ohne Ablauf, etwa ein Erfahrungsbonus des
    -- Servers). Fuer "Erfahrung" zaehlen jetzt nur Buffs mit Laufzeit
    -- (timed); dazu je Buff der Name fuer /wcui essen.
    local names, tips, timed, labels, timedLabels = {}, {}, {}, {}, {}
    for i = 1, 40 do
        local ok, a = pcall(ua.GetAuraDataByIndex, "player", i, "HELPFUL")
        if not ok or K.IsSecret(a) then return nil end
        if not a then break end
        local n = K.Plain(a.name)
        if type(n) == "string" then names[#names + 1] = n:lower() end
        local tip = AuraTip(a)
        if tip then
            tips[#tips + 1] = tip
            labels[#tips] = type(n) == "string" and n or "?"
            local d = K.Plain(a.duration)
            -- 1.0.4.8 (Bericht: "Satt: Buff mit Laufzeit, Tooltip nennt
            -- Erfahrung" ohne Essen): auch Ereignis-Buffs laufen ab, aber nach
            -- Tagen. Essen haelt hoechstens ein, zwei Stunden.
            -- 1.0.4.9 (Bericht: "Satt: Buff 'Gut erholt'"): Erholung gibt
            -- Erfahrung und laeuft ab, ist aber kein Essen.
            local rest = type(n) == "string" and HasWord(n:lower(), R.REST_WORDS)
            if not rest and type(d) == "number" and d > 0 and d <= R.FOOD_MAX_DURATION then
                timed[#timed + 1] = tip
                timedLabels[#timed] = type(n) == "string" and n or "?"
            end
        end
    end
    labels.timed = timedLabels
    return names, tips, timed, labels
end
R.HelpfulNames = HelpfulNames
R.FOOD_MAX_DURATION = 2 * 3600
-- Buffs der Erholung (Gasthaus, Ruhe): geben Erfahrung, machen nicht satt.
R.REST_WORDS = { "erholt", "ausgeruht", "erholung", "rested", "well rested" }

-- Warum gilt der Spieler als satt? Text oder nil.
function R.FedReason(names, tips, timed, labels)
    for _, n in ipairs(names or {}) do
        if HasWord(n, R.FED_WORDS) then return "Buff „" .. n .. "“ (Name)" end
    end
    for i, t in ipairs(tips or {}) do
        if HasWord(t, R.FED_WORDS) then return "Buff „" .. tostring(labels and labels[i] or "?") .. "“ (Tooltip: satt)" end
    end
    for i, t in ipairs(timed or {}) do
        if HasWord(t, R.XP_WORDS) then
            local tl = labels and labels.timed
            return "Buff „" .. tostring(tl and tl[i] or "?") .. "“ (Laufzeit, Tooltip nennt Erfahrung)"
        end
    end
    return nil
end
-- DAS SPIEL SAGT NEIN (6.110.5.0, Beta-Test mit Bild: Rolle des Schutzes
-- aktiv, die Erinnerung wollte trotzdem das schwaechere Verteidigungs-
-- elixier - die Rolle lag nicht mehr in der Tasche, R.SameStatActive
-- kannte sie nicht). Benutzt der Spieler ein Verbrauchsgut und das Spiel
-- antwortet "Ein maechtigerer Zauber ist bereits aktiv"
-- (SPELL_FAILED_AURA_BOUNCED), schweigt die Erinnerung zu genau diesem
-- Gegenstand, bis einer der Buffs von dem Moment endet (der staerkere
-- ist dann ausgelaufen). Nur gelesen: Hooks hinter dem Benutzen,
-- die Fehlermeldung des Spiels.
R.bounced = {}          -- [Gegenstand] = { Buffnamen beim Abweisen }
R.lastUse = { id = nil, t = 0 }
R.BOUNCE_WINDOW = 2
local function NoteUse(id)
    id = K.Plain(id)
    if type(id) ~= "number" then return end
    R.lastUse.id, R.lastUse.t = id, (_G.GetTime and K.Plain(_G.GetTime())) or 0
end
do
    local cc = _G.C_Container
    if _G.hooksecurefunc and cc and type(cc.UseContainerItem) == "function" then
        _G.hooksecurefunc(cc, "UseContainerItem", function(bag, slot)
            local ok, id = pcall(cc.GetContainerItemID, bag, slot)
            if ok then NoteUse(id) end
        end)
    end
    if _G.hooksecurefunc and type(_G.UseItemByName) == "function" then
        _G.hooksecurefunc("UseItemByName", function(name)
            local ci = _G.C_Item
            local inst = (ci and ci.GetItemInfoInstant) or _G.GetItemInfoInstant
            if inst then local ok, id = pcall(inst, name) if ok then NoteUse(id) end end
        end)
    end
end
function R.IsBounceText(msg)
    msg = K.Plain(msg)
    if type(msg) ~= "string" then return false end
    local g = _G.SPELL_FAILED_AURA_BOUNCED
    if type(g) == "string" and msg == g then return true end
    return msg:find("mächtigerer Zauber", 1, true) ~= nil or msg:find("more powerful spell", 1, true) ~= nil
end
function R.OnUIError(msg, names)
    if not R.IsBounceText(msg) then return false end
    local now = (_G.GetTime and K.Plain(_G.GetTime())) or 0
    local id = R.lastUse.id
    local hit = false
    if id and now - (R.lastUse.t or 0) <= R.BOUNCE_WINDOW then
        if not names then names = HelpfulNames() end
        R.bounced[id] = names or {}
        hit = true
    end
    local cast = R.lastCast.name
    if cast and now - (R.lastCast.t or 0) <= R.BOUNCE_WINDOW then
        if not names then names = HelpfulNames() end
        R.bouncedSpell[cast] = names or {}
        R.anyBounced = true
        R.lastCast.name = nil
        hit = true
    end
    return hit
end
-- Weist das Spiel diesen Gegenstand gerade ab? Bis ein Buff von damals fehlt.
function R.Bounced(id, names)
    local snap = R.bounced[id]
    if not snap then return false end
    for _, n in ipairs(snap) do
        if not R.ExactName(names, n) then R.bounced[id] = nil return false end
    end
    return true
end
do
    local ev = CreateFrame("Frame")
    pcall(ev.RegisterEvent, ev, "UI_ERROR_MESSAGE")
    pcall(ev.RegisterEvent, ev, "UNIT_SPELLCAST_SENT")
    ev:SetScript("OnEvent", WeintCodex.Measured("Erinnerungen", function(_, event, a1, msg, _, a4)
        if event == "UNIT_SPELLCAST_SENT" then
            if a1 == "player" then R.NoteCast(a4, msg) end
            return
        end
        if R.OnUIError(msg) and R.Schedule then R.Schedule(true, false, false) end
    end))
end

-- Genau dieser Name (ohne Gross/Klein), kein Teilwort: "Staerke" einer
-- Rolle ist nicht "Machtwort: Seelenstaerke".
function R.ExactName(names, name)
    local want = type(name) == "string" and name:lower() or nil
    if not want then return false end
    for _, n in ipairs(names) do
        if type(n) == "string" and n:lower() == want then return true end
    end
    return false
end

-- 6.103.3.0 (Beta-Test: schwaches Verteidigungselixier vorgeschlagen,
-- obwohl eine staerkere Rolle der Ruestung aktiv war): zwei
-- Verbrauchsgueter, die DENSELBEN Wert heben, stapeln sich nicht (wie in
-- Classic). Liegt der Buff eines bekannten Verbrauchsguts (in dieser
-- Sitzung in einer Tasche gesehen) mit einem gemeinsamen Wert an, kein
-- Vorschlag. Andere Buffs (Aura der Hingabe ...) zaehlen nicht - die
-- stapeln sich. 6.103.2.0 schloss Rolle und Elixier pauschal aus: falsch.
-- Ist der Buff eines anderen bekannten Verbrauchsguts aktiv, das einen
-- Wert dieses hebt? (bagCache: in dieser Sitzung in einer Tasche gesehen.)
function R.SameStatActive(entry, names)
    if not (entry and entry.stats and bagCache) then return false end
    for _, e in pairs(bagCache) do
        if e and e ~= entry and e.kind == "elixir" and type(e.spell) == "string" and e.stats
           and R.ExactName(names, e.spell) then
            for k in pairs(entry.stats) do if e.stats[k] then return true end end
        end
    end
    return false
end

local function AnyName(names, words)
    for _, n in ipairs(names) do
        if HasWord(n, words) then return true end
    end
    return false
end

-- /wcui essen (6.30.28.0): was WeintCodex in der Tasche fuer Essen haelt -
-- je Verbrauchsgut Klasse/Unterklasse, Zauber und Urteil. Messen statt raten.
function R.FoodReport()
    local out = {}
    local cc, ci = _G.C_Container, _G.C_Item
    local instant = (ci and ci.GetItemInfoInstant) or _G.GetItemInfoInstant
    if not (cc and cc.GetContainerNumSlots and cc.GetContainerItemID and instant) then
        return { "Taschen nicht lesbar." }
    end
    local seen = {}
    for bag = 0, tonumber(_G.NUM_BAG_SLOTS) or 4 do
        local okN, n = pcall(cc.GetContainerNumSlots, bag)
        n = okN and K.Plain(n)
        for slot = 1, type(n) == "number" and n or 0 do
            local okI, id = pcall(cc.GetContainerItemID, bag, slot)
            id = okI and K.Plain(id)
            if type(id) == "number" and not seen[id] then
                seen[id] = true
                local ok, _, _, _, _, _, classID, subID = pcall(instant, id)
                if ok and K.Plain(classID) == 0 then
                    bagCache[id] = nil
                    local e = R.BagItemKind(id)
                    local name = (type(e) == "table" and e.name) or ("Gegenstand " .. id)
                    local getSpell = (ci and ci.GetItemSpell) or _G.GetItemSpell
                    local okS, sp = pcall(getSpell or function() end, id)
                    local verdict = e == nil and "Client weiß es noch nicht" or (e and e.kind) or "kein Buff erkannt"
                    out[#out + 1] = string.format("%s: Unterklasse %s, Zauber %s → %s",
                        tostring(type(e) == "table" and e.name or name), tostring(K.Plain(subID)),
                        tostring(okS and K.Plain(sp) or "-"), verdict)
                end
            end
        end
    end
    if #out == 0 then out[1] = "Keine Verbrauchsgüter in den Taschen." end
    -- 1.0.4.7: und warum (nicht) erinnert wird.
    local names, tips, timed, labels = HelpfulNames()
    if not names then
        out[#out + 1] = "Buffs: vom Client nicht lesbar (Kampf?) – keine Erinnerung."
    else
        local why = R.FedReason(names, tips, timed, labels)
        out[#out + 1] = "Satt: " .. (why or "nein")
        if AnyName(names, R.EATING_WORDS) then out[#out + 1] = "Isst/trinkt gerade – keine Erinnerung." end
    end
    out[#out + 1] = "Seite Essen: " .. (Opt("bagFood") and "an" or "aus")
        .. " · Wo: " .. tostring(Opt("foodWhere")) .. " · in Stadt/Gasthaus: " .. (Opt("foodResting") and "ja" or "nein")
        .. " · erst mit Gegner: " .. (Opt("foodOnTarget") and "an" or "aus")
        .. " · ruhend jetzt: " .. (K.Bool(_G.IsResting and _G.IsResting(), false) and "ja" or "nein")
    out[#out + 1] = "Erinnern darf jetzt: " .. (R.FoodAllowed(R.Fighting()) and "ja" or "nein")
    return out
end

-- Erinnerungen aus der Tasche: Liste von { text, icon }.
function R.BagBuffs(out, only)
    out = out or {}
    local wantFood, wantElixir = Opt("bagFood"), Opt("bagElixir")
    if only == "food" then wantElixir = false elseif only == "elixir" then wantFood = false end
    if not (wantFood or wantElixir) then return out end
    local cc = _G.C_Container
    if not (cc and cc.GetContainerNumSlots and cc.GetContainerItemID) then return out end
    if K.Bool(_G.IsMounted and _G.IsMounted(), false) or K.Bool(_G.UnitOnTaxi and _G.UnitOnTaxi("player"), false)
       or K.Bool(_G.UnitIsDeadOrGhost and _G.UnitIsDeadOrGhost("player"), false) then
        return out
    end
    local names, tips, timed, labels = HelpfulNames()
    if not names then return out end
    if AnyName(names, R.EATING_WORDS) then return out end   -- isst gerade
    local level = K.Plain(_G.UnitLevel and _G.UnitLevel("player"))
    level = type(level) == "number" and level or 0
    local maxLevel = R.MaxLevel()
    local leveling = level < maxLevel
    local atMax = level >= maxLevel
    -- Keine Sorte vorschreiben (6.27.0.2, Beta-Test: "er moechte, dass ich
    -- die Suppe nehme - ich nehme aber das Fleisch"): die Erinnerung nennt,
    -- dass Buff-Essen da ist und wie viele Sorten, nicht welches.
    local food, xp, elixir = nil, nil, nil
    local class = PlayerClass()
    local foodKinds, xpKinds = 0, 0
    local foodIds, xpIds = {}, {}
    for bag = 0, tonumber(_G.NUM_BAG_SLOTS) or 4 do
        local okN, n = pcall(cc.GetContainerNumSlots, bag)
        n = okN and K.Plain(n)
        for slot = 1, type(n) == "number" and n or 0 do
            local okI, id = pcall(cc.GetContainerItemID, bag, slot)
            id = okI and K.Plain(id)
            local e = type(id) == "number" and R.BagItemKind(id)
            if e and e.minLevel <= level then
                -- 1.0.13.0 (Wunsch): auf der Hoechststufe bringt Erfahrungsessen
                -- nichts mehr - keine Erinnerung dafuer.
                if (e.kind == "xp" and not atMax) or e.kind == "food" then
                    if not e._counted then
                        e._counted = true
                        foodKinds = foodKinds + 1
                        foodIds[#foodIds + 1] = id
                        if e.kind == "xp" then xpKinds = xpKinds + 1 xpIds[#xpIds + 1] = id end
                    end
                    if e.kind == "xp" and leveling then xp = xp or { id = id, e = e } end
                    food = food or { id = id, e = e }
                elseif e.kind == "elixir" and not elixir and R.StatsUseful(e.stats, class) then
                    local hand = e.weapons and R.WeaponHandFor(e.weapons)
                    -- Gehoert auf eine Waffe, die nicht getragen wird: keine
                    -- Erinnerung (kein Stab in der Hand, keine Rolle fuer den Stab).
                    if not e.weapons or hand then
                        local has = AnyName(names, { e.spell:lower() })
                            or (hand and HandEnchanted(hand))
                        -- Eine Rolle ist schon aktiv, wenn ein Buff denselben
                        -- Wert hebt (Rollen werden von gleichartigen Buffs
                        -- ueberschrieben).
                        if not has and e.scroll and e.stats then
                            for k in pairs(e.stats) do
                                if AnyName(tips, R.STAT_WORDS[k]) then has = true break end
                            end
                        end
                        if not has and R.SameStatActive(e, names) then has = true end
                        if not has and R.Bounced(id, names) then has = true end
                        if not has then elixir = { id = id, e = e } end
                    end
                end
            end
        end
    end
    for _, e in pairs(bagCache) do if e then e._counted = nil end end
    if wantFood then
        -- Satt ist, wer einen Essensbuff hat (Name) oder irgendeinen Buff,
        -- der laut Tooltip Erfahrung gibt oder satt macht.
        local fed = R.FedReason(names, tips, timed, labels) ~= nil
        if not Opt("foodPreferXp") then xp = nil end
        local pick = (xp and leveling) and xp or food
        if pick and not fed then
            local kinds = (xp and leveling) and xpKinds or foodKinds
            local what = (xp and leveling) and "Essen mit Erfahrungsbuff" or "Essen mit Buff"
            out[#out + 1] = { text = string.format("Nicht satt – %s in der Tasche%s", what,
                                  kinds > 1 and string.format(" (%d Sorten)", kinds) or ""),
                              icon = ItemIcon(pick.id),
                              -- 6.39.0.0: anklicken isst (eine Sorte) oder zeigt die Auswahl.
                              pick = { items = (xp and leveling) and xpIds or foodIds } }
        end
    end
    if wantElixir and elixir then
        out[#out + 1] = { text = elixir.e.name .. " in der Tasche – Buff fehlt", icon = ItemIcon(elixir.id),
                          pick = { items = { elixir.id }, hand = elixir.e.weapons and R.WeaponHandFor(elixir.e.weapons) or nil } }
    end
    return out
end

-- An einem ruhigen Ort (Stadt, Gasthaus - das Spiel sagt "ruhend") und
-- der Schalter an? Dann zeigt WeintCodex keine Erinnerung und kein Symbol.
function R.Quiet()
    if Opt("hideResting") and K.Bool(_G.IsResting and _G.IsResting(), false) then return true end
    -- 1.0.4.1: beim Angeln keine Erinnerungen.
    local FI = WeintCodex.UIFishing
    if FI and FI.Busy then
        local ok, busy = pcall(FI.Busy)
        if ok and busy then return true end
    end
    return false
end

-- Ein Gegner im Ziel (lebend, angreifbar)? Unbekannt zaehlt als nein.
function R.HostileTarget()
    local function ask(f, ...)
        if type(f) ~= "function" then return nil end
        local ok, v = pcall(f, ...)
        return ok and K.Bool(v, false) or false
    end
    return ask(_G.UnitExists, "target") and ask(_G.UnitCanAttack, "player", "target")
        and not ask(_G.UnitIsDead, "target") or false
end

local function Alpha() return math.max(0.1, math.min(1, (tonumber(Opt("alpha")) or 100) / 100)) end
R.Alpha = Alpha

-- 6.61.16.0 (Beta-Test: "Mal der Wildnis wurde beim Einstieg in den Kampf
-- angezeigt, obwohl alle den Buff hatten"): im Kampf gibt der Client die
-- eigenen Auren nicht mehr heraus - die Abfrage antwortet "nichts", nicht
-- "geheim", und das las sich als "fehlt". Und PLAYER_REGEN_DISABLED kommt,
-- bevor InCombatLockdown "ja" sagt. Kampf ist deshalb: Sperre ODER das
-- Ereignis. Im Kampf wird
-- kein Buff als fehlend gemeldet - "weiss nicht" ist nicht "fehlt".
-- 1.0.8.0 (Meldung: "im Dungeon keine Erinnerung mehr, nach Logout geht
-- es wieder"): kam PLAYER_REGEN_ENABLED nicht an (Ende des Kampfes hinter
-- einem Ladebildschirm), galt R.fighting fuer immer - nur noch die Uhr,
-- keine Auren. Das Ereignis zaehlt deshalb nur die ersten Sekunden, bis die
-- Sperre selbst "Kampf" sagt (R.FIGHT_LAG); danach allein die Sperre. Und
-- ein Ladebildschirm setzt es zurueck.
R.fighting = false
R.FIGHT_LAG = 3
function R.Fighting()
    if K.InCombat() then return true end
    if not R.fighting then return false end
    local at = R.fightingAt
    if at == nil then return true end
    local now = _G.GetTime and K.Plain(_G.GetTime()) or 0
    if type(now) == "number" and now - at < R.FIGHT_LAG then return true end
    R.fighting = false
    return false
end
function R.SetFighting(on)
    R.fighting = on and true or false
    R.fightingAt = on and (_G.GetTime and K.Plain(_G.GetTime()) or 0) or nil
    -- Nach Ablauf der Frist noch einmal ansehen (kein Ereignis sagt es).
    if on then R.Recheck(R.FIGHT_LAG) end
end
R.BLIND_IN_COMBAT = { buff = true }

R.BUFF_GRACE = 2
R.missingSince = setmetatable({}, { __mode = "k" })
-- Noch einmal nachsehen, wenn die Frist um ist (kein Ereignis sagt es).
function R.Recheck(delay)
    if _G.C_Timer and _G.C_Timer.After then
        _G.C_Timer.After(delay + 0.05, function() R.Schedule(true, false, false) end)
    end
end

-- 6.103.1.0 (Beta-Test: "Zorn der Gerechtigkeit fehlt" kam beim Auslaufen
-- nicht): im Kampf sind die eigenen Auren blind - aber einen Buff, den du
-- selbst gewirkt hast und dessen Dauer bekannt ist, zaehlt die eigene Uhr
-- der Buffzeiten (ui/bufftimes.lua). Ist sie abgelaufen, fehlt er sicher
-- (ausser er wurde neu gewirkt - dann laeuft die Uhr wieder).
function R.ClockHit(rule)
    local BTm = WeintCodex.UIBuffTimes
    if not (BTm and BTm.ClockState) or type(rule.spell) ~= "string" then return nil end
    local sp = R.Resolve(rule.spell)
    if not (sp and sp.id) then return nil end
    if BTm.ClockState(sp.id) ~= "expired" then return nil end
    return { text = (rule.label or sp.name or rule.spell) .. " fehlt", icon = sp.icon }
end

-- Unverteilte Talentpunkte, wie der Client sie nennt; nil = unbekannt.
-- 1.0.5.35: der hoechste Wert aller Quellen - eine Quelle, die es gibt,
-- aber immer 0 sagt, verdeckte vorher die anderen. Dritte Quelle: Stufe
-- minus 9 minus verteilte Punkte der Baeume (Regel des klassischen Spiels).
function R.SpentTalents()
    if type(_G.GetNumTalentTabs) ~= "function" or type(_G.GetTalentTabInfo) ~= "function" then return nil end
    local ok, tabs = pcall(_G.GetNumTalentTabs)
    tabs = ok and K.Plain(tabs) or nil
    if type(tabs) ~= "number" or tabs < 1 then return nil end
    local sum = 0
    for i = 1, tabs do
        local ok2, a, b, c, d, e = pcall(_G.GetTalentTabInfo, i)
        if not ok2 then return nil end
        -- Classic: name, icon, pointsSpent; neuere: id, name, desc, icon, pointsSpent.
        local n = K.Plain(c)
        if type(n) ~= "number" then n = K.Plain(e) end
        if type(n) ~= "number" then return nil end
        sum = sum + n
    end
    return sum
end

function R.UnspentTalents()
    local best
    for _, f in ipairs({ function() return _G.UnitCharacterPoints("player") end,
                         function() return _G.GetUnspentTalentPoints() end }) do
        local ok, n = pcall(f)
        n = ok and K.Plain(n) or nil
        if type(n) == "number" and (not best or n > best) then best = n end
    end
    local lvl = _G.UnitLevel and K.Plain(_G.UnitLevel("player"))
    -- 1.0.5.39: direkt nach dem Aufstieg nennt UnitLevel oft noch die alte
    -- Stufe - PLAYER_LEVEL_UP bringt die neue mit (R.levelHint).
    if type(R.levelHint) == "number" and (type(lvl) ~= "number" or R.levelHint > lvl) then lvl = R.levelHint end
    local spent = R.SpentTalents()
    if type(lvl) == "number" and spent then
        local n = math.max(0, lvl - 9) - spent
        if not best or n > best then best = n end
    end
    return best
end

function R.TalentHit()
    if not Opt("talentPoints") then return nil end
    local n = R.UnspentTalents()
    if type(n) ~= "number" or n <= 0 then return nil end
    return { text = n == 1 and "1 Talentpunkt zu vergeben" or (n .. " Talentpunkte zu vergeben") }
end

-- 1.0.5.18: darf die Essenserinnerung jetzt? Nur ihre eigenen Schalter -
-- vorher schwieg sie in Stadt und Gasthaus, sobald eine der allgemeinen
-- Sperren griff (ruhige Orte, "Wo", "erst mit Gegner", Erinnerungen aus).
function R.FoodAllowed(fighting)
    if not Opt("bagFood") or fighting then return false end
    local FI = WeintCodex.UIFishing
    if FI and FI.Busy then
        local ok, busy = pcall(FI.Busy)
        if ok and busy then return false end
    end
    if not Opt("foodResting") and K.Bool(_G.IsResting and _G.IsResting(), false) then return false end
    local where = Opt("foodWhere")
    if where == "group" and not InGroup() then return false end
    if where == "instance" and not InInstance() then return false end
    if Opt("foodOnTarget") and not R.HostileTarget() then return false end
    return true
end

-- 1.0.16.5 (Wunsch: "Sobald Hexenmeister in einer Gruppe sind und einen
-- Seelenstein vergeben koennen, muss ein Reminder kommen"): fuer dich als
-- Hexenmeister, in der Gruppe, ausserhalb des Kampfes - ein Seelenstein
-- liegt in der Tasche, seine Abklingzeit ist um, und niemand in der Gruppe
-- traegt "Seelenstein-Auferstehung". Unlesbare Auren (geheim) = kein
-- Urteil, keine Erinnerung. Gegenstaende und Auren aus Classic.
R.SOULSTONE_ITEMS = { 16896, 16895, 16893, 16892, 5232 }   -- stärkster zuerst
R.SOULSTONE_AURAS = { [20707] = true, [20762] = true, [20763] = true, [20764] = true, [20765] = true }
R.SOULSTONE_WORDS = { "seelenstein", "soulstone" }
local SS_PARTY = { "player", "party1", "party2", "party3", "party4" }
local SS_RAID = {}
for i = 1, 40 do SS_RAID[i] = "raid" .. i end

-- true = traegt den Stein, false = sicher nicht, nil = nicht lesbar.
-- 1.0.17.2 (Spieler: "der Reminder klappt immer noch nicht"): gefragt wird
-- nur nach EIGENEN Auren (Filter PLAYER) - den Stein legt der Hexenmeister
-- selbst. Fremde Buffs sind in 12.x oft geheim; eine einzige solche Aura
-- brach bisher die ganze Pruefung ab ("kein Urteil"). Eine unlesbare Aura
-- ueberspringt jetzt nur sich selbst.
function R.UnitHasSoulstone(u)
    local cu = _G.C_UnitAuras
    if not (cu and cu.GetAuraDataByIndex) then return nil end
    local res, readable, hidden = false, 0, 0
    local function Scan(filter)
        for i = 1, 40 do
            local a = cu.GetAuraDataByIndex(u, i, filter)
            if type(a) == "nil" then return end
            local sid, name = K.Plain(a.spellId), K.Plain(a.name)
            if type(sid) ~= "number" and type(name) ~= "string" then
                hidden = hidden + 1
            else
                readable = readable + 1
                if type(sid) == "number" and R.SOULSTONE_AURAS[sid] then res = true return end
                if type(name) == "string" then
                    local l = name:lower()
                    for _, w in ipairs(R.SOULSTONE_WORDS) do
                        if l:find(w, 1, true) then res = true return end
                    end
                end
            end
        end
    end
    local ok = pcall(Scan, "HELPFUL|PLAYER")
    if ok and not res and hidden > 0 then ok = pcall(Scan, "HELPFUL") end
    if not ok then return nil end
    if res then return true end
    -- Nur Geheimes, nichts Lesbares: kein Urteil.
    if hidden > 0 and readable == 0 then return nil end
    return false
end

-- Stein in der Tasche: zuerst ueber die Nummern, dann ueber den Namen
-- (Forever kann Gegenstaende neu nummerieren).
function R.SoulstoneInBags()
    local count = (_G.C_Item and _G.C_Item.GetItemCount) or _G.GetItemCount
    if type(count) == "function" then
        for _, id in ipairs(R.SOULSTONE_ITEMS) do
            local ok, n = pcall(count, id)
            n = ok and K.Plain(n)
            if type(n) == "number" and n > 0 then return id end
        end
    end
    local cc = _G.C_Container
    if cc and cc.GetContainerNumSlots and cc.GetContainerItemID then
        for bag = 0, 4 do
            local okN, slots = pcall(cc.GetContainerNumSlots, bag)
            slots = okN and K.Plain(slots)
            for slot = 1, type(slots) == "number" and slots or 0 do
                local okI, id = pcall(cc.GetContainerItemID, bag, slot)
                id = okI and K.Plain(id)
                if type(id) == "number" then
                    local ci = _G.C_Item
                    local okName, nm = pcall(ci and ci.GetItemNameByID or _G.GetItemInfo, id)
                    nm = okName and K.Plain(nm)
                    if type(nm) == "string" then
                        local l = nm:lower()
                        for _, w in ipairs(R.SOULSTONE_WORDS) do
                            if l:find(w, 1, true) then return id end
                        end
                    end
                end
            end
        end
    end
    return nil
end

-- Seelenstein herstellen 1-5 (Lehrerbestand).
R.SOULSTONE_CREATE = { 693, 20752, 20755, 20756, 20757 }

local function SoulstoneCooling(ids)
    local f = (_G.C_Container and _G.C_Container.GetItemCooldown) or _G.GetItemCooldown
    if type(f) ~= "function" then return false end
    for _, id in ipairs(ids) do
        local ok, st, du = pcall(f, id)
        st, du = ok and K.Plain(st), ok and K.Plain(du)
        if type(st) == "number" and type(du) == "number" and st > 0 and du > 1.5 then return true end
    end
    return false
end

-- 1.1.9.0 (Spieler: "Seelenstein vergeben wird auch in Gruppen ab zwei
-- Personen angezeigt"; Wunsch: nur, wenn ein Heiler in der Gruppe ist).
-- Heiler ist, wem das Spiel die Rolle gibt (Gruppensuche) - oder, ohne
-- Rolle, wer in einer Heilerklasse den Heilbaum am weitesten hat. Den Baum
-- liest das Betrachten des Spiels (ueber die Warteschlange von "Segen
-- verteilen", ui/paladinbuffs.lua, eine Frage nach der anderen, nie im
-- Kampf). Die Klasse allein ist kein Heiler: ein Vergelter ist keiner.
-- true = sicher Heiler, false = sicher keiner, nil = noch unbekannt.
R.HEAL_CLASSES = { PRIEST = true, PALADIN = true, SHAMAN = true, DRUID = true }
function R.UnitIsHealer(u)
    local role = _G.UnitGroupRolesAssigned and K.Plain(_G.UnitGroupRolesAssigned(u))
    if role == "HEALER" then return true end
    if role == "TANK" or role == "DAMAGER" then return false end
    local cls
    if _G.UnitClass then local _, c = _G.UnitClass(u) cls = K.Plain(c) end
    if type(cls) ~= "string" then return nil end
    if not R.HEAL_CLASSES[cls] then return false end
    local PB = WeintCodex.UIPaladinBuffs
    local guid = _G.UnitGUID and K.Plain(_G.UnitGUID(u))
    if not (PB and PB.specOf and PB.TREE_ROLE and type(guid) == "string") then return nil end
    local tree = PB.specOf[guid]
    if tree then return PB.TREE_ROLE[cls] and PB.TREE_ROLE[cls][tree] == "HEALER" or false end
    if PB.QueueInspect then
        PB.QueueInspect(u, guid)
        R.AskTrees()
    end
    return nil
end

-- Laeuft "Segen verteilen" nicht (kein Paladin, aus), fragt die Erinnerung
-- selbst - mit derselben Warteschlange, damit nie zwei Fragen gleichzeitig
-- unterwegs sind.
function R.AskTrees()
    local PB = WeintCodex.UIPaladinBuffs
    if not (PB and PB.InspectNext) or (PB.On and PB.On()) or R.Fighting() then return end
    PB.InspectNext()
end
function R.OnInspect(guid)
    local PB = WeintCodex.UIPaladinBuffs
    if not (PB and PB.OnInspect) or (PB.On and PB.On()) then return end
    PB.OnInspect(guid)
    if _G.C_Timer and _G.C_Timer.After then
        _G.C_Timer.After(1.5, function() R.AskTrees() R.Schedule(true, false, false) end)
    end
end

function R.GroupHealer(units)
    local unknown = false
    for _, u in ipairs(units) do
        if K.Bool(_G.UnitExists and _G.UnitExists(u), false) then
            local h = R.UnitIsHealer(u)
            if h then return true end
            if h == nil then unknown = true end
        end
    end
    if unknown then return nil end
    return false
end

function R.SoulstoneHit()
    if not Opt("soulstone") or R.Fighting() or not InGroup() then return nil end
    if PlayerClass() ~= "WARLOCK" then return nil end
    local id = R.SoulstoneInBags()
    -- Abklingzeit laeuft: ein Stein liegt schon oder wurde eben benutzt.
    if SoulstoneCooling(id and { id } or R.SOULSTONE_ITEMS) then return nil end
    -- Ohne Stein in der Tasche: erinnern, wenn der Zauber gelernt ist -
    -- "weiss nicht" (nil) zaehlt nicht als gelernt.
    if not id and R.LearnedAny(R.SOULSTONE_CREATE) ~= true then return nil end
    local units = K.Bool(_G.IsInRaid and _G.IsInRaid(), false) and SS_RAID or SS_PARTY
    -- Ohne (bekannten) Heiler keine Erinnerung - "weiss nicht" auch nicht.
    if R.GroupHealer(units) ~= true then return nil end
    local readable = 0
    for _, u in ipairs(units) do
        if K.Bool(_G.UnitExists and _G.UnitExists(u), false) then
            local has = R.UnitHasSoulstone(u)
            if has then return nil end
            if has == false then readable = readable + 1 end
        end
    end
    if readable == 0 then return nil end   -- niemand lesbar: kein Urteil
    if not id then
        return { text = "Kein Seelenstein vergeben – erst einen herstellen", icon = ItemIcon(R.SOULSTONE_ITEMS[1]) }
    end
    return { text = "Kein Seelenstein vergeben – Heiler anvisieren, anklicken", icon = ItemIcon(id),
             pick = { items = { id } } }
end

-- Alle Erinnerungen, die jetzt gelten: die allgemeinen und das Essen.
function R.Active()
    local out = R.ActiveGeneral()
    if R.FoodAllowed(R.Fighting()) then R.BagBuffs(out, "food") end
    -- 1.1.39.0: die falsche Waffe zaehlt gerade im Kampf.
    local RX = WeintCodex.UIReminderExtra
    if RX and Opt("showReminders") then RX.GearHits(out) end
    -- 1.1.49.0: Jaeger, Faehrte passend zur Art des Gegners (ui/trackfit.lua).
    local TF = WeintCodex.UITrackFit
    if TF and not R.Quiet() then
        local fit = TF.Hit()
        if fit then out[#out + 1] = fit end
    end
    -- 1.0.5.35 (Spieler: „Talentpunkt-Erinnerung funktioniert noch immer
    -- nicht“): nur ihr eigener Schalter und kein Kampf - vorher schwieg sie
    -- in Stadt und Gasthaus (dort levelt man ab) und unter „Wo“.
    if not R.Fighting() then
        local t = R.TalentHit()
        if t then out[#out + 1] = t end
        local ss = R.SoulstoneHit()
        if ss then out[#out + 1] = ss end
        if RX and Opt("showReminders") and not R.Quiet() then
            local st = RX.StoneHit()
            if st then out[#out + 1] = st end
        end
        -- 1.0.5.69: Suche aus und Gruppenbuffs - eigene Schalter, nicht an
        -- ruhigen Orten, nicht beim Angeln.
        if not R.Quiet() then
            local GT = WeintCodex.UIGatherTrack
            if Opt("trackRemind") and GT and GT.TrackHit then
                local hit, wait = GT.TrackHit()
                if hit then out[#out + 1] = hit elseif wait then R.Recheck(wait) end
            end
            local GX = WeintCodex.UIGroupExtra
            if Opt("groupBuffs") and GX and GX.GroupMissing then
                for _, m in ipairs(GX.GroupMissing()) do
                    local who = m.names[1]
                    if #m.names == 2 then who = who .. ", " .. m.names[2]
                    elseif #m.names > 2 then who = who .. ", " .. m.names[2] .. " +" .. (#m.names - 2) end
                    out[#out + 1] = { text = m.label .. " fehlt: " .. who, icon = m.icon }
                end
            end
        end
    end
    return out
end

function R.ActiveGeneral()
    local out = {}
    if R.Quiet() then return out end
    if not Opt("showReminders") then return out end
    local fighting = R.Fighting()
    local where = Opt("where")
    if where == "group" and not InGroup() then return out end
    if where == "instance" and not InInstance() then return out end
    -- 1.0.5.68 (Bericht mit Pruefausgabe: ausserhalb des Dungeons kommt
    -- "Zorn der Gerechtigkeit fehlt", im Dungeon nie): als Tank ist man dort
    -- fast immer im Kampf, und ohne "Auch im Kampf" (ab Werk aus) kam gar
    -- nichts - auch nicht, was die eigene Uhr sicher weiss. Ein Buff, den du
    -- selbst gewirkt hast und dessen Zeit abgelaufen ist (R.ClockHit), wird
    -- jetzt auch im Kampf gemeldet; alles andere bleibt beim Schalter.
    if fighting and not Opt("remindInCombat") then
        for _, rule in ipairs(R.Here()) do
            local clock = rule.kind == "buff" and R.ClockHit(rule)
            if clock then out[#out + 1] = clock end
        end
        return out
    end
    -- Buffs und Essen erst mit Gegner im Ziel (Schalter, ab Werk aus).
    local buffsNow = not Opt("buffsOnTarget") or fighting or R.HostileTarget()
    for _, rule in ipairs(R.Here()) do
        local k = rule.kind
        if k == "buff" and not buffsNow then k = "skip" end
        local clock = fighting and k == "buff" and R.ClockHit(rule)
        if clock then
            out[#out + 1] = clock
        elseif (k == "buff" or k == "weapon" or k == "pet" or k == "happy" or k == "ammo" or k == "item")
           and not (fighting and R.BLIND_IN_COMBAT[k]) then
            local hit = R.Check(rule)
            -- 6.61.22.0 (Beta-Test: "Aspekt des Falken ploppte kurz vor
            -- Kampfbeginn auf"): beim Wechsel eines Aspekts (Segens, einer
            -- Ruestung) faellt der alte einen Augenblick vor dem neuen weg.
            -- Ein fehlender Buff zaehlt erst nach R.BUFF_GRACE Sekunden.
            if k == "buff" and R.BUFF_GRACE > 0 then
                if hit then
                    local now = _G.GetTime and K.Plain(_G.GetTime()) or 0
                    local since = R.missingSince[rule]
                    if not since then
                        R.missingSince[rule] = now
                        R.Recheck(R.BUFF_GRACE)
                        hit = nil
                    elseif now - since < R.BUFF_GRACE then
                        hit = nil
                    end
                else
                    R.missingSince[rule] = nil
                end
            end
            if hit then out[#out + 1] = hit end
        end
    end
    if not fighting and buffsNow then R.BagBuffs(out, "elixir") end
    return out
end

--------------------------------------------------
-- Anzeige: Erinnerungen
--------------------------------------------------

local MAX_LINES = 6
local banner

local function BuildBanner()
    banner = CreateFrame("Frame", "WeintCodexReminders", UIParent)
    banner:SetSize(260, 30)
    -- 6.142.0.0: unter den Fenstern des Spiels (siehe ui/reminderpick.lua).
    banner:SetFrameStrata("LOW")
    banner.kachel = K.Kachel(banner, { shadow = 6 })
    local a = C.warning or C.accent
    banner.strip = banner:CreateTexture(nil, "ARTWORK")
    banner.strip:SetPoint("TOPLEFT", banner, "TOPLEFT", 0, 0)
    banner.strip:SetPoint("BOTTOMLEFT", banner, "BOTTOMLEFT", 0, 0)
    banner.strip:SetWidth(3)
    banner.strip:SetColorTexture(a[1], a[2], a[3], 1)
    banner.lines = {}
    for i = 1, MAX_LINES do
        local icon = banner:CreateTexture(nil, "ARTWORK")
        icon:SetSize(18, 18)
        icon:SetPoint("TOPLEFT", banner, "TOPLEFT", 10, -8 - (i - 1) * 24)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        local text = K.NewText(banner, 13)
        text:SetPoint("LEFT", icon, "RIGHT", 8, 0)
        text:SetJustifyH("LEFT")
        banner.lines[i] = { icon = icon, text = text }
    end
    banner:Hide()
    banner.WCShowForUnlock = function(self, on)
        self._unlock = on and true or nil
        R.UpdateBanner()
    end
end

function R.UpdateBanner()
    if not banner then return end
    local TF = WeintCodex.UITrackFit
    if TF then TF.sealed = nil end   -- R.Active setzt es neu
    local list = banner._unlock and { { text = "Kampfschrei fehlt" }, { text = "Waffe (Haupthand) ohne Verzauberung" } }
        or R.Active()
    local n = math.min(#list, MAX_LINES)
    local widest = 0
    for i = 1, MAX_LINES do
        local line, item = banner.lines[i], list[i]
        if i <= n then
            line.text:SetText(item.text)
            line.text:Show()
            if item.icon then line.icon:SetTexture(item.icon) line.icon:Show() else line.icon:Hide() end
            local w = K.Plain(line.text:GetStringWidth())
            if type(w) == "number" and w > widest then widest = w end
        else
            line.text:Hide()
            line.icon:Hide()
        end
    end
    -- 6.39.0.0: Klick auf eine Erinnerung (ui/reminderpick.lua).
    if R.OnBanner then R.OnBanner(banner, list, n) end
    local scale = math.max(0.5, math.min(2.5, (tonumber(Opt("bannerScale")) or 100) / 100))
    -- 1.1.51.0: Faehrte bei verschluesselter Art - eigenes Feld, kein Zeilentext.
    if TF then TF.Tile(banner, n, scale, Alpha()) end
    if n == 0 then banner:Hide() return end
    banner:SetScale(scale)
    banner:SetAlpha(banner._unlock and 1 or Alpha())
    banner:SetSize(math.max(200, widest + 46), n * 24 + 12)
    banner:Show()
end
R.Banner = function() return banner end

--------------------------------------------------
-- Anzeige: Procs und Abklingzeiten
--------------------------------------------------

local procRow, cdRow

local function Icon(parent)
    local b = CreateFrame("Frame", nil, parent)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints(b)
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    b.cd:SetAllPoints(b)
    if b.cd.SetDrawEdge then b.cd:SetDrawEdge(false) end
    local top = CreateFrame("Frame", nil, b)
    top:SetAllPoints(b)
    top:SetFrameLevel((b.cd:GetFrameLevel() or 1) + 2)
    K.Border(top, 1, 0, 0, 0, 1, "OVERLAY")
    b.count = K.NewText(top, 12)
    b.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 2)
    b.shadow = K.Glow(b, { spread = 4, shadow = true })
    b:Hide()
    return b
end

local function Row(name)
    local f = CreateFrame("Frame", name, UIParent)
    f:SetSize(200, 36)
    f.icons = {}
    return f
end

-- Reihe mittig anordnen: n Symbole der Groesse s.
local function Arrange(row, n, s)
    local gap = 4
    local total = math.max(1, n * s + (n - 1) * gap)
    row:SetSize(total, s)
    for i = 1, n do
        local b = row.icons[i]
        b:SetSize(s, s)
        b:ClearAllPoints()
        b:SetPoint("LEFT", row, "LEFT", (i - 1) * (s + gap), 0)
    end
end

local function EnsureIcons(row, n)
    for i = #row.icons + 1, n do row.icons[i] = Icon(row) end
end

-- Laufzeit einer Aura an die Uhr - als Dauerobjekt, sonst offen
-- gerechnet, sonst gar nicht.
local function AuraClock(b, aura)
    local ua = _G.C_UnitAuras
    if aura.auraInstanceID and ua and ua.GetAuraDuration and b.cd.SetCooldownFromDurationObject then
        local ok, dur = pcall(ua.GetAuraDuration, "player", aura.auraInstanceID)
        if ok and dur and pcall(b.cd.SetCooldownFromDurationObject, b.cd, dur) then return end
    end
    local d, e = K.Plain(aura.duration), K.Plain(aura.expirationTime)
    if type(d) == "number" and type(e) == "number" and d > 0 then
        b.cd:SetCooldown(e - d, d)
    else
        b.cd:Clear()
    end
end

function R.UpdateProcs()
    if not procRow then return end
    local shown = {}
    procRow:SetAlpha(procRow._unlock and 1 or Alpha())
    if Opt("showProcs") and (procRow._unlock or not R.Quiet()) then
        for _, rule in ipairs(R.Here()) do
            if rule.kind == "proc" then
                local aura = procRow._unlock and { icon = 136116 } or R.PlayerAura(rule)
                if type(aura) == "table" then shown[#shown + 1] = { rule = rule, aura = aura } end
            end
        end
    end
    EnsureIcons(procRow, #shown)
    local s = Opt("iconSize") or 36
    Arrange(procRow, #shown, s)
    for i, b in ipairs(procRow.icons) do
        local it = shown[i]
        if it then
            local sp = R.Resolve(it.rule.spell) or {}
            b.icon:SetTexture(it.aura.icon or sp.icon)
            -- Stapel: geheim oder offen - SetText darf beides.
            local stacks = it.aura.applications
            local plain = K.Plain(stacks)
            if K.IsSecret(stacks) or (type(plain) == "number" and plain > 1) then b.count:SetText(stacks) else b.count:SetText("") end
            AuraClock(b, it.aura)
            b:Show()
        else
            b:Hide()
        end
    end
    procRow:SetShown(#shown > 0)
end

-- Abklingzeit einer Faehigkeit an die Uhr. Der globale Abklingzeitblitz
-- bleibt draussen, wo der Client ihn offen nennt.
local function SpellClock(b, id)
    local cs = _G.C_Spell
    if cs and cs.GetSpellCooldownDuration and b.cd.SetCooldownFromDurationObject then
        local ok, dur = pcall(cs.GetSpellCooldownDuration, id)
        if ok and dur and pcall(b.cd.SetCooldownFromDurationObject, b.cd, dur) then return end
    end
    local ok, start, duration, onGCD = pcall(function()
        if cs and cs.GetSpellCooldown then
            local info = cs.GetSpellCooldown(id)
            if type(info) == "table" then return info.startTime, info.duration, info.isOnGCD end
            return nil
        end
        if _G.GetSpellCooldown then return _G.GetSpellCooldown(id) end
        return nil
    end)
    if not ok or type(start) == "nil" or type(duration) == "nil" then b.cd:Clear() return end
    if K.Bool(onGCD, false) then b.cd:Clear() return end
    -- Offen und 0: bereit. Geheim: der Client zeichnet es selbst.
    local d = K.Plain(duration)
    if type(d) == "number" and d <= 0 then b.cd:Clear() return end
    pcall(b.cd.SetCooldown, b.cd, start, duration)
end

function R.UpdateCooldowns()
    if not cdRow then return end
    local list = {}
    cdRow:SetAlpha(Alpha())
    if Opt("showCooldowns") and not R.Quiet() then
        for _, rule in ipairs(R.Here()) do
            if rule.kind == "cooldown" then
                local sp = R.Resolve(rule.spell)
                if sp and sp.id then list[#list + 1] = sp end
            end
        end
    end
    EnsureIcons(cdRow, #list)
    Arrange(cdRow, #list, Opt("cdSize") or 32)
    for i, b in ipairs(cdRow.icons) do
        local sp = list[i]
        if sp then
            b.icon:SetTexture(sp.icon)
            b.count:SetText("")
            SpellClock(b, sp.id)
            b:Show()
        else
            b:Hide()
        end
    end
    cdRow:SetShown(#list > 0)
end

R.Rows = function() return procRow, cdRow end

-- EREIGNISSE SAMMELN (6.6.1.8, Beta-Test: "das Addon verbraucht 10 bis
-- 40 MB"). SPELL_UPDATE_COOLDOWN kommt im Kampf bei jedem Zauber
-- mehrfach, UNIT_AURA bei jedem Buff - und jede Auswertung legt Tabellen
-- an (Regeln, Zauberinfos, Auren des Clients). Jetzt merkt sich ein
-- Ereignis nur, WAS neu zu zeichnen ist; ausgewertet wird hoechstens
-- einmal je Zehntelsekunde.
local pending, queued = {}, false
local function Flush()
    queued = false
    local b, p, c = pending.banner, pending.procs, pending.cooldowns
    pending.banner, pending.procs, pending.cooldowns = nil, nil, nil
    if b then R.UpdateBanner() end
    if p then R.UpdateProcs() end
    if c then R.UpdateCooldowns() end
end
R.Flush = Flush

function R.Schedule(banner, procs, cooldowns)
    if banner then pending.banner = true end
    if procs then pending.procs = true end
    if cooldowns then pending.cooldowns = true end
    if queued then return end
    queued = true
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(R.FLUSH_DELAY, Flush) else Flush() end
end
R.FLUSH_DELAY = 0.1

function R.UpdateAll()
    R.UpdateBanner()
    R.UpdateProcs()
    R.UpdateCooldowns()
end

--------------------------------------------------
-- Aufbau
--------------------------------------------------

local function Enable()
    BuildBanner()
    procRow = Row("WeintCodexProcs")
    cdRow = Row("WeintCodexCooldowns")
    procRow.WCShowForUnlock = function(self, on) self._unlock = on and true or nil R.UpdateProcs() end
    K.RegisterMover(banner, "reminders", "Erinnerungen", K.Layout("reminders"))
    K.RegisterMover(procRow, "procs", "Buffs und Procs", K.Layout("procs"))
    K.RegisterMover(cdRow, "cooldowns", "Abklingzeiten", K.Layout("cooldowns"))

    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED",
        "UNIT_AURA", "UNIT_PET", "UNIT_INVENTORY_CHANGED", "GROUP_ROSTER_UPDATE", "ZONE_CHANGED_NEW_AREA",
        "SPELL_UPDATE_COOLDOWN", "SPELL_UPDATE_CHARGES", "READY_CHECK", "PLAYER_MOUNT_DISPLAY_CHANGED",
        "BAG_UPDATE_DELAYED", "UNIT_HAPPINESS", "PLAYER_UPDATE_RESTING",
        "PLAYER_LEVEL_UP", "CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE", "PLAYER_TARGET_CHANGED",
        "PLAYER_ROLES_ASSIGNED", "INSPECT_READY" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    pcall(ev.RegisterEvent, ev, "SPELLS_CHANGED")
    ev:SetScript("OnEvent", K.Measured("Erinnerungen", function(_, event, unit)
        if event == "INSPECT_READY" then R.OnInspect(unit) return end
        if event == "UNIT_AURA" or event == "UNIT_INVENTORY_CHANGED" or event == "UNIT_PET" then
            if unit ~= "player" then return end
        end
        if event == "PLAYER_REGEN_DISABLED" then R.SetFighting(true)
        elseif event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_ENTERING_WORLD" then R.SetFighting(false) end
        if event == "SPELLS_CHANGED" or event == "PLAYER_ENTERING_WORLD" then R.ClearCache() end
        if event == "PLAYER_ENTERING_WORLD" and not R.seededNow then
            R.seededNow = true
            R.SeedClass(Opt("rules"))
            R.SeedStone(Opt("rules"))
        end
        if event == "SPELL_UPDATE_COOLDOWN" or event == "SPELL_UPDATE_CHARGES" then
            R.Schedule(false, false, true)
            return
        end
        R.Schedule(true, event == "UNIT_AURA", false)
        if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_UPDATE_RESTING" then R.Schedule(true, true, true) end
    end))
    -- Waffenverzauberungen laufen ab, ohne dass ein Ereignis kommt: ein
    -- ruhiger Takt, alle fuenf Sekunden.
    local acc = 0
    ev:SetScript("OnUpdate", K.Measured("Erinnerungen", function(_, el)
        acc = acc + (el or 0)
        if acc < 5 then return end
        acc = 0
        R.UpdateBanner()
    end))
    R.UpdateAll()
    if WeintCodex.UIBuffTimes then WeintCodex.UIBuffTimes.Enable() end
end

--------------------------------------------------
-- Einstellungen
--------------------------------------------------

-- "/wcui erinnerungen prüfen" (1.0.5.67, Bericht: "Zorn der Gerechtigkeit
-- erinnert als Tank immer noch nicht"): je Regel der Klasse, was WeintCodex
-- gerade sieht - gelernt, Rolle, ob der Buff lesbar ist. Ohne das laesst
-- sich von aussen nicht sagen, an welcher der drei Stellen es haengt.
function R.Diagnose()
    local out = {}
    local class = PlayerClass()
    local PB = WeintCodex.UIPaladinBuffs
    local tree = PB and PB.ReadTrees and PB.ReadTrees(false) or nil
    local group = _G.UnitGroupRolesAssigned and K.Plain(_G.UnitGroupRolesAssigned("player")) or nil
    local role = PB and PB.RoleOf and PB.RoleOf("player", class) or nil
    out[#out + 1] = "Klasse " .. tostring(class) .. " · Talentbaum mit den meisten Punkten: " .. tostring(tree or "unbekannt")
        .. " · Rolle der Gruppe: " .. tostring(group or "keine") .. " · erkannte Rolle: " .. tostring(role or "unbekannt")
    local fight = K.InCombat and K.InCombat()
    out[#out + 1] = fight and "Im Kampf: Buffs sind nicht lesbar – gemeldet wird nur, was die eigene Uhr als abgelaufen kennt." or "Außerhalb des Kampfes."
    local inst = InInstance()
    out[#out + 1] = "Ort: " .. (inst and "Instanz" or "offene Welt") .. " · Erinnerungen " .. (Opt("showReminders") and "an" or "AUS")
        .. " · Wo: " .. tostring(Opt("where") or "überall") .. " · Auch im Kampf: " .. (Opt("remindInCombat") and "ja" or "nein")
        .. " · erst mit Gegner im Ziel: " .. (Opt("buffsOnTarget") and "JA" or "nein")
        .. (R.Quiet() and " · RUHT (Gasthaus/Stadt oder Angeln)" or "")
    out[#out + 1] = "Gerade gemeldet: " .. #R.Active()
    for _, rule in ipairs(R.Rules()) do
        if rule.class == class or rule.class == R.ALL or rule.class == nil then
            local line = "• " .. tostring(R.BaseRuleText and R.BaseRuleText(rule) or rule.kind)
            local why = {}
            if rule.learned then
                local l = R.Learned(rule)
                why[#why + 1] = "gelernt: " .. (l == true and "ja" or l == false and "NEIN" or "unbekannt")
            end
            if rule.role then
                why[#why + 1] = "braucht Rolle " .. rule.role .. (role == rule.role and " (passt)" or " (PASST NICHT)")
            end
            why[#why + 1] = "gilt: " .. (R.Applies(rule) and "ja" or "NEIN")
            if rule.kind == "buff" then
                local a = R.PlayerAura(rule)
                why[#why + 1] = "Buff: " .. (a == false and "fehlt" or a == nil and "NICHT LESBAR" or "aktiv")
                local BTm = WeintCodex.UIBuffTimes
                local sp = type(rule.spell) == "string" and R.Resolve(rule.spell) or nil
                local st = BTm and BTm.ClockState and sp and sp.id and BTm.ClockState(sp.id) or nil
                why[#why + 1] = "eigene Uhr: " .. (st == "running" and "läuft" or st == "expired" and "abgelaufen"
                    or "unbekannt (in dieser Sitzung nicht selbst gewirkt)")
            end
            local c = R.Applies(rule) and R.Check(rule) or nil
            why[#why + 1] = c and ("erinnert: " .. tostring(c.text)) or "erinnert nicht"
            out[#out + 1] = line .. " – " .. table.concat(why, " · ")
        end
    end
    return out
end

-- Was im Formular "Regel hinzufuegen" steht (nicht gespeichert).
local draft = { kind = "buff", spell = "", hand = "main", scope = "class", min = "", below = 3 }
R.draft = draft

-- Fuer wen: "alle Klassen", "nur Krieger" oder - alte Regel - offen.
function R.ScopeText(rule)
    if rule.class == R.ALL then return "alle Klassen" end
    if rule.class then
        local t = "nur " .. (WeintCodex.Names.ClassLabel(rule.class) or rule.class)
        -- 1.0.5.59: die Rolle sichtbar (Zorn der Gerechtigkeit nur als Tank).
        if rule.role == "TANK" then t = t .. " als Tank" end
        return t
    end
    return nil
end

function R.RuleText(rule)
    local text = R.BaseRuleText(rule)
    local scope = R.ScopeText(rule)
    if scope then text = text .. "  ·  " .. scope end
    if not R.Applies(rule) then
        local n = R.UnlockLevel(rule)
        text = text .. (n and ("  (aktiv ab Stufe " .. n .. ")") or "  (hier aus)")
    end
    return text
end

function R.BaseRuleText(rule)
    local kind = KIND_TEXT[rule.kind] or rule.kind
    if R.NeedsSpell(rule.kind) then
        local sp = R.Resolve(rule.spell)
        local name = rule.label or (sp and sp.name) or rule.spell or "?"
        local known = sp and sp.id and "" or "  (unbekannt)"
        return kind .. ": " .. tostring(name) .. known
    elseif rule.kind == "weapon" and rule.oil then
        return "Zauberöl auf der Waffe (wenn eins in der Tasche liegt)"
    elseif rule.kind == "weapon" and rule.stone then
        return "Feuer- oder Zauberstein auf der Waffe"
    elseif rule.kind == "weapon" then
        return kind .. " (" .. WeaponText(rule.hand) .. ")"
    elseif rule.kind == "happy" then
        return "Begleiter-Laune: erinnern, wenn " .. (Below(rule) == 2 and "unglücklich" or "nicht glücklich")
    elseif rule.kind == "ammo" then
        return string.format("Munition knapp: unter %d", tonumber(rule.min) or R.DEFAULT_MIN.ammo)
    elseif rule.kind == "item" then
        local it = R.ResolveItem(rule.item)
        local name = it and it.name or rule.item or "?"
        local known = it and it.id and "" or "  (unbekannt)"
        return string.format("Vorrat knapp: %s unter %d", tostring(name), tonumber(rule.min) or R.DEFAULT_MIN.item) .. known
    end
    return kind
end

function R.AddDraft()
    local rule = { kind = draft.kind }
    if R.NeedsSpell(draft.kind) then
        local text = (draft.spell or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if text == "" then return false, "Zauber fehlt" end
        rule.spell = text
    elseif draft.kind == "weapon" then
        rule.hand = draft.hand
    elseif draft.kind == "oil" then
        -- Eine Waffenregel, die nur meldet, wenn ein Oel in der Tasche liegt;
        -- welches, sucht sie selbst (R.OILS, staerkstes zuerst).
        rule.kind, rule.hand, rule.oil = "weapon", "main", true
    elseif draft.kind == "stone" then
        -- 1.1.10.0: Feuer- oder Zauberstein, getrennt vom Oel gemessen.
        rule.kind, rule.hand, rule.stone = "weapon", "main", true
    elseif draft.kind == "happy" then
        rule.below = Below(draft)
    elseif R.NeedsItem(draft.kind) then
        local text = (draft.spell or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if text == "" then return false, "Gegenstand fehlt" end
        rule.item = text
    end
    if R.NeedsAmount(draft.kind) then
        local m = (draft.min or ""):gsub("%s", "")
        if m ~= "" then
            local n = tonumber(m)
            if not n or n < 1 or n ~= math.floor(n) then return false, "Menge ist keine ganze Zahl" end
            rule.min = n
        else
            rule.min = R.DEFAULT_MIN[draft.kind]
        end
    end
    rule.class = draft.scope == "all" and R.ALL or PlayerClass()
    R.AddRule(rule)
    draft.spell, draft.min = "", ""
    return true
end

-- Die Liste der Regeln im Einstellungsfenster: bis zu acht Zeilen mit
-- Symbol, Beschreibung und einem Knopf zum Entfernen. Mehr passen nicht
-- auf die Seite - die neunte und alle weiteren wirken trotzdem und werden
-- als "... und N weitere" gezaehlt, statt still zu verschwinden.
--
-- NUR DIESER CHARAKTER (6.13.2.0, Beta-Test: "Ich sehe in den Erinnerungen
-- alle Erinnerungen von allen Charakteren ... das macht das alles sehr
-- unuebersichtlich"). Die Regeln sind accountweit gespeichert; die Liste
-- zeigt, was hier gilt (R.Applies), und zaehlt den Rest in einer Zeile.
-- "Alle zeigen" holt die anderen dazu (blass, "(hier aus)") - zum
-- Aufraeumen. Entfernen trifft immer die Regel der Zeile (`row.index`),
-- nicht die n-te gespeicherte.
local LIST_ROWS = 8
R.LIST_ROWS = LIST_ROWS
R.LIST_HEIGHT = LIST_ROWS * 26 + 28
R.listAll = false

-- Was die Liste zeigt: { { rule, index }, ... } und wie viele ausgeblendet sind.
function R.ListedRules()
    local out, hidden = {}, 0
    for i, rule in ipairs(R.Rules()) do
        -- 6.118.0.0: Regeln, die erst mit einer Stufe greifen, stehen
        -- ausgegraut dabei - der Spieler sieht, was kommt.
        if R.listAll or R.Applies(rule) or R.UnlockLevel(rule) then
            out[#out + 1] = { rule = rule, index = i }
        else
            hidden = hidden + 1
        end
    end
    return out, hidden
end

function R.BuildRuleList(parent, width)
    local w = CreateFrame("Frame", nil, parent)
    w.rows = {}
    for i = 1, LIST_ROWS do
        local row = CreateFrame("Frame", nil, w)
        row:SetSize(width, 24)
        row:SetPoint("TOPLEFT", w, "TOPLEFT", 0, -(i - 1) * 26)
        row.bg = row:CreateTexture(nil, "BACKGROUND")
        row.bg:SetAllPoints(row)
        local s = C.surface1
        row.bg:SetColorTexture(s[1], s[2], s[3], 0.6)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(18, 18)
        row.icon:SetPoint("LEFT", row, "LEFT", 4, 0)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        row.text = K.NewText(row, 12)
        row.text:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
        row.text:SetPoint("RIGHT", row, "RIGHT", -96, 0)
        row.text:SetJustifyH("LEFT")
        row.text:SetWordWrap(false)
        row.remove = WeintCodex.CreateButton(row, { text = "Entfernen", kind = "secondary", height = 20, size = 10,
            onClick = function() if row.index then R.RemoveRule(row.index) end end })
        row.remove:SetPoint("RIGHT", row, "RIGHT", -2, 0)
        w.rows[i] = row
    end
    w.more = K.NewText(w, 11)
    w.more:SetPoint("TOPLEFT", w, "TOPLEFT", 4, -LIST_ROWS * 26 - 4)
    w.toggle = WeintCodex.CreateButton(w, { text = "Alle zeigen", kind = "secondary", height = 20, size = 10,
        onClick = function()
            R.listAll = not R.listAll
            w.Sync()
        end })
    w.toggle:SetPoint("TOPRIGHT", w, "TOPLEFT", width - 2, -LIST_ROWS * 26)
    w.empty = K.NewText(w, 12)
    w.empty:SetPoint("TOPLEFT", w, "TOPLEFT", 4, -6)
    w.empty:SetTextColor(unpack(C.textDim))
    w.Sync = function()
        local listed, hidden = R.ListedRules()
        for i, row in ipairs(w.rows) do
            local entry = listed[i]
            local rule = entry and entry.rule
            row.index = entry and entry.index or nil
            if rule then
                row.text:SetText(R.RuleText(rule))
                row.text:SetTextColor(unpack(R.Applies(rule) and C.textNormal or C.textDim))
                local sp = (R.NeedsSpell(rule.kind) and R.Resolve(rule.spell))
                    or (R.NeedsItem(rule.kind) and R.ResolveItem(rule.item))
                if sp and sp.icon then row.icon:SetTexture(sp.icon) row.icon:Show() else row.icon:Hide() end
                row:Show()
            else
                row:Hide()
            end
        end
        local extra = #listed - LIST_ROWS
        local parts = {}
        if extra > 0 then parts[#parts + 1] = "… und " .. extra .. " weitere" end
        if hidden > 0 then
            parts[#parts + 1] = hidden == 1 and "1 Regel anderer Klassen ausgeblendet"
                or (hidden .. " Regeln anderer Klassen ausgeblendet")
        end
        w.more:SetText(table.concat(parts, "  ·  "))
        -- Der Knopf nur, wenn es etwas umzuschalten gibt.
        local others = hidden > 0 or R.listAll
        if R.listAll then
            local n = 0
            for _, e in ipairs(listed) do if not R.Applies(e.rule) and not R.UnlockLevel(e.rule) then n = n + 1 end end
            others = n > 0
        end
        w.toggle:SetShown(others)
        if w.toggle.SetText then w.toggle:SetText(R.listAll and "Nur diese Klasse" or "Alle zeigen") end
        w.empty:SetText(hidden > 0 and "Für diese Klasse noch keine Regel. Unten eine anlegen – oder „Für meine Klasse“."
            or "Noch keine Regel. Unten eine anlegen – oder „Für meine Klasse“.")
        w.empty:SetShown(#listed == 0)
    end
    return w
end

-- Aenderungen am Formular (nicht gespeichert) sollen gesperrte Felder
-- nachziehen: dasselbe Signal wie eine Einstellung.
local function DraftChanged() K.Fire("setting", KEY, "draft") end

local function px(v) return string.format("%d px", v) end

-- Komfort, nicht Oberflaeche (6.9.0.0): ein eigenes Fenster, das dem
-- Spiel fehlt - es geht auch ohne die WeintCodex-Oberflaeche. Von Haus aus
-- an, wenn die Oberflaeche an ist; sonst erst, wenn du es einschaltest.
-- Schalten wirkt nach dem Neuladen (eigene Fenster und Ereignisse, die
-- sich im laufenden Spiel nicht sauber abbauen).
K.Register({
    key = KEY, group = "qol", order = 58, defaultEnabled = "ui", reload = true,
    title = "Erinnerungen",
    description = "Fehlende Buffs, Waffenverzauberung, Begleiter und seine Laune vor dem Kampf; eigene Buffs, Procs und Abklingzeiten als Symbole – so weit der Client sie herausgibt.",
    defaults = defaults,
    Enable = Enable,
    OnSetting = function() R.ClearCache() R.UpdateAll() end,
    pages = {
        { key = "regeln", label = "Regeln", build = function(B)
            B:Section("Deine Regeln", "Jede Regel ist eine Erinnerung oder ein Symbol. Zauber nennst du mit Namen oder ID – eine eingebaute Liste gibt es nicht. Eine Regel gilt für die Klasse, auf der du sie anlegst, oder für alle. Hier stehen die Regeln dieser Klasse; die der anderen holt „Alle zeigen“ dazu.")
            B:Row({ type = "custom", height = R.LIST_HEIGHT, create = function(parent, width)
                        return R.BuildRuleList(parent, width)
                    end }, nil)
            B:Section("Neue Regel")
            B:Row({ type = "dropdown", label = "Art", items = R.KINDS,
                    get = function() return draft.kind end, set = function(v) draft.kind = v DraftChanged() end },
                  { type = "input", label = "Zauber oder Gegenstand (Name oder ID)",
                    get = function() return draft.spell end, set = function(v) draft.spell = v end,
                    disabled = function() return not (R.NeedsSpell(draft.kind) or R.NeedsItem(draft.kind)) end })
            B:Row({ type = "dropdown", label = "Hand (bei Waffe)", items = {
                        { value = "main", text = "Haupthand" }, { value = "off", text = "Nebenhand" } },
                    get = function() return draft.hand end, set = function(v) draft.hand = v DraftChanged() end,
                    disabled = function() return draft.kind ~= "weapon" end },
                  { type = "dropdown", label = "Gilt für", items = {
                        { value = "class", text = "Nur diese Klasse" }, { value = "all", text = "Alle Klassen" } },
                    get = function() return draft.scope end, set = function(v) draft.scope = v DraftChanged() end })
            B:Row({ type = "input", label = "Mindestmenge (Munition: 200, Vorrat: 1)",
                    get = function() return draft.min end, set = function(v) draft.min = v end,
                    disabled = function() return not R.NeedsAmount(draft.kind) end },
                  { type = "button", label = "Hinzufügen", text = "Regel hinzufügen",
                    onClick = function()
                        local ok, why = R.AddDraft()
                        if not ok and why then
                            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Regel nicht angelegt: " .. why .. ".")
                        end
                    end })
            B:Row({ type = "button", label = "Vorschläge", text = "Für meine Klasse",
                    tooltip = "Ergänzt die Vorschläge für deine Klasse (Waffe, Begleiter und seine Laune, Munition). Eigene Regeln bleiben.",
                    onClick = function()
                        local added, total = R.AddSuggestions()
                        local line
                        if total == 0 then
                            line = "Für deine Klasse gibt es keine Vorschläge ohne Zauber – lege Buffs selbst an (Name oder ID)."
                        elseif added == 0 then
                            line = "Die Vorschläge für deine Klasse stehen schon in der Liste."
                        else
                            line = added == 1 and "Ein Vorschlag ergänzt." or string.format("%d Vorschläge ergänzt.", added)
                        end
                        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
                    end },
                  { type = "dropdown", label = "Laune (bei Begleiter): erinnern, wenn", items = R.HAPPY_BELOW,
                    get = function() return draft.below end, set = function(v) draft.below = v DraftChanged() end,
                    disabled = function() return draft.kind ~= "happy" end })
            -- 1.0.8.18 (Wunsch: "individuell einstellbar, bis 1 min vor
            -- Ablauf"): stand unter "Anzeige" und wurde dort nicht gefunden.
            B:Section("Waffe", "Gift, Öl, Wetzstein und Waffenbuffs des Schamanen: wann die Erinnerung vor dem Ablauf kommt.")
            B:Row({ type = "slider", label = "Erinnern ab", key = "weaponMinutes", min = 1, max = 30, step = 1,
                    format = function(v) return string.format("%d min vor Ablauf", v) end },
                  { type = "empty" })
        end },
        { key = "buffzeiten", label = "Buffzeiten", build = function(B)
            WeintCodex.UIBuffTimes.BuildPage(B)
        end },
        { key = "essen", label = "Essen", build = function(B)
            local off = function() return not K.Get(KEY, "bagFood") end
            B:Section("Essen mit Buff", "Liegt Essen in der Tasche, das „Wohlgenährt“ oder Erfahrung gibt, und der Buff fehlt: eine Erinnerung – anklicken isst. Diese Seite gilt nur fürs Essen; die allgemeinen Schalter unter „Anzeige“ wirken hier nicht.")
            B:Row({ type = "toggle", label = "Ans Essen erinnern", key = "bagFood" },
                  { type = "dropdown", label = "Wo", key = "foodWhere", disabled = off, items = {
                        { value = "all",      text = "Überall" },
                        { value = "group",    text = "Nur in einer Gruppe" },
                        { value = "instance", text = "Nur in Dungeons und Schlachtzügen" } } })
            B:Row({ type = "toggle", label = "Auch in Stadt und Gasthaus", key = "foodResting", disabled = off,
                    description = "Wo das Spiel „ruhend“ sagt – dort isst man meist vor dem Losziehen." },
                  { type = "toggle", label = "Erst mit Gegner im Ziel", key = "foodOnTarget", disabled = off })
            B:Row({ type = "toggle", label = "Beim Leveln Erfahrungsessen nennen", key = "foodPreferXp", disabled = off,
                    description = "Hast du Essen mit Erfahrungsbuff, nennt die Erinnerung beim Leveln dieses." },
                  { type = "empty" })
            B:Note("Nie im Kampf, beim Reiten, Fliegen, Angeln und solange du isst. Wer satt ist, sagt /wcui essen.")
        end },
        { key = "anzeige", label = "Anzeige", build = function(B)
            B:Section("Erinnerungen")
            B:Row({ type = "toggle", label = "Erinnerungen zeigen", key = "showReminders" },
                  { type = "dropdown", label = "Wo", key = "where", items = {
                        { value = "all",      text = "Überall" },
                        { value = "group",    text = "Nur in einer Gruppe" },
                        { value = "instance", text = "Nur in Dungeons und Schlachtzügen" } } })
            B:Row({ type = "toggle", label = "Auch im Kampf", key = "remindInCombat",
                    description = "Im Kampf nennt der Client Buffs oft nur verschlüsselt – dann bleibt die Erinnerung aus, statt zu raten." },
                  { type = "toggle", label = "Anklicken zum Benutzen", key = "clickPick",
                    description = "Gift, Öl, Wetzstein oder Essen aus der Tasche: eine Sorte benutzt der Klick gleich, mehrere zeigt ein Ring. Bei Waffen links Haupthand, rechts Nebenhand. Nicht im Kampf." })
            B:Section("Aussehen")
            B:Row({ type = "slider", label = "Größe der Erinnerungen", key = "bannerScale", min = 50, max = 250, step = 5,
                    format = function(v) return string.format("%d %%", v) end },
                  { type = "slider", label = "Deckkraft", key = "alpha", min = 10, max = 100, step = 5,
                    format = function(v) return string.format("%d %%", v) end,
                    description = "Für Erinnerungen, Buffs/Procs und Abklingzeiten." })
            B:Row({ type = "toggle", label = "An ruhigen Orten ausblenden", key = "hideResting",
                    description = "In Städten und Gasthäusern (wo das Spiel „ruhend“ sagt) keine Erinnerung und kein Symbol." },
                  { type = "toggle", label = "Kräuter- oder Mineraliensuche aus", key = "trackRemind",
                    description = "Erinnert, wenn du Kräuter- oder Mineraliensuche kannst und keine läuft – etwa nach dem Tod. Nicht in Instanzen und nicht, solange eine andere Suche läuft, etwa Wildtiere aufspüren." })
            B:Row({ type = "toggle", label = "Dein Gruppenbuff fehlt jemandem", key = "groupBuffs",
                    description = "Nennt, wem in der Gruppe dein Buff fehlt – Mal der Wildnis, Arkane Intelligenz, Seelenstärke. Gelesen außerhalb des Kampfes; wer tot, offline oder außer Sicht ist, zählt nicht." },
                  { type = "toggle", label = "Seelenstein nicht vergeben", key = "soulstone",
                    description = "Als Hexenmeister in einer Gruppe mit Heiler: Liegt ein Seelenstein in der Tasche, ist er bereit und trägt ihn niemand, kommt eine Erinnerung. Heiler ist, wer die Rolle aus der Gruppensuche hat oder den Heilerbaum geskillt hat. Anklicken benutzt ihn auf dein Ziel." })
            B:Row({ type = "toggle", label = "Talentpunkte zu vergeben", key = "talentPoints",
                    description = "Nach dem Stufenaufstieg, sobald du aus dem Kampf bist – überall, auch wenn die übrigen Erinnerungen aus sind. Klick blendet sie aus." },
                  { type = "toggle", label = "Buffs erst mit Gegner im Ziel", key = "buffsOnTarget",
                    description = "Fehlende Buffs erst, wenn du einen Gegner anvisierst. Essen stellst du auf seiner eigenen Seite ein. Waffe, Begleiter und Munition wie immer. Beim Angeln schweigen die Erinnerungen ohnehin." })
            -- Jaeger brauchen keinen Stein, dafuer die passende Faehrte.
            local TF = WeintCodex.UITrackFit
            B:Row(TF and TF.IsHunter()
                and { type = "toggle", label = "Passende Fährte zum Gegner", key = "trackFit",
                    description = "Mit dem Talent Verbessertes Fährtenlesen: Passt deine Fährte in Dungeon oder Schlachtzug nicht zum Gegner im Ziel, nennt die Erinnerung die richtige, auch im Kampf. Nennt das Spiel die Art des Gegners nur verschlüsselt, zeigt es die Zeile selbst – anklicken geht dann nicht." }
                or { type = "toggle", label = "Kein Gesundheits- oder Manastein", key = "remindStones",
                    description = "Für Hexenmeister und Magier, die ihn herstellen können. Nicht im Kampf." },
                  { type = "toggle", label = "Falsche Waffe in der Hand", key = "remindGear",
                    description = "Angel oder leere Hand im Kampf und in Instanzen. In Stratholme und Scholomance auch, wenn das Schmuckstück der Argentumdämmerung nur in der Tasche liegt." })
            B:Section("Aus der Tasche")
            B:Row({ type = "toggle", label = "Elixiere, Fläschchen, Rollen", key = "bagElixir",
                    description = "Liegt eins in der Tasche und keiner seiner Buffs ist auf dir: Erinnerung. Rollen nur, wenn ihr Wert deiner Klasse nützt und – falls sie auf eine Waffe gehören – diese Waffe getragen wird." },
                  { type = "empty" })
            B:Note("Essen mit Buff hat eine eigene Seite: Erinnerungen → Essen.")
            B:Advanced()
            B:Section("Symbole")
            B:Row({ type = "toggle", label = "Buffs und Procs", key = "showProcs" },
                  { type = "slider", label = "Größe", key = "iconSize", min = 20, max = 64, step = 2, format = px })
            B:Row({ type = "toggle", label = "Abklingzeiten", key = "showCooldowns" },
                  { type = "slider", label = "Größe", key = "cdSize", min = 20, max = 56, step = 2, format = px })
            B:EndAdvanced()
            B:Note("Verschieben im Gestaltungsmodus. Im Kampf zeigen Symbole und Uhren, was der Client herausgibt; nennt er eine Aura nur verschlüsselt, bleibt ihr Symbol aus.")
        end },
    },
})


--------------------------------------------------
-- Talentpunkte: immer, auch ohne Erinnerungen (1.0.5.39)
--------------------------------------------------
-- Spieler: „Die Talentpunkt-Erinnerung soll immer außerhalb des Kampfes
-- kommen … sobald ein Level up da ist und man aus dem Kampf ist.“ Läuft das
-- Modul Erinnerungen, zeigt sein Banner die Zeile (R.Active). Läuft es
-- nicht (ab Werk nur mit der Oberfläche an), zeigt eine eigene kleine
-- Kachel oben in der Mitte dieselbe Zeile - nur ihr Schalter
-- („Talentpunkte zu vergeben“) und der Kampf halten sie auf.

R.levelHint = nil
local note

local function Note()
    if note then return note end
    note = CreateFrame("Button", "WeintCodexTalentNote", UIParent)
    note:SetSize(240, 30)
    note:SetPoint("TOP", UIParent, "TOP", 0, -140)
    note:SetFrameStrata("MEDIUM")
    K.Kachel(note, { shadow = 6 })
    note.text = K.NewText(note, 13)
    note.text:SetPoint("CENTER", note, "CENTER", 0, 0)
    local g = C.gold or C.textBright
    note.text:SetTextColor(g[1], g[2], g[3])
    -- Klick blendet aus, bis sich die Zahl wieder ändert.
    note:SetScript("OnClick", function(self) R.noteDismissed = self.count self:Hide() end)
    note:Hide()
    return note
end

function R.UpdateTalentNote()
    if K.IsActive(KEY) then
        if note then note:Hide() end
        if R.UpdateBanner then R.UpdateBanner() end
        return
    end
    local t = not R.Fighting() and R.TalentHit()
    local n = t and R.UnspentTalents()
    if not t or R.noteDismissed == n then
        if note then note:Hide() end
        if not t then R.noteDismissed = nil end
        return
    end
    local f = Note()
    f.count = n
    f.text:SetText(t.text)
    local w = K.Plain(f.text:GetStringWidth())
    f:SetWidth(math.max(200, (type(w) == "number" and w or 180) + 40))
    f:Show()
end

local talentEv = CreateFrame("Frame")
R.talentEvents = talentEv
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED",
                     "CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE", "SPELLS_CHANGED" }) do
    pcall(talentEv.RegisterEvent, talentEv, e)
end
talentEv:SetScript("OnEvent", WeintCodex.Measured("Erinnerungen", function(_, event, arg1)
    if event == "PLAYER_LEVEL_UP" then
        local lvl = K.Plain(arg1)
        if type(lvl) == "number" then R.levelHint = lvl end
    elseif event == "PLAYER_REGEN_DISABLED" then
        R.SetFighting(true)
    elseif event == "PLAYER_REGEN_ENABLED" then
        R.SetFighting(false)
    end
    pcall(R.UpdateTalentNote)
    -- Der Client reicht Stufe und Punkte manchmal erst kurz danach nach.
    if (event == "PLAYER_LEVEL_UP" or event == "PLAYER_REGEN_ENABLED") and _G.C_Timer and _G.C_Timer.After then
        _G.C_Timer.After(1, function() pcall(R.UpdateTalentNote) end)
        _G.C_Timer.After(3, function() pcall(R.UpdateTalentNote) end)
    end
end))

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/reminders.lua", function() return { KIND_TEXT = KIND_TEXT, resolved = resolved, weaponItemCache = weaponItemCache, bagCache = bagCache, bagNoAt = bagNoAt, auraTips = auraTips, draft = draft } end)
