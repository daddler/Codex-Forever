--------------------------------------------------
-- WeintCodex :: Navigation (Tab System)
--------------------------------------------------

WeintCodex.Navigation = {}

local C = WeintCodex.Colors
local activeTab = nil

-- Navigationsspalte (Entwurf 1a): ausgeschriebene Eintraege in drei Gruppen
-- statt der frueheren 64-px-Icon-Rail. id, vorgerendertes Icon (Vektorpfade
-- kann WoW zur Laufzeit nicht zeichnen, siehe media/icons/) und Beschriftung.
--
-- feature: benötigte Freigabe aus dem Zugriffsprofil (core/access.lua). Nur
-- Tabs, deren gesamter Inhalt gildenintern ist, tragen eine - die übrigen
-- gaten innerhalb der Seite, damit ihr neutraler Teil offen bleibt.
--
-- "uebersicht" und "academy" sind mit 2.0 dazugekommen: die Startseite ist im
-- Entwurf ein eigener Navigationspunkt, und die Academy haengt nicht mehr in
-- der Charakter-Unternavigation, sondern steht gleichberechtigt daneben.
--
-- `label` ist die Beschriftung in der Spalte UND der Kopf des Sperr-Tooltips;
-- die Reihenfolge dieser Tabelle ist die Reihenfolge der Spalte.
local ICON_PATH = "Interface\\AddOns\\WeintCodex\\media\\icons\\"
local tabs = {
    -- SEIT 6.13.0.0: DIE SPALTE IST DIE INFORMATIONSARCHITEKTUR, NICHT
    -- DIE GESCHICHTE DER FUNKTIONEN. Vier Gruppen, je eine Frage:
    --   Leveln  mein Charakter und sein Weg - Cockpit, Zustand, Lehrer,
    --           Dungeonwissen (Uebersicht = was jetzt wichtig ist,
    --           Dungeons = nachschlagen; die Uebersicht verlinkt nur)
    --   Gruppe  zusammen spielen - Bereitschaft (Gruppencheck), Inhalt
    --           (Schlachtzuege), Organisation (Anmeldung, Kalender)
    --   Gilde   was die Gilde teilt (Materialien)
    --   System  Technik - Companion mit Synchronisierung und Import,
    --           Einstellungen
    -- Die Spalte ist stabil: nichts blendet sich nach Stufe ein oder aus.
    -- Den Kontext liefert die Uebersicht. Import steht nicht mehr hier,
    -- sondern als Reiter unter Companion (SUBTABS unten) - die ID
    -- "import" lebt weiter fuer /wc import, Suche und Verweise.
    -- (6.6.2.1 hatte die Spalte nach dem geordnet, was ansteht; der
    -- Gruppencheck stand unter Leveln, Import unter Gilde.)
    -- Design 12/2026 (docs/design/2026-12/funktionsinventur-und-zuordnung.md,
    -- A1): vier Gruppen nach dem, was der Spieler gerade will - Heute,
    -- Fortschritt, Instanzen, Gruppe & Gilde - und unten angeheftet
    -- Companion (mit Status) und Einstellungen. Die IDs bleiben, nur
    -- Beschriftung und Reihenfolge aendern sich: "taschen" heisst jetzt
    -- Inventar, "materialien" Gildenbank. Gemerkte Seiten, /wc-Befehle,
    -- Suche und Verweise treffen dadurch weiter.
    { id = "uebersicht", icon = ICON_PATH .. "nav_uebersicht", label = "Übersicht",
      group = "Heute" },
    { id = "charakter",  icon = ICON_PATH .. "nav_charakter",  label = "Charakter" },
    -- Seit 6.25.0.0 (bis 12/2026 "Taschen"): was deine Charaktere tragen
    -- (modules/bags.lua). Ohne feature: der eigene Bestand.
    { id = "taschen",    icon = ICON_PATH .. "nav_taschen",    label = "Inventar",
      oldLabel = "Taschen" },

    -- Seit 6.6.0.0: was der Klassenlehrer lehrt (modules/trainer.lua).
    { id = "lehrer",     icon = ICON_PATH .. "nav_lehrer",     label = "Lehrer",
      group = "Fortschritt" },
    -- Seit 6.14.0.0: Rezepte und Lehrer der Berufe (modules/professions.lua).
    { id = "berufe",     icon = ICON_PATH .. "nav_berufe",     label = "Berufe" },
    -- Buecher, Schlafsack, Ruf (modules/books.lua). Kennung bleibt "buecher".
    { id = "buecher",    icon = ICON_PATH .. "nav_buecher",    label = "Entdecken" },
    -- 1.0.10.0: Einstimmungen, Tier 0, Dungeons ab 55, Ruf (modules/endgame.lua).
    { id = "endgame",    icon = ICON_PATH .. "nav_endgame",    label = "Endgame" },

    -- Die Dungeons, ohne feature (data/dungeons.lua). Gildenintern sind
    -- allein die Rollen-Tipps des Bots, und die gaten in der Seite.
    { id = "dungeons",   icon = ICON_PATH .. "nav_dungeons",   label = "Dungeons",
      group = "Instanzen" },
    -- Die Schlachtzuege: Bestand aus data/raids.lua, nicht vom Bot.
    { id = "raids",      icon = ICON_PATH .. "nav_bosse",      label = "Schlachtzüge" },
    -- Beute (modules/lootbook.lua) mit Wunschliste.
    { id = "beute",      icon = ICON_PATH .. "nav_beute",      label = "Beute" },

    -- Bewusst OHNE feature: der Gruppencheck liest nur die Ausruestung der
    -- Leute neben einem - dieselbe Auskunft wie "Untersuchen".
    { id = "gruppe",     icon = ICON_PATH .. "nav_gruppe",     label = "Gruppencheck",
      group = "Gruppe & Gilde" },
    -- Anmeldung + Kalender; gesperrt wird je Gruppe (PLAN_FEATURES).
    { id = "anmeldung",  icon = ICON_PATH .. "nav_kalender",   label = "Raidplanung" },
    -- Bis 12/2026 "Materialien" (modules/materials.lua).
    { id = "materialien", icon = ICON_PATH .. "nav_materialien", label = "Gildenbank",
      oldLabel = "Materialien", feature = "materials.view" },

    -- Unten angeheftet: Technik. Der Companion-Eintrag traegt den Zustand
    -- der Bruecke (frueher die Kontozeile am Fuss der Spalte).
    { id = "companion",  icon = ICON_PATH .. "nav_companion",  label = "Companion",
      pinned = true },
    -- Bewusst OHNE feature: eine gesperrte Einstellungsseite wuerde den Weg
    -- versperren, ueber den man abstellt, was einen gestoert hat.
    { id = "settings",   icon = ICON_PATH .. "nav_einstellungen", label = "Einstellungen",
      pinned = true },
}

-- Bereiche OHNE eigenen Eintrag in der Spalte: ein Reiter unter einem
-- anderen. GoToTab/SwitchTo nehmen die ID weiter an, oeffnen den Bereich
-- und markieren in der Spalte den Eintrag, unter dem er steht. Seit
-- 6.13.0.0: Import (Strings des Discord-Bots einfuegen) ist ein Kanal
-- der Synchronisierung und steht unter Companion.
local SUBTABS = {
    import = { tab = "companion", sub = "import" },
    -- 6.15.0.0: Klassenquests als Reiter unter Lehrer.
    klassenquests = { tab = "lehrer", sub = "quests" },
    -- Wildtierkunde als dritter Reiter unter Lehrer (nur Jaeger).
    wildtierkunde = { tab = "lehrer", sub = "beasts" },
    -- 1.0.5.36: Teleport & Portale als Reiter unter Lehrer (nur Magier).
    portale = { tab = "lehrer", sub = "portals" },
    -- 6.61.1.0: Kalender als Gruppe unter Raidplanung.
    kalender = { tab = "anmeldung", sub = "kalender" },
}

-- Freigaben innerhalb der Raidplanung: je Gruppe, nicht je Eintrag.
WeintCodex.Navigation.PLAN_FEATURES = { anmeldung = "raids.view", kalender = "calendar.view" }
WeintCodex.Navigation.SUBTABS = SUBTABS

-- Die Spalte zum Nachlesen (Pruefung, Doku): id, label, group, feature.
function WeintCodex.Navigation.Tabs()
    local out = {}
    for i, t in ipairs(tabs) do
        out[i] = { id = t.id, label = t.label, group = t.group, feature = t.feature,
                   pinned = t.pinned, oldLabel = t.oldLabel }
    end
    return out
end

-- Die Hoehenrechnung dieser Spalte steht weiter unten als Funktion
-- (NavColumnHeight/NavColumnBudget) und wird vom kopflosen Prueflauf
-- gegengerechnet. Sie war bis 5.1.0.0 ein Kommentar, den man beim
-- Ergaenzen eines Eintrags haette lesen muessen.

-- tabId -> Feature, einzige Quelle bleibt die tabs-Tabelle oben.
local tabFeature = {}

function WeintCodex.Navigation.GetTabFeatures()
    return tabFeature
end

-- Kurzform mit Fallback: ohne geladenes Access-Modul ist alles erlaubt.
local function Can(featureKey)
    if not (WeintCodex.Access and WeintCodex.Access.Can) then return true end
    return WeintCodex.Access.Can(featureKey)
end

local tabButtons = {}

local NAV_ITEM_H   = 33   -- 6.25.0.0: 38 -> 35; 1.0.10.0: 33, Platz fuer "Endgame"
local NAV_ITEM_GAP = 1
local NAV_PAD      = 12
local NAV_GROUP_H  = 24   -- Gruppenlabel inkl. 4 px Abstand darunter
local NAV_GROUP_TOP= 11   -- Luft ueber einer neuen Gruppe; 12/2026 13 -> 11 fuer das Suchfeld
local NAV_GLYPH    = 18

-- WAS DIE SPALTE BELEGT, UND WAS IHR ZUSTEHT - ausgerechnet statt
-- geschaetzt, weil der Fehler sonst erst auffaellt, wenn der letzte
-- Eintrag unter der Kontozeile verschwunden ist. Und lautlos: ein
-- Eintrag, den man nicht sieht, sieht nicht aus wie ein Fehler,
-- sondern wie eine Funktion, die es nicht gibt.
--
-- NavColumnHeight() rechnet denselben y-Zaehler nach, den der Aufbau
-- unten laeuft. NavColumnBudget() ist die Hoehe, die beim KLEINSTEN
-- Fenster zur Verfuegung steht. `.github/tests/load_test.lua` haelt
-- die beiden gegeneinander - damit ist aus dem Kommentar "wer hier
-- etwas ergaenzt, rechnet nach" eine Pruefung geworden.
-- Design 12/2026: die Kontozeile am Fuss ist im Companion-Eintrag
-- aufgegangen (Name und Lieferstand stehen dort). Unten angeheftet
-- stehen Companion (zweizeilig, mit Status) und Einstellungen; oben
-- das Suchfeld (Etappe 2). Alles zusammen muss in die Hoehe passen,
-- die das KLEINSTE Fenster unter der Titelleiste laesst.
local NAV_FOOTER_H   = 0
local NAV_PINNED_H   = 40   -- Companion zweizeilig; Einstellungen nutzt NAV_ITEM_H
local NAV_PINNED_SEP = 13   -- Trennlinie ueber den angehefteten Eintraegen
local NAV_SEARCH_H   = 40   -- Suchfeld oben in der Leiste (Etappe 2), 30 hoch + Luft
WeintCodex.Navigation.SEARCH_H = NAV_SEARCH_H

local function PinnedHeight(tabDef)
    return tabDef.id == "companion" and NAV_PINNED_H or NAV_ITEM_H
end

function WeintCodex.Navigation.NavColumnHeight()
    local h = NAV_PAD + NAV_SEARCH_H
    local pinned = NAV_PAD + NAV_PINNED_SEP
    for _, tabDef in ipairs(tabs) do
        if tabDef.pinned then
            pinned = pinned + PinnedHeight(tabDef) + NAV_ITEM_GAP
        else
            if tabDef.group then h = h + NAV_GROUP_TOP + NAV_GROUP_H end
            h = h + NAV_ITEM_H + NAV_ITEM_GAP
        end
    end
    return h + pinned
end

function WeintCodex.Navigation.NavColumnBudget()
    local limits = WeintCodex.WindowLimits or {}
    local minH   = limits.minH or 780
    return minH - (WeintCodex.Metrics.TITLEBAR_H or 40) - NAV_FOOTER_H
end

-- Icon- und Textfarbe an EINER Stelle: aktiv > gesperrt > Hover > Ruhe. Ohne
-- diesen gemeinsamen Weg würde jedes der drei Skripte (SetTabActive, OnEnter,
-- OnLeave) die Sperr-Abdunklung beim nächsten Ereignis überschreiben.
local function TintIcon(btn, isActive, isHover)
    local iconCol, textCol
    if btn._locked or btn._levelLocked then
        iconCol = isActive and C.textDim or C.textGhost
        textCol = iconCol
    elseif isActive then
        iconCol, textCol = C.accent, C.textBright
    elseif isHover then
        iconCol, textCol = C.textMuted, C.textNormal
    else
        iconCol, textCol = C.textDim, C.textMuted
    end
    btn._icon:SetVertexColor(iconCol[1], iconCol[2], iconCol[3])
    btn._label:SetTextColor(textCol[1], textCol[2], textCol[3])
end

local function SetTabActive(btn, isActive)
    if isActive then
        btn._bg:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1.0)
        btn._bar:Show()
        btn._label:SetFont(WeintCodex.Fonts.sansMedium, 13, "")
        for _, t in pairs(btn._corners or {}) do t:Show() end
    else
        btn._bg:SetColorTexture(0, 0, 0, 0)
        btn._bar:Hide()
        btn._label:SetFont(WeintCodex.Fonts.sans, 13, "")
        for _, t in pairs(btn._corners or {}) do t:Hide() end
    end
    TintIcon(btn, isActive, false)
end

