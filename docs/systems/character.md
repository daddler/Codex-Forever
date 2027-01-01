# Charakter: Ausrüstung und Twinks

`modules/charakter.lua` beantwortet zwei Fragen, und nur diese zwei:

1. Was hat dieser Charakter an — und fehlt oder zerbricht davon gerade
   etwas?
2. Welche Charaktere dieses Kontos sollen dem Bot als „meine" gemeldet
   werden?

## Was hier nicht mehr steht

In der Fassung für Mists of Pandaria standen in dieser Datei die
Bewertung von Verzauberungen, Sockelsteinen, Umschmieden,
Tempo-Schwellen und BiS-Listen — knapp achttausend Zeilen. Übrig sind
gut vierhundert.

**Kein Satz davon ist übertragbar.** Welche Verzauberungen es in Forever
gibt, welche Werte etwas bringen und ob es überhaupt Sockel gibt, ist
nicht veröffentlicht. Eine übernommene Bewertung hätte nicht
geschwiegen, sondern jedem Spieler Mängel vorgeworfen, die es in seinem
Spiel gar nicht gibt.

Was bleibt, ist, was der Client selbst beantwortet: belegt oder leer,
heil oder zerbrochen, welche Gegenstandsstufe. Das ist wenig — aber es
ist wahr, und es wird nicht mit der Zeit falsch.

## Die Ausrüstungsplätze kommen vom Client

`SLOT_DEFS` nennt Plätze bei ihrem **Namen** (`HeadSlot`, `RangedSlot`,
…), und `EquipSlots()` löst sie über `GetInventorySlotInfo` auf. Was der
Client nicht kennt, fällt aus der Liste.

Der Grund: Forever läuft auf der modernen Client-API, und ob es dort
einen Distanzplatz gibt, wissen wir nicht. Ein fest verdrahteter Platz
18 stünde sonst auf jedem Charakter als „leer" da.

Aufgelöst wird **beim ersten Zugriff**, nicht zur Ladezeit — und nur
zwischengespeichert, wenn etwas herauskam. Sonst fröre ein zu früher
Aufruf die leere Antwort für die ganze Sitzung ein.

**Nebenhand und Distanz dürfen leer sein.** Ein Zweihandkämpfer trägt
keine Nebenhand; das ist kein Mangel und wird nicht angemahnt. Sie
stehen trotzdem in der Liste.

## `Snapshot()`

```lua
{
    classFile, specDisplay, specKey, role,
    itemLevel, itemLevelAll,     -- oder nil, NIE 0
    slots  = { { id, name, link, itemLevel, broken }, ... },
    empty  = { "<Platzname>", ... },   -- nur mahnbare Plätze
    broken = { "<Platzname>", ... },
}
```

**`Snapshot()` liefert `nil`, wenn der Client nicht geantwortet hat.**
Das ist etwas anderes als eine leere Ausrüstung, und die Übersicht
unterscheidet es: ohne Snapshot steht dort „Willkommen zurück" und
„Ausrüstung konnte nicht gelesen werden", nicht „0 Dinge offen".

`GetAverageItemLevel()` liefert `0`, solange die Gegenstände nicht
geladen sind. Die `0` wird ausdrücklich verworfen — eine ausgebliebene
Antwort ist keine Messung.

## Die Spezialisierung

`CurrentSpec()` probiert drei Wege in dieser Reihenfolge und liefert am
Ende ein ehrliches `nil`:

1. `GetSpecialization()` (moderner Client) → Index in `data/specs.lua`.
2. Kennt der Client einen Baum, den unsere Tabelle nicht führt: seinen
   **Namen** nehmen — aber die Tabelle nicht danach biegen.
3. `GetPrimaryTalentTree()` (Classic-Weg).

**Geraten wird nichts.** Eine falsche Spezialisierung wandert über die
Companion-Brücke bis in den Bot und ordnet den Spieler dort der falschen
Rolle zu.

`GetProfileKey()` liefert den Schlüssel in der Form, die die Brücke
führt: `CLASSFILE_ENGLISCHERBAUM`, versal und ohne Leerzeichen
(`HUNTER_BEASTMASTERY`). Die Gegenseite nimmt ein leeres Feld hin, eine
geratene Spezialisierung nicht.

`data/specs.lua` ist die Spiegelung von `analyzer/data/specs.py` der
Companion — dieselben Schreibweisen, dieselbe Reihenfolge, dieselben
Rollen. Laufen die beiden auseinander, ist das Symptom eine Zeile, die
leer bleibt, ohne dass irgendwo etwas fehlschlägt.

## Twinks

```
SavedData.twinks[<Name>] = { class, level, realm, selected }
```

Gefüllt wird die Tabelle bei jedem Login durch
`Companion.ReportCharacter()`; auf der Seite steht nur, was der Spieler
daran ändern kann — ob ein Charakter dem Bot gemeldet wird.

Ein Umlegen meldet **sofort** neu. Wer einen Twink abwählt, erwartet,
dass der nächste Kalender-Invite ihn nicht mehr kennt, und nicht erst
der übernächste Login.

Sortiert wird alphabetisch: `pairs()` über eine Tabelle hat keine
Reihenfolge, und eine Liste, die zwischen zwei Aufrufen springt, liest
sich wie ein Fehler.

## Lehrer *(seit 6.6.0.0)*

Eigener Eintrag „Lehrer“ in der Navigation (Gruppe Leveln,
`modules/trainer.lua`, `WeintCodex.Trainer`), nach dem Vorbild des Addons
*What's Training?*: welche Zauber der Klassenlehrer jetzt lehrt, was fehlt,
was in den nächsten Stufen kommt, was es kostet – und wo man welche
Waffenfertigkeit lernt.

**Zwei Bestände, nie vermischt.**

* **Was es gibt** steht in `data/trainer.lua` (`WeintCodex.TrainerData`):
  je Klasse Zauber mit Stufe, Kosten (Kupfer), `requiredIds` (Vorstufe),
  `requiredTalentId`, `race`/`faction`-Beschränkung und `pet` (Tier-
  ausbildung des Jägers); `ranks` für Fähigkeiten, deren höherer Rang den
  niedrigeren ersetzt; `WEAPONS` und `MASTERS` (Waffenmeister mit Karte
  und Lage). Herkunft **`community`**: übernommen aus *What's Training?*
  (Forever-Fassung 11.0.0-beta7, MIT-Lizenz – der Lizenztext steht im Kopf
  der Datei, wie die Lizenz es verlangt). Nur Daten, kein Code, keine
  Bilder. 6.28.1.0: neu erzeugt aus Fassung 11.0.0-beta18 (Tigerfuror, Katzengestalt, Schleichen, Klaue, Zerfetzen nicht mehr beim Lehrer; 117 Preise). 6.9.0.6: gegen Fassung 11.0.0-beta10 abgeglichen (Zauber aller neun
  Klassen, Ränge, Tierausbildung, Waffenfertigkeiten, Waffenmeister) –
  keine Abweichung; neu dort sind nur Rufrabatte, die WeintCodex
  weiterhin nicht einrechnet. Seit 6.14.0.2 ist jede Klasse eine
  Funktion, gebaut beim ersten Zugriff auf `T.CLASSES[klasse]` (Metatabelle;
  `pairs(T.CLASSES)` geht deshalb nicht) – gebraucht wird nur die eigene,
  die acht anderen kosteten als Tabellen gut 270 KB.
* **Ob etwas gelernt ist**, fragt die Seite den Client
  (`C_SpellBook.IsSpellKnown/IsSpellInSpellBook`, `IsPlayerSpell`). Ein
  ersetzter niedrigerer Rang zählt als gelernt (`ranks`), weil der Client
  ihn nicht mehr meldet.

