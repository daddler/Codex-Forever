--------------------------------------------------
-- WeintCodex :: Filter neben der Gruppensuche (1.2.0.0)
--------------------------------------------------
-- Auf Wunsch des Besitzers: rechts neben "Gruppen durchsuchen"
-- (LFGBrowseFrame) ein Feld mit Filtern und einer eigenen, kurzen Liste -
-- welche Rolle fehlt noch, wer ist drin, welche Stufe.
--
-- NUR GELESEN: gesucht wird weiter mit dem Spiel. Das Feld liest, was das
-- Spiel gefunden hat (C_LFGList.GetFilteredSearchResults und
-- GetSearchResult*), schreibt nichts in dessen Listen und laedt nirgends
-- ein - Einladen und Anfragen bleiben die Knoepfe des Spiels. In der Liste
-- des Spiels werden unpassende Zeilen nur blasser (SetAlpha).
--
-- Nennt das Spiel etwas nicht (Rollen, Stufe), bleibt der Eintrag stehen:
-- unbekannt ist kein Grund zum Ausblenden. Waehrend der Nachrichtensperre
-- (Bosskampf) gibt das Spiel Spielerdaten nur geheim heraus - dann liest
-- das Feld nicht.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIGroupFinder = {}

local GF = WeintCodex.UIGroupFinder
local K = WeintCodex.UIKit
local KEY = "comfort"
local C = WeintCodex.Colors

GF.DEFAULTS = { groupFinder = true }
GF.W, GF.ROWS, GF.ROW_H, GF.LIST_Y = 300, 9, 36, -118
GF.LEVELS = 5

-- Filter gelten bis zum Ausloggen: eine gestern eingestellte Auswahl, die
-- heute Gruppen versteckt, waere eine Falle.
GF.filter = { kind = "all", role = "any", level = false, known = false, text = "" }

local KINDS = { { "all", "Alle Einträge" }, { "group", "Gruppen" }, { "solo", "Einzelne" } }
local ROLES = { { "any", "Jede Rolle" }, { "TANK", "Tank" }, { "HEALER", "Heiler" }, { "DAMAGER", "Schaden" } }
local ROLE_TEXT = { TANK = "Tank", HEALER = "Heiler", DAMAGER = "Schaden" }
local ORDER = { "TANK", "HEALER", "DAMAGER" }
GF.KIND_LIST, GF.ROLE_LIST = KINDS, ROLES

local function Plain(v) return K.Plain(v) end
function GF.On() return K.IsActive(KEY) and K.Get(KEY, "groupFinder") and true or false end
local function Num(v) v = Plain(v) return type(v) == "number" and v or nil end
local function Str(v) v = Plain(v) return type(v) == "string" and v ~= "" and v or nil end
local function API(name, ...)
    local f = _G.C_LFGList and _G.C_LFGList[name]
    if type(f) ~= "function" then return nil end
    local ok, a, b = pcall(f, ...)
    if not ok then return nil end
    return a, b
end

--------------------------------------------------
-- Lesen
--------------------------------------------------

local function Roles(t)
    if type(t) ~= "table" then return nil end
    return { TANK = K.Bool(t.tank, false), HEALER = K.Bool(t.healer, false), DAMAGER = K.Bool(t.dps, false) }
end

