--------------------------------------------------
-- WeintCodex :: Zeiten der Raidbosse aus dem Live-Spiel (1.1.2.0)
--------------------------------------------------
-- Wunsch (10.12.2026, Update_10_12): "IDs und Zeiten uebernehmen". Von Hand
-- uebertragen - es sind vier Kaempfe, ein Parser fuer die Bossdateien waere
-- unzuverlaessiger als das Abschreiben. NUR ZAHLEN: Zauber- und
-- Encounter-Nummern, Sekunden. Kein Code, kein Text, kein Ton.
--
-- Herkunft (nur fuer Betreuer, nie im Spiel genannt): DBM-Raids-Vanilla r839
-- (All Rights Reserved - deshalb nur Zahlen), Dateien
-- BarrowDeeps/Chillhowl.lua, BarrowDeeps/WellofSorrow.lua,
-- HyjalSummit/AncientofDecay.lua - dort "Forever, aus 3 Pulls" gemessen.
-- Seit 1.1.16.0 dazu Khalith aus BigWigs_Forever 12.1.6 (ebenfalls nur
-- Zahlen, siehe dort). Seit 1.1.17.0 (Update_15_12) aus DBM-Raids-Forever
-- r844 dazu Amethrax, Elder Tangleclaw und Khalith/Broodweaver Arrax; die
-- feste Folge von Merciless Flood ist dort widerrufen (siehe dort).
-- Seit 1.1.18.0 (Update_16_12) aus BigWigs_Forever 12.1.12 dazu Ravus and
-- Darlissa und der optionale Umbrinoth. Sonya Darkhallow und Del'lynar
-- Songwood laufen dort in Phasen bzw. Zyklen - als einfache Uhr nicht
-- abbildbar, darum nicht uebernommen.
-- Seit 1.1.25.0 (Update_18_12) BigWigs_Forever 12.1.16 und DBM-Raids-Forever
-- r845 nachgezogen (kleine Verschiebungen) und dazu Bandalar und Old
-- Gloomlurker aus DBM r845 (nur, was den Aufzeichnungen fehlt). Priestess of
-- the Eclipse laeuft dort in Phasen, Sylvestris nach Wirkende - nicht
-- uebernommen. Die neuen DBM-Module fuer Del'lynar, Sonya und Umbrinoth sind
-- noch leer.
-- Seit 1.1.35.0 (Update_23_12) BigWigs_Forever 12.1.17 und DBM-Raids-Forever
-- r846: Del'lynar (3 Pulls) und Sonya (4 Pulls) sind jetzt gemessen, dazu
-- kleine Verschiebungen bei Ravus und Darlissa und Umbrinoth, vom Rat der
-- Dornen Hurrikan, Machtvolles Bruellen und Baerengestalt (feste Uhr) und das
-- Ende der Zeit (Berserker, 26662), wo beide Sammlungen dieselbe Zeit nennen
-- oder nur eine misst. Brunnen des Kummers: dort steht es einmal nach 240 s,
-- einmal nach 300 s - ein Widerspruch, also keine Leiste.
-- Seit 1.1.39.0 (Update_28_12) BigWigs_Forever 12.1.20: Rat der Dornen
-- (Hurrikan 0,3-0,4 s frueher, neu Rindenhaut und Insektenschwarm) und die
-- untere Grenze des Inexorable Advance. Dort laufen Del'lynars Advance und
-- Sonyas Avatar jetzt unter anderen Zaubernummern (1296945, 1295565) - gleicher
-- Name, aber ohne richtiges Symbol; hier bleiben die bisherigen. Kathris,
-- Nythus, Gharalis und Stillwind nennt es als "fruehestens": dort gelten die
-- je rund 29 Kampfaufzeichnungen weiter, die genauer sind.
-- Seit 1.1.46.0 (Update_29_12) DBM-Raids-Forever r847: Tiger's Fury beim Rat
-- der Dornen (Wutanfall, entfernbar) und Mehrfachschuss von Stillwind (im
-- Wechsel 20,6 und 71 s). Del'lynars Advance stand unter zwei Nummern und damit
-- als zwei Leisten da: `same` nennt die zweite, sie faellt aus der Messung.
-- Seit 1.1.53.0 (Update_01_01) BigWigs_Forever 12.1.21: Fenster statt fester
-- Zeiten bei Summon Totem (erstes ab 8,1 s), Passion Nova (je Wirkender) und
-- Marks of the Legion, Summon Tears ab 39,3 s. DBM r848: keine Zahl geaendert.
-- Art `community` ("von Spielern gesammelt").
--
-- NICHT uebernommen:
--   * Onyxia: die Zeiten der Vorlage gelten nur, wo das Spiel das Kampflog
--     herausgibt (Classic); auf Forever nutzt sie sie selbst nicht. Ohne
--     Messung keine Leiste.
--   * Die elf uebrigen Kaempfe in Hyjal und vier in Barrow Deeps: dort hat
--     niemand Zeiten von Hand gemessen (Stand 1.1.2.0; Khalith seit 1.1.16.0,
--     Amethrax und Elder Tangleclaw seit 1.1.17.0). Gemessene Zeiten aus
--     Kampfaufzeichnungen (data/boss_timers_logs.lua) und eigene Messung
--     (SavedData.bossLearn) fuellen sie.
--
-- Form wie data/boss_timers_classic.lua, dazu:
--   { Zauber, erst_frueh, erst_spaet, wieder_frueh, wieder_spaet, 100, sync = ... }
--   { Zauber, "after", Ausloeser, frueh, spaet }   nur nach dem Ausloeser
--   { Zauber, "seq", { t1, t2, ... }, Breite }     feste Zeitpunkte ab Pull
--   after = { Ausloeser, frueh, spaet }            zusaetzlich nach dem Ausloeser
--   gaps = { { frueh, spaet }, ... }               Abstaende im Wechsel (1.1.35.0)
--   same = Zauber     dieselbe Faehigkeit unter zweiter Nummer (nicht doppelt zeigen)
--   phase = n         beim "after": nur nach dem n-ten Einsatz dieses Wechsels
--   sync = "channel"  nur ein Kanalisieren des Bosses gilt als dieser Zauber
--   sync = false      nie mit einem geheimen Zauber abgleichen (nur die Uhr)
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.BossTimersLive = {
    -- Chillhowl: Frigid Squall ist sein einziges Kanalisieren.
    ["barrow_deeps/deepscar_matriarch"] = {
        { 1302882, 32.9, 43.9, 50.5, 51.1, 100, sync = "channel" },      -- Frigid Squall
        { 1302770, 15.4, 15.4, 0, 0, 100, sync = false,
          after = { 1302882, 18.1, 21.3 } },                              -- Snowlder Toss
        { 1304936, "after", 1302882, 11, 11 },                           -- Furious Smash
    },
    -- Well of Sorrow: keine Bosseinheit, alles ab ENCOUNTER_START.
    -- 1.1.17.0: Merciless Flood hat KEINE feste Folge - DBM r844 nimmt seine
    -- Liste aus 3 Pulls zurueck (4 Pulls: "no visible pattern"). Treffer 23,8
    -- bis 27,2 s nach dem Pull (Wirken 2,0 s vorher), dann 23,0 bis 31,7 s
    -- Abstand; die Kampfaufzeichnungen sagen dasselbe (21-24,3 / 23,1-31,6).
    -- Power Overwhelming und Summon Tears warten, wenn sie in die Flut fallen,
    -- bis 0,4 s nach ihr - dann kommen alle folgenden so viel spaeter.
    ["barrow_deeps/well_of_sorrow"] = {
        { 1311134, 10.5, 10.5, 30.3, 30.3, 100, sync = false },          -- Power Overwhelming
        { 1293569, 21.8, 25.2, 23, 31.7, 100, sync = false },             -- Merciless Flood
        { 1293400, 30, 30, 39.3, 40, 100, sync = false },                  -- Summon Tears
    },
    -- Khalith (1.1.16.0, Update_14_12; 1.1.17.0, Update_15_12): Dreadful
    -- Pierce und Ruinous Blight wirkt nicht Khalith, sondern Broodweaver Arrax
    -- im selben Kampf. BigWigs_Forever 12.1.6: Pierce nach 10 s, danach
    -- fruehestens 12,1 s; DBM-Raids-Forever r844 (3 Pulls): Pierce 8,9-10,8 s
    -- nach dem Pull, dann 13,3-17,0 s Abstand; Blight 9,69 s nach dem ersten
    -- Pierce (18,6-20,5), dann 25,4-25,6 s - faellt er in ein Pierce, wartet er
    -- bis danach (26,7 und 27,9 gesehen). Fixate (1 Pull): sein einziges
    -- Kanalisieren, 21,0-21,9 s von Beginn zu Beginn; die Aufzeichnungen
    -- zeigen den ersten gleich zum Pull.
    ["barrow_deeps/khalith_dreadspinner"] = {
        { 1308207, 0, 0.1, 21, 21.9, 100, sync = "channel" },             -- Fixate
        { 1292327, 8.9, 10.8, 13.3, 17, 100, sync = false },              -- Dreadful Pierce
        { 1292328, 18.6, 20.6, 25.4, 27.9, 100, sync = false },           -- Ruinous Blight
    },
    -- Amethrax (1.1.17.0): fester Ablauf von 60,7 s, DBM r844 (1 Pull), von
    -- 28 aufgezeichneten Kaempfen bestaetigt (Attunement 30-30,8 / 60,5-61,
    -- Crystal Breaker 39,8-41,3, Expulsion 60,4-61,1). Je Haelfte: zweimal
    -- Geode Pulse (12,1 s Abstand), dann Amethyst Attunement (3 s); danach
    -- dreimal Crystal Breaker (9,7 s Abstand, der dritte faellt manchmal aus),
    -- dann Amethyst Expulsion (3 s). Unstable Amethyst trifft 3,9-4,5 s nach
    -- dem Ende jedes 3-s-Zaubers. Alle Zauber geheim: nur die Uhr.
    ["barrow_deeps/amethrax"] = {
        { 1305867, "seq", { 5.9, 18, 70.2, 82.3, 130.9, 143, 191.6, 203.7, 252.3, 264.4,
            313, 325.1, 373.7, 385.8 }, 1, sync = false },                -- Geode Pulse
        { 1304518, 30, 30.8, 60.7, 60.7, 100, sync = false },             -- Amethyst Attunement
        { 1322304, "seq", { 39.9, 49.6, 59.3, 100.6, 110.3, 120, 161.3, 171, 180.7, 222,
            231.7, 241.4, 282.7, 292.4, 302.1, 343.4, 353.1, 362.8, 404.1, 413.8, 423.5 },
            1, sync = false },                                            -- Crystal Breaker
        { 1305127, 60.4, 61.1, 60.7, 60.7, 100, sync = false },           -- Amethyst Expulsion
        { 1306262, 37.1, 37.7, 30.35, 30.35, 100, sync = false },         -- Unstable Amethyst
    },
    -- Elder Tangleclaw (1.1.17.0): DBM r844 (6 Pulls). Summon Totem 13,4-15,6 s
    -- nach dem Pull, dann 42,6-52,3 s Abstand (spaet im Kampf manchmal
    -- frueher - das Fenster sagt "jederzeit", nicht "genau"). Chain Lightning
    -- bleibt aus den Aufzeichnungen (dieselben Zahlen). 1.1.25.0 (Update_18_12):
    -- BigWigs_Forever 12.1.16 nennt 13,0 s und 42,4 s - die untere Grenze
    -- folgt dem.
    ["barrow_deeps/elder_tangleclaw"] = {
        { 1298801, 8.1, 15.6, 42.4, 52.3, 100, sync = false },             -- Summon Totem
    },
    -- Ravus and Darlissa (1.1.18.0, Update_16_12): BigWigs_Forever 12.1.12
    -- (nur Zahlen). Out With a Bang und Primal Attraction laufen dort auf
    -- fester Uhr (15,65 s, dann alle 30,4 s; 25,4 s, dann alle 40,15 s);
    -- Passion Nova ist eine Abklingzeit (15,4 s, dann fruehestens 17,0 s).
    -- 1.1.25.0 (Update_18_12): BigWigs_Forever 12.1.16 fuehrt Primal
    -- Attraction als Abklingzeit - fruehestens 24,8 s nach dem Pull bzw.
    -- 39,5 s nach dem letzten, die alte feste Uhr als spaeteste Zeit.
    -- DBM-Raids-Forever r845 nennt den Kampf "Torment of the Sayaad" (gleiche
    -- Encounter-Nummer 3485, dort selbst "CHECK"); Naowh, BigWigs und das
    -- Dungeon Journal bleiben bei "Ravus and Darlissa" - der Name bleibt.
    ["barrow_deeps/ravus_and_darlissa"] = {
        { 1292397, 15.65, 15.8, 30.33, 30.41, 100, sync = false },       -- Out With a Bang
        { 1292375, 24.8, 25.5, 39.5, 41.2, 100, sync = false },          -- Primal Attraction
        { 1293180, 15.4, 22.4, 17, 25, 100, sync = false },              -- Passion Nova
    },
    -- Umbrinoth (1.1.18.0, optionaler Boss): BigWigs_Forever 12.1.12 (nur
    -- Zahlen). Marks of the Legion 15,6 s, dann alle 40,1 s; Infernal Slash
    -- 10,0 s, dann fruehestens 16,9 s; Rain of Chaos 30,2 s, dann fruehestens
    -- 31,5 s. Faellt einer in das Wirken eines anderen, schiebt BigWigs ihn
    -- dahinter - das kann diese Uhr nicht; die eigene Messung korrigiert.
    -- Nether Tear hat dort keine feste Zeit: nicht aufgenommen.
    -- 1.1.25.0 (Update_18_12): BigWigs_Forever 12.1.16 - Rain of Chaos 30,1 s,
    -- dann 30,7 s (vorher 30,2/31,5). Cave In (1295983, neu) folgt dort einem
    -- Wirken ohne Ziel, nicht einer Uhr: nur in der Faehigkeitenliste.
    ["barrow_deeps/umbrinoth"] = {
        { 1295903, 10, 10, 16.9, 16.9, 100, sync = false },              -- Infernal Slash
        { 1296016, 15.6, 17.6, 40.12, 40.12, 100, sync = false },        -- Marks of the Legion
        { 1295719, 30, 30.1, 30.7, 30.7, 100, sync = false },            -- Rain of Chaos
        { 26662, 510, 514, 0, 0, 100, sync = false },                    -- Berserker
    },
    -- Del'lynar Sangholz (1.1.35.0): DBM-Raids-Forever r846 (3 Pulls), die
    -- untere Grenze aus BigWigs_Forever 12.1.17. Arcane Orb kommt paarweise:
    -- 20,7-23,0 s auseinander, dann erst nach dem Inexorable Advance
    -- (6,1-12,2 s nach der zweiten Kugel) und weiteren 31,3-33,9 s, zusammen
    -- 37,4-46,1 s. Die Kugel ist seine einzige Zauberleiste - daran stellt
    -- sich die Uhr nach. Runic Tempest folgt der ersten Kugel des Paares,
    -- Inexorable Advance der zweiten; beide sind fuer Addons unsichtbar.
    -- Arcane Cascade haengt am Advance, den niemand sieht: keine Leiste.
    ["barrow_deeps/dellynar_songwood"] = {
        { 1295752, 18, 20.5, 20.7, 23, 100, sync = "cast",
          gaps = { { 20.7, 23 }, { 37.4, 46.1 } } },                      -- Arcane Orb
        { 1296873, 25.7, 26.6, 0, 0, 100, sync = false,
          after = { 1295752, 6, 8.5, phase = 1 } },                       -- Runic Tempest
        { 1297898, 42.2, 54.5, 0, 0, 100, sync = false, same = 1296945,
          after = { 1295752, 3.8, 12.2, phase = 2 } },                    -- Inexorable Advance
    },
    -- Sonya Darkhallow (1.1.35.0): DBM-Raids-Forever r846 (4 Pulls). Bei 75 %
    -- und 50 % Leben huellt sie alles in Schatten, danach beginnt ihre Uhr neu
    -- (Kick 40-41 s, Messerfaecher 45,5-46,5 s nach dem Wirken). Wann das ist,
    -- entscheidet der Schaden der Gruppe - darum nur die ersten Einsaetze ab
    -- Pull und die beiden Lebensschwellen, keine Kette, die danach falsch waere.
    ["barrow_deeps/sonya_darkhallow"] = {
        { 1292753, 15.6, 15.8, 0, 0, 100, sync = false },                -- Forceful Kick
        { 1292396, 20.8, 21.1, 0, 0, 100, sync = false },                -- Fan of Knives
        { 1292989, "hp", 75 },                                           -- Enveloping Shadows
        { 1292989, "hp", 50 },
        { 26662, 390, 390, 0, 0, 100, sync = false },                    -- Berserker
    },
    -- Faehrtenleser Stillwind (1.1.35.0): das Ende der Zeit; seit 1.1.46.0
    -- Mehrfachschuss nach DBM r847 (2 Pulls): erster 7,2-11,0 s (Aufzeichnungen
    -- bis 12,3), dann abwechselnd 20,6-20,7 und 70,8-71,6 s. Alles andere steht
    -- gemessen in data/boss_timers_logs.lua.
    ["hyjal_summit/tracker_stillwind"] = {
        { 1288961, 7.2, 12.3, 20.6, 20.7, 100, sync = false,
          gaps = { { 20.6, 20.7 }, { 70.8, 71.6 } } },                    -- Multi-Shot
        { 26662, 270, 270, 0, 0, 100, sync = false },                    -- Berserker
    },
    -- Rat der Dornen (1.1.35.0): BigWigs_Forever 12.1.17 fuehrt Hurrikan und
    -- Bruellen auf fester Uhr; Baerengestalt 30 s nach der Katzengestalt, die
    -- laut Aufzeichnungen nach 5,1-6,1 s und dann alle 70,3-70,7 s kommt.
    ["hyjal_summit/council_of_thorns"] = {
        { 1289129, 30, 30.3, 48.2, 48.6, 100, sync = false },            -- Hurricane
        { 1289128, 10.9, 10.9, 20.65, 20.65, 100, sync = false },        -- Barkskin (1.1.39.0)
        { 1289133, 46.25, 46.25, 46.16, 46.16, 100, sync = false },      -- Mass Insect Swarm (1.1.39.0)
        { 1289145, 61.8, 61.8, 0, 0, 100, sync = false },                -- Empowering Roar
        { 1289137, 35.1, 36.1, 70.3, 70.7, 100, sync = false },          -- Dire Bear Form
        { 1289238, 21.7, 22.1, 70, 70.5, 100, sync = false },            -- Tiger's Fury (1.1.46.0, DBM r847)
    },
    -- Ancient of Decay: Putrefaction ist sein einziges Kanalisieren.
    -- 1.1.25.0: DBM r845 (4 Pulls) - Abstand bis 53,5 s.
    ["hyjal_summit/ancient_of_decay"] = {
        { 1258974, 24.6, 28.3, 49.3, 53.5, 100, sync = "channel" },      -- Putrefaction
    },
    -- Bandalar (1.1.25.0, Update_18_12): DBM-Raids-Forever r845 (2 Pulls) und
    -- BigWigs_Forever 12.1.16 - ein Zyklus von 60,7 s, Force of Nature ab
    -- 20,3 s ist sein einziges Kanalisieren; daran stellt sich die Uhr nach.
    -- Die uebrigen Zauber und Zeiten kommen aus den Aufzeichnungen (dieselben
    -- Zahlen, 29 Kaempfe).
    ["hyjal_summit/bandalar"] = {
        { 1250316, 20.3, 20.9, 60.3, 60.9, 100, sync = "channel" },      -- Force of Nature
    },
    -- Old Gloomlurker (1.1.25.0): DBM r845 (3 Pulls) - Mournful Blow (Tank)
    -- ist sofort und regelmaessig: 35,2 s, dann 35,1-36,3 s Abstand. Die
    -- Aufzeichnungen fuehren ihn nicht; Beseech the Mists und Gruesome Wail
    -- kommen von dort (dieselben Zahlen).
    ["hyjal_summit/old_gloomlurker"] = {
        { 1306438, 35.2, 35.2, 35.1, 36.3, 100, sync = false },          -- Mournful Blow
    },
}
