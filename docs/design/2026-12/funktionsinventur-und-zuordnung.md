# WeintCodex – Funktionsinventur und Zuordnung zum neuen Design

Stand: 8. Dezember 2026 · Grundlage: `daddler/Codex-Forever` (main) und die Entwürfe in `docs/design/2026-12/`

**Zweck:** Diese Datei ist die Prüfliste für den Umbau. Sie listet alles auf, was WeintCodex heute kann, und sagt für jeden Punkt, wo er im neuen Aufbau hinkommt. **Was hier steht, muss nach dem Umbau noch genauso funktionieren.** Ein Punkt darf umziehen, umbenannt oder anders dargestellt werden, aber er darf nicht verschwinden.

## Grundsätze für den Umbau

1. **Nichts entfällt.** Jeder Eintrag in Teil A bis D hat einen Zielort. Fehlt ein Zielort, wird gefragt und nicht weggelassen.
2. **IDs, Schlüssel und Befehle bleiben.** Tab-IDs (`taschen`, `materialien`, …), SUBTABS-Aliasse, gespeicherte Einstellungsschlüssel (auch `store = "groupframes"` u. ä.) und alle `/wc`- und `/wcui`-Befehle bleiben unverändert. Nur Beschriftungen und Anordnung ändern sich.
3. **Die Entwürfe zeigen Aufbau und Aussehen, nicht den Umfang.** Die Bilder sind Beispiele für das Muster. Wo ein Entwurf weniger zeigt als der Code, gilt der Code (siehe Teil E).
4. **Die bestehenden Regeln aus `CLAUDE.md` gelten weiter**, vor allem: nichts als feststehend zeigen, was nicht feststeht („vorläufig“, „noch nicht bekannt“), und Farben nur aus `core/ui.lua`.
5. **Bedingte Inhalte bleiben bedingt:** Wildtierkunde nur für Jäger, Portale nur für Magier, Segen nur für Paladine, Seelensplitter nur für Hexenmeister. Gesperrte Bereiche (Zugriffsprofil) bleiben gesperrt, mit Grund im Tooltip.

---

## Teil A – Das Codex-Fenster

### A0. Was überall gilt (Rahmen)

| Funktion heute | Wo im Code | Neuer Platz |
|---|---|---|
| Navigationsspalte mit Gruppen | `core/navigation.lua` (`tabs`) | Leiste links, neue Gruppen (siehe A1) |
| Zähler und Markierungen an Einträgen (Lehrer: Anzahl lernbar; Charakter: rot bei Zerbrochenem; Gildenbank: rot bei Mangel; Companion: Akzent bei Warteschlange) | `SetTabCount`, `SetTabBadge`, `modules/home.lua` | Bleiben an denselben Einträgen, auch in der eingeklappten Leiste |
| Gesperrte Einträge mit Grund im Tooltip | `SetTabLocked`, `Access.Reason` | Unverändert |
| Unternavigation je Bereich (zweite Spalte) | `BuildSidebar`, `BuildColumn` | Bleibt als Liste links im Inhaltsbereich (Muster „Liste + Detail“) oder als Reiterleiste, je Bereich unten festgelegt |
| Pfad (Breadcrumb) | `WeintCodex.SetBreadcrumb` | Oben im Inhaltsbereich, klickbar |
| Suche | `core/search.lua`, `core/searchtext.lua` | Suchfeld oben in der Leiste, Taste `/` |
| Hilfe „?“ je Seite und Hilfesuche | `ui/help.lua`, `data/help.lua` | Unverändert, „?“ oben rechts im Inhaltsbereich |
| Einführung (Tour) | `core/onboarding.lua`, `/wc tour` | Unverändert; muss nach dem Umbau auf die neuen Plätze zeigen |
| Letzter Bereich wird beim Öffnen wiederhergestellt | `navigation.lua` (`lastTab`) | Unverändert |
| Kompakte Darstellung (Spalte nur Symbole) | `navigation.lua` (`btn._label:SetShown`) | Grundlage für die eingeklappte Leiste |
| Minikarten-Symbol | `core/minimap.lua`, `ui/launcher.lua` | Unverändert |
| Verweise aus Spielfenstern in den Codex | `ui/codexlinks.lua` | Unverändert; Ziele auf neue Plätze prüfen |

### A1. Neue Leiste – Zuordnung der heutigen Einträge

