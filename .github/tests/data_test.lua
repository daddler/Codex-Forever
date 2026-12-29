--------------------------------------------------
-- Die Datentabellen und die Fassungsangaben.
--
--   lua5.1 .github/tests/data_test.lua .
--
-- Zwei Sorten Pruefung stehen hier nebeneinander, und sie haben
-- denselben Grund: beide finden Fehler, die NICHTS ausloesen.
--
--   1. DIE FASSUNG STEHT AN DREI STELLEN. Laufen sie auseinander,
--      laedt das Addon einwandfrei - aber WeintCompanion vergleicht
--      danach zwei verschiedene Zahlen und meldet nach jeder
--      Aktualisierung erneut dasselbe Update. Dieselbe Pruefung
--      macht .github/scripts/release_notes.py fuer die CI; hier steht
--      sie, damit sie schon vor dem Tag laeuft.
--
--   2. DIE LEEREN TABELLEN MUESSEN LEER BLEIBEN DUERFEN. Ein Test,
--      der ueber eine leere Liste laeuft, wird gruen, weil nichts
--      passiert - lautlos und wertlos. Geprueft wird deshalb der
--      MECHANISMUS: dass "unbekannt" nirgends als Null herauskommt.
--      Diese Pruefungen bleiben gueltig, egal was spaeter in den
--      Tabellen steht.
--------------------------------------------------

local ROOT = ... or "."

package.path = ROOT .. "/.github/tests/?.lua;" .. package.path

local stub = require("wow_stub")
stub.Install()
stub.LoadToc(ROOT)

--------------------------------------------------

local failures = 0

local function Check(condition, message)
    if condition then
        print("  ok    " .. message)
    else
        failures = failures + 1
        print("  FEHL  " .. message)
    end
end

local function Section(title)
    print("")
    print("== " .. title)
end

local function ReadFile(relative)
    local file = io.open(ROOT .. "/" .. relative, "r")
    if not file then return nil end
    local body = file:read("*a")
    file:close()
    return body
end

--------------------------------------------------
-- 1. Die Fassung an drei Stellen
--------------------------------------------------

Section("Die Fassung steht ueberall gleich")

local toc = ReadFile("WeintCodex.toc")
local tocVersion = toc and toc:match("##%s*Version:%s*([%d%.]+)")

Check(tocVersion ~= nil, "WeintCodex.toc nennt eine Fassung")
Check(WeintCodex.Version == tocVersion,
    "core/main.lua (" .. tostring(WeintCodex.Version) .. ") == .toc ("
    .. tostring(tocVersion) .. ")")

local newest = WeintCodex_ChangelogData and WeintCodex_ChangelogData[1]
Check(newest ~= nil, "data/changelog.lua hat einen Eintrag")
Check(newest and newest.version == tocVersion,
    "data/changelog.lua (" .. tostring(newest and newest.version)
    .. ") == .toc (" .. tostring(tocVersion) .. ")")

-- Vier Stellen: sonst haette die Fassung 5.0.0 im Dateinamen des ZIPs
-- und 5.0.0.0 im Addon.
Check(tocVersion and tocVersion:match("^%d+%.%d+%.%d+%.%d+$") ~= nil,
    "Die Fassung hat vier Stellen")

--------------------------------------------------
-- 2. Die Schlachtzuege
--------------------------------------------------

Section("Schlachtzuege")

