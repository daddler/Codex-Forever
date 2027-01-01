--------------------------------------------------
-- WeintCodex :: Abklingzeiten der Gruppe (1.2.0.0)
--------------------------------------------------
-- Auf Wunsch des Besitzers: wer hat Unterbrechen, Spott oder einen
-- Schutzzauber bereit. ZEHNTE AUSNAHME der Regel "nichts verlaesst den
-- Client" (CLAUDE.md).
--
-- WAS RAUSGEHT, und nur das: die Nummern der eigenen gelernten Zauber aus
-- GC.SPELLS und wie viele Sekunden sie noch brauchen (0 = bereit). Keine
-- Namen, kein Ziel, kein Leben. WOHIN: Addon-Nachrichten (still) mit Kennung
-- GC.PREFIX, NUR an die eigene Gruppe oder den eigenen Schlachtzug - nie an
-- Gilde oder Kanal. Schalter gcdShare: aus heisst nicht senden und nicht
-- empfangen.
--
-- GRENZE, die das Spiel setzt: in Bosskaempfen sperrt es Addon-Nachrichten
-- (C_ChatInfo.InChatMessagingLockdown). Dann zaehlen laufende Zeiten weiter,
-- aber "bereit" ist nur der Stand von vor dem Kampf - das Fenster schreibt
-- deshalb "bereit?" und wird blass. Danach meldet sich jeder neu.
--
-- HERKUNFT DER ZEITEN: die Dauer nennt der eigene Client (GetSpellCooldown,
-- sonst GetSpellBaseCooldown); hier steht keine Zahl. Ein Zauber ohne
-- bekannte Dauer wird nicht gemeldet, ein Spieler ohne Meldung steht nicht
-- da - fehlend heisst "unbekannt", nie "hat nichts". Sieht der Client, dass
-- ein Mitspieler ohne WeintCodex einen Zauber der Liste wirkt (die Nummer
-- darf geheim sein - dann nichts), laeuft auch dessen Zeit.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIGroupCDs = {}

local GC = WeintCodex.UIGroupCDs
local K = WeintCodex.UIKit
local KEY = "comfort"

GC.DEFAULTS = {
    gcdShare = true,
    gcdShow = "off",           -- "off" | "party" | "all"
    gcdKick = true, gcdTaunt = true, gcdDef = true, gcdHelp = true,
}
GC.PREFIX, GC.PROTO = "WCCD", "1"
GC.ROWS, GC.ROW_H, GC.W = 15, 18, 210
GC.ANSWER_GAP = 10
GC.stats = { sent = 0, got = 0, taken = 0, refused = 0, blocked = 0, seen = 0 }

-- Erste Nummer der Rangkette und Art. Nummern aus dem eigenen Bestand
-- (data/trainer.lua, data/talenttrees.lua, data/grimoires.lua); ob es den
-- Zauber gibt und ob ihn jemand kann, sagt der Client.
GC.KINDS = {
    kick  = { order = 1, opt = "gcdKick",  label = "Unterbrechen" },
    taunt = { order = 2, opt = "gcdTaunt", label = "Spott" },
    def   = { order = 3, opt = "gcdDef",   label = "Schutz" },
    help  = { order = 4, opt = "gcdHelp",  label = "Hilfe für andere" },
}
GC.SPELLS = {
    WARRIOR = { { 6552, "kick" }, { 72, "kick" }, { 355, "taunt" }, { 1161, "taunt" }, { 871, "def" }, { 12975, "def" } },
    ROGUE   = { { 1766, "kick" } },
    MAGE    = { { 2139, "kick" }, { 11958, "def" } },
    PRIEST  = { { 15487, "kick" }, { 10060, "help" } },
    SHAMAN  = { { 8042, "kick" }, { 16190, "help" } },
    WARLOCK = { { 19244, "kick", pet = true } },
    PALADIN = { { 853, "kick" }, { 642, "def" }, { 1022, "help" }, { 633, "help" } },
    DRUID   = { { 6795, "taunt" }, { 5209, "taunt" }, { 22812, "def" }, { 22842, "def" }, { 20484, "help" }, { 29166, "help" } },
    HUNTER  = { { 20736, "taunt" } },
}

