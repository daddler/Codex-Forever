--------------------------------------------------
-- WeintCodex :: Charakternamen
--------------------------------------------------
-- Ein Charaktername erreicht das Addon aus drei Richtungen, und jede
-- schreibt ihn anders:
--
--   * der Client selbst  -> UnitName("player"), IMMER ohne Realm
--   * WarcraftLogs (ueber Bot und Companion) -> nackt bei eigenem
--     Realm, "Name-Realm" bei realmfremden Spielern
--   * die Companion-Auswahl -> die Schreibweise des Berichts
--
-- Bis 1.3.2.3 wurde roh mit == verglichen. Das ging genau so lange
-- gut, wie alle drei zufaellig gleich schrieben - und schlug sonst
-- lautlos fehl: der Filter "Nur ich" fand nichts und zeigte
-- stattdessen den ganzen Raid, die Academy hielt einen fremden
-- Charakter fuer den eigenen. Diese Datei ist die eine Stelle, an
-- der diese Frage beantwortet wird.
--
-- Drei Entscheidungen stehen hier, die keine Geschmacksfragen sind:
--
-- 1. Der Realm wird von Leerzeichen befreit. GetRealmName() liefert
--    "Die Aldor", WarcraftLogs schreibt "DieAldor". Dieselbe
--    Bereinigung macht modules/companion.lua beim Melden der Twinks
--    schon lange.
--
-- 2. Verglichen wird ohne Gross-/Kleinschreibung ueber strlower
--    (WoWs locale-bewusste Fassung, Rueckfall auf string.lower).
--    Umlaute normalisiert Lua 5.1 nicht - dafuer sorgt die Companion,
--    indem sie den gemeldeten Namen unveraendert durchreicht.
--
-- 3. EIN FEHLENDER REALM IST EIN PLATZHALTER, KEIN WIDERSPRUCH.
--    Equal("Aldrin", "Aldrin-Everlook") ist wahr. Anders ginge es
--    nicht: der Client kennt nur den nackten Namen, WarcraftLogs
--    qualifiziert nur realmfremde Zeilen. Der Preis ist, dass zwei
--    gleichnamige Spieler von verschiedenen Realms in einem Raid
--    zusammenfallen - selten, waehrend die strenge Variante den
--    Normalfall bricht.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.Names = {}

local lower = strlower or string.lower

-- "Name-Realm" -> "Name", "Realm". Ohne Bindestrich bleibt der Realm
-- leer. Getrennt wird am ERSTEN Bindestrich: Realmnamen duerfen
-- welche enthalten ("Kirin-Tor"), Charakternamen nicht.
function WeintCodex.Names.Split(value)

    if type(value) ~= "string" or value == "" then
        return "", ""
    end

    local base, realm = value:match("^([^%-]+)%-(.+)$")

    if not base then
        return (value:gsub("%s+$", "")), ""
    end

    return base, (realm:gsub("%s+", ""))

end

-- Vergleichsform der Basis (ohne Realm, klein). Nur fuer Vergleiche
-- und Tabellenschluessel gedacht - angezeigt wird nie diese Fassung,
-- sondern immer die Schreibweise der jeweiligen Quelle.
function WeintCodex.Names.Normalize(value)

    local base = WeintCodex.Names.Split(value)

    return lower(base)

end

-- Sind das derselbe Charakter? Siehe Regel 3 oben: der Realm zaehlt
-- nur mit, wenn ihn BEIDE Seiten mitbringen.
function WeintCodex.Names.Equal(a, b)

    local baseA, realmA = WeintCodex.Names.Split(a)
    local baseB, realmB = WeintCodex.Names.Split(b)

    if baseA == "" or baseB == "" then
        return false
    end

    if lower(baseA) ~= lower(baseB) then
        return false
    end

    if realmA ~= "" and realmB ~= "" then
        return lower(realmA) == lower(realmB)
    end

    return true

end

--------------------------------------------------
-- Der Realm (1.0.8.3)
--------------------------------------------------
-- Bericht nach dem Patch des Forever-Clients (Build 71037): GetRealmName()
-- liefert nichts mehr. Ohne Realm bildete WeintCodex keinen Schluessel fuer
-- den Charakter - die Oberflaeche blieb aus, Bestand, Preise und Berufe
-- fanden ihre Eintraege nicht. Hier ist die EINE Stelle, die den Realm
-- nennt:
--   1. was der Client sagt (GetRealmName, GetNormalizedRealmName) - und
--      dann gemerkt (SavedData.lastRealm, je Name);
--   2. sonst der zuletzt gemerkte Realm dieses Charakters;
--   3. sonst der EINE Realm, unter dem dieser Name schon gespeichert ist
--      (Oberflaeche, Bestand). Mehrere: nicht raten - nil.
-- UnitFullName nennt auf Forever als zweiten Wert den Nachnamen
-- ("Shooty", "Peng") - nie als Realm nehmen.

