--------------------------------------------------
-- WeintCodex :: Questgeber auf der Weltkarte
--------------------------------------------------
-- Seit 6.5.1.0: ein Klick im Dungeonkompendium oeffnet die Weltkarte
-- auf der Zone des Questgebers und setzt dort eine Marke.
--
-- EIGENE MARKE, KEIN WEGPUNKT DES SPIELS. C_Map.SetUserWaypoint gibt es
-- im Beta-Client, laut Beta-Berichten setzt es aber nicht verlaesslich
-- einen Punkt. Die Marke ist deshalb ein eigener Rahmen auf der Flaeche
-- der Weltkarte (GetCanvas), dessen Lage wir selbst rechnen: Flaeche und
-- Marke haengen am Zoom, die Marke gleicht ihn aus und bleibt gleich gross.
-- Wir schreiben nichts in Rahmen des Spiels (Taint); die Marke und ihr
-- Taktgeber sind eigene Rahmen, ihr Zustand steht hier.
--
-- Die Marke zeigt nur auf der Karte, fuer die sie gesetzt ist. Wechselt
-- der Spieler die Zone, verschwindet sie und kommt beim Zurueckwechseln
-- wieder. Rechtsklick auf die Marke entfernt sie.
--
-- ZURUECK ZUM CODEX (6.5.1.2, Beta-Test: "die Karte bleibt hinter dem
-- WeintCodex"): der Codex geht zu, sobald die Karte offen ist; oben auf
-- der Karte steht eine Leiste, deren Knopf den Codex auf derselben Seite
-- wieder oeffnet - UEBER der Karte, die offen bleibt (seit 6.6.0.1; sie
-- selbst zu schliessen hiesse, sie zu beruehren, siehe OpenMap). Die
-- Leiste zeigt sich nur, wenn die Karte aus dem Codex geoeffnet wurde.
--
-- DIE WELTKARTE GEHOERT DEM SPIEL (6.6.0.1). WeintCodex stellt ihre Zone
-- nicht ein und schliesst sie nicht: was ein Addon dort schreibt, lesen
-- Blizzards Questmarken spaeter, und im Kampf blockiert das Spiel dann
-- SetPassThroughButtons. load_test.lua sucht nach solchen Aufrufen.
--
-- Die Lagen stehen in data/dungeon_journal.lua (J.PLACES) und sind
-- `community` - die Marke sagt das im Tooltip.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.QuestMap = {}

local QM = WeintCodex.QuestMap
local C  = WeintCodex.Colors

local target      -- { map, x, y, who, item, quest }
local pin, driver, back
local fromCodex = false

local function Say(text)
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. text)
end

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end

local function Canvas()
    local wm = _G.WorldMapFrame
    if type(wm) ~= "table" then return nil end
    if type(wm.GetCanvas) == "function" then
        local ok, c = pcall(wm.GetCanvas, wm)
        if ok and type(c) == "table" then return c end
    end
    local sc = wm.ScrollContainer
    if type(sc) == "table" then return sc.Child or sc end
    return nil
end

-- Auch fuer die Instanzeingaenge (ui/mapentrances.lua, 6.20.0.0).
QM.Canvas = Canvas

-- Name der Zone, wie der Client ihn nennt (deutsch auf deutschem Client).
function QM.MapName(mapID)
    local cm = _G.C_Map
    if cm and cm.GetMapInfo then
        local ok, info = pcall(cm.GetMapInfo, mapID)
        if ok and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then
            return info.name
        end
    end
    return nil
end

local function CurrentMap()
    local wm = _G.WorldMapFrame
    if type(wm) ~= "table" or type(wm.GetMapID) ~= "function" then return nil end
    local ok, id = pcall(wm.GetMapID, wm)
    id = ok and Plain(id) or nil
    return type(id) == "number" and id or nil
end

QM.CurrentMap = CurrentMap

-- DIE MARKE (6.6.0.1, Beta-Test: "sieht anfaengermaessig aus"): eine
-- Stecknadel aus eigenen Grafiken (media/ui/pin, dot, halo - gezeichnet,
-- kein Spielmaterial) statt einer gedrehten Raute: dunkler Rand, Akzent,
-- heller Kern, darunter ein pulsierender Schein, der sie auf Pergament
-- und Gelaende findbar macht. Der Name steht auf einem dunklen Schild
-- rechts vom Kopf statt als Schrift mit Schatten auf der Karte.
local UI = "Interface\\AddOns\\WeintCodex\\media\\ui\\"
local PIN_W, PIN_H = 30, 40