local function Plain(v) return K.Plain(v) end
local function Now() return (_G.GetTime and Plain(_G.GetTime())) or 0 end
local function Yes(fn, ...)
    if type(fn) ~= "function" then return false end
    local ok, v = pcall(fn, ...)
    return ok and K.Bool(v, false) or false
end
function GC.Sharing() return K.IsActive(KEY) and K.Get(KEY, "gcdShare") and true or false end

-- Jede Nummer (alle Raenge) -> Eintrag { key, kind, class, ids, pet }.
local byId = {}
GC.byId = byId
for class, list in pairs(GC.SPELLS) do
    for _, s in ipairs(list) do
        local T = WeintCodex.TrainerData
        local ids = T and T.RankChain and T.RankChain(class, s[1]) or { s[1] }
        local e = { key = s[1], kind = s[2], class = class, ids = ids, pet = s.pet or false }
        byId[s[1]] = e
        for _, id in ipairs(ids) do byId[id] = e end
    end
end

local function SpellName(id)
    local f = _G.C_Spell and _G.C_Spell.GetSpellName or _G.GetSpellInfo
    if not f then return nil end
    local ok, n = pcall(f, id)
    n = ok and Plain(n) or nil
    return type(n) == "string" and n ~= "" and n or nil
end
local function SpellIcon(id)
    local f = _G.C_Spell and _G.C_Spell.GetSpellTexture or _G.GetSpellTexture
    if not f then return nil end
    local ok, t = pcall(f, id)
    return ok and Plain(t) or nil
end

-- Grunddauer in Sekunden nach dem Client, nil = unbekannt.
function GC.BaseLength(id)
    local f = _G.GetSpellBaseCooldown
    if type(f) ~= "function" then return nil end
    local ok, ms = pcall(f, id)
    ms = ok and Plain(ms) or nil
    return type(ms) == "number" and ms > 1500 and ms / 1000 or nil
end

-- Sperrt das Spiel gerade Addon-Nachrichten?
function GC.Locked()
    local ci = _G.C_ChatInfo
    return ci and ci.InChatMessagingLockdown and Yes(ci.InChatMessagingLockdown) or false
end

--------------------------------------------------
-- Die eigene Seite
--------------------------------------------------

-- Schluessel -> { ends = Zeit (0 = bereit), len = Sekunden | nil, e }
local own = {}
GC.own = own

local function KnownRank(e)
    for i = #e.ids, 1, -1 do
        local id = e.ids[i]
        if e.pet then
            if Yes(_G.IsSpellKnown, id, true) then return id end
        elseif Yes(_G.IsPlayerSpell, id) or Yes(_G.IsSpellKnown, id) then
            return id
        end
    end
    return nil
end

local function ReadCooldown(id)
    local f = _G.C_Spell and _G.C_Spell.GetSpellCooldown
    if not f then return nil end
    local ok, t = pcall(f, id)
    if not ok or type(t) ~= "table" then return nil end
    local start, dur = Plain(t.startTime), Plain(t.duration)
    if type(start) ~= "number" or type(dur) ~= "number" then return nil end
    return start, dur
end

-- Gelerntes und offene Zeiten lesen; was geheim ist, bleibt wie gerechnet.
function GC.ReadOwn()
    local _, class = _G.UnitClass("player")
    class = Plain(class)
    local now, changed = Now(), false
    for _, s in ipairs(GC.SPELLS[class] or {}) do
        local e = byId[s[1]]
        local id = KnownRank(e)
        if id then
            local o = own[e.key]
            if not o then o = { ends = 0, e = e, len = false } own[e.key] = o changed = true end
            o.id = id
            local start, dur = ReadCooldown(id)
            if dur then
                local ends = dur > 1.5 and start + dur or 0
                if ends <= now then ends = 0 end
                if ends > 0 then o.len = dur end
                if math.abs(ends - (o.ends > now and o.ends or 0)) > 1 then changed = true end
                o.ends = ends
            end
            if not o.len then o.len = GC.BaseLength(id) or false end
        elseif own[e.key] then
            own[e.key] = nil
            changed = true
        end
    end
    return changed
