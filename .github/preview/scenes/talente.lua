-- Talentplaner (ui/talentbuilds.lua) mit einem angefangenen Plan.
-- CLASS=PALADIN|WARRIOR|… (ab Werk PALADIN)
local TB = WeintCodex.UITalentBuilds
local class = os.getenv("CLASS") or "PALADIN"
TB.class, TB.points = class, {}
for node, t in pairs(TB.Tree(class)) do
    if t[3] == 1 and t[4] == 1 then for _ = 1, t[2] do TB.Add(class, TB.points, node) end end
end
TB.Open(class)
Preview.root = _G.WeintCodexTalentPlanner
