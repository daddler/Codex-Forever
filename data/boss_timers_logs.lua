--------------------------------------------------
-- WeintCodex :: Zeiten der Bossfaehigkeiten aus dem Live-Spiel, gemessen (1.1.3.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_wcl_timers.py - nicht von Hand
-- aendern. Quelle (fuer Betreuer): Warcraft Logs Forever, oeffentliche
-- Berichte (Stand 13.12.2026), nur Zahlen: Encounter, Zauber, Zeitpunkte.
-- Art `community` - von Spielern im Live-Spiel aufgezeichnet.
--
--   ["Instanz/Boss"] = {  -- Kaempfe
--       { Zauber, erst_frueh, erst_spaet, wieder_frueh, wieder_spaet, Chance },  -- Sekunden
--   }
--   ["Instanz/Boss"] = { n = Kaempfe },  -- gemessen, kein Zauber mit fester Zeit
-- Raidbosse: sync = false (geheime Zauber stellen die Uhr nicht).
-- Bosse ohne Encounter-Nummer: Kampfbeginn = Beginn des Abschnitts bei
-- Warcraft Logs, Ende = Tod des Bosses.
-- Zeit = Beginn des Wirkens ab Kampfbeginn. wieder_frueh = 0: nur der erste
-- Einsatz hat eine Uhr. Gelesen von ui/bosstimers.lua (nach
-- data/boss_timers_live.lua, vor data/boss_timers_classic.lua).
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.BossTimersLogs = {
    ["alcaz_island_prison/blazeroar"] = {  -- 14 Kaempfe
        { 18399, 7.1, 14.4, 10.9, 17.9, 100 },
    },
    ["alcaz_island_prison/katerina_the_cleaner"] = { n = 12 },  -- gemessen, keine feste Zeit
    ["alcaz_island_prison/overseer_wrex"] = {  -- 24 Kaempfe
        { 9128, 5.9, 8.4, 0, 0, 100 },
        { 16856, 13.1, 15.3, 12.2, 15, 100 },
    },
    ["alcaz_island_prison/the_questioner"] = {  -- 27 Kaempfe
        { 12054, 3.6, 5.6, 17, 18.5, 100 },
    },
    ["alcaz_island_prison/tidemistress_cazass"] = {  -- 27 Kaempfe
        { 8398, 3.6, 5.9, 10.9, 13.4, 100 },
        { 15532, 10.6, 11.1, 15.6, 17, 100 },
        { 1271375, 13.1, 14.2, 18.2, 20.5, 100 },
    },
    ["barrow_deeps/amethrax"] = {  -- 28 Kaempfe
        { 1305867, 5.7, 6, 0, 0, 100, sync = false },
        { 1304518, 30, 30.8, 60.5, 61, 100, sync = false },
        { 1322304, 39.8, 41.3, 0, 0, 100, sync = false },
        { 1305127, 60.4, 61.1, 60.5, 60.8, 100, sync = false },
    },
    ["barrow_deeps/deepscar_matriarch"] = {  -- 28 Kaempfe
        { 1302623, 8.2, 8.6, 9.7, 19.5, 100, sync = false },
        { 1302987, 10.8, 12.1, 8.5, 19.4, 100, sync = false },
        { 1302770, 15.5, 16, 21.4, 32.9, 100, sync = false },
        { 1302882, 33, 44.8, 50.6, 51.1, 100, sync = false },
        { 1304936, 43, 54.8, 47.2, 51.1, 100, sync = false },
    },
    ["barrow_deeps/elder_tangleclaw"] = {  -- 30 Kaempfe
        { 1302131, 4.7, 6.2, 13.3, 15.8, 100, sync = false },
        { 1298801, 13.2, 14.7, 0, 0, 100, sync = false },
    },
    ["barrow_deeps/khalith_dreadspinner"] = {  -- 29 Kaempfe
        { 1308207, 0, 0.1, 21, 21.1, 100, sync = false },
    },
    ["barrow_deeps/well_of_sorrow"] = {  -- 30 Kaempfe
        { 1311134, 10.5, 11, 30.3, 30.8, 100, sync = false },
        { 1293599, 15.8, 20.5, 15.8, 20.9, 100, sync = false },
        { 1293569, 21, 24.3, 23.1, 31.6, 100, sync = false },
    },
    ["blackfathom_deeps/akumai"] = {  -- 8 Kaempfe
        { 3815, 3.5, 13.9, 0, 0, 88 },
        { 3490, 15.5, 23, 0, 0, 100 },
    },
    ["blackfathom_deeps/gelihast"] = {  -- 7 Kaempfe
        { 6533, 3.5, 8.7, 7.3, 15.2, 100 },
    },
    ["blackfathom_deeps/ghamoora"] = {  -- 6 Kaempfe
        { 5568, 2.5, 9.7, 10.5, 15.9, 100 },
    },
    ["blackfathom_deeps/lady_sarevess"] = {  -- 6 Kaempfe
        { 865, 1.6, 20.8, 0, 0, 67 },
    },
    ["blackfathom_deeps/old_serrakis"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["blackfathom_deeps/twilight_lord_kelris"] = {  -- 8 Kaempfe
        { 8399, 6.1, 14.5, 25.9, 30.5, 88 },
    },
    ["blackmaw_hold/blackmaw_behemoth"] = {  -- 30 Kaempfe
        { 1245119, 10.6, 11, 0, 0, 100 },
        { 1245164, 13, 15.5, 11, 18.3, 100 },
        { 1244484, 20.2, 26.7, 27.8, 30.3, 100 },
        { 1245154, 28.2, 48.1, 15.8, 19.7, 100 },
    },
    ["blackmaw_hold/bonesnout_the_unbroken"] = {  -- 30 Kaempfe
        { 5568, 6, 12.4, 6, 9.8, 100 },
        { 1244416, 9.3, 12.2, 15.8, 20.6, 100 },
    },
    ["blackmaw_hold/elder_shaman_bloodmane"] = {  -- 21 Kaempfe
        { 1245338, 0, 0, 0, 0, 100 },
        { 1245324, 11.9, 14.6, 0, 0, 100 },
        { 1245883, 15.5, 17.2, 0, 0, 100 },
    },
    ["blackmaw_hold/impaan_the_imprisoner"] = {  -- 30 Kaempfe
        { 1243312, 11.9, 23, 0, 0, 100 },
    },
    ["blackmaw_hold/moontouched_wanderer"] = { n = 15 },  -- gemessen, keine feste Zeit
    ["blackmaw_hold/unbound_spirit"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackmaw_hold/varrox_bleakhoof"] = {  -- 30 Kaempfe
        { 1246362, 10.1, 11.1, 0, 0, 100 },
        { 1246456, 12.5, 13.5, 0, 0, 100 },
        { 9081, 21.6, 28.4, 0, 0, 100 },
    },
    ["blackmaw_hold/withermaw"] = {  -- 30 Kaempfe
        { 1242907, 3.6, 5.2, 7.2, 8.7, 100 },
        { 1242884, 8.7, 13, 0, 0, 100 },
    },
    ["blackrock_depths/ambassador_flamelash"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/baelgar"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/dagran_thaurissan"] = {  -- 30 Kaempfe
        { 15587, 4.7, 12.1, 6.1, 14.3, 87 },
        { 15636, 9.9, 20.5, 18.2, 28.1, 100 },
    },
    ["blackrock_depths/fineous_darkvire"] = {  -- 30 Kaempfe
        { 8258, 2.4, 12.8, 0, 0, 100 },
        { 11978, 5.2, 19, 0, 0, 100 },
        { 13953, 8.1, 20.5, 0, 0, 100 },
        { 15346, 13.5, 26.4, 0, 0, 82 },
        { 15493, 14.1, 34, 0, 0, 100 },
    },
    ["blackrock_depths/general_angerforge"] = {  -- 30 Kaempfe
        { 15572, 5.3, 16.6, 4.8, 10.5, 100 },
    },
    ["blackrock_depths/golem_lord_argelmach"] = {  -- 30 Kaempfe
        { 15305, 6.1, 19.4, 9.6, 18.2, 100 },
        { 15605, 9.6, 23.1, 7.3, 15.7, 100 },
    },
    ["blackrock_depths/high_interrogator_gerstahn"] = {  -- 30 Kaempfe
        { 14032, 3.8, 12.7, 0, 0, 83 },
        { 14033, 7.7, 17.1, 0, 0, 100 },
        { 13704, 10.9, 24.8, 0, 0, 50 },
    },
    ["blackrock_depths/houndmaster_grebmar"] = {  -- 24 Kaempfe
        { 13730, 4.8, 12.9, 0, 0, 100 },
        { 21049, 5.2, 12, 0, 0, 83 },
        { 15615, 8.1, 19.4, 0, 0, 62 },
    },
    ["blackrock_depths/hurley_blackbreath"] = {  -- 30 Kaempfe
        { 9573, 6.9, 10.9, 10.3, 17.6, 100 },
    },
    ["blackrock_depths/lord_incendius"] = {  -- 30 Kaempfe
        { 13900, 0, 3.5, 0, 0, 100 },
        { 26977, 5.2, 19.5, 0, 0, 83 },
        { 14099, 10.7, 19.2, 0, 0, 67 },
    },
    ["blackrock_depths/lord_roccor"] = {  -- 30 Kaempfe
        { 13729, 4.8, 18.5, 0, 0, 77 },
        { 13728, 5.8, 17.2, 0, 0, 83 },
        { 6524, 8.2, 16.4, 0, 0, 83 },
    },
    ["blackrock_depths/magmus"] = {  -- 30 Kaempfe
        { 15668, 5, 14.3, 6.1, 14.6, 100 },
    },
    ["blackrock_depths/panzor"] = { n = 10 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/phalanx"] = {  -- 30 Kaempfe
        { 14099, 7.3, 19.1, 0, 0, 80 },
        { 15588, 7.3, 13.4, 0, 0, 70 },
        { 15285, 11, 19.5, 0, 0, 73 },
    },
    ["blackrock_depths/plugger_spazzring"] = {  -- 30 Kaempfe
        { 12739, 0, 4.6, 0, 0, 100 },
    },
    ["blackrock_depths/pyromancer_loregrain"] = {  -- 30 Kaempfe
        { 15095, 0, 3.4, 0, 0, 100 },
    },
    ["blackrock_depths/ribbly_screwspigot"] = {  -- 30 Kaempfe
        { 12540, 4.7, 11.9, 0, 0, 80 },
        { 9080, 6.2, 17.1, 0, 0, 83 },
    },
    ["blackrock_depths/ring_of_law"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/the_seven"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/warder_stilgiss"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/watchman_doomgrip"] = {  -- 23 Kaempfe
        { 11971, 5.8, 15.5, 7.1, 15.9, 100 },
    },
    ["city_of_dalaran/arcane_anomaly"] = {  -- 13 Kaempfe
        { 1240682, 6.3, 17.4, 12.1, 17.8, 100 },
        { 1241501, 10.6, 13, 18.3, 20.5, 100 },
    },
    ["city_of_dalaran/arcanic_enigma"] = {  -- 12 Kaempfe
        { 8988, 5.1, 6.1, 37, 37.6, 100 },
        { 1240869, 10.2, 11.2, 16.9, 18.2, 100 },
        { 1304455, 10.5, 11.2, 15.5, 16, 100 },
    },
    ["city_of_dalaran/atrexis"] = {  -- 15 Kaempfe
        { 1303266, 3.6, 6.1, 15.7, 16.1, 100 },
        { 1303264, 10.5, 11.1, 12.3, 14.4, 100 },
        { 6713, 15.9, 17.8, 0, 0, 100 },
    },
    ["city_of_dalaran/fel_ancient"] = {  -- 11 Kaempfe
        { 1240688, 5.2, 6, 15.7, 15.9, 100 },
        { 1240687, 7, 10, 10.7, 11.4, 100 },
        { 1240692, 15.5, 16.1, 0, 0, 100 },
    },
    ["city_of_dalaran/lyn_the_ignored"] = {  -- 10 Kaempfe
        { 17228, 5.7, 6.1, 10.8, 11.4, 100 },
        { 1304473, 7.3, 14.6, 0, 0, 100 },
        { 1303266, 10.8, 11, 20.5, 21.9, 100 },
    },
    ["city_of_dalaran/mana_devourer"] = {  -- 13 Kaempfe
        { 1240738, 5.1, 6.1, 10.9, 17, 100 },
        { 1240750, 20.2, 20.8, 17.1, 18.2, 100 },
    },
    ["city_of_dalaran/shade_of_the_archmage"] = {  -- 11 Kaempfe
        { 1304398, 6.9, 14.5, 10.9, 20.3, 100 },
        { 1241515, 10.6, 12.1, 22.7, 24.3, 100 },
        { 1303350, 20.6, 21.8, 31.6, 34.2, 100 },
        { 1303598, 42.2, 46.1, 0, 0, 100 },
        { 1303599, 44.5, 48.7, 0, 0, 100 },
    },
    ["city_of_dalaran/unstable_sentinel"] = {  -- 11 Kaempfe
        { 16169, 5.9, 9.3, 11.1, 15.4, 100 },
        { 1241329, 10.1, 11.6, 0, 0, 100 },
    },
    ["dire_maul/alzzin"] = {  -- 30 Kaempfe
        { 22662, 2, 10.7, 0, 0, 100 },
        { 22661, 2.4, 11.7, 0, 0, 100 },
        { 7948, 20.6, 34.7, 0, 0, 50 },
    },
    ["dire_maul/captain_kromcrush"] = {  -- 30 Kaempfe
        { 22859, 7.4, 14.4, 7.1, 13.3, 100 },
    },
    ["dire_maul/guard_fengus"] = {  -- 30 Kaempfe
        { 15749, 0, 6, 13.8, 26.7, 100 },
        { 15580, 8.8, 19.6, 0, 0, 100 },
        { 8269, 12.9, 28, 0, 0, 100 },
    },
    ["dire_maul/guard_moldar"] = {  -- 30 Kaempfe
        { 15749, 0, 11.4, 0, 0, 100 },
        { 11972, 8.6, 20.1, 0, 0, 77 },
        { 8269, 14.1, 20.6, 0, 0, 100 },
    },
    ["dire_maul/guard_slipkik"] = {  -- 30 Kaempfe
        { 15749, 0, 12.6, 13.3, 25.1, 100 },
        { 11972, 7.3, 16, 0, 0, 80 },
        { 15580, 8.8, 21.7, 0, 0, 100 },
        { 8269, 13.1, 32.9, 0, 0, 100 },
        { 10101, 14.1, 24.1, 0, 0, 77 },
    },
    ["dire_maul/hydrospawn"] = {  -- 30 Kaempfe
        { 22419, 7.1, 17.1, 14.3, 23.6, 100 },
        { 22421, 7.3, 14.4, 0, 0, 100 },
        { 22714, 14.4, 32, 0, 0, 100 },
    },
    ["dire_maul/illyanna_ravenoak"] = {  -- 30 Kaempfe
        { 22908, 14.5, 25.2, 0, 0, 77 },
    },
    ["dire_maul/immolthar"] = {  -- 30 Kaempfe
        { 22899, 1.6, 14.6, 8.4, 14.6, 100 },
    },
    ["dire_maul/king_gordok"] = {  -- 30 Kaempfe
        { 22886, 8.3, 20.9, 0, 0, 100 },
        { 16727, 8.5, 27.4, 0, 0, 77 },
    },
    ["dire_maul/lethtendris"] = {  -- 30 Kaempfe
        { 12742, 0, 15, 0, 0, 83 },
        { 22709, 0, 8.7, 0, 0, 80 },
    },
    ["dire_maul/magister_kalendris"] = {  -- 30 Kaempfe
        { 17287, 0, 10.8, 0, 0, 100 },
    },
    ["dire_maul/prince_tortheldrin"] = {  -- 30 Kaempfe
        { 22995, 0, 1.2, 0, 0, 67 },
        { 3391, 3.5, 7.4, 0, 0, 100 },
        { 1270782, 23.4, 34.4, 0, 0, 100 },
    },
    ["dire_maul/stomper_kreeg"] = {  -- 26 Kaempfe
        { 15577, 7.9, 19.4, 0, 0, 100 },
        { 16740, 10.1, 17.8, 0, 0, 100 },
    },
    ["dire_maul/tendris_warpwood"] = {  -- 30 Kaempfe
        { 22994, 0, 0.6, 0, 0, 53 },
        { 5568, 7.9, 15.1, 7.9, 14.5, 100 },
        { 22916, 8.6, 19.6, 0, 0, 100 },
        { 22924, 12, 26.7, 0, 0, 100 },
    },
    ["dire_maul/tsuzee"] = {  -- 5 Kaempfe
        { 15581, 3.6, 9.6, 14.5, 16.3, 80 },
        { 12540, 4.7, 15.6, 18.1, 19.4, 100 },
        { 21060, 8.4, 13.9, 0, 0, 60 },
    },
    ["dire_maul/zevrim_thornhoof"] = {  -- 30 Kaempfe
        { 22478, 4.8, 12.4, 0, 0, 100 },
    },
    ["drowned_city/captain_dreadrise"] = {  -- 14 Kaempfe
        { 1282842, 8.6, 12.1, 0, 0, 100 },
        { 1282860, 12, 15.3, 13.4, 15.7, 100 },
    },
    ["drowned_city/minloth"] = {  -- 15 Kaempfe
        { 1283250, 3.4, 3.9, 9.9, 11, 100 },
        { 1283295, 16.8, 25.4, 0, 0, 100 },
        { 1283313, 27.7, 36.3, 15.7, 15.8, 100 },
        { 1313471, 30.2, 38.4, 0, 0, 100 },
        { 1283327, 36.6, 46, 0, 0, 100 },
    },
    ["drowned_city/primeval_elemental"] = {  -- 10 Kaempfe
        { 1290980, 11, 14.6, 0, 0, 100 },
    },
    ["drowned_city/vartaka"] = {  -- 14 Kaempfe
        { 15284, 2.4, 7, 7.2, 9.5, 100 },
        { 1282615, 15.8, 20.3, 15.8, 19.9, 100 },
    },
    ["drowned_city/zulalai"] = {  -- 15 Kaempfe
        { 1282504, 6, 10.4, 18.2, 20.9, 100 },
        { 1282519, 12.2, 15.1, 10.9, 15.8, 100 },
        { 1282511, 14.9, 22.1, 0, 0, 100 },
    },
    ["excavation_site/relic_guardian"] = {  -- 14 Kaempfe
        { 8374, 2, 5.9, 6.6, 17.5, 100 },
        { 8078, 12.3, 21.4, 17.1, 25.7, 100 },
        { 10101, 12.7, 26.1, 0, 0, 100 },
    },
    ["excavation_site/saltspine"] = {  -- 11 Kaempfe
        { 3604, 5.6, 14.9, 0, 0, 100 },
        { 1316382, 6.2, 14.7, 17.9, 29.3, 100 },
    },
    ["excavation_site/shadetooth"] = {  -- 14 Kaempfe
        { 13445, 6.2, 16, 14.2, 23.1, 100 },
        { 14100, 10.3, 15.6, 20.8, 27.9, 100 },
    },
    ["gnomeregan/crowd_pummeler"] = {  -- 14 Kaempfe
        { 5568, 8.2, 19.7, 0, 0, 50 },
        { 8374, 9, 16, 0, 0, 64 },
    },
    ["gnomeregan/electrocutioner"] = {  -- 8 Kaempfe
        { 11082, 11.7, 17.2, 0, 0, 88 },
    },
    ["gnomeregan/grubbis"] = { n = 8 },  -- gemessen, keine feste Zeit
    ["gnomeregan/thermaplugg"] = {  -- 10 Kaempfe
        { 10101, 11.4, 16.6, 0, 0, 60 },
    },
    ["gnomeregan/viscous_fallout"] = { n = 8 },  -- gemessen, keine feste Zeit
    ["hall_of_thanes/durgen_dirgehammer"] = {  -- 8 Kaempfe
        { 11977, 4.3, 9.9, 18.2, 21.9, 75 },
        { 25710, 8.5, 12.9, 8, 10.1, 100 },
    },
    ["hall_of_thanes/faldrim_anvilmar"] = {  -- 9 Kaempfe
        { 1292602, 6.2, 14.9, 0, 0, 89 },
        { 13860, 6.6, 8.6, 0, 0, 89 },
    },
    ["hall_of_thanes/magmatus"] = {  -- 9 Kaempfe
        { 11970, 4.4, 8.4, 7.7, 11.8, 100 },
        { 1293228, 8.5, 12, 0, 0, 100 },
    },
    ["hall_of_thanes/plunder"] = {  -- 8 Kaempfe
        { 11130, 6.7, 8.9, 15.4, 17.1, 86 },
        { 22911, 8.9, 15.2, 20.8, 25.5, 100 },
        { 21055, 11.7, 14.4, 0, 0, 100 },
    },
    ["hyjal_summit/anara_chillwind"] = {  -- 28 Kaempfe
        { 1271351, 5.6, 13, 21.8, 24.3, 100, sync = false },
        { 1270650, 8.2, 10.9, 0, 0, 100, sync = false },
        { 1286114, 15.5, 18.6, 18, 18.3, 100, sync = false },
        { 1271632, 60.3, 61.6, 0, 0, 100, sync = false },
        { 1271352, 80.9, 82.2, 31.5, 31.6, 100, sync = false },
        { 1270651, 90.6, 91.9, 31.5, 31.7, 100, sync = false },
    },
    ["hyjal_summit/ancient_of_decay"] = {  -- 29 Kaempfe
        { 1258747, 9.7, 13.2, 9.7, 19.4, 100, sync = false },
        { 1258572, 15.4, 16, 16, 21.8, 100, sync = false },
    },
    ["hyjal_summit/bandalar"] = {  -- 29 Kaempfe
        { 1250494, 11, 15.4, 17.8, 21.8, 100, sync = false },
        { 1250316, 20.3, 20.9, 60.3, 60.9, 100, sync = false },
        { 1250381, 45.2, 46.1, 60.3, 60.9, 100, sync = false },
        { 1250387, 48.8, 49.8, 60.5, 60.9, 100, sync = false },
    },
    ["hyjal_summit/council_of_thorns"] = {  -- 28 Kaempfe
        { 1280669, 3.4, 3.7, 6, 7.3, 100, sync = false },
        { 1289136, 5.1, 6.1, 70.3, 70.7, 100, sync = false },
    },
    ["hyjal_summit/elder_minderel"] = { n = 29 },  -- gemessen, keine feste Zeit
    ["hyjal_summit/gharalis_the_abyssal"] = {  -- 29 Kaempfe
        { 1263726, 8.1, 8.6, 0, 0, 100, sync = false },
        { 1263086, 11.8, 12.4, 0, 0, 100, sync = false },
        { 1298627, 14.2, 15.4, 0, 0, 100, sync = false },
        { 1263129, 20.3, 20.9, 0, 0, 100, sync = false },
        { 1287664, 85.7, 99.2, 0, 0, 83, sync = false },
    },
    ["hyjal_summit/kathris_the_haunted"] = {  -- 29 Kaempfe
        { 1269404, 4.7, 5.8, 0, 0, 100, sync = false },
        { 1269546, 6.9, 7.7, 0, 0, 100, sync = false },
        { 1269872, 20.6, 25.2, 0, 0, 100, sync = false },
        { 1270498, 37.8, 47.4, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/nythus_the_dreambound"] = {  -- 30 Kaempfe
        { 1270257, 0, 0, 0, 0, 80, sync = false },
        { 1296416, 8.5, 10.7, 14.2, 19, 100, sync = false },
        { 1315237, 13.2, 14.5, 17, 19.9, 100, sync = false },
        { 1270643, 48.6, 53.7, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/old_gloomlurker"] = {  -- 30 Kaempfe
        { 1271848, 15.8, 19.5, 15.8, 20.6, 100, sync = false },
        { 1315307, 30.3, 30.7, 43.6, 43.8, 100, sync = false },
    },
    ["hyjal_summit/sylvesteris_dusksong"] = {  -- 30 Kaempfe
        { 1272804, 0, 0, 0, 0, 100, sync = false },
        { 1272758, 8.5, 12.6, 8.9, 14.6, 100, sync = false },
        { 1272794, 48.3, 59.5, 0, 0, 100, sync = false },
        { 1272982, 59.5, 72.5, 9.7, 12.2, 100, sync = false },
    },
    ["hyjal_summit/the_wild_king"] = {  -- 22 Kaempfe
        { 1269047, 119.9, 139.8, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/time_lost_battalion"] = {  -- 30 Kaempfe
        { 1290793, 5.7, 13.8, 0, 0, 100, sync = false },
        { 1290729, 10.6, 19.8, 0, 0, 100, sync = false },
        { 1291019, 30.2, 37.5, 0, 0, 100, sync = false },
        { 1313152, 41.4, 55.9, 0, 0, 100, sync = false },
        { 1291080, 51.9, 64.4, 0, 0, 100, sync = false },
        { 1291107, 61.5, 77.8, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/tracker_stillwind"] = {  -- 29 Kaempfe
        { 1287976, 7.6, 16.1, 0, 0, 100, sync = false },
        { 1293958, 10.5, 12, 0, 0, 100, sync = false },
        { 1294274, 45.3, 46.2, 91, 92.3, 100, sync = false },
        { 1288850, 52, 55.4, 0, 0, 100, sync = false },
        { 1285990, 56.2, 57.1, 0, 0, 100, sync = false },
        { 1288908, 61, 61.9, 0, 0, 100, sync = false },
    },
    ["kroldok_stronghold/bossman_toof"] = {  -- 19 Kaempfe
        { 16856, 4.2, 6.9, 10.9, 14.7, 100 },
        { 16244, 6.7, 11.9, 0, 0, 100 },
        { 15548, 10.1, 15.1, 0, 0, 89 },
    },
    ["kroldok_stronghold/nargurk"] = {  -- 17 Kaempfe
        { 1280356, 4.5, 8.4, 16.5, 30.1, 100 },
        { 1280259, 11.3, 14.9, 28.4, 30.6, 88 },
    },
    ["kroldok_stronghold/overlord_mugg"] = { n = 20 },  -- gemessen, keine feste Zeit
    ["kroldok_stronghold/slavecrusher_grox"] = {  -- 24 Kaempfe
        { 11428, 4, 7.1, 14.6, 18.1, 100 },
        { 1280085, 4.2, 8.3, 16.3, 18.2, 100 },
        { 21049, 12.5, 21.4, 0, 0, 100 },
    },
    ["kroldok_stronghold/twilight_commander_zarmok"] = {  -- 20 Kaempfe
        { 12057, 6.9, 11.1, 7, 9.4, 100 },
    },
    ["kroldok_stronghold/war_handler_ashka"] = {  -- 20 Kaempfe
        { 9128, 0, 1.3, 0, 0, 100 },
        { 12057, 5, 7.6, 6.7, 10.2, 100 },
        { 1282076, 9.3, 12.2, 0, 0, 100 },
    },
    ["lower_blackrock_spire/gizrul"] = {  -- 30 Kaempfe
        { 16128, 9.6, 20.6, 13.2, 22.3, 100 },
    },
    ["lower_blackrock_spire/halycon"] = {  -- 30 Kaempfe
        { 3391, 2.4, 14.6, 7.3, 15.5, 100 },
    },
    ["lower_blackrock_spire/highlord_omokk"] = {  -- 30 Kaempfe
        { 10101, 9.3, 20.7, 12.6, 18.3, 100 },
    },
    ["lower_blackrock_spire/mor_grayhoof"] = { n = 3 },  -- gemessen, keine feste Zeit
    ["lower_blackrock_spire/mother_smolderweb"] = {  -- 30 Kaempfe
        { 16104, 7.3, 16.8, 8.6, 19.1, 87 },
        { 16468, 14.1, 28.9, 0, 0, 70 },
    },
    ["lower_blackrock_spire/overlord_wyrmthalak"] = {  -- 30 Kaempfe
        { 15663, 8.2, 23.6, 8, 15.8, 80 },
        { 12887, 9, 23.4, 0, 0, 83 },
    },
    ["lower_blackrock_spire/quartermaster_zigris"] = {  -- 30 Kaempfe
        { 16497, 8.3, 20.5, 10, 20.7, 100 },
        { 15609, 9.9, 21.8, 13.9, 27.3, 100 },
    },
    ["lower_blackrock_spire/shadow_hunter_voshgajin"] = {  -- 30 Kaempfe
        { 16097, 6.1, 12.6, 15.8, 24.6, 100 },
        { 16098, 12.7, 29.6, 0, 0, 100 },
    },
    ["lower_blackrock_spire/urok_doomhowl"] = {  -- 30 Kaempfe
        { 16509, 7, 25.1, 9.4, 22.7, 80 },
        { 15580, 9.5, 21.9, 9.4, 21.4, 83 },
        { 16508, 11.5, 25.9, 19.4, 27.7, 69 },
    },
    ["lower_blackrock_spire/war_master_voone"] = {  -- 30 Kaempfe
        { 3391, 5, 8.8, 0, 0, 83 },
        { 16075, 8.6, 20.6, 3.7, 8.6, 100 },
    },
    ["maraudon/celebras"] = {  -- 12 Kaempfe
        { 21807, 0, 4.3, 0, 0, 100 },
    },
    ["maraudon/landslide"] = {  -- 30 Kaempfe
        { 5568, 8.2, 26.6, 0, 0, 100 },
        { 21808, 11.8, 25.4, 0, 0, 100 },
    },
    ["maraudon/lord_vyletongue"] = {  -- 12 Kaempfe
        { 21390, 0, 5.2, 0, 0, 100 },
        { 16100, 0.7, 16.3, 0, 0, 67 },
        { 21655, 6, 12.2, 8.2, 15.5, 100 },
        { 7964, 10.1, 17.8, 0, 0, 100 },
    },
    ["maraudon/noxxion"] = {  -- 12 Kaempfe
        { 21687, 7.1, 15.6, 7.3, 14.6, 100 },
    },
    ["maraudon/princess_theradras"] = {  -- 30 Kaempfe
        { 21832, 6.4, 22.3, 0, 0, 100 },
        { 3391, 7.1, 15.9, 7.3, 17.1, 100 },
    },
    ["maraudon/razorlash"] = {  -- 11 Kaempfe
        { 11427, 9.6, 14.3, 0, 0, 100 },
    },
    ["maraudon/rotgrip"] = { n = 4 },  -- gemessen, keine feste Zeit
    ["maraudon/tinkerer_gizlock"] = {  -- 30 Kaempfe
        { 9143, 0.6, 14.3, 0, 0, 100 },
    },
    ["onyxias_hort/onyxia"] = {  -- 30 Kaempfe
        { 19983, 3.9, 7.2, 0, 0, 100, sync = false },
        { 18435, 12.1, 20.4, 0, 0, 100, sync = false },
        { 15847, 15.7, 20.6, 0, 0, 100, sync = false },
    },
    ["ragefire_chasm/bazzalan"] = {  -- 11 Kaempfe
        { 14873, 5.5, 15.7, 5.1, 8.5, 100 },
    },
    ["ragefire_chasm/jergosh"] = {  -- 7 Kaempfe
        { 18267, 4.1, 13.8, 8.5, 15.3, 100 },
        { 20800, 4.8, 13, 6.1, 11.5, 100 },
    },
    ["ragefire_chasm/oggleflint"] = {  -- 12 Kaempfe
        { 5532, 6.3, 9.4, 8, 11.8, 100 },
    },
    ["ragefire_chasm/taragaman"] = {  -- 12 Kaempfe
        { 11970, 5.6, 16.8, 0, 0, 100 },
        { 18072, 8, 20.9, 7, 9.7, 100 },
    },
    ["razorfen_downs/amnennar"] = {  -- 13 Kaempfe
        { 15530, 0, 0, 0, 0, 100 },
    },
    ["razorfen_downs/glutton"] = { n = 14 },  -- gemessen, keine feste Zeit
    ["razorfen_downs/mordresh"] = {  -- 13 Kaempfe
        { 12470, 7.7, 23.1, 7.3, 19.3, 100 },
    },
    ["razorfen_downs/plaguemaw"] = {  -- 10 Kaempfe
        { 12946, 4.8, 8.8, 11, 20.5, 100 },
    },
    ["razorfen_downs/tutenkash"] = {  -- 16 Kaempfe
        { 12252, 4.7, 13.6, 14.6, 20.9, 100 },
    },
    ["razorfen_kraul/agathelos"] = {  -- 11 Kaempfe
        { 8285, 8.2, 12.3, 0, 0, 100 },
    },
    ["razorfen_kraul/aggem_thorncurse"] = {  -- 10 Kaempfe
        { 8286, 3.6, 10.2, 0, 0, 100 },
        { 14900, 4.9, 14.7, 0, 0, 50 },
    },
    ["razorfen_kraul/charlga_razorflank"] = {  -- 12 Kaempfe
        { 8361, 7, 22.8, 0, 0, 100 },
        { 6077, 10.6, 23, 0, 0, 100 },
    },
    ["razorfen_kraul/death_speaker_jargba"] = {  -- 11 Kaempfe
        { 14515, 7.8, 17, 0, 0, 100 },
    },
    ["razorfen_kraul/overlord_ramtusk"] = {  -- 11 Kaempfe
        { 15548, 7.3, 15.5, 0, 0, 100 },
    },
    ["razorfen_kraul/roogug"] = { n = 9 },  -- gemessen, keine feste Zeit
    ["ruins_of_lordaeron/bjork"] = {  -- 6 Kaempfe
        { 14099, 6.3, 17.2, 5.9, 13.5, 83 },
        { 1301635, 13, 20.2, 0, 0, 100 },
    },
    ["ruins_of_lordaeron/rathmael"] = {  -- 7 Kaempfe
        { 18399, 12.3, 17.8, 0, 0, 83 },
    },
    ["ruins_of_lordaeron/the_abandoned"] = {  -- 6 Kaempfe
        { 14907, 3.3, 9.9, 0, 0, 67 },
        { 1266011, 5, 13.4, 9.8, 15.8, 60 },
    },
    ["ruins_of_lordaeron/the_butcher"] = {  -- 6 Kaempfe
        { 5568, 5.3, 19.3, 0, 0, 100 },
        { 17307, 10.7, 14.2, 17.1, 20.6, 75 },
    },
    ["ruins_of_lordaeron/viktor_the_vile"] = {  -- 6 Kaempfe
        { 3358, 10.9, 23.2, 0, 0, 100 },
    },
    ["ruins_of_lordaeron/witherfang"] = {  -- 7 Kaempfe
        { 3358, 6.3, 21.2, 0, 0, 71 },
    },
    ["scarlet_monastery/arcanist_doan"] = {  -- 15 Kaempfe
        { 9433, 1, 6.1, 0, 0, 100 },
        { 9435, 14.5, 27.1, 0, 0, 100 },
    },
    ["scarlet_monastery/bloodmage_thalnos"] = {  -- 12 Kaempfe
        { 9613, 0, 0, 0, 0, 100 },
        { 8053, 4, 19.1, 0, 0, 100 },
        { 12470, 7.5, 17.5, 8, 15.8, 100 },
        { 8814, 9, 25.5, 0, 0, 100 },
    },
    ["scarlet_monastery/herod"] = {  -- 19 Kaempfe
        { 8989, 10.8, 14.7, 15.9, 23.2, 100 },
    },
    ["scarlet_monastery/high_inquisitor_fairbanks"] = {  -- 18 Kaempfe
        { 8282, 2.6, 22.6, 0, 0, 89 },
        { 15090, 4.2, 15.1, 0, 0, 89 },
        { 12039, 12.4, 23.5, 0, 0, 78 },
        { 11647, 19.6, 32.6, 0, 0, 77 },
    },
    ["scarlet_monastery/houndmaster_loksey"] = {  -- 13 Kaempfe
        { 6742, 8.1, 22.8, 0, 0, 100 },
    },
    ["scarlet_monastery/interrogator_vishas"] = {  -- 11 Kaempfe
        { 2767, 2.4, 9.1, 6.4, 15.8, 100 },
    },
    ["scarlet_monastery/whitemane"] = { n = 19 },  -- gemessen, keine feste Zeit
    ["scholomance/blood_steward"] = { n = 13 },  -- gemessen, keine feste Zeit
    ["scholomance/darkmaster_gandling"] = {  -- 30 Kaempfe
        { 17950, 8.5, 25.6, 0, 0, 100 },
    },
    ["scholomance/darkreaver"] = {  -- 17 Kaempfe
        { 17393, 12.2, 28.6, 0, 0, 100 },
        { 429688, 16.6, 34.6, 0, 0, 88 },
    },
    ["scholomance/instructor_malicia"] = {  -- 30 Kaempfe
        { 13747, 7.3, 23.5, 13.4, 24.3, 100 },
        { 17843, 9.6, 25, 15.9, 26.9, 100 },
        { 18376, 13.5, 26.8, 0, 0, 100 },
    },
    ["scholomance/jandice_barov"] = {  -- 30 Kaempfe
        { 17773, 9.7, 25.2, 0, 0, 100 },
        { 16098, 9.8, 29.6, 0, 0, 100 },
    },
    ["scholomance/kirtonos"] = {  -- 30 Kaempfe
        { 8379, 8.6, 24.7, 10.1, 18.2, 100 },
        { 12882, 9.7, 24.3, 8.6, 18.4, 100 },
    },
    ["scholomance/lady_illucia_barov"] = {  -- 30 Kaempfe
        { 14515, 3.7, 20.6, 0, 0, 100 },
        { 12542, 8, 27.3, 9.7, 21.4, 100 },
    },
    ["scholomance/lord_alexei_barov"] = {  -- 30 Kaempfe
        { 17820, 7.4, 17.8, 12.1, 19.6, 100 },
    },
    ["scholomance/lorekeeper_polkelt"] = {  -- 30 Kaempfe
        { 18149, 8.3, 26.4, 0, 0, 87 },
        { 8245, 11.7, 26.2, 0, 0, 100 },
    },
    ["scholomance/marduk_blackpool"] = {  -- 30 Kaempfe
        { 15754, 8.4, 18.9, 8.8, 15, 100 },
    },
    ["scholomance/ras_frostwhisper"] = {  -- 30 Kaempfe
        { 12096, 11.9, 31.1, 0, 0, 100 },
    },
    ["scholomance/rattlegore"] = {  -- 30 Kaempfe
        { 10101, 7.5, 20.8, 7, 18.4, 100 },
    },
    ["scholomance/the_ravenian"] = {  -- 30 Kaempfe
        { 15550, 2.7, 17.3, 0, 0, 100 },
    },
    ["scholomance/theolen_krastinov"] = {  -- 30 Kaempfe
        { 18103, 9.5, 21, 8.5, 17.1, 100 },
        { 8269, 14.5, 25.5, 0, 0, 100 },
    },
    ["scholomance/vectus"] = {  -- 30 Kaempfe
        { 18399, 0, 6.3, 0, 0, 100 },
    },
    ["shadowfang_keep/archmage_arugal"] = {  -- 9 Kaempfe
        { 7803, 3.1, 16.1, 0, 0, 89 },
        { 7621, 18.7, 27.2, 0, 0, 75 },
    },
    ["shadowfang_keep/arugals_voidwalker"] = { n = 9 },  -- gemessen, keine feste Zeit
    ["shadowfang_keep/baron_silverlaine"] = {  -- 9 Kaempfe
        { 7068, 0, 5.5, 0, 0, 100 },
    },
    ["shadowfang_keep/commander_springvale"] = {  -- 8 Kaempfe
        { 5588, 3.3, 10.4, 0, 0, 100 },
        { 1026, 6.3, 24.8, 18.9, 23.7, 100 },
    },
    ["shadowfang_keep/deathsworn_captain"] = {  -- 3 Kaempfe
        { 5532, 2.2, 12.6, 0, 0, 100 },
        { 9080, 3, 9.9, 0, 0, 100 },
    },
    ["shadowfang_keep/fenrus"] = {  -- 9 Kaempfe
        { 7125, 5.9, 11.7, 0, 0, 100 },
    },
    ["shadowfang_keep/odo"] = {  -- 9 Kaempfe
        { 7481, 9.9, 22.2, 0, 0, 89 },
        { 7483, 14.1, 30.5, 0, 0, 89 },
        { 7484, 18.2, 35.7, 0, 0, 100 },
    },
    ["shadowfang_keep/razorclaw"] = { n = 9 },  -- gemessen, keine feste Zeit
    ["shadowfang_keep/rethilgore"] = {  -- 9 Kaempfe
        { 7295, 4.1, 14.8, 0, 0, 78 },
    },
    ["shadowfang_keep/wolf_master_nandos"] = { n = 9 },  -- gemessen, keine feste Zeit
    ["shapers_terrace/bolt"] = {  -- 30 Kaempfe
        { 1310513, 3.6, 6.5, 6, 7.7, 100 },
    },
    ["shapers_terrace/cinder"] = {  -- 30 Kaempfe
        { 1310512, 10.9, 14.5, 20.7, 24.6, 100 },
    },
    ["shapers_terrace/direhorn_matriarch"] = {  -- 30 Kaempfe
        { 1287886, 4.8, 7.5, 10.4, 14.9, 100 },
        { 1287872, 11.1, 16.4, 18.2, 22.2, 100 },
        { 1287879, 16.7, 26.1, 0, 0, 100 },
    },
    ["shapers_terrace/izharel_and_torrel"] = {  -- 30 Kaempfe
        { 1287756, 2.6, 4.1, 6.1, 9.7, 67 },
        { 15089, 6.2, 15.6, 15.8, 20, 100 },
    },
    ["shapers_terrace/nanaya"] = {  -- 30 Kaempfe
        { 1290464, 6.1, 22.4, 14.6, 25.7, 100 },
    },
    ["shapers_terrace/snowtalon"] = {  -- 30 Kaempfe
        { 1310514, 2.4, 4.8, 4.9, 8.5, 100 },
    },
    ["shapers_terrace/thunderhoof"] = {  -- 30 Kaempfe
        { 8078, 5, 11, 11, 17.1, 100 },
        { 12553, 7.4, 23.2, 16.9, 24.9, 100 },
        { 6535, 11.9, 14.8, 0, 0, 100 },
    },
    ["shapers_terrace/titanosaur"] = {  -- 30 Kaempfe
        { 1294313, 16.8, 23, 0, 0, 100 },
    },
    ["shapers_terrace/venomridge"] = {  -- 30 Kaempfe
        { 1310365, 5.9, 8.7, 16.6, 20.6, 100 },
        { 3604, 12.5, 16.1, 0, 0, 100 },
    },
    ["shapers_terrace/vitrix"] = {  -- 30 Kaempfe
        { 1312870, 3.6, 6.1, 10.9, 14.9, 100 },
        { 1312869, 7.4, 14.5, 10.9, 15.7, 100 },
    },
    ["stratholme/archivist_galford"] = {  -- 30 Kaempfe
        { 17366, 1.5, 13.2, 0, 0, 80 },
        { 17274, 4.6, 16, 0, 0, 100 },
    },
    ["stratholme/balnazzar"] = {  -- 30 Kaempfe
        { 17405, 20.5, 37.5, 0, 0, 100 },
        { 13704, 46.2, 61.7, 0, 0, 65 },
    },
    ["stratholme/baron_rivendare"] = {  -- 30 Kaempfe
        { 15754, 9.3, 29.1, 0, 0, 100 },
        { 15708, 10, 29.2, 0, 0, 100 },
    },
    ["stratholme/baroness_anastari"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["stratholme/black_guard_swordsmith"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["stratholme/cannon_master_willey"] = {  -- 30 Kaempfe
        { 16496, 0, 0, 0, 0, 80 },
        { 17279, 5.8, 6.1, 6, 6.1, 100 },
        { 10101, 7.4, 15.4, 12.1, 17.1, 100 },
    },
    ["stratholme/crimson_hammersmith"] = {  -- 30 Kaempfe
        { 17445, 10.6, 17, 0, 0, 100 },
    },
    ["stratholme/fras_siabi"] = {  -- 28 Kaempfe
        { 17294, 4.8, 15.7, 6.1, 15.1, 100 },
    },
    ["stratholme/hearthsinger_forresten"] = {  -- 30 Kaempfe
        { 16244, 6, 16.2, 0, 0, 70 },
        { 16798, 8.1, 16, 0, 0, 63 },
    },
    ["stratholme/jarien_and_sothos"] = {  -- 4 Kaempfe
        { 22575, 1.8, 8.4, 7.3, 14.8, 100 },
        { 16856, 3, 19.8, 0, 0, 100 },
        { 12169, 5.5, 6.4, 5.3, 6.1, 100 },
        { 15655, 5.5, 6.4, 14.6, 18.2, 100 },
        { 27646, 10.4, 11.3, 10.9, 11, 100 },
        { 27641, 11.2, 12.5, 0, 0, 100 },
    },
    ["stratholme/magistrate_barthilas"] = {  -- 30 Kaempfe
        { 14099, 7.6, 19.4, 0, 0, 87 },
        { 10887, 12.6, 25.3, 0, 0, 87 },
    },
    ["stratholme/maleki_the_pallid"] = {  -- 30 Kaempfe
        { 16869, 9.7, 26.5, 12.1, 24.5, 77 },
    },
    ["stratholme/malor_the_zealous"] = {  -- 30 Kaempfe
        { 12734, 6.2, 19.6, 0, 0, 83 },
        { 15493, 11.1, 24.3, 0, 0, 83 },
    },
    ["stratholme/nerubenkan"] = {  -- 30 Kaempfe
        { 4962, 5, 23.2, 7.3, 16.1, 100 },
        { 17235, 7, 10.8, 0, 0, 100 },
    },
    ["stratholme/ramstein"] = {  -- 30 Kaempfe
        { 5568, 7.1, 14.6, 10.6, 18.9, 100 },
    },
    ["stratholme/skul"] = {  -- 11 Kaempfe
        { 15230, 7, 16.9, 4.8, 11.2, 100 },
        { 15499, 7.1, 20.5, 0, 0, 100 },
    },
    ["stratholme/stonespine"] = {  -- 30 Kaempfe
        { 14331, 4.8, 14.4, 4.8, 11.2, 100 },
    },
    ["stratholme/the_unforgiven"] = {  -- 30 Kaempfe
        { 14907, 5.1, 11.5, 9.7, 14.3, 100 },
    },
    ["stratholme/timmy_the_cruel"] = {  -- 30 Kaempfe
        { 17470, 4.8, 13.9, 5.1, 10.1, 100 },
    },
    ["sunken_temple/atalalarion"] = {  -- 16 Kaempfe
        { 12887, 7.4, 18.5, 0, 0, 100 },
        { 6524, 9.8, 19.1, 0, 0, 81 },
    },
    ["sunken_temple/dreamscythe"] = {  -- 22 Kaempfe
        { 12884, 2.3, 8.5, 8.2, 14.6, 100 },
    },
    ["sunken_temple/eranikus"] = {  -- 30 Kaempfe
        { 3391, 8.5, 19.5, 8.2, 19.9, 100 },
        { 12891, 9.3, 24.5, 0, 0, 100 },
        { 12890, 11.5, 24.3, 0, 0, 100 },
    },
    ["sunken_temple/jammalan"] = {  -- 30 Kaempfe
        { 12468, 8.4, 16.3, 0, 0, 83 },
        { 12492, 9.1, 27.5, 0, 0, 80 },
        { 8376, 10.4, 20.9, 0, 0, 67 },
    },
    ["sunken_temple/morphaz"] = {  -- 30 Kaempfe
        { 12884, 1.8, 7.1, 7.3, 17.3, 100 },
        { 12882, 7.3, 18.3, 0, 0, 100 },
    },
    ["sunken_temple/weaver"] = {  -- 30 Kaempfe
        { 12884, 1.6, 7.6, 0, 0, 100 },
    },
    ["the_deadmines/captain_greenskin"] = {  -- 14 Kaempfe
        { 5208, 5, 13.2, 0, 0, 100 },
    },
    ["the_deadmines/cookie"] = {  -- 4 Kaempfe
        { 6306, 3.2, 17, 0, 0, 100 },
        { 5174, 11.8, 31.3, 0, 0, 100 },
    },
    ["the_deadmines/edwin_vancleef"] = {  -- 17 Kaempfe
        { 3391, 6.5, 11.9, 9.7, 15.8, 87 },
    },
    ["the_deadmines/gilnid"] = {  -- 17 Kaempfe
        { 5213, 3.9, 12.7, 0, 0, 100 },
    },
    ["the_deadmines/mr_smite"] = { n = 16 },  -- gemessen, keine feste Zeit
    ["the_deadmines/rhahkzor"] = {  -- 21 Kaempfe
        { 6304, 0, 8.7, 17, 22.8, 100 },
    },
    ["the_deadmines/sneeds_shredder"] = {  -- 23 Kaempfe
        { 7399, 3.3, 14, 0, 0, 78 },
        { 3603, 4.7, 18.9, 0, 0, 78 },
    },
    ["the_stockade/bazil_thredd"] = {  -- 18 Kaempfe
        { 7964, 4.5, 19.5, 0, 0, 100 },
        { 9128, 7, 15.8, 0, 0, 100 },
    },
    ["the_stockade/bruegal"] = { n = 3 },  -- gemessen, keine feste Zeit
    ["the_stockade/dextren_ward"] = {  -- 13 Kaempfe
        { 11976, 4.7, 20.5, 0, 0, 100 },
        { 19134, 5.8, 10, 0, 0, 75 },
    },
    ["the_stockade/hamhock"] = {  -- 20 Kaempfe
        { 421, 3.7, 13.8, 0, 0, 85 },
        { 6742, 7.3, 18.7, 0, 0, 89 },
    },
    ["the_stockade/kam_deepfury"] = {  -- 18 Kaempfe
        { 7164, 1.2, 6.5, 0, 0, 100 },
        { 8242, 2.4, 10.9, 0, 0, 100 },
    },
    ["the_stockade/targorr"] = {  -- 18 Kaempfe
        { 3391, 3.2, 11, 0, 0, 100 },
    },
    ["uldaman/ancient_stone_keeper"] = {  -- 30 Kaempfe
        { 10132, 7.5, 15.1, 0, 0, 100 },
    },
    ["uldaman/archaedas"] = {  -- 19 Kaempfe
        { 10252, 12.9, 28.7, 0, 0, 100 },
    },
    ["uldaman/galgann"] = {  -- 30 Kaempfe
        { 11969, 5, 19.3, 0, 0, 100 },
        { 8053, 5.7, 23.3, 0, 0, 100 },
    },
    ["uldaman/grimlok"] = {  -- 30 Kaempfe
        { 9532, 0, 5.3, 0, 0, 100 },
        { 8292, 8.3, 19.4, 8.5, 17.8, 100 },
    },
    ["uldaman/ironaya"] = {  -- 30 Kaempfe
        { 10101, 19.7, 29.9, 0, 0, 79 },
        { 11876, 21.9, 35.6, 0, 0, 70 },
    },
    ["uldaman/obsidian_sentinel"] = {  -- 30 Kaempfe
        { 10061, 4.5, 7.6, 0, 0, 100 },
    },
    ["uldaman/revelosh"] = {  -- 30 Kaempfe
        { 16006, 9.8, 27.1, 0, 0, 64 },
    },
    ["uldaman/the_lost_dwarves"] = {  -- 30 Kaempfe
        { 6268, 1.1, 9.1, 6.1, 10.4, 87 },
        { 8242, 9.3, 22.7, 9.7, 22.6, 100 },
    },
    ["upper_blackrock_spire/general_drakkisath"] = {  -- 30 Kaempfe
        { 16789, 1.2, 9.6, 0, 0, 100 },
    },
    ["upper_blackrock_spire/goraluk_anvilcrack"] = {  -- 30 Kaempfe
        { 6253, 4.5, 18, 0, 0, 87 },
        { 15580, 8.1, 19.4, 0, 0, 70 },
    },
    ["upper_blackrock_spire/jed_runewatcher"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["upper_blackrock_spire/lord_valthalak"] = {  -- 30 Kaempfe
        { 27286, 6.1, 19.4, 0, 0, 100 },
        { 27249, 10.9, 16, 10.9, 16.9, 100 },
    },
    ["upper_blackrock_spire/pyroguard_emberseer"] = {  -- 30 Kaempfe
        { 16536, 3.6, 9.6, 4.8, 12.3, 100 },
    },
    ["upper_blackrock_spire/solakar_flamewreath"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["upper_blackrock_spire/the_beast"] = {  -- 30 Kaempfe
        { 16788, 8.3, 14.5, 9.7, 16.4, 100 },
    },
    ["upper_blackrock_spire/warchief_rend_blackhand"] = {  -- 30 Kaempfe
        { 16390, 7.3, 25, 0, 0, 70 },
        { 16359, 7.5, 20, 0, 0, 77 },
        { 13736, 24.8, 40.5, 0, 0, 100 },
        { 15708, 27.6, 41.7, 0, 0, 100 },
    },
    ["wailing_caverns/kresh"] = { n = 8 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/lady_anacondra"] = {  -- 6 Kaempfe
        { 700, 0, 15.1, 0, 0, 100 },
        { 5187, 1.6, 15.8, 0, 0, 67 },
        { 8148, 3.8, 12.3, 0, 0, 83 },
    },
    ["wailing_caverns/lord_cobrahn"] = { n = 6 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/lord_pythas"] = {  -- 5 Kaempfe
        { 9532, 0, 1.2, 0, 0, 100 },
        { 8147, 3.3, 12.2, 0, 0, 60 },
    },
    ["wailing_caverns/lord_serpentis"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/mutanus"] = {  -- 5 Kaempfe
        { 8150, 0.5, 3.7, 0, 0, 100 },
        { 7967, 6.6, 12.7, 17.1, 19.5, 100 },
        { 7399, 12.6, 16.1, 0, 0, 100 },
    },
    ["wailing_caverns/skum"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/verdan"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["zulfarrak/antusul"] = {  -- 30 Kaempfe
        { 11899, 9.2, 22.9, 0, 0, 100 },
        { 11894, 9.4, 14.9, 0, 0, 100 },
        { 8376, 10.8, 16.1, 14.1, 28.2, 100 },
        { 17843, 14.2, 23.4, 0, 0, 100 },
        { 15659, 16.8, 33.1, 0, 0, 100 },
        { 11895, 36.9, 56.5, 0, 0, 89 },
    },
    ["zulfarrak/gahzrilla"] = {  -- 30 Kaempfe
        { 11902, 12.3, 31, 0, 0, 100 },
        { 11836, 12.5, 28.7, 0, 0, 100 },
    },
    ["zulfarrak/hydromancer_velratha"] = {  -- 30 Kaempfe
        { 12491, 7.7, 13.7, 0, 0, 52 },
    },
    ["zulfarrak/nekrum"] = {  -- 23 Kaempfe
        { 15537, 0, 2.2, 0, 0, 74 },
        { 8600, 10.6, 19.6, 0, 0, 83 },
    },
    ["zulfarrak/sezzziz"] = {  -- 13 Kaempfe
        { 15537, 0.1, 2.3, 0, 0, 100 },
        { 8362, 9.4, 23.6, 0, 0, 62 },
        { 12039, 10.1, 23.8, 0, 0, 54 },
    },
    ["zulfarrak/theka"] = {  -- 30 Kaempfe
        { 8600, 8.7, 20.8, 0, 0, 100 },
    },
    ["zulfarrak/ukorz"] = {  -- 30 Kaempfe
        { 7366, 0.8, 4.6, 0, 0, 100 },
        { 15623, 8.8, 16.9, 7.8, 18.2, 100 },
    },
    ["zulfarrak/zumrah"] = {  -- 30 Kaempfe
        { 12739, 0, 4.6, 0, 0, 100 },
        { 12491, 15.1, 26.1, 0, 0, 100 },
    },
}
