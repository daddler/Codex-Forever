--------------------------------------------------
-- WeintCodex :: Rezeptbuecher von Blizzard (1.1.42.0)
--------------------------------------------------
-- Berufslinks oeffnet das Spiel nur zwischen Charakteren mit derselben
-- Serverkennung (PT.OnTradeLink), und geteilte Rezepte gibt es nur von
-- Mitgliedern mit WeintCodex. Blizzards Web-Schnittstelle nennt die
-- gelernten Rezepte jedes Charakters ab Stufe 10. Der Bot liest sie, die
-- Companion legt sie in data/companion_guild.lua, hier werden sie mit den
-- geteilten zusammengefuehrt. Vertrag:
-- ../Companion-Forever/docs/guild-recipes-bridge.md.
--
-- Regeln:
--   * Gilt je Beruf der NEUERE Stand: geteilt (Zeit des Empfangs) gegen
--     Blizzard (letztes Ausloggen). Beides nennt die Seite.
--   * Geteilt wird unter dem Vornamen, Blizzard nennt Vor- und Nachnamen.
--     Ein Vorname zaehlt nur, wenn genau EIN Mitglied mit diesem Vornamen
--     den Beruf hat - in einer echten Gilde hiessen drei Paare gleich.
--   * Nichts aelter als 30 Tage (Blizzards Bedingungen).
--   * Diese Buecher werden nicht weitergeschickt.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.GuildBooks = {}

local GB  = WeintCodex.GuildBooks
local PRO = WeintCodex.Professions

GB.KEEP = 30 * 86400

local function Now() return (_G.time and _G.time()) or 0 end
local function Num(v) return type(v) == "number" and v or nil end

local people, byFull, byFirst

-- Einmal je Anmeldung lesen; die Datei aendert sich erst mit /reload.
function GB.Load(raw)
    people, byFull, byFirst = {}, {}, {}
    if type(raw) ~= "table" or type(raw.people) ~= "table" then return people end
    local limit = Now() - GB.KEEP
    for _, p in ipairs(raw.people) do
        -- f: wann abgerufen (nachgeschlagene Spieler), sonst der Stand der Gilde
        local fetched = type(p) == "table" and (Num(p.f) or Num(raw.at)) or 0
        if type(p) == "table" and type(p.n) == "string" and type(p.p) == "table" and fetched >= limit then
            local x = { name = p.n, first = p.n:match("^(%S+)") or p.n, level = Num(p.l), at = Num(p.at),
                        class = type(p.c) == "string" and p.c ~= "" and p.c or nil, guild = p.g == true, profs = {} }
            for _, e in ipairs(p.p) do
                if type(e) == "table" and PRO.byKey[e[1]] and type(e[4]) == "string" then
                    x.profs[e[1]] = { rank = Num(e[2]), max = Num(e[3]), text = e[4], at = x.at, api = true }
                end
            end
            people[#people + 1] = x
            byFull[x.name:lower()] = x
            if x.guild then
                local f = x.first:lower()
                byFirst[f] = byFirst[f] or {}
                table.insert(byFirst[f], x)
            end
        end
    end
    return people
end

function GB.People()
    if not people then GB.Load(_G.WeintCodex_CompanionGuild) end
    return people
end

-- Hat die Companion schon einmal Buecher geschrieben?
function GB.Active() return #GB.People() > 0 end

-- Die Rezepte erst auseinandernehmen, wenn sie jemand braucht. `extra`:
-- Zauber, zu denen WeintCodex keine Einzelheiten hat (sie zaehlen nicht mit).
function GB.Open(e)
    if e and e.text and not e.known then
        local index = PRO.SpellIndex()
        e.known, e.extra = {}, {}
        for w in e.text:gmatch("%d+") do
            local id = tonumber(w)
            if index[id] then e.known[id] = true else e.extra[#e.extra + 1] = id end
        end
        e.text = nil
    end
    return e
end

function GB.ByName(name)
    GB.People()
    if type(name) ~= "string" then return nil end
    return byFull[(name:gsub("%-.*$", "")):lower()]
end

-- Zu einem Namen (Vorname oder voll) das Gildenmitglied, das diesen Beruf
-- hat - oder nil, wenn es keines oder mehrere gibt.
function GB.Match(name, key)
    local p = GB.ByName(name)
    if p then return p.guild and p or nil end
    if type(name) ~= "string" or name:find("%s") then return nil end
    local hit
    for _, x in ipairs(byFirst[(name:gsub("%-.*$", "")):lower()] or {}) do
        if x.profs[key] then
            if hit then return nil end
            hit = x
        end
    end
    return hit
end

-- Der geteilte Eintrag zu einem Mitglied, oder nil.
local function Shared(g, p, key)
    local s = g[p.name] or (GB.Match(p.first, key) == p and g[p.first]) or nil
    return s and s[key] or nil
end

local function Newer(s, a)
    if a and (not s or (a.at or 0) > (s.at or 0)) then return GB.Open(a) end
    return s
end

-- Ein Buch: Name (Vorname oder voll) und Beruf. Gibt den Eintrag und den
-- Namen zurueck, unter dem er gefuehrt wird.
function GB.Entry(name, key)
    local g = WeintCodex.ProfTools.Guild() or {}
    local p = GB.ByName(name) or GB.Match(name, key)
    if p then
        local e = Newer(Shared(g, p, key), p.profs[key])
        if e then return e, p.name end
    end
    local s = g[name] and g[name][key]
    return s or nil, name
end

-- Alle Buecher der Gilde zu einem Beruf: fn(Name, Eintrag, Klasse). `own`:
-- Namen der eigenen Charaktere, deren Buch WeintCodex selbst gelesen hat.
function GB.Each(key, fn, own)
    local g = WeintCodex.ProfTools.Guild() or {}
    local skip = {}
    for name in pairs(own or {}) do
        local p = GB.Match(name, key)
        if p then skip[p] = true end
    end
    for name, profs in pairs(g) do
        local e = profs[key]
        if e then
            local p = GB.Match(name, key)
            if not p then fn(name, e)
            elseif not skip[p] then
                skip[p] = true
                fn(p.name, Newer(Shared(g, p, key), p.profs[key]), p.class)
            end
        end
    end
    for _, p in ipairs(GB.People()) do
        if p.guild and p.profs[key] and not skip[p] then fn(p.name, GB.Open(p.profs[key]), p.class) end
    end
end

-- Nachgeschlagene Spieler ausserhalb der Gilde.
function GB.Strangers()
    local out = {}
    for _, p in ipairs(GB.People()) do if not p.guild then out[#out + 1] = p end end
    return out
end