end

-- Eigener Zauber gewirkt: sofort rechnen, der Client darf es gleich verbessern.
function GC.OnOwnCast(id)
    local e = type(id) == "number" and byId[id]
    if not e then return false end
    local o = own[e.key]
    if not o then GC.ReadOwn() o = own[e.key] end
    local name = SpellName(id)
    local OC = WeintCodex.UIOwnCooldowns
    local len = (OC and name and OC.cdLen and OC.cdLen[name]) or GC.BaseLength(id) or (o and o.len) or nil
    if not (o and len) then return false end
    o.ends, o.len = Now() + len, len
    GC.pending = e.key
    GC.Refresh()
    return true
end

--------------------------------------------------
-- Die Gruppe
--------------------------------------------------

-- Schluessel "Name-Realm" (oder "Name") -> { name, class, unit, spells = { [key] = { ends, len, sure } } }
local roster = {}
GC.roster = roster

local function KeyOf(unit)
    if not _G.UnitName then return nil end
    local n, r = _G.UnitName(unit)
    n, r = Plain(n), Plain(r)
    if type(n) ~= "string" or n == "" or n == _G.UNKNOWNOBJECT then return nil end
    return (type(r) == "string" and r ~= "") and (n .. "-" .. r) or n, n
end

function GC.ReadRoster()
    local GT = WeintCodex.UIGroupTools
    local here, unread = {}, false
    for _, u in ipairs(GT and GT.Members() or {}) do
        if not Yes(_G.UnitIsUnit, u, "player") and u ~= "player" then
            local key, name = KeyOf(u)
            local _, class = _G.UnitClass(u)
            class = Plain(class)
            if key then
                here[key] = true
                local m = roster[key]
                if not m then m = { name = name, spells = {} } roster[key] = m end
                m.unit = u
                if type(class) == "string" then m.class = class end
            else
                unread = true
            end
        end
    end
    -- Ein geheimer Name heisst nicht "gegangen".
    if not unread then
        for key in pairs(roster) do if not here[key] then roster[key] = nil end end
    end
end