Check(type(WeintCodex_Raids) == "table", "data/raids.lua ist geladen")
Check(#WeintCodex_Raids > 0, "es sind Schlachtzuege eingetragen")

local ids = {}
for _, raid in ipairs(WeintCodex_Raids) do
    Check(type(raid.id) == "string" and raid.id ~= "",
        "Schlachtzug hat eine Kennung")
    Check(ids[raid.id] == nil, "Kennung " .. tostring(raid.id) .. " ist eindeutig")
    ids[raid.id] = true

    Check(type(raid.name) == "string" and raid.name ~= "",
        raid.id .. " hat einen Namen")
    Check(type(raid.size) == "number" and raid.size > 0,
        raid.id .. " hat eine Gruppengroesse")
    Check(type(raid.bosses) == "table",
        raid.id .. " hat eine Bossliste (leer ist erlaubt)")
end

-- DIE ENTSCHEIDENDE PRUEFUNG DIESES ABSCHNITTS. Solange keine
-- Bossliste gefuellt ist, MUSS KnownBossCount nil liefern und nicht 0 -
-- sonst stuende auf der Uebersicht eine gemessene Null ueber etwas,
-- das nie gemessen wurde. Sobald jemand den ersten Boss eintraegt,
-- kippt die Pruefung auf den anderen Zweig, ohne dass hier etwas zu
-- aendern waere. Genau das ist mit dem Beta-Client passiert.
local total = 0
for _, raid in ipairs(WeintCodex_Raids) do
    total = total + #raid.bosses
end

local counted = WeintCodex.RaidData.KnownBossCount()

if total == 0 then
    Check(counted == nil,
        "ohne Bosslisten liefert KnownBossCount nil, nicht 0")
else
    Check(counted == total,
        "mit Bosslisten liefert KnownBossCount die Summe (" .. total .. ")")
end

for _, raid in ipairs(WeintCodex_Raids) do
    Check(WeintCodex.RaidData.HasBosses(raid) == (#raid.bosses > 0),
        "HasBosses(" .. raid.id .. ") stimmt mit dem Bestand ueberein")
end

Check(WeintCodex.RaidData.Get("gibtesnicht") == nil,
    "eine unbekannte Kennung liefert nil")

--------------------------------------------------
-- 2a. KEINE BOSSLISTE OHNE HERKUNFT
--------------------------------------------------
-- DIE WICHTIGSTE NEUE PRUEFUNG DIESER FASSUNG. Die Bosslisten stammen
-- aus dem Beta-Client und sind von Blizzard nicht bestaetigt. Das
-- darf im Bestand stehen - aber nur, solange jede Liste sagt, woher
-- sie kommt. Eine Liste ohne `bossSource` waere wieder genau der
-- Zustand, den die leere Tabelle vermieden hat: etwas, das dasteht,
-- ohne dass jemand sagen koennte, worauf es sich stuetzt.

Section("Keine Bossliste ohne Herkunft")

for _, raid in ipairs(WeintCodex_Raids) do
    if #raid.bosses > 0 then
        local source = WeintCodex.RaidData.BossSource(raid)
        Check(type(source) == "table",
            raid.id .. ": die Bossliste nennt ihre Herkunft")
        Check(source and (source.kind == "beta" or source.kind == "release" or source.kind == "community"),
            raid.id .. ": die Herkunft ist beta, community oder release")
        Check(source and type(source.label) == "string" and source.label ~= "",
            raid.id .. ": die Herkunft hat einen Anzeigetext")

        -- Eine vorlaeufige Liste MUSS einen Hinweistext liefern, eine
        -- bestaetigte MUSS keinen liefern. Faellt der Hinweis weg,
        -- stuende die Liste da, als stuende sie fest.
        local label = WeintCodex.RaidData.BossSourceLabel(raid)
        if source and source.kind == "release" then
            Check(label == nil,
                raid.id .. ": eine bestaetigte Liste braucht keinen Zusatz")
            Check(WeintCodex.RaidData.BossesConfirmed(raid) == true,
                raid.id .. ": bestaetigt heisst bestaetigt")
        else
            Check(type(label) == "string" and label ~= "",
                raid.id .. ": eine vorlaeufige Liste wird als vorlaeufig ausgewiesen")
            Check(WeintCodex.RaidData.BossesConfirmed(raid) == false,
                raid.id .. ": im Zweifel NICHT bestaetigt")
        end

        -- Die Bosse selbst: Kennung, Name, Reihenfolge. Die
        -- Reihenfolge muss der Position entsprechen - laeuft sie
        -- auseinander, zeigt die Seite eine andere Pullreihenfolge
        -- an, als die Liste meint.
        local bossIds = {}
        local sawOptional = false
        for index, boss in ipairs(raid.bosses) do
            Check(type(boss.id) == "string" and boss.id ~= "",
                raid.id .. "/" .. index .. " hat eine Kennung")
            Check(bossIds[boss.id] == nil,
                raid.id .. ": Bosskennung " .. tostring(boss.id) .. " ist eindeutig")
            bossIds[boss.id] = true
            Check(type(boss.name) == "string" and boss.name ~= "",
                raid.id .. "/" .. index .. " hat einen Namen")
            -- 1.1.18.0: ein optionaler Boss traegt KEIN order (niemand
            -- nennt seinen Platz) und steht hinter allen Pflichtbossen,
            -- damit order == Position fuer die anderen weiter gilt.
            if boss.optional then
                Check(boss.optional == true and boss.order == nil,
                    raid.id .. "/" .. index .. ": optionaler Boss ohne order")
                sawOptional = true
            else
                Check(not sawOptional,
                    raid.id .. "/" .. index .. ": Pflichtboss steht vor den optionalen")
                Check(boss.order == index,
                    raid.id .. "/" .. index .. ": order stimmt mit der Position ueberein")
            end
        end
    else
        -- Eine leere Liste darf KEINE Herkunft tragen: sonst stuende
        -- eine Quelle da, die nichts geliefert hat.
        Check(WeintCodex.RaidData.BossSource(raid) == nil,
            raid.id .. ": ohne Bosse auch keine Herkunft")
    end
end

local bd = WeintCodex.RaidData.Get("barrow_deeps")
if bd then
    local main, opt = WeintCodex.RaidData.CountBosses(bd)
    Check(main == 8 and opt == 1 and WeintCodex.RaidData.CountText(bd) == "8 + 1 optional",
        "Barrow Deeps: 8 Pflichtbosse + Umbrinoth optional")
end

-- Der Gesamtzustand muss zum Bestand passen. Er steuert, was auf der
-- Uebersicht steht - "Bosslisten hinterlegt" ueber einem Bestand aus
-- dem Beta-Client waere zu viel versprochen.
local state = WeintCodex.RaidData.BossListState()
Check(state == "none" or state == "provisional" or state == "partial"
    or state == "confirmed", "BossListState liefert einen der vier Zustaende")

if total == 0 then
    Check(state == "none", "ohne Listen ist der Zustand none")
else
    Check(state ~= "none", "mit Listen ist der Zustand nicht none")
end

--------------------------------------------------
-- 2b. Die Dungeons
--------------------------------------------------
-- Namen, Gebiete und Stufenbereiche sind angekuendigt, die
-- Bosslisten nicht. Geprueft wird deshalb dasselbe wie bei den
-- Schlachtzuegen: dass "unbekannt" nicht als Null herauskommt.

Section("Dungeons")

Check(type(WeintCodex_Dungeons) == "table", "data/dungeons.lua ist geladen")
Check(#WeintCodex_Dungeons == 9, "neun Dungeons")

local dungeonIds = {}
for _, dungeon in ipairs(WeintCodex_Dungeons) do
    Check(type(dungeon.id) == "string" and dungeon.id ~= "",
        "Dungeon hat eine Kennung")
    Check(dungeonIds[dungeon.id] == nil,
        "Kennung " .. tostring(dungeon.id) .. " ist eindeutig")
    dungeonIds[dungeon.id] = true

    Check(type(dungeon.name) == "string" and dungeon.name ~= "",
        dungeon.id .. " hat einen Namen")
    Check(dungeon.size == 5, dungeon.id .. " ist eine Fuenfergruppe")
    Check(type(dungeon.bosses) == "table",
        dungeon.id .. " hat eine Bossliste (leer ist erlaubt)")

    -- Ein halber Stufenbereich ist kein Bereich.
    Check(type(dungeon.minLevel) == "number" and type(dungeon.maxLevel) == "number",
        dungeon.id .. " hat beide Stufen")
    Check(dungeon.minLevel <= dungeon.maxLevel,
        dungeon.id .. ": die untere Stufe liegt nicht ueber der oberen")

    -- Der englische Gebietsname ist Pflicht, der deutsche nicht:
    -- Riverglades ist neu und hat keinen.
    Check(type(dungeon.zone) == "string" and dungeon.zone ~= "",
        dungeon.id .. " nennt sein Gebiet")
    Check(dungeon.zoneDe == nil or type(dungeon.zoneDe) == "string",
        dungeon.id .. ": ein deutscher Gebietsname ist Text oder gar nicht da")
    Check(WeintCodex.DungeonData.ZoneLabel(dungeon) ~= nil,
        dungeon.id .. ": es gibt immer einen anzeigbaren Gebietsnamen")

    Check(WeintCodex.DungeonData.HasBosses(dungeon) == (#dungeon.bosses > 0),
        "HasBosses(" .. dungeon.id .. ") stimmt mit dem Bestand ueberein")
end

-- Dieselbe Regel wie bei den Schlachtzuegen, und sie gilt hier noch:
-- ohne eine einzige Bossliste liefert KnownBossCount nil, nicht 0.
local dungeonBosses = 0
for _, dungeon in ipairs(WeintCodex_Dungeons) do
    dungeonBosses = dungeonBosses + #dungeon.bosses
end

if dungeonBosses == 0 then
    Check(WeintCodex.DungeonData.KnownBossCount() == nil,
        "ohne Bosslisten liefert KnownBossCount nil, nicht 0")
else
    Check(WeintCodex.DungeonData.KnownBossCount() == dungeonBosses,
        "mit Bosslisten liefert KnownBossCount die Summe")
end

Check(WeintCodex.DungeonData.Get("gibtesnicht") == nil,
    "eine unbekannte Kennung liefert nil")

-- Ohne Stufe vom Client ist die Antwort nil und nicht false: "passt
-- nicht" waere eine Behauptung ueber eine Stufe, die niemand kennt.
Check(WeintCodex.DungeonData.FitsLevel(WeintCodex_Dungeons[1], nil) == nil,
    "ohne Stufe liefert FitsLevel nil, nicht false")
Check(WeintCodex.DungeonData.FitsLevel(WeintCodex_Dungeons[1], 0) == nil,
    "Stufe 0 ist keine Stufe")

--------------------------------------------------
-- 2c. KEINE BOSSLISTE OHNE HERKUNFT - AUCH BEI DEN DUNGEONS
--------------------------------------------------
-- Dieselbe Regel wie bei den Schlachtzuegen, aber mit einem
-- schaerferen Anlass: die Dungeonlisten stammen NICHT aus dem
-- Client, sondern aus Beta-Berichten. Niemand in diesem Projekt hat
-- den Forever-Client gelesen. Eine Liste, die das nicht sagt, ist
-- genau der Bestand, der fester aussieht, als er ist.

Section("Dungeons: keine Bossliste ohne Herkunft")

local function CheckBossList(dungeon, label)
    if #dungeon.bosses == 0 then
        -- Eine leere Liste darf KEINE Herkunft tragen: sonst stuende
        -- eine Quelle da, die nichts geliefert hat.
        Check(WeintCodex.DungeonData.BossSource(dungeon) == nil,
            label .. ": ohne Bosse auch keine Herkunft")
        return
    end

    local source = WeintCodex.DungeonData.BossSource(dungeon)
    Check(WeintCodex.Sources.IsValid(source),
        label .. ": die Bossliste nennt eine gueltige Herkunft")

    -- IM ZWEIFEL NICHT BESTAETIGT. Nur "release" gilt als
    -- bestaetigt; alles andere MUSS einen Hinweistext liefern.
    if source and source.kind == "release" then
        Check(WeintCodex.Sources.Label(source) == nil,
            label .. ": eine bestaetigte Liste braucht keinen Zusatz")
    else
        Check(type(WeintCodex.Sources.Label(source)) == "string",
            label .. ": eine unbestaetigte Liste wird als solche ausgewiesen")
        Check(type(WeintCodex.Sources.Why(source)) == "string",
            label .. ": und sagt auch, WARUM sie nicht feststeht")
        Check(WeintCodex.DungeonData.BossesConfirmed(dungeon) == false,
            label .. ": im Zweifel NICHT bestaetigt")
    end

    -- Vollstaendigkeit und Reihenfolge sind zwei verschiedene
    -- Aussagen, und beide muessen dastehen. Fehlt eine, liest die
    -- Seite sie als "nein" - und das waere geraten statt gesagt.
    Check(type(dungeon.bossesComplete) == "boolean",
        label .. ": sagt, ob die Liste vollstaendig ist")
    Check(type(dungeon.orderKnown) == "boolean",
        label .. ": sagt, ob die Reihenfolge bekannt ist")

    local bossIds = {}
    for index, boss in ipairs(dungeon.bosses) do
        Check(type(boss.id) == "string" and boss.id ~= "",
            label .. "/" .. index .. " hat eine Kennung")
        Check(bossIds[boss.id] == nil,
            label .. ": Bosskennung " .. tostring(boss.id) .. " ist eindeutig")
        bossIds[boss.id] = true
        Check(type(boss.name) == "string" and boss.name ~= "",
            label .. "/" .. index .. " hat einen Namen")
    end

    -- DIE PULLNUMMER IST DIE HEIKELSTE ANGABE DIESER TABELLE.
    -- Steht sie da, wo die Reihenfolge nicht bekannt ist, zeigt die
    -- Seite "3 von 7" ueber einer Liste, die niemand geordnet hat.
    if dungeon.orderKnown then
        local expected = 0
        for _, boss in ipairs(dungeon.bosses) do
            if boss.order ~= nil then
                expected = expected + 1
                Check(boss.order == expected,
                    label .. ": " .. boss.name .. " steht an Stelle " .. expected)
            end
        end
        Check(expected > 0,
            label .. ": eine bekannte Reihenfolge hat auch Nummern")
    else
        for _, boss in ipairs(dungeon.bosses) do
            Check(boss.order == nil,
                label .. ": " .. boss.name
                    .. " traegt keine Nummer, weil die Folge unbekannt ist")
        end
    end

    -- Mehr benannte Kaempfe als es gibt, waere ein Widerspruch in
    -- sich.
    local total = WeintCodex.DungeonData.BossCount(dungeon)
    if total then
        Check(total >= #dungeon.bosses,
            label .. ": die Gesamtzahl ist nicht kleiner als die benannten")
    end

    -- FLUEGEL DUERFEN KEINEN BOSS VERLIEREN. Die Listenspalte zeigt
    -- immer nur EINEN Fluegel; ein Boss ohne Fluegelangabe in einer
    -- Instanz, die Fluegel hat, waere in der Oberflaeche NIRGENDS zu
    -- sehen - lautlos, und genau deshalb steht die Pruefung hier.
    local wings = WeintCodex.DungeonData.Wings(dungeon)
    if wings then
        local covered = 0
        for _, wing in ipairs(wings) do
            local inWing = #WeintCodex.DungeonData.BossesInWing(dungeon, wing)
            Check(inWing > 0, label .. ": Fluegel " .. wing .. " ist nicht leer")
            covered = covered + inWing
        end
        Check(covered == #dungeon.bosses,
            label .. ": jeder Boss steckt in einem Fluegel ("
                .. covered .. " von " .. #dungeon.bosses .. ")")
    end
end

for _, dungeon in ipairs(WeintCodex_Dungeons) do
    CheckBossList(dungeon, dungeon.id)
end

-- Eine Anzahl ohne Namen ist eine Auskunft und muss eine Quelle
-- haben - sonst stuende eine Zahl da, die niemand genannt hat.
for _, dungeon in ipairs(WeintCodex_Dungeons) do
    if #dungeon.bosses == 0 and dungeon.bossCount then
        Check(WeintCodex.Sources.IsValid(dungeon.countSource),
            dungeon.id .. ": die gezaehlten Kaempfe nennen ihre Herkunft")
    end
    if dungeon.partial then
        Check(WeintCodex.Sources.IsValid(dungeon.partial.source),
            dungeon.id .. ": die Teilliste nennt ihre Herkunft")
        Check(dungeon.bossCount and #dungeon.partial.names < dungeon.bossCount,
            dungeon.id .. ": eine Teilliste ist kuerzer als das Ganze")
    end
end

--------------------------------------------------
-- 2d. Die klassischen Dungeons
--------------------------------------------------
-- Sie stehen im Bestand, weil Forever sie im Kern weiterfuehrt -
-- und sie tragen eine ANDERE Herkunft als alles andere hier: die
-- Angabe stimmt fuer Classic, und fuer Forever ist sie eine
-- begruendete Erwartung. Faellt diese Unterscheidung weg, steht ein
-- zwanzig Jahre alter Bossname da, als haette Blizzard ihn fuer
-- Forever bestaetigt.

Section("Klassische Dungeons")

Check(type(WeintCodex_ClassicDungeons) == "table",
    "data/dungeons_classic.lua ist geladen")
Check(#WeintCodex_ClassicDungeons == 20, "zwanzig klassische Dungeons")

-- DIE KENNUNGEN MUESSEN UEBER BEIDE TABELLEN EINDEUTIG SEIN.
-- DungeonData.Get() durchsucht erst Forever, dann Classic; eine
-- doppelte Kennung lieferte still den falschen Dungeon.
local allIds = {}
for _, dungeon in ipairs(WeintCodex_Dungeons) do allIds[dungeon.id] = "forever" end

for _, dungeon in ipairs(WeintCodex_ClassicDungeons) do
    Check(allIds[dungeon.id] == nil,
        "Kennung " .. tostring(dungeon.id) .. " kollidiert nicht mit Forever")
    allIds[dungeon.id] = "classic"

    Check(WeintCodex.DungeonData.IsLegacy(dungeon) == true,
        dungeon.id .. " ist als Classic-Bestand gekennzeichnet")
    Check(dungeon.bossSource and dungeon.bossSource.kind == "classic",
        dungeon.id .. ": die Herkunft ist classic")
    Check(WeintCodex.DungeonData.BossesConfirmed(dungeon) == false,
        dungeon.id .. ": Classic ist fuer Forever nicht bestaetigt")
    Check(dungeon.raresListed == false,
        dungeon.id .. ": sagt, dass seltene Spawns nicht vollstaendig sind")
    Check(type(dungeon.minLevel) == "number" and type(dungeon.maxLevel) == "number"
        and dungeon.minLevel <= dungeon.maxLevel,
        dungeon.id .. " hat einen brauchbaren Stufenbereich")
    Check(type(dungeon.size) == "number" and dungeon.size > 0,
        dungeon.id .. " hat eine Gruppengroesse")
    Check(WeintCodex.DungeonData.ZoneLabel(dungeon) ~= nil,
        dungeon.id .. ": es gibt immer einen anzeigbaren Gebietsnamen")

    CheckBossList(dungeon, dungeon.id)

    -- Get() muss ihn finden. Ohne das landet jeder Suchtreffer auf
    -- einen klassischen Dungeon ins Leere.
    Check(WeintCodex.DungeonData.Get(dungeon.id) == dungeon,
        dungeon.id .. ": Get findet ihn")
end

-- UBRS IST DER EINE DUNGEON, DER KEINE FUENFERGRUPPE IST. Er steht
-- hier als eigene Pruefung, damit niemand size == 5 als Invariante
-- in die Oberflaeche schreibt.
local ubrs = WeintCodex.DungeonData.Get("upper_blackrock_spire")
Check(ubrs and ubrs.size == 10,
    "Upper Blackrock Spire ist eine Zehnergruppe")

--------------------------------------------------
-- 2e. Staffelung und beschwoerbare Bosse
--------------------------------------------------

Section("Staffelung und Beschwoerung")

local instances = WeintCodex.DungeonData.AllInstances()
Check(#instances == #WeintCodex_Dungeons + #WeintCodex_ClassicDungeons,
    "AllInstances fuehrt beide Bestaende (" .. #instances .. ")")

-- Nach Mindeststufe sortiert: das ist die Frage, mit der man auf
-- eine Dungeonliste schaut.
local sorted = true
for index = 2, #instances do
    if instances[index].minLevel < instances[index - 1].minLevel then sorted = false end
end
Check(sorted, "AllInstances ist nach Mindeststufe sortiert")

-- 6.13.5.0: Fraktion nur, wo die Daten sie begruenden, und nur in der
-- Schreibweise des Clients (UnitFactionGroup).
do
    local marked = {}
    for _, d in ipairs(instances) do
        if d.faction ~= nil then
            Check(d.faction == "Alliance" or d.faction == "Horde", d.id .. ": Fraktion " .. tostring(d.faction))
            marked[#marked + 1] = d.id .. "=" .. d.faction
        end
    end
    table.sort(marked)
    Check(table.concat(marked, ",") == "hall_of_thanes=Alliance,ragefire_chasm=Horde,the_stockade=Alliance",
        "Fraktion an genau drei Dungeons: " .. table.concat(marked, ","))
end

-- JEDE INSTANZ STECKT IN GENAU EINEM ABSCHNITT. Eine in keinem
-- waere in der Oberflaeche unerreichbar, eine in zweien doppelt.
local seenInBracket = {}
local bracketTotal = 0
for _, bucket in ipairs(WeintCodex.DungeonData.Brackets()) do
    Check(#bucket.dungeons > 0, "Abschnitt " .. bucket.label .. " ist nicht leer")
    Check(type(bucket.label) == "string" and bucket.label ~= "",
        "Abschnitt hat eine Beschriftung")
    for _, dungeon in ipairs(bucket.dungeons) do
        Check(seenInBracket[dungeon.id] == nil,
            dungeon.id .. " steckt in genau einem Abschnitt")
        seenInBracket[dungeon.id] = true
        bracketTotal = bracketTotal + 1
    end
end
Check(bracketTotal == #instances,
    "die Abschnitte fassen alle " .. #instances .. " Instanzen")

for _, dungeon in ipairs(instances) do
    local index = WeintCodex.DungeonData.BracketIndexOf(dungeon.id)
    local bucket = WeintCodex.DungeonData.Brackets()[index]
    local found = false
    for _, entry in ipairs(bucket.dungeons) do
        if entry.id == dungeon.id then found = true end
    end
    Check(found, dungeon.id .. ": BracketIndexOf zeigt auf seinen Abschnitt")
end

-- DIE BESCHWOERBAREN BOSSE. Danach war ausdruecklich gefragt, und
-- eine Beschwoerungsanleitung ohne Herkunft waere dieselbe
-- Behauptung wie eine Bossliste ohne.
local summonable = WeintCodex.DungeonData.AllSummonable()
Check(#summonable > 0, "es sind beschwoerbare Zusatzbosse eingetragen ("
    .. #summonable .. ")")

for _, entry in ipairs(summonable) do
    local label = entry.dungeon.id .. "/" .. entry.boss.id
    Check(type(entry.boss.summon.text) == "string" and entry.boss.summon.text ~= "",
        label .. ": sagt, WIE er beschworen wird")
    Check(WeintCodex.Sources.IsValid(entry.boss.summon.source),
        label .. ": die Anleitung nennt ihre Herkunft")
end

-- Und die Unterscheidung, die staendig verwechselt wird: Spieler
-- beschwoeren geht in Forever anders als Bosse beschwoeren.
Check(type(WeintCodex.DungeonData.SUMMONING.players) == "string",
    "die Seite sagt auch, wie man SPIELER beschwoert")
Check(WeintCodex.Sources.IsValid(WeintCodex.DungeonData.SUMMONING.source),
    "auch diese Auskunft nennt ihre Herkunft")

--------------------------------------------------
-- 2f. Das Herkunftsmodell selbst
--------------------------------------------------

Section("Herkunft")

Check(type(WeintCodex.Sources) == "table", "data/sources.lua ist geladen")

for _, kind in ipairs(WeintCodex.Sources.KINDS) do
    local probe = { kind = kind, label = "Probe" }
    Check(WeintCodex.Sources.IsValid(probe), kind .. " ist eine gueltige Art")
    if kind == "release" then
        Check(WeintCodex.Sources.IsConfirmed(probe) == true,
            "release gilt als bestaetigt")
        Check(WeintCodex.Sources.Label(probe) == nil,
            "release braucht keinen Zusatz")
        Check(WeintCodex.Sources.Why(probe) == nil,
            "release braucht keine Begruendung")
    else
        Check(WeintCodex.Sources.IsConfirmed(probe) == false,
            kind .. " gilt NICHT als bestaetigt")
        Check(type(WeintCodex.Sources.Label(probe)) == "string",
            kind .. " bekommt einen Zusatz")
        Check(type(WeintCodex.Sources.Why(probe)) == "string",
            kind .. " bekommt eine Begruendung")
    end
end

Check(WeintCodex.Sources.IsValid({ label = "ohne Art" }) == false,
    "eine Quelle ohne Art ist keine")
Check(WeintCodex.Sources.IsValid({ kind = "geraten", label = "x" }) == false,
    "eine erfundene Art ist keine")
Check(WeintCodex.Sources.IsValid({ kind = "beta" }) == false,
    "eine Quelle ohne Anzeigetext ist keine")
Check(WeintCodex.Sources.IsConfirmed(nil) == false,
    "keine Quelle heisst nicht bestaetigt")

-- VON ZWEI QUELLEN DIE SCHWAECHERE. Die Gesamtangabe einer Instanz
-- darf nie fester klingen als ihr schwaechster Teil.
Check(WeintCodex.Sources.Weaker(
        { kind = "release", label = "a" },
        { kind = "community", label = "b" }).kind == "community",
    "Weaker liefert die schwaechere von zweien")

--------------------------------------------------
-- 3. Die Spezialisierungen
--------------------------------------------------

Section("Spezialisierungen")

Check(type(WeintCodex_Specs) == "table", "data/specs.lua ist geladen")

-- Neun Klassen, je drei Baeume. Das ist keine Vermutung, sondern die
-- Aufstellung, die das Spiel seit seiner ersten Fassung hat - und sie
-- muss mit analyzer/data/specs.py der Companion uebereinstimmen.
local perClass = {}
for _, spec in ipairs(WeintCodex_Specs) do
    perClass[spec.class] = (perClass[spec.class] or 0) + 1
end

local classCount = 0
for classFile, count in pairs(perClass) do
    classCount = classCount + 1
    Check(count == 3, classFile .. " hat drei Talentbaeume")
end

Check(classCount == 9, "neun Klassen")
Check(#WeintCodex_Specs == 27, "siebenundzwanzig Spezialisierungen")

-- Die Schluessel muessen eindeutig sein: ueber sie laeuft die
-- Zuordnung zur Companion.
local keys = {}
for _, spec in ipairs(WeintCodex_Specs) do
    local key = WeintCodex.Specs.Key(spec)
    Check(keys[key] == nil, "Schluessel " .. key .. " ist eindeutig")
    keys[key] = true
end

-- DER EINE BAUM OHNE ROLLE. "Wilder Kampf" traegt Katze und Baer;
-- welche davon jemand gerade ist, entscheidet die Gestalt und nicht
-- der Baum. Ihn als Schadensausteiler zu fuehren waere ein Vorwurf an
-- jeden Baertank.
local feral
for _, spec in ipairs(WeintCodex_Specs) do
    if spec.class == "DRUID" and spec.english == "Feral" then feral = spec end
end
Check(feral ~= nil, "Wilder Kampf ist eingetragen")
Check(feral and feral.role == nil,
    "Wilder Kampf traegt keine Rolle, und das ist die richtige Antwort")

-- Jede andere Spezialisierung MUSS eine Rolle haben: eine fehlende
-- waere hier keine Aussage, sondern eine Luecke.
for _, spec in ipairs(WeintCodex_Specs) do
    if not (spec.class == "DRUID" and spec.english == "Feral") then
        Check(spec.role == "dps" or spec.role == "tank" or spec.role == "healer",
            spec.class .. "/" .. spec.english .. " hat eine Rolle")
    end
end

Check(WeintCodex.Specs.ByIndex("WARRIOR", 99) == nil,
    "ein unbekannter Baumindex liefert nil")
Check(#WeintCodex.Specs.ForClass("GIBTESNICHT") == 0,
    "eine unbekannte Klasse liefert eine leere Liste")

--------------------------------------------------
-- 3a. Die Rollen
--------------------------------------------------
-- Drei Bestaende, die nicht zusammenfallen duerfen (siehe
-- data/roles.lua). Geprueft wird wieder der MECHANISMUS: dass
-- "nicht bekannt" nicht als Zahl und "gesperrt" nicht als "nichts da"
-- herauskommt.

Section("Rollen")

Check(type(WeintCodex.Roles) == "table", "data/roles.lua ist geladen")
Check(#WeintCodex.Roles.ORDER == 3, "drei Rollen")

-- DER RAHMEN. Fuenf Spieler: einer tankt, einer heilt, drei teilen
-- aus. Zehn, zwanzig, vierzig: NICHT BEKANNT - und zwar nil, nicht
-- eine Aufstellung aus einem anderen Spiel.
local frame5 = WeintCodex.Roles.Frame(5)
Check(type(frame5) == "table", "eine Fuenfergruppe hat einen bekannten Rahmen")
Check(frame5 and frame5.tank == 1 and frame5.healer == 1 and frame5.dps == 3,
    "1 Tank, 1 Heiler, 3 Schadensausteiler")

for _, size in ipairs({ 10, 20, 40 }) do
    Check(WeintCodex.Roles.Frame(size) == nil,
        size .. "er: der Rahmen ist nicht bekannt, also nil")
    Check(WeintCodex.Roles.FrameLabel(size) == nil,
        size .. "er: auch kein Text dafuer")
end

Check(WeintCodex.Roles.Frame(nil) == nil, "ohne Groesse kein Rahmen")
Check(WeintCodex.Roles.FrameLabel(5) == "1 Tank · 1 Heiler · 3 DD",
    "der Rahmen als Text")

-- Jede Schlachtzugsgroesse aus dem Bestand MUSS ohne Rahmen
-- auskommen. Traegt eine eines Tages einen, ist das eine bewusste
-- Entscheidung und keine, die hier durchrutscht.
for _, raid in ipairs(WeintCodex_Raids) do
    Check(WeintCodex.Roles.Frame(raid.size) == nil,
        raid.id .. ": kein geratener Rollenrahmen")
end

-- DIE BAEUME. Jede Rolle muss von mindestens einem getragen werden -
-- eine leere Rolle waere eine Luecke, keine Auskunft.
for _, role in ipairs(WeintCodex.Roles.ORDER) do
    Check(WeintCodex.Roles.SpecCount(role) > 0,
        WeintCodex.Roles.Label(role) .. " wird von Baeumen getragen")
end

Check(#WeintCodex.Roles.Specs("gibtesnicht") == 0,
    "eine unbekannte Rolle liefert eine leere Liste, nicht nil")

-- "WILDER KAMPF" STEHT UNTER BEIDEN ROLLEN. Dieselben Talente tragen
-- Katze und Baer; ihn nur bei den Schadensausteilern zu fuehren waere
-- ein Vorwurf an jeden Baertank, ihn wegzulassen eine Luecke.
local function FeralIn(role)
    for _, entry in ipairs(WeintCodex.Roles.Specs(role)) do
        if entry.spec.class == "DRUID" and entry.spec.english == "Feral" then
            return entry
        end
    end
    return nil
end

Check(FeralIn("tank") ~= nil, "Wilder Kampf steht bei den Tanks")
Check(FeralIn("dps") ~= nil, "Wilder Kampf steht bei den Schadensausteilern")
Check(FeralIn("healer") == nil, "und nicht bei den Heilern")
Check(FeralIn("tank") and FeralIn("tank").formDependent == true,
    "er ist als gestaltabhaengig gekennzeichnet")

-- DIE TIPPS. Vier Zustaende, vier Antworten.
WeintCodex.SavedData = WeintCodex.SavedData or {}
WeintCodex.SavedData.bossData = {
    ["Bandalar"] = { tank = { "eine Notiz" }, healer = {} },
}

Check(WeintCodex.Roles.Tips("Bandalar", "tank") ~= nil
    and #WeintCodex.Roles.Tips("Bandalar", "tank") == 1,
    "geliefert: die Tipps stehen da")
Check(WeintCodex.Roles.Tips("Bandalar", "healer") ~= nil
    and #WeintCodex.Roles.Tips("Bandalar", "healer") == 0,
    "Boss bekannt, Rolle leer: leere Tabelle, nicht nil")
Check(WeintCodex.Roles.Tips("Bandalar", "dps") ~= nil,
    "Boss bekannt, Rolle fehlt ganz: auch leere Tabelle")
Check(WeintCodex.Roles.Tips("Gibtesnicht", "tank") == nil,
    "nie importiert: nil, nicht leer")
Check(WeintCodex.Roles.HasTips("Bandalar") == true, "HasTips erkennt Inhalt")
Check(WeintCodex.Roles.HasTips("Gibtesnicht") == false,
    "HasTips ohne Bestand ist false")

-- GESPERRT IST NICHT LEER. Ohne die Freigabe bossguides.tips muss
-- Tips() nil liefern - nicht eine leere Liste, sonst schriebe die
-- Oberflaeche "nichts geliefert" ueber etwas, das sehr wohl da ist.
do
    local realCan = WeintCodex.Access.Can
    WeintCodex.Access.Can = function(key) return key ~= "bossguides.tips" end

    Check(WeintCodex.Roles.TipsAllowed() == false, "die Sperre greift")
    Check(WeintCodex.Roles.Tips("Bandalar", "tank") == nil,
        "gesperrt liefert nil, nicht eine leere Liste")
    Check(WeintCodex.Roles.HasTips("Bandalar") == false,
        "gesperrt heisst: der Bestand ist nicht zu lesen")

    WeintCodex.Access.Can = realCan
end

Check(WeintCodex.Roles.TipsAllowed() == true, "ohne Sperre wieder offen")

WeintCodex.SavedData.bossData = {}

--------------------------------------------------
-- 4. Die Beobachtungsliste der Materialien
--------------------------------------------------

Section("Materialien")

-- Sie ist absichtlich leer (siehe modules/materials.lua). Geprueft
-- wird deshalb nicht der Bestand, sondern dass die Seite mit einem
-- leeren Bestand umgehen kann, ohne eine Null zu behaupten.
local items = WeintCodex.Materials.GetItems()
Check(type(items) == "table", "GetItems liefert immer eine Tabelle")

for _, item in ipairs(items) do
    Check(item.target == nil or type(item.target) == "number",
        "ein Sollbestand ist eine Zahl oder gar nicht da")
end

--------------------------------------------------
-- 5. Die Zugriffsfreigaben
--------------------------------------------------

Section("Zugriffsprofil")

-- Die neun Freigaben muessen mit core/access_roles.py der Companion
-- uebereinstimmen. Laufen sie auseinander, ist das Symptom ein
-- Bereich, der gesperrt bleibt, obwohl der Bot ihn freigegeben hat.
local EXPECTED_FEATURES = {
    "raids.view", "raids.edit",
    "calendar.view", "calendar.invite",
    "materials.view", "materials.scan",
    "bossguides.tips", "weinttv.raid", "loot.report",
}

local source = ReadFile("core/access.lua")
for _, key in ipairs(EXPECTED_FEATURES) do
    Check(source and source:find('"' .. key .. '"', 1, true) ~= nil,
        "core/access.lua kennt " .. key)
end

--------------------------------------------------
-- Artwork: kein Pfad ohne Datei
--------------------------------------------------
-- DIESE PRUEFUNG IST DER GANZE GRUND, WARUM data/artwork.lua EINE
-- TABELLE IST UND KEIN VERSTREUTER AUFRUF. Ein Texturpfad, hinter dem
-- nichts liegt, wirft im Spiel keinen Fehler - er zeichnet ein
-- gruenes Rechteck, und ein gruenes Rechteck sieht aus wie ein Bild,
-- das eben so aussieht. Eine umbenannte Datei, ein Tippfehler, eine
-- Datei, die beim Zusammenpacken des Addons fehlt: alle drei faende
-- sonst erst ein Spieler.
--
-- Geprueft wird ausserdem, dass die Masse dastehen. Der Prueflauf hat
-- keinen Client, der eine Textur vermessen koennte, und ohne Masse
-- rechnet WeintCodex.CoverCoords keinen Ausschnitt, sondern nimmt das
-- ganze Bild - also genau die Verzerrung, die nicht passieren soll.

Section("Artwork")

Check(type(WeintCodex.Artworks) == "table", "data/artwork.lua ist geladen")
Check(type(WeintCodex.Art) == "table" and type(WeintCodex.Art.Boss) == "function",
    "WeintCodex.Art.Dungeon/Boss sind da")

local function CheckArt(entry, what)
    Check(type(entry.file) == "string" and entry.file ~= "",
        what .. " nennt eine Datei")
    Check(type(entry.w) == "number" and entry.w > 0
        and type(entry.h) == "number" and entry.h > 0,
        what .. " nennt seine Masse")

    -- WoW sucht sich die Endung selbst; hier muss eine davon liegen.
    local found = nil
    for _, ext in ipairs({ ".blp", ".tga" }) do
        local file = io.open(ROOT .. "/media/" .. tostring(entry.file) .. ext, "rb")
        if file then file:close(); found = ext end
    end
    Check(found ~= nil, what .. ": media/" .. tostring(entry.file) .. " liegt im Ordner")
end

local artDungeons = 0
for dungeonId, entry in pairs(WeintCodex.Artworks or {}) do
    artDungeons = artDungeons + 1
    Check(WeintCodex.DungeonData.Get(dungeonId) ~= nil,
        "Artwork " .. dungeonId .. " gehoert zu einem Dungeon, den es gibt")
    if entry.header then CheckArt(entry.header, dungeonId .. " (Kopf)") end
    for bossId, art in pairs(entry.bosses or {}) do
        local dungeon = WeintCodex.DungeonData.Get(dungeonId)
        local known = false
        for _, boss in ipairs(dungeon and dungeon.bosses or {}) do
            if boss.id == bossId then known = true end
        end
        Check(known, "Artwork " .. dungeonId .. "/" .. bossId
            .. " gehoert zu einem Boss, den es gibt")
        CheckArt(art, dungeonId .. "/" .. bossId)
        -- 1.0.8.23: rundes Bild fuer die Dungeonkarte (make_boss_pins.py).
        CheckArt({ file = art.file .. "_pin", w = 64, h = 64 }, dungeonId .. "/" .. bossId .. " (Kartenpunkt)")
    end
end

-- Kein Soll. Bebildert ist, wofuer es Material gibt (einige Dungeons von
-- neunundzwanzig); alle anderen zeichnen sich wie vorher. Geprueft
-- wird nur, dass die Zugriffsfunktionen fuer den unbebilderten Fall
-- nil liefern - das IST der Rueckfall.
Check(WeintCodex.Art.Dungeon("gibtesnicht") == nil,
    "ein Dungeon ohne Artwork liefert nil und keine leere Tabelle")
Check(WeintCodex.Art.Boss("hall_of_thanes", "gibtesnicht") == nil,
    "ein Boss ohne Artwork liefert nil")
Check(WeintCodex.Art.Dungeon(nil) == nil, "ohne Kennung liefert nil")
print("  --    " .. artDungeons .. " Dungeon(s) mit Artwork")

-- Klassenbilder (6.6.3.5): nur fuer Klassen, die es gibt (data/specs.lua),
-- und nie ohne Datei.
local classes, artClasses = {}, 0
for _, spec in ipairs(WeintCodex_Specs or {}) do classes[spec.class] = true end
for token, art in pairs(WeintCodex.ClassArtworks or {}) do
    artClasses = artClasses + 1
    Check(classes[token] == true, "Klassenbild " .. tostring(token) .. " gehoert zu einer Klasse, die es gibt")
    CheckArt(art, "Klassenbild " .. tostring(token))
end
Check(WeintCodex.Art.Class("KEINEKLASSE") == nil and WeintCodex.Art.Class(nil) == nil,
    "eine Klasse ohne Bild liefert nil")
print("  --    " .. artClasses .. " Klasse(n) mit Bild")
-- 6.6.4.5: alle neun Klassen haben eine Szene und ein Thema.
for token in pairs(classes) do
    Check(WeintCodex.Art.Class(token) ~= nil and WeintCodex.ClassThemes[token] ~= nil,
        "Klasse " .. token .. " hat Szene und Thema")
end

-- Klassen-Themen (6.6.4.0, data/classthemes.lua): nur DEFAULT und
-- Klassen, die es gibt; eine Szene nur mit Bild; Werte 0..1.
Check(type(WeintCodex.ClassThemes) == "table" and type(WeintCodex.ClassThemes.DEFAULT) == "table",
    "Klassen-Themen mit DEFAULT geladen")
local function Unit(v) return type(v) == "number" and v >= 0 and v <= 1 end
local function Rgb(c, n)
    if type(c) ~= "table" then return false end
    for i = 1, n do if not Unit(c[i]) then return false end end
    return true
end
for token, theme in pairs(WeintCodex.ClassThemes or {}) do
    local what = "Thema " .. tostring(token)
    Check(token == "DEFAULT" or classes[token] == true, what .. " ist DEFAULT oder eine Klasse, die es gibt")
    Check(theme.scene == nil or WeintCodex.Art.Class(theme.scene) ~= nil, what .. ": Szene hat ein Bild")
    local ok = true
    for _, key in ipairs({ "vignette", "calm", "shadow", "haze", "glass" }) do
        if theme[key] ~= nil and not Unit(theme[key]) then ok = false end
    end
    if theme.light ~= nil then
        ok = ok and Rgb(theme.light.ambient, 3) and (theme.light.diffuse == nil or Rgb(theme.light.diffuse, 3))
    end
    if theme.wash ~= nil then ok = ok and Rgb(theme.wash, 4) end
    Check(ok, what .. ": Werte wohlgeformt (0..1)")
end
Check(WeintCodex.ClassTheme("KEINEKLASSE").art == nil and WeintCodex.ClassTheme("PRIEST").art ~= nil,
    "Klasse ohne Thema: Buehne des Spiels; Priester: eigenes Bild")

--------------------------------------------------
-- Dungeon-Journal: Beute und Quests (6.5.0.0)
--------------------------------------------------
-- Jede Beute haengt an einem Boss, den es gibt - sonst stuende sie an
-- keiner Karte, still. Jede Nummer ist eine ganze Zahl (der Client
-- fragt mit ihr). Herkunft: community, nie beta - niemand hier hat den
-- Client gelesen.

print("")
print("== Lehrer")
-- 6.6.0.0: Klassenlehrer und Waffenmeister. Jede Nummer eine ganze Zahl
-- (der Client fragt mit ihr), jede Stufe 1..60, jede Voraussetzung eine
-- Nummer, jeder Meister lehrt nur Fertigkeiten, die es gibt. Herkunft
-- community - die Daten stammen aus einem Addon und aus Beobachtung.
do
    local T = WeintCodex.TrainerData
    Check(T ~= nil, "data/trainer.lua geladen")
    Check(WeintCodex.Sources.IsValid(T.SOURCE) and T.SOURCE.kind == "community",
        "Lehrerdaten tragen eine gueltige Herkunft der Art community")
    local function IsId(v) return type(v) == "number" and v > 0 and v == math.floor(v) end
    local total = 0
    for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }) do
        local c = T.CLASSES[class]
        Check(c ~= nil and next(c.spells) ~= nil, class .. ": Zauber hinterlegt")
        local bad = 0
        for level, list in pairs(c and c.spells or {}) do
            if not (IsId(level) and level <= 60) then bad = bad + 1 end
            for _, sp in ipairs(list) do
                total = total + 1
                if not (IsId(sp.id) and type(sp.cost) == "number" and sp.cost >= 0) then bad = bad + 1 end
                for _, r in ipairs(sp.requiredIds or {}) do if not IsId(r) then bad = bad + 1 end end
                if sp.requiredTalentId and not IsId(sp.requiredTalentId) then bad = bad + 1 end
                if sp.faction and sp.faction ~= "Alliance" and sp.faction ~= "Horde" then bad = bad + 1 end
            end
        end
        for _, chain in ipairs(c and c.ranks or {}) do
            for _, id in ipairs(chain) do if not IsId(id) then bad = bad + 1 end end
        end
        Check(bad == 0, class .. ": Stufen, Nummern, Kosten und Voraussetzungen wohlgeformt (" .. bad .. " Fehler)")
    end
    local badW = 0
    for id, w in pairs(T.WEAPONS) do
        if not (IsId(id) and type(w.order) == "number" and next(w.classes) ~= nil) then badW = badW + 1 end
    end
    for npc, m in pairs(T.MASTERS) do
        if not (IsId(npc) and IsId(m.map) and m.x > 0 and m.x < 100 and m.y > 0 and m.y < 100
                and (m.faction == "Alliance" or m.faction == "Horde")) then badW = badW + 1 end
        for _, t in ipairs(m.teaches) do if not T.WEAPONS[t] then badW = badW + 1 end end
    end
    Check(badW == 0, "Waffenfertigkeiten und Meister wohlgeformt (" .. badW .. " Fehler)")
    -- Jede Fertigkeit hat in jeder Fraktion mindestens einen Meister.
    local orphan = 0
    for id in pairs(T.WEAPONS) do
        for _, f in ipairs({ "Alliance", "Horde" }) do
            if #T.MastersFor(id, f) == 0 then orphan = orphan + 1 end
        end
    end
    Check(orphan == 0, "jede Waffenfertigkeit hat in beiden Fraktionen einen Meister (" .. orphan .. " ohne)")
    print("  --    " .. total .. " Lehrereintraege, " .. (function() local n = 0 for _ in pairs(T.MASTERS) do n = n + 1 end return n end)() .. " Waffenmeister")
end

print("")
print("== Berufe")
-- 6.14.0.0: Rezepte und Lehrer aus dem Abgleich mit ForeverGuide. Jede
-- Nummer eine ganze Zahl (der Client fragt mit ihr), die Schwierigkeit
-- eines Rezepts aufsteigend (gelb <= gruen <= grau, wo bekannt), jeder
-- Lehrer mit Lage, Fraktion und Rang, jeder Haendler bekannt. Herkunft:
-- community, die Haendler classic.
do
    local P, PRO = WeintCodex.ProfessionData, WeintCodex.Professions
    local function IsId(v) return type(v) == "number" and v > 0 and v == math.floor(v) end
    Check(WeintCodex.Sources.IsValid(P.SOURCE) and P.SOURCE.kind == "community", "Berufe: Herkunft community")
    Check(WeintCodex.Sources.IsValid(P.VENDOR_SOURCE) and P.VENDOR_SOURCE.kind == "classic", "Haendler fuer Rezepte: Herkunft classic")
    Check(#P.PROFS == 12, "zwoelf Berufe (" .. #P.PROFS .. ")")
    local total, bad, seen = 0, 0, {}
    for _, p in ipairs(P.PROFS) do
        Check(IsId(p.spell) and IsId(p.line) and type(p.name) == "string", p.key .. ": Zauber, Fertigkeitslinie, Name")
        local n = 0
        for _, r in ipairs(PRO.Recipes(p.key)) do
            n = n + 1
            if not IsId(r.spell) or seen[r.spell] then bad = bad + 1 end
            seen[r.spell] = true
            -- Aufsteigend nur die Schwierigkeit (gelb <= gruen <= grau). Die
            -- Lernstufe beim Lehrer kann darueber liegen - "Coarse Sharpening
            -- Stone" ist ab 75 lernbar und ab 55 schon grau.
            -- Lernstufe 0: mit dem Beruf gelernt ("Smelt Copper").
            if r.learn and not (r.learn == 0 or IsId(r.learn)) then bad = bad + 1 end
            local prev = 0
            for _, v in ipairs({ r.yellow, r.green, r.grey }) do
                if v then
                    if not (IsId(v) and v >= prev) then bad = bad + 1 end
                    prev = v
                end
            end
            for _, e in ipairs(r.reagents) do
                if not (IsId(e[1]) and IsId(e[2])) then bad = bad + 1 end
            end
            if r.state ~= "n" and r.state ~= "c" and r.state ~= "s" then bad = bad + 1 end
            if r.recipeItem and not IsId(r.recipeItem) then bad = bad + 1 end
            if type(r.name) ~= "string" or r.name == "" then bad = bad + 1 end
        end
        Check(n > 0, p.key .. ": Rezepte (" .. n .. ")")
        total = total + n
        local tbad = 0
        for _, t in ipairs(P.TRAINERS[p.key] or {}) do
            local placed = t[3] == nil and t[4] == nil and t[5] == nil
                or (IsId(t[3]) and t[4] > 0 and t[4] < 100 and t[5] > 0 and t[5] < 100)
            if not (IsId(t[1]) and type(t[2]) == "string" and placed and (t[6] == nil or t[6] == "Alliance" or t[6] == "Horde")
                    and IsId(t[7]) and t[7] <= 4) then
                tbad = tbad + 1
            end
        end
        Check(#(P.TRAINERS[p.key] or {}) > 0 and tbad == 0, p.key .. ": Lehrer wohlgeformt (" .. tbad .. " Fehler)")
    end
    Check(bad == 0, "Rezepte wohlgeformt, jede Nummer einmal (" .. bad .. " Fehler)")
    Check(total > 2000, "Rezepte gesamt (" .. total .. ")")
    local vbad = 0
    for item, npcs in pairs(P.VENDORS) do
        if not IsId(item) then vbad = vbad + 1 end
        for _, n in ipairs(npcs) do if not P.VENDOR_NPC[n] then vbad = vbad + 1 end end
    end
    Check(vbad == 0, "Haendler fuer Rezepte bekannt (" .. vbad .. " ohne)")
    print("  --    " .. total .. " Rezepte, " .. #P.PROFS .. " Berufe")
end

print("")
print("== Dungeon-Journal")
do
    local J = WeintCodex.DungeonJournal
    local D = WeintCodex.DungeonData
    Check(J ~= nil, "data/dungeon_journal.lua geladen")
    Check(WeintCodex.Sources.IsValid(J.SOURCE) and J.SOURCE.kind == "community",
        "Journal traegt eine gueltige Herkunft der Art community")
    local function IsId(v) return type(v) == "number" and v > 0 and v == math.floor(v) end
    local items, quests, dungeons = 0, 0, 0
    local allQuests = {}
    local fgQuests = 0
    local RAID_CLASSES = { WARRIOR = true, PALADIN = true, HUNTER = true, ROGUE = true, PRIEST = true,
                           SHAMAN = true, MAGE = true, WARLOCK = true, DRUID = true }
    -- Classic-Beute wird je Dungeon erst bei Bedarf gebaut (6.14.0.2) -
    -- geprueft wird alles.
    local lazy, all = 0, 0
    for _, v in pairs(J.CLASSIC_LOOT) do all = all + 1 if type(v) == "function" then lazy = lazy + 1 end end
    Check(all > 10 and lazy == all, "Classic-Beute beim Laden nicht gebaut (" .. lazy .. " von " .. all .. " je Dungeon offen)")
    -- Der erste Blick ueber J.Loot bzw. J.Others baut die Beute.
    local did, build = next(J.CLASSIC_LOOT)
    local bid = next(build())
    Check(#J.Loot(did, bid) > 0, "J.Loot baut die Classic-Beute von " .. did)
    local odid = next(J.CLASSIC_OTHERS)
    Check(type(J.CLASSIC_OTHERS[odid]) ~= "function" or #J.Others(odid) > 0, "J.Others baut die weitere Beute von " .. odid)
    J.EnsureAllClassic()
    for dungeonId, entry in pairs(J.DATA) do
        dungeons = dungeons + 1
        local dungeon = D.Get(dungeonId)
        Check(dungeon ~= nil, "Journal-Dungeon " .. dungeonId .. " gibt es")
        local bossIds = {}
        for _, b in ipairs(dungeon and dungeon.bosses or {}) do bossIds[b.id] = true end
        for bossId, list in pairs(entry.loot or {}) do
            Check(bossIds[bossId] == true, "Beute " .. dungeonId .. "/" .. bossId .. " haengt an einem Boss, den es gibt")
            local seen = {}
            for _, e in ipairs(list) do
                items = items + 1
                Check(IsId(e[1]), "Beute " .. dungeonId .. "/" .. bossId .. ": Gegenstandsnummer " .. tostring(e[1]))
                -- 1.4.0.0: Beute aus dem Naowh-Abgleich darf ohne Namen, Platz und
                -- Qualitaet dastehen - die nennt der Client (Nummer reicht).
                local kind = J.LOOT_KIND[dungeonId] and J.LOOT_KIND[dungeonId][bossId]
                local nf = kind == "nf" or e.nf == true
                Check((type(e[2]) == "string" and e[2] ~= "") or (nf and e[2] == nil), "Beute " .. tostring(e[1]) .. " hat einen Namen")
                Check((type(e[3]) == "string" and e[3] ~= "") or (nf and e[3] == nil), "Beute " .. tostring(e[1]) .. " hat einen Platz")
                -- Qualitaet: aus dem Bericht; bei Classic-Beute aus dem Abgleich
                -- (6.14.0.0) nil, wo die Clienttabellen sie nicht nennen.
                local classic = kind == "classic"
                Check((type(e[4]) == "number" and e[4] >= 0 and e[4] <= 7) or ((classic or nf) and e[4] == nil),
                    "Beute " .. tostring(e[1]) .. " hat eine Qualitaet")
                -- Dropchance: ganze Prozent ueber 0 oder keine - nie 0 (unbekannt ~= 0).
                Check(e.chance == nil or (type(e.chance) == "number" and e.chance >= 1 and e.chance <= 100
                    and e.chance == math.floor(e.chance)), "Beute " .. tostring(e[1]) .. ": Dropchance 1-100 oder keine")
                Check(not seen[e[1]], "Beute " .. tostring(e[1]) .. " nur einmal an " .. bossId)
                seen[e[1]] = true
            end
        end
        for _, grp in ipairs(entry.others or {}) do
            Check(type(grp.name) == "string" and grp.name ~= "", "Weitere Beute in " .. dungeonId .. " nennt ihren Gegner")
            for _, e in ipairs(grp.items or {}) do
                items = items + 1
                Check(IsId(e[1]), "Weitere Beute " .. dungeonId .. ": Nummer " .. tostring(e[1]))
            end
        end
        local qseen = {}
        for _, q in ipairs(entry.quests or {}) do
            quests = quests + 1
            local tag = "Quest " .. tostring(q.id) .. " (" .. dungeonId .. ")"
            Check(IsId(q.id), tag .. ": Nummer")
            Check(not qseen[q.id], tag .. " nur einmal")
            qseen[q.id] = true
            allQuests[q.id] = true
            Check(type(q.name) == "string" and q.name ~= "", tag .. ": Name")
            local fg = q.src == "fg"
            Check(type(q.level) == "number"
                and ((type(q.requires) == "number" and q.requires <= q.level) or (fg and q.requires == nil)),
                tag .. ": Stufe und Mindeststufe")
            Check(q.faction == "both" or q.faction == "alliance" or q.faction == "horde", tag .. ": Fraktion")
            if fg then
                -- Abgleich mit ForeverGuide (6.14.0.0): keine Texte, Geber und
                -- Abgabe als NPC - mit Namen, und mit Lage nur auf der Weltkarte.
                Check(q.objective == nil and q.giver == nil and q.turnin == nil, tag .. ": kein abgeschriebener Text")
                for _, k in ipairs({ "giverNpc", "turninNpc" }) do
                    local n = q[k]
                    Check(n == nil or (type(n.name) == "string" and n.name ~= ""
                        and (n.map == nil or (IsId(n.map) and n.x > 0 and n.x < 1 and n.y > 0 and n.y < 1))
                        and not (n.inside and n.map)), tag .. ": " .. k)
                end
                for _, c in ipairs(q.classes or {}) do
                    Check(RAID_CLASSES[c] == true, tag .. ": Klasse " .. tostring(c))
                end
                for _, r in ipairs(q.fixed or {}) do Check(IsId(r[1]), tag .. ": feste Belohnung " .. tostring(r[1])) end
                fgQuests = fgQuests + 1
            else
                for _, k in ipairs({ "giver", "objective", "turnin" }) do
                    Check(type(q[k]) == "string" and q[k] ~= "", tag .. ": " .. k)
                end
            end
            Check(q.xp == nil or IsId(q.xp), tag .. ": Erfahrung ist eine Zahl oder fehlt")
            for _, r in ipairs(q.rewards or {}) do
                Check(IsId(r[1]), tag .. ": Belohnung " .. tostring(r[1]))
            end
        end
    end
    Check(#J.Loot("hall_of_thanes", "gibtesnicht") == 0, "Boss ohne Beute liefert eine leere Liste")
    Check(#J.Quests("gibtesnicht") == 0, "Dungeon ohne Journal liefert keine Quests")
    local horde = J.Quests("ragefire_chasm", "alliance")
    Check(#horde == 0, "Fraktionsfilter: Ragefire Chasm hat keine Allianzquest")
    -- 6.5.1.0: Orte auf der Weltkarte nur fuer Quests, die es gibt.
    local places = 0
    for id, p in pairs(J.PLACES or {}) do
        places = places + 1
        local tag = "Ort der Quest " .. tostring(id)
        Check(allQuests[id] == true, tag .. ": Quest im Journal")
        Check(IsId(p.map), tag .. ": Kartennummer")
        Check(type(p.x) == "number" and type(p.y) == "number" and p.x > 0 and p.x < 1 and p.y > 0 and p.y < 1,
            tag .. ": Lage 0..1")
        Check(type(p.who) == "string" and p.who ~= "", tag .. ": wer dort steht")
    end
    print("  --    " .. dungeons .. " Dungeon(s), " .. items .. " Gegenstaende, " .. quests .. " Quests, "
        .. places .. " Orte")

    -- 6.14.0.0: Abgleich mit ForeverGuide. Herkunft benannt, Classic-Beute
    -- als Classic, Eingaenge auf der Weltkarte, Ketten aus ganzen Nummern
    -- mit Namen, und nichts aus dem Journal ueberschrieben.
    Check(WeintCodex.Sources.IsValid(J.FG_SOURCE) and J.FG_SOURCE.kind == "community",
        "Quests aus dem Abgleich tragen eine Herkunft der Art community")
    Check(WeintCodex.Sources.IsValid(J.CLASSIC_LOOT_SOURCE) and J.CLASSIC_LOOT_SOURCE.kind == "classic",
        "Beute aus dem Abgleich traegt die Herkunft classic")
    Check(fgQuests > 200, "Quests aus dem Abgleich eingemischt (" .. fgQuests .. ")")
    local ent = 0
    for did, list in pairs(J.ENTRANCES) do
        Check(D.Get(did) ~= nil, "Eingang fuer " .. did .. ": Dungeon gibt es")
        for _, e in ipairs(list) do
            ent = ent + 1
            Check(IsId(e.map) and e.x > 0 and e.x < 1 and e.y > 0 and e.y < 1, "Eingang " .. did .. ": Lage")
        end
    end
    Check(ent >= 20, "Eingaenge da (" .. ent .. ")")
    local badChain = 0
    for id, c in pairs(J.CHAIN) do
        if not IsId(id) then badChain = badChain + 1 end
        for _, p in ipairs(c.prev or {}) do
            if not (IsId(p) and J.QuestName(p)) then badChain = badChain + 1 end
        end
        if c.next and not (IsId(c.next) and J.QuestName(c.next)) then badChain = badChain + 1 end
    end
    Check(badChain == 0, "Questketten: Nummern mit Namen (" .. badChain .. " ohne)")
    for did, kinds in pairs(J.LOOT_KIND) do
        for bid, kind in pairs(kinds) do
            local want = kind == "nf" and J.NF_SOURCE or J.CLASSIC_LOOT_SOURCE
            Check(J.LootSource(did, bid) == want, "Beute " .. did .. "/" .. bid .. " mit ihrer Art ausgewiesen (" .. kind .. ")")
        end
    end
    -- Handgepflegtes bleibt: Hall of Thanes behaelt seine Texte und Beute.
    Check(J.Quests("hall_of_thanes")[1].objective ~= nil and J.LootSource("hall_of_thanes", "faldrim_anvilmar") == J.SOURCE,
        "Journal vom Abgleich ueberschrieben")
    print("  --    Abgleich: " .. fgQuests .. " Quests, " .. ent .. " Eingaenge")
end

-- 6.15.0.0: Klassenquests (erzeugt aus ForeverGuide). Nur Fakten: keine
-- Ziele, keine Texte; jede Quest mit Stufe, Geber oder Startpunkt; jeder
-- Geber mit Lage auf einer Karte der Welt oder ohne Lage; je Klasse Quests
-- und Lehrer; gebaut erst beim ersten Zugriff.
print("")
print("== Klassenquests")
do
    local Q = WeintCodex.ClassQuestData
    Check(Q ~= nil, "data/classquests.lua geladen")
    Check(WeintCodex.Sources.IsValid(Q.SOURCE) and Q.SOURCE.kind == "community", "Klassenquests: Herkunft community")
    Check(WeintCodex.Sources.IsValid(Q.REWARD_SOURCE) and Q.REWARD_SOURCE.kind == "classic", "Belohnungen: Herkunft classic")
    Check(rawget(Q.CLASSES, "HUNTER") == nil, "Klassenquests beim Laden nicht gebaut")
    local function IsId(v) return type(v) == "number" and v > 0 and v == math.floor(v) end
    local total, spells, bad, texts = 0, 0, 0, 0
    for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }) do
        local list = Q.CLASSES[class]
        Check(type(list) == "table" and #list >= 50, class .. ": Klassenquests hinterlegt (" .. (list and #list or 0) .. ")")
        Check(#(Q.TRAINERS[class] or {}) > 0, class .. ": Klassenlehrer hinterlegt")
        local seen = {}
        for _, q in ipairs(list or {}) do
            total = total + 1
            if q.spell then spells = spells + 1 end
            if not (IsId(q.id) and type(q.name) == "string" and q.name ~= "") then bad = bad + 1 end
            if not (type(q.lv) == "number" and q.lv >= 1 and q.lv <= 63 and type(q.rl) == "number" and q.rl >= 1 and q.rl <= 60) then bad = bad + 1 end
            -- 1.0.8.0: Geber aus dem Abgleich mit OneForAll ohne Nummer (Q.OFA_NPCS).
            local ofaGiver = q.ofa and type(q.giver) == "number" and q.giver < 0 and Q.OFA_NPCS and Q.OFA_NPCS[q.giver]
            if not (IsId(q.giver) or ofaGiver or q.start == "item" or q.start == "object") then bad = bad + 1 end
            for _, k in ipairs({ "turnin", "next", "spell", "money", "ra" }) do
                if q[k] ~= nil and not IsId(q[k]) then bad = bad + 1 end
            end
            for _, k in ipairs({ "pre", "items", "choice" }) do
                for _, v in ipairs(q[k] or {}) do if not IsId(v) then bad = bad + 1 end end
            end
            if q.objective or q.text or q.o then texts = texts + 1 end
            if seen[q.id] then bad = bad + 1 end
            seen[q.id] = true
        end
    end
    Check(bad == 0, "Klassenquests: Nummern, Stufen, Geber gueltig (" .. bad .. " Fehler)")
    Check(texts == 0, "Klassenquests ohne abgeschriebene Texte")
    Check(spells >= 80, "Quests, die einen Zauber lehren (" .. spells .. ")")
    local npcBad, located = 0, 0
    for id, n in pairs(Q.NPCS) do
        if not (IsId(id) and type(n[1]) == "string" and n[1] ~= "") then npcBad = npcBad + 1 end
        if n[2] ~= nil then
            located = located + 1
            if not (n[2] >= 1411 and n[2] <= 1458 and n[3] >= 0 and n[3] <= 100 and n[4] >= 0 and n[4] <= 100) then npcBad = npcBad + 1 end
        elseif n[3] ~= nil or n[4] ~= nil then
            npcBad = npcBad + 1
        end
        if not (n[5] == "A" or n[5] == "H" or n[5] == "AH" or n[5] == "") then npcBad = npcBad + 1 end
    end
    Check(npcBad == 0 and located > 100, "NPCs: Lage auf einer Karte der Welt oder keine (" .. npcBad .. " Fehler, " .. located .. " mit Lage)")
    print("  --    " .. total .. " Klassenquests, " .. spells .. " lehren einen Zauber")
end

-- 6.16.0.0: Seltene Gegner (erzeugt aus ForeverGuide): jede Zeile lesbar,
-- Stufen, Wiederkehr paarweise oder gar nicht, Lagen in 0..100, keine Texte.
print("")
print("== Seltene Gegner")
do
    local R = WeintCodex.RareData
    Check(R ~= nil, "data/rares.lua geladen")
    Check(WeintCodex.Sources.IsValid(R.SOURCE) and R.SOURCE.kind == "community", "Seltene Gegner: Herkunft community")
    Check(WeintCodex.Sources.IsValid(R.RESPAWN_SOURCE) and R.RESPAWN_SOURCE.kind == "classic", "Wiederkehr: Herkunft classic")
    local n, bad, located = 0, 0, 0
    for id, raw in pairs(R.RAW) do
        n = n + 1
        local name, lv1, lv2, flags, rs1, rs2, pos = raw:match("^([^|]+)|([%d%-]+)|([%d%-]+)|([%a%-]+)|([%d%-]+)|([%d%-]+)|(.*)$")
        -- 1.1.46.0: "-|-" = Stufe unbekannt (Totenkopf), nie nur eine Seite.
        local noLevel = lv1 == "-" and lv2 == "-"
        if not (type(id) == "number" and id > 0 and name and (noLevel or (tonumber(lv1) and tonumber(lv2) and tonumber(lv1) <= tonumber(lv2)))) then
            bad = bad + 1
        elseif (rs1 == "-") ~= (rs2 == "-") then
            bad = bad + 1
        else
            if pos ~= "" then located = located + 1 end
            for m, x, y in pos:gmatch("(%d+),([%d%.]+),([%d%.]+)") do
                if tonumber(x) > 100 or tonumber(y) > 100 or tonumber(m) < 1 then bad = bad + 1 end
            end
            if #name > 60 then bad = bad + 1 end
        end
    end
    Check(n >= 400 and bad == 0, "Seltene Gegner: " .. n .. " Zeilen, " .. bad .. " Fehler")
    Check(located >= 350, "Seltene Gegner mit Lage (" .. located .. ")")
    print("  --    " .. n .. " seltene Gegner, " .. located .. " mit Lage")
end

--------------------------------------------------

print("")
-- Reisedaten: Menethil <-> Auberdine faehrt auf Forever nur im Dreieck
-- ueber Suederstade (Linie 11167), die alte Direktfahrt 295 nicht mehr.
do
    local r = WeintCodex.TravelData and WeintCodex.TravelData.routes
    Check(r and r[295] == nil, "Reisedaten: alte Direktfahrt Menethil-Auberdine (295) entfernt")
    local tri = r and r[11167]
    Check(tri and tri[4][1] == 9 and tri[4][4] == 17 and tri[4][7] == 10,
        "Reisedaten: Dreieck Menethil -> Suederstade -> Auberdine (11167) vorhanden")
end

-- Jeder Ton fuer "Raus da!": eine Ogg-Datei mit nur einer Tonspur. Eine
-- Videospur (das Titelbild einer mp3, als Theora mitgeschrieben) laesst
-- das Spiel die Datei stumm abspielen - so ging 1.10.2.0 hinaus.
do
    local FA = WeintCodex.UIFireAlarm
    local files = 0
    for key, s in pairs(FA and FA.SOUNDS or {}) do
        if s.file then
            files = files + 1
            local f = io.open(ROOT .. "/media/sounds/" .. s.file, "rb")
            local data = f and f:read("*a")
            if f then f:close() end
            Check(data and data:sub(1, 4) == "OggS", "Ton " .. key .. ": Datei " .. s.file .. " fehlt oder ist kein Ogg")
            Check(data and not data:find("\128theora", 1, true) and data:find("\1vorbis", 1, true),
                "Ton " .. key .. ": nur eine Vorbis-Tonspur, kein Video (" .. s.file .. ")")
        end
    end
    Check(files >= 14, "Raus da!: alle mitgelieferten Toene geprueft (" .. files .. ")")
end

-- 1.10.10.0: jede NPC-Nummer zeigt auf einen Boss des Kompendiums, jede
-- Nummer und jeder Boss hoechstens einmal.
do
    local known = {}
    for _, list in ipairs({ WeintCodex_Dungeons or {}, WeintCodex_ClassicDungeons or {} }) do
        for _, d in ipairs(list) do
            for _, b in ipairs(d.bosses or {}) do known[d.id .. "/" .. b.id] = b.name end
        end
    end
    local n, bad, twice, seenB = 0, {}, {}, {}
    for npc, e in pairs(WeintCodex.BossNpcs or {}) do
        n = n + 1
        local k = tostring(e[1]) .. "/" .. tostring(e[2])
        if known[k] ~= e[4] then bad[#bad + 1] = npc .. "=" .. k end
        if seenB[k] then twice[#twice + 1] = k end
        seenB[k] = true
    end
    Check(n >= 150, "Bossnummern: " .. n .. " Bosse mit NPC-Nummer")
    Check(#bad == 0, "Bossnummern zeigen auf Bosse des Kompendiums" .. (#bad > 0 and (": " .. table.concat(bad, ", ")) or ""))
    Check(#twice == 0, "Bossnummern: jeder Boss einmal" .. (#twice > 0 and (": " .. table.concat(twice, ", ")) or ""))
    -- 1.0.8.0: weitere Gegner eines Kampfes zeigen auf einen Boss des
    -- Kompendiums und nie auf eine Nummer, die schon ein Boss traegt.
    local pbad = {}
    for npc, e in pairs(WeintCodex.BossNpcParts or {}) do
        if known[tostring(e[1]) .. "/" .. tostring(e[2])] == nil or (WeintCodex.BossNpcs or {})[npc] then pbad[#pbad + 1] = npc end
    end
    Check(#pbad == 0, "Teile von Kaempfen zeigen auf Bosse des Kompendiums" .. (#pbad > 0 and (": " .. table.concat(pbad, ", ")) or ""))
end

-- 1.10.14.0: gesprochene Zaehlung 1..5, je eine Ogg mit nur einer Tonspur.
for n = 1, 5 do
    local f = io.open(ROOT .. "/media/sounds/count_" .. n .. ".ogg", "rb")
    local data = f and f:read("*a")
    if f then f:close() end
    Check(data and data:sub(1, 4) == "OggS" and not data:find("\128theora", 1, true), "Zaehlung: count_" .. n .. ".ogg vorhanden, nur Ton")
end

-- Questhilfe (1.0.5.24): Dun Morogh (Gebiet 1) kam als CBOR-Liste und fiel
-- beim Import weg - Sten Stoutarm muss auf der Karte 1426 stehen.
do
    local f = io.open(ROOT .. "/data/questdb.lua", "r")
    local data = f and f:read("*a") or ""
    if f then f:close() end
    Check(data:find('[658] = "Sten Stoutarm\\t1426:', 1, true) ~= nil, "Questhilfe: Questgeber in Dun Morogh vorhanden")
end

if failures == 0 then
    print("BESTANDEN")
    os.exit(0)
end

print(failures .. " Pruefung(en) fehlgeschlagen.")
os.exit(1)
