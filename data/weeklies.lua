--------------------------------------------------
-- WeintCodex :: Wochenquests auf Stufe 60 (1.0.13.0, ueberarbeitet 1.0.14.0)
--------------------------------------------------
-- Wunsch: "wo die Weeklys sind und wo ich ueberhaupt hin muss" - und
-- (1.0.14.0) "es sind nicht immer alle drei gleichzeitig vorhanden".
-- Abgeglichen mit den Daten der Addons vom 01.12.2026 (nur Fakten, `community`):
--   * OneForAll 6.6.0 (Data/QuestPins.lua): Pix Xizzix vergibt 83934,
--     96075, 96076, 96088; Wizzik Dustfizz 96912-96915.
--   * MapUtils (data/forever/questgivers.lua): Ziele der Quests; dort nur
--     96075/96076 beim Goblin - 96088 ist neuer.
--   * Naowh Forever (DiscoveryData/Quests.lua): kennt zur Zeit nur EINE
--     "Gefragt"-Quest (96076) und EINE "Feld der Ehre" (96912) - es wird
--     also je Woche eine angeboten, nicht alle. Belohnung Undermine-Beutel
--     (271994, OneForAll). Utilities/UndermineReal: der angelaufene
--     Undermine-Real (226404) faellt einmal am Tag je Boss bei 56 Bossen
--     der Dungeons ab 55 - fuer "Her mit dem Geld!" (83934).
--   * 1.1.34.0 (Bild eines Spielers): 96087 "Gefragt: Seuchenaufzeichnungen"
--     fehlte ueberall ausser in QuestItemCleanerForever 0.5.11 (Gegenstaende
--     272023-272025); wer sie fallen laesst, aus der Datenbank von wowsims.
--     Der Name kommt vom Client. Dazu Woche 5 und 6 von "Feld der Ehre"
--     (Questdatenbank, ohne Ziele). WeintCodex.WeeklyQuestFacts traegt nach,
--     was data/questdb.lua (erzeugt) nicht kennt.
-- Welche Quest gerade angeboten wird, sagt erst das Spiel (Questlog oder
-- erledigt). Die Saetze hier selbst geschrieben.
--   { title, giver, pick = "one"|"all", quests = { { id, goal = Satz } }, note }
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.Weeklies = {
    { title = "Gefragt", giver = 227853, pick = "one", reward = 271994, kind = "PvE",
      note = "Jede Woche bietet der Goblin nur eine dieser Quests an – welche, siehst du bei ihm. Je drei Gegenstände von drei Endbossen; Belohnung ein Undermine-Beutel.",
      quests = {
        { id = 96075, goal = "Je ein Gegenstand von General Drakkisath, Oberanführer Wyrmthalak und Imperator Dagran Thaurissan." },
        { id = 96076, goal = "Je ein Gegenstand von Alzzin dem Wildformer, Prinz Tortheldrin und König Gordok im Düsterbruch." },
        { id = 96087, goal = "Je ein Gegenstand von Dunkelmeister Gandling in Scholomance sowie Baron Totenschwur und Balnazzar in Stratholme." },
        { id = 96088, goal = "Je ein Gegenstand von Eranikus' Schemen, Varrox Bleakhoof und Nanaya." },
      } },
    { title = "Feld der Ehre", giver = 267525, pick = "one", kind = "PvP",
      note = "Die PvP-Wochenquest – jede Woche eine andere, reihum. Den Geber findest du in Gadgetzan, nicht beim Goblin in Beutebucht.",
      quests = {
        { id = 96912, goal = "10 Duelle gewinnen." },
        { id = 96913, goal = "3 Schlachten in der Kriegshymnenschlucht abschließen." },
        { id = 96914, goal = "25 Spieler der anderen Fraktion in der Kriegshymnenschlucht besiegen." },
        { id = 96915, goal = nil },
        { id = 96916, goal = nil },
        { id = 96917, goal = nil },
        { id = 96918, goal = nil },
        { id = 96919, goal = nil },
      } },
    { title = "Her mit dem Geld!", giver = 227853, pick = "all", cost = 226404, kind = "PvE",
      note = "Kostet einen angelaufenen Undermine-Real. Den lässt jeder der 56 Bosse in Schwarzfelstiefen, Unterer und Oberer Schwarzfelsspitze, Düsterbruch, Scholomance und Stratholme einmal am Tag fallen – nach dem Kampf die Leiche plündern.",
      quests = { { id = 83934, goal = "Einen angelaufenen Undermine-Real abgeben." } } },
}

-- Fehlt in der erzeugten Questdatenbank: { name, items = { { Gegenstand, Dungeon,
-- Boss, NPC, ... } }, like = Quest derselben Reihe, deren Stufe/Geber gilt }.
WeintCodex.WeeklyQuestFacts = {
    [96087] = { name = "Gefragt: Seuchenaufzeichnungen", like = 96088, items = {
        { 272023, "scholomance", "darkmaster_gandling", 1853 },
        { 272024, "stratholme", "baron_rivendare", 10440 },
        { 272025, "stratholme", "balnazzar", 10812, 10813 },
    } },
}

-- Bosse, die einmal am Tag einen Undermine-Real fallen lassen (NPC-Nummern).
WeintCodex.UndermineRealBosses = {
    9056, 9017, 9537, 9502, 9033, 8983, 9156, 9938, 9019, 9196, 9236, 9237, 10596, 10584,
    10268, 10220, 9568, 9816, 10429, 10430, 10363, 14354, 14327, 13280, 11490, 11492, 11501,
    11489, 11487, 11488, 11496, 11486, 10433, 10432, 11261, 10505, 10901, 10504, 10507, 10502,
    10506, 1853, 10503, 11622, 10508, 10516, 11143, 10808, 10997, 10811, 10435, 10437, 10438,
    10436, 10439, 10440,
}
