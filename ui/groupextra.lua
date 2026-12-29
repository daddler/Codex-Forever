--------------------------------------------------
-- WeintCodex :: Oberflaeche - Ziel der Mitspieler, Buffs von anderen (1.0.5.13)
--------------------------------------------------
-- Wunsch (mit Bild der Gruppenrahmen):
--   1. "in der Gruppe einsehen, welcher Spieler welches Ziel hat" - unter
--      dem Namen eine kleine Zeile "» Zielname" (UnitName(unit.."target")).
--      Hat er dasselbe Ziel wie du, in der Akzentfarbe.
--   2. "der Magier hat mich gebufft, aber den Buff sehe ich nicht" - die
--      Rahmen des Spiels zeigen nur Buffs, die DU selbst wirken koenntest
--      (Filter des Spiels, geschuetzt - ihn zu ersetzen hiesse Taint). Darum
--      eine eigene kleine Reihe oben rechts: Buffs von ANDEREN (Intelligenz,
--      Mal der Wildnis, Segen ...), hoechstens groupOtherMax.
--      Forever gibt Addons Auren im Kampf nicht heraus: gelesen wird nur
--      ausserhalb des Kampfes; im Kampf bleibt stehen, was davor galt (Buffs
--      dieser Art halten 30-60 Minuten), danach wird nachgelesen.
-- Fuer die Rahmen des Spiels (ui/gamegroup.lua) und die eigenen Kacheln
-- (ui/groupframes.lua). Kein Feld der Rahmen des Spiels wird geschrieben.
--------------------------------------------------

local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "groupframes"

WeintCodex.UIGroupExtra = {}
local GX = WeintCodex.UIGroupExtra

GX.DEFAULTS = { groupTargets = true, groupOtherBuffs = true, groupOtherMax = 4, groupTargetBar = true }
GX.ICON = 12
GX.BAR_W, GX.BAR_H = 72, 14   -- wie der kleine Fokusbalken (Bild des Spielers)

local function Opt(k) return K.Get(KEY, k) end
local over = setmetatable({}, { __mode = "k" })   -- [Rahmen] = Zusatz
GX.over = over

local function InCombat() return _G.InCombatLockdown and K.Bool(_G.InCombatLockdown(), false) or false end

-- Rahmen mit Einheit: { frame, unit } ueber beide Arten.
local list = {}
function GX.Frames()
    for i = #list, 1, -1 do list[i] = nil end
    local GG = WeintCodex.UIGameGroup
    if GG and GG.active and GG.Frames then
        local n = 0
        for _, f in ipairs(GG.Frames()) do
            n = n + 1
            if GX.UnitOf(f) and f.IsShown and K.Bool(f:IsShown(), true) then list[#list + 1] = f end
        end
        GX.gameFrames = n
    end
    local GF = WeintCodex.UIGroupFrames
    for _, b in ipairs(GF and GF.buttons or {}) do
        if b._wcUnit and b.IsShown and K.Bool(b:IsShown(), true) then list[#list + 1] = b end
    end
    return list
end

-- 1.0.5.15 (Feedback: "Buffs immer noch nicht"): f.unit kann am Rahmen
-- des Spiels geheim sein - dann wurde der Rahmen uebersprungen. Weitere
-- Wege: displayedUnit, das Attribut "unit" (vom Kopfrahmen gesetzt).
function GX.UnitOf(f)
    if type(f._wcUnit) == "string" then return f._wcUnit end
    for _, k in ipairs({ "unit", "displayedUnit" }) do
        local v = K.Plain(f[k])
        if type(v) == "string" and v ~= "" then return v end
    end
    if f.GetAttribute then
        local ok, v = pcall(f.GetAttribute, f, "unit")
        v = ok and K.Plain(v) or nil
        if type(v) == "string" and v ~= "" then return v end
    end
    return nil
end
local UnitOf = GX.UnitOf

local function Over(f)
    local o = over[f]
    if o then return o end
    o = CreateFrame("Frame", nil, f)
    o:SetAllPoints(f)
    o:SetFrameLevel((f:GetFrameLevel() or 1) + 6)
    o:EnableMouse(false)
    o.target = K.NewText(o, 9, "OVERLAY")
    o.target:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -16)
    o.target:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -16)
    o.target:SetJustifyH("CENTER")
    o.target:SetWordWrap(false)
    if o.target.SetShadowOffset then o.target:SetShadowOffset(1, -1) end
    o.icons = {}
    over[f] = o
    return o
