-- Liest die Datendateien des Addons "Crafter's Journal" (Data/*.lua) in einer
-- leeren Umgebung und schreibt sie als JSON. Kein Code des Addons laeuft
-- ausser den Datendateien selbst (Tabellen).
-- Aufruf: lua5.1 .github/scripts/cj_dump.lua <Ordner>/Data <Datei> ...
-- Benutzt von .github/scripts/import_recipesources.py (1.0.16.8).
local dir = arg[1]
local ES = {}
for i = 2, #arg do
    local fn = assert(loadfile(dir .. "/" .. arg[i]))
    setfenv(fn, {})
    fn(nil, ES)
end
local function esc(s) return '"' .. tostring(s):gsub('[%c"\\]', function(c) return string.format("\\u%04x", c:byte()) end) .. '"' end
local function dump(v)
    if type(v) == "table" then
        local p = {}
        for k, x in pairs(v) do p[#p + 1] = esc(k) .. ":" .. dump(x) end
        return "{" .. table.concat(p, ",") .. "}"
    elseif type(v) == "string" then return esc(v)
    elseif type(v) == "number" or type(v) == "boolean" then return tostring(v)
    else return "null" end
end
io.write(dump(ES.Data or {}))