-- Aufbau der Spalte: Gruppenlabels und Eintraege laufen auf einem
-- gemeinsamen y-Zaehler, damit eine neue Gruppe die folgenden Eintraege
-- automatisch nach unten schiebt.
do
    local rail = WeintCodex.NavColumn
    local y = -NAV_PAD - NAV_SEARCH_H
    -- Angeheftete Eintraege laufen von unten nach oben.
    local pinnedList = {}
    for _, tabDef in ipairs(tabs) do
        if tabDef.pinned then table.insert(pinnedList, tabDef) end
    end
    local pinnedY = {}
    local yb = NAV_PAD
    for i = #pinnedList, 1, -1 do
        pinnedY[pinnedList[i].id] = yb
        yb = yb + PinnedHeight(pinnedList[i]) + NAV_ITEM_GAP
    end
    local sep = rail:CreateTexture(nil, "ARTWORK")
    sep:SetHeight(1)
    sep:SetPoint("BOTTOMLEFT",  rail, "BOTTOMLEFT",  NAV_PAD, yb + 6)
    sep:SetPoint("BOTTOMRIGHT", rail, "BOTTOMRIGHT", -NAV_PAD, yb + 6)
    sep:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)
    WeintCodex.Navigation._pinnedSep = sep

    for _, tabDef in ipairs(tabs) do
        if tabDef.group and not tabDef.pinned then
            local lbl = WeintCodex.Eyebrow(rail, tabDef.group, { color = "textFaint", size = 10 })
            lbl:SetPoint("TOPLEFT", rail, "TOPLEFT", NAV_PAD + 11, y - NAV_GROUP_TOP + 4)
            WeintCodex.Navigation._groupLabels = WeintCodex.Navigation._groupLabels or {}
            table.insert(WeintCodex.Navigation._groupLabels, lbl)
            y = y - NAV_GROUP_TOP - NAV_GROUP_H
        end

        local btn = CreateFrame("Button", nil, rail)
        if tabDef.pinned then
            btn:SetHeight(PinnedHeight(tabDef))
            btn:SetPoint("BOTTOMLEFT",  rail, "BOTTOMLEFT",  NAV_PAD, pinnedY[tabDef.id])
            btn:SetPoint("BOTTOMRIGHT", rail, "BOTTOMRIGHT", -NAV_PAD, pinnedY[tabDef.id])
        else
            btn:SetHeight(NAV_ITEM_H)
            btn:SetPoint("TOPLEFT",  rail, "TOPLEFT",  NAV_PAD, y)
            btn:SetPoint("TOPRIGHT", rail, "TOPRIGHT", -NAV_PAD, y)
            y = y - NAV_ITEM_H - NAV_ITEM_GAP
        end

        local bg = btn:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(btn)
        bg:SetColorTexture(0, 0, 0, 0)
        btn._bg = bg
        WeintCodex.CutCorners(btn, 10, "bgPanel")
        for _, t in pairs(btn._corners or {}) do t:Hide() end

        -- Aktiv-Indikator: 3x22 Bernsteinbalken am linken Rand der Spalte
        local bar = btn:CreateTexture(nil, "OVERLAY")
        bar:SetSize(3, 22)
        bar:SetPoint("LEFT", btn, "LEFT", -NAV_PAD, 0)
        bar:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1.0)
        bar:Hide()
        btn._bar = bar

        local icon = btn:CreateTexture(nil, "OVERLAY")
        icon:SetSize(NAV_GLYPH, NAV_GLYPH)
        icon:SetPoint("LEFT", btn, "LEFT", 11, 0)
        icon:SetTexture(tabDef.icon)
        btn._icon = icon

        -- Der Entwurf schreibt die Eintraege aus - ohne diesen SetText blieb
        -- die Spalte eine reine Icon-Reihe, also genau die 1.x-Rail, die 2.0
        -- abloesen sollte.
        local label = btn:CreateFontString(nil, "OVERLAY")
        label:SetFont(WeintCodex.Fonts.sans, 13, "")
        label:SetPoint("LEFT", icon, "RIGHT", 10, 0)
        -- Rechte Kante freihalten: dort sitzen Zahl bzw. Statuspunkt.
        label:SetPoint("RIGHT", btn, "RIGHT", -28, 0)
        label:SetJustifyH("LEFT")
        label:SetWordWrap(false)
        label:SetText(tabDef.label)
        btn._label = label
        btn._tabDef = tabDef
        -- Companion: zweite Zeile mit dem Stand der Bruecke (frueher die
        -- Kontozeile am Fuss). Gesetzt in RefreshAccount.
        if tabDef.id == "companion" then
            label:ClearAllPoints()
            label:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, 3)
            label:SetPoint("RIGHT", btn, "RIGHT", -28, 0)
            local st = WeintCodex.Eyebrow(btn, "", { color = "textFaint", size = 9 })
            st:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -3)
            btn._status = st
        end

        -- Rechter Rand: entweder eine Zahl (Bossanzahl, Warteschlange) oder
        -- ein Statuspunkt. Beides setzt die Startseite (modules/home.lua) aus echtem Zustand
        -- gesetzt, siehe SetTabBadge/SetTabCount.
        local count = btn:CreateFontString(nil, "OVERLAY")
        count:SetFont(WeintCodex.Fonts.mono, 10, "")
        count:SetPoint("RIGHT", btn, "RIGHT", -10, 0)
        count:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3])
        count:Hide()
        btn._count = count

        local dot = WeintCodex.StatusDot(btn, "accent", 7)
        dot:SetPoint("RIGHT", btn, "RIGHT", -10, 0)
        dot:Hide()

        -- 1.1.5.0: Schloss am rechten Rand, solange die Stufe fehlt
        -- (ApplyLevelGate). Eigenes Bild, make_nav_lock.py.
        local lock = btn:CreateTexture(nil, "OVERLAY")
        lock:SetSize(12, 12)
        lock:SetPoint("RIGHT", btn, "RIGHT", -10, 0)
        lock:SetTexture(ICON_PATH .. "nav_lock")
        lock:SetVertexColor(C.textDim[1], C.textDim[2], C.textDim[3])
        lock:Hide()
        btn._lock = lock
        btn._dot = dot

        btn:SetScript("OnEnter", function(self)
            if activeTab ~= tabDef.id then
                self._bg:SetColorTexture(1, 1, 1, 0.04)
                TintIcon(self, false, true)
            end
            if self._locked and WeintCodex.Access then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(tabDef.label)
                GameTooltip:AddLine(WeintCodex.Access.Reason(tabDef.feature),
                    C.textFaint[1], C.textFaint[2], C.textFaint[3], true)
                GameTooltip:Show()
            elseif self._levelLocked then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(tabDef.label)
                GameTooltip:AddLine(WeintCodex.Navigation.LevelReason(tabDef.id),
                    C.textFaint[1], C.textFaint[2], C.textFaint[3], true)
                GameTooltip:Show()
            end
        end)
        btn:SetScript("OnLeave", function(self)
            if activeTab ~= tabDef.id then
                self._bg:SetColorTexture(0, 0, 0, 0)
                TintIcon(self, false, false)
            end
            GameTooltip:Hide()
        end)
        -- 1.0.14.1: in der Symbolleiste steht der Name im Tooltip.
        btn:HookScript("OnEnter", function(self)
            if not (WeintCodex.IsCompact and WeintCodex.IsCompact()) or self._locked or self._levelLocked then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tabDef.label)
            if self._statusText then
                GameTooltip:AddLine(self._statusText, C.textFaint[1], C.textFaint[2], C.textFaint[3], true)
            end
            GameTooltip:Show()
        end)
        btn:SetScript("OnClick", function(self)
            if activeTab == tabDef.id then return end
            for _, b in ipairs(tabButtons) do SetTabActive(b, false) end
            SetTabActive(self, true)
            activeTab = tabDef.id
            WeintCodex.Navigation.SwitchTo(tabDef.id)
        end)

        SetTabActive(btn, false)

        tabButtons[tabDef.id] = btn
        table.insert(tabButtons, btn)

        if tabDef.feature then
            tabFeature[tabDef.id] = tabDef.feature
        end
    end
end

--------------------------------------------------
-- Konto-Zeile am Fuss der Spalte
--------------------------------------------------
-- Zeigt den eingeloggten Charakter und den Zustand der Companion-Bruecke.
-- "Verbunden" heisst hier: es liegt eine Inbox-Lieferung vor. Die Inbox wird
-- nur beim Login gelesen - das ist also der Stand der letzten Lieferung, nie
-- eine Live-Verbindung.
--------------------------------------------------

-- 1.0.29.0: der Knopf eines Eintrags (die Rangmarke sitzt am Companion-Eintrag).
function WeintCodex.Navigation.TabButton(id) return tabButtons[id] end

function WeintCodex.Navigation.RefreshAccount()
    local btn = tabButtons["companion"]
    if not (btn and btn._status) then return end
    local inbox = _G.WeintCompanionInboxDB
    local ver = inbox and inbox.companionVersion
    if ver then
        btn._status:SetText(WeintCodex.Spaced(WeintCodex.Upper("Lieferung " .. tostring(ver))))
        btn._status:SetTextColor(C.successBright[1], C.successBright[2], C.successBright[3])
    else
        btn._status:SetText(WeintCodex.Spaced("KEINE LIEFERUNG"))
        btn._status:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3])
    end
    btn._statusText = ver and ("Companion " .. tostring(ver) .. " – letzte Lieferung liegt vor") or "Keine Lieferung der Companion"
end

-- Zahl am rechten Rand eines Navigationseintrags (z.B. "14" bei Bossguides).
function WeintCodex.Navigation.SetTabCount(tabId, value, tone)
    local btn = tabButtons[tabId]
    if not btn or not btn._count then return end
    if value == nil then
        btn._count:Hide()
        return
    end
    local col = C[tone or "textFaint"] or C.textFaint
    btn._count:SetTextColor(col[1], col[2], col[3])
    btn._count:SetText(WeintCodex.Spaced(tostring(value)))
    -- Zahl und Punkt teilen sich ausgeschrieben einen Platz; in der
    -- Symbolleiste sitzen sie getrennt (Punkt oben, Zahl unten).
    btn._count:SetShown(not (btn._dot:IsShown() and not (WeintCodex.IsCompact and WeintCodex.IsCompact())))
end

-- Zeigt/versteckt den Benachrichtigungspunkt eines Tabs anhand echten Zustands
-- (z.B. Materialengpass, offene Sync-Warteschlange) - siehe modules/home.lua.
-- `tone` faerbt den Punkt (Entwurf: rot = Handlungsbedarf, bernstein = Hinweis).
-- Punkt und Zahl teilen sich denselben Platz rechts, deshalb blendet der Punkt
-- eine gesetzte Zahl aus statt sich mit ihr zu ueberlagern.
function WeintCodex.Navigation.SetTabBadge(tabId, on, tone)
    local btn = tabButtons[tabId]
    if not btn or not btn._dot then return end
    if on then
        local col = C[tone or "accent"] or C.accent
        btn._dot:SetColorTexture(col[1], col[2], col[3], 1.0)
        btn._dot:Show()
        if btn._count and not (WeintCodex.IsCompact and WeintCodex.IsCompact()) then btn._count:Hide() end
    else
        btn._dot:Hide()
    end
end

-- Sperrt einen Tab optisch, ohne ihn aus der Leiste zu nehmen. Verstecken
-- wäre teurer und schlechter: die Buttons entstehen zur Ladezeit mit
-- festen Positionen (siehe Schleife oben), ein Filtern müsste sie zur
-- Laufzeit neu verankern und Map wie Array von tabButtons synchron halten.
-- Der gesperrte Tab bleibt außerdem absichtlich klickbar - der Spieler soll
-- draufklicken und lesen können, warum (siehe ShowAccessLock).
-- In der ausgeschriebenen Spalte traegt der gesperrte Zustand sich selbst:
-- TintIcon dunkelt Symbol UND Beschriftung ab. Das fruehere Plaettchen unten
-- links entfaellt damit - es war die Kruecke der reinen Icon-Rail, in der
-- ausser dem Symbol nichts da war, was den Zustand zeigen konnte.
function WeintCodex.Navigation.SetTabLocked(tabId, on)
    local btn = tabButtons[tabId]
    if not btn then return end

    btn._locked = on and true or nil
    TintIcon(btn, activeTab == tabId, false)
end

-- 1.1.5.0 (Wunsch des Spielers: "Endgame soll erstmal nur fuer die
-- freigeschaltet sein, die auch Level 60 haben" - ein Spieler auf 55 las
-- dort den Fahrplan und hielt die Untere Schwarzfelsspitze fuer seinen
-- naechsten Schritt). Getrennt von den Zugriffsprofilen: eine Stufe ist
-- keine Freigabe der Gilde, und Access.Apply darf sie nicht aufheben.
-- Stufe vom Client (UnitLevel), Hoechststufe vom Client (Fireworks.MaxLevel,
-- sonst 60). Stufe unbekannt: offen - unbekannt ist nicht "zu niedrig".
WeintCodex.Navigation.LEVEL_GATE = { endgame = true }

-- PLAYER_LEVEL_UP nennt die neue Stufe, bevor UnitLevel sie kennt.
local levelUp = nil
local function PlayerLevel()
    local f = _G.UnitLevel
    if type(f) ~= "function" then return levelUp end
    local ok, v = pcall(f, "player")
    local K = WeintCodex.UIKit
    if ok and K and K.Plain then v = K.Plain(v) end
    v = (ok and type(v) == "number" and v > 0) and v or nil
    if levelUp and (not v or levelUp > v) then return levelUp end
    return v
end

function WeintCodex.Navigation.GateLevel()
    local FW = WeintCodex.Fireworks
    local v = FW and FW.MaxLevel and FW.MaxLevel()
    return type(v) == "number" and v > 0 and v or 60
end

function WeintCodex.Navigation.LevelOpen(tabId)
    if not WeintCodex.Navigation.LEVEL_GATE[tabId] then return true end
    local lv = PlayerLevel()
    if not lv then return true end
    return lv >= WeintCodex.Navigation.GateLevel()
end

function WeintCodex.Navigation.LevelReason(tabId)
    local need = WeintCodex.Navigation.GateLevel()
    local lv = PlayerLevel()
    local rest = lv and need - lv
    return "Ab Stufe " .. need .. " – hier steht, was auf der Höchststufe ansteht."
        .. ((rest and rest > 0) and (" Dir fehlen noch " .. rest .. (rest == 1 and " Stufe." or " Stufen.")) or "")
end

function WeintCodex.Navigation.ApplyLevelGate()
    for tabId in pairs(WeintCodex.Navigation.LEVEL_GATE) do
        local btn = tabButtons[tabId]
        if btn then
            btn._levelLocked = (not WeintCodex.Navigation.LevelOpen(tabId)) or nil
            if btn._lock then btn._lock:SetShown(btn._levelLocked == true) end
            TintIcon(btn, activeTab == tabId, false)
        end
    end
end

do
    local lev = CreateFrame("Frame")
    WeintCodex.Navigation.levelEvents = lev
    pcall(lev.RegisterEvent, lev, "PLAYER_LEVEL_UP")
    pcall(lev.RegisterEvent, lev, "PLAYER_ENTERING_WORLD")
    lev:SetScript("OnEvent", function(_, event, a1)
        if event == "PLAYER_LEVEL_UP" and type(a1) == "number" then levelUp = a1 end
        WeintCodex.Navigation.ApplyLevelGate()
    end)
end
--------------------------------------------------
-- Unternavigation der Seite
--------------------------------------------------
-- Bis 1.3.3.3 war das eine zweite Fensterspalte (Sidebar, 240 px). Der
-- Entwurf kennt sie nicht mehr: "Die heutige Sidebar-Unternavigation jeder
-- Seite wird zur Reiterleiste unter dem Titel."
--
-- BuildSidebar(sectionTitle, items) bleibt als API bestehen - sieben Module
-- rufen sie auf - und entscheidet nun selbst, wie sie sich zeigt:
--
--   * Reiterleiste (Segmented Control) fuer kurze, flache Listen. Das ist der
--     Regelfall und genau das, was der Entwurf auf Charakter, Raids,
--     Materialien und WeintTV zeigt.
--   * Listenspalte links im Inhalt, sobald Eintraege ein Portraet, eine
--     Statuszeile oder Gruppen tragen. Vierzehn Bosse mit Bild und
--     "erledigt/offen" sind keine Reiter - das waere die eine Stelle, an der
--     die Uebersetzung des Entwurfs kippt, weil er Bossguides nicht zeigt.
--
-- DIE LISTENSPALTE IST SEIT 5.1.0.0 ZWEISTUFIG. Ein Eintrag mit
-- `indent = true` sitzt eingerueckt unter dem vorangehenden und gehoert
-- zu ihm - so stehen die Bosse eines Schlachtzugs unter ihrem
-- Schlachtzug, statt als Liste im Inhalt.
--
-- Der Grund ist nicht Platz, sondern Orientierung: WO BIN ICH ist auf
-- zwei Ebenen zu beantworten (in welcher Instanz, an welchem Boss),
-- und beide Antworten stehen jetzt gleichzeitig und dauerhaft da -
-- nicht nacheinander in einer Brotkrume, die beim naechsten Klick
-- weiterzieht. Der Inhaltsbereich zeigt dafuer den AUSGEWAEHLTEN Boss
-- statt einer Liste, die man ohnehin schon links sieht.
--
-- Felder eines Eintrags:
--
--   label        Beschriftung (Pflicht)
--   status       Zweite Zeile: Text ODER { text = , color = }.
--                Versal, aber NICHT gesperrt: sie traegt einen WERT
--                ("Stufe 13 - 18"), keine Rubrik. Sie wird auf die
--                Spaltenbreite beschnitten und bricht nicht um.
--   indent       zweite Ebene, kleiner und eingerueckt
--   dot          Statuspunkt links (Farbtoken) - nur mit indent
--   mark         Kennzeichen rechts, mono und gesperrt. ES KOSTET
--                DIE BESCHRIFTUNG BREITE: das Kennzeichen steht
--                rechts, und der Text endet davor. Ein gesperrtes
--                "FOREVER" nimmt rund 70 der 176 px, die eine Zeile
--                hat - lange Namen ("Temple of Atal'Hakkar") waren
--                damit abgeschnitten. Wo die Auskunft in die zweite
--                Zeile passt, gehoert sie dorthin.
--   markColor    dessen Farbton (Vorgabe textFaint)
--   portrait     Bild links
--   accentColor  dauerhafter Streifen am linken Rand
--   isGroup      nicht anklickbare Zwischenueberschrift
--
-- Beides sitzt IN der Seite, nicht im Fensterrahmen. Die Shell bleibt damit
-- auf allen Seiten gleich, was der eigentliche Punkt der Aenderung war.
--------------------------------------------------

local sidebarItems  = {}
local sidebarGroups = {}
local subNavStrip   = nil   -- Reiterleiste
local subNavColumn  = nil   -- Listenspalte

local SUBNAV_COL_W  = 232
local SUBNAV_TOP_H  = 54    -- Reiterleiste 38 + 16 Abstand

-- Zeilenhoehen der Listenspalte. Sie stehen hier, weil SubNavHeight()
-- weiter unten damit rechnet und der Prueflauf das Ergebnis gegen die
-- verfuegbare Hoehe haelt: eine Unternavigation, die scrollen muesste,
-- ist der Zustand, den diese Fassung gerade abgeschafft hat.
local SUBNAV_ITEM_H   = 36   -- Eintrag ohne zweite Zeile
local SUBNAV_STATUS_H = 44   -- Eintrag mit zweiter Zeile
local SUBNAV_CHILD_H  = 28   -- eingerueckter Eintrag (zweite Ebene)
local SUBNAV_GROUP_H  = 26
local SUBNAV_TITLE_H  = 26
local SUBNAV_GAP      = 2

-- LUFT UM EINEN GRUPPENKOPF, und zwar oben mehr als unten: ein
-- Zwischentitel gehoert zu dem, was UNTER ihm steht. Stand oben
-- derselbe Abstand wie unten (bis 5.2.0.3 beides aus derselben 8),
-- sah die Spalte aus wie eine Reihe gleich wichtiger Zeilen - und
-- die Stufenabschnitte der Dungeonseite verloren genau die
-- Gliederung, fuer die es sie gibt.
--
-- Wer hier etwas aendert, aendert MeasureSidebar mit: der Prueflauf
-- haelt beide gegeneinander, und die Spalte darf dabei nicht ueber
-- ihr Budget wachsen (fuenf Abschnitte kosten je 6 px mehr als
-- vorher, gemessen 642 statt 612 von 716 px).
local SUBNAV_GROUP_TOP = 12
local SUBNAV_GROUP_BOT = 2

local subNavUsed = 0

-- Wie breit die Listenspalte ist. Eine Seite, die neben ihr steht,
-- rechnet damit aus, wie schmal sie beim kleinsten Fenster wird -
-- und die Zahl steht hier, nicht ein zweites Mal dort.
function WeintCodex.Navigation.SubNavWidth()
    return SUBNAV_COL_W
end

-- Was dem Inhalt beim kleinsten Fenster an Breite bleibt, wenn links
-- eine Listenspalte steht und rechts kein Detailbereich. Die
-- Dungeonseite rechnet ihre Bosszeile dagegen, und der Prueflauf
-- setzt den Inhaltsbereich darauf, damit er den schlimmsten Fall
-- misst und nicht die Vorgabe der Attrappe.
function WeintCodex.Navigation.ContentBudgetWidth()
    -- 1.0.14.1: kompakt ohne Spalten - nur die Symbolleiste.
    if WeintCodex.IsCompact and WeintCodex.IsCompact() then
        return (WeintCodex.COMPACT_MIN_W or 680) - (WeintCodex.Metrics.COMPACT_NAV_W or 56)
    end
    local limits = WeintCodex.WindowLimits or {}
    return (limits.minW or 1180) - (WeintCodex.Metrics.NAV_W or 232) - SUBNAV_COL_W
