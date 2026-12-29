--------------------------------------------------
-- WeintCodex :: Unterzonen je Ebene der Dungeonkarte (1.1.30.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_dungeonfloors.py - nicht von Hand
-- aendern. Namen aus dem Client (Art `classic`): was das Spiel an der
-- Minikarte anzeigt, englisch und deutsch, klein geschrieben ohne
-- Artikel davor. Fehlt eine Ebene, sagt die Unterzone nichts ueber sie.
--   [Instanz] = { [Ebene] = { de = Name der Ebene, "name", ... } }
-- Gelesen von ui/dungeonfloor.lua.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.DungeonFloors = {
    [36] = {
        [2] = { de = "Ironcladbucht", "eiserne bucht", "ironclad cove", "ironcladbucht" },
    },
    [48] = {
        [1] = { de = "Der Teich von Ask'ar", "pool of ask'ar", "teich von ask'ar" },
        [2] = { de = "Mondschreinsanktum", "mondschreinsanktum", "moonshrine sanctum" },
        [3] = { de = "Der vergessene Teich", "forgotten pool", "vergessene teich" },
    },
    [70] = {
        [1] = { de = "Halle der Bewahrer", "hall of the keepers", "halle der bewahrer" },
        [2] = { de = "Khaz'goroths Sitz", "khaz'goroth's seat", "khaz'goroths sitz" },
    },
    [90] = {
        [1] = { de = "Die Halle der Zahnräder", "hall of gears", "halle der zahnräder" },
        [2] = { de = "Der Schlafsaal", "dormitory", "schlafsaal" },
        [3] = { de = "Startrampe", "launch bay", "startrampe" },
        [4] = { de = "Tüftlerhof", "tinkers' court", "tüftlerhof" },
    },
    [189] = {
        [2] = { de = "Die Bibliothek", "bibliothek", "library" },
    },
    [229] = {
        [1] = { de = "Tazz'Alor", "tazz'alor" },
        [2] = { de = "Skitterwebtunnel", "skitterweb tunnels", "skitterwebtunnel" },
        [3] = { de = "Hordemar", "hordemar", "hordemar city" },
        [4] = { de = "Halle der Blackhand", "hall of blackhand", "halle der blackhand", "schwarzfausthalle" },
        [5] = { de = "Halycons Hort", "halycon's lair", "halycons hort" },
        [6] = { de = "Kammer der Schlachten", "chamber of battle", "kammer der schlachten" },
        [7] = { de = "Stadion von Blackrock", "blackrock stadium", "schwarzfelsstadion", "stadion von blackrock" },
    },
    [230] = {
        [1] = { de = "Gefängnisblock", "detention block", "gefängnisblock" },
        [2] = { de = "Die Schattenschmiede", "schattenschmiede", "shadowforge city" },
    },
    [289] = {
        [1] = { de = "Das Reliquiarium", "reliquary", "reliquiarium" },
        [2] = { de = "Kammer der Beschwörung", "chamber of summoning", "kammer der beschwörung" },
        [4] = { de = "Arbeitszimmer des Direktors", "arbeitszimmer des direktors", "headmaster's study" },
    },
    [329] = {
        [1] = { de = "Haupttor", "athenaeum", "crimson throne", "crusaders' square", "festival lane", "feststraße", "fußsoldaten-waffenkammer", "galerie der schätze", "hall of lights", "halle der lichter", "haupttor", "hoard", "hort", "king's square", "kreuzzüglerplatz", "königsplatz", "main gate", "market row", "marktgasse", "purpurthron", "scarlet bastion", "scharlachrote bastion" },
        [2] = { de = "Dienstboteneingang", "bediensteteneingang", "elders' square", "gauntlet", "schlachthaus", "schlächterplatz", "service entrance", "slaughter house", "slaughter square", "spießrutenlauf", "Ältestenplatz" },
    },
    [349] = {
        [2] = { de = "Zaetars Grab", "zaetar's grave", "zaetars grab" },
    },
    [469] = {
        [1] = { de = "Dragonmaw-Garnison", "dragonmaw garrison", "dragonmaw-garnison" },
        [2] = { de = "Hallen des Zwists", "hallen des zwists", "halls of strife" },
        [4] = { de = "Nefarians Unterschlupf", "nefarian's lair", "nefarians unterschlupf" },
    },
}
