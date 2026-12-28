--------------------------------------------------
-- WeintCodex :: Komfort - Hinfuehrende Quest nicht verlieren (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12). Manche Quests fuehren nur zu einer anderen hin
-- ("Sprich mit ..."). Nimmt man die zweite direkt an, verschwindet die
-- erste - samt Erfahrung. Andere Addons warnen DANACH und bieten an, die
-- Quest abzubrechen; WeintCodex sagt es, solange das Fenster des Questgebers
-- noch offen ist, und laesst sie dann auch nicht automatisch annehmen.
--
-- Welche Quest welche schliesst: data/questdb.lua, Feld 19 ("weg, wenn eine
-- dieser Quests erledigt oder im Log ist"), dazu Feld 23 der Zielquest nicht
-- (das sperrt andersherum). Ob du die hinfuehrende noch annehmen kannst,
-- entscheidet QH.Offer - unbekannt heisst: kein Hinweis.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIQuestLead = {}

local QL = WeintCodex.UIQuestLead
local K  = WeintCodex.UIKit
local C  = WeintCodex.Colors
local KEY = "comfort"

QL.DEFAULTS = { questLead = false }
QL.LOW = false      -- graue Quests nicht erwaehnen

function QL.On() return K.IsActive(KEY) and K.Get(KEY, "questLead") and true or false end

-- [Quest] = { hinfuehrende Quests } - einmal aus dem Bestand gebaut.
local leads
function QL.Leads(id)
    if not leads then
        leads = {}
        local QH = WeintCodex.UIQuestHelper
        for q, raw in pairs((WeintCodex.QuestDBData or {}).q or {}) do
            local rec = QH and QH.Parse(raw)
            for _, n in ipairs(rec and rec[19] or {}) do
                leads[n] = leads[n] or {}
                table.insert(leads[n], q)
            end
        end
        for _, l in pairs(leads) do table.sort(l) end
    end
    return leads[id]
end

-- Welche Quests, die du noch annehmen koenntest, gingen verloren?
function QL.Lost(id)
    local out = {}
    local QH = WeintCodex.UIQuestHelper
    local list = QH and QL.Leads(id)
    if not list then return out end
    QH.ReadLog()
    local me = QH.Me()
    for _, q in ipairs(list) do
        local rec = QH.Quest(q)
        if rec and QH.Offer(q, rec, me) == "avail" then
            local e = { id = q, name = rec[1] }
            local npc = rec[6] and rec[6][1]
            local n = npc and (WeintCodex.QuestDBData.n or {})[npc]
            if n then
                e.who = QH.Name(n)
                local m, x, y = tostring(n):match("\t(%d+):([%d%.]+),([%d%.]+)")
                if m then e.map, e.x, e.y = tonumber(m), tonumber(x), tonumber(y) end
            end
            out[#out + 1] = e
        end
    end
    return out
end

local function ZoneName(map)
    local cm = _G.C_Map
    if not (map and cm and cm.GetMapInfo) then return nil end
    local ok, info = pcall(cm.GetMapInfo, map)
    local n = ok and type(info) == "table" and K.Plain(info.name) or nil
    return type(n) == "string" and n ~= "" and n or nil
end

local win
local function Build()
    if win then return win end
    win = CreateFrame("Frame", "WeintCodexQuestLead", UIParent)
    win:SetSize(380, 132)
    win:SetPoint("TOP", UIParent, "TOP", 0, -150)
    win:SetFrameStrata("DIALOG")
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win.kachel = K.Kachel(win, { shadow = 4 })
    win.head = K.NewText(win, 13, "OVERLAY")
    win.head:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -10)
    win.head:SetPoint("RIGHT", win, "RIGHT", -12, 0)
    win.head:SetJustifyH("LEFT")
    win.head:SetTextColor(unpack(C.warningBright or C.textBright))
    win.body = K.NewText(win, 11, "OVERLAY")
    win.body:SetPoint("TOPLEFT", win.head, "BOTTOMLEFT", 0, -6)
    win.body:SetPoint("RIGHT", win, "RIGHT", -12, 0)
    win.body:SetJustifyH("LEFT")
    win.body:SetJustifyV("TOP")
    win.way = WeintCodex.CreateButton(win, { text = "Questpfeil dorthin", kind = "primary", height = 24, size = 11,
        onClick = function()
            local e, QA = win.first, WeintCodex.UIQuestArrow
            if e and e.map and QA and QA.SetCustom then
                QA.SetCustom({ map = e.map, x = e.x, y = e.y, title = e.name, sub = e.who })
            end
            win:Hide()
        end })
    win.way:SetWidth(150)
    win.way:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -10, 10)
    win.ok = WeintCodex.CreateButton(win, { text = "Schließen", kind = "secondary", height = 24, size = 11,
        onClick = function() win:Hide() end })
    win.ok:SetWidth(100)
    win.ok:SetPoint("RIGHT", win.way, "LEFT", -8, 0)
    win:Hide()
    if type(_G.UISpecialFrames) == "table" then table.insert(_G.UISpecialFrames, "WeintCodexQuestLead") end
    QL.win = win
    return win
end

function QL.Line(e)
    local where = ZoneName(e.map)
    local tail = {}
    if e.who then tail[#tail + 1] = e.who end
    if where then tail[#tail + 1] = where end
    return "„" .. e.name .. "“" .. (#tail > 0 and (" – " .. table.concat(tail, ", ")) or "")
end

-- Beim Angebot einer Quest. true: es gab etwas zu sagen (dann nimmt
-- ui/everyday.lua nicht automatisch an).
QL.lastLost = nil
function QL.OnDetail(id)
    QL.lastLost = nil
    if not QL.On() or type(id) ~= "number" then return false end
    local lost = QL.Lost(id)
    if #lost == 0 then if win then win:Hide() end return false end
    QL.lastLost = id
    local w = Build()
    w.head:SetText(#lost == 1 and "Vorher gibt es noch eine Quest" or "Vorher gibt es noch Quests")
    local lines = {}
    for i = 1, math.min(#lost, 3) do lines[i] = QL.Line(lost[i]) end
    if #lost > 3 then lines[#lines + 1] = "und " .. (#lost - 3) .. " weitere" end
    w.body:SetText(table.concat(lines, "\n") .. "\nNimmst du die Quest hier gleich an, "
        .. (#lost == 1 and "kannst du diese nicht mehr machen." or "kannst du diese nicht mehr machen."))
    w.first = lost[1]
    w.way:SetShown(lost[1].map ~= nil)
    w:SetHeight(92 + (#lines + 1) * 14)
    w:Show()
    return true
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "QUEST_FINISHED", "QUEST_ACCEPTED" }) do pcall(ev.RegisterEvent, ev, e) end
ev:SetScript("OnEvent", function() if win and win:IsShown() then win:Hide() end end)

local mod = K.Module(KEY)
if mod then
    for k, v in pairs(QL.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
end
WeintCodex.Hold("ui/questlead.lua", function() return { leads = leads or {} } end)
