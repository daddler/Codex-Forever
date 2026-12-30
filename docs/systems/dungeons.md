# Dungeons und Rollen

## Der Bestand

`data/dungeons.lua` führt die **neun** Dungeons von Forever,
`data/dungeons_classic.lua` die **zwanzig** klassischen. Zusammen sind
das **neunundzwanzig** Instanzen, und sie hängen an denselben
Zugriffsfunktionen (`WeintCodex.DungeonData`) — die Seite, der Prüflauf
und die Suche sollen nicht zwei Sorten Dungeon kennen müssen, sondern
einen Bestand mit einem Herkunftsfeld.

`DungeonData.AllInstances()` liefert beide, nach Mindeststufe sortiert.
Das ist die Frage, mit der man auf eine Dungeonliste schaut: *„was passt
zu Stufe 32?"* — und die beantwortet eine Neunerliste falsch.

### Die neun von Forever

| Kennung | Name | Gebiet | Stufen | Bosse |
|---|---|---|---|---|
| `hall_of_thanes` | Hall of Thanes | Eisenschmiede | 13 – 18 | 4, vollständig |
| `ruins_of_lordaeron` | Ruins of Lordaeron | Tirisfal-Wälder | 15 – 20 | 7, unvollständig |
| `excavation_site` | Excavation Site | Sumpfland | 24 – 29 | 3, unvollständig (seit 6.9.0.6; vorher: Quellen widersprechen sich) |
| `city_of_dalaran` | City of Dalaran | Alteracgebirge | 28 – 33 | 9, vollständig, ohne Reihenfolge (seit 6.9.0.6; vorher: 9 Kämpfe, Namen unbekannt) |
| `drowned_city` | The Drowned City | Schlingendorntal | 35 – 40 | 8, unvollständig |
| `kroldok_stronghold` | Krol'dok Stronghold | Riverglades | 40 – 45 | 6, unvollständig (seit 1.0.6.1) |
| `alcaz_island_prison` | Alcaz Island Prison | Düstermarschen | 48 – 53 | 5, unvollständig (seit 1.0.6.1) |
| `blackmaw_hold` | Blackmaw Hold | Azshara | 55 – 60 | 8, unvollständig (seit 1.0.6.1; vorher: Quellen widersprechen sich) |
| `shapers_terrace` | Shaper's Terrace | Krater von Un'Goro | 58 – 60 | 4, unvollständig |

Alle neun sind **Fünfergruppen** und gehören zum Erscheinungsinhalt
(04.11.2026).

### Die zwanzig aus Classic

Forever ersetzt sie nicht. Blizzard hat die Beute jedes Bosses
überarbeitet, die Legacy-Aufgaben führen weiter durch sie hindurch, und
sie decken die Stufenbereiche ab, in denen die neun neuen Lücken lassen.
`Upper Blackrock Spire` ist dabei der eine Dungeon, der **keine
Fünfergruppe** ist (`size = 10`) — wer `size == 5` als Invariante in
eine Oberfläche schreibt, baut einen Fehler ein, und `data_test.lua`
prüft genau das.

`raresListed = false` steht an jedem: eingetragen ist der Hauptweg plus
die beschwörbaren Zusatzbosse, nicht jeder seltene Spawn.

## Fünf Arten von Herkunft

`data/sources.lua` ist seit 5.2.0.0 die gemeinsame Stelle für die Frage,
worauf sich ein Eintrag stützt — vorher stand sie als lokale Tabelle in
`data/raids.lua` und galt nur für Schlachtzüge.

| `kind` | Heisst | Zusatz auf der Oberfläche |
|---|---|---|
| `release` | Blizzard hat es veröffentlicht | keiner — das ist der einzige bestätigte Zustand |
| `announced` | Blizzard hat es öffentlich gezeigt (BlizzCon) | „Angekündigt · …" |
| `beta` | aus dem Beta-Client gelesen | „Vorläufig · …" |
| `community` | aus Beta-Berichten zusammengetragen | „Unbestätigt · …" |
| `classic` | aus WoW Classic Era | „Aus Classic · …" |

**Der Unterschied zwischen `beta` und `community` ist der wichtigste
hier.** Die Schlachtzugslisten tragen `beta`: sie stammen aus dem
Client. Die Dungeonlisten tragen `community`: sie stammen aus Berichten
**über** den Client. Niemand in diesem Projekt hat den Forever-Client
gelesen, und eine Liste, die `beta` behauptet, behauptet eine Prüfung,
die nie stattgefunden hat.

`Sources.Why(source)` liefert zu jeder unbestätigten Art einen Satz, der
sagt **warum** — ein Hinweis „vorläufig" ohne Begründung ist eine
Fussnote, die niemand liest.

### Abgleich mit dem Client *(seit 6.10.3.0)*

`/wc abgleich` (`modules/clientcheck.lua`) liest, was der Client selbst
über Instanzen weiß, und hält es gegen den Codex – als Bericht zum
Kopieren. **Der Befehl schreibt nichts in die Daten.** Er ist das
Werkzeug, mit dem aus `community` ehrlich `beta` werden kann: eine Liste
darf `beta` heißen, wenn sie aus dem Client gelesen ist, und genau das
belegt der Bericht (mit Client-Build und Datum im Kopf).

| Quelle im Client | Was sie liefert |
|---|---|
| Gruppensuche (`GetLFGDungeonInfo`, Kennungen 1–3000) | Name, Art, Stufen (Zugang und empfohlen), Größe, Kämpfe in Reihenfolge (`GetLFGDungeonEncounterInfo`) |
| Dungeonkompendium (`EJ_*`), falls vorhanden | Instanzen je Erweiterung (Dungeon/Schlachtzug), Kämpfe; die gewählte Erweiterung wird zurückgesetzt |

Zuordnung in drei Stufen, jede steht im Bericht mit ihrem Namen:

1. **`[Name]`** – gleicher Name ohne Groß/klein, Satzzeichen und „The“.
   Dann Boss für Boss: gleich, nur im Codex, nur im Client; die
   Reihenfolge, wo der Codex eine behauptet (`orderKnown`).
2. **`[Stufen, vermutlich]`** – gleicher Stufenbereich (Zugang oder
   empfohlen), alle Kandidaten, **ohne** Bossvergleich: ein deutscher
   Client nennt deutsche Namen, der Codex englische (warum, steht oben
   in `data/dungeons.lua`).
3. **`[kein Gegenstück]`**.

Danach der ganze Bestand des Clients, Unzugeordnetes markiert – damit
auch das zugeordnet werden kann, was keine Stufe fand.

**Übernehmen** heißt: ein Mensch liest den Bericht, ordnet zu und trägt
mit einer neuen Quelle in `data/sources.lua` ein (`kind = "beta"`,
Build und Datum des Laufs) – nie automatisch, und nie mit einem
hochgezählten Build.

#### Erster Lauf: 04.10.2026, Client 1.60.1 (Build 70205), deDE

**Ergebnis: Der Client liefert über diese beiden Wege nichts, was eine
Liste des Codex belegen könnte. Übernommen wurde nichts.**

