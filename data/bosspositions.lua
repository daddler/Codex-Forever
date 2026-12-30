--------------------------------------------------
-- WeintCodex :: Gemessene Bosspositionen fuer die Dungeonkarten (1.1.49.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_bosspositions.py - nicht von Hand
-- aendern. Ergaenzt und berichtigt data/dungeonpins.lua (dort das
-- Kompendium des Spiels). Herkunft (nur fuer Betreuer), Art `community`:
--   "m" = wo der Boss am Kampfbeginn stand, aus oeffentlichen
--         Kampfaufzeichnungen (Warcraft Logs Forever)
--   "n" = Lage von Spielern gesammelt (MapUtils, GPL-3.0, nur Daten)
-- Ohne belegten Ort (keine Zeile, die Karte sagt "Ort nicht bekannt"):
--   city_of_dalaran/mana_wraith, drowned_city/gill, drowned_city/pyromancer_braxton, scholomance/blood_steward, stratholme/jarien_and_sothos
--
-- [Instanz] = { { Dungeon, Boss, Ebene, x, y, Quelle, Welt x, Welt y, ausserhalb }, ... }
--   x, y: 0..1 ab oben links; ausserhalb = true: in einem Teil, den die Karte
--   des Spiels nicht zeichnet.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.BossPositions = {
    [33] = {
        { "shadowfang_keep", "razorclaw", 2, 0.4763, 0.2966, "m", -203.6, 2258.8 },
        { "shadowfang_keep", "baron_silverlaine", 2, 0.3327, 0.7111, "m", -262.3, 2289.3 },
        { "shadowfang_keep", "commander_springvale", 1, 0.2792, 0.6038, "m", -226.8, 2257.8 },
        { "shadowfang_keep", "deathsworn_captain", 7, 0.6883, 0.7901, "m", -240.1, 2108.7 },
        { "shadowfang_keep", "odo", 7, 0.5950, 0.8200, "n", -245.5, 2134.1 },
        { "shadowfang_keep", "arugals_voidwalker", 4, 0.5681, 0.5354, "m", -146.0, 2169.6 },
        { "shadowfang_keep", "archmage_arugal", 6, 0.6390, 0.2006, "m", -76.8, 2152.4 },
    },
    [36] = {
        { "the_deadmines", "mr_smite", 2, 0.5299, 0.2125, "m", -5.4, -781.9 },
    },
    [43] = {
        { "wailing_caverns", "deviate_faerie_dragon", 1, 0.6420, 0.4100, "n", -41.8, -40.7 },
        { "wailing_caverns", "lord_pythas", 1, 0.8560, 0.2841, "m", 36.8, -241.1, true },
        { "wailing_caverns", "skum", 1, 0.9326, 0.7992, "m", -284.8, -312.8, true },
    },
    [47] = {
        { "razorfen_kraul", "agathelos", 1, 0.0883, 0.6936, "m", 2009.1, 1993.9 },
        { "razorfen_kraul", "charlga_razorflank", 1, 0.2402, 0.3197, "m", 2192.7, 1882.0 },
        { "razorfen_kraul", "roogug", 1, 0.4402, 0.5775, "m", 2066.1, 1734.7 },
    },
    [70] = {
        { "uldaman", "obsidian_sentinel", 1, 0.2872, 0.6169, "m", -163.2, 388.5 },
    },
    [90] = {
        { "gnomeregan", "dark_iron_ambassador", 4, 0.2892, 0.5739, "m", -690.3, 691.2 },
    },
    [209] = {
        { "zulfarrak", "antusul", 1, 0.6814, 0.2582, "m", 1813.8, 682.4 },
        { "zulfarrak", "hydromancer_velratha", 1, 0.2978, 0.3858, "m", 1696.0, 1213.1 },
    },
    [229] = {
        { "lower_blackrock_spire", "mor_grayhoof", 1, 0.5247, 0.5450, "m", -17.8, -454.7 },
        { "lower_blackrock_spire", "mother_smolderweb", 2, 0.6453, 0.7188, "m", -120.6, -561.7 },
        { "upper_blackrock_spire", "jed_runewatcher", 7, 0.3482, 0.2728, "m", 143.1, -298.2 },
        { "upper_blackrock_spire", "lord_valthalak", 7, 0.6152, 0.4305, "m", 49.9, -535.0 },
        { "upper_blackrock_spire", "solakar_flamewreath", 6, 0.3140, 0.4139, "m", 59.7, -267.9 },
    },
    [230] = {
        { "blackrock_depths", "hurley_blackbreath", 2, 0.4789, 0.6369, "m", 860.1, -149.4 },
        { "blackrock_depths", "phalanx", 2, 0.5267, 0.6329, "m", 864.1, -221.4 },
        { "blackrock_depths", "plugger_spazzring", 2, 0.4973, 0.6143, "m", 882.8, -177.1 },
        { "blackrock_depths", "watchman_doomgrip", 2, 0.6052, 0.6762, "m", 820.6, -339.7 },
        { "blackrock_depths", "ring_of_law", 1, 0.4978, 0.6458, "n", 580.9, -178.1 },
    },
    [289] = {
        { "scholomance", "kirtonos", 2, 0.4968, 0.1302, "m", 299.5, 92.8 },
        { "scholomance", "marduk_blackpool", 2, 0.4434, 0.6384, "m", 150.4, 116.3 },
        { "scholomance", "vectus", 2, 0.4734, 0.6739, "m", 140.0, 103.1 },
        { "scholomance", "jandice_barov", 3, 0.5137, 0.1581, "m", 264.5, 85.8 },
        { "scholomance", "rattlegore", 3, 0.3150, 0.6500, "n", 130.0, 167.3 },
        { "scholomance", "darkreaver", 3, 0.3450, 0.6500, "n", 130.0, 155.0 },
        { "scholomance", "lorekeeper_polkelt", 3, 0.7195, 0.1453, "m", 268.0, 1.4 },
        { "scholomance", "theolen_krastinov", 3, 0.9438, 0.4646, "m", 180.7, -90.6 },
        { "scholomance", "instructor_malicia", 3, 0.7183, 0.7722, "m", 96.6, 1.9 },
        { "scholomance", "lady_illucia_barov", 4, 0.6708, 0.0735, "m", 261.7, 0.7 },
        { "scholomance", "lord_alexei_barov", 4, 0.8182, 0.3243, "m", 172.9, -77.6 },
        { "scholomance", "the_ravenian", 4, 0.6749, 0.4898, "m", 114.3, -1.5 },
        { "scholomance", "ras_frostwhisper", 4, 0.4060, 0.9319, "m", -42.2, 141.3 },
        { "scholomance", "darkmaster_gandling", 4, 0.6827, 0.3031, "m", 180.4, -5.6 },
    },
    [329] = {
        { "stratholme", "fras_siabi", 1, 0.5460, 0.6869, "m", 3486.3, -3297.3 },
        { "stratholme", "crimson_hammersmith", 1, 0.1272, 0.4992, "m", 3574.6, -3001.7 },
        { "stratholme", "black_guard_swordsmith", 2, 0.7317, 0.5187, "m", 3821.7, -3697.8 },
        { "stratholme", "timmy_the_cruel", 1, 0.4002, 0.3704, "m", 3635.2, -3194.4 },
        { "stratholme", "skul", 1, 0.8124, 0.4380, "m", 3603.4, -3485.3 },
    },
    [349] = {
        { "maraudon", "tinkerer_gizlock", 2, 0.4863, 0.6820, "m", 138.8, -317.5 },
    },
    [389] = {
        { "ragefire_chasm", "oggleflint", 1, 0.5620, 0.3850, "m", -150.0, 37.6 },
    },
    [429] = {
        { "dire_maul", "isalien", 6, 0.5711, 0.2898, "m", 261.6, -444.3 },
        { "dire_maul", "lethtendris", 5, 0.4499, 0.4781, "m", -3.3, -459.9 },
        { "dire_maul", "lord_helnurath", 4, 0.3496, 0.5792, "m", -39.6, 812.8 },
    },
    [2959] = {
        { "city_of_dalaran", "arcanic_enigma", 1, 0.6680, 0.5160, "n", false, false },
        { "city_of_dalaran", "mana_devourer", 1, 0.4180, 0.7290, "n", false, false },
    },
    [2970] = {
        { "drowned_city", "umbra", 1, 0.5375, 0.8060, "m", -13633.9, 2745.9 },
    },
    [2974] = {
        { "blackmaw_hold", "impaan_the_imprisoner", 1, 0.4240, 0.7010, "n", 3360.1, 3582.0 },
        { "blackmaw_hold", "bonesnout_the_unbroken", 1, 0.6673, 0.6041, "m", 3401.6, 3373.7 },
        { "blackmaw_hold", "moontouched_wanderer", 1, 0.7439, 0.6987, "m", 3325.9, 3308.6 },
        { "blackmaw_hold", "withermaw", 2, 0.7348, 0.2053, "m", 3731.9, 3366.9 },
        { "blackmaw_hold", "unbound_spirit", 3, 0.5860, 0.3510, "n", 3310.7, 2931.9 },
        { "blackmaw_hold", "elder_shaman_bloodmane", 4, 0.4480, 0.3630, "n", 3685.0, 2897.3 },
        { "blackmaw_hold", "blackmaw_behemoth", 5, 0.5421, 0.3176, "m", 3489.2, 2956.0 },
        { "blackmaw_hold", "varrox_bleakhoof", 6, 0.5966, 0.5558, "m", 3482.2, 3000.7 },
    },
    [3001] = {
        { "shapers_terrace", "titanosaur", 1, 0.1197, 0.4075, "m", -5680.9, -828.5 },
        { "shapers_terrace", "venomridge", 1, 0.4213, 0.6804, "m", -5906.7, -1204.7 },
        { "shapers_terrace", "thunderhoof", 1, 0.6259, 0.7336, "m", -5950.7, -1459.9 },
        { "shapers_terrace", "direhorn_matriarch", 1, 0.8505, 0.6478, "m", -5879.7, -1740.1 },
        { "shapers_terrace", "vitrix", 1, 0.5139, 0.2959, "m", -5588.6, -1320.3 },
        { "shapers_terrace", "izharel_and_torrel", 1, 0.6460, 0.3870, "n", -5663.9, -1485.0 },
    },
    [3039] = {
        { "kroldok_stronghold", "overlord_mugg", 1, 0.6932, 0.1631, "m", -6827.8, -4583.2 },
    },
}

-- In den Bestand einsetzen: gleicher Boss = ersetzt, sonst dazu.
do
    local pins = WeintCodex.DungeonPins or {}
    WeintCodex.DungeonPins = pins
    for inst, list in pairs(WeintCodex.BossPositions) do
        local have = pins[inst] or {}
        pins[inst] = have
        for _, p in ipairs(list) do
            local at = #have + 1
            for i, q in ipairs(have) do
                if q[1] == p[1] and q[2] == p[2] then at = i break end
            end
            have[at] = p
        end
    end
end
