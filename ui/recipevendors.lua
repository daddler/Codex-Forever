--------------------------------------------------
-- WeintCodex :: Karte - Haendler mit Rezepten, die dir fehlen (1.1.39.0)
--------------------------------------------------
-- Wunsch (Update_28_12): auf der Weltkarte sehen, wo es ein Rezept gibt, das
-- du noch nicht kannst - und im Vorbeigehen daran erinnert werden.
--
-- "Fehlt" heisst: das Berufsfenster dieses Berufs war mit diesem Charakter
-- schon offen und das Rezept stand nicht darin (PRO.Learned == false). War
-- es nie offen, weiss WeintCodex nichts und zeigt nichts - die Seite sagt es.
-- Haendler, Lage und Preis: PRO.Vendors (von Spielern gesammelt), nur die der
-- eigenen Fraktion. Eigene Symbole auf der Flaeche der Karte wie die
-- Instanzeingaenge (ui/mapentrances.lua), nie in die Karte des Spiels
-- geschrieben. Ab Werk aus.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIRecipeVendors = {}

local RV = WeintCodex.UIRecipeVendors
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local KEY = "comfort"

RV.DEFAULTS = { mapRecipes = false, recipeNear = true, recipeLearnable = false }
RV.PIN = 20
RV.TICK = 0.2
RV.NEAR = 0.03          -- Anteil der Karte
RV.NEAR_TICK = 5
RV.MAX_LINES = 8

local function Opt(k) return K.IsActive(KEY) and K.Get(KEY, "mapRecipes") and (k == nil or K.Get(KEY, k)) and true or false end
local function Num(v) v = K.Plain(v) return type(v) == "number" and v or nil end