- **Dungeonkompendium:** die Funktionen gibt es, aber 0 Instanzen.
- **Gruppensuche:** 67 Einträge auf den ungeraden Kennungen 1–131 – die
  alte Liste der Classic-Gruppensuche: 26 Dungeons und Schlachtzüge
  (bis Zul'Gurub, Onyxia, Geschmolzener Kern, Pechschwingenhort), 3
  Schlachtfelder (Art 5), 38 Gebiete (Art 4). Jeder Eintrag hat genau
  **einen** Kampf namens „Nicht mehr verwendet“, Größe 0 und eine einzige
  Stufe statt eines Bereichs. Das ist ein Überbleibsel, kein Bestand.
- **Keiner der neun Forever-Dungeons** (Hall of Thanes, Ruins of
  Lordaeron, Excavation Site, City of Dalaran, The Drowned City,
  Krol'dok Stronghold, Alcaz Island Prison, Blackmaw Hold, Shaper's
  Terrace) und keiner der Forever-Schlachtzüge steht darin.
- Die eine Stufe je Eintrag passt nicht zu den Bereichen des Codex
  (Todesminen 16, Burg Schattenfang 18, Blackfathom-Tiefe 22) und sagt
  nicht, ob es eine Zugangs- oder Empfehlungsstufe ist. Nicht übernommen.

Schwächen des Werkzeugs, die der Lauf gezeigt hat (nicht behoben, weil
die Antwort ohne sie dieselbe ist): der Platzhalterkampf wird als Boss
verglichen (sechs Dungeons melden „nur im Codex: alle“), die Zuordnung
über Stufen verlangt einen Bereich und konnte bei einer einzelnen Stufe
nie greifen (hier zum Glück: Höhlen des Wehklagens 17 hätte auf zwei
Dungeons gepasst), „Onyxia“ findet „Onyxias Hort“ nicht, Gebiete und
Schlachtfelder stehen ungefiltert im Bestand.

Was der Client wirklich über einen Kampf weiß, zeigt er erst **in** der
Instanz (`GetInstanceInfo`, `ENCOUNTER_START`/`ENCOUNTER_END` mit Kennung
und Namen) – ob Forever diese Ereignisse feuert, ist nicht gemessen.

## Drei Zustände statt zwei

Früher war eine Bossliste entweder da oder nicht. Das reicht nicht mehr:

| Zustand | Bedeutet | Beispiel |
|---|---|---|
| `bosses` gefüllt, `bossesComplete = true` | so vollständig, wie die Quelle sie hergibt | Hall of Thanes |
| `bosses` gefüllt, `bossesComplete = false` | Kämpfe bekannt, aber nicht alle | Ruins of Lordaeron, Drowned City |
| `bosses` leer, `bossCount` gesetzt | die **Anzahl** ist berichtet, die Namen nicht | derzeit keiner (City of Dalaran bis 6.9.0.6) |
| alles leer, `conflict` gesetzt | die Quellen widersprechen sich | derzeit keiner (Blackmaw Hold bis 1.0.6.1, Excavation Site bis 6.9.0.6) |

Der dritte Zustand ist der interessante: *„neun Kämpfe, Namen
unbekannt"* ist mehr als „nichts bekannt" und weniger als eine Liste.
Fünf von neun Namen als Liste einzutragen hiesse, einen Dungeon mit neun
Kämpfen als Dungeon mit fünf zu führen.

Der vierte auch. Für Blackmaw Hold kursierte eine Liste, die
nachweislich die der Drowned City ist. Bis 1.0.6.1 stand das als
Widerspruch da; seitdem trägt der Dungeon die acht Namen, die zwei
unabhängige Sammlungen übereinstimmend nennen (siehe *Abgleich vom
13.11.2026*), und die falsche Liste steht nur noch im Kommentar der
Datei.

**6.9.0.6: zwei Zustände aufgelöst.** Das Dungeon Journal (Fassung
1.4.2, `community`) nennt für die City of Dalaran alle neun Kämpfe —
dieselbe Zahl, die vorher berichtet war —, acht davon mit eigener
Forever-NPC-Nummer; für die Excavation Site drei Bosse mit eigener
Nummer und Beute, und „Highland Horror“ als Ziel einer Quest, nicht als
Boss. Beide Listen sind `community`, ohne Reihenfolge, die der
Excavation Site als unvollständig markiert. Den Zustand „gezählt,
unbenannt“ trägt damit kein Dungeon mehr; `load_test.lua` zeichnet ihn
mit einer geliehenen Tabelle, damit die Seite ihn weiter kann.

### `order` steht nur da, wo die Reihenfolge bekannt ist

In der Hall of Thanes decken sich mehrere Berichte über die
Pullreihenfolge; in den Ruins of Lordaeron liegen sieben Namen vor und
keine Folge. `orderKnown = false` heisst: **kein** Boss trägt `order`,
und die Seite schreibt keine Pullnummer hin. „3 von 7" wäre eine Zahl,
die niemand kennt.

`data_test.lua` erzwingt beides: bei `orderKnown = true` müssen die
Nummern lückenlos bei 1 anfangen (optionale Bosse dürfen sie auslassen),
bei `false` darf keine dastehen.

## Beschwörbare Zusatzbosse

Elf Gegner im ganzen Spiel erscheinen erst, wenn die Gruppe etwas dafür
tut. `DungeonData.AllSummonable()` sammelt sie; die Seite gibt ihnen eine
eigene Übersicht, weil die Auskunft verstreut über neunundzwanzig
Dungeons keine wäre.

| Boss | Instanz |
|---|---|
| Viktor the Vile | Ruins of Lordaeron |
| Mutanus the Devourer | Wailing Caverns |
| Gahz'rilla | Zul'Farrak |
| Atal'alarion | Temple of Atal'Hakkar |
| Avatar of Hakkar | Temple of Atal'Hakkar |
| Urok Doomhowl | Lower Blackrock Spire |
| Lord Valthalak | Upper Blackrock Spire |
| Lord Hel'nurath | Dire Maul West |
| Postmaster Malown | Stratholme |
| Jarien and Sothos | Stratholme |
| Kirtonos the Herald | Scholomance |

Jede `summon`-Angabe trägt `text` **und** `source`. Eine
Beschwörungsanleitung ohne Herkunft wäre dieselbe Behauptung wie eine
Bossliste ohne.

**Spieler beschwören ist etwas anderes** und wird ständig damit
verwechselt: Forever hat keine Rufsteine freigeschaltet und keinen
automatischen Gruppenfinder — Spieler beschwört nur der Hexenmeister, mit
zwei Helfern vor Ort. Das steht in `DungeonData.SUMMONING`.

## Bilder: kein Spielmaterial, eigenes schon

Nach einem Kompendium mit Bildern wurde ausdrücklich gefragt. Die
Antwort hat sich mit 5.2.0.7 geändert — aber nicht in dem Teil, in dem
sie „nein" sagt.

**Blizzards Material bleibt draussen, und zwar aus zwei voneinander
unabhängigen Gründen:**

1. **Es gibt es nicht.** Blizzard hat für Forever keine Dungeonkarten
   veröffentlicht. Im Beta-Client liegt für **vier** der neun Instanzen
   überhaupt Kartenmaterial (Hall of Thanes, Ruins of Lordaeron,
   Excavation Site, City of Dalaran), für fünf nicht. Ein Kompendium mit
   fünf leeren Rahmen ist keines.
2. **Es gehört nicht uns.** Das Material ist Blizzards Eigentum. Es in
   ein öffentliches Repository zu legen, wäre unabhängig von 1. keine
   Option.

Auf Texturpfade des Clients zu zeigen wäre einem Addon erlaubt — hier
aber verboten: welche Pfade Forever vergibt, weiss niemand in diesem
Projekt, und ein geratener Pfad zeichnet im Spiel ein grünes Rechteck.
Eine Fehlermeldung, die wie ein Bild aussieht, ist schlimmer als kein
Bild.

**Eigenes Material fällt unter keinen der beiden Gründe.** Seit 5.2.0.7
trägt die Hall of Thanes fünf eigene Artworks. Ragefire Chasm ist der
zweite bebilderte Dungeon mit einem Header und vier Bosskarten; Ruins of
Lordaeron der dritte mit einem Header und sieben Bosskarten; Wailing
Caverns der vierte mit einem Header und neun Bosskarten (einschliesslich
des seltenen Deviate Faerie Dragon); The Deadmines der fünfte mit einem Header
und acht Bosskarten; Shadowfang Keep der sechste mit einem Header und neun
Bosskarten. Sie liegen unter
`media/dungeons/`, und die einzige Stelle, die sie kennt, ist
`data/artwork.lua`.

**Was ein Bild hier nicht ist: eine Auskunft.** So sieht der Boss im
Client nicht aus, so sieht die Instanz im Client nicht aus, und keine
Zeile von `data/artwork.lua` sagt etwas darüber. Ein bebilderter
Dungeon ist deshalb **kein besser belegter** — die bebilderten Dungeons
bleiben `community`, mit Bild wie ohne. Alles, was die Seite behauptet
(wie viele Bosse, in welcher Reihenfolge, wo einer steht), steht
weiter in `data/dungeons.lua` und trägt dort seine Herkunft.

**Der Rückfall ist der Normalfall.** Dreiundzwanzig der
neunundzwanzig Instanzen haben kein Artwork. `WeintCodex.Art.Dungeon`
und `.Boss` geben dort `nil` zurück, `WeintCodex.Artwork` zeichnet bei
`nil` nichts, und die Seite sieht aus wie vor 5.2.0.7 — ohne eine
einzige Fallunterscheidung in `modules/dungeonpages.lua`. Das ist der
Grund für diesen Zuschnitt: ein Dungeon mit Bild und einer ohne
durchlaufen denselben Code.

**Kein Pfad ohne Datei.** Ein Texturpfad, hinter dem nichts liegt,
wirft im Spiel keinen Fehler, sondern zeichnet ein grünes Rechteck —
und das sieht aus wie ein Bild, das eben so aussieht.
`data_test.lua` prüft deshalb jede Zeile von `data/artwork.lua` gegen
den Ordner: Datei da, Masse genannt, Dungeon- und Bosskennung
vorhanden.

**Verzerrt wird nichts.** Ein Bild in einen Kasten anderer Form zu
spannen, staucht Gesichter. `WeintCodex.CoverCoords` rechnet
stattdessen den Ausschnitt aus, der den Kasten füllt: die kürzere
Seite wird beschnitten, die längere ganz genutzt, beschnitten wird um
einen Fokuspunkt herum (`focusX`, bei den Artworks leicht rechts der Mitte,
weil links Nummer und Name stehen). Gerechnet wird mit der Breite, die
die Seite ohnehin kennt — und zusätzlich bei `OnSizeChanged` mit der
wirklichen, weil das Raster beim Vergrössern des Fensters umbricht,
ohne neu zu zeichnen.

**Der Schleier ist die Bedingung, nicht die Zierde.** Ein Bild ist
heller und unruhiger als jede Fläche dieses Addons, und darauf steht
derselbe Text wie sonst. `WeintCodex.Artwork` legt deshalb immer
Bild **und** Schleier: oben gedämpft (Nummer, Kennzeichen), nach links
hin ruhig (Name, Titel, Themensatz), unten deutlich dunkler (der
Sockel, auf dem der Name steht). Die vier Werte dafür (`artTop`,
`artLeft`, `artDeep`, `artFoot`, `artFade`) stehen in `core/ui.lua`
wie jeder andere Farbwert, und sie sind **schwarz**: der Akzent trägt
Bedeutung, ein Schleier trägt keine.

**Zustände bleiben Zustände.** Der ausgewählte Boss färbt weiter genau
denselben Sockel akzentfarben (`washAccentUp`), trägt weiter den
Balken links und die Akzentkante; Überfahren hebt das Bild um eine
Stufe an (0,78 → 0,95) und sonst nichts. Kein Aufblitzen, kein
Glühen — dieselbe Zurückhaltung wie bei `surface3`.

**Unter `BOSS_H_MED` gar nicht.** Eine flache Karte ist 34 px hoch und
bis zu 425 px breit; ein Bild darin wäre ein 12:1-Streifen, auf dem
nichts zu erkennen ist — Unruhe hinter einem Namen, kein Bild.

**Und die Kontextkarte trägt dasselbe Motiv noch einmal**, hinter
ihrem Kopf, 44 px über den Titel hinaus auslaufend. Das ist die
Brücke zwischen Auswahl und Detail — und es kostet keinen Pixel: das
Bild liegt auf der `BACKGROUND`-Ebene unter allem, was dort ohnehin
stand. Eine eigene Bildzeile wäre ein Umbau, und einer hätte das
Höhenbudget der Seite neu zu beweisen.

**Was stattdessen geht, gilt unverändert** — und zwar gerade dort, wo
jetzt ein Bild steht: `boss.position` sagt, **wo** ein Boss steht, und
das sagt kein Artwork. „Patrouilliert den ersten langen Gang auf einer sehr weiten Route",
„allein in der Kammer der Verzauberung", „Endkammer, zusammen mit zwei
Steingolems". Das ist die Auskunft, für die man sonst auf ein Bild
schaut, und sie lässt sich belegen — und sie steht auf der Bosskarte an
erster Stelle.

## Die Seite: drei Ebenen, zwei Zustände

Bis 5.2.0.0 teilten sich **vier Flächen** die Aufmerksamkeit:
Navigation, ein Baum aus Stufen, Instanzen *und* Bossen, ein
Inhaltsbereich von 212 px und rechts ein Detailbereich, der alles
trug, was auf der Seite keinen Platz hatte. Die Seite selbst war die
schmalste der vier, und ihre Bosskarte sagte, dass die Bosse links
stehen.

Bis 5.2.0.4 war das gelöst, aber nicht geordnet: Titel, Gebiet,
Stufenbereich, Gruppengrösse, eine Bosszahl als Kennzahl rechts oben,
ein Stufenchip darunter, der Themensatz, eine Zeile aus Boss-Pillen,
der Herkunftsvorsatz und eine Karte, die ohne Boss vor allem ihre
eigene Leere beschrieb — **acht Einzelteile auf einer Ebene**, von
denen keines wichtiger aussah als das andere.

Seit 5.2.0.5 hat die Seite **drei Ebenen**, und sie stehen immer in
derselben Reihenfolge. Weder 5.2.0.6 noch 5.2.0.7 haben an dieser
Reihenfolge etwas geändert — nur daran, wie schwer die drei *aussehen*:

| Ebene | Trägt |
|---|---|
| 1 · Kopfkarte | eine **eigene Fläche in zwei Zonen** mit Akzentstreifen an der linken Kante. Oben: Kennzeichnung (`CLASSIC` / `FOREVER`), der Name in der Serife (34 px), der Themensatz in der ruhigen Kursiven — als **Spalte** (62 % der Breite), nicht über die ganze Fläche; rechts daneben ein Verlauf, der nach hinten hin violett anläuft. Unten, auf einem **dunkleren Sockel** unter der Haarlinie: das **Tatsachenband**, in dem jede Auskunft eine eigene Spalte hat (Wert oben, Rubrik darunter) und die Stufenzelle **rechts aussen für sich** steht |
| 2 · Bosse | ein **Raster aus Karten**, angeführt von einer Rubrik mit **Abschnittslinie**: Nummer oben links (nur bei bekannter Reihenfolge), Kennzeichen als Pille oben rechts (`BESCHWÖREN` > `OPTIONAL` > `TIPPS`), der Name unten auf einem dunkleren **Sockel**, in der Serife; rechts über dem Raster der Vorsatz der Herkunft mit Begründung im Tooltip; bei Flügeln Reiter darüber, **ein Flügel zur Zeit**. Der schwerste Abschnitt der Seite, und zwar absichtlich |
| 3 · Kontextkarte | **nie höher als ihr Inhalt.** Ohne Boss zwei Spalten — `BESONDERHEITEN` und `AUFSTELLUNG`, beide eng gesetzt — und, wo die Seite in voller Breite steht, die Herkunft als **zweizeilige** Fusszeile (Rubrik *neben* der Quelle, nicht darüber); **mit Boss** das Berichtete: die Notiz als Aufschlag, *So kommt er*, *Wo er steht*, *Rollen* |

#### Die Gewichtung ist der Punkt *(seit 5.2.0.7)*

Die drei Ebenen sind nicht gleich schwer, und man soll es sehen:

```
KOPFKARTE      ████████████
BOSSE          ██████████████████████████
KONTEXTKARTE   ████████████
QUELLE         ███
```

Drei Rechnungen tragen das, und keine davon ist ein fester Wert:

* **Die Kartenhöhe wächst mit dem Platz** (`GridCardHeight`, siehe
  unten). Wo die Seite es hergibt, ist die Bosskarte 66 bis 80 px hoch
  statt 44 — das Raster bekommt damit rund die Hälfte der Seite.
* **Die Kontextkarte hat keine Mindesthöhe mehr.** Bis 5.2.0.6 stand
  dort `MIN_DETAIL_H = 160`; eine Karte mit drei kurzen Zeilen war
  damit eine halbleere Fläche. Jetzt ist sie so hoch wie ihr Inhalt.
* **Texthöhen werden gegen die wirkliche Breite geschätzt**
  (`LayoutWidth`). Vorher rechnete die Seite jeden Absatz gegen die
  Breite des *kleinsten* Fensters: ein Absatz, der bei 652 px vier
  Zeilen braucht, braucht bei 1036 px zwei — die Karte wurde für vier
  gebaut und zeichnete zwei. Das war der grösste Teil des leeren
  Raums unten.

### Warum eine Fläche und nicht nur Abstand

Bis 5.2.0.5 stand der Seitenkopf auf demselben Grund wie alles andere;
was ihn vom Rest trennte, war **Abstand**. Abstand trennt aber auch den
Bossabschnitt von der Kontextkarte — und so las sich die Seite als eine
Folge gleichrangiger Abschnitte, obwohl sie drei Ebenen hat.

Die Kopfkarte ist die **eine** Fläche der Seite, die eine *Überschrift*
trägt statt eines Bestands. Dass sie einen eigenen Grund hat, sagt
genau das. Sie benutzt dafür keinen neuen Baustein: `CreateSurface` mit
`tone = "plain"` ist derselbe Kartenverlauf mit 1-px-Oberkante wie jede
andere Fläche des Addons, und der Kopf darin ist `WeintCodex.PageHead`
wie überall — er hängt sich nur in die Karte statt in den
Inhaltsbereich.

Der **Akzentstreifen** an ihrer linken Kante ist dasselbe Zeichen, das
in der Spalte links am ausgewählten Dungeon steht und auf der
ausgewählten Bosskarte: drei Stellen, ein Zeichen, eine Bedeutung
(*hier bist du*). Die Karte selbst trägt **nicht** `tone = "accent"` —
das ist die ausgewählte Bosskarte, und im Entwurf gibt es genau eine
Akzentfläche je Ansicht.

Die Spalte links führt **nur Dungeons**, nach Stufenabschnitt; unten
die Übersicht der beschwörbaren Bosse.

### Zwei Zustände, eine Struktur

Ein Klick auf eine Bosskarte ersetzt die Übersicht **nicht**: das
Raster bleibt stehen, die angeklickte Karte trägt den Akzentton und
einen Balken an der linken Kante, und nur die Kontextkarte darunter
wechselt ihren Inhalt. Wer wissen will, wo er ist, muss dafür nichts
zuklappen. Im Kopf der Karte steht die Einordnung (*BOSS 03 · SCARLET
· OPTIONAL*), der Name und rechts der Weg zurück — beschriftet, wo er
danebenpasst (`HintFits()`), sonst als `×` an derselben Stelle. Ein
zweiter Klick auf dieselbe Karte schliesst den Boss ebenfalls, und ein
zweiter Klick auf den offenen Dungeon in der Spalte führt zur
Übersicht zurück.

**Der Name steht in der Überschriftenschrift** (`Fonts.display`, 22
px), seit 5.2.0.6. Bis dahin stand er in der Grotesk — derselben
Schrift wie auf den Bosskarten, den Rollenzeilen und den Knöpfen; der
Name des geöffneten Bosses sah damit aus wie eine weitere
Beschriftung und nicht wie der Titel dessen, was darunter steht. Es
ist dieselbe Schrift wie der Dungeonname oben, nur kleiner: beides
sind Überschriften eines Bestands.

**`boss.note` ist vom Abschnitt zum Aufschlag geworden.** Bis 5.2.0.5
stand sie unter dem Zwischentitel *„Dazu"*, zwischen *„Wo er steht"*
und *„Rollen"* — also so, als wäre sie eine vierte Auskunft derselben
Art. Sie ist aber der eine Satz, der sagt, **was** dieser Boss ist,
und steht deshalb direkt unter seinem Namen, in derselben ruhigen
Kursiven wie der Themensatz des Dungeons oben.

**Weggefallen ist der Wegweiser** *„Ein Klick auf einen Boss zeigt ihn
hier"* aus 5.2.0.4. Er stand im Kopf einer Karte, die ohne Boss nichts
anderes zu sagen hatte, und beschrieb damit vor allem ihre eigene
Leere. Eine Karte, die Besonderheiten, Aufstellung *und* Herkunft
trägt, braucht keine Bedienungsanleitung.

### Die Kontextkarte hat zwei Spalten

Ohne ausgewählten Boss trägt sie seit 5.2.0.6 `BESONDERHEITEN` links
und `AUFSTELLUNG` rechts, getrennt durch eine Haarlinie, und darunter
die Herkunft als Fusszeile. Bis 5.2.0.5 war das eine schmale Säule
Text in einer breiten Karte, mit viel Fläche rechts daneben, die
nichts tat.

**Die Karte trägt deshalb keinen eigenen Titel mehr.** Ein Titel
*„Aufstellung"* über einer Spalte *„Aufstellung"* wäre dasselbe Wort
zweimal, und die Zeile dafür wäre Luft. `DetailCard` nimmt `title`
seither als optional.

**Zwei Spalten, wo zwei Spalten passen** — gerechnet wie das
Bossraster darüber: `(w - 24) / 2` muss mindestens 210 px ergeben.
Beim kleinsten Fenster mit offenem Detailbereich bleiben der Karte
192 px; zwei Spalten daraus wären zwei Textsäulen von 84 px. Dann
stehen sie untereinander.

**Was unter `BESONDERHEITEN` steht, ist abgeleitet und nicht
erfunden.** Jede Zeile kommt aus dem Bestand:

| Zeile | Woraus |
|---|---|
| *„3 Bereiche"* | `DungeonData.Wings()` |
| *„Ein Boss nur auf Beschwörung"* | `DungeonData.SummonableBosses()` |
| *„2 Bosse neben dem Hauptweg"* | `boss.optional` ohne `boss.summon` |
| *„Reihenfolge nicht bekannt"* / *„Liste unvollständig"* | `CompletenessLine()` |
| *„Klassischer Dungeon"* | `DungeonData.IsLegacy()` |

Ein Satz über „viel Laufweg" oder „schwierige Trashpacks" wäre zu
jedem Dungeon dieser Welt zu schreiben und zu keinem belegt; hier
steht er nicht. **Liegt keine einzige dieser Auskünfte vor, fällt die
Spalte weg** und die Aufstellung nimmt die volle Breite — eine Rubrik
über einer leeren Fläche ist die Sorte Leerraum, die wie ein Fehler
aussieht.

**Dieselben Bausteine wie die Schlachtzugseite, nicht ähnliche.** Der
Kopf ist `WeintCodex.PageHead` wie in `modules/raidpages.lua`; der
Detailbereich ist `Navigation.SetInspector`; die Spalte ist
`Navigation.BuildSidebar` mit derselben zweiten Zeile; der Rand der
Bosskarten kommt aus `WeintCodex.DrawBorder` (`core/ui.lua`), mit dem
auch `Chip` und `CreateButton` umrandet sind; die Kennzeichen auf den
Bosskarten **sind** `WeintCodex.Chip`. Wo der Dungeonbereich
etwas anders macht — keine gespeicherte ID, keine Bosse in der Spalte,
eine rollende Karte statt einer Liste —, steht der Grund daneben.

### Karten statt Pillen, und warum

Eine Reihe schmaler, gerundeter Schaltflächen ist das Bild, mit dem
jede Oberfläche *„hier wechselst du die Ansicht"* sagt. Was der
Dungeon **enthält**, sah damit aus wie ein Bedienelement — und stand
zugleich in Konkurrenz zur Spalte links, die genau das tut.

Eine Karte sieht aus wie ein Gegenstand:

```
+---------------------------+  +---------------------------+
| 03              (OPTIONAL)|  | 04                        |
| Commander Springvale      |  | Odo the Blindwatcher      |
+---------------------------+  +---------------------------+
```

Die **Kopfzeile** gibt es nur, wo sie etwas trägt. Trägt in der ganzen
gezeigten Liste keine Karte eine Nummer (`orderKnown = false`) und
kein Kennzeichen, sind alle Karten flach (34 px statt 66) — und zwar
**alle**, damit das Raster eine Zeilenhöhe hat und nicht zwei. Eine
reservierte Zeile, die nirgends etwas enthält, ist Luft, die wie ein
Fehler aussieht.

#### Und seit 5.2.0.6 sieht sie auch nicht mehr aus wie ein Eingabefeld

Eine Karte war es zwar, aber gezeichnet war sie als **flache Fläche**
(`surface2`) mit dünnem Rahmen und einem Namen in Beschriftungsfarbe
(`textMuted`) — genau das Bild, das in jeder Oberfläche ein *Textfeld*
ist. Drei Dinge ändern das, alle mit vorhandenen Bausteinen:

* **Der Kartenverlauf.** `tone = "plain"` statt `tone = "flat"`: der
  Verlauf `cardTop → cardBottom` mit der 1-px-Oberkante, mit dem jede
  andere Fläche des Addons gezeichnet ist.
* **Der Name in Lesefarbe.** `textNormal` statt `textMuted`, und
  `sansMedium` statt `sans`. Was hier zählt, ist der Boss, nicht die
  Karte.
* **Das Kennzeichen als Pille** (`WeintCodex.Chip`) statt als frei
  schwebende Versalie. Ihre Breite wird **gerechnet** und nicht
  gemessen (rund 1,15 em je Zeichen, weil gesperrter Text hinter jedem
  Zeichen ein Leerzeichen trägt) — eine Pille, die im Spiel breiter
  wäre als im Prüflauf, hinge über der Karte.

Der **ausgewählte** Boss trägt seit 5.2.0.6 `tone = "accent"`: den
violett getönten Verlauf mit Akzent-Oberkante und Akzentrand, dazu
weiterhin den Balken an der linken Kante. Er ist damit die **eine**
Akzentfläche der Ansicht, wie der Entwurf es vorsieht.

#### Und seit 5.2.0.7 auch nicht mehr wie ein breiter Knopf

Eine Zeile Text in einem Rahmen bleibt eine Zeile Text in einem
Rahmen, egal wie sie gefüllt ist. Drei Dinge machen daraus einen
Eintrag — und keines davon ist ein Bild:

* **Höhe und Zonen.** Die Nummer steht oben, der Name unten,
  dazwischen ist Luft. Ein Knopf hat keine Luft, ein Eintrag schon.
* **Der Sockel.** Die untere Zone läuft nach unten hin dunkler aus
  (`C.washDark`, 22 %). Der Name steht damit *auf* etwas, statt in
  einem Kasten zu schweben — das ist, in den Mitteln dieses Addons,
  was in den Vorlagen der dunkle Verlauf über dem Bossbild tut. Auf
  der ausgewählten Karte ist derselbe Sockel akzentfarben
  (`C.washAccentUp`): der Zustand färbt die Fläche, auf der der Name
  steht, nicht nur seinen Rahmen.
* **Der Name in der Serife** (`Fonts.display`, 14 px). Bosskarten
  tragen Namen, und Namen sind in diesem Addon Überschriften —
  dieselbe Schrift wie der Dungeonname darüber und der Bossname in
  der Detailkarte darunter. Die Grotesk daneben war die Schrift der
  Knöpfe. Auf der hohen Karte darf er in eine **zweite Zeile**
  umbrechen; die Spaltenrechnung bleibt trotzdem bei der Größe der
  engen Karte (`BOSS_FIT`), sonst kostete ein grösserer Name eine
  Rasterspalte.

Dazugekommen ist damit **kein** zweiter Rahmen, kein Schein und keine
zweite Akzentfarbe.

#### Die Kartenhöhe ist gerechnet wie die Spaltenzahl *(seit 5.2.0.7)*

`GridCardHeight(top, rowCount, headline, reserve, cardW)` wählt
absteigend, und der erste Wert, der passt, gewinnt:

| Höhe | Wann |
|---|---|
| `cardW × 0,26`, höchstens **80 px** | im breiten Fenster: eine Karte, die fünfmal so breit wie hoch ist, wäre wieder ein Band |
| **66 px** (`BOSS_H_TALL`) | der Regelfall |
| **46 px** (`BOSS_H_MED`) | wo die hohe Karte der Kontextkarte darunter nur noch einen Schlitz liesse — im kleinsten Fenster trifft das Scholomance (14 Bosse), Stratholme und Blackrock Depths |
| **34 px** (`BOSS_H_FLAT`) | Listen ohne Nummer *und* ohne Kennzeichen; die Karte hat dann gar keine Kopfzeile |

„Passt" heisst: unter dem Raster bleiben noch `CARD_ROOM` (168 px) für
die Kontextkarte. Das ist **nicht** dieselbe Zahl wie `MIN_DETAIL_H`
(120 px), unter der die Seite sich im Prüflauf selbst anzeigt — wären
es zwei Namen für eine Zahl, müsste jede Kartenhöhe am schlimmsten
Fall gemessen werden, und der schlimmste Fall ist Scholomance.

### Die Spaltenzahl ist gerechnet, nicht gesetzt

`GridLayout(width, longest)` in `modules/dungeonpages.lua` entscheidet
sie aus der **wirklichen** Breite und dem **längsten Namen der
gezeigten Liste**:

| Bedingung | Spalten |
|---|---|
| Karte ≥ 150 px **und** der längste Name passt ganz hinein | **3** |
| dasselbe, eine Stufe schmaler | **2** |
| sonst | **1**, volle Breite |

Drei Spalten sind das Ziel, aber eine Folge, keine Vorgabe: *Blackrock
Depths* hat Bosse mit 26 Zeichen; in 210 px stünden die nicht, sondern
endeten in einem abgeschnittenen Wort. Gerechnet wird mit derselben
Kennzahl wie überall in diesem Repository (0,60 em je Zeichen, siehe
`WeintCodex.Paragraph`), damit Spiel und Prüflauf dasselbe Raster
bauen.

Wächst das Fenster, rücken die Karten still nach (`PlaceGrid` →
`f._relayout`); **neu gezeichnet** wird die Seite nur, wenn die
Spaltenzahl wirklich kippt — denn nur dann ändert sich die Höhe des
Rasters und alles darunter.

### Der Dungeonkontext steht als Band, nicht als Satz

Bis 5.2.0.4 verteilte sich, was dieser Dungeon *ist*, auf vier
Flächen: eine Kennzahl rechts oben (*BOSSE 9*), ein Stufenchip
darunter, eine Faktenzeile links und der Themensatz. Die Kennzahl
stand dabei so weit von allem anderen entfernt, dass sie zu keiner
Auskunft mehr gehörte — und weil ihr Platz je nach Titelbreite
wechselte, gab es **drei** Rechnungen dafür, wo eine Zahl hingehört
(`HeadStatFits()`, seither entfallen).

5.2.0.5 zog das auf **eine Zeile** zusammen:

```
Tirisfal Glades  ·  Stufe 22 – 30  ·  5 Spieler  ·  9 Bosse  ·  Deine Stufe 30 · passt
```

Das war eine Ebene statt vier, aber es war ein **Satz**. Und ein Satz
wird gelesen, nicht überflogen: wer wissen will, ob seine Stufe passt,
sucht die Auskunft zwischen vier anderen heraus. Seit 5.2.0.6 trägt
jede Tatsache eine eigene Spalte — oben der **Wert** in Lesegrösse,
darunter die **Rubrik** als gesperrte Versalie:

```
Tirisfal Glades │ 22 – 30 │ 5       │ 9     │ Stufe 30
GEBIET          │ STUFEN  │ SPIELER │ BOSSE │ PASST
```

Das ist dieselbe Form wie die Kennzahlen im Seitenkopf der anderen
Seiten (`WeintCodex.PageHead`, `stats`) — nur von links nach rechts
gelesen statt von rechts nach links gesetzt, weil es hier fünf sind
und keine zwei. Getrennt wird mit einer Haarlinie und nicht mit einem
Kasten: fünf umrandete Kacheln wären fünf Bedienelemente, und bedienen
lässt sich hier nichts.

**Wie viele Zellen in eine Zeile passen, ist gerechnet** — dieselbe
Regel wie beim Bossraster darüber. Jede Zelle ist so breit wie ihr
breiterer der beiden Texte (Wert bei 0,60 em je Zeichen, die gesperrte
Rubrik bei rund 1,15 em); was nicht mehr in die Zeile passt, fällt in
die nächste. Eine feste Spaltenzahl gibt es nicht, und abgeschnitten
wird nichts. Beim kleinsten Fenster mit offenem Detailbereich bleiben
dem Band 188 px — dort stehen zwei Zellen je Zeile.

Die Kennzeichnung darüber ist auf **ein Wort** zusammengezogen
(`CLASSIC` / `FOREVER`). Das Gebiet stand dort bis 5.2.0.4 gesperrt und
versal mit drin; *„D U N G E O N · T I R I S F A L  G L A D E S"* ist
rund 300 px breit und lief bei offenem Detailbereich aus dem Kopf
heraus. Als Tatsache steht es jetzt im Band.

Die Bosszahl kennt dort fünf Formulierungen, und keine davon ist eine
`0`:

| Bestand | Im Band |
|---|---|
| Liste vollständig | `9` / `BOSSE` |
| Liste unvollständig | `4 / 9` / `BOSSE BENANNT` |
| nur die Anzahl | `9` / `KÄMPFE · NAMEN OFFEN` |
| Widerspruch | `—` / `QUELLEN WIDERSPRECHEN SICH` |
| nichts | `—` / `BOSSE UNBEKANNT` |

Der Geviertstrich ist dabei **keine gemessene Null**: er steht für
„nicht bekannt", und die Rubrik darunter sagt, warum.

Die Stufenzelle ist die einzige, die von der eigenen Figur abhängt,
und sie färbt **beide** Zeilen (`Stufe 30` über `PASST` in Grün, über
`ZU NIEDRIG` in Warnfarbe). Nennt der Client keine Stufe, **fehlt die
Zelle ganz** — nicht „passt nicht", und nicht „Stufe 0".

Die Rubrik über dem Raster heisst deshalb schlicht `BOSSE` — *„BOSSE ·
9"* wäre dieselbe Zahl ein zweites Mal auf derselben Seite.

### Der Detailbereich rechts, wo er passt

Bis 5.2.0.2 blieb der Detailbereich rechts auf dieser Seite immer zu.
Seit 5.2.0.3 zeigt sie ihn, für dasselbe einheitliche Bild wie die
Schlachtzugseite (`WeintCodex.Navigation.SetInspector`): Kennzahlen
(Gebiet, Stufe, Spieler, Bosse, **Herkunft**) und, wo eine Quelle
vorliegt, eine dauerhaft sichtbare *Woher die Bossliste stammt*-Karte
mit Begründung.

**Die Herkunft steht seit 5.2.0.6 als Kennzahl**, nicht nur als
Absatz: `HERKUNFT · Aus Classic` in der Kennzahlenliste, die Quelle
und der `Why()`-Satz darunter. Dort steht der **Vorsatz allein**
(`Sources.Prefix()`, neu) und nicht das ganze `Sources.Label()` —
Kennzahlenzeilen brechen nicht um (`InspectorRows` in
`core/navigation.lua`), und eine lange Quellenangabe liefe über die
Beschriftung daneben. Dass der Absatz darunter die Quelle nennt und
die Kennzahl die Art, ist keine Wiederholung, sondern die Trennung von
*was für eine Art Beleg* und *welcher Beleg*.

**Die Kennzahlen sind dieselben wie im Tatsachenband der Kopfkarte,
und das ist Absicht.** Das Band beantwortet *„was ist das hier"*,
während man liest; der Detailbereich bleibt stehen, während man durch
die Bosse klickt. Die Herkunft führt nur er — sie ist keine Tatsache
über den Dungeon, sondern eine über die Liste.

**Das ist kein bedingungsloser Rückbau auf das Vier-Flächen-Layout vor
5.2.0.0.** Der Detailbereich beansprucht 420 px (`DETAIL_W` 372 +
`DETAIL_GAP` 16 + `PAD_X` 32); von den 716 px Inhaltsbreite beim
kleinsten Fenster bleiben dann 296 px. `DrawDungeon` zeichnet deshalb
zuerst **mit** Bereich, misst sich selbst und zeichnet bei Bedarf noch
einmal in voller Breite. **Drei** Dinge entscheiden das, alle
gerechnet:

1. **Sie passt nicht.** Viele Bosse, viele Flügelreiter — dann bliebe
   der Kontextkarte nicht einmal `MIN_DETAIL_H` (120 px). Gemessen
   wird mit derselben Rechnung, mit der `load_test.lua` das Budget
   prüft (`PageHeight()` gegen `PageBudget()`), damit hier kein Fall
   entsteht, den der Prüflauf nicht ohnehin durchspielt.
2. **Das Raster wäre keines mehr** *(seit 5.2.0.5)*. In 232 px steht
   eine Karte je Zeile, und eine Spalte ist keine Übersicht, sondern
   eine Liste. Käme die Seite in voller Breite auf mehr als eine
   Spalte, ist die Übersicht den Bereich wert — seine Auskünfte trägt
   dann die Kontextkarte im Seitenkörper (`SourceBody`), es geht also
   keine verloren. Im voreingestellten Fenster (1500 px) greift das
   nicht: dort bleiben dem Inhalt auch mit Bereich 552 px, und das
   sind drei Spalten.
3. **Er hätte nichts zu zeigen** *(seit 5.2.0.5)*. `SetInspector`
   zeigt nichts, wenn die Blockliste leer ist — die Seite räumte ihm
   die 420 px aber trotzdem ein. Für die Dungeons ohne Bestand und
   ohne Herkunft war das die halbe Seite für nichts.

Welche Dungeons zurückfallen, ist damit kein fester Name im Code,
sondern eine Folge des tatsächlichen Bestands: kommt ein Boss dazu
oder ändert sich ein Flügel, entscheidet die nächste Zeichnung neu.

Damit die Seite bei offenem Detailbereich mit der richtigen (schmalen)
Breite rechnet, bevor irgendetwas Pixel zählt, liest `MinContentWidth`
ein `inspectorShown`-Flag, das `DrawDungeonAt` vor jeder Zeichnung
setzt. Die Client-Attrappe kennt `SetPoint` nicht und kann die
Schmälerung des Inhaltsbereichs deshalb nicht selbst nachvollziehen
(anders als im Spiel, wo `WeintCodex.SetDetailShown` sie sofort
anwendet) — `load_test.lua` setzt die Breite der Attrappe deshalb
direkt auf die detailbereich-bewusste Zahl.

### Die Herkunft steht in jedem Zustand genau einmal sichtbar

Ist der Detailbereich offen, steht sie dort. Steht die Seite in voller
Breite, trägt sie die Kontextkarte als **Fusszeile** unter beiden
Spalten (`SourceFooter` in `modules/dungeonpages.lua`) — die Rubrik
`QUELLE` **neben** der Quelle und der `Why()`-Satz darunter, zwei
Zeilen unter einer Haarlinie.
Zweimal derselbe Absatz nebeneinander wäre keine Betonung; keinmal
wäre der Zustand vor 5.2.0.3, in dem die Begründung nur im Tooltip
eines Vorsatzes stand, den niemand findet, der nicht ohnehin vermutet,
dass da einer ist.

Bis 5.2.0.5 waren es dort zwei Zwischentitel und zwei Absätze — die
grösste zusammenhängende Textfläche der Seite für die **nachrangigste**
Auskunft, die sie hat. Der Hinweis auf den klassischen Dungeon ist
dabei in die Spalte *Besonderheiten* gewandert, wo er als eine Zeile
unter anderen steht statt als eigener Abschnitt.

**Dieselbe Regel gilt seit 5.2.0.6 für die Vollständigkeitszeile**
(*„14 Kämpfe sind bekannt, ihre Reihenfolge nicht"*): ohne
ausgewählten Boss trägt sie die Spalte *Besonderheiten*, mit
ausgewähltem Boss gibt es diese Spalte nicht — dann steht sie unter
dem Raster (`DrawBosses`, `bossOpen`). In jedem Zustand genau einmal.

Vier Zustände des Bossabschnitts, keiner davon eine leere Liste:

| Bestand | Bossabschnitt |
|---|---|
| Namen liegen vor | das Kartenraster; darunter ggf. „7 Kämpfe sind bekannt, ihre Reihenfolge nicht" |
| nur die Anzahl (derzeit keiner; City of Dalaran bis 6.9.0.6) | so viele **leere Karten** mit `?`, darunter die bisher benannten |
| Widerspruch (Blackmaw Hold) | kein Bestand, der Widerspruch als Absatz, Vorsatz „Quellen widersprechen sich" |
| nichts | ein Absatz, der sagt, dass nichts veröffentlicht ist |

### Die Spalte läuft nicht über, und die Seite auch nicht

Neunundzwanzig Instanzen mit Stufenzeile wären **1334 px** in einer
Spalte von **716** (kleinstes zulässiges Fenster). **Stufenabschnitte**
(`DungeonData.Brackets()`) lösen das: genau einer ist offen, fünf
Abschnitte, 4 – 7 Instanzen je Abschnitt. Gemessener schlimmster
Fall: **642 von 716 px**, 74 px frei — seit die Bosse nicht mehr in
der Spalte stehen, für jeden Dungeon gleich.

Die Seite hat ihr eigenes Budget (`DungeonPages.PageBudget()`), und
drei Dinge halten sie darunter:

* **Flügel** (`DungeonData.Wings()`) fassen die Kämpfe grosser
  Instanzen; die Bosszeile zeigt einen zur Zeit. Sie sind **keine
  Erfindung des Addons**: Scarlet Monastery, Dire Maul und Stratholme
  haben im Spiel getrennte Eingänge, Blackrock Depths läuft jede Gruppe
  in Abschnitten.
* **Texthöhen werden geschätzt, nicht gemessen** (`WeintCodex.Paragraph`
  in `core/ui.lua`): Zeichen je Zeile bei der schmalsten Breite, im
  Spiel und im Prüflauf gleich. Der Client der Attrappe misst jede
  Zeile mit 12 px — eine Seite, die damit rechnete, wäre im Prüflauf
  kürzer als im Spiel.
* **Die Kontextkarte rollt**, wenn ihr Inhalt nicht passt. Sie ist die
  eine Fläche der Seite, die das darf, und sie tut es nur, wenn der Bot
  mehr geschickt hat, als das Fenster zeigt. Gekürzt wird nichts.
* **Das Raster ist gedeckelt, ohne gekürzt zu werden.** Seine Höhe
  hängt an der Spaltenzahl, und die hängt an der Breite — fällt sie,
  fällt die Seite in die volle Breite zurück (siehe oben), wo drei
  Spalten aus vierzehn Bossen fünf Zeilen machen statt vierzehn.

`load_test.lua` setzt den Inhaltsbereich auf die Breite des kleinsten
Fensters **mit offenem Detailbereich** (716 px `ContentBudgetWidth()`
minus die 420 px, die der Detailbereich braucht — siehe oben), zeichnet
**jede** Instanz in **jedem** Flügel und **jeden** Boss, misst die
Seite gegen das Budget, klickt den Aufklappweg der Spalte durch und
prüft, dass eine Bosskarte mit dreissig Tipps das Fenster genau füllt
und keinen Pixel darüber hinausläuft. Gemessener schlimmster Fall,
unverändert seit 5.2.0.5 und auch nach dem Umbau von 5.2.0.6:
**716 von 716 px** — die Kontextkarte füllt bis zum Rand und rollt,
das ist der vorgesehene und kein Fehlerfall. Beim kleinsten zulässigen
Fenster fällt dabei **jeder** Dungeon mit Bossliste in die volle
Breite (Grund 2 oben) und bekommt dort drei Spalten.

**Welche Dungeons beim voreingestellten Fenster (1500 px) den
Detailbereich behalten, sagt dieser Lauf nicht.** Er setzt nur die
Breite des Inhaltsbereichs; die Attrappe kennt `SetPoint` nicht und
schmälert ihn nicht selbst, und seine Höhe bleibt die des kleinsten
Fensters. Eine Liste von Namen an dieser Stelle wäre also eine
Behauptung über einen Fall, den der Prüflauf gar nicht durchspielt —
bis 5.2.0.5 stand hier eine. Die Regel steht im Code und ist
gerechnet: je mehr Bosse, Flügel und Zeilen im Tatsachenband, desto
eher fällt die Seite in die volle Breite, und die Kopfkarte von
5.2.0.6 verschiebt diese Grenze nach oben. Welche Dungeons es trifft,
entscheidet die nächste Zeichnung neu.

### Ein Flügel darf keinen Boss verlieren

Die Bosszeile zeigt immer nur **einen** Flügel. Ein Boss ohne
Flügelangabe in einer Instanz, die Flügel hat, wäre in der Oberfläche
**nirgends** zu sehen — lautlos. `data_test.lua` prüft deshalb, dass die
Flügel zusammen jeden Boss der Instanz fassen.

### Die eigene Stufe

`DungeonData.FitsLevel(dungeon, level)` beantwortet „passt das zu
mir?" — und liefert **`nil`**, wenn der Client keine Stufe genannt
hat. `nil` ist nicht `false`: „passt nicht" wäre eine Behauptung über
eine Stufe, die niemand kennt. Im Kopf stehen deshalb drei Zustände
(`passt`, `zu niedrig`, `darüber`) — und ohne Stufe vom Client steht
dort **nichts**, nicht „Stufe 0".

## Die Rollen

`data/roles.lua` ist die gemeinsame Quelle für Tank, Heiler und
Schadensausteiler; `modules/rolepanel.lua` ist die gemeinsame
Darstellung, von Dungeon- und Schlachtzugseite benutzt. Die
Schlachtzugseite zeichnet Karten (`Card`, `BossCards`) und
Detailblöcke (`InstanceBlocks`, `BossBlocks`); die Dungeonseite
zeichnet Zeilen in ihre Detailkarte (`Roster`, `BossRoleRows`). Beide
lesen dieselben drei Bestände.

**Der ganze Zweck ist, drei Bestände auseinanderzuhalten.** Sie
beantworten drei verschiedene Fragen und sind unterschiedlich
gesichert:

| Frage | Antwort | Quelle |
|---|---|---|
| Welcher Baum trägt welche Rolle? | vollständig bekannt | `data/specs.lua` |
| Wie viele Plätze hat eine Rolle? | Fünfergruppe: 1/1/3. Schlachtzug: **nicht bekannt** | `Roles.Frame(size)` |
| Was tut die Rolle an diesem Boss? | für **keinen** Kampf bekannt | nur `WCIMPORT:BOSS` |

`Roles.Frame(10)` liefert `nil`. Wie viele Tanks Barrow Deeps braucht,
entscheiden seine Bosse — und deren Mechaniken sind nicht
veröffentlicht. „2 Tanks, 3 Heiler" wäre eine Zahl aus einem anderen
Spiel.

### „Wilder Kampf" steht unter beiden Rollen

Der Feral-Baum trägt in `data/specs.lua` absichtlich **keine** Rolle:
dieselben Talente tragen Katze und Bär, und welche davon jemand gerade
ist, entscheidet die Gestalt. `Roles.Specs("tank")` und
`Roles.Specs("dps")` führen ihn deshalb **beide** auf, mit dem Zusatz
„je nach Gestalt". Ihn nur bei den Schadensausteilern zu führen wäre
ein Vorwurf an jeden Bärtank; ihn wegzulassen wäre eine Lücke.

### Die Tipps kommen vom Bot, oder gar nicht

`SavedData.bossData[<Bossname>]` trägt je Boss bis zu drei Listen —
`tank`, `healer`, `dps`. Das ist der **einzige** Bestand an
Rollenhinweisen, den dieses Addon hat; das Format gibt es seit jeher
(`ParseBossImport` in `modules/sync.lua`), sichtbar wird es mit den
Bosslisten.

Vier Zustände, vier Texte:

| Zustand | Was dasteht |
|---|---|
| `bossguides.tips` fehlt | „gildeninterne Taktiknotizen … gesperrt" |
| nie etwas importiert | „Zu *Boss* liegt nichts vor" + woher etwas käme |
| Boss bekannt, Rolle leer | „Der Bot hat zu dieser Rolle nichts geliefert" |
| Tipps vorhanden | die Tipps |

### Schlachtzug: die Seite ist gedeckelt, der Detailbereich nicht

`RolePanel.BossCards` (Schlachtzugseite) zeigt je Rolle höchstens
**zwei** Tipps und kürzt jeden auf 120 Zeichen. Beides ist eine
Deckelung gegen dieselbe Gefahr: wie lang ein Tipp ist, entscheidet der
Bot, und neben dem Detailbereich ist der Inhaltsbereich beim kleinsten
Fenster eine 212 px schmale Spalte.

Gekürzt wird mit `WeintCodex.Truncate`, also **zeichenweise**: ein
Umlaut, den man in der Mitte zerschneidet, wird im Spiel zu einem
leeren Kästchen. Verloren geht dabei nichts, und die Karte sagt auch,
was fehlt. Der Detailbereich zeigt alle Tipps ungekürzt und rollt.

### Dungeon: die Detailkarte rollt, gekürzt wird nichts

`RolePanel.BossRoleRows` (Dungeonseite) zeigt **alle** Tipps
ungekürzt — die Kontextkarte ist ein Bildlauffeld und nimmt bei Bedarf
den Platz bis zum Fensterrand. Liegt zu einem Boss **nichts** vor,
steht das **einmal** da (mit der Auskunft, woher etwas käme), nicht
dreimal untereinander; erst wenn der Bot etwas geliefert hat, bekommt
jede Rolle ihre Zeile — auch die, zu der er nichts gesagt hat.

Allgemeinplätze stehen hier nicht. „Tank: dreh den Boss vom Raid weg"
wäre billig zu haben, passte zu jedem Spiel und zu keinem Kampf in
Forever.

### Farben

Tank ist blau, Heiler grün, Schaden rot — das sind **keine neuen**
Bedeutungsfarben. `modules/signup.lua` färbt die Anmeldeliste seit
jeher so; `Roles.Tone()` ist nur die eine Stelle, an der es jetzt
steht, damit es nicht an zweien halb steht. Der violette Akzent bleibt
unangetastet (siehe `core/ui.lua`).

## Beute und Quests *(seit 6.5.0.0)*

> Die vollständige Beute aller Instanzen, Rufe, PvP und Sets mit
> Wunschliste steht seit dem Beutebuch auf einer eigenen Seite „Beute“
> (`modules/lootbook.lua`, `data/loot.lua`, erzeugt;
> `docs/systems/character.md`, Abschnitt *Beute*). Das Journal hier bleibt
> die Beute **am Boss** auf der Dungeonseite.

`data/dungeon_journal.lua` (`WeintCodex.DungeonJournal`) trägt für die
Dungeons, zu denen Beta-Berichte vorliegen, die **Beute je Boss** und die
**Quests je Dungeon**. Bis 6.9.0.5 waren es sieben (Hall of Thanes,
Ragefire Chasm, Wailing Caverns, Ruins of Lordaeron, The Deadmines,
Shadowfang Keep, Blackfathom Deeps; 153 Gegenstände, 50 Quests).

**6.9.0.6: abgeglichen mit dem Addon „Dungeon Journal“ 1.4.2** (Exehn),
das dieselben Berichte sammelt – jetzt **13 Dungeons, 277 Gegenstände,
80 Quests, 55 Orte**. Neu: The Stockade, Gnomeregan, Razorfen Kraul,
Scarlet Monastery (nur der Friedhof), Excavation Site, City of Dalaran
(nur zwei bekannte Gegenstände, keine Quest); Beute von Gegnern
unterwegs in The Deadmines, Wailing Caverns, Shadowfang Keep und
Blackfathom Deeps (`others`); in Razorfen Kraul die seltenen Spawns
Blind Hunter und Earthcaller Halmgar (`others`, sie fehlen der
Classic-Bossliste). Übernommen sind nur Fakten – Nummern, Stufen,
Erfahrung, Orte und die Namen aus dem Spiel; die deutschen Texte sind
eigene. **Nicht übernommen:** Erfahrung, die das Addon selbst als
Classic-Wert kennzeichnet (dort steht keine Angabe statt einer alten
Zahl); fünf Quests der Excavation Site ohne Questnummer; die
Stufenbereiche des Addons (Hall of Thanes 13–20 statt 13–18, Ruins of
Lordaeron 15–22 statt 15–20 …) – zwei Community-Angaben ohne Beleg, welche
stimmt. Korrigiert: bei „Old Ironforge Incursion“ und „Knowledge in the
Deeps“ war der genannte Gegenstand kein Startgegenstand (die Karte
beginnt die Reihe davor, das Manuskript ist das Questziel); „The Wrath
of Rath'mael“ gibt in der Beta beobachtet keine Erfahrung (Hinweis, kein
`xp = 0` – eine Null wäre eine Messung, die der Test nicht annimmt).
*What's Training?* (Fassung 11.0.0-beta10) brachte für `data/trainer.lua`
keine Änderung.

**15.10.2026: abgeglichen mit dem Addon „Dungeon Journal“ 1.6.3** – von
Hand, nur Fakten wie bei 1.4.2. Neu: **20 Quests** – die ersten acht der
City of Dalaran (Allianz: A Green Sample, Power Overwhelming, Starving
Arcane, Heart of Disruption; Horde: Heart of Disruption, The Grave Knight,
Opportunistic Education, Source of Power), sechs der Excavation Site, die
jetzt Nummern tragen, Gnome Improvement / Nogg's Ring Redo (Gnomeregan),
Final Passage und Past Due (Scharlachrotes Kloster), dazu die Paladinquest
„The Test of Righteousness“ (1806) in The Deadmines, Shadowfang Keep und
Blackfathom Deeps und „The Orb of Soran'ruk“ auch in Blackfathom Deeps.
Vier bekannte Quests haben eine Belohnung mehr (Forever-Gegenstände 270036,
270047, 274078; Goblin Transponder). **168 Gegenstände**: 119 an Bossen –
meist Pläne, Muster und Baupläne aus dem gemeinsamen Topf, den Wowhead
Forever je Boss verzeichnet, dazu die Stockade-Beute (Demolition Girdle,
Repurposed Rack, Graverobber's Shovel, Boneslicer), Twilight Maul,
Treacherous Treads, Cursed Murloc Eye, Grubbis' Gürtel und Schild,
Thermaplugg Medal of Honor, Roogug und Aggem in Razorfen Kraul, Worgpelt
Leggings –, Arcanist Doan als eigene Liste (vorher nur Classic), 20 am
Fel Steed und 23 von Gegnern unterwegs (Razorfen Kraul, Ruins of
Lordaeron, The Deadmines, Kloster). Eingänge der City of Dalaran, der
Excavation Site und der Ruins of Lordaeron (`J.HAND_ENTRANCES`, füllt nur
Lücken des erzeugten `J.ENTRANCES`). Orte der neuen Questgeber in
`J.PLACES`. **Nicht übernommen:** Erfahrung – das Addon führt jetzt
Client-Cache-Werte, rund ein Viertel der bisher beobachteten (Red Silk
Bandanas 1250 statt 4688); zwei Maßstäbe, keiner belegt, also bleibt es
beim alten, und neue Quests stehen ohne Erfahrung da. Gegenstände ohne
Nummer (in Dalaran neun; die Nummern dort kennt nur der ForeverGuide-
Abgleich). Die sechs geteilten Lederhelme (eigene Gruppe „geteilte Beute“
im Addon, hier kein Begriff dafür). Boss-Stufen (kein Feld). Belohnungen
von Opportunistic Education (nur Nummern, keine Namen). **Widersprüche,
stehen gelassen:** „An Unholy Alliance“ 6521 steht dort in Razorfen Kraul,
im ForeverGuide-Abgleich in Razorfen Downs; der Eingang der Hall of Thanes
liegt dort bei 43,5; 52,0, im Abgleich bei 31,8; 46,4. Bosslisten: nichts
Neues seit 1.6.2 (Dalaran schon in 6.28.1.0).

**1.0.7.0 – Abgleich vom 15.11.2026** (Naowh Forever 1.2.33):
`import_naowh.py` und `import_naowh_prof.py` neu gelaufen. Neu u. a. die
Beute der Shaper's Terrace und weitere Bosse, 153 Questzeilen mehr, ein
Kräuterfundort (Demonsage). Bosslisten unverändert. Lehrer: mit Naowhs
„Training“ verglichen (Client-Build 1.60.1.70888) – keine Stufe weicht ab;
Unterschiede nur bei Preisen der Priester-Rassenzauber (Naowh rund ein
Zehntel, nicht übernommen, ungeklärt), bei 45 Zaubern, die Naowh als „über
eine Quest gelernt“ führt (bei uns nicht im Bestand), und bei Fertigkeiten
und Tierausbildung, die Naowh anderswo führt.

**1.0.6.1 – Abgleich vom 13.11.2026** (Naowh Forever: Dungeon Journal
1.2.30, Daten vom 13.11., Client-Build 1.60.1.70938; „Dungeon Journal“
von Exehn 2.0.4). `import_naowh.py` neu gelaufen: 1747 Beutezeilen, 1089
mit Dropchance, nur noch 45 Gegenstände „noch nicht im Spiel“ (vorher
gut 700), Beute der Drowned City, von Krol'dok Stronghold, Alcaz Island
Prison und Blackmaw Hold. Der Import behält Namen, Platz und Qualität aus
der vorigen Fassung der erzeugten Datei, wo die neue Quelle keinen mehr
liefert (was früher „noch nicht im Spiel“ war, trug seinen Namen von
dort). **Bosslisten von Hand**, nur was beide Sammlungen übereinstimmend
nennen: Krol'dok Stronghold sechs (vorher leer), Alcaz Island Prison
fünf (vorher einer), Blackmaw Hold acht (vorher umstritten und leer),
Drowned City plus Primeval Elemental und der seltene Umbra. **Nicht
übernommen** (nur eine Quelle): Kroog (Krol'dok), Gortek the Apprentice
und Tunnelweb Matriarch (Blackmaw Hold), sechs weitere Namen für
Shaper's Terrace; Stufenbereiche und Boss-Stufen des Dungeon Journal;
dessen Quests, Routen und Bilder (nicht verglichen). Zusätzliche Gegner
alter Dungeons, die nur Naowh als Boss führt (Untere Schwarzfelsspitze,
Zul'Farrak …), bleiben wie bisher unter „weitere Beute“.

**Bilder vollständig (1.0.6.1).** Die letzten 37 Bossbilder und vier
Kopfbilder (Krol'dok Stronghold, Alcaz Island Prison, Blackmaw Hold,
Shaper's Terrace; dazu Scharlachrotes Kloster ab der Bibliothek, Drowned
City, Highland Horror) – jeder Dungeon hat ein Kopfbild, jeder der 252
Bosse ein Bild. Die Originale sind hochkant oder quadratisch; der
Ausschnitt nimmt die ganze Breite und sitzt auf dem Kopf (`JOBS` in
`make_artwork.py`). **Beute von Hand** (`data/dungeon_journal.lua`), wo
Naowh keine führt: Blazeroar und die vier Bosse von Shaper's Terrace
(Dungeon Journal 2.0.4, von Spielern gesehen). Seite „Beute“
(`data/loot.lua`) aus AtlasLootClassic v1.3.8 neu erzeugt: neu darin die
Drowned City. `make_boss_npcs.py` behält Nummern der vorigen Fassung.
**Weiter ohne Beute** (keine Quelle nennt welche oder nur als Classic-
Bestand der Seite „Beute“): Mana Wraith, Theldren, Blood Steward of
Kirtonos, Fras Siabi, Crimson Hammersmith, Jarien and Sothos.

**1.4.0.0 (27.10.2026): abgeglichen mit „Naowh Forever: Dungeon Journal“
1.1.47** (Daten vom 21.10.2026, Client-Build 1.60.1.70532) – erzeugt wie der
ForeverGuide-Abgleich: `.github/scripts/import_naowh.py <Ordner>` liest die
Datendateien über `nf_dump.lua` in leerer Umgebung, den eigenen Bestand über
`journal_dump.lua` (Journal + ForeverGuide, vor diesem Abgleich), schreibt
`data/dungeon_journal_nf.lua` und druckt einen Bericht. Keine Lizenz genannt –
übernommen sind nur Fakten; die Tipps des Addons (eigene Sätze) nicht.
Herkunft der Daten dort: Beute/Dropchancen von Wowhead Forever und wowsrc.com,
Bosse/Stufen/Encounter aus den Clienttabellen (wago.tools). Im Spiel: `community`.

* **Beute mit Dropchance** (`J.NF_LOOT`, `chance` in ganzen Prozent; keine Zahl
  = unbekannt, nie 0 %): 1408 Zeilen, 1115 mit Chance. Bei Bossen aus Classic
  zählt die Quelle Kills aus Classic Era und Forever zusammen – die
  Herkunftszeile sagt das („alte Bosse zusammen mit Classic“).
  `J.MergeNaowh`: Beute des Journals bleibt und bekommt nur Chancen (fehlende
  Gegenstände angehängt, `nf = true`); **Beute aus Classic wird ersetzt**
  (`J.LOOT_KIND = "nf"`, `J.NF_SOURCE`) – bis auf 7 Bosse, die der Abgleich
  nicht kennt. Zeilen des Abgleichs dürfen ohne Namen/Platz/Qualität stehen
  (der Client nennt sie, bis dahin „lädt …“).
* **Weitere Beute** (`J.NF_OTHERS`): „Gegner unterwegs“ (nur, was keine Gruppe
  des Journals schon führt), seltene Gegner und Truhen ohne eigenen Boss
  (Spirestone-Gegner, Ring of Law läuft über `ring_of_law` mit `from`).
* **Noch nicht im Spiel** (`J.NOT_YET`, 718): der Server schickt diese
  Gegenstände nicht – die Zeile zeigte ewig „lädt …“; jetzt Name aus dem
  Bestand, Fragezeichen, rechts „noch nicht im Spiel“.
* **Stufe je Boss** (`J.BOSS_LEVEL`, 183 Bosse) unter dem Namen.
* **Fähigkeiten je Boss** (`J.BOSS_ABILITIES`, 206 Bosse): nur die Zaubernummern; Name und Beschreibung nennt der Client (`DungeonPages.AbilityText`), sonst keine Zeile. Das ist bewusst keine Taktik – die gibt es für Forever nicht belegt; Rollen-Anweisungen bleiben beim Bot.
* **Tipps je Boss** (`J.BOSS_TIPS`, `J.Tip`, seit 1.0.17.0 auf Wunsch des Spielers): aus Naowhs `Tips.lua` (MIT, von Hand gepflegt, Englisch), über die NPC-Nummer dem Boss zugeordnet, sonst über `data/boss_npcs.lua`, Sonderfälle in `TIP_ALIAS` (Arena der Blackrocktiefen je Zeile ein Gegner, Verek, Gyth, Schredder). Seltene Gegner ohne Eintrag und Onyxia bleiben draußen. Auf der Seite Abschnitt „Tipp“ vor „Fähigkeiten“, Zeile „Von Spielern gesammelt (englisch).“ Rollen-Anweisungen bleiben beim Bot.
* **Eingänge** der Drowned City und der Shaper's Terrace.
* **Bosslisten von Hand** (`data/dungeons.lua`): Drowned City fünf Gegner
  (270882–270886) statt der zwei der BlizzCon – „Zin'aka“ kommt darin nicht vor
  und ist gestrichen; Shaper's Terrace vier, Alcaz Island Prison einer
  (beide ohne NPC-Nummer, Dungeon geschlossen, `bossesComplete = false`);
  Highland Horror (Encounter 3644, nur zur Quest) und Mana Wraith (3312) als
  optionale Kämpfe zurück – Dalaran wieder neun; Lordaeron Captain ist ein
  seltener Elite.
* **Nicht übernommen:** Reihenfolge (das Addon listet in Ruins of Lordaeron
  Viktor vor Rath'mael, obwohl er erst nach Rath'mael beschworen wird),
  Schlachtzüge (Liste aus dem Beta-Client steht; Reihenfolge dort „die eines
  Erfolgs“; Onyxia nur mit Classic-Encounter – Onyxias Hort bleibt leer),
  Quests (Codex führt 328, das Addon rund 250; 16 fehlende wären ohne Ziel und
  Geber), Fähigkeiten als Zaubernummern, Bosspositionen auf eigenen
  Kartenbildern, Ruf/PvP, BiS. **Widerspruch, stehen gelassen:** Hyjal Summit
  „Sylvesteris Dusksong“ (Beta-Client hier) gegen „Sylvestris“ dort.

**6.14.0.0: abgeglichen mit dem Addon ForeverGuide 1.25.6** – erzeugt,
nicht von Hand: `.github/scripts/import_foreverguide.py <Ordner>` liest
dessen Datendateien in einer leeren Umgebung (`fg_dump.lua`), den eigenen
Bestand über `codex_dump.lua`, schreibt `data/dungeon_journal_fg.lua` und
druckt einen Bericht. ForeverGuide nennt keine Lizenz; übernommen sind,
wie beim Dungeon Journal, nur Fakten (Nummern, Stufen, Lagen,
Zuordnungen, englische Namen) – keine Texte, kein Code. Was es bringt:

* **Abgleich der Quests mit Naowh Forever (1.0.6.8):** `J.NF_QUESTS` in
  `data/dungeon_journal_nf.lua` – 46 Quests in 18 Dungeons, die dem Bestand
  fehlten (alle der vier neuen Dungeons). Die Liste des Addons (`Data/Quests.lua`)
  sagt nur, welche Quest zu welchem Dungeon gehört; Stufe, Seite, Geber und
  Abgabe liest `import_naowh.py` aus `data/questdb.lua`. Eingemischt in
  `J.MergeNaowh` wie die des ersten Abgleichs (`src = "fg"`, dazu `nf = true`).
  Nicht aufgenommen: was dem Namen nach schon da ist (andere Stufe derselben
  Reihe). Ohne Geber/Abgabe bleibt, was der Bestand nicht kennt – etwa
  „The Twin Bears“ (Blackmaw Hold).
* **266 Quests in 17 Dungeons** (Blackrock-Tiefen 40, Düsterbruch 36,
  Untere/Obere Schwarzfelsspitze je 37, Uldaman 29, Stratholme 16,
  Scholomance 12 …), dazu fehlende in Gnomeregan (9), Ruins of Lordaeron
  (4), Scarlet Monastery (5), Wailing Caverns (2), Blackfathom Deeps und
  Hall of Thanes (je 1). Herkunft `community` (`J.FG_SOURCE`, Questie-
  Datenbank für Forever). **Ohne Ziel**: das Journal schreibt seine Ziele
  selbst, abgeschrieben wird nicht. Geber und Abgabe als NPC
  (`giverNpc`/`turninNpc`) – die Seite schreibt „Name, Gebiet“ mit dem
  Gebiet aus dem Client, oder „Name, im Dungeon“: Questie legt NPCs, die
  drinnen stehen, auf den Eingang; eine Marke dort zeigte vor die Tür
  (87 Geber/Abgaben, ohne Ort). Klassenquests mit „Nur …“. Feste
  Belohnungen neben der Wahl („Dazu:“).
* **Vor- und Folgequest** (`J.CHAIN`, 178 Quests): „Vorher: „…““,
  „Danach: „…““ – nur Glieder mit Namen (`J.CHAIN_NAMES` für Quests
  außerhalb des Journals).
* **162 Orte** von Questgebern (`J.FG_PLACES`, wie `J.PLACES`).
* **22 Eingänge in 21 Dungeons** (`J.ENTRANCES`, Stratholme: Haupttor und
  Dienstboteneingang): Knopf „Eingang auf der Karte“ unter der Aufstellung.
* **Beute der alten Dungeons** an Bossen ohne Beute im Journal: 738
  Gegenstände, 91 weitere (Truhen, seltene Gegner, Begleiter wie Gyth) als
  „Weitere Beute“. **Herkunft `classic`** (`J.CLASSIC_LOOT_SOURCE`,
  `J.LOOT_KIND`): die Listen stammen aus Classic (foreverchanges.pro mit
  Dropraten von Classic-Wowhead), Forever hat die Beute überarbeitet – die
  Seite sagt das an jedem Boss. Keine Dropchance; Qualität aus den
  Clienttabellen, wo bekannt (45 ohne – der Client färbt selbst).
  Zuordnung über den Namen, dazu fest: „Ring of Law: …“ → Ring of Law,
  „Chest of The Seven“ → The Seven, Balnazzar → Grand Crusader Dathrohan,
  Eric und Olaf → The Lost Dwarves.
* **Nicht übernommen:** 11 Quests ohne Nummer (Excavation Site), 2 ohne
  Stufe, Dropchancen, Fähigkeiten der Bosse (Classic, für Forever nichts
  bestätigt), die Stufenbereiche (dieselben Classic-Werte wie hier).
  **Nur im Codex** (bleiben): 1740, 92753, 95646, 95772, 95809.
* **Nie ersetzt:** `J.MergeForeverGuide` mischt ein, was fehlt – eine
  Quest, ein Ort, eine Beute des Journals bleibt, auch wenn der Abgleich
  dieselbe Nummer bringt; zweimal einmischen ändert nichts (Prüflauf).
* **Beute erst bei Bedarf** (6.14.0.2): `J.CLASSIC_LOOT[dungeon]` und
  `J.CLASSIC_OTHERS[dungeon]` sind Funktionen (so schreibt sie der
  Generator); `J.Loot`, `J.Others` und `J.LootSource` bauen und mischen sie
  beim ersten Blick auf diesen Dungeon ein (`J.MergeClassic`,
  `J.EnsureClassic`), danach steht die Tabelle da. Als fertige Tabellen
  kostete die Beute beim Laden rund 160 KB. `data_test.lua` prüft, dass
  beim Laden nichts gebaut ist, und baut für seine Prüfung alles
  (`J.EnsureAllClassic`).

* **Herkunft `community`** (`J.SOURCE`), wie die Forever-Bosslisten:
  zusammengetragen aus öffentlichen Beta-Berichten, nicht aus dem
  Client. Die Beute mischt beobachtete Forever-Gegenstände mit aus
  Classic übernommenen Zuordnungen; welche welche ist, sagen die Berichte
  nicht je Gegenstand. Keine Dropchance, keine Werte – die nennt der
  Tooltip des Clients.
* **Namen vom Client, Rückfall englisch.** Gegenstandsname, Farbe und
  Bild fragt die Seite ab (`C_Item.GetItemInfo`, `GetItemIconByID`), die
  Questtitel über `C_QuestLog.GetTitleForQuestID`. Kennt der Client einen
  Gegenstand noch nicht, fordert sie ihn an und zieht bei
  `GET_ITEM_INFO_RECEIVED` nach. Die Texte (Geber, Ziel, Hinweis) sind
  deutsch; Orte mit belegtem deutschem Namen deutsch, NPC und Unterorte
  englisch.
* **Erfahrung ist beobachtet** (`xp`), keine Angabe des Clients – die
  Seite schreibt „EP (beobachtet)“.
* **Queststatus aus dem Client** *(6.9.0.7)*. Jede Questkachel sagt rechts
  oben, wo die Quest für dich steht – **Erledigt**
  (`C_QuestLog.IsQuestFlaggedCompleted`), **Abgabebereit** (`IsComplete`),
  **Im Questlog** (`GetLogIndexForQuestID`, ersatzweise `IsOnQuest`),
  **Fehlt noch**, **Ab Stufe N** (fehlt, aber noch zu niedrig) – mit einem
  Streifen links in derselben Farbe; neben der Rubrik „Quests“ die Summe
  („1 im Questlog · 2 erledigt · 1 fehlt noch“). Antwortet der Client auf
  eine der Fragen nicht, steht **kein** Status da und keine Summe:
  unbekannt ist nicht „fehlt“. Bei `QUEST_LOG_UPDATE`, `QUEST_ACCEPTED`,
  `QUEST_TURNED_IN`, `QUEST_REMOVED` und `PLAYER_LEVEL_UP` werden die
  sichtbaren Kacheln umgefärbt, nicht neu gezeichnet – die Seite springt
  nicht.
* **Zuordnung zu den eigenen Bossen.** Jede Beute hängt an einer
  Bosskennung aus `data/dungeons*.lua` (`data_test.lua` prüft das).
  Abweichungen: *The Baron* der Berichte ist unser *The Butcher*
  (`nameAlt`); *Sneed* gehört zum Kampf *Sneed's Shredder* (`from`);
  *Fel Steed / Shadow Charger* und *Arugal's Voidwalker* in Shadowfang
  Keep sind keine eigenen Bosse hier und stehen unter „Weitere Beute“
  (`others`).
* **Wo es steht.** Bosskarte: Abschnitt „Beute“ unter „Wo er steht“.
  Dungeonkarte ohne Boss: „Quests“ unter der Aufstellung – nur die
  eigene Fraktion und „beide“, die andere wird gezählt statt
  verschwiegen –, darunter „Weitere Beute“. Beides liegt in den Karten,
  die rollen dürfen (siehe *Nichts muss scrollen*); Umschalt+Klick auf
  einen Gegenstand legt den Link in den Chat.
* **Questgeber auf der Weltkarte** *(seit 6.5.1.0)*. `J.PLACES[questId]`
  = `{ map, x, y, who, item }` für 33 Quests; die Dungeonkarte zeigt
  darunter „Questgeber auf der Karte zeigen“ (bzw. „Fundort auf der
  Karte“, wenn die Quest mit einem Gegenstand beginnt). Ein Klick öffnet
  die Weltkarte auf der Zone und setzt eine **eigene** Marke
  (`modules/questmap.lua`, `WeintCodex.QuestMap`) – kein
  `C_Map.SetUserWaypoint`, das laut Beta-Berichten nicht verlässlich
  setzt. Die Marke hängt an der Fläche der Karte (`GetCanvas`), gleicht
  deren Zoom aus, zeigt sich nur auf ihrer Zone und geht per Rechtsklick
  weg. Kartennummern sind die von **Classic** (Westfalen 1436, nicht 52),
  die Lagen die aus Classic – Herkunft `community`, Tooltip sagt
  „unbestätigt“. Ohne Ort bleiben Geber im Dungeon, Quests aus Beute und
  *The Glowing Shard* (der Bericht nennt dort Falla Sagewind, die nicht
  die Geberin ist). `data_test.lua` prüft, dass jeder Ort an einer Quest
  des Journals hängt.
* **Karte vorn, Weg zurück** *(seit 6.5.1.2)*: Der Kartenknopf schließt
  den Codex (sonst lag die Karte dahinter); auf der Karte steht oben
  links „Zurück zum Codex“ (`QM.Back`), das die Karte schließt und den
  Codex auf derselben Seite öffnet. Nur wenn die Karte aus dem Codex
  kam; anders geschlossen, ist der Knopf weg.
* **Marke und Leiste** *(seit 6.6.0.1, Beta-Test „anfängermäßig“)*: Die
  Marke ist eine Stecknadel aus eigenen Grafiken (`media/ui/pin`, `dot`,
  `halo`) mit der Spitze auf dem Ort, pulsierendem Schein und
  Namensschild. „Zurück zum Codex“ ist eine Leiste oben mittig auf der
  Karte (Markenzeichen, Zone, Name, Knopf) – oben links lag der Knopf auf
  dem Kartenknopf des Spiels.
* **Die Weltkarte gehört dem Spiel** *(seit 6.6.0.1)*. WeintCodex ruft
  weder `WorldMapFrame:SetMapID` noch das Lua-`OpenWorldMap` noch
  `Show/HideUIPanel` für die Karte auf: die Kartennummer, die das Addon
  schreibt, lesen Blizzards Questmarken (`QuestDataProvider:RefreshAllData`)
  bei jeder Änderung der Questverfolgung, und im Kampf blockierte das Spiel
  dann `SetPassThroughButtons` (Beta-Test). Geöffnet wird nur über
  `C_Map.OpenWorldMap` (Ereignis `WORLD_MAP_OPEN`, die Karte stellt ihre
  Zone selbst ein), nie im Kampf; „Zurück zum Codex“ legt den Codex über
  die offene Karte. Fehlt `C_Map.OpenWorldMap`, steht die Marke bereit und
  der Spieler öffnet die Karte selbst. `load_test.lua` sucht nach solchen
  Aufrufen.
  **Berichtigt in 1.1.29.1** (Quelltext `Gethe/wow-ui-source`, Zweig
  `forever`): `WORLD_MAP_OPEN` ist ein `SynchronousEvent`, läuft also noch in
  unserem Aufruf – die Karte ist danach vermutlich verunreinigt (im Spiel
  nicht gemessen, `K.MapOpenedByUs` merkt es sich). Bleibt, weil sich eine
  fremde Zone anders nicht einstellen lässt. Wo keine Zone gewählt wird
  (Dungeon- und Raidkarte), öffnet `DM.AttachOpen` über einen Makroknopf den
  Kartenknopf des Spiels – das ist sauber.
* **Was an der Karte verunreinigt bleibt** *(1.1.29.1)*: nicht `mapID` (das
  nächste Öffnen mit M macht es sauber), sondern jede **Nadel**
  (`pin.owningMap`): sie wird beim Neuaufbau gelesen und im selben,
  verunreinigten Lauf neu beschrieben, bis zum Neuladen. Blockiert wird erst
  im Kampf. `QuestDataProvider` baut seine Nadeln bei jedem
  `Supertracking.OnChanged` neu, **auch bei geschlossener Karte**; das Ereignis
  dahinter (`SUPER_TRACKING_CHANGED`, `UniqueEvent`) kommt erst im nächsten
  Bild – darum gibt `ui/dungeonpos.lua` die Verfolgung zum Kampfbeginn nicht
  zurück, wenn `K.mapTaint` steht (`DP.LateRestore` nach dem Kampf).
* **Jede Quest eine Kachel** *(seit 6.5.1.1)*: Fläche `surface2`, Rand
  `borderStrong`, Luft dazwischen – ohne sie liefen die Quests als ein
  Textblock ineinander (Beta-Test). Der Kartenlink ist ein Knopf
  (`surface3`, Rand `accentDim`), keine Textzeile.
* **Kein Bild aus dem Spiel.** Die Vorlage brachte Bilder mit
  (Porträts, Dungeonbilder, Wappen) – Blizzard-Material bzw. davon
  abgeleitet, deshalb nicht übernommen (siehe *Bilder*).

## Was wo sitzt

| Datei | Aufgabe |
|---|---|
| `data/sources.lua` | Herkunftsmodell: `KINDS`, `IsValid/IsConfirmed/Label/Prefix/Why/Weaker` |
| `data/dungeons.lua` | Die neun von Forever + `All/Get/HasBosses/BossesComplete/OrderKnown/BossSource/BossCount/SummonableBosses/LevelRange/ZoneLabel/FitsLevel` |
| `data/dungeons_classic.lua` | Die zwanzig aus Classic + `AllClassic/AllInstances/IsLegacy/AllSummonable/Brackets/BracketIndexOf/Wings/BossesInWing` |
| `data/dungeon_journal.lua` | Beute je Boss und Quests je Dungeon (13 Dungeons seit 6.9.0.6), Orte der Questgeber (`PLACES`) + `Loot/Others/Quests/Has/Place` |
| `modules/questmap.lua` | Marke des Questgebers auf der Weltkarte: `Show/Place/Clear/MapName` |
| `data/roles.lua` | Rollenmodell: Labels, Farben, `Frame`, `Specs`, `Tips`, `HasTips` |
| `modules/rolepanel.lua` | Darstellung: `Card`/`BossCards`/`InstanceBlocks`/`BossBlocks` (Schlachtzug), `Roster`/`BossRoleRows` (Dungeon) |
| `modules/dungeonpages.lua` | Die Seite: Kopfkarte mit Tatsachenband, Bossraster, Kontextkarte, Spalte, Übersicht der beschwörbaren Bosse |
| `core/ui.lua` | `Paragraph`/`EstimateLines`: Fliesstext mit geschätzter Höhe |
| `core/navigation.lua` | Navigationseintrag `dungeons`, Listenspalte, anklickbare Gruppenköpfe, `Fits`/`SubNavHeadroom`/`SidebarButtons`/`ContentBudgetWidth` |
| `core/search.lua` | Alle 29 Instanzen und ihre Bosse im Suchindex |

`data/dungeons_classic.lua` lädt **nach** `data/dungeons.lua` (siehe
`WeintCodex.toc`): es hängt sich an dieselben Zugriffsfunktionen und
überschreibt `DungeonData.Get()`, damit eine klassische Kennung auch
gefunden wird. `data/sources.lua` lädt **vor** beiden und vor
`data/raids.lua`.

### Die Spalte links

Die Unternavigation führt **Stufenabschnitte** als anklickbare
Gruppenköpfe und darunter die Dungeons des offenen Abschnitts. Bosse
stehen **nicht** in ihr — anders als bei den Schlachtzügen, wo die
zweistufige Liste bleibt. Der Grund ist die Seite: sie hat ohne
Detailbereich die Breite für eine Bosszeile, und eine Liste, die man
ohnehin auf der Seite sieht, noch einmal links zu zeigen, war der
Grund für vier konkurrierende Flächen.

Ein anklickbarer Gruppenkopf ist **kein Eintrag**: er landet in
`sidebarGroups` und nicht in `sidebarItems`. Sonst verschöbe er jeden
Index, mit dem eine Seite ihren aktiven Eintrag markiert
(`ActivateIndex`), und die Markierung sässe eine Zeile daneben.

Die zweite Zeile eines Dungeoneintrags trägt **beides**: aus welchem
Spiel er ist und für welche Stufen er gedacht ist — *Forever · Stufe
13 – 18*, *Classic · Stufe 17 – 26*. Bis 5.2.0.3 stand die Herkunft
als gesperrtes Kennzeichen `FOREVER` rechts in der Zeile und nahm der
Beschriftung rund **70 der 176 px**; sichtbar war das als
abgeschnittener Name („Temple of Atal'Hakk…"). Der Name ist aber das,
wonach man in einer Liste von neunundzwanzig Dungeons sucht, und er
bekommt deshalb die ganze Breite. Siehe
`docs/architecture/overview.md`, Abschnitt *Die Unternavigation*.

Das Kennzeichen oben rechts auf einer Bosskarte sagt, was für
einer es ist:
**BESCHWÖREN** schlägt **OPTIONAL** schlägt **TIPPS**, weil „steht ohne
Zutun gar nicht da" die dringendere Auskunft ist.

### Die Navigationsspalte selbst

Sie ist unverändert bei **elf** Einträgen: 604 von 684 px beim
kleinsten Fenster, 80 px frei. Die klassischen Dungeons haben **keinen**
eigenen Navigationspunkt bekommen — sie sind Dungeons, und ein zweiter
Punkt hätte die Luft für den nächsten Bereich aufgebraucht. Siehe
`docs/architecture/overview.md`, Abschnitt *Nichts muss scrollen*.


## Update 01.12.2026 (1.0.12.1)

- **Bosse auf dem Lageplan vollständig:** `data/dungeonpingeo.lua`
  (`DungeonPinRoom`) für Alcaz, Dalaran und die Ausgrabungsstätte aus
  MapUtils 1.9.9 (GPL-3.0, nur Daten: Weltgrenzen seiner Karten in
  `instance_pos_data.lua`, Punkte in `instance_map_pins.lua`, umgerechnet wie
  `D4:InstanceArtWorld`; Gegenprobe an vier eingepassten Dungeons 10–35 yd).
  Shaper's Terrace und Hochland-Schrecken aus OneForAll 6.6.0
  (`Data/DungeonMaps.lua`): Leinwand-Yards − 17066,67 = Lageplan.
- **Verpassbare Dungeonquests** (`data/questmissable.lua`, erzeugt von
  `.github/scripts/import_questmissable.py` aus OneForAll/QuestieDB): Satz an
  der Quest, Status „Verpasst“ nur, wenn der Client die schließende Quest als
  erledigt meldet.
- **Schlüssel:** `steps` je Fraktion (OneForAll `Data/DungeonKeys.lua`),
  Titel und „erledigt“ vom Client.
- **Update_10_12 (1.1.2.0):** neu im Draft DBM (Core, Raids-Vanilla) und
  BigWigs (mit BigWigs_Forever) – beide All Rights Reserved; auf Wunsch des
  Besitzers („IDs und Zeiten übernehmen“) **nur Nummern**: Encounter-, NPC- und
  Zaubernummern sowie gemessene Sekunden der Raidkämpfe
  (`data/boss_timers_live.lua`, `data/raids.lua`), nie Code, Text oder Ton.
  Seit 1.1.3.0 Zeiten der Bossfähigkeiten aus (Stand 13.12.2026, doppelt
  hochgeladene Kämpfe nur einmal gezählt: 206 Dungeonbosse mit Zeiten, 33
  gemessen ohne feste Zeit)
  öffentlichen Kampfaufzeichnungen (Warcraft Logs Forever, nur Zahlen,
  `data/boss_timers_logs.lua`, erzeugt) – siehe `docs/systems/ui.md`,
  Abschnitt *Bosskämpfe*.
  ProfessionMaster (All Rights Reserved) nicht übernommen – das Teilen der
  Berufe macht `WCPR` selbst. Quest Item Cleaner liegt nicht mehr im Draft:
  `data/questitems.lua` bleibt auf dem alten Stand. ShortestPathForever 1.57.1:
  Geländekarten neu (`import_nav.py`). WhatsTraining_RecipeSources (MIT):
  siehe `docs/systems/character.md`, *Dritte Stimme für Lücken*.
- **Update_12_12 (1.1.11.3):** AtlasLoot 1.6.7 (Beute Hyjal/Barrow Deeps,
  „Boss noch unbekannt“ statt der englischen Sammelgruppe), ShortestPathForever
  1.59.1, MapUtils 1.10.39, Naowh 2.0.1 (Raidfähigkeiten als Vereinigung, weil
  Naowh nur noch die Auswahl von BigWigs_Forever führt), `parts` für Raidkämpfe
  ohne Hauptgegner (Time-Lost Battalion). Siehe CHANGELOG.
- **Update_13_12 (1.1.13.0):** QuestieDB 1.1.14 (Questbestand und Herkunft der
  Rezepte neu, u. a. Ruf-Quests von Barkskin Burrow am Hyjal), AtlasLoot 1.6.8
  (Beute Barrow Deeps/Onyxia), MapUtils 1.10.43 (Raidkarten: Kacheln aus der
  Minikarten-Tabelle, Punkte umgerechnet), Naowh 2.1.1 (Onyxia +1298428/1298437;
  Barkskin Burrow ohne Rufbelohnungen – nichts übernommen), DBM r842 (keine
  Zeiten geändert, nur `logsNeeded`). OneForAll 6.15, ShortestPath 1.59.2 und
  die übrigen Naowh-Module ändern an den erzeugten Dateien nichts.
- **Nicht übernommen** (Lizenz): DungeonNav (All Rights Reserved),
  Quest Item Cleaner (All Rights Reserved), ForeverDungeonJournal (keine
  Lizenz), Crafter's Journal (keine Lizenz); Naowhs Auktionspreis-Feed
  (`NaowhForever_AuctionData`, All Rights Reserved) bewusst nicht.
- **Update_14_12 (1.1.16.0):** OneForAll 6.16.0 (neu `Data/BossAbilities.lua`:
  Zaubernummern der Raidbosse aus ForeverDungeons, MIT – 42 Nummern bei 13
  Bossen als Vereinigung in `data/raids.lua`, vier gleichnamige Doppel bei
  demselben Boss weggelassen; Materialmengen nach dem Hotfix von Forever,
  189 Rezepte in `P.OFA_REAG`), MapUtils 1.10.49 (drei Zeichnungen von
  Santiago Reyes für Barrow Deeps, auf sreyesmaps.com unter
  `/mapas/las-cavernas-del-tumulo` veröffentlicht; Bosse jetzt auf drei Ebenen,
  `import_raidmaps.py` legt die Bosse der Ebenen ohne eigene Kacheln über ihre
  Grenzen auf die geteilten Kacheln), BigWigs_Forever 12.1.6 (Khalith: zwei
  Zeiten in `data/boss_timers_live.lua`, sonst nur Umbauten im Code), QuestieDB
  52ebcc9 (verpassbare Quests, nur Stand). Naowh 2.1.4: Dungeon Journal,
  Berufe- und Trainerdaten unverändert; neue Buff-Erinnerungen (Windzorn,
  Seelenstein, Begleiter füttern) sind Funktionen, keine Daten – nicht
  übernommen. AtlasLoot 1.6.9 nur die Fassungsnummer. ShortestPath 1.59.4 nur
  Code. DungeonNav 2.6.1 und ForeverDungeonJournal 3.0.9 (beide mit neuen
  Barrow-Deeps-Bildern) ohne Lizenz – nichts übernommen.
- **Update_15_12 (1.1.17.0):** DBM-Raids-Forever r844 (Amethrax mit festem
  Ablauf von 60,7 s, Elder Tangleclaw mit Totems, Khalith/Broodweaver Arrax;
  die feste Flut-Folge des Well of Sorrow vom Autor widerrufen – jetzt ein
  Fenster; alles in `data/boss_timers_live.lua`, nur Zahlen), AtlasLoot 1.7.0
  (Hyjal: Beute von „Boss noch unbekannt“ zu vier Bossen; PvP-Tafeln von Forever samt Darkspear Islands – fehlten bis dahin im Import, `PVP_FOREVER_DE`), ForeverGuide
  1.40.1 (vier Bosse mit Classic-Beute statt „Sonstige“; die neue Raidbeute je Boss deckt sich ganz mit AtlasLoot), QuestieDB 1.1.15
  (23 Quests für beide Fraktionen; neue Übersetzungen der Quelle, darunter
  halb englische NPC-Namen – übernommen, wie geliefert), OneForAll 6.16.1
  (Alchemie-Mengen). BigWigs_Forever 12.1.7 nur Onyxia (ohne Zeiten von
  Hand). DungeonNav 2.7.0 (neu mit Taktiken für Hyjal/Onyxia, All Rights
  Reserved), ForeverDungeonJournal 3.0.10 (keine Lizenz) – nichts übernommen.
- **Update_18_12 (1.1.25.0):** Naowh Forever 2.4.0 (Dropchancen, Build
  1.60.2.71347; Fähigkeiten Sonya/Umbrinoth), BigWigs_Forever 12.1.16 und
  DBM-Raids-Forever r845 (kleine Zeitkorrekturen; neu Bandalar und Old
  Gloomlurker, nur was den Aufzeichnungen fehlt), AtlasLoot 1.7.3 (Barrow
  Deeps je Boss), MapUtils 1.10.63 (Umbrinoth auf der Raidkarte), OneForAll
  6.18.0 – seine Raidbeute je Boss legt seit 1.1.25.0 die Gegenstände, die
  AtlasLoot unter „Boss noch unbekannt“ führt, zum richtigen Boss
  (`place_unknown_raid_loot` in `import_loot.py`; AtlasLoot geht vor).
  DBM nennt Ravus and Darlissa „Torment of the Sayaad“ – eine Quelle gegen
  drei, nicht übernommen. DungeonNav 2.9.5, ForeverDungeonJournal 3.0.12 –
  nichts übernommen.
- **Update_21_12 (1.1.27.0):** Naowh Forever 2.6.1 (Build 1.60.2.71567;
  Drakkisath ein Teil mehr), AtlasLoot 1.7.4 (ordnet die Raidbeute jetzt
  selbst je Boss zu – `place_unknown_raid_loot` hat nichts mehr zu tun; 278943
  steht dort bei Del'lynar statt Sonya, AtlasLoot geht vor; Onyxia drei
  Classic-Teile mehr), Crafter's Journal 0.80.6 (strich acht neue
  Forever-Rezepte, die Naowh mit Herkunft „unbekannt“ und ohne Namen weiter
  führt – ohne Namen kein Eintrag, sie fallen aus `professions_nf.lua`),
  OneForAll 6.19.1, MapUtils 1.10.77, WhatsTraining 12.1.1, QuestieDB
  (Sperrlisten). Neu: Undermine Reals (`data/reals.lua`, siehe
  `docs/systems/character.md`, *Endgame*). Nicht übernommen: „Biome“ von
  Naowh (neue Funktion, kein Bestand), DungeonNav 2.9.6 und ForeverDungeonJournal
  3.0.14 (keine Lizenz), ProfessionMaster 7.3.12 (nur Code).

## Wege und NPCs auf dem Lageplan (1.0.12.2)

`data/dungeonroutes.lua` (erzeugt von `.github/scripts/import_dungeonroutes.py`
aus OneForAll 6.6.0): `DungeonRoutes[Instanz]` – Wege von „Forever Dungeon
Routes“ (Checkov23, MIT), bei den neuen Dungeons `approx` (blasser);
`DungeonMapNpcs[Instanz]` – Questgeber, Objekte mit Quests, seltene Gegner
(CMaNGOS classic-db, GPL-3.0). Koordinaten Lageplan-Yards = OneForAll-Leinwand
− 17066,67 (Gegenprobe Alcaz und Todesminen, 12–15 yd). Gezeichnet in
`MM.DrawExtras` (`ui/dungeonmm.lua`) über `MM.WorldToPage`, also mit Zoom,
Verschieben und gestapelter Ansicht; Schalter `dungeonRoutes`, `dungeonNpcs`
(Feineinstellungen der Dungeonkarten, ab Werk an).

## Quests auf den Ebenen der Dungeonkarte (1.1.19.0)

Wunsch: „im Dungeon Journal ist auf einer Instanzkarte auch eingezeichnet,
wenn man irgendwo Quests machen muss“. „Dungeon Journal“ (Exehn,
ForeverDungeonJournal) hat **keine Lizenz** – daraus ist nichts übernommen,
weder Daten noch Code; seine Punkte liegen ohnehin auf eigenen Bildern.

`data/dungeonquestpins.lua` (erzeugt von `.github/scripts/import_dungeonquestpins.py`):
`DungeonQuestPins[Instanz] = { { Ebene, x, y, NPC/-Objekt, Name, beginnt,
beendet, benutzen } }`, Questlisten mit `a = {}`/`h = {}` für eine Fraktion.
Quelle Naowh Forever (`Data/Maps.lua`, `quests` + `pins`) – wie bei den
Bosspunkten nur die Tatsache, wo jemand steht und welche Quests dort
beginnen, enden oder etwas benutzen. Die Lage geht über denselben
Bildabgleich (`register_naowh_maps.py`, `dump_naowh_maps.lua` gibt dafür jetzt
auch `Q`-Zeilen aus), Mindestübereinstimmung 0,90 wie bei den Bossen; Art
`community`. Stand 2.2.0: 37 Punkte in 16 Instanzen; 22 Einträge ohne Lage
bei Naowh (u. a. Düsterbruch West/Nord, Scholomance, Teile der
Schwarzfelsspitze) und die Ebenen 2–5 des Tempels (Zeichnungen, Abgleich
scheitert) bleiben ohne Punkt. Gegenprobe: Gnomeregan, Tiefschwarze Grotte und
Uldaman als Bild mit eingezeichneten Punkten – alle auf Gängen und Räumen.

Anzeige (`DM.PlaceQuestPins`, `ui/dungeonmap.lua`, nur Ebenen ≥ 1 – der
Lageplan hat seine eigenen Punkte): je Punkt der Stand **nur vom Client**
über `DungeonPages.QuestState` – gelbes „!“ beginnt hier, gelbes „?“
abgabebereit, blaue Scheibe „hier etwas tun“ für eine Quest im Log, graues
„?“/„!“ nicht fertig bzw. Stufe zu niedrig, blass erledigt. Antwortet der
Client nicht: neutraler Punkt ohne Zeichen. Nur Quests der eigenen Fraktion
(`UnitFactionGroup`); ein Punkt ohne eigene Quest fehlt. Tooltip mit Titel
vom Client und Stand je Quest, Rechtsklick öffnet den Dungeon im Codex.
Neu eingefärbt bei `QUEST_LOG_UPDATE`/`QUEST_ACCEPTED`/`QUEST_TURNED_IN`/
`QUEST_REMOVED`, nur bei offener Karte. Schalter `dungeonQuests`
(Feineinstellungen, ab Werk an). Ziele, die Beute von Gegnern oder Truhen
sind („Pitted Iron Chest“), führt Naowh nicht – dafür gibt es keinen Punkt.

## Questziele an den Bossen, „Deine Quests hier“ (1.1.28.0)

Wunsch: „Die Dungeonkarten müssen DEFINITIV besser … wenn man eine Quest für
die Dungeon hat, auf der Karte erkennen, wo man die Quest machen muss – wie im
DungeonJournal … Codex soll qualitativ gleichgestellt, wenn nicht besser sein.“

**Welche Quest braucht welchen Boss:** `data/dungeonbossquests.lua`, erzeugt
von `.github/scripts/import_dungeonbossquests.py`, Art `community`:
`DungeonBossQuests[Dungeon][Boss] = { { Quest, Art, Gegenstand, Fraktion,
Klassen, ab Stufe } }`. Zwei Quellen, nur Tatsachen: `data/questdb.lua`
(Ziel-NPCs, Feld 10; verlangte Gegenstände, Feld 12, mit den NPCs, die sie
fallen lassen, Abschnitt `i`) und Naowh Forever `Data/BossQuests.lua` (nur die
Zuordnung NPC → Quests, für Forever-Quests, die die Questdatenbank ohne Ziel
führt). Boss = NPC aus `data/boss_ids_nf.lua`. Stand: 395 Verknüpfungen an 147
Bossen in 29 Dungeons, 21 davon nur aus Naowh. Art `k` = Ziel, `i` = Beute
(Name vom Client), `n` = gebraucht, wie sagt die Quelle nicht.

**Anzeige (`DM.MarkBossPin`, `DM.BossQuests`):** Stand nur vom Client
(`DungeonPages.QuestState`). Blauer Ring + blaue Marke (Zahl, wenn mehrere):
eine Quest im Log braucht diesen Boss noch. Graue Marke „!“: eine Quest
**dieses** Dungeons (Journal), die du annehmen kannst. Keine Marke: erledigt,
Ziel schon erfüllt (Questziel des Clients nennt den Boss/Gegenstand und ist
`finished`), andere Fraktion (Rassenmaske) oder Klasse (Klassenmaske, Bit
Klasse − 1), und Quests fremder Dungeons, die nicht im Log stehen – sonst
trügen viele Bosse Abzeichen- und Rufquests. Tooltip: Quest, Stand, wie
(Ziel/Beute: Name), Ziele des Clients mit Fortschritt.

**„Deine Quests hier“ (`DM.HereQuests`, `DM.FillQuestPanel`):** oben links auf
der Karte jede Quest im Log, die zu dieser Instanz gehört (Boss-Verknüpfung,
Abgabe/„hier tun“ aus `DungeonQuestPins`, oder im Journal des Dungeons), mit
Stand, Orten und Zielen im Tooltip; Klick wechselt auf die Ebene des ersten
offenen Orts und lässt ihn aufleuchten (`DM.GoToQuest`, `DM.FlashStep` im
`OnUpdate` der Karte, ohne Tabellen je Bild). Einklappbar für die Sitzung.

**Questgegenstände einsammeln** (Wunsch: „die Karte aufmachen und sehen, wo
ich spezielle Questitems einsammeln kann“). Geprüft: **keine** unserer
Sammlungen kennt Questobjekte oder Trash-Gegner *in* einem Dungeon. QuestieDB
(Grundlage von `data/questdb.lua`) führt alle Spawns der 19 klassischen
Dungeons mit `-1,-1`, OneForAll hat drei Sätze Text, Naowh nur die Punkte in
`DungeonQuestPins`. Darum zwei Wege, beide ohne geratene Lage:
1. **Das Spiel fragen:** `data/dungeonmapids.lua` (erzeugt von
   `.github/scripts/import_dungeonmapids.py`, Art `classic`) ordnet jeder Ebene
   die Kartennummer zu, deren Grafik aus denselben Bildern besteht
   (UiMapXMapArt + UiMapArtTile über wago.tools; 62 von 63 Ebenen, ohne die
   siebte Ebene der Schwarzfelsspitze). `DM.ClientSpots` fragt
   `C_QuestLog.GetQuestsOnMap` je Kartennummer; jedes Questgebiet mit Lage in
   0..1 wird ein blauer Ring „Questgebiet“ (`DM.PlaceClientSpots`, höchstens
   `DM.CLIENT_SPOTS` je Ebene, „?“ wenn abgabebereit; Tooltip: Ziele, Herkunft,
   „Ort vom Spiel“) und ein Ort in „Deine Quests hier“. Wegpunkte
   (`GetNextWaypointForMap`) nicht – die führen zu Treppen und Ausgängen, nicht
   zum Gegenstand. **Ungemessen**, ob der Forever-Client in den klassischen
   Dungeons Questgebiete nennt; `/wcui dungeonkarte` zählt je Ebene, was er
   antwortet („Questgebiete vom Spiel: Ebene 1: 2, …“).
2. **In Worten:** `DM.ItemSources`/`DM.SourceLines` lesen aus der
   Questdatenbank die verlangten Gegenstände (Feld 12) mit den NPCs und
   Objekten, die sie geben (Abschnitt `i`, deutsche Namen), und die Objekte zum
   Benutzen (Feld 11). Ohne Ort zeigt die Liste „Gegenstand: von Gegner A,
   Gegner B · Ort unbekannt“.

**Grenze, ehrlich:** Antwortet das Spiel nicht, haben Gegner, die keine Bosse
sind, und Objekte ohne Naowh-Punkt weiter keine Lage im Dungeon. Dann steht in
der Liste, wovon der Gegenstand kommt, und „Ort unbekannt“ – nie ein geratener
Punkt.

## Questverfolgung im Dungeon (1.1.28.0)

Wunsch: „wenn man eine Dungeon betritt, die Questverfolgung deaktiviert …
Wählt man innerhalb einer Dungeon eine Quest an, dann sollte eine Meldung
kommen, dass die Standortermittlung ggf. fehlerhaft ist. Das ist wichtig.“

`ui/dungeonmap.lua`, Abschnitt *Questverfolgung in Dungeons*: beim Wechsel in
einen Dungeon/Schlachtzug (`IsInInstance` = party/raid, andere Instanznummer)
schaltet `DM.UntrackOnEnter` die verfolgte Quest aus – `ClearAllSuperTracked`
über `DP.Quiet`, wie der Knopf „Verfolgung aus“; im Kampf erst danach
(`K.AfterCombat`). Meldung einmal je Besuch. Stellt das Spiel die alte
Verfolgung in den ersten `DM.ENTER_GRACE` Sekunden selbst wieder her, geht sie
wieder aus. Danach gilt eine neue verfolgte Quest als Wahl des Spielers: sie
bleibt, und es kommt (Mitte + Chat, einmal je Quest und Besuch) der Hinweis,
dass die eigene Lage ggf. fehlerhaft ist – `ui/dungeonpos.lua` misst nicht,
solange eine Quest verfolgt wird. Beim Verlassen kommt **nichts** zurück: das
ginge nur mit `SetSuperTrackedQuestID`, und das ist seit 6.6.0.1 verboten.
Nimmt man drinnen eine Quest an und das Spiel verfolgt sie von selbst, kommt
derselbe Hinweis – unterscheiden lässt sich das nicht. Schalter
`dungeonUntrack` (Seite „Karte“, ab Werk an); der Hinweis kommt auch bei
ausgeschaltetem Schalter. „Weltkarte verschiebbar“ steht dafür seit 1.1.28.0
unter „Erweitert“ (höchstens 15 sichtbare Einstellungen).

## Dungeonkarte: Liste, Bosskarte, Lauf (1.1.29.0)

- **Aufteilung** (`ui/dungeonmappanel.lua`): rechts die Bosse aller Ebenen (`DM.BossList`), unten die Bosskarte (`DM.FillStrip`), im Kopf die Ebenen. Einklappen: `comfort.dungeonPanel`. Kennt niemand einen Boss, bekommt die Karte den ganzen Platz. Akzent ist das Gold der Spielfenster (`GameColors.frameAccent`).
- **Welche Ebene zuerst:** die, auf der du stehst (`ui/dungeonfloor.lua`, seit 1.1.30.0), sonst die zuletzt gezeigte, sonst die erste gezeichnete; der Lageplan (Ebene 0) nur, wenn er zuletzt gewählt war (`comfort.dungeonPlan`).
- **Woher WeintCodex die Ebene kennt (1.1.30.0):** Unterzone jetzt → letzte erkannte Unterzone dieses Besuchs → Ebene des zuletzt gefallenen Bosses (der jüngere der beiden letzten gilt); sonst `nil`, nie geraten. Namen: `data/dungeonfloors.lua`, **erzeugt** von `.github/scripts/import_dungeonfloors.py` aus `WMOAreaTable` (enUS/deDE, wago.tools). Eine unbekannte Unterzone in einer Instanz, deren Ebenen nicht alle benannt sind, löscht den Hinweis. Von Hand Gewähltes gilt, bis die Karte zugeht oder die Ebene wechselt; öffnet der Codex eine bestimmte Ebene (`DM.AskFloor`), gilt die.
- **Reihenfolge der Liste (1.1.30.0, `DM.ShownList`):** erst die Bosse der gezeigten Ebene, dann die übrigen, je mit Überschrift. `DM.BossList` bleibt die Reihenfolge des Codex. Bosse ohne Punkt: `DM.SideOf` (Mehrheit des Flügels), sonst „Ort nicht bekannt“. Instanzen aus mehreren Dungeons bleiben, wie sie sind.
- **Punkte** (`DM.Spread`): `b.x, b.y` ist der wahre Ort, `b.px, b.py` der gezeigte; weicht er ab, führt eine Linie zum wahren Ort.
- **Eingänge, Treppen, weitere mögliche Orte:** `data/dungeonways.lua`, erzeugt, `community`. Ohne Eintrag kein Zeichen. Seit 1.1.49.0 kommen Eingänge und Treppen aus MapUtils (nur Daten); Ober- und Unterende einer Treppe wurden in Weltkoordinaten gegengerechnet (`SKIP` in `import_dungeonways.py`). Treppen sind ein Schild mit Stufen und Zielebene (`way_pill`, `icon_stairs`) – nie wieder ein Punkt, der wie ein Boss aussieht.
- **Bosspunkte, wo der Boss wirklich steht (1.1.49.0, `data/bosspositions.lua`, erzeugt von `.github/scripts/import_bosspositions.py`):** ersetzt und ergänzt `data/dungeonpins.lua` beim Laden. Quelle `"m"`: Lage am Kampfbeginn aus öffentlichen Kampfaufzeichnungen (`.github/scripts/bosspositions.json`, Umrechnung Welt x = y/100, Welt y = −x/100), `"n"`: von Spielern gesammelt. Ersetzt wird nur, wo beide Quellen übereinstimmen oder mindestens vier Kämpfe eng beieinander liegen; die Ebene ist von Hand eingetragen, weil eine Messung keine Höhe kennt. Feld 7/8 ist die Weltlage (`DM.PinWorld`), Feld 9 = der Raum fehlt auf der Karte des Spiels (Höhlen des Wehklagens: die Karte stammt aus einer späteren Fassung, der Lageplan zeigt ihn). Unbekannt bleiben fünf (`UNKNOWN` dort) – die Karte sagt es, statt zu raten.
- **Besiegt in diesem Lauf** (`ui/dungeonrun.lua`): `SavedData.dungeonRun[Name-Realm]`. Ein Dungeonlauf endet nach 30 Minuten draußen oder in einer anderen Instanz (UID), ein Schlachtzug erst mit dem Zurücksetzen oder einer anderen UID.
- **Kleine Karte** (`DM.Preview(parent, inst, maxW, maxH, onBoss)`): dieselben Bilder und Punkte im Akzent der Codex-Seiten; `nil` ohne Karte oder ohne Platz. Die Nennung des Zeichners steht auch hier darunter (Bedingung seiner Erlaubnis).
- **„Dein Stand“** (`DungeonPages.Standing`, `RaidPages.Standing`): nur Zeilen, zu denen es eine Antwort gibt. Erfahrung aus Quests heißt „mindestens“, solange sie nicht für jede offene Quest bekannt ist.
- **Bosskarten:** `DungeonPages.BossLine` (Stufe, Fähigkeiten, Beute) erst ab 80 px Kartenhöhe – bei vielen Bossen im kleinen Fenster fehlt sie.
- **Quests der Gruppe** (`EV.GroupOn`/`EV.GroupText`): `C_QuestLog.IsUnitOnQuest`; keine Antwort ist kein Nein.