-- 1.0.8.14 (Bericht: Gold doppelt seit dem Client-Update, eine Zeile
-- "Shooty-" ohne sichtbaren Realm): ein Realm nur aus Leerraum oder
-- unsichtbaren Zeichen (geschuetztes Leerzeichen, Breite null) ist keiner.
function WeintCodex.Names.Blank(v)
    if type(v) ~= "string" then return true end
    v = v:gsub("\194\160", ""):gsub("\226\128[\128-\143]", ""):gsub("\239\187\191", ""):gsub("%s+", "")
    return v == ""
end
-- Realm zum Vergleichen (Gross/Klein, Leerraum, Bindestrich, Apostroph,
-- unsichtbare Zeichen egal). Seit 1.0.8.16 hier, damit Bestand und Berufe
-- dieselbe Regel nutzen; die Companion rechnet gleich (`realm_key`).
function WeintCodex.Names.RealmKey(r)
    if type(r) ~= "string" then return "" end
    r = r:gsub("\194\160", ""):gsub("\226\128[\128-\143]", ""):gsub("\239\187\191", "")
    -- erst den typografischen Apostroph (drei Bytes), dann Einzelzeichen:
    -- Mehrbyte-Zeichen in einer Klasse [...] wuerden Bytes anderer Buchstaben treffen.
    return (r:gsub("\226\128\153", ""):lower():gsub("[%s%-']", ""))
end
local function Open(v)
    local f = _G.issecretvalue
    if f and f(v) then return nil end
    if type(v) ~= "string" or WeintCodex.Names.Blank(v) then return nil end
    return v
end

local function ClientRealm()
    local fn = _G.GetRealmName
    if type(fn) == "function" then
        local ok, v = pcall(fn)
        v = ok and Open(v) or nil
        if v then return v end
    end
    return nil
end

