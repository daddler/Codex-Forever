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
DM.HEAD = 30
-- 1.1.0.9: Fehlerbericht aus dem Tempel (Jaeger, 1.1.0.8): 1587 stille
-- Umstellungen der Zielverfolgung, danach "mapID" der Weltkarte von
-- WeintCodex verunreinigt und beim Oeffnen im Kampf blockiert. Abhilfe:
-- K.QuietMap schaltet alle Hoerer stumm, ui/dungeonpos.lua haelt an, sobald
-- die Karte trotzdem verunreinigt wird (DP.halted, Hinweis auf der Karte).
DM.DEFAULTS = { dungeonMaps = true, dungeonPinSize = 100, dungeonPos = true, mapMovable = false, dungeonRoutes = true, dungeonNpcs = true }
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
function DM.ShowInstance(inst)
    if not DM.HasInstance(inst) or K.InCombat() then return false end
    DM.forced = inst
    hiddenFor = nil
    local wm = _G.WorldMapFrame
    if type(wm) == "table" and wm.IsShown and wm:IsShown() then
        return DM.Refresh()
    end
    -- Nur der Umschalter des Spiels (wie die Taste M) - nie ShowUIPanel auf
    -- die Weltkarte, die Pruefung haelt das fest.
    if type(_G.ToggleWorldMap) ~= "function" then DM.forced = nil return false end
    pcall(_G.ToggleWorldMap)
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

local function Pin(i)
    local b = DM.pinList[i]
    if b then return b end
    b = CreateFrame("Button", nil, view.page)
    b:RegisterForClicks("RightButtonUp", "LeftButtonUp")
    local gold = (WeintCodex.GameColors or {}).frameAccent or { 0.76, 0.64, 0.44, 1 }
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
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.label or "?", 1, 1, 1)
        if self.origin then GameTooltip:AddLine(self.origin, 0.6, 0.6, 0.65) end
        GameTooltip:AddLine("Rechtsklick: im Codex öffnen", 0.7, 0.7, 0.75)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function(self, button)
        if button == "RightButton" then DM.OpenBoss(self.dungeon, self.boss) end
    end)
    DM.pinList[i] = b
    return b
end

