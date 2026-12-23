--------------------------------------------------
-- WeintCodex :: Foto fuer die Companion (1.1.33.0)
--------------------------------------------------
-- Wunsch des Besitzers (Dezember 2026) zur Sim-Seite der Companion: „Auch
-- das jeweilige Charaktermodell waere cool inkl Transmog wenn das moeglich
-- ist“. Ein 3D-Modell kann die Companion nicht zeigen (Modelle und Texturen
-- gehoeren Blizzard), das Spiel aber zeigt den Charakter genau so, wie er
-- gerade aussieht - also macht das Spiel das Bild.
--
-- Ablauf, nur auf Knopfdruck (/wc foto oder Einstellungen): der Charakter
-- steht angehalten vor einer einfarbigen Flaeche, das Spiel macht ZWEI
-- Bildschirmfotos (Screenshot(), dieselbe Funktion wie die Druck-Taste) -
-- einmal vor Schwarz, einmal vor Weiss. Aus dem Unterschied rechnet die
-- Companion, was Figur und was Hintergrund ist, auch bei Haaren und
-- halbdurchsichtigen Teilen (core/sim/portrait.py dort).
--
-- Zwischen den beiden liegt mehr als eine Sekunde: der Dateiname traegt nur
-- Sekunden, zwei in derselben wuerden sich ueberschreiben.
--
-- Gespeichert wird in WeintCodex_SavedData.sim[Name-Realm].photo nur, wann
-- die Fotos entstanden und wo auf dem Bild die Figur steht (Anteile von
-- 0 bis 1, von oben links) - kein Bild; Lua kann keine Dateien schreiben.
-- Nichts davon geht ins Netz. Die beiden Dateien liegen im Ordner
-- „Screenshots“ des Spiels und bleiben dort. Vertrag:
-- ../Companion-Forever/docs/sim-bridge.md, Abschnitt „Foto“.
--
-- Nie im Kampf; bricht das Spiel ab (SCREENSHOT_FAILED, keine Antwort),
-- bleibt das alte Foto stehen und das Fenster sagt es.
--------------------------------------------------

local WeintCodex = _G.WeintCodex
if not WeintCodex then return end

local CP = {}
WeintCodex.CharPhoto = CP

CP.OWNER    = "photo"   -- Besitzer der Spieleinstellung (ui/profile.lua)
CP.QUALITY  = 10        -- beste Guete fuer JPEG, danach zurueck
CP.HEIGHT   = 0.86      -- Anteil der Bildschirmhoehe
CP.RATIO    = 0.80      -- Breite je Hoehe
CP.LOAD     = 1.2       -- Sekunden, bis das Modell sicher steht
CP.GAP      = 1.6       -- zwischen den Fotos (Dateiname: Sekunden)
CP.SETTLE   = 0.25      -- nach dem Wechsel der Flaeche
CP.TIMEOUT  = 4         -- ohne Antwort des Spiels gilt es als gescheitert

local C = WeintCodex.Colors

local stage, busy, waiting, step = nil, false, nil, 0

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d = pcall(fn, ...)
    if not ok then return nil end
    return a, b, c, d
end
local function Method(obj, name, ...)
    if obj and type(obj[name]) == "function" then return pcall(obj[name], obj, ...) end
    return false
end
local function Say(text) print(WeintCodex.AC .. "[WeintCodex]|r " .. text) end

local function After(sec, fn)
    local t = _G.C_Timer
    if t and t.After then t.After(sec, fn) else fn() end
end

local function Quality(on)
    local PF = WeintCodex.UIProfile
    if not PF then return end
    if on then PF.SetCVar("screenshotQuality", CP.QUALITY, CP.OWNER)
    else PF.ReleaseOwner(CP.OWNER) end
end

--------------------------------------------------
-- Die Buehne
--------------------------------------------------

local function NewText(parent, size, fontKey, color)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(WeintCodex.Fonts[fontKey or "sans"], size, "")
    local c = C[color or "textNormal"]
    fs:SetTextColor(c[1], c[2], c[3])
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    return fs
end

