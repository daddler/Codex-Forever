# Oberfläche: Aufbau und Designsprache „Graphit"

## Das Bild

Die Designsprache ist **dieselbe wie in WeintCompanion 5**, und das ist
kein Zufall, sondern eine Anforderung: wer zwischen Spiel und Desktop
wechselt, soll nicht zwei Programme sehen.

Die Werte in `core/ui.lua` sind die Übersetzung von
`../Companion-Forever/gui/theme/tokens.py` in WoW-Gleitkommafarben.
Läuft die Palette dort weiter, wird hier nachgezogen — **und sonst
nirgends.** Ein Hex-Wert ausserhalb von `core/ui.lua` ist eine Fläche,
die beim nächsten Palettenwechsel übersehen wird.

Die Leitideen:

* **Tiefe entsteht durch Schichtung, nicht durch Rahmen.** Eine Karte
  hat keinen umlaufenden Rahmen, sondern einen senkrechten Verlauf und
  eine 1-px-Oberkante. `sunken < base < card < raised` ist die
  Staffelung.
* **Ein Akzent, und er trägt ausschliesslich Bedeutung.** Violett
  (`#7C6CFF`). Er färbt den aktiven Navigationseintrag, den Hauptknopf,
  Fortschritt und Fokusrahmen — sonst nichts. Deshalb bleibt die
  Oberfläche grau.
  `accent`, `purple`, `violet` und `brandA` zeigen alle auf denselben
  Ton; `load_test.lua` hält sie darauf fest.
* **Drei Schriften, drei Aufgaben.** Newsreader (Serife) für
  Überschriften, IBM Plex Sans für alles Bedienbare, IBM Plex Mono für
  Zahlen und Rubriken.
* **Bedeutungsfarben sind vom Akzent unabhängig.** Grün, Gelb, Rot,
  Blau bedeuten immer dasselbe.

## Drei Dinge, die in WoW anders gelöst werden müssen

| Entwurf | In WoW |
|---|---|
| `border-radius` | Frames können keinen haben. Vier Viertelkreis-Masken **in der Farbe dahinter** stanzen die Ecken aus (`CutCorners`). Jede Fläche nimmt deshalb ein `backdrop` — der Aufrufer muss wissen, worauf sie liegt. |
| `linear-gradient(180deg, a, b)` | `SetGradient("VERTICAL", min, max)` läuft von **unten nach oben**. Die beiden Farben werden vertauscht übergeben (`ApplyVerticalGradient`). |
| `letter-spacing` | Gibt es nicht. Die Sperrung der Rubriklabels wird durch eingefügte Haarspatien nachgebildet (`Spaced`) — **je Zeichen, nicht je Byte** (siehe unten). |

## UTF-8

Der Client liefert und erwartet UTF-8, Lua 5.1 kennt aber nur Bytes.
Jede Stelle, die Text **zeichenweise** anfasst — sperren, kürzen,
versalisieren — muss selbst wissen, wo ein Zeichen anfängt.

Tut sie das nicht, zerfällt ein Umlaut in seine zwei Bytes, und der
Client zeichnet für jedes ein leeres Kästchen. So wurde in der
Vorgängerfassung aus „ÜBERSICHT" ein „<>BERSICHT".

**Nie** `string.upper`, `#` oder `:sub` auf Anzeigetext. Stattdessen:

| statt | nimm |
|---|---|
| `string.upper(s)` | `WeintCodex.Upper(s)` |
| `#s` | `WeintCodex.Utf8Len(s)` |
| `s:sub(a, b)` | `WeintCodex.Utf8Sub(s, a, b)` |
| Kürzen | `WeintCodex.Truncate(s, n)` |
| Sperren | `WeintCodex.Spaced(s)` |

`FormatGrouped` hat denselben Grund für einen kleinen Umweg: `string.reverse`
dreht Bytes. Ein direkt eingefügtes schmales Leerzeichen käme verdreht und
damit als ungültige UTF-8-Folge wieder heraus.

## Der Fensteraufbau

```
┌──────────────────────────────────────────────────────────┐
│ Titelleiste 40   [Marke] WeintCodex · Pfad   Suche   v…×│
├────────────┬─────────────────────────────────────────────┤
│            │                                             │
│ Navigation │   ContentPanel          │  Detailbereich    │
│    232     │   (die Seite)           │      372          │
│            │                         │                   │
│ ┌────────┐ │                         │                   │
│ │ Konto  │ │                         │                   │
│ └────────┘ │                         │                   │
└────────────┴─────────────────────────────────────────────┘
```