end

-- Was die Listenspalte zuletzt belegt hat, und was ihr zusteht.
function WeintCodex.Navigation.SubNavHeight()
    return subNavUsed
end

function WeintCodex.Navigation.SubNavBudget()
    local limits = WeintCodex.WindowLimits or {}
    return (limits.minH or 780) - (WeintCodex.Metrics.TITLEBAR_H or 40)
        - WeintCodex.Metrics.PAD_Y
end

-- DIE LUFT, DIE FREI BLEIBEN MUSS, ALS EINE ZAHL. Der Prueflauf
-- fordert sie ein, und die Dungeonseite rechnet damit, ob ihr Baum
-- noch passt - es waere sonst dieselbe Zahl an zwei Stellen, und
-- eine davon liefe irgendwann nach. 60 px sind rund zwei
-- Bosszeilen: genug, dass ein nachgetragener Kampf nicht sofort
-- ueber den Rand faellt.
local SUBNAV_HEADROOM = 60

function WeintCodex.Navigation.SubNavHeadroom()
    return SUBNAV_HEADROOM
end

-- Passt dieser Baum, MIT der geforderten Luft? Eine Seite, deren
-- Liste aus dem Bestand waechst, fragt hier, bevor sie baut.
function WeintCodex.Navigation.Fits(items)
    return WeintCodex.Navigation.MeasureSidebar(items)
        <= WeintCodex.Navigation.SubNavBudget() - SUBNAV_HEADROOM
end

-- Wie hoch eine Liste WUERDE, ohne sie zu bauen. Damit kann eine Seite
-- vorher pruefen, ob ihr Baum passt, statt es hinterher zu sehen.
function WeintCodex.Navigation.MeasureSidebar(items)
    local h = WeintCodex.Metrics.PAD_Y + SUBNAV_TITLE_H
    for _, it in ipairs(items or {}) do
        if it.isGroup then
            h = h + SUBNAV_GROUP_TOP + SUBNAV_GROUP_H + SUBNAV_GROUP_BOT
        elseif it.indent then
            h = h + SUBNAV_CHILD_H + SUBNAV_GAP
        elseif it.status ~= nil then
            h = h + SUBNAV_STATUS_H + SUBNAV_GAP
        else
            h = h + SUBNAV_ITEM_H + SUBNAV_GAP
        end
    end
    return h + WeintCodex.Metrics.PAD_Y
end

local pageTabsH, pageTabStrip = 0, nil   -- Reiter oben (Etappe 5)

local function EnsureSubNavColumn()
    if subNavColumn then return subNavColumn end
    local col = CreateFrame("Frame", nil, WeintCodex.ContentHost)
    col:SetWidth(SUBNAV_COL_W)
    col:SetPoint("TOPLEFT",    WeintCodex.ContentHost, "TOPLEFT",    0, 0)
    col:SetPoint("BOTTOMLEFT", WeintCodex.ContentHost, "BOTTOMLEFT", 0, 0)
    local div = col:CreateTexture(nil, "OVERLAY")
    div:SetPoint("TOPRIGHT",    col, "TOPRIGHT",    0, 0)
    div:SetPoint("BOTTOMRIGHT", col, "BOTTOMRIGHT", 0, 0)
    div:SetWidth(1)
    div:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)
    -- 1.0.14.1: im kompakten Codex liegt die Spalte als Menue ueber dem Inhalt.
    local bg = col:CreateTexture(nil, "BACKGROUND", nil, -8)
    bg:SetAllPoints(col)
    bg:SetColorTexture(C.bgPanel[1], C.bgPanel[2], C.bgPanel[3], 1.0)
    bg:Hide()
    col._compactBg = bg
    subNavColumn = col
    WeintCodex.Navigation.PlaceSubNav()
    return col
end

local compactMenuOpen = false
local function IsCompact() return WeintCodex.IsCompact and WeintCodex.IsCompact() end

function WeintCodex.Navigation.PlaceSubNav()
    local col = subNavColumn
    if not col then return end
    local host = WeintCodex.ContentHost
    col:ClearAllPoints()
    if IsCompact() then
        local top = WeintCodex.Metrics.COMPACT_BAR_H or 38
        col:SetPoint("TOPLEFT",    host, "TOPLEFT",    0, -top)
        col:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, 0)
        col:SetFrameLevel(host:GetFrameLevel() + 130)
        col._compactBg:Show()
    else
        -- Design 12/2026 (Etappe 5): unter einer Reiterleiste der Seite
        -- (BuildSidebar mit opts.tabs) beginnt die Liste unter den Reitern.
        col:SetPoint("TOPLEFT",    host, "TOPLEFT",    0, -(pageTabsH or 0))
        col:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, 0)
        col:SetFrameLevel(host:GetFrameLevel() + 1)
        col._compactBg:Hide()
    end
end

function WeintCodex.Navigation.HasSubNav() return #sidebarItems > 0 or #sidebarGroups > 1 end
function WeintCodex.Navigation.CompactMenuOpen() return compactMenuOpen end
function WeintCodex.Navigation.CompactMenuFrame() return subNavColumn end
function WeintCodex.Navigation.SetCompactMenu(open)
    compactMenuOpen = open and true or false
    if subNavColumn and IsCompact() then
        if compactMenuOpen and WeintCodex.Navigation.HasSubNav() then subNavColumn:Show() else subNavColumn:Hide() end
    end
    if compactMenuOpen and WeintCodex.SetCompactDetailOpen then WeintCodex.SetCompactDetailOpen(false) end
    if WeintCodex.UpdateCompactBar then WeintCodex.UpdateCompactBar() end
end
function WeintCodex.Navigation.ToggleCompactMenu()
    WeintCodex.Navigation.SetCompactMenu(not compactMenuOpen)
end

-- Navigationsspalte als Symbolleiste (und zurueck).
function WeintCodex.Navigation.SetCompact(on)
    for _, btn in ipairs(tabButtons) do
        btn._label:SetShown(not on)
        -- Design 12/2026: Zaehler bleiben auch in der Symbolleiste sichtbar,
        -- klein unten rechts am Symbol (der Punkt sitzt oben rechts).
        btn._count:ClearAllPoints()
        if on then
            btn._count:SetFont(WeintCodex.Fonts.mono, 8, "")
            btn._count:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 1, 2)
        else
            btn._count:SetFont(WeintCodex.Fonts.mono, 10, "")
            btn._count:SetPoint("RIGHT", btn, "RIGHT", -10, 0)
        end
        btn._icon:ClearAllPoints()
        if on then btn._icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
        else btn._icon:SetPoint("LEFT", btn, "LEFT", 11, 0) end
        btn._dot:ClearAllPoints()
        if on then btn._dot:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 1, -3)
        else btn._dot:SetPoint("RIGHT", btn, "RIGHT", -10, 0) end
    end
    for _, l in ipairs(WeintCodex.Navigation._groupLabels or {}) do l:SetShown(not on) end
    local cb = tabButtons["companion"]
    if cb and cb._status then cb._status:SetShown(not on) end
    compactMenuOpen = false
    WeintCodex.Navigation.PlaceSubNav()
    if subNavColumn and subNavColumn:IsShown() and on then subNavColumn:Hide() end
    if WeintCodex.Access and WeintCodex.Access.UpdateBadge then pcall(WeintCodex.Access.UpdateBadge) end
end

-- Die offene Rubrik neu zeichnen (nach dem Wechsel kompakt/gross).
function WeintCodex.Navigation.Redraw()
    local sw = WeintCodex.SavedData and WeintCodex.SavedData.window
    local tab = (type(sw) == "table" and sw.lastTab) or activeTab
    if tab and WeintCodex.MainFrame and WeintCodex.MainFrame:IsShown() then
        pcall(WeintCodex.Navigation.SwitchTo, tab)
    end
end

function WeintCodex.Navigation.ClearSidebar()
    for _, item in ipairs(sidebarItems) do item:Hide() end
    for _, grp  in ipairs(sidebarGroups) do grp:Hide()  end
    wipe(sidebarItems)
    wipe(sidebarGroups)
    if subNavStrip then subNavStrip:Hide() end
    if pageTabStrip then pageTabStrip:Hide() pageTabStrip = nil end
    pageTabsH = 0
    if subNavColumn then subNavColumn:Hide() end
    subNavUsed = 0
    WeintCodex.SetSubNavWidth(0)
    WeintCodex.SetSubNavTop(0)
    if WeintCodex.UpdateCompactBar then WeintCodex.UpdateCompactBar() end
end

-- Entscheidet die Darstellungsform. Sobald ein Eintrag mehr ist als eine
-- Beschriftung, wird aus der Leiste eine Liste.
local function NeedsColumn(items)
    local count = 0
    for _, it in ipairs(items) do
        if it.isGroup or it.portrait or it.status or it.indent or it.mark then
            return true
        end
        count = count + 1
    end
    return count > 7
end

--------------------------------------------------
-- Darstellung 1: Reiterleiste
--------------------------------------------------

local function BuildStrip(items)
    local segItems = {}
    for i, it in ipairs(items) do
        segItems[i] = { text = it.label or "", dot = it.dot, key = i }
    end

    local strip = WeintCodex.CreateSegmentedControl(WeintCodex.ContentHost, {
        items = segItems,
        backdrop = "bgDark",
        onSelect = function(_, index)
            local def = items[index]
            if def and def.onClick then def.onClick() end
        end,
    })
    strip:SetPoint("TOPLEFT", WeintCodex.ContentHost, "TOPLEFT",
        WeintCodex.Metrics.PAD_X, -WeintCodex.Metrics.PAD_Y)

    subNavStrip = strip
    WeintCodex.SetSubNavTop(WeintCodex.Metrics.PAD_Y + SUBNAV_TOP_H)

    -- Die Reiter selbst dienen als "sidebarItems", damit ActivateFirst und
    -- UpdateSidebarStatus unveraendert weiterfunktionieren.
    for i, seg in ipairs(strip._segments or {}) do
        seg.SetActive = function() end
        sidebarItems[i] = seg
    end
end

--------------------------------------------------
-- Darstellung 2: Listenspalte
--------------------------------------------------

