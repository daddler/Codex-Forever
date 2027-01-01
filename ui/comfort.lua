--------------------------------------------------
-- WeintCodex :: Komfort - kleine Helfer
--------------------------------------------------
-- Ein Bestand kleiner Funktionen nach dem Vorbild der "Quality of Life"-
-- Seite von EllesmereUI - ohne die, die auf Forever nichts zu tun haetten
-- (Schluesselsteine, Aufwertungsrechner, sprechende Koepfe).
--
-- Jede ist EINZELN abschaltbar und von Haus aus AUS: ein Addon, das nach
-- dem Einspielen ungefragt Gegenstaende verkauft, ist eines, dem man
-- danach nicht mehr traut. Keine haengt am Hauptschalter der Oberflaeche.
--
-- Jede Funktion registriert ihre Ereignisse nur, solange sie an ist. Ein
-- ausgeschalteter Helfer kostet damit nichts ausser seinem Eintrag in der
-- Liste.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIComfort = {}

local QoL = WeintCodex.UIComfort
local K   = WeintCodex.UIKit
local C   = WeintCodex.Colors
local KEY = "comfort"

local defaults = {
    errorCatch = true,          -- 6.50.0.0: Fehler zum Kopieren (ui/errors.lua)
    autoRepair     = false,
    repairGuild    = false,  -- 1.0.7.22: ab Werk aus (Wunsch)
    sellJunk       = false,
    restock        = false,     -- 1.0.14.4: Vorraete beim Haendler auffuellen (Liste je Charakter)
    fastLoot       = false,
    deleteFill     = false,
    skipCinematics = false,
    hideErrorsInCombat = false,
    combatAlert    = false,
    selfText       = false,     -- 1.0.5.69: Schaden/Heilung an dir schwebend (ui/selftext.lua)
    fps            = false,
    durability     = false,
    durabilityThreshold = 20,
    mapCoords      = false,
    -- 1.0.8.0: Knopf "Codex: …" an Fenstern des Spiels (ui/codexlinks.lua).
    -- Ab Werk an - kein Element auf dem Bildschirm, nur am offenen Fenster.
    codexLinks     = true,
}

local function Say(text)
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. text)
end

local function On(key)
    return K.IsActive(KEY) and K.Get(KEY, key) and true or false
end

local function Money(copper)
    if _G.GetCoinTextureString then return _G.GetCoinTextureString(copper) end
    if _G.GetMoneyString then return _G.GetMoneyString(copper) end
    return tostring(copper) .. " Kupfer"
end

--------------------------------------------------
-- Haendler: reparieren und Schrott verkaufen
--------------------------------------------------

local function Repair()
    if not (_G.CanMerchantRepair and _G.CanMerchantRepair()) then return end
    if not _G.GetRepairAllCost then return end
    local cost, can = _G.GetRepairAllCost()
    if not can or type(cost) ~= "number" or cost <= 0 then return end

    local guild = false
    if K.Get(KEY, "repairGuild") and _G.CanGuildBankRepair and _G.CanGuildBankRepair() then
        local limit = _G.GetGuildBankWithdrawMoney and _G.GetGuildBankWithdrawMoney()
        guild = (limit == -1) or (type(limit) == "number" and limit >= cost)
    end
    if not guild and _G.GetMoney and _G.GetMoney() < cost then
        Say("Nicht genug Gold für die Reparatur (" .. Money(cost) .. ").")
        return
    end
    _G.RepairAllItems(guild)
    Say("Repariert für " .. Money(cost) .. (guild and " aus der Gildenbank." or "."))
end

local function SellJunk()
    local cc = _G.C_Container
    if not (cc and cc.GetContainerNumSlots and cc.GetContainerItemInfo and cc.UseContainerItem) then
        if _G.C_MerchantFrame and _G.C_MerchantFrame.SellAllJunkItems then
            _G.C_MerchantFrame.SellAllJunkItems()
        end
        return
    end
    local poor = (_G.Enum and _G.Enum.ItemQuality and _G.Enum.ItemQuality.Poor) or 0
    local total, count = 0, 0
    for bag = 0, (_G.NUM_BAG_SLOTS or 4) do
        for slot = 1, (cc.GetContainerNumSlots(bag) or 0) do
            local info = cc.GetContainerItemInfo(bag, slot)
            -- 1.1.39.0: Behaltenes nie, als Schrott Markiertes auf Wunsch mit.
            local BM = WeintCodex.UIBagMarks
            local rule = info and BM and BM.SellRule(K.Plain(info.itemID))
            local sell = info and (rule == true or (rule == nil and info.quality == poor))
            if sell and not info.hasNoValue and not info.isLocked then
                local price = 0
                if info.hyperlink and _G.GetItemInfo then
                    price = select(11, _G.GetItemInfo(info.hyperlink)) or 0
                end
                total = total + price * (info.stackCount or 1)
                count = count + 1
                cc.UseContainerItem(bag, slot)
            end
        end
    end
    if count > 0 then
        Say(count .. (count == 1 and " Gegenstand verkauft" or " Gegenstände verkauft")
            .. (total > 0 and (" für " .. Money(total)) or "") .. ".")
    end
