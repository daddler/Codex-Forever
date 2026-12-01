--------------------------------------------------
-- WeintCodex :: Zeichnungen der Forever-Dungeons auf dem Lageplan (1.0.11.0)
--------------------------------------------------
-- Je Zeichnung (data/dungeonmaps_forever.lua) die Abbildung Bildpunkt ->
-- Lageplan (Yards, rechts/unten, wie data/dungeonminimap.lua): Passpunkte
-- von Hand auf beiden Karten, kleinste Quadrate, wo es half verfeinert per
-- Bildabgleich (OpenCV ECC). Damit stehen die Bosse dieser Zeichnungen
-- (data/dungeonpins.lua) auch auf dem Lageplan. Nur, wo die Einpassung
-- im Vergleichsbild sichtbar stimmt; die uebrigen fehlen lieber.
--   GEO[Instanz][Ebene] = { a, b, c, d, e, f, Breite, Hoehe }: rechts = a*px + b*py + c, unten = d*px + e*py + f
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.DungeonPinGeo = {
    [2970] = { [1] = { 1.74227, -0.03253, -3694.64, -0.01910, 1.73226, 12693.27, 1024, 684 } },
    [2999] = { [1] = { 0.99088, 0.00769, -779.32, 0.00033, 1.02995, -1958.26, 1024, 684 } },
    [3039] = { [1] = { 1.69464, -0.04805, 3395.77, -0.07032, 1.70987, 6690.24, 1024, 684 } },
    [3065] = { [1] = { 0.85553, -0.00262, -445.15, -0.00007, 0.87820, -455.59, 1024, 684 } },
}

-- Zeichnungen, die nicht massstabsgetreu sind (Alcaz, Dalaran): Bosse
-- raumweise zugeordnet - der Raum der Zeichnung, in dem der Boss steht, auf
-- dem Lageplan gesucht, seine Mitte genommen. ROOM[Instanz][Boss] =
-- { rechts, unten, ungefaehr } (Yards des Lageplans; ungefaehr = true: der
-- Raum ist auf dem Lageplan nicht eindeutig, die Lage nur grob).
-- 1.0.12.1: Alcaz, Dalaran und die Ausgrabungsstaette aus MapUtils 1.9.9
-- (GPL-3.0, nur Daten): seine Bosspunkte auf eigenen Karten mit Grenzen in
-- Weltkoordinaten (shared/InstanceMap/instance_pos_data.lua,
-- shared/InstancePins/instance_map_pins.lua), umgerechnet wie D4:InstanceArtWorld.
-- Gegenprobe: an Versunkener Stadt, Ruinen, Krol'dok und Hallen der Thane
-- liegen sie 10-35 Yards neben den eingepassten Zeichnungen. Damit ersetzt
-- (vorher von Hand, raumweise, teils ungefaehr).
WeintCodex.DungeonPinRoom = {
    [2994] = {
        overseer_wrex = { -2875.8, 8886.4 },
        the_questioner = { -2836.3, 8762.7 },
        tidemistress_cazass = { -2970.0, 8796.5 },
        katerina_the_cleaner = { -2971.3, 8807.9 },
        blazeroar = { -2971.0, 8892.0 },
    },
    [2959] = {
        shade_of_the_archmage = { -263.0, -453.7 },
        fel_ancient = { -316.9, -229.2 },
        arcane_anomaly = { -309.1, -27.0 },
        mana_devourer = { -428.2, -104.7 },
        arcanic_enigma = { -147.2, -253.7 },
        unstable_sentinel = { -209.0, -318.0 },
        atrexis = { -308.0, -281.1 },
        lyn_the_ignored = { -95.1, -272.9 },
    },
    [2998] = {
        saltspine = { 2100.3, 3784.2 },
        relic_guardian = { 1878.9, 4023.3 },
        shadetooth = { 1859.3, 3868.6 },
        -- MapUtils kennt ihn nicht: OneForAll 6.6.0 (Data/DungeonMaps.lua, dort
        -- selbst "approximate"), Leinwand-Yards minus 17066,67 = Lageplan.
        highland_horror = { 1636.8, 3797.5, true },
    },
    -- OneForAll 6.6.0 (Data/DungeonMaps.lua, Karten aus Forever Simple World
    -- Map; GPL-3.0, nur Daten): Leinwand-Yards minus 17066,67. Gegenprobe an
    -- Alcaz: 12-15 Yards neben MapUtils.
    [3001] = {
        nanaya = { 1601.0, 5834.1 },
        snowtalon = { 817.0, 5478.3 },
        cinder = { 854.9, 5869.8 },
        bolt = { 1243.0, 5830.0 },
    },
}