**Fächer** (`TR.SECTIONS`): Jetzt lernbar · Vorstufe fehlt · Nächste
Stufen (bis zwei über der eigenen) · Später · Braucht ein Talent ·
Tierausbildung · Gelernt (standardmäßig eingeklappt, Knopf „Gelernte
zeigen“).

**Die Rechnung** *(seit 6.6.2.1, Beta-Test: „Kosten sind aufgelistet,
aber eine Rechnung, ob man überhaupt so viel Gold besitzt“)*. Oben in der
Zauberkarte drei Zellen: *Jetzt lernbar* (Anzahl · Kosten), *Dein Gold*,
*Danach* bzw. *Es fehlen*; darunter eine Zeile: „Reicht für n von m“ (die
Liste der Reihe nach gekauft – sie steht nach Stufe, wie der Lehrer sie
anbietet), was die nächsten zwei Stufen zusammen kosten und ob das Gold
dafür reicht, und was Waffenfertigkeiten extra kosten. In *Jetzt lernbar*
steht ein Preis rot, sobald die **laufende Summe** das Gold übersteigt –
nicht erst, wenn ein einzelner Zauber zu teuer ist. Der Detailbereich
wiederholt die Rechnung mit Waffen. `TR.Budget(state, cat, weapons)`
rechnet, `TR.Verdict(rest)` formuliert („bleiben …“/„fehlen …“), die
Startseite nutzt beide. Meldet der Client kein Gold (`money = nil`), gibt
es **kein Urteil** – „unbekannt“ ist nicht 0 (`unknown ≠ 0`).

**Tierausbildung ohne Zustand.** Ob der Begleiter eine Fähigkeit kennt,
sagt nur der Tierausbilder; die Seite behauptet weder „gelernt“ noch
„fehlt“ (`unknown ≠ false`).

**Waffenfertigkeiten**: gelernt / lernbar / ab Stufe N, darunter die
Waffenmeister der eigenen Fraktion mit Knopf „Karte“ – derselbe Weg wie
die Questgeber im Dungeonkompendium (`WeintCodex.QuestMap.Show`, dritter
Parameter ersetzt die Tooltipzeile: „Lehrt: Dolche“).

**Nicht übernommen:** Hexenmeister-Grimoires (der Client sagt nicht, ob
der Begleiter sie kann), Rufrabatte beim Lehrer, die Ignorierliste (der
Beta-Client speichert nichts über ein Neuladen), die Einbindung ins
Zauberbuch des Spiels (Taint-Risiko an geschützten Reitern).

**Die Navigationsspalte ist damit voll**: 644 von 684 px, genau die
40 px Luft, die `load_test.lua` verlangt. Ein weiterer Eintrag braucht
vorher eine Entscheidung, was zusammengelegt wird. Seit 6.6.2.1 steht
der Lehrer in der Gruppe **Leveln** (Übersicht, Charakter, Lehrer,
Dungeons, Gruppencheck); Schlachtzüge, Anmeldung und Kalender stehen in
**Schlachtzug** darunter – gleich viele Gruppen, gleich viele Einträge,
kein Pixel mehr.

## Klassenquests *(seit 6.15.0.0)*

Zweiter Reiter unter **Lehrer** (`modules/classquests.lua`,
`WeintCodex.ClassQuests`; `TR.Show(view)` baut die Reiterleiste „Zauber und
Waffen“ | „Klassenquests“, `TR.view` merkt den Reiter; `/wc klassenquests`,
`GoToTab("klassenquests")` über `Navigation.SUBTABS`). Gebraucht, weil
manche Zauber kein Lehrer hat: Begleiter des Hexenmeisters, Zähmen des
Jägers, Totems des Schamanen, Haltungen des Kriegers, Gestalten des
Druiden – 120 der 975 Quests lehren einen Zauber.

**Zwei Bestände, nie vermischt:**

* **Was es gibt** – `data/classquests.lua`, **erzeugt** von
  `.github/scripts/import_foreverguide.py` aus dem Addon ForeverGuide
  1.34.0 (seit 6.28.1.0; vorher 1.25.6) (Questie-Datenbank für Forever, Herkunft `community`): Nummer,
  englischer Name (nur Rückfall), Stufe, Mindeststufe, Völker (`ra`, Bit
  `1 << (Volk - 1)`), Geber/Abgabe als NPC-Nummer, Start an Gegenstand
  oder Objekt, Vor- und Folgequest, gelehrter Zauber, Belohnungen (aus
  Classic, `Q.REWARD_SOURCE`, Herkunft `classic`). **Keine Ziele, keine
  Texte.** Je Klasse eine Funktion, gebaut beim ersten Zugriff (wie
  `T.CLASSES`). `Q.NPCS` nennt Name und Lage nur für 220 NPCs (vor allem
  Klassenlehrer); seit 1.1.36.0 kommen Name und Lage zuerst aus
  `data/questdb.lua` (`CQ.Npc`), sonst „Geber nicht hinterlegt“. `Q.TRAINERS`: die
  Klassenlehrer je Klasse.
* **Wie weit du bist** – der Client, über
  `WeintCodex.DungeonPages.QuestState` (erledigt, im Questlog,
  abgabebereit). Antwortet er nicht: „Stand unbekannt“. Der Name einer
  Quest kommt vom Client (`C_QuestLog.GetTitleForQuestID`, nachgeladen mit
  `RequestLoadQuestByID`, neu gezeichnet bei `QUEST_DATA_LOAD_RESULT`),
  Zaubernamen ebenso.

**Abgleich mit der Questdatenbank *(1.1.36.0)*.** Die ältere Sammlung irrte
bei Völkern und Gebern („Verzweifeltes Gebet“ für Menschen; der Client führt
den Zauber nur für Zwerge). `data/classquests_fix.lua`, **erzeugt** von
`.github/scripts/import_classquest_fix.lua` (nach `import_questdb.py`
laufen lassen, danach im `.toc` hinter `classquests_ofa.lua`), hängt sich
in den Bau je Klasse: `DROP` (in Forever gesperrt oder ersetzt), `FIX`
(Volk, Geber, Abgabe), `ADD` (fehlte) und `Q.GROUP` (gleichwertig:
schließen sich aus, gleicher Name oder Zauber). `CQ.Merge` macht aus einer
Gruppe eine Zeile: die im Questlog oder erledigte, sonst die mit dem
nächsten Geber; `CQ.OtherGivers` nennt die übrigen. Nicht aufgenommen:
Nummern der Saison der Entdeckungen und Quests ohne Geber – ob Forever sie
anbietet, ist nicht belegt. Quests späterer Phasen (`np` der
Questdatenbank, `QH.NotYet`) stehen im Fach „Noch nicht im Spiel“.
Skyborne: `K.RaceBit` (Volk 95 = Stelle 33, 96 = Stelle 34).

**Fächer:** Abgabebereit · Im Questlog · Jetzt möglich · Bald (bis 5
Stufen über dir) · Stand unbekannt · Nach einer Vorquest · Später ·
Noch nicht im Spiel ·
Erledigt (ab „Nach einer Vorquest“ zugeklappt). **Vorquest:** Questie nennt
mehrere oft als Wahl (je Volk eine) – gesperrt ist eine Quest erst, wenn
der Client für jede antwortet und keine erledigt ist (`CQ.Blocked`).
**Volk:** ausgelassen wird nur, was sicher nicht passt (`CQ.ForRace`).
Klick auf eine Zeile setzt die Marke am Geber, wenn seine Lage bekannt
ist. **Klassenlehrer** (rechts): deine Fraktion, der nächstgelegene oben
(`K.ToWorld`/`K.PlayerWorld`, gleicher Kontinent), sonst nach Karte.
**Startseite:** Schritt „Klassenquest“ (`CQ.NextSpellQuest`) für die erste
Quest, die jetzt einen Zauber lehrt – vor den Dungeons, weil es den Zauber
nur dort gibt.