* **`core/ui.lua`** baut die Flächen und die Bausteine (Karte, Knopf,
  Schalter, Regler, Chip, Statuspunkt, Seitenkopf, Absatz, Bildlauf,
  Artwork).
* **`core/navigation.lua`** füllt die Navigationsspalte, verteilt die
  Klicks auf die Module (`SwitchTo`), zeichnet die Startseite
  (`ShowHome`) und stellt den Detailbereich bereit (`SetInspector`).
* **Die Spalte ist die Informationsarchitektur** *(seit 6.13.0.0)*,
  nicht die Reihenfolge, in der Funktionen entstanden sind. Vier
  Gruppen, je eine Frage:
  * **Leveln** – mein Charakter und sein Weg: Übersicht (das Cockpit:
    was jetzt wichtig ist), Charakter (Zustand), Lehrer (Wissen über die
    Entwicklung der Klasse, bewusst eigenständig; seit 6.15.0.0 mit zwei
    Reitern „Zauber und Waffen“ | „Klassenquests“ – die Reiterleiste baut
    `Trainer.Show(view)`, `Navigation.SUBTABS.klassenquests` schlägt den
    zweiten auf), Berufe (seit
    6.14.0.0: Rezepte nach deiner Fertigkeit, Berufslehrer;
    `modules/professions.lua`, Details in `docs/systems/character.md`),
    Dungeons (nachschlagen; die Übersicht verlinkt nur, sie ersetzt es
    nicht).
  * **Gruppe** – zusammen spielen: Gruppencheck (Bereitschaft),
    Schlachtzüge (Wissen), Anmeldung und Kalender (Organisation).
  * **Gilde** – Materialien.
  * **System** – Companion mit zwei Reitern, **Synchronisierung** und
    **Import** (`WCIMPORT:`-Strings), und Einstellungen.

  Regeln: Die Spalte ist **stabil** – nichts blendet sich nach Stufe ein
  oder aus; den Kontext liefert die Übersicht. Jede Information hat
  **einen** Platz in der Spalte, verlinkt werden darf sie von überall.
  Import hat seit 6.13.0.0 keinen eigenen Eintrag mehr: Er ist derselbe
  Datenkanal wie die Companion. Die ID `import` bleibt –
  `Navigation.SUBTABS` führt sie auf den Reiter unter Companion
  (`GoToTab`/`SwitchTo` markieren Companion und schlagen den Reiter
  auf), damit `/wc import`, die Suche und alle Verweise weiter tragen.
  `Navigation.Tabs()` liefert die Spalte zum Nachlesen; `load_test.lua`
  (Abschnitt „Navigation“) hält Gruppen, Reihenfolge, Freigaben,
  Erreichbarkeit jedes Eintrags und jedes Suchtreffers sowie die
  Slash-Befehle fest. Vorher: 6.6.2.1 ordnete nach dem, was ansteht
  (Gruppencheck unter Leveln, „Schlachtzug“ mit Anmeldung und Kalender,
  Import unter Gilde); davor stand „Raid“ oben – eine Ordnung aus Mists
  of Pandaria.