local function PlayerNames()
    local out = {}
    local function add(v) v = Open(v) if v then out[#out + 1] = v end end
    if type(_G.UnitName) == "function" then local ok, v = pcall(_G.UnitName, "player") if ok then add(v) end end
    if type(_G.GetUnitName) == "function" then local ok, v = pcall(_G.GetUnitName, "player", false) if ok then add(v) end end
    return out
end

-- Realms, unter denen ein Name gespeichert ist (Schluessel "Name-Realm" der
-- Oberflaeche, Bestand). Liste ohne Doppelte.
function WeintCodex.Names.StoredRealms(names)
    local sd = WeintCodex.SavedData
    local found, list = {}, {}
    local function add(r) if r and r ~= "" and not found[r] then found[r] = true list[#list + 1] = r end end
    if type(sd) ~= "table" then return list end
    -- names = nil: alle Charaktere des Kontos (1.1.0.1).
    local want
    if names then
        want = {}
        for _, n in ipairs(names) do want[n] = true end
    else
        want = setmetatable({}, { __index = function() return true end })
    end
    local ui = sd.ui
    for _, t in ipairs({ type(ui) == "table" and ui.chars or nil, type(ui) == "table" and ui.profileOf or nil }) do
        for key in pairs(t or {}) do
            if type(key) == "string" then
                local n, r = key:match("^(.-)%-([^%-]+)$")
                if n and want[n] then add(r) end
            end
        end
    end
    local inv = sd.inventory
    for _, c in pairs(type(inv) == "table" and inv.chars or {}) do
        if type(c) == "table" and want[c.name] then add(c.realm) end
    end
    return list
end

-- Wird sehr oft gefragt (jeder Schluessel je Charakter): ohne neue Tabelle,
-- solange der Client antwortet; der Rueckfall wird einmal gerechnet.
local savedRealm, fallback = nil, nil
function WeintCodex.Names.Realm()
    local r = ClientRealm()
    local sd = WeintCodex.SavedData
    if r then
        if r ~= savedRealm and type(sd) == "table" then
            local names = PlayerNames()
            if names[1] then
                sd.lastRealm = type(sd.lastRealm) == "table" and sd.lastRealm or {}
                sd.lastRealm[names[1]] = r
                savedRealm = r
            end
        end
        return r
    end
    if fallback ~= nil then return fallback or nil end
    local names = PlayerNames()
    if not names[1] then return nil end   -- Name noch nicht da: spaeter noch einmal
    if type(sd) == "table" and type(sd.lastRealm) == "table" then
        for _, n in ipairs(names) do
            if type(sd.lastRealm[n]) == "string" then fallback = sd.lastRealm[n] return fallback end
        end
    end
    local list = WeintCodex.Names.StoredRealms(names)
    fallback = (#list == 1) and list[1] or false
    -- 4. (1.1.0.1, Bericht: neuer Charakter "Sam", Client nennt keinen Realm,
    --    Abklingzeitmanager ohne Speicher) Ein neuer Name hat nichts
    --    gemerkt. Spielt das ganze Konto auf genau EINEM Realm, ist es
    --    dieser - und wird gemerkt. Mehrere Realms: weiter nicht raten.
    if not fallback and #list == 0 then
        local all = WeintCodex.Names.StoredRealms(nil)
        if #all == 1 then
            fallback = all[1]
            sd.lastRealm = type(sd.lastRealm) == "table" and sd.lastRealm or {}
            sd.lastRealm[names[1]] = fallback
        end
    end
    return fallback or nil
end

-- 1.1.26.0: Steht fest, dass sich der Realm nicht bestimmen laesst? Der
-- Client nennt keinen, und der Rueckfall hat schon gesucht (Name und
-- SavedData waren da) und nichts Eindeutiges gefunden - zwei Realms auf dem
-- Konto. Nicht "noch nicht da": dann ist es nil, nicht false.
function WeintCodex.Names.RealmUnknown()
    if ClientRealm() then return false end
    if fallback == nil then WeintCodex.Names.Realm() end
    return fallback == false
end

-- Fuer Pruefungen und nach einer Anmeldung: neu bestimmen.
function WeintCodex.Names.ForgetRealm() savedRealm, fallback = nil, nil end

-- Wie GetNormalizedRealmName: ohne Leerzeichen und Bindestriche.
function WeintCodex.Names.RealmNormalized()
    local fn = _G.GetNormalizedRealmName
    if type(fn) == "function" then
        local ok, v = pcall(fn)
        v = ok and Open(v) or nil
        if v then return v end
    end
    local r = WeintCodex.Names.Realm()
    return r and (r:gsub("[%s%-]", "")) or nil
end

-- Kurz: WeintCodex.RealmName() / RealmNameNormalized()
WeintCodex.RealmName = function() return WeintCodex.Names.Realm() end
WeintCodex.RealmNameNormalized = function() return WeintCodex.Names.RealmNormalized() end

-- Der eingeloggte Charakter: Basis, Realm, "Name-Realm".
function WeintCodex.Names.Me()

    local base  = UnitName("player") or ""
    local realm = (WeintCodex.RealmName() or ""):gsub("%s+", "")

    if base == "" then
        return "", realm, ""
    end

    if realm == "" then
        return base, "", base
    end

    return base, realm, base .. "-" .. realm

end

-- Den passenden Eintrag einer Liste finden und IN DEREN Schreibweise
-- zurueckgeben. Wer einen Namen weiterreicht, soll die Schreibweise
-- der Quelle behalten, nicht die des Suchbegriffs - sonst findet die
-- naechste Suche in derselben Quelle nichts mehr.
function WeintCodex.Names.Match(candidate, list)

    if type(list) ~= "table" then return nil end

    for _, entry in ipairs(list) do
        if WeintCodex.Names.Equal(entry, candidate) then
            return entry
        end
    end

    return nil

end

--------------------------------------------------
-- Klassennamen
--------------------------------------------------
-- DER CLIENT WEISS, WIE DIE KLASSEN AUF DEUTSCH HEISSEN. Er führt sie
-- in LOCALIZED_CLASS_NAMES_MALE/FEMALE, und das ist die einzige
-- Quelle, die in jeder Sprachfassung stimmt. Eine eigene Tabelle
-- "WARRIOR = Krieger" daneben wäre eine zweite Wahrheit - und in der
-- französischen Fassung eine falsche.
--
-- Antwortet der Client nicht (kopfloser Prüflauf, fremdes Kürzel),
-- bleibt das Kürzel selbst stehen. "WARRIOR" ist hässlich, aber es
-- ist wahr; ein geratener deutscher Name wäre es nicht.

function WeintCodex.Names.ClassLabel(classFile)

    if type(classFile) ~= "string" or classFile == "" then return nil end

    local male = _G.LOCALIZED_CLASS_NAMES_MALE
    if type(male) == "table" and type(male[classFile]) == "string" then
        return male[classFile]
    end

    local female = _G.LOCALIZED_CLASS_NAMES_FEMALE
    if type(female) == "table" and type(female[classFile]) == "string" then
        return female[classFile]
    end

    return classFile

end
