--------------------------------------------------
-- WeintCodex :: Oberflaeche - Chat
--------------------------------------------------
-- Die Chatfenster des Spiels im Stil von WeintCodex: eigene Schrift,
-- ruhiger dunkler Grund statt des Blizzard-Rahmens, flache Reiter, eine
-- Eingabezeile mit feinem Rand, die Knoepfe am Rand wahlweise weg.
--
-- WAS BEWUSST FEHLT: jedes Umschreiben von Nachrichten (kurze Kanal-
-- namen, anklickbare Links, Zeitstempel im Text). Dafuer muesste man
-- jede Nachricht per AddMessage abfangen und bearbeiten - und ab Client
-- 12.0 koennen Chatnachrichten in Kaempfen "secret" sein. Ein gsub auf
-- einer geheimen Zeichenkette ist ein Fehler, und ein Fehler in
-- AddMessage verschluckt die Nachricht. Zeitstempel bietet das Spiel
-- selbst an (Optionen -> Soziales).
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIChat = {}

local CH = WeintCodex.UIChat
local K  = WeintCodex.UIKit
local KEY = "chat"

-- Seit 6.3.0.0 (UI 2.0): der Chat ist EINE Kachel - Reiterzeile oben mit
-- feiner Linie, Text darunter, die Eingabezeile buendig angedockt. Die
-- Reiter bleiben sichtbar (das Spiel blendete sie aus, bis die Maus kam -
-- im Beta-Test "komisch, nicht clean"), die Knoepfe des Spiels stehen
-- klein rechts in der Reiterzeile statt in einer eigenen Spalte.
local defaults = {
    fontSize    = 13,
    -- 1.1.11.2 (Meldung einer Spielerin: "kann manchmal nicht alle Saetze
    -- lesen", sah aus wie ein Schimpfwortfilter): die Schriften der
    -- Oberflaeche haben keine kyrillischen und griechischen Buchstaben und
    -- keine Zeichen wie ♥ ★ ✓ ♪ (nachgezaehlt in media/fonts) - das Spiel
    -- laesst solche Zeichen dann einfach weg. Ab Werk liest der Chat darum
    -- in der Schrift des Spiels; "ui" ist die eigene Schrift wie bis 1.1.11.1.
    chatFont    = "game",
    bgAlpha     = 60,       -- Prozent
    buttons     = "tabrow", -- tabrow | column | hide | game: die Knoepfe des Spiels
    flatTabs    = true,
    tabsVisible = true,     -- Reiter nicht ausblenden, wenn die Maus weg ist
    editBoxSkin = true,
    editBoxTop  = false,
    -- Seit 6.3.0.7 (Beta-Test: "noch nicht gut, ElvUI-Style"): eine
    -- Infozeile unter dem Chat - Uhrzeit, Gold, freie Taschenplaetze,
    -- Haltbarkeit, Bildrate, Latenz. Beim Schreiben legt sich die
    -- Eingabezeile darueber (wie bei ElvUI).
    infoBar     = true,
    -- 6.34.0.0: wo die Infozeile steht und was sie zeigt
    infoPlace   = "chat",   -- chat | minimap | minimapTop
    infoBgAlpha = 60,       -- 1.0.5.10: eigener Hintergrund der Infozeile
    infoClock   = true,
    infoMoney   = true,
    infoBags    = true,
    infoDur     = true,
    infoFps     = true,
    infoMs      = true,
    infoCoords  = false,
    infoGuild   = false,
    -- Die Bildlaufleiste und der "nach unten"-Knopf am rechten Rand:
    -- halbdurchsichtige Striche, die im Beta-Test stoerten (6.3.0.8).
    -- Blaettern geht weiter mit dem Mausrad.
    hideScrollBar = true,
    -- Die Eingabezeile erst mit Enter (Beta-Test 6.3.2.0), siehe
    -- CH.UpdateEditState.
    editOnEnter = true,
    -- 1.0.7.12 (Wunsch einer Spielerin: "Rechtsklick auf den Chat, direkt in
    -- die Gilde schreiben"): Rechtsklick in ein Chatfenster oeffnet die
    -- Eingabe mit /g. Ohne Gilde passiert nichts.
    -- 1.1.18.0 ab Werk aus: oeffnet die Chatzeile des Spiels aus WeintCodex
    -- heraus - danach kann die Taste R im Kampf scheitern, bis zum Neuladen
    -- (s. ui/messenger.lua, OpenGameReply).
    rightGuild  = false,
    -- 1.1.53.0 (Wunsch: "die Uhrzeit immer sehen, wann was gepostet wurde"):
    -- hm | hms | game, siehe CH.ApplyStamps.
    stamps      = "hm",
}
local INFO_H = 22

local TAB_H = 24    -- Hoehe der Reiterzeile ueber dem Text
local PAD = 6       -- Rand der Kachel um den Text

local function Opt(k) return K.Get(KEY, k) end

local done = {}       -- [chatframe] = unsere Teile
local RaiseDock

local function name_of(f) return (f.GetName and f:GetName()) or "" end

-- Teile des Spiels, die unsichtbar bleiben sollen, auch wenn das Spiel
-- sie beim Ueberfahren wieder einblendet.
local keepHooked, keepGuard = {}, false
local function KeepHidden(r)
    if not keepHooked[r] and _G.hooksecurefunc then
        keepHooked[r] = true
        _G.hooksecurefunc(r, "SetAlpha", function(self)
            if keepGuard or not Opt("hideScrollBar") then return end
            keepGuard = true
            self:SetAlpha(0)
            keepGuard = false
        end)
    end
    keepGuard = true
    r:SetAlpha(0)
    keepGuard = false
end

local function Hide(r)
    if type(r) == "table" and r.SetAlpha then r:SetAlpha(0) end
end

-- Alle Texturen eines Rahmens, ausser den genannten. Die Namen der
-- Reiter-Teile wechseln zwischen den Clients; die Regionen selbst nicht.
local function HideTextures(frame, keep)
    if type(frame) ~= "table" or not frame.GetRegions then return end
    for _, r in ipairs({ frame:GetRegions() }) do
        if type(r) == "table" and r.GetObjectType and r:GetObjectType() == "Texture" and not keep[r] then
            r:SetAlpha(0)
        end
    end
end

local function SkinFrame(cf)
    if type(cf) ~= "table" or done[cf] then return done[cf] end
    local name = cf.GetName and cf:GetName()
    if not name then return nil end
    local d = {}

    -- Der eigene Grund liegt hinter dem Text; die Blizzard-Texturen des
    -- Fensterhintergrunds werden unsichtbar (nicht versteckt: das Spiel
    -- blendet sie beim Ueberfahren selbst wieder ein).
    -- Der Grund reicht ueber die Reiter: Reiter und Text sind eine Flaeche.
    -- Auf einem eigenen Rahmen UNTER Chat und Reitern: auf dem Chatrahmen
    -- selbst lag die Flaeche ueber den Reitern (die eine Stufe tiefer
    -- stehen) - im Beta-Test waren sie deshalb unsichtbar (6.3.0.7).
    d.back = CreateFrame("Frame", nil, cf)
    local host = d.back
    d.bg = host:CreateTexture(nil, "BACKGROUND", nil, -7)
    d.bg:SetPoint("TOPLEFT", cf, "TOPLEFT", -PAD, TAB_H + 4)
    d.bg:SetPoint("BOTTOMRIGHT", cf, "BOTTOMRIGHT", PAD, -PAD)
    -- Reiterzeile: etwas dunkler, darunter eine feine Linie.
    d.strip = host:CreateTexture(nil, "BACKGROUND", nil, -6)
    d.strip:SetPoint("TOPLEFT", d.bg, "TOPLEFT", 0, 0)
    d.strip:SetPoint("TOPRIGHT", d.bg, "TOPRIGHT", 0, 0)
    d.strip:SetHeight(TAB_H)
    d.hair = host:CreateTexture(nil, "BACKGROUND", nil, -5)
    d.hair:SetPoint("TOPLEFT", d.strip, "BOTTOMLEFT", 0, 0)
    d.hair:SetPoint("TOPRIGHT", d.strip, "BOTTOMRIGHT", 0, 0)
    d.hair:SetHeight(1)
    -- Rand um die ganze Kachel (an der Grundflaeche, nicht am Chatrahmen:
    -- sie reicht ueber die Reiter).
    d.edges = {}
    for i = 1, 4 do
        local t = host:CreateTexture(nil, "BORDER")
        t:SetColorTexture(0, 0, 0, 1)
        d.edges[i] = t
    end
    d.edges[1]:SetPoint("BOTTOMLEFT", d.bg, "TOPLEFT", -1, 0)
    d.edges[1]:SetPoint("BOTTOMRIGHT", d.bg, "TOPRIGHT", 1, 0)
    d.edges[1]:SetHeight(1)
    d.edges[2]:SetPoint("TOPLEFT", d.bg, "BOTTOMLEFT", -1, 0)
    d.edges[2]:SetPoint("TOPRIGHT", d.bg, "BOTTOMRIGHT", 1, 0)
    d.edges[2]:SetHeight(1)
    d.edges[3]:SetPoint("TOPRIGHT", d.bg, "TOPLEFT", 0, 0)
    d.edges[3]:SetPoint("BOTTOMRIGHT", d.bg, "BOTTOMLEFT", 0, 0)
    d.edges[3]:SetWidth(1)
    d.edges[4]:SetPoint("TOPLEFT", d.bg, "TOPRIGHT", 0, 0)
    d.edges[4]:SetPoint("BOTTOMLEFT", d.bg, "BOTTOMRIGHT", 0, 0)
    d.edges[4]:SetWidth(1)
    d.shadow = K.Glow(d.bg, { host = host, spread = 7, shadow = true })
    for _, suffix in ipairs({ "Background", "TopLeftTexture", "TopRightTexture", "BottomLeftTexture",
        "BottomRightTexture", "TopTexture", "BottomTexture", "LeftTexture", "RightTexture" }) do
        Hide(_G[name .. suffix])
    end

    d.tab = _G[name .. "Tab"]
    if type(d.tab) ~= "table" then d.tab = nil end
    if d.tab then
        -- Der aktive Reiter bekommt einen Strich darunter.
        d.line = d.tab:CreateTexture(nil, "OVERLAY")
        d.line:SetHeight(2)
        d.line:SetPoint("BOTTOMLEFT", d.tab, "BOTTOMLEFT", 6, 2)
        d.line:SetPoint("BOTTOMRIGHT", d.tab, "BOTTOMRIGHT", -6, 2)
        local a = K.Highlight()
        d.line:SetColorTexture(a[1], a[2], a[3], 1)
        d.line:Hide()
        -- 1.0.3.3: eigenes Aufleuchten bei neuen Nachrichten (s. CH.Alert).
        d.alert = d.tab:CreateTexture(nil, "ARTWORK")
        d.alert:SetPoint("TOPLEFT", d.tab, "TOPLEFT", 4, -4)
        d.alert:SetPoint("BOTTOMRIGHT", d.tab, "BOTTOMRIGHT", -4, 2)
        d.alert:SetColorTexture(a[1], a[2], a[3], 0.35)
        d.alert:Hide()
        if d.alert.CreateAnimationGroup then
            local ag = d.alert:CreateAnimationGroup()
            ag:SetLooping("BOUNCE")
            local fade = ag:CreateAnimation("Alpha")
            fade:SetFromAlpha(1)
            fade:SetToAlpha(0.15)
            fade:SetDuration(0.8)
            d.alertAnim = ag
        end
        for _, suffix in ipairs({ "Left", "Middle", "Right", "SelectedLeft", "SelectedMiddle",
            "SelectedRight", "HighlightLeft", "HighlightMiddle", "HighlightRight",
            "ActiveLeft", "ActiveMiddle", "ActiveRight" }) do
            d[suffix] = _G[name .. "Tab" .. suffix] or d.tab[suffix]
        end
    end

    d.edit = _G[name .. "EditBox"]
    if type(d.edit) ~= "table" then d.edit = nil end
    if d.edit then
        d.editParts = {}
        for _, suffix in ipairs({ "Left", "Mid", "Right", "FocusLeft", "FocusMid", "FocusRight" }) do
            d.editParts[#d.editParts + 1] = _G[name .. "EditBox" .. suffix] or d.edit[suffix]
        end
        d.editBg = d.edit:CreateTexture(nil, "BACKGROUND")
        d.editBg:SetAllPoints(d.edit)
        -- Der Rand haengt am Eingabefeld selbst: eine Textur kann keine
        -- Texturen anlegen (in 6.0.0.3 brach der Chat genau daran ab).
        d.editBorder = K.Border(d.edit, 1, 0, 0, 0, 1, "BORDER")
        d.editKeep = { [d.editBg] = true, [d.editBorder.top] = true, [d.editBorder.bottom] = true,
                       [d.editBorder.left] = true, [d.editBorder.right] = true }
    end

    d.buttonFrame = _G[name .. "ButtonFrame"]
    if type(d.buttonFrame) ~= "table" then d.buttonFrame = cf.buttonFrame end
    if type(d.buttonFrame) ~= "table" then d.buttonFrame = nil end
    done[cf] = d
    return d
end

-- Die Flaeche liegt in der Schicht BACKGROUND, unter Chat und Reitern
-- (beide LOW). 6.3.0.9 setzte sie in LOW eine Stufe unter die Reiter -
-- das Spiel hob sie wieder auf die Stufe des Chatrahmens (/wcui chat im
-- Beta-Test: Flaeche LOW/5, Reiter LOW/2), und ihre dunkle Reiterzeile
-- lag ueber den Reitern ("weggedunkelt"). Eine Schicht tiefer gewinnt
-- unabhaengig von jeder Stufe; SetFixedFrameStrata haelt sie dort, auch
-- wenn das Spiel die Schicht des Chatrahmens neu setzt.
local function PinBack(d)
    if d.back.SetFixedFrameStrata then pcall(d.back.SetFixedFrameStrata, d.back, false) end
    if d.back.SetFixedFrameLevel then pcall(d.back.SetFixedFrameLevel, d.back, false) end
    d.back:SetFrameStrata("BACKGROUND")
    d.back:SetFrameLevel(1)
    if d.back.SetFixedFrameStrata then pcall(d.back.SetFixedFrameStrata, d.back, true) end
    if d.back.SetFixedFrameLevel then pcall(d.back.SetFixedFrameLevel, d.back, true) end
end
CH.PinBack = PinBack

-- Bis an den Rand (6.29.9.0, Spieler: "das Chatfenster laesst sich nicht
-- nach oben links schieben"). Das Spiel haelt den Chat mit seinen
-- Klemmraendern (ClampRectInsets) so weit vom Bildschirmrand, dass seine
-- eigene Knopfleiste links und die Reiter oben noch Platz haetten - die
-- Knopfleiste ist hier aber weg, die Kachel kleiner. Die Raender sind
-- deshalb genau die Kachel: Reiterzeile oben, Infozeile bzw.
-- Eingabezeile unten, Knopfspalte links nur, wenn sie dort steht.
function CH.ClampInsets()
    local top = TAB_H + 4
    if Opt("editBoxTop") then top = top + INFO_H + 2 end
    local bottom = PAD
    if CH.InfoAtChat() or not Opt("editBoxTop") then bottom = PAD + 2 + INFO_H end
    local left = PAD
    if Opt("buttons") == "column" then left = PAD + 32 end
    return -left, PAD, top, -bottom
end

function CH.Clamp(cf)
    if not (cf and cf.SetClampRectInsets) or Opt("buttons") == "game" then return end
    K.AfterCombat(function()
        local l, r, t, b = CH.ClampInsets()
        CH.clampGuard = true
        cf:SetClampRectInsets(l, r, t, b)
        CH.clampGuard = false
        -- 6.33.4.0 (Beta-Test: buendig am Rand gesetzt, nach dem Neuladen
        -- ein Stueck nach innen): beim Laden setzt das Spiel den gespeicherten
        -- Platz, BEVOR unsere Raender gelten, und klemmt mit seinen eigenen
        -- nach innen. Einmal je Fenster den gespeicherten Platz danach neu
        -- setzen lassen - jetzt mit unseren Raendern.
        CH.replaced = CH.replaced or {}
        if not CH.replaced[cf] then
            CH.replaced[cf] = true
            if type(cf.ApplySystemAnchor) == "function" and cf.systemInfo then
                pcall(cf.ApplySystemAnchor, cf)
            elseif _G.FCF_RestorePositionAndDimensions then
                pcall(_G.FCF_RestorePositionAndDimensions, cf)
            end
        end
        -- Das Spiel setzt sie beim Andocken neu - dann wieder unsere.
        if not CH.clampHooked then CH.clampHooked = {} end
        if not CH.clampHooked[cf] and _G.hooksecurefunc then
            CH.clampHooked[cf] = true
            _G.hooksecurefunc(cf, "SetClampRectInsets", function(self)
                if not CH.clampGuard and done[self] then CH.Clamp(self) end
            end)
        end
    end)
end

CH.GAME_BG = { "Background", "TopLeftTexture", "TopRightTexture", "BottomLeftTexture",
    "BottomRightTexture", "TopTexture", "BottomTexture", "LeftTexture", "RightTexture" }

-- Die Schrift, in der ein Chatfenster liest: die, die das Spiel ihm gab
-- (beim ersten Mal gemerkt, bevor WeintCodex etwas setzt), oder die der
-- Oberflaeche.
function CH.FontFor(d)
    if Opt("chatFont") == "ui" then return K.FontPath() end
    if d and type(d.gameFont) == "string" and d.gameFont ~= "" then return d.gameFont end
    local obj = _G.rawget(_G, "ChatFontNormal")
    local f = type(obj) == "table" and obj.GetFont and obj:GetFont()
    if type(f) == "string" and f ~= "" then return f end
    return _G.STANDARD_TEXT_FONT or K.FontPath()
end
function CH.SetChatFont(fs, d, size, flags)
    if type(fs) ~= "table" or type(fs.SetFont) ~= "function" then return end
    if fs:SetFont(CH.FontFor(d), size, flags) == false then fs:SetFont(K.FontPath(), size, flags) end
end

local function ApplyFrame(cf, d)
    PinBack(d)
    if not d.pinHooked and _G.hooksecurefunc and cf.SetFrameStrata then
        d.pinHooked = true
        _G.hooksecurefunc(cf, "SetFrameStrata", function() PinBack(d) end)
    end
    d.back:SetAllPoints(cf)
    if not d.gameFont and cf.GetFont then
        local f = cf:GetFont()
        if type(f) == "string" and f ~= "" then d.gameFont = f end
    end
    -- Chat ohne Kontur: lange Zeilen lesen sich mit Schatten ruhiger.
    CH.SetChatFont(cf, d, Opt("fontSize"), "")
    if cf.SetShadowOffset then
        cf:SetShadowOffset(1, -1)
        cf:SetShadowColor(0, 0, 0, 1)
    end
    local a = (Opt("bgAlpha") or 60) / 100
    K.LookFill(d.bg, a)
    local panel = WeintCodex.Colors.bgPanel
    -- 6.33.4.0 (Beta-Test): bei 0 % ganz durchsichtig - vorher blieben
    -- Reiterzeile (+15 %), Linie und Rand stehen.
    local clear = a <= 0
    if WeintCodex.GameColors.kachelWood then
        -- 6.122.2.0 (Beta-Test: "die Leiste ueber dem Chat ist noch dunkel"):
        -- bei Holz nur ein Hauch Schatten, das Holz darunter bleibt sichtbar.
        d.strip:SetColorTexture(0, 0, 0, clear and 0 or 0.18)
    else
        d.strip:SetColorTexture(panel[1], panel[2], panel[3], clear and 0 or math.min(1, a + 0.15))
    end
    local hair = WeintCodex.Colors.border
    d.hair:SetColorTexture(hair[1], hair[2], hair[3], clear and 0 or 1)
    for _, e in ipairs(d.edges or {}) do e:SetShown(not clear) end
    -- 6.33.5.0: auch der Schatten um die Kachel (zweites Fenster im
    -- Beta-Test: dunkler Hof blieb stehen) und der Grund des Spiels in
    -- neueren Clients (cf.Background und die Rahmenteile als Felder).
    if d.shadow then d.shadow:SetShown(not clear) end
    for _, k in ipairs(CH.GAME_BG) do
        local r = cf[k]
        if type(r) == "table" and r.SetAlpha and not (r.IsForbidden and r:IsForbidden()) then Hide(r) end
    end
    CH.PaintInfoBg()

    if d.tab and Opt("flatTabs") then
        for _, suffix in ipairs({ "Left", "Middle", "Right", "SelectedLeft", "SelectedMiddle",
            "SelectedRight", "HighlightLeft", "HighlightMiddle", "HighlightRight",
            "ActiveLeft", "ActiveMiddle", "ActiveRight" }) do
            Hide(d[suffix])
        end
        -- Das Aufleuchten bei neuen Fluesternachrichten bleibt.
        HideTextures(d.tab, { [d.tab.glow or false] = true, [d.tab.conversationIcon or false] = true,
                              [d.line or false] = true, [d.alert or false] = true })
        -- Die Schrift des Reiters bleibt die des Spiels: es misst die
        -- Reiterbreite an ihr, und eine andere Schrift schnitt die Namen
        -- ab ("Allge...", 6.0.0.5). Gefaerbt wird nur (UpdateTabs).
    end

    if d.edit and Opt("editBoxSkin") then
        for _, r in ipairs(d.editParts) do Hide(r) end
        HideTextures(d.edit, d.editKeep)
        local s = WeintCodex.Colors.surface1
        d.editBg:SetColorTexture(s[1], s[2], s[3], 0.9)
        local b = WeintCodex.Colors.borderStrong
        d.editBorder:SetColor(b[1], b[2], b[3], 1)
        d.editBg:Show()
        if Opt("chatFont") == "ui" then K.SetFont(d.edit, Opt("fontSize"))
        else CH.SetChatFont(d.edit, d, Opt("fontSize"), K.FontFlags()) end
        -- 1.0.6.19 (Fehlerbericht: "ChatFrameEditBox.lua:713: attempt to
        -- perform arithmetic on a secret number value (execution tainted by
        -- 'WeintCodex')" beim Klick auf einen Chatreiter): das Spiel rechnet
        -- mit der Breite der Kopfzeile ("Sagen:", "An Name:"). Mit unserer
        -- Schrift ist diese Breite fuer verunreinigte Aufrufe geheim - die
        -- Kopfzeile behaelt deshalb die Schrift des Spiels.
        -- Buendig an der Kachel: gleiche Breite, direkt darunter (bzw.
        -- ueber der Reiterzeile).
        K.AfterCombat(function()
            d.edit:ClearAllPoints()
            if Opt("editBoxTop") then
                d.edit:SetPoint("BOTTOMLEFT", cf, "TOPLEFT", -PAD, TAB_H + 6)
                d.edit:SetPoint("BOTTOMRIGHT", cf, "TOPRIGHT", PAD, TAB_H + 6)
            elseif CH.InfoAtChat() then
                -- Genau ueber der Infozeile: beim Schreiben ersetzt sie sie.
                d.edit:SetPoint("TOPLEFT", cf, "BOTTOMLEFT", -PAD, -PAD - 2)
                d.edit:SetPoint("TOPRIGHT", cf, "BOTTOMRIGHT", PAD, -PAD - 2)
                d.edit:SetHeight(INFO_H)
            else
                d.edit:SetPoint("TOPLEFT", cf, "BOTTOMLEFT", -PAD, -PAD - 2)
                d.edit:SetPoint("TOPRIGHT", cf, "BOTTOMRIGHT", PAD, -PAD - 2)
            end
        end)
    end

    if Opt("hideScrollBar") then
        for _, part in ipairs({ cf.ScrollBar, cf.ScrollToBottomButton, _G[name_of(cf) .. "ScrollToBottomButton"],
            d.buttonFrame and d.buttonFrame.ScrollToBottomButton or nil }) do
            if type(part) == "table" and part.SetAlpha and not (part.IsForbidden and part:IsForbidden()) then
                KeepHidden(part)
                if part.EnableMouse then pcall(part.EnableMouse, part, false) end
            end
        end
    end

    -- Versteckt, nicht nur durchsichtig: das Spiel blendet die Knopfleiste
    -- beim Ueberfahren selbst wieder ein (in 6.0.0.3 blieben die Knoepfe
    -- deshalb sichtbar). Die Knoepfe, die zaehlen, stehen dann in der
    -- Spalte (siehe unten).
    if d.buttonFrame and Opt("buttons") ~= "game" then K.HideBlizzard(d.buttonFrame, true) end    CH.Clamp(cf)
end

-- Reiter sichtbar halten. Das Spiel blendet sie ein paar Sekunden nach
-- der Maus aus; die Werte dafuer (CHAT_FRAME_TAB_*_NOMOUSE_ALPHA) setzt
-- ApplyAll, aber im Beta-Test waren die Reiter trotzdem weg (6.3.0.6) -
-- der Client liest sie offenbar nicht mehr. Ein Haken auf SetAlpha haelt
-- jeden Reiter bei mindestens seiner Deckkraft.
local tabHooked, tabGuard = {}, false
local function TabFloor(tab)
    for cf, d in pairs(done) do
        if d.tab == tab then
            return cf == CH.CurrentFrame() and 1 or 0.8
        end
    end
    return 0.8
end
local function KeepTabVisible(tab)
    if tabHooked[tab] or not _G.hooksecurefunc then return end
    tabHooked[tab] = true
    _G.hooksecurefunc(tab, "SetAlpha", function(self, a)
        if tabGuard or not Opt("tabsVisible") then return end
        local want = TabFloor(self)
        local plain = K.Plain(a)
        if type(plain) == "number" and plain >= want then return end
        tabGuard = true
        self:SetAlpha(want)
        tabGuard = false
    end)
end

-- Reiter: flach, der aktive hell mit Strich, die anderen gedaempft.
-- 1.0.2.4: FCF_GetCurrentChatFrame ist das Fenster, dessen Reiter-Menue
-- zuletzt (Rechtsklick) offen war - nicht das gewaehlte. Gewaehlt ist, was
-- die Andockleiste als gewaehlt fuehrt, sonst SELECTED_CHAT_FRAME.
local function CurrentFrame()
    local dock = _G.GENERAL_CHAT_DOCK
    local get = _G.FCFDock_GetSelectedWindow
    if dock and type(get) == "function" then
        local ok, f = pcall(get, dock)
        if ok and type(f) == "table" then return f end
    end
    if type(dock) == "table" and type(dock.selected) == "table" then return dock.selected end
    return _G.SELECTED_CHAT_FRAME or _G.DEFAULT_CHAT_FRAME
end
CH.CurrentFrame = CurrentFrame

-- Die Andockleiste (und mit ihr die Reiter) eine Schicht ueber den Chat.
-- Im Beta-Test blieben die Reiter auch mit der Flaeche in BACKGROUND
-- unsichtbar (6.3.1.3), bei Deckkraft 1 und sichtbarem Text. Sie stehen in
-- LOW auf Stufe 2, das Chatfenster in LOW auf Stufe 5: alles, was das
-- Fenster ueber seinen Rand hinaus zeichnet, liegt ueber ihnen. In MEDIUM
-- liegen sie ueber allem aus LOW. Ein Verdacht, keine Messung - /wcui maus
-- ueber der Reiterzeile zeigt, was dort wirklich liegt.
local dockHooked, dockGuard = false, false
function RaiseDock()
    local dock = _G.GeneralDockManager
    if type(dock) ~= "table" or not dock.SetFrameStrata or (dock.IsForbidden and dock:IsForbidden()) then return end
    dockGuard = true
    dock:SetFrameStrata("MEDIUM")
    dockGuard = false
    -- 1.1.11.6: die Knopfleiste bleibt ueber der Reiterleiste.
    if CH.LiftTabRow then CH.LiftTabRow() end
    if not dockHooked and _G.hooksecurefunc then
        dockHooked = true
        _G.hooksecurefunc(dock, "SetFrameStrata", function(_, v)
            if dockGuard or v == "MEDIUM" or not Opt("flatTabs") then return end
            RaiseDock()
        end)
    end
end
CH.RaiseDock = function() return RaiseDock() end

local function UpdateTabs()
    if not Opt("flatTabs") then return end
    local cur = CurrentFrame()
    local C = WeintCodex.Colors
    for cf, d in pairs(done) do
        if d.tab and d.line then
            local on = (cf == cur)
            d.line:SetShown(on)
            if on then CH.Alert(cf, false) end
            local fs = d.tab.Text or (d.tab.GetFontString and d.tab:GetFontString())
            if type(fs) == "table" and fs.SetTextColor then
                fs:SetTextColor(unpack(on and C.textBright or C.textMuted))
            end
            if Opt("tabsVisible") and d.tab:IsShown() then
                tabGuard = true
                d.tab:SetAlpha(on and 1 or 0.8)
                tabGuard = false
            end
        end
    end
end
CH.UpdateTabs = UpdateTabs

-- 1.0.2.4 (Video eines Spielers: der Strich unter dem Reiter wechselt nur
-- beim Rechtsklick): die Reiter rufen die Funktion des Spiels ueber ihr
-- eigenes OnClick, nicht ueber die globale FCF_Tab_OnClick, an der der
-- Haken haengt - beim Linksklick lief UpdateTabs nie. Jetzt am Reiter
-- selbst, einen Takt spaeter (dann hat das Spiel das Fenster gewechselt).
local tabClickHooked = {}
function CH.HookTabClick(tab)
    if tabClickHooked[tab] or type(tab) ~= "table" or not tab.HookScript then return end
    tabClickHooked[tab] = true
    local function Later()
        local t = _G.C_Timer
        if type(t) == "table" and t.After then t.After(0, UpdateTabs) else UpdateTabs() end
    end
    pcall(tab.HookScript, tab, "OnClick", Later)
    pcall(tab.HookScript, tab, "OnMouseUp", Later)
end

--------------------------------------------------
-- Knopfspalte
--------------------------------------------------
-- Freunde, Sprachkanaele, Menue: eine schmale Spalte links neben dem
-- Chat statt ueber den Rand verteilt - so ordnet es auch EllesmereUI.
-- Die Knoepfe bleiben die des Spiels; nur ihr Platz aendert sich.

local COLUMN_BUTTONS = { "QuickJoinToastButton", "ChatFrameChannelButton", "ChatFrameMenuButton",
    "TextToSpeechButtonFrame", "ChatFrameToggleVoiceDeafenButton", "ChatFrameToggleVoiceMuteButton" }
local column, tabrow

-- Die Knoepfe klein rechts in der Reiterzeile, von rechts nach links.
local function LayoutTabRow()
    local cf = _G.ChatFrame1
    if type(cf) ~= "table" then return end
    if not tabrow then tabrow = CreateFrame("Frame", "WeintCodexChatTabRow", UIParent) end
    tabrow:ClearAllPoints()
    tabrow:SetPoint("TOPRIGHT", cf, "TOPRIGHT", PAD - 2, TAB_H + 2)
    tabrow:SetSize(120, TAB_H - 2)
    CH.LiftTabRow()
    local x = 0
    for _, n in ipairs(COLUMN_BUTTONS) do
        local b = _G[n]
        if type(b) == "table" and b.SetParent and not (b.IsForbidden and b:IsForbidden()) then
            local scale = 0.62
            b:SetParent(tabrow)
            b:ClearAllPoints()
            b:SetPoint("RIGHT", tabrow, "RIGHT", -x / scale, 0)
            if b.SetScale then b:SetScale(scale) end
            local w = b.GetWidth and b:GetWidth() or 24
            if type(w) ~= "number" or w <= 0 or w > 60 then w = 24 end
            x = x + w * scale + 3
        end
    end
    tabrow:Show()
end
CH.LayoutTabRow = LayoutTabRow

-- 1.1.11.6 (Meldung mit Bild: "eine Spielerin kann die Knoepfe oben rechts
-- im Chat nach dem Update nicht mehr bedienen"). Die Knopfleiste lag auf der
-- Schicht des Chatfensters (LOW), die Reiterleiste des Spiels hebt
-- WeintCodex mit "flache Reiter" auf MEDIUM (RaiseDock) - sie liegt ueber
-- der ganzen Breite der Reiterzeile, also auch ueber den Knoepfen. Ob sie
-- dort Klicks faengt, haengt vom Client ab; gemessen ist es nicht. Jetzt:
--   * die Knopfleiste liegt nie unter Chatfenster oder Reiterleiste
--     (hoehere Schicht der beiden, Stufe darueber);
--   * faengt beim Klick trotzdem ein anderer Rahmen die Maus ueber der
--     Knopfleiste (GLOBAL_MOUSE_DOWN), hebt WeintCodex sie ueber diesen -
--     nur bis Schicht HIGH, nie ueber Menues und Dialoge, nie im Kampf - und
--     schreibt es mit (CH.Log, /wcui pruefen "Chat: Knoepfe"); hilft auch
--     das nicht, kommt das Fehlerfenster mit "Melden".
CH.STRATA = { BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6,
              FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }
CH.LIFT_MAX = "HIGH"
CH.buttonStats = { clicks = 0, covered = 0, lifted = 0 }
local function StrataOf(f)
    local ok, v = pcall(f.GetFrameStrata, f)
    v = ok and K.Plain(v) or nil
    return CH.STRATA[v] and v or "LOW"
end
local function LevelOf(f)
    local ok, v = pcall(f.GetFrameLevel, f)
    v = ok and K.Plain(v) or nil
    return type(v) == "number" and v or 1
end
-- Ueber diese Rahmen legen (Schicht, Stufe); ohne Angabe: Chat und Reiterleiste.
function CH.LiftTabRow(over)
    if not tabrow or K.InCombat() then return false end
    local strata, level = "LOW", 1
    local list = over and { over } or { _G.ChatFrame1, _G.GeneralDockManager }
    for _, f in ipairs(list) do
        if type(f) == "table" and f.GetFrameStrata then
            local fs, fl = StrataOf(f), LevelOf(f)
            if CH.STRATA[fs] > CH.STRATA[strata] then strata, level = fs, fl
            elseif fs == strata and fl > level then level = fl end
        end
    end
    if CH.STRATA[strata] > CH.STRATA[CH.LIFT_MAX] then return false end
    -- nie tiefer als bisher (ein frueheres Anheben bleibt)
    local cur = StrataOf(tabrow)
    if over and CH.STRATA[cur] > CH.STRATA[strata] then return true end
    tabrow:SetFrameStrata(strata)
    tabrow:SetFrameLevel(math.min(level + 10, 9000))
    return true
end

local function IsOurs(f)
    for _ = 1, 6 do
        if type(f) ~= "table" then return false end
        if f == tabrow then return true end
        local ok, p = pcall(f.GetParent, f)
        f = ok and p or nil
    end
    return false
end
local function MouseTop()
    if _G.GetMouseFoci then
        local ok, a, b = pcall(_G.GetMouseFoci)
        if not ok then return nil end
        if type(a) == "table" and type(a[1]) == "table" then return a[1] end
        if type(a) == "table" and a.GetObjectType then return a end
        return type(b) == "table" and b or nil
    end
    if _G.GetMouseFocus then
        local ok, f = pcall(_G.GetMouseFocus)
        return ok and type(f) == "table" and f or nil
    end
    return nil
end
local function FrameName(f)
    if type(f) ~= "table" then return "nichts (Spielwelt)" end
    local ok, n = pcall(f.GetName, f)
    n = ok and K.Plain(n) or nil
    if type(n) == "string" and n ~= "" then return n end
    local pok, p = pcall(f.GetParent, f)
    local pn = pok and type(p) == "table" and select(2, pcall(p.GetName, p)) or nil
    return "(Rahmen" .. (type(pn) == "string" and (" in " .. pn) or "") .. ")"
end

-- Ein Klick irgendwo: liegt die Maus ueber der Knopfleiste, wer bekommt ihn?
function CH.OnMouseDown()
    if not (tabrow and tabrow:IsShown()) then return end
    local okOver, over = pcall(tabrow.IsMouseOver, tabrow)
    if not (okOver and K.Bool(over, false)) then return end
    local top = MouseTop()
    CH.buttonStats.clicks = CH.buttonStats.clicks + 1
    if IsOurs(top) then
        CH.Log("Knopfleiste: Klick trifft " .. FrameName(top))
        CH.buttonCovered = nil
        return
    end
    if type(top) ~= "table" then return end           -- Luecke zwischen den Knoepfen
    CH.buttonStats.covered = CH.buttonStats.covered + 1
    local name = FrameName(top)
    CH.Log(string.format("Knopfleiste verdeckt von %s (%s/%d), Leiste %s/%d; %s", name, StrataOf(top), LevelOf(top),
        StrataOf(tabrow), LevelOf(tabrow), CH.DescribeCover(top)))
    -- Derselbe Rahmen (nicht derselbe Name - namenlose heissen alle
    -- "(Rahmen)") faengt den naechsten Klick binnen CH.AGAIN_WINDOW Sekunden:
    -- erst dann ist es ein Fehler.
    local now = (type(_G.GetTime) == "function" and K.Plain(_G.GetTime())) or 0
    local again = CH.buttonCovered == top and (now - (CH.buttonCoveredAt or 0)) <= CH.AGAIN_WINDOW
    CH.buttonCovered, CH.buttonCoveredAt = top, now
    -- 1.1.27.1 (Meldung: "verdeckt von (Rahmen) (FULLSCREEN_DIALOG) – nicht
    -- angehoben", ein einziger Klick): ueber Schicht HIGH liegen Menues und
    -- Dialoge - meist das Menue des Spiels, das ein Chat-Knopf eben selbst
    -- geoeffnet hat und das ueber den Knoepfen haengt. Der Klick gehoert dann
    -- dem Menue, und das ist richtig so: ein sichtbares Menue oder ein Dialog
    -- wird nie gemeldet. Gemeldet wird nur ein Rahmen, der nichts zeigt
    -- (unsichtbar, durchsichtig oder ohne Inhalt - ein Klickfaenger) und
    -- auch den naechsten Klick faengt.
    if CH.STRATA[StrataOf(top)] > CH.STRATA[CH.LIFT_MAX] then
        if not CH.LooksEmpty(top) then
            CH.Log("Menü oder Dialog liegt über der Knopfleiste – richtig so, nicht angehoben, nicht gemeldet")
        elseif again then
            CH.FailButtons("Knöpfe oben rechts im Chat verdeckt von " .. name .. " (" .. StrataOf(top) .. ", leer) – nicht angehoben")
        else
            CH.Log("Leerer Rahmen über der Knopfleiste – gemeldet, wenn er auch den nächsten Klick fängt")
        end
        return
    end
    if again then
        CH.FailButtons("Knöpfe oben rechts im Chat verdeckt von " .. name .. " – Anheben hilft nicht")
        return
    end
    if CH.LiftTabRow(top) then
        CH.buttonStats.lifted = CH.buttonStats.lifted + 1
        CH.Log("Knopfleiste angehoben auf " .. StrataOf(tabrow) .. "/" .. LevelOf(tabrow) .. " – nächster Klick sollte gehen")
    else
        CH.FailButtons("Knöpfe oben rechts im Chat verdeckt von " .. name .. " (" .. StrataOf(top) .. ") – nicht angehoben")
    end
end

CH.AGAIN_WINDOW = 10

-- Zeigt der Rahmen nichts? Unsichtbar, (fast) durchsichtig oder ganz ohne
-- Bilder und Kinder - so sieht ein Klickfaenger aus, kein Menue.
function CH.LooksEmpty(f)
    local function Num(method)
        local fn = f[method]
        if type(fn) ~= "function" then return nil end
        local ok, v = pcall(fn, f)
        v = ok and K.Plain(v) or nil
        return v
    end
    local vis = Num("IsVisible")
    if vis == false then return true end
    local alpha = Num("GetEffectiveAlpha")
    if type(alpha) == "number" and alpha < 0.05 then return true end
    local regions, children = Num("GetNumRegions"), Num("GetNumChildren")
    return regions == 0 and children == 0
end

-- Was ist der verdeckende Rahmen? Art, Groesse, sichtbar, Eltern - damit eine
-- Meldung sagt, ob es ein Menue, ein Dialog oder ein unsichtbarer Faenger war.
function CH.DescribeCover(f)
    local function Call(method, ...)
        local fn = f[method]
        if type(fn) ~= "function" then return nil end
        local ok, a, b = pcall(fn, f, ...)
        if not ok then return nil end
        return K.Plain(a), K.Plain(b)
    end
    local parts = {}
    local kind = Call("GetObjectType")
    parts[#parts + 1] = type(kind) == "string" and kind or "?"
    local w, h = Call("GetWidth"), Call("GetHeight")
    if type(w) == "number" and type(h) == "number" then
        parts[#parts + 1] = string.format("%dx%d", math.floor(w + 0.5), math.floor(h + 0.5))
    end
    local vis = Call("IsVisible")
    if type(vis) == "boolean" then parts[#parts + 1] = vis and "sichtbar" or "unsichtbar" end
    local alpha = Call("GetEffectiveAlpha")
    if type(alpha) == "number" and alpha < 0.99 then parts[#parts + 1] = string.format("Alpha %.2f", alpha) end
    local chain, p = {}, f
    for _ = 1, 4 do
        local ok, parent = pcall(function() return p.GetParent and p:GetParent() end)
        if not ok or type(parent) ~= "table" then break end
        chain[#chain + 1] = FrameName(parent)
        p = parent
    end
    parts[#parts + 1] = "Eltern " .. (#chain > 0 and table.concat(chain, " < ") or "keine")
    return table.concat(parts, ", ")
end

function CH.FailButtons(reason)
    CH.Log("GESCHEITERT: " .. reason)
    local ER = WeintCodex.UIErrors
    if not (ER and ER.Record and ER.Announce) then return false end
    local lines = { "Chat-Knöpfe, Protokoll (Sekunden seit dem Laden):" }
    for _, l in ipairs(CH.LogLines(12)) do lines[#lines + 1] = "  " .. l end
    for _, l in ipairs(CH.ButtonLines()) do lines[#lines + 1] = "  " .. l end
    local ok, e = pcall(ER.Record, "lua", "Chat: " .. reason, "", table.concat(lines, "\n"))
    if ok and e then pcall(ER.Announce, e) end
    return ok
end

-- Stand jeder Taste: wo sie haengt, sichtbar, Schicht/Stufe.
function CH.ButtonLines()
    local out = {}
    if tabrow then
        out[#out + 1] = string.format("Knopfleiste %s/%d, %s", StrataOf(tabrow), LevelOf(tabrow),
            K.Bool(tabrow:IsShown(), false) and "sichtbar" or "verborgen")
    end
    local dock = _G.GeneralDockManager
    if type(dock) == "table" and dock.GetFrameStrata then
        out[#out + 1] = string.format("Reiterleiste des Spiels %s/%d", StrataOf(dock), LevelOf(dock))
    end
    for _, n in ipairs(COLUMN_BUTTONS) do
        local b = _G[n]
        if type(b) == "table" and b.IsShown then
            local okP, p = pcall(b.GetParent, b)
            local okE, en = pcall(function() return b.IsEnabled and b:IsEnabled() end)
            local okM, mo = pcall(function() return b.IsMouseEnabled and b:IsMouseEnabled() end)
            out[#out + 1] = string.format("%s: in %s, %s, %s/%d%s%s", n, FrameName(okP and p or nil),
                K.Bool(b:IsShown(), false) and "sichtbar" or "verborgen", StrataOf(b), LevelOf(b),
                (okE and K.Plain(en) == false) and ", gesperrt" or "",
                (okM and K.Plain(mo) == false) and ", ohne Maus" or "")
        end
    end
    return out
end

local mouseEv
function CH.WatchMouse()
    if mouseEv then return end
    mouseEv = CreateFrame("Frame")
    if not pcall(mouseEv.RegisterEvent, mouseEv, "GLOBAL_MOUSE_DOWN") then return end
    mouseEv:SetScript("OnEvent", function() CH.OnMouseDown() end)
end

local function LayoutColumn()
    local cf = _G.ChatFrame1
    if type(cf) ~= "table" then return end
    if not column then
        column = CreateFrame("Frame", "WeintCodexChatButtons", UIParent)
        column.bg = column:CreateTexture(nil, "BACKGROUND")
        column.bg:SetAllPoints(column)
    end
    local bg = WeintCodex.Colors.bgDark
    column.bg:SetColorTexture(bg[1], bg[2], bg[3], (Opt("bgAlpha") or 70) / 100)
    column:ClearAllPoints()
    column:SetPoint("TOPRIGHT", cf, "TOPLEFT", -6, 28)
    column:SetPoint("BOTTOMRIGHT", cf, "BOTTOMLEFT", -6, -4)
    column:SetWidth(26)
    local y = 4
    for _, n in ipairs(COLUMN_BUTTONS) do
        local b = _G[n]
        if type(b) == "table" and b.SetParent and not (b.IsForbidden and b:IsForbidden()) then
            b:SetParent(column)
            b:ClearAllPoints()
            b:SetPoint("TOP", column, "TOP", 0, -y)
            if b.SetScale then b:SetScale(0.75) end
            local h = b.GetHeight and b:GetHeight() or 24
            if type(h) ~= "number" or h <= 0 or h > 60 then h = 24 end
            y = y + h * 0.75 + 4
        end
    end
    column:Show()
end

--------------------------------------------------
-- Infozeile unter dem Chat
--------------------------------------------------
-- Wie die Datenleiste von ElvUI: eine schmale Kachel unter dem Chat mit
-- dem, was man zwischendurch wissen will. Links Uhrzeit und Gold, rechts
-- Taschen, Haltbarkeit, Bildrate und Latenz. Jeder Wert nur, wenn der
-- Client ihn offen nennt - sonst "–", nie eine erfundene Null. Klick auf
-- Uhrzeit: Kalender, auf Gold oder Taschen: alle Taschen.
--
-- Die Eingabezeile legt sich beim Schreiben darueber und verdeckt sie;
-- steht sie immer offen (Chatstil "klassisch"), bleibt die Infozeile weg.

local info
function CH.InfoAtChat()
    local p = Opt("infoPlace")
    return Opt("infoBar") and p ~= "minimap" and p ~= "minimapTop"
end

-- 1.0.5.6 (Wunsch: "von Rot nach Gruen faerben, je nachdem wie viel noch
-- Platz ist, wie die Haltbarkeit noch ist"): Ampel je Wert. Grenzen sind
-- Faustregeln, keine Messung: Taschen 0-2 rot, bis 8 gelb; Haltbarkeit
-- unter 20 % rot, unter 50 % gelb; Bildrate unter 20 rot, unter 40 gelb;
-- Latenz ab 300 ms rot, ab 150 ms gelb. Sonst gruen.
function CH.Tone(kind, v)
    if type(v) ~= "number" then return nil end
    if kind == "bags" then return v <= 2 and "danger" or (v <= 8 and "warning" or "success") end
    if kind == "dur" then return v < 20 and "danger" or (v < 50 and "warning" or "success") end
    if kind == "fps" then return v < 20 and "danger" or (v < 40 and "warning" or "success") end
    if kind == "ms" then return v >= 300 and "danger" or (v >= 150 and "warning" or "success") end
    return nil
end

-- Was die Zeile zeigen kann, in dieser Reihenfolge (6.34.0.0): Schalter,
-- Feld. Links und rechts gibt es nicht mehr - die Felder fliessen von
-- links nach rechts und brechen um, wenn die Breite (Minikarte) nicht reicht.
CH.INFO_ITEMS = {
    { key = "infoClock",  cell = "clock",  label = "Uhrzeit" },
    { key = "infoMoney",  cell = "money",  label = "Gold" },
    { key = "infoCoords", cell = "coords", label = "Koordinaten" },
    { key = "infoGuild",  cell = "guild",  label = "Gilde online" },
    { key = "infoBags",   cell = "bags",   label = "Freie Taschenplätze" },
    { key = "infoDur",    cell = "dur",    label = "Haltbarkeit" },
    { key = "infoFps",    cell = "fps",    label = "Bildrate" },
    { key = "infoMs",     cell = "ms",     label = "Latenz" },
}

local function Money()
    local m = K.Plain(_G.GetMoney and _G.GetMoney())
    if type(m) ~= "number" then return "–" end
    local g = math.floor(m / 10000)
    local sv = math.floor((m % 10000) / 100)
    local big = (_G.BreakUpLargeNumbers and _G.BreakUpLargeNumbers(g)) or tostring(g)
    return WeintCodex.ColorText("gold", big) .. " g  " .. sv .. " s"
end
CH.Money = Money

local function FreeSlots()
    local cc = _G.C_Container
    local fn = cc and cc.GetContainerNumFreeSlots or _G.GetContainerNumFreeSlots
    if not fn then return nil end
    local free, any = 0, false
    for bag = 0, 4 do
        local ok, n = pcall(fn, bag)
        n = ok and K.Plain(n) or nil
        if type(n) == "number" then free, any = free + n, true end
    end
    return any and free or nil
end
CH.FreeSlots = FreeSlots

local function Durability()
    if not _G.GetInventoryItemDurability then return nil end
    local low
    for slot = 1, 19 do
        local ok, cur, max = pcall(_G.GetInventoryItemDurability, slot)
        cur, max = ok and K.Plain(cur) or nil, ok and K.Plain(max) or nil
        if type(cur) == "number" and type(max) == "number" and max > 0 then
            local pct = cur / max * 100
            if not low or pct < low then low = pct end
        end
    end
    return low
end
CH.Durability = Durability

local function InfoCell(parent, onClick, tip)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(INFO_H)
    b.text = K.NewText(b, 11)
    b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.text:SetTextColor(unpack(WeintCodex.Colors.textMuted))
    if onClick then b:SetScript("OnClick", onClick) end
    b:SetScript("OnEnter", function(self)
        self.text:SetTextColor(unpack(WeintCodex.Colors.textBright))
        if type(tip) == "function" then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            tip(GameTooltip)
        elseif tip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(tip, 1, 1, 1)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function(self)
        self.text:SetTextColor(unpack(WeintCodex.Colors.textMuted))
        GameTooltip:Hide()
    end)
    return b
end

local function Set(cell, text)
    cell.text:SetText(text)
    local w = cell.text.GetStringWidth and K.Plain(cell.text:GetStringWidth())
    cell:SetWidth((type(w) == "number" and w or 40) + 12)
end

-- 1.0.5.43 (/wcui speicher: Chat-Infozeile 2,7 KB/s): der Sekundentakt
-- erneuert nur, was sich laufend aendert (Uhr, fps, ms, Lage); Gold,
-- Taschen, Ruestung und Gilde nur bei ihren Ereignissen.
function CH.UpdateInfoBar(tick)
    if not info then return end
    local dim = WeintCodex.ColorText
    local h
    if _G.date then
        local ok, t = pcall(_G.date, "%H:%M")
        if ok then h = t end
    end
    Set(info.clock, h or "–")
    if tick then return CH.UpdateInfoLive(dim) end
    Set(info.money, Money())
    local free = FreeSlots()
    Set(info.bags, free and (dim("textDim", "Taschen ") .. dim(CH.Tone("bags", free), tostring(free)))
        or (dim("textDim", "Taschen ") .. "–"))
    local dur = Durability()
    if dur then
        local v = string.format("%d%%", math.floor(dur + 0.5))
        Set(info.dur, dim("textDim", "Rüstung ") .. dim(CH.Tone("dur", dur), v))
    else
        Set(info.dur, dim("textDim", "Rüstung ") .. "–")
    end
    if Opt("infoGuild") then
        local on = CH.GuildOnline()
        Set(info.guild, dim("textDim", "Gilde ") .. (on and tostring(on) or "–"))
    end
    CH.coordsSet, CH.lastFps, CH.lastLat = nil, false, false   -- volle Runde: alles neu
    CH.UpdateInfoLive(dim)
end

CH.lastFps, CH.lastLat = nil, nil
function CH.UpdateInfoLive(dim)
    local fps = K.Plain(_G.GetFramerate and _G.GetFramerate())
    if type(fps) == "number" then fps = math.floor(fps + 0.5) end
    -- Texte nur bauen, wenn sich die Zahl geaendert hat.
    if fps ~= CH.lastFps then
        CH.lastFps = fps
        Set(info.fps, type(fps) == "number" and (dim(CH.Tone("fps", fps), tostring(fps)) .. dim("textDim", " fps")) or "–")
    end
    local lat
    if _G.GetNetStats then
        local ok, _, _, home, world = pcall(_G.GetNetStats)
        home, world = ok and K.Plain(home) or nil, ok and K.Plain(world) or nil
        lat = type(world) == "number" and world or (type(home) == "number" and home or nil)
    end
    if lat ~= CH.lastLat then
        CH.lastLat = lat
        Set(info.ms, type(lat) == "number" and (dim(CH.Tone("ms", lat), tostring(lat)) .. dim("textDim", " ms")) or "–")
    end
    if Opt("infoCoords") then
        local moving = true
        if _G.GetUnitSpeed then
            local ok, v = pcall(_G.GetUnitSpeed, "player")
            v = ok and K.Plain(v) or nil
            moving = type(v) ~= "number" or v > 0
        end
        if moving or not CH.coordsSet then
            CH.coordsSet = true
            local x, y = CH.Coords()
            Set(info.coords, x and string.format("%.1f, %.1f", x, y) or "–")
        end
    end
    CH.FlowInfo()
end

-- Eigene Lage in Prozent der Gebietskarte, oder nil (Instanz, kein Client).
function CH.Coords()
    local cm = _G.C_Map
    if not (cm and cm.GetBestMapForUnit and cm.GetPlayerMapPosition) then return nil end
    local ok, id = pcall(cm.GetBestMapForUnit, "player")
    id = ok and K.Plain(id)
    if type(id) ~= "number" then return nil end
    local ok2, pos = pcall(cm.GetPlayerMapPosition, id, "player")
    if not ok2 or type(pos) ~= "table" then return nil end
    local x, y = pos.x, pos.y
    if pos.GetXY then x, y = pos:GetXY() end
    x, y = K.Plain(x), K.Plain(y)
    if type(x) ~= "number" or type(y) ~= "number" or (x == 0 and y == 0) then return nil end
    return x * 100, y * 100
end

-- Gildenmitglieder online, oder nil (keine Gilde, Client sagt nichts).
function CH.GuildOnline()
    if not (_G.IsInGuild and K.Bool(_G.IsInGuild(), false)) or not _G.GetNumGuildMembers then return nil end
    local ok, _, online = pcall(_G.GetNumGuildMembers)
    online = ok and K.Plain(online)
    return type(online) == "number" and online or nil
end

-- Die gewaehlten Felder von links nach rechts, umbrechen bei zu wenig Breite.
function CH.FlowInfo()
    if not info then return end
    local W = K.Plain(info:GetWidth())
    if type(W) ~= "number" or W < 20 then W = 400 end
    -- 1.0.5.8 (Wunsch mit Bild): ueber der Minikarte rechtsbuendig - links
    -- oben liegen dort die Knoepfe der Minikarte (Suche, Kalender).
    local right = Opt("infoPlace") == "minimapTop"
    local lines, x = { {} }, 2
    for _, it in ipairs(CH.INFO_ITEMS) do
        local cell = info[it.cell]
        if cell then
            if Opt(it.key) then
                local w = K.Plain(cell:GetWidth()) or 40
                if x > 2 and x + w > W - 2 then lines[#lines + 1] = {} x = 2 end
                local line = lines[#lines]
                line[#line + 1] = { cell = cell, w = w }
                x = x + w + 2
            else
                cell:Hide()
            end
        end
    end
    for row, line in ipairs(lines) do
        local px = 2
        if right then
            local total = 0
            for _, c in ipairs(line) do total = total + c.w + 2 end
            px = math.max(2, W - total)
        end
        for _, c in ipairs(line) do
            c.cell:ClearAllPoints()
            c.cell:SetPoint("TOPLEFT", info, "TOPLEFT", px, -(row - 1) * INFO_H)
            c.cell:Show()
            px = px + c.w + 2
        end
    end
    CH.infoRight = right
    info:SetHeight(INFO_H * #lines)
end

-- 1.0.5.10 (Wunsch mit Bild: "hinter den Informationen einen transparenten
-- Balken, damit man es besser lesen kann"): eigene Deckkraft, nicht mehr die
-- des Chats - ueber der Minikarte hatte die Zeile sonst keinen Grund.
function CH.PaintInfoBg()
    local k = info and info.kachel
    if not k then return end
    local a = (tonumber(Opt("infoBgAlpha")) or 60) / 100
    k:SetShown(a > 0)
    if a > 0 then k:SetAlpha(a) end
end

local function BuildInfoBar()
    local cf = _G.ChatFrame1
    if type(cf) ~= "table" then return end
    if not info then
        info = CreateFrame("Frame", "WeintCodexChatInfo", UIParent)
        info.kachel = K.Kachel(info, { shadow = 6 })
        CH.infoFrame = info
        CH.PaintInfoBg()
        -- 1.0.5.7: nie ToggleAllBags() des Spiels aus Addon-Code (machte den
        -- Zustand der Taschen "tainted", danach Verkaufen gesperrt). Nur die
        -- WeintCodex-Taschen; ohne sie oeffnet die Taste B.
        local function Bags()
            local BGm = WeintCodex.UIBags
            if BGm and BGm.Toggle and K.IsActive("bags") then BGm.Toggle() end
        end
        info.clock = InfoCell(info, function() if _G.ToggleCalendar then pcall(_G.ToggleCalendar) end end, "Kalender")
        -- 6.26.0.0: Maus darauf - Einnahmen/Ausgaben der Sitzung und das
        -- Gold aller Charaktere (ui/inventory.lua).
        info.money = InfoCell(info, Bags, function(tt)
            local IV = WeintCodex.UIInventory
            if IV and IV.MoneyTooltip then IV.MoneyTooltip(tt)
            else tt:SetText("Taschen öffnen", 1, 1, 1) tt:Show() end
        end)
        info.bags = InfoCell(info, Bags, "Freie Taschenplätze")
        info.dur = InfoCell(info, nil, "Niedrigste Haltbarkeit deiner Ausrüstung")
        info.fps = InfoCell(info, nil, "Bildrate")
        info.ms = InfoCell(info, nil, "Latenz (Welt)")
        info.coords = InfoCell(info, function()
            -- 1.0.3.7 (Fehlerbericht: "Blockiert: SetPassThroughButtons" beim
            -- Oeffnen der Karte, 48x): im Kampf oeffnet ein Addon die Weltkarte
            -- nicht - ihr Aufbau laeuft dann als Addon-Code und wird gesperrt.
            if K.InCombat() then return end
            -- 1.0.6.7: nur noch der Notweg (kein Kartenknopf des Spiels) -
            -- sonst klickt der Makroknopf darueber den Knopf des Spiels.
            if info.coords and info.coords._mapOverlay then return end
            if _G.ToggleWorldMap then pcall(_G.ToggleWorldMap) end
            if K.MapOpenedByUs then K.MapOpenedByUs("Klick auf die Koordinaten (direkt geöffnet)") end
        end, "Deine Lage im Gebiet – Klick: Karte")
        if WeintCodex.AttachMapToggle then
            K.AfterCombat(function() pcall(WeintCodex.AttachMapToggle, info.coords) end)
        end
        info.guild = InfoCell(info, function() if _G.ToggleGuildFrame then pcall(_G.ToggleGuildFrame) end end, "Gildenmitglieder online – Klick: Gilde")
        local acc = 0
        info:SetScript("OnUpdate", K.Measured("Chat-Infozeile", function(_, el)
            acc = acc + (el or 0)
            if acc < 1 then return end
            acc = 0
            CH.UpdateInfoBar(true)
            -- 6.26.5.0 (Beta-Test: "beim Einloggen ist die untere Leiste
            -- manchmal weg, bis ich zweimal Enter druecke"): beim Einloggen
            -- hat die Eingabezeile kurz den Fokus, und das Ende davon meldet
            -- der Client nicht immer. Einmal je Sekunde nachsehen, ob die
            -- Zeile wirklich noch geschrieben wird.
            CH.UpdateEditState()
        end))
        for _, e in ipairs({ "PLAYER_MONEY", "BAG_UPDATE_DELAYED", "UPDATE_INVENTORY_DURABILITY", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA",
            "GUILD_ROSTER_UPDATE" }) do
            pcall(info.RegisterEvent, info, e)
        end
        info:SetScript("OnEvent", K.Measured("Chat-Infozeile", function() CH.UpdateInfoBar() end))
        -- Die Eingabezeile ersetzt sie beim Schreiben (CH.UpdateEditState).
        CH.HookEdit(_G.ChatFrame1EditBox)
    end
    info:ClearAllPoints()
    local mm = _G.Minimap
    if Opt("infoPlace") == "minimapTop" and type(mm) == "table" then
        -- 1.0.5.6 (Wunsch mit Bild): ueber der Minikarte, so breit wie sie.
        info:SetPoint("BOTTOMLEFT", mm, "TOPLEFT", 0, 6)
        info:SetPoint("BOTTOMRIGHT", mm, "TOPRIGHT", 0, 6)
        info:SetFrameStrata(mm:GetFrameStrata() or "LOW")
    elseif Opt("infoPlace") == "minimap" and type(mm) == "table" then
        -- Unter der Minikarte, so breit wie sie.
        info:SetPoint("TOPLEFT", mm, "BOTTOMLEFT", 0, -6)
        info:SetPoint("TOPRIGHT", mm, "BOTTOMRIGHT", 0, -6)
        info:SetFrameStrata(mm:GetFrameStrata() or "LOW")
    else
        info:SetPoint("TOPLEFT", cf, "BOTTOMLEFT", -PAD, -PAD - 2)
        info:SetPoint("TOPRIGHT", cf, "BOTTOMRIGHT", PAD, -PAD - 2)
        info:SetFrameStrata(cf:GetFrameStrata() or "LOW")
    end
    info:SetHeight(INFO_H)
    info:Show()
    CH.UpdateEditState()
    CH.UpdateInfoBar()
end
CH.info = function() return info end

--------------------------------------------------
-- Nachsehen: /wcui chat
--------------------------------------------------
-- Im Beta-Client blieben die Reiter in drei Fassungen unsichtbar, und die
-- Knoepfe standen links statt in der Reiterzeile - die Annahmen ueber den
-- Chat dieses Clients stimmen nicht. Diese Zeilen sagen, was wirklich da
-- ist: Reiter, ihr Elternrahmen, Deckkraft, Stufe, Lage.

local Describe = K.Describe
CH.Describe = Describe

function CH.Inspect()
    local out = {}
    local cf = _G.ChatFrame1
    out[#out + 1] = "Chatfenster 1: " .. Describe(cf)
    local d = cf and done[cf]
    out[#out + 1] = "Unsere Fläche: " .. (d and d.back and Describe(d.back) or "fehlt")
    local tab = _G.ChatFrame1Tab
    out[#out + 1] = "Reiter 1: " .. Describe(tab)
    if type(tab) == "table" then
        local fs = tab.Text
        if type(fs) ~= "table" and tab.GetFontString then fs = tab:GetFontString() end
        if type(fs) ~= "table" then fs = nil end
        local text = fs and fs.GetText and K.Plain(fs:GetText())
        out[#out + 1] = "Reiter 1 Text: " .. tostring(text) .. " · Schrift " .. (fs and Describe(fs) or "fehlt")
        if fs and fs.GetTextColor then
            local ok, r, g, b, a = pcall(fs.GetTextColor, fs)
            if ok then
                out[#out + 1] = string.format("Reiter 1 Textfarbe: %.2f %.2f %.2f %.2f",
                    K.Plain(r) or -1, K.Plain(g) or -1, K.Plain(b) or -1, K.Plain(a) or -1)
            end
        end
        -- Eine laufende Blendanimation aendert, was man sieht, aber nicht
        -- GetAlpha - und eine beschneidende Andockleiste versteckt Reiter,
        -- die IsVisible fuer sichtbar haelt.
        local function Anims(f)
            if not (f and f.GetAnimationGroups) then return "keine Abfrage" end
            local ok, groups = pcall(function() return { f:GetAnimationGroups() } end)
            if not ok then return "nicht lesbar" end
            local n, playing = 0, 0
            for _, g in ipairs(groups) do
                n = n + 1
                if g.IsPlaying and K.Bool(g:IsPlaying(), false) then playing = playing + 1 end
            end
            return string.format("%d, davon laufend %d", n, playing)
        end
        out[#out + 1] = "Reiter 1 Animationen: " .. Anims(tab) .. " · Text: " .. Anims(fs)
        local dock = _G.GeneralDockManager
        local function Clips(f)
            if not (f and f.DoesClipChildren) then return "?" end
            local ok, v = pcall(f.DoesClipChildren, f)
            return ok and tostring(K.Bool(v, false)) or "?"
        end
        out[#out + 1] = "Beschneidet: Andockleiste " .. Clips(dock) .. ", Chatfenster " .. Clips(cf)
            .. ", Reiter-Elternrahmen " .. Clips(tab.GetParent and tab:GetParent())
        local b = K.Plain(tab.GetBottom and tab:GetBottom())
        local r = K.Plain(tab.GetRight and tab:GetRight())
        out[#out + 1] = "Reiter 1 unten " .. tostring(b) .. ", rechts " .. tostring(r)
            .. " · Andockleiste unten " .. tostring(dock and K.Plain(dock:GetBottom()))
    end
    for i = 2, 4 do
        local t = _G["ChatFrame" .. i .. "Tab"]
        if type(t) == "table" then out[#out + 1] = "Reiter " .. i .. ": " .. Describe(t) end
    end
    out[#out + 1] = "Andockleiste: " .. Describe(_G.GeneralDockManager)
    for _, n in ipairs(COLUMN_BUTTONS) do
        if type(_G[n]) == "table" then out[#out + 1] = n .. ": " .. Describe(_G[n]) end
    end
    out[#out + 1] = "Knopfleiste des Spiels: " .. Describe(d and d.buttonFrame)
    local eb = _G.ChatFrame1EditBox
    out[#out + 1] = "Eingabezeile: " .. Describe(eb)
    out[#out + 1] = "Infozeile: " .. (info and Describe(info) or "nicht angelegt")
    return out
end

-- 1.0.3.3 (Spielerwunsch: "wie im Standard UI blinkt der Reiter, wenn im
-- Gildenchat neue Nachrichten sind"): das Spiel ruft FCF_StartAlertFlash
-- fuer ein Fenster, das nicht gewaehlt ist, und FCF_StopAlertFlash beim
-- Anklicken. Sein eigenes Leuchten ist auf den flachen Reitern kaum zu
-- sehen (oder fehlt, wenn tab.glow anders heisst) - deshalb ein eigenes,
-- nur Haken, kein Eingriff in den Chatcode.
function CH.Alert(cf, on)
    local d = done[cf]
    if not d or not d.alert then return end
    on = on and Opt("flatTabs") and cf ~= CurrentFrame()
    d.alert:SetShown(on and true or false)
    if d.alertAnim then
        if on then d.alertAnim:Play() else d.alertAnim:Stop() end
    end
end
local alertHooked = false
function CH.HookAlerts()
    if alertHooked or not _G.hooksecurefunc then return end
    alertHooked = true
    if type(_G.FCF_StartAlertFlash) == "function" then
        _G.hooksecurefunc("FCF_StartAlertFlash", function(cf) CH.Alert(cf, true) end)
    end
    if type(_G.FCF_StopAlertFlash) == "function" then
        _G.hooksecurefunc("FCF_StopAlertFlash", function(cf) CH.Alert(cf, false) end)
    end
end

-- Rechtsklick in den Text eines Chatfensters: Eingabe an die Gilde.
-- Links (Namen, Gegenstaende) behalten ihr eigenes Rechtsklickmenue - die
-- laufen ueber OnHyperlinkClick, nicht ueber OnMouseUp.
local rightHooked = {}
function CH.RightGuild(cf, button)
    if button ~= "RightButton" or not Opt("rightGuild") then return false end
    if not (_G.IsInGuild and _G.IsInGuild()) then return false end
    local open = (_G.ChatFrameUtil and _G.ChatFrameUtil.OpenChat) or _G.ChatFrame_OpenChat
    if not open then return false end
    return K.ChatTouch("Rechtsklick: an die Gilde", open, "/g ", cf) and true or false
end
function CH.HookRightGuild(cf)
    if type(cf) ~= "table" or rightHooked[cf] or not cf.HookScript then return end
    rightHooked[cf] = true
    pcall(cf.HookScript, cf, "OnMouseUp", function(self, button) CH.RightGuild(self, button) end)
end

local function ApplyAll()
    CH.HookAlerts()
    for i = 1, (_G.NUM_CHAT_WINDOWS or 10) do
        local cf = _G["ChatFrame" .. i]
        local d = SkinFrame(cf)
        if d then ApplyFrame(cf, d) end
        CH.HookRightGuild(cf)
    end
    local mode = Opt("buttons")
    if mode == "hide" then
        for _, n in ipairs(COLUMN_BUTTONS) do K.HideBlizzard(n, true) end
    elseif mode == "column" then
        K.AfterCombat(LayoutColumn)
    elseif mode == "tabrow" then
        K.AfterCombat(LayoutTabRow)
        CH.WatchMouse()
    end
    if Opt("infoBar") then BuildInfoBar() elseif info then info:Hide() end
    -- Reiter sichtbar lassen: das Spiel blendet sie nach ein paar Sekunden
    -- ohne Maus auf diese Werte ab. Nur Zahlen, die sein Chatcode liest.
    if Opt("tabsVisible") then
        _G.CHAT_FRAME_TAB_SELECTED_NOMOUSE_ALPHA = 1
        _G.CHAT_FRAME_TAB_NORMAL_NOMOUSE_ALPHA = 0.75
        _G.CHAT_FRAME_TAB_ALERTING_NOMOUSE_ALPHA = 1
    end
    for _, d in pairs(done) do
        if d.tab then KeepTabVisible(d.tab) CH.HookTabClick(d.tab) end
        if d.edit then CH.HookEdit(d.edit) end
    end
    if Opt("flatTabs") then RaiseDock() end
    UpdateTabs()
    CH.UpdateInfoBar()
    CH.UpdateEditState()
end
CH.ApplyAll = ApplyAll

-- Die Eingabezeile erst beim Schreiben (Beta-Test 6.3.2.0: "soll erst
-- kommen, wenn man auf Enter drueckt"). 6.3.2.0 stellte dafuer den
-- Chatstil des Spiels um (CVar chatStyle) - im Beta-Client ohne Wirkung:
-- die inaktive Zeile stand weiter halbdurchsichtig da (so zeigt sie der
-- klassische Stil). Jetzt nur Deckkraft: nicht geschrieben = 0, beim
-- Schreiben = 1. Gezeigt und verborgen wird sie weiter vom Spiel - sie
-- traegt geschuetzte Befehle (/cast, /target), daran dreht kein Addon.
-- Die Infozeile darunter ist sichtbar, solange nicht geschrieben wird.
local editGuard, editHooked = false, {}
local function Writing(eb)
    return K.Bool(eb:IsShown(), false) and K.Bool(eb.HasFocus and eb:HasFocus(), false)
end
CH.Writing = Writing

local editFaded = {}
function CH.UpdateEditState()
    for eb in pairs(editHooked) do
        local writing = Writing(eb)
        editGuard = true
        if Opt("editOnEnter") then
            eb:SetAlpha(writing and 1 or 0)
        elseif editFaded[eb] then
            eb:SetAlpha(1)
        end
        editFaded[eb] = Opt("editOnEnter") or nil
        editGuard = false
    end
    if info and Opt("infoBar") and not CH.InfoAtChat() then info:SetAlpha(1) end
    if info and CH.InfoAtChat() then
        local eb = _G.ChatFrame1EditBox
        local covered
        if type(eb) ~= "table" then
            covered = false
        elseif Opt("editOnEnter") then
            covered = Writing(eb)
        else
            covered = K.Bool(eb:IsShown(), false)
        end
        info:SetAlpha(covered and 0 or 1)
        -- 6.26.2.0 (Beta-Test: "mit der Maus ueber das Gold passiert gar
        -- nichts"): die Eingabezeile liegt an derselben Stelle, unsichtbar
        -- (Deckkraft 0), und fing die Maus ab - kein Tooltip, kein Klick.
        -- Solange die Infozeile zu sehen ist, nimmt die Zeile keine Maus.
        if type(eb) == "table" and eb.EnableMouse then
            pcall(eb.EnableMouse, eb, covered and true or false)
            CH.editMouse = covered and true or false
        end
    end
end

-- 1.1.11.4 (Meldung einer Spielerin, im Stream nachgestellt, auch ohne
-- andere Addons, ohne Fehlermeldung: "/p getippt, Shift+Linksklick auf ein
-- Item - die Eingabe schliesst sich, kein Link"). Bei allen anderen klappt
-- es; die Ursache bei ihr ist nicht gefunden. Statt zu raten faengt
-- WeintCodex den Fall auf: schliesst sich die Chatzeile des Spiels und kommt
-- kurz danach (CH.LINK_RESCUE) ein Link, oeffnet WeintCodex die Zeile mit
-- derselben Art (/p, /g, /w Name ...) und dem Getippten wieder und setzt den
-- Link ein. Mit Enter oder Escape geschlossen = gewollt, nichts passiert.
-- Nie im Kampf, nie wenn eine andere Eingabe den Fokus hat.
--
-- 1.1.11.5 (Rueckmeldung: "hat einmal geklappt, danach nicht mehr - die
-- Zeile schliesst sich kurz und oeffnet dann leer"): 1.1.11.4 nahm den Text
-- nur, solange die Zeile den Fokus hatte - kam der Link in die schon
-- fokuslose Zeile, fehlte er im Gemerkten, und die Zeile ging leer wieder
-- auf. Jetzt:
--   * der Link wird fuer sich gemerkt (CH.lastLink) und beim Oeffnen
--     angehaengt, wenn er nicht schon im Text steht;
--   * jeder Link in die Chatzeile wird nach CH.VERIFY s nachgeprueft (Zeile
--     offen, Link drin?) - wenn nicht, ein zweiter Versuch (CH.TRIES);
--   * scheitert auch der, kommt das Fehlerfenster mit "Melden", samt
--     Protokoll der letzten Sekunden (CH.Log): wer den Fokus nahm, was unter
--     der Maus lag, die Aufrufkette, wenn Lua-Code die Zeile schloss;
--   * schliesst sich die Zeile bei gedrueckter Umschalt- und Maustaste und
--     kommt gar kein Link, ebenso gemeldet;
--   * /wcui pruefen zeigt Zaehler und Protokoll (Pruefung "Chat: Verlinken").
CH.LINK_RESCUE = 0.8
CH.VERIFY = 0.15
CH.TRIES = 2
CH.LOG_MAX = 40
CH.SLASH = { SAY = "/s ", YELL = "/y ", PARTY = "/p ", RAID = "/ra ", GUILD = "/g ", OFFICER = "/o ",
             INSTANCE_CHAT = "/i ", RAID_WARNING = "/rw " }
CH.stats = { rescues = 0, verified = 0, failed = 0, closedShift = 0, links = 0 }
CH.log = {}
local live = {}       -- je Zeile: was gerade geschrieben wird { kind, tell, chan, text }
local function ActiveEdit()
    local util = _G.ChatFrameUtil
    local f = (type(util) == "table" and util.GetActiveWindow) or _G.ChatEdit_GetActiveWindow
    if type(f) ~= "function" then return nil end
    local ok, eb = pcall(f)
    return ok and type(eb) == "table" and eb or nil
end
CH.ActiveEdit = ActiveEdit
local function Now()
    local t = _G.GetTime and K.Plain(_G.GetTime())
    return type(t) == "number" and t or 0
end
local function Name(f)
    if type(f) ~= "table" then return "nichts" end
    local ok, n = pcall(f.GetName, f)
    n = ok and K.Plain(n) or nil
    if type(n) == "string" and n ~= "" then return n end
    local ok2, ot = pcall(f.GetObjectType, f)
    return "(" .. tostring(ok2 and K.Plain(ot) or "?") .. ")"
end
local function Down(fn, arg)
    if type(fn) ~= "function" then return false end
    local ok, v = pcall(fn, arg)
    return ok and K.Bool(v, false) or false
end
local function Shift() return Down(_G.IsShiftKeyDown) end
local function MouseDown() return Down(_G.IsMouseButtonDown, "LeftButton") or Down(_G.IsMouseButtonDown, "RightButton") end
local function KeyFocus()
    local f = _G.GetCurrentKeyBoardFocus
    if type(f) ~= "function" then return nil end
    local ok, kb = pcall(f)
    return ok and type(kb) == "table" and kb or nil
end
local function TextOf(eb)
    local t = eb and eb.GetText and K.Plain(eb:GetText())
    return type(t) == "string" and t or nil
end
local function Has(text, link)
    return type(text) == "string" and type(link) == "string" and text:find(link, 1, true) ~= nil
end

-- Protokoll: Zeit seit dem Laden und eine Zeile Text (nur Namen von
-- Rahmen, Art der Zeile, Laengen - nie, was jemand schreibt).
function CH.Log(text)
    local l = CH.log
    l[#l + 1] = string.format("%8.2f  %s", Now(), tostring(text):sub(1, 160))
    while #l > CH.LOG_MAX do table.remove(l, 1) end
end
function CH.LogLines(n)
    local out, l = {}, CH.log
    for i = math.max(1, #l - (n or CH.LOG_MAX) + 1), #l do out[#out + 1] = l[i] end
    return out
end
-- Wer hat die Zeile geschlossen? Lua-Code, der ClearFocus/SetFocus ruft,
-- steht in der Aufrufkette; ein Klick des Spiels nicht (dann leer).
function CH.Culprit()
    if type(_G.debugstack) ~= "function" then return "" end
    local ok, st = pcall(_G.debugstack, 2, 14, 0)
    if not ok or type(st) ~= "string" then return "" end
    local parts = {}
    for line in st:gmatch("[^\n]+") do
        local where = line:match("[Ii]nterface[/\\]([^\"%]]-:%d+)") or line:match("AddOns[/\\]([^\"%]]-:%d+)")
        if where and not where:find("ui[/\\]chat%.lua") then
            parts[#parts + 1] = where
            if #parts >= 4 then break end
        end
    end
    return table.concat(parts, " < ")
end

function CH.Prefix(kind, tell, chan)
    if CH.SLASH[kind] then return CH.SLASH[kind] end
    if (kind == "WHISPER" or kind == "BN_WHISPER") and type(tell) == "string" and tell ~= "" then return "/w " .. tell .. " " end
    if kind == "CHANNEL" and tonumber(chan) then return "/" .. math.floor(tonumber(chan)) .. " " end
    return nil
end

-- Mitschreiben, solange die Zeile die aktive ist (mit oder ohne Fokus -
-- ein Link kann in die schon fokuslose Zeile kommen). Beim Schliessen
-- leert das Spiel sie erst, wenn sie nicht mehr aktiv ist: das bleibt aussen vor.
function CH.NoteEdit(eb)
    if K.InCombat() then return end
    local focused = eb.HasFocus and K.Bool(eb:HasFocus(), false)
    if not focused and ActiveEdit() ~= eb then return end
    local text = TextOf(eb)
    -- Ohne Fokus nur dazu (ein Link kam an), nie geleert: beim Schliessen
    -- leert das Spiel die Zeile, das Getippte soll bleiben.
    if not focused and (text == nil or text == "") then return end
    local st = live[eb] or {}
    live[eb] = st
    st.kind = eb.GetAttribute and K.Plain(eb:GetAttribute("chatType")) or nil
    st.tell = eb.GetAttribute and K.Plain(eb:GetAttribute("tellTarget")) or nil
    st.chan = eb.GetAttribute and K.Plain(eb:GetAttribute("channelTarget")) or nil
    st.text = text or st.text or ""
end

-- Die Zeile wieder oeffnen: Art, Getipptes, Link (falls noch nicht drin).
function CH.Reopen(c, link)
    if K.InCombat() then CH.Log("Rettung: im Kampf, nichts getan") return false end
    if ActiveEdit() then return false end
    local kb = KeyFocus()
    if kb then CH.Log("Rettung: Tastatur bei " .. Name(kb) .. ", nichts getan") return false end
    local prefix = CH.Prefix(c.kind, c.tell, c.chan)
    local open = (_G.ChatFrameUtil and _G.ChatFrameUtil.OpenChat) or _G.ChatFrame_OpenChat
    if not (prefix and open) then CH.Log("Rettung: Art " .. tostring(c.kind) .. " unbekannt") return false end
    CH.rescuedAt = Now()
    -- 1.1.12.1: Battle.net-Fluestern wie das Spiel selbst (ChatFrame_ReplyTell)
    -- ueber den Namen des Kontos, nicht als "/w Name".
    local bnTell = (_G.ChatFrameUtil and _G.ChatFrameUtil.SendBNetTell) or _G.ChatFrame_SendBNetTell
    local okOpen, err
    if c.kind == "BN_WHISPER" and bnTell and type(c.tell) == "string" and c.tell ~= "" then
        okOpen, err = K.ChatTouch("Link-Rettung", bnTell, c.tell)
    else
        okOpen, err = K.ChatTouch("Link-Rettung", open, prefix, c.frame)
    end
    if not okOpen then CH.Log("Rettung: Öffnen gescheitert: " .. tostring(err)) return false end
    local eb = ActiveEdit()
    if not (eb and eb.Insert) then CH.Log("Rettung: geöffnet, aber keine aktive Zeile") return false end
    local text = c.text or ""
    if type(link) == "string" and link ~= "" and not Has(text, link) then text = text .. link end
    text = K.ChatSafe(text, K.CHAT_MAX)
    if text ~= "" then pcall(eb.Insert, eb, text) end
    CH.stats.rescues = CH.stats.rescues + 1
    CH.Log(string.format("Rettung: Zeile (%s) geöffnet, %d Zeichen eingesetzt%s", tostring(c.kind), #text,
        Has(text, link) and ", Link drin" or ""))
    return true
end

-- Fehlerfenster mit "Melden" (ui/errors.lua) - einmal je Sitzung je Anlass.
function CH.Fail(reason)
    CH.stats.failed = CH.stats.failed + 1
    CH.Log("GESCHEITERT: " .. reason)
    local ER = WeintCodex.UIErrors
    if not (ER and ER.Record and ER.Announce) then return false end
    local lines = { "Chat-Verlinken, Protokoll (Sekunden seit dem Laden):" }
    for _, l in ipairs(CH.LogLines(20)) do lines[#lines + 1] = "  " .. l end
    lines[#lines + 1] = string.format("Zähler: %d Links, %d gerettet, %d geprüft ok, %d gescheitert, %d mit Umschalt geschlossen",
        CH.stats.links, CH.stats.rescues, CH.stats.verified, CH.stats.failed, CH.stats.closedShift)
    lines[#lines + 1] = "Chatstil " .. tostring(_G.GetCVar and K.Plain(_G.GetCVar("chatStyle")))
        .. " · Erst mit Enter zeigen " .. tostring(Opt("editOnEnter"))
    local ok, e = pcall(ER.Record, "lua", "Chat: " .. reason, "", table.concat(lines, "\n"))
    if ok and e then pcall(ER.Announce, e) end
    return ok
end

-- Nach CH.VERIFY s: steht der Link in einer offenen Zeile?
function CH.Verify(link, tries)
    local t = _G.C_Timer
    if not (t and t.After) then return end
    local at = CH.linkAt
    t.After(CH.VERIFY, function()
        if CH.linkAt ~= at then return end                    -- neuer Link, der prueft selbst
        if (CH.sentAt or -10) >= at then CH.stats.verified = CH.stats.verified + 1 return end
        local eb = ActiveEdit()
        local text = TextOf(eb)
        if eb and Has(text, link) then
            CH.stats.verified = CH.stats.verified + 1
            CH.Log("Prüfung: Link steht in " .. Name(eb))
            return
        end
        if eb and type(text) ~= "string" then CH.Log("Prüfung: Text nicht lesbar – unbekannt, kein Fehler") return end
        CH.Log(eb and ("Prüfung: Zeile offen, Link fehlt (" .. #text .. " Zeichen)") or "Prüfung: keine Zeile offen")
        if K.InCombat() then return end
        if tries >= CH.TRIES then
            CH.Fail("Link verloren – die Chatzeile schließt sich beim Verlinken, auch nach " .. CH.TRIES .. " Versuchen")
            return
        end
        local c = CH.closed or CH.lastState
        if eb and eb.Insert then
            if not K.ChatSendable(link) then CH.Log("Prüfung: Link nicht sendbar – nicht nachgetragen") return end
            K.ChatTouch("Link nachgetragen", eb.Insert, eb, link)
            CH.Log("Prüfung: Link nachgetragen")
        elseif not (c and CH.Reopen(c, link)) then
            CH.Fail("Link verloren – die Chatzeile ließ sich nicht wieder öffnen")
            return
        end
        CH.closed = nil
        CH.Verify(link, tries + 1)
    end)
end

function CH.OnClosed(eb)
    local st = live[eb]
    live[eb] = nil
    if K.InCombat() then CH.closed = nil return end
    local shift, mouse = Shift(), MouseDown()
    local ER = WeintCodex.UIErrors
    local under = (ER and ER.MouseChain and ER.MouseChain()) or "?"
    local culprit = CH.Culprit()
    CH.Log(string.format("Zeile zu: %s, Umschalt %s, Maus %s, Tastatur bei %s, unter der Maus %s%s",
        Name(eb), shift and "ja" or "nein", mouse and "ja" or "nein", Name(KeyFocus()), under,
        culprit ~= "" and (", Aufruf " .. culprit) or ""))
    -- Klick in die Spielwelt schliesst die Zeile mit Absicht - kein Fall.
    local onWorld = under:find("^nichts") or under:find("^WorldFrame")
    if not st then CH.closed = nil return end
    st.at, st.eb, st.frame = Now(), eb, eb.chatFrame
    CH.closed, CH.lastState = st, st
    -- Beim Shift-Klick geschlossen: kommt kein Link, ist genau ihr Fall -
    -- melden (das Spiel hat dann gar nicht verlinkt).
    if shift and mouse and not onWorld then
        CH.stats.closedShift = CH.stats.closedShift + 1
        local t = _G.C_Timer
        if t and t.After then
            t.After(CH.LINK_RESCUE, function()
                if CH.closed == st and (CH.linkAt or -10) < st.at and (CH.sentAt or -10) < st.at and not ActiveEdit() then
                    CH.Fail("Chatzeile beim Shift-Klick geschlossen, es kam kein Link an")
                end
            end)
        end
    end
end

-- Mit Enter gesendet oder mit Escape verworfen: gewollt geschlossen.
function CH.OnSent(eb)
    live[eb] = nil
    CH.sentAt = Now()
    if CH.closed and CH.closed.eb == eb then CH.closed = nil end
end

-- 1.1.16.3 (Fehlerbericht: "SendChatMessage(): Invalid escape code in chat
-- message", Lua Taint: WeintCodex, beim Enter in der Chatzeile, mit einem
-- Leveling-Addon daneben): die Rettung setzte JEDEN Link ein, den jemand an
-- die Chatzeile gab - auch einen, den der Server nicht annimmt (Farbe ohne
-- Link, Bild, halber Link). Von WeintCodex eingesetzt, galt der Fehler beim
-- Senden als seiner. Jetzt: nur Links, die so gesendet werden koennen
-- (K.ChatSendable); alles andere laesst WeintCodex in Ruhe - kein
-- Nachtragen, kein Wiederoeffnen. Und was es einsetzt, geht durch
-- K.ChatSafe.
function CH.OnLink(link)
    if type(link) ~= "string" or link == "" then return end
    if not K.ChatSendable(link) then
        -- Ein Link kam an (kein "Shift-Klick ohne Link"), nur kein sendbarer.
        CH.lastLink, CH.linkAt, CH.closed = link, Now(), nil
        CH.stats.unsendable = (CH.stats.unsendable or 0) + 1
        CH.Log("Link: so nicht sendbar – WeintCodex setzt nichts ein")
        return
    end
    local now = Now()
    if CH.linkAt == now and CH.lastLink == link then return end   -- beide Haken, ein Link
    local eb, c = ActiveEdit(), CH.closed
    local recent = c and now - c.at <= CH.LINK_RESCUE
    if not eb and not recent then return end                      -- Link woanders hin (Suche, Messenger ...)
    CH.lastLink, CH.linkAt = link, now
    CH.stats.links = CH.stats.links + 1
    CH.Log(string.format("Link: Zeile %s, Tastatur bei %s, Umschalt %s", eb and Name(eb) or "zu",
        Name(KeyFocus()), Shift() and "ja" or "nein"))
    if not eb then
        CH.closed = nil
        if not CH.Reopen(c, link) then
            if not K.InCombat() and not KeyFocus() then CH.Fail("Link verloren – die Chatzeile war schon zu und ging nicht wieder auf") end
            return
        end
    end
    CH.Verify(link, 1)
end

function CH.HookEdit(eb)
    if type(eb) ~= "table" or editHooked[eb] or not eb.HookScript then return end
    editHooked[eb] = true
    for _, s in ipairs({ "OnShow", "OnHide", "OnEditFocusGained", "OnEditFocusLost" }) do
        pcall(eb.HookScript, eb, s, function() CH.UpdateEditState() end)
    end
    pcall(eb.HookScript, eb, "OnEditFocusGained", function(self) CH.closed = nil CH.NoteEdit(self) K.ChatTaintNote("Zeile geöffnet", self) end)
    pcall(eb.HookScript, eb, "OnTextChanged", function(self) CH.NoteEdit(self) end)
    pcall(eb.HookScript, eb, "OnEditFocusLost", function(self) CH.OnClosed(self) K.ChatTaintNote("Zeile geschlossen", self) end)
    for _, s in ipairs({ "OnEnterPressed", "OnEscapePressed" }) do
        pcall(eb.HookScript, eb, s, CH.OnSent)
    end
    -- Das Spiel setzt die Deckkraft der Zeile selbst (klassisch: 0,35,
    -- wenn nicht geschrieben wird) - danach gilt wieder unsere.
    if _G.hooksecurefunc then
        _G.hooksecurefunc(eb, "SetAlpha", function(self)
            if editGuard or not Opt("editOnEnter") or Writing(self) then return end
            editGuard = true
            self:SetAlpha(0)
            editGuard = false
        end)
    end
end

function CH.TakeFontSize(size)
    size = tonumber(K.Plain(size))
    if not size or size < 6 or size > 40 then return false end
    size = math.floor(size + 0.5)
    if Opt("fontSize") == size then return false end
    K.Set(KEY, "fontSize", size)
    pcall(ApplyAll)
    return true
end

local linkHooked = false
function CH.HookLinks()
    if linkHooked or not _G.hooksecurefunc then return end
    linkHooked = true
    if type(_G.ChatEdit_InsertLink) == "function" then pcall(_G.hooksecurefunc, "ChatEdit_InsertLink", CH.OnLink) end
    local CFU = _G.ChatFrameUtil
    if type(CFU) == "table" and type(CFU.InsertLink) == "function" then pcall(_G.hooksecurefunc, CFU, "InsertLink", CH.OnLink) end
    -- Shift-Klick auf einen Stapel oeffnet ohne Chatzeile das Teilen-Fenster;
    -- kam der Link gerade durch die Rettung an, gleich wieder zu (wie im
    -- Messenger: Hide, nie Cancel - das schriebe Felder aus Addon-Code).
    -- Protokoll: kam der Klick mit Taste ueberhaupt beim Spiel an?
    if type(_G.HandleModifiedItemClick) == "function" then
        pcall(_G.hooksecurefunc, "HandleModifiedItemClick", function(link)
            if CH.closed or ActiveEdit() then
                CH.Log("Klick mit Taste beim Spiel angekommen, Link " .. (type(K.Plain(link)) == "string" and "ja" or "nein"))
            end
        end)
    end
    local ssf = _G.StackSplitFrame
    if type(ssf) == "table" and ssf.HookScript then
        ssf:HookScript("OnShow", function(self)
            if CH.rescuedAt and Now() - CH.rescuedAt < 0.3 then self:Hide() end
        end)
    end
end

local function Enable()
    ApplyAll()
    CH.HookLinks()
    -- Fluesterfenster und neue Reiter legt das Spiel spaeter an.
    if _G.hooksecurefunc and _G.FCF_OpenTemporaryWindow then
        _G.hooksecurefunc("FCF_OpenTemporaryWindow", function() ApplyAll() end)
    end
    if _G.hooksecurefunc and _G.FCF_OpenNewWindow then
        _G.hooksecurefunc("FCF_OpenNewWindow", function() ApplyAll() end)
    end
    -- 1.0.5.6 (Fehlerbericht: "Schriftgroesse im Chat aendern springt nach
    -- einiger Zeit zurueck"): die Groesse aus dem Menue des Reiters setzte
    -- das Spiel, wir beim naechsten Anlegen (Fluesterfenster, neuer Reiter)
    -- wieder unsere. Jetzt gilt die gewaehlte als unsere Einstellung.
    if _G.hooksecurefunc and _G.FCF_SetChatWindowFontSize then
        _G.hooksecurefunc("FCF_SetChatWindowFontSize", function(self, cf, size)
            size = size or (type(self) == "table" and self.value) or nil
            if not size and type(cf) == "table" and cf.GetFont then size = select(2, cf:GetFont()) end
            CH.TakeFontSize(size)
        end)
    end
    -- Reiterwechsel: das Spiel faerbt die Reiter selbst neu, danach wir.
    for _, fn in ipairs({ "FCF_Tab_OnClick", "FCFDock_SelectWindow", "FCFTab_UpdateColors" }) do
        if _G.hooksecurefunc and _G[fn] then _G.hooksecurefunc(fn, UpdateTabs) end
    end
end

local function px(v) return string.format("%d px", v) end

-- Uhrzeit vor jeder Nachricht (1.1.53.0). WeintCodex schreibt keine
-- Nachricht um: das Spiel setzt die Zeit selbst davor, hier wird nur seine
-- Einstellung gestellt (showTimestamps) und beim Ausschalten zurueckgegeben.
-- Wer im Spiel schon eine Anzeige gewaehlt hat, behaelt sie bei "hm".
CH.STAMPS = { hm = { "TIMESTAMP_FORMAT_HHMM_24HR", "%H:%M " }, hms = { "TIMESTAMP_FORMAT_HHMMSS_24HR", "%H:%M:%S " } }
function CH.ApplyStamps()
    local PF = WeintCodex.UIProfile
    if not PF then return nil end
    local want = CH.STAMPS[K.Get(KEY, "stamps")]
    if PF.Record("showTimestamps") then PF.Release("showTimestamps") end
    if not want then return "game" end
    local now = PF.GetCVar("showTimestamps")
    if now == nil then return nil end
    if K.Get(KEY, "stamps") == "hm" and now ~= "none" and now ~= "" then return "own" end
    local fmt = _G[want[1]]
    return PF.SetCVar("showTimestamps", type(fmt) == "string" and fmt or want[2], KEY) and "set" or nil
end

K.Register({
    key = KEY, group = "ui", order = 45,
    title = "Chat",
    description = "Die Chatfenster im Stil von WeintCodex: eigene Schrift, ruhiger Grund, flache Reiter, schlichte Eingabezeile.",
    defaults = defaults,
    Enable = function() CH.ApplyStamps() return Enable() end,
    OnSetting = function(key)
        if not K.IsActive(KEY) then return end
        if key == "stamps" or key == nil then CH.ApplyStamps() end
        ApplyAll()
    end,
    pages = {
        { key = "allgemein", label = "Allgemein", build = function(B)
            B:Section("Fenster")
            B:Row({ type = "slider", label = "Schriftgröße", key = "fontSize", min = 9, max = 20, step = 1, format = px },
                  { type = "slider", label = "Deckkraft des Hintergrunds", key = "bgAlpha", min = 0, max = 100, step = 5,
                    format = function(v) return string.format("%d %%", v) end })
            B:Row({ type = "dropdown", label = "Schrift im Chat", key = "chatFont", items = {
                        { value = "game", text = "Wie im Spiel – alle Schriftzeichen" },
                        { value = "ui",   text = "Schrift der Oberfläche" } },
                    description = "Die Schrift der Oberfläche kennt keine kyrillischen und griechischen Buchstaben und keine Zeichen wie Herzen oder Sterne – solche Zeichen fehlen dann im Chat." },
                  { type = "dropdown", label = "Uhrzeit vor Nachrichten", key = "stamps", items = {
                        { value = "hm",   text = "Stunde und Minute" },
                        { value = "hms",  text = "Mit Sekunden" },
                        { value = "game", text = "Wie im Spiel eingestellt" } },
                    description = "Die Zeit setzt das Spiel selbst vor jede neue Nachricht. Hast du in seinen Optionen schon eine Anzeige gewählt, bleibt sie bei „Stunde und Minute“ stehen." })
            B:Row({ type = "dropdown", label = "Knöpfe des Spiels", key = "buttons", reload = true, items = {
                        { value = "tabrow", text = "Klein in der Reiterzeile" },
                        { value = "column", text = "In einer Spalte links" },
                        { value = "hide",   text = "Ausblenden" },
                        { value = "game",   text = "Wie im Spiel" } } },
                  { type = "toggle", label = "Rechtsklick schreibt an die Gilde", key = "rightGuild",
                    description = "Rechtsklick in ein Chatfenster öffnet die Eingabe gleich für den Gildenchat. Rechtsklick auf Namen und Links bleibt wie im Spiel. Ab Werk aus: danach kann „Antworten“ (R) im Kampf bis zum Neuladen scheitern." })
            B:Section("Infozeile und Eingabe")
            B:Row({ type = "toggle", label = "Infozeile", key = "infoBar",
                    description = "Uhrzeit, Gold, freie Taschenplätze, Haltbarkeit, Bildrate, Latenz und mehr – was genau, steht auf der Seite „Infozeile“." },
                  { type = "toggle", label = "Erst mit Enter zeigen", key = "editOnEnter",
                    description = "Die Zeile ist unsichtbar, bis du Enter drückst, und geht nach dem Abschicken wieder. Solange steht dort die Infozeile." })
            -- 6.10.1.0: Reiter, Bildlaufleiste und Lage der Eingabezeile zugeklappt.
            B:Advanced()
            B:Section("Reiter und Ränder")
            B:Row({ type = "toggle", label = "Flache Reiter", key = "flatTabs", reload = true },
                  { type = "toggle", label = "Reiter immer sichtbar", key = "tabsVisible", reload = true,
                    description = "Das Spiel blendet die Reiter aus, wenn die Maus nicht über dem Chat ist." })
            B:Row({ type = "toggle", label = "Bildlaufleiste ausblenden", key = "hideScrollBar", reload = true,
                    description = "Die Leiste und der Pfeil nach unten am rechten Rand. Blättern geht mit dem Mausrad." },
                  { type = "empty" })
            B:Section("Eingabezeile")
            B:Row({ type = "toggle", label = "Eingabezeile im WeintCodex-Stil", key = "editBoxSkin", reload = true },
                  { type = "toggle", label = "Über dem Chat statt darunter", key = "editBoxTop",
                    disabled = function() return not K.Get(KEY, "editBoxSkin") end })
            B:EndAdvanced()
            B:Section("Was es hier nicht gibt")
            B:Note("Kurze Kanalnamen und anklickbare Links bräuchten das Umschreiben jeder Nachricht. Auf dem neuen Client können Nachrichten im Kampf für Addons gesperrt sein, und ein Fehler dabei würde die Nachricht verschlucken.")
        end },
        { key = "info", label = "Infozeile", build = function(B)
            local off = function() return not K.Get(KEY, "infoBar") end
            B:Section("Wo")
            B:Row({ type = "dropdown", label = "Infozeile steht", key = "infoPlace", disabled = off, items = {
                        { value = "chat",    text = "Unter dem Chat" },
                        { value = "minimap", text = "Unter der Minikarte" },
                        { value = "minimapTop", text = "Über der Minikarte" } } },
                  { type = "slider", label = "Hintergrund der Infozeile", key = "infoBgAlpha", min = 0, max = 100, step = 5,
                    disabled = off, format = function(v) return string.format("%d %%", v) end })
            B:Note("Unter dem Chat legt sich die Eingabezeile beim Schreiben darüber. Unter der Minikarte bricht die Zeile um, wenn die Werte nicht nebeneinander passen.")
            B:Section("Was")
            local items = CH.INFO_ITEMS
            for i = 1, #items, 2 do
                local a, b = items[i], items[i + 1]
                B:Row({ type = "toggle", label = a.label, key = a.key, disabled = off },
                      b and { type = "toggle", label = b.label, key = b.key, disabled = off } or { type = "empty" })
            end
        end },
    },
})

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/chat.lua", function() return { done = done, tabClickHooked = tabClickHooked, rightHooked = rightHooked, editFaded = editFaded } end)