| Heute (Gruppe · Eintrag · ID) | Neu (Gruppe · Beschriftung) | ID |
|---|---|---|
| Leveln · Übersicht | Heute · Übersicht | `uebersicht` |
| Leveln · Charakter | Heute · Charakter | `charakter` |
| Leveln · Taschen | Heute · **Inventar** | `taschen` |
| Leveln · Lehrer | Fortschritt · Lehrer | `lehrer` |
| Leveln · Berufe | Fortschritt · Berufe | `berufe` |
| Leveln · Entdecken | Fortschritt · Entdecken | `buecher` |
| Leveln · Endgame | Fortschritt · Endgame | `endgame` |
| Leveln · Dungeons | Instanzen · Dungeons | `dungeons` |
| Gruppe · Schlachtzüge | Instanzen · Schlachtzüge | `raids` |
| Leveln · Beute | Instanzen · Beute | `beute` |
| Gruppe · Gruppencheck | Gruppe & Gilde · Gruppencheck | `gruppe` |
| Gruppe · Raidplanung | Gruppe & Gilde · Raidplanung | `anmeldung` |
| Gilde · Materialien | Gruppe & Gilde · **Gildenbank** | `materialien` |
| System · Companion | unten angeheftet · Companion (mit Status) | `companion` |
| System · Einstellungen | unten angeheftet · Einstellungen | `settings` |

Alle 15 Einträge bleiben erhalten. Die SUBTABS-Aliasse `import`, `klassenquests`, `wildtierkunde`, `portale` und `kalender` bleiben gültig.

### A2. Übersicht (`modules/home.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| „Als Nächstes“: Stufe, wichtigster Schritt mit Knopf, Erfahrung inkl. dem, was abgabebereite Quests noch bringen | Oben, wie im Entwurf; **XP aus abgabebereiten Quests muss in den Fortschrittsbalken** (fehlt im Entwurf) |
| „Außerdem“: bis zu drei weitere Schritte als Karten mit Kosten (Lehrer, Quests, Ausrüstung/Reparatur, Waffen, Dungeons, Bibliothek, Beruf) | Die Kartenreihe aus dem Entwurf; alle sieben Schrittarten bleiben |
| „Dein Weg“: die nächsten acht Stufen mit neuen Zaubern und Dungeons, die sich öffnen | **Fehlt im Entwurf** – unter den Karten als waagrechte Leiste |
| Schritte nur aus echten Daten (kein Gold = kein „reicht“) | Unverändert |

**Entschieden – zwei Fassungen der Übersicht, je nach Stufe:**
- **Levelphase (unter 60)** – Entwurf „1a“: Als Nächstes · Außerdem · **Dein Weg**. Wie heute in `home.lua`; Raid und Gilde stehen hier nicht.
- **Ab Stufe 60** – Entwurf „1b“: Als Nächstes kommt aus dem Endgame-Fahrplan (Block „Jetzt“ in `modules/endgame.lua`: abgabebereite Dungeonquests, nächster Schritt einer Einstimmung, offene Wochenquests). Darunter **Fortschritt** (Tier 0, Tier 0.5, Ruf) und **Diese Woche** (Raidtermine mit eigener Anmeldung, gespeicherte IDs).
- Umgeschaltet wird automatisch bei Stufe 60. Ab 60 entfällt „Dein Weg“, weil es keine nächsten Stufen mehr gibt.
- Die Kommentare in `home.lua`, die Raid/Gilde ausschließen, werden entsprechend angepasst (gilt nur noch für die Levelphase).

### A3. Charakter (`modules/charakter.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Was angelegt ist; leere und zerbrochene Plätze | Seite Charakter (Muster Liste + Detail) |
| Kopfdaten: Name, Stufe, Spezialisierung, Stufe angelegt/gesamt | Kopf der Seite |
| Auswahl, welche Charaktere dem Bot als „meine“ gemeldet werden | Eigener Abschnitt auf der Seite (nicht in die Einstellungen verschieben) |
| `/wc charakter`, `/wc char`, `/wc kaputt` | Unverändert |

Im Entwurf nicht gezeichnet; die Seite bleibt inhaltlich, wie sie ist, und bekommt nur den neuen Rahmen.

