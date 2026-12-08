# Umsetzungsbericht – neues Design (Dezember 2026)

Stand: 8. Dezember 2026 · Fassung 1.0.20.0 (Rest Etappe 5), davor 1.0.19.0 (Etappe 6) und 1.0.18.0 · Zweig `claude/busy-goodall-m93qhz`

**Kurz:** Alle sechs Etappen sind umgesetzt und laufen gegen den Prüflauf grün.
Bei Etappe 5 habe ich nur die Seiten umgebaut, die dem Muster noch nicht
entsprachen; welche das sind und warum die übrigen bleiben, steht im Abschnitt
zu Etappe 5.
Etappe 6 folgt der Entscheidung des Besitzers: das Oberflächenfenster
(`ui/options.lua`, `/wcui`) ist das gemeinsame Fenster.

Jede Etappe ist einzeln committet. Nach jeder Etappe liefen `luac5.1 -p`,
`load_test.lua` und `data_test.lua` grün. Grün heißt „lädt und hält die
Prüfungen ein“, nicht „im Spiel gesehen“. Deshalb steht am Ende die Testliste.

---

## Je Etappe

### Etappe 1 – Leiste neu gruppiert · Commit `2fdf32c`
- Gruppen **Heute** (Übersicht, Charakter, Inventar), **Fortschritt** (Lehrer,
  Berufe, Entdecken, Endgame), **Instanzen** (Dungeons, Schlachtzüge, Beute),
  **Gruppe & Gilde** (Gruppencheck, Raidplanung, Gildenbank).
- **Unten angeheftet:** Companion und Einstellungen (`pinned = true` in
  `core/navigation.lua`). Der Companion-Eintrag ist zweizeilig und zeigt den
  Lieferstand („LIEFERUNG x.y“ / „KEINE LIEFERUNG“). Kompakt steht der Stand im Tooltip.
- Alte Namen nachgezogen: Suche (alte Namen bleiben zusätzlich als Treffer),
  Hilfe (`data/help.lua`), Tour (`core/onboarding.lua`), README, Codex-Verweise
  an Spielfenstern (`ui/codexlinks.lua`: „Codex: Inventar“), Seitenköpfe (Eyebrow
  „Fortschritt“/„Instanzen“/„Heute“) und Pfade.

### Etappe 2 – Suche oben, Taste /, Pfad · Commit `6c7cf5d`
- Suchfeld „Suchen oder springen …“ oben in der Leiste. Kompakt steht es weiter
  in der Titelzeile, weil es in die 56 px breite Symbolleiste nicht passt.
