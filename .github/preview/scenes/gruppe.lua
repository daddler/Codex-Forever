-- Neue Felder der 1.2.0.0.  VIEW=finder|cds|splits|dots
local K = WeintCodex.UIKit
local view = os.getenv("VIEW") or "finder"
local function Box(w, h)
    local b = CreateFrame("Frame", nil, UIParent)
    b:SetSize(w, h) b:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    Preview.root = b
    return b
end
local function Put(f, box)
    f:SetParent(box) f:ClearAllPoints() f:SetPoint("TOPLEFT", box, "TOPLEFT", 10, -10) f:Show()
end
if view == "finder" then
    local GF = WeintCodex.UIGroupFinder
    local host = CreateFrame("Frame", "LFGBrowseFrame", UIParent)
    host:SetSize(10, 440)
    _G.LFGBrowseFrame, host.ScrollBox = host, false
    local function P(n, c, l, r, lead) return { name = n, classFilename = c, className = c, level = l, assignedRole = r, isLeader = lead,
        lfgRoles = { tank = r == "TANK", healer = r == "HEALER", dps = r == "DAMAGER" } } end
    local R = {
        { { numMembers = 3, comment = "zügig", activityIDs = { 1 } }, { P("Annabell", "MAGE", 22, "DAMAGER", true) }, { TANK_REMAINING = 0, HEALER_REMAINING = 1, DAMAGER_REMAINING = 1 } },
        { { numMembers = 4, comment = "", activityIDs = { 2, 1 } }, { P("Borkan", "WARRIOR", 24, "TANK", true) }, { TANK_REMAINING = 0, HEALER_REMAINING = 0, DAMAGER_REMAINING = 1 } },
        { { numMembers = 1, comment = "", activityIDs = { 1 } }, { P("Dorana", "PRIEST", 23, "HEALER", true) } },
        { { numMembers = 2, comment = "", activityIDs = { 2 } }, { P("Emeric", "HUNTER", 21, "DAMAGER", true) } },
        { { numMembers = 1, comment = "", activityIDs = { 1, 2 } }, { P("Falka", "DRUID", 40, "TANK", true) } },
    }
    _G.C_LFGList = { GetFilteredSearchResults = function() return 5, { 1, 2, 3, 4, 5 } end, GetSearchResultInfo = function(i) return R[i][1] end,
        GetSearchResultPlayerInfo = function(i, m) return R[i][2][m] end, GetSearchResultMemberCounts = function(i) return R[i][3] end,
        GetActivityInfoTable = function(a) return { shortName = a == 1 and "Burg Schattenfang" or "Blackfathom-Tiefe" } end }
    K.Set("comfort", "groupFinder", true)
    GF.filter.role = "HEALER"
    GF.Show()
    Put(GF.panel, Box(320, 490))
elseif view == "cds" then
    local GC = WeintCodex.UIGroupCDs
    GC.Build().WCShowForUnlock(GC.frame, true)
    Put(GC.frame, Box(230, 125))
elseif view == "splits" then
    local SP = WeintCodex.UISplits
    SP.Build().WCShowForUnlock(SP.frame, true)
    Put(SP.frame, Box(270, 100))
else
    local TD = WeintCodex.UITimeToDie
    local box = Box(240, 40)
    local bar = K.NewBar(box)
    bar:SetPoint("TOPLEFT", box, "TOPLEFT", 10, -10)
    bar:SetSize(220, 20)
    bar:SetMinMaxValues(0, 100) bar:SetValue(70)
    bar:SetStatusBarColor(0.8, 0.14, 0.14, 1)
    local m = TD.EnsureRest(bar)
    m.bar:SetWidth(220) m.bar:SetMinMaxValues(0, 100) m.bar:SetValue(25) m:Show()
end
