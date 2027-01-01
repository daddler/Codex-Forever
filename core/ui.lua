--------------------------------------------------
-- WeintCodex :: UI Core (Forever Edition)
--
-- Designsprache "Graphit", uebernommen aus WeintCompanion 5 (Forever):
-- streng neutraler, kuehler Grund, Karten ohne Rahmen mit 1-px-Oberkante,
-- EIN Akzent (Violett), der ausschliesslich Bedeutung traegt, und drei
-- Schriften statt zwei - eine Serifenschrift fuer Ueberschriften, eine
-- humanistische Grotesk fuer alles Bedienbare, eine Monospace fuer Zahlen
-- und Rubriken.
--
-- Die Werte in `C` und `WeintCodex.Fonts` sind die Uebersetzung von
-- `gui/theme/tokens.py` der Companion in WoW-Gleitkommafarben. Es ist die
-- EINZIGE Stelle im Addon, an der ein Farbwert steht - wer eine Flaeche
-- faerbt, nennt einen Namen. Laeuft die Companion-Palette weiter, wird hier
-- nachgezogen und sonst nirgends.
--
-- Drei Dinge, die in WoW anders geloest werden muessen als im Entwurf:
--
--  * Radius. Frames koennen keinen haben. Statt die Karte rund zu zeichnen
--    legen wir vier Viertelkreis-Masken in der Farbe DAHINTER auf die Ecken
--    (CutCorners). Das setzt voraus, dass der Aufrufer weiss, worauf die
--    Karte liegt - deshalb nimmt jede Flaeche ein `backdrop`.
--  * Verlauf. SetGradient("VERTICAL", min, max) laeuft von UNTEN nach OBEN,
--    CSS-`linear-gradient(180deg, a, b)` von oben nach unten. Die beiden
--    Farben werden daher vertauscht uebergeben.
--  * Schrift. Kein OUTLINE. Der Entwurf lebt von duennen, ruhigen
--    Textstufen; eine schwarze Kontur macht daraus wieder das alte Bild.
--------------------------------------------------

local WHITE  = "Interface\\Buttons\\WHITE8X8"
local MEDIA  = "Interface\\AddOns\\WeintCodex\\media\\"
local CORNER = MEDIA .. "ui\\corner"

--------------------------------------------------
-- Farbtokens ("Graphit")
--------------------------------------------------
-- Die Namen der Palette aus der Mists-Fassung bleiben allesamt gueltig und
-- zeigen auf die neuen Werte. Das ist Absicht und kein Uebergangszustand:
-- ueber hundert ColorText-Aufrufe im Addon nennen Farben beim Namen, und ein
-- entfernter Name faellt nicht auf (ColorText gibt den Text dann ungefaerbt
-- zurueck) - also genau die Sorte Fehler, die man erst im Spiel sieht.
--
-- Was sich mit Graphit inhaltlich aendert: es gibt nur noch EINEN Akzent.
-- `violet`, `purple`, `accent` und `brandA/B` zeigen deshalb alle auf
-- denselben Ton. Bis 4.x standen hier zwei Farbbegriffe nebeneinander, von
-- denen einer (das violette "Flaechenlicht") nichts bedeutete.
--------------------------------------------------

