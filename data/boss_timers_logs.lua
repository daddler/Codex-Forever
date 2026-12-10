--------------------------------------------------
-- WeintCodex :: Zeiten der Bossfaehigkeiten aus dem Live-Spiel, gemessen (1.1.3.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_wcl_timers.py - nicht von Hand
-- aendern. Quelle (fuer Betreuer): Warcraft Logs Forever, oeffentliche
-- Berichte (Stand 10.12.2026), nur Zahlen: Encounter, Zauber, Zeitpunkte.
-- Art `community` - von Spielern im Live-Spiel aufgezeichnet.
--
--   ["Instanz/Boss"] = {  -- Kaempfe
--       { Zauber, erst_frueh, erst_spaet, wieder_frueh, wieder_spaet, Chance },  -- Sekunden
--   }
-- Raidbosse: sync = false (geheime Zauber stellen die Uhr nicht).
-- Zeit = Beginn des Wirkens ab Kampfbeginn. wieder_frueh = 0: nur der erste
-- Einsatz hat eine Uhr. Gelesen von ui/bosstimers.lua (nach
-- data/boss_timers_live.lua, vor data/boss_timers_classic.lua).
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.BossTimersLogs = {
    ["barrow_deeps/amethrax"] = {  -- 20 Kaempfe
        { 1305867, 5.6, 6, 0, 0, 100, sync = false },
        { 1304518, 30.1, 32.2, 60.6, 61.1, 100, sync = false },
        { 1322304, 39.3, 41.3, 0, 0, 100, sync = false },
        { 1305127, 60.5, 61.1, 60.6, 60.8, 100, sync = false },
    },
    ["barrow_deeps/deepscar_matriarch"] = {  -- 20 Kaempfe
        { 1302623, 8.1, 8.6, 9.7, 20.1, 100, sync = false },
        { 1302987, 10.7, 12.3, 8.6, 20.6, 100, sync = false },
        { 1302770, 15.5, 15.9, 20.7, 30.9, 100, sync = false },
        { 1302882, 33.7, 43.6, 50.7, 51.2, 100, sync = false },
        { 1304936, 43.7, 53.6, 49.9, 51.2, 100, sync = false },
    },
    ["barrow_deeps/elder_tangleclaw"] = {  -- 20 Kaempfe
        { 1302131, 4.8, 6.2, 13.3, 15.7, 100, sync = false },
        { 1298801, 13.3, 14.7, 43.6, 100.2, 100, sync = false },
        { 1302496, 109.6, 153.6, 0, 0, 100, sync = false },
    },
    ["barrow_deeps/khalith_dreadspinner"] = {  -- 20 Kaempfe
        { 1308207, 0, 0, 21, 21.1, 100, sync = false },
    },
    ["barrow_deeps/well_of_sorrow"] = {  -- 20 Kaempfe
        { 1311134, 10.1, 10.9, 30.3, 30.7, 100, sync = false },
        { 1293599, 16.6, 19.8, 15.8, 21.6, 100, sync = false },
        { 1293569, 21.4, 25.3, 23.2, 31.6, 100, sync = false },
    },
    ["blackfathom_deeps/akumai"] = {  -- 20 Kaempfe
        { 3815, 8.7, 8.7, 0, 0, 100 },
        { 3490, 11.2, 11.2, 13.3, 13.3, 100 },
    },
    ["blackfathom_deeps/twilight_lord_kelris"] = {  -- 20 Kaempfe
        { 8399, 14.3, 14.3, 0, 0, 100 },
    },
    ["blackmaw_hold/blackmaw_behemoth"] = {  -- 20 Kaempfe
        { 1245119, 11, 11, 15.8, 15.8, 100 },
        { 1245164, 13.4, 13.4, 11, 17.1, 100 },
        { 1244484, 20.7, 20.7, 29.3, 29.3, 100 },
        { 1245095, 37.2, 37.2, 0, 0, 100 },
        { 1245154, 47.5, 47.5, 17.1, 17.1, 100 },
    },
    ["blackmaw_hold/bonesnout_the_unbroken"] = {  -- 20 Kaempfe
        { 5568, 9.5, 9.5, 6.1, 6.1, 100 },
        { 1244416, 10.7, 10.7, 0, 0, 100 },
    },
    ["blackmaw_hold/elder_shaman_bloodmane"] = {  -- 20 Kaempfe
        { 1245338, 0, 0, 0, 0, 100 },
        { 1245883, 15.8, 15.8, 28, 28, 100 },
        { 1245324, 18.2, 18.2, 14.6, 14.6, 100 },
        { 1245940, 40.1, 40.1, 0, 0, 100 },
    },
    ["blackmaw_hold/impaan_the_imprisoner"] = {  -- 20 Kaempfe
        { 1243090, 7.6, 7.6, 12.2, 12.2, 100 },
        { 1243076, 25.9, 25.9, 0, 0, 100 },
        { 1243312, 29.6, 29.6, 0, 0, 100 },
        { 1243088, 36.5, 36.5, 0, 0, 100 },
        { 1243080, 49.8, 49.8, 0, 0, 100 },
        { 1243068, 60.8, 60.8, 0, 0, 100 },
    },
    ["blackmaw_hold/unbound_spirit"] = {  -- 20 Kaempfe
        { 1248008, 37.3, 37.3, 15.8, 15.9, 100 },
        { 1248131, 129.9, 129.9, 0, 0, 100 },
    },
    ["blackmaw_hold/varrox_bleakhoof"] = {  -- 20 Kaempfe
        { 1246362, 11, 11, 22, 22, 100 },
        { 1246456, 13.4, 13.4, 22, 22, 100 },
        { 1247087, 22, 22, 0, 0, 100 },
        { 9081, 24.4, 24.4, 0, 0, 100 },
    },
    ["blackmaw_hold/withermaw"] = {  -- 20 Kaempfe
        { 1242907, 4.9, 4.9, 7.3, 8.5, 100 },
        { 1242884, 11, 11, 20.7, 20.7, 100 },
    },
    ["blackrock_depths/baelgar"] = {  -- 9 Kaempfe
        { 13895, 10.8, 11.7, 6.1, 7.3, 100 },
    },
    ["blackrock_depths/dagran_thaurissan"] = {  -- 9 Kaempfe
        { 15587, 6.1, 6.6, 0, 0, 100 },
        { 15636, 11, 13.2, 17.1, 22.2, 100 },
        { 8362, 30.5, 32.2, 26.9, 26.9, 100 },
        { 15586, 33, 35, 15.9, 15.9, 100 },
    },
    ["blackrock_depths/fineous_darkvire"] = {  -- 9 Kaempfe
        { 8258, 3.2, 3.4, 0, 0, 100 },
        { 15621, 13.4, 14.3, 0, 0, 100 },
        { 13953, 16.4, 17.9, 8.2, 9.4, 100 },
        { 15346, 21.5, 23.9, 0, 0, 100 },
    },
    ["blackrock_depths/general_angerforge"] = {  -- 9 Kaempfe
        { 15572, 9.7, 9.7, 7.2, 8.6, 100 },
    },
    ["blackrock_depths/golem_lord_argelmach"] = {  -- 9 Kaempfe
        { 15305, 13.3, 13.8, 23.7, 24.3, 100 },
        { 15507, 13.3, 13.6, 18, 19.5, 100 },
        { 15605, 19.4, 20.2, 10.9, 13.4, 100 },
    },
    ["blackrock_depths/high_interrogator_gerstahn"] = {  -- 9 Kaempfe
        { 14032, 3.6, 3.9, 0, 0, 100 },
        { 14033, 13.2, 13.4, 18, 19.5, 100 },
        { 12040, 17.1, 17.1, 12.2, 14.5, 89 },
        { 13704, 20.7, 21.3, 20.7, 20.7, 100 },
    },
    ["blackrock_depths/hurley_blackbreath"] = {  -- 9 Kaempfe
        { 9573, 7.1, 7.3, 13, 16.1, 100 },
        { 14872, 10.2, 10.6, 0, 0, 100 },
    },
    ["blackrock_depths/lord_incendius"] = {  -- 9 Kaempfe
        { 13900, 0.8, 1, 0, 0, 100 },
        { 13899, 5.8, 7.1, 0, 0, 100 },
        { 26977, 12.8, 13.2, 0, 0, 100 },
        { 14099, 17.4, 19.3, 0, 0, 100 },
    },
    ["blackrock_depths/magmus"] = {  -- 9 Kaempfe
        { 15668, 5.9, 6.2, 8.5, 10.2, 100 },
        { 15593, 12, 12, 26, 26, 89 },
    },
    ["blackrock_depths/phalanx"] = {  -- 9 Kaempfe
        { 15285, 11, 11.7, 8.5, 9.8, 100 },
        { 15588, 12.1, 12.2, 9.8, 11.8, 100 },
        { 14099, 22.7, 25.7, 0, 0, 100 },
    },
    ["blackrock_depths/plugger_spazzring"] = {  -- 8 Kaempfe
        { 12739, 0, 0, 3.6, 7.3, 100 },
        { 12742, 7.3, 7.3, 10.9, 10.9, 100 },
        { 13338, 15.8, 15.8, 0, 0, 100 },
    },
    ["blackrock_depths/pyromancer_loregrain"] = {  -- 9 Kaempfe
        { 15038, 3.3, 3.8, 16.1, 17.1, 100 },
        { 15616, 13.1, 14.3, 7.7, 7.7, 100 },
    },
    ["blackrock_depths/ribbly_screwspigot"] = {  -- 8 Kaempfe
        { 12540, 4.5, 4.5, 0, 0, 100 },
        { 9080, 5.9, 5.9, 0, 0, 100 },
    },
    ["blackrock_depths/warder_stilgiss"] = {  -- 8 Kaempfe
        { 12675, 0, 0, 0, 0, 100 },
        { 15044, 7.2, 7.2, 0, 0, 100 },
    },
    ["excavation_site/relic_guardian"] = {  -- 3 Kaempfe
        { 8374, 3, 10.8, 6.1, 17, 100 },
        { 8078, 13.4, 21.6, 17.1, 28.3, 100 },
        { 10101, 21.8, 24.1, 0, 0, 100 },
        { 11876, 26.7, 33.7, 0, 0, 100 },
    },
    ["excavation_site/shadetooth"] = {  -- 3 Kaempfe
        { 13445, 8.6, 17, 16.5, 18.1, 100 },
        { 14100, 9.7, 15.3, 21.9, 31, 100 },
        { 1284435, 30.2, 35.2, 0, 0, 100 },
    },
    ["gnomeregan/thermaplugg"] = {  -- 20 Kaempfe
        { 10101, 11, 11, 22, 22, 100 },
        { 11518, 34.2, 34.2, 0, 0, 100 },
        { 11130, 70.7, 70.7, 13.3, 13.3, 100 },
    },
    ["hyjal_summit/anara_chillwind"] = {  -- 20 Kaempfe
        { 1271351, 5.2, 6.1, 0, 0, 100, sync = false },
        { 1270650, 10.6, 10.9, 0, 0, 100, sync = false },
        { 1286114, 15.5, 15.8, 0, 0, 100, sync = false },
        { 1271632, 60.4, 60.8, 0, 0, 100, sync = false },
        { 1271352, 80.8, 81.4, 31.5, 32.3, 100, sync = false },
        { 1270651, 90.7, 91.1, 31.5, 31.6, 100, sync = false },
    },
    ["hyjal_summit/ancient_of_decay"] = {  -- 20 Kaempfe
        { 1258747, 9.7, 13.5, 9.7, 18.3, 100, sync = false },
        { 1258572, 15.4, 15.9, 15.8, 21.8, 100, sync = false },
    },
    ["hyjal_summit/bandalar"] = {  -- 20 Kaempfe
        { 1289139, 3.4, 24.3, 23.2, 41.1, 100, sync = false },
        { 1289135, 6.9, 60.9, 61.9, 66.8, 100, sync = false },
        { 1250494, 10.9, 15.5, 17, 21.9, 100, sync = false },
        { 1250316, 20.3, 21, 60.4, 60.8, 100, sync = false },
        { 1250381, 45.3, 46.1, 60.4, 60.8, 100, sync = false },
        { 1250387, 48.9, 49.8, 60.6, 60.8, 100, sync = false },
    },
    ["hyjal_summit/council_of_thorns"] = {  -- 18 Kaempfe
        { 1289139, 1, 109.4, 0, 0, 100, sync = false },
        { 1280669, 3.4, 3.8, 6, 7.3, 100, sync = false },
        { 1289136, 5.1, 6.1, 70.3, 70.5, 100, sync = false },
        { 1289128, 10.6, 11.1, 20.6, 20.8, 100, sync = false },
        { 1280634, 20.3, 20.8, 20.6, 23, 100, sync = false },
        { 1289137, 35.1, 36.1, 69.8, 70.5, 100, sync = false },
    },
    ["hyjal_summit/elder_minderel"] = {  -- 20 Kaempfe
        { 1307848, 10.3, 43.4, 0, 0, 100, sync = false },
        { 1293889, 102.9, 162.4, 41.3, 45, 100, sync = false },
        { 1289916, 113.5, 173.2, 23, 23.2, 100, sync = false },
        { 1331079, 113.9, 173.5, 21.8, 27.4, 100, sync = false },
        { 1288561, 117.1, 176.8, 30.3, 37.8, 100, sync = false },
        { 1286043, 191.2, 295.2, 47.1, 47.6, 100, sync = false },
    },
    ["hyjal_summit/gharalis_the_abyssal"] = {  -- 20 Kaempfe
        { 1263726, 8.1, 8.7, 0, 0, 100, sync = false },
        { 1263086, 11.8, 12.2, 19.2, 49.3, 100, sync = false },
        { 1298627, 14.2, 15.5, 16.8, 46.2, 100, sync = false },
        { 1263129, 20.3, 20.8, 19.4, 55.8, 100, sync = false },
        { 1287664, 85.4, 99.8, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/kathris_the_haunted"] = {  -- 20 Kaempfe
        { 1269404, 4.7, 5.8, 0, 0, 100, sync = false },
        { 1269546, 6.5, 8.1, 0, 0, 100, sync = false },
        { 1289435, 15.6, 20.7, 52.2, 111.6, 100, sync = false },
        { 1269872, 20.6, 25.1, 26.7, 65.7, 100, sync = false },
        { 1270498, 36.5, 45.9, 48.5, 70.6, 100, sync = false },
    },
    ["hyjal_summit/nythus_the_dreambound"] = {  -- 13 Kaempfe
        { 1270257, 0, 0, 0, 0, 100, sync = false },
        { 1296416, 8.6, 10.1, 13.8, 18.5, 100, sync = false },
        { 1270262, 10.6, 12.1, 13.8, 18.6, 100, sync = false },
        { 1315237, 12.7, 14.7, 16.9, 19.5, 100, sync = false },
        { 1270643, 47.1, 53.2, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/old_gloomlurker"] = {  -- 20 Kaempfe
        { 1271848, 15.8, 20.6, 15.8, 20.6, 100, sync = false },
        { 1315307, 30.3, 30.6, 43.6, 43.8, 100, sync = false },
        { 1289927, 33.3, 120.6, 0, 0, 75, sync = false },
        { 1306438, 35.2, 35.7, 35.1, 35.3, 100, sync = false },
    },
    ["hyjal_summit/sylvesteris_dusksong"] = {  -- 20 Kaempfe
        { 1272804, 0, 0, 0, 0, 100, sync = false },
        { 1272982, 61.7, 71.9, 9.7, 12.2, 100, sync = false },
    },
    ["hyjal_summit/the_wild_king"] = {  -- 6 Kaempfe
        { 1268815, 20.2, 97.3, 81.3, 118.4, 100, sync = false },
        { 1268826, 20.3, 79.8, 81, 161, 100, sync = false },
        { 1269868, 34.9, 96.2, 0, 0, 100, sync = false },
        { 1269045, 54.4, 92.3, 0, 0, 100, sync = false },
        { 1268774, 56.8, 162.6, 81.8, 125.5, 100, sync = false },
        { 1269150, 204.2, 275.7, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/time_lost_battalion"] = {  -- 20 Kaempfe
        { 1290729, 10.9, 18.4, 154.5, 216.1, 100, sync = false },
        { 1291019, 30.2, 39.7, 152.3, 215.8, 100, sync = false },
        { 1291080, 53.8, 71.7, 0, 0, 100, sync = false },
        { 1291107, 60.6, 73, 165, 222.1, 100, sync = false },
        { 1291138, 88, 103, 0, 0, 100, sync = false },
        { 1291146, 104.8, 125.3, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/tracker_stillwind"] = {  -- 20 Kaempfe
        { 1287976, 6.9, 16.2, 20.6, 42.5, 100, sync = false },
        { 1293958, 10.5, 12.1, 0, 0, 100, sync = false },
        { 1288961, 11.7, 13.3, 0, 0, 100, sync = false },
        { 1288850, 52.1, 56.3, 0, 0, 100, sync = false },
        { 1285990, 56.7, 57.1, 29.1, 63.1, 100, sync = false },
        { 1288908, 61.6, 61.9, 0, 0, 100, sync = false },
    },
    ["lower_blackrock_spire/gizrul"] = {  -- 11 Kaempfe
        { 16128, 13, 21.6, 17.5, 20.7, 100 },
        { 8269, 33, 33.7, 0, 0, 100 },
    },
    ["lower_blackrock_spire/halycon"] = {  -- 11 Kaempfe
        { 13738, 7.4, 19.7, 9.8, 12.3, 100 },
        { 3391, 11.2, 12.3, 6.1, 13.3, 100 },
    },
    ["lower_blackrock_spire/highlord_omokk"] = {  -- 11 Kaempfe
        { 10101, 11.4, 12.2, 10.9, 16.6, 100 },
        { 8269, 21.9, 44, 0, 0, 100 },
    },
    ["lower_blackrock_spire/mother_smolderweb"] = {  -- 11 Kaempfe
        { 16104, 6.1, 16.8, 10.9, 18.3, 100 },
        { 16468, 14.4, 22, 0, 0, 100 },
        { 16103, 40.7, 41.4, 0, 0, 100 },
    },
    ["lower_blackrock_spire/overlord_wyrmthalak"] = {  -- 11 Kaempfe
        { 15663, 9.2, 20.6, 7.6, 14.9, 100 },
        { 16244, 11.9, 12.2, 19.5, 24.9, 100 },
        { 12887, 15.6, 24.4, 0, 0, 100 },
    },
    ["lower_blackrock_spire/quartermaster_zigris"] = {  -- 11 Kaempfe
        { 16497, 10.7, 26.8, 0, 0, 100 },
        { 15504, 24.1, 26.8, 0, 0, 100 },
    },
    ["lower_blackrock_spire/shadow_hunter_voshgajin"] = {  -- 11 Kaempfe
        { 16097, 11, 13.2, 17.6, 20.8, 100 },
        { 16098, 13.2, 25.7, 0, 0, 100 },
    },
    ["lower_blackrock_spire/urok_doomhowl"] = {  -- 9 Kaempfe
        { 16509, 7.1, 7.3, 0, 0, 100 },
        { 15580, 11.4, 11.6, 14.9, 18, 100 },
        { 16508, 17.1, 18.6, 21.4, 23.6, 100 },
    },
    ["lower_blackrock_spire/war_master_voone"] = {  -- 16 Kaempfe
        { 3391, 5.6, 7.2, 4.9, 8.4, 100 },
        { 16075, 18.6, 22.3, 8.1, 9.8, 100 },
        { 15618, 41, 43.8, 0, 0, 100 },
    },
    ["scholomance/darkmaster_gandling"] = {  -- 20 Kaempfe
        { 17950, 8.5, 34.1, 0, 0, 100 },
        { 12040, 9.8, 19.5, 7.4, 18.3, 100 },
        { 18702, 17.4, 34.2, 36.6, 37.4, 100 },
    },
    ["scholomance/instructor_malicia"] = {  -- 20 Kaempfe
        { 17843, 0, 26.8, 16.3, 28, 100 },
        { 15586, 4.8, 36.6, 0, 0, 100 },
        { 17831, 14.6, 29.3, 0, 0, 100 },
        { 13747, 15.8, 17.1, 22, 24.4, 100 },
        { 18376, 18.2, 43.9, 0, 0, 100 },
        { 8362, 30.5, 36.5, 21.9, 21.9, 100 },
    },
    ["scholomance/kirtonos"] = {  -- 4 Kaempfe
        { 18144, 8.5, 27.3, 14, 18.5, 100 },
        { 8379, 12.5, 13.2, 8, 16.1, 100 },
        { 12882, 14.2, 19.5, 8.2, 13.5, 100 },
        { 16467, 18.3, 20.4, 18.3, 28.1, 100 },
        { 6016, 18.5, 23.3, 0, 0, 100 },
    },
    ["scholomance/lady_illucia_barov"] = {  -- 20 Kaempfe
        { 14515, 5, 20.8, 0, 0, 100 },
        { 17289, 8.3, 34.2, 0, 0, 100 },
        { 12542, 13.1, 24.4, 0, 0, 100 },
        { 12528, 15.9, 19.4, 0, 0, 100 },
        { 18671, 33, 36.7, 0, 0, 100 },
    },
    ["scholomance/lord_alexei_barov"] = {  -- 20 Kaempfe
        { 17820, 13.6, 15.9, 17, 18.4, 100 },
    },
    ["scholomance/lorekeeper_polkelt"] = {  -- 20 Kaempfe
        { 8245, 9.8, 16.2, 15.9, 21, 100 },
        { 18149, 11.4, 13.4, 19.4, 28.4, 100 },
        { 18151, 22.3, 40.6, 0, 0, 100 },
    },
    ["scholomance/marduk_blackpool"] = {  -- 20 Kaempfe
        { 18399, 2.7, 2.7, 26.9, 26.9, 100 },
        { 17228, 7.6, 7.6, 6.1, 9.8, 100 },
        { 15754, 9.2, 9.2, 10.1, 12.5, 100 },
        { 12040, 14.9, 14.9, 12.3, 12.3, 100 },
        { 16046, 14.9, 14.9, 9.8, 9.8, 100 },
    },
    ["scholomance/ras_frostwhisper"] = {  -- 4 Kaempfe
        { 8398, 6.4, 12.5, 9.2, 18.3, 100 },
        { 18099, 7.2, 26.7, 7.3, 17.1, 100 },
        { 12096, 9.7, 22.3, 18.3, 22.8, 100 },
        { 18763, 12.5, 28.6, 21.6, 28.1, 100 },
    },
    ["scholomance/rattlegore"] = {  -- 20 Kaempfe
        { 10101, 8.6, 15.8, 12.9, 24.4, 100 },
        { 16727, 10.4, 12.1, 17.7, 23.2, 100 },
        { 18368, 13.9, 30.2, 8, 13.4, 100 },
    },
    ["scholomance/the_ravenian"] = {  -- 20 Kaempfe
        { 18670, 7.3, 12.4, 24.9, 29.3, 100 },
        { 17963, 16, 20.8, 0, 0, 100 },
    },
    ["scholomance/theolen_krastinov"] = {  -- 20 Kaempfe
        { 16509, 7.6, 8.5, 7.4, 17, 100 },
        { 18103, 12.5, 14.6, 12.2, 26.8, 100 },
        { 8269, 15.8, 29.6, 0, 0, 100 },
    },
    ["shapers_terrace/bolt"] = {  -- 20 Kaempfe
        { 1310513, 3.3, 3.3, 6.1, 7.4, 100 },
        { 15588, 5.7, 5.7, 13.1, 13.8, 100 },
    },
    ["shapers_terrace/cinder"] = {  -- 20 Kaempfe
        { 1310512, 11, 11, 23.2, 23.2, 100 },
    },
    ["shapers_terrace/nanaya"] = {  -- 20 Kaempfe
        { 1290464, 7.3, 7.3, 18.4, 23.2, 100 },
        { 1290509, 14.7, 14.7, 0, 0, 100 },
        { 1291380, 22, 22, 0, 0, 100 },
        { 1290507, 37.9, 37.9, 0, 0, 100 },
        { 1291167, 45.2, 45.2, 0, 0, 100 },
        { 1290463, 53.8, 53.8, 0, 0, 100 },
    },
    ["shapers_terrace/snowtalon"] = {  -- 20 Kaempfe
        { 1310514, 3.7, 3.7, 6, 7.4, 100 },
        { 1310354, 7.3, 7.3, 11, 13.4, 100 },
    },
    ["shapers_terrace/thunderhoof"] = {  -- 20 Kaempfe
        { 1310513, 7.5, 7.5, 13.5, 15.9, 100 },
        { 8078, 10, 10, 13.4, 15.9, 100 },
        { 12553, 12.4, 12.4, 19.6, 19.6, 100 },
        { 6535, 13.7, 13.7, 0, 0, 100 },
        { 1301404, 16.7, 16.7, 0, 0, 100 },
    },
    ["shapers_terrace/titanosaur"] = {  -- 20 Kaempfe
        { 1294313, 17.9, 17.9, 37.8, 37.8, 100 },
        { 1294312, 64.3, 64.3, 7.4, 7.4, 100 },
    },
    ["shapers_terrace/venomridge"] = {  -- 20 Kaempfe
        { 1310365, 7.3, 7.3, 20.8, 20.8, 100 },
        { 3604, 12.9, 12.9, 21.2, 21.2, 100 },
    },
    ["shapers_terrace/vitrix"] = {  -- 20 Kaempfe
        { 1312870, 5.8, 5.8, 10.9, 13.7, 100 },
        { 1312869, 14.2, 14.2, 12.2, 13.4, 100 },
    },
    ["stratholme/archivist_galford"] = {  -- 20 Kaempfe
        { 17293, 8.5, 10.2, 20.8, 20.8, 100 },
        { 17274, 9.7, 19.5, 0, 0, 100 },
        { 17366, 10.5, 11, 15.3, 16.4, 100 },
    },
    ["stratholme/baron_rivendare"] = {  -- 11 Kaempfe
        { 17434, 4.7, 43.8, 9.8, 21.2, 100 },
        { 17393, 6.1, 32.8, 0, 0, 100 },
        { 15708, 7.2, 33.9, 0, 0, 82 },
        { 15754, 10.1, 23.6, 12.8, 30.2, 100 },
        { 17435, 14.5, 34.1, 0, 0, 100 },
    },
    ["stratholme/baroness_anastari"] = {  -- 11 Kaempfe
        { 18327, 8.5, 55.8, 15.9, 28.7, 100 },
        { 16867, 9.4, 53.4, 12, 28.9, 100 },
    },
    ["stratholme/cannon_master_willey"] = {  -- 20 Kaempfe
        { 16496, 0, 0, 26.8, 26.8, 100 },
        { 17279, 6.1, 6.1, 6.1, 6.1, 100 },
        { 10101, 8.5, 8.8, 17.1, 17.1, 100 },
        { 15615, 11.6, 15.8, 10.1, 15.9, 100 },
    },
    ["stratholme/magistrate_barthilas"] = {  -- 10 Kaempfe
        { 14099, 7.8, 19, 0, 0, 100 },
        { 10887, 13, 25.5, 0, 0, 100 },
    },
    ["stratholme/maleki_the_pallid"] = {  -- 11 Kaempfe
        { 16869, 11.7, 27.7, 0, 0, 82 },
        { 17238, 22.8, 23.7, 0, 0, 64 },
    },
    ["stratholme/malor_the_zealous"] = {  -- 20 Kaempfe
        { 12734, 9.1, 9.1, 0, 0, 100 },
        { 15493, 19.9, 20.6, 0, 0, 100 },
    },
    ["stratholme/nerubenkan"] = {  -- 11 Kaempfe
        { 4962, 5.2, 24, 8.6, 14.7, 100 },
        { 17235, 7.3, 10.1, 27.6, 28, 100 },
    },
    ["stratholme/ramstein"] = {  -- 11 Kaempfe
        { 5568, 8.4, 14.6, 9.7, 20.6, 100 },
        { 17307, 8.5, 12.2, 15.6, 19.1, 100 },
    },
    ["stratholme/stonespine"] = {  -- 4 Kaempfe
        { 14331, 6.4, 6.4, 5.7, 8.5, 100 },
    },
    ["stratholme/timmy_the_cruel"] = {  -- 20 Kaempfe
        { 17470, 6.4, 13.1, 4.3, 8.5, 100 },
    },
    ["sunken_temple/eranikus"] = {  -- 4 Kaempfe
        { 12891, 9.5, 9.5, 19.5, 19.5, 100 },
        { 11876, 12, 12, 0, 0, 100 },
        { 3391, 15.6, 15.6, 9.8, 14.6, 100 },
        { 12890, 16.8, 16.8, 0, 0, 100 },
    },
    ["sunken_temple/jammalan"] = {  -- 4 Kaempfe
        { 12468, 10.7, 10.7, 0, 0, 100 },
        { 8376, 14.4, 14.4, 0, 0, 100 },
        { 12492, 15.6, 15.6, 0, 0, 100 },
    },
    ["sunken_temple/morphaz"] = {  -- 4 Kaempfe
        { 12884, 7.3, 7.3, 7.3, 11, 100 },
        { 12882, 13.4, 13.4, 0, 0, 100 },
    },
    ["sunken_temple/weaver"] = {  -- 4 Kaempfe
        { 12884, 3, 3, 0, 0, 100 },
    },
    ["the_deadmines/edwin_vancleef"] = {  -- 20 Kaempfe
        { 3391, 5.9, 5.9, 11, 11, 100 },
        { 5208, 10.8, 10.8, 0, 0, 100 },
    },
    ["the_deadmines/gilnid"] = {  -- 20 Kaempfe
        { 5213, 8.6, 8.6, 0, 0, 100 },
    },
    ["the_deadmines/mr_smite"] = {  -- 20 Kaempfe
        { 6432, 13, 13, 19.5, 19.5, 100 },
        { 3391, 25.2, 25.2, 0, 0, 100 },
        { 6435, 39.8, 39.8, 0, 0, 100 },
    },
    ["the_deadmines/rhahkzor"] = {  -- 20 Kaempfe
        { 6304, 1.6, 1.6, 17, 17, 100 },
    },
    ["the_deadmines/sneeds_shredder"] = {  -- 20 Kaempfe
        { 6713, 27.7, 27.7, 0, 0, 100 },
    },
    ["upper_blackrock_spire/general_drakkisath"] = {  -- 14 Kaempfe
        { 16789, 2.4, 9.6, 39.8, 61.1, 100 },
        { 16419, 8.9, 32.7, 10.6, 21.9, 100 },
        { 15588, 9.5, 24.2, 16.3, 41.5, 100 },
        { 15754, 11.7, 28.4, 10.6, 26.3, 100 },
        { 16805, 12.7, 28, 18.3, 32.7, 100 },
        { 12097, 14.8, 24.7, 14.6, 31.6, 100 },
    },
    ["upper_blackrock_spire/pyroguard_emberseer"] = {  -- 9 Kaempfe
        { 16536, 3.4, 7.4, 0, 0, 100 },
    },
    ["upper_blackrock_spire/the_beast"] = {  -- 13 Kaempfe
        { 16636, 0, 16.8, 6.1, 13.3, 100 },
        { 16785, 6.4, 24.6, 9.6, 15.8, 100 },
        { 16144, 8, 17.1, 7.3, 13.1, 100 },
        { 15570, 8.4, 16.9, 7.2, 13.4, 100 },
        { 16788, 8.7, 12.6, 10.8, 15, 100 },
        { 14100, 13.8, 20.3, 16, 25.8, 100 },
    },
    ["upper_blackrock_spire/warchief_rend_blackhand"] = {  -- 10 Kaempfe
        { 15708, 29.2, 39.7, 0, 0, 60 },
        { 13736, 30.1, 40.1, 0, 0, 100 },
        { 15754, 34.7, 48.8, 0, 0, 86 },
    },
}