local function BuildPin(canvas)
    pin = CreateFrame("Button", "WeintCodexQuestMapPin", canvas)
    pin:SetSize(PIN_W, PIN_H)
    pin:EnableMouse(true)
    if pin.RegisterForClicks then pin:RegisterForClicks("LeftButtonUp", "RightButtonUp") end

    -- Schein unter der Spitze, pulsierend.
    local halo = pin:CreateTexture(nil, "BACKGROUND")
    halo:SetTexture(UI .. "halo")
    halo:SetSize(46, 46)
    halo:SetPoint("CENTER", pin, "BOTTOM", 0, 2)
    halo:SetVertexColor(C.accentBright[1], C.accentBright[2], C.accentBright[3], 0.9)
    if halo.SetBlendMode then halo:SetBlendMode("ADD") end
    pin.halo = halo
    local ag = pin.CreateAnimationGroup and pin:CreateAnimationGroup()
    if ag and ag.CreateAnimation then
        local a1 = ag:CreateAnimation("Alpha")
        if a1 then
            a1:SetTarget(halo)
            a1:SetFromAlpha(0.9) a1:SetToAlpha(0.15)
            a1:SetDuration(0.9) a1:SetSmoothing("IN_OUT")
        end
        local a2 = ag:CreateAnimation("Scale")
        if a2 then
            a2:SetTarget(halo)
            if a2.SetScaleFrom then a2:SetScaleFrom(0.55, 0.55) a2:SetScaleTo(1.15, 1.15) end
            a2:SetDuration(0.9) a2:SetSmoothing("IN_OUT")
        end
        ag:SetLooping("BOUNCE")
        pin.pulse = ag
    end

    -- 6.61.11.0 (Beta-Test: "der selbstgemachte Pin muss schoener sein"):
    -- statt der Tropfenform eine runde Marke wie die der Questhilfe -
    -- dunkler Rand, Ring im Akzent, dunkler Grund, helles Zeichen -, darunter
    -- eine kleine Spitze, die auf die Stelle zeigt. Ein Tor fuer Eingaenge,
    -- sonst ein Punkt.
    local HEAD = 26
    local spike = pin:CreateTexture(nil, "ARTWORK", nil, 0)
    spike:SetTexture(UI .. "diamond")
    spike:SetSize(12, 12)
    spike:SetPoint("CENTER", pin, "BOTTOM", 0, 8)
    spike:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 1)
    pin.spike = spike
    local rim = pin:CreateTexture(nil, "ARTWORK", nil, 1)
    rim:SetTexture(UI .. "disc")
    rim:SetSize(HEAD + 4, HEAD + 4)
    rim:SetPoint("CENTER", pin, "TOP", 0, -HEAD / 2 - 1)
    rim:SetVertexColor(C.bgPanel[1], C.bgPanel[2], C.bgPanel[3], 1)
    local ring = pin:CreateTexture(nil, "ARTWORK", nil, 2)
    ring:SetTexture(UI .. "disc")
    ring:SetSize(HEAD, HEAD)
    ring:SetPoint("CENTER", rim, "CENTER")
    ring:SetVertexColor(C.accentBright[1], C.accentBright[2], C.accentBright[3], 1)
    local well = pin:CreateTexture(nil, "ARTWORK", nil, 3)
    well:SetTexture(UI .. "disc")
    well:SetSize(HEAD - 6, HEAD - 6)
    well:SetPoint("CENTER", rim, "CENTER")
    well:SetVertexColor(C.bgCard[1], C.bgCard[2], C.bgCard[3], 1)
    local core = pin:CreateTexture(nil, "ARTWORK", nil, 4)
    core:SetSize(14, 14)
    core:SetPoint("CENTER", rim, "CENTER")
    core:SetVertexColor(C.textBright[1], C.textBright[2], C.textBright[3], 1)
    pin.core = core
    pin.head = rim

    -- Namensschild rechts vom Kopf.
    local tag = CreateFrame("Frame", nil, pin)
    tag:SetHeight(20)
    tag:SetPoint("LEFT", pin.head, "RIGHT", 4, 0)
    local tbg = tag:CreateTexture(nil, "BACKGROUND")
    tbg:SetAllPoints(tag)
    tbg:SetColorTexture(C.bgPanel[1], C.bgPanel[2], C.bgPanel[3], 0.92)
    WeintCodex.DrawSlimBorder(tag, "borderStrong", 1, 1)
    local bar = tag:CreateTexture(nil, "ARTWORK")
    bar:SetWidth(2)
    bar:SetPoint("TOPLEFT", tag, "TOPLEFT", 0, 0)
    bar:SetPoint("BOTTOMLEFT", tag, "BOTTOMLEFT", 0, 0)
    bar:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1)
    pin.label = WeintCodex.Label(tag, "", { size = 11, color = "textBright",
        font = WeintCodex.Fonts and WeintCodex.Fonts.sansSemi })
    pin.label:SetPoint("LEFT", tag, "LEFT", 9, 0)
    pin.tag = tag

    -- 6.61.11.0 (Wunsch: "den Ping direkt fuer den Questpfeil nutzen"):
    -- Linksklick schickt den Questpfeil hierhin.
    pin:SetScript("OnClick", function(_, button)
        if button == "RightButton" then QM.Clear() return end
        if QM.Guide() then Say("Questpfeil zeigt jetzt auf: " .. (target and target.who or "die Marke") .. ".") end
    end)
    pin:SetScript("OnEnter", function(self)
        local gt = _G.GameTooltip
        if not (gt and target) then return end
        gt:SetOwner(self, "ANCHOR_RIGHT")
        gt:SetText(target.who, C.textBright[1], C.textBright[2], C.textBright[3])
        local what = target.line or (target.quest and ((target.item and "Fundort für: " or "Beginnt: ") .. target.quest))
        if what then
            gt:AddLine(what, C.textNormal[1], C.textNormal[2], C.textNormal[3], true)
        end
        gt:AddLine("Lage von Spielern gesammelt.", C.textMuted[1], C.textMuted[2], C.textMuted[3], true)
        gt:AddLine("Klick: Questpfeil hierhin · Rechtsklick: Marke entfernen", C.textMuted[1], C.textMuted[2], C.textMuted[3], true)
        gt:Show()
    end)
    pin:SetScript("OnLeave", function()
        if _G.GameTooltip then _G.GameTooltip:Hide() end
    end)
    pin:SetScript("OnShow", function(self) if self.pulse then self.pulse:Play() end end)
    pin:SetScript("OnHide", function(self) if self.pulse then self.pulse:Stop() end end)
    pin:Hide()