### A4. Inventar – bisher Taschen (`modules/bags.lua`, `ui/inventory.lua`, `ui/questitems.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Charakterauswahl links (einzeln oder „Alle Charaktere“) | Liste links |
| Suche mit Löschknopf | Oben |
| Filter Taschen · Bank · Angelegt | Oben als Filter |
| Raster mit Anzahl (rollt als einziger Bereich) | Mitte |
| Detailbereich: was gezeigt wird, Bank bekannt/unbekannt, Fraktion | Rechts |
| Schalter: im Tooltip und beim Gold mitzählen (je Charakter), im Tooltip zeigen, andere Realms, andere Fraktion | Rechts im Detailbereich (bleiben bei der Seite, zusätzlich in Einstellungen › Taschen & Handel auffindbar) |
| „Woher das stammt“ | Rechts |
| Questgegenstände prüfen (`BG.QUESTS`) | Eintrag in der Liste links |
| `/wc taschen`, `/wc bags`, `/wc bestand` | Unverändert |
| **Neu (Vorschlag):** Klick auf eine Reagenz in Berufe springt hierher, Suche vorbelegt | Querverweis |

### A5. Lehrer (`modules/trainer.lua`, `classquests.lua`, `beasts.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Reiter „Zauber und Waffen“ | Reiter 1 |
| – Gruppen: Jetzt lernbar · Vorstufe fehlt · Nächste Stufen · Später · Über Quests · Braucht ein Talent · Tierausbildung · Dämonenbücher · Gelernt | Als Filter/Gruppen, alle neun bleiben |
| – Kosten mit Rechnung gegen dein Gold; Waffenfertigkeiten und wo man sie lernt | Detail rechts |
| Reiter „Klassenquests“: Abgabebereit · Im Questlog · Jetzt möglich · Bald · Stand unbekannt · Nach einer Vorquest · Später · Erledigt; Geber und nächster Klassenlehrer auf der Karte | Reiter 2 |
| Reiter „Wildtierkunde“ (nur Jäger) | Reiter 3, nur Jäger |
| Reiter „Teleport & Portale“ (nur Magier) | Reiter 3, nur Magier |
| `/wc lehrer`, `lernen`, `training`, `kq`, `klassenquests`, `wildtiere`, `tiere`, `wildtierkunde` | Unverändert |

Im Entwurf nicht gezeichnet. Muster wie Berufe: Reiter oben, Filter, Liste links, Detail rechts.

### A6. Berufe (`modules/professions.lua`, `modules/proftools.lua`, `modules/fishlog.lua`, `modules/craftorders.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Berufsauswahl „Deine Berufe“ und „Weitere“ (auch nicht gelernte Berufe ansehen) | Reiterreihe oben; **„Weitere“ fehlt im Entwurf** → als letzter Reiter „Weitere Berufe …“ |
| Rezept-Gruppen: Beim Lehrer lernbar · Als Rezept lernbar · Bringt noch Fertigkeit · Bald · Später · Lernstufe unbekannt · Gelernt, bringt nichts mehr | Filter; **Später, Lernstufe unbekannt und Gelernt fehlen im Entwurf** → unter „Alle“ bzw. als einklappbare Gruppen, wie heute |
| Ränge: Lehrling · Geselle · Experte · Fachmann | Unter dem Fortschrittsbalken |
| Kennzahlen: Rezepte, Neu in Forever, Geändert, Jetzt lernbar | Kopf der Rezeptliste |
| Rezeptdetail: Herkunft (Lehrer/Händler/Händlergunst/Quest), Händler, Gebiet, Lage, Preis, Quest und Geber, Fertigkeitsstufen | Detail rechts |
| Nächster Lehrer auf der Karte | Detail rechts |
| Auf die Einkaufsliste / von der Einkaufsliste nehmen | Detail rechts |
| Werkzeuge: **Gilde** (Gildenberufe) · **Planer** · **Merkliste** · **Abklingzeiten** · **Angeln** (Logbuch) · **Gewinn** · **Kisten** (Händlergunst) | Zweite Reiterreihe „Rezepte · Gilde · Planer · Merkliste · Abklingzeiten · Angeln · Gewinn · Kisten“ (im Entwurf ergänzt) |
| Aufträge aus der Gilde (eigenes Fenster, öffnet bei neuen Aufträgen) | Bleibt eigenes Fenster; **zusätzlich** ein Knopf „Aufträge“ (mit Anzahl offener Aufträge) im Reiter Gilde – entschieden |
| `/wc berufe`, `beruf`, `rezepte`, `aufträge`/`auftraege`/`auftrag`/`orders` | Unverändert |