end

--------------------------------------------------
-- 1.0.14.4: Vorraete auffuellen (Wunsch nach Update_02_12, Verhalten wie
-- „Restock“ in Naowh Forever, eigener Code). Je Charakter eine Liste
-- { id, Menge }; beim Haendler wird bis zur Menge in den Taschen nachgekauft -
-- nur fuer Gold (keine Waehrung, kein Tausch), nie mehr als das Gold reicht,
-- nie mehr als QoL.RESTOCK_MAX Kaeufe je Gegenstand und Besuch.
--------------------------------------------------

QoL.RESTOCK_MAX = 20

function QoL.RestockList()
    local st = K.CharState and K.CharState()
    if not st then return nil end
    if type(st.restock) ~= "table" then st.restock = {} end
    return st.restock
end

-- Gegenstand aus Link, Nummer oder Name (Name nur, wenn der Client ihn kennt).
function QoL.ResolveItem(text)
    text = tostring(text or ""):match("^%s*(.-)%s*$")
    if text == "" then return nil end
    local id = tonumber(text:match("item:(%d+)") or text:match("^(%d+)$"))
    if not id and _G.C_Item and _G.C_Item.GetItemInfoInstant then
        local ok, v = pcall(_G.C_Item.GetItemInfoInstant, text)
        if ok then id = tonumber(K.Plain(v)) end
    end
    if not id and _G.GetItemInfoInstant then
        local ok, v = pcall(_G.GetItemInfoInstant, text)
        if ok then id = tonumber(K.Plain(v)) end
    end
    return id
end