end

-- Questpfeil zur Marke (6.61.11.0). Erledigt, wenn man dort ist: in einer
-- Instanz (Eingang) oder auf der Karte naeher als QM.ARRIVE.
QM.ARRIVE = 0.004
function QM.Guide()
    local QA = WeintCodex.UIQuestArrow
    local t = target
    if not (t and QA and QA.SetCustom) then return false end
    QA.SetCustom({ map = t.map, x = t.x, y = t.y, title = t.who,
        done = function()
            if t.gate and _G.IsInInstance and _G.IsInInstance() then return true end
            local cm = _G.C_Map
            if not (cm and cm.GetBestMapForUnit and cm.GetPlayerMapPosition) then return false end
            local m = Plain(cm.GetBestMapForUnit("player"))
            if m ~= t.map then return false end
            local pos = cm.GetPlayerMapPosition(m, "player")
            if not pos then return false end
            local x, y = Plain(pos.x), Plain(pos.y)
            if type(x) ~= "number" or type(y) ~= "number" then return false end
            return (x - t.x) ^ 2 + (y - t.y) ^ 2 < QM.ARRIVE ^ 2
        end })
    return true
end

-- Marke an ihre Stelle. Die Flaeche der Karte ist beim Zoomen skaliert;
-- die Marke nimmt den Kehrwert, damit sie gleich gross bleibt, und
-- rechnet ihren Abstand in ihre eigene Skala um.
function QM.Place()
    local wm = _G.WorldMapFrame
    if not target or type(wm) ~= "table" or not (wm.IsShown and wm:IsShown()) then
        if pin then pin:Hide() end
        return false
    end
    if CurrentMap() ~= target.map then
        if pin then pin:Hide() end
        return false
    end
    local canvas = Canvas()
    if not canvas then return false end
    if not pin then BuildPin(canvas) end
    if pin:GetParent() ~= canvas then pin:SetParent(canvas) end
    local w, h = Plain(canvas:GetWidth()), Plain(canvas:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 1 or h <= 1 then return false end
    local s = 1
    local cs = Plain(canvas.GetEffectiveScale and canvas:GetEffectiveScale())
    local ms = Plain(wm.GetEffectiveScale and wm:GetEffectiveScale())
    if type(cs) == "number" and type(ms) == "number" and cs > 0 and ms > 0 then s = cs / ms end
    pin:SetScale(1 / s)
    local lvl = Plain(canvas.GetFrameLevel and canvas:GetFrameLevel())
    pin:SetFrameLevel(math.min(9000, (type(lvl) == "number" and lvl or 0) + 2000))
    pin:ClearAllPoints()
    -- Die Spitze der Nadel steht auf dem Ort.
    pin:SetPoint("BOTTOM", canvas, "TOPLEFT", w * target.x * s, -h * target.y * s)
    if pin.label:GetText() ~= target.who then
        pin.label:SetText(target.who)
        pin.tag:SetWidth(18 + math.ceil(WeintCodex.Utf8Len(target.who) * 11 * 0.58))
    end
    if pin.core._gate ~= (target.gate and true or false) then
        pin.core._gate = target.gate and true or false
        pin.core:SetTexture(UI .. (target.gate and "icon_gate" or "dot"))
        pin.core:SetSize(target.gate and 14 or 8, target.gate and 14 or 8)
    end
    pin:Show()
    return true
end

-- Karte zu, Codex auf - auf der Seite, auf der er zuging.
-- Codex zurueck - UEBER die Karte, die offen bleibt (Esc/M schliesst sie
-- wie immer). Seit 6.6.0.1 schliesst WeintCodex die Weltkarte nicht mehr
-- selbst: HideUIPanel aus dem Addon laesst ihr Schliessen "von WeintCodex
-- beruehrt" ablaufen, und was dabei geschrieben wird, lesen ihre
-- Questmarken spaeter im Kampf (siehe OpenMap).
function QM.Back()
    fromCodex = false
    if back then back:Hide() end
    local main = WeintCodex.MainFrame
    if type(main) == "table" and main.Show then
        main:Show()
        if main.Raise then main:Raise() end
    end
end

-- DIE LEISTE "ZURUECK" (6.6.0.1, Beta-Test: der lila Kasten oben links
-- sah "anfaengermaessig" aus und lag auf dem Knopf des Spiels). Jetzt eine
-- Kachel oben in der Mitte der Karte, wie der Kopf des Codex: Markenzeichen,
-- darunter wer markiert ist und wo, rechts der Knopf zurueck.
local BACK_W, BACK_H = 400, 52

local function EnsureBack()
    if back then return back end
    local wm = _G.WorldMapFrame
    if type(wm) ~= "table" then return nil end
    local area = wm.ScrollContainer or wm
    back = CreateFrame("Frame", "WeintCodexQuestMapBar", wm)
    back:SetSize(BACK_W, BACK_H)
    back:SetPoint("TOP", area, "TOP", 0, -10)
    local lvl = Plain(wm.GetFrameLevel and wm:GetFrameLevel())
    back:SetFrameLevel(math.min(9500, (type(lvl) == "number" and lvl or 0) + 3000))
    back:EnableMouse(true)

    local bg = back:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(back)
    if WeintCodex.ApplyVerticalGradient then
        WeintCodex.ApplyVerticalGradient(bg, "bgCard", "bgPanel")
    else
        bg:SetColorTexture(C.bgPanel[1], C.bgPanel[2], C.bgPanel[3], 0.95)
    end
    WeintCodex.DrawSlimBorder(back, "borderStrong", 1, 1)
    local K = WeintCodex.UIKit
    if K and K.Glow then K.Glow(back, { spread = 8, shadow = true }) end
    local edge = back:CreateTexture(nil, "ARTWORK")
    edge:SetHeight(1)
    edge:SetPoint("TOPLEFT", back, "TOPLEFT", 1, -1)
    edge:SetPoint("TOPRIGHT", back, "TOPRIGHT", -1, -1)
    edge:SetColorTexture(C.textBright[1], C.textBright[2], C.textBright[3], 0.06)

    -- Markenzeichen wie in der Titelleiste des Codex.
    local brand = CreateFrame("Frame", nil, back)
    brand:SetSize(28, 28)
    brand:SetPoint("LEFT", back, "LEFT", 12, 0)
    local btex = brand:CreateTexture(nil, "ARTWORK")
    btex:SetAllPoints(brand)
    if WeintCodex.ApplyVerticalGradient then WeintCodex.ApplyVerticalGradient(btex, "brandA", "brandB")
    else btex:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1) end
    if WeintCodex.CutCorners then WeintCodex.CutCorners(brand, 8, "bgCard") end
    local w = WeintCodex.Label(brand, "W", { size = 12, color = "textBright", font = WeintCodex.Fonts.monoBold })
    w:SetPoint("CENTER", brand, "CENTER", 0, 0)

    back.eyebrow = WeintCodex.Eyebrow(back, "WeintCodex", { color = "textDim", size = 9 })
    back.eyebrow:SetPoint("TOPLEFT", brand, "TOPRIGHT", 12, -1)
    back.eyebrow:SetWidth(BACK_W - 12 - 28 - 12 - 170)
    back.eyebrow:SetWordWrap(false)
    back.title = WeintCodex.Label(back, "", { size = 13, color = "textBright", font = WeintCodex.Fonts.sansSemi })
    back.title:SetPoint("BOTTOMLEFT", brand, "BOTTOMRIGHT", 12, 0)
    back.title:SetWidth(BACK_W - 12 - 28 - 12 - 170)
    back.title:SetWordWrap(false)

    back.button = WeintCodex.CreateButton(back, { kind = "primary", text = "Zurück zum Codex",
        height = 30, size = 12, padding = 28, onClick = function() QM.Back() end,
        backdrop = "bgPanel", radius = 6 })
    back.button:SetPoint("RIGHT", back, "RIGHT", -11, 0)
    back:Hide()
    return back
