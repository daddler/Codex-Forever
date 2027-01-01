--------------------------------------------------
-- WeintCodex :: Oberflaeche - Auren (ein Baustein fuer alle)
--------------------------------------------------
-- Buffs und Debuffs auf Plaketten, am Zielrahmen und an Gruppenrahmen -
-- drei Stellen, EIN Baustein.
--
-- ZWEI WEGE, und der Client entscheidet, welcher geht:
--
--   Engine (Client 12.1+): Addons lesen Auren nicht mehr selbst. Man baut
--     einen "AuraContainer" des Spiels, sagt ihm Filter, Anzahl und
--     Anordnung, meldet Symbol, Uhr und Stapelzahl an - und das Spiel
--     fuellt sie, auch mit Werten, die Lua nie sehen darf. Auf diesem Weg
--     gibt es keine geheimen Werte, an denen etwas brechen koennte.
--     Vorbild: EllesmereUI (AuraKit), dort gegen den Forever-Client
--     gelaufen. Der Code ist eigener.
--
--   Alt: C_UnitAuras.GetAuraDataByIndex je Aura, mit Dauerobjekt fuer die
--     Uhr, wo es eins gibt. Nur, wenn es den Container nicht gibt. Jeder
--     Lesevorgang laeuft in pcall: ab 12.1 kann das Lesen einer Aura in
--     manchen Lagen ein harter Fehler sein, und ein Fehler hier soll die
--     Symbole verstecken, nicht den Rahmen.
--
-- Gewaehlt wird einmal, beim ersten Bedarf, und fuer alle gleich.
--
-- RESTZEIT ALS ZAHL (opts.timer): oben links am Symbol, wie in
-- EllesmereUI. Im Engine-Weg zaehlt das Spiel selbst (SetDurationText),
-- auch geheime Werte. Im alten Weg ein Takt je Objekt, zehnmal je
-- Sekunde, nur solange ein Symbol mit Ablauf zu sehen ist.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIAuras = {}

local A = WeintCodex.UIAuras
local K = WeintCodex.UIKit

--------------------------------------------------
-- Welcher Weg?
--------------------------------------------------

-- Was der Baustein im Spiel tatsaechlich tut - fuer /wcui und fuer
-- Fehlermeldungen aus dem Beta-Client. In 6.0.0.5 zeigten Plaketten und
-- Zielrahmen im Spiel KEINE Auren, und der Grund war von aussen nicht zu
-- sehen: jeder Schritt lief in pcall, und ein Fehlschlag verschwand still.
-- Jetzt wird der erste Fehlschlag je Schritt gemerkt und einmal gemeldet.
local stats = { engine = nil, built = 0, minimal = 0, legacy = 0, errors = {} }
A.stats = stats

local function Note(step, err)
    if err == nil or stats.errors[step] then return end
    stats.errors[step] = tostring(err)
    K.Report("auren", step .. ": " .. tostring(err))
end

-- Welcher Weg gilt: "auto" (Container, wo es ihn gibt), "engine" (nur
-- Container) oder "legacy" (selbst lesen). Umschaltbar im laufenden
-- Spiel (Namensplaketten -> Auren -> Weg): in 6.1.0.0 blieben die Symbole
-- im Beta-Client unsichtbar, ohne dass ein Schritt einen Fehler meldete -
-- mit dem Schalter laesst sich in EINER Sitzung pruefen, welcher Weg geht.
A.mode = "auto"
local objects = setmetatable({}, { __mode = "k" })

