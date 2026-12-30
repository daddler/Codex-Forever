--------------------------------------------------
-- WeintCodex :: schaedliche Bodeneffekte (1.1.49.0)
--------------------------------------------------
-- ERZEUGT von .github/scripts/import_groundeffects.py - nicht von Hand
-- aendern. Zauber des Forever-Clients, deren Bauart sagt: du nimmst
-- Schaden, solange du darin stehst. Gelesen von ui/firealarm.lua.
--------------------------------------------------

WeintCodex = WeintCodex or {}

WeintCodex.GroundEffects = {
    269,  -- Walk of Fire Trigger (DNC)
    4629,  -- Rain of Fire
    5010,  -- Scorch Breath
    6725,  -- Flame Spike
    8000,  -- Area Burn
    8293,  -- Lightning Cloud
    8364,  -- Blizzard
    8814,  -- Flame Spike
    10341,  -- Radiation Cloud
    11433,  -- Death & Decay
    11829,  -- Flamestrike
    11990,  -- Rain of Fire
    12468,  -- Flamestrike
    13381,  -- Torch
    13382,  -- Torch
    13899,  -- Fire Storm
    15783,  -- Blizzard
    16005,  -- Rain of Fire
    16102,  -- Flamestrike
    16419,  -- Flamestrike
    16455,  -- Lava
    16456,  -- Slime
    17742,  -- Cloud of Disease
    18399,  -- Flamestrike
    19099,  -- Blizzard
    19513,  -- Lightning Cloud
    19717,  -- Rain of Fire
    20296,  -- Flamestrike
    20680,  -- Blizzard
    20687,  -- Starfall
    20754,  -- Rain of Fire
    20794,  -- Flamestrike
    20813,  -- Flamestrike
    20827,  -- Flamestrike
    21070,  -- Noxious Cloud
    21096,  -- Blizzard
    21097,  -- Manastorm
    21367,  -- Blizzard
    22191,  -- Heated Ground
    22192,  -- Heated Ground
    22193,  -- Heated Ground
    22194,  -- Heated Ground
    22195,  -- Heated Ground
    22196,  -- Heated Ground
    22197,  -- Heated Ground
    22198,  -- Heated Ground
    22199,  -- Heated Ground
    22200,  -- Heated Ground
    22201,  -- Heated Ground
    22202,  -- Heated Ground
    22275,  -- Flamestrike
    22802,  -- Choking Spores
    22908,  -- Volley
    22946,  -- Lightning Cloud
    23105,  -- Lightning Cloud
    23202,  -- Torch
    23861,  -- Poison Cloud
    24063,  -- Disease Cloud
    24612,  -- Flamestrike
    24669,  -- Rain of Fire
    24683,  -- Lightning Cloud
    24840,  -- Poison Cloud
    25019,  -- Blizzard
    25033,  -- Lightning Cloud
    25198,  -- Poison Cloud
    25786,  -- Toxic Vapors
    25989,  -- Toxin
    26476,  -- Digestive Acid
    26540,  -- Starfall
    26550,  -- Lightning Cloud
    26607,  -- Blizzard
    27530,  -- Hurricane
    27618,  -- Blizzard
    28547,  -- Chill
    28794,  -- Rain of Fire
    30091,  -- Flamestrike
    30093,  -- Blizzard
    364820,  -- Living Fallout
    364838,  -- Inferno
    366909,  -- Ruby Flames
    366969,  -- Emerald Breath
    366994,  -- Obsidian Breath
    366995,  -- Bronze Breath
    366996,  -- Azure Breath
    367688,  -- Flame Patch
    367873,  -- Blinding Ash
    368235,  -- Consecration
    368315,  -- Mind Flay
    369330,  -- Rain of Fire
    405953,  -- Torrential Downpour
    411995,  -- Shadow Crash
    414900,  -- Corrupted Molten Fury Totem
    426199,  -- Shadow Crash
    427625,  -- Corrosion
    429820,  -- Starfall
    434223,  -- Lightning Cloud
    436817,  -- Sprocketfire Breath
    436823,  -- Slag Embers
    438718,  -- Incendiary Bomb
    438732,  -- Toxic Ventilation
    447547,  -- Flamestrike
    449431,  -- Starfall
    460515,  -- Corrupted Tears
    460658,  -- Thorn Whip
    460692,  -- Rain of Fire
    460698,  -- Rain of Fire
    460699,  -- Rain of Fire
    460700,  -- Rain of Fire
    460761,  -- Carrion Swarm
    460899,  -- Frigid Current
    461103,  -- Living Fallout
    461111,  -- Inferno
    461140,  -- Magma Pool
    462272,  -- Pool of Fire
    464630,  -- Manastorm
    465108,  -- Frigid Current
    466448,  -- Toxic Pool
    466738,  -- Lightning Cloud
    469990,  -- Rain of Fire
    470026,  -- Flare Breath
    470866,  -- Lightning Cloud
    1213250,  -- Starfall
    1213279,  -- Blizzard
    1213451,  -- Rain of Fire
    1215421,  -- Toxic Pool
    1219357,  -- Chill
    1219741,  -- Grasping Spirits
    1220862,  -- Blizzard
    1220921,  -- Overwhelming Dread
    1220938,  -- Ethereal Charge
    1222097,  -- Burning Webs
    1222939,  -- Fiery Remnant
    1229409,  -- Overflowing Light
    1230125,  -- Wrath of the Crusade
    1230809,  -- Bloodflame
    1231000,  -- Molten Remnant
    1231098,  -- Divine Consecration
    1231376,  -- Molten Basin
    1232097,  -- Crimson Flare
    1232390,  -- Rose's Thorn
    1232755,  -- Consecration
    1233069,  -- Divine Consecration
    1234708,  -- Toxic Pool
    1236157,  -- Volcanic Unrest
    1236339,  -- Veil of Darkness
    1237171,  -- Crimson Flare
    1238319,  -- Shadow Crash
    1241514,  -- Focal Blast
    1246367,  -- Nightmare Detonation
    1252543,  -- Caustic Smog Potion
    1263738,  -- Rotting Spit
    1263985,  -- Fel Timbers
    1269323,  -- Lightning Cloud
    1269532,  -- Assimilation
    1269573,  -- Assimilation
    1271394,  -- Blizzard
    1271414,  -- Collapsing Star
    1272606,  -- Rain of Arrows
    1283585,  -- Doomfire
    1289130,  -- Hurricane
    1289375,  -- Biting Chill
    1289433,  -- Shadow Vent
    1290054,  -- Spore Cloud
    1291168,  -- Blizzard
    1291301,  -- Poison
    1291383,  -- Arcane Bloom
    1292412,  -- Wicked Discharge
    1293449,  -- Shadow Trap
    1293991,  -- Singularity
    1294444,  -- Freezing Trap
    1294914,  -- Umbral Collapse
    1295579,  -- Poison Trap
    1295722,  -- Rain of Chaos
    1295772,  -- Infernal Fault
    1295809,  -- Mark of Chaos
    1297904,  -- Overflowing Mana
    1298627,  -- Reeking Miasma
    1300240,  -- Cloud of Chained Essence
    1300329,  -- Blizzard
    1300821,  -- Lucent Beam
    1301404,  -- Lightning Cloud
    1305338,  -- Snowdrift
    1305343,  -- Shadow Pool
    1306262,  -- Unstable Amethyst
    1308571,  -- Eyes of Elune
    1310753,  -- Mark of the Raven
    1311628,  -- Blizzard
    1313148,  -- Fel Fire
    1323243,  -- Rain of Arrows
    1326146,  -- Pool of Fire
    1327987,  -- Manastorm
    1328040,  -- Hurricane
    1328846,  -- Boiling Water
    1334709,  -- Explosive Trap
    1334724,  -- Explosive Trap
    1334727,  -- Explosive Trap
    1335345,  -- Arcane Weakness
}
