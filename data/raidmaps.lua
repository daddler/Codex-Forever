--------------------------------------------------
-- WeintCodex :: Karten der Forever-Schlachtzuege (Bildnummern des Clients)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_raidmaps.py - nicht von Hand aendern.
-- HERKUNFT (nur fuer Betreuer): MapUtils 1.10.110 (GPL-3.0),
-- data/forever/instances.lua - nur Zahlen: welche Kachel des Clients an
-- welcher Stelle einer Ebene liegt. Art `community`. Die Bilder liegen im
-- Client; WeintCodex liefert keines aus. Laesst sich eine Kachel nicht
-- setzen, zeigt ui/dungeonmap.lua keine Karte (nie ein gruenes Rechteck).
--   MAPS[Instanz] = { name, floors = { { name, w, h, flip = 180 Grad,
--       place = { { Bildnummer, x, y, Breite, Hoehe }, ... } } } }
-- Ergaenzt WeintCodex.DungeonMapData.MAPS, ersetzt dort nichts.
-- Bosspunkte aus shared/InstancePins/instance_map_pins.lua derselben
-- Fassung (nur Lage + NPC-Nummer, ueber die NPC-Nummer in data/raids.lua
-- dem Boss zugeordnet; Lage `community`, im Spiel nicht geprueft):
--   WeintCodex.RaidPins[Instanz] = { { Schlachtzug, Boss, Ebene, x, y, "n" }, ... }
-- Getrennt von WeintCodex.DungeonPins: dort ist Feld 1 ein Dungeon.
-- Ebenen mit `files`: Zeichnungen von Santiago Reyes (media/dungeonmaps/,
-- seine Erlaubnis und Bedingungen in data/dungeonmaps_forever.lua; Nennung
-- unter der Karte, Wasserzeichen unveraendert), vor den Kacheln des Clients.
--------------------------------------------------

