--------------------------------------------------
-- WeintCodex :: Oberflaeche - Schadensanzeige
--------------------------------------------------
-- Bis zu vier Fenster mit Balken: wer wie viel Schaden gemacht, geheilt,
-- erlitten hat, wer unterbrochen, gebannt hat, wer gestorben ist - jedes
-- Fenster mit eigener Messart und eigenem Zeitraum (dieser Kampf oder
-- die ganze Sitzung). Das Plus in der Kopfzeile oeffnet ein weiteres,
-- das Kreuz schliesst es wieder.
--
-- DIE ZAHLEN ZAEHLT DAS SPIEL, NICHT WEINTCODEX. Ab Client 12.0 bekommen
-- Addons kein Kampflog mehr (COMBAT_LOG_EVENT_UNFILTERED); dafuer misst
-- das Spiel selbst und reicht die Ergebnisse ueber C_DamageMeter heraus.
-- Diese Anzeige ist ein anderes Gesicht fuer dieselben Zahlen, die auch
-- Blizzards eingebaute Anzeige zeigt - dieselbe Loesung wie in
-- EllesmereUI. Die eingebaute Anzeige wird dabei ausgeblendet
-- (Spieleinstellung damageMeterEnabled = 0); die Messung laeuft weiter.
--
-- Die Werte koennen im Kampf geheim sein: Balken und Text bekommen sie
-- durchgereicht (SetValue, AbbreviateNumbers, SetFormattedText), Lua
-- rechnet nie damit.
--
-- ZAHLEN. AbbreviateNumbers ohne Einstellung gibt Werte unter 1000
-- ungerundet heraus - in 6.0.0.4 stand deshalb "387 (16.826086956522)"
-- im Fenster. Die Stufen (K, M, B, darunter ganze Zahlen) kommen jetzt
-- ueber CreateAbbreviateConfig; der Client rundet selbst, auch geheime
-- Werte.
--
-- Gibt es C_DamageMeter nicht, steht das im Fenster - keine leeren
-- Balken, keine Nullen.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIDamageMeter = {}

local DM = WeintCodex.UIDamageMeter
local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors
local KEY = "damagemeter"
local MAX_WINDOWS = 4
local MEDIA = "Interface\\AddOns\\WeintCodex\\media\\ui\\"

local defaults = {
    locked    = false,     -- 6.30.32.0: an der Kopfzeile ziehen, ohne Gestaltungsmodus
    windows   = 1,
    width     = 260,
    bars      = 8,
    barHeight = 18,
    classColor = true,
    numbers   = "both",    -- both | total | rate
    rank      = true,
    showTime  = true,
    hideBlizzard = true,
    bgAlpha   = 85,
    fitRows   = true,      -- Fenster so hoch wie die gezeigten Zeilen
    classIcons = true,     -- Klassensymbol vor dem Balken
    showPercent = true,    -- Anteil am Ganzen, wo die Zahlen offen sind
    pinSelf   = true,      -- die eigene Zeile immer zeigen (wie Details)
    reportButton = true,   -- Sprechblase in der Kopfzeile: in den Chat melden (6.9.0.8)
    reportLines  = 5,      -- so viele Plaetze werden gemeldet
    autoReset    = false,  -- 1.1.0.3: beim Betreten einer neuen Instanz leeren
    bestCompare  = true,   -- 1.1.0.3: eigener Wert gegen letzten Kampf und Bestwert
    -- 1.2.0.0 (Wunsch: "ein Upgrade fuer den Damagemeter")
    summary      = true,   -- Fusszeile unter Fenster 1: Gruppe, dein Platz, Tode
    glance       = true,   -- Tooltip: die anderen Messarten derselben Person
    specIcons    = false,  -- Symbol der Skillung statt der Klasse
    showWhen     = "always", -- always | combat | group | instance
    keepFights   = "boss", -- boss | all | off: was der Kampfbericht behaelt
    keepMax      = 30,
    -- Je Fenster Messart und Zeitraum (flach gespeichert: UIKit.Set
    -- vergleicht Tabellen nur eine Ebene tief).
    w1mode = "DamageDone",  w1session = "Current",
    w2mode = "HealingDone", w2session = "Current",
    w3mode = "DamageTaken", w3session = "Current",
    w4mode = "Interrupts",  w4session = "Overall",
}

local function Opt(k) return K.Get(KEY, k) end
local function Count() return math.max(1, math.min(MAX_WINDOWS, Opt("windows") or 1)) end

-- Die Messarten, in der Reihenfolge des Umschaltens. Was der Client
-- nicht kennt (Enum fehlt), faellt heraus.
--
-- SEIT 6.9.0.8 (Beta-Test: "es fehlt noch ein bisschen, wenn ich das mit
-- Details vergleiche"): pro Sekunde als eigene Rangliste (`perSecond`:
-- Balken und erste Zahl nach amountPerSecond, `base` ist die Messart
-- dahinter fuer die Aufschluesselung), Absorption, vermeidbarer Schaden,
-- Schaden an Gegnern - jeweils nur, wenn der Client die Messart nennt.
-- Und Bedrohung (`threat`): die zaehlt nicht C_DamageMeter, sondern das
-- Spiel je Gegner (UnitDetailedThreatSituation) - siehe "Bedrohung" unten.
local MODES = {
    { key = "DamageDone",   label = "Schaden",            rate = true },
    { key = "Dps",          label = "Schaden pro Sekunde", short = "DPS", rate = true, perSecond = true, base = "DamageDone" },
    { key = "HealingDone",  label = "Heilung",            rate = true },
    { key = "Hps",          label = "Heilung pro Sekunde", short = "HPS", rate = true, perSecond = true, base = "HealingDone" },
    { key = "Absorbs",      label = "Absorption",         short = "Absorb.", rate = true },
    { key = "DamageTaken",  label = "Erlittener Schaden", short = "Erlitten", rate = true },
    { key = "AvoidableDamageTaken", label = "Vermeidbarer Schaden", short = "Vermeidbar", rate = true },
    { key = "EnemyDamageTaken", label = "Schaden an Gegnern", short = "Gegner", rate = true },
    { key = "Interrupts",   label = "Unterbrechungen",    short = "Unterbr.", count = true },
    { key = "Dispels",      label = "Bannungen",          count = true },
    { key = "Deaths",       label = "Tode",               deaths = true },
    { key = "Threat",       label = "Bedrohung",          threat = true },
}
DM.MODES = MODES

local function Available()
    return _G.C_DamageMeter and _G.C_DamageMeter.GetCombatSessionFromType
        and _G.Enum and _G.Enum.DamageMeterType and _G.Enum.DamageMeterSessionType
        and true or false
end
DM.Available = Available

local function ThreatAvailable() return _G.UnitDetailedThreatSituation ~= nil end
DM.ThreatAvailable = ThreatAvailable

-- Ohne Enum (alter oder fremder Client) bleiben die Grundarten stehen -
-- das Fenster sagt dann selbst, dass die Messung fehlt. Die neuen Arten
-- erscheinen nur, wenn der Client sie beim Namen nennt.
local BASIC = { DamageDone = true, HealingDone = true, DamageTaken = true,
                Interrupts = true, Dispels = true, Deaths = true }
