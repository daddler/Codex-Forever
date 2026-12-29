--------------------------------------------------
-- WeintCodex :: Oberflaeche - Aktionsleisten
--------------------------------------------------
-- DIE KNOEPFE DES SPIELS IN DER SPRACHE VON WEINTCODEX - KEINE EIGENEN
-- LEISTEN. Das ist eine bewusste Grenze:
--
--   * Eigene Aktionsleisten brauchen fuers Umblaettern (Haltung,
--     Gestalt, Fahrzeug) "Secure Snippets". Dem Forever-Beta-Client fehlt
--     laut EllesmereUI der Uebersetzer dafuer (loadstring_untainted) -
--     dort laufen deren Leisten nur eingeschraenkt.
--   * Wo die Leisten STEHEN, bestimmt der Bearbeitungsmodus des Spiels -
--     es stapelt die unteren Leisten auch im Kampf neu, und ein fremder
--     Eingriff laesst genau diesen Aufruf blockieren (Beta-Test 6.3.0.5).
--     Seit 6.3.0.4 ordnet WeintCodex aber die KNOEPFE jeder Leiste selbst
--     an (Groesse, Abstand, Reihen, Anzahl) - nur ausserhalb des Kampfes,
--     an ihrer eigenen Leiste verankert. "Wer ordnet die Knoepfe:
--     Bearbeitungsmodus des Spiels" schaltet das ab.
--
-- Was bleibt, ist, was man sieht und was sicher ist: flache Knoepfe mit
-- 1-px-Rand statt der Steinrahmen, beschnittene Symbole, Tastenkuerzel
-- und Stapelzahl in der WeintCodex-Schrift, Makronamen wahlweise weg,
-- Symbol rot, wenn das Ziel ausser Reichweite ist, und die Greifen an den
-- Enden weg. Lage und Groesse: Bearbeitungsmodus des Spiels (Esc ->
-- Bearbeitungsmodus).
--
-- Texturen an geschuetzten Knoepfen umzufaerben ist erlaubt, auch im
-- Kampf; die Knoepfe selbst werden nie angefasst.
--
-- MIKROMENUE UND TASCHENLEISTE sind die Ausnahme vom "nicht verschieben":
-- keine geschuetzten Rahmen, und ihre Lage ist, was die Oberflaeche von
-- EllesmereUI ausmacht (Menue klein unten links, Taschen unten rechts).
-- Gesetzt wird nur, wenn der Bearbeitungsmodus des Spiels sie gerade
-- selbst angeordnet hat (danach per Haken) und nie im Kampf. Ob das den
-- Bearbeitungsmodus auf Forever unberuehrt laesst, ist nicht geprueft -
-- deshalb abschaltbar ("Wie im Spiel").
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIActionBars = {}

local AB = WeintCodex.UIActionBars
local K  = WeintCodex.UIKit
local KEY = "actionbars"

-- Die Leisten des Spiels, je mit ihren Knoepfen. `size`, `perRow`: die
-- Voreinstellung, wenn WeintCodex die Leiste anordnet (Leiste 4 und 5
-- stehen im Spiel senkrecht am rechten Rand - so bleiben sie).
local BAR_BUTTONS = {
    { bars = { "MainActionBar", "MainMenuBar" }, family = "ActionButton", n = 12, label = "Leiste 1", size = 40, perRow = 12 },
    { bars = { "MultiBarBottomLeft" }, family = "MultiBarBottomLeftButton", n = 12, label = "Leiste 2", size = 36, perRow = 12 },
    { bars = { "MultiBarBottomRight" }, family = "MultiBarBottomRightButton", n = 12, label = "Leiste 3", size = 36, perRow = 12 },
    { bars = { "MultiBarRight" }, family = "MultiBarRightButton", n = 12, label = "Leiste 4", size = 34, perRow = 1 },
    { bars = { "MultiBarLeft" }, family = "MultiBarLeftButton", n = 12, label = "Leiste 5", size = 34, perRow = 1 },
    { bars = { "MultiBar5" }, family = "MultiBar5Button", n = 12, label = "Leiste 6", size = 34, perRow = 12 },
    { bars = { "MultiBar6" }, family = "MultiBar6Button", n = 12, label = "Leiste 7", size = 34, perRow = 12 },
    { bars = { "MultiBar7" }, family = "MultiBar7Button", n = 12, label = "Leiste 8", size = 34, perRow = 12 },
    { bars = { "StanceBar" }, family = "StanceButton", n = 10, label = "Haltungen", size = 30, perRow = 10 },
    { bars = { "PetActionBar" }, family = "PetActionButton", n = 10, label = "Begleiter", size = 30, perRow = 10 },
}
AB.BARS = BAR_BUTTONS

local defaults = {
    border       = true,
    borderColor  = K.ColorDefault("plateBorder"),
    hotkeys      = true,
    hotkeySize   = 11,
    shortHotkeys = true,     -- "Maustaste 4" -> "M4", "s-1" -> "S1"
    -- Seit 6.3.0.0 (Beta-Test: "gefaellt mir noch gar nicht"): leere Plaetze
    -- weg statt Kaesten mit Tastenzahl, flache Hervorhebung, Schatten am
    -- Symbol, Abklingzahl in der WeintCodex-Schrift, kein Reichweitenpunkt.
    -- Seit 6.3.1.9 "faint": leere Plaetze sichtbar, aber zurueckgenommen
    -- (Beta-Test: "die einzelnen Tasten auch sehen, statt nur beim Ziehen").
    emptySlots   = "faint",  -- hide | faint | game
    iconShade    = true,
    cooldownFont = true,
    cooldownSize = 16,
    hideRangeDot = true,
    macroNames   = false,
    countSize    = 12,
    rangeColor   = true,
    ccDot        = true,     -- 6.30.48.0: roter Punkt, wenn die Kontrolle beim Ziel nicht wirkt
    hideEndCaps  = true,
    microMenu    = "left",   -- left | game
    microScale   = 85,
    bagsScale    = 100,   -- 1.0.5.10: Groesse der Taschenleiste wie beim Mikromenue
    bagsBar      = "right",  -- right | game
    -- Seit 6.3.0.3 (Beta-Test: "sieht nach wenig aus - bei ElvUI richtig
    -- schick"): eine Kachel hinter jeder Leiste, die Blaetterpfeile der
    -- Hauptleiste weg, Tastenkuerzel oben rechts, Stapelzahl unten rechts.
    barBackdrop  = true,
    hidePaging   = true,

    -- Seit 6.3.0.4 (Beta-Test: "so einstellen koennen wie bei
    -- EllesmereUI"): WeintCodex ordnet die Knoepfe jeder Leiste selbst an -
    -- Symbolgroesse, Abstand, Knoepfe je Reihe, Anzahl. Verschoben werden
    -- die Leisten im Bearbeitungsmodus des Spiels. "game": wie bisher, der
    -- Bearbeitungsmodus des Spiels bestimmt alles.
    layout       = "wc",     -- wc | game
    bagsSkin     = true,     -- Taschenleiste wie die Aktionsknoepfe (6.3.0.7)
    microSkin    = true,     -- Mikromenue ohne Rahmen des Spiels, auf Kachel (6.33.2.0)
    microShow    = "always", -- always | mouseover (6.3.0.8)
    bagsShow     = "always", -- always | mouseover
    editBar      = 1,        -- welche Leiste die Einstellungsseite zeigt
}
-- Je Leiste flach gespeichert (UIKit.Set vergleicht Tabellen nur eine
-- Ebene tief): b1_size, b1_spacing, b1_perRow, b1_count, b1_backdrop, b1_show.
for i, e in ipairs(BAR_BUTTONS) do
    defaults["b" .. i .. "_size"] = e.size
    defaults["b" .. i .. "_spacing"] = 2
    defaults["b" .. i .. "_perRow"] = e.perRow
    defaults["b" .. i .. "_count"] = e.n
    defaults["b" .. i .. "_backdrop"] = true
    defaults["b" .. i .. "_show"] = "always"   -- always | mouseover
    -- 1.0.7.17 (Wunsch: "unterste Zeile 1-4, darueber 5-8, oberste 9-12"):
    -- wo Knopf 1 steht - von dort laufen die Reihen weg.
    defaults["b" .. i .. "_start"] = "topleft" -- topleft | bottomleft | topright | bottomright
end

-- Spalte und Reihe (ab 0, von oben links gezaehlt) des k-ten Knopfs.
function AB.Cell(k, perRow, rows, start)
    local col, row = (k - 1) % perRow, math.floor((k - 1) / perRow)
    if start == "bottomleft" or start == "bottomright" then row = rows - 1 - row end
    if start == "topright" or start == "bottomright" then col = perRow - 1 - col end
    return col, row
end

local function Opt(k) return K.Get(KEY, k) end

-- Die Knopffamilien des modernen Clients. Was es auf Forever nicht gibt,
-- wird still uebersprungen (_G[name] ist dann nil).
local FAMILIES = {
    { "ActionButton", 12 },
    { "MultiBarBottomLeftButton", 12 },
    { "MultiBarBottomRightButton", 12 },
    { "MultiBarRightButton", 12 },
    { "MultiBarLeftButton", 12 },
    { "MultiBar5Button", 12 },
    { "MultiBar6Button", 12 },
    { "MultiBar7Button", 12 },
    { "PetActionButton", 10 },
    { "StanceButton", 10 },
}

local skinned = {}
AB.skinned = skinned
local HideDividers

local function Region(b, key)
    local r = b[key]
    if type(r) == "table" then return r end
    local name = b.GetName and b:GetName()
    if name then
        r = _G[name .. key]
        if type(r) == "table" then return r end
    end
    return nil
end

-- Ein Teil des Spiels, der unsichtbar bleiben soll, auch wenn das Spiel
-- seine Deckkraft neu setzt.
local hiddenParts, keepGuard = {}, false
local function KeepHidden(r)
    if not hiddenParts[r] then
        hiddenParts[r] = true
        if _G.hooksecurefunc and type(r.SetAlpha) == "function" then
            _G.hooksecurefunc(r, "SetAlpha", function(self)
                if keepGuard then return end
                keepGuard = true
                self:SetAlpha(0)
                keepGuard = false
            end)
        end
    end
    keepGuard = true
    r:SetAlpha(0)
    keepGuard = false
end
AB.KeepHidden = KeepHidden

local function Skin(b)
    if skinned[b] then return skinned[b] end
    if b.IsForbidden and b:IsForbidden() then return nil end
    local d = {}

    -- Der Symbolrahmen des Spiels ("UI-HUD-ActionBar-IconFrame"): nicht
    -- entfernen, sondern unsichtbar halten. Bis 6.3.0.1 nur einmal auf
    -- Alpha 0 gesetzt - das Spiel setzt ihn bei jedem Aktualisieren neu
    -- (SetNormalAtlas), und im Beta-Test stand er als zweiter, innerer
    -- Rahmen wieder da. Jetzt haelt ein Haken ihn unsichtbar.
    local function HideNormal()
        local normal = b.GetNormalTexture and b:GetNormalTexture()
        if normal then KeepHidden(normal) end
        if type(b.NormalTexture) == "table" then KeepHidden(b.NormalTexture) end
    end
    HideNormal()
    if _G.hooksecurefunc then
        for _, m in ipairs({ "SetNormalAtlas", "SetNormalTexture" }) do
            if type(b[m]) == "function" then _G.hooksecurefunc(b, m, HideNormal) end
        end
    end
    for _, key in ipairs({ "SlotArt", "SlotBackground", "IconMask", "Border", "FloatingBG", "RightDivider", "BottomDivider" }) do
        local r = Region(b, key)
        if r and r.SetAlpha then KeepHidden(r) end
    end
    local icon = Region(b, "icon") or Region(b, "Icon")
    if icon then
        if icon.SetTexCoord then icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
        -- Das Symbol fuellt den Knopf: der moderne Client setzt es ein paar
        -- Pixel nach innen, und der dunkle Streifen dazwischen wirkte wie
        -- ein zweiter Rahmen. Der eine Rahmen liegt ueber dem Rand.
        if not K.InCombat() then
            icon:ClearAllPoints()
            icon:SetAllPoints(b)
        end
        -- Die runde Maske des modernen Clients weg: sonst bleibt das
        -- beschnittene Symbol trotzdem rund.
        local mask = Region(b, "IconMask")
        if mask and icon.RemoveMaskTexture then pcall(icon.RemoveMaskTexture, icon, mask) end
        d.icon = icon
    end

    -- Reichweite als eigene Schicht ueber dem Symbol, nicht als Faerbung
    -- des Symbols: die gehoert dem Spiel (blau = keine Kraft, grau = nicht
    -- benutzbar), und wer sie ueberschreibt, loescht diese Auskunft.
    if icon then
        local danger = WeintCodex.Colors.danger
        d.range = b:CreateTexture(nil, "OVERLAY")
        d.range:SetAllPoints(icon)
        d.range:SetColorTexture(danger[1], danger[2], danger[3], 0.45)
        d.range:Hide()
        -- Kontrolle wirkt beim Ziel nicht (6.30.48.0): Punkt oben links.
        d.cc = b:CreateTexture(nil, "OVERLAY", nil, 7)
        d.cc:SetSize(9, 9)
        d.cc:SetPoint("TOPLEFT", icon, "TOPLEFT", 2, -2)
        d.cc:SetTexture(K.MEDIA .. "disc")
        d.cc:SetVertexColor(danger[1], danger[2], danger[3], 1)
        d.cc:Hide()
    end

    d.bg = b:CreateTexture(nil, "BACKGROUND", nil, -7)
    d.bg:SetAllPoints(b)
    d.bg:SetColorTexture(0, 0, 0, 0.5 * (WeintCodex.GameColors.lookFade or 1))
    d.border = K.Border(b, 1, 0, 0, 0, 1, "OVERLAY")
    d.shadow = K.Glow(b, { spread = 3, shadow = true })

    -- Tiefe: unten am Symbol ein leichter Schatten - die Stapelzahl steht
    -- darauf lesbar, und das Symbol wirkt nicht mehr wie ausgeschnitten.
    if icon then
        d.shade = b:CreateTexture(nil, "ARTWORK", nil, 2)
        d.shade:SetPoint("BOTTOMLEFT", icon, "BOTTOMLEFT", 0, 0)
        d.shade:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 0, 0)
        d.shade:SetHeight(18)
        d.shade:SetTexture(K.BAR_TEXTURE)
        local c = WeintCodex.GameColors.iconShade
        if d.shade.SetGradient and _G.CreateColor then
            d.shade:SetGradient("VERTICAL", _G.CreateColor(c[1], c[2], c[3], c[4]), _G.CreateColor(c[1], c[2], c[3], 0))
        else
            d.shade:SetVertexColor(c[1], c[2], c[3], c[4] * 0.5)
        end
    end

    -- Hervorhebung, gedrueckt, aktiv: flach statt der Glanzrahmen des Spiels.
    local GC = WeintCodex.GameColors
    local hl = b.GetHighlightTexture and b:GetHighlightTexture()
    if hl and hl.SetColorTexture then
        hl:SetColorTexture(GC.hoverFill[1], GC.hoverFill[2], GC.hoverFill[3], GC.hoverFill[4])
        if icon then hl:ClearAllPoints() hl:SetAllPoints(icon) end
    end
    local pushed = b.GetPushedTexture and b:GetPushedTexture()
    if pushed and pushed.SetColorTexture then
        pushed:SetColorTexture(0, 0, 0, 0.35)
        if icon then pushed:ClearAllPoints() pushed:SetAllPoints(icon) end
    end
    local checked = b.GetCheckedTexture and b:GetCheckedTexture()
    if checked and checked.SetColorTexture then
        local a = K.Highlight()
        checked:SetColorTexture(a[1], a[2], a[3], 0.35)
        if icon then checked:ClearAllPoints() checked:SetAllPoints(icon) end
    end
    -- Blinken bei automatischem Angriff und Schiessen ("Flash"): das
    -- Spiel legt einen roten Rahmen darueber, gezeichnet fuer seinen
    -- eingerueckten Knopf - auf dem flachen Knopf sass er schief und
    -- grob (Beta-Test 6.6.1.4, Taste 1). Stattdessen blinkt eine flache
    -- Flaeche im Akzent ueber dem Symbol: "laeuft", wie ein gewaehlter
    -- Knopf. Rot bleibt der Reichweite. Blinken (Zeigen/Verstecken)
    -- steuert weiter das Spiel; setzt es das Bild neu, zieht ein Haken
    -- nach.
    local flash = Region(b, "Flash")
    if flash and flash.SetColorTexture then
        local guard = false
        local function FlatFlash()
            if guard then return end
            guard = true
            local a = K.Highlight()
            flash:SetColorTexture(a[1], a[2], a[3], 0.3)
            if icon and not K.InCombat() then
                flash:ClearAllPoints()
                flash:SetAllPoints(icon)
            end
            guard = false
        end
        FlatFlash()
        if _G.hooksecurefunc then
            for _, m in ipairs({ "SetAtlas", "SetTexture" }) do
                if type(flash[m]) == "function" then _G.hooksecurefunc(flash, m, FlatFlash) end
            end
        end
        d.flash = flash
    end

    d.cooldown = Region(b, "cooldown") or Region(b, "Cooldown")
    -- Die Abklingspirale deckt das ganze Symbol, nicht den alten Einsatz.
    if d.cooldown and icon and not K.InCombat() and d.cooldown.ClearAllPoints then
        d.cooldown:ClearAllPoints()
        d.cooldown:SetAllPoints(icon)
    end

    d.hotkey = Region(b, "HotKey")
    if d.hotkey and not d.hk then
        d.hk = K.NewText(b, Opt("hotkeySize") or 12)
        d.hk:SetPoint("TOPRIGHT", b, "TOPRIGHT", -2, -3)
        if d.hk.SetJustifyH then d.hk:SetJustifyH("RIGHT") end
        if d.hk.SetDrawLayer then d.hk:SetDrawLayer("OVERLAY", 7) end
        d.hk:Hide()
    end
    d.count  = Region(b, "Count")
    d.name   = Region(b, "Name")
    -- Feste Plaetze: Taste oben rechts, Stapel unten rechts, Makroname
    -- unten mittig - jeder Knopf gleich, auch auf Begleiter- und
    -- Haltungsleiste.
    if not K.InCombat() then
        if d.hotkey and d.hotkey.ClearAllPoints then
            d.hotkey:ClearAllPoints()
            d.hotkey:SetPoint("TOPRIGHT", b, "TOPRIGHT", -2, -3)
            if d.hotkey.SetJustifyH then d.hotkey:SetJustifyH("RIGHT") end
        end
        if d.count and d.count.ClearAllPoints then
            d.count:ClearAllPoints()
            d.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 3)
        end
        if d.name and d.name.ClearAllPoints then
            d.name:ClearAllPoints()
            d.name:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 2, 3)
            d.name:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 3)
        end
    end
    skinned[b] = d
    return d