-- Eintrag -> { id, solo, n, name, class, level, need = { TANK = n }, needKnown,
-- offers, acts, comment, known, members } oder nil (weg, eigener).
function GF.Read(id)
    local info = API("GetSearchResultInfo", id)
    if type(info) ~= "table" or K.Bool(info.isDelisted, false) or K.Bool(info.hasSelf, false) then return nil end
    local n = Num(info.numMembers)
    if not n then return nil end
    local e = { id = id, n = n, solo = n <= 1, comment = Str(info.comment), need = {}, members = {}, acts = {} }
    e.known = (Num(info.numGuildMates) or 0) + (Num(info.numCharFriends) or 0) + (Num(info.numBNetFriends) or 0)
    for i = 1, math.min(n, 40) do
        local p = API("GetSearchResultPlayerInfo", id, i)
        if type(p) == "table" then
            local m = { name = Str(p.name), class = Str(p.classFilename), className = Str(p.className), level = Num(p.level),
                        role = Str(p.assignedRole), lead = K.Bool(p.isLeader, false), area = Str(p.areaName) }
            if e.solo then e.offers = Roles(p.lfgRoles) end
            if m.lead or e.solo then e.lead = m end
            e.members[#e.members + 1] = m
        end
    end
    e.lead = e.lead or e.members[1]
    e.name = e.lead and e.lead.name or Str(info.leaderName)
    if not e.solo then
        local counts = API("GetSearchResultMemberCounts", id)
        if type(counts) == "table" then
            for _, r in ipairs(ORDER) do
                local left = Num(counts[r .. "_REMAINING"])
                if left then e.need[r] = left e.needKnown = true end
            end
        end
    end
    local ids = Plain(info.activityIDs)
    if type(ids) == "table" then
        for _, a in ipairs(ids) do
            local t = API("GetActivityInfoTable", a)
            local name = type(t) == "table" and (Str(t.shortName) or Str(t.fullName))
            if name then e.acts[#e.acts + 1] = name end
        end
    end
    return e
end

local function Fold(s)
    local S = WeintCodex.Search
    return S and S.Fold and S.Fold(s) or s
end

local function HasText(e, q)
    if q == "" then return true end
    local function In(s) return s ~= nil and Fold(s):find(q, 1, true) ~= nil end
    if In(e.name) or In(e.comment) then return true end
    for _, a in ipairs(e.acts) do if In(a) then return true end end
    for _, m in ipairs(e.members) do if In(m.name) or In(m.className) or In(m.area) then return true end end
    return false
end

function GF.Match(e, f, myLevel)
    f = f or GF.filter
    if f.kind == "group" and e.solo or f.kind == "solo" and not e.solo then return false end
    if f.role ~= "any" then
        if e.solo then
            if e.offers and not e.offers[f.role] then return false end
        elseif e.needKnown and e.need[f.role] ~= nil and e.need[f.role] <= 0 then
            return false
        end
    end
    if f.level and myLevel and e.lead and e.lead.level and math.abs(e.lead.level - myLevel) > GF.LEVELS then return false end
    if f.known and e.known <= 0 then return false end
    return HasText(e, Fold(f.text or ""))
end

function GF.Filtered()
    local f = GF.filter
    return f.kind ~= "all" or f.role ~= "any" or f.level or f.known or (f.text or "") ~= ""
end

-- Was ein Eintrag sucht oder anbietet, in Worten.
function GF.RoleText(e)
    if e.solo then
        if not e.offers then return "Rolle nicht bekannt" end
        local out = {}
        for _, r in ipairs(ORDER) do if e.offers[r] then out[#out + 1] = ROLE_TEXT[r] end end
        return #out > 0 and ("spielt " .. table.concat(out, ", ")) or "Rolle nicht angegeben"
    end
    if not e.needKnown then return "freie Plätze nicht bekannt" end
    local out = {}
    for _, r in ipairs(ORDER) do
        local n = e.need[r]
        if n and n > 0 then out[#out + 1] = (n > 1 and (n .. "× ") or "") .. ROLE_TEXT[r] end
    end
    return #out > 0 and ("sucht " .. table.concat(out, ", ")) or "keine Rolle mehr frei"
end

--------------------------------------------------
-- Liste
--------------------------------------------------

local all, shown, hits = {}, {}, {}
GF.shown, GF.hits = shown, hits
GF.offset, GF.total = 0, 0

function GF.Locked()
    local G = WeintCodex.UIGroupCDs
    return G and G.Locked() or false
end

function GF.Collect()
    for i = #all, 1, -1 do all[i] = nil end
    GF.total = 0
    if GF.Locked() then return all end
    local _, ids = API("GetFilteredSearchResults")
    ids = Plain(ids)
    if type(ids) ~= "table" then return all end
    for _, id in ipairs(ids) do
        id = Num(id)
        local e = id and GF.Read(id)
        if e then all[#all + 1] = e end
    end
    GF.total = #all
    return all
end

function GF.Apply()
    for i = #shown, 1, -1 do shown[i] = nil end
    for id in pairs(hits) do hits[id] = nil end
    local lvl = Num(_G.UnitLevel and _G.UnitLevel("player"))
    for _, e in ipairs(all) do
        local ok = GF.Match(e, nil, lvl)
        hits[e.id] = ok
        if ok then shown[#shown + 1] = e end
    end
    GF.offset = math.max(0, math.min(GF.offset, #shown - GF.ROWS))
    GF.Draw()
    GF.DimAll()
end

function GF.Refresh()
    if not (GF.On() and GF.panel and GF.panel:IsShown()) then return end
    GF.Collect()
    GF.Apply()
end

-- Zeile des Spiels: nur die Deckkraft.
function GF.Dim(row)
    if type(row) ~= "table" or not row.SetAlpha then return end
    local id = Num(row.resultID)
    local faint = GF.On() and GF.Filtered() and id ~= nil and hits[id] == false
    row:SetAlpha(faint and 0.3 or 1)
end
function GF.DimAll()
    local f = _G.rawget(_G, "LFGBrowseFrame")
    local box = f and f.ScrollBox
    if type(box) == "table" and type(box.ForEachFrame) == "function" then pcall(box.ForEachFrame, box, GF.Dim) end
end

--------------------------------------------------
-- Feld
--------------------------------------------------

local function ClassRGB(class)
    local c = _G.RAID_CLASS_COLORS and class and _G.RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
    return C.textBright[1], C.textBright[2], C.textBright[3]
end

function GF.Tooltip(row)
    local e, gt = row._e, _G.GameTooltip
    if not e or not gt then return end
    gt:SetOwner(row, "ANCHOR_RIGHT")
    gt:SetText(e.solo and (e.name or "Ein Spieler") or ("Gruppe von " .. (e.name or "?") .. " – " .. e.n .. " Spieler"), 1, 1, 1)
    for i, m in ipairs(e.members) do
        if i > 10 then gt:AddLine("… und " .. (#e.members - 10) .. " weitere", C.textMuted[1], C.textMuted[2], C.textMuted[3]) break end
        local r, g, b = ClassRGB(m.class)
        local right = (m.level and ("Stufe " .. m.level) or "Stufe ?") .. (m.role and ROLE_TEXT[m.role] and ("  ·  " .. ROLE_TEXT[m.role]) or "")
        gt:AddDoubleLine((m.name or "?") .. (m.lead and not e.solo and " (Leitung)" or ""), right, r, g, b, C.textNormal[1], C.textNormal[2], C.textNormal[3])
    end
    if #e.members < e.n then gt:AddLine((e.n - #e.members) .. " Spieler nennt das Spiel nicht", C.textMuted[1], C.textMuted[2], C.textMuted[3]) end
    gt:AddLine(GF.RoleText(e), C.textBright[1], C.textBright[2], C.textBright[3], true)
    if e.comment then gt:AddLine("„" .. e.comment .. "“", C.textNormal[1], C.textNormal[2], C.textNormal[3], true) end
    for i = 1, math.min(#e.acts, 8) do gt:AddLine(e.acts[i], C.textMuted[1], C.textMuted[2], C.textMuted[3]) end
    if #e.acts > 8 then gt:AddLine("… und " .. (#e.acts - 8) .. " weitere Ziele", C.textMuted[1], C.textMuted[2], C.textMuted[3]) end
    gt:AddLine("Klick: anflüstern. Einladen und Anfragen über die Knöpfe des Spiels.", C.textFaint[1], C.textFaint[2], C.textFaint[3], true)
    gt:Show()
end

function GF.Whisper(name)
    if type(name) ~= "string" then return false end
    local MS = WeintCodex.UIMessenger
    if MS and MS.Active and MS.Active() and MS.WhisperTo then return MS.WhisperTo({ name = name, target = name }) end
    local open = (_G.ChatFrameUtil and _G.ChatFrameUtil.OpenChat) or _G.ChatFrame_OpenChat
    if not open then return false end
    return K.ChatTouch("Gruppensuche: anflüstern", open, "/w " .. name .. " ") and true or false
end

local function Small(parent, w, onClick, tip)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, 22)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints(b)
    b.text = K.NewText(b, 11, "OVERLAY")
    b.text:SetPoint("LEFT", b, "LEFT", 4, 0)
    b.text:SetPoint("RIGHT", b, "RIGHT", -4, 0)
    b.text:SetWordWrap(false)
    b:SetScript("OnClick", function() onClick() GF.offset = 0 GF.Apply() end)
    b:SetScript("OnEnter", function(self)
        local gt = _G.GameTooltip
        if not gt then return end
        gt:SetOwner(self, "ANCHOR_TOP")
        gt:SetText(tip, 1, 1, 1, 1, true)
        gt:Show()
    end)
    b:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    -- Gewaehlt traegt Gold: das Fenster daneben ist eines des Spiels.
    b.Mark = function(self, text, on)
        local s = C.surface3
        local G = WeintCodex.GameColors.frameAccent
        if on then self.bg:SetColorTexture(G[1], G[2], G[3], 0.28) else self.bg:SetColorTexture(s[1], s[2], s[3], 1) end
        local t = on and C.textBright or C.textNormal
        self.text:SetTextColor(t[1], t[2], t[3], 1)
        self.text:SetText(text)
    end
    return b
end

local function Cycle(list, now)
    for i, v in ipairs(list) do if v[1] == now then return (list[i + 1] or list[1])[1] end end
    return list[1][1]
end
local function Label(list, now)
    for _, v in ipairs(list) do if v[1] == now then return v[2] end end
    return "?"
end

function GF.Build()
    if GF.panel then return GF.panel end
    local host = _G.rawget(_G, "LFGBrowseFrame")
    if not host then return nil end
    local p = CreateFrame("Frame", "WeintCodexGroupFinder", host)
    p:SetWidth(GF.W)
    p:SetPoint("TOPLEFT", host, "TOPRIGHT", 6, 0)
    p:SetHeight(-GF.LIST_Y + GF.ROWS * GF.ROW_H + 26)
    p.kachel = K.Kachel(p, { shadow = 4 })
    if p.EnableMouse then p:EnableMouse(true) end
    p.head = K.NewText(p, 13, "OVERLAY")
    p.head:SetPoint("TOPLEFT", p, "TOPLEFT", 10, -9)
    p.head:SetText("Gruppen filtern")
    p.count = K.NewText(p, 11, "OVERLAY")
    p.count:SetPoint("TOPRIGHT", p, "TOPRIGHT", -10, -10)
    p.count:SetJustifyH("RIGHT")

    local f = GF.filter
    p.kind = Small(p, 88, function() f.kind = Cycle(KINDS, f.kind) end, "Gruppen, einzelne Spieler oder beides.")
    p.kind:SetPoint("TOPLEFT", p, "TOPLEFT", 10, -32)
    p.role = Small(p, 92, function() f.role = Cycle(ROLES, f.role) end, "Gruppen, denen diese Rolle noch fehlt – und einzelne Spieler, die sie anbieten.")
    p.role:SetPoint("LEFT", p.kind, "RIGHT", 4, 0)
    p.reset = Small(p, 92, function()
        f.kind, f.role, f.level, f.known, f.text = "all", "any", false, false, ""
        p.edit:SetText("")
    end, "Alle Filter aus.")
    p.reset:SetPoint("LEFT", p.role, "RIGHT", 4, 0)
    p.level = Small(p, 138, function() f.level = not f.level end, "Nur, wenn Leiter oder Spieler höchstens " .. GF.LEVELS .. " Stufen von dir entfernt sind.")
    p.level:SetPoint("TOPLEFT", p.kind, "BOTTOMLEFT", 0, -4)
    p.known = Small(p, 138, function() f.known = not f.known end, "Nur Einträge mit jemandem aus deiner Gilde oder Freundesliste.")
    p.known:SetPoint("LEFT", p.level, "RIGHT", 4, 0)

    local eb = CreateFrame("EditBox", nil, p)
    eb:SetHeight(24)
    eb:SetPoint("TOPLEFT", p.level, "BOTTOMLEFT", 0, -4)
    eb:SetPoint("RIGHT", p, "RIGHT", -10, 0)
    eb:SetAutoFocus(false)
    K.SetFont(eb, 12)
    if eb.SetTextInsets then eb:SetTextInsets(8, 8, 0, 0) end
    local bg = eb:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(eb)
    bg:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1)
    local hint = K.NewText(eb, 12, "OVERLAY")
    hint:SetPoint("LEFT", eb, "LEFT", 8, 0)
    hint:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3], 1)
    hint:SetText("Suchen: Ziel, Name, Klasse, Kommentar")
    eb:SetScript("OnTextChanged", function(self)
        local t = self:GetText() or ""
        hint:SetShown(t == "")
        if f.text == t then return end
        f.text = t
        GF.offset = 0
        GF.Apply()
    end)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    p.edit = eb

    p.rows = {}
    for i = 1, GF.ROWS do
        local r = CreateFrame("Button", nil, p)
        r:SetPoint("TOPLEFT", p, "TOPLEFT", 6, GF.LIST_Y - (i - 1) * GF.ROW_H)
        r:SetPoint("RIGHT", p, "RIGHT", -6, 0)
        r:SetHeight(GF.ROW_H - 2)
        r.bg = r:CreateTexture(nil, "BACKGROUND")
        r.bg:SetAllPoints(r)
        r.bg:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.03 or 0.06)
        local hl = r:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints(r)
        hl:SetColorTexture(1, 1, 1, 0.06)
        r.right = K.NewText(r, 11, "OVERLAY")
        r.right:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -4)
        r.right:SetJustifyH("RIGHT")
        r.name = K.NewText(r, 12, "OVERLAY")
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -4)
        r.name:SetPoint("RIGHT", r, "RIGHT", -84, 0)
        r.name:SetJustifyH("LEFT")
        r.name:SetWordWrap(false)
        r.sub = K.NewText(r, 11, "OVERLAY")
        r.sub:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 6, 4)
        r.sub:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        r.sub:SetJustifyH("LEFT")
        r.sub:SetWordWrap(false)
        r.sub:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3], 1)
        r:SetScript("OnEnter", GF.Tooltip)
        r:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
        r:SetScript("OnClick", function(self) if self._e then GF.Whisper(self._e.name) end end)
        p.rows[i] = r
    end
    if p.EnableMouseWheel then
        p:EnableMouseWheel(true)
        p:SetScript("OnMouseWheel", function(_, d)
            GF.offset = math.max(0, math.min(GF.offset - d * 3, #shown - GF.ROWS))
            GF.Draw()
        end)
    end
    p.note = K.NewText(p, 11, "OVERLAY")
    p.note:SetPoint("TOPLEFT", p, "TOPLEFT", 12, GF.LIST_Y - 10)
    p.note:SetPoint("RIGHT", p, "RIGHT", -12, 0)
    p.note:SetJustifyH("LEFT")
    p.note:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3], 1)
    p.more = K.NewText(p, 11, "OVERLAY")
    p.more:SetPoint("BOTTOM", p, "BOTTOM", 0, 7)
    p.more:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3], 1)
    p:Hide()
    GF.panel = p
    return p
