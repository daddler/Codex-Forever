--------------------------------------------------
-- WeintCodex :: Komfort - Dungeonkarten (6.72.0.0)
--------------------------------------------------
-- Wunsch: "Dungeonkarten, wenn ich einen Dungeon betrete - normales
-- Verhalten wie sonst auch in WoW". Der Forever-Client zeigt in den
-- klassischen Instanzen keine Karte, obwohl die Bilder dazu in ihm liegen
-- (je Ebene 4 x 3 Kacheln zu 256 px, Bild 1002 x 668). Welche Nummern zu
-- welcher Instanz gehoeren, steht in data/dungeonmaps.lua (erzeugt, aus
-- OpenMap, MIT - siehe dort).
--
-- Verhalten: in einer Instanz, fuer die der Bestand eine Karte kennt, liegt
-- beim Oeffnen der Weltkarte (M) die Dungeonkarte ueber der Karte des
-- Spiels - wie in jeder anderen WoW-Fassung. Ebenen mit den Pfeilen oder
-- dem Mausrad, "Weltkarte" blendet sie aus, bis die Karte neu geoeffnet
-- wird. Kein eigener Punkt fuer den Spieler: in Instanzen nennt der Client
-- keine Lage.
--
-- Nie, wo das Spiel selbst eine Dungeonkarte zeigt (C_Map: Kartenart
-- Dungeon). Laesst sich eine Kachel nicht setzen (SetTexture false), bleibt
-- die Karte des Spiels - lieber keine Karte als ein gruenes Rechteck.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIDungeonMap = {}

local DM = WeintCodex.UIDungeonMap
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

DM.PIC_W, DM.PIC_H = 1002, 668
DM.HEAD = 32
-- 1.1.0.9: Fehlerbericht aus dem Tempel (Jaeger, 1.1.0.8): 1587 stille
-- Umstellungen der Zielverfolgung, danach "mapID" der Weltkarte von
-- WeintCodex verunreinigt und beim Oeffnen im Kampf blockiert. Abhilfe:
-- K.QuietMap schaltet alle Hoerer stumm, ui/dungeonpos.lua haelt an, sobald
-- die Karte trotzdem verunreinigt wird (DP.halted, Hinweis auf der Karte).
DM.DEFAULTS = { dungeonMaps = true, dungeonPinSize = 100, dungeonPos = true, mapMovable = false, dungeonRoutes = true, dungeonNpcs = true,
                dungeonQuests = true,
                -- 1.1.29.0: Liste und Bosskarte neben der Karte; zuletzt der Lageplan.
                dungeonPanel = true, dungeonPlan = false }
