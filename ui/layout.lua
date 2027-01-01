--------------------------------------------------
-- WeintCodex :: Oberflaeche - Wo alles steht
--------------------------------------------------
-- EINE Tabelle fuer die Standardpositionen aller beweglichen Rahmen
-- (docs/design/ui-2.0.md, Grundsatz 2). Bis 6.0.0.6 stand jede Position in
-- ihrem Modul, und keine wusste von der anderen - daher die Kanten, die
-- nicht fluchteten.
--
-- DAS COCKPIT. Was im Kampf zaehlt, liegt um die Bildschirmmitte:
-- Spieler- und Zielrahmen als Spiegelbild, je 100 Einheiten links und
-- rechts der Mittelachse; zwischen beiden der eigene Zauberbalken und
-- darueber die Kombopunkte (seit 6.6.1.3 - darunter brauchen drei
-- Aktionsleisten und die Reihe fuer Haltungen und Begleiter den Platz).
-- Der Zauberbalken ist so breit wie die Luecke zwischen beiden
-- (K.LAYOUT_METRICS.castWidth; 6.6.1.3 hatte 240 und lag auf beiden
-- Rahmen). Die Gruppe steht links neben dem Spielerrahmen, die
-- Schadensanzeige oben links (Beta-Test 6.6.1.4: "erstmal nach oben
-- links wieder").
--
-- EINHEITEN. Gerechnet ist fuer das Grundmass des Spiels: UIParent ist
-- 768 Einheiten hoch (Skalierung aus). Der Entwurf ist in 1080 px
-- gezeichnet; 1 Einheit = 1,406 px. Wer die Skalierung des Spiels
-- aendert, bekommt dieselbe Anordnung groesser oder kleiner - die
-- Abstaende zur Mitte bleiben im selben Verhaeltnis zu den Rahmen.
--
-- Gespeicherte Positionen (Rahmen entsperren, ziehen) gehen vor; diese
-- Tabelle ist nur, was ohne sie gilt.
--------------------------------------------------

WeintCodex = WeintCodex or {}
local K = WeintCodex.UIKit

-- Masse, die mehrere Eintraege teilen.
local AXIS   = 100   -- Abstand der Cockpit-Rahmen zur Mittelachse
local COCKPIT_Y = 189   -- Unterkante von Spieler und Ziel
local UF_W, UF_H = 200, 31   -- Spieler/Ziel: 24 Leben + 1 + 6 Kraft

K.LAYOUT_METRICS = {
    axis = AXIS, cockpitY = COCKPIT_Y, unitWidth = UF_W, unitHeight = UF_H,
    castWidth = 2 * AXIS - 12,   -- 6 Einheiten Luft zu Spieler und Ziel
}

K.LAYOUT = {
    -- Cockpit
    uf_player       = { point = "BOTTOMRIGHT", relPoint = "BOTTOM", x = -AXIS, y = COCKPIT_Y },
    uf_target       = { point = "BOTTOMLEFT",  relPoint = "BOTTOM", x = AXIS,  y = COCKPIT_Y },
    uf_targettarget = { point = "TOPLEFT",     relPoint = "BOTTOM", x = AXIS + UF_W + 6, y = COCKPIT_Y + UF_H },
    -- Fokus links ueber dem Begleiter (seit 6.6.1.6): ueber dem Spieler
    -- stehen seine Buffs, Spiegelbild zu den Auren ueber dem Ziel.
    uf_focus        = { point = "BOTTOMRIGHT", relPoint = "BOTTOM", x = -(AXIS + UF_W + 6), y = COCKPIT_Y + UF_H + 6 },
    -- Begleiter links neben dem Spieler, Spiegelbild zum Ziel des Ziels
    -- (bis 6.6.1.2 darunter - dort steht jetzt die Begleiterleiste).
    uf_pet          = { point = "TOPRIGHT",    relPoint = "BOTTOM", x = -(AXIS + UF_W + 6), y = COCKPIT_Y + UF_H },
    uf_combo        = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = COCKPIT_Y + 25 },
    uf_playercast   = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = COCKPIT_Y + 3 },
    -- 1.0.16.7: PvP-Markierung des Spielers, oben rechts ueber dem Rahmen.
    uf_pvp          = { point = "BOTTOMRIGHT", relPoint = "BOTTOM", x = -AXIS - 2, y = COCKPIT_Y + UF_H + 2 },

    -- Gruppe links neben dem Spielerrahmen; der Schlachtzug braucht die
    -- Breite und steht oben links.
    gf_party        = { point = "TOPRIGHT",    relPoint = "BOTTOM", x = -(AXIS + UF_W + 18), y = 440 },
    gf_raid         = { point = "TOPLEFT",     relPoint = "TOPLEFT", x = 20, y = -260 },
    -- 1.0.6.20: Tanks fuer sich, ueber dem Schlachtzug.
    gf_tank         = { point = "TOPLEFT",     relPoint = "TOPLEFT", x = 20, y = -150 },

    -- Rand
    -- OBEN MITTE (6.35.1.0, Beta-Test: "im Gestaltungsmodus ist vieles
    -- uebereinander"): von oben nach unten, nach den Hoehen der Rahmen -
    -- Questpfeil 96 (-8), Kompass 52 (-106), Haltbarkeit 20 (-160),
    -- Erinnerungen bis ~60 (-186), Markieren ~80 (-255), Seltene 52 (-340);
    -- der Kampfhinweis darunter in der Mitte.
    -- Erinnerungen (ui/reminders.lua): die Hinweise oben, die Symbole
    -- ueber dem Cockpit - Procs zuoberst, darunter die Abklingzeiten.
    reminders       = { point = "TOP",         relPoint = "TOP", x = 0, y = -186 },
    procs           = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 268 },
    cooldowns       = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 228 },
    -- Buffzeiten aus Zaubern (ui/bufftimes.lua): mittig ueber den Reihen
    -- des Abklingzeitmanagers (Buffs 362, Hilfreich 396 bis ~425) - frei ab 432.
    bufftimes       = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 432 },
    -- Beschwoerungen mit Laufzeit (Falken), eigene Reihe darueber
    summontimes     = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 470 },
    -- 1.0.8.0 (ui/combataids.lua): letzte eigene Zauber, ueber den
    -- Beschwoerungen; Heiler unter Kontrolle oben mittig.
    spellhistory    = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 508 },
    healercc        = { point = "TOP",         relPoint = "TOP",    x = 0, y = -150 },
    -- Eigener Abklingzeitmanager (ui/owncooldowns.lua): dort, wo sonst die
    -- Reihen des Spiels stehen (die sind bei "WeintCodex" aus) - Wichtig
    -- unten, darueber Weitere, darueber die Buffs.
    ocd_big         = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 316 },
    ocd_small       = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 362 },
    ocd_buffs       = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 396 },
    -- Eigene Debuffs am Ziel (1.0.6.27): ueber den Beschwoerungen
    ocd_debuffs     = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 508 },
    -- Kampfhilfen (ui/combathelp.lua, 1.0.7.0): GCD-Leiste unter "Wichtig",
    -- Co-Tank links neben der Mitte.
    gcd             = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 306 },
    swing           = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 250 },
    gearbar         = { point = "BOTTOMLEFT",  relPoint = "BOTTOMLEFT", x = 20, y = 160 },
    trinketbar      = { point = "BOTTOM",      relPoint = "BOTTOM", x = 260, y = 316 },
    consumables     = { point = "BOTTOM",      relPoint = "BOTTOM", x = -260, y = 316 },
    druidmana       = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 290 },
    focuscast       = { point = "CENTER",      relPoint = "CENTER", x = 260, y = 120 },
    stealthwarn     = { point = "CENTER",      relPoint = "CENTER", x = 0, y = 180 },
    attunements     = { point = "RIGHT",       relPoint = "RIGHT", x = -20, y = -120 },
    talenthint      = { point = "TOP",         relPoint = "TOP", x = 0, y = -140 },
    -- 1.1.39.0: Warnung bei wenig Leben (ui/lowhealth.lua), Zeiten im
    -- Schlachtfeld (ui/bgtimers.lua).
    lowhealth       = { point = "CENTER",      relPoint = "CENTER", x = 0, y = -120 },
    bgtimers        = { point = "TOP",         relPoint = "TOP", x = 0, y = -190 },
    combattimer     = { point = "TOP",         relPoint = "TOP", x = 0, y = -100 },
    healermana      = { point = "LEFT",        relPoint = "LEFT", x = 20, y = 120 },
    lootfeed        = { point = "LEFT",        relPoint = "LEFT", x = 20, y = -40 },
    -- Gold pro Stunde (ui/qolextra.lua, 1.1.17.0): ueber dem Beute-Feed.
    lootgph         = { point = "LEFT",        relPoint = "LEFT", x = 20, y = 110 },
    cotank          = { point = "BOTTOM",      relPoint = "BOTTOM", x = -330, y = 420 },
    xpbar           = { point = "BOTTOM",      relPoint = "BOTTOM", x = 0, y = 4 },
    damagemeter     = { point = "TOPLEFT",     relPoint = "TOPLEFT", x = 12, y = -36 },
    bags            = { point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -20, y = 110 },
    questarrow      = { point = "TOP",         relPoint = "TOP", x = 0, y = -8 },
    compass         = { point = "TOP",         relPoint = "TOP", x = 0, y = -106 },
    combatalert     = { point = "CENTER",      relPoint = "CENTER", x = 0, y = 110 },
    -- Procs deiner Klasse (ui/procalert.lua, 1.1.28.0): ueber der eigenen
    -- Figur, unter dem Kampfhinweis.
    procs_class     = { point = "CENTER",      relPoint = "CENTER", x = 0, y = 50 },
    -- Schaden und Heilung an dir (ui/selftext.lua, 1.0.5.69): links neben
    -- der Bildschirmmitte, wo die eigene Figur steht.
    selftext        = { point = "CENTER",      relPoint = "CENTER", x = -150, y = 20 },
    fps             = { point = "TOPLEFT",     relPoint = "TOPLEFT", x = 12, y = -12 },
    durability      = { point = "TOP",         relPoint = "TOP", x = 0, y = -160 },
    -- Seltene Gegner (ui/rares.lua, 6.16.0.0): Hinweis unter dem Questpfeil.
    rarealert       = { point = "TOP",         relPoint = "TOP", x = 0, y = -340 },
    -- Flugzeit (ui/flighttimer.lua, 6.54.0.0): oben, unter dem Hinweis.
    flighttimer     = { point = "TOP",         relPoint = "TOP", x = 0, y = -230 },
    -- Wuerfe in der Gruppe (ui/rollwatch.lua, 1.6.0.0): rechts ueber den
    -- Wuerfelfenstern des Spiels.
    groupcds        = { point = "LEFT",        relPoint = "LEFT", x = 260, y = 120 },     -- Abklingzeiten der Gruppe
    splits          = { point = "RIGHT",       relPoint = "RIGHT", x = -20, y = 200 },   -- Zwischenzeiten (ui/splits.lua)
    rollwatch       = { point = "RIGHT",       relPoint = "RIGHT", x = -260, y = 120 },
    -- Bosskaempfe (ui/bossmod.lua, 1.10.0.0): Leisten links der Mitte wie
    -- bei Bossmods ueblich, die Warnung ueber dem Hinweis "im Kampf".
    bossbars        = { point = "CENTER",      relPoint = "CENTER", x = -380, y = 40 },
    bosswarn        = { point = "CENTER",      relPoint = "CENTER", x = 0, y = 200 },
    -- 1.10.4.0: was gleich dran ist, gross ueber der Mitte (wie BigWigs).
    bossemph        = { point = "CENTER",      relPoint = "CENTER", x = 0, y = 110 },
    -- 1.10.6.0: Zeitleiste von oben nach unten, links neben den Leisten.
    bosstrack       = { point = "CENTER",      relPoint = "CENTER", x = -560, y = 40 },
    -- Entfluchen (ui/dispel.lua, 1.10.24.0): Felder links ueber den Gruppenrahmen.
    dispelbar       = { point = "TOPLEFT",     relPoint = "TOPLEFT", x = 20, y = -200 },
    -- PvP (ui/pvpframes.lua, 1.6.0.0): Gegner rechts, wie das Spiel sie
    -- zeigt; Arena oben, Schlachtfeld darunter (nie beide zugleich).
    -- 1.1.20.0 (Bild aus dem Alteractal: die Liste lag auf der
    -- Questliste): oben an der Kante der Questliste (TRACK_Y = -305), links
    -- neben dem Platz, den Boss- und Arenarahmen des Spiels belegen
    -- (K.GAME_LAYOUT "boss"/"arena": TRACK_X - 270 = -296, gut 200 breit).
    arenaframes     = { point = "TOPRIGHT",    relPoint = "TOPRIGHT", x = -500, y = -305 },
    bgenemies       = { point = "TOPRIGHT",    relPoint = "TOPRIGHT", x = -500, y = -305 },
    -- Herstellzeit (ui/crafttimer.lua, 6.88.0.0): unter der Flugzeit.
    crafttimer      = { point = "TOP",         relPoint = "TOP", x = 0, y = -276 },
    -- Fluestern (ui/messenger.lua, 6.19.0.0): das Fenster links ueber dem Chat.
    messenger       = { point = "BOTTOMLEFT",  relPoint = "BOTTOMLEFT", x = 20, y = 330 },
    -- Gruppenwerkzeuge (6.29.13.0): links, wo das Menue des Spiels stand.
    raidtools       = { point = "TOPLEFT",     relPoint = "TOPLEFT", x = 4, y = -200 },
    -- Sein Symbol (6.19.1.0): rechts neben der Unterkante des Fensters.
    -- 6.26.10.0 (Beta-Test): links an der Minikarte, ueber dem Addon-Knopf.
    -- 6.27.0.7: in die Minikarte, unten rechts ueber dem Gebietsstreifen -
    -- links daneben stehen die Knoepfe der Minikarte.
    messengerIcon   = { point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", rel = "Minimap", x = -3, y = 24 },
    -- Automark (ui/automark.lua, 6.9.0.2): der Knopf "Markieren" unter den
    -- Erinnerungen - erscheint nur beim Betreten einer Instanz.
    automark        = { point = "TOP",         relPoint = "TOP", x = 0, y = -255 },
    -- Segen verteilen (ui/paladinbuffs.lua): Knopf "Buffen" links der Mitte unten.
    paladinbuffs    = { point = "BOTTOM",      relPoint = "BOTTOM", x = -300, y = 220 },
    -- Mikromenue und Taschenleiste des Spiels (6.9.1.0): seitdem Rahmen des
    -- Gestaltungsmodus (ui/actionbars.lua) - hier ihr Standardplatz, den
    -- auch das Layout im Bearbeitungsmodus bekommt (K.GAME_LAYOUT, `from`).
    -- 4 = Abstand zum Rand wie EDGE weiter unten.
    hud_micro       = { point = "BOTTOMLEFT",  relPoint = "BOTTOMLEFT", x = 4, y = 4 },
    hud_bags        = { point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -4, y = 4 },
}

