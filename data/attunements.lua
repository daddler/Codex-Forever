--------------------------------------------------
-- WeintCodex :: Einstimmungen und Schluessel
--------------------------------------------------
-- 1.0.7.0 (Wunsch nach dem Vergleich mit Naowh Forever "Attunements").
-- Je Zugang die Quest, die ihn gibt (Schluessel oder Einstimmung), je
-- Fraktion. Die Kette davor liest ui/attunements.lua aus der
-- Questdatenbank (data/questdb.lua: "alle vorher" / "eine vorher").
-- HERKUNFT `community`: Zugaenge und Quests wie in Classic, von Naowh
-- Forever 1.2.33 fuer Forever gefuehrt - nicht im Spiel gegengeprueft.
--   short = kurzer Name fuer die Uebersicht je Charakter (1.1.11.0)
--   key   = Gegenstand (Schluessel), falls es einen gibt
--   quest = Nummer, oder { A = Allianz, H = Horde }
--   leveling = true: ein Zugang beim Leveln, nicht fuer Stufe 60 - die
--              Endgame-Seite (modules/endgame.lua) laesst ihn weg (1.0.10.1);
--              seit 1.1.11.0 steht er dort in eigener Gruppe "Beim Leveln"
--   rep   = { faction, standing }: Ruf vor der Schlussquest (Stand vom Client)
--   steps = Schritte ohne Quest (kind = "kill"/"item", npc/item), wo eine
--           Quest fehlt - die Schritte MIT Quest zerlegt ui/attunements.lua
--           (AT.Steps) selbst aus der Questdatenbank
--   use   = was der Zugang oeffnet (Satz, selbst geschrieben)
--
-- 1.1.11.0 (Wunsch nach dem Addon Attune: "wie man die Voraussetzungen
-- erfuellt"): drei Zugaenge mehr. Belegt aus eigenen Bestaenden:
--   Kanalschluessel Dalaran 277507 - Belohnung von 92458 (Allianz) / 96984
--     (Horde) in data/questdb.lua (qi[277507]); Satz in data/dungeonkeys.lua.
--   Scharlachroter Schluessel 7146 - Truhe hinter Arkanist Doan (NPC 6487,
--     data/boss_npcs.lua); Satz in data/dungeonkeys.lua. Keine Quest.
--   Waessrige Quintessenz 17333 - Belohnung von 7486 (Herzog Hydraxis),
--     Rufbelohnung "Wohlwollend" bei den Hydraxianischen Wasserfuersten
--     (Fraktion 749, data/loot.lua / data/reprewards.lua).
-- Bewusst NICHT: der Foliant von Dalaran (Lyn der Ignorierte). Ihn nennt
-- nur Attune (ohne Lizenz), und unsere Dungeondaten fuehren Lyn als
-- seltenen Elite, nicht als Beschwoerung - eine Quelle gegen eine andere.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.AttunementData = {
    SOURCE = { kind = "community", label = "Zugänge wie in Classic" },
    list = {
        { id = "maraudon",        short = "Maraudon", name = "Maraudon",               key = 17191, quest = 7046, leveling = true },
        { id = "brd",             short = "Tiefen", name = "Schwarzfelstiefen",      key = 11000, quest = 3802 },
        { id = "scholomance",     short = "Scholo", name = "Scholomance",            key = 13704, quest = { A = 5505, H = 5511 } },
        { id = "ubrs",            short = "OBRS", name = "Obere Schwarzfelsspitze", key = 12344, quest = 4743 },
        { id = "molten_core",     short = "Kern", name = "Geschmolzener Kern",     quest = 7848 },
        { id = "onyxia",          short = "Onyxia", name = "Onyxias Hort",           key = 16309, quest = { A = 6502, H = 6602 } },
        -- 1.1.11.0
        { id = "aqual",           short = "Quintessenz", name = "Wässrige Quintessenz",   key = 17333, quest = 7486, rep = { faction = 749, standing = 6 },
          use = "Löscht die Runen im Geschmolzenen Kern – ohne sie erscheint Majordomus Executus nicht." },
        { id = "dalaran_key",     short = "Dalaran", name = "Kanalschlüssel von Dalaran", key = 277507, quest = { A = 92458, H = 96984 }, leveling = true,
          use = "Öffnet den Eingang zur Stadt Dalaran durch die Kanalisation am Lordamere-See. Einer in der Gruppe reicht." },
        { id = "scarlet_key",     short = "Kloster", name = "Scharlachroter Schlüssel", key = 7146, leveling = true,
          steps = { { kind = "kill", npc = 6487, where = "Scharlachrotes Kloster, Bibliothek" },
                    { kind = "item", item = 7146, where = "Truhe hinter Arkanist Doan" } },
          use = "Öffnet Waffenkammer und Kathedrale des Scharlachroten Klosters. Einer in der Gruppe reicht." },
    },
}
