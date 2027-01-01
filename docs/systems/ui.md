# Die WeintCodex-Oberfläche (`ui/`)

> Die Neugestaltung (UI 2.0: Cockpit, Raster, Kachel, Ruhe/Kampf,
> Gestaltungsmodus) ist in `docs/design/ui-2.0.md` geplant. Dieses
> Dokument beschreibt den **gebauten** Stand.

## Was sie ist

Ein eigenes, schlichtes Interface zusätzlich zu WeintCodex:
Namensplaketten (Gegner und Freunde, mit Debuffs), Einheitenrahmen,
Gruppen- und Schlachtzugsrahmen, Aktionsleisten, Minikarte, Chat,
Taschen, Schadensanzeige, ein Questpfeil und eine Handvoll
Komfortfunktionen – eingestellt in einem eigenen Fenster (`/wcui`,
`/wc ui`, oder in den Einstellungen des Hauptfensters unter
„Oberfläche“).

## Freiwillig – wieder seit 6.9.0.0 (`UIKit.OPT_IN`)

Gebaut ist sie **freiwillig**: Hauptschalter, Frage beim Einloggen
(`ui/welcome.lua`), und solange der Schalter aus ist, fasst WeintCodex
keinen Blizzard-Rahmen an.

Von 6.0.0.3 bis 6.8.1.0 war sie **für alle an** (`K.OPT_IN = false`):
der Forever-Beta-Client speicherte die SavedVariables nicht, und eine Wahl,
die nach jedem Neuladen vergessen ist, ist keine. Seit der Client wieder
speichert (Beta-Test nach 6.8.1.0), steht `K.OPT_IN = true`:

| Stelle | mit `OPT_IN = true` (jetzt) | mit `OPT_IN = false` |
|---|---|---|
| `UIKit.UIEnabled()` | liest den gespeicherten Hauptschalter | immer `true` |
| Frage beim Einloggen | nach der Einführung, einmal je Konto | kommt nie |
| Hauptschalter in `/wcui` | Schalter oben rechts und auf „Allgemein“ | Hinweis „derzeit für alle an“ |
| Einstellungen → Oberfläche | Schalter | derselbe Hinweis |
| Einführung, Kapitel „Oberfläche & Komfort“ | „ganz freiwillig“, eigenes Layout | „derzeit für alle eingeschaltet“ |

Alle Stellen fragen `K.OPT_IN` zur Laufzeit; `load_test.lua` prüft beide
Zustände. Der Prüflauf spielt einen Spieler, der „Ja“ gesagt hat
(`ui.enabled = true` vor `PLAYER_LOGIN`), und prüft den Weg ohne
Oberfläche in einem eigenen Abschnitt.

**Wer die Oberfläche vor 6.9.0.0 hatte**, hat nie geantwortet (gespeichert
wurde nichts): er wird einmal gefragt, und bis dahin ist sie in dieser
Sitzung aus – das Layout „WeintCodex“ des Bearbeitungsmodus ist dann noch
aktiv. „Ja“ lädt neu, „Nein“ gibt ihm sein eigenes Layout zurück (siehe
*Dein Profil bleibt deins*).

## Dein Profil bleibt deins *(6.9.0.0, `ui/profile.lua`)*

Beta-Test: „Wenn man die WeintCodexUI nutzen will, dann muss ein neues
Profil angelegt werden, damit nichts gelöscht oder überschrieben wird!“

Außerhalb ihres eigenen Speichers fasst die Oberfläche genau zwei Dinge
des Spiels an:

1. **Das Layout des Bearbeitungsmodus.** Die Einrichtung legt ein
   eigenes Layout „WeintCodex“ an (Grundlage: die Vorlage des Spiels) und
   schreibt nie in eines des Spielers. Neu: **vorher** merkt sich
   `PF.Remember()` in `ui.before`, welches Layout aktiv war – nur einmal,
   bis es zurückgegeben ist (ein zweites Einschalten darf das Original
   nicht mit „WeintCodex“ überschreiben), und nur, wenn der Client
   antwortet (ein leeres „vorher“ versperrte sonst das echte).
2. **Spieleinstellungen (CVars).** Jede Änderung läuft über
   `PF.SetCVar(name, wert, besitzer)` und merkt den **allerersten** Wert
   in `ui.cvars`. Besitzer ist `"ui"` (die Einrichtung) oder ein Modul
   (die Schadensanzeige blendet die des Spiels aus). Läuft der Besitzer
   nicht mehr, gibt `PF.Sweep()` den alten Wert zurück – beim Anmelden,
   nach jedem Modulschalter und beim Ausschalten –, **aber nur, wenn noch
   unser Wert steht**. Hat der Spieler die Einstellung inzwischen selbst
   geändert, gilt seine (`PF.Release`).

**Ausschalten** (Hauptschalter, „Nein“ bei der Frage): `PF.Leave()` setzt
das gemerkte Layout wieder aktiv – nur, wenn gerade „WeintCodex“ aktiv
ist; wer selbst umgestellt hat, behält seine Wahl. Ist nichts gemerkt
(Oberfläche vor 6.9.0.0) oder das gemerkte gelöscht, nimmt es das erste
eigene Layout, sonst die erste Vorlage – und sagt im Chat, dass es ein
Ersatz ist. Das Layout „WeintCodex“ bleibt stehen; wer wieder einschaltet,
muss nicht neu einrichten (`PF.Enter()` setzt es aktiv). Im Kampf wartet
der Wechsel bis nach dem Kampf.

**Nicht mehr:** die Chatfenster zurücksetzen (`FCF_ResetChatWindows`,
6.6.1.3 bis 6.8.1.0). Reiter und Kanäle speichert das Spiel nur einmal
je Charakter – ein zweites Profil davon gibt es nicht, zurücksetzen hieß
löschen. Wo der Chat steht, stellt weiter das Layout.

Bewusst **nicht** über das Profil: die Spieleinstellungen, die die Seiten
„Namensplaketten“ und „Abklingzeitmanager“ als Schalter zeigen. Das sind
die Schalter des Spiels selbst, nur an anderer Stelle – wie im Spielmenü
gelten sie auch ohne Oberfläche.

### Design wechseln mit Führung *(1.0.7.61, `ui/lookswitch.lua`)*

Ein Design mit eigener Anordnung (heute nur „Konsole“, `K.LOOK_LAYOUT`)
verlangt mehr als ein Neuladen: gespeicherte Plätze (`profile.positions`)
schlagen die Plätze des Designs, eigene Größen von Spieler/Ziel schlagen die
der Konsole, ein ausgeschaltetes Modul hinterlässt Lücken (leerer Ring ohne
Minikarte, Erfahrungsbalken des Spiels), und das Layout im
Bearbeitungsmodus fehlt. Gemeldet von einer Spielerin, die von Schwarz auf
Konsole wechselte.

Darum öffnet die Wahl im Dropdown (oder ein Neuladen mit anderem Design als
zuletzt eingerichtet, `ui.lookSwitch[Char].look`) einen Dialog mit drei
Wegen: **eigenes Profil** (Kopie; das laufende behält sein Design und ist
der Weg zurück), **dieses Profil** umstellen, oder **zurück** zum Profil von
vorher (`back`; dessen Layout wird nur aktiv geschaltet, nie neu gebaut).
Ein Klick bereitet vor (`LS.Prepare`: Plätze beider Designs frei, Module
an, Erfahrungsbalken an und den des Spiels aus, Größen ab Werk), richtet das
Layout im Zielprofil ein (`ES.Apply`) und lädt neu. Danach prüft
`LS.Check` sichtbar: Layout aktiv, Module laufen, Minikarte (Konsole: Mitte
unten), Balken des Spiels aus, Spielerrahmen da – mit „Noch einmal
einrichten“. Ein Ergebnis, das der Client nicht hergibt, ist ein ✗, nie ein
stilles ✓.

**1.0.8.0 (Durchlauf des ganzen Wegs):** `LS.Prepare` setzt für ein Design
mit Anordnung `actionbars.layout = "wc"` (Größe/Reihen der Konsole gelten nur
dort), `LS.Check` prüft es. Die Karte kommt in der Konsole auch ohne
`minimap.atTop` in den Ring (`MM.Places`). Ein Charakter ohne Eintrag in
`ui.lookSwitch`, der ein Design mit Anordnung über ein geteiltes Profil erbt
und dessen Layout nicht aktiv hat, bekommt einmal `LS.Ask(…, hereOnly)`:
nur Modus `"layout"` (`ES.Apply`, kein `Prepare` – vom anderen Charakter
gezogene Plätze bleiben). Test: „Designwechsel auf Konsole, ganzer Weg“.

### Verweise zu Codex *(1.0.8.0, `ui/codexlinks.lua`)*

Ein Knopf „Codex: …“ unter Fenstern des Spiels öffnet Codex auf dem
passenden Bereich (`CL.LINKS`: Fenster → Bereich, Vorauswahl). Eigener Knopf
an UIParent, nur an das Fenster verankert – nichts am Fenster des Spiels
wird geändert. Vorauswahl nur, wo Codex sie kennt (offener Beruf,
Dungeon über die Instanznummer); sonst der Bereich ohne Auswahl. Schalter
`comfort.codexLinks` (Komfort → Anzeigen), ab Werk an: kein Element auf dem
Bildschirm, nur am offenen Fenster.

`host` darf ein Teil eines Fensters sein (`CL.HostOf`, 1.2.0.3): Zauberbuch
und Talente teilen sich auf Forever `PlayerSpellsFrame`. Liegen die Talente
offen, steht dort „WeintCodex: Talentplaner“, sonst „Codex: Lehrer“; der
Wechsel des Reiters frischt beide auf (`CL.RefreshHost`). Vorher hing der
Talentplaner an `PlayerTalentFrame`, das es nicht gibt – er war nur über
`/wcui talente` erreichbar. Eigene Fenster ohne Seite stehen in der Suche
über `P["fenster:<Name>"]` (`data/help.lua`) und `H.WINDOWS` (`ui/help.lua`).

### Bequem und Kampfhilfen *(1.0.8.0)*

`ui/everyday.lua` (Seite „Bequem“) und `ui/combataids.lua` (Schalter auf
„Helfer“ und „PvP“) bauen Verhalten aus OneForAll (GPL-3.0) und All in One
(ohne Lizenz) nach – kein Code, keine Bilder. Alles ab Werk aus. Was sich
nicht lesen lässt (geheime Zaubernummern, Auren im Kampf, fehlende Preise),
zeigt nichts – nie eine geratene Zahl. Mehrere Belohnungen zur Wahl werden
nie automatisch gewählt.

**Quests automatisch** (`EV.talk`, 1.1.52.0; Spieler: „geht manchmal nicht
richtig“). Entschieden wird je **Gespräch**, nicht je Ereignis: was schon dran
war (`tried`), wird nicht wieder geöffnet; was sich nicht nehmen oder abgeben
ließ, ruht `EV.SKIP` Sekunden (`skip`); Umschalt beim Ansprechen hält alles an
(`hold`). Ein Gespräch endet, wenn `EV.GAP` Sekunden nichts offen ist. Nach dem
Öffnen und bei `QUEST_LOG_UPDATE` wird die Liste noch einmal gelesen
(`EV.Recheck`, nie während eine Auswahl unterwegs ist). **Reihenfolge der
Ereignisse:** `QuestFrame` hört vor `EV`, das Fenster im Codex-Stil danach –
beim ersten Versuch darf deshalb nicht nach der Seite gefragt werden. Dem
Spieler bleiben: mehrere Belohnungen, wiederholbare Quests ohne Frist,
Abgaben gegen Gold, PvP-Quests. Der Test spielt einen Questgeber mit
verzögerten Antworten in beiden Fenstern nach; im Spiel zählt `/wcui prüfen` →
„Quests automatisch“ mit und nennt den letzten Grund.

**„Möglicherweise anstößig“ verbergen bei** (`comfort.censorExclude`,
1.1.20.1; Spieler mit Bild: „Der Schimpfwortfilter von Blizzard ist aber
nicht an. Nachricht anzeigen ist auch nicht klickbar“). Die Zeile „Die
Nachricht von … ist möglicherweise anstößig. [Nachricht anzeigen]“ ist
**nicht** der Schimpfwortfilter (`profanityFilter`), sondern das Verbergen
von Zeilen, die das Spiel selbst einstuft (`C_ChatInfo.IsChatLineCensored`,
Link `censoredmessage:`). Von wem es verbirgt, regelt die Spieleinstellung
`excludedCensorSources` (Bits `Enum.ExcludedCensorSources` Freunde/Gilde,
255 = niemand). Retail hat dafür eine Auswahl im Menü Soziales; Forever
(„camelot“) lädt sie nicht (`Blizzard_SettingsDefinitions_Frame.toc`,
Quelltext 12.1.7) – es gilt stumm der Wert von Werk, alle außer Freunden,
also auch die Gilde. `EV.ApplyCensor` setzt den Wert über `PF.SetCVar`
(Besitzer `comfort`): ab Werk Freunde **und Gilde** ausgenommen, wählbar
auch „nur Freunde“, „niemand“ und „Wie im Spiel“ (gibt den gemerkten Wert
zurück, nur wenn noch unserer steht). Kennt der Client die Einstellung
nicht, passiert nichts (`EV.censorState = "missing"`). Gilt für neue Zeilen.
Der Link selbst (1.2.0.1, Meldung: „Nachricht trotzdem anzeigen … ist nicht
anklickbar“): das Spiel gibt die Zeile beim Klick frei
(`C_ChatInfo.UncensorChatLine`), tauscht den Text aber nur in **seinen**
Chatfenstern aus (`TransformMessages`, Quelltext 1.60.1) – im Messenger blieb
der Platzhalter stehen. `MS.Reveal` gibt frei, liest `GetChatLineText` und
tauscht die eigene Zeile; `SetItemRef` wird dafür nicht gerufen. Die
Zeilennummer (`line.id`) gilt nur in der Sitzung; aus dem gespeicherten
Verlauf zählt sie nur, wenn `GetChatLineSenderName` zum Gespräch passt. Die
andere Richtung ist `CAUTIONARY_CHAT_MESSAGE`: das Spiel hält eine **eigene**
Nachricht zurück, sie stand im Fenster aber wie gesendet. Jetzt steht dort
„Nicht gesendet“ mit „Trotzdem senden“ und „Ändern“ (`MS.Held`). Beides ist im
Spiel nicht gemessen.

### Gold pro Stunde *(1.1.17.0, `ui/qolextra.lua`, Seite „Helfer“)*

Wunsch nach Naowh 2.1.6 („Gold per Hour Box“, All Rights Reserved – nur das
Verhalten, eigener Code), **ab Werk aus** (`gphBox`). Ein kleines Feld
(Mover `lootgph`, über dem Beute-Feed) nennt Gold je Stunde, Dauer und
Summe; Klick öffnet die Sitzung (`QX.gphWin`): Gegenstände nach Wert, höchstens
`QX.GPH_ROWS` Zeilen, dann „und N weitere“, Knöpfe Start/Stopp und
Zurücksetzen. Unter „Erweitert“: „erst auf Klick starten“ (`gphManual`, nach
dem Zurücksetzen wartet die Sitzung) und „Sitzung behalten“ (`gphKeep`).

- **Nur Erbeutetes.** Geld zählt, wenn eine Zunahme von `GetMoney()` binnen
  `QX.GPH_PAIR` (1 s) mit `CHAT_MSG_MONEY` zusammenfällt, gleich in welcher
  Reihenfolge – der Text der Meldung wird nie gelesen (Sprache, geheime
  Werte). Händler, Post, Handel melden kein `CHAT_MSG_MONEY` und zählen nicht.
  Gegenstände aus `QX.ParseLoot` (eigene Beute).
- **Unbekannt ≠ 0.** Wert je Stück beim Anzeigen: Händlerpreis des Clients
  oder der eigene Auktionspreis, wenn er höher ist (`QX.ItemValue`). Kennt der
  Client den Gegenstand nicht, steht er als „ohne Preis“ getrennt da und geht
  nicht in die Summe. Unter `QX.GPH_MIN` (60 s) gibt es keine Zahl je Stunde.
- **Sitzung je Charakter** in `K.CharState().gph` (`money`, `items`,
  `elapsed`, `running`, `since` in `time()`). Ausloggen und `/reload`
  (`PLAYER_LOGOUT`) halten die Zeit fest, offline läuft nichts. Beim
  Einloggen (`isInitialLogin`) beginnt sie neu, außer `gphKeep`; ein Reload
  beendet sie nie. Ohne Feld wird nichts angelegt.
- **Ungemessen** im Spiel: ob Forever `CHAT_MSG_MONEY` auch beim geteilten
  Geld in der Gruppe sendet (in Classic ja).

## Zwei Arten von Modulen

| Gruppe | Module | Hängt am Hauptschalter? | Umschalten |
|---|---|---|---|
| `ui` | Namensplaketten, Einheitenrahmen, Gruppenrahmen, Aktionsleisten, Minikarte, Chat, Taschen, Questliste; Tooltip und Fenster des Spiels (`general`) | **ja** | nach dem Neuladen |
| `qol` | Questpfeil, Schadensanzeige, Erinnerungen, Komfort (mit Automark, Klickzauber samt Entfluchen, Makro-Helfer) | **nein** | sofort; Schadensanzeige und Erinnerungen nach dem Neuladen (`reload = true`) |

Die Regel seit 6.9.0.0: **ersetzt oder kleidet** ein Teil etwas des
Spiels, ist es Oberfläche; **fügt** es etwas hinzu, das dem Spiel fehlt,
ist es Komfort. Wer die Oberfläche nicht will, soll Schadensanzeige,
Questpfeil, Klickzauber und das automatische Reparieren trotzdem haben
können – das Komplettpaket gibt es mit der Oberfläche.

`defaultEnabled = "ui"` (Schadensanzeige, Erinnerungen): von Haus aus an,
wenn die Oberfläche an ist, sonst aus. Wer „Nein“ zur Oberfläche sagt,
bekommt kein Fenster, das er nicht gewählt hat – und die Anzeige des
Spiels wird nicht ausgeblendet. Eine ausdrückliche Wahl gilt in beiden
Fällen.

Klickzauber und Makro-Helfer sind seit 6.9.0.0 **Seiten im Komfort**; ihre
Einstellungen bleiben, wo sie immer lagen (Seiteneintrag `store =
"groupframes"` bzw. `"actionbars"`, `NewBuilder(def.store or key)`), nichts
Gespeichertes geht beim Umzug verloren. Ohne die Gruppenrahmen von
WeintCodex gelten die Klickzauber auf den Rahmen des Spiels
(`CC.GameFrames()`; neu angewendet bei `GROUP_ROSTER_UPDATE`), mit eigenen
Kacheln nicht – die des Spiels sind dann versteckt. Ist der Komfort aus,
gilt keine Belegung.

`ui`-Module **ersetzen** Blizzard-Rahmen. Einen ersetzten Rahmen im
laufenden Spiel sauber zurückzugeben, ist ohne Taint-Risiko nicht zu
haben – deshalb gilt jede Änderung an ihnen erst nach dem Neuladen, und
das Fenster sagt das (Fußleiste: „Wirkt nach dem Neuladen“ mit Knopf).

## Vorbild und Grenze

Aufbau, Funktionsumfang und Voreinstellungen folgen **EllesmereUI 9.2.6**
– Seitenleiste mit Gruppen, Kopf mit Modulschalter, Reiter,
zweispaltige Zeilen, Entsperrmodus; die Zahlen der Voreinstellungen
(Plakettenhöhe 17, Zielrahmen 181 breit, Stufe links auf der Plakette
usw.) stehen jeweils mit „Vorlage:“ am Wert.

**Übernommen sind Ideen, Optionsnamen und Zahlen – kein Code und keine
Grafik.** EllesmereUI steht unter einer eigenen Lizenz mit „all rights
reserved“. Seine Texturen, seine Schrift (Expressway, ein kommerzieller
Font) und sein Code gehören nicht in dieses Repository. Eigene Grafiken
– Questpfeil, Balkenglanz (`bar`), weicher Schein (`glow`,
`glow_wide`), Zielmarke (`targetmark`), Maske ums Charaktermodell
(`softmask`), Symbole – entstehen aus
`.github/scripts/make_ui_media.py`, alle weiß bzw. grau und im Spiel
eingefärbt. Die schmale Schrift der Spielwelt ist **IBM Plex Sans
Condensed** (OFL, dieselbe Familie wie der Rest; `WeintCodex.Fonts.hud*`)
– sie übernimmt die Rolle, die Expressway bei der Vorlage hat.

Farben und Schriften sind die von WeintCodex („Graphit“). Die
Spielweltfarben (feindlich, neutral, Boss …) stehen als
`WeintCodex.GameColors` in `core/ui.lua` – neben der Palette, nicht in
ihr. Boss und Elite sind ausdrücklich **nicht** violett (die Vorlage
färbt sie so): eine violette Plakette läse sich als „ausgewählt“.
`cast` (Fortschritt) und `targetRing` (Fokusrahmen) tragen den Akzent,
weil sie genau das sind, wofür er steht.

## Dateien

| Datei | Aufgabe |
|---|---|
| `ui/kit.lua` | Speicher, Modulregister, Hauptschalter, Kampfsperre, Schrift, **Stil 2.0** (`NewBar`, `Glow`, `Kachel`), Rahmen, **Verschieben** |
| `ui/profile.lua` | *(6.9.0.0)* Layout des Bearbeitungsmodus und Spieleinstellungen von vorher merken, beim Ausschalten zurückgeben |
| `ui/layout.lua` | **wo alles steht**: die Standardpositionen aller beweglichen Rahmen (`UIKit.LAYOUT`, `UIKit.Layout`) |
| `ui/presence.lua` | **Ruhe, Bereit, Kampf**: Deckkraft außerhalb des Kampfes |
| `ui/testmode.lua` | **Testmodus**: Beispieldaten für Ziel, Fokus, Gruppe, Zauberbalken, Schadensanzeige |
| `ui/editmode.lua` | **Gestaltungsmodus**: Leiste, Raster, Einrasten, Pfeiltasten, Doppelklick zu den Einstellungen; Brücke zum Bearbeitungsmodus des Spiels (6.9.0.5) |
| `ui/castbar.lua` | **ein** Zauberbalken für Plaketten und Einheitenrahmen |
| `ui/nameplates.lua` | Gegnerplaketten |
| `ui/unitframes.lua` | Spieler, Ziel, Ziel des Ziels, Fokus, Begleiter; Porträt als 3D-Modell oder Bild, bei Spieler und Ziel auch animiert im Balken (6.20.0.0) |
| `ui/setup.lua` | **Einrichtung beim ersten Mal**: stellt alles – Layout „WeintCodex“ im Bearbeitungsmodus mit jedem Rahmen des Spiels an festem Platz (`K.GAME_LAYOUT`), Chatfenster, einige Spieleinstellungen, eigene Rahmen –, danach neu laden (`/wcui einrichten`, prüfen: `/wcui einrichten pruefen`) |
| `ui/gamegroup.lua` | **Gruppenrahmen des Spiels im WeintCodex-Stil** (Standard seit 6.6.0.9): nur sie zeigen HoTs, Buffs, Schilde und Debuffs im Kampf |
| `ui/clickcast.lua` | **Klickzauber**: Maustaste + Zusatztaste wirkt einen Zauber auf die Einheit des Rahmens (Reiter der Gruppenrahmen) |
| `ui/questarrow.lua` | Questpfeil |
| `ui/maproute.lua` | Route und Schiffslinien auf der Weltkarte (6.32.1.0): eigene Ebene, `CreateLine`, nur bei Änderung neu |
| `ui/dungeonmm.lua` | Lageplan der Dungeons (1.0.11.0, Wunsch: „Karten für alle Dungeons, so wie das Addon“ – DungeonNav, keine Lizenz: weder Code noch Daten, nur die Idee): Draufsicht aus den Minikarten-Bildern des Forever-Clients, Daten `data/dungeonminimap.lua` erzeugt von `.github/scripts/import_dungeonminimap.py` (Tabellen Map/WMOMinimapTexture, Dateien WDT/ADT-obj0/WMO/BLP über wago.tools, Produkt `wowf`, Build 1.60.1.71139; nur Dateinummern). Rechnung gegen die MODF-Grenzen geprüft (Fehler 0), Bilder der Gebäude um 90° im Uhrzeigersinn gespeichert, gedreht über die Ecken der Textur (`MM.Corners`, SetRotation verzerrt nicht-quadratische Bilder). Ebene 0 der Dungeonkarte, davor die bisherigen; Ebenen nach Höhenlücken (`levels`), ab Werk schräg gestapelt (`MM.ANGLE` 30°, `MM.TILT` 0,55, angehoben je Ebene, `MM.Quad` für Drehung + Stauchung; Knopf „Flach“/„Gestapelt“, Pfeil mitgedreht), „Alle“ oder eine, mit eigener Lage springt die Ebene mit (`MM.Follow`), bis der Spieler wählt. Ausschnitt um die großen Gebäude (`ext`), einfarbige Geländeplatzhalter beim Import weggelassen. Bosse aus `data/dungeonpins.lua` über die Grenzen ihrer Ebene in Weltkoordinaten (`DM.PinWorld`). 28 Dungeons, 2710 Bilder, 152 KB. Im Spiel nicht geprüft. |
| `ui/interacthint.lua` | Mahnung „Interaktionstaste ohne Taste“ schließen (1.1.13.0, Meldung „das nervt“): Glitzern und Angeln setzen `SoftTargetInteract` ohne Tastenbelegung, das Spiel mahnt dann bei jedem Objekt. Geschlossen wird nur der Hinweis mit dem Text `INTERACT_KEY_TUTORIAL_NO_INTERACT_KEY_ASSIGNED` (HelpTip oder `NPE_TutorialPointerFrame`, angehängt per `hooksecurefunc`, Rahmen über Text gesucht, nur beim Anlass). Ohne Schalter, nie eine Taste belegt; `/wcui prüfen` zeigt, ob eingehängt und wie oft geschlossen. Im Spiel nicht geprüft. |
| `data/raidmaps.lua` | Raidkarten (1.1.10.0, Wunsch: „bau die Raidkarten aus MapUtils ein“): **erzeugt** von `.github/scripts/import_raidmaps.py` aus `data/forever/instances.lua` von MapUtils (GPL-3.0, **nur Daten**: Dateinummern der Kacheln mit Lage und Größe, `community`) – Hyjal Summit (2981, vier Ebenen: Gipfel, Höhlen mit 40 Kacheln, Smaragd-Vorkammer gespiegelt `flip`, Traumgebundener Gipfel) und Barrow Deeps (3052, eine Ebene). Neue Art von Ebene `place = { {fid, x, y, w, h}, … }` in einer Fläche `w`×`h` neben `tiles` (Raster 1002×668) und `files` (Zeichnungen); `DM.Layout` skaliert die Fläche ins Fenster, `DM.ShowFloor` legt fehlende Texturen nach und blendet überzählige aus. In `WeintCodex.DungeonMapData.MAPS` gemischt, nur wo die Instanz noch keine Karte hat. Raidseite: Knopf „Karte öffnen“ (`DM.HasInstance`/`DM.ShowInstance` über `raid.instance`). Die Bilder liefert der Client – eine Kachel, die er nicht kennt, bleibt leer. Bosspunkte aus `shared/InstancePins/instance_map_pins.lua` derselben Fassung (Lage + NPC-Nummer, Ebenenschlüssel `2981_2` → `2981002`), über die NPC-Nummer in `data/raids.lua` dem Boss zugeordnet, als `WeintCodex.RaidPins` **getrennt** von `WeintCodex.DungeonPins` (dort ist Feld 1 ein Dungeon – Codex-Verweise und Boss-Erkennung lesen es so); `DM.Pins` liest beide, `DM.Boss` fällt auf `RaidData.Get` zurück, Rechtsklick öffnet die Schlachtzugseite. 20 Punkte: Barrow Deeps alle acht, Hyjal 12 von 13 – der Punkt mit NPC 250081 fehlt, weil `data/raids.lua` für Time-Lost Battalion keine NPC-Nummer hat (vermutlich derselbe, nicht belegt). Im Spiel nicht geprüft. **1.1.13.0 (MapUtils 1.10.43):** Hyjal zeigt dort jetzt die Zeichnungen von Santiago Reyes; die Kacheln des Clients stehen nur noch in `data/classic/instanceminimap.lua` (`MM.maps`), die Bosspunkte gelten für die Zeichnung. Der Importer nimmt für solche Ebenen die Kacheln von dort (nur Schlachtzüge aus `data/raids.lua`), die Lage eines Punkts aus `minimap = {x, y}`, sonst umgerechnet wie MapUtils (Zeichnung → Welt über die Grenzen in `shared/InstanceMap/instance_pos_data.lua`, Welt → Kachelbild über `wx`/`wy`/`ps` bzw. `affine`) – Gegenprobe: höchstens 0,013 Abstand zu den Punkten von 1.10.39. Die Höhlen heißen dort jetzt „The Undergrove“. **1.1.13.0 (Wunsch: Santiagos Hyjal-Zeichnungen):** seine vier Zeichnungen sind auf sreyesmaps.com veröffentlicht (`/mapas/la-cima-hyjal`); die Bilder kommen unverändert aus MapUtils' `media/2981*.blp` (dort mit Nennung, Wasserzeichen sichtbar – derselbe Weg wie Atal'Hakkar 1.0.10.8, der Abruf von seiner Seite selbst lief hier nicht), gepackt mit `make_dungeonmaps.py` (4 × 384 KB). Der Importer setzt eine Zeichnung als Ebene **vor** die Kacheln, nur wenn `media/dungeonmaps/<Schlüssel>_a/_b.blp` liegt; Bosspunkte darauf ohne Umrechnung, so wie MapUtils sie für das Bild führt. Gegenprobe: alle 13 Punkte sitzen auf den Plattformen der Zeichnungen (Bild mit eingezeichneten Punkten geprüft). Hyjal hat damit acht Ebenen: 1–4 Zeichnungen („Karte: Santiago Reyes …“), 5–8 Gelände aus Kacheln („Gelände aus den Kartenbildern des Spiels“ – seit 1.1.13.0 tragen alle Kachel-Ebenen diese Zeile). 34 Punkte. **1.1.16.0 (Update_14_12, MapUtils 1.10.49):** dasselbe für Barrow Deeps – drei Zeichnungen (Barrow Deeps, Vor'danaar Prison, The Shadow Expanse; veröffentlicht unter `/mapas/las-cavernas-del-tumulo`), gepackt wie Hyjal (3 × 384 KB). MapUtils verteilt die acht Bosse jetzt auf die drei Ebenen; die beiden Gefängnisebenen haben keine eigenen Kacheln und zeigen als Gelände die der ersten (`MM.art["3052_2"] = {3052, 0}`). `import_raidmaps.py` legt deren Bosse darum über ihre eigenen Grenzen auf die geteilte Kachel-Ebene – sonst fehlten dort drei Bosse. Gegenprobe: alle acht Punkte auf den Räumen der Zeichnungen, die drei auf dem Gelände genau wie in 1.10.43. Barrow Deeps hat vier Ebenen, 16 Punkte; zusammen 42. |
| `ui/dungeonpos.lua` | Eigene Lage im Dungeon (1.0.10.6, Idee aus MapUtils, eigener Code): Entfernungen zu Flugmeistern über die Zielverfolgung (`C_SuperTrack.SetSuperTrackedMapPin` + `C_Navigation.GetDistance`), Trilateration (kleinste Quadrate + Gauss-Newton), Daten `data/dungeonpos.lua` (erzeugt von `.github/scripts/import_dungeonpos.py`, `community`). Nur bei offener Dungeonkarte, nie im Kampf (endet bei `PLAYER_REGEN_DISABLED`), nie bei verfolgter Quest (die ließe sich nur mit dem verbotenen `SetSuperTrackedQuestID` zurückgeben), jede Änderung über `K.QuietMap`; Kartenmarke/Wegpunkt kommen zurück. Unter 4 Entfernungen oder Rest > 12 yd: kein Punkt. Schalter `dungeonPos` auf der Seite „Karte“, Stand in `/wcui dungeonkarte`. **Pfeil (1.0.10.7**, Spieler: „besser wieder der Spielerpfeil“; im Tempel gemessen: Lage stimmt, `GetPlayerFacing` in der Instanz leer): Richtung aus der Bewegung zwischen zwei Lagen ab `DP.HEAD_MOVE` = 8 yd (`DP.Heading`), bis dahin der Punkt; Drehen auf der Stelle sieht sie nicht. **1.0.10.9** (im Tempel: „immer noch ein Punkt“): nach dem Zielwechsel antwortet die Navigation noch kurz mit der Entfernung zum vorigen Ziel; im Stehen fing „gleicher Wert“ das ab, beim Laufen nicht – fast jede Lage wurde verworfen (nachgebildet: 99 von 100). Jetzt muss eine Entfernung zur letzten Lage passen (`DP.Plausible`: `DP.JUMP` 15 yd + `DP.SPEED` 12 yd/s, nur bis `DP.TRUST_AGE` 5 s), ohne solche Lage wird erst `DP.SETTLE` 0,25 s nach dem Wechsel gelesen. `/wcui dungeonkarte` zählt „alt“ und nennt die Richtung. **1.0.10.10** (Spieler zeigte DungeonNav, bei dem der Pfeil geht – keine Lizenz, darum nur Ideen, eigener Code): Geschwindigkeit aus der *Änderung* der Entfernungen (je Messpunkt zwei Messungen, Rate = Richtung zum Punkt · Geschwindigkeit, kleinste Quadrate über ≥ 3 Punkte, `DP.Velocity`), daraus die Richtung ab `DP.HEAD_SPEED` 1,5 yd/s; ältere Entfernungen damit auf „jetzt“ umgerechnet, Lage bis `DP.AHEAD` 0,3 s vorausgeschätzt (`Ahead`, auch in `DP.Plausible`); `PLAYER_STARTED_MOVING`/`PLAYER_STOPPED_MOVING` setzen die Geschwindigkeit zurück (`DP.Motion`); 6 statt 10 Messpunkte im Umlauf. Richtung über 8 yd Weg bleibt Ersatz **1.0.17.4 – Lage aus dem Bildschirm** (Client 1.60.1.71309: `GetDistance` in Instanzen stumm; MapUtils 1.10.11 und DungeonNav lesen seitdem die Bildschirmlage der Marke; Verfahren übernommen, eigener Code): `DP.ReadScreen` (`C_Navigation.GetFrame`/`HasValidScreenPosition`/`WasClampedToScreen`, Mitte in Einheiten von UIParent, festgeklemmt = keine Messung), Messpunkte Flugmeister + Gebietspunkte (`POIS`, AreaPOI) in 16 Fächern um die Mitte der Instanz (`DP.ScreenPool`), mit bekannter Lage nur die sichtbaren (`DP.VisibleAnchors`); Kameramodell wie dort (senkrecht `cameraFov`×0,6, Brennweite aus der Bildschirmhöhe, Kamera schaut im Abstand `GetCameraZoom` auf die Figur); Pose x/y/z/Drehung/Neigung mit Levenberg-Marquardt (`DP.FitPose`, Puffer, keine Tabelle je Schritt), ohne Vorwissen Startwerte aus jedem gesehenen Punkt (`DP.SolveScreen`); erste Lage ab 4 Punkten, danach ab 3; Rest > 2,5 px, außerhalb der Kartengrenzen + 250 yd oder Sprung > 80 yd: verworfen. Richtung = Drehung der Kamera. Grenze: Schaut man in eine Richtung ohne Messpunkte (bei den östlichen Königreichen oft nach Osten), gibt es keine Lage; die Randmessungen von MapUtils (festgeklemmte Marken als Richtungshinweis) fehlen noch. |
| `ui/navmesh.lua` | Geländekarte (6.32.0.0): Laufweg über `data/nav/*.lua` (erzeugt von `.github/scripts/import_nav.py`), Zellen im Start-/Zielabschnitt, A* über Eingänge, Coroutine 2 ms/Bild; `NV.Path`/`NV.Steer` für Pfeil und Minikarte. Ohne Höhen und Ebenenübergänge: der Client nennt keine eigene Höhe (gemessen 6.32.0.0), also wäre keine Ebene wählbar. **Seit 1.0.10.1** aus dem Live-Client gebacken (Shortest Path Forever 1.45.x, Format 4, mmaps von TrinityCore): `import_nav.py` rechnet das neue Format in das alte um, der Code im Spiel bleibt gleich – Schritte im Gitter und Übergänge der Ebenen nur, wenn sie in beide Richtungen gehen; Sprünge über mehrere Zellen entfallen. Offline gegen die Beta-Karte verglichen (300 zufällige Strecken): keine Strecke verloren, 45 neu gefunden, Wege im Mittel kürzer; 21 statt 14 MB. Danach `scan_nav_edges.lua` neu laufen lassen (Knotennummern ändern sich). Speicher (1.0.10.1, Bericht /wcui speicher: 17,7 MB im Zwischenspeicher, mehr als die Karte selbst): Übergänge der Ebenen flach (`sf.lkAt`/`sf.lkL` statt einer Tabelle je Knoten – Ironforge 1,4 MB → 0,8 MB), `NV.Trim` auf `NV.CACHE_IDLE` Wegenetze und `NV.CELLS_IDLE` Gitter. **1.0.10.3** (Bericht: Geländekarte 323 KB/s Abfall, weniger Bilder je Sekunde): nach *jeder* Suche geräumt hieß, die nächste entpackte alles neu – jetzt erst nach `NV.IDLE_TRIM` ms ohne Suche (`NV.IdleTrim` aus `NV.Path`), `NV.CELLS` = 24; der Aufbau der Ebenen legt keine Tabelle je Übergang mehr an (feste Arbeitslisten). Offline bei 120 Neusuchen: 1.0.10.0 75 MB, 1.0.10.2 387 MB, jetzt 60 MB Abfall; im Leerlauf ~7 MB, Ergebnisse gleich. **Straßen (1.0.10.4**, Wunsch: „Wege priorisieren statt durch die Prärie“): Feld `road` je Abschnitt (Straßenanteil 0–63 je Zelle aus `Data/RoadCells.lua`, Ausnahmen je Knoten nach „|“), Kanten tragen Kosten × Aufschlag (`Data/RoadEdges.lua`, `D.offroad` 1,5 = Voreinstellung von Shortest Path) in pos+3, die echte Länge in pos+5 (`scan_nav_edges.lua` liest pos+5); Straßenkanten dazu, Grundkanten nie gekürzt. Im Spiel: `RoadF` in `NV.Grid` und `NV.Bridge`, Glätten (`Pull`) kreuzt nie mehr Zellen abseits als das ersetzte Stück; Schätzung zum Ziel × `st.hw`, veraltete Einträge der Suche übersprungen (sonst scheiterten lange Suchen an `NV.MAX_EXPAND`). Offline über 300 Strecken: Straßenanteil 7,4 → 18,7 %, Wege +1,4 %, keine verloren; Aufschlag 2,0 geprüft und verworfen (157 m → 895 m). Ohne Straßendaten Ergebnis gleich wie vorher. Daten 23,7 statt 20,9 MB. **Feindliche Orte (1.0.10.7**, Spieler: „Route durch Städte der anderen Fraktion“): Orte = Flugmeister der anderen Fraktion aus `data/travel.lua` mit Umkreis `NV.HOSTILE_R` 150 (Hauptstädte `NV.HOSTILE_CITY` 350/500); steht ein eigener oder neutraler Flugmeister innerhalb `NV.HOSTILE_SHARED` (Beutebucht), ist der Ort nicht feindlich. Ein Meter darin kostet `NV.HOSTILE` = 4: im Gitter über `RoadF` (Zellenmenge `cl.hzSet`, mit dem Gitter entpackt), im Wegenetz je Kante nach Ziel und Mitte, beim Glätten wie Zellen abseits der Straße. Kein Verbot – liegt das Ziel im Ort oder führt kein anderer Weg hin, geht die Route trotzdem hindurch. Ohne bekannte Fraktion kein Aufschlag. Offline über 300 Strecken: keine verloren, Suche 5–7 % länger; Wegkreuz und Tarrens Mühle für die Allianz jetzt ≥ 150 m Abstand. Neue Forever-Gebiete ohne Flugmeister in den Reisedaten (Shendralas) kennen keine feindlichen Orte |
| `ui/route.lua` | Routenplaner des Questpfeils (seit 6.31.2.0 auf `data/travel.lua`, erzeugt von `.github/scripts/import_travel.py`): Flug nur über vom Client gemeldete Flugpunkte (Flugkarte, `nodeID`), Flugzeiten je Strecke/gemessen, echte Laufstrecken zwischen festen Orten, Fahrpläne mit gemessenem Takt, seit 1.0.17.0 sonst nach der Uhr des Servers (`RT.ClockAnchor`, `data/transport_times.lua` aus `.github/scripts/import_transporttimes.py`: Platz im Umlauf = Unixzeit-ms mod 2^32 mod Umlauf; seit 1.1.0.2 geht der Fahrplan vor und gibt den Umlauf vor, Messung nur für Linien ohne Fahrplan, geteilt wird nur Gemessenes; ohne passende Linie „Fahrplan unbekannt“), Ruhestein/Teleports, Inseln; Linie auf der Minikarte (dem Gelände folgend mit `ui/navmesh.lua`); Abfahrtszeiten teilen über `WCRT` (6.32.0.0); Ruhestein aus Rasten im Bindeort |
| `ui/flighttimer.lua` | Flugzeit (6.54.0.0): Ziel vom Klick (`TakeTaxiNode`), Dauer gemessen > Routenplaner > `data/travel.lua`, sonst „unbekannt“. **Seit 1.4.0.0** nach dem Verhalten des Flugtimers von Naowh Forever (all rights reserved, eigener Code): Halte aus `GetNumRoutes`/`TaxiGetNodeSlot`, Ankunft je Halt (Etappen kontoweit in `SavedData.flightLegs`, gemessen über die Position auf der Flugkarte gegen die Lage des Halts, `FT.REACH`; sonst Direktflug derselben Strecke, auf die gemessene Gesamtzeit skaliert; ohne Zeit keine Zahl), „Landen“ über `TaxiRequestEarlyLanding` (ungemessen auf Forever; fehlt die Funktion, fehlt der Knopf; danach wird die Gesamtstrecke nicht gemessen), „Spiele“ öffnet `FG.Ask`. Im Takt keine neue Tabelle (`FT.marks`). **Seit 1.1.14.0 bewegt** (Wunsch „Animationen von links nach rechts“): Balken je Bild aus der Uhr (`FT.Part`/`FT.Animate` im `OnUpdate`, Texte weiter im 0,25-s-Takt), Akzentverlauf, leuchtender Kopf, Lichtstreif beschnitten auf das Geflogene (`SetClipsChildren`), Schimmer auf der Kachel, Halte hinter dem Kopf leuchten und blitzen beim Erreichen einmal auf (`_lit`), Einblenden von links (`OnShow`), Restzeit golden ab `FT.SOON`. Unbekannte Dauer: kein Kopf, kein Fortschritt, nur wanderndes Licht. Je Bild nichts angelegt (Prüflauf misst es). Verlauf/Animationen in `pcall`; fehlen sie, bleibt der einfarbige Balken. |
| `ui/comfort.lua` | Komfortfunktionen |
| `ui/automark.lua` | Automark (6.8.1.0): Tank und Heiler beim Betreten einer Instanz markieren – seit 6.9.0.2 über einen Knopf (Markieren ist geschützt) – Seite im Komfort |
| `ui/macros.lua` | Makro-Helfer (6.8.1.0): was, auf wen, welcher Zauber → Makrotext mit Erklärung, anlegen/ersetzen/aufnehmen – Seite der Aktionsleisten |
| `ui/dispel.lua` | Entfluchen auf Klick (6.8.1.0): Zauber der Klasse gegen Flüche, Gifte, Krankheiten, Magie auf Zusatztaste + Links/Rechts der Klickzauber |
| `ui/options.lua` | das Einstellungsfenster und das Modul „Allgemein“ |

Neue Bausteine in `core/ui.lua`: `CreateDropdown` (Auswahlliste, eine
Liste für alle Felder) und `CreateColorSwatch` (Farbfeld, öffnet den
Farbwähler des Spiels).

## Speicher

Ausschließlich `WeintCodex_SavedData.ui` – keine neue SavedVariable.

```
ui = {
  enabled   = true|false,          -- Hauptschalter (ganzes Konto)
  asked     = true,                -- Frage beim Einloggen beantwortet
  profiles  = {                    -- seit 6.12.0.0, ui/profiles.lua
    [name] = {
      modules   = { [modul] = { enabled = , <nur Abweichungen vom Standard> } },
      positions = { [rahmen] = { point, relPoint, x, y } },
    },
  },
  profileOf = { ["Name-Realm"] = name },  -- ohne Eintrag: "Standard"
  before    = { layout = { name = } | { preset = n } | nil },  -- 6.9.0.0, ui/profile.lua
  cvars     = { [name] = { orig, set, owner } },               -- 6.9.0.0, ui/profile.lua
}
```

**Profile (seit 6.12.0.0, Beta-Test: „ein großer Vorteil, wenn man
mehrere Charaktere hat“).** Einstellungen der Module und Plätze der
Rahmen stehen je Profil; jeder Charakter nutzt eins, mehrere können eins
teilen. Beim ersten Laden zieht, was bis 6.11.0.4 unter `ui.modules`/
`ui.positions` für alle galt, nach „Standard“. Regeln:

- `UIKit.Profile()` liefert das Profil der **Sitzung** – beim ersten
  Zugriff gewählt (`ui.profileOf[CharKey]`, sonst „Standard“), danach
  fest bis zum Neuladen. Laufende Module lesen nie mitten im Spiel aus
  einem anderen. Wählen, Kopie anlegen, Übernehmen und Zurücksetzen des
  laufenden Profils verlangen ein Neuladen (`K.MarkReload`).
- „Standard“ gibt es immer (`Root` legt es notfalls an), es lässt sich
  weder umbenennen noch löschen; wessen Profil gelöscht wird, landet dort.
  Gelöscht wird nur, was weder läuft noch gewählt ist.
- Nicht im Profil (ganzes Konto): Hauptschalter, Willkommen, `before`/
  `cvars` (`ui/profile.lua`), Minikartensymbol (`launcher`), verfolgte
  Quests (`questWatch`), Fensterplätze (`windowPos`), `migrated`.
- Wer direkt in den Speicher greift, nimmt `UIKit.Profile().modules`/
  `.positions` – nie `Root().modules` (gibt es nicht mehr).
- Seite: Allgemein → Profile, auch `/wcui profil`. Wählen, „Als Kopie
  anlegen …“ und „Neues Profil frisch …“ (seit 1.1.26.0 mit Namensdialog
  `PR.AskName`, vorbelegt mit dem Namen des Charakters; leer, vergeben
  oder zu lang lässt den Dialog offen und sagt warum), „Profil
  umbenennen“ (Auswahl aller außer „Standard“, nicht nur des gewählten),
  Einstellungen übernehmen von, Profil zurücksetzen, Profil löschen
  (beide mit Rückfrage), dazu wer es nutzt und ob ein Neuladen aussteht.
- **Charakter ohne Realm (1.1.26.0, Bericht: „Kopie legt Profile an, die
  ich nicht auswählen kann“):** nennt der Client keinen Realm und hat das
  Konto Charaktere auf mehreren Realms, gab `K.CharKey()` nil – `PR.New`
  legte „Profil“, „Profil 2“ … an, `PR.Choose` tat still nichts. Steht
  fest, dass der Realm sich nicht bestimmen lässt
  (`WeintCodex.Names.RealmUnknown`), ist der **Name allein** der
  Schlüssel (`K.RawCharKey`; zwei gleichnamige Charaktere auf zwei Realms
  teilen dann die Wahl – geraten wird der Realm trotzdem nicht). Kommt der
  Realm wieder, zieht `K.CharKey` die Profilwahl auf „Name-Realm“ um. Ohne
  jeden Namen legt `PR.New` nichts an und `PR.NO_CHAR` sagt es im Chat.
- **Frage beim Einloggen (seit 6.12.0.1):** einmal je Charakter ohne
  eigene Wahl und ohne Antwort (`ui.profileAsked["Name-Realm"]`), nur mit
  Oberfläche, nie vor oder neben dem Willkommen, nicht neben dem Hinweis
  auf ein Update, nach `/reload` nur, wenn der Client speichert, nie im
  Kampf (`PR.ShouldAsk`/`PR.MaybeAsk`). Antworten: eigenes Profil anlegen
  (dann „Jetzt neu laden“), Profil wählen (nur mit Auswahl), „Standard“
  behalten; „×“/Esc heißt später, bis zum nächsten Einloggen.
- Rückweg: Eine Version vor 6.12.0.0 findet `ui.modules` nicht mehr und
  startet mit den Voreinstellungen (die Daten bleiben unter
  `profiles.Standard`).

`UIKit.Set` speichert **nur, was vom Standard abweicht**. Ändert sich
eine Voreinstellung, zieht sie bei allen nach, die den Wert nie
angefasst haben. `load_test.lua` prüft beides.

## Geheime Werte (Client 12.x)

Forever läuft nach allem, was bekannt ist, auf dem 12.x-Unterbau. Dort
sind im Kampf Lebenspunkte, Stufe, Zauberzeiten, „unterbrechbar“ und
anderes **secret**: man darf sie an `StatusBar:SetValue`,
`FontString:SetText`/`SetFormattedText` weiterreichen, aber nicht
vergleichen, nicht rechnen, nicht auf Wahrheit prüfen.

Die Regeln im Code:

* **`type(x) == "nil"`** statt `x == nil` – ein Vergleich mit einem
  geheimen Wert ist ein Fehler, `type` nicht.
* **kein `a or b`** auf Werten vom Client – `or` prüft `a` auf Wahrheit.
* **`SetFormattedText`** statt `..` zum Zusammensetzen.
* `UIKit.Plain(x)` liefert `nil` für einen geheimen Wert, `UIKit.Bool(x, fallback)`
  einen Wahrheitswert mit ausdrücklichem Rückfall.
* Zauberbalken: `UnitCastingDuration` + `StatusBar:SetTimerDuration`,
  Farbe über `C_CurveUtil.EvaluateColorValueFromBoolean`, Rahmen über
  `SetAlphaFromBoolean`. Fehlt das, wird mit Millisekunden gerechnet –
  **nur wenn sie nicht geheim sind**. Fehlt beides, steht der Name ohne
  Fortschritt da.

## Was der Client verschweigt, bleibt verschwiegen

Dieselbe Regel wie im ganzen Addon (`docs/invariants/data-integrity.md`):

* Eine Stufe, die der Client nicht nennt → `??`, nie `0`.
* Questpfeil in einer Instanz → „Position unbekannt“, nie „0 m“.
* Quest ohne Ort auf der Karte → seit 1.1.10.3 erst der Bestand (`QA.OwnQuestLocation`: erfüllt der Abgabe-NPC, offen die Ziele aus `data/questdb.lua`, nur wenn der Client nichts nennt), dann „Ort unbekannt“.
* Haltbarkeit ohne Auskunft → keine Warnung (`LowestDurability()` ist
  `nil`, nicht 100 und nicht 0).

## Forever-Wissen aus der Vorlage

EllesmereUI ist gegen den Forever-Beta-Client (1.60.x) gelaufen. Was
dort im Code steht, ist ein **Bericht über** den Client, kein Blick
hinein – dieselbe Einordnung wie `community` in `data/sources.lua`:

* **Kombopunkte gehören dem Ziel** (wie in Classic). `UnitPower` meldet
  beim Zielwechsel noch den alten Stand; gelesen wird
  `GetComboPoints("player", "target")`. Nur Schurke und Druide
  (Katzengestalt) haben eine Klassenressource.
* **Secure-Snippets fehlen** im Beta-Client (`loadstring_untainted`) –
  die Vorlage schaltet deshalb Schlachtzugsrahmen ab. Die Einheitenrahmen
  hier brauchen keine Snippets (nur `SecureUnitButtonTemplate` und
  `RegisterUnitWatch`).
* **SavedVariables speichern im Beta-Client nur manchmal.** Das betrifft
  jedes Addon, auch WeintCodex – eine Einstellung, die nach dem
  Neuladen „weg“ ist, ist dann kein Fehler dieses Addons.
* Die Vorlage erkennt Forever an der Schnittstellennummer **16001**
  („1.60+“) und führt sie in ihrer `.toc` neben 120000. Seit 6.0.0.0
  steht sie auch in `WeintCodex.toc` – neben 120000, für den Fall, dass
  der Bericht nicht stimmt.

## Neuladen ist geschützt

Auf Forever ist `Reload()` für Addons gesperrt: `ReloadUI()` oder
`C_UI.Reload()` aus Lua endet in `ADDON_ACTION_BLOCKED` (im Beta-Client
gemeldet mit 6.0.0.0, behoben in 6.0.0.1). Erlaubt ist nur, was der Spieler selbst auslöst.
Jeder „Neu laden“-Knopf – hier, in den Einstellungen, bei den
Materialien und auf der Anmeldeseite – geht deshalb über
`WeintCodex.AttachReload` (`core/ui.lua`): ein unsichtbarer
`SecureActionButton` (bis 6.4.1.0 `InsecureActionButton` – der darf im
Beta-Client kein Makro mehr ausführen, `ADDON_ACTION_FORBIDDEN`) über dem sichtbaren Knopf führt das Makro
`/reload` aus. Im Kampf wird er erst danach scharf und sagt bis dahin im
Chat, dass `/reload` zu tippen ist.

**Es gibt keine Funktion, die „jetzt neu lädt“.** Jeder Aufruf ohne
Klick wäre genau der blockierte Fall. `load_test.lua` sucht in `core/`,
`modules/` und `ui/` nach `ReloadUI(` und `C_UI.Reload` und schlägt an.

## Die Module seit 6.0.0.3 – und ihre Grenzen

Jedes Modul ist so gebaut, wie der 12.x-Unterbau es Addons erlaubt. Wo
das weniger ist als bei der Vorlage, steht es hier und auf der
Einstellungsseite des Moduls.

| Modul | Was es tut | Grenze, und warum |
|---|---|---|
| Auren (`ui/auras.lua`) | **ein** Baustein für Plaketten, Zielrahmen, Gruppenrahmen | 12.1: Addons lesen Auren nicht mehr selbst. Wo es den **Auren-Container** des Spiels gibt (`CreateFrame("AuraContainer", …)`), füllt das Spiel die Symbole – ohne geheime Werte in Lua. Sonst `GetAuraDataByIndex` in `pcall`. Keine Liste einzelner Zauber zum Filtern: das Spiel zeigt Lua die Auren nicht. |
| Questfortschritt auf Plaketten | „8/10“ links vom Namen, wenn der Gegner zu einer eigenen Quest gehört | Aus den Tooltipdaten (`C_TooltipInfo.GetUnit`), nur Quests aus dem eigenen Log (`C_QuestLog.IsOnQuest`). Geheim = unbekannt: ohne lesbaren Stand steht „!“, nie eine geratene Zahl. Nicht in Instanzen. |
| Auren-Zustand | `UIAuras.StatusText()`: welcher Weg, wie viele Container, erster Fehlschlag je Schritt; steht auf der Seite „Auren“ und geht einmal in den Chat | In 6.0.0.5 zeigte das Spiel keine Auren, und niemand sah warum (alles in `pcall`). Seit 6.0.0.6 wird der Container **vor** der ersten Gruppe verankert; scheitert `AddAuraGroup`, folgt ein vereinfachter Versuch. |
| Restzeit auf Auren-Symbolen | Sekunden oben links am Symbol | Engine-Weg: `SetDurationText` – das Spiel zählt selbst, auch geheime Werte. Alter Weg: ein Takt je Objekt, nur solange etwas abläuft. |
| Freundliche Plaketten | Name in Klassenfarbe, wahlweise mit Balken | In Instanzen sind sie für Addons gesperrt (`IsForbidden`) – dort bleiben die des Spiels. |
| Gruppen-/Schlachtzugsrahmen (`ui/groupframes.lua`) | zwei `SecureGroupHeader`, Klassenfarbe, Leben, Reichweite, Aggro, bannbare Debuffs | Ohne Secure Snippets gebaut (fehlen laut Vorlage im Beta-Client): kein `initialConfigFunction`, alle Knöpfe beim Anmelden per `startingIndex` angelegt und außerhalb des Kampfes eingerichtet. Die Seitenleiste des Spiels (Markierungen, Bereitschaftscheck) verschwindet mit den Schlachtzugsrahmen. **Auf Forever ungeprüft.** |
| Aktionsleisten (`ui/actionbars.lua`) | die Knöpfe des Spiels umgestaltet: flach, Rand, Schrift, rote Schicht außer Reichweite, Greifen weg; seit 6.0.0.5 Mikromenü klein unten links, Taschenleiste unten rechts | **Keine eigenen Leisten**: Umblättern bei Haltung/Gestalt/Fahrzeug braucht Secure Snippets. Lage und Größe der Leisten: Bearbeitungsmodus des Spiels. Reichweite als eigene Schicht, damit die Färbung des Spiels (keine Kraft, nicht benutzbar) erhalten bleibt. Mikromenü und Taschenleiste werden nach jedem Anordnen des Bearbeitungsmodus (`ApplySystemAnchor`, `ExitEditMode`) und nie im Kampf gesetzt – seit 6.9.1.0 an ihren Platz aus dem **Gestaltungsmodus** (`hud_micro`, `hud_bags`, Standard in `K.LAYOUT`); bis dahin fest unten links/rechts, verschieben ging nicht (Beta-Test). Ob das Setzen den Bearbeitungsmodus auf Forever unberührt lässt, ist **ungeprüft**; „Wie im Spiel“ schaltet es ab. **Gemessen (04.10.2026, Client 1.60.1, Build 70205, `/wcui prüfen`):** `MicroMenuContainer` und `MicroMenu` sind nicht geschützt (`IsProtected` false) – nicht setzen im Kampf ist Vorsicht, keine Pflicht. |
| Minikarte (`ui/minimap.lua`) | eckig, Rand, Mausrad-Zoom; Koordinaten oben links, Uhr oben rechts, Gebiet unten auf einem Streifen; Knöpfe des Spiels (Verfolgung, Kalender, Post, Schwierigkeit) in einer Spalte links | Knopfnamen wechseln zwischen den Clients – was fehlt, fällt heraus. Die Spalte wird nach `MinimapCluster:Layout` neu gesetzt. | Lage: Bearbeitungsmodus. Die Kompass-*Textur* wird versteckt, nie ihr Elternrahmen (Kampfhilfen lesen daraus die Blickrichtung). `GetMinimapShape` meldet `SQUARE` für Addon-Knöpfe. |
| Chat (`ui/chat.lua`) | Schrift (seit 1.1.11.2 ab Werk die des Spiels, `chat.chatFont = "game"` – die Schriften in `media/fonts` haben kein Kyrillisch/Griechisch in den schmalen Schnitten und keine Zeichen wie ♥ ★ ✓ ♪, das Spiel lässt fehlende Zeichen weg; `"ui"` = eigene Schrift), Hintergrund über Reiter und Text, flache Reiter (aktiver hell mit Strich), Eingabezeile, Knöpfe des Spiels in einer Spalte links (oder weg); seit 1.1.11.4/1.1.11.5 Absicherung beim Verlinken (`CH.OnLink`/`CH.OnClosed`/`CH.Verify`: schließt sich die Zeile beim Shift-Klick, wieder öffnen mit Art, Text und Link, nach 0,15 s nachprüfen, nach `CH.TRIES` Versuchen Fehlerfenster mit „Melden“ und Protokoll `CH.Log`; `/wcui prüfen` → „Chat: Verlinken“; seit 1.1.16.3 nur Links, die `K.ChatSendable` bestehen – sonst setzt WeintCodex nichts ein, weil „Invalid escape code“ beim Enter sonst als Fehler von WeintCodex gilt; alles, was WeintCodex in eine Chatzeile legt, geht durch `K.ChatSafe`, das seit 1.1.16.3 auch `|cnIQ4:`-Links ganz lässt; Knöpfe oben rechts: liegt die Knopfleiste unter einem anderen Rahmen, hebt WeintCodex sie bis Schicht HIGH an (`CH.LiftTabRow`), darüber nie – seit 1.1.27.1 wird ein sichtbares Menü oder ein Dialog darüber nicht mehr gemeldet (meist das Menü, das ein Chat-Knopf selbst geöffnet hat), nur ein leerer Rahmen (`CH.LooksEmpty`), der auch den nächsten Klick binnen `CH.AGAIN_WINDOW` fängt; Protokoll mit `CH.DescribeCover`) | **Keine veränderten Nachrichten** (Kanalnamen, Links, Zeitstempel): Nachrichten können im Kampf geheim sein, ein `gsub` darauf ist ein Fehler, und ein Fehler in `AddMessage` verschluckt die Nachricht. Uhrzeit vor Nachrichten (1.2.0.0, `chat.stamps`): nur die Spieleinstellung `showTimestamps` über `PF.SetCVar`, kein Umschreiben; steht dort schon eine eigene Wahl, bleibt sie bei „hm“. |
| Taschen (`ui/bags.lua`) | alle Taschen in einem Raster, Suche, Sortieren, Gold, Gegenstandsstufe, Qualitätsrand | Knöpfe sind `ContainerFrameItemButtonTemplate` (Benutzen/Verkaufen macht das Spiel); **nie im Kampf angelegt** (sonst „tainted“), deshalb 180 auf Vorrat beim Anmelden. Öffnen folgt den Taschen des Spiels (Haken an `Show`/`Hide`, nicht an `OnShow` – die feuern im versteckten Elternrahmen nie). Die Bank bleibt die des Spiels. |
| Schadensanzeige (`ui/damagemeter.lua`) | bis zu vier Fenster, je mit eigener Messart (Schaden, Heilung, erlittener Schaden, Unterbrechungen, Bannungen, Tode; seit 6.9.0.8 auch pro Sekunde, Absorption, vermeidbarer Schaden, Schaden an Gegnern und **Bedrohung**) und eigenem Zeitraum; Kopfzeile mit Kampfdauer und Symbolknöpfen (seit 6.9.0.8 mit „In den Chat melden“) | Addons bekommen ab 12.0 kein Kampflog: die Zahlen kommen aus `C_DamageMeter` (die Messung des Spiels), Blizzards Fenster geht aus (`damageMeterEnabled = 0`). Fehlt die Messung, steht das im Fenster – keine Nullen. Zahlen über `CreateAbbreviateConfig` (K/M/B, darunter ganze Zahlen): ohne sie gibt `AbbreviateNumbers` Werte unter 1000 ungerundet heraus („16.826086956522“, 6.0.0.4). Fenster flach gespeichert (`w1mode` …), weil `UIKit.Set` Tabellen nur eine Ebene tief vergleicht. |
| Kampfbericht (`ui/damagereport.lua`, 1.2.0.0) | Fenster mit Kampfliste links und vier Ansichten (Überblick, Tode, Deine Zauber, Versuche); dazu in der Aufschlüsselung „Ziele“ und „Tod“, im Tooltip „Auf einen Blick“ | Gelesen wird einmal nach dem Kampf (`DR.CaptureSoon`; Vorschau ohne Spiel: Szene `fight`, `VIEW=over|dead|spells|tries|meter|death`), nie im Kampf und nicht, solange `BM.fight` läuft (wer stirbt, verlässt den Kampf früher); noch geheim → bis zu fünf Versuche. Name und Ausgang kommen aus `BM.Finish` (`DR.BossEnd`), ohne Bosskampf-Seite aus `ENCOUNTER_END`. Derselbe Kampf (`sid` + `login`) ersetzt sich. Gespeichert je nach `keepFights` in `SavedData.dmFights[Name-Realm]`, nichts davon wird gesendet. Fehlt jemand auf einer Liste, bleibt das Feld leer („–“), nie 0. Todesanalyse: `deathRecapID` (nie geheim) → `C_DeathRecap.GetRecapEvents`, Ereignis 1 ist der tödliche Treffer; `deathTimeSeconds = -1` heißt „keine Zeit“. Gegner haben keine GUID, sondern `sourceCreatureID` – ohne sie liefert der Client keine Zauber. **Nachlesen (1.2.0.2, Meldung: Anzeige 0:55, Bericht leer):** `DR.Pull` holt beim Öffnen und nach jedem Kampf, was in `GetAvailableCombatSessions` steht und noch fehlt (die Messung überlebt `/reload`, `DR.mem` nicht); Uhrzeit und Ort sind dann unbekannt (`at = nil`, „früher“), `ord` hält nur die Reihenfolge. „Ziele“ rechnet rückwärts aus `EnemyDamageTaken` (`combatSpellDetails.unitName` ist der Spieler). Krits, Treffer, Uptimes und Überheilung nennt `C_DamageMeter` nicht. |
| Questliste (`ui/questtracker.lua`) | eigene Fläche hinter der Zielverfolgung des Spiels, goldenes Banner weg, Höhe folgt dem Inhalt | Die Liste bleibt Blizzards (taint-empfindlich: Questgegenstände im Kampf); nur ein eigener Rahmen dahinter und durchsichtige Hintergrundtexturen. |
| Questpfeil (`ui/questarrow.lua`) | 3D-Pfeil aus 64 vorgerechneten Ansichten (`media/ui/arrow3d.tga`, erzeugt von `make_ui_media.py`), Farbe grün → gelb → rot nach Abweichung; plant seit 6.6.2.7 selbst (nächstes lohnendes Ziel aus dem Questlog, siehe *Questpfeil: Planen*); als Geist zur Leiche (`C_DeathInfo`); nach dem Abgeben die nächstgelegene Quest – seit 6.6.0.1 nur für den Pfeil (`QA.Chosen`), nicht mehr über `C_SuperTrack.SetSuperTrackedQuestID` (das berührte Blizzards Questverfolgung, im Kampf blockierte das Spiel dann `SetPassThroughButtons`); wählt der Spieler selbst, gilt seine Wahl –, wahlweise schon bei erfüllten Zielen. **Seit 1.0.6.7** laufen Wegpunkt (Zielmarke im Raum) und Questverfolgung im Dungeon über `UIKit.QuietMap`: das Spiel meldet solche Änderungen sofort, noch im Aufruf des Addons, und die Weltkarte baute ihre Nadeln dann als Addon-Code neu (auch geschlossen) – beim nächsten Öffnen im Kampf „Blockiert: SetPassThroughButtons“ (64× gemeldet). Während des Aufrufs sind die betroffenen Ereignisse an `WorldMapFrame`/`BattlefieldMapFrame` abgemeldet; die Karte baut sich beim Öffnen selbst neu auf. Zweite Quelle derselben Sperre: `ToggleWorldMap` aus dem Addon schreibt die Kartennummer der Weltkarte in unserem Aufruf (verunreinigt bis zum Neuladen) – Minikarte-Rechtsklick und Koordinaten-Klick gehen deshalb über `WeintCodex.AttachMapToggle` (Makroknopf, `/click` auf `WorldMapMicroButton`/`MiniMapWorldMapButton`/`QuestLogMicroButton`; ohne solchen Knopf der alte Weg). Offen: `QM.Show` (`C_Map.OpenWorldMap` mit Zone). Messung: `UIKit.MapTaintReport` (`/wcui karte`, Anhang im Fehlerbericht). Nicht im Spiel bestätigt. | Kein Modell im Spiel, sondern Bilder: ein `PlayerModel` ließe sich nicht zuverlässig drehen und färben. Leiche und nächste Quest nur, wo das Spiel einen Ort nennt – sonst „Ort unbekannt“, nie 0 m. |

## Der Willkommens-Assistent (`ui/welcome.lua`, seit 6.9.0.0)

Beta-Test: „Ein Willkommensbildschirm, wo dem Nutzer alles erklärt wird,
ggf. mit kleinen Screenshots … Wenn man sich gegen das UI entscheidet,
soll dennoch eine Abfrage kommen, ob man die Komfortfunktionen haben
möchte. Ein komplettes An-die-Hand-Nehmen.“ Er ersetzt die frühere
Ja/Nein-Frage – einmal je Konto, **nach** der Einführung bzw. dem
Changelog-Popup (`Onboarding.OnClosed`, `Onboarding.IsShowing`), nie im
Kampf. Nach einem `/reload` nur, wenn die Speicherprüfung „ok“ meldet
(`WL.ReloadBlocks`, `WeintCodex.SaveHealth`, seit 6.9.0.1): Beta-Test zu 6.9.0.0 – wer
das Addon in der Sitzung aktualisiert und neu lädt, sah ihn bis dahin
nie (Sperre aus 6.0.0.1 gegen die Frageschleife eines Clients, der nicht
speicherte). Bei „verloren“ oder „unbekannt“ weiter erst beim nächsten
Einloggen – dort wäre die Schleife. Wieder zeigen: `/wcui willkommen` oder
der Knopf „Assistenten zeigen“ auf `/wcui` → Allgemein.

| Schritt | Inhalt |
|---|---|
| 1 Willkommen | was WeintCodex ist, dass zwei Pakete zur Wahl stehen, dass nichts vor „Übernehmen“ geschieht |
| 2 Oberfläche | Vorteile, „Dein Profil bleibt deins“, Galerie mit vier Bildern → „Ohne Oberfläche“ / „Oberfläche verwenden“ |
| 3 Anzeigen | Schadensanzeige, Erinnerungen, Questpfeil – Schalter mit Erklärung, Bild wechselt mit der Zeile |
| 4 Helfer | reparieren, Graues verkaufen, schneller plündern, Automark, Entfluchen (nur wenn `DP.SPELLS` die Klasse kennt); Hinweis auf Klickzauber und Makro-Helfer |
| 5 Bereit | Zusammenfassung → „Übernehmen“ → Bericht und „Jetzt neu laden“ |

**Mit Oberfläche** sind die Anzeigen vorgewählt (Komplettpaket), **ohne**
stehen sie, wie sie sind (`defaultEnabled = "ui"` → aus). Eine frühere
ausdrückliche Wahl gilt in beiden Fällen. Zurückblättern behält die Haken
(`WL.Decide` setzt das Paket nur, wenn sich die Antwort ändert).

**Nichts geschieht vor „Übernehmen“** (`WL.Apply`): erst dann
Hauptschalter (zuerst – davon hängt ab, was Standard ist), Module nur, wo
die Wahl vom Standard abweicht (das Paket bleibt Standard und folgt der
Oberfläche, wenn sie später ausgeht), Helfer, und mit Oberfläche
**gleich die Einrichtung** (`ES.Apply`, falls es das Layout noch nicht
gibt) – ein Neuladen statt zwei. „Später“, das Kreuz und Abbrechen
entscheiden nichts; „Später“ merkt sich nur `ui.later` (gelöscht beim
Einloggen), damit ein `/reload` nicht gleich wieder fragt – der Assistent
kommt beim nächsten Einloggen wieder.
ESC ist keine Antwort.

**Die Bilder** sind eigene Zeichnungen, keine Bildschirmfotos (Spielwelt
und Symbole gehören Blizzard): `.github/scripts/welcome/shots.html`, je
Szene ein Bild aus einem kopflosen Chromium, verkleinert auf 512×256,
BLP2/DXT1 ohne Mipmaps nach `media/welcome/` (rund 64 KB je Bild, acht
Bilder). Neu bauen: `python3 .github/scripts/make_welcome.py
[png-vorschau]`. Der Akzent der Bilder ist ein Beispiel (Magier) – die
Unterschrift sagt das.

**Platz:** `load_test.lua` schätzt jeden Schritt mit
`WeintCodex.EstimateLines` gegen die Spalte (`WL.COL_W`) und die Höhe
zwischen Kopf und Knopfzeile, und prüft, dass jedes Bild als Datei
existiert.

### Hat der Client gespeichert? (`WeintCodex.SaveHealth`)

`core/main.lua` schreibt bei `PLAYER_LOGOUT` (kommt vor dem Schreiben,
auch beim Neuladen) die Uhrzeit nach `saveProbe`. Nach einem Neuladen
muss sie Sekunden alt sein; ist sie älter als fünf Minuten, stammt die
Datei aus einer früheren Sitzung – der Client hat nicht geschrieben. Dann
steht im Chat, dass die Änderungen verloren sind und dass das ein Fehler
der Beta ist. Fehlt der Stempel ganz (erste Sitzung mit dieser Fassung),
heißt das „unbekannt“, nicht „in Ordnung“. Die Einstellungsseite zeigt
den Zustand unter *Diagnose → Speichern*.

Grenze: Schreibt der Client **nie**, entsteht auch nie ein Stempel, und
der Zustand bleibt „unbekannt“. Dann bleibt nur der Hinweis im
Fragefenster, dass eine Einstellung, die nach dem Neuladen fehlt, nicht
gespeichert wurde.

`load_test.lua` prüft zusätzlich per `luac -l`, dass keine Datei unter
`ui/` versehentlich eine globale Variable liest oder schreibt – genau
so war die Sperre gegen die Schleife beim ersten Versuch wirkungslos.

## UI 2.0, Phase 1 (seit 6.1.0.0)

Das Konzept steht in `docs/design/ui-2.0.md` (mit Entwurf). Gebaut ist
Phase 1 – **im Spiel ungeprüft**.

**Stil.** Jeder Balken entsteht über `UIKit.NewBar` (Glanztextur,
Lichtkante oben, gemerkt für den Wechsel des Balkenstils); `Allgemein →
Balken` hat „Mit Glanz“ (Standard), „Flach“ und „Mit leichtem Verlauf“.
`UIKit.Glow` legt einen weichen Schein um einen Rahmen – schwarz als
Schatten, im Akzent als Leuchten des Ziels, weiß unter der Maus. Er ist
ein Neunteiler aus **einer** Textur (`SetTextureSliceMargins`); fehlt
das im Client, bleibt er aus (`UIKit.canSlice`), statt als gestrecktes
Rechteck zu erscheinen. Der Schein ist innen voll deckend und muss
deshalb **unter** seinem Rahmen liegen (unterste Ebene des Rahmens oder
`opts.host` darunter – bei der Minikarte ein eigener Rahmen unter der
Karte). Schatten hängen am Schalter „Weiche Schatten“ (Allgemein).
`UIKit.Kachel` ist die eine Fläche aus dem Konzept (Graphit 88 %, Rand,
Lichtkante, Schatten); in Phase 1 trägt sie nur das Band des
Testmodus, die übrigen Flächen bekommen Schatten und Glanz.

**Plaketten 2.0.** 150 × 14, weicher Schatten statt harter Kante, Grund
im dunklen Ton der Balkenfarbe (`tintedBg`). Die Maus hellt eine
Plakette auf (additive Fläche + weißer Schein, volle Deckkraft, nach
vorn). Erkannt über `UPDATE_MOUSEOVER_UNIT`; das Verlassen meldet das
Spiel nicht, deshalb fragt ein Takt zehnmal je Sekunde nach, **nur**
solange eine Plakette hervorgehoben ist. Das Ziel: 110 %, Leuchten
(`targetGlow` = Akzent) und zwei Zielmarken (`targetmark`, rechts
gespiegelt); wahlweise weißer Rand, beides oder nichts
(`targetStyle`). Mit Ziel treten alle anderen auf 70 % zurück.

**Layout.** `ui/layout.lua` hält jede Standardposition; Module fragen
`UIKit.Layout(schlüssel)`, ein unbekannter Schlüssel ist ein Fehler
(fällt im Prüflauf auf). Gerechnet im Grundmaß des Spiels (UIParent
768 hoch). Spieler und Ziel (200 × 31) spiegelbildlich 100 Einheiten
neben der Mittelachse; Kombopunkte und eigener Zauberbalken haben
eigene Plätze mittig darunter (`uf_combo`, `uf_playercast`, abschaltbar:
„Kombopunkte mittig“, „Mittig über den Leisten“). Die Gruppe steht
links neben dem Spielerrahmen, die Schadensanzeige unten rechts.

**Ruhe, Bereit, Kampf.** `ui/presence.lua` bestimmt den Zustand
(Kampf; Bereit = Ziel, laufender Zauber oder Leben nicht voll; sonst
Ruhe nach einem Nachlauf von 4 s). Unbekanntes Leben (geheim) zählt als
„nicht voll“. Module melden Rahmen an (`UIPresence.Register`): Spieler
und Begleiter, Aktionsleiste 1, alle weiteren Leisten, Schadensanzeige.
**Nur Deckkraft** – im Kampf auch an geschützten Rahmen erlaubt; eine
Leiste auf 0 % bleibt klickbar, Tastenkürzel wirken. Die Maus holt ein
Element zurück (Haken an `OnEnter`/`OnLeave` der Knöpfe). Testmodus und
Entsperren erzwingen volle Deckkraft (`UIPresence.Force(grund, an)`).
Einstellungen: Modul „Allgemein“, Reiter „Ruhe und Kampf“.

**Testmodus** (`/wcui test`, oder Allgemein → Testmodus). Ziel, Ziel des
Ziels, Fokus und Begleiter mit Beispielwerten (UnitWatch aus, danach
wieder an), laufende Zauberbalken, drei Kombopunkte (nur Schurke und
Druide), fünf ungeschützte Beispielknöpfe am Platz der Gruppe (nur
allein – eine echte Gruppe zeigt sich selbst), fünf Zeilen in der
Schadensanzeige mit „Beispiel“ in der Kopfzeile. Oben mittig steht ein
Band „Testmodus – Beispieldaten“ mit „Beenden“. Beginnt ein Kampf,
endet er. Auren zeigt er **nicht**: die liest das Spiel selbst,
Beispielauren ließen sich nur vortäuschen.

## UI 2.0, Phase 2 (seit 6.2.0.0): Cockpit

**Im Spiel ungeprüft.** Einheitenrahmen wie die Plaketten: Maus hellt
den Lebensbalken auf (`hover`), Grund in der dunklen Balkenfarbe
(`tintedBg`), Stufe über `UIUnitFrames.LevelParts` (Farbe der
Schwierigkeit, `+` für Elite, `??` wenn unbekannt). Das 3D-Porträt
setzt die Kamera bei `OnModelLoaded`; hat das Modell 0,4 s nach
`SetUnit` keine Datei (`GetModelFileID`), steht das Bild da – im
Beta-Test war es beim Ziel ein schwarzes Kästchen.

**Porträt im Balken** (6.20.0.0, Spieler und Ziel, `<einheit>_portrait =
"bar"`, Wunsch des Spielers „wie bei ElvUI“ – nur das Verhalten, kein Code):
ein zweites `PlayerModel` (`_barModel`) über der ganzen Fläche des
Lebensbalkens, Ebene Balken + 1 – über der Füllung, unter Heilung/Schild
(Klammer + 1) und Text (+ 3). Kamera wie beim Porträt (`SetPortraitZoom(1)`),
die Bewegung (Leerlauf) zeichnet der Client. Deckkraft
`<einheit>_barAlpha` (ab Werk 35 %, Feinheiten). Die Balken nehmen die
ganze Breite (kein Platz für ein Porträt). Außer Sichtweite oder ohne
Modelldatei nach 0,4 s: kein Kopf – ein Bild im Balken sähe aus wie ein
Fehler. Im Testmodus des Ziels: kein Kopf. **Ungemessen:** wie das Modell in
einem breiten, flachen Rahmen sitzt (Kopf mittig, Größe) und ob
`SetAlpha` am Modell auf Forever wirkt (zusätzlich `SetModelAlpha`).
**Gemessen 6.20.0.0 (Beta-Test):** sitzt und bewegt sich, „ein bisschen
weiter rausgezoomt wäre super“. Seit 6.21.0.0 Abstand der Kamera
`<einheit>_barCam` in Prozent auf den des Porträts (`SetCamDistanceScale`,
`UF.BarCam`): ab Werk 150 (1,5×), 100–300, Regler „Kopf im Balken:
Abstand“ unter Feinheiten.

Eingehende Heilung und Schilde (6.6.0.6, `healPrediction`, `absorbs`,
Reiter Allgemein): wie in den Gruppenrahmen zwei Balken in einer
Klammer (`_predClip`) über dem Lebensbalken, links an der Kante seiner
Füllung, so breit wie er (`Frame:UpdatePrediction`,
`UNIT_HEAL_PREDICTION`/`UNIT_ABSORB_AMOUNT_CHANGED`). Werte gehen
ungeprüft an `SetValue` – auch geheime; keine Antwort heißt kein Balken.

Kombopunkte sind fünf Balken, Segment *i* mit dem Bereich *i-1 … i*; alle
bekommen denselben Stand. Voll ist, was erreicht ist – ohne dass Lua
den (womöglich geheimen) Stand je vergleicht.

Plaketten: Hinrichtungsmarke (`executeMark`, `executeAt`) als fester
Strich. Aktionsleisten: kurze Tastenkürzel (`UIActionBars.ShortHotkey`,
Haken an `UpdateHotkeys`). Schadensanzeige: Höhe nach den gezeigten
Zeilen (`fitRows`).

### Auren: Größe, Weg, Selbstheilung, Auskunft

Bis 6.1.0.0 blieben Debuffs im Beta-Client unsichtbar, ohne Fehler.
Seit 6.2.0.0:

* Der Container ist so groß wie alle Symbole (`Obj:Extent`), nicht
  1 × 1, und beschneidet nicht (`SetClipsChildren(false)`).
* Der Weg ist im laufenden Spiel umschaltbar (`UIAuras.SetMode`,
  Namensplaketten → Auren → Weg): Automatisch, Container, selbst lesen.
  Jedes Objekt baut sich dabei neu (`Obj:Build`) und behält Anker,
  Sichtbarkeit und Einheit.
* **Selbstheilung** in „Automatisch“: 0,6 s nach `SetUnit`/`Refresh`
  zählt `GetAuraDataByIndex`, wie viele Auren das Spiel nennt (nur
  gezählt, kein Feld gelesen). Zeigt der Container Symbole (sichtbare
  Rahmen in Symbolgröße unter ihm), ist der Weg bestätigt. Zeigt er keine,
  wird nach 5 s neu gemessen; erst drei leere Messungen (`A.STRIKES`)
  stehen als Vermerk in `/wcui auren`. Umgeschaltet wird seit 1.0.16.4
  nicht mehr (selbst lesen ist im Kampf leer), im Chat gemeldet seit
  1.1.38.1 auch nicht: die Meldung riet genau dazu.
* `/wcui auren` (mit Ziel): Weg, Zustand, was das Spiel am Ziel nennt,
  und je Objekt angelegte und gezeigte Symbole mit Rahmengröße.
* `/wcui chat`: Chatfenster, eigene Fläche, Reiter, Knöpfe, Eingabe- und
  Infozeile in je einer Zeile (`K.Describe`).
* Sammelknopf schließt seit 6.25.0.0 nach dem Klick auf ein Addon
  (`addonBagClose`, ab Werk an; `MM.HookClose` hängt ein `OnClick` an).
* `/wcui addons` (seit 6.5.0.0): was der Sammelknopf der Minikarte
  gefunden hat, im Addon ausgeblendete Knöpfe, übrige benannte Rahmen an
  der Karte und die Einträge im Addon-Menü des Spiels. Der Sammelknopf
  nimmt LibDBIcon-Knöpfe und eigene Knöpfe mit einem Namen wie
  `<Addon>MinimapButton` (`MM.LooksLikeAddonButton`), nie „jeden kleinen
  Knopf“ – das wären auch Wegpunkte. Ein Addon, das nur im Addon-Menü
  steht, hat keinen Kartenknopf und fehlt deshalb zu Recht.
* `/wcui maus` (seit 6.3.1.2): Maus über ein Ding halten und abschicken –
  jeder Rahmen aus `GetMouseFoci` mit `GetDebugName`, Elternkette und
  Ankern. Für Rahmen, die im Beta-Client anders heißen als angenommen
  (die Tageszeit an der Minikarte blieb drei Fassungen lang unauffindbar).
  Seit 6.3.1.3 zusätzlich `K.UnderCursor`: alles Sichtbare unter dem
  Zeiger, auch Texturen und Rahmen ohne Mausannahme, die kleinsten zuerst.
* **Abklingzeitmanager** (6.4.1.0, `ui/cooldowns.lua`, Reiter der
  Erinnerungen, `/wcui abklingzeiten`): gestaltet die Anzeigen des
  Spiels um, zählt nicht selbst. Im Kampf gibt der Client Abklingzeiten
  und Auren nur dem geschützten Manager heraus; ein eigener bliebe leer
  (wie die eigenen Zielrahmen-Symbole). Maske ab, Schmuck-Atlanten
  weg, eckige Abdeckung, WeintCodex-Schrift, Balkentextur; neue Symbole
  über `hooksecurefunc(viewer, "OnAcquireItemFrame")`. Auswahl der
  Zauber und Lage bleiben beim Spiel (Auswahlfenster, Bearbeitungsmodus):
  dort werden sie gespeichert, und Einstellungen des Bearbeitungsmodus
  aus Addon-Code machen ihn unsicher. Kein eigener Eintrag in der
  Seitenleiste – sie ist voll (Test „Nichts muss scrollen“).
* **Abklingzeitmanager je Klasse einrichten** (`ui/cdmsetup.lua`,
  Erinnerungen → Abklingzeitmanager, Schalter `cdmClassSetup`, ab Werk an;
  Wunsch mit Bild eines Jägers: kleine Buffreihe über der großen Reihe der
  Fähigkeiten, mittig unter dem Charakter). Je Klasse drei Listen
  (`CS.LISTS`: Wichtig ≤ 8, Hilfreich ≤ 6, Buffs – Siegel/Auren, Aspekte,
  Rüstungen, Formen, Schilde), Zaubernummern aus Classic wie im
  Lehrerbestand (`data/trainer.lua`, Art `classic`; `load_test.lua` prüft
  je Klasse), eine Nummer steht für ihre Rangkette. Zugeordnet wird nur,
  was `C_CooldownViewer` für den Charakter anbietet (`isKnown`), in der Art,
  die das Spiel zulässt (aktive Fähigkeit → Wichtig/Hilfreich, Buff →
  Buffs); der Rest bleibt, wie das Spiel ihn vorgibt.
  *Schnittstelle* (gelesen in `Gethe/wow-ui-source`, Zweig live,
  `Blizzard_CooldownViewer`): Layouts je Charakter und Klasse+Spez.
  (höchstens 5; ohne Layout gilt die Vorgabe, Nummer 0), gespeichert als
  eine Zeichenkette über `C_CooldownViewer.GetLayoutData`/`SetLayoutData`.
  Der Code des Fensters ist nicht gesichert, aber WeintCodex fasst den
  laufenden Manager nicht an (Taint, die Anzeigen lesen im Kampf): eine
  stumme Kopie aus den Mixins des Spiels (`CS.Shadow`) liest die
  Zeichenkette, legt „WeintCodex“ an, ordnet zu und schreibt zurück –
  wirksam nach dem Neuladen (`K.MarkReload`).
  *Nichts überschreiben* wie `ui/profile.lua`: irgendein fremdes Layout
  oder ein fremdes aktives → nichts („eigene Einstellung erkannt“). Von
  selbst einmal je Charakter und Spez. (`K.CharState().cdm`); ein vom
  Spieler gelöschtes „WeintCodex“ bleibt gelöscht bis „Jetzt einrichten“.
  Aus: nur wenn „WeintCodex“ noch aktiv ist, wird es entfernt und die
  Vorgabe gilt wieder. Nie im Kampf, nie bei offenen Änderungen im Fenster
  des Spiels. Platz: im Bearbeitungsmodus-Layout „WeintCodex“ stehen die
  Buff-Symbole (`bufficon`) seitdem mittig zwischen Wichtig (316) und
  Hilfreich (396); ein eigenes Layout des Spielers bleibt.
  **Ungemessen auf Forever:** ob `SetLayoutData` aus Addon-Code gespeichert
  wird (zurückgelesen, sonst Fehlermeldung), welche Spez.-Kennung der
  Client ohne Spezialisierungen nennt, welche Classic-Zauber der Client im
  Manager überhaupt anbietet. `/wcui prüfen` → „Abklingzeitmanager“.
* **Eigener Abklingzeitmanager** (`ui/owncooldowns.lua`, oben auf der Seite
  Erinnerungen → Abklingzeitmanager; Wunsch: „als Alternative zu Blizzards,
  gute Voreinstellungen, im Einstellungsbereich erkennbar, welcher genutzt
  wird“). Wahl je Charakter (`K.CharState().ocd.mode`): **Blizzard** (ab
  Werk, ändert nichts), **WeintCodex**, **Keiner**. Bei WeintCodex/Keiner
  schaltet `PF.SetCVar("cooldownViewerEnabled", "0", "reminders")` die
  Anzeige des Spiels aus (Wert von vorher gemerkt); zurück zu Blizzard gibt
  `PF.Release` ihn zurück, nur wenn noch unser Wert steht – stand sie danach
  noch aus, schaltet die ausdrückliche Wahl „Blizzard“ sie an. Nie im
  Kampf. `CS.Auto` richtet Blizzards Manager nicht ein, solange nicht
  „Blizzard“ gewählt ist. Drei Reihen (`ocd_big`, `ocd_small`, `ocd_buffs`
  in `ui/layout.lua`, Gestaltungsmodus): Wichtig, Weitere, Buffs. Buffs aus
  `BT.Entries` (`ui/bufftimes.lua`); deren eigene Reihe bleibt dann leer
  (`OC.OwnsBuffs`), nichts doppelt. Voreinstellung: `CS.LISTS` essential →
  Wichtig, utility → Weitere (Classic, Lehrerbestand); weitere Lehrerzauber
  mit `GetSpellBaseCooldown` ≥ 2 s stehen aus in der Liste. Nur Gelerntes
  (Rangkette rückwärts, sonst über den Namen), höchstens 30. Uhr: die des
  Spiels (`GetSpellCooldownDuration` → `SetCooldownFromDurationObject`,
  sonst `SetCooldown` mit Client-Werten) – zeichnet auch Geheimes;
  „bereit“-Leuchten nur bei offen genannter Dauer (geheim = weiß nicht).
  Einstellungen je Charakter (`ocd`: Größen, nur im Kampf, Zahl, Leuchten,
  Wahl je Zauber als Abweichung von der Voreinstellung); Liste als eine
  eigene Zeile (zwei Spalten, Klick: Wichtig → Weitere → Aus), Knopf
  „Voreinstellung wiederherstellen“. Schrift des Spiel-Managers seitdem
  unter „Erweitert“ (≤ 15 sichtbar). **Ungemessen auf Forever:** ob die
  Dauer im Kampf geheim ist (dann leuchtet im Kampf nichts), ob
  `GetSpellBaseCooldown` existiert (sonst nur die Voreinstellung in der Liste).
  **Seit 1.0.9.0 (Wunsch: „Vorschau wie bei den Namensplaketten, per Drag &
  Drop direkt in die Leiste; Balken mit Laufzeit, individuell wie bei
  WeakAuras“):**
  - *Aufbau der Seite* (zweiter Wurf, Spieler: „grundsätzlich neu … alles
    oben einsehbar, wie es gerade aussieht; das Einzustellende war viel zu
    weit unten“): **Bühne** fest oben über dem Bildlauf als **Vorschau je
    Seite** (`ui/options.lua`: `pages[i].preview(host, Breite)` → Rahmen,
    Höhe; `b.pagePrev`, nur auf ihrer Seite; `O.SetPreviewHeight` rückt den
    Bildlauf nach, `O.PreviewRoom` lässt darunter `O.PREVIEW_KEEP` px frei –
    passt die Bühne nicht, wird sie als Ganzes verkleinert, `ST.Fit`, mind.
    50 %). Gleich darunter die **Auswahl** (`ST.CreateInspector`, eine
    eigene Zeile der Seite, Bedienelemente aus `core/ui.lua`): Klick auf
    eine Fähigkeit oder einen Bahnkopf (`ST.Select`), und dort stehen alle
    ihre Einstellungen – kein Kontextmenü mehr nötig (Rechtsklick bleibt
    als Schnellmenü). Dann der **Vorrat** (`ST.CreatePool`; außerhalb des
    sichtbaren Bildlaufs nimmt er nichts an, `pool.clip`). Bühne, Auswahl
    und Vorrat werden je Sitzung einmal gebaut und bei `O.Rebuild` nur neu
    eingehängt; `OC.Relayout` → `ST.Refit` baut die Seite nur neu, wenn sich
    die Höhe des Vorrats ändert. Mit „Blizzard“/„Keiner“ zeigt die Bühne
    einen Satz statt der Reihen, die Seite keine Auswahl.
  - *Bühne* (`ui/cdstage.lua`): je Reihe mit Zaubern eine Bahn, darin die
    Reihe gezeichnet von `OC.DrawSpells` selbst (`row._preview`: spielt
    keinen Ton, merkt sich keinen Zustand), mit laufenden Uhren; zu breit →
    verkleinert, nie abgeschnitten. Ziehen mit Marke (`ST.Target`: nächstes
    Teil gleicher Art, links/oberhalb seiner Mitte = davor, bei Richtung
    links/oben gespiegelt), Ablegen über `OC.Place`; **Umschalt + Ziehen**
    legt nur einen Laufzeit-Balken (`OC.PlaceTrack`); aus Zauberbuch/Taschen
    auf eine Bahn: hinzufügen, genau dorthin.
  - *Laufzeit-Balken* (`ocd.track[key]` = Reihe oder `"self"`): unabhängig
    davon, wo das Symbol steht (auch „Aus“), zeigt eine Fähigkeit ihre
    Laufzeit zusätzlich als Balken – `trackWhat` Wirkung / Abklingzeit /
    beides nacheinander, `trackIdle`: leer stehen lassen statt ausblenden.
    Je laufende Wirkung einer (Falken). Kein Leuchten, kein Ton (das macht
    die Fähigkeit). Die Vorschau zeigt wartende blass (`b._ghost`), damit
    man sie greifen kann. Reihenfolge in fremden Reihen: `ocd.trackOrder`.
  - *Reihen* (`m.rowOpt[slot]`): Größe, Richtung (`vertical` + `reverse`),
    je Zeile, Abstand, Balkenlänge/-dicke (`barWidth`/`barHeight`),
    `barVertical` (stehend: Symbol unten, Leiste wächst nach oben, ohne
    Namen – ein Name quer passt nicht), `barFill` (füllen statt leeren),
    `barIcon`, `barName`, nur im Kampf.
  - *Darstellung je Fähigkeit* (`ocd.display[key] = "bar"`, ab Werk Symbol):
    Reihen mischen Symbole und Balken (`OC.Layout`: reine Rechnung, je Teil
    eigene Größe, Zeilen/Spalten mittig). Ein Balken zeigt erst die
    **Wirkung** (`OC.EffectOf`: eigener DoT `OC.DotOn`, eigener Buff aus
    `BT.active` – Dauern aus Classic, aus dem eigenen Wirken, nie eine
    gelesene Aura), dann die **Abklingzeit** (offene Werte des Clients,
    sonst `OC.EstimateEnd` aus eigenem Wirken und gelernter Länge), dann
    „bereit“. Unbekannt (geheim, nie selbst gewirkt) = leer mit „?“, nie
    „bereit“. Farbe der Wirkung je Fähigkeit (`ocd.barColor`, Liste wie das
    Leuchten), Abklingzeit/bereit: `GameColors.ocdCooldown`/`ocdReady`. Der
    Balken zählt nur während einer Laufzeit über sein eigenes OnUpdate,
    Text nur bei geänderter Zahl. Mehrere Wirkungen zugleich
    (Falken, `OC.Effects`) = je eine ein Balken; Gruppen auch über den Namen
    (`g.names`). **Ungeprüft im Spiel**, wie alles hier.
* **Debuffs am Zielrahmen: die Symbole des Spiels** (6.4.0.3,
  `targetAuraSource`). Eigene Symbole bleiben im Kampf leer (siehe
  6.3.0.2). Der Zielrahmen des Spiels bleibt deshalb am Leben, alles an
  ihm auf Alpha 0 und ohne Maus außer seinem Aurenbehälter
  (`TargetFrameContent.TargetFrameContentContextual.Auras`); der hängt
  über unserem Zielrahmen. Eingestellt wird nur über Methoden des
  Behälters in `hooksecurefunc`-Haken hinter `ConfigureAuraContainer`
  und `AnchorAuraContainer` – nie ein Feld am Rahmen des Spiels (dessen
  Code liefe sonst unsicher und scheiterte an geheimen Werten). Stand:
  `/wcui auren`. Im Spiel ungeprüft.
  **Sein Zauberbalken nicht** (6.9.0.3, Beta-Test: beim Unterbrechen
  stand über dem Zielrahmen der Balken des Spiels in Rot): „Unterbrochen“
  blendet über eine Animation ein, und die setzt die Deckkraft an
  `SetAlpha` vorbei. `UF.HideGameCastBar` legt `TargetFrameSpellBar` und
  `FocusFrameSpellBar` (sonst `.spellbar` am Rahmen) für jeden ersetzten
  Rahmen still: keine Ereignisse, versteckt, Haken hinter `Show`/`SetShown`.
  **Nie umhängen** (6.9.0.4): `TargetSpellBarMixin:AdjustPosition` fragt
  den Elternrahmen (`ShouldAnchorSpellBarToAuraContainer`) – 6.9.0.3 hing
  ihn mit `K.HideBlizzard` an einen leeren Rahmen, und beim Anvisieren kam
  „TargetFrame.lua:829: attempt to call a nil value“. Allgemein:
  `K.HideBlizzard` nur für Rahmen, deren Kinder und Code nicht über
  `GetParent()` zurück zum Spiel greifen.
* **Aurenleisten (Restzeit als Leiste, „wie bei ElvUI“) – nicht machbar,
  ausgebaut in 6.6.0.4.** Drei Fassungen lang im Beta-Client gemessen:
  - 6.6.0.1, Container des Spiels (`AuraContainer`, Dauerleiste über
    `SetDurationBar`): Knöpfe angelegt, Leiste gebunden, aber auch
    außerhalb des Kampfes **keine** Leiste gezeigt.
  - 6.6.0.2, selbst lesen (`GetAuraDataByIndex`): außerhalb des Kampfes
    einwandfrei (Name, Restzeit, Leiste). Am **Ziel** im Kampf: „Auras
    cannot be accessed when secret“.
  - 6.6.0.3, nur am Spieler: auch die **eigenen** Auren im Kampf
    gesperrt – „Auras cannot be accessed when secret while tainted by
    'WeintCodex'“.
  Leisten wären also genau dann leer, wenn man sie braucht. Die Symbole
  des Spiels am Zielrahmen funktionieren, weil der Code des Spiels
  untainted liest. Leisten mit Restzeit im Kampf gibt es nur über die
  verfolgten Leisten des Abklingzeitmanagers (eigene Buffs und DoTs, im
  Bearbeitungsmodus platzierbar). `ui/auras.lua` ist wieder auf dem Stand
  von 6.4.0.3.
* **Questpfeil: Planen** (6.6.2.7, `plan = "smart"`, Standard). Beta-Test:
  „nicht intelligent, schickt mich immer durch die Weltgeschichte“. Bis
  dahin folgte der Pfeil der Quest, die das **Spiel** verfolgt – und das
  wählt sie selbst (beim Annehmen, nach dem Abgeben), ohne auf die
  Entfernung zu schauen. Jetzt plant `QA.Plan`: jede Quest im Questlog ist
  ein Ziel (offene am Zielgebiet, erfüllte an der Abgabe; für den
  Vergleich der Ort der Quest selbst, nicht der Wegpunkt am
  Gebietsausgang). Kosten = Luftlinie × `QA.Weight` (4 für 5+ Stufen über
  dir, 1,5 für 3–4, × 3 für Gruppenquests). Weil Abgaben und Ziele gleich
  zählen, sammelt das von selbst. Gegen Hin und Her löst ein neues Ziel
  das alte nur ab, wenn es unter 70 % seiner Kosten **und** 40 m
  günstiger liegt (`QA.KEEP_SHARE`, `QA.KEEP_MIN`). Neu geplant wird nach
  Questereignissen (gesammelt, eine Abfrage je Karte) und unterwegs alle
  5 s (`QA.PLAN_EVERY`). **Eigene Wahl** (`QA.manual`): Das Spiel meldet
  sie genauso wie seine eigene (`SUPER_TRACKING_CHANGED`); unterschieden
  wird an der Zeit – bis 2 s nach Annehmen, Abgeben, Abbrechen oder Laden
  war es das Spiel (`QA.AUTO_WINDOW`), sonst der Spieler. Sie gilt bis zur
  Abgabe; `/wcui pfeil planen` gibt sie ab, `/wcui pfeil weiter` lässt das
  jetzige Ziel 10 Minuten aus, `/wcui pfeil` nennt die fünf günstigsten
  Ziele mit Entfernung und Gewicht. Grenzen: Luftlinie (Wege um Berge und
  Wasser kennt ein Addon nicht); die Höhe aus der Navigation gibt es nur,
  wenn das geplante Ziel zufällig die Quest ist, die das Spiel verfolgt.
  `plan = "tracked"` stellt das alte Verhalten her.
* **Questpfeil: Höhe** (6.6.0.1, `showHeight`, `worldMarker`). Die Karte
  ist flach; die einzige Höhe, die der Client nennt, steckt in der
  Navigation des Spiels (`C_Navigation`): Luftlinie im Raum
  (`GetDistance`), ein Bildschirmpunkt genau am Ziel (`GetFrame`) und
  `Occluded`. Daraus der Höhenunterschied √(Luftlinie² − Kartenabstand²) –
  nur seine Größe, die Richtung nennt der Client nicht, und erst ab 8 m
  und bis 300 m Kartenabstand –, „verdeckt – Höhle, Gebäude oder Hang?“
  bis 150 m, und eine Zielmarke im Raum (`QA.marker`, eigene Nadel aus
  `media/ui/pin`) am Bildschirmpunkt des Ziels: sie steht auf dem Berg
  oder am Höhleneingang. Nur, wenn der Pfeil dasselbe Ziel hat wie die
  Navigation (Kartenmarkierung oder vom Spiel verfolgte Quest, nicht
  `QA.Chosen`); zeigt das Spiel seine eigene Marke (`SuperTrackedFrame`),
  bleibt unsere weg.
  **Höher oder tiefer** (6.6.0.8, Beta-Test: „sagt nicht, ob nach oben
  oder unten; der Pfeil bewegt sich nur links/rechts“): die Richtung
  steckt weder in der Navigation noch auf der Karte. Einziger Weg: die
  eigene Höhe (`UnitPosition`, dritter Wert). Im normalen Spiel ist sie
  immer 0 – `QA.PlayerZ` nimmt sie deshalb erst, wenn sie sich einmal von
  0 bewegt hat. Dann `QA.TrackHeight`: steigt man um dz und der
  Unterschied fällt um ≈ dz, liegt das Ziel höher, wächst er, tiefer
  (erst ab 3 Einheiten, Verhältnis 0,5–1,5, sonst Rauschen). Mit Richtung
  „Ziel ≈ 25 m höher“ und ein kleiner Pfeil (`QA.updown`) neben dem
  großen, nach oben oder unten; ohne bleibt es bei „Höhenunterschied ≈
  25 m“. Der große Pfeil kippt nicht: seine 64 Ansichten sind nur
  Himmelsrichtungen, und ohne sichere Richtung wäre ein Kippen geraten.
  `/wcui pfeil` nennt, was der Client hergibt. **Gemessen (6.6.1.1,
  Beta):** `UnitPosition` liefert auf Forever Höhe 0.0 – die Richtung
  bleibt also unbekannt, der Pfeil nennt nur die Größe. Der Code bleibt
  und greift von selbst, falls ein späterer Client die Höhe nennt.
* **Name beim Einloggen** (6.6.0.1): ohne Namen („Unbekannt“) zeichnet
  der Rahmen bis zu zehnmal je Sekunde nach; nach `PLAYER_ENTERING_WORLD`
  setzen alle Rahmen ihre Texte nach 1 und 4 s geleert neu
  (`UF.RedrawTexts`) – eine beim ersten Setzen noch nicht geladene
  Schrift zeichnete sonst nichts.
* **Einrichtung beim ersten Mal** (6.6.1.1, `ui/setup.lua`, Beta-Test:
  „Fenster direkt voreingestellt wie bei Ellesmere, ein Reload packt alles
  an seinen Platz“; seit 6.6.1.3: „WeintCodex soll erstmal ALLES komplett
  einstellen“ – der Chat blieb, wo das vorherige UI ihn hatte). `ES.Apply`
  macht vier Dinge:
  1. **Layout „WeintCodex“** über `C_EditMode`, als Kopie der **Vorlage**
     des Spiels (`ES.Base`: erste aus
     `EditModePresetLayoutManager:GetCopyOfPresetLayouts`; nur ohne Vorlage
     das aktive eigene Layout, nie „WeintCodex“ selbst). Darauf setzt
     `ES.Adjust` **jeden** Eintrag aus `K.GAME_LAYOUT` (`ui/layout.lua`) an
     einen festen Platz (`isInDefaultPosition = false`): Aktionsleisten
     1–5, Haltungs-/Besessenheits-/Begleiterleiste, Fahrzeug verlassen,
     Zusatzfähigkeit, Abklingzeitmanager (Wichtig, Hilfreich, Buffs),
     Begegnungsleiste, Minikarte, Buffs, Debuffs, Questliste, Boss- und
     Arenarahmen, Tooltip, Taschenleiste, Mikromenü, Chat (samt Größe
     `K.CHAT_SIZE` über `WidthHundreds`/`WidthTensAndOnes`/…), Gruppe
     (schlachtzugsartig, ohne Rand) und Schlachtzug. Einstellungen nur
     nach Namen aus dem Setting-Enum des Systems und nur rohe Werte
     (Schalter, Richtung, Chatmaße) – Schieberegler speichert das Spiel
     umgerechnet, die bleiben auf der Vorlage. Geschichte: 6.6.1.1
     kopierte „Modern“ ohne feste Plätze (Leisten sprangen nach unten
     links), 6.6.1.2 das aktive Layout (Chat blieb bei EllesmereUI).
     Systeme, die im Layout fehlen, nennt das Fenster.
  2. **Chatfenster** zurück auf Allgemein + Kampflog
     (`FCF_ResetChatWindows`).
  3. **Spieleinstellungen** `ES.CVARS` (Chatstil `im` für die Infozeile,
     Flüstern im Chat, Klassenfarben im Chat, Leisten sperren, keine
     Tutorials) – nur, wenn `GetCVar` sie kennt; unbekannte nennt das
     Fenster. Die UI-Skalierung bleibt unberührt.
  Was der Spieler selbst gebaut hat, bleibt (6.6.1.4, Beta-Test: „die
  DPS- und HPS-Meter sind von oben links nach unten rechts gewandert, der
  Abklingzeitmanager hat Sachen neu bewegt“): 6.6.1.3 setzte auch die
  eigenen Rahmen zurück (`K.ResetAllPositions`) – das ist raus. Die
  Systeme des Abklingzeitmanagers (`personal` in `K.GAME_LAYOUT`) kopiert
  `ES.KeepPersonal` samt Einstellungen aus `ES.PersonalSource`: dem
  aktiven Layout; ist das „WeintCodex“ und stehen dort noch dessen Plätze
  (nie verschoben), aus dem ersten anderen eigenen Layout. Die Prüfung
  misst sie nicht (kein Soll). Die Questliste steht seit 6.6.1.4 bei
  −305 statt −262: darüber hängt im Beta-Client der Knopf „Issue
  Reporter“.
  Dafür rückte das Cockpit (6.6.1.3): unten Mitte Leiste 1 (18), 2 (66),
  3 (110), darüber die Reihe Haltungen links/Begleiter rechts (154);
  Zauberbalken und Kombopunkte zwischen Spieler und Ziel, der
  Begleiterrahmen links neben den Spieler, die Gruppe höher (440), die
  Schadensanzeige neben Leiste 4/5. Alles gerechnet, nicht gesehen.
  6.6.1.4 nach dem Beta-Test: der Zauberbalken war 240 breit und lag auf
  Spieler und Ziel – jetzt `K.LAYOUT_METRICS.castWidth` = 2 × Achse − 12
  (188); die Schadensanzeige steht wieder oben links (12/−36), weitere
  Fenster reihen sich vom Rand weg an (links verankert nach rechts).
  Die Questliste schließt rechts bündig mit der Minikarte ab („zu weit
  eingerückt“): `TRACK_X` = Kartenbereich (−12) − Einzug der Karte (6)
  − Fläche der Liste (8). Leiste 4 und 5 liegen dann unter einer langen
  Questliste, wenn beide an sind.
  6.6.1.5, Abklingzeitmanager „wie eine WeakAura unter dem Charakter,
  aber kleiner, nichts doppelt, keine Buffs wie Ausdauer – nur die
  Fähigkeiten oder deren Laufzeiten“: „Wichtig“ und „Hilfreich“ bekommen
  `display = { IconSize = 80 }` – Prozent, wie der Bearbeitungsmodus sie
  zeigt; `ES.RawValue` rechnet über dessen eigene Reglerbeschreibung
  (`EditModeSettingDisplayInfoManager`: `ConvertValue`, sonst (Wert −
  Minimum) / Schritt, nur im Bereich des Reglers, sonst bleibt die
  Vorlage und das Fenster sagt es). Die Buff-Anzeigen des Spiels
  („Buffs“, „Buffleisten“) stehen auf `VisibleSetting` =
  `CooldownViewerVisibleSetting.Hidden` (`enum` in `K.GAME_LAYOUT`) –
  sie zeigten die Laufzeiten, die die Symbole von „Wichtig“ schon
  tragen, ein zweites Mal. `ES.KeepPersonal` übernimmt seitdem nur noch
  den **Platz** (`anchorInfo`), nicht Größe und Sichtbarkeit.
  6.6.1.6 („ich sehe an meinem Spielerfenster nicht, ob ich gebufft bin
  oder ein Schild habe“): eigene Buff-Symbole am Spieler kann WeintCodex
  nicht füllen (im Kampf keine Auren für Addons, siehe *Aurenleisten*).
  Die Buff-Anzeige des Spiels (`BuffFrame`) kann es – 6.6.1.6 stellte
  sie über den Spielerrahmen; Beta-Test: „sieht scheiße aus, sämtliche
  Buffs von anderen – unnötig“. Seit 6.6.1.7 steht sie wieder oben
  rechts, und über dem Spieler stehen die **Buff-Symbole des
  Abklingzeitmanagers** (`bufficon`: sichtbar, `IconSize` 60 %,
  `IconDirection` Left, rechts bündig mit dem Spieler, nicht `personal`
  – `ES.KeepPersonal` übernimmt nur Systeme, die `personal` tragen).
  Welche Buffs dort erscheinen, wählt der Spieler im Abklingzeitmanager
  des Spiels; das Spiel füllt sie auch im Kampf. Die Buffleisten bleiben
  aus. Der Fokus weicht nach links über den Begleiter. Schild am Spieler- und
  Zielrahmen: `_absorb` liegt seit 6.6.1.6 **über** dem Leben, vom
  rechten Rand her (`SetReverseFill`, Farbe `GameColors.absorbOver`,
  blau – der Lebensbalken eines Priesters ist weiß). Hinter der Füllung
  war er bei vollem Leben ganz abgeschnitten.
* **Treffer und Heilung als Zahl** (6.6.1.7, `combatFeedback`, Beta-Test:
  „in kleinen roten Zahlen mit einem Minus, Heilung grün mit einem
  Plus“): Spieler- und Zielrahmen hören auf `UNIT_COMBAT`;
  `Frame:CombatFeedback` zeigt nur `WOUND` (rot, `-`) und `HEAL` (grün,
  `+`), kritisch zwei Punkt größer, über dem Porträt (ohne Porträt mitten
  im Lebensbalken), 1 s stehen, 0,6 s ausblenden. Ist die Art geheim,
  keine Zahl (Lua kann sie nicht unterscheiden); die Menge darf geheim
  sein – gekürzt über `UIDamageMeter.Format`, gesetzt mit
  `SetFormattedText`. Ob Forever `UNIT_COMBAT` an Addons gibt, ist
  ungeprüft (die Gruppenkacheln blitzen damit seit 6.2).
  Danach **Neu laden** (`K.ReloadButton`). `/wcui einrichten pruefen`
  (`ES.Check`; in 6.6.1.3 brach sie ab – `local fx, fy = f and
  PointXY(…)` schneidet den zweiten Wert ab; der Prüflauf gibt dem Chat
  jetzt eine Lage) misst danach je Rahmen den Ankerpunkt in dessen eigenen
  Einheiten gegen `K.GAME_LAYOUT` (±3), nennt das aktive Layout, die
  Chatgröße und abweichende Einstellungen. Gefragt wird beim ersten
  echten Einloggen (nie nach `/reload`, nie über der Einführung, nie im
  Kampf), solange es kein Layout „WeintCodex“ gibt – das liegt auf dem
  Server und überlebt vergessene SavedVariables. Auch als Knopf unter
  Gruppenrahmen → Allgemein und mit `/wcui einrichten`. Im Spiel
  ungeprüft.
* **Stufe und Verzauberung neben den Plätzen** (`ui/charilvl.lua`,
  `general.slotInfo`, seit 1.1.11.0; Wunsch mit Bild eines anderen
  Charakterfensters: „gerade der Itemlevel – sowas hat ElvUI ja auch“,
  Verhalten nach ElvUI, kein Code). Neben jedem Platz die Stufe vom Client
  (`GetCurrentItemLevel`) in der Farbe der Qualität, darunter die
  Verzauberung, wie der Tooltip sie nennt (`EN.EnchantText`, „Verzaubert:
  …“, gekürzt auf 20 Zeichen) oder „ohne Verzauberung“, wenn
  `ui/enchants.lua` den Platz als fehlend zählt. Linke Spalte rechts
  daneben, rechte links (gemessen an der Mitte der Figur, sonst nach Namen),
  Waffenhand links, Distanz rechts, Nebenhand weiter auf dem Symbol. Unter
  Name und Stufe die durchschnittliche Gegenstandsstufe (`GetAverageItemLevel`,
  angelegt, zwei Stellen, Dezimalkomma; „möglich“, wenn die Taschen mehr
  hergeben); 0 oder keine Antwort = keine Zeile. Aus: die Stufe wie bisher
  klein auf dem Symbol. Im Spiel ungeprüft – vor allem, ob die Schrift neben
  den Plätzen über der Figur gut lesbar ist.
* **Ziel der Mitspieler als Balken** (`ui/groupextra.lua`, `groupTargetBar`,
  seit 1.0.5.14 rechts neben jedem Rahmen). **Seit 1.1.10.3** (Spieler,
  10er: „Das Ziel des Ziels überlappt im 10er und mehr“) bestimmt
  `GX.Sides` die Seite an der gemessenen Bildschirmlage der Rahmen:
  rechts, wenn dort kein anderer Rahmen liegt; sonst links (wenn der
  Bildschirm reicht); sonst – mittlere Spalten – die Zeile „» Zielname“ im
  Rahmen statt des Balkens. Nur außerhalb des Kampfes neu bestimmt
  (`GX.SIDE_EVERY`, und bei jedem vollen Durchlauf); `/wcui gruppe` zählt
  die Seiten. Im Spiel ungeprüft.
* **Schlachtzug in Blöcken** (1.1.20.0, `groupframes.raidGroupsPerRow`,
  ab Werk 4; Spieler mit Bild aus dem Alteractal: „Das ist viel zu viel.
  Besser wäre 4 Gruppen in 2 Reihen“). Ein `SecureGroupHeader` kann seine
  Spalten nicht in Reihen umbrechen. Deshalb nach Gruppe **ein Kopfrahmen
  je Gruppe** (`WeintCodexRaidGroup1..8`, `groupFilter = g`, fünf Knöpfe),
  jeder an seinem festen Platz (`GF.RaidGroupOffset`): untereinander
  (Gruppe = Spalte) neue Reihe nach `per` Gruppen, nebeneinander (Gruppe =
  Zeile) neue Spalte; zwischen den Blöcken `sp + 6` Luft. Leere Gruppen
  behalten ihren Platz. Nach Rolle/Klasse/Name **ein** Kopfrahmen
  (`WeintCodexRaidHeader`) mit `unitsPerColumn = 5 × Blöcke` und
  `maxColumns = per` – dieselbe Fläche. Beide Sätze haben zusammen vierzig
  Knöpfe wie zuvor; der andere Satz entsteht erst beim Wechsel der
  Sortierung (`GF.SwitchRaidMode`, außerhalb des Kampfes), der alte ruht
  (`visibility` = `hide`) bis zum Neuladen. Gilt nur für die eigenen
  Rahmen. Seit derselben Fassung ist die Spalte der Lebensanzeige mindestens
  `Schriftgröße × 3,4` breit – bei 88 Breite stand „10…“ statt „100%“.
* **Gruppenrahmen des Spiels** (6.6.0.9, `ui/gamegroup.lua`, Einstellung
  `groupframes.source` = `game` | `own`, Standard `game`). Beta-Test:
  „Schilde, Buffs, HoTs werden im Gruppenframe nicht angezeigt“. Die
  eigenen Kacheln hatten nie Buffs/HoTs, und Debuffs laufen über
  `ui/auras.lua` – im Kampf von Forever gesperrt (siehe Aurenleisten).
  Eigene Rahmen können das grundsätzlich nicht; die des Spiels schon.
  Deshalb bleiben `CompactPartyFrame`/`CompactRaidFrameContainer` an, und
  `GG.Style` zeichnet jeden Rahmen neu (Balkentextur, dunkler Grund,
  Blizzards Linien weg, 1-px-Rand, WeintCodex-Schrift, Aurensymbole
  beschnitten) – nur Methoden, keine Felder; neue Rahmen über
  `hooksecurefunc` auf `DefaultCompactUnitFrameSetup`/
  `DefaultCompactMiniFrameSetup`/`CompactUnitFrame_SetUpFrame`, dazu nach
  `GROUP_ROSTER_UPDATE`. Lage und Größe: Bearbeitungsmodus des Spiels.
  In der Gruppe braucht es „Schlachtzugsartige Gruppenrahmen“ – WeintCodex
  schaltet das nicht selbst um (Einstellungen des Bearbeitungsmodus aus
  einem Addon machen ihn unsicher), sondern sagt es einmal im Chat
  (`EditModeManagerFrame:UseRaidStylePartyFrames`). Der Klickzauber legt
  seine Attribute auch auf diese Rahmen (`CC.Frames`). `/wcui gruppe`
  nennt, was gefunden und gestaltet ist (dazu die Zahl der Haken und den
  Namen des ersten Rahmens). **Seit 6.6.1.0** (Beta-Test: „sieht nicht so
  aus wie bei meinem Krieger“ – alles grün): `GG.Color` färbt Spieler in
  Klassenfarbe (`classColor`, sonst `healthColor`), nur über
  `healthBar:SetStatusBarColor` – die Zwischenwerte des Spiels
  (`healthBar.r/g/b`) bleiben unberührt, Tote und Getrennte behält das
  Spiel grau. Haken auf `CompactUnitFrame_UpdateHealthColor` und
  `CompactUnitFrame_UpdateAll`. Heißen die Rahmen anders, sucht
  `GG.Frames` in `CompactPartyFrame`/`CompactRaidFrameContainer` nach
  Kindern mit `healthBar`. Außerdem (gemessen: 10 Rahmen gefunden und
  gestaltet, aber „sieht aus wie Blizzard“) wie die Kacheln: Name oben
  mittig (16 px Einzug links/rechts wegen des Rollensymbols), Zustand in
  der Mitte, Grund `bgColor`, Rand `borderColor`, Schatten, Trenner
  `horizDivider` weg; `GG.StyleContainers` blendet Überschrift
  (`title`) und Rahmen (`borderFrame`) der Behälter aus. Der Prüflauf stellt vor dem
  Einloggen auf `own`, damit die Prüfungen der eigenen Kacheln bleiben.
  Im Spiel ungeprüft.
* **Klickzauber** (6.6.0.7, `ui/clickcast.lua`, Beta-Test „wie VuhDo,
  Clique, Healbot – einfach“): eine Belegung ist Maustaste (1–5) +
  Zusatztaste (ohne/Umschalt/Strg/Alt) → Zauber, Ziel wählen oder Menü.
  **Nichts wird eingetippt** (Beta-Test: „einfach die Zauber auswählen“):
  die **Zaubertafel** (`CC.BuildPicker`) zeigt „Ziel wählen“, „Menü“ und
  die Symbole aus dem Zauberbuch als Raster; ein Klick legt sie auf die
  oben gewählte Taste, die aktuelle Belegung ist im Akzent umrandet.
  `CC.Spellbook` liest `C_SpellBook` (Rückfall: `GetSpellTabInfo`), je
  Name einmal, die Ränge darunter (`ranks`, aus `subName`, Rückfall
  `C_Spell.GetSpellSubtext`; nur Untertitel mit Zahl am Ende), ohne passive Zauber,
  Gilden-, versteckte und Nebenspezialisierungs-Reiter; „Nur hilfreiche
  Zauber“ (`clickHelpfulOnly`) fragt `C_Spell.IsSpellHelpful` – ohne
  Antwort bleibt der Zauber drin. Feste Höhe, sechs Reihen; was nicht
  passt, wird gezählt.
  Umgesetzt **nur** über Klick-Attribute der geschützten Knöpfe
  (`shift-type1` = `spell`, `shift-spell1` = Name); der Client zaubert
  beim Klick, Lua ist nicht beteiligt. Gilt für jeden Knopf aus
  `UIGroupFrames.buttons` und – abschaltbar (`clickUnitFrames`) –
  `UIUnitFrames.frames`. `CC.ApplyTo` merkt sich, was es gesetzt hat,
  und löscht genau das beim nächsten Mal; dann greifen wieder `*type1`
  (Ziel) und `*type2` (Menü) der Rahmen. Attribute nur außerhalb des
  Kampfes (`K.AfterCombat`). Gespeichert **je Klasse** unter dem eigenen
  Speicher `clickcast.bindings` – nicht im Modul der Gruppenrahmen, damit
  „Standard“ dort nicht alle Zauber löscht; die Schalter
  (`clickUnitFrames`, `clickTooltip`) und der Reiter „Klickzauber“ hängen
  an den Gruppenrahmen, weil die Seitenleiste des Einstellungsfensters
  keinen Eintrag mehr fasst. Der Tooltip eines Rahmens nennt die
  Belegung (`HookScript("OnEnter")`). **Nicht möglich:** Tastatur-Tasten
  beim Drüberfahren (brauchen Snippets, die dem Forever-Client fehlen,
  oder Tastenbelegungen, die im Kampf gesperrt sind) und Kombinationen
  mehrerer Zusatztasten. Keine eingebaute Zauberliste – die Tafel zeigt, was das Zauberbuch nennt. Im Spiel ungeprüft.
  **Viele Maustasten** (6.29.9.0, Spieler: Corsair Scimitar mit 12
  Tasten): Fläche „Taste zuweisen“ (`CC.BuildCapture`) – Maus drüber,
  Taste drücken, gehaltene Zusatztaste kommt mit (`CC.Capture`).
  Maustasten 6–12 setzen `type-ButtonN` (`CC.Suffix`, so heißt das
  Attribut beim Client). Tastatur-Tasten (`button` ist dann der Name der
  Taste, `CC.IsKey`) gehen ohne Snippet nur so: Vorrang-Belegung
  außerhalb des Kampfes auf `WeintCodexClickKeyN` mit
  `/cast [@mouseover,exists] Zauber` (`CC.ApplyKeys`). Das wirkt auf jede
  Einheit unter der Maus, auch Plaketten, und die Taste tut solange nichts
  anderes – auf der Seite so gesagt. „Menü“ nur mit Maustasten. Im Spiel
  ungeprüft.
  **Ränge** (6.6.2.0, seit 6.6.2.1 als Liste am Symbol; Beta-Test:
  „die einzelnen Ränge auswählen und nicht immer den höchsten“, dann
  „ein Dropdown mit den Rängen, wenn ich den Zauber wähle“): hat ein
  Zauber mehrere Ränge, öffnet der Klick in der Tafel
  (`CC.PickSpell`) die Liste von `WeintCodex.OpenDropMenu` am Symbol –
  „Höchster Rang – steigt mit“ legt ihn **ohne** Rang (der Client wirkt
  den höchsten, ein neu gelernter greift von selbst), jeder andere
  Eintrag genau diesen Rang. Ein Zauber mit einem Rang wird sofort
  gelegt. Gespeichert wird der Text des Zauberbuchs
  (`rank = "Rang 3"`), das Attribut heißt dann `Erneuerung(Rang 3)`
  (`CC.SpellAttr`) – die Makro-Schreibweise. Ob der Forever-Client
  herausgibt und `Name(Rang N)` im Attribut annimmt: ungeprüft.
* **Erinnerungen** (6.4.0.0, `ui/reminders.lua`, eigenes Modul): ein
  Regelwerk aus kleinen Tabellen – `buff` (Buff fehlt), `weapon` (Waffe
  ohne/mit ablaufender Verzauberung, `GetWeaponEnchantInfo`), `pet`
  (Begleiter war da und ist weg), `proc` (Symbol, solange ein eigener
  Buff läuft), `cooldown` (Symbol mit Abklingzeit). Zauber nennt der
  Spieler (Name oder ID, `R.Resolve`); Vorschläge je Klasse nur ohne
  Zauber-ID (Waffe, Begleiter). Erinnerungen ruhen im Kampf (einstellbar):
  dort nennt der Client Auren oft geheim, und eine geheime Aura ist
  „weiß nicht“, nie „fehlt“. Procs und Abklingzeiten bekommen Werte
  durchgereicht (Dauerobjekt, sonst `SetCooldown` mit dem Wert, wie er
  kommt); entschieden wird im Kampf nichts. Der Regel-Editor nutzt zwei
  neue Zellen im Einstellungs-Baukasten: `input` (Eingabefeld) und
  `custom` (frei gebaut, feste Höhe). Die Seitenleiste wurde dafür von
  40 auf 36 px je Eintrag verdichtet.
  **Regeln gelten je Klasse** (6.6.0.5, Beta-Test: Schlachtruf-Erinnerung
  auf dem Jäger – die Einstellungen sind accountweit). Neue Regeln tragen
  `class` (die Klasse, auf der sie angelegt wurden) oder `R.ALL` („Alle
  Klassen“, Auswahl „Gilt für“ im Editor); Vorschläge tragen ihre Klasse.
  `R.Applies`/`R.Here` filtern Erinnerungen, Procs und Abklingzeiten.
  Regeln von vorher (ohne `class`) entscheidet der Client: ein Zauber
  gilt, wenn der Charakter ihn kennt (`WeintCodex.Trainer.Known`); einer,
  den er nicht kennt oder nicht auflösen kann, gilt nicht – außer der
  Client kann gar nicht fragen („weiß nicht“ ≠ „gilt nicht“). Waffe gilt
  nur, wo sie Vorschlag der Klasse ist, Begleiter bis 6.13.1.0 überall
  (seitdem wie die Waffe). Die Liste zeigte bis 6.13.1.0 alle Regeln,
  fremde blass mit „(hier aus)“ – seitdem nur die dieses Charakters.
  **Seelenstein** (1.0.16.5, `R.SoulstoneHit`): für Hexenmeister in der
  Gruppe, Stein bereit, niemand trägt ihn. Seit 1.1.9.0 (Spieler: „auch
  in Gruppen ab zwei Personen“) nur mit **Heiler** in der Gruppe
  (`R.GroupHealer`/`R.UnitIsHealer`): Rolle aus `UnitGroupRolesAssigned`,
  sonst bei Heilerklassen der Baum mit den meisten Punkten über das
  Betrachten – dieselbe Warteschlange wie „Segen verteilen“
  (`PB.QueueInspect`/`PB.InspectNext`, eine Frage zur Zeit, 5 s
  Zeitsperre `PB.INSPECT_WAIT`, nie im Kampf); läuft „Segen verteilen“
  nicht, treibt die Erinnerung sie selbst (`R.AskTrees`, `INSPECT_READY`
  → `R.OnInspect`). Die Klasse allein macht keinen Heiler; unbekannt =
  keine Erinnerung.
  **Höhere Ränge und Buffliste** (1.1.10.0, Bild eines Jägers: „Aspekt
  fehlt“ und „Aura des Volltreffers fehlt“, beide in der Leiste): gefragt
  wurde nur nach der Nummer der Regel (Rang 1) und nach dem Namen
  (`GetAuraDataBySpellName`), der auf Forever nicht traf. `R.PlayerAura`
  sucht danach unter allen Rängen (`R.Ranks`: Rangkette aus
  `data/trainer.lua`, sonst die `requiredIds` – verknüpft nur bei gleichem
  Namen im Client, ein vorausgesetztes Talent zählt nicht) in der Liste
  aller eigenen Buffs nach Index (`R.OwnAuras`, je Moment einmal gelesen;
  `R.ScanAura`: Nummer oder Name, ohne Groß-/Kleinschreibung). Nicht lesbar
  = die alte Antwort; im Kampf werden Buffs weiter nicht geprüft. Auch die
  Namen der Ersatz-Buffs (`AuraByName`). `/wcui prüfen` → „Erinnerungen:
  Buffs“: je Regel gefunden/nicht/weiß nicht, Ränge, eigene Buffs mit Nummer.
  **1.1.16.3 – Ersatz im Kampf** (dritte Meldung derselben Person: Dornen
  und Feuerschild des Wichtels): 1.0.14.7 ließ einen *vor* dem Kampf
  gesehenen Feuerschild im Kampf weiter gelten; der Wichtel wirkt ihn aber
  meist *im* Kampf, überschreibt die Dornen, und fremde Auren gibt der Client
  im Kampf nicht heraus. Seither: jede Regel mit Ersatz (`R.ALSO`) sagt im
  Kampf ohne eigenen Buff „weiß nicht“ (`nil`), nie „fehlt“ – erinnert wird
  außerhalb des Kampfes. Preis: wer im Kampf wirklich ohne Dornen ist, sieht
  es erst danach. Feuerschild-Nummern 2947/8316/8317/11770/11771 gegen die
  Daten eines Forever-Addons geprüft (gleich wie Classic).
  **1.1.10.1** (Prüfbericht des Jägers: „Eigene Buffs: nicht lesbar“, außer
  Kampf): die Liste gibt der Client nicht heraus, die Frage nach einer
  Nummer schon – `R.ScanAura` fragt jeden Rang mit
  `GetPlayerAuraBySpellID`, dann die Liste; `R.OwnAuras` über Index, Platz
  (`GetAuraSlots`) oder `UnitBuff`, Grund in `R._own.why`. Gleichnamige
  Talente (Aura des Volltreffers: Talent 1299346, gelehrter Rang 1 auf
  Forever 1299348) sind kein Rang: `R.OnlyPrereq` (im Lehrerbestand nur
  Voraussetzung) – ihre Aura zählt nirgends.
  **1.1.10.2** (zweiter Prüfbericht, Gruppe in den Blackrocktiefen, außer
  Kampf): „Auras cannot be accessed when secret while tainted by
  'WeintCodex'“ für `GetAuraDataByIndex` und `GetAuraSlots` – die eigenen
  Auren sind dort **auch außerhalb des Kampfes** gesperrt, und
  `GetPlayerAuraBySpellID` antwortet dann `nil` statt „gesperrt“. Das war die
  eigentliche Ursache. `R.AurasLocked()`: sagt die Liste „secret“, ist jeder
  Buff „weiß nicht“ (`R.PlayerAura` → `nil`), keine Buff-Erinnerung, bis die
  Sperre fällt. Gemessen (Spieler): nach Dagran Thaurissan kam kein
  `ENCOUNTER_END`, der Client hielt den Kampf bis zum Verlassen der Instanz
  für laufend – die Sperre hielt über den Reload, draußen war sie weg.
  `/wcui prüfen` nennt Sperre, Art der Instanz und „Bosskampf laut Spiel“
  (`IsEncounterInProgress`). Der Bossmod beendet einen solchen Kampf selbst
  (`BM.EncounterStale`, Abschnitt *Bosskämpfe*).
  **Waffe getrennt gemessen** (1.1.10.0, Spieler: Hexenmeister mit
  Feuerstein und frischem Zauberöl sah weiter „noch 3 min“): auf Forever
  liegt der Feuer-/Zauberstein als Verzauberung der Art *Imbue* (2 h) auf
  der Waffe, Öle und Wetzsteine als *Temporary* – beide zugleich. Das
  alte `GetWeaponEnchantInfo()` nennt nur die erste je Hand, darum hing
  die Restzeit des Steins am Öl. Jetzt `R.WeaponEnchants(hand)` über
  `C_Item.GetWeaponEnchantInfo(0|1)` (Liste mit `enchantType`,
  `Enum.ItemEnchantType`), `R.WeaponHas(hand, want)` misst je Art; die
  Regel sagt, welche sie will (`R.EnchantKind`: Öl → temp, Stein und
  Schurke/Schamane → imbue, sonst jede). Ohne Art aus dem Client (alte
  Schnittstelle) zählt jede Verzauberung für jede Regel – wie vorher.
  Neue Art `stone` („Feuer- oder Zauberstein auf der Waffe“, `R.STONES`,
  herstellbar über `R.STONE_CREATE`), Vorschlag für Hexenmeister,
  einmalig für bestehende nachgetragen (`R.SeedStone`, Kontomerker
  `seededStone`); Texte je Art („Zauberöl: noch …“, „Feuer-/Zauberstein:
  noch …“). `BT.MainHandEnchant` fragt nach *imbue*, „Waffe“ in
  `/wcui prüfen` listet je Hand die Arten. Grundlage ist die
  Beschreibung der Schnittstelle in NaowhForever (nur die Beschreibung,
  kein Code) – im Spiel nicht geprüft.
  **Munition und Vorrat** (6.6.0.6, Beta-Test „Erinnerung bei zu wenig
  Munition“): `ammo` liest den Munitionsplatz (Platz 0,
  `GetInventoryItemID`/`GetInventoryItemCount`); ist er leer, nachdem
  Munition drin war, zählt dieselbe Sorte in den Taschen („Munition
  leer“). Nie gesehen oder keine Antwort: keine Erinnerung – „weiß
  nicht“ ist nicht „0 übrig“. `item` nennt einen Gegenstand (Name oder
  ID, `R.ResolveItem`; Namen löst der Client nur für schon gesehene
  Gegenstände auf) und zählt mit `C_Item.GetItemCount`. Mindestmenge
  `min`, ohne Angabe 200 (Munition) bzw. 1 (Vorrat). Vorschlag für
  Jäger: Begleiter und Munition. Ob der Forever-Client den
  Munitionsplatz so führt, ist im Spiel ungeprüft.
  **Laune des Begleiters** (6.13.1.0, Beta-Test als Jäger: „sehen, wie
  glücklich mein Pet ist … am besten als Reminder“): `happy` erinnert,
  solange die Laune unter `below` liegt (3 „nicht glücklich“, Standard;
  2 „unglücklich“). Gelesen über `UIKit.PetHappiness()`
  (`GetPetHappiness`, 1–3; fehlt die Funktion, keine Laune wie beim
  Wichtel, oder geheim: `nil` – keine Erinnerung, nie „unglücklich“).
  Derselbe Wert zeichnet am eigenen Begleiterrahmen einen Punkt in
  `success`/`warning`/`danger` (`Frame:UpdateHappiness`, Tooltip
  „Laune: …“), weil die Oberfläche den Rahmen des Spiels mit seinem
  Gesicht versteckt. Vorschlag für Jäger: Begleiter, Munition, Laune.
  Gemessen ist nur, dass der Client die Laune kennt (Charakterfenster,
  `PetPaperDollPetHappinessInfo`). **Gemessen mit 6.13.1.0:** kein Punkt –
  `GetPetHappiness` antwortet auf Forever nicht. Seit 6.13.2.0 sammelt
  `/wcui prüfen` („Begleiter“), wo der Client die Laune führt; erst mit
  diesem Bericht kommt eine zweite Quelle, keine geratene.
  **Gemessen mit 6.13.2.0:** kein `GetPetHappiness`, aber
  `C_PetInfo.GetPetHappiness`; Energieart Happiness (27, max. 1000)
  geheim auch außer Kampf. Seit 6.13.3.0 fragt `K.PetHappinessSource()`
  diese Funktion (ohne Argument, dann mit `"pet"`) mit Gegenprobe über den
  Schaden in Prozent (`K.HAPPY_DAMAGE`, 75/100/125). **Gemessen mit
  6.13.3.0** (Client 1.60.1, Build 70235, außer Kampf): `3, 125, 20` –
  Laune, Schaden, Treuerate wie in Classic, offen, mit und ohne `"pet"`;
  der Punkt am Begleiterrahmen erscheint. Ungemessen: ob der Wert im Kampf
  geheim wird (dann geht der Punkt im Kampf aus – „weiß nicht“).
  **Liste je Charakter** (6.13.2.0): die Regeln bleiben accountweit, die
  Liste zeigt, was hier gilt (`R.ListedRules`, Stelle der Regel in
  `index`, Entfernen über sie), den Rest als Zählzeile; „Alle zeigen“
  (`R.listAll`) holt ihn blass dazu. Alte Regeln ohne Klasse der Arten
  `R.CLASS_KINDS` (Waffe, Begleiter, Laune, Munition) gelten nur, wo die
  Klasse sie vorschlägt.
* **Fenster des Spiels** (6.3.1.6, `ui/windows.lua`): Charakterfenster
  und Teilfenster, erste Stufe nur die Hülle (Schmuck der Vorlage weg,
  Kachel darunter). Inhalte werden nie angefasst. Was innen noch nach
  Holz aussieht, nennt `/wcui fenster`. Seit 6.3.1.7 zweite Stufe:
  `W.HIDE_ATLAS` blendet die dort gemessenen Atlanten aus (Muster, nie
  Inhalte; `RaceBG` bleibt), die Plätze bekommen einen 1-px-Rand.
* **Speicher** (6.6.1.8, Beta-Test: „zwischen 10 und 30–40 MB, dann ein
  Reset, ab 8 MB von vorn“). Das ist kein Leck, sondern Wegwerf-Speicher,
  den die Bereinigung des Spiels einsammelt; die 8 MB Sockel sind Code
  und Daten (gut 2 MB Quelltext). Was geändert wurde:
  **Erinnerungen** sammeln Ereignisse (`R.Schedule`, ausgewertet höchstens
  alle 0,1 s – `SPELL_UPDATE_COOLDOWN` und `UNIT_AURA` kamen im Kampf
  mehrfach je Zauber) und merken sich aufgelöste Zauber (`R.Resolve`,
  geleert bei `SPELLS_CHANGED`, beim Laden und bei Einstellungen);
  **Schadensanzeige** zeichnet auf ihre Mess-Ereignisse höchstens alle
  0,25 s neu (`DM.RefreshSoon`); **Aktionsleisten** fassen
  `ACTIONBAR_SLOT_CHANGED` zusammen (0,2 s). Messen: `K.Measured(name,
  fn)` legt sich um Takte und Ereignisse der oft laufenden Teile und
  zählt nur während `/wcui speicher` (30 s): Aufrufe, neu belegter
  Speicher (`collectgarbage("count")` davor/danach, nach unten ungenau,
  wenn die Bereinigung mittendrin läuft) und Zeit; der Bericht nennt das
  Wachstum des Addons und die acht größten Erzeuger je Sekunde.
  Erste Messung im Beta-Test (6.6.1.8, im Kampf): 402 KB/s gemessen,
  davon **Aktionsleisten 354 KB/s** bei 89 Aufrufen/s – das Einblenden
  „nur bei Maus darüber“ baute jedes Bild eine frische Liste aus ~14
  Tabellen (`Faded`). Seit 6.6.1.9 gemerkt (neu nur in
  `UpdateMouseover`, die Flächen werden beim Prüfen nachgeschlagen);
  `load_test.lua` misst mit dem echten Speicherzähler, dass 300 Bilder
  unter 30 KB bleiben (vorher 141 KB im Prüflauf). Zweiter: **Questpfeil**
  28 KB/s – seitdem fünfmal je Sekunde ein ganzer Durchlauf, dazwischen
  dreht `QA.Turn` nur den Pfeil aus den gemerkten Punkten (`QA._aim`).
  **6.14.0.2** (Beta-Test, gelaufen und geplündert: 17,5 MB, 62,6 KB/s,
  Questpfeil 26,2 KB/s, Plaketten 11, Minikarte 3,6):
  * **Eigene Lage ohne Vektoren** (`ui/kit.lua`: `K.BestMap`,
    `K.PlayerWorld`, `K.PlayerMapXY`, `K.ToWorld`). `GetPlayerMapPosition`
    und `GetWorldPosFromMapPos` legen je Aufruf eine Tabelle mit allen
    Methoden des Mixins an; `UnitPosition` nennt Zahlen. Genommen wird es
    nur nach **Abgleich** mit dem Weg über die Karte (gleicher Kontinent,
    auf 2 Einheiten genau, nicht auf der Diagonale – dort sähen vertauschte
    Achsen gleich aus), wiederholt alle `K.POS_CHECK_EVERY` = 10 s. Stimmt
    es nicht oder schweigt der Client, bleibt der alte Weg – die
    Zuordnung der Achsen ist also gemessen, nicht angenommen.
    Kartenkoordinaten (Minikarte, Weltkarte im Komfort) aus der Lage und
    den Ecken der Karte (je Karte einmal gerechnet).
  * **Questpfeil plant aus dem Zwischenspeicher**: Ort, Stufe, Gruppe,
    erfüllt je Quest liest `FillPlanCache` nur nach einem Ereignis des
    Questlogs (`QA.PlanDirty`) oder beim Kartenwechsel; der Lauf alle 5 s
    rechnet nur Entfernungen, Kandidaten und Sortierung ohne neue
    Tabellen. Das Ziel wird ohne Ereignis alle `QA.RESOLVE_EVERY` = 3 s
    statt jede Sekunde neu gesucht (Questlog, Wegpunkt, Leiche und Gebiet
    erzwingen es sofort), seine Weltlage nur, wenn sich der Ort ändert;
    `QA.Nav` nutzt eine Tabelle.
  * **Plaketten**: `FillTexts` (läuft bei jedem `UNIT_HEALTH`) ohne
    Tabelle je Aufruf (`TEXT_KEYS`), `BarColor` ohne Closure; der
    Questfortschritt (`C_TooltipInfo.GetUnit` – eine große Tabelle je
    Plakette) wird je Schub `QUEST_LOG_UPDATE` einmal gelesen
    (`NP.QueueQuestRefresh`, `NP.QUEST_DELAY` = 0,5 s) statt je Ereignis.
  * Im Prüflauf (Attrappe mit Vektoren wie im Spiel): Questpfeil
    48,7 → 6,0 KB/s, Plaketten 107,5 → 33,7 KB/s; `load_test.lua` hält
    100 Läufe des Pfeils unter 6 KB und 100 Treffer an einer Plakette
    unter 2 KB.
  * **Ruhender Bestand**: Lehrerdaten je Klasse und Classic-Beute je
    Dungeon werden erst beim ersten Zugriff gebaut (gut 450 KB weniger
    beim Laden, siehe `docs/systems/character.md` und
    `docs/systems/dungeons.md`).
  * **`/wcui speicher`** nennt zusätzlich den Wert **nach dem
    Aufräumen** (`collectgarbage("collect")`, dann neu gemessen) – „Speicher
    jetzt“ zählt Abfall mit, bis die Bereinigung des Spiels ihn holt.
* **Gespräche** (6.6.1.4, Beta-Test: „die normale Interaktion von
  Questgebern, Gastwirten etc. muss angeglichen werden“): `GossipFrame`,
  `QuestFrame`, `ItemTextFrame` (`W.DIALOGS`) bekommen die Fensterhülle,
  das Pergament geht über `W.HideLarge`, dunkle Schrift wird hell – und
  zusätzlich dunkle **Farbcodes im Text** (`W.LightCodes`: nur Codes mit
  jedem Kanal < 0x50, damit Rot und Grün bleiben): die Gesprächsoptionen
  setzen Questnamen als `|cff000000…|r` in den Text. Nachgezogen beim
  Zeigen jedes Quest-Teilfensters (`W.SHOW_HOOKS`), nach
  `GossipFrame:Update`/`Refresh` und im Takt des offenen Fensters.
  `MerchantFrame` nur Hülle und Knöpfe. Im Spiel ungeprüft. Seit 6.8.0.4
  in Gold (`ui/gossip.lua`, siehe *Gespräche in Gold*).
* **Zauberbuch** (6.4.1.2): dieselbe Fensterhülle wie das
  Charakterfenster (`PlayerSpellsFrame`/`SpellBookFrame`), Pergament-
  Atlanten weg, Zaubersymbole eckig (erkannt an `Button.Icon`/`Border`/
  `IconMask`), dunkle Schrift hell (`W.IsDark`, Haken auf
  `SetTextColor`). Der Forever-Client sieht anders aus als der Quelltext
  des Spiels – was bleibt, nennt `/wcui fenster`. Seit 6.4.1.3 zusätzlich
  große Bilder nach Fläche (≥ 15 % des Fensters, `W.HideLarge`) in
  Fenstern mit „Spell“/„Talent“ im Namen, gefunden auch über
  `ShowUIPanel` (`W.Adopt`); eigene Flächen stehen in `W.own`.
  6.4.1.4 („nur schwarz ist langweilig“): `windowArt` – Talent-
  Landschaften gedämpft statt weg, Schein in der Klassenfarbe oben in
  jedem gestalteten Fenster; Goldschmuck nach den gemessenen Atlanten
  weg, Zustandsrahmen der Talente bleiben.
  6.4.1.5, dritte Stufe: Bedienelemente – Reiter (`TabSystem`) und
  `UIPanelButtonTemplate`-Knöpfe als Kachel, `RedButton-*`/
  `common-dropdown-a-button` entsättigt, Porträt-Rahmen ganz aus, Werte
  im Charakterfenster (`Label` vor `Value`) ohne Überlappung.
  6.5.0.0: Bildreiter nur ohne sichtbare Beschriftung und mit einem
  Bild, das sichtbar ist und etwas zeigt (`W.HasLabel`,
  `W.ShowsPicture`). Die Textreiter „Primär“/„Sekundär“ im Talentfenster
  haben dieselbe Vorlage mit leerem, verstecktem `.Icon` – als Bildreiter
  genommen, trugen sie einen Rand mitten auf der Schrift.
* **Tageszeit-Ecke** (6.3.1.6): `dayCorner` der Minikarte.
* **LibDBIcon friert Schichten ein** (6.3.1.6): vor `SetFrameStrata`
  erst `SetFixedFrameStrata(false)`, sonst wirkt es nicht.
* **Erfahrungsbalken** (6.3.1.5, `ui/xpbar.lua`): Reiter „Erfahrung“ der
  Aktionsleisten, keine eigene Zeile in der Seitenleiste. Erfahrung mit
  erholter Verlängerung; auf Höchststufe der beobachtete Ruf, ohne ihn
  kein Balken (kein gemessenes Nichts). Tempo je Stunde nur aus in dieser
  Sitzung gemessener Erfahrung, als Schätzung benannt. Die Leiste des
  Spiels bleibt, wo sie ist, nur unsichtbar und ohne Maus.
  Seit 6.6.0.1 (`xpQuests`): ein grünes Stück (`GameColors.xpQuest`) vom
  Stand bis dorthin, wo man nach Abgabe aller abgabebereiten Quests
  stünde (höchstens bis zum Ende der Stufe); der Tooltip nennt die Summe,
  den Stand danach oder „Stufe N+1 · +Rest“ und die Summe aller Quests im
  Log. Werte je Quest von `GetQuestLogRewardXP(questID)`, abgabebereit
  über `C_QuestLog.ReadyForTurnIn`/`IsComplete`. Fehlt die Funktion, gibt
  es kein Stück und keine Zeile – nie eine 0.
* **Tageszeit = `MinimapCluster.DielFrame`** (6.3.1.4, gemessen mit
  `/wcui maus`): kein Knopf, nimmt keine Maus an.
* **Reiterleiste in `MEDIUM`** (6.3.1.4, Verdacht): `GeneralDockManager`
  eine Schicht über dem Chatfenster.
* **Chatfläche in `BACKGROUND`** (6.3.1.3): als Kind des Chatrahmens in
  `LOW` hob das Spiel sie auf dessen Stufe, über die Reiter. Eine Schicht
  tiefer liegt sie unabhängig von jeder Stufe darunter.

## 6.3.0.0: Antworten auf den vierten Beta-Test

**Im Spiel ungeprüft.**

* **Weißer Zielrahmen.** UnitWatch zeigt den Rahmen erst *nach*
  `PLAYER_TARGET_CHANGED`; `RefreshUnit` zeichnete nur sichtbare Rahmen.
  Jetzt: zeichnen, sobald die Einheit existiert, und bei `OnShow`.
* **Debuffs auf Plaketten: die Symbole des Spiels.** `auraSource =
  "game"` lässt den Aurenrahmen der Plakette des Spiels
  (`UnitFrame.AurasFrame`/`BuffFrame`) **an seinem Platz**: der
  Blizzard-UnitFrame bleibt sichtbar, alle seine anderen Kinder und
  Regionen gehen auf Alpha 0 (ein `hooksecurefunc`-Haken auf `SetAlpha`
  hält sie dort); am UnitFrame bleibt nur `UNIT_AURA` angemeldet.
  **Nie Anker lesen:** 6.3.0.0 hängte den Rahmen an unsere Plakette und
  merkte sich dafür `GetPoint` – im Beta-Client ein Fehler („Can't
  measure restricted regions“), und umgehängt zeichnete er einen weißen
  Balken über den Namen (6.3.0.1). Die eigenen
  Symbole (`own`) bleiben wählbar, bis klar ist, warum sie im Beta-Client
  nicht erschienen. Einmal je Sitzung (`UIAuras.AUTO_REPORT`) schreibt
  WeintCodex die Auren-Prüfung in den Chat.
* **Chat** als eine Kachel: Reiterzeile mit Linie, Reiter bleiben
  sichtbar (`CHAT_FRAME_TAB_*_NOMOUSE_ALPHA`), Knöpfe klein in der
  Reiterzeile, Eingabe bündig.
* **Schadensanzeige** wie Details, soweit die Messung des Spiels es
  hergibt: Klassensymbol, Anteil (nur mit offenen Zahlen), eigene Zeile
  angeheftet und markiert, Tooltip mit Zaubern, frühere Kämpfe.
  **Seit 6.9.0.8** (Beta-Test: „es fehlt noch ein bisschen im Vergleich
  zu Details, gerade ein Threatmeter“):
  * *Pro Sekunde als Rangliste* (`Dps`, `Hps`; Messart mit `perSecond`):
    Balken nach `amountPerSecond` (`DM.BarField`), sonst stünde ein
    kürzerer Balken über einem längeren. Aufschlüsselung und Zauber
    über `base` (Schaden/Heilung). Dazu `Absorbs`,
    `AvoidableDamageTaken`, `EnemyDamageTaken` – alle nur, wenn
    `Enum.DamageMeterType` sie nennt (`DM.Modes`); ohne Enum die sechs
    Grundarten, damit das Fenster selbst sagt, dass die Messung fehlt.
    Die Enum-Namen sind aus der Retail-Dokumentation – was fehlt,
    erscheint nicht. **Gemessen (04.10.2026, Client 1.60.1, Build 70205, `/wcui prüfen`): alle elf
    Messarten kennt der Client.**
  * *Bedrohung* (`threat`, wie Tiny Threat): kommt nicht aus
    `C_DamageMeter`, sondern aus `UnitDetailedThreatSituation` je
    Gruppenmitglied und Begleiter auf dem Ziel (freundliches Ziel:
    dessen Ziel, `DM.ThreatMob`). Balken = `scaledPercentage` bis 100:
    das Spiel rechnet die 110 %/130 % von Classic schon ein. Sortiert
    nur mit offenen Werten (`ThreatOrder`: Tank, Prozent, roher Anteil);
    mit geheimen bleibt die Reihenfolge der Gruppe **ohne
    Platznummern**. Offen 0 ohne Aggro fällt heraus, geheim bleibt drin.
    **Gemessen (04.10.2026, Client 1.60.1, Build 70205, `/wcui prüfen`):** die **eigene**
    Bedrohung kommt im Kampf **offen**, alle fünf Werte (Krieger Stufe 21,
    allein: `isTanking` true, `status` 3, `scaledPercent` 100,
    `rawPercent` 255, `threatValue` 145), und die **anderer Spieler**
    ebenso (Gruppe zu zweit: `party1` `scaledPercent` 78,18 bei
    `rawPercent` 86 = 86 / 1,10 – das Spiel rechnet die Grenze im
    Nahkampf wirklich ein). Das Bedrohungsfenster sortiert also mit
    Zahlen und Platznummern. Schlachtzug ungemessen, dieselbe Abfrage.
    Kein Zeitraum, keine Aufschlüsselung. Läuft im Takt ohne neue
    Tabellen (feste Einheitenlisten, Einträge aus einem Vorrat).
  * *Breite der Aufschlüsselung* (6.9.0.9): so breit wie die Reiter der
    Messarten (`ApplyWidth` in `BuildTabs`), mindestens 360 px – mit den
    neuen Arten lief „Bannungen“ aus dem festen Fenster.
  * *Melden* (Sprechblase, `DM.ReportMenu` → `DM.Report`): nur nach dem
    Kampf und mit offenen Zahlen, nie Beispielzahlen; was nicht geht,
    sagt ein Hinweis im eigenen Chat. Kanäle nach Lage
    (`DM.ReportChannels`). **Gemessen (04.10.2026, Client 1.60.1, Build 70205, `/wcui prüfen`):**
    `C_ChatInfo.InChatMessagingLockdown()` ist `false` (allein, im Kampf,
    offene Welt), und eine Meldung an die **Gruppe kommt an** (Gruppe zu
    zweit, nach dem Kampf). **Gemessen 05.10.2026: an die Gilde →
    `ADDON_ACTION_BLOCKED`** („geschützte Funktion UNKNOWN()“), obwohl der
    Klick ein Tastendruck war; `pcall` fängt es nicht, der Spieler sieht
    einen Lua-Fehler. Seit 6.10.4.6 schreibt WeintCodex selbst nur in
    Gruppe, Schlachtzug und Instanz (`DM.DIRECT`; Schlachtzug und Instanz
    ungemessen, dieselbe Sorte wie die Gruppe). Gilde, Sagen und Flüstern
    (`DM.SLASH`, „/w Name“) legen **eine** Zeile in die Eingabezeile des
    Chats (`DM.OneLine`: ganze Plätze, höchstens 255 Bytes;
    `ChatFrame_OpenChat`) – Enter sendet, dann schreibt das Spiel selbst.
    Das Menü sagt es („Gilde (Enter sendet)“). Ungemessen: ob die
    Eingabezeile auf Forever so aufgeht.
  **Aufschlüsselung seit 6.6.2.1** (Beta-Test: „frei verschieben, mehr
  Informationen, Vergleich, Graphen, Auren – auch Bufffood,
  Fläschchen“):
  * *Verschiebbar*: Ziehen verschiebt das Fenster, die Stelle bleibt
    (`bdX`/`bdY`); Rechtsklick setzt es wieder neben die Anzeige
    (`DM.PlaceBreakdown`).
  * *Drei Ansichten* unter den Messarten: **Zauber**, **Verlauf**,
    **Auren**.
  * *Vergleich* (`DM.SetCompare`, Liste `DM.CompareItems`: offene Namen
    derselben Liste): Kennzahlen mit „vs …“ und Unterschied in Prozent
    (`DM.Diff`, nur offene Zahlen), Zauber über die Zauber-ID
    zugeordnet mit schmalem zweitem Balken in der Klassenfarbe des
    anderen, gemeinsamer Maßstab nur mit offenen Zahlen – sonst je
    Spieler für sich skaliert, und das steht darunter.
  * *Verlauf*: `C_DamageMeter` nennt nur Summen. WeintCodex liest im
    Kampf einmal je Sekunde die Summen von Schaden und Heilung
    (`DM.Sample`, nur der letzte Kampf, höchstens 30 Minuten) und zeigt
    den Zuwachs je Abschnitt als 48 Säulen (`DM.Rates`, zwischen Proben
    linear), den Verglichenen als Linie. **Geheime Zahlen lassen sich
    nicht aufzeichnen** (Lua darf mit ihnen nicht rechnen) – gibt der
    Client sie im Kampf verdeckt heraus, steht genau das da. Ob er es
    auf Forever tut, ist ungeprüft.
  * *Auren*: im Kampf gibt der Client Addons die Auren anderer nicht
    heraus. Außerhalb liest WeintCodex die Buffs der Gruppe mit
    (`UNIT_AURA` gesammelt, höchstens alle zwei Sekunden;
    `DM.SnapAuras`, `DM.SnapAll` bei Gruppenwechsel und Kampfende) –
    die Ansicht zeigt den **Stand vor dem Kampf** mit Symbol, Restzeit
    und Tooltip, für beide Spieler im Vergleich. Welche Buffs Essen oder
    Fläschchen sind, sagt der Client nicht, und eine Liste der
    Verbrauchsgüter von Forever gibt es nicht – es stehen alle Buffs
    da, keine erfundene Einordnung.
* **Gestaltungsmodus** (`ui/editmode.lua`) statt „Rahmen entsperren“:
  siehe `docs/design/ui-2.0.md`, Phase 3.
* **Aktionsleisten**: leere Plätze aus (beim Ziehen sichtbar), flache
  Zustände, Schatten am Symbol, Abklingzahl in eigener Schrift.
  6.6.1.4: das Blinken bei automatischem Angriff/Schießen (`Flash`, ein
  roter Rahmen für den eingerückten Knopf des Spiels, saß schief) ist
  eine flache Fläche im Akzent über dem Symbol (0,3); ein Haken auf
  `SetAtlas`/`SetTexture` hält es so. Rot bleibt der Reichweite.
  **Seit 1.1.1.0 Ordnung:** Liste „Rahmen“ links nach Themen (`E.CATEGORIES`, Zuordnung über den Anfang des Schlüssels, Rest „Weitere“), Filter auf ein Thema (`K.SetMoverFilter`), Klick in der Liste wählt. Kleinere Flächen über größeren (`K.StackMovers`, Rahmenebenen `K.MOVER_BASE`…`K.MOVER_TOP`), Mausrad wählt reihum unter dem Zeiger (`K.CycleMover`, `IsMouseOver`), Ziehen nimmt den angewählten unter dem Zeiger (`K.DragTarget`). Namen oben links, nur wo sie passen (`K.PaintLabels`).

**6.3.0.1–6.3.0.3 (Beta-Test):** Plaketten-Auren an ihrem Platz statt
umgehängt (kein `GetPoint` auf eingeschränkte Rahmen); Aktionsleisten mit
einem Rahmen (`NormalTexture` per Haken unsichtbar), Fläche hinter jeder
Leiste (`barBackdrop`), Blätterpfeile weg. **Gemessen im Beta-Client:**
`C_UnitAuras.GetAuraDataByIndex` ist im Kampf für Addon-Code gesperrt –
ein eigenes Lesen der Auren (der „alte Weg“) kann im Kampf nichts; die
Knöpfe des AuraContainers sind verboten oder haben geheime Breiten.

**6.3.0.4–6.3.0.6: Leisten wie EllesmereUI, soweit es geht.** WeintCodex
ordnet die Knöpfe des Spiels je Leiste (Größe, Abstand, je Reihe, Anzahl,
Fläche, Maus darüber) – nur außerhalb des Kampfes, Knöpfe an ihrer
eigenen Leiste verankert; `layout = "game"` schaltet das ab. **Leisten
verschiebt WeintCodex nicht:** das Spiel stapelt die unteren Leisten in
Standardlage auch im Kampf selbst (`UpdateBottomActionBarPositions`), und
nach einem fremden Verschieben wurde genau dieser Aufruf blockiert
(`ADDON_ACTION_BLOCKED`, Beta-Test 6.3.0.5). Verschieben: Bearbeitungsmodus
des Spiels.

**1.1.39.2: Knöpfe hängen am Ankerpunkt der Leiste** (`AB.Origin`), nie an
ihrer Oberkante. Das Spiel bemisst eine Leiste neu, wann es will (`Layout`,
auch im Kampf); WeintCodex darf ihre Größe erst danach wieder setzen. Hängt
alles am selben Punkt wie die Leiste, ist ihre Größe für die Lage der Knöpfe
egal. In der **Vorlage** des Spiels für Forever hängt die Hauptleiste
außerdem am Mikromenü – wer nicht das Layout „WeintCodex“ aktiv hat, sieht
sie mit ihm wandern. `AB.WatchBar` hält fest, was sich bei einem Sprung
geändert hat (`/wcui prüfen`, Spur der Fehlerberichte).

**1.1.41.0: Leiste oben links gestrandet** (`AB.RescueBars`). Beim Laden eines
Layouts stellt das Spiel alle Rahmen nach oben links (`InitSystemAnchors`);
`UpdateBottomActionBarPositions` ordnet danach nur **sichtbare** Rahmen am
Standardplatz. Rastet eine Leiste im Bearbeitungsmodus an einem Rahmen ein,
der später ausgeblendet ist (`MainStatusTrackingBarContainer` auf Stufe 60,
Begleiter, Haltungen), hängt sie oben links; blendet das Spiel eine Leiste
aus, löst es das Eingerastete sogar dort ab (`BreakSnappedFrames`). WeintCodex
merkt sich den Platz relativ zu Leiste 1 im Profil (`barSpots`, zusammen mit
dem gespeicherten Anker des Layouts als Kennung) und setzt ihn über
`SetPointBase` – die einzige Ausnahme von „Leisten verschiebt WeintCodex
nicht“: nur außerhalb des Kampfes, nur eine Leiste, die **nicht** am
Standardplatz steht (die stapelt das Spiel nie selbst), nur bei gleichem
Anker. Ohne gemerkten Platz nur ein Hinweis. **1.1.41.1:** auch eine Leiste
**ohne Anker** (`GetNumPoints` = 0, sichtbar und doch nirgends) gilt als
gestrandet – das Spiel löst erst und setzt dann, und das Setzen kann
scheitern. Ersatz, wenn Leiste 1 den Anker verweigert: dieselbe Stelle am
Bildschirm. `AB.DescribeBars` nennt gespeicherten Anker und Kreise.

**6.3.0.7:** Schadensanzeige mit Aufschlüsselung per Klick (Kennzahlen,
Zauber mit Balken, Messart-Reiter, Blättern; nur was `C_DamageMeter`
offen herausgibt – Ziele und Treffer nennt es nicht). Chat: Reiter per
`SetAlpha`-Haken sichtbar, Infozeile darunter (ElvUI-Datenleiste,
Eingabezeile legt sich darüber). Taschenleiste im Stil der Aktionsknöpfe.

**6.3.0.9:** Chat-Kachel auf eigenem Rahmen unter den Reitern (sie lag
darüber), Bildlaufleiste aus. Tooltip (`ui/tooltip.lua`, Einstellungen
beim Modul „general“): Kachel, Klassen-/Qualitätsfarbe, flacher
Lebensbalken, kein Text gelesen. Minikarte oben im Bereich, fremde
Koordinaten ausgeblendet.

**Was noch fehlt (Phase 3 ff.):** Kachel auf allen Flächen (Chat,
Minikarte, Taschen), Schadensanzeige in Ruhe auf die Kopfzeile
zusammenklappen (jetzt: nur leiser), Chat-Hintergrund in Ruhe,
Gestaltungsmodus mit Einstellkarte, Infoleiste, Levelhilfe.

## Seltene Gegner *(6.16.0.0, `ui/rares.lua`, Seite im Komfort)*

Meldet einen seltenen Gegner, sobald er als Plakette
(`NAME_PLATE_UNIT_ADDED`), im Ziel, unter der Maus oder als Symbol auf
der Minikarte (`C_VignetteInfo`, `VIGNETTES_UPDATED`) auftaucht: Ton
(`SOUNDKIT.RAID_WARNING` – fehlt die Tabelle, kein Ton, keine geratene
Nummer), Zeile im Chat, Hinweis oben (Kachel, `rarealert` im
Gestaltungsmodus, Klick schließt, nach `RA.TOAST_TIME` = 12 s weg).
Derselbe höchstens alle `RA.REALERT` = 5 min; tot nur auf Wunsch; in
Instanzen nur auf Wunsch; Spieler nie. Gespeichert unter `comfort`
(`rareAlert` … `rareDead`), wie jeder Komfort-Helfer ab Werk **aus** –
ein eigenes Modul hätte die Seitenleiste des Einstellungsfensters über
ihr Maß gehoben (`load_test.lua`, 648 von 680 px).

**Selten ist, was gemessen ist:** der Client sagt es
(`UnitClassification` „rare“/„rareelite“ – auch für Gegner, die nicht im
Bestand stehen; die Zeile sagt dann „nicht im Bestand“), oder der
Bestand kennt die NPC-Nummer aus der GUID (`RA.NpcId`, nur `Creature`/
`Vehicle`). Geheime GUID oder geheimer Name: keine Meldung.
**Bestand:** `data/rares.lua`, **erzeugt** von
`.github/scripts/import_foreverguide.py` – 404 Gegner aus ForeverGuide
1.34.0 (seit 6.28.1.0; vorher 1.25.6) (Questie-Datenbank für Forever, `community`), je eine Zeile, gelesen
bei Bedarf (`RA.Info`): Name, Stufen, Merkmale (Elite, Platzhalter,
zähmbar, nachts, beschworen), Wiederkehr (aus Classic, `classic`, im
Hinweis „Wiederkehr in Classic 1:30–2:30 h“), Lagen. Nicht übernommen:
Fähigkeiten (Texte), Beute (Classic-Chancen), Modelle.
**Gedächtnis:** je Realm (`SavedData.rares[Realm][NPC oder Name]`), wann
und wo (deine Lage) zuletzt gesehen, ob tot – nie eine geschätzte
Wiederkehr. **`/wcui selten`**: Bericht der seltenen Gegner deines
Gebiets mit Wiederkehr und zuletzt gesehen. **`/wcui prüfen`**:
„Seltene Gegner“ (an/aus, Abfragen da, GUID des Ziels offen oder geheim,
Vignetten, zuletzt gemeldet).
Seit 1.1.46.0 dazu `data/rares_nf.lua` (**erzeugt** von
`.github/scripts/import_naowh_rares.py`): nur, was dort fehlt; Stufe `-` =
unbekannt (Totenkopf), keine Wiederkehr, weil keine Quelle eine nennt.

6.27.0.0: Klick auf den Hinweis nimmt ins Ziel und markiert (`rareClick`,
`rareMark`, Standard 8). Geschützter Knopf `WeintCodexRareTarget` an
`UIParent` (nicht am Hinweis – sonst ließe der sich im Kampf nicht
verstecken), `SetAllPoints(toast)`, Makro `RA.Macro`: `/cleartarget`,
`/targetexact Name`, `/tm [@target,exists] n` – das Leeren zuerst, damit
nie das alte Ziel markiert wird. Scharf nur außerhalb des Kampfes;
`RA.DisarmClick` beim Verstecken (im Kampf danach). „Automatisch ins
Ziel, wenn keins da ist“ gibt es nicht: Ziel wählen und Markieren gehen
nur auf einen Klick.

Elite/selten am Ziel- und Fokusrahmen (6.27.0.0, `ui/unitframes.lua`,
`classBadge`): `UF.Classification` → Schild über der linken oberen Ecke
und Rand in `GameColors.elite`/`rare`/`boss`; Spieler, normal, „minus“
und Unbekanntes bekommen nichts.

## Auktionspreise *(6.17.0.0, `ui/auctionprices.lua`, Seite im Komfort)*

Wunsch des Spielers nach dem Vorbild von ForeverGuide (Verhalten, kein
Code – das Addon hat keine Lizenz). Ein Knopf „Preise scannen“ in der
Titelzeile des Auktionshauses (Lage **ungemessen**) liest die Angebote;
danach nennt jeder Tooltip eines Gegenstands (`TooltipDataProcessor`,
nur `GameTooltip`/`ItemRefTooltip`) das günstigste Angebot je Stück,
Menge, Tag – in den Taschen auch den Stapel (`GetPrimaryTooltipInfo` →
`GetBagItem`, sonst `GetBagID` des Besitzers). Gespeichert unter
`comfort` (`ahPrices`, `ahStack`, `ahPassive`), der Helfer ab Werk
**aus**; geht ohne Oberfläche.

**Die Zahl ist kein „Wert“:** das günstigste Sofortkauf-Angebot je
Stück beim letzten Blick, kein Durchschnitt – ein einzelnes billiges
Angebot macht sie klein, darum stehen Menge und Tag daneben. Herkunft
ist dein eigener Blick ins Auktionshaus. Kein Eintrag: **keine Zeile**,
nie „0“. Beim letzten vollständigen Scan nicht dabei: „zuletzt vor N
Tagen · beim letzten Scan nicht im Angebot“ (abgeleitet aus dem Tag des
Eintrags und `store.full`, ohne eigenes Feld).

**Drei Wege:**

1. **Vollscan** (`C_AuctionHouse.ReplicateItems`), höchstens alle
   `AP.REPLICATE_EVERY` = 15 min. **Der Server schickt ihn stückweise**
   (gemessen von CheapUpgrades und CraftersJournal, 14./15.12.2026, nur die
   Zahlen übernommen: rund 450.000 Auktionen über etwa 50 s, die erste
   `REPLICATE_ITEM_LIST_UPDATE` nach rund 20 s mit etwa 40 %; an vollen Tagen
   Minuten bis zum Anfang). Seit 1.1.31.2 deshalb:
   - **Anfragen** (`SendReplicate`) erst, wenn das Auktionshaus Anfragen nimmt
     (höchstens `AP.SEND_WAIT` = 10 s), und bis `AP.SEND_TRIES` = 3 Mal, wenn
     das Spiel die Anfrage verwirft (`…THROTTLED_MESSAGE_DROPPED`).
   - **Lesen** (`ReadStep`) schon während des Ankommens, 0-basiert, höchstens
     `AP.FRAME_MS` = 5 ms je Bild. Fertig, wenn die Zahl der Zeilen
     `AP.STILL` = 4 s still steht – `AP.STILL_SHORT` = 20 s, wenn es weniger
     als halb so viele sind wie beim letzten Mal (`store.rows`). Stichproben
     (`s.marks`) prüfen am Ende, dass die Liste nicht ersetzt wurde.
     Was danach noch kommt, liest `AP.Capture` als Rest nach.
   - **Alte Zeilen sind keine Antwort:** der Client hält den vorigen Scan;
     ohne Meldung zählt nur eine andere Zahl als vor der Anfrage (`s.startN`,
     `AP.baseN`).
   - Bis 1.1.31.1 las WeintCodex bei der ersten Meldung und hielt das für
     alles – der Rest galt als „nicht mehr im Angebot“.
   - Schweigt der Server: mit brauchbaren Preisen (jünger als `AP.RECENT` =
     1 Tag) wartet der Scan bis `AP.REPLICATE_MAX` = 300 s und endet dann,
     ohne Preise folgt nach `AP.REPLICATE_WAIT` = 60 s die Suche. Eine Antwort
     innerhalb von `AP.LATE` = 600 s wird noch gelesen. `AP.SILENT_MAX` = 3
     Mal Schweigen hintereinander: `AP.SILENT_PAUSE` = 1 Tag kein Vollscan;
     drei Tage, wenn er antwortet, aber nichts lesbar ist (geheim).
2. **Suche** Seite um Seite – langsam, und die Liste im Auktionshaus zeigt
   dabei, was sie bringt. Seit 1.1.31.2 nur noch ohne brauchbare Preise oder
   auf den **zweiten Klick** binnen `AP.CONFIRM` = 20 s (`AP.WantsSlow`); der
   erste sagt, wie alt die Preise sind und wann der nächste Vollscan geht.
   `SendBrowseQuery` mit leerem Text (zwei Formen, `AP.Query`; alle
   Qualitäten, nach Preis, dann Name), weitere Seiten
   (`RequestMoreBrowseResults`) erst, wenn das Auktionshaus Anfragen nimmt;
   gelesen wird nur die neue Seite aus dem Ereignis. Fertig mit
   `HasFullBrowseResults`, sonst nach `AP.STALL` = 30 s ohne Seite
   **unvollständig** (dann setzt der Scan kein `full`). **Eine andere Suche**
   (der Spieler tippt, Favoriten, ein anderes Addon: Haken an
   `SendBrowseQuery`, `SearchForFavorites`, `SearchForItemKeys`) oder
   `AUCTION_HOUSE_BROWSE_FAILURE` beendet sie als unvollständig.
3. **Nebenbei** die eigene Suche des Spielers (`ahPassive`).

Ein **unvollständiger** Vollscan hebt keinen frischen, niedrigeren Preis an
(`AP.KeepLower`): das billigere Angebot kann in der fehlenden Hälfte stehen.

**Seit 1.1.3.0 außerdem** (Verhalten nach Naowh Forever und OneForAll,
kein Code):

- **Mitlesen** (`AP.Capture`, `AP.HookClient`): die 15 Minuten gelten für
  alle Addons zusammen. Ruft ein anderes Addon `ReplicateItems`, merkt
  WeintCodex die Zeit (`AP.foreignAt`, `store.replicateAt` – sonst fragte
  es selbst, bekam nichts und hielt den Server für stumm) und liest die
  Antwort wie einen eigenen Vollscan; der geht dann auch an die Gilde.
- **Beim Öffnen scannen** (`ahAutoScan`, ab Werk an, `AP.AutoScan`):
  `AP.AUTO_DELAY` = 2 s nach dem Öffnen, wenn der letzte Stand – eigener
  vollständiger Scan oder ganzer Scan der Gilde (`store.shared.at`) –
  älter als `AP.AUTO_AGE` = 30 min ist; **nur** über den Vollscan, nie
  seitenweise (die Suche stört, was der Spieler tippt), nie im Kampf,
  ohne Meldung bei Schweigen.

**Gemessen (6.18.0.1, Beta-Test):** der Vollscan antwortet auf Forever,
mit Ereignis – 66.155 Angebote, 2.982 Gegenstände, ohne Fehler. Die
Suche als Rückfall ist damit ungemessen geblieben.

**Ablage:** `SavedData.auction["Realm|Seite"]` mit Seite `Alliance`,
`Horde` oder `Neutral` (Karten 1446 Tanaris, 1434 Schlingendorntal, 1452
Winterquell – bestimmt beim Öffnen). Je Gegenstand **eine Zahl**
(`AP.Pack`/`AP.Unpack`: Preis · 10⁷ + Menge · 10⁴ + Tag seit 1.1.2026 in
Ortszeit; gekappt bei `AP.PRICE_MAX` ≈ 90.000 Gold und 999 Stück) – eine
Tabelle je Gegenstand hätte das Dreifache gekostet. Nach
`AP.KEEP_DAYS` = 30 Tagen fällt ein Eintrag heraus. Im Tooltip zuerst das
Auktionshaus, an dem du stehst (sonst deiner Fraktion), dann das neutrale
(„Auktionshaus (neutral)“).

**Nicht gebaut:** Durchschnitt über mehrere Scans, Gewinn je Rezept.
Preise von anderen Spielern seit 6.18.0.0, siehe unten. **`/wcui auktion`**:
Bericht beider Ablagen mit den letzten Schritten; **`/wcui auktion
scan`** startet bei offenem Auktionshaus; **`/wcui prüfen`**:
„Auktionspreise“ (an/aus, welche Wege der Client anbietet, Tooltip über
welchen Weg, letzter Scan).

### Preise von anderen Spielern *(6.18.0.0, `ui/auctionshare.lua`)*

Anlass (Beta-Test): ForeverGuide zeigte Preise „vor 6 Minuten“ ohne
Besuch im Auktionshaus – das Spielernetz von ForeverGuide 1.25
(`Net.lua`: versteckter Kanal `FGLayers`, Kennung `FGD`, ab Werk an). Die
**einzige Ausnahme** vom Grundsatz „nichts verlässt den Client“ (CLAUDE.md),
nur auf Wunsch: zwei Schalter unter `comfort`, nur mit `ahPrices`. Bis
6.26.11.1 ab Werk aus; seit 6.26.12.0 ab Werk an (Beta-Test: „standardmäßig
aktiv, wenn Auktionshaus an“) – wer Auktionspreise einschaltet, teilt und
hört zu, bis er einen der beiden Schalter abschaltet.

- **Gilde** (`ahShareGuild`, Kennung `AS.PREFIX` = `WCAH`, an `GUILD`):
  Nachrichten `Art:1:Seite:Zeit36[:…]` mit der Zeit des Servers
  (`GetServerTime`). Eigener vollständiger Scan → Angebot `O` (5 s
  später). Alle `AS.QUERY_EVERY` = 20 min Frage `Q`, wenn die eigenen
  Preise älter als `AS.FRESH_GAP` = 20 min sind. Wer mindestens so viel
  frischer ist, bietet nach 1–4 s an, außer jemand kam mit einem gleich
  guten zuvor. Der Fragende wählt nach `AS.WANT_WAIT` = 4 s den
  frischesten (`W:…:Name`), der schickt seinen Scan in Stücken `B`
  (`id,preis,menge` in Basis 36, ≤ 255 Zeichen) an die ganze Gilde – je
  Seite höchstens alle `AS.BROADCAST_GAP` = 30 min, **nur Eigenes aus dem
  letzten vollständigen Scan**, nie Weitergereichtes, nie Scans älter als
  6 h. Schlange: eine Nachricht je `AS.SEND_GAP` = 1 s, nicht im Kampf;
  nimmt das Spiel nicht an (Rückgabe ≠ 0), `AS.BUSY_GAP` = 5 s Pause.
- **ForeverGuide nur zuhören** (`ahListenFG`): Beitritt zu `FGLayers`
  `AS.JOIN_DELAY` = 12 s nach dem Einloggen (`JoinTemporaryChannel`),
  Kennung `FGD` angemeldet; gelesen werden nur `B:1:Seite:Zeit:Nr:…`
  im Kanal (`CHANNEL`). **WeintCodex sendet dort nie** – der Prüflauf hält
  jede gesendete Nachricht an `WCAH`/`GUILD`. Das Format steht im Kopf von
  `ForeverGuide/Net.lua`; übernommen ist das Format, kein Code. Ändert es
  sich, kommt still nichts mehr an – `/wcui auktion` zeigt „empfangen 0“.
  Ausschalten verlässt den Kanal nur, wenn ForeverGuide nicht läuft. Aus
  den Chatfenstern wird der Kanal nicht entfernt (Eingriff in Fenster des
  Spiels; der Kanal trägt nur Addon-Nachrichten).
- **Regeln für fremde Preise** (`AS.OnBulk`, `AS.ApplyPrice`): eigener
  Realm (Name-Realm des Absenders), nie von dir selbst, ganzer Scan nicht
  älter als deiner (−60 s), Zeit nicht mehr als 5 min in der Zukunft. Je
  Gegenstand gilt ein neuerer Tag; dein eigener Preis vom selben Tag geht
  vor. Mehr als `AS.OUTLIER` = 3× abweichend: zurückgehalten, bis ein
  **anderer** Absender etwas innerhalb von 2× meldet (`AS.held`, höchstens
  `AS.MAX_HELD`). Empfang je Absender und Scan; nach `AS.IDLE` = 12 s Stille
  fertig → `store.shared` (Zeit, Absender, Weg, Anzahl).
- **In derselben Zahl:** „von Spielern“ ist `AP.SHARED` = 5000 auf dem Tag
  (`AP.Pack(…, shared)`, viertes Ergebnis von `AP.Unpack`); Tage gehen
  dadurch bis `AP.DAY_MAX` = 4999 (2039). Tooltip: „von Spielern, heute ·
  3 Stück im Angebot“.
- Taktgeber `AS.Step` alle `AS.TICK` = 0,25 s, nur solange einer der
  Schalter an ist. Keine Zeile im Chat beim Empfang – bei vielen
  ForeverGuide-Nutzern käme alle 20 Minuten eine.

**Gemessen (6.18.0.1, Beta-Test):** der Kanal von ForeverGuide antwortet –
3.750 Preise von zwei Spielern in einer Sitzung, 10 Ausreißer
zurückgehalten, Empfänge sauber abgeschlossen; Namen in kyrillischer
Schrift kommen durch. Der erste Versuch (6.18.0.0) brach ab: das fünfte
Argument von `CHAT_MSG_ADDON` ist das Ziel, im Kanal dessen Name.
**Ungemessen:** die Gilde (niemand sonst mit WeintCodex), die Drosselung
beim Senden, ob der Beitritt eine Zeile im Chat zeigt.

## Flüstern als Messenger *(6.19.0.0, `ui/messenger.lua`, Seite im Komfort)*

Wunsch des Spielers nach dem Verhalten von WIM (WoW Instant Messenger
3.18.1 – „All Rights Reserved“: kein Code, keine Bilder, keine Töne).
Wird dir etwas zugeflüstert, geht ein Fenster auf: links die Gespräche
(neuestes oben, Ungelesene als Zahl, × nimmt eins aus der Liste – im
Verlauf löscht es), rechts der
Verlauf (Uhrzeit, Name in Klassenfarbe aus der GUID, du im Akzent,
Links klickbar), unten die Antwortzeile. Gespeichert unter `comfort`
(`msgOn` … `msgDirect`), der Helfer ab Werk **aus**; geht ohne
Oberfläche. `/wcui flüstern` öffnet und schließt.

**Mit dem Spieler entschieden (07.10.2026), nicht verhandelbar ohne ihn:**

- ~~**Der Chat bleibt.**~~ Bis 6.19.0.1 stand jedes Flüstern auch im
  Chat. **Neu entschieden in 6.19.1.0** (Beta-Test: „Whisper sollen nicht
  parallel auch im Chat zu sehen sein. Dafür ist dann wirklich dieses
  Messenger Fenster.“) – siehe *Nur im Fenster* unten.
- **Verlauf nur diese Sitzung** (`MS.conv`, `MS.MAX_LINES` = 200 je
  Gespräch, `MS.MAX_CONV` = 80; angeheftete und das offene fallen nie heraus). **Nie** in `WeintCodex_SavedData`: die
  Datei liest die Companion-App, und private Nachrichten gehören dort
  nicht hin. `load_test.lua` durchsucht die gespeicherten Daten nach dem
  Text der Prüfnachrichten.
- **Nur Flüstern und Battle.net-Flüstern**, nicht Gilde oder Gruppe.

**Antworten.** An die Gilde ist eigenes Senden gemessen gesperrt
(6.10.4.6, `ADDON_ACTION_BLOCKED`, `pcall` fängt es nicht). Darum öffnet
ab Werk ein Klick in die Antwortzeile die **Chatzeile des Spiels** mit
„/w Name “ (`ChatFrame_OpenChat`; Battle.net `ChatFrame_SendBNetTell`) –
Enter sendet, das Spiel sendet selbst. „Direkt aus dem Fenster senden“
(`msgDirect`, ab Werk aus, **ungemessen**) sendet über
`C_ChatInfo.SendChatMessage` bzw. `BNSendWhisper`. Meldet das Spiel
binnen `MS.BLOCK_WINDOW` = 1 s `ADDON_ACTION_BLOCKED`/`FORBIDDEN` für
WeintCodex, schaltet WeintCodex `msgDirect` ab, merkt die Messung
(`ui.msgDirectBlocked`, steht in `/wcui prüfen`) und gibt den Text an die
Chatzeile weiter – der Spieler sieht dabei einmal den Fehler des Spiels.

**Aufgehen.** Ist das Fenster zu, geht es beim nächsten Flüstern auf
(auch beim eigenen, `msgOutgoing`); ist es offen, bleibt das gewählte
Gespräch, das neue zählt als ungelesen. Im Kampf erst nach
`PLAYER_REGEN_ENABLED` (`msgCombat` schaltet das ab). Seit 6.19.1.0
klappt ein offenes Fenster bei `PLAYER_REGEN_DISABLED` ein (versteckt,
`MS.folded`) und geht danach wieder auf – mit dem Gespräch, das im Kampf
dazukam (`MS.pending`), sonst mit dem von vorher (`MS.OnCombat`).

**Nur im Fenster** (6.19.1.0, `msgHideChat`, ab Werk an, sobald der
Helfer an ist). Ein Chatfilter des Spiels (`ChatFrameUtil.AddMessageEventFilter`,
sonst `ChatFrame_AddMessageEventFilter`; welcher, steht in `/wcui prüfen`)
für Flüstern, Battle.net-Flüstern, Abwesend/Beschäftigt und „nicht
online“. Er gibt nur `true` zurück (verbergen), **nie** veränderte Angaben –
Chatzeilen werden weiter nie umgeschrieben. Und nur, was das Fenster
selbst lesen kann: Filter und Fenster fragen dieselbe Stelle
(`MS.Capturable`, für die Systemzeilen `MS.SystemTarget`). Geheimes
(Sperre des Spiels) bleibt im Chat – sonst stünde es nirgends.
Was der Chat dann nicht mehr tut, weil er die Zeile nie sieht: Ton und
blinkendes Symbol der Taskleiste (macht jetzt `MS.Ping`, höchstens alle
`MS.PING_GAP` = 3 s) und **die Taste „Antworten“ (R)**: das Spiel merkt
sich den Absender nur für Zeilen, die der Chat zeigt. Den Absender selbst
eintragen (`ChatEdit_SetLastTellTarget`) hieße, die Chatzeile des Spiels
zu verunreinigen (taint) – danach blockiert das Spiel geschützte Befehle
aus ihr (`/cast`, `/target`). Darum hängt sich WeintCodex seit 6.19.1.2 **hinter** die Taste
(`hooksecurefunc` auf `ChatFrame_ReplyTell`/`ChatFrameUtil.ReplyTell`,
`MS.OnReply`): das Fenster geht beim zuletzt Flüsternden auf (`MS.lastIn`,
ausdrücklich – auch im Kampf, als gelesen), und zielt die offene
Chatzeile auf jemand anderen (`MS.EditAimsAt`, Attribute nur gelesen),
öffnet WeintCodex sie neu mit „/w Name“ – derselbe Weg wie der Klick in
die Antwortzeile (`OpenGameReply`). Mit „Direkt senden“: Fokus in die
Antwortzeile des Fensters. Gemessen (Beta-Test 6.19.1.2): die Taste läuft
darüber, das Fenster geht auf. Seit 6.19.1.3 kommen Chatzeile bzw. Fokus
erst im nächsten Bild (`C_Timer.After(0, …)`): sofort geöffnet, fing die
Zeile das Zeichen der Taste („r“) auf – „/w Name“ ersetzt jetzt, was darin
steht. Ungemessen: ob ein Bild reicht.

**Seit 1.1.18.1 öffnet WeintCodex die Chatzeile des Spiels nie mehr**
(Fehlerbericht, 10×: `GetLastTellTarget` vergleicht einen geheimen Namen,
„tainted by WeintCodex“, Taste R im Kampf). Wer `OpenChat`/`SendBNetTell`
aus Addon-Code ruft, lässt das Spiel `LAST_ACTIVE_CHAT_EDIT_BOX` verunreinigt
schreiben – bis zum Neuladen; `ReplyTell` → `ChooseBoxForSend` scheitert dann
im Kampf. Darum: `OpenGameReply` lässt den Text im Feld, R hängt nur noch
das Fenster auf (Fokus ins eigene Feld, nur wenn keine Chatzeile offen ist),
der Chatfilter läuft nur mit „direkt senden“, nie in Instanzen
(`MS.InInstance`), nie in der Chatsperre (`MS.ChatLockdown`), nie im Kampf –
ein durchgelassenes (geheimes) Flüstern schriebe sonst einen verunreinigten
`SetLastTellTarget`. Solange er verbirgt, liegt die Taste „Antworten“ per
`SetOverrideBindingClick` auf `WeintCodexReplyButton` (`MS.SyncReplyKey`),
gelöst bei `PLAYER_REGEN_DISABLED`. Statt „Flüstern“ des Spiels umzulenken
(nur durch Ersetzen von Code des Spiels möglich) steht im Rechtsklickmenü
„Im Messenger flüstern“ (`MS.HookMenus`, `Menu.ModifyMenu`, auch im Kampf).
Eine Sperre im Kampf schaltet „direkt senden“ nicht ab. **Noch offen:**
Schadensanzeige (Melden), Flugspiele und die Link-Rettung im Chat
öffnen die Chatzeile auf Klick weiter selbst; Danke seit 1.1.37.0 nicht mehr
(`TH.Offer`, nur ein Hinweis mit Namen). **Jede Stelle, die die Chatzeile
anfasst, geht durch `K.ChatTouch(wer, fn, …)`** (`ui/kit.lua`, 1.1.37.0):
Zustand vorher/nachher über `issecurevariable`, `K.ChatTaintNote` merkt, ab
wann sie verunreinigt ist. `ER.Extra` hängt `K.ChatTaintReport` an
„Blockiert: SendChatMessage()“ (Fehlerbericht aus Zul'Farrak, Ursache offen);
`/wcui prüfen` → „Chat: Senden im Kampf“. Nie Text oder Empfänger.

**Zeit in der Liste geht weiter (1.1.16.2).** Meldung mit Bild: bei offenem
Fenster stand „jetzt“, bis man klickte (`MS.Preview` rechnet nur beim
Zeichnen). Das `OnUpdate` des Fensters ruft alle `MS.AGE_EVERY` (15) s
`MS.RefreshAges()` – nur die Vorschau der sichtbaren Zeilen, nie `Redraw`
(das leerte den Verlauf und verlöre die Bildlaufstelle).

**Chatfilter nur, wenn nichts Geheimes kommen kann (1.1.16.2).**
Fehlerbericht: „ChatFrameUtil.lua:638: attempt to compare local 'value' (a
secret string value, while execution tainted by 'WeintCodex')“ in
`GetLastTellTarget`, ausgelöst von der Taste R, außerhalb des Kampfes. Ursache
(abgeleitet, nicht im Client nachgelesen): der Chat ruft `MS.ChatFilter`
mitten in seiner Behandlung des Flüsterns auf; der Rest dieser Behandlung
läuft danach „von WeintCodex“ – auch das Merken des Absenders für R. Bleibt
die Zeile im Chat (Filter gibt `false`, weil der Absender geheim ist – im
Kampf), liegt ein geheimer Name mit unserem Makel im Speicher des Spiels, und
der Vergleich bei R scheitert später, auch draußen. Seither meldet
`MS.SyncFilter` den Filter nur an, solange `MS.WantFilter()`: Helfer an,
„Nur im Fenster“ an, nicht im Kampf (`MS.fighting` ab
`PLAYER_REGEN_DISABLED` – `InCombatLockdown` ist dort noch falsch), und kein
Geheimes außerhalb des Kampfes gesehen (`MS.SecretInFilter` →
`MS.secretOutside` bis zum Neuladen, ausgetragen einen Takt später, nie in
der Schleife des Chats). Im Kampf steht Geflüstertes deshalb auch im Chat;
das Fenster bekommt es trotzdem. `MS.Hiding()` verlangt `MS.filterOn`.
Grenzen: ob das Austragen (`RemoveMessageEventFilter`, selbst von uns
aufgerufen) im Spiel jede Spur entfernt, ist ungemessen; ein schon gemerkter
geheimer Name bleibt bis zum Neuladen.

**„/w Name“ und Klick auf einen Namen** (6.19.1.0). WeintCodex hängt sich
an die Eingabezeilen des Spiels (`HookScript` auf `OnShow`/`OnTextChanged`,
dazu `hooksecurefunc("ChatEdit_UpdateHeader")`) und **liest nur** deren
Attribute `chatType`/`tellTarget`. Steht dort `WHISPER` oder
`BN_WHISPER` mit Ziel, geht das Gespräch im Fenster auf (`MS.OnChatEdit`,
einmal je Ziel, bis die Zeile wieder zu ist; Battle.net über ein offenes
Gespräch gleichen Namens oder `BNet_GetBNetIDAccount`). Geschrieben wird
weiter in der Chatzeile – sie wird nie angefasst (kein `SetText`,
`Hide`, `ClearFocus`; `load_test.lua` hält das fest). Hängt an
`msgOutgoing`.

**Symbol** (6.19.1.0, `msgIcon`, ab Werk an): eine Kachel 32 × 32 mit der
Sprechblase aus `media/ui/icon_report.tga` (eigenes Bild), oben rechts
die Zahl der Ungelesenen (`MS.Unread`) – seit 6.19.1.1 auf einem Punkt im
Akzent (`disc.tga`) über der Ecke, ab 100 „99+“; hell, solange etwas
ungelesen oder das Fenster offen ist. Klick: auf/zu. Platz `messengerIcon`
in `ui/layout.lua`.

**Gelesen** (6.19.1.1, Beta-Test: „Da muss noch ne Zahl hin“): bis dahin
setzte das Aufgehen selbst das Gespräch auf gelesen – am Symbol stand nie
eine Zahl. `MS.Show(key, auto)`: von selbst aufgegangen (Flüstern, nach dem
Kampf) bleibt es ungelesen, bis du hinsiehst (`MS.MarkRead`): Maus über dem
Fenster (`OnUpdate` nur bei Ungelesenem, alle `MS.SEEN_EVERY` = 0,2 s),
Klick in die Antwortzeile, „Markieren“, Gespräch wählen, Öffnen über
Symbol oder `/wcui flüstern`. Hat das offene Gespräch Ungesehenes, zählt
jede weitere Nachricht dazu.

**Ziehen** (6.19.1.0, Beta-Test: „das Fenster ist nicht verschiebbar“):
Fenster und Symbol lassen sich direkt mit der Maus ziehen
(`K.DragToMove`), nicht nur im Gestaltungsmodus; die Stelle landet in
`ui.positions` wie dort.

**Sperre des Spiels.** Ist der Text geheim (`issecretvalue`, z. B. im
Bosskampf), wird er nie gelesen; das Fenster zählt nur („N während einer
Sperre nur im Chat“). WIM baut solche Nachrichten nachher nach – das geht
bei geheimen Werten nicht, und wir raten nicht.

**Dazu:** Abwesend/Beschäftigt (`CHAT_MSG_AFK`/`DND`) und „nicht online“
(Muster aus `ERR_CHAT_PLAYER_NOT_FOUND_S`) als graue Zeile in ein offenes
Gespräch – nie ein neues Gespräch für Fremde.

**Markieren** (6.19.0.1, Beta-Test „Sätze markieren und kopieren“): das
Nachrichtenfeld des Spiels kann keinen Text markieren. Der Knopf
„Markieren“ oben tauscht es gegen ein Textfeld nur zum Lesen an derselben
Stelle (`MS.SetCopyMode`), mit `MS.PlainHistory` – ohne Farben, Bilder und
Link-Kodes (`[Donnerzorn]` statt `|Hitem:…|h`). Mit der Maus markieren,
Strg+C kopiert; Tippen stellt den Text wieder her; Esc oder der Knopf führt
zurück zum Verlauf mit Farben und klickbaren Links.

**Enter zurück ins Gespräch (1.0.7.18, seit 1.1.6.0 Schalter `msgEnterBack`,
ab Werk aus).** Nach dem Senden aus dem Fenster öffnete das nächste Enter
bis `MS.ENTER_FOR` (600 s) wieder dieses Gespräch (`MS.OnEnterKey`). Ein
Spieler hatte es gewünscht; viele andere beschwerten sich (über den
Besitzer), dass sie nach einer Antwort mit Enter „weiter im Flüstern“ waren
statt in Gruppe oder Gilde schreiben zu können. Darum aus: Enter gehört
der Chatzeile des Spiels, wer es will, schaltet es auf der Seite an.


**Nur gültige Kodes in die Chatzeile (1.1.7.0, `K.ChatSafe`).** Der Server
nimmt von den `|`-Kodes nur `||`, vollständige Links (`|H…|h…|h`, auch in
`|cXXXXXXXX…|r`) und `|K…|k`; alles andere bricht mit „Invalid escape code“
ab – und liegt der Text von WeintCodex in der Chatzeile, mit *Lua Taint:
WeintCodex*. Jeder Text, den der Messenger oder der Dank sendet oder in die
Chatzeile legt, geht darum durch `K.ChatSafe(text, max)` (`ui/kit.lua`):
Farben ohne Link, Bilder und `|r` fallen weg, ein loses `|` wird `||`; gekürzt
wird nur an ganzen Stücken (nie in einem Link, `||` oder UTF-8-Zeichen), auf
255 Bytes **einschließlich** „/w Name-Realm “. Der Rest bleibt im Feld des
Messengers (`MS.Leftover`).

**Menüs des Spiels, die WeintCodex öffnet (1.1.39.1, `ER.OwnMenu`).** Jeder
Eintrag darin läuft als WeintCodex: „Charaktername kopieren“ ist verboten,
„Flüstern“ öffnete die Chatzeile aus WeintCodex heraus. Solche Menüs nur über
`ER.OwnMenu(name, fn, …)` öffnen; `ER.FixMenu` hängt beide Einträge auf den
eigenen Weg um (Fenster zum Kopieren, Messenger). Ein Linksklick auf einen
Spielerlink im Messenger geht nie an `SetItemRef` (`MS.ClickLink`).

**Die Chatzeile dem Fenster übergeben (1.1.32.1, `MS.CloseGameEdit`).** Nach
„/w Name“ oder Rechtsklick → Flüstern ist die Zeile des Spiels offen. Ihr den
Fokus zu nehmen, verunreinigt sie (`MS.SafeFocus`). Darum schließt sie der
Code des Spiels: `RegisterAttributeDriver(zeile, "state-visibility",
"[nocombat] hide")` wird beim Eintragen sofort ausgeführt und gleich wieder
gelöscht (blieb der Eintrag, wäre die Zeile dauerhaft zu). Vorher setzt
derselbe Weg `stickyType`/`chatType` auf die letzte Chatart ohne Flüstern –
sonst flüsterte jedes Enter weiter und käme nie mehr in Gilde oder Gruppe.
Im Chatstil „im“ wird die leere Zeile danach wieder gezeigt. Getipptes kommt
mit; Befehle („/…“), Unlesbares und ein Weiterflüstern des Spiels nach einem
bloßen Enter bleiben im Chat. Nie im Kampf, nie in der Chatsperre.
*Warum das sauber sein sollte:* der Treiber schreibt Gruppenrahmen von Addons
genau so ein und blendet sie im Kampf aus – liefe sein `OnAttributeChanged`
verunreinigt, ginge das nicht. **Ungemessen**, darum prüft `MS.CheckTaken` mit
`issecurevariable` nach dem Schließen und beim nächsten Öffnen; steht dort
WeintCodex, ist der Weg für diese Fassung aus (`ui.msgTakeBlocked`).
`/wcui prüfen` nennt, wie oft es ging.

**Offen bleiben und schließen (1.1.32.1).** `CloseAllWindows` des Spiels
verbirgt alles in `UISpecialFrames` – bei Esc, aber auch beim Öffnen von
Fenstern in der Mitte oder über den ganzen Schirm, beim Tod, bei
`PLAYER_CONTROL_LOST` und nach jedem Ladebildschirm (im Quelltext des Spiels
gelesen). Darum steht dort nur `WeintCodexMessengerEsc`, ein leerer
Stellvertreter, der mit dem Fenster auf- und zugeht (`MS.SyncEsc`). Geht er
zu, fragt `MS.EscDown` nach der Taste (Wächter der letzten 0,3 s, dann
`IsKeyDown`): Esc oder unbekannt = schließen, sonst kommt nur der
Stellvertreter ein Bild später zurück. Im Kampf liest WeintCodex keine Taste
mit; sagt der Client dort „nicht gedrückt“, schließt das zweite Esc binnen 2 s.

| Wer schließt | Folge |
|---|---|
| Spieler (`MS.CloseWindow`: ×, Esc, Symbol, Befehl) | kein Fehler; höchstens `MS.GLANCE` alte Nachrichten bleiben ungelesen, ohne Symbol zusätzlich im Chat |
| WeintCodex (`MS.HideWindow`: Kampf, Helfer aus) | wie bisher |
| etwas anderes (`MS.OnWinHidden`) | Dateiname ins Protokoll; `MS.CheckShown` öffnet wieder (`MS.Heal`) und meldet nur, was danach noch fehlt |

**Ein Gespräch wechselt nur über `MS.SetCurrent`** – es nimmt den Entwurf
(`c.draft`, nie gespeichert) mit. **Gelesen** ist nur, was `MS.Watching`
sieht: Fenster offen, dieses Gespräch, ganz unten, weder Verlauf noch
Markieren. `MS.Redraw` zeichnet neu, hält aber die Stelle
(`BeginDraw`/`Emit`/`EndDraw`); jede Zeile muss darum durch `Emit`.
**Battle.net:** `accountName` ist ein Platzhalter der Sitzung (`|Kq…|k`), die
Nummer in `bn:<Nummer>` ebenso. Beides beweist nach dem Neuladen nie dieselbe
Person – nur `tagHash`. Gespeicherte Gespräche bekommen darum den Schlüssel
`bnalt:<n>`; ohne Treffer heißt es „Battle.net-Freund“, und gesendet wird
nicht. **Ungemessen:** ob `IsKeyDown` während Esc auf Forever „gedrückt“ sagt.

**Ungemessen:** ob `msgDirect` erlaubt ist, ob Battle.net-Namen (`|K…|k`)
im Fenster richtig erscheinen; seit 6.19.1.0 auch, welcher Chatfilter auf
Forever da ist, ob das Spiel ohne gezeigte Zeile selbst noch einen Ton
spielt (dann zwei), ob ein Klick auf einen Namen im Chat wirklich über
die Eingabezeile läuft. Gemessen (Beta-Test 6.19.0.1): Fenster geht auf,
Markieren und Kopieren gehen.

## Instanzeingänge auf der Karte *(6.20.0.0, `ui/mapentrances.lua`, Seite im Komfort)*

Wunsch des Spielers: „wenn ich die Karte normal aufmache, schon auch sehen,
wo die Instanz ist, mit einem Instanzsymbol“ – zusätzlich zur Marke aus dem
Codex („Eingang auf der Karte“, `modules/questmap.lua`), die bleibt. Seite
„Karte“ im Komfort, `mapEntrances` ab Werk aus, `mapContinent` an.

- **Woher:** `J.ENTRANCES` (aus dem Abgleich mit ForeverGuide, 6.14.0.0,
  `community`) – 22 Eingänge an 20 Stellen. Kein Eintrag, kein Symbol.
  Gleiche Stelle → ein Symbol, im Tooltip alle Dungeons nach Stufe
  (`ME.Spots`; Schwarzfels: drei). Tooltip sagt „Wissensstand aus der
  Beta – unbestätigt“ (seit 6.21.0.0 ohne den Namen des Addons, siehe
  *Herkunft im Spiel ohne fremde Namen*); Klick schlägt den ersten im
  Codex auf.
- **Wie:** dieselbe Regel wie die Marke (6.6.0.1) – eigene Rahmen auf der
  Fläche (`QM.Canvas`), Kehrwert des Zooms, Ebene über der Karte; nie
  `AddDataProvider`, nie in Rahmen des Spiels geschrieben. Taktgeber
  (`ME.TICK` = 0,05 s) als Kind der Weltkarte; die Liste je Karte
  entsteht nur beim Wechsel (`ME.ForMap`, gemerkt, `ME.Forget` bei jeder
  Einstellung), im Takt wird nur gestellt.
- **Kontinent:** Zonen, deren Eltern (`parentMapID`) zum gezeigten
  Kontinent führen (`mapType` 2), über `C_Map.GetMapRectOnMap`; ohne
  Rechteck kein Symbol. Die Welt als Ganzes bleibt leer.
  Seit 1.1.4.0 (Wunsch: kleine Zonen ließen sich nicht anwählen, der Klick
  öffnete den Codex) lassen die Symbole dort jeden Klick zur Karte durch
  (`ME.Clickable`: `SetMouseClickEnabled(false)`, Tooltip bleibt, ohne
  Klick-Hinweise; ohne die Funktion `EnableMouse(false)`). In der Zone
  öffnet der Klick den Codex wie bisher.
- **Nicht doppelt:** liefert `C_EncounterJournal.GetDungeonEntrancesForMap`
  für die Karte etwas, zeigt das Spiel selbst Eingänge – unsere bleiben
  dort weg.
- **Bild:** eigene `disc`/`icon_gate` (media/ui), neutral (dunkel, hell),
  kein Akzent – die Weltkarte ist mit der Oberfläche ein Fenster in Gold.
- **Schlachtzüge (1.1.4.0, Wunsch: „dasselbe Symbol wie für die Dungeons,
  allerdings in grün“):** `entrances` je Schlachtzug in `data/raids.lua`
  (Herkunft dort im Kopf: Onyxias Hort aus drei Sammlungen übereinstimmend,
  Barrow Deeps und Hyjal Summit in Mount Hyjal (2482) nur aus Dungeon
  Journal 3.0.5, runde Werte). Eigene Stellen (Schlüssel `r:`, nie mit
  einem Dungeon zusammengefasst, `spot.raid`), dasselbe Bild über
  `ME.Tint` entsättigt und in `C.green` (Statusfarbe, nicht der Akzent) –
  bei jedem Stellen gesetzt, weil die Symbole je Karte neu vergeben
  werden. Tooltip „Schlachtzug · N Spieler“, keine Stufe (keine Quelle);
  Klick `RaidPages.Select` + Reiter „raids“, Rechtsklick wie beim Dungeon.
- **Ungemessen:** die Ebene über den Symbolen des Spiels, ob
  `GetMapRectOnMap` auf Forever Rechtecke nennt, ob das Spiel selbst
  Eingänge kennt (`/wcui prüfen` → „Karte“); ob Mount Hyjal (2482) auf
  der Kalimdorkarte ein Rechteck hat.

## Karte aufdecken *(6.20.0.0, `ui/mapreveal.lua`, Seite „Karte“)*

Wunsch des Spielers: „optional die Karte komplett aufgedeckt; wo ich noch
nicht war, etwas abgedunkelt“. `mapReveal` ab Werk aus, `mapRevealTint` an.

- **Daten:** der Client gibt nur die **erkundeten** Kartenteile heraus
  (`C_MapExplorationInfo.GetExploredMapTextures`), nicht die ganze Liste.
  Die steht in `data/mapreveal.lua`, **erzeugt** von
  `.github/scripts/import_mapreveal.py` aus der Tabelle „Reveal Data for
  Forever“ des Addons Leatrix Maps (1.60.15, vom Spieler hochgeladen) –
  nur Bildnummern, Größe, Lage je Teil, kein Code; dem Addon liegt keine
  Lizenzdatei bei, übernommen sind nur Tatsachen aus den Spieldaten (wie
  bei ForeverGuide). Schlüssel: `C_Map.GetMapArtID`. 44 Zonen, 569 Teile,
  erst bei Bedarf gebaut (`build()`). Neue Fassung: Skript mit der neuen
  `Leatrix_Maps_Reveal.lua` laufen lassen.
- **Gegenprobe** (`MR.Check`): die erkundeten Teile des Clients gegen die
  Tabelle. Fehlt eines dort oder trägt es andere Bilder → „passt nicht“,
  die Zone bleibt, wie sie ist (ein falsches Bild zeichnet das Spiel als
  grüne Fläche). Nichts erkundet → „ungeprüft“, aufgedeckt.
- **Zeichnen** (`MR.Draw`): nur die unerkundeten Teile, eigene Bilder in
  einem eigenen Rahmen auf der Fläche der Karte, auf der Ebene der
  erkundeten Teile des Spiels (das Kind der Fläche mit
  `pinTemplate == "MapExplorationPinTemplate"`, nur gelesen; sonst Fläche
  + 1, `/wcui prüfen` sagt „geschätzt“). Kacheln zu 256, Zeile für Zeile,
  die letzte zugeschnitten auf die nächste Zweierpotenz (`SetTexCoord`).
  Abgedunkelt: `MR.TINT` = 0,45. Neu nur bei Zonen-/Flächenwechsel und
  `MAP_EXPLORATION_UPDATED` (`dirty`).
- **Leatrix Maps geladen:** es deckt auf, WeintCodex nicht.
- **Ungemessen:** die Ebene auf Forever, ob die Lage auf der Fläche in
  deren Einheiten stimmt (die Fläche hat die Größe des Kartenbilds).

## Geistheiler und Übergänge *(6.21.0.0, `ui/mapmarks.lua`, Seite „Karte“)*

Beta-Test: „dort sind auch die Geistheiler (grüner Punkt) und die grünen
Pfeile eingezeichnet, um zu sehen, wie man zum nächsten Gebiet kommt. Das
wäre cool, wenn das auch mit reinkommt.“ `mapSpirit` und `mapCrossings`,
beide ab Werk aus.

- **Daten:** `data/mapmarks.lua`, **erzeugt** von
  `.github/scripts/import_mapmarks.py` aus der Symboltabelle von Leatrix
  Maps (`Leatrix_Maps_Icons.lua`, 1.60.15, dieselbe Fassung wie beim
  Aufdecken) – nur Lagen: 103 Geistheiler auf 46 Karten, 110 Übergänge auf
  45 Karten (Lage, Richtung des Pfeils in Bogenmaß gegen den Uhrzeigersinn,
  0 = oben, Zielkarte). Vier Pfeile innerhalb derselben Karte („dem Weg nach
  Westen folgen“) brauchen einen Satz und bleiben weg.
- **Name des Ziels vom Client** (`C_Map.GetMapInfo(ziel).name`): in der
  Sprache des Spielers, kein Text aus fremden Daten. Nennt der Client das
  Ziel nicht beim Namen, kein Pfeil (`MK.MapName`, gemerkt je Karte).
- **Wie die Eingänge:** eigene Rahmen auf `QM.Canvas`, Kehrwert des Zooms,
  nie `AddDataProvider`, nie `SetMapID` – ein Klick auf den Pfeil führt
  deshalb **nicht** hinüber. Ebene Fläche + 1490, unter den Eingängen
  (+ 1500). Nur auf der Karte einer Zone, nie auf dem Kontinent.
- **Bild:** Punkt aus `disc` (schwarzer Rand), Pfeil aus `arrow` mit
  schwarzem Schatten, beide in `GameColors.friendly` – Farbe freundlicher
  NPCs, eine Farbe der Spielwelt, kein Akzent. Tooltip: „Geistheiler“ bzw.
  „Nach <Gebiet>“, darunter „Wissensstand aus der Beta – unbestätigt“.
- **Ungemessen:** ob die Pfeilrichtung unseres Bildes zu den Richtungen
  passt (unser `arrow` zeigt nach oben wie das Vorbild), ob die Lagen auf
  Forever stimmen, die Ebene neben den Questmarken.
- **Gemessen 6.21.0.0 (Beta-Test):** Lagen und Richtungen stimmen in
  Eschental, aber „nicht gut zu sehen“ – 14/22 px in `friendly` gingen auf
  dem Grün und Braun der Karte unter. Seit 6.21.0.1: Punkt 20 px, Pfeil
  30 px, je drei Lagen (dunkler Hof/Schatten, heller Rand `textBright`, Kern
  `GameColors.mapMark`), Schatten und Rand drehen mit.
- **Azerothweit (Beta-Test 6.21.1.0, „alle Geistheiler, Pfeile etc.“):**
  dazu Flugmeister (Raute) und Reisen (Kreis: Schiff, Zeppelin, Tram,
  Portal) in der Farbe der Fraktion (`GameColors.alliance`/`horde`/
  `neutral`); ab Werk eigene Fraktion und neutrale (`mapMarksOther`).
  `mapMarksContinent` (an): auf dem Kontinent jede Zone darunter über
  `GetMapRectOnMap` (`ME.Under`/`ME.Rect`), Symbole auf 70 % (`MK.SMALL`).
  Seit 6.21.2.0 dort **nur Reisen** (Schiffe, Zeppeline, Trams, Portale) –
  Geistheiler, Pfeile und Flugmeister erst auf der Karte der Zone
  (Beta-Test: die große Karte war zu voll).

- **Ebene (6.22.0.2):** die Bilder der erkundeten Gebiete (Nadeln
  `MapExplorationPinTemplate`) liegen auf Forever höher als Fläche + 1500 –
  Geistheiler mitten in der Zone waren unsichtbar, nur der Tooltip kam.
  `ME.BaseLevel` nimmt die höchste dieser Nadeln (über
  `WorldMapFrame:EnumeratePinsByTemplate`) und die Schicht von „Ganze Karte“,
  + 20; Eingänge + 10 darüber; höchstens einmal je Sekunde gelesen.
  `/wcui prüfen` → „Karte“ zeigt die Ebenen.
- **Berufslehrer (1.1.21.0**, Wunsch: „wo die einzelnen Berufslehrer zu
  finden sind. Das muss ENDLICH in Codex enthalten sein“): eigener Schalter
  `mapProfTrainers`, **ab Werk an** und unabhängig von `mapTown` (der
  Stadt-Filter „Berufslehrer“ `mapTown_profession` ist damit ohne Wirkung
  und steht nicht mehr im Filter an der Karte – oben dort „Berufslehrer“).
  Daten: Einträge `profession` in `data/towns.lua` mit `p` (Beruf aus dem
  englischen Titel, sonst `pet`/`riding`/`portal`/`weapon`), `npc`, `n`
  (Name). Bild: das Buch der Stadt-Pins, bei einem einzelnen Lehrer unten
  rechts das Symbol des Berufs vom Client (`MK.ProfIcon`, Zauber aus
  `P.PROFS`; ohne Antwort nur das Buch). Tooltip: Beruf (`MK.ProfText`,
  Deutsch über `PRO.ProfName`), Name, „Berufslehrer · von Spielern
  gesammelt“; zusammengefasste Pins nennen jeden Lehrer (`profs` in
  `MK.ClusterTowns`). Fraktionsfilter wie die Städte. Nicht auf dem
  Kontinent und nicht auf der Minikarte. Ränge nennt nur die Berufsseite
  (`docs/systems/character.md`, *Lehrer aus den Stadt-Pins*).

### Gespräche im Codex-Stil (`ui/dialogue.lua`, 6.23.0.0)

**Als Szene (1.0.8.0, Wunsch: „mehr Rollenspiel“).** Verhalten angelehnt
an Immersion/DialogueUI, eigener Code und Entwurf:
- **Sprechende Büste** (`dlgModel`, an): `PlayerModel` mit `SetUnit("npc")`
  im Rahmen oben links; spricht (`DL.ANIM.talk`), fragt (`?`) oder ruft
  (`!`) nach dem Satzende (`DL.Mood`), solange der Text einläuft, sonst
  `DL.TALK_MAX` s; danach ruht sie. Ohne Gegenüber oder ohne geladenes
  Modell (0,4 s nachgesehen, `GetModelFileID`) das 2D-Bild im Ring.
- **Sprechabschnitte** (`dlgPages`, an): `DL.Paginate` nach Absätzen, je
  höchstens `DL.PAGE_CHARS`, zu lange Absätze am Satzende. Leertaste/Klick in
  den Text: weiter (`DL.Advance` – zeigt erst den Text ganz, handelt nie),
  Rücktaste/Rechtsklick: zurück; erst nach dem letzten Abschnitt handelt
  die Leertaste. Antworten und Belohnungen stehen unter dem letzten.
  Derselbe Abschnitt neu gezeichnet (Belohnung gewählt) läuft nicht neu ein
  (`DL.shownKey`); ein neues Ansprechen schon.
- **Erzählung** in spitzen Klammern gedämpft (`DL.Narrate`); das Einlaufen
  zählt nur sichtbare Zeichen (`DL.VisibleLen`).
- **Eigene Worte**: Gesprächsoptionen kursiv (Newsreader Italic).
- **Knöpfe**: „Auftrag annehmen“/„Nicht jetzt“, „Übergeben“, „Belohnung
  nehmen“, „Lebt wohl“/„Später“; der Auftrag als „Euer Auftrag“ am Ende.
- **Titel** des NPCs („<Gastwirtin>“) aus der zweiten Tooltipzeile
  (`DL.NpcRole`), nie eine Zeile mit Stufe.
- **Klang** (`dlgSound`, an): Klänge des Spiels über `SOUNDKIT`.
- **Bühne** (`dlgStage`, ab Werk **an** – Entscheidung des Besitzers: alles
  auf der Seite „Gespräche“ an; wer abschaltet, behält aus): zwei Balken ohne
  Elternteil, weich herein/hinaus, sofort weg im Kampf.
Einstellungsseite: Szene oben, Kamera-Feinheiten unter „Erweitert“
(höchstens 15 sichtbar).

**Ein Klick (1.1.12.0).** Der Knopf unten rechts (`DL.Click`) tut beim ersten Klick, was draufsteht – auch während der Text einläuft und schon auf dem ersten Abschnitt; ohne Handlung blättert er sofort. Nur Leertaste/Enter (`DL.Primary`) und Klick in den Text lesen erst (Text ganz, dann blättern), dann handeln. Vorher brauchte eine Annahme mit drei Abschnitten bis zu sechs Klicks.

- Nach dem Verhalten von DialogueUI (keine Lizenz angegeben → nur Verhalten,
  kein Code, keine Medien). Seite „Gespräche“ im Komfort, ab Werk aus.
- `DL.TakeOver` meldet `GossipFrame` (`GOSSIP_SHOW/CLOSED`) und `QuestFrame`
  (`QUEST_GREETING/DETAIL/PROGRESS/COMPLETE/FINISHED/ITEM_UPDATE`) die
  Ereignisse ab, die dort angemeldet waren; `DL.Release` meldet genau diese
  wieder an – beim Ausschalten (ohne Neuladen) und wenn der Aufbau scheitert
  (`DL.Fail`: Schalter aus, Meldung, Grund in `/wcui prüfen`).
- Zustände: Gespräch (abgeschlossene `?`, angebotene `!`, Optionen nach
  `orderIndex`), Questgruß, Annehmen (Text, Ziele, Belohnung, Gold, Erfahrung),
  Fortschritt (benötigte Gegenstände, „Weiter“ nur wenn abschließbar),
  Abschließen (bei Auswahl erst wählen). Höchstens 12 Zeilen, 10 Gegenstände;
  langer Text rollt (230 px).
- Tasten 1–9 / Leertaste / Esc über `SetPropagateKeyboardInput` (nicht im
  Kampf). Einlaufen über `FontString:SetAlphaGradient`; Leertaste zeigt alles.
- Gold (`GameColors.frameAccent`): ersetzt die Gesprächsfenster des Spiels,
  die gold sind – keine eigene Seite des Addons.
- Kamera (6.23.1.0, `dlgCam`, `dlgCamDist` 2–10 m, ab Werk 4): heran beim
  ersten Fenster (`CameraZoomIn`), zurück 0,3 s nach dem letzten – ein
  Zustandswechsel schließt kurz und darf nicht herauszoomen; zurück nur, wenn
  der Spieler nicht selbst weiter heraus ist. Schulter (`dlgShoulder`, an):
  `test_cameraOverShoulder` = 1,5 über `PF.SetCVar`/`PF.Release` (auch beim
  Einloggen, falls ein Absturz sie stehen ließ). Die Warnung zu
  Testeinstellungen (`EXPERIMENTAL_CVAR_WARNING` an `UIParent`) wird nur für
  diesen Aufruf abgemeldet und nach 0,5 s wieder angemeldet – andere Addons
  bekommen sie weiter; die Seite nennt die Testeinstellung.
- 6.23.1.1: `CustomGossipFrameManager` (neuer Client) öffnet das Gespräch –
  mit in `DL.EVENTS`; `OnShow` von `GossipFrame`/`QuestFrame` zählt, falls doch
  eins aufgeht. Platz ab Werk wie das Questfenster (oben links, `DL.HOME`),
  `dlgPos` gemerkt. Schulter −1,0 (NPC nach rechts, weg vom Fenster). Kamera
  vor dem Aufbau, `cameraZoomSpeed` 8 während des Gesprächs, 2 s nach dem
  Ende zurück.
- 6.23.2.0: Text wartet auf die Kamera (`DL.CamMoving`, höchstens 3 s),
  Tempo `dlgSpeed`; Messung der Kamerafahrt in `/wcui prüfen`. Oberfläche
  ausblenden (`dlgFade`): `UIParent`-Deckkraft weich auf 0 und zurück; Fenster
  und eigener Tooltip ohne Elternteil (Maßstab von `UIParent`); nie im Kampf,
  Kampfbeginn und `StaticPopup1–4` holen sie sofort zurück. Gestaltung für
  Rollenspieler: Bild des NPCs im Ring, Zierlinien, Antworten als Karten.
- 6.23.2.1: Ende des Einlaufens `SetAlphaGradient(DL.ALL, 0)` (nicht 0/0 –
  das versteckt alles). 3D-Modelle und Minikarte folgen der Deckkraft nicht:
  `K.TrackModel` + `DL.HideExtras`/`ShowExtras` (`MinimapCluster`, `Minimap`).
- 6.23.2.2: Warnung zur Testeinstellung kommt doch als Dialog – `DL.OnPopup`
  schließt sie, ohne die Oberfläche zurückzuholen. Etiketten je Status
  (`DL.LOOK`). Abstand ab Werk 6 m. Gemessen: Kamera 21,9 → 4,0 in 3 s.
- 6.23.3.0 gemerkter Blick: `SaveView(5)` per Knopf; im Gespräch `SaveView(4)`
  + `SetView(5)`, danach `SetView(4)` (Ansichten 4/5 des Spiels belegt). Ohne
  Schulter. Ein berechneter Winkel geht nicht – Lage des NPCs und Richtung
  der Kamera gibt der Client Addons nicht.
- 6.23.4.0 Blick auf den NPC (`dlgFocus`, Vorrang): Ziel-Kamera des Spiels
  über `test_cameraTargetFocusInteract*` + `CameraKeepCharacterCentered`/
  `CameraReduceUnexpectedMovement` = 0, alles über `DL.QuietSet`/`PF.Release`.
  Text startet nach 0,4 s. Newsreader für Name und Text (17 pt).
- Nicht gebaut: Vorlesen.

### Bestand aller Charaktere (`ui/inventory.lua`, 6.24.0.0)

- 6.26.0.0 Gold: `c.money` je Charakter (Stand letztes Einloggen),
  Sitzung `IV.session` (Einnahmen/Ausgaben seit dem Einloggen, nicht
  gespeichert). Tooltip an der Goldzelle der Chat-Infozeile
  (`IV.MoneyTooltip`). Charakter ohne Stand: „noch ohne Stand“, nie 0.

- `SavedData.inventory.chars["Realm|Name"]` = `{ name, realm, class, faction,
  bags, worn, bank, at, bankAt }`, je `[itemID] = Anzahl`; `names[itemID]`
  aus dem Link. Taschen bei `BAG_UPDATE_DELAYED`/Einloggen, Ausrüstung bei
  `PLAYER_EQUIPMENT_CHANGED`, Bank nur, solange sie offen ist.
- Tooltip (`IV.TooltipLines`): eigener Charakter zuerst, dann nach Anzahl;
  „Alle Charaktere“ ab zwei. Nur eigener Realm, außer `invAllRealms`.
- Seit 6.25.0.0 kein Komfort mehr: `IV.Active` = nur `invOn`, Tooltip
  getrennt (`invTooltip`). Gezeigt auf der Codex-Seite **Taschen**
  (`modules/bags.lua`, `WeintCodex.Bags`, Spalte Leveln): Charaktere in der
  Unternavigation (`BG.ALL` = alle), Suche mit × und Esc zum Leeren, Filter
  Taschen/Bank/Angelegt, Raster mit Spalten aus der Breite (`BG.Columns`),
  Detailbereich mit Bankstand und Schaltern. Das Fenster `ui/bagswin.lua`
  (6.24) ist weg – es lag hinter dem Codex. Nur Anzeige.
- `/wcui bestand [Suchwort]`. Bank, die nie offen war, ist **unbekannt**,
  nicht 0 – sie steht dann nicht im Tooltip und im Stand als „Bank unbekannt“.

### Kamera nach Gesprächen (6.26.1.0)

- `PF.Release`/`PF.SetCVar` vergleichen mit `PF.Same` (Zahlen als Zahlen) –
  der Client gibt „-1.000000“ zurück; bis 6.26.0.0 blieben Testeinstellungen
  der Kamera stehen, die Kamera folgte nicht mehr. `DL.RepairCamera` setzt sie
  einmal je Konto (und auf Knopfdruck) auf den Wert ab Werk.

### Kräuter und Erz im Wechsel (`ui/gathertrack.lua`, 6.22.0.0)

- Seit 6.25.0.0 ein Haken im Aufspürmenü des Spiels: `GT.HookMenu` über
  `Menu.ModifyMenu("MENU_MINIMAP_TRACKING")`, Trennlinie, Überschrift
  „WeintCodex“, Haken „Kräuter + Erz im Wechsel“. Ändert keine Einträge des
  Spiels. Ungemessen, ob Forever das Menü unter dieser Kennung baut –
  `/wcui prüfen` zählt „gezeigt n×“.

- Das Spiel lässt nur eine Suche zugleich laufen. Seite „Sammeln“ im
  Komfort (`gatherSwap`, ab Werk aus; `gatherEvery` in Zehntelsekunden,
  ab Werk 20, nie unter `GT.MIN` = 15 – globale Abklingzeit).
- Setzt über `C_Minimap.SetTracking` (Rückfall globale `SetTracking`),
  erkennt die Suchen an Zauber 2383/2580 oder deren Namen. Pause im Kampf,
  tot, beim Zaubern.
- **Gemessen 6.22.0.1** (Build 70245): Forever lässt es zu – 20 Wechsel,
  gesperrt 0. Die Wache bleibt für spätere Clients: `ADDON_ACTION_BLOCKED`/
  `FORBIDDEN` binnen 0,5 s oder dreimal ohne Wirkung → aus, mit Meldung;
  `/wcui prüfen` → „Sammeln“.
- **Eine andere Suche geht vor (1.1.49.0).** Läuft ein anderer
  Aufspürzauber (Wildtiere, Untote, Humanoide …), hat der Spieler ihn
  gewählt – beim Jäger wegen des Schadens aus dem Talent. `GT.OtherActive`
  erkennt ihn an der Art `"spell"`, ersatzweise an den Nummern `GT.OTHER`.
  Der Wechsel überschreibt ihn nicht (Ausnahme: der Spieler schaltet den
  Wechsel gerade ein, `GT.force`, einmal), und die Erinnerung „Suche aus“
  schweigt; in Instanzen (`GT.InInstance`) erinnert sie nie.
- Nicht möglich: eigene Symbole für Kraut/Erz – die Punkte der Minikarte
  zeichnet das Spiel, Lage und Art bekommen Addons nicht.
  Der Bestand deckt alle 50 Karten der Quelle ab, auch die neuen Gebiete
  von Forever.

### Sammel-Atlas (`ui/gatheratlas.lua`, 6.82.0.0)

Wunsch des Spielers, alle fünf Teile auf der Seite „Sammeln“ (unter dem
Wechsel der Suche; von Haus aus **aus**, geht ohne Oberfläche; `/wcui sammeln`).

- **Erkennen ohne Kampflog:** `UNIT_SPELLCAST_SENT` des Spielers mit einem
  Sammelzauber (`GA.SPELLS`: Kräutersammeln 2366, Bergbau 2575, Öffnen 3365,
  Angeln 7620/7731/7732/18248), dieselbe `castGUID` in
  `UNIT_SPELLCAST_SUCCEEDED`, dann `LOOT_OPENED` binnen 1,5 s (Angeln 30 s):
  `GetLootSourceInfo(1)` → `GameObject-…-<objectID>-…`. Ohne GUID zählt der
  Name aus dem Zauber (dann nie geteilt). Nie in Instanzen. Angeln nur aus
  einem Schwarm (Quelle ≠ Schwimmer 35591), Lage = die des Spielers. „Öffnen“
  mit nur Questbeute zählt nicht (Questobjekte). **Ungemessen auf Forever** –
  `/wcui prüfen`, Abschnitt „Sammel-Atlas“, zeigt die letzte Erkennung.
- **Speicher:** `WeintCodex_SavedData.gather` (kontoweit): `nodes[map][objectID]
  = { {x,y,n,last,s} }`, `names`, `kinds`, `routes[map] = { kind, stops = {{x,y}} }`.
  Näher als `GA.MERGE` (0,004) = dieselbe Stelle; je Karte höchstens
  `GA.MAP_CAP`. Kein Bestand ohne Herkunft: WeintCodex bringt **keine**
  Fundstellen mit.
- **Karten:** eigene, gepoolte Symbole (`media/ui/gather_*.tga`, weiß, erzeugt
  von `.github/scripts/make_gather_icons.py`, gefärbt mit `GameColors.gather*`),
  Weltkarte über `QM.Canvas` wie die Eingänge, neu gesetzt nur bei Änderung
  (Karte, Größe, Maßstab, `GA.version`); Minikarte über `QH.MinimapOffset`
  an **eigenen** Einträgen (nie an gespeicherten Tabellen – die Weltlage würde
  sonst mitgespeichert). Filter je Art getrennt für Welt- und Minikarte.
- **Farmroute:** `FarmRoute.Cluster` (Raster, ≤ 150 Halte) → `FarmRoute.Order`
  (nächster Nachbar + 2-opt, geschlossen, rein, im Test geprüft); von Hand
  „Route bearbeiten“ (Leiste unten links auf der Weltkarte oder Seite): Klick
  auf ein Symbol fügt an/entfernt. „Route folgen“ setzt `QA.SetCustom`; ≤ 10 m
  oder dort gesammelt → nächster Halt, im Kreis; setzt der Spieler den Pfeil
  anders, endet das Folgen.
- **Stilles Teilen** (`gatherShare`, an, wirkt nur mit Atlas): Kennung `WCGA`,
  nur `GUILD`, je neue Stelle `n,<Karte>,<Objekt>,<x·10000>,<y·10000>[,h|o|c|f]`,
  eine Nachricht je Sekunde, nie im Kampf. Empfang streng (`GA.Parse`: Muster,
  Bereiche, Länge ≤ 48; `GA.Allow`: 30 je Minute und Absender), gespeichert
  mit `s = true`, zählt nie als eigenes Sammeln; ohne bekannte Art unsichtbar.

### Bestenliste der Flugspiele (`ui/flightgames.lua`, 6.89.0.0)

Wunsch: „Bestenlisten – best erreichte Punkte und pro Flug innerhalb der
Gilde.“ Fünfte Ausnahme nach außen (CLAUDE.md). Schalter `flightGamesShare`
(an, wirkt nur mit den Flugspielen). Kennung `WCFG`, nur `GUILD`, eine
Nachricht je Sekunde über `FG.queue`, nie im Kampf, kein freier Text:
`s,<j|m|h>,<Punkte>,<von|0>,<nach|0>,<Sek.|0>` nach jedem Spiel eines Flugs
(`FG.Submit` aus `FG.Record`); `q` 40 s nach dem Einloggen und alle 30 min;
Antwort höchstens einmal je 10 min, 0–5 s verzögert, ≤ 20 Zeilen
`b,<g>,<Punkte>` / `r,<g>,<Punkte>,<von>,<nach>`. Der Name kommt nur aus dem
Absenderfeld (`FG.FullName`), der eigene wird ignoriert; `FG.Parse` prüft
Muster, Ziffern ≤ 8, Punkte ≤ 5 000 000, Knoten ≤ 99 999, Dauer ≤ 7200 s;
`FG.Allow` 30 je Minute und Absender. Gespeichert in
`WeintCodex_SavedData.flightGames.board` (`all[Spiel][Name-Realm]`,
`route["von>nach"][Spiel][Name]` = `{Punkte, Zeit}`, `nodes[id]` = Name aus
`C_TaxiMap.GetAllTaxiNodes`; je Spiel ≤ 200 Namen, ≤ 300 Strecken – der
älteste fliegt). Unbekannter Knoten: „Strecke <id>“. Ansicht „board“ im
Fenster (`FG.BL`: Pillen mit runden Enden für Spiel und „Alle Zeiten“/
„Dieser Flug“, zehn Zeilen, eigene Zeile im Akzent, Namen in Klassenfarbe
aus der Gildenliste), erreichbar aus Frage und Ergebnis; das Ergebnis nennt
„Platz X in der Gilde (alle Zeiten) · Platz Y auf dieser Strecke“, wenn es
mehr als einen Eintrag gibt. `/wcui prüfen`: „Flugspiele: Bestenliste“.

**Juwelen: Sondersteine (1.1.15.0).** Wunsch: „Boni für 4er oder 5 … alles,
was CandyCrush macht“ – gebaut sind die Regeln des Genres mit eigenen Namen und
eigenem Bild, keine Nachbildung. `J.spec[r][c]` neben `J.grid`: `h`/`v`
Blitzstein (aus 4), `b` Sprengstein (aus L/T), `p` Prisma (aus 5, Art
`J.PRISM` = 7, passt zu nichts). `J.Runs` liefert alle Reihen ≥ 3, `J.Plan(a1,
a2)` fasst Reihen gleicher Farbe mit gemeinsamem Feld zu Gruppen, legt je
Gruppe den Sonderstein (auf das getauschte Feld, sonst Kreuzung oder Mitte),
zündet mitgerissene Sondersteine über eine Schlange (`J.Fire`, jeder einmal)
und gibt `{ hit, n, spawns, fx, made }`. `J.PlanSwap` behandelt getauschte
Sondersteine (Kombinationen, `label`). `J.Apply` räumt, setzt, lässt fallen
(mit `spec`). Lichter: fester Vorrat `J.fx` (`J.FX_N` = 14) auf der oberen
Ebene, `J.FXTick`/`J.DecoTick` aus `J.Watch`, ohne Tabellen je Bild.
Schlussbonus `J.Leftover` aus `FG.Record`, Ergebnis „(Schlussbonus +N)“.
Bewusst nicht: Levels, Leben, Laden, Hindernisse.

**Flugspiele: Solitär, ruhiges Rennen, Aufwertung (1.1.16.0).** Wunsch: „die
anderen Spiele erweitern, Solitär dazu, alles hochwertiger; das Autorennen ist
anstrengend anzuschauen“. *Rennen:* Ursache des Flimmerns war der
Hell/Dunkel-Wechsel ganzer Streifen nach `dist / SEG` (bis ~20 Wechsel/s über
das ganze Brett). Regel seither: **keine Fläche wechselt im Takt ihre Farbe** –
Streifen haben feste Farben je Tiefe (Dunst zum Horizont), Bewegung zeigen
Objekte mit Tiefe (Mittelstreifen `A.dashes`, Leitpfosten `A.posts`), die sich
stetig nähern; Schutzzeit pulsiert weich (kein Blinken), Unfall = kurzer
sanfter Rotschleier (`A.flash`). Der Prüflauf ersetzt `SetColorTexture` der
Straßenflächen durch einen Zähler und verlangt 0. Neu: Schild, Münzserie,
Etappen. *Solitär* (`FG.S`): eine Karte = ein fester Knopf (52), Stapel als
Listen mit `kind` (`stock`/`waste`/`found`/`tab`), `S.Target` wählt den Platz,
`S.Move` zählt Punkte und dreht um, `S.Layout` setzt Ziele, gleitende Karten
in `S.moving` (fest, kein Müll). Felder eines Rahmens, die „leer“ werden,
setzen `false` statt `nil` – die Attrappe liest fehlende Felder als Funktion.
*Mahjong* `M.LAYOUTS` (Filz passt sich an, bis `M.MAX` = 50 Steine), *Paare*
`P.TABLES`, *Hühnerjagd* Federn/Rausch/Fadenkreuz, *Runenfolge* zwei Versuche.
Bausteine für alle Bretter: `FG.Inset`, `FG.StatusLine`, `FG.Gradient`.
Bilder aus `.github/scripts/make_flightgames_media.py`.

**Juwelen: Wächter und Tipp, Bestenliste mit Strecke/Dauer, Beliebt
(1.1.14.2).** Takt der Juwelen geschützt (`J.Tick` = `pcall(J.Step)`; Fehler →
`J.ShowStuck`, Hinweis mit „Neu starten“ über dem Brett); `J.Watch` als
`OnUpdate` der Ansicht: steht `J.anim.t` über ≥ 10 Bilder und > 1 s, gibt
`J.Unstick` frei (Treffer sofort über `J.Resolve`); nach `J.HINT_AFTER` s ohne
Zug leuchten zwei Steine aus `J.FindMove` (Feld `hint` je Zelle, pulsiert),
Text in `win.note`. Bestenliste: Einträge `{ Punkte, Zeit, Strecke, Sekunden }`
(`Put`, `FG.Enter(…, secs)`), zweite Zeile `FG.EntryLine`; Reiter „Beliebt“
(`FG.PaintPopular`, `FG.Popularity`, `board.plays[Spiel][Name]`, gezählt in
`FG.Submit` und bei `s` aus der Gilde – keine neue Zeile nach außen).
`FG.RouteName` fällt auf `TravelData.taxi` zurück.

**Auswahl neu gestaltet (1.1.14.1).** Wunsch mit Bild: „Mach auch das etwas
schöner – das sieht noch sehr amateurhaft aus“. Was störte: grüner Streifen
links an jeder Karte, Bestwerte als umbrechende Textzeile, gut 130 px Leere,
drei Knöpfe verstreut, „Überholen und auswe…“. Jetzt: Karten 196 px hoch mit
feinem Rand und Akzentschimmer oben, Bild auf einem Schein (`K.Glow`), kurze
Zeile zweizeilig, unten je Karte „BESTWERT“ und die Zahl in Gold
(`FG.PaintCards`, Tausenderpunkt `FG.Points`; nie gespielt = „noch nicht
gespielt“, nie 0); unter der Maus Rand und Schein im Akzent, das Bild hebt
sich (`FG.CardHot`); beim Öffnen erscheinen die Karten nacheinander von unten
(`Rise`, nur wenn die Auswahl nicht schon offen war). Fußzeile unter einer
Linie (`FG.FOOT_Y`): links leise „Nicht mehr fragen“ (nur Text), rechts
„Bestenliste der Gilde“ und „Nein danke“. Alle Knöpfe der Flugspiele mit
feinem Rand, unter der Maus im Akzent (`FG.EdgeHot`).

**Rennen: Straße aus Trapezen (1.1.16.2).** Rückmeldung mit Bild: „Die
Streifen sehen immer noch schrecklich aus.“ Ursache: die Straße waren 50
waagerechte Rechtecke à 5 px – jede Kante eine Treppe, in Kurven am
deutlichsten; das Gras war fern so stark mit Dunst gemischt, dass es wie
Wasser aussah. Jetzt: `A.SEGS` (24) Stücke zwischen `A.segY[j-1]` und
`A.segY[j]`, jedes Bankett/Straße/Randlinie ein Trapez über
`SetVertexOffset` (`A.Quad`: Ober- und Unterkante liegen auf der Kurve, die
Kurve ist quadratisch in `dy`, Abweichung < 0,1 px), 1 px Überlappung auf
derselben Schräge gegen Fugen, Farben je Stück als Verlauf (`Gradient`), alle
ohne Einrasten an ganze Bildpunkte (`A.Smooth`). Mittelstreifen ebenso als
Trapez zwischen ihren Tiefen. Gras eine Fläche `A.ground` mit Verlauf, Dunst nur
im Nebelband am Horizont. Ohne `SetVertexOffset` (`A.vtx` false) Rechtecke von
3 px (`A.SEGS_FLAT`). Je Bild 96 Flächen statt 250. Im Spiel noch nicht
gesehen – die Vorschau ist nachgerechnet, nicht aus dem Client.

**Autorennen und Auswahl 2 × 3 (1.1.11.0).** Wunsch: „ein neues Flugspiel –
ein Autorennen; bei der Spieleauswahl 2 Reihen à 3 Spiele, kompakter“.
Sechstes Spiel `race` (Code `a` in `WCFG`, sonst nichts Neues nach außen).
Nachgeschoben: „kann man das Rennen vielleicht 3D machen?“ – deshalb
**Pseudo-3D** wie die alten Spielhallen-Rennen, keine echten Modelle: unter
dem Horizont (`A.HORIZON`) waagerechte Streifen (`A.ROWH`); je Streifen
Tiefe `z = A.ZK / dy`, halbe Breite proportional zu `dy`
(`A.HalfWidth`), hell/dunkel nach `(z + Strecke) / A.SEG` – das macht die
Fahrt sichtbar; Farbe wird nur beim Wechsel gesetzt. Kurven (`A.curve`)
verschieben die fernen Streifen quadratisch zur Seite und ziehen den Wagen
nach außen (`A.PULL`); Hügel am Horizont wandern mit. Der eigene Wagen steht
unten in der Mitte, die Straße bewegt sich unter ihm (`A.p`, ±1 =
Straßenrand; daneben langsamer). Verkehr, Münzen (+50) und Ölflecken
(Schleudern `A.SKID`) haben Tiefe und Spur (`A.LANES`), gezeichnet mit
`SetScale(dy / A.DYMAX)`, nähere über fernere; getroffen wird in der Tiefe
des eigenen Wagens (`A.PZ`) bei gleicher Spur. Steuern waagerecht mit der
Maus (`A.STEER` Straßenbreiten je Sekunde), Tempo steigt von selbst
(`A.START` → `A.MAX`), +1 je Tiefeneinheit Strecke. Drei Leben, nach einem
Zusammenstoß `A.SAFE` s unverwundbar und halbes Tempo; ohne Leben „Neues
Rennen“ (`FG.Play("race")`, der Bestwert des Flugs bleibt). Nie alle drei
Spuren in der Ferne dicht (`A.FreeLane`). Wagen von hinten nur aus Flächen
(`A.Car`), Farben aus `GameColors`, Töne `hoch`/`tief`/`trill`/`fehler`.
Je Bild etwa 50 Streifen × 5 Flächen neu gesetzt – im Spiel noch nicht
gemessen, ob das auf schwachen Rechnern ruckelt.
Takt nur bei offenem Brett, alles aus Pools. Die Auswahl zeigt die Spiele
als Karten in `FG.CARD_COLS` (3) Spalten – Bild, Name, kurze Zeile
(`FG.SHORT`), die ganze Erklärung im Tooltip; die Bestenliste ihre Pillen
in zwei Reihen (`FG.BL.GAME_COLS`).

## Herkunft im Spiel ohne fremde Namen *(6.21.0.0)*

Beta-Test: „Ich möchte, dass nirgendwo als Quelle … steht, dass dies von
ForeverGuide übernommen wurde. Dann einfach lieber Wissensstand von der
Beta nehmen … Das soll überall so sein.“ Was ein Spieler sieht (Herkunft
einer Liste, Tooltips, Hinweise, Berichte, Neuigkeiten), nennt **kein**
fremdes Addon als Quelle – „Wissensstand aus der Beta“, „aus Classic“,
„Bilder des Spiels“. Die **Art** der Herkunft bleibt, wie sie ist
(`community` ist weiter „Unbestätigt“, nie `beta` – das hieße, jemand habe
den Client gelesen). Woher die Daten wirklich stammen, steht weiter in den
Skripten, den erzeugten Dateien (Kommentare) und hier in der Doku – für
die, die sie pflegen („Kein Bestand ohne Herkunft“).
`load_test.lua` sucht in jeder Zeichenkette außerhalb von Kommentaren nach
ForeverGuide, Questie, What's Training, Dungeon Journal und der Fassung
von Leatrix Maps; erlaubt ist nur `"ForeverGuide"` als bloßer Schlüssel
(ist das Addon geladen; alter gemerkter Wert, beim Zeigen übersetzt:
`AS.ViaName`). „Leatrix Maps geladen – es deckt selbst auf“ bleibt: eine
Auskunft, wer die Karte schon aufdeckt, keine Quelle. Der Schalter im
Auktionshaus heißt „Preise von anderen Auktionshaus-Addons, die wie
WeintCodex arbeiten, übernehmen“ (Schlüssel `ahListenFG` unverändert).

## Erläuterungen unter Schaltern *(6.21.0.0, `core/ui.lua`, `CreateToggle`)*

Beta-Test: „Einige Sachen sind zwar unter den Punkten erklärt, allerdings
werden diese mit 3 Punkten abgekürzt.“ Beschriftung und Erläuterung eines
Schalters hingen oben links **und** am Punkt `RIGHT` der Zeile. `RIGHT`
sitzt in der **Mitte** der Zeile – zusammen mit `TOPLEFT` legt das auch
die Höhe fest: eine Zeile, der Rest „…“. Jetzt nur oben links und eine
Breite (`opts.width − 58`, wie die Hinweise der Seiten); ohne Breite
`TOPRIGHT` (nie ein Punkt, der die Höhe mitbestimmt). Die Zeile wächst mit:
Höhe aus Beschriftung und Erläuterung, je das Größere aus gemessen
(`GetStringHeight`) und geschätzt (`EstimateLines`, Mono 9: 5,4 px je
Zeichen, Zeile 11; Sans 13: 7 px, Zeile 15). Eine Zeile Erläuterung:
46 px wie bisher.

Dazu nachgemessen (Skript mit der echten Schrift, IBM Plex, alle 900
Texte der Einstellungsseiten): keine Beschriftung, kein Wert einer
Auswahlliste, keine Farbe läuft über ihre Breite. Die Beschreibung der
Gruppenrahmen lief im Kopf der Seite in die dritte Zeile (und in die
Reiter) – gekürzt, ebenso die der Oberfläche; `load_test.lua` hält jede
Beschreibung auf zwei Zeilen (nach Wörtern umbrochen, 6 px je Zeichen –
Zeichen zählen allein ließ die alte Beschreibung durch).

## Raus da *(6.21.1.0, `ui/firealarm.lua`, Seite „Raus da“)*

Beta-Test: „GTFO – Sound, wenn man in Feuer oder Schaden steht.“ Kein
Kampflog für Addons, also keine Zauberliste wie bei GTFO: im Kampf alle
0,2 s die eigene Summe des vermeidbaren Schadens (`C_DamageMeter`,
`AvoidableDamageTaken`, „Current“); wächst sie, ein Ton (`fireSound`:
Schlachtzugswarnung, Bereitschaftscheck, Wecker), höchstens einer je
Sekunde (`FA.GAP`). Was vermeidbar ist, entscheidet das Spiel. Kommt die
Summe geheim, schweigt der Ton – mit Geheimem lässt sich nicht
vergleichen; `/wcui prüfen` → „Feuer“ zählt offen/geheim/keine Zeile.
**Ungemessen:** genau das – offen oder geheim im Kampf auf Forever.

Seit 6.25.0.0 (Wunsch: „prägnantere Töne, so wie GTFO“) fünf eigene
Alarme als Datei (`media/sounds/*.ogg`, gerechnet von
`.github/scripts/make_sounds.py` – keine Dateien aus GTFO), gespielt mit
`PlaySoundFile`; `FA.SOUNDS[k].file`, Standard `hoch`. Die Töne des
Spiels (`kit`/`id`) bleiben wählbar.

1.10.1.0 (Wunsch des Besitzers): drei Memes `meme_raus`, `meme_fahr`,
`meme_rose` (`media/sounds/meme_*.ogg`, geschnitten von
`.github/scripts/make_meme_sounds.py` – Zeiten und Begründung dort, die mp3
liegen nicht im Repo). **Fremde Aufnahmen**, anders als die gerechneten
Alarme. `len` je Ton: `FA.Gap()` wartet, bis ein langer Ton zu Ende ist.

6.25.1.0: vier weitere nach den *Arten* von GTFO (nicht seinen Dateien):
`raus` (Standard), `achtung`, `fehler`, `trill`. Außerhalb des Kampfes
(`fireOutside`, ab Werk an): Lagerfeuer und Lava setzen nicht in den Kampf,
der vermeidbare Schaden zählt dann nicht – `FA.OnHealth` hört auf
`UNIT_HEALTH` des Spielers und tönt, wenn das Leben zweimal binnen 3 s
sinkt (ein Sturz allein nicht). Geheimes Leben → stumm.
6.25.2.0: statt `UNIT_HEALTH` ein eigener Takt (`FA.outTicker`, 0,25 s),
gestartet beim Einloggen (vorher lief `Apply` nur beim Umschalten – im
Spiel gemessen stumm). Bericht zählt Blicke, verdeckt, Verluste.
6.25.3.0: gemessen – das Leben ist auch ohne Kampf verdeckt (228 von 228).
Daher `UNIT_COMBAT` (`FA.OnUnitCombat`): „WOUND“ offen oder verdeckte Art
zählt als Treffer, zwei binnen 3 s → Ton (`FA.Hit`).
6.27.0.0 (Beta-Test: Gift-Dot beim Leveln löste den Ton aus, auch ohne
Möglichkeit, ihn zu entfernen): Unterpunkte `fireInCombat`, `fireWhere`
(`all`/`group`/`instance`, `FA.Here`) und `fireNoDots` (an). Mit
`fireNoDots` zählt `FA.Hit` nicht, solange `FA.HasDebuff()` einen
schädlichen Effekt am Spieler meldet; `nil` (geheim, keine Schnittstelle)
zählt wie bisher.

**1.1.49.0 – im Kampf** (Spieler: „kommt meist immer noch kein Ton“). Die
Summe des vermeidbaren Schadens ist im Kampf geheim, der alte Weg schwieg
also fast immer (er bleibt, falls ein Client sie offen gibt). Neu:
(1) `FA.Register` meldet jeden Zauber aus `data/groundeffects.lua` mit
`C_UnitAuras.AddAuraSound(0, { unitToken, spellID, soundFileName|soundFileID,
outputChannel, throttleSeconds })` an – den Ton spielt das Spiel, auch wo
Addons Auren nicht lesen dürfen. Nur außerhalb des Kampfes und nicht im
Bosskampf (`C_RestrictedActions.IsAddOnRestrictionActive(1)`), sonst danach;
`State()` hält fest, was angemeldet ist (Ton, Abstand, „Wo“). SOUNDKIT-Töne
brauchen ihre Datei (`dat`, Tabelle `SoundKitEntry`). Der Bestand ist
**erzeugt** (`import_groundeffects.py`) nach Bauart: Fläche mit regelmäßigem
Schaden (Effekt 27) oder Schaden ohne Ende auf ein fremdes Ziel – so baut
Forever Pfützen. (2) `FA.Rhythm`: `UNIT_COMBAT` nennt im Kampf Art und Schule
offen; drei gleichmäßige Zaubertreffer einer Schule im Abstand 0,35–1,35 s →
Ton, Feuer beim Schwimmen (Lava) ab dem zweiten. **Ungemessen** im Spiel:
ob alle Anmeldungen angenommen werden – `/wcui prüfen` nennt „n von m“.
Ob „entfernbar“ – das fragt niemand: aus einem Dot geht
man nicht heraus. `/wcui prüfen` zählt „wegen Effekt still“.

## Questhilfe auf der Karte *(6.30.0.0, `ui/questhelper.lua`, Seite „Questhilfe“)*

Wunsch des Spielers: „so etwas wie Questie, inklusive Karte, mit Filter“.
Verhalten von Questie, **kein Code** (GPL-3.0). Von Haus aus **aus**, geht
ohne Oberfläche (`comfort`: `qhOn`, `qhAvail`, `qhLow`, `qhTurnin`,
`qhTargets`, `qhBar`).

**Questlinks (1.1.12.0, `qhLinkDone`).** Klick auf einen Questlink im Chat: unter dem Tooltip des Spiels steht erledigt / im Questlog (fertig) / noch nicht – nur aus dem Client, sonst keine Zeile (`QH.OnLinkTip`, nachgehakt an `SetHyperlink`). Unabhängig von der Karte.

**Bestand:** `data/questdb.lua`, **erzeugt** von
`.github/scripts/import_questdb.py` aus der Questdatenbank der Community für
Forever (`QuestieDB_Forever.toc`, Metadaten als Base64 + zlib + CBOR; braucht
`cbor2`). Nur Namen (deutsch, wo übersetzt), Stufen, Rassen-/Klassenmasken,
Geber/Abgabe, Ziele (NPC, Objekt, Gegenstand → wer ihn fallen lässt),
Voraussetzungen, Ausschlüsse, Lagen je uiMapID (Gebiete über
`areaIdToUiMapId.lua` der Datenbank). Lagen gedeckelt: 6 je Geber, 10 je
Ziel und Karte. 5010 Quests, ~1 MB Datei. Seit 6.30.5.0 je Eintrag **ein Text** (Tabulator/Komma), gelesen bei Bedarf – als Tabellen waren es 7,3 MB Speicher (80 000 Tabellen), jetzt 1,6 MB. Herkunft `community`: jeder Tooltip
sagt „Unbestätigt“, kein Spielertext nennt die Quelle.
Seit 1.1.36.0 bleibt die Völkermaske ungekürzt (Skyborne in den Bits 32/33,
`K.RaceBit`; vorher galten Quests nur für Skyborne als „für alle“), und
`np` nennt Quests einer späteren Phase (`QH.NotYet`) – sie werden nicht
angeboten. Die laufende Phase liest der Import aus Questie.

**Ruf (1.1.47.0).** Feld 24 je Quest: `Fraktion:ab:unter`, mehrere durch
`;`, ab Neutral = 0 gezählt. Herkunft im Import, in dieser Reihenfolge:
`requiredMinRep`/`requiredMaxRep`; sonst der Questtext, wenn er etwas
*verlangt* („You must also have a reputation …“ – „Raise your reputation …“
ist das Ziel, keine Bedingung); sonst `REP_GIVER` für Geber, die mit dem
Startruf feindselig sind. Das sind bisher nur die Baumrindenfurbolgs in
ihrem Bau: Startruf −3400 steht im Client, dass es nach Brerufas erster
Quest (+400) hineingeht, sagen Anleitungen (`community`) – im Spiel nicht
gemessen. `QH.RepOK` vergleicht mit `RR.Rep`; antwortet der Client nicht,
gilt die Quest nicht als annehmbar. `UPDATE_FACTION` rechnet nur neu, wenn
eine Schwelle überschritten ist (`QH.RepChanged`), höchstens alle zwei
Sekunden; dann wird auch vergessen, was Geber bisher nicht anboten. Verlangt
eine Quest Ruf, von dem der Bestand nichts weiß, hilft nur das Gespräch mit
dem Geber (`QH.LearnFromGossip`).

**Was der Client weiß, fragt die Hilfe ihn:** erledigt
(`C_QuestLog.IsQuestFlaggedCompleted` – fehlt sie, wird nichts angeboten),
Questlog und „fertig“ (`C_QuestLog.GetInfo`/`IsComplete`), Stufe, Rasse,
Klasse, Grau-Bereich (`UnitQuestTrivialLevelRange`, sonst 8).
**Zeichnen** wie Geistheiler: ein Halter auf `QM.Canvas`, Liste je Karte
nur nach Ereignissen neu (`QUEST_LOG_UPDATE` gebündelt, 0,2 s), nie im Takt.
Filterleiste unter dem Kartenfenster (`WeintCodexQuestFilter`, seit 6.30.2.0 – auf der Karte verdeckte sie den Spielerpfeil).
Nur Zonenkarten. **Minikarte** seit 6.30.7.0 (`qhMinimap`): dieselbe Liste
für `K.BestMap()`, Lagen einmal über `K.ToWorld` in Weltkoordinaten (im
Eintrag gemerkt), im Takt (`QH.MM_TICK`) nur `QH.MinimapOffset`: Meter →
Bildpunkte über den Halbmesser je Zoom (`QH.MM_RADIUS`, drinnen/draußen –
Werte aus Classic, nicht gemessen), mitgedreht bei `rotateMinimap`,
außerhalb (rund/eckig) weg. Symbole nur mit Maus-Bewegung (Tooltip),
Klicks gehen an die Minikarte. Lücken im Bestand (gezählt 6.30.7.0): 518
Quests ohne Geber-NPC/-Objekt (Start per Gegenstand o. Ä.), 277 Geber und
538 Abgaben ohne Lage; Ziele bis 25 Lagen je Karte.
**Ziele nur der gewählten Quest** (6.30.1.0, Beta-Test: „immer alles
angezeigt“): `QH.Focus()` – eigener Klick auf ein Symbol (`QH.SetFocus`,
der Questpfeil folgt über `QA.manual`), sonst die vom Spiel verfolgte Quest
(`C_SuperTrack`, Klick im Questlog), sonst die des Questpfeils; nur Quests
im Log. `qhAllTargets` zeigt alle.
**Bilder** (6.30.6.0, nach „die Symbole sehen scheiße aus“): „!“/„?“ sind
die des Spiels (`QH.ICONS`: Atlas nur, wenn `C_Texture.GetAtlasInfo` ihn
kennt, sonst `Interface\GossipFrame\…QuestIcon`), grau entsättigt. Ziele:
`media/questhelper/{slay,loot,object}_mono.tga` aus pfQuest (MIT,
`LICENSE-pfQuest.txt`) – die übrigen Questie-Bilder sind „all rights
reserved“ und bleiben draußen.

## Rechtsklick auf die Minikarte *(6.27.0.0, `ui/minimapclick.lua`, Seite „Karte“)*

`minimapRightMap` (an): ersetzt `OnMouseUp` an `Minimap` (seit 6.27.0.3, vorher
`HookScript` – das Spiel pingte dann zusätzlich), rechts → `ToggleWorldMap`
ohne Weitergabe, sonst der gemerkte Klick des Spiels (`MC.orig`). Nur außerhalb des Kampfes (Weltkarte ist geschützt,
`ADDON_ACTION_BLOCKED` fängt kein `pcall`). Komfort, geht ohne Oberfläche.

## Waffenbuffs des Schamanen *(6.27.0.4, `ui/reminders.lua`)*

Regel „Waffe“ beim Schamanen: Text aus `R.ImbueNames` (gelernte von
`R.SHAMAN_IMBUES` = 8017, 8024, 8033, 8232, Art `classic`); meldet
`GetWeaponEnchantInfo` nichts, zählt ein Name im Tooltip der Waffe
(`R.WeaponTipHas`). Gemessen 6.27.0.4: weder Verzauberung noch voller
Name im Tooltip – seit 6.27.0.5 Aura gleichen Namens, Kern des Namens
(`R.ImbueStem`: „Felsbeißer“) oder Zeile mit Restzeit. `/wcui prüfen` →
„Waffe“ zeigt, was der Client sagt.

Gespräche (`ui/dialogue.lua`): Belohnungen zeigen den Vergleich des Spiels
(`DL.Compare`, `GameTooltip_ShowCompareItem` an `ShoppingTooltip1/2`).

## Angeln mit einer Taste *(1.3.0.0, `ui/fishing.lua`, Seite „Sammeln“)*

Verhalten von SKTools „Easy Fishing“, eigener Code (keine Lizenz genannt).
Eine Taste des Spielers (`fishKey`, Feld zum Drücken) liegt als
Vorrang-Belegung an `WeintCodexFishingKeys`; `FI.Wanted()` entscheidet:
Beute offen (Angelbeute, kein Auto-Plündern) → `WeintCodexFishingLoot`;
Schwimmer (GUID-Objekt 35591) ist `softinteract` → `INTERACTTARGET`;
sonst `WeintCodexFishingCast` (`/cast [nocombat,noflying,nostealth,noswimming] <Name von 7620>`).
Ohne Angel (Hauptwaffe Klasse 2/Unterklasse 20) keine Belegung, im Kampf
keine Änderung (nach `PLAYER_REGEN_ENABLED` nachgeholt). Eine Sitzung = ein
Wurf: `FI.SESSION` (+ `FI.LOUD`/`FI.BG`/`FI.ICON` nach Schalter) über
`PF.SetCVar(…, "fishing")`, nie über einen Wert, den schon ein anderer
Besitzer hält (`PF.Record`); zurück mit `PF.ReleaseOwner("fishing")` am
Kanalende, beim Ausloggen und beim Einloggen. Prüfung: `load_test.lua`,
Abschnitt *Angeln mit einer Taste*.

Dazu das **Angel-Logbuch** (`modules/fishlog.lua`, Werkzeug „Angeln“ auf der
Berufsseite, `PT.DrawFishing`): `SavedData.fishLog.zones[Gebiet] = { casts,
catches, last, items = { [itemID] = Anzahl } }`. Ein Wurf ist ein eigener
Angel-Kanal, ein Fang ein Beutefenster mit `IsFishingLoot` (einmal je
Fenster, ohne Münzen). Ohne Fang keine Quote – „0 %“ wäre eine erfundene
Messung. Prüfung: Abschnitt *Angel-Logbuch*.

## Glitzern *(6.29.0.0, `ui/sparkles.lua`, Seite „Glitzern“)*

Verhalten von ForeverLootSparkles (GPL-3.0), kein Code daraus. Quest:
`SP.LOOT_CVARS`, neu gesetzt bei `CVAR_UPDATE` der Grafikstufe (1 s später).
Kraut/Erz: `SP.NODE_CVARS`, alle 0,12 s `SP.Look` – Einheit `softinteract`,
Art über `SetUnitCursorTexture` auf einer versteckten Textur (Pfad, Datei-ID
oder Atlas mit „herb/gather“, „mine“, „unable“), `SoftTargetNameplateInteract`
nur bei Kraut/Erz an, Funken an `GetNamePlateForUnit("softinteract")`. Im
Kampf aus. `NP.IsObjectPlate` hält die eigenen Plaketten von Objekten fern.
**Ungemessen** auf Forever: `SetUnitCursorTexture`, die Plakette des
Objekts, der Abstand der Funken zum Objekt.

## Profil teilen *(6.28.0.0, `ui/share.lua`)*

Export: `WCUI1:` + Base64(`SH.Serialize{ v = 1, name, profile, layout, addon }`).
`layout` ist der Text des Spiels für das Layout „WeintCodex“
(`ConvertLayoutInfoToString`), falls vorhanden. Import: `SH.Parse` (eigener
Leser, nie `loadstring` – Texte kommen von Fremden), `SH.Apply` ersetzt das
gewählte Profil in derselben Tabelle und schreibt das Layout nur als
„WeintCodex“. Rückfrage über `PR.Confirm`, Neuladen über `K.MarkReload`.

## Totems am Spielerrahmen *(6.27.0.6, `ui/totems.lua`)*

Mit der Oberfläche ist der Spielerrahmen des Spiels samt Totemleiste weg.
Ersatz: vier `SecureActionButtonTemplate` unter `WeintCodexUF_player`,
`type2 = "destroytotem"` + `totem-slot` (das Spiel entfernt, Lua ruft nie
`DestroyTotem`). Leer = Alpha 0, nie `Hide` (geschützt im Kampf). Nur
Schamane, `player_totems` in `unitframes`, gebaut beim Einloggen (nach dem
Kampf, falls nötig).

Plaketten: Debuffs ab 6.27.0.6 größer (`gameAuraScale` 140, bis 250;
`auraSize` 28, bis 56).

## Erinnerungen aus der Tasche *(6.27.0.0, `ui/reminders.lua`)*

`R.BagBuffs` hängt sich außerhalb des Kampfes an `R.Active` (gleiche
„Wo“-Regel). Keine Liste von Gegenständen: Verbrauchsgut (Klasse 0)
Unterklasse 5 zählt nur, wenn der Tooltip (`C_TooltipInfo.GetItemByID`)
„Wohlgenährt“/„Well Fed“ oder „Erfahrung“/„Experience“ nennt;
Unterklasse 2–4 (Elixier, Fläschchen, Rolle) über `GetItemSpell`.
Ergebnis je Gegenstand in `R._bagCache`; „weiß noch nicht“ wird nicht
gemerkt. Still beim Essen/Trinken, reitend, im Flug, tot und wenn der
Client die Auren geheim gibt. Seit 6.27.0.2 zählt zusätzlich jeder Buff, dessen Tooltip Erfahrung nennt (`R._auraTips`), und die Erinnerung nennt keine Sorte mehr. Seit 6.27.0.1 zählt „Satt“ (Name des Essensbuffs auf Forever, vom Spieler gemeldet) als ganzes Wort. **Ungemessen:** der Name des
Erfahrungsbuffs auf Forever – erkannt an „Erfahrung“/„Experience“ in
einem Aurennamen.

## Buffzeiten aus Zaubern *(`ui/bufftimes.lua`, Seite „Buffzeiten“ der Erinnerungen)*

Beta-Test (Paladin): „Siegel des Kreuzfahrers“ bietet der Abklingzeitmanager
nicht an. Weil der Client im Kampf keine Auren herausgibt, rechnet
WeintCodex eigene Buffs **aus dem Wirken**: `UNIT_SPELLCAST_SUCCEEDED`
(`player`) mit bekannter ID startet eine eigene Uhr (eigene Zahlen, nie
geheime, `SetCooldown`). `BT.CLASSES` je Klasse in Gruppen – eine Gruppe ist
ein Platz, ein neuer Zauber ersetzt den alten (Siegel, Aspekte, Rüstungen,
Schilde); `consumedBy` (Richturteil beendet das Siegel), `toggle`
(Gestalten), `variable` („läuft“ ohne Uhr, Zerhäckseln), ohne `duration`
„an“, `others` (auch auf andere wirkbar: zählt nur mit klarem Selbstziel),
`weapon` (Abgleich über `GetWeaponEnchantInfo`). IDs und Dauern `classic`,
**jede ID aus dem Lehrerbestand der Klasse** (`load_test.lua`) – Rang 1, den
kein Lehrer lehrt, und die Kriegerhaltungen fehlen deshalb.

- Geheime Zauber-ID: nie verglichen, letzter Stand bleibt, gezählt
  (`BT.stats`).
- Außerhalb des Kampfes (Kampfende, `UNIT_AURA`, Betreten der Welt)
  Abgleich mit `C_UnitAuras.GetPlayerAuraBySpellID`: Rest korrigiert,
  Fehlendes entfernt, schon Laufendes übernommen; nicht lesbar ≠ weg.
  Tod löscht alles.
- Im Kampf „fehlt“ (grau mit „!“) nur für gelernte Gruppen mit `remind`.
- Rahmen `bufftimes` (`K.Layout`, über den Reihen des Abklingzeitmanagers),
  verschiebbar im Gestaltungsmodus; Takt eine Sekunde ohne Neuanlage.
- `/wcui prüfen`, Abschnitt „Buffzeiten“: Zauber gesehen, verfolgt, ob die
  ID im Kampf geheim war (sonst „ungemessen“), Abgleiche.
- **Treffer sind kein Wirken (1.1.38.0, `procs`).** Manche Wirkung heißt wie
  ihr Zauber (20424 „Siegel des Befehls“, die Blitze des Blitzschlagschilds).
  Über den Namen erkannt, stellte sie die Uhr neu – im Bild 29 s am Symbol,
  18 s in der Buffleiste. Diese Nummern übergeht `BT.OnCast`.
- **Stapel am Siegel (1.1.38.0, `echoes`, `BT.DrawEcho`).** Das Talent
  Unsealed Wrath (1310735) sammelt Kopien des laufenden Siegels als eigene
  Aura („Echo“, 15 s, bis 3); ein Treffer mit einem anderen Siegel löst sie
  aus. Je Echo liegt ein Auren-Container des Spiels nur mit der Stapelzahl
  über dem Symbol (`countOnly`), ab `BT.ECHO_FULL` = 3 zeigt das Spiel Rand
  und Schein (`fullAt`, `SetApplicationBar` mit `minApplications`). Lua kennt
  die Zahl nie; es blendet nur das Feld des laufenden Siegels ein. Gebaut nie
  im Kampf. Dieselbe Marke nutzt der Abklingzeitmanager
  (`ui/owncooldowns.lua`, Buffs und Reihen mit einem Siegel). Nummern aus
  wowsims/forever (MIT); Siegel des Kreuzfahrers hat kein Echo. Im Spiel
  ungemessen.

## Eigene Farbe der Oberfläche *(6.21.1.0)*

`general.highlight` kennt `"custom"`: die Farbe aus `highlightColor`
(Farbfeld neben der Auswahl, Vorgabe das Lila), gesetzt mit
`WeintCodex.SetAccent` in `K.ResetHighlight`. Weiter **ein** Akzent;
sehr dunkle Farben machen Text in Akzentfarbe schwer lesbar (Hinweis am
Farbfeld). Gilt nach dem Neuladen wie die anderen beiden.

## Automark *(6.8.1.0, auf Klick seit 6.9.0.2, `ui/automark.lua`)*

Beta-Test: „Wenn eine Instanz betreten wird, soll der Tank und Heiler
einen Mark über den Kopf bekommen. Einstellbar, welches Mark.“

- **Rolle nur vom Spiel.** `UnitGroupRolesAssigned` – gesetzt von der
  Suche nach Gruppe oder der Rollenwahl. Ohne Rolle wird **nicht**
  markiert und nichts hergeleitet (weder Ausrüstung noch Talentbaum);
  die Seite sagt „keine Rolle vergeben“. Je Rolle der erste Spieler in
  fester Reihenfolge (`player`, `party1…4` bzw. `raid1…40`) – eine
  Markierung kann nur einer tragen.
- **Die Falle: dieselbe Markierung noch einmal nimmt sie ab**
  (`SetRaidTarget`), und der Forever-Client hält den Index geheim
  (`ui/kit.lua`, „Markierung geheim“). Deshalb: nur der Gruppenleiter
  markiert (`markOnlyLeader`, abschaltbar; im Schlachtzug sonst Leiter
  oder Assistent); je Instanz einmal je **Spieler und Markierung**
  (`state.done[role] = GUID#Index`) – neu nur, wenn die Rolle, die
  gewählte Markierung oder die Instanz wechselt. Eine andere Einstellung
  setzt nichts neu (der Test fand genau das: „Im Chat melden“
  umschalten nahm die Markierungen ab). Ist der Index offen lesbar und
  stimmt schon, bleibt es dabei.
- **Nur auf Klick (6.9.0.2, gemessen).** Beta-Test 6.9.0.1 beim Betreten
  eines Dungeons: `ADDON_ACTION_FORBIDDEN … UNKNOWN()` aus
  `pcall(SetRaidTarget)` – Markieren ist für Addons **geschützt**, wie
  das Neuladen. `pcall` fängt das nicht ab: das Spiel blockiert, `pcall`
  meldet Erfolg, die Seite zeigte „markiert“. Seit 12.0.0 gilt das auch
  in Retail (`SetRaidTarget` geschützt, `GetRaidTargetIndex` geheim) –
  kein Addon markiert dort mehr ohne Klick. Jetzt **fragt** Automark beim
  Betreten (Beta-Test: „Abfrage, ich bestätige, dann werden die Marks
  gesetzt“): ein Fenster an `K.LAYOUT.automark` unter den Erinnerungen
  mit Namen und Markierungen, „Markieren“ und „Nicht jetzt“. Über
  „Markieren“ liegt der geschützte Knopf `WeintCodexAutoMarkButton`
  (`SecureActionButtonTemplate`, `type1 = "macro"`): je Rolle eine Zeile
  `/tm [@einheit] n` (Einheiten, nie Namen). **Markieren** merkt
  `state.done`; **Nicht jetzt** (oder Rechtsklick, kein `type2`) lässt
  bis zum nächsten Betreten Ruhe. Ob das Spiel
  wirklich markiert hat, sagt es nicht (Index geheim) – nach dem Klick
  gilt es als markiert. Mit `/click WeintCodexAutoMarkButton` in einem
  Makro auch auf eine Taste. `load_test.lua` verbietet `SetRaidTarget`
  im ganzen Code (wie `ReloadUI`). **Gemessen (05.10.2026, Client 1.60.1):**
  `/tm` aus dem Makro markiert auf Forever (Automark und Markieren per
  Mouseover, Rückmeldung aus dem Spiel).
- **Nie im Kampf:** der Knopf ist geschützt – gezeigt, belegt und
  versteckt wird er nur außerhalb (`pending`, `PLAYER_REGEN_ENABLED`;
  ein Klick im Kampf wirkt, der Knopf geht danach).
- **Wo:** Seite „Automark“ im Komfort, kein eigenes Modul – ein weiterer
  Eintrag hätte der Seitenleiste der Einstellungen die Luft für einen
  nächsten genommen. Einstellungen unter `comfort` (`autoMark`,
  `markTank`, `markHealer`, `markDungeons`, `markRaids`,
  `markOnlyLeader`, `markChat`); wie jeder Komfort-Helfer von Haus aus
  **aus**. Standard: Tank Quadrat, Heiler Dreieck.
- **Status:** „(wartet auf Klick)“ hinter jedem Namen, der noch nicht
  markiert ist – nie „markiert“ ohne Klick.

## 6.10.0.0: Antworten auf die eigene Einschätzung

Selbsteinschätzung der Oberfläche (Gesamt 6,5 von 10) mit fünf Punkten,
alle umgesetzt:

1. **Fenster in Gold aus Bausteinen** (`ui/calmparts.lua`, `CP.New`).
   Handel, Bank und Post waren dreimal derselbe Ablauf. Jetzt beschreibt
   ein Fenster nur noch seine gemessenen Bilder: `files` (Bild → Art),
   `atlases` (Muster → Art), `money`, `moneyOf`, `tabs`, `after`,
   `report`. Arten: `slot` (weg, Rahmen flach), `field` (weg, Leiste mit
   Rand), `strip` (weg, Leiste ohne Rand), `bg` (weg, Innenfläche),
   `decor` (weg). Die Regeln gelten an einer Stelle: Symbol, Qualität und
   Überlagerung bleiben; ausgeblendet nur, solange das Bild ein gemessenes
   ist; nichts wird im Takt neu gesetzt; `InsetFrameTemplate` wird
   Innenfläche. Eine unbekannte Art lehnt `CP.New` ab. Das Auktionshaus
   (Navigation, Spaltenköpfe ohne Wiederzeigen) und die älteren Fenster
   (Händler, Beute, Makros, Gespräche) sind **noch nicht** umgestellt.
   Der Ladetest fand dabei einen Fehler: `spec.money or {}` legte im Takt
   je Aufruf eine Tabelle an.
2. **Einstellungen in zwei Stufen** (`ui/options.lua`). Was nach
   `B:Advanced()` steht (bis `B:EndAdvanced()` oder zum Seitenende), ist
   zugeklappt. Der Knopf nennt die Zahl („Erweitert: 12 Einstellungen
   einblenden“), ein Klick klappt auf **jeder** Seite auf
   (`general.showAdvanced`, `O.SetAdvanced` verwirft die gebauten Seiten
   und baut die aktuelle an derselben Stelle neu). **Seit 6.103.0.0 nie
   mehr zugeklappt** (Rückmeldung: der Knopf wurde übersehen): Überschrift
   „Feineinstellungen“ unten auf der Seite, immer sichtbar; `showAdvanced`
   schaltet nichts. Komfort erscheint seither als vier Themen in der
   Seitenleiste (`QoL.THEMES`, `O.Views`/`O.Mod`/`O.Locate`, gespeichert
   weiter unter `comfort`). Markiert: Plaketten
   (alle sechs Seiten), Einheitenrahmen (Schrift, Zauberbalken),
   Schadensanzeige (Melden). Die Werte gelten auch zugeklappt.
   **Suche** oben rechts: `O.SearchIndex` liest jede Seite einmal mit
   einem Mitschreiber (`Recorder`: dieselben Methoden wie der
   Seitenbauer, baut nichts; unbekannte Methoden, also Großbuchstabe vorn,
   tun nichts, Felder bleiben `nil`). `O.Search` vergleicht klein, auch
   Umlaute (`O.Fold`), als Text statt als Lua-Muster („in %“). Ein Klick
   öffnet die Seite und klappt „Erweitert“ auf, wenn der Treffer dort
   steht. Eine Seite links ersetzt die Treffer.
3. **Prüfliste im Spiel** vor jedem Release:
   `docs/development/release-checklist.md`, etwa zehn Minuten.
4. **Plaketten: Bewegung „Ruhig“ als Standard** (`motion`: `calm` |
   `lively` | `custom`). Die Stufe schaltet die vier lauten Bewegungen
   (`NP.MOTION_KEYS`: Atmen, Glanz, Trefferblitz, bewegte Marken) beim
   Einlesen (`Resolve`), ohne die eigenen Schalter zu überschreiben. Wer
   auf „Eigene“ zurückwechselt, findet seine Wahl wieder. Schadensspur,
   weiche Balken und Kante bleiben eigene Schalter: Sie sind leise und
   sagen etwas.
5. **Breiten gerechnet** in der Schadensanzeige. Die Kopfzeile teilt sich
   nach `DM.HeaderWidths` (Zeitraum gibt bis 44 nach, Titel mindestens 50).
   Das geht erst ab **220 px** auf (`DM.MIN_WIDTH`), ältere schmalere
   Einstellungen werden gehoben. Der Name einer Zeile bekommt, was die
   gemessene Zahl rechts übrig lässt (`Win:FitName`); ist die Breite
   geheim, bleibt es bei 55 %. Andere Module sind darauf **nicht**
   durchgesehen.

## 6.10.1.0: die offenen Punkte der zweiten Einschätzung

Zweite Einschätzung: 7 von 10. Umgesetzt:

1. **„Erweitert“ überall, wo es Feinheiten gibt.** Neu sortiert:
   Gruppenrahmen, Aktionsleisten, Questpfeil (mit `B:EndAdvanced()` vor
   der Gebrauchsanleitung), Minikarte, Chat und jede Einheitenseite
   (`UnitPage`: Porträt rechts, Höhe der Kraftleiste, beim Ziel die
   Feinheiten der Auren). **Bewusst ohne:** Erinnerungen, Komfort, Taschen,
   Questliste – jede Einstellung dort schaltet eine Funktion. Regel im
   Ladetest: Zugeklappt zeigt keine Seite mehr als 15 Einstellungen; wer
   eine Seite füllt, sortiert Feinheiten hinter `B:Advanced()`.
   Korrektur: Der Knopf erscheint nur dort, wo eine Seite einen Bereich
   hat – ein Schalter ohne Wirkung war er nie.
2. **Übernahme der Plaketten-Bewegung** (`NP.MigrateMotion`, beim
   Einschalten, einmal je Konto über `ui.migrated.npMotion`). Gespeichert
   ist nur, was vom Standard abweicht – bis 6.9 also nur ein `false`.
   Eine Mischung (manche aus, nicht alle) ohne gespeicherte Stufe wird
   `custom`; alle aus ist ohnehin „Ruhig“; nichts gespeichert folgt dem
   neuen Standard. Einmal, damit niemand zurückgestellt wird, der in
   6.10 selbst von „Eigene“ auf „Ruhig“ gegangen ist.
3. **Kontakte** aus Bausteinen (siehe unten).

Unverändert offen: Händler, Beute, Makros, Gespräche und das
Auktionshaus sind nicht auf Bausteine umgestellt – umgestellt wird ein
Fenster, wenn es ohnehin angefasst wird. Die Schadensanzeige bekommt
vorerst nichts Neues, bis im Spiel geprüft ist, was sie heute kann.


## 6.10.2.0: Messen im Spiel – Bericht zum Kopieren und Selbstprüfung

Zweite Einschätzung: „im Spiel abgesichert“ 4 von 10. Jede Messung kam
als Bildschirmfoto vom Chat, nach 24 Bildern abgeschnitten.

**Bericht zum Kopieren** (`ui/report.lua`): `K.ShowReport(titel, zeilen)`
öffnet ein eigenes Fenster an `UIParent` (`WeintCodexReport`, verschiebbar,
Esc schließt) mit einem Textfeld ohne Grenze – alles markiert, Strg+C.
Nur lesen: Getipptes wird durch den Bericht ersetzt. `K.PlainText` nimmt
Farbcodes und Symbole heraus.

**`/wcui fenster`** (`K.InspectWindow`, `ui/kit.lua`) schreibt in dieses
Fenster und nennt je Bild **jeden Fundort** mit Anzahl – als Name des
Bildes selbst, also mit seinem Schlüssel am Rahmen (`.BG`,
`.NormalTexture`, `.selectedTex`). Adressen namenloser Rahmen werden `*`
(`K.PatternName`): die Zeilen einer Liste, die das Spiel wiederverwendet,
stehen als eine Zeile da. Keine Grenze bei 24 Bildern. Unsichtbare Bilder
(Deckkraft 0, auch die von WeintCodex ausgeblendeten) werden gezählt,
nicht gelistet. Kennt der Baustein des Fensters (`CP.hosts[name].Kind`)
ein Bild, das noch sichtbar ist, steht seine Art daneben – entweder ein
Symbol (gewollt) oder ein Fehler.

Anlass: beim Lehrer klang „404984 · 10× · in ClassTrainerFrame“ nach zehn
Bildern am Fenster. Es waren Pergament, Grund jeder Zeile und die
Markierung der gewählten Zeile, verteilt über das Fenster.

**`/wcui prüfen`** (auch `/wcui check`, `ui/selfcheck.lua`, Knopf unter
Einstellungen → Tooltip & Fenster): fragt den Client, was nur er beantworten
kann, und ändert nichts. Kopf: Fassung, Client (`GetBuildInfo`), Klasse,
Stufe, Gruppe, Kampf, Oberfläche. Dann je Prüfung Zeilen mit Stand:

| Stand | Bedeutung |
|---|---|
| `[ok]` | der Client antwortet, wie WeintCodex es erwartet |
| `[!]` | Befund: der Client antwortet anders |
| `[?]` | gerade nicht zu beantworten – die Zeile sagt, was zu tun ist |

| Prüfung | Was |
|---|---|
| Speichern | `WeintCodex.SaveHealth()` |
| Fehler | `K.errors` – jede Meldung von `K.Report` seit dem Laden |
| Geheime Werte | gibt es `issecretvalue`? |
| Bedrohung | `UnitDetailedThreatSituation("player", "target")`: jedes der fünf Felder offen, geheim oder leer; ohne angreifbares Ziel `[?]` |
| Messarten | jede Messart aus `DM.MODES` in `Enum.DamageMeterType` – fehlende als `[!]`, **neue** des Clients als `[?]` |
| Chat | Senden vorhanden, `C_ChatInfo.InChatMessagingLockdown`; ob eine Meldung ankommt, zeigt nur ein Versuch – es wird **nichts** gesendet |
| Mikromenü | `MicroMenuContainer`/`MicroMenu`: `IsProtected` |
| Fenster in Gold | je Name in `W.WINDOWS`: gestaltet, vorhanden (noch nicht geöffnet), nicht im Client (manche lädt das Spiel erst beim Öffnen) |
| Speicherbedarf | `K.AddonKB` |

Jede Prüfung läuft für sich (`pcall`); eine, die scheitert, steht als
`[!]` im Bericht. Eine neue Prüfung: `Check(name, function(add) … end)` in
`ui/selfcheck.lua`, `add(stand, text)` beliebig oft, `add("", text)` für
eingerückte Folgezeilen.


### 6.10.2.1: genauer nach dem ersten Lauf

Der erste Lauf (04.10.2026, Client 1.60.1, Build 70205, `/wcui prüfen`) meldete 14 Fenster als „nicht im
Client“ – fast alles Lärm:

* **Alternativen** (`SC.ALTERNATIVES`): von `PlayerSpellsFrame`/
  `SpellBookFrame`, den drei Talentfenstern, `PVPFrame`/`HonorFrame` und
  `LFGParentFrame`/`PVEFrame` hat ein Client immer nur eines. Ist eines
  da, zählt die Gruppe als vorhanden.
* **Pakete des Spiels** (`SC.ADDON_OF`, `SC.AddonState` über
  `C_AddOns.GetAddOnInfo`/`IsAddOnLoaded`): ein Fenster, dessen Paket es
  gibt, aber noch nicht geladen ist, „lädt beim ersten Öffnen“ – kein
  Befund. Ist das Paket **geladen** und das Fenster fehlt trotzdem, ist
  das ein `[!]`: es heißt im Client anders. Nur was weder da ist noch ein
  bekanntes Paket hat, bleibt `[?]`. Ein falscher Paketname in der
  Tabelle fällt dort auf, nicht als gefundenes Fenster.
* **Bedrohung in der Gruppe** (`SC.GroupMate`, `SC.ThreatOf`): neben
  deiner eigenen die eines Mitspielers (der erste aus `party1–4` bzw.
  `raid1–40`, der nicht du bist) am selben Ziel – der Client kann die
  Werte anderer anders behandeln als deine. Allein steht ein `[?]` mit
  dem Hinweis auf die Gruppe.

### Messprotokoll

Was der Client geantwortet hat – mit Datum und Build, damit eine spätere
Fassung des Clients eine Antwort nicht stillschweigend überholt.

| Frage | Antwort | Gemessen |
|---|---|---|
| Eigene Bedrohung im Kampf geheim? | nein, alle fünf Werte offen | 04.10.2026, 1.60.1 (70205), Krieger 21, allein |
| Bedrohung anderer Spieler geheim? | nein, alle fünf Werte offen (`party1`: `scaledPercent` 78,18 bei `rawPercent` 86 – genau 86 / 1,10, die Nahkampfgrenze von Classic) | 04.10.2026, 1.60.1 (70205), Gruppe zu zweit, im Kampf |
| Messarten in `Enum.DamageMeterType` | alle elf aus `DM.MODES` | 04.10.2026, 1.60.1 (70205) |
| Chat für Addons gesperrt (`InChatMessagingLockdown`)? | nein | 04.10.2026, 1.60.1 (70205), offene Welt, im Kampf |
| Meldung in den Chat kommt an? | ja, Kanal Gruppe | 04.10.2026, 1.60.1 (70205), Gruppe zu zweit, nach dem Kampf |
| Mikromenü geschützt? | nein (`MicroMenuContainer`, `MicroMenu`) | 04.10.2026, 1.60.1 (70205) |
| Einstellungen werden gespeichert? | ja | 04.10.2026, 1.60.1 (70205) |
| `issecretvalue` vorhanden? | ja | 04.10.2026, 1.60.1 (70205) |
| TOC des Clients | 16001 (steht in `## Interface`) | 04.10.2026 |
| Talentfenster | kein `PlayerTalentFrame`/`TalentFrame`/`ClassTalentFrame` und kein `Blizzard_TalentUI` – die Talente stehen im `PlayerSpellsFrame` (`ui/talents.lua`) | 04.10.2026, 1.60.1 (70205) |
| PvP-Fenster | kein eigenes `PVPFrame`/`HonorFrame` – PvP ist ein Reiter des Charakterfensters (`ui/pvp.lua`) | 04.10.2026, 1.60.1 (70205) |

## Bosskämpfe *(1.10.0.0, `ui/bossmod.lua`)*

**Erkennung (1.0.8.0):** Boss = NPC-Nummer in `WeintCodex.BossNpcs`
(`data/boss_npcs.lua` über Beute, ergänzt von `data/boss_npcs_ofa.lua`) oder
in `WeintCodex.BossNpcParts` (weitere Gegner desselben Kampfes – zählt für
den Boss des Kompendiums), sonst der englische/deutsche Name. Gesucht bei
Kampfbeginn in Ziel, Fokus, Plaketten und den Zielen der Gruppe, 0,5 s und
2 s danach noch einmal (`BM.ScanSoon`), dann bei Zielwechsel, Bedrohung und
neuen Plaketten. Zauber, Lernen und Leben/Energie nehmen jede Einheit des
Kampfes (`BM.IsFightUnit`: Bossrahmen, gleicher GUID, Nummer desselben
Bosses), eine Plakette, die zugleich Ziel oder Bossrahmen ist, nur einmal.

**Wirkung einer Fähigkeit (1.0.6.11):** `BM.EFFECTS` ordnet Stichworte aus der
Beschreibung des Zaubers (`C_Spell.GetSpellDescription`, vom Client) einer
Wirkung zu – Furcht, Rückstoß, Übernahme, Schlaf, Verwandlung, Betäubung,
Stille (`warn`: groß in der Mitte), dazu Festgehalten, Entwaffnen, Raserei,
Heilung, Verlangsamung (nur als Zusatz am Namen). Reihenfolge = Vorrang, die
erste passende gilt. Ohne Beschreibung oder Treffer steht nichts da; gemerkt
wird erst, wenn die Beschreibung geladen ist. Zum Pull nennt
`BM.EffectAnnounce` die Wirkungen der Fähigkeiten aus `J.Abilities` (welcher
Boss sie hat: `community`). Keine Taktik, keine eigenen Angaben. Schalter
`bossEffects`.

Wunsch „sowas wie BigWigs“. Verhalten nach BigWigs, **kein Code** (All
Rights Reserved). BigWigs bringt für Forever kein Bossmodul mit
(`currentExpansion.zones = {}` für Forever im Lader) – auf modernen Clients
lebt es von den Ereignissen des Spiels; genau die nutzt WeintCodex.

- **Pull/Pause:** `/pull N` → `C_PartyInfo.DoCountdown` (das Spiel zeigt
  ihn allen; ohne Gruppe oder bei Fehlschlag nur die eigene Leiste),
  `/pull 0` bricht ab. `/break N` (Minuten) nur lokal. Die Befehle nur,
  wenn `hash_SlashCmdList` sie nicht schon kennt; immer `/wcpull`,
  `/wcbreak`. Leiste auch bei `START_PLAYER_COUNTDOWN` anderer.
- **Zuhören:** `CHAT_MSG_ADDON` mit `BigWigs` (`P^Pull^N`, `P^Break^N`)
  und `D5` (`PT\tN`, `BT\tN`). **Nie senden.** Schalter `bossListen`.
- **Kampf:** `ENCOUNTER_START`/`END`, hochzählende Leiste, Ergebnis im
  Chat, Bestzeit je `Encounter:Schwierigkeit` in `SavedData.bossTimes`
  (Sekunden). Kill/Wipe-Zählung bleibt bei `modules/encounter_tracking.lua`.
- **Zeitleiste:** `ENCOUNTER_TIMELINE_EVENT_ADDED(info)` → Leiste nur mit
  offenem `info.id` und `info.duration`; Name und Symbol roh an Text und
  Bild. Geheim → keine Leiste, `BM.stats.secret`. `…_REMOVED(id)` entfernt.
- **Warnungen:** `ENCOUNTER_WARNING(info)` → `info.text` oder
  `info.spellName` groß in der Mitte, ab Werk aus (das Spiel zeigt eigene).
- **Nicht gemessen:** ob Forever Zeitleiste und Warnungen schickt und
  welche Felder `info` trägt (aus dem Verhalten von BigWigs abgeleitet).
  `/wcui prüfen` → „Bosskämpfe“ zählt, was ankam.
- Leisten: höchstens `bossMax` (3–`BM.MAX_ROWS` = 10) am Hauptanker,
  feste Zeilen, Takt 0,1 s auf eigenem Rahmen (`BM.clock`) nur bei
  laufenden Timern, Sortierung in eine feste Liste, Werte einmal je Takt
  gelesen (`TickRow`, keine Tabelle/Funktion je Bild). Plätze `bossbars`,
  `bossemph`, `bosswarn`.
- **Leisten einstellen wie BigWigs/DBM (1.10.4.0):** Knopf „Leisten
  einstellen“ → `BM.Setup(true)`: schließt das Einstellungsfenster (kommt
  bei „Fertig“ zurück), Testleisten laufen in Schleife (`BM.DEMO`,
  `BM.DemoBars`), über allen drei Plätzen eine ziehbare Fläche
  (`K.DragToMove`, gleiche Speicherstelle wie der Gestaltungsmodus,
  Umschalt+Rechtsklick = Standardplatz), daneben das Fenster
  `WeintCodexBossSetup`: Breite, Höhe, Schrift, Anzahl, Schrift der
  Warnung, Richtung (`bossGrow`), Symbol links/rechts/ohne (`bossIcon`),
  leert/füllt sich (`bossFill`), „gleich dran“ (`bossEmph`,
  `bossEmphSecs`), „Alles zurücksetzen“ (`BM.LOOK_KEYS` + Plätze). Jede
  Änderung sofort über `BM.ApplyLook()`. Nie im Kampf; Kampfbeginn
  beendet es. Werte aus dem Spielstand werden auf ihre Grenzen gezogen
  (`BM.Look`).
- **Nach BigWigs (1.0.8.0, Verhalten, kein Code – „All Rights Reserved“):**
  Eintraege der Zeitleiste mit Quelle 1 („Script“, von einem Addon selbst
  gesetzt) werden nicht gezeigt – sonst doppelt neben BigWigs/DBM; Quelle 2
  (Probe des Bearbeitungsmodus) heisst „Probe des Spiels“. `maxQueueDuration`
  ist der Spielraum, um den der Boss verzoegern darf: so lange (hoechstens
  `BM.QUEUE_MAX`) steht die Leiste auf „jetzt“ (`t.queue`), bis die
  Zeitleiste sie beendet. Schalter `bossGameWarnOff` (ab Werk aus, nur mit
  `bossWarnings`): `encounterWarningsEnabled` = 0 ueber `PF.SetCVar`, beim
  Abschalten zurueck (`BM.ApplyGameWarnings`). BigWigs selbst enthaelt keine
  Bossmodule fuer Forever (nur Midnight); Bossdaten kamen daher keine.
- **Was DBM liest, auch ohne Zeitleiste (1.10.6.0):** Zeitleiste mit
  Restzeit (zweiter Wert von `…_ADDED`), Zustand über
  `C_EncounterTimeline.GetEventState` (0 läuft, 1 pausiert → `t.hold`,
  2/3 → weg), `BM.CatchUp` bei `ENCOUNTER_START`. Dauer ist bei DBM offen
  (es rechnet damit), Name/Symbol/Farbe geheim. Wo keine Zeitleiste kommt
  (MoP Classic zum Testen, alte Dungeons): Zauber von `boss1`–`5` aus
  `UnitCastingInfo`/`UnitChannelInfo` (`BM.CastStart`, ohne Bossrahmen
  das Ziel, wenn feindliche Elite in einer Instanz), Emotes
  (`RAID_BOSS_EMOTE`/`WHISPER`, `BM.Emote`), Kampf über Bossrahmen
  (`BM.Engage` bei `INSTANCE_ENCOUNTER_ENGAGE_UNIT` und Kampfbeginn,
  `BM.EngageEnd` beim Verlassen: Sieg nur mit `BOSS_KILL` oder totem
  Boss, Wipe mit lebendem, sonst unbekannt – „Kampf vorbei“, keine
  Bestzeit). Die Tondateien von DBM sind nicht übernommen (Lizenz); die
  Töne des Spiels aus seiner Auswahl laufen über ihre Dateinummer
  (`FA.SOUNDS[*].fid`).
- **Flüssig (1.10.7.0):** Takt jedes Bild (`BM.clock` → `BM.Animate(dt)`,
  `BM.Tick(doText)`), Zahlen alle 0,1 s. Eine Leiste behält ihre Zeile am
  selben Anker (`t._row`, `Assign` in `BM.Refresh`) und gleitet an ihren
  Platz (`_slot`, `_cy`), neue blenden ein (`_fade`). Wechsel des Ankers
  („gleich dran“) = neue Zeile dort.
- **Zeitleiste von oben nach unten (1.10.7.0, Wunsch):** `bossTrack`
  (aus ab Werk), `bossTrackSecs` 15/30/60, `bossTrackH`; Platz
  `bosstrack`; je Bild `BM.TrackFrame`: bis 12 Symbole (ohne Symbol ein
  Quadrat in der Farbe der Leiste) auf Höhe Restzeit/Zeitraum, Name
  rechts, nur Timer mit Dauer.
- **Zeiten aus eigenen Kämpfen (1.10.8.0):** BigWigs/DBM tragen je Boss
  hinterlegte Zeiten (aus Kampfaufzeichnungen, All Rights Reserved) – für
  Forever gibt es keine. `BM.LearnCast` misst je Boss (`e<id>`/`n:<Name>`)
  und Zauber den frühesten ersten Einsatz und den kürzesten Abstand
  (`SavedData.bossLearn`), `BM.LearnStart` sagt zum Pull voraus, jede
  Vorhersage ist eine Leiste „~ Zauber“ (`nx…`, `t.learned`). Zeitleiste
  bleibt während `BM.fight` stehen (Hinweis, solange nichts kommt).
- **Eigene Rubrik und je Boss einstellen (1.10.9.0, Wunsch):** Thema
  `komfort_boss` mit vier Reitern (`boss`, `boss_bars`, `boss_sounds`,
  `boss_bosses`); die Seitenleiste des Einstellungsfensters ist damit voll
  – ein weiterer Eintrag muss einen alten ersetzen oder mit ihm
  zusammengehen. „Bosse“: Instanz → Boss → Fähigkeit, `rec.edit` gilt vor
  der Messung (`BM.Effective`), Auslöser Zeit/Leben/Energie/aus. Leben
  und Energie nur offen (`BM.BossVitals`; 12.x verdeckt sie womöglich im
  Kampf – dann bleibt nur Zeit), Vorschlag `BM.Suggest` aus den Messungen,
  nie automatisch festgelegt. Sofortzauber über
  `UNIT_SPELLCAST_SUCCEEDED`.
- **Seite „Bosse“ (1.10.11.0):** vorbelegt mit der aktuellen Instanz,
  sonst der zuletzt besuchten, und dem zuletzt gekämpften Boss; Tabelle
  aller Fähigkeiten (Haken = ankündigen, blättern statt rollen), darunter
  nur die Felder des Auslösers. Vorschlag „Energie“ nur, wenn die Energie
  im Kampf auch unter 50 % fiel (`_pwMin`).
- **Seite „Bosse“ wie DBM/BigWigs (1.1.8.0, Wunsch: „nach der Bossauswahl
  eine Auflistung der Fähigkeiten, individuell einstellen – Töne, wichtige
  Meldung, Countdown“):** Auswahl Bereich → Instanz → Boss aus dem
  **ganzen Kompendium** (`BM.Catalog`: Dungeons und Schlachtzüge, auch ohne
  eigenen Kampf; Bereiche `BM.BANDS` nach Mindeststufe, damit keine
  Auswahlliste mehr als 15 Einträge hat – `OpenDropMenu` rollt nicht; unter
  „Weitere – selbst gemessen“ was zu keinem Boss des Kompendiums passt).
  Werte von `BM.sel.inst`: `d:<Dungeon>` oder `i:<Name im Client>`; der
  Name im Client gewinnt die Anzeige, wenn ein gemessener Boss ihn kennt
  (Mehrheit je Name, `InstMap`). Fähigkeiten = Gemessenes ∪ Bestand
  (`BM.CatalogSpells`: Zeiten aus `boss_timers_*`, `data/boss_abilities.lua`
  – **erzeugt** von `.github/scripts/import_naowh_abilities.py` aus Naowh
  Forever `Data/Abilities.lua`, MIT, nur Zaubernummern, `community` – und
  `abilities` in `data/raids.lua`); Name und Symbol nur vom Client, ohne
  Namen keine Zeile. Eine nie gesehene Fähigkeit ist ein **Entwurf**
  (`BM.RecOf`), gespeichert erst mit der ersten Einstellung (`BM.Keep` aus
  `Edit(rec, true)`) – Anschauen schreibt nichts. Tabelle mit Symbol und
  Kurzform der Einstellung (`BM.Tags`: Ton · Warnung · 5…1 · Vorwarnung),
  „~ …“ = Vorhersage des Bestands (`BM.CatalogText`, Herkunft im Text
  „aus Classic“/„von Spielern gesammelt“). **Die Vorhersage folgt der
  Einstellung** (`BT.Prefs`): „aus“ = keine Leiste, Ton vorher,
  Vorwarnung und Herunterzählen an der „~“-Leiste, große Warnung beim
  Öffnen des Fensters („~ Name“) – in Dungeons nennt das Spiel den Zauber
  oft nicht, dann ist das der einzige Zeitpunkt.
- **1.10.13.0:** Vorhersage erst nach der Zauberleiste (`pending`),
  gemessene Fähigkeiten zählen weiter herunter (`t.gap`, `BM.OVERDUE`),
  Zeitleiste mit Folgeeinsätzen; Siege/Wipes je Charakter
  (`SavedData.bossKills`); je Fähigkeit Ton vorher/beim Wirken, große
  Warnung, Vorwarnzeit. **Teilen** (`ui/bossshare.lua`, siebte Ausnahme
  in CLAUDE.md): nur Messung je Boss des Kompendiums und Zauber-Nummer,
  Gilde/Gruppe/Kanal `WCBossmod`, nie im Kampf; Empfang geprüft, je
  Absender, Median; eigene Einstellung > eigene Messung > andere.
  Seit 1.1.5.0 schiebt `ui/hiddenchannels.lua` (`HC`) jeden stillen Kanal
  (`WCBossmod`, `FGLayers` aus `ui/auctionshare.lua`, angemeldet über
  `HC.Register`) hinter alle anderen – Wunsch des Spielers, sie standen
  als /1 und /2 vor Allgemein. `C_ChatInfo.SwapChatChannelsByChannelIndex`
  wie beim Ziehen in der Kanalliste (Verhalten wie MapUtils/OneForAll,
  eigener Code), je Runde ein Kanal, 2 s nach Einloggen/Beitritt/
  `CHANNEL_UI_UPDATE`, nie im Kampf; ändert eine Runde nichts, hört es für
  die Sitzung auf (`stats.stuck`). `/wcui prüfen` → Bosskämpfe zeigt den
  Stand. Ungemessen: ob der Tausch auf Forever für Addons erlaubt ist.
- **1.10.16.0:** Weiterzählen springt immer in die Zukunft (Abstand <
  `OVERDUE` hing auf „jetzt“); Abstand < `BM.SPAM_GAP` (8 s) ohne
  Vorhersage; derselbe Zauber binnen `LEARN_MIN` über mehrere Einheiten
  zählt einmal.
- **1.10.17.0 Ablauf:** jeder Kampf schreibt Zauber + Zeitpunkt mit
  (`f._seqS/_seqT`, höchstens `SEQ_MAX`); der längste landet in
  `store._seq`. Beim Pull spielt `BM.SeqStart` ihn ab: je Fähigkeit eine
  Leiste mit Zähler „(n)“, die nächsten `SEQ_AHEAD` Einsätze als
  `t.nexts`/`t.nextLabels` auf der Zeitleiste. `BM.SeqCast` richtet beim
  echten Einsatz aus (`shift`), ein ausgelassener Eintrag springt nach
  `OVERDUE` weiter (`tSeqMiss`, gegen Wiedereintritt `BM._inSeq`). Eigene
  Zeiten (zuerst/Abstand) schließen eine Fähigkeit aus dem Ablauf aus. Der
  Ablauf wird seit 1.10.18.0 geteilt (`BS.EncodeSeq`/`DecodeSeq`/
  `TakeSeq`/`SharedSeq`, Art `Q`, Zauber-Nummern); `BM.SeqOf`: eigener
  (`v == BM.SEQ_V`) vor dem längsten geteilten. Seit 1.10.18.0 zählt bei
  Fähigkeiten mit Zauberleiste nur die Leiste (`rec.cast`) – Sofort-
  „Erfolge“ gleichen Namens waren Aura-Treffer.
- **Suche und Zeitstrahl (1.10.12.0):** Suchfeld über Instanz/Boss
  (deutsch und englisch über `_codex`), Treffer schwebend; Zeitstrahl
  mit zwei Griffen (erster Einsatz, nächster = Abstand), Raster 0,5 s,
  `OnUpdate` nur während des Ziehens.
- **War das ein Boss? (1.10.10.0):** alte Dungeons melden oft weder
  `ENCOUNTER_START` noch Bossrahmen. `BM.CodexBoss` vergleicht mit dem
  Kompendium: NPC-Nummer aus dem GUID gegen `data/boss_npcs.lua`
  (erzeugt aus gleicher Beute in Journal und `data/loot.lua`, kein
  Namensvergleich), sonst deutscher/englischer Name. Schlüssel
  `c:<Dungeon>/<Boss>`; Tod über `UNIT_HEALTH` am GUID; ohne GUID am Ende
  „unbekannt“, nie geraten.
- **Bosse erkennen an einer Stelle (1.1.1.0, `modules/bossid.lua`,
- **Tipp beim Anvisieren (`ui/bosstarget.lua`, neu geordnet in 1.1.29.0).** Reihenfolge: Nummer/Name (nur wo offen) → laufender Kampf (Bossrahmen, Encounter-Nummer; eigenes `ENCOUNTER_START`, unabhängig vom Modul der Bosskämpfe) → Merkmale (`BT.FromSig`: Stufe, Rang, Art, Geschlecht, Klasse gegen `data/boss_sigs.lua`, **erzeugt** von `import_boss_sigs.py` aus CMaNGOS classic-db, GPL, nur Daten, `classic`; genau ein lebender Boss und kein anderer Gegner der Instanz) → eigene Lage (`BT.Probe`, solange das Ziel bleibt, höchstens 180 s, höchstens 45 yd, zweiter Kandidat mindestens 10 yd weiter weg). In diesem Lauf besiegte Bosse (`DR.Killed`) scheiden aus; geheime Merkmale zählen nicht mit. Neue Dungeons kennt Classic nicht: dort Stufe + Lage; `DP.Extent` nimmt ohne Kartengrenzen den Rahmen um die Bosspunkte (`DM.PinWorld`). Hyjal und Barrow Deeps haben keine Weltlage: dort erst im Kampf. Bestand durchgerechnet: 87 sofort, 139 beim Näherkommen, 39 erst im Kampf (von 265). **Ungemessen im Spiel:** ob Art, Geschlecht und Klasse der Gegner offen sind – `/wcui bosse` sagt es (ohne sie: 29/188/48), und die Bildschirm-Messung in den neuen Dungeons.
- **Vorhersage aus den Kampfskripten (1.1.1.0, `ui/bosstimers.lua`).** Gemessen im Verlies: Name und Zeit der Bosszauber kommen in Dungeons geheim, `UnitIsBossMob` sagt bei Targorr/Hamhock „nein“ – selbst lernen geht dort nicht. Die alten Bosse laufen nach Skripten; `data/boss_timers_classic.lua` (**erzeugt**, `import_classic_timers.py`, ACID für CMaNGOS-Classic, GPL, nur Daten, `classic`) trägt erster Einsatz/Wiederholung je Zauber als Fenster und Lebensschwellen, gegengeprüft mit den Fähigkeiten je NPC aus den Clienttabellen (Naowh). Leiste „~“ bis frühestens, „jederzeit“ bis spätestens; ungesehen wird das nächste Fenster breiter (früh+früh, spät+spät), nie enger. Ein Zauberereignis des Bosses (Name egal) verankert neu, wenn genau ein Fenster offen ist. Eigene Messung (`bossLearn`) geht vor. Lebensschwellen wirken nur, wo das Leben offen ist. **Ungemessen:** ob Forever die Zeiten von Classic übernommen hat. **1.1.13.0** (Meldung: „die Fähigkeiten kommen, aber nach den ersten kommt nichts mehr“): 162 Zeilen der drei Bestände haben ein Fenster unter 0,5 s (früh = spät). Die „~“-Leiste endete genau dort, die „jederzeit“-Leiste hatte keine Zeit mehr – und nur deren Ende rechnete das nächste Fenster; ohne offen gemeldeten Zauber riss die Kette nach dem ersten Einsatz ab. Jetzt steht ein schmales Fenster mindestens `BT.MIN_WINDOW` (1,5 s) auf „– jetzt“, ein verpasstes Fenster rechnet sofort weiter (`BT.Advance`, Zähler „Fenster verpasst“ in `/wcui bosse`). Dazu `BM.FlushStale`: eine Vorhersage, die auf das Ende einer Zauberleiste wartet (`pending`), wird nach `BM.PENDING_MAX` (15 s) freigegeben – kam das Ende nie (Plakette weg), wartete sie bis Kampfende und im eigenen Ablauf alles danach.
- **Zeiten der Raidbosse (1.1.2.0, `data/boss_timers_live.lua`).** Von Hand aus den Bossdateien von DBM-Raids-Vanilla r839 übertragen (All Rights Reserved – nur Zahlen, auf Wunsch „IDs und Zeiten übernehmen“), dort auf Forever aus drei Pulls gemessen, Art `community`; gilt vor Classic (`BTM.Of` gibt `"live"`/`"classic"` zurück). Chillhowl, Well of Sorrow, Ancient of Decay – die übrigen 19 Raidkämpfe hat niemand gemessen, Onyxias Zeiten gelten nur mit Kampflog. Drei neue Formen: `"after"` (Folgezauber, Leiste ab dem Auslöser – Furious Smash 11 s, Snowlder Toss 18,1–21,3 s nach Frigid Squall), `"seq"` (feste Zeitpunkte ab Pull – Merciless Flood bis 1.1.16.3, seit 1.1.17.0 widerrufen und ein Fenster; Geode Pulse und Crystal Breaker bei Amethrax im festen Ablauf von 60,7 s) und `sync`: `"channel"` = nur ein Kanalisieren des Bosses gilt als dieser Zauber (`BTM.Cast(id, channel)`), `false` = nie mit einem geheimen Zauber abgleichen. Ohne `sync` setzte im Raid jeder geheime Schlag das Fenster zurück. `/wcui bosse`: „Zeiten: N Bosse aus Classic, M aus dem Live-Spiel“, je Kampf (Live/Classic). Raidbosse erkennt `modules/bossid.lua` über Encounter/NPC/Instanz aus `data/raids.lua`; `BM.LooksLikeBoss` nimmt den Totenkopf. **Ungemessen** im eigenen Spiel. Seit 1.1.35.0: `gaps` (Abstände im Wechsel, Del'lynars Kugelpaare) und `phase` am Folgezauber (nur nach dem n-ten Einsatz des Wechsels); Berserker als 26662, nur wo die Quellen sich nicht widersprechen.
- **Der Kampf läuft durch (1.1.30.0, Meldung: Baronin Anastari).** Der Takt (`BM.clock`) läuft, solange `BM.fight` steht, auch ohne Leiste – an ihm hängen Zeichen der Zeitleiste, Lebensschwellen (`BM.CheckWatches`) und wartende Vorhersagen. Eigene Messung geht weiter vor, aber der Bestand wartet dahinter (`BT.parked`) und übernimmt über `BT.Resume`, wenn sie keinen Abstand kennt oder der gemerkte Ablauf zu Ende ist. Endet ein Kampf ohne Meldung: `BM.MaybeOver`/`GiveWay` (ein **anderer** Boss löst ab, nie derselbe – Totstellen), `BM.KILL_WAIT` nach dem Tod, `BM.EncounterStale` mehrmals. `BM.HintText` sagt neben der leeren Zeitleiste, warum nichts kommt.
- **Weite Fenster (1.1.30.0):** `loose = true` in `data/boss_timers_logs.lua` heißt „frühestens nach …, spätestens nach …“, keine Uhr. `sync` je Zauber: `"cast"`, `"instant"`, `false` – in Dungeons ist der Name geheim, die Art des Ereignisses nicht (`BT.Cast(…, how)`). Neu auswerten ohne Netz: `import_wcl_timers.py --cache ORDNER --fights 100 --offline` (Raidblöcke bleiben Zeile für Zeile stehen). Der Ladetest schickt alle 288 Bosse drei Minuten ohne einen gemeldeten Zauber durch den Mod.
- **Dieselbe Fähigkeit unter zweiter Nummer (1.1.46.0):** `same = Zauber` in `data/boss_timers_live.lua` nimmt die andere Nummer aus der Messung – sonst stehen zwei Leisten für einen Zauber da (Del'lynars Unaufhaltsamer Vorstoß).
- **Zeiten aus Kampfaufzeichnungen (1.1.3.0, `data/boss_timers_logs.lua`, Wunsch: „Neben den Raids sind auch die ganzen Dungeons wichtig“).** **Erzeugt** von `.github/scripts/import_wcl_timers.py` aus öffentlichen Berichten von Warcraft Logs Forever (API v2, Client-Zugang als Netzwerkgeheimnis der Umgebung auf `forever.warcraftlogs.com`, Abfragen an `www.warcraftlogs.com/api/v2/client`; Zwischenspeicher `--cache`), **nur Zahlen**, Art `community`. Raids: Siege aus den Ranglisten (Encounter der Ranglisten % 50000 = Nummer des Spiels, Onyxia 251084 → 1084). Dungeons: WCL führt ganze Läufe als einen Kampf, die Bosse stehen in `dungeonPulls` mit der Encounter-Nummer des Spiels; die Liste der Zone gibt nur ~95 Berichte, darum zusätzlich die zuletzt hochgeladenen Berichte der Spieler aus den Raidberichten (600 Spieler → 538 Berichte). Private Berichte überspringt der Import; seit dem zweiten Lauf auch Besitzer und Gilden der Berichte (Breitensuche, `--scan`) – sie brachten nur noch 22 neue: die öffentlichen Berichte sind ausgeschöpft. Je Boss bis 20 Siege; Zauber der Gegner mit Untertyp „Boss“ oder einer NPC-Nummer des Codex (`boss_ids_nf`, `data/raids.lua`); behalten wird, was in ≥ 50 % der Kämpfe kommt, erster Einsatz p10–p90 (unter 5 Kämpfen min–max) nicht breiter als 20 s, Wiederholung nicht breiter als 15 s (sonst nur der erste Einsatz), Begleitzauber (≥ 80 % binnen 0,6 s nach einem behaltenen) weg, höchstens 6 je Boss. **Encounter-Nummern lernen** (`data/boss_ids_logs.lua`, erzeugt, `WeintCodex.BossIdsLogs.ENCOUNTER`): eine Nummer, die `boss_ids_nf` nicht kennt, gilt, wenn in ≥ 3 Siegen und ≥ 80 % davon die NPC-Nummer genau eines Codex-Bosses ohne Nummer mitkämpft – 230 Ring of Law, 243 The Seven, 548 The Lost Dwarves, 2791 Watchman Doomgrip, 2797 Fras Siabi (NPC 11058 heißt im Spiel „Ezra Grimm“); `BID.Encounter` liest sie nach dem Bestand, `BID.Learn` überschreibt sie nie. Offen: 3055 (Kormok, 102 Siege – kein Codex-Boss) und 3478 („Deathless Guardian“, 8 Siege – keine passende NPC-Nummer). **Bosse ohne Nummer** über ihre NPC-Nummer in Abschnitten ohne bekannte Encounter: Beginn = Beginn des Abschnitts, Ende = Tod des Bosses (ohne Tod kein Kampf) – Darkreaver, Bossman Toof, Blood Steward, Goraluk Anvilcrack u. a. **Gemessen ohne feste Zeit** (`{ n = Kämpfe }`): kein Fenster, auch keine Uhr aus Classic mehr – nur Lebensschwellen bleiben; `BTM.NoClock`, `/wcui bosse` zählt sie getrennt und sagt je Kampf „gemessen: keine feste Zeit“. Stand 10.12.2026: 17 der 22 Raidkämpfe (Ravus and Darlissa, Del'lynar Songwood, Sonya Darkhallow ohne Sieg in den Ranglisten; The Restoration of Ala'ro und The Wild King ohne feste Zeit) und von 264 Dungeonbossen **205 mit Zeiten, 21 gemessen ohne feste Zeit, 27 nur Classic, 11 ohne alles** (Lyn the Ignored, Mana Wraith, vier in Drowned City, Highland Horror, Lordaeron Captain, Mograine – kämpft im Encounter von Whitemane –, Bruegal, Deviate Faerie Dragon); jede Instanz hat mindestens drei Bosse mit Zeiten. **Vorrang in `BTM.Of`:** von Hand (`boss_timers_live.lua`) → gemessen (nur fehlende Zauber) → Classic nur noch für Lebensschwellen (`"hp"`): eine Zeit ab Pull für einen Zauber, den der Boss bei x % wirkt, hängt am Schaden der Gruppe – die Schwelle aus Classic ersetzt sie (`BTM.merged` je Boss, einmal gebaut). Raideinträge tragen `sync = false`. Mit 3–4 Kämpfen (Ruins, Shadowfang Keep, City of Dalaran, Wailing Caverns) sind die Fenster dünn belegt. **Ungemessen** im eigenen Spiel; der Messtest in `load_test.lua` prüft nur Form und Vorrang. **Stand 13.12.2026 (1.1.13.0, Wunsch: „Warcraft Logs neu“):** bis 30 Kämpfe je Boss. Drei Fehler des Imports gefunden und behoben: (1) Listen von Berichten und Ranglisten liegen seit 1.1.13.0 je Tag im Cache (`lists-JJJJMMTT`), damit neue Berichte gefunden werden – frisch allein verloren sie die alten (Wailing Caverns, Jergosh fielen weg: dort levelt kaum noch wer); jetzt frisch **und** alle früheren Antworten (`Api.q_lists`) plus alle Dungeonberichte, die frühere Läufe in Listen fanden (`Api.cached_report_codes`, ohne Abfrage). (2) **Doppelt hochgeladene Kämpfe**: derselbe Kampf stand in bis zu 30 Berichten (Dauer auf 0,1 s gleich, Zauber gleich), ein Bericht wiederholte denselben Abschnitt dutzendfach ohne Zauber – gleicher Boss + gleiche Dauer auf 0,1 s zählt jetzt einmal (Raids ebenso), 4104 verworfen. Viele alte Fenster wie „11,2–11,2 s“ waren ein einziger Kampf in 20 Kopien; leere Kopien hatten feste Zeiten weggerechnet (Minloth). (3) An der Stundengrenze (HTTP 429) wartet der Import bis zu zwei Stunden, statt nach fünf Versuchen abzubrechen. Ergebnis: 257 Bosse (18 Raidkämpfe, 239 Dungeonbosse: 206 mit Zeiten, 33 gemessen ohne feste Zeit), 459 Zeilen statt 544 – weniger, aber aus echten Kämpfen. Encounter 243 (The Seven) wird mit mehr Siegen keinem Codex-Boss mehr eindeutig zugeordnet und fällt aus `boss_ids_logs`. **Stand 28.12.2026 (1.1.39.3):** 2995 Dungeonberichte, 246 Bosse mit Zeiten, 21 ohne feste Zeit, 706 Fenster. Häufigkeit und Wiederholung zählen nur gegen Kämpfe, die lang genug waren (`ENOUGH = 5`); wo die Gelegenheit fehlte, bleibt die frühere Messung (`carry`), wo sie da war und es anders kam, gilt die neue. Raids höchstens 8 Zauber je Boss. **Schieflage:** Raidzeiten kommen aus den Ranglisten, also aus schnellen Siegen – was am Leben des Bosses hängt (Sylvesteris Dusksong, zweite Phase), kommt in langsameren Gruppen später. 16 Dungeonbosse haben in keinem öffentlichen Bericht einen Sieg.
  Wunsch: „Die Bosserkennung funktioniert immer noch nicht richtig in den
  Dungeons“):** in Instanzen gibt der Client Name und GUID der Gegner oft
  **geheim** heraus (gemessen 1.0.17.6 bei Targorr) – NPC-Nummer und
  Namensvergleich greifen dort nicht. `WeintCodex.BossID` fragt darum in
  dieser Reihenfolge: (1) Encounter-Nummer aus `ENCOUNTER_START`
  (`BossIds.ENCOUNTER`, sonst gelernt in `SavedData.bossEnc`), (2) NPC-Nummer
  aus dem GUID (`BossIds.NPC` vor `BossNpcs` vor `BossNpcParts` vor
  `ForeverBossNpcs`), (3) Name (deutsch aus dem Client, Beute, Kompendium,
  Zweitnamen; normalisiert ohne Artikel/Satzzeichen) **nur unter den Bossen
  der Instanz** (`BossIds.INSTANCE`, 8. Wert von `GetInstanceInfo`), ohne
  bekannte Instanz nur, wenn der Name genau einen Boss meint; außerhalb von
  Instanzen kein Name, außer im Bossrahmen. Bestand:
  `data/boss_ids_nf.lua`, **erzeugt** von
  `.github/scripts/import_naowh_bossids.py` (Clienttabellen über Naowh
  Forever Dungeon Journal, `community`; Classic-Teile von Hand in
  `EXTRA_PARTS`). Abdeckung beim Erzeugen: 231 von 265 Bossen mit
  Encounter-Nummer, die fehlenden meist optional/selten (die Sieben, Ring
  des Gesetzes, Mograine, Die verlorenen Zwerge u. a. haben im Bestand
  keine).
  **Gelernt** wird nur eine Nummer, die der Bestand nicht kennt, und nur,
  wenn Name in der Instanz **und** Bossrahmen/Kampf denselben Boss sagen –
  nie aus einem Weg allein.
  **Kämpfe aus mehreren Gegnern** (`part`): jeder gesehene Gegner in
  `fight.seen`; Sieg beim Tod des Hauptgegners, ohne Hauptgegner erst, wenn
  alle gesehenen tot sind; lebt einer beim Kampfende, Wipe.
  `BM.CodexEngage` nur, wenn der Spieler selbst kämpft (sonst kam nie
  `PLAYER_REGEN_ENABLED`). Plaketten zusätzlich: im Bossrahmen
  (`UnitIsUnit`) oder `UnitIsBossMob` (auf Forever ungemessen).
  `/wcui bosse` (`BM.Report`): Instanz → Dungeon, Bestand, letzter
  `ENCOUNTER_START` mit Weg, je Einheit GUID/Name offen oder geheim.
  **Ungemessen:** ob `ENCOUNTER_START` in Forever-Dungeons Nummer und Name
  offen liefert – der Bericht zeigt es.
- **„Gleich dran“ (BigWigs: „hervorheben“):** eine Leiste mit Dauer, deren
  Rest unter `bossEmphSecs` fällt, wechselt an den zweiten Anker – 1,5×
  so hoch, 1,25× so breit, rot (Statusfarbe). Höchstens 4; Kampftimer
  ohne Dauer nie.
- **Töne je Anlass (1.10.3.0, Wunsch „welche Töne kann ich wann wo
  einstellen“):** `BM.SOUND_EVENTS` = Pull, Break, Soon, Warn, Kill, Wipe;
  je Anlass `bossSnd<Anlass>` = Schlüssel aus `FA.SOUNDS` (Liste von „Raus
  da!“ mit Memes und eigenen Tönen der Companion, `FA.Items`) oder `"none"`.
  Gespielt über `FA.PlayKey(key, channel)` – eine Stelle für beide Seiten.
  Ab Werk nur Pull (`ready`) und Pause (`alarm2`); Warnung, Vorwarnung,
  Sieg, Wipe still – das Spiel hat für seine Warnungen eigene Töne.
  `bossSound` ist Hauptschalter, `bossWhere` wie `fireWhere`,
  `bossChannel` (Master/SFX/Dialog), `bossSoonSecs` (2/3/5) für die
  Vorwarnung: einmal je Leiste der Zeitleiste (`t.soon`, `t.warned`), im
  Takt ohne neue Tabelle. Ein langer Ton sperrt weitere bis zu seinem Ende
  (`BM.busyUntil`, `len`). Ein verschwundener eigener Ton fällt auf die
  Voreinstellung des Anlasses zurück. Der Warnton kommt auch ohne die große
  Anzeige. Eine Auswahl auf der Seite spielt den Ton vor; „Probekampf“
  (`BM.Demo`) spielt Pull → Fähigkeit mit Vorwarnung → Warnung → Sieg mit
  den eingestellten Tönen (Hauptschalter gilt, „Wo“ nicht), sendet nichts.


**Kampf ohne `ENCOUNTER_END`** (1.1.10.2, Spieler: nach Dagran Thaurissan
liefen die Leisten weiter): ein Kampf aus `ENCOUNTER_START` endete nur mit
`ENCOUNTER_END`. Jetzt startet `PLAYER_REGEN_ENABLED` (`BM.RegenEnabled`)
eine Frist von `BM.STALE_WAIT` = 8 s; danach beendet `BM.EncounterStale` den
Kampf, wenn niemand der Gruppe kämpft (`UnitAffectingCombat` je Mitglied –
Totstellen beendet ihn nicht) und kein lebender Boss in den Bossrahmen
kämpft. Ergebnis „Sieg“ nur mit `BOSS_KILL` oder totem Boss, sonst ohne
Ergebnis; gezählt in `BM.stats.stale`. Ein späteres `ENCOUNTER_END` stört
nicht, der Zeitgeber trifft nur den Kampf, der ihn gestartet hat.
## „Reichen meine DoTs?“ *(1.8.0.0, seit 1.0.16.0 Haken/Kreuz, `ui/timetodie.lua`)*

Optional (Plaketten → Texte → „Reichen meine DoTs?“, ab Werk aus), Symbol
rechts neben dem Balken, ab Werk nur am Ziel, **nur auf dem eigenen
Bildschirm** – keine Zielmarkierung (Besitzer: als Gruppenführer fatal),
nichts gesendet.

- **Sterbezeit entfernt (1.0.16.0):** gemessen auf Priester und Jäger
  („0 Lebensstände, 30 geheim“) – das Leben von Gegnern ist im Kampf geheim,
  eine Zeit über den Verlauf geht nicht. Besitzer: „kannst du rausnehmen“.
- **Urteil ohne Rechnen** (Verhalten wie DoesItDie, MIT, eigener Code): eine
  `StatusBar` nimmt das geheime Leben als Maximum, den offenen Restschaden als
  Wert. Am rechten Ende der Füllung hängt der Haken auf eigenem Grund; ein
  Fenster in Symbolgröße mit `SetClipsChildren` zeigt nur das Ende der
  `TD.BAR_LEN`-fach langen Leiste. Darunter das Kreuz. Reicht der Schaden,
  deckt der Haken das Kreuz – Lua erfährt das Urteil nie.
- **Restschaden:** Wirken des Spielers + Beschreibung (`TD.ParseDot`: de
  „im Verlauf von N Sek.“, „N Sek. lang X Punkt(e) …schaden“, „über N Sek.“,
  Betrag vor oder nach der Dauer, letzter Satzteil gewinnt; en „X … damage over
  N sec“). Beschreibungen werden außerhalb des Kampfes aus dem Zauberbuch
  vorgelesen (`TD.Preload`). Kanäle zählen nie. Ist die GUID geheim
  (Instanz), gilt der DoT nur fürs aktuelle Ziel. Ohne Kritische und Talente.
- `/wcui prüfen`, Zeile „DoTs“: gewirkt, gelesen, gezeigt, Fehler der Leiste.

## Namensplaketten 3.0: Bewegung *(6.8.1.0, `ui/nameplates.lua`)*

Beta-Test: „insgesamt wirklich schon gut, aber es fehlt noch etwas
Cooles, ein Wow-Effekt“. Entwurf auf der Zeichenfläche „8 ·
Namensplaketten 3.0“ (drei Varianten), gewählt: **B + C** – „Lebendig“
mit den Zielmarken von „Vertraut“. Der Name bleibt, wo die Einstellung ihn
hinstellt (im Balken, darüber, darunter).

| Effekt | Schalter | Wie |
|---|---|---|
| Schadensspur | `damageTrail` | zweiter Balken `p.trail` **hinter** dem Leben (Grund `p.bg` seither am Plakettenrahmen, Ebene `BACKGROUND` 7; Spur Rahmenebene +1, Leben +2), Farbe `GC.damageTrail` |
| Weiche Balken | `smoothBars` | `SetValue(wert, Enum.StatusBarInterpolation.ExponentialEaseOut)` – der Client gleitet, auch mit geheimem Wert |
| Leuchten atmet | `targetPulse` | Alpha-Animation 100 % ↔ 45 %, 1,2 s je Richtung, an beiden Scheinen |
| Kante in Klassenfarbe | `targetEdge` | der 1-px-Rand des Ziels im Akzent (`K.Highlight`) |
| Glanz | `targetSheen` | heller Streifen (`GC.plateSheen`, additiv) läuft in 0,9 s über den Balken, dann 3,6 s Ruhe; abgeschnitten an einem Rahmen mit `SetClipsChildren` |
| Treffer blitzt | `hitFlash` | additiv Weiß (`GC.hitFlash`) 0,25 s, nur am Ziel, nur bei `UNIT_HEALTH` (nicht bei `UNIT_MAXHEALTH`) |
| Zielmarken bewegen sich | `markMotion` | Translation ±3 px nach außen, 0,8 s, hin und zurück |

**Geheime Werte.** Nichts davon rechnet oder vergleicht mit dem Leben: die
Spur bekommt **denselben** Wert wie das Leben, nur `NP.TRAIL_DELAY`
(0,35 s) später. Der erste Treffer startet die Uhr, weitere schreiben nur
den neuesten Wert – sonst schmölze die Spur in einem langen Kampf nie
(der Test hält genau das fest). Ob das Leben sank oder stieg, darf Lua
nicht fragen: **auch eine Heilung blitzt** (bei Gegnern selten; abschaltbar).

**Kein Lua je Bild.** Atmen, Glanz, Blitz und Marken sind Animationen des
Spiels (`NP.Anim`, AnimationGroup), gestartet und gestoppt nur bei einem
Wechsel (`NP.Motion`, `p._fx*`). Der einzige Takt ist die wartende Spur
(`NP.TrailTick`), er läuft nur, solange eine wartet; keine Closure, keine
Tabelle je Treffer (`load_test.lua` misst es).

**Gemessen (05.10.2026, Client 1.60.1):** Forever kennt
`Enum.StatusBarInterpolation`, die Balken gleiten. Fehlt es in einer
späteren Fassung oder lehnt der Client das Argument ab, springt der Balken
wie bisher (`NP.smoothBroken`, einmal gemerkt) – die Spur wirkt trotzdem,
nur ohne Gleiten. Ob `SetClipsChildren` den Glanz im Forever-Client sauber
abschneidet, zeigt erst das Spiel.

## Entfluchen auf Klick *(6.8.1.0, `ui/dispel.lua`)*

Beta-Test: „ein Feature wie Decursive – so haben Spieler, die sonst nicht
mit Klickzaubern zu tun haben, direkt eine Möglichkeit zu entfluchen.“

**Ton (1.1.12.0, `dispelSound`).** Leuchtet ein Feld auf, spielt `DP.Chime` einen Ton aus der Liste von „Raus da!“ (ab Werk „Glocke der Nachtelfen“), höchstens alle `DP.SOUND_GAP` = 2 s. Keine Datei von Decursive. Im Kampf siehe nächster Absatz.

**Im Kampf (1.2.0.0).** Spieler: „wird im Kampf ausgestellt, erst außerhalb wieder angezeigt“. Ursache: `DP.UnitTypes` liest `dispelName`, und der ist im Kampf geheim. Seitdem liegt auf jedem Feld ein Auren-Behälter des Spiels (`WeintCodex.UIAuras.DispelMark`) mit `candidateFilters.includeDispelTypes` = den Arten **dieses** Zaubers; das Spiel zeigt und färbt den Knopf selbst. Dieser Filter gilt – anders als `includeSpellIDs` – laut Quelltext (`AuraContainerUtil.DoesAuraPassCandidateFilters`, Zweig `forever`) auch bei Mitspielern. Schlachtzugfelder bekommen ihren Behälter erst in einem Schlachtzug, angelegt nur außerhalb des Kampfes. Das eigene Lesen bleibt daneben (Ton, Clients ohne Behälter). Der Ton hängt zusätzlich am `OnShow` eines Kindes des Knopfs; **ungemessen**, ob das Spiel das im Kampf meldet – `/wcui prüfen` nennt Felder und gespielte Töne.

**Was ein Zauber entfernt (1.2.0.2).** `DP.TypesOf`: Beschreibung des Zaubers im Client (`DP.WORDS`), sonst der Bestand, je Zauber (`byId`) – „Läutern“ (1152) entfernt in Classic keine Magie, das Feld leuchtete trotzdem. Spieler (Paladin, Stufe 10) meldete danach erneut „im Kampf nicht“; ob das die ganze Ursache war, ist **offen**. Deshalb zählt `DP.clicks` Klicks und gewirkte Zauber, `DP.marks.lit`/`litFight` das Aufleuchten, im Kampf und außerhalb (`/wcui prüfen`).

**Die Grundlage, nicht Decursive.** Ein Schalter im Reiter „Klickzauber“
der Gruppenrahmen (`clickDispel`, von Haus aus aus) legt die Zauber der
Klasse auf Zusatztaste (`clickDispelMod`, Standard Strg; „ohne“ gibt es
nicht – Links wählt sonst nicht mehr an) + Links (erste Gruppe) und
Rechts (zweite). Decursive liest die Debuffs der Gruppe und ordnet sie –
im Kampf gibt der 12.x-Client Addons fremde Auren nicht heraus (gemessen
6.6.0.1–6.6.0.3). Bannbare Debuffs zeigen die Gruppenrahmen des Spiels
(„Nur bannbare“). Was Forever zu Debuffs der Gruppe herausgibt: zu messen.

**Eine kleine Liste mit Herkunft** (`DP.SPELLS`, `DP.SOURCE = "classic"`):
der Client sagt nicht, welcher Zauber bannt. Zauber-IDs aus WoW Classic
1.12, je Klasse Gruppen mit Alternativen, die bessere zuerst:

| Klasse | Links | Rechts |
|---|---|---|
| Priester | Magiebannung (527/988) | Krankheit aufheben (552), sonst heilen (528) |
| Paladin | Reinigung des Glaubens (4987), sonst Läutern (1152) | – |
| Druide | Fluch aufheben (2782) | Vergiftung aufheben (2893), sonst heilen (8946) |
| Magier | Geringen Fluch aufheben (475) | – |
| Schamane | Gift heilen (526) | Krankheit heilen (2870) |

Angeboten wird ein Zauber nur, wenn der Client unter der ID einen Namen
nennt (`C_Spell.GetSpellName`/`GetSpellInfo`) **und** der Name im
Zauberbuch steht (oder `IsPlayerSpell`). Eine in Forever geänderte ID
führt zu nichts, nie zu einem falschen Zauber. Gewirkt wird über den
Namen (höchster Rang). Die Namen in der Tabelle sind nur Kommentar.

**Deine Belegung gewinnt.** `CC.Effective()` = deine Belegung, dazu
`CC.ExtraBindings()` nur auf freien Tasten; Rahmen und Tooltip nutzen
`CC.Effective`. Die Seite sagt, was wo liegt, was besetzt ist und was noch
nicht gelernt ist. Neu gelernt (`SPELLS_CHANGED`, `LEARNED_SPELL_IN_TAB`):
neu angewendet.

## Makro-Helfer *(6.8.1.0, `ui/macros.lua`)*

Beta-Test: „Viele wissen nicht, wie man ein Makro schreiben kann. Der
Nutzer kann auswählen, was das Makro machen soll, und es wird geschrieben.“

**Drei Fragen statt Makrosprache** (Seite „Makros“ der Aktionsleisten):

| Frage | Auswahl | Text |
|---|---|---|
| Was | Einen Zauber wirken · Mit Zusatztaste einen zweiten · Zauber nacheinander | `/cast` · `/cast [mod:…] B; A` · `/castsequence reset=… A, B, C` |
| Auf wen | Dein Ziel · Maus-Ziel, sonst Ziel · Maus-Ziel, sonst du selbst · Fokus, sonst Ziel · Du selbst · Am Mauszeiger | – · `[@mouseover,exists,nodead][]` · `[@mouseover,help,nodead][@player]` · `[@focus,exists,nodead][]` · `[@player]` · `[@cursor]` |
| Welcher Zauber | Tafel aus dem Zauberbuch (`UIClickCast.Spellbook`) oder eingetippt | Name, höchster Rang |

Mit Zusatztaste steht die Bedingung in **jeder** Klammer des zweiten
Zaubers (`[mod:ctrl,@mouseover,exists,nodead][mod:ctrl] B; […][] A`) –
sonst griffe der Rückfall `[]` ohne Taste. Extras: `#showtooltip` (Standard
an), `/stopcasting`, `/startattack`. Jede Zeile wird darunter in Worten
erklärt.

- **255 sind Bytes.** Der Zähler zählt mit `#` – hier mit Absicht, nicht
  Zeichen: ein Umlaut kostet zwei. Zu lang: Hinweis, Anlegen gesperrt.
- **Name** höchstens 16 Zeichen, gekürzt mit `Utf8Sub` (nie `:sub`);
  leer = erster Zauber.
- **Anlegen** (`CreateMacro`, Symbol Fragezeichen – `#showtooltip` zeigt
  das Zaubersymbol): gibt es den Namen schon, `EditMacro` (ersetzt);
  Plätze voll (`MAX_ACCOUNT_MACROS`/`MAX_CHARACTER_MACROS`) → Meldung.
  **Aufnehmen** (`PickupMacro`) legt es auf den Mauszeiger. Beides nie im
  Kampf.
- **Keine eingebaute Zauberliste** – wie bei den Klickzaubern. Ein
  eingetippter Name, den das Zauberbuch nicht kennt, wird nicht abgelehnt
  (Gegenstände), aber benannt.
- **Wo:** Seite der Aktionsleisten statt eigenes Modul (Seitenleiste
  der Einstellungen, „Nichts muss scrollen“). Der Entwurf lebt nur in der
  Sitzung.
- **Ungemessen:** ob der Forever-Client einzelne Befehle oder Bedingungen
  für Makros sperrt. Gemessen ist nur `/tm [@mouseover,harm,nodead]`
  (05.10.2026, Markieren per Mouseover): geht.

## Die Falle `x and false or nil`

Bis 6.0.0.2 stand in `UIKit.Set`: `store[key] = (not same) and CopyValue(value) or nil`.
Für `value == false` ist das `nil` – ein Schalter, der standardmäßig an
ist, ließ sich **nie** abschalten, in keinem Modul. Gefunden hat es der
Test der Minikarte („eckig“ aus). `load_test.lua` prüft seitdem
ausdrücklich, dass `false` gespeichert wird.

## Prüfen

`load_test.lua`, Abschnitt „Optionale Oberflaeche“: jede
Einstellungsseite wird gebaut, jede Auswahlliste geöffnet, Plaketten und
Einheitenrahmen laufen gegen die Attrappe durch (Plakette anlegen,
Treffer, Zauber, Zielwechsel, freigeben), jede Komfortfunktion bekommt
ihre Ereignisse, und die Geometrie des Questpfeils wird nachgerechnet.

**Ein grüner Lauf heißt „es lädt und rechnet“, nicht „es sieht richtig
aus“.** Wie die Plakette im Spiel wirkt, sagt er nicht.

Der erste Test im Beta-Client (6.0.0.3) brach drei Module ab, obwohl
der Lauf grün war: Text vor Schrift (Schadensanzeige), Gruppenkopf ohne
`point` vor `Show()` (Gruppenrahmen), Rand an einer Textur (Chat). Die
Attrappe lehnt alle drei seit 6.0.0.4 ab – siehe
`.github/tests/README.md`. Für neuen Code in `ui/` heißt das: **Schrift
direkt nach `CreateFontString`**, Attribute eines Kopfrahmens vor dem
ersten `Show()`, `UIKit.Border` nur an Rahmen.

Im zweiten Test (6.0.0.4) kam „Font not set“ siebenfach beim Angreifen:
eine frische Plakette verband ihren Zauberbalken mit dem Gegner, bevor
dessen Schrift stand. Seit 6.0.0.5 entsteht **jede** Textzeile in `ui/`
über `UIKit.NewText`, das die Schrift sofort setzt; `load_test.lua`
verbietet `CreateFontString` außerhalb von `ui/kit.lua`. `UIKit.SetFont`
lässt eine Zeile nie ohne Schrift zurück (meldet der Client `false`,
folgt die Schrift des Spiels).

Die Taschen zeigten im selben Test leere Plätze. Behoben ist das nach
dem Vorbild von EllesmereUI (Symbolmaske ab, Symbol auf den ganzen
Knopf, Knopf und Symbol ausdrücklich zeigen), **im Spiel geprüft ist
es nicht**. Die Zeile „X von Y Plätzen belegt“ unten im Fenster trennt
beim nächsten Test die beiden möglichen Ursachen: steht dort eine Zahl
über null und die Plätze sind leer, liefert der Client die Gegenstände
und nur das Zeichnen scheitert.

## Weltkarte und weicher Rand ums Modell *(6.6.2.1)*

**Weltkarte & Questlog (M)** im Stil der Oberfläche (`W.SkinMap`,
Schalter `mapSkin` unter Tooltip & Fenster, eigens abschaltbar). Die
Karte selbst – Kacheln, Symbole, Questmarken – ist Inhalt und bleibt:
**keine** Suche nach großen Bildern (die Kartenkacheln sind groß), nur
nach Namen. Weg sind: die Hülle am `BorderFrame` (Metallkante
`_UI-Frame-Metal-Edge*`, Portrait), das Pergament außerhalb der Karte
(`gamepad-mapquestlog-bg*` im `OverscrollBG`), Grund und Rahmen der
Questliste (`QuestLog-main-background`, `QuestLog-frame`) – alle
gemessen mit `/wcui fenster` im Beta-Client. Die Leiste „Welt › …“
(`NavBar`) bekommt flache Knöpfe. Darunter eine Kachel mit Schein in
der Klassenfarbe. Die Karte war schon einmal empfindlich (6.6.0.1:
Questmarken im Kampf blockiert, weil Addon-Code die Karte umgestellt
hatte) – hier ändert sich nur Aussehen (Deckkraft, eigene Flächen),
nichts wird umgestellt, geöffnet oder verschoben. `/wcui fenster` lässt
seit 6.6.2.1 die Kartenkacheln aus und geht tiefer (zehn Ebenen, 24
Zeilen) – die nächste Messung nennt, was in der Questliste noch nach
Holz aussieht (Kopfzeilen der Zonen, Suchfeld). Im Spiel ungeprüft.

**Weicher Rand ums Modell** (`W.SoftenModel`, mit „Stimmung statt
Schwarz“): der Hintergrund des Modells (`RaceBG`, bleibt als Bühne)
endete mit harter Kante an der Kachel (Beta-Test: „zu abgehackt“). An
seinen vier Kanten liegt ein Verlauf in der Kachelfarbe, 44 px, der
nach innen ausblendet (`SetGradient`). Echte Unschärfe kann der Client
nicht; ein Verlauf ist, was ein Weichzeichner an einer Kante zeigt.
Gesucht wird einmal je Fenster, danach nicht mehr.

## Berufe, Gilde & Communitys *(6.6.2.1)*

Beide Fenster lädt das Spiel erst beim ersten Öffnen
(`Blizzard_Professions`, `Blizzard_Communities`); sie stehen jetzt in
`W.WINDOWS` – das Berufefenster war vorher gar nicht dabei, deshalb
meldete `/wcui fenster` „common-sidetab · SOLLTE WEG SEIN“.

* **Gemessen** (Berufe, `/wcui fenster` im Beta-Client): Metallrahmen
  in allen Schreibweisen (`!UI-Frame-Metal-*`, `_UI-Frame-Metal-*`,
  `UI-Frame-Metal-Corner*`), `Profession-ProgressBar-*` (flacher
  Balken wie Ruf und Fertigkeiten), `Profession-square-frame`
  (Goldrahmen ums Berufssymbol → 1 px Rand, `W.EdgeBorder`),
  `Profession-Background-Overview`. Die Karten der Übersicht
  (`Profession-overview-card*`) werden **gedämpft** statt ausgeblendet
  (`W.TONE_ATLAS`) – ihr Bild zeigt, welcher Beruf es ist; ohne
  „Stimmung“ sind sie weg. Große Bilder (Werkbank hinter dem Rezept)
  werden wie die Talent-Landschaften gedämpft (`LARGE_PATTERNS` um
  „Profession“ erweitert).
* **Seitenreiter** (`W.SkinSideTabs`): Reiter mit dem Goldrahmen
  `common-sidetab` (ein Reiter je Beruf) und die Reiter der Communitys
  (`ChatTab`, `RosterTab`, `GuildBenefitsTab`, `GuildInfoTab`, Bild
  `.Background` – Namen aus dem Quelltext des Spiels, nicht gemessen)
  werden kleine Kacheln wie am Charakterfenster; gewählt (`GetChecked`,
  `SelectedTexture`, ein „select“-Atlas) = Rand im Akzent.
* **Innenflächen** tiefer im Fenster (`W.SkinInsets`, Schlüssel
  `InsetFrame`/`Inset`: Liste, Chat, Mitglieder der Communitys) – nur in
  diesen beiden Fenstern, die schon gestalteten bleiben unberührt.
* **Schrift**: `W.IsDark` verlangt seit 6.6.2.1 zusätzlich, dass kein
  Farbkanal hell ist – reines Rot (fehlende Reagenzien) blieb sonst
  nicht rot.

Für die Communitys lag keine Messung vor: Liste links (grüne Auswahl,
Wappen), Mitgliederliste und Bildlaufleisten tragen Bilder, deren Namen
erst `/wcui fenster` über dem Fenster nennt. Im Spiel ungeprüft.

## Seitenreiter, Dungeonbrowser, Nachträge *(6.6.2.2)*

**Welcher Seitenreiter gewählt ist** (`W.SideSignals`,
`W.PickSelected`): 6.6.2.1 nahm das erste Zeichen, das ein Reiter trug –
im Berufefenster trugen es alle vier, alle vier standen im Akzent
(Beta-Test). Jetzt wird jedes Zeichen für die ganze Reihe (Reiter mit
demselben Elternrahmen) gelesen, und es zählt nur eines, das die Reihe
**trennt**: `GetChecked`, `SelectedTexture`, ein „select“-Atlas,
gesperrt (`IsEnabled`), dann eindeutig hellster Goldrahmen
(`GetVertexColor`, entsättigt zählt dunkel) oder hellstes Bild. Trennt
keines, ist **keiner** markiert. `/wcui fenster` nennt die Zeichen je
Reiter (`W.SideTabReport`) – so ist beim nächsten Test zu sehen, woran
der Forever-Client den gewählten erkennt, falls keines trennt.

**Suche nach Gruppe** (Dungeonbrowser; im Forever-Client
`LFGParentFrame`, gemessen, im Quelltext des Spiels `PVEFrame` – beide
in `W.WINDOWS`). Gemessen und umgesetzt: Metallrahmen und
`UI-Frame-PortraitMetal-*`, `_UI-Frame-TopTileStreaks`, der Marmor der
Liste (Bild 374155 am `LFGListingFrame`, `W.OWN_BG`),
`common-insideframe`, `groupfinder-background`,
`groupfinder-roles-background`, die Goldrahmen der Kategorien
(`groupfinder-button-cover*` → 1 px Rand); die Kategoriebilder
(`groupfinder-button-questing/-battlegrounds/-custom-pve`) gedämpft
statt weg; die Reiter rechts (`common-sidetab`) wie bei den Berufen.
Rollensymbole bleiben.

**Nachträge Questlog** (Messung über der Questliste): Goldrand des
Suchfelds (`common-search-border-*` → flach), Schatten am Knopf der
Seitenleiste (`MapCornerShadow-*`) weg, braune Pfeilknöpfe
(`QuestCollapse-*`) und die Pfeile/Bahnen der schmalen
Bildlaufleisten (`minimal-scrollbar-*`, überall) grau. Questmarken,
Häkchen und Symbole bleiben.

**Gilde & Communitys**: das Wappen oben links (`PortraitOverlay`) bleibt
(6.6.2.2 ausgeblendet, der Beta-Test wollte es zurück). Gemessen
05.10.2026: die Liste links ist gestaltet; die Chat-Eingabe trug den
hellen runden Rahmen des Spiels (`.ChatEditBox` Left/Mid/Right) – seit
6.10.4.2 flach (`CP.Flat`). Mitgliederliste seit 6.10.4.3 eingearbeitet
(`CO.SkinMembers`, Beta-Test „etwas besser einarbeiten“): grauer Rand
(`InsetFrame.NineSlice`), Leder hinter dem Bildlauf (374154) und die zwei
Bänder je Zeile (410251, 131128) weg – ohne Innenfläche darüber, denn
6.6.3.3 wollte sie nicht verdunkelt (`W.INSET_KEEP` bleibt). Seit
6.10.4.4 auch in der Ansicht „Mitglieder groß“ (gemessen): die
Spaltenköpfe (`MemberList.ColumnDisplay`) trugen einen zweiten grauen
Rahmen (`InsetBorder*`) und Marmor (`Background`, 374155) – weg
(`CO.COLUMN_PARTS`); der Rahmen der Liste Bild für Bild. Reiter „Info“
seit 6.10.4.5 (`CO.SkinDetails`, gemessen): `CommunitiesFrameGuildDetailsFrame`
mit den Flächen `Info` und `News` (Pergament und Kopfbalken 410251,
Holzleiste 130968) → Innenflächen über `W.OwnBackground`; graue Ränder am
Rahmen (`InsetBorder*`, auch „…2“) je Durchlauf nach Atlas weg, Leder am
Bildlauf der News weg.

## Bedrohung an den Plaketten *(6.9.0.8, `ui/nameplates.lua`)*

Beta-Test: „besser an den Namensplaketten anzeigen, nicht nur die
Prozentzahl rechts neben der Plakette“. Gewählt (aus drei Entwürfen):
Leiste unter dem Leben **und** wer die Aggro hat.

* **Leiste** (`threatBar`, Höhe `threatBarHeight`, Standard 3 px):
  direkt unter dem Leben, `scaledPercentage` bis 100 (nur `SetValue`,
  darf geheim sein). Farbe wie die Bedrohungsfarben: grau
  (`threatLow`) weit weg, orange kurz davor, rot mit Aggro; als Tank
  grün, solange du hältst, orange, wenn jemand darüber liegt. Nur auf
  der Liste des Gegners – nicht darauf oder offen 0: keine Leiste. Der
  Zauberbalken rückt **immer** um ihre Höhe nach unten, nicht nur im
  Kampf: ein springender Zauberbalken liest sich schlechter.
* **„Aggro: Name“** (`aggroName`): rechts unter der Plakette, bei
  laufendem Zauber unter dem Zauberbalken (`PlaceAggro`, neu gesetzt bei
  Zauber-Ereignissen). Halter (`NP.AggroHolder`): du, wenn du tankst;
  sonst das Ziel des Gegners – in Classic der, der ihn hält. Während
  eines Zaubers kann der Gegner kurz jemand anderen anvisieren, dann
  steht kurz ein anderer Name da; das Spiel sagt es nicht genauer. Nur
  Freunde unter Spielerkontrolle (eine Wache ist kein Aggroverlust),
  nur in einer Gruppe. `problem` (Standard): nur wenn der Halter keine
  Tankrolle hat – ohne zugewiesene Rollen also immer; `always`; `none`.
  Name in der Klassenfarbe, „Du“ rot (als Tank grün).
* Die Prozentzahl (`threatText`) bleibt wählbar.

**6.10.3.2 – die Leiste sagt etwas** (Beta-Test: „noch nicht richtig gut
wegen der Aggro“). Die eigene Bedrohung war in zwei Lagen ohne Aussage:

* **Allein ohne Begleiter** immer 100 % – an jedem Gegner voll rot. Die
  Leiste erscheint nur noch, wenn jemand die Aggro abnehmen kann
  (`NP.Contested`: Gruppe oder Begleiter). Die Prozentzahl folgt ihrer
  eigenen Einstellung.
* **Als Tank** (Rolle `TANK`, du hältst ihn) immer voll grün. Jetzt der
  **Nächste** (`NP.RunnerUp`): höchste `scaledPercentage` eines anderen
  auf diesem Gegner (Gruppe: `pet`, `party1..4`, `partypet1..4`;
  Schlachtzug: `pet`, `raid1..40`, ohne dich). Grün, ab
  `NP.WARN` (80 %, bis 6.10.3.2 `NP.LEAD_WARN`) oder bei Status 2 orange. Niemand sonst auf der
  Liste: 0. Ein geheimer Wert: zurück zur eigenen Bedrohung – nie eine
  geratene Zahl. Ohne Tankrolle bleibt es bei der eigenen (DD mit Aggro
  sieht Rot).
* 1 px Rand um die Leiste (`threatBar.edge`).

**6.10.3.3 – an der Farbe erkennen** (Beta-Test: „schön wäre es, wenn es
auch farblich erkannt werden kann“). `threatColors` (Lebensbalken) ist
ab Werk **an**. Eine Farbe der Lage, `NP.ThreatTint`, berechnet in
`UpdateThreatText`, gemerkt als `p._threatTint` und von Leiste,
Prozentzahl und `BarColor` gelesen – darum bei den Ereignissen und in
`FullUpdate` erst die Lage, dann die Farbe.

| Lage | Farbe |
|---|---|
| Tank hält sicher, Nächster unter 80 % | `tankAggro` (grün) |
| Tank, Status 2 oder Nächster ab 80 % (`NP.WARN`) | `tankLosing` (orange) |
| Tank ohne Aggro | `dpsAggro` (rot) |
| DD mit Aggro (Status ≥ 2) | `dpsAggro` (rot) |
| DD Status 1 oder ab 80 % | `dpsNear` (orange) – vorher nur Status 1, den es in Classic kaum gibt |
| sonst | keine: Leiste grau (`threatLow`), Leben in seiner Farbe |

Allein ohne Begleiter (`NP.Contested` falsch) gibt es keine Lage.

**6.10.3.4 – einstellbar** (Beta-Test: „Farbe, Prozent etc.“). Seite
„Aggro & Farben“ (bis 1.0.21.0 „Bedrohung & Farben“), alles sichtbar:

| Abschnitt | Einstellungen |
|---|---|
| Bedrohung | Bedrohungsfarben (Leben), Bedrohung in %, Wer die Aggro hat |
| Bedrohungsleiste | an/aus, Höhe, **Warnen ab** (`threatWarn`, 50–100 %, Standard 80), **Auch allein zeigen** (`threatSolo`, aus), **Als Tank: den Nächsten zeigen** (`tankLead`, an) |
| Farben der Bedrohung | Aggro gezogen, Kurz davor, Tank: hält, Tank: der Nächste ist nah, **Weit weg** (`threatLow`, nur Leiste) |

`NP.Warn()` liest die Schwelle, `NP.WARN` (80) ist nur Rückfall. Die
Vorschau färbt ihr Beispiel (84 %) über `NP.ThreatTint` – die Schwelle
ist dort sofort zu sehen. Unter „Erweitert“ nur Gegner, Ziel und Fokus.

**Gemessen (04.10.2026, Client 1.60.1, Build 70205, `/wcui prüfen`):** die eigene Bedrohung am
Ziel kommt im Kampf offen – Leiste und Farben haben echte Werte. Für
andere Spieler (die Leiste zeigt immer **deine** Bedrohung, „Aggro: Name“
liest nur das Ziel des Gegners) ist das ohne Belang; das Bedrohungsfenster
der Schadensanzeige dagegen liest alle aus der Gruppe – dort ist offen,
was ein Gruppenlauf von `/wcui prüfen` zeigt.

## Plaketten nach NPC *(6.6.2.2, `ui/npccolors.lua`)*

Beta-Test: „wie bei Plater einen NPC per Namen finden und ihm eine Farbe
geben; Voreinstellung: Caster anders als normal angreifende Gegner,
damit man sieht, was unterbrochen werden muss.“ Reiter **NPCs** der
Namensplaketten.

* **Voreinstellung „Zaubernde“** (`casterColoring`, Farbe `caster`,
  Standard an): erkannt an dem, was der Client sagt – NPC-Klasse Magier
  oder Paladin (die NPC-Klassen mit Mana), Energieart Mana mit
  Höchstwert über 0 – oder daran, dass WeintCodex ihn einen Zauber mit
  Zauberzeit beginnen sah (`UNIT_SPELLCAST_START`/`CHANNEL_START` an
  der Plakette, `NC.SawCast`); das merkt es sich je NPC. Sofortzauber
  zählen nicht (die sieht nur das Kampflog).
* **Eigene Regeln** (`npccolors.rules`, getrennt vom Modul wie die
  Klickzauber – „Standard“ löscht sie nicht): je NPC-Kennung (aus der
  GUID, `NC.NpcID`) oder je Name (gilt für jeden mit genau diesem
  Namen). Gefunden wird unter den **gesehenen** NPCs (`npccolors.seen`,
  Kennung → Name, Gebiet, zaubert; höchstens 600, die ältesten gehen;
  ergänzt an Ort und Stelle, ohne Einstellungsereignis). Suche: Anfang
  des Namens zuerst, dann mitten im Namen. „Ziel übernehmen“ legt das
  aktuelle Ziel an, „Als Namen anlegen“ den getippten Namen.
* **Rangfolge im Balken:** markiert → Ziel/Fokus (wenn eingeschaltet) →
  **eigene Regel** → Bedrohung → neutral → Boss → **Zaubernde** → Elite
  → Kampf/außer Kampf.
* **Keine eingebaute NPC-Liste** (Kein Bestand ohne Herkunft): niemand
  hier hat die NPCs von Forever gelesen.
* Kennung, Name, Klasse und Energieart werden einmal beim Erscheinen der
  Plakette gelesen (`NC.Identify`) und an **unserer** Plakette gemerkt
  (`_npcID`, `_npcName`, `_caster`) – die Farbabfrage im Kampf zerlegt
  keine GUID. Geheime Werte zählen als „unbekannt“: keine Regel, kein
  Zaubernder.

## Nachträge *(6.6.2.3)*

**Verlauf mit geheimen Zahlen – gemessen.** Im Beta-Client kamen die
Summen von `C_DamageMeter` im Kampf **geheim**; lesbar war erst die
Probe nach dem Kampf. 6.6.2.1 zeichnete deshalb nur eine Säule am Ende
(Beta-Test: „ich habe die ganze Zeit gekämpft“). Den Zuwachs je Sekunde
kann Lua mit geheimen Werten nicht rechnen. Seit 6.6.2.3 merkt
`DM.Sample` den Wert **so, wie er kommt** (auch geheim, Schlüssel: die
offene GUID, sonst bei `isLocalPlayer` die eigene), und `DM.Cumulative`
zeichnet die **Summe über den Kampf** als senkrechte Balken des Spiels
(`SetMinMaxValues(0, letzte Summe)` / `SetValue` nehmen geheime Werte,
wie beim Lebensbalken) – steil heißt viel, flach heißt nichts; im
Vergleich eine zweite, schmale Säule je Abschnitt im selben Maßstab.
Sind alle Proben offen (anderer Client, nach einem Patch), bleibt es bei
Schaden je Sekunde (`DM.Rates`). Nebenbei: in der Aufschlüsselung
stehen geheime Werte nirgends mehr in `a and b or c` – ausdrücklich
verzweigt. Hinweis: „Aktuell“ und der Verlauf gelten dem **letzten**
Kampf; wer zwischen zwei Gegnern kurz aus dem Kampf ist, beginnt einen
neuen.

**Gilde & Communitys, Liste links** (gemessen): die Einträge
(`communities-nav-button-*`, grün/blau) werden kleine Kacheln, der
gewählte (Bild „pressed“/„select“ gezeigt, je Durchlauf neu bestimmt,
`W.NavEntry`) mit Rand im Akzent; das Wappen im Eintrag
(`communities-guildbanner-*`) bleibt. Grund der Liste (Bild 593918) und
Goldranken (`FilligreeOverlay`) weg. Das **Gildenwappen oben links**
(`PortraitOverlay`) ist wieder da – 6.6.2.2 hatte es ausgeblendet, der
Beta-Test wollte es zurück.

**Weicher Rand ums Modell, zweite Fassung:** 6.6.2.1 legte den Verlauf
an die Kanten des Trägers; das Bild endet oben und rechts aber vorher
(Beta-Test: „oben und rechts abgehakt“). Jetzt sitzt er an den Kanten
des **Bildes** – die Vereinigung aller `RaceBG`-Teile (`W.Bounds`),
gemessen bei jedem Durchlauf, solange das Fenster offen ist –, 60 px
breit. `/wcui fenster` über dem Charakterfenster nennt, wo er sitzt
(„am Bild …“ oder „am Träger“, wenn der Client die Lage nicht kennt).

**Dritte Fassung (6.6.2.4):** Der Bericht sagte „am Bild 0:0:397:464“ –
das ganze Modellfeld, also die richtige Stelle –, und im Spiel war
trotzdem keine Änderung zu sehen. Der Verlauf lag auf `BORDER/7`; die
Hintergrundbilder des Modellfelds liegen auf Ebenen darüber. Jetzt liegt
er auf `OVERLAY/7` (`W.SOFT_LAYER`, `W.SOFT_SUBLEVEL`), der obersten
Ebene des Modellfelds; das 3D-Modell zeichnet der Client über alle
Flächen seines Rahmens, es läuft also nicht mit aus. `/wcui fenster`
nennt zusätzlich die Ebene des Randes, ob er sichtbar ist und seine
Deckkraft („Rand-Ebene …“) sowie Bild und Ebene jeder Fläche am
Modellfeld („Darunter: …“) – bleibt der Rand unsichtbar, steht dort,
warum.

**Vierte Fassung (6.6.2.5) – Maske statt Verlauf:** Auch auf
`OVERLAY/7`, sichtbar, Deckkraft 1 (gemessen) änderte sich nichts. Die
Pixel der Screenshots erklären es: das Bild ist an seinen Rändern selbst
fast schwarz (Himmel), ein Verlauf nach `kachelFill` (fast schwarz)
ändert dort nichts. Hart wirkt die Kante gegen das, was daneben **heller**
ist – den Schein in der Klassenfarbe (`W.AddGlow`, 260 px über die ganze
Fensterbreite, also auch unter dem Modell) und die Werte rechts. Jetzt
laufen die Bilder selbst aus: eine eigene Maske (`media/ui/softmask.tga`,
128 × 128, innen voll, 22 px weich auf null, erzeugt von
`make_ui_media.py`) hängt per `AddMaskTexture` an jedem Bild des
Modellfelds (`W.SOFT_MASK`, `MaskAll`), gestreckt auf die Kanten des
Bildes (`W.Bounds`) – rund 70 px Auslauf. Darunter erscheint der Grund
des Fensters samt Schein. Bilder, die das Spiel später anlegt, bekommen
sie beim nächsten Durchlauf, jedes genau einmal. Das 3D-Modell ist keine
Textur und bleibt scharf. `/wcui fenster` nennt „Maske an N Bildern“
oder, wenn der Client keine Maske anlegt, genau das.

**Kategorien (6.6.2.7).** Beta-Test: „Allgemein, Primäre Eigenschaften
etc. stehen einfach nur in weiß da“. Die Kopfzeilen der Werte trugen den
Holzbalken des Spiels (`UI-Character-Info-Title`, ausgeblendet seit 6.4);
übrig blieb blanker Text. 6.6.2.7 legte ein dunkles Band mit Streifen
links darunter – im Beta-Test „sieht richtig scheiße aus“: ein Block, der
wie ein Loch im Fenster wirkt. Seit 6.6.2.8 eine **Zierlinie**
(`W.Header(f, beam)`): der Titel (`.Title` oder die einzige
Schriftzeile) mittig am Balken, 12 pt, `textBright`, so breit wie sein
Text; links und rechts je eine 1-px-Linie, die vom Titel nach außen
ausläuft (`UIKit.Highlight()`, 70 % am Titel, 0 am Rand, 10 px Abstand
zum Balkenende), am Titel je eine 5-px-Raute (`W.HEADER_GAP`,
`W.HEADER_INSET`, `W.HEADER_ALPHA`). Kein Grund, kein Block.
**Dritte Fassung (6.6.3.0**, Beta-Test: „noch etwas auffälliger, das ist
noch zu wenig“): Titel 14 pt mit Schatten; dahinter ein Lichthof
(`glow_wide`, gedehnt, Hervorhebung, 28 %, `W.HEADER_HALO`); je Seite
eine 7-px-Raute mit dunklem Kern, ein 3-px-Punkt und die Linie (95 % am
Titel) über einem 3-px-Schein (30 %). `W.FitHeader` prüft bei jedem
Durchlauf, ob Titel und Verzierung in den Balken passen: sonst 12 pt
(`W.HEADER_SIZE_SMALL`), und passt es dann noch nicht, gehen die Punkte –
„Primäre Eigenschaften“ ragte im Nachbau sonst bis in die Bildlaufleiste.
Erkannt in `HideByAtlas` am Atlas (`W.HEADER_ATLAS`) – jede Kopfzeile, die
ihn trägt, in jedem gestalteten Fenster. Der Text des Spiels bleibt (kein
`SetText` auf fremde Zeilen). `/wcui fenster` nennt „Kategorien: N (…)“.
**Ruf und Fertigkeiten** (6.6.2.9, gemessen mit `/wcui fenster`): ihre
Kopfzeilen sind Zeilen der Liste (`ReputationFrame.ScrollBox…`,
`SkillsFrame.ScrollBox…`) mit zweimal `common-button-list-collapseExpand`
als Grund und rechts `common-button-list-minus`/`-plus` zum Auf- und
Zuklappen. Der Grund geht (`W.HIDE_ATLAS`), dieselbe Zierlinie kommt
(`W.HEADER_ATLAS`), am **breitesten** der beiden Gründe; die rechte Linie
endet 6 px vor dem Zeichen (`W.HEADER_ICON`), das bleibt und grau wird
(`DESAT_ATLAS`). Unter der Maus eine helle Fläche (`HIGHLIGHT`), weil der
Grund, der das zeigte, weg ist. Die Währungsliste war beim Messen leer –
dieselbe Vorlage ist wahrscheinlich, aber ungeprüft. Unterüberschriften
(verschachtelte Ruf-Gruppen) stehen ebenfalls mittig; die Einrückung des
Spiels geht dabei verloren.

**Speicher und Takt der Fenster (6.6.2.6).** Beta-Test: „egal welches
Fenster ich öffne, der Speicher geht super schnell Richtung 40 MB, kleine
Ruckler, FPS von 90 auf 75“. Zwei Ursachen, beide in `W.Inner`:

- Der Takt lief alle 0,5 s **je offenem Fenster** und darin über **jedes
  je gestaltete Fenster**, auch geschlossene.
- Jeder Durchlauf legte für jeden Rahmen zwei Tabellen und für jede
  Fläche eine Funktion an (`pcall(function() return { f:GetRegions() }
  end)`). Gemessen im Prüflauf (85 Rahmen, 595 Flächen, 20 Durchläufe):
  **11 978 KB** Müll – der Sammler räumt ihn in Rucken weg.

Jetzt:

- `W.Regions(f, key, depth)` / `W.Children(f, key, depth)` liefern eine
  **wiederverwendete** Liste je Durchlauf (`key`) und Tiefe; Prüfungen
  sind feste Funktionen (`pcall(IsTexture, r)` legt nichts an). Derselbe
  Prüflauf: **5,4 KB**. `load_test.lua` hält die Grenze (64 KB).
- `W.Inner` fasst nur **offene** Fenster an (`W.Open`).
- **Ein** Takt für alle (`W.Tick`): alle 0,3 s für 1,5 s nach dem Öffnen
  und nach jedem Klick (`GLOBAL_MOUSE_UP`, `W.Wake`), sonst alle 2 s
  (`W.TICK_FAST`, `W.TICK_SLOW`, `W.FAST_FOR`).

Regel für jeden Durchlauf, der wiederholt läuft: keine Tabelle und keine
Funktion je Rahmen oder Fläche. Wer eine Liste braucht, nimmt
`W.Regions`/`W.Children` mit eigenem `key`; wer eine Liste über einen
Aufruf hinaus behalten will, kopiert sie.

**Charakterfenster, Neukonzept (6.6.4.0).** Beta-Test: kein graues
Standardfenster über einem Bild mehr, sondern *ein* System – dunkle
neutrale Basis + Szene der Klasse + Klassenfarbe als einziger Akzent +
3D-Figur als Mittelpunkt + klare Hierarchie (Figur > Szene > Identität >
Werte/Ausrüstung > Schmuck). Eigenes Modul `ui/character.lua`
(`WeintCodex.UICharacter`, `CS.Update` aus `W.Inner`), getrennt in sieben
Teile:

| Teil | Funktion | was es tut |
|---|---|---|
| Layout | `CS.Layout` | Kachel → `GameColors.showcaseBase` (sehr dunkles Anthrazit); graue Innenflächen (`Inset*`) Deckkraft 0; Schein der Klasse oben auf 30 %; rechts eine Glasebene (`showcaseGlass`, Deckkraft aus dem Thema) über dem rechten Bereich (`InsetRight`, sonst Bildlauf der Werte, sonst `CharacterStatsPane`) mit 44 px weicher linker Kante über dem Auslauf der Szene und einer feinen Linie im Akzent. Folgt dem Ein-/Ausklappen. |
| Szene | `CS.Scene`, `CS.KeepScene` | im Kasten des Modellbildes (`W.SoftenModel`, Maske von dort): Bild der Klasse `BACKGROUND/7`; Abdunklung des Spiels (RaceBG-Overlay) aus, wenn das Thema es sagt; Vignette `BORDER/1` (vier Verläufe); Ruhe hinter der Figur `BORDER/2` (dunkler Hof, **kein** Leuchten). |
| Thema | `CS.Theme` → `WeintCodex.ClassTheme` | `data/classthemes.lua`: `DEFAULT` + Eintrag je Klasse. Anleitung für neue Klassen im Kopf der Datei. |
| Akzent | `CS.Accent` | = `K.Highlight()` = Klassenfarbe (seit 6.6.3.1 der Akzent überall). Steht bewusst **nicht** im Thema: zweite Quelle derselben Farbe. |
| Ausrüstung | `CS.Slots` | Plätze aus `W.SkinSlots` (`W.SlotList`, `W.SlotBorder`): leer = schwarzer Rand, Symbol grau und gedämpft; belegt = Rand im Akzent 45 %, Qualitätsrand des Spiels bleibt; Maus = Akzent voll (`HookScript`). |
| Information | `CS.Header`, `CS.Info` | Kopf „HOLY LARENA / PRIESTERIN · STUFE 13 / Linie im Akzent“ über dem Modell, über der Figur (Ebene); Titel und `CharacterLevelText` des Spiels Deckkraft 0, solange er zu sehen ist (auf anderen Reitern zurück). Namen der Werte `textMuted` statt Gold; Zahlen, Kategorien (`W.Header`) und Bildlauf bleiben. |
| Licht | `CS.Light`, `CS.KeepLight` | Licht der ModelScene in den Farben des Bildes (nur nach Zurücksetzen neu), Schatten unter den Füßen, darüber Dunst und Lichthauch – nur solange die Plätze höher liegen. Der warme Schein hinter der Figur aus 6.6.3.6 ist weg („keine künstlichen Glows“). |

Nicht angefasst: Figur/Kamera, Plätze und ihre Funktion, die Werte des
Spiels (keine eigene Werteanzeige, keine Reiter „Allgemein/Attribute/
Waffen“), Reiter rechts, Knöpfe. Aus `ui/windows.lua` herausgezogen: Kopf-
zeile, Klassenbild und Einbettung (6.6.3.5/6.6.3.6, jetzt Teile oben);
dort bleibt der allgemeine weiche Rand (`W.SoftenModel`). Der Durchlauf
legt nichts an (`load_test.lua`: 20 Läufe < 1 KB). `/wcui fenster` nennt
Thema, Szene, Basis/Glas, Kopfzeile, Plätze, Licht und Ebenen.

**Polishing (6.6.4.1).** Beta-Test: graue Fläche oben rechts, Name/Stufe
doppelt. Der Schein der Klasse oben ist aus (`CS.TOP_GLOW = 0` – weiß beim
Priester = grau); Glas leichter (0.62) mit 80 px Kante; rechte Vignette der
Szene breiter (34 %); Akzentlinie am Glas 22 %. Die Stufenzeile des Spiels
wird am **Inhalt** gefunden (`CS.FindDuplicate`: Schriftzeile im Reiter
Charakter mit Stufe und Klasse, höchstens 20 Durchläufe lang gesucht), sie
und die großen Bilder ihres Trägers (≥ 60×14) gehen auf Deckkraft 0, solange
der Kopfbereich zu sehen ist. `/wcui fenster`: „Doppelte Stufenzeile: …“.

**Review nach Screenshot (6.6.4.2).** Gemessen an Screenshot und
`/wcui fenster` von 6.6.4.1: (1) „Holy Larena“ stand doppelt – der Titel
wurde nur unter `TitleContainer.TitleText` gesucht; `CS.Title` sucht jetzt
wie `StyleTitle` (auch `.TitleText`, `<Name>TitleText`), und `CS.KeepHeader`
hält alles Ersetzte in jedem Durchlauf auf Deckkraft 0, solange der Kopf zu
sehen ist. (2) Die graue Fläche oben rechts war der Schein der Klasse
(Pixel: neutralgrau 99 oben, bis 260 px auslaufend = `windowGlow` weiß 40 %
über 260 px) – trotz Deckkraft 0; jetzt versteckt und je Durchlauf
nachgezogen, `/wcui fenster` nennt „Schein oben“. (3) Das Glas hing am
unsichtbaren `CharacterStatsPane` („eingeklappt“) und wurde nie gezeichnet;
`CS.RIGHT_PANES` nimmt den ersten sichtbaren Kandidaten
(`CharacterStatsPaneScrollBox`) und reicht von unter dem Titelbalken
(`CS.GLASS_TOP`) bis unter die Werte. Kopfzeile 3 px höher/enger (lag in der
Reihe der Zoomknöpfe).

**Diagnose „SPIELER GEGEN SPIELER“ (6.6.4.3).** Die Kopfzeile
(`CS.head.name`, unsere Zeile) las den Namen aus dem **Fenstertitel** des
Spiels (`CS.Title(CharacterFrame)`). Den setzt das Spiel je Reiter; vom
PvP-Reiter zurück stand beim `OnShow` der Kopfzeile noch „Spieler gegen
Spieler“ darin. Jetzt: `UnitPVPName("player")` (was der Reiter Charakter
selbst zeigt), sonst `UnitName`; der Fenstertitel wird nur noch
ausgeblendet, nie gelesen. Dazu zwei zu breite Stellen: `CS.FindDuplicate`
blendete neben der Stufenzeile alle Bilder ab 60×14 ihres Trägers aus
(geraten, entfernt), und beim Verlassen des Reiters ging alles Ersetzte
pauschal auf Deckkraft 1 – jetzt auf die Deckkraft von vorher (`h.orig`),
damit vom Fensterstil Ausgeblendetes aus bleibt. `/wcui fenster` nennt
„Ersetzt: <Name> „<Text>“, …“.

**Jäger (6.6.4.4).** Zweite Klasse über dasselbe Gerüst, ohne eine Zeile
in `ui/character.lua`: Bild `media/classes/hunter.blp` (`make_artwork.py
classes`, Original 1496×1051 **quer**, Datei 1024×1024) und
`ClassArtworks.HUNTER` (`focusX = 0.44`: das Modellfeld zeigt ~60 % der
Breite, volle Höhe – Tor, Banner, beide Wölfe), Thema `ClassThemes.HUNTER`
mit denselben Tiefenwerten wie der Priester und eigenem Licht (Umgebung
leicht grün, Hauptlicht warmes Sonnenlicht, Hauch 3,5 % grünlich). Das
Grün des Akzents kommt aus dem Spiel (`RAID_CLASS_COLORS.HUNTER`) wie
jede Klassenfarbe; `load_test.lua` prüft, dass Basis und Glas mit dem
Jäger-Akzent neutral bleiben und das Priester-Thema unverändert ist.

**Krieger, Druide, Magier, Schurke, Hexenmeister, Paladin, Schamane (6.6.4.5).** Wie der
Jäger: je ein Bild (Querformat 1496×1051 → `media/classes/<klasse>.blp`,
1024×512 seit 6.29.7.0, 256 KB; geladen wird nur das der eigenen Klasse), ein Eintrag
in `ClassArtworks` mit `focusX` auf das Motiv der Mitte (Thron 0.54,
Geweihtor 0.56, Sphäre 0.55, Treppe 0.55, Portal 0.60, Altar 0.60,
Steintor 0.59) und ein Thema mit
den Tiefenwerten des Priesters und Licht nach dem Bild. Keine Zeile in
`ui/character.lua`. Damit haben alle neun Klassen eine Szene
(`data_test.lua` prüft das); DEFAULT bleibt der Rückfall für eine Klasse,
die das Spiel neu bringt. Bekannte Reibung: die Klassenfarben von Druide
(Orange, Szene grün) und Paladin (Rosa, Szene gold/blau) kommen aus dem
Spiel – der Akzent bleibt trotzdem die Klassenfarbe.

Die beiden folgenden Abschnitte sind die Vorgeschichte (6.6.3.5/6.6.3.6).

**Klassenbild und Kopfzeile im Charakterfenster (6.6.3.5).** Beta-Test
mit einem gemalten Entwurf: „atmosphärischer als das, was ich bisher
habe“. Übernommen sind die zwei Teile, die zur Linie der übrigen Fenster
passen; der goldene Metallrahmen und Reiter statt Kategorien bewusst
nicht (zweite Zierfarbe neben dem Akzent, eigene Werteanzeige).

- *Klassenbild*: eigenes Material wie die Dungeonbilder, ein Eintrag je
  Klasse in `WeintCodex.ClassArtworks` (`data/artwork.lua`, Zugriff
  `WeintCodex.Art.Class(token)`; `data_test.lua` prüft Klasse und
  Datei). `W.SoftenModel` legt es einmal je Modellfeld an: Ebene
  `BACKGROUND/7` über den vier Hintergrundteilen des Spiels
  (`BACKGROUND/0`, gemessen), unter dessen Abdunklung
  (`UI-Character-Info-RaceBG-Overlay`, `BORDER/0`), im Kasten des
  Bildes und mit **derselben Maske** – es läuft also genauso weich aus.
  Ausschnitt über `WeintCodex.CoverCoords` mit den Maßen des Originals,
  nur wenn sich die Lage ändert. Die Datei ist 1024x512 (senkrecht
  gestaucht, Zweierpotenz), 256 KB, geladen nur die eigene Klasse
  (`make_artwork.py classes <ordner>`). Ohne Eintrag: nichts, wie
  bisher; `/wcui fenster` nennt „Klassenbild: …“ oder „keines für …“.
  Hängt an „Stimmung statt Schwarz“.
- *Kopfzeile* (`W.CharacterHeader`): der Titel des Spiels (Name) in
  16 pt; darunter unsere Zeile „PRIESTERIN · STUFE 13“ (`W.CharacterLine`,
  versal, gesperrt, Akzent) mit Raute und zwei auslaufenden Linien. Sie
  hängt an `PaperDollFrame`, verschwindet also auf den anderen Reitern,
  und fragt Klasse und Stufe beim Zeigen und bei `PLAYER_LEVEL_UP` –
  nicht im Durchlauf. Unbekanntes bleibt weg (nur „STUFE 13“, oder gar
  keine Zeile).

**Einbettung der Figur (6.6.3.6).** Beta-Test (Screenshot mit dem
Priesterbild): die Figur hell und neutral von vorn beleuchtet vor einem
dunklen, warmen Raum – „wie auf das Bild gesetzt“. Vorgabe: Bild
unverändert, keine neuen Dateien, Aufbau des Fensters bleibt.
`W.EmbedModel` (einmal je Modellfeld, nur mit `light` am Klassenbild in
`data/artwork.lua` – die Werte gehören zum Bild, nicht zur Palette):

- *Licht der Szene*: `SetLightAmbientColor`/`SetLightDiffuseColor` an der
  ModelScene (der Träger selbst oder `CharacterModelScene`). Richtung
  bleibt die des Spiels – echtes Randlicht kann der Client nicht.
  `W.KeepEmbed` vergleicht in jedem Durchlauf mit `GetLightAmbientColor`
  und setzt nur nach einem Zurücksetzen (ohne Getter: jedes Mal, billig
  und ohne Tabellen).
- *Gegenlicht*: `halo` additiv, warm, `BORDER/2` (über der Abdunklung des
  Spiels), auf 40 % Höhe hinter der Figur. *Kontaktschatten*: `halo`
  schwarz, `BORDER/3`, auf Höhe der Füße (9 % über der Unterkante,
  gemessen bei Standardkamera). Beide mit der Maske des Bildes.
- *Über der Figur*: ein eigener Rahmen eine Ebene über dem Modell mit
  eigener Maske – Dunst am Boden (unterstes Sechstel) und ein additiver
  Hauch der Lichtfarbe. Nur solange die Ausrüstungsplätze
  (`W.SLOT_NAMES`) höher liegen, sonst weggelassen – der Dunst dürfte die
  Waffenplätze nicht verdunkeln.
- `/wcui fenster`: „Einbettung: Licht an der Szene (N× gesetzt), Schicht
  über der Figur auf L (Modell M, Plätze P)“. Wächst N bei offenem
  Fenster ständig, fehlt der Getter oder das Spiel setzt zurück.
- Kopfzeile: die Figur lag über ihr (ein Stab verdeckte das zweite E von
  „PRIESTERIN“); `W.KeepHeaderLevel` hält sie über `CharacterModelScene`.

**Höhe der Questliste (6.6.3.4).** Beta-Test: „der Questbereich ragt bis
ganz nach unten – kann man den nicht auf eine Höchstgröße einstellen und
ggf. darin scrollen?“. Die Liste ist die des Spiels; ihre Höhe ist die
Einstellung „Höhe“ der Zielverfolgung im Bearbeitungsmodus, und was nicht
passt, blendet das Spiel aus. Die Einrichtung setzt sie jetzt
(`K.GAME_LAYOUT` „tracker“, `display = { Height = K.TrackerHeight }`):
Bildschirmhöhe − 305 (Platz unter der Karte) − `K.TRACKER_BOTTOM` (300,
über dem Tooltip-Platz), auf den Regler begrenzt (`clamp`,
`ES.RawValue(..., clamp)`; `display`-Werte dürfen Funktionen sein).
**Scrollen: nein.** Die Liste trägt die Knöpfe der Questgegenstände –
geschützte Knöpfe, die ein Addon im Kampf nicht verschieben darf; eine
Liste in einem Bildlauf verschöbe sie. Wer die Höhe sofort will, ohne neue
Einrichtung (die setzt auch Chat und Einstellungen neu): Bearbeitungsmodus
→ Zielverfolgung → „Höhe“.

**Dialoge (6.6.3.4).** Beta-Test: „19 Sekunden bis zum Verlassen“ soll
auch gestaltet werden. Gemessen: Rahmen und Grund in `StaticPopup1.BG`
(`UI-DiamondDialogBox-Border`, `UI-DialogBox-Background-Dark`), rote
Knöpfe als Bilddateien an `StaticPopup1Button1/2`. `W.SkinPopup` für
`W.POPUPS` (`StaticPopup1`–`4`), einmal je Dialog beim Anwenden: `.BG`
weg (nicht die eigenen Bilder des Dialogs – das Warnzeichen bleibt),
Kachel ohne Schatten, der Schein der Klasse **über die ganze Höhe** (die
260 px des Fensterscheins ragten unten hinaus), Knöpfe über
`SkinPanelButton(b, true)` – mit `true` gehen auch die Zustandsbilder
(normal, gedrückt, gesperrt). Über diese Dialoge laufen geschützte
Bestätigungen (Gegenstand zerstören, Einladung, Geist freilassen,
Verlassen): geändert werden nur Bilder – kein Skript, kein Feld am
Dialog, nichts an `StaticPopupDialogs`.

**Sammlung (6.6.3.3).** Beta-Test: „auch Accountsammlung soll ein
Redesign bekommen“. Gemessen: außen Metallrahmen (`NineSlice`), Porträt,
`TopTileStreaks`, Marmor am Fenster (Bild 374155) – `CollectionsJournal`
in `W.WINDOWS` nimmt das mit der Kachel. Innen, unter den Vorlagen
(`WardrobeCollectionFrame.ItemsCollectionFrame`): Leder (Bild 374154),
Kachelmuster, Schatten und Ecken (`collections-background-*`, in
`W.HIDE_ATLAS`). Teilfenster ohne globalen Namen stehen als Pfad in
`W.OWN_BG_PATHS` (`W.Resolve`); `W.OwnBackground` blendet ihre eigenen
Bilder aus und legt eine Innenfläche darunter (`SkinInset`), einmal je
Fläche. Gemessen 05.10.2026 (`/wcui fenster` auf „Vorlagen“): der
Seitenreiter rechts ist gestaltet; der Reiter „Gegenstände“
(`WardrobeCollectionFrameTab1`) trug noch `uiframe-activetab-*` – seit
6.10.4.2 flach über `W.SkinTab` (`LF.TABS` in `ui/calm.lua`, gewählt nach
`WardrobeCollectionFrame.selectedTab`).

**Spielmenü (6.6.3.3).** Beta-Test: „Redesign soll auch im Optionsmenü
Einheit finden“. Gemessen mit `/wcui fenster`: rote Knöpfe
(`128-RedButton-Left/Right/Highlight`, `_128-RedButton-Center` – mit
Unterstrich), Rahmen und Kopf aus `UI-Frame-DiamondMetal-*`, ein Grund am
Rahmen (Bild 131071). `GameMenuFrame` steht in `W.WINDOWS`; `Border` und
`Header` gehen über `W.EXTRA_DECOR`, die Atlanten über `W.HIDE_ATLAS`.
Die Kachel hat **keinen** Schatten nach außen (`W.NO_SHADOW`): das Menü
ordnet seine Knöpfe selbst an und richtet seine Größe danach – ein Bild
über dem Rand soll dabei nicht mitgerechnet werden können. Aus demselben
Grund liegt der Taktgeber jedes Fensters seit 6.6.3.3 genau auf dem
Fenster und trägt `ignoreInLayout`. Der Titel (`Header.Text`) rückt in
die Kachel (`StyleTitle`). Knöpfe: wo `HideByAtlas` einen roten Knopf
findet, macht `W.SkinPanelButton` ihn flach. Über das Menü laufen
Ausloggen, Beenden und der Bearbeitungsmodus – geändert werden nur
Bilder, kein Skript und kein Feld am Menü.

**Mitgliederliste bleibt (6.6.3.3).** Beta-Test: „die Mitgliederliste ist
etwas verdunkelt, das kann gern wieder im Normalzustand sein“.
`SkinInsets` ersetzte auch dort den Grund der Innenfläche des Spiels
(`Bg`, `NineSlice`) durch eine eigene Fläche (`surface1`, 45 %).
`W.INSET_KEEP = { "MemberList" }` nimmt sie aus; Liste und Chat bleiben
gestaltet. Grau stehen weiterhin die Mitglieder, die nicht online sind –
das färbt das Spiel so.

**Weicher Rand um die Karte (6.6.3.1).** Beta-Test: „Alles, was das
Spiel mitbringt und nicht geändert wird, soll genauso weich gezeichnet
werden wie beim Charakterfenster“. Die Karte ist – anders als das
Modellbild – hell; deshalb keine Maske auf ihren Kacheln, sondern
`W.SoftOverlay(window, area, level)`: ein eigener Rahmen über dem
Kartenausschnitt (`ScrollContainer`) mit vier Verläufen in `bgDark`
(48 px, `W.SOFT_OVERLAY`), die nach innen ausblenden. An den Kartenbildern
ändert sich nichts (die Weltkarte ist empfindlich, 6.6.0.1), neue Kacheln
beim Zoomen sind von selbst mit drin, die Maus geht durch. Ebene
(`W.MapOverlayLevel`): direkt unter dem niedrigsten Knopf der Karte
(`overlayFrames` des Spiels), wenn der über der Karte liegt, sonst 100
über ihr – `/wcui fenster` nennt „Weicher Rand (Karte): Ebene …, Karte …,
Knöpfe ab …“. Marken am Rand verblassen mit. Nebenbei: der Knopf der
Seitenleiste (`SidePanelToggle`) trug noch `MapCornerShadow-Right`.

**Zweite Fassung (6.6.3.2), Maske statt Verlauf.** Beta-Test: „immer
noch nicht nach außen weichgezeichnet“. Gemessen am Screenshot: rechts
und unten lief der Verlauf, oben aber liegt über dem Fenster der helle
Schein der Klassenfarbe – dunkler Kartenrand neben hellem Kopf ist
wieder eine Kante (dieselbe Falle wie 6.6.2.4 beim Modellbild). Jetzt
wie dort: die großen Bilder der Karte (≥ 128 × 128, `W.MAP_TILE_MIN`:
Kacheln, erkundete Gebiete) am Inhalt (`ScrollContainer.Child`) und in
seinen Ebenen bekommen `media/ui/softmask` (`W.SoftMap`, `MaskTiles`),
eine Maske je Rahmen, die am **Ausschnitt** sitzt – beim Ziehen und
Zoomen läuft die Karte unter ihr durch; neue Kacheln bekommen sie beim
nächsten Durchlauf, jede einmal. Marken sind kleiner und bleiben scharf.
Der dunkle Verlauf geht aus; er bleibt nur, wo der Client keine Masken
anlegt. `/wcui fenster`: „Maske an N Bildern, darunter M Bilder am
Ausschnitt“ – steht bei M etwas, liegt unter der Karte noch eine Fläche
des Spiels, in die sie ausläuft.

**Alles in Klassenfarbe (6.6.3.1).** Beta-Test: „das komplette Design
immer auf die Klasse basierend – teils ist das ja schon, aber das sollte
überall komplett sein“. Der Akzent **ist** jetzt die Klassenfarbe:
`WeintCodex.SetAccent(r, g, b)` in `core/ui.lua` schreibt jeden Ton, der
aus dem Violett abgeleitet ist, an Ort und Stelle um – gefunden nach
**Wert** beim Laden (`WeintCodex.AccentSlots`: Grund, hell, gedämpft,
tief, Kartenkopf; in `Colors` **und** `GameColors`, Deckkraft bleibt).
Weil die Tabellen dieselben bleiben, sieht jede Stelle die neue Farbe:
WeintCodex-Fenster, Einstellungen, Knöpfe (primär mit dunkler Schrift –
lesbar auch auf Weiß oder Gelb), Reiter, Überschriften, Zauber- und
Erfahrungsbalken (`cast`, `xpBar`), Zielring und -leuchten, Texte.
Gesetzt beim Laden der Datei (`WeintCodex.ApplyClassAccent`, die Klasse
kennt der Client dann schon) und noch einmal bei `PLAYER_LOGIN`
(`UIKit.ResetHighlight`), dann mit der Einstellung
(`general.highlight = "accent"` → exakt das alte Violett). Farbcodes in
Texten: `WeintCodex.AC` statt `|cff7C6CFF`; die Changelog-Daten behalten
`|cff7C6CFF` (Stilregel, `release_notes.py`) und werden beim Zeigen
umgefärbt. `UIKit.Highlight()` ist seitdem schlicht der Akzent.
Bleibt, wie es ist: Grün, Rot, Gold, Blau (Bedeutung) und die Farben der
Spielwelt, die nicht aus dem Akzent kommen. Bekannte Kosten: bei Jäger
und Mönch liegt der Akzent nahe am Erfolgsgrün, beim Todesritter nahe am
Fehlerrot, beim Druiden nahe am Warn-Gold, beim Schamanen nahe am
Hinweis-Blau; bei Priestern ist er weiß und hebt sich von normalem Text
kaum ab.

**Rahmen in Klassenfarbe** (6.6.2.3, Beta-Test: „statt der lila Rahmen
überall lieber Rahmen in der Farbe der Klasse“): `UIKit.Highlight()`
liefert die Klassenfarbe des Charakters (`RAID_CLASS_COLORS`, vom
Spiel) oder – mit `general.highlight = "accent"` („Rahmen und
Hervorhebungen“ unter Allgemein) – den Akzent. Es gilt für Rahmen und
Hervorhebungen, die „gewählt“ oder „das bist du“ sagen: gewählte Reiter
und Einträge in den Fenstern des Spiels, Zielleuchten und Zielrahmen der
Plaketten, der gedrückte/blinkende Aktionsknopf, die offene Tasche, der
Strich unter dem aktiven Chatreiter, die eigene Zeile und die Reiter der
Schadensanzeige, die Belegung in der Zaubertafel der Klickzauber, Rahmen
und Mittellinien im Gestaltungsmodus. **Nicht**: das WeintCodex-Fenster
und das Einstellungsfenster, Texte, Fortschritt (Zauber- und
Erfahrungsbalken), der Questpfeil – dort bleibt der Akzent. Die Farbe
wird beim Bauen gesetzt, ein Wechsel gilt nach dem Neuladen. Priester:
die Klassenfarbe ist Weiß – das Zielleuchten ähnelt dann dem (schwächeren)
Leuchten unter der Maus.

## Designsprache der Fenster *(6.7.0.0, `ui/style.lua`)*

Beta-Test: alle von WeintCodex gestalteten Fenster des Spiels sollen
„eindeutig nach WeintCodex aussehen“, das Charakterfenster ist die
Referenz für Qualität, aber **nicht** die Vorlage für jedes Layout.
Blizzard-Komponenten bleiben (Listen, Bildlauf, Knöpfe, Tooltips,
Navigation); gestaltet wird, was sie umgibt.

**Rangfolge** (jede Entscheidung wird daran gemessen): 1. Information –
2. Interaktion – 3. Orientierung – 4. Atmosphäre – 5. Dekoration.
Keine Information verschwindet, weil sie nicht ins Design passt; nichts
Dekoratives liegt hinter Text.

### Bestand vor dem Umbau

Gemeinsam war schon da, aber verstreut: die Kachel (`K.Kachel`),
Zierlinie der Kopfzeilen (`W.Header` mit `W.Diamond`/`W.Fade`), flache
Balken (`FlatBar`), weiche Ränder (`W.SoftOverlay`), Zustände (Rand im
Akzent an Reitern und Einträgen), die Basis des Charakterfensters
(`GameColors.showcaseBase`/`showcaseGlass`) und derselbe Verlauf dreimal
(`CS.Gradient`, `W.Fade`, `OverlayEdge`). Der Ruf lief bis 6.6.4.5 durch
genau diese allgemeinen Schritte: Kopfzeilen mittig mit Lichthof in der
Klassenfarbe (Einrückung verloren), Bahn `plateBg`, keine sichtbare
Auswahl (die Streifen des Spiels hinter Zeilen sind seit 6.4 weg), die
Detailansicht ungestaltet.

### Bausteine (`WeintCodex.UIStyle`, `ui/style.lua`)

Geladen direkt nach `ui/kit.lua`. `S.own` ist die Tabelle der eigenen
Flächen (`W.own` ist dieselbe); `W.Diamond`, `W.Fade` und
`UICharacter.Gradient` sind seit 6.7.0.0 `S.Diamond`, `S.Fade`,
`S.Gradient`.

| Baustein | Was |
|---|---|
| `S.Accent(kind)` | `"class"` → Klassenfarbe (`K.Highlight`), `"frame"` → `GameColors.frameAccent` |
| `S.SCOPES`, `S.Scope`, `S.ScopeOf`, `S.Register` | Stil je Rahmen des Spiels (globaler Name → Stil) |
| `S.Gradient`, `S.Fade`, `S.Diamond` | Verlauf, auslaufende Linie, Raute |
| `S.Divider` / `S.PlaceDivider` | Trennlinie, in der Mitte voll, zu beiden Enden auslaufend |
| `S.SoftPanel` | dunkle Fläche mit weichem Rand (`media/ui/softmask` als Neunteiler, 22 px) |
| `S.Vignette` | Randabdunklung, vier Verläufe nach innen |
| `S.TopLight` | Hauch des Akzents von oben |
| `S.Panel` | eigenständige Tafel (Kachel in `showcaseBase`) |
| `S.Hover` | hellere Fläche unter der Maus (Ebene `HIGHLIGHT`) |
| `S.Selection` / `S.SetSelected` | Auswahl: 2-px-Strich links + Hauch, malt nur bei Wechsel |
| `S.BarFinish` | Schatten und Lichtkante an der Füllung eines Balkens des Spiels |
| `S.Title` | Größe, Farbe, Schatten einer fremden Zeile (kein `SetText`) |

**Stile.** Ein Stil gilt für einen Rahmen und alles darunter:
`W.HideByAtlas(f, depth, sc)` reicht ihn beim Abstieg weiter, ein Kind
mit eigenem Stil überschreibt ihn. Ohne Stil verhält sich alles wie bis
6.6.4.5.

- `S.SHOWCASE` – Charakter: Klassenfarbe, Kopfzeilen mittig mit Lichthof
  (`W.Header`). Unverändert.
- `S.CALM` – informationslastige Fenster, die **nicht** der Klasse gehören:
  Gold, Kopfzeilen als Zeile der Liste (`W.ListHeader`), Balkenbahn
  `barTrack`, weicher Balkenrand (`barEdge`). Zurzeit in keinem Gebrauch.
- `S.CHARACTER_INFO` *(6.7.0.1)* – dasselbe für die Informations-Reiter
  des Charakterfensters (Ruf): **Klassenfarbe** statt Gold.

**Zwei Akzente – eine Ausnahme von „ein Akzent“.** Der Beta-Test will
für allgemeine Fenster ein gedämpftes warmes Gold und die Klassenfarbe
für alles, was zum Charakter gehört. `GameColors.frameAccent` (C1A470)
ist deshalb ein zweiter Akzent. Regel, damit daraus nicht wird, was die
MoP-Fassung beendet hat („Bernstein trägt Bedeutung, Lila trägt
Licht“): **ein Bereich trägt genau einen der beiden**, und welcher,
sagt sein Stil. Gold ist keine Ableitung des Violetts – `SetAccent`
rechnet es nicht um (`load_test.lua` prüft das mit der Jägerfarbe).
Status­farben (grün/rot/gold/blau) bleiben, was sie sind; `C.gold`
(F0A63A) ist eine Zustandsfarbe und nicht dieser Akzent.
6.7.0.0 gab dem Ruf Gold; der Screenshot zeigte die erwartete Reibung
(Reiter und Titel in Klassenfarbe, Inhalt gold), und der Beta-Test
entschied: **Ruf gehört zum Charakterfenster → Klassenfarbe**. Gold
bleibt Blizzard-eigenen Teilen (gelbe Häkchen-Beschriftungen, Pfeil am
Ausklappknopf, gelbe Füllung „Neutral“) – die sind Darstellung des
Spiels und bleiben.

### Der Ruf (`ui/reputation.lua`, Stil `S.CHARACTER_INFO`)

Aufgerufen aus `W.Inner` im Zweig des Charakterfensters, nach
`CS.Update`. Nur wenn `ReputationFrame` sichtbar ist. Leitbild
(Beta-Test 6.7.0.1): *Character = Szene + Figur + Klassenfarbe; Ruf =
Information + dezente Atmosphäre + Klassenfarbe* – kein kleines
Charakterfenster.

**Gemessen (6.7.0.0, `/wcui fenster` im Beta-Client):** Zeilen unter
`ReputationFrame.ScrollBox.ScrollTarget` mit `.Content` (11 Zeilen,
3 Kopfzeilen, 11 Namen gefunden); Auswahl über die Detailansicht
funktioniert; Detailansicht `ReputationFrame.ReputationDetailFrame`,
im Fenster, Titel `.Title`, vom Dialograhmen nichts mehr sichtbar.
**0 Balken** gefunden: `Content.ReputationBar` ist in diesem Client
**kein Statusbalken**, seine Füllung ist das Bild
`common-stat-bar-white`. Und an jeder Zeile liegt die Hervorhebung des
Spiels, `Content.BackgroundHighlight` mit
`charactercreate-customize-dropdown-linemouseover-side/-middle`
(braun-gold, bei Maus und Auswahl).

- **Flächen** *(6.7.0.1, „zu schwarz und flach“)*: 6.7.0.0 legte unter
  die Liste einen **dunkleren** Grund – Schwarz neben Schwarz, harte
  Kästen. Jetzt sind Bereiche eine Stufe **heller** als die Basis:
  `GameColors.surfaceRaised` (0.068/0.070/0.082 zu 75 % über
  `showcaseBase`), weicher Rand (`S.SoftPanel`, Neunteiler, 22 px) und
  oben eine Lichtkante (weiß 7 %, zu beiden Seiten auslaufend,
  `S.PlaceTop`) – `RP.Surface`. Unter Liste **und** Bildlaufleiste
  (`ScrollBox` bis `ScrollBar`, 8 px darüber hinaus).
- **Atmosphäre**: auf dem **Charakterfenster selbst**
  (`BACKGROUND -6/-5/-4`) – unter allem, was das Spiel zeichnet, also nie
  über Titel, Knöpfen oder Text. Vignette 35 % / 48 px, Licht von oben
  **neutral** (`atmosLight`, weiß 3,5 % / 140 px – keine Farbe, die
  Klassenfarbe gehört nur Akzenten). Ein- und ausgeblendet mit dem
  Reiter (`HookScript` `OnShow`/`OnHide`, dazu jeder Durchlauf).
- **Gruppen**: `W.ListHeader` statt `W.Header`. Der Text bleibt, **wo
  das Spiel ihn hinsetzt** (kein `ClearAllPoints`, nur linksbündig,
  13 pt, `textBright`, Schatten) – die Einrückung verschachtelter
  Gruppen bleibt. Hinter dem Text Raute und Linie in der Klassenfarbe
  (55 %), bis vor das Zeichen zum Auf- und Zuklappen. Kein Lichthof.
- **Balken**: gefunden über den Schlüssel (`Content.ReputationBar`, jede
  Art Rahmen), Füllung `RP.BarFill` (Textur eines Statusbalkens, sonst
  das Bild `common-stat-bar-white`). Bahn `barTrack` (dunkler als die
  Fläche), Rand schwarz 50 % statt 100 %, an der Füllung
  (`S.BarFinish(bar, fill)`) unten Schatten 30 %, oben die Lichtkante
  aller Balken. Farbe, Textur und Text der Stufe bleiben die des Spiels.
- **Maus**: die Hervorhebung **des Spiels** wird entsättigt und in der
  Klassenfarbe getönt (`S.Tint`, 55 %) – wann sie erscheint, bestimmt
  weiter das Spiel. Geprüft wird jeden Durchlauf, gesetzt nur bei
  Abweichung. Eine eigene Mausfläche (`S.Hover`) nur an Zeilen ohne
  sie; Kopfzeilen haben ihre eigene.
- **Auswahl** – der stärkste Akzent: gewählt ist die Zeile, deren Name
  rechts in der Detailansicht steht; ist sie zu, ist **keine** markiert.
  2-px-Strich in der Klassenfarbe links, dahinter ein Schein (16 % →
  0), dazu die getönte Hervorhebung des Spiels.
- **Detailansicht**: der Dialograhmen (`Border`, `NineSlice`, `Bg`,
  `Background`) weg. **Im Fenster** dieselbe Fläche wie die Liste
  (`RP.Surface`, 4 px über den Rand) – ein Bereich derselben Oberfläche,
  kein zweiter schwarzer Kasten –, oben eine feine Kante in der
  Klassenfarbe (55 %, 10 px vom Rand). Frei am Bildschirm (anderer
  Client) eine deckende Tafel (`S.Panel`) samt `HideByAtlas`/`Grey`.
  Titel 14 pt. Die Trennlinie unter dem Titel (6.7.0.0) ist weg – sie
  lag zu nah an der Stufe darunter. Beschreibung, Häkchen, Knöpfe
  unverändert.
- **`/wcui fenster`** über dem Ruf: „Ruf (Stil ruhig, Klasse): Liste
  gefunden, N Zeilen (K Kopfzeilen, B mit Balken, M mit Namen)“, „Ruf,
  Balken: ‹Art›, Füllung Bild/Statusbalken/keine · Hervorhebungen des
  Spiels getönt: n“, „Ruf, gewählt: …“, „Ruf, Detailansicht: Fläche im
  Fenster / Tafel, frei, Titel …, Rahmen des Spiels: n Bilder noch
  sichtbar“.
- **Geprüft** (`load_test.lua`): Stil der Klasse, **kein Verlauf in
  Gold** im ganzen Ruf, Balken ohne Statusbalken gefunden und veredelt,
  Hervorhebung getönt und nicht verdoppelt, Auswahl folgt der
  Detailansicht, nichts ausgeblendet, kein `SetText`, Titel nicht
  verschoben, 20 Durchläufe unter 1 KB (gemessen 0,0 KB).

Im Spiel ungeprüft (6.7.0.1): wie hell die Flächen wirken, ob die
getönte Hervorhebung bei Weiß (Priester) noch von der Auswahl zu
unterscheiden ist.

### Codex-Tafel und Sektionen *(6.7.0.2)*

Beta-Test: „technisch sauber, lesbar – aber zu eintönig und flach“. Ziel:
ein **Fraktionsregister / Welt-Codex** statt einer schwarzen Liste. Kein
Neubau: dieselbe Liste des Spiels, dieselbe Detailansicht, nur neue
eigene Flächen und Linien daneben und darunter.

**Linke Seite (Register).**
- **Gruppen als Abschnitte**: `S.Band` an jeder Kopfzeile – Licht von
  links (`sectionBand`, weiß 5 %, nach rechts auslaufend) und oben eine
  Haarlinie (`hairline`, weiß 5,5 %); Überschrift 14 pt
  (`S.CHARACTER_INFO.headerSize`), Raute und Linie in der Klassenfarbe
  wie gehabt. Einrückung des Spiels bleibt (Text nicht verschoben).
- **Die Linie hängt an einem Punkt** *(6.9.0.0)*. Bis dahin lief sie
  von der Raute (`LEFT`) bis an den Balken des Spiels bzw. vor das
  Zeichen zum Auf- und Zuklappen (`RIGHT`). „RIGHT“ ist die halbe Höhe
  *der jeweiligen Region* – liegen Raute und Balken nicht genau auf
  einer Zeile, widersprechen sich die Punkte und das Spiel zeichnet die
  1-px-Linie gar nicht (Beta-Test: im Questlog fehlte sie bei
  „Brachland“, „Dunkelküste“, „Stormwind“, je nach Lage der Zeile).
  Jetzt nur links verankert, Breite aus `GetLeft`/`GetRight` gerechnet
  (`W.SizeLine`), neu, sobald eine Kante wandert; ohne gemessene Kante
  keine Linie. Gilt für jeden `W.ListHeader` (Questlog, Ruf,
  Fertigkeiten, Abzeichen, Berufe, Gilde, Gruppensuche, Sammlung, PvP,
  Optionen) und die rechte Linie der mittigen Kopfzeilen vor dem
  Zeichen. Zauberbuch, Talente und Berufsübersicht tun das seit
  6.7.8.0. **Regel:** eine Linie von 1 px nie an zwei Regionen
  verschiedener Höhe verankern. `/wcui fenster` zählt „Abschnitte: N,
  mit Linie M · ohne: …“.
- **Kein echter zusätzlicher Abstand zwischen Gruppen.** Die Liste
  (`WowScrollBoxList`) ordnet ihre Zeilen selbst nach der Höhe ihrer
  Vorlagen; mehr Abstand hieße, ihre Anordnung zu ersetzen
  (Höhenrechner der Ansicht) – das ist Blizzard-Funktionalität und
  bleibt. Band und Haarlinie trennen die Gruppen optisch.
- **Fraktionen**: Haarlinie unten an jeder Zeile (10 px vom Rand), nicht
  an Kopfzeilen.
- **Auswahl** (der stärkste Akzent, aber kein Block): 2-px-Strich,
  Schein 22 % → 0 nur übers erste Drittel der Zeile
  (`S.SELECT_SPREAD`), die Zeile eine Spur heller (`selectLift`). Die
  getönte Hervorhebung des Spiels nur noch 30 %.
- **Rufstufen-Farben** (Neutral gelb, Freundlich grün …) bleiben die des
  Spiels – Füllung wird nie umgefärbt, nur Schatten und Lichtkante
  darüber.

**Tiefe.** Mehrere leise Ebenen, keine davon farbig: Basis
(`showcaseBase`) → Vignette → neutrales Licht → Schatten
(`shadowSoft`, 16 px über die Fläche hinaus) → Liste (`surfaceRaised`,
75 %) bzw. Detailansicht (`surfaceDetail`, eine Spur heller und
dichter, 88 %) → vertiefte Bereiche (`surfaceSunken`). Lichtkante oben
an Liste und Detailansicht.

**Codex-Zeichen**: `media/ui/sigil.tga` (256×256, eigenes Astrolab aus
Ringen, Teilstrichen und Kompassstern, erzeugt von
`make_ui_media.py`), weiß mit `codexSigil` = 4,5 %, unten rechts in der
Ecke der Liste angeschnitten (60 % gezeigt). Liegt auf dem
Charakterfenster, unter allem, was das Spiel zeichnet.

**Rechte Seite (Tafel).** Reihenfolge des Spiels, WeintCodex zieht nur
Grenzen:

```
Fraktionsname (16 pt)
Rufstufe
──── Linie in der Klassenfarbe (9 px über dem Balken)
Rufbalken (weicher Schatten, Tiefe an der Füllung)
Beschreibung (leicht vertiefte Fläche)
──── Linie mit Raute (14 px über dem obersten Häkchen)
Optionen (vertiefte Fläche bis unten)
```

- Balken der Tafel: `RP.DetailBar` – Schlüssel (`ReputationBar`, `Bar`,
  `StatusBar`), sonst der erste Rahmen bis zwei Ebenen tief, der die
  Füllung `common-stat-bar-white` trägt oder ein Statusbalken ist.
- Optionen: `RP.OptionTop` – Oberkante des obersten sichtbaren
  Häkchens (`CheckButton`, gemessen: `AtWarCheckbox`).
- `RP.DetailLayout` misst jeden Durchlauf (`GetTop`/`GetBottom`,
  relativ zur Oberkante der Tafel) und legt nur bei Änderung neu; die
  Beschreibungsfläche nur bei mehr als 30 px Platz. **Kein Rahmen des
  Spiels wird verschoben oder in der Größe geändert** (`load_test.lua`
  prüft es) – der Balken wird nicht größer, er tritt durch Schatten
  hervor.
- Die Rufstufe unter dem Namen ist nicht angefasst: ihr Schlüssel ist
  ungemessen, und sie ist schon zurückgenommen.
- `/wcui fenster`: „Ruf, Tafel: Balken ‹Art›, Optionen n Häkchen,
  Bereiche: Balken y, Beschreibung ja/nein, Optionen y“ – fehlt ein Teil,
  steht dort „FEHLT“ bzw. „–“.

Im Spiel ungeprüft: alle Werte (Dichte der Flächen, Sichtbarkeit des
Zeichens, Lage der Grenzen).

### Die Karte *(6.7.0.3)*

Screenshot 6.7.0.2: unter Balken und Beschreibung viel leerer Raum,
die drei Häkchen am unteren Rand – dort verankert sie das Spiel, und
Linie und Optionsbereich richteten sich nur nach ihnen. Leer blieb der
Raum, solange nichts rückt; deshalb rücken jetzt die Häkchen (der
einzige Eingriff in die Lage eines Rahmens des Spiels in diesem
Fenster):

```
Fraktionsname / Rufstufe
──── Linie ────
Rufbalken
Beschreibung
   30 px
──── Linie mit Raute ────
Optionen (vertiefte Fläche)
   12 px
Ende der Karte (Fläche + Schatten)
```

- **Beschreibung finden** (`RP.DetailDescription`): Schlüssel
  `Description`, `DescriptionText`, `ScrollingDescription`, `Text`
  (Schriftzeile oder Rahmen mit `GetFontString`), sonst die Schriftzeile
  mit dem längsten Text in der Detailansicht bis zwei Ebenen tief, ohne
  Titel und ohne Häkchen, mindestens 40 Bytes. Ende = Oberkante −
  `GetStringHeight` – der **Text**, nicht der Rahmen, der größer sein
  kann.
- **Häkchen vermessen** (`RP.Options`, einmal, bevor etwas bewegt wird):
  sichtbare `CheckButton` der Detailansicht mit Lage relativ zu ihr.
  Gesperrt (`d.movable = false`, Grund in `d.why`), wenn eine
  Beschriftung nicht am Häkchen hängt (Schriftzeile als eigene Fläche
  oder `.Text`) – sie liefe sonst nicht mit – oder ein weiterer Knopf
  (außer `CloseButton`) sichtbar ist.
- **Rücken** (`RP.PlaceOptions`): alle gemeinsam um dieselbe Strecke,
  `SetPoint("TOPLEFT", Detailansicht, …)` mit den gemessenen Abständen.
  Nur nach oben (Ziel = Ende der Beschreibung − 30 px); weniger als
  8 px lohnt nicht; ist die Beschreibung so lang, dass das Ziel tiefer
  läge als der Platz des Spiels, kommen sie genau dorthin zurück.
  Geprüft in jedem Durchlauf: stehen sie woanders (vom Spiel
  zurückgesetzt), werden sie neu gelegt. Nie bewegt → nie angefasst.
- **Karte** (`RP.PlaceCard`): Fläche und Schatten der Detailansicht
  enden 12 px unter dem letzten Häkchen, wenn sie gerückt sind, sonst
  am Rand. Die vertiefte Beschreibungsfläche von 6.7.0.2 ist weg (im
  Screenshot nicht zu sehen, nur ein Kasten mehr).
- Skripte, Zustand, Größe, Text der Häkchen: unverändert.
- `/wcui fenster`: „Ruf, Karte: Balken …, Beschreibung gefunden/FEHLT,
  Optionen n Häkchen, Bereiche: …“ und „Ruf, Optionen: um N px nach
  oben gerückt, Karte endet darunter“ bzw. „nicht gerückt (Grund)“.

Im Spiel ungeprüft: ob die Beschriftungen der Häkchen an ihnen hängen
(sonst meldet der Bericht den Grund und nichts rückt) und ob
`GetStringHeight` die Höhe des umbrochenen Textes liefert.

### Register und Fertigkeiten *(6.7.1.0)*

Beta-Test: das Fähigkeitenfenster (Reiter „Fertigkeiten“) auf das Niveau
des Rufs bringen – dasselbe System, keine Kopie. Die Liste der
Fertigkeiten ist dieselbe Vorlage wie die des Rufs (gemessen 6.6.2.9:
`SkillsFrame.ScrollBox`, `common-button-list-collapseExpand`,
`common-stat-bar-BG`). Statt `ui/reputation.lua` zu kopieren, ist seine
Logik ein Baustein geworden.

**`ui/register.lua`** (`WeintCodex.UIRegister`): `New(cfg)` liefert ein
Register mit `Update(f)`/`Report(f, out)` und denselben Feldern wie
vorher der Ruf (`atmos`, `rows`, `bars`, `details`, `state`, `Options`,
…). Jedes Register trägt sich in `UIRegister.all` ein (W.Inner ruft
alle, `/wcui fenster` fragt alle) und seinen Stil für seine Fenster in
`S.SCOPES` – `ui/style.lua` enthält keinen Fensternamen mehr;
`S.Register` löst dort auch Pfade auf. Einstellungen (Kopf von
`ui/register.lua`): `label`, `frames`, `style`, `detailKeys`,
`detailGlobals`, `detailSearch`, `titleKeys`, `titleGlobals`,
`titleTop`, `barKeys`, `detailBarKeys`, `sigil`, `barLine`, `tail`,
`compact`.

| | Ruf | Fertigkeiten |
|---|---|---|
| Fenster | `ReputationFrame` | `SkillsFrame`, `SkillFrame`, `CharacterFrame.SkillsFrame`/`.SkillFrame` |
| Detailansicht | `ReputationDetailFrame` (gemessen) | Schlüssel aus älteren Fassungen, sonst **Suche**: Kind des Fensters mit dem längsten Text |
| Titel | `.Title` (gemessen) | Schlüssel, sonst die **oberste Schriftzeile**; steht er **im Balken**, bleibt er unverändert |
| Linie am Balken | darunter (seit 6.7.2.1; vorher darüber) | **darunter** (Name/Fortschritt gehören zusammen) |
| Unter der Beschreibung | Häkchen, rücken nach oben | was folgt (Zeilen, Knöpfe) → abgesetzter Bereich, **nichts bewegt** |
| Karte | endet immer unter dem Inhalt (seit 6.7.2.1; vorher nur unter gerückten Häkchen) | endet immer unter dem Inhalt (`compact`) |
| Codex-Zeichen | ja | **nein** – kein passendes Motiv, keins erzwungen |

**Fortschrittsbalken**: gefunden über Schlüssel oder – neu, für alle
Register – als erster Statusbalken bzw. Rahmen mit der Füllung
`common-stat-bar-white` bis zwei Ebenen tief. Bahn `barTrack`, Rand 50 %,
Schatten und Lichtkante an der Füllung. **Farbe und Text bleiben die des
Spiels** (Blau = Fortschritt); `load_test.lua` prüft, dass weder
`SetStatusBarColor` noch die Farbe der Füllung angefasst wird.

**Was unter der Beschreibung folgt** (`tail`): sichtbare Schriftzeilen
mit Text und Knöpfe in der Detailansicht (bis zwei Ebenen), deren
Oberkante unter dem Text der Beschreibung liegt – nicht Titel, nicht
Beschreibung, nicht der Balken und was in ihm steht. Die Linie mit Raute
steht mittig zwischen Beschreibung und diesem Bereich.

**Wiederverwendet** aus `ui/style.lua`: `S.CHARACTER_INFO`, `S.Band`
(über `W.ListHeader`), `S.Hairline`, `S.Selection`/`S.SetSelected`,
`S.Tint`, `S.Hover`, `S.BarFinish`, `S.SoftPanel`, `S.Shadow`,
`S.Vignette`, `S.TopLight`, `S.Divider`/`S.PlaceTop`/`S.Under`,
`S.PlaceBand`, `S.Diamond`, `S.Title`, `S.Panel`. **Neu in
`ui/style.lua`**: nichts Fertigkeiten-Spezifisches – nur `S.SCOPES` leer
und `S.Register` mit Pfaden. **Unverändert** bleiben alle Blizzard-Teile:
Liste und Bildlauf (`ScrollBox`, `ScrollBar`), Zeilen, Kopfzeilen samt
Auf-/Zuklappen, Balken (Farbe, Text, Größe), Detailansicht, Texte,
Knöpfe; kein Rahmen der Fertigkeiten wird bewegt.

`/wcui fenster` über den Fertigkeiten: dieselben Zeilen wie beim Ruf,
mit „Fertigkeiten, …“; neu der Name der gefundenen Detailansicht
(`GetDebugName`) und „(im Balken)“ am Titel, und „Fertigkeiten,
Optionen: darunter abgesetzt ab y“ bzw. „nichts unter der
Beschreibung“.

Im Spiel **ungeprüft**: der Name des Fensters, die Schlüssel der
Zeilen und – vor allem – die Detailansicht. Steht dort „nicht
gefunden“, sind Liste, Balken und Atmosphäre trotzdem gestaltet, nur die
Karte fehlt; der nächste Schritt ist dann die Messung.

### PvP-Profil *(6.7.2.0, `ui/pvp.lua`)*

Beta-Test: der Reiter „Spieler gegen Spieler“ als hochwertiges
PvP-Profil – Rang, Rangsymbol, Rangpunkte, nächste Belohnung; weniger
schwarze Fläche. Kein Register (keine Liste), sondern ein Profil mit
Mittelpunkt. Trägt sich in `W.TABS` ein, Stil `S.CHARACTER_INFO`
(Klassenfarbe als Akzent, wie Ruf und Fertigkeiten – derselbe Reiterstreifen;
Gold daneben wäre ein zweiter Akzent in einem Bereich).

**Ungemessen.** Wie der Forever-Client den Reiter baut, hat niemand
gelesen (kein Screenshot dazu, kein `/wcui fenster`). Gefunden wird über
Lage und Form (`PV.Scan`, wiederholt, bis etwas gefunden ist):

| Teil | Wie |
|---|---|
| Fenster | `PVPFrame`, `HonorFrame`, `CharacterFrame.PVPFrame`/`.HonorFrame` – der erste sichtbare |
| Detailansicht | Kind des Fensters mit dem längsten Text (≥ 40 Bytes) |
| Rangsymbol | größtes sichtbares, etwa quadratisches Bild (≥ 40 px, Seiten 0,75–1,33) außerhalb der Detailansicht, höchstens 30 % der Fensterfläche (sonst Hintergrund) |
| Rangpunkte | Schriftzeile außerhalb mit „Zahl / Zahl“ (Form, kein Wort) |
| Rang | Schriftzeile außerhalb, deren Mitte der des Symbols am nächsten ist |
| Balken | `RG.FindBar` außerhalb der Detailansicht |
| Titel | oberste Schriftzeile der Detailansicht |
| Belohnung | Knopf mit `.Icon` oder etwa quadratischem Bild in der Detailansicht |
| Überschrift | Schriftzeile höchstens 40 px über der Belohnung, die ihr am nächsten ist |

**Links / Mitte:** `S.Stage` am Rangsymbol (dunkler Hof `stageShade`
2,4 × Symbol, Hauch Licht `stageLight` 1,5 ×, auf dem Charakterfenster,
also unter dem Symbol). Um Symbol, Rang, Rangpunkte und Balken (je
Durchlauf vermessen, `PV.PlaceArea`) eine angehobene Fläche mit Schatten
und Lichtkante, darüber `S.Ornament`. Rangpunkte 13 pt, **Farbe des
Spiels** (`S.Title(fs, 13, false)`); Balken mit Tiefe, Farbe des Spiels.

**Rechts:** Rahmen der Detailansicht weg, Karte (`surfaceDetail`,
Schatten, Kante in der Klassenfarbe), Titel 16 pt **in seiner Farbe**,
Linie darunter; Ornament über „Nächste Belohnungen“; die Belohnung von
ihrer Oberkante bis zur tiefsten Zeile darunter auf `surfaceSunken`;
Karte endet 12 px unter dem Inhalt. Symbol, Name (Qualitätsfarbe) und
Text der Belohnung unverändert.

**Atmosphäre:** Vignette 45 % / 56 px (Ruf 35 %), neutrales Licht,
zwei entfernte Fackeln (`torchGlow`, warm, 5,5 %, `halo` 220 px) unten
am linken Rand und vor der Detailansicht. Keine Arena-Silhouette: kein
passendes Motiv unter den Grafiken, keins erzwungen.

**Neue generische Bausteine** (`ui/style.lua`): `S.Stage`/`S.FitStage`,
`S.Ornament`/`S.PlaceOrnament`, `S.PlaceRect`, `S.Title(…, false)`. Im
Register ist dasselbe Ornament noch von Hand gebaut (Linie + Raute) –
umstellen, wenn es dort ohnehin angefasst wird. **Blizzard-Teile:**
Rangsymbol, Rang, Rangpunkte, Balken, Detailansicht, Titel, Texte,
Belohnungsknopf samt Symbol und Name – alle unverändert in Lage, Text und
Farbe; nur Schriftgröße von Rangpunkten und Titel.

`/wcui fenster` über dem Reiter: „PvP (Stil …): Fenster …“, „PvP, Rang:
Symbol … · Rang … · Punkte … · Balken …“, „PvP, Rangbereich: …“, „PvP,
Detail: … · Titel … · Belohnung … · Überschrift … · Karte endet …“ –
fehlt etwas, steht dort „FEHLT“.

**Gemessen nach 6.7.2.0 (Screenshot und `/wcui fenster`):** der Reiter
heißt im Forever-Client `PVPRankFrame` (Teile `MainInfoFrame`,
`MainInfoFrame.RankProgressBarDisplay` mit `NextRewardLevel`,
`DetailFrame.Content`). Der Name fehlte in `PV.FRAMES` – 6.7.2.0 griff im
Spiel **nicht**; die Überschrift „Nächste Belohnungen …“ bekam nur den
allgemeinen Stil des Charakterfensters.

**6.7.2.2, auf den gemessenen Aufbau gestellt.** Sichtbare Bilder nach
Fläche (`/wcui fenster`): der Schein `…-Honor-Bar-BG-Glow` ist das
**größte** – die Suche nach dem größten quadratischen Bild hätte ihn als
Rangsymbol genommen. Deshalb Schlüssel und Atlas zuerst:

| Teil | 6.7.2.2 |
|---|---|
| Fenster | `PVPRankFrame` zuerst (danach die alten Namen) |
| Detailansicht | `.DetailFrame`, sonst Suche |
| Rangsymbol | Bild mit Atlas `UI-Character-Info-Honor-Icon…` (Wappen), sonst das größte |
| Medaillon | Rahmen des Symbols (`RankProgressBarDisplay`), wenn er im Fenster hängt und höchstens 30 % groß ist – gehört in den Rangbereich (Ring und Flügel ragten sonst hinaus) |
| Rang | nächste Zeile **mit Wort** – die „0“ in `NextRewardLevel` ist die nächste Belohnungsstufe, stand dem Wappen näher als „Zivilist“ |
| Belohnung | Knopf mit Symbol **oder** Rahmen mit `.Icon` oder bis 80 px hoch mit Symbol und Text (das Symbol liegt in einem namenlosen Kind von `Content`, die Art ist ungemessen) |
| Überschrift | Kopfzeile des Spiels → `W.ListHeader` (Stil des Bereichs, wie „Gegner auf gleicher Stufe“ bei den Fertigkeiten); dann **kein** zweites Ornament darüber |

Nebenbei: `W.Resolve` legte mit `gmatch` in jedem Durchlauf eine Closure
an, sobald ein Fenster über einen Pfad gesucht wurde – bei PvP immer, wenn
der Reiter zu ist, bei den Fertigkeiten, wenn `SkillsFrame` nicht global
ist. Jetzt mit `find`/`sub`, ohne Anlage.

### Ruf wie Fertigkeiten *(6.7.2.1)*

Beta-Test: Ruf und Fertigkeiten sind gemeinsam die Vorlage der ruhigen
Informationsoberfläche; Ruf soll nicht „besonders“ aussehen, sondern
dieselbe Hierarchie tragen. Seit 6.7.1.0 sind beide **ein** Baustein
(`ui/register.lua`) – verschieden waren nur drei Einstellungen. Zwei
davon folgen jetzt den Fertigkeiten:

- `barLine = "below"`: Fraktionsname, Rufstufe und Rufbalken bilden den
  Kopf der Karte (Haupttitel → sekundäre Information → Fortschritt), die
  Linie in der Klassenfarbe steht darunter, dann die Beschreibung.
- `compact = true`: die Karte endet auch dann unter den Häkchen, wenn sie
  nicht rücken dürfen (Beschreibung zu lang, Beschriftung nicht am
  Häkchen, weiterer Knopf) – vorher reichte sie dann bis zum Rand.

Bleibt Ruf-eigen: das Rücken der Häkchen unter die Beschreibung (nur der
Ruf hat Häkchen) und das Codex-Zeichen (Astrolab, 4,5 %, unten rechts in
der Liste). Kein neuer Baustein, keine Änderung an `ui/style.lua` oder
`ui/register.lua`; Liste, Kopfzeilen, Auswahl, Balken und Atmosphäre sind
seit 6.7.1.0 derselbe Code wie bei den Fertigkeiten.

### Abzeichen *(6.7.3.0, `ui/currency.lua`)*

Beta-Test: das Währungsfenster (Reiter „Abzeichen“) im selben System.
Das dritte Register nach Ruf und Fertigkeiten, Stil `S.CHARACTER_INFO`.

**Gemessen** (`/wcui fenster`, Stufe 19 ohne Währungen): `TokenFrame`,
Bildlauf `TokenFrame.ScrollBar` (`minimal-scrollbar-*`), rechts nur der
Hinweis „Wählt eine Währung, um ihre Details anzuzeigen.“ **Ungemessen**
(05.10.2026 noch nicht messbar – der Charakter hat außer Gold keine Währung):
Schlüssel der Liste (`listKeys`: `ScrollBox`, `Container`,
`ScrollFrame`), der Zeilen (wie im Ruf erwartet: `.Content`, `.Name`) und
der Detailansicht (Schlüssel, globale Namen, sonst Suche nach dem Kind mit
dem längsten Text). Kopfzeilen vermutlich dieselbe Vorlage wie im Ruf.

| | Abzeichen |
|---|---|
| Liste | angehobene Fläche, Abschnitte (Band, Raute, Linie), Haarlinien, Auswahl – wie Ruf |
| Zeile | Symbol, Name, Anzahl unverändert; kein Balken (keiner erfunden) |
| Karte | Titel = oberste Zeile, Beschreibung, `tail` (was folgt; Häkchen rücken wie im Ruf, falls es welche gibt), `compact` |
| Codex-Zeichen | nein |

**Leerzustand** (neu im Register, gilt für alle): hat die Detailansicht
höchstens **eine** sichtbare Schriftzeile (ohne Häkchen), ist nichts
gewählt. Dann nur Fläche und Kante; Titel, Beschreibung, Balken-Linie und
Bereiche werden erst bestimmt, wenn Inhalt da ist – vorher wäre der
Hinweis für immer Titel (16 pt) und Beschreibung geworden. `/wcui fenster`:
„Abzeichen, Detailansicht: Leerzustand …“. Dazu: `Longest`/`Topmost`
zählen nur sichtbare Zeilen (ein ausgeblendeter Hinweis ist weder Titel
noch Beschreibung); die per Suche gefundene Detailansicht gilt nur, solange
sie sichtbar ist; `R.Options` legt erst mit dem ersten Häkchen eine
Tabelle an (vorher: `{}` je Durchlauf in jeder Detailansicht ohne Häkchen,
also auch bei den Fertigkeiten).

**Grenze:** Kehrt eine schon gestaltete Detailansicht in den Leerzustand
zurück (Auswahl aufgehoben), bleiben Titel und Beschreibung die zuletzt
bestimmten; ihre Lage wird weiter je Durchlauf vermessen.

### Statistiken *(6.7.4.0, `ui/statistics.lua`)*

Beta-Test: das Statistikfenster im selben System. **Gemessen**
(`/wcui fenster`): `StatisticsFrame`, Zeilen unter
`StatisticsFrame.ScrollBox.ScrollTarget` mit
`.Content.BackgroundHighlight` (`charactercreate-customize-dropdown-
linemouseover-*`, dieselben Bilder wie im Ruf), Gruppenzeilen („Vermögen“)
mit `.ToggleCollapseButton` (`Campaign_HeaderIcon_Open`), Bildlauf
`minimal-scrollbar-*`. Die Kategorie „Charakter“ ist eine Kopfzeile des
Spiels; ohne Stil des Bereichs stand sie bis 6.7.3.0 mittig mit Lichthof
(`W.Header`), jetzt links als Abschnitt (`W.ListHeader`, Band).

Das vierte Register und das erste **ohne Detailansicht** (`listOnly`):
keine Suche nach einer, keine Auswahl, `/wcui fenster` sagt „nur die
Liste“. Stil `S.CHARACTER_INFO` – ein Reiter des Charakterfensters wie
Ruf, Fertigkeiten, PvP und Abzeichen, also Klassenfarbe, nicht das Gold
(`S.CALM`), das hier früher vorgesehen war. **Unverändert:** Werte
(„--“, Zahlen), Namen, Einrückung, die roten Knöpfe der Gruppen (ein
Grauton wie beim Minus der Kopfzeilen träfe auch das Questlog, das
dieselbe Grafik nutzt – nicht ohne Messung dort). Gruppenzeilen sind
Zeilen wie alle anderen (Haarlinie, Maus); eine eigene Stufe als
Unterabschnitt hätte eine neue Regel gebraucht, die nichts Gemessenes
trägt.

### Berufe *(6.7.5.0, `ui/professions.lua`)*

Beta-Test: das Berufsfenster im selben System („Einheit“). **Gemessen**
(`/wcui fenster` auf der Seite der Kochkunst):

| Teil | Weg | Bilder |
|---|---|---|
| Seite | `ProfessionsFrame.CraftingPage` | `Profession-Background-Template2` → weg |
| Rezeptliste | `.RecipeList` | `Professions-background-summarylist` → weg |
| Zeilen | `.RecipeList.ScrollBox.ScrollTarget.<Zeile>` | `Professions_Recipe_Hover` / `_Active` → in Gold getönt |
| Bildlauf | `.RecipeList.ScrollBar` | `minimal-scrollbar-*` |
| Rezept | `.CraftingPage.SchematicForm` | `Profession-background-card-Cooking` → weg (Bild hinter Text) |
| Rang | `.CraftingPage.RankBar` | `Professions-skillbar-frame/-bg`, `Skillbar_Fill_Flipbook_Cooking` – unverändert |
| Kategorien | Kopfzeilen des Spiels | bis 6.7.4.0 mittig (`W.Header`), jetzt Abschnitte |

**Gold.** Berufe gehören nicht zur Klasse – der Fall, für den
`frameAccent` seit 6.7.0.0 bereitliegt. `S.SCOPES.ProfessionsFrame =
S.CALM` gilt für das ganze Fenster (Übersicht und Rezeptseite), und
`S.CALM` hat seit 6.7.5.0 Band und 14 pt wie `S.CHARACTER_INFO`: dieselbe
Sprache, nur der Akzent ist ein anderer. Damit im Fenster keine
Klassenfarbe neben dem Gold steht, trägt auch der **gewählte
Seitenreiter** den Akzent seines Fensters (`SkinSideTabs`, sonst
weiterhin die Klassenfarbe).

**Register außerhalb des Charakterfensters.** `cfg.host = "ProfessionsFrame"`
trägt das Register in `W.HOSTED.ProfessionsFrame` ein statt in `W.TABS`;
`W.Inner` ruft es, wenn das Berufsfenster offen ist, `/wcui fenster`
darüber fragt es („Berufe, …“). Neu dafür: Pfade in `listKeys`/
`scrollBarKeys` (`RecipeList.ScrollBox`, ohne Anlage aufgelöst),
`highlightAtlas` (`^Professions_Recipe_`), `titleColor = false` (der
Rezeptname behält seine Farbe – er kann die Qualität tragen).

**Karte:** Titel `OutputText` (Schlüssel aus dem Quelltext des Spiels;
gemessen 05.10.2026: Titel „Kupferarmschienen“ gefunden, kein Bild des
Spiels mehr sichtbar; sonst oberste Zeile), Beschreibung `Description` oder die
längste Zeile, darunter `tail`: Reagenzien, „Benötigt: …“ als
abgesetzter Bereich; `compact`. Nichts wird bewegt – Reagenzien sind
Knöpfe, damit ist das Rücken ohnehin gesperrt. **Unverändert:**
Rangbalken, Ergebnissymbol samt Qualitätsrahmen, Plätze der Reagenzien,
Filter, Suchfeld, Knöpfe, Seitenreiter (außer der Farbe des Rahmens).

**Die Übersicht** (erster Seitenreiter) seit 6.7.6.0: `ui/profbook.lua`,
siehe unten.

### Berufsübersicht *(6.7.6.0, `ui/profbook.lua`)*

Beta-Test: die Rezeptseite „prinzipiell okay“, die Übersicht angleichen.
**Gemessen** (`/wcui fenster`): `ProfessionsFrame.BookPage.
ProfessionsContentFrame` mit `PrimaryProfession1/2` (braune Fläche
`Profession-overview-Card`) und `SecondaryProfession1..3` (Bilder
`Profession-overview-card-generic-Cooking/Fishing/FirstAid`), je Karte
`.StatusBar` (`Skillbar_Fill_Flipbook_<Beruf>`, `Skillbar_Flare_<Beruf>`),
`.SpellButton1/2`, `.UnlearnButton` (`Profession-button-red-crossmark`).

Kein Register (keine Liste, keine Detailansicht), aber dieselben
Bausteine, in `W.HOSTED.ProfessionsFrame` neben der Rezeptseite, Stil
`S.CALM`:

| Teil | 6.7.6.0 |
|---|---|
| Fläche der Karte | braune Fläche und Bild weg (`W.HIDE_ATLAS`, bis 6.7.5.0 waren die Bilder nur gedämpft – sie standen hinter Text); `surfaceRaised` 2 px innerhalb, weicher Schatten, Lichtkante oben; `NineSlice`/`Border`/`Bg`/`Background` der Karte weg, falls vorhanden |
| Titel | oberste Zeile der Karte (ungemessen), hell, 14 pt; `GetJustifyH` „LEFT“ → Raute und Linie hinter dem Text (wie die Kopfzeilen im Ruf), „CENTER“ → Linie mit Raute 7 px darunter |
| Balken | `S.BarFinish` am `.StatusBar`: Tiefe an der Füllung; Farbe, Glanz, Text bleiben |
| Grund | Vignette 35 % / 48 px und neutrales Licht wie im Register, auf dem Berufsfenster, aus mit der Seite |

**Unverändert:** Symbole, Namen und Rang, Zauberknöpfe, Knopf zum
Verlernen, Texte und Lage aller Teile.

### Zauberbuch *(6.7.7.0, `ui/spellbook.lua`)*

Beta-Test: das Zauberbuch nach dem neuen Prinzip. **Gemessen**
(`/wcui fenster`): `PlayerSpellsFrame.SpellBookFrame` mit
`.PagedSpellsFrame.View1.<Eintrag>.Button` (Zauber; Schein
`talents-sheen-node`, `spellbook-item-unassigned-glow`),
`.PagingControls`, `.CategoryTabSystem`, `.SettingsDropdown`. Kein großes
Bild des Spiels – der braune Verlauf über der halben Seite war **unser**
Schein der Klasse (`W.AddGlow`, Krieger: 0.78/0.61/0.43, 40 %).

Kein Register (Raster, keine Detailansicht), aber dieselben Bausteine,
in `W.HOSTED.PlayerSpellsFrame`, Stil `S.CHARACTER_INFO` – **nur** für
`PlayerSpellsFrame.SpellBookFrame`, die Talente daneben bleiben, wie sie
sind:

- **Grund:** Vignette 35 % / 48 px, neutrales Licht; angehobene Fläche
  (`surfaceRaised`, Schatten, Lichtkante) unter `PagedSpellsFrame`.
- **Schein der Klasse aus**, solange das Zauberbuch offen ist
  (`SB.GlowOff` → `W.HoldGlow`), zurück bei den Talenten.
- **Überschrift** („Allgemein“, Name eines Talentbaums): ein Eintrag in
  `View1`/`View2` **ohne** `.Button` (die Zauber haben alle einen;
  gemessen 05.10.2026: „Allgemein“ gefunden). Raute und Linie in
  der Klassenfarbe hinter dem Text, Linie bis 16 px vor den Rand der
  Seite; Schrift, Größe und Lage bleiben (Seitentitel). Neu gelegt, wenn
  Text oder Breite sich ändern – die Seite verwendet ihre Einträge beim
  Blättern weiter.

**6.7.8.0, Beta-Test „ein bisschen Klassenfarbe“:** Licht von oben in
der Klassenfarbe (`GC.classLight`, 7 %, 180 px) statt des neutralen
`atmosLight`, Kante über der Fläche in der Klassenfarbe (50 %) wie oben an
den Detailkarten. Der große Schein (40 %, 260 px) bleibt aus. **Fehler
behoben:** die Linie hinter der Überschrift war rechts an `"RIGHT"` der
Seite verankert – der **halben Höhe** der Seite, nicht der Zeile; im Spiel
wurde sie nicht gezeichnet (nur die Raute stand da). *(Nachtrag 6.10.4.2:
auch danach nicht – siehe unten, Höhe der Linie.)* Jetzt nur links
verankert, Breite gerechnet. Derselbe Fehler in `ui/profbook.lua` (Titel
links, an der Karte). Regel: eine Linie hinter Text nie an einen Rahmen
anderer Höhe hängen – nur an Teile derselben Zeile (so macht es
`W.ListHeader`) oder links verankert mit gerechneter Breite.

**Höhe der Linie (6.10.4.2).** Messrunde 05.10.2026: im Zauberbuch und an
den Talentbäumen weiter nur die Raute – im Bildschirmfoto Bildpunkt für
Bildpunkt nachgeprüft, auch nach 6.7.8.0 (Anker) und 6.8.0.4 (Deckkraft
0.9). Dunkler Grund und Raute am selben Rahmen sind zu sehen; übrig bleibt
die Höhe von 1 Einheit. Bei kleiner Skalierung ist eine Einheit weniger
als ein Bildpunkt, und das Spiel rundet Ober- und Unterkante je nach Lage
auf dieselbe Zeile – Höhe 0. `S.PixelLine(t)` (`ui/style.lua`) setzt die
Höhe auf einen Bildpunkt (`768 / Bildschirmhöhe / GetEffectiveScale`), nie
unter 1 Einheit, in jedem Durchlauf (nur bei Änderung). **Vermutung, nicht
gemessen:** `/wcui fenster` nennt deshalb an beiden Stellen die Linie
(`S.LineReport`: Breite, Höhe in Einheiten und Bildpunkten, Oberkante in
Bildpunkten, sichtbar). Stimmt die Vermutung, betrifft sie jede Linie von
1 Einheit (`S.Divider`, `W.ListHeader`, `K.Border`) – die trafen bisher
zufällig; umgestellt wird erst nach der Messung.

**Gemessen mit 6.10.4.2 – die Vermutung war falsch (6.10.4.3).** „Linie:
614 breit, 1.00 hoch = 1.00 Bildpunkte, Oberkante bei Bildpunkt 866.50,
sichtbar ja“ – und im Bild nichts. Die Höhe war schon ein Bildpunkt; die
**Lage** war es: die Linie hängt mit ihrer Mitte an der Mitte der Raute.
Liegt die auf einem ganzen Bildpunkt, liegen beide Kanten auf halben, und
das Spiel rundet sie auf dieselbe Zeile. `S.PixelY(t, y)` liefert den
Versatz, mit dem die Oberkante ganz wird (je Durchlauf, gesetzt nur bei
Änderung, unter einem Bildpunkt); Zauberbuch (`h.lineY`) und Talente
nutzen ihn. Gemessen mit 6.10.4.4: „Oberkante bei Bildpunkt 918.00“ – die
Verschiebung wirkt; mit 6.10.4.5 im Bildschirmfoto bestätigt: die Linie
steht im Zauberbuch und an allen drei Talentbäumen (Beta-Test: „alles
korrekt so“). Erledigt nach drei Anläufen (Anker, Deckkraft, Höhe) – erst
die Messzeile im Bericht hat die Ursache gezeigt. **Regel:** eine Linie von einem Bildpunkt nie nur an ihrer
Mitte auf eine ganze Koordinate hängen – an einer Kante verankern oder
`S.PixelY`. Andere Linien dieser Art sind (noch) nicht umgestellt; fällt
eine aus, ist das der erste Verdacht.

**`W.HoldGlow`** (allgemein): Fenster in Gold (`S.CALM`) tragen den Schein
der Klasse nie – im Berufsfenster lag er seit 6.7.5.0 über dem Gold, ein
zweiter Akzent in einem Bereich, den der Test nicht sah (er entsteht in
`W.Skin`, nicht über `S.Gradient`). Versteckt statt durchsichtig und je
Durchlauf gehalten, wie im Charakterfenster.

**Unverändert:** Zauber (Symbol mit eckigem Rand seit 6.4.1.2, Name,
Untertitel), Schein an nicht zugewiesenen Zaubern, Reiter, Suche,
Blättern, Talente.

### Gilde & Communitys *(6.7.8.0, `ui/community.lua`)*

Beta-Test: „Gilde und Community fertig machen“. **Gemessen**
(`/wcui fenster`, Chat der Gilde): `CommunitiesFrame` mit `.MemberList`
(`.InsetFrame.NineSlice`: `!UI-Frame-InnerRightTile`/`-InnerLeftTile`,
Zeilen mit Bild 131128, Kronen 132061), `.ChatEditBox`, `.StreamDropdown`,
`.ChatTab`, `.PortraitOverlay`, `.VoiceChatHeadset`; die Liste links
`CommunitiesFrameCommunitiesList` (Einträge mit
`communities-guildbanner-*`).

**Gold** (`S.SCOPES.CommunitiesFrame = S.CALM`): die Gilde gehört nicht
zur Klasse. Damit folgen der gewählte Seitenreiter (`SkinSideTabs`, seit
6.7.5.0) und – neu – der gewählte Eintrag links (`W.NavEntry` bekommt den
Stil aus `HideByAtlas`) dem Gold; der Schein der Klasse oben ist aus
(`W.HoldGlow`, Fenster in Gold).

Kein Register, drei Spalten; je Spalte die angehobene Fläche des Registers
(`surfaceRaised`, Schatten, Kante in Gold 45 %), 6 px über die Spalte
hinaus, auf dem Fenster unter allem: Liste (`.CommunitiesList`, sonst der
globale Name), Chat (`.Chat`, `.ChatFrame`, `.MessageFrame` – ungemessen;
bis zur Unterkante von `.ChatEditBox`), Mitglieder (`.MemberList`).
Angelegt, sobald die Spalte da ist, gezeigt nur mit ihr (andere Ansicht:
Mitglieder groß, Gildeninfo). Vignette 35 %/48 px, neutrales Licht.

**Unverändert:** Namen in Chat und Mitgliederliste in den Farben des
Spiels (Klasse, Kanal), Zeiten, Wappen, Kronen, „8/22 online“, Kanalwahl,
Knöpfe, und innen die Mitgliederliste (`W.INSET_KEEP`, 6.6.3.3: „im
Normalzustand“) – ihre Fläche liegt darunter, zu sehen sind Schatten und
Kante.

### Spielmenü und Dialoge *(6.7.9.0, `ui/gamemenu.lua`, `W.SkinPopup`)*

Beta-Test: „die beiden Fenster auch noch machen“. **Gemessen**
(`/wcui fenster`): `GameMenuFrame` und `StaticPopup1` zeigen nur noch
unsere Flächen („FileData ID 0“) – Rahmen, rote Knöpfe und Grund sind
seit 6.6.3.3/6.6.3.4 weg. Übrig war der Schein in der Klassenfarbe (im
Menü 260 px oben, im Dialog über die ganze Fläche) – die alte Sprache.

Beide gehören nicht zur Klasse: **Gold** (`S.CALM`).

- **Spielmenü** (`W.HOSTED.GameMenuFrame`): Schein der Klasse aus
  (`W.HoldGlow`), neutrales Licht (110 px), oben eine Kante in Gold (50 %);
  unter dem Titel eine Linie mit Raute (`S.Ornament`, 6 px darunter); in
  jeder Lücke > 6 px zwischen zwei sichtbaren Knöpfen eine Haarlinie
  (`GC.hairline`, doppelte Deckkraft) – gemessen an der Lage, nicht an
  Namen: das Menü baut seine Knöpfe selbst, und ein Addon kann einen
  dazulegen. Höchstens sechs Linien, vorab angelegt; die überzähligen aus.
- **Dialoge** (`W.SkinPopup`): statt des Scheins neutrales Licht (60 px)
  und Kante in Gold; Stil `S.CALM` am Dialog.

**Unverändert:** Knöpfe (Text, Reihenfolge, Lage, Skript), Texte der
Dialoge, das Warnzeichen, der Countdown. Die gelbe Schrift der
Dialogknöpfe („Jetzt verlassen“) ist die des Spiels und bleibt – anders
als die weiße im Menü, aber umfärben hieße, eine Schrift des Spiels zu
überschreiben, die bei jedem Dialog neu gesetzt wird.

### Karte & Questlog *(6.7.9.0, `ui/questlog.lua`)*

Beta-Test: „mit der Map bitte auch. Unbedingt beibehalten werden muss
das Weichzeichnen um die Karte herum.“ **Gemessen** (`/wcui fenster`):
`WorldMapFrame`, `QuestScrollFrame` (`.Contents` mit Zeilen `.Display`/
`.Checkbox`, Kopfzeilen mit `.CollapseButton` `common-button-list-minus/
-plus`; `.ScrollBar`, `.BorderFrame` mit `QuestLog-Frame-Gradient-bottom`,
`.SettingsDropdown`), „Weicher Rand (Karte): Maske an 27 Bildern“.

**Die Karte bleibt unberührt:** keine Fläche, kein Licht, keine Vignette
über oder unter ihr; `W.SoftMap` (Maske an den Kartenbildern, 6.6.3.2)
unverändert. Der Test hält das fest: nach Questlog und `W.SkinMap` hat die
Kachel der Karte weiter genau eine Maske, und auf dem Ausschnitt entsteht
kein neues Bild.

**Gold** (`S.SCOPES.WorldMapFrame = S.CALM`): `W.SkinMap` gibt den Stil
an `HideByAtlas` weiter (bis 6.7.8.0 ohne) – die Zonen des Questlogs
werden `W.ListHeader`-Abschnitte (Text links, Raute, Linie, Band, Gold)
statt mittig mit Lichthof. Die Karte läuft nicht durch die allgemeine
Schleife von `W.Inner`; der Zweig für `W.MAP` ruft jetzt auch
`W.HOSTED.WorldMapFrame` und `W.HoldGlow` (Schein der Klasse aus).

**Questlog-Spalte:** angehobene Fläche (`surfaceRaised`) unter
`QuestScrollFrame` bis zur Bildlaufleiste, Schatten nur 8 px (links liegt
die Karte mit ihrem weichen Rand), Kante in Gold; auf dem Fenster, nicht
auf der Karte; aus, wenn die Seitenleiste zu ist.

**Unverändert:** Farben der Quests (Schwierigkeit), Ziele, Symbole,
Häkchen zum Verfolgen, Suche, Zähler, Filter, Markierungen auf der Karte.

**Weicher Rand neben den Questdetails (6.8.0.8).** Beta-Test: mit einer
geöffneten Quest war der rechte Rand der Karte wieder hart. Die Details
(`QuestMapFrame.DetailsFrame`) liegen **über** dem rechten Teil des
Ausschnitts; die Maske lief unter ihnen aus. `W.MapCut` misst, wie weit
die sichtbare Tafel (`W.MAP_COVERS`, sonst `QuestMapFrame`) in den
Ausschnitt ragt (rechter Rand des Ausschnitts minus linker Rand der
Tafel), und alle Masken enden um so viel früher – neu verankert nur,
wenn sich das ändert. `/wcui fenster` nennt „rechts … px früher“.
**Nachgemessen (6.8.0.9):** gesucht wurde unter
`QuestMapFrame.DetailsFrame`, die Details liegen im Forever-Client unter
`QuestMapFrame.QuestsFrame.DetailsFrame` – der Rand blieb hart.
`W.MAP_COVERS` sind seitdem Pfade; eine Tafel, die mehr als die halbe
Karte deckt, zählt nicht. Ohne Überdeckung nennt der Bericht beide Kanten.

**Questdetails in der ruhigen Oberfläche (6.8.0.9).** Gemessen: Pergament
`QuestDetailsBackgrounds`, Balken mit „Zurück“ `QuestLog-reward-top-frame`
(`.BackFrame`), Rahmen der Belohnungen `QuestLog-reward-bottom/-header-top/
-tile-vertical` (`.RewardsFrameContainer.RewardsFrame`), Metallstriche
`UI-Frame-BtnDivMiddle` zwischen Abbrechen | Teilen | Ausblenden, Text in
`QuestMapDetailsScrollFrame` (`.ScrollBar` minimal). Alle vier Atlanten in
`W.HIDE_ATLAS`; `ui/questlog.lua` legt unter den Text dieselbe Fläche wie
unter die Spalte (Schatten, Kante in Gold, Bildlaufleiste als Ecke) und
macht dunkle Schrift hell (`W.LightenText`, ohne Farbcodes). Farbige
Schrift (Belohnungen, Ziele erfüllt) bleibt. Titel und „Beschreibung“
behalten die Schrift des Spiels; Raute und Linie dort erst nach Messung
(die Schriftzeilen wandern zwischen Questfenster und Karte).

### Suche nach Gruppe *(6.8.0.0, `ui/lfg.lua`, seit 6.8.0.2 `ui/calm.lua`)*

Beta-Test: „das Fenster bitte auch noch“. **Gemessen** (`/wcui fenster`):
`LFGParentFrame` mit `WhoListingTab`, `ListingTab`, `BrowsingTab`
(Seitenreiter), `LFGListingFrameGroupRoleButtonsRole` (Symbol 337499,
Ring 340817), `…RoleDropdown`, `LFGListingFrameNewPlayerFriendlyButton`.
Kein Bild des Spiels mehr übrig – der braune Verlauf oben war der Schein
der Klasse.

**Gold** (`S.CALM`, für `LFGParentFrame` und `PVEFrame`): Schein der Klasse
aus (`W.HoldGlow`), neutrales Licht (120 px), gewählter Seitenreiter in
Gold. **Innenflächen:** welcher Rahmen der dunkle Bereich („Nur der
Gruppenführer kann die Gruppe anmelden.“) ist, zeigte die Messung nicht.
Er ist eine Innenfläche, die `W.SkinInsets` seit 6.6.2.2 gestaltet und in
`W.Insets` merkt – das Modul nimmt jede davon, die unter dem Fenster hängt
(`InTree`), und gibt ihr Schatten und Kante in Gold wie den Flächen der
Register; aus mit ihr. `/wcui fenster`: „Suche nach Gruppe (Stil ruhig):
n Innenflächen …“ – bei 0 ist es ein anderer Rahmen.

**Unverändert:** Rollensymbole samt Ringen, Fahne, Auswahl der Rolle,
Texte (gelb, wie das Spiel sie setzt), Knöpfe.

**6.8.0.1, gemessen auf den Reitern „Gruppen durchsuchen“
(`LFGBrowseFrame`) und „Spielersuche“ (`LFGWhoListFrame`):** Marmor (Bild
374155), Stein (`groupfinder-Stat-StoneBG`), zwei Goldlinien
(`groupfinder-ScrollLine`); „0 Innenflächen“ auf der Spielersuche. Beide
in `W.OWN_BG_PATHS` (eigene Bilder weg, `SkinInset`) – danach findet das
Modul sie über `W.Insets`. Die zwei Atlanten auch in `W.HIDE_ATLAS`, falls
sie in einem Unterrahmen liegen.

Fassung 6.8.0.0 statt 6.7.10.0: ob die Companion oder ein anderes Werkzeug
Fassungen als Text vergleicht, ist ungeprüft – „6.7.10.0“ käme dort vor
„6.7.9.0“.

### Sammlung *(6.8.0.2, `ui/calm.lua`)*

Beta-Test: „Accountsammlungen bitte auch anpassen“. **Gemessen**
(`/wcui fenster`, Reiter „Vorlagen“): `CollectionsJournal`, die Vorlagen
in `WardrobeCollectionFrame.ItemsCollectionFrame` (Plätze
`transmog-nav-slot-*`, der gewählte mit `transmog-nav-slot-selected`,
`bags-roundhighlight`), `.ClassDropdown`, `.FilterButton`,
`.PagingFrame`; kein Bild des Spiels mehr groß – der braune Verlauf war
der Schein der Klasse.

Derselbe Bedarf wie bei der Suche nach Gruppe – Fenster in Gold, Inhalt
auf Innenflächen –, deshalb ist `ui/lfg.lua` zu **`ui/calm.lua`**
(`WeintCodex.UICalm`) geworden: `LF.WINDOWS` nennt die Fenster und ihren
Namen im Bericht (`LFGParentFrame`, `PVEFrame`, `CollectionsJournal`).
Die Vorlagen sind seit 6.6.3.3 eine Innenfläche (`W.OWN_BG_PATHS`) und
bekommen damit Schatten und Kante in Gold; der Schein der Klasse ist aus.

**Reiter oben:** `SkinTab` färbte den gewählten Reiter eines
Reitersystems immer in der Klassenfarbe; jetzt trägt er den Akzent des
Fensters (`SkinTabSystems` holt ihn aus dem Stil) – wie die Seitenreiter.
Ob „Gegenstände“ in der Sammlung ein solches Reitersystem ist, zeigte die
Messung nicht; ist es eine eigene Vorlage des Spiels, bleibt sie, wie sie
ist.

**Unverändert:** Plätze samt Goldring am gewählten (Auswahl des Spiels),
Klassenauswahl, Suche, Filter, Blättern, Seitenreiter-Symbol.

### Talente *(6.8.0.3, `ui/talents.lua`)*

Beta-Test: „Die Animation bei dem Talentbaum soll so bleiben, nur der Rest
angepasst an das neue Design.“ **Gemessen** (`/wcui fenster`):
`PlayerSpellsFrame.TalentsFrame` mit `talents-animations-clouds` (2×),
`talent-background-warrior` (3×, seit 6.4.1.2 gedämpft),
`talents-animations-particles` (2×), `Talents-Background-c60`,
`Talents-inner-frame-c60`; `.ButtonsParent` mit den Talenten
(`talents-node-square-*`, `talents-sheen-node`, `talents-arrow-head-*`).

Klassenfarbe (`S.CHARACTER_INFO`, nur für `…TalentsFrame`), in
`W.HOSTED.PlayerSpellsFrame` neben dem Zauberbuch:

- **Animation und Landschaften bleiben** – nichts davon wird angefasst
  (der Test hält Deckkraft und Sichtbarkeit fest).
- **Licht und Kante:** ein Hauch Licht in der Klassenfarbe
  (`GC.classLight`, 180 px) und oben eine Kante (50 %) – wie im
  Zauberbuch. Sie liegen **auf** dem Talentfenster (`BORDER` 7, `ARTWORK`
  7): auf dem äußeren Fenster lägen sie unter den Landschaften und wären
  unsichtbar. Gemessen 05.10.2026 (Bildschirmfoto): Wolken und Funken
  liegen richtig; das Licht ist ein Hauch (7 %).
- **Schein der Klasse aus**, solange die Talente offen sind
  (`TL.GlowOff`; beim Zauberbuch schon seit 6.7.7.0).
- **Namen der Bäume:** welche Zeile ein Name ist, sagt das Spiel –
  `GetTalentTabInfo(i)` für `i = 1 … GetNumTalentTabs()`; beide ersten
  Rückgaben, wenn sie Text sind (Classic: `name, …`; spätere Fassungen:
  `id, name, …`). Gesucht bis alle gefunden sind, höchstens 30
  Durchläufe. Raute und Linie in der Klassenfarbe hinter dem Text (Linie
  140 px, läuft aus, nur links verankert), am Rahmen der Zeile.

**Unverändert:** Talente samt Rahmenfarben (grün, gelb, grau, gesperrt –
sie sagen etwas), Pfeile, Symbole und Punkte je Baum, „Unverteilte
Talentpunkte“, Primär/Sekundär, Suche, „Änderungen anwenden“.

**Nachgemessen (6.8.0.4).** Im Spiel war von 6.8.0.3 nichts zu sehen:
`/wcui fenster` meldete „Bäume keine gefunden“, und das Licht (7 %,
`BORDER` 7) lag unter Wolken und Landschaften. Seitdem:

- **Namen aus drei Quellen:** `GetTalentTabInfo`, `GetSpecializationInfo`
  (beide ersten Rückgaben, wenn Text) und – der Forever-Client nennt die
  Bäume über keine der beiden – die Bäume der **eigenen Klasse** aus
  `data/specs.lua` (`WeintCodex.Specs.ForClass`, `UnitClass("player")`).
  Die Namen dort stehen fest (siehe Kopf der Datei); geraten wird keine
  Lage. Suche bis Tiefe 6.
- **Bericht mit Hinweis:** findet die Suche nicht alle, nennt
  `/wcui fenster` darunter „gesucht: … (aus …)“ und bis zu sechs
  Schriftzeilen des Fensters samt Rahmen – dann sagt die nächste Messung,
  wie die Bäume dort heißen.
- **Licht und Kante über den Wolken:** `OVERLAY` 6/7 des Talentfensters.
  Die Talente liegen in `.ButtonsParent` (Kindrahmen) und damit darüber.
  Licht 16 % über 220 px (`TL.LIGHT_ALPHA`) – über hellgrauem Nebel färbt
  `GC.classLight` (7 %) sichtbar nichts.

**Nachgemessen (6.8.0.5).** Die Namen wurden gefunden („Bäume „Furor“,
„Waffen“, „Schutz““), im Spiel zu sehen war aber nur die Raute: eine
Linie mit 55 % und ein deckender Hauch von 16 % gehen im hellgrauen,
bewegten Nebel unter. Seitdem liegt jede Zeile eines Baums (Symbol, Name,
Linie) auf einem **dunklen weichen Grund** (`GC.shadowSoft` × `TL.BACK`
= 60 %, `ARTWORK` −8 am Rahmen des Namens – über dem Nebel, unter Raute
und Text), die Linie hat 90 % und 200 px, und das Licht oben wird
**additiv** gezeichnet (`ADD`): es hellt den Nebel in der Klassenfarbe auf,
statt ihn nur zu tönen. Die Animation selbst bleibt unberührt – der Grund
deckt nur die Zeile ab, nicht die Bäume. `/wcui fenster` nennt den Rahmen,
an dem die Zeilen hängen.

**Nachgemessen (6.8.0.7).** Der Grund von 6.8.0.5 reichte vom Symbol
bis zum Ende einer 200-px-Linie – rund 330 px, weit rechts über den Baum
hinaus, als harter Balken (Beta-Test: „verrückt nach rechts“). Seitdem:
zwei Verläufe in Schwarz (18 px von null auf 55 %, dann auf null), **feste
Breite** `TL.ROW` = 220 px ab 64 px links vom Namen (das Symbol liegt
darauf) – etwa die Breite eines Baums –, nur links verankert. Die Linie
füllt, was der Name übrig lässt (`TL.LineWidth`), und endet 24 px vor dem
Ende des Grunds. Ob ein Baum breiter oder schmaler ist, weiß das Modul
nicht; es rechnet mit vier Talenten nebeneinander.

### Gespräche in Gold *(6.8.0.4, `ui/gossip.lua`)*

Beta-Test (6.8.0.3, Krieger): über dem Gespräch mit einer Stadtwache lag
ein brauner Verlauf – der **Schein der Klasse** (`W.AddGlow`, 260 px). Ein
Gespräch gehört nicht zur Klasse. **Gemessen** (`/wcui fenster`):
`GossipFrame` mit `.GreetingPanel` (`.ScrollBox.ScrollTarget` mit den
Optionen, Sprechblase Bild 136810; `.ScrollBar` mit
`minimal-scrollbar-*`), `GossipFrameCloseButton`.

`GossipFrame`, `QuestFrame`, `ItemTextFrame` stehen in `S.SCOPES` als
`S.CALM` und in `W.HOSTED` (`WeintCodex.UIGossip`):

- **Grund:** Schein der Klasse aus (`W.HoldGlow` – Stil in Gold), statt
  dessen neutrales Licht (`GC.atmosLight`, 90 px) und oben eine Kante in
  Gold – wie Spielmenü und Dialoge.
- **Gespräch auf Fläche:** Begrüßung und Optionen
  (`GreetingPanel.ScrollBox`) auf der angehobenen Fläche der Register
  (`GC.surfaceRaised`) mit weichem Schatten und Kante in Gold; die
  Bildlaufleiste ist die untere rechte Ecke. Aus, wenn die Liste zu ist.
- **Questtext:** gemessen 05.10.2026 (Quest annehmen) – nichts mehr vom
  Spiel zu sehen außer Bildlauf, Knöpfen und Geld; lesbar. **Bücher,
  Briefe:** ungemessen – nur Grund und Kante, keine geratene Fläche.

**Unverändert:** Texte, Symbole der Optionen, Farben der Quests (samt
`W.LightCodes`), Bildlaufleiste, „Lebt wohl“.

### Händler in Gold *(6.8.0.6, `ui/merchant.lua`)*

Beta-Test (6.8.0.4): „wenn ich beim NPC kaufe oder verkaufe, ist da noch
das alte Design“. **Gemessen** (`/wcui fenster`): `MerchantFrame`,
`MerchantItem1…` mit `…ItemButton`, `MerchantFrameTab1/2`
(`uiframe-tab-left/-right`, `uiframe-activetab-left/-right`),
`MerchantMoneyInset` (Leder, Bild 374154), `MerchantMoneyBg` (Bild
525911, dreiteilig), `MerchantBuyBackItemItemButton`, Reparieren und
„Müll verkaufen“ als Zaubersymbole.

- **Grund:** `S.CALM` – Schein der Klasse aus, neutrales Licht, oben
  Kante in Gold (wie das Gespräch, aus dem man meist kommt).
- **Waren:** eine Fläche (`GC.surfaceRaised`, Schatten, Kante in Gold)
  von `MerchantItem1` bis zur **letzten sichtbaren** Ware – Händler 10,
  Rückkauf 12. Neu verankert nur, wenn die letzte wechselt.
- **Geld:** `MerchantMoneyInset` wird über `W.OwnBackground` eine
  Innenfläche, `MerchantMoneyBg` verliert seine Bilder.
- **Reiter unten:** `W.SkinTab(tab, accent, sel)` – flach wie die Reiter
  oben, gewählt in Gold. Ein PanelTabButton sagt nicht, ob er gewählt
  ist; das Fenster merkt es sich (`selectedTab`, verglichen mit
  `tab:GetID()`). Kein Feld am Reiter wird geschrieben.

**Unverändert:** die Plätze selbst – samt Rot an Waren, die man nicht
benutzen kann (das färbt das Spiel am Platz, es trägt Bedeutung) –,
Symbole, Namen, Preise, Währungen, Reparieren, Müll verkaufen,
Blättern, Rückkauf-Platz.

**Speicher (6.8.0.6):** `K.Border` baute in `SetColor`/`SetShown`/
`SetAlpha` bei jedem Aufruf eine Liste seiner vier Kanten. `SkinTab`
setzt die Randfarbe in jedem Durchlauf – an jedem Reiter jedes offenen
Fensters lief also Müll an. Die Liste wird jetzt einmal gebaut.

### Beute und Optionen *(6.9.0.0, `ui/loot.lua`, `ui/calm.lua`)*

Beta-Test mit `/wcui fenster`: das Beutefenster (`LootFrame`) mit
Metallrahmen, Sand (`UIFrameBackground-NineSlice-*`) und je Gegenstand
einer Karte mit Grund, Rahmen und Etikettrahmen; die Optionen des Spiels
(`SettingsPanel`) mit Metallrahmen, braunem Innenrahmen
(`Options_InnerFrame`) und braunen Kategorie-Balken
(`Options_CategoryHeader_1..3`). Beide stehen jetzt in `W.WINDOWS` und
tragen Gold (`S.CALM`):

* **Beute** (`ui/loot.lua`): Kachel, Titel hell, Licht und Kante in Gold,
  die Liste (`LootFrame.ScrollBox`) auf `surfaceRaised` mit Schatten und
  Kante. Die Karten verlieren Grund, Rahmen **„Normal“** und
  Etikettrahmen – ein anderer Rahmen (Qualität, Maus) und das Etikett
  selbst („Schlecht“) bleiben, ebenso Namen in Qualitätsfarbe.
* **Optionen** (`ui/calm.lua`, `LF.INSETS`): Kategorien links und
  Einstellungen rechts werden Innenflächen mit Kante in Gold; die
  Kategorien sind Abschnitte mit Raute und Linie (`W.HEADER_ATLAS`), der
  Titel „Optionen“ (`NineSlice.Text`) hell. Schalter, Haken, Regler,
  Auswahl, Tastenbelegung, Suche und die Wahl links (`Options_List_Active`)
  bleiben, wie das Spiel sie zeichnet. Geändert werden nur Bilder – kein
  Skript und kein Feld am Fenster (die Optionen tragen geschützte
  Tastenbelegungen).
* Das rote Kreuz zum Schließen bleibt wie in allen anderen Fenstern.

### Makrofenster *(6.9.0.0, `ui/macroframe.lua`)*

Gemessen mit `/wcui fenster`: `MacroFrame` (Marmor, Bild 374155),
`MacroFrameInset` (Leder, 374154), Metallrahmen, Streifen, Portrait,
Steinplätze (Bilder 130764 und 130718, je 18 Plätze plus das gewählte
Makro), das Textfeld im Rahmen des Tooltips, Reiter des Spiels. Gold
(`S.CALM`): Hülle wie jedes Fenster, Liste und Textfeld als Innenflächen
(`LF.INSETS`, Kante in Gold), Plätze flach mit 1 px Rand (Symbol und
Goldrahmen der Wahl bleiben), Reiter flach, der gewählte in Gold. Die
Knöpfe flacht der allgemeine Durchlauf ab. Nur Bilder – Makros anlegen
ist geschützt.

### Handel *(6.9.0.2, `ui/trade.lua`)*

Gemessen mit `/wcui fenster` (Beta-Test 6.9.0.1): `TradeFrame` (Marmor
374155, Trennleiste „!UI-Frame-LeftTile“, Metallrahmen, Streifen, zwei
Porträts RTPortrait1), sechs Innenflächen (Leder 374154, NineSlice
„_UI-Frame-InnerTopTile/BotTile“), je Seite sieben Plätze mit Bildern
136796 und 130766 am Platz, 130841 und 130718 am Knopf (je 14×), 137072
am siebten Platz („Wird nicht gehandelt“), Grund des Gelds beim
Gegenüber (`TradeRecipientMoneyBg`, 525911), Knöpfe mit 130826/130828.
Gold (`S.CALM`): Hülle wie jedes Fenster (`W.WINDOWS`), Kante oben in Gold,
die beiden Namen hell; Innenflächen über `.Bg` + `.NineSlice` erkannt
(`W.OwnBackground`, Kante und Schatten aus `ui/calm.lua`), das Geld
ebenso. Plätze (`TR.SLOT_FILES`) aus, der Knopf (130718) flach mit 1 px
Rand; das Namensfeld (136796) wird eine flache Leiste.
**Das Symbol eines Gegenstands bleibt immer:** Symbolregionen (`.icon`,
`.Icon`, „…IconTexture“) werden nie angefasst, und eine ausgeblendete
Region, die später ein anderes Bild zeigt, wird wieder sichtbar
(`TR.hidden`, je Durchlauf geprüft). Ungemessen: welches der drei Bilder
Rand, Stein oder leerer Platz ist (alle gehen), und ob „Handeln“ und
„Abbrechen“ Left/Middle/Right tragen (dann flach).

### Auktionshaus *(6.9.0.4, `ui/auction.lua`)*

Gemessen mit `/wcui fenster` (Beta-Test 6.9.0.3, Reiter „Kaufen“):
`AuctionHouseFrame` (Marmor 374155, Metallrahmen, Streifen, Porträt), die
Kategorien links („auctionhouse-nav-button“, 9×) auf
„auctionhouse-background-categories“, die Ergebnisliste auf
„auctionhouse-background-index“, Spaltenköpfe aus Holz (Bild 131139, 9×)
mit Sortierpfeil (136580), Reiter „uiframe-tab-*“, Geld unten links
(`MoneyFrameBorder` 525911, `MoneyFrameInset` 374154), „Suchen“
(130828). Gold (`S.CALM`, Gast in `ui/calm.lua`): Hülle wie jedes
Fenster; Kategorien als kleine Kacheln wie an Gilde & Communitys
(`W.NavEntry`, die gewählte mit Rand in Gold); jeder Grund
„auctionhouse-background-*“ weg, an seiner Stelle eine Innenfläche mit
Schatten und Kante in Gold; Spaltenköpfe flach mit 1 px Rand, der
Sortierpfeil bleibt; Geld als Innenflächen; Reiter flach, der gewählte in
Gold. Nur Bilder – Bieten und Kaufen sind geschützt. Gemessen 05.10.2026:
„Kaufen“ mit leerer Liste ohne Rest des Spiels (die feinen Innenränder
der Listen bleiben). Ungemessen: „Verkaufen“, „Auktionen“ und die Zeilen
einer gefüllten Liste.

### Bank *(6.9.1.1, `ui/bank.lua`)*

Gemessen mit `/wcui fenster` (Beta-Test 6.9.1.0): `BankFrame` (Marmor
374155, Metallrahmen, Porträt, Streifen, „bank-frame-background“,
„bank-divider“), `BankPanel.EdgeShadows` („_bank-frame-horiz-shadow“,
„!bank-frame-vert-shadow“), 48 Plätze („bags-item-bankslot64“,
„bank-frame-item-slotframe“, Rand Bild 130718), acht Taschenplätze
(„bank-frame-bag-slot-bg“, „bank-frame-bag-slotframe“, Schloss
„bankslot-icon-lock“), Geld (`BankPanel.MoneyFrame.Border`, 525911),
Seitenreiter („common-sidetab“). Gold (`S.CALM`, Gast in `ui/calm.lua`):
Hülle wie jedes Fenster; der Grund weg, an seiner Stelle eine Innenfläche
mit Schatten und Kante in Gold; Trennleiste und Randschatten weg; Plätze
und Taschenplätze flach mit 1 px Rand wie im Handel – Symbol, Rand der
Qualität, Überlagerung und das Schloss eines ungekauften Platzes bleiben,
und was später ein anderes Bild zeigt, wird wieder sichtbar; Geld als
Innenfläche; Seitenreiter als Kacheln, der gewählte in Gold. Nur Bilder.

**Gildenbank** (`GuildBankFrame`, erst beim Öffnen geladen): Hülle und
Gold über `W.WINDOWS`/`ui/calm.lua`, seit 6.10.4.2 dazu aus Bausteinen
(`WeintCodex.UIGuildBank` in `ui/bank.lua`). Gemessen 05.10.2026 (ohne
Befugnis für die Fächer): Reiter unten `GuildBankFrameTab1–4`
(„uiframe-tab-*“) → flach, gewählt nach `selectedTab`; Goldrahmen um
„Verfügbarer Betrag“ (525911, `GuildBankFrameLeft/Middle/Right`) → Leiste
ohne Rand; goldene Flügel am Wappen (132069, `Emblem.Left/Right`) → weg.
Seit 6.10.4.3 auch das Wappen selbst (`GuildBankEmblemBackground*`,
`GuildBankEmblem*`, `GuildBankEmblemBorder*`, je Ecke) – Beta-Test: ohne
Flügel ragte es allein über die Kachel und „sieht oben in der Mitte
ziemlich blöd aus“. In Gilde & Communitys bleibt es (dort im Fenster).
**Ungemessen:** Fächer und Plätze – `/wcui fenster` mit Befugnis.

### Post *(6.9.1.2, `ui/mail.lua`)*

Gemessen mit `/wcui fenster` (Beta-Test 6.9.1.1, beide Reiter):
`MailFrame` (Marmor, Metallrahmen, Streifen, Symbol des Briefkastens
`PortraitContainer` 136382), `MailFrameInset` (Leder 374154), Pergament
im Posteingang (`InboxFrame`, 530419) und hinter dem Brief
(`SendMailScrollFrame`, 136859/136860), Rahmen der Zeilen (`MailItem1`,
136383), Anhänge (`SendMailAttachment1`: Stein 130862, Rand 130718),
Eingabefelder mit Goldrand (130975, An/Betreff/Geld), Trennleisten
(`SendMailFrame`, 130968), Geld (`SendMailMoneyBg`, 525911), Reiter
(`MailFrameTab1/2`, „uiframe-tab-*“). Gold (`S.CALM`, Gast in
`ui/calm.lua`): Pergament weg, an seiner Stelle Innenflächen – die Schrift
des Briefs (`SendMailBodyEditBox`) war auf Pergament dunkelbraun und wird
hell, aber erst, wenn das Pergament wirklich weg ist; Zeilen- und
Anhangknöpfe flach mit 1 px Rand, Symbole bleiben; Felder als flache
Leisten; Trennleisten und Briefkasten weg; Geld und Innenfläche wie
überall; Reiter flach, der gewählte in Gold. Nur Bilder und Schriftfarben.

**Fläche nie über das Fenster (6.10.4.2).** Beta-Test: „ein
transparenter Rahmen, der neben dem Fenster liegt“. Das Pergament des
Posteingangs ist ein Bild von 512 × 512 und ragt über das Fenster; der
Rest war durchsichtig, unsere Innenfläche an seiner Stelle nicht.
`CP.Clamp` (`ui/calmparts.lua`) schneidet jede Innenfläche der Art `bg`
am Fenster ab: am Bild verankert, mit Abständen, wo es übersteht – beim
Ziehen gleich, gesetzt nur bei Änderung. Gilt für jedes Fenster aus
Bausteinen.

**Geöffneter Brief** (`OpenMailFrame`): nur Hülle und Gold – ungemessen;
sein Pergament sagt `/wcui fenster` bei offenem Brief.

### Kontakte *(6.10.1.0, `ui/friends.lua`)*

Das erste Fenster, das von Anfang an aus Bausteinen besteht
(`ui/calmparts.lua`). Gemessen mit `/wcui fenster` (Beta-Test 6.10.0.0,
Reiter „Freunde“): `FriendsFrame` (Marmor 374155, Metallrahmen
„UI-Frame-Metal-*“, Porträtring, Streifen, Symbol 526421),
`FriendsFrameInset` (374154), Zeilen der Liste (Schein 136809),
`FriendsFrameAddFriendButton` (rot, 130828/130826),
`FriendsFrameBattlenetFrame` (blauer Kasten 632259),
`FriendsTabHeader.TabSystem` („uiframe-tab-*“),
`FriendsFrameStatusDropdown` („common-dropdown-textholder“).

| Teil | Wer | Was |
|---|---|---|
| Metall, Ring, Streifen, rote Knöpfe, Reiter oben | `W.WINDOWS` | weg bzw. flach, der gewählte Reiter in Gold |
| Symbol oben links (526421) | `decor` | weg |
| BattleTag (632259) | `field` | flache Leiste mit 1 px Rand |
| Status („common-dropdown-textholder“) | `field` | flache Leiste |
| Innenfläche der Liste | Bausteine | Innenfläche (`InsetFrameTemplate`) |
| Zeilen | – | bleiben: Farbe (BattleTag, Charakter, offline) und Schein unter der Maus sagen etwas |
| Reiter unten (`FriendsFrameTab1–4`) | `tabs` | flach, der gewählte in Gold; fehlende fallen heraus |

**Gemessen 05.10.2026:** „Kürzliche Verbündete“ und „Schlachtzug“ ohne
Rest des Spiels – was dort an Bildern bleibt, ist Inhalt (Einladen-Knopf
je Zeile, Trennlinien zwischen Name und Stufe, Häkchen „Alle Assistent“).
**Ungemessen:** Ignorierliste – Hülle und Gold; was dort alt aussieht,
sagt `/wcui fenster` auf dem Reiter.

**Das neue Kontaktfenster (6.20.0.0).** Blizzard hat die Kontakte neu
gebaut: `SocialUIFrame`, Reiter rechts statt unten, eine Karte je Freund,
Suche und Filter. Beta-Test: „Blizzard hat das Kontaktfenster neu gemacht.
Daher muss das angeglichen werden.“ – `/wcui fenster` fand es, aber in
keiner Liste: Metall, Porträt, roter Knopf und goldene Seitenreiter standen
alle als „SOLLTE WEG SEIN“ da. `FriendsFrame` bleibt eingetragen; was der
Client nicht hat, fällt heraus. Gemessen 07.10.2026 am Reiter „Freunde“:

| Teil | Wer | Was |
|---|---|---|
| Metall, Porträtring, `SocialUIFrameBg`, roter Knopf, Seitenreiter („common-sidetab*“), Kopfzeile der Liste | `W.WINDOWS` | Kachel, Knopf flach, Reiter als Kachel – der gewählte in Gold (über `selTex`, gemessen eindeutig) |
| Symbol oben links (526421) | `decor` | weg |
| Verlauf oben/unten („friends-frame-topTexBG“/„-bottomTexBG“) | `decor` | weg |
| Band hinter der BattleTag („friends-frame-infoBG“) | `decor` | weg |
| Blauer Kasten der BattleTag (632259) | `strip` | Leiste ohne Rand an seiner Stelle – nicht `field`: der Kasten liegt am Rahmen der ganzen Zeile (Status, BattleTag, Menü), die wäre mit Rand umzogen worden |
| Status („common-dropdown-textholder“), Suchfeld („common-searchbar-a“) | `field` | flache Leiste |
| Linien über/unter der Liste („perks-divider-short“) | `decor` | weg |
| Filterknopf („common-dropdown-b-button“) | – | bleibt: der Pfeil ist Teil des Bildes |
| Karten je Freund („friends-card-*“), Knopf zum Einladen | – | bleiben: grau heißt offline, die Wahl ist zu sehen; Tiefe 3, die Karten werden im Takt gar nicht abgelaufen |

Verschiebbar wie das alte (`MW.WINDOWS`), Licht und Kante in Gold über
`ui/calm.lua`. Eine Innenfläche hat das neue Fenster nicht (die Liste liegt
auf der Kachel) – `/wcui fenster` sagt dort „keine gefunden“, das ist
richtig. **Ungemessen:** die Reiter „Kürzliche Verbündete“, „Schlachtzug“,
„Anfragen“, und wie die Karten auf der Kachel wirken.

**Kopfzeile durchgestrichen (6.21.0.0, Beta-Test „bei Freundesliste 0/2 ist
das durchgestrichen“).** Raute und Linie einer Listen-Kopfzeile
(`W.ListHeader`) hängen am Ende des Titels. Als Titel galt die erste
Textzeile des Rahmens – trägt die Kopfzeile vor ihrem Text eine leere,
stand die Raute am Anfang der Zeile und die Linie lief durch den Text.
Jetzt: Titel ist eine Zeile **mit** Text (`HeaderTitle(f, true)`; ist die
gewählte später leer, wird neu gewählt), die Verzierung beginnt hinter dem
**letzten** Text der Zeile („Freundesliste“ und „0/2“ können zwei sein),
und ohne Text gibt es keine (`d.bare`). `/wcui fenster` nennt je Abschnitt
Titel und den Text, hinter dem es beginnt. Ob die leere Zeile wirklich die
Ursache war, ist nicht gemessen – der Bericht sagt es beim nächsten Mal.

### Lehrer *(6.10.1.0, `ui/classtrainer.lua`)*

Gemessen mit `/wcui fenster` (Beta-Test 6.10.0.0, Magierlehrer), die
Dateinummern aufgelöst mit der Dateiliste der Community
(`wowdev/wow-listfile`), der Aufbau aus dem Quelltext des Spiels
(`Blizzard_TrainerUI.xml`, Mainline).

**Ein Bild, vier Rollen.** 404984 (`classtrainerframe/trainertextures`)
ist Pergament (`ClassTrainerFrame.BG`), Grund jeder Zeile
(`NormalTexture`), Schein unter der Maus (`HighlightTexture`) und
Markierung der gewählten Zeile (`selectedTex`) – nur andere Ausschnitte.
`/wcui fenster` zählt gleiche Bilder fensterweit zusammen („10×“) und
nennt den ersten Besitzer; nach Bildnummer zu sortieren wie an der Post
hätte die Markierung mitgenommen. Deshalb im `after` nach Rolle:

| Rolle | Was |
|---|---|
| Pergament (`BG`) | weg, darunter die Innenfläche |
| Grund der Zeile (`NormalTexture`) | weg, die Zeile flach mit 1 px Rand – Zeilen der `ScrollBox` (wiederverwendet: zeigt eine Zeile ein anderes Bild, wird es wieder sichtbar) und `skillStepButton` |
| Markierung, Schein, Grau (`disabledBG`), Symbol, Schloss | bleiben |
| Geldrahmen (`ClassTrainerFrameMoneyBg`, 237619) | weg, eine Leiste auf Ebene −6 am Fenster – eine Leiste der Bausteine (−8) läge unter der Kachel (−7) |

Metall, Ring, Porträt (`PortraitContainer`, ganz), Streifen, Knopf
„Ausbilden“: `W.WINDOWS`. Der Knopf „Optionen“ (Filter) bleibt wie in den
anderen Fenstern. **Berufslehrer** (gemessen 05.10.2026, Schmiedekunst):
oben die Leiste der Fertigkeit `ClassTrainerStatusBar` – Rahmen
`…Left/Middle/Right` (410251), Füllung UI-StatusBar (136570) in Blau. Seit
6.10.4.6 Rahmen weg, Füllung flach (`K.BAR_TEXTURE`) in Gold
(`frameAccent`, je Durchlauf nachgefärbt – das Spiel färbt beim
Aktualisieren neu), dunkle Rinne, 1 px Rand. Der Rest wie beim
Klassenlehrer; die gewählte Zeile trägt den goldenen Schein. 6.10.4.7
nahm auch `ClassTrainerStatusBarBackground` weg (gemessen mit 6.10.4.6,
Angeln 1/75: eine blaue Farbfläche des Spiels auf `BACKGROUND` 0, über
unserer Rinne). **Seit 6.10.4.8 wieder Blau** (Beta-Test: dunkel schlecht
zu erkennen, kein Wiedererkennungswert): Farbe der Füllung und blaue
Fläche bleiben die des Spiels, kein Nachfärben; weg bleibt nur der
Rahmen, flach bleibt die Füllung. Blau ist hier keine zweite Akzentfarbe,
sondern das Erkennungszeichen der Leiste – darum aus dem Spiel und nicht
als Ton in `core/ui.lua`.

### Fenster verschieben *(6.10.4.0, `ui/movewindows.lua`)*

Beta-Test: wie MoveAny, „nur Fenster, die man öffnet“, **ohne
Einstellung**, von vornherein an – auch ohne Hauptschalter der
Oberfläche (verschoben wird nur, was jemand zieht). MoveAny ist „All
Rights Reserved“: Verhalten übernommen, kein Code.

| Was | Wie |
|---|---|
| ziehen | linke Maustaste auf freier Stelle (Titel, Rand); am Bildschirm gehalten; danach `SetUserPlaced(false)` und Anker `TOPLEFT` an `UIParent BOTTOMLEFT` |
| solange offen | `MW.open[f] = { x, y }` (obere linke Ecke, nicht gespeichert); gesetzt bei `OnShow` und nach `UpdateUIPanelPositions` (ein zweites Fenster geht auf); nicht beim Ziehen, nicht bei vergrößerter Karte |
| zu (6.10.4.1) | an den Platz des Spiels (`MW.default`, erster Anker, gemerkt solange er nicht unserer ist) – nur wenn verschoben; geschützt im Kampf: danach. Beta-Test: „wieder dort, wo es eigentlich sein sollte“. Die dauerhaften Plätze von 6.10.4.0 (`ui.windowPos`) löscht `MW.Forget` beim Start |
| Kampf | geschützte Fenster weder ziehen, setzen noch einrichten; `PLAYER_REGEN_ENABLED` holt nach |
| zurück | Umschalt + Rechtsklick; `/wcui fenster zurück` alle offenen |
| welche | `MW.WINDOWS`, nur oberste (Eltern `UIParent`); `ADDON_LOADED` nimmt nachgeladene dazu |
| Vorrang | MoveAny oder BlizzMove geladen: WeintCodex tut nichts |
| Weltkarte (1.0.10.10) | seit 1.0.6.6 nicht mehr (Platz eines Addons verunreinigt ihren Aufbau, „Blockiert: SetPassThroughButtons“ im Kampf); auf Wunsch wieder mit Schalter „Weltkarte verschiebbar“ (Seite „Karte“, `comfort.mapMovable`, ab Werk aus, Warnung im Text): `MW.MapAllowed`, ohne Schalter weder ziehen noch setzen, Umlegen richtet ein bzw. setzt zurück (`K.Listen`) |

**Gemessen (05.10.2026, Client 1.60.1):** Ziehen, Schließen, Zurück an den
Platz des Spiels – außerhalb des Kampfes blockiert nichts. Im Kampf
ungemessen (geschützte Fenster warten ohnehin bis danach).

### Markieren per Mouseover *(6.10.4.1, `ui/hovermark.lua`)*

Beta-Test: „in einer Instanz per Mouseover über die Namensplakette die
NPCs markieren, einstellbar in WCui“. Seite **Automark** im Komfort.

**Nur Drüberfahren geht nicht:** Markieren ist für Addons geschützt
(gemessen 6.9.0.1, siehe Automark). Deshalb Maus über den Gegner **und
eine Taste**:

| Teil | Wie |
|---|---|
| Taste | `markHoverKey` (Standard `BUTTON3`, mittlere Maustaste), `SetOverrideBindingClick(…, true, …)` auf `WeintCodexHoverMarkButton` – nur wo markiert wird (`markHoverWhere`: Dungeons und Schlachtzüge / nur Dungeons / überall), nur außerhalb des Kampfes gesetzt und entfernt |
| Makro | `/tm [@mouseover,harm,nodead] n`, vorbereitet bei `UPDATE_MOUSEOVER_UNIT` |
| welche | erste freie in Totenkopf → Stern (`markHoverUse1..8`, unter „Erweitert“), ohne Tank/Heiler von Automark (nur wenn Automark an) |
| doppelt | je GUID gemerkt; schon von uns markiert → leeres Makro (dieselbe nähme sie ab). Von anderen gesetzte kennt Lua nicht (Index geheim) |
| Kampf | `PLAYER_REGEN_DISABLED` leert das Makro – im Kampf darf es sich nicht ändern, die Markierung wanderte sonst; ein Druck sagt es einmal |
| frei | nach dem Kampf: wer tot ist oder keine Plakette hat; Gebietswechsel: alle |

**Gemessen (05.10.2026, Client 1.60.1):** `/tm` aus dem Makro markiert, und
die Vorrang-Belegung auf der mittleren Maustaste greift.

### Würfeln um Beute *(6.10.3.1, `ui/lootroll.lua`)*

`GroupLootFrame1..4` (Bedarf/Gier/Passen) sind kein Fenster aus
`W.WINDOWS`: ein Toast, den das Spiel über `GroupLootContainer`
stapelt. Gestaltet einmal je Rahmen aus `W.Apply` (wie die Dialoge,
`W.SkinPopup`), Gold (`S.CALM`).

| Teil | Was |
|---|---|
| `.Background`, `.Border` (`Interface\LootFrame\LootToast`) | weg; Kachel, Licht und Kante in Gold |
| Symbol, `IconFrame.Border` (`loottoast-itemborder-*`) | beschnitten; Rand des Spiels weg, 1 px in der Qualität ab „Selten“, sonst schwarz – wie in den Taschen |
| `.Name` | Schrift der Oberfläche, 134 px; die Farbe der Qualität setzt das Spiel |
| `.Timer` | flach in Gold, dunkle Rinne, 1 px Rand; **bei jedem Zeigen über die Kachel** – das Spiel setzt sie in `GroupLootFrame_OnShow` eine Ebene unter das Fenster, wo der Toast ein Loch hatte |
| Bedarf, Gier, Passen, Transmog, Würfel-Animation | unverändert |

**Ungemessen.** Gebaut nach `Blizzard_UIPanels_Game/Mainline/GroupLootFrame.xml`
und einem Bildschirmfoto; `/wcui fenster` im Beta-Test kam zu spät (nur
`BottomManagedFrameContainer`, kein Bild). Über einem laufenden Wurf nennt
`/wcui fenster` jetzt auch die Zeile „Würfeln um Beute“. `BonusRollFrame`
(Bonuswurf) ist nicht gestaltet – ob Forever ihn hat, ist offen.

### Symbol an der Minikarte *(6.9.0.0, `ui/launcher.lua`)*

Mit Oberfläche ein zweites Symbol („WeintCodexUI“, seit 6.9.0.3 das
WCUI-Logo, vorher ein Zahnrad) neben dem von WeintCodex: Linksklick `/wcui`, Rechtsklick Gestaltungsmodus (nie im
Kampf). Ohne Oberfläche gibt es keins; der Hauptschalter blendet es
sofort ein oder aus (`K.Listen`, `general.enabled`). Abschaltbar auf
`/wcui` → Allgemein, gespeichert in `ui.launcher` (dort führt LibDBIcon
auch den Platz). Über LibDBIcon landet es auch in der Knopfspalte der
Minikarte.

**Das Logo** *(6.9.0.3)* – vom Projektinhaber vorgegeben, Quelle
`.github/scripts/logo/wcui.png`, gebaut mit `.github/scripts/make_logo.py`:
`media/ui/logo_32.tga` (Minikarte, ganz gezeigt über `iconCoords =
{0,1,0,1}`, und im Tooltip) und `logo_64.tga` (oben links im
Willkommens-Assistenten, 64 px; vor „WeintCodex“ in der Seitenleiste von
`/wcui`, 40 px). Sparsam eingesetzt, mit Absicht: ein Wappen mit Grün,
Violett und rissigem Gold ist ein Markenzeichen, keine Fläche – auf
Hintergründen oder in Fenstern des Spiels widerspräche es der ruhigen
Oberfläche. `load_test.lua` prüft, dass jede Grafik, die `ui/` über
`K.MEDIA` anfordert, in `media/ui` liegt.

### Brücke zum Bearbeitungsmodus des Spiels *(6.9.0.5, `ui/editmode.lua`)*

Zwei Modi, zwei Zuständigkeiten: der **Gestaltungsmodus** verschiebt, was
WeintCodex baut (Einheiten- und Gruppenrahmen, Schadensanzeige,
Questpfeil, Taschen …); der **Bearbeitungsmodus des Spiels**, was das Spiel
stellt – Aktionsleisten, Minikarte, Buffs, Questliste,
Abklingzeitmanager, Chat, die Gruppenrahmen des Spiels. WeintCodex
schreibt dessen Einstellungen nicht (ein Addon, das sie schreibt, macht
den Modus kaputt, siehe Einrichtung). Bis 6.9.0.4 stand dafür nur ein Satz
„Esc → Bearbeitungsmodus“ da; jetzt führt ein Knopf hinüber:

* in der Leiste des Gestaltungsmodus („Bearbeitungsmodus des Spiels“,
  die Leiste wird so breit wie ihre Knöpfe),
* auf `/wcui` → Allgemein neben „Gestaltungsmodus“,
* auf jeder Seite, deren Rahmen das Spiel stellt: Aktionsleisten (zwei
  Seiten), Minikarte, Questliste, Abklingzeitmanager, Gruppenrahmen –
  `Builder:GameEditMode(note)` (Satz + Knopf) bzw. `gameEditMode = true`
  an einer Knopfzelle.

**Zurück:** Wer aus dem Gestaltungsmodus oder dem Einstellungsfenster
kam, ist nach dem Schließen wieder dort (`E.bridge.from`), aus dem Fenster
auf derselben Seite; kam man über Fenster → Gestaltungsmodus, geht nach
„Fertig“ auch das Fenster wieder auf (`reopen`). Solange der Modus des
Spiels offen ist, steht darunter eine kleine Leiste
(`WeintCodexGameEditBar`, nur mit Oberfläche): wohin Schließen führt, und
der **Knopf zurück** „Zum Gestaltungsmodus“ – auch für den, der über Esc
hineinkam. Gesetzt als Zahlen unter dem Fenster des Spiels, nicht daran
verankert (ein Rahmen, der an einem des Spiels hängt, erbt dessen Schutz).
Geht der Modus nicht auf (Kampf, kein Befehl), ist man nach 0,3 s wieder,
wo man war, mit einem Satz im Chat.

**6.9.0.7, Beta-Test – Rückweg ins Fenster ging verloren.** Das Spiel
schließt beim Öffnen seines Bearbeitungsmodus selbst Fenster, auch das
Einstellungsfenster (es steht in `UISpecialFrames`, damit Esc es
schließt). Bis 6.9.0.6 sah der Knopf erst *nach* dem Klick nach, woher man
kam – da war das Fenster schon zu und der Rückweg leer. Jetzt zwei
Schritte: `E.NoteOrigin` im `PreClick` merkt den Ausgangsort samt Modul,
Seite und Bildlauf des Fensters (`O.Where`), `E.MakeRoom` im `PostClick`
räumt auf. Zurück geht es mit `O.Return` genau auf diese Seite und
Bildlaufposition – auch über den Umweg Gestaltungsmodus → „Fertig“
(`E.reopenWhere`). `load_test.lua` bildet das Schließen durch das Spiel
nach.

**Wie zurück:** WeintCodex schließt den Modus des Spiels nie selbst
(`HideUIPanel` aus Addon-Code: Taint, und die Rückfrage bei
ungespeicherten Änderungen käme womöglich nicht). Über dem Knopf liegt ein
`SecureActionButtonTemplate` mit `type = "click"` und `clickbutton =
EditModeManagerFrame.CloseButton` – das Spiel schließt, als hätte man sein
X angeklickt, samt Rückfrage. `PreClick` merkt den Rückweg (`design`, aus
dem Fenster gekommen: `reopen`), aufgehen tut der Gestaltungsmodus erst in
`OnHide` – bricht man die Rückfrage ab, bleibt alles, wie es war, bis man
schließt. Ohne `CloseButton` merkt der Knopf nur den Rückweg und sagt im
Chat, was zu tun ist. Weil die Leiste damit einen geschützten Knopf trägt,
blendet WeintCodex sie beim Kampfbeginn aus (`PLAYER_REGEN_DISABLED`, vor
der Sperre), sonst erst nach dem Kampf.

**Wie geöffnet wird:** Gibt es den Befehl des Spiels (`SLASH_EDITMODE1`
samt `SlashCmdList.EDITMODE`), liegt über dem Knopf ein
`SecureActionButtonTemplate` mit `type = "macro"`,
`macrotext = "/editmode"` – das Spiel öffnet seinen Modus selbst, kein
Addon-Code ruft `EditModeManagerFrame` auf (Taint: über ihn ordnet das
Spiel geschützte Leisten). Platz gemacht wird erst in `PostClick`, weil
der Knopf in der Leiste liegt, die dabei zugeht. Ohne Befehl öffnet
WeintCodex direkt (`ShowUIPanel`). Welcher Weg gilt, sagt `/wcui
einrichten prüfen` (letzte Zeile). **Ungeprüft auf Forever:** ob es
`/editmode` gibt, ob der direkte Weg Folgen hat und ob das Fenster des
Spiels sein X als `CloseButton` führt.

### Nächste Fenster

Vorgesehen: Berufsübersicht (nach Messung), Gilde (mittlere Atmosphäre), Talente
(Klassenfarbe). Migrieren heißt: Name in
`S.SCOPES`, ein Modul nach dem Muster von `ui/reputation.lua` nur dort,
wo das Fenster mehr braucht als die Bausteine.

## Breitbild (6.29.10.0)

Die Höhe der Oberfläche ist mit Skalierung 1 immer 768 Einheiten, die
Breite folgt dem Seitenverhältnis (1365 auf 16:9, ~1835 auf 3440 × 1440,
~2731 auf 32:9). `K.WideInset()` (`ui/layout.lua`) liefert den Versatz,
um den alles rückt, was am linken oder rechten Rand von UIParent hängt –
`K.Layout` und `ES.Target` (`ui/setup.lua`) wenden ihn über
`K.WideShift(relPoint, rel)` an; Plätze an der Mitte oder an einem anderen
Rahmen (`rel`) nie. Wahl `general.wideArea`: „169“ (ab Werk), „219“
(Verhältnis 3440/1440 – „21:9“ ist eigentlich 43:18) oder „edge“. Wirkt
nach dem Neuladen; die Rahmen des Spiels erst mit `/wcui einrichten`, weil
sie im Layout des Bearbeitungsmodus stehen. Gespeicherte Positionen gehen
vor. Im Spiel ungeprüft.

## Klickzauber-Tasten nach dem Einloggen, Bearbeitungsmodus dazu (6.29.11.0)

* Tastatur-Belegungen der Klickzauber werden nach jedem `UPDATE_BINDINGS`
  geprüft (`CC.KeysIntact`, `GetBindingAction(key, true)`) und bei Bedarf
  neu gelegt – mit Vorrang. Grund: nach dem Einloggen waren sie weg
  (Spielerbericht), vermutlich weil das Spiel seine Belegung nach
  `PLAYER_ENTERING_WORLD` lädt.
* Gestaltungsmodus: „Rahmen des Spiels: an/aus“ öffnet den
  Bearbeitungsmodus des Spiels **zusätzlich** (`E.AttachGame(button, true)`)
  und schließt ihn über dessen X (`E.AttachGameClose`,
  `E.SyncGameToggle`). Solange der Gestaltungsmodus offen ist, gibt es keine
  Leiste unter dem Fenster des Spiels (`E.ShowStrip`).

## Gruppenwerkzeuge (6.29.13.0)

`ui/raidtools.lua` ersetzt das ausklappbare Menü des Spiels links
(`CompactRaidFrameManager`). Markieren nur über geschützte Makroknöpfe
(`/tm`, `/wm`, `/cwm`), alles andere über ungeschützte Funktionen des
Clients. Sichtbar nur in der Gruppe (und im Gestaltungsmodus, Mover
`raidtools`, Platz in `K.LAYOUT`). Mouseover nur als Deckkraft, Einklappen
nur außerhalb des Kampfes – die Fläche trägt geschützte Knöpfe.
Einstellungen `rt*` bei den Gruppenrahmen, Seite „Gruppenwerkzeuge“ als
Reiter dort (die Seitenleiste fasst kein weiteres Modul). Läuft mit der
Oberfläche, auch wenn die Gruppenrahmen aus sind. Im Spiel ungeprüft:
ob `/wm` auf Forever die Zielmarke zum Platzieren öffnet, und ob
`CompactRaidFrameContainer` am Menü hängt (`RT.blizzardWay`).

## Glanz überall (6.43.0.0)

`ui/glanz.lua` (`WeintCodex.UIGlanz`) gibt jedem angemeldeten Balken, was die
Plaketten seit 6.8.1.0 haben: Schimmer (Animation des Spiels, abgeschnitten am
Balken, je Balken versetzt gestartet), Gleiten (`SetValue` mit
`Enum.StatusBarInterpolation`, sonst Sprung) und – bei Leben – die
Schadensspur (eigener StatusBar eine Ebene unter dem Balken; ein Grund, der am
Balken selbst hängt, zieht mit `GZ.Bar(bar, area, "health", bg)` darunter).
Angemeldet: Einheitenrahmen (Leben, Kraft), Gruppenrahmen, Schadensanzeige
(gleitet nur, solange dieselbe Person in der Zeile steht), Zauberleiste (nur
Schimmer), Erfahrungsbalken. Neue Einheit im Balken (`GZ.Changed`, GUID):
Sprung ohne Spur. Werte bleiben unberührt (geheim möglich), kein Lua je Bild,
der einzige Takt läuft nur, solange eine Spur wartet. Standard: **aus**;
Seite „Glanz“ unter Allgemein (`ui/glanzpage.lua`, seit 6.44.0.0; vorher Komfort, Werte ziehen einmal um): an/aus, je Bereich, je Wirkung,
Stärke, Ruhe, Dauer. Farben `GameColors.glanzSheen`/`glanzTrail`.

**Balkentexturen (6.44.0.0):** `K.BAR_STYLES` – Glanz, Flach, Verlauf und sieben
eigene (`media/ui/bar_*.tga`, erzeugt von `make_ui_media.py`, `make_bar_styles`).
Gewählt unter Allgemein › „Balkentextur – gilt für alle Balken“, mit Vorschau
in der Liste (`item.texture` in `OpenDropMenu`/`CreateDropdown`). Die Lichtkante
oben nur bei Glanz und Verlauf.

## Fehler zum Kopieren (6.50.0.0)

`ui/errors.lua` (`WeintCodex.UIErrors`) hängt sich vor den Fehlerweg des Spiels
(`seterrorhandler`, der vorige wird **immer** weitergerufen; beim Einloggen erneut
davor, falls BugGrabber übernommen hat) und fängt **nur** Fehler, deren Text oder
Aufrufkette „WeintCodex“ nennt, dazu `ADDON_ACTION_BLOCKED/FORBIDDEN` mit Addon
„WeintCodex“. Gleiche Fehler werden gezählt (Schlüssel ohne Adressen), die letzten
20 bleiben in `SavedData.errors`. Je neuem Fehler einmal je Sitzung das Fenster von
`/wcui fenster` (`K.ShowReport`) mit Fassung, Spiel-Build, Sprache, Klasse/Stufe/
Gebiet, Anzahl, Zeiten und gekürzter Aufrufkette – nie im Kampf, dann danach.
`/wcui fehler` zeigt alle, `/wcui fehler leeren` löscht. Schalter `comfort.errorCatch`
(an), Seite Komfort › Anzeigen.

## Segen verteilen (Paladin, `ui/paladinbuffs.lua`)

Seite „Segen“ im Komfort (Thema Kampf und Gruppe, Rang 13.5), von Haus aus
aus, nur für Paladine. Nach dem *Verhalten* eines bekannten Paladin-Addons
(„All Rights Reserved“ – kein Code, keine Daten, keine Bilder; in
Spielertexten nicht genannt).

- **Zuweisung:** je Klasse (alle neun, Schamane für beide Fraktionen) ein
  Segen (`bless_<KLASSE>`), unter „Erweitert“ Vorrang je Rolle
  (`blessRole_TANK/HEALER/DAMAGER`, „Wie die Klasse“) und die Restzeit, ab
  der neu gesegnet wird (`blessRefresh`, Minuten). Rolle nur vom Spiel
  (`UnitGroupRolesAssigned`), nie geraten. Nicht gelernt → Segen der Klasse
  → Macht. Ein Tank bekommt nie Rettung (`PB.Want`).
- **Raenge:** Ketten aus `data/trainer.lua` über `requiredIds`, die großen
  Segen aus Classic (`PB.GREATER`) ausgelassen – Forever hat keine. Höchster
  gelernter Rang über `IsPlayerSpell`/`IsSpellKnown`. Auren über den Namen
  des Zaubers (wie `ui/bufftimes.lua`), nur außerhalb des Kampfes;
  unlesbar = „unklar“, nie „fehlt“. Selbst Gezaubertes wird 60 min gemerkt.
- **Knopf:** `WeintCodexBlessButton` (SecureActionButtonTemplate); `PreClick`
  setzt außerhalb des Kampfes `type/spell/unit` auf das nächste
  Gruppenmitglied ohne Segen (tot, offline, außer Reichweite übersprungen;
  Reichweite unbekannt → versucht). Im Kampf tut er nichts. Rahmen
  `paladinbuffs` (verschiebbar, `ui/layout.lua`), Tastenbelegung
  `CLICK WeintCodexBlessButton:LeftButton` in `Bindings.xml`.
- **Nichts wird gesendet** – keine Addon-Nachrichten.
- Ungemessen: `spell` als Nummer im Forever-Client, `IsSpellInRange` für
  Gruppenmitglieder.

## Würfe in der Gruppe *(1.6.0.0, `ui/rollwatch.lua`, Seite „Anzeigen“)*

Nur in Dungeons (`IsInInstance` → `party`). Quelle sind die Beutezeilen im Chat (`CHAT_MSG_LOOT`) plus `START_LOOT_ROLL` für den Link. Die Muster baut `RW.BuildPatterns()` beim Einloggen aus den Texten des Clients (`LOOT_ROLL_NEED`, `…_ROLLED_NEED`, `…_WON`, `…_SELF` usw.; `%2$s` wird nach Position zugeordnet). WeintCodex schreibt also keinen Satz selbst und passt in jeder Sprache. Fehlt ein Text im Client, fehlt nur dieses Muster. Eine geheime Zeile (12.x) wird übersprungen, statt sie falsch zu lesen.

Das Fenster zeigt die letzten vier Gegenstände und schließt 30 s nach der letzten Änderung. Schalter `rollWatch`, Platz `rollwatch`.

## Procs deiner Klasse am Charakter *(1.1.28.0, `ui/procalert.lua`, Seite „Hinweise“)*

Wunsch: „Eine Anzeige für den Schattenblitz-Proc (den muss man skillen) am Charakter wäre nice. Allgemein Procs für alle Klassen wären super.“

- **Weg:** ein Auren-Container des Spiels am Spieler (`WeintCodex.UIAuras.Create`, Filter `HELPFUL`, `spells` = `includeSpellIDs`). Das Spiel vergleicht und füllt selbst, Lua liest keine Aura – darum auch im Kampf, wo eigene Auren für Addons geheim sind (gemessen 6.3.0.2, 1.1.10.2). Derselbe Weg wie die HoT-Felder der Gruppenrahmen. Ohne Container (alter Weg) liest der Baustein selbst – dann im Kampf leer; `/wcui auren` nennt den Weg (`PA.DiagLine`).
- **Bestand** (`PA.CLASS_PROCS`, 1–4 je Klasse, `PA.MAX` = 4): nur Procs, die die *nächste* Fähigkeit schneller, billiger, stärker machen oder freischalten – keine Dauer-Buffs (Schlaghagel, Wutanfall, Anmut der Natur, die auf Forever Tempo gibt), keine Manaregeneration. Nummern der Auren von Forever aus wowsims/forever (MIT, `sim/<klasse>/spell_data_auto_gen.go`; Wirkung aus `assets/database/tooltips.json`), nicht aus Classic. Hexenmeister: 17941 (Schattentrance, Talent Nightfall 18094), 440873 (Decimation). Magier: 12536, 400589, 400625 (bis 3 Stapel), 400669. Druide: 16870, 408255. Schamane: 16246, 408505 (Stapel). Krieger: 1282733 (Überwältigen bereit, Offensive State/Bloodthrill), 402975 (Siegesrausch). Schurke: 14143, 1329326. Jäger: 1310726 (Mungobiss bereit), 415407. Paladin: 437063, 1311701. Priester: 1284536. Ob ein Talent gelernt ist, prüft niemand – ohne Talent kommt die Aura nie. Namen und Symbole nennt der Client.
- **Bild:** große Symbole (Schalter `classProcs` ab Werk an, `classProcSize` 44 px, 28–80) mit pulsierendem Schein im Akzent (`opts.glow` in `ui/auras.lua`: `K.Glow` + Alpha-Animation der Engine, kein OnUpdate), Restzeit und Stapel vom Spiel. Rahmen `procs_class` (`CENTER`, 0/50: über der Figur, unter dem Kampfhinweis); Gestaltungsmodus zeigt die Symbole der eigenen Procs als Vorschau. Symbole füllen sich von links – ein einzelner Proc steht links der Mitte des Rahmens (die Zahl der Procs ist im Kampf nicht lesbar, also kein Mitteln).
- **Nie im Kampf gebaut:** `PA.Update` wartet mit `K.AfterCombat`.
- **Ungemessen:** ob die Nummern im Forever-Client genau so anliegen. Fehlt eine, bleibt dieser Proc stumm, nicht falsch.

## PvP *(1.6.0.0, `ui/pvpframes.lua`, Komfortseite „PvP“)*

Übernommen ist nur das Verhalten von Gladius Reloaded („All rights reserved“) und Healers Have To Die, der Code ist eigener. Die Tabelle heißt `WeintCodex.UIPvPFrames`, weil `UIPvP` schon das PvP-Profil in Gold ist.

- **Arena:** `WeintCodexArena1..5` sind `SecureUnitButtonTemplate`-Knöpfe (`*type1` = target, `*type2` = focus).
  - Leben und Name gehen roh an Balken und Text, das geht auch mit geheimen Werten.
  - Die Spezialisierung kommt aus `GetArenaOpponentSpec` und `GetSpecializationInfoByID`.
  - Zeigen und Verstecken passiert nur außerhalb des Kampfes (`K.AfterCombat`).
- **Schlachtfeld:** Die Gegner kommen aus der Punktetafel (`C_PvP.GetScoreInfo`, sonst `GetBattlefieldScore`). Feind ist, wessen `faction` ≠ `GetBattlefieldArenaFaction()` ist.
  - Gezeigt werden 15 geschützte Makroknöpfe mit `/targetexact Name`. Belegt werden sie nur außerhalb des Kampfes.
  - Leben gibt es nur über eine sichtbare Einheit: Plakette, Ziel oder Fokus.
  - Die Punktetafel wird alle 5 s angefordert.
  - Seit 1.1.20.0 (Spieler mit Bild aus dem Alteractal: „keine Ahnung, was das sein soll“): Kopf „Gegnerisches Team (n)“, darunter „Heiler oben · Klick: ins Ziel“ und „15 von n“. Name und Spezialisierung hängen am **Balken**, nicht am Knopf: der Balken ist ein Kindrahmen und lag über der Schrift (in der Arena ebenso). Platz `bgenemies`/`arenaframes` oben an der Kante der Questliste, links neben den Boss-/Arenarahmen des Spiels (`TOPRIGHT`, −500/−305) – vorher lag die Liste mitten auf der Questliste.
- **Heiler:**
  - Spieler bekommen das Kreuz nur nach ihrer Rolle: Spezialisierung aus der Arena, oder Talentbaum aus der Punktetafel über `data/specs.lua`. Ohne diese Angabe gibt es kein Kreuz, und „Wilder Kampf“ bleibt ohne Rolle.
  - Gegner in Instanzen bekommen es nach einem gewirkten Zauber, dessen Beschreibung (`C_Spell.GetSpellDescription`) „heil“ oder „heal“ enthält.
  - Eine fehlende Beschreibung wird nicht als „kein Heilzauber“ gemerkt.
  - Das Kreuz ist ein eigener Rahmen, angehängt an die Plakette. Gesperrte Plaketten (`IsForbidden`) bleiben unberührt.
- **Feind in der Nähe:** ab Werk aus (`pvpAlert`).
  - Gilt nur außerhalb von Instanzen, auf Wunsch nur beim Rasten (`pvpAlertCity`).
  - Ausgelöst wird beim Erscheinen der Plakette eines feindlichen Spielers (`UnitIsEnemy`).
  - Gemeldet wird je Name höchstens alle 120 s.
  - Der Zielknopf kommt vom Hinweis der seltenen Gegner (`RA.TargetToast`, `RA.ArmClick(name, true)`). Dort gilt auch die Regel „vor dem Kampf entschärfen“.

Nicht gemessen auf Forever:
- ob `GetArenaOpponentSpec`, `C_PvP.GetScoreInfo` und die Spalte `talentSpec` Werte liefern;
- ob die Beschreibungen der Zauber von Gegnern geladen sind.

In allen drei Fällen fehlt die Angabe nur, falsch gezeigt wird nichts.

## Questliste: Quests des Gebiets und des Dungeons *(1.1.31.1, `ui/questtracker.lua`)*

Gefiltert wird über die Verfolgung des Spiels (`Add`/`RemoveQuestWatch`, immer
über `K.QuietMap`). Welche Quest zählt:

| Grund | Gebiet | Dungeon |
|---|---|---|
| Überschrift | Questlog-Überschrift = Gebiet oder Name der eigenen Karte | = Name der Instanz |
| Karte | `GetQuestsOnMap` für die Karte, auf der man **steht**, und ihre Eltern bis zum Gebiet | nur, wenn die beste Karte eine Dungeonkarte ist |
| Fortschritt | hier ging es in dieser Sitzung voran | – |
| Ort / Kompendium | Ziele oder Abgabe laut Questhilfe hier, höchstens 3 Karten | Quests des Kompendiums zur Instanz |

**Nie `info.isOnMap`.** Das Feld meint die Karte, auf die das Questsystem des
Spiels zuletzt gestellt war – bei offener Weltkarte die angesehene. Damit lief
der Filter bis 1.1.31.0. `/wcui questliste` nennt je Quest den Grund.

## Spieler im Tooltip *(1.1.31.0, `ui/playertip.lua`, Seite „Tooltip & Fenster“)*

Zeilen unter dem Tooltip eines Spielers: Gegenstandsstufe, Spezialisierung
(seit 1.1.32.0: Symbol, Name und Rolle des Baums mit den meisten Punkten),
Punkteverteilung, auf Stufe 60 Plätze ohne Verzauberung. Kein GearScore
(Entscheidung des Spielers). Einstellungen unter `general` (`tipIlvl`,
`tipTalents`, `tipEnchants`), ab Werk an, auch ohne Hauptschalter.

- **Quelle ist das Betrachten des Spiels** (`NotifyInspect` →
  `INSPECT_READY`). Es gibt davon nur eines gleichzeitig, für alle Addons und
  das Fenster des Spiels zusammen. Darum: 0,25 s Stillstand der Maus, nie im
  Kampf, nie bei offenem `InspectFrame` oder fremden Talenten, 3 s Abstand zu
  jeder fremden Frage (`hooksecurefunc("NotifyInspect")`, nur gemerkt).
  `ClearInspectPlayer` wird hier nie gerufen. Antworten auf fremde Fragen
  werden mitgenommen, wenn der Client die Einheit noch kennt.
- **Entfernung zuerst:** `CheckInteractDistance(unit, 1)` vor `CanInspect(unit,
  false)`, sonst kann das Spiel eine Fehlermeldung zeigen. Im Kampf ist
  `CheckInteractDistance` geschützt – der Kampf wird davor geprüft.
- **Talente** aus `C_Traits` mit `Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID`
  (so liest sie auch das Fenster des Spiels, `Camelot/ClassTalents`):
  Name und Symbol über `GetGroupDisplayInfoByTreeID`, Punkte über
  `GetGroupCurrencyInfo`. Die Rolle ist die des **Baums** (`data/specs.lua`),
  nicht die in der Gruppe gewählte; Gleichstand und „Wilder Kampf“ bekommen
  keine. Ohne Namen vom Client oder mit einem, den es im Spiel nicht gibt
  (gemessen: „Feingefühl“ für Täuschung), gilt der Baum der Klasse an derselben
  Stelle (`Specs.Match`, seit 1.1.32.2) – nur, wenn kein erkannter Name
  woanders steht. Baumnamen vom Client nie ungeprüft zeigen: `Specs.Label`.
- **Nachgetragen, nicht neu aufgebaut:** kommt die Antwort, ändert `Put` die
  rechte Seite der Zeile. `RefreshData` des Tooltips wird nicht gerufen – aus
  Addon-Code gebaut, kann der Tooltip bei geheimen Zeilen leer bleiben.
- **Nie geraten:** „zu weit weg“, „keine Antwort“, „unbekannt“; Gegner und NPCs
  bekommen keine Zeile. Verzauberungen nur, wenn jeder Platz bekannt ist. „~“
  vor der Stufe heißt: eigener Durchschnitt, das Spiel nannte keinen.
- Das Ziel des Spielers steht absichtlich nicht dabei: der Tooltip in der Welt
  baut sich nicht von selbst neu auf, die Zeile wäre schnell falsch.
- Im Spiel noch nicht gemessen.

## Gruppenrahmen 2.0 *(1.0.6.20, `ui/groupframes.lua`)*

Ab Werk die eigenen Rahmen (`source = "own"`), die Rahmen des Spiels
(`ui/gamegroup.lua`) bleiben als Rückweg. Grund: Klickzauber auf den Rahmen
des Spiels waren nicht zu halten – Seitentasten kommen dort nie an (das
Spiel liefert Klicks nur für Maustaste 1–5, gemessen 1.0.6.17), und Blizzard
setzt die Klicks seiner Rahmen selbst.

**Restzeit an Buffs (1.1.30.1, `auraTime`, `auraTips`).** Zwei Wege, weil jeder allein eine Lücke hat. (1) Zahl auf dem Symbol: das Spiel schreibt sie über `SetDurationText` in unsere Schrift (`A.EngineTime`, `opts.small`), auch im Kampf; kurz über `A.ShortTimeFormatter`, Rückwege: Vorgabe des Spiels, dann die Zahl seiner Uhr – nie zwei. (2) Zeilen im Tooltip des Spielers (`GF.TipBuffs`, `A.ReadTimed`), nur wo das Spiel die Auren offen nennt; der Rahmen setzt `UpdateTooltip` auf `GF.UnitTip`, sonst wischt das Spiel die Zeilen fünfmal je Sekunde weg. **Nicht wieder versuchen:** ein Tooltip je Symbol durch Suchen unter dem Zeiger (1.1.12.0) – Bild, Sichtbarkeit und Aura eines Containerknopfs sind für Addons immer geheim. `GF.BuffOpts`/`GF.HotOpts` beschreiben beide Reihen an einer Stelle.

**Symbole anordnen (1.1.43.0, `ui/groupplace.lua`, `ui/groupdesigner.lua`).** Wunsch einer Heilerin: „die Symbole auf den Namen nach Wunsch platzieren, Drag & Drop mit Vorschaubild“.

* **Eine Stelle für die Lage:** `GP.Rect(id, w, h)` liefert links, oben, Größe und Wuchsrichtung. Rahmen (`Btn:Layout`, `Btn:PlaceBadges`), Beispielgruppe (`GF.TestIcon`), fehlende Buffs (`ui/groupextra.lua`) und Editor fragen nur sie. Wer ein Symbol woanders von Hand ankert, zeigt im Editor etwas anderes als im Spiel.
* **Kennungen:** `hot1`–`hot8`, `buffs`, `debuffs`, `role`, `leader`, `mark`, `missing`. Neues Symbol: Eintrag in `GP.FIXED`.
* **Gespeichert** wird ein Anteil des freien Wegs (`…At = { x, y }`, 0 bis 1), keine Bildpunkte: in jeder Rahmengröße liegt das Symbol ganz im Rahmen. Ohne Eintrag gilt der alte Platz (`hotNPos`, Reihen unten).
* **Je Klasse:** Felder tragen die Klasse im Schlüssel (`hot1_DRUID`, `hot1At_DRUID`); fehlt er, gilt der alte ohne. Buffs, Debuffs, Rolle usw. gelten für alle Klassen des Profils.
* **Reihen** wachsen nach links, sobald sie rechts der Mitte liegen – Anker und Richtung des Behälters folgen (`GP.Grow`).
* **Editor:** ein echter Rahmen (`GF.PreviewButton`), nur vergrößert; er steht nicht in `GF.buttons`. Ein Schatten (`w.ghost`) dient jedem Ziehen, `GD.Snap` rastet ein (Umschalt: frei), `GP.Batch` baut die Rahmen einmal je Schritt neu, `GP.Snapshot`/`Restore` tragen „Rückgängig“.
* **Reihe (1.1.44.0):** `hotRow_<KLASSE> = "2,1,3"` ist die Folge der Felder, `hotRowAt_<KLASSE>` der eine Platz der Reihe (Kennung `row`, nicht in `GP.IDS`). `GP.Rect("hotN")` rechnet daraus; passt die Reihe nicht in die Breite, bricht sie um. Ein Zauber, der gerade nicht läuft, lässt seinen Platz leer – jeder Zauber ist ein eigener Behälter und kann im Kampf nicht nachrücken.
* **Tauschen (1.1.44.0):** `GP.Swap` tauscht den Inhalt zweier Felder (Zauber, Größe), nie die Lage. `GP.preview`/`GP.guest` zeigen beim Ziehen die künftige Reihe und sind nur während eines Aufrufs gesetzt.
* **Reihe „Buffs“:** füllt und sortiert das Spiel; eine eigene Reihenfolge gibt es nur für eigene Zauber.
* **Nur eigene Rahmen.** Bei `source = "game"` sagt die Seite, dass das Spiel die Plätze bestimmt.
* Zauber aus dem Zauberbuch stehen neben den Vorschlägen, weil Forever eigene hat; ob einer eine Aura hinterlässt, sagt der Client nicht – der Tooltip sagt das dazu.
* Vorschau ohne Spiel: Szene `groupdesigner`. Im Spiel noch nicht geprüft.

* **HoT-Felder:** acht Felder (bis 1.1.42.0 vier), je ein Zauber und ein Platz. Container des
  Spiels mit Filter `HELPFUL|PLAYER` und `includeSpellIDs` – Lua liest keine
  Aura, deshalb auch im Kampf. Alle Ränge: Rangketten aus `data/trainer.lua`
  und Lehrer-Voraussetzungen mit gleichem Namen (`GF.RankSet`). `-1` =
  Vorschlag der Klasse (`GF.CLASS_HOTS`, Classic-Nummern, Art `classic`).
  Seit 1.1.30.2 gehört die Gruppenfassung dazu (`GF.GROUP_VERSIONS`: Arkane
  Brillanz, Gebete, Gabe der Wildnis, Große Segen) – sie hängt an keiner
  Rangkette. Neue Gruppenbuffs dort eintragen, nicht als eigenes Feld.
  Seit 1.1.30.3 zeigen Felder in `GF.FROM_ANYONE` den Buff von jedem
  (`HELPFUL`); HoTs und Segen nur die eigenen.
  **Seit 1.1.14.0** (Bild: „58 m“ über den Buffs, „zu groß, das stört“, und
  derselbe Buff doppelt): keine große Zahl des Spiels mehr, seit 1.1.30.1 eine
  kleine (`auraTime`, siehe oben; `hotTimer` gibt es nicht mehr).
  Die Buffreihe schließt aus,
  was ein HoT-Feld zeigt (`GF.BuffExclude`: `GF.NOISE` + alle Ränge der
  belegten Felder, dieselbe Tabelle bei gleichen Feldern).
* **Bannring:** `UIAuras.DispelRing`, Container `HARMFUL|RAID` mit einem
  unsichtbaren Knopf und vier Randstreifen, gefärbt vom Spiel über eine
  Kurve (`GameColors.dispelMagic` usw.).
* **Bannfläche (1.1.11.0):** `UIAuras.DispelFill`, wie der Bannring, aber
  eine Fläche über dem ganzen Rahmen (Spielerin: „bei einem Debuff das
  Spielerfenster komplett eingefärbt“). Eigene Kurve je Deckkraft
  (`A.FillCurve`, Punkt 0 = durchsichtig); mit „auch, was ich nicht bannen
  kann“ Filter `HARMFUL` und `A.FILL_ALL_MAX` Knöpfe, damit ein Debuff ohne
  Art keinen mit Art verdeckt. Rahmenstufe Leben + 1: über dem Leben, unter
  der Schrift. Gruppenrahmen `dispelFill`/`dispelFillAll`/`dispelFillAlpha`,
  Spielerrahmen (`ui/unitframes.lua`) `player_dispelFill*` – dort ab Werk
  jede Art. Farben `GameColors.dispel*` (Krankheit braun, nicht rot wie
  gewünscht: Rot heißt in den Rahmen Aggro und Treffer). Ungeprüft: ob der
  Container die Deckkraft der Kurve übernimmt.
* **Sortierung und Tanks:** nur Attribute der Kopfrahmen (`groupBy`,
  `groupingOrder`, `sortMethod`, `roleFilter`), kein Schnipsel.
* **Vorschau:** `/wcui gruppentest N`.
* Technik nach VoidBox (MIT, VoiD911), eigener Code.

Nicht im Spiel geprüft: ob die Container mit Zauberfilter auf Forever die
HoTs im Kampf zeigen (VoidBox meldet es so).

## Questgegenstände prüfen *(1.0.8.23, `ui/questitems.lua`, Seite „Taschen“ → „Questgegenstände“)*

Wunsch: „Dieses Addon soll richtig gut sein, das muss auch in Codex
vorhanden sein“ – Quest Item Cleaner Forever (MisterPi_, „All Rights
Reserved“). Nachgebaut ist nur das **Verhalten**, kein Code, kein Text,
kein Bild. Das Original liest Questie zur Laufzeit; WeintCodex liest den
eigenen Bestand `data/questdb.lua`, der dafür zwei Tabellen bekommt
(`import_questdb.py`): `qi[Gegenstand]` = Quests, die ihn als Ziel
brauchen, mitgeben (`sourceItemId`), voraussetzen (`requiredSourceItems`)
oder mit ihm starten (`startedBy`, dritte Gruppe); `rq` = wiederholbare
Quests (`specialFlags` 1, `questFlags` 4096/32768).

`QI.Judge` ist vorsichtig: eigene Regel → behalten; Quest im Log (auch
abgabebereit), Questinfo der Tasche oder Ziel des Spiels per Name
(`UIQuestSell.QuestsFor`) → behalten; wiederholbar → behalten; offen und
für diesen Charakter → behalten; Client schweigt → **unklar**; nur ein
**reiner Questgegenstand (Klasse 12)**, dessen Quests alle erledigt oder
nicht für diesen Charakter sind, ist „kann weg“. Gewöhnliche Ware steht
nur da, solange eine Quest im Log sie braucht. Gelöscht wird nie etwas.
Tooltip-Zeilen hinter dem Schalter `comfort.questItemTip` (an, auf Wunsch;
umschaltbar im Detailbereich der Seite, nicht auf der Komfortseite – die
hat ihre 15 Einstellungen). Regeln „behalten“ je Charakter in
`SavedData.questItemKeep[Name-Realm]`.


## Kraftorte der Skyborne (1.0.12.1)

`ui/mapmarks.lua`, Art `sky`: Leylinien (Allianz) und Elementarkonvergenzen
(Horde) aus `data/skyborne.lua` (erzeugt von `.github/scripts/import_skyborne.py`
aus OneForAll, dort aus „Skyborne Leyline & Convergence Marker“, MIT).
Einstellung `mapSkyborne` ab Werk `"auto"`: an für Skyborne (Volk 95/96),
sonst aus; der Kartenfilter legt es fest.

## Gruppe, Läufe, DoTs, Talente (1.2.0.0)

Fünf Lücken aus dem Vergleich der Addons vom 01.01.2027, vom Besitzer
bestellt („Mach das, was du meintest, was sich für Codex aus der Sicht
lohnt“). Nichts davon ist im Spiel gemessen. Vorschau: Szene `gruppe`,
`VIEW=finder|cds|splits|dots`.

**Abklingzeiten der Gruppe** (`ui/groupcds.lua`, Seite `gruppencds` unter
„Hinweise & Warnungen“). Zehnte Ausnahme: `WCCD`, nur Gruppe/Schlachtzug.
`1|Q` fragt, `1|L|id:rest:länge,…` ist der ganze Stand, `1|C|…` eine
Änderung. Die Liste `GC.SPELLS` nennt nur Nummern und Art; Dauer und ob
gelernt sagt der Client – im Code steht keine Sekunde. Zusammengerechnet wird
aus dem eigenen Wirken (`OC.cdLen`, sonst `GetSpellBaseCooldown`), außerhalb
des Kampfes verbessert durch `GetSpellCooldown`. Mitspieler ohne WeintCodex
erscheinen, wenn `UNIT_SPELLCAST_SUCCEEDED` die Nummer offen nennt. Während
`C_ChatInfo.InChatMessagingLockdown` sendet `GC.Pump` nichts und merkt sich
den vollen Stand für danach; fremdes „bereit“ wird „bereit?“. Wer nicht
gemeldet ist, fehlt – nie „hat nichts“. Zahlen: `/wcui prüfen`.

**Filter neben der Gruppensuche** (`ui/groupfinder.lua`, Schalter
`groupFinder` auf „Verweise & Seiten“). Hängt rechts an `LFGBrowseFrame`
(nachgeladen, `GF.Hook` bei `ADDON_LOADED`). Nur gelesen; in der Liste des
Spiels allein `SetAlpha`, nie eine Auswahl (die Knöpfe dort sind geschützt).
Filter gelten bis zum Ausloggen. Nennt das Spiel Plätze oder Stufe nicht,
bleibt der Eintrag stehen.

**Zwischenzeiten** (`ui/splits.lua`, Abschnitt auf „Bosskämpfe ·
Allgemein“). `ui/dungeonrun.lua` meldet über `DR.Listen` Siege und den
Beginn (`PLAYER_REGEN_DISABLED`). Ab `PAUSE_MIN` (600 s) draußen steht die
Uhr. Ein Boss, der nur tot daliegt (`DR.Mark(e, true)`), hat keine Zeit.
Bester Lauf = meiste Bosse, dann kürzeste Zeit; „vollständig“ wird nie
behauptet, weil niemand sicher weiß, welche Bosse dazugehören.

**DoT-Restschaden** (`TD.ShowRest`): eine Leiste mit dem höchsten Leben als
Maximum (darf geheim sein) und dem Restschaden als Wert, von rechts gefüllt,
ihr rechtes Ende an der Kante der Lebensfüllung, in einer Klammer über dem
Balken. Farben `GameColors.dotRest`/`dotRestEdge`. Plaketten `ttdBar`, eigener
Zielrahmen `dotRest`. Schätzung ohne Kritische und Talente, wie Haken/Kreuz.

**Nächste Talente** (`TB.Mark`): bis zu `TB.MARKS` Rahmen auf den Knöpfen des
Talentfensters, der nächste pulsiert. Gelernt liest `TB.Learned` aus
`C_Traits` (`GetTalentTabInfo` antwortet auf Forever vermutlich nicht).

**Talentplaner** *(Fenster seit 1.2.0.4 in `ui/talentplanner.lua`, Rechnen und
Speichern in `ui/talentbuilds.lua`)*: links die Pläne, in der Mitte drei
Karten, darunter ein Feld je Stufe und eine Zeile mit dem, was gerade wichtig
ist (`TB.Status`). Nicht Gespeichertes geht erst beim zweiten Klick verloren
(`Sure`/`Keep`). **Verskillt** (`TB.Drift`) ist nur ein Punkt, den der *ganze*
Plan nicht vorsieht – früher gesetzt als geplant zählt nicht, und nach einem
erfüllten kurzen Plan ist alles frei. Der nächste fehlende Punkt bleibt immer
setzbar, weil alles davor gelernt ist. `lost` = Punkte des Plans, für die bis
60 keiner übrig ist. Gemeldet wird einmal je neuem falschen Punkt
(`TB.CheckDrift`, Stand in `K.CharState().driftN`), auch bei nur vorgemerkten
Punkten (`currentRank`). Antwortet der Client nicht, gibt es keine Aussage.
Ob und wie Forever Punkte zurückgibt, behauptet der Planer nicht.

**Plan vormerken** *(1.2.0.5, `TB.Stage`)*: setzt die fehlenden Punkte in der
Reihenfolge des Plans über `C_Traits.PurchaseRank` – das Spiel merkt sie damit
nur vor. **WeintCodex ruft `CommitConfig` nie auf** (Prüfung in
`load_test.lua`): gelernt wird erst, wenn der Spieler im Fenster des Spiels
bestätigt, denn ein falscher Punkt geht nur durch Verlernen zurück. Nur bei
offenem Talentfenster mit den eigenen, aktiven Talenten (`TB.WindowReady`:
nicht beim Betrachten, nicht im Reiter der anderen Spezialisierung), nie im
Kampf. Lehnt das Spiel nach angenommenen Punkten einen ab, folgt nach
`TB.WAIT` ein neuer Durchgang (höchstens `TB.TRIES`) – die nächste Reihe kann
einen Moment später frei werden. **Ungemessen:** die Schnittstelle des Spiels
nennt keine Sperre für Addons; kommt `ADDON_ACTION_BLOCKED`, sagt WeintCodex
es und der Knopf verschwindet. Stand in `/wcui prüfen` → „Talentplan“.
Gefolgt wird je Spezialisierung (`followBuild`, `followBuild2`).
Vorschau: Szene `talente` (`VIEW=plan|falsch|neu|leer`).

## Weniger Klicks, Aufräumen, Helfer *(1.1.39.0, Archiv vom 28.12.2026)*

Lücken gegenüber den gesichteten Addons; Verhalten nachgebaut, eigener Code.
Alles ab Werk aus, jede Datei erklärt sich im Kopf selbst. Seite → Datei:

| Seite (Schlüssel) | Datei | Merkpunkte |
|---|---|---|
| Weniger Klicks (`klicks`) | `ui/fewerclicks.lua` | nur Freunde/Gilde; „Fortschritt in den Gruppenchat“ ist eine **sichtbare Chatzeile**, die der Spieler selbst einschaltet – keine Addon-Nachricht |
| Aufräumen (`aufraeumen`) | `ui/declutter.lua` | Klänge über Dateinummern stumm |
| Chatfilter (`chatfilter`) | `ui/chatfilter.lua` | verbirgt, schreibt nie um |
| Automatische Makros (`automakros`) | `ui/smartitems.lua` | Makros nur außerhalb des Kampfes geändert |
| Leistenbelegung (`belegung`) | `ui/barsets.lua` | `SavedData.barSets[Realm\|Name]`, höchstens 8; vor jedem Laden wird der Stand davor gesichert; unbekannte Arten („?“) werden nie angefasst |
| Wenig Leben (`wenigleben`) | `ui/lowhealth.lua` | geheime Werte über eine Kurve des Spiels |
| Taschen-Helfer (`taschenhelfer`) | `ui/bagmarks.lua` | „behalten“ = Schutzliste von `ui/bagtriage.lua`, Schrott `SavedData.bagJunk`; der Schrottverkauf und die Postregeln achten darauf (`BM.SellRule`) |
| Taschen-Helfer, zweiter Teil | `ui/bagextra.lua` (1.1.46.0) | Behälter öffnen nur mit `hasLoot`, nie neben einem offenen Fenster (ein Benutzen hieße dort verkaufen, anhängen, einlagern), schaltet sich bei Sperre ab, im Spiel noch nicht gemessen; „Material für“ aus `PRO.Recipes` |
| Notizen zu Spielern (`notizen`) | `ui/playernotes.lua` | `SavedData.playerNotes`, nie gesendet |
| Rezepthändler (`rezepthaendler`) | `ui/recipevendors.lua` | nur `PRO.Learned == false`; nie geöffnetes Berufsfenster = unbekannt, die Seite sagt es |
| PvP | `ui/bgtimers.lua` | Zeiten aus den Meldungen des Schlachtfelds |
| Questhilfe | `ui/questlead.lua` | Warnung vor Quests, die eine andere schließen; ausgeblendete Geber `SavedData.questHidden` |
| Bequem | `ui/tipids.lua` | Nummern im Tooltip, erfüllte Wünsche |
| Erinnerungen → Anzeige (nur Jäger, 1.1.49.0, seit 1.1.51.0 auch bei verschlüsselter Art) | `ui/trackfit.lua` | passende Fährte zur Kreaturenart des Ziels, nur mit Talent 24293, nur Dungeon/Schlachtzug, auch im Kampf; Art → Zauber aus `SpellEffect` des Clients (`TF.BY_KIND`). Art offen: Zeile der Erinnerung, Klick wirkt sie (`pick.spell`). Art verschlüsselt (`UnitCreatureType` ist `SecretWhenUnitIdentityRestricted`): `TF.Tile` reicht den Wert an eine senkrechte StatusBar weiter; an ihrer Füllkante hängen sieben Felder hinter einem Fenster von einer Zeile, der Stand schiebt das passende hinein. Felder laufender oder nicht gelernter Fährten sind leer; kein Klick, weil WeintCodex die Zeile nicht kennt. Im Spiel noch nicht gemessen – `/wcui prüfen` → „Passende Fährte“ nennt, welche Bedingung gerade fehlt. Vorschau: Szene `trackfit` mit `KIND=6` |
| Erinnerungen → Anzeige | `ui/reminderextra.lua` | nur Taschen und Plätze gelesen; Client schweigt → keine Erinnerung |

**Inventar, Tabellenansichten** (`modules/bags.lua` `BG.View`/`BG.DrawTable`):
eine Ansicht ist ein Eintrag in `CL.VIEWS` (`ui/charlog.lua`) mit `columns`
(Anteile, zusammen höchstens 1), `rows()`, `inspector()`. `?chars` Vergleich,
`?gold` Goldbuch (`SavedData.goldLog[Realm|Name][Tag][Quelle] = { plus, minus }`,
gespeist aus `IV.OnMoney`), `?deals` Schnäppchen (`ui/deals.lua`). Erholung ist
der gemessene Stand, keine Hochrechnung. Spielzeit: `TIME_PLAYED_MSG`; fragt
WeintCodex selbst, hören die Chatfenster kurz nicht auf das Ereignis.
Im Spiel noch nicht gemessen.