local function BuildColumn(sectionTitle, items)
    local col = EnsureSubNavColumn()
    if IsCompact() then col:SetShown(compactMenuOpen) else col:Show() end
    WeintCodex.SetSubNavWidth(SUBNAV_COL_W)

    local pad = 16
    local title = WeintCodex.Eyebrow(col, sectionTitle or "", { color = "textFaint" })
    title:SetPoint("TOPLEFT", col, "TOPLEFT", pad + 11, -WeintCodex.Metrics.PAD_Y)
    table.insert(sidebarGroups, title)

    local offsetY = -WeintCodex.Metrics.PAD_Y - SUBNAV_TITLE_H

    for _, itemDef in ipairs(items) do
        if itemDef.isGroup then
            -- EIN GRUPPENKOPF DARF SEIT 5.2.0.0 ANKLICKBAR SEIN, und
            -- das ist kein Schmuck: die Dungeonseite fuehrt
            -- neunundzwanzig Instanzen. Alle gleichzeitig in der
            -- Spalte waeren 1334 px in einem 716-px-Budget - sie
            -- MUESSEN sich also gruppenweise oeffnen lassen, und eine
            -- Gruppe, die man nicht anklicken kann, oeffnet nichts.
            --
            -- Ein anklickbarer Gruppenkopf ist trotzdem KEIN Eintrag:
            -- er landet in sidebarGroups und nicht in sidebarItems.
            -- Sonst verschoebe er jeden Index, mit dem eine Seite
            -- ihren aktiven Eintrag markiert (ActivateIndex), und die
            -- Markierung saesse eine Zeile daneben.
            local host = col
            local disclosure, discloseColor
            if itemDef.onClick then
                local gbtn = CreateFrame("Button", nil, col)
                gbtn:SetHeight(SUBNAV_GROUP_H)
                gbtn:SetPoint("TOPLEFT",  col, "TOPLEFT",   pad, offsetY - SUBNAV_GROUP_TOP)
                gbtn:SetPoint("TOPRIGHT", col, "TOPRIGHT", -pad, offsetY - SUBNAV_GROUP_TOP)
                WeintCodex.CutCorners(gbtn, 6, "bgDark")

                -- Ohne sichtbares Zeichen sieht ein Gruppenkopf aus wie
                -- eine Zwischenueberschrift, nicht wie ein Knopf - genau
                -- das hat niemanden ahnen lassen, dass sich hier etwas
                -- oeffnet. Aufklapp-Pfeil plus derselbe Hover-Schimmer
                -- wie bei jeder anklickbaren Zeile sagen es vorher.
                local hoverBg = gbtn:CreateTexture(nil, "BACKGROUND")
                hoverBg:SetAllPoints(gbtn)
                hoverBg:SetColorTexture(1, 1, 1, 0)

                discloseColor = itemDef.open and C.accent or C.textFaint
                disclosure = gbtn:CreateFontString(nil, "OVERLAY")
                disclosure:SetFont(WeintCodex.Fonts.monoBold, 11, "")
                disclosure:SetPoint("LEFT", gbtn, "LEFT", 2, 0)
                disclosure:SetText(itemDef.open and "v" or ">")
                disclosure:SetTextColor(discloseColor[1], discloseColor[2], discloseColor[3])

                gbtn:SetScript("OnClick", function() itemDef.onClick() end)
                gbtn:SetScript("OnEnter", function()
                    hoverBg:SetColorTexture(1, 1, 1, 0.05)
                    disclosure:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
                end)
                gbtn:SetScript("OnLeave", function()
                    hoverBg:SetColorTexture(1, 1, 1, 0)
                    disclosure:SetTextColor(discloseColor[1], discloseColor[2], discloseColor[3])
                end)
                table.insert(sidebarGroups, gbtn)
                table.insert(sidebarGroups, hoverBg)
                table.insert(sidebarGroups, disclosure)
                host = gbtn
            end

            local tone = itemDef.open and "textMuted" or "textDim"
            local lblX = host == col and 0 or 18

            -- Ein Stufenbereich ("Ab Stufe 13 - 22") komplett gesperrt zu
            -- schreiben (WeintCodex.Eyebrow fuegt zwischen JEDEM Zeichen
            -- ein Leerzeichen ein) macht aus einer kurzen Zahl eine sehr
            -- breite Zeile - in der 232-px-Spalte lief sie in die rechts
            -- stehende Anzahl hinein ("13 -6 22" statt "13-22" und "6").
            -- Gesperrt bleibt nur der kurze Vorsatz, die Zahlen selbst
            -- stehen eng und lesbar daneben.
            if itemDef.rangeLo and itemDef.rangeHi then
                local prefix = WeintCodex.Eyebrow(host, "Stufe",
                    { color = itemDef.labelColor or tone })
                if host == col then
                    prefix:SetPoint("TOPLEFT", col, "TOPLEFT", pad + 11 + lblX, offsetY - SUBNAV_GROUP_TOP)
                else
                    prefix:SetPoint("LEFT", host, "LEFT", lblX, 0)
                end
                table.insert(sidebarGroups, prefix)

                local range = host:CreateFontString(nil, "OVERLAY")
                range:SetFont(WeintCodex.Fonts.mono, 12, "")
                local rc = itemDef.open and C.textNormal or C.textMuted
                range:SetTextColor(rc[1], rc[2], rc[3])
                range:SetText(itemDef.rangeLo .. "\226\128\147" .. itemDef.rangeHi)
                range:SetPoint("LEFT", prefix, "RIGHT", 6, 0)
                table.insert(sidebarGroups, range)
            else
                local lbl = WeintCodex.Eyebrow(host, itemDef.label or "",
                    { color = itemDef.labelColor or tone })
                if host == col then
                    lbl:SetPoint("TOPLEFT", col, "TOPLEFT", pad + 11 + lblX, offsetY - SUBNAV_GROUP_TOP)
                else
                    lbl:SetPoint("LEFT", host, "LEFT", lblX, 0)
                end
                table.insert(sidebarGroups, lbl)
            end

            -- Die Anzahl rechts. Sie ist der Grund, eine geschlossene
            -- Gruppe ueberhaupt anzuklicken: ohne sie sagt "Stufe
            -- 40-52" nicht, ob dahinter zwei Dungeons stehen oder
            -- sieben.
            if itemDef.count then
                local cnt = host:CreateFontString(nil, "OVERLAY")
                cnt:SetFont(WeintCodex.Fonts.mono, 9, "")
                cnt:SetPoint("RIGHT", host, "RIGHT", host == col and -(pad) or -10, 0)
                local cc = C[itemDef.open and "accent" or "textFaint"] or C.textFaint
                cnt:SetTextColor(cc[1], cc[2], cc[3])
                cnt:SetText(tostring(itemDef.count))
                table.insert(sidebarGroups, cnt)
            end

            offsetY = offsetY - SUBNAV_GROUP_TOP - SUBNAV_GROUP_H - SUBNAV_GROUP_BOT
        else
            local child     = itemDef.indent == true
            local hasStatus = itemDef.status ~= nil and not child
            local itemH = child and SUBNAV_CHILD_H
                or (hasStatus and SUBNAV_STATUS_H or SUBNAV_ITEM_H)

            local btn = CreateFrame("Button", nil, col)
            btn:SetHeight(itemH)
            btn:SetPoint("TOPLEFT",  col, "TOPLEFT",  pad, offsetY)
            btn:SetPoint("TOPRIGHT", col, "TOPRIGHT", -pad, offsetY)

            local bg = btn:CreateTexture(nil, "BACKGROUND")
            bg:SetAllPoints(btn)
            bg:SetColorTexture(0, 0, 0, 0)
            btn._bg = bg
            WeintCodex.CutCorners(btn, 10, "bgDark")
            for _, t in pairs(btn._corners or {}) do t:Hide() end

            -- Dauerhafter Akzentstreifen (z.B. End-Boss), unabhaengig vom
            -- Aktiv-/Hover-Zustand sichtbar.
            local accentColor = itemDef.accentColor and C[itemDef.accentColor]
            local accent = btn:CreateTexture(nil, "OVERLAY")
            accent:SetSize(3, 22)
            accent:SetPoint("LEFT", btn, "LEFT", -pad, 0)
            btn._accent = accent

            local function BaselineAccent()
                if accentColor then
                    accent:SetColorTexture(accentColor[1], accentColor[2], accentColor[3], 0.60)
                    accent:Show()
                else
                    accent:Hide()
                end
            end
            BaselineAccent()

            local textX = child and 30 or 12

            -- Die Fuehrungslinie der zweiten Ebene. Sie laeuft durch
            -- die ganze Zeilenhoehe, damit untereinanderstehende
            -- Kinder EINE durchgehende Linie ergeben und nicht drei
            -- Striche: die Linie ist das, was "gehoert zu dem da
            -- drueber" sagt, nicht die Einrueckung allein.
            if child then
                local guide = btn:CreateTexture(nil, "ARTWORK")
                guide:SetWidth(1)
                guide:SetPoint("TOPLEFT",    btn, "TOPLEFT", 14, 0)
                guide:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 14, 0)
                guide:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)
                btn._guide = guide
            end

            -- Statuspunkt der zweiten Ebene: "gelegt" oder "offen".
            -- Ein leerer Punkt ist "offen/unbekannt" und wird nur
            -- umrandet (siehe WeintCodex.StatusDot).
            if child then
                local dot = WeintCodex.StatusDot(btn, itemDef.dot, 6)
                dot:SetPoint("LEFT", btn, "LEFT", 22, 0)
                btn._dot = dot
                textX = 38
            end

            if itemDef.portrait then
                local box = btn:CreateTexture(nil, "ARTWORK")
                box:SetSize(28, 28)
                box:SetPoint("LEFT", btn, "LEFT", 10, 0)
                box:SetTexture(itemDef.portrait)
                box:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                btn._portrait = box
                textX = 46
            end

            local labelSize = child and 12 or 13
            local label = btn:CreateFontString(nil, "OVERLAY")
            label:SetFont(WeintCodex.Fonts.sans, labelSize, "")
            label:SetJustifyH("LEFT")
            label:SetWordWrap(false)
            label:SetText(itemDef.label or "")
            label:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3])
            if hasStatus then
                label:SetPoint("TOPLEFT", btn, "TOPLEFT", textX, -6)
            else
                label:SetPoint("LEFT", btn, "LEFT", textX, 0)
            end
            btn._label      = label
            btn._labelSize  = labelSize

            -- Kennzeichen rechts (z.B. "TIPPS"): es steht nur da, wo
            -- wirklich etwas vorliegt. Ein Zeichen an jeder Zeile
            -- waere keine Auskunft. Die Beschriftung endet davor,
            -- sonst laeuft ein langer Bossname darunter durch.
            if itemDef.mark then
                local mark = btn:CreateFontString(nil, "OVERLAY")
                mark:SetFont(WeintCodex.Fonts.mono, 9, "")
                mark:SetPoint("RIGHT", btn, "RIGHT", -10, 0)
                local mc = C[itemDef.markColor or "textFaint"] or C.textFaint
                mark:SetTextColor(mc[1], mc[2], mc[3])
                mark:SetText(WeintCodex.Spaced(WeintCodex.Upper(itemDef.mark)))
                btn._mark = mark
                label:SetPoint("RIGHT", mark, "LEFT", -8, 0)
            else
                label:SetPoint("RIGHT", btn, "RIGHT", -12, 0)
            end

            -- STATUS DARF TEXT ODER TABELLE SEIN, und das ist keine
            -- Bequemlichkeit: bis 5.1.0.0 erwartete diese Stelle
            -- ausschliesslich { text = , color = }, waehrend die
            -- Schlachtzugseite seit jeher einen nackten String
            -- ("10er") uebergab. Lua indiziert einen String ohne
            -- Fehler, `("10er").text` ist nil - die Zeile wurde also
            -- 44 px hoch gebaut und blieb LEER. Kein Fehler, keine
            -- Meldung, nur eine Auskunft, die nie ankam.
            if hasStatus then
                local statusText, statusColor
                if type(itemDef.status) == "table" then
                    statusText  = itemDef.status.text
                    statusColor = itemDef.status.color
                else
                    statusText = tostring(itemDef.status)
                end

                -- DIE ZWEITE ZEILE IST NICHT GESPERRT, und das ist eine
                -- Unterscheidung, keine Kosmetik: gesperrte Versalien
                -- sind in dieser Oberflaeche die Form einer RUBRIK
                -- (Eyebrow, Abschnittstitel, Gruppenkopf). Was hier
                -- steht, ist keine Rubrik, sondern ein WERT - ein
                -- Stufenbereich, eine Gruppengroesse.
                -- "S T U F E   1 3   -   1 8" liest sich als Muster
                -- und ist doppelt so breit wie noetig.
                --
                -- Die Breite ist gesetzt und der Umbruch aus: ohne
                -- beides lief eine lange zweite Zeile gesperrt ueber
                -- die 176 px der Zeile hinaus und rechts aus der
                -- Spalte heraus - sichtbar abgeschnitten, ohne dass
                -- etwas fehlschlug. Derselbe Fehler wie beim
                -- Gruppenkopf, den 5.2.0.2 schon behoben hat.
                local st = btn:CreateFontString(nil, "OVERLAY")
                st:SetFont(WeintCodex.Fonts.mono, 9, "")
                st:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -3)
                st:SetWidth(SUBNAV_COL_W - 2 * pad - textX - 12)
                st:SetWordWrap(false)
                st:SetJustifyH("LEFT")
                local sc = C[statusColor or "textFaint"] or C.textFaint
                st:SetTextColor(sc[1], sc[2], sc[3])
                st:SetText(WeintCodex.Upper(statusText or ""))
                btn._statusLbl  = st
                btn._statusTone = sc
                -- Ohne eigenen Farbton hellt die Zeile beim aktiven
                -- Eintrag auf. MIT eigenem Farbton nicht: der traegt
                -- dann eine Bedeutung (Warnung, Erfolg), und die darf
                -- sich durch eine Auswahl nicht aendern.
                btn._statusHot  = C[statusColor] or C.textMuted
            end

            local function SetActive(self, on)
                self._isActive = on
                if on then
                    self._bg:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1.0)
                    self._label:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
                    self._label:SetFont(WeintCodex.Fonts.sansMedium, self._labelSize, "")
                    self._accent:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1.0)
                    self._accent:Show()
                    -- Die zweite Zeile hellt mit auf. Sie ist die
                    -- Begruendung der Auswahl ("Stufe 13 - 18"), und
                    -- ein ausgewaehlter Eintrag, dessen Unterzeile so
                    -- blass bleibt wie die der anderen, sieht halb
                    -- ausgewaehlt aus.
                    if self._statusLbl then
                        local hot = self._statusHot
                        self._statusLbl:SetTextColor(hot[1], hot[2], hot[3])
                    end
                    for _, t in pairs(self._corners or {}) do t:Show() end
                else
                    self._bg:SetColorTexture(0, 0, 0, 0)
                    self._label:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3])
                    self._label:SetFont(WeintCodex.Fonts.sans, self._labelSize, "")
                    BaselineAccent()
                    if self._statusLbl then
                        local base = self._statusTone
                        self._statusLbl:SetTextColor(base[1], base[2], base[3])
                    end
                    for _, t in pairs(self._corners or {}) do t:Hide() end
                end
            end
            btn.SetActive = SetActive

            btn:SetScript("OnEnter", function(self)
                if not self._isActive then
                    self._bg:SetColorTexture(1, 1, 1, 0.04)
                    self._label:SetTextColor(C.textNormal[1], C.textNormal[2], C.textNormal[3])
                end
            end)
            btn:SetScript("OnLeave", function(self)
                if not self._isActive then
                    self._bg:SetColorTexture(0, 0, 0, 0)
                    self._label:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3])
                end
            end)
            btn:SetScript("OnClick", function(self)
                for _, s in ipairs(sidebarItems) do s:SetActive(false) end
                self:SetActive(true)
                -- Kompakt: das Menue schliesst nach der Wahl.
                if IsCompact() then WeintCodex.Navigation.SetCompactMenu(false) end
                if itemDef.onClick then itemDef.onClick() end
            end)

            table.insert(sidebarItems, btn)
            offsetY = offsetY - itemH - SUBNAV_GAP
        end
    end

    -- Was die Spalte belegt hat. Der Prueflauf haelt das gegen
    -- SubNavBudget() - eine Unternavigation, die scrollen muesste,
    -- faellt damit auf, bevor jemand sie im Spiel sieht.
    subNavUsed = -offsetY + WeintCodex.Metrics.PAD_Y
end

-- MUSTER "REITER OBEN, LISTE LINKS, DETAIL RECHTS" (Design 12/2026,
-- Etappe 5): opts.tabs = { { label =, active =, onClick = } } legt eine
-- Reiterleiste ueber Liste und Inhalt; `items` sind dann die Liste des
-- gewaehlten Reiters (immer als Spalte, nie als zweite Leiste - die
-- kostete noch einmal 54 px Hoehe). Ohne Eintraege hat der Inhalt die
-- volle Breite. Kompakt gibt es keine Leiste ueber dem Inhalt: die Reiter
-- stehen dort am Ende des Menues, nach den Eintraegen (die Nummern der
-- Eintraege fuer ActivateIndex bleiben dieselben).
WeintCodex.Navigation.PAGE_TABS_H = SUBNAV_TOP_H
function WeintCodex.Navigation.BuildSidebar(sectionTitle, items, opts)
    WeintCodex.Navigation.ClearSidebar()
    items = items or {}
    local tabs = opts and opts.tabs
    if tabs and #tabs > 0 then
        if IsCompact() then
            local all = {}
            for _, it in ipairs(items) do all[#all + 1] = it end
            all[#all + 1] = { isGroup = true, label = opts.tabsTitle or sectionTitle or "Ansicht" }
            for _, t in ipairs(tabs) do
                all[#all + 1] = { label = t.label, status = t.active and { text = "gewählt", color = "accent" } or nil, onClick = t.onClick }
            end
            BuildColumn(sectionTitle, all)
            return
        end
        local segItems, sel = {}, 1
        for i, t in ipairs(tabs) do
            segItems[i] = { text = t.label or "", key = i }
            if t.active then sel = i end
        end
        local strip = WeintCodex.CreateSegmentedControl(WeintCodex.ContentHost, {
            items = segItems, selected = sel, backdrop = "bgDark",
            onSelect = function(_, index)
                local t = tabs[index]
                if t and t.onClick then t.onClick() end
            end,
        })
        strip:SetPoint("TOPLEFT", WeintCodex.ContentHost, "TOPLEFT",
            WeintCodex.Metrics.PAD_X, -WeintCodex.Metrics.PAD_Y)
        pageTabStrip = strip
        WeintCodex.Navigation.pageTabStrip = strip
        if #items > 0 then
            pageTabsH = WeintCodex.Metrics.PAD_Y + SUBNAV_TOP_H - WeintCodex.Metrics.PAD_Y
            BuildColumn(sectionTitle, items)
            WeintCodex.Navigation.PlaceSubNav()
            subNavUsed = subNavUsed + pageTabsH
        end
        WeintCodex.SetSubNavTop(WeintCodex.Metrics.PAD_Y + SUBNAV_TOP_H)
        return
    end
    WeintCodex.Navigation.pageTabStrip = nil
    if NeedsColumn(items) or (IsCompact() and #items > 0) then
        BuildColumn(sectionTitle, items)
    else
        BuildStrip(items)
    end
    WeintCodex.Navigation.PlaceSubNav()
end

-- Aktualisiert nur die Status-Subline eines bereits gebauten Eintrags
-- (z.B. Boss-Kill waehrend des Raids), ohne die Unternavigation neu
-- aufzubauen - der aktuell angeklickte Eintrag bleibt dadurch markiert.
-- index bezieht sich auf die Reihenfolge der Nicht-Gruppen-Eintraege.
function WeintCodex.Navigation.UpdateSidebarStatus(index, status)
    local btn = sidebarItems[index]
    if not (btn and btn._statusLbl and status) then return end
    local sc = C[status.color or "textFaint"] or C.textFaint
    btn._statusLbl:SetTextColor(sc[1], sc[2], sc[3])
    btn._statusLbl:SetText(WeintCodex.Upper(status.text or ""))
    btn._statusTone = sc
end

-- FUER DEN KOPFLOSEN PRUEFLAUF, und nur dafuer. Seit die
-- Dungeonseite Stufenabschnitte und Fluegel aufklappt, haengt ein
-- Teil ihres Verhaltens an Klicks, die ActivateIndex nicht ausloest
-- (Gruppenkoepfe stehen nicht in sidebarItems). Ohne diesen Zugriff
-- laesst sich der Aufklappweg nicht durchlaufen - und ein Fehler
-- darin faellt erst im Spiel auf.
function WeintCodex.Navigation.SidebarButtons()
    local clickable = {}
    for _, btn in ipairs(sidebarItems) do clickable[#clickable + 1] = btn end
    for _, grp in ipairs(sidebarGroups) do
        if type(grp) == "table" and type(grp.Click) == "function" then
            clickable[#clickable + 1] = grp
        end
    end
    return clickable
end

function WeintCodex.Navigation.ActivateFirst()
    if sidebarItems[1] then
        sidebarItems[1]:Click()
    end
end

-- Wie ActivateFirst, nur auf einen bestimmten Eintrag. Gebraucht von Seiten,
-- die beim Wiederbetreten dort weitermachen wollen, wo man aufgehoert hat -
-- ein Tabwechsel wirft die Unternavigation neu auf, und ohne das spraenge
-- z.B. die Einstellungsseite nach jedem Abstecher auf ihren ersten Reiter
-- zurueck. Faellt auf den ersten Eintrag zurueck, wenn es den gesuchten
-- nicht gibt.
function WeintCodex.Navigation.ActivateIndex(index)
    local btn = sidebarItems[index] or sidebarItems[1]
    if btn then btn:Click() end
end

--------------------------------------------------
-- Inspector (rechte Kontext-Spalte)
--
-- Generisches Baukasten-System, damit jedes Modul seinen eigenen
-- Kontext-Inhalt deklarativ beschreiben kann, ohne Layout-Code zu
-- duplizieren. Block-Typen: header, rows, list, checklist, card, notes,
-- button, divider, spacer.
--------------------------------------------------

local inspectorWidgets   = {}
local INSPECTOR_PAD      = 20

--------------------------------------------------
-- DER DETAILBEREICH ROLLT (seit 2.7.1.0)
--
-- Er war eine feste Flaeche, und was nicht hineinpasste, lief unten aus
-- dem Fenster heraus — unsichtbar, unerreichbar und ausgerechnet dann,
-- wenn am meisten dasteht. Genau derselbe Fehler wie beim Changelog-Popup
-- (siehe core/onboarding.lua), und dieselbe Abhilfe: die Bloecke werden in
-- ein Bildlauffeld gezeichnet, dessen Inhaltshoehe am Ende aus dem
-- gelaufenen y steht.
--
-- Die Leiste ist die schlanke Hausform und blendet sich aus, wenn es
-- nichts zu rollen gibt (`scrollBarHideable`) — auf den meisten Seiten
-- sieht man von alledem also nichts.
--
-- Die 10 px, die die Leiste beansprucht, gehen von der Inhaltsbreite ab.
-- Sie stehen hier als Zahl und nicht als Messung, weil die Bloecke gebaut
-- werden, bevor der Rahmen seine endgueltige Groesse meldet — dieselbe
-- Reihenfolgenfalle wie beim Detailbereich selbst.
--------------------------------------------------

local INSPECTOR_BAR_W = 10
local INSPECTOR_CONTENT_W = WeintCodex.Inspector:GetWidth()
                            - INSPECTOR_BAR_W - INSPECTOR_PAD * 2

local inspectorScroll, inspectorBody

local function InspectorBody()
    if inspectorBody then return inspectorBody end

    local host = WeintCodex.Inspector
    if not WeintCodex.CreateScrollArea then return host end

    local ok, sf, inner = pcall(WeintCodex.CreateScrollArea, host, 0, 0,
        host:GetWidth(), 100, true)
    if not (ok and sf and inner) then return host end

    -- Groesse aus Ankern, nicht aus einer Messung: der Detailbereich haengt
    -- selbst an contentHost und kennt seine Hoehe erst, wenn das Fenster
    -- steht (siehe UpdateContentInsets in core/ui.lua).
    sf:ClearAllPoints()
    sf:SetPoint("TOPLEFT",     host, "TOPLEFT",     0, 0)
    sf:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 0)
    inner:SetWidth(host:GetWidth() - INSPECTOR_BAR_W)
    sf.scrollBarHideable = true
    if sf.WCScrollBar then sf.WCScrollBar:Hide() end

    inspectorScroll, inspectorBody = sf, inner
    return inner
end

function WeintCodex.Navigation.ClearInspector()
    for _, w in ipairs(inspectorWidgets) do w:Hide() end
    wipe(inspectorWidgets)
    -- Ohne Bloecke gibt es keinen Detailbereich: der Inhalt bekommt die
    -- volle Breite zurueck. Frueher blieb die Spalte als leere Flaeche stehen.
    WeintCodex.SetDetailShown(false)
end

-- Raidplanung (6.61.1.0): Anmeldung und Kalender in einer Spalte, je
-- Gruppe nur mit ihrer Freigabe. Ohne beide: die Sperrseite.
-- Design 12/2026 (Etappe 5): Anmeldung und Kalender als Reiter oben, die
-- Tage bzw. Ansichten des gewaehlten Reiters links. Je Reiter nur mit
-- seiner Freigabe; ohne beide die Sperrseite.
WeintCodex.Navigation.planTab = "anmeldung"
function WeintCodex.Navigation.ShowPlanning(sub)
    local PF = WeintCodex.Navigation.PLAN_FEATURES
    local S, CAL = WeintCodex.Signup, WeintCodex.Calendar
    local canS = S and S.Items and Can(PF.anmeldung)
    local canC = CAL and CAL.Items and Can(PF.kalender)
    if not (canS or canC) then
        WeintCodex.Navigation.ShowAccessLock("anmeldung", PF.anmeldung)
        return
    end
    local want = (sub == "kalender" or sub == "anmeldung") and sub or WeintCodex.Navigation.planTab
    if want == "kalender" and not canC then want = "anmeldung" end
    if want == "anmeldung" and not canS then want = "kalender" end
    WeintCodex.Navigation.planTab = want
    local tabs = {}
    if canS then tabs[#tabs + 1] = { label = "Anmeldung", active = want == "anmeldung",
        onClick = function() WeintCodex.Navigation.ShowPlanning("anmeldung") end } end
    if canC then tabs[#tabs + 1] = { label = "Kalender", active = want == "kalender",
        onClick = function() WeintCodex.Navigation.ShowPlanning("kalender") end } end
    local items = want == "kalender" and CAL.Items() or S.Items()
    WeintCodex.Navigation.BuildSidebar("Raidplanung", items, { tabs = tabs })
    WeintCodex.Navigation.ActivateIndex(1)
end

-- Verbirgt frei belegte Aktions-Buttons in der Titelleiste (z.B. "Companion",
-- Rollen-Umschalter). Module parenten ihre eigenen Buttons einmalig an
-- WeintCodex.TitleBarActions und rufen diese Funktion beim Tab-Wechsel auf.
function WeintCodex.Navigation.ClearTitleActions()
    for _, child in ipairs({ WeintCodex.TitleBarActions:GetChildren() }) do
        child:Hide()
    end
end

local function InspectorHeader(parent, y, text)
    local h = parent:CreateFontString(nil, "OVERLAY")
    h:SetFont(WeintCodex.Fonts.sans, 9, "")
    h:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, y)
    h:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, y)
    h:SetJustifyH("LEFT")
    h:SetText(WeintCodex.ColorText("textFaint", WeintCodex.Upper(text or "")))
    table.insert(inspectorWidgets, h)
    return y - 18
end

local function InspectorDivider(parent, y)
    local d = parent:CreateTexture(nil, "OVERLAY")
    d:SetHeight(1)
    d:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, y)
    d:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, y)
    d:SetColorTexture(C.border[1], C.border[2], C.border[3], C.border[4])
    table.insert(inspectorWidgets, d)
    return y - 14
end

local function InspectorRows(parent, y, rows)
    for _, row in ipairs(rows) do
        local lbl = parent:CreateFontString(nil, "OVERLAY")
        lbl:SetFont(WeintCodex.Fonts.sans, 11, "")
        lbl:SetPoint("TOPLEFT", parent, "TOPLEFT", INSPECTOR_PAD, y)
        lbl:SetTextColor(C.textDim[1], C.textDim[2], C.textDim[3])
        lbl:SetText(row.label or "")
        table.insert(inspectorWidgets, lbl)

        local val = parent:CreateFontString(nil, "OVERLAY")
        val:SetFont(WeintCodex.Fonts.sans, 11, "")
        val:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, y)
        val:SetJustifyH("RIGHT")
        local vc = C[row.valueColor or "textNormal"] or C.textNormal
        val:SetTextColor(vc[1], vc[2], vc[3])
        val:SetText(row.value or "")
        table.insert(inspectorWidgets, val)

        y = y - 20
    end
    return y - 4
