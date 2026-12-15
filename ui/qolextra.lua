--------------------------------------------------
-- WeintCodex :: Komfort - Kampf- und Alltagshelfer (Seite "Helfer")
--------------------------------------------------
-- 1.0.7.0 (Wunsch nach dem Vergleich mit Naowh Forever, Verhalten
-- nachgebaut, eigener Code - dort "All Rights Reserved"). Jeder Helfer hat
-- einen eigenen Schalter beim Komfort (Seite "Helfer", Kampf & Gruppe),
-- ALLE AB WERK AUS: wer seine Oberflaeche eingerichtet hat, findet sie
-- nach dem Update unveraendert vor.
--
--   Fadenkreuz        kleines Kreuz in der Bildmitte, nur im Kampf
--   Mausring          Ring um den Mauszeiger (immer oder nur im Kampf)
--   Kampftimer        Dauer des laufenden Kampfes, danach kurz die letzte
--   Heiler-Mana       Mana der Heiler deiner Gruppe als kleine Leisten
--                     (Werte gehen ungelesen an die Leisten - im Kampf
--                     darf der Client sie geheim liefern)
--   Zauber-Warteschlange  Spieleinstellung SpellQueueWindow, nur wenn du
--                     einen Wert waehlst - ueber PF.SetCVar (Wert von
--                     vorher gemerkt, beim Abschalten zurueck)
--   Beute-Feed        was du bekommst, kurz am Rand (aus den Chatmeldungen
--                     des Spiels gelesen, nie umgeschrieben)
--   Schliesskassetten Tooltip: noetige Fertigkeit im Schlossknacken
--   Flugpunkte        Hinweis, wenn ein Flugpunkt in diesem Gebiet noch
--                     nicht entdeckt ist - erst, nachdem du einmal eine
--                     Flugkarte geoeffnet hast (vorher weiss es niemand)
--   Gold pro Stunde   (1.1.17.0, Wunsch nach Naowh 2.1.6, eigener Code)
--                     kleines Feld: erbeutetes Gold und Wert der Beute je
--                     Stunde; Klick zeigt die Sitzung mit Start/Stopp und
--                     Zuruecksetzen. Ab Werk aus.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIQoLExtra = {}

local QX = WeintCodex.UIQoLExtra
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

QX.DEFAULTS = {
    crosshair = false, mouseRing = false, mouseRingCombat = true, combatTimer = false,
    healerMana = false, spellQueue = 0, lootFeed = false, lockboxTip = true, flightRemind = false,
    pickpocketMsg = true, gphBox = false, gphManual = false, gphKeep = false,
}

local function Get(k) return K.IsActive(KEY) and K.Get(KEY, k) end
local function Now() return _G.GetTime and _G.GetTime() or 0 end
local function Say(t) print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. t) end

--------------------------------------------------
-- Fadenkreuz
--------------------------------------------------

local cross
local function BuildCross()
    cross = CreateFrame("Frame", "WeintCodexCrosshair", UIParent)
    cross:SetSize(24, 24)
    cross:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    cross:SetFrameStrata("BACKGROUND")
    cross:EnableMouse(false)
    local t = C.textBright
    local h = cross:CreateTexture(nil, "OVERLAY")
    h:SetSize(24, 2)
    h:SetPoint("CENTER")
    h:SetColorTexture(t[1], t[2], t[3], 0.7)
    local v = cross:CreateTexture(nil, "OVERLAY")
    v:SetSize(2, 24)
    v:SetPoint("CENTER")
    v:SetColorTexture(t[1], t[2], t[3], 0.7)
    cross:Hide()
end
function QX.UpdateCross()
    if not cross then return end
    cross:SetShown(Get("crosshair") and K.InCombat() and true or false)
end

--------------------------------------------------
-- Mausring
--------------------------------------------------

local ring
local function BuildRing()
    ring = CreateFrame("Frame", "WeintCodexMouseRing", UIParent)
    ring:SetSize(48, 48)
    ring:SetFrameStrata("TOOLTIP")
    ring:EnableMouse(false)
    local tex = ring:CreateTexture(nil, "OVERLAY")
    tex:SetAllPoints(ring)
    tex:SetTexture(K.MEDIA .. "ring")
    local a = C.accentBright or C.accent
    tex:SetVertexColor(a[1], a[2], a[3], 0.8)
    ring:SetScript("OnUpdate", function(self)
        local x, y = _G.GetCursorPosition()
        local s = UIParent:GetEffectiveScale()
        self:ClearAllPoints()
        self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / s, y / s)
    end)
    ring:Hide()
end
function QX.UpdateRing()
    if not ring then return end
    local on = Get("mouseRing") and (not Get("mouseRingCombat") or K.InCombat())
    ring:SetShown(on and true or false)
end

--------------------------------------------------
-- Kampftimer
--------------------------------------------------

local timer
function QX.FormatTime(sec)
    sec = math.max(0, math.floor(sec))
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end
local function BuildTimer()
    timer = CreateFrame("Frame", "WeintCodexCombatTimer", UIParent)
    timer:SetSize(80, 22)
    timer.text = K.NewText(timer, 14)
    timer.text:SetPoint("CENTER", timer, "CENTER", 0, 0)
    timer.text:SetShadowOffset(1, -1)
    timer:Hide()
    timer.WCShowForUnlock = function(self, on) self._unlock = on and true or nil if on then self.text:SetText("0:42") self:Show() else QX.UpdateTimer() end end
    K.RegisterMover(timer, "combattimer", "Kampftimer", K.Layout("combattimer"))
    local shown = -1
    timer:SetScript("OnUpdate", function(self)
        if not self.start then return end
        local t = math.floor(Now() - self.start)
        if t ~= shown then shown = t self.text:SetText(QX.FormatTime(t)) end
    end)