* **Die Startseite** *(seit 6.11.0.0 `modules/home.lua`, vorher in
  `core/navigation.lua`)* beantwortet eine Frage: **„Was mache ich als
  Nächstes?“** Forever ist ein neues Spiel, alle fangen bei Stufe 1 an –
  Schlachtzug, Anmeldung, Gildenbank und Companion stehen links in der
  Spalte, nicht hier. Aufbau:
  * **Gestalt seit 6.11.0.2: der Entwurf des Spielers** (Design-Leinwand
    „WeintCodex Übersicht“), innen höchstens `HM.MAX_W` (1.040), mittig.
    Abweichungen, weil das Spiel es nicht hergibt: Laufweite über
    Haar-Leerzeichen (`HM.Tracked`, U+200A in IBM Plex Sans), Newsreader
    statt IBM Plex Serif, Knöpfe aus dem Baukasten, Symbole als eigene
    Texturen. Runde Ecken mit Rahmen über `HM.Box` (Maske + Bogen aus
    `media/ui/round{8,12,14}_{mask,ring}.tga`).
  * **Als Nächstes**: Feld der Stufe (ohne Stufe „–“) mit Klasse,
    daneben der wichtigste Schritt (Art, Satz, Einzelheit, Knopf;
    `HM.Headline`: ohne Schritt „Nichts offen – weiter leveln“, ohne Stufe
    „Willkommen zurück“). Darunter die Erfahrung (`UIXPBar.Experience`):
    Zeile, Leiste mit schraffiertem Teil für abgabebereite Quests
    (`UIXPBar.QuestXP`, „nach Abgabe …“), Legende – ohne Antwort kein Block.
    **Seit 6.11.0.3** beim Lehrer und bei den Waffen eine Namenszeile unter
    der Einzelheit (`HM.LayoutChips`): Symbol, Name, Rang der jetzt
    lernbaren (`step.spells`, Namen erst beim Zeichnen über
    `HM.SpellLabel`), was nicht passt als „+N weitere“, Tooltip des Spiels
    je Name. Dann rückt die Erfahrung um `HM.LIST_H` tiefer (`HM.PlaceXP`).
  * **Schritte**: höchstens drei (`HM.MAX_STEPS`), nach
    Dringlichkeit (`HM.Steps`): Zauber beim Lehrer (mit Gold gegen
    Kosten – ohne Gold „unbekannt“, nie „reicht“), abgabebereite Quests
    (Knopf „Auf der Karte zeigen“ über `QuestMap._OpenMap`, nur
    `C_Map.OpenWorldMap`, nie im Kampf), zerbrochene Gegenstände
    (Haltbarkeit 0), ein Dungeon mit Quests im Log
    (`DungeonPages.QuestState` – nur beantwortete Quests zählen),
    Waffenfertigkeiten (`optional`: Fehlbetrag in Bernstein), ein Dungeon
    für die Stufe (nur ohne den mit Quests). Der erste steht oben, die
    übrigen unter **Außerdem** als Karten: Symbol (`HM.ICONS`), Satz,
    kurze Zeile (`sub`), Kosten und Fehlbetrag in Münzen (`HM.Coins`; auf
    Forever gemessen in Worten, „70s“) rechtsbündig in einer Spalte so
    breit wie der längere (`HM.FitMoney`, seit 6.11.0.4 – vorher lief die
    Zeile unter dem Fehlbetrag durch),
    Knopf zum Ziel (`HM.Go`). Ohne weiteren Schritt kein Abschnitt.
  * **Dein Weg**: die nächsten acht Stufen einzeln (`HM.Levels`, aus
    `HM.Path`): Kreis = du, Quadrat = neue Zauber beim Lehrer (ohne
    Talente und Tierausbildung), Raute = Dungeon ab seiner Mindeststufe
    (Namen in Blau), kleiner Punkt = nichts. Die Linie ist vom Kreis aus
    so weit gefärbt, wie die Erfahrung zur nächsten Stufe reicht. Seit
    6.11.0.3 zeigt eine Spalte mit Zaubern oder Dungeon beim Drüberfahren
    die Namen (`HM.ColumnLines`). Unter einer Stufe stehen zwei Zeilen als
    zwei Texte (`HM.ColumnText`, seit 6.13.4.0): erster Dungeon, dann der
    zweite, bei mehr „+N weitere“, sonst die Zauber.
    **Schritt „Beruf“** (seit 6.14.0.0, `HM.Professions`): Rezepte beim
    Berufslehrer, die du jetzt lernen kannst – nur, wenn das Gelernte aus
    deinem Berufsfenster bekannt ist (sonst wäre „lernbar“ geraten);
    Knopf „Zu den Berufen“ schlägt den Beruf auf. Vorher standen zwei
    Dungeons mit Zeilenumbruch in einem einzeiligen Text – das Spiel
    zeigte „Wailing Caverns…“ und verschluckte The Deadmines.
    Die Stufen der klassischen Dungeons sind die von Classic
    (`data/dungeons_classic.lua`); Forever hat sie nicht veröffentlicht,
    und die Gruppensuche des Clients nennt nur eine Stufe je Dungeon
    (`docs/systems/dungeons.md`, erster Abgleich). Was sich nicht in den
    acht Stufen öffnet (The Stockade ab 24 bei Stufe 13), steht noch nicht im Weg.
    **Fraktion** (seit 6.13.5.0): Weg und „passt zu deiner Stufe“ lassen
    Dungeons der anderen Fraktion weg (`D.ForFaction`, Feld `faction`). Es
    steht nur an drei Dungeons: Hall of Thanes (in den Daten als
    Allianzseite beschrieben), Ragefire Chasm (Orgrimmar) und The Stockade
    (Sturmwind) – Eingang in einer Hauptstadt bzw. ausdrücklich einer Seite
    zugeschrieben. Ohne bekannte Fraktion des Spielers bleibt alles.
    Quests im Questlog zählen unabhängig davon; das Dungeonkompendium
    zeigt weiter alle Dungeons.
  * **Nicht mehr da** (Beta-Test mit Stufe 3, 6.10.4.9): Datum,
    Erfahrungsleiste (zeigt das Spiel), drei gleich schwere Spalten,
    Gegenstandsstufe, Companion-Zeile, die Zahl an „Schlachtzüge“. **Leere
    Ausrüstungsplätze sind kein Schritt und kein roter Punkt mehr** – „11
    Dinge sind noch offen“ hieß bei Stufe 3: Kopf, Hals, Umhang … leer,
    wie bei jedem.
  * Getrennt in `HM.Context()` (Client und Bestände), `HM.Steps`/`HM.Path`
    (rein, im Prüflauf ohne Zeichnen geprüft) und `HM.Fill`. Die Seite
    wird **einmal gebaut** und danach nur gefüllt (die alte legte bei
    jedem Öffnen einen neuen Rahmen an). Neu gefüllt bei offener Seite
    nach Stufenaufstieg, Zauber, Questlog, Gold, Haltbarkeit – gebündelt
    (0,5 s). `HM.PageHeight()` (alle drei Schritte mit Namenszeile, 704) gegen das kleinste
    Fenster im Prüflauf.