end

-- Leerer Platz? Nur fuer Knoepfe mit Aktionsnummer; Begleiter- und
-- Haltungsknoepfe gelten als belegt.
local function IsEmpty(b)
    local action = b.action
    if type(action) ~= "number" and b.GetAttribute then action = b:GetAttribute("action") end
    action = K.Plain(action)
    if type(action) ~= "number" or not _G.HasAction then return false end
    return not K.Bool(_G.HasAction(action), true)
end

-- Kurze Tastenkuerzel. Das Spiel schreibt die Belegung aus ("Maustaste 4",
-- "s-1") und schneidet sie auf einem 40-px-Knopf ab ("Mau...", im Beta-
-- Test gesehen). Die Reihenfolge zaehlt: erst ganze Namen, dann Teile.
local HOTKEY_SUBS = {
    { "Mittlere Maustaste", "M3" },
    { "Maustaste%s*", "M" },
    { "Mausrad[%s%a]*[Hh]och", "MU" }, { "Mausrad[%s%a]*[Oo]ben", "MU" },
    { "Mausrad[%s%a]*[Rr]unter", "MD" }, { "Mausrad[%s%a]*[Uu]nten", "MD" },
    { "Num[%s%-]*[Pp]ad%s*", "N" }, { "Ziffernblock%s*", "N" },
    { "Leertaste", "Lt" }, { "Rücktaste", "Rt" },
    { "SHIFT%-", "S" }, { "STRG%-", "C" }, { "CTRL%-", "C" }, { "ALT%-", "A" },
    { "^s%-", "S" }, { "^c%-", "C" }, { "^a%-", "A" },
    { "([SCA])s%-", "%1S" }, { "([SCA])c%-", "%1C" }, { "([SCA])a%-", "%1A" },
}
function AB.ShortHotkey(text)
    if type(text) ~= "string" or text == "" then return text end
    if _G.RANGE_INDICATOR and text == _G.RANGE_INDICATOR then return text end
    for _, sub in ipairs(HOTKEY_SUBS) do text = text:gsub(sub[1], sub[2]) end
    return text
end

-- 1.0.17.6 (Fehlerbericht: Druide wechselt im Kampf in Baerengestalt, danach
-- sperrt das Spiel die Aktionsleisten, "execution tainted by WeintCodex"):
-- bis hierher schrieb WeintCodex den gekuerzten Text in die Tastenzeile des
-- Spiels (HotKey:SetText). Liest das Spiel diesen Text wieder (Reichweite,
-- Gestaltwechsel), gilt sein ganzer Ablauf als beruehrt. Jetzt bleibt der
-- Text des Spiels unangetastet und unsichtbar; WeintCodex zeigt eine eigene
-- Zeile darueber und liest den Text des Spiels nur.
local function OwnHotkey()
    return Opt("shortHotkeys") or Opt("hideRangeDot")
end
AB.OwnHotkey = OwnHotkey

local function ShortenHotkey(b)
    local d = skinned[b]
    local hk = d and d.hotkey
    if not hk then return end
    local own = OwnHotkey() and d.hk
    if not own then
        if d.hk then d.hk:Hide() end
        return
    end
    hk:SetAlpha(0)
    local t = K.Plain(hk:GetText())
    if type(t) ~= "string" or not Opt("hotkeys") then d.hk:Hide() return end
    if _G.RANGE_INDICATOR and t == _G.RANGE_INDICATOR then
        -- Der Punkt ohne Tastenbelegung zeigt Reichweite - das tut schon die
        -- rote Schicht ueber dem Symbol.
        if Opt("hideRangeDot") then d.hk:Hide() return end
    elseif Opt("shortHotkeys") then
        t = AB.ShortHotkey(t)
    end
    d.hk:SetText(t)
    local r, g, bl = hk:GetTextColor()
    r, g, bl = K.Plain(r), K.Plain(g), K.Plain(bl)
    if type(r) == "number" and type(g) == "number" and type(bl) == "number" then d.hk:SetTextColor(r, g, bl) end
    local shown = hk.IsShown and K.Bool(hk:IsShown(), true)
    d.hk:SetShown(shown and true or false)
end
AB.ShortenHotkey = ShortenHotkey

local hotkeyHooked = {}
local function HookHotkeys(b)
    if hotkeyHooked[b] or not _G.hooksecurefunc then return end
    if type(b.UpdateHotkeys) == "function" then
        hotkeyHooked[b] = true
        _G.hooksecurefunc(b, "UpdateHotkeys", ShortenHotkey)
    end
    -- Das Spiel faerbt und zeigt seine Tastenzeile selbst (Reichweite,
    -- keine Belegung) - die eigene Zeile folgt, ohne sie zu veraendern.
    local d = skinned[b]
    local hk = d and d.hotkey
    if hk and not hotkeyHooked[hk] then
        hotkeyHooked[hk] = true
        for _, m in ipairs({ "SetText", "Show", "Hide", "SetShown", "SetTextColor", "SetVertexColor" }) do
            if type(hk[m]) == "function" then
                _G.hooksecurefunc(hk, m, function() ShortenHotkey(b) end)
            end
        end
    end
end

-- Die Abklingzahl in der WeintCodex-Schrift. Ein Schriftobjekt fuer alle
-- Knoepfe: das Spiel setzt die Zahl selbst, man sagt ihm nur, womit.
local cdFont
local function CooldownFont()
    if not _G.CreateFont then return nil end
    cdFont = cdFont or _G.CreateFont("WeintCodexCooldownFont")
    if cdFont and cdFont.SetFont then
        cdFont:SetFont(K.FontPath(), Opt("cooldownSize") or 16, "OUTLINE")
    end
    return cdFont
end

-- Leere Plaetze. Zieht man einen Zauber (das Spiel meldet
-- ACTIONBAR_SHOWGRID), erscheinen sie, damit man ihn ablegen kann.
local gridShown = false
local function ApplyEmpty(b, d, empty)
    -- Jenseits der eingestellten Anzahl: immer unsichtbar.
    if AB.cut and AB.cut[b] then
        b:SetAlpha(0)
        d._hiddenEmpty = true
        return
    end
    local mode = Opt("emptySlots")
    if mode == "game" then
        if d._hiddenEmpty then b:SetAlpha(1) d._hiddenEmpty = nil end
        return
    end
    if mode == "hide" and empty and not gridShown then
        b:SetAlpha(0)
        d._hiddenEmpty = true
    else
        if d._hiddenEmpty then b:SetAlpha(1) d._hiddenEmpty = nil end
    end
end
AB.GridShown = function() return gridShown end

