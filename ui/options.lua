--------------------------------------------------
-- WeintCodex :: Oberflaeche - Einstellungsfenster
--------------------------------------------------
-- Ein eigenes Fenster (/wcui, seit 1.0.19.0 auch /wc einstellungen - das
-- eine Fenster fuer Codex und Oberflaeche), aufgebaut wie das der Vorlage
-- (EllesmereUI): links Schnellstart und Rubriken, oben Titel, Beschreibung
-- und der Schalter des Moduls, darunter Reiter, dann die Einstellungen
-- in zwei Spalten, unten eine Fussleiste mit "Rahmen entsperren" und
-- "Neu laden".
--
-- WARUM EIN EIGENES FENSTER und keine Seite im Hauptfenster: wer an
-- Namensplaketten dreht, will die Spielwelt dabei sehen. Das Hauptfenster
-- ist 1500 px breit und deckt sie zu; dieses ist 1000 und laesst sich
-- verkleinern. Die Einstellungsseite des Hauptfensters fuehrt hierher
-- (modules/settings.lua, Ansicht "Oberflaeche").
--
-- AUSSEHEN. Nur Bausteine aus core/ui.lua - Schalter, Regler,
-- Auswahlliste, Farbfeld, Knopf, Reiterleiste, Bildlauf. Der Aufbau ist
-- der der Vorlage, die Sprache die von WeintCodex ("Graphit").
--
-- BILDLAUF. Die Regel "nichts muss scrollen" gilt fuer die Spalten des
-- Hauptfensters. Hier rollt genau eine Flaeche, die dafuer gebaut ist:
-- der Einstellungsbereich. Die Seitenleiste rollt nie - sie traegt vier
-- feste Eintraege und hat Platz fuer mehr als doppelt so viele.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIOptions = {}

local O = WeintCodex.UIOptions
local K = WeintCodex.UIKit
local Mod   -- Modul oder Ansicht (6.103.0.0, unten bei O.Views)
local C = WeintCodex.Colors
local F = WeintCodex.Fonts

local W, H     = 1000, 680
local SIDE_W   = 224
local LOGO     = 40         -- Logo vor "WeintCodex" (media/ui/logo_64)
-- Seitenleiste: seit 6.0.0.3 elf Eintraege. 38 hoch, 40 Schritt - der
-- Prueflauf haelt die belegte Hoehe gegen die Fensterhoehe (nichts in der
-- Seitenleiste darf rollen muessen).
-- 36/34 statt 40/38 seit 6.4.0.0: zwoelf Module (Erinnerungen) und
-- trotzdem Luft fuer eins mehr (load_test.lua).
local SIDE_ROW_H, SIDE_ROW_STEP = 28, 30   -- 6.103.0.0: Komfort in vier Themen, drei Eintraege mehr
local HEAD_H   = 96
local TABS_H   = 38
local FOOT_H   = 58
local PAD      = 28
local GAP      = 32
local SCROLL_W = 10

local CONTENT_W = W - SIDE_W - PAD * 2 - SCROLL_W
local CELL_W    = math.floor((CONTENT_W - GAP) / 2)

O.CONTENT_W, O.CELL_W = CONTENT_W, CELL_W
O.HEIGHT = H


--------------------------------------------------
-- RUBRIKEN (Design 12/2026, Etappe 6; Funktionsinventur Teil C2)
--------------------------------------------------
-- Ein Fenster fuer Codex und Oberflaeche. Links stehen der Schnellstart
-- und zwoelf Rubriken; die gewaehlte klappt ihre Eintraege darunter auf
-- (Module, Teile von Modulen, Codex-Ansichten). Ein Eintrag hat seine
-- Reiter wie bisher. Gespeichert wird, wo es immer lag - die Zuordnung
-- unten ist nur Anzeige: kein Schluessel, kein Modul und kein Befehl
-- aendert sich. Ein Modul, dessen Seiten in mehrere Rubriken gehoeren
-- (Komfort, Allgemein), zeigt sich als mehrere Eintraege (O.Views).
-- 1.0.28.0: sortiert nach Spielsituation - was man sieht, was im Kampf
-- zaehlt (Kampf & Ruhe neben Klasse & Gruppe), Alltag, System.
O.CATEGORIES = {
    { key = "cat_codex",     title = "Codex-Fenster",      description = "Das WeintCodex-Fenster selbst, seine Verweise an Fenstern des Spiels und die Schalter, die auch auf Seiten des Codex stehen." },
    { key = "cat_aussehen",  title = "Aussehen",           description = "Design, Schrift, Glanz, Tooltip und Mauszeiger." },
    { key = "cat_rahmen",    title = "Rahmen & Plaketten", description = "Namensplaketten, Einheiten- und Gruppenrahmen." },
    { key = "cat_leisten",   title = "Aktionsleisten",     description = "Leisten, Erfahrung, Makros und was nach dem Stufenaufstieg neu ist." },
    { key = "cat_kampf",     title = "Kampf & Ruhe",       description = "Was dir im Kampf etwas anzeigt oder dich warnt: Ruhe und Kampf, Hinweise, Erinnerungen, Schadensanzeige, Bosskämpfe." },
    { key = "cat_klasse",    title = "Klasse & Gruppe",    description = "Was du in der Gruppe aktiv bedienst: Klickzauber, Markieren, Abklingzeiten, Gruppenwerkzeuge, Segen, PvP." },
    { key = "cat_karte",     title = "Karte & Quests",     description = "Minikarte, Weltkarte, Questpfeil, Questliste, Sammeln und Unterwegs." },
    { key = "cat_taschen",   title = "Taschen & Handel",   description = "Taschen, Händler, Auktionshaus und Post." },
    { key = "cat_chat",      title = "Chat & Soziales",    description = "Chat, Flüstern, Gespräche und Danke." },
    { key = "cat_profile",   title = "Profile",            description = "Einstellungen je Charakter." },
    { key = "cat_companion", title = "Companion & Zugriff", description = "Zugriffsprofil und die Brücke zur Companion." },
    { key = "cat_diagnose",  title = "Diagnose",           description = "Fehler, Speicherzustand und was WeintCodex über Forever weiß." },
}
O.CAT = {}
for i, c in ipairs(O.CATEGORIES) do c.order = i O.CAT[c.key] = c end

-- Wo ein Modul steht: eine Rubrik, oder je Seite ("_" = alle uebrigen).
-- Ein Wert "rubrik.teil" teilt eine Rubrik in mehrere Eintraege desselben
-- Moduls (damit keine Reiterleiste umbricht).
O.PLACE = {
    general = { allgemein = "cat_aussehen", glanz = "cat_aussehen", tooltip = "cat_aussehen",
                ruhe = "cat_kampf", profile = "cat_profile", _ = "cat_aussehen" },
    -- C2: NPC-Farben der Plaketten unter Chat & Soziales, Gruppenwerkzeuge
    -- unter Klasse & Gruppe, Abklingzeitmanager ebenso; die Erinnerungen
    -- (warnen/zeigen an) unter Kampf & Ruhe.
    nameplates = { npcs = "cat_chat", _ = "cat_rahmen" },
    unitframes = "cat_rahmen",
    groupframes = { gruppenwerkzeuge = "cat_klasse", _ = "cat_rahmen" },
    actionbars = "cat_leisten",
    minimap = "cat_karte", questarrow = "cat_karte", questtracker = "cat_karte",
    chat = "cat_chat",
    bags = "cat_taschen",
    damagemeter = "cat_kampf",
    reminders = { abklingzeitmanager = "cat_klasse", _ = "cat_kampf" },
    comfort = {
        automatik = "cat_taschen", auktion = "cat_taschen", post = "cat_taschen",
        anzeigen = "cat_kampf", rausda = "cat_kampf", wenigleben = "cat_kampf", gruppencds = "cat_kampf",
        boss = "cat_kampf.boss", boss_bars = "cat_kampf.boss", boss_sounds = "cat_kampf.boss", boss_bosses = "cat_kampf.boss",
        wuerfe = "cat_klasse", automark = "cat_klasse", helfer = "cat_klasse", ringe = "cat_klasse", segen = "cat_klasse", klicks = "cat_klasse", notizen = "cat_klasse",
        klickzauber = "cat_klasse.klick", entfluchen = "cat_klasse.klick", pvp = "cat_klasse.klick",
        stufenaufstieg = "cat_leisten", makros = "cat_leisten", automakros = "cat_leisten", belegung = "cat_leisten",
        karte = "cat_karte", rezepthaendler = "cat_karte", questhilfe = "cat_karte", bequem = "cat_taschen", inventar = "cat_taschen", taschenhelfer = "cat_taschen",
        sammeln = "cat_karte.weg", glitzern = "cat_karte.weg", selten = "cat_karte.weg", flugspiele = "cat_karte.weg",
        fluestern = "cat_chat", gespraeche = "cat_chat", danke = "cat_chat", chatfilter = "cat_chat",
        zeiger = "cat_aussehen", aufraeumen = "cat_aussehen",
        verweise = "cat_codex",
        fehler = "cat_diagnose",
        _ = "cat_karte.weg",
    },
}
-- Namen der Teil-Eintraege (sonst der Titel des Moduls).
O.VIEW_TITLES = {
    ["general@cat_aussehen"]      = { "Allgemein", "Hauptschalter, Design, Schrift, Glanz, Tooltip und Fenster." },
    ["general@cat_kampf"]         = { "Ruhe und Kampf", "Was außerhalb des Kampfes zurücktritt und im Kampf wiederkommt." },
    ["general@cat_profile"]       = { "Profile", "Einstellungen je Charakter – fest bis zum Neuladen." },
    ["comfort@cat_taschen"]       = { "Händler, Auktion, Post", "Reparieren, Schrott verkaufen, Gegenstände markieren, Auktionshaus, Post, Bequemes und die Schalter der Seite Inventar." },
    ["nameplates@cat_chat"]       = { "Farben je NPC", "Plaketten einzelner NPCs in eigener Farbe." },
    ["groupframes@cat_klasse"]    = { "Gruppenwerkzeuge", "Bereitschaftscheck, Pull-Timer, Markierungen und was die Gruppenführung braucht." },
    ["reminders@cat_klasse"]      = { "Abklingzeitmanager", "Eigene Abklingzeiten und Procs als Symbole und Leisten." },
    ["comfort@cat_kampf"]         = { "Hinweise & Warnungen", "Kampfhinweis, Bildrate, schwebende Zahlen, Haltbarkeit, wenig Leben, „Raus da!“ und die Abklingzeiten deiner Gruppe." },
    ["comfort@cat_kampf.boss"]    = { "Bosskämpfe", "Timer und Warnungen im Bosskampf: Pull und Pause, Leisten und Zeitleiste, Töne je Anlass – und je Boss, wann seine Fähigkeiten kommen." },
    ["comfort@cat_klasse"]        = { "Gruppenhilfen", "Würfe, Markieren, Annehmen ohne Klick, Notizen zu Spielern, Helfer, Ringe und – für Paladine – die Segen." },
    ["comfort@cat_klasse.klick"]  = { "Klickzauber & PvP", "Klickzauber, Entfluchen auf Klick und Hilfen im PvP." },
    ["comfort@cat_leisten"]       = { "Stufenaufstieg & Makros", "Was nach dem Aufstieg neu ist, alte Ränge in der Leiste, der Makro-Helfer, Makros, die sich selbst aktualisieren, und gesicherte Leistenbelegungen." },
    ["comfort@cat_karte"]         = { "Karte & Quests", "Weltkarte, Koordinaten, Rezepthändler und Questhilfe." },
    ["comfort@cat_karte.weg"]     = { "Sammeln & Unterwegs", "Sammeln, Glitzern, seltene Gegner und die Flugspiele." },
    ["comfort@cat_chat"]          = { "Flüstern & Gespräche", "Flüstern als Messenger, Gespräche mit NPCs, Danke für Buffs und der Filter für den Handelskanal." },
    ["comfort@cat_aussehen"]      = { "Maus & Aufräumen", "Mauszeiger, Zeiger auf dem Bildschirm und was das Spiel ungefragt einblendet." },
    ["comfort@cat_codex"]         = { "Verweise & Seiten", "Knöpfe zu Codex an Fenstern des Spiels und die Schalter des Kompendiums." },
    ["comfort@cat_diagnose"]      = { "Fehler", "Fehler zum Kopieren und die gespeicherten Fehler." },
}

-- Rubrik eines Eintrags (Modul, Teil eines Moduls oder eigene Ansicht).
function O.CategoryOf(key)
    local v = O.VIEWS and O.VIEWS[key]
    if v and v.cat then return v.cat end
    local p = O.PLACE[key]
    if type(p) == "string" then return (p:match("^[^.]+")) end
    if type(p) == "table" then return ((p._ or "cat_karte"):match("^[^.]+")) end
    return "cat_karte"   -- ein neues Modul ohne Platz: sichtbar, nie nirgends
end

--------------------------------------------------
-- Modul "Allgemein" (Hauptschalter, Schrift, Balken)
--------------------------------------------------


-- Erscheinungsbild der Flaechen (core/ui.lua, WeintCodex.LOOKS).
O.LOOK_CELL = { type = "dropdown", label = "Design der Oberfläche", key = "look", reload = true, items = {
        { value = "schwarz",     text = "Schwarz (Standard)" },
        { value = "transparent", text = "Transparent – die Welt scheint durch" },
        { value = "klassisch",   text = "Holz – mit gelbem Rand" },
        { value = "konsole",     text = "Konsole – Leisten unten, Karte in der Mitte" } },
    disabled = function() return not K.UIEnabled() end,
    tooltip = "Füllung und Rand aller Flächen der Oberfläche: Rahmen, Leisten, Schadensanzeige, Tooltips. Gilt nach dem Neuladen. „Konsole“ ordnet außerdem unten neu an: Aktionsleisten links und rechts, die Minikarte in einem Ring dazwischen. Nach der Wahl führt ein Fenster durch den Wechsel – auf Wunsch mit eigenem Profil – und prüft nach dem Neuladen, ob alles steht." }