* Die Module zeichnen ausschliesslich in `WeintCodex.ContentPanel` und
  rechnen gegen dessen Grösse. Ob rechts ein Detailbereich steht oder
  links eine Unternavigation, verändert nur die Grösse dieser Fläche —
  die Module merken davon nichts.

### Bilder

`WeintCodex.Artwork(frame, art, opts)` ist der **einzige** Baustein,
der ein Bild zeichnet, und es soll kein zweiter daneben entstehen. Er
liefert Bild **und** Schleier — beides gehört zusammen, weil ein Bild
ohne Schleier den Text darauf unlesbar macht.

* `art = nil` heisst: es gibt keines. Die Funktion zeichnet nichts und
  gibt `nil` zurück. Das ist der Rückfall, auf den sich jede Seite
  verlässt — eine Fläche ohne Bild sieht aus wie vorher, ohne
  Fallunterscheidung beim Aufrufer.
* `WeintCodex.CoverCoords` rechnet den Ausschnitt, der den Kasten
  füllt, **ohne zu verzerren**: die kürzere Seite wird beschnitten, um
  `focusX`/`focusY` herum. Gerechnet wird mit der Breite, die die
  Seite kennt, und zusätzlich bei `OnSizeChanged` mit der wirklichen.
* Die Pfade stehen **ausschliesslich** in `data/artwork.lua`, und
  `data_test.lua` prüft jede Zeile gegen `media/`. Ein Pfad ohne Datei
  zeichnet im Spiel ein grünes Rechteck, und das sieht aus wie ein
  Bild.
* Die Schleiertöne (`artNone`, `artTop`, `artLeft`, `artDeep`,
  `artFoot`, `artFade`) stehen wie jeder Farbwert in `core/ui.lua` und
  sind **schwarz** — der Akzent trägt Bedeutung, ein Schleier trägt
  keine.

Wer sie in Betrieb sehen will: `docs/systems/dungeons.md`, Abschnitt
*Bilder: kein Spielmaterial, eigenes schon*.

### Der Detailbereich

`WeintCodex.Navigation.SetInspector(blocks)` nimmt eine Liste von
Blöcken und zeichnet sie rechts. Er erscheint nur, wenn es etwas zu
zeigen gibt.