WeintCodex = WeintCodex or {}
local PATH = "Interface\\AddOns\\WeintCodex\\media\\dungeonmaps\\"
WeintCodex.RaidMapData = {
    SOURCE = { kind = "community", label = "Kartenkacheln des Spiels, von Spielern zusammengestellt" },
    MAPS = {
        [2981] = { name = "Hyjalgipfel", raid = true, floors = {
            { name = "Hyjalgipfel", files = { PATH .. "2981_a", PATH .. "2981_b" }, h = 683, credit = "Karte: Santiago Reyes – Atlas de Azeroth: Forever" },
            { name = "Das Unterholz", files = { PATH .. "2981_3_a", PATH .. "2981_3_b" }, h = 683, credit = "Karte: Santiago Reyes – Atlas de Azeroth: Forever" },
            { name = "Die Smaragdgrüne Vorkammer", files = { PATH .. "2981_4_a", PATH .. "2981_4_b" }, h = 683, credit = "Karte: Santiago Reyes – Atlas de Azeroth: Forever" },
            { name = "Die Traumgebundene Spitze", files = { PATH .. "2981_2_a", PATH .. "2981_2_b" }, h = 683, credit = "Karte: Santiago Reyes – Atlas de Azeroth: Forever" },
            { name = "Hyjalgipfel", w = 1280, h = 1024, credit = "Gelände aus den Kartenbildern des Spiels", place = {
                { 7268890, 0, 0, 256, 256 },
                { 7268892, 256, 0, 256, 256 },
                { 7268950, 512, 0, 256, 256 },
                { 7268952, 768, 0, 256, 256 },
                { 7268954, 1024, 0, 256, 256 },
                { 7268898, 0, 256, 256, 256 },
                { 7268900, 256, 256, 256, 256 },
                { 7268956, 512, 256, 256, 256 },
                { 7268958, 768, 256, 256, 256 },
                { 7268960, 1024, 256, 256, 256 },
                { 7268906, 0, 512, 256, 256 },
                { 7268908, 256, 512, 256, 256 },
                { 7268962, 512, 512, 256, 256 },
                { 7268964, 768, 512, 256, 256 },
                { 7268966, 1024, 512, 256, 256 },
                { 7268914, 0, 768, 256, 256 },
                { 7268916, 256, 768, 256, 256 },
                { 7268968, 512, 768, 256, 256 },
                { 7268970, 768, 768, 256, 256 },
                { 7268972, 1024, 768, 256, 256 },
            } },
            { name = "Das Unterholz", w = 2752, h = 1230, credit = "Gelände aus den Kartenbildern des Spiels", place = {
                { 8415710, 0, 768, 256, 256 },
                { 8415714, 256, 768, 256, 256 },
                { 8415717, 512, 768, 256, 256 },
                { 8415719, 768, 768, 256, 256 },
                { 8415721, 1024, 768, 256, 256 },
                { 8415723, 0, 512, 256, 256 },
                { 8415725, 256, 512, 256, 256 },
                { 8415727, 512, 512, 256, 256 },
                { 8415729, 768, 512, 256, 256 },
                { 8415731, 1024, 512, 256, 256 },
                { 8415733, 0, 256, 256, 256 },
                { 8415735, 256, 256, 256, 256 },
                { 8415737, 512, 256, 256, 256 },
                { 8415739, 768, 256, 256, 256 },
                { 8415741, 1024, 256, 256, 256 },
                { 8415743, 0, 0, 256, 256 },
                { 8415745, 256, 0, 256, 256 },
                { 8415747, 512, 0, 256, 256 },
                { 8415749, 768, 0, 256, 256 },
                { 8415751, 1024, 0, 256, 256 },
                { 8111052, 1933, 973, 256, 256 },
                { 8415656, 2189, 973, 256, 256 },
                { 8111054, 1677, 717, 256, 256 },
                { 8111056, 1933, 717, 256, 256 },
                { 8415667, 2189, 717, 256, 256 },
                { 8415673, 2445, 717, 256, 256 },
                { 8415676, 1677, 461, 256, 256 },
                { 8415680, 1933, 461, 256, 256 },
                { 8415684, 2189, 461, 256, 256 },
                { 8415693, 1677, 205, 256, 256 },
                { 8415698, 1933, 205, 256, 256 },
                { 8415701, 2189, 205, 256, 256 },
                { 8111042, 2240, 531, 256, 256 },
                { 8111044, 2496, 531, 256, 256 },
                { 8111046, 2240, 275, 256, 256 },
                { 8111048, 2496, 275, 256, 256 },
                { 8111122, 1213, 539, 256, 256 },
                { 8111124, 1469, 539, 256, 256 },
                { 8111132, 1213, 283, 256, 256 },
                { 8111134, 1469, 283, 256, 256 },
            } },
            { name = "Die Smaragdgrüne Vorkammer", w = 843, h = 768, flip = true, credit = "Gelände aus den Kartenbildern des Spiels", place = {
                { 8112652, 512, 0, 256, 256 },
                { 8112657, 256, 0, 256, 256 },
                { 8415383, 0, 0, 256, 256 },
                { 8112660, 512, 256, 256, 256 },
                { 8112665, 256, 256, 256, 256 },
                { 8415385, 0, 256, 256, 256 },
                { 8415387, 512, 512, 256, 256 },
                { 8415389, 256, 512, 256, 256 },
                { 8112669, 586, 159, 256, 256 },
            } },
            { name = "Die Traumgebundene Spitze", w = 1280, h = 1280, credit = "Gelände aus den Kartenbildern des Spiels", place = {
                { 7303510, 0, 0, 256, 256 },
                { 7303512, 256, 0, 256, 256 },
                { 7303570, 512, 0, 256, 256 },
                { 7303572, 768, 0, 256, 256 },
                { 7303574, 1024, 0, 256, 256 },
                { 7303518, 0, 256, 256, 256 },
                { 7303520, 256, 256, 256, 256 },
                { 7303578, 512, 256, 256, 256 },
                { 7303580, 768, 256, 256, 256 },
                { 7303582, 1024, 256, 256, 256 },
                { 7303622, 0, 512, 256, 256 },
                { 7303624, 256, 512, 256, 256 },
                { 7303682, 512, 512, 256, 256 },
                { 7303684, 768, 512, 256, 256 },
                { 7303686, 1024, 512, 256, 256 },
                { 7303630, 0, 768, 256, 256 },
                { 7303632, 256, 768, 256, 256 },
                { 7303690, 512, 768, 256, 256 },
                { 7303692, 768, 768, 256, 256 },
                { 7303694, 1024, 768, 256, 256 },
                { 7303638, 0, 1024, 256, 256 },
                { 7303640, 256, 1024, 256, 256 },
                { 7303698, 512, 1024, 256, 256 },
                { 7303700, 768, 1024, 256, 256 },
                { 7303702, 1024, 1024, 256, 256 },
            } },
        } },
        [3052] = { name = "Die Tiefengrabhügel", raid = true, floors = {
            { name = "Die Tiefengrabhügel", files = { PATH .. "3052_a", PATH .. "3052_b" }, h = 683, credit = "Karte: Santiago Reyes – Atlas de Azeroth: Forever" },
            { name = "Das Vor'danaargefängnis", files = { PATH .. "3052_2_a", PATH .. "3052_2_b" }, h = 683, credit = "Karte: Santiago Reyes – Atlas de Azeroth: Forever" },
            { name = "Die Schattenweite", files = { PATH .. "3052_3_a", PATH .. "3052_3_b" }, h = 683, credit = "Karte: Santiago Reyes – Atlas de Azeroth: Forever" },
            { name = "Die Tiefengrabhügel", w = 1024, h = 768, credit = "Gelände aus den Kartenbildern des Spiels", place = {
                { 7642971, 0, 0, 256, 256 },
                { 7642973, 256, 0, 256, 256 },
                { 7643021, 512, 0, 256, 256 },
                { 7643023, 768, 0, 256, 256 },
                { 7642977, 0, 256, 256, 256 },
                { 7642979, 256, 256, 256, 256 },
                { 7643025, 512, 256, 256, 256 },
                { 7643027, 768, 256, 256, 256 },
                { 7643055, 0, 512, 256, 256 },
                { 7643057, 256, 512, 256, 256 },
                { 7643089, 512, 512, 256, 256 },
                { 7643091, 768, 512, 256, 256 },
            } },
        } },
    },
}