K.Register({
    key = "general", group = "general", order = 0,
    title = "WeintCodex-Oberfläche",
    -- Die Beschreibung haengt an UIKit.OPT_IN (ui/kit.lua): solange der
    -- Client keine Einstellungen speichert, ist die Oberflaeche fuer alle an.
    description = K.OPT_IN
        and "Ein eigenes, schlichtes Interface zu WeintCodex – freiwillig, mit eigenem Layout. Aus bleibt alles, wie das Spiel es zeigt; „Komfort“ geht trotzdem."
        or "Das Interface von WeintCodex: Plaketten, Rahmen, Leisten, Karte, Chat, Taschen und Schadensanzeige. Jedes Modul lässt sich einzeln abschalten.",
    defaults = (function()
        -- highlight: die Farbe der Oberflaeche - Klasse (Standard) oder
        -- Violett (6.6.2.4 nur Rahmen, seit 6.6.3.1 der ganze Akzent).
        local d = { font = "cond", outline = "thin", barStyle = "glanz", shadows = true, windowScale = 100,
                    highlight = "class", highlightColor = WeintCodex.VioletRGB(),
                    -- 6.10.0.0: Feineinstellungen jeder Seite zugeklappt (Builder:Advanced).
                    showAdvanced = false,
                    -- 6.105.0.0: Erscheinungsbild (WeintCodex.LOOKS).
                    look = "schwarz",
                    lookAlpha = 45,
                    -- 6.29.10.0: Breitbild, ui/layout.lua (K.WideInset).
                    wideArea = "169",
                    -- 6.29.26.0: Skalierung des Spiels behalten (ui/setup.lua).
                    uiScaleMode = "game" }
        -- Ruhe und Kampf (ui/presence.lua): dort definiert, hier gespeichert.
        for k, v in pairs(WeintCodex.UIPresence.DEFAULTS) do d[k] = v end
        -- Tooltip (ui/tooltip.lua): ebenso.
        for k, v in pairs(WeintCodex.UITooltip.DEFAULTS) do d[k] = v end
        -- Fenster des Spiels (ui/windows.lua): ebenso.
        for k, v in pairs(WeintCodex.UIWindows.DEFAULTS) do d[k] = v end
        return d
    end)(),
    OnSetting = function(key)
        -- Nur die Ansicht dieses Fensters - kein Modul muss neu zeichnen.
        if key == "showAdvanced" then return end
        -- Glanz (6.44.0.0 hier gespeichert) regelt sich selbst (K.Listen).
        if type(key) == "string" and key:sub(1, 5) == "glanz" then return end
        if key == "barStyle" or key == "*" then K.RestyleBars() end
        if key == "shadows" or key == "*" then K.ApplyShadows() end
        if key == "windowScale" then
            if O.frame then O.frame:SetScale((K.Get("general", "windowScale") or 100) / 100) end
            return
        end
        -- Schrift und Balken gelten fuer alle Module.
        for _, k in ipairs(K.order) do
            local m = K.Module(k)
            if k ~= "general" and m.OnSetting and K.IsActive(k) then pcall(m.OnSetting, "*") end
        end
        local np = WeintCodex.UINameplates
        if np and np.RefreshPreview then pcall(np.RefreshPreview) end
    end,
    pages = {
        { key = "allgemein", label = "Allgemein", build = function(B)
            B:Section("Hauptschalter")
            local unlock = { type = "button", label = "Gestaltungsmodus",
                text = function() return K.IsUnlocked() and "Gestaltung beenden" or "Rahmen verschieben" end,
                onClick = function() K.SetUnlocked(not K.IsUnlocked()) end }
            local game = { type = "button", label = "Rahmen des Spiels", text = "Bearbeitungsmodus des Spiels",
                tooltip = WeintCodex.UIEditMode.GAME_TOOLTIP, gameEditMode = true }
            if K.OPT_IN then
                B:Row({ type = "toggle", label = "WeintCodex-Oberfläche verwenden",
                        description = "Plaketten, Rahmen, Leisten, Karte, Chat, Taschen und Fenster von WeintCodex statt der des Spiels. Wirkt nach dem Neuladen.",
                        get = function() return K.UIEnabled() end,
                        set = function(on) K.SetUIEnabled(on) end },
                      { type = "toggle", label = "Symbol an der Minikarte",
                        description = "Links: diese Einstellungen. Rechts: Rahmen verschieben. Nur mit Oberfläche.",
                        get = function() return WeintCodex.UILauncher.IsShown() end,
                        set = function(on) WeintCodex.UILauncher.SetShown(on) end,
                        disabled = function() return not K.UIEnabled() end })
                -- Beide Wege zum Verschieben nebeneinander: die Rahmen von
                -- WeintCodex und die des Spiels.
                B:Row(unlock, game)
                -- 1.0.8.11 (Wunsch: "ein Button, der auflistet, was nicht
                -- aktiviert ist - und dort auch aktivieren"): ui/offlist.lua.
                B:Row({ type = "button", label = "Willkommen", text = "Assistenten zeigen",
                        tooltip = "Der Rundgang vom ersten Mal: Oberfläche ja oder nein, Komfort wählen, übernehmen (/wcui willkommen).",
                        onClick = function() WeintCodex.UIWelcome.Ask() end },
                      -- 6.105.0.0, seit 6.106.0.0 hier oben (Wunsch: "im Nachhinein
                      -- in ein anderes Design wechseln" - unten uebersehen).
                      O.LOOK_CELL)
                -- 6.121.0.0 (Wunsch: "Transparenz individueller einstellen bis
                -- hin zu ausgeblendet"): nur fuer das Design Transparent.
                B:Row({ type = "slider", label = "Deckkraft (Transparent)", key = "lookAlpha", min = 0, max = 100, step = 5,
                        reload = true, format = function(v) return v == 0 and "ausgeblendet" or (v .. " %") end,
                        disabled = function() return not K.UIEnabled() or K.Get("general", "look") ~= "transparent" end,
                        tooltip = "Wie stark Rahmen, Leisten und Tooltips die Welt verdecken – 0 blendet Flächen und Ränder ganz aus. Gilt nach dem Neuladen." },
                      { type = "button", label = "Was ist aus?", text = "Ausgeschaltetes zeigen",
                        tooltip = "Alle Module und Funktionen, die gerade aus sind – mit Knopf zum Einschalten (/wcui aus).",
                        onClick = function() WeintCodex.UIOffList.Show() end })
                B:Note("Eigenes Profil: Die Oberfläche bekommt im Bearbeitungsmodus ein eigenes Layout „WeintCodex“. Dein Layout, deine Chatreiter und deine Spieleinstellungen bleiben – schaltest du aus, ist dein Layout wieder aktiv, und was WeintCodex an Einstellungen geändert hat, steht wie vorher.")
                B:Note("Alles links unter „Komfort“ — Schadensanzeige, Questpfeil, Erinnerungen, Klickzauber, Makro-Helfer, Automark und die kleinen Helfer — hängt nicht an diesem Schalter. Schadensanzeige und Erinnerungen sind mit der Oberfläche von Haus aus an; ohne sie schaltest du sie selbst ein.")
            else
                B:Row(unlock, game)
                B:Note("Die WeintCodex-Oberfläche ist derzeit für alle eingeschaltet. Der Forever-Beta-Client speichert Addon-Einstellungen nicht über ein Neuladen hinweg – eine Wahl „an“ oder „aus“ wäre nach jedem /reload vergessen. Sobald der Client wieder speichert, kommt der Hauptschalter zurück.")
                B:Note("Einzelne Module schaltest du links ab (Schalter oben rechts). Auch das gilt, solange der Client nicht speichert, nur bis zum nächsten Neuladen.")
            end
            B:Section("Schrift und Balken",
                "Gilt für Namensplaketten, Einheitenrahmen und die Hinweise auf dem Bildschirm — nicht für das WeintCodex-Fenster.")
            B:Row({ type = "dropdown", label = "Schrift", key = "font", items = {
                        { value = "cond",     text = "IBM Plex Sans Condensed (WeintCodex)" },
                        { value = "plexsemi", text = "IBM Plex Sans, breit" },
                        { value = "plex",     text = "IBM Plex Sans, breit und leichter" },
                        { value = "barlow",   text = "Barlow Condensed, schmal und kantig" },
                        { value = "roboto",   text = "Roboto Condensed, schmal" },
                        { value = "fira",     text = "Fira Sans Condensed, schmal und weich" },
                        { value = "oswald",   text = "Oswald, hoch und kräftig" },
                        { value = "rajdhani", text = "Rajdhani, technisch" },
                        { value = "exo",      text = "Exo 2, futuristisch" },
                        { value = "inter",    text = "Inter, breit und klar" },
                        { value = "arialn",   text = "Arial Narrow (aus dem Spiel)" },
                        { value = "game",     text = "Schrift des Spiels" } } },
                  { type = "dropdown", label = "Kontur", key = "outline", items = {
                        { value = "none",  text = "Keine (mit Schatten)" },
                        { value = "thin",  text = "Dünn" },
                        { value = "thick", text = "Dick" } } })
            -- 1.0.8.11: "Weiche Schatten" unter Erweitert - Platz fuer
            -- "Was ist aus?" (hoechstens 15 sichtbare Einstellungen je Seite).
            B:Row({ type = "dropdown", label = "Balkentextur – gilt für alle Balken", key = "barStyle", items = K.BarStyleItems },
                  { type = "empty" })
            B:Row({ type = "dropdown", label = "Farbe der Oberfläche", key = "highlight", reload = true, items = {
                        { value = "class",  text = "In der Farbe deiner Klasse" },
                        { value = "accent", text = "WeintCodex-Lila" },
                        { value = "custom", text = "Eigene Farbe" } },
                    tooltip = "Die eine Farbe, die WeintCodex überall trägt: Fenster, Einstellungen, gewählte Reiter, Rahmen, Zielleuchten, Zauber- und Erfahrungsbalken, Überschriften, Texte. Grün, Rot, Gold und Blau bleiben – sie bedeuten etwas (fertig, Fehler, Warnung, Hinweis)." },
                  { type = "color", label = "Eigene Farbe", key = "highlightColor", reload = true,
                    disabled = function() return K.Get("general", "highlight") ~= "custom" end,
                    tooltip = "Gilt mit „Eigene Farbe“ nach dem Neuladen. Sehr dunkle Farben machen Text in dieser Farbe schwer lesbar." })
            B:Section("Bildschirm",
                "Skalierung: ab Werk bleibt die des Spiels. „Fest auf 1“ stellt alles auf jedem Bildschirm ins gleiche Verhältnis, wird auf 1440p und 4K aber deutlich größer. Breitbild: auf 21:9 oder 32:9 rücken Chat, Minikarte, Questliste und Schadensanzeige vom Rand in die Mitte.")
            B:Row({ type = "dropdown", label = "Skalierung", key = "uiScaleMode", items = {
                        { value = "game",  text = "Wie im Spiel (empfohlen)" },
                        { value = "fixed", text = "Fest auf 1 (WeintCodex-Raster)" } },
                    tooltip = "„Wie im Spiel“ gibt eine früher von WeintCodex gesetzte Skalierung sofort zurück. „Fest“ gilt nach /wcui einrichten." },
                  { type = "dropdown", label = "Rahmen am Rand", key = "wideArea", reload = true, items = K.WIDE_AREAS,
                    tooltip = "Gilt nach dem Neuladen für die Rahmen von WeintCodex. Die Rahmen des Spiels (Chat, Minikarte, Questliste) setzt „/wcui einrichten“ neu. Selbst verschobene Rahmen bleiben, wo du sie hingezogen hast." })
            B:Advanced()
            B:Section("Feinheiten")
            B:Row({ type = "toggle", label = "Weiche Schatten", key = "shadows",
                    description = "Rahmen, Leisten und Fenster heben sich mit einem Schatten von der Spielwelt ab." },
                  { type = "empty" })
            B:Section("Testmodus",
                "Zeigt Ziel, Fokus, Gruppe, Zauberbalken und Schadensanzeige mit Beispielwerten – so siehst du alles auf einem Bildschirm, ohne Gruppe und ohne Kampf. Auch mit /wcui test.")
            B:Row({ type = "button", label = "Beispieldaten",
                    text = function() return WeintCodex.UITestMode.IsOn() and "Testmodus beenden" or "Testmodus starten" end,
                    onClick = function() WeintCodex.UITestMode.Toggle() end },
                  { type = "empty" })
            B:Section("Dieses Fenster")
            B:Row({ type = "slider", label = "Größe", key = "windowScale", min = 70, max = 130, step = 5,
                    format = function(v) return string.format("%d %%", v) end },
                  { type = "button", label = "Positionen", text = "Alle Positionen zurücksetzen",
                    onClick = function() K.ResetAllPositions() end })
        end },
        { key = "ruhe", label = "Ruhe und Kampf", build = function(B)
            local off = function() return not K.Get("general", "presence") end
            local function pct(v) return string.format("%d %%", v) end
            B:Section("Die Oberfläche tritt zurück",
                "Ohne Ziel, bei vollem Leben und außerhalb des Kampfes werden Rahmen, Leisten, Chat, Karte und mehr leiser. Ein Ziel, ein Treffer oder die Maus holen sie sofort zurück.")
            B:Row({ type = "toggle", label = "Ruhe außerhalb des Kampfes", key = "presence" },
                  { type = "slider", label = "Nachlauf", key = "presenceDelay", min = 0, max = 15, step = 1, disabled = off,
                    format = function(v) return string.format("%d s", v) end,
                    tooltip = "So lange bleibt nach dem Kampf alles sichtbar." })
            B:Row({ type = "toggle", label = "Leben und Zauber egal", key = "presenceCombatOnly", disabled = off,
                    description = "Auch angeschlagen oder beim Zaubern in Ruhe. Ein Ziel und der Kampf holen alles zurück." },
                  { type = "empty" })
            B:Section("Deckkraft in Ruhe", "0 % = außerhalb des Kampfes weg.")
            B:Row({ type = "slider", label = "Spielerrahmen", key = "fade_player", min = 0, max = 100, step = 5, format = pct, disabled = off },
                  { type = "slider", label = "Begleiter", key = "fade_pet", min = 0, max = 100, step = 5, format = pct, disabled = off })
            B:Row({ type = "slider", label = "Aktionsleiste 1", key = "fade_mainbar", min = 0, max = 100, step = 5, format = pct, disabled = off },
                  { type = "slider", label = "Alle weiteren Leisten", key = "fade_bars", min = 0, max = 100, step = 5, format = pct, disabled = off })
            B:Row({ type = "slider", label = "Mikromenü & Taschen", key = "fade_micro", min = 0, max = 100, step = 5, format = pct, disabled = off },
                  { type = "slider", label = "Schadensanzeige", key = "fade_damage", min = 0, max = 100, step = 5, format = pct, disabled = off })
            B:Row({ type = "slider", label = "Chat", key = "fade_chat", min = 0, max = 100, step = 5, format = pct, disabled = off },
                  { type = "slider", label = "Minikarte", key = "fade_minimap", min = 0, max = 100, step = 5, format = pct, disabled = off })
            B:Row({ type = "slider", label = "Questliste", key = "fade_quests", min = 0, max = 100, step = 5, format = pct, disabled = off },
                  { type = "slider", label = "Buffs & Debuffs", key = "fade_buffs", min = 0, max = 100, step = 5, format = pct, disabled = off })
            B:Note("Ausgeblendete Leisten bleiben benutzbar: Tastenkürzel wirken immer, und die Maus zeigt sie wieder.")
            B:Advanced()
            B:Section("Leisten einzeln", "„Wie alle“ folgt dem Regler „Alle weiteren Leisten“.")
            local items = { { value = "all", text = "Wie alle" } }
            for _, n in ipairs({ 100, 75, 50, 25, 0 }) do items[#items + 1] = { value = tostring(n), text = n .. " %" } end
            local bars = WeintCodex.UIPresence.BARS
            for i = 1, #bars, 2 do
                local a, b = bars[i], bars[i + 1]
                B:Row({ type = "dropdown", label = a.label, key = "fade_bar_" .. a.name, items = items, disabled = off },
                      b and { type = "dropdown", label = b.label, key = "fade_bar_" .. b.name, items = items, disabled = off } or { type = "empty" })
            end
        end },
        -- 6.11.0.4: Profile je Charakter (ui/profiles.lua).
        { key = "profile", label = "Profile", build = function(B) WeintCodex.UIProfiles.BuildPage(B) end },
        { key = "tooltip", label = "Tooltip & Fenster", build = function(B)
            local off = function() return not K.Get("general", "tooltipStyle") end
            B:Section("Tooltip", "Die Hinweisfenster des Spiels als Kachel statt mit dem Blizzard-Rahmen.")
            B:Row({ type = "toggle", label = "Tooltip im WeintCodex-Stil", key = "tooltipStyle", reload = true },
                  { type = "toggle", label = "Lebensbalken flach", key = "tooltipHealth", reload = true, disabled = off })
            B:Row({ type = "toggle", label = "Spielername in Klassenfarbe", key = "tooltipClassName", disabled = off },
                  { type = "toggle", label = "Rand in Klassen- und Qualitätsfarbe", key = "tooltipBorder", disabled = off,
                    description = "Spieler in ihrer Klassenfarbe, Gegenstände ab „selten“ in ihrer Qualität." })
            B:Section("Spieler im Tooltip", "Maus kurz auf einem Spieler in deiner Nähe halten. Das Spiel gibt diese Angaben nur beim Betrachten her: nicht im Kampf, nicht aus der Ferne, nicht für Gegner.")
            B:Row({ type = "toggle", label = "Gegenstandsstufe", key = "tipIlvl" },
                  { type = "toggle", label = "Spezialisierung und Talente", key = "tipTalents",
                    description = "Der Baum mit den meisten Punkten samt Rolle, darunter die Verteilung." })
            B:Row({ type = "toggle", label = "Fehlende Verzauberungen", key = "tipEnchants",
                    description = "Nur auf Stufe 60: wie viele Plätze keine tragen." },
                  { type = "empty" })
            B:Section("Fenster", "Charakterfenster (C), Zauberbuch und Talente (P, N), Weltkarte und Questlog (M), Berufe, Gilde & Communitys, Suche nach Gruppe, Gespräche mit NPCs, Quests, Händler, Bücher, Beute, das Würfeln um Beute, Makros, Handel, Auktionshaus, Bank, Post, Kontakte, Lehrer und die Optionen des Spiels als Kachel statt Holz, Metall und Pergament.")
            B:Row({ type = "toggle", label = "Fenster im WeintCodex-Stil", key = "windowSkin", reload = true },
                  { type = "toggle", label = "Stimmung statt Schwarz", key = "windowArt", reload = true,
                    disabled = function() return not K.Get("general", "windowSkin") end,
                    description = "Schein in der Klassenfarbe oben im Fenster, die Landschaften hinter den Talentbäumen gedämpft statt weg, ein weicher Rand um das Modell im Charakterfenster." })
            B:Row({ type = "toggle", label = "Weltkarte im WeintCodex-Stil", key = "mapSkin", reload = true,
                    disabled = function() return not K.Get("general", "windowSkin") end,
                    description = "Rahmen, Pergament und Holz der Karte (M) weg – die Karte selbst bleibt, wie sie ist." },
                  { type = "toggle", label = "Fehlende Verzauberungen zeigen", key = "enchantHint",
                    description = "Im Charakterfenster: ein Punkt an jedem Platz ohne Verzauberung, für jeden Platz, den die Verzauberkunst bedienen kann. Beim Leveln dezent, auf Stufe 60 deutlich." })
            B:Row({ type = "toggle", label = "Stufe und Verzauberung neben den Plätzen", key = "slotInfo",
                    description = "Im Charakterfenster: neben jedem Platz die Gegenstandsstufe in der Farbe der Qualität und darunter die Verzauberung, oben die durchschnittliche Gegenstandsstufe. Aus: die Stufe klein auf dem Symbol." },
                  { type = "empty" })
            B:Note("Was in einem Fenster noch nach Holz aussieht, nennt /wcui fenster – Maus über das Fenster halten und abschicken. Der Bericht kommt in einem Fenster zum Kopieren.")
            -- 6.10.4.0: Verschieben ist immer an - hier steht nur, wie es geht.
            B:Note("Fenster verschieben: mit der linken Maustaste an einer freien Stelle ziehen (Titel, Rand). Der Platz gilt, bis du das Fenster schließt – danach öffnet es wieder an seinem gewohnten Platz. Umschalt + Rechtsklick setzt ein offenes Fenster sofort zurück.")
            -- 6.10.2.0: die Selbstpruefung auch ohne Befehl.
            B:Section("Selbstprüfung", "Fragt den Client, was nur er beantworten kann: Bedrohung offen oder geheim, welche Messarten es gibt, ob das Mikromenü geschützt ist, welche Fenster es gibt. Ändert nichts. Auch mit /wcui prüfen.")
            B:Row({ type = "button", label = "Bericht zum Kopieren", text = "Selbstprüfung",
                    onClick = function()
                        K.ShowReport("Selbstprüfung", WeintCodex.UISelfCheck.Run())
                    end },
                  { type = "empty" })
        end },
    },
})

--------------------------------------------------
-- Zustand eines Moduls in Worten (Seitenleiste)
--------------------------------------------------

function O.ModuleStatus(key)
    local view = O.VIEWS and O.VIEWS[key]
    if view and view.proxy then key = view.proxy end
    local m = K.Module(key)
    if not m then return "", "textDim" end
    if key == "general" then
        if K.ReloadPending() then return "Neu laden nötig", "warning" end
        if not K.OPT_IN then return "an (derzeit immer)", "success" end
        return K.UIEnabled() and "an" or "aus", K.UIEnabled() and "success" or "textDim"
    end
    local wants, active = K.WantsActive(key), K.IsActive(key)
    if (m.group == "ui" or m.reload) and wants ~= active then
        return "nach dem Neuladen " .. (wants and "an" or "aus"), "warning"
    end
    if m.group == "ui" then
        if active then return "an", "success" end
        if not K.UIEnabled() then return "Oberfläche aus", "textFaint" end
        return "aus", "textDim"
    end
    return active and "an" or "aus", active and "success" or "textDim"
end

--------------------------------------------------
-- Der Seitenbauer
--------------------------------------------------
-- Eine Seite beschreibt sich als Folge von Abschnitten und Zeilen; der
-- Bauer setzt sie untereinander und merkt sich jedes Bedienelement, damit
-- es nach einer Aenderung seinen Zustand neu lesen kann (eine Einstellung
-- sperrt eine andere: "Randfarbe" ohne "Rand anzeigen").
--------------------------------------------------

local Builder = {}
Builder.__index = Builder

local function TextHeight(fs, minimum)
    local ok, h = pcall(fs.GetStringHeight, fs)
    if not ok or type(h) ~= "number" or h <= 0 then return minimum end
    return math.max(minimum, math.ceil(h))
end

local function NewBuilder(moduleKey, parent)
    return setmetatable({ mod = moduleKey, parent = parent, y = -4, widgets = {} }, Builder)
end

-- ERWEITERT (6.10.0.0, Selbsteinschaetzung: "rund 340 Schalter - kaum ein
-- Spieler stellt die Farbe fuer 'Tank verliert Aggro' um, aber jeder muss
-- daran vorbeiscrollen"). Was auf einer Seite nach B:Advanced() steht (bis
-- B:EndAdvanced() oder zum Ende der Seite), ist Feineinstellung: von Haus
-- aus zugeklappt, an seiner Stelle ein Knopf, der sagt, wie viele
-- Einstellungen dahinter liegen. Ein Klick blendet sie auf JEDER Seite ein
-- (general.showAdvanced) - wer Feinheiten sucht, sucht sie selten nur
-- einmal. Verloren geht nichts: die Werte gelten weiter, auch zugeklappt.
O.ADV_HIDE = "Erweiterte Einstellungen ausblenden"   -- (bis 6.102: Knopf; fuer alte Pruefungen)
function O.AdvancedText(count)
    if count == 1 then return "Erweitert: 1 Einstellung einblenden" end
    return string.format("Erweitert: %d Einstellungen einblenden", count)
end

-- 6.103.0.0 (Rueckmeldung vieler Spieler: "warum habe ich die Option nicht,
-- die andere vorschlagen?" - fast immer stand sie hinter dem zugeklappten
-- "Erweitert", und der Knopf wurde uebersehen): NICHTS ist mehr
-- versteckt. Was nach B:Advanced() steht, steht unten auf der Seite unter
-- einer ruhigen Ueberschrift "Feineinstellungen" - getrennt vom Wichtigen,
-- aber immer da. general.showAdvanced bleibt gespeichert, schaltet nichts.
O.FINE_TITLE = "Feineinstellungen"
O.FINE_NOTE = "Selten gebraucht – die Grundeinstellungen oben reichen meist."
function Builder:Advanced()
    if self.y < -4 then self.y = self.y - 22 end
    local eb = K.NewText(self.parent)
    eb:SetFont(F.sansSemi, 12, "")
    eb:SetTextColor(unpack(C.textDim))
    eb:SetText(WeintCodex.Upper(O.FINE_TITLE))
    eb:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y)
    local note = K.NewText(self.parent)
    note:SetFont(F.sans, 11, "")
    note:SetTextColor(unpack(C.textFaint))
    note:SetText(O.FINE_NOTE)
    note:SetPoint("LEFT", eb, "RIGHT", 10, 0)
    self.y = self.y - 22
    self.zones = self.zones or {}
    local zone = { title = eb, count = 0, open = true }
    self.zones[#self.zones + 1] = zone
    self.zone = zone
    self.skip = false
end

function Builder:EndAdvanced()
    self.skip, self.zone = false, nil
end

function Builder:FinishAdvanced() end

function Builder:Section(title, note)
    if self.skip then return end
    if self.y < -4 then self.y = self.y - 14 end
    -- 6.45.0.0: ruhige Ueberschrift (Halbfett, hell) statt gesperrter
    -- Versalien in Akzentfarbe - sachlicher, wie eine Anwendung.
    local eb = K.NewText(self.parent)
    eb:SetFont(F.sansSemi, 14, "")
    eb:SetTextColor(unpack(C.textBright))
    eb:SetText(title or "")
    eb:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y)
    self.y = self.y - 20
    if note then
        local fs = K.NewText(self.parent)
        fs:SetFont(F.sans, 11, "")
        fs:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y)
        fs:SetWidth(CONTENT_W)
        fs:SetJustifyH("LEFT")
        fs:SetTextColor(unpack(C.textDim))
        fs:SetText(note)
        self.y = self.y - TextHeight(fs, 14) - 6
    end
    local line = self.parent:CreateTexture(nil, "ARTWORK")
    line:SetHeight(1)
    line:SetWidth(CONTENT_W)
    line:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y - 2)
    line:SetColorTexture(unpack(C.rowLine))
    self.y = self.y - 12
end

-- 6.45.0.0: Hinweise als ruhige Karte mit feiner Kante links, statt
-- losem Fliesstext zwischen den Einstellungen.
function Builder:Note(text)
    if self.skip then return end
    local fs = K.NewText(self.parent)
    fs:SetFont(F.sans, 11, "")
    fs:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 14, self.y - 8)
    fs:SetWidth(CONTENT_W - 28)
    fs:SetJustifyH("LEFT")
    fs:SetTextColor(unpack(C.textMuted))
    fs:SetText(text)
    local h = TextHeight(fs, 14) + 16
    -- 6.48.0.0: eine runde Karte; die Kante links als schmale Pille innen.
    local card = CreateFrame("Frame", nil, self.parent)
    card:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y)
    card:SetSize(CONTENT_W, h)
    card:SetFrameLevel(math.max(0, (self.parent:GetFrameLevel() or 1) - 1))
    local cbg = card:CreateTexture(nil, "BACKGROUND")
    cbg:SetAllPoints(card)
    local s1 = C.surface1
    cbg:SetColorTexture(s1[1], s1[2], s1[3], 1)
    WeintCodex.CutCorners(card, 10, "bgDark")
    local rule = card:CreateTexture(nil, "ARTWORK")
    rule:SetPoint("TOPLEFT", card, "TOPLEFT", 4, -8)
    rule:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 4, 8)
    rule:SetWidth(2)
    local a = C.accent
    rule:SetColorTexture(a[1], a[2], a[3], 0.8)
    self.y = self.y - h - 10