| `type` | wofür |
|---|---|
| `header` | Zwischenüberschrift |
| `rows` | Beschriftung ↔ Wert, das Arbeitspferd |
| `card` | ein Kasten mit Fliesstext (`lines`) |
| `text` | eine Zeile Fliesstext |
| `list` / `checklist` | Karten bzw. Hakenzeilen (`items`) |
| `itemlist` | Gegenstandszeilen mit Tooltip |
| `input` | Eingabefeld (ein- oder mehrzeilig) |
| `notes` | Notizfeld mit eigenem Bildlauf |
| `button` | Schaltfläche (`label`, `onClick`) |
| `divider` / `spacer` | Trenner |

**Der Detailbereich trägt Tatsachen und Begründungen, keine
Bedienung.** Was man umstellen kann, steht dort, wo man es sieht — die
einzige Ausnahme sind Knöpfe, die woanders hinführen.

**Nicht jede Seite hat ihn immer.** Die Dungeonseite entscheidet das
**je Zeichnung**, nicht ein für alle Mal: sie zeichnet sich zuerst mit
Bereich, misst sich gegen ihr eigenes Budget und fällt in die volle
Breite zurück, wenn die Seite dann nicht passt, wenn das Bossraster auf
eine Spalte zusammenfiele oder wenn der Bereich nichts zu zeigen hätte.
Seine Auskünfte trägt in dem Fall die Kontextkarte im Seitenkörper, es
geht also keine verloren (siehe `docs/systems/dungeons.md`, Abschnitt
*Der Detailbereich rechts, wo er passt*).

### Die Unternavigation

`BuildSidebar(titel, items)` entscheidet die Form selbst: bis sieben
reine Beschriftungen wird es eine Reiterleiste über dem Inhalt, alles
darüber (oder sobald ein Eintrag mehr trägt als eine Beschriftung) eine
Listenspalte links.

**Die Reiter im Einstellungsfenster** (`ui/options.lua`, je Modul eine
Leiste über den Seiten) haben keine Grenze von sieben – der Komfort trägt
acht Seiten. Seit 6.19.0.1 bekommen sie `maxWidth = CONTENT_W`: reicht
eine Zeile nicht, bricht `CreateSegmentedControl` in weitere Zeilen um, und
der Inhalt rückt um die ganze Höhe der Leiste. Gerechnet wird mit
mindestens `WeintCodex.SEG_CHAR_W` = 7 px je Zeichen (die Attrappe misst 6,
das Spiel mehr), damit Prüflauf und Spiel dieselbe Leiste bauen.
`load_test.lua` hält jede Leiste gegen `CONTENT_W` – vorher prüfte nichts
die Breite, und der achte Reiter stand im Spiel über dem Rand.

**Die Listenspalte kann zweistufig sein.** Ein Eintrag mit `indent = true`
sitzt eingerückt unter dem vorangehenden und gehört zu ihm — so stehen
die Bosse eines Schlachtzugs unter ihrem Schlachtzug. Der Grund ist
nicht Platz, sondern Orientierung: *wo bin ich* ist auf zwei Ebenen zu
beantworten (in welcher Instanz, an welchem Boss), und beide Antworten
stehen damit gleichzeitig und dauerhaft da statt nacheinander in einer
Brotkrume. Die Dungeonseite beantwortet die zweite Ebene auf der Seite
selbst (die ausgewählte Karte im Bossraster) und führt in der Spalte
nur Dungeons — eine Liste, die man auf der Seite sieht, steht nicht
noch einmal links.

| Feld | Wirkung |
|---|---|
| `label` | Beschriftung (Pflicht) |
| `status` | zweite Zeile — **Text oder** `{ text = , color = }`; versal, **nicht gesperrt**, auf die Spaltenbreite beschnitten, kein Umbruch |
| `indent` | zweite Ebene: kleiner, eingerückt, mit Führungslinie |
| `dot` | Statuspunkt links (nur mit `indent`) |
| `mark` / `markColor` | Kennzeichen rechts, mono und gesperrt — **es kostet die Beschriftung Breite** |
| `portrait` | Bild links |
| `accentColor` | dauerhafter Streifen am linken Rand |
| `isGroup` | nicht anklickbare Zwischenüberschrift |

`status` nahm bis 5.1.0.0 ausschliesslich die Tabellenform. Die
Schlachtzugseite übergab seit jeher einen nackten String (`"10er"`) —
Lua indiziert einen String ohne Fehler, `("10er").text` ist `nil`, die
Zeile wurde also 44 px hoch gebaut und blieb **leer**. Kein Fehler,
keine Meldung, nur eine Auskunft, die nie ankam. Beide Formen sind
jetzt erlaubt.