end

--------------------------------------------------
-- Fliesstext im Detailbereich
--
-- Der Kartenblock (InspectorCard) rechnet mit festen 15 px je Zeile und
-- kann deshalb nur Zeilen tragen, die in eine Zeile passen. Eine
-- Begruendung ist aber genau das nicht: sie ist ein Satz, sie bricht um,
-- und wie oft sie umbricht haengt an der Schrift und an der Sprache.
-- ALSO WIRD GEMESSEN STATT GESCHAETZT — dieselbe Regel wie bei den
-- Begruendungszeilen der Sockel- und Verzauberungsseite. Eine geschaetzte
-- Hoehe faellt genau dann auf, wenn der Text am laengsten ist, und dann
-- liegt der naechste Block darueber.
--------------------------------------------------

local function InspectorText(parent, y, opts)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(WeintCodex.Fonts.sans, opts.size or 10, "")
    fs:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, y)
    fs:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, y)
    fs:SetJustifyH("LEFT")
    fs:SetSpacing(2)
    local col = C[opts.color or "textDim"] or C.textDim
    fs:SetTextColor(col[1], col[2], col[3])
    fs:SetText(opts.text or "")

    local ok, h = pcall(fs.GetStringHeight, fs)
    h = (ok and type(h) == "number" and h > 0) and h or ((opts.size or 10) + 3)

    table.insert(inspectorWidgets, fs)
    return y - math.ceil(h) - (opts.gap or 8)
end

--------------------------------------------------
-- Eingabefeld im Detailbereich
--
-- Fuer die eine Sorte Eingabe, die von aussen kommt: eine lange
-- Zeichenkette, die jemand einfuegt (siehe modules/statweights.lua).
--
-- ZWEI FORMEN, UND DIE GROSSE IST DIE VORGABE FUER EINGEFUEGTES.
--
-- Bis 2.7.4.0 gab es nur die kleine: ein einzeiliges Feld von rund 270 px
-- mit einem Knopf daneben, in der rechten Spalte, ohne Beschriftung. Das
-- war die Stelle, an der eine mehrere Kilobyte lange Sim-Ausgabe hinein
-- soll — und sie sah aus wie ein Suchfeld. Gemeldet wurde genau das:
-- "sehr unscheinbar und schwer zu sehen". Ein Feld, das man suchen muss,
-- ist von einem fehlenden nicht zu unterscheiden.
--
-- `opts.lines` (oder `opts.multiline`) macht daraus eine Flaeche ueber die
-- ganze Breite mit dem Knopf darunter. Drei Dinge daran sind nicht
-- Geschmack:
--
--   * Eine Beschriftung darueber (`opts.label`) und ein Hinweis darunter
--     (`opts.note`) gehoeren zur Form: eine Flaeche ohne Aufschrift sagt
--     nicht, was hinein soll.
--   * Enter fuegt im mehrzeiligen Feld eine ZEILE ein, statt auszuloesen —
--     wer einen Text mit Umbruechen einfuegt, will ihn nicht bei der
--     ersten Zeile abgeschickt bekommen. Ausgeloest wird dort nur ueber
--     den Knopf, und Escape gibt den Fokus frei.
--   * Der Text wird nach dem Ausloesen NICHT geleert, wenn der Aufrufer
--     die Seite stehen laesst (`opts.keepText`): beim Sim-Import fuellt
--     das Einlesen nur die Felder daneben, und ein Feld, das sich dabei
--     selbst leert, sieht aus, als waere nichts angekommen.
--
-- Enter loest im einzeiligen Feld aus, der Knopf in beiden. Beides, weil
-- das eine die Gewohnheit ist und das andere die sichtbare Bedienung: wer
-- den Knopf nicht sieht, tippt Enter, und wer Enter nicht probiert, sucht
-- einen Knopf.
--------------------------------------------------

local function InspectorInput(parent, y, opts)
    local lines = tonumber(opts.lines)
        or (opts.multiline and 5)
        or nil

    if not lines then
        -- Die kleine Form, unveraendert: einzeilig, Knopf daneben.
        local holder = CreateFrame("Frame", nil, parent)
        holder:SetHeight(28)
        holder:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, y)
        holder:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, y)
        table.insert(inspectorWidgets, holder)

        local btnW = 92

        local box = CreateFrame("EditBox", nil, holder)
        box:SetPoint("TOPLEFT",  holder, "TOPLEFT",  0, 0)
        box:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -(btnW + 6), 0)
        box:SetAutoFocus(false)
        box:SetFontObject("GameFontHighlightSmall")
        box:SetTextInsets(6, 6, 0, 0)
        box:SetMaxLetters(0)
        WeintCodex.SetSolidBg(box, C.surface2[1], C.surface2[2], C.surface2[3], 0.95)
        WeintCodex.DrawSlimBorder(box, "hairline")

        local ghost = box:CreateFontString(nil, "OVERLAY")
        ghost:SetFont(WeintCodex.Fonts.sans, 10, "")
        ghost:SetPoint("LEFT", box, "LEFT", 6, 0)
        ghost:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3])
        ghost:SetText(opts.placeholder or "")

        local function SyncGhost()
            ghost:SetShown((box:GetText() or "") == "")
        end

        local function Accept()
            local text = box:GetText()
            -- Das Feld leeren, BEVOR der Aufrufer laeuft: der zeichnet in
            -- aller Regel die Seite neu, und dann gibt es dieses Widget
            -- nicht mehr.
            box:SetText("")
            box:ClearFocus()
            SyncGhost()
            if opts.onAccept then opts.onAccept(text) end
        end

        box:SetScript("OnTextChanged", SyncGhost)
        box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        box:SetScript("OnEnterPressed", Accept)
        -- Ein verstecktes Feld mit Tastaturfokus schluckt die
        -- Bewegungstasten (dieselbe Regel wie beim Notizfeld weiter unten).
        box:SetScript("OnHide", function(self) self:ClearFocus() end)
        SyncGhost()

        -- Eckig (radius = 0): die Eckmasken aus core/ui.lua brauchen die
        -- Farbe des Untergrunds, und der Detailbereich hat keinen eigenen —
        -- dahinter liegt der Inhaltsbereich. Ausserdem steht daneben ein
        -- eckiges Eingabefeld, und zwei Formen nebeneinander sind eine
        -- zuviel.
        local btn = WeintCodex.CreateButton(holder, {
            text = opts.buttonLabel or "Übernehmen",
            width = btnW, height = 26, size = 10, radius = 0,
            onClick = Accept,
        })
        WeintCodex.DrawSlimBorder(btn, "hairline")
        btn:SetPoint("TOPRIGHT", holder, "TOPRIGHT", 0, -1)

        return y - 34
    end

    --------------------------------------------------
    -- Die grosse Form: Beschriftung, Flaeche, Knopf darunter
    --------------------------------------------------

    local top = y

    if opts.label then
        local lbl = parent:CreateFontString(nil, "OVERLAY")
        lbl:SetFont(WeintCodex.Fonts.sans, 10, "")
        lbl:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, top)
        lbl:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, top)
        lbl:SetJustifyH("LEFT")
        lbl:SetTextColor(C.textNormal[1], C.textNormal[2], C.textNormal[3])
        lbl:SetText(opts.label)
        table.insert(inspectorWidgets, lbl)
        top = top - 16
    end

    local rowH   = 14
    local boxH   = math.max(48, lines * rowH + 10)

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetHeight(boxH)
    frame:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, top)
    frame:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, top)
    WeintCodex.SetSolidBg(frame, C.surface2[1], C.surface2[2], C.surface2[3], 0.95)
    WeintCodex.DrawSlimBorder(frame, "hairline")
    table.insert(inspectorWidgets, frame)

    -- Die Breite kommt als ZAHL und nicht aus einer Messung: der Block
    -- entsteht, bevor der Rahmen seine endgueltige Groesse meldet
    -- (dieselbe Regel wie bei INSPECTOR_CONTENT_W weiter oben).
    local innerW = INSPECTOR_CONTENT_W - 12

    local scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("TOPLEFT",     frame, "TOPLEFT",      4, -4)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4,  4)

    local box = CreateFrame("EditBox", nil, scroll)
    box:SetSize(innerW, boxH - 8)
    box:SetMultiLine(true)
    box:SetAutoFocus(false)
    box:SetMaxLetters(0)
    box:SetFont(WeintCodex.Fonts.sans, 10, "")
    box:SetTextColor(C.textNormal[1], C.textNormal[2], C.textNormal[3])
    box:SetTextInsets(4, 4, 2, 2)
    scroll:SetScrollChild(box)

    local ghost = frame:CreateFontString(nil, "OVERLAY")
    ghost:SetFont(WeintCodex.Fonts.sans, 10, "")
    ghost:SetPoint("TOPLEFT",  frame, "TOPLEFT",   9, -7)
    ghost:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -9, -7)
    ghost:SetJustifyH("LEFT")
    ghost:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3])
    ghost:SetText(opts.placeholder or "")

    local function SyncGhost()
        ghost:SetShown((box:GetText() or "") == "")
    end

    -- Ein Klick irgendwo auf die Flaeche setzt den Cursor hinein. Ohne das
    -- muesste man die Textzeile selbst treffen, und ein leeres Feld hat
    -- keine.
    frame:EnableMouse(true)
    frame:SetScript("OnMouseDown", function() box:SetFocus() end)

    local function Accept()
        local text = box:GetText()
        if not opts.keepText then
            box:SetText("")
            SyncGhost()
        end
        box:ClearFocus()
        if opts.onAccept then opts.onAccept(text) end
    end

    box:SetScript("OnTextChanged", SyncGhost)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box:SetScript("OnHide", function(self) self:ClearFocus() end)
    SyncGhost()

    top = top - boxH - 6

    local btn = WeintCodex.CreateButton(parent, {
        text = opts.buttonLabel or "Übernehmen",
        width = opts.buttonWidth or 120, height = 26, size = 10, radius = 0,
        onClick = Accept,
    })
    WeintCodex.DrawSlimBorder(btn, "hairline")
    btn:SetPoint("TOPLEFT", parent, "TOPLEFT", INSPECTOR_PAD, top)
    table.insert(inspectorWidgets, btn)

    top = top - 30

    if opts.note then
        local note = parent:CreateFontString(nil, "OVERLAY")
        note:SetFont(WeintCodex.Fonts.sans, 9, "")
        note:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, top)
        note:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, top)
        note:SetJustifyH("LEFT")
        note:SetSpacing(2)
        note:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3])
        note:SetText(opts.note)
        table.insert(inspectorWidgets, note)
        top = top - math.max(12, note:GetStringHeight() + 4)
    end

    return top - 4
end

local function InspectorListCard(parent, y, item)
    local card = CreateFrame("Frame", nil, parent)
    card:SetHeight(item.progress and 40 or 30)
    card:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, y)
    card:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, y)
    WeintCodex.SetSolidBg(card, C.bgCard[1], C.bgCard[2], C.bgCard[3], 1.0)
    WeintCodex.DrawSlimBorder(card, "hairline")

    local lbl = card:CreateFontString(nil, "OVERLAY")
    lbl:SetFont(WeintCodex.Fonts.sans, 11, "")
    lbl:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -7)
    lbl:SetPoint("RIGHT", card, "RIGHT", -70, 0)
    lbl:SetJustifyH("LEFT")
    local lc = C[item.labelColor or "textNormal"] or C.textNormal
    lbl:SetTextColor(lc[1], lc[2], lc[3])
    lbl:SetText(item.label or "")

    local val = card:CreateFontString(nil, "OVERLAY")
    val:SetFont(WeintCodex.Fonts.sans, 10, "")
    val:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, -7)
    val:SetJustifyH("RIGHT")
    local vc = C[item.valueColor or "textDim"] or C.textDim
    val:SetTextColor(vc[1], vc[2], vc[3])
    val:SetText(item.value or "")

    if item.progress then
        local barW = INSPECTOR_CONTENT_W - 20
        local track = card:CreateTexture(nil, "OVERLAY")
        track:SetHeight(3)
        track:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 10, 8)
        track:SetSize(barW, 3)
        track:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1.0)

        local fillCol = C[item.progressColor or "purple"] or C.purple
        local pct  = math.max(0, math.min(1, item.progress))
        local fill = card:CreateTexture(nil, "OVERLAY")
        fill:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 10, 8)
        fill:SetSize(math.max(1, barW * pct), 3)
        fill:SetColorTexture(fillCol[1], fillCol[2], fillCol[3], 1.0)
    end

    table.insert(inspectorWidgets, card)
    return y - card:GetHeight() - 6
end

-- Wie InspectorListCard, aber mit einer dekorativen Haekchen-Box links (fuer
-- kuratierte Kurzfassungs-Punkte, kein interaktives Checkbox-Widget noetig).
local function InspectorChecklistItem(parent, y, item)
    local card = CreateFrame("Frame", nil, parent)
    card:SetHeight(38)
    card:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, y)
    card:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, y)
    WeintCodex.SetSolidBg(card, C.bgCard[1], C.bgCard[2], C.bgCard[3], 1.0)
    WeintCodex.DrawSlimBorder(card, "hairline")

    -- Dekorative "erledigt/kuratiert"-Markierung: bewusst eine schlichte
    -- gefuellte Flaeche statt eines echten Blizzard-Icons (z.B. Readycheck-
    -- Haekchen), damit hier keine Verwechslung mit einem aktiven Raid-
    -- Readycheck entsteht - es ist rein dekorativ, kein Widget-Zustand.
    local box = CreateFrame("Frame", nil, card)
    box:SetSize(18, 18)
    box:SetPoint("LEFT", card, "LEFT", 10, 0)
    WeintCodex.SetSolidBg(box, C.surface2[1], C.surface2[2], C.surface2[3], 1.0)
    WeintCodex.DrawSlimBorder(box, "hairline")

    local check = box:CreateTexture(nil, "OVERLAY")
    check:SetSize(10, 10)
    check:SetPoint("CENTER", box, "CENTER", 0, 0)
    check:SetColorTexture(C.green[1], C.green[2], C.green[3], 0.70)

    local lbl = card:CreateFontString(nil, "OVERLAY")
    lbl:SetFont(WeintCodex.Fonts.sans, 11, "")
    lbl:SetPoint("LEFT",  box, "RIGHT", 10, 0)
    lbl:SetPoint("RIGHT", card, "RIGHT", -10, 0)
    lbl:SetJustifyH("LEFT")
    local lc = C[item.labelColor or "textNormal"] or C.textNormal
    lbl:SetTextColor(lc[1], lc[2], lc[3])
    lbl:SetText(item.label or "")

    table.insert(inspectorWidgets, card)
    return y - card:GetHeight() - 6