end

local function Icon(o, i)
    local t = o.icons[i]
    if t then return t end
    t = o:CreateTexture(nil, "OVERLAY")
    t:SetSize(GX.ICON, GX.ICON)
    t:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    t:SetPoint("TOPRIGHT", o, "TOPRIGHT", -3 - (i - 1) * (GX.ICON + 1), -3 - 13)
    o.icons[i] = t
    return t
end

-- 1.1.43.0: am eigenen Rahmen an den Platz aus dem Editor
-- (ui/groupplace.lua). An den Rahmen des Spiels bleibt er oben rechts.
local function PlaceIcon(f, o, t, i)
    local GP = WeintCodex.UIGroupPlace
    if type(f._wcUnit) ~= "string" or not _G.rawget(f, "_wc") then return end
    local left, top, bw, _, grow = GP.Rect("missing", f:GetWidth(), f:GetHeight())
    local size = GP.Size("missing")
    t:SetSize(size, size)
    t:ClearAllPoints()
    if grow == "LEFT" then
        t:SetPoint("TOPRIGHT", o, "TOPLEFT", left + bw - (i - 1) * (size + 1), -top)
    else
        t:SetPoint("TOPLEFT", o, "TOPLEFT", left + (i - 1) * (size + 1), -top)
    end
end

