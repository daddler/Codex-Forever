--------------------------------------------------
-- WeintCodex :: Oberflaeche - Kampfbericht und Todesanalyse
--------------------------------------------------
-- Seit 1.2.0.0 (Wunsch: "ein Upgrade fuer den Damagemeter"). Die
-- Schadensanzeige (ui/damagemeter.lua) zeigt, was gerade laeuft; hier
-- steht, was von einem Kampf bleibt:
--   * TODESANALYSE: die letzten Treffer vor dem Tod, mit Abstand, Leben
--     und Verursacher. Quelle: deathRecapID je Tod (nie geheim) und
--     C_DeathRecap. Ob Forever die Treffer fuer jeden nennt, ist nicht
--     gemessen - fehlen sie, steht genau das da (/wcui messung misst es).
--   * ZIELE: gegen wen jemand seinen Schaden gemacht hat - zusammengezaehlt
--     aus "Schaden an Gegnern", nur mit offenen Zahlen.
--   * KAMPFBERICHT: nach dem Kampf einmal gelesen und klein abgelegt -
--     Ueberblick je Spieler, Tode, deine Zauber gegen den Versuch davor,
--     alle Versuche am selben Boss. Je Charakter in SavedData.dmFights.
--
-- KEINE Krits, Treffer, Uptimes, Ueberheilung: die nennt C_DamageMeter
-- nicht, also stehen sie nirgends. Nichts davon verlaesst den Rechner;
-- "Melden" schreibt nur auf Klick in den Chat, wie an der Anzeige.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIDamageReport = {}

local DR = WeintCodex.UIDamageReport
local DM = WeintCodex.UIDamageMeter
local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors
local KEY = "damagemeter"

local function Opt(k) return K.Get(KEY, k) end
local function Num(v) v = K.Plain(v) return type(v) == "number" and v or nil end
local function Str(v) v = K.Plain(v) return type(v) == "string" and v ~= "" and v or nil end
local function Clean(s) return (s:gsub("%.", ",")) end

--------------------------------------------------
-- Die letzten Treffer vor einem Tod
--------------------------------------------------

DR.NO_RECAP = "Die letzten Treffer nennt das Spiel zu diesem Tod nicht."

local function HitName(e)
    local ev = Str(e.event)
    if ev == "SWING_DAMAGE" then return Str(_G.ACTION_SWING) or "Nahkampf" end
    if ev == "ENVIRONMENTAL_DAMAGE" then
        local kind = Str(e.environmentalType)
        -- Der Typ ist ein englisches Kennwort des Spiels, kein Anzeigetext.
        return kind and Str(_G["ACTION_ENVIRONMENTAL_DAMAGE_" .. kind:upper()]) or "Umgebung"
    end
    return Str(e.spellName) or Str(DM.SpellName(K.Plain(e.spellId))) or "?"
end

-- { max, sum, over, hits = { { before, id, name, source, amount, hp, avoid, deadly } } },
-- der toedliche Treffer zuerst; nil, wenn der Client nichts Offenes nennt.
function DR.Recap(id)
    if DM._test and type(id) == "table" then return id end
    local cr = _G.C_DeathRecap
    if type(id) ~= "number" or id == 0 or not (cr and cr.GetRecapEvents) then return nil end
    local ok, events = pcall(cr.GetRecapEvents, id)
    if not ok or type(events) ~= "table" or #events == 0 then return nil end
    local max
    if cr.GetRecapMaxHealth then
        local mok, m = pcall(cr.GetRecapMaxHealth, id)
        max = mok and Num(m) or nil
    end
    if max and max <= 0 then max = nil end
    local last
    for _, e in ipairs(events) do
        local t = Num(e.timestamp)
        if t and (not last or t > last) then last = t end
    end
    local out = { max = max, sum = 0, hits = {} }
    for _, e in ipairs(events) do
        local amount = Num(e.amount)
        if amount then
            local t, hp = Num(e.timestamp), Num(e.currentHP)
            out.sum = out.sum + amount
            out.hits[#out.hits + 1] = {
                before = t and last and last - t or nil,
                id = Num(e.spellId), name = HitName(e),
                source = not K.Bool(e.hideCaster, false) and Str(e.sourceName) or nil,
                amount = amount, over = Num(e.overkill),
                hp = hp and max and math.max(0, math.min(1, hp / max)) or nil,
                avoid = K.Bool(e.avoidable, false) or nil, deadly = K.Bool(e.deadly, false) or nil,
            }
        end
    end
    if #out.hits == 0 then return nil end
    return out
end

-- "Feuerball (Ragnaros), 1,2K" - der letzte Treffer in einem Satzteil.
function DR.CauseText(recap)
    local h = recap and recap.hits[1]
    if not h then return nil end
    return h.name .. (h.source and (" (" .. h.source .. ")") or "") .. ", " .. DM.Format(h.amount)
end

local function Before(h)
    if not h.before then return "" end
    if h.before < 0.05 then return "Tod" end
    return Clean(string.format("−%.1f s", h.before))
end
DR.Before = Before

