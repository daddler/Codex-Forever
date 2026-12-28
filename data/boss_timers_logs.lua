--------------------------------------------------
-- WeintCodex :: Zeiten der Bossfaehigkeiten aus dem Live-Spiel, gemessen (1.1.3.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_wcl_timers.py - nicht von Hand
-- aendern. Quelle (fuer Betreuer): Warcraft Logs Forever, oeffentliche
-- Berichte (Stand 28.12.2026), nur Zahlen: Encounter, Zauber, Zeitpunkte.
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
    ["alcaz_island_prison/blazeroar"] = {  -- 30 Kaempfe
        { 18399, 7, 14.3, 10.9, 17.6, 100, sync = false },
        { 1275847, 22, 40.9, 0, 0, 100, sync = false },
        { 1271604, 26.8, 46.6, 23.1, 25.6, 100, sync = "instant" },
        { 9573, 29.3, 47.8, 11, 14.7, 100, sync = false },
        { 3391, 31.8, 50.2, 6.1, 7.4, 100, sync = "instant" },
        { 15716, 48.1, 81.7, 0, 0, 100, sync = "instant", loose = true },
    },
    ["alcaz_island_prison/katerina_the_cleaner"] = { n = 29 },  -- gemessen, keine feste Zeit
    ["alcaz_island_prison/overseer_wrex"] = {  -- 30 Kaempfe
        { 9128, 5.9, 8.3, 0, 0, 100, sync = "instant" },
        { 16856, 13.2, 15.6, 12.2, 15.9, 100, sync = "instant" },
    },
    ["alcaz_island_prison/the_questioner"] = {  -- 30 Kaempfe
        { 12054, 3.8, 5.9, 0, 0, 100, sync = "instant" },
        { 17620, 14.5, 56.4, 0, 0, 100, sync = "instant", loose = true },
    },
    ["alcaz_island_prison/tidemistress_cazass"] = {  -- 30 Kaempfe
        { 8398, 3.6, 5.8, 10.9, 13.4, 100, sync = "cast" },
        { 15532, 10.5, 11.3, 15.7, 16.8, 100, sync = "instant" },
        { 1271375, 13.1, 14.2, 18.2, 19.5, 100, sync = "cast" },
    },
    ["barrow_deeps/amethrax"] = {  -- 28 Kaempfe
        { 1305867, 5.8, 6.1, 0, 0, 100, sync = false },
        { 1304518, 30, 30.4, 60.6, 60.8, 100, sync = false },
        { 1322304, 39.7, 40.2, 0, 0, 100, sync = false },
        { 1305127, 60.3, 60.7, 60.6, 60.8, 100, sync = false },
    },
    ["barrow_deeps/deepscar_matriarch"] = {  -- 26 Kaempfe
        { 1302623, 8.1, 8.8, 9.7, 17.5, 100, sync = false },
        { 1302987, 10.7, 12.1, 8.5, 18.8, 100, sync = false },
        { 1302770, 15.5, 16.1, 0, 0, 100, sync = false },
        { 1302882, 33.8, 43.2, 0, 0, 100, sync = false },
        { 1304936, 43.8, 53.2, 47.2, 51.1, 100, sync = false },
    },
    ["barrow_deeps/dellynar_songwood"] = {  -- 29 Kaempfe
        { 1295752, 19.1, 20.6, 0, 0, 100, sync = false },
        { 1296873, 26.3, 27.8, 0, 0, 100, sync = false },
        { 1296945, 46.2, 54.3, 59, 67.3, 100, sync = false },
    },
    ["barrow_deeps/elder_tangleclaw"] = {  -- 28 Kaempfe
        { 1302131, 4.8, 6.3, 13.3, 15.8, 100, sync = false },
        { 1298801, 13.3, 14.7, 43.7, 47.4, 100, sync = false },
    },
    ["barrow_deeps/khalith_dreadspinner"] = {  -- 30 Kaempfe
        { 1308207, 0, 0.1, 21, 21.1, 100, sync = false },
        { 1292327, 10.1, 11.1, 13.3, 17, 100, sync = false },
        { 1292328, 20.3, 20.9, 25.4, 26.7, 100, sync = false },
    },
    ["barrow_deeps/ravus_and_darlissa"] = {  -- 28 Kaempfe
        { 1292465, 11.1, 14.5, 10.9, 15.1, 100, sync = false },
        { 1292397, 15.5, 16.1, 30.3, 30.8, 100, sync = false },
        { 1293180, 15.8, 19.3, 18.2, 21.9, 100, sync = false },
        { 1292412, 22.1, 22.7, 0, 0, 100, sync = false },
        { 1292375, 25.3, 25.8, 40, 40.2, 100, sync = false },
    },
    ["barrow_deeps/sonya_darkhallow"] = {  -- 30 Kaempfe
        { 1292753, 15.5, 15.8, 0, 0, 100, sync = false },
        { 1292387, 16.7, 17.1, 0, 0, 100, sync = false },
        { 1292396, 20.8, 21.2, 0, 0, 100, sync = false },
        { 1292989, 33.8, 42.6, 52.3, 65.7, 100, sync = false },
        { 1305053, 41.1, 49.9, 0, 0, 100, sync = false },
    },
    ["barrow_deeps/umbrinoth"] = {  -- 30 Kaempfe
        { 1295903, 10.4, 11.1, 18.2, 25.4, 100, sync = false },
        { 1295687, 11.9, 12.6, 18.2, 25.4, 100, sync = false },
        { 1295704, 15.4, 16, 40, 46.2, 100, sync = false },
        { 1295719, 30.1, 31.6, 31.5, 31.7, 100, sync = false },
        { 1295984, 75.1, 87.7, 0, 0, 100, sync = false },
    },
    ["barrow_deeps/well_of_sorrow"] = {  -- 29 Kaempfe
        { 1311134, 10.5, 11, 30.3, 30.5, 100, sync = false },
        { 1293599, 15.8, 20.5, 16.4, 20.7, 100, sync = false },
        { 1293569, 21.5, 25.3, 24.3, 31.8, 100, sync = false },
    },
    ["blackfathom_deeps/akumai"] = {  -- 19 Kaempfe
        { 3815, 4.8, 15, 24.5, 48.2, 79, sync = "cast", loose = true },
        { 3490, 12, 24.3, 11, 28.5, 89, sync = "instant", loose = true },
    },
    ["blackfathom_deeps/baron_aquanis"] = {  -- 6 Kaempfe
        { 15531, 6.3, 19.8, 0, 0, 83, sync = "instant" },
    },
    ["blackfathom_deeps/gelihast"] = {  -- 16 Kaempfe
        { 6533, 3.5, 9.1, 6.3, 20.4, 100, sync = "instant", loose = true },
    },
    ["blackfathom_deeps/ghamoora"] = {  -- 18 Kaempfe
        { 5568, 1, 10.1, 6.8, 18.8, 100, sync = "instant" },
    },
    ["blackfathom_deeps/lady_sarevess"] = { n = 13 },  -- gemessen, keine feste Zeit
    ["blackfathom_deeps/old_serrakis"] = { n = 12 },  -- gemessen, keine feste Zeit
    ["blackfathom_deeps/twilight_lord_kelris"] = {  -- 19 Kaempfe
        { 8399, 6.1, 14.8, 25.8, 30.4, 84, sync = "cast" },
    },
    ["blackmaw_hold/blackmaw_behemoth"] = {  -- 30 Kaempfe
        { 1245119, 10.6, 11, 15.8, 19.5, 100, sync = "cast", loose = true },
        { 1245164, 13.1, 15.8, 11, 19.4, 100, sync = "instant" },
        { 1245095, 15.6, 37.5, 0, 0, 100, sync = "cast", loose = true },
        { 1244484, 20.5, 26.7, 26, 30.4, 100, sync = "instant" },
        { 1245154, 25.4, 47.8, 15.8, 20.1, 100, sync = "cast", loose = true },
    },
    ["blackmaw_hold/bonesnout_the_unbroken"] = {  -- 30 Kaempfe
        { 5568, 6.3, 13.6, 6.1, 9.7, 100, sync = "instant" },
        { 1244416, 8.7, 12.2, 15.8, 20.7, 100, sync = "cast" },
    },
    ["blackmaw_hold/elder_shaman_bloodmane"] = {  -- 30 Kaempfe
        { 1245338, 0, 0, 0, 0, 100, sync = "cast" },
        { 1245324, 11.5, 14.5, 12.8, 15.6, 100, sync = "cast" },
        { 1245883, 15.4, 18, 0, 0, 100, sync = "cast" },
    },
    ["blackmaw_hold/impaan_the_imprisoner"] = {  -- 30 Kaempfe
        { 1243312, 12.4, 25.5, 0, 0, 100, sync = false },
    },
    ["blackmaw_hold/moontouched_wanderer"] = {  -- 28 Kaempfe
        { 8599, 8.9, 32, 0, 0, 100, sync = false, loose = true },
    },
    ["blackmaw_hold/unbound_spirit"] = {  -- 30 Kaempfe
        { 1248008, 16.1, 46.8, 15.7, 15.9, 100, sync = "instant", loose = true },
    },
    ["blackmaw_hold/varrox_bleakhoof"] = {  -- 30 Kaempfe
        { 1246362, 10.5, 11.2, 0, 0, 100, sync = "cast" },
        { 1246456, 13, 13.6, 0, 0, 100, sync = "cast" },
        { 1247087, 21, 22.1, 0, 0, 84, sync = "cast" },
        { 9081, 22.9, 25.6, 0, 0, 83, sync = "cast" },
    },
    ["blackmaw_hold/withermaw"] = {  -- 30 Kaempfe
        { 1242907, 3.6, 5.2, 7.2, 8.6, 100, sync = false },
        { 1242884, 9.4, 12.3, 0, 0, 100, sync = false },
    },
    ["blackrock_depths/ambassador_flamelash"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/baelgar"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/dagran_thaurissan"] = {  -- 30 Kaempfe
        { 15587, 4.5, 13.3, 6, 13.3, 100, sync = "cast" },
        { 15636, 10.8, 18.3, 17, 26.3, 100, sync = false },
        { 15586, 15.4, 43.5, 9.7, 15.9, 67, sync = "cast", loose = true },
        { 8362, 15.7, 40.1, 10.1, 26.3, 67, sync = "cast", loose = true },
    },
    ["blackrock_depths/fineous_darkvire"] = {  -- 30 Kaempfe
        { 8258, 2.3, 14.8, 0, 0, 100, sync = "instant" },
        { 11978, 6.2, 18.6, 7.2, 19.2, 100, sync = "instant" },
        { 13953, 8.9, 18.6, 7.7, 27.9, 86, sync = "instant", loose = true },
        { 15346, 13.6, 25.1, 13.6, 27.2, 82, sync = "instant" },
        { 15493, 13.8, 29.5, 5.6, 14.6, 100, sync = "cast" },
    },
    ["blackrock_depths/general_angerforge"] = {  -- 30 Kaempfe
        { 15572, 5.9, 12.4, 4.4, 10.3, 100, sync = "instant" },
    },
    ["blackrock_depths/golem_lord_argelmach"] = {  -- 30 Kaempfe
        { 15305, 5.2, 19.7, 9.7, 20.7, 100, sync = "cast" },
        { 15605, 8.5, 20.2, 8.4, 13.4, 100, sync = "instant" },
        { 15507, 13.2, 33.8, 11.9, 19.1, 100, sync = "instant", loose = true },
    },
    ["blackrock_depths/high_interrogator_gerstahn"] = {  -- 30 Kaempfe
        { 14032, 4, 12.9, 4.8, 13.5, 83, sync = "instant" },
        { 14033, 8.2, 13.5, 11.4, 20.2, 73, sync = "cast" },
        { 12040, 9.5, 17, 11.9, 18.7, 50, sync = "instant" },
        { 13704, 14.6, 22.6, 17.4, 20.1, 57, sync = "instant" },
    },
    ["blackrock_depths/houndmaster_grebmar"] = {  -- 30 Kaempfe
        { 13730, 5.8, 13.6, 15.3, 32.8, 100, sync = "instant", loose = true },
        { 21049, 5.9, 12, 4.8, 11.9, 73, sync = "instant" },
        { 15615, 9.6, 16.8, 7.8, 13.3, 60, sync = "instant" },
    },
    ["blackrock_depths/hurley_blackbreath"] = {  -- 30 Kaempfe
        { 9573, 6.3, 11.2, 11, 19.5, 100, sync = "cast" },
        { 14872, 7.1, 14.1, 0, 0, 100, sync = "instant" },
    },
    ["blackrock_depths/lord_incendius"] = {  -- 30 Kaempfe
        { 13900, 0, 3.9, 4.8, 16.6, 100, sync = "cast", loose = true },
        { 13899, 5, 18.4, 13.4, 19.6, 80, sync = "cast" },
        { 26977, 5.2, 16.5, 10.9, 27.5, 80, sync = "instant", loose = true },
        { 14099, 9.7, 19, 0, 0, 67, sync = "instant" },
    },
    ["blackrock_depths/lord_roccor"] = {  -- 30 Kaempfe
        { 13729, 4.7, 16.6, 5.6, 14.6, 80, sync = "instant" },
        { 6524, 6.2, 12.8, 0, 0, 80, sync = "instant" },
        { 13728, 6.3, 18.4, 8.5, 12.6, 77, sync = "instant" },
    },
    ["blackrock_depths/magmus"] = {  -- 30 Kaempfe
        { 15668, 4.6, 8.7, 6.1, 13.4, 100, sync = "cast" },
        { 15593, 11.3, 25.1, 20.1, 28.4, 77, sync = "instant" },
    },
    ["blackrock_depths/panzor"] = { n = 19 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/phalanx"] = {  -- 30 Kaempfe
        { 14099, 7.2, 22.6, 9.7, 13.3, 83, sync = "instant" },
        { 15588, 8.3, 20.3, 7.3, 19.6, 73, sync = "instant" },
        { 15285, 9.5, 22.6, 8.5, 15, 73, sync = "instant" },
    },
    ["blackrock_depths/plugger_spazzring"] = {  -- 30 Kaempfe
        { 12739, 0, 3.5, 3.7, 12.2, 100, sync = "cast", loose = true },
        { 12742, 7.2, 20.6, 8.1, 17.1, 87, sync = "cast", loose = true },
    },
    ["blackrock_depths/pyromancer_loregrain"] = {  -- 30 Kaempfe
        { 15095, 0, 7, 0, 0, 100, sync = "cast" },
        { 15038, 3.8, 13.7, 7.5, 13.8, 100, sync = "instant" },
        { 15616, 6.1, 21, 0, 0, 67, sync = "instant" },
    },
    ["blackrock_depths/ribbly_screwspigot"] = {  -- 30 Kaempfe
        { 12540, 4.7, 11.3, 6, 11.3, 69, sync = "instant", loose = true },
        { 9080, 5.7, 18.3, 0, 0, 76, sync = "instant" },
    },
    ["blackrock_depths/ring_of_law"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/the_seven"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["blackrock_depths/warder_stilgiss"] = {  -- 30 Kaempfe
        { 15042, 4.8, 10.9, 7.3, 11, 100, sync = "instant", loose = true },
        { 12674, 14.5, 54.1, 15.2, 23, 83, sync = "instant", loose = true },
        { 8599, 15.3, 22, 0, 0, 100, sync = "instant" },
    },
    ["blackrock_depths/watchman_doomgrip"] = {  -- 30 Kaempfe
        { 11971, 6.1, 12.7, 6.6, 16.5, 100, sync = "instant" },
        { 15504, 16.2, 33.7, 0, 0, 86, sync = "instant" },
    },
    ["city_of_dalaran/arcane_anomaly"] = {  -- 29 Kaempfe
        { 1240682, 6, 11.6, 12.1, 17, 100, sync = "cast" },
        { 1241501, 9.9, 13.3, 18.3, 20.4, 100, sync = "cast" },
    },
    ["city_of_dalaran/arcanic_enigma"] = {  -- 26 Kaempfe
        { 8988, 5, 6.1, 36.6, 37.5, 100, sync = "cast" },
        { 1240869, 10.3, 11.1, 16.9, 18, 100, sync = "cast" },
        { 1304455, 10.5, 11.1, 15.7, 16.1, 100, sync = "instant" },
    },
    ["city_of_dalaran/atrexis"] = {  -- 30 Kaempfe
        { 1303266, 3.6, 6.4, 15.7, 16.1, 100, sync = false },
        { 1303264, 10.4, 11.4, 11.2, 14.6, 100, sync = false },
        { 6713, 15.9, 17.9, 20.6, 23.2, 100, sync = false },
    },
    ["city_of_dalaran/fel_ancient"] = {  -- 28 Kaempfe
        { 1240688, 5.2, 6.1, 15.7, 15.9, 100, sync = false },
        { 1240687, 6.9, 10.2, 10.4, 11.8, 100, sync = false },
        { 1240692, 15.5, 16, 25.4, 25.7, 100, sync = false },
    },
    ["city_of_dalaran/lyn_the_ignored"] = {  -- 14 Kaempfe
        { 17228, 5.8, 6.1, 10.8, 11.5, 100, sync = "instant" },
        { 1304473, 7.3, 14.9, 0, 0, 100, sync = "cast" },
        { 1303266, 10.8, 11, 20.5, 21.9, 100, sync = "instant" },
    },
    ["city_of_dalaran/mana_devourer"] = {  -- 28 Kaempfe
        { 1240738, 5.1, 6.1, 10.9, 17, 100, sync = "instant" },
        { 1240750, 20.3, 20.9, 17.1, 18.2, 100, sync = "cast" },
    },
    ["city_of_dalaran/shade_of_the_archmage"] = {  -- 26 Kaempfe
        { 1304398, 6.7, 14.5, 10.9, 18.5, 100, sync = "instant" },
        { 1241515, 10.6, 12.1, 23, 24.4, 100, sync = false },
        { 1303350, 20.6, 22, 30.9, 34.2, 100, sync = "instant" },
        { 1303598, 42.3, 46.4, 0, 0, 88, sync = false },
        { 1303599, 44.7, 48.7, 0, 0, 100, sync = "instant" },
    },
    ["city_of_dalaran/unstable_sentinel"] = {  -- 27 Kaempfe
        { 16169, 5.9, 8.7, 11.2, 15.4, 100, sync = "instant" },
        { 1241329, 10.1, 11.8, 15.5, 29.5, 100, sync = "cast" },
    },
    ["dire_maul/alzzin"] = {  -- 30 Kaempfe
        { 22662, 1.6, 31.9, 0, 0, 100, sync = "cast", loose = true },
        { 22661, 3.6, 31.6, 0, 0, 100, sync = "cast", loose = true },
        { 22128, 5.5, 36.8, 0, 0, 53, sync = false, loose = true },
        { 22688, 13, 40.6, 25.2, 48.7, 67, sync = false, loose = true },
        { 22660, 13.2, 49, 24.2, 40, 100, sync = false, loose = true },
        { 19319, 16.5, 54.4, 0, 0, 83, sync = false, loose = true },
    },
    ["dire_maul/captain_kromcrush"] = {  -- 30 Kaempfe
        { 22859, 7.3, 21.8, 7.2, 15.9, 100, sync = "instant" },
        { 19134, 9.8, 22, 24.3, 29.9, 100, sync = "instant" },
        { 22860, 14.5, 28.8, 0, 0, 100, sync = "instant" },
        { 22857, 19.3, 38.1, 0, 0, 100, sync = "instant" },
    },
    ["dire_maul/guard_fengus"] = {  -- 30 Kaempfe
        { 15749, 0, 6.6, 12.1, 24.2, 100, sync = "instant", loose = true },
        { 11972, 8.9, 22, 7.2, 17.6, 83, sync = "instant" },
        { 15580, 10.1, 19.2, 7, 19, 87, sync = "instant", loose = true },
        { 10101, 13.3, 23, 0, 0, 80, sync = "instant" },
        { 8269, 13.6, 24.2, 0, 0, 100, sync = "instant" },
    },
    ["dire_maul/guard_moldar"] = {  -- 30 Kaempfe
        { 15749, 0, 7, 13.4, 25.9, 100, sync = "instant" },
        { 15580, 8.5, 15.5, 7.8, 18.6, 100, sync = "instant", loose = true },
        { 11972, 8.7, 19.4, 6.1, 14.8, 80, sync = "instant" },
        { 8269, 12.1, 22, 0, 0, 100, sync = "instant" },
        { 10101, 13.2, 24.2, 0, 0, 80, sync = "instant" },
    },
    ["dire_maul/guard_slipkik"] = {  -- 30 Kaempfe
        { 15749, 0, 11.2, 15.4, 25.7, 100, sync = "instant" },
        { 11972, 6.8, 21.6, 12.4, 25.2, 77, sync = "instant" },
        { 15580, 8.6, 18, 7.6, 21.2, 100, sync = "instant" },
        { 10101, 13.3, 21.6, 0, 0, 70, sync = "instant" },
        { 8269, 13.3, 35.2, 0, 0, 100, sync = "instant", loose = true },
    },
    ["dire_maul/hydrospawn"] = {  -- 30 Kaempfe
        { 22419, 8.2, 16.7, 13.3, 21.1, 100, sync = false },
        { 22421, 8.3, 14.7, 7.3, 25.1, 100, sync = "cast", loose = true },
        { 22714, 14.5, 32.5, 0, 0, 100, sync = false },
    },
    ["dire_maul/illyanna_ravenoak"] = {  -- 30 Kaempfe
        { 22914, 10.8, 21, 12.2, 27.8, 100, sync = false, loose = true },
        { 22910, 11.2, 39.7, 0, 0, 77, sync = "instant", loose = true },
        { 22908, 15.7, 30, 0, 0, 70, sync = false },
    },
    ["dire_maul/immolthar"] = {  -- 30 Kaempfe
        { 22950, 0.5, 18.5, 8.4, 20.8, 100, sync = "instant" },
        { 8269, 0.7, 26.5, 0, 0, 57, sync = "instant", loose = true },
        { 5568, 1.5, 11.3, 4.8, 14.6, 100, sync = "instant", loose = true },
        { 22899, 3, 13.6, 8.4, 17, 100, sync = "instant" },
        { 16128, 3.3, 15.3, 9, 18.2, 100, sync = "instant" },
    },
    ["dire_maul/king_gordok"] = {  -- 30 Kaempfe
        { 15572, 4.9, 35, 6, 14.7, 57, sync = false, loose = true },
        { 22886, 11.6, 24.3, 0, 0, 100, sync = false },
    },
    ["dire_maul/lethtendris"] = {  -- 30 Kaempfe
        { 12742, 0, 23.8, 0, 0, 100, sync = "cast", loose = true },
        { 22709, 0.4, 26.7, 12.3, 30.3, 83, sync = "cast", loose = true },
        { 17228, 5.5, 29.5, 12.3, 31.3, 53, sync = "instant", loose = true },
        { 16247, 8.4, 28.8, 0, 0, 73, sync = "cast", loose = true },
        { 22710, 9.7, 20.4, 0, 0, 70, sync = "cast" },
        { 13338, 9.7, 41, 0, 0, 50, sync = "instant", loose = true },
    },
    ["dire_maul/lord_helnurath"] = {  -- 6 Kaempfe
        { 18670, 8.9, 14.9, 12.1, 20.6, 100, sync = "instant" },
        { 17146, 9.5, 12.4, 8, 12.6, 100, sync = "instant" },
        { 23224, 11.7, 18.4, 0, 0, 100, sync = "cast" },
    },
    ["dire_maul/magister_kalendris"] = {  -- 30 Kaempfe
        { 17287, 0, 11, 0, 0, 100, sync = "cast" },
        { 17146, 0, 8.8, 9.1, 25.5, 80, sync = "instant", loose = true },
        { 7645, 2.4, 13.5, 0, 0, 100, sync = "cast" },
        { 22917, 14.9, 29.9, 0, 0, 100, sync = "instant" },
        { 22919, 15, 29.4, 0, 0, 50, sync = "instant" },
    },
    ["dire_maul/prince_tortheldrin"] = {  -- 30 Kaempfe
        { 22995, 0, 0.2, 0, 0, 80, sync = "instant" },
        { 3391, 3.7, 12.4, 3.6, 12.1, 100, sync = "instant", loose = true },
        { 22920, 6.8, 22.4, 8.5, 15.9, 87, sync = "instant" },
        { 20537, 7.7, 24.4, 0, 0, 83, sync = "instant" },
        { 15589, 8.5, 23.5, 7.9, 18.1, 100, sync = "instant" },
        { 1270782, 22.8, 42.3, 0, 0, 100, sync = "instant" },
    },
    ["dire_maul/stomper_kreeg"] = {  -- 30 Kaempfe
        { 15577, 7.3, 21.8, 13.2, 18.4, 100, sync = "instant" },
        { 16740, 9.4, 20.5, 17.5, 24.3, 100, sync = "instant" },
        { 22833, 10.3, 22.3, 18.8, 24.5, 100, sync = "instant" },
        { 8269, 12.8, 25.9, 0, 0, 100, sync = "instant" },
    },
    ["dire_maul/tendris_warpwood"] = {  -- 30 Kaempfe
        { 5568, 6.2, 14.1, 7.3, 15.8, 100, sync = "instant" },
        { 22916, 7.6, 23, 17.9, 26.7, 83, sync = "instant" },
        { 22924, 13.3, 26.2, 0, 0, 83, sync = "cast" },
    },
    ["dire_maul/tsuzee"] = {  -- 10 Kaempfe
        { 12540, 3.6, 15, 18.1, 19.4, 100, sync = "instant" },
        { 15581, 5.4, 12, 14.7, 16.1, 100, sync = "instant" },
        { 21060, 7.8, 17.5, 0, 0, 60, sync = "instant" },
    },
    ["dire_maul/zevrim_thornhoof"] = {  -- 30 Kaempfe
        { 22478, 4.8, 12.5, 13.3, 25.5, 100, sync = "cast" },
        { 22651, 7.2, 19.5, 0, 0, 100, sync = "cast" },
    },
    ["drowned_city/captain_dreadrise"] = {  -- 27 Kaempfe
        { 1282842, 9.1, 13.5, 24.3, 26.7, 100, sync = "cast" },
        { 1282860, 10.9, 15.9, 12.1, 14.9, 100, sync = "cast" },
    },
    ["drowned_city/minloth"] = {  -- 26 Kaempfe
        { 1283250, 3.3, 4, 9.7, 11, 100, sync = "cast" },
        { 1283295, 12.6, 26.1, 0, 0, 100, sync = "cast" },
        { 1283233, 16.6, 18.3, 0, 0, 65, sync = "instant" },
        { 1283313, 24.1, 36.8, 15.7, 15.8, 100, sync = "instant" },
        { 1313471, 25.2, 38.4, 16.6, 17.4, 100, sync = "cast" },
        { 1283327, 37.3, 46.1, 12.8, 15.2, 100, sync = "instant" },
    },
    ["drowned_city/primeval_elemental"] = {  -- 14 Kaempfe
        { 1290980, 10.8, 14.7, 0, 0, 100, sync = "instant" },
    },
    ["drowned_city/umbra"] = {  -- 3 Kaempfe
        { 1283423, 6.5, 8.5, 0, 0, 100, sync = "instant" },
    },
    ["drowned_city/vartaka"] = {  -- 24 Kaempfe
        { 15284, 2.2, 6.5, 7.2, 9.5, 100, sync = false },
        { 1282615, 15.8, 20.6, 16.1, 19.5, 100, sync = "cast" },
    },
    ["drowned_city/zulalai"] = {  -- 29 Kaempfe
        { 1282504, 6, 9.5, 18.2, 21.8, 100, sync = "cast" },
        { 1282511, 12.1, 22.6, 0, 0, 100, sync = "cast" },
        { 1282519, 12.1, 15.3, 10.9, 15.7, 100, sync = "instant" },
    },
    ["excavation_site/relic_guardian"] = {  -- 30 Kaempfe
        { 8374, 2, 5.7, 6, 16.5, 100, sync = "instant" },
        { 10101, 9.9, 25.9, 25.1, 47.5, 100, sync = "instant", loose = true },
        { 8078, 12.5, 21.1, 16.7, 25.6, 100, sync = "instant" },
        { 11876, 21.4, 38.2, 0, 0, 68, sync = "instant" },
    },
    ["excavation_site/saltspine"] = {  -- 28 Kaempfe
        { 3604, 5, 14.8, 21.7, 32.1, 100, sync = "instant" },
        { 1316382, 6.1, 14.9, 17.2, 27.8, 100, sync = "instant" },
    },
    ["excavation_site/shadetooth"] = {  -- 30 Kaempfe
        { 13445, 6, 20.2, 14.5, 22.5, 100, sync = "instant" },
        { 14100, 9.9, 20.8, 20.8, 26.9, 100, sync = "instant" },
        { 1284435, 15.2, 46.5, 0, 0, 100, sync = "instant", loose = true },
    },
    ["gnomeregan/crowd_pummeler"] = {  -- 30 Kaempfe
        { 10887, 7.9, 22.7, 0, 0, 63, sync = "instant" },
        { 8374, 8, 20.1, 8.3, 16.6, 73, sync = "instant" },
        { 5568, 8.3, 22.2, 0, 0, 63, sync = "instant" },
    },
    ["gnomeregan/dark_iron_ambassador"] = {  -- 3 Kaempfe
        { 9053, 2.8, 7.7, 3.7, 9.6, 100, sync = "cast" },
        { 10870, 2.8, 11.3, 0, 0, 100, sync = "instant" },
        { 184, 7.6, 24.8, 0, 0, 100, sync = "cast" },
    },
    ["gnomeregan/electrocutioner"] = {  -- 24 Kaempfe
        { 11082, 9.2, 18.1, 0, 0, 79, sync = "cast" },
        { 11085, 20.3, 29.4, 0, 0, 54, sync = "cast" },
    },
    ["gnomeregan/grubbis"] = { n = 17 },  -- gemessen, keine feste Zeit
    ["gnomeregan/thermaplugg"] = {  -- 25 Kaempfe
        { 10101, 11.5, 17.2, 0, 0, 68, sync = false },
        { 11130, 26.4, 51.8, 0, 0, 100, sync = false, loose = true },
    },
    ["gnomeregan/viscous_fallout"] = { n = 23 },  -- gemessen, keine feste Zeit
    ["hall_of_thanes/durgen_dirgehammer"] = {  -- 21 Kaempfe
        { 19134, 3.7, 42.4, 0, 0, 100, sync = "instant", loose = true },
        { 11977, 4.7, 9.1, 18.2, 22, 80, sync = "instant" },
        { 25710, 8.5, 12.1, 7.8, 10.1, 100, sync = "instant" },
    },
    ["hall_of_thanes/faldrim_anvilmar"] = {  -- 26 Kaempfe
        { 13860, 5.9, 8.6, 0, 0, 89, sync = "cast" },
        { 1292602, 7.3, 18.7, 0, 0, 82, sync = "instant" },
    },
    ["hall_of_thanes/magmatus"] = {  -- 21 Kaempfe
        { 11970, 4.2, 8.2, 7.3, 11, 100, sync = "instant" },
        { 1293228, 8.5, 11.9, 11.5, 22.4, 100, sync = "cast" },
    },
    ["hall_of_thanes/plunder"] = {  -- 22 Kaempfe
        { 11130, 6.3, 9.5, 15.1, 18.3, 76, sync = "instant" },
        { 22911, 8.7, 14.1, 21.3, 25.4, 81, sync = "instant" },
        { 21055, 9.6, 15.2, 0, 0, 88, sync = "instant" },
    },
    ["hyjal_summit/anara_chillwind"] = {  -- 28 Kaempfe
        { 1270650, 8.1, 8.5, 31.5, 32.8, 100, sync = false },
        { 1271351, 12, 13.1, 21.8, 24.3, 100, sync = false },
        { 1286114, 18.1, 19.1, 18.2, 18.3, 100, sync = false },
        { 1271632, 60.5, 61.6, 0, 0, 100, sync = false },
        { 1288388, 64.2, 65.2, 0, 0, 100, sync = false },
        { 1271352, 81.1, 82.2, 31.5, 31.6, 100, sync = false },
        { 1270651, 90.9, 92, 31.5, 31.7, 100, sync = false },
    },
    ["hyjal_summit/ancient_of_decay"] = {  -- 29 Kaempfe
        { 1258277, 7, 10.1, 11.4, 19.5, 100, sync = false },
        { 1258747, 9.7, 14.2, 8.9, 22.7, 100, sync = false },
        { 1258572, 15.3, 15.9, 16.9, 20.8, 100, sync = false },
    },
    ["hyjal_summit/bandalar"] = {  -- 28 Kaempfe
        { 1250494, 10.8, 15.1, 18.2, 21.8, 100, sync = false },
        { 1250316, 20.2, 20.8, 60.4, 60.8, 100, sync = false },
        { 1250381, 45.7, 46.1, 60.6, 60.8, 100, sync = false },
        { 1250387, 49.3, 49.7, 60.6, 60.8, 100, sync = false },
    },
    ["hyjal_summit/council_of_thorns"] = {  -- 29 Kaempfe
        { 1280669, 3.2, 3.7, 6, 7.3, 100, sync = false },
        { 1280468, 6, 7.6, 15.7, 18.2, 100, sync = false },
        { 1335345, 7.8, 26, 0, 0, 100, sync = false },
        { 1280564, 10.9, 12.2, 15.8, 23.1, 100, sync = false },
        { 1280472, 15.6, 17.3, 0, 0, 100, sync = false },
        { 1280634, 20.2, 20.7, 20.6, 23.1, 100, sync = false },
        { 1289129, 30.2, 31.1, 33.9, 48.6, 100, sync = false },
        { 1289144, 39.9, 41.2, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/elder_minderel"] = { n = 29 },  -- gemessen, keine feste Zeit
    ["hyjal_summit/gharalis_the_abyssal"] = {  -- 29 Kaempfe
        { 1263726, 8.1, 8.8, 0, 0, 100, sync = false },
        { 1263086, 11.9, 12.5, 0, 0, 100, sync = false },
        { 1298627, 14.2, 14.9, 0, 0, 100, sync = false },
        { 1263129, 20.4, 20.9, 0, 0, 100, sync = false },
        { 1287664, 79.7, 91.7, 0, 0, 62, sync = false },
    },
    ["hyjal_summit/kathris_the_haunted"] = {  -- 28 Kaempfe
        { 1269404, 4.6, 6.7, 0, 0, 100, sync = false },
        { 1269546, 6.2, 8, 0, 0, 100, sync = false },
        { 1289435, 15.5, 15.9, 0, 0, 100, sync = false },
        { 1269872, 20.4, 20.7, 0, 0, 100, sync = false },
        { 1270498, 30.1, 33.1, 36.4, 37.7, 100, sync = false },
    },
    ["hyjal_summit/nythus_the_dreambound"] = {  -- 30 Kaempfe
        { 1296416, 8.6, 10.7, 14.5, 20.6, 100, sync = false },
        { 1270262, 10.6, 12.7, 14.5, 20.6, 100, sync = false },
        { 1315237, 12.9, 14.6, 16.9, 20, 100, sync = false },
        { 1270643, 49.3, 53, 0, 0, 100, sync = false },
        { 1270648, 84.4, 88.1, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/old_gloomlurker"] = {  -- 29 Kaempfe
        { 1271848, 15.8, 19.7, 16, 20.6, 100, sync = false },
        { 1315307, 30.3, 30.4, 43.6, 43.8, 100, sync = false },
        { 1306438, 35.2, 35.6, 35.2, 35.3, 100, sync = false },
    },
    ["hyjal_summit/sylvesteris_dusksong"] = {  -- 29 Kaempfe
        { 1272804, 0, 0, 0, 0, 100, sync = false },
        { 1272758, 8.7, 11.9, 0, 0, 100, sync = false },
        { 1272771, 11.7, 15.4, 0, 0, 100, sync = false },
        { 1272794, 29.3, 39.8, 0, 0, 100, sync = false },
        { 1272982, 41, 52.4, 9.7, 12.2, 100, sync = false },
        { 1272959, 41.8, 53.1, 14.6, 17, 100, sync = false },
        { 1272962, 42.1, 53.3, 14.5, 17.6, 100, sync = false },
        { 1272973, 42.4, 53.1, 31.4, 35.2, 100, sync = false },
    },
    ["hyjal_summit/the_wild_king"] = {  -- 29 Kaempfe
        { 1269045, 22.8, 30.7, 0, 0, 100, sync = false },
    },
    ["hyjal_summit/time_lost_battalion"] = {  -- 30 Kaempfe
        { 1290793, 6.1, 17.1, 0, 0, 100, sync = false },
        { 1290729, 10.9, 19.4, 0, 0, 100, sync = false },
        { 1291019, 30.1, 34.1, 0, 0, 77, sync = false },
    },
    ["hyjal_summit/tracker_stillwind"] = {  -- 30 Kaempfe
        { 1293958, 10.6, 11.1, 0, 0, 100, sync = false },
        { 1288961, 11.8, 12.3, 0, 0, 100, sync = false },
        { 1287976, 15.8, 16.2, 0, 0, 100, sync = false },
        { 1294274, 45.5, 46.2, 91.8, 92.3, 100, sync = false },
        { 1288850, 52.1, 55.8, 17, 20.7, 100, sync = false },
        { 1285990, 56.1, 57.1, 29, 29.2, 100, sync = false },
        { 1288908, 61.5, 61.9, 20.7, 27.9, 100, sync = false },
        { 1294270, 91.2, 92.3, 0, 0, 100, sync = false },
    },
    ["kroldok_stronghold/bossman_toof"] = {  -- 30 Kaempfe
        { 16856, 3.7, 7.9, 9.7, 14.6, 100, sync = "instant" },
        { 16244, 6.4, 12.6, 0, 0, 100, sync = "instant" },
        { 15548, 10.1, 16.3, 0, 0, 100, sync = "instant" },
    },
    ["kroldok_stronghold/nargurk"] = {  -- 29 Kaempfe
        { 1280356, 4.4, 8.3, 17, 30.4, 100, sync = "cast" },
        { 1280259, 11.6, 14.8, 28.7, 32.8, 100, sync = "instant" },
    },
    ["kroldok_stronghold/overlord_mugg"] = {  -- 30 Kaempfe
        { 1282393, 18.2, 44.1, 0, 0, 100, sync = false, loose = true },
        { 1282394, 29.1, 66.8, 0, 0, 100, sync = false, loose = true },
    },
    ["kroldok_stronghold/slavecrusher_grox"] = {  -- 30 Kaempfe
        { 1280085, 3.8, 8.4, 15.7, 18.3, 100, sync = "instant" },
        { 11428, 4, 7.4, 14.6, 18.2, 100, sync = "instant" },
        { 21049, 12.1, 22.6, 0, 0, 100, sync = "instant" },
    },
    ["kroldok_stronghold/twilight_commander_zarmok"] = {  -- 30 Kaempfe
        { 12057, 7, 11.1, 6.7, 9.7, 100, sync = "instant" },
        { 1296130, 7, 9.7, 10.9, 13.7, 100, sync = "instant" },
        { 1280011, 7.3, 9.9, 10.7, 13.8, 100, sync = "instant" },
        { 8599, 13.7, 23.9, 0, 0, 100, sync = "instant" },
    },
    ["kroldok_stronghold/war_handler_ashka"] = {  -- 30 Kaempfe
        { 9128, 0, 1.2, 0, 0, 100, sync = "instant" },
        { 12057, 5, 8.3, 7, 11.4, 100, sync = "instant" },
        { 1282076, 9.2, 12.2, 24.1, 26.7, 100, sync = "instant" },
    },
    ["lower_blackrock_spire/gizrul"] = {  -- 30 Kaempfe
        { 16128, 9.5, 19.5, 13.4, 21.9, 100, sync = "instant" },
        { 8269, 30.4, 34.8, 0, 0, 81, sync = "instant" },
    },
    ["lower_blackrock_spire/halycon"] = {  -- 30 Kaempfe
        { 3391, 2.4, 15.9, 7, 16.9, 100, sync = "instant" },
        { 13738, 7.9, 19.4, 7.3, 14.6, 100, sync = "instant" },
    },
    ["lower_blackrock_spire/highlord_omokk"] = {  -- 30 Kaempfe
        { 10101, 9, 20.6, 12.1, 18.3, 100, sync = "instant" },
        { 8269, 15.4, 41.4, 0, 0, 100, sync = "instant", loose = true },
    },
    ["lower_blackrock_spire/mor_grayhoof"] = { n = 7 },  -- gemessen, keine feste Zeit
    ["lower_blackrock_spire/mother_smolderweb"] = {  -- 30 Kaempfe
        { 16104, 7.8, 17.8, 7.3, 15.7, 83, sync = "instant" },
        { 16468, 14.8, 24.1, 23.5, 34, 73, sync = "instant" },
        { 16103, 21, 51.4, 0, 0, 100, sync = "instant", loose = true },
    },
    ["lower_blackrock_spire/overlord_wyrmthalak"] = {  -- 30 Kaempfe
        { 16244, 7.4, 19.7, 19.3, 29.4, 100, sync = "instant", loose = true },
        { 15663, 8.6, 20.6, 8.9, 18, 100, sync = "instant" },
        { 12887, 11.3, 24.8, 13.6, 20.6, 100, sync = "instant" },
    },
    ["lower_blackrock_spire/quartermaster_zigris"] = {  -- 30 Kaempfe
        { 15609, 7.7, 20.9, 14.2, 25.9, 100, sync = false },
        { 16497, 8.7, 23.6, 0, 0, 100, sync = false },
        { 15504, 19.4, 53.6, 0, 0, 83, sync = "instant", loose = true },
    },
    ["lower_blackrock_spire/shadow_hunter_voshgajin"] = {  -- 30 Kaempfe
        { 16097, 8.3, 13.5, 17, 24.2, 100, sync = "instant" },
        { 16098, 8.9, 31.6, 0, 0, 100, sync = "cast", loose = true },
    },
    ["lower_blackrock_spire/urok_doomhowl"] = {  -- 30 Kaempfe
        { 16509, 7.2, 25.5, 8.2, 31.8, 73, sync = "instant", loose = true },
        { 15580, 9, 23.4, 8.5, 15.9, 100, sync = "instant" },
        { 16508, 12.7, 26.8, 0, 0, 62, sync = "instant" },
    },
    ["lower_blackrock_spire/war_master_voone"] = {  -- 30 Kaempfe
        { 3391, 4.7, 11.2, 4.4, 8.5, 100, sync = "instant", loose = true },
        { 16075, 9.9, 20.6, 4.4, 9.8, 100, sync = "cast" },
        { 10966, 31, 45.1, 0, 0, 58, sync = "instant" },
        { 15618, 31.3, 44.5, 0, 0, 67, sync = "instant" },
    },
    ["maraudon/celebras"] = {  -- 17 Kaempfe
        { 21807, 0, 3.4, 0, 0, 100, sync = "cast" },
        { 21968, 7.8, 18.9, 14.8, 21.1, 88, sync = "instant" },
        { 12747, 8.5, 20.9, 0, 0, 76, sync = "cast" },
    },
    ["maraudon/landslide"] = {  -- 30 Kaempfe
        { 5568, 8, 28.3, 7.5, 21.9, 100, sync = "instant", loose = true },
        { 18670, 9.6, 29.1, 12.2, 25.6, 100, sync = "instant" },
        { 21727, 10.5, 38.7, 11.1, 37.1, 63, sync = "instant", loose = true },
        { 21808, 15.7, 26.1, 38.8, 43.1, 100, sync = "instant" },
    },
    ["maraudon/lord_vyletongue"] = {  -- 17 Kaempfe
        { 21390, 0, 11.7, 9.5, 23.5, 76, sync = false, loose = true },
        { 21655, 6.4, 18.3, 8, 15.8, 100, sync = "instant" },
        { 7964, 9.8, 21.1, 13.3, 21.9, 100, sync = "instant" },
    },
    ["maraudon/noxxion"] = {  -- 17 Kaempfe
        { 21687, 6.4, 18.6, 7.3, 19.5, 100, sync = "instant" },
        { 21707, 6.5, 15.4, 0, 0, 100, sync = "instant" },
        { 10966, 7.9, 25.7, 7.3, 17.3, 100, sync = "instant" },
    },
    ["maraudon/princess_theradras"] = {  -- 30 Kaempfe
        { 3391, 7.2, 15.9, 7.3, 20.7, 100, sync = "instant" },
        { 21832, 7.4, 31.4, 7.3, 24.3, 100, sync = "cast", loose = true },
        { 21869, 11.8, 36.7, 0, 0, 100, sync = "instant", loose = true },
        { 21909, 13.4, 57.6, 25.6, 46.4, 73, sync = "instant", loose = true },
    },
    ["maraudon/razorlash"] = {  -- 14 Kaempfe
        { 11427, 9.2, 13.5, 8, 10.7, 86, sync = "instant" },
    },
    ["maraudon/rotgrip"] = {  -- 22 Kaempfe
        { 9143, 6.1, 23.1, 4.9, 16.7, 73, sync = false, loose = true },
        { 21833, 8.2, 26.1, 19.3, 28.4, 73, sync = "instant" },
    },
    ["maraudon/tinkerer_gizlock"] = {  -- 30 Kaempfe
        { 9143, 0, 5.7, 4.8, 19, 77, sync = false, loose = true },
        { 21833, 8.2, 18.5, 19.6, 29.2, 100, sync = "instant" },
    },
    ["onyxias_hort/onyxia"] = {  -- 30 Kaempfe
        { 19983, 4.4, 6.6, 0, 0, 100, sync = false },
        { 18435, 10.9, 21.8, 0, 0, 100, sync = false },
        { 18500, 12.6, 20.6, 18.2, 30.1, 100, sync = false },
        { 15847, 15.8, 20.6, 0, 0, 100, sync = false },
    },
    ["ragefire_chasm/bazzalan"] = {  -- 15 Kaempfe
        { 14873, 5, 14.8, 5.2, 8.8, 100, sync = "instant" },
    },
    ["ragefire_chasm/jergosh"] = {  -- 12 Kaempfe
        { 20800, 4.9, 17.6, 6.1, 11.4, 100, sync = "cast" },
        { 18267, 4.9, 12.9, 8.3, 14.4, 100, sync = "instant" },
    },
    ["ragefire_chasm/oggleflint"] = {  -- 17 Kaempfe
        { 5532, 6.5, 14.8, 8, 11.6, 100, sync = "instant" },
    },
    ["ragefire_chasm/taragaman"] = {  -- 18 Kaempfe
        { 11970, 5.2, 13.9, 8.5, 12.6, 100, sync = "instant" },
        { 18072, 7.1, 19.1, 7.3, 9.7, 100, sync = "instant" },
    },
    ["razorfen_downs/amnennar"] = {  -- 24 Kaempfe
        { 15531, 8.2, 21.4, 8.9, 19.9, 83, sync = "instant" },
        { 12642, 11.2, 19, 6.1, 17.3, 100, sync = "instant" },
        { 13009, 17.7, 29.2, 0, 0, 65, sync = "instant" },
    },
    ["razorfen_downs/glutton"] = {  -- 23 Kaempfe
        { 12795, 19.5, 38.2, 0, 0, 100, sync = "instant" },
    },
    ["razorfen_downs/mordresh"] = {  -- 20 Kaempfe
        { 12470, 13.1, 26.3, 7.3, 19.3, 100, sync = "instant" },
    },
    ["razorfen_downs/plaguemaw"] = {  -- 16 Kaempfe
        { 12946, 4.8, 15.3, 11, 18.8, 100, sync = "instant" },
    },
    ["razorfen_downs/ragglesnout"] = {  -- 3 Kaempfe
        { 12471, 0, 1.2, 0, 0, 100, sync = "cast" },
        { 11639, 4.9, 18.3, 21.9, 21.9, 67, sync = "instant" },
        { 12039, 18, 25.6, 0, 0, 100, sync = "cast" },
    },
    ["razorfen_downs/tutenkash"] = {  -- 22 Kaempfe
        { 12252, 4.6, 14.3, 14.7, 18.3, 100, sync = "instant" },
        { 12255, 6.9, 15.8, 0, 0, 100, sync = "instant" },
    },
    ["razorfen_kraul/agathelos"] = {  -- 19 Kaempfe
        { 8285, 7.6, 12.3, 0, 0, 100, sync = "instant" },
    },
    ["razorfen_kraul/aggem_thorncurse"] = {  -- 17 Kaempfe
        { 14900, 1.7, 16.3, 0, 0, 59, sync = "cast" },
        { 8286, 3.7, 11.9, 0, 0, 88, sync = "cast" },
    },
    ["razorfen_kraul/charlga_razorflank"] = {  -- 24 Kaempfe
        { 8361, 3.8, 22.1, 23.3, 48.2, 100, sync = "instant", loose = true },
        { 6077, 9.8, 22.8, 15.2, 29.6, 100, sync = "instant" },
    },
    ["razorfen_kraul/death_speaker_jargba"] = {  -- 17 Kaempfe
        { 14515, 7.7, 17, 0, 0, 100, sync = false, loose = true },
    },
    ["razorfen_kraul/overlord_ramtusk"] = {  -- 19 Kaempfe
        { 9128, 7.2, 14.9, 0, 0, 100, sync = "instant" },
        { 15548, 7.6, 15.6, 13.2, 25.2, 100, sync = "instant" },
    },
    ["razorfen_kraul/roogug"] = { n = 16 },  -- gemessen, keine feste Zeit
    ["ruins_of_lordaeron/bjork"] = {  -- 17 Kaempfe
        { 14099, 5, 12, 6.1, 12.9, 76, sync = "instant" },
        { 1301635, 10, 17.1, 0, 0, 80, sync = "cast" },
    },
    ["ruins_of_lordaeron/rathmael"] = {  -- 18 Kaempfe
        { 18399, 10.7, 13.4, 0, 0, 79, sync = "cast" },
    },
    ["ruins_of_lordaeron/the_abandoned"] = {  -- 17 Kaempfe
        { 14907, 3.4, 13.1, 0, 0, 65, sync = "instant" },
        { 1266011, 4.6, 11, 0, 0, 73, sync = "cast" },
    },
    ["ruins_of_lordaeron/the_butcher"] = {  -- 17 Kaempfe
        { 5568, 5.9, 21.4, 11.5, 16.1, 76, sync = "instant" },
        { 17307, 10.3, 14.6, 17.1, 20.6, 75, sync = "instant" },
    },
    ["ruins_of_lordaeron/viktor_the_vile"] = {  -- 16 Kaempfe
        { 3358, 5.6, 21.2, 0, 0, 62, sync = "instant" },
    },
    ["ruins_of_lordaeron/witherfang"] = {  -- 17 Kaempfe
        { 3358, 7.6, 21.6, 0, 0, 69, sync = "instant" },
    },
    ["scarlet_monastery/arcanist_doan"] = {  -- 30 Kaempfe
        { 9433, 0.9, 6, 0, 0, 100, sync = "instant" },
        { 8988, 7.2, 37.1, 13.4, 33.6, 83, sync = "cast", loose = true },
        { 9438, 9.6, 27.9, 0, 0, 100, sync = "instant" },
        { 9435, 10.9, 29.1, 0, 0, 100, sync = "cast" },
        { 13323, 13.3, 32.9, 15.9, 28.5, 83, sync = "cast" },
    },
    ["scarlet_monastery/bloodmage_thalnos"] = {  -- 27 Kaempfe
        { 9613, 0, 0, 0, 0, 100, sync = "cast" },
        { 8053, 4.2, 22.2, 6.2, 21.4, 85, sync = "instant", loose = true },
        { 12470, 7.5, 18.6, 8.4, 14, 78, sync = "instant" },
        { 8814, 8.8, 26.4, 0, 0, 81, sync = "cast" },
    },
    ["scarlet_monastery/herod"] = {  -- 30 Kaempfe
        { 22540, 5.8, 32.9, 7.9, 22.7, 100, sync = "instant", loose = true },
        { 8989, 10.9, 14.6, 17, 23.2, 100, sync = "instant" },
        { 8269, 11.9, 43.6, 0, 0, 100, sync = "instant", loose = true },
    },
    ["scarlet_monastery/high_inquisitor_fairbanks"] = {  -- 25 Kaempfe
        { 8282, 1.2, 22, 0, 0, 76, sync = "cast", loose = true },
        { 15090, 1.6, 12.8, 6.1, 20.9, 100, sync = "instant", loose = true },
        { 12039, 10.8, 24.1, 0, 0, 79, sync = "cast" },
        { 11647, 15.9, 31.2, 0, 0, 78, sync = "instant" },
    },
    ["scarlet_monastery/houndmaster_loksey"] = {  -- 27 Kaempfe
        { 6742, 7.8, 21.7, 13.8, 31.1, 89, sync = "instant", loose = true },
    },
    ["scarlet_monastery/interrogator_vishas"] = {  -- 21 Kaempfe
        { 2767, 2.4, 11.9, 6.4, 21.4, 100, sync = "instant", loose = true },
    },
    ["scarlet_monastery/ironspine"] = {  -- 4 Kaempfe
        { 3815, 11.9, 45.1, 0, 0, 100, sync = "cast", loose = true },
        { 21007, 13.1, 47.5, 0, 0, 100, sync = "instant", loose = true },
    },
    ["scarlet_monastery/whitemane"] = { n = 29 },  -- gemessen, keine feste Zeit
    ["scholomance/blood_steward"] = {  -- 21 Kaempfe
        { 22371, 5.8, 49.6, 0, 0, 100, sync = "instant", loose = true },
        { 12493, 5.9, 34.1, 6, 19.4, 100, sync = "instant", loose = true },
        { 3609, 10.9, 52.9, 27.4, 37, 100, sync = "instant", loose = true },
    },
    ["scholomance/darkmaster_gandling"] = {  -- 30 Kaempfe
        { 12040, 7.3, 26.8, 8.5, 23, 100, sync = "instant" },
        { 17950, 8.4, 35.5, 13.3, 33.5, 100, sync = "cast", loose = true },
        { 18702, 13.2, 36.8, 25.5, 53.3, 100, sync = "cast", loose = true },
    },
    ["scholomance/darkreaver"] = {  -- 30 Kaempfe
        { 17393, 12, 28.6, 0, 0, 100, sync = "cast" },
        { 429688, 14.7, 35.2, 0, 0, 80, sync = "cast", loose = true },
        { 15754, 21, 49.1, 0, 0, 80, sync = false, loose = true },
    },
    ["scholomance/instructor_malicia"] = {  -- 30 Kaempfe
        { 13747, 7, 24.4, 13.3, 23.2, 100, sync = "instant" },
        { 18376, 8.1, 28.1, 11.3, 33.7, 100, sync = "cast", loose = true },
        { 17843, 9.2, 22.5, 15.8, 29.2, 100, sync = "cast" },
        { 17831, 11.6, 31.2, 0, 0, 100, sync = "instant" },
        { 8362, 17.9, 46.4, 0, 0, 70, sync = "cast", loose = true },
        { 15586, 21.1, 42.4, 16.9, 35.6, 72, sync = "cast", loose = true },
    },
    ["scholomance/jandice_barov"] = {  -- 30 Kaempfe
        { 16098, 8.1, 28.1, 19.4, 32, 100, sync = "cast", loose = true },
        { 8994, 8.5, 24.4, 10.6, 30.5, 100, sync = "cast", loose = true },
        { 17773, 11.8, 25.3, 30.2, 31.5, 100, sync = "instant" },
    },
    ["scholomance/kirtonos"] = {  -- 30 Kaempfe
        { 8379, 9.4, 28.4, 8, 18.3, 100, sync = "instant" },
        { 18144, 9.8, 26.7, 9.6, 24.7, 100, sync = "instant", loose = true },
        { 6016, 10, 23.3, 0, 0, 83, sync = "instant" },
        { 12882, 10.9, 20.9, 7.8, 15.4, 100, sync = "instant" },
        { 16467, 15.8, 19.9, 17, 28.1, 100, sync = "instant" },
    },
    ["scholomance/lady_illucia_barov"] = {  -- 30 Kaempfe
        { 14515, 3.1, 22.6, 0, 0, 100, sync = "cast" },
        { 17289, 5.9, 20.1, 5.3, 20.5, 87, sync = "instant", loose = true },
        { 12542, 9.2, 27.9, 9.7, 17.9, 100, sync = "cast" },
        { 18671, 10.5, 33.5, 18.5, 25, 100, sync = "instant", loose = true },
        { 12528, 12.2, 28.3, 19.5, 23.8, 100, sync = "cast" },
    },
    ["scholomance/lord_alexei_barov"] = {  -- 30 Kaempfe
        { 17820, 7.7, 18.5, 13.4, 18.5, 100, sync = "cast" },
    },
    ["scholomance/lorekeeper_polkelt"] = {  -- 30 Kaempfe
        { 18149, 8.5, 29.5, 8.8, 26.4, 100, sync = "cast", loose = true },
        { 8245, 9.6, 21.4, 17.5, 31.6, 100, sync = "cast" },
        { 18151, 11.5, 41.5, 16.8, 30.4, 87, sync = "instant", loose = true },
    },
    ["scholomance/marduk_blackpool"] = {  -- 30 Kaempfe
        { 17228, 7.2, 19.7, 6.1, 15.5, 100, sync = "instant" },
        { 15754, 8.7, 21.1, 7.6, 15, 100, sync = "instant" },
        { 12040, 9.5, 19.4, 10.7, 14.8, 100, sync = "instant" },
    },
    ["scholomance/ras_frostwhisper"] = {  -- 30 Kaempfe
        { 8398, 6.8, 25.2, 7.7, 19, 100, sync = "cast" },
        { 18763, 7, 29.7, 8, 30.7, 100, sync = "cast", loose = true },
        { 12096, 9.6, 26.7, 15.8, 25.6, 100, sync = "cast" },
        { 18099, 10.6, 35.7, 9.7, 25.5, 100, sync = "instant", loose = true },
        { 18100, 14.4, 36.3, 17.1, 25, 63, sync = "instant", loose = true },
    },
    ["scholomance/rattlegore"] = {  -- 30 Kaempfe
        { 18368, 7.1, 18.3, 6.1, 16.9, 100, sync = "instant" },
        { 10101, 7.7, 25, 7.5, 21.3, 100, sync = "instant" },
        { 16727, 9.4, 24.6, 14.6, 29.3, 100, sync = "instant" },
    },
    ["scholomance/the_ravenian"] = {  -- 30 Kaempfe
        { 15550, 3.7, 18.1, 0, 0, 100, sync = "instant" },
        { 18670, 8.3, 26.9, 6.5, 21.3, 100, sync = "instant", loose = true },
        { 17963, 8.9, 25.2, 11, 20.5, 87, sync = "instant" },
        { 15584, 9.8, 23.1, 14.5, 35.4, 87, sync = "instant", loose = true },
    },
    ["scholomance/theolen_krastinov"] = {  -- 30 Kaempfe
        { 16509, 7.6, 18.6, 8.2, 15.8, 100, sync = "instant" },
        { 18103, 9.4, 18.4, 9.7, 16.7, 100, sync = "instant" },
        { 8269, 14.2, 22.1, 0, 0, 100, sync = "instant" },
    },
    ["scholomance/vectus"] = {  -- 30 Kaempfe
        { 18399, 0, 10, 3.7, 13.7, 100, sync = "cast", loose = true },
        { 16046, 12.1, 27.8, 7.3, 12.8, 73, sync = false },
    },
    ["shadowfang_keep/archmage_arugal"] = {  -- 21 Kaempfe
        { 7803, 3.3, 14.5, 25.6, 49, 81, sync = "instant", loose = true },
        { 7621, 19.1, 29.2, 23.7, 40.6, 71, sync = "instant", loose = true },
    },
    ["shadowfang_keep/arugals_voidwalker"] = { n = 19 },  -- gemessen, keine feste Zeit
    ["shadowfang_keep/baron_silverlaine"] = {  -- 21 Kaempfe
        { 7068, 0, 5.5, 21.9, 26, 100, sync = "cast" },
    },
    ["shadowfang_keep/commander_springvale"] = {  -- 19 Kaempfe
        { 5588, 3.3, 14.2, 0, 0, 100, sync = "instant" },
        { 1026, 4.2, 23.3, 8.3, 24.6, 100, sync = "cast", loose = true },
        { 642, 10.5, 38, 0, 0, 100, sync = "instant", loose = true },
    },
    ["shadowfang_keep/deathsworn_captain"] = {  -- 4 Kaempfe
        { 5532, 2.2, 38.3, 11.5, 13.7, 100, sync = "instant", loose = true },
        { 9080, 3, 29.5, 0, 0, 100, sync = "instant", loose = true },
    },
    ["shadowfang_keep/fenrus"] = {  -- 20 Kaempfe
        { 7125, 6.2, 14.7, 0, 0, 89, sync = "cast" },
    },
    ["shadowfang_keep/odo"] = {  -- 20 Kaempfe
        { 7481, 6.1, 22.1, 0, 0, 100, sync = "cast" },
        { 7483, 13.8, 26.9, 0, 0, 79, sync = "cast" },
        { 7484, 15.6, 30.7, 0, 0, 100, sync = "cast" },
    },
    ["shadowfang_keep/razorclaw"] = { n = 18 },  -- gemessen, keine feste Zeit
    ["shadowfang_keep/rethilgore"] = {  -- 22 Kaempfe
        { 7295, 2.6, 13.9, 0, 0, 82, sync = "cast" },
    },
    ["shadowfang_keep/wolf_master_nandos"] = {  -- 21 Kaempfe
        { 7489, 4.4, 24.4, 0, 0, 50, sync = false },
    },
    ["shapers_terrace/bolt"] = {  -- 30 Kaempfe
        { 1310513, 3.6, 6.8, 6, 8.5, 100, sync = "instant" },
        { 15588, 6.9, 10.5, 12.1, 15.7, 100, sync = "instant" },
    },
    ["shapers_terrace/cinder"] = {  -- 30 Kaempfe
        { 1310512, 10.9, 14.5, 21.1, 24.3, 100, sync = "instant" },
    },
    ["shapers_terrace/direhorn_matriarch"] = {  -- 30 Kaempfe
        { 1287886, 5.2, 7.6, 9.8, 15.5, 100, sync = "cast" },
        { 1287872, 11.7, 17.5, 18.3, 25.6, 100, sync = "cast" },
        { 1287876, 11.9, 20.5, 8.5, 28.6, 63, sync = "cast", loose = true },
        { 1287879, 14.4, 23.4, 0, 0, 63, sync = "instant" },
    },
    ["shapers_terrace/izharel_and_torrel"] = {  -- 30 Kaempfe
        { 1287756, 2.5, 4.8, 6.1, 9.7, 87, sync = "instant" },
        { 15089, 7.3, 15.4, 15.9, 19.6, 100, sync = "instant" },
        { 1287747, 17.1, 37.3, 0, 0, 87, sync = "instant", loose = true },
    },
    ["shapers_terrace/nanaya"] = {  -- 30 Kaempfe
        { 1290464, 6, 34.8, 15.5, 33.9, 100, sync = false, loose = true },
        { 1290506, 10.8, 31.5, 0, 0, 53, sync = false, loose = true },
        { 1290509, 11.5, 30, 0, 0, 60, sync = false },
        { 1290510, 11.9, 32.6, 0, 0, 53, sync = false, loose = true },
        { 1290513, 12.7, 31.3, 0, 0, 60, sync = false },
        { 1291380, 18.6, 37.7, 0, 0, 53, sync = false },
    },
    ["shapers_terrace/snowtalon"] = {  -- 30 Kaempfe
        { 1310514, 2.4, 4.5, 5.2, 8.5, 100, sync = "instant" },
        { 1310354, 6.9, 10.1, 10.9, 15.2, 100, sync = "instant" },
    },
    ["shapers_terrace/thunderhoof"] = {  -- 30 Kaempfe
        { 8078, 4.8, 15.1, 11.4, 18.5, 100, sync = "instant" },
        { 1310513, 6, 11, 11.9, 17, 100, sync = "instant" },
        { 12553, 8.4, 23, 16.9, 24.3, 100, sync = "instant" },
        { 6535, 11.8, 14.7, 18.7, 39.9, 100, sync = "cast", loose = true },
    },
    ["shapers_terrace/titanosaur"] = {  -- 30 Kaempfe
        { 1294313, 16, 22.8, 37.5, 44.9, 100, sync = false },
    },
    ["shapers_terrace/venomridge"] = {  -- 30 Kaempfe
        { 1310365, 6, 8.4, 16.9, 19.4, 100, sync = "instant" },
        { 3604, 11.7, 16.1, 21.1, 22.8, 100, sync = "instant" },
    },
    ["shapers_terrace/vitrix"] = {  -- 30 Kaempfe
        { 1312870, 4.3, 6.4, 10.9, 15.1, 100, sync = "instant" },
        { 1312869, 6.4, 14.6, 10.9, 15.5, 100, sync = "instant" },
    },
    ["stratholme/archivist_galford"] = {  -- 30 Kaempfe
        { 17366, 2.4, 13.5, 4.5, 17.4, 83, sync = "instant", loose = true },
        { 17274, 5.1, 18.8, 9, 17, 100, sync = "cast" },
        { 17293, 7.9, 19.8, 7.2, 17.4, 77, sync = "cast" },
    },
    ["stratholme/balnazzar"] = {  -- 30 Kaempfe
        { 17281, 4.8, 15.8, 4.9, 11.4, 87, sync = "instant" },
        { 17286, 7.3, 19.1, 0, 0, 70, sync = "instant" },
        { 17284, 10.6, 21.3, 0, 0, 80, sync = "instant" },
        { 17405, 21.5, 38.2, 28, 39.8, 100, sync = false },
        { 1326114, 30.9, 47.1, 10.3, 16.2, 80, sync = false },
        { 17399, 31.7, 46.9, 8.5, 17.2, 100, sync = "instant" },
    },
    ["stratholme/baron_rivendare"] = {  -- 30 Kaempfe
        { 17434, 3.8, 37.2, 9.8, 25.8, 100, sync = "cast", loose = true },
        { 17435, 6.1, 38.3, 9.6, 34.8, 100, sync = "cast", loose = true },
        { 17393, 6.7, 39.8, 10.7, 40.3, 100, sync = "cast", loose = true },
        { 15754, 8.8, 46.2, 8.6, 27.5, 100, sync = "instant", loose = true },
        { 15708, 9.5, 44.4, 9.7, 27.2, 100, sync = "instant", loose = true },
    },
    ["stratholme/baroness_anastari"] = {  -- 30 Kaempfe
        { 16867, 4.8, 33.9, 10.7, 29.1, 100, sync = "instant", loose = true },
    },
    ["stratholme/black_guard_swordsmith"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["stratholme/cannon_master_willey"] = {  -- 30 Kaempfe
        { 17279, 6, 11.9, 6, 6.1, 100, sync = "instant" },
        { 15615, 7.3, 17.9, 7.3, 18, 100, sync = "instant" },
        { 10101, 8.5, 18.3, 13.3, 19, 100, sync = "instant" },
    },
    ["stratholme/crimson_hammersmith"] = {  -- 30 Kaempfe
        { 17445, 11.9, 18.3, 13.5, 17.3, 86, sync = "instant" },
    },
    ["stratholme/fras_siabi"] = {  -- 30 Kaempfe
        { 17294, 5, 14.8, 7.2, 15.8, 100, sync = "cast" },
        { 7964, 7.5, 18, 12.2, 21, 100, sync = "instant" },
    },
    ["stratholme/hearthsinger_forresten"] = {  -- 30 Kaempfe
        { 16798, 6, 16.7, 9.1, 14.6, 73, sync = false },
        { 16244, 7.2, 20.1, 0, 0, 80, sync = "instant" },
    },
    ["stratholme/jarien_and_sothos"] = {  -- 3 Kaempfe
        { 15749, 2.4, 4, 15.3, 16.9, 100, sync = "instant" },
        { 15655, 5.5, 6.4, 14.6, 18.2, 100, sync = false },
        { 12169, 6, 6.1, 6, 6.1, 100, sync = "instant" },
        { 15754, 9.4, 18.4, 8.7, 19.9, 100, sync = "instant" },
        { 22575, 9.7, 14.6, 6, 17.2, 100, sync = "instant" },
        { 27646, 10.9, 10.9, 10.9, 11, 100, sync = "instant" },
        { 27641, 12.1, 12.1, 9.4, 21.9, 100, sync = "cast" },
        { 20812, 14.5, 27.8, 0, 0, 100, sync = false },
    },
    ["stratholme/magistrate_barthilas"] = {  -- 30 Kaempfe
        { 14099, 8, 24.1, 9.9, 15.9, 87, sync = false },
        { 10887, 12.6, 25.9, 0, 0, 83, sync = false },
    },
    ["stratholme/maleki_the_pallid"] = {  -- 30 Kaempfe
        { 16869, 8.5, 30.5, 13.3, 20.8, 87, sync = false, loose = true },
        { 17238, 14.8, 36, 7.3, 18.3, 87, sync = "instant", loose = true },
    },
    ["stratholme/malor_the_zealous"] = {  -- 30 Kaempfe
        { 12734, 6, 16.5, 7.8, 21.9, 100, sync = "instant" },
        { 16172, 9.7, 19.6, 0, 0, 87, sync = "instant" },
        { 15493, 11.1, 21.9, 6.1, 16.9, 100, sync = "cast" },
    },
    ["stratholme/nerubenkan"] = {  -- 30 Kaempfe
        { 4962, 5, 20.2, 7.3, 15.1, 100, sync = false },
        { 17235, 6.4, 11, 26.8, 29.4, 100, sync = false },
        { 6016, 10, 34.3, 0, 0, 63, sync = "instant", loose = true },
    },
    ["stratholme/ramstein"] = {  -- 30 Kaempfe
        { 5568, 6.1, 15.7, 9.8, 15.9, 100, sync = "instant" },
        { 17307, 8.5, 18.6, 13.7, 23.1, 100, sync = "instant" },
    },
    ["stratholme/skul"] = {  -- 30 Kaempfe
        { 15230, 5.1, 17, 6.7, 16.2, 100, sync = false },
        { 15499, 7.9, 22.2, 7.2, 16.4, 87, sync = "instant" },
    },
    ["stratholme/stonespine"] = {  -- 30 Kaempfe
        { 14331, 4.7, 14.3, 4.8, 10.2, 100, sync = "instant" },
    },
    ["stratholme/the_unforgiven"] = {  -- 30 Kaempfe
        { 14907, 4.6, 12, 9.7, 16.2, 100, sync = "instant" },
    },
    ["stratholme/timmy_the_cruel"] = {  -- 30 Kaempfe
        { 17470, 5.4, 12.7, 4.9, 10.1, 100, sync = "instant" },
        { 8599, 11.7, 19.6, 0, 0, 100, sync = "instant" },
    },
    ["sunken_temple/atalalarion"] = {  -- 29 Kaempfe
        { 12887, 8.3, 19.1, 0, 0, 100, sync = "instant" },
        { 6524, 10.8, 19.9, 0, 0, 76, sync = "instant" },
    },
    ["sunken_temple/dreamscythe"] = {  -- 30 Kaempfe
        { 12884, 2.4, 9.6, 9.7, 14.6, 100, sync = "instant" },
        { 12882, 8.3, 16.3, 0, 0, 83, sync = "instant" },
    },
    ["sunken_temple/eranikus"] = {  -- 30 Kaempfe
        { 3391, 7.2, 18.5, 7.8, 17.6, 100, sync = "instant" },
        { 12890, 7.4, 21.8, 0, 0, 86, sync = "cast" },
        { 12891, 8.5, 20.4, 16.3, 25.4, 100, sync = "instant" },
        { 11876, 12.8, 28.9, 0, 0, 66, sync = "instant" },
    },
    ["sunken_temple/jammalan"] = {  -- 30 Kaempfe
        { 8376, 7.1, 19.2, 0, 0, 63, sync = "cast" },
        { 12468, 8.4, 16.4, 0, 0, 87, sync = "cast" },
        { 12492, 10.2, 20.1, 0, 0, 53, sync = "cast" },
    },
    ["sunken_temple/morphaz"] = {  -- 30 Kaempfe
        { 12884, 2.1, 7.5, 5.7, 16.9, 100, sync = "instant" },
        { 12882, 8.1, 15.5, 0, 0, 100, sync = "instant" },
    },
    ["sunken_temple/weaver"] = {  -- 30 Kaempfe
        { 12884, 1.9, 5.9, 7.3, 13.5, 100, sync = "instant" },
        { 12882, 4.3, 11.9, 0, 0, 67, sync = "instant" },
    },
    ["the_deadmines/captain_greenskin"] = {  -- 21 Kaempfe
        { 5208, 3.7, 12.5, 0, 0, 86, sync = "cast" },
        { 5532, 4, 23.8, 20.8, 28.4, 71, sync = "instant" },
    },
    ["the_deadmines/cookie"] = {  -- 4 Kaempfe
        { 6306, 3.2, 17, 0, 0, 100, sync = "cast" },
        { 5174, 11.8, 31.3, 0, 0, 100, sync = "cast" },
    },
    ["the_deadmines/edwin_vancleef"] = {  -- 27 Kaempfe
        { 5200, 5.1, 38.9, 0, 0, 100, sync = "instant", loose = true },
        { 3391, 7, 13.7, 7.6, 16.4, 83, sync = "instant" },
    },
    ["the_deadmines/gilnid"] = {  -- 28 Kaempfe
        { 5213, 3.5, 12.4, 0, 0, 89, sync = "cast" },
    },
    ["the_deadmines/mr_smite"] = {  -- 26 Kaempfe
        { 6432, 10.3, 37.6, 12.4, 22.9, 100, sync = "instant", loose = true },
        { 3391, 22.4, 50.6, 0, 0, 65, sync = "instant", loose = true },
        { 6435, 34, 71.8, 6.1, 7.8, 76, sync = "instant", loose = true },
    },
    ["the_deadmines/rhahkzor"] = {  -- 30 Kaempfe
        { 6304, 0, 9.9, 17, 24.9, 100, sync = "instant" },
    },
    ["the_deadmines/sneeds_shredder"] = {  -- 30 Kaempfe
        { 7399, 3.8, 13.3, 0, 0, 83, sync = "instant" },
        { 3603, 4.9, 15.7, 0, 0, 80, sync = "instant" },
        { 5141, 9.4, 45.7, 0, 0, 100, sync = "instant", loose = true },
    },
    ["the_stockade/bazil_thredd"] = {  -- 30 Kaempfe
        { 6742, 1.1, 8, 8.2, 12.5, 53, sync = "instant" },
        { 7964, 5.2, 19.4, 14.4, 21.4, 100, sync = "instant", loose = true },
        { 9128, 7.8, 15.6, 0, 0, 100, sync = "instant" },
    },
    ["the_stockade/bruegal"] = { n = 5 },  -- gemessen, keine feste Zeit
    ["the_stockade/dextren_ward"] = {  -- 29 Kaempfe
        { 19134, 5.3, 16.3, 12, 18.1, 56, sync = "instant", loose = true },
        { 11976, 5.6, 22.3, 9.6, 26.5, 100, sync = "instant", loose = true },
    },
    ["the_stockade/hamhock"] = {  -- 30 Kaempfe
        { 421, 3.7, 14, 0, 0, 80, sync = "cast" },
        { 6742, 7.3, 18.9, 0, 0, 89, sync = "instant" },
    },
    ["the_stockade/kam_deepfury"] = {  -- 30 Kaempfe
        { 7164, 0.5, 6.1, 0, 0, 100, sync = "instant" },
        { 8242, 3.7, 13.4, 10, 20.7, 100, sync = "instant" },
    },
    ["the_stockade/targorr"] = {  -- 30 Kaempfe
        { 3391, 2.4, 10.2, 8.3, 19.2, 100, sync = "instant" },
        { 8599, 9.3, 51.8, 0, 0, 100, sync = "instant", loose = true },
    },
    ["uldaman/ancient_stone_keeper"] = {  -- 30 Kaempfe
        { 10132, 8.3, 15, 32.9, 40, 100, sync = "instant" },
    },
    ["uldaman/archaedas"] = {  -- 30 Kaempfe
        { 10252, 13.2, 40.6, 0, 0, 100, sync = "instant", loose = true },
        { 6524, 43.6, 64.9, 0, 0, 100, sync = "instant", loose = true },
    },
    ["uldaman/galgann"] = {  -- 30 Kaempfe
        { 11969, 5, 17.5, 0, 0, 100, sync = "instant" },
        { 8053, 6.1, 20.2, 8.5, 24.1, 100, sync = "instant", loose = true },
        { 9482, 8, 29.2, 9.2, 29.2, 100, sync = "cast", loose = true },
        { 3356, 9.5, 30.5, 14.5, 24.6, 100, sync = "cast", loose = true },
    },
    ["uldaman/grimlok"] = {  -- 30 Kaempfe
        { 9532, 0, 9.3, 0, 0, 100, sync = "cast" },
        { 8292, 7.8, 13.5, 9.5, 18.1, 100, sync = "cast" },
        { 6742, 8.4, 35.5, 15.2, 23.3, 67, sync = "instant", loose = true },
        { 11892, 17.2, 34.8, 15.3, 42.6, 64, sync = "cast", loose = true },
    },
    ["uldaman/ironaya"] = {  -- 30 Kaempfe
        { 8374, 2.9, 11.5, 2.9, 8.8, 100, sync = "instant", loose = true },
        { 10101, 19.4, 28.9, 24.5, 37.1, 66, sync = "instant" },
        { 11876, 21.5, 40.1, 0, 0, 64, sync = "instant" },
    },
    ["uldaman/obsidian_sentinel"] = { n = 30 },  -- gemessen, keine feste Zeit
    ["uldaman/revelosh"] = {  -- 30 Kaempfe
        { 15801, 0, 5, 3.6, 13.6, 100, sync = "cast", loose = true },
    },
    ["uldaman/the_lost_dwarves"] = {  -- 30 Kaempfe
        { 6268, 1.1, 9.5, 6.1, 10.8, 87, sync = "instant" },
        { 14516, 8, 17.9, 13.8, 27.4, 73, sync = "instant" },
        { 8242, 8.2, 22.5, 9.7, 22.7, 100, sync = "instant" },
    },
    ["upper_blackrock_spire/general_drakkisath"] = {  -- 30 Kaempfe
        { 16789, 0, 6.6, 36.9, 57.2, 100, sync = "instant", loose = true },
        { 16419, 8.1, 29.9, 10.9, 22.1, 100, sync = "cast", loose = true },
        { 15588, 8.7, 24.7, 13.9, 31.5, 100, sync = "instant", loose = true },
        { 15754, 9.1, 28.8, 9.2, 25.8, 100, sync = "instant", loose = true },
        { 12097, 12.8, 33.3, 11.8, 28.3, 100, sync = "instant", loose = true },
        { 16805, 13, 33, 18.8, 29.8, 100, sync = "instant" },
    },
    ["upper_blackrock_spire/goraluk_anvilcrack"] = {  -- 30 Kaempfe
        { 15580, 5.7, 42.2, 0, 0, 53, sync = false, loose = true },
    },
    ["upper_blackrock_spire/jed_runewatcher"] = {  -- 30 Kaempfe
        { 15749, 0.4, 34.7, 0, 0, 67, sync = false, loose = true },
    },
    ["upper_blackrock_spire/lord_valthalak"] = {  -- 30 Kaempfe
        { 27286, 5.7, 10.9, 8.4, 29.4, 100, sync = false, loose = true },
        { 27249, 10.9, 15.9, 10.9, 17.7, 100, sync = false },
        { 27382, 87.4, 132.2, 0, 0, 100, sync = false, loose = true },
    },
    ["upper_blackrock_spire/pyroguard_emberseer"] = {  -- 30 Kaempfe
        { 16536, 4.2, 9.4, 3.4, 10.9, 100, sync = "instant", loose = true },
        { 16079, 7.3, 15.7, 0, 0, 70, sync = "instant" },
    },
    ["upper_blackrock_spire/solakar_flamewreath"] = {  -- 30 Kaempfe
        { 16727, 10.3, 33.8, 0, 0, 87, sync = "instant", loose = true },
    },
    ["upper_blackrock_spire/the_beast"] = {  -- 30 Kaempfe
        { 15570, 6.8, 19.8, 7.2, 14, 100, sync = "instant" },
        { 16636, 6.8, 18.4, 7.2, 14.5, 100, sync = "instant" },
        { 16144, 7, 17.7, 6.8, 14.5, 100, sync = "instant" },
        { 16785, 7.1, 18.7, 8.5, 18.2, 100, sync = "instant" },
        { 16788, 7.2, 13.2, 9.7, 16.2, 100, sync = "cast" },
        { 14100, 8.1, 20.9, 12.2, 23.1, 100, sync = "instant" },
    },
    ["upper_blackrock_spire/warchief_rend_blackhand"] = {  -- 30 Kaempfe
        { 16350, 7.5, 19.7, 0, 0, 70, sync = false },
        { 16390, 8.9, 21.8, 8.3, 17.6, 80, sync = "cast", loose = true },
        { 10101, 12.9, 20.3, 0, 0, 60, sync = false },
        { 16328, 16.7, 25.7, 0, 0, 100, sync = false },
        { 15708, 28.6, 43.9, 12.3, 16.4, 87, sync = false },
        { 15754, 29.3, 48, 0, 0, 87, sync = false },
    },
    ["wailing_caverns/kresh"] = { n = 23 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/lady_anacondra"] = {  -- 24 Kaempfe
        { 9532, 0, 3.7, 0, 0, 100, sync = "cast" },
        { 700, 0, 18.1, 8.7, 24.4, 71, sync = "cast", loose = true },
        { 8148, 2.3, 12.7, 0, 0, 71, sync = "instant" },
        { 5187, 2.6, 19.8, 0, 0, 67, sync = "cast" },
    },
    ["wailing_caverns/lord_cobrahn"] = {  -- 23 Kaempfe
        { 7965, 5.8, 27.8, 0, 0, 75, sync = "instant", loose = true },
    },
    ["wailing_caverns/lord_pythas"] = {  -- 22 Kaempfe
        { 9532, 0, 2.6, 0, 0, 100, sync = "cast" },
        { 8147, 1, 13, 17.9, 33.8, 64, sync = "instant", loose = true },
        { 5187, 6, 21.2, 0, 0, 79, sync = "cast" },
    },
    ["wailing_caverns/lord_serpentis"] = {  -- 25 Kaempfe
        { 9532, 0, 5.2, 0, 0, 100, sync = "cast" },
        { 700, 3.6, 13.5, 11, 30, 56, sync = "cast", loose = true },
        { 6778, 7.3, 28, 7.2, 19, 62, sync = "cast", loose = true },
    },
    ["wailing_caverns/mutanus"] = {  -- 24 Kaempfe
        { 8150, 1.3, 14.1, 0, 0, 100, sync = "instant" },
        { 7967, 6, 18.1, 17.2, 24.8, 88, sync = "cast" },
        { 7399, 8.2, 20.9, 12.3, 17.9, 100, sync = "instant" },
    },
    ["wailing_caverns/skum"] = { n = 19 },  -- gemessen, keine feste Zeit
    ["wailing_caverns/verdan"] = {  -- 24 Kaempfe
        { 8142, 17.2, 26.3, 0, 0, 50, sync = "cast" },
    },
    ["zulfarrak/antusul"] = {  -- 30 Kaempfe
        { 8376, 7.2, 16.9, 12.5, 23.2, 100, sync = "cast" },
        { 11894, 9.4, 16.8, 0, 0, 100, sync = "instant" },
        { 11899, 11.2, 27, 0, 0, 83, sync = "cast" },
        { 15659, 13.2, 27.2, 18.9, 21.4, 73, sync = "cast" },
        { 17843, 14.6, 27.7, 0, 0, 100, sync = "cast" },
        { 11893, 26.9, 45.5, 0, 0, 100, sync = "instant" },
    },
    ["zulfarrak/gahzrilla"] = {  -- 30 Kaempfe
        { 11131, 0, 5.8, 0, 0, 100, sync = "cast" },
        { 11902, 8.9, 29.9, 14.6, 32.3, 76, sync = "instant", loose = true },
        { 11836, 9.6, 30.1, 21, 32.9, 100, sync = "cast", loose = true },
    },
    ["zulfarrak/hydromancer_velratha"] = {  -- 30 Kaempfe
        { 12739, 0, 4.6, 3.7, 12.3, 80, sync = false, loose = true },
        { 12491, 7.2, 16.2, 0, 0, 61, sync = false },
    },
    ["zulfarrak/nekrum"] = {  -- 30 Kaempfe
        { 12039, 1.1, 31.1, 0, 0, 73, sync = false, loose = true },
        { 8362, 9.5, 34.3, 0, 0, 77, sync = false, loose = true },
        { 8600, 9.7, 23.4, 13.4, 26.7, 100, sync = false },
        { 13704, 12.7, 30.7, 19, 45.6, 62, sync = "instant", loose = true },
    },
    ["zulfarrak/sezzziz"] = {  -- 30 Kaempfe
        { 15537, 0, 2.8, 0, 0, 100, sync = "cast" },
        { 12039, 6.1, 24.5, 0, 0, 57, sync = "cast" },
        { 8600, 7.9, 19.1, 9.5, 26.8, 83, sync = "cast", loose = true },
        { 8362, 9.4, 45.2, 0, 0, 66, sync = "cast", loose = true },
        { 13704, 13.4, 32, 19.4, 32.8, 54, sync = "instant" },
    },
    ["zulfarrak/theka"] = {  -- 30 Kaempfe
        { 8600, 7.5, 23.5, 9, 21.5, 77, sync = "cast" },
    },
    ["zulfarrak/ukorz"] = {  -- 30 Kaempfe
        { 7366, 0.9, 3.6, 0, 0, 100, sync = "instant" },
        { 11837, 8, 20.3, 9.6, 22.1, 80, sync = "instant" },
        { 15623, 8.9, 17.5, 9.4, 15.6, 100, sync = "instant" },
    },
    ["zulfarrak/zumrah"] = {  -- 30 Kaempfe
        { 12739, 0, 5.8, 0, 0, 100, sync = "cast" },
        { 15245, 8.1, 20.5, 12.7, 19.8, 73, sync = "cast" },
        { 11086, 12.9, 25.8, 0, 0, 100, sync = "instant" },
        { 12491, 14.6, 26.6, 0, 0, 83, sync = "cast" },
    },
}
