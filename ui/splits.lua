--------------------------------------------------
-- WeintCodex :: Zwischenzeiten und Verlauf der Laeufe (1.2.0.0)
--------------------------------------------------
-- Wunsch des Besitzers nach dem Vergleich der Addons: "Zwischenzeiten im
-- Raid je Boss gegen den besten Lauf, dazu ein Verlauf deiner Dungeon-
-- Laeufe". Verhalten wie bei Naowh Forever (Speedrun Splits), eigener Code.
--
-- GEMESSEN WIRD, was ui/dungeonrun.lua als Sieg meldet: die Zeit seit dem
-- ersten eigenen Kampf in der Instanz. Ein Boss, den man nur tot daliegen
-- sieht, hat KEINE Zeit ("gesehen", nicht "besiegt um") - er steht ohne Zahl
-- in der Liste. Wer laenger als PAUSE_MIN draussen ist (Abend vorbei, ID
-- laeuft weiter), dessen Uhr steht so lange; kurz draussen (Lauf zurueck
-- nach einem Wipe) zaehlt mit.
--
-- DER BESTE LAUF ist der mit den meisten besiegten Bossen, bei Gleichstand
-- der kuerzere. "Vollstaendig" wird nie behauptet: welche Bosse zu einem
-- Lauf gehoeren, weiss niemand sicher (seltene, beschworene, Fluegel).
--
-- Gespeichert je Charakter (SavedData.dungeonRuns[Name-Realm][Instanz]),
-- hoechstens KEEP Laeufe je Instanz. Nichts wird gesendet.
--   Lauf: { at = Beginn, secs = Zeit des letzten Siegs, k = { { Schluessel,
--           Sekunden | false, Name }, ... } }
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UISplits = {}

local SP = WeintCodex.UISplits
local K = WeintCodex.UIKit
local DR = WeintCodex.UIDungeonRun
local KEY = "comfort"

SP.DEFAULTS = {
    splitsWindow = "raid",     -- "off" | "raid" | "all"
    splitsSay = true,          -- Zeile im Chat, wenn es einen Vergleich gibt
}
SP.KEEP = 20
SP.PAUSE_MIN = 600
SP.ROWS, SP.ROW_H, SP.W = 12, 16, 250

local function Time() return _G.time and _G.time() or 0 end

--------------------------------------------------
-- Bestand
--------------------------------------------------

local function Store(inst, create)
    local sd = WeintCodex.SavedData
    local char = K.CharKey and K.CharKey()
    if type(sd) ~= "table" or type(char) ~= "string" or type(inst) ~= "number" then return nil end
    if type(sd.dungeonRuns) ~= "table" then
        if not create then return nil end
        sd.dungeonRuns = {}
    end
    local c = sd.dungeonRuns[char]
    if type(c) ~= "table" then
        if not create then return nil end
        c = {}
        sd.dungeonRuns[char] = c
    end
    if type(c[inst]) ~= "table" then
        if not create then return nil end
        c[inst] = {}
    end
    return c[inst]
end

-- Sekunden seit dem ersten Kampf, ohne lange Pausen; nil ohne Beginn.
function SP.Elapsed(r, at)
    if type(r) ~= "table" or type(r.start) ~= "number" then return nil end
    return math.max(0, (at or Time()) - r.start - (r.pause or 0))
end

