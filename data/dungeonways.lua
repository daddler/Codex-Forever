--------------------------------------------------
-- WeintCodex :: Dungeonkarten - Eingaenge, Treppen, Zusatzorte (1.1.29.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_dungeonways.py - nicht von Hand
-- aendern. Herkunft (nur fuer Betreuer): Lagen aus Naowh Forever Dungeon
-- Journal, per Bildabgleich auf unsere Ebenen gerechnet; nur die Tatsache,
-- wo etwas liegt. Art `community`. Eine Instanz, die hier fehlt, hat keinen
-- BEKANNTEN Eingang - nicht "keinen".
--
--   ENTRANCES[Instanz] = { { Ebene, x, y }, ... }           x, y 0..1 ab oben links
--   STAIRS[Instanz]    = { { Ebene, x, y, Zielebene, Schluessel oder nil }, ... }
--   ALSO[Instanz]      = { { Dungeon, Boss, Ebene, x, y }, ... }  Boss kann auch hier stehen
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.DungeonWays = {
    SOURCE = { kind = "community" },
    ENTRANCES = {
        [33] = {
            { 1, 0.7050, 0.6050 },
        },
        [34] = {
            { 1, 0.5000, 0.8150 },
        },
        [36] = {
            { 1, 0.2950, 0.1351 },
        },
        [43] = {
            { 1, 0.4651, 0.5891 },
        },
        [47] = {
            { 1, 0.7140, 0.8400 },
        },
        [48] = {
            { 1, 0.4560, 0.1100 },
        },
        [70] = {
            { 1, 0.6830, 0.7260 },
        },
        [90] = {
            { 1, 0.6420, 0.2780 },
        },
        [189] = {
            { 1, 0.8410, 0.8310 },
            { 2, 0.1300, 0.2450 },
        },
        [229] = {
            { 5, 0.3743, 0.3263 },
        },
        [230] = {
            { 1, 0.3320, 0.7940 },
        },
        [289] = {
            { 1, 0.1800, 0.7090 },
        },
        [349] = {
            { 1, 0.7680, 0.6600 },
        },
        [389] = {
            { 1, 0.6100, 0.0751 },
        },
        [2959] = {
            { 2, 0.1843, 0.8455 },
        },
        [2970] = {
            { 1, 0.8460, 0.5210 },
        },
        [2994] = {
            { 1, 0.3530, 0.1600 },
        },
        [2998] = {
            { 1, 0.8902, 0.2608 },
        },
        [2999] = {
            { 1, 0.6160, 0.2166 },
        },
        [3039] = {
            { 1, 0.2050, 0.8069 },
        },
        [3065] = {
            { 1, 0.5120, 0.9479 },
        },
    },
    STAIRS = {
        [2974] = {
            { 1, 0.7100, 0.3280, 2 },
            { 1, 0.7870, 0.5120, 3 },
            { 2, 0.5780, 0.7910, 1 },
            { 3, 0.3130, 0.2980, 4 },
            { 4, 0.6540, 0.6750, 5 },
            { 5, 0.6510, 0.3290, 6 },
        },
        [2994] = {
            { 1, 0.3300, 0.5520, 2, 263992 },
        },
    },
    ALSO = {
        [34] = {
            { "the_stockade", "bruegal", 1, 0.3810, 0.2401 },
            { "the_stockade", "bruegal", 1, 0.6150, 0.2510 },
            { "the_stockade", "bruegal", 1, 0.6160, 0.4830 },
            { "the_stockade", "targorr", 1, 0.3130, 0.4051 },
            { "the_stockade", "targorr", 1, 0.4990, 0.2421 },
            { "the_stockade", "targorr", 1, 0.5780, 0.5520 },
        },
        [48] = {
            { "blackfathom_deeps", "lorgus_jett", 2, 0.3540, 0.4830 },
            { "blackfathom_deeps", "lorgus_jett", 2, 0.3850, 0.1941 },
            { "blackfathom_deeps", "lorgus_jett", 2, 0.4420, 0.2311 },
        },
    },
}
