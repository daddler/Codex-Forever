# Umsetzungsbericht – neues Design (Dezember 2026)

Stand: 8. Dezember 2026 · Fassung 1.0.18.0 · Zweig `claude/busy-goodall-m93qhz`

**Kurz:** Die Etappen 1 bis 4 sind umgesetzt und geprüft. Etappe 5 ist **zum Teil**
umgesetzt, Etappe 6 (vereinte Einstellungen) **nicht begonnen**. Wie im Auftrag
vorgegeben, habe ich angehalten, statt auf einem halbfertigen Stand weiterzubauen.
Die Gründe stehen unten unter „Warum hier angehalten“.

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

## Was jetzt anders heißt
- Taschen → **Inventar** (ID `taschen`)
- Materialien → **Gildenbank** (ID `materialien`)
- Gruppen: Leveln / Gruppe / Gilde / System → **Heute / Fortschritt / Instanzen /
  Gruppe & Gilde**, dazu unten angeheftet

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

## Bestätigung
Keine Funktion ist entfallen:
- Alle 15 Einträge, alle SUBTABS-Aliasse (`import`, `klassenquests`,
  `wildtierkunde`, `portale`, `kalender`), alle gespeicherten Schlüssel und alle
  `/wc`- und `/wcui`-Befehle sind unverändert. Der Prueflauf „Navigation“ öffnet
  jeden Eintrag und jeden Suchtreffer.
- Bedingtes bleibt bedingt: Gildenbank hinter `materials.view`, Raidtage hinter
  `raids.view`, Rollenhinweise hinter dem Zugriffsprofil.

## Warum hier angehalten
- **Etappe 5, Rest:** Ausstehend ist der neue Rahmen „Liste + Detail, Reiter
  oben“ für Lehrer, Entdecken, Beute, Endgame, Charakter, Inventar, Gruppencheck,
  Raidplanung, Gildenbank, Companion, Schlachtzüge und die Berufe-Reiterreihe
  nach dem Entwurf.
  - Das sind zwölf Seiten mit eigenem, gemessenem Aufbau.
  - Ohne Spiel kann ich nur prüfen, dass sie laden, nicht dass sie gut aussehen.
  - Ein halber Umbau je Seite wäre schlechter als der heutige Stand.
- **Etappe 6 (vereinte Einstellungen):** Zwei Einstellungssysteme
  (`modules/settings.lua` und `ui/options.lua` mit rund 340 Einstellungen,
  Feineinstellungen, Abhängigkeiten, Vorschau, Modulstatus) werden zu einem
  Fenster mit neuer Kategorie-Zuordnung (C2) zusammengelegt. Dazu kommen die
  zeilenweise Aufteilung von Komfort › Anzeigen und die Volltextsuche.
  - Das ist ein eigener großer Umbau, der in einer Sitzung nicht sauber fertig wird.
  - Er braucht vorher eine Entscheidung: Bleibt `ui/options.lua` das Fenster und
    bekommt nur neue Kategorien? Oder wird `modules/settings.lua` zur Hülle? Ich
    empfehle die erste Variante, weil dort Suche, Feineinstellungen und Status
    schon leben.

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
- [ ] `/wcui` öffnet weiter das Oberflächenfenster (Etappe 6 noch nicht umgesetzt).
- [ ] `/wc tour`: Seite „So ist das Fenster aufgebaut“ nennt die neuen Gruppen.
