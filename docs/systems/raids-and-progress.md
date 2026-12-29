# Schlachtzüge, Bosse und Fortschritt

## Der Bestand

`data/raids.lua` führt drei Schlachtzüge. Name, Gruppengrösse und
Öffnungstermin sind angekündigt; die Bosslisten sind es nicht — seit
dem Start (09.12.2026) sind sie **im Live-Client gesammelt**
(`community`, siehe nächster Abschnitt).

Die Dungeons stehen daneben in `data/dungeons.lua` und haben eine
eigene Seite: `docs/systems/dungeons.md`.

| Kennung | Name | Grösse | Öffnet |
|---|---|---|---|
| `barrow_deeps` | Barrow Deeps | 10 | 09.12.2026 |
| `hyjal_summit` | Hyjal Summit | 20 | 09.12.2026 |
| `onyxias_hort` | Onyxias Hort | 40 | 09.12.2026 |

## Die Bosslisten: seit dem Start gesammelt

| Schlachtzug | Bosse | Zustand |
|---|---|---|
| Barrow Deeps | 8 | **gesammelt** (`community`), Live-Client 1.60.1.71309 |
| Hyjal Summit | 13 | **gesammelt** (`community`), Live-Client 1.60.1.71309 |
| Onyxias Hort | 1 | **gesammelt** (`community`): Onyxia, Encounter 1084, NPC 10184 |

### Update 10.12.2026 (1.1.2.0)