### A7. Entdecken (`modules/books.lua`, `library.lua`, `sleepingbag.lua`, `reppage.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Bücher der Bibliothek: Alle Bücher und Einschätzung Abgeben · Empfohlen · Möglich · Abgeraten · Abgegeben, jeweils mit Anzahl | Liste links, Gruppe „Bücher der Bibliothek“ |
| Buchdetail: Gebiet, Fundort, Stufe des Gebiets, Luftlinie, Einschätzung, Abgeben bei …, Herkunft | Detail rechts |
| Questreihen: Gemütlicher Schlafsack, zweite Reihe (`RedBagData`), je Schritt mit Karte und Questpfeil | Liste links, Gruppe „Questreihen“ |
| Ruf-Belohnungen | Liste links, Gruppe „Ruf“ |
| `/wc entdecken`, `bibliothek`, `bücher`/`buecher`/`books`, `schlafsack` | Unverändert |

Im Entwurf nicht gezeichnet. Die heutige Gliederung passt schon zum Muster Liste + Detail.

### A8. Dungeons (`modules/dungeonpages.lua`, `rolepanel.lua`, `ui/dungeonmap.lua`, `ui/dungeonmm.lua`, `ui/dungeonpos.lua`)

| Funktion heute | Neuer Platz (Entwurf „Dungeons“ + „Kompendium“) |
|---|---|
| Liste aller Dungeons | Dungeonliste, gruppiert nach Stufe (Passt jetzt · Bald · Später · Hinter dir) |
| Kopf: Gebiet, Stufen, Spieler, Bosse; „vorläufig“, „Kämpfe · Namen offen“, „Quellen widersprechen sich“, „Bosse unbekannt“ | Kopf des Kompendiums; **alle Zustände bleiben** (im Entwurf nur der Normalfall gezeigt) |
| Herkunft der Daten („Bestätigt“, Quellen) | Kopf oder Fuß des Reiters Bosse |
| Bossraster mit Artwork; Platzhalter, wenn unbekannt | Reiter Bosse, Liste links |
| Boss: Fähigkeiten, Tipp, Beute mit Chance | Reiter Bosse, Detail rechts |
| Schalter „Fenster beim Anvisieren eines Bosses“ (`ui/bosstarget.lua`) | Beim Boss (wie im Entwurf) **und** in den Einstellungen |
| Rollenbereich Tank/Heiler/Schaden (`rolepanel.lua`) | Umschalter beim Boss, nur wenn Rollenhinweise vorhanden |
| Quests mit Vor- und Folgequest; Zustände Erledigt · Abgabebereit · Im Questlog · Fehlt noch · Ab Stufe X · Verpasst; Kartenverweise; **Quest teilen**; Zusammenfassung | Reiter Quests; **Teilen und die sechs Zustände fehlen im Entwurf** |
| Beschwörbare Zusatzbosse und „Wo es welche gibt“ | Reiter Bosse, eigener Abschnitt unter der Liste (**fehlt im Entwurf**) |
| Beute je Boss | Reiter Beute (Sammelansicht) und beim Boss |
| Dungeonkarte, Lageplan, eigene Position | Reiter Karte |
| Eingang auf der Weltkarte | Knopf „Eingang auf Karte“ |
| `/wc dungeons`, `dungeon`, `ini`, `inis` | Unverändert |

### A9. Beute (`modules/lootbook.lua`, `modules/loot.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Rubriken Wunschliste · Dungeons · Schlachtzüge · Ruf · PvP · Sets | Reiter oben |
| Bereiche der Rubrik links, Beute rechts | Liste + Detail |
| Beute-Erfassung im Hintergrund | Unverändert |
| `/wc beute`, `wunschliste`, `loot` | Unverändert |
| **Neu (Vorschlag):** „Auf Wunschliste“ direkt beim Boss im Kompendium | Querverweis |

### A10. Endgame (`modules/endgame.lua`, `modules/weeklyshare.lua`, `ui/attunements.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Fahrplan (mit Block „Jetzt“) · Wochenquests · Einstimmungen · Tier 0.5 (Questreihe) · Tier 0 · Dungeons ab Stufe 55 · Ruf | Liste links, alle sieben |
| Welche Wochenquest dran ist (geteilt) | In Wochenquests |
| Einstimmungen mit Tracker | In Einstimmungen; der Tracker-Schalter zusätzlich in den Einstellungen |
| Stufe 60: Feuerwerk und Begrüßung (`fireworks.lua`) | Unverändert |
| `/wc endgame`, `/wc feuerwerk` | Unverändert |

### A11. Gruppencheck (`modules/groupcheck.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Geprüft / Befund; alle Mitglieder; leere und zerbrochene Plätze; Abstand der Gegenstandsstufen | Seite Gruppencheck, Muster Liste (Mitglieder) + Detail |
| `/wc gruppe`, `/wc gruppe prüfen` | Unverändert |
| **Neu (Vorschlag):** „Gruppencheck starten“ aus dem Kompendium | Querverweis |

