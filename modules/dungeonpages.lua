--------------------------------------------------
-- WeintCodex :: Dungeons
--
-- NEUNUNDZWANZIG INSTANZEN, DREI EBENEN, EINE SEITE.
--
-- Die Seite kennt zwei Zustaende und drei Ebenen. Die Ebenen stehen
-- immer in derselben Reihenfolge, und keine davon ist dekorativ:
--
--   1. DIE KOPFKARTE, und sie ist der Einstieg und nicht die erste
--      von drei gleichen Flaechen. Zwei Zonen: oben die
--      Kennzeichnung (Classic oder Forever), der Name in der Serife
--      - gross genug, dass er die Seite anfuehrt -, der Themensatz
--      in der ruhigen Kursiven, und zwar in einer SPALTE und nicht
--      ueber die ganze Breite; die Flaeche rechts daneben traegt
--      stattdessen einen Verlauf, der nach hinten hin violett
--      anlaeuft. Das ist die Stelle, an der in jeder Vorlage ein
--      Dungeonbild steht - es gibt keines (siehe unten), und Licht
--      ist das, was dieses Addon an dieser Stelle ehrlich zeichnen
--      kann. Unten, auf einem dunkleren Sockel und unter einer
--      Haarlinie, das TATSACHENBAND: jede Auskunft eine eigene
--      Spalte (Wert oben, Rubrik darunter: Gebiet, Stufen, Spieler,
--      Bosse), und ganz rechts aussen, fuer sich, die eine Zelle,
--      die nicht vom Dungeon kommt, sondern von der eigenen Figur -
--      ob die Stufe passt. Bis 5.2.0.4 waren das vier verstreute
--      Flaechen, bis 5.2.0.5 eine umbrechende Satzzeile. Wie viele
--      Spalten in eine Zeile des Bandes passen, ist gerechnet wie
--      die Spaltenzahl des Bossrasters.
--   2. DIE BOSSE, als Raster aus Karten - nicht als Kette aus
--      Pillen und nicht als Zeile in einem Rahmen. Eine Pillenzeile
--      liest sich wie eine zweite Navigation, eine Zeile Text in
--      einem Rahmen wie ein Eingabefeld; eine Karte mit Nummer
--      oben, Namen unten auf einem dunkleren Sockel und einem
--      Kennzeichen daneben liest sich wie das, was sie ist: der
--      Inhalt des Dungeons. Dieser Abschnitt ist der schwerste der
--      Seite, und das ist Absicht - eine Rubrik mit Linie fuehrt
--      ihn an, das Raster darunter nimmt den Platz, den es braucht.
--      Wie viele Spalten es bekommt, entscheidet die WIRKLICHE
--      Breite und der laengste Name der gezeigten Liste
--      (GridLayout) - drei, wo sie passen, sonst zwei, sonst eine;
--      wie hoch eine Karte wird, entscheidet der Platz, den die
--      Seite uebrig hat (GridCardHeight). Grosse Instanzen zeigen
--      ihre Fluegel als Reiter darueber, einen Fluegel zur Zeit, so
--      verliert kein Fluegel einen Boss.
--   3. DIE KONTEXTKARTE, nachrangig, nie leer und nie hoeher als
--      ihr Inhalt. Ohne Boss traegt
--      sie ZWEI Spalten nebeneinander - BESONDERHEITEN (Fluegel,
--      beschwoerbare Bosse, optionale Bosse, unbekannte Reihenfolge,
--      unvollstaendige Liste, Classic-Herkunft: alles abgeleitet,
--      nichts erfunden) und AUFSTELLUNG (Rollen, Plaetze, Baeume) -
--      und darunter, wo die Seite in voller Breite steht und der
--      Detailbereich rechts also fehlt, die Herkunft der Bossliste
--      als schmale Fusszeile. Mit Boss traegt sie ihn: der Name in
--      der Serife, die Notiz als Aufschlag in der Kursiven, dann wo
--      er steht, wie er kommt, was die Rollen tun, mit einem Weg
--      zurueck zur Uebersicht im Kartenkopf. Sie ist die eine
--      Flaeche, die rollen darf - was der Bot je Rolle schickt,
--      weiss niemand vorher, und gekuerzt wird hier nichts. Eine
--      MINDESTHOEHE hat sie nicht mehr: passt ihr Inhalt, ist sie
--      genau so hoch wie er, und der Rest der Seite bleibt leer
--      statt aufgeblasen.
--
-- ZWEI ZUSTAENDE, EINE STRUKTUR. Ein Klick auf eine Bosskarte
-- ersetzt die Uebersicht NICHT: das Raster bleibt stehen, die
-- angeklickte Karte traegt den Akzentbalken, und die Kontextkarte
-- darunter wechselt ihren Inhalt. Wer wissen will, wo er ist, muss
-- dafuer nichts zuklappen.
--
-- WAS ES HIER NICHT MEHR GIBT: den Wegweiser "Ein Klick auf einen
-- Boss zeigt ihn hier". Er stand im Kopf einer Karte, die ohne Boss
-- nichts anderes zu sagen hatte, und beschrieb damit vor allem ihre
-- eigene Leere. Eine Karte, die Aufstellung UND Herkunft traegt,
-- braucht keine Bedienungsanleitung.
--
-- Die Spalte links fuehrt nur Dungeons, nach Stufenabschnitt.
--
-- DER DETAILBEREICH RECHTS bleibt, was er seit 5.2.0.3 ist: derselbe
-- Kontextbereich wie auf der Schlachtzugseite (Kennzahlen, Herkunft
-- der Bossliste) - aber NICHT bedingungslos. Er braucht 420 px, die
-- dem Raster fehlen. Die Seite zeichnet sich zuerst mit Bereich,
-- misst sich selbst gegen ihr eigenes Budget und faellt bei
-- Ueberlauf auf die volle Breite ohne Bereich zurueck (siehe
-- DrawDungeon/DrawDungeonAt). Welche Dungeons das trifft, steht
-- nirgends als Name im Code - es ist eine Folge des Bestands.
--
-- DASS SICH DAS WIE DIE SCHLACHTZUGSEITE ANFUEHLT, IST DER PUNKT,
-- und es ist keine Behauptung, sondern dieselben Bausteine:
-- derselbe Seitenkopf (WeintCodex.PageHead), derselbe rechte
-- Detailbereich (Navigation.SetInspector), dieselbe Listenspalte mit
-- derselben zweiten Zeile (Navigation.BuildSidebar), derselbe Rahmen
-- fuer Anklickbares (WeintCodex.DrawBorder aus core/ui.lua, mit dem
-- auch Chip und Knopf umrandet sind). Wo der Dungeonbereich etwas
-- anders macht - keine gespeicherte ID, keine Bosse in der Spalte,
-- eine rollende Karte statt einer Liste -, steht der Grund daneben.
-- Eine zweite Oberflaechensprache ist es nicht.
--
-- WAS SICH NICHT GEAENDERT HAT, weil es keine Frage der Form ist:
--
--   * DIE HERKUNFT STEHT DRAN. Eine Bossliste aus einem Forenbericht
--     sieht auf einer Oberflaeche genauso aus wie eine aus dem
--     Handbuch - es sei denn, die Oberflaeche sagt den Unterschied.
--     Er steht als Vorsatz an der Rubrik ueber dem Raster, und wer
--     ihn ueberfaehrt, liest, warum.
--   * KEINE ERFUNDENE TAKTIK. Was eine Rolle an einem Kampf tut,
--     kommt vom Discord-Bot oder gar nicht.
--   * KEINE PULLNUMMER OHNE REIHENFOLGE. `orderKnown = false` heisst:
--     die Karten tragen keine Zahl.
--   * KEINE KARTENBILDER. Siehe unten.
--   * KEINE GESPEICHERTE ID. Fuenfergruppen haben keinen Lockout.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.DungeonPages = {}

local C = WeintCodex.Colors
local D = WeintCodex.DungeonData
local S = WeintCodex.Sources
local M = WeintCodex.Metrics

local page           = nil
local rows           = {}
local selectedId     = nil
local selectedBoss   = nil
local selectedWing   = nil
-- Design 12/2026 (Kompendium, Inventur A8): Reiter statt einer langen
-- Seite. "bosse" | "quests" | "beute" | "karte"; zurueck auf "bosse" bei
-- jedem Wechsel des Dungeons.
local selectedTab    = "bosse"
local openBracket    = 1
local showSummons    = false
local building       = false
local inspectorShown = false

-- Was das zuletzt gezeichnete Raster geworden ist. DrawDungeon liest
-- beides, um zu entscheiden, ob die Seite den Detailbereich rechts
-- behalten darf (siehe dort).
local gridCols       = 0
local gridLongest    = 0

-- Welche Karte welches Bild traegt. Eine NEBENTABELLE und kein Feld
-- auf der Karte: die Client-Attrappe des Prueflaufs beantwortet jeden
-- unbekannten Feldzugriff mit einer Funktion, ein `card.WCArt` waere
-- dort also nie nil und die Abfrage "hat diese Karte ein Bild?"
-- immer wahr. Was hier drinsteht, hat jemand hineingeschrieben.
local cardArt = {}

local function ClearRows()
    WeintCodex.DungeonPages.tabStrip = nil
    for _, row in ipairs(rows) do row:Hide() end
    wipe(rows)
    wipe(cardArt)
end

--------------------------------------------------
-- Masse
--------------------------------------------------

local PAD_X, PAD_Y, GAP = M.PAD_X, M.PAD_Y, M.GAP

local CARD_PAD      = 16    -- Innenabstand der Kontextkarte
local BAR_W         = 10    -- schlanke Bildlaufleiste in der Karte
local SECTION_H     = 26    -- Rubrikzeile "Bosse" samt Abschnittslinie
local MIN_DETAIL_H  = 120   -- weniger Karte als das ist keine, sondern ein Schlitz
local CARD_ROOM     = 168   -- soviel laesst das Raster der Karte, wenn es kann
local CARD_GAP      = 14    -- Raster -> Kontextkarte

-- DAS BOSSRASTER. Eine Karte traegt bis zu drei Auskuenfte: die
-- Nummer (nur bei bekannter Reihenfolge), den Namen und ein
-- Kennzeichen. Nummer und Kennzeichen teilen sich eine Kopfzeile;
-- traegt in der ganzen gezeigten Liste keine Karte eine davon, faellt
-- die Zeile weg und die Karte wird flach - eine reservierte Zeile,
-- die nirgends etwas enthaelt, ist Luft, die wie ein Fehler aussieht.
--
-- WIE HOCH SIE WIRD, IST GERECHNET WIE DIE SPALTENZAHL - und die
-- Rechnung steht in GridCardHeight. Die hohe Karte (66 px) ist die
-- gemeinte: Nummer oben, Name unten auf einem dunkleren Sockel,
-- dazwischen Luft - das ist der Unterschied zwischen einer Karte und
-- einem breiten Knopf. Im breiten Fenster waechst sie mit der Breite
-- mit, hoechstens aber bis BOSS_H_WIDE. Sie gilt aber nur, wo die
-- Seite sie hergibt: ein Dungeon mit vierzehn Bossen fuellt im
-- kleinsten Fenster fuenf Rasterzeilen, und fuenf hohe Zeilen liessen
-- der Kontextkarte darunter einen Schlitz. Dann faellt das Raster auf
-- die mittlere Hoehe (46 px) zurueck - dieselbe Karte, nur enger, und
-- keine verlorene Auskunft. Die flache (34 px) steht weiter fuer die
-- Listen ohne Nummer und ohne Kennzeichen, die also gar keine
-- Kopfzeile haetten.
local BOSS_H_TALL   = 66    -- Karte mit Kopfzeile und Namenssockel
local BOSS_H_MED    = 46    -- dieselbe Karte, enger gesetzt
local BOSS_H_FLAT   = 34    -- Karte ohne Kopfzeile
local BOSS_H_WIDE   = 104   -- soviel, aber nicht mehr, darf sie mitwachsen
local BOSS_ASPECT   = 0.30  -- Hoehe aus Breite (siehe GridCardHeight)
local BOSS_GAP_X    = 12
local BOSS_GAP_Y    = 10
local BOSS_MIN_W    = 150   -- schmaler ist keine Karte mehr, sondern eine Pille
local BOSS_COLS     = 3     -- mehr als drei Spalten waeren wieder eine Kette
local BOSS_NAME     = 14    -- Name auf der hohen Karte, in der Serife
local BOSS_NAME_MED = 12    -- Name auf der engen Karte, in der Grotesk
local BOSS_FIT      = 12    -- womit die Spaltenzahl rechnet (siehe GridLayout)

-- WIE HELL EIN BILD STEHEN DARF. Nicht heller, denn darauf steht
-- Text; und beim Ueberfahren nur eine Spur heller, weil der Hover
-- dieses Addons eine Stufe ist und kein Aufblitzen - dieselbe
-- Zurueckhaltung wie bei surface3 gegenueber der ruhenden Flaeche.
local ART_DIM       = 0.92   -- Bosskarte, ruhend und ausgewaehlt
local ART_DIM_HOVER = 1.0    -- Bosskarte, ueberfahren
local ART_DIM_HERO  = 0.72   -- Kopfkarte: darauf stehen vier Zeilen

-- Im Kopf der Kontextkarte steht dasselbe Motiv noch einmal, und es
-- reicht ein Stueck UNTER den Kopf hinaus: ein Band, das genau am
-- Titel endet, waere bei voller Seitenbreite 20:1 - ein Streifen, auf
-- dem nichts zu erkennen ist. Die 44 px kosten nichts (das Bild liegt
-- unter dem, was ohnehin da steht) und machen daraus einen
-- Ausschnitt, in dem der Boss zu sehen ist. Dunkler als auf der
-- Karte, weil darunter weitergelesen wird.
local ART_BLEED      = 44
local ART_DIM_DETAIL = 0.70

--------------------------------------------------
-- Die eigene Stufe
--------------------------------------------------
-- Defensiv wie jeder Client-Aufruf dieser Fassung. Antwortet der
-- Client nicht, ist die Stufe nil - und nil heisst ueberall "nicht
-- bekannt", nie "Stufe 0".

local function MyLevel()
    if type(UnitLevel) ~= "function" then return nil end
    local ok, level = pcall(UnitLevel, "player")
    if not ok or type(level) ~= "number" or level <= 0 then return nil end
    return level
end

--------------------------------------------------
-- WARUM HIER KEINE BILDER STEHEN
--------------------------------------------------
-- Nach einem Kompendium mit Bildern war ausdruecklich gefragt, und
-- die ehrliche Antwort ist: dieses Addon kann keine liefern, und
-- zwar aus zwei voneinander unabhaengigen Gruenden.
--
--   1. ES GIBT SIE NICHT. Blizzard hat fuer Forever keine
--      Dungeonkarten veroeffentlicht. Im Beta-Client liegt fuer
--      VIER der neun Instanzen ueberhaupt Kartenmaterial (Hall of
--      Thanes, Ruins of Lordaeron, Excavation Site, City of
--      Dalaran); fuer die anderen fuenf nicht. Ein Kompendium, das
--      fuenf leere Rahmen zeigt, ist keines.
--   2. SIE GEHOEREN NICHT UNS. Das Kartenmaterial ist Blizzards
--      Eigentum. Es in ein oeffentliches Repository zu legen, waere
--      unabhaengig von 1. keine Option.
--
-- Was ein Addon stattdessen duerfte, waere auf die Texturpfade des
-- Clients zu zeigen. Genau das ist hier aber verboten: welche Pfade
-- Forever vergibt, weiss niemand in diesem Projekt, und ein
-- geratener Pfad zeichnet im Spiel ein gruenes Rechteck - eine
-- Fehlermeldung, die wie ein Bild aussieht.
--
-- WAS ES STATTDESSEN GIBT, und das ist der brauchbare Teil: WO ein
-- Boss steht, laesst sich SAGEN, auch ohne ihn zu zeigen. Genau
-- dafuer ist `boss.position` da, und genau deshalb steht es auf der
-- Bosskarte an erster Stelle.

--------------------------------------------------
-- Was die Seite an Platz hat
--------------------------------------------------
-- BREITE: im Spiel die des Inhaltsbereichs; im Prueflauf setzt
-- load_test.lua den Inhaltsbereich auf die Breite des kleinsten
-- Fensters, damit der Lauf den schlimmsten Fall misst. Wo eine
-- Hoehe aus Text geschaetzt wird (WeintCodex.Paragraph), rechnet
-- die Seite IMMER mit der kleinsten Breite - die Schaetzung soll im
-- Spiel und im Prueflauf dieselbe sein.
--
-- HOEHE: dasselbe Budget wie fuer die Listenspalte
-- (Navigation.SubNavBudget), nur fuer den Inhalt - und aus demselben
-- Grund: was hier unten rausfaellt, faellt lautlos raus.

-- Seit 5.2.0.3 zeigt die Dungeonseite denselben rechten Detailbereich
-- wie die Schlachtzugseite (WeintCodex.Navigation.SetInspector). Der
-- schmaelert den Inhaltsbereich im Spiel automatisch (WeintCodex.
-- SetDetailShown) - diese Funktion muss dieselbe Schmaelerung schon
-- VOR dem Zeichnen kennen, sonst rechnet die Seite mit mehr Platz,
-- als tatsaechlich da ist, sobald der Bereich offen ist.
-- 1.0.14.1: im kompakten Codex liegt der Detailbereich UEBER dem Inhalt -
-- er nimmt ihm keine Breite.
local function Narrows() return inspectorShown and not (WeintCodex.IsCompact and WeintCodex.IsCompact()) end

local function MinContentWidth()
    local w = WeintCodex.Navigation.ContentBudgetWidth()
    if Narrows() then
        w = w - (M.DETAIL_W + M.DETAIL_GAP + M.PAD_X)
    end
    return w
end

local function ContentWidth()
    local cp = WeintCodex.ContentPanel
    local w  = cp and cp:GetWidth()
    if type(w) ~= "number" or w < MinContentWidth() then
        return MinContentWidth()
    end
    return w
end

-- DIE BREITE, GEGEN DIE TEXTHOEHEN GESCHAETZT WERDEN. Bis 5.2.0.6 war
-- das immer MinContentWidth() - die Breite des KLEINSTEN Fensters -,
-- und genau daher kam der grosse leere Rest in der Kontextkarte: ein
-- Absatz, der bei 652 px vier Zeilen braucht, braucht bei 1036 px
-- zwei. Die Karte wurde also fuer vier Zeilen hoch gebaut und zeichnete
-- zwei. Geschaetzt wird weiterhin mit WeintCodex.Paragraph und nie mit
-- der Schriftmetrik des Clients - nur eben gegen die Breite, in der der
-- Text wirklich steht. Im Prueflauf ist das dieselbe Zahl wie vorher
-- (dort IST das Fenster das kleinste), im Spiel die wahre.
--
-- DIE EINE FALLE DABEI: der Inhaltsbereich wird erst schmaler, wenn
-- der Rahmen seine Anker neu aufloest - SetInspector laeuft VOR dem
-- Zeichnen, GetWidth() kann in derselben Runde noch die alte Zahl
-- nennen. Dann stuende hier eine zu grosse Breite, der Text braeuchte
-- mehr Zeilen als geschaetzt, und das Ende eines Absatzes waere
-- abgeschnitten. Erkennbar ist der Fall am Abstand zum Wirtsrahmen:
-- ist der Detailbereich offen und fehlen dem Inhaltsbereich noch nicht
-- einmal dessen 372 px, dann ist die Zahl von vorhin.
local function LayoutWidth()
    local w = ContentWidth()
    if Narrows() then
        local host = WeintCodex.ContentHost
        local hw   = host and host:GetWidth()
        if type(hw) == "number" and hw - w < M.DETAIL_W then
            w = w - (M.DETAIL_W + M.DETAIL_GAP + M.PAD_X)
        end
    end
    return math.max(w, MinContentWidth())
end

-- Der Inhalt zwischen den Raendern, beim kleinsten Fenster.
local function ContentBudget()
    local limits = WeintCodex.WindowLimits or {}
    return (limits.minH or 780) - (M.TITLEBAR_H or 40) - 2 * PAD_Y
end

-- Was im SPIEL gerade an Hoehe da ist - mehr als das Budget, wenn
-- das Fenster groesser ist als das kleinste. Die Detailkarte darf
-- den Platz nehmen; die Rechnung des Prueflaufs bleibt beim Budget.
local function AvailableHeight()
    local cp = WeintCodex.ContentPanel
    local h  = cp and cp:GetHeight()
    local budget = ContentBudget()
    if type(h) ~= "number" or h - 2 * PAD_Y < budget then return budget end
    return h - 2 * PAD_Y
end

-- Wie hoch die zuletzt gezeichnete Seite geworden ist, von der
-- Oberkante des Inhaltsbereichs bis zur Unterkante des letzten
-- Bausteins. Der Prueflauf haelt das gegen PageBudget().
local pageUsed = 0

function WeintCodex.DungeonPages.PageHeight()
    return pageUsed
end

function WeintCodex.DungeonPages.PageBudget()
    return ContentBudget() + PAD_Y
end

-- Breite, die ein Absatz in der Detailkarte hat.
local function BodyWidth()
    return LayoutWidth() - 2 * PAD_X - 2 * CARD_PAD - BAR_W
end

--------------------------------------------------
-- Kleine Helfer
--------------------------------------------------

-- Breite eines Textes: gemessen, aber nie schmaler als geschaetzt.
-- Im Prueflauf antwortet der Client mit einem Naeherungswert, im
-- Spiel mit der Wahrheit - und wo die Schaetzung darueber liegt,
-- bleibt Luft, nie fehlt welche.
local function TextWidth(fs, text, size, factor)
    local est = WeintCodex.Utf8Len(text) * size * (factor or 0.56)
    local ok, w = pcall(fs.GetStringWidth, fs)
    if ok and type(w) == "number" and w > est then return w end
    return est
end

local function Tooltip(frame, title, lines)
    frame:EnableMouse(true)
    frame:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText(title, C.textBright[1], C.textBright[2], C.textBright[3])
        for _, line in ipairs(lines) do
            if line and line ~= "" then
                GameTooltip:AddLine(line, C.textMuted[1], C.textMuted[2], C.textMuted[3], true)
            end
        end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)
end

-- Eine duenne Kontur um eine Bosskarte. Ohne sie verschwimmt eine
-- nicht ausgewaehlte Karte mit dem dunklen Seitenhintergrund (surface2
-- auf bgDark ist nur ein Hauch heller) - nichts sagt "das hier ist ein
-- Gegenstand, kein Fliesstext". Die Eckmasken der Karte
-- (WeintCodex.CutCorners, OVERLAY, Unterebene 6) zeichnen sich ueber
-- die eckigen Enden dieser Linien und runden sie damit mit, ohne dass
-- die Kontur das selbst tun muss.
--
-- SIE KOMMT AUS core/ui.lua und ist keine eigene Nachbildung.
-- WeintCodex.DrawBorder zieht denselben Rahmen, mit dem auch der Chip
-- und der Danger-Knopf umrandet sind, gibt seine vier Kanten zum
-- Umfaerben zurueck und haengt sie - wie jede andere Kante im Addon -
-- zwei Punkte weit auf, sodass sie mit der Karte mitwaechst. Hier
-- stand bis 5.2.0.3 eine zeilenweise gleiche Zweitfassung davon;
-- zwei Rahmenimplementierungen sind zwei Gelegenheiten, dass eine
-- davon beim naechsten Palettenwechsel stehen bleibt.
local function CardEdge(card, alpha)
    return WeintCodex.DrawBorder(card,
        C.border[1], C.border[2], C.border[3], alpha or 0.9, 1)
end

-- Ein Eyebrow, den man ueberfahren kann: fuer den Vorsatz der
-- Herkunft, der seine Begruendung im Tooltip traegt.
local function HoverEyebrow(parent, text, opts)
    local host = CreateFrame("Frame", nil, parent)
    host:SetHeight(14)
    local fs = WeintCodex.Eyebrow(host, text, opts)
    fs:SetPoint("RIGHT", host, "RIGHT", 0, 0)
    host:SetWidth(TextWidth(fs, WeintCodex.Spaced(text), opts.size or 10, 0.6) + 4)
    return host, fs
end