-- Absender -> Mitglied der Gruppe, nil = gehoert nicht dazu.
function GC.Member(sender)
    if type(sender) ~= "string" then return nil end
    if roster[sender] then return roster[sender] end
    local hit
    for _, m in pairs(roster) do
        if sender:sub(1, #m.name + 1) == m.name .. "-" then
            if hit then return nil end     -- zweideutig: lieber niemand
            hit = m
        end
    end
    return hit
end

function GC.Dist()
    local inst = _G.LE_PARTY_CATEGORY_INSTANCE
    if inst and Yes(_G.IsInGroup, inst) then return "INSTANCE_CHAT" end
    if Yes(_G.IsInRaid) then return "RAID" end
    if Yes(_G.IsInGroup) then return "PARTY" end
    return nil
end

--------------------------------------------------
-- Nachrichten: "1|Q" fragt, "1|L|id:sek,..." alles, "1|C|id:sek" eine Aenderung
--------------------------------------------------

function GC.Encode(kind, only)
    local now, parts = Now(), {}
    for key, o in pairs(own) do
        if (only == nil or only == key) and o.len then
            parts[#parts + 1] = key .. ":" .. math.max(0, math.ceil(o.ends - now)) .. ":" .. math.ceil(o.len)
        end
    end
    if #parts == 0 then return nil end
    table.sort(parts)
    return GC.PROTO .. "|" .. kind .. "|" .. table.concat(parts, ",")
end

function GC.Take(text, sender)
    local m = GC.Member(sender)
    if not m or type(text) ~= "string" or #text > 250 then return false end
    local proto, kind, body = text:match("^(%d+)|([LC])|([%d:,]+)$")
    if proto ~= GC.PROTO then return false end
    local now, n = Now(), 0
    local seen = {}
    for key, left, len in body:gmatch("(%d+):(%d+):(%d+)") do
        key, left, len = tonumber(key), tonumber(left), tonumber(len)
        local e = byId[key]
        -- Nur Zauber der Liste, nur der eigenen Klasse, Zeiten in Grenzen.
        if not e or e.key ~= key or (m.class and m.class ~= e.class) or len < 2 or len > 7200 or left > len then return false end
        seen[key] = true
        local s = m.spells[key] or {}
        m.spells[key] = s
        s.ends, s.len, s.sure = left > 0 and now + left or 0, len, true
        n = n + 1
    end
    if n == 0 then return false end
    if kind == "L" then
        for key in pairs(m.spells) do if not seen[key] then m.spells[key] = nil end end
    end
    return true
end

function GC.OnMessage(prefix, text, dist, sender)
    prefix, text, dist, sender = Plain(prefix), Plain(text), Plain(dist), Plain(sender)
    if prefix ~= GC.PREFIX or not GC.Sharing() then return nil end
    if dist ~= "PARTY" and dist ~= "RAID" and dist ~= "INSTANCE_CHAT" then return nil end
    local BS = WeintCodex.UIBossShare
    if BS and BS.IsMe(sender) then return nil end
    GC.stats.got = GC.stats.got + 1
    if text == GC.PROTO .. "|Q" then
        if not GC.Member(sender) then GC.ReadRoster() end
        if GC.Member(sender) and Now() - (GC.answered or -99) >= GC.ANSWER_GAP then
            GC.answered = Now()
            -- Nicht alle auf einmal.
            GC.dirtyAt = Now() + 0.5 + math.random() * 3
        end
        return true
    end
    if not GC.Member(sender) then GC.ReadRoster() end
    if GC.Take(text, sender) then
        GC.stats.taken = GC.stats.taken + 1
        GC.Refresh()
        return true
    end
    GC.stats.refused = GC.stats.refused + 1
    return false
end

-- Ein Mitspieler wirkt einen Zauber der Liste, und der Client nennt ihn.
function GC.OnSeen(unit, id)
    local e = type(id) == "number" and byId[id]
    if not e or type(unit) ~= "string" then return false end
    local base = unit:match("^party%d") or unit:match("^raid%d+$")
    if not base then return false end
    local key = KeyOf(unit)
    local m = key and roster[key]
    local len = m and GC.BaseLength(id)
    if not len or (m.class and m.class ~= e.class) then return false end
    local s = m.spells[e.key] or {}
    m.spells[e.key] = s
    -- Die Meldung des Spielers selbst weiss mehr (Talente).
    if s.sure and s.ends > Now() then return false end
    s.ends, s.len = Now() + len, s.len or len
    GC.stats.seen = GC.stats.seen + 1
    GC.Refresh()
    return true
end

--------------------------------------------------
-- Senden
--------------------------------------------------

local function Send(msg, dist)
    local ok, res = WeintCodex.Comm.Send(GC.PREFIX, msg, dist)
    if ok and (res == nil or res == true or res == 0) then GC.stats.sent = GC.stats.sent + 1 return true end
    if res ~= "wait" then GC.stats.blocked = GC.stats.blocked + 1 GC.holdUntil = Now() + 5 end
    return false
end

function GC.Pump()
    if not GC.Sharing() then return nil end
    local now, dist = Now(), GC.Dist()
    if not dist then GC.pending, GC.dirtyAt, GC.ask = nil, nil, nil return nil end
    if now < (GC.holdUntil or 0) then return nil end
    if GC.Locked() then
        -- Waehrend der Sperre nichts versuchen; danach der volle Stand.
        if GC.pending then GC.pending = nil GC.dirtyAt = now end
        return nil
    end
    if GC.pending then
        local msg = GC.Encode("C", GC.pending)
        if not msg or Send(msg, dist) then GC.pending = nil end
    elseif GC.ask then
        if Send(GC.PROTO .. "|Q", dist) then GC.ask = nil end
    elseif GC.dirtyAt and now >= GC.dirtyAt then
        GC.ReadOwn()
        local msg = GC.Encode("L")
        if not msg or Send(msg, dist) then GC.dirtyAt = nil end
    end
end

--------------------------------------------------
-- Fenster
--------------------------------------------------

local frame
local list = {}          -- wiederverwendete Zeilen { who, class, key, kind, ends, len, mine }
local count = 0

local function Add(who, class, key, ends, len, mine)
    local e = byId[key]
    if not e or not K.Get(KEY, GC.KINDS[e.kind].opt) then return end
    count = count + 1
    local r = list[count]
    if not r then r = {} list[count] = r end
    r.who, r.class, r.key, r.kind, r.ends, r.len, r.mine = who, class, key, e.kind, ends, len, mine
end

local sortNow = 0
local function Order(a, b)
    if a.kind ~= b.kind then return GC.KINDS[a.kind].order < GC.KINDS[b.kind].order end
    local ra, rb = a.ends > sortNow and a.ends or 0, b.ends > sortNow and b.ends or 0
    if ra ~= rb then return ra < rb end
    if a.who ~= b.who then return a.who < b.who end
    return a.key < b.key
end

function GC.List()
    count = 0
    local me = Plain(_G.UnitName and _G.UnitName("player")) or "Du"
    local _, class = _G.UnitClass("player")
    for key, o in pairs(own) do if o.len then Add(me, Plain(class), key, o.ends, o.len, true) end end
    for _, m in pairs(roster) do
        for key, s in pairs(m.spells) do Add(m.name, m.class, key, s.ends, s.len, false) end
    end
    for i = #list, count + 1, -1 do list[i] = nil end
    sortNow = Now()
    table.sort(list, Order)
    return list
end

function GC.Wanted()
    if not K.IsActive(KEY) then return false end
    local w = K.Get(KEY, "gcdShow")
    if w == "off" or not GC.Dist() then return false end
    return w == "all" or not Yes(_G.IsInRaid)
end

local function Build()
    if frame then return frame end
    frame = CreateFrame("Frame", "WeintCodexGroupCooldowns", UIParent)
    frame:SetSize(GC.W, 60)
    frame:SetFrameStrata("LOW")
    frame.kachel = K.Kachel(frame, { shadow = 4 })
    frame.head = K.NewText(frame, 12, "OVERLAY")
    frame.head:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -7)
    frame.head:SetText("Abklingzeiten der Gruppe")
    frame.rows = {}
    for i = 1, GC.ROWS do
        local r = CreateFrame("Frame", nil, frame)
        r:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -24 - (i - 1) * GC.ROW_H)
        r:SetPoint("RIGHT", frame, "RIGHT", -8, 0)
        r:SetHeight(GC.ROW_H)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(GC.ROW_H - 3, GC.ROW_H - 3)
        r.icon:SetPoint("LEFT", r, "LEFT", 0, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.bar = K.NewBar(r)
        r.bar:SetPoint("TOPLEFT", r, "TOPLEFT", GC.ROW_H, -1)
        r.bar:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 2)
        r.bar:SetMinMaxValues(0, 1)
        r.time = K.NewText(r.bar, 11, "OVERLAY")
        r.time:SetPoint("RIGHT", r.bar, "RIGHT", -4, 0)
        r.time:SetJustifyH("RIGHT")
        r.name = K.NewText(r.bar, 11, "OVERLAY")
        r.name:SetPoint("LEFT", r.bar, "LEFT", 4, 0)
        r.name:SetPoint("RIGHT", r.bar, "RIGHT", -52, 0)
        r.name:SetJustifyH("LEFT")
        r.name:SetWordWrap(false)
        frame.rows[i] = r
    end
    frame:Hide()
    frame.WCShowForUnlock = function(self, on)
        self._unlock = on and true or nil
        if on then
            count = 0
            local now = Now()
            Add("Schurke", "ROGUE", 1766, 0, 10, false)
            Add("Magier", "MAGE", 2139, now + 18, 30, false)
            Add("Krieger", "WARRIOR", 871, now + 400, 900, false)
            Add("Druide", "DRUID", 20484, 0, 1800, false)
            for i = #list, count + 1, -1 do list[i] = nil end
            GC.Fill(list)
            self:Show()
        else
            GC.Refresh()
        end
    end
    frame:SetScript("OnUpdate", function(self, el)
        self._acc = (self._acc or 0) + (el or 0)
        if self._acc < 0.25 then return end
        self._acc = 0
        GC.Tick()
    end)
    K.RegisterMover(frame, "groupcds", "Abklingzeiten der Gruppe", K.Layout("groupcds"))
    K.DragToMove(frame, "groupcds")
    GC.frame = frame
    return frame