-- Gehoert ein Schluessel "Dungeon/Boss" zu diesem Dungeon (nil = jeder)?
local function Mine(key, dungeon)
    return dungeon == nil or (type(key) == "string" and key:sub(1, #dungeon + 1) == dungeon .. "/")
end

-- Besiegte Bosse eines Laufs und die Zeit bis zum letzten (nil = ungemessen).
function SP.Sum(run, dungeon)
    local n, last = 0, nil
    for _, k in ipairs(run.k or {}) do
        if Mine(k[1], dungeon) then
            n = n + 1
            if type(k[2]) == "number" and (not last or k[2] > last) then last = k[2] end
        end
    end
    return n, last
end

-- Der beste Lauf (ohne den laufenden `skip`): meiste Bosse, dann kuerzeste Zeit.
function SP.Best(inst, dungeon, skip)
    local best, bn, bs
    for _, run in ipairs(Store(inst) or {}) do
        if run.at ~= skip then
            local n, secs = SP.Sum(run, dungeon)
            if secs and (not best or n > bn or (n == bn and secs < bs)) then best, bn, bs = run, n, secs end
        end
    end
    return best, bn, bs
end

local function SplitOf(run, key)
    for _, k in ipairs(run and run.k or {}) do
        if k[1] == key then return type(k[2]) == "number" and k[2] or nil end
    end
    return nil
end

local function Entry(inst, r, create)
    local list = Store(inst, create)
    if not list then return nil end
    for _, run in ipairs(list) do if run.at == r.at then return run end end
    if not create then return nil end
    local run = { at = r.at, k = {} }
    list[#list + 1] = run
    -- Aelteste raus, aber nie den besten.
    while #list > SP.KEEP do
        local best = SP.Best(inst)
        table.remove(list, list[1] == best and 2 or 1)
    end
    return run
end

local function Signed(d)
    local s = (d < 0 and "-" or "+") .. WeintCodex.UIBossMod.Format(math.abs(d))
    return s
end
SP.Signed = Signed

-- Von ui/dungeonrun.lua: ein Boss dieses Laufs liegt. timed = false: nur tot
-- gesehen, die Zeit ist unbekannt.
function SP.OnKill(inst, r, key, e, timed)
    local secs = timed and SP.Elapsed(r) or false
    local run = Entry(inst, r, true)
    if not run then return end
    local name = type(e) == "table" and (e.de or e.en) or nil
    run.k[#run.k + 1] = { key, secs, type(name) == "string" and name or key:match("/(.+)$") or key }
    if secs then run.secs = secs end
    if secs and K.IsActive(KEY) and K.Get(KEY, "splitsSay") then
        local best = SP.Best(inst, nil, r.at)
        local was = SplitOf(best, key)
        if was then
            local d = secs - was
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Zwischenzeit " .. run.k[#run.k][3] .. ": "
                .. WeintCodex.UIBossMod.Format(secs) .. " (" .. WeintCodex.ColorText(d <= 0 and "green" or "red", Signed(d))
                .. " gegen deinen besten Lauf)")
        end
    end
    SP.Refresh()
end

--------------------------------------------------
-- Fuer "Dein Stand" auf Dungeon- und Schlachtzugseite
--------------------------------------------------

-- { label, value, tip } oder nil ohne aufgezeichneten Lauf.
function SP.Standing(inst, dungeon)
    local list = Store(inst)
    if not list then return nil end
    local F = WeintCodex.UIBossMod.Format
    local runs, lines = 0, {}
    for i = #list, 1, -1 do
        local n, secs = SP.Sum(list[i], dungeon)
        if n > 0 then
            runs = runs + 1
            if #lines < 8 then
                lines[#lines + 1] = (_G.date and _G.date("%d.%m. %H:%M", list[i].at) or "?") .. "  ·  "
                    .. n .. (n == 1 and " Boss" or " Bosse") .. "  ·  " .. (secs and F(secs) or "Zeit nicht gemessen")
            end
        end
    end
    if runs == 0 then return nil end
    local _, bn, bs = SP.Best(inst, dungeon)
    local value = runs .. (runs == 1 and " Lauf" or " Läufe")
    if bs then value = value .. "  ·  bester: " .. bn .. (bn == 1 and " Boss in " or " Bosse in ") .. F(bs) end
    return { label = "Läufe", value = value,
        tip = table.concat(lines, "\n") .. "\n\nVom ersten Kampf bis zum letzten besiegten Boss, mit diesem Charakter. Bester Lauf: die meisten Bosse, dann die kürzeste Zeit." }
end

--------------------------------------------------
-- Fenster
--------------------------------------------------

local frame

-- Zeilen: erledigte Bosse in Reihenfolge, dann was im besten Lauf noch kam.
-- { Name, Zeit | nil, Unterschied | nil, offen }
local rowsBuf = {}
function SP.Lines(inst, r)
    wipe(rowsBuf)
    local run = Entry(inst, r, false)
    local best = SP.Best(inst, nil, r.at)
    local done = {}
    for _, k in ipairs(run and run.k or {}) do
        local was = SplitOf(best, k[1])
        local secs = type(k[2]) == "number" and k[2] or nil
        done[k[1]] = true
        rowsBuf[#rowsBuf + 1] = { k[3], secs, secs and was and (secs - was) or nil, false }
    end
    for _, k in ipairs(best and best.k or {}) do
        if not done[k[1]] and type(k[2]) == "number" then rowsBuf[#rowsBuf + 1] = { k[3], k[2], nil, true } end
    end
    -- Zu viele: die aeltesten erledigten weichen.
    while #rowsBuf > SP.ROWS do table.remove(rowsBuf, 1) end
    return rowsBuf
end

function SP.Here()
    local BID = WeintCodex.BossID
    local inst = BID and BID.InstanceID and BID.InstanceID()
    if not (inst and BID.InInstance and BID.InInstance()) then return nil end
    return inst, DR.Current(inst)
end

function SP.Wanted()
    if not K.IsActive(KEY) then return false end
    local w = K.Get(KEY, "splitsWindow")
    if w == "off" then return false end
    if w == "all" then return true end
    if not _G.IsInInstance then return false end
    local _, kind = _G.IsInInstance()
    return K.Plain(kind) == "raid"
end

local function Build()
    if frame then return frame end
    local F = WeintCodex.UIBossMod.Format
    frame = CreateFrame("Frame", "WeintCodexSplits", UIParent)
    frame:SetSize(SP.W, 60)
    frame:SetFrameStrata("LOW")
    frame.kachel = K.Kachel(frame, { shadow = 4 })
    frame.head = K.NewText(frame, 12, "OVERLAY")
    frame.head:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -7)
    frame.head:SetText("Zwischenzeiten")
    frame.clock = K.NewText(frame, 12, "OVERLAY")
    frame.clock:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -26, -7)
    frame.close = WeintCodex.CreateButton(frame, { text = "×", kind = "ghost", height = 18, size = 13,
        tooltip = "Schließen – für diesen Lauf. Ganz aus: Einstellungen → Bosskämpfe.",
        onClick = function() local _, r = SP.Here() SP.closed = r and r.at or true frame:Hide() end })
    frame.close:SetWidth(20)
    frame.close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -3)
    frame.rows = {}
    for i = 1, SP.ROWS do
        local r = CreateFrame("Frame", nil, frame)
        r:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -24 - (i - 1) * SP.ROW_H)
        r:SetPoint("RIGHT", frame, "RIGHT", -8, 0)
        r:SetHeight(SP.ROW_H)
        r.diff = K.NewText(r, 11, "OVERLAY")
        r.diff:SetPoint("RIGHT", r, "RIGHT", 0, 0)
        r.diff:SetJustifyH("RIGHT")
        r.time = K.NewText(r, 11, "OVERLAY")
        r.time:SetPoint("RIGHT", r, "RIGHT", -50, 0)
        r.time:SetJustifyH("RIGHT")
        r.name = K.NewText(r, 11, "OVERLAY")
        r.name:SetPoint("LEFT", r, "LEFT", 0, 0)
        r.name:SetPoint("RIGHT", r, "RIGHT", -98, 0)
        r.name:SetJustifyH("LEFT")
        r.name:SetWordWrap(false)
        frame.rows[i] = r
    end
    frame:Hide()
    frame.WCShowForUnlock = function(self, on)
        self._unlock = on and true or nil
        if on then
            SP.Fill({ { "Erster Boss", 252, -14, false }, { "Zweiter Boss", 611, 23, false }, { "Dritter Boss", 905, nil, true } })
            self.clock:SetText("12:08")
            self:Show()
        else
            SP.Refresh()
        end
    end
    frame:SetScript("OnUpdate", function(self, el)
        self._acc = (self._acc or 0) + (el or 0)
        if self._acc < 1 or self._unlock then return end
        self._acc = 0
        local _, r = SP.Here()
        local secs = r and SP.Elapsed(r)
        if secs then self.clock:SetText(F(secs)) end
    end)
    K.RegisterMover(frame, "splits", "Zwischenzeiten", K.Layout("splits"))
    K.DragToMove(frame, "splits")
    SP.frame = frame
    return frame
end
SP.Build = Build

function SP.Fill(list)
    local f = Build()
    local F = WeintCodex.UIBossMod.Format
    local C = WeintCodex.Colors
    for i, r in ipairs(f.rows) do
        local e = list[i]
        if e then
            local dim = e[4]
            local n = dim and C.textFaint or C.textNormal
            r.name:SetText(e[1])
            r.name:SetTextColor(n[1], n[2], n[3], 1)
            r.time:SetText(e[2] and F(e[2]) or "gesehen")
            local t = (dim or not e[2]) and C.textFaint or C.textBright
            r.time:SetTextColor(t[1], t[2], t[3], 1)
            r.diff:SetText(e[3] and Signed(e[3]) or "")
            local d = (e[3] or 0) <= 0 and C.success or C.danger
            r.diff:SetTextColor(d[1], d[2], d[3], 1)
            r:Show()
        else
            r:Hide()
        end
    end
    f:SetHeight(28 + math.max(#list, 1) * SP.ROW_H)
end

function SP.Refresh()
    if frame and frame._unlock then return end
    local inst, r = SP.Here()
    local show = r and r.start and SP.Wanted() and SP.closed ~= r.at
    if not show then if frame then frame:Hide() end return end
    local list = SP.Lines(inst, r)
    -- Ohne Sieg und ohne frueheren Lauf gibt es nichts zu zeigen.
    if #list == 0 then if frame then frame:Hide() end return end
    SP.Fill(list)
    frame.clock:SetText(WeintCodex.UIBossMod.Format(SP.Elapsed(r) or 0))
    frame:Show()
end

--------------------------------------------------
-- Einstellungen (Rubrik Bosskaempfe, Allgemein)
--------------------------------------------------

function SP.BuildSection(B)
    B:Section("Zwischenzeiten und Läufe",
        "Die Zeit vom ersten Kampf bis zu jedem Boss, verglichen mit deinem besten Lauf. Alle Läufe stehen auf der Dungeon- und Raidseite unter „Dein Stand“.")
    B:Row({ type = "dropdown", label = "Fenster mit Zwischenzeiten", key = "splitsWindow", items = {
                { value = "raid", text = "Im Schlachtzug" }, { value = "all", text = "In Dungeons und Schlachtzügen" }, { value = "off", text = "Aus" } } },
          { type = "toggle", label = "Zwischenzeit im Chat", key = "splitsSay",
            description = "Nach einem Sieg eine Zeile – nur für dich, und nur, wenn es einen früheren Lauf zum Vergleichen gibt." })
end

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(SP.DEFAULTS) do
        if mod.defaults[k] == nil then mod.defaults[k] = v end
    end
end

DR.Listen(function(what, inst, r, key, e, timed)
    if what == "kill" then SP.OnKill(inst, r, key, e, timed) else SP.Refresh() end
end)
K.Listen(function(kind, module, key)
    if kind == "setting" and module == KEY and key == "splitsWindow" then SP.closed = nil SP.Refresh() end
end)

-- /wcui speicher: interne Tabellen dieser Datei.
WeintCodex.Hold("ui/splits.lua", function() return { rowsBuf = rowsBuf } end)