end

local function FillBack()
    if not (back and target) then return end
    local zone = QM.MapName(target.map)
    -- Oben die Zone, darunter wer dort steht; das Markenzeichen sagt, von wem.
    back.eyebrow:SetText(WeintCodex.Spaced(WeintCodex.Upper(zone or "Weltkarte")))
    back.title:SetText(target.who)
end
QM.BackButton = function() return back end

-- Taktgeber als Kind der Weltkarte: laeuft nur, solange sie offen ist.
local function EnsureDriver()
    if driver then return end
    local wm = _G.WorldMapFrame
    if type(wm) ~= "table" then return end
    driver = CreateFrame("Frame", nil, wm)
    -- Karte anders geschlossen (M, Esc): kein Rueckweg mehr anbieten.
    driver:SetScript("OnHide", function()
        fromCodex = false
        if back then back:Hide() end
    end)
    local acc = 0
    driver:SetScript("OnUpdate", function(_, el)
        acc = acc + (el or 0)
        if acc < 0.05 then return end
        acc = 0
        QM.Place()
    end)
end

-- DIE WELTKARTE OEFFNEN, OHNE SIE ZU BERUEHREN (6.6.0.1). Bis 6.6.0.0
-- stellte WeintCodex die Zone selbst ein (WorldMapFrame:SetMapID, Lua-
-- OpenWorldMap). Damit galt die Kartennummer der Weltkarte als "von
-- WeintCodex geschrieben"; Blizzards Questmarken lesen sie bei jeder
-- Aenderung der Questverfolgung (QuestDataProvider:RefreshAllData), und
-- im Kampf blockierte das Spiel dann SetPassThroughButtons
-- (ADDON_ACTION_BLOCKED, Beta-Test: beim Umstellen der Questprioritaet).
-- Jetzt nur noch C_Map.OpenWorldMap: der Client meldet WORLD_MAP_OPEN,
-- und die Weltkarte stellt die Zone in ihrem eigenen Ereignis ein. Im
-- Kampf gar nicht. Ohne C_Map.OpenWorldMap setzt WeintCodex nur die Marke;
-- die Karte oeffnet der Spieler selbst.
local function OpenMap(mapID)
    if _G.InCombatLockdown and _G.InCombatLockdown() then return false, "combat" end
    local cm = _G.C_Map
    if not (cm and type(cm.OpenWorldMap) == "function") then return false, "api" end
    local ok = pcall(cm.OpenWorldMap, mapID)
    -- 1.1.29.1: WORLD_MAP_OPEN kommt sofort (SynchronousEvent im Quelltext von
    -- Forever), also gleich pruefen statt nach 1 s - sonst traegt der naechste
    -- Wegpunkt die Schuld.
    local K = WeintCodex.UIKit
    if ok and K and K.MapOpenedByUs then K.MapOpenedByUs("Auf der Karte zeigen (Zone geöffnet)") end
    return ok and true or false