local function Modes()
    local out = {}
    local e = _G.Enum and _G.Enum.DamageMeterType
    for _, m in ipairs(MODES) do
        if m.threat then
            if ThreatAvailable() then out[#out + 1] = m end
        elseif e then
            if e[m.key] ~= nil then out[#out + 1] = m end
        elseif BASIC[m.key] then
            out[#out + 1] = m
        end
    end
    return out
end
DM.Modes = Modes

local function ModeInfo(key)
    for _, m in ipairs(MODES) do if m.key == key then return m end end
    return MODES[1]
end

--------------------------------------------------
-- Zahlen
--------------------------------------------------

local abbrevOpts
local function AbbrevOptions()
    if abbrevOpts ~= nil then return abbrevOpts or nil end
    abbrevOpts = false
    if _G.CreateAbbreviateConfig then
        local ok, cfg = pcall(_G.CreateAbbreviateConfig, {
            { breakpoint = 1000000000, abbreviation = "B", significandDivisor = 10000000, fractionDivisor = 100, abbreviationIsGlobal = false },
            { breakpoint = 1000000,    abbreviation = "M", significandDivisor = 10000,    fractionDivisor = 100, abbreviationIsGlobal = false },
            { breakpoint = 1000,       abbreviation = "K", significandDivisor = 100,      fractionDivisor = 10,  abbreviationIsGlobal = false },
            { breakpoint = 1,          abbreviation = "",  significandDivisor = 1,        fractionDivisor = 1,   abbreviationIsGlobal = false },
        })
        if ok and cfg then abbrevOpts = { config = cfg } end
    end
    return abbrevOpts or nil
end

-- Eine Zahl kurz. Offene Zahlen rechnet Lua selbst (dieselben Stufen),
-- geheime gehen an den Client.
function DM.Format(v)
    if type(v) == "nil" then return "" end
    local plain = K.Plain(v)
    if type(plain) == "number" then
        local a = math.abs(plain)
        local s
        if a >= 1e9 then s = string.format("%.2fB", plain / 1e9)
        elseif a >= 1e6 then s = string.format("%.2fM", plain / 1e6)
        elseif a >= 1e3 then s = string.format("%.1fK", plain / 1e3)
        else s = string.format("%d", math.floor(plain + 0.5)) end
        return (s:gsub("%.", ","))
    end
    local abbr = _G.AbbreviateNumbers
    if not abbr then return "" end
    local opts = AbbrevOptions()
    if opts then
        local ok, s = pcall(abbr, v, opts)
        if ok then return s end
    end
    return abbr(v)
end

-- Dauer des Kampfes: was der Client sagt, wenn es plausibel ist; fuer
-- "Aktuell" sonst die eigene Uhr ab Kampfbeginn (PLAYER_REGEN_DISABLED).
DM.combatStart, DM.combatEnd = nil, nil
function DM.FightSecs(session)
    local cdm = _G.C_DamageMeter
    if Available() and cdm.GetSessionDurationSeconds and type(session) == "string" then
        local ok, secs = pcall(cdm.GetSessionDurationSeconds, _G.Enum.DamageMeterSessionType[session])
        secs = ok and K.Plain(secs)
        -- Nur eine plausible Kampfdauer: im Beta-Test stand hier
        -- "70889:57" - der Client meldete etwas anderes als die Dauer.
        if type(secs) == "number" and secs > 0 and secs < 6 * 3600 then return secs end
    end
    if session == "Current" and DM.combatStart then
        local now = (_G.GetTime and K.Plain(_G.GetTime())) or 0
        local secs = (DM.combatEnd or now) - DM.combatStart
        if secs >= 0 and secs < 6 * 3600 then return secs end
    end
    return nil
end

local function Clock(secs)
    secs = math.floor(secs + 0.5)
    return string.format("%d:%02d", math.floor(secs / 60), secs % 60)
end

--------------------------------------------------
-- Ein Fenster
--------------------------------------------------

local windows = {}      -- [i] = Fenster
local Win = {}

local function MoverKey(i) return i == 1 and "damagemeter" or ("damagemeter" .. i) end

local function IconButton(parent, icon, tip, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(16, 16)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetAllPoints(b)
    b.tex:SetTexture(MEDIA .. icon)
    b.tex:SetVertexColor(unpack(C.textMuted))
    if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    b:SetScript("OnClick", onClick)
    b:SetScript("OnEnter", function(self)
        self.tex:SetVertexColor(unpack(C.textBright))
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(tip, 1, 1, 1)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function(self)
        self.tex:SetVertexColor(unpack(C.textMuted))
        GameTooltip:Hide()
    end)
    return b
end

local function Row(w)
    local r = CreateFrame("Frame", nil, w.frame)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
    r.icon:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
    r.bar = K.NewBar(r)
    WeintCodex.UIGlanz.Bar(r.bar, "meter")
    r.bar:SetPoint("TOPRIGHT", r, "TOPRIGHT", 0, 0)
    r.bar:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints(r.bar)
    local s = C.surface2
    r.bg:SetColorTexture(s[1], s[2], s[3], 0.8)
    -- Die eigene Zeile: ein Strich im Akzent am linken Rand ("das bist du"
    -- ist eine Auswahl, keine Wertung).
    r.own = r:CreateTexture(nil, "OVERLAY", nil, 3)
    r.own:SetPoint("TOPLEFT", r.bar, "TOPLEFT", 0, 0)
    r.own:SetPoint("BOTTOMLEFT", r.bar, "BOTTOMLEFT", 0, 0)
    r.own:SetWidth(3)
    local a = K.Highlight()
    r.own:SetColorTexture(a[1], a[2], a[3], 1)
    r.own:Hide()
    -- Maus: Aufschluesselung nach Zaubern (wie Details).
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self) DM.ShowTooltip(w, self) end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- Klick: Aufschluesselung dieses Spielers (wie Details).
    r:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" and self._src then DM.OpenBreakdown(w, self._src) end
    end)
    local host = CreateFrame("Frame", nil, r)
    host:SetAllPoints(r)
    host:SetFrameLevel((r.bar:GetFrameLevel() or 1) + 2)
    r.name = K.NewText(host, 11)
    r.name:SetPoint("LEFT", r.bar, "LEFT", 5, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.amount = K.NewText(host, 11)
    r.amount:SetPoint("RIGHT", r, "RIGHT", -4, 0)
    r.amount:SetJustifyH("RIGHT")
    r:Hide()
    return r
end

function Win:Mode() return ModeInfo(Opt("w" .. self.index .. "mode")) end
-- Zeitraum: "Current", "Overall" oder die Nummer eines frueheren Kampfes
-- (C_DamageMeter.GetAvailableCombatSessions). Fruehere Kaempfe gelten nur
-- in dieser Sitzung - gespeichert wird nur "Aktuell" oder "Gesamt".
-- "Auto" (1.2.0.0): im Kampf dieser Kampf, danach die ganze Sitzung.
function Win:Session()
    if self._sessionID then return self._sessionID end
    local v = Opt("w" .. self.index .. "session")
    if v == "Auto" then return K.InCombat() and "Current" or "Overall" end
    return v == "Overall" and "Overall" or "Current"
end
-- Was gewaehlt ist (fuer den Haken in der Liste), nicht was es gerade heisst.
function Win:SessionChoice()
    if self._sessionID then return self._sessionID end
    local v = Opt("w" .. self.index .. "session")
    return (v == "Auto" or v == "Overall") and v or "Current"
end

-- Fruehere Kaempfe, neuester zuerst. Leer, wenn der Client sie nicht nennt.
function DM.Sessions()
    local cdm = _G.C_DamageMeter
    if not (cdm and cdm.GetAvailableCombatSessions) then return {} end
    local ok, list = pcall(cdm.GetAvailableCombatSessions)
    if not ok or type(list) ~= "table" then return {} end
    local out = {}
    for i = #list, 1, -1 do
        local sess = list[i]
        local id = type(sess) == "table" and K.Plain(sess.sessionID or sess.combatSessionID) or K.Plain(sess)
        if type(id) == "number" then
            local name = type(sess) == "table" and K.Plain(sess.name) or nil
            local dur = type(sess) == "table" and K.Plain(sess.durationSeconds) or nil
            out[#out + 1] = { id = id, name = type(name) == "string" and name or nil,
                              dur = type(dur) == "number" and dur or nil }
        end
    end
    return out
end

-- Die Reihe zum Durchschalten: Aktuell, Gesamt, dann fruehere Kaempfe.
function Win:CycleSession(back)
    local seq = { "Current", "Overall" }
    for _, sess in ipairs(DM.Sessions()) do seq[#seq + 1] = sess.id end
    local cur, idx = self:Session(), 1
    for i, v in ipairs(seq) do if v == cur then idx = i end end
    idx = idx + (back and -1 or 1)
    if idx > #seq then idx = 1 elseif idx < 1 then idx = #seq end
    local v = seq[idx]
    if type(v) == "number" then
        self._sessionID = v
    else
        self._sessionID = nil
        K.Set(KEY, "w" .. self.index .. "session", v)
    end
    self:Refresh()
end

-- 1.1.0.3 (Spieler: "Vergleich & Verlauf", "Bedienung"): Linksklick auf
-- den Zeitraum oeffnet die Liste - Aktuell, Gesamt und jeder fruehere
-- Kampf mit Namen und Dauer -, statt blind durchzuschalten.
function Win:SetSession(v)
    if type(v) == "number" then
        self._sessionID = v
    else
        self._sessionID = nil
        K.Set(KEY, "w" .. self.index .. "session", v)
    end
    self:Refresh()
end

function DM.SessionItems()
    local out = { { value = "Current", text = "Dieser Kampf" }, { value = "Overall", text = "Ganze Sitzung" },
        { value = "Auto", text = "Automatisch (im Kampf dieser, danach alles)" } }
    for i, info in ipairs(DM.Sessions()) do
        local t = info.name or ("Kampf −" .. i)
        if info.dur and info.dur > 0 then t = t .. "  " .. Clock(info.dur) end
        out[#out + 1] = { value = info.id, text = t }
    end
    return out
end

function Win:SessionMenu(owner)
    local MU = _G.MenuUtil
    if not (MU and MU.CreateContextMenu) then self:CycleSession(false) return false end
    local w = self
    MU.CreateContextMenu(owner, function(_, root)
        if root.CreateTitle then root:CreateTitle("Zeitraum") end
        for i, it in ipairs(DM.SessionItems()) do
            if i == 4 and root.CreateDivider then root:CreateDivider() end
            root:CreateRadio(it.text, function() return w:SessionChoice() == it.value end,
                function() w:SetSession(it.value) end)
        end
        local DR = WeintCodex.UIDamageReport
        if DR and root.CreateButton then
            if root.CreateDivider then root:CreateDivider() end
            root:CreateButton("Kampfbericht öffnen", function() DR.Open() end)
        end
    end)
    return true
end

function Win:SessionLabel()
    local sess = self:Session()
    if sess == "Overall" then return "Gesamt" end
    if sess == "Current" then return "Aktuell" end
    for i, info in ipairs(DM.Sessions()) do
        if info.id == sess then
            if info.name then return WeintCodex.Truncate and WeintCodex.Truncate(info.name, 14) or info.name end
            return "Kampf −" .. i
        end
    end
    return "Früher"
end

-- Mindestbreite (6.10.0.0): darunter passen Titel und Zeitraum nicht neben
-- fuenf Knoepfe (DM.HeaderWidths). Aeltere, schmalere Einstellungen werden
-- beim Zeichnen auf diese Breite gehoben.
DM.MIN_WIDTH = 220
local function Width() return math.max(DM.MIN_WIDTH, Opt("width") or 260) end
DM.Width = Width

function Win:Layout()
    local w, n, h = Width(), Opt("bars"), Opt("barHeight")
    local f = self.frame
    f:SetSize(w, 24 + n * (h + 1) + 3)
    -- 6.122.2.0: folgt dem Aussehen (Holz, Transparent).
    K.LookFill(f.bg, (Opt("bgAlpha") or 85) / 100, f.edge, { C.border[1], C.border[2], C.border[3], 1 })
    for i = 1, math.max(n, #self.rows) do
        local r = self.rows[i] or Row(self)
        self.rows[i] = r
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", f, "TOPLEFT", 2, -(24 + (i - 1) * (h + 1)))
        r:SetPoint("TOPRIGHT", f, "TOPRIGHT", -2, -(24 + (i - 1) * (h + 1)))
        r:SetHeight(h)
        K.SetFont(r.name, math.max(8, math.floor(h * 0.6)))
        K.SetFont(r.amount, math.max(8, math.floor(h * 0.6)))
        r.name:SetWidth(w * 0.55)
        if i > n then r:Hide() end
    end
    self.empty:SetWidth(w - 16)
    self.close:SetShown(self.index > 1)
    self.plus:SetShown(Count() < MAX_WINDOWS)
    -- Die Knoepfe rechts reihen sich von aussen nach innen.
    local anchor, x = self.header, -4
    self.report:SetShown(Opt("reportButton") and true or false)
    local shown = 0
    for _, b in ipairs({ self.close, self.gear, self.reset, self.report, self.plus }) do
        if b:IsShown() then
            b:ClearAllPoints()
            b:SetPoint("RIGHT", anchor, anchor == self.header and "RIGHT" or "LEFT", x, 0)
            anchor, x = b, -4
            shown = shown + 1
        end
    end
    self.session:ClearAllPoints()
    self.session:SetPoint("RIGHT", anchor, anchor == self.header and "RIGHT" or "LEFT", -8, 0)
    -- Titel und Zeitraum teilen sich, was die Knoepfe uebrig lassen (6.10.0.0:
    -- vorher 150 + 70 px fest - bei 160 px Breite und fuenf Knoepfen lagen
    -- Titel, Zeitraum und Knoepfe uebereinander).
    local titleW, sessionW = DM.HeaderWidths(w, shown)
    self.session:SetWidth(sessionW)
    self.session.text:SetWidth(sessionW)
    self.session.text:SetWordWrap(false)
    self.titleButton:SetWidth(titleW)
    self.title:SetWidth(titleW)
    self.title:SetWordWrap(false)
    self._titleW, self._sessionW, self._buttons = titleW, sessionW, shown
end

-- Platz in der Kopfzeile: links 6 Rand, je Knopf 16 + 4, vor dem Zeitraum
-- 8, zwischen Titel und Zeitraum 6. Der Zeitraum gibt zuerst nach (bis 44),
-- der Titel behaelt mindestens 50 - was dann nicht passt, kuerzt die Schrift.
DM.HEADER = { left = 6, button = 20, edge = 4, gap = 8, between = 6, session = 70, sessionMin = 44, titleMin = 50 }
function DM.HeaderWidths(w, buttons)
    local H = DM.HEADER
    local free = w - 2 - H.left - H.edge - buttons * H.button - H.gap - H.between
    local sessionW = H.session
    local titleW = free - sessionW
    if titleW < 2 * H.titleMin then
        sessionW = math.max(H.sessionMin, sessionW - (2 * H.titleMin - titleW))
        titleW = free - sessionW
    end
    return math.max(H.titleMin, math.floor(titleW)), sessionW
end

-- Der Name bekommt, was die Zahl rechts uebrig laesst (6.10.0.0: vorher
-- fest 55 % - bei schmalem Fenster lag "12,3K (456)  23%" ueber dem Namen).
-- Die Breite der Zahl misst der Client; ist sie geheim, bleibt es bei 55 %.
function Win:FitName(r, iconShown)
    local w = Width()
    local aw = K.Plain(r.amount:GetStringWidth())
    local nameW
    if type(aw) == "number" and aw >= 0 then
        nameW = (w - 4) - (iconShown and (Opt("barHeight") + 1) or 0) - 5 - aw - 10
    else
        nameW = w * 0.55
    end
    r.name:SetWidth(math.max(30, math.floor(nameW)))
end

-- Anteil in Prozent - nur mit offenen Zahlen. Eine geheime Summe heisst
-- "kein Anteil", nicht 0 %.
local function Share(src, total)
    local v, t = K.Plain(src.totalAmount), K.Plain(total)
    if type(v) ~= "number" or type(t) ~= "number" or t <= 0 then return nil end
    return v / t * 100
end
DM.Share = Share

-- Welches Feld die Balkenlaenge traegt: pro Sekunde, wo die Rangliste
-- danach geht und der Client die Zahl nennt, sonst die Summe.
function DM.BarField(mode, first)
    if mode.perSecond and first and type(first.amountPerSecond) ~= "nil" then return "amountPerSecond" end
    return "totalAmount"
end

-- Wann im Kampf jemand starb ("1:23"). -1 heisst beim Client: ganze
-- Sitzung, keine Zeit - das bleibt leer, nicht 0:00.
function DM.DeathAt(src)
    local t = K.Plain(src and src.deathTimeSeconds)
    return type(t) == "number" and t >= 0 and t < 6 * 3600 and t or nil
end

local function Amount(fs, src, mode, pct)
    if mode.deaths then
        local t = DM.DeathAt(src)
        fs:SetText(t and ("nach " .. Clock(t)) or "")
        return
    end
    if type(src.totalAmount) == "nil" then fs:SetText("") return end
    local fmt = Opt("numbers")
    local rate = src.amountPerSecond
    local tail = (pct and Opt("showPercent")) and string.format("  %d%%", math.floor(pct + 0.5)) or ""
    if mode.perSecond and type(rate) ~= "nil" then
        -- Rangliste nach pro Sekunde: diese Zahl zuerst, die Summe dahinter.
        if fmt == "both" then
            fs:SetFormattedText("%s (%s)%s", DM.Format(rate), DM.Format(src.totalAmount), tail)
        else
            fs:SetFormattedText("%s%s", DM.Format(rate), tail)
        end
    elseif mode.count or type(rate) == "nil" or fmt == "total" then
        fs:SetFormattedText("%s%s", DM.Format(src.totalAmount), tail)
    elseif fmt == "rate" then
        fs:SetFormattedText("%s%s", DM.Format(rate), tail)
    else
        fs:SetFormattedText("%s (%s)%s", DM.Format(src.totalAmount), DM.Format(rate), tail)
    end
end

-- Klassensymbol aus dem Bild des Spiels (alle Klassen auf einem Blatt).
local CLASS_SHEET = "Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"
-- Skillung (1.2.0.0): specIconID ist immer geheim - durchreichen an
-- SetTexture darf man sie, ansehen nicht. Offen 0 oder nichts: Klasse.
local function SpecIcon(tex, src)
    if not Opt("specIcons") or type(src.specIconID) == "nil" or K.Plain(src.specIconID) == 0 then return false end
    if not pcall(tex.SetTexture, tex, src.specIconID) then return false end
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    tex:Show()
    return true
end
local function ClassIcon(tex, class)
    local tc = class and _G.CLASS_ICON_TCOORDS and _G.CLASS_ICON_TCOORDS[class]
    if not tc then tex:Hide() return false end
    tex:SetTexture(CLASS_SHEET)
    tex:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
    tex:Show()
    return true
end

-- Ist diese Zeile der Spieler selbst? Nur offene Werte werden verglichen.
local function IsMe(src)
    if K.Bool(src.isLocalPlayer, false) then return true end
    local g, me = K.Plain(src.sourceGUID), K.Plain(_G.UnitGUID and _G.UnitGUID("player"))
    if type(g) == "string" and type(me) == "string" then return g == me end
    return false
end
DM.IsMe = IsMe

-- Das Fenster so hoch wie das, was es zeigt (im Beta-Test: eine Zeile
-- und darunter acht leere). Fest auf "Balken" Zeilen, wenn abgeschaltet.
function Win:Fit(rows)
    local h = Opt("barHeight")
    local n = Opt("fitRows") and math.max(1, math.min(rows, Opt("bars"))) or Opt("bars")
    self.frame:SetHeight(24 + n * (h + 1) + 3 + (self:HasFoot() and DM.FOOT or 0))
end

-- Fusszeile (1.2.0.0): Gruppe, dein Platz, Tode - nur unter Fenster 1.
-- Ein Klick oeffnet den Kampfbericht.
DM.FOOT = 17
function Win:HasFoot() return self.index == 1 and Opt("summary") and true or false end

-- Der eigene Platz in einer Liste, oder nil (nicht dabei oder geheim).
function DM.MyRank(sources)
    for i, src in ipairs(sources or {}) do if DM.IsMe(src) then return i end end
    return nil
end

-- Im Kampf ist die Summe geheim: durchgereicht an SetFormattedText, nie
-- gerechnet. Pro Sekunde steht erst da, wenn die Zahlen offen sind.
function Win:PaintFoot(mode, session, sources)
    local b = self.foot
    if not b then return end
    b:SetShown(self:HasFoot())
    if not b:IsShown() then return end
    if not sources or #sources == 0 then b.text:SetText("Kampfbericht") return end
    local tail = ""
    local rank = not mode.deaths and DM.MyRank(sources)
    if rank then tail = string.format("  ·  du %d. von %d", rank, #sources) end
    local now = (_G.GetTime and K.Plain(_G.GetTime())) or 0
    if DM._test then self._dead = 1
    elseif mode.deaths then self._dead = #sources
    elseif not self._deadAt or now - self._deadAt >= 2 or self._deadOf ~= session or not K.InCombat() then
        self._deadAt, self._deadOf = now, session
        local e = _G.Enum and _G.Enum.DamageMeterType
        local ok, data
        if e and e.Deaths ~= nil then ok, data = DM.Fetch(session, "Deaths") end
        self._dead = ok and type(data) == "table" and type(data.combatSources) == "table" and #data.combatSources or nil
    end
    if self._dead then tail = tail .. "  ·  " .. (self._dead == 1 and "1 Tod" or (self._dead .. " Tode")) end
    local total, secs = self._total, DM._test and 42 or DM.FightSecs(session)
    local open = K.Plain(total)
    if mode.deaths then
        b.text:SetText("Kampfbericht" .. tail)
    elseif type(total) == "nil" then
        b.text:SetText("Gruppe –" .. tail)
    elseif mode.rate and type(open) == "number" and secs and secs > 0 and not K.InCombat() then
        b.text:SetText("Gruppe " .. DM.Format(open / secs) .. "/s" .. tail)
    else
        b.text:SetFormattedText("Gruppe %s%s", DM.Format(total), tail)
    end
end

function Win:ShowEmpty(text)
    for _, r in ipairs(self.rows) do r:Hide() end
    self.empty:SetText(text)
    self.empty:Show()
    self:PaintFoot(self:Mode(), self:Session(), nil)
    self:Fit(2)   -- zwei Zeilen Platz fuer den Satz
end

function Win:Refresh()
    local f = self.frame
    if not f:IsShown() then return end
    local mode = self:Mode()
    if mode.threat then return self:RefreshThreat(mode) end
    self.session:Show()
    local session = self:Session()
    self.session.text:SetText(self:SessionLabel())

    local title = mode.label
    if Opt("showTime") then
        -- 1.10.20.0 (Beta-Test: "keine Kampfdauer drin"): Zeit VOR dem Namen -
        -- hinten wurde sie bei schmalen Fenstern abgeschnitten -, und laeuft
        -- im Kampf mit (Takt 0,5 s).
        local secs = DM.FightSecs(session)
        if secs then title = Clock(secs) .. "  " .. title end
    end
    local ok, sources
    if DM._test then
        -- Testmodus (ui/testmode.lua): Beispielzeilen, und die Kopfzeile
        -- sagt es - Beispielzahlen duerfen nie wie gemessene aussehen.
        self.title:SetText("0:42  " .. mode.label .. "  " .. WeintCodex.ColorText("textMuted", "Beispiel"))
        ok, sources = true, DM.TEST_SOURCES
    else
        self.title:SetText(title)
        if not Available() then
            self:ShowEmpty("Die Schadensmessung des Spiels steht auf diesem Client nicht zur Verfügung.")
            return
        end
        local data
        ok, data = DM.Fetch(session, mode.key)
        sources = ok and type(data) == "table" and data.combatSources or nil
        self._total = ok and type(data) == "table" and data.totalAmount or nil
    end
    if DM._test then
        local t = 0
        for _, src in ipairs(sources) do t = t + src.totalAmount end
        self._total = t
    elseif type(self._total) == "nil" and sources then
        -- Keine Summe vom Client: selbst zusammenzaehlen, wenn alles offen ist.
        local t = 0
        for _, src in ipairs(sources) do
            local v = K.Plain(src.totalAmount)
            if type(v) ~= "number" then t = nil break end
            t = t + v
        end
        self._total = t
    end

    local n = Opt("bars")
    local count = sources and math.min(#sources, n) or 0
    -- Die eigene Zeile immer: steht man nicht unter den ersten n, nimmt
    -- sie den letzten Platz ein - mit ihrem echten Rang.
    local order = {}
    for i = 1, count do order[i] = i end
    if Opt("pinSelf") and sources and #sources > n and n > 1 then
        local mine
        for i = 1, n do if IsMe(sources[i]) then mine = i break end end
        if not mine then
            for i = n + 1, #sources do if IsMe(sources[i]) then order[n] = i break end end
        end
    end
    if count == 0 then
        self:ShowEmpty(ok and "Noch nichts gemessen." or "Die Messung hat nicht geantwortet.")
        return
    end
    self.empty:Hide()

    -- Die Liste kommt absteigend sortiert: der erste Eintrag ist der
    -- volle Balken (auch wenn Lua seinen Wert nicht sehen darf). Pro
    -- Sekunde misst der Balken pro Sekunde - sonst waere die Reihenfolge
    -- eine andere als die Laenge.
    local field = DM.BarField(mode, sources[1])
    local maxAmt = sources[1][field]
    local h = Opt("barHeight")
    for i = 1, n do
        local r = self.rows[i]
        local rank = order[i]
        local src = rank and sources[rank]
        if r and src and i <= count then
            r._src, r._rank, r._threat = src, rank, nil
            r.amount:SetTextColor(1, 1, 1, 1)
            local icon = Opt("classIcons") and (SpecIcon(r.icon, src) or ClassIcon(r.icon, K.Plain(src.classFilename)))
            if not icon then r.icon:Hide() end
            r.icon:SetWidth(h)
            r.bar:SetPoint("TOPLEFT", r, "TOPLEFT", icon and (h + 1) or 0, 0)
            r.bar:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", icon and (h + 1) or 0, 0)
            r.own:SetShown(IsMe(src))
            -- 1.1.0.3: die eigene Zeile zusaetzlich leicht heller hinterlegt.
            if IsMe(src) then r.bg:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 0.95)
            else r.bg:SetColorTexture(C.surface2[1], C.surface2[2], C.surface2[3], 0.8) end
            if mode.deaths or type(maxAmt) == "nil" then
                r.bar:SetMinMaxValues(0, 1)
                r.bar:SetValue(1)
            else
                r.bar:SetMinMaxValues(0, maxAmt)
                -- Kein `or 0`: ein Wahrheitstest auf einem geheimen Wert
                -- waere ein Fehler.
                local v = src[field]
                -- Glanz: gleitet, solange dieselbe Person in der Zeile steht;
                -- rueckt jemand anderes nach, springt sie.
                local who = K.Plain(src.name)
                if type(who) ~= "string" then who = nil end
                local snap = who == nil or r._gzWho ~= who
                r._gzWho = who
                if type(v) ~= "nil" then WeintCodex.UIGlanz.Set(r.bar, v, snap) else r.bar:SetValue(0) end
            end
            local cr, cg, cb = C.info[1], C.info[2], C.info[3]
            local class = K.Plain(src.classFilename)
            if Opt("classColor") and class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[class] then
                local cc = _G.RAID_CLASS_COLORS[class]
                cr, cg, cb = cc.r, cc.g, cc.b
            end
            K.PaintBar(r.bar, cr, cg, cb)
            if type(src.name) == "nil" then
                r.name:SetFormattedText("%d.", rank)
            elseif Opt("rank") then
                r.name:SetFormattedText("%d. %s", rank, src.name)
            else
                r.name:SetFormattedText("%s", src.name)
            end
            Amount(r.amount, src, mode, Share(src, self._total))
            self:FitName(r, icon)
            r:Show()
        elseif r then
            r._src, r._threat = nil, nil
            r:Hide()
        end
    end
    self:PaintFoot(mode, session, sources)
    self:Fit(count)
end

--------------------------------------------------
-- Bedrohung (6.9.0.8)
--------------------------------------------------
-- Wie Tiny Threat in Details: alle aus deiner Gruppe (mit Begleitern) auf
-- der Bedrohungsliste deines Ziels - ist dein Ziel freundlich, auf der
-- seines Ziels. Der Balken ist die Bedrohung, gemessen an der Grenze, ab
-- der man die Aggro zieht: voll = du ziehst sie. In Classic liegt diese
-- Grenze im Nahkampf bei 110 %, auf Distanz bei 130 % der Bedrohung
-- dessen, der den Gegner haelt; das rechnet das Spiel in den Wert
-- (scaledPercentage) schon ein, WeintCodex rechnet nichts nach.
--
-- Die Zahlen kommen vom Spiel und koennen geheim sein. Dann gehen sie nur
-- an Balken und SetFormattedText, und die Liste bleibt in der Reihenfolge
-- der Gruppe: sortieren hiesse vergleichen. Ohne Sortierung stehen keine
-- Platznummern davor - eine Reihenfolge, die niemand kennt, wird nicht
-- behauptet.
--
-- Laeuft im Kampf zweimal je Sekunde: keine Tabelle je Takt. Einheiten,
-- Eintraege und Vergleich sind einmal angelegt und werden wiederverwendet.

local SOLO_UNITS, PARTY_UNITS, RAID_UNITS = { "player", "pet" }, { "player", "pet" }, {}
for i = 1, 4 do PARTY_UNITS[#PARTY_UNITS + 1] = "party" .. i; PARTY_UNITS[#PARTY_UNITS + 1] = "partypet" .. i end
for i = 1, 40 do RAID_UNITS[#RAID_UNITS + 1] = "raid" .. i; RAID_UNITS[#RAID_UNITS + 1] = "raidpet" .. i end

local threatPool, threatList = {}, {}

-- Tank zuerst, dann nach Bedrohung. Nur mit offenen Zahlen aufgerufen.
local function ThreatOrder(a, b)
    if a.tanking ~= b.tanking then return a.tanking end
    if a.pct ~= b.pct then return a.pct > b.pct end
    return (a.rawPct or 0) > (b.rawPct or 0)
end

-- Der Gegner, dessen Liste gezeigt wird, oder nil und warum nicht.
local function Can(u)
    return K.Bool(_G.UnitExists and _G.UnitExists(u), false)
        and K.Bool(_G.UnitCanAttack and _G.UnitCanAttack("player", u), false)
end

function DM.ThreatMob()
    if not K.Bool(_G.UnitExists and _G.UnitExists("target"), false) then
        return nil, "Kein Ziel – wähle einen Gegner."
    end
    if Can("target") then return "target" end
    if Can("targettarget") then return "targettarget" end
    return nil, "Dein Ziel ist kein Gegner."
end

-- Alle aus der Gruppe auf der Liste von `mob`. Liefert die Liste und, ob
-- sie sortiert ist (alle Werte offen).
function DM.ThreatList(mob)
    wipe(threatList)
    local units = SOLO_UNITS
    if K.Bool(_G.IsInRaid and _G.IsInRaid(), false) then units = RAID_UNITS
    elseif K.Bool(_G.IsInGroup and _G.IsInGroup(), false) then units = PARTY_UNITS end
    local open = true
    for _, u in ipairs(units) do
        if K.Bool(_G.UnitExists and _G.UnitExists(u), false) then
            local ok, tanking, status, scaled, raw = pcall(_G.UnitDetailedThreatSituation, u, mob)
            local pct = ok and K.Plain(scaled)
            -- Nicht auf der Liste (nil) oder offen bei 0 ohne Aggro: weg.
            -- Geheim bleibt drin - "unbekannt" ist nicht "keine".
            if ok and type(scaled) ~= "nil" and not (type(pct) == "number" and pct <= 0 and not K.Bool(tanking, false)) then
                local e = threatPool[#threatList + 1] or {}
                threatPool[#threatList + 1] = e
                e.unit, e.scaled = u, scaled
                e.pct = type(pct) == "number" and pct or nil
                local rp = K.Plain(raw)
                e.rawPct = type(rp) == "number" and rp or nil
                e.tanking = K.Bool(tanking, false)
                local st = K.Plain(status)
                e.status = type(st) == "number" and st or nil
                e.name = _G.UnitName and _G.UnitName(u) or nil
                local class   -- nicht "_G.UnitClass and _G.UnitClass(u)": kappt auf einen Wert, die Klasse fehlte immer
                if _G.UnitClass then class = select(2, _G.UnitClass(u)) end
                e.class = K.Plain(class)
                e.me = K.Bool(_G.UnitIsUnit and _G.UnitIsUnit(u, "player"), false)
                if not e.pct then open = false end
                threatList[#threatList + 1] = e
            end
        end
    end
    if open and #threatList > 1 then table.sort(threatList, ThreatOrder) end
    return threatList, open
end

-- Beispiel fuer den Testmodus (Namen wie die Beispielzeilen, erfunden).
DM.TEST_THREAT = {
    { name = "Brunhild", class = "WARRIOR", pct = 100, scaled = 100, rawPct = 100, tanking = true, status = 3 },
    { name = "Varek",    class = "ROGUE",   pct = 84,  scaled = 84,  rawPct = 92,  status = 0, me = true },
    { name = "Tamsin",   class = "MAGE",    pct = 61,  scaled = 61,  rawPct = 79,  status = 0 },
    { name = "Orwen",    class = "HUNTER",  pct = 23,  scaled = 23,  rawPct = 30,  status = 0 },
}

-- Farbe der Zahl rechts: wer haelt (gruen, unsicher orange), wer kurz
-- davor ist (orange), sonst weiss. Dieselben Farben wie an den Plaketten.
local function ThreatColor(e)
    local GC = WeintCodex.GameColors
    if e.tanking then return e.status == 2 and GC.tankLosing or GC.tankAggro end
    if e.status == 1 or (e.pct and e.pct >= 90) then return GC.dpsNear end
    return nil
end

function Win:RefreshThreat(mode)
    self.session:Hide()
    local list, sorted, why, mob
    if DM._test then
        self.title:SetText(mode.label .. "  " .. WeintCodex.ColorText("textMuted", "Beispiel"))
        list, sorted = DM.TEST_THREAT, true
    elseif not ThreatAvailable() then
        self.title:SetText(mode.label)
        why = "Der Client nennt hier keine Bedrohung."
    else
        mob, why = DM.ThreatMob()
        local name = mob and _G.UnitName and _G.UnitName(mob)
        local plain = K.Plain(name)
        if type(plain) == "string" then
            local short = WeintCodex.Truncate and WeintCodex.Truncate(plain, 16) or plain
            self.title:SetText(mode.label .. "  " .. WeintCodex.ColorText("textMuted", short))
        elseif type(name) ~= "nil" then
            self.title:SetFormattedText("%s  %s", mode.label, name)
        else
            self.title:SetText(mode.label)
        end
        if mob then
            list, sorted = DM.ThreatList(mob)
            if #list == 0 then why = "Noch niemand aus deiner Gruppe steht auf seiner Bedrohungsliste." end
        end
    end
    if why then
        for _, r in ipairs(self.rows) do r._threat, r._src = nil, nil end
        self:ShowEmpty(why)
        return
    end
    self.empty:Hide()

    local n = Opt("bars")
    local count = math.min(#list, n)
    local order = self._threatOrder or {}
    self._threatOrder = order
    for i = 1, n do order[i] = (i <= count) and i or nil end
    if Opt("pinSelf") and #list > n and n > 1 then
        local mine
        for i = 1, n do if list[i].me then mine = i break end end
        if not mine then
            for i = n + 1, #list do if list[i].me then order[n] = i break end end
        end
    end

    local h = Opt("barHeight")
    for i = 1, n do
        local r = self.rows[i]
        local idx = order[i]
        local e = idx and list[idx]
        if r and e then
            r._src, r._threat, r._rank = nil, e, sorted and idx or nil
            local icon = Opt("classIcons") and ClassIcon(r.icon, e.class)
            if not icon then r.icon:Hide() end
            r.icon:SetWidth(h)
            r.bar:SetPoint("TOPLEFT", r, "TOPLEFT", icon and (h + 1) or 0, 0)
            r.bar:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", icon and (h + 1) or 0, 0)
            r.own:SetShown(e.me and true or false)
            r.bar:SetMinMaxValues(0, 100)
            r.bar:SetValue(e.scaled)
            local cr, cg, cb = C.info[1], C.info[2], C.info[3]
            local cc = Opt("classColor") and e.class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[e.class]
            if cc then cr, cg, cb = cc.r, cc.g, cc.b end
            K.PaintBar(r.bar, cr, cg, cb)
            if type(e.name) == "nil" then
                r.name:SetText(sorted and Opt("rank") and (idx .. ".") or "?")
            elseif sorted and Opt("rank") then
                r.name:SetFormattedText("%d. %s", idx, e.name)
            else
                r.name:SetFormattedText("%s", e.name)
            end
            if e.tanking then
                r.amount:SetText("Aggro")
            else
                r.amount:SetFormattedText("%d%%", e.scaled)
            end
            local tc = ThreatColor(e)
            if tc then r.amount:SetTextColor(tc[1], tc[2], tc[3], 1) else r.amount:SetTextColor(1, 1, 1, 1) end
            self:FitName(r, icon)
            r:Show()
        elseif r then
            r._src, r._threat = nil, nil
            r:Hide()
        end
    end
    self:Fit(count)
end

-- Tooltip einer Bedrohungszeile: was die beiden Zahlen heissen.
function DM.ShowThreatTooltip(r)
    local e = r._threat
    GameTooltip:SetOwner(r, "ANCHOR_LEFT")
    pcall(GameTooltip.SetText, GameTooltip, e.name or "?", 1, 1, 1)
    local muted = C.textMuted
    GameTooltip:AddLine("Bedrohung", muted[1], muted[2], muted[3])
    if e.tanking then
        GameTooltip:AddLine(e.status == 2 and "Hat die Aggro – aber jemand liegt darüber." or "Hat die Aggro.", 1, 1, 1, true)
    elseif not e.pct then
        GameTooltip:AddLine("Die Zahl ist gerade geheim (im Kampf) – der Balken zeigt sie trotzdem.", 1, 1, 1, true)
    else
        GameTooltip:AddDoubleLine("Bis zur Aggro", string.format("%d%%", math.floor(e.pct + 0.5)), 1, 1, 1, 1, 1, 1)
        if e.rawPct then
            GameTooltip:AddDoubleLine("Gegenüber dem Halter", string.format("%d%%", math.floor(e.rawPct + 0.5)), 1, 1, 1, 1, 1, 1)
        end
    end
    GameTooltip:AddLine("100 % heißt: diese Person zieht die Aggro. Das Spiel rechnet dabei schon ein, dass man sie im Nahkampf erst bei 110 %, auf Distanz bei 130 % der Bedrohung des Halters zieht.",
        muted[1], muted[2], muted[3], true)
    GameTooltip:Show()
end

-- Die Daten eines Zeitraums fuer eine Messart. Liefert ok, Daten.
function DM.Fetch(session, modeKey)
    local cdm, e = _G.C_DamageMeter, _G.Enum
    local mt = e.DamageMeterType[modeKey]
    if type(session) == "number" then
        if not cdm.GetCombatSessionFromID then return false, nil end
        return pcall(cdm.GetCombatSessionFromID, session, mt)
    end
    local st = e.DamageMeterSessionType[session] or e.DamageMeterSessionType.Current
    return pcall(cdm.GetCombatSessionFromType, st, mt)
end

-- Die Zauber eines Eintrags, groesste zuerst. Leer, wo der Client sie
-- nicht herausgibt.
-- 1.2.0.0: Gegner haben keine GUID, sondern eine Kreaturnummer
-- (sourceCreatureID) - ohne sie blieb "Schaden an Gegnern" immer leer.
function DM.Spells(session, modeKey, guid, creature)
    local cdm, e = _G.C_DamageMeter, _G.Enum
    if not (cdm and e and e.DamageMeterType) or (type(guid) == "nil" and type(creature) == "nil") then return {} end
    local mt = e.DamageMeterType[modeKey]
    local ok, data
    if type(session) == "number" and cdm.GetCombatSessionSourceFromID then
        ok, data = pcall(cdm.GetCombatSessionSourceFromID, session, mt, guid, creature)
    elseif type(session) == "string" and cdm.GetCombatSessionSourceFromType then
        local st = e.DamageMeterSessionType[session] or e.DamageMeterSessionType.Current
        ok, data = pcall(cdm.GetCombatSessionSourceFromType, st, mt, guid, creature)
    end
    local list = ok and type(data) == "table" and (data.combatSpells or data.spells) or nil
    return type(list) == "table" and list or {}
end

-- /wcui messung (6.30.31.0, Wunsch: "Uptimes, Crit von Faehigkeiten,
-- Durchschnitt je Faehigkeit - viel mehr zum Analysieren"). Ob Forever mehr
-- als Summen herausgibt, weiss niemand: dieser Bericht listet ALLE Felder,
-- die C_DamageMeter fuer den letzten Kampf liefert - beim Spieler, bei
-- seinem ersten Zauber und eine Ebene tiefer. Erst messen, dann bauen.
local function Fields(out, prefix, t, depth)
    if type(t) ~= "table" then return end
    local keys = {}
    for k in pairs(t) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    for _, k in ipairs(keys) do
        local v = t[k]
        local pv = K.Plain(v)
        local shown
        if K.IsSecret(v) then shown = "geheim"
        elseif type(pv) == "table" then shown = "Tabelle (" .. #pv .. ")"
        else shown = tostring(pv) end
        if #out < 90 then out[#out + 1] = prefix .. tostring(k) .. " = " .. shown end
        if type(pv) == "table" and depth < 2 and type(k) ~= "number" then
            Fields(out, prefix .. tostring(k) .. ".", pv[1] or pv, depth + 1)
        end
    end
end

function DM.FieldReport()
    local out = {}
    local cdm, e = _G.C_DamageMeter, _G.Enum
    if not (cdm and e and e.DamageMeterType) then return { "C_DamageMeter fehlt." } end
    local ok, data = DM.Fetch("Current", "DamageDone")
    if not ok or type(data) ~= "table" then return { "Kein Kampf gemessen – erst kämpfen, dann /wcui messung." } end
    local srcs = type(data.combatSources) == "table" and data.combatSources or {}
    local me
    for _, src in ipairs(srcs) do if K.Bool(src.isLocalPlayer, false) then me = src break end end
    me = me or srcs[1]
    out[#out + 1] = "Zeitraum:"
    Fields(out, "  ", { durationSeconds = data.durationSeconds, maxAmount = data.maxAmount, totalAmount = data.totalAmount }, 2)
    for k, v in pairs(data) do
        if k ~= "combatSources" then
            local pv = K.Plain(v)
            if #out < 60 then out[#out + 1] = "  [" .. tostring(k) .. "] " .. (K.IsSecret(v) and "geheim" or tostring(pv)) end
        end
    end
    if not me then out[#out + 1] = "Keine Einträge." return out end
    out[#out + 1] = "Eintrag (du):"
    Fields(out, "  ", me, 2)
    local spells = DM.Spells("Current", "DamageDone", me.sourceGUID)
    out[#out + 1] = "Erster Zauber (" .. #spells .. " Zauber):"
    Fields(out, "  ", spells[1], 0)
    if cdm.GetCombatSessionSourceFromType then
        out[#out + 1] = "Funktionen von C_DamageMeter:"
        local names = {}
        for k in pairs(cdm) do names[#names + 1] = tostring(k) end
        table.sort(names)
        out[#out + 1] = "  " .. table.concat(names, ", ")
    end
    -- 1.2.0.0: ob Forever die letzten Treffer vor einem Tod nennt, ist
    -- nicht gemessen - nach einem Kampf mit einem Tod steht es hier.
    local dok, dd = DM.Fetch("Current", "Deaths")
    local dead = dok and type(dd) == "table" and type(dd.combatSources) == "table" and dd.combatSources[1] or nil
    if not dead then
        out[#out + 1] = "Tod: niemand gestorben – Todesanalyse nicht messbar."
    else
        local id = K.Plain(dead.deathRecapID)
        out[#out + 1] = "Tod: deathRecapID = " .. tostring(id) .. ", deathTimeSeconds = " .. tostring(K.Plain(dead.deathTimeSeconds))
        local cr = _G.C_DeathRecap
        local rok, ev
        if cr and cr.GetRecapEvents and type(id) == "number" then rok, ev = pcall(cr.GetRecapEvents, id) end
        ev = rok and type(ev) == "table" and ev or {}
        out[#out + 1] = "  C_DeathRecap: " .. (cr and "da" or "fehlt") .. ", Treffer: " .. #ev
        Fields(out, "  ", ev[1], 2)
    end
    local DR = WeintCodex.UIDamageReport
    if DR then
        local sok, lines = pcall(DR.StateLines)
        for _, l in ipairs(sok and lines or { "Kampfbericht: " .. tostring(lines) }) do out[#out + 1] = l end
    end
    return out
end

-- Was C_DamageMeter je Zauber ueber die Summe hinaus nennt (gemessen
-- 6.30.33.0, /wcui messung als Jaeger): creatureName (wer ihn wirkte - der
-- Begleiter), overkillAmount, isAvoidable, isDeadly und combatSpellDetails
-- (je Ziel: unitName, amount, ...). KEINE Treffer, keine Krits, keine
-- Uptime - die gibt es nicht. Nur offene Zahlen, nichts geschaetzt.
function DM.SpellExtra(sp)
    if type(sp) ~= "table" then return end
    local muted = C.textMuted
    local who = K.Plain(sp.creatureName)
    local over = K.Plain(sp.overkillAmount)
    local total = K.Plain(sp.totalAmount)
    local lines = false
    local function Gap() if not lines then GameTooltip:AddLine(" ") lines = true end end
    if type(who) == "string" and who ~= "" then
        Gap()
        GameTooltip:AddDoubleLine("Gewirkt von", who, muted[1], muted[2], muted[3], 1, 1, 1)
    end
    if type(over) == "number" and over > 0 then
        Gap()
        local t = DM.Format(over)
        if type(total) == "number" and total > 0 then t = string.format("%s (%d%%)", t, math.floor(over / total * 100 + 0.5)) end
        GameTooltip:AddDoubleLine("Überschuss (Overkill)", t, muted[1], muted[2], muted[3], 1, 1, 1)
    end
    if K.Bool(sp.isAvoidable, false) then Gap() GameTooltip:AddLine("Vermeidbar", 1, 0.6, 0.3) end
    if K.Bool(sp.isDeadly, false) then Gap() GameTooltip:AddLine("Tödlich", 1, 0.3, 0.3) end
    local det = K.Plain(sp.combatSpellDetails)
    -- 1.2.0.0: der Client nennt EINEN Eintrag (kein Feld von Eintraegen) -
    -- mit `#det` blieb das hier immer leer.
    if type(det) == "table" and #det == 0 then det = { det } end
    if type(det) == "table" then
        local rows = {}
        for _, d in ipairs(det) do
            local n, a = K.Plain(d.unitName), K.Plain(d.amount)
            if type(n) == "string" and n ~= "" and type(a) == "number" then rows[#rows + 1] = { n, a } end
        end
        table.sort(rows, function(x, y) return x[2] > y[2] end)
        if #rows > 0 then
            Gap()
            local a = C.accent
            GameTooltip:AddLine("Beteiligt", a[1], a[2], a[3])
            for i = 1, math.min(6, #rows) do
                local t = DM.Format(rows[i][2])
                if type(total) == "number" and total > 0 then t = string.format("%s  %d%%", t, math.floor(rows[i][2] / total * 100 + 0.5)) end
                GameTooltip:AddDoubleLine(rows[i][1], t, 0.93, 0.93, 0.95, 1, 1, 1)
            end
        end
    end
end

local function SpellName(id)
    if type(id) == "nil" then return nil end
    local cs = _G.C_Spell
    if cs and cs.GetSpellName then
        local ok, n = pcall(cs.GetSpellName, id)
        if ok and type(n) ~= "nil" then return n end
    end
    if _G.GetSpellInfo then
        local ok, n = pcall(_G.GetSpellInfo, id)
        if ok and type(n) ~= "nil" then return n end
    end
    return nil
end

local function SpellIcon(id)
    local cs = _G.C_Spell
    if type(id) ~= "nil" and cs and cs.GetSpellTexture then
        local ok, t = pcall(cs.GetSpellTexture, id)
        if ok and type(t) ~= "nil" then return t end
    end
    return nil
end

DM.SpellName, DM.SpellIcon, DM.Clock = SpellName, SpellIcon, Clock

-- Tooltip einer Zeile: Summe, pro Sekunde, Anteil, dann die Zauber.
function DM.ShowTooltip(w, r)
    if r._threat then return DM.ShowThreatTooltip(r) end
    local src = r._src
    if not src then return end
    local mode = w:Mode()
    local DR = WeintCodex.UIDamageReport
    GameTooltip:SetOwner(r, "ANCHOR_LEFT")
    pcall(GameTooltip.SetText, GameTooltip, src.name or "?", 1, 1, 1)
    local muted = C.textMuted
    pcall(GameTooltip.AddLine, GameTooltip, mode.label .. " · " .. w:SessionLabel(), muted[1], muted[2], muted[3])
    if not mode.deaths then
        pcall(GameTooltip.AddDoubleLine, GameTooltip, "Gesamt", DM.Format(src.totalAmount), 1, 1, 1, 1, 1, 1)
        if mode.rate and type(src.amountPerSecond) ~= "nil" then
            pcall(GameTooltip.AddDoubleLine, GameTooltip, "Pro Sekunde", DM.Format(src.amountPerSecond), 1, 1, 1, 1, 1, 1)
        end
        local pct = Share(src, w._total)
        if pct then
            GameTooltip:AddDoubleLine("Anteil", string.format("%d%%", math.floor(pct + 0.5)), 1, 1, 1, 1, 1, 1)
        end
    end
    if mode.deaths and DR then DR.DeathTooltip(src) end
    local spells = (DM._test or mode.deaths) and {} or DM.Spells(w:Session(), mode.base or mode.key, src.sourceGUID, src.sourceCreatureID)
    if #spells > 0 then
        GameTooltip:AddLine(" ")
        for i = 1, math.min(8, #spells) do
            local sp = spells[i]
            local name = DM.SpellLabel(sp)
            local icon = SpellIcon(sp.spellID)
            local pct = Share(sp, src.totalAmount)
            local right = DM.Format(sp.totalAmount)
            if pct then right = string.format("%s  %d%%", right, math.floor(pct + 0.5)) end
            local left = name
            if type(icon) ~= "nil" and type(K.Plain(icon)) ~= "nil" then left = string.format("|T%s:14:14:0:0:64:64:5:59:5:59|t %s", tostring(icon), name) end
            pcall(GameTooltip.AddDoubleLine, GameTooltip, left, right, 0.93, 0.93, 0.95, 1, 1, 1)
        end
    elseif not mode.deaths and not DM._test then
        GameTooltip:AddLine("Zauber nennt der Client hier nicht.", muted[1], muted[2], muted[3], true)
    end
    if Opt("glance") and not mode.deaths and DR then DR.Glance(w:Session(), mode, src) end
    if IsMe(src) and not DM._test and w:Session() == "Current" then
        for _, l in ipairs(DM.CompareLines(mode.key)) do
            pcall(GameTooltip.AddDoubleLine, GameTooltip, l[1], l[2], muted[1], muted[2], muted[3], 1, 1, 1)
        end
    end
    local a = C.accent
    GameTooltip:AddLine(mode.deaths and "Klick: Todesanalyse" or "Klick: Aufschlüsselung", a[1], a[2], a[3])
    GameTooltip:Show()
end

-- Name eines Zaubers mit dem, der ihn wirkte: der Begleiter (creatureName)
-- oder - bei einem Gegner als Eintrag - der Spieler aus combatSpellDetails.
function DM.SpellUnit(sp)
    local who = K.Plain(sp and sp.creatureName)
    if type(who) == "string" and who ~= "" then return who end
    local det = K.Plain(sp and sp.combatSpellDetails)
    if type(det) == "table" then
        who = K.Plain((det[1] or det).unitName)
        if type(who) == "string" and who ~= "" then return who end
    end
    return nil
end
function DM.SpellLabel(sp)
    local label = SpellName(sp.spellID) or "?"
    local who = DM.SpellUnit(sp)
    if who and not K.IsSecret(label) then label = label .. " (" .. who .. ")" end
    return label
end

--------------------------------------------------
-- Aufschluesselung (Klick auf einen Namen, wie Details)
--------------------------------------------------
-- Ein eigenes Fenster neben der Schadensanzeige: wer, wie viel, wie viel
-- je Sekunde, welcher Anteil, welcher Rang. Oben die Messarten zum
-- Umschalten (Schaden, Heilung, erlittener Schaden ... desselben
-- Spielers), Pfeile blaettern zum naechsten Spieler der Liste. Es folgt
-- dem Takt der Anzeige, also live im Kampf. Esc oder X schliesst.
--
-- SEIT 6.6.2.1 (Beta-Test: "frei verschieben, mehr Informationen, ein
-- Vergleich, Graphen, Auren - neben den Buffs auch Bufffood, Flaeschchen"):
--   * Ziehen verschiebt das Fenster, es bleibt dann dort; Rechtsklick
--     setzt es wieder neben die Anzeige.
--   * Drei Ansichten: ZAUBER (wie bisher), VERLAUF (Wert je Sekunde ueber
--     den letzten Kampf als Saeulen) und AUREN (Buffs des Spielers).
--   * VERGLEICH: ein zweiter Spieler aus derselben Liste - Kennzahlen,
--     Zauber (zweiter Balken), Verlauf (Linie) und Auren nebeneinander.
--
-- Was der Client nicht herausgibt, steht nicht da: keine Zauber ->
-- ein Satz, keine Dauer -> kein "je Sekunde" beim Zauber. Ziele,
-- Treffer, kritische Treffer nennt C_DamageMeter nach allem, was bekannt
-- ist, nicht - deshalb gibt es sie hier nicht.

-- Breite: mindestens BD_W_MIN, sonst so breit wie die Reiter der Messarten
-- (6.9.0.8, Beta-Test: mit Absorption, vermeidbarem Schaden und Gegnern
-- liefen die Reiter rechts aus dem Fenster). BD_W ist die aktuelle Breite.
local BD_W_MIN, BD_ROW, BD_MAX = 360, 20, 12
local BD_W = BD_W_MIN
local GRAPH_H, GRAPH_COLS = 96, 48
local AURA_SIZE, AURA_GAP, AURA_MAX = 24, 3, 32
local bd

-- Dieselbe Person in einer anderen Liste: ueber die GUID, sonst den Namen.
-- Gegner (1.2.0.0) ueber ihre Kreaturnummer.
local function SameSource(a, guid, name, creature)
    local g = K.Plain(a.sourceGUID)
    if type(guid) == "string" and type(g) == "string" then return g == guid end
    local cr = K.Plain(a.sourceCreatureID)
    if type(creature) == "number" and type(cr) == "number" then return cr == creature end
    local n = K.Plain(a.name)
    return type(name) == "string" and type(n) == "string" and n == name
end

local function SessionSeconds(session)
    local cdm = _G.C_DamageMeter
    if DM._test then return 42 end
    if not (cdm and cdm.GetSessionDurationSeconds and type(session) == "string") then return nil end
    local ok, secs = pcall(cdm.GetSessionDurationSeconds, _G.Enum.DamageMeterSessionType[session])
    secs = ok and K.Plain(secs) or nil
    if type(secs) == "number" and secs > 0 and secs < 6 * 3600 then return secs end
    return nil
end

local function Now() return K.Plain(_G.GetTime and _G.GetTime()) or 0 end

local function ClassRGB(class)
    local cc = class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[class]
    if cc then return cc.r, cc.g, cc.b end
    return C.info[1], C.info[2], C.info[3]
end

--------------------------------------------------
-- Verlauf: Aufzeichnung im Kampf
--------------------------------------------------
-- C_DamageMeter nennt nur Summen, keinen Verlauf. WeintCodex liest
-- deshalb im Kampf einmal je Sekunde die Summen von Schaden und Heilung
-- und merkt sie sich; die Saeulen sind der Zuwachs je Zeitabschnitt.
-- Nur der letzte Kampf, hoechstens 30 Minuten. GEHEIME ZAHLEN lassen
-- sich nicht aufzeichnen - rechnen und vergleichen darf Lua mit ihnen
-- nicht. Gibt der Client sie im Kampf verdeckt heraus, steht das da,
-- statt eines leeren Graphen.
DM.HIST_MODES = { "DamageDone", "HealingDone" }
DM.HIST_MAX = 1800
local hist = { t = {}, v = {}, active = false }
function DM.History() return hist end

function DM.StartHistory()
    hist = { t = {}, v = {}, start = Now(), active = true, secret = false }
end
function DM.StopHistory() hist.active = false end

function DM.Sample()
    if not hist.active or not Available() or #hist.t >= DM.HIST_MAX then return end
    local i = #hist.t + 1
    hist.t[i] = Now() - (hist.start or 0)
    local e = _G.Enum and _G.Enum.DamageMeterType
    for _, mk in ipairs(DM.HIST_MODES) do
        if not e or e[mk] ~= nil then
            local ok, data = DM.Fetch("Current", mk)
            local series = hist.v[mk]
            if not series then series = {} hist.v[mk] = series end
            if ok and type(data) == "table" and type(data.combatSources) == "table" then
                for _, src in ipairs(data.combatSources) do
                    -- 6.6.2.3: der Wert wird so gemerkt, wie er kommt - auch
                    -- geheim. Rechnen laesst sich damit nicht, zeichnen schon
                    -- (DM.Cumulative). Im Beta-Client kamen die Summen im
                    -- Kampf geheim, lesbar war erst die Probe danach.
                    local v = src.totalAmount
                    if type(K.Plain(v)) ~= "number" and type(v) ~= "nil" then hist.secret = true end
                    local g = K.Plain(src.sourceGUID)
                    if type(g) ~= "string" and K.Bool(src.isLocalPlayer, false) and _G.UnitGUID then
                        g = K.Plain(_G.UnitGUID("player"))
                    end
                    if type(g) == "string" then
                        local s = series[g]
                        if not s then s = {} series[g] = s end
                        s[i] = v
                    else
                        hist.anonymous = true
                    end
                end
            end
        end
    end
end

-- Wert je Sekunde in `n` gleich langen Abschnitten des aufgezeichneten
-- Kampfes. nil, wenn es nichts gibt; sonst Liste und Dauer in Sekunden.
function DM.Rates(guid, modeKey, n)
    if DM._test then
        local out, total = {}, 0
        for _, s in ipairs(DM.TEST_SOURCES) do
            if s.name == guid then total = s.totalAmount end
        end
        for c = 1, n do out[c] = total / 42 * (0.7 + 0.3 * math.sin(c / 3 + #guid)) end
        return out, 42
    end
    local T = hist.t
    local s = type(guid) == "string" and hist.v[modeKey] and hist.v[modeKey][guid]
    if not s or #T < 2 then return nil end
    local dur = T[#T]
    if dur <= 0 then return nil end
    -- Summe zu jedem Zeitpunkt: vor dem ersten Auftauchen 0, danach der
    -- letzte bekannte Stand.
    local cum, last = {}, 0
    for i = 1, #T do
        local v = s[i]
        if type(v) ~= "nil" then
            v = K.Plain(v)
            -- Ein geheimer Wert: kein Zuwachs je Sekunde moeglich.
            if type(v) ~= "number" then return nil end
            last = v
        end
        cum[i] = last
    end
    n = math.max(1, math.min(n, #T - 1))
    -- Zwischen zwei Proben linear: die Abschnitte fallen selten genau
    -- auf eine Probe.
    local out, idx = {}, 1
    local function At(t)
        while idx < #T and T[idx + 1] <= t do idx = idx + 1 end
        if idx < #T and t > T[idx] then
            local span = T[idx + 1] - T[idx]
            if span > 0 then return cum[idx] + (cum[idx + 1] - cum[idx]) * (t - T[idx]) / span end
        end
        return cum[idx]
    end
    local prev = At(0)
    for c = 1, n do
        local t1 = dur * c / n
        local v = At(t1)
        out[c] = math.max(0, (v - prev) / (dur / n))
        prev = v
    end
    return out, dur
end

-- VERLAUF MIT GEHEIMEN ZAHLEN (6.6.2.3). Den Zuwachs je Sekunde kann Lua
-- nicht ausrechnen, wenn die Summen geheim sind - ein Balken des Spiels
-- aber kann sie zeichnen (SetMinMaxValues/SetValue nehmen geheime Werte,
-- genau wie beim Lebensbalken). Also: die SUMME zu jedem Zeitpunkt als
-- Saeule, gemessen an der letzten Summe. Die Kurve steigt, wo Schaden
-- ankam, und ist flach, wo nicht - ihre Steigung ist der Schaden je
-- Sekunde. Liefert die Werte je Spalte (roh), die letzte Summe und die Dauer.
function DM.Cumulative(guid, modeKey, n)
    local T = hist.t
    local s = type(guid) == "string" and hist.v[modeKey] and hist.v[modeKey][guid]
    if not s or #T < 1 then return nil end
    local last
    local raw = {}
    for i = 1, #T do
        if type(s[i]) ~= "nil" then last = s[i] end
        -- Vor dem ersten Auftauchen: nichts. Kein "last or 0" - auf einem
        -- geheimen Wert ist schon die Wahrheitspruefung verboten.
        if type(last) == "nil" then raw[i] = 0 else raw[i] = last end
    end
    if type(last) == "nil" then return nil end
    n = math.max(1, math.min(n, #T))
    local out = {}
    for c = 1, n do
        local idx = math.max(1, math.min(#T, math.floor(c * #T / n + 0.5)))
        out[c] = raw[idx]
    end
    return out, last, T[#T]
end

--------------------------------------------------
-- Auren: gemerkt ausserhalb des Kampfes
--------------------------------------------------
-- Im Kampf gibt der Client Addons die Auren anderer nicht heraus
-- (gemessen in 6.6.0.x). Ausserhalb liest WeintCodex die Buffs der
-- Gruppe mit, sobald sie sich aendern (gesammelt, hoechstens alle zwei
-- Sekunden) - die Aufschluesselung zeigt also den Stand VOR dem Kampf:
-- genau die Frage "hatte er Essen und Flaeschchen beim Pull?".
-- Welche Buffs Essen oder Flaeschchen sind, sagt der Client nicht, und
-- eine eigene Liste der Verbrauchsgueter von Forever gibt es nicht - es
-- stehen alle Buffs da, mit Symbol, Restzeit und Tooltip.
local auras = {}           -- [guid] = { at = Zeit, list = { { name, icon, id, exp } } }
DM.auras = auras
local dirty = {}

local function GroupUnit(unit)
    return unit == "player" or (type(unit) == "string" and (unit:find("^party%d") or unit:find("^raid%d")) and true) or false
end
DM.GroupUnit = GroupUnit

function DM.SnapAuras(unit)
    local cu = _G.C_UnitAuras
    if not (cu and cu.GetAuraDataByIndex and _G.UnitGUID) then return false end
    if _G.UnitExists and not K.Bool(_G.UnitExists(unit), false) then return false end
    local g = K.Plain(_G.UnitGUID(unit))
    if type(g) ~= "string" then return false end
    local list = {}
    for i = 1, 40 do
        local ok, a = pcall(cu.GetAuraDataByIndex, unit, i, "HELPFUL")
        if not ok or type(a) ~= "table" then break end
        local name = K.Plain(a.name)
        -- Ein geheimer Stand zaehlt nicht - der vorige bleibt.
        if type(name) ~= "string" then return false end
        local exp = K.Plain(a.expirationTime)
        list[#list + 1] = { name = name, icon = K.Plain(a.icon), id = K.Plain(a.spellId),
                            exp = type(exp) == "number" and exp or 0 }
    end
    auras[g] = { at = Now(), list = list }
    return true
end

local function GroupUnits()
    local out = { "player" }
    local raid = _G.IsInRaid and K.Bool(_G.IsInRaid(), false)
    local n = K.Plain(_G.GetNumGroupMembers and _G.GetNumGroupMembers()) or 0
    if raid then
        for i = 1, n do out[#out + 1] = "raid" .. i end
    else
        for i = 1, math.max(0, n - 1) do out[#out + 1] = "party" .. i end
    end
    return out
end

function DM.SnapAll()
    if K.InCombat() then return end
    local keep = {}
    for _, u in ipairs(GroupUnits()) do
        DM.SnapAuras(u)
        local g = _G.UnitGUID and K.Plain(_G.UnitGUID(u))
        if type(g) == "string" then keep[g] = true end
    end
    -- Wer die Gruppe verlassen hat, wird vergessen.
    for g in pairs(auras) do if not keep[g] then auras[g] = nil end end
end

local auraQueued = false
local function FlushAuras()
    auraQueued = false
    if K.InCombat() then wipe(dirty) return end
    for u in pairs(dirty) do DM.SnapAuras(u) end
    wipe(dirty)
end
function DM.AuraChanged(unit)
    if not GroupUnit(unit) or K.InCombat() then return end
    dirty[unit] = true
    if auraQueued then return end
    auraQueued = true
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(2, FlushAuras) else FlushAuras() end
end
DM.FlushAuras = FlushAuras

-- Beispielauren fuer den Testmodus (erfunden, wie die Zeilen).
DM.TEST_AURAS = {
    Varek  = { { name = "Satt", icon = 136000, id = 19705, exp = 0 }, { name = "Geschwindigkeit", icon = 136047, id = 13141, exp = 0 } },
    Tamsin = { { name = "Arkane Intelligenz", icon = 135932, id = 1459, exp = 0 } },
}

local function AurasFor(guid, name)
    if DM._test then
        local l = DM.TEST_AURAS[name]
        return l and { at = Now() - 12, list = l } or nil
    end
    return type(guid) == "string" and auras[guid] or nil
end
DM.AurasFor = AurasFor

--------------------------------------------------
-- Das Fenster
--------------------------------------------------

local function Stat(parent, label)
    local c = CreateFrame("Frame", nil, parent)
    c:SetSize((BD_W - 24) / 4, 34)
    c.value = K.NewText(c, 14)
    c.value:SetPoint("TOPLEFT", c, "TOPLEFT", 0, 0)
    c.value:SetTextColor(unpack(C.textBright))
    c.label = K.NewText(c, 10)
    c.label:SetPoint("TOPLEFT", c.value, "BOTTOMLEFT", 0, -2)
    c.label:SetTextColor(unpack(C.textDim))
    c.label:SetText(label)
    c.cmp = K.NewText(c, 10)
    c.cmp:SetPoint("TOPLEFT", c.label, "BOTTOMLEFT", 0, -2)
    c.cmp:SetWidth((BD_W - 24) / 4 - 4)
    c.cmp:SetJustifyH("LEFT")
    c.cmp:SetWordWrap(false)
    return c
end

local function SpellRow(parent)
    local r = CreateFrame("Frame", nil, parent)
    r:SetHeight(BD_ROW)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(BD_ROW, BD_ROW)
    r.icon:SetPoint("LEFT", r, "LEFT", 0, 0)
    if r.icon.SetTexCoord then r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
    r.bar = K.NewBar(r)
    r.bar:SetPoint("TOPLEFT", r, "TOPLEFT", BD_ROW + 2, 0)
    r.bar:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints(r.bar)
    local s = C.surface2
    r.bg:SetColorTexture(s[1], s[2], s[3], 0.8)
    -- Der Vergleich: ein schmaler zweiter Balken unten in der Zeile.
    r.bar2 = K.NewBar(r)
    r.bar2:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", BD_ROW + 2, 0)
    r.bar2:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
    r.bar2:SetHeight(4)
    r.bar2:SetFrameLevel((r.bar:GetFrameLevel() or 1) + 1)
    r.bar2:Hide()
    local host = CreateFrame("Frame", nil, r)
    host:SetAllPoints(r)
    host:SetFrameLevel((r.bar:GetFrameLevel() or 1) + 3)
    r.name = K.NewText(host, 11)
    r.name:SetPoint("LEFT", r.bar, "LEFT", 5, 0)
    r.name:SetPoint("RIGHT", r.bar, "RIGHT", -140, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.amount = K.NewText(host, 11)
    r.amount:SetPoint("RIGHT", r.bar, "RIGHT", -4, 0)
    r.amount:SetJustifyH("RIGHT")
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self)
        if type(self._spell) == "nil" or not GameTooltip.SetSpellByID then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        pcall(GameTooltip.SetSpellByID, GameTooltip, self._spell)
        DM.SpellExtra(self._entry)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r:Hide()
    return r
end

-- Kleiner Textknopf (Reiter, "Vergleich").
local function TextTab(parent, onClick)
    local t = CreateFrame("Button", nil, parent)
    t:SetHeight(20)
    t.text = K.NewText(t, 11)
    t.text:SetPoint("CENTER", t, "CENTER", 0, 1)
    t.line = t:CreateTexture(nil, "ARTWORK")
    t.line:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 0, 0)
    t.line:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", 0, 0)
    t.line:SetHeight(2)
    local hc = K.Highlight()
    t.line:SetColorTexture(hc[1], hc[2], hc[3], 1)
    t:SetScript("OnClick", onClick)
    return t
end

local function FitTab(t, label)
    t.text:SetText(label)
    local w = K.Plain(t.text:GetStringWidth())
    t:SetWidth((type(w) == "number" and w or 50) + 14)
end

local function Line(parent)
    local line = parent:CreateTexture(nil, "BACKGROUND")
    line:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    line:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    line:SetHeight(1)
    line:SetColorTexture(C.border[1], C.border[2], C.border[3], 1)
    return line
end

DM.VIEWS = {
    { key = "spells", label = "Zauber" },
    { key = "graph",  label = "Verlauf" },
    { key = "targets", label = "Ziele" },
    { key = "auras",  label = "Auren" },
    { key = "death",  label = "Tod" },
}

local function SavePos(f)
    local l, b = K.Plain(f:GetLeft()), K.Plain(f:GetBottom())
    if type(l) == "number" and type(b) == "number" then
        K.Set(KEY, "bdX", math.floor(l + 0.5))
        K.Set(KEY, "bdY", math.floor(b + 0.5))
    end
end

local function BuildBreakdown()
    if bd then return bd end
    local f = CreateFrame("Frame", "WeintCodexDamageBreakdown", UIParent)
    f:SetSize(BD_W, 200)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    -- Frei verschiebbar (Beta-Test 6.6.2.0); Rechtsklick: zurueck an die
    -- Anzeige.
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePos(self)
    end)
    f:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then
            K.Set(KEY, "bdX", nil)
            K.Set(KEY, "bdY", nil)
            if bd.win then DM.PlaceBreakdown(bd.win) end
        end
    end)
    f.kachel = K.Kachel(f, { shadow = 8 })
    bd = { frame = f, rows = {}, tabs = {}, views = {}, cols = {}, marks = {}, sums = {}, sums2 = {}, icons = {}, view = "spells" }

    bd.icon = f:CreateTexture(nil, "ARTWORK")
    bd.icon:SetSize(24, 24)
    bd.icon:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -12)
    bd.name = K.NewText(f, 15)
    bd.name:SetPoint("TOPLEFT", bd.icon, "TOPRIGHT", 8, 1)
    bd.name:SetPoint("RIGHT", f, "RIGHT", -170, 0)
    bd.name:SetJustifyH("LEFT")
    bd.name:SetWordWrap(false)
    bd.sub = K.NewText(f, 10)
    bd.sub:SetPoint("TOPLEFT", bd.name, "BOTTOMLEFT", 0, -2)
    bd.sub:SetTextColor(unpack(C.textMuted))

    bd.close = IconButton(f, "icon_close", "Schließen", function() f:Hide() end)
    bd.close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -10, -12)
    local function Arrow(text, tip, dir)
        local b = CreateFrame("Button", nil, f)
        b:SetSize(20, 20)
        b.text = K.NewText(b, 16)
        b.text:SetPoint("CENTER", b, "CENTER", 0, 1)
        b.text:SetText(text)
        b.text:SetTextColor(unpack(C.textMuted))
        b:SetScript("OnClick", function() DM.StepBreakdown(dir) end)
        b:SetScript("OnEnter", function(self)
            self.text:SetTextColor(unpack(C.textBright))
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(tip, 1, 1, 1)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function(self)
            self.text:SetTextColor(unpack(C.textMuted))
            GameTooltip:Hide()
        end)
        return b
    end
    bd.next = Arrow("›", "Nächster in der Liste", 1)
    bd.next:SetPoint("RIGHT", bd.close, "LEFT", -8, 0)
    bd.prev = Arrow("‹", "Voriger in der Liste", -1)
    bd.prev:SetPoint("RIGHT", bd.next, "LEFT", -2, 0)
    -- Vergleich: ein zweiter Spieler aus derselben Liste.
    bd.cmpBtn = TextTab(f, function(self) DM.CompareMenu(self) end)
    bd.cmpBtn.line:SetColorTexture(C.border[1], C.border[2], C.border[3], 1)
    bd.cmpBtn:SetPoint("RIGHT", bd.prev, "LEFT", -6, 0)
    bd.cmpBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Mit einem zweiten Spieler vergleichen", 1, 1, 1)
        GameTooltip:Show()
    end)
    bd.cmpBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Kennzahlen in einer Reihe.
    bd.stats = {}
    for i, label in ipairs({ "Gesamt", "Je Sekunde", "Anteil", "Rang" }) do
        local c = Stat(f, label)
        if i == 1 then
            c:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -48)
        else
            c:SetPoint("TOPLEFT", bd.stats[i - 1], "TOPRIGHT", 0, 0)
        end
        bd.stats[i] = c
    end

    -- Messarten als flache Reiter, darunter die Ansichten.
    bd.tabRow = CreateFrame("Frame", nil, f)
    bd.tabRow:SetHeight(20)
    Line(bd.tabRow)
    bd.viewRow = CreateFrame("Frame", nil, f)
    bd.viewRow:SetHeight(20)
    Line(bd.viewRow)
    local x = 0
    for i, v in ipairs(DM.VIEWS) do
        local t = TextTab(bd.viewRow, function(self)
            bd.view = self._view
            DM.RefreshBreakdown()
        end)
        t._view = v.key
        FitTab(t, v.label)
        t:SetPoint("LEFT", bd.viewRow, "LEFT", x, 0)
        x = x + t:GetWidth() + 4
        bd.views[i] = t
    end

    -- Ansicht Zauber
    bd.list = CreateFrame("Frame", nil, f)
    bd.list:SetHeight(BD_MAX * (BD_ROW + 2))
    for i = 1, BD_MAX do
        local r = SpellRow(bd.list)
        r:SetPoint("TOPLEFT", bd.list, "TOPLEFT", 0, -(i - 1) * (BD_ROW + 2))
        r:SetPoint("TOPRIGHT", bd.list, "TOPRIGHT", 0, -(i - 1) * (BD_ROW + 2))
        bd.rows[i] = r
    end

    -- Ansicht Verlauf
    bd.graph = CreateFrame("Frame", nil, f)
    bd.graph:SetHeight(GRAPH_H + 30)
    bd.graph.bg = bd.graph:CreateTexture(nil, "BACKGROUND")
    bd.graph.bg:SetPoint("TOPLEFT", bd.graph, "TOPLEFT", 0, -14)
    bd.graph.bg:SetPoint("TOPRIGHT", bd.graph, "TOPRIGHT", 0, -14)
    bd.graph.bg:SetHeight(GRAPH_H)
    local s2 = C.surface1
    bd.graph.bg:SetColorTexture(s2[1], s2[2], s2[3], 0.6)
    bd.graph.peak = K.NewText(bd.graph, 10)
    bd.graph.peak:SetPoint("TOPLEFT", bd.graph, "TOPLEFT", 0, 0)
    bd.graph.peak:SetTextColor(unpack(C.textMuted))
    bd.graph.legend = K.NewText(bd.graph, 10)
    bd.graph.legend:SetPoint("TOPRIGHT", bd.graph, "TOPRIGHT", 0, 0)
    bd.graph.legend:SetJustifyH("RIGHT")
    bd.graph.t0 = K.NewText(bd.graph, 10)
    bd.graph.t0:SetPoint("TOPLEFT", bd.graph.bg, "BOTTOMLEFT", 0, -3)
    bd.graph.t0:SetTextColor(unpack(C.textDim))
    bd.graph.t1 = K.NewText(bd.graph, 10)
    bd.graph.t1:SetPoint("TOPRIGHT", bd.graph.bg, "BOTTOMRIGHT", 0, -3)
    bd.graph.t1:SetTextColor(unpack(C.textDim))
    bd.graph:Hide()

    -- Ansicht Auren
    bd.auraBox = CreateFrame("Frame", nil, f)
    bd.auraBox:Hide()
    bd.auraHead = { K.NewText(bd.auraBox, 11), K.NewText(bd.auraBox, 11) }

    bd.note = K.NewText(f, 11)
    bd.note:SetJustifyH("LEFT")
    bd.note:SetWidth(BD_W - 24)
    bd.note:SetTextColor(unpack(C.textDim))

    f:SetScript("OnHide", function() bd.guid, bd.name_, bd.creature, bd.death = nil, nil, nil, nil end)
    -- Esc schliesst, wie jedes Fenster des Spiels.
    if type(_G.UISpecialFrames) == "table" then table.insert(_G.UISpecialFrames, "WeintCodexDamageBreakdown") end
    f:Hide()
    return bd
end

local function PaintTabs()
    for _, t in ipairs(bd.tabs) do
        local on = (t._mode == bd.mode)
        t.text:SetTextColor(unpack(on and C.textBright or C.textMuted))
        t.line:SetShown(on)
    end
    local x = 0
    for _, t in ipairs(bd.views) do
        local on = (t._view == bd.view)
        t.text:SetTextColor(unpack(on and C.textBright or C.textMuted))
        t.line:SetShown(on)
        -- "Tod" nur, wo ein Tod aufgeschlagen ist; "Ziele" nur, wo der
        -- Client den Schaden an Gegnern nennt.
        local show = (t._view ~= "death" or bd.death ~= nil) and (t._view ~= "targets" or DM.HasTargets())
        t:SetShown(show)
        if show then
            t:ClearAllPoints()
            t:SetPoint("LEFT", bd.viewRow, "LEFT", x, 0)
            x = x + t:GetWidth() + 4
        end
    end
end

-- Das Fenster auf Breite `w` bringen (nie schmaler als BD_W_MIN): Rahmen,
-- Kennzahlen, Hinweis. Zauber, Verlauf und Auren rechnen beim Zeichnen
-- mit BD_W.
local function ApplyWidth(w)
    w = math.max(BD_W_MIN, math.ceil(w))
    if w == BD_W then return end
    BD_W = w
    bd.frame:SetWidth(w)
    for _, c in ipairs(bd.stats) do
        c:SetSize((w - 24) / 4, 34)
        c.cmp:SetWidth((w - 24) / 4 - 4)
    end
    bd.note:SetWidth(w - 24)
end
DM.BreakdownWidth = function() return BD_W end

local function BuildTabs()
    for _, t in ipairs(bd.tabs) do t:Hide() end
    local x = 0
    local i = 0
    for _, m in ipairs(Modes()) do
        -- Pro Sekunde steht schon in Schaden/Heilung, Bedrohung ist keine
        -- Zahl eines Spielers ueber den Kampf.
        if not (m.deaths or m.perSecond or m.threat) then
            i = i + 1
            local t = bd.tabs[i]
            if not t then
                t = TextTab(bd.tabRow, function(self)
                    bd.mode = self._mode
                    DM.RefreshBreakdown()
                end)
                bd.tabs[i] = t
            end
            t._mode = m.key
            -- Kurz: "Erlittener Schaden" passt sonst nicht in die Reihe.
            FitTab(t, m.short or m.label)
            t:ClearAllPoints()
            t:SetPoint("LEFT", bd.tabRow, "LEFT", x, 0)
            x = x + t:GetWidth() + 4
            t:Show()
        end
    end
    -- Rand links und rechts je 12, hinter dem letzten Reiter kein Abstand.
    ApplyWidth(x - 4 + 24)
    PaintTabs()
end

-- Neben das Fenster, auf die Seite mit mehr Platz - ausser der Spieler
-- hat es verschoben: dann dorthin.
function DM.PlaceBreakdown(w)
    local f = bd.frame
    f:ClearAllPoints()
    local x, y = Opt("bdX"), Opt("bdY")
    if type(x) == "number" and type(y) == "number" then
        f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
        return "saved"
    end
    local wf = w.frame
    local cx = K.Plain(wf.GetCenter and select(1, wf:GetCenter()))
    local uw = K.Plain(UIParent:GetWidth())
    if type(cx) == "number" and type(uw) == "number" and cx > uw / 2 then
        f:SetPoint("BOTTOMRIGHT", wf, "BOTTOMLEFT", -10, 0)
    else
        f:SetPoint("BOTTOMLEFT", wf, "BOTTOMRIGHT", 10, 0)
    end
    return "beside"
end

-- Die Liste der aktuellen Messart (Test oder Client), mit Summe.
local function SourcesFor(session, modeKey)
    if DM._test then
        local t = 0
        for _, s in ipairs(DM.TEST_SOURCES) do t = t + s.totalAmount end
        return DM.TEST_SOURCES, t
    end
    if not Available() then return nil, nil end
    local ok, data = DM.Fetch(session, modeKey)
    if not (ok and type(data) == "table" and type(data.combatSources) == "table") then return nil, nil end
    local total = data.totalAmount
    if type(total) == "nil" then
        local t = 0
        for _, src in ipairs(data.combatSources) do
            local v = K.Plain(src.totalAmount)
            if type(v) ~= "number" then t = nil break end
            t = t + v
        end
        total = t
    end
    return data.combatSources, total
end

DM.SameSource, DM.SourcesFor = SameSource, SourcesFor
local function Find(sources, guid, name, creature)
    for i, s in ipairs(sources or {}) do
        if SameSource(s, guid, name, creature) then return s, i end
    end
    return nil, nil
end

local function SpellsOf(session, mode, src, rank)
    if not src then return {} end
    if DM._test then return DM.TEST_SPELLS[rank] or {} end
    return DM.Spells(session, mode.key, src.sourceGUID, src.sourceCreatureID)
end

-- "+12 %": A gegen B, nur mit offenen Zahlen.
local function Diff(a, b)
    a, b = K.Plain(a), K.Plain(b)
    if type(a) ~= "number" or type(b) ~= "number" or b <= 0 then return nil end
    return string.format("%+d %%", math.floor((a - b) / b * 100 + 0.5))
end
DM.Diff = Diff

-- Vergleich waehlen: alle offenen Namen der Liste ausser dem gezeigten.
function DM.CompareItems()
    local items = { { value = "", text = "Kein Vergleich" } }
    for _, s in ipairs(bd and bd.sources or {}) do
        local n = K.Plain(s.name)
        if type(n) == "string" and not SameSource(s, bd.guid, bd.name_) then
            items[#items + 1] = { value = n, text = n }
        end
    end
    return items
end

function DM.SetCompare(name)
    if not bd then return end
    if type(name) ~= "string" or name == "" then
        bd.cmp = nil
    else
        local s = Find(bd.sources, nil, name)
        local g = s and K.Plain(s.sourceGUID)
        bd.cmp = { name = name, guid = type(g) == "string" and g or nil, class = s and K.Plain(s.classFilename) }
    end
    DM.RefreshBreakdown()
end

function DM.CompareMenu(owner)
    local open = WeintCodex.OpenDropMenu
    if not (bd and open) then return end
    open(owner, DM.CompareItems(), bd.cmp and bd.cmp.name or "", function(v) DM.SetCompare(v) end, 170)
end

--------------------------------------------------
-- Die drei Ansichten
--------------------------------------------------

local function DrawSpells(session, mode, src, rank, cmpSrc, cmpRank, secs, total)
    local spells = SpellsOf(session, mode, src, rank)
    local other = cmpSrc and SpellsOf(session, mode, cmpSrc, cmpRank) or {}
    -- Vergleich: die Zauber beider, zugeordnet ueber die Zauber-ID.
    local byId, rows = {}, {}
    for _, sp in ipairs(other) do
        local id = K.Plain(sp.spellID)
        if type(id) == "number" then byId[id] = sp end
    end
    local used = {}
    for _, sp in ipairs(spells) do
        local id = K.Plain(sp.spellID)
        local b = type(id) == "number" and byId[id] or nil
        if b then used[b] = true end
        rows[#rows + 1] = { id = sp.spellID, a = sp, b = b }
    end
    if cmpSrc then
        for _, sp in ipairs(other) do
            if not used[sp] then rows[#rows + 1] = { id = sp.spellID, b = sp } end
        end
    end
    -- Gemeinsamer Massstab, wo die Zahlen offen sind; sonst jeder seinen.
    local topA = spells[1] and spells[1].totalAmount
    local topB = other[1] and other[1].totalAmount
    local pa, pb = K.Plain(topA), K.Plain(topB)
    local shared = (type(pa) == "number" and type(pb) == "number") and math.max(pa, pb) or nil
    local r, g, b = ClassRGB(src and K.Plain(src.classFilename) or bd.class)
    local r2, g2, b2 = ClassRGB(bd.cmp and bd.cmp.class)
    local shown = math.min(#rows, BD_MAX)
    for i = 1, BD_MAX do
        local row = bd.rows[i]
        local e = rows[i]
        if e and i <= shown then
            row._spell = e.id
            row._entry = e.a
            local icon = SpellIcon(e.id)
            if type(icon) ~= "nil" then row.icon:SetTexture(icon) row.icon:Show() else row.icon:Hide() end
            row.name:SetText(DM.SpellLabel(e.a or e.b or e))
            local ta = shared or topA
            if type(ta) ~= "nil" then row.bar:SetMinMaxValues(0, ta) end
            -- Geheime Werte nie in "a and b or c": ausdruecklich verzweigen.
            if e.a and type(e.a.totalAmount) ~= "nil" then row.bar:SetValue(e.a.totalAmount) else row.bar:SetValue(0) end
            K.PaintBar(row.bar, r, g, b)
            local parts
            if e.a then
                local pct = Share(e.a, src.totalAmount)
                local rate = e.a.amountPerSecond
                local v = K.Plain(e.a.totalAmount)
                local rateText
                if type(rate) ~= "nil" then rateText = DM.Format(rate)
                elseif secs and type(v) == "number" then rateText = DM.Format(v / secs) end
                parts = DM.Format(e.a.totalAmount)
                if rateText and not cmpSrc then parts = string.format("%s (%s)", parts, rateText) end
                if pct and not cmpSrc then parts = string.format("%s  %d%%", parts, math.floor(pct + 0.5)) end
            else
                parts = "–"
            end
            if cmpSrc then
                local tb = shared or topB
                if type(tb) ~= "nil" then row.bar2:SetMinMaxValues(0, tb) end
                if e.b and type(e.b.totalAmount) ~= "nil" then row.bar2:SetValue(e.b.totalAmount) else row.bar2:SetValue(0) end
                K.PaintBar(row.bar2, r2, g2, b2)
                row.bar2:Show()
                local bText = "–"
                if e.b then bText = DM.Format(e.b.totalAmount) end
                parts = string.format("%s  |  %s", parts, bText)
            else
                row.bar2:Hide()
            end
            row.amount:SetText(parts)
            row:Show()
        else
            row._spell = nil
            row._entry = nil
            row:Hide()
        end
    end
    local listH = shown * (BD_ROW + 2)
    bd.list:SetHeight(math.max(1, listH))
    local note = ""
    if not src then
        note = "In dieser Messart steht " .. (bd.name_ or "dieser Spieler") .. " nicht auf der Liste."
    elseif shown == 0 then
        note = mode.deaths and "" or "Zauber nennt der Client hier nicht."
    elseif #rows > shown then
        note = string.format("und %d weitere Zauber", #rows - shown)
    end
    if cmpSrc and not shared and shown > 0 then
        note = (note ~= "" and (note .. " · ") or "") .. "Balken je Spieler für sich skaliert – die Zahlen sind im Kampf verdeckt."
    end
    DM.lastRows = rows
    return listH, note
end

local function Column(i)
    local c = bd.cols[i]
    if not c then
        c = bd.graph:CreateTexture(nil, "ARTWORK")
        bd.cols[i] = c
    end
    return c
end
local function Mark(i)
    local m = bd.marks[i]
    if not m then
        m = bd.graph:CreateTexture(nil, "OVERLAY")
        m:SetHeight(2)
        bd.marks[i] = m
    end
    return m
end

local function DrawGraph(mode, guid, name)
    -- Im Kampf zeichnet die Aufschluesselung zweimal je Sekunde neu; der
    -- Verlauf aendert sich aber nur mit einer neuen Probe. Unveraendert:
    -- nichts neu rechnen (bis zu 1800 Proben je Spieler).
    local sig = table.concat({ tostring(mode.key), tostring(guid), tostring(name), #hist.t,
        tostring(hist.start), tostring(bd.cmp and bd.cmp.name), DM._test and "t" or "" }, "|")
    if bd._gsig == sig and bd._gres then return bd._gres[1], bd._gres[2] end
    local h, note = DM.DrawGraphNow(mode, guid, name)
    bd._gsig, bd._gres = sig, { h, note }
    return h, note
end

function DM.DrawGraphNow(mode, guid, name)
    for _, c in ipairs(bd.cols) do c:Hide() end
    for _, m in ipairs(bd.marks) do m:Hide() end
    local key = DM._test and name or guid
    local histMode = false
    for _, mk in ipairs(DM.HIST_MODES) do if mk == mode.key then histMode = true end end
    if not histMode then
        return 0, "Den Verlauf zeichnet WeintCodex für Schaden und Heilung auf."
    end
    for _, c in ipairs(bd.sums) do c:Hide() end
    for _, c in ipairs(bd.sums2) do c:Hide() end
    local rates, dur = DM.Rates(key, mode.key, GRAPH_COLS)
    if not rates then
        local sums, last, sdur = DM.Cumulative(key, mode.key, GRAPH_COLS)
        if sums then return DM.DrawSums(sums, last, sdur) end
        if hist.secret then
            return 0, "Für diesen Spieler hat WeintCodex im letzten Kampf nichts aufgezeichnet – der Client nannte ihn nicht erkennbar."
        end
        return 0, "Noch kein Verlauf – WeintCodex zeichnet ihn im nächsten Kampf auf (Schaden und Heilung, einmal je Sekunde)."
    end
    local ckey = bd.cmp and (DM._test and bd.cmp.name or bd.cmp.guid)
    local other = ckey and DM.Rates(ckey, mode.key, #rates) or nil
    local peak = 0
    for _, v in ipairs(rates) do if v > peak then peak = v end end
    for _, v in ipairs(other or {}) do if v > peak then peak = v end end
    local width = BD_W - 24
    local n = #rates
    local cw = width / n
    local r, g, b = ClassRGB(bd.class)
    for i, v in ipairs(rates) do
        local c = Column(i)
        c:ClearAllPoints()
        local h = peak > 0 and math.max(1, v / peak * (GRAPH_H - 4)) or 1
        c:SetPoint("BOTTOMLEFT", bd.graph.bg, "BOTTOMLEFT", (i - 1) * cw + 0.5, 0)
        c:SetSize(math.max(1, cw - 1), h)
        c:SetColorTexture(r, g, b, 0.85)
        c:Show()
    end
    if other then
        local r2, g2, b2 = ClassRGB(bd.cmp.class)
        for i, v in ipairs(other) do
            local m = Mark(i)
            m:ClearAllPoints()
            local y = peak > 0 and (v / peak * (GRAPH_H - 4)) or 0
            m:SetPoint("BOTTOMLEFT", bd.graph.bg, "BOTTOMLEFT", (i - 1) * cw, math.max(0, y - 1))
            m:SetWidth(math.max(1, cw))
            m:SetColorTexture(r2, g2, b2, 1)
            m:Show()
        end
    end
    bd.graph.peak:SetText("Spitze " .. DM.Format(peak) .. " je Sekunde")
    if other then
        local cr, cg, cb = ClassRGB(bd.cmp.class)
        bd.graph.legend:SetText("Linie: " .. bd.cmp.name)
        bd.graph.legend:SetTextColor(cr, cg, cb)
    else
        bd.graph.legend:SetText("")
    end
    bd.graph.t0:SetText("0:00")
    bd.graph.t1:SetText(Clock(dur))
    DM.lastRates = rates
    return GRAPH_H + 30, "Letzter aufgezeichneter Kampf, " .. n .. " Abschnitte."
end

-- Saeulen als Balken des Spiels (duerfen geheime Werte zeichnen).
local function SumBar(list, i, width)
    local b = list[i]
    if not b then
        b = K.NewBar(bd.graph)
        if b.SetOrientation then b:SetOrientation("VERTICAL") end
        list[i] = b
    end
    b:SetWidth(width)
    b:SetHeight(GRAPH_H)
    return b
end

function DM.DrawSums(sums, last, dur)
    local width = BD_W - 24
    local n = #sums
    local cw = width / n
    local ckey = bd.cmp and bd.cmp.guid
    local other = ckey and DM.Cumulative(ckey, ModeInfo(bd.mode).key, n) or nil
    local r, g, b = ClassRGB(bd.class)
    for i, v in ipairs(sums) do
        local c = SumBar(bd.sums, i, math.max(1, (other and cw / 2 or cw) - 1))
        c:ClearAllPoints()
        c:SetPoint("BOTTOMLEFT", bd.graph.bg, "BOTTOMLEFT", (i - 1) * cw + 0.5, 0)
        c:SetMinMaxValues(0, last)
        c:SetValue(v)
        K.PaintBar(c, r, g, b)
        c:Show()
    end
    if other then
        -- Derselbe Massstab (die Summe des Gezeigten): wer mehr hat, stoesst
        -- oben an.
        local r2, g2, b2 = ClassRGB(bd.cmp.class)
        for i, v in ipairs(other) do
            local c = SumBar(bd.sums2, i, math.max(1, cw / 2 - 1))
            c:ClearAllPoints()
            c:SetPoint("BOTTOMLEFT", bd.graph.bg, "BOTTOMLEFT", (i - 1) * cw + cw / 2, 0)
            c:SetMinMaxValues(0, last)
            c:SetValue(v)
            K.PaintBar(c, r2, g2, b2)
            c:Show()
        end
    end
    bd.graph.peak:SetFormattedText("Summe über den Kampf · %s", DM.Format(last))
    if other then
        local cr, cg, cb = ClassRGB(bd.cmp.class)
        bd.graph.legend:SetText("rechts: " .. bd.cmp.name)
        bd.graph.legend:SetTextColor(cr, cg, cb)
    else
        bd.graph.legend:SetText("")
    end
    bd.graph.t0:SetText("0:00")
    bd.graph.t1:SetText(Clock(dur or 0))
    DM.lastSums = sums
    return GRAPH_H + 30, "Der Client nennt die Zahlen im Kampf nur verdeckt – statt Schaden je Sekunde steht hier die Summe über den Kampf. Steil heißt viel, flach heißt nichts."
end

local function AuraIcon(i)
    local t = bd.icons[i]
    if not t then
        t = CreateFrame("Frame", nil, bd.auraBox)
        t:SetSize(AURA_SIZE, AURA_SIZE)
        t.tex = t:CreateTexture(nil, "ARTWORK")
        t.tex:SetAllPoints(t)
        if t.tex.SetTexCoord then t.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
        K.Border(t, 1, 0, 0, 0, 1, "OVERLAY")
        t.time = K.NewText(t, 9)
        t.time:SetPoint("BOTTOM", t, "BOTTOM", 0, 1)
        t:EnableMouse(true)
        t:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if type(self._id) == "number" and GameTooltip.SetSpellByID then
                pcall(GameTooltip.SetSpellByID, GameTooltip, self._id)
            else
                GameTooltip:SetText(self._name or "?", 1, 1, 1)
            end
            GameTooltip:Show()
        end)
        t:SetScript("OnLeave", function() GameTooltip:Hide() end)
        bd.icons[i] = t
    end
    return t
end

local function Remaining(exp)
    if type(exp) ~= "number" or exp <= 0 then return "" end
    local left = exp - Now()
    if left <= 0 then return "–" end
    if left >= 3600 then return math.floor(left / 3600) .. "h" end
    if left >= 60 then return math.floor(left / 60) .. "m" end
    return math.floor(left) .. "s"
end

local function DrawAuras()
    for _, t in ipairs(bd.icons) do t:Hide() end
    local people = { { guid = bd.guid, name = bd.name_ or "?", class = bd.class } }
    if bd.cmp then people[2] = bd.cmp end
    local perRow = math.floor((BD_W - 24 + AURA_GAP) / (AURA_SIZE + AURA_GAP))
    local y, n, any = 0, 0, false
    for pi, p in ipairs(people) do
        local head = bd.auraHead[pi]
        local snap = AurasFor(p.guid, p.name)
        head:ClearAllPoints()
        head:SetPoint("TOPLEFT", bd.auraBox, "TOPLEFT", 0, -y)
        local r, g, b = ClassRGB(p.class)
        head:SetTextColor(r, g, b)
        if snap then
            any = true
            local ago = math.max(0, Now() - (snap.at or 0))
            head:SetText(string.format("%s · %d Buffs · Stand vor %s", p.name, #snap.list, Clock(ago)))
            y = y + 18
            local list = snap.list
            for i = 1, math.min(#list, AURA_MAX) do
                n = n + 1
                local t = AuraIcon(n)
                local col, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", bd.auraBox, "TOPLEFT", col * (AURA_SIZE + AURA_GAP), -(y + row * (AURA_SIZE + AURA_GAP)))
                local a = list[i]
                t.tex:SetTexture(a.icon)
                t._id, t._name = a.id, a.name
                t.time:SetText(Remaining(a.exp))
                t:Show()
            end
            local rows = math.ceil(math.min(#list, AURA_MAX) / perRow)
            y = y + rows * (AURA_SIZE + AURA_GAP) + 8
        else
            head:SetText(p.name .. " · keine Auren gemerkt")
            y = y + 22
        end
        head:Show()
    end
    for pi = #people + 1, #bd.auraHead do bd.auraHead[pi]:Hide() end
    bd.auraBox:SetHeight(math.max(1, y))
    local note = "Alle Buffs – auch Essen und Fläschchen – so, wie WeintCodex sie zuletzt außerhalb des Kampfes gesehen hat. Im Kampf gibt der Client die Auren anderer nicht heraus."
    if not any then
        note = "Auren merkt sich WeintCodex außerhalb des Kampfes bei Spielern deiner Gruppe."
    end
    return y, note
end

function DM.RefreshBreakdown()
    if not (bd and bd.frame:IsShown() and bd.win) then return end
    local w = bd.win
    local session = w:Session()
    local mode = ModeInfo(bd.mode)
    PaintTabs()
    local sources, total = SourcesFor(session, mode.key)
    local src, rank = Find(sources, bd.guid, bd.name_, bd.creature)
    bd.sources, bd.rank = sources, rank
    local cmpSrc, cmpRank
    if bd.cmp then cmpSrc, cmpRank = Find(sources, bd.cmp.guid, bd.cmp.name) end

    -- Kopf
    local class = src and K.Plain(src.classFilename) or bd.class
    bd.class = class
    if not ClassIcon(bd.icon, class) then bd.icon:Hide() end
    if src and type(src.name) ~= "nil" then bd.name:SetFormattedText("%s", src.name)
    elseif bd.name_ then bd.name:SetText(bd.name_) end
    local cc = class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[class]
    if cc then bd.name:SetTextColor(cc.r, cc.g, cc.b) else bd.name:SetTextColor(unpack(C.textBright)) end
    bd.sub:SetText(mode.label .. " · " .. w:SessionLabel() .. (DM._test and "  ·  Beispiel" or ""))
    if bd.cmp then
        FitTab(bd.cmpBtn, "vs " .. (WeintCodex.Truncate and WeintCodex.Truncate(bd.cmp.name, 10) or bd.cmp.name))
        bd.cmpBtn.text:SetTextColor(ClassRGB(bd.cmp.class))
    else
        FitTab(bd.cmpBtn, "Vergleich")
        bd.cmpBtn.text:SetTextColor(unpack(C.textMuted))
    end

    -- Kennzahlen
    local st = bd.stats
    local function Fill(s, list, r)
        if not s then return { "–", "–", "–", "–" } end
        local rate = "–"
        if mode.rate and type(s.amountPerSecond) ~= "nil" then rate = DM.Format(s.amountPerSecond) end
        local pct = Share(s, total)
        return { DM.Format(s.totalAmount), rate, pct and string.format("%d%%", math.floor(pct + 0.5)) or "–",
                 r and string.format("%d / %d", r, #list) or "–" }
    end
    local va = Fill(src, sources or {}, rank)
    for i = 1, 4 do st[i].value:SetText(va[i]) end
    local statsH = 36
    if bd.cmp then
        statsH = 50
        local vb = Fill(cmpSrc, sources or {}, cmpRank)
        local diffs = { src and cmpSrc and Diff(src.totalAmount, cmpSrc.totalAmount),
                        src and cmpSrc and mode.rate and Diff(src.amountPerSecond, cmpSrc.amountPerSecond) }
        local r2, g2, b2 = ClassRGB(bd.cmp.class)
        for i = 1, 4 do
            st[i].cmp:SetText("vs " .. vb[i] .. (diffs[i] and ("  " .. diffs[i]) or ""))
            st[i].cmp:SetTextColor(r2, g2, b2)
            st[i].cmp:Show()
        end
    else
        for i = 1, 4 do st[i].cmp:Hide() end
    end

    -- Reiter unter den Kennzahlen
    local top = 48 + statsH + 6
    bd.tabRow:ClearAllPoints()
    bd.tabRow:SetPoint("TOPLEFT", bd.frame, "TOPLEFT", 12, -top)
    bd.tabRow:SetPoint("TOPRIGHT", bd.frame, "TOPRIGHT", -12, -top)
    bd.viewRow:ClearAllPoints()
    bd.viewRow:SetPoint("TOPLEFT", bd.tabRow, "BOTTOMLEFT", 0, -4)
    bd.viewRow:SetPoint("TOPRIGHT", bd.tabRow, "BOTTOMRIGHT", 0, -4)
    local contentTop = top + 20 + 4 + 20 + 8

    local box, h, note
    bd.list:Hide() bd.graph:Hide() bd.auraBox:Hide()
    if bd.view == "graph" then
        box = bd.graph
        h, note = DrawGraph(mode, bd.guid, bd.name_)
    elseif bd.view == "auras" then
        box = bd.auraBox
        h, note = DrawAuras()
    elseif bd.view == "targets" then
        box = bd.list
        h, note = DM.DrawTargets(session, mode, src)
    elseif bd.view == "death" and bd.death then
        box = bd.list
        h, note = DM.DrawDeath(bd.death)
    else
        box = bd.list
        h, note = DrawSpells(session, mode, src, rank, cmpSrc, cmpRank, SessionSeconds(session), total)
    end
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", bd.frame, "TOPLEFT", 12, -contentTop)
    box:SetPoint("TOPRIGHT", bd.frame, "TOPRIGHT", -12, -contentTop)
    if h > 0 then box:Show() end
    bd.note:ClearAllPoints()
    bd.note:SetPoint("TOPLEFT", bd.frame, "TOPLEFT", 12, -(contentTop + h + (h > 0 and 6 or 0)))
    bd.note:SetText(note or "")
    local noteH = 0
    if (note or "") ~= "" then
        local lines = math.ceil(((WeintCodex.Utf8Len and WeintCodex.Utf8Len(note)) or #note) / math.floor((BD_W - 24) / 5.8))
        noteH = 14 * math.max(1, lines) + 4
    end
    bd.frame:SetHeight(contentTop + h + noteH + 14)
    bd.prev:SetShown(rank ~= nil and rank > 1)
    bd.next:SetShown(rank ~= nil and sources ~= nil and rank < #sources)
end

-- Einen Spieler aufschluesseln. Noch einmal auf denselben: zu.
function DM.OpenBreakdown(w, src)
    if not src then return end
    BuildBreakdown()
    local guid, name = K.Plain(src.sourceGUID), K.Plain(src.name)
    if type(guid) ~= "string" then guid = nil end
    if type(name) ~= "string" then name = nil end
    local wm = w:Mode()
    local creature = K.Plain(src.sourceCreatureID)
    if type(creature) ~= "number" then creature = nil end
    if bd.frame:IsShown() and bd.win == w and SameSource(src, bd.guid, bd.name_, bd.creature)
        and (not wm.deaths or (bd.death and bd.death.id == K.Plain(src.deathRecapID) and bd.death.at == DM.DeathAt(src))) then
        bd.frame:Hide()
        return
    end
    bd.win, bd.guid, bd.name_, bd.creature = w, guid, name, creature
    bd.class = K.Plain(src.classFilename)
    bd.mode = wm.base or wm.key
    -- 1.2.0.0: ein Klick auf einen Tod zeigt den Tod, nicht den Schaden.
    bd.death = nil
    if wm.deaths then
        bd.mode = "DamageTaken"
        bd.death = { src = src, id = K.Plain(src.deathRecapID), at = DM.DeathAt(src) }
        bd.view = "death"
    elseif bd.view == "death" then
        bd.view = "spells"
    end
    -- Der Vergleich gilt einem Paar; wer jemand Neues aufschlaegt, faengt
    -- ohne an - ausser er schlaegt den Verglichenen selbst auf.
    if bd.cmp and SameSource(src, bd.cmp.guid, bd.cmp.name) then bd.cmp = nil end
    BuildTabs()
    DM.PlaceBreakdown(w)
    bd.frame:Show()
    DM.RefreshBreakdown()
end

-- Zum naechsten oder vorigen Spieler der Liste.
function DM.StepBreakdown(dir)
    if not (bd and bd.sources and bd.rank) then return end
    local s = bd.sources[bd.rank + dir]
    if not s then return end
    local guid, name = K.Plain(s.sourceGUID), K.Plain(s.name)
    bd.guid = type(guid) == "string" and guid or nil
    bd.name_ = type(name) == "string" and name or nil
    bd.class = K.Plain(s.classFilename)
    local cr = K.Plain(s.sourceCreatureID)
    bd.creature = type(cr) == "number" and cr or nil
    bd.death = nil
    if bd.view == "death" then bd.view = "spells" end
    if bd.cmp and SameSource(s, bd.cmp.guid, bd.cmp.name) then bd.cmp = nil end
    DM.RefreshBreakdown()
end

function DM.Breakdown() return bd end

function Win:CycleMode(back)
    local list = Modes()
    local cur = self:Mode().key
    local idx = 1
    for i, m in ipairs(list) do if m.key == cur then idx = i end end
    idx = idx + (back and -1 or 1)
    if idx > #list then idx = 1 elseif idx < 1 then idx = #list end
    K.Set(KEY, "w" .. self.index .. "mode", list[idx].key)
    self:Refresh()
end

-- 6.26.5.0 (Beta-Test: "direkt eine Kategorie per Dropdown statt durch
-- alle durchzuklicken"): Linksklick auf den Titel oeffnet die Liste der
-- Messarten (Menue des Spiels, MenuUtil). Ohne MenuUtil weiter wie vorher.
function Win:SetMode(key)
    K.Set(KEY, "w" .. self.index .. "mode", key)
    self:Refresh()
end

function Win:ModeMenu(owner)
    local MU = _G.MenuUtil
    if not (MU and MU.CreateContextMenu) then self:CycleMode(false) return false end
    local w = self
    MU.CreateContextMenu(owner, function(_, root)
        if root.CreateTitle then root:CreateTitle("Messart") end
        for _, m in ipairs(Modes()) do
            root:CreateRadio(m.label, function() return w:Mode().key == m.key end,
                function() w:SetMode(m.key) end)
        end
    end)
    return true
end

function DM.ResetAll()
    local cdm = _G.C_DamageMeter
    if cdm and cdm.ResetAllCombatSessions then pcall(cdm.ResetAllCombatSessions) end
    for _, w in pairs(windows) do w._sessionID = nil end
    DM.Refresh()
end

-- true = jetzt leeren (zweiter Klick); sonst scharf schalten und warnen.
function DM.ArmReset(b)
    local now = (_G.GetTime and K.Plain(_G.GetTime())) or 0
    if b._armedAt and now - b._armedAt <= 3 then
        b._armedAt = nil
        b.tex:SetVertexColor(unpack(C.textMuted))
        return true
    end
    b._armedAt = now
    b.tex:SetVertexColor(unpack(C.warning))
    if GameTooltip and GameTooltip.SetOwner then
        GameTooltip:SetOwner(b, "ANCHOR_TOP")
        GameTooltip:SetText("Noch einmal klicken: alle Kämpfe leeren", 1, 1, 1)
        GameTooltip:Show()
    end
    if _G.C_Timer and _G.C_Timer.After then
        _G.C_Timer.After(3, function()
            if b._armedAt == now then b._armedAt = nil b.tex:SetVertexColor(unpack(C.textMuted)) end
        end)
    end
    return false
end

-- Neue Instanz betreten (nicht /reload, nicht dieselbe wieder): leeren,
-- wenn der Spieler es eingeschaltet hat.
function DM.MaybeAutoReset(isLogin, isReload)
    if isReload then return false end
    local inInst, kind = false, nil
    if _G.IsInInstance then inInst, kind = _G.IsInInstance() end
    inInst, kind = K.Plain(inInst), K.Plain(kind)
    if not (inInst and (kind == "party" or kind == "raid")) then return false end
    local id
    if _G.GetInstanceInfo then id = K.Plain(select(8, _G.GetInstanceInfo())) end
    if id ~= nil and id == DM._lastInstance then return false end
    DM._lastInstance = id
    if not Opt("autoReset") or isLogin then return false end
    DM.ResetAll()
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Schadensanzeige geleert – neue Instanz.")
    return true
end

--------------------------------------------------
-- Eigene Bestwerte (1.1.0.3)
--------------------------------------------------
-- Nach jedem Kampf, ausserhalb des Kampfes (dann sind die Zahlen offen):
-- der eigene Wert pro Sekunde fuer Schaden und Heilung. Gemerkt je
-- Charakter und Gegnername (wie ihn der Client fuer den Kampf nennt) der
-- beste, dazu der letzte Kampf. Kein Name, unter 15 s oder geheime Zahlen:
-- nichts gemerkt - unbekannt ist nicht 0.
DM.BEST_MODES = { DamageDone = true, HealingDone = true }
DM.lastOwn = {}
local function BestStore()
    local sd = WeintCodex.SavedData
    local key = K.CharKey and K.CharKey()
    if type(sd) ~= "table" or not key then return nil end
    sd.dmBest = sd.dmBest or {}
    sd.dmBest[key] = sd.dmBest[key] or {}
    return sd.dmBest[key]
end
DM.BestStore = BestStore

function DM.OwnRate(session, modeKey)
    if not Available() then return nil end
    local ok, data = DM.Fetch(session, modeKey)
    if not (ok and type(data) == "table" and type(data.combatSources) == "table") then return nil end
    for _, src in ipairs(data.combatSources) do
        if IsMe(src) then
            local v = K.Plain(src.amountPerSecond)
            return type(v) == "number" and v or nil
        end
    end
    return nil
end

function DM.RecordBest()
    if K.InCombat() then return end
    local secs = DM.FightSecs("Current")
    if not secs or secs < 15 then return end
    local first = DM.Sessions()[1]
    local name = first and first.name
    local store = BestStore()
    for modeKey in pairs(DM.BEST_MODES) do
        local v = DM.OwnRate("Current", modeKey)
        if v and v > 0 then
            DM.lastOwn[modeKey] = { v = v, name = name, prev = DM.lastOwn[modeKey] }
            if store and name then
                store[modeKey] = store[modeKey] or {}
                local b = store[modeKey][name]
                if not b or v > (b.v or 0) then
                    store[modeKey][name] = { v = v, secs = math.floor(secs + 0.5), at = _G.time and _G.time() or nil, prevBest = b and b.v or nil }
                end
            end
        end
    end
end

-- Zeilen fuer den Tooltip der eigenen Zeile: { links, rechts } oder leer.
function DM.CompareLines(modeKey, now)
    local base = ({ Dps = "DamageDone", Hps = "HealingDone" })[modeKey] or modeKey
    if not (Opt("bestCompare") and DM.BEST_MODES[base]) then return {} end
    local out = {}
    local last = DM.lastOwn[base]
    local prev = last and last.prev
    local function Diff(a, b)
        if type(a) ~= "number" or type(b) ~= "number" or b <= 0 then return "" end
        local d = math.floor((a / b - 1) * 100 + 0.5)
        return string.format("  (%s%d %%)", d >= 0 and "+" or "", d)
    end
    if prev then
        out[#out + 1] = { "Kampf davor", DM.Format(prev.v) .. "/s" .. Diff(last.v, prev.v) }
    end
    local store = BestStore()
    local name = last and last.name
    local b = store and name and store[base] and store[base][name]
    if b then
        out[#out + 1] = { "Bestwert gegen " .. name, DM.Format(b.v) .. "/s" .. ((b.v == last.v and b.prevBest) and "  – neu!" or "") }
    end
    return out
end

local function CreateWindow(i)
    local w = setmetatable({ index = i, rows = {} }, { __index = Win })
    local f = CreateFrame("Frame", i == 1 and "WeintCodexDamageMeter" or ("WeintCodexDamageMeter" .. i), UIParent)
    w.frame = f
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints(f)
    f.edge = K.Border(f, 1, C.border[1], C.border[2], C.border[3], 1, "BORDER")
    f.shadow = K.Glow(f, { spread = 7, shadow = true })

    local header = CreateFrame("Frame", nil, f)
    header:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    header:SetHeight(21)
    local hb = header:CreateTexture(nil, "BACKGROUND")
    hb:SetAllPoints(header)
    K.LookStrip(hb, C.surface2, 1)
    -- 1.1.0.3 (Aussehen): duenne Linie im Akzent unter der Kopfzeile -
    -- dieselbe Trennung wie unter den Seitenkoepfen im Codex.
    header.line = header:CreateTexture(nil, "ARTWORK")
    header.line:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, -1)
    header.line:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, -1)
    header.line:SetHeight(1)
    local hl = K.Highlight()
    header.line:SetColorTexture(hl[1], hl[2], hl[3], 0.55)
    w.header = header
    -- Ziehen an der Kopfzeile (6.30.32.0, Wunsch: "verschieben und fixieren
    -- auch ohne den Gestaltungsmodus"). Der Platz ist derselbe wie im
    -- Gestaltungsmodus (ui.positions), "Fenster fixieren" sperrt das Ziehen.
    header:EnableMouse(true)
    if f.SetMovable then f:SetMovable(true) end
    if f.SetClampedToScreen then f:SetClampedToScreen(true) end
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function()
        if Opt("locked") or K.InCombat() then return end
        f._dragging = true
        f:StartMoving()
    end)
    header:SetScript("OnDragStop", function()
        if not f._dragging then return end
        f._dragging = nil
        f:StopMovingOrSizing()
        if K.SavePosition then K.SavePosition(MoverKey(i), f) end
    end)

    -- Der Titel ist der Schalter fuer die Messart.
    local tb = CreateFrame("Button", nil, header)
    tb:SetPoint("LEFT", header, "LEFT", 6, 0)
    tb:SetSize(150, 20)       -- Breite setzt Win:Layout (DM.HeaderWidths)
    w.titleButton = tb
    if tb.RegisterForClicks then tb:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    w.title = K.NewText(tb, 11)
    w.title:SetPoint("LEFT", tb, "LEFT", 0, 0)
    w.title:SetTextColor(unpack(C.textBright))
    tb:SetScript("OnClick", function(self, button)
        if button == "RightButton" then w:CycleMode(false) else w:ModeMenu(self) end
    end)
    if tb.EnableMouseWheel then tb:EnableMouseWheel(true) end
    tb:SetScript("OnMouseWheel", function(_, delta) w:CycleMode(delta > 0) end)
    tb:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Messart", 1, 1, 1)
        GameTooltip:AddLine("Linksklick: Liste aller Messarten. Rechtsklick oder Mausrad: weiterblättern.", 0.7, 0.7, 0.75, true)
        GameTooltip:Show()
    end)
    tb:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local sb = CreateFrame("Button", nil, header)
    sb:SetSize(70, 20)
    sb.text = K.NewText(sb, 10)
    sb.text:SetPoint("RIGHT", sb, "RIGHT", 0, 0)
    sb.text:SetTextColor(unpack(C.textMuted))
    if sb.RegisterForClicks then sb:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    sb:SetScript("OnClick", function(self, button)
        if button == "RightButton" then w:CycleSession(false) else w:SessionMenu(self) end
    end)
    if sb.EnableMouseWheel then sb:EnableMouseWheel(true) end
    sb:SetScript("OnMouseWheel", function(_, delta) w:CycleSession(delta > 0) end)
    sb:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Zeitraum", 1, 1, 1)
        GameTooltip:AddLine("Aktueller Kampf, ganze Sitzung, frühere Kämpfe. Linksklick: Liste. Rechtsklick oder Mausrad: weiterblättern.", 0.7, 0.7, 0.75, true)
        GameTooltip:Show()
    end)
    sb:SetScript("OnLeave", function() GameTooltip:Hide() end)
    w.session = sb

    w.plus = IconButton(header, "icon_plus", "Weiteres Fenster", function() DM.AddWindow() end)
    -- 1.1.0.3: Leeren erst beim zweiten Klick binnen 3 s - ein Fehlklick
    -- neben das Zahnrad loeschte vorher alle Kaempfe der Sitzung.
    w.reset = IconButton(header, "icon_reset", "Alle Messungen leeren (zweimal klicken)", function(self)
        if DM.ArmReset(self) then DM.ResetAll() end
    end)
    w.report = IconButton(header, "icon_report", "In den Chat melden", function(self) DM.ReportMenu(w, self) end)
    w.gear = IconButton(header, "icon_gear", "Einstellungen", function()
        local O = WeintCodex.UIOptions
        if O and O.Show then O.Show(KEY) end
    end)
    w.close = IconButton(header, "icon_close", "Fenster schließen", function() DM.RemoveWindow(w.index) end)

    w.empty = K.NewText(f, 11)
    w.empty:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -30)
    w.empty:SetJustifyH("LEFT")
    w.empty:SetTextColor(unpack(C.textDim))
    w.empty:Hide()

    if i == 1 then
        local ft = CreateFrame("Button", nil, f)
        ft:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 2, 2)
        ft:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -2, 2)
        ft:SetHeight(DM.FOOT - 2)
        ft.text = K.NewText(ft, 10)
        ft.text:SetPoint("LEFT", ft, "LEFT", 6, 0)
        ft.text:SetPoint("RIGHT", ft, "RIGHT", -16, 0)
        ft.text:SetJustifyH("LEFT")
        ft.text:SetWordWrap(false)
        ft.text:SetTextColor(unpack(C.textMuted))
        ft.more = K.NewText(ft, 12)
        ft.more:SetPoint("RIGHT", ft, "RIGHT", -5, 1)
        ft.more:SetText("›")
        ft.more:SetTextColor(unpack(C.textDim))
        ft:SetScript("OnClick", function()
            local DR = WeintCodex.UIDamageReport
            if DR then DR.Toggle() end
        end)
        ft:SetScript("OnEnter", function(self)
            self.text:SetTextColor(unpack(C.textBright))
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText("Kampfbericht", 1, 1, 1)
            GameTooltip:AddLine("Wer wie viel, wer woran gestorben ist, deine Zauber und der Vergleich der Versuche – auch früherer Kämpfe.", 0.7, 0.7, 0.75, true)
            GameTooltip:Show()
        end)
        ft:SetScript("OnLeave", function(self)
            self.text:SetTextColor(unpack(C.textMuted))
            GameTooltip:Hide()
        end)
        ft:Hide()
        w.foot = ft
    end

    f.WCShowForUnlock = function() end
    local width = Width()
    -- Weitere Fenster reihen sich vom Rand weg an: links verankert nach
    -- rechts, rechts verankert nach links (seit 6.6.1.4 steht die Anzeige
    -- oben links - nach links liefe das zweite Fenster aus dem Bild).
    local dir = K.LAYOUT.damagemeter.point:find("LEFT") and 1 or -1
    K.RegisterMover(f, MoverKey(i), i == 1 and "Schadensanzeige" or ("Schadensanzeige " .. i),
        K.Layout("damagemeter", dir * (i - 1) * (width + 8), 0))
    windows[i] = w
    return w
end

-- Die Fenster auf den gespeicherten Stand bringen: so viele zeigen wie
-- eingestellt, die uebrigen verstecken (und ihre Verschiebeflaeche).
-- Wann die Fenster da sind (1.2.0.0). Im Testmodus und beim Gestalten
-- immer - sonst liessen sie sich nicht einrichten.
function DM.Wanted()
    local when = Opt("showWhen")
    if when == "always" or when == nil or DM._test or K.IsUnlocked() then return true end
    if when == "combat" then return K.InCombat() and true or false end
    if when == "group" then return _G.IsInGroup and K.Bool(_G.IsInGroup(), false) or false end
    if when == "instance" then
        local _, kind
        if _G.IsInInstance then _, kind = _G.IsInInstance() end
        kind = K.Plain(kind)
        return kind == "party" or kind == "raid" or kind == "pvp" or kind == "arena"
    end
    return true
end
function DM.ApplyShown()
    local on = DM.Wanted()
    if on == DM._shown then return on end
    DM._shown = on
    for i = 1, Count() do if windows[i] then windows[i].frame:SetShown(on) end end
    return on
end

local function Sync()
    DM._shown = nil
    local n = Count()
    for i = 1, MAX_WINDOWS do
        local w = windows[i]
        if i <= n then
            w = w or CreateWindow(i)
            w.frame:Show()
            K.SetMoverEnabled(MoverKey(i), true)
        elseif w then
            w.frame:Hide()
            K.SetMoverEnabled(MoverKey(i), false)
        end
    end
    for i = 1, n do windows[i]:Layout() end
    DM.ApplyShown()
end

function DM.Refresh()
    for i = 1, Count() do
        local w = windows[i]
        if w then w:Refresh() end
    end
    DM.RefreshBreakdown()
end

-- Zeigt gerade ein Fenster Bedrohung?
function DM.ShowsThreat()
    for i = 1, Count() do
        local w = windows[i]
        if w and w.frame:IsShown() and w:Mode().threat then return true end
    end
    return false
end

local soon = false
function DM.RefreshSoon()
    if soon then return end
    soon = true
    local function Run() soon = false DM.Refresh() end
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0.25, Run) else Run() end
end

function DM.AddWindow()
    local n = Count()
    if n >= MAX_WINDOWS then return end
    K.Set(KEY, "windows", n + 1)
    Sync()
    DM.Refresh()
end

-- Fenster i schliessen: die dahinter ruecken mit ihren Einstellungen auf.
function DM.RemoveWindow(i)
    local n = Count()
    if i <= 1 or i > n then return end
    for j = i, n - 1 do
        K.Set(KEY, "w" .. j .. "mode", Opt("w" .. (j + 1) .. "mode"))
        K.Set(KEY, "w" .. j .. "session", Opt("w" .. (j + 1) .. "session"))
    end
    K.Set(KEY, "windows", n - 1)
    Sync()
    DM.Refresh()
end

-- Fuer den Prueflauf.
function DM.WindowCount() return Count() end
function DM.Window(i) return windows[i or 1] end
function DM.RowsShown(i)
    local w = windows[i or 1]
    local n = 0
    for _, r in ipairs(w and w.rows or {}) do if r:IsShown() then n = n + 1 end end
    return n
end
function DM.EmptyText(i)
    local w = windows[i or 1]
    return w and w.empty:IsShown() and w.empty:GetText() or nil
end
function DM.AmountText(i, row)
    local w = windows[i or 1]
    local r = w and w.rows[row or 1]
    return r and r.amount:GetText() or nil
end

--------------------------------------------------
-- In den Chat melden (6.9.0.8, wie Details)
--------------------------------------------------
-- Die ersten Plaetze als Text in Gruppe, Schlachtzug, Gilde ... Nur mit
-- offenen Zahlen und nur ausserhalb des Kampfes: im Kampf sind die Werte
-- geheim, und eine Zeile mit Luecken waere eine falsche Meldung. Was
-- nicht geht, sagt WeintCodex im eigenen Chatfenster, gemeldet wird dann
-- nichts. Beispielzahlen (Testmodus) werden nie gemeldet.

local function Note(text)
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. text)
end

local function Pct(v) return string.format("%d%%", math.floor(v + 0.5)) end

-- Die Zeilen fuer den Chat, oder nil und warum nicht.
function DM.ReportLines(w)
    if DM._test then return nil, "Beispielzahlen werden nicht gemeldet." end
    if _G.InCombatLockdown and _G.InCombatLockdown() then
        return nil, "Melden geht nach dem Kampf – im Kampf sind die Zahlen geheim."
    end
    local mode, n = w:Mode(), Opt("reportLines") or 5
    local out = {}
    if mode.threat then
        if not ThreatAvailable() then return nil, "Der Client nennt hier keine Bedrohung." end
        local mob, why = DM.ThreatMob()
        if not mob then return nil, why end
        local list, open = DM.ThreatList(mob)
        if #list == 0 then return nil, "Niemand aus deiner Gruppe steht auf seiner Bedrohungsliste." end
        local mobName = K.Plain(_G.UnitName and _G.UnitName(mob))
        if not open or type(mobName) ~= "string" then return nil, "Die Bedrohung ist gerade geheim." end
        out[1] = string.format("WeintCodex – Bedrohung auf %s:", mobName)
        for i = 1, math.min(n, #list) do
            local e = list[i]
            local name = K.Plain(e.name)
            if type(name) ~= "string" then return nil, "Die Namen sind gerade geheim." end
            out[#out + 1] = string.format("%d. %s  %s", i, name, e.tanking and "Aggro" or Pct(e.pct))
        end
        return out
    end
    if not Available() then return nil, "Die Schadensmessung des Spiels steht auf diesem Client nicht zur Verfügung." end
    local session = w:Session()
    local sources, total = SourcesFor(session, mode.key)
    if not sources or #sources == 0 then return nil, "Noch nichts gemessen – nichts zu melden." end
    local head = mode.label .. ", " .. w:SessionLabel()
    local cdm = _G.C_DamageMeter
    if type(session) == "string" and cdm.GetSessionDurationSeconds then
        local ok, secs = pcall(cdm.GetSessionDurationSeconds, _G.Enum.DamageMeterSessionType[session])
        secs = ok and K.Plain(secs)
        if type(secs) == "number" and secs > 0 and secs < 6 * 3600 then head = head .. ", " .. Clock(secs) end
    end
    out[1] = "WeintCodex – " .. head .. ":"
    local secret = "Die Zahlen sind gerade geheim – melde nach dem Kampf."
    for i = 1, math.min(n, #sources) do
        local src = sources[i]
        local name = K.Plain(src.name)
        if type(name) ~= "string" then return nil, secret end
        local text = ""
        if not mode.deaths then
            local amt, rate = K.Plain(src.totalAmount), K.Plain(src.amountPerSecond)
            if type(amt) ~= "number" then return nil, secret end
            local hasRate = mode.rate and type(rate) == "number"
            if hasRate and mode.perSecond then
                text = DM.Format(rate) .. " (" .. DM.Format(amt) .. ")"
            elseif hasRate then
                text = DM.Format(amt) .. " (" .. DM.Format(rate) .. ")"
            else
                text = DM.Format(amt)
            end
            local pct = Share(src, total)
            if pct then text = text .. ", " .. Pct(pct) end
        else
            -- 1.2.0.0: wann und woran, soweit der Client es nennt.
            local DR = WeintCodex.UIDamageReport
            local t = DM.DeathAt(src)
            if t then text = "nach " .. Clock(t) end
            local cause = DR and DR.CauseText(DR.Recap(K.Plain(src.deathRecapID)))
            if cause then text = text .. (t and ", " or "") .. cause end
        end
        out[#out + 1] = string.format("%d. %s  %s", i, name, text)
    end
    return out
end

-- Wohin gemeldet werden kann, in dieser Reihenfolge (der erste ist der
-- Standard). Fluestern nur an einen Spieler im Ziel.
function DM.ReportChannels()
    local list = {}
    local function Has(fn, ...) return fn and K.Bool(fn(...), false) end
    if Has(_G.IsInRaid) then list[#list + 1] = { value = "RAID", text = "Schlachtzug" } end
    local inst = _G.LE_PARTY_CATEGORY_INSTANCE
    if inst and Has(_G.IsInGroup, inst) then list[#list + 1] = { value = "INSTANCE_CHAT", text = "Instanz" } end
    if Has(_G.IsInGroup) and not Has(_G.IsInRaid) then list[#list + 1] = { value = "PARTY", text = "Gruppe" } end
    if Has(_G.IsInGuild) then list[#list + 1] = { value = "GUILD", text = "Gilde (Enter sendet)" } end
    list[#list + 1] = { value = "SAY", text = "Sagen (Enter sendet)" }
    if Has(_G.UnitIsPlayer, "target") and not Has(_G.UnitIsUnit, "target", "player") then
        local t = K.Plain(_G.UnitName and _G.UnitName("target"))
        if type(t) == "string" then list[#list + 1] = { value = "WHISPER", text = "Flüstern an " .. t .. " (Enter sendet)", target = t } end
    end
    return list
end

-- Selbst schreiben nur in die Gruppe (6.10.4.6). Gemessen 04.10.2026:
-- eine Meldung an die Gruppe kommt an. Gemessen 05.10.2026: an die Gilde
-- -> ADDON_ACTION_BLOCKED (geschuetzte Funktion), obwohl der Klick ein
-- Tastendruck war - und pcall faengt das nicht ab, der Spieler sieht einen
-- Lua-Fehler. Gilde, Sagen und Fluestern (die zwei letzten ungemessen,
-- dieselbe Sorte) gehen deshalb in die Eingabezeile des Chats: eine Zeile,
-- Enter sendet - dann schreibt das Spiel selbst, und das darf es immer.
-- Schlachtzug und Instanz wie die Gruppe (ungemessen, dieselbe Sorte).
DM.DIRECT = { PARTY = true, RAID = true, INSTANCE_CHAT = true }
DM.SLASH = { GUILD = "/g ", SAY = "/s " }
DM.LINE_MAX = 255   -- Bytes, nicht Zeichen: so zaehlt die Eingabezeile

-- Alle Zeilen in einer, ganze Plaetze, hoechstens `max` Bytes.
function DM.OneLine(lines, max)
    local s = lines[1]
    for i = 2, #lines do
        local add = (i == 2 and " " or " · ") .. lines[i]
        if #s + #add > max then break end
        s = s .. add
    end
    return s
end

-- In die Eingabezeile des Chats, nicht gesendet.
function DM.ToChatBox(text)
    local open = _G.ChatFrame_OpenChat or (type(_G.ChatFrameUtil) == "table" and _G.ChatFrameUtil.OpenChat)
    if type(open) ~= "function" then return false end
    -- 1.1.16.3: was WeintCodex in die Chatzeile legt, nimmt der Server an.
    text = K.ChatSafe(text, K.CHAT_MAX)
    return (K.ChatTouch("Schadensanzeige: melden", open, text))
end

-- Melden. Liefert, ob etwas gesendet (oder in die Eingabezeile gelegt) wurde.
function DM.Report(w, channel, target)
    local lines, why = DM.ReportLines(w)
    if not lines then Note(why) return false end
    return DM.SendLines(lines, channel, target)
end

-- Fertige Zeilen melden (auch aus dem Kampfbericht).
function DM.SendLines(lines, channel, target)
    if not DM.DIRECT[channel] then
        local prefix = channel == "WHISPER" and type(target) == "string" and ("/w " .. target .. " ") or DM.SLASH[channel]
        if not prefix then Note("Diesen Kanal kennt WeintCodex nicht.") return false end
        if not DM.ToChatBox(prefix .. DM.OneLine(lines, DM.LINE_MAX - #prefix)) then
            Note("Die Eingabezeile des Chats ließ sich nicht öffnen.")
            return false
        end
        Note("Die Meldung steht in der Eingabezeile – Enter sendet sie. Selbst schreiben darf ein Addon nur in die Gruppe.")
        return true
    end
    local send = (_G.C_ChatInfo and _G.C_ChatInfo.SendChatMessage) or _G.SendChatMessage
    if not send then Note("Der Client bietet keinen Weg, in den Chat zu schreiben.") return false end
    for _, line in ipairs(lines) do
        local ok = pcall(send, line, channel, nil, target)
        if not ok then Note("Der Client hat die Meldung nicht angenommen.") return false end
    end
    return true
end

-- Klick auf die Sprechblase: Kanal waehlen.
function DM.ReportMenu(w, owner, send)
    send = send or function(channel, target) return DM.Report(w, channel, target) end
    local channels = DM.ReportChannels()
    local open = WeintCodex.OpenDropMenu
    if not open then return send(channels[1].value, channels[1].target) end
    local items = {}
    for i, c in ipairs(channels) do items[i] = { value = i, text = c.text } end
    open(owner, items, nil, function(i)
        local c = channels[i]
        if c then send(c.value, c.target) end
    end, 150)
end

--------------------------------------------------
-- Takt und Ereignisse
--------------------------------------------------
-- Die Messung meldet sich mit eigenen Ereignissen; im Kampf wird
-- zusaetzlich zweimal je Sekunde gelesen, damit die Balken fliessen.

local ticker = CreateFrame("Frame")
local acc, sampleAcc = 0, 0
local function OnTick(_, el)
    el = el or 0
    -- Verlauf (6.6.2.1): einmal je Sekunde die Summen merken.
    sampleAcc = sampleAcc + el
    if sampleAcc >= 1 then
        sampleAcc = 0
        DM.Sample()
    end
    acc = acc + el
    if acc < 0.5 then return end
    acc = 0
    DM.Refresh()
end
OnTick = K.Measured("Schadensanzeige", OnTick)

-- Beispielzeilen fuer den Testmodus. Namen und Zahlen sind erfunden und
-- stehen nur da, solange der Testmodus laeuft.
DM.TEST_SOURCES = {
    { name = "Varek",    classFilename = "ROGUE",   totalAmount = 4940, amountPerSecond = 118, isLocalPlayer = true },
    { name = "Tamsin",   classFilename = "MAGE",    totalAmount = 4370, amountPerSecond = 104 },
    { name = "Orwen",    classFilename = "HUNTER",  totalAmount = 3650, amountPerSecond = 87 },
    { name = "Brunhild", classFilename = "WARRIOR", totalAmount = 2180, amountPerSecond = 52 },
    { name = "Liora",    classFilename = "PRIEST",  totalAmount = 380,  amountPerSecond = 9 },
}

-- Zauber zu den Beispielzeilen (nach Rang), ebenso erfunden.
DM.TEST_SPELLS = {
    { { spellID = 1752, totalAmount = 2100 }, { spellID = 2098, totalAmount = 1540 }, { spellID = 1943, totalAmount = 900 }, { spellID = 6603, totalAmount = 400 } },
    { { spellID = 133, totalAmount = 2600 }, { spellID = 2136, totalAmount = 1100 }, { spellID = 2120, totalAmount = 670 } },
    { { spellID = 75, totalAmount = 1800 }, { spellID = 3044, totalAmount = 1300 }, { spellID = 1978, totalAmount = 550 } },
    { { spellID = 78, totalAmount = 1200 }, { spellID = 6603, totalAmount = 980 } },
    { { spellID = 585, totalAmount = 380 } },
}

-- Nur fuer die Vorschau ohne Spiel (.github/preview).
function DM.TestWindow() Sync() return windows[1] end

function DM.ShowTest(on)
    DM._test = on and true or nil
    DM.ApplyShown()
    DM.Refresh()
end

local function Enable()
    Sync()
    -- Ruhe und Kampf (ui/presence.lua): ausserhalb des Kampfes leiser.
    WeintCodex.UIPresence.Register("damage", function()
        local out = {}
        for i = 1, Count() do if windows[i] then out[#out + 1] = windows[i].frame end end
        return out
    end, "fade_damage")
    -- Ueber ui/profile.lua: der Wert von vorher kommt zurueck, sobald die
    -- Schadensanzeige oder dieser Schalter aus ist (6.9.0.0 - vorher blieb
    -- die Anzeige des Spiels fuer immer aus).
    local PF = WeintCodex.UIProfile
    if Opt("hideBlizzard") then
        PF.SetCVar("damageMeterEnabled", "0", KEY)
    else
        PF.Release("damageMeterEnabled")
    end
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "DAMAGE_METER_COMBAT_SESSION_UPDATED", "DAMAGE_METER_CURRENT_SESSION_UPDATED",
        "DAMAGE_METER_RESET", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    -- Bedrohung (6.9.0.8): eigener Rahmen - die Ereignisse kommen im Kampf
    -- fuer jede Einheit, und neu gezeichnet wird nur, wenn ein Fenster
    -- Bedrohung zeigt (gesammelt wie oben).
    local threatEv = CreateFrame("Frame")
    for _, e in ipairs({ "UNIT_THREAT_LIST_UPDATE", "UNIT_THREAT_SITUATION_UPDATE",
        "PLAYER_TARGET_CHANGED", "GROUP_ROSTER_UPDATE" }) do
        pcall(threatEv.RegisterEvent, threatEv, e)
    end
    threatEv:SetScript("OnEvent", WeintCodex.Measured("Schadensanzeige", function(_, event)
        if event == "GROUP_ROSTER_UPDATE" then DM.ApplyShown() end
        if DM.ShowsThreat() then DM.RefreshSoon() end
    end))
    DM.threatEvents = threatEv
    -- Auren der Gruppe (6.6.2.1): eigener Rahmen, weil UNIT_AURA sehr oft
    -- kommt (auch fuer Plaketten) und nichts neu zeichnen soll.
    local auraEv = CreateFrame("Frame")
    pcall(auraEv.RegisterEvent, auraEv, "UNIT_AURA")
    pcall(auraEv.RegisterEvent, auraEv, "GROUP_ROSTER_UPDATE")
    auraEv:SetScript("OnEvent", WeintCodex.Measured("Schadensanzeige", function(_, event, unit)
        if event == "UNIT_AURA" then DM.AuraChanged(unit) else DM.SnapAll() end
    end))
    DM.auraEvents = auraEv
    ev:SetScript("OnEvent", K.Measured("Schadensanzeige", function(_, event, isLogin, isReload)
        if event == "PLAYER_REGEN_DISABLED" then
            DM.combatStart = (_G.GetTime and K.Plain(_G.GetTime())) or 0
            DM.combatEnd = nil
            DM.StartHistory()
            sampleAcc = 1   -- gleich die erste Probe
            ticker:SetScript("OnUpdate", OnTick)
        elseif event == "PLAYER_REGEN_ENABLED" then
            if DM.combatStart then DM.combatEnd = (_G.GetTime and K.Plain(_G.GetTime())) or 0 end
            ticker:SetScript("OnUpdate", nil)
            DM.Sample()
            DM.StopHistory()
            DM.SnapAll()
            if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(1, function() pcall(DM.RecordBest) end) end
            if WeintCodex.UIDamageReport then WeintCodex.UIDamageReport.CaptureSoon() end
        elseif event == "PLAYER_ENTERING_WORLD" then
            DM.SnapAll()
            DM.MaybeAutoReset(isLogin, isReload)
        end
        if event:sub(1, 6) == "PLAYER" then DM.ApplyShown() end
        -- Die Mess-Ereignisse kommen im Kampf bei fast jedem Treffer, und
        -- jedes Neuzeichnen holt frische Tabellen vom Client (6.6.1.8,
        -- Speicher). Gesammelt: hoechstens alle 0,25 s.
        if event == "DAMAGE_METER_COMBAT_SESSION_UPDATED" or event == "DAMAGE_METER_CURRENT_SESSION_UPDATED" then
            DM.RefreshSoon()
        else
            DM.Refresh()
        end
    end))
    DM.Refresh()
end

local function px(v) return string.format("%d px", v) end

local function ModeItems()
    local items = {}
    for _, m in ipairs(MODES) do items[#items + 1] = { value = m.key, text = m.label } end
    return items
end
local SESSION_ITEMS = { { value = "Current", text = "Dieser Kampf" }, { value = "Overall", text = "Ganze Sitzung" },
    { value = "Auto", text = "Automatisch" } }

-- Komfort, nicht Oberflaeche (6.9.0.0): ein eigenes Fenster, das dem
-- Spiel fehlt - es geht auch ohne die WeintCodex-Oberflaeche. Von Haus aus
-- an, wenn die Oberflaeche an ist; sonst erst, wenn du es einschaltest.
-- Schalten wirkt nach dem Neuladen (eigene Fenster und Ereignisse, die
-- sich im laufenden Spiel nicht sauber abbauen).
K.Register({
    key = KEY, group = "qol", order = 55, defaultEnabled = "ui", reload = true,
    title = "Schadensanzeige",
    description = "Schaden, Heilung, erlittener Schaden, Unterbrechungen, Bannungen, Tode und Bedrohung als Balken – bis zu vier Fenster, gemessen vom Spiel selbst, mit Meldung in den Chat.",
    defaults = defaults,
    Enable = Enable,
    OnSetting = function()
        if windows[1] then Sync() DM.Refresh() end
    end,
    pages = {
        { key = "allgemein", label = "Allgemein", build = function(B)
            B:Section("Fenster")
            B:Row({ type = "slider", label = "Anzahl Fenster", key = "windows", min = 1, max = MAX_WINDOWS, step = 1,
                    format = function(v) return tostring(v) end },
                  { type = "slider", label = "Breite", key = "width", min = DM.MIN_WIDTH, max = 420, step = 2, format = px })
            B:Row({ type = "slider", label = "Balken", key = "bars", min = 3, max = 25, step = 1,
                    format = function(v) return tostring(v) end },
                  { type = "slider", label = "Balkenhöhe", key = "barHeight", min = 12, max = 30, step = 1, format = px })
            B:Row({ type = "slider", label = "Deckkraft des Hintergrunds", key = "bgAlpha", min = 0, max = 100, step = 5,
                    format = function(v) return string.format("%d %%", v) end },
                  { type = "toggle", label = "Kampfdauer in der Kopfzeile", key = "showTime" })
            B:Row({ type = "toggle", label = "Fenster fixieren", key = "locked",
                    description = "Aus: an der Kopfzeile ziehen verschiebt das Fenster, auch ohne Gestaltungsmodus. An: es bleibt, wo es ist." })
            B:Row({ type = "toggle", label = "Höhe nach Inhalt", key = "fitRows",
                    description = "So hoch wie die gezeigten Zeilen, statt immer Platz für alle Balken." },
                  { type = "toggle", label = "Klassensymbole", key = "classIcons" })
            B:Row({ type = "toggle", label = "Anteil in Prozent", key = "showPercent",
                    description = "Nur wo der Client die Zahlen offen nennt – im Kampf oft erst danach." },
                  { type = "toggle", label = "Eigene Zeile immer zeigen", key = "pinSelf",
                    description = "Stehst du nicht unter den ersten Plätzen, nimmt deine Zeile den letzten Platz ein – mit deinem Rang." })
            B:Note("Maus über einer Zeile: die Zauber dieses Spielers mit Anteil. Klick auf einen Namen: Aufschlüsselung mit Zaubern, Verlauf und Auren (Buffs vor dem Kampf), dazu ein Vergleich mit einem zweiten Spieler – ziehen verschiebt sie, Rechtsklick setzt sie zurück. Klick auf den Zeitraum (oben rechts): aktueller Kampf, ganze Sitzung und frühere Kämpfe.")
            B:Section("Zahlen")
            B:Row({ type = "dropdown", label = "Rechts im Balken", key = "numbers", items = {
                        { value = "both",  text = "Gesamt (pro Sekunde)" },
                        { value = "total", text = "Nur Gesamt" },
                        { value = "rate",  text = "Nur pro Sekunde" } } },
                  { type = "toggle", label = "Platz vor dem Namen", key = "rank" })
            B:Row({ type = "toggle", label = "Klassenfarben", key = "classColor" },
                  { type = "toggle", label = "Anzeige des Spiels ausblenden", key = "hideBlizzard", reload = true,
                    description = "Die Messung läuft weiter – nur Blizzards Fenster geht aus." })
            B:Section("Bedienung")
            B:Note("Messart: Linksklick Liste, Rechtsklick oder Mausrad weiter. Zeitraum (oben rechts): Linksklick Liste mit allen früheren Kämpfen samt Dauer, Rechtsklick oder Mausrad weiter. In der Kopfzeile: Plus öffnet ein weiteres Fenster, die Sprechblase meldet in den Chat, der Kreis leert alle Messungen – erst beim zweiten Klick –, das Zahnrad öffnet diese Seite, das Kreuz schließt ein zusätzliches Fenster.")
            B:Section("Bedrohung")
            B:Note("Messart „Bedrohung“: alle aus deiner Gruppe auf der Bedrohungsliste deines Ziels (ist dein Ziel freundlich: auf der seines Ziels). Ein voller Balken heißt: diese Person zieht die Aggro – das Spiel rechnet dabei schon ein, dass man sie im Nahkampf erst bei 110 %, auf Distanz bei 130 % zieht. Sind die Zahlen im Kampf geheim, bleibt die Liste in der Reihenfolge der Gruppe, ohne Platznummern.")
            B:Advanced()
            B:Section("Kämpfe")
            B:Row({ type = "toggle", label = "Neue Instanz: Messungen leeren", key = "autoReset",
                    description = "Beim Betreten eines anderen Dungeons oder Schlachtzugs beginnt die Anzeige leer. Nicht nach /reload und nicht, wenn du in dieselbe Instanz zurückkehrst." },
                  { type = "toggle", label = "Vergleich mit Bestwert", key = "bestCompare",
                    description = "Maus über deiner Zeile (dieser Kampf, Schaden/Heilung): dein Wert pro Sekunde im Kampf davor und dein Bestwert gegen denselben Gegner. Gemerkt je Charakter, nur Kämpfe ab 15 s." })
            B:Section("In den Chat melden")
            B:Row({ type = "toggle", label = "Knopf in der Kopfzeile", key = "reportButton",
                    description = "Die Sprechblase meldet die ersten Plätze in Gruppe oder Schlachtzug. Für Gilde, Sagen oder Flüstern an dein Ziel legt sie die Meldung in die Eingabezeile – Enter sendet; selbst schreiben darf ein Addon dort nicht." },
                  { type = "slider", label = "Plätze", key = "reportLines", min = 1, max = 10, step = 1,
                    format = function(v) return tostring(v) end })
            B:Note("Gemeldet wird nur nach dem Kampf: im Kampf hält das Spiel die Zahlen geheim, und eine Meldung mit Lücken wäre falsch. Beispielzahlen aus dem Testmodus werden nie gemeldet.")
        end },
        { key = "bericht", label = "Kampfbericht", build = function(B)
            B:Section("Kampfbericht")
            B:Note("Nach jedem Kampf: wer wie viel Schaden und Heilung gemacht, erlitten, unterbrochen hat; wer wann woran gestorben ist; deine Zauber gegen den Versuch davor; und alle Versuche am selben Boss nebeneinander. Öffnen: Klick auf die Zeile unten an der Schadensanzeige, über den Zeitraum oben rechts oder mit /wcui kampfbericht.")
            B:Row({ type = "dropdown", label = "Kämpfe behalten", key = "keepFights", items = {
                        { value = "boss", text = "Bosskämpfe" },
                        { value = "all",  text = "Alle ab 20 Sekunden" },
                        { value = "off",  text = "Nur bis zum Ausloggen" } },
                    description = "Behalten wird je Charakter, nur auf deinem Rechner. Die Kämpfe seit dem Einloggen zeigt der Bericht immer." },
                  { type = "slider", label = "Höchstens", key = "keepMax", min = 10, max = 60, step = 5,
                    format = function(v) return string.format("%d Kämpfe", v) end })
            B:Section("Am Fenster")
            B:Row({ type = "toggle", label = "Zusammenfassung unten", key = "summary",
                    description = "Unter Fenster 1: was die Gruppe zusammen macht, dein Platz und wie viele gestorben sind. Klick öffnet den Kampfbericht." },
                  { type = "toggle", label = "Auf einen Blick im Tooltip", key = "glance",
                    description = "Maus über einem Namen: dazu Heilung, erlittener Schaden, Unterbrechungen, Bannungen und Tode derselben Person." })
            B:Row({ type = "dropdown", label = "Fenster zeigen", key = "showWhen", items = {
                        { value = "always",   text = "Immer" },
                        { value = "combat",   text = "Nur im Kampf" },
                        { value = "group",    text = "Nur in einer Gruppe" },
                        { value = "instance", text = "Nur in Instanzen" } } },
                  { type = "toggle", label = "Symbol der Skillung", key = "specIcons",
                    description = "Statt des Klassensymbols. Ob das Spiel die Skillung jedes Mitspielers kennt, sagt es nicht – bleibt ein Feld leer, schalte es wieder aus." })
        end },
        { key = "fenster", label = "Je Fenster", build = function(B)
            for i = 1, MAX_WINDOWS do
                B:Section(i == 1 and "Fenster 1" or ("Fenster " .. i))
                B:Row({ type = "dropdown", label = "Messart", key = "w" .. i .. "mode", items = ModeItems(),
                        disabled = function() return i > Count() end },
                      { type = "dropdown", label = "Zeitraum", key = "w" .. i .. "session", items = SESSION_ITEMS,
                        disabled = function() return i > Count() end })
            end
            B:Note("Die Zahlen misst das Spiel selbst – Addons bekommen auf dem neuen Client kein Kampflog mehr. Sie stimmen deshalb mit Blizzards eigener Anzeige überein.")
        end },
    },
})

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/damagemeter.lua", function() return { windows = windows, Win = Win, auras = auras, dirty = dirty } end)
