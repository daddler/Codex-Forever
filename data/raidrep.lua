--------------------------------------------------
-- WeintCodex :: Ruf und Zugang je Schlachtzug (1.1.45.0)
--------------------------------------------------
-- Wunsch: "dass man bei einem Raid einen gewissen Ruf fuer alle Bosse
-- braucht ... im Kompendium einsehen, was man braucht und wo man das farmen
-- kann". Von Hand gepflegt, gelesen von modules/raidrep.lua, der
-- Schlachtzugseite und der Ruf-Seite.
--
-- WAS IM CLIENT STEHT (Tabellen des Live-Clients 1.60.1.71619 ueber
-- wago.tools, gelesen 29.12.2026 - Fakten):
--   ItemSparse 277136  Brosche der Waechterinnen, "Gewaehrt Zugang zum
--                      Vord'anaargefaengnis in den Tiefengrabhuegeln";
--                      Lock 4467 verlangt genau diesen Gegenstand.
--   ItemSparse 277153  Aufwendige Filigranarbeit: MinFactionID 2819,
--                      MinReputation 5 (= Wohlwollend), 200 Gold.
--   SpellReagents 1301752  "Combining Shards": fuenf Splitter 277172,
--                      277174, 277175, 277178, 277179 -> Edelstein 277154,
--                      der Quest 96265 beginnt. Je Splitter hoechstens einer.
--   SpellEffect 1334663  "(DNT) Watchers Reputation + 700" -> Fraktion 2819.
--   Faction 2819 "Die Behueter", 2765 "Waechter des Hyjal" (deDE).
-- WAS GESAMMELT IST (`community`; nur fuer Betreuer: Forever Dungeon
-- Journal 4.0, MapUtils, OneForAll, Naowh Forever; dazu Wowhead, Method,
-- Icy Veins - nur Fakten): Umbrinoth und die Bosse 6 bis 8 hinter der Tuer,
-- Questreihe 96265 -> 96266 -> 97252 bei Thera Duskwhisper, Gegner bis
-- Freundlich, 700 je Boss der ersten fuenf, 1.500 je Eulenstatuette.
-- Manche nennen 770 und 275 statt 700 und 250: genau zehn Prozent mehr, also
-- vermutlich mit dem Rufbonus der Menschen gemessen - hier steht der
-- Grundwert.
-- EINMAL JE CHARAKTER (berichtigt in 1.1.48.0 - bis dahin rechnete die Seite
-- mit mehreren): Statuette 275985 ist seelengebunden (ItemSparse Bonding 1),
-- ihre Quest 97267 traegt in keiner Sammlung das Zeichen "wiederholbar", und
-- mehrere Anleitungen sagen "once per character"; eine nennt es unbestaetigt.
-- Sie ist die einzige Quest der Questdatenbank mit Ruf fuer 2819. Eine
-- Quelle ausserhalb des Schlachtzugs hat niemand gesammelt.
-- NICHT BEKANNT, und so steht es auf der Seite: ob eine Brosche fuer die
-- ganze Gruppe reicht (die meisten sagen ja, ein Bericht raet jedem zur
-- eigenen); was die letzten Bosse an Ruf bringen.
--------------------------------------------------

WeintCodex = WeintCodex or {}

WeintCodex.RaidRepData = {
    SOURCE = { kind = "community", label = "Ruf und Zugang der Schlachtzüge" },

    -- Namen des deutschen Clients, falls er (noch) keinen nennt.
    factionNames = { [2819] = "Die Behüter", [2765] = "Wächter des Hyjal" },
    -- Ab wie viel Ruf (ab Neutral) eine Stufe beginnt - wie in Classic.
    THRESHOLD = { [4] = 0, [5] = 3000, [6] = 9000, [7] = 21000, [8] = 42000 },

    raids = {
        barrow_deeps = {
            faction = 2819, standing = 6, attune = "barrow_brooch",
            key = 277136, part = 277153, vendor = 266861,
            -- 1.1.48.0: Thera nimmt Edelstein und Statuetten (Quest 97267);
            -- bei der Haendlerin beginnt ab Freundlich eine Quest (97235).
            giver = 268606, repItem = 275985, itemQuest = 97267, vendorQuest = 97235,
            locked = { ravus_and_darlissa = true, dellynar_songwood = true, sonya_darkhallow = true, umbrinoth = true },
            shards = { deepscar_matriarch = 277172, well_of_sorrow = 277178, amethrax = 277179,
                       khalith_dreadspinner = 277174, elder_tangleclaw = 277175 },
            perBoss = 700, perItem = 1500,
        },
        hyjal_summit = { none = true, faction = 2765 },
        onyxias_hort = { none = true, attune = "onyxia", key = 16309 },
    },

    -- Wo der Ruf herkommt: { was, wie viel, Hinweis }.
    farm = {
        [2819] = {
            { "Gegner in den Tiefengrabhügeln", "5 bis 40 je Gegner", "nur bis Freundlich, danach nichts mehr" },
            { "Die ersten fünf Bosse", "700 je Sieg", "auch nach Freundlich, einmal je Woche" },
            { "Unbefleckte Eulenstatuette", "1.500", "wohl nur einmal je Charakter: Beute der Gegner dort, seelengebunden, abgeben bei Thera Duskwhisper in Winterquell – am besten erst ab Freundlich, bis dahin bringen auch die Gegner Ruf" },
        },
        [2765] = {
            { "Gegner auf dem Hyjalgipfel", nil, "nur bis Freundlich" },
            { "Bosse auf dem Hyjalgipfel", "etwa 250 je Sieg", "einmal je Woche" },
            { "Quests von Jereman im Schlachtzug", "200 je Quest" },
        },
    },

    farmNote = {
        [2819] = "Außerhalb der Tiefengrabhügel ist keine Quelle für diesen Ruf bekannt.",
    },

    -- Ruestmeister, die data/reprewards.lua (erzeugt) noch nicht nennt.
    -- Lage wie in der Questdatenbank (data/questdb.lua, n[266861]).
    qm = { [2819] = { "Nelanna Keeneye", 1452, 53.0, 40.3 } },
}

do
    local rd = WeintCodex.RepRewardsData
    for fid, qm in pairs(WeintCodex.RaidRepData.qm) do
        local f = rd and rd.factions and rd.factions[fid]
        if f and not f.qm then f.qm = qm end
    end
end
