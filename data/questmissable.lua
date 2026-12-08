-- Erzeugt von .github/scripts/import_questmissable.py - nicht von Hand aendern.
-- Dungeonquests, die sich schliessen, sobald eine andere erledigt ist (Vorquest
-- der anderen oder sich gegenseitig ausschliessend). OneForAll (GPL-3.0, nur
-- Daten), dort aus QuestieDB 83878a6 (2026-12-07) (tools/questie/load.lua). Art `community`.
-- [Quest] = { schliessende Quest, ... }
WeintCodex = WeintCodex or {}
WeintCodex.QuestMissable = {
    [1198] = { 1200 },
    [2398] = { 2240 },
    [2769] = { 2770 },
    [2861] = { 2846 },
    [2951] = { 4601, 4602 },
    [4766] = { 4764 },
    [5305] = { 5306, 5307, 8869 },
    [5306] = { 5305, 5307 },
    [5307] = { 5305, 5306 },
    [6562] = { 6563 },
    [7029] = { 7041 },
    [7041] = { 7029 },
    [7064] = { 7065 },
    [7065] = { 7064 },
    [7068] = { 7070 },
    [7070] = { 7068 },
    [7643] = { 97182 },
    [7647] = { 97185 },
    [7668] = { 8258 },
    [8258] = { 7668, 97169 },
    [8415] = { 8414 },
    [8417] = { 8423 },
    [92458] = { 96984 },
    [95189] = { 95204 },
    [95204] = { 95189 },
    [95737] = { 95647 },
    [96984] = { 92458 },
    [97169] = { 8258 },
}
