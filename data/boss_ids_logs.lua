--------------------------------------------------
-- WeintCodex :: Encounter-Nummern aus Kampfaufzeichnungen (1.1.3.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_wcl_timers.py - nicht von Hand
-- aendern. Quelle (fuer Betreuer): Warcraft Logs Forever, oeffentliche
-- Berichte (Stand 28.12.2026). Eine Nummer steht hier, wenn
-- data/boss_ids_nf.lua sie nicht kennt und in >= 3 Siegen (>= 80 %) die
-- NPC-Nummer genau eines Codex-Bosses mitkaempfte. Art `community`.
--   ENCOUNTER[id] = { Dungeon, Boss }   (ENCOUNTER_START des Spiels)
-- Gelesen von modules/bossid.lua nach data/boss_ids_nf.lua.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.BossIdsLogs = {
    ENCOUNTER = {
        [230] = { "blackrock_depths", "ring_of_law" },
        [548] = { "uldaman", "the_lost_dwarves" },
        [2791] = { "blackrock_depths", "watchman_doomgrip" },
        [2797] = { "stratholme", "fras_siabi" },
        [3760] = { "stratholme", "jarien_and_sothos" },
    },
}