local function Apply(b, d)
    d.border:SetShown(Opt("border"))
    local c = K.GetColor(KEY, "borderColor")
    -- Leere Plaetze nur angedeutet: zwoelf schwarze Kaesten je Leiste
    -- sahen in 6.0.0.5 nach Baustelle aus.
    local empty = IsEmpty(b)
    ApplyEmpty(b, d, empty)
    d.border:SetColor(c.r, c.g, c.b, empty and 0.6 or 1)
    if d.shade then d.shade:SetShown(Opt("iconShade") and not empty) end
    if d.cooldown and d.cooldown.SetCountdownFont and Opt("cooldownFont") then
        local fo = CooldownFont()
        if fo then pcall(d.cooldown.SetCountdownFont, d.cooldown, "WeintCodexCooldownFont") end
    end
    -- Leere Plaetze werfen keinen Schatten: sie sollen kaum auffallen.
    if d.shadow then d.shadow:SetShown(not empty) end
    d.bg:SetColorTexture(0, 0, 0, (empty and 0.35 or 0.5) * (WeintCodex.GameColors.lookFade or 1))
    if d.hotkey then
        K.SetFont(d.hotkey, Opt("hotkeySize"))
        d.hotkey:SetAlpha((Opt("hotkeys") and not OwnHotkey()) and 1 or 0)
        if d.hk then K.SetFont(d.hk, Opt("hotkeySize")) end
    end
    if d.count then K.SetFont(d.count, Opt("countSize")) end
    if d.name then d.name:SetAlpha(Opt("macroNames") and 1 or 0) end
    HookHotkeys(b)
    ShortenHotkey(b)
end

-- 1.0.0.5 (Bild einer Spielerin, Client 1.60.1): die Hauptleiste zeichnet
-- zwischen den Plaetzen Trennstriche (Atlas ...Frame-Divider-ThreeSlice,
-- Kinder der Leiste mit TopEdge/Center/BottomEdge). Zu den flachen Knoepfen
-- von WeintCodex passen sie nicht - ohne Knopf darunter standen sie allein
-- da. Nur Deckkraft, nichts Geschuetztes; das Spiel legt sie beim Neuordnen
-- neu an, darum bei jedem Durchlauf.
local DIVIDER_BARS = { "MainActionBar", "MainMenuBar", "MultiBarBottomLeft", "MultiBarBottomRight",
    "MultiBarRight", "MultiBarLeft", "MultiBar5", "MultiBar6", "MultiBar7" }
HideDividers = function()
    for _, name in ipairs(DIVIDER_BARS) do
        local bar = _G[name]
        if type(bar) == "table" and type(bar.GetChildren) == "function" then
            for _, c in ipairs({ bar:GetChildren() }) do
                if type(c) == "table" and type(c.TopEdge) == "table" and type(c.BottomEdge) == "table"
                    and type(c.Center) == "table" and c.SetAlpha and not hiddenParts[c] then
                    c:SetAlpha(0)
                    KeepHidden(c)
                end
            end
        end
    end
end
AB.HideDividers = HideDividers

local function SkinAll()
    for _, fam in ipairs(FAMILIES) do
        for i = 1, fam[2] do
            local b = _G[fam[1] .. i]
            if type(b) == "table" then
                local d = Skin(b)
                if d then Apply(b, d) end
            end
        end
    end
    HideDividers()
    if Opt("hideEndCaps") then
        -- Die Greifen/Loewen am Ende der Hauptleiste. Namen je nach
        -- Clientstand verschieden; was fehlt, fehlt.
        local bar = _G.MainMenuBar or _G.MainActionBar
        local caps = bar and bar.EndCaps
        if type(caps) == "table" and caps.Hide then caps:Hide() end
        local art = bar and bar.BorderArt
        if type(art) == "table" and art.SetAlpha then art:SetAlpha(0) end
    end
end
AB.SkinAll = SkinAll

-- Rot, wenn ausser Reichweite: das Spiel meldet es selbst an den Knopf,
-- dieser Haken blendet nur die rote Schicht ein. Der Wert kann nicht geheim sein (er ist
-- der, mit dem das Spiel selbst den Punkt faerbt) - geprueft wird trotzdem.
local function OnRange(self, checksRange, inRange)
    local d = skinned[self]
    if d and d.hk then ShortenHotkey(self) end
    if not (d and d.range) then return end
    local checks = K.Bool(checksRange, false)
    local inR = K.Bool(inRange, true)
    d.range:SetShown(Opt("rangeColor") and checks and not inR)
end

--------------------------------------------------
-- Anordnung je Leiste (wie EllesmereUI)
--------------------------------------------------
-- Eigene Leisten gehen auf Forever nicht (Umblaettern braucht Secure
-- Snippets, siehe oben). Die Knoepfe des Spiels lassen sich aber
-- ausserhalb des Kampfes neu anordnen: Groesse, Abstand, Knoepfe je Reihe,
-- Anzahl. Sie bleiben Kinder ihrer Leiste und an ihr verankert (sicher an
-- sicher) - das Umblaettern bei Haltung und Gestalt bleibt beim Spiel.
-- Ordnet das Spiel eine Leiste neu (Bearbeitungsmodus), ordnet WeintCodex
-- sie danach wieder. Nie im Kampf.
--
-- Knoepfe jenseits der eingestellten Anzahl sind unsichtbar und taub
-- (Alpha 0, keine Maus); ihre Tasten wirken weiter, wie im Spiel.

local cut = {}        -- [Knopf] = true: jenseits der eingestellten Anzahl
AB.cut = cut
local BACKDROP_PAD = 4
AB.backdrops = {}

-- 1.0.7.44: Design "Konsole" stellt Groesse und Reihen der Leisten wie die
-- Vorlage (K.CONSOLE_BARS, ui/layout.lua): zwei Reihen je Seite, die
-- seitlichen Leisten als Kaesten.
local function BO(i, k)
    local cb = K.ConsoleBar and K.ConsoleBar(i)
    if cb and cb[k] ~= nil then return cb[k] end
    return Opt("b" .. i .. "_" .. k)
end
local function WCLayout() return Opt("layout") == "wc" end

local function BarFrame(entry)
    for _, n in ipairs(entry.bars) do
        local f = _G[n]
        if type(f) == "table" and not (f.IsForbidden and f:IsForbidden()) then return f end
    end
    return nil
end
AB.BarFrame = BarFrame

-- 1.0.2.7 (Wunsch: "die Leiste, die man gerade einstellt, farbig
-- markieren - sonst muss ich erst im Gestaltungsmodus suchen"): solange die
-- Seite "Leisten" offen ist, liegt ueber der gewaehlten Leiste ein Rahmen in
-- der Akzentfarbe mit ihrem Namen. Nur Deckkraft und eigene Flaechen, nie
-- die Leiste selbst angefasst; keine Maus.
local mark
function AB.MarkBar(i, anchorWidget)
    local e = BAR_BUTTONS[i or 1]
    local bar = e and BarFrame(e)
    if not mark then
        mark = CreateFrame("Frame", "WeintCodexBarMark", UIParent)
        mark:SetFrameStrata("TOOLTIP")
        mark:EnableMouse(false)
        local a = WeintCodex.Colors.accent
        mark.fill = mark:CreateTexture(nil, "BACKGROUND")
        mark.fill:SetAllPoints(mark)
        mark.fill:SetColorTexture(a[1], a[2], a[3], 0.18)
        mark.ring = K.Border(mark, 2, a[1], a[2], a[3], 1, "OVERLAY")
        mark.label = K.NewText(mark, 12)
        mark.label:SetPoint("BOTTOM", mark, "TOP", 0, 4)
        mark.label:SetTextColor(a[1], a[2], a[3], 1)
        mark:Hide()
        local acc = 0
        mark:SetScript("OnUpdate", function(self, dt)
            acc = acc + (dt or 0)
            if acc < 0.25 then return end
            acc = 0
            local w = self.widget
            if not (w and w.IsVisible and w:IsVisible()) then self:Hide() return end
            AB.MarkBar(K.Get(KEY, "editBar") or 1, w)
        end)
    end
    if anchorWidget then mark.widget = anchorWidget end
    if not (bar and bar.IsVisible and bar:IsVisible() and mark.widget) then mark:Hide() return false end
    mark:ClearAllPoints()
    mark:SetPoint("TOPLEFT", bar, "TOPLEFT", -3, 3)
    mark:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 3, -3)
    mark.label:SetText(e.label)
    mark:Show()
    return true
end
AB.Mark = function() return mark end

local function Clamp(v, lo, hi)
    if type(v) ~= "number" then return lo end
    return math.max(lo, math.min(hi, math.floor(v + 0.5)))
end