### A12. Schlachtzüge (`modules/raidpages.lua`, `rolepanel.lua`, `encounter_tracking.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Baum: drei Schlachtzüge, darunter eingerückt ihre Bosse | Liste links (Baum bleibt) |
| Kopf: Gruppengröße, Bosse, gespeicherte ID | Kopf |
| „Woher die Bossliste stammt“, „vorläufig“ | Kopf |
| Boss: Rollenbereich Tank/Heiler/Schaden, Umschalter „2 Spalten“, Pull | Detail rechts, gleiches Muster wie Kompendium |
| Encounter-Tracking im Hintergrund | Unverändert |
| `/wc raids`, `schlachtzug`, `schlachtzüge` | Unverändert |

### A13. Raidplanung (`modules/signup.lua`, `modules/calendar.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Reiter Anmeldung: Mittwoch / Donnerstag; Tanks · Heiler · DPS · Gesamt; Tag, Raidtermin, zugestellt vor …, Anmeldungen x/25, ohne Zuordnung; Namensauflösung Discord → WoW; „Import-Format anzeigen“ | Reiter 1 |
| Reiter Kalender: Monat, Mittwoch, Donnerstag; Kalendereintrag aus Anmeldungen erstellen; Ingame-Einladung für die Raidleitung | Reiter 2 |
| Freigaben `raids.view`, `calendar.view` | Unverändert |
| `/wc anmeldung`, `anmeldungen`, `kalender`, `kalender prüfen` | Unverändert |

### A14. Gildenbank – bisher Materialien (`modules/materials.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Materialien nach Kategorien; Gut · Ok · Niedrig · Gesamt; Beobachtungsliste und Sollbestände (für Forever bewusst leer) | Seite Gildenbank |
| Freigabe `materials.view` | Unverändert |
| `/wc materialien`, `material` | Unverändert |

### A15. Companion (`modules/companionpage.lua`, `companion.lua`, `sync.lua`)

| Funktion heute | Neuer Platz |
|---|---|
| Synchronisierung: drei getrennte Zustände (keine Lieferung · Lieferung von Datum · für dich gesperrt) | Reiter 1; Kurzstatus zusätzlich unten in der Leiste |
| Import (`WCIMPORT:`) | Reiter 2 |
| `/wc companion`, `brücke`/`bruecke`, `import` | Unverändert |

---

## Teil B – Befehle

Alle Befehle bleiben, mit allen Schreibweisen. Nach dem Umbau muss jeder Befehl auf den neuen Platz zeigen.

**`/wc` und `/weintcodex`:** abgleich · access/zugriff · anmeldung(en) · aufträge/auftraege/auftrag/orders · bags/taschen/bestand · beruf(e)/rezepte · beute/wunschliste/loot · bibliothek/bücher/buecher/books · brücke/bruecke/companion · char/charakter/kaputt · codex · compare · dungeon(s)/ini(s) · einführung/einfuehrung/tour · einstellungen/settings/optionen/config · endgame · entdecken · feuerwerk/fireworks · gruppe/gruppencheck (+ prüfen/pruefen) · help/hilfe · import · kalender/calendar (+ prüfen) · klassenquest(s)/kq · lehrer/lernen/training · materialien/material · oberfläche/oberflaeche/ui · questpfeil/pfeil/questarrow · raids/schlachtzug/schlachtzüge/schlachtzuege · reset (+ bestätigen) · schlafsack · wildtiere/tiere/wildtierkunde · dump

**`/wcui`:** addons · automark/markieren · cdm/abklingzeiten/abklingzeitmanager · chat · click/klick · danke/thanks · dungeonkarte/dungeonmap · einrichten/setup (+ prüfen) · entsperren/unlock · erinnerungen/reminders (+ prüfen) · fehler/errors (+ leeren/clear) · fenster/window (+ zurück/reset) · karte/map · maus/mouse · profil/profile · prüfen/check · questliste/quests · schuss/autoshot · spiel/spiele/games · test · willkommen/welcome · speicher

**Wichtig für Etappe 5:** `/wcui` öffnet nach dem Umbau das **vereinte** Einstellungsfenster, auf der passenden Kategorie. Alle Unterbefehle bleiben.

---

## Teil C – Einstellungen: alles in ein Fenster

