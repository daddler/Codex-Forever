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
local Instance, probe -- unten gesetzt (1.1.1.0 nutzt beide schon in BT.FromGame)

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

-- 1.1.1.0 (Spieler: "nur wenn man im Kompendium den Haken fuer den Boss
-- entfernt, soll es nicht mehr kommen"): Abschalten je Boss, dauerhaft.
-- Das X schliesst nur, bis der Boss wieder ins Ziel kommt.
function BT.BossOn(dungeon, boss)
    local sd = SD()
    local off = sd and type(sd.bossTargetOff) == "table" and sd.bossTargetOff[tostring(dungeon) .. "/" .. tostring(boss)]
    return not off
end
function BT.SetBossOn(dungeon, boss, on)
    local sd = SD()
    if not sd then return end
    sd.bossTargetOff = type(sd.bossTargetOff) == "table" and sd.bossTargetOff or {}
    sd.bossTargetOff[tostring(dungeon) .. "/" .. tostring(boss)] = (not on) or nil
    if not on and shownGuid and shownGuid:find(tostring(dungeon) .. "/" .. tostring(boss), 1, true) then BT.Hide() end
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
    if not BT.BossOn(codex.dungeon, codex.boss) then BT.last = "für diesen Boss im Kompendium abgeschaltet" return nil end
    local tip = J.Tip and J.Tip(codex.dungeon, codex.boss) or nil
    local abil = {}
    local DP = WeintCodex.DungeonPages
    -- 1.1.2.0: Raidbosse tragen ihre Faehigkeiten in data/raids.lua.
    local RD = WeintCodex.RaidData
    local ids = (codex.raid and RD and RD.Abilities and RD.Abilities(codex.dungeon, codex.boss))
        or (J.Abilities and J.Abilities(codex.dungeon, codex.boss)) or {}
    for _, id in ipairs(ids) do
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
    -- Neues Ziel: ein Schliessen per X gilt nicht mehr (1.1.1.0, Wunsch:
    -- "soll immer wieder auftauchen, wenn man den Boss anvisiert").
    closedGuid = nil
    local BM = WeintCodex.UIBossMod
    local codex, guid
    if BM and BM.CodexBoss then codex, guid = BM.CodexBoss("target") end
    if codex then BT.last = "erkannt über Nummer/Name" end
    -- 1.1.1.0: Name und GUID geheim (Instanz) - was das Spiel trotzdem sagt.
    if not codex then codex, guid = BT.FromGame() end
    -- Im Kampf bleibt das Fenster des Kampfes stehen, auch wenn ein Add ins Ziel kommt.
    if not codex and BM and BM.fight and type(shownGuid) == "string" and shownGuid:find("^enc:") then return end
    if not codex then
        closedGuid = nil
        BT.Hide()
        return BT.Probe()
    end
    BT.EndProbe()
    local name = _G.UnitName and K.Plain(_G.UnitName("target"))
    if type(name) ~= "string" then name = BT.BossName(codex.dungeon, codex.boss) end
    local content = BT.Content(codex, name)
    if not content then BT.last = "erkannt, aber weder Tipp noch Fähigkeit im Bestand" return BT.Hide() end
    BT.Show(content, guid)
end

-- 1.1.1.0 (Spieler: "kein PopUp, wenn man einen Boss anvisiert"): ohne
-- offenen Namen zwei Wege, die das Spiel selbst beantwortet:
--  * das Ziel steht im Bossrahmen (boss1-5) eines laufenden Kampfes, dessen
--    Encounter-Nummer den Boss nennt (gemessen offen bei Targorr, 1.1.1.0);
--  * das Spiel nennt das Ziel einen Boss (UnitIsBossMob) und in dieser
--    Instanz passt genau EIN Boss zur Stufe. Mehrere -> keiner (raten nie).
local function IsBossFrame(u)
    if not _G.UnitIsUnit then return false end
    for i = 1, 5 do
        local ok, v = pcall(_G.UnitIsUnit, u, "boss" .. i)
        if ok and K.Plain(v) == true then return true end
    end
    return false
end
function BT.FromGame()
    local u = "target"
    if not (_G.UnitExists and K.Bool(_G.UnitExists(u), false)) then BT.last = "kein Ziel" return nil end
    local BM = WeintCodex.UIBossMod
    local f = BM and BM.fight
    if f and type(f.codex) == "table" and (IsBossFrame(u) or (BM.LooksLikeBoss and BM.LooksLikeBoss(u, f.codex))) then
        BT.last = "erkannt über Bossrahmen + Encounter-Nummer"
        return f.codex, "enc:" .. f.codex.dungeon .. "/" .. f.codex.boss
    end
    local boss
    if _G.UnitIsBossMob then
        local ok, v = pcall(_G.UnitIsBossMob, u)
        boss = ok and K.Plain(v)
    end
    if boss ~= true then
        BT.last = (type(boss) == "boolean" and "Spiel sagt: kein Boss") or "Spiel sagt nicht, ob Boss"
        return nil
    end
    local inst = Instance()
    local level = _G.UnitLevel and K.Plain(_G.UnitLevel(u))
    local n = inst and BT.Candidates(inst, level) or 0
    if n == 1 then
        local p = probe.cands[1]
        BT.last = "erkannt: Boss laut Spiel, einziger Boss dieser Stufe"
        return { dungeon = p[1], boss = p[2] }, "lvl:" .. p[1] .. "/" .. p[2]
    end
    BT.last = string.format("Boss laut Spiel, aber %d Bosse passen zur Stufe %s", n, tostring(level))
    return nil
end

-- Beim Kampfbeginn: die Encounter-Nummer nennt den Boss (offen gemessen bei
-- Targorr) - das Fenster kommt, egal was im Ziel steht. Ein Schliessen per X
-- gilt nur, solange derselbe Boss im Ziel bleibt.
function BT.OnEncounter(codex)
    if not BT.Enabled() then return end
    if type(codex) ~= "table" or not codex.dungeon then codex = BT.FromGame() end
    if type(codex) ~= "table" then return end
    -- Gerade eben per X geschlossen, Boss noch im Ziel: nicht gleich wieder.
    if closedGuid and closedGuid:find(codex.dungeon .. "/" .. codex.boss, 1, true) then return end
    local content = BT.Content(codex, BT.BossName(codex.dungeon, codex.boss))
    if content then
        BT.last = "beim Kampfbeginn über die Encounter-Nummer"
        BT.Show(content, "enc:" .. codex.dungeon .. "/" .. codex.boss)
    end
end

--------------------------------------------------
-- 1.0.17.6: Boss ueber die eigene Lage (Wunsch: "Fenster, wenn man den Boss
-- im Target hat"). In Instanzen sind Name, GUID, Leben, Modell und sogar
-- die Breite des Namens geheim (gemessen bei Targorr gegen einen Elite-
-- Gegner derselben Stufe: nur "elite" und die Stufe lesbar). Darum: ein
-- Elite-Ziel, dessen Stufe zu einem Boss dieser Instanz passt (J.BOSS_LEVEL),
-- und die eigene Lage (ui/dungeonpos.lua) liegt hoechstens BT.NEAR yd von
-- der Stelle dieses Bosses (data/dungeonpins.lua) -> dieser Boss. Gemessen
-- wird nur kurz (BT.PROBE_TIME s), nie im Kampf, nie bei verfolgter Quest
-- (DP.Hold lehnt dann ab). Begleiter gleicher Stufe neben dem Boss zaehlen
-- mit - das ist der bekannte Preis.
--------------------------------------------------
BT.NEAR = 45     -- 1.1.1.0: Jaeger ziehen aus 35-40 m (Targorr: "nicht naeher als 30 m")
BT.PROBE_TIME = 12   -- 1.1.1.0: die erste Lage braucht Anlauf
probe = { cands = {}, n = 0 }
BT.probe = probe
local pframe = CreateFrame("Frame")

function Instance()
    if not (_G.IsInInstance and _G.GetInstanceInfo) then return nil end
    local ok, inside = pcall(_G.IsInInstance)
    if not ok or not K.Bool(inside, false) then return nil end
    local id = K.Plain(select(8, _G.GetInstanceInfo()))
    return type(id) == "number" and id or nil
end

-- Bosse dieser Instanz, deren Stufe passt (mit Stelle auf der Karte).
function BT.Candidates(inst, level)
    local J = WeintCodex.DungeonJournal
    local pins = WeintCodex.DungeonPins and WeintCodex.DungeonPins[inst]
    local n = 0
    if not (J and J.BOSS_LEVEL and pins and type(level) == "number") then return n end
    for _, p in ipairs(pins) do
        local l = J.BOSS_LEVEL[p[1]] and J.BOSS_LEVEL[p[1]][p[2]]
        if l and level >= l[1] and level <= (l[2] or l[1]) then  -- 1.1.1.0: genau, Hamhock hatte 3 Kandidaten
            n = n + 1
            probe.cands[n] = p
        end
    end
    for i = n + 1, #probe.cands do probe.cands[i] = nil end
    return n
end

-- Deutscher Name eines Bosses aus data/boss_npcs.lua.
local deNames
function BT.BossName(dungeon, boss)
    -- 1.1.1.0: zuerst der Name im deutschen Client (modules/bossid.lua).
    local BID = WeintCodex.BossID
    local n = BID and BID.DeName(dungeon, boss)
    if n then return n end
    if not deNames then
        deNames = {}
        for _, e in pairs(WeintCodex.BossNpcs or {}) do
            local k = e[1] .. "/" .. e[2]
            if not deNames[k] then deNames[k] = e[5] or e[3] or e[4] end
        end
    end
    return deNames[dungeon .. "/" .. boss]
end

function BT.EndProbe()
    if not probe.active then return end
    probe.active = false
    pframe:SetScript("OnUpdate", nil)
    local DP = WeintCodex.UIDungeonPos
    if DP and DP.Release then DP.Release("bosstarget") end
end

-- Liegt die eigene Lage nahe an einem Kandidaten? Dann der Eintrag.
function BT.Near(inst)
    local DP = WeintCodex.UIDungeonPos
    local best, bestD
    local d0, n0, fixed
    for i = 1, probe.n do
        local p = probe.cands[i]
        local b = DP.Bounds(inst, p[3])
        local u, v = DP.OnFloor(inst, p[3])
        if b and u then
            fixed = true
            local dx = (u - p[4]) * (b[4] - b[3])
            local dy = (v - p[5]) * (b[2] - b[1])
            local d = math.sqrt(dx * dx + dy * dy)
            if not d0 or d < d0 then d0, n0 = d, p end
            if d <= BT.NEAR and (not bestD or d < bestD) then best, bestD = p, d end
        end
    end
    -- 1.1.1.0: fuer /wcui bosse - lag keine eigene Lage vor, oder war sie weit weg?
    local x, y
    if DP.Get then x, y = DP.Get(inst) end
    probe.seen = probe.seen or {}
    probe.seen.fix = fixed or false
    probe.seen.raw = x and string.format("%.1f/%.1f", x, y) or nil
    if d0 then probe.seen.d, probe.seen.boss = d0, n0[2] end
    if n0 then probe.seen.uv = string.format("%.3f/%.3f", DP.OnFloor(inst, n0[3])) end
    return best
end

-- Was die Lage-Suche zuletzt sah (fuer den Bericht).
function BT.LageText()
    local s = probe.seen
    if not s then return nil end
    if not s.fix then
        return s.raw and ("eigene Lage " .. s.raw .. ", aber nicht auf der Karte dieser Ebene") or "keine eigene Lage gemessen"
    end
    return string.format("nächster passender Boss %s in %d m (Lage %s auf der Karte)", tostring(s.boss), math.floor(s.d + 0.5), tostring(s.uv))
end

local function ProbeStep()
    if not probe.active then return end
    if K.InCombat() or _G.GetTime() - probe.t0 > BT.PROBE_TIME then
        BT.last = (BT.last or "") .. " → " .. (BT.LageText() or string.format("nicht näher als %d m an einem Boss", BT.NEAR))
        return BT.EndProbe()
    end
    local p = BT.Near(probe.inst)
    if not p then return end
    BT.EndProbe()
    BT.last = (BT.last or "") .. " → erkannt über Lage"
    local codex = { dungeon = p[1], boss = p[2] }
    local key = "pos:" .. p[1] .. "/" .. p[2]
    if key == closedGuid then return end
    local content = BT.Content(codex, BT.BossName(p[1], p[2]))
    if content then BT.Show(content, key) end
end

function BT.Probe()
    BT.EndProbe()
    if not BT.Enabled() or K.InCombat() then return end
    local u = "target"
    if not (_G.UnitExists and K.Bool(_G.UnitExists(u), false)) then return end
    if not (_G.UnitCanAttack and K.Bool(_G.UnitCanAttack("player", u), false)) then return end
    local cls = _G.UnitClassification and K.Plain(_G.UnitClassification(u))
    if cls ~= "elite" and cls ~= "worldboss" and cls ~= "rareelite" then
        BT.last = (BT.last or "") .. " · kein Elite (" .. tostring(cls) .. ")" return
    end
    local inst = Instance()
    local level = _G.UnitLevel and K.Plain(_G.UnitLevel(u))
    probe.n = inst and BT.Candidates(inst, level) or 0
    if probe.n == 0 then BT.last = (BT.last or "") .. " · Lage: kein Boss dieser Stufe mit Kartenstelle" return end
    local DP = WeintCodex.UIDungeonPos
    if not (DP and DP.Hold and DP.Hold(inst, "bosstarget")) then
        BT.last = (BT.last or "") .. " · Lage: Dungeonposition nicht verfügbar" return
    end
    BT.last = (BT.last or "") .. string.format(" · Lage: %d Kandidaten, suche %d s", probe.n, BT.PROBE_TIME)
    probe.seen = nil
    probe.active, probe.inst, probe.t0 = true, inst, _G.GetTime()
    pframe:SetScript("OnUpdate", ProbeStep)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_TARGET_CHANGED")
ev:SetScript("OnEvent", WeintCodex.Measured("Boss im Ziel", function()
    local ok, err = pcall(BT.Update)
    if not ok and K.Report then K.Report("bosstarget", err) end
end))