**Die zweite Zeile ist seit 5.2.0.4 nicht mehr gesperrt**, und das ist
eine Unterscheidung, keine Kosmetik: gesperrte Versalien sind in
dieser Oberfläche die Form einer **Rubrik** (Eyebrow,
Abschnittstitel, Gruppenkopf). Was in der zweiten Zeile steht, ist
keine Rubrik, sondern ein **Wert** — ein Stufenbereich, eine
Gruppengrösse. „S T U F E   1 3   –   1 8" liest sich als Muster und
ist doppelt so breit wie nötig; eine lange zweite Zeile lief gesperrt
über die 176 px der Zeile hinaus und rechts aus der Spalte heraus,
sichtbar abgeschnitten, ohne dass etwas fehlschlug. Es ist derselbe
Fehler, den 5.2.0.2 am **Gruppenkopf** behoben hat — er stand nur an
zwei Stellen. Die Zeile hat jetzt eine gesetzte Breite und
`SetWordWrap(false)` und hellt beim aktiven Eintrag mit auf; einen
**eigenen** Farbton (Warnung, Erfolg) behält sie dabei, weil der eine
Bedeutung trägt und keine Auswahl.

`mark` ist aus demselben Grund mit Vorsicht zu setzen: das Kennzeichen
steht rechts, und die Beschriftung endet davor. Ein gesperrtes
`FOREVER` nahm rund **70 der 176 px** — die Dungeonspalte schnitt
damit jeden Namen ab, der länger war als „Hall of Thanes". Wo die
Auskunft in die zweite Zeile passt, gehört sie dorthin.

**Gruppenköpfe bekommen oben mehr Luft als unten**
(`SUBNAV_GROUP_TOP` 12, `SUBNAV_GROUP_BOT` 2): ein Zwischentitel
gehört zu dem, was unter ihm steht. `MeasureSidebar` rechnet mit
denselben Konstanten — stünden die Zahlen an zwei Stellen, liefe eine
davon irgendwann nach, und das Ergebnis wäre eine Spalte, die still
überläuft.

### Nichts muss scrollen

Zwei Spalten können über den Fensterrand hinauslaufen, und beide tun es
lautlos: ein Navigationseintrag unter der Kontozeile und ein
Bosseintrag unter dem Fensterrand sehen nicht aus wie ein Fehler,
sondern wie eine Funktion, die es nicht gibt.