Heute gibt es **zwei Orte**: den Codex-Reiter „Einstellungen“ (`modules/settings.lua`, 4 Ansichten) und das Fenster „WeintCodex-Oberfläche“ (`ui/options.lua`, `/wcui`) mit Allgemein, 13 Modulen und dem Modul Komfort mit 5 Themen und rund 27 Seiten. Nach dem Umbau gibt es **ein** Fenster. Die gespeicherten Werte bleiben, wo sie sind (`store` unverändert); nur die Anzeige zieht um.

### C1. Startseite „Schnellstart“

| Heute | Neu |
|---|---|
| Hauptschalter „WeintCodex-Oberfläche verwenden“ (bzw. Hinweis „derzeit für alle an“, solange der Client nicht speichert) | Schnellstart-Stufen „Nur der Codex · Ausgewogen · Alles“. **Solange `K.OPT_IN` aus ist, bleibt der heutige Hinweis** statt der Stufen |
| Willkommens-Assistent (`ui/welcome.lua`, 5 Themen) | Knopf „Assistenten starten“ auf der Startseite |
| „Was ist aus?“ (`ui/offlist.lua`) | Startseite, Knopf |
| Neu-laden-Hinweis | Leiste unten im Fenster |

### C2. Zuordnung jeder heutigen Seite

| Neue Kategorie | Heutige Seiten, die dorthin ziehen |
|---|---|
| **Codex-Fenster** | Codex › Fenster & Ansicht (Esc schließt, über allen Fenstern, Fenstergröße + zurücksetzen, Minikarten-Symbol, Einführung erneut, Was ist neu) |
| **Aussehen** | Allgemein › Allgemein (Design der Oberfläche, Deckkraft, Schrift, Kontur, Balkentextur, Farbe der Oberfläche + eigene Farbe, Skalierung, Rahmen am Rand, weiche Schatten, Beispieldaten, Größe, Positionen zurücksetzen, Gestaltungsmodus, Rahmen des Spiels) · Glanz (`glanzpage.lua`) · Allgemein › Tooltip & Fenster (Tooltip-Stil, Lebensbalken, Klassenfarbe, Rand, Fenster-Stil, Stimmung statt Schwarz, Weltkarte-Stil, fehlende Verzauberungen) · Komfort › Maus & Pfeil |
| **Rahmen & Plaketten** | Einheitenrahmen · Gruppenrahmen (Allgemein, HoTs & Bannen, Gruppe, Schlachtzug) · Namensplaketten (Allgemein, Bedrohung & Farben, Texte, Auren, Freundlich, Kombopunkte, Zauberbalken) |
| **Aktionsleisten** | Aktionsleisten (Mikromenü, Taschenleiste, Allgemein, Leisten) · Komfort › Makros · Komfort › Erfahrung |
| **Karte & Quests** | Minikarte · Questliste · Questpfeil · Komfort › Karte · Questhilfe · Sammeln · Glitzern · Seltene Gegner · Flugspiele |
| **Kampf & Ruhe** | Allgemein › Ruhe und Kampf · Schadensanzeige (17 Seiten) · Erinnerungen (Regeln, Buffzeiten, Essen, Anzeige) · Bosskämpfe (Allgemein, Leisten, Töne, Bosse) · Komfort › Raus da |
| **Taschen & Handel** | Taschen (13 Seiten) · Komfort › Automatik (Reparieren, Gildenbank zuerst, Grau verkaufen, Vorräte auffüllen, schneller plündern, Löschbestätigung, Filmsequenzen, Fehlermeldungen im Kampf) · Auktionshaus · Post · Bequem · Inventar-Schalter (Tooltip, andere Realms, andere Fraktion) |
| **Chat & Soziales** | Chat (Allgemein, Infozeile) · Flüstern · Danke · Gespräche · NPCs |
| **Klasse & Gruppe** | Klickzauber · Entfluchen · Automark · Abklingzeitmanager · Ringe · Helfer · Gruppenwerkzeuge · PvP · Segen (nur Paladin) · Seelensplitter begrenzen (nur Hexenmeister) |
| **Profile** | Allgemein › Profile · Profil exportieren/importieren (`ui/share.lua`) |
| **Companion & Zugriff** | Codex › Zugriff & Daten (Zugriffsprofil, Community, Rang, Zustand, Profil im Chat, Verknüpfung aufheben) · Companion-Brücke (letzte Lieferung, ausgehende Nachrichten) |
| **Diagnose** | Codex › Diagnose (Ausrüstung im Chat, gespeicherte IDs, letztes Neuladen, Spieldaten) · Selbstprüfung und Bericht zum Kopieren · Fehler fangen (Schalter + „Alle zeigen“) · Testmodus |