local engine   -- nil = noch nicht geprueft
function A.EngineAvailable()
    if engine ~= nil then return engine end
    engine = false
    stats.engine = false
    local ca = _G.C_AddOns
    if not (ca and _G.AnchorUtil and _G.AnchorUtil.FlowDirection) then return false end
    if ca.IsAddOnLoaded and ca.LoadAddOn and not ca.IsAddOnLoaded("Blizzard_AuraContainer") then
        pcall(ca.LoadAddOn, "Blizzard_AuraContainer")
    end
    local ok, probe = pcall(CreateFrame, "AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
    if ok and type(probe) == "table" and type(probe.AddAuraGroup) == "function" then
        probe:Hide()
        engine = true
        stats.engine = true
    elseif not ok then
        stats.probeError = tostring(probe)
    end
    return engine
end

-- In Worten, fuer die Einstellungsseite.
function A.StatusText()
    if stats.engine == nil then return "Noch keine Auren angelegt." end
    local parts = {}
    if stats.engine then
        parts[#parts + 1] = string.format("Auren-Container des Spiels: %d angelegt", stats.built)
        if stats.minimal > 0 then parts[#parts + 1] = string.format("%d davon vereinfacht", stats.minimal) end
    else
        parts[#parts + 1] = "Auren-Container des Spiels nicht verfügbar"
            .. (stats.probeError and (" (" .. stats.probeError .. ")") or "")
    end
    if stats.legacy > 0 then parts[#parts + 1] = string.format("%d über den alten Weg", stats.legacy) end
    if stats.autoFallback then parts[#parts + 1] = "Container zeigte mehrmals nichts – bleibt trotzdem (im Kampf nur er)" end
    if stats.verified then parts[#parts + 1] = "Container zeigt Symbole" end
    for step, err in pairs(stats.errors) do parts[#parts + 1] = step .. ": " .. err end
    return table.concat(parts, " · ")
end

-- Fuer den Prueflauf: den Weg neu bestimmen lassen.
function A._ResetEngineProbe() engine = nil end

-- Wie viele Auren nennt das Spiel fuer diese Einheit? Nur gezaehlt, kein
-- Feld gelesen - so beruehrt es keinen geheimen Wert. nil = nicht lesbar.
-- exclude (1.0.8.4): Auren, die das Feld mit Absicht nicht zeigt (Aufspueren
-- u. ae., GF.NOISE), zaehlen nicht mit - sonst hiess "Spiel nennt 1, gezeigt
-- 0" faelschlich "Container kaputt", und ALLE Felder lasen ab da selbst (im
-- Kampf geheim, die HoT-Felder blieben leer). Eine Aura, deren Nummer nicht
-- lesbar ist, zaehlt nicht: dann kein Urteil.
local function ApiCount(unit, filter, exclude)
    local cu = _G.C_UnitAuras
    if not (cu and cu.GetAuraDataByIndex) then return nil, "keine Schnittstelle" end
    local n = 0
    local ok, err = pcall(function()
        for i = 1, 40 do
            local a = cu.GetAuraDataByIndex(unit, i, filter)
            if type(a) == "nil" then break end
            if exclude then
                local sid = K.Plain(a.spellId)
                if type(sid) == "number" and not exclude[sid] then n = n + 1 end
            else
                n = n + 1
            end
        end
    end)
    if not ok then
        -- Im Kampf haelt das Spiel Auren vor Addons geheim (Beta-Test
        -- 6.3.0.2: "Auras cannot be accessed when secret").
        if tostring(err):find("secret", 1, true) then return nil, "im Kampf geheim" end
        return nil, "Fehler: " .. tostring(err)
    end
    return n
end

-- Sichtbare Symbole eines Objekts. Beim Container sind das Rahmen in der
-- Groesse eines Symbols irgendwo unter ihm (wie tief er sie ablegt, sagt
-- das Spiel nicht). nil, wenn der Client die Knoepfe nicht messen laesst:
-- "nicht messbar" ist nicht "keine sichtbar" - sonst schaltete die
-- Selbstpruefung auf den alten Weg, der im Kampf gar nichts lesen darf.
local function Visible(obj)
    if obj.buttons then
        local total, shown = 0, 0
        for _, b in ipairs(obj.buttons) do
            total = total + 1
            if b:IsShown() then shown = shown + 1 end
        end
        return total, shown
    end
    local size = obj.opts.size
    local total, shown, unknown = 0, 0, false
    local function Walk(f, depth)
        if depth > 3 or not f.GetChildren then return end
        for _, ch in ipairs({ f:GetChildren() }) do
            -- Die Knoepfe des Containers gehoeren dem Spiel: im Beta-Client
            -- verboten ("forbidden object") oder mit geheimer Breite. Beides
            -- zaehlt als "nicht messbar", nicht als Fehler (6.3.0.2).
            local forbidden = ch.IsForbidden and ch:IsForbidden()
            if forbidden then unknown = true else
                local ok, w = pcall(ch.GetWidth, ch)
                w = ok and K.Plain(w) or nil
                if type(w) ~= "number" then unknown = true end
                if type(w) == "number" and math.abs(w - size) <= 1 then
                    total = total + 1
                    local okV, vis = pcall(ch.IsVisible, ch)
                    if okV and K.Bool(vis, false) then shown = shown + 1 end
                end
                Walk(ch, depth + 1)
            end
        end
    end
    if not pcall(Walk, obj.frame, 1) then unknown = true end
    if unknown and shown == 0 then return nil end
    return total, shown
end

--------------------------------------------------
-- Ein Symbol
--------------------------------------------------

-- Pulsierender Schein im Akzent - Animation der Engine, kein OnUpdate.
local function PulseGlow(host, size)
    local g = K.Glow(host, { spread = math.max(4, math.floor(size * 0.2)), blend = "ADD", color = WeintCodex.Colors.accent })
    if g.tex.CreateAnimationGroup then
        local okA = pcall(function()
            local ag = g.tex:CreateAnimationGroup()
            ag:SetLooping("BOUNCE")
            local a = ag:CreateAnimation("Alpha")
            a:SetFromAlpha(1)
            a:SetToAlpha(0.3)
            a:SetDuration(0.6)
            if a.SetSmoothing then a:SetSmoothing("IN_OUT") end
            ag:Play()
        end)
        if not okA then g.tex:SetAlpha(1) end
    end
    return g
end

-- 1.1.38.0 (opts.countOnly): NUR die Stapelzahl einer Aura, ohne Bild und
-- Uhr - sie liegt auf einem Symbol, das schon da ist (Siegel des Paladins,
-- ui/bufftimes.lua). opts.fullAt: ab so vielen Stapeln Rand und Schein. Ob
-- es so viele sind, vergleicht das Spiel (SetApplicationBar mit
-- minApplications zeigt die Leiste erst dann) - Lua kennt die Zahl nie.
-- opts.glowLevel: Ebene des Scheins, HINTER dem Symbol darunter.
local function StyleCount(button, size, o)
    local base = K.Plain(button:GetFrameLevel()) or 1
    local top = CreateFrame("Frame", nil, button)
    top:SetAllPoints(button)
    top:SetFrameLevel(base + 4)
    top:EnableMouse(false)
    local count = K.NewText(top, math.max(11, math.floor(size * 0.42)))
    count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 5, -5)
    local full
    if o.fullAt then
        full = K.NewSwitchBar(button)
        full:SetAllPoints(button)
        full:SetFrameLevel(o.glowLevel or base)
        PulseGlow(full, size)
        local edge = CreateFrame("Frame", nil, full)
        edge:SetAllPoints(button)
        edge:SetFrameLevel(base + 3)
        edge:EnableMouse(false)
        local ac = WeintCodex.Colors.accent
        K.Border(edge, 2, ac[1], ac[2], ac[3], 1, "OVERLAY")
        full:Hide()
    end
    return count, full
end
A.StyleCount = StyleCount

local function StyleIcon(button, size, o)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(button)
    if icon.SetTexCoord then icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end

    local cd = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
    cd:SetAllPoints(button)
    if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
    if cd.SetDrawEdge then cd:SetDrawEdge(false) end
    if cd.SetReverse then cd:SetReverse(true) end

    -- Rand und Zahl liegen ueber der Uhr und nehmen keine Maus: auf einer
    -- Plakette saesse sonst ein unsichtbares Klickfeld zwischen Zeiger und
    -- Ziel (in der Vorlage im Spiel gemessen: "mehrere Klicks, um das Ziel
    -- zu wechseln").
    local top = CreateFrame("Frame", nil, button)
    top:SetAllPoints(button)
    top:SetFrameLevel((cd:GetFrameLevel() or 1) + 2)
    top:EnableMouse(false)
    K.Border(top, 1, 0, 0, 0, 1, "OVERLAY")
    -- 1.1.28.0 (opts.glow, Procs am Charakter): ein Schein im Akzent um das
    -- Symbol, der pulsiert - Animation der Engine, kein OnUpdate. Er haengt
    -- am Knopf: blendet das Spiel den Knopf aus (Aura weg), ist er mit weg.
    if o and o.glow then PulseGlow(button, size) end
    local count = K.NewText(top)
    count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 2, -1)
    -- Die Schrift MUSS stehen, bevor das Spiel die Zahl setzt: eine
    -- FontString ohne Schrift ist in SetText ein harter Fehler.
    K.SetFont(count, math.max(8, math.floor(size * 0.5)))

    local dur = K.NewText(top, A.TimerFontSize(size))
    if o and o.small then
        -- 1.1.30.1: kleine Symbole (Gruppenrahmen) - mittig am unteren Rand.
        dur:SetPoint("BOTTOM", button, "BOTTOM", 0, -3)
        dur:SetJustifyH("CENTER")
    else
        dur:SetPoint("TOPLEFT", button, "TOPLEFT", -3, 4)
        dur:SetJustifyH("LEFT")
    end
    dur:SetShown(o and o.timer and true or false)
    return icon, cd, count, dur
end
A.StyleIcon = StyleIcon

-- Schrift der Restzeit auf einem Symbol: gut halb so hoch wie das Symbol.
function A.TimerFontSize(size)
    return math.max(8, math.floor((size or 14) * 0.55))
end

-- Restzeit in Worten des Spiels: Sekunden als Zahl, ab einer Minute "2m",
-- ab einer Stunde "1h". Nur fuer offene Zahlen.
function A.FormatRemaining(sec)
    if type(sec) ~= "number" or sec <= 0 then return "" end
    if sec >= 3600 then return string.format("%dh", math.floor(sec / 3600 + 0.5)) end
    if sec >= 60 then return string.format("%dm", math.floor(sec / 60 + 0.5)) end
    if sec < 3 then return (string.format("%.1f", sec):gsub("%.", ",")) end
    return string.format("%d", math.floor(sec + 0.5))
end

-- 1.1.30.1 (Magier: "sieht nicht, wie lange der Intelligenzbuff noch
-- laeuft"): die Zahl auf kleinen Symbolen zeichnet das Spiel ueber
-- SetDurationText in UNSERE Schrift - in unserer Groesse, auch im Kampf und
-- mit geheimen Werten. Kurz ("58m"): derselbe Baustein wie die Vorgabe des
-- Spiels, nur ohne Leerzeichen (das deutsche Spiel schreibt sonst "58 m").
-- false = der Client kennt ihn nicht, dann die Vorgabe des Spiels.
local shortTime
function A.ShortTimeFormatter()
    if shortTime ~= nil then return shortTime end
    shortTime = false
    local ok, f = pcall(function()
        local E, cu = _G.Enum, _G.C_CurveUtil
        local I = E.SecondsFormatterInterval
        local f = _G.C_StringUtil.CreateSecondsFormatter()
        local curve = cu.CreateCurve()
        curve:SetType(E.LuaCurveType.Step)
        curve:AddPoint(0, I.Seconds)
        curve:AddPoint(91, I.Minutes)     -- bis 90 s in Sekunden, wie die Vorgabe
        curve:AddPoint(91 * 60, I.Hours)
        f:SetDefaultAbbreviation(E.SecondsFormatterAbbreviation.OneLetter)
        f:SetStripIntervalWhitespace(E.SecondsFormatterIntervalWhitespace.StripIgnoreLocale)
        f:SetRounding(E.SecondsFormatterRounding.Truncate)
        f:SetCanRoundUpLastUnit(true)
        f:SetMinInterval(I.Seconds)
        f:SetMaxIntervalCurve(curve)
        f:SetDesiredUnitCount(1)
        return f
    end)
    if ok and f then shortTime = f elseif not ok then Note("Kurze Restzeit", f) end
    return shortTime
end
function A._ResetShortTime() shortTime = nil end

-- true, wenn das Spiel die Restzeit in fs schreibt.
function A.EngineTime(button, fs)
    if type(button.SetDurationText) ~= "function" then return false end
    local f = A.ShortTimeFormatter()
    if f and pcall(button.SetDurationText, button, fs, { textFormatter = f }) then return true end
    local ok, err = pcall(button.SetDurationText, button, fs)
    if not ok then Note("SetDurationText", err) end
    return ok
end

--------------------------------------------------
-- Engine
--------------------------------------------------

local Obj = {}
Obj.__index = Obj

local function FlowDir(token)
    local FD = _G.AnchorUtil.FlowDirection
    if token == "LEFT" then return FD.Left end
    if token == "UP" then return FD.Up end
    if token == "DOWN" then return FD.Down end
    return FD.Right
end

local function Call(obj, names, ...)
    for _, n in ipairs(names) do
        local f = obj[n]
        if type(f) == "function" then return pcall(f, obj, ...) end
    end
    return false
end

local function BuildEngine(self, minimal)
    local o = self.opts
    local c = CreateFrame("AuraContainer", nil, self.parent, "CustomAuraContainerTemplate")
    -- Anker und Groesse VOR der ersten Gruppe: das Spiel arbeitet seine
    -- Auren in einem OnUpdate ab, das nur fuer einen zeichenbaren Rahmen
    -- anspringt - ohne Anker beim ersten Anlass blieb der Container leer
    -- (so beschreibt es EllesmereUI; bei uns bis 6.0.0.5 ohne Anker).
    c:SetPoint("CENTER", self.parent, "CENTER", 0, 0)
    -- Die volle Groesse der Gruppe, nicht 1 x 1: ordnet der Container
    -- seine Symbole innerhalb seiner Flaeche an (oder beschneidet er an
    -- ihr), blieb bis 6.1.0.0 kein Platz fuer ein einziges Symbol.
    c:SetSize(self:Extent())
    if c.SetClipsChildren then pcall(c.SetClipsChildren, c, false) end
    -- 1.0.7.35: Aufbau Schritt fuer Schritt wie VoidBox 2.8.1 (MIT), das auf
    -- Forever im Kampf zeichnet: Ankerpunkt, Achse, Richtung als Vorzeichen,
    -- Innenabstand 0, Zeilenbreite - und der Container eingeschaltet.
    Call(c, { "SetFlowLayoutAnchorPoint", "SetAuraLayoutAnchorPoint" }, o.anchor)
    if _G.AnchorUtil and _G.AnchorUtil.FlowLayoutAxis and c.SetFlowLayoutAxis then
        pcall(c.SetFlowLayoutAxis, c, _G.AnchorUtil.FlowLayoutAxis.Horizontal)
    end
    local okD = pcall(c.SetFlowLayoutGrowthDirection, c, o.growth == "LEFT" and -1 or 1, o.growthV == "UP" and 1 or -1)
    if not okD then
        Call(c, { "SetFlowLayoutGrowthDirection", "SetAuraLayoutGrowthDirection" },
            FlowDir(o.growth), FlowDir(o.growthV))
    end
    if c.SetFlowLayoutPadding then pcall(c.SetFlowLayoutPadding, c, 0, 0, 0, 0) end
    Call(c, { "SetFlowLayoutMaximumLineSize", "SetAuraLayoutRowWidth" },
        o.perRow * (o.size + o.spacing))
    if c.SetEnabled then pcall(c.SetEnabled, c, true) end

    local size = o.size
    local sort = _G.AuraContainerSortMethod and _G.AuraContainerSortMethod.Default or nil
    c:AddAuraGroup("wc", o.filter, {
        maxFrameCount = o.max,
        sortMethod = sort,
        layout = { elementWidth = size, elementHeight = size,
                   elementSpacing = o.spacing, lineSpacing = o.spacing },
        initializeFrame = function(button)
            -- 1.0.7.35 (Ursache, im Vergleich mit VoidBox gefunden): das
            -- Spiel legt jeden Knopf OHNE Groesse an. Bis hierher bekam er
            -- keine - 0 x 0 Bildpunkte, also unsichtbar, obwohl das Spiel die
            -- Aura kannte ("Spiel nennt 2, gezeigt 0"). Groesse zuerst.
            pcall(button.SetSize, button, size, size)
            pcall(button.EnableMouse, button, false)
            if o.countOnly then
                -- Auch vereinfacht nie ein Bild: es verdeckte das Symbol.
                local count, full = StyleCount(button, size, minimal and { size = size } or o)
                local okA, errA = pcall(button.SetApplicationCount, button, count)
                if not okA then Note("SetApplicationCount", errA) end
                if full then
                    local okB, errB = pcall(button.SetApplicationBar, button, full,
                        { minApplications = o.fullAt, maxApplications = o.fullAt + 1 })
                    if not okB then Note("SetApplicationBar", errB) full:Hide() end
                end
                return
            end
            if minimal then
                -- Zweiter Versuch: nur Symbol und Uhr, nichts darum herum.
                local icon = button:CreateTexture(nil, "ARTWORK")
                icon:SetAllPoints(button)
                local okI, errI = pcall(button.SetIcon, button, icon)
                if not okI then Note("SetIcon", errI) end
                return
            end
            local icon, cd, count, dur = StyleIcon(button, size, o)
            pcall(button.SetMouseClickEnabled, button, false)
            local okI, errI = pcall(button.SetIcon, button, icon)
            if not okI then Note("SetIcon", errI) end
            local okC, errC = pcall(button.SetDurationCooldown, button, cd)
            if not okC then Note("SetDurationCooldown", errC) end
            local okA, errA = pcall(button.SetApplicationCount, button, count)
            if not okA then Note("SetApplicationCount", errA) end
            -- 1.0.7.7 (Bild: Restzeit doppelt, "17" und "18"): sobald der
            -- Behaelter die Uhr fuehrt, zeichnet sie ihre Zahl selbst. Also
            -- nur diese Zahl, keine zweite ueber SetDurationText. Kleine
            -- Symbole (opts.small) umgekehrt: nur unsere, die der Uhr aus.
            local ours = o.timer and o.small and A.EngineTime(button, dur) or false
            local clock = o.timer and not ours
            if ours then stats.smallTimes = (stats.smallTimes or 0) + 1 end
            if cd.SetHideCountdownNumbers then pcall(cd.SetHideCountdownNumbers, cd, not clock) end
            if cd.GetCountdownFontString then
                local okF, fs = pcall(cd.GetCountdownFontString, cd)
                if okF and type(fs) == "table" and fs.SetAlpha then fs:SetAlpha(clock and 1 or 0) end
                -- 1.1.14.0 (Bild: "58 m" groesser als das Symbol): die Zahl
                -- des Spiels in der Groesse des Symbols, nicht in seiner.
                if clock and okF and type(fs) == "table" and fs.SetFont then
                    pcall(K.SetFont, fs, A.TimerFontSize(size))
                end
            end
            if not ours and dur and dur.Hide then dur:Hide() end
        end,
    })
    pcall(c.SetAuraGroupMaxFrameCount, c, "wc", o.max)
    -- 1.0.7.33: Zauber, die nie gezeigt werden (Aufspueren u. ae.).
    if o.exclude and not o.spells then
        local okX, errX = pcall(c.SetAuraGroupCandidateFilters, c, "wc", { excludeSpellIDs = o.exclude })
        if not okX then Note("SetAuraGroupCandidateFilters (exclude)", errX) end
    end
    -- 1.0.6.20: nur bestimmte Zauber (HoT-Felder der Gruppenrahmen). Das
    -- Spiel vergleicht selbst - Lua liest keine Aura. Technik nach VoidBox
    -- (MIT, VoiD911): SetAuraGroupCandidateFilters mit includeSpellIDs.
    if o.spells then
        -- includeSpellIDs ist eine MENGE { [id] = true } (so auch VoidBox,
        -- MIT; 1.0.7.32 hatte eine Liste daraus gemacht - zurueck).
        local okF, errF = pcall(c.SetAuraGroupCandidateFilters, c, "wc", { includeSpellIDs = o.spells })
        if not okF then Note("SetAuraGroupCandidateFilters", errF) end
    end
    return c
end

--------------------------------------------------
-- Alter Weg
--------------------------------------------------

local function Place(self, frame, i)
    local o = self.opts
    local step = o.size + o.spacing
    local col = (i - 1) % o.perRow
    local row = math.floor((i - 1) / o.perRow)
    local dx = (o.growth == "LEFT") and -1 or 1
    local dy = (o.growthV == "DOWN") and -1 or 1
    frame:ClearAllPoints()
    frame:SetPoint(o.anchor, self.frame, o.anchor, col * step * dx, row * step * dy)
end

local function LegacyButton(self)
    local b = CreateFrame("Frame", nil, self.frame)
    b:SetSize(self.opts.size, self.opts.size)
    b.icon, b.cd, b.count, b.dur = StyleIcon(b, self.opts.size, self.opts)
    b.full = false
    if self.opts.countOnly then
        b.icon:SetAlpha(0)
        for _, r in ipairs({ b:GetRegions() }) do r:SetAlpha(0) end
        for _, f in ipairs({ b:GetChildren() }) do f:SetAlpha(0) end
        local full
        b.count, full = StyleCount(b, self.opts.size, self.opts)
        b.full, b.fullAt = full or false, self.opts.fullAt
    end
    b:Hide()
    return b
end

local function PaintLegacy(b, unit, aura)
    b.icon:SetTexture(aura.icon)
    local cu = _G.C_UnitAuras
    local id = aura.auraInstanceID
    if cu and cu.GetAuraApplicationDisplayCount and type(id) ~= "nil" then
        b.count:SetText(cu.GetAuraApplicationDisplayCount(unit, id, 2, 99))
    else
        local n = K.Plain(aura.applications)
        b.count:SetText((type(n) == "number" and n > 1) and tostring(n) or "")
    end
    if b.full then
        local n = K.Plain(aura.applications)
        b.full:SetShown(type(n) == "number" and n >= b.fullAt)
    end
    b.cd:Hide()
    b._exp, b._durObj = nil, nil
    if cu and cu.GetAuraDuration and type(id) ~= "nil" and b.cd.SetCooldownFromDurationObject then
        local dur = cu.GetAuraDuration(unit, id)
        if type(dur) ~= "nil" then
            b.cd:SetCooldownFromDurationObject(dur)
            b.cd:Show()
            b._durObj = dur
        end
    else
        local d, e = K.Plain(aura.duration), K.Plain(aura.expirationTime)
        if type(d) == "number" and type(e) == "number" and d > 0 then
            b.cd:SetCooldown(e - d, d)
            b.cd:Show()
            b._exp = e
        end
    end
    b.dur:SetText("")
    b:Show()
end

-- Die Zahl eines Symbols im alten Weg. Offene Zahlen rechnet Lua; eine
-- geheime Restzeit (Dauerobjekt) formatiert der Client selbst.
local function TickLegacy(b)
    if b._exp and _G.GetTime then
        b.dur:SetText(A.FormatRemaining(b._exp - _G.GetTime()))
    elseif b._durObj and b._durObj.GetRemainingDuration then
        local ok, rem = pcall(b._durObj.GetRemainingDuration, b._durObj)
        if ok and type(rem) ~= "nil" then
            local plain = K.Plain(rem)
            if type(plain) == "number" then
                b.dur:SetText(A.FormatRemaining(plain))
            else
                b.dur:SetFormattedText("%.0f", rem)
            end
        else
            b.dur:SetText("")
        end
    else
        b.dur:SetText("")
    end
end

local function AuraAt(unit, i, filter)
    local cu = _G.C_UnitAuras
    if cu and cu.GetAuraDataByIndex then return cu.GetAuraDataByIndex(unit, i, filter) end
    if _G.UnitAura then
        local name, icon, count, _, duration, expiration = _G.UnitAura(unit, i, filter)
        if type(name) ~= "nil" then
            return { name = name, icon = icon, applications = count, duration = duration, expirationTime = expiration }
        end
    end
    return nil
end

--------------------------------------------------
-- Oeffentlich
--------------------------------------------------
-- opts: { filter = "HARMFUL|PLAYER", max = 6, size = 20, spacing = 2,
--         anchor = "BOTTOMLEFT", growth = "RIGHT", growthV = "UP",
--         perRow = 6 }
-- Liefert ein Objekt mit :SetPoint(...), :SetUnit(unit), :Refresh(),
-- :SetShown(on), :ApplyLayout(opts).
--------------------------------------------------

local function Normalize(opts)
    local o = {}
    for k, v in pairs(opts or {}) do o[k] = v end
    o.filter  = o.filter or "HARMFUL"
    o.max     = o.max or 6
    o.size    = o.size or 20
    o.spacing = o.spacing or 2
    o.anchor  = o.anchor or "BOTTOMLEFT"
    o.growth  = o.growth or "RIGHT"
    o.growthV = o.growthV or "UP"
    o.perRow  = math.max(1, o.perRow or o.max)
    return o
end

-- Breite und Hoehe, die alle Symbole zusammen brauchen.
function Obj:Extent()
    local o = self.opts
    local rows = math.ceil(o.max / o.perRow)
    local step = o.size + o.spacing
    return math.max(1, math.min(o.max, o.perRow) * step), math.max(1, rows * step)
end

-- "Automatisch" merkt sich, wenn der Container nachweislich nichts zeigt
-- (siehe AutoCheck) - dann liest es selbst, fuer alle.
local engineBroken = false

local function UseEngine()
    if A.mode == "legacy" then return false end
    if A.mode == "auto" and engineBroken then return false end
    return A.EngineAvailable()
end

function A.Create(parent, opts)
    local self = setmetatable({ parent = parent, opts = Normalize(opts), points = {} }, Obj)
    objects[self] = true
    self:Build()
    return self
end

-- Den Rahmen (neu) anlegen, nach dem gerade gueltigen Weg. Ein alter
-- Rahmen wird still gelegt; Anker, Sichtbarkeit und Einheit gehen auf den
-- neuen ueber.
function Obj:Build()
    local old = self.frame
    if old then
        old:Hide()
        if self.engine then pcall(old.SetUnit, old, "none") end
        if self.events then
            self.events:UnregisterAllEvents()
            self.events:SetScript("OnUpdate", nil)
        end
    end
    self.buttons, self.events, self.ticker = nil, nil, nil
    -- 1.0.8.4: Felder mit Zauberliste (HoT-Felder) folgen dem allgemeinen
    -- Urteil "Container kaputt" nicht - selbst lesen hiesse fuer sie: im
    -- Kampf leer. Sie pruefen sich selbst (Obj:SpellCheck -> self.legacy).
    local spellsOwn = self.opts and self.opts.spells and A.mode ~= "legacy" and A.EngineAvailable()
    self.engine = (UseEngine() or spellsOwn) and not self.legacy and true or false
    if self.engine then
        local ok, c = pcall(BuildEngine, self)
        if not (ok and c) then
            Note("AddAuraGroup", c)
            ok, c = pcall(BuildEngine, self, true)
            if ok and c then stats.minimal = stats.minimal + 1 else Note("AddAuraGroup (vereinfacht)", c) end
        end
        if ok and c then
            self.frame = c
            stats.built = stats.built + 1
        else
            self.engine = false
        end
    end
    if not self.engine then
        stats.legacy = stats.legacy + 1
        self.frame = CreateFrame("Frame", nil, self.parent)
        self.frame:SetSize(self:Extent())
        self.buttons = {}
        self.events = CreateFrame("Frame")
        self.events:SetScript("OnEvent", K.Measured("Auren", function() self:Refresh() end))
        local acc = 0
        self.ticker = K.Measured("Auren", function(_, el)
            acc = acc + (el or 0)
            if acc < 0.1 then return end
            acc = 0
            for _, b in ipairs(self.buttons) do
                if b:IsShown() then TickLegacy(b) end
            end
        end)
    end
    if old then
        local c = self.frame
        if #self.points > 0 then c:ClearAllPoints() end
        for _, p in ipairs(self.points) do c:SetPoint(unpack(p)) end
        if self.shown == false then c:Hide() end
        self:SetUnit(self.unit)
    end
end

function A.SetMode(mode)
    if mode ~= "engine" and mode ~= "legacy" then mode = "auto" end
    if mode == A.mode then return end
    A.mode = mode
    for obj in pairs(objects) do obj:Build() end
end

function Obj:SetPoint(...)
    self.points[#self.points + 1] = { ... }
    self.frame:SetPoint(...)
end

function Obj:ClearAllPoints()
    self.points = {}
    self.frame:ClearAllPoints()
end

function Obj:SetShown(on)
    self.shown = on and true or false
    if on then self.frame:Show() else self.frame:Hide() end
    if self.engine and self.frame.SetEnabled then pcall(self.frame.SetEnabled, self.frame, self.shown) end
end

function Obj:SetUnit(unit)
    self.unit = unit
    if self.engine then
        local ok, err = pcall(self.frame.SetUnit, self.frame, unit or "none")
        if not ok then Note("SetUnit", err) end
        ok, err = pcall(self.frame.UpdateAllAuras, self.frame)
        if not ok then Note("UpdateAllAuras", err) end
        self:AutoCheck()
        return
    end
    self.events:UnregisterAllEvents()
    if unit then
        if not pcall(self.events.RegisterUnitEvent, self.events, "UNIT_AURA", unit) then
            pcall(self.events.RegisterEvent, self.events, "UNIT_AURA")
        end
    end
    self:Refresh()
end

-- 1.0.7.32: Pruefung NUR fuer ein Feld mit Zauberliste, nur ausserhalb des
-- Kampfes: liegt einer seiner Zauber nachweislich auf der Einheit (Lua darf
-- das dann lesen) und der Container zeigt nichts, liest DIESES Feld selbst -
-- ausserhalb des Kampfes sichtbar wie bis 1.0.7.30; die anderen bleiben.
function Obj:SpellCheck()
    if self.legacy or self.spellChecked or not self.engine or not self.unit then return end
    if not (_G.C_Timer and _G.C_Timer.After) then return end
    _G.C_Timer.After(0.6, function()
        if self.legacy or self.spellChecked or not self.engine or not self.unit then return end
        if K.InCombat() or not self.frame:IsVisible() then return end
        local has = false
        local ok = pcall(function()
            for i = 1, 40 do
                local aura = AuraAt(self.unit, i, self.opts.filter)
                if not aura then break end
                local sid = K.Plain(aura.spellId)
                if not self.opts.spells or (type(sid) == "number" and self.opts.spells[sid]) then has = true break end
            end
        end)
        if not ok or not has then return end
        local _, shown = Visible(self)
        if type(shown) ~= "number" then return end
        self.spellChecked = true
        if shown > 0 then stats.spellsOk = true return end
        -- 1.0.16.4: nur vermerken, nicht umschalten (siehe AutoCheck).
        stats.spellFallback = (stats.spellFallback or 0) + 1
    end)
end

-- SELBSTHEILUNG ("Automatisch"). Nennt das Spiel fuer eine Einheit Auren,
-- und der Container zeigt einen Augenblick spaeter keine einzige, dann
-- wird das vermerkt (seit 1.0.16.4 nicht mehr umgeschaltet). Zeigt er
-- welche, ist der Weg bestaetigt und die Pruefung ruht.
-- 1.1.38.1 (Bild: "Der Container des Spiels zeigte keine Symbole, obwohl
-- das Spiel 8 Auren nennt" - einmalig): EINE Messung 0,6 s nach dem Setzen
-- der Einheit ist kein Beweis. Erst A.STRIKES in Folge zaehlen, und es steht
-- nur noch in /wcui auren - die Meldung im Chat riet zu "Selbst lesen",
-- und das ist im Kampf immer leer.
A.STRIKES, A.RECHECK = 3, 5
local verdict      -- nil = offen, "ok" oder "broken"
local strikes = 0
local pending = setmetatable({}, { __mode = "k" })
function Obj:AutoCheck()
    -- 1.0.7.33 (Spieler: Gruppenrahmen ohne Erneuerung, auch ausserhalb des
    -- Kampfes; /wcui auren: Container des Spiels): das Urteil galt fuer
    -- ALLE Symbole - zeigte EIN Container (Zielrahmen) etwas, hiess es "ok",
    -- auch fuer die Gruppenrahmen, deren Container leer blieben. Jetzt
    -- prueft jedes Symbolfeld zusaetzlich fuer sich (Obj:SpellCheck).
    if A.mode == "auto" and verdict == "ok" then return self:SpellCheck() end
    if A.mode ~= "auto" or verdict or not self.engine or not self.unit or pending[self] then return end
    -- 1.0.7.31 (Spieler: "HoTs im Kampf nicht zu sehen, ausserhalb schon"):
    -- ein Feld mit Zauberliste (HoT-Felder) zeigt mit Absicht nur seinen
    -- Zauber. Das Spiel nennt fuer "HELPFUL|PLAYER" aber jeden eigenen Buff
    -- (Seelenstaerke, Mal der Wildnis ...) - "Auren da, nichts gezeigt"
    -- hiess dann "Container kaputt", und ALLE Symbole lasen ab da selbst:
    -- im Kampf geheim, also leer. Felder mit Zauberliste urteilen nie.
    if self.opts and self.opts.spells then return self:SpellCheck() end
    if not (_G.C_Timer and _G.C_Timer.After) then return end
    pending[self] = true
    _G.C_Timer.After(0.6, function()
        pending[self] = nil
        if A.mode ~= "auto" or verdict or not self.engine or not self.unit then return end
        if not self.frame:IsVisible() then return end
        local n = ApiCount(self.unit, self.opts.filter, self.opts.exclude)
        if type(n) ~= "number" or n == 0 then return end
        local _, shown = Visible(self)
        if type(shown) ~= "number" then return end   -- nicht messbar: kein Urteil
        if shown > 0 then
            verdict = "ok"
            stats.verified = true
            return
        end
        -- 1.0.16.4 (Heiler: "im Kampf wieder keine HoTs/Debuffs, ausserhalb
        -- schon"): der Rueckfall auf "selbst lesen" hat sich zum vierten Mal
        -- falsch ausgeloest - und selbst lesen ist im Kampf immer leer. Im
        -- Modus "Automatisch" bleibt der Container jetzt stehen; das Urteil
        -- wird nur noch vermerkt (/wcui auren), umschalten geht von Hand.
        strikes = strikes + 1
        if strikes < A.STRIKES then
            _G.C_Timer.After(A.RECHECK, function() self:AutoCheck() end)
            return
        end
        verdict = "broken"
        stats.autoFallback = true
    end)
end

-- Fuer den Prueflauf.
function A._ResetVerdict()
    verdict, engineBroken, strikes = nil, false, 0
    stats.autoFallback, stats.verified = nil, nil
    for k in pairs(pending) do pending[k] = nil end
end

-- Alles neu lesen (Zielwechsel: dafuer gibt es kein UNIT_AURA).
function Obj:Refresh()
    if self.engine then
        pcall(self.frame.UpdateAllAuras, self.frame)
        self:AutoCheck()
        return
    end
    local unit, o = self.unit, self.opts
    local shown = 0
    if unit and self.shown ~= false then
        local ok, err = pcall(function()
            for i = 1, 40 do
                if shown >= o.max then break end
                local aura = AuraAt(unit, i, o.filter)
                if not aura then break end
                local want = true
                if o.spells then
                    local sid = K.Plain(aura.spellId)
                    want = type(sid) == "number" and o.spells[sid] == true
                end
                if want and o.exclude then
                    local sid = K.Plain(aura.spellId)
                    if type(sid) == "number" and o.exclude[sid] then want = false end
                end
                if want then
                shown = shown + 1
                local b = self.buttons[shown]
                if not b then
                    b = LegacyButton(self)
                    self.buttons[shown] = b
                end
                Place(self, b, shown)
                PaintLegacy(b, unit, aura)
                end
            end
        end)
        if not ok then K.Report("auren", err) end
    end
    for i = shown + 1, #self.buttons do self.buttons[i]:Hide() end
    -- Die Zahlen laufen nur, solange es etwas zu zaehlen gibt.
    self.events:SetScript("OnUpdate", (o.timer and shown > 0) and self.ticker or nil)
    if o.timer then for i = 1, shown do TickLegacy(self.buttons[i]) end end
end

--------------------------------------------------
-- Buffs mit Restzeit in Worten (Tooltip der Gruppenrahmen)
--------------------------------------------------
-- 1.1.12.0 suchte das Symbol unter dem Zeiger und dessen Aura. Das konnte im
-- Container nie gehen (geprueft am Quelltext des Spiels, 1.1.30.1): Bild und
-- Sichtbarkeit eines Knopfs setzt es ueber secretwrap, die Aura liegt in einer
-- gesperrten Tabelle. Darum die Liste der Buffs der Einheit - gelesen, wo das
-- Spiel sie offen nennt (ausserhalb des Kampfes), sonst leer, nie geraten.

-- "noch 29 Min."
function A.LongRemaining(sec)
    if type(sec) ~= "number" or sec <= 0 then return nil end
    if sec >= 3600 then
        local h, m = math.floor(sec / 3600), math.floor((sec % 3600) / 60)
        return m > 0 and string.format("noch %d Std. %d Min.", h, m) or string.format("noch %d Std.", h)
    end
    -- Aufgerundet wie die Zahl auf dem Symbol.
    if sec > 90 then return string.format("noch %d Min.", math.ceil(sec / 60)) end
    return string.format("noch %d Sek.", math.ceil(sec))
end

-- Fuellt names[i], ends[i] (GetTime-Zeit des Ablaufs) mit hoechstens max
-- Buffs, die ablaufen. Liefert die Anzahl und ob das Spiel ueberhaupt
-- geantwortet hat (false = geheim). Die Tabellen gehoeren dem Aufrufer.
-- from: so viele stehen schon drin (nichts doppelt), include: nur diese Zauber.
local function Has(names, n, name)
    for i = 1, n do if names[i] == name then return true end end
    return false
end
function A.ReadTimed(unit, filter, exclude, max, names, ends, from, include)
    local cu = _G.C_UnitAuras
    local n = from or 0
    if not (unit and cu and cu.GetAuraDataByIndex) then return n, false end
    for i = 1, 40 do
        local ok, a = pcall(cu.GetAuraDataByIndex, unit, i, filter)
        if not ok then return n, false end
        if type(a) ~= "table" or n >= max then break end
        local name, e, d, sid = K.Plain(a.name), K.Plain(a.expirationTime), K.Plain(a.duration), K.Plain(a.spellId)
        local known = type(sid) == "number"
        local skip = (exclude and known and exclude[sid]) or (include and not (known and include[sid]))
            or (from and type(name) == "string" and Has(names, n, name))
        if not skip and type(name) == "string" and type(e) == "number" and type(d) == "number" and d > 0 then
            n = n + 1
            names[n], ends[n] = name, e
        end
    end
    return n, true
end

-- Groesse, Anzahl oder Filter geaendert. Die Engine kennt fuer die Groesse
-- eines Symbols nur den Wert beim Anlegen - dann wird der Container neu
-- gebaut (selten: nur wenn jemand am Regler zieht).
function Obj:ApplyLayout(opts)
    local old = self.opts
    local new = Normalize(opts)
    self.opts = new
    if not self.engine then
        self.frame:SetSize(self:Extent())
        for _, b in ipairs(self.buttons) do
            b:SetSize(new.size, new.size)
            K.SetFont(b.count, math.max(8, math.floor(new.size * 0.5)))
            K.SetFont(b.dur, A.TimerFontSize(new.size))
            b.dur:SetShown(new.timer and true or false)
        end
        self:Refresh()
        return
    end
    if old.size == new.size and old.spacing == new.spacing and old.filter == new.filter
       and (old.glow and true or false) == (new.glow and true or false)
       and (old.small and true or false) == (new.small and true or false)
       and old.spells == new.spells and old.exclude == new.exclude
       and old.anchor == new.anchor and old.growth == new.growth and old.growthV == new.growthV
       and old.perRow == new.perRow and (old.timer and true or false) == (new.timer and true or false) then
        pcall(self.frame.SetAuraGroupMaxFrameCount, self.frame, "wc", new.max)
        return
    end
    local ok, c = pcall(BuildEngine, self)
    if not (ok and c) then
        Note("AddAuraGroup", c)
        ok, c = pcall(BuildEngine, self, true)
        if not (ok and c) then return end
    end
    self.frame:Hide()
    pcall(self.frame.SetUnit, self.frame, "none")
    self.frame = c
    -- Der neue Container steht schon mittig (BuildEngine); die Anker des
    -- Aufrufers ersetzen das, nicht ergaenzen es.
    if #self.points > 0 then c:ClearAllPoints() end
    for _, p in ipairs(self.points) do c:SetPoint(unpack(p)) end
    if self.shown == false then c:Hide() end
    self:SetUnit(self.unit)
end

--------------------------------------------------
-- BANNRING (1.0.6.20). Im Kampf gibt Forever keine Aura heraus, also kann
-- Lua den Rand eines Rahmens nicht nach einem Debuff faerben. Stattdessen
-- ein Container mit Filter "HARMFUL|RAID" (was der Spieler bannen kann) und
-- EINEM unsichtbaren Knopf, dem vier Randstreifen um den Rahmen gehoeren:
-- das Spiel zeigt den Knopf - und damit den Ring - nur, solange so ein
-- Debuff liegt, und faerbt die Streifen nach der Bannart ueber eine Kurve.
-- Technik nach VoidBox (MIT, Copyright (c) 2026 VoiD911), dort nach
-- Forever Unit Frames; hier eigener Code, Farben aus core/ui.lua.
--------------------------------------------------
A.RING_SIZE = 3
local ringCurve
local function RingCurve()
    if ringCurve then return ringCurve end
    local cu = _G.C_CurveUtil
    if not (cu and cu.CreateColorCurve and _G.CreateColor) then return nil end
    local ok, curve = pcall(cu.CreateColorCurve)
    if not ok or not curve then return nil end
    if _G.Enum and _G.Enum.LuaCurveType then pcall(curve.SetType, curve, _G.Enum.LuaCurveType.Step) end
    local G = WeintCodex.GameColors
    local D = { [1] = G.dispelMagic, [2] = G.dispelCurse, [3] = G.dispelDisease, [4] = G.dispelPoison, [9] = G.dispelEnrage }
    for _, id in ipairs({ 0, 1, 2, 3, 4, 9 }) do
        local c = D[id]
        pcall(curve.AddPoint, curve, id, c and _G.CreateColor(c[1], c[2], c[3], 1) or _G.CreateColor(0, 0, 0, 0))
    end
    ringCurve = curve
    return curve
end

function A.DispelRing(frame)
    if not A.EngineAvailable() or not RingCurve() then return nil end
    local ok, c = pcall(function()
        local box = CreateFrame("AuraContainer", nil, frame, "CustomAuraContainerTemplate")
        pcall(box.SetEditModePreviewEnabled, box, false)
        box:SetSize(1, 1)
        box:SetPoint("TOPLEFT", frame, "TOPLEFT")
        box:AddAuraGroup("wcRing", "HARMFUL|RAID", {
            maxFrameCount = 1,
            layout = { elementWidth = 1, elementHeight = 1 },
            initializeFrame = function(button)
                pcall(button.SetMouseClickEnabled, button, false)
                pcall(button.SetMouseMotionEnabled, button, false)
                local o = { customDispelColorCurve = RingCurve() }
                if _G.Enum and _G.Enum.CustomAuraButtonDispelTypeTextureStyle then
                    o.style = _G.Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
                end
                local s = A.RING_SIZE
                for side = 1, 4 do
                    local e = button:CreateTexture(nil, "OVERLAY", nil, 7)
                    e:SetColorTexture(1, 1, 1, 1)
                    if side == 1 then
                        e:SetPoint("TOPLEFT", frame, "TOPLEFT") e:SetPoint("TOPRIGHT", frame, "TOPRIGHT") e:SetHeight(s)
                    elseif side == 2 then
                        e:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT") e:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT") e:SetHeight(s)
                    elseif side == 3 then
                        e:SetPoint("TOPLEFT", frame, "TOPLEFT") e:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT") e:SetWidth(s)
                    else
                        e:SetPoint("TOPRIGHT", frame, "TOPRIGHT") e:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT") e:SetWidth(s)
                    end
                    pcall(button.AddDispelTypeTexture, button, e, o)
                end
            end,
        })
        pcall(box.SetAuraGroupMaxFrameCount, box, "wcRing", 1)
        box:SetFrameLevel((frame:GetFrameLevel() or 1) + 10)
        return box
    end)
    if not ok then Note("Bannring", c) return nil end
    stats.rings = (stats.rings or 0) + 1
    return c
end

-- Wie der Ring, aber eine Flaeche ueber dem ganzen Rahmen (1.1.11.0,
-- Spielerin: "bei einem Debuff das Spielerfenster komplett eingefaerbt -
-- blau bei Magie, gruen bei Gift, rot bei Krankheit, lila bei Fluch").
-- Eigene Kurve mit Durchsicht `alpha`; Debuffs ohne Art bleiben durch-
-- sichtig (Punkt 0). Mit filter "HARMFUL" (alle, nicht nur bannbare)
-- mehrere Knoepfe, damit ein Debuff ohne Art einen mit Art nicht verdeckt.
local fillCurves = {}
function A.FillCurve(alpha)
    alpha = math.floor((tonumber(alpha) or 40) + 0.5)
    if fillCurves[alpha] then return fillCurves[alpha] end
    local cu = _G.C_CurveUtil
    if not (cu and cu.CreateColorCurve and _G.CreateColor) then return nil end
    local ok, curve = pcall(cu.CreateColorCurve)
    if not ok or not curve then return nil end
    if _G.Enum and _G.Enum.LuaCurveType then pcall(curve.SetType, curve, _G.Enum.LuaCurveType.Step) end
    local G = WeintCodex.GameColors
    local D = { [1] = G.dispelMagic, [2] = G.dispelCurse, [3] = G.dispelDisease, [4] = G.dispelPoison, [9] = G.dispelEnrage }
    local a = alpha / 100
    for _, id in ipairs({ 0, 1, 2, 3, 4, 9 }) do
        local c = D[id]
        pcall(curve.AddPoint, curve, id, c and _G.CreateColor(c[1], c[2], c[3], a) or _G.CreateColor(0, 0, 0, 0))
    end
    fillCurves[alpha] = curve
    return curve
end

A.FILL_ALL_MAX = 4
-- frame: der Rahmen; opts.target: Flaeche dieser Region (sonst frame);
-- opts.all: alle Debuffs mit Art, nicht nur bannbare; opts.alpha: 10..80;
-- opts.level: Rahmenstufe des Behaelters (unter der Schrift).
function A.DispelFill(frame, opts)
    opts = opts or {}
    if not A.EngineAvailable() then return nil end
    local curve = A.FillCurve(opts.alpha)
    if not curve then return nil end
    local area = opts.target or frame
    local filter = opts.all and "HARMFUL" or "HARMFUL|RAID"
    local n = opts.all and A.FILL_ALL_MAX or 1
    local ok, c = pcall(function()
        local box = CreateFrame("AuraContainer", nil, frame, "CustomAuraContainerTemplate")
        pcall(box.SetEditModePreviewEnabled, box, false)
        box:SetSize(1, 1)
        box:SetPoint("TOPLEFT", frame, "TOPLEFT")
        box:AddAuraGroup("wcFill", filter, {
            maxFrameCount = n,
            layout = { elementWidth = 1, elementHeight = 1 },
            initializeFrame = function(button)
                pcall(button.SetMouseClickEnabled, button, false)
                pcall(button.SetMouseMotionEnabled, button, false)
                local o = { customDispelColorCurve = curve }
                if _G.Enum and _G.Enum.CustomAuraButtonDispelTypeTextureStyle then
                    o.style = _G.Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
                end
                local e = button:CreateTexture(nil, "ARTWORK", nil, 7)
                e:SetColorTexture(1, 1, 1, 1)
                e:SetAllPoints(area)
                pcall(button.AddDispelTypeTexture, button, e, o)
            end,
        })
        pcall(box.SetAuraGroupMaxFrameCount, box, "wcFill", n)
        box:SetFrameLevel(opts.level or ((frame:GetFrameLevel() or 1) + 2))
        return box
    end)
    if not ok then Note("Bannflaeche", c) return nil end
    stats.fills = (stats.fills or 0) + 1
    return c
end

-- Eine Flaeche, die nur bei bestimmten Debuff-ARTEN leuchtet (1.2.0.0, fuer
-- die Felder von ui/dispel.lua; Spieler: "wird im Kampf ausgestellt, erst
-- ausserhalb wieder angezeigt"). Die Art eines Debuffs ist im Kampf geheim -
-- der Behaelter des Spiels darf sie trotzdem pruefen: candidateFilters.
-- includeDispelTypes. Gezeigt wird der Knopf nur, solange so ein Debuff
-- liegt, gefaerbt ueber dieselbe Kurve wie oben.
--   types: { Magic = true, ... }; onShow: gerufen, wenn er neu erscheint
-- (fuer den Ton; ob das Spiel das im Kampf meldet, ist ungemessen).
A.MARK_GAP = 0.5      -- so lange war er weg, sonst ist es nur Neuzeichnen
function A.DispelMark(area, types, onShow)
    if not A.EngineAvailable() then return nil end
    local curve = A.FillCurve(100)
    if not curve then return nil end
    local ok, c = pcall(function()
        local box = CreateFrame("AuraContainer", nil, area, "CustomAuraContainerTemplate")
        pcall(box.SetEditModePreviewEnabled, box, false)
        box:SetSize(1, 1)
        box:SetPoint("TOPLEFT", area, "TOPLEFT")
        box:AddAuraGroup("wcMark", "HARMFUL", {
            maxFrameCount = 1,
            layout = { elementWidth = 1, elementHeight = 1 },
            candidateFilters = { includeDispelTypes = types },
            initializeFrame = function(button)
                pcall(button.SetSize, button, 1, 1)
                pcall(button.SetMouseClickEnabled, button, false)
                pcall(button.SetMouseMotionEnabled, button, false)
                local o = { customDispelColorCurve = curve }
                if _G.Enum and _G.Enum.CustomAuraButtonDispelTypeTextureStyle then
                    o.style = _G.Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
                end
                local e = button:CreateTexture(nil, "OVERLAY", nil, 7)
                e:SetColorTexture(1, 1, 1, 1)
                e:SetPoint("TOPLEFT", area, "TOPLEFT", 1, -1)
                e:SetPoint("BOTTOMRIGHT", area, "BOTTOMRIGHT", -1, 1)
                button:AddDispelTypeTexture(e, o)
                if onShow then
                    pcall(function()
                        local gone = -math.huge
                        local ear = CreateFrame("Frame", nil, button)
                        ear:SetScript("OnHide", function() gone = _G.GetTime() end)
                        ear:SetScript("OnShow", function()
                            if _G.GetTime() - gone >= A.MARK_GAP then onShow() end
                        end)
                    end)
                end
            end,
        })
        pcall(box.SetAuraGroupMaxFrameCount, box, "wcMark", 1)
        box:SetFrameLevel((area:GetFrameLevel() or 1) + 2)
        return box
    end)
    if not ok then Note("Bannfeld", c) return nil end
    stats.marks = (stats.marks or 0) + 1
    return c
end

-- Andere Arten (neuer Zauber gelernt): true, wenn der Behaelter sie annimmt.
function A.SetMarkTypes(box, types)
    if not (box and box.SetAuraGroupCandidateFilters) then return false end
    return (pcall(box.SetAuraGroupCandidateFilters, box, "wcMark", { includeDispelTypes = types }))
end

--------------------------------------------------
-- Nachsehen: was steht wirklich da? (/wcui auren)
--------------------------------------------------
-- Fuer den Beta-Client. "Keine Debuffs" hat mehrere moegliche Gruende -
-- das Spiel liefert keine, der Container legt keine Symbole an, oder er
-- legt sie an und sie sind nicht zu sehen. Diese Zeilen trennen die drei.
--------------------------------------------------

function A.Inspect()
    local out = { "Auren: Weg " .. A.mode .. " · " .. A.StatusText() }
    local target = _G.UnitExists and K.Bool(_G.UnitExists("target"), false)
    -- 1.0.7.32: HoT-Felder (Zauberliste) an Mitspielern, mit Ziel oder ohne.
    local hotFields = 0
    for obj in pairs(objects) do if obj.opts.spells then hotFields = hotFields + 1 end end
    if hotFields == 0 then out[#out + 1] = "HoT-Felder: keine eingerichtet (Gruppenrahmen → Symbole)" end
    -- 1.0.7.34: was die Gruppenrahmen selbst sagen (Quelle, HoT-Einstellung).
    local GF = WeintCodex.UIGroupFrames
    if GF and GF.DiagLine then
        local okG, line = pcall(GF.DiagLine)
        if okG and line then out[#out + 1] = line end
    end
    -- 1.1.28.0: Procs am Charakter (ui/procalert.lua).
    local PA = WeintCodex.UIProcAlert
    if PA and PA.DiagLine then
        local okP, line = pcall(PA.DiagLine)
        if okP and line then out[#out + 1] = line end
    end
    -- 1.0.7.34: jede Symbolreihe an Gruppenmitgliedern - Filter, Weg, gezeigt.
    local shownLines = 0
    for obj in pairs(objects) do
        local u = obj.unit
        if shownLines < 12 and type(u) == "string" and (u == "player" or u:find("^party") or u:find("^raid")) then
            local okL, line = pcall(function()
                local total, shown = Visible(obj)
                local said = ApiCount(u, obj.opts.filter)
                return string.format("%s [%s%s]: %s, Spiel nennt %s, gezeigt %s, Rahmen %s",
                    u, obj.opts.filter, obj.opts.spells and "+Liste" or "",
                    obj.engine and "Container" or "selbst gelesen",
                    tostring(said), type(shown) == "number" and tostring(shown) or "nicht messbar",
                    K.Bool(obj.frame.IsVisible and obj.frame:IsVisible(), false) and "sichtbar" or "unsichtbar")
            end)
            if okL then out[#out + 1] = line shownLines = shownLines + 1 end
        end
    end
    for obj in pairs(objects) do
        if obj.opts.spells and obj.unit then
            local total, shown = Visible(obj)
            local n = 0
            for _ in pairs(obj.opts.spells) do n = n + 1 end
            out[#out + 1] = string.format("HoT-Feld %s: %s, %d Zauber in der Liste, gezeigt %s" .. (obj.legacy and " (Container zeigte nichts – liest selbst, nur außerhalb des Kampfes)" or ""),
                obj.unit, obj.engine and "Container" or "alter Weg", n,
                type(shown) == "number" and tostring(shown) or "nicht messbar")
        end
    end
    if not target then
        out[#out + 1] = "Kein Ziel gewählt – mit einem Gegner als Ziel noch einmal /wcui auren."
        return out
    end
    local function Said(filter)
        local n, why = ApiCount("target", filter)
        return type(n) == "number" and tostring(n) or why
    end
    local UF = WeintCodex.UIUnitFrames
    if UF and UF.gameAuraState then out[#out + 1] = "Zielrahmen: " .. UF.gameAuraState end
    out[#out + 1] = "Das Spiel nennt am Ziel: " .. Said("HARMFUL") .. " Debuffs, davon eigene: " .. Said("HARMFUL|PLAYER")
    -- Die Plakette des Ziels, wenn sie die Symbole des Spiels traegt.
    local NP = WeintCodex.UINameplates
    if NP and NP.plates and NP.GameAuraInfo then
        for unit in pairs(NP.plates) do
            if K.Bool(_G.UnitIsUnit and _G.UnitIsUnit(unit, "target"), false) then
                local info = NP.GameAuraInfo(unit)
                if info then out[#out + 1] = "Plakette " .. unit .. ": " .. info end
            end
        end
    end
    for obj in pairs(objects) do
        local u = obj.unit
        if u and (u == "target" or K.Bool(_G.UnitIsUnit and _G.UnitIsUnit(u, "target"), false)) then
            -- Eine Zeile je Objekt; was der Client nicht beantwortet, steht
            -- als "?" da, statt die ganze Pruefung abzubrechen (6.3.0.2).
            local ok, line = pcall(function()
                local total, shown = Visible(obj)
                if type(shown) ~= "number" then
                    return string.format("%s [%s]: %s, Symbole nicht messbar (das Spiel hält sie geheim), Rahmen %s",
                        u, obj.opts.filter, obj.engine and "Container" or "alter Weg",
                        K.Bool(obj.frame.IsVisible and obj.frame:IsVisible(), false) and "sichtbar" or "unsichtbar")
                end
                local w, h = K.Plain(obj.frame:GetWidth()), K.Plain(obj.frame:GetHeight())
                local function Px(v) return type(v) == "number" and tostring(math.floor(v + 0.5)) or "?" end
                return string.format("%s [%s]: %s, %d Symbole, %d gezeigt, Rahmen %s, %sx%s",
                    u, obj.opts.filter, obj.engine and "Container" or "alter Weg", total, shown,
                    K.Bool(obj.frame.IsVisible and obj.frame:IsVisible(), false) and "sichtbar" or "unsichtbar",
                    Px(w), Px(h))
            end)
            out[#out + 1] = ok and line or (u .. ": nicht lesbar (" .. tostring(line) .. ")")
        end
    end
    return out
end

--------------------------------------------------
-- Einmal je Sitzung von selbst nachsehen (Beta)
--------------------------------------------------
-- Drei Fassungen lang blieben die Debuffs im Beta-Client unsichtbar, und
-- die Auskunft von /wcui auren kam nie an. Solange der Weg nicht
-- bestaetigt ist, schreibt WeintCodex sie deshalb EINMAL je Sitzung von
-- selbst in den Chat: vier Sekunden nach Kampfbeginn mit einem Ziel - dann
-- stehen die ersten eigenen Debuffs. A.AUTO_REPORT = false schaltet das ab,
-- sobald die Frage beantwortet ist.
--------------------------------------------------

-- Seit 6.3.0.3 aus: die Plaketten zeigen die Symbole des Spiels, und im
-- Kampf kann die Pruefung ohnehin nichts lesen. /wcui auren bleibt.
A.AUTO_REPORT = false
local reported = false
local watch = CreateFrame("Frame")
watch:RegisterEvent("PLAYER_REGEN_DISABLED")
watch:SetScript("OnEvent", K.Measured("Auren", function()
    if reported or not A.AUTO_REPORT or verdict == "ok" then return end
    if not (_G.C_Timer and _G.C_Timer.After) then return end
    _G.C_Timer.After(4, function()
        if reported or verdict == "ok" then return end
        if not K.Bool(_G.UnitExists and _G.UnitExists("target"), false) then return end
        if not K.Bool(_G.UnitCanAttack and _G.UnitCanAttack("player", "target"), false) then return end
        reported = true
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " "
            .. WeintCodex.ColorText("warning", "Auren-Prüfung") .. " (einmal je Sitzung, für die Fehlersuche – bitte als Screenshot schicken):")
        for _, line in ipairs(A.Inspect()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
    end)
end))

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/auras.lua", function() return { objects = objects, Obj = Obj, pending = pending } end)