-- Bosspunkte der gezeigten Ebene setzen (Bilder des Clients und Zeichnungen).
function DM.PlacePins()
    if not view then return 0 end
    for _, b in ipairs(DM.pinList) do b:Hide() end
    local fl = view.map and view.floor and view.map.floors[view.floor]
    local scale = PinSize()
    if not fl or scale <= 0 then return 0 end
    local w, h = K.Plain(view.page:GetWidth()), K.Plain(view.page:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return 0 end
    local n = 0
    for _, p in ipairs(DM.Pins(view.inst, view.floor)) do
        local boss = DM.Boss(p[1], p[2])
        if boss then
            n = n + 1
            local b = Pin(n)
            -- 1.0.8.23: mit eigenem Bild (nur wo es eins gibt, rund).
            local art = WeintCodex.Art and WeintCodex.Art.Boss(p[1], p[2])
            local size = math.floor((art and DM.PIN_ART or DM.PIN) * scale + 0.5)
            b:SetSize(size, size)
            if art then
                -- art.file ist relativ zu media/ (data/artwork.lua) - voller Pfad
                -- mit Backslashes wie in core/ui.lua. 1.0.8.24 fehlte der Ordner:
                -- das Spiel fand die Datei nie, der Punkt blieb leer.
                local path = DM.ART_ROOT .. string.gsub(art.file .. "_pin", "/", "\\")
                local ok = b.art:SetTexture(path)
                b.art:Show()
                b.artFile = path
                -- Scheibe dahinter ausblenden: das Bild deckt sie ganz.
                b.disc:SetShown(ok == false)
            else
                b.art:Hide()
                b.disc:Show()
                b.artFile = false
            end
            b.hasArt = art and true or false
            b.num:ClearAllPoints()
            if art then
                b.num:SetPoint("CENTER", b.badge, "CENTER", 0, 0)
            else
                b.num:SetPoint("CENTER", b, "CENTER", 0, 0)
            end
            b:ClearAllPoints()
            local rough = false
            if view.floor == 0 then
                local wx, wy, r = DM.PinWorld(view.inst, p)
                b.x, b.y = WeintCodex.UIDungeonMM.WorldToPage(wx, wy)
                rough = r == true
            else
                b.x, b.y = p[4] * w, -p[5] * h
            end
            if b.x then b:SetPoint("CENTER", view.page, "TOPLEFT", b.x, b.y) end
            b.dungeon, b.boss, b.label = p[1], p[2], boss.name
            -- 1.0.8.21: Herkunft der Lage (Spieltabelle aus Classic oder von Spielern gesammelt).
            b.origin = (p[6] == "n") and "Lage von Spielern gesammelt" or "Lage aus Classic"
            if rough then b.origin = b.origin .. " · auf dem Lageplan nur ungefähr" end
            b.num:SetText(boss.order and tostring(boss.order) or "")
            b.num:SetShown(scale >= 0.7)
            b.badge:SetShown(art and boss.order ~= nil and scale >= 0.7 or false)
            b:SetFrameLevel((K.Plain(view.page:GetFrameLevel()) or 1) + 5)
            b:SetShown(b.x ~= nil)
        end
    end
    -- 1.1.0.6: Statuen und andere Reihenfolgen (data/dungeonmarks.lua), nur
    -- auf der Ebene selbst; Lage nach Himmelsrichtung, nicht gemessen.
    local marks = WeintCodex.DungeonMarks
    for _, m in ipairs(view.floor ~= 0 and type(marks) == "table" and marks[view.inst] or {}) do
        if m[3] == view.floor then
            n = n + 1
            local b = Pin(n)
            local size = math.floor(DM.PIN * 0.8 * scale + 0.5)
            b:SetSize(size, size)
            b.art:Hide()
            b.disc:Show()
            b.artFile, b.hasArt = false, false
            b.badge:Hide()
            b.num:ClearAllPoints()
            b.num:SetPoint("CENTER", b, "CENTER", 0, 0)
            b.num:SetText(tostring(m[6]))
            b.num:SetShown(true)
            b.x, b.y = m[4] * w, -m[5] * h
            b:ClearAllPoints()
            b:SetPoint("CENTER", view.page, "TOPLEFT", b.x, b.y)
            b.dungeon, b.boss, b.label = m[1], m[2], m[7]
            b.origin = "Reihenfolge von Spielern gesammelt · Lage nur ungefähr"
            b:SetFrameLevel((K.Plain(view.page:GetFrameLevel()) or 1) + 6)
            b:Show()
        end
    end
    return n
end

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
    view.floor = i
    if i == 0 then
        for _, t in ipairs(view.tiles) do t:Hide() end
        view.credit:SetText("Lageplan aus den Kartenbildern des Spiels")
        view.credit:Show()
        view.title:SetText((m.name or "Dungeon") .. " – Lageplan")
        view.prev:SetShown(n > 0)
        view.next:SetShown(n > 0)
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
    view.title:SetText((f.name or m.name or "Dungeon") .. (n > 1 and ("   " .. i .. " / " .. n) or ""))
    view.prev:SetShown(n > 1)
    view.next:SetShown(n > 1)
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
    f.posNote:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 8, 4)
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
    f.ask:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -8, 6)
    f.ask:Hide()

    f.credit = K.NewText(f, 10)
    f.credit:SetPoint("BOTTOM", f, "BOTTOM", 0, 4)
    local mt = C.textMuted or C.textNormal
    f.credit:SetTextColor(mt[1], mt[2], mt[3])
    f.credit:Hide()

    f.title = K.NewText(f, 13)
    f.title:SetPoint("TOP", f, "TOP", 0, -8)
    local t = C.textBright or C.textNormal
    f.title:SetTextColor(t[1], t[2], t[3])
    f.prev = Button(f, "<", function() DM.ShowFloor(view.floor - 1) end)
    f.prev:SetPoint("RIGHT", f.title, "LEFT", -12, 0)
    f.next = Button(f, ">", function() DM.ShowFloor(view.floor + 1) end)
    f.next:SetPoint("LEFT", f.title, "RIGHT", 12, 0)
    f.world = Button(f, "Weltkarte", function() hiddenFor = view.inst f:Hide() end)
    f.world:SetSize(84, 22)
    f.world:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -4)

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
        acc = acc + (el or 0)
        if acc < DM.POS_TICK then return end
        acc = 0
        pcall(DM.PlacePlayer)
    end)
    f:SetScript("OnHide", function()
        local DPm = WeintCodex.UIDungeonPos
        if DPm then DPm.Release("map") DPm.Release("ask") end
        DM.askUntil = 0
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
    if not DM.ShowFloor(DM.floorOf[id] or ((MMm and MMm.Has(id)) and 0 or 1)) then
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
    wm:HookScript("OnHide", function() hiddenFor = nil DM.forced = nil end)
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
          -- 1.0.10.10 (Wunsch): die Weltkarte ziehen wie andere Fenster (ui/movewindows.lua).
          { type = "toggle", label = "Weltkarte verschiebbar", key = "mapMovable",
            description = "Die Weltkarte lässt sich an der Kopfzeile ziehen wie die anderen Fenster; Umschalt + Rechtsklick setzt sie zurück. Achtung: Das Spiel mag es nicht, wenn ein Addon die Karte versetzt – im Kampf kann es zu Fehlermeldungen kommen („Blockiert …“). Dann wieder ausschalten." })
    B:Advanced()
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
