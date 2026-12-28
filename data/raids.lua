--------------------------------------------------
-- WeintCodex :: Schlachtzüge von Forever
--
-- DIESE TABELLE WAR ABSICHTLICH LEER. SIE IST ES NICHT MEHR, UND DAS
-- IST KEIN BRUCH DER REGEL, SONDERN IHR ERGEBNIS.
--
-- Die Regel lautete nie "hier darf nichts stehen", sondern: es darf
-- nichts dastehen, dessen Herkunft sich nicht benennen lässt. Genau
-- deshalb durften die Listen aus Mists of Pandaria nicht hierher -
-- sie hätten über Forever nichts ausgesagt.
--
-- Seit dem Beta-Start am 17.09.2026 liegen die Encounter-Listen für
-- zwei der drei Schlachtzüge im Client (Build 1.60.1.69876). Das ist
-- eine Forever-Quelle, benennbar und nachprüfbar - aber es ist NICHT
-- dasselbe wie eine veröffentlichte Liste. Datamining ändert sich von
-- Build zu Build, und Blizzard hat weder Namen noch Reihenfolge
-- bestätigt.
--
-- Das Addon führt diesen Unterschied deshalb im Bestand mit, statt
-- ihn zu verschweigen:
--
--   `bossSource = nil`   keine Liste. Die Oberfläche sagt "noch nicht
--                        bekannt" - wie bisher.
--   `bossSource.kind`    "beta"      aus dem Beta-Client, vorläufig.
--                        "community" seit 10.12.2026: im Live-Client
--                                    von Spielern gesammelt.
--                        "release"   von Blizzard bestätigt.
--
-- Eine vorläufige Liste wird überall als vorläufig ausgewiesen. Sie
-- zu zeigen und dabei so zu tun, als stünde sie fest, wäre genau der
-- Fehler, den die leere Tabelle vermeiden sollte.
--
-- WER EINE LISTE EINTRÄGT, TRÄGT IHRE HERKUNFT MIT EIN. Eine
-- Bossliste ohne `bossSource` lässt `.github/tests/data_test.lua`
-- durchfallen - eine unbelegte Liste ist der eine Zustand, den es
-- hier nie geben soll.
--
--   bosses = {
--       { id = "...", name = "...", order = 1 },
--       ...
--   }
--
--   `id`    stabiler Schlüssel (Fortschritt, Notizen hängen daran)
--   `name`  Anzeigename
--   `order` Pullreihenfolge
--
-- ZU DEN NAMEN: sie bleiben englisch. Forever hat keine deutsche
-- Lokalisierung veröffentlicht; ein selbst übersetzter Bossname
-- stünde später anders im Client als hier, und die Zuordnung der
-- Bossnotizen des Bots liefe daneben.
--
-- `journalId` bleibt weiterhin nil: welche Encounter-Journal-
-- Kennungen Forever vergibt, ist unbekannt, und eine geratene Kennung
-- liest sich im Code wie eine belegte.
--------------------------------------------------

-- DIE EINE HERKUNFTSANGABE, AUF DIE BEIDE LISTEN ZEIGEN.
-- Seit 5.2.0.0 steht sie nicht mehr hier, sondern in
-- data/sources.lua: die Dungeons brauchen dieselbe Angabe, und
-- zweimal dasselbe halb gepflegt ist der Zustand, den diese
-- Umstellung abschafft. Der Bezug bleibt derselbe Build - das
-- spaetere Client-Update 1.60.1.69913 hat an den Encounterdaten
-- nichts geaendert, und eine hochgezaehlte Buildnummer waere eine
-- Pruefung, die nie stattgefunden hat.
local LIVE = WeintCodex.Sources.LIVE_RAIDS