end

-- Eine Zelle nach ihrer Beschreibung bauen. Liefert den Rahmen oder nil.
function O.ReloadText(n)
    if n == 1 then return "1 Änderung wird nach dem Neuladen aktiv" end
    return string.format("%d Änderungen werden nach dem Neuladen aktiv", n or 0)
end
O.RELOAD_TAG = "Neu laden"

function Builder:Cell(spec)
    local mod, parent = self.mod, self.parent
    local key = spec.key
    local t = spec.type

    local get = spec.get or function()
        if t == "color" then return K.GetColor(mod, key) end
        return K.Get(mod, key)
    end
    local rawSet = spec.set or function(...)
        if t == "color" then
            local r, g, b = ...
            K.Set(mod, key, { r = r, g = g, b = b })
        else
            K.Set(mod, key, (...))
        end
    end
    local set = function(...)
        -- Neuladen nur, wenn sich wirklich etwas aendert (6.123.1.0).
        local before = spec.reload and t ~= "color" and t ~= "button" and get() or nil
        rawSet(...)
        if spec.reload and (t == "color" or t == "button" or get() ~= before) then K.MarkReload() end
    end
    local disabled = spec.disabled
    -- Etappe 6: mit Marke "Neu laden" braucht die Erlaeuterung den Satz nicht.
    if spec.reload and type(spec.description) == "string" then
        local d = spec.description:gsub("%s*Wirkt nach dem Neuladen%.", ""):gsub("%s*Gilt nach dem Neuladen%.", "")
        spec = setmetatable({ description = d ~= "" and d or false }, { __index = spec })
    end

    local w
    if t == "toggle" then
        w = WeintCodex.CreateToggle(parent, {
            label = spec.label, description = spec.description, width = CELL_W,
            get = get, set = set, disabled = disabled, disabledHint = spec.disabledHint,
        })
    elseif t == "slider" then
        w = WeintCodex.CreateSlider(parent, {
            label = spec.label, min = spec.min, max = spec.max, step = spec.step,
            get = get, set = set, format = spec.format,
        })
        w:SetWidth(CELL_W)
        -- Der Regler aus core/ui.lua kennt keinen gesperrten Zustand.
        -- Statt ihn fuer eine Stelle umzubauen: gedimmt und taub.
        local sync = w.Sync
        w.Sync = function()
            sync()
            local off = disabled and disabled() and true or false
            w:SetAlpha(off and 0.35 or 1)
            if w._slider and w._slider.EnableMouse then w._slider:EnableMouse(not off) end
        end
        w.Sync()
    elseif t == "dropdown" then
        w = WeintCodex.CreateDropdown(parent, {
            label = spec.label, items = spec.items, width = CELL_W,
            get = get, set = set, disabled = disabled, disabledHint = spec.disabledHint,
            tooltip = spec.tooltip,
        })
    elseif t == "color" then
        w = WeintCodex.CreateColorSwatch(parent, {
            label = spec.label, width = CELL_W, get = get, set = set,
            disabled = disabled, tooltip = spec.tooltip,
        })
    elseif t == "button" then
        -- Ueberschrift wie bei Regler und Liste, der Knopf darunter: so
        -- steht er in derselben Linie wie seine Nachbarzelle.
        w = CreateFrame("Frame", nil, parent)
        w:SetSize(CELL_W, 52)
        local lbl = K.NewText(w)
        lbl:SetFont(F.sans, 13, "")
        lbl:SetPoint("TOPLEFT", w, "TOPLEFT", 0, -2)
        lbl:SetTextColor(unpack(C.textMuted))
        lbl:SetText(spec.label or "")
        local function label()
            return type(spec.text) == "function" and spec.text() or spec.text or spec.label
        end
        local b = WeintCodex.CreateButton(w, {
            text = label(), kind = spec.kind or "secondary", height = 26, size = 11,
            backdrop = "bgDark", tooltip = spec.tooltip,
            onClick = function() if spec.onClick then spec.onClick() end ; w.Sync() end,
        })
        b:SetPoint("BOTTOMLEFT", w, "BOTTOMLEFT", 0, 2)
        -- Hinueber in den Bearbeitungsmodus des Spiels (ui/editmode.lua).
        if spec.gameEditMode then
            WeintCodex.UIEditMode.AttachGame(b)
            w._gameEditMode = b
        end
        w.Sync = function() b:SetText(label()) end
    elseif t == "input" then
        -- Ein Eingabefeld (Erinnerungen: Zauber mit Namen oder ID).
        -- Uebernommen wird bei jeder Eingabe - kein Enter noetig.
        w = CreateFrame("Frame", nil, parent)
        w:SetSize(CELL_W, 52)
        local lbl = K.NewText(w)
        lbl:SetFont(F.sans, 13, "")
        lbl:SetPoint("TOPLEFT", w, "TOPLEFT", 0, -2)
        lbl:SetTextColor(unpack(C.textMuted))
        lbl:SetText(spec.label or "")
        local eb = CreateFrame("EditBox", nil, w)
        eb:SetSize(CELL_W, 26)
        eb:SetPoint("BOTTOMLEFT", w, "BOTTOMLEFT", 0, 2)
        eb:SetAutoFocus(false)
        if eb.SetTextInsets then eb:SetTextInsets(8, 8, 0, 0) end
        K.SetFont(eb, 12)
        -- 6.48.0.0: runde Felder wie Knoepfe und Listen - Flaeche statt Strich.
        local bg = eb:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(eb)
        bg:SetColorTexture(unpack(C.surface3))
        WeintCodex.CutCorners(eb, 8, "bgDark")
        eb:SetScript("OnTextChanged", function(self, user)
            K.MatchFont(self, 12, self:GetText())
            if user then rawSet(self:GetText()) end
        end)
        eb:SetScript("OnEnterPressed", function(self) set(self:GetText()) self:ClearFocus() end)
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        w._edit = eb
        w.Sync = function()
            if not (eb.HasFocus and eb:HasFocus()) then eb:SetText(get() or "") end
            local off = disabled and disabled() and true or false
            w:SetAlpha(off and 0.35 or 1)
            eb:EnableMouse(not off)
        end
        w.Sync()
    elseif t == "custom" then
        -- Frei gebaut (Erinnerungen: die Liste der Regeln). spec.create
        -- liefert einen Rahmen mit Sync; die Hoehe steht fest, damit die
        -- Seite nicht springt.
        w = spec.create(parent, CONTENT_W)
        if w then
            w:SetSize(CONTENT_W, spec.height or 100)
            if w.Sync then w.Sync() end
        end
    end
    if w then
        self.widgets[#self.widgets + 1] = w
        w._wcLabel = spec.label
        -- Etappe 6: "Neu laden" als Marke statt als Satz in der Erlaeuterung.
        if spec.reload and t ~= "custom" then
            local tag = K.NewText(w)
            tag:SetFont(F.sansSemi, 9, "")
            tag:SetTextColor(unpack(C.warningBright))
            tag:SetText(WeintCodex.Upper(O.RELOAD_TAG))
            tag:SetPoint("TOPRIGHT", w, "TOPRIGHT", 0, -2)
            w._reloadTag = tag
        end
    end
    return w
end

-- 1.0.10.11 (Meldung: "Der Schalter ist nicht da"): zwei Zellen je Zeile;
-- was darueber hinaus uebergeben wird, kommt in die naechste Zeile, statt
-- still verloren zu gehen (so fehlten "Eigene Lage" und "Weltkarte
-- verschiebbar" auf der Seite "Karte").
function Builder:Row(a, b, ...)
    if select("#", ...) > 0 then
        self:Row(a, b)
        return self:Row(...)
    end
    if self.skip then
        local z = self.zone
        if a and a.type ~= "empty" then z.count = z.count + 1 end
        if b and b.type ~= "empty" then z.count = z.count + 1 end
        return
    end
    local wa = a and a.type ~= "empty" and self:Cell(a)
    local wb = b and b.type ~= "empty" and self:Cell(b)
    local h = 0
    if wa then
        wa:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y)
        h = math.max(h, wa:GetHeight() or 0)
    end
    if wb then
        wb:SetPoint("TOPLEFT", self.parent, "TOPLEFT", CELL_W + GAP, self.y)
        h = math.max(h, wb:GetHeight() or 0)
    end
    if wa then wa._wcY = self.y end   -- Etappe 6: die Suche springt zur Zeile
    if wb then wb._wcY = self.y end
    self.y = self.y - h - 10
end

-- Was das Spiel stellt, stellt sein Bearbeitungsmodus: der Satz dazu und
-- ein Knopf hinueber (ui/editmode.lua, Bruecke). Schliesst man ihn, ist
-- man wieder auf dieser Seite.
O.GAME_EDIT_TEXT = "Bearbeitungsmodus des Spiels öffnen"
function Builder:GameEditMode(note)
    if self.skip then return end
    if note then self:Note(note) end
    local E = WeintCodex.UIEditMode
    local b = WeintCodex.CreateButton(self.parent, {
        text = O.GAME_EDIT_TEXT, kind = "secondary", height = 26, size = 11,
        backdrop = "bgDark", tooltip = E.GAME_TOOLTIP,
    })
    b:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y)
    E.AttachGame(b)
    b._gameEditMode = b         -- wie bei der Zelle: so findet ihn der Prueflauf
    self.widgets[#self.widgets + 1] = b
    self.y = self.y - 26 - 14
    return b
end

function Builder:GameSettings(...) return O.BuilderGameSettings(self, ...) end

O.NewBuilder = NewBuilder   -- fuer den Prueflauf

--------------------------------------------------
-- Fenster
--------------------------------------------------

local frame, sidebar, head, tabsHost, previewHost, scroller, inner, footer
local sideRows = {}
local catRows = {}
local current = { module = "start", page = 1 }
local built = {}       -- [modul] = { tabs = , preview = , pages = { [i] = { frame, height, widgets } } }
O.built = built        -- fuer den Prueflauf

local function Label(parent, font, size, tone)
    local fs = K.NewText(parent)
    fs:SetFont(font, size, "")
    fs:SetTextColor(unpack(C[tone] or C.textNormal))
    fs:SetJustifyH("LEFT")
    return fs
end

local Layout     -- unten; ShowPage braucht sie fuer die Vorschau je Seite
local headToggle, headEyebrow, headTitle, headDesc, headProfile
local unlockBtn, resetBtn, reloadBtn, reloadNote, laterBtn

local function SyncChrome()
    if not frame then return end
    for key, row in pairs(sideRows) do
        local text, tone = O.ModuleStatus(key)
        local say = tone == "warning"
        row.status:SetText(say and text or "")
        row.status:SetTextColor(unpack(C[tone] or C.textDim))
        row.label:ClearAllPoints()
        row.label:SetPoint(say and "TOPLEFT" or "LEFT", row, say and "TOPLEFT" or "LEFT", 14, say and -5 or 0)
        local dc = C[tone] or C.textDim
        if tone ~= "success" and tone ~= "warning" then dc = C.textGhost end
        row.dot:SetVertexColor(dc[1], dc[2], dc[3], 1)
        row.dot:SetShown(text ~= "")
        row.status._full = text
        local active = (key == current.module)
        row.bg:SetColorTexture(unpack(active and C.surface3 or C.bgPanel))
        row.strip:SetShown(active)
        row.label:SetTextColor(unpack(active and C.textBright or C.textMuted))
    end
    for key, row in pairs(catRows) do
        local active = (key == current.module) or (key == current.cat)
        row.bg:SetColorTexture(unpack((key == current.module) and C.surface3 or C.bgPanel))
        row.strip:SetShown(key == current.module)
        row.label:SetTextColor(unpack(active and C.textBright or C.textMuted))
    end
    if headToggle then headToggle:Sync() end
    unlockBtn:SetText(K.IsUnlocked() and "Gestaltung beenden" or "Gestaltungsmodus")
    if K.ReloadPending() and not K.ReloadLater() then
        reloadNote:SetText(O.ReloadText(K.ReloadCount()))
        reloadBtn:Show()
        reloadNote:Show()
        laterBtn:Show()
    else
        reloadBtn:Hide()
        reloadNote:Hide()
        laterBtn:Hide()
    end
    local b = built[current.module]
    local page = b and b.pages[current.page]
    if page then for _, w in ipairs(page.widgets) do if w.Sync then w:Sync() end end end
end
O.SyncChrome = SyncChrome

local function ShowPage()
    -- Eine Seite ersetzt die Treffer der Suche (Klick links waehrend der Suche).
    if O.HideSearch then O.HideSearch() end
    local key = current.module
    local m = Mod(key)
    local b = built[key]

    for k, other in pairs(built) do
        if other.tabs then other.tabs:SetShown(k == key and #Mod(k).pages > 1) end
        if other.preview then other.preview:SetShown(k == key) end
        if other.pagePrev then
            for i, h in pairs(other.pagePrev) do if h then h:SetShown(k == key and i == current.page) end end
        end
        for i, p in pairs(other.pages) do
            p.frame:SetShown(k == key and i == current.page)
        end
    end

    local page = b.pages[current.page]
    if not page then
        local def = m.pages[current.page]
        local host = CreateFrame("Frame", nil, inner)
        host:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, 0)
        host:SetSize(CONTENT_W, 10)
        -- `store`: eine Seite, deren Einstellungen bei einem anderen Modul
        -- liegen (Klickzauber und Makros im Komfort, 6.9.0.0).
        local B = NewBuilder((def and def.store) or m.proxy or key, host)
        if def and def.build then
            local ok, err = pcall(def.build, B)
            if not ok then K.Report(key, err) end
        end
        B:FinishAdvanced()
        page = { frame = host, height = -B.y + 20, widgets = B.widgets, zones = B.zones }
        host:SetHeight(page.height)
        b.pages[current.page] = page
    end
    page.frame:Show()
    -- Vorschau je Seite (1.0.9.0, Abklingzeitmanager: "alles oben einsehbar,
    -- wie es gerade aussieht"): steht fest ueber dem Bildlauf wie die
    -- Vorschau eines Moduls, aber nur auf ihrer Seite. def.preview(host,
    -- Breite) liefert Rahmen und Hoehe; spaeter O.SetPreviewHeight.
    local def = m.pages[current.page]
    b.pagePrev = b.pagePrev or {}
    if not b.preview and def and def.preview and b.pagePrev[current.page] == nil then
        local host = CreateFrame("Frame", nil, frame)
        host:SetSize(CONTENT_W, 100)
        local ok, pv, ph = pcall(def.preview, host, CONTENT_W)
        if ok and pv then
            pv:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
            host.previewHeight = ph or 100
            host:SetHeight(host.previewHeight)
            b.pagePrev[current.page] = host
        else
            if not ok then K.Report(key, pv) end
            host:Hide()
            b.pagePrev[current.page] = false
        end
    end
    if b.pagePrev[current.page] then b.pagePrev[current.page]:Show() end
    Layout()
    -- 6.26.9.3: jede Seite blendet weich ein, wie der Codex beim Wechsel.
    if frame and frame:IsShown() and not (WeintCodex.fades and WeintCodex.fades[frame]) then
        WeintCodex.FadeIn(page.frame)
    end
    inner:SetHeight(page.height)
    scroller:SetVerticalScroll(0)
    local bar = scroller.WCScrollBar
    if bar then
        if page.height > (scroller:GetHeight() or 0) then bar:Show() else bar:Hide() end
    end
    SyncChrome()
end

-- Die aktuelle Seite neu bauen, an derselben Stelle (6.98.1.0): Seiten
-- werden gemerkt - eine Liste, deren Hoehe oder Spalten sich aendern
-- (eigene Reihen des Abklingzeitmanagers), braucht einen frischen Bau.
function O.Rebuild()
    local b = current.module and built[current.module]
    if not b then return false end
    local scroll = scroller and scroller:GetVerticalScroll()
    for _, p in pairs(b.pages) do p.frame:Hide() end
    wipe(b.pages)
    ShowPage()
    if type(scroll) == "number" and scroller then
        local maxScroll = math.max(0, (inner:GetHeight() or 0) - (scroller:GetHeight() or 0))
        scroller:SetVerticalScroll(math.min(scroll, maxScroll))
    end
    return true
end

-- Erweitert ein- oder ausblenden: alle gebauten Seiten verwerfen, die
-- aktuelle neu bauen - an derselben Stelle.
function O.SetAdvanced(on)
    K.Set("general", "showAdvanced", on and true or false)
    for _, b in pairs(built) do
        for _, p in pairs(b.pages) do p.frame:Hide() end
        wipe(b.pages)
    end
    if current.module and built[current.module] then
        local scroll = scroller and scroller:GetVerticalScroll()
        ShowPage()
        if type(scroll) == "number" and scroller then
            local maxScroll = math.max(0, (inner:GetHeight() or 0) - (scroller:GetHeight() or 0))
            scroller:SetVerticalScroll(math.min(scroll, maxScroll))
        end
    end
end

Layout = function()
    -- Hoehe des Bildlaufbereichs: was unter Kopf, Reitern und Vorschau
    -- uebrig bleibt.
    local key = current.module
    local b = built[key]
    local top = HEAD_H
    if b.tabs and #Mod(key).pages > 1 then
        local th = b.tabs:GetHeight() or TABS_H
        tabsHost:SetHeight(th)
        top = top + th + 10
    end
    O.tabsBottom = top   -- fuer den Prueflauf: hier beginnt, was unter der Leiste steht
    local pv, ph = b.preview, b.previewHeight
    if not pv and b.pagePrev and b.pagePrev[current.page] then
        pv = b.pagePrev[current.page]
        ph = pv.previewHeight
    end
    if pv then
        pv:ClearAllPoints()
        pv:SetPoint("TOPLEFT", frame, "TOPLEFT", SIDE_W + PAD, -top)
        top = top + (ph or 0) + 12
    end
    scroller:ClearAllPoints()
    scroller:SetPoint("TOPLEFT", frame, "TOPLEFT", SIDE_W + PAD, -top)
    scroller:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, FOOT_H + 8)
end

-- Neue Hoehe einer Vorschau je Seite (die Buehne des Abklingzeitmanagers
-- waechst mit ihren Reihen): der Bildlauf darunter rueckt nach.
function O.SetPreviewHeight(host, h)
    if not (host and type(h) == "number") then return end
    if host.previewHeight == h then return end
    host.previewHeight = h
    host:SetHeight(h)
    if frame and host:IsShown() then Layout() end
end

-- Platz fuer eine Vorschau je Seite: so viel, dass unter ihr noch
-- O.PREVIEW_KEEP Bildpunkte Einstellungen stehen.
O.PREVIEW_KEEP = 220
function O.PreviewRoom()
    local fh = frame and frame:GetHeight() or H
    fh = (type(fh) == "number" and fh > 0) and fh or H
    return math.max(140, math.floor(fh - HEAD_H - TABS_H - 10 - FOOT_H - 8 - 12 - O.PREVIEW_KEEP))
end

-- Seiten nach Thema (6.26.7.0, Beta-Test: "Komfort logischer, themen-
-- bezogener"): ein Modul mit `pageOrder` ({ [Seitenschluessel] = Rang })
-- ordnet seine Seiten danach - sie kommen aus vielen Dateien in der
-- Reihenfolge des .toc. Einmal je Seitenzahl, vor dem ersten Aufbau.
function O.SortPages(m)
    if not (m and m.pageOrder and m.pages) or m._sortedFor == #m.pages then return end
    local rank, pos = m.pageOrder, {}
    for i, p in ipairs(m.pages) do pos[p] = i end
    table.sort(m.pages, function(a, b)
        local ra, rb = rank[a.key] or 999, rank[b.key] or 999
        if ra ~= rb then return ra < rb end
        return pos[a] < pos[b]
    end)
    m._sortedFor = #m.pages
end

-- ANSICHTEN (6.103.0.0): ein Modul mit `themes` (Komfort, ui/comfort.lua)
-- zeigt sich in der Seitenleiste als mehrere Eintraege nach Thema - jeder
-- mit seinen Seiten, gespeichert wird weiter beim Modul selbst (`proxy`).
-- Wer das Modul mit Seitennummer oeffnet (O.Show("comfort", i)), landet
-- im passenden Thema (O.Locate). Neu gebaut, wenn das Modul Seiten dazu
-- bekommt oder verliert.
O.VIEWS = {}
local viewsOf = {}     -- [Modul] = { Ansichten in Reihenfolge }
-- Design 12/2026 (Etappe 6): die Ansichten kommen aus der Zuordnung je
-- Seite (O.PLACE), nicht mehr aus den Themen des Komforts. Wie bisher:
-- gespeichert wird beim Modul (`proxy`), O.Locate findet zu Modul +
-- Seitennummer die Ansicht.
function O.Views(key)
    local m = K.Module(key)
    local place = O.PLACE[key]
    if not (m and type(place) == "table") then return nil end
    O.SortPages(m)
    local v = viewsOf[key]
    if v and v._for == #m.pages then return v end
    v = { _for = #m.pages }
    local byKey = {}
    for _, p in ipairs(m.pages) do
        local where = place[p.key] or place._ or "cat_karte"
        local vk = key .. "@" .. where
        local view = byKey[vk]
        if not view then
            view = O.VIEWS[vk] or {}
            local t = O.VIEW_TITLES[vk]
            view.key = vk
            view.title = t and t[1] or m.title
            view.description = t and t[2] or m.description
            view.group, view.order, view.proxy = m.group, (m.order or 100) + (#v + 1) / 100, key
            view.cat = where:match("^[^.]+")
            view.pages = {}
            v[#v + 1] = view
            byKey[vk] = view
            O.VIEWS[vk] = view
            if built and built[vk] then
                for _, bp in pairs(built[vk].pages) do bp.frame:Hide() end
                if built[vk].tabs then built[vk].tabs:Hide() end
                built[vk] = nil
            end
        end
        view.pages[#view.pages + 1] = p
    end
    viewsOf[key] = v
    return v
end

-- Eigene Ansichten ohne Modul (Etappe 6): Schnellstart und die
-- Einstellungen des Codex (modules/settings.lua zeichnet sie hier).
local function CodexPage(viewKey)
    return function(B)
        local S = WeintCodex.Settings
        if not (S and S.RenderInto) then return end
        if B.out then
            -- Mitschreiben fuer die Suche.
            S.Record(viewKey, function(label, description) B:Add(label, description) end, B.parent)
            return
        end
        local h = S.RenderInto(viewKey, B.parent, B.y)
        B.y = B.y - h
    end
end
O.EXTRA = {
    { key = "codex_fenster", cat = "cat_codex", title = "Fenster & Ansicht",
      description = "Wie sich das Codex-Fenster verhält, bevor es irgendetwas anzeigt.",
      pages = { { key = "fenster", label = "Fenster & Ansicht", build = CodexPage("fenster") } } },
    { key = "codex_zugriff", cat = "cat_companion", title = "Zugriff & Daten",
      description = "Zugriffsprofil und Zustand der Companion-Brücke.",
      pages = { { key = "zugriff", label = "Zugriff & Daten", build = CodexPage("zugriff") } } },
    { key = "codex_diagnose", cat = "cat_diagnose", title = "Codex-Diagnose",
      description = "Ausgaben für Fehlermeldungen, und was das Addon über Forever weiß.",
      pages = { { key = "diagnose", label = "Diagnose", build = CodexPage("diagnose") } } },
}
for _, v in ipairs(O.EXTRA) do v.noToggle = true O.VIEWS[v.key] = v end
O.VIEWS.start = { key = "start", title = "Schnellstart", noToggle = true,
    description = "Wie viel WeintCodex tun soll, was du zuletzt oft geändert hast und was gerade aus ist.",
    pages = { { key = "start", label = "Schnellstart", build = function(B) return O.BuildStart(B) end } } }

--------------------------------------------------
-- SCHNELLSTART (Etappe 6)
--------------------------------------------------
-- Drei Stufen, die nur Schalter setzen, die es schon gibt: den
-- Hauptschalter (K.SetUIEnabled) und "an" der Module. Keine Einstellung
-- eines Moduls wird dabei veraendert - wer zurueckschaltet, hat alles wie
-- vorher. Was genau eine Stufe tut, steht an ihrem Knopf.
O.QOL_MODULES = { "questarrow", "damagemeter", "reminders", "comfort" }
O.LEVELS = {
    { key = "codex", label = "Nur der Codex", short = "Spieloberfläche bleibt, wie sie ist",
      tooltip = "Oberfläche aus, Questpfeil, Schadensanzeige, Erinnerungen und Komfort aus. Es bleibt das Codex-Fenster. Deine Einstellungen bleiben gespeichert.",
      preview = "look_none" },
    { key = "balanced", label = "Ausgewogen", short = "Questpfeil, Schaden, Erinnerungen, Komfort",
      tooltip = "Oberfläche aus – das Spiel zeigt seine Rahmen –, Questpfeil, Schadensanzeige, Erinnerungen und Komfort an.",
      preview = "balanced" },
    { key = "all", label = "Alles", short = "Jedes Modul im WeintCodex-Stil",
      tooltip = "Oberfläche an mit allen Modulen, dazu Questpfeil, Schadensanzeige, Erinnerungen und Komfort. Dein Layout bleibt gemerkt.",
      preview = "overview" },
}
-- 1.1.0.3 (Spieler: "eine Art Vorschaubild"): beim Zeigen auf eine Karte
-- ein Bild aus dem Willkommens-Assistenten (media/welcome, 512x256), EIN
-- Rahmen fuer alle Karten, erst beim ersten Zeigen gebaut.
local previewFrame
function O.LevelPreview(owner, l)
    local file = l and l.preview and "Interface\\AddOns\\WeintCodex\\media\\welcome\\" .. l.preview
    if not (owner and file) then return nil end
    if not previewFrame then
        previewFrame = CreateFrame("Frame", nil, _G.UIParent)
        previewFrame:SetSize(324, 164)
        previewFrame:SetFrameStrata("TOOLTIP")
        previewFrame.bg = previewFrame:CreateTexture(nil, "BACKGROUND")
        previewFrame.bg:SetAllPoints(previewFrame)
        previewFrame.bg:SetColorTexture(unpack(C.border))
        previewFrame.img = previewFrame:CreateTexture(nil, "ARTWORK")
        previewFrame.img:SetPoint("TOPLEFT", previewFrame, "TOPLEFT", 2, -2)
        previewFrame.img:SetPoint("BOTTOMRIGHT", previewFrame, "BOTTOMRIGHT", -2, 2)
    end
    previewFrame.img:SetTexture(file)
    previewFrame:ClearAllPoints()
    previewFrame:SetPoint("BOTTOM", owner, "TOP", 0, 8)
    previewFrame:Show()
    previewFrame.file = file
    return previewFrame
end
function O.HideLevelPreview() if previewFrame then previewFrame:Hide() end end

local function AllOn(list) for _, k in ipairs(list) do if not K.ModuleEnabled(k) then return false end end return true end
local function AllOff(list) for _, k in ipairs(list) do if K.ModuleEnabled(k) then return false end end return true end
local function UIModules()
    local out = {}
    for _, key in ipairs(K.order) do if K.Module(key).group == "ui" then out[#out + 1] = key end end
    return out
end
-- Die Stufe, die gerade gilt - nil, wenn es eine eigene Auswahl ist.
function O.Level()
    local ui = K.UIEnabled()
    if not ui and AllOff(O.QOL_MODULES) then return "codex" end
    if not ui and AllOn(O.QOL_MODULES) then return "balanced" end
    if ui and AllOn(O.QOL_MODULES) and AllOn(UIModules()) then return "all" end
    return nil
end
function O.SetLevel(level)
    if not K.OPT_IN then return false end
    if level == "codex" then
        K.SetUIEnabled(false)
        for _, k in ipairs(O.QOL_MODULES) do K.SetModuleEnabled(k, false) end
    elseif level == "balanced" then
        K.SetUIEnabled(false)
        for _, k in ipairs(O.QOL_MODULES) do K.SetModuleEnabled(k, true) end
    elseif level == "all" then
        K.SetUIEnabled(true)
        for _, k in ipairs(UIModules()) do K.SetModuleEnabled(k, true) end
        for _, k in ipairs(O.QOL_MODULES) do K.SetModuleEnabled(k, true) end
    else
        return false
    end
    return true
end

-- Am haeufigsten geaendert: gezaehlt je Modul und Schluessel, gespeichert
-- in SavedData.optChanges (neu in 1.0.19.0, nur Zaehler).
function O.CountChange(mod, key)
    local sd = WeintCodex.SavedData
    if type(sd) ~= "table" or type(mod) ~= "string" or type(key) ~= "string" or key == "*" then return end
    sd.optChanges = sd.optChanges or {}
    local k = mod .. "/" .. key
    sd.optChanges[k] = (sd.optChanges[k] or 0) + 1
end
K.Listen(function(kind, mod, key)
    if kind == "setting" then O.CountChange(mod, key) end
end)
O.TOP_MAX = 6
function O.TopChanged()
    local sd = WeintCodex.SavedData
    local list = {}
    if type(sd) ~= "table" or type(sd.optChanges) ~= "table" then return list end
    for k, n in pairs(sd.optChanges) do list[#list + 1] = { key = k, n = n } end
    table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.key < b.key end)
    local out = {}
    for _, c in ipairs(list) do
        local mod, key = c.key:match("^([^/]+)/(.+)$")
        local hit
        if key == "enabled" and K.Module(mod) then
            hit = { module = mod, page = 1, label = (K.Module(mod).title or mod) .. " an/aus" }
        else
            for _, e in ipairs(O.SearchIndex()) do
                if e.store == mod and type(e.spec) == "table" and e.spec.key == key then hit = e break end
            end
        end
        if hit then out[#out + 1] = hit end
        if #out >= O.TOP_MAX then break end
    end
    return out
end

-- 1.0.28.0: Wer eine eigene Auswahl hat (keine Stufe gilt), wird vor dem
-- Wechsel gefragt - sonst schaltet ein Klick still Module um, die er
-- selbst gesetzt hat. Ohne Dialog des Spiels (Prueflauf) gilt es sofort.
function O.ChooseLevel(level)
    local current = O.Level()
    if current == level then return end
    local function apply()
        O.SetLevel(level)
        if O.SyncChrome then O.SyncChrome() end
        if O.Select and O.Where and O.Where().module == "start" then O.Select("start") end   -- Karten neu
    end
    local PR = WeintCodex.UIProfiles
    if current == nil and PR and PR.Confirm then
        local label = level
        for _, l in ipairs(O.LEVELS) do if l.key == level then label = l.label end end
        PR.Confirm("Du hast eine eigene Auswahl. „" .. label .. "“ schaltet Module an oder aus – die Einstellungen darin bleiben. Wechseln?", apply)
    else
        apply()
    end
end

function O.BuildStart(B)
    if B.out then return end   -- die Suche findet die Seiten selbst
    B:Section("Wie viel WeintCodex tun soll")
    if K.OPT_IN then
        -- 1.0.29.0 (Spieler: "sieht noch nicht gut aus"): drei Karten in
        -- einer Zeile wie im Entwurf statt Knoepfe "Waehlen" untereinander;
        -- die geltende Stufe traegt den Akzent als Rahmen.
        B:Row({ type = "custom", height = 62, create = function(parent, width)
            local holder = CreateFrame("Frame", nil, parent)
            local gap, n = 12, #O.LEVELS
            local cw = math.floor((width - gap * (n - 1)) / n)
            local cards = {}
            for i, l in ipairs(O.LEVELS) do
                local c = CreateFrame("Button", nil, holder)
                c:SetSize(cw, 62)
                c:SetPoint("TOPLEFT", holder, "TOPLEFT", (i - 1) * (cw + gap), 0)
                c.edge = c:CreateTexture(nil, "BACKGROUND")
                c.edge:SetAllPoints(c)
                c.fill = c:CreateTexture(nil, "BORDER")
                c.fill:SetPoint("TOPLEFT", c, "TOPLEFT", 2, -2)
                c.fill:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -2, 2)
                c.fill:SetColorTexture(unpack(C.surface2))
                WeintCodex.CutCorners(c, 8, "bgDark")
                c.title = K.NewText(c)
                c.title:SetFont(F.sansSemi, 13, "")
                c.title:SetPoint("TOPLEFT", c, "TOPLEFT", 14, -14)
                c.title:SetText(l.label)
                c.sub = K.NewText(c)
                c.sub:SetFont(F.sans, 11, "")
                c.sub:SetPoint("TOPLEFT", c.title, "BOTTOMLEFT", 0, -5)
                c.sub:SetWidth(cw - 28)
                c.sub:SetWordWrap(false)
                c.sub:SetTextColor(unpack(C.textMuted))
                c.sub:SetText(l.short or "")
                c:SetScript("OnClick", function() O.ChooseLevel(l.key) end)
                c:SetScript("OnEnter", function(self)
                    if not _G.GameTooltip then O.LevelPreview(self, l) return end
                    _G.GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
                    _G.GameTooltip:SetText(l.label, 1, 1, 1)
                    _G.GameTooltip:AddLine(l.tooltip, 0.8, 0.8, 0.8, true)
                    _G.GameTooltip:Show()
                    O.LevelPreview(self, l)
                end)
                c:SetScript("OnLeave", function()
                    O.HideLevelPreview()
                    if _G.GameTooltip then _G.GameTooltip:Hide() end
                end)
                c:SetScript("OnHide", function() O.HideLevelPreview() end)
                c.key = l.key
                cards[i] = c
            end
            holder.cards = cards
            holder.Sync = function()
                local cur = O.Level()
                for _, c in ipairs(cards) do
                    local on = (c.key == cur)
                    if on then c.edge:SetColorTexture(unpack(C.accent)) else c.edge:SetColorTexture(unpack(C.border)) end
                    c.title:SetTextColor(unpack(on and C.textBright or C.textNormal))
                end
            end
            return holder
        end })
        B:Note("Zeig auf eine Karte für eine Vorschau. Die Stufen schalten nur ganze Module an oder aus – keine Einstellung darin ändert sich. Ist keine Karte hervorgehoben, ist es deine eigene Auswahl – vor einem Wechsel wirst du dann gefragt.")
    else
        B:Note("Die WeintCodex-Oberfläche ist derzeit für alle eingeschaltet. Der Forever-Beta-Client speichert Addon-Einstellungen nicht über ein Neuladen hinweg – eine Wahl „an“ oder „aus“ wäre nach jedem /reload vergessen. Sobald der Client wieder speichert, kommen Hauptschalter und Stufen zurück.")
    end

    B:Section("Von dir oft geändert")
    local top = O.TopChanged()
    if #top == 0 then
        B:Note("Noch nichts – was du selbst oft umstellst, steht hier, mit einem Klick dorthin. Gezählt wird nur auf deinem Rechner.")
    else
        local cells = {}
        for _, e in ipairs(top) do
            local m = Mod((O.Locate(e.module, e.page)))
            cells[#cells + 1] = { type = "button", label = e.label, text = "Öffnen",
                tooltip = m and m.title or nil,
                onClick = function() O.OpenHit(e) end }
        end
        if #cells % 2 == 1 then cells[#cells + 1] = { type = "empty" } end
        B:Row(unpack(cells))
    end

    B:Section("Mehr")
    B:Row({ type = "button", label = "Willkommen", text = "Assistenten zeigen",
            tooltip = "Der Rundgang vom ersten Mal: Aussehen, Helfer, übernehmen (/wcui willkommen).",
            onClick = function() WeintCodex.UIWelcome.Ask() end },
          { type = "button", label = "Was ist aus?", text = "Ausgeschaltetes zeigen",
            tooltip = "Alle Module und Funktionen, die gerade aus sind – mit Knopf zum Einschalten (/wcui aus).",
            onClick = function() WeintCodex.UIOffList.Show() end })
end

-- Die Eintraege einer Rubrik, in Reihenfolge: eigene Ansichten zuerst,
-- dann die Module nach K.order (geteilte als ihre Teile).
function O.Members(cat)
    local out = {}
    for _, v in ipairs(O.EXTRA) do if v.cat == cat then out[#out + 1] = v.key end end
    for _, key in ipairs(K.order) do
        local views = O.Views(key)
        if views then
            for _, v in ipairs(views) do if v.cat == cat then out[#out + 1] = v.key end end
        elseif O.CategoryOf(key) == cat then
            out[#out + 1] = key
        end
    end
    return out
end

-- Modul oder Ansicht.
function Mod(key)
    local view = O.VIEWS[key]
    if view and view.proxy then O.Views(view.proxy) end
    return O.VIEWS[key] or K.Module(key)
end
O.Mod = Mod

-- Modul + Seitennummer -> Ansicht + Seitennummer darin.
function O.Locate(key, pageIndex)
    -- Eine Rubrik: ihr erster Eintrag.
    if O.CAT[key] then
        local first = O.Members(key)[1]
        if first then return O.Locate(first, pageIndex) end
        return "start", 1
    end
    local views = O.Views(key)
    if not views then return key, pageIndex end
    local m = K.Module(key)
    local def = m.pages[pageIndex or 1]
    for _, view in ipairs(views) do
        for i, p in ipairs(view.pages) do
            if p == def then return view.key, i end
        end
    end
    return views[1] and views[1].key or key, 1
end

function O.Select(key, pageIndex)
    key, pageIndex = O.Locate(key, pageIndex)
    local m = Mod(key)
    if not m then return false end
    O.SortPages(m)
    O.Build()
    current.module = key
    current.page = pageIndex or 1

    if not built[key] then
        local b = { pages = {} }
        if #m.pages > 1 then
            local items = {}
            for i, p in ipairs(m.pages) do items[i] = { text = p.label, key = i } end
            b.tabs = WeintCodex.CreateSegmentedControl(tabsHost, {
                items = items, backdrop = "bgDark", maxWidth = CONTENT_W,
                onSelect = function(_, i)
                    current.page = i
                    ShowPage()
                end,
            })
            b.tabs:SetPoint("TOPLEFT", tabsHost, "TOPLEFT", 0, 0)
        end
        if m.preview then
            local host = CreateFrame("Frame", nil, frame)
            host:SetSize(CONTENT_W, 100)
            local bg = host:CreateTexture(nil, "BACKGROUND")
            bg:SetAllPoints(host)
            bg:SetColorTexture(unpack(C.surface1))
            local ok, pv, ph = pcall(m.preview, host)
            if ok and pv then
                pv:SetPoint("TOPLEFT", host, "TOPLEFT", 0, -4)
                pv:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, -4)
                host:SetHeight((ph or 92) + 8)
                b.previewHeight = (ph or 92) + 8
                local tag = WeintCodex.Eyebrow(host, "Vorschau", { size = 9 })
                tag:SetPoint("TOPLEFT", host, "TOPLEFT", 10, -8)
            else
                if not ok then K.Report(key, pv) end
                host:Hide()
                host = nil
            end
            b.preview = host
        end
        built[key] = b
    end
    if built[key].tabs then built[key].tabs:Select(current.page) end

    -- Kopf
    -- Etappe 6: die Rubrik ueber dem Titel (Schnellstart: "Einstellungen").
    local cat = key ~= "start" and O.CAT[O.CategoryOf(key)]
    current.cat = cat and cat.key or nil
    headEyebrow:SetText(WeintCodex.Upper(cat and cat.title or "Einstellungen"))
    headTitle:SetText(m.title or key)
    if headProfile then headProfile.text:SetText("· Profil: " .. tostring(K.ActiveProfile() or "Standard")) end
    headDesc:SetText(m.description or "")

    if headToggle then headToggle:Hide() end
    headToggle = O.HeadToggle(key)
    if headToggle then headToggle:Show() end

    if sidebar then O.LayoutSidebar(current.cat) end
    -- Der Schnellstart liest Zaehler und Stufe beim Bau: jedes Mal frisch.
    if key == "start" then
        for _, p in pairs(built[key].pages) do p.frame:Hide() end
        wipe(built[key].pages)
    end
    Layout()
    ShowPage()
    return true
end

-- Der Schalter oben rechts. Einer je Modul, einmal gebaut.
local headToggles = {}
function O.HeadToggle(key)
    if headToggles[key] ~= nil then return headToggles[key] or nil end
    local m = Mod(key)
    if m and m.proxy == "general" then
        -- Teile von "Allgemein" teilen den Hauptschalter.
        local t = O.HeadToggle("general")
        headToggles[key] = t or false
        return t
    end
    local opts
    if m.noToggle then
        headToggles[key] = false
        return nil
    end
    if m.proxy then
        -- Ein Schalter fuer alle Themen des Moduls - jede Ansicht zeigt ihn.
        local src = m.proxy
        opts = {
            label = (K.Module(src).title or src) .. " an",
            tooltip = "Gilt für alle Seiten von " .. (K.Module(src).title or src) .. " – jede Funktion schaltest du darin einzeln.",
            get = function() return K.ModuleEnabled(src) end,
            set = function(on) K.SetModuleEnabled(src, on) end,
        }
    elseif key == "general" and not K.OPT_IN then
        -- Kein Hauptschalter, solange er nichts schalten kann.
        headToggles[key] = false
        return nil
    elseif key == "general" then
        opts = {
            label = "Oberfläche an",
            get = function() return K.UIEnabled() end,
            set = function(on) K.SetUIEnabled(on) end,
        }
    elseif m.group == "ui" and m.offToggle and not K.UIEnabled() then
        -- Ohne Oberflaeche laeuft das Modul nie; der Schalter sagt dann,
        -- ob das Spiel seine eigenen zeigt (6.29.22.0, Namensplaketten).
        local o = m.offToggle
        opts = {
            label = o.label,
            get = function() return K.Get(key, o.key) ~= o.off end,
            set = function(on) K.Set(key, o.key, on and o.on or o.off) end,
        }
    elseif m.group == "ui" then
        opts = {
            label = "Modul an",
            get = function() return K.ModuleEnabled(key) end,
            set = function(on) K.SetModuleEnabled(key, on) end,
            disabled = function() return not K.UIEnabled() end,
        }
    else
        opts = {
            label = "Modul an",
            get = function() return K.ModuleEnabled(key) end,
            set = function(on) K.SetModuleEnabled(key, on) end,
        }
    end
    opts.width = 170
    local t = WeintCodex.CreateToggle(head, opts)
    t:SetPoint("TOPRIGHT", head, "TOPRIGHT", -44, -2)
    t:Hide()
    headToggles[key] = t
    return t
end

-- Seitenleiste (Etappe 6): Schnellstart, zwoelf Rubriken, die gewaehlte
-- klappt ihre Eintraege eingerueckt darunter auf - dieselbe Antwort auf
-- "wo bin ich" wie die Unterleiste der Schlachtzuege im Codex.
local CAT_ROW_H, CAT_ROW_STEP = 26, 28
local SIDE_TOP = 84

local function SideRow(key, label, indent)
    local row = CreateFrame("Button", nil, sidebar)
    row:SetSize(SIDE_W - 16 - (indent and 12 or 0), indent and SIDE_ROW_H or CAT_ROW_H)
    row.bg = row:CreateTexture(nil, "BACKGROUND")
    row.bg:SetAllPoints(row)
    row.strip = row:CreateTexture(nil, "ARTWORK")
    row.strip:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -7)
    row.strip:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 7)
    row.strip:SetWidth(3)
    row.strip:SetColorTexture(unpack(C.accent))
    -- 6.48.0.0: Auswahl als abgerundete Flaeche.
    WeintCodex.CutCorners(row, 8, "bgPanel", "ARTWORK", 7)
    row.label = Label(row, indent and F.sans or F.sansSemi, indent and 12 or 13, "textMuted")
    row.label:SetPoint("LEFT", row, "LEFT", 14, 0)
    row.label:SetText(label)
    row.dot = row:CreateTexture(nil, "ARTWORK")
    row.dot:SetSize(7, 7)
    row.dot:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    row.dot:SetTexture(K.MEDIA .. "disc")
    row.dot:Hide()
    row.status = Label(row, F.sans, 10, "textDim")
    row.status:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -2)
    row.status:SetWidth(SIDE_W - 72)
    row.status:SetWordWrap(false)
    row:SetScript("OnClick", function() O.Select(key) end)
    -- Der Zustand in Worten, wenn nur der Punkt steht.
    row:SetScript("OnEnter", function(self)
        local t = self.status._full
        if not t or t == "" or not _G.GameTooltip then return end
        _G.GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        _G.GameTooltip:SetText(self.label:GetText() or "", 1, 1, 1)
        _G.GameTooltip:AddLine(t, 0.8, 0.8, 0.8)
        _G.GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    return row
end

-- Die Leiste neu legen: gewaehlte Rubrik offen. Gibt die belegte Hoehe.
function O.LayoutSidebar(openCat)
    if not sidebar then return 0 end
    local y = -SIDE_TOP
    local function place(row, x, h, step)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", sidebar, "TOPLEFT", x, y)
        row:Show()
        y = y - step
    end
    catRows.start = catRows.start or SideRow("start", "Schnellstart")
    place(catRows.start, 8, CAT_ROW_H, CAT_ROW_STEP + 6)
    for _, row in pairs(sideRows) do row:Hide() end
    for _, c in ipairs(O.CATEGORIES) do
        catRows[c.key] = catRows[c.key] or SideRow(c.key, c.title)
        place(catRows[c.key], 8, CAT_ROW_H, CAT_ROW_STEP)
        if c.key == openCat then
            for _, key in ipairs(O.Members(c.key)) do
                local m = Mod(key)
                sideRows[key] = sideRows[key] or SideRow(key, (m and m.title) or key, true)
                place(sideRows[key], 20, SIDE_ROW_H, SIDE_ROW_STEP)
            end
            y = y - 4
        end
    end
    return -y
end

local function BuildSidebar()
    local y = -22
    -- Das Logo der Oberflaeche (6.9.0.2) vor dem Namen.
    local logo = sidebar:CreateTexture(nil, "ARTWORK")
    logo:SetSize(LOGO, LOGO)
    logo:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 14, y + 4)
    logo:SetTexture(K.MEDIA .. "logo_64")
    O.logo = logo
    local brand = Label(sidebar, F.display, 20, "textBright")
    brand:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 14 + LOGO + 8, y)
    brand:SetText("WeintCodex")
    local sub = Label(sidebar, F.sans, 11, "textDim")
    sub:SetText("Einstellungen")
    sub:SetPoint("TOPLEFT", brand, "BOTTOMLEFT", 1, -4)

    -- Die Leiste rollt nie: gerechnet wird die groesste Rubrik offen.
    local worst = 0
    for _, c in ipairs(O.CATEGORIES) do
        worst = math.max(worst, O.LayoutSidebar(c.key))
    end
    O._sidebarUsed = worst
    O.LayoutSidebar(nil)
end

-- Das Suchfeld (weiter unten, "Suche").
local BuildSearch

function O.Build()
    if frame then return frame end

    frame = CreateFrame("Frame", "WeintCodexUIOptions", UIParent)
    frame:SetSize(W, H)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:Hide()
    O.frame = frame
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(frame)
    bg:SetColorTexture(unpack(C.bgDark))
    WeintCodex.DrawBorder(frame, C.border[1], C.border[2], C.border[3], 1, 1)

    -- Groesse aendern (6.93.1.0, Wunsch): Griff unten rechts zieht die
    -- Hoehe (die Breite traegt das Raster der Seiten und bleibt), Strg +
    -- Mausrad ueber dem Fenster skaliert es ganz. Beides gemerkt.
    frame:SetResizable(true)
    if frame.SetResizeBounds then pcall(frame.SetResizeBounds, frame, W, 480, W, 1600)
    elseif frame.SetMinResize then frame:SetMinResize(W, 480) frame:SetMaxResize(W, 1600) end
    local savedH, savedScale = tonumber(K.Get("general", "optHeight")), tonumber(K.Get("general", "optScale"))
    if savedH and savedH >= 480 then frame:SetHeight(savedH) end
    if savedScale and savedScale >= 0.6 and savedScale <= 1.5 then frame:SetScale(savedScale) end
    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
    grip:SetFrameLevel(frame:GetFrameLevel() + 20)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetScript("OnMouseDown", function() frame:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        frame:SetWidth(W)
        K.Set("general", "optHeight", math.floor(frame:GetHeight() + 0.5))
    end)
    grip:SetScript("OnEnter", function(self)
        local tt = _G.GameTooltip
        if not tt then return end
        tt:SetOwner(self, "ANCHOR_TOPLEFT")
        tt:SetText("Ziehen: Höhe ändern")
        tt:AddLine("Strg + Mausrad über der linken Leiste oder dem Kopf: ganzes Fenster größer oder kleiner", 0.7, 0.7, 0.7, true)
        tt:Show()
    end)
    grip:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
    O.grip = grip
    frame:SetScript("OnMouseWheel", function(self, delta)
        if not (_G.IsControlKeyDown and K.Bool(_G.IsControlKeyDown(), false)) then return end
        local sc = math.max(0.6, math.min(1.5, (self:GetScale() or 1) + (delta > 0 and 0.05 or -0.05)))
        self:SetScale(sc)
        K.Set("general", "optScale", sc)
    end)
    frame:EnableMouseWheel(true)

    -- ESC schliesst, wie jedes Fenster des Spiels.
    if type(_G.UISpecialFrames) == "table" then
        table.insert(_G.UISpecialFrames, "WeintCodexUIOptions")
    end

    sidebar = CreateFrame("Frame", nil, frame)
    sidebar:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    sidebar:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    sidebar:SetWidth(SIDE_W)
    local sbg = sidebar:CreateTexture(nil, "BACKGROUND")
    sbg:SetAllPoints(sidebar)
    sbg:SetColorTexture(unpack(C.bgPanel))

    -- Kopf: zugleich der Griff zum Verschieben.
    head = CreateFrame("Frame", nil, frame)
    head:SetPoint("TOPLEFT", frame, "TOPLEFT", SIDE_W, 0)
    head:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    head:SetHeight(HEAD_H)
    head:EnableMouse(true)
    head:RegisterForDrag("LeftButton")
    head:SetScript("OnDragStart", function() frame:StartMoving() end)
    head:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)
    local hbg = head:CreateTexture(nil, "BACKGROUND")
    hbg:SetAllPoints(head)
    WeintCodex.ApplyVerticalGradient(hbg, "washAccent", "washNone")

    headEyebrow = Label(head, F.sansSemi, 10, "textDim")
    headEyebrow:SetPoint("TOPLEFT", head, "TOPLEFT", PAD, -20)
    -- 1.0.28.0: welches Profil gerade gilt, auf jeder Seite; Klick fuehrt
    -- zu den Profilen.
    headProfile = CreateFrame("Button", nil, head)
    headProfile:SetSize(200, 14)
    headProfile:SetPoint("LEFT", headEyebrow, "RIGHT", 12, 0)
    headProfile.text = Label(headProfile, F.sans, 10, "textMuted")
    headProfile.text:SetPoint("LEFT", headProfile, "LEFT", 0, 0)
    headProfile:SetScript("OnClick", function()
        local key = O.Members("cat_profile")[1]
        if key then O.Select(key) end
    end)
    headProfile:SetScript("OnEnter", function(self) self.text:SetTextColor(unpack(C.textBright)) end)
    headProfile:SetScript("OnLeave", function(self) self.text:SetTextColor(unpack(C.textMuted)) end)
    headTitle = Label(head, F.display, 22, "textBright")
    headTitle:SetPoint("TOPLEFT", headEyebrow, "BOTTOMLEFT", 0, -4)
    headDesc = Label(head, F.sans, 12, "textMuted")
    headDesc:SetPoint("TOPLEFT", headTitle, "BOTTOMLEFT", 0, -6)
    headDesc:SetWidth(CONTENT_W - 240)
    headDesc:SetWordWrap(true)

    local close = CreateFrame("Button", nil, head)
    close:SetSize(28, 24)
    close:SetPoint("TOPRIGHT", head, "TOPRIGHT", -8, -8)
    local x = K.NewText(close)
    x:SetFont(F.sans, 14, "")
    x:SetPoint("CENTER", close, "CENTER", 0, 0)
    x:SetTextColor(unpack(C.textMuted))
    x:SetText("\195\151")
    close:SetScript("OnClick", function() WeintCodex.FadeHide(frame) end)
    close:SetScript("OnEnter", function() x:SetTextColor(unpack(C.textBright)) end)
    close:SetScript("OnLeave", function() x:SetTextColor(unpack(C.textMuted)) end)
    BuildSearch(head, close)

    tabsHost = CreateFrame("Frame", nil, frame)
    tabsHost:SetPoint("TOPLEFT", frame, "TOPLEFT", SIDE_W + PAD, -HEAD_H)
    tabsHost:SetSize(CONTENT_W, TABS_H)

    scroller, inner = WeintCodex.CreateScrollArea(frame, SIDE_W + PAD, -(HEAD_H + TABS_H + 10),
        CONTENT_W + SCROLL_W, 300, true)
    inner:SetWidth(CONTENT_W)
    scroller.scrollBarHideable = true

    -- Fussleiste
    footer = CreateFrame("Frame", nil, frame)
    footer:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", SIDE_W, 0)
    footer:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    footer:SetHeight(FOOT_H)
    local fbg = footer:CreateTexture(nil, "BACKGROUND")
    fbg:SetAllPoints(footer)
    fbg:SetColorTexture(unpack(C.surface1))

    unlockBtn = WeintCodex.CreateButton(footer, {
        text = "Gestaltungsmodus", kind = "secondary", height = 30, size = 11, backdrop = "surface1",
        tooltip = "Schließt dieses Fenster und zeigt alle beweglichen Rahmen mit Beispieldaten, Raster und Einrasten. „Fertig“ oben (oder Esc) bringt dich hierher zurück.",
        onClick = function() K.SetUnlocked(not K.IsUnlocked()) SyncChrome() end,
    })
    unlockBtn:SetPoint("LEFT", footer, "LEFT", PAD, 0)

    resetBtn = WeintCodex.CreateButton(footer, {
        text = "Standard", kind = "ghost", height = 30, size = 11, backdrop = "surface1",
        tooltip = "Setzt die Einstellungen dieses Moduls zurück. Ob es an oder aus ist, bleibt.",
        onClick = function()
            K.ResetModule(current.module)
            SyncChrome()
        end,
    })
    resetBtn:SetPoint("LEFT", unlockBtn, "RIGHT", 8, 0)

    -- Neuladen ist auf Forever geschuetzt: der Knopf fuehrt "/reload" als
    -- Makro aus, ausgeloest vom Klick selbst (UIKit.ReloadButton).
    reloadBtn = K.ReloadButton(footer, {
        text = "Jetzt neu laden", height = 30, size = 11, backdrop = "surface1",
    })
    reloadBtn:SetPoint("RIGHT", footer, "RIGHT", -PAD, 0)
    -- Etappe 6: "X Aenderungen werden nach dem Neuladen aktiv · Spaeter ·
    -- Jetzt neu laden". Neu geladen wird nur ueber den Makroknopf
    -- (WeintCodex.AttachReload in K.ReloadButton).
    laterBtn = WeintCodex.CreateButton(footer, {
        text = "Später", kind = "ghost", height = 30, size = 11, backdrop = "surface1",
        tooltip = "Blendet den Hinweis aus. Die Änderungen wirken trotzdem erst nach dem Neuladen.",
        onClick = function() K.ReloadLater(true) SyncChrome() end,
    })
    laterBtn:SetPoint("RIGHT", reloadBtn, "LEFT", -8, 0)
    reloadNote = Label(footer, F.sans, 11, "warningBright")
    reloadNote:SetPoint("RIGHT", laterBtn, "LEFT", -12, 0)
    reloadNote:SetText(O.ReloadText(1))

    BuildSidebar()

    frame:SetScale((K.Get("general", "windowScale") or 100) / 100)
    frame:SetScript("OnShow", SyncChrome)
    -- Weich auf (6.26.9.2): NACH SetScript - SetScript ersetzt einen
    -- vorher eingehaengten Haken; bis 6.26.9.1 ging /wcui deshalb hart auf.
    WeintCodex.SoftWindow(frame)

    K.Listen(function(kind)
        if kind == "setting" or kind == "reload" or kind == "active" or kind == "unlock" then
            if frame:IsShown() then SyncChrome() end
        end
    end)
    return frame
end

-- Die Bedienelemente der offenen Seite (fuer den Prueflauf).
function O.CurrentWidgets()
    local b = built[current.module]
    local page = b and b.pages[current.page]
    return page and page.widgets or {}
end

-- Die Bereiche "Erweitert" der aktuellen Seite ({ button, count, open }).
function O.CurrentZones()
    local b = built[current.module]
    local page = b and b.pages[current.page]
    return page and page.zones or {}
end

-- Stelle einer Seite in einem Modul (nach ihrem Schluessel), sonst 1.
function O.PageIndex(moduleKey, pageKey)
    O.SortPages(K.Module(moduleKey))
    local m = K.Module(moduleKey)
    for i, p in ipairs(m and m.pages or {}) do
        if p.key == pageKey then return i end
    end
    return 1
end

-- OPTIONEN DES SPIELS (6.26.11.0, Beta-Test: "eine Verlinkung bei
-- Aktionsleisten, wenn ich eine Leiste hinzufuegen will - das Menue
-- schliesst sich, die Einstellung von Blizzard (Optionen -> Aktionsleisten)
-- oeffnet sich, beim Schliessen kommt WeintCodexUI wieder"). Welche Leisten
-- es gibt, schaltet nur das Spiel ein; WeintCodex schreibt das nicht.
-- Die Kategorie wird ueber ihren Namen im Client gefunden (ACTIONBARS_LABEL),
-- nie ueber eine geratene Nummer; fehlt sie, gehen die Optionen ohne sie auf.
O.SETTINGS_BACK = nil
function O.GameCategory(names)
    local sp, st = _G.SettingsPanel, _G.Settings
    if type(sp) ~= "table" or type(sp.GetAllCategories) ~= "function" then return nil end
    local ok, cats = pcall(sp.GetAllCategories, sp)
    if not ok or type(cats) ~= "table" then return nil end
    for _, cat in ipairs(cats) do
        local nok, name = pcall(function() return cat:GetName() end)
        name = nok and K.Plain(name)
        for _, want in ipairs(names) do
            if type(want) == "string" and name == want then
                local iok, id = pcall(function() return cat:GetID() end)
                return iok and id or nil
            end
        end
    end
    return nil
end

function O.OpenGameSettings(names)
    if K.InCombat() then
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Im Kampf öffnen sich die Optionen des Spiels nicht.")
        return false
    end
    local st, sp = _G.Settings, _G.SettingsPanel
    if type(st) ~= "table" or type(st.OpenToCategory) ~= "function" or type(sp) ~= "table" then return false end
    O.SETTINGS_BACK = O.Where and O.Where() or { module = current.module, page = current.page }
    -- 6.26.11.1 (Beta-Test: "schliesse ich die Einstellungen, kommt
    -- WeintCodexUI nicht wieder"): kein OnHide-Haken mehr - der feuerte
    -- womoeglich schon beim Oeffnen (das Spiel blendet die Optionen beim
    -- Wechsel der Kategorie einmal aus und wieder ein) und verbrauchte den
    -- Rueckweg. Jetzt ein Waechter: erst offen gesehen, dann zu - zurueck.
    O.settingsSeen, O.settingsWait = false, 0
    O.SettingsWatcher():Show()
    if frame and frame:IsShown() then frame:Hide() end
    local id = O.GameCategory(names)
    local ok = pcall(st.OpenToCategory, id)
    if not ok and id then ok = pcall(st.OpenToCategory) end
    if not ok then
        local back = O.SETTINGS_BACK
        O.SETTINGS_BACK = nil
        if back then O.Show(back.module, back.page) end
    end
    return ok
end

-- Ohne Luecke: ein nil vorn liesse ipairs nichts finden.
O.SETTINGS_GIVEUP = 3     -- Sekunden: nie aufgegangen -> sofort zurueck
local watcher
function O.SettingsTick(el)
    local sp = _G.SettingsPanel
    local back = O.SETTINGS_BACK
    if not back then if watcher then watcher:Hide() end return end
    local shown = type(sp) == "table" and sp.IsShown and sp:IsShown() and true or false
    if shown then O.settingsSeen = true return end
    O.settingsWait = (O.settingsWait or 0) + (el or 0)
    if not O.settingsSeen and O.settingsWait < O.SETTINGS_GIVEUP then return end
    O.SETTINGS_BACK = nil
    if watcher then watcher:Hide() end
    K.AfterCombat(function()
        if O.Return then O.Return(back) else O.Show(back.module, back.page) end
    end)
end
function O.SettingsWatcher()
    if watcher then return watcher end
    watcher = CreateFrame("Frame")
    watcher:Hide()
    watcher:SetScript("OnUpdate", function(_, el) O.SettingsTick(el) end)
    return watcher
end

O.ACTIONBAR_NAMES = { "Aktionsleisten", "Action Bars" }
if type(_G.ACTIONBARS_LABEL) == "string" then table.insert(O.ACTIONBAR_NAMES, 1, _G.ACTIONBARS_LABEL) end
function O.BuilderGameSettings(self, note, text, names)
    if self.skip then return end
    if note then self:Note(note) end
    local b = WeintCodex.CreateButton(self.parent, {
        text = text, kind = "secondary", height = 26, size = 11, backdrop = "bgDark",
        tooltip = "Öffnet die Optionen des Spiels; schließt du sie, bist du wieder hier.",
        onClick = function() O.OpenGameSettings(names) end,
    })
    b:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y)
    b._gameSettings = b
    self.widgets[#self.widgets + 1] = b
    self.y = self.y - 26 - 14
    return b
end

function O.IsOpen() return frame ~= nil and K.Bool(frame:IsShown(), false) end

function O.Show(key, pageIndex)
    O.Build()
    frame:Show()
    O.Select(key or current.module, pageIndex)
end

-- Wo das Fenster gerade steht: Modul, Seite, Bildlauf. Die Bruecke zum
-- Bearbeitungsmodus des Spiels (ui/editmode.lua) merkt sich das und kehrt
-- genau dorthin zurueck - nicht auf die erste Seite des Moduls.
function O.Where()
    local scroll = scroller and scroller.GetVerticalScroll and scroller:GetVerticalScroll()
    return { module = current.module, page = current.page, scroll = type(scroll) == "number" and scroll or 0 }
end

function O.Return(where)
    if type(where) ~= "table" then return O.Show() end
    O.Show(where.module, where.page)
    if scroller and where.scroll and where.scroll > 0 then
        local maxScroll = scroller.GetVerticalScrollRange and scroller:GetVerticalScrollRange()
        local s = where.scroll
        if type(maxScroll) == "number" and maxScroll >= 0 and s > maxScroll then s = maxScroll end
        scroller:SetVerticalScroll(s)
    end
end

--------------------------------------------------
-- Suche (6.10.0.0)
--------------------------------------------------
-- Rund 340 Einstellungen auf gut 40 Seiten: wer "Stapelzahl" sucht, soll
-- nicht raten muessen, ob sie bei den Leisten oder den Taschen steht. Die
-- Suche liest jede Seite einmal mit einem Mitschreiber (gleiche Methoden
-- wie der Seitenbauer, baut aber nichts) und findet auch, was unter
-- "Erweitert" zugeklappt ist. Ein Klick auf einen Treffer oeffnet die
-- Seite - und klappt "Erweitert" auf, wenn der Treffer dort steht.

local Recorder = {}
local function Nothing() end
Recorder.__index = function(_, k)
    if Recorder[k] then return Recorder[k] end
    -- Was eine Seite sonst noch aufruft (Methoden: Grossbuchstabe vorn),
    -- tut beim Mitschreiben nichts. Felder (section, adv) bleiben nil.
    if type(k) == "string" and k:find("^%u") then return Nothing end
    return nil
end
function Recorder:Section(title) self.section = title end
function Recorder:Advanced() self.adv = true end
function Recorder:EndAdvanced() self.adv = false end
function Recorder:Add(label, description, spec)
    if type(label) ~= "string" or label == "" then return end
    local out = self.out
    out[#out + 1] = { module = self.module, page = self.page, pageLabel = self.pageLabel, pageKey = self.pageKey,
                      section = self.section, label = label, description = description,
                      advanced = self.adv and true or false,
                      -- 1.0.8.11 ("was ist aus?", ui/offlist.lua): Schalter mit
                      -- allem, was es zum Lesen und Setzen braucht.
                      spec = spec, store = self.storeMod or self.module }
end
function Recorder:Cell(spec)
    if type(spec) == "table" and spec.type ~= "empty" then self:Add(spec.label, spec.description, spec) end
end
function Recorder:Row(...) for i = 1, select("#", ...) do self:Cell((select(i, ...))) end end
function Recorder:GameEditMode() self:Add(O.GAME_EDIT_TEXT) end
function Recorder:GameSettings(_, text) self:Add(text) end

-- Klein, auch Umlaute: string.lower kennt nur ASCII.
local UMLAUT = { ["\195\132"] = "\195\164", ["\195\150"] = "\195\182", ["\195\156"] = "\195\188" }
local function Fold(text)
    return (tostring(text or ""):lower():gsub("\195[\132\150\156]", UMLAUT))
end
O.Fold = Fold

local index
-- Alle Eintraege aller Seiten, einmal gelesen.
function O.SearchIndex()
    if index then return index end
    index = {}
    local scratch = CreateFrame("Frame", nil, UIParent)
    scratch:Hide()
    for _, key in ipairs(K.order) do
        local m = K.Module(key)
        O.SortPages(m)   -- Seitennummern wie im Fenster (O.Locate)
        for i, def in ipairs(m.pages or {}) do
            if def.build then
                local R = setmetatable({ out = index, module = key, page = i, pageLabel = def.label, pageKey = def.key,
                                         storeMod = def.store or key,
                                         parent = scratch, y = -4, widgets = {} }, Recorder)
                pcall(def.build, R)
            end
        end
    end
    -- Etappe 6: auch die Einstellungen des Codex (modules/settings.lua).
    for _, v in ipairs(O.EXTRA) do
        for i, def in ipairs(v.pages) do
            local R = setmetatable({ out = index, module = v.key, page = i, pageLabel = def.label, pageKey = def.key,
                                     storeMod = v.key, parent = scratch, y = -4, widgets = {} }, Recorder)
            pcall(def.build, R)
        end
    end
    return index
end

-- Zur Zeile mit dieser Beschriftung rollen (Etappe 6: "springt zur Zeile").
-- Gibt zurueck, ob sie gefunden wurde.
function O.ScrollToLabel(label)
    if not (label and scroller) then return false end
    local b = built[current.module]
    local page = b and b.pages[current.page]
    if not page then return false end
    for _, w in ipairs(page.widgets) do
        if w._wcLabel == label and type(w._wcY) == "number" then
            local maxScroll = math.max(0, (inner:GetHeight() or 0) - (scroller:GetHeight() or 0))
            local target = math.max(0, math.min(maxScroll, -w._wcY - 24))
            scroller:SetVerticalScroll(target)
            O.lastJump = { label = label, y = w._wcY, scroll = target }
            if WeintCodex.FadeIn then WeintCodex.FadeIn(w) end
            return true
        end
    end
    return false
end

-- 1.0.5.5 (Spieler: "minutenlang durch die Einstellungen gesucht"): jedes
-- Wort zaehlt einzeln, die Reihenfolge nicht, Schlagwoerter helfen.
-- 1.0.8.11 ("die Suche soll Saetze verstehen"): dieselbe Regel wie die
-- Titelleiste des Codex (core/searchtext.lua) - Fuellwoerter fallen weg,
-- Staemme und Tippfehler passen, nicht jedes Wort muss passen, Treffer
-- nach Punkten sortiert.
local function ST_Plain(text) return (Fold(text):gsub("%s", "")) end
function O.MatchWords(hay, q)
    return WeintCodex.SearchText.Matches(q, hay)
end

-- Gefaltete Felder eines Eintrags (einmal je Eintrag gemerkt).
function O.SearchFields(e)
    if e._fields then return e._fields end
    local ST = WeintCodex.SearchText
    local pages = WeintCodex.HelpData and WeintCodex.HelpData.PAGES or {}
    local m = Mod((O.Locate(e.module, e.page)))
    local help = e.pageKey and pages[e.module .. "/" .. e.pageKey]
    e._fields = {
        { ST.Fold(e.label), 3 },
        { ST.Fold(e.section) .. " " .. ST.Fold(e.pageLabel) .. " " .. ST.Fold(m and m.title), 1.5 },
        { ST.Fold(e.description) .. " " .. ST.Fold(help and help.words) .. " " .. ST.Fold(help and help.title), 1 },
    }
    return e._fields
end

-- Treffer fuer `text`, beste zuerst, hoechstens `limit`.
function O.SearchScored(text, fuzzy)
    local ST = WeintCodex.SearchText
    local q = ST.Parse(text)
    local out = {}
    if not q then return out end
    for i, e in ipairs(O.SearchIndex()) do
        local sc = ST.Score(q, O.SearchFields(e), fuzzy)
        if sc then out[#out + 1] = { entry = e, score = sc, order = i } end
    end
    -- Nichts gefunden: noch einmal mit Tippfehlern.
    if #out == 0 and not fuzzy then return O.SearchScored(text, true) end
    return ST.Rank(out)
end

function O.Search(text, limit)
    local hits = {}
    if #ST_Plain(text) < 2 then return hits end
    for _, h in ipairs(O.SearchScored(text)) do
        hits[#hits + 1] = h.entry
        if limit and #hits >= limit then break end
    end
    return hits
end

O.SEARCH_MAX = 30
local results, resultRows, searchBox = nil, {}, nil

local function OpenHit(e)
    if searchBox then searchBox:SetText("") searchBox:ClearFocus() end
    if results then results:Hide() end
    O.Show(e.module, e.page)
    O.ScrollToLabel(e.label)
end
O.OpenHit = OpenHit

local function ResultRow(i)
    local r = resultRows[i]
    if r then return r end
    r = CreateFrame("Button", nil, results)
    r:SetSize(CONTENT_W, 40)
    r:SetPoint("TOPLEFT", results, "TOPLEFT", 0, -(i - 1) * 44)
    local bg = r:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(r)
    bg:SetColorTexture(unpack(C.surface1))
    -- Hover hinter dem Text: "HIGHLIGHT" liegt ueber OVERLAY und hat
    -- Name und Pfad mit der deckenden Flaeche verdeckt (1.0.8.12).
    r.hl = r:CreateTexture(nil, "BACKGROUND", nil, 1)
    r.hl:SetAllPoints(r)
    r.hl:SetColorTexture(unpack(C.surface2))
    r.hl:Hide()
    r:SetScript("OnEnter", function(self) self.hl:Show() end)
    r:SetScript("OnLeave", function(self) self.hl:Hide() end)
    r.label = Label(r, F.sans, 13, "textBright")
    r.label:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -6)
    r.label:SetWidth(CONTENT_W - 20)
    r.label:SetWordWrap(false)
    r.path = Label(r, F.sans, 11, "textMuted")
    r.path:SetPoint("TOPLEFT", r.label, "BOTTOMLEFT", 0, -3)
    r.path:SetWidth(CONTENT_W - 20)
    r.path:SetWordWrap(false)
    r:SetScript("OnClick", function(self) if self._hit then OpenHit(self._hit) end end)
    resultRows[i] = r
    return r
end

-- Treffer statt der Seite zeigen; leerer Text: zurueck zur Seite.
function O.ShowSearch(text)
    O.Build()
    local hits = O.Search(text, O.SEARCH_MAX)
    if #Fold(text):gsub("%s", "") < 2 then
        if results and results:IsShown() then
            results:Hide()
            ShowPage()
        end
        return hits
    end
    if not results then
        results = CreateFrame("Frame", nil, inner)
        results:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, 0)
        results:SetSize(CONTENT_W, 10)
        results.empty = Label(results, F.sans, 12, "textDim")
        results.empty:SetPoint("TOPLEFT", results, "TOPLEFT", 0, -4)
        results.empty:SetWidth(CONTENT_W)
        O.results = results
    end
    for _, b in pairs(built) do
        for _, p in pairs(b.pages) do p.frame:Hide() end
        if b.tabs then b.tabs:Hide() end
        if b.preview then b.preview:Hide() end
    end
    for i, e in ipairs(hits) do
        local r = ResultRow(i)
        local m = Mod((O.Locate(e.module, e.page)))
        r._hit = e
        r.label:SetText(e.label)
        local path = (m and m.title or e.module) .. "  ›  " .. (e.pageLabel or "")
        if e.section then path = path .. "  ›  " .. e.section end
        if e.advanced then path = path .. "  ·  " .. O.FINE_TITLE end
        r.path:SetText(path)
        r:Show()
    end
    for i = #hits + 1, #resultRows do resultRows[i]._hit = nil resultRows[i]:Hide() end
    if #hits == 0 then
        results.empty:SetText("Keine Einstellung gefunden.")
        results.empty:Show()
    else
        results.empty:Hide()
    end
    local h = math.max(40, #hits * 44)
    results:SetHeight(h)
    results:Show()
    inner:SetHeight(h)
    scroller:SetVerticalScroll(0)
    return hits
end

function O.SearchRows() return resultRows end
function O.HideSearch()
    if results then results:Hide() end
end

-- Das Suchfeld oben rechts im Kopf.
BuildSearch = function(parent, anchor)
    local eb = CreateFrame("EditBox", nil, parent)
    eb:SetSize(180, 24)
    -- 6.48.2.0 (Beta-Test: Schalter "Oberflaeche an" stiess an die Suche):
    -- die Suche rechts in der Mitte des Kopfes, der Schalter oben daneben
    -- am Schliessen-Knopf.
    eb:SetPoint("RIGHT", parent, "TOPRIGHT", -PAD, -HEAD_H / 2 - 4)
    eb:SetAutoFocus(false)
    if eb.SetTextInsets then eb:SetTextInsets(8, 8, 0, 0) end
    K.SetFont(eb, 12)
    -- 6.48.1.0: echte Pille aus Mittelstueck und zwei runden Kappen. Der
    -- Kopf hat einen Farbverlauf - Eckmasken in einer Farbe blieben dort als
    -- Ecken sichtbar (Beta-Test).
    local c3 = C.surface3
    local bg = eb:CreateTexture(nil, "BACKGROUND")
    bg:SetPoint("TOPLEFT", eb, "TOPLEFT", 12, 0)
    bg:SetPoint("BOTTOMRIGHT", eb, "BOTTOMRIGHT", -12, 0)
    bg:SetColorTexture(c3[1], c3[2], c3[3], 1)
    for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local cap = eb:CreateTexture(nil, "BACKGROUND")
        cap:SetSize(24, 24)
        cap:SetPoint("CENTER", eb, side, side == "LEFT" and 12 or -12, 0)
        cap:SetTexture(K.MEDIA .. "disc")
        cap:SetVertexColor(c3[1], c3[2], c3[3], 1)
    end
    if eb.SetTextInsets then eb:SetTextInsets(12, 12, 0, 0) end
    local hint = Label(eb, F.sans, 12, "textFaint")
    hint:SetPoint("LEFT", eb, "LEFT", 12, 0)
    hint:SetText("Einstellung suchen …")
    eb:SetScript("OnTextChanged", function(self)
        local t = self:GetText() or ""
        hint:SetShown(t == "")
        O.ShowSearch(t)
    end)
    eb:SetScript("OnEscapePressed", function(self) self:SetText("") self:ClearFocus() end)
    eb:SetScript("OnEnterPressed", function(self)
        local first = resultRows[1]
        if first and first:IsShown() and first._hit then OpenHit(first._hit) else self:ClearFocus() end
    end)
    searchBox = eb
    O.searchBox = eb
    -- 1.0.5.5: "?" links der Suche - Hilfe zur offenen Seite (ui/help.lua).
    local help = CreateFrame("Button", nil, parent)
    help:SetSize(24, 24)
    help:SetPoint("RIGHT", eb, "LEFT", -6, 0)
    local q = Label(help, F.sans, 14, "textMuted")
    q:SetPoint("CENTER", help, "CENTER", 0, 0)
    q:SetText("?")
    help:SetScript("OnClick", function() if WeintCodex.UIHelp then WeintCodex.UIHelp.Show(nil, "options") end end)
    help:SetScript("OnEnter", function() q:SetTextColor(unpack(C.textBright)) end)
    help:SetScript("OnLeave", function() q:SetTextColor(unpack(C.textMuted)) end)
    O.helpButton = help
    return eb
end

function O.Toggle()
    O.Build()
    if frame:IsShown() then WeintCodex.FadeHide(frame) else O.Show() end
end

SLASH_WEINTCODEXUI1 = "/wcui"
local function SlashUI(msg)
    local ER = WeintCodex.UIErrors
    if ER and ER.Trace then ER.Trace("Befehl /wcui " .. tostring(msg or "")) end
    local input = msg or ""
    msg = input:lower()
    if msg == "entsperren" or msg == "unlock" then
        K.SetUnlocked(not K.IsUnlocked())
        return
    end
    local hq = input:match("^%s*[Hh][Ii][Ll][Ff][Ee]%s*(.-)$") or input:match("^%s*[Hh][Ee][Ll][Pp]%s*(.-)$")
    if hq and WeintCodex.UIHelp then
        WeintCodex.UIHelp.Show(hq, "options")
        return
    end
    if msg == "test" then
        WeintCodex.UITestMode.Toggle()
        return
    end
    if msg == "chat" then
        for _, line in ipairs(WeintCodex.UIChat.Inspect()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    -- Direkt zu einem Modul, ohne die Seitenleiste zu suchen.
    if msg == "erinnerungen prüfen" or msg == "erinnerungen pruefen" or msg == "reminders check" then
        local RM = WeintCodex.UIReminders
        if RM and RM.Diagnose then K.ShowReport("Erinnerungen", RM.Diagnose()) end
        return
    end
    if msg == "erinnerungen" or msg == "reminders" then
        if not K.Module("reminders") then
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Die Erinnerungen sind nicht geladen – läuft WeintCodex 6.4.0.0 oder neuer? Gerade: " .. tostring(WeintCodex.Version))
            return
        end
        O.Show("reminders")
        return
    end
    if msg == "abklingzeiten" or msg == "abklingzeitmanager" or msg == "cdm" then
        local CD = WeintCodex.UICooldowns
        if not (CD and CD.PAGE) then
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Der Abklingzeitmanager ist nicht geladen – läuft WeintCodex 6.4.1.0 oder neuer? Gerade: " .. tostring(WeintCodex.Version))
            return
        end
        O.Show("reminders", CD.PAGE)
        return
    end
    -- 6.10.2.0: Berichte in ein Fenster zum Kopieren statt in den Chat.
    -- 6.10.4.0: verschobene Fenster an den Platz des Spiels.
    if msg == "fenster zurück" or msg == "fenster zurueck" or msg == "window reset" then
        local n = WeintCodex.UIMoveWindows.ResetAll()
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. string.format(
            " %d verschobene Fenster stehen wieder am Platz des Spiels.", n))
        return
    end
    local what = msg:match("^fenster%s+(.+)$") or msg:match("^window%s+(.+)$")
    if what then
        -- Name oder Text, Gross/Klein wie eingegeben (msg ist klein).
        local raw = input:match("^%S+%s+(.+)$") or what
        local f = K.FindFrame(raw) or K.FindFrame(what)
        if not f then
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Kein sichtbares Fenster mit „" .. raw
                .. "“ gefunden – es muss gerade zu sehen sein (Schwungtimer: im Kampf).")
            return
        end
        local lines = K.InspectWindow(f)
        K.ShowReport("Fenster: " .. raw, lines)
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. lines[1]
            .. " – Bericht im Fenster, Strg+C kopiert.")
        return
    end
    -- 6.78.0.0: Flugspiele jederzeit.
    if msg == "spiele" or msg == "spiel" or msg == "games" then
        WeintCodex.UIFlightGames.Ask(true)
        return
    end
    -- 6.61.25.0: warum der letzte Buff keinen Dank bekam.
    if msg == "danke" or msg == "thanks" then
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. WeintCodex.UIThanks.StatusLine())
        -- 6.69.0.0: dazu der Bericht mit den letzten Buffs zum Kopieren.
        WeintCodex.UIThanks.Report()
        return
    end
    -- 6.61.20.0: was Autoshot und Nahkampf im letzten Kampf taten.
    if msg == "schuss" or msg == "autoshot" then
        WeintCodex.UIShotLog.Report()
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Kampfprotokoll im Fenster – Strg+C kopiert.")
        return
    end
    if msg == "klick" or msg == "click" then
        local lines = WeintCodex.UIClickCast.ClickReport()
        K.ShowReport("Klickzauber", lines)
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Klickzauber – Bericht im Fenster, Strg+C kopiert.")
        return
    end
    if msg == "questliste" or msg == "quests" then
        local lines = WeintCodex.UIQuestTracker.Report()
        K.ShowReport("Questliste", lines)
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Questliste – Bericht im Fenster, Strg+C kopiert.")
        return
    end
    if msg == "fenster" or msg == "window" then
        local lines = K.InspectWindow()
        K.ShowReport("Fenster unter der Maus", lines)
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. lines[1]
            .. " – Bericht im Fenster, Strg+C kopiert.")
        return
    end
    if msg == "meldungen" or msg == "alerts" then
        local on = WeintCodex.UIAlertMove.Toggle()
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. (on and " Meldungen: Platzhalter ziehen, Rechtsklick setzt zurück." or " Meldungen: Platzhalter ausgeblendet (nicht im Kampf)."))
        return
    end
    if msg == "bosse" or msg == "bosses" then
        K.ShowReport("Bosse", WeintCodex.UIBossMod.Report())
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Bosse-Bericht im Fenster, Strg+C kopiert.")
        return
    end
    if msg == "segen" or msg == "blessings" then
        K.ShowReport("Segen", WeintCodex.UIPaladinBuffs.Report())
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Segen-Bericht im Fenster, Strg+C kopiert.")
        return
    end
    if msg == "prüfen" or msg == "pruefen" or msg == "check" then
        local lines = WeintCodex.UISelfCheck.Run()
        K.ShowReport("Selbstprüfung", lines)
        local last = WeintCodex.UISelfCheck.last
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. string.format(
            " Selbstprüfung: %d Befunde, %d offen – Bericht im Fenster, Strg+C kopiert.", last.bad, last.open))
        return
    end
    if msg == "maus" or msg == "mouse" then
        for _, line in ipairs(K.InspectMouse()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "addons" then
        for _, line in ipairs(WeintCodex.UIMinimap.InspectAddons()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    -- 6.11.0.4: Profile je Charakter.
    if msg == "profil" or msg == "profile" then
        O.Show("general", O.PageIndex("general", "profile"))
        return
    end
    if msg == "willkommen" or msg == "welcome" then
        WeintCodex.UIWelcome.Ask()
        return
    end
    if msg == "einrichten" or msg == "setup" then
        WeintCodex.UISetup.Show()
        return
    end
    if msg == "einrichten pruefen" or msg == "einrichten prüfen" or msg == "setup check" then
        local ok, lines = pcall(WeintCodex.UISetup.Check)
        if not ok then lines = { "Prüfung fehlgeschlagen: " .. tostring(lines) } end
        for _, line in ipairs(lines) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "fehler" or msg == "errors" then
        WeintCodex.UIErrors.ShowAll()
        return
    end
    if msg == "fehler leeren" or msg == "errors clear" then
        WeintCodex.UIErrors.Clear()
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Gespeicherte Fehler gelöscht.")
        return
    end
    if msg == "karte" or msg == "map" then
        -- 1.0.6.7: ist die Weltkarte verunreinigt, und wodurch?
        for _, line in ipairs(K.MapTaintReport()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    local gt = msg:match("^gruppentest%s*(%d*)$")
    if gt then
        local GFm = WeintCodex.UIGroupFrames
        local n = tonumber(gt) or 5
        if GFm and GFm.ShowTest then GFm.ShowTest(n > 0, n) end
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. (n > 0 and (" Beispielgruppe mit " .. n .. " Spielern – nur allein sichtbar. Weg mit /wcui gruppentest 0.") or " Beispielgruppe weg."))
        return
    end
    if msg == "symbole" then WeintCodex.UIGroupDesigner.Open() return end
    if msg == "markieren" or msg == "automark" then
        local AMk = WeintCodex.UIAutoMark
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Automark: " .. tostring(AMk and AMk.Again and AMk.Again() or "nicht geladen"))
        return
    end
    if msg == "dungeonkarte" or msg == "dungeonmap" then
        -- 1.0.6.10: was der Client in dieser Instanz ueber Ort und Position sagt.
        local DM = WeintCodex.UIDungeonMap
        local lines = DM and DM.Probe and DM.Probe() or { "Die Dungeonkarte ist nicht geladen." }
        for _, line in ipairs(lines) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        if K.ShowReport then pcall(K.ShowReport, "Dungeonkarte – was der Client hier sagt", lines) end
        return
    end
    if msg == "speicher" or msg == "memory" then
        local say = function(line) print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line) end
        if K.prof.on then say("Die Messung läuft schon.") return end
        say("Messe 30 Sekunden, wer wie viel Speicher belegt – spiel einfach weiter, am aussagekräftigsten im Kampf.")
        K.ProfileRun(30, function(lines)
            for _, line in ipairs(lines) do say(line) end
            -- 1.0.5.42: dasselbe im Fenster zum Kopieren (lange Ausgabe).
            if K.ShowReport then pcall(K.ShowReport, "Speicher – Messung über 30 Sekunden", lines) end
        end)
        return
    end
    if msg == "questhilfe" or msg == "questkarte" then
        for _, line in ipairs(WeintCodex.UIQuestHelper.Diagnose()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "gruppe" or msg == "group" then
        for _, line in ipairs(WeintCodex.UIGameGroup.Inspect()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "pfeil weiter" or msg == "arrow skip" then
        local QA = WeintCodex.UIQuestArrow
        local skipped = QA.Skip()
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " "
            .. (skipped and "Ziel für zehn Minuten ausgelassen – der Pfeil plant neu." or "Der Pfeil hat gerade kein Ziel."))
        return
    end
    if msg == "pfeil planen" or msg == "arrow plan" then
        WeintCodex.UIQuestArrow.Resume()
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Eigene Wahl abgegeben – der Pfeil plant wieder selbst.")
        return
    end
    if msg == "flüstern" or msg == "fluestern" or msg == "wim" or msg == "whisper" then
        local MS = WeintCodex.UIMessenger
        if MS and MS.Active() then MS.Toggle()
        else print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Flüstern im eigenen Fenster ist aus (Handel & Gespräche → Flüstern).") end
        return
    end
    if msg == "auktion" or msg == "ah" or msg == "auction" then
        local AP = WeintCodex.UIAuctionPrices
        if AP and AP.Report then K.ShowReport("Auktionspreise", AP.Report()) end
        return
    end
    if msg == "auktion scan" or msg == "ah scan" or msg == "auction scan" then
        local AP = WeintCodex.UIAuctionPrices
        if AP and AP.Start then AP.Start() end
        return
    end
    if msg == "taschen" or msg == "bags" then
        -- 6.25.0.0: eine Seite im Codex, kein eigenes Fenster mehr.
        if WeintCodex.MainFrame and WeintCodex.Navigation then
            WeintCodex.MainFrame:Show()
            WeintCodex.Navigation.GoToTab("taschen")
        end
        return
    end
    if msg == "nummer" then
        local TI = WeintCodex.UITipIds
        if TI then K.ShowReport("Nummer", TI.LastLines()) end
        return
    end
    if msg == "bestand" or msg:match("^bestand%s") then
        local IV = WeintCodex.UIInventory
        local q = msg:match("^bestand%s+(.+)$")
        if IV then
            if q then K.ShowReport("Bestand", IV.SearchReport(q))
            else K.ShowReport("Bestand", IV.StatusLines()) end
        end
        return
    end
    if msg == "weiter" or msg == "skip" then
        -- 6.84.4.0: Farmroute - diesen Halt auslassen.
        local GA = WeintCodex.UIGatherAtlas
        if GA and GA.Skip then GA.Skip() end
        return
    end
    if msg == "sammeln" or msg == "atlas" or msg == "gather" then
        -- 6.82.0.0: Sammel-Atlas und Suche wechseln (Komfort, Seite "Sammeln").
        O.Show("comfort", O.PageIndex("comfort", "sammeln"))
        return
    end
    if msg == "debuffs" then
        local OC = WeintCodex.UIOwnCooldowns
        if OC and OC.DebuffReport then K.ShowReport("Eigene Debuffs", OC.DebuffReport()) end
        return
    end
    if msg == "instanzen" or msg == "instances" then
        local GT = WeintCodex.UIGroupTools
        if GT and GT.Report then K.ShowReport("Instanzen", GT.Report()) end
        return
    end
    if msg == "inspekt" or msg == "inspect" or msg == "betrachten" then
        local GT = WeintCodex.UIGroupTools
        if GT and GT.Open then GT.Open() end
        return
    end
    if msg == "talente" or msg == "talentplaner" or msg == "talents" then
        local TB = WeintCodex.UITalentBuilds
        if TB and TB.Open then TB.Open() end
        return
    end
    if msg == "feldbuch" or msg == "field" then
        local FJ = WeintCodex.UIFieldJournal
        if FJ and FJ.Report then K.ShowReport("Feldbuch", FJ.Report()) end
        return
    end
    if msg == "teilen" or msg == "share" then
        local EVm = WeintCodex.UIEveryday
        if EVm and EVm.ShowShare then EVm.ShowShare(true) end
        return
    end
    if msg == "aus" or msg == "off" then
        if WeintCodex.UIOffList then WeintCodex.UIOffList.Show() end
        return
    end
    if msg == "ruf" or msg == "reputation" then
        local BP = WeintCodex.BooksPage
        if BP and BP.OpenRep then BP.OpenRep() end
        return
    end
    if msg == "einstimmung" or msg == "einstimmungen" or msg == "attune" then
        local AT = WeintCodex.UIAttunements
        if AT and AT.Print then AT.Print() end
        return
    end
    if msg == "selten" or msg == "rares" or msg == "rare" then
        local RA = WeintCodex.UIRares
        if RA and RA.Report then K.ShowReport("Seltene Gegner", RA.Report()) end
        return
    end
    if msg == "pfeil" or msg == "arrow" then
        for _, line in ipairs(WeintCodex.UIQuestArrow.Inspect()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "kombo" or msg == "combo" then
        for _, line in ipairs(WeintCodex.UIUnitFrames.ComboReport()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    -- 6.30.20.0 (Beta-Test: "Debuff bei Mouseover ohne Tooltip"): was liegt
    -- unter der Maus? Maus auf das Symbol halten, Befehl per Taste/Makro.
    if msg == "maus" or msg == "mouse" then
        for _, line in ipairs(O.MouseReport()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "taint" or msg == "sperre" or msg == "taschenbericht" then
        local BGx = WeintCodex.UIBags
        local lines = BGx and BGx.TaintReport and BGx.TaintReport() or { "Taschen nicht geladen." }
        if K.ShowReport then K.ShowReport("Taschen – Bericht zum Kopieren (Strg+A, Strg+C)", lines)
        else for _, line in ipairs(lines) do print(line) end end
        return
    end
    if msg == "kampfbericht" or msg == "bericht kampf" then
        local DR = WeintCodex.UIDamageReport
        if DR then DR.Open() end
        return
    end
    if msg == "messung" then
        local DMx = WeintCodex.UIDamageMeter
        for _, line in ipairs(DMx and DMx.FieldReport and DMx.FieldReport() or { "Schadensanzeige nicht geladen." }) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "wolf" then
        local R = WeintCodex.UIReminders
        for _, line in ipairs(R and R.PetlessReport and R.PetlessReport() or { "Erinnerungen nicht geladen." }) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "angeln" or msg == "fishing" then
        local FI = WeintCodex.UIFishing
        for _, line in ipairs(FI and FI.Report and FI.Report() or { "Angeln nicht geladen." }) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "rahmen" or msg == "frames" then
        local UF = WeintCodex.UIUnitFrames
        for _, line in ipairs(UF and UF.FrameReport and UF.FrameReport() or { "Einheitenrahmen nicht geladen." }) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "rahmen zurück" or msg == "rahmen zurueck" or msg == "frames reset" then
        local UF = WeintCodex.UIUnitFrames
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. (UF and UF.RescueFrame and UF.RescueFrame() or "Einheitenrahmen nicht geladen."))
        return
    end
    if msg == "essen" or msg == "food" then
        local R = WeintCodex.UIReminders
        for _, line in ipairs(R and R.FoodReport and R.FoodReport() or { "Erinnerungen nicht geladen." }) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    if msg == "auren" or msg == "auras" then
        for _, line in ipairs(WeintCodex.UIAuras.Inspect()) do
            print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. line)
        end
        return
    end
    O.Toggle()
end
-- 1.0.8.13: Ausgabe im Fenster statt im Chat (K.RunCommand, ui/report.lua).
O.Slash = SlashUI
SlashCmdList["WEINTCODEXUI"] = function(msg)
    if K.RunCommand then
        K.RunCommand("/wcui " .. tostring(msg or ""), SlashUI, msg)
    else
        SlashUI(msg)
    end
end


-- Rahmen unter der Maus, oberster zuerst, mit Eltern bis zur UIParent.
function O.MouseReport()
    local K = WeintCodex.UIKit
    local out = {}
    local foci
    if _G.GetMouseFoci then
        local ok, list = pcall(_G.GetMouseFoci)
        if ok and type(list) == "table" then foci = list end
    elseif _G.GetMouseFocus then
        local ok, f = pcall(_G.GetMouseFocus)
        if ok and f then foci = { f } end
    end
    if not foci or #foci == 0 then
        out[1] = "Unter der Maus: nichts, das Mausklicks annimmt."
        return out
    end
    for i, f in ipairs(foci) do
        if i > 4 then break end
        local chain, cur, depth = {}, f, 0
        while type(cur) == "table" and depth < 6 do
            local n = cur.GetName and K.Plain(cur:GetName())
            local dbg = cur.GetDebugName and K.Plain(cur:GetDebugName())
            chain[#chain + 1] = tostring(n or dbg or "(ohne Namen)")
            if cur == _G.UIParent then break end
            cur = cur.GetParent and cur:GetParent()
            depth = depth + 1
        end
        out[#out + 1] = i .. ". " .. table.concat(chain, " < ")
    end
    return out
end

--------------------------------------------------
-- Eintrag im Spielmenue (6.35.1.0)
--------------------------------------------------
-- Esc -> "WeintCodex UI" oeffnet diese Einstellungen (Beta-Test-Wunsch).
-- Das Menue baut seine Knoepfe bei jedem Oeffnen neu (InitButtons); danach
-- haengt ein Haken einen eigenen an - ueber AddButton des Menues, ohne
-- dessen Knoepfe anzufassen. Fehlt AddButton (aelterer Client), bleibt das
-- Menue, wie es ist; /wcui geht immer.
O.GAME_MENU_LABEL = "WeintCodex UI"
function O.GameMenuText()
    local CT = WeintCodex.ColorText
    return CT("brandWeint", "Weint") .. CT("brandCodex", "Codex") .. " " .. CT("brandUI", "UI")
end

-- 6.35.3.0 (Wunsch: unter "Bearbeitungsmodus", ueber "Support"): das Menue
-- ordnet seine Knoepfe nach layoutIndex. Unser Knopf bekommt den Platz
-- direkt hinter dem Bearbeitungsmodus (erkannt am Text des Spiels,
-- HUD_EDIT_MODE_MENU); findet er ihn nicht, bleibt er unten.
function O.PlaceGameMenuButton(gm, mine)
    if type(mine) ~= "table" or not (gm.buttonPool and gm.buttonPool.EnumerateActive) then return false end
    local want = _G.HUD_EDIT_MODE_MENU or "Bearbeitungsmodus"
    local anchor
    for b in gm.buttonPool:EnumerateActive() do
        local t = b.GetText and K.Plain(b:GetText())
        if t == want then anchor = b end
    end
    local idx = anchor and K.Plain(anchor.layoutIndex)
    if type(idx) ~= "number" then return false end
    mine.layoutIndex = idx + 0.5
    if gm.MarkDirty then pcall(gm.MarkDirty, gm) elseif gm.Layout then pcall(gm.Layout, gm) end
    return true
end

-- 1.0.2.2 (Lua-Fehler im Bearbeitungsmodus: "attempt to compare ... secret
-- number value, while execution tainted by 'WeintCodex'", CompactUnitFrame):
-- ein Knopf ueber AddButton landet im Knopf-Vorrat des Spielmenues, und
-- der Haken auf InitButtons laeuft mitten in dessen Aufbau - danach galt
-- der Weg ueber "Bearbeitungsmodus" als von WeintCodex, und das Spiel
-- scheiterte an seinen eigenen geheimen Werten. Jetzt ein EIGENER Knopf
-- unter dem Menue: nichts im Vorrat, kein Haken auf InitButtons, nur
-- OnShow/OnHide des Menues.
-- 1.0.2.8 (Wunsch: "der Knopf muss wieder im Menue sein"): IM Menuefenster,
-- aber weiter nicht in seinem Knopf-Vorrat. Ein eigener Knopf in der
-- Vorlage der Menueknoepfe (sonst im WeintCodex-Stil) unten im Fenster,
-- unter "Zurueck zum Spiel"; das Fenster wird nach jedem Anordnen um eine
-- Knopfhoehe groesser (Haken auf Layout, nur die Groesse - die liegt im
-- Client, keine Lua-Variable des Spiels wird beschrieben). Der Vorrat, aus
-- dem "Bearbeitungsmodus" kommt, bleibt unberuehrt.
O.GAME_MENU_GAP = 6
function O.HookGameMenu()
    local gm = _G.GameMenuFrame
    if O.gameMenuHooked or type(gm) ~= "table" or not gm.HookScript then return false end
    O.gameMenuHooked = true
    local b
    local function Make()
        if b then return b end
        local ok, made = pcall(CreateFrame, "Button", "WeintCodexGameMenuButton", gm, "MainMenuFrameButtonTemplate")
        if ok and made then
            b = made
            if b.SetText then b:SetText(O.GameMenuText()) end
            b:SetScript("OnClick", function()
                if _G.HideUIPanel then pcall(_G.HideUIPanel, gm) else gm:Hide() end
                O.Show()
            end)
        else
            b = WeintCodex.CreateButton(gm, { text = O.GameMenuText(), kind = "secondary", height = 26, size = 12,
                radius = 13, backdrop = "bgDark", onClick = function()
                    if _G.HideUIPanel then pcall(_G.HideUIPanel, gm) else gm:Hide() end
                    O.Show()
                end })
        end
        O.gameMenuButton = b
        return b
    end
    -- 1.0.2.9 (Wunsch: "zwischen Addons und Bearbeitungsmodus"): nach dem
    -- Anordnen des Spiels ruecken die Knoepfe ab "Bearbeitungsmodus" um eine
    -- Knopfhoehe nach unten (nur ihr Ankerpunkt - liegt im Client, keine
    -- Lua-Variable des Spiels wird beschrieben), unser Knopf sitzt in der
    -- Luecke. Findet er "Addons" nicht, steht er unten.
    local function Place()
        if K.InCombat() then return end
        local btn = Make()
        local list = {}
        if type(gm.buttonPool) == "table" and type(gm.buttonPool.EnumerateActive) == "function" then
            for x in gm.buttonPool:EnumerateActive() do list[#list + 1] = x end
        end
        table.sort(list, function(a, c) return (K.Plain(a.layoutIndex) or 0) < (K.Plain(c.layoutIndex) or 0) end)
        local addonsText = _G.ADDONS or "Addons"
        local after
        for i, x in ipairs(list) do
            local t = x.GetText and K.Plain(x:GetText())
            if t == addonsText then after = i break end
        end
        local ref = list[after or #list]
        local w, h = 200, 26
        if ref then w, h = K.Plain(ref:GetWidth()) or w, K.Plain(ref:GetHeight()) or h end
        btn:SetSize(w, h)
        local step = h + O.GAME_MENU_GAP
        if not O.gameMenuShifted and after then
            O.gameMenuShifted = true
            for i = after + 1, #list do
                local x = list[i]
                local ok, p, rel, rp, px, py = pcall(x.GetPoint, x, 1)
                -- Am Menue verankert: jeder rueckt. An seinem Vorgaenger
                -- verankert: nur der erste, die anderen folgen von selbst.
                if ok and p and type(K.Plain(py)) == "number" and (rel == gm or i == after + 1) then
                    x:ClearAllPoints()
                    x:SetPoint(p, rel, rp, K.Plain(px) or 0, K.Plain(py) - step)
                end
            end
        end
        btn:ClearAllPoints()
        if ref then
            btn:SetPoint("TOP", ref, "BOTTOM", 0, after and -O.GAME_MENU_GAP or -O.GAME_MENU_GAP)
        else
            btn:SetPoint("BOTTOM", gm, "BOTTOM", 0, 14)
        end
        btn:Show()
        local gh = K.Plain(gm:GetHeight())
        if type(gh) == "number" and not O.gameMenuGrown then
            O.gameMenuGrown = true
            gm:SetHeight(gh + step)
        end
    end
    gm:HookScript("OnShow", function() Place() end)
    if _G.hooksecurefunc and type(gm.Layout) == "function" then
        -- Nach jedem Anordnen stehen die Knoepfe des Spiels wieder an
        -- seinem Platz: neu ruecken, neu wachsen.
        _G.hooksecurefunc(gm, "Layout", function() O.gameMenuGrown = false O.gameMenuShifted = false Place() end)
    end
    gm:HookScript("OnHide", function() if b then b:Hide() end end)
    return true
end
O.HookGameMenu()

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/options.lua", function() return { Builder = Builder, sideRows = sideRows, current = current, built = built, viewsOf = viewsOf, headToggles = headToggles, Recorder = Recorder, UMLAUT = UMLAUT } end)
