--------------------------------------------------
-- WeintCodex :: Quests auf den Dungeonkarten (1.1.19.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_dungeonquestpins.py - nicht von Hand
-- aendern; neu erzeugen.
--
-- HERKUNFT `community` (nur fuer Betreuer: Naowh Forever, nur die Lage
-- und welche Quests dort beginnen, enden oder etwas benutzen; per
-- Bildabgleich auf unsere Ebenen gelegt wie data/dungeonpins.lua).
-- Der Status (offen, im Questlog, abgabebereit, erledigt) kommt nur vom
-- Client (ui/dungeonmap.lua) - der Bestand sagt nur, WO.
--
-- [Instanz] = { { Ebene, x, y, NPC (negativ: Objekt), Name (englisch),
--                 beginnt, beendet, benutzen }, ... }  (x, y: 0..1)
-- Questlisten: Nummern fuer beide Fraktionen, a = { } nur Allianz,
-- h = { } nur Horde.
--------------------------------------------------
WeintCodex = WeintCodex or {}
WeintCodex.DungeonQuestPins = {
    [33] = {
        { 4, 0.4510, 0.5380, -36738, "The Book of Ur", {}, {}, { h = { 1013 } } },
    },
    [47] = {
        { 1, 0.3760, 0.3240, 4508, "Willix the Importer", { 1144 }, { 1144 }, {} },
        { 1, 0.3640, 0.3240, 4510, "Heralath Fallowbrook", { a = { 1142 } }, {}, {} },
    },
    [48] = {
        { 1, 0.2080, 0.7530, 4787, "Argent Guard Thaelrid", { a = { 1200 }, h = { 6561 } }, { 1198 }, {} },
    },
    [70] = {
        { 1, 0.5330, 0.6380, 6912, "Remains of a Paladin", { a = { 2201 }, h = { 2318 } }, { a = { 2200 }, h = { 2284 } }, {} },
        { 2, 0.5010, 0.3310, -131474, "Discs of Norgannon", { 2278, a = { 2279 }, h = { 2280 } }, { 2278 }, {} },
    },
    [90] = {
        { 1, 0.3990, 0.6160, -175085, "Sparklematic 5200 (third)", { 4602, 4606, 4604 }, { 4602, 4606, 4604 }, {} },
        { 1, 0.3710, 0.7190, -175084, "Sparklematic 5200 (second)", { 4601, 4605, 4603 }, { 4601, 4605, 4603 }, {} },
        { 1, 0.4520, 0.8770, -142487, "Sparklematic 5200", { 2951, 2952, 2953, a = { 2947 }, h = { 2949 } }, { 2951, 2952, 2953, 2945 }, {} },
        { 2, 0.7760, 0.7970, 7850, "Kernobee", { 2904 }, {}, {} },
    },
    [109] = {
        { 1, 0.5010, 0.3580, -148836, "Altar of Hakkar", {}, { 3446 }, {} },
        { 1, 0.7190, 0.8029, -148512, "Essence Font", {}, { 3373 }, {} },
    },
    [129] = {
        { 1, 0.4690, 0.2230, -152097, "Belnistrasz's Brazier", {}, { 3525 }, {} },
        { 1, 0.7750, 0.1520, 8516, "Belnistrasz", { 3523, 3525 }, { 3523 }, {} },
    },
    [189] = {
        { 1, 0.7190, 0.5140, 3981, "Vorrel Sengutz", { h = { 1051 } }, {}, {} },
    },
    [229] = {
        { 5, 0.4630, 0.4190, 10299, "Vaelan", { 4742, 4743 }, { 4742, 4743 }, {} },
        { 5, 0.4320, 0.4400, 10799, "Warosh", { 4867 }, { 4867 }, {} },
        { 7, 0.3350, 0.4440, -179880, "Drakkisath's Brand", {}, { 7761 }, {} },
        { 7, 0.3670, 0.3730, -175124, "Rookery Egg", {}, {}, { 4735, 4734 } },
        { 7, 0.4860, 0.3960, 10740, "Awbee", { 5160 }, {}, {} },
    },
    [230] = {
        { 1, 0.5090, 0.8440, 9020, "Commander Gor'shak", { h = { 3982, 4001 } }, { h = { 3981, 3982 } }, {} },
        { 1, 0.5210, 0.8440, 9021, "Kharan Mighthammer", { a = { 4342, 4361 } }, { a = { 4341, 4342 } }, {} },
        { 1, 0.5320, 0.9280, 9023, "Marshal Windsor", { a = { 4242, 4282, 4322 } }, { a = { 4241, 4264, 4282 } }, {} },
        { 2, 0.5510, 0.3310, -164869, "The Spectral Chalice", { 4083 }, { 4083 }, {} },
        { 2, 0.6150, 0.9500, -164689, "Statue of Franclorn Forgewright", {}, { 3802 }, {} },
        { 2, 0.4970, 0.6170, 9500, "Mistress Nagmara", { 4201 }, { 4201 }, {} },
        { 2, 0.5030, 0.6010, 9503, "Private Rocknot", { 4295 }, { 4295 }, {} },
    },
    [329] = {
        { 1, 0.2810, 0.7490, -176245, "Scarlet Archive", {}, {}, { 5251 } },
        { 2, 0.4140, 0.2580, -176631, "Menethil's Gift", { 5464 }, { 5463 }, {} },
        { 2, 0.6780, 0.7289, 10917, "Aurius", { 5122, 5125 }, { 5122, 5125 }, {} },
    },
    [349] = {
        { 1, 0.0750, 0.8420, -178965, "Scepter of Celebras object", {}, {}, { 7046 } },
    },
    [389] = {
        { 1, 0.6180, 0.3871, 11834, "Maur Grimtotem's corpse", { h = { 5724 } }, { h = { 5722 } }, {} },
    },
    [2974] = {
        { 4, 0.4310, 0.4450, -570888, "Totem of Ursol", {}, {}, { 92066 } },
        { 5, 0.4740, 0.5130, -570890, "Totem of Ursoc", {}, {}, { 92066 } },
    },
    [3039] = {
        { 1, 0.6910, 0.4930, 259256, "Tunk", { a = { 94980 }, h = { 94973 } }, {}, {} },
        { 1, 0.4300, 0.4950, 268423, "Zalfan Moonshadow", {}, {}, { 96771 } },
    },
    [3065] = {
        { 1, 0.4270, 0.6456, 265002, "Ghostly Attendant", { 96395 }, { 96395 }, {} },
    },
}