local function Ensure()
    if stage then return stage end
    -- Ueber allem, damit nichts ins Foto ragt - auch nicht „Bildschirmfoto
    -- gespeichert“ des Spiels nach dem ersten.
    stage = CreateFrame("Frame", "WeintCodexPhotoStage", UIParent)
    stage:SetFrameStrata("TOOLTIP")
    stage:SetFrameLevel(500)
    stage:SetPoint("TOP", UIParent, "TOP", 0, -12)
    stage:EnableMouse(true)
    stage:Hide()
    stage.back = stage:CreateTexture(nil, "BACKGROUND")
    stage.back:SetAllPoints(stage)

    local ok, model = pcall(CreateFrame, "PlayerModel", nil, stage)
    if ok and model then
        model:SetAllPoints(stage)
        stage.model = model
    end

    -- Unter der Buehne, nie auf dem Foto.
    local bar = CreateFrame("Frame", nil, stage)
    bar:SetPoint("TOP", stage, "BOTTOM", 0, -8)
    bar:SetSize(520, 74)
    bar:EnableMouse(true)

    WeintCodex.SetSolidBg(bar, C.surface2[1], C.surface2[2], C.surface2[3], 1)
    WeintCodex.DrawBorder(bar, C.borderStrong[1], C.borderStrong[2], C.borderStrong[3], 1, 1)
    stage.bar = bar
    stage.text = NewText(bar, 12, "sans", "textNormal")
    stage.text:SetJustifyH("CENTER")
    stage.text:SetPoint("TOP", bar, "TOP", 0, -10)
    stage.text:SetWidth(496)

    stage.reload = WeintCodex.CreateButton(bar, { text = "Neu laden", width = 120, height = 26, kind = "primary" })
    stage.reload:SetPoint("BOTTOMRIGHT", bar, "BOTTOM", -4, 8)
    WeintCodex.AttachReload(stage.reload, function() stage:Hide() end)
    stage.close = WeintCodex.CreateButton(bar, {
        text = "Später", width = 120, height = 26, kind = "secondary",
        onClick = function() stage:Hide() end,
    })
    stage.close:SetPoint("BOTTOMLEFT", bar, "BOTTOM", 4, 8)

    -- Kampf oder Esc mitten im Foto: aufhoeren.
    stage:SetScript("OnHide", function() if busy then CP.Stop(nil) end end)
    return stage
end

-- Wo die Buehne auf dem Bildschirmfoto liegt: Anteile von oben links.
-- nil, wenn der Client die Masse nicht nennt.
function CP.Rect(frame)
    local l, b, w, h = Call(frame.GetRect, frame)
    local s = Plain(Call(frame.GetEffectiveScale, frame))
    local pw, ph = Plain(Call(UIParent.GetWidth, UIParent)), Plain(Call(UIParent.GetHeight, UIParent))
    local ps = Plain(Call(UIParent.GetEffectiveScale, UIParent))
    l, b, w, h = Plain(l), Plain(b), Plain(w), Plain(h)
    for _, v in ipairs({ l or "", b or "", w or "", h or "", s or "", pw or "", ph or "", ps or "" }) do
        if type(v) ~= "number" then return nil end
    end
    if pw <= 0 or ph <= 0 or ps <= 0 or w <= 0 or h <= 0 then return nil end
    local W, H = pw * ps, ph * ps
    local function Round(v) return math.floor(v * 100000 + 0.5) / 100000 end
    local r = { l = Round(l * s / W), r = Round((l + w) * s / W),
                t = Round(1 - (b + h) * s / H), b = Round(1 - b * s / H) }
    if r.l < 0 or r.t < 0 or r.r > 1 or r.b > 1 then return nil end
    return r
end

local function Backdrop(v) stage.back:SetColorTexture(v, v, v, 1) end

--------------------------------------------------
-- Ablauf
--------------------------------------------------

local ev = CreateFrame("Frame")
CP.events = ev

-- text = warum es nicht ging (nil: still, der Spieler hat geschlossen).
function CP.Stop(text)
    busy, waiting = false, nil
    step = step + 1
    ev:UnregisterAllEvents()
    Quality(false)
    if not stage then return end
    if text then
        stage.text:SetText(text)
        stage.reload:Hide()
        stage.close:Show()
        Say(text)
    else
        stage:Hide()
    end
end

local function Shoot(value, done)
    local mine = step
    Backdrop(value)
    After(CP.SETTLE, function()
        if not busy or step ~= mine then return end
        waiting = done
        if type(_G.Screenshot) ~= "function" or not pcall(_G.Screenshot) then
            CP.Stop("Das Spiel hat das Bildschirmfoto abgelehnt.")
            return
        end
        After(CP.TIMEOUT, function()
            if busy and step == mine and waiting == done then
                CP.Stop("Das Spiel hat kein Bildschirmfoto gemeldet. Versuch es noch einmal: /wc foto")
            end
        end)
    end)