-- UPDATE 10.12.2026: Die Schlachtzuege sind seit dem 09.12.2026 offen.
-- Namen, Encounter- und NPC-Nummern stammen jetzt aus dem Live-Client
-- (gelesen von Naowh Forever 1.9.4, RaidTools/Data/Raids.lua, MIT, und
-- DBM-Raids-Vanilla r839, nur Nummern) - Herkunft `community`.
-- Vier Kaempfe heissen live anders als im Beta-Client: `was` haelt den
-- alten Namen (die Kennung `id` bleibt, an ihr haengen Fortschritt und
-- die Bossnotizen des Bots). `encounter = nil`: die Nummer ist noch von
-- niemandem gemessen - nie geraten.
-- `abilities`: Zaubernummern der Faehigkeiten (Naowh RaidTools). Seit
-- 1.1.8.0 (Update_11_12) aus Naowh Forever 1.9.7: die Listen sind dort neu
-- gefasst (jetzt auch Barrow Deeps, Bandalar, Council of Thorns, Time-Lost
-- Battalion) und stimmen mit den Bossdateien von BigWigs_Forever 12.1.2 und
-- DBM-Raids-Forever r840 ueberein (nur Nummern verglichen). Uebernommen wie
-- dort, auch wo Naowh alte Nummern gestrichen hat. Ohne Liste bleiben
-- Del'lynar Songwood, Ravus and Darlissa, Sonya Darkhallow - niemand fuehrt
-- eine. Namen und Texte liefert der Client.
-- 1.1.18.0 (Update_16_12): Naowh Forever 2.2.0 fuehrt jetzt auch diese drei
-- (Raids.lua, MIT); die Nummern stehen ebenso in den Bossdateien von
-- BigWigs_Forever 12.1.12 (nur Nummern verglichen). Uebernommen wie dort.
-- UMBRINOTH (1.1.18.0): der neunte Kampf der Barrow Deeps, ein optionaler
-- Boss. Drei Sammlungen nennen ihn uebereinstimmend - BigWigs_Forever 12.1.12
-- (TheBarrowDeeps/Umbrinoth.lua: NPC 259913, Encounter 3488, Faehigkeiten
-- 1295903, 1296016, 1295719, 1295984 - nur Nummern), ForeverDungeonJournal
-- 3.0.11 (Systems/Raids.lua: OPTIONAL_BOSS, Data/Bosses.lua 259913) und
-- DungeonNav 2.8.0 (Encounter 3488, nur zum Gegenlesen - ohne Lizenz, nichts
-- daraus uebernommen). `optional = true` und KEIN `order`: einen Platz in der
-- Pullreihenfolge nennt keiner, und "9/9" waere eine erfundene Zahl. Die
-- Seite zaehlt ihn neben den acht ("8 + 1 optional", RaidData.CountBosses).
-- 1.1.11.3 (Update_12_12): Naowh Forever 2.0.1 fuehrt in Raids.lua nur noch
-- die Faehigkeiten, auf die die Bossdateien von BigWigs_Forever eine Leiste
-- oder Meldung haben - eine Auswahl, keine Streichung. Darum hier die
-- Vereinigung: was 1.9.7 aus dem Dungeon Journal hatte, bleibt; neu sind
-- Priestess 1293989, Council 1281765/1280472/1289141/1289238, Wild King
-- 1269868, Nythus 1296416/1315237/1271000, Onyxia 22686/1297517/1297589.
-- 1.1.13.0 (Update_13_12): Naowh Forever 2.1.1 nennt bei Onyxia dazu
-- 1298428 (Druckwelle der Hortwachen) und 1298437 (Waffe entzuenden) - beide
-- auch in BigWigs_Forever (OnyxiasLair/Onyxia.lua, nur Nummern verglichen).
-- 1.1.16.0 (Update_14_12): OneForAll 6.16.0 fuehrt neu Data/BossAbilities.lua
-- (Zaubernummern aus ForeverDungeons von rakfunk_, MIT, die Namen dort im
-- Forever-Client 1.60.1.71346 geprueft; GPL-3.0, nur Nummern). Wieder die
-- Vereinigung: 42 Nummern bei 13 Bossen neu (u. a. Kathris +8, Elder Minderel
-- +7). Weggelassen sind vier, die bei demselben Boss denselben Namen tragen
-- wie eine schon gefuehrte Nummer (Snowlder Toss 1302766, Debilitate 1288447,
-- Haunt 1269554, Freezing Arrow 1288847) - Zauber und Wirkung, sonst stuende
-- die Faehigkeit doppelt in der Liste der Bossseite.
-- 1.1.25.0 (Update_18_12): Naowh Forever 2.4.0 (Raids.lua) nennt neu
-- Sonya 1292832 (Assimilate, auch in BigWigs_Forever 12.1.12) und Umbrinoth
-- 1295983 (Cave In, auch in BigWigs_Forever 12.1.16) - nur Nummern.
-- 1.1.35.0 (Update_23_12): BigWigs_Forever 12.1.17 nennt neu Del'lynar 1295636,
-- Umbrinoth 1295981/1296425/1308537 und Wildniskoenig 1269767/1327369, dazu
-- Berserker 26662 bei Stillwind, Sonya und Umbrinoth - nur Nummern.
-- NAMEN UND REIHENFOLGE (1.1.35.0, Update_23_12): `name` ist der deutsche
-- Name aus den Datentabellen des Live-Clients (DungeonEncounter und Map,
-- Build 1.60.1.71619, deDE, gelesen ueber wago.tools - Fakten), `en` der
-- englische. BigWigs_Forever 12.1.17 nennt dieselben. `order` folgt dem
-- OrderIndex derselben Tabelle; bis 1.1.34.0 stand hier die Reihenfolge des
-- Beta-Clients, sie stimmte ab Platz 2 nicht mehr. In dieser Reihenfolge
-- duerfte das Spiel auch die Bosse einer gespeicherten ID fuehren; Codex
-- ordnet sie trotzdem ueber den Namen zu (modules/encounter_tracking.lua).
-- Ravus und Darlissa heisst im Client "Qual der Sayaad" ("Torment of the
-- Sayaad"); `alt` haelt den Namen, den die Sammlungen fuehren.

-- EINGAENGE (1.1.4.0, Wunsch: "Anzeige der jeweiligen Eingaenge der
-- Schlachtzuege", gruenes Symbol auf der Weltkarte, ui/mapentrances.lua).
-- `entrances` je Schlachtzug, Lage wie J.ENTRANCES (Karte + Anteil 0..1),
-- `community` - der Tooltip sagt "von Spielern gesammelt":
--   onyxias_hort   Duestermarschen 52.6, 76.8 - Dungeon Journal 3.0.5
--                  (Systems/Raids.lua), MapUtils 1.10.26 (pins.lua) und
--                  OneForAll 6.13.0 (DungeonData.lua, dort "coordsUnverified")
--                  nennen dieselbe Stelle; es ist die aus Classic.
--   barrow_deeps,  Mount Hyjal (2482) - NUR Dungeon Journal 3.0.5 nennt eine
--   hyjal_summit   Lage (70, 62 und 85, 33 - runde Werte, eher ungefaehr);
--                  OneForAll 6.13.0 bestaetigt nur die Zone. Update_11_12
--                  (11.12.2026): MapUtils 1.10.33 (pins.lua) nennt Barrow
--                  Deeps an derselben Stelle (70, 62 - vielleicht
--                  abgeschrieben, also keine echte Bestaetigung), Hyjal aber
--                  bei 89, 32 statt 85, 33. Zwei Sammlungen, zwei Stellen -
--                  ohne dritte Quelle oder Messung im Spiel bleibt die alte;
--                  der Unterschied ist klein (wenige Prozent der Karte). Wer
--                  im Spiel eine genauere abliest, ersetzt sie hier.

WeintCodex_Raids = {

    {
        id       = "barrow_deeps",
        lootKey  = "BarrowDeepsRaid",   -- Bereich in data/loot.lua (1.1.2.0)
        name     = "Die Tiefengrabhügel",
        en       = "Barrow Deeps",
        size     = 10,
        release  = "Erscheinungsinhalt",
        opensAt  = "09.12.2026",
        instance = 3052,
        journalId = nil,
        entrances = { { map = 2482, x = 0.700, y = 0.620 } },   -- Mount Hyjal, Herkunft s. EINGAENGE oben
        bossSource = LIVE,
        bosses   = {
            { id = "deepscar_matriarch", name = "Frostheuler", en = "Chillhowl", was = "Deepscar Matriarch", order = 1, npc = 259867, encounter = 3491,
                abilities = { 1302623, 1302987, 1302770, 1304936, 1302882, 1311628, 1305338, 1302609 } },
            { id = "well_of_sorrow", name = "Brunnen des Kummers", en = "Well of Sorrow", order = 2, npc = 259866, encounter = 3483,
                abilities = { 1293569, 1311134, 1293599, 1293400, 1311670, 1293604, 1335469 } },
            { id = "amethrax", name = "Amethrax", order = 3, npc = 259907, encounter = 3484,
                abilities = { 1305867, 1322304, 1304518, 1305127, 1306262 } },
            { id = "khalith_dreadspinner", name = "Khalith die Schreckensspinnerin", en = "Khalith the Dreadspinner", order = 4, npc = 259902, encounter = 3489,
                abilities = { 1308207, 1292327, 1292328, 1308194, 1311115 } },
            { id = "elder_tangleclaw", name = "Ältester Tangleclaw", en = "Elder Tangleclaw", order = 5, npc = 259904, encounter = 3486,
                abilities = { 1302131, 1298801, 1298962, 1299020, 1298920, 1301177, 1302496, 1299004 } },
            { id = "ravus_and_darlissa", name = "Qual der Sayaad", en = "Torment of the Sayaad", alt = "Ravus and Darlissa", order = 6, npc = 259905, encounter = 3485,
                abilities = { 1293180, 1292397, 1292375, 1292412, 1292465, 1309016 } },
            { id = "dellynar_songwood", name = "Del'lynar Sangholz", en = "Del'lynar Songwood", order = 7, npc = 259911, encounter = 3487,
                abilities = { 1295752, 1296873, 1297898, 1295636, 1297905, 1297966, 1297971 } },
            { id = "sonya_darkhallow", name = "Sonya Darkhallow", order = 8, npc = 259912, encounter = 3490,
                abilities = { 1292753, 1292396, 1292989, 1305053, 1308908, 1292836, 1292832, 26662, 1292387, 1293002, 1295482, 1305343 } },
            -- 1.1.18.0: optionaler Boss, ohne Platz in der Reihenfolge (siehe oben).
            { id = "umbrinoth", name = "Umbrinoth", optional = true, npc = 259913, encounter = 3488,
                abilities = { 1295903, 1296016, 1295719, 1295984, 1295983, 1295981, 1296425, 1308537, 26662, 1295704, 1295767 } },
        },
    },

    {
        id       = "hyjal_summit",
        lootKey  = "MountHyjal",   -- Bereich in data/loot.lua (1.1.2.0)
        name     = "Hyjalgipfel",
        en       = "Hyjal Summit",
        size     = 20,
        release  = "Erscheinungsinhalt",
        opensAt  = "09.12.2026",
        instance = 2981,
        journalId = nil,
        entrances = { { map = 2482, x = 0.850, y = 0.330 } },   -- Mount Hyjal
        bossSource = LIVE,
        bosses   = {
            { id = "bandalar", name = "Bandalar, Hüter des Gipfels", en = "Bandalar, Summit Guardian", alt = "Bandalar", order = 1, npc = 249790, encounter = 3337,
                abilities = { 1250494, 1250316, 1250381, 1250387, 1330887 } },
            { id = "old_gloomlurker", name = "Alter Finsterlauerer", en = "Old Gloomlurker", order = 2, npc = 250070, encounter = 3338,
                abilities = { 1271848, 1315307, 1306438, 1289927 } },
            -- drei Gegner, kein Hauptgegner: `parts` (1.1.11.3, BigWigs_Forever
            -- 12.1.4 RegisterEnableMob: Vaelorian, Basaltus, Astraea; nur Nummern)
            { id = "time_lost_battalion", name = "Zeitverlorenes Bataillon", en = "Time-Lost Battalion", order = 3, encounter = 3339, parts = { 250081, 250080, 261790 },
                abilities = { 1290729, 1291019, 1291080, 1291107, 1291148, 1290793, 1294592, 1313148, 1313152 } },
            { id = "sylvesteris_dusksong", name = "Sylvestris und Sturmgeist", en = "Sylvestris and Stormwraith", alt = "Sylvestris Dusksong", was = "Sylvesteris Dusksong", order = 4, npc = 257638, encounter = 3340,
                abilities = { 1272771, 1272758, 1272959, 1272973, 1272982, 1272606, 1272794, 1272941 } },
            { id = "anara_chillwind", name = "Priesterin der Finsternis", en = "Priestess of the Eclipse", was = "Anara Chillwind", order = 5, npc = 249787, encounter = 3341,
                abilities = { 1271351, 1270650, 1286114, 1271632, 1288388, 1271352, 1270651, 1293989, 1270830, 1271008, 1271047, 1271100, 1294928 } },
            { id = "elder_minderel", name = "Die Wiederherstellung von Ala'ro", en = "The Restoration of Ala'ro", was = "Elder Minderel", order = 6, npc = 253861, encounter = 3342,
                abilities = { 1288490, 1306794, 1307882, 1293889, 1289916, 1288561, 1286043, 1288548, 1288558, 1288559, 1288560, 1289941, 1307848, 1331079 } },
            { id = "tracker_stillwind", name = "Fährtenleser Stillwind", en = "Tracker Stillwind", order = 7, npc = 250074, encounter = 3343,
                abilities = { 1287976, 1288972, 1288961, 1288850, 1285990, 1288908, 1289375, 1294269, 1294270, 1294273, 1294274, 26662 } },
            { id = "ancient_of_decay", name = "Urtum des Verfalls", en = "Ancient of Decay", order = 8, npc = 250076, encounter = 3344,
                abilities = { 1258572, 1258747, 1258974, 1258277 } },
            { id = "gharalis_the_abyssal", name = "Gharalis der Abgründige", en = "Gharalis the Abyssal", order = 9, npc = 250075, encounter = 3345,
                abilities = { 1263726, 1263086, 1298627, 1263129 } },
            { id = "kathris_the_haunted", name = "Kathris die Verwunschene", en = "Kathris the Haunted", order = 10, npc = 250077, encounter = 3346,
                abilities = { 1269404, 1269546, 1269872, 1270498, 1269555, 1270187, 1286301, 1287735, 1289433, 1289434, 1289435, 1294620 } },
            { id = "council_of_thorns", name = "Rat der Dornen", en = "Council of Thorns", order = 11, npc = 250082, encounter = 3347,
                abilities = { 1289129, 1289133, 1280634, 1289145, 1289136, 1289137, 1289128, 1281765, 1280472, 1289141, 1289238, 1289127, 1289132, 1289134, 1289138 } },
            { id = "nythus_the_dreambound", name = "Nythus der Traumgebundene", en = "Nythus the Dreambound", order = 12, npc = 250078, encounter = 3348,
                abilities = { 1270643, 1270648, 1319611, 1296416, 1315237, 1271000, 1270257, 1271091 } },
            { id = "the_wild_king", name = "Der Wildniskönig", en = "The Wild King", order = 13, npc = 250079, encounter = 3349,
                abilities = { 1269047, 1269150, 1269532, 1269585, 1269603, 1294510, 1298874, 1269868, 1269767, 1327369, 1268774, 1268815, 1268826, 1269045, 1269048, 1269624, 1269904, 1270178 } },
        },
    },

    {
        -- ONYXIAS HORT war leer, solange keine Quelle eine Liste fuehrte
        -- ("weiss man doch" ist keine). Seit dem Start fuehrt der
        -- Live-Client den Kampf: Encounter 1084, NPC 10184.
        id       = "onyxias_hort",
        lootKey  = "OnyxiasLairNew",   -- Bereich in data/loot.lua (1.1.2.0)
        name     = "Onyxias Hort",
        size     = 40,
        release  = "Erscheinungsinhalt",
        opensAt  = "09.12.2026",
        instance = 249,
        journalId = nil,
        entrances = { { map = 1445, x = 0.526, y = 0.768 } },   -- Düstermarschen
        bossSource = LIVE,
        bosses   = {
            { id = "onyxia", name = "Onyxia", order = 1, npc = 10184, encounter = 1084,
                abilities = { 15847, 17086, 18392, 18435, 18500, 19633, 19983, 20019, 20279, 22191, 22686, 1297517, 1297589, 1298428, 1298437, 26662 } },
        },
    },

}

--------------------------------------------------
-- Zugriff
--------------------------------------------------
-- Absichtlich Funktionen statt direkter Tabellenzugriffe: sie sind die
-- eine Stelle, an der "leer" von "unbekannt" - und inzwischen auch
-- "vorläufig" von "bestätigt" - unterschieden wird. Wer `#raid.bosses`
-- selbst zählt, bekommt 8 und weiss nicht, wie fest die 8 steht.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.RaidData = {}

function WeintCodex.RaidData.All()
    return WeintCodex_Raids
end

function WeintCodex.RaidData.Get(raidId)
    for _, raid in ipairs(WeintCodex_Raids) do
        if raid.id == raidId then return raid end
    end
    return nil
end

-- 1.1.35.0: heisst dieser Schlachtzug oder Boss so? Vergleicht alle Namen
-- (deutsch, englisch, Sammlungen, Beta) ohne Artikel, Leerraum und
-- Satzzeichen - der Client nennt seine Sprache, Beute und Bot die englische.
function WeintCodex.RaidData.IsNamed(entry, text)
    local Norm = WeintCodex.BossID and WeintCodex.BossID.Norm
    local n = Norm and Norm(text)
    if not n or type(entry) ~= "table" then return false end
    return n == Norm(entry.name) or n == Norm(entry.en) or n == Norm(entry.alt) or n == Norm(entry.was)
end

-- Schlachtzug zu dem, was der Client meldet: erst die Instanznummer, dann
-- der Name. nil, wenn keiner passt - nie geraten.
function WeintCodex.RaidData.Find(instanceId, name)
    if type(instanceId) == "number" and instanceId > 0 then
        for _, raid in ipairs(WeintCodex_Raids) do
            if raid.instance == instanceId then return raid end
        end
    end
    for _, raid in ipairs(WeintCodex_Raids) do
        if WeintCodex.RaidData.IsNamed(raid, name) then return raid end
    end
    return nil
end

-- Boss ueber die Encounter-Nummer, sonst den Namen: Boss, Schlachtzug.
function WeintCodex.RaidData.FindBoss(encounterId, name, only)
    for _, raid in ipairs(only and { only } or WeintCodex_Raids) do
        for _, b in ipairs(raid.bosses or {}) do
            if type(encounterId) == "number" and b.encounter == encounterId then return b, raid end
        end
    end
    for _, raid in ipairs(only and { only } or WeintCodex_Raids) do
        for _, b in ipairs(raid.bosses or {}) do
            if WeintCodex.RaidData.IsNamed(b, name) then return b, raid end
        end
    end
    return nil
end

-- Kennt das Addon die Bosse dieses Schlachtzugs? `false` heisst "noch
-- nicht veröffentlicht" und darf nirgends als "hat keine Bosse"
-- gelesen werden.
-- 1.1.2.0: Zaubernummern der Faehigkeiten eines Raidbosses (nil: keine
-- gesammelt - nicht "hat keine").
function WeintCodex.RaidData.Abilities(raidId, bossId)
    local raid = WeintCodex.RaidData.Get(raidId)
    for _, b in ipairs(raid and raid.bosses or {}) do
        if b.id == bossId then return type(b.abilities) == "table" and b.abilities or nil end
    end
    return nil
end

-- 1.1.18.0: Pflichtbosse und optionale getrennt gezaehlt. Ein optionaler
-- Boss traegt kein `order` - "x/9" ueber acht Pflichtkaempfen und einem
-- optionalen ohne Platz waere eine Zahl, die niemand kennt.
function WeintCodex.RaidData.CountBosses(raid)
    local main, optional = 0, 0
    for _, b in ipairs(type(raid) == "table" and raid.bosses or {}) do
        if b.optional then optional = optional + 1 else main = main + 1 end
    end
    return main, optional
end

-- "8" oder "8 + 1 optional".
function WeintCodex.RaidData.CountText(raid)
    local main, optional = WeintCodex.RaidData.CountBosses(raid)
    if optional > 0 then return main .. " + " .. optional .. " optional" end
    return tostring(main)
end

function WeintCodex.RaidData.HasBosses(raid)
    return type(raid) == "table"
        and type(raid.bosses) == "table"
        and #raid.bosses > 0
end

-- Woher die Bossliste dieses Schlachtzugs stammt. `nil`, wenn es
-- keine gibt.
function WeintCodex.RaidData.BossSource(raid)
    if not WeintCodex.RaidData.HasBosses(raid) then return nil end
    return raid.bossSource
end

-- Steht die Liste fest? Alles ausser einer ausdrücklich als
-- "release" gekennzeichneten Quelle gilt als vorläufig - im Zweifel
-- also NICHT bestätigt. Das ist die Richtung, in die ein Irrtum
-- harmlos ist.
function WeintCodex.RaidData.BossesConfirmed(raid)
    local source = WeintCodex.RaidData.BossSource(raid)
    return source ~= nil and source.kind == "release"
end

-- Die Herkunft als Anzeigetext, oder nil. Die Oberfläche hängt ihn
-- an jede vorläufige Liste - eine vorläufige Liste ohne diesen
-- Zusatz wäre eine Behauptung.
-- Seit 5.2.0.0 rechnet WeintCodex.Sources den Text aus - dieselbe
-- Stelle, die auch die Dungeons benutzen. Vorher stand die Formel
-- hier und dort dieselbe Formel noch einmal.
function WeintCodex.RaidData.BossSourceLabel(raid)
    return WeintCodex.Sources.Label(WeintCodex.RaidData.BossSource(raid))
end

-- Wie viele Bosse insgesamt bekannt sind. `nil` (nicht 0), solange
-- kein einziger Schlachtzug eine Liste hat - sonst stünde im Tooltip
-- eine gemessene Null, wo nichts gemessen wurde.
function WeintCodex.RaidData.KnownBossCount()
    local total = 0
    for _, raid in ipairs(WeintCodex_Raids) do
        total = total + #(raid.bosses or {})
    end
    if total == 0 then return nil end
    return total
end

-- Der Zustand des gesamten Bestands, für Übersicht und Diagnose:
--
--   "none"        keine einzige Liste
--   "provisional" mindestens eine Liste, keine davon bestätigt
--   "partial"     bestätigte und vorläufige Listen nebeneinander
--   "confirmed"   jede vorhandene Liste ist bestätigt
--
-- Vier Zustände statt zwei, weil ein "Bosslisten hinterlegt" über
-- einem Bestand aus dem Beta-Client mehr verspricht, als der Bestand
-- hält.
function WeintCodex.RaidData.BossListState()
    local any, confirmed, provisional = false, 0, 0
    for _, raid in ipairs(WeintCodex_Raids) do
        if WeintCodex.RaidData.HasBosses(raid) then
            any = true
            if WeintCodex.RaidData.BossesConfirmed(raid) then
                confirmed = confirmed + 1
            else
                provisional = provisional + 1
            end
        end
    end
    if not any then return "none" end
    if provisional == 0 then return "confirmed" end
    if confirmed == 0 then return "provisional" end
    return "partial"
end