**Gemischte Seite Komfort › Anzeigen** – entschieden: Zeile für Zeile aufteilen, damit jede Einstellung dort steht, wo man sie sucht:
- Kampfhinweis, Bildrate/Latenz, schwebende Zahlen an dir, Haltbarkeitswarnung → Kampf & Ruhe
- Würfe in der Gruppe → Klasse & Gruppe
- Neues beim Lehrer nach Stufenaufstieg, Neuer Rang in der Leiste → Aktionsleisten
- Koordinaten auf der Weltkarte → Karte & Quests
- Verweise zu Codex an Spielfenstern → Codex-Fenster
- Fehler zum Kopieren → Diagnose

**Codex › Oberfläche** (der Absatz mit Hauptschalter, Questpfeil, Schadensanzeige, Erinnerungen und dem Knopf ins andere Fenster) **entfällt als eigene Seite**, weil alle Teile davon jetzt in ihren Kategorien stehen. Das ist das einzige, was „wegfällt“, und auch hier verschwindet keine Funktion.

### C3. Was in den Einstellungen bleiben muss

- **Feineinstellungen** (`B:Advanced()`, heute unten auf jeder Seite): bleiben unten auf der jeweiligen Seite, unter derselben Überschrift.
- **Abhängigkeiten** (ein Schalter sperrt einen anderen, z. B. „Gildenbank zuerst“ ohne „Automatisch reparieren“): bleiben.
- **Vorschau** je Modul (`preview`) und **Status** (an / aus / nach dem Neuladen an): bleiben, Status als Zahl bzw. Punkt neben der Kategorie.
- **Die Suche** im neuen Fenster muss Beschriftung **und** Beschreibung aller rund 340 Einstellungen finden, auch die Feineinstellungen.
- **Die Zahlen in meinem Entwurf** (9, 24, 12 …) sind Platzhalter. Die echten Zahlen ergeben sich aus der Zuordnung.

---

## Teil D – Funktionen außerhalb des Codex-Fensters

Diese laufen im Spiel und haben keinen eigenen Eintrag in der Leiste. Sie bleiben alle; gesteuert werden sie über die Kategorie in Klammern.

- **Eigene Fenster/Popups:** Aufträge aus der Gilde · Neues beim Lehrer nach dem Aufstieg · Boss im Ziel · Wer würfelt worauf · Fehlerfenster · Einkaufsliste · Feuerwerk zu Stufe 60 · Willkommen/Einrichtung (Taschen & Handel, Klasse & Gruppe, Aktionsleisten, Kampf & Ruhe, Diagnose)
- **Auf der Weltkarte:** Questgeber (`questmap.lua`) · Instanzeingänge · Geistheiler und Übergänge · Karte aufdecken · Route und Linien · Questhilfe · Stufen und Sammelberufe je Gebiet · Sammel-Atlas (Karte & Quests)
- **Spielfenster im WeintCodex-Stil:** Charakter, Gegenstandsstufe, Zauberbuch, Talente, Talentplaner, Questlog, Ruf, Fertigkeiten, Abzeichen, Statistiken, Berufe, Lehrer, Händler (+ groß ziehen), Bank (+ Kategorien), Post, Handel, Auktionshaus (+ Verkaufen, Preise, Marktsignale), Gespräche, Kontakte, Gilde & Communitys, Chat-Kanäle, PvP, Stall, Wappenrock, Transmog, Makros, Addon-Liste, Spielmenü, Betrachten, Ausrüstungssets (Aussehen › Fenster im WeintCodex-Stil, jeweils dort, wo heute)
- **Kampf-Anzeigen:** Zauberbalken, Swing-Timer, Totems, Buffs/Debuffs am Rand, Buffzeiten, Verbrauchsleiste, Reichen meine DoTs, kleine Kampfhelfer, Autoshot-Protokoll, Warnton bei vermeidbarem Schaden (Kampf & Ruhe bzw. Klasse & Gruppe)
- **Unterwegs:** Flugzeit, Flugspiele, Herstellzeit, Kamera, Angeln mit einer Taste, Kräuter und Erz zugleich suchen, Feldbuch, Questgegenstand verkauft?, Chat kopieren, Manaeffizienz im Tooltip (Karte & Quests, Taschen & Handel, Chat & Soziales)
- **Hintergrund:** Encounter-Tracking, Beute-Erfassung, Abgleich mit dem Client, Bossdaten still teilen, Auktionspreise teilen, Sync (ohne Einstellung, laufen weiter)
- **Gestaltungsmodus und Leisten verschieben** (Aussehen)