end

local function Finish(rect, first, second)
    local SE = WeintCodex.SimExport
    local m = SE and SE.Memory and SE.Memory(true)
    if not m then
        CP.Stop("Der Charakter ließ sich nicht zuordnen – versuch es gleich noch einmal.")
        return
    end
    m.photo = { v = 1, first = first, second = second, l = rect.l, t = rect.t, r = rect.r, b = rect.b }
    busy, waiting = false, nil
    step = step + 1
    ev:UnregisterAllEvents()
    Quality(false)
    Backdrop(0)
    stage.text:SetText("Fertig. Nach dem Neuladen zeigt die Companion das Foto auf der Sim-Seite.")
    stage.reload:Show()
    stage.close:Show()
end

function CP.Start()
    if busy then return false end
    local SP = WeintCodex.SimPrompt
    if (SP and SP.Calm and SP.Calm() ~= true) or Plain(Call(_G.InCombatLockdown)) == true then
        Say("Ein Foto geht nicht im Kampf und nicht tot – danach noch einmal: /wc foto")
        return false
    end
    Ensure()
    if not stage.model then
        Say("Der Client zeigt hier kein Charaktermodell – ohne geht kein Foto.")
        return false
    end
    local ph = Plain(Call(UIParent.GetHeight, UIParent))
    if type(ph) ~= "number" or ph <= 0 then return false end
    -- Platz fuer die Leiste darunter lassen.
    local h = math.floor(math.min(ph * CP.HEIGHT, ph - 110))
    stage:SetSize(math.floor(h * CP.RATIO), h)
    Backdrop(0)
    stage.reload:Hide()
    stage.close:Hide()
    stage.text:SetText("Foto für die Companion: zwei Bildschirmfotos, etwa drei Sekunden. Bitte nichts drücken.")
    busy = true
    step = step + 1
    local mine = step
    stage:Show()

    local model = stage.model
    Method(model, "SetPaused", false)
    if not Method(model, "SetUnit", "player") then
        CP.Stop("Das Charaktermodell ließ sich nicht laden.")
        return false
    end
    -- Etwas weiter weg als im Charakterfenster: Schultern und Waffen sollen ganz drauf.
    Method(model, "SetPortraitZoom", 0)
    Method(model, "SetCamDistanceScale", 1.15)
    Quality(true)
    for _, e in ipairs({ "SCREENSHOT_SUCCEEDED", "SCREENSHOT_FAILED", "PLAYER_REGEN_DISABLED" }) do
        pcall(ev.RegisterEvent, ev, e)
    end

    After(CP.LOAD, function()
        if not busy or step ~= mine then return end
        -- Angehalten: beide Fotos muessen dieselbe Haltung zeigen.
        Method(model, "FreezeAnimation", 0, 0, 0)
        Method(model, "SetPaused", true)
        local rect = CP.Rect(stage)
        if not rect then
            CP.Stop("Die Lage auf dem Bildschirm ließ sich nicht bestimmen – kein Foto gemacht.")
            return
        end
        local first
        Shoot(0, function()
            first = (_G.time and _G.time()) or 0
            After(CP.GAP, function()
                if not busy or step ~= mine then return end
                Shoot(1, function() Finish(rect, first, (_G.time and _G.time()) or 0) end)
            end)
        end)
    end)
    return true
end

function CP.Busy() return busy end

-- Wann das letzte Foto entstand (nil: keines).
function CP.Taken()
    local SE = WeintCodex.SimExport
    local m = SE and SE.Memory and SE.Memory(false)
    local p = m and m.photo
    return type(p) == "table" and type(p.first) == "number" and p.first or nil
end

ev:SetScript("OnEvent", WeintCodex.Measured("Foto für die Companion", function(_, event)
    if not busy then return end
    if event == "PLAYER_REGEN_DISABLED" then
        CP.Stop(nil)
        Say("Foto abgebrochen – Kampf.")
    elseif event == "SCREENSHOT_FAILED" then
        CP.Stop("Das Spiel konnte das Bildschirmfoto nicht speichern.")
    elseif event == "SCREENSHOT_SUCCEEDED" and waiting then
        local done = waiting
        waiting = nil
        done()
    end
end))

-- Nach einem Absturz mitten im Foto stuende die Guete noch auf unserem Wert.
local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", WeintCodex.Measured("Foto für die Companion", function(self)
    self:UnregisterAllEvents()
    Quality(false)
end))