function DR.DeathTooltip(src)
    local m = C.textMuted
    local at = DM.DeathAt(src)
    if at then GameTooltip:AddLine("Gestorben nach " .. DM.Clock(at), m[1], m[2], m[3]) end
    local rec = DR.Recap(DM._test and src.recap or K.Plain(src.deathRecapID))
    if not rec then GameTooltip:AddLine(DR.NO_RECAP, m[1], m[2], m[3], true) return false end
    GameTooltip:AddLine(" ")
    for i = 1, math.min(5, #rec.hits) do
        local h = rec.hits[i]
        GameTooltip:AddDoubleLine(Before(h) .. "  " .. h.name .. (h.source and (" (" .. h.source .. ")") or ""),
            DM.Format(h.amount) .. (h.hp and string.format("  bei %d%%", math.floor(h.hp * 100 + 0.5)) or ""),
            0.93, 0.93, 0.95, 1, 1, 1)
    end
    return true
end

-- Die anderen Messarten derselben Person, einmal beim Drueberfahren.
DR.GLANCE = { { "DamageDone", "Schaden" }, { "HealingDone", "Heilung" }, { "DamageTaken", "Erlitten" },
    { "Interrupts", "Unterbrechungen" }, { "Dispels", "Bannungen" }, { "Deaths", "Tode" } }
function DR.Glance(session, mode, src)
    if DM._test or mode.key == "EnemyDamageTaken" then return 0 end
    local e = _G.Enum and _G.Enum.DamageMeterType
    if not (e and DM.Available()) then return 0 end
    local guid, name = K.Plain(src.sourceGUID), K.Plain(src.name)
    local m, n = C.textMuted, 0
    for _, g in ipairs(DR.GLANCE) do
        if g[1] ~= (mode.base or mode.key) and e[g[1]] ~= nil then
            local list = DM.SourcesFor(session, g[1])
            local hit, count
            for _, s in ipairs(list or {}) do
                if DM.SameSource(s, guid, name) then hit, count = hit or s, (count or 0) + 1 end
            end
            if hit then
                if n == 0 then GameTooltip:AddLine(" ") end
                n = n + 1
                local text = g[1] == "Deaths" and tostring(count) or DM.Format(hit.totalAmount)
                pcall(GameTooltip.AddDoubleLine, GameTooltip, g[2], text, m[1], m[2], m[3], 1, 1, 1)
            end
        end
    end
    return n
end

--------------------------------------------------
-- Zwei Ansichten der Aufschluesselung: Ziele und Tod
--------------------------------------------------

function DM.HasTargets()
    if DM._test then return true end
    local e = _G.Enum and _G.Enum.DamageMeterType
    return e and e.EnemyDamageTaken ~= nil or false
end

-- Gegen wen: aus "Schaden an Gegnern" alle Zauber, die diese Person
-- gewirkt hat. Fuer einen Gegner umgekehrt: wer ihn getroffen hat.
-- Liefert Liste { name, amount }, Summe - oder nil, wenn etwas geheim ist.
function DR.Targets(session, src, enemy)
    if DM._test then return { { name = "Übungspuppe", amount = 3200 }, { name = "Kobold", amount = 1740 } }, 4940 end
    local out, sum = {}, 0
    local function Add(list, name, amount)
        for _, t in ipairs(list) do if t.name == name then t.amount = t.amount + amount return end end
        list[#list + 1] = { name = name, amount = amount }
    end
    if enemy then
        for _, sp in ipairs(DM.Spells(session, "EnemyDamageTaken", src.sourceGUID, src.sourceCreatureID)) do
            local who, a = DM.SpellUnit(sp), Num(sp.totalAmount)
            if not a then return nil end
            Add(out, who or "Unbekannt", a)
            sum = sum + a
        end
    else
        local me = Str(src.name)
        if not me then return nil end
        for i, foe in ipairs(DM.SourcesFor(session, "EnemyDamageTaken") or {}) do
            if i > 25 then break end
            local amount = 0
            for _, sp in ipairs(DM.Spells(session, "EnemyDamageTaken", foe.sourceGUID, foe.sourceCreatureID)) do
                if DM.SpellUnit(sp) == me then
                    local a = Num(sp.totalAmount)
                    if not a then return nil end
                    amount = amount + a
                end
            end
            if amount > 0 then
                Add(out, Str(foe.name) or "Unbekannt", amount)
                sum = sum + amount
            end
        end
    end
    table.sort(out, function(a, b) if a.amount ~= b.amount then return a.amount > b.amount end return a.name < b.name end)
    return out, sum
end

local function ClearRows(bd, from)
    for i = from, #bd.rows do
        bd.rows[i]._spell, bd.rows[i]._entry = nil, nil
        bd.rows[i]:Hide()
    end
end

local function RowsHeight(bd, n)
    local h = n * 22
    bd.list:SetHeight(math.max(1, h))
    return h
end

function DM.DrawTargets(session, mode, src)
    local bd = DM.Breakdown()
    local enemy = mode.key == "EnemyDamageTaken"
    if not src then ClearRows(bd, 1) return RowsHeight(bd, 0), "In dieser Messart steht niemand mit diesem Namen auf der Liste." end
    local list, sum = DR.Targets(session, src, enemy)
    if not list then ClearRows(bd, 1) return RowsHeight(bd, 0), "Im Kampf sind die Zahlen geheim – die Ziele stehen nach dem Kampf hier." end
    local n = math.min(#list, #bd.rows)
    local a = C.accent
    for i = 1, n do
        local row, t = bd.rows[i], list[i]
        row._spell, row._entry = nil, nil
        row.icon:Hide()
        row.bar2:Hide()
        row.name:SetText(t.name)
        row.bar:SetMinMaxValues(0, list[1].amount)
        row.bar:SetValue(t.amount)
        K.PaintBar(row.bar, a[1], a[2], a[3])
        row.amount:SetText(string.format("%s  %d%%", DM.Format(t.amount), math.floor(t.amount / sum * 100 + 0.5)))
        row:Show()
    end
    ClearRows(bd, n + 1)
    local note
    if n == 0 then
        note = "Ziele nennt das Spiel hier nicht."
    elseif enemy then
        note = "Wer diesem Gegner wie viel Schaden gemacht hat."
    else
        note = "Schaden je Gegner, unabhängig von der gewählten Messart."
    end
    if #list > n then note = string.format("und %d weitere. ", #list - n) .. note end
    return RowsHeight(bd, n), note
end

-- death = { src, id, at } oder { recap, at } (Kampfbericht).
function DM.DrawDeath(death)
    local bd = DM.Breakdown()
    local rec = death.recap or DR.Recap(DM._test and death.src and death.src.recap or death.id)
    local when = death.at and ("Gestorben nach " .. DM.Clock(death.at) .. ". ") or ""
    if not rec then ClearRows(bd, 1) return RowsHeight(bd, 0), when .. DR.NO_RECAP end
    local n = math.min(#rec.hits, #bd.rows)
    local avoid = 0
    for i = 1, n do
        if rec.hits[i].avoid then avoid = avoid + 1 end
        local row, h = bd.rows[i], rec.hits[i]
        row._spell, row._entry = h.id, nil
        local icon = h.id and DM.SpellIcon(h.id) or nil
        if type(icon) ~= "nil" then row.icon:SetTexture(icon) row.icon:Show() else row.icon:Hide() end
        row.bar2:Hide()
        row.name:SetText(Before(h) .. "  " .. h.name .. (h.source and (" (" .. h.source .. ")") or ""))
        -- Der Balken ist das Leben beim Treffer; ohne Angabe bleibt er leer.
        row.bar:SetMinMaxValues(0, 1)
        row.bar:SetValue(h.hp or 0)
        local c = C.danger
        K.PaintBar(row.bar, c[1], c[2], c[3])
        row.amount:SetText(DM.Format(h.amount) .. (h.hp and string.format("  bei %d%%", math.floor(h.hp * 100 + 0.5)) or ""))
        row:Show()
    end
    ClearRows(bd, n + 1)
    local span = rec.hits[#rec.hits].before
    local note = when .. string.format("%d Treffer, zusammen %s Schaden", #rec.hits, DM.Format(rec.sum))
        .. (span and span >= 0.05 and Clean(string.format(" in %.1f s", span)) or "") .. ". Balken: dein Leben beim Treffer."
    if not (death.src and DM.IsMe(death.src)) then note = note:gsub("dein Leben", "Leben") end
    -- In der Zeile waere das Wort abgeschnitten.
    if avoid > 0 then note = note .. string.format(" Davon vermeidbar: %d.", avoid) end
    return RowsHeight(bd, n), note
end

--------------------------------------------------
-- Kaempfe merken
--------------------------------------------------

DR.MIN_SECS, DR.ALL_SECS, DR.MEM_MAX, DR.HITS_KEPT = 8, 20, 15, 5
DR.mem = {}          -- seit dem Einloggen, neuester zuerst
DR.pending = nil     -- { name, key, res, secs, at } vom Bosskampf

function DR.Store(make)
    local sd = WeintCodex.SavedData
    local key = K.CharKey and K.CharKey()
    if type(sd) ~= "table" or type(key) ~= "string" then return nil end
    if not sd.dmFights then
        if not make then return nil end
        sd.dmFights = {}
    end
    if not sd.dmFights[key] and make then sd.dmFights[key] = {} end
    return sd.dmFights[key]
end

-- ord: Platz nachgelesener Kaempfe, deren Uhrzeit niemand kennt (DR.Pull).
local function Newer(a, b) return (a.ord or a.at or 0) > (b.ord or b.at or 0) end

-- Alle Kaempfe, neuester zuerst: gemerkte und die seit dem Einloggen.
function DR.List()
    local out, seen = {}, {}
    for _, r in ipairs(DR.mem) do out[#out + 1] = r seen[r] = true end
    for _, r in ipairs(DR.Store(false) or {}) do if not seen[r] then out[#out + 1] = r end end
    table.sort(out, Newer)
    return out
end

local function Short(v) return v and math.floor(v + 0.5) or nil end

-- Den letzten Kampf lesen. Liefert den Bericht, oder nil und warum nicht.
-- session: "Current" oder die Nummer eines frueheren Kampfes, dann mit Dauer.
function DR.Read(session, secs)
    if not DM.Available() then return nil, "fehlt" end
    local e = _G.Enum.DamageMeterType
    secs = secs or DM.FightSecs(session)
    if not secs or secs < DR.MIN_SECS then return nil, "kurz" end
    local rec = { at = _G.time and _G.time() or 0, secs = Short(secs), p = {}, d = {} }
    local function Player(src)
        local name = Str(src.name)
        if not name then return nil end
        for _, p in ipairs(rec.p) do if p.n == name then return p end end
        if #rec.p >= 40 then return nil end
        local p = { n = name, c = Str(src.classFilename), me = DM.IsMe(src) or nil }
        rec.p[#rec.p + 1] = p
        return p
    end
    local secret = false
    local function Take(modeKey, field, rateField)
        if e[modeKey] == nil then return end
        for _, src in ipairs(DM.SourcesFor(session, modeKey) or {}) do
            local v = Num(src.totalAmount)
            if not v and type(src.totalAmount) ~= "nil" then secret = true end
            local p = v and v > 0 and Player(src)
            if p then
                p[field] = (p[field] or 0) + Short(v)
                local r = rateField and Num(src.amountPerSecond)
                if r then p[rateField] = Short(r) end
            end
        end
    end
    Take("DamageDone", "dmg", "dps")
    Take("HealingDone", "heal", "hps")
    Take("DamageTaken", "taken")
    Take("AvoidableDamageTaken", "avoid")
    Take("Interrupts", "int")
    Take("Dispels", "disp")
    if secret then return nil, "geheim" end
    if #rec.p == 0 then return nil, "leer" end
    if e.Deaths ~= nil then
        for _, src in ipairs(DM.SourcesFor(session, "Deaths") or {}) do
            local name = Str(src.name)
            if name and #rec.d < 40 then
                local recap = DR.Recap(K.Plain(src.deathRecapID))
                local hits
                for i = 1, math.min(DR.HITS_KEPT, recap and #recap.hits or 0) do
                    local h = recap.hits[i]
                    hits = hits or {}
                    hits[i] = { h.before and math.floor(h.before * 10 + 0.5) / 10 or -1, h.name, h.source or false,
                        Short(h.amount), h.hp and math.floor(h.hp * 100 + 0.5) or -1, h.avoid or nil }
                end
                rec.d[#rec.d + 1] = { n = name, c = Str(src.classFilename), t = Short(DM.DeathAt(src)), h = hits,
                    me = DM.IsMe(src) or nil }
                for _, p in ipairs(rec.p) do if p.n == name then p.dead = (p.dead or 0) + 1 end end
            end
        end
        table.sort(rec.d, function(a, b) return (a.t or 99999) < (b.t or 99999) end)
    end
    -- Deine Zauber, in der Messart, in der du mehr gemacht hast.
    for _, p in ipairs(rec.p) do
        if p.me then
            local mk = (p.heal or 0) > (p.dmg or 0) and "HealingDone" or "DamageDone"
            rec.sm = mk == "HealingDone" and "h" or "d"
            for _, src in ipairs(DM.SourcesFor(session, mk) or {}) do
                if DM.IsMe(src) then
                    for _, sp in ipairs(DM.Spells(session, mk, src.sourceGUID, src.sourceCreatureID)) do
                        local id, v = Num(sp.spellID), Num(sp.totalAmount)
                        if id and v and v > 0 then
                            rec.s = rec.s or {}
                            local pet = Str(sp.creatureName)
                            if #rec.s < 14 then rec.s[#rec.s + 1] = { id, Short(v), pet } end
                        end
                    end
                    break
                end
            end
            break
        end
    end
    if _G.GetInstanceInfo then
        local zone, kind, diff = _G.GetInstanceInfo()
        zone, kind = Str(zone), Str(kind)
        rec.zone = zone
        rec.inst = (kind == "party" or kind == "raid") and kind or nil
        rec.diff = rec.inst and Num(diff) or nil
    end
    return rec
end

-- Gehoert der Bosskampf zu diesem Kampf? Nur, was frisch ist.
local function Attach(rec)
    local pd = DR.pending
    if pd and rec.at - (pd.at or 0) <= 60 then
        rec.n, rec.key, rec.res, rec.boss = pd.name, pd.key, pd.res, true
        if pd.secs and pd.secs >= DR.MIN_SECS then rec.secs = Short(pd.secs) end
    else
        DR.pending = nil
    end
    local first = DM.Sessions()[1]
    rec.sid = first and first.id or nil
    rec.n = rec.n or (first and first.name) or nil
end

local function SameFight(a, b)
    return a.sid ~= nil and a.sid == b.sid and a.login == b.login
end

-- Ablegen: im Speicher immer, gemerkt je nach Einstellung.
function DR.Keep(rec)
    rec.login = DR.login
    for i, r in ipairs(DR.mem) do
        if SameFight(r, rec) then
            -- Derselbe Kampf noch einmal gelesen (du starbst frueher als die
            -- Gruppe): der neue Stand gilt, das Ergebnis geht nicht verloren.
            rec.n, rec.key, rec.res, rec.boss = rec.n or r.n, rec.key or r.key, rec.res or r.res, rec.boss or r.boss
            table.remove(DR.mem, i)
            local st = DR.Store(false)
            for j = #(st or {}), 1, -1 do if st[j] == r then table.remove(st, j) end end
            break
        end
    end
    table.insert(DR.mem, 1, rec)
    if rec.ord then table.sort(DR.mem, Newer) end
    while #DR.mem > DR.MEM_MAX do table.remove(DR.mem) end
    local keep = Opt("keepFights")
    if (keep == "boss" and rec.boss) or (keep == "all" and (rec.boss or rec.secs >= DR.ALL_SECS)) then
        local st = DR.Store(true)
        if st then
            table.insert(st, 1, rec)
            if rec.ord then table.sort(st, Newer) end
            while #st > (Opt("keepMax") or 30) do table.remove(st) end
        end
    end
    if DR.frame and DR.frame:IsShown() then
        if DR.follow then DR.sel = rec end
        DR.Draw()
    end
    return rec
end

-- Nach dem Kampf lesen. Sind die Zahlen noch geheim oder laeuft der
-- Bosskampf weiter (du bist tot, die anderen kaempfen), spaeter noch einmal.
function DR.Capture()
    if K.InCombat() then return nil, "kampf" end
    local BM = WeintCodex.UIBossMod
    if BM and BM.fight then return nil, "boss" end
    local rec, why = DR.Read("Current")
    if not rec then return nil, why end
    Attach(rec)
    if rec.sid then DR.seen[rec.sid] = true end
    rec = DR.Keep(rec)
    DR.Pull()
    return rec
end

-- 1.2.0.2 (Meldung mit Bild: Anzeige "0:55, 808 Schaden", Bericht "Noch kein
-- Kampf"): gelesen wurde nur im Augenblick des Kampfendes. Was davor lag
-- (Neuladen, neue Fassung) oder sofort vom naechsten Kampf abgeloest wurde,
-- fehlte - obwohl das Spiel es noch weiss. Hier kommt alles nach, was in
-- seiner Liste der Kaempfe steht und noch nicht im Bericht. Uhrzeit und Ort
-- nennt das Spiel dazu nicht, also stehen sie auch nicht da.
DR.seen = {}         -- Nummern, die schon gelesen sind
local function Known(rec, id)
    local sum = DR.Sum(rec, "dmg") or 0
    for _, r in ipairs(DR.List()) do
        if r.sid ~= nil and r.sid == id and (r.login == DR.login or (DR.Sum(r, "dmg") or 0) == sum) then return r end
    end
end

local function SessionSecs(sess)
    if sess.dur then return sess.dur end
    local cdm, e = _G.C_DamageMeter, _G.Enum.DamageMeterType
    if not cdm.GetCombatSessionFromID then return nil end
    local ok, data = pcall(cdm.GetCombatSessionFromID, sess.id, e.DamageDone)
    return ok and type(data) == "table" and Num(data.durationSeconds) or nil
end

DR.WHY = { kurz = "Der letzte Kampf war kürzer als " .. DR.MIN_SECS .. " Sekunden.",
    geheim = "Das Spiel hält die Zahlen des letzten Kampfes noch zurück.",
    leer = "Zum letzten Kampf nennt das Spiel niemanden." }

-- Fuer /wcui messung: was das Spiel kennt und was davon im Bericht steht.
function DR.StateLines()
    local out = { "Kampfbericht: " .. #DR.List() .. " Kämpfe im Bericht" }
    local rec, why = DR.Read("Current")
    out[#out + 1] = "  Letzter Kampf: " .. (rec and ("lesbar, " .. rec.secs .. " s, " .. #rec.p .. " Spieler") or ("nicht gelesen (" .. tostring(why) .. ")"))
    local list = DM.Sessions()
    out[#out + 1] = "  Liste des Spiels: " .. #list
    for i = 1, math.min(5, #list) do
        out[#out + 1] = "    Nr. " .. list[i].id .. ", " .. tostring(list[i].name or "ohne Namen") .. ", " .. tostring(SessionSecs(list[i]) or "?") .. " s"
    end
    return out
end

function DR.Pull()
    local BM = WeintCodex.UIBossMod
    if not DM.Available() or DM._test or K.InCombat() or (BM and BM.fight) then return 0 end
    local now = _G.time and _G.time() or 0
    local list, n, ord = DM.Sessions(), 0, now
    for i, sess in ipairs(list) do
        if i > DR.MEM_MAX then break end
        ord = ord - 0.001
        local have
        for _, r in ipairs(DR.mem) do if r.sid == sess.id and r.login == DR.login then have = r end end
        if have then
            ord = math.min(ord, have.ord or have.at or ord)
        elseif not DR.seen[sess.id] then
            local rec, why = DR.Read(sess.id, SessionSecs(sess) or 0)
            if why ~= "geheim" then DR.seen[sess.id] = true end
            local old = rec and Known(rec, sess.id)
            if old then
                ord = math.min(ord, old.ord or old.at or ord)
            elseif rec then
                rec.sid, rec.n, rec.at, rec.ord = sess.id, sess.name, nil, ord
                rec.zone, rec.inst, rec.diff = nil, nil, nil
                DR.Keep(rec)
                n = n + 1
            end
        end
    end
    -- Nennt das Spiel keine Liste, bleibt der letzte Kampf.
    if #list == 0 and #DR.mem == 0 and not DR.seen.current then
        local rec, why = DR.Read("Current")
        if why ~= "geheim" then DR.seen.current = true end
        if rec and not Known(rec, nil) then
            rec.at, rec.ord, rec.zone, rec.inst, rec.diff = nil, now, nil, nil, nil
            DR.Keep(rec)
            n = n + 1
        end
    end
    return n
end

function DR.CaptureSoon(try)
    try = try or 1
    if not (_G.C_Timer and _G.C_Timer.After) then return DR.Capture() end
    DR.token = (DR.token or 0) + 1
    local mine = DR.token
    _G.C_Timer.After(try == 1 and 1.5 or 3, function()
        if mine ~= DR.token then return end
        local ok, rec, why = pcall(DR.Capture)
        if not ok then K.Report(KEY, rec) return end
        if not rec and why == "geheim" and try < 5 then DR.CaptureSoon(try + 1) end
    end)
end

-- Vom Bosskampf (ui/bossmod.lua) oder direkt vom Spiel.
function DR.BossEnd(name, key, res, secs)
    DR.pending = { name = Str(name), key = Str(key), res = res, secs = Num(secs), at = _G.time and _G.time() or 0 }
    DR.CaptureSoon()
end

--------------------------------------------------
-- Auswertung
--------------------------------------------------

function DR.Title(rec) return rec.n or "Kampf" end
function DR.ResultText(rec)
    return rec.res == "kill" and "Sieg" or rec.res == "wipe" and "Wipe" or nil
end

function DR.Sum(rec, field)
    local s = 0
    for _, p in ipairs(rec.p) do s = s + (p[field] or 0) end
    return s
end

function DR.Me(rec)
    for _, p in ipairs(rec.p) do if p.me then return p end end
    return nil
end

-- Spieler sortiert nach einem Feld; der eigene Platz dazu.
function DR.Sorted(rec, field)
    local list = {}
    for _, p in ipairs(rec.p) do list[#list + 1] = p end
    table.sort(list, function(a, b)
        local x, y = a[field] or 0, b[field] or 0
        if x ~= y then return x > y end
        return a.n < b.n
    end)
    for i, p in ipairs(list) do if p.me then return list, i end end
    return list, nil
end

-- Womit du dich messen laesst: Heilung, wenn du mehr geheilt hast.
function DR.MyField(rec)
    local me = DR.Me(rec)
    if me and (me.heal or 0) > (me.dmg or 0) then return "heal", "Heilung" end
    return "dmg", "Schaden"
end

-- Alle Versuche am selben Gegner, aeltester zuerst. Bosse ueber ihren
-- Schluessel, sonst ueber den Namen; dieselbe Schwierigkeit.
function DR.Attempts(rec)
    local out = {}
    for _, r in ipairs(DR.List()) do
        local same = (rec.key and r.key == rec.key) or (not rec.key and rec.n and r.n == rec.n and not r.key)
        if same and r.diff == rec.diff then table.insert(out, 1, r) end
    end
    return out
end

-- Der Versuch davor.
function DR.Previous(rec)
    local list = DR.Attempts(rec)
    for i, r in ipairs(list) do if r == rec then return list[i - 1] end end
    return nil
end

local function Rate(v, secs) return v and secs and secs > 0 and v / secs or nil end
local function PerSec(v, secs) local r = Rate(v, secs) return r and (DM.Format(r) .. "/s") or "–" end

-- Zeilen fuer den Chat.
function DR.Lines(rec)
    local head = "WeintCodex – " .. DR.Title(rec) .. (DR.ResultText(rec) and (", " .. DR.ResultText(rec)) or "")
        .. ", " .. DM.Clock(rec.secs) .. ", Gruppe " .. PerSec(DR.Sum(rec, "dmg"), rec.secs)
    local out = { head .. ":" }
    for i, p in ipairs((DR.Sorted(rec, "dmg"))) do
        if i > (Opt("reportLines") or 5) or not p.dmg then break end
        out[#out + 1] = string.format("%d. %s  %s (%s)", i, p.n, DM.Format(p.dmg), DM.Format(p.dps or Rate(p.dmg, rec.secs)))
    end
    if #rec.d > 0 then
        local names = {}
        for i = 1, math.min(5, #rec.d) do
            names[i] = rec.d[i].n .. (rec.d[i].t and (" " .. DM.Clock(rec.d[i].t)) or "")
        end
        out[#out + 1] = "Tode: " .. table.concat(names, ", ") .. (#rec.d > 5 and (" und " .. (#rec.d - 5) .. " weitere") or "")
    end
    return out
end

--------------------------------------------------
-- Das Fenster
--------------------------------------------------

DR.W, DR.H, DR.LIST_W, DR.ROW = 760, 500, 208, 24
DR.TABS = { { key = "over", label = "Überblick" }, { key = "dead", label = "Tode" },
    { key = "spells", label = "Deine Zauber" }, { key = "tries", label = "Versuche" } }
-- Spalten des Ueberblicks: Feld, Kopf, Breite, pro Sekunde.
DR.COLS = {
    { "dmg", "Schaden/s", 78, true }, { "heal", "Heilung/s", 78, true }, { "taken", "Erlitten", 66 },
    { "int", "Unterbr.", 56 }, { "disp", "Bannen", 50 }, { "dead", "Tode", 42 },
}
DR.view, DR.sort, DR.follow = "over", "dmg", true
local ROWS = 14          -- Zeilen rechts
local LROWS = 12         -- Kaempfe links

local function Text(parent, size, color, justify)
    local t = K.NewText(parent, size)
    t:SetTextColor(unpack(color))
    t:SetJustifyH(justify or "LEFT")
    t:SetWordWrap(false)
    return t
end

local function ClassRGB(class)
    local cc = class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[class]
    if cc then return cc.r, cc.g, cc.b end
    return C.info[1], C.info[2], C.info[3]
end

local function Flat(parent, label, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(22)
    b.text = Text(b, 12, C.textMuted, "CENTER")
    b.text:SetPoint("CENTER", b, "CENTER", 0, 1)
    b.text:SetText(label)
    local w = K.Plain(b.text:GetStringWidth())
    b:SetWidth((type(w) == "number" and w > 0 and w or 60) + 18)
    b.line = b:CreateTexture(nil, "ARTWORK")
    b.line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    b.line:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    b.line:SetHeight(2)
    local a = K.Highlight()
    b.line:SetColorTexture(a[1], a[2], a[3], 1)
    b.line:Hide()
    b:SetScript("OnClick", onClick)
    b:SetScript("OnEnter", function(self) self.text:SetTextColor(unpack(C.textBright)) end)
    b:SetScript("OnLeave", function(self) self.text:SetTextColor(unpack(self._on and C.textBright or C.textMuted)) end)
    return b
end

local function ReportRow(parent)
    local r = CreateFrame("Frame", nil, parent)
    r:SetHeight(DR.ROW - 3)
    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints(r)
    r.bar = K.NewBar(r)
    r.bar:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
    r.bar:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
    local host = CreateFrame("Frame", nil, r)
    host:SetAllPoints(r)
    host:SetFrameLevel((r.bar:GetFrameLevel() or 1) + 2)
    r.own = host:CreateTexture(nil, "OVERLAY")
    r.own:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
    r.own:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
    r.own:SetWidth(3)
    local a = K.Highlight()
    r.own:SetColorTexture(a[1], a[2], a[3], 1)
    r.icon = host:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(DR.ROW - 5, DR.ROW - 5)
    r.icon:SetPoint("LEFT", r, "LEFT", 4, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.name = Text(host, 12, C.textBright)
    r.cells = {}
    for i = 1, #DR.COLS do r.cells[i] = Text(host, 12, C.textNormal, "RIGHT") end
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self) if self._tip then self._tip(self) end end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r:Hide()
    return r
end

function DR.Build()
    if DR.frame then return DR.frame end
    local f = CreateFrame("Frame", "WeintCodexFightReport", UIParent)
    f:SetSize(DR.W, DR.H)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    f:SetFrameStrata("HIGH")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    f.kachel = K.Kachel(f, { shadow = 10 })
    DR.frame = f

    f.head = Text(f, 15, C.textBright)
    f.head:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -14)
    f.head:SetText("Kampfbericht")
    f.close = CreateFrame("Button", nil, f)
    f.close:SetSize(18, 18)
    f.close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -14, -14)
    f.close.tex = f.close:CreateTexture(nil, "ARTWORK")
    f.close.tex:SetAllPoints(f.close)
    f.close.tex:SetTexture(K.MEDIA .. "icon_close")
    f.close.tex:SetVertexColor(unpack(C.textMuted))
    f.close:SetScript("OnClick", function() f:Hide() end)
    f.send = Flat(f, "Melden", function(self)
        if DR.sel then DM.ReportMenu(nil, self, function(channel, target) DM.SendLines(DR.Lines(DR.sel), channel, target) end) end
    end)
    f.send:SetPoint("RIGHT", f.close, "LEFT", -8, 0)
    f.drop = Flat(f, "Löschen", function() DR.Remove(DR.sel) end)
    f.drop:SetPoint("RIGHT", f.send, "LEFT", -4, 0)

    -- Links: die Kaempfe.
    local l = CreateFrame("Frame", nil, f)
    l:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -44)
    l:SetSize(DR.LIST_W, DR.H - 56)
    l.rows = {}
    for i = 1, LROWS do
        local b = CreateFrame("Button", nil, l)
        b:SetSize(DR.LIST_W, 32)
        b:SetPoint("TOPLEFT", l, "TOPLEFT", 0, -(i - 1) * 34)
        b.bg = b:CreateTexture(nil, "BACKGROUND")
        b.bg:SetAllPoints(b)
        b.mark = b:CreateTexture(nil, "ARTWORK")
        b.mark:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
        b.mark:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
        b.mark:SetWidth(3)
        local a = K.Highlight()
        b.mark:SetColorTexture(a[1], a[2], a[3], 1)
        b.res = Text(b, 10, C.textMuted, "RIGHT")
        b.res:SetPoint("TOPRIGHT", b, "TOPRIGHT", -8, -4)
        b.name = Text(b, 12, C.textBright)
        b.name:SetPoint("TOPLEFT", b, "TOPLEFT", 10, -3)
        b.name:SetPoint("RIGHT", b.res, "LEFT", -6, 0)
        b.sub = Text(b, 10, C.textDim)
        b.sub:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 10, 4)
        b.sub:SetPoint("RIGHT", b, "RIGHT", -8, 0)
        b:SetScript("OnClick", function(self)
            DR.sel, DR.follow, DR.off = self._rec, self._rec == DR.List()[1], 0
            DR.Draw()
        end)
        b:Hide()
        l.rows[i] = b
    end
    l:EnableMouseWheel(true)
    l:SetScript("OnMouseWheel", function(_, d)
        local max = math.max(0, #DR.List() - LROWS)
        DR.loff = math.max(0, math.min(max, (DR.loff or 0) - d))
        DR.Draw()
    end)
    f.list = l

    -- Rechts: der gewaehlte Kampf.
    local r = CreateFrame("Frame", nil, f)
    r:SetPoint("TOPLEFT", l, "TOPRIGHT", 18, 0)
    r:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 12)
    f.right = r
    r.name = Text(r, 16, C.textBright)
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
    r.name:SetPoint("RIGHT", r, "RIGHT", 0, 0)
    r.sub = Text(r, 11, C.textMuted)
    r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -3)
    r.stats = {}
    for i = 1, 4 do
        local s = CreateFrame("Frame", nil, r)
        s:SetSize(128, 36)
        s:SetPoint("TOPLEFT", r, "TOPLEFT", (i - 1) * 130, -44)
        s.value = Text(s, 16, C.textBright)
        s.value:SetPoint("TOPLEFT", s, "TOPLEFT", 0, 0)
        s.label = Text(s, 10, C.textDim)
        s.label:SetPoint("TOPLEFT", s.value, "BOTTOMLEFT", 0, -3)
        r.stats[i] = s
    end
    r.tabs = {}
    local x = 0
    for i, t in ipairs(DR.TABS) do
        local b = Flat(r, t.label, function(self) DR.view, DR.off = self._view, 0 DR.Draw() end)
        b._view = t.key
        b:SetPoint("TOPLEFT", r, "TOPLEFT", x, -88)
        x = x + b:GetWidth() + 4
        r.tabs[i] = b
    end
    r.cols = {}
    for i, c in ipairs(DR.COLS) do
        local b = CreateFrame("Button", nil, r)
        b:SetSize(c[3], 16)
        b.text = Text(b, 10, C.textDim, "RIGHT")
        b.text:SetPoint("RIGHT", b, "RIGHT", 0, 0)
        b._col = c
        b:SetScript("OnClick", function(self) DR.sort = self._col[1] DR.Draw() end)
        r.cols[i] = b
    end
    r.rows = {}
    for i = 1, ROWS do
        local row = ReportRow(r)
        row:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -134 - (i - 1) * DR.ROW)
        row:SetPoint("TOPRIGHT", r, "TOPRIGHT", 0, -134 - (i - 1) * DR.ROW)
        r.rows[i] = row
    end
    r.note = Text(r, 11, C.textDim)
    r.note:SetWordWrap(true)
    r.note:SetWidth(DR.W - DR.LIST_W - 50)
    r:EnableMouseWheel(true)
    r:SetScript("OnMouseWheel", function(_, d)
        DR.off = math.max(0, math.min(math.max(0, (DR.count or 0) - (DR.fit or ROWS)), (DR.off or 0) - d))
        DR.Draw()
    end)
    if type(_G.UISpecialFrames) == "table" then table.insert(_G.UISpecialFrames, "WeintCodexFightReport") end
    f:Hide()
    return f
end

local function RightW() return DR.W - 12 - DR.LIST_W - 18 - 16 end

-- Eine Zeile rechts: Balken (Anteil 0..1), Name links, Zellen von rechts.
local function PutRow(row, o)
    local s = o.me and C.surface3 or C.surface2
    row.bg:SetColorTexture(s[1], s[2], s[3], o.me and 0.95 or 0.7)
    row.own:SetShown(o.me and true or false)
    local w = RightW()
    row.bar:SetWidth(o.barW or w)
    row.bar:SetMinMaxValues(0, 1)
    row.bar:SetValue(o.fill or 0)
    row.bar:SetShown((o.fill or 0) > 0)
    local c = o.color or C.accent
    K.PaintBar(row.bar, c[1], c[2], c[3])
    -- Gedaempft: auf vollem Gelb oder Weiss ist weisse Schrift nicht zu lesen.
    row.bar:SetAlpha(o.solid and 1 or 0.42)
    if o.icon then row.icon:SetTexture(o.icon) row.icon:Show() else row.icon:Hide() end
    local right = 0
    for i = #DR.COLS, 1, -1 do
        local cell, cw = row.cells[i], o.widths and o.widths[i]
        cell:ClearAllPoints()
        if cw then
            cell:SetPoint("RIGHT", row, "RIGHT", -right - 6, 0)
            cell:SetWidth(cw - 6)
            cell:SetText(o.cells[i] or "")
            cell:SetTextColor(unpack(o.colors and o.colors[i] or C.textNormal))
            cell:Show()
            right = right + cw
        else
            cell:Hide()
        end
    end
    row.name:ClearAllPoints()
    local x = o.icon and DR.ROW + 4 or 9 + (o.indent or 0)
    row.name:SetPoint("LEFT", row, "LEFT", x, 0)
    row.name:SetWidth(math.max(40, w - right - x - 8))
    row.name:SetTextColor(unpack(o.muted and C.textMuted or C.textBright))
    row.name:SetText(o.name)
    row._tip = o.tip
    row:Show()
end

local function PutHead(r, labels, widths, sortable)
    local right = 0
    for i = #DR.COLS, 1, -1 do
        local b, w = r.cols[i], widths[i]
        if w then
            b:ClearAllPoints()
            b:SetPoint("TOPRIGHT", r, "TOPRIGHT", -right - 6, -116)
            b:SetWidth(w - 6)
            b.text:SetText(labels[i])
            b.text:SetTextColor(unpack(sortable and DR.sort == b._col[1] and C.textBright or C.textDim))
            b:EnableMouse(sortable and true or false)
            b:Show()
            right = right + w
        else
            b:Hide()
        end
    end
end

local function WhenText(at)
    if type(at) ~= "number" or at <= 0 or not _G.date then return "früher" end
    return _G.date("%d.%m. %H:%M", at)
end

local DRAW = {}

function DRAW.over(r, rec)
    local labels, widths = {}, {}
    for i, c in ipairs(DR.COLS) do labels[i], widths[i] = c[2], c[3] end
    PutHead(r, labels, widths, true)
    local list = DR.Sorted(rec, DR.sort)
    local top = list[1] and list[1][DR.sort] or 0
    local off = DR.off or 0
    local n = 0
    for i = 1, DR.fit do
        local p = list[i + off]
        if not p then break end
        n = n + 1
        local cells = {}
        for k, c in ipairs(DR.COLS) do
            local v = p[c[1]]
            -- Nicht auf der Liste des Spiels: ein Strich, keine Null.
            if v then cells[k] = c[4] and DM.Format(Rate(v, rec.secs)) or (c[1] == "taken" and DM.Format(v) or tostring(v))
            else cells[k] = "–" end
        end
        local cr, cg, cb = ClassRGB(p.c)
        PutRow(r.rows[i], { name = (i + off) .. ". " .. p.n, me = p.me, fill = top > 0 and (p[DR.sort] or 0) / top or 0,
            color = { cr, cg, cb }, cells = cells, widths = widths, tip = function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(p.n, 1, 1, 1)
                local m = C.textMuted
                local function L(a, b) if b then GameTooltip:AddDoubleLine(a, b, m[1], m[2], m[3], 1, 1, 1) end end
                L("Schaden", p.dmg and DM.Format(p.dmg)) L("Heilung", p.heal and DM.Format(p.heal))
                L("Erlitten", p.taken and DM.Format(p.taken)) L("davon vermeidbar", p.avoid and DM.Format(p.avoid))
                L("Unterbrechungen", p.int) L("Bannungen", p.disp) L("Tode", p.dead)
                GameTooltip:Show()
            end })
    end
    return n, #list, "Klick auf eine Spaltenüberschrift sortiert. „–“ heißt: steht nicht auf der Liste des Spiels."
end

function DRAW.dead(r, rec)
    local widths = { [5] = 74, [6] = 88 }
    PutHead(r, { [5] = "Schaden", [6] = "Leben davor" }, widths, false)
    local lines = {}
    for _, d in ipairs(rec.d) do
        lines[#lines + 1] = { d = d }
        for _, h in ipairs(d.h or {}) do lines[#lines + 1] = { h = h } end
        if not d.h then lines[#lines + 1] = { none = true } end
    end
    local off, n = DR.off or 0, 0
    for i = 1, DR.fit do
        local e = lines[i + off]
        if not e then break end
        n = n + 1
        if e.d then
            local cr, cg, cb = ClassRGB(e.d.c)
            PutRow(r.rows[i], { name = e.d.n .. (e.d.t and ("  –  nach " .. DM.Clock(e.d.t)) or ""), me = e.d.me, fill = 1, barW = 6, solid = true,
                color = { cr, cg, cb }, cells = {}, widths = {} })
        elseif e.none then
            PutRow(r.rows[i], { name = DR.NO_RECAP, indent = 16, muted = true, fill = 0, cells = {}, widths = {} })
        else
            local h = e.h
            PutRow(r.rows[i], { indent = 16, name = Before({ before = h[1] >= 0 and h[1] or nil }) .. "  " .. h[2] .. (h[3] and (" (" .. h[3] .. ")") or "")
                .. (h[6] and "  – vermeidbar" or ""), fill = h[5] >= 0 and h[5] / 100 or 0, color = C.danger,
                cells = { [5] = DM.Format(h[4]), [6] = h[5] >= 0 and (h[5] .. " %") or "–" }, widths = widths })
        end
    end
    return n, #lines, #rec.d == 0 and "In diesem Kampf ist niemand gestorben." or nil
end

function DRAW.spells(r, rec)
    local prev = DR.Previous(rec)
    local widths = { [4] = 82, [5] = 64, [6] = 104 }
    PutHead(r, { [4] = "Pro Sekunde", [5] = "Anteil", [6] = prev and "Versuch davor" or "" }, widths, false)
    local list, sum = rec.s or {}, 0
    for _, s in ipairs(list) do sum = sum + s[2] end
    local old = {}
    if prev and prev.sm == rec.sm then
        for _, s in ipairs(prev.s or {}) do old[s[1] .. (s[3] or "")] = s[2] / prev.secs end
    end
    local off, n = DR.off or 0, 0
    for i = 1, DR.fit do
        local s = list[i + off]
        if not s then break end
        n = n + 1
        local now = s[2] / rec.secs
        local was = old[s[1] .. (s[3] or "")]
        local cmp, col = "", C.textDim
        if was and was > 0 then
            local d = math.floor((now / was - 1) * 100 + 0.5)
            cmp = string.format("%s%d %%", d > 0 and "+" or "", d)
            col = d > 0 and C.success or d < 0 and C.danger or C.textNormal
        elseif prev and prev.sm == rec.sm and prev.s then
            cmp = "nicht dabei"
        end
        local label = Str(DM.SpellName(s[1])) or ("Zauber " .. s[1])
        PutRow(r.rows[i], { name = label .. (s[3] and (" (" .. s[3] .. ")") or ""), icon = K.Plain(DM.SpellIcon(s[1])),
            fill = s[2] / list[1][2], cells = { [4] = DM.Format(now), [5] = string.format("%d%%", math.floor(s[2] / sum * 100 + 0.5)), [6] = cmp },
            colors = { [6] = col }, widths = widths, tip = function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                pcall(GameTooltip.SetSpellByID, GameTooltip, s[1])
                GameTooltip:Show()
            end })
    end
    if #list == 0 then return 0, 0, "Zu diesem Kampf nennt das Spiel keine Zauber von dir." end
    return n, #list, (rec.sm == "h" and "Deine Heilung" or "Dein Schaden") .. " je Zauber, pro Sekunde des ganzen Kampfes"
        .. (prev and " – verglichen mit dem Versuch davor." or ".") .. " Kritische Treffer und Laufzeiten nennt das Spiel Addons nicht."
end

function DRAW.tries(r, rec)
    local widths = { [2] = 62, [3] = 84, [4] = 84, [5] = 62, [6] = 48 }
    local field, label = DR.MyField(rec)
    PutHead(r, { [2] = "Dauer", [3] = "Gruppe/s", [4] = "Du/s", [5] = "Dein Platz", [6] = "Tode" }, widths, false)
    local list = DR.Attempts(rec)
    local max, best = 0, 0
    for _, a in ipairs(list) do
        max = math.max(max, a.secs)
        local me = DR.Me(a)
        best = math.max(best, me and Rate(me[field], a.secs) or 0)
    end
    -- Der neueste oben.
    local off, n = DR.off or 0, 0
    for i = 1, DR.fit do
        local a = list[#list + 1 - i - off]
        if not a then break end
        n = n + 1
        local _, rank = DR.Sorted(a, field)
        local me = DR.Me(a)
        local mine = me and Rate(me[field], a.secs)
        local res = DR.ResultText(a)
        PutRow(r.rows[i], { name = WhenText(a.at) .. (res and ("  " .. res) or ""), me = a == rec, fill = max > 0 and a.secs / max or 0,
            color = a.res == "kill" and C.success or a.res == "wipe" and C.danger or C.info,
            cells = { [2] = DM.Clock(a.secs), [3] = DM.Format(Rate(DR.Sum(a, "dmg"), a.secs)), [4] = mine and DM.Format(mine) or "–",
                [5] = rank and (rank .. "/" .. #a.p) or "–", [6] = tostring(#a.d) },
            colors = { [4] = mine and mine == best and C.textBright or C.textNormal }, widths = widths })
    end
    local note = "Balken: wie lange der Kampf ging. „Du/s“: " .. label .. " pro Sekunde des ganzen Kampfes."
    if #list < 2 then note = "Bisher nur dieser eine Kampf gegen " .. DR.Title(rec) .. ". Ab dem zweiten Versuch stehen sie hier nebeneinander." end
    return n, #list, note
end

function DR.Draw()
    local f = DR.frame
    if not (f and f:IsShown()) then return end
    local list = DR.List()
    local known = false
    for _, r in ipairs(list) do if r == DR.sel then known = true end end
    if not known or DR.follow then DR.sel = list[1] end
    DR.loff = math.max(0, math.min(DR.loff or 0, math.max(0, #list - LROWS)))
    for i, b in ipairs(f.list.rows) do
        local rec = list[i + DR.loff]
        b._rec = rec
        b:SetShown(rec ~= nil)
        if rec then
            local on = rec == DR.sel
            local s = on and C.surface3 or C.surface2
            b.bg:SetColorTexture(s[1], s[2], s[3], on and 1 or 0.55)
            b.mark:SetShown(on)
            b.name:SetText(DR.Title(rec))
            b.res:SetText(DR.ResultText(rec) or "")
            b.res:SetTextColor(unpack(rec.res == "kill" and C.success or rec.res == "wipe" and C.danger or C.textMuted))
            b.sub:SetText(WhenText(rec.at) .. "  ·  " .. DM.Clock(rec.secs) .. "  ·  " .. #rec.p .. " Spieler")
        end
    end
    local r, rec = f.right, DR.sel
    for _, row in ipairs(r.rows) do row:Hide() end
    for _, c in ipairs(r.cols) do c:Hide() end
    f.send:SetShown(rec ~= nil)
    f.drop:SetShown(rec ~= nil)
    for _, s in ipairs(r.stats) do s:SetShown(rec ~= nil) end
    for _, t in ipairs(r.tabs) do
        t._on = t._view == DR.view
        t:SetShown(rec ~= nil)
        t.line:SetShown(t._on)
        t.text:SetTextColor(unpack(t._on and C.textBright or C.textMuted))
    end
    r.note:ClearAllPoints()
    if not rec then
        r.name:SetText("Noch kein Kampf")
        r.sub:SetText("")
        r.note:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -28)
        local _, why
        if DM.Available() and not K.InCombat() then _, why = DR.Read("Current") end
        r.note:SetText(DM.Available()
            and ((DR.WHY[why] and (DR.WHY[why] .. " ") or "") .. "Nach dem nächsten Kampf ab " .. DR.MIN_SECS .. " Sekunden steht er hier. Bosskämpfe bleiben gespeichert, auch nach dem Ausloggen.")
            or "Die Schadensmessung des Spiels steht auf diesem Client nicht zur Verfügung.")
        r.note:Show()
        return
    end
    local res = DR.ResultText(rec)
    r.name:SetText(DR.Title(rec) .. (res and ("  –  " .. res) or ""))
    r.sub:SetText(WhenText(rec.at) .. "  ·  " .. DM.Clock(rec.secs) .. (rec.zone and ("  ·  " .. rec.zone) or ""))
    local field, label = DR.MyField(rec)
    local _, rank = DR.Sorted(rec, field)
    local me = DR.Me(rec)
    local st = {
        { PerSec(DR.Sum(rec, "dmg"), rec.secs), "Schaden der Gruppe" },
        { PerSec(DR.Sum(rec, "heal"), rec.secs), "Heilung der Gruppe" },
        { me and me[field] and PerSec(me[field], rec.secs) or "–", (field == "heal" and "Deine " or "Dein ") .. label .. (rank and me[field] and (" · Platz " .. rank) or "") },
        { tostring(#rec.d), #rec.d == 1 and "Tod" or "Tode" },
    }
    for i, s in ipairs(st) do r.stats[i].value:SetText(s[1]) r.stats[i].label:SetText(s[2]) end
    DR.fit = ROWS - 2
    local n, total, note = (DRAW[DR.view] or DRAW.over)(r, rec)
    DR.count = total
    if total > DR.fit then
        note = string.format("%d–%d von %d, Mausrad blättert.", (DR.off or 0) + 1, (DR.off or 0) + n, total) .. (note and (" " .. note) or "")
    end
    r.note:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -134 - n * DR.ROW - 6)
    r.note:SetText(note or "")
    r.note:SetShown(note ~= nil)
end

-- Einen Kampf loeschen: nur den gewaehlten, hier und im Speicher.
function DR.Remove(rec)
    if not rec then return false end
    local found = false
    for _, list in ipairs({ DR.mem, DR.Store(false) or {} }) do
        for i = #list, 1, -1 do if list[i] == rec then table.remove(list, i) found = true end end
    end
    DR.sel, DR.off = nil, 0
    DR.Draw()
    return found
end

function DR.Open(rec)
    DR.Build()
    local ok, err = pcall(DR.Pull)
    if not ok then K.Report(KEY, err) end
    DR.sel, DR.follow, DR.off = rec or DR.List()[1], rec == nil, 0
    DR.frame:Show()
    DR.Draw()
end

function DR.Toggle()
    if DR.frame and DR.frame:IsShown() then DR.frame:Hide() else DR.Open() end
end

-- Bosskaempfe ohne die Bosskampf-Seite: dann sagt das Spiel Bescheid.
DR.login = _G.time and _G.time() or 0
local ev = CreateFrame("Frame")
pcall(ev.RegisterEvent, ev, "ENCOUNTER_END")
pcall(ev.RegisterEvent, ev, "DAMAGE_METER_RESET")
ev:SetScript("OnEvent", K.Measured("Schadensanzeige", function(_, event, id, name, _, _, success)
    if event == "DAMAGE_METER_RESET" then
        -- Die Nummern der Kaempfe koennen danach von vorn beginnen.
        DR.seen, DR.login = {}, DR.login + 1
        return
    end
    if not K.IsActive(KEY) then return end
    local pd = DR.pending
    if pd and (_G.time and _G.time() or 0) - pd.at <= 3 then return end
    id, success = Num(id), K.Plain(success)
    DR.BossEnd(name, id and ("e" .. id) or nil, (success == 1 or success == true) and "kill" or "wipe", nil)
end))
DR.events = ev

WeintCodex.Hold("ui/damagereport.lua", function() return { DR = DR } end)