function QoL.AddRestock(text, amount)
    local list = QoL.RestockList()
    if not list then return false, "Charakter noch nicht bekannt." end
    local id = QoL.ResolveItem(text)
    if not id then return false, "Gegenstand nicht gefunden – nimm die Nummer (der Name klappt nur, wenn der Gegenstand schon einmal geladen war)." end
    local n = math.floor(tonumber(amount) or 0)
    if n < 1 then return false, "Menge fehlt." end
    for _, e in ipairs(list) do
        if e[1] == id then e[2] = n return true end
    end
    list[#list + 1] = { id, n }
    return true
end

function QoL.RemoveRestock(id)
    local list = QoL.RestockList() or {}
    for i = #list, 1, -1 do if list[i][1] == id then table.remove(list, i) end end
end

local function BagCount(id)
    local f = (_G.C_Item and _G.C_Item.GetItemCount) or _G.GetItemCount
    if not f then return nil end
    local ok, n = pcall(f, id, false)
    n = ok and K.Plain(n) or nil
    return type(n) == "number" and n or nil
end

-- Kaeufe ausrechnen: { { index, Kaeufe, Stueck, Preis } }. Getrennt vom
-- Kaufen, damit der Prueflauf es ohne Client sieht.
function QoL.RestockPlan()
    local list = QoL.RestockList()
    if not (list and #list > 0 and _G.GetMerchantNumItems and _G.GetMerchantItemInfo) then return {} end
    local where = {}
    for i = 1, (K.Plain(_G.GetMerchantNumItems()) or 0) do
        local id = _G.GetMerchantItemID and K.Plain(_G.GetMerchantItemID(i))
        if not id and _G.GetMerchantItemLink then
            local l = K.Plain(_G.GetMerchantItemLink(i))
            id = type(l) == "string" and tonumber(l:match("item:(%d+)")) or nil
        end
        if type(id) == "number" then where[id] = i end
    end
    local money = _G.GetMoney and K.Plain(_G.GetMoney()) or 0
    local plan = {}
    for _, e in ipairs(list) do
        local i = where[e[1]]
        local have = BagCount(e[1])
        if i and have and have < e[2] then
            local _, _, price, lot, avail, purchasable, _, ext = _G.GetMerchantItemInfo(i)
            price, lot, avail = K.Plain(price), K.Plain(lot), K.Plain(avail)
            lot = (type(lot) == "number" and lot > 0) and lot or 1
            if K.Plain(purchasable) ~= false and not K.Plain(ext) and type(price) == "number" and price > 0 then
                local buys = math.min(math.ceil((e[2] - have) / lot), QoL.RESTOCK_MAX)
                if type(avail) == "number" and avail >= 0 then buys = math.min(buys, avail) end
                buys = math.min(buys, math.floor(money / price))
                if buys > 0 then
                    money = money - buys * price
                    plan[#plan + 1] = { i, buys, buys * lot, buys * price, e[1] }
                end
            end
        end
    end
    return plan
end

local function Restock()
    local total, parts = 0, {}
    for _, p in ipairs(QoL.RestockPlan()) do
        for _ = 1, p[2] do _G.BuyMerchantItem(p[1]) end
        total = total + p[4]
        local name = _G.GetMerchantItemInfo and K.Plain(_G.GetMerchantItemInfo(p[1]))
        parts[#parts + 1] = p[3] .. "× " .. (type(name) == "string" and name or ("#" .. p[5]))
    end
    if #parts > 0 then Say("Aufgefüllt: " .. table.concat(parts, ", ") .. " für " .. Money(total) .. ".") end
end

--------------------------------------------------
-- Pluendern, Loeschen, Filmsequenzen
--------------------------------------------------

local function FastLoot()
    if not (_G.GetNumLootItems and _G.LootSlot) then return end
    local auto = _G.GetCVarBool and _G.GetCVarBool("autoLootDefault")
    local toggle = _G.IsModifiedClick and _G.IsModifiedClick("AUTOLOOTTOGGLE")
    if auto == toggle then return end   -- Spieler will gerade NICHT automatisch
    for i = _G.GetNumLootItems(), 1, -1 do _G.LootSlot(i) end
end

-- 1.0.8.14 (Wunsch: "wenn man Questgegenstaende loescht, muss wirklich
-- noch eine Nachfrage kommen"): bis 1.0.8.13 schrieb "Loeschbestaetigung
-- ausfuellen" das Wort auch bei Questgegenstaenden vor (DELETE_GOOD_QUEST_ITEM)
-- - dann war es ein einziger Klick. Questgegenstaende bleiben jetzt immer
-- bei der vollen Nachfrage des Spiels; vorgeschrieben wird nur noch bei
-- gewoehnlichen guten Gegenstaenden.
QoL.FILL_DELETE = { DELETE_GOOD_ITEM = true }
function QoL.FillDelete()
    local word = _G.DELETE_ITEM_CONFIRM_STRING
    if not word then return 0 end
    local n = 0
    for i = 1, (_G.STATICPOPUP_NUMDIALOGS or 4) do
        local p = _G["StaticPopup" .. i]
        if p and p:IsShown() and QoL.FILL_DELETE[p.which] then
            local box = p.editBox or p.EditBox or _G["StaticPopup" .. i .. "EditBox"]
            if box and box.SetText then box:SetText(word) n = n + 1 end
        end
    end
    return n
end
local FillDelete = QoL.FillDelete

-- 6.26.20.0 (Beta-Test: "beim neuen Charakter wird das Anfangsvideo
-- geskipt - ueberhaupt nicht gut"): das Anfangsvideo eines neuen
-- Charakters laeuft auf Stufe 1 - dort wird nie uebersprungen. Kennt der
-- Client die Stufe nicht: auch nicht (lieber ein Video zu viel).
function QoL.SkipAllowed()
    local lvl = _G.UnitLevel and K.Plain(_G.UnitLevel("player"))
    return type(lvl) == "number" and lvl > 1
end

local function SkipCinematic(event)
    if not QoL.SkipAllowed() then return false end
    if event == "CINEMATIC_START" then
        if _G.CinematicFrame_CancelCinematic then
            pcall(_G.CinematicFrame_CancelCinematic)
        elseif _G.StopCinematic then
            pcall(_G.StopCinematic)
        end
    elseif event == "PLAY_MOVIE" then
        local mf = _G.MovieFrame
        if mf and mf.StopMovie then pcall(mf.StopMovie, mf) end
    end
end

--------------------------------------------------
-- Fehlermeldungen im Kampf
--------------------------------------------------
-- "Ziel ist ausser Reichweite" zehnmal je Kampf ist Laerm. Aus dem
-- Kampf heraus kommen die Meldungen wieder - sie sind ausserhalb oft die
-- einzige Erklaerung, warum etwas nicht geht.

local errorsMuted = false
local function MuteErrors(mute)
    local ef = _G.UIErrorsFrame
    if not ef then return end
    if mute and not errorsMuted then
        ef:UnregisterEvent("UI_ERROR_MESSAGE")
        errorsMuted = true
    elseif not mute and errorsMuted then
        ef:RegisterEvent("UI_ERROR_MESSAGE")
        errorsMuted = false
    end
end

--------------------------------------------------
-- Anzeigen: Kampfhinweis, Bildrate, Haltbarkeit
--------------------------------------------------

local alert, fpsFrame, durFrame

local function Text(frame, size)
    local fs = K.NewText(frame)
    fs:SetPoint("CENTER", frame, "CENTER", 0, 0)
    K.SetFont(fs, size)
    return fs
end

local function EnsureAlert()
    if alert then return alert end
    alert = CreateFrame("Frame", "WeintCodexCombatAlert", UIParent)
    alert:SetSize(220, 34)
    alert.text = Text(alert, 20)
    alert:Hide()
    alert:SetScript("OnUpdate", K.Measured("Komfort", function(self, el)
        if self._unlock then return end
        self._t = (self._t or 0) + (el or 0)
        if self._t > 1.2 then
            local a = 1 - (self._t - 1.2) / 0.4
            if a <= 0 then self:Hide() else self:SetAlpha(a) end
        end
    end))
    alert.WCShowForUnlock = function(self, on)
        self._unlock = on and true or nil
        if on then
            self.text:SetText("Kampfhinweis")
            self.text:SetTextColor(unpack(C.textBright))
            self:SetAlpha(1)
            self:Show()
        else
            self:Hide()
        end
    end
    K.RegisterMover(alert, "combatalert", "Kampfhinweis", K.Layout("combatalert"))
    return alert
end

local function ShowAlert(entering)
    local a = EnsureAlert()
    if a._unlock then return end
    K.SetFont(a.text, 20)
    -- Rot und Gruen tragen hier ihre feste Bedeutung aus der Palette:
    -- Gefahr beginnt, Gefahr vorbei.
    if entering then
        a.text:SetText("+ Kampf")
        a.text:SetTextColor(unpack(C.dangerBright))
    else
        a.text:SetText("− Kampf")
        a.text:SetTextColor(unpack(C.successBright))
    end
    a._t = 0
    a:SetAlpha(1)
    a:Show()
end

local function EnsureFps()
    if fpsFrame then return fpsFrame end
    fpsFrame = CreateFrame("Frame", "WeintCodexFps", UIParent)
    fpsFrame:SetSize(130, 18)
    fpsFrame.text = Text(fpsFrame, 11)
    fpsFrame:Hide()
    local acc = 1
    fpsFrame:SetScript("OnUpdate", K.Measured("Komfort", function(self, el)
        acc = acc + (el or 0)
        if acc < 1 then return end
        acc = 0
        local fps = _G.GetFramerate and _G.GetFramerate() or 0
        local home, world = 0, 0
        if _G.GetNetStats then home, world = select(3, _G.GetNetStats()) end
        local ms = math.max(home or 0, world or 0)
        local tone = (fps < 30 or ms > 250) and "warning" or "textNormal"
        self.text:SetText(WeintCodex.ColorText(tone,
            string.format("%d fps · %d ms", math.floor(fps + 0.5), ms)))
    end))
    fpsFrame.WCShowForUnlock = function(self, on)
        if on then self:Show() elseif not On("fps") then self:Hide() end
    end
    K.RegisterMover(fpsFrame, "fps", "Bildrate", K.Layout("fps"))
    return fpsFrame
end

local function EnsureDurability()
    if durFrame then return durFrame end
    durFrame = CreateFrame("Frame", "WeintCodexDurability", UIParent)
    durFrame:SetSize(220, 20)
    durFrame.text = Text(durFrame, 13)
    durFrame:Hide()
    durFrame.WCShowForUnlock = function(self, on)
        self._unlock = on and true or nil
        if on then
            self.text:SetText("Ausrüstung bei 18 %")
            self.text:SetTextColor(unpack(C.warningBright))
            self:Show()
        else
            QoL.UpdateDurability()
        end
    end
    K.RegisterMover(durFrame, "durability", "Haltbarkeit", K.Layout("durability"))
    return durFrame
end

-- Kleinste Haltbarkeit ueber alle Plaetze in Prozent - oder nil, wenn
-- der Client zu keinem Platz etwas sagt. nil ist NICHT 100 und nicht 0.
function QoL.LowestDurability()
    if not _G.GetInventoryItemDurability then return nil end
    local lowest
    for slot = 1, 19 do
        local cur, max = _G.GetInventoryItemDurability(slot)
        if type(cur) == "number" and type(max) == "number" and max > 0 then
            local p = cur / max * 100
            if not lowest or p < lowest then lowest = p end
        end
    end
    return lowest
end

local warnedBelow = false
function QoL.UpdateDurability()
    local f = durFrame
    if not f or f._unlock then return end
    if not On("durability") then f:Hide() return end
    local p = QoL.LowestDurability()
    local limit = K.Get(KEY, "durabilityThreshold") or 20
    if not p or p > limit then
        f:Hide()
        warnedBelow = false
        return
    end
    local tone = (p <= 5) and C.dangerBright or C.warningBright
    f.text:SetText(string.format("Ausrüstung bei %d %%", math.floor(p + 0.5)))
    f.text:SetTextColor(unpack(tone))
    f:Show()
    if not warnedBelow then
        warnedBelow = true
        Say(string.format("Deine Ausrüstung ist bei %d %% Haltbarkeit.", math.floor(p + 0.5)))
    end
end

--------------------------------------------------
-- Koordinaten auf der Weltkarte
--------------------------------------------------

local coords
local function FormatCoord(x, y)
    if type(x) ~= "number" or type(y) ~= "number" then return "–" end
    -- Dezimalkomma, getrennt durch einen Mittelpunkt: "45,2 · 67,8".
    return (string.format("%.1f · %.1f", x * 100, y * 100):gsub("%.(%d)", ",%1"))
end

-- 6.30.3.0 (Beta-Test mit Bild: "2x Koordinaten - lass die der Karte"):
-- zeigt die Karte schon eigene Koordinaten ("Spielercharakter: 35.6, 6.6",
-- vom Spiel oder einem anderen Addon), tritt unsere Zeile zurueck. Gesucht
-- wird beim Oeffnen der Karte, vier Ebenen tief, nur nach Schrift.
QoL.FOREIGN_COORDS = { "spielercharakter", "mauszeiger", "player:", "cursor:" }
function QoL.MapHasCoords(root)
    local found = false
    local function Look(f, depth)
        if found or type(f) ~= "table" or depth > 4 or f == coords then return end
        if f.GetRegions then
            for _, r in ipairs({ f:GetRegions() }) do
                if r.GetObjectType and r:GetObjectType() == "FontString" and r.GetText then
                    local t = K.Plain(r:GetText())
                    if type(t) == "string" then
                        t = t:lower()
                        for _, w in ipairs(QoL.FOREIGN_COORDS) do
                            if t:find(w, 1, true) then found = true return end
                        end
                    end
                end
            end
        end
        if f.GetChildren then
            for _, c in ipairs({ f:GetChildren() }) do Look(c, depth + 1) end
        end
    end
    Look(root, 0)
    return found
end

local function EnsureCoords()
    if coords then return coords end
    local wm = _G.WorldMapFrame
    if not wm then return nil end
    coords = CreateFrame("Frame", nil, wm)
    coords:SetSize(360, 18)
    coords:SetPoint("BOTTOM", wm.ScrollContainer or wm, "BOTTOM", 0, 6)
    coords:SetFrameStrata("HIGH")
    coords.text = K.NewText(coords)
    coords.text:SetPoint("CENTER", coords, "CENTER", 0, 0)
    local function Check() coords.foreign = QoL.MapHasCoords(wm) end
    -- Kind der Karte: zeigt sich mit ihr - kein Haken am Rahmen des Spiels.
    coords:SetScript("OnShow", function()
        Check()
        local t = _G.C_Timer
        if t and t.After then t.After(1, Check) end
    end)
    Check()
    local acc = 0
    coords:SetScript("OnUpdate", K.Measured("Komfort", function(self, el)
        acc = acc + (el or 0)
        if acc < 0.1 then return end
        acc = 0
        if not On("mapCoords") or self.foreign then self.text:SetText("") return end
        K.SetFont(self.text, 12)
        local mapID = wm.GetMapID and wm:GetMapID()
        -- Ohne Vektor je Abfrage (K.PlayerMapXY, 6.14.0.2).
        local px, py
        if mapID then px, py = K.PlayerMapXY(mapID) end
        local cx, cy
        local sc = wm.ScrollContainer
        if sc and sc.IsMouseOver and sc:IsMouseOver() and sc.GetNormalizedCursorPosition then
            cx, cy = sc:GetNormalizedCursorPosition()
            if type(cx) == "number" and (cx < 0 or cx > 1 or cy < 0 or cy > 1) then cx, cy = nil, nil end
        end
        self.text:SetText(WeintCodex.ColorText("textMuted", "Du ") .. FormatCoord(px, py)
            .. "     " .. WeintCodex.ColorText("textMuted", "Zeiger ") .. FormatCoord(cx, cy))
    end))
    return coords
end

--------------------------------------------------
-- Ereignisse
--------------------------------------------------
-- Je Funktion die Ereignisse, die sie braucht. Registriert wird nur,
-- was eine eingeschaltete Funktion verlangt.

local FEATURE_EVENTS = {
    autoRepair     = { "MERCHANT_SHOW" },
    sellJunk       = { "MERCHANT_SHOW" },
    restock        = { "MERCHANT_SHOW" },
    fastLoot       = { "LOOT_READY" },
    deleteFill     = { "DELETE_ITEM_CONFIRM" },
    skipCinematics = { "CINEMATIC_START", "PLAY_MOVIE" },
    hideErrorsInCombat = { "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" },
    combatAlert    = { "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" },
    durability     = { "UPDATE_INVENTORY_DURABILITY", "PLAYER_ENTERING_WORLD" },
}

local events = CreateFrame("Frame")

local function OnEvent(_, event)
    if event == "MERCHANT_SHOW" then
        if On("sellJunk") then SellJunk() end
        if On("autoRepair") then Repair() end
        if On("restock") then Restock() end
    elseif event == "LOOT_READY" then
        if On("fastLoot") then FastLoot() end
    elseif event == "DELETE_ITEM_CONFIRM" then
        if On("deleteFill") then
            -- Das Eingabefeld steht erst nach diesem Ereignis.
            if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0, FillDelete) else FillDelete() end
        end
    elseif event == "CINEMATIC_START" or event == "PLAY_MOVIE" then
        if On("skipCinematics") then SkipCinematic(event) end
    elseif event == "PLAYER_REGEN_DISABLED" then
        if On("hideErrorsInCombat") then MuteErrors(true) end
        if On("combatAlert") then ShowAlert(true) end
    elseif event == "PLAYER_REGEN_ENABLED" then
        MuteErrors(false)
        if On("combatAlert") then ShowAlert(false) end
    elseif event == "UPDATE_INVENTORY_DURABILITY" or event == "PLAYER_ENTERING_WORLD" then
        QoL.UpdateDurability()
    end
end

local function Apply()
    events:UnregisterAllEvents()
    local active = K.IsActive(KEY)
    if active then
        local want = {}
        for feature, list in pairs(FEATURE_EVENTS) do
            if K.Get(KEY, feature) then
                for _, e in ipairs(list) do want[e] = true end
            end
        end
        for e in pairs(want) do pcall(events.RegisterEvent, events, e) end
    end
    events:SetScript("OnEvent", K.Measured("Komfort", OnEvent))

    if not (active and K.Get(KEY, "hideErrorsInCombat")) then MuteErrors(false) end

    if active and K.Get(KEY, "combatAlert") then EnsureAlert() end
    if alert then K.SetMoverEnabled("combatalert", active and K.Get(KEY, "combatAlert")) end

    if active and K.Get(KEY, "fps") then
        EnsureFps():Show()
    elseif fpsFrame and not K.IsUnlocked() then
        fpsFrame:Hide()
    end
    if fpsFrame then K.SetMoverEnabled("fps", active and K.Get(KEY, "fps")) end

    if active and K.Get(KEY, "durability") then EnsureDurability() end
    if durFrame then
        K.SetMoverEnabled("durability", active and K.Get(KEY, "durability"))
        QoL.UpdateDurability()
    end

    if active and K.Get(KEY, "mapCoords") then EnsureCoords() end
    -- 1.1.28.0: Procs am Charakter (ui/procalert.lua) - Schalter und Groesse.
    local PA = WeintCodex.UIProcAlert
    if PA and PA.Update then PA.Update() end
end

--------------------------------------------------
-- Modul
--------------------------------------------------

local function Row2(a, b) return a, b or { type = "empty" } end

K.Register({
    key = KEY, group = "qol", order = 60,
    title = "Komfort",
    description = "Helfer für den Alltag, mit und ohne Oberfläche: reparieren, Schrott verkaufen, Hinweise, Klickzauber, Makros, Automark. Jeder einzeln schaltbar.",
    defaultEnabled = true,
    defaults = defaults,
    -- Verteilt wird ueber den Rueckruf "active" unten: K.Activate setzt
    -- _active erst NACH Enable, und Apply fragt genau danach.
    Enable = function() end,
    OnSetting = function() Apply() end,
    pages = {
        { key = "automatik", label = "Automatik", build = function(B)
            B:Section("Händler")
            B:Row({ type = "toggle", label = "Automatisch reparieren", key = "autoRepair" },
                  { type = "toggle", label = "Zuerst aus der Gildenbank", key = "repairGuild",
                    disabled = function() return not K.Get(KEY, "autoRepair") end })
            B:Row(Row2({ type = "toggle", label = "Graue Gegenstände verkaufen", key = "sellJunk",
                         description = "Nur Qualität „Schlecht“ (grau). Nichts, was einen Wert hat, den du übersehen könntest." }))
            B:Section("Vorräte auffüllen", "Je Charakter: was du immer dabeihaben willst. Beim Händler, der es verkauft, wird bis zur Menge nachgekauft – nur für Gold.")
            B:Row({ type = "toggle", label = "Vorräte auffüllen", key = "restock" }, { type = "empty" })
            B:Row({ type = "input", label = "Gegenstand (Name oder Nummer)",
                    get = function() return QoL.rsDraft or "" end, set = function(v) QoL.rsDraft = v end,
                    disabled = function() return not K.Get(KEY, "restock") end },
                  { type = "input", label = "Menge",
                    get = function() return QoL.rsAmount or "" end, set = function(v) QoL.rsAmount = v end,
                    disabled = function() return not K.Get(KEY, "restock") end })
            B:Row({ type = "button", label = " ", text = "Hinzufügen",
                    disabled = function() return not K.Get(KEY, "restock") end,
                    onClick = function()
                        local ok, why = QoL.AddRestock(QoL.rsDraft, QoL.rsAmount)
                        if ok then QoL.rsDraft, QoL.rsAmount = "", "" if WeintCodex.UIOptions.Rebuild then WeintCodex.UIOptions.Rebuild() end
                        elseif why then Say(why) end
                    end }, { type = "empty" })
            local list = QoL.RestockList() or {}
            for i = 1, math.min(#list, 4) do
                local e = list[i]
                local nm = _G.GetItemInfo and K.Plain(_G.GetItemInfo(e[1]))
                B:Row({ type = "button", label = e[2] .. "× " .. (type(nm) == "string" and nm or ("Gegenstand " .. e[1])),
                        text = "Entfernen",
                        onClick = function() QoL.RemoveRestock(e[1]) if WeintCodex.UIOptions.Rebuild then WeintCodex.UIOptions.Rebuild() end end },
                      { type = "empty" })
            end
            if #list > 4 then B:Note("Und " .. (#list - 4) .. " weitere – entferne einen, um sie zu sehen.") end
            B:Section("Beute und Taschen")
            B:Row({ type = "toggle", label = "Schneller plündern", key = "fastLoot",
                    description = "Nimmt alles sofort, wenn automatisches Plündern an ist." },
                  { type = "toggle", label = "Löschbestätigung ausfüllen", key = "deleteFill",
                    description = "Schreibt das Bestätigungswort vor. Klicken musst du selbst. Nie bei Questgegenständen – da fragt das Spiel immer ganz." })
            B:Section("Spiel")
            B:Row({ type = "toggle", label = "Filmsequenzen überspringen", key = "skipCinematics",
                    description = "Nie das Anfangsvideo eines neuen Charakters (Stufe 1)." },
                  { type = "toggle", label = "Fehlermeldungen im Kampf ausblenden", key = "hideErrorsInCombat", feature = true,
                    description = "„Außer Reichweite“ und Co. — außerhalb des Kampfes kommen sie wieder." })
        end },
        -- Design 12/2026 (Etappe 6): "Anzeigen" Zeile fuer Zeile in die
        -- Rubriken des Einstellungsfensters verteilt (ui/options.lua,
        -- O.PLACE). Gespeichert wird weiter beim Komfort - dieselben Schluessel.
        { key = "anzeigen", label = "Hinweise", build = function(B)
            B:Section("Hinweise")
            B:Row({ type = "toggle", label = "Kampfhinweis", key = "combatAlert",
                    description = "„+ Kampf“ und „− Kampf“ kurz in der Bildschirmmitte." },
                  { type = "toggle", label = "Bildrate und Latenz", key = "fps" })
            B:Row(Row2({ type = "toggle", label = "Schaden und Heilung an dir als schwebende Zahl", key = "selfText",
                         description = "Was du abbekommst, steigt als Zahl auf: Schaden rot, Heilung grün, kritische Treffer größer. Den Platz verschiebst du im Gestaltungsmodus. Die Zahl am Einheitenrahmen schaltest du dort ab („Treffer und Heilung als Zahl“)." }))
            B:Row({ type = "toggle", label = "Haltbarkeitswarnung", key = "durability" },
                  { type = "slider", label = "Warnen ab", key = "durabilityThreshold", min = 5, max = 50, step = 5,
                    format = function(v) return string.format("%d %%", v) end,
                    disabled = function() return not K.Get(KEY, "durability") end })
            B:Section("Procs")
            B:Row({ type = "toggle", label = "Procs deiner Klasse am Charakter", key = "classProcs",
                    description = "Große Symbole über deiner Figur, solange ein Proc anliegt, der deine nächste Fähigkeit schneller, billiger oder stärker macht oder freischaltet – etwa der Proc, der den nächsten Schattenblitz sofort wirken lässt. Das Spiel füllt sie selbst, darum auch im Kampf. Ohne das Talent kommt der Proc nie, dann bleibt die Stelle leer." },
                  { type = "slider", label = "Größe", key = "classProcSize", min = 28, max = 80, step = 2,
                    format = function(v) return string.format("%d px", v) end,
                    disabled = function() return not K.Get(KEY, "classProcs") end })
            B:Note("Kampfhinweis, Bildrate, Haltbarkeitswarnung und Procs verschiebst du im Gestaltungsmodus.")
        end },
        { key = "wuerfe", label = "Würfe", build = function(B)
            B:Section("Würfe in der Gruppe")
            B:Row(Row2({ type = "toggle", label = "Würfe in der Gruppe zeigen", key = "rollWatch",
                         description = "In Dungeons ein kleines Fenster: wer auf welchen Gegenstand Bedarf, Gier oder Passen gewählt hat, mit Wurf und Gewinner – so siehst du, ob jemand ein Teil braucht, ohne zu fragen." }))
        end },
        { key = "stufenaufstieg", label = "Stufenaufstieg", build = function(B)
            B:Section("Stufenaufstieg")
            B:Row({ type = "toggle", label = "Neues beim Lehrer zeigen", key = "levelUpPopup",
                    description = "Nach dem Aufstieg ein Fenster mit den Zaubern, die du jetzt lernen kannst, und was sie kosten. Ihre Zahl steht am Symbol an der Minikarte." },
                  { type = "toggle", label = "Neuer Rang, alter in der Leiste", key = "rankCheck",
                    description = "Erinnert, wenn in der Leiste noch ein niedrigerer Rang liegt – mit „Ersetzen“ und „Verstanden – so lassen“ für alle, die bewusst sparen." })
            B:Row(Row2({ type = "toggle", label = "Nächste Talente im Talentfenster markieren", key = "talentMark",
                         description = "Folgst du einem eigenen Build aus dem Talentplaner („Beim Leveln folgen“), tragen seine nächsten fünf Punkte im Talentfenster des Spiels eine Nummer. Das erste ist umrandet und atmet, solange ein Punkt frei ist. Steht ein gelerntes Talent nicht im Plan, trägt es ein rotes Kreuz." }))
            B:Row({ type = "button", label = "Talentplaner", text = "Öffnen",
                    onClick = function() local TB = WeintCodex.UITalentBuilds if TB and TB.Open then TB.Open() end end })
        end },
        { key = "verweise", label = "Verweise & Seiten", build = function(B)
            B:Section("Codex an Fenstern des Spiels")
            B:Row(Row2({ type = "toggle", label = "Verweise zu Codex an Fenstern des Spiels", key = "codexLinks",
                         description = "Unter Berufen, Lehrer, Charakter, Zauberbuch, Talenten, Ruf, Bank, Taschen, Auktionshaus, Gruppensuche und Kompendium ein Knopf, der Codex oder den passenden Helfer genau dort öffnet – beim Beruf mit dem offenen Beruf, im Dungeon mit diesem Dungeon." }))
            B:Section("Kompendium")
            B:Row({ type = "toggle", label = "Fenster mit Boss-Tipp beim Anvisieren",
                    get = function() local BT = WeintCodex.UIBossTarget return BT and BT.Enabled() or false end,
                    set = function(v) local BT = WeintCodex.UIBossTarget if BT then BT.SetEnabled(v) end end,
                    description = "Ein kleines Fenster mit dem gesammelten Tipp, wenn du einen Boss als Ziel nimmst – für alle Bosse. Einzelne Bosse schaltest du im Kompendium auf ihrer Seite ab." },
                  { type = "toggle", label = "Einstimmungen verfolgen",
                    get = function() local OC = WeintCodex.UIOwnCooldowns return OC and OC.Get and OC.Get("attuneTracker") and true or false end,
                    set = function(v) local OC = WeintCodex.UIOwnCooldowns if OC and OC.Set then OC.Set("attuneTracker", v and true or false) end
                        local AT = WeintCodex.UIAttunements if AT and AT.Update then AT.Update() end end,
                    description = "Schlüssel und Einstimmungen: der nächste Schritt der Questkette – derselbe Schalter wie bei den Erinnerungen." })
        end },
        -- C2: die Schalter der Seite Inventar unter Taschen & Handel.
        { key = "inventar", label = "Inventar", build = function(B)
            -- Dieselben Werte wie auf der Seite Inventar.
            B:Section("Inventar")
            B:Row({ type = "toggle", label = "Bestand im Tooltip zeigen", key = "invTooltip",
                    description = "Wie viele deine Charaktere von einem Gegenstand haben – auch auf der Seite Inventar." },
                  { type = "toggle", label = "Charaktere anderer Realms", key = "invAllRealms" })
            B:Row({ type = "toggle", label = "Charaktere der anderen Fraktion", key = "invOtherFaction" }, { type = "empty" })
        end },
        { key = "fehler", label = "Fehler", build = function(B)
            B:Section("Fehler")
            B:Row({ type = "toggle", label = "Fehler zum Kopieren zeigen", key = "errorCatch",
                    description = "Geht in WeintCodex etwas schief, öffnet sich ein Fenster mit allem, was zum Beheben nötig ist – markiert, Strg+C, an den Entwickler." },
                  { type = "button", label = "Gespeicherte Fehler", text = "Alle zeigen (/wcui fehler)",
                    onClick = function() WeintCodex.UIErrors.ShowAll() end })
        end },
    },
})

-- Seiten aus Dateien, die frueher laden (6.9.0.0): Klickzauber (mit
-- Entfluchen) und Makro-Helfer gehen auch ohne Oberflaeche, also stehen sie
-- hier. Ihre Einstellungen bleiben, wo sie immer lagen (`store`) - nichts
-- Gespeichertes geht beim Umzug verloren.
do
    local m = K.Module(KEY)
    local CC, MH = WeintCodex.UIClickCast, WeintCodex.UIMacros
    if CC and CC.BuildPage then
        m.pages[#m.pages + 1] = { key = "klickzauber", label = "Klickzauber", store = "groupframes", build = CC.BuildPage }
    end
    local DP = WeintCodex.UIDispel
    if DP and DP.BuildPage then
        m.pages[#m.pages + 1] = { key = "entfluchen", label = "Entfluchen", store = "groupframes", build = DP.BuildPage }
    end
    if MH and MH.BuildPage then
        m.pages[#m.pages + 1] = { key = "makros", label = "Makros", store = "actionbars", build = MH.BuildPage }
    end
end

-- Reihenfolge der Seiten nach Thema (6.26.7.0; ui/options.lua O.SortPages).
-- Dieselben Themen wie im Willkommens-Assistenten (WL.GROUPS):
--   Alltag            Automatik, Anzeigen
--   Kampf und Gruppe  Raus da, Automark, Klickzauber, Makros
--   Welt und Karte    Karte, Sammeln, Seltene Gegner
--   Handel, Gespraeche Auktionshaus, Fluestern, Gespraeche
QoL.PAGE_ORDER = {
    automatik = 1, anzeigen = 2, wuerfe = 2.1, klicks = 2.15, notizen = 2.16, stufenaufstieg = 2.2, verweise = 2.3, inventar = 2.35, taschenhelfer = 2.36, fehler = 2.4,
    rausda = 10, wenigleben = 10.5, gruppencds = 10.6, automark = 11, klickzauber = 12, entfluchen = 12.5, makros = 13, automakros = 13.1, belegung = 13.2, helfer = 13.5,
    karte = 20, rezepthaendler = 20.2, questhilfe = 20.5, sammeln = 21, glitzern = 22, selten = 23,
    auktion = 30, fluestern = 31, chatfilter = 31.2, gespraeche = 32, aufraeumen = 2.45,
}
K.Module(KEY).pageOrder = QoL.PAGE_ORDER

-- Seit 1.0.19.0 (Design 12/2026, Etappe 6) verteilt das Einstellungsfenster
-- die Seiten auf seine Rubriken (ui/options.lua, O.PLACE); die Themen von
-- 6.103.0.0 bis 1.0.18.0 sind darin aufgegangen. Gespeichert wird weiter
-- alles beim Modul "comfort"; ein Schalter.

-- Nach dem Einschalten (K.Activate setzt _active erst nach Enable) die
-- Ereignisse einmal nach Lage verteilen.
K.Listen(function(kind, key)
    if kind == "active" and key == KEY then Apply() end
end)
