-- Liest die Datendateien von "What's Training? - Recipe Sources" (Teil
-- Camelot = Forever) in leerer Umgebung und schreibt sie als TSV.
-- Aufruf: lua5.1 .github/scripts/wt_rs_dump.lua <WhatsTraining_RecipeSources/Camelot>
-- Benutzt von .github/scripts/import_wt_recipesources.py. Nur Daten.
local dir = arg[1]
local env = { pairs = pairs, ipairs = ipairs, GetLocale = function() return "enUS" end }
env._G = env
local function load(f)
    local fn = assert(loadfile(dir .. "/" .. f))
    setfenv(fn, env)
    fn()
end
load("Data.lua")
for _, f in ipairs({ "FirstAid", "Mining", "Cooking", "Skinning", "Herbalism", "Blacksmithing", "Fishing",
                     "Alchemy", "Leatherworking", "Tailoring", "Enchanting", "Engineering" }) do
    load(f .. ".lua")
end
local D = env.WhatsTraining_RecipeSourcesData
local function clean(s) return (tostring(s or ""):gsub("[\t\n]", " ")) end
-- Quellen: S <tab> Nr <tab> Art <tab> Nummer <tab> Name <tab> Seite <tab> Karte <tab> x <tab> y
for i, s in pairs(D.sources) do
    local p = s.places and s.places[1]
    local pins = p and p.pins
    io.write(table.concat({ "S", i, clean(s.kind), clean(s.id), clean(s.name), clean(s.side),
        clean(p and p.map), clean(pins and pins[1]), clean(pins and pins[2]) }, "\t"), "\n")
end
-- Rezepte: V Zauber Quellen... / D Zauber Kategorie Quellen... / Q Zauber id Name Stufe Seite Geber
for sp, r in pairs(D.recipes) do
    if r.vendors then io.write("V\t", sp, "\t", table.concat(r.vendors, ","), "\n") end
    for _, d in ipairs(r.drops or {}) do
        io.write("D\t", sp, "\t", clean(d.category), "\t", table.concat(d.sources or {}, ","), "\n")
    end
    for _, q in ipairs(r.quests or {}) do
        for _, a in ipairs(q.alternatives or { q }) do
            io.write(table.concat({ "Q", sp, clean(a.id or q.id), clean(q.name), clean(q.level),
                clean(a.sides and #a.sides == 1 and a.sides[1] or ""), clean(a.starts and a.starts[1]) }, "\t"), "\n")
        end
    end
end