## Wildtierkunde *(Jäger, dritter Reiter unter Lehrer)*

Wunsch des Besitzers: ein Buch der zähmbaren Tiere für den Jäger. Eigener
Code und eigenes Aussehen (`modules/beasts.lua`); nur die **Daten** stammen
aus den Datendateien eines Jäger-Addons für Forever, dessen Code und Grafik
„All rights reserved“ sind – davon ist nichts übernommen, und kein Text im
Spiel nennt es.

- **Bestand:** `data/beasts.lua`, **erzeugt** von
  `.github/scripts/import_beasts.py` (liest die Dateien, führt sie nie aus).
  Je Tier ein Text wie in `data/questdb.lua` (~80 KB, 639 Tiere, 18
  Familien, 23 Fähigkeiten, Lagen für 525 Tiere, höchstens 10 Punkte je
  Gebiet). Herkunft im Kopf der Datei (cMaNGOS GPL-3.0, pfQuest MIT,
  warcraft.wiki.gg CC BY-SA, EG Link CC BY 4.0, Client-Tabellen). Art
  `classic`; als neu in Forever geführte Tiere `community`. Gebiete ohne
  bekannte uiMapID (Instanzen, neue Inseln) behalten den Namen, bekommen
  aber keine Kartenpunkte.
- **Nur für Jäger:** `TR.Show` baut den Reiter nur, wenn `UnitClass` HUNTER
  sagt; `/wc wildtiere` bzw. `Navigation.SUBTABS.wildtierkunde`.
- **Seite:** links Familien (dazu „Alle“, „Favoriten“, „Neu gesehen“),
  rechts Suche (Name, Familie, Gebiet, Fähigkeit; mit Text über alle
  Familien) und Liste in der Scrollfläche, gedeckelt auf `BL.MAX_ROWS`. Der
  Detailbereich zeigt das gewählte Tier mit Art („Aus Classic“ /
  „Unbestätigt“) und `S.Why`, „Auf der Karte zeigen“ (Marke der Questkarte
  am nächsten Spawn, eigene Punkte an allen Spawns des Gebiets),
  „Pfeil hierhin“ (`QA.SetCustom`) und Favorit.
- **Aufzeichnen** (`WeintCodex_SavedData.beasts`, je Konto): Anvisieren
  eines Tieres aus dem Bestand speichert Name, Stufe, Karte; nach
  Wildtierkunde (1462, `UNIT_SPELLCAST_SUCCEEDED`) zusätzlich, was
  `C_TooltipInfo.GetUnit` an Fähigkeiten mit Rang nennt – nennt er nichts,
  bleibt es „unbekannt“. „Neu“ = gesehen seit dem letzten Blick (gilt für
  die Sitzung).
- **Begleiter:** was er kann, liest `BL.ReadTraining` aus dem Fenster der
  Wildtierausbildung (klassisches `GetCraft*`, je Charakter). **Auf Forever
  nicht gemessen** – ebenso wenig, ob der Tooltip nach Wildtierkunde die
  Fähigkeiten nennt. Ohne Antwort: „unbekannt“, nie „keine“.

## Beute *(Navigation „Beute“, Gruppe Leveln, unter „Dungeons“)*

`modules/lootbook.lua` (`WeintCodex.LootBook`), Bestand `data/loot.lua`
(`WeintCodex.LootData`) – **erzeugt** von `.github/scripts/import_loot.py`
aus den *Datendateien* von AtlasLootClassic (Forever-Fassung, GPL-2.0;
geparst, nie ausgeführt; kein Code, keine Grafik; TBC/Wrath/SoD nicht).
59 Bereiche (25 klassische Dungeons, Weltbosse und 8 Schlachtzüge,
4 Forever-Dungeons, 9 Rufe, 8 PvP-Tafeln, 4 Set-Tafeln), 582 Bosse/Gruppen,
4381 Einträge, 3426 Gegenstände, 61 KB (Stand der ersten Fassung; seit
1.1.17.0 68 Bereiche mit 13 PvP-Tafeln – dazu die fünf von Forever,
`PVP_FOREVER_DE`, Art `community` –, 701 Gruppen, 4458 Gegenstände). Je Boss ein Text
„Name, NPC oder s<Set>, Nummer[:Dropchance][a|h]“.

- **Alle Gegenstände (1.1.53.0):** Rubrik `a` und der Abschnitt „Weitere
  Gegenstände“ unter jeder Suche. Bestand `data/itemindex.lua` – **erzeugt**
  von `.github/scripts/import_itemindex.py <QuestieDB-Ordner> <CSV-Ordner>`
  (25.127 Gegenstände): ItemSparse des Clients kennt nur rund 19.500, den
  Rest liefert der Server, darum ergänzt aus Item, QuestieDB (Namen,
  Quellen), wowsims/forever und Classic Era. Gelesen über
  `modules/itemindex.lua` (`II.Search`, `II.Sources`), Index erst bei der
  ersten Suche. Unbekannte Qualität bleibt unbekannt, keine Quelle heißt
  „Woher, ist nicht bekannt“. Keine Filterung nach der eigenen Klasse,
  außer der Spieler schaltet „für mich tragbar“ ein.
- **Platz:** eigener Eintrag in der Spalte direkt unter „Dungeons“ – er
  nimmt den Platz, den 6.61.1.0 freigegeben hatte (678 von 684 px, die
  Spalte ist wieder **voll**). Ein Reiter unter Dungeons ging nicht: deren
  Unternavigation hätte mit einer Zeile mehr die geforderte Luft
  unterschritten (Excavation Site, 28 statt 60 px). Die Unternavigation
  trägt die Rubriken (Wunschliste, Dungeons, Schlachtzüge, Ruf, PvP, Sets),
  die Seite links die Bereiche, rechts Abschnitte je Boss mit einem Raster,
  dessen Spaltenzahl aus der Breite gerechnet ist; höchstens
  `LB.MAX_CELLS` (240) Zellen, die Suche grenzt ein. Beide Listen liegen in
  Rollflächen der Seite (wie Wildtierkunde).
- **Herkunft:** `classic` für alles aus Classic, `community` für die
  Forever-Dungeons und für Gegenstände ab Nummer 100000 („neu in
  Forever“). Dropchancen stammen aus Classic; fehlt eine, steht keine da.
  Forever-Dungeons und -Schlachtzüge ohne Beute im Bestand fehlen ganz
  (keine Quelle, kein Eintrag). Keine Wertung, keine Bestenliste.
- **Namen, Bilder, Qualität, Platz** liefert allein der Client
  (`C_Item.GetItemInfo`, `GetItemIconByID`, `_G[equipLoc]`), gemerkt nur in
  der Sitzung; bis er antwortet: „lädt …“. `GET_ITEM_INFO_RECEIVED` zeichnet
  gebündelt neu (0,3 s). Instanz-/Fraktions-/Setnamen ebenfalls vom Client
  (`C_Map.GetAreaInfo`, `C_Reputation`, `C_Item.GetItemSetInfo`), sonst der
  deutsche Name aus dem Erzeuger.
- **Bedienung:** Tooltip `GameTooltip:SetItemByID`, Umschalt-Klick
  verlinkt im Chat, Strg-Klick anprobieren (`DressUpItemLink`), Rechtsklick
  oder Stern: Wunschliste. Belohnungen nur einer Fraktion sieht nur sie.
