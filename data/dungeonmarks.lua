--------------------------------------------------
-- WeintCodex :: Hinweise auf den Dungeonkarten (von Hand gepflegt)
--------------------------------------------------
-- Keine Bosse, sondern Dinge, die man in einer Reihenfolge benutzen muss.
--
-- Tempel von Atal'Hakkar, sechs Atal'ai-Statuen (Objekte 148830-148835)
-- um die Grube im Hauptraum: Reihenfolge S, N, SW, SO, NW, NO, die
-- Richtung von der Grube aus gesehen. HERKUNFT `community`: Wowhead
-- (Altar von Hakkar, Objekt 148836), Icy Veins und wow.gg nennen
-- dieselbe Folge; gegengeprueft am 09.12.2026.
-- LAGE NICHT GEMESSEN: Wowhead und Questie kennen fuer die Statuen keine
-- Koordinaten ("location unknown"). Die Punkte stehen in der genannten
-- Himmelsrichtung um den Punkt von Atal'alarion (Mitte der Grube,
-- data/dungeonpins.lua); der Tooltip sagt das ("ungefaehr").
--
-- [Instanz] = { { dungeon, boss, Ebene, x, y, Nummer, Text }, ... }
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.DungeonMarks = {
    [109] = {
        { "sunken_temple", "atalalarion", 1, 0.4990, 0.5450, 1, "Statue 1: Süden" },
        { "sunken_temple", "atalalarion", 1, 0.4990, 0.3650, 2, "Statue 2: Norden" },
        { "sunken_temple", "atalalarion", 1, 0.4350, 0.5100, 3, "Statue 3: Südwesten" },
        { "sunken_temple", "atalalarion", 1, 0.5630, 0.5100, 4, "Statue 4: Südosten" },
        { "sunken_temple", "atalalarion", 1, 0.4350, 0.4000, 5, "Statue 5: Nordwesten" },
        { "sunken_temple", "atalalarion", 1, 0.5630, 0.4000, 6, "Statue 6: Nordosten" },
    },
}
