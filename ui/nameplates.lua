--------------------------------------------------
-- WeintCodex :: Oberflaeche - Namensplaketten
--------------------------------------------------
-- Eigene Plaketten fuer Gegner - und seit 6.0.0.3 fuer Freunde (nur der
-- Name in Klassenfarbe, wahlweise mit Balken). In Instanzen sind
-- freundliche Plaketten fuer Addons gesperrt ("forbidden"); dort bleiben
-- die des Spiels. Das ist der eine Ort, an dem die Plakette je nach Ort
-- anders aussieht, und die Einstellungsseite sagt es.
--
-- Auren ueber gegnerischen Plaketten kommen aus ui/auras.lua (Auren-
-- Container des Spiels, wo es ihn gibt).
--
-- WIE. Die Plakette ist ein eigener Rahmen, der an der Blizzard-Plakette
-- haengt (SetParent: Abstandsskalierung und Sichtbarkeit erbt er so
-- mit). Der Blizzard-Inhalt wird unsichtbar gestellt und von seinen
-- Ereignissen getrennt - er bleibt aber, wo er ist: der Klick auf eine
-- Plakette waehlt im Client das Ziel ueber den Blizzard-Rahmen aus, und
-- den darf man nicht wegnehmen. Das Verfahren folgt der Vorlage
-- (EllesmereUI); der Code ist eigener.
--
-- WAS DER CLIENT VERSCHWEIGT. Ab 12.0 sind Lebenspunkte, Stufe und
-- manches mehr im Kampf "secret" (siehe ui/kit.lua). Balken und Texte
-- bekommen die Werte durchgereicht, verglichen wird nur, was nicht
-- geheim ist. Eine Stufe, die der Client nicht nennt, steht als "??" da -
-- nie als 0.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UINameplates = {}

local NP = WeintCodex.UINameplates
local K  = WeintCodex.UIKit
local CB = WeintCodex.UICastBar
local KEY = "nameplates"

--------------------------------------------------
-- Voreinstellungen (Zahlen nach EllesmereUI 9.2.6, Forever-Zweig)
--------------------------------------------------