- **Wunschliste:** `WeintCodex_SavedData.loot.wish[itemID] = { k, b, t }`
  je Konto; ohne SavedData nur lesen.
- **Suche:** Bereiche und Bosse im festen Index, Wunschliste und bereits
  geladene Gegenstandsnamen im wechselnden (`core/search.lua`, Arten
  BEUTE/WUNSCHLISTE). `/wc beute`.
- Das Journal der Dungeonseite (Beute je Boss, oben) bleibt, wie es ist;
  „Zum Dungeon im Codex“ im Detailbereich führt von der Beute dorthin.
- **Auf Forever nicht gemessen:** ob die klassischen Nummern und
  Dropchancen auf Forever gelten (Blizzard hat die Beute überarbeitet), ob
  der Client die Forever-Nummern ≥ 100000 auflöst, und ob
  `GetItemSetInfo`/`DressUpItemLink` dort antworten.

## Ausmisten *(seit 6.94.0.0 nur beim Looten)*

> **Stand 6.94.0.0:** Seite und Knopf „Ausmisten“ sind entfernt (Wunsch des
> Spielers). Geblieben ist das Fenster „Löschen & looten“ bei vollen
> Taschen (`BT.ShowPopup`, `BT.Swap` – löscht nur auf Klick) und der Schutz,
> jetzt auch für Berufswerkzeuge (`BT.TOOLS`, Angelruten über die
> Unterklasse). Was unten über die Seite steht, ist Geschichte.


Wunsch des Spielers: „Trash visualisieren und sehen, was vielleicht mehr
wert ist als das, was ich gerade loote“. Verhalten nach dem Addon
LootTriage – **kein Code, keine Datendatei** daraus (es hat keine Lizenz).
Kein Spielertext nennt es.

- **Bewertung** (`ui/bagtriage.lua`, `WeintCodex.UIBagTriage`): je Platz
  der normalen Taschen Händlerpreis × Anzahl aus `GetItemInfo`. Liegt im
  eigenen Auktionspreis-Bestand (`ui/auctionprices.lua`, `AP.Lookup`) ein
  höherer Preis und ist der Gegenstand nicht gebunden, zählt der –
  Herkunft „Auktion“ steht an der Zeile. Nennt der Client keinen Preis:
  **Wert unbekannt**, nie 0, nie ein Vorschlag (gezählt im Fuß der Seite).
- **Vorschläge:** Grau immer (Händlerpreis 0 ist gemessen, nicht
  unbekannt), Weiß mit Händlerpreis, Grün nur auf Wunsch
  (`triageGreens`). Geschützt: was der Client Questgegenstand nennt
  (`GetContainerItemQuestInfo`, Klasse 12) und was ein Ziel im Questlog
  verlangt (Name aus `GetQuestLogLeaderBoard`), Verbrauchbares, Behälter,
  Reagenzien, Munition, Handwerkswaren/Material, Rezepte, Köcher,
  Schlüssel, alles ohne Händlerpreis (Ruhestein, Seelengebundenes ohne
  Wert), Ausrüstungssets und die **Behalten-Liste** je Charakter
  (`WeintCodex_SavedData.triage.keep["Realm|Name"][itemID]`). Eine eigene
  Liste der Questgegenstände gibt es bewusst nicht – nur, was der Client sagt.
- **Seite** (`modules/bagtrash.lua`, `WeintCodex.BagTrash`, auch
  `GoToTab("ausmisten")` über `Navigation.SUBTABS`): Belegung frei/gesamt,
  Summe der Vorschläge, die billigsten Plätze (Symbol, Name, Anzahl, Wert,
  Grund, „Behalten“). Nichts rollt: `BTP.Capacity` nimmt so viele Zeilen,
  wie die Karte trägt, der Rest steht als Zahl im Fuß. Schalter und die
  Behalten-Liste im Detailbereich.
- **Beute** (`LOOT_OPENED`, nur bei höchstens `BT.NEAR_FULL` = 2 freien
  Plätzen): Beute, die auf einen angefangenen Stapel passt, braucht keinen
  Platz; die wertvollste (Questbeute zuerst) bekommt die freien Plätze,
  jede weitere wird dem billigsten noch freien Vorschlag gegenübergestellt.
  Ist sie mehr wert: Goldmünze an ihrer Karte im Beutefenster, der Platz
  leuchtet gold in den Taschen (eigene Taschen `ui/bags.lua` und die des
  Spiels), Tooltipzeile „Lohnt sich: Platz von …“. Sonst im Tooltip „Wert
  im Vergleich“ bzw. „Ausmisten: Platz n von m“. **Gelöscht wird nie** –
  das bleibt Spielerhandlung.
- Schalter im Speicher des Komforts (`triageOn` ab Werk an,
  `triageGreens`, `triageAuction`), läuft wie der Bestand ohne Oberfläche.
  Gerechnet wird bei Ereignissen, nie je Bild; Einträge aus einem Vorrat.

**Questgegenstände aus ATT (1.0.26.0).** Zusätzlich zu dem, was der Client sagt (Klasse Quest, Questinfo, Ziel im Questlog), schützt `BT.QuestItemNeeded` Schlüssel und Gegenstände, die laut `data/questitems.lua` zu einer Quest gehören oder sie ausgeben – solange eine dieser Quests nicht als erledigt gemeldet ist; ohne Antwort des Clients gilt sie als offen. Die Datei ist **erzeugt** von `.github/scripts/import_questitems.py` aus `Data/QuestProviders.lua` von QuestItemCleanerForever; nur diese Datei steht laut dessen LICENSE unter MIT (aus der Forever-Datenbank von ALL THE THINGS), der Rest des Addons ist „All Rights Reserved“ – kein Code übernommen. „usable“ bleibt draußen (das Addon selbst traut der Liste wenig).

## Berufe *(seit 6.14.0.0)*

`modules/professions.lua` (`WeintCodex.Professions`), Navigation „Berufe“
unter Leveln, `/wc berufe`. Je Beruf: was du bei deiner Fertigkeit jetzt
lernen kannst, was dir noch Punkte bringt, was neu in Forever ist – und wo
der nächste Berufslehrer steht.

**Zwei Bestände, nie vermischt** (wie beim Klassenlehrer):

* **Was es gibt** – `data/professions.lua`, **erzeugt** von
  `.github/scripts/import_foreverguide.py` aus dem Addon ForeverGuide
  1.34.0 (6.28.1.0, vorher 1.25.6): 2.216 Rezepte in zwölf Berufen (Zauber, Gegenstand, Lernstufe,
  Schwellen gelb/grün/grau, Reagenzien, Lehrer oder Rezeptgegenstand,
  Händlergunst, Stand *neu/geändert/wie Classic*), 223 Lehrer mit Lage,
  Fraktion und Rang (1 bis 75 … 4 bis 300). ForeverGuide hat die Rezepte
  aus dem Forever-Client gelesen (Build 1.60.1, über wowforevertalents.com),
  die Lehrer aus der Questie-Datenbank für Forever – Herkunft `community`.
  Händler für Rezepte stammen aus Classic (`classic`). **Weggelassen:** der
  Abschnitt „Season of Discovery“ (280 Rezepte, im Client, ob in Forever
  lernbar, ist nicht belegt). Nur Fakten übernommen, keine Texte; die Namen
  nennt der Client (englisch nur als Rückfall, `P.NAMES`).
  Die Rezepte stehen als Zeilen je Beruf und werden erst beim Aufschlagen
  gelesen (`PRO.Recipes`) – als Tabellen kosteten 2.216 Rezepte ein
  Vielfaches.
