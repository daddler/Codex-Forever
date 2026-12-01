-- Erzeugt von .github/scripts/import_favorcrates.py - nicht von Hand aendern.
-- Kisten fuer die Haendlergunst: Fuellungen aus Naowh Forever (Client), Gunst
-- aus OneForAll (von Spielern gemeldet, `community`). Eine Fuellung reicht.
-- { Kiste, Stufe 1-4, g(esammelt)/c(hergestellt), Gunst, Name, { {Gegenstand, Anzahl}, ... } }
WeintCodex = WeintCodex or {}
WeintCodex.FavorCrates = {
    CURRENCY = 3402,
    SOURCE = { kind = "community", label = "Gunst je Kiste: von Spielern gesammelt" },
    { 248682, 1, "g", 5, "Apprentice Herbs", { { 2447, 20 }, { 765, 20 }, { 2449, 10 }, { 785, 10 }, { 2450, 10 } } },
    { 248683, 1, "g", 5, "Apprentice Ore", { { 2770, 20 }, { 2771, 20 } } },
    { 248684, 1, "g", 5, "Apprentice Textiles", { { 2589, 40 }, { 2318, 20 } } },
    { 248685, 1, "g", 5, "Apprentice Curiosities", { { 10940, 20 }, { 10939, 4 }, { 10978, 6 }, { 11084, 2 } } },
    { 248686, 2, "g", 10, "Journeyman Herbs", { { 3820, 10 }, { 2453, 10 }, { 3355, 10 }, { 3369, 10 }, { 3356, 10 } } },
    { 248687, 2, "g", 10, "Journeyman Ore", { { 2775, 10 }, { 2772, 20 } } },
    { 248688, 2, "g", 10, "Journeyman Textiles", { { 2592, 20 }, { 4306, 40 }, { 2319, 20 } } },
    { 248689, 2, "g", 10, "Journeyman Curiosities", { { 11083, 20 }, { 11082, 4 }, { 11138, 6 }, { 11139, 2 } } },
    { 248690, 3, "g", 15, "Earthly Expert Herbs", { { 3357, 20 }, { 3818, 10 }, { 3821, 10 }, { 3358, 10 } } },
    { 248691, 3, "g", 15, "Flowering Expert Herbs", { { 3819, 10 }, { 4625, 10 }, { 8831, 20 }, { 8836, 10 } } },
    { 248692, 3, "g", 15, "Expert Ore", { { 2776, 10 }, { 3858, 20 } } },
    { 248693, 3, "g", 15, "Expert Textiles", { { 4338, 40 }, { 4234, 20 } } },
    { 248694, 3, "g", 15, "Expert Curiosities", { { 11137, 20 }, { 11135, 4 }, { 11177, 6 }, { 11178, 2 } } },
    { 248695, 4, "g", 20, "Earthly Artisan Herbs", { { 13464, 10 }, { 8838, 20 }, { 8839, 10 }, { 8845, 10 }, { 8846, 10 } } },
    { 248696, 4, "g", 20, "Flowering Artisan Herbs", { { 13463, 20 }, { 13465, 20 }, { 13466, 20 }, { 13467, 20 } } },
    { 248697, 4, "g", 20, "Artisan Ore", { { 7911, 10 }, { 10620, 20 }, { 11370, 20 } } },
    { 248698, 4, "g", 20, "Artisan Textiles", { { 14047, 40 }, { 4304, 20 }, { 8170, 20 } } },
    { 248699, 4, "g", 20, "Artisan Curiosities", { { 11176, 20 }, { 11175, 4 }, { 14343, 6 }, { 14344, 2 } } },
    { 248702, 1, "c", 10, "Apprentice Fabrics", { { 4231, 2 }, { 2996, 20 } } },
    { 248703, 1, "c", 10, "Apprentice Ingots", { { 2840, 20 }, { 3576, 20 }, { 2841, 10 } } },
    { 248704, 1, "c", 10, "Apprentice Parts", { { 4359, 16 }, { 4361, 16 }, { 4363, 4 } } },
    { 248705, 2, "c", 20, "Journeyman Fabrics", { { 2997, 6 }, { 4305, 10 }, { 4233, 2 } } },
    { 248706, 2, "c", 20, "Journeyman Ingots", { { 2842, 10 }, { 3575, 20 } } },
    { 248707, 2, "c", 20, "Journeyman Parts", { { 4371, 8 }, { 4375, 7 }, { 4382, 4 }, { 10558, 45 } } },
    { 248708, 3, "c", 30, "Expert Fabrics", { { 4339, 8 }, { 4236, 2 } } },
    { 248709, 3, "c", 30, "Expert Ingots", { { 3860, 20 }, { 3859, 15 }, { 3577, 10 } } },
    { 248710, 3, "c", 30, "Expert Parts", { { 4387, 8 }, { 10559, 5 }, { 10560, 12 }, { 10561, 5 } } },
    { 248711, 4, "c", 40, "Artisan Fabrics", { { 14048, 8 }, { 8172, 2 } } },
    { 248712, 4, "c", 40, "Artisan Ingots", { { 11371, 2 }, { 6037, 10 }, { 12359, 20 } } },
    { 248713, 4, "c", 40, "Artisan Parts", { { 15994, 5 }, { 18631, 5 }, { 16000, 2 } } },
}