-- Was ueber die Vollstaendigkeit zu sagen ist. Drei Faelle, drei
-- Saetze - und "vollstaendig" heisst hier "so vollstaendig, wie die
-- Quelle sie hergibt", nicht "von Blizzard abgesegnet".
local function CompletenessLine(dungeon)
    if not D.HasBosses(dungeon) then return nil end
    local named = #dungeon.bosses
    if D.BossesComplete(dungeon) == false then
        local total = D.BossCount(dungeon)
        if total then
            return named .. " von " .. total .. " Kämpfen benannt - die Liste "
                .. "ist unvollständig."
        end
        return "Die Liste ist unvollständig: " .. named .. " Kämpfe sind bekannt, "
            .. "wie viele es insgesamt sind, nicht."
    end
    if D.OrderKnown(dungeon) == false then
        return named .. " Kämpfe sind bekannt, ihre Reihenfolge nicht - deshalb "
            .. "steht keine Nummer daran."
    end
    return nil
end

--------------------------------------------------
-- Seite
--------------------------------------------------

local Redraw

local function BuildPage()
    if page then return page end
    local cp = WeintCodex.ContentPanel
    local f  = CreateFrame("Frame", nil, cp)
    f:SetAllPoints(cp)

    -- Waechst das Fenster, bekommt das Bossraster andere Spalten -
    -- und alles darunter rueckt. Die Karten ruecken dann still nach
    -- (PlaceGrid); neu GEZEICHNET wird die Seite nur, wenn sich die
    -- Spaltenzahl wirklich aendert, denn nur dann aendert sich die
    -- Hoehe des Rasters (siehe f._relayout, gesetzt in PlaceGrid).
    f:SetScript("OnSizeChanged", function()
        if f._relayout then f._relayout() end
    end)

    page = f
    return f
end

--------------------------------------------------
-- 1. Der Dungeonkontext
--------------------------------------------------
-- EIN AUFSCHLAG, KEINE VIER FLAECHEN. Bis 5.2.0.4 verteilte sich,
-- was dieser Dungeon IST, auf vier Stellen: eine Kennzahl rechts
-- oben ("BOSSE 9"), ein Stufenchip darunter, eine Faktenzeile links
-- und der Themensatz. 5.2.0.5 zog das auf EINE Zeile zusammen. Seit
-- 5.2.0.6 steht diese eine Auskunft auf einer eigenen Flaeche -
-- einer Kopfkarte, die den Dungeon aufschlaegt, statt ihn oben in
-- den Seitenrand zu schreiben:
--
--   +------------------------------------------------------------+
--   | C L A S S I C                                              |
--   | Maraudon                                                   |
--   | Drei Zugaenge: der orange und der violette Fluegel ...      |
--   | ---------------------------------------------------------- |
--   | Desolace | 46-55        | 5       | 9     | Stufe 10       |
--   | GEBIET   | STUFENBEREICH| SPIELER | BOSSE | ZU NIEDRIG     |
--   +------------------------------------------------------------+
--
-- WARUM EINE FLAECHE UND NICHT NUR TEXT. Der Seitenkopf stand bis
-- 5.2.0.5 auf demselben Grund wie alles andere; was ihn vom Rest
-- trennte, war Abstand. Abstand trennt aber auch den Bossabschnitt
-- vom Kartenraster, und so las sich die Seite als eine Folge
-- gleichrangiger Abschnitte. Die Kopfkarte ist die EINE Flaeche der
-- Seite, die eine Ueberschrift traegt statt eines Bestands - dass
-- sie einen eigenen Grund hat, sagt genau das.
--
-- DAS TATSACHENBAND STATT DER TATSACHENZEILE. Bis 5.2.0.5 stand
-- "Desolace · Stufe 46-55 · 5 Spieler · 9 Bosse · Deine Stufe 10 ·
-- zu niedrig" als umbrechender Absatz da. Das ist ein Satz, und ein
-- Satz wird gelesen, nicht ueberflogen - wer wissen will, ob seine
-- Stufe passt, sucht die Auskunft zwischen vier anderen heraus.
-- Jetzt traegt jede Tatsache eine eigene Spalte: oben der WERT in
-- Lesegroesse, darunter die RUBRIK als gesperrte Versalie. Das ist
-- dieselbe Form wie die Kennzahlen im Seitenkopf der anderen Seiten
-- (WeintCodex.PageHead, `stats`) - nur von links nach rechts
-- gelesen statt von rechts nach links gesetzt, weil es hier fuenf
-- sind und keine zwei.
--
-- WIE VIELE SPALTEN IN EINE ZEILE PASSEN, IST GERECHNET. Jede Zelle
-- ist so breit wie ihr breiterer der beiden Texte; was nicht mehr in
-- die Zeile passt, faellt in die naechste. Beim kleinsten Fenster
-- mit offenem Detailbereich bleiben dem Band 232 px, da stehen zwei
-- Zellen je Zeile - abgeschnitten wird nichts, und eine feste
-- Spaltenzahl gibt es nicht.
--
-- DIE STUFENZELLE IST DIE EINZIGE, DIE VON DER EIGENEN FIGUR
-- ABHAENGT, und sie faerbt beide Zeilen: "Stufe 10" ueber "ZU
-- NIEDRIG" in Warnfarbe. Nennt der Client keine Stufe, fehlt die
-- Zelle ganz - nicht "Stufe 0", nicht "passt nicht".

local TITLE_SIZE  = 34
local TITLE_LINE  = TITLE_SIZE + 5
local THEME_SIZE  = 14
local THEME_SPACE = 2

-- WIEVIEL BREITE DER THEMENSATZ BEKOMMT. Nicht die ganze: ein Satz,
-- der ueber die volle Kartenbreite laeuft, ist eine Zeile Fliesstext
-- und keine Bildunterschrift. Er steht in einer Spalte links, und was
-- rechts davon frei bleibt, traegt den Verlauf - das ist die Stelle,
-- an der in den Vorlagen das Dungeonbild steht. Wo die Karte zu
-- schmal fuer eine Spalte ist (offener Detailbereich, kleinstes
-- Fenster), nimmt der Satz wieder alles.
local THEME_SHARE = 0.62
local THEME_MIN_W = 300

local HERO_PAD    = 24    -- Innenabstand der Kopfkarte, links/rechts
local HERO_TOP    = 16
local HERO_BOT    = 10

-- Das Tatsachenband. Wert oben, Rubrik darunter.
local FACT_VALUE  = 15
local FACT_LABEL  = 9
local FACT_GAP    = 26    -- Abstand zwischen zwei Zellen
local FACT_ROW_H  = FACT_VALUE + 4 + FACT_LABEL + 2
local FACT_ROW_GAP = 8

local DASH = "\226\128\148"   -- Geviertstrich: "nicht bekannt", nie eine 0