* **Wie weit du bist** – der Client: Fertigkeit über
  `GetProfessions`/`GetProfessionInfo` (sechs Plätze *mit Lücken* – kein
  `ipairs`), sonst `GetNumSkillLines`/`GetSkillLineInfo` (Name des
  Berufszaubers). **Was du schon kannst**, liest die Seite aus deinem
  Berufsfenster, wenn es offen ist (`C_TradeSkillUI.GetAllRecipeIDs`/
  `GetRecipeInfo().learned`, sonst `GetTradeSkillRecipeLink` und
  `GetCraftRecipeLink`), und merkt es je Charakter
  (`SavedData.professions["Name-Realm"]`); neu Gelerntes trägt
  `NEW_RECIPE_LEARNED` nach. Vorher sagt nur ein „ja“ des Clients
  (`Trainer.Known`) etwas – „lernbar“ heißt dann „ab deiner Fertigkeit,
  vielleicht schon gelernt“, und die Seite sagt das. Welche dieser
  Abfragen Forever beantwortet, misst `/wcui prüfen` („Berufe“).
  **Gemessen** (6.14.0.1, Client 1.60.1 Build 70235, Jäger Stufe 16):
  Fertigkeit über `GetProfessions` (`GetSkillLineInfo` gibt es nicht);
  Gelerntes über `C_TradeSkillUI` (`GetTradeSkillRecipeLink` und
  `GetCraftRecipeLink` gibt es nicht) – `TRADE_SKILL_SHOW` 1,
  `TRADE_SKILL_LIST_UPDATE` 3; Lederverarbeitung: 592 Nummern vom Client,
  505 davon im Bestand, 6 gelernt. Die übrigen 87 stehen nicht im Bestand
  (vermutlich der weggelassene Abschnitt „Season of Discovery“ – nicht
  nachgeprüft). Ortsnamen der Lehrer nennt der Client: auf Forever teils
  englisch („Ironforge“, „Stormwind“, „Ashenvale“), teils deutsch
  („Wald von Elwynn“, „Das Brachland“) – so angezeigt, nicht übersetzt.

**Fächer** mit Fertigkeit: Beim Lehrer lernbar · Als Rezept lernbar ·
Bringt noch Fertigkeit (gelernt, unter Grau) · Bald (bis 25 Punkte über
dir) · Später · Lernstufe unbekannt · Gelernt, bringt nichts mehr – die
letzten drei zugeklappt („Alle zeigen“). Ohne Fertigkeit nach Rängen
(Lehrling … Fachmann), der erste offen. Die Schwierigkeit färbt wie im
Berufsfenster (`PRO.Difficulty`; Farben `skillOrange`… in `core/ui.lua`).
Die Lernstufe kann über der gelben Schwelle liegen (ein Rezept ist ab 75
lernbar und ab 55 schon grau) – kein Fehler der Daten. Lernstufe 0: mit
dem Beruf gelernt.

**Lehrer** (rechts): deine Fraktion; wer deinen **nächsten Rang** lehrt,
zuerst (aus der Obergrenze deiner Fertigkeit: 75 → Geselle …). Darin seit
6.14.0.1 der **nächste** zuerst: Entfernung aus der Weltlage, die der
Client rechnet (`C_Map.GetWorldPosFromMapPos` für Lehrer und Spieler,
nur auf demselben Kontinent); ohne Weltlage (in Instanzen) die eigene
Karte, dann der **niedrigere** Rang – die Fachleute stehen meist weit
draußen (gemeldet: ein Fachmann im Hinterland stand vor dem Gesellen in
Eisenschmiede). Die Zeile nennt Ort und „bis 150“, der Rangname steht im
Tooltip (vorher schnitt er den Ort ab). „Karte“ setzt die Marke
(`QuestMap.Show`). Annora (Verzauberkunst, Fachmann, in Uldaman) steht
ohne Lage – ohne Karte.

**Lehrer aus den Stadt-Pins** (1.1.21.0, Wunsch: „wo die einzelnen
Berufslehrer zu finden sind. Das muss ENDLICH in Codex enthalten sein“):
`PRO.TownTrainers(key)` liest die Berufslehrer aus `data/towns.lua`
(Felder `p` Beruf, `npc`, `n` Name; erzeugt von
`.github/scripts/import_naowh_qol.lua` aus Naowhs `Towns.lua`) und
`PRO.Trainers` hängt an, wen keine der Listen nach NPC-Nummer kennt –
**ohne Rang** („Rang unbekannt“). Der Titel („Journeyman/Expert/Artisan
…“) wird nicht als Rang gelesen: er widerspricht dem Rang aus Naowhs
RecipeData (`data/proftrainers_nf.lua`) in 119 von 121 Fällen.
Kräuterkunde und Kürschnerei fehlen in RecipeData ganz – dort bleiben die
Lehrer aus Classic mit ihren Rängen, plus die neuen von Forever ohne Rang.
Auf der Weltkarte stehen dieselben Lehrer seit 1.1.21.0 ab Werk
(`comfort.mapProfTrainers`, `docs/systems/ui.md`).

**Grenzen statt Zahlen** (6.14.0.1): Ohne Blick ins Berufsfenster nennt
der Detailbereich „Jetzt lernbar: bis zu 4“ (manches kannst du vielleicht
schon) und „Bringt Fertigkeit: mind. 6“ (was der Client als gelernt
bestätigt); erst danach feste Zahlen. Über der Liste erklärt eine Zeile
die vier Zahlen je Rezept (lernbar ab · gelb · grün · grau ab).
`/wcui prüfen` zählt die Ereignisse des Berufsfensters seit dem Laden und
beim letzten Lesen, wie viele Rezeptnummern der Client nannte und wie
viele davon im Bestand stehen – passen sie nicht, ist das ein Befund.

Zeilen werden wiederverwendet (500 Rezepte der Lederverarbeitung wären
sonst bei jedem Aufschlagen 500 neue Rahmen). Die Startseite bekommt den
Schritt „Beruf“ nur mit bekanntem Gelernten (`HM.Professions`).

### Werkzeuge der Berufe *(seit 6.129.0.0, `modules/proftools.lua`)*

Nach dem Verhalten von Profession Master („All Rights Reserved“, kein Code).
Umschalter unter dem Kopf der Seite „Berufe“ (die Spalte links ist voll):
Rezepte · Gilde · Planer · Farmen · Merkliste · Abklingzeiten.

- **Farmen** (1.1.46.0, `modules/farming.lua`, Bestand `data/farmspots.lua`,
  **erzeugt** von `.github/scripts/import_farmspots.py` – Lagen, Stufen und
  Dropchancen aus QuestieDB, Fischgründe aus Naowh Forever, nur Zahlen,
  `community`, Chancen aus Classic). Die Zahlen heißen, was sie sind:
  *mögliche* Fundstellen, nie Stück oder Gold je Stunde – wie schnell etwas
  wiederkommt, weiß niemand. Verglichen wird über die Dichte je 100 m
  geschätztem Rundweg; Lagen mit mehreren Sorten zählen anteilig, Gegner
  höchstens einmal je 25 m (gemeldet werden Sichtungen, keine Spawnpunkte).
  Wert nur aus eigenen Auktionspreisen (`PT.Price`), ohne Preis unbekannt.
  Gegner der eigenen Fraktion fallen heraus; Elite ist nie der Vorschlag,
  solange etwas anderes passt. `FM.MakeRoute` ersetzt eine vorhandene Route
  erst nach dem zweiten Klick. `FM.WhereBlocks` speist auch die Merkliste.