-- Seit 6.1.0.0 (UI 2.0, docs/design/ui-2.0.md): 150 x 14, Tiefe ueber
-- einen weichen Schatten statt eines harten Rahmens, Grund im dunklen Ton
-- der Gegnerfarbe. Das Ziel bekommt Leuchten und Zielmarken, die Maus
-- hellt eine Plakette auf (wie Plater), und mit Ziel treten die anderen
-- auf 70 % zurueck.
local defaults = {
    -- 6.29.20.0 (Spielerin: "Modul aus, trotzdem Plaketten"): Ist dieses
    -- Modul aus, zeigt das Spiel seine eigenen Plaketten - das ist kein
    -- Rest von WeintCodex, sondern das Spiel. "hide" blendet auch die aus.
    offGamePlates = "show",
    width  = 150,
    height = 14,
    targetScale    = 110,      -- Prozent
    nonTargetAlpha = 70,       -- Prozent; 100 = nichts abblenden
    showBorder  = true,
    borderColor = K.ColorDefault("plateBorder"),
    bgColor     = K.ColorDefault("plateBg"),
    tintedBg    = true,        -- Grund im dunklen Ton der Balkenfarbe
    shadow      = true,        -- weicher Schatten unter dem Balken
    targetStyle = "glow",      -- glow | ring | both | none
    hover       = true,        -- Maus darueber hellt auf
    executeMark = false,       -- fester Strich bei executeAt % im Balken
    executeAt   = 20,
    -- Bewegung (6.8.1.0, Beta-Test: "es fehlt noch etwas Cooles, ein
    -- Wow-Effekt"; Entwurf "Namensplaketten 3.0", Variante B + C).
    damageTrail = true,        -- Schadensspur: was ein Treffer nahm, bleibt kurz hell stehen
    smoothBars  = true,        -- Leben gleitet (wenn der Client es kann)
    targetPulse = true,        -- Leuchten des Ziels atmet
    targetEdge  = true,        -- feine Kante in der Klassenfarbe am Ziel
    targetSheen = true,        -- Glanz laeuft alle paar Sekunden ueber den Balken des Ziels
    hitFlash    = true,        -- Treffer am Ziel blitzt kurz auf
    markMotion  = true,        -- Zielmarken atmen nach aussen
    -- 6.10.0.0 (Selbsteinschaetzung: "Ruhige Oberflaeche und Wow-Effekt
    -- beissen sich - fuenfzehn Gegner mit atmendem Ziel, Glanz, Marken und
    -- Blitzen ist viel Bewegung"): eine Stufe ueber den vier lauten
    -- Bewegungen. calm = alle vier aus (Standard), lively = alle an,
    -- custom = die Schalter einzeln. Schadensspur, weiche Balken und Kante
    -- bleiben eigene Schalter - sie sagen etwas und sind leise.
    motion      = "calm",      -- calm | lively | custom

    enemyInCombat = K.ColorDefault("enemyInCombat"),
    hostile       = K.ColorDefault("hostile"),
    darkenOOC     = true,      -- Vorlage: darkenEnemiesOOC = true
    neutral       = K.ColorDefault("neutral"),
    tapped        = K.ColorDefault("tapped"),
    boss          = K.ColorDefault("boss"),
    elite         = K.ColorDefault("elite"),
    eliteColoring = true,
    -- 6.6.2.2: Zaubernde eigens (ui/npccolors.lua) - wer unterbrochen
    -- werden will, soll auffallen.
    casterColoring = true,
    caster         = K.ColorDefault("caster"),
    focusColorEnabled  = true,  -- Vorlage: true
    focus              = K.ColorDefault("focus"),
    targetColorEnabled = false, -- Vorlage: false
    target             = K.ColorDefault("target"),
    classColorPlayers  = true,
    -- 6.10.3.3: ab Werk an (Beta-Test: "farblich erkennen"). Allein ohne
    -- Begleiter faerbt nichts (NP.Contested).
    threatColors = true,
    -- Eigene Bedrohung in Prozent an der Plakette (Beta-Test 6.3.2.5:
    -- "wie viel Threat ich gerade habe"). none | topleft | right. Rechts:
    -- oben links kollidiert mit langen Namen und den Symbolen des Spiels.
    threatText = "right",
    -- 6.9.0.8: Bedrohung als Leiste unter dem Leben und wer die Aggro hat.
    -- aggroName: problem (nur wenn sie nicht beim Tank liegt) | always | none.
    threatBar  = true,
    threatBarHeight = 3,
    aggroName  = "problem",
    tankAggro  = K.ColorDefault("tankAggro"),
    tankLosing = K.ColorDefault("tankLosing"),
    dpsAggro   = K.ColorDefault("dpsAggro"),
    dpsNear    = K.ColorDefault("dpsNear"),
    -- 6.10.3.4 (Beta-Test: "die Bedrohungsleiste in den Einstellungen
    -- einstellen - Farbe, Prozent etc."): was bis dahin fest war.
    threatLow  = K.ColorDefault("threatLow"),  -- Leiste: weit weg (grau)
    threatOk   = K.ColorDefault("threatOk"),   -- Leiste: geht noch (gruen, 6.27.1.0)
    threatOkAt = 50,       -- ab hier gruen statt grau (6.27.1.0)
    threatYellowAt = 75,   -- Leiste ab hier gelb (6.29.8.0)
    threatRedAt = 90,      -- Leiste ab hier rot (6.29.8.0)
    threatWarn = 80,       -- ab hier "kurz davor" (DD) bzw. "der Naechste ist nah" (Tank)
    threatSolo = false,    -- auch allein ohne Begleiter (dann immer 100 %)
    tankLead   = true,     -- als Tank den Naechsten zeigen statt der eigenen

    -- Textplaetze. Auf Forever steht links die Stufe (Vorlage:
    -- textSlotLeft = "level" nur auf Forever) - in einer Welt mit
    -- Stufenunterschieden ist sie die wichtigste Zahl auf der Plakette.
    textTop    = "name",
    textLeft   = "level",
    textRight  = "healthPercent",
    textCenter = "none",
    nameSize = 12,
    textSize = 10,
    levelColor = true,
    eliteMark  = true,
    comboPoints = true,   -- 6.33.6.0: Kombopunkte an der Plakette des Ziels (Schurke, Druide in Katzengestalt)
    -- 6.33.7.0: wie sie aussehen
    comboMode   = "steps",  -- single | steps (alle in der Farbe des Stands) | pips (jeder Punkt eigene Farbe)
    comboColor1 = K.ColorDefault("combo1"),
    comboColor2 = K.ColorDefault("combo2"),
    comboColor3 = K.ColorDefault("combo3"),
    comboColor4 = K.ColorDefault("combo4"),
    comboColor5 = K.ColorDefault("combo5"),
    comboColor  = K.ColorDefault("comboPoint"),
    comboHeight = 4,
    comboGap    = 2,
    comboSide   = "below",  -- below | above
    comboEmpty  = true,     -- leere Plaetze als dunkle Felder
    comboOffset = 3,
    eliteFrame = true,    -- 6.29.30.0: goldener Rahmen und Drache an Elite
    raidMarker = "topright",
    raidMarkerSize = 24,
    raidMarkColor = true,      -- markierte Gegner in der Farbe ihrer Markierung (6.76.0.0)

    castEnabled = true,
    castHeight  = 14,
    castIcon    = true,
    castTimer   = true,
    castTarget  = true,        -- auf wen der Zauber geht, rechts im Balken
    castShield  = true,
    castColor   = K.ColorDefault("cast"),
    castLocked  = K.ColorDefault("castLocked"),

    -- Auren ueber der Plakette (Vorlage: debuffSlot "top", Symbol 26,
    -- maxDebuffs 5). Von Haus aus nur die eigenen - auf einer Plakette,
    -- die zwanzig Spieler gleichzeitig bearbeiten, waeren alle Debuffs
    -- ein Muster, keine Auskunft.
    auraEnabled = true,
    -- Woher die Symbole kommen. "game": die Debuff-Symbole der Plakette des
    -- Spiels an ihrem Platz, der Rest der Spielplakette ausgeblendet (seit
    -- 6.3.0.1; vorher umgehaengt) - das Spiel pflegt sie selbst, auch mit
    -- geheimen Werten. "own": die eigenen Symbole
    -- (ui/auras.lua). Seit 6.3.0.0 ist "game" der Standard: mit den
    -- eigenen erschienen im Beta-Client in drei Fassungen keine Debuffs.
    auraSource = "game",
    -- 6.27.0.6 (Beta-Test: "Debuffs auf dem Ziel vergroessern - Gifte,
    -- Bluten"): groesser ab Werk, bis 250 % einstellbar.
    gameAuraScale = 140,
    auraOnlyMine = true,
    auraSize = 28,
    auraMax = 5,
    auraTimer = true,          -- Restzeit oben links am Symbol
    -- Ausrichtung der Debuffs ueber der Plakette (Beta-Test 6.3.1.8:
    -- "mittig, rechts, links - Stand jetzt nur links").
    auraAlign = "left",        -- left | center | right
    pvpMark = true,            -- 6.52.4.0: "PvP" unter Spielern mit PvP-Markierung
    -- 1.8.0.0: "reichen die DoTs?" rechts neben dem Balken (ui/timetodie.lua),
    -- seit 1.0.16.0 als Haken/Kreuz; die Sterbezeit (`ttd`) ist raus.
    ttdDots = false,
    ttdBar = true,             -- 1.1.53.0: Restschaden der eigenen DoTs am Lebensbalken
    ttdTargetOnly = true,

    -- Questfortschritt links vom Namen ("8/10"), wenn der Gegner zu einer
    -- deiner Quests gehoert - aus dem Tooltip des Spiels, nur draussen.
    questProgress = true,

    -- Freundliche Plaketten: nur der Name, in Klassenfarbe (Vorlage:
    -- friendlyNameOnly = true, classColorFriendly = true). In Instanzen
    -- gesperrt das Spiel sie fuer Addons - dort bleiben die des Spiels.
    friendlyEnabled = true,
    friendlyHealth = false,
    friendlyClassColor = true,
    friendlyNameSize = 12,
    friendlyTitle = true,   -- 1.0.5.34: Titel des NPCs unter dem Namen
    friendlyColor = K.ColorDefault("friendly"),
}

local S = {}   -- aufgeloeste Einstellungen, neu gelesen bei jeder Aenderung
-- Die vier lauten Bewegungen, die die Stufe (motion) schaltet.
NP.MOTION_KEYS = { "targetPulse", "targetSheen", "hitFlash", "markMotion" }
NP.layoutGen = 0
local function Resolve()
    NP.layoutGen = NP.layoutGen + 1
    for k in pairs(defaults) do S[k] = K.Get(KEY, k) end
    -- Die Stufe gilt, ohne die eigenen Schalter zu ueberschreiben: wer auf
    -- "Eigene" zurueckwechselt, findet seine Wahl wieder.
    if S.motion ~= "custom" then
        local on = (S.motion == "lively")
        for _, k in ipairs(NP.MOTION_KEYS) do S[k] = on end
    end
end
NP.Resolved = function(k) return S[k] end

-- UEBERNAHME (6.10.1.0, Selbsteinschaetzung: "wer sich eine Mischung
-- eingestellt hatte, verliert sie stillschweigend"). Bis 6.9 waren die vier
-- Bewegungen einzeln an; gespeichert ist nur, was vom Standard abweicht -
-- also nur ein `false`. Liegt ohne gespeicherte Stufe eine MISCHUNG vor
-- (manche aus, nicht alle), war das eine bewusste Wahl: sie wird "Eigene".
-- Alle vier aus ist "Ruhig" und bleibt es; nichts gespeichert hiess
-- "alles an" als Standard - dort gilt der neue Standard (Changelog 6.10).
-- Einmal je Konto (ui.migrated.npMotion): wer in 6.10 selbst von "Eigene"
-- auf "Ruhig" zurueckgeht, wird nicht wieder umgestellt.
function NP.MigrateMotion()
    local ui = K.Root()
    if not ui then return nil end
    ui.migrated = ui.migrated or {}
    if ui.migrated.npMotion then return nil end
    ui.migrated.npMotion = true
    local prof = K.Profile()
    local store = prof and prof.modules[KEY]
    if type(store) ~= "table" or type(store.motion) ~= "nil" then return nil end
    local off = 0
    for _, k in ipairs(NP.MOTION_KEYS) do
        if store[k] == false then off = off + 1 end
    end
    if off == 0 or off == #NP.MOTION_KEYS then return nil end
    K.Set(KEY, "motion", "custom")
    return "custom"
end

--------------------------------------------------
-- Blizzard-Inhalt unsichtbar stellen
--------------------------------------------------

local hidden = CreateFrame("Frame")
hidden:Hide()
local parked = {}    -- [Blizzard-Aurenrahmen] = urspruenglicher Elternrahmen
local dimmed = {}    -- [Teil der Blizzard-Plakette] = seine Deckkraft vorher
local partsOf = {}   -- [Blizzard-Plakette] = { Teile, die WeintCodex ausgeblendet hat }
local inPlace = {}   -- [Blizzard-Aurenrahmen] = true, solange seine Symbole gelten
local dimHooked = {} -- [Teil] = true: Haken gesetzt (nie ein Feld am Blizzard-Rahmen)

local function AurasOf(uf)
    local auras = uf.AurasFrame
    if type(auras) ~= "table" then auras = uf.BuffFrame end
    if type(auras) ~= "table" or (auras.IsProtected and auras:IsProtected()) then return nil end
    return auras
end

-- Die Symbole des Spiels bleiben, wo das Spiel sie hinsetzt. 6.3.0.0 hat
-- sie an die WeintCodex-Plakette umgehaengt und sich dafuer ihre Anker
-- gemerkt - im Beta-Client ist das Auslesen verboten ("Can't measure
-- restricted regions"), und umgehaengt zeichnete der Rahmen einen weissen
-- Balken ueber den Namen. Jetzt bleibt die Plakette des Spiels sichtbar,
-- und WeintCodex blendet alles an ihr aus AUSSER den Symbolen. Kein Anker
-- wird gelesen oder gesetzt, kein Elternrahmen gewechselt.
local guard = false
local function Dim(part)
    if dimmed[part] then return end
    local a = K.Plain(part.GetAlpha and part:GetAlpha())
    dimmed[part] = type(a) == "number" and a or 1
    if not dimHooked[part] and _G.hooksecurefunc then
        dimHooked[part] = true
        -- Setzt das Spiel die Deckkraft zurueck, gilt der neue Wert fuer
        -- spaeter, sichtbar bleibt der Teil trotzdem nicht.
        _G.hooksecurefunc(part, "SetAlpha", function(self, v)
            if guard or not dimmed[self] then return end
            local plain = K.Plain(v)
            if type(plain) == "number" then dimmed[self] = plain end
            guard = true
            self:SetAlpha(0)
            guard = false
        end)
    end
    guard = true
    part:SetAlpha(0)
    guard = false
end

local function Undim(uf)
    local list = partsOf[uf]
    if not list then return end
    partsOf[uf] = nil
    for _, part in ipairs(list) do
        local a = dimmed[part]
        dimmed[part] = nil
        if a then
            guard = true
            part:SetAlpha(a)
            guard = false
        end
    end
end

-- Alle Teile der Blizzard-Plakette ausser den Symbolen. nil, wenn der
-- Client die Frage nicht beantwortet - dann bleibt es beim Ausblenden
-- der ganzen Plakette.
local function OtherParts(uf, auras)
    local ok, list = pcall(function()
        local out = {}
        for _, ch in ipairs({ uf:GetChildren() }) do
            if ch ~= auras and type(ch) == "table" and ch.SetAlpha then out[#out + 1] = ch end
        end
        for _, rg in ipairs({ uf:GetRegions() }) do
            if type(rg) == "table" and rg.SetAlpha then out[#out + 1] = rg end
        end
        return out
    end)
    if ok then return list end
    return nil
end

-- Ausrichtung der Symbole des Spiels (6.3.1.9). Links laesst sie, wo
-- das Spiel sie hinsetzt - kein Anker wird angefasst. Mitte und rechts
-- setzen die Debuff-Liste (DebuffListFrame, im 11.x-Client eine
-- Layout-Liste, die sich ihrem Inhalt anpasst) mittig bzw. rechts ueber
-- die WeintCodex-Plakette (seit 6.3.2.0, siehe unten). Gelesen wird nichts (GetPoint ist verboten),
-- nur gesetzt, in pcall. Ob die Liste auf Forever so heisst und mit dem
-- Inhalt waechst, ist nicht gemessen - /wcui auren nennt das Ergebnis.
local movedList = setmetatable({}, { __mode = "k" })
NP.gameAlign = "noch nicht versucht"
-- 6.3.2.0: an UNSERE Plakette, nicht an den Aurenrahmen des Spiels. An
-- dessen Unterkante gesetzt standen die Symbole im Beta-Test UNTER der
-- Plakette - der Rahmen reicht offenbar bis unter sie, und seine Masse
-- lassen sich nicht lesen. Unsere Plakette kennen wir: die Symbole
-- stehen ueber ihr, ueber dem Namen, wenn er oben steht.
local function AlignGameAuras(auras, p)
    local align = S.auraAlign or "left"
    local list = auras.DebuffListFrame
    if type(list) ~= "table" or not list.SetPoint or (list.IsProtected and list:IsProtected()) then
        if align ~= "left" then NP.gameAlign = "die Debuff-Liste des Spiels heißt hier anders" end
        return
    end
    -- 1.0.7.44 (Meldung: "Name ueber der Plakette - die Debuffs sieht man
    -- nicht richtig"): links liess die Liste bisher am Platz des Spiels, und
    -- der liegt genau auf dem Namen. Steht oben ein Text, wird sie immer
    -- darueber gesetzt.
    if align == "left" and not movedList[list] and S.textTop == "none" then return end
    if type(p) ~= "table" then return end
    local pt = (align == "right" and "BOTTOMRIGHT") or (align == "center" and "BOTTOM") or "BOTTOMLEFT"
    local rel = (align == "right" and "TOPRIGHT") or (align == "center" and "TOP") or "TOPLEFT"
    -- Der Versatz gilt im Massstab der Liste (Groesse der Symbole des
    -- Spiels), gemeint ist er im Massstab der Plakette.
    local scale = (S.gameAuraScale or 100) / 100
    -- Zeilenhoehe einer Schrift ist gut 1,25 x ihre Groesse.
    local y = ((S.textTop ~= "none" and math.ceil(S.nameSize * 1.25) or 0) + 6) / scale
    -- 1.0.7.47 (Fehlerbericht: "SetPoint would result in anchor family
    -- connection"): nie an unsere Plakette - die wird wiederverwendet und
    -- haengt danach an einer anderen Plakette des Spiels, die Liste aber
    -- bliebe an ihr. Jede Plakette des Spiels ist eine eigene Ankerfamilie;
    -- also an die Plakette des Spiels selbst, auf der unsere mittig sitzt.
    local np = p.nameplate
    if type(np) ~= "table" then return end
    local w = K.Plain(p:GetWidth()) or 0
    local h = K.Plain(p:GetHeight()) or 0
    local ax = (align == "right" and w / 2) or (align == "center" and 0) or -w / 2
    local ok, err = pcall(function()
        list:ClearAllPoints()
        list:SetPoint(pt, np, "CENTER", ax / scale, (h / 2) / scale + y)
    end)
    movedList[list] = true
    NP.gameAlign = ok and ("gesetzt: " .. pt) or ("vom Spiel abgelehnt: " .. tostring(err))
end

-- 6.52.4.0 (Beta-Test: "Mob gestunnt - rechts an der Leiste nur ganz
-- leicht angezeigt", /wcui fenster: AurasFrame.CrowdControlListFrame).
-- Kontrollverlust (Betaeubung, Furcht ...) zeigt das Spiel in einer
-- eigenen kleinen Liste. Lesen darf WeintCodex sie im Kampf nicht - aber
-- setzen: gross und links neben die Plakette, wo der Blick hingeht.
NP.CC_SCALE = 1.8
NP.ccPlace = "noch nicht versucht"
function NP.PlaceCC(auras, p)
    local list = auras and auras.CrowdControlListFrame
    if type(list) ~= "table" or not list.SetPoint or type(p) ~= "table"
       or (list.IsProtected and list:IsProtected()) then return false end
    -- 6.54.1.0 (Fehlerbericht: "SetPoint would result in anchor family
    -- connection", auch im Code des Spiels): NIE an unsere Plakette - die
    -- kommt aus einem Vorrat und haengt danach an einer anderen Plakette
    -- des Spiels; deren Liste hing dann im Kreis. Verankert wird an der
    -- Plakette des Spiels selbst (ein Vorfahr der Liste, kein Kreis
    -- moeglich); unsere sitzt mittig auf ihr, der Abstand ist gerechnet.
    local host = p.nameplate
    if type(host) ~= "table" then return false end
    local scale = NP.CC_SCALE * (S.gameAuraScale or 100) / 100
    local x = -(S.width / 2 + (NP.ELITE_ICON or 16) + 6) / scale
    local ok, err = pcall(function()
        list:SetScale(NP.CC_SCALE)
        list:ClearAllPoints()
        list:SetPoint("RIGHT", host, "CENTER", x, 0)
        list:SetAlpha(1)
    end)
    NP.ccPlace = ok and "links neben der Plakette" or ("vom Spiel abgelehnt: " .. tostring(err))
    return ok
end

local function ShowGameAuras(uf, auras, p)
    local parts = OtherParts(uf, auras)
    if not parts then return false end
    Undim(uf)
    for _, part in ipairs(parts) do Dim(part) end
    partsOf[uf] = parts
    if parked[auras] then
        auras:SetParent(parked[auras])
        parked[auras] = nil
    end
    auras:SetScale((S.gameAuraScale or 100) / 100)
    auras:SetAlpha(1)
    auras:Show()
    AlignGameAuras(auras, p)
    NP.PlaceCC(auras, p)
    uf:SetAlpha(1)
    inPlace[auras] = true
    return true
end

local function Suppress(nameplate, unit, p)
    local uf = nameplate and nameplate.UnitFrame
    if type(uf) ~= "table" then return end
    if uf.IsForbidden and uf:IsForbidden() then return end
    local auras = AurasOf(uf)
    local useGame = auras and p and not p._friendly and S.auraEnabled and S.auraSource == "game"
        and ShowGameAuras(uf, auras, p)
    if not useGame then
        Undim(uf)
        uf:SetAlpha(0)
        if auras then
            -- Die Auren der Blizzard-Plakette sind Knoepfe mit Tooltip: bei
            -- Alpha 0 waeren sie eine unsichtbare Tooltipfalle ueber jeder
            -- Plakette. Sie ziehen in einen versteckten Rahmen um.
            inPlace[auras] = nil
            parked[auras] = parked[auras] or auras:GetParent()
            auras:SetParent(hidden)
        end
    end
    -- Die Blizzard-Plakette arbeitet sonst unsichtbar weiter, bei jedem
    -- Treffer. Der Client meldet sie beim naechsten Zuweisen einer
    -- Einheit (CompactUnitFrame_SetUnit) von selbst wieder an.
    uf:UnregisterAllEvents()
    -- Nur die Auren bleiben ihr - wenn ihre Symbole hier gebraucht werden.
    if useGame and unit then
        if not pcall(uf.RegisterUnitEvent, uf, "UNIT_AURA", unit) then pcall(uf.RegisterEvent, uf, "UNIT_AURA") end
    end
    local cast = uf.castBar
    if type(cast) ~= "table" then cast = uf.CastBar end
    if type(cast) == "table" and cast.UnregisterAllEvents then cast:UnregisterAllEvents() end
end

-- 6.30.14.0 (Spielerbericht mit Bild, Briefkasten unter 6.30.13.0): seit
-- 6.29.24.0 bekommen Objekte keine Plakette von WeintCodex - aber die des
-- Spiels blieb ganz stehen, mit ihrem leeren Lebensbalken: DAS war der
-- dunkle Kasten. Jetzt blendet WeintCodex an Objekt-Plaketten alles aus
-- ausser dem Interaktionssymbol des Spiels (SoftTargetFrame).
local objectPlates = {}
NP.SOFT_Y = 0          -- Abstand des Interaktionssymbols ueber dem unteren Rand
NP.objectPlates = objectPlates
local function IsSoftTarget(f, uf)
    if f == uf.SoftTargetFrame then return true end
    local n = f.GetName and f:GetName()
    if type(n) == "string" and n:find("SoftTarget", 1, true) then return true end
    local key = f.GetParentKey and f:GetParentKey()
    return type(key) == "string" and key:find("SoftTarget", 1, true) ~= nil
end
function NP.DimObject(nameplate, unit)
    local uf = nameplate and nameplate.UnitFrame
    if type(uf) ~= "table" or (uf.IsForbidden and uf:IsForbidden()) then return 0 end
    Undim(uf)
    local parts = {}
    local ok = pcall(function()
        for _, ch in ipairs({ uf:GetChildren() }) do
            if type(ch) == "table" and ch.SetAlpha and not IsSoftTarget(ch, uf) then parts[#parts + 1] = ch end
        end
        for _, rg in ipairs({ uf:GetRegions() }) do
            if type(rg) == "table" and rg.SetAlpha then parts[#parts + 1] = rg end
        end
    end)
    if not ok then return 0 end
    for _, part in ipairs(parts) do Dim(part) end
    partsOf[uf] = parts
    objectPlates[unit] = uf
    -- 6.30.15.0 (Beta-Test: "das Symbol ziemlich weit oben"): es sass am
    -- oberen Rand der unsichtbaren Plakette des Spiels. Jetzt an ihrem
    -- unteren Rand - dort, wo das Objekt steht. Nur gesetzt, nie gelesen.
    local soft = uf.SoftTargetFrame
    if type(soft) == "table" and soft.SetPoint and not (soft.IsProtected and soft:IsProtected()) then
        NP.softMoved = pcall(function()
            soft:ClearAllPoints()
            soft:SetPoint("BOTTOM", nameplate, "BOTTOM", 0, NP.SOFT_Y)
        end)
    end
    return #parts
end
function NP.UndimObject(unit)
    local uf = objectPlates[unit]
    if not uf then return end
    objectPlates[unit] = nil
    Undim(uf)
end

local function Restore(nameplate)
    local uf = nameplate and nameplate.UnitFrame
    if type(uf) ~= "table" then return end
    if uf.IsForbidden and uf:IsForbidden() then return end
    Undim(uf)
    local auras = AurasOf(uf)
    if auras then
        inPlace[auras] = nil
        if parked[auras] then
            auras:SetParent(parked[auras])
            parked[auras] = nil
        end
        auras:SetScale(1)
    end
    uf:SetAlpha(1)
end

-- Fuer /wcui auren: wie viele Symbole des Spiels haengen an der Plakette?
function NP.GameAuraInfo(unit)
    local p = NP.plates and NP.plates[unit]
    if not p or not p.nameplate or not p.nameplate.UnitFrame then return nil end
    local auras = AurasOf(p.nameplate.UnitFrame)
    if not auras then return "die Plakette des Spiels hat keinen Aurenrahmen" end
    local shown = 0
    local function Walk(f, depth)
        if depth > 4 or not f.GetChildren then return end
        for _, ch in ipairs({ f:GetChildren() }) do
            if not (ch.IsForbidden and ch:IsForbidden()) then
                local ok, vis = pcall(ch.IsVisible, ch)
                if ok and K.Bool(vis, false) and ch.GetObjectType and ch:GetObjectType() ~= "Frame" then shown = shown + 1 end
                Walk(ch, depth + 1)
            end
        end
    end
    pcall(Walk, auras, 1)
    return string.format("Symbole des Spiels: %s, %d sichtbare Knöpfe · Ausrichtung %s · Kontrollverlust %s · Markierung %s",
        inPlace[auras] and "sichtbar an ihrem Platz" or "ausgeblendet", shown, NP.gameAlign, NP.ccPlace, NP.raidInfo)
end

--------------------------------------------------
-- Aufbau einer Plakette
--------------------------------------------------

local pool, plates = {}, {}
-- [Plakette des Spiels] = Einheit, der unsere Plakette dort gehoert.
local byPlate = {}
NP.plates = plates

local SLOTS = { "top", "left", "right", "center" }

--------------------------------------------------
-- Bewegung (6.8.1.0): Schadensspur, weiche Balken, das Ziel lebt
--------------------------------------------------
-- Alles, was sich bewegt, ist eine Animation des Spiels (AnimationGroup)
-- oder ein Wert, den der Balken selbst gleiten laesst - kein Lua je Bild.
-- Einziger Takt: die Schadensspur wartet NP.TRAIL_DELAY s, dann ein
-- SetValue; der Takt laeuft nur, solange eine Spur wartet. Keine Closure,
-- keine Tabelle je Treffer.

NP.TRAIL_DELAY = 0.35      -- so lange bleibt, was ein Treffer nahm, hell stehen
NP.SHEEN_W     = 36        -- Breite des Glanzes in px
NP.SHEEN_RUN   = 0.9       -- s fuer einen Lauf ueber den Balken ...
NP.SHEEN_PAUSE = 3.6       -- ... dann so lange Ruhe
NP.MARK_SWAY   = 3         -- px, um die die Zielmarken nach aussen atmen
NP.MARK_BREATH = 0.8       -- s je Richtung
NP.PULSE_LOW   = 0.45      -- Leuchten des Ziels atmet zwischen 100 % und diesem Wert
NP.PULSE_HALF  = 1.2       -- s je Richtung

-- Eine Animation an `region` (ein Rahmen oder eine Textur). setup(a, ag)
-- stellt sie ein. nil, wenn der Client keine Animationen anbietet.
function NP.Anim(region, kind, setup, looping)
    if type(region) ~= "table" or type(region.CreateAnimationGroup) ~= "function" then return nil end
    local ok, ag = pcall(region.CreateAnimationGroup, region)
    if not ok or type(ag) ~= "table" or type(ag.CreateAnimation) ~= "function" then return nil end
    local a = ag:CreateAnimation(kind)
    if type(a) ~= "table" then return nil end
    pcall(setup, a, ag)
    if looping and ag.SetLooping then ag:SetLooping(looping) end
    return ag
end

local function Run(ag, on)
    if not ag then return end
    if on then ag:Play() else ag:Stop() end
end

-- Gleiten: neuere Clients lassen einen Balken selbst zum neuen Wert laufen
-- (SetValue mit Enum.StatusBarInterpolation) - auch mit geheimem Wert.
-- Ungemessen fuer Forever: fehlt es oder lehnt der Client ab, springt der
-- Balken wie bisher (NP.smoothBroken), die Spur wirkt trotzdem.
function NP.Interp()
    if NP.smoothBroken then return nil end
    local E = _G.Enum
    local I = E and E.StatusBarInterpolation
    return I and I.ExponentialEaseOut or nil
end

function NP.SetBar(bar, value, smooth)
    if smooth and S.smoothBars then
        local interp = NP.Interp()
        if interp then
            if pcall(bar.SetValue, bar, value, interp) then return end
            NP.smoothBroken = true
        end
    end
    bar:SetValue(value)
end

-- Schadensspur: der erste Treffer startet die Uhr, weitere schreiben nur
-- den neuesten Wert. So schmilzt die Spur auch in einem langen Kampf
-- immer wieder, statt zu warten, bis keiner mehr trifft.
NP.trailPending = {}
local pending = NP.trailPending
local trailDriver = CreateFrame("Frame")
local function Now() return K.Plain(_G.GetTime and _G.GetTime()) or 0 end
local TrailTick
TrailTick = K.Measured("Plaketten", function()
    local now = Now()
    for p in pairs(pending) do
        if now >= (p._trailAt or 0) then
            NP.SetBar(p.trail, p._trailVal, true)
            pending[p] = nil
        end
    end
    if _G.next(pending) == nil then trailDriver:SetScript("OnUpdate", nil) end
end)
NP.TrailTick = TrailTick

function NP.Trail(p, cur, snap)
    if snap or not S.damageTrail then
        pending[p] = nil
        p.trail:SetValue(cur)
        return
    end
    p._trailVal = cur
    if not pending[p] then
        p._trailAt = Now() + NP.TRAIL_DELAY
        pending[p] = true
        trailDriver:SetScript("OnUpdate", TrailTick)
    end
end

-- Ziel: Leuchten atmet, Glanz, Kante in der Klassenfarbe, Zielmarken.
-- Gesetzt nur, wenn sich etwas aendert (p._fx*).
function NP.Motion(p, isTarget, glow)
    isTarget = isTarget and true or false
    local pulse = isTarget and glow and S.targetPulse and true or false
    local sheen = isTarget and S.targetSheen and true or false
    local marks = isTarget and glow and S.markMotion and true or false
    local edge = isTarget and S.targetEdge and true or false
    if p._fxPulse ~= pulse then
        p._fxPulse = pulse
        for _, ag in pairs(p.pulseAnims) do Run(ag, pulse) end
    end
    if p._fxSheen ~= sheen then
        p._fxSheen = sheen
        p.sheen:SetShown(sheen)
        Run(p.sheenAnim, sheen)
    end
    if p._fxMarks ~= marks then
        p._fxMarks = marks
        for _, ag in pairs(p.markAnims) do Run(ag, marks) end
    end
    if p._fxEdge ~= edge then
        p._fxEdge = edge
        if edge then
            local c = K.Highlight()
            p.border:SetColor(c[1], c[2], c[3], 1)
            p.border:SetShown(true)
        else
            local bc = S.borderColor or defaults.borderColor
            p.border:SetColor(bc.r, bc.g, bc.b, 1)
            p.border:SetShown(S.showBorder and not p._friendly or (p._friendly and S.friendlyHealth and S.showBorder))
        end
    end
end

local function Build(parent)
    local p = CreateFrame("Frame", nil, parent or UIParent)
    p:SetSize(defaults.width, defaults.height)

    local health = K.NewBar(p)
    health:SetAllPoints(p)
    health:SetMinMaxValues(0, 1)
    health:SetValue(1)
    p.health = health

    -- Grund am Plakettenrahmen (seit 6.8.1.0), nicht am Balken: zwischen
    -- beiden liegt die Schadensspur, ein eigener Balken. Ganz oben in der
    -- untersten Ebene - ueber den Scheinen, unter Spur und Leben.
    local bg = p:CreateTexture(nil, "BACKGROUND", nil, 7)
    bg:SetAllPoints(health)
    p.bg = bg

    -- SCHADENSSPUR. Ein zweiter Balken hinter dem Leben, derselbe Wert -
    -- nur NP.TRAIL_DELAY s spaeter (und, wo der Client es kann, gleitend).
    -- Was ein Treffer nahm, steht so einen Moment hell da. Keine Rechnung,
    -- kein Vergleich: der Wert darf geheim sein, er wird nur weitergereicht.
    local trail = CreateFrame("StatusBar", nil, p)
    trail:SetStatusBarTexture(K.BarTexture())
    trail:SetAllPoints(health)
    trail:SetMinMaxValues(0, 1)
    trail:SetValue(1)
    local GCt = WeintCodex.GameColors.damageTrail
    trail:SetStatusBarColor(GCt[1], GCt[2], GCt[3], GCt[4])
    p.trail = trail
    local base = p:GetFrameLevel()
    trail:SetFrameLevel(base + 1)
    health:SetFrameLevel(base + 2)

    p.border = K.Border(health, 1, 0, 0, 0, 1, "BORDER")
    p.ring = K.Border(health, 2, 1, 1, 1, 1, "OVERLAY")
    p.ring:SetShown(false)

    -- Tiefe statt Rahmen. Alle Scheine haengen am Plakettenrahmen selbst
    -- (unter dem Balken, der ein Kindrahmen ist) und reichen ueber ihn
    -- hinaus. Ohne Neunteiler im Client bleiben sie aus (K.Glow).
    local GC = WeintCodex.GameColors
    -- Zielleuchten in der Farbe der Hervorhebung (6.6.2.4: Klassenfarbe),
    -- Staerke wie bisher.
    local hc = K.Highlight()
    p.shadow = K.Glow(health, { host = p, spread = 5, color = GC.shadow })
    p.glowWide = K.Glow(health, { host = p, wide = true, spread = 16, sublevel = -7,
        color = { hc[1], hc[2], hc[3], 0.35 }, shown = false })
    p.glow = K.Glow(health, { host = p, spread = 7, sublevel = -6,
        color = { hc[1], hc[2], hc[3], GC.targetGlow[4] }, shown = false })
    p.hoverGlow = K.Glow(health, { host = p, spread = 6, sublevel = -5, color = GC.hoverGlow, shown = false })

    -- Maus darueber: der Balken hellt auf. Additiv, damit jede Farbe
    -- heller wird statt weisslich.
    local hf = health:CreateTexture(nil, "OVERLAY", nil, 1)
    hf:SetAllPoints(health)
    hf:SetColorTexture(GC.hoverFill[1], GC.hoverFill[2], GC.hoverFill[3], GC.hoverFill[4])
    if hf.SetBlendMode then hf:SetBlendMode("ADD") end
    hf:Hide()
    p.hoverFill = hf

    -- Treffer am Ziel: kurzes Aufblitzen (additiv, Animation des Spiels -
    -- kein Lua je Bild).
    local fl = health:CreateTexture(nil, "OVERLAY", nil, 3)
    fl:SetAllPoints(health)
    fl:SetColorTexture(1, 1, 1, 1)
    if fl.SetBlendMode then fl:SetBlendMode("ADD") end
    fl:SetAlpha(0)
    p.flash = fl
    p.flashAnim = NP.Anim(fl, "Alpha", function(a)
        local c = GC.hitFlash
        a:SetFromAlpha(c[4]) a:SetToAlpha(0) a:SetDuration(0.25)
    end)

    -- Glanz: ein heller Streifen laeuft ueber den Balken des Ziels, dann
    -- Pause. Abgeschnitten an einem Rahmen (SetClipsChildren), der genau
    -- so gross ist wie der Balken; bewegt wird der Rahmen darin.
    local clip = CreateFrame("Frame", nil, health)
    clip:SetAllPoints(health)
    if clip.SetClipsChildren then pcall(clip.SetClipsChildren, clip, true) end
    local sheen = CreateFrame("Frame", nil, clip)
    sheen:SetSize(NP.SHEEN_W, 1)
    sheen:SetPoint("TOPRIGHT", clip, "TOPLEFT", 0, 0)
    sheen:SetPoint("BOTTOMRIGHT", clip, "BOTTOMLEFT", 0, 0)
    local sc = GC.plateSheen
    for i, half in ipairs({ "l", "r" }) do
        local t = sheen:CreateTexture(nil, "OVERLAY")
        t:SetColorTexture(1, 1, 1, 1)
        if t.SetBlendMode then t:SetBlendMode("ADD") end
        t:SetPoint("TOP", sheen, "TOP", 0, 0)
        t:SetPoint("BOTTOM", sheen, "BOTTOM", 0, 0)
        t:SetWidth(NP.SHEEN_W / 2)
        if i == 1 then t:SetPoint("LEFT", sheen, "LEFT", 0, 0) else t:SetPoint("RIGHT", sheen, "RIGHT", 0, 0) end
        if t.SetGradient and _G.CreateColor then
            local a0, a1 = (i == 1) and 0 or sc[4], (i == 1) and sc[4] or 0
            t:SetGradient("HORIZONTAL", _G.CreateColor(sc[1], sc[2], sc[3], a0), _G.CreateColor(sc[1], sc[2], sc[3], a1))
        else
            t:SetVertexColor(sc[1], sc[2], sc[3], sc[4] * 0.5)
        end
        sheen[half] = t
    end
    sheen:Hide()
    p.sheen = sheen
    p.sheenAnim = NP.Anim(sheen, "Translation", function(a, ag)
        a:SetDuration(NP.SHEEN_RUN)
        if a.SetSmoothing then a:SetSmoothing("IN_OUT") end
        a:SetOrder(1)
        -- Pause: eine Animation, die nichts tut, als Zeit zu brauchen.
        local wait = ag:CreateAnimation("Alpha")
        if type(wait) == "table" and wait.SetFromAlpha then
            wait:SetFromAlpha(1) wait:SetToAlpha(1) wait:SetDuration(NP.SHEEN_PAUSE) wait:SetOrder(2)
        end
        p.sheenMove = a
    end, "REPEAT")

    -- Hinrichtungsmarke: ein fester Strich im Balken. Keine Rechnung mit
    -- dem Leben (das kann geheim sein) - der Strich steht, der Balken
    -- laeuft an ihm vorbei.
    -- 6.77.2.0: auf eigenem Rahmen UEBER der Farbe der Markierung (die liegt
    -- eine Ebene ueber dem Balken), sonst verschwaende der Strich darunter.
    local exHost = CreateFrame("Frame", nil, health)
    exHost:SetAllPoints(health)
    exHost:SetFrameLevel(health:GetFrameLevel() + 2)
    local ex = exHost:CreateTexture(nil, "OVERLAY", nil, 2)
    local ec = GC.executeMark
    ex:SetColorTexture(ec[1], ec[2], ec[3], ec[4])
    ex:SetWidth(1)
    ex:Hide()
    p.exec = ex
    -- Bei hellen Markierungen (Stern, Mond, Totenkopf) wird der weisse Strich
    -- dunkel: ein Bild je Markierung (media/ui/exd1..8 - dunkel oder leer),
    -- ueber den Strich gelegt und an ihm abgeschnitten. Geht auch geheim.
    local exClip = CreateFrame("Frame", nil, exHost)
    exClip:SetAllPoints(ex)
    exClip:SetFrameLevel(exHost:GetFrameLevel() + 1)
    if exClip.SetClipsChildren then exClip:SetClipsChildren(true) end
    local exDark = K.NewText(exClip, 10)
    exDark:SetPoint("CENTER", exClip, "CENTER", 0, 0)
    exDark:Hide()
    p.execDark = exDark

    -- Texte liegen auf einem eigenen Rahmen ueber dem Balken, damit der
    -- Rand sie nicht ueberdeckt.
    local textHost = CreateFrame("Frame", nil, p)
    textHost:SetAllPoints(p)
    textHost:SetFrameLevel(health:GetFrameLevel() + 3)
    p.texts = {}
    for _, slot in ipairs(SLOTS) do
        local fs = K.NewText(textHost)
        fs:SetWordWrap(false)
        p.texts[slot] = fs
    end

    local raid = K.NewRaidIcon(textHost, defaults.raidMarkerSize)
    p.raid = raid
    -- Schein in der Farbe der Markierung hinter dem Symbol (6.76.0.0).
    local rg = textHost:CreateTexture(nil, "BACKGROUND")
    rg:SetTexture(K.MEDIA .. "halo")
    if rg.SetBlendMode then rg:SetBlendMode("ADD") end
    rg:SetPoint("CENTER", raid, "CENTER", 0, 0)
    rg:Hide()
    p.raidGlow = rg
    -- 6.76.4.0: Farbflaeche der Markierung ueber dem Balken - als Bild im
    -- Text, wie das Symbol selbst. So geht auch eine GEHEIME Markierung (im
    -- Kampf) hinein, ohne dass Lua sie lesen muss: der Client setzt die Zahl
    -- in den Pfad ein (media/ui/mark1..8, halb durchsichtig).
    -- 6.76.8.0 (Wunsch: "die roten Balken ersetzen mit den Farben der
    -- Marks"): das Bild ist deckend und liegt in einem Rahmen, der an der
    -- FUELLUNG des Balkens haengt und an ihr abschneidet - so faerbt es genau
    -- den gefuellten Teil, ohne dass Lua Leben oder Markierung lesen muss.
    local clip = CreateFrame("Frame", nil, health)
    clip:SetFrameLevel(health:GetFrameLevel() + 1)
    if clip.SetClipsChildren then clip:SetClipsChildren(true) end
    p.markClip = clip
    local tint = K.NewText(clip, 10)
    tint:SetPoint("CENTER", health, "CENTER", 0, 0)
    tint:Hide()
    p.markTint = tint

    -- Zielmarken: zwei gestaffelte Winkel links und rechts, die auf den
    -- Balken zeigen. Eine Datei, rechts gespiegelt.
    p.marks = {}
    p.markAnims = {}
    for i, side in ipairs({ "left", "right" }) do
        local m = textHost:CreateTexture(nil, "OVERLAY")
        m:SetTexture(K.MARK_TEXTURE)
        if side == "right" then m:SetTexCoord(1, 0, 0, 1) end
        local c = GC.targetMark
        m:SetVertexColor(c[1], c[2], c[3], c[4])
        m:Hide()
        p.marks[i] = m
        -- Atmen nach aussen (6.8.1.0): ein paar Pixel hin und zurueck.
        p.markAnims[i] = NP.Anim(m, "Translation", function(a)
            a:SetOffset(i == 1 and -NP.MARK_SWAY or NP.MARK_SWAY, 0)
            a:SetDuration(NP.MARK_BREATH)
            if a.SetSmoothing then a:SetSmoothing("IN_OUT") end
        end, "BOUNCE")
    end
    -- Leuchten des Ziels atmet (6.8.1.0).
    p.pulseAnims = {}
    for i, g in ipairs({ p.glow, p.glowWide }) do
        if g.tex then
            p.pulseAnims[i] = NP.Anim(g.tex, "Alpha", function(a)
                a:SetFromAlpha(1) a:SetToAlpha(NP.PULSE_LOW) a:SetDuration(NP.PULSE_HALF)
                if a.SetSmoothing then a:SetSmoothing("IN_OUT") end
            end, "BOUNCE")
        end
    end

    p.cast = CB.Create(p)
    p.auras = WeintCodex.UIAuras.Create(p, { filter = "HARMFUL|INCLUDE_NAME_PLATE_ONLY|PLAYER", max = defaults.auraMax,
        size = defaults.auraSize, spacing = 2, anchor = "BOTTOMLEFT", growth = "RIGHT",
        growthV = "UP", perRow = defaults.auraMax, timer = defaults.auraTimer })
    p.quest = K.NewText(textHost, 13)
    p.quest:SetJustifyH("RIGHT")
    p.quest:Hide()
    p.threat = K.NewText(textHost, 10)
    p.threat:Hide()
    -- Bedrohungsleiste (6.9.0.8, Beta-Test: "besser an den Plaketten
    -- anzeigen, nicht nur die Prozentzahl"): duenn unter dem Leben, voll =
    -- du ziehst die Aggro. Der Wert geht nur an SetValue (darf geheim sein).
    local tb = K.NewBar(p, true)
    tb:SetMinMaxValues(0, 100)
    tb:SetValue(0)
    local tbg = tb:CreateTexture(nil, "BACKGROUND")
    tbg:SetAllPoints(tb)
    local tgc = GC.threatBarBg
    tbg:SetColorTexture(tgc[1], tgc[2], tgc[3], tgc[4])
    -- 6.10.3.2: 1 px Schwarz wie das Leben - oben teilt sie sich die Linie
    -- mit dessen Rand, unten liegt sie in der Luecke zum Zauberbalken.
    -- Vorher stand die Leiste ohne Abschluss im Spiel.
    tb.edge = K.Border(tb, 1, 0, 0, 0, 1, "OVERLAY")
    tb:Hide()
    p.threatBar = tb
    -- Wer die Aggro hat ("Aggro: Tamsin"), unter der Plakette rechts.
    p.aggro = K.NewText(textHost, 10)
    p.aggro:SetJustifyH("RIGHT")
    p.aggro:SetWordWrap(false)
    p.aggro:Hide()
    -- Platz fuer Haken/Kreuz der DoTs (1.8.0.0, ui/timetodie.lua) - der
    -- Text bleibt leer und gibt nur den Anker.
    p.ttd = K.NewText(textHost, 10)
    p.ttd:SetPoint("LEFT", health, "RIGHT", 4, 0)
    p.ttd:SetJustifyH("LEFT")
    p.ttd:SetWordWrap(false)
    p.ttd:Hide()
    return p
end

-- INCLUDE_NAME_PLATE_ONLY: dieselbe Filtermarke wie Blizzards eigene
-- Plaketten - sonst fehlen Debuffs, die das Spiel nur fuer Plaketten
-- vorsieht. Reihenfolge fest (das Spiel vergleicht Filter als Text).
local function AuraFilter()
    return S.auraOnlyMine and "HARMFUL|INCLUDE_NAME_PLATE_ONLY|PLAYER" or "HARMFUL|INCLUDE_NAME_PLATE_ONLY"
end

-- Nur Name: kein Balken, kein Rand, der Name in der Mitte. Freundliche
-- Plaketten brauchen keine Lebenspunkte, um lesbar zu sein - und wer sie
-- will, schaltet den Balken zu.
local function LayoutFriendly(p)
    local bar = S.friendlyHealth
    p:SetSize(S.width, bar and S.height or 1)
    if bar then p.health:Show() else p.health:Hide() end
    p.border:SetShown(bar and S.showBorder)
    p.bg:SetShown(bar and true or false)
    p.trail:SetShown(bar and S.damageTrail and true or false)
    NP.Motion(p, false)
    p.ring:SetShown(false)
    p.shadow:SetShown(bar and S.shadow)
    p.glow:SetShown(false)
    p.glowWide:SetShown(false)
    p.hoverGlow:SetShown(false)
    p.hoverFill:Hide()
    p.exec:Hide()
    for _, m in ipairs(p.marks) do m:Hide() end
    for _, slot in ipairs(SLOTS) do p.texts[slot]:Hide() end
    local t = p.texts.top
    K.SetFont(t, S.friendlyNameSize)
    t:ClearAllPoints()
    if bar then t:SetPoint("BOTTOM", p, "TOP", 0, 3) else t:SetPoint("CENTER", p, "CENTER", 0, 0) end
    t:SetWidth(S.width + 40)
    t:SetJustifyH("CENTER")
    p.cast:Hide()
    p.auras:SetShown(false)
    p.quest:Hide()
    p.raid:ClearAllPoints()
    K.SetRaidIconSize(p.raid, S.raidMarkerSize)
    p.raid:SetPoint("BOTTOM", t, "TOP", 0, 2)
end

-- Wo die Markierung steht - fuer unser Symbol und fuer die Markierung
-- des Spiels, wenn der Index geheim ist (UpdateRaidIcon).
function NP.RaidAnchor(p)
    local pos = S.raidMarker
    if pos == "top" then return "BOTTOM", p.texts.top, "TOP", 0, 2 end
    if pos == "left" then return "RIGHT", p, "LEFT", -4, 0 end
    if pos == "right" then return "LEFT", p, "RIGHT", 4, 0 end
    return "BOTTOMLEFT", p, "TOPRIGHT", -(S.raidMarkerSize or 20) * 0.5, 2
end

local function Layout(p)
    if p._friendly then return LayoutFriendly(p) end
    p.health:Show()
    p.bg:Show()
    p.trail:SetShown(S.damageTrail and true or false)
    p:SetSize(S.width, S.height)
    -- Der Glanz laeuft ueber die ganze Breite und ein Stueck hinaus.
    if p.sheenMove and p.sheenMove.SetOffset then p.sheenMove:SetOffset(S.width + NP.SHEEN_W, 0) end

    local bgc = S.bgColor or defaults.bgColor
    p.bg:SetColorTexture(bgc.r, bgc.g, bgc.b, 1)
    p._bgR = nil
    p.shadow:SetShown(S.shadow)
    local ms = math.floor(S.height * 1.35 + 0.5)
    -- 6.30.55.1 (Spieler: "es ueberlappt sich wieder was"): der goldene
    -- Elite-Rahmen steht 3 px ueber den Balken hinaus - die Zielmarken
    -- ruecken um diesen Rand nach aussen, immer wenn der Rahmen
    -- eingeschaltet ist (sonst springen sie zwischen Elite und normal).
    local mx = 2 + (S.eliteFrame and NP.ELITE_EDGE or 0)
    for i, m in ipairs(p.marks) do
        m:SetSize(ms, ms)
        m:ClearAllPoints()
        if i == 1 then
            m:SetPoint("RIGHT", p.health, "LEFT", -mx, 0)
        else
            m:SetPoint("LEFT", p.health, "RIGHT", mx, 0)
        end
    end
    p._eliteX = nil
    p.exec:ClearAllPoints()
    p.exec:SetPoint("TOP", p.health, "TOPLEFT", S.width * S.executeAt / 100, 0)
    p.exec:SetPoint("BOTTOM", p.health, "BOTTOMLEFT", S.width * S.executeAt / 100, 0)
    p.exec:SetShown(S.executeMark)
    p.border:SetShown(S.showBorder)
    local bc = S.borderColor or defaults.borderColor
    p.border:SetColor(bc.r, bc.g, bc.b, 1)
    local rc = K.Highlight()
    p.ring:SetColor(rc[1], rc[2], rc[3], 1)
    -- Rand neu gesetzt: Kante und Bewegung beim naechsten UpdateTarget neu.
    p._fxEdge, p._fxPulse, p._fxSheen, p._fxMarks = nil, nil, nil, nil

    local t = p.texts
    for _, slot in ipairs(SLOTS) do
        local fs = t[slot]
        K.SetFont(fs, slot == "top" and S.nameSize or S.textSize)
        fs:ClearAllPoints()
    end
    t.top:SetPoint("BOTTOM", p, "TOP", 0, 3)
    t.top:SetWidth(S.width + 20)
    t.top:SetJustifyH("CENTER")
    -- Steht der Name im Balken, bekommt seine Seite den meisten Platz;
    -- die Zahl daneben braucht wenig.
    local function IsName(k) return k == "name" or k == "levelName" end
    local leftShare = IsName(S.textLeft) and 0.7 or (IsName(S.textRight) and 0.3 or 0.5)
    t.left:SetPoint("LEFT", p, "LEFT", 4, 0)
    t.left:SetWidth(S.width * leftShare - 6)
    t.left:SetJustifyH("LEFT")
    t.right:SetPoint("RIGHT", p, "RIGHT", -3, 0)
    t.right:SetWidth(S.width * (1 - leftShare) - 6)
    t.right:SetJustifyH("RIGHT")
    t.center:SetPoint("CENTER", p, "CENTER", 0, 0)
    -- Mit Texten links und rechts nur die Mitte, sonst ueberlappen sie.
    local sides = (S.textLeft ~= "none" and 1 or 0) + (S.textRight ~= "none" and 1 or 0)
    t.center:SetWidth(sides > 0 and S.width * 0.55 or S.width - 8)
    t.center:SetJustifyH("CENTER")

    local raid = p.raid
    raid:ClearAllPoints()
    K.SetRaidIconSize(raid, S.raidMarkerSize)
    raid:SetPoint(NP.RaidAnchor(p))

    -- Auren ueber dem Namen, linksbuendig.
    local align = S.auraAlign or "left"
    local anchor = align == "right" and "BOTTOMRIGHT" or "BOTTOMLEFT"
    p.auras:ApplyLayout({ filter = AuraFilter(), max = S.auraMax, size = S.auraSize,
        spacing = 2, anchor = anchor, growth = align == "right" and "LEFT" or "RIGHT", growthV = "UP",
        perRow = S.auraMax, timer = S.auraTimer })
    -- Questfortschritt links neben dem Balken (siehe unten).
    K.SetFont(p.threat, S.textSize)
    p.threat:ClearAllPoints()
    if S.threatText == "right" then
        -- Rechts neben dem Balken, hinter der Zielmarke.
        p.threat:SetPoint("LEFT", p, "RIGHT", math.floor(S.height * 1.35 + 0.5) + 4 + (S.eliteFrame and NP.ELITE_EDGE or 0), 0)
        p.threat:SetJustifyH("LEFT")
    else
        p.threat:SetPoint("BOTTOMLEFT", p, "TOPLEFT", 1, 2)
        p.threat:SetJustifyH("LEFT")
    end
    -- 1.10.21.0 (Beta-Test: "Sterbezeit liegt ueber den Pfeilen"): hinter
    -- der Zielmarke wie die Bedrohung, steht die daneben, dann dahinter.
    if p.ttd then
        K.SetFont(p.ttd, S.textSize)
        p.ttd:ClearAllPoints()
        if S.threatText == "right" then
            p.ttd:SetPoint("LEFT", p.threat, "RIGHT", 6, 0)
        else
            p.ttd:SetPoint("LEFT", p, "RIGHT", math.floor(S.height * 1.35 + 0.5) + 4 + (S.eliteFrame and NP.ELITE_EDGE or 0), 0)
        end
        local TD = WeintCodex.UITimeToDie
        if TD and TD.Size then TD.Size(p, math.max(10, S.textSize + 4)) end
    end
    -- 6.29.21.0 (Spielerbericht: "der Questfortschritt ueberschreibt die
    -- Beschriftung"): bis dahin unten rechts an der oberen linken Ecke - die
    -- Namenszeile ist aber 20 breiter als der Balken und mittig, ein langer
    -- Name lief unter die Zahl. Jetzt in Hoehe des Balkens links daneben
    -- (bzw. links neben der Zielmarke, wenn die links steht): ausserhalb
    -- jeder Textzeile der Plakette. Etwas kleiner als der Name.
    K.SetFont(p.quest, S.nameSize)
    p.quest:ClearAllPoints()
    -- 6.30.49.0 (Spielerin: "der Questfortschritt beisst sich mit den
    -- Pfeilen"): links neben dem Balken stehen beim Ziel die Zielmarken
    -- (Hoehe x 1,35, atmen NP.MARK_SWAY nach aussen). Ihr Platz bleibt immer
    -- frei - sonst springt die Zahl beim Anwaehlen.
    -- Nur, wenn es Zielmarken ueberhaupt gibt (Hervorhebung "glow"/"both").
    -- Links neben dem Balken also, von innen nach aussen: Zielmarke,
    -- Drache (Elite), Markierung, Questfortschritt. Jeder Platz bleibt frei.
    local qx = NP.EliteIconX() - 2
    if S.eliteFrame then qx = qx - NP.ELITE_ICON + 2 end
    if S.raidMarker == "left" then qx = qx - (S.raidMarkerSize or 20) - 4 end
    p.quest:SetPoint("RIGHT", p, "LEFT", qx, 0)
    local qc = WeintCodex.GameColors.questObjective
    p.quest:SetTextColor(qc[1], qc[2], qc[3], 1)
    p.auras:ClearAllPoints()
    local auraY = (S.textTop ~= "none" and math.ceil(S.nameSize * 1.25) or 0) + 8
    if align == "right" then
        p.auras:SetPoint("BOTTOMRIGHT", p, "TOPRIGHT", 0, auraY)
    elseif align == "center" then
        -- Der Block (Platz fuer alle Symbole) mittig; weniger Symbole als
        -- Plaetze beginnen links in ihm.
        p.auras:SetPoint("BOTTOM", p, "TOP", 0, auraY)
    else
        p.auras:SetPoint("BOTTOMLEFT", p, "TOPLEFT", 0, auraY)
    end
    p.auras:SetShown(S.auraEnabled and S.auraSource == "own")

    -- Bedrohungsleiste direkt unter dem Leben; der Zauberbalken rueckt um
    -- ihre Hoehe nach unten - immer, nicht nur wenn sie zu sehen ist: eine
    -- Plakette, deren Zauberbalken im Kampf springt, liest sich schlechter.
    local tbh = S.threatBar and (S.threatBarHeight or 3) or 0
    p.threatBar:ClearAllPoints()
    p.threatBar:SetPoint("TOPLEFT", p, "BOTTOMLEFT", 0, -1)
    p.threatBar:SetPoint("TOPRIGHT", p, "BOTTOMRIGHT", 0, -1)
    p.threatBar:SetHeight(math.max(1, tbh))
    if not S.threatBar then p.threatBar:Hide() end
    K.SetFont(p.aggro, S.textSize)
    p.aggro:SetWidth(S.width)
    p._aggroAt = nil
    local cast = p.cast
    cast:ClearAllPoints()
    -- 6.33.7.1: Platz fuer die Kombopunkte darunter (nur wo es sie gibt).
    local cy = -2 - (tbh > 0 and tbh + 1 or 0) - NP.ComboSpace(p)
    cast:SetPoint("TOPLEFT", p, "BOTTOMLEFT", 0, cy)
    cast:SetPoint("TOPRIGHT", p, "BOTTOMRIGHT", 0, cy)
    cast:ApplyStyle({
        height = S.castHeight, icon = S.castIcon, timer = S.castTimer,
        shield = S.castShield, cast = S.castColor, locked = S.castLocked,
        bg = S.bgColor, border = S.showBorder, target = S.castTarget,
    })
end

--------------------------------------------------
-- Inhalte
--------------------------------------------------

local function IsUnit(unit, other)
    return K.Bool(_G.UnitIsUnit and _G.UnitIsUnit(unit, other), false)
end

local function LevelText(unit)
    -- Kein `a and b or c`: das `or` prueft b auf Wahrheit, und b kann
    -- geheim sein.
    local lvl
    if _G.UnitEffectiveLevel then
        lvl = _G.UnitEffectiveLevel(unit)
    elseif _G.UnitLevel then
        lvl = _G.UnitLevel(unit)
    end
    local plain = K.Plain(lvl)
    local cls = K.Plain(_G.UnitClassification and _G.UnitClassification(unit))
    if type(plain) ~= "number" or plain < 0 then
        -- Boss (-1) oder vom Client verschwiegen: beides "??", wie im
        -- Spiel selbst. Eine 0 waere eine Behauptung.
        return "??", 1, 0.2, 0.2
    end
    local text = tostring(plain)
    if S.eliteMark and (cls == "elite" or cls == "rareelite" or cls == "worldboss") then
        text = text .. "+"
    end
    local r, g, b = 1, 0.82, 0
    if S.levelColor then
        local c = K.DifficultyColor(plain)
        if c then r, g, b = c[1], c[2], c[3] end
    end
    return text, r, g, b
end

-- Lebenspunkte als Text. Mit UnitHealthPercent (12.0+) rechnet der
-- Client den Anteil selbst - auch wenn er ihn Lua gegenueber geheim
-- haelt, nimmt ihn string.format entgegen.
local function HealthTexts(unit)
    local cur = _G.UnitHealth and _G.UnitHealth(unit)
    local max = _G.UnitHealthMax and _G.UnitHealthMax(unit)
    local pct
    if _G.UnitHealthPercent and _G.CurveConstants and _G.CurveConstants.ScaleTo100 then
        local ok, v = pcall(_G.UnitHealthPercent, unit, true, _G.CurveConstants.ScaleTo100)
        if ok then pct = v end
    end
    if type(pct) == "nil" then
        local c, m = K.Plain(cur), K.Plain(max)
        if type(c) == "number" and type(m) == "number" and m > 0 then
            pct = c / m * 100
        end
    end
    -- `type()` statt `~= nil`: ein Vergleich mit einem geheimen Wert ist
    -- im 12.x-Client ein Fehler, `type` nicht.
    local pctText = (type(pct) ~= "nil") and string.format("%d%%", pct) or ""
    local numText = ""
    if type(cur) ~= "nil" then
        if _G.AbbreviateNumbers then
            numText = _G.AbbreviateNumbers(cur)
        elseif type(K.Plain(cur)) == "number" then
            numText = WeintCodex.FormatAmount and WeintCodex.FormatAmount(cur) or tostring(cur)
        end
    end
    return pctText, numText
end

local TEXT_KEYS = { top = "textTop", left = "textLeft", right = "textRight", center = "textCenter" }
-- 6.29.30.0 (Beta-Test: "man erkennt echt schlecht, dass da ein hoher
-- Elite mitten drin steht"): die Farbe allein reichte nicht - im Kampf
-- ueberdeckt sie die Bedrohung, und das "+" ist klein. Jetzt ein goldener
-- Rahmen um den Balken und der Drache des Spiels links daneben; rot fuer
-- Bosse und "??". Bleibt in jeder Lage, unabhaengig von der Balkenfarbe.
NP.ELITE_ATLAS = "nameplates-icon-elite-gold"
NP.BOSS_ATLAS = "nameplates-icon-elite-silver"
NP.ELITE_EDGE = 3
NP.ELITE_ICON = 22
-- Rechte Kante des Drachen relativ zur linken Balkenkante: links der
-- Zielmarke samt Atmen, wenn es Zielmarken gibt (bis 6.30.55.1 stand er auf
-- der Marke), sonst direkt am Rahmen.
function NP.EliteIconX()
    local x = -(S.eliteFrame and NP.ELITE_EDGE or 0) - 2
    if S.targetStyle == "glow" or S.targetStyle == "both" then
        x = x - math.floor(S.height * 1.35 + 0.5) - NP.MARK_SWAY - 2
    end
    return x
end
-- 1.0.5.40 (Feedback: „Bosse orange – bei den neuen Inis noch nicht“):
-- Boss ist, was der Client so nennt (Stufe „??“, worldboss) ODER dessen
-- NPC-Nummer im Bestand der Dungeonbosse steht (data/boss_npcs.lua,
-- data/boss_npcs_forever.lua) ODER (1.0.5.41) dessen Name in einer
-- Instanz einem bekannten Boss gleicht.
local BOSS_UNITS = { "boss1", "boss2", "boss3", "boss4", "boss5" }
function NP.IsBossNpc(unit)
    -- 1.1.1.0: in Instanzen sind GUID und Name oft geheim. Was dann noch
    -- geht: der Client nennt ihn selbst Boss (UnitIsBossMob, wo es die
    -- Abfrage gibt - auf Forever ungemessen), oder er steht im Bossrahmen.
    if _G.UnitIsBossMob then
        local ok, v = pcall(_G.UnitIsBossMob, unit)
        if ok and K.Plain(v) == true then return true end
    end
    if _G.UnitIsUnit and type(unit) == "string" and unit:match("^nameplate") then
        for _, b in ipairs(BOSS_UNITS) do
            local ok, v = pcall(_G.UnitIsUnit, unit, b)
            if ok and K.Plain(v) == true then return true end
        end
    end
    local NC = WeintCodex.UINpcColors
    local guid = _G.UnitGUID and _G.UnitGUID(unit)
    local id = NC and NC.NpcID and NC.NpcID(guid)
    if type(id) ~= "number" then return false end
    -- 1.1.1.0: eine Stelle fuer alle (modules/bossid.lua) - Clientnummern,
    -- Beute, Teile eines Kampfes, neue Dungeons.
    local BID = WeintCodex.BossID
    if BID and BID.Npc(id) then return true end
    local a, b = WeintCodex.BossNpcs, WeintCodex.ForeverBossNpcs
    local c = WeintCodex.BossNpcParts   -- 1.0.8.0: weitere Gegner eines Kampfes
    if (a and a[id]) or (b and b[id]) or (c and c[id]) then return true end
    return NP.IsBossName(unit)
end

-- Namensabgleich (1.0.5.41, Wunsch: „neben ?? und Weltboss ein
-- Namensabgleich“): Namen aller Bosse aus dem Bestand - Dungeonseite
-- (auch Zweitnamen), Kompendium deutsch/englisch, neue Dungeons. Nur in
-- Instanzen: draußen tragen Allerweltsnamen („Plunder“, „Gill“) sonst die
-- Bossfarbe.
local bossNames
function NP.BossNames()
    if bossNames then return bossNames end
    bossNames = {}
    local function add(n) if type(n) == "string" and n ~= "" then bossNames[n:lower()] = true end end
    for _, d in ipairs(_G.WeintCodex_Dungeons or {}) do
        for _, bo in ipairs(type(d.bosses) == "table" and d.bosses or {}) do add(bo.name) add(bo.nameAlt) end
    end
    for _, v in pairs(WeintCodex.BossNpcs or {}) do add(v[3]) add(v[4]) end
    for _, v in pairs(WeintCodex.ForeverBossNpcs or {}) do add(v[2]) end
    return bossNames
end

function NP.IsBossName(unit)
    local ok, inside = pcall(_G.IsInInstance or function() return false end)
    if not ok or not K.Bool(inside, false) then return false end
    local n = K.Plain(_G.UnitName and _G.UnitName(unit))
    if type(n) ~= "string" or n == "" then
        return false
    end
    -- 1.1.1.0: auch deutsche Clientnamen und nur Bosse DIESER Instanz.
    local BID = WeintCodex.BossID
    if BID then return BID.FromName(n) and true or false end
    return NP.BossNames()[n:lower()] and true or false
end

function NP.EliteKind(unit)
    local cls = K.Plain(_G.UnitClassification and _G.UnitClassification(unit))
    local lvl = K.Plain(_G.UnitLevel and _G.UnitLevel(unit))
    if cls == "worldboss" or lvl == -1 or NP.IsBossNpc(unit) then return "boss" end
    if cls == "elite" or cls == "rareelite" then return "elite" end
    return nil
end
function NP.EliteFrame(p, unit)
    local kind = (S.eliteFrame and not p._friendly) and NP.EliteKind(unit) or nil
    if not kind then
        if type(p.eliteBox) == "table" then p.eliteBox:Hide() end
        return nil
    end
    local box = p.eliteBox
    if type(box) ~= "table" then
        local e = NP.ELITE_EDGE
        box = CreateFrame("Frame", nil, p.health)
        box:SetPoint("TOPLEFT", p.health, "TOPLEFT", -e, e)
        box:SetPoint("BOTTOMRIGHT", p.health, "BOTTOMRIGHT", e, -e)
        box.edge = K.Border(box, 2, 1, 1, 1, 1, "OVERLAY")
        box.icon = box:CreateTexture(nil, "OVERLAY")
        box.icon:SetSize(NP.ELITE_ICON, NP.ELITE_ICON)
        p.eliteBox = box
    end
    if p._eliteX ~= NP.EliteIconX() then
        p._eliteX = NP.EliteIconX()
        box.icon:ClearAllPoints()
        box.icon:SetPoint("RIGHT", p.health, "LEFT", p._eliteX, 0)
    end
    local c = kind == "boss" and WeintCodex.Colors.red or WeintCodex.Colors.gold
    box.edge:SetColor(c[1], c[2], c[3], 1)
    local ok = box.icon.SetAtlas and pcall(box.icon.SetAtlas, box.icon, kind == "boss" and NP.BOSS_ATLAS or NP.ELITE_ATLAS)
    box.icon:SetShown(ok and true or false)
    box:Show()
    return kind
end

-- 6.52.4.0 (Beta-Test: "PvP-Flagging muss auch mit rein, das kann man
-- noch nicht erkennen"): Spieler mit PvP-Markierung tragen links neben
-- dem Balken ein rotes "PvP". Nur Spieler - feindliche NPCs sind immer
-- markiert, da saehe man es ueberall. Gefragt wird der Client
-- (UnitIsPVP); ein geheimer oder fehlender Wert zeigt nichts.
function NP.PvPMark(p, unit)
    local on = S.pvpMark ~= false and _G.UnitIsPVP
        and K.Bool(_G.UnitIsPlayer and _G.UnitIsPlayer(unit), false)
        and K.Bool(_G.UnitIsPVP(unit), false)
    if not on then
        if type(p.pvp) == "table" then p.pvp:Hide() end
        return false
    end
    if type(p.pvp) ~= "table" then
        local bar = p.health or p
        p.pvp = K.NewText(bar, 10, "OVERLAY")
        p.pvp:SetFont(WeintCodex.Fonts.sansSemi, 10, "OUTLINE")
        local c = WeintCodex.Colors.red
        p.pvp:SetTextColor(c[1], c[2], c[3], 1)
        p.pvp:SetText("PvP")
        p.pvp:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -2)
    end
    p.pvp:Show()
    return true
end

-- Titel eines freundlichen NPCs („<Kräuterkundelehrerin>“) unter dem
-- Namen - die Plakette ersetzt den Namen des Spiels samt Titel (1.0.5.34).
-- Gelesen aus Zeile 2 der Tooltipdaten, einmal je NPC gemerkt.
NP.titleCache = {}
-- Eigene Tabelle statt Feld an der Plakette (Felder der Plakette gehören dem Rahmen).
NP.titleText = setmetatable({}, { __mode = "k" })
function NP.NpcTitle(unit)
    if K.Bool(_G.UnitIsPlayer and _G.UnitIsPlayer(unit), true) then return nil end
    local guid = _G.UnitGUID and K.Plain(_G.UnitGUID(unit))
    local npc = type(guid) == "string" and guid:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)")
    if npc and NP.titleCache[npc] ~= nil then return NP.titleCache[npc] or nil end
    local TI = _G.C_TooltipInfo
    if not (TI and TI.GetUnit) then return nil end
    local ok, info = pcall(TI.GetUnit, unit)
    if not (ok and type(info) == "table" and type(info.lines) == "table") then return nil end
    local line = info.lines[2]
    local text = line and K.Plain(line.leftText)
    local title = false
    if type(text) == "string" and text ~= "" and not text:find("%d")
        and not text:find("^Stufe") and not text:find("^Level") then
        title = text
    end
    if npc then NP.titleCache[npc] = title end
    return title or nil
end

function NP.FriendlyTitle(p, unit, r, g, b)
    local title = S.friendlyTitle ~= false and NP.NpcTitle(unit)
    if not title then
        if NP.titleText[p] then NP.titleText[p]:Hide() end
        return
    end
    if not NP.titleText[p] then
        NP.titleText[p] = K.NewText(p, math.max(8, (S.friendlyNameSize or 12) - 2))
        NP.titleText[p]:SetJustifyH("CENTER")
    end
    local st = NP.titleText[p]
    K.SetFont(st, math.max(8, (S.friendlyNameSize or 12) - 2))
    st:ClearAllPoints()
    st:SetPoint("TOP", p.texts.top, "BOTTOM", 0, -1)
    st:SetText("<" .. title .. ">")
    st:SetTextColor(r, g, b, 0.85)
    st:Show()
end

local function FillTexts(p, onlyHealth)
    local unit = p.unit
    if not unit then return end
    if not onlyHealth then NP.EliteFrame(p, unit) NP.PvPMark(p, unit) end
    if p._friendly then
        if onlyHealth then return end
        local t = p.texts.top
        t:SetText(_G.UnitName and (_G.UnitName(unit)))
        local r, g, b = 1, 1, 1
        local c = S.friendlyColor
        if c then r, g, b = c.r, c.g, c.b end
        if S.friendlyClassColor and K.Bool(_G.UnitIsPlayer and _G.UnitIsPlayer(unit), false) then
            local _, class = _G.UnitClass(unit)
            class = K.Plain(class)
            local cc = class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[class]
            if cc then r, g, b = cc.r, cc.g, cc.b end
        end
        t:SetTextColor(r, g, b, 1)
        t:Show()
        NP.FriendlyTitle(p, unit, r, g, b)
        return
    end
    if NP.titleText[p] then NP.titleText[p]:Hide() end
    local pctText, numText
    -- Ohne neue Tabelle: FillTexts laeuft bei jedem UNIT_HEALTH (6.14.0.2,
    -- /wcui speicher: Plaketten 11 KB/s).
    for slot, key in pairs(TEXT_KEYS) do
        local kind = S[key]
        local fs = p.texts[slot]
        if kind == "none" then
            fs:Hide()
        elseif kind == "healthPercent" or kind == "healthNumber" or kind == "healthBoth" then
            if not pctText then pctText, numText = HealthTexts(unit) end
            if kind == "healthPercent" then
                fs:SetText(pctText)
            elseif kind == "healthNumber" then
                fs:SetText(numText)
            else
                -- SetFormattedText statt `..`: beide Teile koennen geheim
                -- sein, und formatieren darf der Client sie.
                fs:SetFormattedText("%s  %s", numText, pctText)
            end
            fs:SetTextColor(1, 1, 1, 1)
            fs:Show()
        elseif not onlyHealth then
            if kind == "name" then
                -- Kein `or ""`: ein Wahrheitstest auf einem geheimen Namen
                -- (Schlachtfelder) waere ein Fehler, SetText(nil) nicht.
                fs:SetText(_G.UnitName and (_G.UnitName(unit)))
                -- Ruhiger Ton; hell nur Ziel und Maus (UpdateTarget).
                local c = p._hl and WeintCodex.Colors.textBright or WeintCodex.GameColors.plateName
                fs:SetTextColor(c[1], c[2], c[3], 1)
            elseif kind == "level" then
                local text, r, g, b = LevelText(unit)
                fs:SetText(text)
                fs:SetTextColor(r, g, b, 1)
            elseif kind == "levelName" then
                -- Stufe in ihrer Farbe vor dem Namen, beides in einer
                -- Zeile. SetFormattedText: der Name kann geheim sein.
                local text, r, g, b = LevelText(unit)
                local hex = string.format("%02x%02x%02x", math.floor(r * 255 + 0.5),
                    math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
                fs:SetFormattedText("|cff" .. hex .. "%s|r  %s", text or "", _G.UnitName and (_G.UnitName(unit)))
                local c = p._hl and WeintCodex.Colors.textBright or WeintCodex.GameColors.plateName
                fs:SetTextColor(c[1], c[2], c[3], 1)
            end
            fs:Show()
        end
    end
end

-- `hit`: ein Ereignis UNIT_HEALTH (Aufblitzen am Ziel); `snap`: neue
-- Einheit an der Plakette - Spur sofort, ohne Verzoegerung.
local function UpdateHealth(p, hit, snap)
    local unit = p.unit
    if not unit then return end
    local max = _G.UnitHealthMax and _G.UnitHealthMax(unit)
    if type(max) ~= "nil" then
        p.health:SetMinMaxValues(0, max)
        p.trail:SetMinMaxValues(0, max)
    end
    local cur = _G.UnitHealth and _G.UnitHealth(unit)
    if type(cur) ~= "nil" then
        NP.SetBar(p.health, cur, not snap)
        NP.Trail(p, cur, snap)
    end
    -- Ob das Leben sank oder stieg, darf Lua nicht fragen (geheim): auch
    -- eine Heilung blitzt. Bei Gegnern selten, deshalb abschaltbar.
    if hit and p._isTarget == true and S.hitFlash and p.flashAnim then
        p.flashAnim:Stop()
        p.flashAnim:Play()
    end
    FillTexts(p, true)
    local TD = WeintCodex.UITimeToDie
    if TD then TD.Update(p, S) end
end

-- Die Farbe des Balkens, in Rangfolge. Jede Frage, die der Client geheim
-- beantwortet, zaehlt als "nein" - die Plakette faellt dann auf die
-- naechste Stufe zurueck, statt mit einem Fehler stehen zu bleiben.
local function C3(c) return c.r, c.g, c.b end
local function BarColor(p)
    local unit = p.unit

    if p._friendly then
        if S.friendlyClassColor and K.Bool(_G.UnitIsPlayer and _G.UnitIsPlayer(unit), false) then
            local _, class = _G.UnitClass(unit)
            class = K.Plain(class)
            local cc = class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[class]
            if cc then return cc.r, cc.g, cc.b end
        end
        return C3(S.friendlyColor)
    end

    if K.Bool(_G.UnitIsTapDenied and _G.UnitIsTapDenied(unit), false) then
        return C3(S.tapped)
    end
    -- 6.76.0.0 (Wunsch: "markierte Mobs besser sehen, in der Farbe der
    -- Markierung"): vor Ziel- und Fokusfarbe - das Ziel erkennt man am Leuchten.
    if S.raidMarkColor and S.raidMarker ~= "none" then
        local c = NP.MarkColor(NP.MarkIndex(unit))
        if c then return c[1], c[2], c[3] end
    end
    if S.targetColorEnabled and IsUnit(unit, "target") then return C3(S.target) end
    if S.focusColorEnabled and IsUnit(unit, "focus") then return C3(S.focus) end

    -- Eigene Farbe fuer genau diesen NPC (6.6.2.2) - vor allem anderen,
    -- was der Spieler nicht ausdruecklich gewaehlt hat.
    local NC = WeintCodex.UINpcColors
    if NC then
        local r, g, b = NC.RuleColor(p)
        if r then return r, g, b end
    end

    if S.classColorPlayers and K.Bool(_G.UnitIsPlayer and _G.UnitIsPlayer(unit), false) then
        local _, class = _G.UnitClass(unit)
        class = K.Plain(class)
        local cc = class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[class]
        if cc then return cc.r, cc.g, cc.b end
    end

    local inCombat = K.Bool(_G.UnitAffectingCombat and _G.UnitAffectingCombat(unit), true)

    -- Die Lage aus UpdateThreatText (NP.ThreatTint) - dieselbe Farbe wie
    -- Leiste und Prozentzahl, und wie dort nicht allein ohne Begleiter.
    local tint = p._threatTint
    if S.threatColors and inCombat and tint then return C3(tint) end

    local reaction = K.Plain(_G.UnitReaction and _G.UnitReaction(unit, "player"))
    if reaction == 4 then return C3(S.neutral) end

    local cls = K.Plain(_G.UnitClassification and _G.UnitClassification(unit))
    local lvl = K.Plain(_G.UnitLevel and _G.UnitLevel(unit))
    -- Nummer je Plakette einmal nachsehen (Farbe läuft bei jedem Treffer).
    if p._bossUnit ~= p.unit then p._bossUnit, p._bossNpc = p.unit, NP.IsBossNpc(unit) end
    if cls == "worldboss" or lvl == -1 or p._bossNpc then return C3(S.boss) end
    -- Zaubernde vor Elite: "muss unterbrochen werden" ist die dringendere
    -- Auskunft.
    if S.casterColoring and p._caster then return C3(S.caster) end
    if S.eliteColoring and (cls == "elite" or cls == "rareelite") then return C3(S.elite) end

    if inCombat or not S.darkenOOC then return C3(S.enemyInCombat) end
    return C3(S.hostile)
end

-- Der Grund unter dem fehlenden Leben: ein dunkler Ton der Balkenfarbe
-- statt Schwarz. So bleibt auch eine fast leere Plakette als "Feind" oder
-- "Neutral" lesbar.
local TINT = 0.22
local function PaintBg(p, r, g, b)
    local bgc = S.bgColor or defaults.bgColor
    local br, bgg, bb = bgc.r, bgc.g, bgc.b
    if S.tintedBg then
        br, bgg, bb = br * (1 - TINT) + r * TINT, bgg * (1 - TINT) + g * TINT, bb * (1 - TINT) + b * TINT
    end
    if p._bgR == br and p._bgG == bgg and p._bgB == bb then return end
    p._bgR, p._bgG, p._bgB = br, bgg, bb
    p.bg:SetColorTexture(br, bgg, bb, 1)
end

local function UpdateColor(p)
    if not p.unit then return end
    local r, g, b = BarColor(p)
    p.health._wcMarkSecret = nil
    K.PaintBar(p.health, r, g, b)
    if not p._friendly then PaintBg(p, r, g, b) end
    -- 6.76.1.0 (Beta-Test mit Bild: im Kampf keine Farbe - die Markierung
    -- ist dort geheim): eine Stufenkurve des Spiels macht aus der geheimen
    -- Zahl eine (geheime) Farbe, die direkt an Balken und Schein geht.
    if S.raidMarkColor and S.raidMarker ~= "none" and not p._friendly then NP.PaintMarkSecret(p) end
end

local anyTarget = false
local hovered            -- die Plakette unter der Maus, oder nil

-- Ziel, Maus und Abdunkeln in einem: alle drei haengen voneinander ab (die
-- Maus holt eine abgedunkelte Plakette nach vorn, das Ziel leuchtet statt
-- aufzuhellen).
local function UpdateTarget(p)
    if not p.unit then return end
    local isTarget = IsUnit(p.unit, "target") and not p._friendly
    local isHover = (hovered == p) and S.hover and not p._friendly
    local style = S.targetStyle
    local glow = isTarget and (style == "glow" or style == "both")
    p.ring:SetShown(isTarget and (style == "ring" or style == "both"))
    p.glow:SetShown(glow)
    p.glowWide:SetShown(glow)
    for _, m in ipairs(p.marks) do m:SetShown(glow) end
    p.hoverFill:SetShown(isHover and not isTarget)
    p.hoverGlow:SetShown(isHover and not isTarget)
    p._isTarget = isTarget and true or false
    NP.Motion(p, isTarget, glow)

    p._hl = (isTarget or isHover) or nil
    if not p._friendly then
        local c = p._hl and WeintCodex.Colors.textBright or WeintCodex.GameColors.plateName
        for slot, kind in pairs({ top = S.textTop, left = S.textLeft, right = S.textRight, center = S.textCenter }) do
            if kind == "name" or kind == "levelName" then p.texts[slot]:SetTextColor(c[1], c[2], c[3], 1) end
        end
    end

    p:SetScale(isTarget and (S.targetScale / 100) or 1)
    if anyTarget and not isTarget and not isHover then
        p:SetAlpha(S.nonTargetAlpha / 100)
    else
        p:SetAlpha(1)
    end
    -- Ziel oben, dann die unter der Maus: sonst liegt die ausgewaehlte
    -- Plakette halb unter der naechsten.
    if p.SetFrameLevel then p:SetFrameLevel(isTarget and 20 or (isHover and 15 or 5)) end
    -- Ohne neuen Lebensstand: nur zeigen oder verbergen.
    local TD = WeintCodex.UITimeToDie
    if TD then TD.Update(p, S, false) end
end

-- Die aufgeloesten Einstellungen fuer Nachbarn (ui/timetodie.lua).
function NP.Settings() return S end

-- Die Maus: das Spiel meldet, WENN eine Einheit unter die Maus kommt
-- (UPDATE_MOUSEOVER_UNIT), aber nicht, wenn sie wieder geht. Solange eine
-- Plakette hervorgehoben ist, fragt ein Takt zehnmal je Sekunde nach.
local hoverTicker = CreateFrame("Frame")
local hoverAcc = 0
local function SetHovered(p)
    if hovered == p then return end
    local old = hovered
    hovered = p
    if old then UpdateTarget(old) end
    if p then UpdateTarget(p) end
    if p then
        hoverAcc = 0
        hoverTicker:SetScript("OnUpdate", function(_, el)
            hoverAcc = hoverAcc + (el or 0)
            if hoverAcc < 0.1 then return end
            hoverAcc = 0
            if not (hovered and hovered.unit and IsUnit(hovered.unit, "mouseover")) then SetHovered(nil) end
        end)
    else
        hoverTicker:SetScript("OnUpdate", nil)
    end
end
NP.SetHovered = SetHovered

-- Die Markierung (Totenkopf, Kreuz ...), auch mit geheimem Index - siehe
-- UIKit.ShowRaidIndex. 6.3.2.6 liess dafuer die Markierung des Spiels
-- stehen; im Beta-Test blieb auch die unsichtbar.
NP.raidInfo = "noch keine Markierung gesehen"
-- Die Markierung als Zahl 1-8, wenn der Client sie offen nennt (im Kampf
-- kann sie geheim sein - dann nil: keine Farbe, nie geraten).
function NP.MarkIndex(unit)
    if not (unit and _G.GetRaidTargetIndex) then return nil end
    local ok, idx = pcall(_G.GetRaidTargetIndex, unit)
    if not ok or K.IsSecret(idx) then return nil end
    idx = K.Plain(idx)
    return (type(idx) == "number" and idx >= 1 and idx <= 8) and idx or nil
end
function NP.MarkColor(idx)
    return idx and WeintCodex.GameColors["raidMark" .. idx] or nil
end

NP.MARK_OVER = 2.5     -- so viel groesser als der Balken wird das Farbbild gesetzt

-- Die Farbflaeche (siehe Aufbau). true, wenn gesetzt.
function NP.ShowMarkTint(fs, bar, unit, image)
    if not (fs and bar and unit and _G.GetRaidTargetIndex) then return false end
    local ok, idx = pcall(_G.GetRaidTargetIndex, unit)
    if not ok or type(idx) == "nil" then fs:Hide() return false end
    if not K.IsSecret(idx) then
        local n = K.Plain(idx)
        if type(n) ~= "number" or n < 1 or n > 8 then fs:Hide() return false end
    end
    local w, h = K.Plain(bar:GetWidth()), K.Plain(bar:GetHeight())
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then fs:Hide() return false end
    -- 6.76.9.0 (Beta-Test mit Bild: Rand blieb rot): das Bild im Text
    -- skaliert der Client mit der Schrift, es wurde kleiner als der Balken.
    -- Der Rahmen schneidet an der Fuellung ab - also reichlich groesser.
    local fmt = "|TInterface\\AddOns\\WeintCodex\\media\\ui\\" .. (image or "mark") .. "%d:"
        .. math.floor(h * NP.MARK_OVER + 0.5) .. ":" .. math.floor(w * NP.MARK_OVER + 0.5) .. "|t"
    local okS = pcall(fs.SetFormattedText, fs, fmt, idx)
    if okS then fs:Show() else fs:Hide() end
    return okS
end

local function UpdateRaidIcon(p)
    if p.raidGlow then p.raidGlow:Hide() end
    if p.markTint then p.markTint:Hide() end
    if p.execDark then p.execDark:Hide() end
    if not p.unit or S.raidMarker == "none" then p.raid:Hide() return end
    local shown, secret = K.ShowRaidIcon(p.raid, p.unit)
    if shown and S.raidMarkColor and not p._friendly and p.markTint then
        local fill = p.health.GetStatusBarTexture and p.health:GetStatusBarTexture()
        if fill and p.markClip._to ~= fill then
            p.markClip:ClearAllPoints()
            p.markClip:SetPoint("TOPLEFT", fill, "TOPLEFT", 0, 0)
            p.markClip:SetPoint("BOTTOMRIGHT", fill, "BOTTOMRIGHT", 0, 0)
            p.markClip._to = fill
        end
        NP.markTintInfo = NP.ShowMarkTint(p.markTint, p.health, p.unit) and "gesetzt" or "nicht gesetzt"
        if S.executeMark and p.execDark then NP.ShowMarkTint(p.execDark, p.health, p.unit, "exd") end
    end
    if shown then
        NP.raidInfo = secret and "geheim, als Bild aus dem Text gezeigt" or "offen lesbar, gezeigt"
        if secret and S.raidMarkColor and not p._friendly then
            NP.PaintMarkSecret(p)
            NP.raidInfo = NP.raidInfo .. " · Farbe " .. (NP.markSecretInfo or "unbekannt")
        end
        local c = S.raidMarkColor and NP.MarkColor(NP.MarkIndex(p.unit))
        if c and p.raidGlow then
            local sz = (S.raidMarkerSize or 20) * 2.2
            p.raidGlow:SetSize(sz, sz)
            p.raidGlow:SetVertexColor(c[1], c[2], c[3], 0.9)
            p.raidGlow:Show()
        end
    end
end
NP.UpdateRaidIcon = UpdateRaidIcon

--------------------------------------------------
-- Questfortschritt
--------------------------------------------------
-- Gehoert der Gegner zu einer deiner Quests, steht links vom Namen, wie
-- weit du bist ("8/10", bei Gebietsquests "40%"). Die Auskunft kommt aus
-- den Tooltipdaten des Spiels (C_TooltipInfo.GetUnit): eine Zeile
-- "Questziel" traegt erledigt/noetig, eine Zeile "Questtitel" davor die
-- Quest. Nur Quests aus DEINEM Questlog zaehlen (C_QuestLog.IsOnQuest) -
-- sonst stuende das Ziel eines Gruppenmitglieds da. Geheime Werte
-- zaehlen als "unbekannt": dann steht nichts, statt einer geratenen Zahl.
--
-- Je Einheit einmal gelesen; neu bei jeder Aenderung des Questlogs. In
-- Instanzen nicht (dort gibt es keine Questgegner, und der Tooltip waere
-- je Plakette Arbeit ohne Ertrag).

local questCache = {}   -- [unit] = Text oder false

function NP.QuestProgress(unit)
    local ti = _G.C_TooltipInfo
    local LT = _G.Enum and _G.Enum.TooltipDataLineType
    if not (ti and ti.GetUnit and LT and LT.QuestObjective) then return nil end
    local ok, info = pcall(ti.GetUnit, unit)
    if not ok or type(info) ~= "table" or type(info.lines) ~= "table" then return nil end
    local ql = _G.C_QuestLog
    local questID
    for _, line in ipairs(info.lines) do
        local kind = K.Plain(line.type)
        if kind == LT.QuestTitle then
            local id = K.Plain(line.id)
            questID = type(id) == "number" and id or nil
        elseif kind == LT.QuestObjective then
            local mine = not questID or not (ql and ql.IsOnQuest) or K.Bool(ql.IsOnQuest(questID), true)
            local done = K.Plain(line.completed)
            local have, need = K.Plain(line.numFulfilled), K.Plain(line.numRequired)
            local text = K.Plain(line.leftText)
            if type(text) ~= "string" then text = nil end
            if done == nil and type(have) == "number" and type(need) == "number" then done = have >= need end
            if mine and done == false then
                local pct = text and text:match("(%d+)%s*%%")
                if pct then return pct .. "%" end
                if type(have) == "number" and type(need) == "number" and need > 0 then
                    return have .. "/" .. need
                end
                local a, b = nil, nil
                if text then a, b = text:match("(%d+)%s*/%s*(%d+)") end
                if a then return a .. "/" .. b end
                -- Ein Questgegner ohne lesbaren Stand: markieren, nicht raten.
                return "!"
            end
        end
    end
    return nil
end

local function InInstance()
    if not _G.IsInInstance then return false end
    local inside, kind = _G.IsInInstance()
    return K.Bool(inside, false) and kind ~= "none"
end

local function UpdateQuest(p)
    if p._friendly or not S.questProgress or not p.unit or InInstance() then
        p.quest:Hide()
        return
    end
    local text = questCache[p.unit]
    if text == nil then
        text = NP.QuestProgress(p.unit) or false
        questCache[p.unit] = text
    end
    if text then
        p.quest:SetText(text)
        p.quest:Show()
    else
        p.quest:Hide()
    end
end

-- Neu lesen nach einer Aenderung des Questlogs: gesammelt, hoechstens
-- einmal je NP.QUEST_DELAY s. C_TooltipInfo.GetUnit legt je Plakette eine
-- grosse Tabelle an - bei jedem QUEST_LOG_UPDATE fuer jede Plakette war das
-- der groesste Teil des Wegwerf-Speichers der Plaketten.
NP.QUEST_DELAY = 0.5
local questQueued = false
local QuestRefresh = K.Measured("Plaketten: Questziele", function()
    questQueued = false
    for _, p in pairs(plates) do UpdateQuest(p) end
end)
function NP.QueueQuestRefresh()
    if questQueued then return end
    if _G.C_Timer and _G.C_Timer.After then
        questQueued = true
        _G.C_Timer.After(NP.QUEST_DELAY, QuestRefresh)
    else
        QuestRefresh()
    end
end
NP.QuestRefresh = QuestRefresh

-- Deine Bedrohung auf diesem Gegner: in Prozent (100 % = du hast oder
-- bekommst die Aggro) und seit 6.9.0.8 als Leiste unter dem Leben, dazu
-- wer die Aggro gerade hat. Nur solange du auf seiner Liste stehst. Der
-- Wert kann geheim sein: er geht nur an SetFormattedText und SetValue.
-- Die Farbe folgt der Lage wie die Bedrohungsfarben des Balkens - als Tank
-- gruen, solange du sie haeltst; sonst orange kurz davor, rot mit Aggro.
--
-- 6.10.3.3 (Beta-Test: "schoen waere es, wenn es auch farblich erkannt
-- werden kann"): EINE Farbe der Lage, fuer Leiste, Prozentzahl und - mit
-- "Bedrohungsfarben", seit dieser Fassung ab Werk an - den Lebensbalken.
-- Bis dahin wurde ein DD nur bei Status 1 orange; den gibt es in Classic
-- nur im schmalen Fenster ueber dem Tank, also: grau, grau, rot. Jetzt
-- orange ab NP.WARN % (Status 0, aber nah dran). Der Tank wird orange,
-- wenn der Naechste ab NP.WARN % liegt (oder Status 2), rot, wenn er sie
-- verloren hat. Nil = keine Lage, die eine Farbe verdient.
-- Seit 6.10.3.4 einstellbar ("Warnen ab", threatWarn); NP.WARN ist der
-- Rueckfall, falls die Einstellung fehlt.
NP.WARN = 80
NP.PREVIEW_THREAT = 84     -- das Beispiel in der Vorschau
local function Warn()
    local w = S.threatWarn
    return type(w) == "number" and w or NP.WARN
end
NP.Warn = Warn
function NP.ThreatTint(status, scaled, tank, lead)
    local st = K.Plain(status)
    if type(st) ~= "number" then return nil end
    if tank then
        if st < 2 then return S.dpsAggro end
        if st == 2 or (type(lead) == "number" and lead >= Warn()) then return S.tankLosing end
        return S.tankAggro
    end
    if st >= 2 then return S.dpsAggro end
    local v = K.Plain(scaled)
    if st == 1 or (type(v) == "number" and v >= Warn()) then return S.dpsNear end
    return nil
end

-- Farbe der LEISTE in vier Stufen (6.27.1.0, Beta-Test: "grau
-- hervorragend, gruen geht noch, gelb Achtung, rot Aggro"): rot und gelb
-- wie NP.ThreatTint, darunter gruen ab threatOkAt, sonst grau. Der
-- Lebensbalken bleibt bei rot/gelb - gruen und grau waeren dort nur Rauschen.
function NP.BarTint(status, scaled, tank, lead)
    -- Tank: wie bisher (haelt / der Naechste ist nah).
    if tank then
        local c = NP.ThreatTint(status, scaled, tank, lead)
        if c then return c end
    end
    -- 6.29.8.0 (Beta-Test: "ab 50 % gruen, 75 % gelb, ab 90 % rot"): fuer
    -- alle ausser dem Tank nach der Prozentzahl. Aggro (Status 2/3) ist
    -- immer rot, Status 1 (ueber dem Tank) mindestens gelb.
    local st, v = K.Plain(status), K.Plain(scaled)
    if type(st) == "number" and st >= 2 then return S.dpsAggro end
    if type(v) == "number" then
        if v >= (tonumber(S.threatRedAt) or 90) then return S.dpsAggro end
        if v >= (tonumber(S.threatYellowAt) or 75) then return S.dpsNear end
    end
    if type(st) == "number" and st == 1 then return S.dpsNear end
    if type(v) == "number" and v >= (tonumber(S.threatOkAt) or 50) then return S.threatOk end
    return S.threatLow
end

-- Ist die Prozentzahl geheim (12.x im Kampf), kann Lua sie nicht
-- vergleichen. Dann faerbt eine Stufenkurve des Spiels (C_CurveUtil) -
-- die Farbe bleibt geheim und geht direkt an die Textur. Gibt es die
-- Kurve nicht, bleibt die Leiste grau wie bisher. Ungemessen auf Forever.
local threatCurve, curveFor
function NP.ThreatCurve()
    local key = tostring(S.threatOkAt) .. "/" .. tostring(S.threatYellowAt) .. "/" .. tostring(S.threatRedAt)
        .. tostring(S.threatLow) .. tostring(S.threatOk) .. tostring(S.dpsNear) .. tostring(S.dpsAggro)
    if threatCurve and curveFor == key then return threatCurve end
    local CU, E = _G.C_CurveUtil, _G.Enum
    if type(CU) ~= "table" or type(CU.CreateColorCurve) ~= "function" or type(_G.CreateColor) ~= "function" then return nil end
    local ok, curve = pcall(CU.CreateColorCurve)
    if not ok or type(curve) == "nil" then return nil end
    if E and E.LuaCurveType and E.LuaCurveType.Step and curve.SetType then pcall(curve.SetType, curve, E.LuaCurveType.Step) end
    local function Add(x, c) pcall(curve.AddPoint, curve, x, _G.CreateColor(c.r, c.g, c.b, 1)) end
    Add(0, S.threatLow)
    Add(tonumber(S.threatOkAt) or 50, S.threatOk)
    Add(tonumber(S.threatYellowAt) or 75, S.dpsNear)
    Add(tonumber(S.threatRedAt) or 90, S.dpsAggro)
    threatCurve, curveFor = curve, key
    return curve
end

-- 6.76.3.0 (Beta-Test mit Bild: Totenkopf, Balken weiter lila): beim
-- Balkenstil "Verlauf" traegt der VERLAUF die Farbe und die Grundfarbe ist
-- weiss - eine geheime Farbe ueber SetVertexColor wurde damit nur mit dem
-- alten Verlauf multipliziert. Vorher den Verlauf neutral stellen.
local white
function NP.ClearGradient(tex)
    if not (tex and tex.SetGradient and _G.CreateColor) then return end
    white = white or _G.CreateColor(1, 1, 1, 1)
    pcall(tex.SetGradient, tex, "VERTICAL", white, white)
    tex._wcGradient = nil
end

-- Stufenkurve 1..8 -> Farbe der Markierung, fuer geheime Indizes.
local markCurve
function NP.MarkCurve()
    if markCurve ~= nil then return markCurve or nil end
    markCurve = false
    local CU, E = _G.C_CurveUtil, _G.Enum
    if type(CU) ~= "table" or type(CU.CreateColorCurve) ~= "function" or type(_G.CreateColor) ~= "function" then return nil end
    local ok, curve = pcall(CU.CreateColorCurve)
    if not ok or type(curve) == "nil" then return nil end
    if E and E.LuaCurveType and E.LuaCurveType.Step and curve.SetType then pcall(curve.SetType, curve, E.LuaCurveType.Step) end
    for i = 1, 8 do
        local c = WeintCodex.GameColors["raidMark" .. i]
        pcall(curve.AddPoint, curve, i, _G.CreateColor(c[1], c[2], c[3], 1))
    end
    markCurve = curve
    return curve
end

-- Nur fuer GEHEIME Indizes (offene faerbt BarColor). true, wenn gefaerbt.
function NP.PaintMarkSecret(p)
    if not (p.unit and _G.GetRaidTargetIndex) then return false end
    local ok, idx = pcall(_G.GetRaidTargetIndex, p.unit)
    if not ok or not K.IsSecret(idx) then return false end
    local curve = NP.MarkCurve()
    local tex = p.health.GetStatusBarTexture and p.health:GetStatusBarTexture()
    if not (curve and curve.Evaluate and tex) then return false end
    local okE, col = pcall(curve.Evaluate, curve, idx)
    if not okE or type(col) == "nil" or not col.GetRGB then return false end
    local done = pcall(function()
        local r, g, b = col:GetRGB()
        NP.ClearGradient(tex)
        tex:SetVertexColor(r, g, b, 1)
        if p.raidGlow and S.raidMarker ~= "none" then
            local sz = (S.raidMarkerSize or 24) * 2.2
            p.raidGlow:SetSize(sz, sz)
            p.raidGlow:SetVertexColor(r, g, b, 0.9)
            p.raidGlow:Show()
        end
    end)
    p.health._wcR, p.health._wcG, p.health._wcB = nil, nil, nil
    p.health._wcMarkSecret = done or nil
    NP.markSecretInfo = done and "geheim, über Kurve gefärbt" or "geheim, Kurve fehlt"
    return done
end

-- Fuer andere Rahmen (Zielrahmen, ui/unitframes.lua, 6.76.2.0): einen
-- Balken in der Farbe der Markierung von unit faerben - offen oder geheim.
-- true, wenn gefaerbt. Schalter: der der Plaketten.
function NP.TintByMark(bar, unit)
    if K.Get(KEY, "raidMarkColor") == false or not (bar and unit) then return false end
    local c = NP.MarkColor(NP.MarkIndex(unit))
    if c then K.PaintBar(bar, c[1], c[2], c[3]) return true end
    if not _G.GetRaidTargetIndex then return false end
    local ok, idx = pcall(_G.GetRaidTargetIndex, unit)
    if not ok or not K.IsSecret(idx) then return false end
    local curve = NP.MarkCurve()
    local tex = bar.GetStatusBarTexture and bar:GetStatusBarTexture()
    if not (curve and curve.Evaluate and tex) then return false end
    local okE, col = pcall(curve.Evaluate, curve, idx)
    if not okE or type(col) == "nil" or not col.GetRGB then return false end
    local done = pcall(function()
        local r, g, b = col:GetRGB()
        NP.ClearGradient(tex)
        tex:SetVertexColor(r, g, b, 1)
    end)
    bar._wcR, bar._wcG, bar._wcB = nil, nil, nil
    return done
end

function NP.PaintSecret(bar, scaled)
    if bar._wcMarkSecret then return true end   -- die Markierung geht vor
    local curve = NP.ThreatCurve()
    local tex = bar.GetStatusBarTexture and bar:GetStatusBarTexture()
    if not curve or not tex or not curve.Evaluate then return false end
    local ok, col = pcall(curve.Evaluate, curve, scaled)
    if not ok or type(col) == "nil" or not col.GetRGB then return false end
    local ok2 = pcall(function()
        local r, g, b = col:GetRGB()
        NP.ClearGradient(tex)
        tex:SetVertexColor(r, g, b, 1)
    end)
    -- Der Zwischenspeicher von K.PaintBar kennt diese Farbe nicht.
    bar._wcR, bar._wcG, bar._wcB = nil, nil, nil
    return ok2
end

-- Wer den Gegner gerade haelt. In Classic ist das sein Ziel (waehrend
-- eines Zaubers kann es kurz ein anderes sein - dann steht kurz ein
-- anderer Name da, das Spiel sagt es nicht genauer). Nur Freunde unter
-- Spielerkontrolle: ein Gegner, der eine Wache angreift, hat niemandem aus
-- der Gruppe die Aggro genommen. Liefert Einheit, ob du es bist.
function NP.AggroHolder(p, iHold)
    if iHold then return "player", true end
    if p._ttFor ~= p.unit then p._tt, p._ttFor = p.unit .. "target", p.unit end
    local tu = p._tt
    if not K.Bool(_G.UnitExists and _G.UnitExists(tu), false) then return nil end
    if IsUnit(tu, "player") then return "player", true end
    if not K.Bool(_G.UnitPlayerControlled and _G.UnitPlayerControlled(tu), false) then return nil end
    if K.Bool(_G.UnitCanAttack and _G.UnitCanAttack("player", tu), true) then return nil end
    return tu, false
end

-- Unter die Plakette, oder unter den Zauberbalken, wenn er steht.
local function PlaceAggro(p)
    local at = (p.cast and p.cast:IsShown()) and p.cast or (S.threatBar and p.threatBar or p)
    if p._aggroAt == at then return end
    p._aggroAt = at
    p.aggro:ClearAllPoints()
    p.aggro:SetPoint("TOPRIGHT", at, "BOTTOMRIGHT", 0, -1)
end
NP.PlaceAggro = PlaceAggro

local function UpdateAggro(p, onList, iHold)
    local fs = p.aggro
    if S.aggroName == "none" or not onList
        or not K.Bool(_G.IsInGroup and _G.IsInGroup(), false) then
        fs:Hide()
        return
    end
    local u, me = NP.AggroHolder(p, iHold)
    if not u then fs:Hide() return end
    if S.aggroName == "problem" then
        -- Beim Tank liegt sie richtig - dann keine Zeile.
        local role = K.Plain(_G.UnitGroupRolesAssigned and _G.UnitGroupRolesAssigned(u))
        if role == "TANK" then fs:Hide() return end
    end
    local label = WeintCodex.ColorText("textMuted", "Aggro:")
    -- 6.29.8.0: Hast du sie selbst, sagt es die rote Leiste - kein "Du".
    if me and S.threatBar and NP.Contested() then fs:Hide() return end
    if me then
        fs:SetText(label .. " Du")
        local c = S.dpsAggro
        if K.Plain(_G.UnitGroupRolesAssigned and _G.UnitGroupRolesAssigned("player")) == "TANK" then c = S.tankAggro end
        fs:SetTextColor(c.r, c.g, c.b, 1)
    else
        local name = _G.UnitName and _G.UnitName(u)
        if type(name) == "nil" then fs:Hide() return end
        fs:SetFormattedText("%s %s", label, name)
        local class   -- nicht "_G.UnitClass and _G.UnitClass(u)": kappt auf einen Wert, die Klasse fehlte immer
        if _G.UnitClass then class = select(2, _G.UnitClass(u)) end
        class = K.Plain(class)
        local cc = class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[class]
        if cc then fs:SetTextColor(cc.r, cc.g, cc.b, 1) else fs:SetTextColor(1, 1, 1, 1) end
    end
    PlaceAggro(p)
    fs:Show()
end

-- 6.10.3.2 (Beta-Test: "die Leiste unter der Plakette ist noch nicht
-- richtig gut wegen der Aggro"). Bis dahin zeigte sie immer DEINE
-- Bedrohung - zwei Faelle ohne jede Aussage:
--   allein    ohne Begleiter hast du immer 100 %: an jedem Gegner eine
--             volle rote Leiste. Jetzt keine Leiste, solange niemand da
--             ist, der dir die Aggro abnehmen koennte (Gruppe, Begleiter).
--   als Tank  hast du sie - immer voll gruen. Jetzt zeigt sie, wie nah der
--             Naechste dran ist (sein scaledPercentage auf diesem Gegner:
--             100 = er zieht sie), gruen, ab NP.WARN orange. Gemessen
--             (04.10.2026, Build 70205): die Bedrohung der Mitspieler kommt
--             offen. Ist sie geheim, bleibt es bei deiner eigenen.
local PARTY_UNITS = { "pet", "party1", "party2", "party3", "party4",
    "partypet1", "partypet2", "partypet3", "partypet4" }
local RAID_UNITS = { "pet" }
for i = 1, 40 do RAID_UNITS[#RAID_UNITS + 1] = "raid" .. i end
NP.PARTY_UNITS, NP.RAID_UNITS = PARTY_UNITS, RAID_UNITS

-- Kann dir jemand die Aggro abnehmen?
function NP.Contested()
    -- "Auch allein zeigen" (6.10.3.4): wer es will, bekommt es.
    if S.threatSolo then return true end
    if K.Bool(_G.IsInGroup and _G.IsInGroup(), false) then return true end
    return K.Bool(_G.UnitExists and _G.UnitExists("pet"), false)
end

-- Die hoechste Bedrohung eines anderen auf `unit` (0..100), 0 wenn
-- niemand sonst auf der Liste steht, nil wenn eine davon geheim ist.
function NP.RunnerUp(unit)
    local list = K.Bool(_G.IsInRaid and _G.IsInRaid(), false) and RAID_UNITS or PARTY_UNITS
    local best = 0
    for i = 1, #list do
        local u = list[i]
        if K.Bool(_G.UnitExists and _G.UnitExists(u), false) and not IsUnit(u, "player") then
            local ok, _, _, sc = pcall(_G.UnitDetailedThreatSituation, u, unit)
            if ok and type(sc) ~= "nil" then
                local v = K.Plain(sc)
                if type(v) ~= "number" then return nil end
                if v > best then best = v end
            end
        end
    end
    return best
end

-- Visiert der Gegner dich an? Nur ein offenes Ja zaehlt; geheim oder
-- unbekannt heisst nein (dann gilt die Bedrohungsabfrage allein).
function NP.TargetsMe(unit)
    if not unit or not _G.UnitIsUnit then return false end
    local ok, r = pcall(_G.UnitIsUnit, unit .. "target", "player")
    return ok and K.Bool(r, false) or false
end

-- Ziel, Fokus oder Maus statt "nameplateN", wenn es dieselbe Einheit ist.
NP.OPEN_TOKENS = { "target", "focus", "mouseover" }
function NP.ThreatToken(unit)
    for _, t in ipairs(NP.OPEN_TOKENS) do
        if IsUnit(unit, t) then return t end
    end
    return unit
end

local function UpdateThreatText(p)
    local fs, bar = p.threat, p.threatBar
    if p._friendly or not p.unit or not _G.UnitDetailedThreatSituation then
        fs:Hide() bar:Hide() p.aggro:Hide()
        p._threatTint, p._threatLead = nil, nil
        return
    end
    -- 6.30.12.0 (Beta-Test, gemessen: ueber "target" offen, ueber
    -- "nameplateN" geheim - die Leiste blieb grau): dieselbe Einheit ueber
    -- eine Kennung fragen, die der Client offen beantwortet.
    local ok, tanking, status, scaled = pcall(_G.UnitDetailedThreatSituation, "player", NP.ThreatToken(p.unit))
    local onList = ok and type(scaled) ~= "nil"
    local plain = onList and K.Plain(scaled)
    if type(plain) == "number" and plain <= 0 then onList = false end
    local holding = ok and K.Bool(tanking, false)
    -- Farbe nur, wenn dir jemand die Aggro abnehmen kann - allein waere
    -- jeder Gegner rot (immer 100 %).
    local contested = onList and NP.Contested()
    local tank = contested and K.Plain(_G.UnitGroupRolesAssigned and _G.UnitGroupRolesAssigned("player")) == "TANK"
    -- 1.1.0.6 (Tank mit mehreren Gegnern: nur das Ziel gruen, die anderen
    -- rot, obwohl er alle hielt): ueber "nameplateN" antwortet der Client
    -- nicht immer verlaesslich. Der Tank prueft deshalb zusaetzlich, wen der
    -- Gegner anvisiert - zielt er auf dich, haeltst du ihn, und die Plakette
    -- wird nie rot.
    local targetsMe = tank and NP.TargetsMe(p.unit)
    if targetsMe then holding = true end
    local lead = nil
    if tank and holding and S.tankLead then lead = NP.RunnerUp(p.unit) end
    local c = contested and NP.ThreatTint(status, scaled, tank, lead) or nil
    if targetsMe and (not c or c == S.dpsAggro) then
        c = (type(lead) == "number" and lead >= Warn()) and S.tankLosing or S.tankAggro
        status = 3
        if type(K.Plain(scaled)) ~= "number" then scaled = 100 end
    end
    p._threatTint, p._threatLead = c, lead

    if onList and S.threatText ~= "none" then
        fs:SetFormattedText("%d%%", scaled)
        if c then fs:SetTextColor(c.r, c.g, c.b, 1) else fs:SetTextColor(1, 1, 1, 1) end
        fs:Show()
    else
        fs:Hide()
    end

    if contested and S.threatBar then
        if lead then bar:SetValue(math.min(lead, 100)) else bar:SetValue(scaled) end
        -- 6.30.10.0 (Beta-Test mit Bild: "die Aggroleiste verfaerbt sich
        -- immer noch nicht" - 100 %, Leiste grau): bis hier ging nur dann an
        -- die Kurve des Spiels, wenn AUCH der Status geheim war. Im Kampf
        -- ist oft nur die Prozentzahl geheim, der Status offen - dann sah
        -- BarTint keine Zahl und blieb grau. Jetzt: geheime Prozentzahl ->
        -- Kurve, ausser der offene Status sagt schon "Aggro" (rot).
        local stPlain = K.Plain(status)
        local secret = not lead and type(scaled) ~= "nil" and type(K.Plain(scaled)) ~= "number"
            and not (type(stPlain) == "number" and stPlain >= 2)
        if not (secret and NP.PaintSecret(bar, scaled)) then
            local bc = NP.BarTint(status, scaled, tank, lead)
            K.PaintBar(bar, bc.r, bc.g, bc.b)
        end
        bar:Show()
    else
        bar:Hide()
    end

    UpdateAggro(p, onList, holding)
end
NP.UpdateThreatText = UpdateThreatText

local function FullUpdate(p)
    UpdateHealth(p, false, true)
    FillTexts(p, false)
    -- Die Lage vor der Farbe: der Lebensbalken nimmt sie (6.10.3.3).
    UpdateThreatText(p)
    UpdateColor(p)
    UpdateTarget(p)
    UpdateRaidIcon(p)
    UpdateQuest(p)
    if p._friendly then return end
    if S.castEnabled then p.cast:Update() else p.cast:Hide() end
end

--------------------------------------------------
-- Zuweisen und Freigeben
--------------------------------------------------

-- Jede Einheit und jede Plakette des Spiels traegt hoechstens eine von
-- uns. Kam ADDED doppelt (Neuladen: die Schleife in Enable UND das
-- Ereignis) oder ohne REMOVED dazwischen, ueberschrieb plates[unit] die
-- alte - die blieb sichtbar an der Plakette des Spiels haengen, bekam nie
-- wieder ein Update und wanderte mit ihr zum naechsten Gegner (Beta-Test:
-- "Geiferzahn" mit 20 % und Zielleuchten ueber einem unberuehrten Vogel).
-- Nur "nameplate1".."nameplateN" duerfen an GetNamePlateForUnit.
local function IsPlateToken(unit)
    return type(unit) == "string" and unit:find("^nameplate%d+$") ~= nil
end
NP.IsPlateToken = IsPlateToken

local Detach
function NP.IsObjectPlate(unit)
    local f = _G.UnitIsGameObject
    if type(f) == "function" then
        local ok, v = pcall(f, unit)
        if ok and K.Bool(v, false) then return true end
    end
    -- 6.29.24.0 (Spielerbericht mit Bild: an Tischen, Laternen u. ae. stand
    -- ein leerer dunkler Kasten unter dem Zahnrad der Interaktion): bis
    -- dahin zaehlte ein Objekt nur, wenn es GENAU die weiche Interaktion
    -- war ("softinteract"). Das Spiel gibt Objekten in der Naehe aber eigene
    -- Plaketten, auch ohne Ziel. Jetzt: kein Spieler, und das Spiel nennt
    -- KEIN Leben (fehlt) oder ein Hoechstleben von 0 - das hat keine
    -- Einheit. Ein geheimer Wert (im Kampf) ist eine Einheit: nie raten.
    -- 6.30.8.0 (Spielerbericht mit Bild: derselbe Kasten am Briefkasten -
    -- er nennt offenbar ein Leben): die Kennung sagt es eindeutig.
    -- "GameObject-..." ist ein Objekt. Eine geheime Kennung sagt nichts.
    if _G.UnitGUID then
        local okG, guid = pcall(_G.UnitGUID, unit)
        guid = okG and K.Plain(guid) or nil
        if type(guid) == "string" then
            if guid:find("^GameObject%-") then return true end
        end
    end
    if K.Bool(_G.UnitIsPlayer and _G.UnitIsPlayer(unit), false) then return false end
    local hm = _G.UnitHealthMax
    if type(hm) ~= "function" then return false end
    local ok, raw = pcall(hm, unit)
    if not ok then return false end
    if type(raw) == "nil" then return true end
    local v = K.Plain(raw)
    return type(v) == "number" and v <= 0
end

local function Attach(unit)
    if not (_G.C_NamePlate and _G.C_NamePlate.GetNamePlateForUnit) or not IsPlateToken(unit) then return end
    if plates[unit] then NP.MeasuredDetach(unit) end
    local okNp, nameplate = pcall(_G.C_NamePlate.GetNamePlateForUnit, unit)
    if not okNp or not nameplate then return end
    local prev = byPlate[nameplate]
    if prev and plates[prev] then NP.MeasuredDetach(prev) end
    -- In Instanzen sind freundliche Plaketten fuer Addons gesperrt
    -- ("forbidden"): dann bleiben die des Spiels, ohne Fehler.
    if nameplate.IsForbidden and nameplate:IsForbidden() then return end
    -- Objekte (Kraut, Erz, Truhe) bekommen ueber die weiche Zielerfassung
    -- eine Plakette des Spiels - keine Einheit, kein Leben: nicht bemalen
    -- (6.29.0.0, Glitzern haengt dort seine Funken an).
    NP.UndimObject(unit)
    if NP.IsObjectPlate(unit) then NP.DimObject(nameplate, unit) return end
    local friendly = NP.IsFriendly(unit)
    if friendly and not S.friendlyEnabled then return end

    local p = table.remove(pool) or NP.MeasuredBuild(nameplate)
    p._friendly = friendly
    p:SetParent(nameplate)
    p:ClearAllPoints()
    -- 1.0.7.47: sollte doch noch etwas einer anderen Plakette an dieser
    -- haengen, lieber eine frische bauen als einen Fehler werfen.
    if not pcall(p.SetPoint, p, "CENTER", nameplate, "CENTER", 0, 0) then
        p = NP.MeasuredBuild(nameplate)
        p._friendly = friendly
        p:SetParent(nameplate)
        p:ClearAllPoints()
        p:SetPoint("CENTER", nameplate, "CENTER", 0, 0)
    end
    p.unit, p.nameplate = unit, nameplate
    p._bossUnit = nil   -- 1.0.5.40: Bossnummer neu nachsehen (Plakette aus dem Vorrat)
    -- Welcher NPC (Kennung, Name, zaubert?) - einmal beim Erscheinen.
    local NC = WeintCodex.UINpcColors
    if NC and not friendly then NP.MeasuredIdentify(NC, p, unit) end
    -- Erst einrichten, dann verbinden: SetUnit zeichnet sofort, wenn der
    -- Gegner schon zaubert.
    -- 6.41.5.0 (/wcui speicher: "Erscheinen" 80 KB je Plakette): neu
    -- eingerichtet wird nur, wenn sich Einstellungen oder Freund/Feind
    -- geaendert haben - eine Plakette aus dem Vorrat ist schon fertig.
    if p._lgen ~= NP.layoutGen or p._lfriendly ~= friendly then
        NP.MeasuredLayout(p)
        p._lgen, p._lfriendly = NP.layoutGen, friendly
    end
    NP.MeasuredUnits(p, unit, friendly)
    NP.MeasuredSuppress(nameplate, unit, p)
    plates[unit] = p
    byPlate[nameplate] = unit
    NP.MeasuredFull(p)
    p:Show()
end

-- 6.41.4.0 (/wcui speicher: "Plaketten 45,8 KB/s bei 4 Aufrufen/s"):
-- einzeln gemessen, damit der Bericht sagt, welcher Teil anlegt.
-- 6.41.5.0: auch die Schritte darin.
Attach = K.Measured("Plaketten: Erscheinen", Attach)
NP.MeasuredLayout = K.Measured("Plaketten: Einrichten", function(p) Layout(p) end)
NP.MeasuredUnits = K.Measured("Plaketten: Zauber/Auren verbinden", function(p, unit, friendly)
    p.cast:SetUnit(unit)
    if not friendly then p.auras:SetUnit((S.auraEnabled and S.auraSource == "own") and unit or nil) end
end)
NP.MeasuredSuppress = K.Measured("Plaketten: Spiel ausblenden", function(np, unit, p) Suppress(np, unit, p) end)
NP.MeasuredFull = K.Measured("Plaketten: Werte", function(p) FullUpdate(p) end)
-- 6.41.9.0 (/wcui speicher: "Erscheinen" noch 30 KB, Einrichten 0): der Rest.
NP.MeasuredBuild = K.Measured("Plaketten: Neu bauen", function(np) return Build(np) end)
NP.MeasuredIdentify = K.Measured("Plaketten: NPC erkennen", function(NC, p, unit) NC.Identify(p, unit) end)
NP.MeasuredDetach = K.Measured("Plaketten: Lösen", function(unit) Detach(unit) end)

function Detach(unit)
    local p = plates[unit]
    if not p then return end
    plates[unit] = nil
    if p.nameplate and byPlate[p.nameplate] == unit then byPlate[p.nameplate] = nil end
    questCache[unit] = nil
    if hovered == p then SetHovered(nil) end
    Restore(p.nameplate)
    p.cast:Stop(false)
    p.cast:SetUnit(nil)
    p.auras:SetUnit(nil)
    p.unit, p.nameplate, p._friendly = nil, nil, nil
    p._npcID, p._npcName, p._caster = nil, nil, nil
    NP.trailPending[p] = nil
    p._isTarget = false
    NP.Motion(p, false)
    p:Hide()
    p:SetParent(hidden)
    pool[#pool + 1] = p
end

--------------------------------------------------
-- Ereignisse
--------------------------------------------------

local events = CreateFrame("Frame")

local UNIT_EVENTS = {
    UNIT_HEALTH = K.Measured("Plaketten: Leben", function(p) UpdateHealth(p, true) end),
    UNIT_MAXHEALTH = function(p) UpdateHealth(p) end,
    UNIT_NAME_UPDATE = function(p) FillTexts(p, false) UpdateColor(p) end,
    UNIT_LEVEL = function(p) FillTexts(p, false) end,
    UNIT_CLASSIFICATION_CHANGED = function(p) FillTexts(p, false) UpdateColor(p) end,
    UNIT_FLAGS = function(p) UpdateColor(p) NP.PvPMark(p, p.unit) end,
    UNIT_THREAT_SITUATION_UPDATE = K.Measured("Plaketten: Bedrohung", function(p) UpdateThreatText(p) UpdateColor(p) end),
    UNIT_THREAT_LIST_UPDATE = K.Measured("Plaketten: Bedrohung", function(p) UpdateThreatText(p) UpdateColor(p) end),
}

local CAST_EVENTS = {
    UNIT_SPELLCAST_START = "update", UNIT_SPELLCAST_CHANNEL_START = "update",
    UNIT_SPELLCAST_CHANNEL_UPDATE = "update", UNIT_SPELLCAST_DELAYED = "update",
    UNIT_SPELLCAST_INTERRUPTIBLE = "update", UNIT_SPELLCAST_NOT_INTERRUPTIBLE = "update",
    UNIT_SPELLCAST_STOP = "stop", UNIT_SPELLCAST_CHANNEL_STOP = "stop",
    UNIT_SPELLCAST_INTERRUPTED = "failed", UNIT_SPELLCAST_FAILED = "failed",
}

-- 1.0.3.2 (Meldungen: "nach dem Tod sind die Namensplaketten aus, man muss
-- sie von Hand wieder einschalten"): als Geist kann man niemanden
-- angreifen - "nicht angreifbar" machte jeden Gegner zum Freund, seine
-- Plakette blieb (ohne freundliche Plaketten) leer oder freundlich, bis sie
-- neu entstand. Freund ist jetzt, was das Spiel Freund nennt; tot oder
-- Geist zaehlt nur das. Beim Tod und bei der Rueckkehr werden alle
-- stehenden Plaketten neu eingerichtet.
-- 1.0.4.5 (Bild aus einem Dungeon: Gruppenmitglieder mit Gegner-Plakette):
-- in Instanzen nennt der Client "Freund" womoeglich nur verschluesselt -
-- als Geist (Leichenlauf in die Instanz) hiess das "kein Freund", und die
-- Plakette blieb so. Wer in deiner Gruppe ist, ist immer Freund; ist
-- "Freund" unbekannt, entscheidet die Gesinnung (UnitReaction, 5+ =
-- freundlich), erst dann wie vor 1.0.3.2.
local function Ask(f, ...)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, ...)
    if not ok then return nil end
    return K.Plain(v)
end
function NP.IsFriendly(unit)
    if Ask(_G.UnitInParty, unit) == true or Ask(_G.UnitInRaid, unit) ~= nil and Ask(_G.UnitInRaid, unit) ~= false then
        return true
    end
    local dead = K.Bool(_G.UnitIsDeadOrGhost and _G.UnitIsDeadOrGhost("player"), false)
    local friend = Ask(_G.UnitIsFriend, "player", unit)
    if friend == true then return true end
    if dead then
        if friend == false then return false end
        local r = Ask(_G.UnitReaction, "player", unit)
        if type(r) == "number" then return r >= 5 end
        return false
    end
    return not K.Bool(_G.UnitCanAttack and _G.UnitCanAttack("player", unit), false)
end

function NP.Reattach()
    local cn = _G.C_NamePlate
    if not (cn and cn.GetNamePlates) then return 0 end
    local n = 0
    for _, np in ipairs(cn.GetNamePlates() or {}) do
        local unit = K.Plain(np.namePlateUnitToken)
        if type(unit) == "string" then
            Detach(unit)
            Attach(unit)
            n = n + 1
        end
    end
    return n
end

local function OnEvent(_, event, unit)
    if event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
        NP.Reattach()
        return
    end
    if event == "NAME_PLATE_UNIT_ADDED" then
        Attach(unit)
        return
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        NP.UndimObject(unit)
        Detach(unit)
        return
    elseif event == "UNIT_FACTION" then
        -- Wird ein Freund zum Feind (oder umgekehrt), wechselt die Plakette.
        -- UNIT_FACTION kommt fuer JEDE Einheit (auch "partypet4"), und
        -- GetNamePlateForUnit wirft bei Gruppen- und Schlachtzugskennungen
        -- einen Fehler (Beta-Test 6.3.2.2, 14x). Gefragt wird nur fuer
        -- "nameplateN".
        if IsPlateToken(unit) and _G.C_NamePlate and _G.C_NamePlate.GetNamePlateForUnit then
            local ok, np = pcall(_G.C_NamePlate.GetNamePlateForUnit, unit)
            if ok and np then
                Detach(unit)
                Attach(unit)
            end
        end
        return
    elseif event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_FOCUS_CHANGED" then
        anyTarget = K.Bool(_G.UnitExists and _G.UnitExists("target"), false)
        for _, p in pairs(plates) do
            UpdateTarget(p)
            UpdateColor(p)
        end
        return
    elseif event == "RAID_TARGET_UPDATE" then
        for _, p in pairs(plates) do UpdateRaidIcon(p) UpdateColor(p) end
        return
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        local found
        if S.hover and K.Bool(_G.UnitExists and _G.UnitExists("mouseover"), false) then
            for _, p in pairs(plates) do
                if not p._friendly and IsUnit(p.unit, "mouseover") then found = p break end
            end
        end
        SetHovered(found)
        return
    elseif event == "QUEST_LOG_UPDATE" or event == "UNIT_QUEST_LOG_CHANGED" then
        -- Das Spiel meldet das in Schueben (Pluendern, jedes Questziel); je
        -- Schub liest der Tooltip jeder Plakette nur einmal neu.
        wipe(questCache)
        NP.QueueQuestRefresh()
        return
    end

    local p = unit and plates[unit]
    if not p then return end

    -- Der Gegner wechselt mitten im Zauber sein Ziel: das Ziel im Balken mit.
    if event == "UNIT_TARGET" then
        if not p._friendly and p.cast:IsShown() then p.cast:UpdateTarget() end
        -- Neues Ziel des Gegners: vielleicht hat jetzt jemand anderes die Aggro.
        if not p._friendly and S.aggroName ~= "none" then UpdateThreatText(p) end
        return
    end

    local handler = UNIT_EVENTS[event]
    if handler then handler(p) return end

    local cast = CAST_EVENTS[event]
    -- Wer einen Zauber mit Zauberzeit beginnt, zaehlt ab jetzt als
    -- Zaubernder (6.6.2.2) - auch ohne Zauberbalken.
    if (event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START") and not p._friendly then
        local NC = WeintCodex.UINpcColors
        if NC and NC.SawCast(p) then UpdateColor(p) end
    end
    if cast and S.castEnabled then
        if cast == "update" then
            p.cast:Update()
        else
            p.cast:Stop(cast == "failed")
        end
        -- "Aggro: …" weicht dem Zauberbalken aus.
        if p.aggro:IsShown() then PlaceAggro(p) end
    end
end

-- Ereignisse, die ein Client nicht kennt, wirft RegisterEvent als
-- Fehler. Forever ist ungeprueft, also wird jedes einzeln versucht.
local function Register(frame, name)
    local ok = pcall(frame.RegisterEvent, frame, name)
    return ok
end

--------------------------------------------------
-- Einstellungen, die das Spiel selbst haelt (CVars)
--------------------------------------------------
-- Diese drei schreibt die Seite direkt in die Spieleinstellungen - sie
-- gelten also auch, wenn das Modul aus ist, genau wie im Spielmenue.

local function GetCVar(name)
    if _G.C_CVar and _G.C_CVar.GetCVar then return _G.C_CVar.GetCVar(name) end
    if _G.GetCVar then return _G.GetCVar(name) end
    return nil
end

local function SetCVar(name, value)
    if K.InCombat() then return end
    if _G.C_CVar and _G.C_CVar.SetCVar then
        pcall(_G.C_CVar.SetCVar, name, value)
    elseif _G.SetCVar then
        pcall(_G.SetCVar, name, value)
    end
end

NP.GetCVar, NP.SetCVar = GetCVar, SetCVar

--------------------------------------------------
-- Vorschau im Einstellungsfenster
--------------------------------------------------

local preview
function NP.CreatePreview(parent)
    Resolve()
    local host = CreateFrame("Frame", nil, parent)
    host:SetHeight(92)
    local p = Build(host)
    p:SetPoint("CENTER", host, "CENTER", 0, 8)
    preview = p
    -- 1.10.22.0 (Wunsch: "alle Aenderungen direkt in der Vorschau"): rechts
    -- ein Freund - so wirkt auch alles unter "Freundlich". (Der Gegner ohne
    -- Ziel links ist seit 1.10.23.0 wieder weg.)
    NP.previewOther = Build(host)
    NP.previewFriend = Build(host)
    NP.previewFriend._friendly = true
    NP.RefreshPreview()
    return host, 92
end

NP.PreviewPlate = function() return preview end

-- Beispiel-Symbole ueber der Plakette: Groesse, Anzahl, Ausrichtung, Zeit.
NP.PREVIEW_ICONS = { 136207, 136118, 135813 }
function NP.PreviewAuras(p)
    p._pvAuras = p._pvAuras or {}
    local list = p._pvAuras
    local n = S.auraEnabled and math.min(#NP.PREVIEW_ICONS, S.auraMax or 3) or 0
    local size = S.auraSize or 20
    local y = (S.textTop ~= "none" and math.ceil(S.nameSize * 1.25) or 0) + 8
    local align = S.auraAlign or "left"
    local total = n * size + math.max(0, n - 1) * 2
    for i = 1, #NP.PREVIEW_ICONS do
        local a = list[i]
        if not a then
            a = CreateFrame("Frame", nil, p)
            a.icon = a:CreateTexture(nil, "ARTWORK")
            a.icon:SetAllPoints()
            a.time = K.NewText(a, 9)
            a.time:SetPoint("BOTTOM", a, "BOTTOM", 0, 1)
            list[i] = a
        end
        if i <= n then
            a:SetSize(size, size)
            a.icon:SetTexture(NP.PREVIEW_ICONS[i])
            a:ClearAllPoints()
            local x = (i - 1) * (size + 2)
            if align == "right" then
                a:SetPoint("BOTTOMRIGHT", p, "TOPRIGHT", -x, y)
            elseif align == "center" then
                a:SetPoint("BOTTOMLEFT", p, "TOP", -total / 2 + x, y)
            else
                a:SetPoint("BOTTOMLEFT", p, "TOPLEFT", x, y)
            end
            a.time:SetText(S.auraTimer and tostring(4 + i * 3) or "")
            a:Show()
        else
            a:Hide()
        end
    end
end

-- Nebenplaketten der Vorschau.
function NP.PreviewSides(p)
    local o, f = NP.previewOther, NP.previewFriend
    if not (o and f) then return end
    local gap = S.width * 0.5 + 40
    -- 1.10.23.0 (Beta-Test: "2 Balken in der Vorschau"): der Gegner ohne
    -- Ziel links lag unter dem Questfortschritt und sah wie ein Fehler aus.
    o:Hide()
    -- Freund: nur mit eingeschalteten freundlichen Plaketten.
    if not S.friendlyEnabled then f:Hide() return end
    LayoutFriendly(f)
    f:ClearAllPoints()
    f:SetPoint("LEFT", p, "RIGHT", gap * 0.6, 0)
    f.health:SetMinMaxValues(0, 100)
    f.health:SetValue(80)
    local fr, fg, fb = C3(S.friendlyColor)
    if S.friendlyClassColor then
        local mc = _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS.PRIEST
        if mc then fr, fg, fb = mc.r, mc.g, mc.b end
    end
    K.PaintBar(f.health, fr, fg, fb)
    PaintBg(f, fr, fg, fb)
    f.texts.top:SetText("Tamsin")
    f.texts.top:SetTextColor(fr, fg, fb, 1)
    f.texts.top:Show()
    f.threat:Hide() f.threatBar:Hide() f.aggro:Hide() f.raid:Hide()
    if f.ttd then f.ttd:Hide() end
    f:SetAlpha(1)
    f:Show()
end

function NP.RefreshPreview()
    local p = preview
    if not p then return end
    Resolve()
    Layout(p)
    p.health:SetMinMaxValues(0, 100)
    p.health:SetValue(64)
    -- 6.33.7.1: Kombopunkte in der Vorschau, 3 von 5 - fuer jede Klasse,
    -- damit Farben und Form vorher zu sehen sind.
    if NP.DrawCombo then
        if NP.previewCombo == nil or NP.previewComboOf ~= p then
            NP.previewCombo, NP.previewComboOf = NP.NewComboRow(p), p
        end
        if S.comboPoints then NP.DrawCombo(NP.previewCombo, p, 3, 5) else NP.previewCombo:Hide() end
    end
    local kinds = { top = S.textTop, left = S.textLeft, right = S.textRight, center = S.textCenter }
    local sample = {
        name = "Kobold-Tunnelgräber", level = S.eliteMark and "14+" or "14",
        healthPercent = "64%", healthNumber = "1,2 Tsd", healthBoth = "1,2 Tsd  64%",
    }
    sample.levelName = sample.level .. "  " .. sample.name
    for slot, kind in pairs(kinds) do
        local fs = p.texts[slot]
        if kind == "none" then
            fs:Hide()
        else
            fs:SetText(sample[kind] or "")
            if kind == "level" and S.levelColor then
                fs:SetTextColor(1, 0.82, 0, 1)
            else
                fs:SetTextColor(1, 1, 1, 1)
            end
            fs:Show()
        end
    end
    -- Das Beispiel: ein DD bei 84 %, gefaerbt wie im Kampf - so zeigt die
    -- Vorschau, was "Warnen ab" und die Farben tun (6.10.3.4).
    local sample = NP.ThreatTint(0, NP.PREVIEW_THREAT, false, nil)
    local low = S.threatLow
    if S.threatText ~= "none" then
        p.threat:SetText(NP.PREVIEW_THREAT .. "%")
        if sample then p.threat:SetTextColor(sample.r, sample.g, sample.b, 1) else p.threat:SetTextColor(1, 1, 1, 1) end
        p.threat:Show()
    else
        p.threat:Hide()
    end
    -- Bedrohungsleiste und "Aggro: …" im Beispiel (6.9.0.8).
    if S.threatBar then
        p.threatBar:SetValue(NP.PREVIEW_THREAT)
        local c = sample or low
        K.PaintBar(p.threatBar, c.r, c.g, c.b)
        p.threatBar:Show()
    else
        p.threatBar:Hide()
    end
    if S.aggroName ~= "none" then
        p.aggro:SetText(WeintCodex.ColorText("textMuted", "Aggro:") .. " Tamsin")
        local mc = _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS.MAGE
        if mc then p.aggro:SetTextColor(mc.r, mc.g, mc.b, 1) else p.aggro:SetTextColor(1, 1, 1, 1) end
        p._aggroAt = nil
        NP.PlaceAggro(p)
        p.aggro:Show()
    else
        p.aggro:Hide()
    end
    local c = S.eliteColoring and S.elite or S.enemyInCombat
    -- Wie am Ziel im Kampf: Zielfarbe vor Bedrohungsfarbe vor Grundfarbe.
    if S.targetColorEnabled then c = S.target
    elseif S.threatColors and sample then c = sample end
    K.PaintBar(p.health, c.r, c.g, c.b)
    PaintBg(p, c.r, c.g, c.b)
    -- Die Vorschau zeigt die Plakette als Ziel: so sieht man, was die
    -- Einstellungen zu Leuchten, Marken und Rand tun.
    local style = S.targetStyle
    local glow = style == "glow" or style == "both"
    p.ring:SetShown(style == "ring" or style == "both")
    p.glow:SetShown(glow)
    p.glowWide:SetShown(glow)
    for _, m in ipairs(p.marks) do m:SetShown(glow) end
    -- Spur und Bewegung wie am Ziel: 64 % Leben, die Spur bei 78 %.
    p.trail:SetMinMaxValues(0, 100)
    p.trail:SetValue(S.damageTrail and 78 or 64)
    NP.Motion(p, true, glow)
    p:SetScale(S.targetScale / 100)
    if S.raidMarker ~= "none" then K.ShowRaidIndex(p.raid, 8) else p.raid:Hide() end
    if S.castEnabled then p.cast:ShowPreview(true) else p.cast:ShowPreview(false) end
    -- Questfortschritt und Symbole (Auren) im Beispiel.
    if S.questProgress then p.quest:SetText("3/8") p.quest:Show() else p.quest:Hide() end
    NP.PreviewAuras(p)
    NP.PreviewSides(p)
    -- 1.10.21.0: das Urteil der DoTs im Beispiel (seit 1.0.16.0 der Haken).
    local TD = WeintCodex.UITimeToDie
    if p.ttd and TD and TD.Ensure then
        local w = TD.Ensure(p)
        if S.ttdDots then
            w.bar:SetMinMaxValues(0, 1)
            w.bar:SetValue(1)
            w:Show()
        else
            w:Hide()
        end
        -- Restschaden im Beispiel: ein Fuenftel des Lebens.
        local m = S.ttdBar and TD.EnsureRest(p.health)
        if m then
            m.bar:SetWidth(S.width)
            m.bar:SetMinMaxValues(0, 100)
            m.bar:SetValue(20)
            m:Show()
        else
            TD.HideRest(p.health)
        end
    end
end


--------------------------------------------------
-- Kombopunkte an der Plakette des Ziels (6.33.6.0)
--------------------------------------------------
-- Eine Reihe fuer alle: sie haengt an der Plakette, die gerade das Ziel
-- ist. Ob die Klasse Punkte sammelt (Schurke; Druide nur als Katze) und
-- woher der Stand kommt, weiss schon der Zielrahmen (ui/unitframes.lua,
-- UF.UsesCombo/UF.ComboPoints, gemessen 6.29.19.0) - hier nur gelesen.
-- Der Stand darf geheim sein: jedes Segment ist ein Balken von i-1 bis i,
-- der Wert wird nur weitergereicht, nie verglichen.
NP.COMBO_H, NP.COMBO_GAP = 4, 2
local combo
function NP.NewComboRow(parent)
    local row = CreateFrame("Frame", nil, parent or UIParent)
    row:SetHeight(NP.COMBO_H)
    row.pips = {}
    row:Hide()
    return row
end

function NP.ComboRow()
    if combo then return combo end
    combo = NP.NewComboRow()
    NP.combo = combo
    return combo
end

function NP.ComboPlate()
    for _, p in pairs(plates) do
        if p._isTarget and p:IsShown() then return p end
    end
end

function NP.UpdateCombo()
    local UF = WeintCodex.UIUnitFrames
    local row = combo
    local p = S.comboPoints and UF and UF.UsesCombo and UF.UsesCombo() and NP.ComboPlate()
    if not p then if row then row:Hide() end return end
    local cur = UF.ComboPoints()
    if type(cur) == "nil" then if row then row:Hide() end return end
    local max = 5
    if _G.UnitPowerMax then
        local ok, m = pcall(_G.UnitPowerMax, "player", UF.CP_TYPE())
        m = ok and K.Plain(m) or nil
        if type(m) == "number" and m > 0 and m <= 10 then max = m end
    end
    row = NP.ComboRow()
    NP.DrawCombo(row, p, cur, max)
end

-- Wie viel Platz die Reihe unter einer Plakette braucht (0 = keiner).
function NP.ComboSpace(p)
    if not S.comboPoints or S.comboSide == "above" then return 0 end
    local UF = WeintCodex.UIUnitFrames
    if p ~= preview and not (UF and UF.UsesCombo and UF.UsesCombo()) then return 0 end
    return (S.comboHeight or 4) + (S.comboOffset or 3)
end

-- Eine Reihe an eine Plakette legen und fuellen (Ziel und Vorschau).
function NP.DrawCombo(row, p, cur, max)
    row:SetParent(p)
    row:ClearAllPoints()
    local h, gap, off = S.comboHeight or 4, S.comboGap or 2, S.comboOffset or 3
    row:SetHeight(h)
    if S.comboSide == "above" then
        row:SetPoint("BOTTOMLEFT", p.health, "TOPLEFT", 0, off)
        row:SetPoint("BOTTOMRIGHT", p.health, "TOPRIGHT", 0, off)
    else
        -- Unter der Bedrohungsleiste, nicht auf ihr.
        local tbh = S.threatBar and (S.threatBarHeight or 3) or 0
        local y = -off - (tbh > 0 and tbh + 1 or 0)
        row:SetPoint("TOPLEFT", p.health, "BOTTOMLEFT", 0, y)
        row:SetPoint("TOPRIGHT", p.health, "BOTTOMRIGHT", 0, y)
    end
    row:SetFrameLevel((K.Plain(p:GetFrameLevel()) or 5) + 3)
    local w = K.Plain(p.health:GetWidth())
    if type(w) ~= "number" or w <= 0 then w = defaults.width end
    local pw = (w - gap * (max - 1)) / max
    -- Farbe je Punkt: "steps" braucht den Stand als Zahl; ist er geheim,
    -- wird er nicht verglichen - dann jeder Punkt in seiner Farbe.
    local mode = S.comboMode or "steps"
    local plain = K.Plain(cur)
    if mode == "steps" and type(plain) ~= "number" then mode = "pips" end
    local dark = WeintCodex.GameColors.plateBg
    for i = 1, math.max(max, #row.pips) do
        local pip = row.pips[i]
        if i <= max then
            if not pip then
                pip = K.NewBar(row)
                pip._bg = pip:CreateTexture(nil, "BACKGROUND")
                pip._bg:SetAllPoints(pip)
                pip._border = K.Border(pip, 1, 0, 0, 0, 1, "BORDER")
                row.pips[i] = pip
            end
            local c
            if mode == "single" then c = S.comboColor
            elseif mode == "steps" then c = S["comboColor" .. math.max(1, math.min(5, math.floor(plain * 5 / max + 0.5)))]
            else c = S["comboColor" .. math.max(1, math.min(5, math.floor(i * 5 / max + 0.5)))] end
            c = c or K.ColorDefault("comboPoint")
            pip._bg:SetColorTexture(dark[1], dark[2], dark[3], S.comboEmpty and 0.6 or 0)
            pip._border:SetShown(S.comboEmpty and true or false)
            pip:SetMinMaxValues(i - 1, i)
            K.PaintBar(pip, c.r, c.g, c.b)
            pip:ClearAllPoints()
            pip:SetPoint("TOPLEFT", row, "TOPLEFT", (i - 1) * (pw + gap), 0)
            pip:SetSize(pw, h)
            pip:SetValue(cur)
            pip:Show()
        elseif pip then
            pip:Hide()
        end
    end
    row:Show()
end

local comboEvents = CreateFrame("Frame")
comboEvents:SetScript("OnEvent", WeintCodex.Measured("Plaketten", function(_, event, unit)
    if (event == "UNIT_POWER_UPDATE" or event == "UNIT_POWER_FREQUENT") and unit ~= "player" then return end
    -- Erst nach den Plaketten: die wissen nach PLAYER_TARGET_CHANGED/ADDED
    -- erst im selben Durchlauf, welche das Ziel ist.
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0, NP.UpdateCombo) else NP.UpdateCombo() end
end))
function NP.EnableCombo()
    for _, e in ipairs({ "PLAYER_TARGET_CHANGED", "UNIT_POWER_UPDATE", "UNIT_POWER_FREQUENT",
        "UPDATE_SHAPESHIFT_FORM", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_ENTERING_WORLD" }) do
        Register(comboEvents, e)
    end
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0, NP.UpdateCombo) end
end

-- 6.127.0.0 (/wcui speicher: "Neu bauen 108 KB/s" mitten im Kampf, wenn
-- mehr Gegner erscheinen als je zuvor): ein Vorrat wird ausserhalb des
-- Kampfes Stueck fuer Stueck vorgebaut. Die Kosten verschwinden nicht, sie
-- fallen nur in die Ruhe statt in den Kampf.
NP.PREWARM = 12
function NP.Prewarm()
    if not (_G.C_Timer and _G.C_Timer.After) then return end
    local function Step()
        if #pool >= NP.PREWARM then return end
        if not (_G.InCombatLockdown and _G.InCombatLockdown()) then
            local p = Build(hidden)
            p:Hide()
            p:SetParent(hidden)
            pool[#pool + 1] = p
        end
        _G.C_Timer.After(0.2, Step)
    end
    _G.C_Timer.After(2, Step)
end

--------------------------------------------------
-- Modul
--------------------------------------------------

-- 1.0.4.6 (Bild aus einem Dungeon, auch nach 1.0.4.5: Gruppenmitglieder
-- mit Balken und Stufe): in Instanzen sperrt das Spiel freundliche
-- Plaketten fuer Addons - was dort steht, ist die Plakette DES SPIELS, die
-- WeintCodex nicht bemalen darf. Das Spiel selbst kann sie auf den Namen
-- kuerzen (nameplateShowOnlyNames) - wie draussen. Gemerkt ueber das Profil
-- (Besitzer "nameplates"), mit der Oberflaeche aus kommt der alte Wert.
function NP.InstanceNames()
    local PF = WeintCodex.UIProfile
    if not (PF and PF.SetCVar) then return false end
    -- 1.0.5.1 (Bild: "so sollen sie auch im Dungeon aussehen" - Namen in
    -- Klassenfarbe): auch die Klassenfarbe stellt dort nur das Spiel.
    if S.friendlyClassColor then
        PF.SetCVar("ShowClassColorInFriendlyNameplate", "1", "nameplates")
    elseif PF.Release then
        pcall(PF.Release, "ShowClassColorInFriendlyNameplate")
    end
    if S.friendlyEnabled and not S.friendlyHealth then
        PF.SetCVar("nameplateShowOnlyNames", "1", "nameplates")
        return true
    end
    if PF.Release then pcall(PF.Release, "nameplateShowOnlyNames") end
    return false
end

local function Enable()
    NP.MigrateMotion()
    Resolve()
    for _, e in ipairs({
        "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "UNIT_FACTION",
        "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED", "RAID_TARGET_UPDATE",
        "QUEST_LOG_UPDATE", "UNIT_QUEST_LOG_CHANGED", "UPDATE_MOUSEOVER_UNIT", "UNIT_TARGET",
        "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST",
    }) do Register(events, e) end
    for e in pairs(UNIT_EVENTS) do Register(events, e) end
    for e in pairs(CAST_EVENTS) do Register(events, e) end
    events:SetScript("OnEvent", K.Measured("Plaketten", OnEvent))
    NP.EnableCombo()
    NP.Prewarm()
    K.AfterCombat(NP.InstanceNames)

    -- Plaketten, die beim Einschalten schon stehen (Neuladen mitten in
    -- der Welt), bekommen kein ADDED mehr.
    if _G.C_NamePlate and _G.C_NamePlate.GetNamePlates then
        for _, np in ipairs(_G.C_NamePlate.GetNamePlates() or {}) do
            local unit = np.namePlateUnitToken
                or (np.UnitFrame and np.UnitFrame.unit)
            if unit then Attach(unit) end
        end
    end
end

--------------------------------------------------
-- Modul aus: auch die Plaketten des Spiels aus? (6.29.20.0)
--------------------------------------------------
-- Ueber die Spieleinstellungen nameplateShowEnemies/-Friends, gemerkt
-- ueber ui/profile.lua (Besitzer "ui": mit der Oberflaeche aus kommt der
-- alte Wert zurueck). Wieder "zeigen" oder Modul wieder an: zurueck, wenn
-- noch unser Wert steht. Nur ausserhalb des Kampfes (geschuetzt).
NP.OFF_CVARS = { "nameplateShowEnemies", "nameplateShowFriends" }

-- 6.29.22.0: auch OHNE Oberflaeche (Spielerbericht: "Plaketten muessen
-- wirklich aus sein, wenn man sie abwaehlt und die UI nicht nutzt").
-- Dann ist der Schalter "Modul an" der Plaketten dieser Wahl zugeordnet
-- (ui/options.lua, offToggle) - die eigenen laufen ohne Oberflaeche nie.
function NP.WantHideGame()
    return not K.WantsActive(KEY) and K.Get(KEY, "offGamePlates") == "hide"
end

function NP.ApplyOff()
    local PF = WeintCodex.UIProfile
    if not PF then return false end
    if K.InCombat() then K.AfterCombat(NP.ApplyOff) return false end
    local hide = NP.WantHideGame()
    local applied = K.Get(KEY, "offHidden") == true
    if hide then
        -- Eigener Besitzer: haelt auch ohne Oberflaeche (PF.OwnerWants).
        for _, n in ipairs(NP.OFF_CVARS) do PF.SetCVar(n, "0", "npoff") end
        if not applied then K.Set(KEY, "offHidden", true) end
    elseif applied then
        for _, n in ipairs(NP.OFF_CVARS) do PF.Release(n) end
        K.Set(KEY, "offHidden", nil)
    end
    return hide
end

do
    local boot = CreateFrame("Frame")
    boot:RegisterEvent("PLAYER_LOGIN")
    boot:SetScript("OnEvent", WeintCodex.Measured("Plaketten", function() NP.ApplyOff() end))
end
K.Listen(function(kind, module, key)
    if kind == "setting" and module == KEY and (key == "offGamePlates" or key == "enabled") then NP.ApplyOff() end
    if kind == "setting" and module == "general" and key == "enabled" then NP.ApplyOff() end
end)

-- Farben aller Plaketten neu (NPC-Regeln geaendert).
function NP.RecolorAll()
    for _, p in pairs(plates) do UpdateColor(p) end
end

local function OnSetting()
    Resolve()
    K.AfterCombat(NP.InstanceNames)
    for unit, p in pairs(plates) do
        Layout(p)
        p._lgen, p._lfriendly = NP.layoutGen, p._friendly
        FullUpdate(p)
        -- Quelle der Symbole kann gewechselt haben: neu verteilen.
        if not p._friendly then
            p.auras:SetUnit((S.auraEnabled and S.auraSource == "own") and unit or nil)
            Suppress(p.nameplate, unit, p)
        end
    end
    NP.RefreshPreview()
    if NP.UpdateCombo then NP.UpdateCombo() end
end

local function CVarToggle(label, cvar, onValue, offValue, tooltip)
    return {
        type = "toggle", label = label, tooltip = tooltip,
        get = function() return GetCVar(cvar) == onValue end,
        set = function(on) SetCVar(cvar, on and onValue or offValue) end,
        disabled = function() return GetCVar(cvar) == nil end,
        disabledHint = "Diese Spieleinstellung kennt der Client nicht.",
    }
end

local SLOT_ITEMS = {
    { value = "none",          text = "Nichts" },
    { value = "name",          text = "Name" },
    { value = "levelName",     text = "Stufe und Name" },
    { value = "level",         text = "Stufe" },
    { value = "healthPercent", text = "Leben in %" },
    { value = "healthNumber",  text = "Leben als Zahl" },
    { value = "healthBoth",    text = "Leben: Zahl und %" },
}

local function pct(v) return string.format("%d %%", v) end
local function px(v) return string.format("%d px", v) end

-- "Name steht": eine Voreinstellung fuer die vier Textplaetze (Beta-Test:
-- "den Namen auch in die Plakette statt darueber setzen").
local NAME_PRESETS = {
    above  = { textTop = "name", textLeft = "level",     textCenter = "none", textRight = "healthPercent" },
    left   = { textTop = "none", textLeft = "levelName", textCenter = "none", textRight = "healthPercent" },
    center = { textTop = "none", textLeft = "level",     textCenter = "name", textRight = "healthPercent" },
}
local NAME_PLACES = {
    { value = "above",  text = "Über der Plakette" },
    { value = "left",   text = "Im Balken, links (mit Stufe)" },
    { value = "center", text = "Im Balken, mittig" },
    { value = "custom", text = "Eigene Belegung" },
}
function NP.NamePlace()
    for place, preset in pairs(NAME_PRESETS) do
        local same = true
        for k, v in pairs(preset) do
            if K.Get(KEY, k) ~= v then same = false break end
        end
        if same then return place end
    end
    return "custom"
end
function NP.SetNamePlace(place)
    local preset = NAME_PRESETS[place]
    if not preset then return end
    for k, v in pairs(preset) do K.Set(KEY, k, v) end
end

K.Register({
    key = KEY, group = "ui", order = 10,
    -- Ohne Oberflaeche schaltet "Modul an" die Plaketten des Spiels.
    offToggle = { key = "offGamePlates", on = "show", off = "hide", label = "Plaketten an" },
    title = "Namensplaketten",
    description = "Eigene Plaketten: Gegner mit Farben nach Lage, Stufe, Debuffs, Zauberbalken und Zielrahmen; Freunde als Name in Klassenfarbe.",
    defaults = defaults,
    Enable = Enable,
    OnSetting = OnSetting,
    preview = NP.CreatePreview,
    pages = {
        { key = "allgemein", label = "Allgemein", build = function(B)
            B:Section("Wenn dieses Modul aus ist")
            B:Row({ type = "dropdown", label = "Plaketten des Spiels", key = "offGamePlates", items = {
                        { value = "show", text = "Zeigen (wie das Spiel)" },
                        { value = "hide", text = "Ausblenden – gar keine Plaketten" } },
                    tooltip = "Schaltest du die Plaketten von WeintCodex aus, zeigt das Spiel seine eigenen. „Ausblenden“ schaltet auch die ab (Gegner und Freunde). Mit V bzw. Strg+V holst du sie im Spiel jederzeit zurück." },
                  { type = "empty" })
            B:Section("Größe")
            B:Row({ type = "slider", label = "Breite", key = "width", min = 80, max = 250, step = 1, format = px },
                  { type = "slider", label = "Höhe", key = "height", min = 6, max = 30, step = 1, format = px })
            B:Section("Ziel")
            B:Row({ type = "slider", label = "Größe des Ziels", key = "targetScale", min = 100, max = 150, step = 5, format = pct },
                  { type = "slider", label = "Deckkraft der anderen", key = "nonTargetAlpha", min = 30, max = 100, step = 5, format = pct,
                    tooltip = "Wie sichtbar die übrigen Plaketten sind, solange du ein Ziel hast." })
            B:Row({ type = "dropdown", label = "Ziel hervorheben", key = "targetStyle", items = {
                        { value = "glow", text = "Leuchten und Zielmarken" },
                        { value = "ring", text = "Weißer Rand" },
                        { value = "both", text = "Beides" },
                        { value = "none", text = "Gar nicht" } } },
                  { type = "toggle", label = "Maus hebt hervor", key = "hover",
                    description = "Die Plakette unter der Maus hellt auf und kommt nach vorn." })
            B:Section("Bewegung", "Nur am Ziel und bei Treffern – alle anderen Plaketten bleiben still.")
            B:Row({ type = "dropdown", label = "Bewegung", key = "motion", items = {
                        { value = "calm",   text = "Ruhig" },
                        { value = "lively", text = "Lebendig" },
                        { value = "custom", text = "Eigene (unter „Feineinstellungen“)" } },
                    description = "Ruhig: das Ziel leuchtet, aber nichts atmet, glänzt oder blitzt. Lebendig: Leuchten atmet, Glanz läuft, Treffer blitzen, Zielmarken bewegen sich." },
                  { type = "toggle", label = "Schadensspur", key = "damageTrail",
                    description = "Was ein Treffer nimmt, bleibt einen Moment hell stehen und schmilzt dann weg." })
            B:Row({ type = "toggle", label = "Weiche Balken", key = "smoothBars",
                    description = "Das Leben gleitet zum neuen Wert, statt zu springen – wenn der Client es kann." },
                  { type = "toggle", label = "Ziel: Kante in Klassenfarbe", key = "targetEdge" })
            B:Section("Spieleinstellungen",
                "Diese Schalter ändern die Einstellung des Spiels selbst und gelten deshalb auch ohne WeintCodex-Plaketten.")
            B:Row(CVarToggle("Plaketten stapeln", "nameplateMotion", "1", "0",
                    "An: Plaketten weichen einander aus. Aus: sie dürfen sich überlappen."),
                  CVarToggle("Gegnerische Begleiter", "nameplateShowEnemyPets", "1", "0"))
            B:Row(CVarToggle("Gegnerische Diener", "nameplateShowEnemyMinions", "1", "0"),
                  { type = "empty" })
            B:Advanced()
            B:Section("Bewegung einzeln", "Gilt nur mit „Bewegung: Eigene“.")
            local notCustom = function() return K.Get(KEY, "motion") ~= "custom" end
            local glowOff = function()
                local s = K.Get(KEY, "targetStyle")
                return notCustom() or (s ~= "glow" and s ~= "both")
            end
            B:Row({ type = "toggle", label = "Ziel: Leuchten atmet", key = "targetPulse", disabled = glowOff },
                  { type = "toggle", label = "Ziel: Glanz läuft über den Balken", key = "targetSheen", disabled = notCustom })
            B:Row({ type = "toggle", label = "Ziel: Treffer blitzt", key = "hitFlash", disabled = notCustom,
                    description = "Auch eine Heilung blitzt – ob das Leben sank oder stieg, verrät der Client nicht." },
                  { type = "toggle", label = "Zielmarken bewegen sich", key = "markMotion", disabled = glowOff })
            B:Section("Hinrichtungsmarke",
                "Ein fester Strich im Balken zeigt, ab wann Fähigkeiten wie Hinrichten wirken.")
            B:Row({ type = "toggle", label = "Anzeigen", key = "executeMark" },
                  { type = "slider", label = "Bei", key = "executeAt", min = 5, max = 50, step = 5, format = pct,
                    disabled = function() return not K.Get(KEY, "executeMark") end })
            B:Section("Fläche")
            B:Row({ type = "toggle", label = "Weicher Schatten", key = "shadow" },
                  { type = "toggle", label = "Grund in der Gegnerfarbe", key = "tintedBg",
                    description = "Fehlendes Leben dunkel in der Farbe des Balkens statt schwarz." })
            B:Row({ type = "toggle", label = "Rand anzeigen", key = "showBorder" },
                  { type = "color", label = "Randfarbe", key = "borderColor",
                    disabled = function() return not K.Get(KEY, "showBorder") end })
            B:Row({ type = "color", label = "Hintergrund", key = "bgColor" }, { type = "empty" })
        end },
        { key = "farben", label = "Aggro & Farben", build = function(B)
            B:Section("Bedrohung",
                "Ob du Tank bist, liest WeintCodex aus der zugewiesenen Gruppenrolle. Ohne zugewiesene Rolle gelten die Farben für Schaden und Heilung.")
            B:Row({ type = "toggle", label = "Bedrohungsfarben", key = "threatColors",
                    description = "Der Lebensbalken nimmt die Farbe der Lage an, sobald sie zählt – dieselbe wie Leiste und Prozentzahl (Farben unten)." },
                  { type = "dropdown", label = "Bedrohung in %", key = "threatText", items = {
                        { value = "right",   text = "Rechts neben dem Balken" },
                        { value = "topleft", text = "Oben links" },
                        { value = "none",    text = "Aus" } },
                    description = "Deine Bedrohung auf diesem Gegner; 100 % heißt: du hast die Aggro. Nur im Kampf und solange du auf seiner Liste stehst." })
            B:Section("Name unter der Plakette",
                "Zeigt in einer Gruppe, wer den Gegner gerade hält („Aggro: Lena“). „Nur bei Fehlern“: wenn jemand ohne Tankrolle ihn hält; ohne zugewiesene Rollen immer.")
            B:Row({ type = "dropdown", label = "Aggro-Halter anzeigen", key = "aggroName", items = {
                        { value = "problem", text = "Nur bei Fehlern (nicht beim Tank)" },
                        { value = "always",  text = "Immer" },
                        { value = "none",    text = "Nie" } } },
                  { type = "empty" })
            local noBar = function() return not K.Get(KEY, "threatBar") end
            B:Section("Bedrohungsleiste", "Dünne Leiste unter dem Leben: voll heißt, du ziehst die Aggro.")
            B:Row({ type = "toggle", label = "Bedrohungsleiste", key = "threatBar" },
                  { type = "slider", label = "Höhe der Leiste", key = "threatBarHeight", min = 2, max = 6, step = 1,
                    format = function(v) return string.format("%d px", v) end, disabled = noBar })
            B:Row({ type = "slider", label = "Warnen ab", key = "threatWarn", min = 50, max = 100, step = 5,
                    format = function(v) return string.format("%d %%", v) end,
                    description = "Ab hier „kurz davor“: als DD deine Bedrohung, als Tank die des Nächsten. Gilt für Leiste, Prozentzahl und Lebensbalken." },
                  { type = "toggle", label = "Auch allein zeigen", key = "threatSolo",
                    description = "Ohne Gruppe und Begleiter hast du die Aggro immer (100 %) – deshalb ab Werk aus. An: Leiste und Farben auch dann." })
            B:Row({ type = "toggle", label = "Als Tank: den Nächsten zeigen", key = "tankLead",
                    description = "An: die Leiste zeigt, wie nah der Nächste an deiner Aggro ist. Aus: deine eigene Bedrohung – als Tank meist voll." },
                  { type = "empty" })
            local noThreat = function() return not (K.Get(KEY, "threatColors") or K.Get(KEY, "threatBar") or K.Get(KEY, "threatText") ~= "none") end
            B:Section("Farben der Bedrohung", "Für Leiste, Prozentzahl und – mit Bedrohungsfarben – den Lebensbalken.")
            B:Row({ type = "color", label = "Aggro gezogen", key = "dpsAggro", disabled = noThreat },
                  { type = "color", label = "Kurz davor", key = "dpsNear", disabled = noThreat })
            B:Row({ type = "color", label = "Tank: hält die Aggro", key = "tankAggro", disabled = noThreat },
                  { type = "color", label = "Tank: der Nächste ist nah", key = "tankLosing", disabled = noThreat })
            B:Row({ type = "color", label = "Weit weg (nur Leiste)", key = "threatLow", disabled = noBar },
                  { type = "color", label = "Geht noch (nur Leiste)", key = "threatOk", disabled = noBar })
            B:Advanced()
            B:Section("Bedrohungsleiste fein")
            B:Row({ type = "slider", label = "Grün ab", key = "threatOkAt", min = 10, max = 95, step = 5,
                    format = function(v) return string.format("%d %%", v) end, disabled = noBar,
                    description = "Darunter grau (hervorragend), darüber grün (geht noch)." },
                  { type = "slider", label = "Gelb ab", key = "threatYellowAt", min = 20, max = 100, step = 5,
                    format = function(v) return string.format("%d %%", v) end, disabled = noBar })
            B:Row({ type = "slider", label = "Rot ab", key = "threatRedAt", min = 30, max = 100, step = 5,
                    format = function(v) return string.format("%d %%", v) end, disabled = noBar,
                    description = "Mit Aggro immer rot. Gilt für die Leiste; der Lebensbalken folgt „Warnen ab“." },
                  { type = "empty" })
            B:Section("Gegner")
            B:Row({ type = "color", label = "Feind im Kampf", key = "enemyInCombat" },
                  { type = "color", label = "Feind außerhalb des Kampfes", key = "hostile",
                    disabled = function() return not K.Get(KEY, "darkenOOC") end })
            B:Row({ type = "toggle", label = "Feinde außer Kampf abdunkeln", key = "darkenOOC",
                    description = "Wer (noch) nicht kämpft, trägt die dunklere Farbe." },
                  { type = "color", label = "Neutral", key = "neutral" })
            B:Row({ type = "color", label = "Von anderen markiert", key = "tapped" },
                  { type = "color", label = "Boss", key = "boss" })
            B:Row({ type = "toggle", label = "Elite eigens färben", key = "eliteColoring" },
                  { type = "color", label = "Elite", key = "elite",
                    disabled = function() return not K.Get(KEY, "eliteColoring") end })
            B:Row({ type = "toggle", label = "Spieler in Klassenfarbe", key = "classColorPlayers" },
                  { type = "empty" })
            B:Section("Ziel und Fokus")
            B:Row({ type = "toggle", label = "Fokus eigens färben", key = "focusColorEnabled" },
                  { type = "color", label = "Fokus", key = "focus",
                    disabled = function() return not K.Get(KEY, "focusColorEnabled") end })
            B:Row({ type = "toggle", label = "Ziel eigens färben", key = "targetColorEnabled" },
                  { type = "color", label = "Ziel", key = "target",
                    disabled = function() return not K.Get(KEY, "targetColorEnabled") end })
        end },
        { key = "texte", label = "Texte", build = function(B)
            B:Section("Name")
            B:Row({ type = "dropdown", label = "Name steht", items = NAME_PLACES,
                    get = NP.NamePlace, set = NP.SetNamePlace,
                    description = "Stellt die Textplätze unten passend ein; dort lässt sich alles weiter einzeln belegen." },
                  { type = "empty" })
            B:Section("Reichen meine DoTs?", "Nur für dich sichtbar, nichts wird markiert oder gesendet. Haken: deine laufenden DoTs töten das Ziel, auch wenn du nichts mehr tust. Kreuz: noch nicht. Geschätzt aus der Zauberbeschreibung, ohne Kritische und Talente.")
            B:Row({ type = "toggle", label = "Haken oder Kreuz anzeigen", key = "ttdDots",
                    description = "Rechts neben dem Balken, sobald einer deiner DoTs auf dem Gegner läuft. Das Spiel vergleicht selbst – das Leben von Gegnern bleibt im Kampf geheim." },
                  { type = "toggle", label = "Restschaden auf dem Lebensbalken", key = "ttdBar",
                    description = "Ein heller Abschnitt am Ende des Lebens: so viel nehmen deine laufenden DoTs noch. Liegt er über dem ganzen Leben, reichen sie." })
            B:Row({ type = "toggle", label = "Nur am Ziel", key = "ttdTargetOnly",
                    disabled = function() return not (K.Get(KEY, "ttdDots") or K.Get(KEY, "ttdBar")) end },
                  { type = "empty" })
            B:Advanced()
            B:Section("Textplätze")
            B:Row({ type = "dropdown", label = "Oben", key = "textTop", items = SLOT_ITEMS },
                  { type = "dropdown", label = "Mitte", key = "textCenter", items = SLOT_ITEMS })
            B:Row({ type = "dropdown", label = "Links", key = "textLeft", items = SLOT_ITEMS },
                  { type = "dropdown", label = "Rechts", key = "textRight", items = SLOT_ITEMS })
            B:Row({ type = "slider", label = "Schriftgröße oben", key = "nameSize", min = 8, max = 18, step = 1, format = px },
                  { type = "slider", label = "Schriftgröße im Balken", key = "textSize", min = 7, max = 16, step = 1, format = px })
            B:Section("Stufe")
            B:Row({ type = "toggle", label = "Stufe nach Schwierigkeit färben", key = "levelColor" },
                  { type = "toggle", label = "Elite mit + kennzeichnen", key = "eliteMark" })
            B:Row({ type = "toggle", label = "Elite mit goldenem Rahmen", key = "eliteFrame",
                    description = "Rahmen und Drache um die Plakette – gold für Elite, rot für Bosse. Bleibt auch im Kampf." },
                  { type = "toggle", label = "PvP-Markierung zeigen", key = "pvpMark",
                    description = "Rotes „PvP“ unter Spielern, die für PvP markiert sind." })
            B:Section("Schlachtzugsmarkierung")
            B:Row({ type = "dropdown", label = "Position", key = "raidMarker", items = {
                        { value = "topright", text = "Oben rechts" },
                        { value = "top",      text = "Über dem Namen" },
                        { value = "left",     text = "Links" },
                        { value = "right",    text = "Rechts" },
                        { value = "none",     text = "Aus" } } },
                  { type = "slider", label = "Größe", key = "raidMarkerSize", min = 12, max = 40, step = 1, format = px,
                    disabled = function() return K.Get(KEY, "raidMarker") == "none" end })
            B:Row({ type = "toggle", label = "In der Farbe der Markierung", key = "raidMarkColor",
                    disabled = function() return K.Get(KEY, "raidMarker") == "none" end,
                    description = "Markierte Gegner: Lebensbalken in der Farbe ihrer Markierung (Stern gelb, Kreis orange, Totenkopf weiß …) und ein Schein hinter dem Symbol. Nennt das Spiel die Markierung im Kampf nur verschlüsselt, bleibt die gewohnte Farbe." },
                  { type = "empty" })
        end },
        { key = "auren", label = "Auren", build = function(B)
            local off = function() return not K.Get(KEY, "auraEnabled") end
            local own = function() return off() or K.Get(KEY, "auraSource") ~= "own" end
            B:Section("Debuffs über der Plakette")
            B:Row({ type = "dropdown", label = "Symbole", key = "auraSource", disabled = off, items = {
                        { value = "game", text = "Die des Spiels (verlässlich)" },
                        { value = "own",  text = "Eigene von WeintCodex" } } },
                  { type = "slider", label = "Größe der Symbole des Spiels", key = "gameAuraScale", min = 60, max = 250, step = 5,
                    format = pct, disabled = function() return off() or K.Get(KEY, "auraSource") ~= "game" end })
            B:Note("„Die des Spiels“ zeigt die Debuff-Symbole der Plakette des Spiels an ihrem Platz über der WeintCodex-Plakette – das Spiel pflegt sie selbst, WeintCodex blendet nur den Rest der Spielplakette aus. Die eigenen Symbole (mit Restzeit oben links) zeigten im Beta-Client bisher keine Debuffs; sie bleiben wählbar, bis klar ist, woran es liegt.")
            B:Row({ type = "toggle", label = "Debuffs anzeigen", key = "auraEnabled" },
                  { type = "toggle", label = "Nur meine", key = "auraOnlyMine", disabled = own,
                    description = "Aus: alle Debuffs, auch die anderer Spieler (nur eigene Symbole)." })
            B:Row({ type = "slider", label = "Symbolgröße", key = "auraSize", min = 14, max = 56, step = 1, format = px, disabled = own },
                  { type = "slider", label = "Höchstens", key = "auraMax", min = 1, max = 10, step = 1,
                    format = function(v) return tostring(v) end, disabled = own })
            B:Row({ type = "toggle", label = "Restzeit am Symbol", key = "auraTimer", disabled = own,
                    description = "Die verbleibenden Sekunden oben links." },
                  { type = "dropdown", label = "Ausrichtung", key = "auraAlign", disabled = off, items = {
                        { value = "left",   text = "Links" },
                        { value = "center", text = "Mittig" },
                        { value = "right",  text = "Rechts" } },
                    description = "Bei den Symbolen des Spiels ein Versuch: ob es klappt, sagt /wcui auren." })
            B:Section("Quests")
            B:Row({ type = "toggle", label = "Questfortschritt neben dem Namen", key = "questProgress",
                    description = "„8/10“, wenn der Gegner zu einer deiner Quests gehört. Nicht in Dungeons." },
                  { type = "empty" })
            B:Note("Auf dem neuen Client liest das Spiel die Auren selbst und reicht sie an die Plakette – WeintCodex sieht sie dabei nicht. Deshalb gibt es hier keine Liste einzelner Zauber zum Ein- und Ausblenden.")
            B:Advanced()
            B:Section("Zustand",
                "Gilt für alle Auren: Plaketten, Zielrahmen, Gruppe. Wirkt sofort. Erscheinen keine Debuffs, hier den anderen Weg wählen und mit einem Gegner als Ziel /wcui auren eingeben – die Zeilen im Chat sagen, woran es liegt.")
            B:Row({ type = "dropdown", label = "Weg", items = {
                        { value = "auto",   text = "Automatisch" },
                        { value = "engine", text = "Container des Spiels" },
                        { value = "legacy", text = "Selbst lesen (alter Weg)" } },
                    get = function() return WeintCodex.UIAuras.mode end,
                    set = function(v) WeintCodex.UIAuras.SetMode(v) end },
                  { type = "empty" })
            B:Note(WeintCodex.UIAuras.StatusText())
        end },
        { key = "freundlich", label = "Freundlich", build = function(B)
            local off = function() return not K.Get(KEY, "friendlyEnabled") end
            B:Section("Freundliche Plaketten",
                "In Dungeons und Schlachtzügen sperrt das Spiel freundliche Plaketten für Addons – dort bleiben die des Spiels.")
            B:Row({ type = "toggle", label = "WeintCodex-Plaketten auch für Freunde", key = "friendlyEnabled" },
                  { type = "toggle", label = "Mit Lebensbalken", key = "friendlyHealth", disabled = off,
                    description = "Aus: nur der Name." })
            B:Row({ type = "toggle", label = "Spieler in Klassenfarbe", key = "friendlyClassColor", disabled = off },
                  { type = "color", label = "Farbe sonst", key = "friendlyColor", disabled = off })
            B:Row({ type = "slider", label = "Schriftgröße", key = "friendlyNameSize", min = 8, max = 20, step = 1, format = px, disabled = off },
                  { type = "empty" })
            B:Row(CVarToggle("Freundliche Spieler zeigen", "nameplateShowFriends", "1", "0"),
                  CVarToggle("Freundliche NPCs zeigen", "nameplateShowFriendlyNPCs", "1", "0"))
        end },
        { key = "kombo", label = "Kombopunkte", build = function(B)
            local off = function() return not K.Get(KEY, "comboPoints") end
            B:Section("Kombopunkte")
            B:Row({ type = "toggle", label = "Kombopunkte am Ziel", key = "comboPoints",
                    description = "An der Plakette deines Ziels – nur beim Schurken und beim Druiden in Katzengestalt." },
                  { type = "dropdown", label = "Färbung", key = "comboMode", disabled = off, items = {
                        { value = "steps",  text = "Alle in der Farbe des Stands" },
                        { value = "pips",   text = "Jeder Punkt eigene Farbe" },
                        { value = "single", text = "Eine Farbe" } } })
            B:Note("„Farbe des Stands“: bei 3 von 5 leuchten alle drei in der Farbe für 3 – so siehst du auf einen Blick, wann sich ein Finisher lohnt. Gibt der Client den Stand im Kampf nur verdeckt heraus, fällt die Anzeige auf „Jeder Punkt eigene Farbe“ zurück.")
            B:Section("Farben")
            B:Row({ type = "color", label = "1 von 5", key = "comboColor1", disabled = off },
                  { type = "color", label = "2 von 5", key = "comboColor2", disabled = off })
            B:Row({ type = "color", label = "3 von 5", key = "comboColor3", disabled = off },
                  { type = "color", label = "4 von 5", key = "comboColor4", disabled = off })
            B:Row({ type = "color", label = "5 von 5", key = "comboColor5", disabled = off },
                  { type = "color", label = "Eine Farbe", key = "comboColor",
                    disabled = function() return off() or K.Get(KEY, "comboMode") ~= "single" end })
            B:Section("Form")
            B:Row({ type = "slider", label = "Höhe", key = "comboHeight", min = 2, max = 12, step = 1, disabled = off,
                    format = function(v) return v .. " px" end },
                  { type = "slider", label = "Abstand zwischen den Punkten", key = "comboGap", min = 0, max = 8, step = 1,
                    disabled = off, format = function(v) return v .. " px" end })
            B:Row({ type = "dropdown", label = "Lage", key = "comboSide", disabled = off, items = {
                        { value = "below", text = "Unter der Plakette" },
                        { value = "above", text = "Über der Plakette" } } },
                  { type = "slider", label = "Abstand zur Plakette", key = "comboOffset", min = 0, max = 20, step = 1,
                    disabled = off, format = function(v) return v .. " px" end })
            B:Row({ type = "toggle", label = "Leere Plätze zeigen", key = "comboEmpty", disabled = off,
                    description = "Dunkle Felder für noch fehlende Punkte – aus: nur die gesammelten." },
                  { type = "empty" })
        end },
        { key = "zauber", label = "Zauberbalken", build = function(B)
            local off = function() return not K.Get(KEY, "castEnabled") end
            B:Section("Zauberbalken")
            B:Row({ type = "toggle", label = "Zauberbalken anzeigen", key = "castEnabled" },
                  { type = "slider", label = "Höhe", key = "castHeight", min = 8, max = 30, step = 1, format = px, disabled = off })
            B:Row({ type = "toggle", label = "Zaubersymbol", key = "castIcon", disabled = off },
                  { type = "toggle", label = "Restzeit", key = "castTimer", disabled = off })
            B:Row({ type = "toggle", label = "Ziel des Zaubers", key = "castTarget", disabled = off,
                    description = "Rechts im Balken, auf wen der Gegner zaubert – „Dich“ in Rot, Spieler in Klassenfarbe." },
                  { type = "empty" })
            B:Advanced()
            B:Section("Unterbrechen")
            B:Row({ type = "color", label = "Unterbrechbar", key = "castColor", disabled = off },
                  { type = "color", label = "Nicht unterbrechbar", key = "castLocked", disabled = off })
            B:Row({ type = "toggle", label = "Rahmen, wenn nicht unterbrechbar", key = "castShield", disabled = off,
                    description = "Ein heller Rand zusätzlich zur Farbe." },
                  { type = "empty" })
        end },
    },
})

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/nameplates.lua", function() return { S = S, parked = parked, dimmed = dimmed, partsOf = partsOf, inPlace = inPlace, dimHooked = dimHooked, movedList = movedList, objectPlates = objectPlates, byPlate = byPlate, SLOTS = SLOTS, TEXT_KEYS = TEXT_KEYS, questCache = questCache, RAID_UNITS = RAID_UNITS } end)