--------------------------------------------------
-- Die Rahmen des Spiels
--------------------------------------------------
-- Seit 6.6.1.3 stellt die Einrichtung (ui/setup.lua) JEDEN Rahmen des
-- Spiels, den WeintCodex nicht ersetzt, selbst - Beta-Test: "Chatfenster
-- bleibt so, wie das vorherige UI es eingestellt hatte. WeintCodex soll
-- erstmal ALLES komplett einstellen." Grundlage ist die Vorlage des
-- Spiels; was hier nicht steht (Sprechkopf, Beute, Haltbarkeit, die
-- ersetzten Einheitenrahmen), bleibt auf deren Platz.
--
-- UNTEN MITTE, von unten nach oben (Hoehen in Einheiten, Knopfgroessen
-- aus ui/actionbars.lua, je 4 Einheiten Kachel ringsum):
--   4-14 Erfahrung · 18-58 Leiste 1 (40) · 66-102 Leiste 2 (36)
--   110-146 Leiste 3 (36) · 154-184 Haltungen links, Begleiter rechts
--   189-220 Spieler und Ziel, dazwischen Zauberbalken und Kombopunkte
-- RECHTS: Minikarte oben, darunter buendig die Questliste; am Rand
-- senkrecht Leiste 4 und 5 (liegen unter einer langen Questliste, wenn
-- beide an sind); unten die Taschenleiste.
-- LINKS: Chat unten (Infozeile darunter, Mikromenue ganz unten), Gruppe
-- darueber links neben dem Spieler, oben die Schadensanzeige.
-- Alle Masse sind gerechnet, nicht im Spiel gesehen - wer etwas
-- ueberlappen sieht, meldet es, und es wird hier korrigiert.
--
-- sys/idx: Namen aus Enum.EditModeSystem und dem Enum der Indizes des
-- Systems; set: Einstellungen nach Namen aus dessen Setting-Enum (nur
-- Schalter und Werte, die das Spiel roh speichert); from: Platz aus
-- K.LAYOUT; frames: wie der Rahmen im Spiel heisst (fuer die Pruefung).
local BAR1_Y, BAR2_Y, BAR3_Y, ROW_Y = 18, 66, 110, 154
local EDGE = 4            -- Abstand zum Bildschirmrand unten/rechts
local SIDE_W = 34 + 4     -- eine senkrechte Leiste samt Luft
-- Minikarte und Questliste schliessen rechts buendig ab (Beta-Test
-- 6.6.1.4: "zu weit eingerueckt" - bis dahin stand die Liste links neben
-- Leiste 4 und 5). Die Karte haengt 6 Einheiten innerhalb ihres Bereichs
-- (ui/minimap.lua, MM.PlaceMap), die Flaeche der Questliste ragt 8 ueber
-- die Liste hinaus (ui/questtracker.lua, Standard "padding").
local MINIMAP_X = -12
local MAP_INSET, TRACK_PAD = 6, 8
local TRACK_X = MINIMAP_X - MAP_INSET - TRACK_PAD   -- Flaeche endet, wo die Karte endet
-- Unter der Minikarte haengt im Beta-Client der Knopf "Issue Reporter"
-- samt Kaefer - bei -262 lag er auf der Questliste (Beta-Test 6.6.1.3).
local TRACK_Y = -305
-- Hoehe der Questliste (6.6.3.4, Beta-Test: "der Questbereich ragt bis
-- ganz nach unten - kann man den nicht auf eine Hoechstgroesse
-- einstellen?"). Vom Platz unter der Karte bis ueber den Tooltip-Platz
-- unten rechts (K.GAME_LAYOUT "tooltip", y = 240) - ein Tooltip darf beim
-- Zeigen darueber liegen.
-- Was nicht passt, blendet das Spiel selbst aus; verschieben (scrollen)
-- darf ein Addon die Liste nicht - sie traegt geschuetzte
-- Questgegenstand-Knoepfe.
K.TRACKER_BOTTOM = 300
function K.TrackerHeight()
    local ui = _G.UIParent
    local ok, h = pcall(function() return ui:GetHeight() end)
    h = ok and K.Plain(h) or nil
    if type(h) ~= "number" or h <= 0 then return nil end
    return math.floor(h + TRACK_Y - K.TRACKER_BOTTOM)
end
K.CHAT_SIZE = { w = 400, h = 160 }

K.GAME_LAYOUT = {
    { key = "bar1", label = "Aktionsleiste 1", sys = "ActionBar", idx = "MainBar",
      point = "BOTTOM", relPoint = "BOTTOM", x = 0, y = BAR1_Y,
      set = { HideBarArt = 1, HideBarScrolling = 1 }, frames = { "MainActionBar", "MainMenuBar" } },
    { key = "bar2", label = "Aktionsleiste 2", sys = "ActionBar", idx = "Bar2",
      point = "BOTTOM", relPoint = "BOTTOM", x = 0, y = BAR2_Y, frames = { "MultiBarBottomLeft" } },
    { key = "bar3", label = "Aktionsleiste 3", sys = "ActionBar", idx = "Bar3",
      point = "BOTTOM", relPoint = "BOTTOM", x = 0, y = BAR3_Y, frames = { "MultiBarBottomRight" } },
    { key = "bar4", label = "Aktionsleiste 4", sys = "ActionBar", idx = "RightBar1",
      point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -EDGE, y = 60,
      set = { Orientation = 1 }, frames = { "MultiBarRight" } },
    { key = "bar5", label = "Aktionsleiste 5", sys = "ActionBar", idx = "RightBar2",
      point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -(EDGE + SIDE_W), y = 60,
      set = { Orientation = 1 }, frames = { "MultiBarLeft" } },
    -- 1.0.1.5 (Bild im Gestaltungsmodus: "Leisten 4-8 nicht bearbeitbar"):
    -- Leiste 6 bis 8 fehlten hier - ohne Eintrag kein Platzhalter. Senkrecht
    -- links neben Leiste 5, wie im Spiel.
    { key = "bar6", label = "Aktionsleiste 6", sys = "ActionBar", idx = "ExtraBar1",
      point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -(EDGE + 2 * SIDE_W), y = 60,
      set = { Orientation = 1 }, frames = { "MultiBar5" } },
    { key = "bar7", label = "Aktionsleiste 7", sys = "ActionBar", idx = "ExtraBar2",
      point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -(EDGE + 3 * SIDE_W), y = 60,
      set = { Orientation = 1 }, frames = { "MultiBar6" } },
    { key = "bar8", label = "Aktionsleiste 8", sys = "ActionBar", idx = "ExtraBar3",
      point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -(EDGE + 4 * SIDE_W), y = 60,
      set = { Orientation = 1 }, frames = { "MultiBar7" } },
    { key = "stance", label = "Haltungsleiste", sys = "ActionBar", idx = "StanceBar",
      point = "BOTTOMRIGHT", relPoint = "BOTTOM", x = -4, y = ROW_Y, frames = { "StanceBar" } },
    { key = "possess", label = "Besessenheitsleiste", sys = "ActionBar", idx = "PossessActionBar",
      point = "BOTTOMRIGHT", relPoint = "BOTTOM", x = -4, y = ROW_Y, frames = { "PossessActionBar" } },
    { key = "pet", label = "Begleiterleiste", sys = "ActionBar", idx = "PetActionBar",
      point = "BOTTOMLEFT", relPoint = "BOTTOM", x = 4, y = ROW_Y, frames = { "PetActionBar" } },
    { key = "vehicle", label = "Fahrzeug verlassen", sys = "VehicleLeaveButton",
      point = "BOTTOM", relPoint = "BOTTOM", x = 0, y = ROW_Y, frames = { "MainMenuBarVehicleLeaveButton" } },
    { key = "extra", label = "Zusatzfähigkeit", sys = "ExtraAbilities",
      point = "BOTTOMLEFT", relPoint = "BOTTOM", x = AXIS + UF_W + 10, y = COCKPIT_Y + UF_H + 10,
      frames = { "ExtraAbilityContainer" } },
    -- ABKLINGZEITMANAGER wie eine WeakAura unter dem Charakter (Beta-Test
    -- 6.6.1.4: "etwas kleiner, nicht doppelte Informationen, Ausdauer-
    -- Buffs, Debuffs brauchen nicht angezeigt werden - einzig die
    -- Faehigkeiten oder deren Laufzeiten"). Die Symbole von "Wichtig" und
    -- "Hilfreich" zeigen selbst, wie lange ihre Wirkung noch laeuft; die
    -- Buffleisten des Spiels sind aus, die Buff-Symbole stehen seit
    -- 6.6.1.7 am Spielerrahmen (unten). Beide Symbolreihen auf 80 %.
    -- personal: der PLATZ kommt aus dem bisherigen Layout, wenn es einen
    -- nennt (ui/setup.lua, ES.KeepPersonal); Groesse und Sichtbarkeit
    -- stellt WeintCodex.
    -- display: Werte, wie der Bearbeitungsmodus sie anzeigt (Prozent);
    -- ui/setup.lua rechnet sie in den gespeicherten Wert um.
    -- enum: { Name des Enums, Eintrag } fuer Auswahllisten.
    { key = "essential", label = "Abklingzeiten: Wichtig", sys = "CooldownViewer", idx = "Essential", personal = true,
      point = "BOTTOM", relPoint = "BOTTOM", x = 0, y = 316, frames = { "EssentialCooldownViewer" },
      display = { IconSize = 80 } },
    { key = "utility", label = "Abklingzeiten: Hilfreich", sys = "CooldownViewer", idx = "Utility", personal = true,
      point = "BOTTOM", relPoint = "BOTTOM", x = 0, y = 396, frames = { "UtilityCooldownViewer" },
      display = { IconSize = 80 } },
    -- "Buffs" des Abklingzeitmanagers klein und mittig direkt ueber
    -- "Wichtig" (Wunsch mit Bild eines Jaegers: kleine Buffreihe ueber der
    -- grossen Reihe der Faehigkeiten, mittig unter dem Charakter; vorher,
    -- 6.6.1.7, rechts buendig ueber dem Spielerrahmen). "Hilfreich" rueckt
    -- dafuer eine Reihe hoeher. Gilt nur im Layout "WeintCodex" des
    -- Bearbeitungsmodus - ein eigenes Layout des Spielers bleibt.
    -- Welche Buffs, waehlt der Spieler im Fenster des Spiels - nur eigene,
    -- und das Spiel fuellt sie auch im Kampf. Nicht `personal`: der Platz
    -- ist Teil des Entwurfs, nicht aus einem frueheren Layout.
    { key = "bufficon", label = "Abklingzeiten: Buffs", sys = "CooldownViewer", idx = "BuffIcon",
      point = "BOTTOM", relPoint = "BOTTOM", x = 0, y = 362, frames = { "BuffIconCooldownViewer" },
      display = { IconSize = 60 },
      enum = { VisibleSetting = { "CooldownViewerVisibleSetting", "Always" } } },
    { key = "buffbar", label = "Abklingzeiten: Buffleisten", sys = "CooldownViewer", idx = "BuffBar", personal = true,
      point = "BOTTOMRIGHT", relPoint = "BOTTOM", x = -(AXIS + UF_W + 10), y = 316, frames = { "BuffBarCooldownViewer" },
      enum = { VisibleSetting = { "CooldownViewerVisibleSetting", "Hidden" } } },
    { key = "encounter", label = "Begegnungsleiste", sys = "EncounterBar",
      point = "TOP", relPoint = "TOP", x = 0, y = -170, frames = { "EncounterBar" } },

    { key = "minimap", label = "Minikarte", sys = "Minimap",
      point = "TOPRIGHT", relPoint = "TOPRIGHT", x = MINIMAP_X, y = -12, frames = { "MinimapCluster" } },
    -- Die Buff-Anzeige des Spiels bleibt oben rechts: ueber dem Spieler
    -- zeigte sie jeden fremden Buff (Beta-Test 6.6.1.6: "sieht scheisse
    -- aus, saemtliche Buffs von anderen - unnoetig"). Am Spieler stehen
    -- stattdessen nur ausgewaehlte eigene, siehe "bufficon".
    { key = "buffs", label = "Buffs", sys = "AuraFrame", idx = "BuffFrame",
      point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -270, y = -12, frames = { "BuffFrame" } },
    { key = "debuffs", label = "Debuffs", sys = "AuraFrame", idx = "DebuffFrame",
      point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -270, y = -110, frames = { "DebuffFrame" } },
    { key = "tracker", label = "Questliste", sys = "ObjectiveTracker",
      point = "TOPRIGHT", relPoint = "TOPRIGHT", x = TRACK_X, y = TRACK_Y, frames = { "ObjectiveTrackerFrame" },
      display = { Height = K.TrackerHeight }, clamp = true },
    { key = "boss", label = "Bossrahmen", sys = "UnitFrame", idx = "Boss",
      point = "TOPRIGHT", relPoint = "TOPRIGHT", x = TRACK_X - 270, y = TRACK_Y, frames = { "BossTargetFrameContainer" } },
    { key = "arena", label = "Arenarahmen", sys = "UnitFrame", idx = "Arena",
      point = "TOPRIGHT", relPoint = "TOPRIGHT", x = TRACK_X - 270, y = TRACK_Y, frames = { "CompactArenaFrame", "ArenaEnemyFramesContainer" } },
    { key = "tooltip", label = "Tooltip", sys = "HudTooltip",
      point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = TRACK_X, y = 240, frames = { "GameTooltipDefaultContainer" } },
    { key = "bags", label = "Taschenleiste", sys = "Bags", from = "hud_bags", frames = { "BagsBar" } },

    { key = "micro", label = "Mikromenü", sys = "MicroMenu", from = "hud_micro", frames = { "MicroMenuContainer", "MicroMenu" } },
    { key = "chat", label = "Chat", sys = "ChatFrame",
      point = "BOTTOMLEFT", relPoint = "BOTTOMLEFT", x = 14, y = 72, frames = { "ChatFrame1" },
      set = { WidthHundreds = math.floor(K.CHAT_SIZE.w / 100), WidthTensAndOnes = K.CHAT_SIZE.w % 100,
              HeightHundreds = math.floor(K.CHAT_SIZE.h / 100), HeightTensAndOnes = K.CHAT_SIZE.h % 100 } },
    -- Gruppe schlachtzugsartig (nur die zeigen HoTs), ohne Blizzards
    -- Linien - den Rand zeichnet WeintCodex (ui/gamegroup.lua).
    { key = "party", label = "Gruppe", sys = "UnitFrame", idx = "Party", from = "gf_party",
      set = { UseRaidStylePartyFrames = 1, DisplayBorder = 0 }, frames = { "CompactPartyFrame", "PartyFrame" } },
    { key = "raid", label = "Schlachtzug", sys = "UnitFrame", idx = "Raid", from = "gf_raid",
      set = { DisplayBorder = 0 }, frames = { "CompactRaidFrameContainer" } },
}

--------------------------------------------------
-- Design "Konsole" (1.0.7.44)
--------------------------------------------------
-- Wunsch: "als viertes Design so, wie Spartan UI es macht" (Bild: Leisten
-- links und rechts in Platten, die Minikarte in einem Ring in der Mitte
-- unten). Verhalten angelehnt, eigener Entwurf. Nur diese Plaetze weichen
-- ab; alles andere bleibt wie oben. Die Platten zeichnet ui/console.lua um
-- die echten Leisten, der Ring liegt um die echte Karte.
--   UNTEN, Mitte: Karte (bis 200) im Ring, Ring +-118 um die Mittelachse.
--   LINKS: Erfahrung 3-13, Leiste 1 16-56, Leiste 2 62-98, Haltungen 104.
--   RECHTS: Leiste 3 16-52, Leiste 6 58-92, Begleiter 98.
--   Cockpit 45 hoeher (ueber dem Ring), Chat ueber die linke Platte,
--   Mikromenue und Taschenleiste nach oben rechts (die Karte ist unten).
K.CONSOLE_RING = 150   -- Spieler/Ziel stehen so weit neben der Mitte
K.CONSOLE_MAP = 160    -- Karte in der Fassung (Bild: Halbmesser 83)
K.CONSOLE_XP = { w = 430, h = 8 }
K.CONSOLE_UF_W = 170    -- Breite Spieler/Ziel in der Konsole (ab Werk 200)
K.CONSOLE_UF_H, K.CONSOLE_UF_P = 24, 5  -- Leben/Kraft in der Konsole (ab Werk 24/6)
local CX, CY = 359, 0   -- Mitte der Leisten links/rechts
local PY = 132          -- Unterkante Spieler/Ziel
-- Groesse/Reihen je Leiste (Index wie ui/actionbars.lua).
K.CONSOLE_BARS = {
    [1] = { size = 34, perRow = 12 }, [2] = { size = 34, perRow = 12 },
    [3] = { size = 34, perRow = 12 }, [6] = { size = 34, perRow = 12 },
    [4] = { size = 28, perRow = 3 },  [5] = { size = 28, perRow = 3 },
}
function K.ConsoleBar(i)
    if K.LookKey() ~= "konsole" then return nil end
    return K.CONSOLE_BARS[i]
end
K.LOOK_LAYOUT = {
    konsole = {
        -- eigene Rahmen
        xpbar        = { point = "BOTTOM", relPoint = "BOTTOM", x = -CX, y = 8 },
        hud_micro    = { point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -4, y = -4 },
        hud_bags     = { point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -4, y = -40 },
        uf_player    = { point = "BOTTOMRIGHT", relPoint = "BOTTOM", x = -K.CONSOLE_RING, y = PY },
        uf_target    = { point = "BOTTOMLEFT",  relPoint = "BOTTOM", x = K.CONSOLE_RING,  y = PY },
        uf_targettarget = { point = "TOPLEFT",  relPoint = "BOTTOM", x = K.CONSOLE_RING + K.CONSOLE_UF_W + 6, y = PY + UF_H },
        uf_focus     = { point = "BOTTOMRIGHT", relPoint = "BOTTOM", x = -(K.CONSOLE_RING + K.CONSOLE_UF_W + 6), y = PY + UF_H + 6 },
        uf_pet       = { point = "TOPRIGHT",    relPoint = "BOTTOM", x = -(K.CONSOLE_RING + K.CONSOLE_UF_W + 6), y = PY + UF_H },
        uf_pvp       = { point = "BOTTOMRIGHT", relPoint = "BOTTOM", x = -K.CONSOLE_RING - 2, y = PY + UF_H + 2 },
        -- Spiel: zwei Reihen je Seite, die Seitenleisten als Kaesten aussen
        bar1    = { point = "BOTTOM", relPoint = "BOTTOM", x = -CX, y = 62 },
        bar2    = { point = "BOTTOM", relPoint = "BOTTOM", x = -CX, y = 20 },
        bar3    = { point = "BOTTOM", relPoint = "BOTTOM", x = CX,  y = 62 },
        bar6    = { point = "BOTTOM", relPoint = "BOTTOM", x = CX,  y = 20 },
        bar5    = { point = "BOTTOMLEFT",  relPoint = "BOTTOMLEFT",  x = 8,  y = 8 },
        bar4    = { point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -8, y = 8 },
        stance  = { point = "BOTTOM", relPoint = "BOTTOM", x = -300, y = 128 },
        possess = { point = "BOTTOM", relPoint = "BOTTOM", x = -300, y = 128 },
        pet     = { point = "BOTTOM", relPoint = "BOTTOM", x = 300,  y = 128 },
        vehicle = { point = "BOTTOM", relPoint = "BOTTOM", x = 0, y = 214 },
        chat    = { point = "BOTTOMLEFT", relPoint = "BOTTOMLEFT", x = 14, y = 214 },
    },
}
-- Was in der Mitte ueber Leisten und Karte steht, rueckt im Ganzen hoeher.
K.LOOK_SHIFT = {
    konsole = { dy = 45, keys = {
        uf_combo = true, uf_playercast = true, procs = true, cooldowns = true, gcd = true, swing = true,
        druidmana = true, trinketbar = true, consumables = true, paladinbuffs = true,
        extra = true, essential = true, utility = true, bufficon = true, buffbar = true } },
}
function K.LookKey()
    local ok, v = pcall(function() return K.Get("general", "look") end)
    return ok and v or nil
end
-- Platz eines Rahmens im gewaehlten Design: eigener Eintrag, sonst der
-- Grundplatz (p) versetzt, sonst nil (= Grundplatz).
function K.LookPlace(key, p)
    local look = K.LookKey()
    local t = look and K.LOOK_LAYOUT[look]
    if t and t[key] then return t[key] end
    local sh = look and K.LOOK_SHIFT[look]
    if sh and sh.keys[key] and p then
        return { point = p.point, relPoint = p.relPoint, rel = p.rel, x = p.x, y = p.y + sh.dy, set = p.set }
    end
    return nil
end

--------------------------------------------------
-- Breitbild (6.29.10.0)
--------------------------------------------------
-- Die Hoehe ist mit Skalierung 1 immer 768 Einheiten (ui/setup.lua); die
-- BREITE folgt dem Seitenverhaeltnis: 1365 auf 16:9, 1835 auf 21:9
-- (3440 x 1440), 2731 auf 32:9. Alles an der Mitte (Cockpit, Leisten)
-- bleibt davon unberuehrt - was am linken oder rechten Rand haengt (Chat,
-- Minikarte, Questliste, Schadensanzeige, Taschen), stuende auf einem
-- breiten Bildschirm am Rand des Blickfelds, weit weg vom Geschehen.
-- Wie es grosse UIs halten: diese Rahmen ruecken in einen mittigen
-- Bereich im gewaehlten Verhaeltnis ("wideArea": 16:9, 21:9 oder "edge" =
-- bis an den Rand). Auf 16:9 und schmaler ist der Versatz 0.
K.WIDE_AREAS = {
    { value = "169",  text = "Mittig in 16:9",  ratio = 16 / 9 },
    { value = "219",  text = "Mittig in 21:9",  ratio = 3440 / 1440 },   -- "21:9" ist 43:18
    { value = "edge", text = "Bis an den Rand" },
}

-- 1.0.5.18 (Spieler im Fenstermodus: "Dein Bildschirm ist breiter oder
-- schmaler als beim Einrichten" bei jeder Fenstergroesse): im Fenster gibt
-- es keinen breiten Bildschirm, nur ein Fenster beliebiger Form - dort
-- ruecken die Rahmen NIE ein (Versatz 0), egal wie breit das Fenster ist.
-- Fenster: gxWindow = 1 ohne gxMaximize = 1 (aelterer Client) oder
-- gxMaximize = 0 ohne gxWindow (neuerer). Sagt der Client nichts: wie bisher.
function K.Windowed()
    local get = _G.GetCVar
    if type(get) ~= "function" then return false end
    local okW, win = pcall(get, "gxWindow")
    local okM, max = pcall(get, "gxMaximize")
    win = okW and K.Plain(win) or nil
    max = okM and K.Plain(max) or nil
    if win ~= nil then return tostring(win) == "1" and tostring(max) ~= "1" end
    if max ~= nil then return tostring(max) == "0" end
    return false
end

-- Wie weit Rahmen am linken/rechten Rand nach innen ruecken (Einheiten).
function K.WideInset(w, h)
    if K.Windowed() then return 0 end
    if not (w and h) then
        local ui = _G.UIParent
        local ok, a, b = pcall(function() return ui:GetWidth(), ui:GetHeight() end)
        if not ok then return 0 end
        w, h = K.Plain(a), K.Plain(b)
    end
    if type(w) ~= "number" or type(h) ~= "number" or h <= 0 then return 0 end
    local choice = K.Get and K.Get("general", "wideArea") or nil
    local ratio = 16 / 9
    for _, e in ipairs(K.WIDE_AREAS) do
        if e.value == choice then ratio = e.ratio end
    end
    if not ratio then return 0 end
    return math.max(0, math.floor((w - h * ratio) / 2))
end

-- Versatz fuer einen Platz am Bildschirm: nur am Rand von UIParent.
function K.WideShift(relPoint, rel)
    if rel or type(relPoint) ~= "string" then return 0 end
    if relPoint:find("LEFT") then return K.WideInset() end
    if relPoint:find("RIGHT") then return -K.WideInset() end
    return 0
end

-- Eine frische Kopie: wer sie veraendert (weitere Fenster der
-- Schadensanzeige versetzt), veraendert nicht die Tabelle.
function K.Layout(key, dx, dy)
    local p = K.LAYOUT[key]
    assert(p, "UIKit.Layout: unbekannter Rahmen '" .. tostring(key) .. "'")
    p = K.LookPlace(key, p) or p
    -- `rel` mitgeben (fehlte bis 6.27.0.7: der Platz an der Minikarte galt
    -- nie, das Flüstern-Symbol stand unten links am Bildschirm).
    return { point = p.point, relPoint = p.relPoint, rel = p.rel,
             x = p.x + K.WideShift(p.relPoint, p.rel) + (dx or 0), y = p.y + (dy or 0) }
end