- **Berufslink im Chat** (1.1.41.4, `PT.OnTradeLink`): ein Fehler des
  Spiels. Berufslinks gehen nur zwischen Charakteren mit derselben internen
  Serverkennung, der Zahl in der GUID (`Player-<Kennung>-…`) – im EU-Forum
  von Forever mit fünf Spielern in einer Gruppe geprüft (gelesen über die
  Suche), passend zu zwei Bildern vom 29.12.2026. Die Nummer im
  Handelschannel folgt derselben Zuteilung; Stadt, Gruppe und Layer ändern
  nichts. `PT.SameHome` vergleicht die Kennungen, die Meldung nennt den
  Grund. Geöffnet wird nur, was bekannt ist (geteilt oder gemerkt). In
  1.1.41.2/.3 versucht und wieder ausgebaut: Fertigkeit der Gildenliste
  (`profession1Rank` nannte 1 statt 300), Abfrage
  `C_GuildInfo.QueryGuildMemberRecipes` (keine Antwort), Liste aller Rezepte.
- **Fremde Berufsbücher** (1.1.41.3): `PRO.Foreign` fragt das Spiel, ob das
  Fenster den eigenen Beruf zeigt; wenn nicht, liest `PRO.Scan` nichts in
  den eigenen Bestand. `PT.ReadForeign` merkt das Buch von
  **Gildenmitgliedern** (GUID des Klicks gegen `C_Club`, sonst Name) in
  `guildProfs` mit `link = true`; von Fremden wird nichts gemerkt.
- **Rezeptbücher von Blizzard** (1.1.42.0, `modules/guildbooks.lua`): die
  Companion legt `data/companion_guild.lua` hin (Vertrag
  `../Companion-Forever/docs/guild-recipes-bridge.md`). Alles, was Bücher
  liest, geht über `GB.Entry`/`GB.Each`, nie direkt über `PT.Guild()`: je
  Beruf gilt der neuere Stand (geteilt gegen Blizzard), der volle Name ist
  eindeutig, ein Vorname nur, wenn genau ein Mitglied damit den Beruf hat.
  Jede Anzeige nennt Stand und „Quelle: Blizzard“. Nachgeschlagene Spieler
  (`g=false`) stehen unter „Nachgeschlagen“, nie bei „Herstellbar von“.
  Rezepte ohne Eintrag im Bestand zählen nicht mit, das Buch nennt sie als
  Zeile. Nichts davon geht an andere Spieler.
- **Gilde:** eigene gelernte Rezepte gehen still an die Gilde (`WCPR`,
  `D|Beruf|Rang|Max|Teil|Teile|ids36`, `Q` fragt nach); geteilt wird nur,
  was im Berufsfenster gelesen wurde. Empfang in `SavedData.guildProfs`,
  nach 45 Tagen ohne Nachricht verworfen. Tooltip „Herstellbar von …“,
  Rezeptdetails „Wer es kann“ (Twinks + Gilde).
- **Planer:** je Punkt das Rezept mit den geringsten Kosten je erwartetem
  Punkt (Chance wie Classic), nur gelernte oder Lehrer-Rezepte; Preise nur
  aus den eigenen Auktionspreisen, fehlt einer: „Preis unbekannt“.
  **Seit 1.9.0.0** (Abgleich mit SkillUp Forever 0.20.3, nur Daten,
  `.github/scripts/import_skillup.py` → `data/professions_su.lua`):
  Schwellen aus Build 1.60.1.70707 (`P.SU_THRESH`, angewandt in
  `PRO.Recipes`: Gelb/Grau wo abweichend, Grün abgerundet wie der Client,
  „Lernen“ nur wo es über Gelb lag); Ränge je Beruf (`P.RANKS`, `classic`:
  Lehrer, Buch beim Händler, Quest je Seite, Fertigkeit und Stufe) –
  Erste Hilfe, Kochen und Angeln haben Ränge ohne Lehrer, und der Weg endet
  am letzten lernbaren Rang (`plan.stop`). Anzahl je Schritt reicht mit
  `PT.CONFIDENCE` (90 %) statt im Schnitt (`PT.Covered`, Verteilung der
  Punkte), der Schnitt steht im Hinweis. Nicht übernommen: Rezepte nur
  dort (die vier Lehrer-Heiltränke der Alchemie liegen in Forever in der
  Ersten Hilfe), Mehrfachpunkte je Herstellen, Lehrergebühren.
- **Merkliste:** `SavedData.profWatch` (Zauber → Anzahl), fehlende
  Reagenzien gegen Taschen + Bank, Twinks über den Bestand.
- **Abklingzeiten:** welche Rezepte eine haben, sagt der Client beim
  Herstellen (`SavedData.profCD`), keine feste Liste.
- **Herkunft vollständig (1.0.16.8, Bericht „Angeln/Fischrezepte“):** Naowh
  nennt höchstens sechs Händler je Rezept, der Questie-Import nannte vier.
  `PRO.Vendors` ergänzt die Naowh-Liste um alle aus `data/recipe_sources.lua`
  (je NPC einmal, deutscher Name, Preis von Naowh). Zweite Stimme ist das
  Addon „Crafter's Journal“ (nur Datendateien, `.github/scripts/cj_dump.lua`):
  `import_recipesources.py <QuestieDB> <CraftersJournal>` ergänzt Händler und
  Quests und schreibt `alt` (Rezeptgegenstand, der in Forever stattdessen lehrt –
  Disteltee 18160 statt 7678); `import_naowh_prof.py <Naowh> <CraftersJournal>`
  setzt `NF_FIX.lf` (Lernstufe, in der beide übereinstimmen, vor dem Bestand,
  OneForAll gilt danach weiter) und nimmt Rezepte ohne bekannte Herkunft auf,
  wenn beide sie kennen (Pirschersteak, Großes Hummerbankett).
- **Vorsicht beim Neuerzeugen (Update_10_12, 1.1.2.0):** Crafter's Journal liegt
  in keinem Draft mehr. `import_naowh_prof.py` und `import_recipesources.py`
  ohne zweiten Ordner werfen `NF_FIX.lf`, `NF_ADD` und die Händler/Quests der
  zweiten Stimme weg (gesehen: −322 Zeilen). Darum: alten und neuen Stand von
  Naowh/QuestieDB je **ohne** zweiten Ordner erzeugen und vergleichen – nur wenn
  sich dabei etwas ändert, gezielt übernehmen. Am 10.12. war beides gleich,
  die Dateien blieben.
- **Dritte Stimme für Lücken (1.1.2.0):** `data/professions_wt.lua` (`P.WT_SRC`,
  **erzeugt** von `.github/scripts/import_wt_recipesources.py` über
  `wt_rs_dump.lua` aus „What's Training? – Recipe Sources“ 12.0.0, Teil
  Camelot = Forever, MIT, nur Daten, `community`). Nur Rezepte des Bestands,
  zu denen `NF_SRC` keine Herkunft außer Kosten kennt (54): Händler (ohne
  Preis), Gegner (ohne Chance), Bosse, Quests mit Geber und Lage, Weltbeute.
  `PRO.NFSources` hängt die Zeilen an. Lehrer nicht (die kennt der Bestand).
  Prüfen Rezept für Rezept: Codex-Stand mit `PRO.Recipes/Vendors/OtherSources`
  ausgeben und gegen beide Quellen vergleichen.

## Endgame *(Navigation „Endgame“, Gruppe Leveln, seit 1.0.10.0)*

Wunsch des Besitzers: „eine Rubrik Level 60 oder Endgame“, „so intuitiv wie
möglich, mit Level 60 wird man abgeholt“. Vorher geprüft: keines der
verglichenen Addons hat einen Leitfaden für Stufe 60 – darum **kein** Text
„mach erst X, dann Y“. `modules/endgame.lua` führt zusammen, was belegt ist;
der Stand kommt vom Client, unbekannt bleibt „?“.

