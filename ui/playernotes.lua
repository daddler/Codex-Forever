--------------------------------------------------
-- WeintCodex :: Komfort - Notizen zu Spielern (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): sich merken, mit wem man gern spielt und mit wem
-- nicht. Rechtsklick auf einen Spieler -> "WeintCodex-Notiz": Merkmale und
-- ein eigener Satz. Im Tooltip steht beides; tritt jemand mit "Meiden" der
-- Gruppe bei, kommt eine Zeile im Chat (nur fuer dich).
--
-- NUR FUER DICH: gespeichert in SavedData.playerNotes auf diesem Konto,
-- nichts wird gesendet, geteilt oder verglichen. Ob jemand ein guter
-- Mitspieler ist, sagt der Spieler - WeintCodex traegt nie selbst etwas ein.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIPlayerNotes = {}

local PN = WeintCodex.UIPlayerNotes
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

PN.DEFAULTS = { playerNotes = false, playerNotesWarn = true, playerNotesTip = true }
PN.TAGS = {
    { "tank",     "Guter Tank" },
    { "heal",     "Guter Heiler" },
    { "dps",      "Guter Schaden" },
    { "friendly", "Freundlich" },
    { "avoid",    "Meiden" },
}
PN.MAX = 120
PN.LIST = 6

local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, "playerNotes") and (k == nil or K.Get(KEY, k)) and true or false end
local function Str(v) v = K.Plain(v) return type(v) == "string" and v ~= "" and v or nil end
local function Say(t) print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. t) end

--------------------------------------------------
-- Bestand: ["Name-Realm"] = { t = { tank = true }, note = "...", at = Zeit }
--------------------------------------------------
function PN.Store(create)
    local sd = WeintCodex.SavedData
    if type(sd) ~= "table" then return nil end
    if type(sd.playerNotes) ~= "table" and create then sd.playerNotes = {} end
    return type(sd.playerNotes) == "table" and sd.playerNotes or nil
end
-- "Name" oder "Name-Realm" -> "Name-Realm" (ohne Realm: der eigene).
function PN.Key(name, realm)
    name, realm = Str(name), Str(realm)
    if not name then return nil end
    if not realm and name:find("-", 1, true) then name, realm = name:match("^(.-)%-(.+)$") end
    realm = realm or Str(WeintCodex.RealmName and WeintCodex.RealmName())
    if not (name and realm) then return nil end
    return name .. "-" .. realm:gsub("[%s%-]", "")
end
function PN.Get(key)
    local s = key and PN.Store(false)
    return s and s[key] or nil
end
local function Clean(key)
    local s = PN.Store(false)
    local e = s and s[key]
    if e and not (e.note and e.note ~= "") and _G.next(e.t or {}) == nil then s[key] = nil end
end
function PN.Toggle(key, tag)
    local s = key and PN.Store(true)
    if not s then return nil end
    local e = s[key] or { t = {} }
    s[key] = e
    e.t[tag] = not e.t[tag] and true or nil
    e.at = _G.time and _G.time() or 0
    local on = e.t[tag] and true or false
    Clean(key)
    return on
end
function PN.SetNote(key, text)
    local s = key and PN.Store(true)
    if not s then return false end
    text = type(text) == "string" and text:gsub("|", ""):gsub("^%s+", ""):gsub("%s+$", "") or ""
    local e = s[key] or { t = {} }
    s[key] = e
    e.note = text ~= "" and WeintCodex.Truncate(text, PN.MAX) or nil
    e.at = _G.time and _G.time() or 0
    Clean(key)
    return true
end
function PN.Remove(key)
    local s = PN.Store(false)
    if s then s[key] = nil end