end
function QX.UpdateTimer(event)
    if not timer or timer._unlock then return end
    if not Get("combatTimer") then timer.start = nil timer:Hide() return end
    if event == "PLAYER_REGEN_DISABLED" then
        timer.start = Now()
        local m = C.textBright
        timer.text:SetTextColor(m[1], m[2], m[3])
        timer:Show()
    elseif event == "PLAYER_REGEN_ENABLED" and timer.start then
        local d = Now() - timer.start
        timer.start = nil
        local m = C.textMuted
        timer.text:SetTextColor(m[1], m[2], m[3])
        timer.text:SetText(QX.FormatTime(d))
        if _G.C_Timer and _G.C_Timer.After then
            _G.C_Timer.After(5, function() if timer and not timer.start and not timer._unlock then timer:Hide() end end)
        end
    end
end

--------------------------------------------------
-- Heiler-Mana
--------------------------------------------------

local hm
local hmBars = {}
QX.HM_MAX = 8
function QX.Healers()
    local out = {}
    if not (_G.GetNumGroupMembers and _G.UnitGroupRolesAssigned) then return out end
    local n = tonumber(K.Plain(_G.GetNumGroupMembers())) or 0
    if n < 2 then return out end
    local raid = _G.IsInRaid and K.Bool(_G.IsInRaid(), false)
    local function add(u)
        if K.Plain(_G.UnitGroupRolesAssigned(u)) == "HEALER" then out[#out + 1] = u end
    end
    if raid then for i = 1, n do add("raid" .. i) end
    else add("player") for i = 1, n - 1 do add("party" .. i) end end
    return out
end
local function BuildHM()
    hm = CreateFrame("Frame", "WeintCodexHealerMana", UIParent)
    hm:SetSize(140, 16)
    hm:Hide()
    hm.WCShowForUnlock = function(self, on) self._unlock = on and true or nil QX.UpdateHM() end
    K.RegisterMover(hm, "healermana", "Heiler-Mana", K.Layout("healermana"))
end
function QX.UpdateHM()
    if not hm then return end
    local list = (Get("healerMana") and QX.Healers()) or {}
    if hm._unlock and #list == 0 then list = { "player" } end
    local mc = WeintCodex.GameColors.mana or C.info
    for i = 1, math.min(#list, QX.HM_MAX) do
        local b = hmBars[i]
        if not b then
            b = CreateFrame("Frame", nil, hm)
            b:SetSize(140, 14)
            b:SetPoint("TOPLEFT", hm, "TOPLEFT", 0, -(i - 1) * 16)
            b.bar = K.NewBar(b)
            b.bar:SetAllPoints(b)
            K.PaintBar(b.bar, mc[1], mc[2], mc[3])
            local bg = b:CreateTexture(nil, "BACKGROUND")
            bg:SetAllPoints(b)
            local p = C.bgPanel
            bg:SetColorTexture(p[1], p[2], p[3], 0.85)
            local top = CreateFrame("Frame", nil, b)
            top:SetAllPoints(b)
            top:SetFrameLevel((b.bar:GetFrameLevel() or 1) + 2)
            b.name = K.NewText(top, 10)
            b.name:SetPoint("LEFT", b, "LEFT", 3, 0)
            b.name:SetShadowOffset(1, -1)
            hmBars[i] = b
        end
        local u = list[i]
        b.unit = u
        pcall(b.name.SetText, b.name, _G.UnitName(u))
        pcall(b.bar.SetMinMaxValues, b.bar, 0, _G.UnitPowerMax(u, 0))
        pcall(b.bar.SetValue, b.bar, _G.UnitPower(u, 0))
        b:Show()
    end
    for i = math.min(#list, QX.HM_MAX) + 1, #hmBars do hmBars[i]:Hide() hmBars[i].unit = nil end
    hm:SetHeight(math.max(16, math.min(#list, QX.HM_MAX) * 16))
    hm:SetShown(#list > 0)
end
function QX.PowerHM(unit)
    for _, b in ipairs(hmBars) do
        if b.unit and b:IsShown() and _G.UnitIsUnit and K.Bool(_G.UnitIsUnit(b.unit, unit), false) then
            pcall(b.bar.SetMinMaxValues, b.bar, 0, _G.UnitPowerMax(b.unit, 0))
            pcall(b.bar.SetValue, b.bar, _G.UnitPower(b.unit, 0))
        end
    end
end

--------------------------------------------------
-- Zauber-Warteschlange (SpellQueueWindow)
--------------------------------------------------

function QX.ApplyQueue()
    local PF = WeintCodex.UIProfile
    if not (PF and PF.SetCVar) then return end
    local v = tonumber(Get("spellQueue")) or 0
    if K.InCombat() then K.AfterCombat(QX.ApplyQueue) return end
    if v > 0 then PF.SetCVar("SpellQueueWindow", tostring(v), "spellqueue")
    elseif PF.ReleaseOwner then PF.ReleaseOwner("spellqueue") end
end

--------------------------------------------------
-- Beute-Feed
--------------------------------------------------

local feed
local feedLines = {}
QX.FEED_MAX, QX.FEED_HOLD = 6, 6
local function BuildFeed()
    feed = CreateFrame("Frame", "WeintCodexLootFeed", UIParent)
    feed:SetSize(240, QX.FEED_MAX * 20)
    feed.WCShowForUnlock = function(self, on) self._unlock = on and true or nil if on then QX.AddFeed(134400, "Beispiel ×3") end end
    K.RegisterMover(feed, "lootfeed", "Beute-Feed", K.Layout("lootfeed"))
    feed:SetScript("OnUpdate", function()
        local now = Now()
        for _, l in ipairs(feedLines) do
            if l:IsShown() then
                local age = now - (l.at or 0)
                if age > QX.FEED_HOLD then l:Hide() elseif age > QX.FEED_HOLD - 1 then l:SetAlpha(QX.FEED_HOLD - age) end
            end
        end
    end)
end
function QX.AddFeed(icon, text)
    if not feed then return end
    -- nach oben schieben: aelteste faellt raus
    for i = QX.FEED_MAX, 2, -1 do
        local a, b = feedLines[i], feedLines[i - 1]
        if a and b and b:IsShown() then
            a.icon:SetTexture(b.icon:GetTexture())
            a.text:SetText(b.text:GetText())
            a.at = b.at
            a:SetAlpha(b:GetAlpha())
            a:Show()
        end
    end
    local l = feedLines[1]
    if not l then
        for i = 1, QX.FEED_MAX do
            local f = CreateFrame("Frame", nil, feed)
            f:SetSize(240, 20)
            f:SetPoint("BOTTOMLEFT", feed, "BOTTOMLEFT", 0, (i - 1) * 20)
            f.icon = f:CreateTexture(nil, "ARTWORK")
            f.icon:SetSize(18, 18)
            f.icon:SetPoint("LEFT", f, "LEFT", 0, 0)
            f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            f.text = K.NewText(f, 11)
            f.text:SetPoint("LEFT", f.icon, "RIGHT", 5, 0)
            f.text:SetShadowOffset(1, -1)
            f:Hide()
            feedLines[i] = f
        end
        l = feedLines[1]
    end
    l.icon:SetTexture(icon or 134400)
    l.text:SetText(text)
    l.at = Now()
    l:SetAlpha(1)
    l:Show()
end
-- Chatmeldung des Spiels lesen: Gegenstandslink und Anzahl. nil, wenn
-- es nicht die eigene Beute ist oder der Text geheim ist.
function QX.ParseLoot(msg)
    if type(msg) ~= "string" or K.IsSecret(msg) then return nil end
    local self1 = _G.rawget(_G, "LOOT_ITEM_SELF")
    local self2 = _G.rawget(_G, "LOOT_ITEM_SELF_MULTIPLE")
    local push1 = _G.rawget(_G, "LOOT_ITEM_PUSHED_SELF")
    local push2 = _G.rawget(_G, "LOOT_ITEM_PUSHED_SELF_MULTIPLE")
    local function pat(s) return s and ("^" .. s:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%%%s", "(.+)"):gsub("%%%%d", "(%%d+)") .. "$") end
    for _, f in ipairs({ self2, push2 }) do
        local p = pat(f)
        if p then
            local link, n = msg:match(p)
            if link then return link, tonumber(n) or 1 end
        end
    end
    for _, f in ipairs({ self1, push1 }) do
        local p = pat(f)
        if p then
            local link = msg:match(p)
            if link then return link, 1 end
        end
    end
    return nil
end

--------------------------------------------------
-- Gold pro Stunde (1.1.17.0)
--------------------------------------------------
-- Gezaehlt wird, was du erbeutest: Geld und Gegenstaende - nie, was beim
-- Haendler, in der Post oder im Handel dazukommt.
--   Geld: eine Zunahme von GetMoney(), die binnen QX.GPH_PAIR Sekunden mit
--     einer Geldmeldung des Spiels (CHAT_MSG_MONEY) zusammenfaellt - in
--     welcher Reihenfolge die beiden kommen, ist gleich. Der Text der
--     Meldung wird nie gelesen (sprachunabhaengig, auch wenn er geheim ist).
--   Gegenstaende: die eigene Beute aus QX.ParseLoot, je Nummer gezaehlt.
--     Wert beim Anzeigen: der Haendlerpreis des Clients, oder der eigene
--     Auktionspreis, wenn der hoeher ist. Kennt der Client den Gegenstand
--     noch nicht, ist sein Wert UNBEKANNT (eigene Zahl, nie 0).
-- Die Sitzung liegt je Charakter (K.CharState().gph) und ueberlebt /reload.
-- Beim Einloggen beginnt sie neu, ausser "Sitzung behalten" ist an. Die
-- Zeit laeuft nur, solange du eingeloggt bist und die Sitzung laeuft;
-- "Erst auf Klick starten" wartet nach dem Zuruecksetzen auf Start.
QX.GPH_PAIR = 1.0       -- s: Geldmeldung und Geldzunahme gehoeren zusammen
QX.GPH_MIN = 60         -- s: vorher ist "je Stunde" keine Zahl
QX.GPH_ROWS = 12        -- Zeilen im Fenster (danach "und N weitere")
local function Clock() return _G.time and _G.time() or 0 end

function QX.Session()
    local st = K.CharState and K.CharState()
    if not st then return nil end
    local g = st.gph
    if type(g) ~= "table" then
        g = { money = 0, items = {}, elapsed = 0, running = not K.Get(KEY, "gphManual") }
        st.gph = g
    end
    g.items = type(g.items) == "table" and g.items or {}
    g.money, g.elapsed = tonumber(g.money) or 0, tonumber(g.elapsed) or 0
    if g.running and not g.since then g.since = Clock() end
    return g
end
function QX.GphElapsed(g)
    g = g or QX.Session()
    if not g then return 0 end
    return g.elapsed + ((g.running and g.since) and math.max(0, Clock() - g.since) or 0)
end
function QX.GphStart()
    local g = QX.Session()
    if not g or g.running then return end
    g.running, g.since = true, Clock()
    QX.GphRefresh()
end
function QX.GphStop()
    local g = QX.Session()
    if not g or not g.running then return end
    g.elapsed = QX.GphElapsed(g)
    g.running, g.since = false, nil
    QX.GphRefresh()
end
function QX.GphReset()
    local st = K.CharState and K.CharState()
    if st then st.gph = nil end
    QX.Session()
    QX.GphRefresh()
end
-- Ausloggen (auch /reload): die Zeit bis jetzt festhalten - offline laeuft
-- nichts weiter.
function QX.GphLogout()
    local st = K.CharState and K.CharState()
    local g = st and type(st.gph) == "table" and st.gph
    if not g then return end
    g.elapsed = QX.GphElapsed(g)
    g.since = nil
end
function QX.GphLogin(initial)
    local st = K.CharState and K.CharState()
    if not st then return end
    if initial and not K.Get(KEY, "gphKeep") then st.gph = nil end
    -- Ohne das Feld nichts anlegen: die Datei bleibt, wie sie war.
    if Get("gphBox") then QX.Session() end
end
local function Counting()
    if not Get("gphBox") then return nil end
    local g = QX.Session()
    return g and g.running and g or nil
end
function QX.GphItem(link, n)
    local g = Counting()
    local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
    if not (g and id) then return end
    g.items[id] = (g.items[id] or 0) + (n or 1)
    QX.GphRefresh()
end
-- Geld: Zunahme und Meldung paaren.
QX.moneyLast, QX.moneyGain, QX.moneyGainAt, QX.moneyMsgAt = nil, 0, -100, -100
local function ReadMoney()
    local m = _G.GetMoney and K.Plain(_G.GetMoney())
    return type(m) == "number" and m or nil
end
local function PairMoney()
    if QX.moneyGain > 0 and math.abs(QX.moneyGainAt - QX.moneyMsgAt) <= QX.GPH_PAIR then
        local g = Counting()
        if g then g.money = g.money + QX.moneyGain end
        QX.moneyGain, QX.moneyMsgAt = 0, -100
        QX.GphRefresh()
    end
end
function QX.OnMoneyChanged()
    local m = ReadMoney()
    if not m then return end
    local last = QX.moneyLast
    QX.moneyLast = m
    if last and m > last then
        QX.moneyGain, QX.moneyGainAt = m - last, Now()
        PairMoney()
    end
end
function QX.OnMoneyMessage()
    QX.moneyMsgAt = Now()
    PairMoney()
end

-- Wert eines Gegenstands je Stueck: Zahl und Herkunft, oder nil (unbekannt).
function QX.ItemValue(id)
    local gi = _G.GetItemInfo or (_G.C_Item and _G.C_Item.GetItemInfo)
    if not gi then return nil end
    local ok, name, _, _, _, _, _, _, _, _, _, sell = pcall(gi, id)
    sell = ok and K.Plain(sell) or nil
    if not ok or type(K.Plain(name)) ~= "string" or type(sell) ~= "number" then return nil end
    local AP = WeintCodex.UIAuctionPrices
    local e = AP and AP.Lookup and AP.Lookup(id)
    local p = type(e) == "table" and tonumber(e.price) or nil
    if p and p > sell then return p, "Auktion" end
    return sell, "Händler"
end
-- Summen: Geld, Wert der Gegenstaende, Anzahl Gegenstaende ohne Wert.
function QX.GphTotals(g)
    g = g or QX.Session()
    if not g then return 0, 0, 0 end
    local worth, unknown = 0, 0
    for id, n in pairs(g.items) do
        local v = QX.ItemValue(id)
        if v then worth = worth + v * n else unknown = unknown + n end
    end
    return g.money, worth, unknown
end
-- Je Stunde, oder nil, solange weniger als QX.GPH_MIN Sekunden gezaehlt sind.
function QX.GphRate(g)
    g = g or QX.Session()
    local t = QX.GphElapsed(g)
    if t < QX.GPH_MIN then return nil end
    local money, worth = QX.GphTotals(g)
    return math.floor((money + worth) * 3600 / t + 0.5)
end
local function Money(c)
    local AP = WeintCodex.UIAuctionPrices
    if AP and AP.Money then return AP.Money(c) end
    return tostring(c)
end
local function Duration(t)
    t = math.floor(t)
    local h, m = math.floor(t / 3600), math.floor((t % 3600) / 60)
    if h > 0 then return ("%d:%02d Std."):format(h, m) end
    return ("%d:%02d Min."):format(m, t % 60)
end
QX.GphDuration = Duration

-- Das Feld
local gphBox, gphWin
function QX.GphLines(g)
    g = g or QX.Session()
    if not g then return "Gold pro Stunde", "—" end
    local rate = QX.GphRate(g)
    local head = "Gold pro Stunde: " .. (rate and Money(rate) or WeintCodex.ColorText("textMuted", "noch zu kurz"))
    local money, worth, unknown = QX.GphTotals(g)
    local tail = Duration(QX.GphElapsed(g)) .. "  ·  " .. Money(money + worth)
    if unknown > 0 then tail = tail .. WeintCodex.ColorText("textMuted", ("  (+%d ohne Preis)"):format(unknown)) end
    if not g.running then tail = tail .. "  ·  " .. WeintCodex.ColorText("gold", "angehalten") end
    return head, tail
end
local function BuildGph()
    gphBox = CreateFrame("Button", "WeintCodexGoldPerHour", UIParent)
    gphBox:SetSize(220, 38)
    gphBox:SetFrameStrata("MEDIUM")
    gphBox.kachel = K.Kachel(gphBox, { shadow = 3 })
    gphBox.head = K.NewText(gphBox, 11, "OVERLAY")
    gphBox.head:SetPoint("TOPLEFT", gphBox, "TOPLEFT", 8, -6)
    gphBox.head:SetPoint("RIGHT", gphBox, "RIGHT", -8, 0)
    gphBox.head:SetJustifyH("LEFT")
    gphBox.tail = K.NewText(gphBox, 10, "OVERLAY")
    gphBox.tail:SetPoint("TOPLEFT", gphBox.head, "BOTTOMLEFT", 0, -3)
    gphBox.tail:SetPoint("RIGHT", gphBox, "RIGHT", -8, 0)
    gphBox.tail:SetJustifyH("LEFT")
    gphBox:RegisterForClicks("LeftButtonUp")
    gphBox:SetScript("OnClick", function() QX.GphToggleWindow() end)
    gphBox:SetScript("OnUpdate", function(self, el)
        self._acc = (self._acc or 0) + (el or 0)
        if self._acc < 1 then return end
        self._acc = 0
        QX.GphRefresh()
    end)
    gphBox.WCShowForUnlock = function(self, on) self._unlock = on and true or nil QX.GphShow() end
    K.RegisterMover(gphBox, "lootgph", "Gold pro Stunde", K.Layout("lootgph"))
    gphBox:Hide()
end
function QX.GphShow()
    if not gphBox then return end
    local on = (Get("gphBox") or gphBox._unlock) and true or false
    gphBox:SetShown(on)
    if not on and gphWin then gphWin:Hide() end
    if on then QX.GphRefresh() end
end
local function FillWindow()
    local w, g = gphWin, QX.Session()
    if not (w and g) then return end
    local head, tail = QX.GphLines(g)
    w.rate:SetText(head)
    local money, worth, unknown = QX.GphTotals(g)
    w.sum:SetText(tail .. "\nGold: " .. Money(money) .. "   Gegenstände: " .. Money(worth))
    w.toggle:SetText(g.running and "Stopp" or "Start")
    local list = w.list
    for i = #list, 1, -1 do list[i] = nil end
    for id, n in pairs(g.items) do
        local v, src = QX.ItemValue(id)
        list[#list + 1] = { id = id, n = n, v = v and v * n or nil, src = src }
    end
    table.sort(list, function(a, b)
        if (a.v ~= nil) ~= (b.v ~= nil) then return a.v ~= nil end
        if a.v and b.v and a.v ~= b.v then return a.v > b.v end
        return a.id < b.id
    end)
    for i, r in ipairs(w.rows) do
        local e = list[i]
        if i == QX.GPH_ROWS and #list > QX.GPH_ROWS then
            r.icon:SetTexture(nil)
            r.name:SetText(WeintCodex.ColorText("textMuted", ("und %d weitere"):format(#list - QX.GPH_ROWS + 1)))
            r.value:SetText("")
            r:Show()
        elseif e then
            local gn = _G.C_Item and _G.C_Item.GetItemNameByID and K.Plain(_G.C_Item.GetItemNameByID(e.id))
            local ic = _G.C_Item and _G.C_Item.GetItemIconByID and K.Plain(_G.C_Item.GetItemIconByID(e.id))
            r.icon:SetTexture(ic or 134400)
            r.name:SetText((type(gn) == "string" and gn or ("Gegenstand " .. e.id)) .. (e.n > 1 and (" ×" .. e.n) or ""))
            r.value:SetText(e.v and Money(e.v) or WeintCodex.ColorText("textMuted", "ohne Preis"))
            r:Show()
        else
            r:Hide()
        end
    end
    local shown = math.min(#list, QX.GPH_ROWS)
    w.empty:SetShown(shown == 0)
    w:SetHeight(92 + math.max(shown, 1) * 20)
end
local function BuildWindow()
    local w = CreateFrame("Frame", "WeintCodexGoldPerHourList", UIParent)
    w:SetSize(320, 112)
    w:SetFrameStrata("DIALOG")
    w:SetPoint("TOPLEFT", gphBox, "BOTTOMLEFT", 0, -4)
    w:SetClampedToScreen(true)
    w.kachel = K.Kachel(w, { shadow = 4 })
    w.rate = K.NewText(w, 12, "OVERLAY")
    w.rate:SetPoint("TOPLEFT", w, "TOPLEFT", 10, -8)
    w.sum = K.NewText(w, 10, "OVERLAY")
    w.sum:SetPoint("TOPLEFT", w.rate, "BOTTOMLEFT", 0, -4)
    w.sum:SetJustifyH("LEFT")
    w.close = WeintCodex.CreateButton(w, { text = "×", kind = "ghost", height = 18, size = 13,
        tooltip = "Schließen", onClick = function() w:Hide() end })
    w.close:SetWidth(20)
    w.close:SetPoint("TOPRIGHT", w, "TOPRIGHT", -4, -3)
    w.toggle = WeintCodex.CreateButton(w, { text = "Start", kind = "secondary", height = 22, size = 11,
        onClick = function()
            local g = QX.Session()
            if g and g.running then QX.GphStop() else QX.GphStart() end
        end })
    w.toggle:SetWidth(80)
    w.toggle:SetPoint("BOTTOMLEFT", w, "BOTTOMLEFT", 10, 8)
    w.reset = WeintCodex.CreateButton(w, { text = "Zurücksetzen", kind = "ghost", height = 22, size = 11,
        tooltip = "Gold, Beute und Zeit dieser Sitzung auf null.", onClick = function() QX.GphReset() end })
    w.reset:SetWidth(110)
    w.reset:SetPoint("LEFT", w.toggle, "RIGHT", 8, 0)
    w.rows, w.list = {}, {}
    for i = 1, QX.GPH_ROWS do
        local r = CreateFrame("Frame", nil, w)
        r:SetHeight(18)
        r:SetPoint("TOPLEFT", w, "TOPLEFT", 10, -54 - (i - 1) * 20)
        r:SetPoint("RIGHT", w, "RIGHT", -10, 0)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(16, 16)
        r.icon:SetPoint("LEFT", r, "LEFT", 0, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.value = K.NewText(r, 10, "OVERLAY")
        r.value:SetPoint("RIGHT", r, "RIGHT", 0, 0)
        r.value:SetJustifyH("RIGHT")
        r.name = K.NewText(r, 10, "OVERLAY")
        r.name:SetPoint("LEFT", r.icon, "RIGHT", 5, 0)
        r.name:SetPoint("RIGHT", r.value, "LEFT", -6, 0)
        r.name:SetJustifyH("LEFT")
        r.name:SetWordWrap(false)
        r:Hide()
        w.rows[i] = r
    end
    w.empty = K.NewText(w, 10, "OVERLAY")
    w.empty:SetPoint("TOPLEFT", w, "TOPLEFT", 10, -56)
    w.empty:SetText(WeintCodex.ColorText("textMuted", "Noch nichts erbeutet."))
    w:Hide()
    gphWin = w
    QX.gphWin = w
end
function QX.GphToggleWindow()
    if not gphBox then return end
    if not gphWin then BuildWindow() end
    if gphWin:IsShown() then gphWin:Hide() return end
    FillWindow()
    gphWin:Show()
end
function QX.GphRefresh()
    if gphBox and gphBox:IsShown() then
        local a, b = QX.GphLines()
        gphBox.head:SetText(a)
        gphBox.tail:SetText(b)
    end
    if gphWin and gphWin:IsShown() then FillWindow() end
end

--------------------------------------------------
-- Taschendiebstahl (1.0.7.2, Wunsch: "bei Fehlschlag kommt die rote
-- Meldung, beim Erfolg nichts - toll waere eine Meldung in gruen")
--------------------------------------------------
-- Nach dem eigenen Taschendiebstahl (Zauber 921 oder gleicher Name) zeigt,
-- was binnen QX.PP_WINDOW Sekunden an Beute und Geld kommt, die Leiste des
-- Spiels fuer Meldungen (UIErrorsFrame) in Gruen - dieselbe Stelle wie die
-- rote Meldung beim Fehlschlag. Nur Schurken; Schalter pickpocketMsg.
QX.PP_SPELL, QX.PP_WINDOW = 921, 10
QX.ppAt = -100
function QX.IsPickpocket(id)
    if K.IsSecret(id) or type(id) ~= "number" then return false end
    if id == QX.PP_SPELL then return true end
    local cs = _G.C_Spell
    local a = cs and cs.GetSpellName and K.Plain(cs.GetSpellName(id))
    local b = cs and cs.GetSpellName and K.Plain(cs.GetSpellName(QX.PP_SPELL))
    return type(a) == "string" and a == b
end
function QX.PickpocketShow(text)
    local ef = _G.UIErrorsFrame
    local g = C.successBright or C.success
    if ef and ef.AddMessage then ef:AddMessage(text, g[1], g[2], g[3], 1) end
end
function QX.PickpocketLoot(link, n, now)
    if not Get("pickpocketMsg") or (now or Now()) - QX.ppAt > QX.PP_WINDOW then return false end
    QX.PickpocketShow("Taschendiebstahl: " .. link .. (n and n > 1 and (" ×" .. n) or ""))
    return true
end

--------------------------------------------------
-- Schliesskassetten (Tooltip)
--------------------------------------------------

local function OnItem(tt, data)
    if not Get("lockboxTip") then return end
    if tt ~= _G.GameTooltip and tt ~= _G.ItemRefTooltip then return end
    if tt.IsForbidden and tt:IsForbidden() then return end
    local AP = WeintCodex.UIAuctionPrices
    local id = AP and AP.ItemIdOf and AP.ItemIdOf(tt, data)
    local need = id and WeintCodex.LockboxData and WeintCodex.LockboxData[id]
    if not need then return end
    local m, b = C.textMuted, C.textBright
    tt:AddDoubleLine("Schlossknacken nötig", tostring(need), m[1], m[2], m[3], b[1], b[2], b[3])
end

--------------------------------------------------
-- Flugpunkte
--------------------------------------------------

local function FlightStore()
    local st = K.CharState and K.CharState()
    if not st then return nil end
    st.flights = st.flights or { known = {}, all = {} }
    st.flights.pos = st.flights.pos or {}
    return st.flights
end
-- 1.0.8.14 (Bildschirmfoto: "Flugpunkt in der Naehe: zzOLDRiverglades,
-- Farholde Keep" im Vorgebirge des Huegellands, waehrend des Flugs): die
-- Flugkarte des Clients liefert auch stillgelegte Punkte - Blizzard setzt
-- "zz" davor (zzOLD...) oder schreibt DEPRECATED/UNUSED in den Namen. Die
-- kann niemand entdecken; ihre Lage ist alt. Sie zaehlen nirgends.
QX.DEAD_NODE = { "^zz", "deprecated", "unused" }
function QX.DeadNode(name)
    if type(name) ~= "string" then return true end
    local l = name:lower()
    for _, p in ipairs(QX.DEAD_NODE) do if l:find(p) then return true end end
    return false
end
-- Beim Oeffnen einer Flugkarte: alle Punkte mit Stand merken.
function QX.ReadTaxi()
    local tm = _G.C_TaxiMap
    local s = FlightStore()
    if not (tm and tm.GetAllTaxiNodes and s and _G.GetTaxiMapID) then return 0 end
    local ok, nodes = pcall(tm.GetAllTaxiNodes, K.Plain(_G.GetTaxiMapID()))
    if not (ok and type(nodes) == "table") then return 0 end
    local E = _G.Enum and _G.Enum.FlightPathState
    local n = 0
    for _, nd in ipairs(nodes) do
        local name = K.Plain(nd.name)
        if type(name) == "string" and QX.DeadNode(name) then
            -- auch frueher Gemerktes weg (vor 1.0.8.14 gespeichert)
            s.all[name], s.pos[name], s.known[name] = nil, nil, nil
        elseif type(name) == "string" then
            s.all[name] = true
            -- 1.0.7.30: Lage des Punkts in der Welt (Kontinent, Norden,
            -- Westen), damit die Erinnerung nach Entfernung kommt.
            local p = nd.position
            local x, y = p and p.x, p and p.y
            if p and p.GetXY then x, y = p:GetXY() end
            x, y = K.Plain(x), K.Plain(y)
            if type(x) == "number" and type(y) == "number" then
                local c, wn, ww = K.ToWorld(K.Plain(_G.GetTaxiMapID()), x, y)
                if c then s.pos[name] = { c, wn, ww } end
            end
            local st = K.Plain(nd.state)
            if E and (st == E.Current or st == E.Reachable) then s.known[name] = true n = n + 1 end
        end
    end
    s.read = true
    return n
end
-- Ein noch nicht entdeckter Punkt, dessen Name mit dem Ort beginnt.
function QX.MissingFlight(zone, sub)
    local s = FlightStore()
    if not (s and s.read) then return nil end
    for name in pairs(s.all) do
        if not s.known[name] and not QX.DeadNode(name) then
            local head = name:match("^([^,]+)")
            if head and ((sub and sub ~= "" and head == sub) or (zone and head == zone) or (zone and name:find(zone, 1, true))) then
                return name
            end
        end
    end
    return nil
end
local reminded = {}
-- 1.0.7.30 (Spieler: "zu nah dran, man sieht meist schon den Greifen-
-- meister"): bisher nur ueber den Namen des Ortes - der faellt erst im
-- Ort selbst. Jetzt zusaetzlich nach Entfernung: ein unentdeckter Punkt
-- naeher als QX.FLIGHT_YARDS Meter (Weltkoordinaten, Lage von der Flugkarte).
QX.FLIGHT_YARDS = 600
QX.FLIGHT_EVERY = 3
function QX.NearFlight(c, n, w, s)
    if not (c and s and s.read and s.pos) then return nil end
    local best, bd
    for name, p in pairs(s.pos) do
        if not s.known[name] and not reminded[name] and p[1] == c and not QX.DeadNode(name) then
            local dn, dw = p[2] - n, p[3] - w
            local d = math.sqrt(dn * dn + dw * dw)
            if d <= QX.FLIGHT_YARDS and (not bd or d < bd) then best, bd = name, d end
        end
    end
    return best, bd
end
-- 1.0.7.48 (Wunsch: "diese Meldung soll gross im Hauptfenster sein, wie
-- die Flugpunkterinnerung auch"; 1.0.7.47 rief diese Funktion schon auf,
-- sie fehlte aber - Fehlerbericht "attempt to call a nil value"): wie
-- RT.RemindTaxi - gross in der Mitte, Zeile im Chat, leiser Ton.
function QX.BigFlight(head, text)
    local col = C.gold
    if col and _G.RaidNotice_AddMessage and _G.RaidWarningFrame then
        pcall(_G.RaidNotice_AddMessage, _G.RaidWarningFrame, head, { r = col[1], g = col[2], b = col[3] })
    end
    Say(text)
    if _G.PlaySound and _G.SOUNDKIT and _G.SOUNDKIT.MAP_PING then pcall(_G.PlaySound, _G.SOUNDKIT.MAP_PING, "Master") end
end

function QX.CheckFlightNear()
    if not Get("flightRemind") or K.InCombat() then return end
    -- Im Flug landet man nicht: vorbeifliegen ist kein "in der Naehe".
    if K.Bool(_G.UnitOnTaxi and _G.UnitOnTaxi("player"), false) then return end
    local c, n, w = K.PlayerWorld()
    local name, d = QX.NearFlight(c, n, w, FlightStore())
    if name then
        reminded[name] = true
        local m = math.floor(d / 10 + 0.5) * 10
        QX.BigFlight(string.format("Flugpunkt in der Nähe: %s (%d m)", name, m),
            string.format("Flugpunkt in der Nähe noch nicht entdeckt: %s (etwa %d m) – sprich mit dem Flugmeister.", name, m))
    end
end
local flightAcc = 0
local flightTick = CreateFrame("Frame")
flightTick:SetScript("OnUpdate", K.Measured("Helfer", function(_, el)
    flightAcc = flightAcc + (el or 0)
    if flightAcc < QX.FLIGHT_EVERY then return end
    flightAcc = 0
    QX.CheckFlightNear()
end))
function QX.CheckFlight()
    if not Get("flightRemind") then return end
    if K.Bool(_G.UnitOnTaxi and _G.UnitOnTaxi("player"), false) then return end   -- 1.0.8.14: nicht im Flug
    local zone = _G.GetZoneText and K.Plain(_G.GetZoneText())
    local sub = _G.GetSubZoneText and K.Plain(_G.GetSubZoneText())
    local name = QX.MissingFlight(type(zone) == "string" and zone or nil, type(sub) == "string" and sub or nil)
    if name and not reminded[name] then
        reminded[name] = true
        QX.BigFlight("Flugpunkt hier: " .. name, "Flugpunkt hier noch nicht entdeckt: " .. name .. " – sprich mit dem Flugmeister.")
    end
end

--------------------------------------------------
-- Start und Seite
--------------------------------------------------

function QX.Enable()
    if QX.enabled then return end
    QX.enabled = true
    BuildCross() BuildRing() BuildTimer() BuildHM() BuildFeed() BuildGph()
    QX.moneyLast = ReadMoney()
    local tdp, e = _G.TooltipDataProcessor, _G.Enum and _G.Enum.TooltipDataType
    if tdp and tdp.AddTooltipPostCall and e and e.Item then
        pcall(tdp.AddTooltipPostCall, e.Item, K.Measured("Schließkassetten", OnItem))
    end
    local ev = CreateFrame("Frame")
    for _, n in ipairs({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "GROUP_ROSTER_UPDATE",
        "PLAYER_ROLES_ASSIGNED", "UNIT_POWER_UPDATE", "CHAT_MSG_LOOT", "TAXIMAP_OPENED",
        "ZONE_CHANGED", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD",
        "UNIT_SPELLCAST_SUCCEEDED", "CHAT_MSG_MONEY", "PLAYER_MONEY", "PLAYER_LOGOUT" }) do
        pcall(ev.RegisterEvent, ev, n)
    end
    ev:SetScript("OnEvent", K.Measured("Helfer", function(_, event, a1, a2, a3)
        if event == "PLAYER_MONEY" then QX.OnMoneyChanged() return end
        if event == "PLAYER_LOGOUT" then QX.GphLogout() return end
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            if a1 == "player" and QX.IsPickpocket(a3) then QX.ppAt = Now() end
            return
        end
        if event == "CHAT_MSG_MONEY" then
            QX.OnMoneyMessage()
            if Get("pickpocketMsg") and Now() - QX.ppAt <= QX.PP_WINDOW and type(a1) == "string" and not K.IsSecret(a1) then
                local amount = a1:match(":%s*(.-)%.?$") or a1
                QX.PickpocketShow("Taschendiebstahl: " .. amount)
            end
            return
        end
        if event == "UNIT_POWER_UPDATE" then if hm and hm:IsShown() then QX.PowerHM(a1) end return end
        if event == "CHAT_MSG_LOOT" then
            local link, n = QX.ParseLoot(a1)
            if link then QX.PickpocketLoot(link, n) QX.GphItem(link, n) end
            if not Get("lootFeed") then return end
            if link then
                local id = tonumber(link:match("item:(%d+)"))
                local icon = id and _G.C_Item and _G.C_Item.GetItemIconByID and _G.C_Item.GetItemIconByID(id)
                QX.AddFeed(icon, link .. (n > 1 and (" ×" .. n) or ""))
            end
            return
        end
        if event == "TAXIMAP_OPENED" then QX.ReadTaxi() return end
        if event:find("^ZONE_CHANGED") then QX.CheckFlight() return end
        QX.UpdateCross() QX.UpdateRing() QX.UpdateTimer(event) QX.UpdateHM()
        if event == "PLAYER_ENTERING_WORLD" then
            QX.ApplyQueue() QX.CheckFlight()
            if not QX.gphLogged then
                QX.gphLogged = true
                QX.GphLogin(K.Plain(a1) == true)
                QX.moneyLast = ReadMoney()
            end
        end
    end))
    QX.Apply()
end

function QX.Apply()
    QX.UpdateCross() QX.UpdateRing() QX.UpdateHM() QX.ApplyQueue() QX.GphShow()
    if timer and not Get("combatTimer") and not timer._unlock then timer:Hide() end
end

local function Build(B)
    B:Section("Im Kampf", "Kleine Anzeigen – alle ab Werk aus. Verschieben im Gestaltungsmodus.")
    B:Row({ type = "toggle", label = "Fadenkreuz", key = "crosshair",
            description = "Ein kleines Kreuz in der Bildmitte, nur im Kampf." },
          { type = "toggle", label = "Kampftimer", key = "combatTimer",
            description = "Wie lange der Kampf schon läuft; danach kurz die Dauer des letzten." })
    B:Row({ type = "toggle", label = "Mausring", key = "mouseRing",
            description = "Ein Ring um den Mauszeiger, damit du ihn schneller findest." },
          { type = "toggle", label = "Mausring nur im Kampf", key = "mouseRingCombat",
            disabled = function() return not K.Get(KEY, "mouseRing") end })
    B:Row({ type = "toggle", label = "Mana der Heiler", key = "healerMana",
            description = "Das Mana der Heiler deiner Gruppe als kleine Leisten." },
          { type = "empty" })
    B:Section("Unterwegs")
    B:Row({ type = "toggle", label = "Beute-Feed", key = "lootFeed",
            description = "Was du bekommst, kurz mit Symbol am Bildschirmrand." },
          { type = "toggle", label = "Schließkassetten im Tooltip", key = "lockboxTip",
            description = "Welche Fertigkeit im Schlossknacken eine Kassette braucht." })
    B:Row({ type = "toggle", label = "Flugpunkte erinnern", key = "flightRemind",
            description = "Großer Hinweis in der Bildschirmmitte (und im Chat), wenn ein noch nicht entdeckter Flugpunkt näher als etwa 600 m ist oder du sein Gebiet betrittst. Erst, nachdem du einmal eine Flugkarte geöffnet hast." },
          { type = "toggle", label = "Instanzen zählen", key = "instTracker",
            description = "Beim Betreten: wie viele neue Instanzen du in der letzten Stunde betreten hast (Grenze 10 je Konto). Beim Verlassen: wie lange. Liste: /wcui instanzen." })
    B:Row({ type = "toggle", label = "Taschendiebstahl melden", key = "pickpocketMsg",
            description = "Schurke: was du gestohlen hast, groß in Grün in der Bildschirmmitte – wo bei Fehlschlag die rote Meldung steht." },
          { type = "toggle", label = "Gold pro Stunde", key = "gphBox",
            description = "Kleines Feld: erbeutetes Gold und der Wert der Beute (Händler- oder eigener Auktionspreis) je Stunde. Klick darauf zeigt alles aus dieser Sitzung, mit Start/Stopp und Zurücksetzen." })
    B:Note("Gruppe betrachten – Stufe und Gegenstandsstufe aller in der Gruppe: /wcui inspekt.")
    -- 1.1.17.0: hoechstens 15 sichtbare Einstellungen je Seite - die
    -- Feinheiten von Gold pro Stunde und die Warteschlange unter "Erweitert".
    B:Advanced()
    B:Row({ type = "toggle", label = "Gold pro Stunde: erst auf Klick starten", key = "gphManual",
            description = "Nach dem Zurücksetzen zählt Gold pro Stunde erst, wenn du im Feld auf Start klickst.",
            disabled = function() return not K.Get(KEY, "gphBox") end },
          { type = "toggle", label = "Gold pro Stunde: Sitzung behalten", key = "gphKeep",
            description = "Die Sitzung läuft nach dem Ausloggen beim nächsten Einloggen weiter (die Zeit dazwischen zählt nicht). Ein /reload beendet sie nie.",
            disabled = function() return not K.Get(KEY, "gphBox") end })
    B:Row({ type = "slider", label = "Zauber-Warteschlange", key = "spellQueue", min = 0, max = 400, step = 10,
            format = function(v) return v == 0 and "wie im Spiel" or (v .. " ms") end,
            description = "Wie früh du den nächsten Zauber drücken darfst. „Wie im Spiel“ lässt die Einstellung des Spiels unberührt." },
          { type = "empty" })
    B:EndAdvanced()
end

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(QX.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
    mod.pages[#mod.pages + 1] = { key = "helfer", label = "Helfer", build = Build }
    local enable = mod.Enable
    mod.Enable = function(...)
        if enable then enable(...) end
        local ok, err = pcall(QX.Enable)
        if not ok then K.Report("helfer", err) end
    end
end
K.Listen(function(kind, key)
    if (kind == "active" or kind == "setting") and key == KEY and QX.enabled then QX.Apply() end
end)

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/qolextra.lua", function() return { hmBars = hmBars, feedLines = feedLines, reminded = reminded } end)
