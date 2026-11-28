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
