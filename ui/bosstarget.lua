--------------------------------------------------
-- WeintCodex :: Boss im Ziel - kleines Fenster mit Tipp und Faehigkeiten
--------------------------------------------------
-- 1.0.17.0 (Wunsch: "ein kleines Popup-Fenster mit den Faehigkeiten des
-- Bosses, sobald man diesen im Target hat. Abschaltbar im Dungeonkompendium").
--
-- Welcher Boss es ist, sagt die NPC-Nummer des Ziels (UIBossMod.CodexBoss:
-- data/boss_npcs.lua, sonst der Name). Gezeigt wird nur, was der Bestand
-- kennt: der gesammelte Tipp (J.Tip) und die Faehigkeiten (J.Abilities), deren
-- Namen allein der Client nennt - kennt er einen Zauber nicht, keine Zeile.
-- Weder Tipp noch Faehigkeit: kein Fenster. Schliessen per X gilt fuer diesen
-- Gegner, bis ein anderes Ziel kommt. Nichts wird gesendet.
-- Schalter: SavedData.bossTargetPopup (ab Werk an), auf der Bossseite.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIBossTarget = {}

local BT = WeintCodex.UIBossTarget
local K = WeintCodex.UIKit
local C = WeintCodex.Colors

BT.WIDTH = 300
BT.MAX_ABILITIES = 6

local frame, closedGuid, shownGuid

local function SD()
    local sd = WeintCodex.SavedData
    return type(sd) == "table" and sd or nil
end

function BT.Enabled()
    local sd = SD()
    if not sd then return true end
    if sd.bossTargetPopup == nil then return true end
    return sd.bossTargetPopup and true or false
end

function BT.SetEnabled(on)
    local sd = SD()
    if sd then sd.bossTargetPopup = on and true or false end
    if not on and frame then frame:Hide() end
end

-- Inhalt fuer einen Eintrag des Kompendiums: Name, Tipp, Faehigkeitsnamen.
-- nil, wenn es nichts zu zeigen gibt.
function BT.Content(codex, name)
    local J = WeintCodex.DungeonJournal
    if not (type(codex) == "table" and J) then return nil end
    local tip = J.Tip and J.Tip(codex.dungeon, codex.boss) or nil
    local abil = {}
    local DP = WeintCodex.DungeonPages
    for _, id in ipairs(J.Abilities and J.Abilities(codex.dungeon, codex.boss) or {}) do
        local n = DP and DP.AbilityText and DP.AbilityText(id)
        if type(n) == "string" and n ~= "" then
            abil[#abil + 1] = n
            if #abil >= BT.MAX_ABILITIES then break end
        end
    end
    if not tip and #abil == 0 then return nil end
    return { name = name or codex.de or codex.en or "?", tip = tip, abilities = abil }
end

local function Build()
    if frame then return frame end
    local f = CreateFrame("Frame", "WeintCodexBossTarget", UIParent)
    f:SetFrameStrata("MEDIUM")
    f:SetWidth(BT.WIDTH)
    f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 24, -220)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    K.Kachel(f)

    f.title = K.NewText(f, 13)
    f.title:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -10)
    f.title:SetPoint("RIGHT", f, "RIGHT", -30, 0)
    f.title:SetJustifyH("LEFT")
    f.title:SetTextColor(unpack(C.accent))

    local x = WeintCodex.CreateButton(f, { text = "×", height = 18, width = 18 })
    x:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, -6)
    x:SetScript("OnClick", function()
        closedGuid = shownGuid
        f:Hide()
    end)

    f.tip = K.NewText(f, 11)
    f.tip:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -6)
    f.tip:SetWidth(BT.WIDTH - 24)
    f.tip:SetJustifyH("LEFT")
    f.tip:SetTextColor(unpack(C.textNormal))

    f.abil = K.NewText(f, 11)
    f.abil:SetWidth(BT.WIDTH - 24)
    f.abil:SetJustifyH("LEFT")
    f.abil:SetTextColor(unpack(C.textMuted))

    f:Hide()
    frame = f
    return f
end

local function Height(t)
    local h = t.GetStringHeight and t:GetStringHeight()
    if type(h) ~= "number" or h <= 0 then h = 14 end
    return h
end

function BT.Show(content, guid)
    local f = Build()
    shownGuid = guid
    f.title:SetText(content.name)
    local h = 10 + Height(f.title)
    if content.tip then
        f.tip:SetText(content.tip)
        f.tip:Show()
        h = h + 6 + Height(f.tip)
    else
        f.tip:SetText("")
        f.tip:Hide()
    end
    f.abil:ClearAllPoints()
    f.abil:SetPoint("TOPLEFT", content.tip and f.tip or f.title, "BOTTOMLEFT", 0, -8)
    if #content.abilities > 0 then
        f.abil:SetText("Fähigkeiten: " .. table.concat(content.abilities, " · "))
        f.abil:Show()
        h = h + 8 + Height(f.abil)
    else
        f.abil:SetText("")
        f.abil:Hide()
    end
    f:SetHeight(h + 12)
    f:Show()
end

function BT.Hide()
    shownGuid = nil
    if frame then frame:Hide() end
end

function BT.Update()
    if not BT.Enabled() then return BT.Hide() end
    local BM = WeintCodex.UIBossMod
    local codex, guid
    if BM and BM.CodexBoss then codex, guid = BM.CodexBoss("target") end
    -- 1.0.17.6: In Instanzen sind Name und GUID des Ziels geheim (gemessen
    -- bei Targorr: Name, GUID und Leben geheim, nur "elite"/Stufe lesbar -
    -- nichts trennt ihn von Elite-Gegnern derselben Stufe). Dann zeigt das
    -- Fenster den Boss erst ab dem Pull, ueber den Kampf (ui/bossmod.lua).
    if not codex and BM and BM.fight and BM.fight.codex then
        codex, guid = BM.fight.codex, "fight:" .. tostring(BM.fight.start)
    end
    if not codex then
        closedGuid = nil
        return BT.Hide()
    end
    if guid and guid == closedGuid then return end
    if guid ~= closedGuid then closedGuid = nil end
    local name = _G.UnitName and K.Plain(_G.UnitName("target"))
    local content = BT.Content(codex, type(name) == "string" and name or nil)
    if not content then return BT.Hide() end
    BT.Show(content, guid)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_TARGET_CHANGED")
ev:RegisterEvent("ENCOUNTER_START")
ev:RegisterEvent("ENCOUNTER_END")
local function Run()
    local ok, err = pcall(BT.Update)
    if not ok and K.Report then K.Report("bosstarget", err) end
end
ev:SetScript("OnEvent", WeintCodex.Measured("Boss im Ziel", function(_, event)
    -- Beim Pull erst, nachdem der Bosskampf den Boss kennt.
    if event ~= "PLAYER_TARGET_CHANGED" and _G.C_Timer and _G.C_Timer.After then
        _G.C_Timer.After(0.3, Run)
    else
        Run()
    end
end))