--------------------------------------------------
-- Bestand: je Karte die Haendler und ihre fehlenden Rezepte
--------------------------------------------------
local byMap, unseen
function RV.Forget() byMap = nil end
function RV.Build()
    if byMap then return byMap end
    byMap, unseen = {}, {}
    local PRO = WeintCodex.Professions
    if not PRO then return byMap end
    local at = {}
    for key, s in pairs((PRO.Skills())) do
        if not PRO.ScannedAt(key) then unseen[#unseen + 1] = PRO.ProfName(key) end
        for _, r in ipairs(PRO.ScannedAt(key) and PRO.Recipes(key) or {}) do
            local can = not r.learn or not s.rank or r.learn <= s.rank
            if not r.trainer and PRO.Learned(r) == false and (can or not K.Get(KEY, "recipeLearnable")) then
                for _, v in ipairs(PRO.Vendors(r)) do
                    local map, x, y = tonumber(v[2]), tonumber(v[3]), tonumber(v[4])
                    if map and x and y then
                        local id = map .. ":" .. tostring(v[1])
                        local e = at[id]
                        if not e then
                            e = { map = map, x = x / 100, y = y / 100, name = v[1], recipes = {}, seen = {} }
                            at[id] = e
                            byMap[map] = byMap[map] or {}
                            byMap[map][#byMap[map] + 1] = e
                        end
                        if not e.seen[r.spell] then
                            e.seen[r.spell] = true
                            e.recipes[#e.recipes + 1] = { r = r, can = can, price = Num(v[6] or v.price) }
                        end
                    end
                end
            end
        end
    end
    for _, list in pairs(byMap) do
        for _, e in ipairs(list) do
            table.sort(e.recipes, function(a, b)
                if a.can ~= b.can then return a.can end
                return (a.r.learn or 0) < (b.r.learn or 0)
            end)
        end
    end
    return byMap
end
function RV.Unseen() RV.Build() return unseen end
function RV.ForMap(map) return RV.Build()[map] or {} end
function RV.Learnable(e)
    local n = 0
    for _, x in ipairs(e.recipes) do if x.can then n = n + 1 end end
    return n
end

--------------------------------------------------
-- Symbole
--------------------------------------------------
local pins = {}
RV.pins = pins
local function Tooltip(self)
    local gt, e = _G.GameTooltip, self.vendor
    if not (gt and e) then return end
    local PRO = WeintCodex.Professions
    gt:SetOwner(self, "ANCHOR_RIGHT")
    gt:SetText(e.name, C.textBright[1], C.textBright[2], C.textBright[3])
    gt:AddLine("Rezepte, die dir fehlen:", C.textMuted[1], C.textMuted[2], C.textMuted[3])
    for i = 1, math.min(RV.MAX_LINES, #e.recipes) do
        local x = e.recipes[i]
        local c = x.can and C.textNormal or C.textFaint
        local right = x.price and x.price > 0 and PRO.Money(x.price) or ""
        if not x.can then right = "ab " .. x.r.learn end
        gt:AddDoubleLine(PRO.RecipeName(x.r), right, c[1], c[2], c[3], c[1], c[2], c[3])
    end
    if #e.recipes > RV.MAX_LINES then gt:AddLine("und " .. (#e.recipes - RV.MAX_LINES) .. " weitere", C.textMuted[1], C.textMuted[2], C.textMuted[3]) end
    gt:AddLine("Klick: Pfeil dorthin · Von Spielern gesammelt.", C.textMuted[1], C.textMuted[2], C.textMuted[3], true)
    gt:Show()
end
function RV.Guide(e)
    local QA = WeintCodex.UIQuestArrow
    if not (e and QA and QA.SetCustom) then return false end
    QA.SetCustom({ map = e.map, x = e.x, y = e.y, title = "Rezepte bei " .. e.name })
    return true
end
local function NewPin(canvas)
    local p = CreateFrame("Button", nil, canvas)
    p:SetSize(RV.PIN, RV.PIN)
    p:EnableMouse(true)
    local icon = p:CreateTexture(nil, "ARTWORK", nil, 3)
    icon:SetTexture("Interface\\AddOns\\WeintCodex\\media\\mapicons\\trade")
    icon:SetAllPoints(p)
    p.icon = icon
    p.count = K.NewText(p, 10, "OVERLAY")
    p.count:SetPoint("TOP", p, "BOTTOM", 0, 1)
    p:SetScript("OnEnter", Tooltip)
    p:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    p:SetScript("OnClick", function(self) RV.Guide(self.vendor) end)
    p:Hide()
    return p
end
local function HideAll(from) for i = from or 1, #pins do pins[i]:Hide() end end
function RV.Place()
    local QM, ME, wm = WeintCodex.QuestMap, WeintCodex.UIMapEntrances, _G.WorldMapFrame
    if not (Opt() and QM and ME and type(wm) == "table" and wm.IsShown and wm:IsShown()) then HideAll() return 0 end
    local map, canvas = QM.CurrentMap and QM.CurrentMap(), QM.Canvas and QM.Canvas()
    if not (map and canvas) then HideAll() return 0 end
    local w, h = Num(canvas:GetWidth()), Num(canvas:GetHeight())
    if not (w and h) or w <= 1 or h <= 1 then return 0 end
    local s, cs, ms = 1, Num(canvas:GetEffectiveScale()), Num(wm:GetEffectiveScale())
    if cs and ms and cs > 0 and ms > 0 then s = cs / ms end
    local list, lvl = RV.ForMap(map), ME.BaseLevel(canvas) + 8
    for i, e in ipairs(list) do
        local p = pins[i]
        if not p then p = NewPin(canvas) pins[i] = p end
        if p:GetParent() ~= canvas then p:SetParent(canvas) end
        p.vendor = e
        local n = RV.Learnable(e)
        p.count:SetText(tostring(#e.recipes))
        p:SetAlpha(n > 0 and 1 or 0.55)
        p:SetScale(1 / s)
        p:SetFrameLevel(lvl)
        p:ClearAllPoints()
        p:SetPoint("CENTER", canvas, "TOPLEFT", w * e.x * s, -h * e.y * s)
        p:Show()
    end
    HideAll(#list + 1)
    return #list
end

--------------------------------------------------
-- In der Naehe: je Haendler einmal pro Sitzung
--------------------------------------------------
local told = {}
RV.told = told
function RV.Near()
    if not Opt("recipeNear") or K.InCombat() then return nil end
    local cm = _G.C_Map
    if not (cm and cm.GetBestMapForUnit and cm.GetPlayerMapPosition) then return nil end
    local ok, map = pcall(cm.GetBestMapForUnit, "player")
    map = ok and Num(map)
    local list = map and RV.ForMap(map) or {}
    if #list == 0 then return nil end
    local ok2, pos = pcall(cm.GetPlayerMapPosition, map, "player")
    local x, y = ok2 and type(pos) == "table" and Num(pos.x), ok2 and type(pos) == "table" and Num(pos.y)
    if not (x and y) then return nil end
    for _, e in ipairs(list) do
        local n = RV.Learnable(e)
        local id = e.map .. e.name
        if n > 0 and not told[id] and math.abs(e.x - x) <= RV.NEAR and math.abs(e.y - y) <= RV.NEAR then
            told[id] = true
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " In der Nähe: " .. e.name .. " verkauft "
                .. (n == 1 and ("ein Rezept, das dir fehlt (" .. WeintCodex.Professions.RecipeName(e.recipes[1].r) .. ").")
                    or (n .. " Rezepte, die dir fehlen.")))
            return e
        end
    end
end

--------------------------------------------------
-- Start und Seite
--------------------------------------------------
local driver, near
local function EnsureDriver()
    local wm = _G.WorldMapFrame
    if driver or type(wm) ~= "table" then return end
    driver = CreateFrame("Frame", nil, wm)
    local acc = 0
    driver:SetScript("OnUpdate", K.Measured("Karte: Rezepthändler", function(_, el)
        acc = acc + (el or 0)
        if acc < RV.TICK then return end
        acc = 0
        RV.Place()
    end))
    driver:SetScript("OnHide", function() HideAll() end)
end
local ev = CreateFrame("Frame")
ev:SetScript("OnEvent", K.Measured("Karte: Rezepthändler", function(_, event)
    if event ~= "ADDON_LOADED" then RV.Forget() end
    if Opt() then EnsureDriver() end
end))
function RV.Apply()
    local on = Opt()
    RV.Forget()
    for _, e in ipairs({ "ADDON_LOADED", "NEW_RECIPE_LEARNED", "SKILL_LINES_CHANGED", "TRADE_SKILL_CLOSE" }) do
        pcall(on and ev.RegisterEvent or ev.UnregisterEvent, ev, e)
    end
    if near and not Opt("recipeNear") then near:Cancel() near = nil end
    if not on then HideAll() if driver then driver:Hide() end return end
    EnsureDriver()
    if driver then driver:Show() end
    if not near and Opt("recipeNear") and _G.C_Timer and _G.C_Timer.NewTicker then
        near = _G.C_Timer.NewTicker(RV.NEAR_TICK, K.Measured("Karte: Rezepthändler", function() RV.Near() end))
    end
    RV.Place()
end
local function off() return not K.Get(KEY, "mapRecipes") end
local function Build(B)
    B:Section("Händler mit fehlenden Rezepten", "Ein Symbol auf der Weltkarte bei jedem Händler, der ein Rezept für deine Berufe verkauft, das du noch nicht kannst.")
    B:Row({ type = "toggle", label = "Auf der Weltkarte zeigen", key = "mapRecipes", feature = true,
            description = "Die Zahl darunter: wie viele Rezepte dir dort fehlen. Blass: keins davon kannst du schon lernen. Klick: Pfeil dorthin." },
          { type = "toggle", label = "Nur, was du schon lernen kannst", key = "recipeLearnable", disabled = off })
    B:Row({ type = "toggle", label = "In der Nähe Bescheid sagen", key = "recipeNear", disabled = off,
            description = "Eine Zeile im Chat, wenn du an so einem Händler vorbeikommst – je Händler einmal pro Sitzung." },
          { type = "empty" })
    local missing = not off() and RV.Unseen() or {}
    if #missing > 0 then
        B:Note("Noch nichts bekannt über: " .. table.concat(missing, ", ") .. ". Öffne das Berufsfenster einmal, dann weiß WeintCodex, was dir fehlt.")
    else
        B:Note("Händler und Preise sind von Spielern gesammelt.")
    end
end
RV.BuildPage = Build
local mod = K.Module(KEY)
if mod then
    for k, v in pairs(RV.DEFAULTS) do if mod.defaults[k] == nil then mod.defaults[k] = v end end
    mod.pages[#mod.pages + 1] = { key = "rezepthaendler", label = "Rezepthändler", build = Build }
end
K.Listen(function(kind, key, sub)
    if key == KEY and (kind == "active" or (kind == "setting" and (sub == "*" or RV.DEFAULTS[sub] ~= nil))) then RV.Apply() end
end)
WeintCodex.Hold("ui/recipevendors.lua", function() return { byMap = byMap, pins = pins, told = told } end)