end

function GF.Draw()
    local p = GF.panel
    if not p then return end
    local f = GF.filter
    p.kind:Mark(Label(KINDS, f.kind), f.kind ~= "all")
    p.role:Mark(Label(ROLES, f.role), f.role ~= "any")
    p.level:Mark("Etwa meine Stufe", f.level)
    p.known:Mark("Gilde und Freunde", f.known)
    p.reset:Mark("Zurücksetzen", false)
    p.count:SetText(GF.total > 0 and (#shown .. " von " .. GF.total) or "")
    for i, r in ipairs(p.rows) do
        local e = shown[GF.offset + i]
        r._e = e or false
        if e then
            r.name:SetText((e.name or "Name nicht bekannt") .. (e.n > 1 and (" +" .. (e.n - 1)) or ""))
            r.name:SetTextColor(ClassRGB(e.lead and e.lead.class))
            local lvl = e.lead and e.lead.level
            r.right:SetText(lvl and ("Stufe " .. lvl) or "Stufe ?")
            r.sub:SetText(GF.RoleText(e) .. (e.acts[1] and ("  ·  " .. e.acts[1] .. (#e.acts > 1 and (" +" .. (#e.acts - 1)) or "")) or ""))
            r:Show()
        else
            r:Hide()
        end
    end
    if #shown > 0 then
        p.note:SetText("")
    elseif GF.Locked() then
        p.note:SetText("Während eines Bosskampfs gibt das Spiel die Liste nicht heraus.")
    elseif GF.total == 0 then
        p.note:SetText("Wähle links ein Ziel und suche – hier steht dann, wer was braucht.")
    else
        p.note:SetText("Keiner der " .. GF.total .. " Einträge passt zu deinen Filtern.")
    end
    local rest = #shown - GF.offset - GF.ROWS
    p.more:SetText(rest > 0 and ("noch " .. rest .. " – Mausrad") or "")
end

--------------------------------------------------
-- Anschluss ans Fenster des Spiels
--------------------------------------------------

function GF.Show()
    if not GF.On() then if GF.panel then GF.panel:Hide() end return false end
    local p = GF.Build()
    if not p then return false end
    p:Show()
    GF.Refresh()
    return true
end

function GF.Hook()
    local host = _G.rawget(_G, "LFGBrowseFrame")
    if GF.hooked or type(host) ~= "table" or not host.HookScript then return false end
    GF.hooked = true
    host:HookScript("OnShow", GF.Show)
    if _G.hooksecurefunc and _G.rawget(_G, "LFGBrowseSearchEntry_Update") then
        pcall(_G.hooksecurefunc, "LFGBrowseSearchEntry_Update", GF.Dim)
    end
    if host:IsShown() then GF.Show() end
    return true
end

local ev = CreateFrame("Frame")
GF.ev = ev
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "LFG_LIST_SEARCH_RESULTS_RECEIVED", "LFG_LIST_SEARCH_RESULT_UPDATED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
local due = false
ev:SetScript("OnEvent", WeintCodex.Measured("Gruppensuche", function(_, event)
    if event == "ADDON_LOADED" or event == "PLAYER_LOGIN" then
        if not GF.hooked then GF.Hook() end
        return
    end
    if not (GF.panel and GF.panel:IsShown()) then return end
    if event == "LFG_LIST_SEARCH_RESULTS_RECEIVED" then GF.offset = 0 end
    -- Aenderungen kommen in Schueben: einmal je halbe Sekunde lesen.
    if due then return end
    due = true
    local function Go() due = false GF.Refresh() end
    local t = _G.C_Timer
    if type(t) == "table" and type(t.After) == "function" then t.After(event == "LFG_LIST_SEARCH_RESULTS_RECEIVED" and 0 or 0.5, Go) else Go() end
end))

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(GF.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    for _, p in ipairs(mod.pages) do
        if p.key == "verweise" then
            local base = p.build
            p.build = function(B)
                base(B)
                B:Section("Gruppensuche", "Rechts neben „Gruppen durchsuchen“: Filter nach fehlender Rolle, Stufe, Gilde und Freunden, dazu eine kurze Liste, wer in welcher Gruppe ist. Gesucht wird weiter mit dem Spiel.")
                B:Row({ type = "toggle", label = "Filter neben der Gruppensuche", key = "groupFinder" }, { type = "empty" })
            end
        end
    end
end
K.Listen(function(kind, module, key)
    if kind == "setting" and module == KEY and (key == "groupFinder" or key == "*") then
        local host = _G.rawget(_G, "LFGBrowseFrame")
        if host and host:IsShown() then GF.Show() end
        GF.DimAll()
    end
end)

-- /wcui speicher: interne Tabellen dieser Datei.
WeintCodex.Hold("ui/groupfinder.lua", function() return { all = all, shown = shown, hits = hits } end)