end
QM._OpenMap = OpenMap

-- Weltkarte auf der Zone oeffnen und die Marke setzen. `place` aus
-- J.PLACES, `questName` fuer Tooltip und Meldung.
-- `line` ersetzt die Zeile "Beginnt: <Quest>" im Tooltip der Marke
-- (Lehrer: "Lehrt: Dolche").
function QM.Show(place, questName, line)
    if type(place) ~= "table" or type(place.map) ~= "number" then return false end
    target = { map = place.map, x = place.x, y = place.y, who = place.who,
               item = place.item, quest = questName, line = line, gate = place.gate }
    EnsureDriver()
    local zone = QM.MapName(place.map)
    local asked, why = OpenMap(place.map)
    if not asked then
        if why == "combat" then
            Say("Im Kampf öffnet WeintCodex die Weltkarte nicht. Die Marke steht bereit: " .. place.who
                .. (zone and (" (" .. zone .. ")") or "") .. " – Karte nach dem Kampf öffnen.")
        else
            Say("Die Marke steht bereit: " .. place.who .. (zone and (" (" .. zone .. ")") or "")
                .. ". Öffne die Weltkarte (M) und wähle die Zone.")
        end
        return true
    end
    -- Die Karte oeffnet sich im Ereignis des Clients, also gleich oder einen
    -- Takt spaeter. Erst wenn sie da ist, geht der Codex zu - sonst stuende
    -- der Spieler vor gar nichts.
    local main = WeintCodex.MainFrame
    local codexOpen = type(main) == "table" and main.IsShown and main:IsShown()
    local handled = false
    local function Arrived()
        if handled or not target or target.map ~= place.map then return end
        local wm = _G.WorldMapFrame
        if not (type(wm) == "table" and wm.IsShown and wm:IsShown()) then return end
        handled = true
        if codexOpen then
            main:Hide()
            fromCodex = true
            local b = EnsureBack()
            if b then FillBack() b:Show() end
        end
        QM.Place()
        Say("Auf der Karte: " .. place.who .. (zone and (" (" .. zone .. ")") or "")
            .. ". Klick auf die Marke: Questpfeil dorthin, Rechtsklick entfernt sie" .. (fromCodex and "; „Zurück zum Codex“ oben auf der Karte bringt dich zurück." or "."))
    end
    Arrived()
    if _G.C_Timer and _G.C_Timer.After then
        for _, d in ipairs({ 0.05, 0.15, 0.3, 0.6 }) do _G.C_Timer.After(d, Arrived) end
        _G.C_Timer.After(0.8, function()
            if not handled and target and target.map == place.map then
                Say("Die Weltkarte hat sich nicht geöffnet. Die Marke steht bereit: " .. place.who
                    .. (zone and (" (" .. zone .. ")") or "") .. " – öffne die Karte selbst (M).")
            end
        end)
    end
    return true
end

function QM.Clear()
    target = nil
    if pin then pin:Hide() end
    if _G.GameTooltip then _G.GameTooltip:Hide() end
end

function QM.Target() return target end
function QM.FromCodex() return fromCodex end
function QM.Pin() return pin end
