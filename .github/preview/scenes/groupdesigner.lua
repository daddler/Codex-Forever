-- Editor „Symbole auf den Rahmen“.  CLASS=DRUID KIND=raid SEL=hot1 DO=<Lua>
-- Bilder der Zauber nur mit TILES=<Ordner> (Dateien <Zaubernummer>.blp, nie ins Repository).
local GD, GP, K = WeintCodex.UIGroupDesigner, WeintCodex.UIGroupPlace, WeintCodex.UIKit
local class = os.getenv("CLASS") or "DRUID"
UnitClass = function() return class, class end
UnitName = function() return "Liora" end
RAID_CLASS_COLORS = { DRUID = { r = 1, g = 0.49, b = 0.04 }, PRIEST = { r = 1, g = 1, b = 1 }, PALADIN = { r = 0.96, g = 0.55, b = 0.73 } }
PowerBarColor = { MANA = { r = 0.1, g = 0.35, b = 0.95 } }
C_Spell = C_Spell or {}
C_Spell.GetSpellTexture = function(id) return id end
C_Spell.GetSpellName = function(id) return ({ [774] = "Verjüngung", [8936] = "Nachwachsen", [1126] = "Mal der Wildnis", [467] = "Dornen", [29166] = "Anregen", [2893] = "Vergiftung aufheben", [139] = "Erneuerung" })[id] end
WeintCodex.UIClickCast.Spellbook = function()
    return { { id = 774 }, { id = 2893 }, { id = 740 }, { id = 18562 }, { id = 5185 } }
end
local box = CreateFrame("Frame", nil, UIParent)
box:SetSize(742, GD.HEIGHT + 32)
box:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
local bg = box:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints(box) bg:SetColorTexture(unpack(WeintCodex.Colors.bgDark))
local w = GD.Build(box, 710)
w:SetPoint("TOPLEFT", box, "TOPLEFT", 16, -16)
_G.Editor = w
if os.getenv("DO") then assert(loadstring(os.getenv("DO")))() end
w.state.kind = os.getenv("KIND") or "party"
w.state.sel = os.getenv("SEL")
w.Sync()
Preview.root = box