end
-- "Guter Tank, Freundlich – kommt immer pünktlich" oder nil
function PN.Text(e)
    if type(e) ~= "table" then return nil end
    local parts = {}
    for _, t in ipairs(PN.TAGS) do if e.t and e.t[t[1]] then parts[#parts + 1] = t[2] end end
    local text = table.concat(parts, ", ")
    if e.note then text = text .. (text ~= "" and " – " or "") .. e.note end
    return text ~= "" and text or nil
end

--------------------------------------------------
-- Rechtsklickmenue
--------------------------------------------------
function PN.FillMenu(root, data)
    if not Opt() or type(root) ~= "table" or type(root.CreateButton) ~= "function" then return false end
    local MS = WeintCodex.UIMessenger
    local who = MS and MS.MenuTarget and MS.MenuTarget(data)
    if not who or who.bn then return false end
    local key = PN.Key(who.target)
    if not key then return false end
    local sub = root:CreateButton("WeintCodex-Notiz")
    if type(sub) ~= "table" or type(sub.CreateCheckbox) ~= "function" then return false end
    for _, t in ipairs(PN.TAGS) do
        sub:CreateCheckbox(t[2],
            function() local e = PN.Get(key) return e and e.t and e.t[t[1]] and true or false end,
            function() PN.Toggle(key, t[1]) end)
    end
    sub:CreateButton("Notiz schreiben …", function() PN.Edit(key) end)
    return true
end
local menuDone
function PN.HookMenu()
    if menuDone then return end
    local menu, MS = _G.Menu, WeintCodex.UIMessenger
    if not (type(menu) == "table" and type(menu.ModifyMenu) == "function" and MS and MS.MENU_TAGS) then return end
    menuDone = true
    for _, tag in ipairs(MS.MENU_TAGS) do
        pcall(menu.ModifyMenu, tag, function(_, root, data) pcall(PN.FillMenu, root, data) end)
    end
end

--------------------------------------------------
-- Kleines Fenster fuer den Satz
--------------------------------------------------
local win
local function Build()
    if win then return win end
    win = CreateFrame("Frame", "WeintCodexPlayerNote", UIParent)
    win:SetSize(360, 112)
    win:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    win:SetFrameStrata("DIALOG")
    win:EnableMouse(true)
    K.Kachel(win, { shadow = 4 })
    win.head = K.NewText(win, 13, "OVERLAY")
    win.head:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -12)
    win.head:SetTextColor(unpack(C.textBright))
    local bg = win:CreateTexture(nil, "ARTWORK")
    bg:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -36)
    bg:SetPoint("TOPRIGHT", win, "TOPRIGHT", -12, -36)
    bg:SetHeight(28)
    local s = C.surface2
    bg:SetColorTexture(s[1], s[2], s[3], 1)
    local eb = CreateFrame("EditBox", nil, win)
    eb:SetAllPoints(bg)
    eb:SetAutoFocus(false)
    eb:SetMaxLetters(PN.MAX)
    eb:SetFont(WeintCodex.Fonts.sans, 12, "")
    eb:SetTextInsets(8, 8, 0, 0)
    eb:SetTextColor(unpack(C.textBright))
    win.box = eb
    local function Save() PN.SetNote(win.key, eb:GetText() or "") win:Hide() end
    eb:SetScript("OnEnterPressed", Save)
    eb:SetScript("OnEscapePressed", function() win:Hide() end)
    win.save = WeintCodex.CreateButton(win, { text = "Speichern", kind = "primary", height = 24, size = 11, onClick = Save })
    win.save:SetWidth(110)
    win.save:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 12, 10)
    win.close = WeintCodex.CreateButton(win, { text = "Abbrechen", kind = "secondary", height = 24, size = 11,
        onClick = function() win:Hide() end })
    win.close:SetWidth(110)
    win.close:SetPoint("LEFT", win.save, "RIGHT", 8, 0)
    win:Hide()
    PN.win = win
    return win
end
function PN.Edit(key)
    if not key then return end
    Build()
    win.key = key
    win.head:SetText("Notiz zu " .. key)
    local e = PN.Get(key)
    win.box:SetText(e and e.note or "")
    win:Show()
    win.box:SetFocus()
end

--------------------------------------------------
-- Tooltip
--------------------------------------------------
function PN.OnUnit(tt)
    if not Opt("playerNotesTip") or tt ~= _G.GameTooltip then return end
    if not (tt.GetUnit and _G.UnitIsPlayer and _G.UnitName) then return end
    local ok, _, unit = pcall(tt.GetUnit, tt)
    unit = ok and Str(unit)
    if not unit or not K.Bool(_G.UnitIsPlayer(unit), false) then return end
    local ok2, name, realm = pcall(_G.UnitName, unit)
    local e = ok2 and PN.Get(PN.Key(name, realm))
    local text = PN.Text(e)
    if not text then return end
    local c = e.t and e.t.avoid and (C.warningBright or C.gold) or C.textNormal
    tt:AddLine("Notiz: " .. text, c[1], c[2], c[3], true)