Die Rechnung dafür stand bis 5.1.0.0 als Kommentar („wer hier etwas
ergänzt, rechnet nach"). Ein Kommentar prüft nichts. Jetzt rechnen vier
Funktionen sie nach, und `.github/tests/load_test.lua` hält sie
gegeneinander:

| Funktion | Antwortet |
|---|---|
| `Navigation.NavColumnHeight()` | was die Navigationsspalte belegt |
| `Navigation.NavColumnBudget()` | was ihr beim kleinsten Fenster zusteht |
| `Navigation.SubNavHeight()` | was die zuletzt gebaute Listenspalte belegt |
| `Navigation.SubNavBudget()` | was ihr zusteht |
| `Navigation.MeasureSidebar(items)` | wie hoch eine Liste **würde**, ohne sie zu bauen |

Stand heute: Navigationsspalte 670 von 684 px (15 Einträge; seit
„Beute“ voll, in 1.0.10.0 auf Wunsch des Besitzers „Endgame“ dazu – dafür
rücken die Einträge zusammen, `NAV_ITEM_H` 33, `NAV_ITEM_GAP` 1; der
Prüflauf lässt keinen 16. zu), Unternavigation im
schlimmsten Fall (Dungeons, grösster Stufenabschnitt) 642 von 716 px. Der
Prüflauf verlangt zusätzlich **Luft für einen weiteren Eintrag** — ohne
das fällt erst der Eintrag auf, der schon nicht mehr passt, und dann
ist die Frage nicht mehr „passt er?", sondern „was werfen wir raus?".

**Endgame erst auf der Höchststufe (1.1.5.0).** Auf Wunsch des Besitzers
(ein Spieler auf Stufe 55 las den Fahrplan und hielt die Untere
Schwarzfelsspitze für seinen nächsten Schritt) ist „Endgame“ unter der
Höchststufe gesperrt: `Navigation.LEVEL_GATE`, `LevelOpen` (Stufe aus
`UnitLevel`, beim Aufstieg aus `PLAYER_LEVEL_UP`; Höchststufe aus
`Fireworks.MaxLevel`, sonst 60; Stufe unbekannt = offen), der Eintrag
bleibt sichtbar, gedimmt wie eine Zugriffssperre und mit Schloss am
rechten Rand (`_levelLocked`, `_lock`, Bild aus `make_nav_lock.py`,
Tooltip `LevelReason`), `SwitchTo` zeigt statt der Seite die Sperrkarte
(`ShowLevelLock`, ohne Zugriffsprofil). Getrennt von den Zugriffsprofilen:
`Access.Apply` hebt sie nicht auf. Die Spalte behält damit ihre Höhe.

Der Inhalt selbst hat dieselbe Regel, und die Dungeonseite rechnet sie
nach (`DungeonPages.PageHeight()` gegen `PageBudget()`): Texthöhen
werden mit `WeintCodex.Paragraph` aus Zeichen je Zeile **geschätzt**,
nicht gemessen, damit Spiel und Prüflauf dieselbe Seite bauen. Was aus
dem Bestand des Bots wächst, landet in der Detailkarte — der einen
Fläche der Seite, die rollen darf.

### Die Suche (Titelleiste, Strg+K)

`core/search.lua` findet Seiten (jeder Eintrag der Spalte und jeder Reiter,
auch „Raidplanung", „Import", „Klassenquests"), Schlachtzüge, Dungeons,
Bosse, Lehrerzauber der eigenen Klasse (Name vom Client, mit Rang und
Stufe), Klassenquests, Berufe und ihre Rezepte, Bücher, Materialien (nur
mit Freigabe), Twinks und die Gegenstände in den Taschen aller
einbezogenen Charaktere (`IV.Included`: Realm, Fraktion, ausgeschlossen).
Der feste Teil wird beim ersten Suchen gebaut und gemerkt (unfertig,
solange der Client Namen nachlädt: höchstens alle 2 s neu), der
wechselnde Teil (Materialien, Twinks, Taschen) je Eingabe. Verglichen wird
ohne Groß/Klein und ohne Umlaute (`Search.Fold`); höchstens 8 Treffer,
je Art 4 (Seiten ausgenommen). Ein Treffer landet auf dem Treffer: Beruf
und Rezept vorgewählt (`PRO.Select`, `PRO.selRecipe`), Taschen beim
Charakter (`Bags.sel`). Die Art steht links, Beruf bzw. Charakter hinter
dem Namen („· Beruf: Schneiderei", „· Taschen: Name").

## Der Seitenkopf

`WeintCodex.PageHead(parent, opts)` ist der **einzige** Ort, an dem ein
Seitenkopf entsteht. Vorher baute ihn jede Seite selbst, und im selben
Stand standen drei Titelformen nebeneinander.

**`parent` muss nicht der Inhaltsbereich sein.** Der Kopf hängt sich mit
`x`/`y` in das, was man ihm gibt — die Dungeonseite legt ihn seit
5.2.0.6 in eine Kopfkarte (`CreateSurface`) und bekommt damit denselben
Titel auf einer eigenen Fläche, ohne eine zweite Kopfform zu bauen.

```lua
local head = WeintCodex.PageHead(f, {
    eyebrow = "Schlachtzug",
    title   = raid.name,
    sub     = "Bosse noch nicht bekannt",
    height  = 92,
    stats   = { { key = "size", label = "Gruppe", value = raid.size } },
})
```

Die Bausteine hängen **aneinander** (Titel unter dem Eyebrow,
Unterzeile unter dem Titel) statt an gerechneten Y-Werten — eine
Ankerkette braucht keine geschätzten Schriftmetriken.

## Farben ansprechen

```lua
local C = WeintCodex.Colors
tex:SetColorTexture(unpack(C.accent))
WeintCodex.ColorText("textMuted", "Text")     -- für Chat und FontStrings
```

Ein Name, den es nicht gibt, färbt still auf Normaltext zurück.
`ColorText` gibt den Text dann **ungefärbt** zurück — genau die Sorte
Fehler, die man erst im Spiel sieht. Deshalb bleiben in `core/ui.lua`
auch alte Namen bestehen und zeigen auf die neuen Werte, statt entfernt
zu werden.
