-- Gruppenrahmen im Testmodus (fuenf Beispielspieler).  CLASS=MAGE N=5
local GF, K = WeintCodex.UIGroupFrames, WeintCodex.UIKit
local class = os.getenv("CLASS") or "MAGE"
UnitClass = function() return class, class end
local box = CreateFrame("Frame", nil, UIParent)
box:SetSize(150, 240) box:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
Preview.root = box
RAID_CLASS_COLORS = RAID_CLASS_COLORS or {}
for i = 1, 5 do
    local b = CreateFrame("Button", nil, box)
    b._wcTest = true
    GF._Style(b)
    local w, h = K.Get("groupframes", "partyWidth"), K.Get("groupframes", "partyHeight")
    b:SetSize(w, h) b:Layout(w, h)
    b:SetPoint("TOPLEFT", box, "TOPLEFT", 14, -10 - (i - 1) * (h + 4))
    local c = b._wc
    c.health:SetMinMaxValues(0, 1) c.health:SetValue(0.9)
    GF.Paint(c, 0.25, 0.6, 0.75, false)
    c.name:SetText(({ "Brunhild", "Liora", "Tamsin", "Orwen", "Kaelen" })[i])
    c.status:SetText("90%")
    GF.TestIcon(b, i)
    b:Show()
end