end
GC.Build = Build

-- Eine Zeile: laufend (Zeit, Balken), bereit - oder waehrend der Sperre der
-- Stand von vor dem Kampf ("bereit?").
local function Draw(r, now, locked)
    local e = r._e
    if not e then return end
    local C = WeintCodex.Colors
    local left = e.ends - now
    if left > 0 then
        r._state = "run"
        r.bar:SetValue(1 - math.min(1, left / math.max(1, e.len)))
        r.time:SetText(WeintCodex.UIBossMod.Format(left))
        r.time:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3], 1)
        r:SetAlpha(0.75)
        return
    end
    local state = (locked and not e.mine) and "old" or "ready"
    if r._state == state then return end
    r._state = state
    r.bar:SetValue(1)
    r.time:SetText(state == "old" and "bereit?" or "bereit")
    local c = state == "old" and C.textMuted or C.successBright
    r.time:SetTextColor(c[1], c[2], c[3], 1)
    r:SetAlpha(state == "old" and 0.6 or 1)
end

function GC.Fill(data)
    local f = Build()
    local now, locked = Now(), GC.Locked()
    local n = math.min(#data, GC.ROWS)
    for i, r in ipairs(f.rows) do
        local e = i <= n and data[i] or nil
        r._e = e or false
        r._state = false
        if e then
            local col = _G.RAID_CLASS_COLORS and e.class and _G.RAID_CLASS_COLORS[e.class]
            local G = WeintCodex.Colors.textMuted
            r.bar:SetStatusBarColor(col and col.r or G[1], col and col.g or G[2], col and col.b or G[3], 0.55)
            r.icon:SetTexture(SpellIcon(e.key) or 134400)
            r.name:SetText(e.who)
            Draw(r, now, locked)
            r:Show()
        else
            r:Hide()
        end
    end
    f:SetHeight(28 + math.max(1, n) * GC.ROW_H)
    f.head:SetText(#data > n and ("Abklingzeiten der Gruppe (+" .. (#data - n) .. ")") or "Abklingzeiten der Gruppe")
end

function GC.Tick()
    if not frame or not frame:IsShown() then return end
    local now, locked = Now(), GC.Locked()
    for _, r in ipairs(frame.rows) do
        if r._e then Draw(r, now, locked) end
    end
end

function GC.Refresh()
    if frame and frame._unlock then return end
    if not GC.Wanted() then if frame then frame:Hide() end return end
    local data = GC.List()
    if #data == 0 then if frame then frame:Hide() end return end
    GC.Fill(data)
    frame:Show()
end

function GC.StatusLine()
    local s, people = GC.stats, 0
    for _, m in pairs(roster) do if _G.next(m.spells) then people = people + 1 end end
    return string.format("Abklingzeiten der Gruppe: %s · gesendet %d, vom Spiel abgelehnt %d · empfangen %d, übernommen %d, verworfen %d · selbst gesehen %d · %d Mitspieler bekannt%s",
        GC.Sharing() and "an" or "aus", s.sent, s.blocked, s.got, s.taken, s.refused, s.seen, people, GC.Locked() and " · Nachrichten gerade gesperrt" or "")
end

--------------------------------------------------
-- Ereignisse
--------------------------------------------------

local grouped = false
function GC.OnGroup()
    local now = GC.Dist() ~= nil
    if now then
        GC.ReadRoster()
        if not grouped then GC.ask = true end
        -- Neue sollen den Stand bekommen, auch ohne zu fragen.
        GC.dirtyAt = GC.dirtyAt or Now() + 1 + math.random() * 2
    else
        for k in pairs(roster) do roster[k] = nil end
    end
    grouped = now
    GC.Refresh()
end

local ev = CreateFrame("Frame")
GC.ev = ev
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "CHAT_MSG_ADDON", "UNIT_SPELLCAST_SUCCEEDED",
                     "PLAYER_REGEN_ENABLED", "ENCOUNTER_START", "ENCOUNTER_END", "SPELLS_CHANGED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", WeintCodex.Measured("Abklingzeiten der Gruppe", function(_, event, a1, a2, a3, a4)
    if event == "CHAT_MSG_ADDON" then
        if Plain(a1) == GC.PREFIX then GC.OnMessage(a1, a2, a3, a4) end
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        local id = Plain(a3)
        if not id or not byId[id] or not grouped then return end
        if a1 == "player" or a1 == "pet" then GC.OnOwnCast(id) else GC.OnSeen(Plain(a1), id) end
    elseif event == "PLAYER_LOGIN" then
        local cc = _G.C_ChatInfo
        local reg = (cc and cc.RegisterAddonMessagePrefix) or _G.RegisterAddonMessagePrefix
        if reg then pcall(reg, GC.PREFIX) end
    elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ENTERING_WORLD" then
        GC.ReadOwn()
        GC.OnGroup()
    elseif event == "ENCOUNTER_START" then
        GC.Refresh()
    elseif grouped then
        -- Kampf vorbei oder Zauber gelernt: mit dem echten Stand abgleichen.
        if GC.ReadOwn() or event == "ENCOUNTER_END" then GC.dirtyAt = GC.dirtyAt or Now() + math.random() * 2 end
        GC.Refresh()
    end
end))
local acc = 0
ev:SetScript("OnUpdate", WeintCodex.Measured("Abklingzeiten der Gruppe", function(_, el)
    acc = acc + (el or 0)
    if acc < 0.5 then return end
    acc = 0
    if grouped and (GC.pending or GC.ask or GC.dirtyAt) then GC.Pump() end
end))

--------------------------------------------------
-- Einstellungen
--------------------------------------------------

local function off() return K.Get(KEY, "gcdShow") == "off" end
function GC.BuildPage(B)
    B:Section("Abklingzeiten der Gruppe",
        "Wer hat Unterbrechen, Spott oder einen Schutzzauber bereit? Ein kleines Fenster zeigt es für alle in deiner Gruppe, die auch WeintCodex haben. Von anderen nur, was das Spiel offen sehen lässt.")
    B:Row({ type = "dropdown", label = "Fenster zeigen", key = "gcdShow", items = {
                { value = "off", text = "Aus" }, { value = "party", text = "In der Gruppe" }, { value = "all", text = "In Gruppe und Schlachtzug" } } },
          { type = "toggle", label = "Mit der Gruppe austauschen", key = "gcdShare",
            description = "Still, nur an deine Gruppe oder deinen Schlachtzug, und nur: welcher dieser Zauber wie lange noch braucht. Aus heißt: nicht senden und nicht empfangen." })
    B:Note("In Bosskämpfen lässt das Spiel keinen Austausch zu. Laufende Zeiten zählen dann weiter, „bereit?“ ist der Stand von vor dem Kampf.")
    B:Section("Was im Fenster steht")
    B:Row({ type = "toggle", label = "Unterbrechen", key = "gcdKick", disabled = off },
          { type = "toggle", label = "Spott", key = "gcdTaunt", disabled = off })
    B:Row({ type = "toggle", label = "Schutz", key = "gcdDef", disabled = off, description = "Schildwall, Gottesschild, Baumrinde …" },
          { type = "toggle", label = "Hilfe für andere", key = "gcdHelp", disabled = off, description = "Wiedergeburt, Anregen, Segen des Schutzes …" })
end

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(GC.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    mod.pages[#mod.pages + 1] = { key = "gruppencds", label = "Abklingzeiten", build = GC.BuildPage }
end
K.Listen(function(kind, module, key)
    if kind == "setting" and module == KEY and (key == "*" or GC.DEFAULTS[key] ~= nil) then
        if key == "gcdShare" then
            -- Aus: Gemeldetes vergessen. An: fragen und melden.
            for _, m in pairs(roster) do for k in pairs(m.spells) do m.spells[k] = nil end end
            if GC.Sharing() then GC.ask, GC.dirtyAt = true, Now() end
        end
        GC.Refresh()
    end
end)

-- /wcui speicher: interne Tabellen dieser Datei.
WeintCodex.Hold("ui/groupcds.lua", function() return { byId = byId, own = own, roster = roster, list = list } end)
