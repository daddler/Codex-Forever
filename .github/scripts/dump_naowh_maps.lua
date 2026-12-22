-- Liest Naowhs Maps.lua (nur Daten) und gibt TSV aus.
NaowhForever = { Journal = {} }
local f = assert(loadfile(arg[1]))
setfenv(f, setmetatable({ _G = { NaowhForever = NaowhForever } }, { __index = _G }))
f()
local M = NaowhForever.Journal.Maps
local keys = {}
for k in pairs(M) do keys[#keys + 1] = k end
table.sort(keys)
for _, k in ipairs(keys) do
  local m = M[k]
  print(table.concat({ "M", k, tostring(m.image), tostring(m.floors), tostring(m.imageBottom or ""), tostring(m.imageRight or "") }, "\t"))
  for i, img in pairs(m.images or {}) do print(table.concat({ "I", k, i, img }, "\t")) end
  for npc, p in pairs(m.pins or {}) do
    print(table.concat({ "P", k, npc, p[1], p[2], p[3] }, "\t"))
  end
  -- 1.1.29.0: Eingang ("E", Karte, Ebene, x, y) und Treppen ("T", Karte,
  -- Ebene, x, y, Zielebene, Schluessel-Gegenstand oder leer).
  if m.entrance then
    print(table.concat({ "E", k, m.entrance[1], m.entrance[2], m.entrance[3] }, "\t"))
  end
  for _, t in ipairs(m.stairs or {}) do
    print(table.concat({ "T", k, t[1], t[2], t[3], t.to, t.item or "" }, "\t"))
  end
  -- Weitere Orte, an denen ein Boss stehen kann ("A", Karte, NPC, Ebene, x, y).
  for npc, list in pairs(m.also or {}) do
    for _, a in ipairs(list) do print(table.concat({ "A", k, npc, a[1], a[2], a[3] }, "\t")) end
  end
  -- 1.1.19.0: Questgeber und Questobjekte in der Instanz (Spalten: Karte,
  -- NPC oder -Objekt, Name, beginnt, beendet, benutzen; je Quest "id" oder
  -- "A:id"/"H:id" fuer eine Fraktion, durch Komma getrennt).
  local function ids(list)
    local out = {}
    for _, e in ipairs(list or {}) do
      if type(e) == "number" then out[#out + 1] = tostring(e)
      elseif type(e) == "table" then
        for fac, id in pairs(e) do out[#out + 1] = fac .. ":" .. tostring(id) end
      end
    end
    return table.concat(out, ",")
  end
  for _, q in ipairs(m.quests or {}) do
    local id = q.npc or (q.object and -q.object)
    if id then
      print(table.concat({ "Q", k, id, q.name or "", ids(q.start), ids(q.finish), ids(q.use) }, "\t"))
    end
  end
end