-- 1.1.10.3 (Spieler, Bild eines 10er-Schlachtzugs: "Das Ziel des Ziels
-- ueberlappt im 10er und mehr"): der Balken stand immer RECHTS neben dem
-- Rahmen - bei mehreren Spalten mitten auf dem Rahmen daneben. Jetzt rechts,
-- wenn dort frei ist; sonst links; sonst (mittlere Spalten) die Zeile
-- "» Zielname" im Rahmen statt des Balkens. Gemessen an den Rahmen selbst
-- (Bildschirmlage), nicht an einer angenommenen Anordnung; nur ausserhalb
-- des Kampfes neu bestimmt (im Kampf verschiebt das Spiel keine Rahmen).
GX.BAR_GAP = 3
GX.SIDE_EVERY = 2
local sideOf = setmetatable({}, { __mode = "k" })   -- [Rahmen] = "RIGHT"/"LEFT"/"NONE"
GX.sideOf = sideOf
local rl, rr, rt, rb = {}, {}, {}, {}
local sidesAt = -100

local function ScreenRect(fr)
    if not (fr and fr.GetLeft) then return nil end
    local l, r, t, b = K.Plain(fr:GetLeft()), K.Plain(fr:GetRight()), K.Plain(fr:GetTop()), K.Plain(fr:GetBottom())
    if type(l) ~= "number" or type(r) ~= "number" or type(t) ~= "number" or type(b) ~= "number" then return nil end
    local sc = fr.GetEffectiveScale and K.Plain(fr:GetEffectiveScale())
    if type(sc) ~= "number" or sc <= 0 then sc = 1 end
    return l * sc, r * sc, t * sc, b * sc
end

-- Ist das Rechteck x1..x2, y1..y2 frei von allen anderen Rahmen und auf dem
-- Bildschirm? (1 Punkt Spiel, damit sich beruehrende Kanten nicht zaehlen.)
local function Free(i, n, x1, x2, y1, y2, sw)
    if x1 < 0 or (sw and x2 > sw) then return false end
    for j = 1, n do
        if j ~= i and rl[j] and x1 < rr[j] - 1 and x2 > rl[j] + 1 and y1 < rt[j] - 1 and y2 > rb[j] + 1 then
            return false
        end
    end
    return true
end

function GX.Sides(force)
    if InCombat() then return false end
    local now = (_G.GetTime and K.Plain(_G.GetTime())) or 0
    if not force and now - sidesAt < GX.SIDE_EVERY then return false end
    sidesAt = now
    local n = #list
    for i = 1, n do rl[i], rr[i], rt[i], rb[i] = ScreenRect(list[i]) end
    for i = n + 1, #rl do rl[i], rr[i], rt[i], rb[i] = nil, nil, nil, nil end
    local sw
    local up = _G.UIParent
    if up and up.GetRight then
        local r = K.Plain(up:GetRight())
        local sc = up.GetEffectiveScale and K.Plain(up:GetEffectiveScale()) or 1
        if type(r) == "number" and type(sc) == "number" then sw = r * sc end
    end
    for i = 1, n do
        local f = list[i]
        local side = "RIGHT"
        if rl[i] then
            local sc = f.GetEffectiveScale and K.Plain(f:GetEffectiveScale())
            if type(sc) ~= "number" or sc <= 0 then sc = 1 end
            local w, h = (GX.BAR_W + GX.BAR_GAP) * sc, GX.BAR_H * sc
            local cy = (rt[i] + rb[i]) / 2
            local y1, y2 = cy - h / 2, cy + h / 2
            if Free(i, n, rr[i], rr[i] + w, y1, y2, sw) then side = "RIGHT"
            elseif Free(i, n, rl[i] - w, rl[i], y1, y2, sw) then side = "LEFT"
            else side = "NONE" end
        end
        sideOf[f] = side
    end
    return true
end

-- Ziel eines Mitspielers.
function GX.UpdateTarget(f)
    local o = Over(f)
    local u = UnitOf(f)
    local barOn = Opt("groupTargetBar") and sideOf[f] ~= "NONE"
    if not (Opt("groupTargets") and u) or barOn or not (_G.UnitExists and K.Bool(_G.UnitExists(u .. "target"), false)) then
        o.target:SetText("")
        return nil
    end
    local name = _G.UnitName and _G.UnitName(u .. "target")
    if type(name) == "nil" then o.target:SetText("") return nil end
    local plain = K.Plain(name)
    if type(plain) == "string" then o.target:SetText("» " .. plain) else o.target:SetText(name) end
    local same = _G.UnitIsUnit and K.Bool(_G.UnitIsUnit(u .. "target", "target"), false)
    local c = same and (C.accent or C.textBright) or C.textMuted
    o.target:SetTextColor(c[1], c[2], c[3], 1)
    return name
end

-- Ein Buff an Stelle i: icon, mine (true/false/nil), dauer (Zahl/nil) -
-- oder nil, wenn dort keiner ist. 1.0.5.14 (Feedback: "Buffs sieht man immer
-- noch nicht"): drei Wege, weil Forever nicht jeden kennt, und nie ein
-- Vergleich mit einem Wert, der geheim sein koennte (type() statt ~= nil).
-- Ein unlesbares Feld heisst "unbekannt", nicht "weglassen".
function GX.BuffAt(u, i)
    local ua = _G.C_UnitAuras
    if ua and type(ua.GetAuraDataByIndex) == "function" then
        local ok, a = pcall(ua.GetAuraDataByIndex, u, i, "HELPFUL")
        if ok and type(a) == "table" then
            if type(a.icon) == "nil" then return nil end
            -- 1.0.5.16 (/wcui gruppe: "player: 4 gelesen, 0 gezeigt"):
            -- isFromPlayerOrPlayerPet heisst "von IRGENDEINEM Spieler", nicht
            -- "von dir" - so fiel der Buff des Magiers heraus. Von dir ist nur,
            -- was sourceUnit als dich nennt.
            local src, mine = K.Plain(a.sourceUnit), nil
            if type(src) == "string" and _G.UnitIsUnit then mine = K.Bool(_G.UnitIsUnit(src, "player"), false) end
            GX.via = "C_UnitAuras"
            return a.icon, mine, K.Plain(a.duration), K.Plain(a.name), K.Plain(a.spellId)
        end
        if ok then GX.via = "C_UnitAuras" return nil end
    end
    local fn = _G.UnitBuff or _G.UnitAura
    if type(fn) == "function" then
        local ok, name, icon, _, _, dur, _, caster, _, _, sid = pcall(fn, u, i, "HELPFUL")
        if not ok or type(name) == "nil" then return nil end
        GX.via = "UnitBuff"
        local c = K.Plain(caster)
        local mine = (type(c) == "string" and _G.UnitIsUnit) and K.Bool(_G.UnitIsUnit(c, "player"), false) or nil
        return icon, mine, K.Plain(dur), K.Plain(name), K.Plain(sid)
    end
    return nil
end

-- 1.0.5.17 (Wunsch: "nur klassenspezifische Buffs - den Magier
-- interessiert der Aspekt des Jaegers nicht; er soll sehen, wo Intelligenz
-- fehlt, der Druide, wo Mal der Wildnis fehlt"): die Reihe zeigt nur noch
-- die Gruppenbuffs DEINER Klasse, und nur dort, wo einer FEHLT - als
-- Symbol, rot getoent. Ein Buff zaehlt nur, wenn du ihn gelernt hast.
-- Zauber-IDs aus Classic (Art classic); erkannt wird ueber Nummer ODER
-- Namen (Raenge heissen gleich, Gruppenform zaehlt mit). Kann WeintCodex
-- einen Buff am Mitspieler nicht lesen, ist er tot, offline oder ausser
-- Sicht: kein Symbol - "weiss nicht" ist nicht "fehlt".
GX.CLASS_GROUP_BUFFS = {
    MAGE    = { { label = "Arkane Intelligenz", ids = { 1459, 23028 } } },
    DRUID   = { { label = "Mal der Wildnis", ids = { 1126, 21849 } } },
    PRIEST  = { { label = "Seelenstärke", ids = { 1243, 21562, 21564 } },
                { label = "Göttlicher Willen", ids = { 14752, 27681 } },
                { label = "Schattenschutz", ids = { 976, 27683 } } },
    PALADIN = { { label = "Segen", ids = { 19740, 19742, 20217, 1038, 19977, 20911,
                                         25782, 25894, 25898, 25895, 25890, 25899 } } },
}

local function SpellName(id)
    local cs = _G.C_Spell
    if cs and cs.GetSpellName then
        local ok, n = pcall(cs.GetSpellName, id)
        n = ok and K.Plain(n) or nil
        if type(n) == "string" then return n end
    end
    if cs and cs.GetSpellInfo then
        local ok, info = pcall(cs.GetSpellInfo, id)
        local n = ok and type(info) == "table" and K.Plain(info.name) or nil
        if type(n) == "string" then return n end
    end
    if _G.GetSpellInfo then
        local ok, n = pcall(_G.GetSpellInfo, id)
        n = ok and K.Plain(n) or nil
        if type(n) == "string" then return n end
    end
    return nil
end
local function SpellIcon(id)
    local cs = _G.C_Spell
    if cs and cs.GetSpellTexture then
        local ok, t = pcall(cs.GetSpellTexture, id)
        if ok and type(t) ~= "nil" then return t end
    end
    if _G.GetSpellTexture then
        local ok, t = pcall(_G.GetSpellTexture, id)
        if ok and type(t) ~= "nil" then return t end
    end
    return nil
end

-- Die Buffs, nach denen DU schaust: { { label, ids, names = {..}, icon } }.
-- Gelernt: irgendein Zauber der Reihe (true) - "unbekannt" (nil) zaehlt
-- mit, nur "sicher nicht" (false) faellt weg.
function GX.MyBuffs()
    local class
    if _G.UnitClass then
        local _, c = _G.UnitClass("player")
        class = K.Plain(c)
    end
    local out = {}
    local R = WeintCodex.UIReminders
    for _, fam in ipairs(GX.CLASS_GROUP_BUFFS[class or ""] or {}) do
        local known = false
        for _, id in ipairs(fam.ids) do
            local k = R and R._SpellKnown and R._SpellKnown(id)
            if k == nil then known = known or nil end
            if k == true or (R and R.KnownByName and R.KnownByName(id)) then known = true break end
        end
        if known ~= false then
            local names = {}
            for _, id in ipairs(fam.ids) do
                local n = SpellName(id)
                if n then names[n] = true end
            end
            out[#out + 1] = { label = fam.label, ids = fam.ids, names = names, icon = SpellIcon(fam.ids[1]) }
        end
    end
    return out
end

-- Wem in der Gruppe fehlt dein Gruppenbuff? (1.0.5.69, Bericht: "verliert
-- ein Gruppenmitglied den Buff durch Dispel oder Tod, kommt keine
-- Erinnerung".) Fuer die Erinnerungen (ui/reminders.lua): je Buffreihe
-- deiner Klasse die Namen derer, denen er sicher fehlt - lesbar, lebend,
-- online, in Sicht. Paladin nicht: seine Segen verteilt die Seite "Segen".
-- Nur ausserhalb des Kampfes gelesen, hoechstens alle GX.MISS_EVERY s.
GX.MISS_EVERY = 2
local missMemo = { at = -1e9, list = {} }
local PARTY_UNITS = { "party1", "party2", "party3", "party4" }
local RAID_UNITS = {}
for i = 1, 40 do RAID_UNITS[i] = "raid" .. i end
local function Plainly(fn, u, want)
    if type(fn) ~= "function" then return false end
    local ok, v = pcall(fn, u)
    v = ok and K.Plain(v) or nil
    if type(v) == "nil" then return false end
    return (v and true or false) == want
end
function GX.UnitMissing(u, fam)
    if not Plainly(_G.UnitExists, u, true) then return nil end
    if Plainly(_G.UnitIsDeadOrGhost, u, true) or Plainly(_G.UnitIsConnected, u, false)
       or Plainly(_G.UnitIsVisible, u, false) then return nil end
    for i = 1, 40 do
        local icon, _, _, name, sid = GX.BuffAt(u, i)
        if type(icon) == "nil" then return true end
        if type(name) ~= "string" and type(sid) ~= "number" then return nil end   -- unlesbar
        if type(name) == "string" and fam.names[name] then return false end
        if type(sid) == "number" then
            for _, id in ipairs(fam.ids) do if id == sid then return false end end
        end
    end
    return true
end
-- { { label, icon, names = { "Anna", ... } }, ... } - nur Reihen mit Fehlenden.
function GX.GroupMissing(now)
    now = now or (_G.GetTime and K.Plain(_G.GetTime())) or 0
    if now - missMemo.at < GX.MISS_EVERY and now >= missMemo.at then return missMemo.list end
    missMemo.at = now
    local list = {}
    missMemo.list = list
    if InCombat() then return list end
    local class
    if _G.UnitClass then local _, c = _G.UnitClass("player") class = K.Plain(c) end
    if class == "PALADIN" then return list end
    local units
    if _G.IsInRaid and K.Bool(_G.IsInRaid(), false) then units = RAID_UNITS
    elseif _G.IsInGroup and K.Bool(_G.IsInGroup(), false) then units = PARTY_UNITS
    else return list end
    for _, fam in ipairs(GX.MyBuffs()) do
        local names
        for _, u in ipairs(units) do
            if not (_G.UnitIsUnit and K.Bool(_G.UnitIsUnit(u, "player"), false)) and GX.UnitMissing(u, fam) == true then
                names = names or {}
                local n = _G.UnitName and K.Plain(_G.UnitName(u))
                names[#names + 1] = type(n) == "string" and n or u
            end
        end
        if names then list[#list + 1] = { label = fam.label, icon = fam.icon, names = names } end
    end
    return list
end

GX.lastRead = {}
function GX.UpdateBuffs(f)
    local o = Over(f)
    local u = UnitOf(f)
    local n = 0
    if Opt("groupOtherBuffs") and u then
        if InCombat() then return nil end   -- stehen lassen, was davor galt
        local now = (_G.GetTime and K.Plain(_G.GetTime())) or 0
        if not GX._mine or now - (GX._mineAt or -100) > 10 then GX._mine, GX._mineAt = GX.MyBuffs(), now end
        local mine = GX._mine
        -- Nur ein ausdrueckliches "tot" / "offline" / "nicht in Sicht" zaehlt.
        local function Is(fn, want)
            if type(fn) ~= "function" then return false end
            local ok, v = pcall(fn, u)
            v = ok and K.Plain(v) or nil
            if type(v) == "nil" then return false end
            return (v and true or false) == want
        end
        local gone = Is(_G.UnitIsDeadOrGhost, true) or Is(_G.UnitIsConnected, false) or Is(_G.UnitIsVisible, false)
        if #mine > 0 and not gone then
            local has, unsure, seen = {}, false, 0
            for i = 1, 40 do
                local icon, _, _, name, sid = GX.BuffAt(u, i)
                if type(icon) == "nil" then break end
                seen = seen + 1
                if type(name) ~= "string" and type(sid) ~= "number" then unsure = true end
                for fi, fam in ipairs(mine) do
                    if (type(name) == "string" and fam.names[name]) then has[fi] = true end
                    if type(sid) == "number" then
                        for _, id in ipairs(fam.ids) do if id == sid then has[fi] = true end end
                    end
                end
            end
            local missing = 0
            for fi, fam in ipairs(mine) do
                if not has[fi] and not unsure and fam.icon then
                    n = n + 1
                    missing = missing + 1
                    local t = Icon(o, n)
                    PlaceIcon(f, o, t, n)
                    t:SetTexture(fam.icon)
                    t:SetVertexColor(1, 0.45, 0.45, 1)
                    t:Show()
                end
            end
            GX.lastRead[u] = seen .. " gelesen, " .. missing .. " fehlen" .. (unsure and " (unlesbar - nichts gezeigt)" or "")
        end
    end
    for i = n + 1, #o.icons do o.icons[i]:Hide() end
    return n
end

-- 1.0.5.14 (Wunsch: "einen kleinen Balken rechts daneben"): rechts neben
-- jedem Rahmen das Leben des Ziels dieses Mitspielers - rot fuer Gegner,
-- gruen fuer Freunde. Werte gehen ungeprueft an den Balken (der nimmt auch
-- geheime), gerechnet wird nichts.
function GX.UpdateTargetBar(f)
    local o = Over(f)
    local u = UnitOf(f)
    local tu = u and (u .. "target")
    if not (Opt("groupTargetBar") and tu and sideOf[f] ~= "NONE" and _G.UnitExists and K.Bool(_G.UnitExists(tu), false)) then
        if type(o.wcBar) == "table" then o.wcBar:Hide() end
        return false
    end
    if type(o.wcBar) ~= "table" then
        -- 1.0.5.16 (Feedback: "Balken gar nicht gut - kleiner, daneben, mit
        -- kleiner Schrift und dem Namen des Ziels"): waagerecht rechts neben
        -- dem Rahmen, mittig, mit dem Namen im Balken.
        local b = CreateFrame("StatusBar", nil, o)
        b:SetStatusBarTexture(K.BAR_TEXTURE)
        b:SetSize(GX.BAR_W, GX.BAR_H)
        b.bg = b:CreateTexture(nil, "BACKGROUND")
        b.bg:SetAllPoints(b)
        b.bg:SetColorTexture(0, 0, 0, 0.7)
        b.edge = K.Border(b, 1, 0, 0, 0, 1, "OVERLAY")
        b.name = K.NewText(b, 8, "OVERLAY")
        b.name:SetPoint("LEFT", b, "LEFT", 2, 0)
        b.name:SetPoint("RIGHT", b, "RIGHT", -26, 0)
        b.pct = K.NewText(b, 8, "OVERLAY")
        b.pct:SetPoint("RIGHT", b, "RIGHT", -2, 0)
        b.pct:SetJustifyH("RIGHT")
        if b.pct.SetShadowOffset then b.pct:SetShadowOffset(1, -1) end
        b.name:SetJustifyH("LEFT")
        b.name:SetWordWrap(false)
        if b.name.SetShadowOffset then b.name:SetShadowOffset(1, -1) end
        o.wcBar = b
    end
    local b = o.wcBar
    local want = sideOf[f] or "RIGHT"
    if b._side ~= want and (not b._side or not InCombat()) then
        b:ClearAllPoints()
        if want == "LEFT" then b:SetPoint("RIGHT", f, "LEFT", -GX.BAR_GAP, 0)
        else b:SetPoint("LEFT", f, "RIGHT", GX.BAR_GAP, 0) end
        b._side = want
    end
    local hp, mx = _G.UnitHealth and _G.UnitHealth(tu), _G.UnitHealthMax and _G.UnitHealthMax(tu)
    pcall(b.SetMinMaxValues, b, 0, mx or 1)
    pcall(b.SetValue, b, hp or 0)
    local enemy = _G.UnitCanAttack and K.Bool(_G.UnitCanAttack("player", tu), false)
    local GC = WeintCodex.GameColors
    local c = enemy and (GC.enemyInCombat or { 0.8, 0.2, 0.2 }) or (GC.friendly or { 0.3, 0.8, 0.4 })
    b:SetStatusBarColor(c[1], c[2], c[3], 0.85)
    -- Prozent: vom Client (UnitHealthPercent, auch geheim an SetFormattedText),
    -- sonst gerechnet, wenn lesbar; sonst leer - nie geraten.
    local okP = false
    if _G.UnitHealthPercent and _G.CurveConstants and _G.CurveConstants.ScaleTo100 then
        local okV, v = pcall(_G.UnitHealthPercent, tu, true, _G.CurveConstants.ScaleTo100)
        if okV then okP = pcall(b.pct.SetFormattedText, b.pct, "%.0f%%", v) end
    end
    if not okP then
        local h, m = K.Plain(hp), K.Plain(mx)
        if type(h) == "number" and type(m) == "number" and m > 0 then
            b.pct:SetText(string.format("%d%%", math.floor(h / m * 100 + 0.5)))
        else
            b.pct:SetText("")
        end
    end
    local name = _G.UnitName and _G.UnitName(tu)
    local plain = K.Plain(name)
    if type(plain) == "string" then b.name:SetText(plain) elseif type(name) ~= "nil" then b.name:SetText(name) else b.name:SetText("") end
    b:Show()
    return true
end

-- Fuer /wcui gruppe.
function GX.Lines()
    local fr = GX.Frames()
    local fams = {}
    for _, fam in ipairs(GX.MyBuffs()) do fams[#fams + 1] = fam.label end
    local out = { "Fehlende Buffs deiner Klasse: " .. (#fams > 0 and table.concat(fams, ", ") or "keine für deine Klasse") .. " · " .. (Opt("groupOtherBuffs") and "an" or "aus") .. " · gelesen über " .. tostring(GX.via or "–")
        .. " · Rahmen des Spiels " .. tostring(GX.gameFrames or 0) .. ", davon mit Einheit " .. #fr }
    local cr, cl, cn = 0, 0, 0
    for _, f in ipairs(fr) do
        local sd = sideOf[f]
        if sd == "LEFT" then cl = cl + 1 elseif sd == "NONE" then cn = cn + 1 else cr = cr + 1 end
    end
    out[#out + 1] = "Ziel-Balken: rechts " .. cr .. ", links " .. cl .. ", als Zeile im Rahmen " .. cn
    if GX.lastErr then out[#out + 1] = "   Fehler zuletzt: " .. GX.lastErr end
    for u, l in pairs(GX.lastRead) do out[#out + 1] = "   " .. u .. ": " .. l end
    return out
end

-- 1.0.5.43: ohne neue Funktion je Rahmen und Takt.
function GX.UpdateOne(f, what)
    if what ~= "buffs" then GX.UpdateTarget(f) GX.UpdateTargetBar(f) end
    if what ~= "targets" then GX.UpdateBuffs(f) end
end

function GX.UpdateAll(what)
    if not K.IsActive(KEY) then
        for _, o in pairs(over) do o:Hide() end
        return
    end
    local fight = InCombat()
    local frames = GX.Frames()
    GX.Sides(true)
    for _, f in ipairs(frames) do
        -- Neue Zusaetze an Rahmen des Spiels nur ausserhalb des Kampfes anlegen.
        if over[f] or not fight then
        Over(f):Show()
        local ok, err = pcall(GX.UpdateOne, f, what)
        if not ok then GX.lastErr = tostring(err) end
        end
    end
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "GROUP_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "UNIT_TARGET",
                     "UNIT_AURA", "PLAYER_REGEN_ENABLED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
local dirtyT, dirtyB = true, true
ev:SetScript("OnEvent", WeintCodex.Measured("Gruppenwerkzeuge+", function(_, event, unit)
    if event == "UNIT_TARGET" or event == "PLAYER_TARGET_CHANGED" then dirtyT = true
    elseif event == "UNIT_AURA" then dirtyB = true
    else dirtyT, dirtyB = true, true end
end))
GX.events = ev
local acc = 0
local tick = CreateFrame("Frame")
tick:SetScript("OnUpdate", WeintCodex.Measured("Gruppenwerkzeuge+", function(_, el)
    acc = acc + (el or 0)
    if acc < 0.5 then return end
    acc = 0
    -- Leben der Ziele aendert sich laufend: Balken jede halbe Sekunde.
    if not (dirtyT or dirtyB) then
        if Opt("groupTargetBar") and K.IsActive(KEY) then
            local frames = GX.Frames()
            -- Rahmen koennen sich ausserhalb des Kampfes verschieben
            -- (Bearbeitungsmodus): die Seite alle paar Sekunden neu.
            if GX.Sides() then
                for _, f in ipairs(frames) do if over[f] then GX.UpdateTarget(f) end end
            end
            for _, f in ipairs(frames) do if over[f] then GX.UpdateTargetBar(f) end end
        end
        return
    end
    local what = (dirtyT and dirtyB) and nil or (dirtyT and "targets" or "buffs")
    dirtyT, dirtyB = false, false
    GX.UpdateAll(what)
end))
GX.tick = tick

K.Listen(function(kind, key)
    if (kind == "active" or kind == "setting") and key == KEY then dirtyT, dirtyB = true, true end
end)

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(GX.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/groupextra.lua", function() return { over = over, list = list, PARTY_UNITS = PARTY_UNITS, RAID_UNITS = RAID_UNITS } end)