Die Schlachtzüge sind seit dem 09.12.2026 offen. `S.LIVE_RAIDS`
(`data/sources.lua`, Art `community`) ersetzt `BETA_69876` als Quelle
aller drei Listen. Herkunft (nur für Betreuer): Naowh Forever 1.9.4,
`NaowhForever_RaidTools/Data/Raids.lua` (MIT, „generated from the Dungeon
Journal's data“) für Namen, NPC-, Encounter- und Zaubernummern; DBM-Raids-
Vanilla r839 (All Rights Reserved – **nur Nummern**) für Encounter 3483
(Well of Sorrow) und die Zauber von Chillhowl, Well of Sorrow und Ancient
of Decay.

Je Boss jetzt: `npc`, `encounter` (fehlt = von niemandem gemessen, nie
geraten; 3485, 3487, 3489 seit 1.1.3.0 aus den Encounter-Nummern der
Ranglisten von Warcraft Logs Forever), `abilities` (Zaubernummern; Name und Text liefert der Client),
`was` (Name im Beta-Client). Je Schlachtzug: `instance` (8. Wert von
`GetInstanceInfo`) und `lootKey` (Bereich in `data/loot.lua`).

Vier Kämpfe heissen live anders, die Kennung `id` bleibt:

| `id` | Beta | Live |
|---|---|---|
| `deepscar_matriarch` | Deepscar Matriarch | Chillhowl |
| `elder_minderel` | Elder Minderel | The Restoration of Ala'ro |
| `sylvesteris_dusksong` | Sylvesteris Dusksong | Sylvestris Dusksong |
| `anara_chillwind` | Anara Chillwind | Priestess of the Eclipse |

**Bot-Notizen unter dem alten Namen gelten weiter** (`data/roles.lua`,
`Entry`): sonst stünde bei Chillhowl „nichts geliefert“, obwohl die
Gilde zur Deepscar Matriarch etwas hat. Der neue Name gewinnt. Die
Bossseite zeigt „Früher: …“.

**Namen und Reihenfolge aus dem Live-Client (1.1.35.0).** `name` ist der
deutsche Name (`DungeonEncounter`/`Map`, Build 1.60.1.71619, deDE, gelesen
über wago.tools, Produkt `wowf`), `en` der englische, `alt` der Name der
Sammlungen (AtlasLoot, Naowh), `was` der aus der Beta. `order` folgt dem
`OrderIndex` derselben Tabelle; bis 1.1.34.0 galt die Reihenfolge der Beta.
Verglichen wird nie mit `==`, sondern über `RaidData.IsNamed(entry, text)`,
`RaidData.Find(instanceId, name)` und `RaidData.FindBoss(encounterId, name)`
– der Client nennt seine Sprache, Beute und Bot die englische. Die
Kennungen `id` bleiben, an ihnen hängen Notizen, Zeiten und Fortschritt.

**Warum das wichtig ist:** Bis 1.1.34.0 suchte der Lockout-Abgleich den
englischen Namen im Namen des Clients und ordnete Bosse nach ihrem Platz
zu. Auf deutschen Clients kam deshalb nie ein gelegter Boss an, und auf
englischen stand der Haken ab Platz 2 am falschen.

Erkennung im Kampf (`modules/bossid.lua`): Raidbosse sind Einträge wie
Dungeonbosse, `dungeon` = Kennung des Schlachtzugs, dazu `raid = true`.
`BM.LooksLikeBoss` nimmt bei Raidbossen den Totenkopf (Stufe −1) – Stufe
und Feindschaft gibt der Client offen heraus. Vorhersage:
`data/boss_timers_live.lua` (von Hand, nur Zahlen) und seit 1.1.3.0
`data/boss_timers_logs.lua` (erzeugt aus Kampfaufzeichnungen von Warcraft
Logs Forever, nur Zahlen, 17 der 22 Raidkämpfe), siehe
`docs/systems/ui.md`, Abschnitt *Bosskämpfe*. Beute: `data/loot.lua`
(AtlasLootClassic 1.6.5, erste Beute für elf Bosse), auf der Bossseite
höchstens 16 Namen vom Client.

Nicht übernommen: die Zeiten von Onyxia aus DBM (gelten nur mit Kampflog,
auf Forever nutzt die Vorlage sie selbst nicht – Onyxias Zeiten kommen seit
1.1.3.0 aus 20 aufgezeichneten Siegen); Code, Texte und Töne von
DBM/BigWigs (Lizenz). Gemeinsames Teilen der Messdaten (`WCBM`) gilt
weiter nur für Dungeonbosse.

### Bis 10.12.2026: aus dem Beta-Client

Bis 5.0.0.0 war die Tabelle leer, weil über die Bosse von Forever
nichts veröffentlicht war. Seit dem Beta-Start am 17.09.2026 liegen
die Encounter-Listen für zwei der drei Schlachtzüge **im Client**.

**Das ist kein Bruch der alten Regel, sondern ihr Ergebnis.** Die
Regel lautete nie „hier darf nichts stehen", sondern: es darf nichts
dastehen, dessen Herkunft sich nicht benennen lässt. Genau deshalb
durften die Listen aus Mists of Pandaria nicht hierher — sie hätten
über Forever nichts ausgesagt. Der Beta-Client sagt etwas über
Forever aus, nur eben nichts Endgültiges.

### Herkunft ist Pflicht

Jede gefüllte Bossliste trägt ein `bossSource`:

```lua
bossSource = { kind = "beta", build = "1.60.1.69876",
               date = "17.09.2026", label = "Beta-Client 1.60.1.69876" }
```

| `kind` | Heisst | Folge in der Oberfläche |
|---|---|---|
| `"beta"` | aus den Clientdateien, nicht angekündigt | überall „Vorläufig · …" daneben |
| `"release"` | von Blizzard bestätigt | kein Zusatz |
| fehlt | — | **`data_test.lua` schlägt fehl** |

`BossesConfirmed()` liefert nur bei `"release"` `true`. Eine
vergessene, unbekannte oder kaputte Quelle gilt als **nicht**
bestätigt — die Richtung, in die ein Irrtum harmlos ist.

`BossListState()` fasst den Bestand für Übersicht und Diagnose
zusammen: `none`, `provisional`, `partial`, `confirmed`. Er entscheidet
dort über Ton **und** Text; „Bosslisten hinterlegt" in Grün über einem
Bestand aus dem Beta-Client wäre zu viel versprochen.

### Onyxias Hort war leer – bis zum Start

Dass Onyxia die einzige Bossin ihres Horts ist, weiss jeder aus zwanzig
Jahren Azeroth. Im Beta-Client stand für diese Instanz trotzdem keine
Encounter-Liste, und die Tabelle blieb leer: **„Weiss man doch" ist
keine Quelle.** Seit dem Start führt der Live-Client den Kampf
(Encounter 1084, NPC 10184) – jetzt steht sie da, mit Herkunft.

Dieselbe Grundentscheidung, dieselbe Begründung wie drüben:
`../Companion-Forever/docs/systems/forever-data.md`.

### Nachtragen

```lua
bossSource = BETA_CLIENT,   -- oder { kind = "release", label = "..." }
bosses = {
    { id = "...", name = "...", order = 1 },
}
```

`id` ist der stabile Schlüssel (Fortschritt und Notizen hängen daran),
`name` der Anzeigename, `order` die Pullreihenfolge — und `order` muss
mit der Position übereinstimmen, sonst schlägt `data_test.lua` fehl.

**Die Namen bleiben englisch.** Forever hat keine deutsche
Lokalisierung veröffentlicht; ein selbst übersetzter Bossname stünde
später anders im Client als hier, und die Zuordnung der Bossnotizen des
Bots liefe daneben.

**Am Code ist sonst nichts zu ändern.** Seite, Übersicht, Suche und
Fortschritt greifen den Bestand von selbst auf.

`journalId` bleibt vorerst `nil`: welche Encounter-Journal-Kennungen
Forever vergibt, ist unbekannt, und eine geratene Kennung liest sich im
Code wie eine belegte.

## Ruf und Zugang (1.1.45.0)

Wunsch: „dass man bei einem Raid einen gewissen Ruf für alle Bosse braucht
… im Kompendium einsehen, was man braucht und wo man das farmen kann“.
Bestand `data/raidrep.lua` (von Hand, im Kopf steht, was in den
Client-Tabellen steht und was gesammelt ist), Darstellung
`modules/raidrep.lua` (`WeintCodex.RaidRep`).

- **Nur die Tiefengrabhügel verlangen Ruf**, und nur für die Bosse hinter
  der Tür (`locked`): Brosche der Wächterinnen (277136) ← Quests 96265,
  96266, 97252 ← Aufwendige Filigranarbeit (277153), die es erst ab
  Wohlwollend (6) bei Fraktion 2819 gibt. Hyjalgipfel und Onyxias Hort
  tragen `none = true` und sagen das auch.
- **Der Weg ist ein Zugang** (`barrow_brooch` in `data/attunements.lua`),
  keine zweite Liste: Schlachtzugseite, Endgame, Tracker und „je
  Charakter“ lesen `AT.Steps`. Die Questdatenbank verbindet die drei
  Quests nicht, daher `chain`; die Splitter stehen in `before` und gelten
  als erledigt, sobald der Edelstein, die Quest danach oder die Brosche da
  ist – sie sind dann verbraucht.
- **Pfeile nur dorthin, wo jetzt etwas zu tun ist (1.1.48.0).** Bis
  1.1.47.0 führte „Questpfeil zu Nelanna Keeneye“ jeden hin, auch mit
  Neutral – ein Spieler stand vor einer Rüstmeisterin ohne Quest.
  `RR.NextBlocks` nennt den nächsten Schritt aus `AT.Steps`; den Pfeil zur
  Händlerin gibt es erst, wenn der Ruf sicher reicht, den zu Thera
  Duskwhisper mit einer Eulenstatuette in der Tasche.
- **Unbekannt ist nicht null:** Kennt der Client die Fraktion nicht, steht
  „noch unbekannt“ da – kein Balken, kein „noch 9.000“ (`RR.Rep`,
  `RR.State().missing` bleiben `nil`).
- **Die Eulenstatuette zählt einmal je Charakter** (berichtigt in
  1.1.48.0; Belege in `data/raidrep.lua`). `RR.MissingText` rechnet mit
  Bosssiegen und zieht sie höchstens einmal ab; ist Quest 97267 erledigt,
  gar nicht. Unter Freundlich steht „höchstens“, weil dort auch die Gegner
  Ruf bringen.
- **700 je Boss**, nicht 770: der Zauber im Client heißt „Watchers
  Reputation + 700“; Berichte mit 770 und 275 liegen genau zehn Prozent
  darüber (vermutlich der Rufbonus der Menschen).
- **Offen und so beschriftet:** ob eine Brosche für die ganze Gruppe reicht
  und was die letzten Bosse an Ruf bringen.
- Die ID dieser Woche steht seitdem als erste Zeile in „Dein Stand“
  (`RaidPages.Standing(raid, lock)`), sonst bliebe unter der Rufkarte kein
  Platz für die kleine Karte.

## Die vier Bestände der Seite

`modules/raidpages.lua` hält vier **unabhängige** Quellen
auseinander. Das ist der eigentliche Entwurf dieser Seite:

1. **Die Bossliste** (`data/raids.lua`). Fehlt sie → „noch nicht
   bekannt", kein Fortschrittsbalken, keine Bosszahl im Seitenkopf.
   Eine `0` wäre keine leere Auskunft, sondern eine falsche. Ist sie
   da, steht ihre **Herkunft** in derselben Zeile wie die Bosszahl —
   wer die Zahl liest, liest den Vorbehalt im selben Blick.
2. **Der Lockout** (Server). Eine echte Auskunft, **unabhängig von der
   Bossliste**: „du hast diese Woche schon eine ID" lässt sich sagen,
   ohne einen einzigen Bossnamen zu kennen. Er steht deshalb auch dann
   da, wenn sonst nichts da ist.
3. **Der Fortschritt** (`modules/encounter_tracking.lua`). Gelegt oder
   offen, je Boss.
4. **Die Rollen-Tipps des Bots** (`SavedData.bossData`, über
   `WCIMPORT:BOSS`). Was Tank, Heiler und Schadensausteiler an einem
   Boss zu tun haben, weiss dieses Addon aus genau einer Quelle — dem
   Discord-Bot. Ein Klick auf einen Boss schlägt sie im Detailbereich
   auf. Siehe `docs/systems/dungeons.md`, Abschnitt *Die Rollen*.

Notizen zu Namen, die in **keiner** Liste stehen (ein Dungeonboss, ein
Boss aus einem neueren Build), stehen weiterhin gesammelt und ohne
Zuordnung im Detailbereich — statt sie einem Schlachtzug zuzuschlagen,
zu dem sie vielleicht nicht gehören.

### Die Bossliste steht links, nicht in der Seite

Hyjal Summit hat dreizehn Bosse; in eine Karte im Inhaltsbereich
passen sie nicht. Der erste Anlauf gab der Liste ein Bildlauffeld —
und das war zweimal falsch: eine Liste, die man ohnehin zur
Orientierung braucht, gehört in die **Navigation**, nicht in den
Inhalt; und ausgerechnet die Mitte scrollen zu lassen ist die
unangenehmste Stelle dafür.

Die Unternavigation ist deshalb ein **Baum**: die drei Schlachtzüge auf
der ersten Ebene, die Bosse des **ausgewählten** eingerückt auf der
zweiten. Damit stehen beide Antworten auf *wo bin ich* gleichzeitig und
dauerhaft da — in welcher Instanz, an welchem Boss —, und der
Inhaltsbereich wird frei für das, wofür links kein Platz ist: den
ausgewählten Boss mit seinen drei Rollen.

Nur die Bosse des ausgewählten Schlachtzugs: alle einundzwanzig
gleichzeitig wären wieder eine Spalte, die scrollen müsste, und Bosse
eines Schlachtzugs, in dem man gerade nicht steckt, beantworten keine
Frage.

Je Bosseintrag stehen links ein Statuspunkt (gelegt / offen) und
rechts das Kennzeichen `TIPPS`, wo Rollen-Tipps des Bots vorliegen —
und nur dort. Ein Zeichen an jeder Zeile wäre keine Auskunft.

Dass nichts davon scrollen muss, ist **nachgerechnet und geprüft**,
nicht geschätzt: siehe `docs/architecture/overview.md`, Abschnitt
*Nichts muss scrollen*.

### Von aussen auf einen Boss zeigen

`RaidPages.Select(raidId, bossId)` setzt die Auswahl; der Aufruf danach
(`GoToTab`) öffnet die Seite damit. Die globale Suche benutzt das: wer
„Sonya Darkhallow" eingibt, landet bei Sonya Darkhallow — nicht auf
einer Schlachtzugseite, die gerade etwas anderes aufgeschlagen hat.

Eine unbekannte Kennung wählt nichts aus (`false`), eine Bosskennung
aus dem falschen Schlachtzug wählt die Instanz und keinen Boss.
`DungeonPages.Select` ist dasselbe für die Dungeons.

## Der Fortschritt

`modules/encounter_tracking.lua` kombiniert zwei Quellen:

| Quelle | Liefert | Liefert nicht |
|---|---|---|
| Blizzards Lockout-API (`GetSavedInstanceInfo`) | den echten Kill-Status, auch für Kills vor dieser Sitzung | Wipe-Zahlen |
| Eigenes `ENCOUNTER_END`-Tracking | selbst gezählte Wipes und den besten Versuch | nichts Rückwirkendes |

**Der Fortschritt gehört dem Charakter, nicht dem Konto.** Ein
Schlachtzugs-Lockout ist an den einzelnen Charakter gebunden: der Main
hat gelegt, der Twink steht am Mittwoch trotzdem vor einem vollen Raid.
Ablage:

```
SavedData.encounterProgress.characters["Name-Realm"][raid.id]   -- darin bosses[boss.id] (seit 1.1.35.0)
```

`bestTries` liegt bewusst **neben** `bosses`: der Wochenreset leert
`bosses`, der beste Versuch soll ihn überleben.

### `SavedLockouts()`

Die Frage „habe ich diese Woche schon eine ID?" beantwortet der Server,
nicht unser Zähler. `SavedLockouts()` geht deshalb direkt an die
Lockout-API und ordnet über den **Namen** aus `data/raids.lua` zu.

Zwei Dinge daran sind nicht Geschmack:

* **Was nicht passt, fällt still heraus.** Eine falsche Zuordnung wäre
  schlimmer als keine: sie zeigte eine ID auf einem Schlachtzug an, den
  man nie betreten hat.
* **Eine leere Antwort heisst „keine ID", eine fehlende API heisst
  gar nichts.** Beide Fälle liefern eine leere Tabelle; die Oberfläche
  sagt dann „Keine gespeicherte ID" nur dort, wo der Server tatsächlich
  geantwortet hat.

Mehrere IDs derselben Instanz (Grössen, Schwierigkeiten) werden
zusammengefasst — die mit der längsten Restzeit gewinnt, weil sie die
ist, die noch bindet. LFR-Lockouts zählen nicht mit.

## Alle Client-Aufrufe sind defensiv

`pcall` plus Typprüfung, durchgängig. Es gibt keine laufende
Forever-Instanz, an der sich Signatur oder Verhalten prüfen liessen — im
Zweifel wird der Status **nicht gesetzt** (bleibt „offen"), niemals
geraten.
