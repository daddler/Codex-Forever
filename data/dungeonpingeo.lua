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
WeintCodex.DungeonPinRoom = {
    [2994] = {
        overseer_wrex = { -2873, 8770 },          -- Achteck oben rechts
        the_questioner = { -2970, 8795 },         -- Achteck links
        tidemistress_cazass = { -2965, 8885 },    -- grosses Achteck unten links
        katerina_the_cleaner = { -2965, 8885 },   -- dasselbe, zweite Ebene
        blazeroar = { -2895, 8880 },              -- Achteck unten rechts
    },
    [2959] = {
        shade_of_the_archmage = { -400, -455 },   -- Violette Zitadelle
        fel_ancient = { -320, -250 },             -- Platz der Runenweber
        arcane_anomaly = { -295, -30 },           -- Krasus' Landeplatz
        mana_devourer = { -375, 55 },             -- Violette Festung
        arcanic_enigma = { -300, -110, true },
        unstable_sentinel = { -230, -300, true },
        atrexis = { -320, -240, true },           -- Unterwelt, unter der Stadt
        lyn_the_ignored = { -180, -420, true },   -- Unterwelt, Nordostende
    },
}
