-- Sim-Anleitung.  STEP=<Schluessel>  LEVEL=<Stufe>  AUTO=1 (wie beim ersten Mal)  CLASS=<Token>
UnitLevel = function() return tonumber(os.getenv("LEVEL") or "60") end
WeintCodex_CompanionSim = { v = 1, results = {},
    support = { PRIEST = { "test", "test", "early" }, DRUID = { "early", "early", "none" } } }
if os.getenv("CLASS") then UnitClass = function() return "", os.getenv("CLASS"), 1 end end
local SG = WeintCodex.SimGuide
SG.Open(os.getenv("STEP"))
Preview.root = _G.WeintCodexSimGuide