WeintCodex.RaidPins = {
    [2981] = {
        { "hyjal_summit", "tracker_stillwind", 1, 0.151, 0.869, "n" },
        { "hyjal_summit", "elder_minderel", 1, 0.261, 0.934, "n" },
        { "hyjal_summit", "anara_chillwind", 1, 0.333, 0.703, "n" },
        { "hyjal_summit", "bandalar", 1, 0.401, 0.503, "n" },
        { "hyjal_summit", "old_gloomlurker", 1, 0.519, 0.272, "n" },
        { "hyjal_summit", "ancient_of_decay", 1, 0.586, 0.506, "n" },
        { "hyjal_summit", "time_lost_battalion", 1, 0.765, 0.503, "n" },
        { "hyjal_summit", "sylvesteris_dusksong", 1, 0.909, 0.501, "n" },
        { "hyjal_summit", "gharalis_the_abyssal", 2, 0.410, 0.395, "n" },
        { "hyjal_summit", "kathris_the_haunted", 2, 0.789, 0.760, "n" },
        { "hyjal_summit", "nythus_the_dreambound", 3, 0.579, 0.635, "n" },
        { "hyjal_summit", "council_of_thorns", 3, 0.632, 0.640, "n" },
        { "hyjal_summit", "the_wild_king", 4, 0.513, 0.535, "n" },
        { "hyjal_summit", "tracker_stillwind", 5, 0.195, 0.603, "n" },
        { "hyjal_summit", "elder_minderel", 5, 0.271, 0.631, "n" },
        { "hyjal_summit", "anara_chillwind", 5, 0.322, 0.492, "n" },
        { "hyjal_summit", "bandalar", 5, 0.374, 0.368, "n" },
        { "hyjal_summit", "old_gloomlurker", 5, 0.465, 0.227, "n" },
        { "hyjal_summit", "ancient_of_decay", 5, 0.514, 0.370, "n" },
        { "hyjal_summit", "time_lost_battalion", 5, 0.646, 0.368, "n" },
        { "hyjal_summit", "sylvesteris_dusksong", 5, 0.749, 0.364, "n" },
        { "hyjal_summit", "gharalis_the_abyssal", 6, 0.277, 0.454, "n" },
        { "hyjal_summit", "kathris_the_haunted", 6, 0.889, 0.471, "n" },
        { "hyjal_summit", "nythus_the_dreambound", 7, 0.480, 0.303, "n" },
        { "hyjal_summit", "council_of_thorns", 7, 0.548, 0.307, "n" },
        { "hyjal_summit", "the_wild_king", 8, 0.447, 0.597, "n" },
    },
    [3052] = {
        { "barrow_deeps", "well_of_sorrow", 1, 0.429, 0.294, "n" },
        { "barrow_deeps", "khalith_dreadspinner", 1, 0.598, 0.109, "n" },
        { "barrow_deeps", "deepscar_matriarch", 1, 0.601, 0.497, "n" },
        { "barrow_deeps", "amethrax", 1, 0.752, 0.478, "n" },
        { "barrow_deeps", "elder_tangleclaw", 1, 0.763, 0.787, "n" },
        { "barrow_deeps", "dellynar_songwood", 2, 0.379, 0.270, "n" },
        { "barrow_deeps", "ravus_and_darlissa", 2, 0.398, 0.840, "n" },
        { "barrow_deeps", "sonya_darkhallow", 3, 0.491, 0.591, "n" },
        { "barrow_deeps", "umbrinoth", 3, 0.494, 0.215, "n" },
        { "barrow_deeps", "well_of_sorrow", 4, 0.228, 0.373, "n" },
        { "barrow_deeps", "khalith_dreadspinner", 4, 0.370, 0.235, "n" },
        { "barrow_deeps", "deepscar_matriarch", 4, 0.388, 0.510, "n" },
        { "barrow_deeps", "amethrax", 4, 0.499, 0.510, "n" },
        { "barrow_deeps", "elder_tangleclaw", 4, 0.508, 0.740, "n" },
        { "barrow_deeps", "dellynar_songwood", 4, 0.543, 0.386, "n" },
        { "barrow_deeps", "ravus_and_darlissa", 4, 0.553, 0.640, "n" },
        { "barrow_deeps", "sonya_darkhallow", 4, 0.710, 0.346, "n" },
        { "barrow_deeps", "umbrinoth", 4, 0.712, 0.166, "n" },
    },
}

-- In den Bestand der Dungeonkarten einhaengen (nur, wo noch keine Karte steht).
do
    local D = WeintCodex.DungeonMapData
    if type(D) == "table" and type(D.MAPS) == "table" then
        for id, m in pairs(WeintCodex.RaidMapData.MAPS) do
            if not D.MAPS[id] then D.MAPS[id] = m end
        end
    end
end
