-- Talentplaner (ui/talentplanner.lua).
-- VIEW=plan (voller Plan) | neu (angefangen) | falsch (im Spiel verskillt) | leer
local TB = WeintCodex.UITalentBuilds
local view = os.getenv("VIEW") or "plan"
UnitClass = function() return "Paladin", "PALADIN", 2 end
UnitLevel = function() return 34 end
TB.Hint = function() end
local tree = TB.Tree("PALADIN")
-- Gueltig auffuellen: Baum 2 bis 35, dann Baum 3.
local function Plan(max2, max)
    local p, ids = {}, {}
    for n in pairs(tree) do ids[#ids + 1] = n end
    table.sort(ids, function(a, b) local x, y = tree[a], tree[b] if x[3] ~= y[3] then return x[3] < y[3] end return x[5] < y[5] end)
    for _, lim in ipairs({ { 2, max2 }, { 3, max } }) do
        for _ = 1, 3 do for _, n in ipairs(ids) do
            if tree[n][4] == lim[1] then while #p < lim[2] and TB.Add("PALADIN", p, n) do end end
        end end
    end
    return p
end
local full = Plan(35, 51)
WeintCodex_SavedData = WeintCodex_SavedData or {}
if view ~= "leer" then
    WeintCodex_SavedData.talentBuilds = { PALADIN = { { name = "Schutz zum Leveln", points = full }, { name = "Vergeltung", points = Plan(0, 51) } } }
end
local list = TB.Builds("PALADIN")
TB.Followed = function() return view ~= "leer" and list[1] or nil end
local ranks = {}
for i = 1, 20 do ranks[full[i]] = (ranks[full[i]] or 0) + 1 end
if view == "falsch" then for n, t in pairs(tree) do if t[4] == 1 and t[3] == 1 and t[5] == 2 then ranks[n] = 3 end end end
TB.Learned = function() return ranks end
if view == "neu" then TB.points, TB.class = Plan(9, 12), "PALADIN" TB.dirty = true end
TB.Open()
Preview.root = _G.WeintCodexTalentPlanner