end

local function InspectorCard(parent, y, opts)
    local lineCount = opts.lines and #opts.lines or 0
    local h = 20 + lineCount * 15
    if opts.title    then h = h + 18 end
    if opts.subtitle then h = h + 14 end

    local card = CreateFrame("Frame", nil, parent)
    card:SetHeight(h)
    card:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, y)
    card:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, y)
    WeintCodex.SetSolidBg(card, C.bgCard[1], C.bgCard[2], C.bgCard[3], 1.0)
    WeintCodex.DrawSlimBorder(card, "hairline")

    local yy = -10
    if opts.title then
        local t = card:CreateFontString(nil, "OVERLAY")
        t:SetFont(WeintCodex.Fonts.sans, 12, "")
        t:SetPoint("TOPLEFT", card, "TOPLEFT", 10, yy)
        t:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
        t:SetText(opts.title)
        yy = yy - 18
    end
    if opts.subtitle then
        local s = card:CreateFontString(nil, "OVERLAY")
        s:SetFont(WeintCodex.Fonts.sans, 9, "")
        s:SetPoint("TOPLEFT", card, "TOPLEFT", 10, yy)
        s:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3])
        s:SetText(opts.subtitle)
        yy = yy - 14
    end
    for _, line in ipairs(opts.lines or {}) do
        local l = card:CreateFontString(nil, "OVERLAY")
        l:SetFont(WeintCodex.Fonts.sans, 10, "")
        l:SetPoint("TOPLEFT",  card, "TOPLEFT",  10, yy)
        l:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, yy)
        l:SetJustifyH("LEFT")
        l:SetTextColor(C.textDim[1], C.textDim[2], C.textDim[3])
        l:SetText(line)
        yy = yy - 15
    end

    table.insert(inspectorWidgets, card)
    return y - h - 6
end

local function InspectorButton(parent, y, opts)
    local isPrimary = (opts.style == "primary")
    local btn = WeintCodex.CreateCard(parent, {
        width = INSPECTOR_CONTENT_W, height = 32, buttonStyle = true,
        surface = isPrimary and "surface3" or "surface2",
    })
    btn:SetPoint("TOPLEFT", parent, "TOPLEFT", INSPECTOR_PAD, y)
    if isPrimary then
        WeintCodex.DrawSlimBorder(btn, "purple", 0.9, 1)
    end

    local lbl = btn:CreateFontString(nil, "OVERLAY")
    lbl:SetAllPoints(btn)
    lbl:SetFont(WeintCodex.Fonts.sans, 11, "")
    lbl:SetJustifyH("CENTER")
    lbl:SetJustifyV("MIDDLE")
    lbl:SetText(opts.label or "")
    local lc = isPrimary and C.textBright or C.textNormal
    lbl:SetTextColor(lc[1], lc[2], lc[3])

    if opts.onClick then btn:SetScript("OnClick", opts.onClick) end
    btn:SetScript("OnEnter", function(self) self:SetSurface("surface3") end)
    btn:SetScript("OnLeave", function(self) self:SetSurface(isPrimary and "surface3" or "surface2") end)

    table.insert(inspectorWidgets, btn)
    return y - 32 - 8
end

--------------------------------------------------
-- Notizfeld
--
-- Eigener Scrollbereich, wahlweise einspaltig (viel Platz pro Zeile, fuer
-- laengeren Fliesstext) oder zweispaltig (schneller Ueberblick, zwei
-- getrennte Felder nebeneinander). Welche der beiden Ansichten die
-- richtige ist, haengt allein am Inhalt - deshalb entscheidet das der
-- Nutzer ueber den Umschalter in der Kopfzeile und nicht das Addon.
-- Wird das Feld zum ersten Mal zu voll, fragt eine einmalige Einblendung
-- im Feld selbst nach; danach bleibt nur der Umschalter.
--
-- Statt der klobigen UIPanelScrollFrameTemplate-Leiste (26px) zeichnet das
-- Feld eine 8px schmale Bildlaufanzeige. Bei zwei Spalten waeren von den
-- 139px Spaltenbreite sonst kaum 110px Text uebrig geblieben.
--
-- opts:
--   title         Ueberschrift; das Feld zeichnet seine Kopfzeile selbst
--   height        Gesamthoehe des Blocks (inkl. Kopf- und Fusszeile)
--   placeholder   Hinweis im leeren Feld, String oder { Spalte1, Spalte2 }
--   columns       true = Zweispalten-Umschalter anbieten
--   get(col) / set(col, text)       Spalteninhalt, col ist immer 1 oder 2
--   getLayout() / setLayout(mode)   "single" | "columns"
--   mergeColumns()                  vor dem Wechsel auf "single" aufgerufen
--   shouldAsk() / markAsked()       einmalige Rueckfrage bei Ueberlauf
--------------------------------------------------

local NOTES_HEAD_H  = 22   -- Kopfzeile mit Titel + Umschalter
local NOTES_FOOT_H  = 15   -- Fusszeile mit Zeichenzahl + Modus
local NOTES_INSET   = 7    -- Innenabstand der Textflaeche
local NOTES_BAR_W   = 8    -- Platz fuer die schmale Bildlaufanzeige
local NOTES_COL_GAP = 12   -- Spaltenabstand inkl. Trennlinie
local NOTES_WHEEL   = 32   -- Scrollweite pro Mausrad-Raste

-- Vier umfaerbbare Rahmentexturen. DrawSlimBorder haelt keine Referenzen,
-- der Fokusrahmen braucht aber genau das.
local function NotesBorder(frame)
    local edges = {}
    for i = 1, 4 do
        edges[i] = frame:CreateTexture(nil, "OVERLAY")
    end
    edges[1]:SetPoint("TOPLEFT");     edges[1]:SetPoint("TOPRIGHT");    edges[1]:SetHeight(1)
    edges[2]:SetPoint("BOTTOMLEFT");  edges[2]:SetPoint("BOTTOMRIGHT"); edges[2]:SetHeight(1)
    edges[3]:SetPoint("TOPLEFT");     edges[3]:SetPoint("BOTTOMLEFT");  edges[3]:SetWidth(1)
    edges[4]:SetPoint("TOPRIGHT");    edges[4]:SetPoint("BOTTOMRIGHT"); edges[4]:SetWidth(1)

    return function(colorName, alpha)
        local col = C[colorName] or C.hairline
        for i = 1, 4 do
            edges[i]:SetColorTexture(col[1], col[2], col[3], alpha or col[4] or 1.0)
        end
    end
end

-- Segment des Umschalters, gleiches Muster wie der Rollen-Umschalter in
-- modules/bossguides.lua - nur kleiner, weil es in die Kopfzeile passt.
local function NotesSegment(parent, label, width)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, 16)
    b._bg = WeintCodex.SetSolidBg(b, C.surface1[1], C.surface1[2], C.surface1[3], 1.0)

    local l = b:CreateFontString(nil, "OVERLAY")
    l:SetAllPoints(b)
    l:SetFont(WeintCodex.Fonts.sans, 9, "")
    l:SetJustifyH("CENTER")
    l:SetText(label)
    b._label = l

    b.SetActive = function(self, on)
        self._active = on
        if on then
            self._bg:SetColorTexture(C.purpleDeep[1], C.purpleDeep[2], C.purpleDeep[3], 1.0)
            self._label:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
        else
            self._bg:SetColorTexture(C.surface1[1], C.surface1[2], C.surface1[3], 1.0)
            self._label:SetTextColor(C.textDim[1], C.textDim[2], C.textDim[3])
        end
    end

    b:SetScript("OnEnter", function(self)
        if not self._active then
            self._bg:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1.0)
            self._label:SetTextColor(C.textNormal[1], C.textNormal[2], C.textNormal[3])
        end
    end)
    b:SetScript("OnLeave", function(self) self:SetActive(self._active) end)

    b:SetActive(false)
    return b
end

local function NotesPromptButton(parent, label, width)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, 18)
    b._bg = WeintCodex.SetSolidBg(b, C.surface2[1], C.surface2[2], C.surface2[3], 1.0)
    WeintCodex.DrawSlimBorder(b, "purpleDim", 0.8, 1)

    local l = b:CreateFontString(nil, "OVERLAY")
    l:SetAllPoints(b)
    l:SetFont(WeintCodex.Fonts.sans, 10, "")
    l:SetJustifyH("CENTER")
    l:SetTextColor(C.textNormal[1], C.textNormal[2], C.textNormal[3])
    l:SetText(label)

    b:SetScript("OnEnter", function(self)
        self._bg:SetColorTexture(C.purpleDeep[1], C.purpleDeep[2], C.purpleDeep[3], 1.0)
        l:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
    end)
    b:SetScript("OnLeave", function(self)
        self._bg:SetColorTexture(C.surface2[1], C.surface2[2], C.surface2[3], 1.0)
        l:SetTextColor(C.textNormal[1], C.textNormal[2], C.textNormal[3])
    end)
    return b
end

local function NotesTextLength(text)
    if not text or text == "" then return 0 end
    -- Umlaute sind in UTF-8 zwei Bytes - # wuerde sie doppelt zaehlen.
    if strlenutf8 then return strlenutf8(text) end
    return #text
end

local function InspectorNotes(parent, y, opts)
    local h            = opts.height or 100
    local allowColumns = (opts.columns == true) or (opts.columns == 2)
    local headH        = (opts.title or allowColumns) and NOTES_HEAD_H or 0

    local holder = CreateFrame("Frame", nil, parent)
    holder:SetHeight(h)
    holder:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, y)
    holder:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, y)
    table.insert(inspectorWidgets, holder)

    local mode = (opts.getLayout and opts.getLayout()) or "single"
    if mode ~= "columns" or not allowColumns then mode = "single" end

    -- Einspaltig darf nie eine gefuellte, aber unsichtbare zweite Spalte
    -- zurueckbleiben - etwa aus einer Version, in der zweispaltig die
    -- einzige Ansicht war. mergeColumns ist ohne Inhalt ein No-Op.
    if mode == "single" and opts.mergeColumns then opts.mergeColumns() end

    local function Placeholder(index)
        local p = opts.placeholder
        if type(p) == "table" then return p[index] or "" end
        return (index == 1) and (p or "") or ""
    end

    -- ------------------------------------------------
    -- Kopfzeile: Titel links, Umschalter rechts
    -- ------------------------------------------------

    local segSingle, segColumns
    if headH > 0 then
        if opts.title then
            local t = holder:CreateFontString(nil, "OVERLAY")
            t:SetFont(WeintCodex.Fonts.sans, 9, "")
            t:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, -3)
            t:SetJustifyH("LEFT")
            t:SetText(WeintCodex.ColorText("textFaint", WeintCodex.Upper(opts.title)))
        end
        if allowColumns then
            segColumns = NotesSegment(holder, "2 SPALTEN", 62)
            segColumns:SetPoint("TOPRIGHT", holder, "TOPRIGHT", 0, -1)
            segSingle = NotesSegment(holder, "1 SPALTE", 56)
            segSingle:SetPoint("TOPRIGHT", segColumns, "TOPLEFT", -3, 0)
        end
    end

    -- ------------------------------------------------
    -- Textflaeche
    -- ------------------------------------------------

    local card = CreateFrame("Frame", nil, holder)
    card:SetPoint("TOPLEFT",     holder, "TOPLEFT",     0, -headH)
    card:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", 0, NOTES_FOOT_H)
    card._bg = WeintCodex.SetSolidBg(card, C.headerBg[1], C.headerBg[2], C.headerBg[3], 0.95)
    card:EnableMouse(true)

    local SetBorderTint = NotesBorder(card)
    SetBorderTint("hairline", 1)

    local colDivider = card:CreateTexture(nil, "ARTWORK")
    colDivider:SetWidth(1)
    colDivider:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)
    colDivider:Hide()

    local footLeft = holder:CreateFontString(nil, "OVERLAY")
    footLeft:SetFont(WeintCodex.Fonts.sans, 9, "")
    footLeft:SetPoint("BOTTOMLEFT", holder, "BOTTOMLEFT", 1, 1)
    footLeft:SetJustifyH("LEFT")

    local footRight = holder:CreateFontString(nil, "OVERLAY")
    footRight:SetFont(WeintCodex.Fonts.sans, 9, "")
    footRight:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -1, 1)
    footRight:SetJustifyH("RIGHT")

    local cardH  = h - headH - NOTES_FOOT_H
    local textH  = cardH - NOTES_INSET * 2
    local ready  = false
    local prompt
    local columns = {}

    local function UpdateBar(c)
        local range = c.scroll:GetVerticalScrollRange() or 0
        if range <= 1 then
            c.track:Hide()
            c.thumb:Hide()
            return
        end
        local viewH  = c.scroll:GetHeight()
        local thumbH = math.max(14, viewH * viewH / (viewH + range))
        local frac   = math.min(1, math.max(0, (c.scroll:GetVerticalScroll() or 0) / range))
        c.thumb:SetHeight(thumbH)
        c.thumb:ClearAllPoints()
        c.thumb:SetPoint("TOP", c.track, "TOP", 0, -frac * (viewH - thumbH))
        c.track:Show()
        c.thumb:Show()
    end

    local function RefreshFooter()
        if not ready then return end
        local total = 0
        for i = 1, (mode == "columns") and 2 or 1 do
            total = total + NotesTextLength(columns[i].box:GetText())
        end
        if total == 0 then
            footLeft:SetText(WeintCodex.ColorText("textGhost", "Leer - ins Feld klicken"))
        else
            footLeft:SetText(WeintCodex.ColorText("textGhost", total .. " Zeichen"))
        end
        footRight:SetText(WeintCodex.ColorText("textGhost",
            (mode == "columns") and "2 Spalten" or "1 Spalte"))
    end

    -- Einmalige Rueckfrage, sobald der Text das sichtbare Feld zum ersten
    -- Mal ueberlaeuft. Bewusst kein Popup: eine Einblendung im Feld selbst
    -- unterbricht das Tippen nicht.
    local function MaybeAsk()
        if not (prompt and allowColumns) or mode ~= "single" then return end
        if not (opts.shouldAsk and opts.shouldAsk()) then return end
        if (columns[1].scroll:GetVerticalScrollRange() or 0) <= 4 then return end
        prompt:Show()
    end

    local function BuildColumn(index)
        local c = {}

        c.scroll = CreateFrame("ScrollFrame", nil, card)
        c.scroll:EnableMouseWheel(true)

        c.box = CreateFrame("EditBox", nil, c.scroll)
        local box = c.box
        box:SetMultiLine(true)
        box:SetMaxLetters(0)
        box:SetAutoFocus(false)
        box:SetFont(WeintCodex.Fonts.sans, 11, "")
        box:SetTextColor(C.textNormal[1], C.textNormal[2], C.textNormal[3])
        box:SetTextInsets(0, 0, 0, 0)
        box:SetHeight(textH)
        c.scroll:SetScrollChild(box)

        c.track = card:CreateTexture(nil, "ARTWORK")
        c.track:SetWidth(2)
        c.track:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)
        c.track:Hide()

        c.thumb = card:CreateTexture(nil, "OVERLAY")
        c.thumb:SetWidth(2)
        c.thumb:SetColorTexture(C.textFaint[1], C.textFaint[2], C.textFaint[3], 0.65)
        c.thumb:Hide()

        c.hint = card:CreateFontString(nil, "ARTWORK")
        c.hint:SetFont(WeintCodex.Fonts.sans, 10, "")
        c.hint:SetTextColor(C.textGhost[1], C.textGhost[2], C.textGhost[3])
        c.hint:SetJustifyH("LEFT")
        c.hint:SetJustifyV("TOP")
        c.hint:SetText(Placeholder(index))

        local function RefreshHint()
            if (box:GetText() or "") == "" and not box:HasFocus() then
                c.hint:Show()
            else
                c.hint:Hide()
            end
        end
        c.RefreshHint = RefreshHint

        box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        -- ClearInspector versteckt die Widgets nur. Ein verstecktes Feld,
        -- das den Tastaturfokus behaelt, wuerde die Bewegungstasten
        -- schlucken - deshalb hier zwingend loslassen.
        box:SetScript("OnHide", function(self) self:ClearFocus() end)
        box:SetScript("OnTextChanged", function(self, userInput)
            if ScrollingEdit_OnTextChanged then
                ScrollingEdit_OnTextChanged(self, c.scroll)
            else
                c.scroll:UpdateScrollChildRect()
            end
            if not c.suppress and opts.set then opts.set(index, self:GetText()) end
            RefreshHint()
            UpdateBar(c)
            RefreshFooter()
            if userInput then MaybeAsk() end
        end)
        box:SetScript("OnCursorChanged", function(self, x, cy, cw, ch)
            if ScrollingEdit_OnCursorChanged then
                ScrollingEdit_OnCursorChanged(self, x, cy, cw, ch)
            end
        end)
        -- Haelt den Cursor beim Tippen im sichtbaren Bereich. Der Scrollframe
        -- muss explizit mit, self:GetParent() ist nicht in jedem Client der
        -- Rueckfallweg.
        box:SetScript("OnUpdate", function(self, elapsed)
            if ScrollingEdit_OnUpdate then
                ScrollingEdit_OnUpdate(self, elapsed, c.scroll)
            end
        end)
        box:SetScript("OnEditFocusGained", function()
            SetBorderTint("purple", 0.9)
            card._bg:SetColorTexture(C.surface1[1], C.surface1[2], C.surface1[3], 1.0)
            RefreshHint()
        end)
        box:SetScript("OnEditFocusLost", function()
            SetBorderTint("hairline", 1)
            card._bg:SetColorTexture(C.headerBg[1], C.headerBg[2], C.headerBg[3], 0.95)
            RefreshHint()
        end)

        c.scroll:SetScript("OnMouseWheel", function(self, delta)
            local range = self:GetVerticalScrollRange() or 0
            local v = (self:GetVerticalScroll() or 0) - delta * NOTES_WHEEL
            if v < 0 then v = 0 elseif v > range then v = range end
            self:SetVerticalScroll(v)
        end)
        c.scroll:SetScript("OnVerticalScroll",     function() UpdateBar(c) end)
        c.scroll:SetScript("OnScrollRangeChanged", function() UpdateBar(c) end)

        c.suppress = true
        box:SetText((opts.get and opts.get(index)) or "")
        c.suppress = false
        RefreshHint()

        return c
    end

    local function Layout()
        local innerW = INSPECTOR_CONTENT_W - NOTES_INSET * 2
        local two    = (mode == "columns")
        local colW   = two and math.floor((innerW - NOTES_COL_GAP) / 2) or innerW
        local textW  = colW - NOTES_BAR_W

        for i = 1, 2 do
            local c = columns[i]
            if two or i == 1 then
                local leftX = NOTES_INSET + ((i == 2) and (colW + NOTES_COL_GAP) or 0)

                c.scroll:ClearAllPoints()
                c.scroll:SetPoint("TOPLEFT", card, "TOPLEFT", leftX, -NOTES_INSET)
                c.scroll:SetSize(textW, textH)
                c.box:SetWidth(textW)

                c.track:ClearAllPoints()
                c.track:SetPoint("TOPLEFT", card, "TOPLEFT", leftX + textW + 3, -NOTES_INSET)
                c.track:SetHeight(textH)

                c.hint:ClearAllPoints()
                c.hint:SetPoint("TOPLEFT", card, "TOPLEFT", leftX, -NOTES_INSET)
                c.hint:SetWidth(textW)

                c.scroll:Show()
                c.RefreshHint()
                UpdateBar(c)
            else
                c.box:ClearFocus()
                c.scroll:Hide()
                c.track:Hide()
                c.thumb:Hide()
                c.hint:Hide()
            end
        end

        if two then
            colDivider:ClearAllPoints()
            colDivider:SetPoint("TOPLEFT", card, "TOPLEFT",
                NOTES_INSET + colW + math.floor(NOTES_COL_GAP / 2), -NOTES_INSET)
            colDivider:SetHeight(textH)
            colDivider:Show()
        else
            colDivider:Hide()
        end

        if segSingle  then segSingle:SetActive(not two)  end
        if segColumns then segColumns:SetActive(two)     end
    end

    -- Wechsel auf eine Spalte darf nichts unsichtbar machen: mergeColumns
    -- haengt Spalte 2 an Spalte 1 an, statt sie im SavedData liegen zu
    -- lassen, wo sie niemand mehr sieht.
    local function SetMode(newMode, remember)
        if newMode == mode then return end
        if newMode == "single" and opts.mergeColumns then opts.mergeColumns() end

        mode = newMode
        if remember and opts.setLayout then opts.setLayout(mode) end

        for i = 1, 2 do
            local c = columns[i]
            c.suppress = true
            c.box:SetText((opts.get and opts.get(i)) or "")
            c.suppress = false
            c.scroll:SetVerticalScroll(0)
        end

        Layout()
        RefreshFooter()
    end

    columns[1] = BuildColumn(1)
    columns[2] = BuildColumn(2)

    -- Klick auf die freie Flaeche unter dem Text setzt den Cursor - ohne
    -- das muss man exakt die Textzeile treffen.
    card:SetScript("OnMouseDown", function(self)
        local target = columns[1]
        if mode == "columns" then
            local cursorX = GetCursorPosition() / self:GetEffectiveScale()
            if cursorX > (self:GetLeft() + self:GetWidth() / 2) then
                target = columns[2]
            end
        end
        target.box:SetFocus()
    end)

    if allowColumns then
        prompt = CreateFrame("Frame", nil, card)
        prompt:SetPoint("BOTTOMLEFT",  card, "BOTTOMLEFT",   1, 1)
        prompt:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -1, 1)
        prompt:SetHeight(46)
        prompt:SetFrameLevel(card:GetFrameLevel() + 5)
        prompt:EnableMouse(true)
        WeintCodex.SetSolidBg(prompt, C.surface3[1], C.surface3[2], C.surface3[3], 0.97)

        local topEdge = prompt:CreateTexture(nil, "OVERLAY")
        topEdge:SetPoint("TOPLEFT")
        topEdge:SetPoint("TOPRIGHT")
        topEdge:SetHeight(1)
        topEdge:SetColorTexture(C.purpleDim[1], C.purpleDim[2], C.purpleDim[3], 0.85)

        local q = prompt:CreateFontString(nil, "OVERLAY")
        q:SetFont(WeintCodex.Fonts.sans, 10, "")
        q:SetPoint("TOPLEFT",  prompt, "TOPLEFT",   8, -7)
        q:SetPoint("TOPRIGHT", prompt, "TOPRIGHT", -8, -7)
        q:SetJustifyH("LEFT")
        q:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3])
        q:SetText("Viel Text. Lieber zwei Spalten nebeneinander?")

        local bColumns = NotesPromptButton(prompt, "2 Spalten", 74)
        bColumns:SetPoint("BOTTOMRIGHT", prompt, "BOTTOMRIGHT", -8, 6)

        local bScroll = NotesPromptButton(prompt, "Scrollen", 74)
        bScroll:SetPoint("BOTTOMRIGHT", bColumns, "BOTTOMLEFT", -6, 0)

        bColumns:SetScript("OnClick", function()
            if opts.markAsked then opts.markAsked() end
            prompt:Hide()
            SetMode("columns", true)
        end)
        bScroll:SetScript("OnClick", function()
            if opts.markAsked then opts.markAsked() end
            prompt:Hide()
        end)
        prompt:Hide()
    end

    if segSingle then
        -- Wer den Umschalter benutzt, kennt ihn - die Rueckfrage waere ab
        -- da nur noch im Weg.
        segSingle:SetScript("OnClick", function()
            if opts.markAsked then opts.markAsked() end
            if prompt then prompt:Hide() end
            SetMode("single", true)
        end)
        segColumns:SetScript("OnClick", function()
            if opts.markAsked then opts.markAsked() end
            if prompt then prompt:Hide() end
            SetMode("columns", true)
        end)
    end

    ready = true
    Layout()
    RefreshFooter()

    return y - h - 6
