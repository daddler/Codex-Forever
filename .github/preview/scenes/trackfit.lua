-- Faehrte bei verschluesselter Kreaturenart (ui/trackfit.lua).  KIND=6
local TF, GT, K = WeintCodex.UITrackFit, WeintCodex.UIGatherTrack, WeintCodex.UIKit
local NAMES = { [1494] = "Wildtiere aufspüren", [19879] = "Drachkin aufspüren", [19878] = "Dämonen aufspüren", [19880] = "Elementare aufspüren",
    [19882] = "Riesen aufspüren", [19884] = "Untote aufspüren", [19883] = "Humanoide aufspüren" }
GT.SpellName = function(id) return NAMES[id] end
GT.SpellOn = function(id) return id == 1494 end          -- Wildtiere laeuft
local box = CreateFrame("Frame", nil, UIParent)
box:SetSize(340, 90) box:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
Preview.root = box
local banner = CreateFrame("Frame", nil, box)
banner:SetSize(260, 30) banner:SetPoint("CENTER", box, "CENTER", 0, 0)
TF.sealed = tonumber(os.getenv("KIND") or "6")
TF.Tile(banner, 0, 1, 1)
TF.TileFrame():SetParent(box)