- **/** fokussiert das Feld, solange das Codex-Fenster offen ist, kein anderes
  Feld den Fokus hat und kein Kampf läuft. Das getippte „/“ landet nicht im Feld.
  Strg+K bleibt. **Enter** springt zum ersten Treffer (wie bisher).
- **Pfad** steht über dem Inhalt (in der Titelzeile, bündig mit dem Inhaltsbereich).
  Sein erster Teil ist klickbar und führt zum Anfang des Bereichs.
- Zähler und Punkte bleiben in der eingeklappten Leiste sichtbar: Punkt oben
  rechts, Zahl unten rechts am Symbol.
- Die Leiste war schon vorher auf jeder Seite sichtbar. Der aktive Eintrag bleibt
  auch auf Unterseiten markiert (SUBTABS markieren ihren Host).

### Etappe 3 – Übersicht in zwei Fassungen · Commit `6cc9cf3`
- **Unter 60:** unverändert „Als Nächstes · Außerdem · Dein Weg“. Der XP-Balken
  zeigt den Anteil „nach Abgabe“ (schraffiert), wie bisher.
- **Ab 60 (`Fireworks.MaxLevel`):**
  - Als Nächstes: bis zu drei Zeilen aus dem Fahrplan-Block „Jetzt“ (`EG.Plan`).
  - Fortschritt: Tier 0, Tier 0.5, bis zu zwei Rufe. Ist ein Stand unbekannt,
    steht „?“ ohne Balken.
  - Diese Woche: Raidtage aus Mittwoch/Donnerstag, nur mit Freigabe `raids.view`
    und nur mit Datum, mit deiner Anmeldung. Dazu gespeicherte IDs
    (`EncounterTracking.SavedLockouts`).
  - Was fehlt, wird ausgeblendet.
- Umgeschaltet wird automatisch, auch beim Aufstieg auf 60. Die Kommentare in
  `home.lua` sind angepasst.

### Etappe 4 – Dungeonkompendium · Commit `5be43c5`
- Reiter **Bosse · Quests (erledigt / alle) · Beute · Karte**:
  - **Quests** erscheint nur, wenn es Quests gibt. Der Zähler „x / n“ steht nur
    da, wenn der Client jeden Stand beantwortet, sonst nur „n“.
  - **Bosse:** Bossraster, Bossdetail (Tipp, Fähigkeiten, Schalter „Fenster beim
    Anvisieren“, Beute, Rollen) bzw. Besonderheiten und Aufstellung.
  - **Quests:** alle Quests mit den sechs Zuständen, „Quest teilen“, Ketten und Geber.
  - **Beute:** Beute aller Bosse mit Chance, dazu „Weitere Beute“.
  - **Karte:** „Dungeonkarte öffnen“, Eingänge und Schlüssel.
- Herkunft und Sonderzustände („Kämpfe“, „Quellen widersprechen sich“, Vorsatz
  der Quelle samt Tooltip „Woher das stammt“) stehen rechts in der Reiterleiste
  statt in einer eigenen Zeile. Die Sonderzustände im Kopf bleiben unverändert.
- Knöpfe **Gruppe prüfen** (öffnet den Gruppencheck und startet die Prüfung)
  und **Eingang auf Karte**. Der zweite erscheint nur, wenn ein Eingang bekannt ist.
- **Wunschliste:** Rechtsklick auf jede Beutezeile. Ein ★ zeigt den Stand; es ist
  derselbe Wert wie auf der Seite Beute.

### Etappe 5 – teilweise · Commit siehe `git log` („Design 5/6 (Teil)“)
- **Dungeonliste** gruppiert nach Passt jetzt · Bald (bis 5 Stufen) · Später ·
  Hinter dir (`DP.FitGroups`). Ohne Stufe, oder wenn eine Gruppe aufgeklappt die
  Spalte sprengen würde, bleiben die festen Stufenabschnitte.
- **Berufe:**
  - Je Reagenz ein Knopf „vorhanden / benötigt Name im Inventar“. „Vorhanden“
    steht nur da, wenn der Bestand geladen ist, nie als geratene 0.
  - Klick öffnet das Inventar mit vorbelegter Suche (`Bags.SearchFor`).
  - Knopf **Aufträge (n)** im Reiter Gilde.
- Querverweise Kompendium → Gruppencheck und → Wunschliste: erledigt (Etappe 4).

### Etappe 5 – Rest · Fassung 1.0.20.0
Erst geprüft, welche der zwölf Seiten das Muster „Reiter oben, Liste links,
Detail rechts“ schon haben. Die meisten haben es seit Langem, weil
`Navigation.BuildSidebar` je nach Inhalt eine Reiterleiste oder eine Liste
baut und der Detailbereich rechts für alle derselbe ist.

| Seite | Stand vorher | Jetzt |
|---|---|---|
| Lehrer | Reiter oben (Zauber, Klassenquests, Wildtierkunde nur Jäger, Portale nur Magier), Gruppen im Inhalt, Rechnung rechts | unverändert, passt |
| Companion | Reiter Synchronisierung / Import | unverändert, passt |
| Inventar | Charaktere links, Suche und Filter Taschen · Bank · Angelegt oben, Detail mit Schaltern rechts, Questgegenstände als Listeneintrag | unverändert, passt |
| Charakter, Entdecken, Endgame, Gruppencheck, Gildenbank, Schlachtzüge | Liste links, Detail rechts; keine zweite Ebene, die Reiter bräuchte | unverändert, passt |
| **Berufe** | Berufe als Liste links (Deine / Weitere) | **Reiter oben** je eigenem Beruf mit Fertigkeit, letzter Reiter „Weitere Berufe …“ mit der Liste der übrigen links (`PRO.Tabs`). Werkzeugleiste (Rezepte · Gilde · Planer · …) bleibt die zweite Reihe in der Seite |
| **Beute** | Rubriken als Liste links, Bereiche als zweite Liste in der Seite | **Rubriken als Reiter oben**, Bereiche links, Beute rechts; Zahl der Wünsche im Reiter |
| **Raidplanung** | Anmeldung und Kalender als Gruppen einer Liste | **Reiter Anmeldung | Kalender**, Tage bzw. Ansichten links; Freigabe je Reiter wie bisher |

- **Neu in der Navigation:** `BuildSidebar(title, items, { tabs = … })` legt
  Reiter über Liste und Inhalt. Die Liste ist dann immer eine Spalte, nie eine
  zweite Leiste, weil eine zweite Leiste noch einmal 54 px Höhe kostet.
  - Im kompakten Codex gibt es keine Leiste über dem Inhalt. Die Reiter stehen
    dort am Ende des Menüs, der gewählte trägt „gewählt“.
  - Die Nummern der Einträge für `ActivateIndex` bleiben gleich.
- **Prüflauf:**
  - „Raidplanung“ prüft jetzt Reiter je Freigabe und die Tage links.
  - Neu ist der Abschnitt „Etappe 5“: Berufe-Reiter mit Weitere Berufe, Beute-
    Rubriken oben, Reiter im kompakten Menü.
- **Bewusst nicht gemacht:**
  - Lehrer: die neun Gruppen als Filterleiste. Sie stehen als Abschnitte im
    Inhalt, alle sichtbar; eine Filterleiste würde Gruppen verstecken, ohne
    Platz zu sparen.
  - Schlachtzüge: Boss-Detail rechts wie im Kompendium. Der Rollenbereich
    braucht die Breite der Mitte, und ohne Rollenhinweise aus dem Bot ist er
    für Forever ohnehin leer. Das baue ich erst um, wenn es Inhalte gibt, an
    denen man es prüfen kann.

### Etappe 6 – Ein Einstellungsfenster · Commit „Design 6/6“
- **Fenster:** `ui/options.lua` für Codex und Oberfläche. `/wc einstellungen`,
  `/wcui` und der Eintrag „Einstellungen“ im Codex öffnen es. Alle
  `/wcui`-Unterbefehle landen über `O.Locate` in ihrer Rubrik.
- **Rubriken (C2):** Schnellstart + Codex-Fenster, Aussehen, Rahmen & Plaketten,
  Aktionsleisten, Karte & Quests, Kampf & Ruhe, Taschen & Handel, Chat & Soziales,
  Klasse & Gruppe, Profile, Companion & Zugriff, Diagnose (`O.CATEGORIES`).
  Die gewählte Rubrik klappt ihre Einträge eingerückt auf.
  - Die Zuordnung je Modul oder je Seite steht in `O.PLACE`. Sie ist reine
    Anzeige: Module, Seiten, Schlüssel und `store` sind unverändert.
  - Module, deren Seiten in mehrere Rubriken gehören (Allgemein, Komfort),
    erscheinen als Teil-Einträge (`O.Views`, Titel `O.VIEW_TITLES`).
- **Komfort › Anzeigen** ist Zeile für Zeile verteilt:
  - Hinweise (Kampfhinweis, FPS/Latenz, schwebende Zahlen, Haltbarkeit) →
    Kampf & Ruhe
  - Würfe → Klasse & Gruppe
  - Lehrer-Neues und Neuer Rang → Aktionsleisten (Seite „Stufenaufstieg“)
  - Koordinaten → Karte & Quests (Seite Karte, Feineinstellungen)
  - Codex-Verweise → Codex-Fenster
  - Fehler zum Kopieren → Diagnose
- **Codex-Einstellungen:** Fenster & Ansicht, Zugriff & Daten und Diagnose
  zeichnen als Seiten im Fenster (`Settings.RenderInto`). Die Suche liest sie
  über `Settings.Record`. Die Ansicht „Oberfläche“ entfällt; Hauptschalter und
  Stufen stehen im Schnellstart.
- **Schnellstart:**
  - Stufen Nur der Codex / Ausgewogen / Alles. Sie schalten nur ganze Module
    (siehe Abweichungen). Ohne `OPT_IN` steht stattdessen der heutige Hinweis.
  - „Von dir oft geändert“ (bis 1.0.27.0 „Am häufigsten geändert“), höchstens 6 Einträge (Zähler `SavedData.optChanges`).
  - Knopf für den Assistenten und „Was ist aus?“.
- **Suche:** Bezeichnung und Erläuterung aller Einstellungen, auch der
  Feineinstellungen und der Codex-Einstellungen. Ein Treffer rollt zur Zeile
  (`O.ScrollToLabel`).
- **Neu laden:** Einstellungen mit `reload` tragen die Marke „NEU LADEN“, der
  Satz „Wirkt/Gilt nach dem Neuladen.“ fällt dort weg. Fußleiste: „X Änderungen
  werden nach dem Neuladen aktiv · Später · Jetzt neu laden“ (`K.ReloadCount`,
  `K.ReloadLater`; neu geladen wird nur über `K.ReloadButton`/`AttachReload`).
- **Schalter von Seiten** (Boss-Fenster beim Anvisieren, Einstimmungen) stehen
  zusätzlich unter Codex-Fenster › Verweise & Seiten; die Inventar-Schalter seit
  1.0.21.0 nach C2 unter Taschen & Handel (Seite „Inventar“). Es sind dieselben gespeicherten Werte.
- **Geblieben:** Feineinstellungen (`B:Advanced()`), Abhängigkeiten, Vorschau,
  Modulstatus (Punkt je Eintrag), Gestaltungsmodus, Standard, Größe und
  Skalierung des Fensters.
- **Prüflauf:** neuer Abschnitt „Etappe 6“:
  - Zwölf Rubriken, jede Seite steht in genau einer Rubrik.
  - Befehle, Suche springt zur Zeile, Neuladetext, häufige Änderungen.
  - Die Seitenleiste wird mit der größten offenen Rubrik gerechnet (608 von
    680 px).

---

## Was umgezogen ist

| Was | Vorher | Jetzt |
|---|---|---|
| Kontozeile (Name, Companion-Fassung) | Fuß der Leiste | Zweite Zeile im angehefteten Eintrag Companion; der Name steht auf der Übersicht |
| Suchfeld | Mitte der Titelzeile | Oben in der Leiste (kompakt: Titelzeile links) |
| Pfad | Titelzeile neben dem Schriftzug | Titelzeile über dem Inhalt, klickbar |
| Quests eines Dungeons | Unter der Aufstellung | Reiter „Quests“ |
| Weitere Beute | Unter den Quests | Reiter „Beute“ |
| Eingänge, Schlüssel | Unter der Aufstellung | Reiter „Karte“ |
| Herkunft der Bossliste | Rubrikzeile „Bosse“ | Rechts in der Reiterleiste (Tooltip unverändert) |
| Codex-Einstellungen | Codex-Seite „Einstellungen“ (vier Ansichten) | Einstellungsfenster: Codex-Fenster, Companion & Zugriff, Diagnose |
| Codex-Seite „Oberfläche“ | Einstellungen › Oberfläche | entfällt; Inhalt im Schnellstart bzw. am Kopf jedes Moduls |
| Komfort-Themen (Alltag, Kampf & Gruppe, …) | Seitenleiste des Fensters | Teil-Einträge in den zwölf Rubriken |
| Komfort › Anzeigen | eine Seite | sechs Ziele, siehe Etappe 6 |

## Was jetzt anders heißt
- Taschen → **Inventar** (ID `taschen`)
- Materialien → **Gildenbank** (ID `materialien`)
- Gruppen: Leveln / Gruppe / Gilde / System → **Heute / Fortschritt / Instanzen /
  Gruppe & Gilde**, dazu unten angeheftet

### Nachtrag 1.0.21.0 – Zuordnung genau nach C2
- Taschen & Handel: „Bequem“, Inventar-Schalter. Kampf & Ruhe: Erinnerungen.
  Klasse & Gruppe: Abklingzeitmanager, Gruppenwerkzeuge, Seelensplitter (Seite
  „Helfer“). Chat & Soziales: Farben je NPC.
- Dafür werden Plaketten, Gruppenrahmen und Erinnerungen wie Komfort in
  Ansichten geteilt (`O.PLACE` je Seite); Schlüssel, `store` und Befehle bleiben.
- Behoben: Die Seelensplitter-Einstellungen hingen an einer Seite, die beim
  Laden noch nicht existierte; sie hängen sich jetzt beim Login an.
- Reiterleiste der Plaketten: brach in zwei Zeilen um (vorher ungeprüft).
  Seit 1.0.22.0 heißt „Bedrohung & Farben“ „Aggro & Farben“ (gleiche Bedeutung,
  vier Zeichen kürzer). Damit passt sie in eine Zeile – genau, 710 von 710 px
  gerechnet; ein weiterer Buchstabe bricht wieder um, und der Test verlangt
  das wieder ohne Ausnahme.

## Abweichungen vom Entwurf, mit Grund
1. **Bossliste links + Detail rechts (Kompendium):** nicht umgesetzt. Das
   Bossraster mit Detailkarte darunter bleibt.
   - Grund: Die Seite ist gegen das kleinste Fenster gerechnet (716 px; die Prüfung
     „Nichts muss scrollen“ steht jetzt bei 716/716).
   - Eine Liste links neben einem Detail plus Detailbereich rechts lässt in
     1180 px keine lesbare Mitte. Das will ich nicht blind ohne Spiel umbauen.
2. **Rollenumschalter Tank/Heiler/Schaden:** nicht gebaut. Die Rollen stehen wie
   bisher untereinander. Ohne Hinweise steht dort der heutige Satz, dass nichts
   vorliegt. Ein Umschalter ohne Inhalt entsteht damit nicht.
3. **Kopfknöpfe des Kompendiums** sitzen in der Titelzeile statt in der Kopfkarte.
   In der Kopfkarte lägen sie über dem Tatsachenband, dessen Breite gerechnet ist.
4. **Pfad** steht in der Titelzeile über dem Inhalt, nicht als eigene Zeile im
   Inhalt. Eine zusätzliche Zeile hätte jede Seite um ihre Höhe gekürzt
   (Höhenbudget).
5. **Leiste klappt nicht von selbst ein:** Das große Fenster ist mindestens
   1180 px breit, dort passt die Leiste immer. Eingeklappt (Symbole, Name im
   Tooltip) ist sie im kompakten Codex, wie bisher.
6. **Schlachtzüge** haben das Reitermuster noch nicht bekommen (Baum Schlachtzug
   → Bosse unverändert).
7. **Stufen im Schnellstart:** Der Entwurf sagt nicht, was „Ausgewogen“ genau
   einschaltet. Ich habe es so gebaut, dass die Stufen nur Modulschalter setzen
   und nichts darin ändern:
   - Nur der Codex: Oberfläche und die vier Komfortmodule aus.
   - Ausgewogen: Oberfläche aus, Komfortmodule an.
   - Alles: Oberfläche und alle Module an.
   Wer etwas anderes will, sagt es; die Definition steht an einer Stelle
   (`O.SetLevel`).
8. **Anzeigen „zeilenweise“:** Die Zeilen stehen als eigene kleine Seiten in der
   Zielrubrik, nicht in fremden Modulseiten. Sonst hätten sich gespeicherte
   Schlüssel und `store` ändern müssen.
   - Einzige Ausnahme: Koordinaten. Sie stehen auf der Seite Karte, die
     ebenfalls beim Komfort speichert, unter den Feineinstellungen, weil die
     Seite sonst über 15 sichtbare Einstellungen käme.
9. **Seitenschalter im Fenster** stehen gesammelt unter Codex-Fenster und nicht
   jeweils in der fachlich nächsten Rubrik. So findet man sie an einer Stelle,
   und die Suche findet sie ohnehin.
10. **`/wcui` ohne Wort** öffnet, wo man zuletzt war (wie bisher). Nur beim
    ersten Öffnen ist das der Schnellstart.

## Bestätigung
Keine Funktion ist entfallen:
- Alle 15 Einträge, alle SUBTABS-Aliasse (`import`, `klassenquests`,
  `wildtierkunde`, `portale`, `kalender`), alle gespeicherten Schlüssel und alle
  `/wc`- und `/wcui`-Befehle sind unverändert. Der Prueflauf „Navigation“ öffnet
  jeden Eintrag und jeden Suchtreffer.
- Bedingtes bleibt bedingt: Gildenbank hinter `materials.view`, Raidtage hinter
  `raids.view`, Rollenhinweise hinter dem Zugriffsprofil.

## Warum hier angehalten
- **Etappe 5** ist inzwischen abgeschlossen (siehe oben, mit den zwei bewusst
  nicht umgebauten Punkten).
- **Etappe 6** ist inzwischen umgesetzt (siehe oben).

## Testliste im Spiel

**Leiste**
- [ ] Vier Gruppen in der richtigen Reihenfolge; Companion und Einstellungen unten.
- [ ] Companion zeigt „LIEFERUNG …“ bzw. „KEINE LIEFERUNG“. Bei wartenden
      Nachrichten erscheint ein Punkt.
- [ ] Lehrer zeigt die Zahl lernbarer Zauber. Charakter zeigt einen roten Punkt,
      wenn etwas zerbrochen ist.
- [ ] Kompakt (Knopf „Kompakt“): Symbole, Name im Tooltip, Zahl und Punkt sichtbar.
- [ ] Gildenbank ohne Freigabe: gesperrt, Grund im Tooltip.

**Suche und Pfad**
- [ ] Codex offen, ins Leere klicken, „/“ drücken: Cursor im Suchfeld, kein „/“ darin.
- [ ] Im Chat-Eingabefeld „/“ tippen: die Codex-Suche bleibt unberührt.
- [ ] „bank“ suchen + Enter → Inventar. „Materialien“ und „Taschen“ finden die
      neuen Seiten.
- [ ] In Berufe eine Unterseite öffnen, auf den ersten Teil des Pfads klicken →
      Anfang von Berufe.
- [ ] Im Kampf: „/“ und Strg+K tun nichts im Codex.

**Übersicht**
- [ ] Unter 60: wie bisher, mit schraffiertem Anteil „nach Abgabe“.
- [ ] Auf 60 (oder mit einem 60er): Als Nächstes aus dem Fahrplan, Fortschritt
      Tier 0 / 0.5 / Ruf, Diese Woche.
- [ ] Ohne Raiddaten: keine Raidzeilen. Ohne gespeicherte ID: keine ID-Zeile.
- [ ] Knöpfe der Karten (z. B. „Zum Dungeon“) führen richtig.

**Dungeons**
- [ ] Liste: Passt jetzt / Bald / Später / Hinter dir passen zu deiner Stufe.
- [ ] Reiter Bosse · Quests · Beute · Karte. Ein Dungeonwechsel springt auf Bosse.
- [ ] Quests: alle Zustände, „Quest teilen“ in der Gruppe, Kartenlinks der Geber.
- [ ] Beute: Rechtsklick → ★ erscheint, unter Beute › Wunschliste steht der
      Gegenstand; erneuter Rechtsklick nimmt ihn heraus.
- [ ] Karte: „Dungeonkarte öffnen“ (klassische Instanzen), Eingänge, Schlüssel.
- [ ] „Gruppe prüfen“ → Gruppencheck. „Eingang auf Karte“ → Weltkarte mit Marke.
- [ ] Dalaran / Blackrock Depths / Scholomance mit Boss: nichts läuft unten aus
      dem Fenster (kleinstes Fenster).
- [ ] Herkunft rechts in der Reiterleiste, Tooltip „Woher das stammt“.

**Berufe**
- [ ] Rezept mit Reagenzien: Knöpfe „x / y Name im Inventar“ → Inventar mit Suche.
- [ ] Reiter Gilde: Knopf „Aufträge (n)“ öffnet das Auftragsfenster.

**Befehle (Stichprobe)**
- [ ] `/wc taschen`, `/wc materialien`, `/wc import`, `/wc kalender`, `/wc kq`,
      `/wc tour`.

**Reiter oben (Etappe 5)**
- [ ] Berufe: je eigenem Beruf ein Reiter mit Fertigkeit; „Weitere Berufe …“
      zeigt links die übrigen. Ein Klick dort öffnet den Beruf, der Reiter
      bleibt auf „Weitere“.
- [ ] Berufe ohne eigenen Beruf (frischer Charakter): nur die Liste.
- [ ] Werkzeuge (Gilde, Planer, …) laufen mit der größeren Breite nicht über.
- [ ] Beute: Rubriken oben, Rechtsklick auf Beute → Zahl im Reiter Wunschliste.
- [ ] Raidplanung: Reiter Anmeldung | Kalender, links Mittwoch/Donnerstag bzw.
      die Kalenderansichten; ohne Kalenderfreigabe nur Anmeldung.
- [ ] Kompakt: die Reiter stehen unten im Menü, „gewählt“ am aktiven.

**Einstellungen (Etappe 6)**
- [ ] `/wcui`, `/wc einstellungen` und „Einstellungen“ unten in der Leiste öffnen
      dasselbe Fenster.
- [ ] Links: Schnellstart und zwölf Rubriken. Ein Klick klappt die Rubrik auf.
      Die Leiste läuft im kleinsten Fenster nicht unten heraus.
- [ ] `/wcui erinnerungen`, `/wcui abklingzeiten`, `/wcui sammeln`,
      `/wcui flüstern` landen in der richtigen Rubrik.
- [ ] Schnellstart: eine Stufe wählen → „Gewählt“. Fußleiste „N Änderungen …“,
      „Später“ blendet aus, „Jetzt neu laden“ lädt neu.
- [ ] Zwei-, dreimal etwas umstellen, Schnellstart öffnen: „Am häufigsten
      geändert“ zeigt es, „Öffnen“ springt hin.
- [ ] Suche „Koordinaten“ → Karte & Quests › Karte, die Zeile ist im Blick.
- [ ] Suche „Fensterposition“ oder „Zugriffsprofil“ → Codex-Einstellungen.
- [ ] Codex-Fenster › Fenster & Ansicht: Schalter wirken wie vorher auf der
      Codex-Seite.
- [ ] Diagnose: Speicherzustand, Fehler zum Kopieren.
- [ ] Inventar-Schalter im Fenster und auf der Seite Inventar zeigen denselben
      Zustand.
- [ ] `/wc tour`: Seite „So ist das Fenster aufgebaut“ nennt die neuen Gruppen.

### Nachtrag 1.0.28.0 – Anordnung nach Durchsicht des Entwurfs

- **Reihenfolge nach Spielsituation** statt C2-Reihenfolge: was man sieht
  (Aussehen, Rahmen & Plaketten, Aktionsleisten), was im Kampf zählt
  (Kampf & Ruhe, Klasse & Gruppe), Alltag (Karte & Quests, Taschen &
  Handel, Chat & Soziales), System. Die Zuordnung der Seiten (C2) bleibt.
- **Aktives Profil im Kopf** jeder Seite, Klick führt zu den Profilen –
  wer einstellt, sieht, in welchem Profil.
- **„Von dir oft geändert“** statt „Am häufigsten geändert“: gezählt wird
  nur lokal, was dieser Spieler ändert; die alte Überschrift klang nach
  einer Statistik über alle.
- **Rückfrage im Schnellstart** bei eigener Auswahl (`O.ChooseLevel`).
- Ungleich große Rubriken (Entwurf: 24/21 Einstellungen) sind in der
  Umsetzung schon in Einträge geteilt; jede Seite bleibt unter 15.
