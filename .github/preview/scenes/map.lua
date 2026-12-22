-- Dungeonkarte ueber der Weltkarte.  INST=2959 MW=696 MH=464 FLOOR=1 PICK=<Boss>
-- SUB=<Unterzone an der Minikarte>
local E = function(k, d) return tonumber(os.getenv(k) or "") or d end
local INST, W, H = E("INST", 2959), E("MW", 696), E("MH", 464)
local wm = CreateFrame("Frame", "WorldMapFrame", UIParent)
WorldMapFrame = wm
wm:SetSize(W, H + 60) wm:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
wm.ScrollContainer = CreateFrame("Frame", nil, wm)
wm.ScrollContainer:SetSize(W, H) wm.ScrollContainer:SetPoint("BOTTOM", wm, "BOTTOM", 0, 0)
wm.GetMapID = function() return 1 end
local DM = WeintCodex.UIDungeonMap
IsInInstance = function() return true, "party" end
GetInstanceInfo = function() return "Instanz", "party", 1, "", 5, 0, false, INST end
GetMinimapZoneText = function() return os.getenv("SUB") or "" end
GetSubZoneText = GetMinimapZoneText
InCombatLockdown = function() return false end
-- Ein paar Quests als "im Log", eine als annehmbar.
local did = DM.DungeonOf(INST)
local active, n = {}, 0
for _, list in pairs((WeintCodex.DungeonBossQuests or {})[did] or {}) do
    for _, r in ipairs(list) do if n < 4 and not active[r[1]] then n = n + 1 active[r[1]] = n end end
end
WeintCodex.DungeonPages.QuestState = function(q) return active[q.id] and (active[q.id] == 4 and "ready" or "active") or "done" end
if Preview.before then Preview.before(DM, did) end
wm:Show()
DM.Hook()
DM.Refresh()
if os.getenv("FLOOR") then DM.ShowFloor(E("FLOOR", 1)) end
if DM.PickBoss and os.getenv("PICK") then DM.PickBoss(did, os.getenv("PICK")) end
Preview.root = wm.ScrollContainer
-- KILL=boss1,boss2: in diesem Lauf besiegt.
if os.getenv("KILL") and WeintCodex.UIDungeonRun then
    local dead = {}
    for b in os.getenv("KILL"):gmatch("[^,]+") do dead[b] = true end
    WeintCodex.UIDungeonRun.Killed = function(_, _, b) return dead[b] or false end
    DM.PlacePins()
end