- **Als Nächstes** (Startseite der Rubrik, `EG.Next`): nur Folgerungen aus
  Daten und Client, höchstens acht – abgabebereite Dungeonquests, Einstimmungen
  im Questlog, der nächste Tier-0.5-Schritt (ab 58), Einstimmungen, die zur
  Stufe passen, fehlende Tier-0-Teile mit Fundort, Ruf-Belohnungen, die man
  schon kaufen kann. Jede Zeile mit Knopf (Questpfeil, Dungeon, Beute, Ruf).
- **Einstimmungen**: Ketten wie im Tracker (`ui/attunements.lua`). Seit
  1.1.11.0 (Wunsch nach dem Addon Attune: „wie man die Voraussetzungen
  erfüllt“, mit Übersicht je Charakter) in **feinen Schritten**
  (`AT.Steps`): jede Quest der Kette aus `data/questdb.lua` zerlegt in „ab
  Stufe“, Annehmen (Geber), Ziel (Ziel-NPCs – töten *oder* ansprechen, das
  sagt der Bestand nicht, darum nur „Ziel“), Benutzen (Objekte), Besorgen
  (Gegenstände mit erstem Fundort aus `i[]`), Ruf vor der Schlussquest
  (`rep`), Abgeben; zuletzt der Zugang (Schlüssel in der Tasche oder
  Schlussquest erledigt). Stand je Schritt true/false/nil (`AT.Tri`),
  „angefangen“ erst ab einem Schritt außer der Stufe. Zugänge ohne Quest
  tragen `steps` im Bestand (Scharlachroter Schlüssel). Im Detailbereich der
  Weg als Ablauf (`AT.FlowWidget`, Block `custom`): ein Kasten je Quest mit
  den Schritten als Zeilen, „ab Stufe N“ als Knoten, Linien dazwischen, das
  Ziel darunter; Klick auf eine Zeile setzt den Questpfeil (`AT.GuideStep`).
  Rahmen aus Pools, beim nächsten Zeichnen wiederverwendet. Zugänge beim
  Leveln (Maraudon, Kanalschlüssel Dalaran, Scharlachroter Schlüssel) in
  eigener Gruppe „Beim Leveln“; `EG.Attunements` (Fahrplan, Zähler) zählt
  weiter nur die für Stufe 60. Neu im Bestand: Wässrige Quintessenz (7486,
  Wohlwollend bei Fraktion 749), Kanalschlüssel Dalaran (92458 / 96984),
  Scharlachroter Schlüssel (Doan, 6487). **Nicht** aufgenommen: der Foliant
  von Dalaran – nur Attune nennt ihn (ohne Lizenz; kein Code, keine Daten
  übernommen), und `data/dungeons.lua` führt Lyn als seltenen Elite, nicht
  als Beschwörung.
- **Je Charakter** (1.1.11.0): `AT.Snapshot` schreibt beim Einloggen (nach
  8 s), nach jeder Abgabe, beim Stufenaufstieg und beim Öffnen der Rubrik
  `WeintCodex_SavedData.attune.chars[Name-Realm]` = Name, Realm, Klasse,
  Fraktion, Stufe, Zeit, je Zugang `{ d, t, s }` – nur lokal, nichts wird
  gesendet; ohne SavedData wird nichts geschrieben. Die Rubrik zeigt den
  eigenen Charakter zuerst (Stand jetzt), die anderen mit „Stand vom“;
  „Aus der Liste nehmen“ nur für andere (`AT.Forget`).
- **Tier 0.5**: `data/tier05.lua` **erzeugt** von
  `.github/scripts/import_naowh_tier05.lua` aus Naowh Forever 1.4.11
  (Discovery, dort seit 1.4.11 öffentlich; ForeverDungeonJournal hatte sie
  vorher nur unveröffentlicht – nicht übernommen). Nur Reihenfolge, Wahl je
  Fraktion, „eine von“, Klassenquests; Namen und Geber aus `data/questdb.lua`
  und dem Client. Ein Schritt gilt als erledigt, wenn eine seiner Quests es
  ist (`EG.StepDone`: true/false/nil).
- **Tier 0**: Dungeon-Set 1 der Klasse (`EG.T0`, Setnummern wie in Classic),
  Teile aus `data/loot.lua`, Besitz über `GetItemCount(id, true)`.
- **Dungeons ab 55** und **Ruf** (`modules/reppage.lua`).

**Die Seite** (seit 1.1.29.0, `modules/endgameview.lua`; Wunsch: „strukturiere
auch den Bereich Endgame übersichtlicher“). `modules/endgame.lua` sagt weiter,
*was* gezeigt wird (`EG.Lines`, `EG.Plan` – daraus liest auch die Startseite),
die neue Datei nur, *wie*:

- `EG.View(cat)` macht aus den Zeilen Abschnitte. Sorten (`EG.HEIGHT`):
  `header`, `hero` (nächster Lauf mit Dungeonbild und Marken `EG.RunChips`),
  `row`, `tall`, `slim` (eine Zeile mit Wert und Balken). Offenes zuerst,
  Erledigtes in einem Abschnitt mit `fold` (nur diese Sitzung, `EG.open`);
  gibt es nichts Offenes, steht es offen da.
- „Fertig“ entscheidet `EG.IsDone`, nicht die Farbe allein: Abgabebereites und
  ein Ruf mit einem Teil der Belohnungen sind grün, aber nicht fertig.
- Der Stand je Rubrik kommt aus **einer** Stelle, `EG.Stat` (Spalte und Kopf);
  unbekannt ist „?“ ohne Balken. Einstimmungen zählt überall `EG.AccessCount`
  (feine Schritte: fertig ist, wer hineinkommt).
- Während `EG.Show` rechnet jede Frage nur einmal (`memo`); danach fragt alles
  wieder den Client.
- `EG.Chosen`: ohne Auswahl die erste offene Zeile, im Fahrplan „Schon
  geschafft“. Unter `EG.WIDE` wird der Detailbereich schmal, der Fahrplan ohne
  Auswahl lässt ihn weg; Zeilen unter `EG.GO_MIN_W` haben keinen Knopf (er
  steht im Detailbereich).
- Der Fahrplan passt bei 800 px Fensterhöhe ohne Rollen (im kleinsten Fenster
  fehlt mit allen Meilensteinen offen eine Zeile); `load_test.lua` hält das Maß.
- `EG.DungeonName`: deutsch aus dem Bestand der Beute, nicht aus dem Gebiet des
  Clients – dort heißen beide Schwarzfelsspitzen gleich.

**Stufe 60** (`modules/fireworks.lua`): beim Aufstieg auf die Höchststufe
(`GetMaxPlayerLevel`, sonst 60) ein Feuerwerk – sechs Raketen abwechselnd
links und rechts, je 48 Funken, Farben der Palette, nur `media/ui/disc`
additiv, Bahnen als Formel der Zeit (keine Tabellen je Bild) – und nach
2,6 s der Kasten „Stufe 60!“ mit „Endgame öffnen“ (Rubrik auf „Als
Nächstes“). Wer schon 60 ist, bekommt den Kasten einmal je Charakter beim
Einloggen (`SavedData.endgame.greeted`), ohne Feuerwerk. `/wc feuerwerk`
spielt beides ab.