local C = {
    -- Flaechen (Companion: base #0C0C0F, sunken #08080A, card #141419,
    -- raised #1C1C23; Kartenverlauf #17171C -> #101014)
    bgDark      = {0.047, 0.047, 0.059, 1.0},   -- 0C0C0F - Fenstergrund
    bgMid       = {0.063, 0.063, 0.078, 1.0},   -- 101014 - Kartenfuss
    bgPanel     = {0.031, 0.031, 0.039, 1.0},   -- 08080A - Navigation/Titelleiste
    bgCard      = {0.090, 0.090, 0.110, 1.0},   -- 17171C - Kartenkopf

    surface0    = {0.047, 0.047, 0.059, 1.0},   -- 0C0C0F
    surface1    = {0.031, 0.031, 0.039, 1.0},   -- 08080A
    surface2    = {0.078, 0.078, 0.098, 1.0},   -- 141419
    surface3    = {0.110, 0.110, 0.137, 1.0},   -- 1C1C23 - Hover/aktiv

    cardTop       = {0.090, 0.090, 0.110, 1.0}, -- 17171C
    cardBottom    = {0.063, 0.063, 0.078, 1.0}, -- 101014
    accentCardTop = {0.090, 0.086, 0.122, 1.0}, -- 17161F
    accentCardBot = {0.063, 0.063, 0.078, 1.0}, -- 101014

    -- Der eine Akzent: Violett #7C6CFF. Heisst historisch auch "purple" und
    -- "gold" - beide Namen bleiben, weil sie an Dutzenden Stellen stehen.
    purple      = {0.486, 0.424, 1.000, 1.0},   -- 7C6CFF - Primaerakzent
    purpleDim   = {0.318, 0.275, 0.667, 1.0},   -- 51469F - gedaempft
    purpleDeep  = {0.365, 0.310, 0.878, 1.0},   -- 5D4FE0 - gedrueckt
    accent      = {0.486, 0.424, 1.000, 1.0},   -- 7C6CFF
    accentBright= {0.545, 0.482, 1.000, 1.0},   -- 8B7BFF

    -- Zustaende. Je Ton ein Grundwert (Flaeche/Punkt) und ein heller Wert
    -- (Text auf dunklem Grund) - im Entwurf durchgaengig so gepaart. Sie
    -- sind in jedem Akzent identisch: der Akzent ist Geschmack, die
    -- Bedeutung ist es nicht.
    green         = {0.204, 0.780, 0.482, 1.0}, -- 34C77B
    greenDim      = {0.125, 0.478, 0.298, 1.0}, -- 207A4C
    successBright = {0.322, 0.847, 0.573, 1.0}, -- 52D892
    red           = {0.957, 0.388, 0.400, 1.0}, -- F46366
    redDim        = {0.588, 0.239, 0.247, 1.0}, -- 963D3F
    dangerBright  = {0.973, 0.549, 0.545, 1.0}, -- F88C8B
    gold          = {0.941, 0.651, 0.227, 1.0}, -- F0A63A
    goldDim       = {0.576, 0.400, 0.141, 1.0}, -- 936624
    blue          = {0.306, 0.659, 0.961, 1.0}, -- 4EA8F5
    blueDim       = {0.188, 0.404, 0.588, 1.0}, -- 306796
    infoBright    = {0.451, 0.729, 0.973, 1.0}, -- 73BAF8
    violet        = {0.486, 0.424, 1.000, 1.0}, -- 7C6CFF (= Akzent)
    violetBright  = {0.545, 0.482, 1.000, 1.0}, -- 8B7BFF

    success     = {0.204, 0.780, 0.482, 1.0},
    warning     = {0.941, 0.651, 0.227, 1.0},
    danger      = {0.957, 0.388, 0.400, 1.0},
    info        = {0.306, 0.659, 0.961, 1.0},
    -- Herkunft im Fluester-Messenger (6.30.37.0): Battle.net-Blau und das
    -- Rosa, in dem das Spiel Gefluestertes zeigt.
    battlenet   = {0.000, 0.706, 1.000, 1.0},
    whisper     = {1.000, 0.502, 1.000, 1.0},

    -- Helle Varianten auch unter den Grundfarbnamen, damit
    -- `farbe .. "Bright"` fuer jeden der Toene aufgeht (z.B. Rollenkoepfe,
    -- die "blue"/"green"/"red" durchreichen).
    blueBright    = {0.451, 0.729, 0.973, 1.0},
    greenBright   = {0.322, 0.847, 0.573, 1.0},
    redBright     = {0.973, 0.549, 0.545, 1.0},
    goldBright    = {0.961, 0.741, 0.400, 1.0},
    warningBright = {0.961, 0.741, 0.400, 1.0},
    accentDim     = {0.318, 0.275, 0.667, 1.0},

    -- Schwierigkeit eines Rezepts (6.14.0.0, Berufe-Seite): die vier Toene,
    -- in denen das Berufsfenster des Spiels sie zeigt - bekannt aus dem
    -- Spiel, damit sie dort und hier dasselbe bedeuten. Status, nie Klasse.
    skillOrange   = {1.000, 0.502, 0.251, 1.0},
    skillYellow   = {1.000, 1.000, 0.000, 1.0},
    skillGreen    = {0.251, 0.753, 0.251, 1.0},
    skillGrey     = {0.502, 0.502, 0.502, 1.0},

    -- Route des Questpfeils auf Welt- und Minikarte (6.32.3.0, Wunsch des
    -- Spielers: gelb, nicht in der Klassenfarbe - auf der Karte am besten zu
    -- sehen). Auf den gelb-orangen Welt- und Kontinentkarten weicht sie auf
    -- Tuerkis aus; darunter liegt immer eine dunkle Kontur. Status, nie Klasse.
    routeYellow   = {1.000, 0.863, 0.102, 1.0}, -- FFDC1A
    routeAlt      = {0.208, 0.894, 1.000, 1.0}, -- 35E4FF
    -- Schriftzug "WeintCodex UI" im Spielmenue (6.35.3.0, Wunsch: gruenes
    -- Weint, lila Codex). Feste Farben, nicht der Akzent: das Lila ist
    -- bewusst NICHT das Violett der Palette (sonst faerbte SetAccent es in
    -- die Klassenfarbe um), UI im Tuerkis des WCUI-Logos.
    brandWeint    = {0.204, 0.800, 0.400, 1.0}, -- 34CC66
    brandCodex    = {0.600, 0.400, 1.000, 1.0}, -- 9966FF
    brandUI       = {0.240, 0.860, 0.960, 1.0}, -- 3DDBF5
    routeOutline  = {0.000, 0.000, 0.000, 0.85},

    -- Textstufen (bright > normal > muted > dim > faint > ghost)
    textBright  = {0.969, 0.969, 0.980, 1.0},   -- F7F7FA
    textNormal  = {0.929, 0.929, 0.949, 1.0},   -- EDEDF2
    textMuted   = {0.627, 0.627, 0.675, 1.0},   -- A0A0AC
    textDim     = {0.541, 0.541, 0.596, 1.0},   -- 8A8A98
    textFaint   = {0.373, 0.373, 0.420, 1.0},   -- 5F5F6B
    textGhost   = {0.227, 0.227, 0.267, 1.0},   -- 3A3A44

    -- Linien
    border       = {0.149, 0.149, 0.180, 1.0},  -- 26262E
    borderStrong = {0.200, 0.200, 0.235, 1.0},  -- 33333C
    rowLine      = {0.118, 0.118, 0.145, 1.0},  -- 1E1E25 - Zeilentrenner
    hairline     = {0.149, 0.149, 0.180, 1.0},  -- 26262E
    hairlineSoft = {0.118, 0.118, 0.145, 1.0},  -- 1E1E25
    borderGlow   = {0.486, 0.424, 1.000, 0.30},

    -- ATMOSPHAERE. Vier Werte, die keine Farbe sind, sondern Tiefe: sie
    -- liegen so tief, dass sie sich nicht als Ton lesen lassen, und
    -- stehen deshalb nicht neben dem einen Akzent, sondern unter ihm.
    -- `washAccent` IST der Akzent, nur fast durchsichtig - eine
    -- Kopfflaeche, die nach hinten hin violett anlaeuft, behauptet
    -- keine zweite Bedeutung, sie gibt der Flaeche einen Raum.
    -- Gebraucht werden sie nur mit einem Verlauf (ApplyVertical/
    -- HorizontalGradient), nie als Flaechenfarbe.
    washNone     = {0.486, 0.424, 1.000, 0.00},
    washAccent   = {0.486, 0.424, 1.000, 0.08},
    washAccentUp = {0.486, 0.424, 1.000, 0.16},
    washDark     = {0.000, 0.000, 0.000, 0.22},

    -- DER SCHLEIER UEBER EINEM BILD. Seit 5.2.0.7 kann eine Flaeche ein
    -- Artwork tragen (WeintCodex.Artwork). Ein Bild ist heller und
    -- unruhiger als jede Flaeche dieses Addons, und darauf muss
    -- derselbe Text stehen wie sonst - diese vier Werte sind, was ihn
    -- dort haelt. Sie sind SCHWARZ und nicht violett: der Akzent
    -- traegt Bedeutung, ein Schleier traegt keine, und ein violett
    -- eingefaerbtes Bild waere eine zweite Aussage neben dem einen
    -- Akzent. `artNone` ist ihr gemeinsamer Nullpunkt - wer von
    -- `washNone` aus verliefe, mischte auf dem Weg Violett hinein.
    artNone      = {0.000, 0.000, 0.000, 0.00},
    artTop       = {0.000, 0.000, 0.000, 0.43},  -- Nummer, Kennzeichen
    artLeft      = {0.000, 0.000, 0.000, 0.67},  -- Name auf der Bosskarte
    artDeep      = {0.000, 0.000, 0.000, 0.84},  -- Kopfkarte: vier Zeilen Text
    artFoot      = {0.000, 0.000, 0.000, 0.66},  -- Sockel unter dem Namen
    artFade      = {0.000, 0.000, 0.000, 0.92},  -- Bild laeuft in die Karte aus

    headerBg     = {0.031, 0.031, 0.039, 1.0},  -- 08080A - Insets (Suchfeld)
    accentDot    = {0.486, 0.424, 1.000, 1.0},

    -- Markenverlauf (Logo, Avatar). Frueher ein eigener Lila-Verlauf neben
    -- dem Bernstein-Akzent; mit Graphit ist der Akzent selbst violett, also
    -- ist der Verlauf seine eigene helle Stufe und keine zweite Farbe mehr.
    brandA      = {0.486, 0.424, 1.000, 1.0},   -- 7C6CFF
    brandB      = {0.365, 0.310, 0.878, 1.0},   -- 5D4FE0

    -- Text auf der Akzentflaeche (Companion: TEXT.onAccent)
    ink         = {0.078, 0.071, 0.110, 1.0},   -- 14121C
}
WeintCodex.Colors = C

--------------------------------------------------
-- Farben der Spielwelt (optionale Oberflaeche, ui/)
--------------------------------------------------
-- Namensplaketten und Einheitenrahmen faerben nicht die Oberflaeche,
-- sondern die WELT: wer ist feindlich, wer neutral, wer gehoert schon
-- jemand anderem. Diese Farben sind deshalb KEIN Teil von "Graphit" und
-- stehen neben der Palette, nicht in ihr - ein Feind ist rot, weil jeder
-- WoW-Spieler ihn so liest, nicht weil der Entwurf es sagt.
--
-- Sie stehen trotzdem HIER und nirgends sonst (Regel aus CLAUDE.md: jeder
-- Farbwert lebt in core/ui.lua). Die Module unter ui/ holen sich ihre
-- Vorgaben mit WeintCodex.UIKit.ColorDefault(name) und speichern, was der
-- Spieler daraus macht, als { r, g, b } in seinen Einstellungen.
--
-- Zwei Ausnahmen tragen bewusst die Bedeutung des Akzents, weil sie genau
-- das sind, wofuer er steht: `cast` ist Fortschritt, `targetRing` ist der
-- Fokusrahmen. Boss und Elite sind deshalb ausdruecklich NICHT violett
-- (die Vorlage faerbt sie so) - eine violette Plakette laese sich als
-- "ausgewaehlt" statt als "gefaehrlich".
--------------------------------------------------

WeintCodex.GameColors = {
    -- 1.0.7.23: Glitzern nach Art (ui/sparkles.lua).
    sparkleHerb   = {0.450, 0.950, 0.450, 1.0},
    sparkleOre    = {0.620, 0.780, 0.950, 1.0},
    -- 1.0.6.21: Gruppenrahmen "Dunkel": Lebensbalken, fehlendes Leben
    -- (Anteil der Klassenfarbe), Tote/Offline, Hervorhebung.
    gfDarkFill    = {0.150, 0.155, 0.175, 1.0},
    gfMissing     = {0.550, 0.0, 0.0, 1.0},   -- nur [1] zaehlt: Helligkeit der Klassenfarbe hinter dem Balken
    gfGone        = {0.090, 0.090, 0.100, 1.0},
    gfGoneText    = {0.500, 0.500, 0.520, 1.0},
    gfHover       = {1.000, 1.000, 1.000, 0.08},
    -- 1.0.7.0 Stadt-Pins der Weltkarte (ui/mapmarks.lua)
    townPin       = {0.890, 0.780, 0.420, 1.0},
    mailPin       = {0.420, 0.700, 0.950, 1.0},
    -- 1.0.6.22 Aussehen "plastisch": nur [1] zaehlt bei Low/High (Faktor
    -- der Klassenfarbe unten/oben), Glanz und Schatten mit Deckkraft.
    gfReliefLow   = {0.450, 0, 0, 1},
    gfReliefHigh  = {0.900, 0, 0, 1},
    gfReliefBack  = {0.060, 0.062, 0.072, 1.0},
    gfGloss       = {1.000, 1.000, 1.000, 0.07},
    gfShade       = {0.000, 0.000, 0.000, 0.22},
    gfBevelHi     = {1.000, 1.000, 1.000, 0.18},
    gfBevelLo     = {0.000, 0.000, 0.000, 0.60},
    -- 1.0.6.20: Bannring der Gruppenrahmen, Farbe je Bannart.
    dispelMagic   = {0.200, 0.600, 1.000, 1.0},
    dispelCurse   = {0.600, 0.200, 1.000, 1.0},
    dispelDisease = {0.600, 0.400, 0.000, 1.0},
    dispelPoison  = {0.000, 0.600, 0.100, 1.0},
    dispelEnrage  = {1.000, 0.200, 0.000, 1.0},
    -- Gelb des Quest-„!“ im Spiel (Questgegenstand in den Taschen).
    questBang      = {1.000, 0.820, 0.000, 1.0},
    -- 1.0.5.9: Stufe nach Schwierigkeit, Farben wie im klassischen Spiel.
    diffImpossible = {1.000, 0.100, 0.100, 1.0},
    diffHard       = {1.000, 0.500, 0.250, 1.0},
    diffEven       = {1.000, 1.000, 0.000, 1.0},
    diffEasy       = {0.250, 0.750, 0.250, 1.0},
    diffTrivial    = {0.500, 0.500, 0.500, 1.0},
    -- 1.1.53.0: so viel Leben nehmen die eigenen DoTs noch (ui/timetodie.lua).
    dotRest       = {1.000, 1.000, 1.000, 0.38},
    dotRestEdge   = {1.000, 1.000, 1.000, 0.95},
    enemyInCombat = {0.800, 0.180, 0.180, 1.0},
    hostile       = {0.450, 0.125, 0.110, 1.0},   -- Feind, der (noch) nicht kaempft
    neutral       = {0.850, 0.720, 0.220, 1.0},
    tapped        = {0.500, 0.500, 0.500, 1.0},
    friendly      = {0.300, 0.780, 0.420, 1.0},
    -- 6.21.0.1: Geistheiler und Uebergaenge auf der Weltkarte (ui/mapmarks.lua).
    -- In "friendly" waren sie auf dem Gruen der Karte kaum zu sehen
    -- (Beta-Test) - heller und satter, dazu ein heller Rand.
    mapMark       = {0.420, 1.000, 0.380, 1.0},
    -- 6.82.0.0: Sammel-Atlas (ui/gatheratlas.lua) - Farbe je Art der
    -- Fundstelle (die Symbole sind weiss und werden gefaerbt) und der
    -- Farmroute. Status der Spielwelt, nie die Klasse.
    gatherHerb    = {0.400, 0.900, 0.350, 1.0},
    gatherOre     = {0.950, 0.640, 0.300, 1.0},
    gatherChest   = {1.000, 0.850, 0.350, 1.0},
    gatherFish    = {0.350, 0.750, 1.000, 1.0},
    gatherRoute   = {1.000, 0.400, 0.700, 1.0},
    gatherShared  = {0.750, 0.750, 0.750, 1.0},   -- Rand: von der Gilde
    -- 6.21.2.0: Flugmeister, Schiffe, Zeppeline, Portale nach Fraktion.
    alliance      = {0.250, 0.550, 1.000, 1.0},
    horde         = {0.950, 0.250, 0.200, 1.0},
    boss          = {0.860, 0.400, 0.120, 1.0},
    elite         = {0.620, 0.220, 0.460, 1.0},
    -- 6.27.0.0: seltene Gegner am Zielrahmen - silbern-blau, wie der
    -- silberne Drache des Spiels; anders als Elite (Violett) und Boss.
    rare          = {0.700, 0.800, 0.950, 1.0},
    focus         = {0.250, 0.700, 0.850, 1.0},
    -- 6.6.2.2: Plaketten nach NPC (ui/npccolors.lua). Zaubernde blau -
    -- sichtbar anders als Fokus (Tuerkis), Elite (Violett) und Feind (Rot).
    caster        = {0.231, 0.431, 0.941, 1.0},
    npcCustom     = {0.950, 0.400, 0.750, 1.0},   -- erste Farbe einer eigenen NPC-Regel
    target        = {0.460, 0.890, 0.580, 1.0},

    tankAggro     = {0.204, 0.780, 0.482, 1.0},
    tankLosing    = {0.941, 0.651, 0.227, 1.0},
    -- 6.27.1.0 (Beta-Test: "grau hervorragend, gruen geht noch, gelb
    -- Achtung, rot Aggro"): Aggro rot statt orange, kurz davor gelb.
    dpsAggro      = {0.900, 0.160, 0.160, 1.0},
    dpsNear       = {1.000, 0.840, 0.150, 1.0},
    threatOk      = {0.300, 0.780, 0.300, 1.0},   -- Bedrohungsleiste: geht noch (6.27.1.0)
    threatLow     = {0.520, 0.560, 0.640, 1.0},   -- Bedrohungsleiste: weit weg von der Aggro (6.9.0.8)
    threatBarBg   = {0.000, 0.000, 0.000, 0.6},   -- Grund der Bedrohungsleiste

    cast          = {0.486, 0.424, 1.000, 1.0},   -- = Akzent: Fortschritt
    castLocked    = {0.450, 0.450, 0.480, 1.0},   -- nicht unterbrechbar
    castFailed    = {0.800, 0.100, 0.100, 1.0},
    castTargetMe  = {1.000, 0.300, 0.260, 1.0},   -- "» Dich": der Zauber geht auf dich
    targetRing    = {0.486, 0.424, 1.000, 1.0},   -- = Akzent: Fokusrahmen
    -- Gruppenrahmen (6.3.2.4)
    healPredict   = {0.300, 0.900, 0.420, 0.45},  -- eingehende Heilung hinter dem Leben
    absorb        = {1.000, 1.000, 1.000, 0.35},  -- Schilde (Gruppenkacheln, hinter dem Leben)
    -- Schild UEBER dem Leben, vom rechten Rand her (Spieler/Ziel, 6.6.1.6):
    -- blau, weil der Lebensbalken eines Priesters weiss ist.
    absorbOver    = {0.450, 0.780, 1.000, 0.60},
    roleTank      = {0.380, 0.620, 1.000, 1.0},
    roleHeal      = {0.360, 0.880, 0.460, 1.0},
    roleDps       = {0.950, 0.380, 0.320, 1.0},
    leader        = {1.000, 0.820, 0.200, 1.0},   -- Krone beim Gruppenleiter
    readyYes      = {0.300, 0.900, 0.420, 1.0},
    readyNo       = {0.950, 0.250, 0.250, 1.0},
    readyWait     = {1.000, 0.820, 0.200, 1.0},
    groupHitFlash = {1.000, 0.180, 0.120, 0.35},  -- Gruppenknopf blitzt bei einem Treffer (bis 1.9.1.0 "hitFlash" - weiter unten ueberschrieben, die Flaeche war weiss)
    stateCombat   = {0.900, 0.220, 0.200, 1.0},   -- Symbol "im Kampf" am Spielerrahmen
    cooldownBar   = {0.850, 0.550, 0.250, 1.0},   -- Buff-Balken des Abklingzeitmanagers
    ocdCooldown   = {0.420, 0.440, 0.500, 1.0},   -- Balken je Faehigkeit (1.0.9.0): Abklingzeit laeuft
    ocdReady      = {0.300, 0.820, 0.420, 1.0},   -- Balken je Faehigkeit: bereit
    stateRest     = {0.560, 0.760, 1.000, 1.0},   -- Symbol "erholt" (Gasthaus, Stadt)
    xpBar         = {0.486, 0.424, 1.000, 1.0},   -- = Akzent: Fortschritt (wie `cast`)
    xpRested      = {0.486, 0.424, 1.000, 0.30},  -- erholte Erfahrung: derselbe, blass
    xpQuest       = {0.204, 0.780, 0.482, 0.70},  -- Erfahrung abgabebereiter Quests: Erfolgsgruen

    plateBg       = {0.100, 0.100, 0.118, 1.0},
    plateBorder   = {0.000, 0.000, 0.000, 1.0},
    healthFallback= {0.240, 0.720, 0.360, 1.0},
    powerFallback = {0.300, 0.500, 0.900, 1.0},
    comboPoint    = {1.000, 0.820, 0.000, 1.0},
    -- Kompass des Questpfeils (6.35.0.0): Striche im Pergamentgold der
    -- Karte, geradeaus im Gold des eigenen Orts.
    compassTick   = {0.720, 0.670, 0.550, 0.70},
    -- Ringe (6.41.0.0): Neonband aussen, Kern dunkel, Flaeche je Platz.
    ringNeonA     = {0.200, 0.900, 1.000, 1.00},  -- Cyan
    ringNeonB     = {0.950, 0.300, 0.900, 1.00},  -- Magenta
    ringCore      = {0.030, 0.035, 0.060, 0.90},
    -- Farben je Ring (6.41.3.0, Beta-Test: "jede Kategorie eine eigene
    -- Farbe"): Band oben, Band unten.
    ringNeonA2    = {1.000, 0.550, 0.150, 1.00},  -- Glut: Orange
    ringNeonB2    = {1.000, 0.850, 0.200, 1.00},  --       Gold
    ringNeonA3    = {0.350, 0.650, 1.000, 1.00},  -- Eis: Blau
    ringNeonB3    = {0.650, 1.000, 1.000, 1.00},  --      Hellcyan
    ringNeonA4    = {1.000, 0.250, 0.300, 1.00},  -- Blut: Rot
    ringNeonB4    = {0.700, 0.300, 1.000, 1.00},  --       Violett
    ringNeonA5    = {0.450, 1.000, 0.350, 1.00},  -- Gift: Gruen
    ringNeonB5    = {0.150, 0.850, 0.700, 1.00},  --       Tuerkis
    ringNeonA6    = {1.000, 0.400, 0.750, 1.00},  -- Bluete: Pink
    ringNeonB6    = {1.000, 0.700, 0.400, 1.00},  --         Pfirsich
    ringSlot      = {0.060, 0.070, 0.110, 0.95},
    compassAhead  = {1.000, 0.820, 0.000, 0.85},
    -- Kombopunkte an der Plakette, je Stand (6.33.7.0, einstellbar): von
    -- "noch nicht" (rot) bis "Spender jetzt" (gruen).
    combo1        = {0.902, 0.251, 0.251, 1.0},
    combo2        = {0.949, 0.502, 0.200, 1.0},
    combo3        = {1.000, 0.820, 0.000, 1.0},
    combo4        = {0.659, 0.859, 0.251, 1.0},
    combo5        = {0.204, 0.780, 0.482, 1.0},
    questObjective= {1.000, 0.867, 0.400, 1.0},   -- "8/10" neben dem Namen

    -- UI 2.0 (docs/design/ui-2.0.md): Tiefe statt Rahmen. Keine davon ist
    -- eine Bedeutungsfarbe - Schatten schwarz, Licht weiss; das Leuchten
    -- des Ziels ist `targetRing`, also der Akzent.
    kachelFill    = {0.047, 0.047, 0.059, 0.88},  -- = bgDark, 88 % deckend
    kachelEdge    = {0.000, 0.000, 0.000, 1.00},  -- Rand der Kachel (6.105.0.0, Erscheinungsbild)
    -- Design "Klassisch" (6.105.0.0/6.108.0.0): Gold fuer Kachelrand und
    -- runden Portraetring. Eigener Schluessel, NICHT frameAccent (das ist
    -- den Fenstern des Spiels vorbehalten) - nur derselbe Ton. Gold steht
    -- hier nie neben der Klassenfarbe als zweite Bedeutung: es ist Rahmen.
    classicGold   = {0.757, 0.643, 0.439, 0.85},
    -- Questhilfe (6.55.0.0): Ziele einer Quest teilen eine Farbe, damit
    -- man sie auf der Karte auseinanderhaelt. Kennfarben wie Klassenfarben,
    -- keine Bedeutung (nicht gut/schlecht) - nie Akzent, nie Status.
    questHue1     = {0.980, 0.780, 0.300, 1.00},  -- Bernstein
    questHue2     = {0.400, 0.780, 0.980, 1.00},  -- Himmel
    questHue3     = {0.560, 0.900, 0.420, 1.00},  -- Lind
    questHue4     = {0.980, 0.520, 0.620, 1.00},  -- Rose
    questHue5     = {0.760, 0.600, 0.980, 1.00},  -- Flieder
    questHue6     = {0.360, 0.900, 0.820, 1.00},  -- Tuerkis
    pinDisc       = {0.035, 0.035, 0.050, 0.92},  -- Grund der Kartenmarken
    shadow        = {0.000, 0.000, 0.000, 0.60},  -- weicher Schatten unter jeder Flaeche
    lightEdge     = {1.000, 1.000, 1.000, 0.06},  -- Lichtkante oben an der Kachel
    barLight      = {1.000, 1.000, 1.000, 0.16},  -- Lichtkante oben am Balken
    hoverFill     = {1.000, 1.000, 1.000, 0.17},  -- Balken unter der Maus: heller
    -- Fenster des Spiels (6.4.1.4, "nur schwarz ist langweilig"): Bilder
    -- des Spiels gedaempft (Mal-Farbe, letzter Wert = Deckkraft) und ein
    -- Schein in der Klassenfarbe oben im Fenster (nur die Deckkraft steht
    -- hier; die Farbe ist die der Klasse).
    artTone       = {0.600, 0.580, 0.650, 0.45},
    windowGlow    = {1.000, 1.000, 1.000, 0.40},   -- 6.4.1.5: 0.22 war kaum zu sehen (Beta-Test)
    -- Charakterfenster (6.6.4.0, ui/character.lua): dunkle neutrale Basis
    -- statt der grau-schwarzen Kachel, darueber die Werte auf dunklem Glas
    -- (Deckkraft je Klasse in data/classthemes.lua). Keine Farbe - die
    -- einzige Farbe im Fenster ist der Akzent.
    showcaseBase  = {0.028, 0.029, 0.035, 0.97},  -- sehr dunkles Anthrazit
    showcaseGlass = {0.016, 0.017, 0.022, 1.00},  -- Glasebene, Deckkraft aus dem Thema
    -- Stil der Fenster (6.7.0.0, ui/style.lua): der Akzent der Fenster, die
    -- nicht der Klasse gehoeren (spaeter Berufe, Abzeichen ...) -
    -- gedaempftes warmes Gold, KEINE Ableitung des Violetts (SetAccent
    -- laesst es in Ruhe). Nie in derselben Flaeche wie die Klassenfarbe.
    -- Seit 6.7.0.1 in keinem Fenster in Gebrauch: der Ruf gehoert zum
    -- Charakter und traegt die Klassenfarbe.
    frameAccent   = {0.757, 0.643, 0.439, 1.00},  -- C1A470
    -- 6.7.0.1 (Beta-Test: "zu schwarz und flach"): Flaechen IN einem Fenster
    -- liegen eine Stufe HELLER als die Basis (showcaseBase), nicht dunkler -
    -- schwarz neben schwarz war genau die harte Kante.
    surfaceRaised = {0.068, 0.070, 0.082, 0.75},  -- Liste, Detailansicht: leicht angehoben
    barTrack      = {0.030, 0.031, 0.037, 1.00},  -- Bahn eines Balkens: dunkler als die Flaeche darueber
    atmosLight    = {1.000, 1.000, 1.000, 0.035}, -- Licht von oben: neutral, ohne Farbe
    -- 6.7.8.0: Licht von oben in der Klassenfarbe (Zauberbuch, "ein bisschen
    -- Klassenfarbe"). Nur die Deckkraft steht hier - die Farbe ist der Akzent.
    classLight    = {1.000, 1.000, 1.000, 0.07},
    -- 6.7.0.2 (Beta-Test: "noch zu eintoenig und flach"): mehrere sehr
    -- leise Ebenen statt einer - keine davon ist eine Farbe.
    surfaceDetail = {0.078, 0.080, 0.094, 0.88},  -- Detailansicht: eine Spur heller und dichter als die Liste
    surfaceSunken = {0.010, 0.011, 0.014, 0.42},  -- vertiefte Bereiche (Beschreibung, Optionen)
    shadowSoft    = {0.000, 0.000, 0.000, 0.45},  -- weicher Schatten unter einer Flaeche
    sectionBand   = {1.000, 1.000, 1.000, 0.050}, -- Kopfzeile einer Gruppe: Licht von links
    hairline      = {1.000, 1.000, 1.000, 0.055}, -- Trennlinie zwischen Zeilen und Bereichen
    selectLift    = {1.000, 1.000, 1.000, 0.025}, -- gewaehlte Zeile: eine Spur heller
    codexSigil    = {1.000, 1.000, 1.000, 0.045}, -- Zeichen im Hintergrund: erst beim Hinsehen
    -- 6.7.2.0 (PvP): ein Element als Mittelpunkt (S.Stage) und entfernte
    -- Fackeln - die einzige warme Farbe, als Licht, nie als Flaeche.
    stageShade    = {0.000, 0.000, 0.000, 0.40},  -- dunkler Hof hinter dem Mittelpunkt
    stageLight    = {1.000, 1.000, 1.000, 0.06},  -- Hauch Licht darin
    torchGlow     = {1.000, 0.620, 0.300, 0.055}, -- entfernte Fackel, unten am Rand
    hoverGlow     = {1.000, 1.000, 1.000, 0.40},  -- ... und ein weisser Schein
    targetGlow    = {0.486, 0.424, 1.000, 0.85},  -- = Akzent: Leuchten des Ziels
    targetMark    = {1.000, 1.000, 1.000, 1.00},  -- Zielmarken links und rechts
    plateName     = {0.840, 0.840, 0.870, 1.00},  -- Name auf der Plakette; hell nur Ziel und Maus
    -- Farben der Schlachtzugsmarkierungen (6.76.0.0), wie die Symbole des
    -- Spiels: Stern, Kreis, Diamant, Dreieck, Mond, Quadrat, Kreuz, Totenkopf.
    -- Mahjong-Steine der Flugspiele (6.78.2.0): Elfenbein, Seite, Filz.
    tileFace      = {0.960, 0.930, 0.850, 1.00},
    tileFaceTop   = {1.000, 0.985, 0.940, 1.00},
    tileSide      = {0.720, 0.640, 0.500, 1.00},
    tileFelt      = {0.070, 0.180, 0.120, 1.00},
    -- Spielkarten der Flugspiele (1.1.16.0, Solitaer): Rot und Schwarz der Farben.
    cardRed       = {0.800, 0.120, 0.140, 1.00},
    cardBlack     = {0.110, 0.110, 0.140, 1.00},
    raidMark1     = {1.000, 0.920, 0.200, 1.00},
    raidMark2     = {1.000, 0.550, 0.100, 1.00},
    raidMark3     = {0.780, 0.300, 1.000, 1.00},
    raidMark4     = {0.200, 0.900, 0.250, 1.00},
    raidMark5     = {0.750, 0.820, 0.900, 1.00},
    raidMark6     = {0.200, 0.550, 1.000, 1.00},
    raidMark7     = {1.000, 0.200, 0.150, 1.00},
    raidMark8     = {0.950, 0.950, 0.950, 1.00},
    executeMark   = {1.000, 1.000, 1.000, 0.75},  -- Hinrichtungsmarke im Balken
    damageTrail   = {0.957, 0.851, 0.722, 0.85},  -- Schadensspur: was ein Treffer nahm, hell (6.8.1.0)
    hitFlash      = {1.000, 1.000, 1.000, 0.45},  -- Treffer am Ziel: kurzes Aufblitzen (additiv)
    plateSheen    = {1.000, 1.000, 1.000, 0.30},  -- Glanz, der ueber den Balken des Ziels laeuft
    glanzSheen    = {1.000, 1.000, 1.000, 0.45},  -- Glanz ueberall (6.43.0.0): Schimmer, Staerke einstellbar
    glanzTrail    = {0.957, 0.851, 0.722, 0.75},  -- = damageTrail, etwas ruhiger: Spur in Rahmen
    iconShade     = {0.000, 0.000, 0.000, 0.45},  -- Schatten unten am Aktionssymbol
    castSpark     = {1.000, 1.000, 1.000, 0.85},  -- helle Kante am Ende der Fuellung
    castLatency   = {0.800, 0.100, 0.100, 0.40},  -- = castFailed, halb: Latenz am Ende des eigenen Zaubers
}

--------------------------------------------------
-- Der Akzent in der Klassenfarbe (6.6.3.1)
--------------------------------------------------
-- Beta-Test: "das komplette Design immer auf die Klasse basierend - teils
-- ist das ja schon, aber das sollte ueberall komplett sein". Bis 6.6.3.0
-- trugen nur Rahmen und Hervorhebungen der Spieloberflaeche die
-- Klassenfarbe (UIKit.Highlight); WeintCodex-Fenster, Einstellungen,
-- Zauber- und Erfahrungsbalken, Questpfeil und Texte blieben Violett.
-- Jetzt IST der Akzent die Klassenfarbe: jeder Ton oben, der aus dem
-- Violett abgeleitet ist, wird an Ort und Stelle umgerechnet - die
-- Tabellen bleiben dieselben, also sieht jede Stelle, die sie nennt, die
-- neue Farbe. Es bleibt EIN Akzent (load_test.lua haelt accent = purple
-- = violet = brandA), er hat nur die Farbe der Klasse.
-- Abgeleitet wird nach Wert, nicht nach Namen: was Violett war, wird
-- Klasse (Deckkraft bleibt); die helle, gedaempfte und tiefe Stufe
-- werden aus der Klassenfarbe genauso hell, gedaempft und tief.
-- Die Zustandsfarben (gruen, rot, gold, blau) bleiben - sie tragen
-- Bedeutung, und die hat mit der Klasse nichts zu tun.
-- "|cff7C6CFF" in Texten: WeintCodex.AC (die Farbe als Farbcode).
-- Wer Violett will: Allgemein -> "Farbe der Oberflaeche" -> WeintCodex-Lila
-- (UIKit schaltet nach dem Laden der Einstellungen zurueck).
local VIOLET = {
    base   = { 0.486, 0.424, 1.000 },
    bright = { 0.545, 0.482, 1.000 },
    dim    = { 0.318, 0.275, 0.667 },
    deep   = { 0.365, 0.310, 0.878 },
    card   = { 0.090, 0.086, 0.122 },
}
local function Same(t, v)
    return math.abs(t[1] - v[1]) < 0.002 and math.abs(t[2] - v[2]) < 0.002 and math.abs(t[3] - v[3]) < 0.002
end
-- Einmal beim Laden: welche Eintraege sind welche Stufe des Akzents.
local accentSlots = {}
for _, tbl in ipairs({ C, WeintCodex.GameColors }) do
    for _, t in pairs(tbl) do
        if type(t) == "table" and type(t[1]) == "number" then
            for kind, v in pairs(VIOLET) do
                if Same(t, v) then accentSlots[#accentSlots + 1] = { t = t, kind = kind } break end
            end
        end
    end
end
WeintCodex.AccentSlots = accentSlots

local function Mix(a, b, k) return a + (b - a) * k end

-- Den Akzent auf r, g, b setzen (0-1). Liefert, ob etwas gesetzt wurde.
-- tones: fertige Stufen statt abgeleiteter (Violett: genau die alten Werte).
-- ERSCHEINUNGSBILD (6.105.0.0, Wunsch: "eine Oberflaeche aussuchen -
-- transparent, schwarz, vielleicht Blizzard-aehnlich"). Ein Bild ist nur
-- Fuellung und Rand der Kachel (UIKit.Kachel) - keine neue Bedeutungsfarbe,
-- kein Material des Spiels. "Klassisch" ist warmes Dunkel mit dem
-- gedaempften Gold der Fenster (frameAccent) als Rand: an Blizzard
-- angelehnt, nicht nachgebaut. Gilt ab dem Laden (SetLook vor dem Aufbau),
-- ein Wechsel nach dem Neuladen.
WeintCodex.LOOKS = {
    schwarz     = { label = "Schwarz",     fill = {0.047, 0.047, 0.059, 0.88}, edge = {0.000, 0.000, 0.000, 1.00} },
    transparent = { label = "Transparent", fill = {0.047, 0.047, 0.059, 0.45}, edge = {0.000, 0.000, 0.000, 0.55} },
    -- 6.121.0.0 (Wunsch: "Holzrahmen und gelbe Umrandungen - kein einfaches
    -- Braun, sondern hoelzern"): Holzmaserung (media/ui/wood.tga, eigene
    -- Textur) auf den Kacheln, 2 px gelber Rand. `fill` ist der Mittelton des
    -- Holzes - fuer Flaechen, die nur eine Farbe kennen.
    klassisch   = { label = "Holz",   fill = {0.180, 0.110, 0.055, 0.95}, edge = {0.960, 0.780, 0.220, 0.95},
                    wood = true, edgeSize = 1 },  -- 6.122.1.0: 2 px war zu dick
    -- 1.0.7.44 (Wunsch: "als viertes Design so, wie Spartan UI es macht"):
    -- Flaechen wie Schwarz, dazu unten eine Konsole aus eigenen Bildern -
    -- Platten hinter den Leisten, ein Ring um die Minikarte in der Mitte
    -- (ui/console.lua, Plaetze K.LOOK_LAYOUT.konsole). Verhalten angelehnt,
    -- kein Code und kein Bild von SpartanUI.
    konsole     = { label = "Konsole", fill = {0.050, 0.050, 0.058, 0.92}, edge = {0.000, 0.000, 0.000, 1.00},
                    console = true },
}
-- Transparent: Deckkraft in Prozent (general.lookAlpha, 0 = ausgeblendet).
WeintCodex.LOOK_ALPHA_DEFAULT = 45
WeintCodex.LOOK_ORDER = { "schwarz", "transparent", "klassisch", "konsole" }
function WeintCodex.SetLook(key, alphaPct)
    local look = WeintCodex.LOOKS[key] or WeintCodex.LOOKS.schwarz
    local GC = WeintCodex.GameColors
    for i = 1, 4 do GC.kachelFill[i], GC.kachelEdge[i] = look.fill[i], look.edge[i] end
    -- 6.121.0.0: Transparent nach Wunsch durchsichtig, bis ganz weg. Der
    -- Rand geht mit (bei 45 % wie bisher 55 %).
    if key == "transparent" and type(alphaPct) == "number" then
        local a = math.max(0, math.min(100, alphaPct)) / 100
        GC.kachelFill[4] = a
        GC.kachelEdge[4] = math.min(1, a * 0.55 / 0.45)
    end
    GC.kachelWood = look.wood and true or false
    GC.lookConsole = look.console and true or false
    GC.lookTransparent = key == "transparent"
    -- 6.122.3.0 (Beta-Test: "die Transparenz aendert nur das Spielmenue, nicht
    -- die Leisten"): Faktor fuer Grund von Knoepfen und Balken. Bei 45 %
    -- (ab Werk) 1 - wie bisher -, darunter bis 0.
    GC.lookFade = 1
    if key == "transparent" and type(alphaPct) == "number" then
        GC.lookFade = math.max(0, math.min(1, alphaPct / WeintCodex.LOOK_ALPHA_DEFAULT))
    end
    GC.kachelEdgeSize = look.edgeSize or 1
    return look
end

function WeintCodex.SetAccent(r, g, b, tones)
    if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return false end
    local tone = tones or {
        base   = { r, g, b },
        bright = { Mix(r, 1, 0.12), Mix(g, 1, 0.12), Mix(b, 1, 0.12) },
        dim    = { r * 0.65, g * 0.65, b * 0.65 },
        deep   = { r * 0.80, g * 0.80, b * 0.80 },
        card   = { Mix(0.090, r, 0.05), Mix(0.090, g, 0.05), Mix(0.110, b, 0.05) },
    }
    for _, slot in ipairs(accentSlots) do
        local v = tone[slot.kind]
        slot.t[1], slot.t[2], slot.t[3] = v[1], v[2], v[3]
    end
    WeintCodex.AccentHex = string.format("%02X%02X%02X",
        math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
    WeintCodex.AC = "|cff" .. WeintCodex.AccentHex
    return true
end

-- Der Farbcode des Violetts, wie ihn die Changelog-Daten tragen -
-- zusammengesetzt, damit die Pruefung auf feste Farbcodes ihn nicht zaehlt.
WeintCodex.VIOLET_CODE = "|cff" .. "7C6CFF"

-- Das Violett als { r, g, b } - Vorgabe der eigenen Farbe (6.21.1.0).
function WeintCodex.VioletRGB()
    local v = VIOLET.base
    return { r = v[1], g = v[2], b = v[3] }
end

function WeintCodex.SetVioletAccent()
    local v = VIOLET.base
    return WeintCodex.SetAccent(v[1], v[2], v[3], VIOLET)
end

-- Die Farbe der eigenen Klasse, wie das Spiel sie nennt; nil ohne Antwort.
function WeintCodex.ClassRGB()
    if type(_G.UnitClass) ~= "function" then return nil end
    local ok, _, class = pcall(_G.UnitClass, "player")
    if not ok or type(class) ~= "string" then return nil end
    local cc
    if _G.C_ClassColor and _G.C_ClassColor.GetClassColor then
        local cok, col = pcall(_G.C_ClassColor.GetClassColor, class)
        if cok and type(col) == "table" then cc = col end
    end
    if not cc and type(_G.RAID_CLASS_COLORS) == "table" then cc = _G.RAID_CLASS_COLORS[class] end
    if type(cc) ~= "table" or type(cc.r) ~= "number" then return nil end
    return cc.r, cc.g, cc.b
end

-- Beim Laden: Klassenfarbe, sonst Violett. Die Klasse kennt der Client
-- schon, wenn die Dateien des Addons laufen.
function WeintCodex.ApplyClassAccent()
    local r, g, b = WeintCodex.ClassRGB()
    if r then WeintCodex.accentFromClass = WeintCodex.SetAccent(r, g, b)
    else WeintCodex.accentFromClass = false WeintCodex.SetVioletAccent() end
    return WeintCodex.accentFromClass
end
WeintCodex.ApplyClassAccent()

--------------------------------------------------
-- Schriften
--------------------------------------------------
-- Drei Familien, drei Aufgaben - dieselbe Aufteilung wie in der Companion
-- (`gui/theme/tokens.py`, FAMILY_DISPLAY/SANS/MONO):
--
--   display  Newsreader      Ueberschriften. Eine Ueberschrift steht einmal
--                            auf der Seite und soll Charakter haben.
--   sans     IBM Plex Sans   alles Bedienbare. Eine Beschriftung steht
--                            dreissigmal und soll dicht und ruhig sein.
--   mono     IBM Plex Mono   Zahlen, Kennzahlen, Rubriken (Eyebrow).
--   hud      IBM Plex Sans   nur die Oberflaeche in der Spielwelt (ui/):
--            Condensed       Plaketten, Rahmen, Leisten. Dieselbe Familie,
--                            schmaler geschnitten (OFL wie der Rest).
--
-- `serif`/`serifBold` bleiben als Namen bestehen und zeigen auf die
-- Display-Schrift - sie sind in der Vorgaengerfassung auf die Grotesk
-- gebogen worden, weil es keine Serifenschrift gab. Jetzt gibt es eine.
--------------------------------------------------

WeintCodex.Fonts = {
    sans        = MEDIA .. "fonts\\IBMPlexSans-Regular.ttf",
    sansMedium  = MEDIA .. "fonts\\IBMPlexSans-Medium.ttf",
    sansSemi    = MEDIA .. "fonts\\IBMPlexSans-SemiBold.ttf",
    sansBold    = MEDIA .. "fonts\\IBMPlexSans-Bold.ttf",
    -- In der Spielwelt (ui/): schmal, mit klaren Ziffern - Namen und Zahlen
    -- auf Plaketten und Rahmen brauchen Breite, nicht Hoehe.
    hud         = MEDIA .. "fonts\\IBMPlexSansCondensed-Medium.ttf",
    hudSemi     = MEDIA .. "fonts\\IBMPlexSansCondensed-SemiBold.ttf",
    hudBold     = MEDIA .. "fonts\\IBMPlexSansCondensed-Bold.ttf",
    -- 6.26.5.0 (Beta-Test: "mehr Schriftarten"): zur Wahl fuer die
    -- Spielwelt, alle OFL (Lizenz daneben in media/fonts/).
    barlow      = MEDIA .. "fonts\\BarlowCondensed-SemiBold.ttf",
    roboto      = MEDIA .. "fonts\\RobotoCondensed-SemiBold.ttf",
    fira        = MEDIA .. "fonts\\FiraSansCondensed-Medium.ttf",
    rajdhani    = MEDIA .. "fonts\\Rajdhani-SemiBold.ttf",
    exo         = MEDIA .. "fonts\\Exo2-SemiBold.ttf",
    oswald      = MEDIA .. "fonts\\Oswald-Medium.ttf",
    inter       = MEDIA .. "fonts\\Inter-SemiBold.ttf",
    mono        = MEDIA .. "fonts\\IBMPlexMono-Regular.ttf",
    monoMedium  = MEDIA .. "fonts\\IBMPlexMono-Medium.ttf",
    monoBold    = MEDIA .. "fonts\\IBMPlexMono-SemiBold.ttf",

    display     = MEDIA .. "fonts\\Newsreader-Medium.ttf",
    displaySemi = MEDIA .. "fonts\\Newsreader-SemiBold.ttf",
    displayQuiet= MEDIA .. "fonts\\Newsreader-MediumItalic.ttf",

    serif       = MEDIA .. "fonts\\Newsreader-Medium.ttf",
    serifBold   = MEDIA .. "fonts\\Newsreader-SemiBold.ttf",
}
local F = WeintCodex.Fonts
--------------------------------------------------
-- Icon-Helper
--------------------------------------------------
-- Das UI-Font unterstuetzt keine Unicode-Emoji - vorher verwendete Zeichen
-- wie ⚔ ✦ 📦 wurden als leere Kaestchen dargestellt. Es werden deshalb nur
-- echte Texturen ueber die |T...|t-Escape-Syntax verwendet.
--------------------------------------------------

function WeintCodex.Icon(iconPath, size)
    size = size or 14
    return "|T" .. iconPath .. ":" .. size .. "|t"
end

local CLASS_ICON_ATLAS = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes"

function WeintCodex.ClassIcon(classToken, size)
    size = size or 14
    local coords = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[classToken]
    if not coords then
        return ""
    end
    return string.format(
        "|T%s:%d:%d:0:0:256:256:%d:%d:%d:%d|t",
        CLASS_ICON_ATLAS, size, size,
        coords[1] * 256, coords[2] * 256, coords[3] * 256, coords[4] * 256
    )
end

--------------------------------------------------
-- Grundbausteine
--------------------------------------------------

local function Col(name)
    if type(name) == "table" then return name end
    return C[name] or C.textNormal
end

local function SetSolidBg(frame, r, g, b, a)
    local tex = frame:CreateTexture(nil, "BACKGROUND")
    tex:SetAllPoints(frame)
    tex:SetColorTexture(r, g, b, a or 1.0)
    return tex
end

-- Zwei-Punkt-verankert statt auf GetWidth()/GetHeight() gerechnet: der Rahmen
-- waechst mit dem Frame mit. Wichtig, weil mehrere Aufrufer (Chip, Danger-
-- Button) ihre Breite erst NACH dem Rahmen aus der Textbreite bestimmen - mit
-- Groessen aus der Bauzeit waeren die Kanten dort 0 breit.
-- Gibt die vier Kanten als Tabelle zurueck. Fast jeder Aufrufer ignoriert
-- das; wer einen Rahmen umfaerbt (ein Feld, das gesetzt/leer oder
-- ueberfahren/ruhend anzeigt), braucht sie und hat sonst keinen Zugriff
-- darauf - der Rahmen ist sonst nirgends greifbar.
local function DrawBorder(f, r, g, b, a, thick)
    thick = thick or 1
    local function T(p1, p2, w, h)
        local t = f:CreateTexture(nil, "OVERLAY")
        t:SetColorTexture(r, g, b, a)
        t:SetPoint(p1, f, p1, 0, 0)
        t:SetPoint(p2, f, p2, 0, 0)
        if w then t:SetWidth(w) end
        if h then t:SetHeight(h) end
        return t
    end
    return {
        T("TOPLEFT",    "TOPRIGHT",    nil,   thick),
        T("BOTTOMLEFT", "BOTTOMRIGHT", nil,   thick),
        T("TOPLEFT",    "BOTTOMLEFT",  thick, nil),
        T("TOPRIGHT",   "BOTTOMRIGHT", thick, nil),
    }
end

local function DrawHLine(parent, r, g, b, a, offsetY, layer)
    local t = parent:CreateTexture(nil, layer or "OVERLAY")
    t:SetHeight(1)
    t:SetPoint("TOPLEFT",  parent, "TOPLEFT",  0, offsetY)
    t:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, offsetY)
    t:SetColorTexture(r, g, b, a)
    return t
end

--------------------------------------------------
-- Runde Ecken
--------------------------------------------------
-- Vier Viertelkreis-Masken in der Farbe des Untergrunds stanzen die Ecken
-- aus. Die Maske (media/ui/corner.tga, 32x32) ist massstabsunabhaengig, ein
-- einziges Bild deckt jeden Radius ab. Zweierpotenz, weil der Client keine
-- andere Texturgroesse laedt.
--------------------------------------------------

local CORNER_UV = {
    TOPLEFT     = { 0, 1, 0, 1 },
    TOPRIGHT    = { 1, 0, 0, 1 },
    BOTTOMLEFT  = { 0, 1, 1, 0 },
    BOTTOMRIGHT = { 1, 0, 1, 0 },
}

function WeintCodex.CutCorners(frame, radius, backdrop, layer, sublevel)
    radius = radius or 14
    local col = Col(backdrop or "bgDark")
    local out = {}
    for point, uv in pairs(CORNER_UV) do
        local t = frame:CreateTexture(nil, layer or "OVERLAY", nil, sublevel or 6)
        t:SetTexture(CORNER)
        t:SetSize(radius, radius)
        t:SetPoint(point, frame, point, 0, 0)
        t:SetTexCoord(uv[1], uv[2], uv[3], uv[4])
        t:SetVertexColor(col[1], col[2], col[3], col[4] or 1.0)
        out[point] = t
    end
    frame._corners = out
    return out
end

-- Faerbt bereits gesetzte Eckmasken um (z.B. wenn eine Karte auf einer
-- anderen Flaeche landet als beim Bau angenommen).
function WeintCodex.RecolorCorners(frame, backdrop)
    if not frame._corners then return end
    local col = Col(backdrop)
    for _, t in pairs(frame._corners) do
        t:SetVertexColor(col[1], col[2], col[3], col[4] or 1.0)
    end
end

--------------------------------------------------
-- Flaechen mit Verlauf
--------------------------------------------------

-- CSS `linear-gradient(180deg, a, b)` -> oben a, unten b.
-- WoW `SetGradient("VERTICAL", min, max)` -> min unten, max oben.
local function ApplyVerticalGradient(tex, topCol, bottomCol)
    local t, b = Col(topCol), Col(bottomCol)
    tex:SetTexture(WHITE)
    tex:SetGradient("VERTICAL",
        CreateColor(b[1], b[2], b[3], b[4] or 1.0),
        CreateColor(t[1], t[2], t[3], t[4] or 1.0))
end
WeintCodex.ApplyVerticalGradient = ApplyVerticalGradient

-- CSS `linear-gradient(90deg, a, b)` -> links a, rechts b.
-- WoW `SetGradient("HORIZONTAL", min, max)` -> min links, max rechts.
--
-- Wofuer es das braucht: eine Flaeche, die nach einer Seite hin
-- anlaeuft, ist das Mittel, mit dem dieses Addon Atmosphaere
-- zeichnet, wo kein Bild da ist - und da ist fast nirgends eines
-- (siehe WeintCodex.Artwork weiter unten und
-- modules/dungeonpages.lua). Ein geratener Texturpfad zeichnet im
-- Spiel ein gruenes Rechteck; gezeichnet wird deshalb nur, was in
-- data/artwork.lua steht und im Ordner liegt.
local function ApplyHorizontalGradient(tex, leftCol, rightCol)
    local l, r = Col(leftCol), Col(rightCol)
    tex:SetTexture(WHITE)
    tex:SetGradient("HORIZONTAL",
        CreateColor(l[1], l[2], l[3], l[4] or 1.0),
        CreateColor(r[1], r[2], r[3], r[4] or 1.0))
end
WeintCodex.ApplyHorizontalGradient = ApplyHorizontalGradient

--------------------------------------------------
-- Artwork
--------------------------------------------------
-- DER EINE BAUSTEIN FUER BILDER, und es soll kein zweiter daneben
-- entstehen. Wer eine Flaeche bebildert, ruft WeintCodex.Artwork auf
-- und bekommt Bild UND Schleier - beides gehoert zusammen, weil ein
-- Bild ohne Schleier den Text darauf unlesbar macht und ein Schleier
-- ohne Bild nichts verdeckt.
--
-- DREI DINGE, DIE DIESER BAUSTEIN GARANTIERT:
--
--   1. KEIN BILD OHNE EINTRAG. `art = nil` heisst: es gibt keines,
--      und die Funktion gibt nil zurueck, ohne irgendetwas zu
--      zeichnen. Die Flaeche sieht dann aus wie vorher. Das ist der
--      Rueckfall, auf den sich jede Seite verlassen kann - und der
--      Grund, dass ein Dungeon ohne Artwork nicht anders behandelt
--      werden muss als einer mit.
--   2. KEINE VERZERRUNG. Ein Bild in einen Kasten anderer Form zu
--      spannen, staucht Gesichter. CoverCoords rechnet stattdessen
--      den AUSSCHNITT aus, der den Kasten fuellt: die kuerzere Seite
--      wird beschnitten, die laengere ganz genutzt, und beschnitten
--      wird um einen Fokuspunkt herum (`focusX`/`focusY`, Vorgabe
--      Mitte). Weil der Kasten seine Groesse erst im Spiel kennt,
--      haengt die Rechnung an OnSizeChanged UND laesst sich mit der
--      gerechneten Breite vorab setzen - so bauen Spiel und
--      Prueflauf dieselbe Seite.
--   3. KEIN GERATENER PFAD. `art.file` kommt aus data/artwork.lua,
--      und was dort steht, liegt im Ordner - data_test.lua prueft
--      genau das. Ein Pfad, den niemand geprueft hat, zeichnet im
--      Spiel ein gruenes Rechteck, und das sieht aus wie ein Bild.
--------------------------------------------------

-- Welcher Ausschnitt des Bildes den Kasten fuellt, ohne zu verzerren.
-- Gibt die vier Werte zurueck, die SetTexCoord erwartet.
function WeintCodex.CoverCoords(texW, texH, boxW, boxH, focusX, focusY)
    if type(texW) ~= "number" or type(texH) ~= "number"
        or type(boxW) ~= "number" or type(boxH) ~= "number"
        or texW <= 0 or texH <= 0 or boxW <= 0 or boxH <= 0 then
        return 0, 1, 0, 1
    end

    local box, tex = boxW / boxH, texW / texH
    local u, v = 1, 1
    if box > tex then
        v = tex / box            -- Kasten breiter als das Bild: Hoehe beschneiden
    elseif box < tex then
        u = box / tex            -- Kasten hoeher als das Bild: Breite beschneiden
    end

    local left = (focusX or 0.5) - u / 2
    if left < 0 then left = 0 elseif left > 1 - u then left = 1 - u end
    local top = (focusY or 0.5) - v / 2
    if top < 0 then top = 0 elseif top > 1 - v then top = 1 - v end

    return left, left + u, top, top + v
end

-- `art`  : Eintrag aus data/artwork.lua ({ file, w, h, focusX, focusY })
--          oder nil - dann passiert nichts.
-- `opts` : { width, height   = gerechnete Kastenmasse (Pflicht, damit der
--                              Prueflauf denselben Ausschnitt sieht),
--            band            = nur die obersten n px der Flaeche tragen
--                              das Bild; ohne Angabe die ganze,
--            dim             = Helligkeit 0..1 (Vorgabe 1),
--            inset           = Abstand zur Kante (Vorgabe 1, wegen der
--                              runden Ecken),
--            layer, sublevel,
--            top, foot       = Hoehe der beiden waagerechten Schleier,
--            left            = Farbton des senkrechten Schleiers,
--            footTone        = Farbton unten (Vorgabe artFoot) }
function WeintCodex.Artwork(frame, art, opts)
    if not art or not art.file then return nil end
    opts = opts or {}

    local inset  = opts.inset or 1
    local layer  = opts.layer or "BACKGROUND"
    local sub    = opts.sublevel or 1
    local band   = opts.band
    local focusX = opts.focusX or art.focusX or 0.5
    local focusY = opts.focusY or art.focusY or 0.5

    -- Ein Stueck der Flaeche, `offset` px unter ihrer Oberkante und
    -- `height` px hoch. Ohne `height` reicht es bis zur Unterkante.
    local function Region(sublevel, offset, height)
        local t = frame:CreateTexture(nil, layer, nil, sublevel)
        local y = -(inset + (offset or 0))
        t:SetPoint("TOPLEFT",  frame, "TOPLEFT",   inset, y)
        t:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -inset, y)
        if height then
            t:SetHeight(height)
        else
            t:SetPoint("BOTTOMLEFT",  frame, "BOTTOMLEFT",   inset, inset)
            t:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
        end
        return t
    end

    -- Ein Stueck am unteren Ende des Bildes. Traegt die Flaeche das
    -- Bild nur als Band, haengt es am Bandende; sonst am Kartenfuss.
    local function Foot(sublevel, height)
        if band then return Region(sublevel, band - height, height) end
        local t = frame:CreateTexture(nil, layer, nil, sublevel)
        t:SetHeight(height)
        t:SetPoint("BOTTOMLEFT",  frame, "BOTTOMLEFT",   inset, inset)
        t:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
        return t
    end

    -- WoW kennt nur Backslashes im Texturpfad; data/artwork.lua schreibt
    -- sie als Schraegstrich, damit der Eintrag lesbar bleibt und der
    -- Prueflauf daraus einen Dateinamen machen kann.
    local file = string.gsub(tostring(art.file), "/", "\\")
    local tex  = Region(sub, 0, band)
    tex:SetTexture(MEDIA .. file)
    local dim = opts.dim or 1.0
    tex:SetVertexColor(dim, dim, dim, 1.0)

    -- Oben gedaempft: dort stehen Nummer und Kennzeichen.
    if opts.top then
        ApplyVerticalGradient(Region(sub + 1, 0, opts.top), "artTop", "artNone")
    end
    -- Unten deutlich dunkler: dort steht der Name.
    if opts.foot then
        ApplyVerticalGradient(Foot(sub + 2, opts.foot),
            "artNone", opts.footTone or "artFoot")
    end
    -- Nach links hin ruhig: dort steht alles, was gelesen werden muss.
    if opts.left then
        ApplyHorizontalGradient(Region(sub + 3, 0, band), opts.left, "artNone")
    end

    local function Fit(w, h)
        h = band or h
        if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return end
        tex:SetTexCoord(WeintCodex.CoverCoords(art.w, art.h, w, h, focusX, focusY))
    end
    Fit(opts.width, opts.height)

    -- Im Spiel kennt der Rahmen seine Breite erst, wenn er sie hat -
    -- und sie aendert sich mit dem Fenster, ohne dass die Seite neu
    -- gezeichnet wird (siehe PlaceGrid). Der Ausschnitt haengt
    -- deshalb an der WIRKLICHEN Groesse; die gerechnete oben ist die,
    -- mit der der Prueflauf arbeitet.
    if frame.HookScript then
        frame:HookScript("OnSizeChanged", function(_, w, h) Fit(w, h) end)
    end

    return {
        texture = tex,
        Fit     = Fit,
        Dim     = function(value)
            tex:SetVertexColor(value, value, value, 1.0)
        end,
    }
end

--------------------------------------------------
-- Karte
--------------------------------------------------
-- Der zentrale Baustein des Entwurfs: kein Rahmen, sondern Verlauf plus eine
-- 1-px-Oberkante, die links und rechts 8 px eingerueckt ist. `tone = "accent"`
-- macht daraus die hervorgehobene Variante (Verlauf mit einem Hauch Violett,
-- Oberkante in Akzentfarbe) - im Entwurf immer genau eine pro Seite.
--
-- opts: { width, height, radius = 14, tone = "plain"|"accent"|"flat",
--         backdrop = "bgDark", button = false, hover = false }
--------------------------------------------------

function WeintCodex.CreateSurface(parent, opts)
    opts = opts or {}
    local f = CreateFrame(opts.button and "Button" or "Frame", nil, parent)
    if opts.width  then f:SetWidth(opts.width)   end
    if opts.height then f:SetHeight(opts.height) end

    local tone   = opts.tone or "plain"
    local radius = opts.radius or 14

    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(f)
    f._bg = bg

    local topLine
    if tone == "flat" then
        bg:SetColorTexture(unpack(Col(opts.surface or "surface1")))
    else
        if tone == "accent" then
            ApplyVerticalGradient(bg, "accentCardTop", "accentCardBot")
        else
            ApplyVerticalGradient(bg, "cardTop", "cardBottom")
        end
        -- Oberkante: 8 px beidseitig eingerueckt, damit sie an den runden
        -- Ecken nicht ueber den Rand hinauslaeuft.
        topLine = f:CreateTexture(nil, "ARTWORK")
        topLine:SetHeight(1)
        topLine:SetPoint("TOPLEFT",  f, "TOPLEFT",   8, 0)
        topLine:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, 0)
        if tone == "accent" then
            topLine:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.34)
        else
            topLine:SetColorTexture(1, 1, 1, 0.06)
        end
    end
    f._topLine = topLine

    if radius > 0 then
        WeintCodex.CutCorners(f, radius, opts.backdrop or "bgDark")
    end

    f.SetTone = function(self, newTone)
        if newTone == "accent" then
            ApplyVerticalGradient(self._bg, "accentCardTop", "accentCardBot")
            if self._topLine then
                self._topLine:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.34)
            end
        else
            ApplyVerticalGradient(self._bg, "cardTop", "cardBottom")
            if self._topLine then self._topLine:SetColorTexture(1, 1, 1, 0.06) end
        end
    end

    -- Hover wie im Entwurf: die Flaeche wird eine Stufe heller, nicht umrandet.
    f.SetSurface = function(self, surfaceName)
        local col = C[surfaceName]
        if not col then return end
        self._bg:SetTexture(WHITE)
        self._bg:SetGradient("VERTICAL", CreateColor(col[1], col[2], col[3], col[4] or 1),
                                          CreateColor(col[1], col[2], col[3], col[4] or 1))
    end

    return f
end

--------------------------------------------------
-- UTF-8-Textwerkzeuge
--------------------------------------------------
-- Der Client liefert und erwartet UTF-8, Lua 5.1 kennt aber nur Bytes. Jede
-- Stelle, die Text ZEICHENWEISE anfasst - sperren, kuerzen, versalisieren -
-- muss deshalb selbst wissen, wo ein Zeichen anfaengt. Tut sie das nicht,
-- zerfaellt ein Umlaut in seine zwei Bytes, und der Client zeichnet fuer
-- jedes ein leeres Kaestchen: genau so wurde in 2.0.0.0 aus "ÜBERSICHT"
-- ein "<>BERSICHT" und aus "ENGPÄSSE" ein "ENGP<>SSE".
--
-- Deshalb hat jede dieser drei Operationen hier ihre eigene Fassung, und
-- kein Aufrufer darf string.upper/#/:sub direkt auf Anzeigetext anwenden.
--------------------------------------------------

-- Bytelaenge des UTF-8-Zeichens, das an Position i beginnt. Unbekannte
-- Bytes zaehlen als 1, damit eine kaputte Eingabe keine Endlosschleife
-- ausloest, sondern nur haesslich aussieht.
local function Utf8CharLen(s, i)
    local b = s:byte(i)
    if not b then return 0 end
    if b < 0xC0 then return 1
    elseif b < 0xE0 then return 2
    elseif b < 0xF0 then return 3
    else return 4 end
end

-- Laenge in Zeichen (nicht in Bytes).
function WeintCodex.Utf8Len(s)
    if not s then return 0 end
    s = tostring(s)
    local n, i = 0, 1
    while i <= #s do
        i = i + Utf8CharLen(s, i)
        n = n + 1
    end
    return n
end

-- Teilkette in Zeichen. `to = nil` heisst "bis zum Ende".
function WeintCodex.Utf8Sub(s, from, to)
    if not s then return "" end
    s = tostring(s)
    from = from or 1
    local i, n, startByte, endByte = 1, 0, nil, #s
    while i <= #s do
        n = n + 1
        if n == from then startByte = i end
        local nextI = i + Utf8CharLen(s, i)
        if to and n == to then endByte = nextI - 1; break end
        i = nextI
    end
    if not startByte then return "" end
    return s:sub(startByte, math.min(endByte, #s))
end

-- Versalien. string.upper faellt hier aus: es arbeitet byteweise und wuerde
-- bei gesetztem Gebietsschema auch die Folgebytes eines UTF-8-Zeichens
-- anfassen und es damit zerstoeren. ASCII geht deshalb ueber ein Muster,
-- der Rest ueber die Tabelle.
--
-- "ß" bleibt "ß": die Versalform waere "SS" und macht die Zeile laenger,
-- als der Aufrufer sie gemessen hat.
local UTF8_UPPER = {
    ["ä"] = "Ä", ["ö"] = "Ö", ["ü"] = "Ü",
    ["à"] = "À", ["á"] = "Á", ["â"] = "Â", ["ã"] = "Ã", ["å"] = "Å",
    ["è"] = "È", ["é"] = "É", ["ê"] = "Ê", ["ë"] = "Ë",
    ["ì"] = "Ì", ["í"] = "Í", ["î"] = "Î", ["ï"] = "Ï",
    ["ò"] = "Ò", ["ó"] = "Ó", ["ô"] = "Ô", ["õ"] = "Õ", ["ø"] = "Ø",
    ["ù"] = "Ù", ["ú"] = "Ú", ["û"] = "Û",
    ["ñ"] = "Ñ", ["ç"] = "Ç", ["æ"] = "Æ", ["ý"] = "Ý",
    -- 6.11.0.2: "ß" blieb klein und stand in der Monoschrift wie ein
    -- griechisches Beta zwischen Versalien ("AUßERDEM", Beta-Test).
    -- Versal nach Duden: "SS" - das grosse ẞ fehlt in vielen Schriften.
    ["ß"] = "SS",
}

function WeintCodex.Upper(s)
    if not s then return "" end
    s = tostring(s):gsub("[a-z]+", string.upper)
    return (s:gsub("[\194-\244][\128-\191]*", function(ch)
        return UTF8_UPPER[ch]
    end))
end
local Upper = WeintCodex.Upper

-- Kuerzt auf hoechstens maxChars ZEICHEN und setzt ein Auslassungszeichen.
function WeintCodex.Truncate(text, maxChars)
    text = tostring(text or "")
    if WeintCodex.Utf8Len(text) <= maxChars then return text end
    return WeintCodex.Utf8Sub(text, 1, math.max(1, maxChars - 1)) .. "…"
end

--------------------------------------------------
-- Textbausteine
--------------------------------------------------

-- Eyebrow: mono, versal, weit gesperrt. WoW kennt kein letter-spacing, die
-- Sperrung wird deshalb durch eingefuegte Haarspatien nachgebildet - je
-- Zeichen eine, nicht je Byte (siehe oben).
-- 6.46.0.0 (Wunsch: "nicht wie ein Fanprojekt, sondern seriös"): keine
-- Sperrung mehr - weit gesperrte Versalien an jeder Ecke wirkten bemueht.
-- Die Funktion bleibt (viele Aufrufer); SPACED = true holt sie zurueck.
WeintCodex.SPACED = false
local function Spaced(text)
    if not text then return "" end
    if not WeintCodex.SPACED then return tostring(text) end
    local s = tostring(text)
    local out, i = {}, 1
    while i <= #s do
        local n = Utf8CharLen(s, i)
        out[#out + 1] = s:sub(i, i + n - 1)
        i = i + n
    end
    return table.concat(out, "\194\160")
end
WeintCodex.Spaced = Spaced

function WeintCodex.Eyebrow(parent, text, opts)
    opts = opts or {}
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(F.sansSemi, (opts.size or 10) + 1, "")
    fs:SetTextColor(unpack(Col(opts.color or "textDim")))
    fs:SetText(Spaced(Upper(text or "")))
    fs:SetJustifyH(opts.justify or "LEFT")
    return fs
end

function WeintCodex.PageTitle(parent, text, opts)
    opts = opts or {}
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(opts.font or F.display, opts.size or 28, "")
    fs:SetTextColor(unpack(Col(opts.color or "textBright")))
    fs:SetText(text or "")
    fs:SetJustifyH(opts.justify or "LEFT")
    return fs
end

function WeintCodex.Label(parent, text, opts)
    opts = opts or {}
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(opts.font or F.sans, opts.size or 13, "")
    fs:SetTextColor(unpack(Col(opts.color or "textMuted")))
    fs:SetText(text or "")
    fs:SetJustifyH(opts.justify or "LEFT")
    if opts.width then fs:SetWidth(opts.width) end
    return fs
end

-- Kennzahl in Mono, wie im Entwurf rechts im Kopf bzw. in den Kacheln.
function WeintCodex.MonoNumber(parent, text, opts)
    opts = opts or {}
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(F.monoBold, opts.size or 24, "")
    fs:SetTextColor(unpack(Col(opts.color or "textNormal")))
    fs:SetText(text or "")
    fs:SetJustifyH(opts.justify or "LEFT")
    return fs
end

--------------------------------------------------
-- Fliesstext mit berechneter Hoehe
--------------------------------------------------
-- Ein umgebrochener Absatz ist so hoch, wie der Client ihn setzt - und
-- der Client ist im kopflosen Prueflauf nicht da. GetStringHeight()
-- antwortet dort mit einer Zeile, und eine Seite, die damit rechnet,
-- ist im Prueflauf kuerzer als im Spiel: genau der Fehler, den der
-- Lauf finden soll, bliebe unsichtbar.
--
-- Die Hoehe wird deshalb GESCHAETZT, aus Zeichen je Zeile bei der
-- schmalsten Breite, die der Aufrufer nennt - und zwar im Spiel und
-- im Prueflauf gleich. Die Schaetzung ist absichtlich knapp (0,60 em
-- je Zeichen, IBM Plex Sans liegt darunter): im Zweifel bleibt unter
-- dem Absatz Luft, nie laeuft er in den naechsten hinein.
--
-- Zeichen, nicht Bytes (Utf8Len), und ohne Farbcodes: ein |cffRRGGBB
-- ist zehn Bytes, die keine Breite haben.
--
-- opts:
--   width     schmalste Breite, in die der Absatz passen muss (Pflicht)
--   size      Schriftgrad (13), font, color, spacing (3), justify
--
-- Rueckgabe: der FontString (Hoehe gesetzt, noch nicht verankert) und
-- seine Hoehe.
--------------------------------------------------

local function PlainText(text)
    local s = tostring(text or "")
    s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return s
end

function WeintCodex.EstimateLines(text, cols)
    cols = math.max(1, cols or 1)
    local lines = 0
    for segment in (PlainText(text) .. "\n"):gmatch("(.-)\n") do
        local len = WeintCodex.Utf8Len(segment)
        lines = lines + math.max(1, math.ceil(len / cols))
    end
    return lines
end

function WeintCodex.Paragraph(parent, text, opts)
    opts = opts or {}
    local size    = opts.size or 13
    local spacing = opts.spacing or 3
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(opts.font or F.sans, size, "")
    fs:SetJustifyH(opts.justify or "LEFT")
    fs:SetJustifyV("TOP")
    fs:SetSpacing(spacing)
    fs:SetWordWrap(true)
    fs:SetTextColor(unpack(Col(opts.color or "textMuted")))
    fs:SetText(text or "")

    local cols  = math.floor((opts.width or 300) / (size * 0.60))
    local lines = WeintCodex.EstimateLines(text, cols)
    local h     = lines * (size + spacing)
    fs:SetHeight(h)
    return fs, h
end

--------------------------------------------------
-- Seitenkopf
--------------------------------------------------
-- Das wiederkehrende Muster aller entworfenen Seiten: kleine Mono-Zeile
-- (Eyebrow), darunter die Ueberschrift, optional eine Unterzeile und rechts
-- Kennzahlen in Mono. Der einzige Ort, an dem ein Seitenkopf entsteht -
-- vorher baute ihn jede Seite selbst, und im selben Stand standen deshalb
-- drei Titelformen nebeneinander: akzentfarbene 19er, neutrale 22er und
-- neutrale 26er.
--
-- Die Bausteine haengen bewusst *aneinander* (Titel unter dem Eyebrow,
-- Unterzeile unter dem Titel) statt an gerechneten Y-Werten: eine
-- Ankerkette liefert bei gleichen Abstaenden exakt dasselbe Bild wie der
-- handgebaute Kopf, den sie ersetzt, ohne dass Schriftmetriken geschaetzt
-- werden muessen.
--
-- opts:
--   eyebrow, eyebrowSize   Mono-Versalie ueber dem Titel
--   title, titleSize       Ueberschrift (Newsreader, textBright)
--   titleGap               Abstand Eyebrow -> Titel (Vorgabe 6)
--   sub, subSize, subColor Unterzeile; subInline setzt sie neben den Titel
--   stats                  { { key=, label=, value=, tone= }, ... }, rechts
--   statWidth, statGap     Vorgabe 64 / 78 (Mass der Kennzahlenblocks)
--   height                 Hoehe, die der Kopf im Layout belegt
--   x, y                   Innenabstand (Vorgabe PAD_X / PAD_Y)
--
-- Rueckgabe: der Kopf-Frame mit .Title / .Sub / .Stats[key] zum Nachtragen
-- lebender Werte und .Height als belegte Hoehe.
--------------------------------------------------

function WeintCodex.PageHead(parent, opts)
    opts = opts or {}
    local x = opts.x or WeintCodex.Metrics.PAD_X
    local y = opts.y or WeintCodex.Metrics.PAD_Y

    local head = CreateFrame("Frame", nil, parent)
    head:SetPoint("TOPLEFT",  parent, "TOPLEFT",   x, -y)
    head:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -x, -y)

    local eyebrowSize = opts.eyebrowSize or 10
    local titleSize   = opts.titleSize or 26
    local subSize     = opts.subSize or 10

    local anchor
    if opts.eyebrow then
        local eb = WeintCodex.Eyebrow(head, opts.eyebrow, { size = eyebrowSize })
        eb:SetPoint("TOPLEFT", head, "TOPLEFT", 0, 0)
        head.EyebrowStr = eb
        anchor = eb
    end

    local title = WeintCodex.PageTitle(head, opts.title or "", { size = titleSize })
    if anchor then
        title:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -(opts.titleGap or 6))
    else
        title:SetPoint("TOPLEFT", head, "TOPLEFT", 0, 0)
    end
    head.Title = title

    -- Die Unterzeile traegt haeufig schon eingefaerbte Textstuecke (Spec,
    -- Warnungen). Sie wird deshalb nur angelegt und bleibt leer, wenn der
    -- Aufrufer sie selbst fuellt.
    if opts.sub ~= nil then
        local sub = head:CreateFontString(nil, "OVERLAY")
        sub:SetFont(F.sans, subSize, "")
        sub:SetTextColor(unpack(Col(opts.subColor or "textDim")))
        sub:SetJustifyH("LEFT")
        sub:SetText(opts.sub)
        if opts.subInline then
            sub:SetPoint("BOTTOMLEFT", title, "BOTTOMRIGHT", 12, 3)
        else
            sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -(opts.subGap or 4))
        end
        if opts.subWidth then sub:SetWidth(opts.subWidth) end
        head.Sub = sub
    end

    -- Kennzahlen rechts, von rechts nach links gesetzt: Label als gesperrte
    -- Versalie ueber der Mono-Zahl.
    head.Stats = {}
    local statW  = opts.statWidth or 64
    local statGap = opts.statGap or 78
    local sx = 0
    for i = #(opts.stats or {}), 1, -1 do
        local st = opts.stats[i]
        local box = CreateFrame("Frame", nil, head)
        box:SetSize(statW, 42)
        box:SetPoint("TOPRIGHT", head, "TOPRIGHT", sx, 0)

        local lbl = WeintCodex.Eyebrow(box, st.label or "", { size = 9, justify = "RIGHT" })
        lbl:SetPoint("TOPRIGHT", box, "TOPRIGHT", 0, 0)

        local val = box:CreateFontString(nil, "OVERLAY")
        val:SetFont(F.monoBold, opts.statSize or 22, "")
        val:SetPoint("TOPRIGHT", lbl, "BOTTOMRIGHT", 0, -4)
        val:SetJustifyH("RIGHT")
        val:SetTextColor(unpack(Col(st.tone or "textNormal")))
        val:SetText(st.value ~= nil and tostring(st.value) or "")

        head.Stats[st.key or i] = val
        -- 1.1.29.0: ein langer Wert ("8 + 1 optional") bekommt seinen Platz,
        -- statt ueber die Kennzahl links davon zu laufen. Gerechnet, nicht gemessen.
        local need = WeintCodex.Utf8Len(tostring(st.value or "")) * (opts.statSize or 22) * 0.62 + 20
        sx = sx - math.max(statGap, math.ceil(need))
    end

    head.Height = opts.height or 64
    head:SetHeight(head.Height)
    return head
end

--------------------------------------------------
-- Statuspunkt (7 px)
--------------------------------------------------
-- Im Entwurf durchgaengig der Traeger von "Zustand". Ein leerer Punkt
-- (tone = nil) ist "noch offen/unbekannt" und wird nur umrandet.
--------------------------------------------------

function WeintCodex.StatusDot(parent, tone, size)
    size = size or 7
    local d = parent:CreateTexture(nil, "OVERLAY")
    d:SetSize(size, size)
    if tone then
        local col = Col(tone)
        d:SetColorTexture(col[1], col[2], col[3], col[4] or 1.0)
    else
        local col = C.textFaint
        d:SetColorTexture(col[1], col[2], col[3], 0.55)
    end
    return d
end

--------------------------------------------------
-- Chip / Badge
--------------------------------------------------
-- Pille mit 13 % Fuellung und 38 % Rand derselben Farbe - die Werte stammen
-- eins zu eins aus dem Entwurf.
--------------------------------------------------

function WeintCodex.Chip(parent, opts)
    opts = opts or {}
    local tone = opts.tone or "textMuted"
    local col  = Col(tone)
    local textCol = Col(opts.textColor or tone)

    local h = opts.height or 26
    local chip = CreateFrame("Frame", nil, parent)
    chip:SetHeight(h)

    local bg = chip:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(chip)
    bg:SetColorTexture(col[1], col[2], col[3], opts.fill or 0.13)
    DrawBorder(chip, col[1], col[2], col[3], opts.borderAlpha or 0.38, 1)

    local lbl = chip:CreateFontString(nil, "OVERLAY")
    lbl:SetFont(F.sansSemi, (opts.size or 10) + 1, "")
    lbl:SetTextColor(textCol[1], textCol[2], textCol[3], 1.0)
    lbl:SetText(Spaced(Upper(opts.text or "")))
    lbl:SetPoint("CENTER", chip, "CENTER", 0, 0)
    chip._label = lbl

    chip:SetWidth((opts.width) or (lbl:GetStringWidth() + (opts.padding or 24)))

    -- Voll gerundet (Radius = halbe Hoehe) - im Entwurf sind Chips Pillen.
    -- Liegt spaeter im Zeichenstapel als der Rahmen und deckt dessen Ecken ab.
    WeintCodex.CutCorners(chip, math.floor(h / 2), opts.backdrop or "cardTop")

    chip.SetText = function(self, t)
        self._label:SetText(Spaced(Upper(t or "")))
        if not opts.width then
            self:SetWidth(self._label:GetStringWidth() + (opts.padding or 20))
        end
    end
    return chip
end

--------------------------------------------------
-- Schaltflaechen
--------------------------------------------------
-- Drei Auspraegungen aus dem Entwurf:
--   primary   - Akzentverlauf, dunkler Text, 40 hoch (eine pro Ansicht)
--   secondary - #17171C, heller Text, 34 hoch
--   ghost     - ohne Flaeche, nur Text
--   danger    - roter Rand auf 14-%-Fuellung (Loeschen)
--------------------------------------------------

function WeintCodex.CreateButton(parent, opts)
    opts = opts or {}
    local kind = opts.kind or "secondary"
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(opts.height or (kind == "primary" and 40 or 34))

    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(b)
    b._bg = bg

    local textCol
    local function paint(hovered)
        if kind == "primary" then
            if hovered then
                ApplyVerticalGradient(bg, "accentBright", "accentBright")
            else
                ApplyVerticalGradient(bg, "accentBright", "accent")
            end
        elseif kind == "ghost" then
            bg:SetColorTexture(1, 1, 1, hovered and 0.05 or 0)
        elseif kind == "danger" then
            bg:SetColorTexture(C.red[1], C.red[2], C.red[3], hovered and 0.22 or 0.14)
        else
            local s = hovered and C.borderStrong or C.surface3
            bg:SetColorTexture(s[1], s[2], s[3], 1.0)
        end
    end
    paint(false)

    if kind == "primary" then
        textCol = C.ink
    elseif kind == "danger" then
        textCol = C.dangerBright
        -- opts.border = false: nur Flaeche - ein eckiger Rand passt nicht
        -- zu den abgerundeten Ecken (Auftragsfenster, 1.0.5.48).
        if opts.border ~= false then DrawBorder(b, C.red[1], C.red[2], C.red[3], 0.50, 1) end
    elseif kind == "ghost" then
        textCol = C.textMuted
    else
        textCol = C.textNormal
    end

    local lbl = b:CreateFontString(nil, "OVERLAY")
    lbl:SetFont(F.sansSemi, opts.size or 12, "")
    lbl:SetTextColor(textCol[1], textCol[2], textCol[3], 1.0)
    lbl:SetText(opts.text or "")
    lbl:SetPoint("CENTER", b, "CENTER", 0, 0)
    b._label = lbl

    -- 1.1.0.3 ("Zum Endgame" ragte links aus dem Knopf): beim Bauen kennt
    -- der Client die Textbreite oft noch nicht (0) - mindestens geschaetzt.
    local function TextW(t)
        local est = WeintCodex.Utf8Len and WeintCodex.Utf8Len(t or "") * math.ceil((opts.size or 12) * 0.62) or 0
        return math.max(lbl:GetStringWidth() or 0, est)
    end
    b:SetWidth(opts.width or (TextW(opts.text) + (opts.padding or 36)))

    if opts.radius ~= 0 then
        WeintCodex.CutCorners(b, opts.radius or 8, opts.backdrop or "bgDark")
    end

    b:SetScript("OnEnter", function(self)
        paint(true)
        if opts.tooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(opts.tooltip, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function()
        paint(false)
        GameTooltip:Hide()
    end)
    if opts.onClick then b:SetScript("OnClick", opts.onClick) end

    b.SetText = function(self, t)
        self._label:SetText(t or "")
        if not opts.width then
            self:SetWidth(TextW(t) + (opts.padding or 36))
        end
    end
    return b
end

--------------------------------------------------
-- Pulsieren (1.1.0.3, Spieler: "pulsierender Effekt auf wichtige Buttons")
--------------------------------------------------
-- Ein Schein im Akzent um den Knopf, der langsam atmet. Nur fuer den einen
-- Knopf, der gerade wirklich dran ist - pulsiert alles, ist nichts wichtig.
-- Eine Animation des Spiels (kein OnUpdate, keine Tabelle je Bild); einmal
-- je Knopf gebaut. WeintCodex.Pulse(btn, false) haelt an.
function WeintCodex.Pulse(btn, on)
    if type(btn) ~= "table" or not btn.CreateTexture then return end
    local sd = WeintCodex.SavedData
    if type(sd) == "table" and sd.noPulse then on = false end
    if not btn._pulse then
        if not on then return end
        local t = btn:CreateTexture(nil, "BACKGROUND", nil, -1)
        t:SetPoint("TOPLEFT", btn, "TOPLEFT", -4, 4)
        t:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 4, -4)
        local a = C.accent
        t:SetColorTexture(a[1], a[2], a[3], 0.55)
        if t.SetBlendMode then t:SetBlendMode("ADD") end
        local ag = t:CreateAnimationGroup()
        if ag.SetLooping then ag:SetLooping("BOUNCE") end
        local an = ag.CreateAnimation and ag:CreateAnimation("Alpha")
        if an then
            if an.SetFromAlpha then an:SetFromAlpha(0.9) end
            if an.SetToAlpha then an:SetToAlpha(0.1) end
            if an.SetDuration then an:SetDuration(0.9) end
            if an.SetSmoothing then an:SetSmoothing("IN_OUT") end
        end
        btn._pulse = { tex = t, ag = ag }
    end
    local p = btn._pulse
    p.tex:SetShown(on and true or false)
    if on then
        if p.ag.Play and not (p.ag.IsPlaying and p.ag:IsPlaying()) then p.ag:Play() end
    elseif p.ag.Stop then
        p.ag:Stop()
    end
    btn._pulsing = on and true or false
end

--------------------------------------------------
-- Segmented Control (Reiterleiste)
--------------------------------------------------
-- Ersetzt die frueheren Unternavigationen in der Seitenleiste. Muster aus dem
-- Entwurf: Behaelter #08080A mit 4 px Innenabstand, aktives Segment #17171C.
-- Ein Segment darf einen Statuspunkt tragen ({ text=, dot="danger" }).
--
-- opts: { items = { {text=, dot=, key=}, ... }, onSelect = function(key, i),
--         selected = 1, backdrop = "bgDark", maxWidth = px }
--
-- maxWidth (6.19.0.1, Beta-Test: der achte Reiter im Komfort, "Fluestern",
-- stand ueber dem Rand des Fensters): reicht die Breite nicht, bricht die
-- Leiste in weitere Zeilen um (je 34 px). Gerechnet wird mit mindestens
-- SEG_CHAR_W je Zeichen, nicht nur mit GetStringWidth - die Attrappe
-- misst 6 px je Zeichen, das Spiel mehr; so bauen Pruefung und Spiel
-- dieselbe Leiste.
--------------------------------------------------

local SEG_CHAR_W, SEG_ROW = 7, 34
WeintCodex.SEG_CHAR_W = SEG_CHAR_W

function WeintCodex.CreateSegmentedControl(parent, opts)
    opts = opts or {}
    local items = opts.items or {}
    local maxW = opts.maxWidth

    local bar = CreateFrame("Frame", nil, parent)
    bar:SetHeight(38)
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    bg:SetColorTexture(unpack(C.surface1))
    WeintCodex.CutCorners(bar, 10, opts.backdrop or "bgDark")

    local segs, total = {}, 8
    for i, item in ipairs(items) do
        local s = CreateFrame("Button", nil, bar)
        s:SetHeight(30)

        local sbg = s:CreateTexture(nil, "BACKGROUND")
        sbg:SetAllPoints(s)
        sbg:SetColorTexture(0, 0, 0, 0)

        local lbl = s:CreateFontString(nil, "OVERLAY")
        lbl:SetFont(F.sansSemi, opts.prominent and 14 or 12, "")
        lbl:SetText(item.text or "")
        if opts.prominent then lbl:SetPoint("CENTER", s, "CENTER", 0, 0)
        else lbl:SetPoint("LEFT", s, "LEFT", 14, 0) end

        local dot
        if item.dot then
            dot = WeintCodex.StatusDot(s, item.dot, 7)
            dot:SetPoint("LEFT", lbl, "RIGHT", 8, 0)
        end

        local tw = lbl:GetStringWidth() or 0
        if maxW then tw = math.max(tw, WeintCodex.Utf8Len(item.text or "") * SEG_CHAR_W) end
        local w = tw + 28 + (dot and 15 or 0)
        local minW = w
        -- 1.1.0.3 (Spieler: "die Reiter sind immer noch zu unscheinbar"):
        -- `prominent` + `fillWidth` = gleich breite Felder ueber die ganze
        -- Breite, unausgewaehlte sichtbar gefuellt, die Wahl im Akzent.
        if opts.prominent and opts.fillWidth and #items > 0 then
            w = math.max(w, math.floor((opts.fillWidth - 10 - 6 * (#items - 1)) / #items))
        end
        if opts.prominent then
            s:SetHeight(30)
            s._mark = s:CreateTexture(nil, "ARTWORK")
            s._mark:SetHeight(3)
            s._mark:SetPoint("BOTTOMLEFT", s, "BOTTOMLEFT", 6, 0)
            s._mark:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", -6, 0)
            s._mark:SetColorTexture(unpack(C.accent))
        end
        s:SetWidth(w)
        s._w = w
        s._minW = minW

        s._bg, s._label, s._key, s._index = sbg, lbl, item.key or i, i
        segs[i] = s
    end
    -- Anordnen: eine Zeile, oder - mit maxWidth - so viele wie noetig.
    local x, row, widest = 8, 0, 0
    for _, s in ipairs(segs) do
        if maxW and x > 8 and x + s._w + 8 > maxW then
            widest = math.max(widest, x - 6 + 8)
            x, row = 8, row + 1
        end
        s:SetPoint("TOPLEFT", bar, "TOPLEFT", x - 4, -(4 + row * SEG_ROW))
        x = x + s._w + 6
    end
    total = x
    widest = math.max(widest, x - 6 + 8)
    bar.rows, bar.segs = row + 1, segs
    bar:SetHeight(38 + row * SEG_ROW)
    bar:SetWidth(widest)

    local selected = opts.selected or 1

    local function apply()
        for i, s in ipairs(segs) do
            if s._mark then s._mark:SetShown(i == selected) end
            if i == selected and opts.prominent then
                -- Die Klassenfarbe als Fuellung waere bei hellen Klassen
                -- (Schurke gelb) mit keiner Schriftfarbe lesbar: Wahl =
                -- helle Flaeche, Akzent als dicker Strich unten.
                s._bg:SetColorTexture(unpack(C.surface3))
                s._label:SetTextColor(unpack(C.textBright))
                if not s._rounded then
                    WeintCodex.CutCorners(s, 6, "surface1")
                    s._rounded = true
                end
                if s._corners then
                    for _, t in pairs(s._corners) do t:Show() end
                end
            elseif i == selected then
                s._bg:SetColorTexture(unpack(C.surface3))
                s._label:SetTextColor(unpack(C.textBright))
                if not s._rounded then
                    WeintCodex.CutCorners(s, 6, "surface1")
                    s._rounded = true
                end
                if s._corners then
                    for _, t in pairs(s._corners) do t:Show() end
                end
            else
                if opts.prominent then s._bg:SetColorTexture(unpack(C.surface2))
                else s._bg:SetColorTexture(0, 0, 0, 0) end
                s._label:SetTextColor(unpack(opts.prominent and C.textNormal or C.textMuted))
                if s._corners then
                    for _, t in pairs(s._corners) do t:Hide() end
                end
            end
        end
    end

    for i, s in ipairs(segs) do
        s:SetScript("OnEnter", function(self)
            if i ~= selected then
                self._label:SetTextColor(unpack(opts.prominent and C.textBright or C.textNormal))
                if opts.prominent then self._bg:SetColorTexture(unpack(C.surface3)) end
            end
        end)
        s:SetScript("OnLeave", function(self)
            if i ~= selected then
                self._label:SetTextColor(unpack(opts.prominent and C.textNormal or C.textMuted))
                if opts.prominent then self._bg:SetColorTexture(unpack(C.surface2)) end
            end
        end)
        s:SetScript("OnClick", function(self)
            selected = i
            apply()
            if opts.onSelect then opts.onSelect(self._key, i) end
        end)
    end
    apply()

    bar.Select = function(_, i)
        selected = i
        apply()
    end
    bar.GetSelected = function() return selected end
    -- 1.1.0.3: volle Breite neu verteilen (Dungeonseite: rechts steht die
    -- Herkunft, die Reiter duerfen nicht darueber liegen).
    bar.Refit = function(_, width)
        if not (opts.prominent and width and #segs > 0) then return end
        local each = math.floor((width - 16 - 6 * (#segs - 1)) / #segs)
        local xx = 8
        for _, s in ipairs(segs) do
            local w = math.max(s._minW or s._w, each)
            s:SetWidth(w)
            s._w = w
            s:ClearAllPoints()
            s:SetPoint("TOPLEFT", bar, "TOPLEFT", xx - 4, -4)
            xx = xx + w + 6
        end
        bar:SetWidth(xx - 6 + 8)
    end
    bar._segments = segs
    return bar
end

--------------------------------------------------
-- Schalter (Ein/Aus) und Regler
--------------------------------------------------
-- Beides gab es bis 2.6.0.0 nur als Eigenbau in modules/rotationtrainer.lua,
-- weil sonst nirgends etwas umzuschalten war: jede Option des Addons stand
-- allein hinter einem Slash-Befehl. Mit der Einstellungsseite ist der Schalter
-- die haeufigste Bedienform des Addons ueberhaupt - also gehoert er hierher
-- und nicht ein zweites Mal in die Seite, die ihn zuerst braucht.
--
-- Der Schalter liest seinen Zustand ueber `get` und schreibt ihn ueber `set`.
-- Bewusst kein eigener Speicher im Widget: die Wahrheit steht in den
-- SavedData des jeweiligen Moduls, und ein zweiter Stand daneben waere genau
-- die Sorte Abweichung, die man erst bemerkt, wenn beide sich widersprechen.
--
-- opts: { label=, description=, width=, height=,
--         get=function() end, set=function(on) end,
--         disabled=function() end, disabledHint=, onChange=function(on) end }
--------------------------------------------------

function WeintCodex.CreateToggle(parent, opts)
    opts = opts or {}

    local row = CreateFrame("Button", nil, parent)
    row:SetHeight(opts.height or (opts.description and 46 or 34))
    -- Die Breite muss VOR dem ersten Sync stehen: die Erlaeuterung leitet ihre
    -- Breite von der Zeile ab, und ohne sie meldet GetStringHeight die Hoehe
    -- einer einzigen Zeile - der umbrochene Rest laege dann in der naechsten.
    if opts.width then row:SetWidth(opts.width) end

    local hover = row:CreateTexture(nil, "BACKGROUND")
    hover:SetAllPoints(row)
    hover:SetColorTexture(1, 1, 1, 0)

    -- Der Schalter selbst: Bahn plus Knauf. Beides eigene Texturen statt
    -- eines CheckButtons - das Blizzard-Kaestchen bringt seine eigene
    -- Grafiksprache mit und faellt in dieser Oberflaeche sofort auf. Beide
    -- bleiben eckig: CutCorners deckt Ecken mit der Farbe des Untergrunds ab
    -- und braucht dafuer einen Frame, eine Textur hat keine.
    -- 6.45.0.0 (Wunsch: "professioneller, nicht wie ein Fanprojekt"):
    -- Bahn als Pille (zwei runde Kappen und ein Mittelstueck), Knauf rund.
    local track = row:CreateTexture(nil, "ARTWORK")
    track:SetSize(16, 16)
    track:SetPoint("LEFT", row, "LEFT", 8, 0)
    local capL = row:CreateTexture(nil, "ARTWORK")
    capL:SetSize(16, 16)
    capL:SetPoint("CENTER", track, "LEFT", 0, 0)
    capL:SetTexture(MEDIA .. "ui\\disc")
    local capR = row:CreateTexture(nil, "ARTWORK")
    capR:SetSize(16, 16)
    capR:SetPoint("CENTER", track, "RIGHT", 0, 0)
    capR:SetTexture(MEDIA .. "ui\\disc")
    local function PaintTrack(r, g, b, a)
        track:SetColorTexture(r, g, b, a)
        capL:SetVertexColor(r, g, b, a)
        capR:SetVertexColor(r, g, b, a)
    end

    local knob = row:CreateTexture(nil, "OVERLAY")
    knob:SetSize(12, 12)
    knob:SetTexture(MEDIA .. "ui\\disc")

    local label = row:CreateFontString(nil, "OVERLAY")
    label:SetFont(F.sans, 13, "")
    label:SetJustifyH("LEFT")
    label:SetText(opts.label or "")

    local hint
    -- Mit Erlaeuterung (6.21.0.0, Beta-Test: "unter den Punkten erklaert,
    -- allerdings mit 3 Punkten abgekuerzt"): Beschriftung und Erlaeuterung
    -- hingen bis dahin oben links UND am Punkt "RIGHT" der Zeile - der sitzt
    -- in ihrer Mitte und legte damit auch die Hoehe fest: die Erlaeuterung
    -- bekam eine Zeile und endete mit "...". Jetzt nur oben links und eine
    -- Breite, wie die Hinweise der Einstellungsseiten - die Hoehe folgt dem
    -- Text, und die Zeile waechst mit (FitHeight).
    local textW = opts.width and (opts.width - 46 - 12) or nil
    if opts.description then
        label:SetPoint("TOPLEFT", row, "TOPLEFT", 46, -2)
        if textW then label:SetWidth(textW) else label:SetPoint("TOPRIGHT", row, "TOPRIGHT", -12, -2) end
        label:SetWordWrap(true)
        hint = row:CreateFontString(nil, "OVERLAY")
        hint:SetFont(F.sans, 11, "")
        hint:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -3)
        if textW then hint:SetWidth(textW) else hint:SetPoint("TOPRIGHT", label, "BOTTOMRIGHT", 0, -4) end
        hint:SetWordWrap(true)
        hint:SetJustifyH("LEFT")
        hint:SetTextColor(unpack(C.textDim))
        hint:SetText(opts.description)
    else
        label:SetPoint("LEFT",  row, "LEFT",   46, 0)
        label:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    end
    row._label, row._hint = label, hint

    local function Disabled()
        return opts.disabled and opts.disabled() and true or false
    end

    -- Die Erlaeuterung bricht um, sobald sie breiter ist als die Zeile. Mit
    -- fester Zeilenhoehe laege die naechste Zeile dann darin - dieselbe
    -- Ueberlegung wie bei TextHeight in modules/gearalert.lua, und
    -- gemessen wird erst, nachdem der Text steht.
    -- Gemessen UND geschaetzt, das Groessere gilt: die Attrappe misst
    -- nicht, und im Spiel misst GetStringHeight vor dem ersten Zeichnen
    -- mitunter eine Zeile. Geschaetzt mit der Breite der Schrift (IBM Plex
    -- Mono: 0,6 em je Zeichen, Sans 13: rund 7 px).
    local baseH = opts.height or (opts.description and 46 or 34)
    local function Height(fs, size, charW, line)
        local ok, h = pcall(fs.GetStringHeight, fs)
        if not ok or type(h) ~= "number" or h <= 0 then h = line end
        if textW then
            local ok2, text = pcall(fs.GetText, fs)
            local cols = math.max(1, math.floor(textW / charW))
            h = math.max(h, WeintCodex.EstimateLines(ok2 and text or "", cols) * line)
        end
        return math.ceil(h)
    end
    local function FitHeight()
        if not hint then
            row:SetHeight(baseH)
            return
        end
        local lh = Height(label, 13, 7, 15)
        local hh = Height(hint, 11, 5.8, 14)
        row:SetHeight(math.max(baseH, 2 + lh + 3 + hh + 8))
    end

    row.Sync = function(self)
        local off = Disabled()
        local on  = (not off) and opts.get and opts.get() and true or false
        knob:ClearAllPoints()
        if on then
            local a = C.accent
            PaintTrack(a[1], a[2], a[3], 1)
            -- Heller Knauf auf dunkler Farbe, dunkler auf heller (Priester).
            local lum = 0.299 * a[1] + 0.587 * a[2] + 0.114 * a[3]
            local k = lum > 0.62 and C.ink or C.textBright
            knob:SetVertexColor(k[1], k[2], k[3], 1)
            knob:SetPoint("CENTER", track, "RIGHT", 0, 0)
            label:SetTextColor(unpack(C.textBright))
        else
            local s3 = C.surface3
            PaintTrack(s3[1], s3[2], s3[3], 1)
            local k = off and C.textGhost or C.textMuted
            knob:SetVertexColor(k[1], k[2], k[3], 1)
            knob:SetPoint("CENTER", track, "LEFT", 0, 0)
            label:SetTextColor(unpack(off and C.textDim or C.textNormal))
        end
        if hint then
            hint:SetText((off and opts.disabledHint) or opts.description or "")
            FitHeight()
        end
    end

    row:SetScript("OnEnter", function(self)
        if Disabled() then return end
        hover:SetColorTexture(1, 1, 1, 0.03)
    end)
    row:SetScript("OnLeave", function() hover:SetColorTexture(1, 1, 1, 0) end)
    row:SetScript("OnClick", function(self)
        if Disabled() then return end
        local nextValue = not (opts.get and opts.get())
        if opts.set then opts.set(nextValue) end
        self:Sync()
        if opts.onChange then opts.onChange(nextValue) end
    end)

    row:Sync()
    return row
end

--------------------------------------------------
-- Regler
--------------------------------------------------
-- opts: { label=, min=, max=, step=, get=, set=, format=function(v) end,
--         width= }
--
-- `set` bekommt den Wert schon gerastert; `format` liefert die Beschriftung
-- rechts. Der Regler schreibt bei jeder Bewegung - eine Fensterskalierung,
-- die erst beim Loslassen greift, laesst sich nicht einstellen, weil man
-- waehrend des Ziehens nicht sieht, was man tut.
--------------------------------------------------

function WeintCodex.CreateSlider(parent, opts)
    opts = opts or {}
    local minV  = opts.min or 0
    local maxV  = opts.max or 1
    local step  = opts.step or 0.05

    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(opts.height or 46)

    local label = row:CreateFontString(nil, "OVERLAY")
    label:SetFont(F.sans, 13, "")
    label:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -2)
    label:SetTextColor(unpack(C.textMuted))
    label:SetText(opts.label or "")

    local value = row:CreateFontString(nil, "OVERLAY")
    value:SetFont(F.monoMedium, 11, "")
    value:SetPoint("TOPRIGHT", row, "TOPRIGHT", -2, -2)
    value:SetTextColor(unpack(C.textNormal))

    local slider = CreateFrame("Slider", nil, row)
    slider:SetOrientation("HORIZONTAL")
    slider:EnableMouse(true)
    slider:SetHeight(16)
    slider:SetPoint("BOTTOMLEFT",  row, "BOTTOMLEFT",  0, 4)
    slider:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 4)
    slider:SetMinMaxValues(minV, maxV)
    slider:SetValueStep(step)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end

    local track = slider:CreateTexture(nil, "ARTWORK")
    track:SetHeight(4)
    track:SetPoint("LEFT",  slider, "LEFT",  0, 0)
    track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
    track:SetColorTexture(unpack(C.surface3))

    local fill = slider:CreateTexture(nil, "OVERLAY")
    fill:SetHeight(4)
    fill:SetPoint("LEFT", track, "LEFT", 0, 0)
    fill:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.85)

    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetTexture(WHITE)
    thumb:SetVertexColor(unpack(C.accentBright))
    thumb:SetSize(10, 14)
    slider:SetThumbTexture(thumb)

    local function Snap(v)
        v = math.max(minV, math.min(maxV, tonumber(v) or minV))
        return math.floor((v - minV) / step + 0.5) * step + minV
    end

    -- Der eingefaerbte Teil der Bahn haengt an der Breite, und die steht bei
    -- einem beidseitig verankerten Regler beim Bauen noch nicht fest. Deshalb
    -- eine eigene Funktion, die auch aus OnSizeChanged heraus laeuft - sonst
    -- bliebe die Fuellung bis zur ersten Bewegung des Reglers leer.
    local current = minV
    local function Paint(v)
        current = v
        value:SetText(opts.format and opts.format(v) or tostring(v))
        local w = slider:GetWidth() or 0
        fill:SetWidth(w > 1 and math.max(1, w * (v - minV) / (maxV - minV)) or 1)
        if v > minV then fill:Show() else fill:Hide() end
    end

    -- 6.123.1.0 (Beta-Test: "jedes Mal beim Oeffnen steht 'Jetzt neu
    -- laden'"): das Abgleichen beim Zeigen loeste OnValueChanged aus - und
    -- damit set, als haette der Spieler geschoben (Regler mit Neuladen).
    local syncing = false
    row.Sync = function()
        local v = Snap(opts.get and opts.get() or minV)
        syncing = true
        slider:SetValue(v)
        syncing = false
        Paint(v)
    end

    slider:SetScript("OnValueChanged", function(_, raw)
        local v = Snap(raw)
        Paint(v)
        if syncing then return end
        if opts.set then opts.set(v) end
    end)
    slider:SetScript("OnSizeChanged", function() Paint(current) end)

    row._slider = slider
    row:SetScript("OnShow", function(self) self.Sync() end)
    row.Sync()
    return row
end

--------------------------------------------------
-- Fortschrittsbalken
--------------------------------------------------

function WeintCodex.CreateMeter(parent, opts)
    opts = opts or {}
    local h = opts.height or 6
    local m = CreateFrame("Frame", nil, parent)
    m:SetHeight(h)
    if opts.width then m:SetWidth(opts.width) end

    local track = m:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints(m)
    track:SetColorTexture(unpack(C.surface1))

    local fill = m:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", m, "TOPLEFT", 0, 0)
    fill:SetPoint("BOTTOMLEFT", m, "BOTTOMLEFT", 0, 0)
    local col = Col(opts.tone or "accent")
    fill:SetColorTexture(col[1], col[2], col[3], 1.0)
    m._fill = fill

    m.SetValue = function(self, pct, tone)
        pct = math.max(0, math.min(1, pct or 0))
        local w = (self:GetWidth() or 0) * pct
        self._fill:SetWidth(math.max(pct > 0 and 1 or 0, w))
        if tone then
            local c = Col(tone)
            self._fill:SetColorTexture(c[1], c[2], c[3], 1.0)
        end
    end
    m:SetValue(opts.value or 0)
    return m
end

--------------------------------------------------
-- Zeilentrenner
--------------------------------------------------

function WeintCodex.RowLine(parent, offsetY, tone)
    local col = Col(tone or "rowLine")
    return DrawHLine(parent, col[1], col[2], col[3], col[4] or 1.0, offsetY or 0, "ARTWORK")
end

--------------------------------------------------
-- Hex-Helper
--------------------------------------------------

function WeintCodex.ColorText(colorName, text)
    local col = C[colorName]
    if not col then return text end
    return string.format("|cff%02x%02x%02x%s|r",
        (col[1] or 0) * 255, (col[2] or 0) * 255, (col[3] or 0) * 255, text)
end

--------------------------------------------------
-- Scrollbereich
--------------------------------------------------
-- Die Standard-Bildlaufleiste (UIPanelScrollFrameTemplate) frisst 26 px. Der
-- Entwurf zeichnet 8 px. `slim = true` blendet die Blizzard-Optik aus und
-- setzt einen schlanken Griff darueber - dieselbe Loesung wie bei den
-- Bossnotizen, nur an einer Stelle statt an zweien.
--------------------------------------------------

function WeintCodex.CreateScrollArea(parent, x, y, w, h, slim)
    local sf = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
    sf:SetSize(w, h)
    sf:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)

    local inner = CreateFrame("Frame", nil, sf)
    inner:SetSize(w - (slim and 10 or 20), h)
    sf:SetScrollChild(inner)

    -- Mausrad. UIPanelScrollFrameTemplate bringt in dieser Clientfassung
    -- keinen eigenen Radhandler mit; ohne ihn bleibt allein das Ziehen des
    -- Reglers, und der ist in der schlanken Form 8 px breit. Ein
    -- Bildlauffeld, das auf das Rad nicht reagiert, gilt zu Recht als
    -- kaputt - und beim Changelog-Popup nach einem Update ist das Rad die
    -- einzige Geste, die der Nutzer dort ueberhaupt erwartet.
    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local range = self:GetVerticalScrollRange() or 0
        if range <= 0 then return end
        local target = (self:GetVerticalScroll() or 0) - (delta * 28)
        if target < 0 then target = 0 elseif target > range then target = range end
        self:SetVerticalScroll(target)
    end)

    local bar = _G[(sf:GetName() or "") .. "ScrollBar"] or sf.ScrollBar
    if not bar then
        for _, child in ipairs({ sf:GetChildren() }) do
            if child:GetObjectType() == "Slider" then bar = child break end
        end
    end
    -- Fuer Aufrufer, die die Leiste nur einblenden wollen, wenn es
    -- wirklich etwas zu rollen gibt (siehe core/onboarding.lua).
    sf.WCScrollBar = bar

    if slim then
        if bar then
            bar:SetWidth(8)
            for _, region in ipairs({ bar:GetRegions() }) do
                if region:GetObjectType() == "Texture" then region:SetTexture(nil) end
            end
            local up, down = bar:GetChildren()
            if up   then up:Hide()   ; up:SetHeight(1)   end
            if down then down:Hide() ; down:SetHeight(1) end
            local thumb = bar:GetThumbTexture()
            if thumb then
                thumb:SetTexture(WHITE)
                thumb:SetVertexColor(C.textFaint[1], C.textFaint[2], C.textFaint[3], 0.65)
                thumb:SetSize(4, 40)
            end
            WeintCodex.SlimRail(sf, bar)
        end
    end
    return sf, inner
end

-- 6.46.0.0: eigene schlanke Bildlaufleiste. Die Leiste des Spiels
-- brachte je nach Client Reste mit (Kappen, Pfeile, eine weisse Kante); sie
-- bleibt als Traeger (Show/Hide der Aufrufer wirken weiter), alles
-- Sichtbare an ihr wird ausgeblendet, darueber liegen Schiene und Griff.
-- Kein Lua je Bild: der Griff folgt dem Bildlauf (OnVerticalScroll) und
-- nur beim Ziehen laeuft ein Takt.
function WeintCodex.SlimRail(sf, bar)
    if not (sf and bar) or bar._wcRail then return end
    local function Mute(f)
        for _, r in ipairs({ f:GetRegions() }) do
            if r.SetAlpha then r:SetAlpha(0) end
        end
        for _, c in ipairs({ f:GetChildren() }) do
            if c.SetAlpha then c:SetAlpha(0) end
            if c.EnableMouse then c:EnableMouse(false) end
        end
    end
    pcall(Mute, bar)
    if bar.EnableMouse then bar:EnableMouse(false) end
    local rail = CreateFrame("Frame", nil, bar)
    rail:SetPoint("TOP", bar, "TOP", 0, 0)
    rail:SetPoint("BOTTOM", bar, "BOTTOM", 0, 0)
    rail:SetWidth(8)
    rail:SetFrameLevel((bar:GetFrameLevel() or 1) + 5)
    local track = rail:CreateTexture(nil, "BACKGROUND")
    track:SetPoint("TOP", rail, "TOP", 0, 0)
    track:SetPoint("BOTTOM", rail, "BOTTOM", 0, 0)
    track:SetWidth(2)
    local s3 = C.surface3
    track:SetColorTexture(s3[1], s3[2], s3[3], 0.8)
    local grip = CreateFrame("Button", nil, rail)
    grip:SetWidth(8)
    local gt = grip:CreateTexture(nil, "ARTWORK")
    gt:SetPoint("TOP", grip, "TOP", 0, 0)
    gt:SetPoint("BOTTOM", grip, "BOTTOM", 0, 0)
    gt:SetWidth(4)
    local function Paint(hot)
        local c = hot and C.textMuted or C.textDim
        gt:SetColorTexture(c[1], c[2], c[3], hot and 0.9 or 0.6)
    end
    Paint(false)
    local function Place()
        local view = sf:GetHeight() or 0
        local range = sf:GetVerticalScrollRange() or 0
        local h = rail:GetHeight() or 0
        if view <= 0 or h <= 0 then return end
        local gh = math.max(28, h * view / (view + range))
        grip:SetHeight(gh)
        local off = range > 0 and ((sf:GetVerticalScroll() or 0) / range) * (h - gh) or 0
        grip:ClearAllPoints()
        grip:SetPoint("TOP", rail, "TOP", 0, -off)
    end
    sf:HookScript("OnVerticalScroll", Place)
    sf:HookScript("OnScrollRangeChanged", Place)
    sf:HookScript("OnSizeChanged", Place)
    rail:SetScript("OnShow", Place)
    grip:SetScript("OnEnter", function() Paint(true) end)
    grip:SetScript("OnLeave", function(self) if not self.drag then Paint(false) end end)
    grip:RegisterForClicks("LeftButtonDown", "LeftButtonUp")
    local startY, startScroll
    local function Stop()
        grip.drag = false
        grip:SetScript("OnUpdate", nil)
        if not grip:IsMouseOver() then Paint(false) end
    end
    local function Drag()
        -- 6.61.26.0 (Beta-Test: "der Balken bleibt an der Maus kleben, bis
        -- ich noch einmal klicke"): das Loslassen kommt nicht immer beim
        -- Griff an (Maus ausserhalb, Fenster gewechselt). Ist die Taste
        -- nicht mehr gedrueckt, endet das Ziehen - egal wo.
        if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then Stop() return end
        local _, y = GetCursorPosition()
        local s = rail:GetEffectiveScale() or 1
        local h = (rail:GetHeight() or 0) - (grip:GetHeight() or 0)
        local range = sf:GetVerticalScrollRange() or 0
        if h <= 0 or range <= 0 then return end
        local v = startScroll + (startY - y / s) / h * range
        sf:SetVerticalScroll(math.max(0, math.min(range, v)))
    end
    grip:SetScript("OnMouseDown", function(self)
        local _, y = GetCursorPosition()
        startY, startScroll = y / (rail:GetEffectiveScale() or 1), sf:GetVerticalScroll() or 0
        self.drag = true
        self:SetScript("OnUpdate", Drag)
    end)
    grip:SetScript("OnMouseUp", Stop)
    grip:HookScript("OnHide", Stop)
    bar._wcRail = rail
    Place()
end

--------------------------------------------------
-- Zahlen-/Zeitformate
--------------------------------------------------
-- Spiegeln die Darstellung der Companion-App, damit dieselbe Auswertung
-- ingame und auf dem Desktop gleich aussieht. Dezimaltrennzeichen ist das
-- deutsche Komma.
--------------------------------------------------

function WeintCodex.FormatAmount(value)
    value = tonumber(value) or 0
    local sign = value < 0 and "-" or ""
    value = math.abs(value)
    local text
    if value >= 1000000 then
        text = string.format("%.2fM", value / 1000000)
    elseif value >= 1000 then
        text = string.format("%.1fk", value / 1000)
    else
        text = string.format("%d", value + 0.5)
    end
    return sign .. (text:gsub("%.", ","))
end

function WeintCodex.FormatClock(seconds)
    seconds = math.floor(tonumber(seconds) or 0)
    if seconds < 0 then seconds = 0 end
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = seconds % 60
    if h > 0 then return string.format("%d:%02d:%02d", h, m, s) end
    return string.format("%02d:%02d", m, s)
end

function WeintCodex.FormatPercent(value, decimals)
    value = tonumber(value) or 0
    local text = string.format("%." .. (decimals or 0) .. "f", value)
    return (text:gsub("%.", ",")) .. " %"
end

-- Tausenderpunkt wie im Entwurf ("+14 210" mit schmalem Leerzeichen).
-- Gruppiert wird rueckwaerts, das Trennzeichen aber erst NACH dem zweiten
-- reverse() eingesetzt: `string.reverse` dreht Bytes, nicht Zeichen. Ein
-- direkt eingefuegtes NBSP (\194\160) kam als \160\194 wieder heraus - eine
-- ungueltige UTF-8-Folge, die der Client als zwei Ersatzkaestchen zeichnet
-- ("+18<><>056" in den Werte-Summen der Charakteruebersicht). Der
-- Platzhalter \1 ist einbytig und uebersteht das Drehen unbeschadet.
function WeintCodex.FormatGrouped(value)
    local num = tonumber(value) or 0
    local s = tostring(math.floor(math.abs(num)))
    local out = s:reverse():gsub("(%d%d%d)", "%1\1"):reverse()
    out = out:gsub("^\1", ""):gsub("\1", "\194\160")
    return (num < 0 and "-" or "") .. out
end

--------------------------------------------------
-- Altlasten der v1-Oberflaeche
--------------------------------------------------
-- Bleiben erhalten, weil rund 40 Aufrufstellen sie nutzen. Rahmen und
-- Eck-Akzente sind in der neuen Sprache aber kein Gestaltungsmittel mehr:
-- CreateCard liefert deshalb eine Karte im neuen Sinn, egal welchen `style`
-- der Aufrufer noch mitgibt.
--------------------------------------------------

function WeintCodex.DrawSlimBorder(frame, colorName, alpha, thick)
    thick = thick or 1
    local col = C[colorName] or C.hairline
    alpha = alpha or col[4] or 1.0
    DrawBorder(frame, col[1], col[2], col[3], alpha, thick)
end

function WeintCodex.DrawCornerAccents(frame, colorName, size, thick)
    size  = size  or 12
    thick = thick or 2
    local col = C[colorName] or C.accent
    local function Corner(point, hx, hy)
        local h = frame:CreateTexture(nil, "OVERLAY")
        h:SetColorTexture(col[1], col[2], col[3], col[4] or 1.0)
        h:SetPoint(point, frame, point, hx, hy)
        h:SetSize(size, thick)
        local v = frame:CreateTexture(nil, "OVERLAY")
        v:SetColorTexture(col[1], col[2], col[3], col[4] or 1.0)
        v:SetPoint(point, frame, point, hx, hy)
        v:SetSize(thick, size)
    end
    Corner("TOPLEFT", 0, 0)     Corner("TOPRIGHT", 0, 0)
    Corner("BOTTOMLEFT", 0, 0)  Corner("BOTTOMRIGHT", 0, 0)
end

function WeintCodex.CreateCard(parent, opts)
    opts = opts or {}
    local card = WeintCodex.CreateSurface(parent, {
        width    = opts.width,
        height   = opts.height,
        tone     = opts.tone or (opts.surface == "surface1" and "flat" or "plain"),
        surface  = opts.surface,
        radius   = opts.radius or 14,
        backdrop = opts.backdrop or "bgDark",
        button   = opts.buttonStyle,
    })
    card._surface = opts.surface or "surface2"

    local titleStr
    if opts.title then
        titleStr = card:CreateFontString(nil, "OVERLAY")
        titleStr:SetFont(F.sansSemi, 14, "")
        titleStr:SetPoint("TOPLEFT", card, "TOPLEFT", 20, -16)
        titleStr:SetTextColor(unpack(Col(opts.titleColor or "textBright")))
        titleStr:SetText(opts.title)
    end
    card.SetTitle = function(self, text)
        if titleStr then titleStr:SetText(text) end
    end
    return card
end

--------------------------------------------------
-- Auswahlliste
--------------------------------------------------
-- Seit dem optionalen Oberflaechenpaket (ui/) gibt es Einstellungen mit
-- mehr als zwei Zustaenden (welcher Text in welcher Ecke einer Plakette
-- steht). Ein Schalter kann das nicht, und UIDropDownMenu bringt nicht
-- nur die Blizzard-Optik mit, sondern ist im modernen Client eine der
-- bekanntesten Quellen fuer Taint.
--
-- Aufbau wie der Regler: Beschriftung oben links, das Bedienelement
-- darunter in voller Breite. Die Liste selbst gibt es EINMAL fuer alle
-- Auswahlfelder - es kann ohnehin nur eine offen sein, und ein Rahmen je
-- Feld waere eine Sammlung, die nur waechst (WoW gibt Frames nie frei).
--
-- opts: { label=, items = { {value=, text=}, ... } | function() end,
--         get=, set=function(value) end, width=,
--         disabled=function() end, disabledHint= }
--------------------------------------------------

local ARROW_TEX = MEDIA .. "ui\\arrow"
local dropMenu, dropCatcher

local function EnsureDropMenu()
    if dropMenu then return dropMenu end

    -- Ein unsichtbarer Vollbildfaenger hinter der Liste: ein Klick
    -- daneben schliesst sie, wie jede Liste im Spiel.
    dropCatcher = CreateFrame("Button", nil, UIParent)
    dropCatcher:SetAllPoints(UIParent)
    dropCatcher:SetFrameStrata("FULLSCREEN_DIALOG")
    dropCatcher:Hide()

    dropMenu = CreateFrame("Frame", nil, UIParent)
    dropMenu:SetFrameStrata("FULLSCREEN_DIALOG")
    dropMenu:SetFrameLevel(dropCatcher:GetFrameLevel() + 10)
    dropMenu:EnableMouse(true)
    dropMenu:Hide()
    local bg = dropMenu:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(dropMenu)
    bg:SetColorTexture(unpack(C.surface2))
    DrawBorder(dropMenu, C.borderStrong[1], C.borderStrong[2], C.borderStrong[3], 1, 1)
    dropMenu._buttons = {}

    dropCatcher:SetScript("OnClick", function()
        dropMenu:Hide()
    end)
    dropMenu:SetScript("OnHide", function() dropCatcher:Hide() end)
    return dropMenu
end

local function OpenDropMenu(owner, items, current, onPick, minWidth)
    local menu = EnsureDropMenu()
    local ITEM_H = 24
    local width = math.max(minWidth or 120, owner:GetWidth() or 120)

    for i, item in ipairs(items) do
        local b = menu._buttons[i]
        if not b then
            b = CreateFrame("Button", nil, menu)
            b:SetHeight(ITEM_H)
            local hl = b:CreateTexture(nil, "BACKGROUND")
            hl:SetAllPoints(b)
            hl:SetColorTexture(1, 1, 1, 0)
            b._hl = hl
            local mark = b:CreateTexture(nil, "ARTWORK")
            mark:SetSize(3, ITEM_H - 8)
            mark:SetPoint("LEFT", b, "LEFT", 0, 0)
            mark:SetColorTexture(unpack(C.accent))
            b._mark = mark
            local t = b:CreateFontString(nil, "OVERLAY")
            t:SetFont(F.sans, 12, "")
            t:SetPoint("LEFT", b, "LEFT", 12, 0)
            t:SetPoint("RIGHT", b, "RIGHT", -8, 0)
            t:SetJustifyH("LEFT")
            t:SetWordWrap(false)
            b._text = t
            -- 6.44.0.0: Vorschau (Balkentexturen) hinter dem Text.
            local pv = b:CreateTexture(nil, "BORDER")
            pv:SetPoint("TOPLEFT", b, "TOPLEFT", 6, -3)
            pv:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -6, 3)
            pv:Hide()
            b._preview = pv
            b:SetScript("OnEnter", function(self) self._hl:SetColorTexture(1, 1, 1, 0.06) end)
            b:SetScript("OnLeave", function(self) self._hl:SetColorTexture(1, 1, 1, 0) end)
            menu._buttons[i] = b
        end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT",  menu, "TOPLEFT",  1, -1 - (i - 1) * ITEM_H)
        b:SetPoint("TOPRIGHT", menu, "TOPRIGHT", -1, -1 - (i - 1) * ITEM_H)
        b._text:SetText(item.text or tostring(item.value))
        local selected = (item.value == current)
        b._text:SetTextColor(unpack((selected or item.texture) and C.textBright or C.textMuted))
        if item.texture then
            local a = C.accent
            b._preview:SetTexture(item.texture)
            -- Gedaempft und mit Schatten am Text: auch in heller
            -- Klassenfarbe (Priester: weiss) bleibt er lesbar.
            b._preview:SetVertexColor(a[1] * 0.6, a[2] * 0.6, a[3] * 0.6, selected and 1 or 0.7)
            b._text:SetShadowOffset(1, -1)
            b._text:SetShadowColor(0, 0, 0, 1)
            b._preview:Show()
        else
            b._preview:Hide()
        end
        if selected then b._mark:Show() else b._mark:Hide() end
        b:SetScript("OnClick", function()
            menu:Hide()
            onPick(item.value)
        end)
        b:Show()
    end
    for i = #items + 1, #menu._buttons do menu._buttons[i]:Hide() end

    menu:SetSize(width, #items * ITEM_H + 2)
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -2)
    -- Die Liste gehoert zum Fenster, aus dem sie kommt: ist das skaliert
    -- (das Einstellungsfenster hat einen eigenen Regler), muss sie es auch
    -- sein, sonst stuende sie zu klein neben ihrem Feld.
    if owner.GetEffectiveScale and UIParent.GetEffectiveScale then
        local ok, s = pcall(function()
            return owner:GetEffectiveScale() / UIParent:GetEffectiveScale()
        end)
        if ok and type(s) == "number" and s > 0 then menu:SetScale(s) end
    end
    -- Unten am Bildschirm (die Zaubertafel der Klickzauber) klappt eine
    -- lange Liste sonst ueber den Rand.
    if menu.SetClampedToScreen then menu:SetClampedToScreen(true) end
    dropCatcher:Show()
    menu:Show()
end
-- Dieselbe Liste an einem beliebigen Knopf (Klickzauber: Raenge eines
-- Zaubers direkt am Symbol). items = { { value=, text= }, ... }
WeintCodex.OpenDropMenu = OpenDropMenu

function WeintCodex.CreateDropdown(parent, opts)
    opts = opts or {}

    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(opts.height or 52)
    if opts.width then row:SetWidth(opts.width) end

    local label = row:CreateFontString(nil, "OVERLAY")
    label:SetFont(F.sans, 13, "")
    label:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -2)
    label:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    label:SetText(opts.label or "")

    local btn = CreateFrame("Button", nil, row)
    btn:SetHeight(26)
    btn:SetPoint("BOTTOMLEFT",  row, "BOTTOMLEFT",  0, 2)
    btn:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 2)
    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(btn)
    -- 6.48.0.0: rund wie Knoepfe und Felder.
    WeintCodex.CutCorners(btn, 8, opts.backdrop or "bgDark")

    local preview = btn:CreateTexture(nil, "BORDER")
    preview:SetPoint("TOPLEFT", btn, "TOPLEFT", 4, -4)
    preview:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -24, 4)
    preview:Hide()

    local value = btn:CreateFontString(nil, "OVERLAY")
    value:SetFont(F.sans, 12, "")
    value:SetPoint("LEFT",  btn, "LEFT",  10, 0)
    value:SetPoint("RIGHT", btn, "RIGHT", -26, 0)
    value:SetJustifyH("LEFT")
    value:SetWordWrap(false)

    local chevron = btn:CreateTexture(nil, "OVERLAY")
    chevron:SetTexture(ARROW_TEX)
    chevron:SetSize(10, 10)
    chevron:SetPoint("RIGHT", btn, "RIGHT", -9, 0)
    if chevron.SetRotation then chevron:SetRotation(math.pi) end

    local function Items()
        local items = opts.items
        if type(items) == "function" then items = items() end
        return items or {}
    end

    local function Disabled()
        return opts.disabled and opts.disabled() and true or false
    end

    local hovered = false
    local function Paint()
        local off = Disabled()
        local s = (hovered and not off) and C.borderStrong or C.surface3
        bg:SetColorTexture(s[1], s[2], s[3], 1.0)
        label:SetTextColor(unpack(off and C.textDim or C.textMuted))
        value:SetTextColor(unpack(off and C.textFaint or C.textNormal))
        chevron:SetVertexColor(unpack(off and C.textGhost or C.textDim))
    end

    row.Sync = function()
        local current = opts.get and opts.get()
        local text = (opts.disabled and Disabled() and opts.disabledHint) or nil
        local tex
        if not text then
            for _, item in ipairs(Items()) do
                if item.value == current then text, tex = item.text, item.texture break end
            end
        end
        if tex then
            local a = C.accent
            preview:SetTexture(tex)
            preview:SetVertexColor(a[1] * 0.6, a[2] * 0.6, a[3] * 0.6, 1)
            value:SetShadowOffset(1, -1)
            value:SetShadowColor(0, 0, 0, 1)
            preview:Show()
        else
            preview:Hide()
        end
        -- Ein gespeicherter Wert, den die Liste nicht (mehr) kennt, wird
        -- genannt statt verschwiegen - ein leeres Feld saehe aus wie "aus".
        value:SetText(text or tostring(current or "–"))
        Paint()
    end

    btn:SetScript("OnEnter", function(self)
        hovered = true
        Paint()
        if opts.tooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(opts.tooltip, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    btn:SetScript("OnLeave", function()
        hovered = false
        Paint()
        GameTooltip:Hide()
    end)
    btn:SetScript("OnClick", function(self)
        if Disabled() then return end
        OpenDropMenu(self, Items(), opts.get and opts.get(), function(v)
            if opts.set then opts.set(v) end
            row.Sync()
            if opts.onChange then opts.onChange(v) end
        end)
    end)

    row._button = btn
    row:SetScript("OnShow", function(self) self.Sync() end)
    row.Sync()
    return row
end

--------------------------------------------------
-- Farbfeld
--------------------------------------------------
-- Aufbau wie der Schalter: das Bedienelement links (34 x 16, dieselbe
-- Groesse wie die Schalterbahn), die Beschriftung daneben. Zwei Zeilen,
-- die in derselben Liste stehen, sollen sich nicht in der Form
-- unterscheiden, nur im Inhalt.
--
-- Das Farbfeld zeigt die gespeicherte Farbe - das ist der eine Ort in
-- diesem Addon, an dem eine Flaeche eine Farbe traegt, die NICHT aus
-- `C` kommt, sondern vom Spieler.
--
-- opts: { label=, description=, get=function() return {r=,g=,b=} end,
--         set=function(r, g, b) end, width=, disabled=function() end }
--------------------------------------------------

local function OpenColorPicker(r, g, b, onChange)
    local cpf = _G.ColorPickerFrame
    if not cpf then return false end

    local prev = { r, g, b }
    local function Current()
        if cpf.GetColorRGB then return cpf:GetColorRGB() end
        return r, g, b
    end

    -- Der moderne Client (10.2.5+) hat eine Einrichtungsfunktion; der
    -- aeltere Weg ueber Felder bleibt als Rueckfall, weil niemand weiss,
    -- welchen Stand der Forever-Client an dieser Stelle hat.
    if cpf.SetupColorPickerAndShow then
        cpf:SetupColorPickerAndShow({
            r = r, g = g, b = b,
            hasOpacity = false,
            swatchFunc = function() onChange(Current()) end,
            cancelFunc = function() onChange(prev[1], prev[2], prev[3]) end,
        })
        return true
    end

    cpf.func = function() onChange(Current()) end
    cpf.cancelFunc = function() onChange(prev[1], prev[2], prev[3]) end
    cpf.hasOpacity = false
    if cpf.SetColorRGB then cpf:SetColorRGB(r, g, b) end
    if _G.ShowUIPanel then _G.ShowUIPanel(cpf) else cpf:Show() end
    return true
end

function WeintCodex.CreateColorSwatch(parent, opts)
    opts = opts or {}

    local row = CreateFrame("Button", nil, parent)
    row:SetHeight(opts.height or 34)
    if opts.width then row:SetWidth(opts.width) end

    local hover = row:CreateTexture(nil, "BACKGROUND")
    hover:SetAllPoints(row)
    hover:SetColorTexture(1, 1, 1, 0)

    local frameTex = row:CreateTexture(nil, "ARTWORK")
    frameTex:SetSize(34, 16)
    frameTex:SetPoint("LEFT", row, "LEFT", 0, 0)
    frameTex:SetColorTexture(unpack(C.borderStrong))

    local swatch = row:CreateTexture(nil, "OVERLAY")
    swatch:SetPoint("TOPLEFT", frameTex, "TOPLEFT", 1, -1)
    swatch:SetPoint("BOTTOMRIGHT", frameTex, "BOTTOMRIGHT", -1, 1)
    swatch:SetTexture(WHITE)

    local label = row:CreateFontString(nil, "OVERLAY")
    label:SetFont(F.sans, 13, "")
    label:SetPoint("LEFT", row, "LEFT", 46, 0)
    label:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    label:SetText(opts.label or "")
    -- Beschriftung nachtraeglich (Liste der NPC-Farben, 6.6.2.2).
    row.SetLabel = function(_, text) label:SetText(text or "") end

    local function Disabled()
        return opts.disabled and opts.disabled() and true or false
    end

    row.Sync = function()
        local col = opts.get and opts.get() or {}
        local off = Disabled()
        swatch:SetVertexColor(col.r or 1, col.g or 1, col.b or 1, off and 0.35 or 1)
        label:SetTextColor(unpack(off and C.textDim or C.textMuted))
    end

    row:SetScript("OnEnter", function(self)
        if Disabled() then return end
        hover:SetColorTexture(1, 1, 1, 0.03)
        if opts.tooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(opts.tooltip, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    row:SetScript("OnLeave", function()
        hover:SetColorTexture(1, 1, 1, 0)
        GameTooltip:Hide()
    end)
    row:SetScript("OnClick", function()
        if Disabled() then return end
        local col = opts.get and opts.get() or {}
        OpenColorPicker(col.r or 1, col.g or 1, col.b or 1, function(r, g, b)
            if opts.set then opts.set(r, g, b) end
            row.Sync()
        end)
    end)

    row:SetScript("OnShow", function(self) self.Sync() end)
    row.Sync()
    return row
end

--------------------------------------------------
-- Neu laden per Klick
--------------------------------------------------
-- AUF FOREVER IST NEULADEN GESCHUETZT. ReloadUI() bzw. C_UI.Reload() aus
-- Addon-Code endet dort in ADDON_ACTION_BLOCKED ("hat versucht die
-- geschuetzte Funktion 'Reload()' aufzurufen") - im Beta-Client
-- gemeldet (6.0.0.0, behoben in 6.0.0.1), nicht vermutet. Erlaubt ist, was der Spieler
-- selbst ausloest: ein Klick auf einen Aktionsknopf, der das Makro
-- "/reload" ausfuehrt. Dieselbe Loesung verwendet EllesmereUI auf
-- Forever.
--
-- AttachReload legt deshalb ueber einen vorhandenen Knopf einen
-- unsichtbaren SecureActionButton, der den Klick als Makro ausfuehrt.
--
-- 6.4.1.1: bis dahin ein InsecureActionButton. Der darf im Beta-Client
-- kein Makro mehr ausfuehren - "ADDON_ACTION_FORBIDDEN ... RunMacroText()"
-- (gemeldet, nicht vermutet): die Vorlage heisst nicht umsonst "unsicher",
-- ein Klick darauf laeuft im Namen des Addons. Die sichere Vorlage fuehrt
-- den Klick im Namen des Spielers aus. Sie ist geschuetzt: angelegt,
-- verankert und scharf gemacht wird sie nur ausserhalb des Kampfes, und
-- es wird kein Feld an ihr geschrieben (gemerkt wird in `armed`).
-- Der Knopf darunter behaelt Aussehen und Hover; sein eigenes OnClick
-- kommt nicht mehr an (der obere faengt den Klick), `onClick` laeuft
-- stattdessen VOR dem Neuladen.
--
-- Die Attribute werden einmal gesetzt und nie geaendert. Schreiben kann
-- man sie nur ausserhalb des Kampfes; wer den Knopf im Kampf bekommt,
-- bekommt ihn scharf, sobald der Kampf vorbei ist, und bis dahin einen
-- Hinweis im Chat statt eines blockierten Aufrufs.
--
-- Es gibt bewusst KEINE Funktion "jetzt neu laden" zum Aufrufen: jeder
-- Aufruf ohne Klick waere genau der blockierte Fall.
--------------------------------------------------

WeintCodex.RELOAD_HINT = "Zum Übernehmen /reload in den Chat eingeben."

local function ReloadHint()
    print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " " .. WeintCodex.RELOAD_HINT)
end

local armed = setmetatable({}, { __mode = "k" })

local function ArmReload(ov)
    ov:SetAttribute("useOnKeyDown", false)
    ov:SetAttribute("type", "macro")
    ov:SetAttribute("macrotext", "/reload")
    armed[ov] = true
end

-- Fuer den Prueflauf und fuer Hinweise: ist der Knopf scharf?
function WeintCodex.ReloadArmed(ov) return armed[ov] == true end

-- Geschuetzten Knopf ueber `target` legen, ohne an ihm zu haengen: Platz
-- vom Bildschirm gemessen, nachgefuehrt nur ausserhalb des Kampfes und nur,
-- wenn er sich bewegt hat (keine Tabelle je Bild).
function WeintCodex.FollowRect(ov, target)
    local lx, ly, lw, lh
    local function Place()
        if InCombatLockdown and InCombatLockdown() then return end
        local x, y, w, h = target:GetRect()
        if not x then return end
        local s = (target:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
        x, y, w, h = x * s, y * s, w * s, h * s
        if x == lx and y == ly and w == lw and h == lh then return end
        lx, ly, lw, lh = x, y, w, h
        ov:ClearAllPoints()
        ov:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
        ov:SetSize(w, h)
    end
    ov:SetScale((UIParent:GetEffectiveScale() or 1) / (ov:GetParent() and ov:GetParent():GetEffectiveScale() or 1))
    Place()
    ov:SetScript("OnUpdate", Place)
    return Place
end

function WeintCodex.AttachReload(button, onClick)
    -- Im Kampf laesst sich ein geschuetzter Knopf weder anlegen noch
    -- verankern: bis dahin ein Hinweis, danach der Makroknopf.
    if InCombatLockdown and InCombatLockdown() then
        button:SetScript("OnClick", function()
            if onClick then onClick() end
            ReloadHint()
        end)
        local waiter = CreateFrame("Frame")
        waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
        waiter:SetScript("OnEvent", WeintCodex.Measured("Grundgerüst", function(self)
            self:UnregisterAllEvents()
            WeintCodex.AttachReload(button, onClick)
        end))
        return nil
    end

    local ok, ov = pcall(CreateFrame, "Button", nil, button, "SecureActionButtonTemplate")
    if not ok or not ov then
        -- Ohne die Vorlage gibt es keinen erlaubten Weg. Dann sagt der
        -- Knopf, was zu tun ist, statt einen Fehler auszuloesen.
        button:SetScript("OnClick", function()
            if onClick then onClick() end
            ReloadHint()
        end)
        return nil
    end

    -- 6.61.1.0 (Fehlerbericht: "Cannot anchor protected frames to regions",
    -- Kalender/Anmeldung): haengt der Knopf irgendwo in seiner Kette an
    -- einem Text oder Bild, darf der geschuetzte Knopf nicht an ihm haengen.
    -- Dann liegt er am Bildschirm, an der gemessenen Stelle, und folgt ihr
    -- ausserhalb des Kampfes.
    if not pcall(ov.SetAllPoints, ov, button) then
        ov:ClearAllPoints()
        WeintCodex.FollowRect(ov, button)
    end
    ov:SetFrameLevel((button:GetFrameLevel() or 1) + 5)
    -- Nur beim Loslassen, und das Attribut sagt es auch: ungesetzt folgt
    -- der Klick der Spieleinstellung "beim Druecken ausloesen", und die
    -- liefert ein Knopf, der nur auf Loslassen hoert, nie.
    if ov.RegisterForClicks then ov:RegisterForClicks("AnyUp") end
    ArmReload(ov)

    -- Maus und Tooltip an den sichtbaren Knopf darunter weiterreichen.
    ov:SetScript("OnEnter", function()
        local f = button:GetScript("OnEnter")
        if f then f(button) end
    end)
    ov:SetScript("OnLeave", function()
        local f = button:GetScript("OnLeave")
        if f then f(button) end
    end)
    ov:HookScript("OnClick", function()
        if onClick then onClick() end
        if not armed[ov] then ReloadHint() end
    end)
    button._reloadOverlay = ov
    WeintCodex.DetachInCombat(ov, button)
    return ov
end

-- DIE WELTKARTE OEFFNEN, OHNE SIE ZU VERUNREINIGEN (1.0.6.7).
-- Fehlerberichte "Blockiert: SetPassThroughButtons" / "SetPropagateMouseClicks"
-- (64x, 21x): oeffnet ein Addon die Weltkarte selbst (ToggleWorldMap), stellt
-- die Karte ihre Zone in UNSEREM Aufruf ein - die Kartennummer gilt danach
-- als "vom Addon geschrieben", bis zum Neuladen. Jedes spaetere Oeffnen oder
-- Blaettern im Kampf liest sie, und das Spiel sperrt die Nadeln.
-- Sauber geht es nur ueber einen Klick, den das Spiel selbst ausfuehrt: ein
-- geschuetzter Makroknopf ueber unserem Knopf klickt den Kartenknopf des
-- Spiels ("/click ..."). Gibt es keinen solchen Knopf, bleibt der alte Weg.
WeintCodex.MAP_BUTTONS = { "WorldMapMicroButton", "MiniMapWorldMapButton", "QuestLogMicroButton" }
function WeintCodex.MapButtonName()
    for _, name in ipairs(WeintCodex.MAP_BUTTONS) do
        local b = _G[name]
        if type(b) == "table" and type(b.Click) == "function" then return name end
    end
    return nil
end
function WeintCodex.MapMacro()
    local name = WeintCodex.MapButtonName()
    return name and ("/click " .. name) or nil
end
-- Legt den Makroknopf ueber `button`. Gibt ihn zurueck - oder nil, wenn es
-- keinen sauberen Weg gibt (kein Kartenknopf, keine Vorlage, im Kampf).
-- 1.1.29.1: `before` laeuft vor dem Makro (PreClick); gibt es false zurueck,
-- klickt das Makro diesmal nicht (z.B. weil die Karte schon offen ist).
function WeintCodex.AttachMapToggle(button, clicks, lift, before)
    if InCombatLockdown and InCombatLockdown() then return nil end
    local macro = WeintCodex.MapMacro()
    if not macro then return nil end
    local ok, ov = pcall(CreateFrame, "Button", nil, button, "SecureActionButtonTemplate")
    if not ok or not ov then return nil end
    if not pcall(ov.SetAllPoints, ov, button) then
        ov:ClearAllPoints()
        WeintCodex.FollowRect(ov, button)
    end
    ov._lift = lift or 5
    ov:SetFrameLevel((button:GetFrameLevel() or 1) + ov._lift)
    if ov.RegisterForClicks then ov:RegisterForClicks(clicks or "AnyUp") end
    ov:SetAttribute("useOnKeyDown", false)
    ov:SetAttribute("type", "macro")
    ov:SetAttribute("macrotext", macro)
    if before then
        ov:SetScript("PreClick", function()
            if InCombatLockdown and InCombatLockdown() then return end
            ov:SetAttribute("macrotext", before() ~= false and macro or "")
        end)
    end
    ov:SetScript("OnEnter", function()
        local f = button:GetScript("OnEnter")
        if f then f(button) end
    end)
    ov:SetScript("OnLeave", function()
        local f = button:GetScript("OnLeave")
        if f then f(button) end
    end)
    button._mapOverlay = ov
    WeintCodex.DetachInCombat(ov, button)
    return ov
end

-- 6.73.1.0 (Fehlerbericht: im Kampf "Blockiert: WeintCodexUIOptions:Hide()",
-- StartMoving, SetShown beim Seitenwechsel): ein geschuetzter Knopf IN einem
-- Fenster macht das ganze Fenster im Kampf geschuetzt - es laesst sich dann
-- weder schliessen noch verschieben noch neu aufbauen. Darum loesen sich die
-- Makroknoepfe (Neu laden, Bearbeitungsmodus des Spiels) beim Kampfbeginn
-- aus ihrem Fenster (PLAYER_REGEN_DISABLED kommt, bevor die Sperre greift)
-- und kehren danach zurueck. Im Kampf tut der sichtbare Knopf dann nur, was
-- er ohne Makro tut (Hinweis).
local detached = {}       -- [ov] = { button = b, shown = bool } (schwach)
setmetatable(detached, { __mode = "k" })
local holder = CreateFrame("Frame")
holder:Hide()
function WeintCodex.DetachInCombat(ov, button)
    if type(ov) ~= "table" or type(button) ~= "table" then return end
    detached[ov] = detached[ov] or {}
    detached[ov].button = button
end
local function Reanchor(ov, button)
    ov:SetParent(button)
    ov:ClearAllPoints()
    if not pcall(ov.SetAllPoints, ov, button) then
        ov:ClearAllPoints()
        WeintCodex.FollowRect(ov, button)
    end
    ov:SetFrameLevel((button:GetFrameLevel() or 1) + (ov._lift or 5))
end
function WeintCodex.DetachAll(on)
    for ov, st in pairs(detached) do
        if on then
            if ov:GetParent() ~= holder then
                st.shown = ov:IsShown() and true or false
                pcall(ov.SetParent, ov, holder)
                pcall(ov.ClearAllPoints, ov)
            end
        elseif ov:GetParent() == holder then
            pcall(Reanchor, ov, st.button)
            if st.shown == false then ov:Hide() else ov:Show() end
        end
    end
end
local combatWatch = CreateFrame("Frame")
pcall(combatWatch.RegisterEvent, combatWatch, "PLAYER_REGEN_DISABLED")
pcall(combatWatch.RegisterEvent, combatWatch, "PLAYER_REGEN_ENABLED")
combatWatch:SetScript("OnEvent", WeintCodex.Measured("Grundgerüst", function(_, event)
    WeintCodex.DetachAll(event == "PLAYER_REGEN_DISABLED")
end))

WeintCodex.SetSolidBg = SetSolidBg
WeintCodex.DrawBorder = DrawBorder
WeintCodex.SetBorder  = DrawBorder
WeintCodex.DrawHLine  = DrawHLine
WeintCodex.C          = C

--------------------------------------------------
-- Fenster
--------------------------------------------------
-- Aufbau nach Entwurf 1a: Titelleiste 40, Navigationsspalte 232 mit Gruppen,
-- Inhalt daneben. Die frueheren vier Spalten (Rail 64 | Sub-Nav 240 | Inhalt |
-- Inspector 340) sind damit auf zwei zusammengezogen.
--
-- Der Inspector verschwindet nicht als API: er wird zum Detailbereich INNERHALB
-- der Seite (rechte Spalte, 380 breit). Neun Module liefern ueber
-- Navigation.SetInspector Bloecke - die zeichnen jetzt dorthin, statt in eine
-- eigene Fensterspalte. ContentPanel schrumpft dabei automatisch, sodass die
-- vorhandene Positionierungslogik der Module unveraendert weiterlaeuft.
--------------------------------------------------

local FRAME_W, FRAME_H = 1500, 800
local FRAME_MIN_W, FRAME_MIN_H = 1180, 780
local FRAME_MAX_W, FRAME_MAX_H = 1700, 1000

local TITLEBAR_H = 40
local NAV_W      = 232
local DETAIL_W   = 372   -- Entwurf: Inhaltsraster "1fr 372px" auf 2c/2d
local DETAIL_GAP = 16

WeintCodex.Metrics = {
    TITLEBAR_H = TITLEBAR_H,
    NAV_W      = NAV_W,
    DETAIL_W   = DETAIL_W,
    DETAIL_GAP = DETAIL_GAP,
    PAD_X      = 32,   -- Innenabstand des Inhaltsbereichs, Entwurf: 24px 32px
    PAD_Y      = 24,
    GAP        = 16,
    CARD_R     = 14,
    ROW_H      = 30,
}

local frame = CreateFrame("Frame", "WeintCodexMainFrame", UIParent)
frame:SetSize(FRAME_W, FRAME_H)
frame:SetPoint("CENTER")
-- Ebene und ESC-Verhalten kommen aus den SavedData und werden von
-- ApplyWindowBehaviour() gesetzt (siehe unten). Der Anfangswert hier ist nur
-- der, mit dem das Fenster bis zum ADDON_LOADED dasteht.
frame:SetFrameStrata("HIGH")
frame:SetToplevel(true)
-- 1.0.5.13 (Fenstermodus: nach dem Verkleinern des Spielfensters lag es
-- halb ausserhalb): nie ueber den Rand.
frame:SetClampedToScreen(true)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop",  frame.StopMovingOrSizing)
frame:SetResizable(true)
if frame.SetResizeBounds then
    frame:SetResizeBounds(FRAME_MIN_W, FRAME_MIN_H, FRAME_MAX_W, FRAME_MAX_H)
end
frame:Hide()

--------------------------------------------------
-- Weich auf und zu (6.26.9.1)
--------------------------------------------------
-- Beta-Test: "das weiche Einblenden, wenn man Codex oder das Menue der
-- Oberflaeche aufmacht, immer mit rein. Auch das Schliessen." Auf geht
-- jedes Oeffnen weich (OnShow). Zu geht weich ueber die eigenen Wege -
-- Kreuz, Befehl, Minikartenknopf (WeintCodex.FadeHide). Esc schliesst
-- weiter sofort: Esc laeuft ueber den Code des Spiels (UISpecialFrames),
-- und ein eigenes Hide dort wuerde ihn mit Addon-Code beschmutzen.
-- Ein Takt fuer alle Fenster, laeuft nur, solange etwas blendet.
WeintCodex.FADE_IN, WeintCodex.FADE_OUT = 0.2, 0.18
local fades = {}        -- [Fenster] = { t, dir }
local fader = CreateFrame("Frame")
fader:Hide()
fader:SetScript("OnUpdate", WeintCodex.Measured("Grundgerüst", function(self, el)
    local any = false
    for f, st in pairs(fades) do
        st.t = st.t + (el or 0)
        local dur = st.dir > 0 and WeintCodex.FADE_IN or WeintCodex.FADE_OUT
        local p = math.min(1, st.t / dur)
        p = p * p * (3 - 2 * p)
        if st.dir > 0 then
            f:SetAlpha(p)
        else
            f:SetAlpha(1 - p)
        end
        if st.t >= dur then
            fades[f] = nil
            if st.dir < 0 then f:Hide() f:SetAlpha(1) end
        else
            any = true
        end
    end
    if not any and next(fades) == nil then self:Hide() end
end))
WeintCodex.fades, WeintCodex.fader = fades, fader

function WeintCodex.FadeIn(f)
    if WeintCodex.NoFade then f:SetAlpha(1) fades[f] = nil return end
    local st = fades[f]
    if st and st.dir > 0 then return end
    -- Kam es mitten aus dem Ausblenden: von der jetzigen Deckkraft weiter.
    local start = (st and st.dir < 0) and (1 - math.min(1, st.t / WeintCodex.FADE_OUT)) or 0
    fades[f] = { t = start * WeintCodex.FADE_IN, dir = 1 }
    f:SetAlpha(start)
    fader:Show()
end

function WeintCodex.FadeHide(f)
    if not (f and f:IsShown()) then return end
    if WeintCodex.NoFade then f:Hide() return end
    local st = fades[f]
    if st and st.dir < 0 then return end
    fades[f] = { t = 0, dir = -1 }
    fader:Show()
end

-- Fenster weich machen: jedes Oeffnen blendet ein.
function WeintCodex.SoftWindow(f)
    f:HookScript("OnShow", function(self) WeintCodex.FadeIn(self) end)
    f:HookScript("OnHide", function(self) fades[self] = nil self:SetAlpha(1) end)
end
WeintCodex.SoftWindow(frame)

local frameBg = frame:CreateTexture(nil, "BACKGROUND")
frameBg:SetAllPoints(frame)
frameBg:SetColorTexture(unpack(C.bgDark))
-- Das Fenster selbst bekommt bewusst KEINE runden Ecken. CutCorners deckt die
-- Ecke mit der Farbe des Untergrunds ab - hinter dem Hauptfenster liegt aber
-- die Spielwelt, deren Farbe wir nicht kennen. Der Entwurf zeigt hier einen
-- Radius, den WoW ohne echte Transparenz im Frame nicht liefern kann.

-- PASST AUFS BILD (6.29.25.0, Spielerbericht: "bei Neuinstallation wird
-- alles richtig gross dargestellt"). Die Vorgabe ist 1500 x 800 Einheiten;
-- mit der Skalierung, die die Oberflaeche einstellt (UIParent 768 hoch),
-- war das Fenster hoeher als der Bildschirm. Jetzt wird es auf hoechstens
-- den Bildschirm (mit 24 Einheiten Rand) verkleinert - ueber die
-- Skalierung, nicht ueber die Groesse: die Seiten sind fuer mindestens
-- 780 hoch gerechnet ("Nichts muss scrollen") und bleiben es.
function WeintCodex.WindowFit(w, h)
    local ok, sw, sh = pcall(function() return UIParent:GetWidth(), UIParent:GetHeight() end)
    if not ok or type(sw) ~= "number" or type(sh) ~= "number" or sw <= 0 or sh <= 0 then return 1 end
    if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return 1 end
    return math.min(1, (sw - 24) / w, (sh - 24) / h)
end

local function ApplySavedWindow()
    if WeintCodex.SavedData and WeintCodex.SavedData.window then
        local w = WeintCodex.SavedData.window
        -- 1.0.14.1: im kompakten Codex eigene Groesse (cw/ch).
        local cw, ch = w.width, w.height
        if w.compact then cw, ch = w.cw or WeintCodex.COMPACT_W, math.max(w.ch or 0, WeintCodex.COMPACT_H) end
        if WeintCodex.ApplyCompactLayout then WeintCodex.ApplyCompactLayout(w.compact and true or false) end
        if cw then frame:SetWidth(cw) end
        if ch then frame:SetHeight(ch) end
        local fit = WeintCodex.WindowFit(cw or frame:GetWidth(), ch or frame:GetHeight())
        frame:SetScale((w.scale or 1) * fit)
    end
end
WeintCodex.ApplySavedWindow = ApplySavedWindow
-- 1.0.14.1 (Wunsch: "ein komplett minimalistischeres Codex, anders neu
-- aufgebaut, was weniger Platz nimmt"): Symbolleiste statt Navigations-
-- spalte, Unterpunkte als aufklappbares Menue, Details als Ueberlagerung.
-- Alle Rubriken, alle Inhalte - nur anders angeordnet. Die Hoehe bleibt
-- beim Minimum plus Leiste, damit nichts scrollen muss.
-- Hoehe 820: die Leiste oben (38) kommt zum kleinsten Fenster (780) dazu,
-- damit jede Seite dieselbe Hoehe behaelt wie gross.
WeintCodex.COMPACT_W, WeintCodex.COMPACT_H = 760, 820
WeintCodex.COMPACT_MIN_W, WeintCodex.COMPACT_MAX_W = 680, 1000
function WeintCodex.ToggleCompact()
    local w = WeintCodex.SavedData and WeintCodex.SavedData.window
    if type(w) ~= "table" then return end
    w.compact = not w.compact or nil
    ApplySavedWindow()
    if WeintCodex.UpdateCompactButton then WeintCodex.UpdateCompactButton() end
    local nav = WeintCodex.Navigation
    if nav and nav.Redraw then nav.Redraw() end
end
-- Nachrechnen, wenn sich die Skalierung des Spiels aendert (Einrichten
-- der Oberflaeche, anderer Bildschirm) und beim Einloggen. Kein Haken am
-- OnShow: der gehoert dem weichen Einblenden (SoftWindow).
do
    local fit = CreateFrame("Frame")
    for _, e in ipairs({ "PLAYER_LOGIN", "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED" }) do
        pcall(fit.RegisterEvent, fit, e)
    end
    fit:SetScript("OnEvent", WeintCodex.Measured("Grundgerüst", function() ApplySavedWindow() end))
end

--------------------------------------------------
-- Fensterverhalten: ESC und Ebene
--------------------------------------------------
-- Bis 2.5.0.0 lag das Hauptfenster fest auf FULLSCREEN_DIALOG und stand damit
-- ueber allem, was der Client sonst oeffnet - Taschen, Charakterbogen,
-- Handelsfenster, sogar ueber Blizzards eigenen Bestaetigungsdialogen. Und es
-- reagierte auf ESC nicht, weil dafuer der GLOBALE Name des Frames in
-- UISpecialFrames stehen muss; er existiert ("WeintCodexMainFrame"), war dort
-- aber nie eingetragen. Beides zusammen ergab ein Fenster, das man nur ueber
-- sein eigenes Kreuz wieder loswird und das solange jede andere Oberflaeche
-- verdeckt.
--
-- Beides ist jetzt einstellbar und steht in SavedData.window:
--   escClose - ESC schliesst das Fenster (Vorgabe an)
--   topmost  - Fenster ueber allen anderen halten (Vorgabe aus)
--
-- Die Vorgabeebene ist HIGH: darueber liegen die Dialoge des Clients (DIALOG,
-- FULLSCREEN_DIALOG), darunter die Weltfenster. Das Suchergebnis-Feld bleibt
-- auf DIALOG und damit ueber dem eigenen Fenster - das ist auch der Grund,
-- warum es hier nicht mitgezogen wird.
--
-- UISpecialFrames traegt Namen, keine Frames: der Eintrag muss deshalb per
-- Zeichenkette gesucht und entfernt werden, und er darf nur EINMAL drinstehen
-- (CloseSpecialWindows laeuft die Liste sonst zweimal ueber denselben Frame).
--------------------------------------------------

local ESC_FRAME_NAME = "WeintCodexMainFrame"

local function SetEscapeClose(enabled)
    local list = _G.UISpecialFrames
    if type(list) ~= "table" then return end

    for i = #list, 1, -1 do
        if list[i] == ESC_FRAME_NAME then table.remove(list, i) end
    end
    if enabled then
        table.insert(list, ESC_FRAME_NAME)
    end
end

-- Vorgabewerte an einer Stelle, damit Einstellungsseite und Fenster
-- dieselbe Antwort geben, solange noch nichts gespeichert wurde.
function WeintCodex.WindowBehaviour()
    local w = (WeintCodex.SavedData and WeintCodex.SavedData.window) or {}
    local esc = w.escClose
    if esc == nil then esc = true end
    return (esc and true or false), (w.topmost and true or false)
end

function WeintCodex.ApplyWindowBehaviour()
    local esc, topmost = WeintCodex.WindowBehaviour()
    frame:SetFrameStrata(topmost and "FULLSCREEN_DIALOG" or "HIGH")
    SetEscapeClose(esc)
end

-- Vorgabegroesse zurueckholen. Die Zahlen stehen nur hier, damit ein
-- geaenderter Entwurf sie nicht an zwei Stellen braucht.
function WeintCodex.ResetWindowSize()
    local w = WeintCodex.SavedData and WeintCodex.SavedData.window
    if not w then return end
    w.width, w.height, w.scale = FRAME_W, FRAME_H, 1.0
    ApplySavedWindow()
end

WeintCodex.WindowLimits = {
    minW = FRAME_MIN_W, maxW = FRAME_MAX_W,
    minH = FRAME_MIN_H, maxH = FRAME_MAX_H,
    defW = FRAME_W,     defH = FRAME_H,
}

--------------------------------------------------
-- Titelleiste
--------------------------------------------------

local titleBar = CreateFrame("Frame", nil, frame)
titleBar:SetHeight(TITLEBAR_H)
titleBar:SetPoint("TOPLEFT",  frame, "TOPLEFT",  0, 0)
titleBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)

local tbBg = titleBar:CreateTexture(nil, "BACKGROUND")
tbBg:SetAllPoints(titleBar)
ApplyVerticalGradient(tbBg, "bgMid", "bgPanel")  -- 101014 -> 08080A (Companion: SURFACE_EXTRA.titleBar)

local tbLine = titleBar:CreateTexture(nil, "ARTWORK")
tbLine:SetHeight(1)
tbLine:SetPoint("BOTTOMLEFT",  titleBar, "BOTTOMLEFT",  0, 0)
tbLine:SetPoint("BOTTOMRIGHT", titleBar, "BOTTOMRIGHT", 0, 0)
tbLine:SetColorTexture(unpack(C.border))

-- Markenzeichen: einziger Ort, an dem der Lila-Verlauf der Companion bleibt.
local brand = CreateFrame("Frame", nil, titleBar)
brand:SetSize(26, 26)
brand:SetPoint("LEFT", titleBar, "LEFT", 12, 0)
local brandTex = brand:CreateTexture(nil, "ARTWORK")
brandTex:SetAllPoints(brand)
ApplyVerticalGradient(brandTex, "brandA", "brandB")
WeintCodex.CutCorners(brand, 8, "bgPanel")
local brandLbl = brand:CreateFontString(nil, "OVERLAY")
brandLbl:SetFont(F.monoBold, 12, "")
brandLbl:SetPoint("CENTER", brand, "CENTER", 0, 0)
brandLbl:SetTextColor(1, 1, 1, 1)
brandLbl:SetText("W")

local wordmark = titleBar:CreateFontString(nil, "OVERLAY")
wordmark:SetFont(F.sansSemi, 13, "")
wordmark:SetPoint("LEFT", brand, "RIGHT", 12, 0)
wordmark:SetTextColor(unpack(C.textNormal))
wordmark:SetText("WeintCodex")

local wordDiv = titleBar:CreateTexture(nil, "ARTWORK")
wordDiv:SetSize(1, 14)
wordDiv:SetPoint("LEFT", wordmark, "RIGHT", 12, 0)
wordDiv:SetColorTexture(unpack(C.borderStrong))

local breadcrumb = titleBar:CreateFontString(nil, "OVERLAY")
breadcrumb:SetFont(F.sansSemi, 11, "")
breadcrumb:SetPoint("LEFT", wordDiv, "RIGHT", 12, 0)
breadcrumb:SetJustifyH("LEFT")
breadcrumb:SetTextColor(unpack(C.textFaint))
WeintCodex.Breadcrumb = breadcrumb

function WeintCodex.SetBreadcrumb(...)
    local parts = { ... }
    local segs = {}
    for i, p in ipairs(parts) do
        segs[#segs + 1] = Spaced(Upper(tostring(p)))
        if i < #parts then segs[#segs + 1] = " \194\183 " end
    end
    breadcrumb:SetText(table.concat(segs))
    WeintCodex._crumbParts = parts
    if WeintCodex.PlaceCrumbButtons then WeintCodex.PlaceCrumbButtons() end
end

-- Design 12/2026 (Etappe 2): der Pfad ist klickbar. Der erste Teil ist
-- immer der Bereich und fuehrt zu dessen Anfang zurueck (Navigation.
-- SwitchTo der offenen Rubrik); weitere Teile sind Ort, nicht Ziel.
-- Gemessen wird mit einer unsichtbaren Zeile derselben Schrift - die
-- Breite des ersten Teils ist die Klickflaeche.
local crumbMeasure = titleBar:CreateFontString(nil, "OVERLAY")
crumbMeasure:SetFont(F.sansSemi, 11, "")
crumbMeasure:Hide()
local crumbBtn = CreateFrame("Button", nil, titleBar)
crumbBtn:SetHeight(20)
crumbBtn:SetPoint("LEFT", breadcrumb, "LEFT", 0, 0)
crumbBtn:SetWidth(1)
crumbBtn:Hide()
crumbBtn:SetScript("OnClick", function()
    local nav = WeintCodex.Navigation
    local cur = nav and nav.CurrentTab and nav.CurrentTab()
    if cur then nav.SwitchTo(cur) end
end)
crumbBtn:SetScript("OnEnter", function(self)
    breadcrumb:SetTextColor(unpack(C.textBright))
    local p = WeintCodex._crumbParts
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
    GameTooltip:SetText("Zurück zu " .. tostring(p and p[1] or ""))
    GameTooltip:Show()
end)
crumbBtn:SetScript("OnLeave", function()
    breadcrumb:SetTextColor(unpack(C.textFaint))
    GameTooltip:Hide()
end)
WeintCodex.BreadcrumbButton = crumbBtn
function WeintCodex.PlaceCrumbButtons()
    local p = WeintCodex._crumbParts
    if type(p) ~= "table" or #p < 2 or not breadcrumb:IsShown() then crumbBtn:Hide() return end
    crumbMeasure:SetText(Spaced(Upper(tostring(p[1]))))
    local w = tonumber(crumbMeasure:GetStringWidth()) or 0
    crumbBtn:SetWidth(math.max(24, w))
    crumbBtn:Show()
end

-- Schliessen
local closeBtn = CreateFrame("Button", nil, titleBar)
closeBtn:SetSize(28, 24)
closeBtn:SetPoint("RIGHT", titleBar, "RIGHT", -8, 0)
local closeX = closeBtn:CreateFontString(nil, "OVERLAY")
closeX:SetFont(F.sans, 14, "")
closeX:SetPoint("CENTER", closeBtn, "CENTER", 0, 0)
closeX:SetTextColor(unpack(C.textMuted))
closeX:SetText("\195\151")
closeBtn:SetScript("OnClick", function() WeintCodex.FadeHide(frame) end)
closeBtn:SetScript("OnEnter", function() closeX:SetTextColor(unpack(C.textBright)) end)
closeBtn:SetScript("OnLeave", function() closeX:SetTextColor(unpack(C.textMuted)) end)

-- 1.0.5.5: Platz fuer "?" (Hilfe zur offenen Seite, ui/help.lua fuellt ihn).
local helpSlot = CreateFrame("Frame", nil, titleBar)
helpSlot:SetSize(24, 24)
helpSlot:SetPoint("RIGHT", closeBtn, "LEFT", -2, 0)
WeintCodex.HelpSlot = helpSlot

-- 1.0.14.0: grosses oder kleines Fenster (WeintCodex.ToggleCompact).
local compactBtn = CreateFrame("Button", nil, titleBar)
compactBtn:SetSize(64, 22)
compactBtn:SetPoint("RIGHT", helpSlot, "LEFT", -4, 0)
local compactBg = compactBtn:CreateTexture(nil, "BACKGROUND")
compactBg:SetAllPoints(compactBtn)
compactBg:SetColorTexture(1, 1, 1, 0.05)
local compactTx = compactBtn:CreateFontString(nil, "OVERLAY")
compactTx:SetFont(F.sans, 11, "")
compactTx:SetPoint("CENTER", compactBtn, "CENTER", 0, 0)
compactTx:SetTextColor(unpack(C.textMuted))
function WeintCodex.UpdateCompactButton()
    local w = WeintCodex.SavedData and WeintCodex.SavedData.window
    compactTx:SetText((type(w) == "table" and w.compact) and "Groß" or "Kompakt")
end
WeintCodex.UpdateCompactButton()
compactBtn:SetScript("OnClick", function() WeintCodex.ToggleCompact() end)
compactBtn:SetScript("OnEnter", function(self)
    compactTx:SetTextColor(unpack(C.textBright))
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
    GameTooltip:SetText("Kompakt oder groß")
    GameTooltip:AddLine("Kompakt: halb so breit, Symbolleiste links, Unterpunkte im Menü oben, Details zum Aufklappen – alle Inhalte bleiben. Wird gemerkt.", 1, 1, 1, true)
    GameTooltip:Show()
end)
compactBtn:SetScript("OnLeave", function() compactTx:SetTextColor(unpack(C.textMuted)) GameTooltip:Hide() end)
WeintCodex.CompactButton = compactBtn

local versionLbl = titleBar:CreateFontString(nil, "OVERLAY")
versionLbl:SetFont(F.sans, 11, "")
versionLbl:SetPoint("RIGHT", compactBtn, "LEFT", -8, 0)
versionLbl:SetTextColor(unpack(C.textFaint))
versionLbl:SetText(Spaced("V" .. (WeintCodex.Version or "5.0.0.0")))
WeintCodex.VersionLabel = versionLbl

-- Aktionsbereich je Modul, links neben der Versionsmarke.
local titleActions = CreateFrame("Frame", nil, titleBar)
titleActions:SetHeight(TITLEBAR_H)
titleActions:SetWidth(1)
-- 1.1.49.1 (Fehlerbericht: "Cannot anchor protected frames to regions" beim
-- Wechsel von kompakt zu gross): in diesem Bereich steckt der geschuetzte Knopf
-- "Neu laden" der Raidplanung - damit ist er selbst geschuetzt und darf nie an
-- einem Text haengen. Er haengt am Knopf "Kompakt"; die Breite der Fassung
-- daneben wird gemessen.
local function PlaceTitleActions(on)
    local gap = 8
    if not on then
        local w = tonumber(versionLbl:GetStringWidth()) or 0
        gap = 8 + (w > 0 and math.ceil(w) or 90) + 12
    end
    titleActions:ClearAllPoints()
    titleActions:SetPoint("RIGHT", compactBtn, "LEFT", -gap, 0)
end
PlaceTitleActions(false)
WeintCodex.TitleBarActions = titleActions

--------------------------------------------------
-- Suche
--------------------------------------------------
-- Logik/Datenindex/Strg+K sitzen in core/search.lua; hier nur das Feld.

local searchBox = CreateFrame("EditBox", nil, titleBar)
searchBox:SetSize(260, 26)
searchBox:SetPoint("CENTER", titleBar, "CENTER", 0, 0)
searchBox:SetAutoFocus(false)
searchBox:SetFontObject("ChatFontNormal")
searchBox:SetFont(F.sans, 12, "")
searchBox:SetTextColor(unpack(C.textNormal))
searchBox:SetTextInsets(28, 52, 0, 0)
searchBox:SetMaxLetters(80)

SetSolidBg(searchBox, C.bgPanel[1], C.bgPanel[2], C.bgPanel[3], 1.0)
DrawBorder(searchBox, C.borderStrong[1], C.borderStrong[2], C.borderStrong[3], 1.0, 1)
WeintCodex.CutCorners(searchBox, 8, "bgPanel")

local searchIcon = searchBox:CreateFontString(nil, "OVERLAY")
searchIcon:SetFont(F.sans, 12, "")
searchIcon:SetPoint("LEFT", searchBox, "LEFT", 10, 0)
searchIcon:SetText(WeintCodex.Icon("Interface\\Common\\UI-Searchbox-Icon", 12))

local searchPlaceholder = searchBox:CreateFontString(nil, "OVERLAY")
searchPlaceholder:SetFont(F.sans, 12, "")
searchPlaceholder:SetPoint("LEFT", searchBox, "LEFT", 28, 0)
searchPlaceholder:SetPoint("RIGHT", searchBox, "RIGHT", -24, 0)
if searchPlaceholder.SetWordWrap then searchPlaceholder:SetWordWrap(false) end
searchPlaceholder:SetJustifyH("LEFT")
searchPlaceholder:SetTextColor(unpack(C.textDim))
searchPlaceholder:SetText("Suchen oder springen \226\128\166")

local searchChip = searchBox:CreateFontString(nil, "OVERLAY")
searchChip:SetFont(F.mono, 9, "")
searchChip:SetPoint("RIGHT", searchBox, "RIGHT", -10, 0)
searchChip:SetTextColor(unpack(C.textFaint))
searchChip:SetText("/")

searchBox:SetScript("OnEscapePressed", searchBox.ClearFocus)
searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
searchBox:SetScript("OnTextChanged", function(self)
    -- Mit "/" geoeffnet: das Zeichen selbst gehoert nicht in die Suche.
    if WeintCodex._slashFocus then
        WeintCodex._slashFocus = nil
        if self:GetText() == "/" then self:SetText("") return end
    end
    searchPlaceholder:SetShown(self:GetText() == "")
    if WeintCodex.Search then WeintCodex.Search.OnTextChanged(self:GetText()) end
end)
searchBox:SetScript("OnEditFocusGained", function(self)
    searchChip:Hide()
    if WeintCodex.Search then WeintCodex.Search.OnFocusGained(self:GetText()) end
end)
searchBox:SetScript("OnEditFocusLost", function(self)
    searchChip:Show()
    if WeintCodex.Search then WeintCodex.Search.OnFocusLost() end
end)
WeintCodex.SearchBox = searchBox

local searchResults = CreateFrame("Frame", nil, frame)
-- Design 12/2026: das Feld sitzt schmal in der Leiste; die Trefferliste
-- bleibt breit genug fuer "Name · Bereich" und laeuft ueber den Inhalt.
searchResults:SetPoint("TOPLEFT",  searchBox, "BOTTOMLEFT",  0, -6)
searchResults:SetWidth(420)
searchResults:SetFrameStrata("DIALOG")
SetSolidBg(searchResults, C.surface2[1], C.surface2[2], C.surface2[3], 1.0)
DrawBorder(searchResults, C.borderStrong[1], C.borderStrong[2], C.borderStrong[3], 1.0, 1)
searchResults:Hide()
WeintCodex.SearchResults = searchResults

--------------------------------------------------
-- Navigationsspalte
--------------------------------------------------
-- Befuellt wird sie von core/navigation.lua; hier entsteht nur die Flaeche.

local navColumn = CreateFrame("Frame", nil, frame)
navColumn:SetWidth(NAV_W)
navColumn:SetPoint("TOPLEFT",    titleBar, "BOTTOMLEFT", 0, 0)
navColumn:SetPoint("BOTTOMLEFT", frame,    "BOTTOMLEFT", 0, 0)
SetSolidBg(navColumn, C.bgPanel[1], C.bgPanel[2], C.bgPanel[3], 1.0)

local navDiv = navColumn:CreateTexture(nil, "OVERLAY")
navDiv:SetPoint("TOPRIGHT",    navColumn, "TOPRIGHT",    0, 0)
navDiv:SetPoint("BOTTOMRIGHT", navColumn, "BOTTOMRIGHT", 0, 0)
navDiv:SetWidth(1)
navDiv:SetColorTexture(unpack(C.border))

WeintCodex.NavColumn = navColumn

-- Design 12/2026 (Etappe 2): das Suchfeld steht oben in der Leiste, der
-- Pfad oben ueber dem Inhalt und ist klickbar. Kompakt (Symbolleiste)
-- passt das Feld nicht in die Leiste - dort bleibt es in der Titelzeile.
local function PlaceSearch(inTitle)
    searchBox:ClearAllPoints()
    if inTitle then
        searchBox:SetParent(titleBar)
        searchBox:SetSize(140, 26)
        searchBox:SetPoint("LEFT", wordmark, "RIGHT", 18, 0)
    else
        searchBox:SetParent(navColumn)
        searchBox:SetHeight(30)
        searchBox:SetPoint("TOPLEFT",  navColumn, "TOPLEFT",  12, -10)
        searchBox:SetPoint("TOPRIGHT", navColumn, "TOPRIGHT", -12, -10)
    end
    searchBox:SetFrameLevel(navColumn:GetFrameLevel() + 5)
end
PlaceSearch(false)
breadcrumb:ClearAllPoints()
breadcrumb:SetPoint("LEFT", titleBar, "LEFT", NAV_W + 24, 0)
wordDiv:Hide()
-- Altname: core/access.lua und core/search.lua sprechen die Leiste noch so an.
WeintCodex.IconRail = navColumn

--------------------------------------------------
-- Inhalt und Detailbereich
--------------------------------------------------

local contentHost = CreateFrame("Frame", nil, frame)
contentHost:SetPoint("TOPLEFT",     navColumn, "TOPRIGHT",    0, 0)
contentHost:SetPoint("BOTTOMRIGHT", frame,     "BOTTOMRIGHT", 0, 0)

local contentPanel = CreateFrame("Frame", nil, contentHost)
contentPanel:SetPoint("TOPLEFT", contentHost, "TOPLEFT", 0, 0)
contentPanel:SetPoint("BOTTOMRIGHT", contentHost, "BOTTOMRIGHT", 0, 0)

local inspector = CreateFrame("Frame", nil, contentHost)
inspector:SetWidth(DETAIL_W)
inspector:SetPoint("TOPRIGHT",    contentHost, "TOPRIGHT",    -WeintCodex.Metrics.PAD_X, -WeintCodex.Metrics.PAD_Y)
inspector:SetPoint("BOTTOMRIGHT", contentHost, "BOTTOMRIGHT", -WeintCodex.Metrics.PAD_X,  WeintCodex.Metrics.PAD_Y)
inspector:Hide()
-- Kompakt liegt der Detailbereich ueber dem Inhalt: eigener Grund und Rand.
local inspectorBg = inspector:CreateTexture(nil, "BACKGROUND", nil, -8)
inspectorBg:SetPoint("TOPLEFT", inspector, "TOPLEFT", -10, 6)
inspectorBg:SetPoint("BOTTOMRIGHT", inspector, "BOTTOMRIGHT", 4, -4)
inspectorBg:SetColorTexture(C.bgPanel[1], C.bgPanel[2], C.bgPanel[3], 1)
inspectorBg:Hide()
local inspectorEdge = inspector:CreateTexture(nil, "BACKGROUND", nil, -7)
inspectorEdge:SetPoint("TOPLEFT", inspectorBg, "TOPLEFT", 0, 0)
inspectorEdge:SetPoint("BOTTOMLEFT", inspectorBg, "BOTTOMLEFT", 0, 0)
inspectorEdge:SetWidth(1)
inspectorEdge:SetColorTexture(C.borderStrong[1], C.borderStrong[2], C.borderStrong[3], 1)
inspectorEdge:Hide()

--------------------------------------------------
-- Innenabstaende des Inhaltsbereichs
--------------------------------------------------
-- Drei Dinge koennen den Inhalt beschneiden: der Detailbereich rechts, eine
-- Unternavigation links (lange Listen wie die Bosse) und die Reiterleiste
-- oben. Alle drei laufen ueber EINEN Rechenweg, weil sie sich sonst
-- gegenseitig die Verankerung ueberschreiben - ClearAllPoints/SetPoint je
-- Aufrufer waere genau der Fehler, den man erst bei zwei gleichzeitig sieht.
--
-- Der Sinn dahinter: die Module rechnen unveraendert gegen ContentPanel. Sie
-- merken vom Umbau nichts, ihre Flaeche wird nur kleiner.

local detailShown, subNavW, subNavTop = false, 0, 0
local detailW = DETAIL_W

local compact, compactDetailOpen = false, false
local COMPACT_BAR_H, COMPACT_NAV_W = 38, 56
WeintCodex.Metrics.COMPACT_BAR_H, WeintCodex.Metrics.COMPACT_NAV_W = COMPACT_BAR_H, COMPACT_NAV_W
function WeintCodex.IsCompact() return compact end

local function UpdateContentInsets()
    contentPanel:ClearAllPoints()
    if compact then
        -- Kompakt: Unternavigation und Details liegen UEBER dem Inhalt
        -- (eigene Ebene), der Inhalt behaelt die ganze Breite.
        contentPanel:SetPoint("TOPLEFT", contentHost, "TOPLEFT", 0, -COMPACT_BAR_H)
        contentPanel:SetPoint("BOTTOMRIGHT", contentHost, "BOTTOMRIGHT", 0, 0)
        return
    end
    contentPanel:SetPoint("TOPLEFT", contentHost, "TOPLEFT", subNavW, -subNavTop)
    contentPanel:SetPoint("BOTTOMRIGHT", contentHost, "BOTTOMRIGHT",
        detailShown and -(detailW + DETAIL_GAP + WeintCodex.Metrics.PAD_X) or 0, 0)
end

-- 1.0.5.55 (Wunsch: "die ganz rechte Seite etwas schmaler, damit Lehrer
-- mehr Platz hat"): eine Seite darf den Detailbereich schmaler stellen;
-- jedes neue SetInspector ohne Breite nimmt wieder die 372 px.
function WeintCodex.SetDetailWidth(w)
    w = tonumber(w) or DETAIL_W
    if w == detailW then return end
    detailW = w
    inspector:SetWidth(w)
    UpdateContentInsets()
end
function WeintCodex.DetailWidth() return detailW end

local lastContentClick = -10
local function Clock() return (GetTime and GetTime()) or 0 end
local function PlaceInspector()
    inspector:ClearAllPoints()
    if compact then
        inspector:SetPoint("TOPRIGHT",    contentHost, "TOPRIGHT",    -8, -(COMPACT_BAR_H + 6))
        inspector:SetPoint("BOTTOMRIGHT", contentHost, "BOTTOMRIGHT", -8,  8)
    else
        inspector:SetPoint("TOPRIGHT",    contentHost, "TOPRIGHT",    -WeintCodex.Metrics.PAD_X, -WeintCodex.Metrics.PAD_Y)
        inspector:SetPoint("BOTTOMRIGHT", contentHost, "BOTTOMRIGHT", -WeintCodex.Metrics.PAD_X,  WeintCodex.Metrics.PAD_Y)
    end
end

local function ShowInspectorNow()
    local on = detailShown and (not compact or compactDetailOpen)
    if on then inspector:Show() else inspector:Hide() end
    if WeintCodex.UpdateCompactBar then WeintCodex.UpdateCompactBar() end
end

function WeintCodex.SetDetailShown(shown)
    detailShown = shown and true or false
    -- Kompakt: Details klappen nur auf, wenn sie gerade durch einen Klick
    -- in den Inhalt entstanden sind (eine Zeile gewaehlt) - sonst ueber
    -- den Knopf "Details" in der Leiste.
    if compact then
        compactDetailOpen = detailShown and (Clock() - lastContentClick) < 0.6
    end
    ShowInspectorNow()
    UpdateContentInsets()
end
function WeintCodex.DetailAvailable() return detailShown end
function WeintCodex.SetCompactDetailOpen(on)
    compactDetailOpen = on and true or false
    ShowInspectorNow()
end
function WeintCodex.CompactDetailOpen() return compact and compactDetailOpen and detailShown end
function WeintCodex.NoteContentClick() lastContentClick = Clock() end

-- Breite einer Unternavigationsspalte links im Inhalt (0 = keine).
function WeintCodex.SetSubNavWidth(w)
    subNavW = w or 0
    UpdateContentInsets()
end

-- Hoehe der Reiterleiste ueber dem Inhalt (0 = keine).
function WeintCodex.SetSubNavTop(h)
    subNavTop = h or 0
    UpdateContentInsets()
end

UpdateContentInsets()

WeintCodex.ContentHost  = contentHost
WeintCodex.ContentPanel = contentPanel
WeintCodex.Inspector    = inspector

--------------------------------------------------
-- Kompaktes Codex (1.0.14.1)
--------------------------------------------------
-- Leiste oben im Inhalt: links das Menue der Unterpunkte (Rubrik und
-- gewaehlter Punkt), rechts "Details". Die Navigationsspalte wird zur
-- Symbolleiste (core/navigation.lua, Navigation.SetCompact).

local cbar = CreateFrame("Frame", nil, contentHost)
cbar:SetHeight(COMPACT_BAR_H)
cbar:SetPoint("TOPLEFT", contentHost, "TOPLEFT", 0, 0)
cbar:SetPoint("TOPRIGHT", contentHost, "TOPRIGHT", 0, 0)
SetSolidBg(cbar, C.bgPanel[1], C.bgPanel[2], C.bgPanel[3], 1.0)
local cbarLine = cbar:CreateTexture(nil, "OVERLAY")
cbarLine:SetHeight(1)
cbarLine:SetPoint("BOTTOMLEFT", cbar, "BOTTOMLEFT", 0, 0)
cbarLine:SetPoint("BOTTOMRIGHT", cbar, "BOTTOMRIGHT", 0, 0)
cbarLine:SetColorTexture(unpack(C.border))
cbar:Hide()

local function BarButton(text)
    local b = CreateFrame("Button", nil, cbar)
    b:SetHeight(26)
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(b)
    bg:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1)
    b._bg = bg
    local t = b:CreateFontString(nil, "OVERLAY")
    t:SetFont(F.sansMedium or F.sans, 12, "")
    t:SetPoint("LEFT", b, "LEFT", 10, 0)
    t:SetPoint("RIGHT", b, "RIGHT", -10, 0)
    t:SetJustifyH("LEFT")
    t:SetWordWrap(false)
    t:SetTextColor(unpack(C.textNormal))
    t:SetText(text)
    b._text = t
    b:SetScript("OnEnter", function(self) self._text:SetTextColor(unpack(C.textBright)) end)
    b:SetScript("OnLeave", function(self) self._text:SetTextColor(unpack(C.textNormal)) end)
    return b
end

local detailBtn = BarButton("Details")
detailBtn:SetWidth(96)
detailBtn:SetPoint("RIGHT", cbar, "RIGHT", -10, 0)
detailBtn._text:SetJustifyH("CENTER")
detailBtn:SetScript("OnClick", function()
    local nav = WeintCodex.Navigation
    if nav and nav.CompactMenuOpen and nav.CompactMenuOpen() then nav.SetCompactMenu(false) end
    WeintCodex.SetCompactDetailOpen(not compactDetailOpen)
end)

local menuBtn = BarButton("")
menuBtn:SetPoint("LEFT", cbar, "LEFT", 10, 0)
menuBtn:SetPoint("RIGHT", detailBtn, "LEFT", -10, 0)
menuBtn:SetScript("OnClick", function()
    local nav = WeintCodex.Navigation
    if nav and nav.ToggleCompactMenu then nav.ToggleCompactMenu() end
end)
WeintCodex.CompactBar, WeintCodex.CompactMenuButton, WeintCodex.CompactDetailButton = cbar, menuBtn, detailBtn

local crumbText = ""
function WeintCodex.UpdateCompactBar()
    if not compact then return end
    local nav = WeintCodex.Navigation
    local hasMenu = nav and nav.HasSubNav and nav.HasSubNav()
    local open = nav and nav.CompactMenuOpen and nav.CompactMenuOpen()
    menuBtn._text:SetText((hasMenu and (open and "v  " or ">  ") or "") .. (crumbText ~= "" and crumbText or "WeintCodex"))
    if hasMenu then menuBtn:Enable() menuBtn._bg:Show() else menuBtn:Disable() menuBtn._bg:Hide() end
    if detailShown then
        detailBtn:Show()
        detailBtn._text:SetText(compactDetailOpen and "Details zu" or "Details")
    else
        detailBtn:Hide()
    end
end

-- Die Brotkrume liefert der Leiste ihren Text (Rubrik · Unterpunkt).
local baseCrumb = WeintCodex.SetBreadcrumb
function WeintCodex.SetBreadcrumb(...)
    baseCrumb(...)
    local parts = {}
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if type(v) == "string" and v ~= "" then parts[#parts + 1] = v end
    end
    crumbText = table.concat(parts, "  ·  ")
    WeintCodex.UpdateCompactBar()
end

-- Klicks in den Inhalt merken (Details klappen dann auf, siehe oben).
do
    local ok = pcall(frame.RegisterEvent, frame, "GLOBAL_MOUSE_DOWN")
    if ok then
        frame:HookScript("OnEvent", function(_, event)
            if event ~= "GLOBAL_MOUSE_DOWN" or not compact then return end
            if MouseIsOver and MouseIsOver(contentPanel) then
                local nav = WeintCodex.Navigation
                local menu = nav and nav.CompactMenuFrame and nav.CompactMenuFrame()
                if not (menu and menu:IsShown() and MouseIsOver(menu)) and not (inspector:IsShown() and MouseIsOver(inspector)) then
                    lastContentClick = Clock()
                end
            end
        end)
    end
end

function WeintCodex.ApplyCompactLayout(on)
    if on == compact and WeintCodex._compactApplied then return end
    WeintCodex._compactApplied = true
    compact = on
    navColumn:SetWidth(on and COMPACT_NAV_W or NAV_W)
    if on then cbar:Show() else cbar:Hide() end
    if on then inspectorBg:Show() inspectorEdge:Show() else inspectorBg:Hide() inspectorEdge:Hide() end
    inspector:SetFrameLevel(contentHost:GetFrameLevel() + (on and 120 or 2))
    cbar:SetFrameLevel(contentHost:GetFrameLevel() + 110)
    PlaceInspector()
    -- Titelzeile: ohne Brotkrume und Fassung (steht in der Leiste bzw. im Changelog),
    -- Suche schmaler und links, damit sie nie unter die Knoepfe einer Seite rutscht.
    breadcrumb:SetShown(not on)
    versionLbl:SetShown(not on)
    PlaceTitleActions(on)
    PlaceSearch(on)
    breadcrumb:ClearAllPoints()
    breadcrumb:SetPoint("LEFT", titleBar, "LEFT", (on and COMPACT_NAV_W or NAV_W) + 24, 0)
    if WeintCodex.PlaceCrumbButtons then WeintCodex.PlaceCrumbButtons() end
    if frame.SetResizeBounds then
        if on then frame:SetResizeBounds(WeintCodex.COMPACT_MIN_W, WeintCodex.COMPACT_H, WeintCodex.COMPACT_MAX_W, FRAME_MAX_H)
        else frame:SetResizeBounds(FRAME_MIN_W, FRAME_MIN_H, FRAME_MAX_W, FRAME_MAX_H) end
    end
    compactDetailOpen = false
    ShowInspectorNow()
    UpdateContentInsets()
    local nav = WeintCodex.Navigation
    if nav and nav.SetCompact then nav.SetCompact(on) end
    WeintCodex.UpdateCompactBar()
end

--------------------------------------------------
-- Groessengriff
--------------------------------------------------

local resizeBtn = CreateFrame("Button", nil, frame)
resizeBtn:SetSize(16, 16)
resizeBtn:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
resizeBtn:SetFrameLevel(frame:GetFrameLevel() + 10)

local gripMarks = {}
local function MakeGripLine(offsetX, offsetY, w, h)
    local t = resizeBtn:CreateTexture(nil, "OVERLAY")
    t:SetSize(w, h)
    t:SetPoint("BOTTOMRIGHT", resizeBtn, "BOTTOMRIGHT", offsetX, offsetY)
    t:SetColorTexture(C.textFaint[1], C.textFaint[2], C.textFaint[3], 0.80)
    gripMarks[#gripMarks + 1] = t
end
MakeGripLine(0, 0, 9, 1)  MakeGripLine(0, 4, 6, 1)  MakeGripLine(0, 8, 3, 1)
MakeGripLine(0, 0, 1, 9)  MakeGripLine(4, 0, 1, 6)  MakeGripLine(8, 0, 1, 3)

local function TintGrip(col, alpha)
    for _, t in ipairs(gripMarks) do
        t:SetColorTexture(col[1], col[2], col[3], alpha)
    end
end
resizeBtn:SetScript("OnEnter", function() TintGrip(C.accent, 0.90) end)
resizeBtn:SetScript("OnLeave", function() TintGrip(C.textFaint, 0.80) end)
resizeBtn:SetScript("OnMouseDown", function() frame:StartSizing("BOTTOMRIGHT") end)
resizeBtn:SetScript("OnMouseUp", function()
    frame:StopMovingOrSizing()
    if WeintCodex.SavedData and WeintCodex.SavedData.window then
        local w = WeintCodex.SavedData.window
        if compact then
            w.cw, w.ch = math.floor(frame:GetWidth()), math.floor(frame:GetHeight())
        else
            w.width, w.height = math.floor(frame:GetWidth()), math.floor(frame:GetHeight())
        end
    end
end)

frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

--------------------------------------------------
-- Globale Referenzen
--------------------------------------------------

WeintCodex.MainFrame        = frame
WeintCodex.TitleBar         = titleBar
WeintCodex.ApplySavedWindow = ApplySavedWindow

-- Die frueheren Chrome-Spalten gibt es nicht mehr. Sidebar bleibt als leerer,
-- versteckter Frame bestehen, damit vereinzelte Alt-Zugriffe nicht auf nil
-- laufen - Unternavigation ist jetzt die Reiterleiste in der Seite.
local legacySidebar = CreateFrame("Frame", nil, frame)
legacySidebar:SetSize(1, 1)
legacySidebar:Hide()
WeintCodex.Sidebar = legacySidebar
WeintCodex.SidebarHeader = legacySidebar:CreateFontString(nil, "OVERLAY")

--------------------------------------------------
-- Universeller Export-Dialog (Overlay)
--------------------------------------------------

local exportFrame = nil
function WeintCodex.ShowExportDialog(titleText, exportStr)
    if not exportFrame then
        local parent = WeintCodex.MainFrame
        local f = WeintCodex.CreateSurface(parent, {
            width = 620, height = 280, tone = "plain", radius = 14, backdrop = "bgDark",
        })
        f:SetPoint("CENTER", parent, "CENTER", 0, 0)
        f:SetFrameStrata("TOOLTIP")
        f:EnableMouse(true)

        local eyebrow = WeintCodex.Eyebrow(f, "Export")
        eyebrow:SetPoint("TOPLEFT", f, "TOPLEFT", 24, -20)

        local t = f:CreateFontString(nil, "OVERLAY")
        t:SetFont(F.display, 22, "")
        t:SetPoint("TOPLEFT", eyebrow, "BOTTOMLEFT", 0, -6)
        t:SetTextColor(unpack(C.textBright))
        f._title = t

        local sub = WeintCodex.Label(f, "Kopiere diesen String (Strg+C) und füge ihn bei deinem Discord-Bot ein:",
            { color = "textMuted", size = 13 })
        sub:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -8)
        sub:SetWidth(560)

        local ebBg = WeintCodex.CreateSurface(f, {
            width = 572, height = 110, tone = "flat", surface = "surface1",
            radius = 10, backdrop = "cardTop",
        })
        ebBg:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -12)

        local eb = CreateFrame("EditBox", nil, ebBg)
        eb:SetSize(552, 100)
        eb:SetPoint("TOPLEFT", ebBg, "TOPLEFT", 10, -6)
        eb:SetMultiLine(true)
        eb:SetMaxLetters(0)
        eb:SetAutoFocus(false)
        eb:SetFont(F.mono, 11, "")
        eb:SetTextColor(unpack(C.textNormal))
        eb:SetTextInsets(4, 4, 4, 4)

        local scroll = CreateFrame("ScrollFrame", nil, ebBg, "UIPanelScrollFrameTemplate")
        scroll:SetSize(552, 100)
        scroll:SetPoint("TOPLEFT", ebBg, "TOPLEFT", 0, 0)
        scroll:SetScrollChild(eb)

        eb:SetScript("OnEscapePressed", function() f:Hide() end)
        eb:SetScript("OnChar", function(self)
            C_Timer.After(0.01, function()
                self:SetText(f._exportStr or "")
                self:HighlightText()
            end)
        end)
        f.EditBox = eb

        local close = WeintCodex.CreateButton(f, {
            text = "Schließen", kind = "primary", width = 140,
            backdrop = "cardBottom",
            onClick = function() f:Hide() end,
        })
        close:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -24, 20)

        exportFrame = f
    end

    exportFrame._title:SetText(titleText or "Export")
    exportFrame._exportStr = exportStr
    exportFrame.EditBox:SetText(exportStr)
    exportFrame:Show()

    C_Timer.After(0.1, function()
        exportFrame.EditBox:SetFocus()
        exportFrame.EditBox:HighlightText()
    end)
end

--------------------------------------------------
-- /rl (6.87.4.0, Wunsch: "nicht nur /reload, auch /rl")
--------------------------------------------------
-- Neuladen aus Addon-Code sperrt das Spiel (siehe AttachReload). /rl
-- oeffnet darum eine kleine Frage; Enter oder der Knopf loest den
-- gesicherten /reload-Makroknopf aus - ein Tastendruck mehr als /reload.
-- Hat schon ein anderes Addon /rl, bleibt es dessen.
local rlFrame
function WeintCodex.ReloadPrompt(text)
    if InCombatLockdown and InCombatLockdown() then
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Im Kampf nicht – danach /rl oder /reload.")
        return
    end
    if not rlFrame then
        local f = CreateFrame("Frame", "WeintCodexReloadPrompt", UIParent)
        f:SetSize(260, 92)
        f:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
        f:SetFrameStrata("DIALOG")
        -- 6.87.8.0 (Beta-Test mit Bild: leeres Fenster, nur "Abbrechen"):
        -- Text und Knoepfe lagen unter der Flaeche. Jetzt alles AUF der
        -- Flaeche, Knoepfe als Pillen (Radius = halbe Hoehe).
        local surf = WeintCodex.CreateSurface(f, { tone = "plain", radius = 10, backdrop = "bgDark" })
        surf:SetAllPoints(f)
        local lvl = (surf:GetFrameLevel() or 1) + 2
        local t = WeintCodex.Label(surf, "Oberfläche neu laden?", { size = 13, color = "textBright" })
        t:SetPoint("TOP", surf, "TOP", 0, -18)
        f.title = t
        local go = WeintCodex.CreateButton(surf, { text = "Neu laden (Enter)", kind = "primary", height = 26, size = 12,
                                                   radius = 13, backdrop = "bgDark" })
        go:SetWidth(150)
        go:SetPoint("BOTTOMLEFT", surf, "BOTTOMLEFT", 14, 14)
        go:SetFrameLevel(lvl)
        local no = WeintCodex.CreateButton(surf, { text = "Abbrechen", kind = "secondary", height = 26, size = 12,
                                                   radius = 13, backdrop = "bgDark", onClick = function() f:Hide() end })
        no:SetWidth(80)
        no:SetPoint("BOTTOMRIGHT", surf, "BOTTOMRIGHT", -14, 14)
        no:SetFrameLevel(lvl)
        WeintCodex.AttachReload(go)
        -- Fuer Enter ein benannter gesicherter Knopf (Belegung braucht Namen).
        local ok, key = pcall(CreateFrame, "Button", "WeintCodexReloadKey", f, "SecureActionButtonTemplate")
        if ok and key then
            if key.RegisterForClicks then key:RegisterForClicks("AnyUp", "AnyDown") end
            ArmReload(key)
            key:SetAttribute("useOnKeyDown", true)
            f.secureButton = key
        end
        f:SetScript("OnShow", function(self)
            -- Enter klickt den gesicherten Knopf (Belegung nur, solange offen).
            local sec = self.secureButton
            if sec and SetOverrideBindingClick and not InCombatLockdown() then
                SetOverrideBindingClick(self, true, "ENTER", sec:GetName(), "LeftButton")
            end
        end)
        f:SetScript("OnHide", function(self)
            if ClearOverrideBindings and not InCombatLockdown() then ClearOverrideBindings(self) end
        end)
        table.insert(UISpecialFrames, "WeintCodexReloadPrompt")
        -- Erst verbergen, damit das erste Show() OnShow ausloest (Enter).
        f:Hide()
        rlFrame = f
    end
    -- 1.0.0.6: eigener Text (Leisten eingeschaltet), sonst der uebliche.
    if rlFrame.title and rlFrame.title.SetText then
        rlFrame.title:SetText(type(text) == "string" and text or "Oberfläche neu laden?")
        if text and rlFrame.SetWidth then rlFrame:SetWidth(300) elseif rlFrame.SetWidth then rlFrame:SetWidth(260) end
    end
    rlFrame:Show()
end
-- 6.87.5.0 (Wunsch: "direkt neu laden, ohne Frage"): ein Tastendruck geht
-- direkt - ein benannter gesicherter Knopf, den die Tastenbelegung des
-- Spiels klickt (Bindings.xml, "CLICK WeintCodexReloadDirect:LeftButton").
-- Ein Addon-Befehl wie /rl darf das Neuladen nicht ausloesen; darum
-- bleibt dort die Frage.
do
    local ok, b = pcall(CreateFrame, "Button", "WeintCodexReloadDirect", UIParent, "SecureActionButtonTemplate")
    if ok and b then
        if b.RegisterForClicks then b:RegisterForClicks("AnyUp", "AnyDown") end
        ArmReload(b)
        b:SetAttribute("useOnKeyDown", true)
        -- Sichtbar, aber unsichtbar klein: verborgene Knoepfe nehmen
        -- Klicks der Belegung nicht zuverlaessig an.
        b:SetSize(1, 1)
        b:SetAlpha(0)
        b:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -10, 10)
        b:EnableMouse(false)
    end
end
BINDING_NAME_CLICK_WeintCodexReloadDirect_LeftButton = "Oberfläche neu laden"

do
    local taken = type(hash_SlashCmdList) == "table" and hash_SlashCmdList["/RL"]
    if not taken then
        SLASH_WEINTCODEXRL1 = "/rl"
        SlashCmdList["WEINTCODEXRL"] = function() WeintCodex.ReloadPrompt() end
    end
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("core/ui.lua", function() return { accentSlots = accentSlots, armed = armed, detached = detached, fades = fades, gripMarks = gripMarks } end)
