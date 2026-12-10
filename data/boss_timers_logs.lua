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
    ["alcaz_island_prison/blazeroar"] = {  -- 9 Kaempfe
        { 18399, 6.4, 11.7, 10.8, 17.2, 100 },
    },
    ["alcaz_island_prison/katerina_the_cleaner"] = { n = 8 },  -- gemessen, keine feste Zeit
    ["alcaz_island_prison/overseer_wrex"] = {  -- 13 Kaempfe
        { 9128, 5.9, 7.9, 0, 0, 100 },
        { 16856, 12.9, 15.4, 0, 0, 100 },
    },
    ["alcaz_island_prison/the_questioner"] = {  -- 10 Kaempfe
        { 12054, 3.6, 5.8, 17, 18.4, 100 },
    },
    ["alcaz_island_prison/tidemistress_cazass"] = {  -- 12 Kaempfe
        { 8398, 3.6, 5.7, 11, 13.4, 100 },
        { 15532, 10.6, 11.1, 15.5, 17, 100 },
        { 1271375, 13.2, 13.6, 18.2, 20.2, 100 },
    },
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
        { 1298801, 13.3, 14.7, 0, 0, 100, sync = false },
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
    ["blackfathom_deeps/gelihast"] = {  -- 3 Kaempfe
        { 6533, 4.7, 6.3, 6.3, 15.7, 100 },
    },
    ["blackfathom_deeps/old_serrakis"] = { n = 3 },  -- gemessen, keine feste Zeit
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
    ["blackmaw_hold/moontouched_wanderer"] = { n = 9 },  -- gemessen, keine feste Zeit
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
    ["blackrock_depths/ambassador_flamelash"] = { n = 20 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/baelgar"] = {  -- 20 Kaempfe
        { 13895, 8.6, 12.5, 4.8, 9.3, 100 },
    },
    ["blackrock_depths/dagran_thaurissan"] = {  -- 20 Kaempfe
        { 15587, 6.1, 13.1, 0, 0, 100 },
        { 15636, 9.3, 15, 17.1, 23.1, 100 },
        { 8362, 15.3, 30.5, 18.2, 26.9, 85 },
    },
    ["blackrock_depths/fineous_darkvire"] = {  -- 20 Kaempfe
        { 8258, 3.3, 8.6, 0, 0, 100 },
        { 11978, 6.5, 23.7, 0, 0, 60 },
        { 13953, 9.3, 18.5, 8.2, 23, 100 },
        { 15346, 12.8, 24.1, 0, 0, 100 },
        { 15493, 13.5, 27.6, 0, 0, 100 },
    },
    ["blackrock_depths/general_angerforge"] = {  -- 20 Kaempfe
        { 15572, 6.8, 14.6, 4.9, 10.1, 100 },
    },
    ["blackrock_depths/golem_lord_argelmach"] = {  -- 20 Kaempfe
        { 15305, 10.6, 19.7, 9.5, 24.3, 100 },
        { 15605, 15.7, 23.4, 8.5, 13.4, 100 },
    },
    ["blackrock_depths/high_interrogator_gerstahn"] = {  -- 20 Kaempfe
        { 14032, 3.6, 8.7, 0, 0, 100 },
        { 14033, 8.6, 15.8, 12.3, 19.5, 85 },
        { 12040, 10.8, 18.5, 9.7, 14.5, 85 },
        { 13704, 18.5, 25, 20.7, 20.7, 76 },
    },
    ["blackrock_depths/houndmaster_grebmar"] = {  -- 20 Kaempfe
        { 13730, 5.1, 13.5, 0, 0, 70 },
        { 21049, 5.3, 11.6, 4.9, 10.9, 60 },
    },
    ["blackrock_depths/hurley_blackbreath"] = {  -- 20 Kaempfe
        { 9573, 6.1, 11.9, 10.8, 14.9, 100 },
        { 14872, 9.3, 14.5, 0, 0, 100 },
    },
    ["blackrock_depths/lord_incendius"] = {  -- 20 Kaempfe
        { 13900, 0, 2.5, 0, 0, 100 },
        { 13899, 5.1, 12.2, 0, 0, 75 },
        { 14099, 10.2, 19.3, 0, 0, 75 },
    },
    ["blackrock_depths/lord_roccor"] = {  -- 20 Kaempfe
        { 13728, 4.9, 13.3, 0, 0, 70 },
        { 6524, 7.1, 14.3, 0, 0, 65 },
        { 13729, 8.4, 14.5, 0, 0, 65 },
    },
    ["blackrock_depths/magmus"] = {  -- 20 Kaempfe
        { 15668, 5.9, 8.7, 7.3, 12.2, 100 },
        { 15593, 11.9, 22.5, 0, 0, 100 },
    },
    ["blackrock_depths/panzor"] = { n = 3 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/phalanx"] = {  -- 20 Kaempfe
        { 15588, 8.4, 15.9, 9.7, 12, 85 },
        { 14099, 9.6, 25.7, 0, 0, 100 },
        { 15285, 11, 19.6, 8.5, 12.4, 100 },
    },
    ["blackrock_depths/plugger_spazzring"] = {  -- 20 Kaempfe
        { 12739, 0, 3.5, 0, 0, 80 },
        { 12742, 7.3, 17.7, 9.3, 10.9, 75 },
    },
    ["blackrock_depths/pyromancer_loregrain"] = {  -- 20 Kaempfe
        { 15038, 3.3, 10.9, 8.9, 17.1, 100 },
        { 15616, 11.4, 17.8, 0, 0, 85 },
    },
    ["blackrock_depths/ribbly_screwspigot"] = {  -- 20 Kaempfe
        { 12540, 4.5, 11.8, 0, 0, 100 },
    },
    ["blackrock_depths/ring_of_law"] = { n = 20 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/the_seven"] = {  -- 20 Kaempfe
        { 15245, 3.6, 13.3, 10.3, 17.6, 50 },
        { 12493, 4.7, 11.3, 7.3, 15.5, 50 },
        { 12742, 4.8, 14.6, 0, 0, 55 },
    },
    ["blackrock_depths/warder_stilgiss"] = {  -- 20 Kaempfe
        { 12675, 0, 2.5, 0, 0, 100 },
        { 15042, 4.6, 13.9, 7.2, 11.1, 100 },
    },
    ["blackrock_depths/watchman_doomgrip"] = {  -- 20 Kaempfe
        { 11971, 6.1, 14.6, 6.8, 18.6, 100 },
        { 15504, 18.3, 32.9, 0, 0, 100 },
    },
    ["city_of_dalaran/arcane_anomaly"] = {  -- 3 Kaempfe
        { 1240682, 7.1, 20.3, 0, 0, 100 },
        { 1241501, 9.6, 12, 18.5, 19.5, 100 },
    },
    ["city_of_dalaran/arcanic_enigma"] = {  -- 4 Kaempfe
        { 8988, 5.1, 6.1, 37.5, 37.7, 100 },
        { 1240869, 10.1, 11.2, 16.9, 18.2, 100 },
        { 1304455, 10.1, 11.2, 15.4, 16, 100 },
    },
    ["city_of_dalaran/atrexis"] = {  -- 5 Kaempfe
        { 1303266, 4.9, 6.2, 15.7, 16, 100 },
        { 1303264, 10.3, 11, 12.6, 14.6, 100 },
        { 6713, 16.3, 21.1, 0, 0, 100 },
    },
    ["city_of_dalaran/fel_ancient"] = {  -- 5 Kaempfe
        { 1240688, 5.1, 6.2, 15.6, 15.9, 100 },
        { 1240687, 6.6, 8.3, 10.6, 11, 100 },
        { 1240692, 15.6, 16.1, 0, 0, 100 },
    },
    ["city_of_dalaran/mana_devourer"] = {  -- 3 Kaempfe
        { 1240738, 5.1, 6.1, 11.5, 14.5, 100 },
        { 1240750, 20.4, 20.8, 17.1, 18.2, 100 },
    },
    ["city_of_dalaran/shade_of_the_archmage"] = {  -- 5 Kaempfe
        { 1304398, 7.1, 16, 10.9, 14.6, 100 },
        { 1241515, 10.7, 12.1, 23, 24.3, 100 },
        { 1303350, 20.4, 20.8, 31.7, 35.3, 100 },
        { 1303598, 43.4, 47.6, 0, 0, 100 },
        { 1303599, 45.9, 50.1, 0, 0, 100 },
    },
    ["city_of_dalaran/unstable_sentinel"] = {  -- 4 Kaempfe
        { 16169, 5.8, 10.1, 11.1, 15.7, 100 },
        { 1241329, 10.1, 10.9, 0, 0, 100 },
    },
    ["dire_maul/alzzin"] = {  -- 20 Kaempfe
        { 22660, 13, 20, 0, 0, 85 },
    },
    ["dire_maul/captain_kromcrush"] = {  -- 20 Kaempfe
        { 22859, 8.4, 28.2, 7.3, 15.8, 100 },
        { 19134, 10.8, 18.6, 0, 0, 100 },
        { 22857, 21.8, 34.8, 0, 0, 100 },
    },
    ["dire_maul/guard_fengus"] = {  -- 20 Kaempfe
        { 15749, 0, 9.5, 14.6, 25.9, 85 },
        { 15580, 8.4, 18.5, 0, 0, 100 },
        { 11972, 9, 19.6, 7.3, 17.9, 70 },
        { 10101, 12.2, 27.3, 0, 0, 75 },
    },
    ["dire_maul/guard_moldar"] = {  -- 20 Kaempfe
        { 15749, 1.4, 12.8, 0, 0, 100 },
        { 15580, 8.7, 18.9, 0, 0, 80 },
        { 11972, 10.4, 23.8, 0, 0, 70 },
        { 8269, 13.3, 19.4, 0, 0, 100 },
    },
    ["dire_maul/guard_slipkik"] = {  -- 20 Kaempfe
        { 15749, 0, 6.6, 12.5, 26.7, 100 },
        { 15580, 8.1, 16.1, 10.4, 21.2, 100 },
        { 8269, 12, 25.6, 0, 0, 100 },
    },
    ["dire_maul/hydrospawn"] = {  -- 20 Kaempfe
        { 22421, 7.3, 15.5, 0, 0, 100 },
        { 22419, 8.3, 18.1, 0, 0, 100 },
    },
    ["dire_maul/illyanna_ravenoak"] = {  -- 20 Kaempfe
        { 22914, 7, 21.6, 0, 0, 100 },
        { 22908, 16.1, 24.4, 0, 0, 75 },
    },
    ["dire_maul/immolthar"] = {  -- 20 Kaempfe
        { 22899, 1.6, 13.3, 6.1, 13.3, 100 },
    },
    ["dire_maul/king_gordok"] = {  -- 20 Kaempfe
        { 15572, 4.9, 20.5, 0, 0, 100 },
        { 16727, 9.4, 28.5, 0, 0, 100 },
    },
    ["dire_maul/lethtendris"] = {  -- 20 Kaempfe
        { 12742, 0, 15.7, 0, 0, 100 },
        { 22709, 0, 8.4, 0, 0, 80 },
        { 17228, 8.5, 21, 0, 0, 55 },
        { 22710, 8.8, 14.5, 0, 0, 55 },
        { 16247, 10.6, 26.3, 0, 0, 60 },
    },
    ["dire_maul/magister_kalendris"] = {  -- 20 Kaempfe
        { 17287, 0, 13, 0, 0, 100 },
        { 7645, 4.6, 14.9, 0, 0, 100 },
    },
    ["dire_maul/prince_tortheldrin"] = {  -- 20 Kaempfe
        { 3391, 3.4, 19.4, 0, 0, 100 },
        { 20537, 6.9, 22.9, 0, 0, 85 },
    },
    ["dire_maul/stomper_kreeg"] = {  -- 16 Kaempfe
        { 16740, 7.3, 15.3, 0, 0, 100 },
        { 15577, 7.5, 21.8, 0, 0, 100 },
        { 22833, 8.1, 21.5, 0, 0, 100 },
        { 8269, 12.7, 17.8, 0, 0, 100 },
    },
    ["dire_maul/tendris_warpwood"] = {  -- 20 Kaempfe
        { 22994, 0, 19.5, 0, 0, 75 },
        { 5568, 7.4, 12.3, 7.1, 14.5, 100 },
        { 22916, 8.3, 22.2, 0, 0, 100 },
        { 22924, 14, 26.1, 0, 0, 100 },
    },
    ["dire_maul/zevrim_thornhoof"] = {  -- 20 Kaempfe
        { 22478, 4.8, 20.7, 0, 0, 100 },
        { 22651, 6.3, 23.7, 0, 0, 100 },
    },
    ["drowned_city/captain_dreadrise"] = {  -- 9 Kaempfe
        { 1282842, 9.5, 12.7, 0, 0, 100 },
        { 1282860, 11.8, 15.5, 12.8, 15.2, 100 },
    },
    ["drowned_city/minloth"] = {  -- 8 Kaempfe
        { 1283250, 3.5, 3.6, 10.5, 11, 100 },
        { 1283295, 17.8, 26.2, 0, 0, 100 },
        { 1283313, 28.7, 37.1, 15.7, 15.8, 100 },
        { 1313471, 30.3, 39.2, 16.9, 17, 100 },
        { 1283327, 37.2, 46.4, 0, 0, 100 },
    },
    ["drowned_city/primeval_elemental"] = {  -- 7 Kaempfe
        { 1290980, 10.8, 14.7, 0, 0, 100 },
    },
    ["drowned_city/vartaka"] = {  -- 8 Kaempfe
        { 15284, 2.4, 7.7, 7.2, 9.8, 100 },
        { 1282615, 16.3, 19.7, 15.7, 19.8, 88 },
    },
    ["drowned_city/zulalai"] = {  -- 10 Kaempfe
        { 1282504, 5.9, 9.8, 18.6, 21.2, 100 },
        { 1282519, 12, 14.2, 10.8, 15.7, 100 },
        { 1282511, 15.2, 22.1, 0, 0, 100 },
    },
    ["excavation_site/relic_guardian"] = {  -- 11 Kaempfe
        { 8374, 3, 6, 6.6, 17.4, 100 },
        { 8078, 12, 21.6, 17, 25.8, 100 },
        { 10101, 12.5, 26.6, 0, 0, 100 },
        { 11876, 25.3, 39.6, 0, 0, 100 },
    },
    ["excavation_site/saltspine"] = {  -- 10 Kaempfe
        { 3604, 3.3, 13.7, 22, 36.8, 100 },
        { 1316382, 6.2, 13.7, 17.9, 29.3, 100 },
    },
    ["excavation_site/shadetooth"] = {  -- 11 Kaempfe
        { 13445, 6, 12.2, 14.1, 23.6, 100 },
        { 14100, 10.1, 15.6, 20.8, 28.2, 100 },
        { 1284435, 30, 46.3, 0, 0, 100 },
    },
    ["gnomeregan/crowd_pummeler"] = {  -- 9 Kaempfe
        { 8374, 8.8, 16.5, 0, 0, 56 },
    },
    ["gnomeregan/electrocutioner"] = {  -- 5 Kaempfe
        { 11082, 12.2, 20.4, 0, 0, 80 },
        { 11085, 18.2, 25.3, 0, 0, 100 },
    },
    ["gnomeregan/grubbis"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["gnomeregan/thermaplugg"] = {  -- 20 Kaempfe
        { 10101, 11, 11, 22, 22, 100 },
        { 11518, 34.2, 34.2, 0, 0, 100 },
        { 11130, 70.7, 70.7, 13.3, 13.3, 100 },
    },
    ["gnomeregan/viscous_fallout"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["hall_of_thanes/durgen_dirgehammer"] = {  -- 6 Kaempfe
        { 11977, 7.1, 11.3, 19.4, 22, 80 },
        { 25710, 9.4, 13.3, 7.6, 10.1, 100 },
    },
    ["hall_of_thanes/faldrim_anvilmar"] = {  -- 8 Kaempfe
        { 1292602, 5.8, 15.4, 0, 0, 88 },
        { 13860, 6.5, 8.6, 0, 0, 88 },
    },
    ["hall_of_thanes/magmatus"] = {  -- 7 Kaempfe
        { 11970, 4.3, 8.3, 7.8, 11.9, 100 },
        { 1293228, 8.5, 10.4, 0, 0, 100 },
    },
    ["hall_of_thanes/plunder"] = {  -- 6 Kaempfe
        { 11130, 6.1, 8.5, 15.8, 19.2, 80 },
        { 22911, 10.9, 28.4, 0, 0, 100 },
        { 21055, 11.6, 13.8, 0, 0, 100 },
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
        { 1250494, 10.9, 15.5, 17, 21.9, 100, sync = false },
        { 1250316, 20.3, 21, 60.4, 60.8, 100, sync = false },
        { 1250381, 45.3, 46.1, 60.4, 60.8, 100, sync = false },
        { 1250387, 48.9, 49.8, 60.6, 60.8, 100, sync = false },
    },
    ["hyjal_summit/council_of_thorns"] = {  -- 18 Kaempfe
        { 1280669, 3.4, 3.8, 6, 7.3, 100, sync = false },
        { 1289136, 5.1, 6.1, 70.3, 70.5, 100, sync = false },
        { 1289128, 10.6, 11.1, 20.6, 20.8, 100, sync = false },
        { 1280634, 20.3, 20.8, 20.6, 23, 100, sync = false },
        { 1289137, 35.1, 36.1, 69.8, 70.5, 100, sync = false },
    },
    ["hyjal_summit/elder_minderel"] = { n = 20 },  -- gemessen, keine feste Zeit
    ["hyjal_summit/gharalis_the_abyssal"] = {  -- 20 Kaempfe
        { 1263726, 8.1, 8.7, 0, 0, 100, sync = false },
        { 1263086, 11.8, 12.2, 0, 0, 100, sync = false },
        { 1298627, 14.2, 15.5, 0, 0, 100, sync = false },
        { 1263129, 20.3, 20.8, 0, 0, 100, sync = false },
        { 1287664, 85.4, 99.8, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/kathris_the_haunted"] = {  -- 20 Kaempfe
        { 1269404, 4.7, 5.8, 0, 0, 100, sync = false },
        { 1269546, 6.5, 8.1, 0, 0, 100, sync = false },
        { 1289435, 15.6, 20.7, 0, 0, 100, sync = false },
        { 1269872, 20.6, 25.1, 0, 0, 100, sync = false },
        { 1270498, 36.5, 45.9, 0, 0, 100, sync = false },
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
        { 1306438, 35.2, 35.7, 35.1, 35.3, 100, sync = false },
    },
    ["hyjal_summit/sylvesteris_dusksong"] = {  -- 20 Kaempfe
        { 1272804, 0, 0, 0, 0, 100, sync = false },
        { 1272758, 8.7, 15, 8.9, 14.9, 100, sync = false },
        { 1272794, 50.5, 58.5, 0, 0, 100, sync = false },
        { 1272982, 61.7, 71.9, 9.7, 12.2, 100, sync = false },
    },
    ["hyjal_summit/the_wild_king"] = { n = 6 },  -- gemessen, keine feste Zeit
    ["hyjal_summit/time_lost_battalion"] = {  -- 20 Kaempfe
        { 1290729, 10.9, 18.4, 0, 0, 100, sync = false },
        { 1291019, 30.2, 39.7, 0, 0, 100, sync = false },
        { 1313152, 42.3, 54.6, 0, 0, 100, sync = false },
        { 1291080, 53.8, 71.7, 0, 0, 100, sync = false },
        { 1291107, 60.6, 73, 0, 0, 100, sync = false },
        { 1291138, 88, 103, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/tracker_stillwind"] = {  -- 20 Kaempfe
        { 1287976, 6.9, 16.2, 0, 0, 100, sync = false },
        { 1293958, 10.5, 12.1, 0, 0, 100, sync = false },
        { 1288961, 11.7, 13.3, 0, 0, 100, sync = false },
        { 1288850, 52.1, 56.3, 0, 0, 100, sync = false },
        { 1285990, 56.7, 57.1, 0, 0, 100, sync = false },
        { 1288908, 61.6, 61.9, 0, 0, 100, sync = false },
    },
    ["kroldok_stronghold/bossman_toof"] = {  -- 8 Kaempfe
        { 16856, 3.8, 6.7, 11.6, 14.6, 100 },
        { 16244, 7.1, 11.7, 0, 0, 100 },
        { 15548, 10.9, 15, 0, 0, 88 },
    },
    ["kroldok_stronghold/nargurk"] = {  -- 7 Kaempfe
        { 1280356, 4.1, 7.9, 18.5, 29.6, 100 },
        { 1280259, 10.7, 13.3, 28.7, 30.2, 71 },
    },
    ["kroldok_stronghold/overlord_mugg"] = {  -- 8 Kaempfe
        { 1282394, 52.2, 71.7, 0, 0, 100 },
    },
    ["kroldok_stronghold/slavecrusher_grox"] = {  -- 10 Kaempfe
        { 11428, 4, 6.8, 15.1, 17.7, 100 },
        { 21049, 13, 19.7, 0, 0, 100 },
    },
    ["kroldok_stronghold/twilight_commander_zarmok"] = {  -- 10 Kaempfe
        { 12057, 6.7, 10.8, 6.9, 9.2, 100 },
        { 1280011, 7.7, 9.7, 10.7, 14, 100 },
        { 8599, 13.4, 18.8, 0, 0, 100 },
    },
    ["kroldok_stronghold/war_handler_ashka"] = {  -- 10 Kaempfe
        { 9128, 0, 1.2, 0, 0, 100 },
        { 12057, 5, 9.7, 6.9, 10, 100 },
        { 1282076, 9.4, 12.2, 0, 0, 100 },
    },
    ["lower_blackrock_spire/gizrul"] = {  -- 20 Kaempfe
        { 16128, 8.9, 21.6, 14.2, 20.7, 100 },
        { 8269, 31.1, 33.7, 0, 0, 100 },
    },
    ["lower_blackrock_spire/halycon"] = {  -- 20 Kaempfe
        { 3391, 3.6, 12.3, 6.1, 15.2, 100 },
        { 13738, 7.9, 19.7, 9.7, 16.9, 100 },
    },
    ["lower_blackrock_spire/highlord_omokk"] = {  -- 20 Kaempfe
        { 10101, 11.1, 16, 10.9, 20, 100 },
    },
    ["lower_blackrock_spire/mother_smolderweb"] = {  -- 20 Kaempfe
        { 16104, 6.1, 17.3, 9.5, 18.3, 100 },
        { 16468, 14.3, 22, 0, 0, 100 },
        { 16103, 23.2, 41.4, 0, 0, 100 },
    },
    ["lower_blackrock_spire/overlord_wyrmthalak"] = {  -- 20 Kaempfe
        { 15663, 9.2, 20.8, 7.6, 14.4, 100 },
        { 16244, 10.8, 17, 19.5, 26.9, 100 },
        { 12887, 11.8, 24.4, 0, 0, 100 },
    },
    ["lower_blackrock_spire/quartermaster_zigris"] = {  -- 20 Kaempfe
        { 16497, 7.2, 26.8, 13.5, 22.9, 100 },
        { 15609, 9.6, 20.7, 0, 0, 100 },
    },
    ["lower_blackrock_spire/shadow_hunter_voshgajin"] = {  -- 20 Kaempfe
        { 16097, 8.4, 13.2, 17.1, 22, 100 },
        { 16098, 13.2, 23.3, 0, 0, 100 },
    },
    ["lower_blackrock_spire/urok_doomhowl"] = {  -- 20 Kaempfe
        { 16509, 7.3, 21.9, 0, 0, 100 },
        { 15580, 10.4, 18.8, 9.4, 18.4, 100 },
        { 16508, 16.8, 27.2, 19.5, 25.8, 85 },
    },
    ["lower_blackrock_spire/war_master_voone"] = {  -- 20 Kaempfe
        { 3391, 4.8, 7.2, 4.9, 8.2, 100 },
        { 16075, 14.4, 22.3, 5.9, 9.8, 100 },
        { 15618, 41, 43.8, 0, 0, 100 },
    },
    ["maraudon/celebras"] = {  -- 5 Kaempfe
        { 21807, 0, 1.9, 0, 0, 100 },
        { 12747, 9.7, 16.2, 0, 0, 80 },
    },
    ["maraudon/landslide"] = {  -- 20 Kaempfe
        { 5568, 8.5, 16.1, 7.2, 21, 100 },
        { 21808, 11.9, 22.8, 0, 0, 100 },
    },
    ["maraudon/lord_vyletongue"] = {  -- 5 Kaempfe
        { 16100, 0, 8.2, 0, 0, 60 },
        { 21655, 7, 17.5, 7.9, 11.5, 100 },
        { 7964, 10.2, 21.9, 0, 0, 100 },
    },
    ["maraudon/noxxion"] = {  -- 5 Kaempfe
        { 21707, 7, 21.8, 0, 0, 80 },
        { 21687, 7.1, 15.6, 7.8, 18.2, 80 },
    },
    ["maraudon/princess_theradras"] = {  -- 20 Kaempfe
        { 3391, 8.5, 17.2, 7.3, 16.1, 100 },
        { 21909, 10.6, 18.5, 23.1, 33.5, 100 },
        { 21869, 10.9, 20.9, 0, 0, 100 },
    },
    ["maraudon/razorlash"] = {  -- 5 Kaempfe
        { 11427, 10.2, 21, 0, 0, 80 },
    },
    ["maraudon/tinkerer_gizlock"] = {  -- 18 Kaempfe
        { 16100, 0, 0, 0, 0, 50 },
        { 9143, 0, 3.4, 0, 0, 50 },
        { 21833, 6.4, 18.7, 19.1, 31.1, 78 },
    },
    ["onyxias_hort/onyxia"] = {  -- 20 Kaempfe
        { 19983, 4.9, 7.8, 0, 0, 100, sync = false },
        { 18435, 10.9, 20.1, 0, 0, 100, sync = false },
        { 18500, 12.9, 20.6, 18.2, 30.4, 100, sync = false },
        { 15847, 17, 21.8, 0, 0, 100, sync = false },
    },
    ["ragefire_chasm/bazzalan"] = {  -- 8 Kaempfe
        { 14873, 5.9, 13.3, 4.9, 8.6, 86 },
    },
    ["ragefire_chasm/jergosh"] = {  -- 6 Kaempfe
        { 18267, 3.9, 11.9, 8.3, 15.7, 100 },
        { 20800, 4.8, 13.4, 6.1, 11.7, 100 },
    },
    ["ragefire_chasm/oggleflint"] = {  -- 8 Kaempfe
        { 5532, 5.8, 9.9, 8, 10.7, 86 },
    },
    ["ragefire_chasm/taragaman"] = {  -- 8 Kaempfe
        { 11970, 7.1, 16.9, 0, 0, 100 },
        { 18072, 8.8, 17.6, 7.3, 9.7, 83 },
    },
    ["razorfen_downs/amnennar"] = {  -- 10 Kaempfe
        { 15531, 7.9, 20.9, 9.6, 19.9, 80 },
        { 12642, 13, 18.1, 6.1, 17.1, 100 },
        { 13009, 17.3, 29.2, 0, 0, 70 },
    },
    ["razorfen_downs/glutton"] = {  -- 10 Kaempfe
        { 12795, 21.7, 40.7, 0, 0, 100 },
    },
    ["razorfen_downs/mordresh"] = {  -- 9 Kaempfe
        { 12470, 6.6, 23, 8, 19.9, 89 },
    },
    ["razorfen_downs/plaguemaw"] = {  -- 7 Kaempfe
        { 12946, 4.9, 8.3, 11, 21.2, 100 },
    },
    ["razorfen_downs/tutenkash"] = {  -- 10 Kaempfe
        { 12252, 4.7, 11.1, 14.9, 21.4, 100 },
    },
    ["razorfen_kraul/agathelos"] = {  -- 7 Kaempfe
        { 8285, 9, 12.4, 0, 0, 100 },
    },
    ["razorfen_kraul/aggem_thorncurse"] = {  -- 7 Kaempfe
        { 8286, 3.8, 9.8, 0, 0, 100 },
    },
    ["razorfen_kraul/charlga_razorflank"] = {  -- 7 Kaempfe
        { 8361, 7.1, 16.7, 0, 0, 100 },
        { 6077, 10.3, 21.8, 0, 0, 100 },
    },
    ["razorfen_kraul/death_speaker_jargba"] = {  -- 7 Kaempfe
        { 14515, 8.1, 15.8, 0, 0, 86 },
    },
    ["razorfen_kraul/overlord_ramtusk"] = {  -- 7 Kaempfe
        { 15548, 7.5, 10.6, 0, 0, 100 },
        { 9128, 8.4, 16, 0, 0, 100 },
    },
    ["razorfen_kraul/roogug"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["ruins_of_lordaeron/bjork"] = {  -- 3 Kaempfe
        { 14099, 8.8, 12.3, 6.1, 14.6, 100 },
    },
    ["ruins_of_lordaeron/rathmael"] = {  -- 4 Kaempfe
        { 18399, 12.4, 13.4, 0, 0, 75 },
    },
    ["ruins_of_lordaeron/the_abandoned"] = {  -- 4 Kaempfe
        { 14907, 3.3, 8.5, 0, 0, 75 },
        { 1266011, 8.8, 13.4, 15.8, 15.8, 67 },
    },
    ["ruins_of_lordaeron/the_butcher"] = {  -- 3 Kaempfe
        { 5568, 5.9, 15.8, 0, 0, 100 },
    },
    ["ruins_of_lordaeron/viktor_the_vile"] = {  -- 4 Kaempfe
        { 3358, 14.6, 23.2, 0, 0, 100 },
    },
    ["ruins_of_lordaeron/witherfang"] = { n = 4 },  -- gemessen, keine feste Zeit
    ["scarlet_monastery/arcanist_doan"] = {  -- 7 Kaempfe
        { 9433, 0.9, 6.9, 0, 0, 100 },
        { 8988, 7.1, 18.5, 0, 0, 86 },
        { 9438, 13.2, 29.3, 0, 0, 100 },
        { 9435, 14.4, 30.5, 0, 0, 100 },
    },
    ["scarlet_monastery/bloodmage_thalnos"] = {  -- 5 Kaempfe
        { 9613, 0, 0, 0, 0, 100 },
        { 12470, 6.5, 18.2, 0, 0, 100 },
        { 8814, 10, 28.5, 0, 0, 100 },
    },
    ["scarlet_monastery/herod"] = {  -- 8 Kaempfe
        { 8989, 10.9, 13.7, 17.3, 22.9, 100 },
        { 8269, 26.6, 43.3, 0, 0, 100 },
    },
    ["scarlet_monastery/high_inquisitor_fairbanks"] = {  -- 11 Kaempfe
        { 15090, 3.8, 17.1, 0, 0, 100 },
        { 8282, 5.7, 23.9, 0, 0, 100 },
        { 12039, 14.4, 20.9, 0, 0, 73 },
    },
    ["scarlet_monastery/houndmaster_loksey"] = {  -- 7 Kaempfe
        { 6742, 14.6, 23, 0, 0, 86 },
    },
    ["scarlet_monastery/interrogator_vishas"] = {  -- 5 Kaempfe
        { 2767, 2.4, 11.5, 6.1, 14.9, 100 },
    },
    ["scarlet_monastery/whitemane"] = { n = 10 },  -- gemessen, keine feste Zeit
    ["scholomance/blood_steward"] = {  -- 4 Kaempfe
        { 12493, 5.8, 16.8, 5.9, 12.5, 100 },
        { 22371, 9, 18.5, 0, 0, 75 },
    },
    ["scholomance/darkmaster_gandling"] = {  -- 20 Kaempfe
        { 12040, 9.8, 19.5, 7.4, 18.3, 100 },
        { 18702, 17.4, 34.2, 36.6, 37.4, 100 },
    },
    ["scholomance/darkreaver"] = {  -- 12 Kaempfe
        { 429688, 13.6, 26.3, 0, 0, 75 },
        { 17393, 14, 22.1, 0, 0, 100 },
        { 15754, 26.9, 40.2, 6.5, 17.6, 83 },
        { 23261, 51.3, 71.1, 0, 0, 100 },
    },
    ["scholomance/instructor_malicia"] = {  -- 20 Kaempfe
        { 17831, 14.6, 29.3, 0, 0, 100 },
        { 13747, 15.8, 17.1, 22, 24.4, 100 },
        { 8362, 30.5, 36.5, 21.9, 21.9, 100 },
    },
    ["scholomance/jandice_barov"] = {  -- 20 Kaempfe
        { 17773, 10.4, 25.7, 30.4, 35.1, 100 },
    },
    ["scholomance/kirtonos"] = {  -- 20 Kaempfe
        { 12882, 9.8, 20.8, 6.1, 17, 100 },
        { 8379, 10, 23.2, 8, 17.3, 100 },
        { 16467, 17, 20.6, 0, 0, 100 },
    },
    ["scholomance/lady_illucia_barov"] = {  -- 20 Kaempfe
        { 14515, 5, 20.8, 0, 0, 100 },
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
    ["scholomance/ras_frostwhisper"] = {  -- 20 Kaempfe
        { 8398, 6.1, 23.3, 0, 0, 100 },
        { 18763, 10.7, 27.6, 0, 0, 85 },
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
    ["scholomance/vectus"] = {  -- 20 Kaempfe
        { 18399, 0, 6.2, 0, 0, 100 },
        { 16046, 10.9, 23.8, 0, 0, 65 },
    },
    ["shadowfang_keep/archmage_arugal"] = {  -- 4 Kaempfe
        { 7803, 2.5, 12.4, 0, 0, 100 },
        { 7621, 18.3, 28, 23.2, 24.4, 50 },
    },
    ["shadowfang_keep/arugals_voidwalker"] = { n = 4 },  -- gemessen, keine feste Zeit
    ["shadowfang_keep/baron_silverlaine"] = {  -- 4 Kaempfe
        { 7068, 0, 5.5, 23.2, 26.8, 100 },
    },
    ["shadowfang_keep/commander_springvale"] = {  -- 4 Kaempfe
        { 5588, 2.8, 9.7, 0, 0, 100 },
    },
    ["shadowfang_keep/fenrus"] = {  -- 4 Kaempfe
        { 7125, 7.2, 11, 0, 0, 100 },
    },
    ["shadowfang_keep/odo"] = {  -- 4 Kaempfe
        { 7481, 11, 21.8, 0, 0, 100 },
        { 7483, 22, 27.9, 0, 0, 75 },
        { 7484, 27.9, 32.8, 0, 0, 100 },
    },
    ["shadowfang_keep/razorclaw"] = { n = 4 },  -- gemessen, keine feste Zeit
    ["shadowfang_keep/rethilgore"] = {  -- 4 Kaempfe
        { 7295, 9.8, 11.9, 4.8, 11, 100 },
    },
    ["shadowfang_keep/wolf_master_nandos"] = { n = 4 },  -- gemessen, keine feste Zeit
    ["shapers_terrace/bolt"] = {  -- 20 Kaempfe
        { 1310513, 3.3, 3.3, 6.1, 7.4, 100 },
        { 15588, 5.7, 5.7, 13.1, 13.8, 100 },
    },
    ["shapers_terrace/cinder"] = {  -- 20 Kaempfe
        { 1310512, 11, 11, 23.2, 23.2, 100 },
    },
    ["shapers_terrace/direhorn_matriarch"] = {  -- 20 Kaempfe
        { 1287886, 4.9, 7.1, 10.9, 14.7, 100 },
        { 1287872, 11.1, 15.9, 18.2, 22.2, 100 },
        { 1287876, 12.9, 21, 0, 0, 85 },
        { 1287879, 15.4, 24.9, 0, 0, 80 },
    },
    ["shapers_terrace/izharel_and_torrel"] = {  -- 20 Kaempfe
        { 15089, 15.8, 15.8, 19.6, 19.6, 100 },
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
    ["stratholme/balnazzar"] = {  -- 20 Kaempfe
        { 17281, 7.1, 7.3, 6.1, 9.8, 100 },
        { 17287, 9.7, 11, 9.7, 20.8, 100 },
    },
    ["stratholme/baron_rivendare"] = {  -- 20 Kaempfe
        { 15754, 9.1, 23.6, 0, 0, 100 },
        { 15708, 10.1, 28.4, 0, 0, 85 },
    },
    ["stratholme/baroness_anastari"] = { n = 20 },  -- gemessen, keine feste Zeit
    ["stratholme/black_guard_swordsmith"] = { n = 20 },  -- gemessen, keine feste Zeit
    ["stratholme/cannon_master_willey"] = {  -- 20 Kaempfe
        { 16496, 0, 0, 26.8, 26.8, 100 },
        { 17279, 6.1, 6.1, 6.1, 6.1, 100 },
        { 10101, 8.5, 8.8, 17.1, 17.1, 100 },
        { 15615, 11.6, 15.8, 10.1, 15.9, 100 },
    },
    ["stratholme/crimson_hammersmith"] = {  -- 20 Kaempfe
        { 17445, 12.7, 23.3, 13.4, 24, 100 },
    },
    ["stratholme/fras_siabi"] = {  -- 20 Kaempfe
        { 7964, 7.4, 7.4, 17.1, 17.1, 100 },
        { 17294, 11.1, 11.1, 0, 0, 100 },
    },
    ["stratholme/hearthsinger_forresten"] = {  -- 20 Kaempfe
        { 16798, 6.2, 14.5, 0, 0, 80 },
    },
    ["stratholme/magistrate_barthilas"] = {  -- 20 Kaempfe
        { 14099, 7.8, 16.9, 0, 0, 100 },
        { 10887, 13.1, 24.6, 0, 0, 80 },
    },
    ["stratholme/maleki_the_pallid"] = {  -- 20 Kaempfe
        { 16869, 9.7, 27.7, 0, 0, 75 },
        { 17238, 14.2, 23.9, 0, 0, 60 },
    },
    ["stratholme/malor_the_zealous"] = {  -- 20 Kaempfe
        { 12734, 9.1, 9.1, 0, 0, 100 },
        { 15493, 19.9, 20.6, 0, 0, 100 },
    },
    ["stratholme/nerubenkan"] = {  -- 20 Kaempfe
        { 4962, 5.2, 24, 8, 14.7, 100 },
        { 17235, 7, 10.8, 0, 0, 100 },
    },
    ["stratholme/ramstein"] = {  -- 20 Kaempfe
        { 5568, 8.2, 14.6, 9.6, 20.6, 100 },
        { 17307, 8.5, 14.9, 15.5, 22.5, 100 },
    },
    ["stratholme/stonespine"] = {  -- 20 Kaempfe
        { 14331, 4.9, 12.5, 4.9, 9.5, 100 },
    },
    ["stratholme/the_unforgiven"] = {  -- 20 Kaempfe
        { 14907, 4.5, 11.4, 11, 14.6, 100 },
    },
    ["stratholme/timmy_the_cruel"] = {  -- 20 Kaempfe
        { 17470, 6.4, 13.1, 4.3, 8.5, 100 },
    },
    ["sunken_temple/atalalarion"] = {  -- 11 Kaempfe
        { 12887, 7.3, 18.5, 0, 0, 100 },
        { 6524, 10, 19.1, 0, 0, 82 },
    },
    ["sunken_temple/dreamscythe"] = {  -- 16 Kaempfe
        { 12884, 2.2, 11.4, 10.2, 14.7, 100 },
    },
    ["sunken_temple/eranikus"] = {  -- 20 Kaempfe
        { 12891, 9.2, 21.4, 19.5, 25.6, 100 },
        { 3391, 10.3, 23.2, 7.3, 19.9, 100 },
        { 12890, 10.5, 20.1, 0, 0, 100 },
        { 11876, 12, 30, 0, 0, 100 },
    },
    ["sunken_temple/jammalan"] = {  -- 20 Kaempfe
        { 12468, 9.5, 15.9, 0, 0, 100 },
        { 8376, 13.7, 23.1, 0, 0, 75 },
    },
    ["sunken_temple/morphaz"] = {  -- 20 Kaempfe
        { 12884, 1.6, 7.3, 7.3, 15.8, 100 },
        { 12882, 7.8, 17.2, 0, 0, 100 },
    },
    ["sunken_temple/weaver"] = {  -- 20 Kaempfe
        { 12884, 1.4, 6.9, 8.5, 14.6, 100 },
        { 12882, 5.1, 15.8, 0, 0, 55 },
    },
    ["the_deadmines/captain_greenskin"] = {  -- 6 Kaempfe
        { 5208, 5.8, 10.4, 0, 0, 100 },
        { 5532, 5.9, 23, 0, 0, 100 },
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
        { 7399, 4.5, 4.5, 0, 0, 100 },
        { 3603, 11.3, 11.3, 0, 0, 100 },
        { 5141, 17.6, 17.6, 0, 0, 100 },
        { 6713, 27.7, 27.7, 0, 0, 100 },
    },
    ["the_stockade/bazil_thredd"] = {  -- 10 Kaempfe
        { 7964, 3.6, 12, 0, 0, 100 },
        { 9128, 6.8, 15, 0, 0, 100 },
    },
    ["the_stockade/dextren_ward"] = {  -- 6 Kaempfe
        { 19134, 6.1, 9.8, 0, 0, 83 },
        { 11976, 6.4, 14.9, 0, 0, 100 },
    },
    ["the_stockade/hamhock"] = {  -- 10 Kaempfe
        { 421, 3.2, 11.8, 6, 13.9, 100 },
        { 6742, 7.6, 18.9, 0, 0, 100 },
    },
    ["the_stockade/kam_deepfury"] = {  -- 10 Kaempfe
        { 7164, 2.1, 6.5, 0, 0, 100 },
        { 8242, 4.8, 14.1, 0, 0, 100 },
    },
    ["the_stockade/targorr"] = {  -- 10 Kaempfe
        { 3391, 3.5, 8.9, 0, 0, 100 },
    },
    ["uldaman/ancient_stone_keeper"] = {  -- 20 Kaempfe
        { 10132, 7.5, 12.7, 0, 0, 100 },
    },
    ["uldaman/archaedas"] = {  -- 8 Kaempfe
        { 10252, 25.6, 33.1, 0, 0, 100 },
        { 10258, 49.3, 66.5, 0, 0, 100 },
    },
    ["uldaman/galgann"] = {  -- 20 Kaempfe
        { 11969, 5.1, 18.9, 0, 0, 100 },
    },
    ["uldaman/grimlok"] = {  -- 20 Kaempfe
        { 9532, 0, 6.3, 0, 0, 100 },
        { 8292, 8.3, 20.2, 8.7, 23.6, 100 },
    },
    ["uldaman/ironaya"] = {  -- 20 Kaempfe
        { 8374, 2.9, 6.8, 0, 0, 100 },
        { 10101, 19, 30.5, 0, 0, 85 },
        { 11876, 23, 36, 0, 0, 84 },
    },
    ["uldaman/obsidian_sentinel"] = {  -- 20 Kaempfe
        { 10061, 4.6, 7.5, 0, 0, 100 },
    },
    ["uldaman/revelosh"] = {  -- 20 Kaempfe
        { 15801, 0, 6.4, 0, 0, 100 },
        { 16006, 8.4, 21, 0, 0, 58 },
    },
    ["uldaman/the_lost_dwarves"] = {  -- 20 Kaempfe
        { 6268, 6, 9.5, 6.1, 10.9, 80 },
        { 14516, 8, 17.3, 14, 24.2, 70 },
        { 8242, 8.2, 25.7, 10.4, 23.3, 100 },
    },
    ["upper_blackrock_spire/general_drakkisath"] = {  -- 20 Kaempfe
        { 16789, 1.2, 4.9, 0, 0, 100 },
        { 15588, 8.9, 24.2, 0, 0, 100 },
        { 16805, 11, 29.4, 18.2, 32.7, 100 },
        { 15754, 11.6, 28.4, 0, 0, 100 },
        { 12097, 13.8, 29, 0, 0, 100 },
    },
    ["upper_blackrock_spire/goraluk_anvilcrack"] = {  -- 20 Kaempfe
        { 15580, 10.2, 26.4, 0, 0, 100 },
    },
    ["upper_blackrock_spire/jed_runewatcher"] = { n = 20 },  -- gemessen, keine feste Zeit
    ["upper_blackrock_spire/lord_valthalak"] = {  -- 20 Kaempfe
        { 27286, 6, 9.8, 0, 0, 100 },
        { 27249, 10.9, 16.4, 10.9, 17.7, 100 },
        { 27382, 93.2, 112.3, 0, 0, 100 },
    },
    ["upper_blackrock_spire/pyroguard_emberseer"] = {  -- 20 Kaempfe
        { 16536, 3.6, 10.4, 0, 0, 100 },
    },
    ["upper_blackrock_spire/solakar_flamewreath"] = { n = 20 },  -- gemessen, keine feste Zeit
    ["upper_blackrock_spire/the_beast"] = {  -- 20 Kaempfe
        { 16636, 0, 16.1, 7.1, 13.4, 100 },
        { 16785, 6.4, 24.6, 8.7, 19.7, 100 },
        { 14100, 7.7, 20.3, 16.1, 25.8, 100 },
        { 16788, 8.4, 17.6, 9.7, 15, 100 },
    },
    ["upper_blackrock_spire/warchief_rend_blackhand"] = {  -- 20 Kaempfe
        { 16390, 6.6, 20.1, 0, 0, 65 },
        { 16359, 7.6, 22.6, 0, 0, 70 },
        { 16328, 15.4, 24.8, 0, 0, 100 },
        { 15708, 26.3, 42.5, 0, 0, 65 },
        { 13736, 29, 40.1, 0, 0, 85 },
        { 15754, 30, 47.8, 0, 0, 65 },
    },
    ["wailing_caverns/kresh"] = { n = 6 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/lady_anacondra"] = { n = 20 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/lord_cobrahn"] = {  -- 3 Kaempfe
        { 7965, 7.1, 20.7, 0, 0, 100 },
    },
    ["wailing_caverns/lord_pythas"] = {  -- 3 Kaempfe
        { 9532, 0, 1, 0, 0, 100 },
        { 8147, 3.3, 12.2, 33.4, 33.4, 67 },
        { 700, 6.1, 6.1, 23.2, 23.2, 67 },
    },
    ["wailing_caverns/lord_serpentis"] = {  -- 3 Kaempfe
        { 9532, 0, 5.7, 0, 0, 100 },
        { 6778, 21.9, 31.6, 8.6, 18.3, 100 },
    },
    ["wailing_caverns/mutanus"] = {  -- 3 Kaempfe
        { 8150, 0, 3.7, 0, 0, 100 },
        { 7967, 6, 14.7, 17.1, 19.5, 100 },
        { 7399, 12, 17, 0, 0, 100 },
    },
    ["wailing_caverns/skum"] = { n = 3 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/verdan"] = {  -- 3 Kaempfe
        { 8142, 15.6, 28.9, 23.5, 23.5, 100 },
    },
    ["zulfarrak/antusul"] = {  -- 20 Kaempfe
        { 8376, 7.1, 15.8, 0, 0, 100 },
        { 11894, 8.5, 16.6, 0, 0, 100 },
        { 11899, 9, 26.4, 0, 0, 100 },
        { 15659, 15.5, 31.9, 0, 0, 75 },
        { 17843, 16.9, 32, 0, 0, 70 },
    },
    ["zulfarrak/hydromancer_velratha"] = {  -- 5 Kaempfe
        { 12739, 0, 0.9, 5.5, 13.8, 100 },
        { 15245, 7.3, 15.8, 0, 0, 80 },
    },
    ["zulfarrak/nekrum"] = {  -- 14 Kaempfe
        { 15537, 0, 1.2, 0, 0, 86 },
        { 8600, 9.1, 21.3, 0, 0, 86 },
        { 13704, 9.9, 20.5, 0, 0, 50 },
    },
    ["zulfarrak/sezzziz"] = {  -- 11 Kaempfe
        { 15537, 0.1, 2.1, 3.6, 10.7, 100 },
        { 8600, 9.4, 17.6, 0, 0, 64 },
        { 12039, 11.5, 21.4, 0, 0, 55 },
        { 8362, 11.6, 23.8, 0, 0, 55 },
    },
    ["zulfarrak/theka"] = {  -- 20 Kaempfe
        { 8600, 10, 23.4, 7.3, 20.7, 100 },
    },
    ["zulfarrak/ukorz"] = {  -- 20 Kaempfe
        { 7366, 0.7, 3, 0, 0, 100 },
        { 15623, 7.4, 15.5, 7.8, 15.6, 100 },
        { 11837, 9, 22.5, 9.7, 20.1, 100 },
    },
    ["zulfarrak/zumrah"] = {  -- 20 Kaempfe
        { 12739, 0, 4.7, 0, 0, 100 },
        { 15245, 9.9, 27.8, 0, 0, 85 },
        { 11086, 13, 28.9, 0, 0, 100 },
        { 12491, 17, 32, 0, 0, 100 },
    },
}
