-- Zaubernummern der Raid-Debuffs auf Forever aus Naowh Forever (nur Daten,
-- dort erzeugt aus dem Client-Build). Schreibt data/debuffids_nf.lua.
--   lua5.1 .github/scripts/import_naowh_debuffs.lua <NaowhForever_Combat-Ordner>
--
-- 23.12.2026: Naowh 2.8.0 fasst dort nach WIRKUNG zusammen ("Armor" =
-- Ruestung zerreissen UND Ruestung schwaechen, "Attack Power" = vier
-- Zauber). Die Felder der eigenen Debuffs brauchen aber EINEN Zauber - sonst
-- hiesse das Feld "Ruestung zerreissen" und zeigte etwas anderes. Mit der
-- Tabelle SpellName des Clients (enUS, Build 1.60.1.71619, wago.tools) wird
-- jede Gruppe wieder nach dem Namen getrennt; Nummern, die der Client nicht
-- kennt, fallen weg.
--   lua5.1 ... <Ordner> <SpellName.enUS.csv>
local dir = assert(arg[1])
local spellName = {}
for line in io.lines(assert(arg[2], "SpellName.enUS.csv fehlt")) do
    local id, n = line:match('^(%d+),"?(.-)"?\r?$')
    if not id then n, id = line:match('^"?(.-)"?,(%d+)\r?$') end
    if id then spellName[tonumber(id)] = n end
end
_G.NaowhForever = {}
assert(loadfile(dir .. "/RaidDebuffs/Data/Spells.lua"))()
local out = {
    "--------------------------------------------------",
    "-- WeintCodex :: Debuffs - alle Nummern je Zauber auf Forever",
    "--------------------------------------------------",
    "-- ERZEUGT von .github/scripts/import_naowh_debuffs.lua aus Naowh Forever 2.8.0",
    "-- (Raid Debuffs) und den Zaubernamen des Clients 1.60.1.71619 - nicht von Hand aendern.",
    "-- [Grundzauber] = { Nummern aller Raenge und Fassungen }",
    "--------------------------------------------------",
    "",
    "WeintCodex = WeintCodex or {}",
    "WeintCodex.DebuffIDs = {",
}
-- Bisherige Schluessel, die in den neuen Gruppen aufgegangen sind.
local KEYS = { 8647, 99, 402791 }
local all = {}
for _, e in ipairs(NaowhForever.RaidDebuffSpells) do
    for id in pairs(e.ids) do all[id] = true end
end
local done = {}
local function Put(key)
    local n = spellName[key]
    if done[key] or not n then return end
    done[key] = true
    local ids = {}
    for id in pairs(all) do if spellName[id] == n then ids[#ids + 1] = id end end
    table.sort(ids)
    if #ids > 0 then out[#out + 1] = string.format("    [%d] = { %s }, -- %s", key, table.concat(ids, ", "), n) end
end
for _, e in ipairs(NaowhForever.RaidDebuffSpells) do Put(e.spell) end
for _, k in ipairs(KEYS) do Put(k) end
out[#out + 1] = "}"
local f = assert(io.open("data/debuffids_nf.lua", "w")) f:write(table.concat(out, "\n") .. "\n") f:close()
print(#NaowhForever.RaidDebuffSpells)
