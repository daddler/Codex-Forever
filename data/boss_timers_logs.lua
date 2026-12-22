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
-- loose = true: weites Fenster (streut stark) - "fruehestens nach", keine Uhr.
-- sync: welches geheime Ereignis die Uhr stellt ("cast" mit Zauberleiste,
-- "instant" ohne, false = keins). Raidbosse: immer false.
-- Bosse ohne Encounter-Nummer: Kampfbeginn = Beginn des Abschnitts bei
-- Warcraft Logs, Ende = Tod des Bosses.
-- Zeit = Beginn des Wirkens ab Kampfbeginn. wieder_frueh = 0: nur der erste
-- Einsatz hat eine Uhr. Gelesen von ui/bosstimers.lua (nach
-- data/boss_timers_live.lua, vor data/boss_timers_classic.lua).
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.BossTimersLogs = {
    ["alcaz_island_prison/blazeroar"] = {  -- 14 Kaempfe
        { 18399, 7.1, 14.4, 10.9, 17.9, 100, sync = false },
        { 1275847, 22.4, 46.9, 0, 0, 100, sync = false, loose = true },
        { 1271604, 27.2, 52.2, 23.1, 25.6, 100, sync = "instant", loose = true },
        { 9573, 29.6, 54.3, 11, 14.6, 100, sync = false, loose = true },
        { 3391, 32.1, 56.7, 6.1, 7.4, 100, sync = "instant", loose = true },
    },
    ["alcaz_island_prison/katerina_the_cleaner"] = { n = 12 },  -- gemessen, keine feste Zeit
    ["alcaz_island_prison/overseer_wrex"] = {  -- 24 Kaempfe
        { 9128, 5.9, 8.4, 0, 0, 100, sync = "instant" },
        { 16856, 13.1, 15.3, 12.2, 15, 100, sync = "instant" },
    },
    ["alcaz_island_prison/the_questioner"] = {  -- 27 Kaempfe
        { 12054, 3.6, 5.6, 17, 18.5, 100, sync = "instant" },
        { 17620, 14.7, 51.8, 13.4, 15.9, 100, sync = "instant", loose = true },
    },
    ["alcaz_island_prison/tidemistress_cazass"] = {  -- 27 Kaempfe
        { 8398, 3.6, 5.9, 10.9, 13.4, 100, sync = "cast" },
        { 15532, 10.6, 11.1, 15.6, 17, 100, sync = "instant" },
        { 1271375, 13.1, 14.2, 18.2, 20.5, 100, sync = "cast" },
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
        { 3815, 3.5, 13.9, 26.8, 54, 88, sync = "cast", loose = true },
        { 3490, 15.5, 23, 10.9, 30.3, 100, sync = "instant", loose = true },
    },
    ["blackfathom_deeps/gelihast"] = {  -- 7 Kaempfe
        { 6533, 3.5, 8.7, 7.3, 15.2, 100, sync = "instant" },
    },
    ["blackfathom_deeps/ghamoora"] = {  -- 6 Kaempfe
        { 5568, 2.5, 9.7, 10.5, 15.9, 100, sync = "instant" },
    },
    ["blackfathom_deeps/lady_sarevess"] = {  -- 6 Kaempfe
        { 865, 1.6, 20.8, 0, 0, 67, sync = false },
    },
    ["blackfathom_deeps/old_serrakis"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["blackfathom_deeps/twilight_lord_kelris"] = {  -- 8 Kaempfe
        { 8399, 6.1, 14.5, 25.9, 30.5, 88, sync = "cast" },
    },
    ["blackmaw_hold/blackmaw_behemoth"] = {  -- 30 Kaempfe
        { 1245119, 10.6, 11, 15.8, 20.6, 100, sync = "cast", loose = true },
        { 1245164, 13, 15.5, 11, 18.3, 100, sync = "instant" },
        { 1245095, 18.1, 38.1, 0, 0, 100, sync = "cast", loose = true },
        { 1244484, 20.2, 26.7, 27.8, 30.3, 100, sync = "instant" },
        { 1245154, 28.2, 48.1, 15.8, 19.7, 100, sync = "cast" },
    },
    ["blackmaw_hold/bonesnout_the_unbroken"] = {  -- 30 Kaempfe
        { 5568, 6, 12.4, 6, 9.8, 100, sync = "instant" },
        { 1244416, 9.3, 12.2, 15.8, 20.6, 100, sync = "cast" },
    },
    ["blackmaw_hold/elder_shaman_bloodmane"] = {  -- 21 Kaempfe
        { 1245338, 0, 0, 0, 0, 100, sync = "cast" },
        { 1245324, 11.9, 14.6, 14.5, 17.2, 100, sync = "cast", loose = true },
        { 1245883, 15.5, 17.2, 0, 0, 100, sync = "cast" },
    },
    ["blackmaw_hold/impaan_the_imprisoner"] = {  -- 30 Kaempfe
        { 1243312, 11.9, 23, 0, 0, 100, sync = false },
    },
    ["blackmaw_hold/moontouched_wanderer"] = {  -- 15 Kaempfe
        { 15798, 5.1, 34.1, 4.9, 6.5, 100, sync = "instant", loose = true },
        { 8599, 11.1, 46.5, 0, 0, 100, sync = "instant", loose = true },
    },
    ["blackmaw_hold/unbound_spirit"] = {  -- 30 Kaempfe
        { 1248008, 16.5, 45.5, 15.7, 15.9, 100, sync = "instant", loose = true },
    },
    ["blackmaw_hold/varrox_bleakhoof"] = {  -- 30 Kaempfe
        { 1246362, 10.1, 11.1, 21.2, 23.5, 100, sync = "cast", loose = true },
        { 1246456, 12.5, 13.5, 21.9, 22.7, 100, sync = "cast", loose = true },
        { 9081, 21.6, 28.4, 0, 0, 100, sync = "cast" },
    },
    ["blackmaw_hold/withermaw"] = {  -- 30 Kaempfe
        { 1242907, 3.6, 5.2, 7.2, 8.7, 100, sync = false },
        { 1242884, 8.7, 13, 0, 0, 100, sync = false },
    },
    ["blackrock_depths/ambassador_flamelash"] = { n = 38 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/baelgar"] = { n = 32 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/dagran_thaurissan"] = {  -- 41 Kaempfe
        { 15587, 4.7, 13.3, 6.1, 14.9, 88, sync = "cast" },
        { 15636, 9.5, 19.4, 18.1, 28.8, 100, sync = "instant" },
        { 15586, 11.9, 35.7, 11.1, 22.3, 66, sync = "cast", loose = true },
        { 8362, 15.7, 38.8, 14.4, 23.1, 76, sync = "cast", loose = true },
    },
    ["blackrock_depths/fineous_darkvire"] = {  -- 35 Kaempfe
        { 8258, 2.3, 13.1, 0, 0, 100, sync = "instant" },
        { 11978, 5.3, 19.3, 4.9, 17.4, 100, sync = "instant", loose = true },
        { 13953, 8.2, 17.8, 0, 0, 100, sync = "instant" },
        { 15621, 10.1, 20.2, 0, 0, 69, sync = "instant", loose = true },
        { 15346, 12.7, 26, 14.7, 31.4, 82, sync = "instant", loose = true },
        { 15493, 13, 32.3, 7.4, 18.3, 100, sync = "cast", loose = true },
    },
    ["blackrock_depths/general_angerforge"] = {  -- 39 Kaempfe
        { 15572, 5.2, 16.7, 4.8, 10.9, 100, sync = "instant" },
    },
    ["blackrock_depths/golem_lord_argelmach"] = {  -- 40 Kaempfe
        { 15305, 6.1, 23, 9.3, 18.2, 100, sync = "cast" },
        { 15605, 9.6, 23.3, 7.6, 15.8, 100, sync = "instant" },
        { 15507, 12.3, 37.4, 12.6, 25.6, 82, sync = "instant", loose = true },
    },
    ["blackrock_depths/high_interrogator_gerstahn"] = {  -- 35 Kaempfe
        { 14032, 4.1, 13.1, 4, 13.9, 86, sync = "instant", loose = true },
        { 14033, 7.8, 16.1, 9.6, 19.2, 86, sync = "cast", loose = true },
        { 12040, 9.5, 19.5, 9.7, 17.2, 83, sync = "instant", loose = true },
    },
    ["blackrock_depths/houndmaster_grebmar"] = {  -- 24 Kaempfe
        { 13730, 4.8, 12.9, 0, 0, 100, sync = "instant" },
        { 21049, 5.2, 12, 4.9, 14.8, 83, sync = "instant", loose = true },
        { 15615, 8.1, 16.9, 7.9, 19.7, 62, sync = "instant", loose = true },
    },
    ["blackrock_depths/hurley_blackbreath"] = {  -- 39 Kaempfe
        { 9573, 6.1, 11.9, 10, 17.3, 100, sync = "cast", loose = true },
        { 14872, 7, 16, 0, 0, 100, sync = "instant" },
    },
    ["blackrock_depths/lord_incendius"] = {  -- 40 Kaempfe
        { 13900, 0, 3.6, 4.6, 16.7, 100, sync = "cast", loose = true },
        { 13899, 4.6, 14.7, 14.4, 30.5, 80, sync = "cast", loose = true },
        { 26977, 5.9, 14.4, 12, 23.9, 78, sync = "instant", loose = true },
        { 14099, 10.6, 19.3, 21.4, 27.3, 60, sync = "instant", loose = true },
    },
    ["blackrock_depths/lord_roccor"] = {  -- 41 Kaempfe
        { 13729, 5, 15.7, 4.8, 15.3, 78, sync = "instant", loose = true },
        { 13728, 5.9, 17.1, 5.3, 11.6, 78, sync = "instant", loose = true },
        { 6524, 8.2, 14.5, 13.1, 18.1, 76, sync = "instant", loose = true },
    },
    ["blackrock_depths/magmus"] = {  -- 41 Kaempfe
        { 15668, 5, 14.3, 6.1, 14.6, 100, sync = "cast" },
        { 15593, 10.5, 22.4, 0, 0, 88, sync = "instant" },
    },
    ["blackrock_depths/panzor"] = { n = 10 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/phalanx"] = {  -- 35 Kaempfe
        { 15588, 7.2, 14.4, 8.9, 14.6, 71, sync = "instant", loose = true },
        { 14099, 7.3, 19.8, 7.1, 15.5, 83, sync = "instant", loose = true },
        { 15285, 10.9, 19.4, 9.2, 15.8, 74, sync = "instant", loose = true },
    },
    ["blackrock_depths/plugger_spazzring"] = {  -- 34 Kaempfe
        { 12739, 0, 4.4, 3.6, 12.9, 100, sync = "cast", loose = true },
        { 12742, 8.1, 18.5, 9.7, 30, 82, sync = "cast", loose = true },
    },
    ["blackrock_depths/pyromancer_loregrain"] = {  -- 37 Kaempfe
        { 15095, 0, 3.5, 0, 0, 100, sync = "cast" },
        { 15038, 4.8, 15.3, 8.5, 14.5, 86, sync = "instant", loose = true },
        { 15616, 7.5, 18.4, 0, 0, 51, sync = "instant" },
    },
    ["blackrock_depths/ribbly_screwspigot"] = {  -- 39 Kaempfe
        { 12540, 4.5, 11.9, 6, 14.6, 82, sync = "instant", loose = true },
        { 9080, 6.6, 17.6, 6.1, 10, 85, sync = "instant", loose = true },
    },
    ["blackrock_depths/ring_of_law"] = { n = 40 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/the_seven"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/warder_stilgiss"] = {  -- 38 Kaempfe
        { 12675, 0, 40.4, 3.6, 12.1, 100, sync = "cast", loose = true },
        { 15042, 5.5, 13.1, 6.7, 13.3, 100, sync = "instant" },
        { 12674, 8.1, 44, 15, 31, 71, sync = "instant", loose = true },
        { 8599, 13.4, 30, 0, 0, 100, sync = "instant" },
    },
    ["blackrock_depths/watchman_doomgrip"] = {  -- 23 Kaempfe
        { 11971, 5.8, 15.5, 7.1, 15.9, 100, sync = "instant" },
        { 15504, 17, 38.7, 0, 0, 100, sync = "instant", loose = true },
    },
    ["city_of_dalaran/arcane_anomaly"] = {  -- 13 Kaempfe
        { 1240682, 6.3, 17.4, 12.1, 17.8, 100, sync = "cast" },
        { 1241501, 10.6, 13, 18.3, 20.5, 100, sync = "cast" },
    },
    ["city_of_dalaran/arcanic_enigma"] = {  -- 12 Kaempfe
        { 8988, 5.1, 6.1, 37, 37.6, 100, sync = "cast" },
        { 1240869, 10.2, 11.2, 16.9, 18.2, 100, sync = "cast" },
        { 1304455, 10.5, 11.2, 15.5, 16, 100, sync = "instant" },
    },
    ["city_of_dalaran/atrexis"] = {  -- 15 Kaempfe
        { 1303266, 3.6, 6.1, 15.7, 16.1, 100, sync = false },
        { 1303264, 10.5, 11.1, 12.3, 14.4, 100, sync = false },
        { 6713, 15.9, 17.8, 0, 0, 100, sync = false },
    },
    ["city_of_dalaran/fel_ancient"] = {  -- 11 Kaempfe
        { 1240688, 5.2, 6, 15.7, 15.9, 100, sync = false },
        { 1240687, 7, 10, 10.7, 11.4, 100, sync = false },
        { 1240692, 15.5, 16.1, 25.4, 25.7, 100, sync = false, loose = true },
    },
    ["city_of_dalaran/lyn_the_ignored"] = {  -- 10 Kaempfe
        { 17228, 5.7, 6.1, 10.8, 11.4, 100, sync = "instant" },
        { 1304473, 7.3, 14.6, 0, 0, 100, sync = "cast" },
        { 1303266, 10.8, 11, 20.5, 21.9, 100, sync = "instant" },
    },
    ["city_of_dalaran/mana_devourer"] = {  -- 13 Kaempfe
        { 1240738, 5.1, 6.1, 10.9, 17, 100, sync = "instant" },
        { 1240750, 20.2, 20.8, 17.1, 18.2, 100, sync = "cast" },
    },
    ["city_of_dalaran/shade_of_the_archmage"] = {  -- 11 Kaempfe
        { 1304398, 6.9, 14.5, 10.9, 20.3, 100, sync = "instant" },
        { 1241515, 10.6, 12.1, 22.7, 24.3, 100, sync = false },
        { 1303350, 20.6, 21.8, 31.6, 34.2, 100, sync = "instant" },
        { 1303598, 42.2, 46.1, 0, 0, 100, sync = false },
        { 1303599, 44.5, 48.7, 0, 0, 100, sync = "instant" },
    },
    ["city_of_dalaran/unstable_sentinel"] = {  -- 11 Kaempfe
        { 16169, 5.9, 9.3, 11.1, 15.4, 100, sync = "instant" },
        { 1241329, 10.1, 11.6, 11.9, 28, 100, sync = "cast", loose = true },
    },
    ["dire_maul/alzzin"] = {  -- 42 Kaempfe
        { 22662, 2.1, 13.6, 0, 0, 100, sync = "cast" },
        { 22661, 3.3, 32.4, 20.4, 33.7, 100, sync = "cast", loose = true },
        { 22660, 13, 27.8, 24.3, 37.8, 83, sync = false, loose = true },
        { 22688, 13.1, 41.4, 0, 0, 67, sync = false, loose = true },
        { 19319, 16, 38, 8.2, 24.7, 64, sync = false, loose = true },
        { 7948, 20.8, 37.7, 0, 0, 52, sync = "cast" },
    },
    ["dire_maul/captain_kromcrush"] = {  -- 40 Kaempfe
        { 22859, 7.4, 17, 7.2, 14.6, 100, sync = "instant" },
        { 19134, 9.5, 19.7, 24.2, 29.4, 100, sync = "instant", loose = true },
        { 22860, 15.3, 25.7, 0, 0, 100, sync = "instant" },
        { 22857, 21.8, 35.4, 0, 0, 100, sync = "instant" },
    },
    ["dire_maul/guard_fengus"] = {  -- 41 Kaempfe
        { 15749, 0, 6.8, 14.1, 26.7, 85, sync = "instant" },
        { 15580, 8.7, 19.6, 8, 17.3, 100, sync = "instant", loose = true },
        { 11972, 10.8, 21.6, 7.3, 18, 73, sync = "instant" },
        { 10101, 12.5, 26.7, 0, 0, 73, sync = "instant" },
        { 8269, 13, 29.8, 0, 0, 100, sync = "instant" },
    },
    ["dire_maul/guard_moldar"] = {  -- 37 Kaempfe
        { 15749, 0.5, 12.4, 11.4, 22.8, 100, sync = "instant", loose = true },
        { 15580, 8.7, 19.5, 7.6, 12.4, 89, sync = "instant", loose = true },
        { 11972, 10.4, 23.3, 7.3, 14.8, 73, sync = "instant", loose = true },
        { 10101, 13.1, 23.2, 0, 0, 68, sync = "instant" },
        { 8269, 13.7, 20.6, 0, 0, 100, sync = "instant" },
    },
    ["dire_maul/guard_slipkik"] = {  -- 39 Kaempfe
        { 15749, 0, 7.9, 13.3, 27.8, 100, sync = "instant" },
        { 11972, 7.2, 20.8, 8.5, 29.3, 77, sync = "instant", loose = true },
        { 15580, 8.4, 20.3, 8.7, 18.5, 100, sync = "instant" },
        { 8269, 13, 34.4, 0, 0, 100, sync = "instant", loose = true },
        { 10101, 13.3, 23.9, 21.9, 37.1, 74, sync = "instant", loose = true },
    },
    ["dire_maul/hydrospawn"] = {  -- 46 Kaempfe
        { 22421, 7.3, 16.1, 0, 0, 100, sync = "cast" },
        { 22419, 7.5, 17.2, 14.6, 36.6, 100, sync = false, loose = true },
        { 22714, 14.4, 37.4, 0, 0, 100, sync = false, loose = true },
    },
    ["dire_maul/illyanna_ravenoak"] = {  -- 46 Kaempfe
        { 22914, 8.5, 27.9, 12.1, 23, 89, sync = false },
        { 22910, 9.7, 31.8, 24, 40.1, 87, sync = "instant", loose = true },
        { 22908, 14.5, 25.4, 0, 0, 80, sync = false },
    },
    ["dire_maul/immolthar"] = {  -- 41 Kaempfe
        { 16128, 1.1, 14, 8.6, 18.7, 100, sync = "instant", loose = true },
        { 22899, 1.6, 14.6, 7.2, 14.5, 100, sync = "instant" },
        { 5568, 1.9, 13.3, 4.8, 11.3, 100, sync = "instant" },
        { 22950, 2.2, 19, 8.6, 18.1, 100, sync = "instant", loose = true },
    },
    ["dire_maul/king_gordok"] = {  -- 41 Kaempfe
        { 15572, 4.9, 20.8, 4.9, 15.9, 100, sync = false, loose = true },
        { 22886, 8.3, 24.6, 0, 0, 100, sync = false, loose = true },
        { 16727, 8.9, 27.4, 19.7, 27.9, 80, sync = false, loose = true },
        { 15708, 9.7, 28.8, 9.6, 21.8, 80, sync = false },
    },
    ["dire_maul/lethtendris"] = {  -- 35 Kaempfe
        { 12742, 0, 15.9, 0, 0, 89, sync = "cast" },
        { 22709, 0, 9.1, 6.4, 20.5, 80, sync = "cast", loose = true },
        { 17228, 5.1, 26.7, 6.6, 17, 60, sync = false, loose = true },
        { 22710, 8.4, 16.8, 0, 0, 63, sync = "cast" },
    },
    ["dire_maul/magister_kalendris"] = {  -- 38 Kaempfe
        { 17287, 0, 11.2, 0, 0, 100, sync = "cast" },
        { 17146, 0, 19.7, 9.7, 21.2, 74, sync = "instant" },
        { 7645, 3.7, 14.9, 0, 0, 100, sync = "cast" },
        { 22917, 13.5, 30.9, 0, 0, 100, sync = "instant" },
    },
    ["dire_maul/prince_tortheldrin"] = {  -- 45 Kaempfe
        { 22995, 0, 4.1, 0, 0, 67, sync = "instant" },
        { 3391, 3.5, 15.1, 0, 0, 100, sync = "instant" },
        { 22920, 7.5, 20.3, 8.5, 18.4, 100, sync = "instant" },
        { 20537, 8.9, 25.5, 0, 0, 100, sync = "instant" },
        { 15589, 9.8, 23, 9.1, 21.3, 100, sync = "instant" },
        { 1270782, 23.9, 39.5, 0, 0, 100, sync = "instant" },
    },
    ["dire_maul/stomper_kreeg"] = {  -- 26 Kaempfe
        { 15577, 7.9, 20.8, 14.1, 20, 100, sync = "instant", loose = true },
        { 22833, 8.5, 21.1, 0, 0, 100, sync = "instant" },
        { 16740, 8.9, 17.8, 0, 0, 100, sync = "instant" },
        { 8269, 13.4, 18.9, 0, 0, 100, sync = "instant" },
    },
    ["dire_maul/tendris_warpwood"] = {  -- 43 Kaempfe
        { 22994, 0, 19.1, 0, 0, 63, sync = "instant", loose = true },
        { 5568, 7.5, 14.6, 7.3, 14.5, 100, sync = "instant" },
        { 22916, 8.5, 21.2, 17, 23.9, 100, sync = "instant", loose = true },
        { 22924, 12.4, 26.1, 0, 0, 100, sync = "cast" },
    },
    ["dire_maul/tsuzee"] = {  -- 5 Kaempfe
        { 15581, 3.6, 9.6, 14.5, 16.3, 80, sync = "instant" },
        { 12540, 4.7, 15.6, 18.1, 19.4, 100, sync = "instant" },
        { 21060, 8.4, 13.9, 0, 0, 60, sync = "instant" },
    },
    ["dire_maul/zevrim_thornhoof"] = {  -- 46 Kaempfe
        { 22478, 4.7, 15.9, 12.1, 39, 100, sync = "cast", loose = true },
        { 22651, 7.2, 39, 0, 0, 100, sync = "cast", loose = true },
    },
    ["drowned_city/captain_dreadrise"] = {  -- 14 Kaempfe
        { 1282842, 8.6, 12.1, 0, 0, 100, sync = "cast" },
        { 1282860, 12, 15.3, 13.4, 15.7, 100, sync = "cast" },
    },
    ["drowned_city/minloth"] = {  -- 15 Kaempfe
        { 1283250, 3.4, 3.9, 9.9, 11, 100, sync = "cast" },
        { 1283295, 16.8, 25.4, 0, 0, 100, sync = "cast" },
        { 1283233, 17, 18.4, 0, 0, 73, sync = "instant" },
        { 1283313, 27.7, 36.3, 15.7, 15.8, 100, sync = "instant" },
        { 1313471, 30.2, 38.4, 16.9, 17.8, 100, sync = "cast", loose = true },
        { 1283327, 36.6, 46, 0, 0, 100, sync = "instant" },
    },
    ["drowned_city/primeval_elemental"] = {  -- 10 Kaempfe
        { 1290980, 11, 14.6, 0, 0, 100, sync = "instant" },
    },
    ["drowned_city/vartaka"] = {  -- 14 Kaempfe
        { 15284, 2.4, 7, 7.2, 9.5, 100, sync = false },
        { 1282615, 15.8, 20.3, 15.8, 19.9, 100, sync = "cast" },
    },
    ["drowned_city/zulalai"] = {  -- 15 Kaempfe
        { 1282504, 6, 10.4, 18.2, 20.9, 100, sync = "cast" },
        { 1282519, 12.2, 15.1, 10.9, 15.8, 100, sync = "instant" },
        { 1282511, 14.9, 22.1, 0, 0, 100, sync = "cast" },
    },
    ["excavation_site/relic_guardian"] = {  -- 14 Kaempfe
        { 8374, 2, 5.9, 6.6, 17.5, 100, sync = "instant" },
        { 8078, 12.3, 21.4, 17.1, 25.7, 100, sync = "instant" },
        { 10101, 12.7, 26.1, 0, 0, 100, sync = "instant" },
        { 11876, 20.8, 38.5, 0, 0, 86, sync = "instant" },
    },
    ["excavation_site/saltspine"] = {  -- 11 Kaempfe
        { 3604, 5.6, 14.9, 21.7, 36.8, 100, sync = "instant", loose = true },
        { 1316382, 6.2, 14.7, 17.9, 29.3, 100, sync = "instant" },
    },
    ["excavation_site/shadetooth"] = {  -- 14 Kaempfe
        { 13445, 6.2, 16, 14.2, 23.1, 100, sync = "instant" },
        { 14100, 10.3, 15.6, 20.8, 27.9, 100, sync = "instant" },
        { 1284435, 23.8, 45.3, 0, 0, 100, sync = "instant", loose = true },
    },
    ["gnomeregan/crowd_pummeler"] = {  -- 14 Kaempfe
        { 5568, 8.2, 19.7, 0, 0, 50, sync = false },
        { 8374, 9, 16, 0, 0, 64, sync = false },
    },
    ["gnomeregan/electrocutioner"] = {  -- 8 Kaempfe
        { 11082, 11.7, 17.2, 0, 0, 88, sync = "cast" },
    },
    ["gnomeregan/grubbis"] = { n = 8 },  -- gemessen, keine feste Zeit
    ["gnomeregan/thermaplugg"] = {  -- 10 Kaempfe
        { 10101, 11.4, 16.6, 0, 0, 60, sync = false },
        { 11130, 28.7, 49.4, 0, 0, 100, sync = false, loose = true },
    },
    ["gnomeregan/viscous_fallout"] = { n = 8 },  -- gemessen, keine feste Zeit
    ["hall_of_thanes/durgen_dirgehammer"] = {  -- 8 Kaempfe
        { 11977, 4.3, 9.9, 18.2, 21.9, 75, sync = "instant" },
        { 25710, 8.5, 12.9, 8, 10.1, 100, sync = "instant" },
    },
    ["hall_of_thanes/faldrim_anvilmar"] = {  -- 9 Kaempfe
        { 1292602, 6.2, 14.9, 0, 0, 89, sync = "instant" },
        { 13860, 6.6, 8.6, 0, 0, 89, sync = "cast" },
    },
    ["hall_of_thanes/magmatus"] = {  -- 9 Kaempfe
        { 11970, 4.4, 8.4, 7.7, 11.8, 100, sync = "instant" },
        { 1293228, 8.5, 12, 0, 0, 100, sync = "cast" },
    },
    ["hall_of_thanes/plunder"] = {  -- 8 Kaempfe
        { 11130, 6.7, 8.9, 15.4, 17.1, 86, sync = "instant" },
        { 22911, 8.9, 15.2, 20.8, 25.5, 100, sync = "instant" },
        { 21055, 11.7, 14.4, 0, 0, 100, sync = "instant" },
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
        { 16856, 4.2, 6.9, 10.9, 14.7, 100, sync = "instant" },
        { 16244, 6.7, 11.9, 0, 0, 100, sync = "instant" },
        { 15548, 10.1, 15.1, 0, 0, 89, sync = "instant" },
    },
    ["kroldok_stronghold/nargurk"] = {  -- 17 Kaempfe
        { 1280356, 4.5, 8.4, 16.5, 30.1, 100, sync = "cast" },
        { 1280259, 11.3, 14.9, 28.4, 30.6, 88, sync = "instant" },
    },
    ["kroldok_stronghold/overlord_mugg"] = {  -- 20 Kaempfe
        { 1282393, 19.7, 48.9, 0, 0, 100, sync = false, loose = true },
        { 1282394, 31.1, 74.5, 0, 0, 100, sync = false, loose = true },
    },
    ["kroldok_stronghold/slavecrusher_grox"] = {  -- 24 Kaempfe
        { 11428, 4, 7.1, 14.6, 18.1, 100, sync = "instant" },
        { 1280085, 4.2, 8.3, 16.3, 18.2, 100, sync = "instant" },
        { 21049, 12.5, 21.4, 0, 0, 100, sync = "instant" },
    },
    ["kroldok_stronghold/twilight_commander_zarmok"] = {  -- 20 Kaempfe
        { 12057, 6.7, 11.1, 7, 9.4, 100, sync = false },
        { 1280011, 7.3, 10.1, 10.6, 14.3, 100, sync = false },
        { 8599, 13.2, 21.7, 0, 0, 100, sync = false },
    },
    ["kroldok_stronghold/war_handler_ashka"] = {  -- 20 Kaempfe
        { 9128, 0, 1.3, 0, 0, 100, sync = "instant" },
        { 12057, 5, 7.6, 6.7, 10.2, 100, sync = "instant" },
        { 1282076, 9.3, 12.2, 23.9, 27.2, 100, sync = "instant", loose = true },
    },
    ["lower_blackrock_spire/gizrul"] = {  -- 39 Kaempfe
        { 16128, 8.8, 19.8, 13.1, 22.6, 100, sync = "instant" },
    },
    ["lower_blackrock_spire/halycon"] = {  -- 38 Kaempfe
        { 3391, 2.4, 13, 7.3, 16.4, 100, sync = "instant" },
        { 13738, 8.1, 19.4, 7.3, 17.4, 100, sync = "instant" },
    },
    ["lower_blackrock_spire/highlord_omokk"] = {  -- 38 Kaempfe
        { 10101, 8.5, 19.8, 12.5, 20.7, 100, sync = "instant" },
        { 8269, 16.3, 43.8, 0, 0, 100, sync = "instant", loose = true },
    },
    ["lower_blackrock_spire/mor_grayhoof"] = { n = 3 },  -- gemessen, keine feste Zeit
    ["lower_blackrock_spire/mother_smolderweb"] = {  -- 38 Kaempfe
        { 16104, 7.8, 17, 8.5, 18.8, 89, sync = "instant" },
        { 16468, 13.9, 27.1, 0, 0, 76, sync = "instant" },
        { 16103, 17.7, 42.6, 0, 0, 100, sync = "instant", loose = true },
    },
    ["lower_blackrock_spire/overlord_wyrmthalak"] = {  -- 39 Kaempfe
        { 15663, 8.4, 23, 7.6, 15.3, 79, sync = "instant" },
        { 16244, 8.4, 20.6, 19.5, 29.1, 82, sync = "instant", loose = true },
        { 12887, 8.9, 22.6, 12.1, 18.3, 87, sync = "instant", loose = true },
    },
    ["lower_blackrock_spire/quartermaster_zigris"] = {  -- 39 Kaempfe
        { 16497, 7.5, 21, 12.2, 21.7, 100, sync = false },
        { 15609, 9, 21.9, 13.5, 25.8, 100, sync = false },
        { 15504, 18.3, 46.5, 0, 0, 100, sync = "instant", loose = true },
    },
    ["lower_blackrock_spire/shadow_hunter_voshgajin"] = {  -- 39 Kaempfe
        { 16097, 6.5, 11.8, 15.8, 25.2, 100, sync = "instant" },
        { 16098, 13.2, 29.1, 12.6, 32.7, 100, sync = "cast", loose = true },
    },
    ["lower_blackrock_spire/urok_doomhowl"] = {  -- 41 Kaempfe
        { 16509, 7.3, 25, 8.5, 20.8, 85, sync = "instant" },
        { 15580, 9.3, 23.6, 9, 22, 88, sync = "instant" },
        { 16508, 12.8, 28.1, 18.1, 28.1, 70, sync = "instant", loose = true },
    },
    ["lower_blackrock_spire/war_master_voone"] = {  -- 34 Kaempfe
        { 3391, 4.9, 8.8, 4.4, 8.1, 82, sync = false, loose = true },
        { 16075, 8.7, 20.4, 3.9, 8.5, 100, sync = "cast" },
    },
    ["maraudon/celebras"] = {  -- 12 Kaempfe
        { 21807, 0, 4.3, 0, 0, 100, sync = "cast" },
        { 21968, 7.4, 17, 0, 0, 83, sync = "instant" },
        { 12747, 10.9, 21.7, 0, 0, 83, sync = "cast" },
    },
    ["maraudon/landslide"] = {  -- 42 Kaempfe
        { 18670, 8, 34.2, 15.2, 31.8, 100, sync = "instant", loose = true },
        { 5568, 8.1, 25, 7.3, 21.9, 100, sync = "instant", loose = true },
        { 21808, 12.1, 22.7, 32.8, 41.6, 100, sync = "instant", loose = true },
    },
    ["maraudon/lord_vyletongue"] = {  -- 12 Kaempfe
        { 21390, 0, 5.2, 11, 23.9, 100, sync = "cast", loose = true },
        { 16100, 0.7, 16.3, 0, 0, 67, sync = "cast", loose = true },
        { 21655, 6, 12.2, 8.2, 15.5, 100, sync = "instant" },
        { 7964, 10.1, 17.8, 12.8, 21.1, 100, sync = "instant", loose = true },
    },
    ["maraudon/noxxion"] = {  -- 12 Kaempfe
        { 21707, 6, 15, 0, 0, 100, sync = "instant" },
        { 21687, 7.1, 15.6, 7.3, 14.6, 100, sync = "instant" },
        { 10966, 7.5, 30.5, 7.2, 15.8, 100, sync = "instant", loose = true },
    },
    ["maraudon/princess_theradras"] = {  -- 45 Kaempfe
        { 21832, 6.3, 25.8, 8.5, 24.5, 76, sync = "cast", loose = true },
        { 3391, 7.4, 16.4, 7.3, 17, 100, sync = "instant" },
        { 21869, 11, 41.5, 30.1, 55.7, 100, sync = "instant", loose = true },
    },
    ["maraudon/razorlash"] = {  -- 11 Kaempfe
        { 11427, 9.6, 14.3, 0, 0, 100, sync = "instant" },
    },
    ["maraudon/rotgrip"] = { n = 4 },  -- gemessen, keine feste Zeit
    ["maraudon/tinkerer_gizlock"] = {  -- 42 Kaempfe
        { 9143, 0, 11, 4.9, 17.1, 86, sync = false, loose = true },
        { 21833, 8.1, 19.8, 18.9, 27.5, 100, sync = "instant" },
    },
    ["onyxias_hort/onyxia"] = {  -- 30 Kaempfe
        { 19983, 3.9, 7.2, 0, 0, 100, sync = false },
        { 18435, 12.1, 20.4, 0, 0, 100, sync = false },
        { 15847, 15.7, 20.6, 0, 0, 100, sync = false },
    },
    ["ragefire_chasm/bazzalan"] = {  -- 11 Kaempfe
        { 14873, 5.5, 15.7, 5.1, 8.5, 100, sync = "instant" },
    },
    ["ragefire_chasm/jergosh"] = {  -- 7 Kaempfe
        { 18267, 4.1, 13.8, 8.5, 15.3, 100, sync = "instant" },
        { 20800, 4.8, 13, 6.1, 11.5, 100, sync = "cast" },
    },
    ["ragefire_chasm/oggleflint"] = {  -- 12 Kaempfe
        { 5532, 6.3, 9.4, 8, 11.8, 100, sync = "instant" },
    },
    ["ragefire_chasm/taragaman"] = {  -- 12 Kaempfe
        { 11970, 5.6, 16.8, 8.5, 12, 100, sync = "instant", loose = true },
        { 18072, 8, 20.9, 7, 9.7, 100, sync = "instant" },
    },
    ["razorfen_downs/amnennar"] = {  -- 13 Kaempfe
        { 15530, 0, 0, 3.6, 11.4, 100, sync = "cast", loose = true },
        { 15531, 7.4, 17.7, 9.6, 19, 100, sync = "instant" },
        { 12642, 12.9, 18.2, 6.1, 15.6, 100, sync = "instant" },
        { 13009, 17.3, 27.9, 0, 0, 69, sync = "instant" },
    },
    ["razorfen_downs/glutton"] = {  -- 14 Kaempfe
        { 12795, 19.6, 39.7, 0, 0, 100, sync = "instant", loose = true },
    },
    ["razorfen_downs/mordresh"] = {  -- 13 Kaempfe
        { 12470, 7.7, 23.1, 7.3, 19.3, 100, sync = "instant" },
    },
    ["razorfen_downs/plaguemaw"] = {  -- 10 Kaempfe
        { 12946, 4.8, 8.8, 11, 20.5, 100, sync = "instant" },
    },
    ["razorfen_downs/tutenkash"] = {  -- 16 Kaempfe
        { 12252, 4.7, 13.6, 14.6, 20.9, 100, sync = "instant" },
        { 12255, 7, 19.4, 0, 0, 100, sync = "instant" },
    },
    ["razorfen_kraul/agathelos"] = {  -- 11 Kaempfe
        { 8285, 8.2, 12.3, 0, 0, 100, sync = "instant" },
    },
    ["razorfen_kraul/aggem_thorncurse"] = {  -- 10 Kaempfe
        { 8286, 3.6, 9.7, 0, 0, 100, sync = "cast" },
        { 14900, 4.9, 14.7, 0, 0, 50, sync = "cast" },
    },
    ["razorfen_kraul/charlga_razorflank"] = {  -- 12 Kaempfe
        { 8361, 7, 22.8, 23.9, 51.4, 100, sync = "instant", loose = true },
        { 6077, 10.6, 23, 14.1, 33.6, 100, sync = "instant", loose = true },
    },
    ["razorfen_kraul/death_speaker_jargba"] = {  -- 11 Kaempfe
        { 14515, 7.8, 17, 0, 0, 100, sync = false },
    },
    ["razorfen_kraul/overlord_ramtusk"] = {  -- 11 Kaempfe
        { 15548, 7.3, 15.5, 13.9, 23.8, 100, sync = "instant", loose = true },
        { 9128, 8.3, 16.1, 0, 0, 100, sync = "instant" },
    },
    ["razorfen_kraul/roogug"] = { n = 9 },  -- gemessen, keine feste Zeit
    ["ruins_of_lordaeron/bjork"] = {  -- 6 Kaempfe
        { 14099, 6.3, 17.2, 5.9, 13.5, 83, sync = "instant" },
        { 1301635, 13, 20.2, 0, 0, 100, sync = "cast" },
    },
    ["ruins_of_lordaeron/rathmael"] = {  -- 7 Kaempfe
        { 18399, 12.3, 17.8, 0, 0, 83, sync = "cast" },
    },
    ["ruins_of_lordaeron/the_abandoned"] = {  -- 6 Kaempfe
        { 14907, 3.3, 9.9, 0, 0, 67, sync = "instant" },
        { 1266011, 5, 13.4, 9.8, 15.8, 60, sync = "cast" },
    },
    ["ruins_of_lordaeron/the_butcher"] = {  -- 6 Kaempfe
        { 5568, 5.3, 19.3, 0, 0, 100, sync = "instant" },
        { 17307, 10.7, 14.2, 17.1, 20.6, 75, sync = "instant" },
    },
    ["ruins_of_lordaeron/viktor_the_vile"] = {  -- 6 Kaempfe
        { 3358, 10.9, 23.2, 0, 0, 100, sync = "instant" },
    },
    ["ruins_of_lordaeron/witherfang"] = {  -- 7 Kaempfe
        { 3358, 6.3, 21.2, 0, 0, 71, sync = "instant" },
    },
    ["scarlet_monastery/arcanist_doan"] = {  -- 15 Kaempfe
        { 9433, 1, 6.1, 0, 0, 100, sync = "instant" },
        { 8988, 7, 30.6, 13.6, 34.8, 100, sync = "cast", loose = true },
        { 13323, 12.6, 35.3, 15.4, 28.5, 100, sync = "cast", loose = true },
        { 9438, 12.7, 25.9, 0, 0, 100, sync = "instant" },
        { 9435, 13.9, 27.1, 0, 0, 100, sync = "cast" },
    },
    ["scarlet_monastery/bloodmage_thalnos"] = {  -- 12 Kaempfe
        { 9613, 0, 0, 0, 0, 100, sync = "cast" },
        { 8053, 4, 19.1, 9.5, 16.8, 100, sync = "instant", loose = true },
        { 12470, 7.5, 17.5, 8, 15.8, 100, sync = "instant" },
        { 8814, 9, 25.5, 0, 0, 100, sync = "cast" },
    },
    ["scarlet_monastery/herod"] = {  -- 19 Kaempfe
        { 22540, 5.8, 32.9, 7.7, 22.5, 89, sync = "instant", loose = true },
        { 8989, 10.8, 14.7, 15.9, 23.2, 100, sync = "instant" },
        { 8269, 21.7, 43.7, 0, 0, 100, sync = "instant", loose = true },
    },
    ["scarlet_monastery/high_inquisitor_fairbanks"] = {  -- 18 Kaempfe
        { 8282, 2.6, 22.6, 0, 0, 89, sync = false },
        { 15090, 4.2, 15.1, 7.4, 16.2, 89, sync = "instant", loose = true },
        { 12039, 12.4, 23.5, 0, 0, 78, sync = false },
        { 11647, 19.6, 32.6, 0, 0, 77, sync = "instant" },
    },
    ["scarlet_monastery/houndmaster_loksey"] = {  -- 13 Kaempfe
        { 6742, 8.1, 22.8, 14.6, 28.7, 100, sync = "instant", loose = true },
    },
    ["scarlet_monastery/interrogator_vishas"] = {  -- 11 Kaempfe
        { 2767, 2.4, 9.1, 6.4, 15.8, 100, sync = "instant" },
    },
    ["scarlet_monastery/whitemane"] = {  -- 19 Kaempfe
        { 22187, 57, 98.1, 13.6, 27.5, 100, sync = false, loose = true },
    },
    ["scholomance/blood_steward"] = {  -- 13 Kaempfe
        { 12493, 6.5, 31.9, 6, 14.3, 100, sync = false, loose = true },
        { 3609, 11, 51.3, 27.3, 37.4, 100, sync = false, loose = true },
    },
    ["scholomance/darkmaster_gandling"] = {  -- 30 Kaempfe
        { 17950, 8.5, 25.6, 13.3, 36.7, 100, sync = "cast", loose = true },
        { 12040, 8.5, 19.6, 7.9, 23.2, 100, sync = "instant", loose = true },
        { 18702, 11.5, 39.9, 30, 49.9, 100, sync = "cast", loose = true },
    },
    ["scholomance/darkreaver"] = {  -- 17 Kaempfe
        { 17393, 12.2, 28.6, 0, 0, 100, sync = "cast" },
        { 429688, 16.6, 34.6, 0, 0, 88, sync = "cast" },
        { 15754, 19.8, 49.2, 7.2, 19.4, 88, sync = "instant", loose = true },
        { 22644, 22.4, 51.2, 13.9, 26.4, 88, sync = "instant", loose = true },
        { 23261, 50.5, 71.6, 0, 0, 100, sync = "instant", loose = true },
    },
    ["scholomance/instructor_malicia"] = {  -- 30 Kaempfe
        { 13747, 7.3, 23.5, 13.4, 24.3, 100, sync = "instant" },
        { 17831, 7.3, 33.1, 30.5, 38.2, 100, sync = "instant", loose = true },
        { 17843, 9.6, 25, 15.9, 26.9, 100, sync = "cast" },
        { 18376, 13.5, 26.8, 0, 0, 100, sync = "cast", loose = true },
        { 8362, 19.2, 41.3, 20.5, 29.1, 87, sync = "cast", loose = true },
        { 15586, 20.8, 41.9, 16, 30.9, 77, sync = "cast", loose = true },
    },
    ["scholomance/jandice_barov"] = {  -- 40 Kaempfe
        { 8994, 9.6, 33.7, 14.6, 31.1, 100, sync = "cast", loose = true },
        { 16098, 9.7, 32.9, 14.3, 33.6, 100, sync = "cast", loose = true },
        { 17773, 9.7, 25.8, 30.2, 34.9, 100, sync = "instant", loose = true },
    },
    ["scholomance/kirtonos"] = {  -- 42 Kaempfe
        { 18144, 8.8, 31.9, 9.6, 19.3, 100, sync = "instant", loose = true },
        { 12882, 9.8, 24.2, 8.4, 18.5, 100, sync = "instant" },
        { 8379, 9.9, 24.7, 10, 18.2, 100, sync = "instant" },
        { 6016, 10, 24.5, 0, 0, 86, sync = "instant" },
        { 16467, 16.7, 20.4, 17, 27.8, 100, sync = "instant", loose = true },
    },
    ["scholomance/lady_illucia_barov"] = {  -- 30 Kaempfe
        { 14515, 3.7, 20.6, 8.5, 24.4, 100, sync = "cast", loose = true },
        { 17289, 4.4, 29.6, 0, 0, 100, sync = "instant", loose = true },
        { 12528, 7.3, 28.1, 15.9, 25.1, 100, sync = "cast", loose = true },
        { 12542, 8, 27.3, 9.7, 21.4, 100, sync = "cast" },
        { 18671, 10.9, 33.4, 21, 31.9, 100, sync = "instant", loose = true },
    },
    ["scholomance/lord_alexei_barov"] = {  -- 30 Kaempfe
        { 17820, 7.4, 17.8, 12.1, 19.6, 100, sync = "cast" },
    },
    ["scholomance/lorekeeper_polkelt"] = {  -- 30 Kaempfe
        { 18151, 7.1, 31.8, 19.4, 26.8, 83, sync = "instant", loose = true },
        { 18149, 8.3, 26.4, 0, 0, 87, sync = "cast", loose = true },
        { 8245, 11.7, 26.2, 13.6, 24.3, 100, sync = "cast", loose = true },
    },
    ["scholomance/marduk_blackpool"] = {  -- 30 Kaempfe
        { 12040, 7.5, 18.1, 7.3, 16.2, 100, sync = "instant" },
        { 17228, 8.2, 18.3, 7.1, 15.3, 100, sync = "instant" },
        { 15754, 8.4, 18.9, 8.8, 15, 100, sync = "instant" },
    },
    ["scholomance/ras_frostwhisper"] = {  -- 45 Kaempfe
        { 8398, 6.1, 29.2, 8.5, 28, 100, sync = "cast", loose = true },
        { 18763, 8.5, 28.1, 12.2, 37.5, 89, sync = "cast", loose = true },
        { 18099, 9.8, 37.5, 9, 25.5, 80, sync = "instant", loose = true },
        { 12096, 11.4, 33.7, 13.5, 27.5, 100, sync = "cast", loose = true },
        { 18100, 15, 35.1, 13.2, 27.5, 51, sync = "instant", loose = true },
    },
    ["scholomance/rattlegore"] = {  -- 30 Kaempfe
        { 10101, 7.5, 20.8, 7, 18.4, 100, sync = "instant" },
        { 18368, 7.6, 22.3, 6.4, 19.4, 100, sync = "instant", loose = true },
        { 16727, 10.7, 20.8, 13.3, 25.4, 100, sync = "instant" },
    },
    ["scholomance/the_ravenian"] = {  -- 30 Kaempfe
        { 15550, 2.7, 17.3, 0, 0, 100, sync = "instant" },
        { 18670, 7.5, 23.7, 7.4, 27.3, 100, sync = "instant", loose = true },
        { 17963, 10.7, 26.9, 8.5, 17.1, 100, sync = "instant", loose = true },
        { 15584, 10.8, 27, 11.5, 23, 100, sync = "instant", loose = true },
    },
    ["scholomance/theolen_krastinov"] = {  -- 30 Kaempfe
        { 16509, 8.5, 22.3, 9.3, 15.8, 100, sync = "instant" },
        { 18103, 9.5, 21, 8.5, 17.1, 100, sync = "instant" },
        { 8269, 14.5, 25.5, 0, 0, 100, sync = "instant" },
    },
    ["scholomance/vectus"] = {  -- 43 Kaempfe
        { 18399, 0, 6.7, 0, 0, 100, sync = "cast" },
        { 16046, 11.7, 22, 9.9, 27, 76, sync = false, loose = true },
    },
    ["shadowfang_keep/archmage_arugal"] = {  -- 9 Kaempfe
        { 7803, 3.1, 16.1, 26.8, 49.5, 89, sync = "instant", loose = true },
        { 7621, 18.7, 27.2, 23.2, 44.9, 75, sync = "instant", loose = true },
    },
    ["shadowfang_keep/arugals_voidwalker"] = { n = 9 },  -- gemessen, keine feste Zeit
    ["shadowfang_keep/baron_silverlaine"] = {  -- 9 Kaempfe
        { 7068, 0, 5.5, 0, 0, 100, sync = "cast" },
    },
    ["shadowfang_keep/commander_springvale"] = {  -- 8 Kaempfe
        { 5588, 3.3, 10.4, 0, 0, 100, sync = "instant" },
        { 1026, 6.3, 24.8, 18.9, 23.7, 100, sync = "cast" },
        { 642, 11.5, 35.3, 0, 0, 100, sync = "instant", loose = true },
    },
    ["shadowfang_keep/deathsworn_captain"] = {  -- 3 Kaempfe
        { 5532, 2.2, 12.6, 0, 0, 100, sync = "instant" },
        { 9080, 3, 9.9, 0, 0, 100, sync = "instant" },
    },
    ["shadowfang_keep/fenrus"] = {  -- 9 Kaempfe
        { 7125, 5.9, 11.7, 0, 0, 100, sync = "cast" },
    },
    ["shadowfang_keep/odo"] = {  -- 9 Kaempfe
        { 7481, 9.9, 22.2, 0, 0, 89, sync = "cast" },
        { 7483, 14.1, 30.5, 0, 0, 89, sync = "cast" },
        { 7484, 18.2, 35.7, 0, 0, 100, sync = "cast" },
    },
    ["shadowfang_keep/razorclaw"] = { n = 9 },  -- gemessen, keine feste Zeit
    ["shadowfang_keep/rethilgore"] = {  -- 9 Kaempfe
        { 7295, 4.1, 14.8, 0, 0, 78, sync = "cast" },
    },
    ["shadowfang_keep/wolf_master_nandos"] = {  -- 9 Kaempfe
        { 7489, 9.1, 29.7, 0, 0, 56, sync = false, loose = true },
    },
    ["shapers_terrace/bolt"] = {  -- 30 Kaempfe
        { 1310513, 3.6, 6.5, 6, 7.7, 100, sync = "instant" },
        { 15588, 7.1, 10.9, 12.1, 16.5, 100, sync = "instant" },
    },
    ["shapers_terrace/cinder"] = {  -- 30 Kaempfe
        { 1310512, 10.9, 14.5, 20.7, 24.6, 100, sync = "instant" },
    },
    ["shapers_terrace/direhorn_matriarch"] = {  -- 38 Kaempfe
        { 1287886, 4.8, 8.3, 10.8, 14.8, 100, sync = "cast" },
        { 1287872, 11.2, 16.5, 18.2, 22.2, 100, sync = "cast" },
        { 1287876, 12.5, 21.7, 0, 0, 89, sync = "cast", loose = true },
        { 1287879, 14.9, 25.5, 0, 0, 87, sync = "instant" },
    },
    ["shapers_terrace/izharel_and_torrel"] = {  -- 30 Kaempfe
        { 1287756, 2.6, 4.1, 6.1, 9.7, 67, sync = "instant" },
        { 15089, 6.2, 15.6, 15.8, 20, 100, sync = "instant" },
        { 1287747, 18.6, 45.1, 0, 0, 67, sync = "instant", loose = true },
    },
    ["shapers_terrace/nanaya"] = {  -- 30 Kaempfe
        { 1290464, 6.1, 22.4, 14.6, 25.7, 100, sync = false },
        { 1290506, 12.1, 35.4, 0, 0, 50, sync = false, loose = true },
        { 1290507, 14.4, 41.5, 0, 0, 53, sync = false, loose = true },
        { 1290508, 15.4, 40, 0, 0, 50, sync = false, loose = true },
        { 1291167, 21.4, 49.4, 0, 0, 50, sync = false, loose = true },
        { 1290463, 27.7, 50.8, 25.4, 34.1, 63, sync = false, loose = true },
    },
    ["shapers_terrace/snowtalon"] = {  -- 30 Kaempfe
        { 1310514, 2.4, 4.8, 4.9, 8.5, 100, sync = "instant" },
        { 1310354, 7.3, 11, 11.6, 15, 100, sync = "instant" },
    },
    ["shapers_terrace/thunderhoof"] = {  -- 30 Kaempfe
        { 8078, 5, 11, 11, 17.1, 100, sync = "instant" },
        { 1310513, 7.1, 10.9, 12, 15.8, 100, sync = "instant" },
        { 12553, 7.4, 23.2, 16.9, 24.9, 100, sync = "instant" },
        { 6535, 11.9, 14.8, 18.2, 25.1, 100, sync = "cast", loose = true },
    },
    ["shapers_terrace/titanosaur"] = {  -- 30 Kaempfe
        { 1294313, 16.8, 23, 36.8, 40.9, 100, sync = "instant", loose = true },
    },
    ["shapers_terrace/venomridge"] = {  -- 30 Kaempfe
        { 1310365, 5.9, 8.7, 16.6, 20.6, 100, sync = "instant" },
        { 3604, 12.5, 16.1, 20.8, 23, 100, sync = "instant", loose = true },
    },
    ["shapers_terrace/vitrix"] = {  -- 30 Kaempfe
        { 1312870, 3.6, 6.1, 10.9, 14.9, 100, sync = "instant" },
        { 1312869, 7.4, 14.5, 10.9, 15.7, 100, sync = "instant" },
    },
    ["stratholme/archivist_galford"] = {  -- 30 Kaempfe
        { 17366, 1.5, 13.2, 6.1, 19.7, 80, sync = "instant", loose = true },
        { 17274, 4.6, 16, 9.1, 16, 100, sync = "cast", loose = true },
        { 17293, 8.3, 20.7, 8.5, 16.5, 83, sync = "cast", loose = true },
    },
    ["stratholme/balnazzar"] = {  -- 30 Kaempfe
        { 17287, 6, 29.8, 8.5, 22, 100, sync = "cast", loose = true },
        { 17284, 9.6, 21.1, 0, 0, 77, sync = false },
        { 17286, 10.8, 19.5, 0, 0, 67, sync = false },
        { 17405, 20.5, 37.5, 26.8, 38.3, 100, sync = "cast", loose = true },
        { 1326114, 29.8, 51.2, 11, 14.6, 100, sync = "cast", loose = true },
        { 13704, 46.2, 61.7, 0, 0, 65, sync = false },
    },
    ["stratholme/baron_rivendare"] = {  -- 38 Kaempfe
        { 17434, 5.1, 32.8, 9.8, 33.4, 100, sync = "cast", loose = true },
        { 17435, 5.1, 38.8, 9.4, 26.5, 100, sync = "cast", loose = true },
        { 17393, 6.1, 30.8, 10.6, 29.6, 100, sync = "cast", loose = true },
        { 15754, 9.2, 29.9, 8.5, 29.3, 100, sync = "instant", loose = true },
        { 15708, 10.2, 27.3, 7.5, 25.6, 89, sync = "instant", loose = true },
    },
    ["stratholme/baroness_anastari"] = {  -- 39 Kaempfe
        { 16867, 5, 37.9, 9.9, 26.8, 100, sync = "instant", loose = true },
        { 18327, 8.5, 35.4, 15.8, 29.2, 100, sync = false, loose = true },
    },
    ["stratholme/black_guard_swordsmith"] = { n = 44 },  -- gemessen, keine feste Zeit
    ["stratholme/cannon_master_willey"] = {  -- 30 Kaempfe
        { 16496, 0, 0, 0, 0, 80, sync = "cast", loose = true },
        { 17279, 5.8, 6.1, 6, 6.1, 100, sync = "instant" },
        { 15615, 7.3, 19.4, 6.9, 13.5, 73, sync = "instant" },
        { 10101, 7.4, 15.4, 12.1, 17.1, 100, sync = "instant" },
    },
    ["stratholme/crimson_hammersmith"] = {  -- 45 Kaempfe
        { 17445, 11.7, 18.9, 13.7, 22.2, 89, sync = "instant", loose = true },
    },
    ["stratholme/fras_siabi"] = {  -- 28 Kaempfe
        { 17294, 4.8, 15.7, 6.1, 15.1, 100, sync = "cast" },
        { 7964, 7.3, 18.4, 12, 21.4, 100, sync = "instant" },
    },
    ["stratholme/hearthsinger_forresten"] = {  -- 44 Kaempfe
        { 16244, 6, 16.2, 0, 0, 70, sync = "instant" },
        { 16798, 6.3, 15.7, 9.3, 13.4, 70, sync = false, loose = true },
    },
    ["stratholme/jarien_and_sothos"] = {  -- 4 Kaempfe
        { 22575, 1.8, 8.4, 7.3, 14.8, 100, sync = false },
        { 12169, 5.5, 6.4, 5.3, 6.1, 100, sync = false },
        { 15655, 5.5, 6.4, 14.6, 18.2, 100, sync = false },
        { 27646, 10.4, 11.3, 10.9, 11, 100, sync = false },
        { 27641, 11.2, 12.5, 0, 0, 100, sync = "cast" },
        { 20812, 14.5, 27.8, 0, 0, 100, sync = false },
    },
    ["stratholme/magistrate_barthilas"] = {  -- 39 Kaempfe
        { 14099, 7.4, 18, 7, 15, 87, sync = false, loose = true },
        { 10887, 13, 24.4, 0, 0, 82, sync = false },
    },
    ["stratholme/maleki_the_pallid"] = {  -- 39 Kaempfe
        { 16869, 8.9, 25.6, 12.1, 25.4, 77, sync = false },
        { 17238, 13.4, 33.6, 6.3, 17.4, 74, sync = false, loose = true },
    },
    ["stratholme/malor_the_zealous"] = {  -- 30 Kaempfe
        { 12734, 6.2, 19.6, 7.9, 13.8, 83, sync = "instant", loose = true },
        { 16172, 10.7, 19.3, 0, 0, 77, sync = "instant" },
        { 15493, 11.1, 24.3, 4.6, 17.7, 83, sync = "cast", loose = true },
    },
    ["stratholme/nerubenkan"] = {  -- 38 Kaempfe
        { 4962, 5, 21.1, 7.3, 15.7, 100, sync = false },
        { 17235, 6.8, 10.8, 26.5, 29.2, 100, sync = false, loose = true },
        { 6016, 11.8, 32.4, 0, 0, 58, sync = "instant", loose = true },
    },
    ["stratholme/ramstein"] = {  -- 39 Kaempfe
        { 5568, 6.1, 14.6, 9.8, 17.7, 100, sync = "instant" },
        { 17307, 8.2, 15.8, 14.4, 23.4, 100, sync = "instant", loose = true },
    },
    ["stratholme/skul"] = {  -- 11 Kaempfe
        { 15230, 7, 16.9, 4.8, 11.2, 100, sync = false },
        { 15499, 7.1, 20.5, 7.1, 18.2, 100, sync = "instant", loose = true },
    },
    ["stratholme/stonespine"] = {  -- 38 Kaempfe
        { 14331, 4.8, 14.4, 4.8, 11, 100, sync = "instant" },
    },
    ["stratholme/the_unforgiven"] = {  -- 42 Kaempfe
        { 14907, 4.9, 11.4, 9.7, 14.6, 100, sync = "instant" },
    },
    ["stratholme/timmy_the_cruel"] = {  -- 30 Kaempfe
        { 17470, 4.8, 13.9, 5.1, 10.1, 100, sync = "instant" },
        { 8599, 11.6, 24.4, 0, 0, 100, sync = "instant" },
    },
    ["sunken_temple/atalalarion"] = {  -- 16 Kaempfe
        { 12887, 7.4, 18.5, 0, 0, 100, sync = "instant" },
        { 6524, 10.2, 19.4, 0, 0, 75, sync = "instant" },
    },
    ["sunken_temple/dreamscythe"] = {  -- 22 Kaempfe
        { 12884, 2.3, 9.3, 10.6, 14.6, 100, sync = "instant" },
        { 12882, 7.9, 18.3, 0, 0, 86, sync = "instant" },
    },
    ["sunken_temple/eranikus"] = {  -- 40 Kaempfe
        { 12891, 7.6, 24.5, 18.2, 27.1, 100, sync = "instant" },
        { 3391, 8.5, 20.7, 7.3, 20.5, 100, sync = "instant" },
        { 12890, 10.7, 23.6, 23.2, 37.2, 100, sync = "cast", loose = true },
        { 11876, 12, 35.3, 12.2, 25.9, 80, sync = "instant", loose = true },
    },
    ["sunken_temple/jammalan"] = {  -- 36 Kaempfe
        { 12468, 8.5, 16.7, 0, 0, 86, sync = "cast" },
        { 12492, 8.5, 24.8, 9.1, 14, 83, sync = "cast", loose = true },
        { 8376, 9.1, 23.3, 0, 0, 67, sync = "cast" },
    },
    ["sunken_temple/morphaz"] = {  -- 40 Kaempfe
        { 12884, 1.5, 6.3, 7.4, 18, 100, sync = "instant" },
        { 12882, 7.3, 17.2, 16.7, 25.9, 100, sync = "instant", loose = true },
    },
    ["sunken_temple/weaver"] = {  -- 37 Kaempfe
        { 12884, 1.3, 7.3, 7.8, 15.8, 100, sync = "instant", loose = true },
        { 12882, 4.9, 15.7, 0, 0, 73, sync = "instant" },
    },
    ["the_deadmines/captain_greenskin"] = {  -- 14 Kaempfe
        { 5532, 4.3, 28.4, 0, 0, 71, sync = "instant", loose = true },
        { 5208, 5, 13.2, 0, 0, 100, sync = "cast" },
    },
    ["the_deadmines/cookie"] = {  -- 4 Kaempfe
        { 6306, 3.2, 17, 0, 0, 100, sync = "cast" },
        { 5174, 11.8, 31.3, 0, 0, 100, sync = "cast" },
    },
    ["the_deadmines/edwin_vancleef"] = {  -- 17 Kaempfe
        { 5200, 5, 38.6, 0, 0, 100, sync = "instant", loose = true },
        { 3391, 6.5, 11.9, 9.7, 15.8, 87, sync = "instant" },
    },
    ["the_deadmines/gilnid"] = {  -- 17 Kaempfe
        { 5213, 3.9, 12.7, 0, 0, 100, sync = "cast" },
    },
    ["the_deadmines/mr_smite"] = {  -- 16 Kaempfe
        { 6432, 11.3, 37.6, 14.6, 23.2, 100, sync = "instant", loose = true },
        { 3391, 22.6, 52.4, 0, 0, 81, sync = "instant", loose = true },
        { 6435, 37.8, 70.4, 6.1, 7.9, 73, sync = "instant", loose = true },
    },
    ["the_deadmines/rhahkzor"] = {  -- 21 Kaempfe
        { 6304, 0, 8.7, 17, 22.8, 100, sync = "instant" },
    },
    ["the_deadmines/sneeds_shredder"] = {  -- 23 Kaempfe
        { 7399, 3.3, 14, 0, 0, 78, sync = false },
        { 3603, 4.7, 18.9, 0, 0, 78, sync = false },
    },
    ["the_stockade/bazil_thredd"] = {  -- 18 Kaempfe
        { 7964, 4.5, 19.5, 11.9, 22.9, 100, sync = "instant", loose = true },
        { 9128, 7, 15.8, 0, 0, 100, sync = "instant" },
    },
    ["the_stockade/bruegal"] = { n = 3 },  -- gemessen, keine feste Zeit
    ["the_stockade/dextren_ward"] = {  -- 13 Kaempfe
        { 11976, 4.7, 20.5, 7.8, 25.1, 100, sync = "instant", loose = true },
        { 19134, 5.8, 10, 11.8, 17.3, 75, sync = "instant", loose = true },
    },
    ["the_stockade/hamhock"] = {  -- 20 Kaempfe
        { 421, 3.7, 13.3, 0, 0, 85, sync = "cast" },
        { 6742, 7.3, 18.7, 0, 0, 89, sync = "instant" },
    },
    ["the_stockade/kam_deepfury"] = {  -- 18 Kaempfe
        { 7164, 1.2, 6.5, 0, 0, 100, sync = "instant" },
        { 8242, 2.4, 10.9, 0, 0, 100, sync = "instant" },
    },
    ["the_stockade/targorr"] = {  -- 18 Kaempfe
        { 3391, 3.2, 11, 6.3, 14.9, 100, sync = "instant", loose = true },
        { 8599, 8.8, 44.9, 0, 0, 100, sync = "instant", loose = true },
    },
    ["uldaman/ancient_stone_keeper"] = {  -- 32 Kaempfe
        { 10132, 7.5, 14.9, 31.7, 38.7, 100, sync = "instant", loose = true },
    },
    ["uldaman/archaedas"] = {  -- 19 Kaempfe
        { 10252, 12.9, 28.7, 0, 0, 100, sync = "instant" },
        { 10258, 23.2, 62.1, 0, 0, 100, sync = "cast", loose = true },
        { 6524, 42.1, 67.2, 0, 0, 100, sync = "instant", loose = true },
    },
    ["uldaman/galgann"] = {  -- 31 Kaempfe
        { 11969, 4.8, 18.9, 0, 0, 100, sync = "instant" },
        { 8053, 5.8, 22.9, 10.7, 26.3, 100, sync = "instant", loose = true },
        { 9482, 7, 29.2, 9.7, 26.8, 100, sync = "cast", loose = true },
        { 3356, 7.3, 33.9, 13.4, 23.9, 100, sync = "cast", loose = true },
    },
    ["uldaman/grimlok"] = {  -- 32 Kaempfe
        { 9532, 0, 5.2, 0, 0, 100, sync = "cast" },
        { 6742, 6.5, 26.7, 0, 0, 72, sync = "instant", loose = true },
        { 8292, 8.3, 19.3, 8.7, 17.1, 100, sync = "cast" },
        { 11892, 16.5, 43.1, 15.3, 39.3, 62, sync = "cast", loose = true },
    },
    ["uldaman/ironaya"] = {  -- 31 Kaempfe
        { 10101, 19.5, 29.8, 24.5, 54.2, 79, sync = false, loose = true },
        { 11876, 21.9, 35.6, 23.1, 51.7, 68, sync = false, loose = true },
    },
    ["uldaman/obsidian_sentinel"] = {  -- 30 Kaempfe
        { 10061, 4.4, 7.4, 0, 0, 100, sync = false },
    },
    ["uldaman/revelosh"] = {  -- 32 Kaempfe
        { 16006, 10.5, 27.1, 0, 0, 62, sync = false },
    },
    ["uldaman/the_lost_dwarves"] = {  -- 32 Kaempfe
        { 6268, 1.1, 8.9, 6.1, 10.7, 88, sync = "instant" },
        { 14516, 8, 18.1, 13.7, 26.4, 62, sync = "instant" },
        { 8242, 8.5, 22, 9.7, 22.5, 100, sync = "instant" },
    },
    ["upper_blackrock_spire/general_drakkisath"] = {  -- 37 Kaempfe
        { 16789, 0.6, 8.9, 34.7, 62, 100, sync = "instant", loose = true },
        { 16419, 8.8, 32.8, 11.3, 24.2, 100, sync = "cast", loose = true },
        { 15588, 8.8, 31.7, 13.3, 32, 100, sync = "instant", loose = true },
        { 15754, 9.8, 41, 9.1, 33, 100, sync = "instant", loose = true },
        { 16805, 11.3, 36.3, 17.8, 34.4, 100, sync = "instant", loose = true },
        { 12097, 11.9, 34.4, 14.5, 33.5, 100, sync = "instant", loose = true },
    },
    ["upper_blackrock_spire/goraluk_anvilcrack"] = {  -- 44 Kaempfe
        { 6253, 5.7, 24.6, 12.8, 16.3, 80, sync = "instant", loose = true },
        { 15580, 10, 24.3, 9.6, 13.1, 81, sync = "instant", loose = true },
    },
    ["upper_blackrock_spire/jed_runewatcher"] = {  -- 45 Kaempfe
        { 15749, 0.9, 36.7, 0, 0, 69, sync = "instant", loose = true },
        { 11972, 6.1, 42.1, 0, 0, 61, sync = "instant", loose = true },
    },
    ["upper_blackrock_spire/lord_valthalak"] = {  -- 44 Kaempfe
        { 27286, 6.1, 15.8, 8.5, 29.6, 100, sync = false, loose = true },
        { 27249, 10.9, 15.8, 10.9, 17, 100, sync = false },
        { 27382, 92.3, 134.4, 0, 0, 100, sync = false, loose = true },
    },
    ["upper_blackrock_spire/pyroguard_emberseer"] = {  -- 37 Kaempfe
        { 16536, 3.7, 10.7, 5.5, 12.2, 100, sync = "instant" },
        { 16079, 7.7, 15.1, 0, 0, 68, sync = "instant" },
    },
    ["upper_blackrock_spire/solakar_flamewreath"] = {  -- 45 Kaempfe
        { 16727, 10, 39.2, 0, 0, 89, sync = "instant", loose = true },
    },
    ["upper_blackrock_spire/the_beast"] = {  -- 36 Kaempfe
        { 16636, 0, 16.5, 7.2, 14.9, 100, sync = "instant" },
        { 15570, 6.6, 15.8, 7.2, 15.7, 100, sync = "instant" },
        { 16144, 7.2, 17.8, 6.1, 14.6, 100, sync = "instant" },
        { 16785, 8.1, 23.3, 7.3, 18.2, 100, sync = "instant" },
        { 16788, 8.3, 16.9, 9.7, 16.2, 100, sync = "cast" },
        { 14100, 8.4, 19.8, 13.7, 24.6, 100, sync = "instant" },
    },
    ["upper_blackrock_spire/warchief_rend_blackhand"] = {  -- 36 Kaempfe
        { 16390, 7.3, 24.6, 9, 22.9, 72, sync = "cast", loose = true },
        { 16350, 9.8, 23.9, 0, 0, 61, sync = false },
        { 10101, 12.4, 22.6, 0, 0, 58, sync = false },
        { 16328, 14.9, 25.8, 0, 0, 100, sync = false },
        { 15708, 26.3, 43.1, 0, 0, 83, sync = false },
        { 15754, 29.5, 44.1, 0, 0, 77, sync = false },
    },
    ["wailing_caverns/kresh"] = { n = 8 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/lady_anacondra"] = {  -- 6 Kaempfe
        { 700, 0, 15.1, 0, 0, 100, sync = false },
        { 5187, 1.6, 15.8, 0, 0, 67, sync = false },
        { 8148, 3.8, 12.3, 0, 0, 83, sync = "instant" },
    },
    ["wailing_caverns/lord_cobrahn"] = {  -- 6 Kaempfe
        { 7965, 7.1, 30.8, 0, 0, 67, sync = "instant", loose = true },
    },
    ["wailing_caverns/lord_pythas"] = {  -- 5 Kaempfe
        { 9532, 0, 1.2, 4.6, 14.8, 100, sync = false, loose = true },
        { 8147, 3.3, 12.2, 0, 0, 60, sync = "instant" },
    },
    ["wailing_caverns/lord_serpentis"] = {  -- 5 Kaempfe
        { 700, 1.2, 29.2, 10.9, 20.7, 80, sync = false, loose = true },
        { 6778, 7.4, 31.6, 8.6, 18.3, 60, sync = false, loose = true },
    },
    ["wailing_caverns/mutanus"] = {  -- 5 Kaempfe
        { 8150, 0.5, 3.7, 0, 0, 100, sync = "instant" },
        { 7967, 6.6, 12.7, 17.1, 19.5, 100, sync = "cast" },
        { 7399, 12.6, 16.1, 0, 0, 100, sync = "instant" },
    },
    ["wailing_caverns/skum"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/verdan"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["zulfarrak/antusul"] = {  -- 48 Kaempfe
        { 11899, 8.7, 24, 29, 44.4, 100, sync = "cast", loose = true },
        { 11894, 8.8, 15.6, 0, 0, 100, sync = false },
        { 8376, 9, 15.9, 13.4, 28, 100, sync = "cast" },
        { 17843, 15.5, 25.1, 20, 37.4, 88, sync = "cast", loose = true },
        { 15659, 15.7, 32.9, 17.1, 33.7, 88, sync = "cast", loose = true },
        { 11895, 33.2, 56.9, 0, 0, 69, sync = "cast", loose = true },
    },
    ["zulfarrak/gahzrilla"] = {  -- 30 Kaempfe
        { 11902, 12.3, 31, 14.8, 24.4, 100, sync = "instant", loose = true },
        { 11836, 12.5, 28.7, 21.7, 35.9, 100, sync = false, loose = true },
    },
    ["zulfarrak/hydromancer_velratha"] = {  -- 35 Kaempfe
        { 12739, 0, 3.4, 0, 0, 100, sync = false },
    },
    ["zulfarrak/nekrum"] = {  -- 23 Kaempfe
        { 8600, 10.6, 19.6, 0, 0, 83, sync = false, loose = true },
    },
    ["zulfarrak/sezzziz"] = {  -- 13 Kaempfe
        { 15537, 0.1, 2.3, 3.7, 13.5, 100, sync = "cast", loose = true },
        { 8362, 9.4, 23.6, 0, 0, 62, sync = "cast" },
        { 8600, 10.1, 20, 0, 0, 69, sync = "cast" },
        { 12039, 10.1, 23.8, 0, 0, 54, sync = "cast" },
    },
    ["zulfarrak/theka"] = {  -- 48 Kaempfe
        { 8600, 9.2, 22, 6.1, 23.9, 100, sync = "cast", loose = true },
    },
    ["zulfarrak/ukorz"] = {  -- 41 Kaempfe
        { 7366, 0.9, 4.6, 0, 0, 100, sync = "instant" },
        { 11837, 8, 18.2, 10.6, 20.1, 100, sync = "instant" },
        { 15623, 8.3, 16.5, 7.8, 18.2, 100, sync = "instant" },
    },
    ["zulfarrak/zumrah"] = {  -- 46 Kaempfe
        { 12739, 0, 4.6, 0, 0, 100, sync = "cast" },
        { 15245, 9.1, 27.9, 0, 0, 78, sync = "cast", loose = true },
        { 11086, 12.9, 25.4, 14.6, 26.3, 87, sync = "instant", loose = true },
        { 12491, 15.9, 30.3, 0, 0, 89, sync = "cast", loose = true },
    },
}