-- Was der Dungeon IST, Zelle fuer Zelle. Jede Auskunft steht genau
-- einmal darin - und keine steht da, die niemand hat.
local function MetaCells(dungeon)
    local cells = {}

    local zone = D.ZoneLabel(dungeon)
    cells[#cells + 1] = { value = zone or DASH, label = "Gebiet",
                          tone = zone and "textNormal" or "textFaint" }

    local range = D.LevelRange(dungeon)
    cells[#cells + 1] = range
        and { value = range, label = "Stufen", mono = true }
        or  { value = DASH,  label = "Stufen offen", tone = "textFaint" }

    cells[#cells + 1] = { value = tostring(dungeon.size), label = "Spieler", mono = true }

    -- Die Bosszahl. Eine 0 waere keine leere Auskunft, sondern eine
    -- falsche - und "4/9" ist eine dritte, die weder "4 Bosse" noch
    -- "9 Bosse" ist. Fuenf Bestaende, fuenf Zellen.
    local named = D.HasBosses(dungeon) and #dungeon.bosses or nil
    local total = D.BossCount(dungeon)
    if named and total and named < total then
        cells[#cells + 1] = { value = named .. " / " .. total, mono = true,
                              label = "Bosse benannt", tone = "warningBright" }
    elseif named then
        cells[#cells + 1] = { value = tostring(named), mono = true, label = "Bosse" }
    elseif total then
        cells[#cells + 1] = { value = tostring(total), mono = true,
                              label = "Kämpfe · Namen offen", tone = "warningBright" }
    elseif dungeon.conflict then
        cells[#cells + 1] = { value = DASH, label = "Quellen widersprechen sich",
                              tone = "warningBright" }
    else
        cells[#cells + 1] = { value = DASH, label = "Bosse unbekannt",
                              tone = "textFaint" }
    end

    -- Vier Zustaende, drei davon sichtbar. Ohne Stufe vom Client
    -- steht hier NICHTS - nicht "passt nicht", und nicht "Stufe 0".
    local level = MyLevel()
    local fits  = D.FitsLevel(dungeon, level)
    if level and fits ~= nil then
        local label, tone
        if fits then
            label, tone = "passt", "successBright"
        elseif level < (dungeon.minLevel or 0) then
            label, tone = "zu niedrig", "warningBright"
        else
            label, tone = "darüber", "textFaint"
        end
        cells[#cells + 1] = { value = "Stufe " .. level, label = label,
                              tone = tone, labelTone = tone, tail = true }
    end

    return cells
end

-- Wie breit eine Zelle wird: so breit wie ihr breiterer Text.
-- Gerechnet, nicht gemessen - der Prueflauf soll dasselbe Band
-- bauen wie das Spiel (0,60 em je Zeichen; die gesperrte Rubrik
-- traegt zwischen jedem Zeichen ein Leerzeichen und ist deshalb
-- rund doppelt so breit je Zeichen).
local function CellWidth(cell)
    local valueW = WeintCodex.Utf8Len(cell.value) * FACT_VALUE * 0.60
    local labelW = WeintCodex.Utf8Len(cell.label) * FACT_LABEL * 1.15
    return math.max(valueW, labelW)
end

-- WIE DAS BAND PACKT, AN EINER STELLE - und DrawMetaStrip wie
-- MetaStripHeight lesen dieselbe Antwort. Zwei Rechnungen fuer
-- dieselbe Packung waren zwei Gelegenheiten, dass das gezeichnete
-- Band hoeher wird als das gemessene, und ein Band, das einen Pixel
-- tiefer endet als die Karte, sieht aus wie ein Fehler im Bestand.
--
-- DIE STUFENZELLE STEHT RECHTS AUSSEN, NICHT IN DER REIHE. Sie ist
-- die einzige Auskunft des Bandes, die nicht vom Dungeon kommt,
-- sondern von der eigenen Figur - und "passt/zu niedrig" ist das
-- eine, wonach man beim Aufschlagen sucht. Am rechten Rand steht sie
-- fuer sich; in der Reihe waere sie die fuenfte von fuenf. Passt sie
-- in die letzte Zeile nicht mehr, faellt sie in eine eigene - lieber
-- eine Zeile mehr als eine Auskunft im Rand.
local function PackCells(cells, width)
    local flow, tail = {}, nil
    for _, cell in ipairs(cells) do
        cell._w = CellWidth(cell)
        if cell.tail then tail = cell else flow[#flow + 1] = cell end
    end

    local out, current, used = {}, {}, 0
    for _, cell in ipairs(flow) do
        local need = (#current > 0 and FACT_GAP or 0) + cell._w
        if #current > 0 and used + need > width then
            out[#out + 1] = { cells = current, used = used }
            current, used, need = {}, 0, cell._w
        end
        current[#current + 1] = cell
        used = used + need
    end
    if #current > 0 then out[#out + 1] = { cells = current, used = used } end

    if tail then
        local last = out[#out]
        if last and last.used + 2 * FACT_GAP + tail._w <= width then
            last.tail = tail
        else
            out[#out + 1] = { cells = { tail }, used = tail._w }
        end
    end
    return out
end

-- Eine Haarlinie zwischen zwei Zellen. Sie trennt, ohne eine Kachel
-- zu zeichnen: fuenf umrandete Kaesten waeren fuenf Bedienelemente,
-- und bedienen laesst sich hier nichts.
-- `anchor` ist die Ecke, von der aus gemessen wird: die Linien
-- zwischen den gesetzten Zellen haengen links, die vor der
-- Stufenzelle rechts - dort steht die Zelle selbst am Rand des
-- Bandes, und der Rand des Bandes ist im Spiel die gezeichnete
-- Breite und nicht die gerechnete.
local function CellRule(parent, anchor, x, top)
    local sep = parent:CreateTexture(nil, "ARTWORK")
    sep:SetSize(1, FACT_ROW_H - 4)
    sep:SetPoint(anchor, parent, anchor, x, top - 2)
    sep:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)
end

-- Eine Zelle: Wert oben in Lesegroesse, Rubrik darunter als gesperrte
-- Versalie. `anchor` ist die Ecke, an der sie haengt - links gesetzte
-- Zellen haengen an TOPLEFT, die Stufenzelle an TOPRIGHT.
local function DrawCell(parent, cell, anchor, x, top)
    local justify = (anchor == "TOPRIGHT") and "RIGHT" or "LEFT"

    local value = parent:CreateFontString(nil, "OVERLAY")
    value:SetFont(cell.mono and WeintCodex.Fonts.monoMedium
        or WeintCodex.Fonts.sansMedium, FACT_VALUE, "")
    value:SetJustifyH(justify)
    value:SetWordWrap(false)
    value:SetPoint(anchor, parent, anchor, x, top)
    local vc = C[cell.tone or "textNormal"] or C.textNormal
    value:SetTextColor(vc[1], vc[2], vc[3])
    value:SetText(cell.value)

    local label = WeintCodex.Eyebrow(parent, cell.label,
        { size = FACT_LABEL, color = cell.labelTone or "textFaint",
          justify = justify })
    label:SetPoint(anchor, parent, anchor, x, top - FACT_VALUE - 5)
end

-- Legt das Band ab `y` in `parent` (Breite `width`) und gibt seine
-- Hoehe zurueck.
local function DrawMetaStrip(parent, y, cells, width)
    local packed = PackCells(cells, width)

    local top = y
    for rowIndex, row in ipairs(packed) do
        local x = 0
        for cellIndex, cell in ipairs(row.cells) do
            if cellIndex > 1 then
                CellRule(parent, "TOPLEFT", x - math.floor(FACT_GAP / 2), top)
            end
            DrawCell(parent, cell, "TOPLEFT", x, top)
            x = x + cell._w + FACT_GAP
        end
        if row.tail then
            CellRule(parent, "TOPRIGHT",
                -(row.tail._w + math.floor(FACT_GAP / 2)), top)
            DrawCell(parent, row.tail, "TOPRIGHT", 0, top)
        end
        top = top - FACT_ROW_H
        if rowIndex < #packed then top = top - FACT_ROW_GAP end
    end

    return y - top
end

-- Wie hoch das Band bei `width` wird - dieselbe Packung wie oben,
-- ohne zu zeichnen. DrawHead braucht die Zahl, bevor die Kopfkarte
-- steht.
local function MetaStripHeight(cells, width)
    local lines = #PackCells(cells, width)
    return lines * FACT_ROW_H + (lines - 1) * FACT_ROW_GAP
end

--------------------------------------------------
-- DIE KOPFKARTE, ZWEI ZONEN
--------------------------------------------------
-- Bis 5.2.0.6 war die Kopfkarte eine Flaeche mit vier Textzeilen
-- darauf: Kennzeichnung, Name, Themensatz, Band. Sie stand damit auf
-- derselben Ebene wie jede andere Karte der Seite und sagte nur durch
-- ihre Stellung, dass sie der Einstieg ist.
--
-- Jetzt traegt sie zwei Zonen, und die obere sieht anders aus als die
-- untere:
--
--   +------------------------------------------------------------+
--   | C L A S S I C                          .                    |
--   | Maraudon                                  Verlauf           |
--   | Drei Zugaenge: der orange und                 nach          |
--   | der violette Fluegel ...                        rechts      |
--   |------------------------------------------------------------|
--   | Desolace   | 46-55       | 5       | 9         Stufe 10     |  <- dunkler
--   | GEBIET     | STUFEN      | SPIELER | BOSSE     ZU NIEDRIG   |     Sockel
--   +------------------------------------------------------------+
--
-- DER VERLAUF IST DAS, WAS EIN BILD WAERE. Die Vorlagen zeigen an
-- dieser Stelle ein Dungeonbild; es gibt keines (siehe oben, WARUM
-- HIER KEINE BILDER STEHEN), und ein geratener Texturpfad zeichnet im
-- Spiel ein gruenes Rechteck. Was bleibt, ist Licht: die Flaeche
-- laeuft nach rechts hin violett an, so schwach, dass sich der Ton
-- nicht lesen laesst (C.washAccent, 8 %). Sie behauptet damit keine
-- zweite Bedeutung neben dem einen Akzent - sie gibt dem Titel einen
-- Raum, in dem er steht.
--
-- DER SOCKEL TRENNT DIE TATSACHEN VOM AUFSCHLAG. Die untere Zone ist
-- dieselbe Karte, nur nach unten hin abgedunkelt - dazu die
-- Haarlinie, die schon vorher da war. Ein Band auf eigenem Grund wird
-- ueberflogen; dieselben Werte auf derselben Flaeche wie der Titel
-- waeren die vierte Textzeile.

local function DrawHead(f, dungeon)
    local inner = LayoutWidth() - 2 * PAD_X - 2 * HERO_PAD

    local themeW = math.max(THEME_MIN_W, math.floor(inner * THEME_SHARE))
    if themeW > inner then themeW = inner end

    local themeH = 0
    if dungeon.theme then
        local cols = math.floor(themeW / (THEME_SIZE * 0.60))
        themeH = 8 + WeintCodex.EstimateLines(dungeon.theme, cols)
                    * (THEME_SIZE + THEME_SPACE)
    end

    local cells  = MetaCells(dungeon)
    local stripH = MetaStripHeight(cells, inner)

    -- 12 Eyebrow + 6 Abstand + Titelzeile + Themensatz + 12 bis zur
    -- Trennlinie
    local headH  = 12 + 6 + TITLE_LINE + themeH + 12
    local heroH  = HERO_TOP + headH + stripH + HERO_BOT

    -- Die Kopfkarte. `tone = "plain"` heisst: derselbe Kartenverlauf
    -- und dieselbe 1-px-Oberkante wie jede andere Flaeche des Addons
    -- (core/ui.lua, CreateSurface) - kein zweiter Kartenstil neben
    -- dem einen, den es gibt.
    local hero = WeintCodex.CreateSurface(f, {
        tone = "plain", radius = M.CARD_R, backdrop = "bgDark", height = heroH,
    })
    hero:SetPoint("TOPLEFT",  f, "TOPLEFT",   PAD_X, -PAD_Y)
    hero:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD_X, -PAD_Y)
    rows[#rows + 1] = hero

    -- DAS BILD, WENN ES EINES GIBT - UND SONST GAR NICHTS. Bis
    -- 5.2.0.6 stand hier nur der Verlauf weiter unten, und der
    -- Kommentar darueber sagte, warum: es gab kein Material. Fuer
    -- die Hall of Thanes gibt es seit 5.2.0.7 eigenes (siehe
    -- data/artwork.lua), fuer die anderen achtundzwanzig Instanzen
    -- nicht. `Art.Dungeon` gibt dort nil zurueck, `WeintCodex.
    -- Artwork` zeichnet dann nichts, und die Kopfkarte sieht aus wie
    -- vorher: Verlauf, Sockel, Akzentkante. Eine Fallunterscheidung
    -- braucht es dafuer nicht - das ist der Punkt.
    --
    -- DER SCHLEIER IST NICHT DEKORATION, SONDERN DIE BEDINGUNG. Links
    -- stehen Kennzeichnung, Name und Themensatz, und die muessen auf
    -- einem Bild genauso gut lesbar sein wie auf einer Flaeche;
    -- darum laeuft der Schleier von links nach rechts aus und nicht
    -- umgekehrt. Unten liegt das Tatsachenband, darum der Sockel -
    -- er ist so hoch wie das Band samt seiner Linie.
    WeintCodex.Artwork(hero, WeintCodex.Art.Dungeon(dungeon.id), {
        width  = LayoutWidth() - 2 * PAD_X,
        height = heroH,
        dim    = ART_DIM_HERO,
        left   = "artDeep",
        foot   = stripH + HERO_BOT + 18,
    })

    -- Das Licht nach rechts. Einen Punkt innerhalb der Kante, damit es
    -- nicht ueber die Rundung der Ecken hinauslaeuft.
    local wash = hero:CreateTexture(nil, "BORDER")
    wash:SetPoint("TOPLEFT",     hero, "TOPLEFT",      1, -1)
    wash:SetPoint("BOTTOMRIGHT", hero, "BOTTOMRIGHT", -1,  1)
    WeintCodex.ApplyHorizontalGradient(wash, "washNone", "washAccent")

    -- Der Sockel unter dem Tatsachenband.
    local plinth = hero:CreateTexture(nil, "BORDER", nil, 1)
    plinth:SetPoint("TOPLEFT",     hero, "TOPLEFT",
        1, -(HERO_TOP + headH - 8))
    plinth:SetPoint("BOTTOMRIGHT", hero, "BOTTOMRIGHT", -1, 1)
    WeintCodex.ApplyVerticalGradient(plinth, "washNone", "washDark")

    -- Der Akzentstreifen an der linken Kante. Er traegt Bedeutung
    -- und keine Zierde: er sagt, WO auf der Seite man ist - dieselbe
    -- Marke, die in der Spalte links am ausgewaehlten Dungeon steht
    -- und auf der ausgewaehlten Bosskarte. Drei Stellen, ein Zeichen.
    local edge = hero:CreateTexture(nil, "OVERLAY", nil, 2)
    edge:SetWidth(3)
    edge:SetPoint("TOPLEFT",    hero, "TOPLEFT",    0, -12)
    edge:SetPoint("BOTTOMLEFT", hero, "BOTTOMLEFT", 0,  12)
    edge:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.85)

    -- Derselbe Seitenkopf wie ueberall (WeintCodex.PageHead), nur in
    -- der Kopfkarte statt im Seitenrand.
    local head = WeintCodex.PageHead(hero, {
        eyebrow   = D.IsLegacy(dungeon) and "Classic" or "Forever",
        title     = dungeon.name,
        titleSize = TITLE_SIZE,
        x         = HERO_PAD,
        y         = HERO_TOP,
        height    = headH,
    })

    if dungeon.theme then
        local themeFs = WeintCodex.Paragraph(head, dungeon.theme, {
            width = themeW, size = THEME_SIZE, spacing = THEME_SPACE,
            color = "textDim", font = WeintCodex.Fonts.displayQuiet,
        })
        themeFs:SetWidth(themeW)
        themeFs:SetPoint("TOPLEFT", head.Title, "BOTTOMLEFT", 0, -8)
    end

    -- Die Trennlinie zwischen Aufschlag und Tatsachenband. Sie ist
    -- der Grund, dass das Band als Band gelesen wird und nicht als
    -- vierte Textzeile.
    --
    -- SIE HAENGT AN DER KOPFKARTE UND NICHT AM TEXT DARUEBER, und das
    -- ist kein Zufall: wie hoch der Client eine 34-px-Serife
    -- tatsaechlich setzt, weiss nur er. Haengte die Linie am Titel,
    -- verschoebe eine um drei Pixel hoehere Schrift sie unter das
    -- Band - und die Kopfkarte haette einen Strich mitten durch die
    -- Tatsachen. Die gerechnete Hoehe (headH) ist dieselbe, mit der
    -- die Karte gebaut wird, also sitzt die Linie in Spiel und
    -- Prueflauf an derselben Stelle.
    local rule = hero:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(1)
    rule:SetPoint("TOPLEFT",  hero, "TOPLEFT",   HERO_PAD, -(HERO_TOP + headH - 8))
    rule:SetPoint("TOPRIGHT", hero, "TOPRIGHT", -HERO_PAD, -(HERO_TOP + headH - 8))
    rule:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)

    local band = CreateFrame("Frame", nil, hero)
    band:SetPoint("TOPLEFT",  hero, "TOPLEFT",   HERO_PAD, -(HERO_TOP + headH))
    band:SetPoint("TOPRIGHT", hero, "TOPRIGHT", -HERO_PAD, -(HERO_TOP + headH))
    band:SetHeight(math.max(1, stripH))
    DrawMetaStrip(band, 0, cells, inner)

    return -(PAD_Y + heroH)
end

--------------------------------------------------
-- 2. Die Bosse
--------------------------------------------------
-- EIN RASTER AUS KARTEN, KEINE KETTE AUS PILLEN.
--
-- Bis 5.2.0.4 lagen die Bosse als Zeile nummerierter Pillen da, und
-- die las sich wie eine zweite Navigation: schmale, gerundete
-- Schaltflaechen in einer Reihe sind das Bild, mit dem jede
-- Oberflaeche "hier wechselst du die Ansicht" sagt. Was der Dungeon
-- ENTHAELT, sah damit aus wie ein Bedienelement.
--
-- Eine Karte sieht aus wie ein Gegenstand: sie hat eine eigene
-- Flaeche, eine Nummer oben links, den Namen darunter in Lesegroesse
-- und - wo es eines gibt - ein Kennzeichen oben rechts.
--
--     +---------------------------+
--     | 03               OPTIONAL |
--     | Commander Springvale      |
--     +---------------------------+
--
-- DIE SPALTENZAHL IST GERECHNET, NICHT GESETZT. Drei Spalten sind
-- das Ziel, aber sie sind eine Folge, keine Vorgabe: sie gelten nur,
-- wenn eine Karte darin noch BOSS_MIN_W breit ist UND der laengste
-- Name der gezeigten Liste ganz hineinpasst. "Temple of Atal'Hakkar"
-- hat Bosse mit 26 Zeichen; in 210 px stuenden die nicht, sondern
-- endeten in einem abgeschnittenen Wort. Dann sind es zwei Spalten,
-- und wo auch die nicht reichen (offener Detailbereich, 232 px), ist
-- es eine. Gerechnet wird mit derselben Kennzahl wie ueberall in
-- diesem Repository (0,60 em je Zeichen, siehe WeintCodex.Paragraph),
-- damit Spiel und Prueflauf dasselbe Raster bauen.
--
-- Umgebrochen wird mit dem Fenster: waechst es, rechnet _relayout
-- die Spalten neu und ruecht die Karten. Neu GEZEICHNET wird die
-- Seite nur, wenn sich die Spaltenzahl wirklich aendert - dann
-- aendert sich auch die Hoehe des Rasters und alles darunter.

-- Das Kennzeichen einer Karte. BESCHWOEREN schlaegt OPTIONAL schlaegt
-- TIPPS, weil "steht ohne Zutun gar nicht da" die dringendere
-- Auskunft ist.
local function BossTag(boss)
    if boss.summon then
        return "Beschwören", "warningBright"
    elseif boss.optional then
        return "Optional", "textFaint"
    elseif WeintCodex.Roles.HasTips(boss.name) then
        return "Tipps", "textMuted"
    end
end

-- Wie viele Spalten in `width` passen, und wie breit eine Karte
-- darin wird. `longest` ist die Laenge des laengsten Namens der
-- gezeigten Liste, in ZEICHEN (nicht Bytes).
--
-- GERECHNET WIRD MIT BOSS_FIT UND NICHT MIT DEM WIRKLICHEN
-- SCHRIFTGRAD DES NAMENS. Der Name auf der hohen Karte ist groesser
-- geworden (Serife, 14) und bricht dort notfalls in eine zweite
-- Zeile - die Spaltenzahl haengt deshalb weiter an der Groesse, die
-- die ENGE Karte setzt. Zwei Gruende: eine Spalte weniger kostet eine
-- Rasterzeile mehr, und die kostet die Kontextkarte darunter ihre
-- Hoehe; und ein Raster, das beim Vergroessern des Namens die Spalte
-- verliert, waere ein Entwurf, der sich selbst im Weg steht.
local function GridLayout(width, longest)
    local need = 12 + longest * BOSS_FIT * 0.60 + 12
    for cols = BOSS_COLS, 2, -1 do
        local w = (width - (cols - 1) * BOSS_GAP_X) / cols
        if w >= BOSS_MIN_W and w >= need then return cols, w end
    end
    return 1, width
end

-- WELCHE DER DREI HOEHEN DAS RASTER BEKOMMT. Die hohe Karte, solange
-- unter dem Raster noch eine Kontextkarte STEHT und kein Schlitz -
-- gerechnet gegen den Platz, den das Fenster WIRKLICH hat.
--
-- ZWEI ZAHLEN, ZWEI AUFGABEN, und sie sind absichtlich nicht
-- dieselbe: CARD_ROOM ist, was das Raster der Karte freiwillig laesst
-- (eine Karte, die ihre zwei Rubriken zeigt, bevor sie rollt);
-- MIN_DETAIL_H ist die Grenze, unter der die Seite sich selbst
-- anzeigt - dort faellt sie im Prueflauf durch. Waeren es zwei Namen
-- fuer eine Zahl, muesste jede Kartenhoehe am schlimmsten Fall
-- gemessen werden, und der schlimmste Fall ist Scholomance mit
-- vierzehn Bossen. Im kleinsten Fenster faellt damit genau das auf
-- die enge Karte zurueck, was sonst unten rausfiele (Scholomance,
-- Stratholme, Blackrock Depths); in jedem groesseren Fenster steht
-- ueberall die hohe.
--
-- `reserve` ist, was zwischen Raster und Kontextkarte noch steht -
-- die Vollstaendigkeitszeile, wenn gerade ein Boss offen ist. Ohne
-- sie mitzurechnen waehlte die Seite eine Hoehe, die um genau diese
-- Zeile zu gross ist, und faende es erst unten am Fensterrand heraus.
local function GridCardHeight(top, rowCount, headline, reserve, cardW)
    if not headline then return BOSS_H_FLAT end

    local function RemainingWith(h)
        local bottom = top - rowCount * h - (rowCount - 1) * BOSS_GAP_Y
        return AvailableHeight() + bottom - (reserve or 0) - CARD_GAP - PAD_Y
    end

    -- IM GROSSEN FENSTER WAECHST DIE KARTE MIT, ABER NUR EIN STUECK.
    -- Eine Karte, die dreimal so breit wie hoch ist, sieht aus wie
    -- eine Karte; dieselbe Karte in einem 1700 px breiten Fenster
    -- waere bei fester Hoehe fuenfmal so breit wie hoch, also wieder
    -- ein Band. Die Hoehe folgt deshalb der Breite - gedeckelt bei
    -- BOSS_H_WIDE, denn was darueber hinausginge, waere Flaeche ohne
    -- Inhalt: in den Vorlagen steht dort ein Bossbild, und das gibt
    -- es fuer Forever nicht.
    local grown = math.min(BOSS_H_WIDE,
        math.floor((cardW or 0) * BOSS_ASPECT))
    if grown > BOSS_H_TALL and RemainingWith(grown) >= CARD_ROOM then
        return grown
    end
    -- 1.1.29.0: sonst wenigstens so hoch, dass die Zeile unter dem Namen passt.
    if grown > 82 and RemainingWith(82) >= CARD_ROOM then return 82 end
    if RemainingWith(BOSS_H_TALL) >= CARD_ROOM then return BOSS_H_TALL end
    return BOSS_H_MED
end

-- EINE KARTE, KEIN EINGABEFELD. Bis 5.2.0.5 war die Bosskarte eine
-- flache Flaeche (surface2) mit duennem Rahmen und blassem Namen -
-- genau das Bild, das in jeder Oberflaeche ein Textfeld ist. 5.2.0.6
-- gab ihr den Kartenverlauf; geblieben war eine Zeile Text in einem
-- Rahmen, also immer noch eher ein breiter Knopf als ein Eintrag.
--
-- DREI DINGE MACHEN DARAUS EINEN EINTRAG, und keines davon ist ein
-- Bild:
--
--   1. HOEHE UND ZONEN. Die Nummer steht oben, der Name unten, und
--      dazwischen ist Luft. Ein Knopf hat keine Luft, ein Eintrag
--      schon.
--   2. DER SOCKEL. Die untere Zone laeuft nach unten hin dunkler aus
--      (C.washDark, 22 %). Der Name steht damit AUF etwas, statt in
--      einem Kasten zu schweben - das ist, in den Mitteln dieses
--      Addons, was in den Vorlagen der dunkle Verlauf ueber dem
--      Bossbild tut. Auf der ausgewaehlten Karte ist derselbe Sockel
--      akzentfarben (washAccentUp): der Zustand faerbt die Flaeche,
--      auf der der Name steht, und nicht nur seinen Rahmen.
--   3. DER NAME IN DER SERIFE. Bosskarten tragen Namen, und Namen
--      sind in diesem Addon Ueberschriften (WeintCodex.Fonts.display,
--      dieselbe Schrift wie der Dungeonname darueber und der
--      Bossname in der Detailkarte darunter). Die Grotesk daneben
--      war die Schrift der Knoepfe.
--
-- Was NICHT dazugekommen ist: ein zweiter Rahmen, ein Schein, eine
-- zweite Akzentfarbe. Die Karte ist eine Flaeche, eine Kante, ein
-- Sockel.
-- DAS BILD IST DIE VIERTE MOEGLICHKEIT UND NICHT DIE ERSTE. Was oben
-- steht, gilt unveraendert: eine Karte ohne Bild ist eine Karte, und
-- sie bleibt genau die, die sie in 5.2.0.6 geworden ist. Wo es ein
-- eigenes Motiv gibt (data/artwork.lua - fuer einen von
-- neunundzwanzig Dungeons), legt es sich DAHINTER, nicht darueber:
--
--   * Der Text bleibt, wo er war, in derselben Schrift, in
--     derselben Groesse.
--   * Der Sockel bleibt der Sockel. Er wird nicht ersetzt, sondern
--     bekommt unter sich einen zweiten, dunkleren Verlauf - der
--     ausgewaehlte Zustand faerbt weiter GENAU DENSELBEN Sockel
--     akzentfarben, also sieht Auswahl auf der bebilderten Karte
--     genauso aus wie auf jeder anderen.
--   * Der Balken links, die Randkante, das Kennzeichen: unveraendert.
--
-- UND UNTER BOSS_H_MED GAR NICHT. Eine flache Karte ist 34 px hoch
-- und bis zu 425 px breit; ein Bild darin waere ein 12:1-Streifen,
-- auf dem nichts zu erkennen ist. Ein Streifen, der nichts zeigt,
-- ist kein Bild, sondern Unruhe hinter einem Namen.
-- 1.1.29.0: unter dem Namen, was hinter dem Klick steckt - Stufe, Zahl der
-- Faehigkeiten und der Beute. Nur Bekanntes; ohne alles "" (keine Null).
function WeintCodex.DungeonPages.BossLine(dungeon, boss)
    local J = WeintCodex.DungeonJournal
    if not (dungeon and boss and J) then return "" end
    local parts = {}
    local lv = J.BossLevel and J.BossLevel(dungeon.id, boss.id)
    if lv then parts[1] = "Stufe " .. tostring(lv):gsub("%s*%-%s*", "–") end
    local ab = J.Abilities and #(J.Abilities(dungeon.id, boss.id) or {}) or 0
    if ab > 0 then parts[#parts + 1] = ab .. (ab == 1 and " Fähigkeit" or " Fähigkeiten") end
    local loot = J.Loot and #(J.Loot(dungeon.id, boss.id) or {}) or 0
    if loot > 0 then parts[#parts + 1] = loot .. (loot == 1 and " Gegenstand" or " Gegenstände") end
    return table.concat(parts, "  ·  ")
end

local function BossCard(f, boss, height, headline, dungeon, cardW)
    local tall = headline and height >= BOSS_H_TALL

    local card = WeintCodex.CreateSurface(f, {
        button = true, tone = "plain",
        radius = 12, backdrop = "bgDark", height = height,
    })
    local edge = CardEdge(card)

    local art
    if height >= BOSS_H_MED then
        art = WeintCodex.Artwork(card,
            WeintCodex.Art.Boss(dungeon and dungeon.id, boss.id), {
                width  = cardW,
                height = height,
                dim    = ART_DIM,
                top    = math.floor(height * 0.45),
                left   = "artLeft",
                foot   = math.floor(height * 0.62),
            })
    end
    if art then cardArt[card] = art end

    -- Der Sockel. Einen Punkt innerhalb der Kante, damit er die
    -- Rundung der Ecken nicht ueberzeichnet.
    local plinth
    if tall then
        -- Gut die halbe Karte hoch: der Verlauf faengt oberhalb des
        -- Namens an und wird nach unten hin dunkel, so wie in den
        -- Vorlagen das Bild unter dem Namen abdunkelt. Eine harte
        -- Kante waere eine zweite Flaeche in der Karte.
        plinth = card:CreateTexture(nil, "BORDER")
        plinth:SetHeight(math.floor(height * 0.55))
        plinth:SetPoint("BOTTOMLEFT",  card, "BOTTOMLEFT",   1, 1)
        plinth:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -1, 1)
        WeintCodex.ApplyVerticalGradient(plinth, "washNone", "washDark")
    end

    -- Der aktive Zustand traegt einen Balken an der LINKEN Kante,
    -- nicht mehr eine Linie unten: die Karten stehen jetzt neben- UND
    -- untereinander, und eine Unterkante gehoerte optisch ebenso gut
    -- zur Karte darunter. Er liegt UEBER der Randkante (OVERLAY,
    -- Unterebene 3, statt ARTWORK), weil der Rahmen aus core/ui.lua
    -- selbst auf OVERLAY zeichnet; unter den Eckmasken (Unterebene 6)
    -- bleibt er trotzdem.
    local mark = card:CreateTexture(nil, "OVERLAY", nil, 3)
    mark:SetWidth(3)
    mark:SetPoint("TOPLEFT",    card, "TOPLEFT",    0, -8)
    mark:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 0,  8)
    mark:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1.0)
    mark:Hide()

    local padX = tall and 14 or 12
    local num
    if headline then
        if boss.order then
            num = card:CreateFontString(nil, "OVERLAY")
            num:SetFont(WeintCodex.Fonts.monoBold, tall and 11 or 10, "")
            num:SetPoint("TOPLEFT", card, "TOPLEFT", padX, tall and -12 or -9)
            num:SetText(string.format("%02d", boss.order))
        end
        local tag, tagTone = BossTag(boss)
        if tag then
            -- DAS KENNZEICHEN IST EINE PILLE, KEIN FREI SCHWEBENDES
            -- WORT. Bis 5.2.0.5 stand es als blosse Versalie oben
            -- rechts und sah aus, als waere es aus der Zeile darunter
            -- nach oben gerutscht. WeintCodex.Chip ist der Baustein,
            -- den das Addon dafuer hat - derselbe, der auch sonst
            -- einen Zustand an eine Zeile haengt.
            --
            -- Die Breite wird GERECHNET und nicht gemessen: der
            -- Prueflauf kennt keine Schriftmetrik, und eine Pille,
            -- die im Spiel breiter ist als im Lauf, haengt ueber der
            -- Karte. Gesperrter Text traegt hinter jedem Zeichen ein
            -- Leerzeichen, darum rund 1,15 em je Zeichen.
            local chip = WeintCodex.Chip(card, {
                text        = tag,
                tone        = tagTone,
                textColor   = tagTone,
                size        = 8,
                height      = 15,
                fill        = 0.10,
                borderAlpha = 0.45,
                backdrop    = "bgCard",
                width       = math.ceil(WeintCodex.Utf8Len(tag) * 8 * 1.15) + 14,
            })
            chip:SetPoint("TOPRIGHT", card, "TOPRIGHT", -(padX - 2), tall and -11 or -8)
        end
    end

    -- DER NAME DARF UMBRECHEN, ABER NUR AUF DER HOHEN KARTE. Dort
    -- sind zwei Zeilen vorgesehen und der Name steht unten im Kasten
    -- (JustifyV = BOTTOM), waechst also nach oben in die freie
    -- Flaeche. Auf der engen Karte gibt es die zweite Zeile nicht -
    -- dort steht er einzeilig, wie die Spaltenrechnung es annimmt.
    local name = card:CreateFontString(nil, "OVERLAY")
    name:SetJustifyH("LEFT")
    if tall then
        name:SetFont(WeintCodex.Fonts.display, BOSS_NAME, "")
        name:SetJustifyV("BOTTOM")
        name:SetWordWrap(true)
        name:SetHeight(2 * (BOSS_NAME + 2))
        -- 1.1.29.0: auf der grossen Karte eine Zeile darunter (BossLine).
        local line = height >= 80 and WeintCodex.DungeonPages.BossLine(dungeon, boss) or ""
        local up = line ~= "" and 25 or 10
        name:SetPoint("BOTTOMLEFT",  card, "BOTTOMLEFT",   padX, up)
        name:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -padX, up)
        if line ~= "" then
            local sub = card:CreateFontString(nil, "OVERLAY")
            sub:SetFont(WeintCodex.Fonts.sans, 11, "")
            sub:SetJustifyH("LEFT")
            sub:SetWordWrap(false)
            sub:SetPoint("BOTTOMLEFT",  card, "BOTTOMLEFT",   padX, 9)
            sub:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -padX, 9)
            sub:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3])
            sub:SetText(line)
        end
    else
        name:SetFont(WeintCodex.Fonts.sansMedium, BOSS_NAME_MED, "")
        name:SetWordWrap(false)
        if headline then
            name:SetPoint("TOPLEFT",  card, "TOPLEFT",   padX, -25)
            name:SetPoint("TOPRIGHT", card, "TOPRIGHT", -padX, -25)
        else
            name:SetPoint("LEFT",  card, "LEFT",   padX, 0)
            name:SetPoint("RIGHT", card, "RIGHT", -padX, 0)
        end
    end
    name:SetText(boss.name or "?")

    -- 1.1.29.0: dieselben Zeichen wie auf der Dungeonkarte - blaue Scheibe
    -- "!" = eine Quest aus deinem Log braucht ihn, Haken = in diesem Lauf
    -- besiegt (ui/dungeonrun.lua). Oben mittig frei: neben Nummer und Pille.
    do
        local DM, DR, x = WeintCodex.UIDungeonMap, WeintCodex.UIDungeonRun, padX + (num and 24 or 0)
        local topY = tall and -10 or -7
        if DR and dungeon and DM and DM.InstOf and DR.Killed(DM.InstOf(dungeon.id), dungeon.id, boss.id) then
            local ok = card:CreateTexture(nil, "OVERLAY", nil, 4)
            ok:SetTexture("Interface\\AddOns\\WeintCodex\\media\\ui\\icon_check")
            ok:SetSize(14, 14)
            ok:SetPoint("TOPLEFT", card, "TOPLEFT", x, topY)
            ok:SetVertexColor(C.successBright[1], C.successBright[2], C.successBright[3], 1)
            x = x + 20
        end
        local active = dungeon and DM and DM.QuestCount and DM.QuestCount(dungeon.id, boss.id) or 0
        if active > 0 then
            local disc = card:CreateTexture(nil, "OVERLAY", nil, 4)
            disc:SetTexture("Interface\\AddOns\\WeintCodex\\media\\ui\\disc_hd")
            disc:SetSize(16, 16)
            disc:SetPoint("TOPLEFT", card, "TOPLEFT", x, topY + 1)
            disc:SetVertexColor(C.blueBright[1], C.blueBright[2], C.blueBright[3], 1)
            local bang = card:CreateFontString(nil, "OVERLAY")
            bang:SetFont(WeintCodex.Fonts.sansSemi, 11, "")
            if bang.SetDrawLayer then bang:SetDrawLayer("OVERLAY", 5) end
            bang:SetPoint("CENTER", disc, "CENTER", 0, 0)
            bang:SetTextColor(C.surface0[1], C.surface0[2], C.surface0[3])
            bang:SetText(active > 1 and tostring(active) or "!")
        end
    end

    local nameFont = tall and WeintCodex.Fonts.display or WeintCodex.Fonts.sansMedium
    local nameSemi = tall and WeintCodex.Fonts.displaySemi or WeintCodex.Fonts.sansSemi
    local nameSize = tall and BOSS_NAME or BOSS_NAME_MED

    local active = (selectedBoss == boss.id)
    local function SetEdge(color, alpha)
        for _, t in ipairs(edge) do
            t:SetColorTexture(color[1], color[2], color[3], alpha)
        end
    end
    local function Paint(hover)
        if art then art.Dim(hover and not active and ART_DIM_HOVER or ART_DIM) end
        if active then
            card:SetTone("accent")
            if plinth then
                WeintCodex.ApplyVerticalGradient(plinth, "washNone", "washAccentUp")
            end
            name:SetFont(nameSemi, nameSize, "")
            name:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
            if num then num:SetTextColor(C.accent[1], C.accent[2], C.accent[3]) end
            mark:Show()
            SetEdge(C.accent, 0.65)
        elseif hover then
            card:SetSurface("surface3")
            if plinth then
                WeintCodex.ApplyVerticalGradient(plinth, "washNone", "washDark")
            end
            name:SetFont(nameFont, nameSize, "")
            name:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
            if num then num:SetTextColor(C.textMuted[1], C.textMuted[2], C.textMuted[3]) end
            mark:Hide()
            SetEdge(C.borderStrong, 1.0)
        else
            card:SetTone("plain")
            if plinth then
                WeintCodex.ApplyVerticalGradient(plinth, "washNone", "washDark")
            end
            name:SetFont(nameFont, nameSize, "")
            name:SetTextColor(C.textNormal[1], C.textNormal[2], C.textNormal[3])
            if num then num:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3]) end
            mark:Hide()
            SetEdge(C.border, 0.9)
        end
    end
    Paint(false)

    card:SetScript("OnEnter", function() Paint(true) end)
    card:SetScript("OnLeave", function() Paint(false) end)
    card:SetScript("OnClick", function()
        if selectedBoss == boss.id then
            selectedBoss = nil
        else
            selectedBoss = boss.id
        end
        Redraw()
    end)

    rows[#rows + 1] = card
    return card
end

-- Eine Karte ohne Namen. Der Fall City of Dalaran: neun Kaempfe sind
-- berichtet, ihre Namen nicht. Neun leere Plaetze sagen genau das -
-- und keine Nummer, weil eine Reihenfolge ohne Namen keine ist.
local function GhostCard(f, height)
    local card = WeintCodex.CreateSurface(f, {
        tone = "flat", surface = "surface1", radius = 10,
        backdrop = "bgDark", height = height,
    })
    CardEdge(card, 0.6)
    local q = card:CreateFontString(nil, "OVERLAY")
    q:SetFont(WeintCodex.Fonts.mono, 11, "")
    q:SetPoint("LEFT", card, "LEFT", 12, 0)
    q:SetTextColor(C.textFaint[1], C.textFaint[2], C.textFaint[3])
    q:SetText("?")
    rows[#rows + 1] = card
    return card
end

-- Karten ins Raster legen, ab `top`. Setzt `f._relayout` und gibt
-- das y unter dem Raster zurueck.
local function PlaceGrid(f, cards, top, longest, height, headline, reserve)
    if #cards == 0 then return top end

    local function Apply(cols, cardW)
        for index, card in ipairs(cards) do
            local col = (index - 1) % cols
            local row = math.floor((index - 1) / cols)
            card:SetWidth(cardW)
            -- Aendert sich die Kartenbreite, aendert sich der
            -- Ausschnitt des Bildes mit - sonst zeigte eine breitere
            -- Karte denselben Streifen gestaucht (WeintCodex.Artwork).
            if cardArt[card] then cardArt[card].Fit(cardW, height) end
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", f, "TOPLEFT",
                PAD_X + col * (cardW + BOSS_GAP_X),
                top - row * (height + BOSS_GAP_Y))
        end
        return math.ceil(#cards / cols)
    end

    local cols, cardW = GridLayout(ContentWidth() - 2 * PAD_X, longest)
    local n = Apply(cols, cardW)
    gridCols, gridLongest = cols, longest

    -- Neu GEZEICHNET wird nur, wo sich das Raster wirklich aendert:
    -- eine andere Spaltenzahl, oder eine andere Kartenhoehe, weil das
    -- Fenster jetzt hohe Karten hergibt (oder nicht mehr). Sonst
    -- ruecken die Karten still nach.
    f._relayout = function()
        local c, w = GridLayout(ContentWidth() - 2 * PAD_X, longest)
        local h = GridCardHeight(top, math.ceil(#cards / c), headline, reserve, w)
        if c ~= cols or h ~= height then
            Redraw()
        else
            Apply(c, w)
        end
    end

    return top - n * height - (n - 1) * BOSS_GAP_Y
end

-- Die Rubrikzeile ueber dem Raster: links "BOSSE", rechts der
-- Vorsatz der Herkunft. Er ist die eine Stelle auf der Seite, die
-- sagt, wie fest die Liste steht - und im Tooltip, warum.
--
-- OHNE ZAHL. Wie viele Bosse es sind, steht in der Tatsachenzeile im
-- Kopf; "BOSSE · 9" darueber waere dieselbe Zahl ein zweites Mal auf
-- derselben Seite.
local function SectionHead(f, y, label, source, extraLines, badgeText)
    -- Design 12/2026: unter dem Reiter "Bosse" steht keine zweite Rubrik
    -- "Bosse". Die Herkunft (und "Kaempfe" bzw. der Widerspruch) rueckt
    -- rechts in die Reiterleiste - nichts davon faellt weg, die Seite
    -- spart die Zeile (Nichts muss scrollen).
    local strip = WeintCodex.DungeonPages.tabStrip
    if strip and strip._fresh then
        local text = badgeText or (source and S.Label(source))
        local parts = {}
        if label ~= "Bosse" then parts[#parts + 1] = label end
        if text then parts[#parts + 1] = text end
        if #parts > 0 then
            local host = HoverEyebrow(strip, table.concat(parts, " · "), { color = "warningBright", size = 10, justify = "RIGHT" })
            host:SetPoint("RIGHT", strip, "RIGHT", 0, 0)
            -- 1.1.0.3: die Reiter weichen der Herkunft (lag darunter).
            local sw, hw = strip._fullW or strip:GetWidth() or 0, host:GetWidth() or 0
            if strip.bar and strip.bar.Refit and sw > 0 and hw > 0 then strip.bar:Refit(sw - hw - 16) end
            local lines = { source and S.Why(source) or nil }
            for _, extra in ipairs(extraLines or {}) do lines[#lines + 1] = extra end
            Tooltip(host, "Woher das stammt", lines)
            rows[#rows + 1] = host
            WeintCodex.DungeonPages.tabBadge = host
        end
        strip._fresh = nil
        return y
    end
    -- Eine Stufe heller als die Rubriken der Kontextkarte
    -- ("Besonderheiten", "Aufstellung"): der Bossabschnitt ist der
    -- Inhalt der Seite, jene sind sein Anhang. Die Rangfolge steht
    -- damit im Grau und nicht in einer zweiten Farbe.
    local rubric = WeintCodex.Eyebrow(f, label, { color = "textMuted", size = 11 })
    rubric:SetPoint("TOPLEFT", f, "TOPLEFT", PAD_X, y - 6)
    rows[#rows + 1] = rubric

    local host
    local text = badgeText or (source and S.Label(source))
    if text then
        host = HoverEyebrow(f, text, { color = "warningBright", size = 10, justify = "RIGHT" })
        host:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD_X, y - 6)
        local lines = { source and S.Why(source) or nil }
        for _, extra in ipairs(extraLines or {}) do lines[#lines + 1] = extra end
        Tooltip(host, "Woher das stammt", lines)
        rows[#rows + 1] = host
    end

    -- DIE ABSCHNITTSLINIE. Aus einer Rubrik wird damit ein Abschnitt:
    -- die Linie laeuft von der Rubrik bis zum Vorsatz der Herkunft
    -- (oder bis zum Seitenrand, wo es keinen gibt) und bindet zusammen,
    -- was darunter als Raster steht. Sie haengt an den beiden Texten
    -- und nicht an gerechneten Breiten - was der Client wirklich setzt,
    -- weiss nur er.
    local rule = f:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(1)
    rule:SetPoint("LEFT", rubric, "RIGHT", 14, -1)
    if host then
        rule:SetPoint("RIGHT", host, "LEFT", -14, 0)
    else
        rule:SetPoint("RIGHT", f, "RIGHT", -PAD_X, 0)
    end
    rule:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)

    return y - SECTION_H
end

-- Ein kurzer Absatz unter dem Raster (Vollstaendigkeit) oder an
-- seiner Stelle (kein Bestand). Gibt das y darunter zurueck.
local function Note(f, y, text, color, size)
    local fs, h = WeintCodex.Paragraph(f, text, {
        width = LayoutWidth() - 2 * PAD_X, size = size or 12, color = color or "textDim",
    })
    fs:SetPoint("TOPLEFT",  f, "TOPLEFT",   PAD_X, y)
    fs:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD_X, y)
    rows[#rows + 1] = fs
    return y - h
end

-- Zeichnet den ganzen Bossabschnitt und gibt das y darunter zurueck.
-- Vier Zustaende, vier Bilder - keiner davon ist eine leere Liste.
-- `bossOpen` sagt, ob unter dem Raster gerade ein Boss steht. Davon
-- haengt EIN Absatz ab: die Vollstaendigkeitszeile ("14 Kaempfe sind
-- bekannt, ihre Reihenfolge nicht"). Ohne Boss traegt sie die Spalte
-- BESONDERHEITEN der Kontextkarte, mit Boss gibt es die Spalte nicht
-- - dann steht der Satz hier. So steht er in JEDEM Zustand genau
-- einmal, nach derselben Regel wie die Herkunft.
local function DrawBosses(f, y, dungeon, bossOpen)
    local named = D.HasBosses(dungeon) and #dungeon.bosses or nil
    local total = D.BossCount(dungeon)

    -- Namen liegen vor.
    if named then
        local wings = D.Wings(dungeon)
        local completeness = CompletenessLine(dungeon)
        y = SectionHead(f, y, "Bosse", D.BossSource(dungeon), { completeness })

        local shown = dungeon.bosses
        if wings then
            local known = false
            for _, wing in ipairs(wings) do
                if wing == selectedWing then known = true end
            end
            if not known then selectedWing = wings[1] end
            shown = D.BossesInWing(dungeon, selectedWing)

            local items, selected = {}, 1
            for index, wing in ipairs(wings) do
                items[index] = { text = wing .. " · " .. #D.BossesInWing(dungeon, wing), key = wing }
                if wing == selectedWing then selected = index end
            end
            local tabs = WeintCodex.CreateSegmentedControl(f, {
                items = items, selected = selected, backdrop = "bgDark",
                onSelect = function(key)
                    selectedWing = key
                    selectedBoss = nil
                    Redraw()
                end,
            })
            tabs:SetPoint("TOPLEFT", f, "TOPLEFT", PAD_X, y)
            rows[#rows + 1] = tabs
            y = y - 38 - 10
        end

        -- Die Kopfzeile der Karten gibt es nur, wo sie etwas traegt:
        -- eine Nummer (nur bei bekannter Reihenfolge) oder ein
        -- Kennzeichen. Ist in der GANZEN gezeigten Liste keines von
        -- beidem da, sind alle Karten flach - und zwar alle, damit
        -- das Raster eine Zeilenhoehe hat und keine zwei.
        local headline, longest = false, 1
        for _, boss in ipairs(shown) do
            if boss.order or BossTag(boss) then headline = true end
            -- 6.29.6.0: Ein eigenes Bossbild traegt die hohe Karte auch
            -- ohne Nummer und Kennzeichen - auf der flachen Karte gaebe
            -- es kein Bild (Excavation Site: ungeordnet, ohne Kennzeichen).
            if WeintCodex.Art and WeintCodex.Art.Boss(dungeon and dungeon.id, boss.id) then
                headline = true
            end
            local len = WeintCodex.Utf8Len(boss.name or "?")
            if len > longest then longest = len end
        end

        -- Erst die Spalten, dann die Zeilen, dann die Hoehe: wie hoch
        -- eine Karte werden darf, haengt daran, wie viele Zeilen das
        -- Raster bekommt - und die Karte muss ihre Hoehe kennen, bevor
        -- sie gebaut wird. Was unter dem Raster noch steht, zaehlt
        -- dabei mit (siehe GridCardHeight).
        local reserve = 0
        if completeness and bossOpen then
            local cols = math.floor((LayoutWidth() - 2 * PAD_X) / (11 * 0.60))
            reserve = 6 + WeintCodex.EstimateLines(completeness, cols) * (11 + 3)
        end

        local cols, cardW = GridLayout(ContentWidth() - 2 * PAD_X, longest)
        local height = GridCardHeight(y, math.ceil(#shown / cols), headline,
            reserve, cardW)

        local cards = {}
        for _, boss in ipairs(shown) do
            cards[#cards + 1] = BossCard(f, boss, height, headline, dungeon, cardW)
        end
        y = PlaceGrid(f, cards, y, longest, height, headline, reserve)

        if completeness and bossOpen then
            y = Note(f, y - 6, completeness, "textFaint", 11)
        end
        return y

    -- Die Anzahl liegt vor, die Namen nicht.
    elseif total then
        y = SectionHead(f, y, "Kämpfe", dungeon.countSource or S.COMMUNITY,
            { "Berichtet sind " .. total .. " Kämpfe. Ihre Namen sind es nicht - und "
              .. "die wenigen, die kursieren, ergeben keine Liste, sondern einen "
              .. "Ausschnitt." })
        local cards = {}
        for _ = 1, total do cards[#cards + 1] = GhostCard(f, BOSS_H_FLAT) end
        y = PlaceGrid(f, cards, y, 1, BOSS_H_FLAT, false)

        local text = total .. " Kämpfe berichtet, Namen unbekannt."
        if dungeon.partial and dungeon.partial.names then
            text = text .. " Bisher benannt (" .. #dungeon.partial.names .. " von "
                .. total .. "): " .. table.concat(dungeon.partial.names, ", ") .. "."
        end
        return Note(f, y - 10, text, "textFaint", 11)

    -- Zwei Quellen, die einander widersprechen, ergeben keine Liste -
    -- sie ergeben einen offenen Punkt, und der steht hier als solcher.
    elseif dungeon.conflict then
        y = SectionHead(f, y, "Bosse", nil, nil, "Quellen widersprechen sich")
        f._relayout = nil
        return Note(f, y, dungeon.conflict, "textMuted", 12)

    -- Gar nichts. Auch das ist eine Auskunft, und sie steht da.
    else
        y = SectionHead(f, y, "Bosse", nil, nil, nil)
        f._relayout = nil
        return Note(f, y, "Welche Bosse in " .. dungeon.name .. " stehen, hat Blizzard "
            .. "nicht veröffentlicht, und von Spielern ist dazu nichts gesammelt. "
            .. "WeintCodex trägt die Liste nach, wenn es eine gibt, und erfindet "
            .. "sie bis dahin nicht.", "textMuted", 12)
    end
end
-- Passt neben den Titel einer Kontextkarte noch ein zweites Element
-- (der Weg zurueck zur Uebersicht), ohne ihn zu ueberlagern?
-- Gerechnet mit derselben Kennzahl wie jede andere Textbreite hier
-- (0,60 em je Zeichen), und gegen die SCHMALSTE Breite, die die Karte
-- haben kann - mit offenem Detailbereich sind das 192 px, und da
-- passt neben einem Bossnamen kein Satz mehr. Dann steht dort das
-- blosse Kreuz.
local function HintFits(title, titleSize, hint, hintSize)
    local inner = MinContentWidth() - 2 * PAD_X - 2 * CARD_PAD
    local need  = WeintCodex.Utf8Len(title or "") * titleSize * 0.60
                + 16
                + WeintCodex.Utf8Len(hint or "") * hintSize * 0.60
    return inner >= need
end

--------------------------------------------------
-- 3. Die Kontextkarte
--------------------------------------------------
-- EINE Karte, mit Kopf und Koerper. Der Koerper ist ein Bildlauffeld:
-- passt der Inhalt, ist die Karte genau so hoch wie er; passt er
-- nicht, nimmt die Karte den Platz bis zum Fensterrand und rollt.
-- Das ist die eine Flaeche der Seite, die rollen darf - und sie
-- rollt nur, wenn der Bot mehr geschickt hat, als das Fenster zeigt.
--
-- SIE IST DIE DRITTE EBENE, NICHT DIE ERSTE. Bis 5.2.0.4 war sie
-- ohne ausgewaehlten Boss die groesste Flaeche der Seite und trug
-- eine einzige Auskunft (die Aufstellung) plus den Satz, dass hier
-- gleich etwas stehen koennte. Jetzt steht ueber ihr ein Raster, das
-- den Platz nimmt, den es braucht, und sie traegt in beiden
-- Zustaenden etwas, das es ohne sie nicht gaebe.
--
-- opts:
--   eyebrow, title, titleFont, titleSize
--   onClose            Weg zurueck, rechts oben im Kartenkopf
--   closeText          Beschriftung dafuer, wo sie neben den Titel
--                      passt (HintFits); sonst das blosse Kreuz
--   build(inner, w)    zeichnet den Koerper in `inner`, `w` ist die
--                      kleinste Breite; gibt die Hoehe zurueck
--
-- Gibt das y unter der Karte zurueck.

local function DetailCard(f, y, opts)
    local card = WeintCodex.CreateSurface(f, { tone = "plain", radius = 14, backdrop = "bgDark" })
    card:SetPoint("TOPLEFT",  f, "TOPLEFT",   PAD_X, y)
    card:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD_X, y)
    rows[#rows + 1] = card

    local headY = -CARD_PAD
    if opts.eyebrow then
        local eb = WeintCodex.Eyebrow(card, opts.eyebrow, { color = "textDim", size = 10 })
        eb:SetPoint("TOPLEFT", card, "TOPLEFT", CARD_PAD, headY)
        headY = headY - 16
    end

    -- OHNE TITEL GIBT ES KEINEN KOPF. Die Karte ohne Boss traegt
    -- seit 5.2.0.6 zwei Rubriken IN ihrem Koerper (Besonderheiten,
    -- Aufstellung) und darueber keinen dritten Namen mehr - ein Titel
    -- "Aufstellung" ueber einer Spalte "Aufstellung" waere dasselbe
    -- Wort zweimal, und die Zeile dafuer waere Luft.
    local titleSize = opts.titleSize or 20
    if opts.title then
        local title = card:CreateFontString(nil, "OVERLAY")
        title:SetFont(opts.titleFont or WeintCodex.Fonts.display, titleSize, "")
        title:SetPoint("TOPLEFT", card, "TOPLEFT", CARD_PAD, headY)
        title:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
        title:SetText(opts.title)
        headY = headY - titleSize - 8
    end

    -- DER WEG ZURUECK. Dass das Raster oben stehen bleibt, sagt schon,
    -- dass es die Uebersicht noch gibt; dass man aus dem Boss wieder
    -- herauskommt, sagt erst dieser Knopf. Er traegt seine
    -- Beschriftung, wo sie danebenpasst - in einer 192 px schmalen
    -- Karte bleibt es beim Kreuz, das an derselben Stelle dasselbe
    -- tut.
    if opts.onClose then
        local label = opts.closeText
            and HintFits(opts.title or "", titleSize, opts.closeText .. "    ", 12)
            and opts.closeText or nil
        local close = WeintCodex.CreateButton(card, {
            kind   = "ghost",
            text   = label or "\195\151",
            width  = label and (WeintCodex.Utf8Len(label) * 12 * 0.60 + 28) or 28,
            height = 28,
            size   = label and 12 or 15,
            radius = 8, backdrop = "cardTop", onClick = opts.onClose,
        })
        close:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, -12)
    end

    local headH = -headY

    -- DIE BRUECKE ZWISCHEN KARTE UND KARTE. Wer eine Bosskarte
    -- anklickt, soll hier dasselbe Motiv wiederfinden - sonst ist die
    -- Auswahl ein Sprung und keine Vertiefung. Das Bild steht
    -- deshalb HINTER dem Kopf dieser Karte, in derselben Sprache wie
    -- auf dem Raster: Ausschnitt gerechnet, Schleier nach links,
    -- unten in die Karte auslaufend.
    --
    -- ES KOSTET KEINEN PIXEL. Die Karte wird dadurch nicht hoeher und
    -- ihr Koerper nicht kuerzer - das Bild liegt auf der BACKGROUND-
    -- Ebene unter allem, was hier ohnehin stand, und laeuft unterhalb
    -- des Kopfes fast schwarz aus. Der Detailbereich bleibt damit
    -- genau der, der er war; gaebe es dafuer eine eigene Bildzeile,
    -- waere es ein Umbau, und einer haette das Hoehenbudget der Seite
    -- neu zu beweisen (siehe MIN_DETAIL_H).
    --
    -- Ohne Eintrag passiert hier nichts (WeintCodex.Artwork gibt dann
    -- nil zurueck), und die Karte sieht aus wie vorher.
    WeintCodex.Artwork(card, opts.art, {
        width    = ContentWidth() - 2 * PAD_X,
        band     = headH + ART_BLEED,
        dim      = ART_DIM_DETAIL,
        left     = "artLeft",
        foot     = headH + ART_BLEED,
        footTone = "artFade",
    })

    -- Der Koerper. Breite im Spiel aus dem Rahmen, im Prueflauf aus
    -- dem Budget; die Schaetzung der Absaetze rechnet immer mit dem
    -- Budget.
    local sf, inner = WeintCodex.CreateScrollArea(card, CARD_PAD, -headH, 100, 100, true)
    sf:ClearAllPoints()
    sf:SetPoint("TOPLEFT",     card, "TOPLEFT",      CARD_PAD, -headH)
    sf:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -CARD_PAD - BAR_W, CARD_PAD)
    inner:SetWidth(ContentWidth() - 2 * PAD_X - 2 * CARD_PAD - BAR_W)
    sf.scrollBarHideable = true
    sf:HookScript("OnSizeChanged", function(self, w)
        if type(w) == "number" and w > 0 then inner:SetWidth(w) end
    end)

    local needed = opts.build(inner, BodyWidth()) or 0
    inner:SetHeight(math.max(1, needed))

    local remaining = AvailableHeight() + y - PAD_Y
    local wanted    = headH + needed + CARD_PAD
    local bar       = sf.WCScrollBar

    if wanted <= remaining then
        -- SO HOCH WIE IHR INHALT, KEINEN PIXEL HOEHER. Bis 5.2.0.6
        -- stand hier eine Mindesthoehe (160 px), und die machte aus
        -- einer Karte mit drei kurzen Zeilen eine halbleere Flaeche.
        -- MIN_DETAIL_H ist seither nur noch die Grenze, unterhalb
        -- derer die Seite sich selbst anzeigt (siehe unten und
        -- GridCardHeight) - keine Hoehe, die irgendetwas aufblaest.
        card:SetHeight(wanted)
        if bar then bar:Hide() end
        y = y - card:GetHeight()
    else
        -- Fuellt bis zum Rand und rollt. Unten verankert, damit die
        -- Karte mit dem Fenster mitwaechst, ohne neu zu zeichnen.
        card:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -PAD_X, PAD_Y)
        if bar then bar:Show() end
        y = -(PAD_Y + AvailableHeight())
        -- Weniger als MIN_DETAIL_H waere keine Karte, sondern ein
        -- Schlitz - dann ist die Bosszeile zu hoch, nicht der Text zu
        -- lang, und der Prueflauf soll es so sehen.
        if remaining < MIN_DETAIL_H then
            y = y - (MIN_DETAIL_H - remaining)
        end
    end

    sf:SetVerticalScroll(0)
    if sf.UpdateScrollChildRect then sf:UpdateScrollChildRect() end
    return y
end

-- Ein Zwischentitel im Kartenkoerper.
local function BodyHeading(inner, y, text)
    local h = WeintCodex.Label(inner, text, { color = "textBright", size = 13,
        font = WeintCodex.Fonts.sansSemi })
    h:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, y)
    return y - 20
end

local function BodyText(inner, y, text, width, opts)
    opts = opts or {}
    local fs, h = WeintCodex.Paragraph(inner, text, {
        width = width, size = opts.size or 13, color = opts.color or "textMuted",
    })
    fs:SetPoint("TOPLEFT",  inner, "TOPLEFT",  0, y)
    fs:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, y)
    return y - h
end

--------------------------------------------------
-- Beute und Quests (6.5.0.0, data/dungeon_journal.lua)
--------------------------------------------------
-- NAME, FARBE UND BILD FRAGT DIE SEITE DEN CLIENT. Der Bestand kennt
-- den englischen Namen und die berichtete Qualitaet - das ist der
-- Rueckfall, solange der Client den Gegenstand noch nicht geladen hat
-- (dann kommt GET_ITEM_INFO_RECEIVED, und die Zeile zieht nach). Was
-- ein Gegenstand kann, steht nirgends im Bestand: das sagt der
-- Tooltip des Spiels, mit Vergleich zur eigenen Ausruestung.
-- Umschalt+Klick legt den Link in die Chatzeile, wie ueberall im Spiel.

local J = WeintCodex.DungeonJournal
local ITEM_ROW_H = 22
local JOURNAL_RUBRIC_H = 18   -- wie COL_RUBRIC_H unten (dort erst spaeter definiert)
local QUESTION_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

local pendingItems = {}   -- [itemID] = { Zeilen, die auf den Client warten }

local function ItemInfo(id)
    local name, link, quality, icon
    local ci = _G.C_Item
    if ci and ci.GetItemInfo then
        local ok, n, l, q, _, _, _, _, _, _, tex = pcall(ci.GetItemInfo, id)
        if ok then name, link, quality, icon = n, l, q, tex end
    elseif _G.GetItemInfo then
        local ok, n, l, q, _, _, _, _, _, _, tex = pcall(_G.GetItemInfo, id)
        if ok then name, link, quality, icon = n, l, q, tex end
    end
    if type(icon) == "nil" then
        if ci and ci.GetItemIconByID then
            local ok, tex = pcall(ci.GetItemIconByID, id)
            if ok then icon = tex end
        elseif _G.GetItemIcon then
            local ok, tex = pcall(_G.GetItemIcon, id)
            if ok then icon = tex end
        end
    end
    return name, link, quality, icon
end

local function QualityRGB(q)
    local t = _G.ITEM_QUALITY_COLORS and type(q) == "number" and _G.ITEM_QUALITY_COLORS[q]
    if type(t) == "table" and type(t.r) == "number" then return t.r, t.g, t.b end
    return C.textNormal[1], C.textNormal[2], C.textNormal[3]
end

local function PaintItemRow(row)
    -- 1.4.0.0: Gegenstaende, die der Server (noch) nicht kennt, fragt der
    -- Client vergeblich ab - Name aus dem Bestand, Fragezeichen, fertig.
    if row.notYet then
        row.label:SetText(row.fallbackName or ("Gegenstand " .. row.itemID))
        row.label:SetTextColor(QualityRGB(row.fallbackQuality))
        row.icon:SetTexture(QUESTION_ICON)
        return true
    end
    local name, _, quality, icon = ItemInfo(row.itemID)
    row.label:SetText(type(name) == "string" and name or row.fallbackName)
    local q = type(quality) == "number" and quality or row.fallbackQuality
    row.label:SetTextColor(QualityRGB(q))
    row.icon:SetTexture(icon or QUESTION_ICON)
    return type(name) == "string"
end

WeintCodex.DungeonPages.pendingItems = pendingItems
local itemEvents = CreateFrame("Frame")
WeintCodex.DungeonPages.itemEvents = itemEvents
itemEvents:RegisterEvent("GET_ITEM_INFO_RECEIVED")
itemEvents:SetScript("OnEvent", WeintCodex.Measured("Dungeonseiten", function(_, _, itemID)
    local list = pendingItems[itemID]
    if not list then return end
    pendingItems[itemID] = nil
    for _, row in ipairs(list) do
        if row:IsShown() then PaintItemRow(row) end
    end
end))

-- Eine Gegenstandszeile: Bild, Name in Qualitaetsfarbe, Platz rechts.
-- `chance` (1.4.0.0): Dropchance in ganzen Prozent, nil = unbekannt (dann
-- steht keine Zahl da, nie "0 %"). Gegenstaende, die der Server noch nicht
-- kennt (J.NotYet), sagen das rechts statt des Platzes.
local function ItemRow(parent, y, w, id, name, slot, quality, prefix, chance)
    WeintCodex.DungeonPages.itemRows = (WeintCodex.DungeonPages.itemRows or 0) + 1
    local row = CreateFrame("Button", nil, parent)
    row:SetHeight(ITEM_ROW_H)
    row:SetPoint("TOPLEFT",  parent, "TOPLEFT",  0, y)
    row:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y)
    row.notYet = J and J.NotYet and J.NotYet(id)
    row.itemID, row.fallbackName, row.fallbackQuality = id, name or (not row.notYet and "lädt …" or nil), quality
    if row.notYet then
        slot = "noch nicht im Spiel"
    elseif chance then
        slot = (slot and (slot .. " · ") or "") .. chance .. " %"
    end

    local hl = row:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(row)
    hl:SetColorTexture(C.textBright[1], C.textBright[2], C.textBright[3], 0.06)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(18, 18)
    row.icon:SetPoint("LEFT", row, "LEFT", 2, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local slotText
    if slot then
        slotText = WeintCodex.Label(row, slot, { size = 11, color = "textFaint", justify = "RIGHT" })
        slotText:SetPoint("RIGHT", row, "RIGHT", -2, 0)
    end
    row.label = WeintCodex.Label(row, name, { size = 12, font = WeintCodex.Fonts.sansMedium })
    row.label:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
    if slotText then row.label:SetPoint("RIGHT", slotText, "LEFT", -8, 0) end
    row.label:SetWordWrap(false)
    if prefix then
        local pre = WeintCodex.Label(row, prefix, { size = 11, color = "textFaint" })
        pre:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
        row.label:ClearAllPoints()
        row.label:SetPoint("LEFT", pre, "RIGHT", 4, 0)
        if slotText then row.label:SetPoint("RIGHT", slotText, "LEFT", -8, 0) end
    end

    if not PaintItemRow(row) then
        pendingItems[id] = pendingItems[id] or {}
        table.insert(pendingItems[id], row)
        local ci = _G.C_Item
        if ci and ci.RequestLoadItemDataByID then pcall(ci.RequestLoadItemDataByID, id) end
    end

    row:SetScript("OnEnter", function(self)
        if not _G.GameTooltip then return end
        _G.GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.notYet then
            _G.GameTooltip:SetText(self.fallbackName or ("Gegenstand " .. self.itemID))
            _G.GameTooltip:AddLine("Der Server kennt diesen Gegenstand noch nicht.", 0.7, 0.7, 0.7, true)
        elseif _G.GameTooltip.SetItemByID then
            _G.GameTooltip:SetItemByID(self.itemID)
        else
            _G.GameTooltip:SetText(self.fallbackName)
        end
        _G.GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function()
        if _G.GameTooltip then _G.GameTooltip:Hide() end
    end)
    -- Design 12/2026 (Inventur A9, Querverweis): "Auf Wunschliste" direkt
    -- an der Beute. Rechtsklick nimmt auf bzw. heraus; der Stern zeigt
    -- den Stand derselben Wunschliste wie die Seite Beute.
    local LB = WeintCodex.LootBook
    if LB and LB.IsWished and LB.ToggleWish and not row.notYet then
        row.wish = WeintCodex.Label(row, "", { size = 11, color = "warningBright" })
        row.wish:SetPoint("RIGHT", row.icon, "LEFT", 0, 0)
        row.wish:SetPoint("LEFT", row, "LEFT", -12, 0)
        local function PaintWish() row.wish:SetText(LB.IsWished(id) and "j[" or "") end
        PaintWish()
        row.PaintWish = PaintWish
        if row.RegisterForClicks then row:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    end
    row:HookScript("OnEnter", function(self)
        if self.wish and _G.GameTooltip and _G.GameTooltip.AddLine then
            _G.GameTooltip:AddLine(LB.IsWished(self.itemID) and "Rechtsklick: von der Wunschliste nehmen"
                or "Rechtsklick: auf die Wunschliste", C.textMuted[1], C.textMuted[2], C.textMuted[3])
            _G.GameTooltip:Show()
        end
    end)
    row:SetScript("OnClick", function(self, button)
        if button == "RightButton" and self.wish then
            LB.ToggleWish(self.itemID)
            self.PaintWish()
            return
        end
        local _, link = ItemInfo(self.itemID)
        if link and _G.IsModifiedClick and _G.IsModifiedClick("CHATLINK") and _G.ChatEdit_InsertLink then
            WeintCodex.UIKit.ChatTouch("Link aus Codex", _G.ChatEdit_InsertLink, link)
        end
    end)
    return y - ITEM_ROW_H
end

-- Herkunft einer Journal-Auskunft, eine Zeile, klein.
-- Seit 6.14.0.0 mit Herkunft als Argument: Journal, ForeverGuide, Classic.
local function JournalSource(inner, y, w, src)
    local label = S.Label(src or J.SOURCE)
    if not label then return y end
    return BodyText(inner, y - 2, label, w, { size = 10, color = "warningBright" })
end

-- Faehigkeiten eines Bosses (1.4.0.0, Wunsch: "Erklaerung von Bossen, was
-- gemacht werden muss"). Welche Zauber ein Boss hat, steht im Abgleich
-- (Zaubernummern aus den Clienttabellen); Name und Beschreibung nennt der
-- Client selbst - geschrieben wird hier nichts. Nennt er keinen Namen, faellt
-- die Zeile weg. Was eine Rolle tun soll, kommt weiter nur vom Bot.
function WeintCodex.DungeonPages.AbilityText(spellID)
    local K = WeintCodex.UIKit
    local function Plain(v) if K and K.Plain then return K.Plain(v) end return v end
    local cs = _G.C_Spell
    if not (cs and cs.GetSpellName) then return nil end
    local ok, name = pcall(cs.GetSpellName, spellID)
    name = ok and Plain(name) or nil
    if type(name) ~= "string" or name == "" then return nil end
    local desc
    if cs.GetSpellDescription then
        local ok2, d = pcall(cs.GetSpellDescription, spellID)
        d = ok2 and Plain(d) or nil
        if type(d) == "string" and d ~= "" then desc = d end
    end
    return name, desc
end

local function DrawAbilities(inner, y, w, dungeon, boss)
    local ids = J and J.Abilities and J.Abilities(dungeon.id, boss.id) or {}
    local any = false
    for _, id in ipairs(ids) do
        local name, desc = WeintCodex.DungeonPages.AbilityText(id)
        if name then
            if not any then y = BodyHeading(inner, y, "Fähigkeiten") any = true end
            -- 1.0.6.11: die Wirkung dahinter, wie an den Leisten im Kampf.
            local BMod = WeintCodex.UIBossMod
            local eff = desc and BMod and BMod.EffectIn and BMod.EffectIn(desc)
            y = BodyText(inner, y, WeintCodex.ColorText("textBright", name)
                .. (eff and WeintCodex.ColorText("warningBright", "  ·  " .. eff.label) or ""), w, { size = 12 }) - 2
            if desc then y = BodyText(inner, y, desc, w, { size = 11, color = "textMuted" }) - 6 end
        end
    end
    if not any then return y end
    y = BodyText(inner, y - 2, "Fähigkeiten und Texte aus dem Spiel; welcher Boss sie hat: von Spielern gesammelt.", w,
        { size = 10, color = "warningBright" })
    return y - 14
end

-- 1.0.17.0 (Wunsch: "Boss Tipps direkt im Addon, so wie Naowh"): ein Tipp je
-- Boss, von Spielern gesammelt, auf Englisch wie gesammelt. Ohne Tipp nichts.
local function DrawTip(inner, y, w, dungeon, boss)
    local tip = J and J.Tip and J.Tip(dungeon.id, boss.id)
    if not tip then return y end
    y = BodyHeading(inner, y, "Tipp")
    y = BodyText(inner, y, tip, w, { size = 12 }) - 4
    y = BodyText(inner, y, "Von Spielern gesammelt.", w, { size = 10, color = "textMuted" })
    return y - 14
end

-- 1.0.17.0: Schalter fuer das kleine Fenster beim Anvisieren eines Bosses
-- (ui/bosstarget.lua) - Wunsch: "abschaltbar im Dungeonkompendium". Seit
-- 1.1.1.0 je Boss ("nur wenn man im Kompendium den Haken fuer den Boss
-- entfernt"); der Schalter fuer alle Bosse steht unter Bosskaempfe.
local function DrawTargetToggle(inner, y, w, dungeon, boss)
    local BTg = WeintCodex.UIBossTarget
    if not (BTg and BTg.BossOn) then return y end
    local toggle = WeintCodex.CreateToggle(inner, {
        width       = w,
        label       = "Fenster beim Anvisieren dieses Bosses",
        description = BTg.Enabled() and "Zeigt Tipp und Fähigkeiten, sobald er im Ziel ist – jedes Mal, auch nach dem Schließen."
            or "Für alle Bosse ausgeschaltet (Einstellungen, Verweise & Seiten).",
        get = function() return BTg.BossOn(dungeon.id, boss.id) end,
        set = function(v) BTg.SetBossOn(dungeon.id, boss.id, v) end,
    })
    toggle:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, y)
    toggle:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, y)
    toggle:Sync()
    return y - toggle:GetHeight() - 12
end

-- Beute eines Bosses. Gibt y zurueck, unveraendert, wenn keine berichtet ist.
local function DrawLoot(inner, y, w, dungeon, boss)
    local loot = J and J.Loot(dungeon.id, boss.id) or {}
    if #loot == 0 then return y end
    y = BodyHeading(inner, y, "Beute")
    for _, e in ipairs(loot) do
        y = ItemRow(inner, y, w, e[1], e[2], e[3], e[4], e.from and (e.from .. ":") or nil, e.chance)
    end
    y = JournalSource(inner, y - 4, w, J.LootSource and J.LootSource(dungeon.id, boss.id))
    return y - 14
end

local FACTION_TEXT = { alliance = "Allianz", horde = "Horde", both = "Beide Fraktionen" }
local CLASS_TEXT = { WARLOCK = "Nur Hexenmeister" }
-- Klassen in Worten (Abgleich 6.14.0.0: Klassenquests in den Dungeons).
local CLASS_NAME = {
    WARRIOR = "Krieger", PALADIN = "Paladin", HUNTER = "Jäger", ROGUE = "Schurke", PRIEST = "Priester",
    SHAMAN = "Schamane", MAGE = "Magier", WARLOCK = "Hexenmeister", DRUID = "Druide",
}

local function PlayerFaction()
    local f = _G.UnitFactionGroup and _G.UnitFactionGroup("player")
    f = type(f) == "string" and f:lower() or nil
    if f == "alliance" or f == "horde" then return f end
    return nil
end

local function QuestTitle(q)
    local ql = _G.C_QuestLog
    if ql and ql.GetTitleForQuestID then
        local ok, t = pcall(ql.GetTitleForQuestID, q.id)
        if ok and type(t) == "string" and t ~= "" then return t end
    end
    return q.name
end

local function Money(copper)
    local g = math.floor(copper / 10000)
    local sv = math.floor((copper % 10000) / 100)
    local c = copper % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = g .. " Gold" end
    if sv > 0 then parts[#parts + 1] = sv .. " Silber" end
    if c > 0 then parts[#parts + 1] = c .. " Kupfer" end
    return table.concat(parts, " ")
end

local function Thousands(n)
    local s = tostring(n)
    while true do
        local r, k = s:gsub("^(%d+)(%d%d%d)", "%1.%2")
        s = r
        if k == 0 then break end
    end
    return s
end

-- "Auf der Karte": oeffnet die Weltkarte auf der Zone des Gebers (bzw.
-- dem Fundort des Startgegenstands) und setzt dort eine Marke
-- (modules/questmap.lua). Nur wo J.PLACES eine Lage kennt.
-- 6.5.1.1 (Beta-Test: "sehr unscheinbar"): ein Knopf mit Flaeche und
-- Rand im gedaempften Akzent statt einer Textzeile - er ist die eine
-- Handlung in der Questkachel.
local MAP_LINK_H = 24
-- `text`/`title` (6.14.0.0): derselbe Knopf fuer den Eingang eines
-- Dungeons - eigene Beschriftung, Titel der Marke statt einer Quest.
local function MapLink(parent, y, place, q, text, title)
    local QM = WeintCodex.QuestMap
    if not QM then return y end
    WeintCodex.DungeonPages.mapLinks = (WeintCodex.DungeonPages.mapLinks or 0) + 1
    text = text or (place.item and ("Fundort auf der Karte: " .. place.who) or "Questgeber auf der Karte zeigen")
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(MAP_LINK_H)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, y)
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(b)
    local function Paint(hover)
        local s = hover and C.accentDim or C.surface3
        bg:SetColorTexture(s[1], s[2], s[3], 1)
    end
    Paint(false)
    WeintCodex.DrawSlimBorder(b, "accentDim", 1, 1)
    local mark = b:CreateTexture(nil, "ARTWORK")
    mark:SetSize(8, 8)
    mark:SetPoint("LEFT", b, "LEFT", 10, 0)
    mark:SetColorTexture(C.accentBright[1], C.accentBright[2], C.accentBright[3], 1)
    if mark.SetRotation then pcall(mark.SetRotation, mark, math.pi / 4) end
    local fs = WeintCodex.Label(b, text, { size = 12, color = "textBright", font = WeintCodex.Fonts.sansSemi })
    fs:SetPoint("LEFT", mark, "RIGHT", 8, 0)
    fs:SetWordWrap(false)
    b:SetWidth(40 + math.ceil(WeintCodex.Utf8Len(text) * 12 * 0.56))
    b.place, b.quest, b.title = place, q, title
    b:SetScript("OnEnter", function(self)
        Paint(true)
        local gt = _G.GameTooltip
        if not gt then return end
        gt:SetOwner(self, "ANCHOR_RIGHT")
        gt:SetText(self.place.who, C.textBright[1], C.textBright[2], C.textBright[3])
        local zone = QM.MapName(self.place.map)
        if zone then gt:AddLine(zone, C.textNormal[1], C.textNormal[2], C.textNormal[3]) end
        gt:AddLine("Klick: Weltkarte mit Marke öffnen. Lage von Spielern gesammelt.",
            C.textMuted[1], C.textMuted[2], C.textMuted[3], true)
        gt:Show()
    end)
    b:SetScript("OnLeave", function()
        Paint(false)
        if _G.GameTooltip then _G.GameTooltip:Hide() end
    end)
    b:SetScript("OnClick", function(self)
        QM.Show(self.place, self.title or QuestTitle(self.quest))
    end)
    return y - MAP_LINK_H - 6
end
WeintCodex.DungeonPages.MapLink = MapLink

-- Geber oder Abgabe in Worten: der Text des Journals, sonst (Abgleich mit
-- ForeverGuide, 6.14.0.0) der NPC mit Gebiet aus dem Client - oder "im
-- Dungeon", wo er drinnen steht. nil: nichts bekannt, keine Zeile.
local function NpcText(text, npc)
    if type(text) == "string" and text ~= "" then return text end
    if type(npc) ~= "table" then return nil end
    if npc.inside then return npc.name .. ", im Dungeon" end
    local QM = WeintCodex.QuestMap
    local zone = npc.map and QM and QM.MapName(npc.map)
    return zone and (npc.name .. ", " .. zone) or npc.name
end
WeintCodex.DungeonPages.NpcText = NpcText

-- Name einer Quest nach Nummer: der Client, sonst der Bestand.
local function QuestTitleById(id)
    local ql = _G.C_QuestLog
    if ql and ql.GetTitleForQuestID then
        local ok, t = pcall(ql.GetTitleForQuestID, id)
        if ok and type(t) == "string" and t ~= "" then return t end
    end
    return J.QuestName and J.QuestName(id) or ("Quest " .. id)
end

local function DrawQuestBody(inner, y, w, q)
    local title = WeintCodex.Label(inner, QuestTitle(q), { size = 14, color = "textBright",
        font = WeintCodex.Fonts.sansSemi })
    title:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, y)
    -- Breite statt eines zweiten Ankers: "RIGHT" an der Flaeche haengt
    -- auch die Hoehe an deren Mitte.
    title:SetWidth(math.max(60, w - 120))
    title:SetWordWrap(false)
    local meta = "Stufe " .. q.level .. (type(q.requires) == "number" and (" · ab " .. q.requires) or "")
    local metaFs = WeintCodex.Label(inner, meta, { size = 11, color = "textDim", justify = "RIGHT" })
    metaFs:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, y - 2)
    y = y - 20

    local tags = { FACTION_TEXT[q.faction] or "" }
    if q.class then tags[#tags + 1] = CLASS_TEXT[q.class] or q.class end
    if q.classes and #q.classes > 0 then
        local names = {}
        for _, c in ipairs(q.classes) do names[#names + 1] = CLASS_NAME[c] or c end
        tags[#tags + 1] = "Nur " .. table.concat(names, "/")
    end
    -- Rechts in derselben Zeile: der Status aus dem Client (6.9.0.7).
    local mark = WeintCodex.Label(inner, "", { size = 11, color = "textMuted", justify = "RIGHT",
        font = WeintCodex.Fonts.sansSemi })
    mark:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, y)
    inner._questMark = mark
    -- 1.0.14.2: rechts steht jetzt auch "teilbar" - die Merkmale lassen Platz.
    y = BodyText(inner, y, table.concat(tags, " · "), math.max(80, w - 170), { size = 10, color = "textFaint" }) - 2

    -- Ziel nur, wo das Journal eines geschrieben hat (Quests aus dem
    -- Abgleich tragen keins - abgeschrieben wird nicht).
    if type(q.objective) == "string" and q.objective ~= "" then
        y = BodyText(inner, y, q.objective, w, { size = 12, color = "textNormal" }) - 2
    end
    -- 1.1.29.0: wer aus der Gruppe sie auch hat - nur, wo der Client antwortet.
    local EV = WeintCodex.UIEveryday
    local grp = EV and EV.GroupText and type(q.id) == "number" and EV.GroupText(q.id)
    if grp then y = BodyText(inner, y, grp, w, { size = 11, color = "blueBright" }) end
    local giver = NpcText(q.giver, q.giverNpc)
    if giver then y = BodyText(inner, y, "Beginnt: " .. giver, w, { size = 11, color = "textMuted" }) end
    local place = J.Place and J.Place(q.id)
    if place and not place.item then y = MapLink(inner, y - 4, place, q) end
    local turnin = NpcText(q.turnin, q.turninNpc)
    if turnin then y = BodyText(inner, y, "Abgabe: " .. turnin, w, { size = 11, color = "textMuted" }) end
    -- Kette (6.14.0.0): was davor kommt, was danach.
    local chain = J.Chain and J.Chain(q.id)
    -- 1.0.8.0: die ganze Kette davor (Abgleich mit OneForAll), wo sie
    -- laenger ist als die bekannte - freiwillige Vorquests als solche.
    local full = J.OFA_CHAIN and J.OFA_CHAIN[q.id]
    if full and #full > (chain and chain.prev and #chain.prev or 0) then
        local names = {}
        for _, st in ipairs(full) do
            local t = QuestTitleById(st[1])
            if t == nil or t == "" or t:find("^Quest %d+$") then t = st[2] ~= "" and st[2] or t end
            names[#names + 1] = "„" .. tostring(t) .. "“" .. (st[3] and " (freiwillig)" or "")
        end
        y = BodyText(inner, y, "Kette davor: " .. table.concat(names, " → "), w, { size = 11, color = "textMuted" })
        if chain and chain.next then
            y = BodyText(inner, y, "Danach: „" .. QuestTitleById(chain.next) .. "“", w, { size = 11, color = "textMuted" })
        end
        chain = nil
    end
    if chain then
        if chain.prev and #chain.prev > 0 then
            local names = {}
            for _, id in ipairs(chain.prev) do names[#names + 1] = "„" .. QuestTitleById(id) .. "“" end
            y = BodyText(inner, y, "Vorher: " .. table.concat(names, ", "), w, { size = 11, color = "textMuted" })
        end
        if chain.next then
            y = BodyText(inner, y, "Danach: „" .. QuestTitleById(chain.next) .. "“", w, { size = 11, color = "textMuted" })
        end
    end

    -- 1.0.29.0: wo die Questreihe beginnt und was man dafuer braucht
    -- (Bestand der Questhilfe, von Spielern gesammelt), mit Pfeil dorthin.
    local QH = WeintCodex.UIQuestHelper
    local start = QH and QH.ChainStart and QH.ChainStart(q.id)
    if start then
        local where = start.npcName or "unbekannt"
        local QM = WeintCodex.QuestMap
        local zone = start.map and QM and QM.MapName and QM.MapName(start.map)
        if zone then where = where .. ", " .. zone end
        local need = {}
        if start.level > 0 then need[#need + 1] = "ab Stufe " .. start.level end
        if start.prof then need[#need + 1] = "Beruf ab " .. start.profMin end
        if start.rep then need[#need + 1] = start.rep end
        if start.locked then need[#need + 1] = "weitere Bedingung (Zauber oder Rang)" end
        y = BodyText(inner, y, "Questreihe beginnt (" .. start.steps .. (start.steps == 1 and " Quest" or " Quests")
            .. " davor): „" .. QuestTitleById(start.root) .. "“ bei " .. where
            .. (#need > 0 and (" · " .. table.concat(need, " · ")) or ""), w, { size = 11, color = "textMuted" })
        if start.map and QH.GuideTo then
            local b = WeintCodex.CreateButton(inner, { text = "Pfeil zum Anfang", kind = "secondary", height = 22, size = 11,
                onClick = function()
                    QH.GuideTo({ map = start.map, x = start.x, y = start.y, who = start.npc, quests = { start.root } })
                end })
            b:SetWidth(140)
            b:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, y - 2)
            y = y - 28
        end
    end

    -- 1.0.12.1: verpassbar (data/questmissable.lua).
    local closers = (WeintCodex.QuestMissable or {})[q.id]
    if closers and #closers > 0 then
        local names = {}
        for _, id in ipairs(closers) do names[#names + 1] = "„" .. QuestTitleById(id) .. "“" end
        y = BodyText(inner, y, "Nicht mehr zu bekommen, sobald " .. table.concat(names, " oder ") .. " erledigt ist (von Spielern gesammelt).", w, { size = 11, color = "warningBright" })
    end
    if q.startItem then
        y = ItemRow(inner, y - 2, w, q.startItem[1], q.startItem[2], nil, 1, "Beginnt mit:")
    end
    if place and place.item then y = MapLink(inner, y - 4, place, q) end

    local rew = {}
    if q.xp then rew[#rew + 1] = Thousands(q.xp) .. " EP (beobachtet)" end
    if q.money then rew[#rew + 1] = Money(q.money) end
    for _, r in ipairs(q.reputation or {}) do rew[#rew + 1] = r[1] .. " +" .. r[2] end
    if #rew > 0 then
        y = BodyText(inner, y - 2, "Belohnung: " .. table.concat(rew, " · "), w, { size = 11, color = "textMuted" })
    end
    if q.rewards and #q.rewards > 0 then
        if q.choice and #q.rewards > 1 then
            y = BodyText(inner, y - 2, "Eine davon zur Wahl:", w, { size = 10, color = "textFaint" })
        end
        for _, r in ipairs(q.rewards) do
            y = ItemRow(inner, y, w, r[1], r[2], nil, r[3])
        end
    end
    if q.fixed and #q.fixed > 0 then
        y = BodyText(inner, y - 2, "Dazu:", w, { size = 10, color = "textFaint" })
        for _, r in ipairs(q.fixed) do
            y = ItemRow(inner, y, w, r[1], r[2], nil, r[3])
        end
    end
    if q.note then
        y = BodyText(inner, y - 4, q.note, w, { size = 11, color = "textDim" })
    end
    for _, r in ipairs(q.followRewards or {}) do
        y = ItemRow(inner, y, w, r[1], r[2], nil, 3)
    end
    return y
end

--------------------------------------------------
-- Queststatus (6.9.0.7, Beta-Test: "ob man die Quest schon angenommen hat
-- oder die noch fehlt - schneller im Blick als mit dem Questlog
-- vergleichen")
--------------------------------------------------
-- DER CLIENT ANTWORTET, NICHT DER BESTAND. Erledigt fragt
-- C_QuestLog.IsQuestFlaggedCompleted, im Questlog GetLogIndexForQuestID
-- (bzw. IsOnQuest), abgabebereit IsComplete. Antwortet eine dieser
-- Fragen nicht (Funktion fehlt, Fehler, geheimer Wert), steht KEIN Status
-- da - "unbekannt" ist nicht "fehlt noch" (CLAUDE.md, erste Regel).
--
--   done    Erledigt               success
--   ready   Abgabebereit           successBright
--   active  Im Questlog            blueBright
--   open    Fehlt noch             warningBright
--   later   Ab Stufe N             textFaint   (fehlt, aber noch zu niedrig)
--
-- Die Zeilen werden nicht neu gezeichnet, sondern umgefaerbt (wie die
-- Gegenstandszeilen): Questereignisse kommen oft, und die Seite soll
-- dabei nicht nach oben springen.

local QUEST_STATE = {
    done   = { text = "Erledigt",      color = "success" },
    ready  = { text = "Abgabebereit",  color = "successBright" },
    active = { text = "Im Questlog",   color = "blueBright" },
    open   = { text = "Fehlt noch",    color = "warningBright" },
    later  = { text = "Ab Stufe %d",   color = "textFaint" },
    -- 1.0.12.1: geschlossen, weil eine andere Quest erledigt ist
    -- (data/questmissable.lua) - "verpasst" nur, wenn der Client es sagt.
    missed = { text = "Verpasst",      color = "textFaint" },
}
WeintCodex.DungeonPages.QUEST_STATE = QUEST_STATE

local function Plainly(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end

-- Eine Frage an den Client: (true, Antwort) oder (false) ohne Antwort.
local function Ask(fn, ...)
    if type(fn) ~= "function" then return false end
    local ok, v = pcall(fn, ...)
    if not ok then return false end
    return true, Plainly(v)
end

function WeintCodex.DungeonPages.QuestState(q)
    if type(q) ~= "table" or type(q.id) ~= "number" then return nil end
    local ql = _G.C_QuestLog
    local answered, done = Ask(ql and ql.IsQuestFlaggedCompleted, q.id)
    if not answered then answered, done = Ask(_G.IsQuestFlaggedCompleted, q.id) end
    if answered and done == true then return "done" end
    if not answered or type(done) ~= "boolean" then return nil end

    -- GetLogIndexForQuestID liefert nil, wenn die Quest NICHT im Log
    -- steht - nil ist hier eine Antwort, kein Schweigen.
    local inLog
    local okIdx, idx = Ask(ql and ql.GetLogIndexForQuestID, q.id)
    if okIdx then
        if type(idx) == "number" then inLog = idx > 0
        elseif type(idx) == "nil" then inLog = false end
    end
    if inLog == nil then
        local okOn, on = Ask(ql and ql.IsOnQuest, q.id)
        if okOn and type(on) == "boolean" then inLog = on end
    end
    if inLog == nil then return nil end
    if not inLog then
        for _, other in ipairs((WeintCodex.QuestMissable or {})[q.id] or {}) do
            local okO, doneO = Ask(ql and ql.IsQuestFlaggedCompleted, other)
            if okO and doneO == true then return "missed" end
        end
    end
    if inLog then
        local okC, complete = Ask(ql.IsComplete, q.id)
        if okC and complete == true then return "ready" end
        return "active"
    end
    local okL, level = Ask(_G.UnitLevel, "player")
    if okL and type(level) == "number" and type(q.requires) == "number" and level < q.requires then
        return "later"
    end
    return "open"
end

-- 1.0.14.2 (Wunsch: "eine Erkennung, ob ich die Quests auch teilen kann"):
-- fuer Quests im Questlog fragt das Kompendium den Client, ob sie sich
-- teilen lassen (C_QuestLog.IsPushableQuest). true/false, nil = unbekannt
-- (dann steht nichts da). Teilen selbst nur auf Klick, nur in einer Gruppe.
function WeintCodex.DungeonPages.QuestShareable(id)
    local ql = _G.C_QuestLog
    local ok, v = Ask(ql and ql.IsPushableQuest, id)
    if ok and type(v) == "boolean" then return v end
    return nil
end

local function InGroup()
    local ok, v = Ask(_G.IsInGroup)
    return ok and v == true
end
WeintCodex.DungeonPages.InGroup = InGroup

function WeintCodex.DungeonPages.ShareQuest(id)
    local ql = _G.C_QuestLog
    if not (InGroup() and WeintCodex.DungeonPages.QuestShareable(id) == true) then return false end
    if ql and ql.SetSelectedQuest then pcall(ql.SetSelectedQuest, id) end
    local push = _G.QuestLogPushQuest
    if type(push) ~= "function" then return false end
    return (pcall(push))
end

local questMarks = {}      -- { fs, stripe, q } je gezeichnete Kachel
local questSummary         -- { fs, quests } der gezeigten Liste
WeintCodex.DungeonPages.questMarks = questMarks

local function PaintQuestMark(m)
    local state = WeintCodex.DungeonPages.QuestState(m.q)
    local def = state and QUEST_STATE[state]
    if not def then
        m.fs:SetText("")
        if m.stripe then m.stripe:Hide() end
        m.state = nil
        return
    end
    local col = C[def.color] or C.textMuted
    local text = state == "later" and string.format(def.text, m.q.requires) or def.text
    local share
    if state == "active" or state == "ready" then
        share = WeintCodex.DungeonPages.QuestShareable(m.q.id)
        if share == true then text = text .. (InGroup() and " · teilen" or " · teilbar")
        elseif share == false then text = text .. " · nicht teilbar" end
    end
    if m.share then
        if share == true and InGroup() then m.share:Show() else m.share:Hide() end
    end
    m.fs:SetText(text)
    m.fs:SetTextColor(col[1], col[2], col[3], 1)
    if m.stripe then
        m.stripe:SetColorTexture(col[1], col[2], col[3], state == "later" and 0.35 or 0.9)
        m.stripe:Show()
    end
    m.state = state
end

-- "2 im Questlog · 1 abgabebereit · 1 erledigt · 2 fehlen noch" - nur,
-- wenn der Client fuer JEDE Quest der Liste geantwortet hat; eine Summe
-- ueber teils unbekannte Zustaende waere eine erfundene Zahl.
local SUMMARY_ORDER = { "active", "ready", "done", "open", "later" }
local SUMMARY_WORD = {
    active = "im Questlog", ready = "abgabebereit", done = "erledigt",
    open = "fehlen noch", later = "später",
}
local counts = {}
local function PaintSummary()
    if not questSummary then return end
    for k in pairs(counts) do counts[k] = 0 end
    for _, q in ipairs(questSummary.quests) do
        local state = WeintCodex.DungeonPages.QuestState(q)
        if not state then questSummary.fs:SetText("") return end
        counts[state] = (counts[state] or 0) + 1
    end
    local text = ""
    for _, k in ipairs(SUMMARY_ORDER) do
        local n = counts[k] or 0
        if n > 0 then
            local word = (k == "open" and n == 1) and "fehlt noch" or SUMMARY_WORD[k]
            text = text .. (text == "" and "" or "  ·  ") .. n .. " " .. word
        end
    end
    questSummary.fs:SetText(text)
end

-- Nur, was gerade zu sehen ist (IsVisible, nicht IsShown: eine Zeile
-- einer geschlossenen Seite ist "gezeigt", aber nicht sichtbar).
function WeintCodex.DungeonPages.RepaintQuests()
    for _, m in ipairs(questMarks) do
        if m.fs:IsVisible() then PaintQuestMark(m) end
    end
    if questSummary and questSummary.fs:IsVisible() then PaintSummary() end
end

-- Fuer den Prueflauf: die Zusammenfassung der gezeigten Liste.
function WeintCodex.DungeonPages.QuestSummaryText()
    return questSummary and questSummary.fs:GetText() or nil
end

local questEvents = CreateFrame("Frame")
WeintCodex.DungeonPages.questEvents = questEvents
for _, ev in ipairs({ "QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED", "PLAYER_LEVEL_UP", "GROUP_ROSTER_UPDATE" }) do
    pcall(questEvents.RegisterEvent, questEvents, ev)
end
questEvents:SetScript("OnEvent", WeintCodex.Measured("Dungeonseiten", function()
    if #questMarks > 0 or questSummary then WeintCodex.DungeonPages.RepaintQuests() end
end))

-- JEDE QUEST IN IHRER KACHEL (6.5.1.1, Beta-Test: "die Quests sind
-- nacheinander weg, man erkennt nicht, wann eine neue beginnt"): eine
-- Flaeche eine Stufe heller als die Karte, ein Haarlinienrand, Luft
-- dazwischen. Gezeichnet wird in einen Innenrahmen mit Abstand; die
-- Hoehe steht erst danach fest und wird dann gesetzt.
local QUEST_PAD, QUEST_GAP = 10, 10
local function DrawQuest(inner, y, w, q)
    local tile = CreateFrame("Frame", nil, inner)
    tile:SetPoint("TOPLEFT",  inner, "TOPLEFT",  0, y)
    tile:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, y)
    local bg = tile:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(tile)
    bg:SetColorTexture(C.surface2[1], C.surface2[2], C.surface2[3], 1)
    WeintCodex.DrawSlimBorder(tile, "borderStrong", 1, 1)
    local body = CreateFrame("Frame", nil, tile)
    body:SetPoint("TOPLEFT",  tile, "TOPLEFT",  QUEST_PAD, -QUEST_PAD)
    body:SetPoint("TOPRIGHT", tile, "TOPRIGHT", -QUEST_PAD, -QUEST_PAD)
    local endY = DrawQuestBody(body, 0, w - 2 * QUEST_PAD, q)
    local h = -endY + 2 * QUEST_PAD
    body:SetHeight(-endY)
    tile:SetHeight(h)
    -- Ein Streifen links in der Farbe des Status: auf einen Blick, auch
    -- beim schnellen Durchrollen.
    local stripe = tile:CreateTexture(nil, "ARTWORK")
    stripe:SetPoint("TOPLEFT", tile, "TOPLEFT", 0, 0)
    stripe:SetPoint("BOTTOMLEFT", tile, "BOTTOMLEFT", 0, 0)
    stripe:SetWidth(3)
    stripe:Hide()
    -- Ein Klick auf den Status teilt die Quest (nur teilbar und in einer Gruppe).
    local share = CreateFrame("Button", nil, tile)
    share:SetAllPoints(body._questMark)
    share:SetScript("OnClick", function() WeintCodex.DungeonPages.ShareQuest(q.id) end)
    share:SetScript("OnEnter", function(self)
        local gt = _G.GameTooltip
        if not gt then return end
        gt:SetOwner(self, "ANCHOR_LEFT")
        gt:SetText("Quest teilen")
        gt:AddLine("Klick: die Quest an deine Gruppe weitergeben. Wer sie annehmen kann, sagt das Spiel jedem selbst.", 1, 1, 1, true)
        gt:Show()
    end)
    share:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    share:Hide()
    local m = { fs = body._questMark, stripe = stripe, q = q, share = share }
    questMarks[#questMarks + 1] = m
    PaintQuestMark(m)
    WeintCodex.DungeonPages.questTiles = (WeintCodex.DungeonPages.questTiles or 0) + 1
    return y - h - QUEST_GAP
end

-- Eingang auf der Weltkarte (6.14.0.0, Abgleich mit ForeverGuide): ein
-- Knopf je Eingang, unter der Aufstellung. Ohne bekannten Eingang nichts.
local function DrawEntrances(inner, y, w, dungeon)
    local list = J and J.Entrances and J.Entrances(dungeon.id) or {}
    if #list == 0 then return y end
    y = y - 10
    for _, e in ipairs(list) do
        local text = e.label and ("Eingang auf der Karte: " .. e.label) or "Eingang auf der Karte"
        local place = { map = e.map, x = e.x, y = e.y, who = dungeon.name .. (e.label and (" – " .. e.label) or ""), gate = true }
        y = MapLink(inner, y, place, nil, text, "Eingang: " .. dungeon.name)
        WeintCodex.DungeonPages.entranceLinks = (WeintCodex.DungeonPages.entranceLinks or 0) + 1
    end
    return y
end

-- Schluessel (1.0.8.0, data/dungeonkeys.lua): was zum Betreten noetig ist
-- oder was eine Abkuerzung oeffnet - mit "hast du", wenn der Client es
-- sagt (Taschen und Bank). Name des Gegenstands nur vom Client.
local function DrawKeys(inner, y, w, dungeon)
    local list = WeintCodex.DungeonKeys and WeintCodex.DungeonKeys[dungeon.id]
    if not list or #list == 0 then return y end
    y = y - 10
    local rubric = WeintCodex.Eyebrow(inner, "Schlüssel", { color = "textDim", size = 10 })
    rubric:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, y)
    y = y - 18
    local UK = WeintCodex.UIKit
    local function P(v) return UK and UK.Plain and UK.Plain(v) or v end
    for _, k in ipairs(list) do
        local name = _G.C_Item and _G.C_Item.GetItemNameByID and P(_G.C_Item.GetItemNameByID(k.item))
        local have = _G.GetItemCount and P(_G.GetItemCount(k.item, true))
        local head = (type(name) == "string" and name or ("Gegenstand " .. k.item))
            .. (k.need and " – nötig" or " – Abkürzung")
            .. ((type(have) == "number" and have > 0) and " · hast du" or "")
        local body = head .. "\n" .. k.text
        -- 1.0.12.1: die Quests dahin, eigene Fraktion, mit Haken fuer Erledigtes.
        local fac = PlayerFaction and PlayerFaction()
        local ids = k.steps and ((fac == "alliance" and k.steps.A) or (fac == "horde" and k.steps.H) or k.steps.B or k.steps.A)
        if ids and #ids > 0 then
            local ql = _G.C_QuestLog
            local parts = {}
            for _, id in ipairs(ids) do
                local okD, d = pcall(ql and ql.IsQuestFlaggedCompleted or function() return nil end, id)
                d = okD and P(d) or nil
                parts[#parts + 1] = "„" .. QuestTitleById(id) .. "“" .. (d == true and " (erledigt)" or "")
            end
            body = body .. "\nQuests: " .. table.concat(parts, " → ")
        end
        local fs, h = WeintCodex.Paragraph(inner, body, { width = w, size = 11, color = "textMuted" })
        fs:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, y)
        y = y - h - 6
    end
    local src, hs = WeintCodex.Paragraph(inner, "Von Spielern gesammelt.", { width = w, size = 10, color = "textDim" })
    src:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, y)
    WeintCodex.DungeonPages.keyRows = (WeintCodex.DungeonPages.keyRows or 0) + #list
    return y - hs
end

-- Quests und weitere Beute eines Dungeons, unter der Aufstellung.
-- Nur die eigene Fraktion (und "beide"); die andere wird gezaehlt,
-- nicht verschwiegen.
local function DrawJournal(inner, y, w, dungeon, part)
    if not (J and J.Has(dungeon.id)) then return y end
    local faction = PlayerFaction()
    local quests = J.Quests(dungeon.id, faction)
    local all = J.Quests(dungeon.id)
    local others = J.Others(dungeon.id)
    if part == "quests" then others = {} elseif part == "others" then all, quests = {}, {} end
    if #all == 0 and #others == 0 then return y end

    if not part then
        local rule = inner:CreateTexture(nil, "ARTWORK")
        rule:SetHeight(1)
        rule:SetPoint("TOPLEFT",  inner, "TOPLEFT",  0, y - 6)
        rule:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, y - 6)
        rule:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)
        y = y - 18
    end

    if #all > 0 then
        local rubric = WeintCodex.Eyebrow(inner, "Quests", { color = "textDim", size = 10 })
        rubric:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, y)
        -- Rechts neben der Rubrik: wie viele davon wo stehen (6.9.0.7).
        if #quests > 0 then
            local sum = WeintCodex.Label(inner, "", { size = 11, color = "textMuted", justify = "RIGHT" })
            sum:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, y + 1)
            sum:SetWidth(math.max(120, w - 80))
            sum:SetWordWrap(false)
            questSummary = { fs = sum, quests = quests }
            PaintSummary()
        end
        y = y - JOURNAL_RUBRIC_H
        for _, q in ipairs(quests) do y = DrawQuest(inner, y, w, q) end
        local hidden = #all - #quests
        if hidden > 0 then
            local other = faction == "alliance" and "Horde" or "Allianz"
            y = BodyText(inner, y, hidden .. (hidden == 1 and " Quest" or " Quests") .. " nur für die " .. other
                .. " ausgeblendet.", w, { size = 10, color = "textFaint" }) - 8
        end
    end

    if #others > 0 then
        local rubric = WeintCodex.Eyebrow(inner, "Weitere Beute", { color = "textDim", size = 10 })
        rubric:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, y)
        y = y - JOURNAL_RUBRIC_H
        for _, grp in ipairs(others) do
            y = BodyText(inner, y, grp.note and (grp.name .. " · " .. grp.note) or grp.name, w, { size = 11, color = "textMuted" })
            for _, e in ipairs(grp.items) do
                y = ItemRow(inner, y, w, e[1], e[2], e[3], e[4], nil, e.chance)
            end
            y = y - 6
        end
    end

    -- Jede Herkunft, die auf dieser Seite vorkommt, einmal (6.14.0.0).
    local sources, seen = {}, {}
    local function add(src) if src and not seen[src] then seen[src] = true sources[#sources + 1] = src end end
    for _, q in ipairs(quests) do add(J.QuestSource and J.QuestSource(q) or J.SOURCE) end
    for _, grp in ipairs(others) do add(grp.kind == "classic" and J.CLASSIC_LOOT_SOURCE or J.SOURCE) end
    if #sources == 0 then add(J.SOURCE) end
    for _, src in ipairs(sources) do y = JournalSource(inner, y, w, src) end
    return y
end

--------------------------------------------------
-- 3a. Ohne Boss: Besonderheiten, Aufstellung, Herkunft
--------------------------------------------------
-- DREI AUSKUENFTE IN ZWEI SPALTEN, NICHT EINE UNTER DER ANDEREN.
-- Bis 5.2.0.5 trug diese Karte die Aufstellung und darunter die
-- Herkunft als zwei Absatzbloecke - eine schmale Saeule Text in
-- einer breiten Karte, mit viel Flaeche rechts daneben, die nichts
-- tat. Seit 5.2.0.6 stehen BESONDERHEITEN und AUFSTELLUNG
-- nebeneinander, getrennt durch eine Haarlinie, und die Herkunft
-- laeuft als schmale Fusszeile unter beiden durch.
--
-- Die Karte traegt deshalb keinen eigenen Titel mehr: sie ist kein
-- Abschnitt "Aufstellung" mit Beiwerk, sondern die Flaeche, auf der
-- alles steht, was der Dungeon ausser seinen Bossen noch hergibt.
-- Jede Spalte fuehrt ihre eigene Rubrik.
--
-- WAS UNTER "BESONDERHEITEN" STEHT, IST ABGELEITET UND NICHT
-- ERFUNDEN. Jede Zeile kommt aus dem Bestand - wie viele Fluegel
-- die Instanz hat, wie viele Bosse nur auf Beschwoerung erscheinen,
-- wie viele neben dem Hauptweg stehen, ob die Reihenfolge bekannt
-- ist, ob die Liste vollstaendig ist, ob der Dungeon aus Classic
-- stammt. Ein Satz ueber "viel Laufweg" oder "schwierige Trashpacks"
-- waere zu jedem Dungeon dieser Welt zu schreiben und zu keinem
-- belegt; hier steht er nicht.
--
-- Liegt zu einem Dungeon keine einzige dieser Auskuenfte vor, faellt
-- die Spalte WEG und die Aufstellung nimmt die volle Breite. Eine
-- Rubrik ueber einer leeren Flaeche ist die Sorte Leerraum, die wie
-- ein Fehler aussieht.

local FACT_BAR_W   = 2
local FACT_TITLE_H = 15
local FACT_ENTRY_GAP = 7
local COL_GUTTER   = 28
local COL_MIN_W    = 210   -- schmaler als das ist keine Spalte mehr
local COL_RUBRIC_H = 18    -- Rubrik -> erste Zeile der Spalte

-- Alles, was ueber diesen Dungeon zu sagen ist, ohne dass jemand
-- einen Boss angeklickt hat. Reihenfolge ist Rangfolge: was die
-- Gruppe VORHER wissen muss, steht oben.
-- Die Einladungen aus dem Discord zu DIESEM Dungeon, die noch nicht
-- vorbei sind. Ohne Companion oder ohne Einladung: keine Zeile - nie
-- "0 Einladungen", denn ob es keine gibt, weiss das Addon ohne
-- Companion nicht.
local INVITE_WEEKDAYS = { "So", "Mo", "Di", "Mi", "Do", "Fr", "Sa" }
local INVITE_ME = { active = "zugesagt", tentative = "vielleicht",
                    bench = "Ersatzbank", absent = "abgesagt", none = "noch nicht angemeldet" }
local INVITE_GRACE = 3 * 3600

function WeintCodex.DungeonPages.InvitesFor(dungeonId)
    local store = WeintCodex.SavedData and WeintCodex.SavedData.dungeonInvites
    local out = {}
    if type(store) ~= "table" or type(store.list) ~= "table" then return out end
    local now = time()
    for _, invite in ipairs(store.list) do
        if invite.dungeon == dungeonId
            and (type(invite.at) ~= "number" or invite.at + INVITE_GRACE > now) then
            out[#out + 1] = invite
        end
    end
    return out
end

function WeintCodex.DungeonPages.InviteLines(invite)
    local when = "Termin offen"
    if type(invite.at) == "number" then
        local t = date("*t", invite.at)
        when = string.format("%s %02d.%02d. %02d:%02d",
            INVITE_WEEKDAYS[t.wday] or "", t.day, t.month, t.hour, t.min)
    end

    local parts = {}
    if type(invite.active) == "number" then
        parts[#parts + 1] = invite.active .. (type(invite.size) == "number"
            and (" / " .. invite.size) or "") .. " zugesagt"
    end
    if type(invite.me) == "string" and INVITE_ME[invite.me] then
        parts[#parts + 1] = "du: " .. INVITE_ME[invite.me]
    end
    parts[#parts + 1] = invite.open == false and "Anmeldung geschlossen"
        or "anmelden im Discord"

    return "Gruppe im Discord: " .. when, table.concat(parts, " · ")
end

local function FactEntries(dungeon)
    local out = {}

    for _, invite in ipairs(WeintCodex.DungeonPages.InvitesFor(dungeon.id)) do
        local title, detail = WeintCodex.DungeonPages.InviteLines(invite)
        out[#out + 1] = { title = title, detail = detail, tone = "successBright" }
    end

    local wings = D.Wings(dungeon)
    if wings and #wings > 1 then
        out[#out + 1] = {
            title  = #wings .. " Bereiche",
            detail = table.concat(wings, " · ") .. " - die Bossliste oben zeigt "
                  .. "einen davon zur Zeit.",
        }
    end

    local summonable = D.SummonableBosses(dungeon)
    if summonable and #summonable > 0 then
        local names = {}
        for _, boss in ipairs(summonable) do names[#names + 1] = boss.name end
        out[#out + 1] = {
            title  = #summonable == 1 and "Ein Boss nur auf Beschwörung"
                  or (#summonable .. " Bosse nur auf Beschwörung"),
            detail = table.concat(names, " · ") .. " - erscheint nicht von "
                  .. "selbst; die Bosskarte sagt, wie.",
            tone   = "warningBright",
        }
    end

    local optional = 0
    for _, boss in ipairs(dungeon.bosses or {}) do
        if boss.optional and not boss.summon then optional = optional + 1 end
    end
    if optional > 0 then
        out[#out + 1] = {
            title  = optional == 1 and "Ein Boss neben dem Hauptweg"
                  or (optional .. " Bosse neben dem Hauptweg"),
            detail = "Als OPTIONAL gekennzeichnet - die Gruppe kommt auch ohne "
                  .. "sie bis zum Ende.",
        }
    end

    local completeness = CompletenessLine(dungeon)
    if completeness then
        out[#out + 1] = {
            title  = D.BossesComplete(dungeon) == false and "Liste unvollständig"
                  or "Reihenfolge nicht bekannt",
            detail = completeness,
            tone   = "warningBright",
        }
    end

    if D.IsLegacy(dungeon) then
        out[#out + 1] = {
            title  = "Klassischer Dungeon",
            detail = "Blizzard hat die Beute jedes Bosses überarbeitet; die "
                  .. "Legacy-Aufgaben führen weiter durch ihn hindurch.",
        }
    end

    return out
end

-- Zeichnet die Besonderheiten ab `y` und gibt das y darunter zurueck.
-- ENG GESETZT, WEIL SIE NACHRANGIG SIND. Jede Zeile besteht aus drei
-- Teilen, die dicht beieinander stehen: dem Farbbalken, der Zeile, um
-- die es geht, und dem Satz dazu in einer Stufe kleiner. Was hier an
-- Hoehe verbraucht wird, fehlt dem Bossraster darueber.
local function DrawFacts(parent, y, entries, w)
    for _, entry in ipairs(entries) do
        local bar = parent:CreateTexture(nil, "ARTWORK")
        bar:SetSize(FACT_BAR_W, 12)
        bar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, y - 2)
        local bc = C[entry.tone] or C.borderStrong
        bar:SetColorTexture(bc[1], bc[2], bc[3], entry.tone and 0.9 or 1.0)

        local title = WeintCodex.Label(parent, entry.title,
            { color = entry.tone or "textNormal", size = 12,
              font = WeintCodex.Fonts.sansMedium })
        title:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, y)

        local detail, detailH = WeintCodex.Paragraph(parent, entry.detail,
            { width = w - 10, size = 11, spacing = 2, color = "textDim" })
        detail:SetPoint("TOPLEFT",  parent, "TOPLEFT",  10, y - FACT_TITLE_H)
        detail:SetPoint("TOPRIGHT", parent, "TOPRIGHT",  0, y - FACT_TITLE_H)

        y = y - FACT_TITLE_H - detailH - FACT_ENTRY_GAP
    end
    return y
end

-- DIE HERKUNFT ALS FUSSZEILE, NICHT ALS ERKLAERKARTE. Bis 5.2.0.5
-- standen hier zwei Zwischentitel und zwei Absaetze; das war die
-- groesste zusammenhaengende Textflaeche der Seite fuer die
-- nachrangigste Auskunft, die sie hat. Jetzt sind es drei Zeilen
-- unter einer Haarlinie - Rubrik, Vorsatz mit Quelle, Begruendung.
--
-- SIE STEHT NUR, WO DER DETAILBEREICH RECHTS FEHLT. Ist er offen,
-- steht sie dort (DungeonInspector), und zweimal derselbe Absatz
-- nebeneinander waere keine Betonung. So steht sie in JEDEM Zustand
-- der Seite genau einmal sichtbar.
--
-- ZWEI ZEILEN, NICHT VIER. Seit 5.2.0.7 steht die Rubrik NEBEN der
-- Quelle und nicht darueber:
--
--   -----------------------------------------------------------
--   QUELLE   WoW Classic (Classic Era)
--   Blizzard hat die Beute jedes Bosses ueberarbeitet; ...
--
-- Die Herkunft ist die nachrangigste Auskunft der Seite und hatte
-- lange ihren groessten Textblock. Was sie braucht, ist, dass man sie
-- findet - nicht, dass man sie zuerst liest.
local function SourceFooter(parent, y, dungeon, w)
    local source = D.BossSource(dungeon)
    local label, why
    if source then
        label, why = S.Label(source), S.Why(source)
    elseif dungeon.conflict then
        label, why = "Quellen widersprechen sich", dungeon.conflict
    else
        return y
    end

    local rule = parent:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(1)
    rule:SetPoint("TOPLEFT",  parent, "TOPLEFT",  0, y - 6)
    rule:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y - 6)
    rule:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)
    y = y - 16

    local rubric = WeintCodex.Eyebrow(parent, "Quelle", { color = "textFaint", size = 9 })
    rubric:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, y + 1)

    -- Der Einzug der Quelle: die gesperrte Rubrik traegt hinter jedem
    -- Zeichen ein Leerzeichen und ist deshalb rund 1,15 em je Zeichen
    -- breit. Gerechnet und nicht gemessen, wie jede Breite hier.
    local indent = math.ceil(WeintCodex.Utf8Len("Quelle") * 9 * 1.15) + 14

    local text = parent:CreateFontString(nil, "OVERLAY")
    text:SetFont(WeintCodex.Fonts.sansMedium, 11, "")
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    text:SetPoint("TOPLEFT", parent, "TOPLEFT", indent, y)
    text:SetTextColor(C.warningBright[1], C.warningBright[2], C.warningBright[3])
    text:SetText(label)
    y = y - 15

    if why then
        y = BodyText(parent, y, why, w, { size = 10, color = "textFaint" })
    end
    return y
end

-- DEIN STAND (1.1.29.0, Wunsch: "informativer und uebersichtlicher"). Bis
-- 1.1.28.0 stand hier zu jedem Dungeon dieselbe Liste aller Talentbaeume je
-- Rolle - richtig, aber auf jeder Seite gleich. Jetzt steht hier, was nur
-- dich und diesen Dungeon betrifft. Was der Client nicht beantwortet, fehlt.
-- Rueckgabe: { { label, value, tone, tab = Reiter, tip = Text }, ... }
function WeintCodex.DungeonPages.Standing(dungeon)
    local out = {}
    local bosses = dungeon.bosses or {}
    -- Quests: nur, wenn der Client zu jeder antwortet.
    local qs = J and J.Has(dungeon.id) and J.Quests(dungeon.id, PlayerFaction()) or {}
    if #qs > 0 then
        local n, known, xp, xpAll, left = {}, true, 0, true, 0
        for _, q in ipairs(qs) do
            local st = WeintCodex.DungeonPages.QuestState(q)
            if not st then known = false break end
            n[st] = (n[st] or 0) + 1
            if st ~= "done" and st ~= "missed" then
                left = left + 1
                if type(q.xp) == "number" then xp = xp + q.xp else xpAll = false end
            end
        end
        if known then
            local parts = {}
            for _, k in ipairs(SUMMARY_ORDER) do
                if n[k] then parts[#parts + 1] = n[k] .. " " .. ((k == "open" and n[k] == 1) and "fehlt noch" or SUMMARY_WORD[k]) end
            end
            out[#out + 1] = { label = "Quests", value = left == 0 and "alle erledigt" or table.concat(parts, "  ·  "),
                              tone = (n.ready and "successBright") or (n.active and "blueBright") or nil, tab = "quests" }
            if left > 0 and xp > 0 then
                out[#out + 1] = { label = "Erfahrung daraus", value = (xpAll and "" or "mindestens ") .. Thousands(xp) .. " EP" }
            end
        else
            out[#out + 1] = { label = "Quests", value = #qs .. " bekannt", tab = "quests" }
        end
    end
    -- Wunschliste: was davon hier faellt.
    local LB = WeintCodex.LootBook
    if LB and LB.IsWished and J and J.Loot then
        local wish, names = 0, {}
        for _, b in ipairs(bosses) do
            for _, e in ipairs(J.Loot(dungeon.id, b.id) or {}) do
                if LB.IsWished(e[1]) then
                    wish = wish + 1
                    if #names < 3 then names[#names + 1] = b.name end
                end
            end
        end
        if wish > 0 then
            out[#out + 1] = { label = "Wunschliste", value = wish .. (wish == 1 and " Gegenstand" or " Gegenstände") .. " bei " .. table.concat(names, ", "),
                              tone = "gold", tab = "beute" }
        end
    end
    -- Siege dieses Charakters (Aufzeichnung der Bosskaempfe, ab 1.10.13.0).
    local BM = WeintCodex.UIBossMod
    if BM and BM.TallyOf and #bosses > 0 then
        local had, kills = 0, 0
        for _, b in ipairs(bosses) do
            local t = BM.TallyOf("c:" .. dungeon.id .. "/" .. b.id)
            if t and (t.k or 0) > 0 then had, kills = had + 1, kills + t.k end
        end
        if had > 0 then
            out[#out + 1] = { label = "Besiegt", value = had .. " von " .. #bosses .. " Bossen  ·  " .. kills .. (kills == 1 and " Sieg" or " Siege"),
                              tip = "Gezählt von WeintCodex mit diesem Charakter." }
        end
    end
    local DM, DR = WeintCodex.UIDungeonMap, WeintCodex.UIDungeonRun
    local run = DM and DR and DM.InstOf and DR.Count(DM.InstOf(dungeon.id)) or 0
    if run > 0 then
        out[#out + 1] = { label = "Dieser Lauf", value = run .. (run == 1 and " Boss besiegt" or " Bosse besiegt"), tone = "successBright" }
    end
    -- 1.2.0.0: fruehere Laeufe mit Zeiten (ui/splits.lua).
    local SP = WeintCodex.UISplits
    local runs = SP and DM and DM.InstOf and SP.Standing(DM.InstOf(dungeon.id), dungeon.id)
    if runs then out[#out + 1] = runs end
    -- Gruppe und was deine Klasse darin sein kann.
    local frame = WeintCodex.Roles and WeintCodex.Roles.Frame(dungeon.size)
    if frame then
        local parts = {}
        for _, role in ipairs(WeintCodex.Roles.ORDER) do
            local s = frame[role]
            if s then parts[#parts + 1] = s .. " " .. (role == "dps" and "Schaden" or WeintCodex.Roles.Label(role)) end
        end
        out[#out + 1] = { label = "Gruppe", value = table.concat(parts, "  ·  ") }
    end
    local okC, _, class = pcall(_G.UnitClass or function() end, "player")
    class = okC and Plainly(class) or nil
    if type(class) == "string" and WeintCodex.Roles then
        local parts = {}
        for _, role in ipairs(WeintCodex.Roles.ORDER) do
            local names = {}
            for _, e in ipairs(WeintCodex.Roles.Specs(role)) do
                if e.spec.class == class then names[#names + 1] = e.spec.name end
            end
            if #names > 0 then
                parts[#parts + 1] = (role == "dps" and "Schaden" or WeintCodex.Roles.Label(role)) .. " (" .. table.concat(names, ", ") .. ")"
            end
        end
        if #parts > 0 then out[#out + 1] = { label = "Deine Klasse", value = table.concat(parts, ", ") } end
    end
    return out
end

local STAND_LABEL_W, STAND_ROW_H = 118, 22
function WeintCodex.DungeonPages.DrawStanding(parent, y, list, w)
    for _, e in ipairs(list) do
        local l = WeintCodex.Label(parent, e.label, { color = "textMuted", size = 12 })
        l:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, y)
        local v, h = WeintCodex.Paragraph(parent, e.value, { width = w - STAND_LABEL_W, size = 12, spacing = 2, color = e.tone or "textNormal" })
        v:SetPoint("TOPLEFT",  parent, "TOPLEFT",  STAND_LABEL_W, y)
        v:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y)
        h = math.max(STAND_ROW_H, h + 8)
        if e.tab or e.tip then
            local b = CreateFrame("Button", nil, parent)
            b:SetPoint("TOPLEFT", parent, "TOPLEFT", -6, y + 4)
            b:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y + 4)
            b:SetHeight(h)
            local hl = b:CreateTexture(nil, "HIGHLIGHT")
            hl:SetAllPoints(b)
            hl:SetColorTexture(1, 1, 1, 0.05)
            if e.tab then b:SetScript("OnClick", function() WeintCodex.DungeonPages.SetTab(e.tab) end) end
            if e.tip then Tooltip(b, e.label, { e.tip }) end
        end
        y = y - h
    end
    return y
end

local function DrawRoster(f, y, dungeon)
    local entries = FactEntries(dungeon)

    return DetailCard(f, y, {
        build = function(inner, w)
            local endY

            -- ZWEI SPALTEN, WO ZWEI SPALTEN PASSEN. Gerechnet aus der
            -- wirklichen Breite wie das Bossraster darueber - beim
            -- kleinsten Fenster mit offenem Detailbereich bleiben der
            -- Karte 192 px, und zwei Spalten daraus waeren zwei
            -- Textsaeulen von 84 px.
            local colW = math.floor((w - COL_GUTTER) / 2)
            if #entries > 0 and colW >= COL_MIN_W then
                local left = CreateFrame("Frame", nil, inner)
                left:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, 0)
                left:SetWidth(colW)

                local right = CreateFrame("Frame", nil, inner)
                right:SetPoint("TOPLEFT", inner, "TOPLEFT", colW + COL_GUTTER, 0)
                right:SetWidth(colW)

                local lY = WeintCodex.Eyebrow(left, "Dein Stand",
                    { color = "textDim", size = 10 })
                lY:SetPoint("TOPLEFT", left, "TOPLEFT", 0, 0)
                local leftEnd = WeintCodex.DungeonPages.DrawStanding(left, -COL_RUBRIC_H - 2, WeintCodex.DungeonPages.Standing(dungeon), colW)

                local rY = WeintCodex.Eyebrow(right, "Besonderheiten",
                    { color = "textDim", size = 10 })
                rY:SetPoint("TOPLEFT", right, "TOPLEFT", 0, 0)
                local rightEnd = DrawFacts(right, -COL_RUBRIC_H, entries, colW)

                local h = math.max(-leftEnd, -rightEnd)
                left:SetHeight(math.max(1, h))
                right:SetHeight(math.max(1, h))

                local sep = inner:CreateTexture(nil, "ARTWORK")
                sep:SetWidth(1)
                sep:SetPoint("TOPLEFT",    inner, "TOPLEFT",
                    colW + math.floor(COL_GUTTER / 2), 0)
                sep:SetPoint("BOTTOMLEFT", left,  "BOTTOMLEFT",
                    colW + math.floor(COL_GUTTER / 2), 0)
                sep:SetColorTexture(C.border[1], C.border[2], C.border[3], 1.0)

                endY = -h
            else
                local stand = WeintCodex.Eyebrow(inner, "Dein Stand",
                    { color = "textDim", size = 10 })
                stand:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, 0)
                endY = WeintCodex.DungeonPages.DrawStanding(inner, -COL_RUBRIC_H - 2, WeintCodex.DungeonPages.Standing(dungeon), w)
                if #entries > 0 then
                    local rubric = WeintCodex.Eyebrow(inner, "Besonderheiten",
                        { color = "textDim", size = 10 })
                    rubric:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, endY - 6)
                    endY = DrawFacts(inner, endY - 6 - COL_RUBRIC_H, entries, w)
                end
            end

            -- Design 12/2026: Eingaenge und Schluessel stehen unter
            -- "Karte", Quests und weitere Beute unter ihren Reitern.
            if not inspectorShown then
                endY = SourceFooter(inner, endY - 4, dungeon, w)
            end
            return -endY
        end,
    })
end

--------------------------------------------------
-- 3b. Mit Boss: was ueber ihn berichtet ist
--------------------------------------------------
-- DER KARTENKOPF IST DER BOSSKOPF. Oben die Einordnung als gesperrte
-- Versalie - "BOSS 3 VON 9 · SCARLET · OPTIONAL" -, darunter der Name
-- in Lesegroesse, rechts der Weg zurueck. Das Raster darueber bleibt
-- stehen, und die angeklickte Karte darin traegt den Akzentbalken:
-- welcher Boss offen ist, steht damit an zwei Stellen, die einander
-- nicht wiederholen, sondern zusammengehoeren.
--
-- OHNE FUEHRENDE NULL, anders als auf der Karte. Dort ist die Nummer
-- eine Marke in einer Monospalte, die untereinander buendig stehen
-- soll; hier ist sie Teil eines Satzes, und "Boss 03 von 9" waere
-- keiner.

local BACK_TEXT = "Zurück zur Übersicht"

local function DrawBossDetail(f, y, dungeon, boss)
    local parts = {}
    if boss.order then
        parts[#parts + 1] = "Boss " .. boss.order .. " von " .. #dungeon.bosses
    else
        parts[#parts + 1] = "Boss"
    end
    if boss.wing then parts[#parts + 1] = boss.wing end
    if boss.summon then
        parts[#parts + 1] = "Nur beschworen"
    elseif boss.optional then
        parts[#parts + 1] = "Optional"
    end

    return DetailCard(f, y, {
        eyebrow   = table.concat(parts, " · "),
        title     = boss.name or "?",
        art       = WeintCodex.Art.Boss(dungeon.id, boss.id),
        -- DER BOSSNAME STEHT IN DERSELBEN SCHRIFT WIE DER
        -- DUNGEONNAME, nur kleiner: beides sind Ueberschriften eines
        -- Bestands, und die Ueberschriftenschrift dieses Addons ist
        -- die Serife (WeintCodex.Fonts.display). Bis 5.2.0.5 stand
        -- hier die Grotesk - dieselbe Schrift wie auf den
        -- Bosskarten, den Rollenzeilen und den Knoepfen; der Name des
        -- geoeffneten Bosses sah damit aus wie eine weitere
        -- Beschriftung und nicht wie der Titel dessen, was darunter
        -- steht.
        titleFont = WeintCodex.Fonts.display,
        titleSize = 22,
        closeText = BACK_TEXT,
        onClose = function()
            selectedBoss = nil
            Redraw()
        end,
        build = function(inner, w)
            local y = 0

            -- DIE NOTIZ IST DER AUFSCHLAG, KEIN ABSCHNITT. Bis
            -- 5.2.0.5 stand sie unter einem Zwischentitel "Dazu" -
            -- zwischen "Wo er steht" und "Rollen", also so, als
            -- waere sie eine vierte Auskunft derselben Art. Sie ist
            -- aber der eine Satz, der sagt, WAS dieser Boss ist, und
            -- steht deshalb direkt unter seinem Namen, in derselben
            -- ruhigen Kursiven wie der Themensatz des Dungeons oben.
            if boss.note then
                local lead, leadH = WeintCodex.Paragraph(inner, boss.note, {
                    width = w, size = 13, spacing = 2, color = "textDim",
                    font = WeintCodex.Fonts.displayQuiet,
                })
                lead:SetPoint("TOPLEFT",  inner, "TOPLEFT",  0, y)
                lead:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, y)
                y = y - leadH - 14
            end

            -- 1.4.0.0: Stufe aus den Clienttabellen (Abgleich), nur wenn bekannt.
            local level = J and J.BossLevel and J.BossLevel(dungeon.id, boss.id)
            if level then
                y = BodyText(inner, y, "Stufe " .. level, w, { size = 12, color = "textDim" }) - 10
            end

            if boss.nameAlt then
                y = BodyText(inner, y, "Wird auch als „" .. boss.nameAlt .. "“ berichtet - "
                    .. "welchen Namen der Client vergibt, ist offen.", w,
                    { size = 12, color = "textDim" }) - 12
            end

            -- Die Beschwoerung steht VOR dem Standort: wer den Boss
            -- nicht holen kann, braucht nicht zu wissen, wo er steht.
            if boss.summon then
                y = BodyHeading(inner, y, "So kommt er")
                y = BodyText(inner, y, boss.summon.text or "", w)
                local label = S.Label(boss.summon.source)
                if label then
                    y = BodyText(inner, y - 4, label, w, { size = 11, color = "warningBright" })
                end
                y = y - 14
            end

            if boss.position then
                y = BodyHeading(inner, y, "Wo er steht")
                y = BodyText(inner, y, boss.position, w) - 14
            end

            y = DrawTip(inner, y, w, dungeon, boss)
            y = DrawAbilities(inner, y, w, dungeon, boss)
            y = DrawTargetToggle(inner, y, w, dungeon, boss)
            y = DrawLoot(inner, y, w, dungeon, boss)

            y = BodyHeading(inner, y, "Rollen")
            y = WeintCodex.RolePanel.BossRoleRows(inner, y, boss, { width = w })

            return -y
        end,
    })
end

--------------------------------------------------
-- Detailbereich: der Dungeon selbst
--------------------------------------------------
-- Derselbe Baustein wie auf der Schlachtzugseite (WeintCodex.
-- Navigation.SetInspector) - fuer ein einheitliches Bild zeigt die
-- Dungeonseite seit 5.2.0.3 denselben rechten Kontextbereich.
--
-- WAS BEWUSST NICHT MIT HINUEBERWANDERT ist die vollstaendige
-- Rollenliste je Talentbaum (bei Schlachtzuegen: RolePanel.
-- InstanceBlocks). Die steht bei Schlachtzuegen im Detailbereich,
-- weil deren Seite keine eigene Bosszeile hat, die die Breite
-- braucht. Bei Dungeons zeigt die Aufstellung-Karte im Hauptinhalt
-- genau das schon, in voller Breite lesbar statt in 372 px
-- zusammengequetscht - eine zweite Kopie waere hier keine Erklaerung,
-- sondern eine schlechtere Wiederholung derselben Liste.
local function DungeonInspector(dungeon)
    local named  = D.HasBosses(dungeon) and #dungeon.bosses or nil
    local total  = D.BossCount(dungeon)
    local source = D.BossSource(dungeon)
    local range  = D.LevelRange(dungeon)

    local bossValue, bossColor
    if named and total and named < total then
        bossValue, bossColor = named .. " von " .. total, "warningBright"
    elseif named then
        bossValue, bossColor = tostring(named), source and "warningBright" or "textNormal"
    elseif total then
        bossValue, bossColor = total .. " · Namen unbekannt", "warningBright"
    elseif dungeon.conflict then
        bossValue, bossColor = "Quellen widersprechen sich", "warningBright"
    else
        bossValue, bossColor = "noch nicht bekannt", "textFaint"
    end

    -- DIE KENNZAHLEN SIND DIESELBEN WIE IM TATSACHENBAND DER
    -- KOPFKARTE, und das ist keine Wiederholung, sondern derselbe
    -- Bestand an zwei Orten mit verschiedener Aufgabe: das Band
    -- beantwortet "was ist das hier", waehrend man liest; der
    -- Detailbereich bleibt stehen, waehrend man durch die Bosse
    -- klickt. Dass er dabei die Herkunft NENNT (die Art) und
    -- darunter BEGRUENDET (die Quelle, der Warum-Satz), ist der
    -- Unterschied zum Band, das sie gar nicht fuehrt.
    local rowList = {
        { label = "Gebiet",  value = D.ZoneLabel(dungeon) or "—" },
        { label = "Stufe",   value = range or "unbekannt",
          valueColor = range and "textNormal" or "textFaint" },
        { label = "Spieler", value = tostring(dungeon.size) },
        { label = "Bosse",   value = bossValue, valueColor = bossColor },
    }
    local prefix = source and S.Prefix(source)
    if prefix then
        rowList[#rowList + 1] = { label = "Herkunft", value = prefix,
            valueColor = "warningBright" }
    elseif source then
        rowList[#rowList + 1] = { label = "Herkunft", value = "Bestätigt",
            valueColor = "successBright" }
    end

    local blocks = {
        { type = "header", text = "Dungeon-Details" },
        { type = "rows", rows = rowList },
    }

    -- "Woher die Bossliste stammt" wie bei Schlachtzuegen - bisher
    -- stand die Begruendung nur im Tooltip des Vorsatzes an der
    -- Bosszeile, und ein Tooltip findet niemand, der nicht ohnehin
    -- schon vermutet, dass da einer ist.
    if source then
        blocks[#blocks + 1] = { type = "divider" }
        blocks[#blocks + 1] = { type = "header", text = "Woher die Bossliste stammt" }
        -- Die QUELLE, nicht noch einmal die Art: die steht schon in
        -- der Kennzahlenzeile darueber.
        blocks[#blocks + 1] = { type = "text", text = source.label,
            color = "warningBright", size = 11, gap = 4 }
        -- Eine bestaetigte Quelle hat keinen Warum-Satz (S.Why liefert
        -- dafuer nil) - ein leerer Absatz waere eine Luecke, die wie
        -- ein verlorener Text aussieht.
        local why = S.Why(source)
        if why then
            blocks[#blocks + 1] = { type = "text", text = why, color = "textMuted" }
        end
    elseif dungeon.conflict then
        blocks[#blocks + 1] = { type = "divider" }
        blocks[#blocks + 1] = { type = "header", text = "Woher die Bossliste stammt" }
        blocks[#blocks + 1] = { type = "text", text = "Quellen widersprechen sich",
            color = "warningBright", size = 11, gap = 4 }
        blocks[#blocks + 1] = { type = "text", text = dungeon.conflict, color = "textMuted" }
    end

    if D.IsLegacy(dungeon) then
        blocks[#blocks + 1] = { type = "divider" }
        blocks[#blocks + 1] = { type = "header", text = "Klassischer Dungeon" }
        blocks[#blocks + 1] = { type = "text",
            text = "Blizzard hat die Beute jedes Bosses überarbeitet; die "
                .. "Legacy-Aufgaben führen weiter durch ihn hindurch.",
            color = "textDim", size = 10 }
    end

    return blocks
end

--------------------------------------------------
-- Der Dungeon, zusammengesetzt
--------------------------------------------------

-- Zeichnet den Dungeon einmal, mit oder ohne rechten Detailbereich.
-- `withInspector` entscheidet VOR jeder Pixelrechnung (MinContentWidth
-- liest inspectorShown), sonst zeichnet die Runde noch mit der alten
-- Breite.
-- Reiter des Kompendiums. Quests nur, wenn es welche gibt (mit Zaehler
-- "erledigt / alle" fuer die eigene Fraktion, sofern der Client es sagt),
-- Beute und Karte immer - sie sagen selbst, wenn nichts bekannt ist.
function WeintCodex.DungeonPages.Tabs(dungeon)
    local out = { { id = "bosse", label = "Bosse" } }
    if J and J.Has(dungeon.id) then
        local qs = J.Quests(dungeon.id, PlayerFaction())
        if #qs > 0 then
            local done, known = 0, true
            for _, q in ipairs(qs) do
                local st = WeintCodex.DungeonPages.QuestState(q)
                if st == "done" then done = done + 1 elseif st == nil or st == "unknown" then known = false end
            end
            out[#out + 1] = { id = "quests", label = "Quests " .. (known and (done .. " / ") or "") .. #qs }
        end
    end
    out[#out + 1] = { id = "beute", label = "Beute" }
    out[#out + 1] = { id = "karte", label = "Karte" }
    return out
end
function WeintCodex.DungeonPages.SelectedTab() return selectedTab end
function WeintCodex.DungeonPages.SetTab(id)
    selectedTab = id or "bosse"
    if Redraw then Redraw() end
end

local TAB_H = 38   -- 1.0.29.0: Segmente statt Textreiter (vorher 30); Hoehe ist voll (Scholomance 716 von 716 px)
function WeintCodex.DungeonPages.DrawTabs(f, y, tabs)
    -- 1.0.29.0 (Spieler: "die Unterteilung uebersieht man schnell"): die
    -- Reiter als Segmente wie bei den Berufen statt als Text mit Strich -
    -- dieselbe Leiste wie ueberall im Codex.
    local strip = CreateFrame("Frame", nil, f)
    strip:SetHeight(TAB_H)
    strip:SetPoint("TOPLEFT",  f, "TOPLEFT",   PAD_X, y)
    strip:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD_X, y)
    rows[#rows + 1] = strip
    local items, sel = {}, 1
    for i, t in ipairs(tabs) do
        items[i] = { text = t.label, key = t.id }
        if t.id == selectedTab then sel = i end
    end
    strip._fullW = f:GetWidth() and (f:GetWidth() - 2 * PAD_X) or nil
    local bar = WeintCodex.CreateSegmentedControl(strip, { items = items, selected = sel,
        prominent = true, fillWidth = strip._fullW,
        onSelect = function(key) WeintCodex.DungeonPages.SetTab(key) end })
    bar:SetPoint("TOPLEFT", strip, "TOPLEFT", 0, 0)
    strip.bar = bar
    strip.buttons = {}
    for i, seg in ipairs(bar.segs or {}) do
        seg.tabId = tabs[i].id
        strip.buttons[i] = seg
    end
    WeintCodex.DungeonPages.tabStrip = strip
    WeintCodex.DungeonPages.tabBadge = nil
    strip._fresh = true
    return y - TAB_H
end

-- Knoepfe des Kopfs (Entwurf: "Gruppe pruefen", "Eingang auf Karte").
-- Sie sitzen in der Titelzeile (WeintCodex.TitleBarActions) - in der
-- Kopfkarte selbst laege ihnen das Tatsachenband im Weg, dessen Breite
-- gerechnet ist.
local headActions
function WeintCodex.DungeonPages.ShowHeadActions(dungeon)
    local host = WeintCodex.TitleBarActions
    if not host then return end
    if not headActions then
        headActions = {}
        headActions.group = WeintCodex.CreateButton(host, { text = "Gruppe prüfen", kind = "secondary", height = 26,
            onClick = function()
                local nav = WeintCodex.Navigation
                if nav then nav.GoToTab("gruppe") end
                local GC = WeintCodex.GroupCheck
                if GC and GC.Run then pcall(GC.Run) end
            end })
        headActions.group:SetWidth(120)
        headActions.gate = WeintCodex.CreateButton(host, { text = "Eingang auf Karte", kind = "primary", height = 26,
            onClick = function(self)
                local e = headActions.entrance
                local QM = WeintCodex.QuestMap
                if e and QM and QM.Show then QM.Show(e.place, e.title) end
            end })
        headActions.gate:SetWidth(140)
        headActions.gate:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, -7)
    end
    local list = J and J.Entrances and J.Entrances(dungeon.id) or {}
    local e = list[1]
    headActions.entrance = e and { place = { map = e.map, x = e.x, y = e.y,
        who = dungeon.name .. (e.label and (" – " .. e.label) or ""), gate = true }, title = "Eingang: " .. dungeon.name } or nil
    headActions.group:ClearAllPoints()
    if headActions.entrance then
        headActions.gate:Show()
        headActions.group:SetPoint("RIGHT", headActions.gate, "LEFT", -8, 0)
    else
        headActions.gate:Hide()
        headActions.group:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, -7)
    end
    headActions.group:Show()
end
function WeintCodex.DungeonPages.HeadActions() return headActions end

local function DrawDungeonAt(f, dungeon, withInspector)
    ClearRows()
    WeintCodex.DungeonPages.itemRows = 0   -- fuer den Prueflauf: Gegenstandszeilen dieser Runde
    WeintCodex.DungeonPages.mapLinks = 0   -- und Kartenlinks
    WeintCodex.DungeonPages.questTiles = 0
    WeintCodex.DungeonPages.entranceLinks = 0
    wipe(questMarks)       -- Queststatus: nur die Kacheln dieser Runde
    questSummary = nil
    f._relayout = nil
    gridCols, gridLongest = 0, 0

    -- EIN DETAILBEREICH OHNE INHALT NIMMT KEINE BREITE. SetInspector
    -- zeigt nichts, wenn die Liste leer ist - die Seite raeumte ihm
    -- die 420 px aber trotzdem ein und rechnete mit einer Breite, die
    -- sie gar nicht hergeben musste. Fuer die Dungeons ohne Bestand
    -- und ohne Herkunft (Alcaz Island Prison, Krol'dok Stronghold,
    -- Shaper's Terrace) war das die halbe Seite fuer nichts.
    local blocks = withInspector and DungeonInspector(dungeon) or nil
    withInspector = (blocks ~= nil and #blocks > 0)

    inspectorShown = withInspector
    if withInspector then
        WeintCodex.Navigation.SetInspector(blocks)
    else
        WeintCodex.Navigation.ClearInspector()
    end

    -- DER AUSGEWAEHLTE BOSS WIRD VOR DEM ZEICHNEN AUFGELOEST, nicht
    -- danach: der Bossabschnitt richtet sich danach (siehe
    -- DrawBosses, `bossOpen`), und eine Kennung aus einem anderen
    -- Dungeon darf dabei nicht als "ein Boss ist offen" durchgehen.
    local boss
    if selectedBoss then
        for _, candidate in ipairs(dungeon.bosses or {}) do
            if candidate.id == selectedBoss then boss = candidate end
        end
        if not boss then selectedBoss = nil end
    end

    local y = DrawHead(f, dungeon)
    WeintCodex.DungeonPages.ShowHeadActions(dungeon)
    local tabs = WeintCodex.DungeonPages.Tabs(dungeon)
    local known = false
    for _, t in ipairs(tabs) do if t.id == selectedTab then known = true end end
    if not known then selectedTab = "bosse" end
    -- Luft um die Reiter nur, wo die Seite sie hat (Scholomance fuellt das
    -- kleinste Fenster auf den Punkt).
    local roomy = AvailableHeight() >= 740 or #(dungeon.bosses or {}) <= 9
    y = WeintCodex.DungeonPages.DrawTabs(f, y - (roomy and 6 or 0), tabs) - (roomy and 4 or 0)

    if selectedTab == "quests" then
        y = DetailCard(f, y - 8, { build = function(inner, w)
            return -DrawJournal(inner, 0, w, dungeon, "quests")
        end })
    elseif selectedTab == "beute" then
        y = DetailCard(f, y - 8, { build = function(inner, w)
            local yy = 0
            for _, b in ipairs(dungeon.bosses or {}) do
                if J and #(J.Loot(dungeon.id, b.id) or {}) > 0 then
                    yy = BodyText(inner, yy, b.name or "?", w, { size = 13, color = "textBright" }) - 4
                    yy = DrawLoot(inner, yy, w, dungeon, b)
                end
            end
            yy = DrawJournal(inner, yy, w, dungeon, "others")
            if yy == 0 then
                yy = BodyText(inner, yy, "Zu diesem Dungeon ist keine Beute bekannt.", w, { color = "textDim" })
            end
            return -yy
        end })
    elseif selectedTab == "karte" then
        y = DetailCard(f, y - 8, { build = function(inner, w)
            local yy = 0
            local DM = WeintCodex.UIDungeonMap
            -- 1.0.29.0: oeffnet die Karte selbst (Weltkarte mit Dungeonkarte
            -- darueber), nicht mehr nur diese Seite.
            if DM and DM.HasMap and DM.HasMap(dungeon.id) then
                local b = WeintCodex.CreateButton(inner, { text = "Dungeonkarte öffnen", kind = "secondary", height = 30,
                    tooltip = "Öffnet die Weltkarte mit der Karte dieses Dungeons darüber – auch von außerhalb.",
                    onClick = function() DM.ShowDungeon(dungeon.id) end })
                if DM.AttachOpen then DM.AttachOpen(b, DM.InstOf(dungeon.id)) end
                b:SetWidth(200)
                b:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, yy)
                yy = yy - 40
                -- 1.1.29.0: die Karte selbst, mit den Bossen; Klick oeffnet den Boss.
                local map, mh
                if DM.Preview then
                    map, mh = DM.Preview(inner, DM.InstOf(dungeon.id), math.min(w, 640), 440, function(did, bossId)
                        WeintCodex.DungeonPages.Select(did, bossId)
                    end)
                end
                if map then
                    map:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, yy)
                    yy = yy - mh - 14
                end
            end
            yy = DrawEntrances(inner, yy, w, dungeon)
            yy = DrawKeys(inner, yy, w, dungeon)
            if yy == 0 then
                yy = BodyText(inner, yy, "Für diesen Dungeon ist weder Karte noch Eingang bekannt.", w, { color = "textDim" })
            end
            return -yy
        end })
    else
        y = DrawBosses(f, y - 1, dungeon, boss ~= nil)   -- 1.0.29.0: Segmentleiste bringt eigenen Abstand
        if boss then
            y = DrawBossDetail(f, y - CARD_GAP, dungeon, boss)
        else
            y = DrawRoster(f, y - CARD_GAP, dungeon)
        end
    end

    pageUsed = -y
end

-- ERST DER DETAILBEREICH WIE BEI SCHLACHTZUEGEN, DANN DIE MESSUNG.
-- Zwei Dinge koennen die Seite in die volle Breite zwingen, und
-- beide sind gerechnet, nicht geschaetzt:
--
--   1. SIE PASST NICHT. Viele Bosse, viele Fluegelreiter - dann
--      bliebe der Kontextkarte nicht einmal ihre Mindesthoehe.
--      Gemessen wird mit derselben Rechnung, mit der load_test.lua
--      das Budget prueft (PageHeight gegen PageBudget), damit hier
--      kein Fall entsteht, den der Prueflauf nicht ohnehin
--      durchspielt.
--   2. DAS RASTER WAERE KEINES MEHR. Bei offenem Detailbereich
--      bleiben dem Inhalt im kleinsten Fenster 232 px - darin steht
--      eine Karte je Zeile, und eine Spalte ist keine Uebersicht,
--      sondern eine Liste. Kaeme die Seite in voller Breite auf
--      mehr als eine Spalte, ist die Uebersicht den Bereich wert:
--      seine Auskuenfte (Herkunft, klassischer Dungeon) traegt dann
--      die Kontextkarte im Seitenkoerper (SourceFooter), es geht also
--      keine verloren.
--
-- Im voreingestellten Fenster (1500 px) greift Nummer 2 nicht: dort
-- bleiben dem Inhalt auch mit Bereich 552 px, und das sind drei
-- Spalten. Sie ist die Regel fuer das kleinste zulaessige Fenster.
-- 1.0.29.0 (Spieler: "unterschiedliche Auflistungen, das muss einheitlich"):
-- Die Dungeonseite steht immer in voller Breite. Mit Detailbereich wurde
-- die Kopfkarte schmal und das Raster klein, ohne je nach Dungeon anders;
-- seine Auskuenfte (Herkunft, klassisch) traegt die Reiterleiste und die
-- Kontextkarte ohnehin.
local DUNGEON_INSPECTOR = false
local function DrawDungeon(f, dungeon)
    if not DUNGEON_INSPECTOR then
        DrawDungeonAt(f, dungeon, false)
        return
    end
    DrawDungeonAt(f, dungeon, true)

    local wideCols = gridCols
    if Narrows() and gridLongest > 0 then
        local full = ContentWidth() + (M.DETAIL_W + M.DETAIL_GAP + M.PAD_X)
        wideCols = GridLayout(full - 2 * PAD_X, gridLongest)
    end

    if pageUsed > WeintCodex.DungeonPages.PageBudget()
        or (gridCols == 1 and wideCols > 1) then
        DrawDungeonAt(f, dungeon, false)
    end
end

--------------------------------------------------
-- Uebersicht: alles, was sich beschwoeren laesst
--------------------------------------------------
-- Verstreut ueber neunundzwanzig Dungeons waere diese Auskunft
-- keine. Deshalb hat sie eine eigene Seite, erreichbar aus der
-- Spalte - und jede Zeile fuehrt zum Boss.

local BuildTree

local function DrawSummons(f)
    ClearRows()
    if headActions then headActions.group:Hide() headActions.gate:Hide() end
    f._relayout = nil

    -- Diese Uebersicht gehoert zu keinem einzelnen Dungeon - kein
    -- Detailbereich, dafuer die volle Breite fuer die Liste.
    inspectorShown = false
    WeintCodex.Navigation.ClearInspector()

    local all = D.AllSummonable()

    local head = WeintCodex.PageHead(f, {
        eyebrow   = "Dungeons",
        title     = "Beschwörbare Zusatzbosse",
        titleSize = 30,
        sub       = #all .. " Gegner erscheinen erst, wenn die Gruppe etwas dafür tut",
        subSize   = 13,
        subColor  = "textMuted",
        height    = 10 + 6 + 34 + 4 + 16,
    })
    rows[#rows + 1] = head

    local y = -(PAD_Y + head.Height) - GAP

    pageUsed = -DetailCard(f, y, {
        title     = "Wo es welche gibt",
        titleFont = WeintCodex.Fonts.sansSemi,
        titleSize = 15,
        build = function(inner, w)
            local y = 0
            local ROW = 30
            for _, entry in ipairs(all) do
                local row = CreateFrame("Button", nil, inner)
                row:SetHeight(ROW)
                row:SetPoint("TOPLEFT",  inner, "TOPLEFT",  0, y)
                row:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, y)
                local bg = row:CreateTexture(nil, "BACKGROUND")
                bg:SetAllPoints(row)
                bg:SetColorTexture(1, 1, 1, 0)

                local name = WeintCodex.Label(row, entry.boss.name, { color = "textNormal", size = 13 })
                name:SetPoint("LEFT", row, "LEFT", 4, 0)

                local where = WeintCodex.Eyebrow(row, entry.dungeon.name,
                    { color = "textFaint", size = 9, justify = "RIGHT" })
                where:SetPoint("RIGHT", row, "RIGHT", -4, 0)

                row:SetScript("OnEnter", function()
                    bg:SetColorTexture(1, 1, 1, 0.04)
                    name:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
                end)
                row:SetScript("OnLeave", function()
                    bg:SetColorTexture(1, 1, 1, 0)
                    name:SetTextColor(C.textNormal[1], C.textNormal[2], C.textNormal[3])
                end)
                row:SetScript("OnClick", function()
                    selectedId   = entry.dungeon.id
                    selectedBoss = entry.boss.id
                    selectedWing = entry.boss.wing
                    showSummons  = false
                    BuildTree(f)
                end)
                WeintCodex.RowLine(row, -(ROW - 1))
                y = y - ROW
            end
            if #all == 0 then
                y = BodyText(inner, y, "Keiner bekannt.", w)
            end

            -- DIE WICHTIGE UNTERSCHEIDUNG, UND SIE WIRD STAENDIG
            -- VERWECHSELT: Spieler beschwoeren und Bosse beschwoeren
            -- sind zwei verschiedene Dinge, und nur eines davon geht
            -- in Forever ueberhaupt.
            y = BodyHeading(inner, y - 20, "Spieler beschwören ist etwas anderes")
            y = BodyText(inner, y, D.SUMMONING.players or "", w)
            local label = S.Label(D.SUMMONING.source)
            if label then
                y = BodyText(inner, y - 4, label, w, { size = 11, color = "warningBright" })
            end
            return -y
        end,
    })
end

--------------------------------------------------
-- Neu zeichnen, was gerade dran ist
--------------------------------------------------

Redraw = function()
    if not page then return end
    if showSummons then
        WeintCodex.SetBreadcrumb("Dungeons", "Beschwörbare Zusatzbosse")
        DrawSummons(page)
        return
    end
    local dungeon = D.Get(selectedId)
    if not dungeon then return end
    local bossName
    for _, boss in ipairs(dungeon.bosses or {}) do
        if boss.id == selectedBoss then bossName = boss.name end
    end
    if bossName then
        WeintCodex.SetBreadcrumb("Dungeons", dungeon.name, bossName)
    else
        WeintCodex.SetBreadcrumb("Dungeons", dungeon.name)
    end
    DrawDungeon(page, dungeon)
end

--------------------------------------------------
-- Die Spalte links: Dungeons, nach Stufe
--------------------------------------------------
-- Stufenabschnitte als Koepfe, darunter die Instanzen des offenen
-- Abschnitts. So sucht man einen Dungeon: nach Stufe, nicht nach
-- Namen. Bosse stehen hier NICHT mehr - sie stehen auf der Seite,
-- wo Platz fuer sie ist. Die Spalte passt damit immer (642 von 716
-- px im groessten Abschnitt), und load_test.lua misst es nach.

-- ZWEI ZEILEN, UND DIE ZWEITE TRAEGT BEIDES. Bis 5.2.0.3 stand die
-- Herkunft ("FOREVER") als gesperrtes Kennzeichen rechts in der
-- Zeile - und nahm der Beschriftung rund 70 der 176 px, die sie hat.
-- Sichtbar war das als abgeschnittener Name: "Temple of Atal'Hakk…",
-- "Alcaz Island Priso…". Der Name ist aber das, wonach man in dieser
-- Spalte sucht; er bekommt die ganze Breite, und die zweite Zeile
-- sagt in einem Zug, aus welchem Spiel der Dungeon ist und fuer
-- welche Stufen er gedacht ist.
local function InstanceItem(f, dungeon)
    local kind  = D.IsLegacy(dungeon) and "Classic" or "Forever"
    local range = D.LevelRange(dungeon)

    return {
        label  = dungeon.name,
        -- Ohne Stufenbereich steht nur die Herkunft da. "Stufe ?"
        -- waere eine Auskunft, die niemand hat.
        status = range and (kind .. " · Stufe " .. range) or kind,
        onClick = function()
            local changed = (selectedId ~= dungeon.id)
            selectedId  = dungeon.id
            showSummons = false
            -- Ein zweiter Klick auf den offenen Dungeon fuehrt zurueck
            -- zur Aufstellung. Waehrend die Spalte gebaut wird, klickt
            -- nicht der Nutzer, sondern ActivateIndex - dann bleibt
            -- die Bossauswahl stehen (Select() setzt sie vorher).
            if changed or not building then
                selectedBoss = nil
            end
            if changed then selectedWing = nil end
            Redraw()
        end,
    }
end

local function SummonRow(f)
    return {
        label   = "Beschwörbare Zusatzbosse",
        status  = "Übersicht · " .. tostring(#D.AllSummonable()) .. " im Spiel",
        onClick = function()
            showSummons  = true
            selectedBoss = nil
            Redraw()
        end,
    }
end

-- Design 12/2026 (Entwurf "Dungeons"): die Liste nach dem, was sie fuer
-- DICH bedeutet - Passt jetzt · Bald · Spaeter · Hinter dir. Gerechnet
-- aus der Stufe des Clients und dem Stufenbereich des Bestands; ohne
-- Stufe (oder wenn eine Gruppe die Spalte sprengen wuerde) bleiben die
-- festen Stufenabschnitte (D.Brackets). Nie geraten: ohne Bereich steht
-- ein Dungeon unter "Spaeter", nicht unter "Passt".
local SOON = 5
function WeintCodex.DungeonPages.FitGroups(level, list)
    if type(level) ~= "number" then return nil end
    local groups = {
        { key = "now",   label = "Passt jetzt", dungeons = {} },
        { key = "soon",  label = "Bald",        dungeons = {} },
        { key = "later", label = "Später",      dungeons = {} },
        { key = "past",  label = "Hinter dir",  dungeons = {} },
    }
    for _, d in ipairs(list or D.AllInstances()) do
        local lo, hi = tonumber(d.minLevel), tonumber(d.maxLevel)
        local g
        if lo and hi and hi < level then g = 4
        elseif lo and lo <= level then g = 1
        elseif lo and lo <= level + SOON then g = 2
        else g = 3 end
        table.insert(groups[g].dungeons, d)
    end
    local out = {}
    for _, g in ipairs(groups) do
        if #g.dungeons > 0 then out[#out + 1] = g end
    end
    return out
end

local function TreeBuckets()
    local lvl = MyLevel()
    local groups = WeintCodex.DungeonPages.FitGroups(lvl)
    if groups then
        -- Passt jede Gruppe offen in die Spalte? Sonst die festen Abschnitte.
        for _, g in ipairs(groups) do
            local probe = {}
            for _, x in ipairs(groups) do probe[#probe + 1] = { isGroup = true, label = x.label } end
            for _, d in ipairs(g.dungeons) do probe[#probe + 1] = { label = d.name, status = "x" } end
            probe[#probe + 1] = { label = "Beschwörbare Zusatzbosse", status = "x" }
            if not WeintCodex.Navigation.Fits(probe) then groups = nil break end
        end
    end
    if groups then return groups, true end
    return D.Brackets(), false
end
WeintCodex.DungeonPages.TreeBuckets = TreeBuckets

BuildTree = function(f)
    building = true

    local current = D.Get(selectedId) or D.AllInstances()[1]
    selectedId  = current and current.id or nil
    local buckets = TreeBuckets()
    openBracket = 1
    for index, bucket in ipairs(buckets) do
        for _, d in ipairs(bucket.dungeons) do
            if d.id == selectedId then openBracket = index end
        end
    end

    local items = {}
    for index, bucket in ipairs(buckets) do
        items[#items + 1] = {
            isGroup = true,
            label   = bucket.label,
            rangeLo = bucket.min,
            rangeHi = bucket.max,
            count   = #bucket.dungeons,
            open    = (index == openBracket),
            onClick = function()
                openBracket = index
                local first = bucket.dungeons[1]
                if first then
                    selectedId   = first.id
                    selectedBoss = nil
                    selectedWing = nil
                    showSummons  = false
                end
                if not building then BuildTree(f) end
            end,
        }
        if index == openBracket then
            for _, dungeon in ipairs(bucket.dungeons) do
                items[#items + 1] = InstanceItem(f, dungeon)
            end
        end
    end
    items[#items + 1] = SummonRow(f)

    -- Welche Zeile ist die aktive? Ueber den Inhalt gesucht und
    -- nicht mitgezaehlt: Gruppenkoepfe zaehlen in sidebarItems nicht
    -- mit, ein mitlaufender Zaehler saesse also daneben.
    local active, cursor = 1, 0
    for _, item in ipairs(items) do
        if not item.isGroup then
            cursor = cursor + 1
            if showSummons then
                if item.label == "Beschwörbare Zusatzbosse" then active = cursor end
            elseif item.label == (current and current.name) then
                active = cursor
            end
        end
    end

    WeintCodex.Navigation.BuildSidebar("Dungeons", items)
    WeintCodex.Navigation.ActivateIndex(active)

    building = false
end

--------------------------------------------------
-- Von aussen auf einen Dungeon oder Boss zeigen
--------------------------------------------------
-- Die Suche kennt neunundzwanzig Instanzen mit Stufenbereich, und
-- ein Treffer soll dort landen, wo er hingehoert.

function WeintCodex.DungeonPages.Select(dungeonId, bossId)
    local dungeon = D.Get(dungeonId)
    if not dungeon then return false end

    if selectedId ~= dungeon.id then selectedTab = "bosse" end
    selectedId   = dungeon.id
    selectedBoss = nil
    selectedWing = nil
    showSummons  = false
    if bossId then selectedTab = "bosse" end

    if bossId then
        for _, boss in ipairs(dungeon.bosses or {}) do
            if boss.id == bossId then
                selectedBoss = bossId
                selectedWing = boss.wing
            end
        end
    end

    if page and page:IsShown() then BuildTree(page) end
    return true
end

--------------------------------------------------

function WeintCodex.DungeonPages.Show()
    local cp = WeintCodex.ContentPanel
    for _, child in pairs({ cp:GetChildren() }) do child:Hide() end

    -- Der Detailbereich wird nicht hier pauschal geleert: SwitchTo tut
    -- das schon vor jedem Tabwechsel, und innerhalb des Tabs setzt ihn
    -- DrawDungeon/DrawSummons bei jeder Zeichnung neu - je nachdem, ob
    -- gerade ein einzelner Dungeon oder die Uebersicht gezeigt wird.

    local f = BuildPage()
    f:Show()

    BuildTree(f)
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("modules/dungeonpages.lua", function() return { cardArt = cardArt, pendingItems = pendingItems, FACTION_TEXT = FACTION_TEXT, CLASS_TEXT = CLASS_TEXT, questMarks = questMarks, SUMMARY_ORDER = SUMMARY_ORDER, counts = counts, INVITE_WEEKDAYS = INVITE_WEEKDAYS } end)