---

## Teil E – Wo meine Entwürfe weniger zeigen als der Code

Die Entwürfe sind an diesen Stellen unvollständig. Beim Umbau gilt der Code, nicht das Bild.

1. **Übersicht:** erledigt – Entwurf 1a (Levelphase, mit „Dein Weg“ und XP nach Questabgabe) und 1b (ab Stufe 60). Die Zauber in „Dein Weg“ sind Beispieldaten; echt kommen sie aus dem Bestand.
2. **Berufe:** Es fehlen der Zugang zu „Weitere“ (nicht gelernte Berufe), die Gruppen Später · Lernstufe unbekannt · Gelernt, die Rezept-Herkunft (Händler, Händlergunst, Quest), die Kennzahlen und der Zugang zu „Aufträge“. Die Werkzeug-Reiter sind inzwischen ergänzt.
3. **Dungeons/Kompendium:** Es fehlen die Sonderzustände (vorläufig, Namen offen, Quellen widersprechen sich, unbekannt), Quest teilen und die sechs Quest-Zustände, die beschwörbaren Zusatzbosse mit „Wo es welche gibt“ und die Datenherkunft. Der Rollen-Umschalter darf nur erscheinen, wenn es Rollenhinweise gibt.
4. **Einstellungen:** Die Kategorienzahlen sind ausgedacht. Es fehlen die Feineinstellungen, Vorschau und Status je Modul, die Abhängigkeiten und der Sonderfall „Client speichert nicht“ (`K.OPT_IN`).
5. **Nicht gezeichnet:** Charakter, Inventar, Lehrer, Entdecken, Beute, Endgame, Gruppencheck, Schlachtzüge, Raidplanung, Gildenbank, Companion. Für sie gelten die Tabellen in Teil A, im gleichen Muster (Liste + Detail, Reiter oben).

---

## Teil F – Entscheidungen (getroffen am 8. Dezember 2026)

1. **Übersicht:** zwei Fassungen. Unter Stufe 60 „Als Nächstes · Außerdem · Dein Weg“, ab Stufe 60 „Als Nächstes (aus dem Fahrplan) · Fortschritt · Diese Woche“. Siehe A2 und die Entwürfe 1a/1b.
2. **Komfort › Anzeigen:** zeilenweise auf die Kategorien aufgeteilt (Liste in C2). Die Suche im Einstellungsfenster findet jede Zeile zusätzlich.
3. **Kampf & Ruhe vs. Klasse & Gruppe:** Trennung wie vorgeschlagen. Kampf & Ruhe = was dir im Kampf etwas anzeigt oder dich warnt. Klasse & Gruppe = was du in der Gruppe aktiv bedienst.
4. **Aufträge aus der Gilde:** Fenster bleibt; zusätzlich Knopf „Aufträge“ mit Anzahl im Reiter Gilde der Berufe.
5. **Schalter an Seiten:** an beiden Orten. Sie stehen auf der Seite, wo man sie braucht, und in den Einstellungen, wo man sie sucht. Es ist **derselbe** gespeicherte Wert; wird er an einem Ort geändert, zeigt der andere es sofort.

**Leitlinie für alles Weitere** (Fabi: „Das, was einen Mehrwert für den User gibt, soll geschehen“): Bei Zweifelsfällen entscheidet, was dem Spieler schneller zum Ziel hilft, ohne eine bestehende Funktion zu entfernen. Lieber ein Querverweis mehr als ein Weg weniger.

## Prüfliste für jede Etappe

Am Ende jeder Etappe beantwortet Claude Code diese Fragen gegen diese Datei:

- [ ] Ist jeder Eintrag aus Teil A–D, der diese Etappe berührt, noch erreichbar? Wo jetzt?
- [ ] Funktionieren alle Befehle aus Teil B noch und führen sie auf den richtigen Platz?
- [ ] Sind IDs, SUBTABS-Aliasse und gespeicherte Schlüssel unverändert?
- [ ] Sind bedingte Inhalte (Klasse, Zugriff) weiterhin bedingt?
- [ ] Zeigen Tour (`/wc tour`), Hilfe „?“, Suche und Codex-Verweise aus Spielfenstern auf die neuen Plätze?
- [ ] Laufen `luac5.1 -p …`, `load_test.lua` und `data_test.lua` ohne Fehler?
- [ ] Liste: was ist umgezogen, was heißt jetzt anders, was ist (nur in der Darstellung) zusammengelegt – und die Bestätigung, dass nichts entfallen ist.
