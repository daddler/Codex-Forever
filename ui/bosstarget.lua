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
-- Weder Tipp noch Faehigkeit: seit 1.1.29.0 sagt das Fenster genau das (vorher
-- blieb es stumm weg und sah aus wie ein Fehler). Schliessen per X gilt fuer
-- diesen Gegner, bis ein anderes Ziel kommt. Nichts wird gesendet.
--
-- 1.1.29.0 (Spieler: "der Tipp geht nicht bei jedem Boss auf, meist erst im
-- Kampf, und auch das nicht immer"). Woran es lag:
--   * die Suche ueber die eigene Lage gab nach 12 s auf - wer aus der Ferne
--     anvisierte und dann hinlief, bekam nichts;
--   * in den neuen Dungeons fand sie nie etwas: keine Kartengrenzen;
--   * Stufe allein trennt Boss und Gefolge selten - jetzt zaehlen Rang, Art,
--     Geschlecht und Klasse mit (data/boss_sigs.lua, BT.Fits);
--   * beim Kampfbeginn hing das Fenster am Modul der Bosskaempfe - war der
--     Komfort aus, kam es nie. Jetzt hoert es selbst zu.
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
local ownFight          -- laufender Bosskampf (eigenes ENCOUNTER_START), Eintrag des Kompendiums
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
    if not tip and #abil == 0 then
        if not BT.Known(codex.dungeon, codex.boss) then return nil end
        tip = "Zu diesem Boss ist noch kein Tipp gesammelt."
    end
    return { name = name or codex.de or codex.en or "?", tip = tip, abilities = abil }
end

-- Steht dieser Boss im Kompendium (Dungeon oder Schlachtzug)?
function BT.Known(dungeon, boss)
    for _, S in ipairs({ WeintCodex.DungeonData or {}, WeintCodex.RaidData or {} }) do
        local d = S.Get and S.Get(dungeon)
        for _, b in ipairs(d and d.bosses or {}) do
            if b.id == boss then return true end
        end
    end
    return false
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

    f.how = K.NewText(f, 10)
    f.how:SetWidth(BT.WIDTH - 24)
    f.how:SetJustifyH("LEFT")
    f.how:SetTextColor(unpack(C.textMuted))

    f:Hide()
    frame = f
    return f
end

local function Height(t)
    local h = t.GetStringHeight and t:GetStringHeight()
    if type(h) ~= "number" or h <= 0 then h = 14 end
    return h
end

BT.HOW = {
    ["sig:"] = "Erkannt an Stufe und Art des Gegners.",
    ["pos:"] = "Erkannt an Stufe und deinem Standort.",
}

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
    -- Woran erkannt, wenn das Spiel den Namen nicht nennt (1.1.29.0).
    local how = type(guid) == "string" and BT.HOW[guid:sub(1, 4)] or nil
    f.how:SetText(how or "")
    f.how:SetShown(how ~= nil)
    if how then
        f.how:ClearAllPoints()
        f.how:SetPoint("TOPLEFT", (#content.abilities > 0 and f.abil) or (content.tip and f.tip) or f.title, "BOTTOMLEFT", 0, -8)
        h = h + 8 + Height(f.how)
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
    if not codex and ((BM and BM.fight) or ownFight) and type(shownGuid) == "string" and shownGuid:find("^enc:") then return end
    -- 1.1.29.0: Stufe, Rang, Art, Geschlecht und Klasse passen auf genau einen.
    if not codex then codex, guid = BT.FromSig("target") end
    if not codex then
        BT.Hide()
        return BT.Probe()
    end
    BT.EndProbe()
    local name = _G.UnitName and K.Plain(_G.UnitName("target"))
    if type(name) ~= "string" then name = BT.BossName(codex.dungeon, codex.boss) end
    local content = BT.Content(codex, name)
    if not content then return BT.Hide() end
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
    local c = f and type(f.codex) == "table" and f.codex or ownFight
    if c and (IsBossFrame(u) or (BM and BM.LooksLikeBoss and BM.LooksLikeBoss(u, c))) then
        BT.last = "erkannt über Bossrahmen + Encounter-Nummer"
        return c, "enc:" .. c.dungeon .. "/" .. c.boss
    end
    if IsBossFrame(u) then return BT.FromSig(u, true) end
    local boss
    if _G.UnitIsBossMob then
        local ok, v = pcall(_G.UnitIsBossMob, u)
        boss = ok and K.Plain(v)
    end
    if boss ~= true then
        BT.last = (type(boss) == "boolean" and "Spiel sagt: kein Boss") or "Spiel sagt nicht, ob Boss"
        return nil
    end
    return BT.FromSig(u, true)
end

-- Beim Kampfbeginn: die Encounter-Nummer nennt den Boss (offen gemessen bei
-- Targorr) - das Fenster kommt, egal was im Ziel steht. Ein Schliessen per X
-- gilt nur, solange derselbe Boss im Ziel bleibt.
function BT.OnEncounter(codex)
    if type(codex) ~= "table" or not codex.dungeon then codex = BT.FromGame() end
    if type(codex) ~= "table" then return end
    -- 1.1.29.0: stimmte, was vorher erkannt war? Nur gezaehlt, fuer /wcui bosse.
    local key = codex.dungeon .. "/" .. codex.boss
    if BT.guess then
        local w = BT.guess == key and "right" or "wrong"
        BT.stats[w] = BT.stats[w] + 1
        if w == "wrong" then BT.stats.lastWrong = BT.guess .. " statt " .. key end
        BT.guess = nil
    end
    if not BT.Enabled() then return end
    -- Gerade eben per X geschlossen, Boss noch im Ziel: nicht gleich wieder.
    if closedGuid and closedGuid:find(key, 1, true) then return end
    BT.EndProbe()
    local content = BT.Content(codex, BT.BossName(codex.dungeon, codex.boss))
    if content then
        BT.last = "beim Kampfbeginn über die Encounter-Nummer"
        BT.Show(content, "enc:" .. key)
    end
end

--------------------------------------------------
-- 1.1.29.0: Boss an seinen Merkmalen. Offen lesbar bleiben im Dungeon Stufe
-- und Rang (gemessen); Art, Geschlecht und Klasse nimmt, wer sie bekommt -
-- was geheim ist, zaehlt nicht mit, es passt dann eben mehr. Verglichen wird
-- mit ALLEN Gegnern der Instanz (data/boss_sigs.lua, Stand Classic - die
-- Stufen der Bosse stimmen bei 186 von 192 mit Forever ueberein). Genau ein
-- lebender Boss und kein anderer Gegner: der ist es. Sonst nie geraten.
--------------------------------------------------
BT.stats = { right = 0, wrong = 0 }
local RANK = { normal = 0, elite = 1, rareelite = 2, worldboss = 3, rare = 4 }
local CLASS = { WARRIOR = 1, PALADIN = 2, ROGUE = 4, MAGE = 8 }
local KIND = { Wildtier = 1, Drachkin = 2, ["Dämon"] = 3, Elementar = 4, Riese = 5, Untoter = 6, Humanoid = 7,
    Mechanisch = 9, Beast = 1, Dragonkin = 2, Demon = 3, Elemental = 4, Giant = 5, Undead = 6, Mechanical = 9 }

local rd = { level = false, rank = false, kind = false, sex = false, class = false }
BT.read = rd
local function Ask(fn, u)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, u)
    if not ok then return nil end
    return K.Plain(a), K.Plain(b)
end
function BT.Read(u)
    local v = Ask(_G.UnitLevel, u)
    rd.level = type(v) == "number" and v or false
    rd.rank = RANK[Ask(_G.UnitClassification, u) or ""] or false
    local name, id = Ask(_G.UnitCreatureType, u)
    rd.kind = (type(id) == "number" and id > 0 and id) or (type(name) == "string" and KIND[name]) or false
    v = Ask(_G.UnitSex, u)
    rd.sex = (v == 2 or v == 3) and v or false
    local _, token = Ask(_G.UnitClass, u)
    rd.class = type(token) == "string" and CLASS[token] or false
    return rd
end

local function Row(text, dungeon, boss)
    local a, b, r, t, s, c = text:match("^(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)$")
    if not a then return nil end
    return { tonumber(a), tonumber(b), tonumber(r), tonumber(t), tonumber(s), tonumber(c), dungeon, boss }
end

-- Zeilen der Instanz, einmal gebaut: bosses, trash, known (kennt der Bestand
-- alle Gegner?), raid.
local rowsOf = {}
function BT.Rows(inst)
    if rowsOf[inst] then return rowsOf[inst] end
    local S = WeintCodex.BossSigs or {}
    local J, BID, D = WeintCodex.DungeonJournal, WeintCodex.BossIds, WeintCodex.DungeonData
    local out = { bosses = {}, trash = {}, known = S.TRASH and S.TRASH[inst] ~= nil or false, raid = false }
    for _, id in ipairs(BID and BID.INSTANCE and BID.INSTANCE[inst] or {}) do
        local d = D and D.Get and D.Get(id)
        for _, b in ipairs(d and d.bosses or {}) do
            local l = J and J.BOSS_LEVEL and J.BOSS_LEVEL[id] and J.BOSS_LEVEL[id][b.id]
            local text = S.BOSS and S.BOSS[id .. "/" .. b.id]
            if text then
                local first = #out.bosses + 1
                for part in text:gmatch("[^;]+") do out.bosses[#out.bosses + 1] = Row(part, id, b.id) end
                -- Ein Gegner, und Forever nennt eine Stufe: die gilt.
                if l and #out.bosses == first then
                    out.bosses[first][1], out.bosses[first][2] = l[1], l[2] or l[1]
                end
            else
                -- Neuer Boss: nur die Stufe, oder nicht einmal die (passt dann immer).
                out.bosses[#out.bosses + 1] = { l and l[1] or false, l and (l[2] or l[1]) or false, false, false, 0, false, id, b.id }
            end
        end
    end
    for part in (S.TRASH and S.TRASH[inst] or ""):gmatch("[^;]+") do out.trash[#out.trash + 1] = Row(part) end
    if #out.bosses == 0 then
        for _, r in ipairs(WeintCodex.RaidData and WeintCodex.RaidData.All and WeintCodex.RaidData.All() or {}) do
            if r.instance == inst then
                out.raid = true
                for _, b in ipairs(r.bosses or {}) do
                    out.bosses[#out.bosses + 1] = { -1, -1, false, false, 0, false, r.id, b.id }
                end
            end
        end
    end
    rowsOf[inst] = out
    return out
end

local function Fits(row, raid)
    -- Totenkopf im Dungeon: die Stufe ist nur "viel hoeher", keine Zahl.
    local lv = rd.level
    if lv and row[1] and (raid or lv > 0) and (lv < row[1] or lv > row[2]) then return false end
    if rd.rank and row[3] and rd.rank ~= row[3] then return false end
    if rd.kind and row[4] and rd.kind ~= row[4] then return false end
    if rd.sex and row[5] ~= 0 and rd.sex ~= row[5] then return false end
    if rd.class and row[6] and rd.class ~= row[6] then return false end
    return true
end

local fits = { n = 0, trash = 0, known = false }
BT.fits = fits
-- Welche lebenden Bosse passen (fits[1..n] = Zeile), wie viele andere Gegner?
function BT.Fits(inst, u)
    local rows = BT.Rows(inst)
    local DR = WeintCodex.UIDungeonRun
    BT.Read(u)
    fits.n, fits.trash, fits.known, fits.raid = 0, 0, rows.known, rows.raid
    for _, row in ipairs(rows.bosses) do
        if Fits(row, rows.raid) and not (DR and DR.Killed and DR.Killed(inst, row[7], row[8])) then
            local dup
            for i = 1, fits.n do if fits[i][7] == row[7] and fits[i][8] == row[8] then dup = true end end
            if not dup then fits.n = fits.n + 1 fits[fits.n] = row end
        end
    end
    for i = fits.n + 1, #fits do fits[i] = nil end
    for _, row in ipairs(rows.trash) do if Fits(row) then fits.trash = fits.trash + 1 end end
    return fits
end

local function Foe(u)
    if not (_G.UnitExists and K.Bool(_G.UnitExists(u), false)) then return false end
    if _G.UnitIsPlayer and K.Bool(_G.UnitIsPlayer(u), false) then return false end
    if not (_G.UnitCanAttack and K.Bool(_G.UnitCanAttack("player", u), false)) then return false end
    return not (_G.UnitIsDead and K.Bool(_G.UnitIsDead(u), false))
end

-- isBoss: das Spiel selbst nennt die Einheit einen Boss (UnitIsBossMob oder
-- Bossrahmen) - dann zaehlen die anderen Gegner nicht mit.
function BT.FromSig(u, isBoss)
    local inst = Instance()
    if not inst then return nil end
    if not Foe(u) then BT.last = "kein lebender Gegner im Ziel" return nil end
    local f = BT.Fits(inst, u)
    -- Im Schlachtzug kennt der Bestand das Gefolge nicht: nur der Totenkopf.
    if f.raid and rd.level ~= -1 then f.n = 0 end
    if f.n == 1 and (isBoss or f.raid or (f.known and f.trash == 0 and rd.level and rd.level > 0 and rd.rank)) then
        local key = f[1][7] .. "/" .. f[1][8]
        if u == "target" then BT.guess = key end
        BT.last = isBoss and "erkannt: Boss laut Spiel, nur einer passt" or "erkannt an Stufe, Rang und Art"
        return { dungeon = f[1][7], boss = f[1][8], raid = f.raid or nil }, "sig:" .. key
    end
    BT.last = string.format("%s%d Bosse und %d andere Gegner passen (%s)", isBoss and "Boss laut Spiel, aber " or "",
        f.n, f.trash, BT.ReadText())
    return nil
end

-- Was der Client offen sagt - fuer den Bericht ("?" = geheim oder unbekannt).
function BT.ReadText()
    local function v(x) return x and tostring(x) or "?" end
    return string.format("Stufe %s, Rang %s, Art %s, Geschlecht %s, Klasse %s", v(rd.level), v(rd.rank), v(rd.kind),
        v(rd.sex), v(rd.class))
end

--------------------------------------------------
-- 1.0.17.6: Boss ueber die eigene Lage (Wunsch: "Fenster, wenn man den Boss
-- im Target hat"). In Instanzen sind Name, GUID, Leben, Modell und sogar
-- die Breite des Namens geheim (gemessen bei Targorr gegen einen Elite-
-- Gegner derselben Stufe: nur "elite" und die Stufe lesbar). Darum: ein
-- Elite-Ziel, dessen Stufe zu einem Boss dieser Instanz passt (J.BOSS_LEVEL),
-- und die eigene Lage (ui/dungeonpos.lua) liegt hoechstens BT.NEAR yd von
-- der Stelle dieses Bosses (data/dungeonpins.lua) -> dieser Boss. Gemessen
-- wird hoechstens BT.PROBE_TIME s, nie im Kampf, nie bei verfolgter Quest
-- (DP.Hold lehnt dann ab). Begleiter mit denselben Merkmalen neben dem Boss
-- zaehlen mit - das ist der bekannte Preis.
--------------------------------------------------
-- 1.1.29.0: gemessen wird, solange der Gegner im Ziel bleibt (hoechstens
-- BT.PROBE_TIME s) - vorher 12 s, zu kurz fuer den Weg zum Boss. Verglichen
-- wird in Weltkoordinaten (DM.PinWorld), so zaehlen auch die neuen Dungeons.
-- Stehen zwei Kandidaten fast gleich weit weg (BT.CLEAR), wird gewartet.
BT.NEAR = 45     -- 1.1.1.0: Jaeger ziehen aus 35-40 m (Targorr: "nicht naeher als 30 m")
BT.CLEAR = 10
BT.PROBE_TIME = 180
BT.PROBE_STEP = 0.25
probe = { cands = {}, n = 0, active = false, t0 = false, nextAt = 0, why = false }
BT.probe = probe
local pframe = CreateFrame("Frame")

function Instance()
    if not (_G.IsInInstance and _G.GetInstanceInfo) then return nil end
    local ok, inside = pcall(_G.IsInInstance)
    if not ok or not K.Bool(inside, false) then return nil end
    local id = K.Plain(select(8, _G.GetInstanceInfo()))
    return type(id) == "number" and id or nil
end

-- Bosse dieser Instanz, die in Frage kommen (mit Stelle auf der Karte):
-- `only` = Treffer aus BT.Fits; ohne sie entscheidet die Stufe allein.
function BT.Candidates(inst, level, only)
    local J = WeintCodex.DungeonJournal
    local DR = WeintCodex.UIDungeonRun
    local pins = WeintCodex.DungeonPins and WeintCodex.DungeonPins[inst]
    local n = 0
    if not pins then return n end
    for _, p in ipairs(pins) do
        local ok
        if only then
            for i = 1, only.n do if only[i][7] == p[1] and only[i][8] == p[2] then ok = true break end end
        else
            local l = J and J.BOSS_LEVEL and J.BOSS_LEVEL[p[1]] and J.BOSS_LEVEL[p[1]][p[2]]
            ok = l and type(level) == "number" and level >= l[1] and level <= (l[2] or l[1])
                and not (DR and DR.Killed and DR.Killed(inst, p[1], p[2]))
        end
        if ok then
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
probe.seen = { fix = false, raw = false, d = false, boss = false, tie = false }
function BT.Near(inst)
    local DP, DM = WeintCodex.UIDungeonPos, WeintCodex.UIDungeonMap
    local s = probe.seen
    s.tie = false
    local x, y = DP.Get(inst)
    if not x then return nil end
    local best, d1, d2
    for i = 1, probe.n do
        local p = probe.cands[i]
        local px, py = DM.PinWorld(inst, p)
        if px then
            local d = math.sqrt((x - px) ^ 2 + (y - py) ^ 2)
            if not d1 or d < d1 then
                -- Derselbe Boss auf zwei Ebenen ist kein zweiter Kandidat.
                if best and best[2] ~= p[2] then d2 = d1 end
                best, d1 = p, d
            elseif best[2] ~= p[2] and (not d2 or d < d2) then
                d2 = d
            end
        end
    end
    -- fuer /wcui bosse
    s.fix, s.x, s.y, s.d, s.boss = true, x, y, d1 or false, best and best[2] or false
    if not best or d1 > BT.NEAR then return nil end
    if d2 and d2 - d1 < BT.CLEAR then s.tie = true return nil end
    return best
end

-- Was die Lage-Suche zuletzt sah (fuer den Bericht).
function BT.LageText()
    local s = probe.seen
    if probe.why then return probe.why end
    if not s.fix then return "keine eigene Lage gemessen" end
    if not s.d then return string.format("eigene Lage %.0f/%.0f, aber kein Kandidat mit Stelle", s.x, s.y) end
    return string.format("nächster passender Boss %s in %d m%s", tostring(s.boss), math.floor(s.d + 0.5),
        s.tie and ", ein zweiter steht fast gleich nah" or "")
end

local function ProbeStep()
    if not probe.active then return end
    local now = _G.GetTime()
    if now < probe.nextAt then return end
    probe.nextAt = now + BT.PROBE_STEP
    if K.InCombat() or now - probe.t0 > BT.PROBE_TIME then return BT.EndProbe() end
    -- Die Messung kann spaeter frei werden (Quest nicht mehr verfolgt).
    local DP = WeintCodex.UIDungeonPos
    if not DP.Hold(probe.inst, "bosstarget") then
        probe.why = (DP.HaltText and DP.HaltText()) or (DP.QuestTracked() and "eine Quest wird verfolgt, darum keine eigene Lage")
            or "Dungeonposition nicht verfügbar"
        probe.nextAt = now + 1
        return
    end
    probe.why = nil
    local p = BT.Near(probe.inst)
    if not p then return end
    BT.EndProbe()
    local key = p[1] .. "/" .. p[2]
    BT.last = "erkannt über Stufe und Lage"
    BT.guess = key
    if closedGuid and closedGuid:find(key, 1, true) then return end
    local content = BT.Content({ dungeon = p[1], boss = p[2] }, BT.BossName(p[1], p[2]))
    if content then BT.Show(content, "pos:" .. key) end
end
BT.ProbeStep = ProbeStep

function BT.Probe()
    BT.EndProbe()
    if not BT.Enabled() or K.InCombat() then return end
    local inst = Instance()
    if not inst or not Foe("target") then return end
    local f = BT.Fits(inst, "target")
    -- Passt kein Boss ganz, zaehlt wie frueher die Stufe allein, aber nur bei
    -- Elite: Forever kann Art oder Klasse eines Gegners geaendert haben.
    if (f.n == 0 or not f.known) and not (rd.rank == 1 or rd.rank == 2 or rd.rank == 3) then return end
    probe.n = BT.Candidates(inst, rd.level or nil, f.n > 0 and f or nil)
    if probe.n == 0 then BT.last = (BT.last or "") .. " · Lage: keiner davon mit Kartenstelle" return end
    local DP, DM = WeintCodex.UIDungeonPos, WeintCodex.UIDungeonMap
    if not (DP and DP.Hold and DM and DM.PinWorld) then return end
    local s = probe.seen
    s.fix, s.d, s.boss, s.tie = false, false, false, false
    probe.why = nil
    probe.active, probe.inst, probe.t0, probe.nextAt = true, inst, _G.GetTime(), 0
    pframe:SetScript("OnUpdate", ProbeStep)
end

-- Zeilen fuer /wcui bosse.
function BT.Report()
    local out = { "Fenster beim Anvisieren: " .. (BT.Enabled() and "" or "ausgeschaltet · ") .. tostring(BT.last or "noch kein Ziel gewechselt") }
    out[#out + 1] = "Merkmale zuletzt: " .. BT.ReadText()
    if probe.t0 then
        out[#out + 1] = string.format("Suche über deine Lage: %s, %d Kandidaten · %s", probe.active and "läuft" or "beendet",
            probe.n, BT.LageText())
    end
    out[#out + 1] = string.format("Vor dem Kampf erkannt und beim Start bestätigt: %d · falsch: %d%s", BT.stats.right, BT.stats.wrong,
        BT.stats.lastWrong and (" (" .. BT.stats.lastWrong .. ")") or "")
    return out
end

--------------------------------------------------
-- Ereignisse
--------------------------------------------------

-- Nur, was die Bosskaempfe auch wuessten - sie koennen aus sein (1.1.29.0).
function BT.Engage(id, name)
    local BID = WeintCodex.BossID
    if not BID then return end
    local c = (id and BID.Encounter(id)) or (name and BID.FromName(name)) or nil
    if not c and _G.UnitExists and K.Bool(_G.UnitExists("boss1"), false) then
        c = BID.FromUnit("boss1") or BT.FromSig("boss1", true)
    end
    if not c then return end
    if ownFight and ownFight.dungeon == c.dungeon and ownFight.boss == c.boss then return end
    ownFight = c
    BT.OnEncounter(c)
end

function BT.EndFight()
    ownFight = nil
    if type(shownGuid) == "string" and shownGuid:find("^enc:") then BT.Hide() end
end

local ev = CreateFrame("Frame")
BT.events = ev
for _, e in ipairs({ "PLAYER_TARGET_CHANGED", "ENCOUNTER_START", "ENCOUNTER_END", "INSTANCE_ENCOUNTER_ENGAGE_UNIT",
                     "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD" }) do
    pcall(ev.RegisterEvent, ev, e)
end
local function OnEvent(event, a, b)
    if event == "PLAYER_TARGET_CHANGED" then
        BT.guess = nil
        BT.Update()
    elseif event == "ENCOUNTER_START" then
        ownFight = nil
        BT.Engage(a, b)
    elseif event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        if not ownFight then BT.Engage() end
    elseif event == "ENCOUNTER_END" or event == "PLAYER_ENTERING_WORLD" then
        BT.EndFight()
    elseif event == "PLAYER_REGEN_ENABLED" then
        -- Bleibt ENCOUNTER_END aus (gemessen 1.1.10.2), haengt der Kampf nicht.
        if ownFight and not K.Bool(Ask(_G.IsEncounterInProgress), false) then BT.EndFight() end
        -- Nach dem Kampf mit dem Gefolge: der Boss kann noch im Ziel stehen.
        if not ownFight and not closedGuid and not (frame and frame:IsShown()) then BT.Update() end
    end
end
ev:SetScript("OnEvent", WeintCodex.Measured("Boss im Ziel", function(_, event, a, b)
    local ok, err = pcall(OnEvent, event, a, b)
    if not ok and K.Report then K.Report("bosstarget", err) end
end))