- **Reals (täglich)** (seit 1.1.27.0, `modules/reals.lua`, Bestand
  `data/reals.lua` **erzeugt** von `.github/scripts/import_reals.py`):
  einige Endgame-Bosse werfen einmal am Tag einen „Tarnished Undermine Real“
  (Währung 3469, Gegenstand 226404), Pix Xizzix in Beutebucht nimmt sie. Je
  Dungeon: wie viele Bosse heute noch einen werfen – je Charakter, aus
  `ENCOUNTER_END` mit Erfolg bis zum täglichen Neustart
  (`C_DateAndTime.GetSecondsUntilDailyReset`; ohne ihn „Stand unbekannt“, nie
  „offen“). Welche Bosse einen werfen, ist **umstritten** (Naowh nennt feste
  56, OneForAll lernt aus der Beute, Anleitungen sagen „ab Bossstufe 52“ oder
  „55“): die Liste ist Naowhs (`community`), dazu was WeintCodex selbst sieht –
  steigt die Währung höchstens `R.LEARN_WINDOW` (300 s) nach einem Sieg, wirft
  dieser Boss einen (`SavedData.reals.seen`, ganzes Konto; ein Boss außerhalb
  der Liste kommt so dazu). Preise aus Naowh und OneForAll, nur wo sie sich
  nicht widersprechen („~“); was der Händler selbst zeigt (`MERCHANT_SHOW`,
  `SavedData.reals.costs`), geht vor. Wie viele man hat: Währung + Gegenstand
  vom Client, sonst unbekannt – nie 0. Namen der Angebote vom Client.

## Entdecken: Bücher und Gemütlicher Schlafsack

**Seit 1.5.0.0** heißt der Eintrag in der Navigation „Entdecken“ (Kennung
weiter `buecher`). Die Unternavigation hat zwei Abschnitte (`isGroup`):
„Bücher der Bibliothek“ und „Questreihen“ mit „Gemütlicher Schlafsack“;
der Seitentitel folgt der Auswahl.

Seite „Bücher“ (`modules/books.lua`, 6.59.0.0): Bücher der Bibliothek aus
`data/books.lua` (erzeugt, `community`), bewertet nach Stufe und Lage
(`modules/library.lua`), Karte aus den Kacheln des Clients, Questpfeil.

Belohnungen ab 10, 20, 25 und **35** Büchern (die letzte, Quest 84394, ab
Stufe 50 beim Magierlehrer, `turnIn = "trainer"`). Bis 1.1.2.0 stand dort
30 (Naowh Forever 1.4.9); seit 1.1.3.0 35 nach Naowh Forever 1.9.4, das sich
auf Kommentare zu 84394 auf Wowhead Forever beruft (28.11.2026) – berichtet,
nicht aus dem Client, daher `community`. Die Bücher für den Magierlehrer
zählen mit. Vier Bücher (Theocritus, Rumi, Apothecary's Primer, Ta'zo)
nehmen beide Bibliothekare an (`NF_LIBRARY_SIDE` im Importer, geht vor
ForeverGuide); je Fraktion sind es 37 Bücher. Zwei Bücher gibt es auf
Forever nicht (79953, 81951) – sie stehen nicht im Bestand.

**Seit 1.4.0.0** steht darunter in der Unternavigation „Schlafsack“: die
versteckte Questreihe zum Gemütlichen Schlafsack (`data/sleepingbag.lua`,
`modules/sleepingbag.lua`), je Fraktion sieben Schritte plus die
Feuerstelle „Rekindle“ nebenbei. Nach dem Discovery-Bereich von Naowh
Forever (all rights reserved): übernommen sind nur Fakten – Objektnamen
(englisch, der Client nennt keine), Questnummern, Karten, Koordinaten; die
Hinweise sind eigene Sätze. Erledigt ist, was der Client als abgeschlossene
versteckte Quest meldet (der erste Schritt auch, sobald die Startquest
angenommen ist). Antwortet er nicht: „Stand unbekannt“, nie „0 von 7“.

## Gewinn beim Herstellen (1.4.0.0)

Werkzeug „Gewinn“ auf der Seite „Berufe“ (`PT.DrawProfit`, `PT.Profit` in
`modules/proftools.lua`), nach dem Verhalten von Naowh Forever Professions
(eigener Code). Erlös = eigener Auktionspreis des Erzeugnisses ×
Stückzahl (`C_TradeSkillUI.GetRecipeSchematic`, Mittel aus min/max) − 5 %
Gebühr; Kosten je Reagenz der günstigste bekannte Einkauf
(`PT.BuyPrice`: selbst gesehener Händler je Stück, `data/vendorprices.lua`,
Auktionshaus). Fehlt eine dieser Zahlen, steht das Rezept unter „Ohne
Preis“ mit dem Grund – nie ein geschätzter Gewinn. Die Einstellgebühr ist
nicht eingerechnet. Die Werkzeugleiste bricht seit 1.4.0.0 um (`PT.FitBar`,
Karten hängen am `f.BarHolder`).

### Nach Crafter's Journal (1.0.12.0)

Wunsch des Spielers; Crafter's Journal hat **keine Lizenz** – nur das
Verhalten, kein Code, keine Daten daraus.

- **Kisten** (Werkzeug „Kisten“, `PT.DrawCrates`, `PT.CrateBest`): Kisten für
  die Händlergunst (Währung 3402). `data/favorcrates.lua` **erzeugt** von
  `.github/scripts/import_favorcrates.py`: Füllungen aus Naowh Forever
  (`NaowhForever_QoL/Loot/WaylaidCratesData.lua`, aus dem Client; Mengen gegen
  den Zauber „Stock Crate“ der Kiste auf wago.tools geprüft), Gunst je Kiste
  aus OneForAll (`Data/FavorCrates.lua`, GPL-3.0, von Spielern gemeldet →
  `community`). Je Kiste die günstigste Füllung: Vorrat aller Charaktere
  zählt als bezahlt, Rest über `PT.UnitCost` (Händler, Auktion, selbst
  herstellen). Fehlt ein Preis: „unbekannt“.
- **Gewinn**: `PT.Profit(r, usable)` rechnet Zwischenprodukte über
  `PT.UnitCost` (kaufen oder herstellen), nimmt den Händler, wenn er mehr
  zahlt, und schlägt eine Menge vor (`PT.BATCH_SHARE` des Angebots, höchstens
  `PT.BATCH_MAX`; mit Marktsignal oder wenig Angebot `PT.BATCH_TEST`).
- **Marktsignale** (`ui/marketinfo.lua`, `MM.Signal`): aus `AP.History` (ein
  Preis je Tag, 7 Tage) und der Menge des letzten Scans – fällt/steigt
  (±15 %), steht (3 Tage gleich), viel Angebot (≥ 200). Unter zwei Tagen
  Verlauf: kein Wort. Zeile im Tooltip und im Gewinn-Hinweis.
- **Entzaubern** (`MM.Disenchant`, `MM.DisenchantValue`): Durchschnittswert
  nach der Tabelle aus **Classic** (aus dem Gedächtnis zusammengestellt,
  ungefähr; Forever kann abweichen), nur mit allen Materialpreisen. Tooltip
  „Entzaubern (Schnitt, aus Classic)“.
- **Planer**: Einkaufsliste markiert, was du mit deinem Sammelberuf selbst
  sammeln kannst (`PT.GatherInfo` über `data/zonegather.lua`).
- **Sammelberufe skillen** (1.0.12.1, `PT.DrawGatherGuide`,
  `data/gatherguide.lua` von Hand): im Planer für Kräuterkunde, Bergbau und
  Kürschnerei je Fertigkeitsbereich Gegenstände und Gebiete der eigenen
  Fraktion, Bergbau mit Verhütten. Fakten aus OneForAll 6.6.0
  (`Data/GatheringGuide.lua`, GPL-3.0), Sätze eigene, `community`.