-- 1.1.39.2 (Spieler: "ab und zu rueckt die Hauptleiste nach oben und nach
-- kurzer Zeit wieder runter"): die Knoepfe hingen an der OBERKANTE der
-- Leiste, die Leiste selbst haengt aber am unteren Rand. Bemisst das Spiel
-- sie neu (Layout: Behaelter der Knoepfe samt unserer Flaeche, also hoeher
-- als bei uns), wuchs sie nach oben und nahm die Knoepfe mit; im Kampf durfte
-- WeintCodex sie erst danach wieder zuschneiden. Jetzt haengen Knoepfe und
-- Flaeche an DEM Punkt, an dem die Leiste selbst haengt - der bleibt stehen,
-- egal wie gross das Spiel sie macht.
-- Gibt den Punkt und die linke obere Ecke der Knoepfe von dort aus.
local POINTS = { TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true,
    RIGHT = true, BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true }
function AB.Origin(bar, w, h)
    local okN, n = pcall(function() return bar:GetNumPoints() end)
    n = okN and K.Plain(n) or nil
    local ok, p = pcall(function() return (bar:GetPoint(1)) end)
    p = ok and K.Plain(p) or nil
    -- Zwei Anker spannen die Leiste auf - dann gibt es keinen festen Punkt.
    if type(p) ~= "string" or not POINTS[p] or (type(n) == "number" and n > 1) then p = "TOPLEFT" end
    local x = p:find("LEFT", 1, true) and 0 or p:find("RIGHT", 1, true) and -w or -w / 2
    local y = p:find("TOP", 1, true) and 0 or p:find("BOTTOM", 1, true) and h or h / 2
    return p, x, y
end
AB.box = {}   -- [Leiste] = { p, x, y, w, h }: wo unsere Knoepfe liegen

local laying = false
local function LayoutBar(i, entry)
    if K.InCombat() then return end
    local bar = BarFrame(entry)
    if not bar then return end
    if not WCLayout() then
        AB.box[bar] = nil
        for k = 1, entry.n do
            local b = _G[entry.family .. k]
            if type(b) == "table" and cut[b] then
                cut[b] = nil
                pcall(b.EnableMouse, b, true)
            end
        end
        return
    end
    local size = Clamp(BO(i, "size"), 16, 80)
    local gap = Clamp(BO(i, "spacing"), 0, 20)
    local count = Clamp(BO(i, "count"), 1, entry.n)
    -- Haltungen: so viele Plaetze, wie die Klasse Haltungen hat - sonst
    -- ragt die Flaeche weit ueber die zwei, drei Knoepfe hinaus. Kennt der
    -- Client die Zahl nicht (oder 0), bleibt die Einstellung.
    if entry.family == "StanceButton" and _G.GetNumShapeshiftForms then
        local forms = K.Plain(_G.GetNumShapeshiftForms())
        if type(forms) == "number" and forms > 0 then count = math.min(count, forms) end
    end
    local perRow = Clamp(BO(i, "perRow"), 1, count)
    local rows = math.ceil(count / perRow)
    local start = BO(i, "start")
    local w, h = perRow * (size + gap) - gap, rows * (size + gap) - gap
    local p, ox, oy = AB.Origin(bar, w, h)
    local box = AB.box[bar] or {}
    AB.box[bar] = box
    box.p, box.x, box.y, box.w, box.h = p, ox, oy, w, h
    for k = 1, entry.n do
        local b = _G[entry.family .. k]
        if type(b) == "table" and not (b.IsForbidden and b:IsForbidden()) then
            if k <= count then
                if cut[b] then
                    cut[b] = nil
                    pcall(b.EnableMouse, b, true)
                end
                local col, row = AB.Cell(k, perRow, rows, start)
                pcall(function()
                    b:SetSize(size, size)
                    b:ClearAllPoints()
                    b:SetPoint("TOPLEFT", bar, p, ox + col * (size + gap), oy - row * (size + gap))
                end)
            else
                cut[b] = true
                pcall(b.EnableMouse, b, false)
                b:SetAlpha(0)
            end
        end
    end
    pcall(bar.SetSize, bar, w, h)
end

local function LayoutAll()
    if laying or K.InCombat() then return end
    laying = true
    for i, entry in ipairs(BAR_BUTTONS) do LayoutBar(i, entry) end
    laying = false
end
AB.LayoutAll = LayoutAll

--------------------------------------------------
-- Flaeche hinter jeder Leiste
--------------------------------------------------
-- Was ElvUI-Leisten "schick" macht, ist vor allem das: die Knoepfe stehen
-- auf einer gemeinsamen Flaeche, statt einzeln im Bild zu schwimmen. Die
-- Kachel haengt an der Leiste (blendet mit ihr ab, Ruhe und Kampf).
-- Ordnet WeintCodex die Leiste, liegt sie auf der Leiste selbst (die dann
-- genau so gross ist wie ihre Knoepfe); sonst an ihrer linken oberen und
-- rechten unteren Taste - gemessen nur ausserhalb des Kampfes. Eine Leiste
-- ohne belegten Knopf bekommt keine Flaeche, solange leere Plaetze
-- ausgeblendet sind (ein dunkler Kasten ohne Inhalt, Beta-Test 6.3.0.3).

local function Num(f, method)
    local ok, v = pcall(f[method], f)
    v = ok and K.Plain(v) or nil
    return type(v) == "number" and v or nil
end

-- Linke obere und rechte untere Taste der sichtbaren Knoepfe; nil, wenn
-- es keine gibt oder die Anordnung kein Raster ist.
local function Corners(entry)
    local list = {}
    for i = 1, entry.n do
        local b = _G[entry.family .. i]
        if type(b) == "table" and not cut[b] and b.IsShown and b:IsShown() then
            local l, t = Num(b, "GetLeft"), Num(b, "GetTop")
            local r, bt = Num(b, "GetRight"), Num(b, "GetBottom")
            if not (l and t and r and bt) then return nil end
            list[#list + 1] = { b = b, l = l, t = t, r = r, bt = bt }
        end
    end
    if #list == 0 then return nil end
    local minL, maxT, maxR, minB = math.huge, -math.huge, -math.huge, math.huge
    for _, e in ipairs(list) do
        minL, maxT = math.min(minL, e.l), math.max(maxT, e.t)
        maxR, minB = math.max(maxR, e.r), math.min(minB, e.bt)
    end
    local tl, br
    for _, e in ipairs(list) do
        if math.abs(e.l - minL) <= 1 and math.abs(e.t - maxT) <= 1 then tl = e.b end
        if math.abs(e.r - maxR) <= 1 and math.abs(e.bt - minB) <= 1 then br = e.b end
    end
    return tl, br
end

local function HasContent(entry)
    for k = 1, entry.n do
        local b = _G[entry.family .. k]
        if type(b) == "table" and not cut[b] and not IsEmpty(b) then return true end
    end
    return false
end

-- Im Kampf nur zeigen oder verbergen (die Flaeche ist ein eigener,
-- ungeschuetzter Rahmen); verankert wird ausserhalb.
local function UpdateBackdrops()
    local combat = K.InCombat()
    for i, entry in ipairs(BAR_BUTTONS) do
        local bar = BarFrame(entry)
        if bar then
            local bd = AB.backdrops[bar]
            local want = Opt("barBackdrop") and BO(i, "backdrop")
            if want and Opt("emptySlots") == "hide" and not gridShown and not HasContent(entry) then want = false end
            if want and not combat then
                local tl, br
                if not WCLayout() then
                    tl, br = Corners(entry)
                    if not (tl and br) then want = false end
                end
                if want then
                    if not bd then
                        bd = CreateFrame("Frame", nil, bar)
                        bd.kachel = K.Kachel(bd, { shadow = 6 })
                        AB.backdrops[bar] = bd
                    end
                    local lvl = Num(bar, "GetFrameLevel") or 1
                    bd:SetFrameLevel(math.max(0, lvl))
                    bd:ClearAllPoints()
                    local box = not tl and AB.box[bar] or nil
                    if box then
                        bd:SetSize(box.w + 2 * BACKDROP_PAD, box.h + 2 * BACKDROP_PAD)
                        bd:SetPoint("TOPLEFT", bar, box.p, box.x - BACKDROP_PAD, box.y + BACKDROP_PAD)
                    else
                        bd:SetPoint("TOPLEFT", tl or bar, "TOPLEFT", -BACKDROP_PAD, BACKDROP_PAD)
                        bd:SetPoint("BOTTOMRIGHT", br or bar, "BOTTOMRIGHT", BACKDROP_PAD, -BACKDROP_PAD)
                    end
                    bd._anchored = true
                end
            end
            if bd then bd:SetShown(want and bd._anchored and true or false) end
        end
    end
end
AB.UpdateBackdrops = UpdateBackdrops

--------------------------------------------------
-- Nur bei Maus darueber
--------------------------------------------------
-- Die Leiste ist unsichtbar, bis die Maus ueber ihr steht (oder man einen
-- Zauber zieht). Nur Deckkraft - die Knoepfe bleiben benutzbar, auch im
-- Kampf. Solche Leisten nimmt "Ruhe und Kampf" aus (ui/presence.lua).

-- Ein Rahmen des Spiels unter einem seiner Namen (je nach Clientstand).
local function Frame(...)
    for _, n in ipairs({ ... }) do
        local f = _G[n]
        if type(f) == "table" and f.SetPoint and not (f.IsForbidden and f:IsForbidden()) then return f end
    end
    return nil
end

local fader = CreateFrame("Frame")
local fadeAlpha = {}
-- Etwas Luft um die Flaeche: sonst muss die Maus eine unsichtbare Leiste
-- auf den Pixel genau treffen.
local HOVER_MARGIN = 6
local function MouseOver(f)
    local m = HOVER_MARGIN
    local ok, v = pcall(f.IsMouseOver, f, m, -m, -m, m)
    return ok and K.Bool(v, false) or false
end

-- Mikromenue und Taschenleiste koennen dasselbe (6.3.0.8). Keine
-- geschuetzten Rahmen, und "Ruhe und Kampf" blendet sie nicht - beim
-- Zurueckschalten auf "Immer" stellt WeintCodex sie selbst wieder voll.
local EXTRA = {
    { key = "microShow", frames = { "MicroMenuContainer", "MicroMenu" } },
    { key = "bagsShow",  frames = { "BagsBar" } },
}

-- Alles, was gerade "nur bei Maus darueber" steht: { Rahmen, Zusatzflaeche }.
-- GEMERKT, nicht bei jedem Bild neu gebaut (6.6.1.9): FadeStep laeuft
-- jede Bildwiederholung, und die frische Liste aus ~14 Tabellen machte
-- im Beta-Test 350 KB/s Wegwerf-Speicher - 88 % des ganzen Addons
-- (/wcui speicher). Neu gebaut wird sie in UpdateMouseover, wenn sich
-- eine Einstellung aendert; die Flaeche hinter einer Leiste entsteht
-- spaeter und wird deshalb erst beim Pruefen nachgeschlagen.
local faded
local function Faded()
    local list = {}
    for i, entry in ipairs(BAR_BUTTONS) do
        local bar = BarFrame(entry)
        if bar then
            list[#list + 1] = { frame = bar, on = BO(i, "show") == "mouseover", bar = true }
        end
    end
    for _, e in ipairs(EXTRA) do
        local f = Frame(unpack(e.frames))
        if f then
            list[#list + 1] = { frame = f, on = Opt(e.key) == "mouseover", bags = e.key == "bagsShow",
                micro = e.key == "microShow" }
        end
    end
    return list
end

local function Extra(t)
    if t.bar then return AB.backdrops[t.frame] end
    if t.bags then return AB.bagsBackdrop end
    if t.micro then return AB.microBackdrop end
    return nil
end

-- 1.0.8.0: Leisten "nur bei Maus darueber" tauchten immer wieder auf,
-- ohne Maus. Zwei Gruende: (1) setzt das Spiel (Fahrzeug, Bearbeitungs-
-- modus, Neuordnen der Leisten) oder ein anderes Addon die Deckkraft
-- zurueck auf 1, merkte FadeStep das nie - es verglich nur mit der
-- eigenen, gemerkten Zahl. Jetzt haelt ein Haken an SetAlpha die eigene
-- Zahl, und FadeStep prueft die echte Deckkraft nach. (2) "Ziehen ueber
-- die Leisten" (ACTIONBAR_SHOWGRID) blieb stehen, wenn das Ende-Ereignis
-- ausblieb; es gilt jetzt nur, solange wirklich etwas am Zeiger haengt.
local fadeOn, fadeOwn = {}, false
local function HoldAlpha(self, a)
    if fadeOwn or not fadeOn[self] then return end
    local want = fadeAlpha[self] or 0
    local v = K.Plain(a)
    if type(v) ~= "number" or math.abs(v - want) > 0.01 then
        fadeOwn = true
        self:SetAlpha(want)
        fadeOwn = false
    end
end
local hookedAlpha = {}
local function HookAlpha(f)
    if hookedAlpha[f] or not (_G.hooksecurefunc and type(f.SetAlpha) == "function") then return end
    hookedAlpha[f] = true
    _G.hooksecurefunc(f, "SetAlpha", HoldAlpha)
end
local function SetFade(f, a)
    fadeOwn = true
    f:SetAlpha(a)
    fadeOwn = false
end
local function CursorBusy()
    local get = _G.GetCursorInfo
    if type(get) ~= "function" then return gridShown end
    local ok, kind = pcall(get)
    return ok and type(kind) ~= "nil"
end
AB._cursorBusy = CursorBusy

local function FadeStep(_, elapsed)
    local any = false
    faded = faded or Faded()
    local grid = gridShown and CursorBusy()
    for _, t in ipairs(faded) do
        if t.on then
            any = true
            local f = t.frame
            local extra = Extra(t)
            local over = (t.bar and grid) or MouseOver(f) or (extra and extra:IsShown() and MouseOver(extra))
            local cur = fadeAlpha[f] or 0
            local target = over and 1 or 0
            local step = (elapsed or 0.1) * 6
            if cur < target then cur = math.min(target, cur + step) elseif cur > target then cur = math.max(target, cur - step) end
            local real = K.Plain(f.GetAlpha and f:GetAlpha())
            if cur ~= fadeAlpha[f] or (type(real) == "number" and math.abs(real - cur) > 0.01) then
                fadeAlpha[f] = cur
                SetFade(f, cur)
            end
        end
    end
    if not any then fader:SetScript("OnUpdate", nil) end
end
FadeStep = K.Measured("Aktionsleisten", FadeStep)

local function UpdateMouseover()
    local any = false
    faded = Faded()
    for k in pairs(fadeOn) do fadeOn[k] = nil end
    for _, t in ipairs(faded) do
        if t.on then
            any = true
            fadeOn[t.frame] = true
            HookAlpha(t.frame)
        elseif fadeAlpha[t.frame] then
            fadeAlpha[t.frame] = nil
            -- Leisten gibt "Ruhe und Kampf" ihre Deckkraft zurueck, die
            -- anderen bekommen sie hier.
            if not t.bar then t.frame:SetAlpha(1) end
        end
    end
    fader:SetScript("OnUpdate", any and FadeStep or nil)
    if any then FadeStep(nil, 0) end
end
AB.UpdateMouseover = UpdateMouseover
AB._fadeStep = FadeStep   -- fuer den Prueflauf

function AB.IsMouseoverBar(bar)
    for i, entry in ipairs(BAR_BUTTONS) do
        if BarFrame(entry) == bar then return BO(i, "show") == "mouseover" end
    end
    return false
end

--------------------------------------------------
-- Blaetterpfeile
--------------------------------------------------
-- Die Blaetterpfeile und die Seitenzahl der Hauptleiste. Umblaettern geht
-- weiter ueber die Tasten des Spiels (Umschalt+Mausrad, Umschalt+1..6).
local function HidePaging()
    if not Opt("hidePaging") then return end
    local main = _G.MainActionBar or _G.MainMenuBar
    local parts = {
        main and main.ActionBarPageNumber, _G.ActionBarUpButton, _G.ActionBarDownButton,
        _G.MainMenuBarPageNumber, _G.MainMenuBarArtFrame and _G.MainMenuBarArtFrame.PageNumber,
    }
    for i = 1, 5 do
        local f = parts[i]
        if type(f) == "table" and f.SetAlpha and not (f.IsForbidden and f:IsForbidden()) then
            KeepHidden(f)
            if f.EnableMouse and not K.InCombat() then pcall(f.EnableMouse, f, false) end
        end
    end
end
AB.HidePaging = HidePaging

--------------------------------------------------
-- Taschenleiste
--------------------------------------------------
-- Die Taschenplaetze unten rechts im Stil der Aktionsknoepfe: flach,
-- beschnittene Symbole, ein Rand, eine Flaeche dahinter - statt der
-- goldenen Rahmen des Spiels (Beta-Test 6.3.0.6). Die Knoepfe bleiben die
-- des Spiels (Tasche oeffnen, Taschen ziehen); keine geschuetzten Rahmen.

local BAG_BUTTONS = { "MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot",
    "CharacterBag2Slot", "CharacterBag3Slot", "CharacterReagentBag0Slot", "KeyRingButton" }
AB.BAG_BUTTONS = BAG_BUTTONS

local function SkinBags()
    if not Opt("bagsSkin") then return end
    local bar = _G.BagsBar
    for _, n in ipairs(BAG_BUTTONS) do
        local b = _G[n]
        if type(b) == "table" and not (b.IsForbidden and b:IsForbidden()) then
            local fresh = not skinned[b]
            local d = Skin(b)
            if d then
                if fresh then
                    -- Der Qualitaetsrand der Tasche und der goldene Rahmen.
                    for _, key in ipairs({ "IconBorder", "IconOverlay" }) do
                        local r = Region(b, key)
                        if r and r.SetAlpha then KeepHidden(r) end
                    end
                    -- Offene Tasche: flach im Akzent statt gelbem Leuchten.
                    local hl = Region(b, "SlotHighlightTexture")
                    if hl and hl.SetColorTexture then
                        local a = K.Highlight()
                        hl:SetColorTexture(a[1], a[2], a[3], 0.35)
                        if d.icon then hl:ClearAllPoints() hl:SetAllPoints(d.icon) end
                    end
                end
                Apply(b, d)
            end
        end
    end
    if type(bar) == "table" and not (bar.IsForbidden and bar:IsForbidden()) then
        -- 6.33.2.0 (/wcui fenster BagsBar): Rahmen der Leiste und die Trenner
        -- zwischen den Plaetzen (TopEdge/BottomEdge/Center) blieben stehen.
        AB.HideArt(bar)
        if not AB.bagsBackdrop then
            local bd = CreateFrame("Frame", nil, bar)
            bd.kachel = K.Kachel(bd, { shadow = 6 })
            bd:SetPoint("TOPLEFT", bar, "TOPLEFT", -BACKDROP_PAD, BACKDROP_PAD)
            bd:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", BACKDROP_PAD, -BACKDROP_PAD)
            bd:SetFrameLevel(math.max(0, Num(bar, "GetFrameLevel") or 1))
            AB.bagsBackdrop = bd
        end
        AB.bagsBackdrop:SetShown(Opt("barBackdrop") and true or false)
    end
end
AB.SkinBags = SkinBags

--------------------------------------------------
-- Mikromenue (6.33.2.0)
--------------------------------------------------
-- /wcui fenster MicroMenuContainer: Hintergrund und Rahmen der Leiste
-- (MicroMenu.BackgroundArt/BorderArt) und hinter jedem Knopf eine eigene
-- Flaeche (.Background) und am Charakterknopf ein Schatten - alles goldene
-- Kunst des Spiels. Weg damit; die Symbole der Knoepfe bleiben, dahinter
-- eine Kachel wie bei der Taschenleiste.

-- Rahmenkunst einer Leiste und der Trenner in ihren Kindern ausblenden.
local ART_KEYS = { "BorderArt", "BackgroundArt", "EndCaps" }
local EDGE_KEYS = { "TopEdge", "BottomEdge", "Center" }
function AB.HideArt(bar)
    for _, k in ipairs(ART_KEYS) do
        local r = bar[k]
        if type(r) == "table" and r.SetAlpha then KeepHidden(r) end
    end
    if not bar.GetChildren then return end
    for _, child in ipairs({ bar:GetChildren() }) do
        local kind = type(child) == "table" and child.GetObjectType and child:GetObjectType()
        if kind ~= "Button" and kind ~= "CheckButton" then
            for _, k in ipairs(EDGE_KEYS) do
                local r = child[k]
                if type(r) == "table" and r.SetAlpha then KeepHidden(r) end
            end
        end
    end
end

local MICRO_PARTS = { "Background", "Shadow", "PushedBackground", "FlashBorder" }
local function SkinMicro()
    if not Opt("microSkin") then return end
    local menu = Frame("MicroMenu", "MicroMenuContainer")
    if not menu or (menu.IsForbidden and menu:IsForbidden()) then return end
    AB.HideArt(menu)
    if menu.GetChildren then
        for _, b in ipairs({ menu:GetChildren() }) do
            if type(b) == "table" and not (b.IsForbidden and b:IsForbidden()) then
                for _, k in ipairs(MICRO_PARTS) do
                    local r = b[k]
                    if type(r) == "table" and r.SetAlpha then KeepHidden(r) end
                end
            end
        end
    end
    local holder = Frame("MicroMenuContainer", "MicroMenu")
    if holder and not AB.microBackdrop then
        local bd = CreateFrame("Frame", nil, holder)
        bd.kachel = K.Kachel(bd, { shadow = 6 })
        bd:SetPoint("TOPLEFT", menu, "TOPLEFT", -BACKDROP_PAD, BACKDROP_PAD)
        bd:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", BACKDROP_PAD, -BACKDROP_PAD)
        bd:SetFrameLevel(math.max(0, (Num(menu, "GetFrameLevel") or 1) - 1))
        AB.microBackdrop = bd
    end
    if AB.microBackdrop then AB.microBackdrop:SetShown(Opt("barBackdrop") and true or false) end
end
AB.SkinMicro = SkinMicro

local function Arrange()
    LayoutAll()
    SkinBags()
    SkinMicro()
    SkinAll()
    UpdateBackdrops()
    HidePaging()
    UpdateMouseover()
end
AB.Arrange = Arrange

--------------------------------------------------
-- Mikromenue und Taschenleiste
--------------------------------------------------


-- FREI VERSCHIEBBAR seit 6.9.1.0 (Beta-Test: "das Mikromenue laesst sich
-- nicht frei verschieben"). Bis dahin stand hier ein fester Punkt (unten
-- links 4/4, Taschen unten rechts): nach jedem Anordnen des
-- Bearbeitungsmodus setzte WeintCodex beide zurueck - wer sie dort
-- verschob, sah sie zurueckspringen, und im Gestaltungsmodus fehlten sie.
-- Jetzt sind beide Rahmen des Gestaltungsmodus (`hud_micro`, `hud_bags`):
-- der Platz ist der dort gespeicherte, sonst der aus ui/layout.lua.
-- "Geschuetzt" behandelt (nicht im Kampf ziehen, setzen erst danach) - ob
-- das Spiel sie schuetzt, ist auf Forever nicht gemessen.
local PLACED = {
    { key = "hud_micro", label = "Mikromenü", opt = "microMenu", want = "left",
      frames = { "MicroMenuContainer", "MicroMenu" } },
    { key = "hud_bags", label = "Taschenleiste", opt = "bagsBar", want = "right",
      frames = { "BagsBar" } },
}
AB.PLACED = PLACED
local registered = {}

-- 6.33.4.0 (Beta-Test: "bei vielen ist die Mikroleiste gar nicht frei
-- platzierbar", schon einmal gemeldet). Das Spiel setzt Mikromenue und
-- Taschenleiste nicht nur ueber ApplySystemAnchor neu, sondern auch ueber
-- seine Verwaltung der Rahmen am unteren Rand (UIParent-Layout, Fahrzeug,
-- Haustierkampf) - dann sprangen sie zurueck, und ein Ziehen hielt nur bis
-- zum naechsten Anordnen. Jetzt: jedes fremde SetPoint wird beantwortet,
-- indem unser Platz neu gesetzt wird (nicht waehrend des Ziehens, nie im
-- Kampf). Die Verwaltung des Spiels wird ausserdem gebeten, die Rahmen
-- in Ruhe zu lassen (ignoreFramePositionManager).
function AB.HoldPlace(f, e)
    f.ignoreFramePositionManager = true
    if f.SetMovable then pcall(f.SetMovable, f, true) end
    if AB.held and AB.held[f] then return end
    AB.held = AB.held or {}
    AB.held[f] = true
    if not _G.hooksecurefunc then return end
    -- 6.33.5.0 (Beta-Test: im Bearbeitungsmodus des Spiels verschoben, nach
    -- dem Loslassen sprang es zurueck): wer es dort zieht, meint diesen
    -- Platz. Nach dem Ziehen im Bearbeitungsmodus wird er unser Platz.
    -- Waehrend des Ziehens (Start bis Ende des Loslassens, samt dem SetPoint
    -- des Spiels darin) wird nichts zurueckgesetzt.
    AB.editDrag = AB.editDrag or {}
    if type(f.OnDragStart) == "function" then
        _G.hooksecurefunc(f, "OnDragStart", function() AB.editDrag[f] = true end)
    end
    if type(f.OnDragStop) == "function" then
        _G.hooksecurefunc(f, "OnDragStop", function()
            if AB.editDrag[f] then AB.editDrag[f] = nil AB.Adopt(f, e) end
        end)
    end
    _G.hooksecurefunc(f, "SetPoint", function()
        if AB.placeGuard or K.dragging == e.key or AB.editDrag[f] then return end
        if Opt(e.opt) ~= e.want then return end
        K.AfterCombat(function()
            if AB.placeGuard or K.dragging == e.key then return end
            AB.placeGuard = true
            K.ApplyPosition(e.key)
            AB.placeGuard = false
        end)
    end)
end

-- Den jetzigen Platz eines Rahmens als unseren uebernehmen: linke untere
-- Ecke in Einheiten des Rahmens (er ist skaliert), an UIParent.
function AB.Adopt(f, e)
    if Opt(e.opt) ~= e.want then return end
    local ui = K.Profile()
    local left, bottom = Num(f, "GetLeft"), Num(f, "GetBottom")
    if not (ui and ui.positions and left and bottom) then return end
    ui.positions[e.key] = { point = "BOTTOMLEFT", relPoint = "BOTTOMLEFT",
        x = math.floor(left + 0.5), y = math.floor(bottom + 0.5) }
    K.AfterCombat(function()
        AB.placeGuard = true
        K.ApplyPosition(e.key)
        AB.placeGuard = false
    end)
end

local placing = false
local function Place()
    if placing or K.InCombat() then return end
    placing = true
    for _, e in ipairs(PLACED) do
        local f = Frame(unpack(e.frames))
        if f and Opt(e.opt) == e.want then
            if e.key == "hud_micro" then f:SetScale((Opt("microScale") or 85) / 100) end
            if e.key == "hud_bags" then f:SetScale((Opt("bagsScale") or 100) / 100) end
            if registered[e.key] ~= f then
                registered[e.key] = f
                K.RegisterMover(f, e.key, e.label, K.Layout(e.key), { secure = true })
                AB.HoldPlace(f, e)
            else
                AB.placeGuard = true
                K.ApplyPosition(e.key)
                AB.placeGuard = false
            end
            -- Gezogen wird mit StartMoving; den Platz merkt sich WeintCodex,
            -- nicht die Layout-Datei des Spiels.
            if f.SetUserPlaced then pcall(f.SetUserPlaced, f, false) end
        end
    end
    placing = false
end
AB.Place = Place

-- Ruhe und Kampf (ui/presence.lua): Leiste 1 und die weiteren Leisten
-- getrennt - wer in Ruhe nur die Hauptleiste sehen will, soll es koennen.
local MAIN_BARS = { "MainMenuBar", "MainActionBar" }
local OTHER_BARS = { "MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarRight", "MultiBarLeft",
    "MultiBar5", "MultiBar6", "MultiBar7", "StanceBar", "PetActionBar" }
local function Named(list)
    return function()
        local out = {}
        for _, n in ipairs(list) do
            local f = _G[n]
            -- "Nur bei Maus darueber" blendet selbst.
            if type(f) == "table" and not AB.IsMouseoverBar(f) then out[#out + 1] = f end
        end
        return out
    end
end

local given = {}          -- [Leiste] = true: in dieser Lage nichts zu machen (AB.RescueBars)

local function Enable()
    SkinAll()
    K.AfterCombat(Place)
    K.AfterCombat(Arrange)
    WeintCodex.UIPresence.Register("mainbar", Named(MAIN_BARS), "fade_mainbar")
    -- 1.0.5.22: jede weitere Leiste einzeln (Seite "Ruhe und Kampf").
    local PR = WeintCodex.UIPresence
    for _, b in ipairs(PR.BARS) do
        local name = b.name
        PR.Register("bar_" .. name, Named({ name }), function() return PR.BarFade(name) end)
    end
    PR.Register("micro", function()
        local out = {}
        for _, n in ipairs({ "MicroMenuContainer", "BagsBar" }) do
            if type(_G[n]) == "table" then out[#out + 1] = _G[n] end
        end
        return out
    end, "fade_micro")
    -- Verschieben ist Sache des Bearbeitungsmodus des Spiels. 6.3.0.4/.5
    -- haben die Leisten auch im Gestaltungsmodus verschoben - das Spiel
    -- stapelt Leiste 2, Haltungs- und Begleiterleiste aber im Kampf selbst
    -- neu (Begleiter weg), und nach dem Eingriff von WeintCodex wurde dieser
    -- Aufruf blockiert (ADDON_ACTION_BLOCKED, SetPointBase in
    -- UpdateBottomActionBarPositions, Beta-Test). Eine im Bearbeitungsmodus
    -- verschobene Leiste laesst das Spiel an ihrem Platz.
    -- Ordnet das Spiel eine Leiste neu (Bearbeitungsmodus, Anzahl der
    -- Knoepfe), ordnet WeintCodex sie danach wieder.
    if _G.hooksecurefunc then
        for _, entry in ipairs(BAR_BUTTONS) do
            local bar = BarFrame(entry)
            if bar then
                for _, m in ipairs({ "UpdateGridLayout", "Layout" }) do
                    if type(bar[m]) == "function" then
                        _G.hooksecurefunc(bar, m, function()
                            if not laying and WCLayout() then K.AfterCombat(Arrange) end
                        end)
                    end
                end
            end
        end
    end
    -- Der Bearbeitungsmodus setzt beide beim Laden eines Layouts und beim
    -- Verlassen neu; danach wieder an unseren Platz.
    if _G.hooksecurefunc then
        for _, names in ipairs({ { "MicroMenuContainer", "MicroMenu" }, { "BagsBar" } }) do
            local f = Frame(unpack(names))
            if f and type(f.ApplySystemAnchor) == "function" then
                _G.hooksecurefunc(f, "ApplySystemAnchor", function() K.AfterCombat(Place) end)
            end
        end
        local emf = _G.EditModeManagerFrame
        if type(emf) == "table" and type(emf.ExitEditMode) == "function" then
            _G.hooksecurefunc(emf, "ExitEditMode", function()
                K.AfterCombat(Place) K.AfterCombat(Arrange)
                -- Jetzt steht alles, wo der Spieler es haben will (1.1.41.0).
                wipe(given)
                if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(2, function() AB.LearnSpots(true) end) end
            end)
        end
    end
    -- Aeltere Clients setzen die Tastenkuerzel ueber eine globale Funktion.
    if _G.hooksecurefunc and _G.ActionButton_UpdateHotkeys then
        _G.hooksecurefunc("ActionButton_UpdateHotkeys", function(b) ShortenHotkey(b) end)
    end
    if _G.hooksecurefunc and _G.ActionButton_UpdateRangeIndicator then
        _G.hooksecurefunc("ActionButton_UpdateRangeIndicator", K.Measured("Aktionsleisten", OnRange))
    end
    -- Leisten, die das Spiel spaeter anlegt oder umbaut (Bearbeitungsmodus,
    -- Haltungen), bekommen ihr Aussehen beim naechsten Aktualisieren.
    if _G.C_Timer and _G.C_Timer.NewTicker then
        _G.C_Timer.NewTicker(0.5, K.Measured("Aktionsleisten", function() AB.WatchBar() AB.RescueBars() end))
    end
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "UPDATE_BONUS_ACTIONBAR",
        "UPDATE_SHAPESHIFT_FORMS", "PET_BAR_UPDATE", "ACTIONBAR_SLOT_CHANGED",
        "ACTIONBAR_SHOWGRID", "ACTIONBAR_HIDEGRID" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    ev:SetScript("OnEvent", K.Measured("Aktionsleisten", function(_, event)
        if event == "ACTIONBAR_SHOWGRID" then gridShown = true
        elseif event == "ACTIONBAR_HIDEGRID" then gridShown = false end
        -- ACTIONBAR_SLOT_CHANGED kommt oft in Schueben (Haltung, Procs,
        -- Gegenstaende) - einmal je Fuenftelsekunde genuegt (6.6.1.8).
        if event == "ACTIONBAR_SLOT_CHANGED" then AB.RefreshSoon() return end
        SkinAll()
        UpdateBackdrops()
        if event == "PLAYER_ENTERING_WORLD" then
            K.AfterCombat(Place) K.AfterCombat(Arrange)
            wipe(given)
            if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(8, function() AB.LearnSpots(false) AB.TellStranded() end) end
        end
        -- Neue Haltung gelernt: die Haltungsleiste waechst mit.
        if event == "UPDATE_SHAPESHIFT_FORMS" then K.AfterCombat(Arrange) end
    end))
end

--------------------------------------------------
-- Wandert Leiste 1? (1.1.39.2)
--------------------------------------------------
-- Zweimal je Sekunde nur LESEN: Oberkante der ersten Taste. Springt sie,
-- merkt sich WeintCodex, was sich dabei geaendert hat (Hoehe und Unterkante
-- der Leiste, Groesse, Mikromenue - in der Vorlage des Spiels haengt die
-- Hauptleiste daran). Steht in der Spur der Fehlerberichte und in
-- /wcui pruefen. Eine Messung, kein Eingriff.
AB.moves = {}
AB.MOVES_MAX = 8
local seen = {}
local function Diff(label, was, now)
    if not (was and now) or math.abs(was - now) < 0.5 then return "" end
    return string.format(" · %s %.0f>%.0f", label, was, now)
end
function AB.WatchBar()
    local bar, b = BarFrame(BAR_BUTTONS[1]), _G.ActionButton1
    if not (bar and type(b) == "table" and b.GetTop) then return false end
    local top = Num(b, "GetTop")
    local micro = _G.MicroMenuContainer
    local h, low, sc = Num(bar, "GetHeight"), Num(bar, "GetBottom"), Num(bar, "GetEffectiveScale")
    local mb = type(micro) == "table" and Num(micro, "GetBottom") or nil
    local moved = false
    if top and seen.top and math.abs(top - seen.top) >= 1 then
        moved = true
        local text = string.format("Leiste 1 wandert %+.0f", top - seen.top) .. (K.InCombat() and " (Kampf)" or "")
            .. Diff("Höhe", seen.h, h) .. Diff("unten", seen.low, low)
            .. Diff("Größe %", seen.sc and seen.sc * 100, sc and sc * 100) .. Diff("Mikromenü", seen.mb, mb)
        AB.moves[#AB.moves + 1] = text
        while #AB.moves > AB.MOVES_MAX do table.remove(AB.moves, 1) end
        local ER = WeintCodex.UIErrors
        if ER and ER.Trace then ER.Trace(text) end
    end
    if top then seen.top, seen.h, seen.low, seen.sc, seen.mb = top, h, low, sc, mb end
    return moved
end

--------------------------------------------------
-- Leiste oben links haengen geblieben (1.1.41.0)
--------------------------------------------------
-- Spieler mit Bildern: nach dem Einloggen liegen Leiste 2 und 3 oben links
-- in der Ecke; erst der Bearbeitungsmodus schiebt sie zurueck. Im Quelltext
-- der Oberflaeche des Spiels nachgelesen: beim Laden eines Layouts stellt es
-- ALLE Rahmen nach oben links und ordnet Leisten und Balken am Standardplatz
-- danach nur, wenn sie SICHTBAR sind. Wer eine Leiste im Bearbeitungsmodus an
-- einem Rahmen einrasten laesst, der spaeter ausgeblendet ist (Erfahrung auf
-- Stufe 60, Begleiter, Haltungen), dessen Leiste haengt dort oben fest. Im
-- Bearbeitungsmodus ist alles sichtbar, darum stimmt es danach wieder.
--
-- WeintCodex merkt sich den richtigen Platz, wenn er stimmt (nach dem
-- Bearbeitungsmodus, sonst einmal nach dem Einloggen), relativ zu Leiste 1
-- und nur zusammen mit dem gespeicherten Anker des Layouts. Haengt die
-- Leiste fest UND ist der Anker noch derselbe, kommt sie dorthin zurueck.
-- Kein gemerkter Platz -> nichts verschieben, nur ein Hinweis. Nie im Kampf,
-- nie im Bearbeitungsmodus, nie eine Leiste am Standardplatz (die stapelt das
-- Spiel auch im Kampf selbst). Gesetzt wird ueber die Grundfunktionen
-- (SetPointBase), damit WeintCodex nicht in die Buchfuehrung des Spiels
-- schreibt, wer woran haengt.
AB.RESCUE_TRIES = 5       -- je Laden bzw. Bearbeitungsmodus
AB.CORNER = 60            -- so nah an der Ecke gilt eine geloeste Leiste als gestrandet
AB.rescued, AB.stranded = {}, {}
local told = false

local function Anchor(f)
    if type(f) ~= "table" or type(f.GetPoint) ~= "function" then return nil end
    local ok, p, rel, rp, x, y = pcall(f.GetPoint, f, 1)
    if not ok then return nil end
    p, rp, x, y = K.Plain(p), K.Plain(rp), K.Plain(x), K.Plain(y)
    if type(p) ~= "string" then return nil end
    if type(rel) ~= "table" then rel = UIParent end
    return p, rel, rp, type(x) == "number" and x or 0, type(y) == "number" and y or 0
end
local function Shown(f)
    if type(f) ~= "table" or not f.IsShown then return false end
    local ok, v = pcall(f.IsShown, f)
    return ok and K.Bool(v, false) or false
end
-- 1.1.41.1 (derselbe Spieler, Bericht: "MultiBarBottomRight: ? an ?"): eine
-- Leiste ganz OHNE Anker ist da, aber nirgends zu sehen. Das Spiel loest den
-- alten Anker, und der neue scheitert (der Rahmen fehlt noch, oder beide
-- hingen im Kreis aneinander). Nur eine gemessene 0 zaehlt.
local function Lost(f)
    if type(f) ~= "table" or type(f.GetNumPoints) ~= "function" then return false end
    local ok, n = pcall(f.GetNumPoints, f)
    return ok and K.Plain(n) == 0
end
local isOther = {}
for _, n in ipairs(OTHER_BARS) do isOther[n] = true end

-- Haengt `f` (auch ueber andere Rahmen) an `target`?
local function DependsOn(f, target)
    for _ = 1, 10 do
        local p, rel = Anchor(f)
        if not p or rel == UIParent then return false end
        if rel == target then return true end
        f = rel
    end
    return true    -- zu tief: lieber nicht anfassen
end

-- Der Rahmen, an dem die Kette am Bildschirm haengt, und ob dazwischen eine
-- andere Leiste liegt (dann richtet sich diese mit ihr).
local function Root(bar)
    local f, via = bar, false
    for _ = 1, 10 do
        local p, rel, rp, x, y = Anchor(f)
        if not p then return nil end
        if rel == UIParent then return f, via, p, rp, x, y end
        f = rel
        for n in pairs(isOther) do if _G[n] == f then via = true end end
    end
    return nil
end

function AB.Stranded(bar)
    if not Shown(bar) then return false end
    if Lost(bar) then return true, bar end
    local f, via, p, rp, x, y = Root(bar)
    if not f or via or p ~= "TOPLEFT" or (rp ~= nil and rp ~= "TOPLEFT") then return false end
    if f == bar then return math.abs(x) <= AB.CORNER and math.abs(y) <= AB.CORNER, f end
    return math.abs(x) < 1 and math.abs(y) < 1 and not Shown(f), f
end

local function EditOpen()
    return Shown(_G.EditModeManagerFrame)
end

-- Der gespeicherte Anker der Leiste im aktiven Layout als Text - nur, wenn
-- sie an einem anderen Rahmen haengt; sonst nil.
local function SavedAnchor(bar, info)
    local PF = WeintCodex.UIProfile
    if not (PF and info and type(bar.system) == "number") then return nil end
    local l = info.layouts[(tonumber(info.activeLayout) or 0) - PF.PresetCount()]
    if type(l) ~= "table" or type(l.systems) ~= "table" then return nil end
    for _, s in ipairs(l.systems) do
        if s.system == bar.system and s.systemIndex == bar.systemIndex then
            local a = s.anchorInfo
            if s.isInDefaultPosition or type(a) ~= "table" or type(a.relativeTo) ~= "string"
                or a.relativeTo == "UIParent" then return nil end
            return string.format("%s>%s>%s %.1f %.1f", tostring(a.point), a.relativeTo, tostring(a.relativePoint),
                tonumber(a.offsetX) or 0, tonumber(a.offsetY) or 0), a.relativeTo
        end
    end
    return nil
end

local function MainBar() return BarFrame(BAR_BUTTONS[1]) end
local function Spots()
    local p = K.Profile()
    if not p then return nil end
    p.barSpots = p.barSpots or {}
    return p.barSpots
end

-- Den jetzigen Platz merken. fresh = der Bearbeitungsmodus ging gerade zu:
-- was jetzt steht, gilt; sonst nur, was noch nicht gemerkt ist.
function AB.LearnSpots(fresh)
    if EditOpen() then return false end
    local PF = WeintCodex.UIProfile
    local info = PF and PF.Layouts and PF.Layouts()
    local spots, main = Spots(), MainBar()
    if not (info and spots and Shown(main)) then return false end
    local ml, mb, ms = Num(main, "GetLeft"), Num(main, "GetBottom"), Num(main, "GetEffectiveScale")
    for _, n in ipairs(OTHER_BARS) do
        local bar = _G[n]
        if type(bar) == "table" and Shown(bar) then
            local sig = SavedAnchor(bar, info)
            if not sig then
                spots[n] = nil
            elseif not AB.Stranded(bar) and (fresh or not (spots[n] and spots[n].sig == sig)) then
                local _, via = Root(bar)
                local l, b, s = Num(bar, "GetLeft"), Num(bar, "GetBottom"), Num(bar, "GetEffectiveScale")
                if not via and ml and mb and ms and l and b and s and s > 0 then
                    spots[n] = { sig = sig, x = (l * s - ml * ms) / s, y = (b * s - mb * ms) / s }
                end
            end
        end
    end
    return true
end

function AB.RescueBars()
    if K.InCombat() or K.dragging or EditOpen() then return false end
    local done, info, spots, main = false, nil, nil, nil
    for _, n in ipairs(OTHER_BARS) do
        local bar = _G[n]
        if type(bar) == "table" and (given[bar] or 0) < AB.RESCUE_TRIES then
            local stuck = AB.Stranded(bar)
            if stuck then
                if not info then
                    local PF = WeintCodex.UIProfile
                    info = PF and PF.Layouts and PF.Layouts()
                    spots, main = Spots(), MainBar()
                    -- noch nicht so weit
                    if not (info and spots and Shown(main) and Num(main, "GetLeft") and Num(main, "GetBottom")) then return false end
                end
                -- Ohne gemerkten Platz genuegt ein Blick, sonst ein paar Versuche.
                given[bar] = (given[bar] or 0) + 1
                local sig = info and SavedAnchor(bar, info)
                local spot = sig and spots and spots[n]
                if sig then AB.stranded[n] = sig:match(">(.-)>") or "?" end
                if not (spot and spot.sig == sig) then
                    given[bar] = AB.RESCUE_TRIES
                else
                    local clear, set = bar.ClearAllPointsBase or bar.ClearAllPoints, bar.SetPointBase or bar.SetPoint
                    local ok, why = false, nil
                    pcall(clear, bar)
                    if not DependsOn(main, bar) then
                        ok, why = pcall(set, bar, "BOTTOMLEFT", main, "BOTTOMLEFT", spot.x, spot.y)
                    end
                    -- An Leiste 1 geht es nicht: dieselbe Stelle am Bildschirm. Eine
                    -- geloeste Leiste ohne Anker zu lassen hiesse, sie zu verstecken.
                    if not ok then
                        local ms, s = Num(main, "GetEffectiveScale") or 1, Num(bar, "GetEffectiveScale") or 1
                        if s <= 0 then s = 1 end
                        ok, why = pcall(set, bar, "BOTTOMLEFT", UIParent, "BOTTOMLEFT",
                            Num(main, "GetLeft") * ms / s + spot.x, Num(main, "GetBottom") * ms / s + spot.y)
                    end
                    if not ok then AB.rescueError = n .. ": " .. tostring(why) end
                    if ok and not AB.Stranded(bar) then
                        given[bar] = nil
                        done = true
                        AB.rescued[n] = (AB.rescued[n] or 0) + 1
                        local ER = WeintCodex.UIErrors
                        if ER and ER.Trace then ER.Trace(n .. " an den gemerkten Platz zurückgeholt") end
                    end
                end
            end
        end
    end
    if done then K.AfterCombat(Arrange) end
    return done
end
-- Acht Sekunden nach dem Laden haengt sie immer noch fest: es gibt keinen
-- gemerkten Platz. Einmal je Sitzung sagen, was hilft.
function AB.TellStranded()
    if told or EditOpen() then return false end
    for _, n in ipairs(OTHER_BARS) do
        local bar = _G[n]
        if AB.stranded[n] and type(bar) == "table" and AB.Stranded(bar) then
            told = true
            print(WeintCodex.AC .. "[WeintCodex]|r Eine Aktionsleiste steht nicht an ihrem Platz (oben links oder gar nicht zu sehen): Sie ist an einem Teil des Spiels eingerastet, der gerade fehlt. Öffne einmal den Bearbeitungsmodus (Esc → Bearbeitungsmodus) und schließe ihn wieder. WeintCodex merkt sich dann den Platz.")
            return true
        end
    end
    return false
end

AB._rescueReset = function() wipe(given) told = false end

-- Fuer /wcui pruefen: woran jede sichtbare Leiste haengt (jetzt und im
-- gespeicherten Layout), dazu die Rahmen, an denen Leisten einrasten.
AB.ANCHOR_FRAMES = { "MainActionBar", "MicroMenuContainer", "BagsBar", "MainStatusTrackingBarContainer",
    "SecondaryStatusTrackingBarContainer" }
local function NameOf(f)
    if f == UIParent then return "Bildschirm" end
    if type(f) ~= "table" or not f.GetName then return "?" end
    local ok, n = pcall(f.GetName, f)
    return ok and type(n) == "string" and n or "namenlos"
end
function AB.DescribeBars()
    local out, spots = {}, Spots() or {}
    local PF = WeintCodex.UIProfile
    local info = PF and PF.Layouts and PF.Layouts()
    -- Haengen gespeicherte Anker im Kreis? (a an b, b an a)
    local function Loop(name)
        local at, path = name, name
        for _ = 1, 8 do
            local _, rel = SavedAnchor(_G[at] or {}, info)
            if not rel then return nil end
            path = path .. " → " .. rel
            if rel == name then return path end
            at = rel
        end
        return nil
    end
    local function Add(n, bar)
        local p, rel, rp, x, y = Anchor(bar)
        local where = Lost(bar) and "OHNE ANKER"
            or p and string.format("%s an %s %s %.0f/%.0f%s", p, NameOf(rel), rp or "?", x, y,
                (rel ~= UIParent and not Shown(rel)) and " (ausgeblendet!)" or "")
            or "Anker nicht lesbar"
        local sig = SavedAnchor(bar, info)
        local spot, loop = spots[n], Loop(n)
        out[#out + 1] = n .. (Shown(bar) and "" or " (ausgeblendet)") .. ": " .. where
            .. (sig and (" · Layout: " .. sig) or "")
            .. (loop and (" · KREIS IM LAYOUT: " .. loop) or "")
            .. (Shown(bar) and isOther[n] and AB.Stranded(bar) and " · NICHT AN SEINEM PLATZ" or "")
            .. (spot and (spot.sig == sig and " · Platz gemerkt" or " · Platz gemerkt, passt nicht mehr zum Layout") or "")
            .. (AB.rescued[n] and (" · " .. AB.rescued[n] .. "× zurückgeholt, war eingerastet an " .. tostring(AB.stranded[n])) or "")
    end
    for _, n in ipairs(OTHER_BARS) do
        if type(_G[n]) == "table" and Shown(_G[n]) then Add(n, _G[n]) end
    end
    if #out > 0 then
        for _, n in ipairs(AB.ANCHOR_FRAMES) do
            if type(_G[n]) == "table" then Add(n, _G[n]) end
        end
        if AB.rescueError then out[#out + 1] = "Zurückholen gescheitert: " .. AB.rescueError end
    end
    return out
end

local soon = false
function AB.RefreshSoon()
    if soon then return end
    soon = true
    local function Run()
        soon = false
        SkinAll()
        UpdateBackdrops()
    end
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0.2, Run) else Run() end
end

--------------------------------------------------
-- Kontrolle wirkt nicht (6.30.48.0)
--------------------------------------------------
-- Beta-Test: "Wenn ich einen Zauber nicht auf jemanden nutzen kann, wie
-- Sheep auf Untote, oben links ein kleiner roter Punkt." Welche Kontrolle
-- auf welche Kreaturenart wirkt, sagt der Client nicht - die Regeln sind
-- die von Classic (Art `classic`), je Zauber ueber die ID des ersten
-- Rangs, verglichen wird der Name (jeder Rang). Die Art des Ziels kommt vom
-- Client (UnitCreatureType); unbekannt, geheim oder "Nicht angegeben" ->
-- kein Punkt ("weiss nicht" ist nicht "wirkt nicht").
AB.CC_SOURCE = "classic"
AB.CC_RULES = {
    [118]  = { Humanoid = true, Beast = true, Critter = true },   -- Verwandlung
    [2637] = { Beast = true, Dragonkin = true },                  -- Winterschlaf
    [9484] = { Undead = true },                                   -- Untote fesseln
    [710]  = { Demon = true, Elemental = true },                  -- Verbannen
    [6770] = { Humanoid = true },                                 -- Kopfnuss
    [1513] = { Beast = true },                                    -- Wildtier aengstigen
    [2878] = { Undead = true },                                   -- Untote vertreiben
    -- 6.53.1.0 (Beta-Test: "Exorzismus vom Paladin ist nicht drin"):
    -- keine Kontrolle, aber dieselbe Frage - wirkt nur auf Untote und Daemonen.
    [879]  = { Undead = true, Demon = true },                     -- Exorzismus
    [2812] = { Undead = true, Demon = true },                     -- Heiliger Zorn
}
-- Kreaturenarten des Clients (deutsch und englisch) -> Schluessel.
AB.CREATURE = {
    ["Humanoid"] = "Humanoid", ["Humanoide"] = "Humanoid",
    ["Beast"] = "Beast", ["Wildtier"] = "Beast",
    ["Critter"] = "Critter", ["Kleintier"] = "Critter", ["Tier"] = "Critter",
    ["Undead"] = "Undead", ["Untoter"] = "Undead", ["Untote"] = "Undead",
    ["Demon"] = "Demon", ["Dämon"] = "Demon",
    ["Elemental"] = "Elemental", ["Elementar"] = "Elemental",
    ["Dragonkin"] = "Dragonkin", ["Drachkin"] = "Dragonkin", ["Drache"] = "Dragonkin",
    ["Giant"] = "Giant", ["Riese"] = "Giant",
    ["Mechanical"] = "Mechanical", ["Mechanisch"] = "Mechanical",
}
local ccByName
local function CCRules()
    if ccByName then return ccByName end
    local cs = _G.C_Spell
    local t, any = {}, false
    for id, rule in pairs(AB.CC_RULES) do
        local ok, n = pcall(cs and cs.GetSpellName or _G.GetSpellInfo, id)
        n = ok and K.Plain(n) or nil
        if type(n) == "string" and n ~= "" then t[n] = rule any = true end
    end
    if any then ccByName = t end
    return t
end
AB.CCRules = CCRules

-- Art des Ziels als Schluessel, oder nil (kein Ziel, unbekannt, geheim).
function AB.TargetKind()
    if not K.Bool(_G.UnitExists and _G.UnitExists("target"), false) then return nil end
    if not K.Bool(_G.UnitCanAttack and _G.UnitCanAttack("player", "target"), false) then return nil end
    local ok, ct = pcall(_G.UnitCreatureType, "target")
    ct = ok and K.Plain(ct) or nil
    return type(ct) == "string" and AB.CREATURE[ct] or nil
end

-- Wirkt die Aktion beim Ziel nicht? true nur, wenn sicher.
function AB.CCBlocked(slot, kind)
    if not kind or type(slot) ~= "number" or type(_G.GetActionInfo) ~= "function" then return false end
    local ok, at, id = pcall(_G.GetActionInfo, slot)
    at, id = ok and K.Plain(at) or nil, ok and K.Plain(id) or nil
    if at ~= "spell" or type(id) ~= "number" then return false end
    local cs = _G.C_Spell
    local okN, n = pcall(cs and cs.GetSpellName or _G.GetSpellInfo, id)
    n = okN and K.Plain(n) or nil
    local rule = type(n) == "string" and CCRules()[n]
    return rule and not rule[kind] or false
end

function AB.UpdateCC()
    local kind = Opt("ccDot") and AB.TargetKind() or nil
    for b, d in pairs(skinned) do
        if d.cc then
            local slot = K.Plain(b.action)
            local blocked = kind and AB.CCBlocked(slot, kind) or false
            if blocked ~= d.ccShown then
                d.ccShown = blocked
                d.cc:SetShown(blocked)
            end
        end
    end
end

local ccEv = CreateFrame("Frame")
ccEv:RegisterEvent("PLAYER_TARGET_CHANGED")
ccEv:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
ccEv:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
ccEv:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
ccEv:SetScript("OnEvent", WeintCodex.Measured("Aktionsleisten", function()
    if not K.IsActive(KEY) then return end
    local ok, err = pcall(AB.UpdateCC)
    if not ok then K.Report("aktionsleisten", err) end
end))

local function px(v) return string.format("%d px", v) end

K.Register({
    key = KEY, group = "ui", order = 30,
    title = "Aktionsleisten",
    description = "Die Knöpfe des Spiels im Stil von WeintCodex: flach, mit feinem Rand, eigener Schrift und rotem Symbol außer Reichweite.",
    defaults = defaults,
    Enable = Enable,
    OnSetting = function(key)
        if not K.IsActive(KEY) or key == "editBar" then return end
        SkinAll()
        K.AfterCombat(Place)
        K.AfterCombat(Arrange)
        -- Von "Maus darueber" zurueck: die Leiste gehoert wieder "Ruhe und Kampf".
        if type(key) == "string" and key:find("_show", 1, true) and WeintCodex.UIPresence.Apply then
            WeintCodex.UIPresence.Apply(true)
        end
    end,
    pages = {
        { key = "allgemein", label = "Allgemein", build = function(B)
            -- 6.9.0.7: ganz oben statt ganz unten (Beta-Test: "ziemlich weit
            -- unten") - verschieben ist das, was man hier am oeftesten sucht.
            B:Section("Lage und Größe")
            B:GameEditMode("Verschieben geht im Bearbeitungsmodus des Spiels – der Knopf führt hin, und beim Schließen bist du wieder hier. Größe, Abstand und Anzahl der Knöpfe stellst du je Leiste auf der Seite „Leisten“ ein.")
            B:Section("Knöpfe")
            B:Row({ type = "toggle", label = "Rand anzeigen", key = "border" },
                  { type = "toggle", label = "Symbol rot außer Reichweite", key = "rangeColor" })
            B:Row({ type = "toggle", label = "Fläche hinter jeder Leiste", key = "barBackdrop",
                    description = "Die Knöpfe stehen auf einer gemeinsamen dunklen Fläche mit feinem Rand." },
                  { type = "toggle", label = "Blätterpfeile ausblenden", key = "hidePaging", reload = true,
                    description = "Pfeile und Seitenzahl neben Leiste 1. Umblättern geht weiter mit Umschalt+Mausrad." })
            B:Row({ type = "dropdown", label = "Leere Plätze", key = "emptySlots", items = {
                        { value = "hide",  text = "Ausblenden (beim Ziehen sichtbar)" },
                        { value = "faint", text = "Sichtbar, zurückgenommen" },
                        { value = "game",  text = "Wie im Spiel" } } },
                  { type = "empty" })
            B:Section("Texte")
            B:Row({ type = "toggle", label = "Tastenkürzel", key = "hotkeys" },
                  { type = "toggle", label = "Kurze Tastenkürzel", key = "shortHotkeys",
                    description = "„M4“ statt „Maustaste 4“, „S1“ statt „s-1“.",
                    disabled = function() return not K.Get(KEY, "hotkeys") end })
            B:Row({ type = "toggle", label = "Makronamen", key = "macroNames" },
                  { type = "empty" })
            B:Section("Anordnung")
            B:Row({ type = "dropdown", label = "Mikromenü", key = "microMenu", reload = true, items = {
                        { value = "left", text = "Klein unten links" },
                        { value = "game", text = "Wie im Spiel" } } },
                  { type = "slider", label = "Größe des Mikromenüs", key = "microScale", min = 60, max = 120, step = 5,
                    format = function(v) return string.format("%d %%", v) end,
                    disabled = function() return K.Get(KEY, "microMenu") ~= "left" end })
            B:Row({ type = "dropdown", label = "Mikromenü sichtbar", key = "microShow", items = {
                        { value = "always",    text = "Immer" },
                        { value = "mouseover", text = "Nur bei Maus darüber" } } },
                  { type = "dropdown", label = "Taschenleiste sichtbar", key = "bagsShow", items = {
                        { value = "always",    text = "Immer" },
                        { value = "mouseover", text = "Nur bei Maus darüber" } } })
            B:Row({ type = "dropdown", label = "Taschenleiste", key = "bagsBar", reload = true, items = {
                        { value = "right", text = "Unten rechts" },
                        { value = "game",  text = "Wie im Spiel" } } },
                  { type = "slider", label = "Größe der Taschenleiste", key = "bagsScale", min = 60, max = 140, step = 5,
                    format = function(v) return string.format("%d %%", v) end,
                    disabled = function() return K.Get(KEY, "bagsBar") ~= "right" end })
            B:Note("Solange hier nicht „Wie im Spiel“ steht, bestimmt WeintCodex den Platz von Mikromenü und Taschenleiste: verschieben im Gestaltungsmodus von WeintCodex (ziehen, Umschalt+Rechtsklick setzt zurück), nicht im Bearbeitungsmodus des Spiels – dort bleibt der Platz von WeintCodex. Mit „Wie im Spiel“ verschiebt sie der Bearbeitungsmodus.")
            B:Section("Welche Leisten es gibt")
            B:Note("Welche Leisten es überhaupt gibt, bestimmt das Spiel (Esc → Optionen → Aktionsleisten). Eigene Leisten baut WeintCodex bewusst nicht: fürs Umblättern bei Haltung, Gestalt und Fahrzeug bräuchten sie eine Funktion, die dem Forever-Client derzeit fehlt – WeintCodex ordnet die Knöpfe des Spiels.")
            -- 6.10.1.0: Randfarbe, Schriftgroessen und Kleinigkeiten am Symbol zugeklappt.
            B:Advanced()
            B:Section("Feinheiten der Knöpfe")
            B:Row({ type = "toggle", label = "Mikromenü im WeintCodex-Stil", key = "microSkin", reload = true,
                    description = "Die Symbole auf einer Kachel, ohne Rahmen und Flächen des Spiels." },
                  { type = "toggle", label = "Taschenleiste im WeintCodex-Stil", key = "bagsSkin", reload = true,
                    description = "Flache Taschenplätze mit feinem Rand statt der goldenen Rahmen." })
            B:Row({ type = "toggle", label = "Roter Punkt: Kontrolle wirkt nicht", key = "ccDot",
                    description = "Oben links am Knopf, wenn Verwandlung, Kopfnuss, Fesseln, Verbannen, Exorzismus & Co. beim Ziel nicht wirken – etwa Verwandlung auf Untote. Regeln wie in Classic." },
                  { type = "empty" })
            B:Row({ type = "color", label = "Randfarbe", key = "borderColor",
                    disabled = function() return not K.Get(KEY, "border") end },
                  { type = "toggle", label = "Schatten am Symbol", key = "iconShade" })
            B:Row({ type = "toggle", label = "Greifen an den Enden ausblenden", key = "hideEndCaps", reload = true },
                  { type = "toggle", label = "Reichweitenpunkt ausblenden", key = "hideRangeDot",
                    description = "Der Punkt auf Knöpfen ohne Taste – die rote Schicht zeigt die Reichweite schon." })
            B:Section("Schrift")
            B:Row({ type = "toggle", label = "Abklingzahl in WeintCodex-Schrift", key = "cooldownFont", reload = true },
                  { type = "slider", label = "Größe der Abklingzahl", key = "cooldownSize", min = 10, max = 24, step = 1, format = px,
                    disabled = function() return not K.Get(KEY, "cooldownFont") end })
            B:Row({ type = "slider", label = "Größe der Tastenkürzel", key = "hotkeySize", min = 8, max = 18, step = 1, format = px,
                    disabled = function() return not K.Get(KEY, "hotkeys") end },
                  { type = "slider", label = "Größe der Stapelzahl", key = "countSize", min = 8, max = 20, step = 1, format = px })
        end },
        { key = "leisten", label = "Leisten", build = function(B)
            local game = function() return K.Get(KEY, "layout") ~= "wc" end
            local function Sel() return K.Get(KEY, "editBar") or 1 end
            local function Bar() return BAR_BUTTONS[Sel()] or BAR_BUTTONS[1] end
            -- Die Regler gelten der gewaehlten Leiste: sie lesen und
            -- schreiben b<n>_<wert>.
            local function Per(k, extra)
                local spec = extra or {}
                spec.get = function() return K.Get(KEY, "b" .. Sel() .. "_" .. k) end
                spec.set = function(v) K.Set(KEY, "b" .. Sel() .. "_" .. k, v) end
                return spec
            end
            -- 6.26.11.0: welche Leisten es gibt, schaltet das Spiel ein.
            -- 6.114.0.0 (Wunsch: "WeintCodex soll die Leisten ausblenden
            -- koennen"): dieselben Schalter wie in den Optionen des Spiels,
            -- nie im Kampf.
            B:Section("Leisten des Spiels")
            local SH = WeintCodex.UIShare
            if SH and SH.BarToggles() then
                local function BarCell(n)
                    if n > 8 then return { type = "empty" } end
                    return { type = "toggle", label = "Aktionsleiste " .. n,
                             get = function() return SH.BarOn(n) end,
                             set = function(v)
                                 local ok, why = SH.SetBar(n, v)
                                 if not ok then print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Aktionsleiste " .. n .. " nicht umgeschaltet: " .. tostring(why) .. ".") end
                             end }
                end
                for n = 2, 8, 2 do B:Row(BarCell(n), BarCell(n + 1)) end
            else
                B:GameSettings("Weitere Leisten schaltet das Spiel ein: Optionen → Aktionsleisten.",
                    "Leiste hinzufügen (Optionen des Spiels)", WeintCodex.UIOptions.ACTIONBAR_NAMES)
            end
            B:Section("Anordnung")
            B:Row({ type = "dropdown", label = "Wer ordnet die Knöpfe", key = "layout", items = {
                        { value = "wc",   text = "WeintCodex (je Leiste)" },
                        { value = "game", text = "Bearbeitungsmodus des Spiels" } } },
                  { type = "empty" })
            B:GameEditMode("Verschieben: im Gestaltungsmodus von WeintCodex – die Leiste ziehen, beim Loslassen setzt das Spiel sie an den neuen Platz (über das Layout „WeintCodex“, nur außerhalb des Kampfes). Der Bearbeitungsmodus des Spiels geht weiterhin.")
            local items = {}
            for i, e in ipairs(BAR_BUTTONS) do items[i] = { value = i, text = e.label } end
            B:Section("Leiste")
            -- 1.0.2.7: unsichtbarer Zeuge - solange er sichtbar ist (diese
            -- Seite offen), ist die gewaehlte Leiste markiert.
            B:Row({ type = "custom", height = 1, create = function(parent)
                        local w = CreateFrame("Frame", nil, parent)
                        w:SetSize(1, 1)
                        w:SetScript("OnShow", function(self) AB.MarkBar(Sel(), self) end)
                        AB.MarkBar(Sel(), w)
                        return w
                    end }, nil)
            B:Row({ type = "dropdown", label = "Leiste", key = "editBar", items = items },
                  Per("show", { type = "dropdown", label = "Sichtbar", items = {
                        { value = "always",    text = "Immer (Ruhe und Kampf)" },
                        { value = "mouseover", text = "Nur bei Maus darüber" } } }))
            B:Row(Per("size", { type = "slider", label = "Symbolgröße", min = 16, max = 64, step = 1, format = px, disabled = game }),
                  Per("spacing", { type = "slider", label = "Abstand", min = 0, max = 12, step = 1, format = px, disabled = game }))
            B:Row(Per("perRow", { type = "slider", label = "Knöpfe je Reihe", min = 1, max = 12, step = 1,
                        format = function(v) return tostring(v) end, disabled = game }),
                  Per("count", { type = "slider", label = "Anzahl Knöpfe", min = 1, max = 12, step = 1,
                        format = function(v) return tostring(math.min(v, Bar().n)) end, disabled = game }))
            B:Row(Per("backdrop", { type = "toggle", label = "Fläche hinter der Leiste",
                        disabled = function() return not K.Get(KEY, "barBackdrop") end }),
                  Per("start", { type = "dropdown", label = "Knopf 1 steht", disabled = game, items = {
                        { value = "topleft",     text = "Oben links" },
                        { value = "bottomleft",  text = "Unten links (unterste Reihe zuerst)" },
                        { value = "topright",    text = "Oben rechts" },
                        { value = "bottomright", text = "Unten rechts" } } }))
            B:Note("Tipp: Knöpfe je Reihe 1 macht eine Leiste senkrecht, 6 bei 12 Knöpfen zwei Reihen. Die Tasten jenseits der Anzahl wirken weiter, ihre Knöpfe sind nur ausgeblendet. Umordnen geht nur außerhalb des Kampfes.")
        end },
    },
})

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/actionbars.lua", function() return { skinned = skinned, hotkeyHooked = hotkeyHooked, cut = cut, fadeAlpha = fadeAlpha, hookedAlpha = hookedAlpha, ART_KEYS = ART_KEYS, EDGE_KEYS = EDGE_KEYS, MICRO_PARTS = MICRO_PARTS, registered = registered, MAIN_BARS = MAIN_BARS } end)
