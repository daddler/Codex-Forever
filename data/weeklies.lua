--------------------------------------------------
-- WeintCodex :: Wochenquests auf Stufe 60 (1.0.13.0)
--------------------------------------------------
-- Wunsch: "wo die Weeklys sind und wo ich ueberhaupt hin muss". Quests,
-- Geber, Lage und Zielgegenstaende stehen schon in data/questdb.lua (Art
-- `community`); welcher Boss einen Gegenstand fallen laesst, ebenda, der
-- Dungeon dazu aus data/boss_npcs.lua. Dass diese Quests woechentlich sind,
-- sagen Spielerberichte (Stand November 2026, `community`) - der Client sagt
-- nur, ob sie diese Woche erledigt sind. Die Saetze hier selbst geschrieben.
--   { quests = { Quest, ... }, giver = NPC, kind = "pve"/"pvp", note = Satz }
--   quests mit mehreren Nummern: eine davon wird angeboten (wechselt).
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.Weeklies = {
    { quests = { 96075, 96076, 96088 }, giver = 227853, kind = "pve",
      note = "Je Woche bietet der Goblin eine dieser Quests an: drei Gegenstände von drei Endbossen. Belohnung laut Spielern ein Beutel mit Gold." },
    { quests = { 96912, 96913, 96914, 96915 }, giver = 267525, kind = "pvp",
      note = "Die PvP-Wochenquest – Schlachtfelder spielen. Die Woche (1 bis 4) wechselt reihum." },
}
