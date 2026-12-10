--------------------------------------------------
-- WeintCodex :: Zeiten der Raidbosse aus dem Live-Spiel (1.1.2.0)
--------------------------------------------------
-- Wunsch (10.12.2026, Update_10_12): "IDs und Zeiten uebernehmen". Von Hand
-- uebertragen - es sind vier Kaempfe, ein Parser fuer die Bossdateien waere
-- unzuverlaessiger als das Abschreiben. NUR ZAHLEN: Zauber- und
-- Encounter-Nummern, Sekunden. Kein Code, kein Text, kein Ton.
--
-- Herkunft (nur fuer Betreuer, nie im Spiel genannt): DBM-Raids-Vanilla r839
-- (All Rights Reserved - deshalb nur Zahlen), Dateien
-- BarrowDeeps/Chillhowl.lua, BarrowDeeps/WellofSorrow.lua,
-- HyjalSummit/AncientofDecay.lua - dort "Forever, aus 3 Pulls" gemessen.
-- Art `community` ("von Spielern gesammelt").
--
-- NICHT uebernommen:
--   * Onyxia: die Zeiten der Vorlage gelten nur, wo das Spiel das Kampflog
--     herausgibt (Classic); auf Forever nutzt sie sie selbst nicht. Ohne
--     Messung keine Leiste.
--   * Die elf uebrigen Kaempfe in Hyjal und sechs in Barrow Deeps: dort hat
--     niemand Zeiten gemessen. Eigene Messung (SavedData.bossLearn) fuellt sie.
--
-- Form wie data/boss_timers_classic.lua, dazu:
--   { Zauber, erst_frueh, erst_spaet, wieder_frueh, wieder_spaet, 100, sync = ... }
--   { Zauber, "after", Ausloeser, frueh, spaet }   nur nach dem Ausloeser
--   { Zauber, "seq", { t1, t2, ... }, Breite }     feste Zeitpunkte ab Pull
--   after = { Ausloeser, frueh, spaet }            zusaetzlich nach dem Ausloeser
--   sync = "channel"  nur ein Kanalisieren des Bosses gilt als dieser Zauber
--   sync = false      nie mit einem geheimen Zauber abgleichen (nur die Uhr)
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.BossTimersLive = {
    -- Chillhowl: Frigid Squall ist sein einziges Kanalisieren.
    ["barrow_deeps/deepscar_matriarch"] = {
        { 1302882, 32.9, 43.9, 50.5, 51.1, 100, sync = "channel" },      -- Frigid Squall
        { 1302770, 15.4, 15.4, 0, 0, 100, sync = false,
          after = { 1302882, 18.1, 21.3 } },                              -- Snowlder Toss
        { 1304936, "after", 1302882, 11, 11 },                           -- Furious Smash
    },
    -- Well of Sorrow: keine Bosseinheit, alles ab ENCOUNTER_START.
    ["barrow_deeps/well_of_sorrow"] = {
        { 1311134, 10.5, 10.5, 30.3, 30.3, 100, sync = false },          -- Power Overwhelming
        { 1293569, "seq", { 22.6, 46.9, 76.1, 105.2, 131.3 }, 2.6, sync = false }, -- Merciless Flood
        { 1293400, 30, 30, 40, 40, 100, sync = false },                  -- Summon Tears
    },
    -- Ancient of Decay: Putrefaction ist sein einziges Kanalisieren.
    ["hyjal_summit/ancient_of_decay"] = {
        { 1258974, 24.6, 28.3, 49.3, 53.3, 100, sync = "channel" },      -- Putrefaction
    },
}