end

--------------------------------------------------
-- Item-Liste mit eigenem Scrollbereich
--
-- Der Inspector selbst kann nicht scrollen: SetInspector setzt alle
-- Bloecke absolut untereinander, was unten rausfaellt ist weg. Eine
-- Liste unbekannter Laenge braucht deshalb ihren eigenen Scrollbereich.
--
-- opts:
--   height       Zahl, oder "fill" = Restplatz bis zum unteren Rand
--   reserveBelow Pixel, die "fill" fuer nachfolgende Bloecke freilaesst
--   minHeight    Untergrenze fuer "fill" (Default 100)
--   empty        Text, wenn items leer ist
--   items        { { id, sublabel, state = "have"|"variant"|"open" }, ... }
--
-- Der Anzeigename kommt aus GetItemInfo, nicht vom Aufrufer - damit er
-- zur Client-Sprache passt (gleiche Doktrin wie WeintCodex_GetGemName).
--------------------------------------------------

local ITEM_ROW_H     = 30
local ITEM_SCROLLBAR = 26

-- Statusmarker rechts in der Zeile. Bewusst dieselben Texturen wie das
-- Status-System der Charakterseite, damit "erledigt" ueberall gleich
-- aussieht. "open" bekommt einen gedimmten Punkt statt eines roten
-- Kreuzes - ein fehlendes BiS-Item ist kein Fehler.
local ITEM_STATE = {
    have    = { icon = "Interface\\RaidFrame\\ReadyCheck-Ready",       size = 16, alpha = 1.00 },
    variant = { icon = "Interface\\DialogFrame\\UI-Dialog-Icon-Alert", size = 16, alpha = 1.00 },
    open    = { icon = "Interface\\Buttons\\UI-MinusButton-UP",        size = 12, alpha = 0.35 },
}

-- Zeilen, deren Item beim Rendern noch nicht im Client-Cache lag.
-- itemID -> Liste von Zeilen, die nachgezogen werden muessen.
local pendingItemRows = {}

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end

-- Name, Link, Qualitaet, Symbol eines Gegenstands - C_Item zuerst, dann die
-- alten globalen Aufrufe; nil, solange der Client ihn nicht geladen hat
-- (dann wird nachgeladen). Nie ein Fehler, wenn eine Funktion fehlt.
function WeintCodex.ItemInfo(item)
    local ci = _G.C_Item
    local name, link, quality, texture
    for _, f in ipairs({ ci and ci.GetItemInfo or false, _G.GetItemInfo or false }) do
        if f then
            local ok, n, l, q, _, _, _, _, _, _, t = pcall(f, item)
            if ok and Plain(n) then
                name, link, quality, texture = Plain(n), Plain(l), Plain(q), Plain(t)
                break
            end
        end
    end
    if not texture then
        for _, f in ipairs({ ci and ci.GetItemIconByID or false, _G.GetItemIcon or false }) do
            if f then
                local ok, t = pcall(f, item)
                if ok and Plain(t) then texture = Plain(t) break end
            end
        end
    end
    if not name and type(item) == "number" and ci and ci.RequestLoadItemDataByID then
        pcall(ci.RequestLoadItemDataByID, item)
    end
    return name, link, quality, texture
end

-- Farbe einer Qualitaet als { r, g, b } oder nil.
function WeintCodex.ItemQualityColor(quality)
    if type(quality) ~= "number" then return nil end
    local ci = _G.C_Item
    for _, f in ipairs({ ci and ci.GetItemQualityColor or false, _G.GetItemQualityColor or false }) do
        if f then
            local ok, r, g, b = pcall(f, quality)
            r, g, b = ok and Plain(r), ok and Plain(g), ok and Plain(b)
            if type(r) == "number" and type(g) == "number" and type(b) == "number" then return { r, g, b } end
        end
    end
    return nil
end

local function ApplyItemDisplay(row)
    local itemId = row._itemID
    if not itemId then return true end

    -- 1.0.8.23 (Fehlerbericht, Seite "Buecher"): Forever kennt das globale
    -- GetItemInfo nicht mehr - nur C_Item. Beide versucht, nie ungeschuetzt.
    local name, link, quality, texture = WeintCodex.ItemInfo(itemId)
    row._icon:SetTexture(texture or "Interface\\Icons\\INV_Misc_QuestionMark")

    if name then
        row._link = link
        row._name:SetText(name)

        local r, g, b = C.textNormal[1], C.textNormal[2], C.textNormal[3]
        local qc = WeintCodex.ItemQualityColor(quality)
        if qc then r, g, b = qc[1], qc[2], qc[3] end
        row._name:SetTextColor(r, g, b)
        return true
    end

    -- Noch nicht im Cache: Platzhalter zeigen, Nachziehen abwarten
    row._name:SetText("Item #" .. itemId)
    row._name:SetTextColor(C.textDim[1], C.textDim[2], C.textDim[3])
    return false
end

local itemInfoWatcher = CreateFrame("Frame")
itemInfoWatcher:RegisterEvent("GET_ITEM_INFO_RECEIVED")
pcall(itemInfoWatcher.RegisterEvent, itemInfoWatcher, "ITEM_DATA_LOAD_RESULT")
itemInfoWatcher:SetScript("OnEvent", WeintCodex.Measured("Navigation", function(_, _, itemId)
    local rows = itemId and pendingItemRows[itemId]
    if not rows then return end

    pendingItemRows[itemId] = nil
    for _, row in ipairs(rows) do
        -- Zeilen aus einem inzwischen ersetzten Inspector einfach
        -- ueberspringen (ClearInspector versteckt sie nur).
        if row._itemID == itemId and row:IsShown() then
            ApplyItemDisplay(row)
        end
    end
end))

local function CreateItemRow(parent, item, width, offsetY)
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(width, ITEM_ROW_H)
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, offsetY)
    row._itemID = item.id

    local bg = WeintCodex.SetSolidBg(row, C.bgCard[1], C.bgCard[2], C.bgCard[3], 1.0)
    WeintCodex.DrawSlimBorder(row, "hairline")
    row._bg = bg

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(20, 20)
    icon:SetPoint("LEFT", row, "LEFT", 5, 0)
    row._icon = icon

    local state  = ITEM_STATE[item.state] or ITEM_STATE.open
    local marker = row:CreateTexture(nil, "OVERLAY")
    marker:SetSize(state.size, state.size)
    marker:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    marker:SetTexture(state.icon)
    marker:SetAlpha(state.alpha)

    local hasSub  = item.sublabel and item.sublabel ~= ""
    local nameTop = hasSub and -5 or -9

    local name = row:CreateFontString(nil, "OVERLAY")
    name:SetFont(WeintCodex.Fonts.sans, 11, "")
    name:SetPoint("TOPLEFT",  row, "TOPLEFT",  30, nameTop)
    name:SetPoint("TOPRIGHT", row, "TOPRIGHT", -(state.size + 12), nameTop)
    name:SetJustifyH("LEFT")
    name:SetWordWrap(false)
    row._name = name

    if hasSub then
        local sub = row:CreateFontString(nil, "OVERLAY")
        sub:SetFont(WeintCodex.Fonts.sans, 9, "")
        sub:SetPoint("TOPLEFT",  row, "TOPLEFT",  30, -18)
        sub:SetPoint("TOPRIGHT", row, "TOPRIGHT", -(state.size + 12), -18)
        sub:SetJustifyH("LEFT")
        sub:SetWordWrap(false)
        sub:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3])
        sub:SetText(item.sublabel)
    end

    if not ApplyItemDisplay(row) then
        pendingItemRows[item.id] = pendingItemRows[item.id] or {}
        table.insert(pendingItemRows[item.id], row)
    end

    row:SetScript("OnEnter", function(self)
        if self._bg then
            self._bg:SetColorTexture(C.surface2[1], C.surface2[2], C.surface2[3], 1.0)
        end

        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        -- SetItemByID gibt es nicht in jedem Client - SetHyperlink schon.
        local ok = pcall(GameTooltip.SetItemByID, GameTooltip, self._itemID)
        if not ok then
            GameTooltip:SetHyperlink("item:" .. self._itemID)
        end
        GameTooltip:Show()
    end)

    row:SetScript("OnLeave", function(self)
        if self._bg then
            self._bg:SetColorTexture(C.bgCard[1], C.bgCard[2], C.bgCard[3], 1.0)
        end
        GameTooltip:Hide()
    end)

    -- Shift-Klick verlinkt ins Chatfenster, Strg-Klick oeffnet die
    -- Anprobe - HandleModifiedItemClick kennt beide Faelle.
    row:SetScript("OnClick", function(self)
        if self._link and HandleModifiedItemClick then
            HandleModifiedItemClick(self._link)
        end
    end)

    return row
end