end

--------------------------------------------------
-- Warnung beim Beitritt
--------------------------------------------------
local present = {}
PN.present = present
function PN.CheckGroup()
    local now = {}
    if Opt() then
        local raid = K.Bool(_G.IsInRaid and _G.IsInRaid(), false)
        for i = 1, raid and 40 or 4 do
            local u = (raid and "raid" or "party") .. i
            if K.Bool(_G.UnitExists and _G.UnitExists(u), false) then
                local ok, name, realm = pcall(_G.UnitName, u)
                local key = ok and PN.Key(name, realm)
                if key then now[key] = true end
            end
        end
    end
    local warned
    for key in pairs(now) do
        if not present[key] then
            local e = PN.Get(key)
            if e and e.t and e.t.avoid and Opt("playerNotesWarn") then
                Say(key .. " ist in deiner Gruppe – deine Notiz: " .. PN.Text(e) .. ". (Das siehst nur du.)")
                warned = key
            end
        end
    end
    wipe(present)
    for key in pairs(now) do present[key] = true end
    return warned
end

--------------------------------------------------
-- Start und Seite
--------------------------------------------------
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", K.Measured("Notizen zu Spielern", function() PN.CheckGroup() end))
local tipDone
function PN.Apply()
    local on = Opt()
    for _, e in ipairs({ "GROUP_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD" }) do pcall(on and ev.RegisterEvent or ev.UnregisterEvent, ev, e) end
    if not on then wipe(present) return end
    PN.HookMenu()
    if not tipDone then
        local tdp, t = _G.TooltipDataProcessor, _G.Enum and _G.Enum.TooltipDataType
        if tdp and tdp.AddTooltipPostCall and t and t.Unit then
            tipDone = pcall(tdp.AddTooltipPostCall, t.Unit, K.Measured("Notizen zu Spielern", PN.OnUnit))
        end
    end
    PN.CheckGroup()
end

function PN.List()
    local out = {}
    for key, e in pairs(PN.Store(false) or {}) do
        local text = PN.Text(e)
        if text then out[#out + 1] = { key = key, text = text, at = e.at or 0 } end
    end
    table.sort(out, function(a, b) if a.at ~= b.at then return a.at > b.at end return a.key < b.key end)
    return out
end

local function off() return not K.Get(KEY, "playerNotes") end
local function Rebuild() local O = WeintCodex.UIOptions if O and O.Rebuild then O.Rebuild() end end
local function Page(B)
    B:Section("Notizen zu Spielern", "Rechtsklick auf einen Spieler → „WeintCodex-Notiz“. Nur du siehst sie; gesendet wird nichts.")
    B:Row({ type = "toggle", label = "Notizen führen", key = "playerNotes", feature = true },
          { type = "toggle", label = "Im Tooltip zeigen", key = "playerNotesTip", disabled = off })
    B:Row({ type = "toggle", label = "Warnen, wenn „Meiden“ beitritt", key = "playerNotesWarn", disabled = off,
            description = "Eine Zeile in deinem Chat, sobald ein so markierter Spieler in deine Gruppe kommt." },
          { type = "empty" })
    local list = PN.List()
    if #list == 0 then
        B:Note("Noch keine Notiz.")
        return
    end
    B:Section("Zuletzt geändert")
    for i = 1, math.min(#list, PN.LIST) do
        local e = list[i]
        B:Row({ type = "button", label = WeintCodex.Truncate(e.key .. ": " .. e.text, 60), text = "Bearbeiten", onClick = function() PN.Edit(e.key) end },
              { type = "button", label = " ", text = "Entfernen", onClick = function() PN.Remove(e.key) Rebuild() end })
    end
    if #list > PN.LIST then B:Note("Und " .. (#list - PN.LIST) .. " weitere – sie stehen im Tooltip und im Rechtsklickmenü der Spieler.") end
end
PN.BuildPage = Page

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(PN.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    mod.pages[#mod.pages + 1] = { key = "notizen", label = "Notizen zu Spielern", build = Page }
end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or PN.DEFAULTS[sub] ~= nil))) then PN.Apply() end
end)