-- 1.0.10.6 (Wunsch: "sehen, wo man in der Dungeon gerade steht"): eigene
-- Lage aus ui/dungeonpos.lua, nur bei offener Karte und ausserhalb des Kampfes.
DM.POS_SIZE = 22
DM.POS_TICK = 0.1
-- 1.1.0.10 (Wunsch: Knopf "Wo bin ich?"): so lange misst ein Klick die
-- eigene Lage, auch wenn "Eigene Lage" aus ist. Danach ruht die Messung.
DM.ASK_TIME = 10
DM.askUntil = 0
local function AskNow() return _G.GetTime and (K.Plain(_G.GetTime()) or 0) or 0 end
function DM.Asking() return AskNow() < DM.askUntil end
-- 1.0.8.20 (Wunsch: "auf den Dungeon Maps genau positioniert die Bosse; mit
-- Rechtsklick ins Dungeonjournal von Codex"): Bosspunkte aus
-- data/dungeonpins.lua (Tabellen des Spiels, nur auf denselben Bildern).
DM.pinList = {}     -- Bosspunkte (Knoepfe), wiederverwendet
DM.PIN = 26              -- Groesse eines Bosspunkts bei 100 %
-- 1.0.8.23 (Wunsch mit Bild: "schoener waere mit dem Bossbild"): wo der Boss
-- ein eigenes Bild hat (data/artwork.lua), steht sein Bild rund im Ring.
DM.PIN_ART = 40          -- Groesse eines Bosspunkts mit Bild bei 100 %
DM.ART_ROOT = "Interface\\AddOns\\WeintCodex\\media\\"
-- Ueber Karten anderer Addons (die ihre Dungeonkarte bis Ebene 9200 legen).
DM.LEVEL = 9300

local view, hiddenFor
DM.floorOf = {}          -- [Instanz] = zuletzt gezeigte Ebene (diese Sitzung)

function DM.Active() return K.IsActive(KEY) and K.Get(KEY, "dungeonMaps") ~= false end

local function Data() return WeintCodex.DungeonMapData end

-- Die Instanz, in der der Spieler steht, und ihre Karte (oder nil).
function DM.Current()
    if not (_G.IsInInstance and _G.GetInstanceInfo) then return nil end
    local ok, inside = pcall(_G.IsInInstance)
    if not ok or not K.Bool(inside, false) then return nil end
    local id = select(8, _G.GetInstanceInfo())
    id = K.Plain(id)
    local d = Data()
    local m = type(id) == "number" and d and d.MAPS and d.MAPS[id]
    return m or nil, id
end

-- Zeigt das Spiel hier selbst eine Dungeonkarte? Dann nichts darueber legen.
function DM.GameHasMap()
    local cm = _G.C_Map
    if not (cm and cm.GetBestMapForUnit and cm.GetMapInfo) then return false end
    local ok, id = pcall(cm.GetBestMapForUnit, "player")
    id = ok and K.Plain(id) or nil
    if type(id) ~= "number" then return false end
    local ok2, info = pcall(cm.GetMapInfo, id)
    local kind = ok2 and type(info) == "table" and K.Plain(info.mapType)
    local dungeon = _G.Enum and _G.Enum.UIMapType and _G.Enum.UIMapType.Dungeon
    return type(dungeon) == "number" and kind == dungeon
end

-- /wcui dungeonkarte (1.0.6.10): was sagt der Client in dieser Instanz ueber
-- Ort und Position? Nur gelesen. Gebraucht fuer zwei offene Fragen: gibt das
-- Spiel in (alten) Dungeons eine Position auf der Karte heraus, und welche
-- Unterzonen meldet es je Ebene? Messen statt raten.
local function Ask(fn, ...)
    if type(fn) ~= "function" then return "gibt es nicht" end
    local r = { pcall(fn, ...) }
    if not r[1] then return "Fehler: " .. tostring(r[2]) end
    local out = {}
    for i = 2, 9 do
        local v = r[i]
        if K.IsSecret(v) then out[#out + 1] = "geheim"
        elseif type(v) == "nil" then out[#out + 1] = "nil"
        elseif type(v) == "table" then out[#out + 1] = "Tabelle"
        else out[#out + 1] = tostring(v) end
    end
    while #out > 1 and out[#out] == "nil" do out[#out] = nil end
    return table.concat(out, ", ")
end
DM.Ask = Ask

function DM.Probe()
    local G, cm = _G, _G.C_Map
    local lines = {}
    local function add(k, v) lines[#lines + 1] = k .. ": " .. v end
    add("In einer Instanz", Ask(G.IsInInstance))
    add("Instanz (Name, Art, …, Nummer an 8. Stelle)", Ask(G.GetInstanceInfo))
    local m, id = DM.Current()
    add("Karte im Codex", m and ((m.name or "?") .. ", " .. #m.floors .. " Ebene(n)" .. (m.drawn and ", Zeichnung" or ", aus dem Client"))
        or ("keine für Nummer " .. tostring(id)))
    add("Gebiet", Ask(G.GetRealZoneText))
    add("Zone", Ask(G.GetZoneText))
    add("Unterzone", Ask(G.GetSubZoneText))
    add("Minikarte", Ask(G.GetMinimapZoneText))
    local best
    if cm and cm.GetBestMapForUnit then
        local ok, v = pcall(cm.GetBestMapForUnit, "player")
        best = ok and K.Plain(v) or nil
    end
    add("Karte des Spiels (Nummer)", type(best) == "number" and tostring(best) or "keine")
    if type(best) == "number" and cm.GetMapInfo then
        local ok, info = pcall(cm.GetMapInfo, best)
        if ok and type(info) == "table" then
            add("Karte des Spiels", tostring(K.Plain(info.name)) .. ", Art " .. tostring(K.Plain(info.mapType))
                .. ", darüber " .. tostring(K.Plain(info.parentMapID)))
        end
        local ok2, pos = pcall(cm.GetPlayerMapPosition, best, "player")
        if not ok2 then add("Position auf der Karte", "Fehler: " .. tostring(pos))
        elseif K.IsSecret(pos) then add("Position auf der Karte", "geheim")
        elseif type(pos) == "nil" then add("Position auf der Karte", "keine (nil)")
        else
            local okp, x, y = pcall(pos.GetXY, pos)
            x, y = okp and K.Plain(x) or nil, okp and K.Plain(y) or nil
            add("Position auf der Karte", (type(x) == "number" and type(y) == "number")
                and string.format("%.4f, %.4f", x, y) or "nicht lesbar")
        end
        add("Kartengruppe (Ebenen)", Ask(cm.GetMapGroupID, best))
    end
    add("Position in der Welt (y, x, z, Instanz)", Ask(G.UnitPosition, "player"))
    add("Blickrichtung", Ask(G.GetPlayerFacing))
    add("Spiel zeigt hier selbst eine Dungeonkarte", DM.GameHasMap() and "ja" or "nein")
    -- 1.1.28.0: nennt das Spiel Questgebiete auf den Ebenen dieser Instanz?
    if id then
        local parts = {}
        for floor in pairs(type(WeintCodex.DungeonMapIds) == "table" and WeintCodex.DungeonMapIds[id] or {}) do
            local spots = DM.ClientSpots and DM.ClientSpots(id, floor)
            parts[#parts + 1] = "Ebene " .. floor .. ": " .. (spots and tostring(#spots) or "keine Antwort")
        end
        table.sort(parts)
        add("Questgebiete vom Spiel", #parts > 0 and table.concat(parts, ", ") or "keine Kartennummern")
    end
    -- 1.0.10.6: eigene Lage (ui/dungeonpos.lua) - Entfernung zur Navigation.
    add("Entfernung zum verfolgten Ziel", Ask(G.C_Navigation and G.C_Navigation.GetDistance))
    local DPm = WeintCodex.UIDungeonPos
    if DPm and DPm.StatusLines then
        for _, l in ipairs(DPm.StatusLines()) do lines[#lines + 1] = l end
    end
    return lines
end

local function Layout()
    if not (view and view:IsShown()) then return end
    if DM.Arrange then DM.Arrange() end
    local w, h = K.Plain(view.port:GetWidth()), K.Plain(view.port:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return end
    -- 1.0.11.0: Ebene 0 = Lageplan aus den Minikarten-Bildern (ui/dungeonmm.lua).
    if view.floor == 0 and WeintCodex.UIDungeonMM then
        WeintCodex.UIDungeonMM.Layout(view)
        if DM.PlacePins then DM.PlacePins() end
        return
    end
    view.page:ClearAllPoints()
    view.page:SetPoint("CENTER")
    local fl = view.map and view.floor and view.map.floors[view.floor]
    -- 1.1.10.0: Schlachtzug-Ebene aus Gelaende-Kacheln (data/raidmaps.lua):
    -- jede Kachel an ihrer Stelle im Bild w x h, bei `flip` um 180 Grad gedreht.
    if fl and fl.place then
        local s = math.min(w / fl.w, h / fl.h)
        view.page:SetSize(fl.w * s, fl.h * s)
        for k, p in ipairs(fl.place) do
            local t = view.tiles[k]
            if t then
                t:SetSize(p[4] * s, p[5] * s)
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", view.page, "TOPLEFT", p[2] * s, -p[3] * s)
                if fl.flip then t:SetTexCoord(1, 0, 1, 0) else t:SetTexCoord(0, 1, 0, 1) end
            end
        end
        if DM.PlacePins then DM.PlacePins() end
        return
    end
    if fl and fl.files then
        -- 1.0.5.38: gezeichnete Karte, 1024 breit, in zwei Bildern (512 + 256 Zeilen).
        local ph = fl.h or 684
        local s = math.min(w / 1024, (h - 16) / ph)
        view.page:SetSize(1024 * s, ph * s)
        -- Platz fuer die Nennung des Zeichners bleibt unter dem Bild frei.
        view.page:ClearAllPoints()
        view.page:SetPoint("CENTER", view.port, "CENTER", 0, 8)
        local a, b = view.tiles[1], view.tiles[2]
        a:SetSize(1024 * s, 512 * s)
        a:ClearAllPoints()
        a:SetPoint("TOPLEFT", view.page, "TOPLEFT", 0, 0)
        a:SetTexCoord(0, 1, 0, 1)
        b:SetSize(1024 * s, (ph - 512) * s)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", view.page, "TOPLEFT", 0, -512 * s)
        b:SetTexCoord(0, 1, 0, (ph - 512) / 256)
        if DM.PlacePins then DM.PlacePins() end
        return
    end
    local s = math.min(w / DM.PIC_W, h / DM.PIC_H)
    view.page:SetSize(DM.PIC_W * s, DM.PIC_H * s)
    for i = 1, math.min(12, #view.tiles) do
        local t = view.tiles[i]
        local col, row = (i - 1) % 4, math.floor((i - 1) / 4)
        local tw, th = math.min(256, DM.PIC_W - col * 256), math.min(256, DM.PIC_H - row * 256)
        t:SetSize(tw * s, th * s)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", view.page, "TOPLEFT", col * 256 * s, -row * 256 * s)
        t:SetTexCoord(0, tw / 256, 0, th / 256)
    end
    if DM.PlacePins then DM.PlacePins() end
end
DM.Layout = Layout

-- Bosspunkte der Instanz je Ebene: { { dungeon, boss, Ebene, x, y }, ... }.
function DM.Pins(inst, floor)
    local all = WeintCodex.DungeonPins
    local out = {}
    for _, p in ipairs(type(all) == "table" and all[inst] or {}) do
        -- Ebene 0 (Lageplan): alle, die sich in Weltkoordinaten umrechnen lassen.
        if p[3] == floor or (floor == 0 and DM.PinWorld(inst, p)) then out[#out + 1] = p end
    end
    -- 1.1.10.0: Raidbosse (data/raidmaps.lua), getrennt gefuehrt - Feld 1
    -- ist dort der Schlachtzug, kein Dungeon. Kein Lageplan fuer Raids.
    local raids = WeintCodex.RaidPins
    for _, p in ipairs(type(raids) == "table" and raids[inst] or {}) do
        if p[3] == floor then out[#out + 1] = p end
    end
    return out
end

-- 1.0.11.0: Lage eines Bosspunkts in der Welt (x, y) ueber die Grenzen
-- seiner Ebene (data/dungeonpos.lua), sonst nil.
function DM.PinWorld(inst, p)
    if type(p[7]) == "number" and type(p[8]) == "number" then return p[7], p[8] end   -- gemessen
    local DPm = WeintCodex.UIDungeonPos
    local b = DPm and DPm.Bounds and DPm.Bounds(inst, p[3])
    -- Ebene ohne Grenzen: haben alle bekannten Ebenen der Instanz dieselben
    -- (Blackrockspitze), gelten sie auch hier.
    if not b and DPm and DPm.Bounds then
        local first, same
        for f = 1, 12 do
            local o = DPm.Bounds(inst, f)
            if o then
                if not first then first, same = o, true
                elseif o[1] ~= first[1] or o[2] ~= first[2] or o[3] ~= first[3] or o[4] ~= first[4] then same = false end
            end
        end
        if first and same then b = first end
    end
    if b then return b[2] - p[5] * (b[2] - b[1]), b[4] - p[4] * (b[4] - b[3]) end
    -- Zeichnung mit Einpassung (data/dungeonpingeo.lua): Bildpunkt -> Lageplan
    -- (rechts = -Welt y, unten = -Welt x).
    local room = WeintCodex.DungeonPinRoom
    local r = room and room[inst] and room[inst][p[2]]
    if r then return -r[2], -r[1], r[3] and true or false end
    local geo = WeintCodex.DungeonPinGeo
    local m = geo and geo[inst] and geo[inst][p[3]]
    if not m then return nil end
    local px, py = p[4] * m[7], p[5] * m[8]
    local sx, sy = m[1] * px + m[2] * py + m[3], m[4] * px + m[5] * py + m[6]
    return -sy, -sx
end

-- Der Boss im Codex (Name, Reihenfolge) oder nil.
function DM.Boss(dungeonId, bossId)
    local D = WeintCodex.DungeonData
    local d = D and D.Get and D.Get(dungeonId)
    -- 1.1.10.0: sonst ein Schlachtzug (Bosspunkte der Raidkarten).
    if not d then
        local R = WeintCodex.RaidData
        d = R and R.Get and R.Get(dungeonId)
    end
    for _, b in ipairs(d and d.bosses or {}) do
        if b.id == bossId then return b, d end
    end
    return nil
end

-- 1.0.29.0 (Spieler: "Dungeonkarte oeffnen oeffnet nur die Seite im
-- Kompendium"): die Karte eines Dungeons auch von aussen zeigen. Welche
-- Instanz zu einem Codex-Dungeon gehoert, sagen die Bosspunkte
-- (data/dungeonpins.lua), sonst der englische Name der Karte.
function DM.InstOf(dungeonId)
    local d = Data()
    if not (d and d.MAPS) then return nil end
    for inst, list in pairs(type(WeintCodex.DungeonPins) == "table" and WeintCodex.DungeonPins or {}) do
        if d.MAPS[inst] then
            for _, p in ipairs(list) do if p[1] == dungeonId then return inst end end
        end
    end
    local D = WeintCodex.DungeonData
    local dd = D and D.Get and D.Get(dungeonId)
    local name = dd and dd.name and string.lower(dd.name)
    if not name then return nil end
    for inst, m in pairs(d.MAPS) do
        local n = m.name and string.lower(m.name)
        -- auch "Excavation Site: Wetlands" fuer "Excavation Site"
        if n and (n == name or "the " .. n == name or n:find(name, 1, true) == 1
                  or n:find("the " .. name, 1, true) == 1) then return inst end
    end
    return nil
end
function DM.HasMap(dungeonId) return DM.InstOf(dungeonId) ~= nil end
-- 1.1.10.0: Schlachtzuege tragen ihre Instanznummer selbst (data/raids.lua).
function DM.HasInstance(inst)
    local d = Data()
    return type(inst) == "number" and d and d.MAPS and d.MAPS[inst] ~= nil or false
end

-- Oeffnet die Weltkarte mit der Dungeonkarte darueber (nicht im Kampf: das
-- Spiel oeffnet seine Karte dann nicht zuverlaessig).
function DM.ShowDungeon(dungeonId)
    return DM.ShowInstance(DM.InstOf(dungeonId))
end
-- Vormerken, welche Instanz beim naechsten Oeffnen erscheint. Gibt false
-- zurueck, wenn nichts mehr zu oeffnen ist (Karte schon offen, keine Karte).
function DM.Ready(inst)
    if not DM.HasInstance(inst) or K.InCombat() then return false end
    DM.forced = inst
    hiddenFor = nil
    local wm = _G.WorldMapFrame
    if type(wm) == "table" and wm.IsShown and wm:IsShown() then
        DM.Refresh()
        return false
    end
    return true
end
-- 1.1.29.1 (Fehlerberichte Stratholme: "Blockiert: SetPassThroughButtons" /
-- "SetPropagateMouseClicks"): oeffnet WeintCodex die Weltkarte selbst, baut sie
-- alle Nadeln in unserem Aufruf - verunreinigt bis zum Neuladen, im Kampf
-- gesperrt. Knoepfe, die sie oeffnen, bekommen deshalb den Makroknopf ueber
-- sich (WeintCodex.AttachMapToggle). `before` laeuft vor dem Oeffnen, `lift`
-- wie dort. DM.ShowInstance bleibt der Notweg ohne Kartenknopf des Spiels.
function DM.AttachOpen(button, inst, before, lift)
    if not WeintCodex.AttachMapToggle then return end
    K.AfterCombat(function()
        pcall(WeintCodex.AttachMapToggle, button, "LeftButtonUp", lift, function()
            if before then before() end
            return DM.Ready(inst)
        end)
    end)
end
function DM.ShowInstance(inst)
    if not DM.HasInstance(inst) or K.InCombat() then return false end
    if not DM.Ready(inst) then return true end
    -- Nur der Umschalter des Spiels (wie die Taste M) - nie ShowUIPanel auf
    -- die Weltkarte, die Pruefung haelt das fest.
    if type(_G.ToggleWorldMap) ~= "function" then DM.forced = nil return false end
    pcall(_G.ToggleWorldMap)
    K.MapOpenedByUs("Dungeonkarte aus dem Codex (direkt geöffnet)")
    return true
end

-- Rechtsklick: Codex auf diesem Boss.
function DM.OpenBoss(dungeonId, bossId)
    local CL = WeintCodex.UICodexLinks
    -- 1.1.10.0: Raidboss -> Schlachtzugseite.
    local R, RP = WeintCodex.RaidData, WeintCodex.RaidPages
    if R and R.Get and R.Get(dungeonId) and RP and RP.Select then
        if CL and CL.Open then return CL.Open("raids", function() RP.Select(dungeonId, bossId) end) end
        return false
    end
    local function pre()
        local DP = WeintCodex.DungeonPages
        if DP and DP.Select then DP.Select(dungeonId, bossId) end
    end
    if CL and CL.Open then return CL.Open("dungeons", pre) end
    return false
end

local function PinSize()
    local v = tonumber(K.Get(KEY, "dungeonPinSize"))
    if not v then v = DM.DEFAULTS.dungeonPinSize end
    return math.max(0, math.min(150, v)) / 100
end
DM.PinSize = PinSize

-- Rundes Bild eines Bosses (voller Pfad) oder nil.
function DM.ArtFile(dungeonId, bossId)
    local art = WeintCodex.Art and WeintCodex.Art.Boss(dungeonId, bossId)
    return art and art.file and (DM.ART_ROOT .. (string.gsub(art.file .. "_pin", "/", "\\"))) or nil
end

-- Tooltip eines Bosses: Name, Eckdaten, Quests, was faellt - fuer Punkt und Zeile.
function DM.BossTip(gt, dungeonId, bossId, origin)
    local boss = DM.Boss(dungeonId, bossId)
    local m, w = C.textMuted, C.warningBright or C.textNormal
    gt:SetText(boss and boss.name or "?", 1, 1, 1)
    if boss and DM.BossSub and DM.IsPicked then
        for _, e in ipairs(DM.BossList(view and view.inst)) do
            if e.dungeon == dungeonId and e.boss == bossId then
                local sub = DM.BossSub(e)
                if sub ~= "" then gt:AddLine(sub, m[1], m[2], m[3]) end
                break
            end
        end
    end
    if boss and type(boss.summon) == "table" and type(boss.summon.text) == "string" then
        gt:AddLine(boss.summon.text, w[1], w[2], w[3], true)
    end
    local qs = DM.BossQuests(dungeonId, bossId)
    if #qs > 0 and K.Get(KEY, "dungeonQuests") ~= false then DM.QuestTipLines(gt, qs) end
    if origin then gt:AddLine(origin, m[1], m[2], m[3]) end
end

local function Pin(i)
    local b = DM.pinList[i]
    if b then return b end
    b = CreateFrame("Button", nil, view.page)
    b:RegisterForClicks("RightButtonUp", "LeftButtonUp")
    local gold = (WeintCodex.GameColors or {}).frameAccent or { 0.76, 0.64, 0.44, 1 }
    -- 1.1.29.0: Schein hinter dem gewaehlten (oder angefahrenen) Boss.
    b.halo = b:CreateTexture(nil, "BACKGROUND")
    b.halo:SetTexture(K.MEDIA .. "halo")
    b.halo:SetPoint("TOPLEFT", b, "TOPLEFT", -14, 14)
    b.halo:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 14, -14)
    b.halo:SetVertexColor(gold[1], gold[2], gold[3], 1)
    b.halo:Hide()
    -- Wurde der Punkt zur Seite gerueckt: ein kleiner Punkt am wahren Ort.
    b.spot = view.page:CreateTexture(nil, "OVERLAY")
    b.spot:SetTexture(K.MEDIA .. "disc_hd")
    b.spot:SetSize(7, 7)
    b.spot:SetVertexColor(gold[1], gold[2], gold[3], 1)
    b.spot:Hide()
    b.lead = view.page.CreateLine and view.page:CreateLine(nil, "OVERLAY") or false
    if b.lead then
        b.lead:SetColorTexture(gold[1], gold[2], gold[3], 0.8)
        b.lead:SetThickness(1.5)
        b.lead:Hide()
    end
    b.done = b:CreateTexture(nil, "OVERLAY", nil, 5)
    b.done:SetTexture(K.MEDIA .. "icon_check")
    b.done:SetSize(16, 16)
    b.done:SetPoint("TOPRIGHT", b, "TOPRIGHT", 4, 4)
    local okc = C.successBright or C.success
    b.done:SetVertexColor(okc[1], okc[2], okc[3], 1)
    b.done:Hide()
    b.also, b.dead, b.x, b.y, b.px, b.py = false, false, false, false, false, false
    b.ring = b:CreateTexture(nil, "ARTWORK")
    b.ring:SetAllPoints(b)
    b.ring:SetTexture(K.MEDIA .. "disc_hd")
    b.ring:SetVertexColor(gold[1], gold[2], gold[3], 1)
    b.disc = b:CreateTexture(nil, "ARTWORK", nil, 1)
    b.disc:SetPoint("TOPLEFT", b, "TOPLEFT", 3, -3)
    b.disc:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -3, 3)
    b.disc:SetTexture(K.MEDIA .. "disc_hd")
    local s0 = C.surface0 or C.surface1
    b.disc:SetVertexColor(s0[1], s0[2], s0[3], 1)
    -- Bild des Bosses: fertig rund vorberechnet (<Boss>_pin.tga, Ecken
    -- durchsichtig, .github/scripts/make_boss_pins.py). 1.0.8.23 erst mit
    -- Maske (CreateMaskTexture) - im Spiel blieb der Punkt schwarz.
    b.art = b:CreateTexture(nil, "ARTWORK", nil, 2)
    b.art:SetPoint("TOPLEFT", b, "TOPLEFT", 3, -3)
    b.art:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -3, 3)
    b.art:Hide()
    -- Nummer: mitten im Punkt, mit Bild klein unten rechts auf eigener Scheibe.
    b.badge = b:CreateTexture(nil, "OVERLAY", nil, 1)
    b.badge:SetTexture(K.MEDIA .. "disc_hd")
    b.badge:SetVertexColor(s0[1], s0[2], s0[3], 1)
    b.badge:SetSize(15, 15)
    b.badge:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 2, -2)
    b.badge:Hide()
    b.num = K.NewText(b, 11)
    b.num:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.num:SetTextColor(gold[1], gold[2], gold[3], 1)
    -- 1.1.28.0: Questmarke oben links - dieser Boss steht in einer Quest.
    b.qbadge = b:CreateTexture(nil, "OVERLAY", nil, 2)
    b.qbadge:SetTexture(K.MEDIA .. "disc_hd")
    b.qbadge:SetSize(16, 16)
    b.qbadge:SetPoint("TOPLEFT", b, "TOPLEFT", -4, 4)
    b.qbadge:Hide()
    b.qtext = K.NewText(b, 11)
    b.qtext:SetPoint("CENTER", b.qbadge, "CENTER", 0, 0)
    b.qtext:Hide()
    -- Ziffern sicher ueber ihre Scheiben (dieselbe Lage, hoehere Stufe).
    if b.num.SetDrawLayer then
        b.num:SetDrawLayer("OVERLAY", 3)
        b.qtext:SetDrawLayer("OVERLAY", 4)
    end
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local m = C.textMuted
        if self.mark then
            GameTooltip:SetText(self.label or "?", 1, 1, 1)
            if self.origin then GameTooltip:AddLine(self.origin, m[1], m[2], m[3]) end
        else
            DM.BossTip(GameTooltip, self.dungeon, self.boss, self.origin)
            if self.also then GameTooltip:AddLine("Kann auch hier stehen", m[1], m[2], m[3]) end
        end
        GameTooltip:AddLine("Klick: Tipp, Fähigkeiten und Beute · Rechtsklick: im Codex öffnen", m[1], m[2], m[3])
        GameTooltip:Show()
        if DM.Hover then DM.Hover(self.dungeon, self.boss, true) end
    end)
    b:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
        if DM.Hover then DM.Hover(self.dungeon, self.boss, false) end
    end)
    b:SetScript("OnClick", function(self, button)
        if button == "RightButton" then DM.OpenBoss(self.dungeon, self.boss)
        elseif DM.PickBoss then DM.PickBoss(self.dungeon, self.boss) end
    end)
    DM.pinList[i] = b
    return b
end

-- Punkte wachsen und schrumpfen mit der Karte: im kleinen Fenster neben der
-- Liste ist das Bild halb so breit wie ganz offen.
function DM.MapScale(w)
    return math.max(0.62, math.min(1.15, (w or DM.PIC_W) / DM.PIC_W))
end

-- Einen Boss auf seinen Punkt malen (Bild, Nummer, Haken, Questmarke).
local function PaintPin(b, dungeonId, bossId, boss, scale, also)
    local file = DM.ArtFile(dungeonId, bossId)
    local size = math.floor((file and DM.PIN_ART or DM.PIN) * scale * (also and 0.7 or 1) + 0.5)
    b:SetSize(size, size)
    b.size = size
    if file then
        -- 1.0.8.24: voller Pfad mit Backslashes wie in core/ui.lua - ohne den
        -- Ordner fand das Spiel die Datei nie, der Punkt blieb leer.
        local ok = b.art:SetTexture(file)
        b.art:Show()
        -- Scheibe dahinter ausblenden: das Bild deckt sie ganz.
        b.disc:SetShown(ok == false)
    else
        b.art:Hide()
        b.disc:Show()
    end
    local bs = math.max(11, math.floor(15 * math.min(1, scale) + 0.5))
    b.badge:SetSize(bs, bs)
    b.qbadge:SetSize(bs + 1, bs + 1)
    b.done:SetSize(bs + 1, bs + 1)
    b.artFile, b.hasArt = file or false, file ~= nil
    b.num:ClearAllPoints()
    if file then b.num:SetPoint("CENTER", b.badge, "CENTER", 0, 0) else b.num:SetPoint("CENTER", b, "CENTER", 0, 0) end
    b.dungeon, b.boss, b.label, b.also, b.mark = dungeonId, bossId, boss.name, also or false, false
    b.num:SetText((boss.order and not also) and tostring(boss.order) or "")
    local big = size >= 22
    b.num:SetShown(big)
    b.badge:SetShown(file ~= nil and boss.order ~= nil and not also and big)
    DM.MarkBossPin(b, dungeonId, bossId)
    local DR = WeintCodex.UIDungeonRun
    b.dead = DR and DR.Killed(view.inst, dungeonId, bossId) or false
    b.done:SetShown(b.dead)
    if b.art.SetDesaturated then b.art:SetDesaturated(b.dead) end
    b:SetAlpha((also and 0.6) or (b.dead and 0.7) or 1)
    b.halo:SetShown(DM.IsPicked ~= nil and DM.IsPicked(dungeonId, bossId))
end

-- Punkte, die sich decken, auseinanderschieben (wahrer Ort: b.x, b.y; gezeigt:
-- b.px, b.py). Wenige Durchgaenge ueber hoechstens ein paar Dutzend Punkte.
DM.PUSH_ROUNDS = 14
function DM.Spread(n, w, h)
    local list = DM.pinList
    for i = 1, n do list[i].px, list[i].py = list[i].x, list[i].y end
    for _ = 1, DM.PUSH_ROUNDS do
        local moved = false
        for i = 1, n - 1 do
            local a = list[i]
            for j = i + 1, n do
                local b = list[j]
                if a.px and b.px then
                    local dx, dy = b.px - a.px, b.py - a.py
                    local need = (a.size + b.size) / 2 + 2
                    local d = math.sqrt(dx * dx + dy * dy)
                    if d < need then
                        if d < 0.5 then dx, dy, d = 1, 0, 1 end
                        local push = (need - math.min(d, need)) / 2 + 0.2
                        a.px, a.py = a.px - dx / d * push, a.py - dy / d * push
                        b.px, b.py = b.px + dx / d * push, b.py + dy / d * push
                        moved = true
                    end
                end
            end
        end
        if not moved then break end
    end
    -- Am Rand der Karte bleiben (nicht auf dem Lageplan: der laesst sich ziehen).
    if view.floor == 0 then return end
    for i = 1, n do
        local b = list[i]
        if b.px then
            local r = b.size / 2
            b.px = math.max(r, math.min(w - r, b.px))
            b.py = -math.max(r, math.min(h - r, -b.py))
        end
    end
end

-- Bosspunkte der gezeigten Ebene setzen (Bilder des Clients und Zeichnungen).
function DM.PlacePins()
    if not view then return 0 end
    for _, b in ipairs(DM.pinList) do
        b:Hide()
        b.spot:Hide()
        if b.lead then b.lead:Hide() end
    end
    local seen = DM.seen
    if seen then for k in pairs(seen) do seen[k] = nil end end
    local function Seen(k) if seen then seen[k] = true end end
    local function Rest(n)
        if DM.PlaceQuestPins then pcall(DM.PlaceQuestPins) end
        if DM.PlaceClientSpots then pcall(DM.PlaceClientSpots) end
        if DM.PlaceWays then pcall(DM.PlaceWays) end
        if DM.FillPanels then
            local ok, err = pcall(DM.FillPanels)
            DM.panelError = not ok and err or nil
        end
        return n
    end
    local fl = view.map and view.floor and view.map.floors[view.floor]
    local scale = PinSize()
    if (not fl and view.floor ~= 0) or scale <= 0 then return Rest(0) end
    local w, h = K.Plain(view.page:GetWidth()), K.Plain(view.page:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return Rest(0) end
    scale = scale * DM.MapScale(w)
    local n = 0
    local level = (K.Plain(view.page:GetFrameLevel()) or 1)
    for _, p in ipairs(DM.Pins(view.inst, view.floor)) do
        local boss = DM.Boss(p[1], p[2])
        if boss then
            n = n + 1
            local b = Pin(n)
            PaintPin(b, p[1], p[2], boss, scale)
            local rough = false
            if view.floor == 0 then
                local wx, wy, r = DM.PinWorld(view.inst, p)
                local px, py = WeintCodex.UIDungeonMM.WorldToPage(wx, wy)
                b.x, b.y = px or false, py or false
                rough = r == true
            else
                b.x, b.y = p[4] * w, -p[5] * h
            end
            -- 1.0.8.21: Herkunft der Lage (Spieltabelle aus Classic oder von Spielern gesammelt).
            -- 1.1.49.0: "m" = gemessen, wo der Kampf begann (data/bosspositions.lua).
            b.origin = (p[6] == "m" and "Lage gemessen, von Spielern gesammelt") or (p[6] == "n" and "Lage von Spielern gesammelt") or "Lage aus Classic"
            if p[9] and view.floor ~= 0 then b.origin = "Der Ort stimmt, aber die Karte des Spiels zeichnet diesen Raum nicht – der Lageplan schon. " .. b.origin end
            if rough then b.origin = b.origin .. " · auf dem Lageplan nur ungefähr" end
            b:SetFrameLevel(level + ((DM.IsPicked and DM.IsPicked(p[1], p[2])) and 9 or 5))
            b:SetShown(b.x ~= false)
            Seen("boss")
            if p[9] and view.floor ~= 0 then Seen("off") end
            if b.qmark == "active" then Seen("quest") end
            if b.dead then Seen("dead") end
        end
    end
    -- 1.1.29.0: weitere Orte, an denen ein Boss stehen kann (data/dungeonways.lua).
    local ways = WeintCodex.DungeonWays
    for _, a in ipairs(view.floor ~= 0 and ways and ways.ALSO and ways.ALSO[view.inst] or {}) do
        local boss = a[3] == view.floor and DM.Boss(a[1], a[2])
        if boss then
            n = n + 1
            local b = Pin(n)
            PaintPin(b, a[1], a[2], boss, scale, true)
            b.x, b.y = a[4] * w, -a[5] * h
            b.origin = "Lage von Spielern gesammelt"
            b:SetFrameLevel(level + 4)
            b:Show()
            Seen("also")
        end
    end
    -- 1.1.0.6: Statuen und andere Reihenfolgen (data/dungeonmarks.lua), nur
    -- auf der Ebene selbst; Lage nach Himmelsrichtung, nicht gemessen.
    local marks = WeintCodex.DungeonMarks
    for _, m in ipairs(view.floor ~= 0 and type(marks) == "table" and marks[view.inst] or {}) do
        if m[3] == view.floor then
            n = n + 1
            local b = Pin(n)
            local size = math.max(16, math.floor(DM.PIN * 0.8 * scale + 0.5))
            b:SetSize(size, size)
            b.size = size
            b.art:Hide()
            b.disc:Show()
            b.artFile, b.hasArt = false, false
            b.badge:Hide()
            b.num:ClearAllPoints()
            b.num:SetPoint("CENTER", b, "CENTER", 0, 0)
            b.num:SetText(tostring(m[6]))
            b.num:SetShown(true)
            b.x, b.y = m[4] * w, -m[5] * h
            b.dungeon, b.boss, b.label = m[1], m[2], m[7]
            b.also, b.mark, b.dead = false, true, false
            b.done:Hide()
            b.halo:Hide()
            b:SetAlpha(1)
            DM.MarkBossPin(b, nil, nil)
            b.origin = "Reihenfolge von Spielern gesammelt · Lage nur ungefähr"
            b:SetFrameLevel(level + 6)
            b:Show()
        end
    end
    DM.Spread(n, w, h)
    for i = 1, n do
        local b = DM.pinList[i]
        if b.px then
            b:ClearAllPoints()
            b:SetPoint("CENTER", view.page, "TOPLEFT", b.px, b.py)
            local dx, dy = b.px - b.x, b.py - b.y
            if dx * dx + dy * dy > (b.size * 0.35) ^ 2 then
                b.spot:ClearAllPoints()
                b.spot:SetPoint("CENTER", view.page, "TOPLEFT", b.x, b.y)
                b.spot:Show()
                if b.lead then
                    b.lead:SetStartPoint("TOPLEFT", view.page, b.x, b.y)
                    b.lead:SetEndPoint("TOPLEFT", view.page, b.px, b.py)
                    b.lead:Show()
                end
            end
        end
    end
    return Rest(n)
end

--------------------------------------------------
-- Eingang und Treppen (1.1.29.0, data/dungeonways.lua)
--------------------------------------------------
-- Von Spielern gesammelt; wo keiner steht, ist keiner BEKANNT. Klick auf eine
-- Treppe wechselt die Ebene. 1.1.49.0 (Spieler: "die Markierungen sind echt
-- schlecht"): eine Treppe war eine kleine helle Raute mit Zahl und sah aus
-- wie ein Bosspunkt. Jetzt ein dunkles Schild mit Stufen und der Zielebene.
DM.wayList = {}
local function WayPin(i)
    local b = DM.wayList[i]
    if b then return b end
    b = CreateFrame("Button", nil, view.page)
    b.rim = b:CreateTexture(nil, "ARTWORK")
    b.rim:SetAllPoints(b)
    b.tex = b:CreateTexture(nil, "ARTWORK", nil, 1)
    b.text = K.NewText(b, 11)
    b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.fill = b:CreateTexture(nil, "ARTWORK", nil, 1)
    b.fill:SetPoint("TOPLEFT", b, "TOPLEFT", 1.5, -1.5)
    b.fill:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1.5, 1.5)
    b.tex:SetDrawLayer("ARTWORK", 2)
    b.to, b.item = false, false
    b:SetScript("OnEnter", function(self)
        local gt, m = _G.GameTooltip, C.textMuted
        gt:SetOwner(self, "ANCHOR_RIGHT")
        if self.to then
            local name = DM.FloorName and DM.FloorName(self.to)
            gt:SetText("Weg zu Ebene " .. self.to .. (name and (": " .. name) or ""), 1, 1, 1)
            if self.item then
                local w = C.warningBright or C.textNormal
                gt:AddLine("Braucht: " .. (DM.ItemName(self.item) or "einen Schlüssel"), w[1], w[2], w[3])
            end
            gt:AddLine("Klick: diese Ebene zeigen", m[1], m[2], m[3])
        else
            gt:SetText("Eingang", 1, 1, 1)
        end
        gt:AddLine("Lage von Spielern gesammelt", m[1], m[2], m[3])
        gt:Show()
    end)
    b:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    b:SetScript("OnClick", function(self) if self.to then DM.ShowFloor(self.to) end end)
    DM.wayList[i] = b
    return b
end

function DM.PlaceWays()
    for _, b in ipairs(DM.wayList) do b:Hide() end
    local W = WeintCodex.DungeonWays
    if not (view and W and view.floor and view.floor > 0) then return 0 end
    local w, h = K.Plain(view.page:GetWidth()), K.Plain(view.page:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return 0 end
    local size = math.floor(24 * DM.MapScale(w) + 0.5)
    local gold = (WeintCodex.GameColors or {}).frameAccent or C.gold
    local d, t = C.surface0 or C.surface1, C.textBright
    local n = 0
    local function Put(x, y)
        n = n + 1
        local b = WayPin(n)
        b:SetSize(size, size)
        b:ClearAllPoints()
        b:SetPoint("CENTER", view.page, "TOPLEFT", x * w, -y * h)
        b:SetFrameLevel((K.Plain(view.page:GetFrameLevel()) or 1) + 3)
        b.tex:ClearAllPoints()
        b:Show()
        return b
    end
    for _, e in ipairs(W.ENTRANCES and W.ENTRANCES[view.inst] or {}) do
        if e[1] == view.floor then
            local b = Put(e[2], e[3])
            b.to, b.item = false, false
            b.rim:SetTexture(K.MEDIA .. "disc_hd")
            b.rim:SetVertexColor(gold[1], gold[2], gold[3], 1)
            b.fill:SetTexture(K.MEDIA .. "disc_hd")
            b.fill:SetVertexColor(d[1], d[2], d[3], 1)
            b.fill:Show()
            b.tex:SetSize(size * 0.6, size * 0.6)
            b.tex:SetPoint("CENTER", b, "CENTER", 0, 0)
            b.tex:SetTexture(K.MEDIA .. "icon_gate")
            b.tex:SetVertexColor(gold[1], gold[2], gold[3], 1)
            b.tex:Show()
            b.text:SetText("")
            if DM.seen then DM.seen.entrance = true end
        end
    end
    for _, e in ipairs(W.STAIRS and W.STAIRS[view.inst] or {}) do
        if e[1] == view.floor and view.map.floors[e[4]] then
            local b = Put(e[2], e[3])
            b.to, b.item = e[4], e[5] or false
            local ph = math.max(18, math.floor(size * 0.86 + 0.5))
            b:SetSize(ph * 2, ph)
            b.rim:SetTexture(K.MEDIA .. "way_pill")
            b.rim:SetVertexColor(t[1], t[2], t[3], 1)
            b.fill:SetTexture(K.MEDIA .. "way_pill")
            b.fill:SetVertexColor(d[1], d[2], d[3], 1)
            b.fill:Show()
            b.tex:SetSize(ph * 0.62, ph * 0.62)
            b.tex:SetPoint("CENTER", b, "LEFT", ph * 0.68, 0)
            b.tex:SetTexture(K.MEDIA .. "icon_stairs")
            b.tex:SetVertexColor(t[1], t[2], t[3], 1)
            b.tex:Show()
            b.text:ClearAllPoints()
            b.text:SetPoint("CENTER", b, "RIGHT", -ph * 0.64, 0)
            K.SetFont(b.text, math.max(11, math.floor(ph * 0.6 + 0.5)))
            b.text:SetTextColor(t[1], t[2], t[3])
            b.text:SetText(tostring(e[4]))
            if DM.seen then DM.seen.stairs = true end
        end
    end
    return n
end

--------------------------------------------------
-- Quests auf der Dungeonkarte (1.1.19.0)
--------------------------------------------------
-- Wunsch: "im Dungeon Journal ist auf einer Instanzkarte auch eingezeichnet,
-- wenn man irgendwo Quests machen muss - das waere fuer meine Karten in Codex
-- auch gut". WO: data/dungeonquestpins.lua (von Spielern gesammelt, auf
-- unsere Ebenen gelegt). WAS GERADE ANSTEHT: nur der Client
-- (DungeonPages.QuestState) - antwortet er nicht, steht ein neutraler Punkt,
-- nie ein "!" oder "?", das niemand gemessen hat.
--   !  gelb   eine Quest beginnt hier, noch nicht angenommen
--   ?  gelb   hier abgeben, die Quest ist fertig
--   ●  blau   hier etwas tun (benutzen, ansehen) fuer eine Quest im Log
--             (gefuellte Scheibe, kein Zeichen - die Schriften des Spiels
--             kennen nicht jedes Symbol)
--   ?  grau   hier abgeben, die Quest ist noch nicht fertig
--   !  grau   beginnt hier, Stufe noch zu niedrig
--   ·  blass  alles hier erledigt
DM.QPIN = 22
DM.qpinList = {}
DM.QUEST_GLYPH = {
    start   = { "!", "warningBright", 1 },
    ready   = { "?", "warningBright", 2 },
    use     = { "", "blueBright", 3 },
    turnin  = { "?", "textMuted", 4 },
    later   = { "!", "textMuted", 5 },
    unknown = { "", "textMuted", 6 },
    done    = { "", "textFaint", 7 },
}

local function Faction()
    local f = _G.UnitFactionGroup
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, "player")
    v = ok and K.Plain(v) or nil
    return (v == "Alliance" and "a") or (v == "Horde" and "h") or nil
end

-- Quests einer Liste fuer die eigene Fraktion; Fraktion unbekannt: alle.
function DM.QuestIds(list, fac)
    local out = {}
    for _, id in ipairs(list or {}) do out[#out + 1] = id end
    for _, side in ipairs({ "a", "h" }) do
        if fac == nil or fac == side then
            for _, id in ipairs(list and list[side] or {}) do out[#out + 1] = id end
        end
    end
    return out
end

local function QuestTitle(id)
    local ql = _G.C_QuestLog
    local ok, t = pcall(ql and ql.GetTitleForQuestID or function() return nil end, id)
    t = ok and K.Plain(t) or nil
    return (type(t) == "string" and t ~= "") and t or nil
end
DM.QuestTitle = QuestTitle

-- Zustand eines Punkts: { art = Schluessel aus QUEST_GLYPH, rows = { { id, Rolle, Zustand }, ... } }.
-- Rolle: "beginnt", "beendet", "benutzen". Leer (keine Quest der eigenen
-- Fraktion): nil - dann kein Punkt.
function DM.QuestPinState(p, fac)
    local DP = WeintCodex.DungeonPages
    local State = DP and DP.QuestState or function() return nil end
    local rows, best = {}, nil
    local function Want(kind)
        local g = DM.QUEST_GLYPH[kind]
        if not best or g[3] < DM.QUEST_GLYPH[best][3] then best = kind end
    end
    local roles = { { p[6], "beginnt" }, { p[7], "beendet" }, { p[8], "benutzen" } }
    for _, r in ipairs(roles) do
        for _, id in ipairs(DM.QuestIds(r[1], fac)) do
            local st = State({ id = id })
            rows[#rows + 1] = { id, r[2], st }
            if st == nil then Want("unknown")
            elseif st == "done" or st == "missed" then Want("done")
            elseif r[2] == "beginnt" then
                if st == "open" then Want("start") elseif st == "later" then Want("later") else Want("done") end
            elseif r[2] == "beendet" then
                if st == "ready" then Want("ready") elseif st == "active" then Want("turnin") else Want("done") end
            else
                if st == "active" or st == "ready" then Want("use") else Want("done") end
            end
        end
    end
    if #rows == 0 then return nil end
    return { art = best, rows = rows }
end

--------------------------------------------------
-- Quests an den Bossen (1.1.28.0)
--------------------------------------------------
-- Wunsch: "wenn man eine Quest fuer die Dungeon hat, dann auf der Karte
-- erkennen, wo man die Quest machen muss - wie im DungeonJournal". Welche
-- Quest einen Boss braucht (Ziel oder Beute): data/dungeonbossquests.lua,
-- von Spielern gesammelt. Ob sie gerade ansteht, sagt nur der Client:
--   blau  Ring und Marke: eine Quest im Questlog braucht diesen Boss noch
--         (Zahl = wie viele)
--   grau  Marke "!": eine Quest dieses Dungeons, die du annehmen kannst
--   nichts: erledigt, fuer diesen Boss schon erfuellt, andere Fraktion oder
--         Klasse - und Quests, die nicht zum Dungeon gehoeren und nicht im
--         Log stehen (sonst truege jeder Geissel-Boss Abzeichen-Quests).
DM.BOSS_QUEST_RANK = { active = 1, ready = 2, open = 3, later = 4 }

local function ClassId()
    local f = _G.UnitClass
    if type(f) ~= "function" then return nil end
    local ok, _, _, cid = pcall(f, "player")
    cid = ok and K.Plain(cid) or nil
    return (type(cid) == "number" and cid > 0) and cid or nil
end
-- Klassenmaske des Spiels: Bit (Klasse - 1). 0 = alle; Klasse unbekannt: alle.
function DM.ClassAllowed(mask, cid)
    if type(mask) ~= "number" or mask <= 0 or not cid then return true end
    return math.floor(mask / 2 ^ (cid - 1)) % 2 == 1
end

local journalSet = {}
local function InJournal(dungeonId, id)
    local set = journalSet[dungeonId]
    if not set then
        set = {}
        local J = WeintCodex.DungeonJournal
        for _, q in ipairs(J and J.Quests and J.Quests(dungeonId) or {}) do set[q.id] = true end
        journalSet[dungeonId] = set
    end
    return set[id] == true
end

local function ItemName(id)
    if type(id) ~= "number" or id <= 0 then return nil end
    local ci = _G.C_Item
    local fn = ci and ci.GetItemNameByID or _G.GetItemInfo
    if type(fn) ~= "function" then return nil end
    local ok, n = pcall(fn, id)
    n = ok and K.Plain(n) or nil
    return (type(n) == "string" and n ~= "") and n or nil
end
DM.ItemName = ItemName

-- Ziele einer Quest vom Client: { { text, fertig }, ... } oder nil.
function DM.Objectives(id)
    local ql = _G.C_QuestLog
    if not (ql and ql.GetQuestObjectives) then return nil end
    local ok, objs = pcall(ql.GetQuestObjectives, id)
    if not ok or type(objs) ~= "table" then return nil end
    local out = {}
    for _, o in ipairs(objs) do
        local t = type(o) == "table" and K.Plain(o.text) or nil
        if type(t) == "string" and t ~= "" then
            local fin = K.Plain(o.finished)
            out[#out + 1] = { t, fin == true }
        end
    end
    return out
end

-- Ist das Ziel, das zu `needle` (Name des Bosses oder Gegenstands) gehoert,
-- schon erfuellt? true/false, nil = kein Ziel nennt den Namen.
function DM.ObjectiveDone(id, needle)
    if type(needle) ~= "string" or needle == "" then return nil end
    for _, o in ipairs(DM.Objectives(id) or {}) do
        if string.find(o[1], needle, 1, true) then return o[2] end
    end
    return nil
end

-- Quests, die diesen Boss brauchen, mit Stand: { { id, how, item, state, objDone }, ... }.
function DM.BossQuests(dungeonId, bossId)
    local all = WeintCodex.DungeonBossQuests
    local list = dungeonId and type(all) == "table" and all[dungeonId] and all[dungeonId][bossId]
    if not list then return {} end
    local DP = WeintCodex.DungeonPages
    local State = DP and DP.QuestState
    if type(State) ~= "function" then return {} end
    local fac, cid = Faction(), ClassId()
    local boss = DM.Boss(dungeonId, bossId)
    local out = {}
    for _, r in ipairs(list) do
        if (r[4] == "" or not fac or r[4] == fac) and DM.ClassAllowed(r[5], cid) then
            local st = State({ id = r[1], requires = r[6] })
            if st == "active" or st == "ready"
               or ((st == "open" or st == "later") and InJournal(dungeonId, r[1])) then
                local q = { id = r[1], how = r[2], item = r[3], state = st }
                if st == "active" then
                    q.objDone = DM.ObjectiveDone(r[1], r[2] == "i" and ItemName(r[3]) or (boss and boss.name))
                end
                out[#out + 1] = q
            end
        end
    end
    table.sort(out, function(a, b)
        local x, y = DM.BOSS_QUEST_RANK[a.state] or 9, DM.BOSS_QUEST_RANK[b.state] or 9
        if x ~= y then return x < y end
        return a.id < b.id
    end)
    return out
end

-- Wie viele Quests brauchen diesen Boss: noch offen im Log, annehmbar.
function DM.QuestCount(dungeonId, bossId, qs)
    if not qs then
        if not dungeonId or K.Get(KEY, "dungeonQuests") == false then return 0, 0 end
        qs = DM.BossQuests(dungeonId, bossId)
    end
    local active, open = 0, 0
    for _, q in ipairs(qs) do
        if q.state == "active" and q.objDone ~= true then active = active + 1
        elseif q.state == "open" then open = open + 1 end
    end
    return active, open
end

-- Questmarke an einen Bosspunkt (oder weg). Rueckgabe: "active", "open" oder
-- nil; am Punkt steht false fuer "keine" (nil fiele auf den Rahmen durch).
function DM.MarkBossPin(b, dungeonId, bossId)
    local qs = (dungeonId and K.Get(KEY, "dungeonQuests") ~= false) and DM.BossQuests(dungeonId, bossId) or {}
    b.quests = qs
    local active, open = DM.QuestCount(nil, nil, qs)
    local gold = (WeintCodex.GameColors or {}).frameAccent or { 0.76, 0.64, 0.44, 1 }
    local dark = C.surface0 or C.surface1
    b.qmark = false
    if active > 0 then
        local col = C.blueBright or C.textBright
        b.ring:SetVertexColor(col[1], col[2], col[3], 1)
        b.qbadge:SetVertexColor(col[1], col[2], col[3], 1)
        b.qtext:SetText(active > 1 and tostring(active) or "!")
        b.qtext:SetTextColor(dark[1], dark[2], dark[3], 1)
        b.qmark = "active"
    elseif open > 0 then
        b.ring:SetVertexColor(gold[1], gold[2], gold[3], 1)
        local col = C.textMuted or C.textNormal
        b.qbadge:SetVertexColor(col[1], col[2], col[3], 0.9)
        b.qtext:SetText("!")
        b.qtext:SetTextColor(dark[1], dark[2], dark[3], 1)
        b.qmark = "open"
    else
        b.ring:SetVertexColor(gold[1], gold[2], gold[3], 1)
    end
    b.qbadge:SetShown(b.qmark ~= false)
    b.qtext:SetShown(b.qmark ~= false)
    return b.qmark or nil
end

local HOW_TEXT = { k = "Ziel der Quest", n = "Für die Quest gebraucht" }
function DM.HowText(q)
    if q.how == "i" then
        local n = ItemName(q.item)
        return n and ("Beute: " .. n) or "Beute für die Quest"
    end
    return HOW_TEXT[q.how] or "Für die Quest gebraucht"
end

-- Zeilen im Tooltip eines Bosspunkts.
function DM.QuestTipLines(gt, quests)
    local Q = (WeintCodex.DungeonPages or {}).QUEST_STATE or {}
    local n, m, ok = C.textNormal, C.textMuted, C.success or C.textNormal
    local J = WeintCodex.DungeonJournal
    for _, q in ipairs(quests) do
        local title = QuestTitle(q.id) or (J and J.QuestName and J.QuestName(q.id)) or ("Quest " .. q.id)
        local info = Q[q.state]
        local word = info and info.text or "Status unbekannt"
        if q.state == "later" then word = "Stufe zu niedrig" end
        if q.state == "active" and q.objDone == true then word = "Hier erledigt" end
        local col = info and C[info.color] or m
        gt:AddDoubleLine("Quest: „" .. title .. "“", word, n[1], n[2], n[3], col[1], col[2], col[3])
        gt:AddLine("   " .. DM.HowText(q), m[1], m[2], m[3])
        if q.state == "active" then
            for i, o in ipairs(DM.Objectives(q.id) or {}) do
                if i > 4 then break end
                local c = o[2] and ok or n
                gt:AddLine("   · " .. o[1], c[1], c[2], c[3])
            end
            local EV = WeintCodex.UIEveryday
            local grp = EV and EV.GroupText and EV.GroupText(q.id)
            if grp then gt:AddLine("   " .. grp, m[1], m[2], m[3]) end
        end
    end
end

--------------------------------------------------
-- Questgebiete vom Spiel, Herkunft der Questgegenstaende (1.1.28.0)
--------------------------------------------------
-- Wunsch: "die Karte aufmachen und sehen, wo ich spezielle Questitems
-- einsammeln kann". Keine unserer Sammlungen kennt Questobjekte IN den
-- Dungeons (die Questdatenbank fuehrt sie ohne Lage). Darum:
--   1. das Spiel fragen: C_QuestLog.GetQuestsOnMap fuer die Kartennummer
--      jeder Ebene (data/dungeonmapids.lua). Kennt es ein Questgebiet auf
--      dieser Ebene, steht dort ein blauer Ring "Questgebiet (vom Spiel)".
--      Ob der Client das in den klassischen Dungeons beantwortet, ist
--      ungemessen - antwortet er nicht, steht nichts (`/wcui dungeonkarte`
--      zaehlt die Antworten);
--   2. in Worten, wovon der Gegenstand kommt (Questdatenbank: wer ihn fallen
--      laesst, aus welchem Objekt er kommt) - ohne Lage, nie ein geratener Punkt.
DM.CLIENT_SPOTS = 12    -- hoechstens so viele Questgebiete je Ebene

-- Felder eines Eintrags der Questdatenbank (leere Felder bleiben leer).
local function Fields(text)
    local out, i = {}, 1
    if type(text) ~= "string" then return out end
    for f in string.gmatch(text .. "\t", "([^\t]*)\t") do
        out[i] = f
        i = i + 1
    end
    return out
end
DM.Fields = Fields

local function Ids(text)
    local out = {}
    for n in string.gmatch(text or "", "%d+") do out[#out + 1] = tonumber(n) end
    return out
end

local function DbName(section, id)
    local db = WeintCodex.QuestDBData
    local e = db and db[section] and db[section][id]
    if type(e) ~= "string" then return nil end
    local name = string.match(e, "^([^\t]*)")
    return (name and name ~= "") and name or nil
end

-- Woher die Gegenstaende einer Quest kommen: { { item, npcs = {Namen}, objs = {Namen} }, ... }
-- und Objekte, die man benutzen muss: { Namen }. Nur, was die Questdatenbank kennt.
function DM.ItemSources(questId, limit)
    local db = WeintCodex.QuestDBData
    local f = Fields(db and db.q and db.q[questId])
    limit = limit or 3
    local items, use = {}, {}
    for _, item in ipairs(Ids(f[12])) do
        local src = Fields(db.i and db.i[item])
        local r = { item = item, npcs = {}, objs = {} }
        for _, n in ipairs(Ids(src[1])) do
            local name = DbName("n", n)
            if name and #r.npcs < limit then r.npcs[#r.npcs + 1] = name end
        end
        for _, o in ipairs(Ids(src[2])) do
            local name = DbName("o", o)
            if name and #r.objs < limit then r.objs[#r.objs + 1] = name end
        end
        if #r.npcs > 0 or #r.objs > 0 then items[#items + 1] = r end
    end
    for _, o in ipairs(Ids(f[11])) do
        local name = DbName("o", o)
        if name and #use < limit then use[#use + 1] = name end
    end
    return items, use
end

-- Eine Zeile je Gegenstand: "Name: aus Truhe, von Gegner A, Gegner B".
function DM.SourceLines(questId)
    local items, use = DM.ItemSources(questId)
    local out = {}
    for _, r in ipairs(items) do
        local parts = {}
        if #r.objs > 0 then parts[#parts + 1] = "aus " .. table.concat(r.objs, ", ") end
        if #r.npcs > 0 then parts[#parts + 1] = "von " .. table.concat(r.npcs, ", ") end
        out[#out + 1] = (ItemName(r.item) or "Questgegenstand") .. ": " .. table.concat(parts, "; ")
    end
    if #use > 0 then out[#out + 1] = "Benutzen: " .. table.concat(use, ", ") end
    return out
end

-- Kartennummern einer Ebene (Liste) oder leer.
function DM.FloorMaps(inst, floor)
    local all = WeintCodex.DungeonMapIds
    return (type(all) == "table" and all[inst] and all[inst][floor]) or {}
end

-- Questgebiete, die das Spiel auf dieser Ebene nennt: { { id, x, y }, ... }.
-- nil = das Spiel kennt die Frage nicht; {} = es nennt hier nichts.
function DM.ClientSpots(inst, floor)
    local ql = _G.C_QuestLog
    if not (ql and type(ql.GetQuestsOnMap) == "function") then return nil end
    local out, seen = {}, {}
    for _, map in ipairs(DM.FloorMaps(inst, floor)) do
        local ok, list = pcall(ql.GetQuestsOnMap, map)
        if ok and type(list) == "table" then
            for _, info in ipairs(list) do
                if type(info) == "table" and #out < DM.CLIENT_SPOTS then
                    local id, x, y = K.Plain(info.questID), K.Plain(info.x), K.Plain(info.y)
                    if type(id) == "number" and id > 0 and not seen[id] and type(x) == "number" and type(y) == "number"
                       and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
                        seen[id] = true
                        out[#out + 1] = { id = id, x = x, y = y }
                    end
                end
            end
        end
    end
    return out
end

local function SpotTip(self)
    local gt = _G.GameTooltip
    local q = self.spot
    if not (gt and q) then return end
    gt:SetOwner(self, "ANCHOR_RIGHT")
    local b, n, m, ok = C.textBright, C.textNormal, C.textMuted, C.success or C.textNormal
    gt:SetText(QuestTitle(q.id) or ("Quest " .. q.id), b[1], b[2], b[3])
    gt:AddLine(self.ready and "Abgabe" or "Questgebiet", m[1], m[2], m[3])
    for i, o in ipairs(DM.Objectives(q.id) or {}) do
        if i > 6 then break end
        local c = o[2] and ok or n
        gt:AddLine(o[1], c[1], c[2], c[3])
    end
    for _, l in ipairs(DM.SourceLines(q.id)) do gt:AddLine(l, m[1], m[2], m[3], true) end
    gt:AddLine("Ort vom Spiel", m[1], m[2], m[3])
    gt:Show()
end

local function SpotPin(i)
    local b = DM.spotList[i]
    if b then return b end
    b = CreateFrame("Frame", nil, view.page)
    b:EnableMouse(true)
    b.ring = b:CreateTexture(nil, "ARTWORK")
    b.ring:SetAllPoints(b)
    b.ring:SetTexture(K.MEDIA .. "disc_hd")
    b.hole = b:CreateTexture(nil, "ARTWORK", nil, 1)
    b.hole:SetPoint("TOPLEFT", b, "TOPLEFT", 4, -4)
    b.hole:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -4, 4)
    b.hole:SetTexture(K.MEDIA .. "disc_hd")
    b.glyph = K.NewText(b, 13)
    b.glyph:SetPoint("CENTER", b, "CENTER", 0, 0)
    b:SetScript("OnEnter", SpotTip)
    b:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    DM.spotList[i] = b
    return b
end
DM.spotList = DM.spotList or {}

-- Questgebiete des Spiels auf der gezeigten Ebene setzen.
function DM.PlaceClientSpots()
    for _, b in ipairs(DM.spotList) do b:Hide() end
    if not view or not view.floor or view.floor == 0 or K.Get(KEY, "dungeonQuests") == false then return 0 end
    local spots = DM.ClientSpots(view.inst, view.floor)
    if not spots or #spots == 0 then return 0 end
    local w, h = K.Plain(view.page:GetWidth()), K.Plain(view.page:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return 0 end
    local scale = math.max(0.7, PinSize() * DM.MapScale(w))
    local col = C.blueBright or C.textBright
    local dark = C.surface0 or C.surface1
    local ql = _G.C_QuestLog
    for i, q in ipairs(spots) do
        local b = SpotPin(i)
        local size = math.floor(DM.QPIN * 1.2 * scale + 0.5)
        b:SetSize(size, size)
        b.ring:SetVertexColor(col[1], col[2], col[3], 0.9)
        b.hole:SetVertexColor(dark[1], dark[2], dark[3], 0.55)
        local okC, done = pcall(ql.IsComplete or function() return nil end, q.id)
        b.ready = okC and K.Plain(done) == true
        b.glyph:SetText(b.ready and "?" or "")
        b.glyph:SetTextColor(col[1], col[2], col[3], 1)
        b.spot = q
        b.x, b.y = q.x * w, -q.y * h
        b:ClearAllPoints()
        b:SetPoint("CENTER", view.page, "TOPLEFT", b.x, b.y)
        b:SetFrameLevel((K.Plain(view.page:GetFrameLevel()) or 1) + 6)
        b:Show()
    end
    return #spots
end

-- Codex-Dungeon einer Instanz (ueber die Bosspunkte) oder nil.
function DM.DungeonOf(inst)
    for _, p in ipairs(type(WeintCodex.DungeonPins) == "table" and WeintCodex.DungeonPins[inst] or {}) do
        local D = WeintCodex.DungeonData
        if D and D.Get and D.Get(p[1]) then return p[1] end
    end
    return nil
end

-- Deine Quests in dieser Instanz, mit allen bekannten Orten:
-- { { id, state, title, places = { { floor, x, y, label, how, item, done }, ... } }, ... }
-- Nur Quests im Questlog. Ein Ort nur, wo der Bestand ihn kennt - Gegner
-- ohne Bosspunkt stehen im Dungeon verteilt, ohne Lage (places leer).
function DM.HereQuests(inst)
    local DP = WeintCodex.DungeonPages
    local State = DP and DP.QuestState
    if type(State) ~= "function" then return {} end
    local byId, list = {}, {}
    local function Row(id, st)
        local r = byId[id]
        if not r then
            r = { id = id, state = st, places = {} }
            byId[id] = r
            list[#list + 1] = r
        end
        return r
    end
    for _, p in ipairs(type(WeintCodex.DungeonPins) == "table" and WeintCodex.DungeonPins[inst] or {}) do
        local boss = DM.Boss(p[1], p[2])
        for _, q in ipairs(boss and DM.BossQuests(p[1], p[2]) or {}) do
            if q.state == "active" or q.state == "ready" then
                local r = Row(q.id, q.state)
                r.places[#r.places + 1] = { floor = p[3], x = p[4], y = p[5], label = boss.name,
                                            how = q.how, item = q.item, done = q.objDone == true }
            end
        end
    end
    local fac = Faction()
    for _, p in ipairs(type(WeintCodex.DungeonQuestPins) == "table" and WeintCodex.DungeonQuestPins[inst] or {}) do
        for _, role in ipairs({ { p[7], "turnin" }, { p[8], "use" } }) do
            for _, id in ipairs(DM.QuestIds(role[1], fac)) do
                local st = State({ id = id })
                if st == "active" or st == "ready" then
                    local r = Row(id, st)
                    r.places[#r.places + 1] = { floor = p[1], x = p[2], y = p[3], label = p[5], how = role[2] }
                end
            end
        end
    end
    -- 1.1.28.0: Questgebiete, die das Spiel auf einer Ebene nennt.
    for floor in pairs(type(WeintCodex.DungeonMapIds) == "table" and WeintCodex.DungeonMapIds[inst] or {}) do
        for _, q in ipairs(DM.ClientSpots(inst, floor) or {}) do
            local st = State({ id = q.id })
            if st == "active" or st == "ready" then
                local r = Row(q.id, st)
                r.places[#r.places + 1] = { floor = floor, x = q.x, y = q.y, label = "Questgebiet", how = "client" }
            end
        end
    end
    local did = DM.DungeonOf(inst)
    local J = WeintCodex.DungeonJournal
    for _, q in ipairs((did and J and J.Quests) and J.Quests(did) or {}) do
        local st = State(q)
        if st == "active" or st == "ready" then Row(q.id, st) end
    end
    for _, r in ipairs(list) do
        r.title = QuestTitle(r.id) or (J and J.QuestName and J.QuestName(r.id)) or ("Quest " .. r.id)
    end
    table.sort(list, function(a, b)
        if a.state ~= b.state then return a.state == "active" end
        return a.title < b.title
    end)
    return list
end

-- Zweite Zeile einer Quest in der Liste: wo.
function DM.WhereText(r, floors)
    if #r.places == 0 then
        if r.state == "ready" then return "Fertig – abgeben" end
        -- 1.1.28.0: wenigstens, wovon der Gegenstand kommt.
        local src = DM.SourceLines(r.id)
        if src[1] then return src[1] .. " · Ort unbekannt" end
        return "Ort im Dungeon nicht bekannt"
    end
    local parts, seen = {}, {}
    for _, pl in ipairs(r.places) do
        local key = pl.label .. "|" .. tostring(pl.floor)
        if not seen[key] then
            seen[key] = true
            local t = pl.how == "turnin" and ("Abgabe: " .. pl.label) or (pl.how == "use" and ("Hier tun: " .. pl.label) or pl.label)
            if pl.done then t = t .. " – erledigt" end
            if (floors or 1) > 1 and pl.floor and pl.floor > 0 then
                -- Eine Seite mit eigenem Namen (Stratholme) sagt mehr als ihre Nummer.
                local DF = WeintCodex.UIDungeonFloor
                t = t .. " (" .. (DF and DF.Label(view and view.inst, pl.floor) or ("Ebene " .. pl.floor)) .. ")"
            end
            parts[#parts + 1] = t
        end
    end
    return table.concat(parts, ", ")
end

local ROLE_ORDER = { beginnt = 1, beendet = 2, benutzen = 3 }
local function QuestTip(self)
    local gt = _G.GameTooltip
    local p, st = self.qpin, self.qstate
    if not (gt and p and st) then return end
    gt:SetOwner(self, "ANCHOR_RIGHT")
    local b, n, m = C.textBright, C.textNormal, C.textMuted
    gt:SetText(p[5], b[1], b[2], b[3])
    gt:AddLine(p[4] < 0 and "Gegenstand in der Welt" or "Person", m[1], m[2], m[3])
    local Q = (WeintCodex.DungeonPages or {}).QUEST_STATE or {}
    table.sort(st.rows, function(x, y) return ROLE_ORDER[x[2]] < ROLE_ORDER[y[2]] end)
    for _, r in ipairs(st.rows) do
        local title = QuestTitle(r[1]) or ("Quest " .. r[1])
        local info = r[3] and Q[r[3]]
        local word = info and info.text and (string.find(info.text, "%d", 1, true) and "Stufe zu niedrig" or info.text) or "Status unbekannt"
        local col = info and C[info.color] or m
        local role = r[2] == "beginnt" and "Beginnt" or (r[2] == "beendet" and "Abgabe" or "Hier tun")
        gt:AddDoubleLine(role .. ": „" .. title .. "“", word, n[1], n[2], n[3], col[1], col[2], col[3])
    end
    gt:AddLine("Lage von Spielern gesammelt · Rechtsklick: Dungeon im Codex", m[1], m[2], m[3], true)
    gt:Show()
end

local function QuestPin(i)
    local b = DM.qpinList[i]
    if b then return b end
    b = CreateFrame("Button", nil, view.page)
    b:RegisterForClicks("RightButtonUp")
    b.rim = b:CreateTexture(nil, "ARTWORK")
    b.rim:SetAllPoints(b)
    b.rim:SetTexture(K.MEDIA .. "disc_hd")
    b.disc = b:CreateTexture(nil, "ARTWORK", nil, 1)
    b.disc:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
    b.disc:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
    b.disc:SetTexture(K.MEDIA .. "disc_hd")
    local s0 = C.surface0 or C.surface1
    b.disc:SetVertexColor(s0[1], s0[2], s0[3], 1)
    b.glyph = K.NewText(b, 14)
    b.glyph:SetPoint("CENTER", b, "CENTER", 0, 0)
    b:SetScript("OnEnter", QuestTip)
    b:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    b:SetScript("OnClick", function(self) DM.OpenInstance(self.inst) end)
    DM.qpinList[i] = b
    return b
end

-- Rechtsklick auf einen Questpunkt: der Dungeon der Instanz im Codex.
function DM.OpenInstance(inst)
    for _, p in ipairs(type(WeintCodex.DungeonPins) == "table" and WeintCodex.DungeonPins[inst] or {}) do
        local D = WeintCodex.DungeonData
        if D and D.Get and D.Get(p[1]) then
            local CL = WeintCodex.UICodexLinks
            local function pre()
                local DP = WeintCodex.DungeonPages
                if DP and DP.Select then DP.Select(p[1]) end
            end
            if CL and CL.Open then return CL.Open("dungeons", pre) end
            return false
        end
    end
    return false
end

function DM.PlaceQuestPins()
    for _, b in ipairs(DM.qpinList) do b:Hide() end
    if not view or not view.floor or view.floor == 0 or K.Get(KEY, "dungeonQuests") == false then return 0 end
    local all = WeintCodex.DungeonQuestPins
    local list = type(all) == "table" and all[view.inst] or nil
    if not list then return 0 end
    local w, h = K.Plain(view.page:GetWidth()), K.Plain(view.page:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return 0 end
    local scale = math.max(0.7, PinSize() * DM.MapScale(w))
    local fac = Faction()
    local n = 0
    for _, p in ipairs(list) do
        if p[1] == view.floor then
            local st = DM.QuestPinState(p, fac)
            if st then
                n = n + 1
                local b = QuestPin(n)
                local g = DM.QUEST_GLYPH[st.art]
                local col = C[g[2]] or C.textMuted
                local size = math.floor(DM.QPIN * scale * (st.art == "done" and 0.6 or 1) + 0.5)
                b:SetSize(size, size)
                b.rim:SetVertexColor(col[1], col[2], col[3], st.art == "done" and 0.6 or 1)
                local inner = st.art == "use" and col or (C.surface0 or C.surface1)
                b.disc:SetVertexColor(inner[1], inner[2], inner[3], 1)
                b.glyph:SetText(g[1])
                b.glyph:SetTextColor(col[1], col[2], col[3], 1)
                b.qpin, b.qstate, b.inst, b.art = p, st, view.inst, st.art
                b.x, b.y = p[2] * w, -p[3] * h
                if DM.seen then
                    if st.art == "start" or st.art == "ready" or st.art == "use" then DM.seen[st.art] = true end
                end
                b:ClearAllPoints()
                b:SetPoint("CENTER", view.page, "TOPLEFT", b.x, b.y)
                b:SetFrameLevel((K.Plain(view.page:GetFrameLevel()) or 1) + 7)
                b:Show()
            end
        end
    end
    return n
end

-- Questlog geaendert, Quest abgegeben: Punkte neu einfaerben (nur bei
-- offener Karte; ein Durchgang ueber hoechstens ein Dutzend Punkte).
local questEv = CreateFrame("Frame")
for _, e in ipairs({ "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "QUEST_ACCEPTED", "QUEST_REMOVED" }) do
    pcall(questEv.RegisterEvent, questEv, e)
end
questEv:SetScript("OnEvent", function()
    -- 1.1.28.0: auch die Questmarken an den Bossen und die Liste.
    if view and view:IsShown() then pcall(DM.PlacePins) end
end)

-- Eigene Lage auf der gezeigten Ebene: misst (ui/dungeonpos.lua) und setzt
-- den Pfeil. Ohne Lage kein Pfeil - nie ein geratener.
function DM.PosWanted()
    return DM.Active() and K.Get(KEY, "dungeonPos") ~= false
end

function DM.PlacePlayer()
    if not view then return false end
    local DPm = WeintCodex.UIDungeonPos
    local mark = view.me
    local MMm = WeintCodex.UIDungeonMM
    local onPlan = view.floor == 0 and MMm ~= nil
    -- 1.0.30.1 (Spieler: "von aussen geoeffnet blinkt an der Minikarte ein
    -- Pfeil"): die eigene Lage misst ueber Wegpunkte - nur in DIESER
    -- Instanz, nie wenn die Karte von aussen angesehen wird.
    local _, here = DM.Current()
    local inside = view:IsShown() and DPm and here == view.inst
        and (onPlan or DPm.Bounds(view.inst, view.floor) ~= nil)
    local asking = inside and DM.Asking()
    -- Knopf "Wo bin ich?": in der eigenen Instanz, wenn gerade nicht laufend
    -- gemessen wird, nie im Kampf.
    if view.ask then
        -- 1.1.0.11 (Wunsch): auch bei eingeschalteter Lage - dann misst ein
        -- Klick neu (alte Entfernungen verworfen) und holt den Pfeil in die Mitte.
        local halted = DPm and DPm.HaltText and DPm.HaltText()
        view.ask:SetShown(inside and not halted and not K.InCombat() and true or false)
        if view.ask.text then view.ask.text:SetText(asking and "Misst …" or "Wo bin ich?") end
    end
    if not asking and DPm then DPm.Release("ask") end
    local want = inside and (DM.PosWanted() or asking)
    if not want then
        if view.reload then view.reload:Hide() end
        if DPm then DPm.Release("map") DPm.Release("ask") end
        if mark then mark:Hide() end
        if view.posNote then view.posNote:Hide() end
        return false
    end
    local started = DPm.Hold(view.inst, DM.PosWanted() and "map" or "ask")
    -- Warum kein Punkt: eine Zeile unten links, nur wenn es einen Grund gibt.
    local why
    local halted = DPm.HaltText and DPm.HaltText()
    if view.reload then view.reload:SetShown(halted ~= nil and not K.InCombat()) end
    if halted then why = halted
    elseif not started then
        if DPm.QuestTracked() then why = "Eine Quest wird verfolgt – Verfolgung aus, um deine Lage zu sehen"
        elseif K.InCombat() then why = "Eigene Lage: nicht im Kampf"
        elseif not DPm.Available() then why = "Eigene Lage: das Spiel nennt hier keine Entfernungen" end
    end
    if why then
        view.posNote:SetText(why)
        view.posNote:Show()
    else
        view.posNote:Hide()
    end
    -- 1.0.16.7 (Wunsch: "per Klick auf einen Button, damit die Verfolgung
    -- aus ist"): nur auf Klick, nie im Kampf. Ausgeschaltet wird ueber
    -- ClearAllSuperTracked (wie beim Zurueckgeben der Messung) - eine
    -- Quest wird nie gesetzt (Regel 6.6.0.1).
    if view.untrack then
        view.untrack:SetShown((not started) and not halted and DPm.QuestTracked() and not K.InCombat() and true or false)
    end
    local px, py
    if onPlan then
        local x, y, z = DPm.Get(view.inst)
        if x then
            -- 1.1.0.11: nach "Wo bin ich?" folgt der Lageplan wieder deiner
            -- Ebene, auch wenn vorher eine andere gewaehlt war.
            if DM.follow then MMm.manual = false DM.follow = false end
            MMm.Follow(x, y, z)
            px, py = MMm.WorldToPage(x, y, MMm.cur and MMm.LevelAt(MMm.cur, x, y, z))
        end
    else
        local u, v = DPm.OnFloor(view.inst, view.floor)
        local w, h = K.Plain(view.page:GetWidth()), K.Plain(view.page:GetHeight())
        if u and type(w) == "number" and type(h) == "number" and w > 0 and h > 0 then px, py = u * w, -v * h end
    end
    if not px then
        if mark then mark:Hide() end
        return false
    end
    if not mark then
        mark = CreateFrame("Frame", nil, view.page)
        mark:SetSize(DM.POS_SIZE, DM.POS_SIZE)
        mark.tex = mark:CreateTexture(nil, "OVERLAY", nil, 7)
        mark.tex:SetAllPoints(mark)
        view.me = mark
    end
    mark:SetFrameLevel((K.Plain(view.page:GetFrameLevel()) or 1) + 20)
    local facing = _G.GetPlayerFacing and _G.GetPlayerFacing() or nil
    if K.IsSecret(facing) then facing = nil end
    facing = K.Plain(facing)
    -- 1.0.10.7: in Instanzen schweigt GetPlayerFacing - dann die Richtung
    -- aus der Bewegung; bis man einige Schritte gelaufen ist, der Punkt.
    if type(facing) ~= "number" then facing = DPm.Heading and DPm.Heading(view.inst) end
    -- Gestapelter Lageplan: die Ansicht ist gedreht, der Pfeil mit.
    if type(facing) == "number" and onPlan and MMm.stacked then facing = facing + MMm.ANGLE end
    if type(facing) == "number" then
        mark.tex:SetTexture("Interface\\Minimap\\MinimapArrow")
        mark.tex:SetVertexColor(1, 1, 1, 1)
        if mark.tex.SetRotation then mark.tex:SetRotation(facing) end
    else
        local a = C.accent or C.textBright
        mark.tex:SetTexture(K.MEDIA .. "disc_hd")
        mark.tex:SetVertexColor(a[1], a[2], a[3], 1)
        if mark.tex.SetRotation then mark.tex:SetRotation(0) end
    end
    mark:ClearAllPoints()
    mark:SetPoint("CENTER", view.page, "TOPLEFT", px, py)
    mark:Show()
    return true
end

-- "Wo bin ich?": DM.ASK_TIME Sekunden messen, nie im Kampf.
function DM.WhereAmI()
    if K.InCombat() then return false end
    DM.askUntil = AskNow() + DM.ASK_TIME
    -- Laeuft die Messung schon: frisch beginnen statt mit alten Werten.
    local DPm = WeintCodex.UIDungeonPos
    if DM.PosWanted() and DPm and DPm.Stop then DPm.Stop() end
    DM.follow = true
    pcall(DM.PlacePlayer)
    return true
end

-- Ebene i zeigen. false, wenn der Client ein Bild nicht kennt.
function DM.ShowFloor(i)
    local m, id = view.map, view.inst
    local n = #m.floors
    local MMm = WeintCodex.UIDungeonMM
    -- 1.0.11.0: mit Lageplan zaehlt Ebene 0 mit.
    local lo = (MMm and MMm.Has(id)) and 0 or 1
    i = ((i - lo) % (n - lo + 1)) + lo
    DM.floorOf[id] = i
    if view.floor ~= i then DM.bossOff = 0 end
    view.floor = i
    if i == 0 then
        for _, t in ipairs(view.tiles) do t:Hide() end
        -- Woher der Lageplan stammt, sagt der Tooltip seines Reiters im Kopf.
        view.credit:Hide()
        MMm.Show(view, id)
        Layout()
        return true
    end
    if MMm then MMm.Hide() end
    local f = m.floors[i]
    local list = f.files or f.tiles
    if f.place then
        -- 1.1.10.0: so viele Kacheln, wie die Ebene hat (Hyjal: bis 40).
        list = {}
        for k, p in ipairs(f.place) do list[k] = p[1] end
        for k = #view.tiles + 1, #list do view.tiles[k] = view.page:CreateTexture(nil, "ARTWORK") end
    end
    for k, t in ipairs(view.tiles) do
        if list[k] then
            local ok, res = pcall(t.SetTexture, t, list[k])
            if not ok or res == false then return false end
            t:Show()
        else
            t:Hide()
        end
    end
    -- Nennung des Zeichners (Bedingung seiner Erlaubnis) unter der Karte.
    view.credit:SetText(f.credit or "")
    view.credit:SetShown(f.credit and true or false)
    Layout()
    return true
end

local function Button(parent, text, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(28, 22)
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(b)
    local s = C.surface2 or C.surface1
    bg:SetColorTexture(s[1], s[2], s[3], 0.9)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(b)
    hl:SetColorTexture(1, 1, 1, 0.08)
    b.text = K.NewText(b, 12)
    b.text:SetPoint("CENTER")
    b.text:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
end

function DM.Untrack()
    if K.InCombat() then return false end
    local st = _G.C_SuperTrack
    if not (st and st.ClearAllSuperTracked) then return false end
    local DPm = WeintCodex.UIDungeonPos
    if DPm and DPm.Quiet then DPm.Quiet(st.ClearAllSuperTracked) else pcall(st.ClearAllSuperTracked) end
    if DM.PlacePlayer then pcall(DM.PlacePlayer) end
    return true
end

--------------------------------------------------
-- Questverfolgung in Dungeons (1.1.28.0)
--------------------------------------------------
-- Wunsch: "wenn man eine Dungeon betritt, die Questverfolgung deaktiviert.
-- Zwar hat man noch die Quests in der Liste auf der rechten Seite, aber
-- keine aktive Verfolgung. Waehlt man innerhalb einer Dungeon eine Quest
-- an, dann sollte eine Meldung kommen, dass die Standortermittlung ggf.
-- fehlerhaft ist. Das ist wichtig."
-- Warum: solange das Spiel eine Quest verfolgt, misst ui/dungeonpos.lua
-- nicht (sie kaeme nur mit SetSuperTrackedQuestID zurueck - verboten seit
-- 6.6.0.1), und der Pfeil des Spiels zeigt in Instanzen oft durch Waende.
--   * Beim Betreten eines Dungeons oder Schlachtzugs: ClearAllSuperTracked
--     ueber DP.Quiet - dasselbe wie der Knopf "Verfolgung aus". Nie im
--     Kampf (dann nach dem Kampf). Die Questliste bleibt, wie sie ist.
--   * Wird drinnen eine Quest angewaehlt: Meldung in der Mitte und im Chat,
--     einmal je Quest und Besuch. Die Wahl bleibt - der Spieler hat sie
--     getroffen. Kurz nach dem Betreten setzt das Spiel die alte Verfolgung
--     manchmal selbst wieder: das gilt nicht als Wahl, sie geht wieder aus.
--   * Beim Verlassen kommt nichts zurueck (dafuer braeuchte es eben
--     SetSuperTrackedQuestID); die Meldung sagt das.
-- Schalter "Questverfolgung im Dungeon aus" auf der Seite "Karte".
DM.ENTER_GRACE = 6      -- s nach dem Betreten: neue Verfolgung kam vom Spiel
DM.OWN_GRACE = 1        -- s nach eigenem Ausschalten: Ereignisse sind unsere

local track = { inside = false, inst = nil, since = 0, own = 0, warned = {}, pending = false }
DM.track = track

local function Now()
    local f = _G.GetTime
    local t = type(f) == "function" and K.Plain(f()) or nil
    return type(t) == "number" and t or 0
end
DM.Now = Now

-- In einem Dungeon oder Schlachtzug? (true/false), Instanznummer.
function DM.InDungeon()
    local f = _G.IsInInstance
    if type(f) ~= "function" then return false, nil end
    local ok, inside, kind = pcall(f)
    inside, kind = ok and K.Plain(inside), ok and K.Plain(kind)
    if not (inside == true and (kind == "party" or kind == "raid")) then return false, nil end
    local DPm = WeintCodex.UIDungeonPos
    local inst = DPm and DPm.HereInst and DPm.HereInst() or nil
    return true, inst
end

function DM.TrackedQuest()
    local st = _G.C_SuperTrack
    if not (st and st.GetSuperTrackedQuestID) then return nil end
    local ok, q = pcall(st.GetSuperTrackedQuestID)
    q = ok and K.Plain(q) or nil
    return (type(q) == "number" and q > 0) and q or nil
end

local function Say(head, text, color)
    local col = color or C.gold or C.textBright
    if _G.RaidNotice_AddMessage and _G.RaidWarningFrame then
        pcall(_G.RaidNotice_AddMessage, _G.RaidWarningFrame, head, { r = col[1], g = col[2], b = col[3] })
    end
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. text)
end
DM.Say = Say

-- Verfolgung beim Betreten ausschalten (nach dem Kampf, wenn noetig).
function DM.UntrackOnEnter()
    track.pending = false
    if not track.inside or K.Get(KEY, "dungeonUntrack") == false then return false end
    local q = DM.TrackedQuest()
    if not q then return false end
    if K.InCombat() then
        track.pending = true
        K.AfterCombat(DM.UntrackOnEnter)
        return false
    end
    track.own = Now()
    if not DM.Untrack() then return false end
    track.last = nil
    -- Die Meldung einmal je Besuch (das Spiel stellt beim Laden manchmal nach).
    if track.told then return true end
    track.told = true
    local title = QuestTitle(q)
    Say("Questverfolgung im Dungeon aus",
        "Questverfolgung im Dungeon ausgeschaltet" .. (title and (" („" .. title .. "“)") or "")
        .. ". Deine Quests bleiben in der Liste; welche hier etwas brauchen, zeigt die Karte (M). "
        .. "Nach dem Dungeon wählst du die Quest wieder selbst an.")
    return true
end

-- Ein Wechsel der Verfolgung: drinnen und eine Quest -> Hinweis.
function DM.OnSuperTrack()
    if not track.inside then return end
    local q = DM.TrackedQuest()
    if not q then track.last = nil return end
    if q == track.last then return end
    track.last = q
    local now = Now()
    if now - track.own < DM.OWN_GRACE then return end
    if now - track.since < DM.ENTER_GRACE and K.Get(KEY, "dungeonUntrack") ~= false then
        -- Das Spiel stellt beim Laden die alte Verfolgung wieder her.
        DM.UntrackOnEnter()
        return
    end
    if track.warned[q] then return end
    track.warned[q] = true
    local title = QuestTitle(q)
    Say("Questverfolgung im Dungeon – Standort ggf. fehlerhaft",
        "Du verfolgst im Dungeon " .. (title and ("„" .. title .. "“") or "eine Quest")
        .. ". Solange eine Quest verfolgt wird, kann WeintCodex deinen Standort auf der Dungeonkarte "
        .. "nicht ermitteln – und der Pfeil des Spiels zeigt in Instanzen oft durch Wände. "
        .. "„Verfolgung aus“ auf der Karte (M) schaltet sie wieder aus.",
        C.warningBright or C.gold)
end

-- Betreten/Verlassen: nur beim Wechsel handeln.
function DM.CheckInstance()
    local inside, inst = DM.InDungeon()
    if inside and (not track.inside or inst ~= track.inst) then
        track.inside, track.inst, track.since = true, inst, Now()
        track.warned, track.last, track.told = {}, DM.TrackedQuest(), false
        DM.UntrackOnEnter()
    elseif not inside and track.inside then
        track.inside, track.inst, track.last, track.pending = false, nil, nil, false
    end
end

local trackEv = CreateFrame("Frame")
DM.trackEvents = trackEv
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "SUPER_TRACKING_CHANGED" }) do
    pcall(trackEv.RegisterEvent, trackEv, e)
end
trackEv:SetScript("OnEvent", WeintCodex.Measured("Dungeonkarten", function(_, event)
    if event == "SUPER_TRACKING_CHANGED" then
        pcall(DM.OnSuperTrack)
    else
        pcall(DM.CheckInstance)
    end
end))

--------------------------------------------------
-- Liste "Deine Quests hier" (1.1.28.0)
--------------------------------------------------
-- Rechts unter den Bossen (bis 1.1.28.0 oben links ueber der Karte): jede
-- Quest aus deinem Log, die zu dieser Instanz gehoert, mit Stand, Zielen und
-- Ort. Klick: die Ebene des Orts und ein Aufleuchten an der Stelle.
-- Einklappbar (gilt fuer die Sitzung), laenger als der Platz: Mausrad.
DM.QROW_H = 32
DM.FLASH_TIME = 2.5
DM.qpanelOpen = true
DM.questOff = 0
-- Hoechstens so viele Zeilen: unter den Bossen bleibt Platz fuer sechs von ihnen.
function DM.QuestRoom()
    local h = view and view.sideH
    if type(h) ~= "number" then return 6 end
    return math.max(2, math.min(6, math.floor((h - 24 - 24 - 6 * (DM.ROW_H or 25)) / DM.QROW_H)))
end

local function QuestRow(panel, i)
    local r = panel.rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, panel)
    r:SetHeight(DM.QROW_H)
    r:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, -24 - (i - 1) * DM.QROW_H)
    r:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -6, -24 - (i - 1) * DM.QROW_H)
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(r)
    hl:SetColorTexture(1, 1, 1, 0.06)
    r.dot = r:CreateTexture(nil, "ARTWORK")
    r.dot:SetTexture(K.MEDIA .. "disc_hd")
    r.dot:SetSize(8, 8)
    r.dot:SetPoint("TOPLEFT", r, "TOPLEFT", 2, -5)
    r.title = K.NewText(r, 11)
    r.title:SetPoint("TOPLEFT", r, "TOPLEFT", 14, -2)
    r.title:SetPoint("RIGHT", r, "RIGHT", -2, 0)
    r.title:SetJustifyH("LEFT")
    if r.title.SetWordWrap then r.title:SetWordWrap(false) end
    r.where = K.NewText(r, 10)
    r.where:SetPoint("TOPLEFT", r.title, "BOTTOMLEFT", 0, -2)
    r.where:SetPoint("RIGHT", r, "RIGHT", -2, 0)
    r.where:SetJustifyH("LEFT")
    if r.where.SetWordWrap then r.where:SetWordWrap(false) end
    local m = C.textMuted or C.textNormal
    r.where:SetTextColor(m[1], m[2], m[3])
    r:SetScript("OnClick", function(self) DM.GoToQuest(self.quest) end)
    r:SetScript("OnEnter", function(self)
        local q = self.quest
        if not q then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(q.title, 1, 1, 1)
        local n, ok = C.textNormal, C.success or C.textNormal
        for i2, o in ipairs(DM.Objectives(q.id) or {}) do
            if i2 > 6 then break end
            local c = o[2] and ok or n
            GameTooltip:AddLine(o[1], c[1], c[2], c[3])
        end
        local mm = C.textMuted or C.textNormal
        GameTooltip:AddLine(DM.WhereText(q, view and view.map and #view.map.floors or 1), mm[1], mm[2], mm[3], true)
        if #q.places > 0 then
            for _, l in ipairs(DM.SourceLines(q.id)) do GameTooltip:AddLine(l, mm[1], mm[2], mm[3], true) end
        end
        if #q.places > 0 then GameTooltip:AddLine("Klick: auf der Karte zeigen", mm[1], mm[2], mm[3]) end
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    panel.rows[i] = r
    return r
end

function DM.FillQuestPanel()
    if not view or not view.qpanel then return 0 end
    local panel = view.qpanel
    local list = (K.Get(KEY, "dungeonQuests") ~= false and view.floor ~= nil) and DM.HereQuests(view.inst) or {}
    view.hereQuests = list
    if #list == 0 or (view.side and not DM.PanelOpen()) then panel:Hide() return 0 end
    panel.head:SetText(string.format("Deine Quests hier (%d)", #list))
    panel.toggle:SetText(DM.qpanelOpen and "–" or "+")
    local room = DM.QuestRoom()
    local shown = DM.qpanelOpen and math.min(#list, room) or 0
    DM.questOff = math.max(0, math.min(DM.questOff, #list - room))
    local off = DM.questOff
    local floors = view.map and #view.map.floors or 1
    local Q = (WeintCodex.DungeonPages or {}).QUEST_STATE or {}
    for i = 1, math.max(#panel.rows, shown) do
        local r = i <= shown and QuestRow(panel, i) or panel.rows[i]
        if r then
            local q = list[off + i]
            if i <= shown and q then
                r.quest = q
                local info = Q[q.state]
                local col = info and C[info.color] or C.textNormal
                r.dot:SetVertexColor(col[1], col[2], col[3], 1)
                r.title:SetText(q.title)
                local b = C.textBright or C.textNormal
                r.title:SetTextColor(b[1], b[2], b[3])
                r.where:SetText(DM.WhereText(q, floors))
                r:Show()
            else
                r.quest = nil
                r:Hide()
            end
        end
    end
    local more = #list - shown
    panel.more:SetText((DM.qpanelOpen and more > 0) and string.format("%d–%d von %d · Mausrad", off + 1, off + shown, #list) or "")
    panel.more:SetShown(DM.qpanelOpen and more > 0)
    panel:SetHeight(24 + shown * DM.QROW_H + ((DM.qpanelOpen and more > 0) and 16 or 0) + (shown > 0 and 4 or 0))
    panel:Show()
    return #list
end

-- Klick auf eine Quest der Liste: Ebene ihres ersten Orts, dort aufleuchten.
function DM.GoToQuest(q)
    if not (view and q and q.places and q.places[1]) then return false end
    local pl = q.places[1]
    for _, o in ipairs(q.places) do
        if not o.done then pl = o break end
    end
    if pl.floor and pl.floor > 0 and pl.floor ~= view.floor then DM.ShowFloor(pl.floor) end
    if view.floor ~= pl.floor then return false end
    local w, h = K.Plain(view.page:GetWidth()), K.Plain(view.page:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" then return false end
    return DM.FlashAt(pl.x * w, -pl.y * h)
end

-- An einer Stelle der Karte aufleuchten (Bildpunkte ab oben links).
function DM.FlashAt(x, y)
    local fl = view and view.flash
    if not fl then return false end
    fl:ClearAllPoints()
    fl:SetPoint("CENTER", view.page, "TOPLEFT", x, y)
    fl.left = DM.FLASH_TIME
    fl:Show()
    return true
end

-- Aufleuchten: waechst und verblasst, ohne neue Tabellen je Bild.
function DM.FlashStep(el)
    local fl = view and view.flash
    if not (fl and fl.left and fl.left > 0) then return end
    fl.left = fl.left - (el or 0)
    if fl.left <= 0 then fl.left = nil fl:Hide() return end
    local t = (DM.FLASH_TIME - fl.left) % 0.8 / 0.8
    local size = 26 + 40 * t
    fl:SetSize(size, size)
    fl:SetAlpha(0.9 * (1 - t))
end

local function Build(wm)
    local host = type(wm.ScrollContainer) == "table" and wm.ScrollContainer or wm
    local f = CreateFrame("Frame", "WeintCodexDungeonMap", host)
    f:SetAllPoints(host)
    f:SetFrameLevel(math.max((K.Plain(host:GetFrameLevel()) or 1) + 40, DM.LEVEL))
    f:EnableMouse(true)
    f:EnableMouseWheel(true)
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(f)
    local s0 = C.surface0 or C.surface1
    bg:SetColorTexture(s0[1], s0[2], s0[3], 1)

    f.port = CreateFrame("Frame", nil, f)
    f.port:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -DM.HEAD)
    f.port:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
    f.page = CreateFrame("Frame", nil, f.port)
    f.page:SetPoint("CENTER")
    f.tiles = {}
    for i = 1, 12 do f.tiles[i] = f.page:CreateTexture(nil, "ARTWORK") end

    f.posNote = K.NewText(f, 10)
    f.posNote:SetPoint("BOTTOMLEFT", f.port, "BOTTOMLEFT", 8, 4)
    local mt0 = C.textMuted or C.textNormal
    f.posNote:SetTextColor(mt0[1], mt0[2], mt0[3])
    f.posNote:Hide()
    f.untrack = Button(f, "Verfolgung aus", function() DM.Untrack() end)
    f.untrack:SetSize(110, 20)
    f.untrack:SetPoint("BOTTOMLEFT", f.posNote, "TOPLEFT", 0, 4)
    f.untrack:Hide()
    -- 1.1.0.9: ruht die eigene Lage (Karte verunreinigt), holt Neu laden sie
    -- zurueck - geschuetzter Knopf ueber WeintCodex.AttachReload.
    f.reload = Button(f, "Neu laden", function() end)
    f.reload:SetSize(110, 20)
    f.reload:SetPoint("BOTTOMLEFT", f.posNote, "TOPLEFT", 0, 4)
    if WeintCodex.AttachReload then WeintCodex.AttachReload(f.reload) end
    f.reload:Hide()
    -- 1.1.0.10: einmal messen auf Klick.
    f.ask = Button(f, "Wo bin ich?", function() DM.WhereAmI() end)
    f.ask:SetSize(110, 22)
    f.ask:SetPoint("BOTTOMRIGHT", f.port, "BOTTOMRIGHT", -8, 6)
    f.ask:Hide()

    -- 1.1.29.0: Kopf, Liste der Bosse, Bosskarte unten (ui/dungeonmappanel.lua).
    view = f
    DM.view = f
    DM.BuildPanel(f, Button)

    -- 1.1.28.0: "Deine Quests hier" und das Aufleuchten nach einem Klick;
    -- seit 1.1.29.0 unter der Liste der Bosse.
    local qp = CreateFrame("Frame", nil, f.side)
    qp:SetPoint("BOTTOMLEFT", f.side, "BOTTOMLEFT", 1, 0)
    qp:SetPoint("BOTTOMRIGHT", f.side, "BOTTOMRIGHT", 0, 0)
    qp:SetFrameLevel((K.Plain(f:GetFrameLevel()) or 1) + 22)
    qp:EnableMouse(true)
    qp:EnableMouseWheel(true)
    qp:SetScript("OnMouseWheel", function(_, delta)
        DM.questOff = DM.questOff - (delta or 0)
        DM.FillQuestPanel()
    end)
    local ql = qp:CreateTexture(nil, "BORDER")
    local lc = C.borderStrong or C.border
    ql:SetColorTexture(lc[1], lc[2], lc[3], 1)
    ql:SetPoint("TOPLEFT", qp, "TOPLEFT", 0, 0)
    ql:SetPoint("TOPRIGHT", qp, "TOPRIGHT", 0, 0)
    ql:SetHeight(1)
    local qbg = qp:CreateTexture(nil, "BACKGROUND")
    qbg:SetAllPoints(qp)
    local s1 = C.surface1 or s0
    qbg:SetColorTexture(s1[1], s1[2], s1[3], 1)
    qp.head = K.NewText(qp, 12)
    qp.head:SetPoint("TOPLEFT", qp, "TOPLEFT", 8, -6)
    local hb = C.textBright or C.textNormal
    qp.head:SetTextColor(hb[1], hb[2], hb[3])
    qp.toggle = Button(qp, "–", function()
        DM.qpanelOpen = not DM.qpanelOpen
        DM.FillPanels()
    end)
    qp.toggle:SetSize(20, 18)
    qp.toggle:SetPoint("TOPRIGHT", qp, "TOPRIGHT", -4, -3)
    qp.more = K.NewText(qp, 10)
    qp.more:SetPoint("BOTTOMLEFT", qp, "BOTTOMLEFT", 20, 4)
    qp.more:SetTextColor(mt0[1], mt0[2], mt0[3])
    qp.rows = {}
    qp:Hide()
    f.qpanel = qp
    f.flash = f.page:CreateTexture(nil, "OVERLAY", nil, 7)
    f.flash:SetTexture(K.MEDIA .. "disc_hd")
    local fb = C.blueBright or C.textBright
    f.flash:SetVertexColor(fb[1], fb[2], fb[3], 1)
    if f.flash.SetBlendMode then f.flash:SetBlendMode("ADD") end
    f.flash:Hide()

    f.credit = K.NewText(f, 10)
    f.credit:SetPoint("BOTTOM", f.port, "BOTTOM", 0, 3)
    local mt = C.textMuted or C.textNormal
    f.credit:SetTextColor(mt[1], mt[2], mt[3])
    f.credit:Hide()

    -- "Weltkarte": weg, bis die Karte neu geoeffnet wird.
    function DM.StepAside()
        hiddenFor = view.inst
        view:Hide()
    end

    -- 1.0.11.1: auf dem Lageplan zoomt das Mausrad (Ziehen verschiebt);
    -- die Ebene wechseln nur noch < und >.
    f:SetScript("OnMouseWheel", function(_, delta)
        local MMm = WeintCodex.UIDungeonMM
        if view.floor == 0 and MMm then
            MMm.Wheel(view, delta)
            if DM.PlacePins then DM.PlacePins() end
            pcall(DM.PlacePlayer)
        else
            DM.ShowFloor(view.floor + (delta > 0 and -1 or 1))
        end
    end)
    f:SetScript("OnMouseDown", function(_, btn)
        local MMm = WeintCodex.UIDungeonMM
        if btn == "LeftButton" and view.floor == 0 and MMm then MMm.DragStart(view) end
    end)
    f:SetScript("OnMouseUp", function()
        local MMm = WeintCodex.UIDungeonMM
        if MMm then MMm.DragStop() end
    end)
    f:SetScript("OnSizeChanged", Layout)
    f:SetScript("OnShow", Layout)
    -- Eigene Lage: im Takt, nur solange die Karte offen ist.
    local acc = 0
    f:SetScript("OnUpdate", function(_, el)
        local MMm = WeintCodex.UIDungeonMM
        if MMm and MMm.dragX then MMm.DragStep(view) end
        if f.flash.left then DM.FlashStep(el) end
        acc = acc + (el or 0)
        if acc < DM.POS_TICK then return end
        acc = 0
        pcall(DM.PlacePlayer)
    end)
    f:SetScript("OnHide", function()
        local DPm = WeintCodex.UIDungeonPos
        if DPm then DPm.Release("map") DPm.Release("ask") end
        DM.askUntil = 0
        f.flash.left = nil
        f.flash:Hide()
        if f.me then f.me:Hide() end
        local MMm = WeintCodex.UIDungeonMM
        if MMm then MMm.DragStop() end
    end)
    f:Hide()
    return f
end

-- Beim Oeffnen der Weltkarte: zeigen oder nicht.
function DM.Refresh()
    local wm = _G.WorldMapFrame
    if type(wm) ~= "table" then return false end
    local m, id = nil, nil
    if DM.forced and Data() and Data().MAPS[DM.forced] then
        m, id = Data().MAPS[DM.forced], DM.forced
    elseif DM.Active() and not DM.GameHasMap() then m, id = DM.Current() end
    if not m or hiddenFor == id then
        if view then view:Hide() end
        return false
    end
    view = view or Build(wm)
    DM.view = view
    view.map, view.inst = m, id
    local gok, gid = pcall(wm.GetMapID, wm)
    view.gameMap = gok and K.Plain(gid) or nil
    view:Show()
    local MMm = WeintCodex.UIDungeonMM
    -- 1.1.29.0: zuerst die gezeichnete Karte mit den Bossen, nicht mehr der
    -- zusammengesetzte Lageplan; wer den Lageplan waehlt, bekommt ihn wieder.
    local plan = MMm and MMm.Has(id) and (K.Get(KEY, "dungeonPlan") == true or #m.floors == 0)
    -- 1.1.30.0 (Spieler in Stratholme: "aber ich bin gerade im
    -- Dienstboteneingang"): zuerst die Ebene, auf der du stehst.
    local DF = WeintCodex.UIDungeonFloor
    local mine = DF and DF.Take(id, plan)
    if not DM.ShowFloor(mine or DM.floorOf[id] or (plan and 0 or 1)) then
        view:Hide()
        DM.missing = id
        return false
    end
    return true
end

function DM.Hook()
    local wm = _G.WorldMapFrame
    if DM._hooked or type(wm) ~= "table" or not wm.HookScript then return end
    DM._hooked = true
    wm:HookScript("OnShow", function() pcall(DM.Refresh) end)
    wm:HookScript("OnHide", function()
        hiddenFor = nil
        DM.forced = nil
        local DF = WeintCodex.UIDungeonFloor
        if DF then DF.Closed() end
    end)
    -- 1.0.11.4 (Spieler: "Quest anklicken in der Instanz - kein Text"): eine
    -- Quest aus der Questliste, dem Questlog an der Karte oder der Zielliste
    -- oeffnet ihre Beschreibung und stellt die Karte auf ihr Gebiet. Die
    -- Dungeonkarte lag darueber (Rahmenebene 9300). Wechselt die Karte des
    -- Spiels oder oeffnet sich eine Questbeschreibung, tritt sie zurueck wie
    -- mit "Weltkarte" - bis die Karte wieder geschlossen wird.
    local function StepBack()
        if view and view:IsShown() then
            hiddenFor = view.inst
            view:Hide()
        end
    end
    DM.StepBack = StepBack
    if _G.hooksecurefunc then
        if type(wm.OnMapChanged) == "function" then
            pcall(_G.hooksecurefunc, wm, "OnMapChanged", function(self)
                if not (view and view:IsShown()) then return end
                local ok, id = pcall(self.GetMapID, self)
                id = ok and K.Plain(id) or nil
                if view.gameMap and id and id ~= view.gameMap then StepBack() end
            end)
        end
        for _, fn in ipairs({ "QuestMapFrame_ShowQuestDetails", "QuestMapFrame_OpenToQuestDetails", "QuestLogPopupDetailFrame_Show" }) do
            if type(_G[fn]) == "function" then pcall(_G.hooksecurefunc, fn, StepBack) end
        end
        local qm = _G.QuestMapFrame
        local det = type(qm) == "table" and qm.DetailsFrame
        if type(det) == "table" and det.HookScript then det:HookScript("OnShow", StepBack) end
    end
end

local ev = CreateFrame("Frame")
DM.events = ev
for _, e in ipairs({ "PLAYER_LOGIN", "ADDON_LOADED", "PLAYER_ENTERING_WORLD" }) do pcall(ev.RegisterEvent, ev, e) end
ev:SetScript("OnEvent", WeintCodex.Measured("Dungeonkarten", function(_, event)
    DM.Hook()
    if event == "PLAYER_ENTERING_WORLD" then
        hiddenFor = nil
        local wm = _G.WorldMapFrame
        if type(wm) == "table" and wm.IsShown and wm:IsShown() then pcall(DM.Refresh) end
    end
end))

-- Zeile auf der Seite "Karte" im Komfort (ui/mapentrances.lua ruft sie).
function DM.BuildRows(B)
    -- 1.0.10.11: hoechstens 15 sichtbare Einstellungen je Seite - Groesse der
    -- Bosspunkte und eigene Lage unter "Feineinstellungen".
    B:Row({ type = "toggle", label = "Dungeonkarten", key = "dungeonMaps",
            description = "In Dungeons und Schlachtzügen zeigt die Weltkarte (M) die Karte der Instanz, mit Ebenen. Klassische Instanzen: Bilder aus dem Spiel. Neue Dungeons: Zeichnungen von Santiago Reyes (Atlas de Azeroth: Forever)." },
          -- 1.1.28.0 (Wunsch): im Dungeon keine aktive Questverfolgung.
          { type = "toggle", label = "Questverfolgung im Dungeon aus", key = "dungeonUntrack",
            description = "Beim Betreten eines Dungeons oder Schlachtzugs schaltet WeintCodex die Questverfolgung aus – die Quests bleiben in der Liste. Wählst du drinnen eine Quest an, kommt ein Hinweis: dann ist die eigene Lage auf der Dungeonkarte ggf. fehlerhaft. Nach dem Dungeon wählst du die Quest wieder selbst an." })
    B:Advanced()
    -- 1.0.10.10 (Wunsch): die Weltkarte ziehen wie andere Fenster (ui/movewindows.lua);
    -- seit 1.1.28.0 unter "Erweitert" (Platz fuer die Questverfolgung, hoechstens 15 sichtbar).
    B:Row({ type = "toggle", label = "Weltkarte verschiebbar", key = "mapMovable",
            description = "Die Weltkarte lässt sich an der Kopfzeile ziehen wie die anderen Fenster; Umschalt + Rechtsklick setzt sie zurück. Achtung: Das Spiel mag es nicht, wenn ein Addon die Karte versetzt – im Kampf kann es zu Fehlermeldungen kommen („Blockiert …“). Dann wieder ausschalten." })
    B:Row({ type = "slider", label = "Bosse auf der Karte", key = "dungeonPinSize", min = 0, max = 150, step = 10,
            format = function(v) return v == 0 and "aus" or string.format("%d %%", v) end,
            description = "Größe der Bosspunkte auf der Dungeonkarte. Rechtsklick auf einen Boss öffnet ihn im Codex." },
          { type = "toggle", label = "Eigene Lage auf der Dungeonkarte", key = "dungeonPos",
            description = "Zeigt in klassischen Instanzen, wo du stehst – solange die Karte offen ist, kein Kampf läuft und keine Quest verfolgt wird. Dafür verfolgt das Spiel kurz Flugmeister; eine Kartenmarke kommt beim Schließen zurück. Merkt WeintCodex, dass das Spiel die Karte trotzdem als verändert markiert, ruht die Lage bis zum Neuladen – die Karte wird im Kampf nie gesperrt. Der Knopf „Wo bin ich?“ auf der Karte misst auf Klick neu – auch, wenn die Lage aus ist (dann 10 Sekunden lang)." })
    -- 1.0.12.2: Wege und NPCs auf dem Lageplan (ui/dungeonmm.lua).
    B:Row({ type = "toggle", label = "Wege auf dem Lageplan", key = "dungeonRoutes",
            description = "Linien durch den Dungeon von Boss zu Boss, hell der Hauptweg, blass Nebenwege. Bei den neuen Dungeons nur ungefähr." },
          { type = "toggle", label = "Questgeber und Seltene auf dem Lageplan", key = "dungeonNpcs",
            description = "Goldene Punkte für Questgeber und Gegenstände, die Quests beginnen oder beenden, rote für seltene Gegner. Maus darauf: welche Quests." })
    -- 1.1.19.0: Quests auf den Ebenen der Dungeonkarte.
    B:Row({ type = "toggle", label = "Quests auf der Dungeonkarte", key = "dungeonQuests",
            description = "Wo in der Instanz eine Quest beginnt, abgegeben wird oder wo du etwas tun musst. Gelbes ! = neue Quest, gelbes ? = abgeben, blauer Punkt = hier etwas tun, grau = noch nicht fertig oder Stufe zu niedrig. Bosse, die eine Quest aus deinem Log brauchen, tragen einen blauen Ring mit Marke; oben links listet die Karte deine Quests dieses Dungeons – Klick zeigt den Ort. Den Stand sagt das Spiel; die Lage ist von Spielern gesammelt." })
    if B.EndAdvanced then B:EndAdvanced() end
end

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(DM.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
end

-- Groesse der Bosspunkte geaendert: sofort neu setzen.
K.Listen(function(kind, moduleKey)
    if kind == "setting" and moduleKey == KEY and view and view:IsShown() then pcall(DM.PlacePins) end
end)