local function InspectorItemList(parent, y, opts)
    local h

    if opts.height == "fill" then
        local reserve = opts.reserveBelow or 0
        h = parent:GetHeight() + y - reserve - 20
        h = math.max(opts.minHeight or 100, h)
    else
        h = opts.height or 160
    end

    local container = CreateFrame("Frame", nil, parent)
    container:SetHeight(h)
    container:SetPoint("TOPLEFT",  parent, "TOPLEFT",  INSPECTOR_PAD, y)
    container:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -INSPECTOR_PAD, y)
    table.insert(inspectorWidgets, container)

    local items = opts.items or {}

    if #items == 0 then
        local empty = container:CreateFontString(nil, "OVERLAY")
        empty:SetFont(WeintCodex.Fonts.sans, 11, "")
        empty:SetPoint("TOPLEFT",  container, "TOPLEFT",  0, -2)
        empty:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -2)
        empty:SetJustifyH("LEFT")
        empty:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3])
        empty:SetText(opts.empty or "Keine Einträge.")

        -- Ohne Inhalt nur so viel Platz belegen, wie der Hinweis braucht.
        local emptyH = math.max(empty:GetStringHeight(), 14)
        container:SetHeight(emptyH)
        return y - emptyH - 6
    end

    local scroll = CreateFrame("ScrollFrame", nil, container, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",     container, "TOPLEFT",     0, 0)
    scroll:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -ITEM_SCROLLBAR, 0)

    local rowW  = INSPECTOR_CONTENT_W - ITEM_SCROLLBAR
    local inner = CreateFrame("Frame", nil, scroll)
    inner:SetSize(rowW, #items * ITEM_ROW_H)
    scroll:SetScrollChild(inner)

    local rowY = 0
    for _, item in ipairs(items) do
        CreateItemRow(inner, item, rowW, rowY)
        rowY = rowY - ITEM_ROW_H
    end

    return y - h - 6
end

-- blocks: Liste von { type = "header"|"rows"|"text"|"input"|"list"|"checklist"|"card"|"notes"|"button"|"itemlist"|"divider"|"spacer", ... }
function WeintCodex.Navigation.SetInspector(blocks, width)
    WeintCodex.Navigation.ClearInspector()
    if not blocks or #blocks == 0 then return end
    -- 1.0.5.55: Breite je Seite (Berufe: schmaler), sonst die 372 px.
    if WeintCodex.SetDetailWidth then
        WeintCodex.SetDetailWidth(width)
        local w = WeintCodex.DetailWidth()
        INSPECTOR_CONTENT_W = w - INSPECTOR_BAR_W - INSPECTOR_PAD * 2
        if inspectorBody then inspectorBody:SetWidth(w - INSPECTOR_BAR_W) end
    end

    -- Der Detailbereich ist keine eigene Fensterspalte mehr, sondern die
    -- rechte Spalte der Seite (372 px, Entwurf: Raster "1fr 372px"). Er
    -- erscheint nur, wenn es wirklich etwas zu zeigen gibt - ContentPanel
    -- schrumpft dann automatisch, die Module merken davon nichts.
    WeintCodex.SetDetailShown(true)

    local parent = InspectorBody()
    local y = 0

    for _, block in ipairs(blocks or {}) do
        if block.type == "header" then
            y = InspectorHeader(parent, y, block.text)
        elseif block.type == "rows" then
            y = InspectorRows(parent, y, block.rows or {})
        elseif block.type == "list" then
            if block.title then y = InspectorHeader(parent, y, block.title) end
            for _, item in ipairs(block.items or {}) do
                y = InspectorListCard(parent, y, item)
            end
        elseif block.type == "checklist" then
            if block.title then y = InspectorHeader(parent, y, block.title) end
            for _, item in ipairs(block.items or {}) do
                y = InspectorChecklistItem(parent, y, item)
            end
        elseif block.type == "text" then
            y = InspectorText(parent, y, block)
        elseif block.type == "input" then
            y = InspectorInput(parent, y, block)
        elseif block.type == "card" then
            y = InspectorCard(parent, y, block)
        elseif block.type == "notes" then
            y = InspectorNotes(parent, y, block)
        elseif block.type == "itemlist" then
            y = InspectorItemList(parent, y, block)
        elseif block.type == "button" then
            y = InspectorButton(parent, y, block)
        elseif block.type == "divider" then
            y = InspectorDivider(parent, y)
        elseif block.type == "spacer" then
            y = y - (block.height or 12)
        elseif block.type == "custom" and block.create then
            -- 6.59.0.0: eigene Flaeche (z. B. Kartenausschnitt der Buecher).
            -- create(parent, breite) liefert einen Rahmen; seine Hoehe zaehlt.
            local okC, w = pcall(block.create, parent, INSPECTOR_CONTENT_W)
            if okC and type(w) == "table" and w.SetPoint then
                w:SetParent(parent)
                w:ClearAllPoints()
                w:SetPoint("TOPLEFT", parent, "TOPLEFT", INSPECTOR_PAD, y)
                w:Show()
                table.insert(inspectorWidgets, w)
                y = y - (w:GetHeight() or 0) - 8
            end
        end
    end

    -- Erst jetzt steht die Hoehe des Inhalts fest. Ohne sie bleibt das
    -- Bildlauffeld bei seiner Anfangshoehe und rollt nicht — der Fehler,
    -- der sich als "der untere Teil fehlt" zeigt.
    if inspectorBody and inspectorScroll then
        local needed  = math.max(1, -y + 8)
        local visible = inspectorScroll:GetHeight() or 0
        inspectorBody:SetHeight(math.max(needed, visible))
        inspectorScroll:SetVerticalScroll(0)
        if inspectorScroll.UpdateScrollChildRect then
            inspectorScroll:UpdateScrollChildRect()
        end
        -- Eine Leiste ohne Bildlauf ist ein Bedienelement, das nichts tut
        -- (dieselbe Regel wie in core/onboarding.lua).
        local bar = inspectorScroll.WCScrollBar
        if bar then
            if needed > visible then bar:Show() else bar:Hide() end
        end
    end
end

--------------------------------------------------
-- Content Panel cleaner
--------------------------------------------------

local function ClearContentPanel()
    local cp = WeintCodex.ContentPanel
    if not cp then
        print("WeintCodex: ContentPanel fehlt")
        return
    end
    for _, child in pairs({cp:GetChildren()}) do
        child:Hide()
    end
end

--------------------------------------------------
-- Tab switching
--------------------------------------------------

-- Welcher Bereich gerade offen ist. `activeTab` ist eine Dateilokale
-- und war von aussen nicht zu erfahren; ein Modul, das sich nach
-- einer Datenlieferung selbst neu zeichnen will, muss aber wissen, ob
-- es ueberhaupt gerade sichtbar ist (siehe WeakAuras.Refresh).
function WeintCodex.Navigation.CurrentTab()
    return activeTab
end

function WeintCodex.Navigation.SwitchTo(tabId)
    -- 1.0.14.0 (Wunsch: "beim zuletzt geoeffneten Fenster direkt wieder
    -- reinkommen"): die Rubrik fuer das naechste Oeffnen merken.
    local sw = WeintCodex.SavedData and WeintCodex.SavedData.window
    if type(sw) == "table" and type(tabId) == "string" then sw.lastTab = tabId end
    compactMenuOpen = false
    WeintCodex.Navigation.ClearSidebar()
    WeintCodex.Navigation.ClearInspector()
    WeintCodex.Navigation.ClearTitleActions()
    ClearContentPanel()
    -- 6.26.9.3 (Beta-Test: "beim Wechsel der Rubrik ein weicher Uebergang"):
    -- der Inhalt blendet ein (core/ui.lua, WeintCodex.FadeIn). Nur, wenn
    -- das Fenster schon offen ist - beim Oeffnen blendet es selbst.
    local main, cp = WeintCodex.MainFrame, WeintCodex.ContentPanel
    if cp and main and main:IsShown() and not (WeintCodex.fades and WeintCodex.fades[main]) then
        WeintCodex.FadeIn(cp)
    end

    -- Ein Reiter unter einem anderen Eintrag (SUBTABS): dessen Bereich,
    -- aufgeschlagen auf dem Reiter.
    local sub
    if SUBTABS[tabId] then
        tabId, sub = SUBTABS[tabId].tab, SUBTABS[tabId].sub
    end

    -- Einziger Kontrollpunkt für gesperrte Bereiche. Deckt Rail-Klicks,
    -- GoToTab (Slash-Befehle, Knoepfe der Uebersicht) sowie core/search.lua
    -- mit ab, weil alle hier hereinlaufen. Import ist nie gesperrt; der
    -- Gate fuer die Daten selbst sitzt in ProcessImport (modules/sync.lua).
    local needed = tabFeature[tabId]
    if needed and not Can(needed) then
        WeintCodex.Navigation.ShowAccessLock(tabId, needed)
        return
    end
    -- 1.1.5.0: Endgame erst auf der Hoechststufe (ApplyLevelGate).
    if not WeintCodex.Navigation.LevelOpen(tabId) then
        WeintCodex.Navigation.ShowLevelLock(tabId)
        return
    end

    if tabId == "uebersicht" then
        -- Die Startseite raeumt selbst auf, deshalb genuegt der direkte Aufruf.
        if WeintCodex.ShowHome then WeintCodex.ShowHome() end
    elseif tabId == "raids" then
        if WeintCodex.RaidPages and WeintCodex.RaidPages.Show then
            WeintCodex.RaidPages.Show()
        end
    elseif tabId == "dungeons" then
        if WeintCodex.DungeonPages and WeintCodex.DungeonPages.Show then
            WeintCodex.DungeonPages.Show()
        end
    elseif tabId == "beute" then
        if WeintCodex.LootBook and WeintCodex.LootBook.Show then
            WeintCodex.LootBook.Show()
        end
    elseif tabId == "endgame" then
        if WeintCodex.Endgame and WeintCodex.Endgame.Show then
            WeintCodex.Endgame.Show()
        end
    elseif tabId == "anmeldung" then
        WeintCodex.Navigation.ShowPlanning(sub)
    elseif tabId == "gruppe" then
        if WeintCodex.GroupCheck and WeintCodex.GroupCheck.Show then
            WeintCodex.GroupCheck.Show()
        end
    elseif tabId == "charakter" then
        if WeintCodex.Charakter and WeintCodex.Charakter.Show then
            WeintCodex.Charakter.Show()
        end
    elseif tabId == "lehrer" then
        if WeintCodex.Trainer and WeintCodex.Trainer.Show then
            WeintCodex.Trainer.Show(sub or "spells")
        end
    elseif tabId == "berufe" then
        if WeintCodex.Professions and WeintCodex.Professions.Show then
            WeintCodex.Professions.Show()
        end
    elseif tabId == "taschen" then
        if WeintCodex.Bags and WeintCodex.Bags.Show then
            WeintCodex.Bags.Show(sub)
        end
    elseif tabId == "buecher" then
        if WeintCodex.BooksPage and WeintCodex.BooksPage.Show then
            WeintCodex.BooksPage.Show()
        end
    elseif tabId == "materialien" then
        if WeintCodex.Materials and WeintCodex.Materials.Show then
            WeintCodex.Materials.Show()
        end
    elseif tabId == "companion" then
        if WeintCodex.CompanionPage and WeintCodex.CompanionPage.Show then
            WeintCodex.CompanionPage.Show(sub)
        end
    elseif tabId == "settings" then
        if WeintCodex.Settings and WeintCodex.Settings.Show then
            WeintCodex.Settings.Show()
        end
    end
end

--------------------------------------------------
-- Placeholder
--------------------------------------------------

local placeholderFrame = nil

function WeintCodex.Navigation.ShowPlaceholder(title, msg)
    ClearContentPanel()
    if not placeholderFrame then
        local pf = CreateFrame("Frame", nil, WeintCodex.ContentPanel)
        pf:SetAllPoints(WeintCodex.ContentPanel)

        local t = pf:CreateFontString(nil, "OVERLAY")
        t:SetFont(WeintCodex.Fonts.sansSemi, 20, "")
        t:SetPoint("CENTER", pf, "CENTER", 0, 30)
        t:SetTextColor(C.purple[1], C.purple[2], C.purple[3])
        pf._title = t

        local sub = pf:CreateFontString(nil, "OVERLAY")
        sub:SetFont(WeintCodex.Fonts.sans, 12, "")
        sub:SetPoint("TOP", t, "BOTTOM", 0, -12)
        sub:SetTextColor(C.textDim[1], C.textDim[2], C.textDim[3])
        sub:SetWidth(600)
        sub:SetJustifyH("CENTER")
        pf._sub = sub

        placeholderFrame = pf
    end
    placeholderFrame._title:SetText(title or "")
    placeholderFrame._sub:SetText(msg or "")
    placeholderFrame:Show()
end

--------------------------------------------------
-- Sperrseite (Zugriffsprofil)
--------------------------------------------------
-- Eigener Frame statt ShowPlaceholder: hier stehen drei Textblöcke und eine
-- Hinweiskarte, nicht nur Titel und Untertitel. Aufbau bewusst wie
-- modules/academy.lua:DrawNotice, damit gesperrte und "noch keine Daten"-
-- Zustände gleich aussehen.
--------------------------------------------------

local AREA_LABEL = {
    anmeldung   = "Raidplanung",
    materialien = "Materialien",
    kalender    = "Kalender",
    endgame     = "Endgame",
}

local lockFrame = nil

local function EnsureLockFrame()
    if not lockFrame then
        local lf = CreateFrame("Frame", nil, WeintCodex.ContentPanel)
        lf:SetAllPoints(WeintCodex.ContentPanel)

        local card = WeintCodex.CreateCard(lf, { height = 132,
            surface = "surface1", style = "border", borderColor = "hairline" })
        card:SetPoint("TOPLEFT",  lf, "TOPLEFT",   24, -32)
        card:SetPoint("TOPRIGHT", lf, "TOPRIGHT", -24, -32)

        local title = card:CreateFontString(nil, "OVERLAY")
        title:SetFont(WeintCodex.Fonts.sansBold, 22, "")
        title:SetPoint("TOPLEFT", card, "TOPLEFT", 16, -14)
        title:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
        lf._title = title

        local reason = card:CreateFontString(nil, "OVERLAY")
        reason:SetFont(WeintCodex.Fonts.sans, 12, "")
        reason:SetPoint("TOPLEFT",  title, "BOTTOMLEFT", 0, -10)
        reason:SetPoint("RIGHT",    card,  "RIGHT",     -16, 0)
        reason:SetJustifyH("LEFT")
        reason:SetSpacing(3)
        reason:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3])
        lf._reason = reason

        local hint = card:CreateFontString(nil, "OVERLAY")
        hint:SetFont(WeintCodex.Fonts.sans, 11, "")
        hint:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 16, 12)
        hint:SetPoint("RIGHT",      card, "RIGHT",     -16, 0)
        hint:SetJustifyH("LEFT")
        lf._hint = hint

        lockFrame = lf
    end
    return lockFrame
end

function WeintCodex.Navigation.ShowAccessLock(tabId, featureKey)
    ClearContentPanel()

    local Access = WeintCodex.Access
    EnsureLockFrame()

    local profile = Access and Access.Profile()

    lockFrame._title:SetText((Access and Access.LOCK_TITLE) or "Bereich gesperrt")
    lockFrame._reason:SetText(Access and Access.Reason(featureKey) or "")

    local notice = profile and profile.notice
    if notice and notice ~= "" then
        lockFrame._hint:SetText(WeintCodex.ColorText("textDim", notice))
    else
        lockFrame._hint:SetText(WeintCodex.ColorText("textFaint",
            "Dein Zugriffsprofil zeigt dir /wc access."))
    end

    WeintCodex.SetBreadcrumb(AREA_LABEL[tabId] or tabId, "Gesperrt")

    local blocks = {
        { type = "header", text = "Zugriff" },
        { type = "rows", rows = {
            { label = "Rang",      value = Access and Access.TierLabel() or "—",
              valueColor = Access and Access.TierColor() or "textFaint" },
            { label = "Community", value = Access and Access.CommunityName() or "—" },
            { label = "Bereich",   value = AREA_LABEL[tabId] or tabId,
              valueColor = "textFaint" },
        }},
        { type = "divider" },
        { type = "header", text = "Warum sehe ich das nicht?" },
        { type = "card", lines = (Access and Access.LOCK_CARD) or {} },
    }

    WeintCodex.Navigation.SetInspector(blocks)

    lockFrame:Show()
end

-- Dieselbe Karte fuer die Stufe (1.1.5.0) - ohne Zugriffsprofil daneben.
function WeintCodex.Navigation.ShowLevelLock(tabId)
    ClearContentPanel()
    WeintCodex.Navigation.ClearInspector()
    EnsureLockFrame()
    local need = WeintCodex.Navigation.GateLevel()
    lockFrame._title:SetText("Ab Stufe " .. need)
    lockFrame._reason:SetText("Endgame zeigt, was auf Stufe " .. need .. " ansteht: Einstimmungen, Ruf, Wochenquests und die Ausrüstung danach. "
        .. "Bis dahin führt dich die Übersicht durchs Leveln, und unter Dungeons stehen die zu deiner Stufe.")
    local lv = PlayerLevel()
    local rest = lv and need - lv
    lockFrame._hint:SetText(WeintCodex.ColorText("textDim", (rest and rest > 0)
        and ("Du bist Stufe " .. lv .. " – noch " .. rest .. (rest == 1 and " Stufe." or " Stufen."))
        or "Sobald du Stufe " .. need .. " erreichst, öffnet sich der Bereich."))
    WeintCodex.SetBreadcrumb(AREA_LABEL[tabId] or tabId, "Ab Stufe " .. need)
    lockFrame:Show()
end

--------------------------------------------------
-- Zu einem Bereich springen
--------------------------------------------------
-- Die Startseite selbst steht seit 6.11.0.0 in modules/home.lua.

-- Aktiviert einen Tab so, als haette der Nutzer direkt darauf geklickt
-- (Navigationsspalte und Unternavigation ziehen korrekt mit).
local function GoToTab(tabId)
    -- Ein Reiter ohne eigenen Eintrag: der Eintrag darueber wird markiert,
    -- der Reiter aufgeschlagen - auch wenn der Eintrag schon offen ist
    -- (ein Klick darauf taete dann nichts).
    local alias = SUBTABS[tabId]
    if alias then
        for _, b in ipairs(tabButtons) do SetTabActive(b, false) end
        local host = tabButtons[alias.tab]
        if host then SetTabActive(host, true) end
        activeTab = alias.tab
        WeintCodex.Navigation.SwitchTo(tabId)
        return
    end
    local btn = tabButtons[tabId]
    if btn then btn:Click() end
end

-- Auch von aussen: Slash-Befehle in core/main.lua sollen einen Bereich
-- so oeffnen, als haette jemand in der Spalte geklickt. Ueber SwitchTo
-- ginge das nicht - dabei bliebe die Spalte auf dem alten Eintrag
-- markiert, und der naechste Klick auf den neuen taete nichts (activeTab
-- stuende dann schon darauf, siehe ResetToHome).
WeintCodex.Navigation.GoToTab = GoToTab

function WeintCodex.ResetToHome()
    -- Die Uebersicht ist ein eigener Navigationspunkt. Ohne das Zuruecksetzen
    -- bliebe der zuletzt besuchte Eintrag markiert, waehrend rechts die
    -- Startseite steht - und ein Klick auf "Uebersicht" wuerde nichts tun,
    -- weil activeTab noch auf dem alten Eintrag stuende.
    for _, b in ipairs(tabButtons) do SetTabActive(b, false) end
    local home = tabButtons["uebersicht"]
    if home then SetTabActive(home, true) end
    activeTab = "uebersicht"

    WeintCodex.ShowHome()
end

-- 1.0.14.0: Oeffnen wie zuletzt verlassen. Im selben Spiel bleibt die Seite
-- einfach stehen (inklusive Auswahl darin); nach dem Einloggen geht es zur
-- zuletzt gewaehlten Rubrik, sonst zur Uebersicht.
local restored = false
function WeintCodex.OpenLast()
    if restored and activeTab then return end
    restored = true
    -- 1.1.0.3 (Spieler: "beim ersten Einloggen direkt bei der Uebersicht
    -- landen; danach, wo man zuletzt war"): das erste Oeffnen nach dem
    -- Einloggen zeigt die Uebersicht - dort steht, was als Naechstes dran
    -- ist. Im selben Spiel bleibt die Seite danach einfach stehen.
    WeintCodex.ResetToHome()
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("core/navigation.lua", function() return { tabFeature = tabFeature, tabButtons = tabButtons, sidebarGroups = sidebarGroups, pendingItemRows = pendingItemRows } end)
