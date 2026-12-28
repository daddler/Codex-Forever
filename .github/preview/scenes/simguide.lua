-- Sim-Anleitung.  STEP=<Schluessel>  LEVEL=<Stufe>  AUTO=1 (wie beim ersten Mal)
UnitLevel = function() return tonumber(os.getenv("LEVEL") or "60") end
WeintCodex_CompanionSim = { v = 1, results = {} }
local SG = WeintCodex.SimGuide
SG.Open(os.getenv("STEP"))
Preview.root = _G.WeintCodexSimGuide
