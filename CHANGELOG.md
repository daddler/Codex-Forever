# Changelog

Alle nennenswerten Änderungen an **WeintCodex — Forever Edition** werden hier
festgehalten. Format lose an [Keep a Changelog](https://keepachangelog.com/)
angelehnt; Versionsnummern folgen dem 4-teiligen Schema
(`MAJOR.MINOR.PATCH.BUILD`), nicht SemVer.

Die Fassung für *Mists of Pandaria Classic* (`daddler/WeintCodex`) hat ihren
eigenen Changelog und ihren eigenen Update-Kanal. Die beiden Zweige laufen
nicht zusammen.

## [1.2.0.5] – 2027-01-02
### Neu
- Talentplan vormerken (`TB.Stage` in `ui/talentbuilds.lua`): setzt die fehlenden Punkte des Plans über `C_Traits.PurchaseRank` als Vormerkung; Knopf in der Titelleiste des Talentfensters und im Planer. Bestätigt (`CommitConfig`) wird nur vom Spieler im Fenster des Spiels. Im Spiel ungemessen; eine Sperre wird erkannt und gesagt
- Gefolgter Plan je Talentspezialisierung (`followBuild`/`followBuild2`)
- `/wcui prüfen`: Zeile „Talentplan“

### Behoben
- Markierungen im Talentfenster erschienen auch beim Betrachten anderer Spieler und im Reiter der anderen Spezialisierung

## [1.2.0.4] – 2027-01-02
### Neu
- Talentplaner: eigenes Fenster im Codex-Stil (`ui/talentplanner.lua`), Pläne in der Liste statt im Kontextmenü, Name und geteilter Text in einem Feld, Klassenauswahl, Reihenfolge je Stufe, Verbindungen zwischen Talenten
- Verskillt: `TB.Drift` vergleicht gelernte Ränge mit dem ganzen Plan; rotes Kreuz im Planer und im Talentfenster, eine Chatzeile je neuem falschen Punkt (Stand je Charakter), „Plan anpassen“ (`TB.Adapt`), „Stand übernehmen“ (`TB.FromRanks`)

### Behoben
- Nach dem Einfügen eines Plans für eine andere Klasse zeigte der Planer beim nächsten Öffnen dessen Punkte am falschen Baum

## [1.2.0.3] – 2027-01-01
### Behoben
- Talentplaner: Der Knopf hing an `PlayerTalentFrame`, das es auf Forever nicht gibt. Er hängt jetzt an `PlayerSpellsFrame.TalentsFrame`; im selben Fenster zeigt das Zauberbuch „Codex: Lehrer“, die Talente „WeintCodex: Talentplaner“

### Neu
- Talentplaner in beiden Suchen (`P["fenster:…"]` in `data/help.lua`, geöffnet über `H.WINDOWS`) und als Knopf unter „Stufenaufstieg“; Esc schließt ihn

## [1.2.0.2] – 2027-01-01
### Behoben
- Kampfbericht: „Noch kein Kampf“, obwohl die Schadensanzeige einen zeigte. Gelesen wurde nur beim Kampfende; nach `/reload` oder bei sofortigem Folgekampf fehlte er. `DR.Pull` liest beim Öffnen und nach jedem Kampf die Liste des Spiels (`GetAvailableCombatSessions`) nach, ab 8 s, höchstens 15; ohne Uhrzeit und Ort, weil das Spiel sie dazu nicht nennt
- Nach dem Zurücksetzen der Messung (`DAMAGE_METER_RESET`) konnte ein neuer Kampf mit alter Nummer einen früheren Bericht ersetzen
- Entfluchen: „Läutern“ (Paladin) galt als Mittel gegen Magie; die Arten kommen jetzt aus der Beschreibung des Zaubers, sonst aus dem Bestand je Zauber (`DP.TypesOf`)

### Neu
- `/wcui messung` nennt den Stand des Kampfberichts, `/wcui prüfen` zählt beim Entfluchen Klicks, gewirkte Zauber und Aufleuchten, im Kampf und außerhalb

## [1.2.0.1] – 2027-01-01
### Behoben
- Messenger: „Nachricht anzeigen“ bei möglicherweise Anstößigem tat scheinbar nichts. Das Spiel gab die Zeile frei, tauschte den Text aber nur in seinen eigenen Chatfenstern aus. `MS.Reveal` gibt jetzt selbst frei (`UncensorChatLine`), liest `GetChatLineText` und tauscht die Zeile im Fenster; aus dem gespeicherten Verlauf nur, wenn Absender und Zeile noch passen. Im Spiel noch nicht gemessen
- Messenger: hält das Spiel eine eigene Nachricht zurück (`CAUTIONARY_CHAT_MESSAGE`), stand sie wie gesendet da. Jetzt „Nicht gesendet“ mit „Trotzdem senden“ und „Ändern“; zurückgehaltene Zeilen kommen nicht in den gespeicherten Verlauf

## [1.2.0.0] – 2027-01-01
### Hinzugefügt
- Kampfbericht (`ui/damagereport.lua`): nach dem Kampf einmal gelesen und klein abgelegt (`SavedData.dmFights`, je Charakter, ab Werk nur Bosskämpfe, höchstens 30) – Überblick, Tode mit den letzten Treffern, eigene Zauber gegen den Versuch davor, alle Versuche am selben Gegner; Melden in den Chat auf Klick, `/wcui kampfbericht`
- Todesanalyse aus `deathRecapID` und `C_DeathRecap`; ohne Treffer steht das da. Im Spiel noch nicht gemessen, `/wcui messung` nennt es
- Schadensanzeige: Fußzeile (Gruppe, eigener Platz, Tode), „Auf einen Blick“ im Tooltip, Ansicht „Ziele“, automatischer Zeitraum, „Fenster zeigen“, Symbol der Skillung (ab Werk aus)
- Chat: Uhrzeit vor Nachrichten über die Spieleinstellung `showTimestamps` (`CH.ApplyStamps`); eine eigene Wahl im Spiel bleibt
- Beute: Rubrik „Alle Gegenstände“ (`modules/itemindex.lua`, `data/itemindex.lua`, erzeugt von `.github/scripts/import_itemindex.py`), auch in der globalen Suche
- Abklingzeiten der Gruppe (`ui/groupcds.lua`, auf Wunsch, zehnte Ausnahme): Prefix `WCCD`, nur PARTY/RAID/INSTANCE_CHAT, nur Zaubernummer, Rest und Länge; Schalter `gcdShare` (ab Werk an), Fenster `gcdShow` (ab Werk aus). Während `InChatMessagingLockdown` wird nichts versucht, fremdes „bereit“ heißt dann „bereit?“
- Filter neben der Gruppensuche (`ui/groupfinder.lua`): liest `C_LFGList`, schreibt nichts in die Listen des Spiels; Unbekanntes bleibt sichtbar
- Zwischenzeiten und Verlauf (`ui/splits.lua`, `SavedData.dungeonRuns`, höchstens 20 Läufe je Instanz): Uhr ab dem ersten Kampf, über zehn Minuten draußen zählen nicht, nur tot Gesehenes ohne Zeit; Zeile „Läufe“ in „Dein Stand“
- DoT-Restschaden auf dem Lebensbalken (`ui/timetodie.lua`, `TD.ShowRest`): Plaketten (`ttdBar`) und eigener Zielrahmen (`dotRest`), beide ab Werk an; gerechnet wird mit geheimem Maximum nur vom Client
- Nächste fünf Punkte des Talentplans im Talentfenster (`ui/talentbuilds.lua`, `talentMark`)

### Behoben
- Entfluchen auf Klick: Kästchen gingen im Kampf aus, weil die Auren dort geheim sind. Jetzt färbt der Aurenbehälter des Spiels sie (`A.DispelMark`); im Spiel noch nicht gemessen, `/wcui prüfen` nennt die Zahl der Felder
- „Nächstes Talent laut Plan“ erschien nie: gelesen wird jetzt `C_Traits` statt `GetTalentTabInfo`
- „Schaden an Gegnern“ ließ sich nicht aufschlüsseln: `sourceCreatureID` wurde nicht übergeben
- Zauber-Tooltip: `combatSpellDetails` ist ein einzelner Eintrag, kein Feld – „Ziele“ erschien nie

### Geändert
- Die Fassung heißt 1.2.0.0 (Wunsch des Besitzers; der alte Eintrag 1.2.0.0 weiter unten stammt aus der Beta)
- Daten nachgezogen (Update_01_01): Beute, Quests (Ruf ab Neutral bei den Baumrindenfurbolgs), Rezeptquellen, Abzeichen; Raidzeiten aus BigWigs_Forever 12.1.21 (nur Zahlen)

## [1.1.52.0] – 2026-12-31
### Behoben
- Quests automatisch (`ui/everyday.lua`): mit Gesprächen im Codex-Stil kam es aus einem Gespräch heraus nie zur Annahme – das Ereignis erreicht `EV` vor `DL`, und `TryAccept` fragte schon beim ersten Versuch nach der Seite
- Eine nicht abgebbare, wiederholbare oder abgelehnte Quest wurde bei jedem Gespräch wieder als erste geöffnet und versperrte die übrigen. `EV.talk` merkt sich je Gespräch, was dran war
- Gespräch und Begrüßungsfenster werden bei `QUEST_LOG_UPDATE` und kurz nach dem Öffnen noch einmal gelesen; „fertig“ gilt auch, wenn nur das Questlog es sagt (`ReadyForTurnIn`)
- `CompleteQuest` und `GetQuestReward` werden wiederholt, wenn die Seite stehen bleibt
- Quests aus Gegenständen: das Angebot wird über `ShowQuestOffer` geöffnet. Im Spiel noch nicht gemessen
- Umschalt beim Ansprechen gilt für das ganze Gespräch

### Geändert
- Nie von selbst: wiederholbare Quests ohne Frist, Abgaben, die Gold kosten, und Quests, die für PvP markieren
- `/wcui prüfen` → „Quests automatisch“ zählt und nennt, warum zuletzt nichts geschah

## [1.1.51.0] – 2026-12-31
### Behoben
- Passende Fährte (`ui/trackfit.lua`): schwieg im Dungeon. `UnitCreatureType` ist auf Forever `SecretWhenUnitIdentityRestricted`, die Art des Gegners in Instanzen also nicht lesbar. `TF.Tile` reicht den verschlüsselten Wert jetzt an eine Leiste weiter, deren Füllkante die passende Zeile in ein Fenster schiebt; ohne Klick, weil das Addon die Zeile selbst nicht kennt. Im Spiel noch nicht gemessen
- Der Hinweis hing am Schalter „Auch im Kampf“ (ab Werk aus) und verschwand mit dem Pull. Er gilt jetzt immer auch im Kampf

### Geändert
- `/wcui prüfen` → „Passende Fährte“ nennt die Bedingung, die gerade fehlt, die Zahl der gelernten Fährten und die laufende

## [1.1.50.0] – 2026-12-31
### Hinzugefügt
- Sim-Anleitung: Schritt „Taschen vergleichen“ mit Bild (`media/simguide/taschen.blp`) und die Frage „In der Companion fehlen Teile aus meiner Bank“. `SG.EDITION` bleibt, die Anleitung geht dafür nicht noch einmal von selbst auf

## [1.1.49.1] – 2026-12-31
### Behoben
- `WeintCodex.ApplyCompactLayout` brach beim Wechsel von kompakt zu groß mit „Cannot anchor protected frames to regions“ ab, sobald die Raidplanung einmal offen war: ihr Knopf „Neu laden“ macht `TitleBarActions` geschützt, und der Bereich hing am Text der Fassung. Er hängt jetzt am Knopf „Kompakt“, die Breite wird gemessen

### Geändert
- Client-Attrappe: `SetPoint`/`SetAllPoints` brechen wie im Spiel ab, wenn ein geschützter Rahmen (auch nur über ein Kind) direkt oder über die Ankerkette an einem Text oder Bild hängt

## [1.1.49.0] – 2026-12-30
### Hinzugefügt
- Sim-Anfrage: anlegbare Teile aus Taschen und Bank mit vollem Itemstring (`SavedData.sim[…].stock`, `SE.ScanStock`), Platz des Gegenstands (`loc`) und Beidhändigkeit – für den Vergleich ganzer Zusammenstellungen in der Companion ab 1.12.0
- Knopf „Sim bereitlegen“ auf der Charakterseite, in Einstellungen und Suche (`SP.Button`); das Fenster geht auch bei ausgeschalteter Anfrage auf, „Bereitlegen“ schaltet sie ein
- „Raus da!“ im Kampf: Bodeneffekte aus `data/groundeffects.lua` (erzeugt von `.github/scripts/import_groundeffects.py` aus SpellEffect/SpellMisc des Clients) werden über `C_UnitAuras.AddAuraSound` beim Spiel angemeldet; dazu `FA.Rhythm` (Zaubertreffer im Sekundentakt, Lava) aus `UNIT_COMBAT`. Neuer Schalter `fireBeat`
- Erinnerung „Passende Fährte“ für Jäger mit Verbessertem Fährtenlesen (`ui/trackfit.lua`, Schalter `trackFit`, ab Werk an): Kreaturenart des Ziels gegen laufende Fährte, nur in Dungeon und Schlachtzug, Klick wirkt sie
- Dungeonkarten: gemessene Bosspositionen (`data/bosspositions.lua`, erzeugt von `.github/scripts/import_bosspositions.py`) – 48 Bosse, die bisher keinen Punkt hatten (alle acht von Blackmaw Hold), 22 berichtigt; Weltlage im Punkt, damit gilt sie auch auf dem Lageplan
- Dungeonkarten: Wege zwischen den Ebenen für alle mehrstöckigen Dungeons außer Scholomance (86 statt 7) und Eingänge für alle Karten (41)

### Geändert
- Dungeonkarten: Treppen als dunkles Schild mit Stufen und Zielebene statt heller Raute, Eingang dunkel hinterlegt; die Karte sagt, wenn der Ort eines Bosses nicht bekannt ist oder in einem Raum liegt, den sie nicht zeichnet

### Behoben
- „Mineraliensuche ist aus“ stand auch da, wenn ein anderer Aufspürzauber lief (Jäger mit „Wildtiere aufspüren“ im Dungeon): `GT.OtherActive` erkennt ihn, die Erinnerung schweigt dann und in Instanzen immer, der Wechsel Kräuter/Erz überschreibt ihn nicht mehr

## [1.1.48.0] – 2026-12-30
### Geändert
- Schlachtzüge · Tiefengrabhügel: „Als Nächstes“ aus `AT.Steps`, Pfeil nur zu Zielen, an denen jetzt etwas zu tun ist; zur Händlerin erst ab ausreichendem Ruf, zu Thera Duskwhisper mit einer Eulenstatuette in der Tasche (`RR.NextBlocks`)

### Behoben
- Dalaran: Banksymbol in der Abendruh entfernt – dort steht im Spiel kein Bankier (`ABSENT` in `import_naowh_qol.lua`)
- Fehlender Ruf bei den Behütern: die Unbefleckte Eulenstatuette zählt einmal je Charakter, nicht beliebig oft (`RR.MissingText`, `RR.ItemUsed`)
- Rufbalken und Texthöhen der Schlachtzugseite rechneten beim ersten Öffnen ohne den Detailbereich (`RaidPages.PageWidth`)

## [1.1.47.0] – 2026-12-29
### Hinzugefügt
- Questhilfe: Ruf je Quest (Feld 24 in `data/questdb.lua`, „Fraktion:ab:unter“), verglichen mit dem Ruf aus dem Client (`QH.RepOK`); Questlinks und der Anfang einer Questreihe nennen den fehlenden Ruf (`QH.RepLine`)
- Import: Rufbedingungen, die nur im Questtext stehen (110), und Geber, die mit dem Startruf feindselig sind (Bau der Baumrindenfurbolgs, 15 Quests)

### Behoben
- Quests der Baumrindenfurbolgs standen auf der Karte, obwohl der Ruf fehlte
- Quests mit bekannter Rufbedingung wurden nie angeboten, auch bei ausreichendem Ruf

## [1.1.46.0] – 2026-12-29
### Hinzugefügt
- Berufe · Farmen (`modules/farming.lua`, `data/farmspots.lua`): Kräuter, Adern, Gegner und Fischgründe je Karte; Gebiete nach Dichte je Rundweg oder nach Wert aus eigenen Auktionspreisen, Vorschlag nach Stufe und Fertigkeit, Karte, Chancen, Farmroute, Questpfeil. „Lohnt sich“: Gegner nach Materialwert. Fundorte auch in der Merkliste.
- Taschen-Helfer (`ui/bagextra.lua`): „Behälter von selbst öffnen“ und „Material für“ im Tooltip, beide ab Werk aus.
- Seltene Gegner: 52 ergänzt (`data/rares_nf.lua`).
- Bosszeiten: Tigerfuror (Rat der Dornen), Mehrfachschuss (Stillwind) mit wechselndem Abstand.
- Schlachtzugseite: Hinweis, warum eine Fraktion in der Rufliste fehlen kann.
### Geändert
- Abgleich aller genutzten Sammlungen (Update vom 29.12.2026): Beute, Questgeber, Städte, Sammelgebiete, Kassetten, Wildtiere, Rezeptquellen.
### Behoben
- Del'lynars Unaufhaltsamer Vorstoß stand unter zwei Zaubernummern doppelt in der Zeitleiste.
- Dungeonkarte der Blackrockspitze: Stadion von Blackrock an der Unterzone erkannt.

## [1.1.45.0] – 2026-12-29
### Hinzugefügt
- Ruf und Zugang der Schlachtzüge (`data/raidrep.lua`, `modules/raidrep.lua`): Karte „Ruf für die letzten Bosse“ in den Tiefengrabhügeln (Wohlwollend bei „Die Behüter“ für die Aufwendige Filigranarbeit, daraus die Brosche der Wächterinnen), dein Stand vom Client, was fehlt, Rufquellen mit Mengen, Questpfeil zur Rüstmeisterin.
- Einstimmung „Tiefengrabhügel: letzte Bosse“ (`data/attunements.lua`): fünf Splitter, Edelstein, drei Quests; auch unter Endgame, je Charakter und im Tracker. Neue Felder für Zugänge, deren Kette die Questdatenbank nicht verbindet (`chain`, `before`, `starts`, `count`, `from`, `rep.quest`).
- Bossseiten: Splitter und Ruf je Boss, bei den Bossen hinter der Tür der Hinweis auf die Brosche; Marke „Brosche“ in der Bossliste.
- Hyjalgipfel und Onyxias Hort: ausdrücklich „kein Ruf nötig“, mit Drachenfeueramulett bzw. den Rufquellen für die Belohnungen.
- Ruf-Seite: Rüstmeisterin der Behüter, Rufquellen für beide Fraktionen.
### Geändert
- Schlachtzugseite: die ID dieser Woche steht als Zeile in „Dein Stand“ statt in einer eigenen Fläche.
- Herkunft der Bosslisten: der Hinweis „Reihenfolge aus der Beta“ stimmte seit 1.1.35.0 nicht mehr.

## [1.1.44.0] – 2026-12-29
### Hinzugefügt
- Symbole auf den Gruppenrahmen: „In eine Reihe“ legt alle eigenen Zauber nebeneinander, die Reihenfolge ändert man durch Ziehen. Griff für die ganze Reihe (Platz, gemeinsame Größe), Umbruch im schmaleren Schlachtzugrahmen, je Klasse gemerkt, auflösbar.
- Zauber auf Zauber gezogen tauscht die Plätze; ein neuer Zauber ersetzt den alten. Mit Umschalt liegt er weiterhin frei, auch darüber.

## [1.1.43.0] – 2026-12-29
### Hinzugefügt
- Gruppenrahmen · Symbole (`ui/groupdesigner.lua`): ein vergrößerter echter Gruppenrahmen, in den man Zauber und Symbole zieht. Einrasten an Kanten, Mitte und Nachbarn (Umschalt: frei), neun feste Plätze, Größe je Symbol, Gruppe/Schlachtzug, Beispielgruppe, Rückgängig, Zurücksetzen. Erreichbar über die Klickzauber und `/wcui symbole`.
- `ui/groupplace.lua`: Lage und Größe jedes Symbols an einer Stelle, als Anteil des freien Wegs gespeichert, damit sie in jeder Rahmengröße im Rahmen liegt. Rahmen, Beispielgruppe und Editor fragen dieselbe Funktion.
- Acht statt vier Felder für eigene Zauber, je Klasse gemerkt; eigene Plätze für Buffs, Debuffs, Rolle, Krone, Zielmarkierung und fehlende Buffs.
### Geändert
- Die Seite „HoTs & Bannen“ heißt „Bannen“; Zauber und Plätze stehen auf „Symbole“. Bisherige Einstellungen gelten weiter, bis etwas verschoben wird.
- Die Beispielgruppe zeigt alle belegten Felder, Buffs und Debuffs an ihrem Platz.

## [1.1.42.0] – 2026-12-29
### Hinzugefügt
- Rezeptbücher von Blizzard: `data/companion_guild.lua` (leer ausgeliefert, geschrieben von der Companion ab 1.10.0) trägt die gelernten Rezepte der Gilde und nachgeschlagener Spieler, auch ohne WeintCodex. `modules/guildbooks.lua` führt sie mit den geteilten zusammen: je Beruf gilt der neuere Stand, nichts älter als 30 Tage. Zu sehen unter Berufe · Gilde, in der Suche, „Wer es kann“, „Herstellbar von“ und nach dem Klick auf einen Berufslink. Vertrag: `../Companion-Forever/docs/guild-recipes-bridge.md`.
- Berufe · Gilde: je Beruf acht Personen, dann „Alle anzeigen“; die Suche nennt je Rezept höchstens acht.
### Geändert
- Kennt WeintCodex ein Buch nicht, nennt die Meldung nach einem Berufslink den Weg über die Companion.
- Gleiche Vornamen: ein Vorname zählt nur, wenn genau ein Mitglied damit den Beruf hat; sonst entscheidet der volle Name.
### Behoben
- Erste Hilfe kam beim Teilen mit der Gilde nie an: der Schlüssel `first-aid` fiel wegen des Bindestrichs durch die Prüfung (`PT.Decode`).

## [1.1.41.4] – 2026-12-29
### Behoben
- Zwei Spieler nebeneinander in einer Gruppe, der Berufslink geht trotzdem nicht: der Rat aus 1.1.41.3 (dieselbe Stadt) war falsch. Berufslinks gehen nur zwischen Charakteren mit derselben internen Serverkennung (Zahl in der GUID; im EU-Forum von Forever mit fünf Spielern geprüft). WeintCodex vergleicht sie (`PT.SameHome`) und nennt den Grund.
### Entfernt
- Die Liste aller Rezepte nach einem Berufslink: sie sagte nichts über die Person. Es öffnet sich nur noch ein Buch, dessen Rezepte bekannt sind. Ebenso die Abfrage der Gildenliste (keine Antwort des Spiels) und deren Fertigkeit im Bericht.

## [1.1.41.3] – 2026-12-29
### Hinzugefügt
- Geht das Berufsbuch eines Gildenmitglieds einmal auf, merkt sich WeintCodex dessen Rezepte (`PT.ReadForeign`, Eintrag mit `link = true` in `guildProfs`, nichts wird gesendet). Danach hilft es auch, wenn der Link nicht aufgeht, und in „Wer es kann“, Suche und Tooltip.
### Behoben
- Ein fremdes Berufsbuch (Berufslink, Gildenliste, Handwerker-NPC) wurde als eigenes gelesen: seine Rezepte standen beim eigenen Charakter und gingen bei gleichem Beruf so an die Gilde. `PRO.Foreign` erkennt es jetzt. Schon eingelesene Hauptberufe, die der Charakter gar nicht hat, verschwinden nach dem Einloggen (`PRO.DropForeign`); beim selben Beruf berichtigt der nächste Blick ins eigene Berufsfenster.
- Neben einem fremden Buch erschien der Skill-Weg.
- Bild eines Spielers: der Link eines Verzauberers aus dem Handelschannel öffnete sich, der eines Gildenmitglieds nicht. Links gehen offenbar nur auf demselben Server (passt zu Meldungen im Fehlerforum, nicht bewiesen). Die Meldung sagt das jetzt, nennt den Ort des anderen und die eigene Nummer im Handelschannel.
- Meldung mit Bild: das Rezeptbuch aus einem Berufslink nannte Fertigkeit 1, der Spieler hat 300 – darum standen dort nur fünf Rezepte. Die Fertigkeit stammte aus der Gildenliste des Spiels und stimmt nicht. Sie wird nicht mehr verwendet; geöffnet werden alle Rezepte des Berufs zum Nachschlagen (`PT.DrawAll`), ohne Aussage, was der andere kann.
- Stand die Seite „Berufe“ schon offen, öffnete ein Klick auf einen Berufslink das Rezeptbuch nicht.
- Der Knopf „Aufträge“ lag auf der Seite „Berufe · Gilde“ über dem Suchfeld.
- Verzauberungen ohne Symbol zeigen jetzt das Symbol ihres Zaubers.
### Geändert
- Antwortet das Spiel auf die Abfrage der Gildenrezepte nicht, wird in dieser Sitzung nicht noch einmal gewartet. `/wcui prüfen` zählt, welche Fertigkeiten die Gildenliste nennt (nur Zahlen).

## [1.1.41.2] – 2026-12-29
### Behoben
- Meldung mit Bild: ein Gildenmitglied verlinkt sein Verzauberungsbuch, der Klick öffnet nichts. Das ist ein Fehler des Spiels: im Fehlerforum von Forever mehrfach gemeldet, auch ohne Addons; laut Blizzard zeitweise und nicht an einen Kanal gebunden, in Untersuchung. WeintCodex kann den Link nicht reparieren, geht aber jetzt drei Wege: Gildenmitglied → das Spiel selbst nach dessen Rezepten fragen (`C_GuildInfo.QueryGuildMemberRecipes`, keine Addon-Nachricht; ob Forever antwortet, ist nicht gemessen), dann geteilte Rezepte wie bisher, sonst ein Rezeptbuch nach der Fertigkeit aus der Gildenliste (`PT.DrawMaybe`), getrennt nach Lehrer und Rezept und als „wahrscheinlich“ gekennzeichnet.
- Die Meldung im Chat behauptete, es liege am fehlenden WeintCodex des anderen. Sie nennt jetzt den Fehler des Spiels und den sicheren Weg: einzelne Rezepte verlinken.
- War das eigene Berufsfenster beim Klick schon offen, galt der Link als geöffnet. Umschalt-Klick auf einen Berufslink löste die Hilfe ebenfalls aus.
### Geändert
- `/wcui prüfen` nennt je Berufslink, ob der Besitzer in der Gilde ist, ob das Spiel gefragt wurde und welche Fertigkeit die Gildenliste nennt.

## [1.1.41.1] – 2026-12-29
### Behoben
- Derselbe Spieler mit 1.1.41.0: Leiste 2 bleibt jetzt unten (bestätigt: sie war am ausgeblendeten Erfahrungsbalken eingerastet), aber Leiste 3 war unsichtbar. Laut Bericht hatte sie gar keinen Anker mehr. Eine sichtbare Leiste ohne Anker kommt jetzt ebenso an ihren gemerkten Platz zurück; geht der Anker an Leiste 1 nicht, an dieselbe Stelle am Bildschirm. Warum das Spiel den Anker nicht setzen konnte, ist noch offen.
### Geändert
- `/wcui prüfen` nennt je Leiste auch den gespeicherten Anker des Layouts, Rahmen ohne Anker und Anker, die im Kreis hängen – dazu Leiste 1, Mikromenü, Taschenleiste und Erfahrungsbalken.

## [1.1.41.0] – 2026-12-29
### Behoben
- Bilder eines Spielers (Hexenmeister, Stufe 60, eigenes Layout): nach dem Einloggen lagen Leiste 2 und 3 oben links, erst der Bearbeitungsmodus schob sie zurück. Das Spiel stellt beim Laden alle Rahmen nach oben links und ordnet Balken und Leisten am Standardplatz danach nur, wenn sie sichtbar sind; eine Leiste, die an einem ausgeblendeten Rahmen eingerastet ist (Erfahrungsbalken auf 60, Begleiterleiste), bleibt dort hängen. WeintCodex merkt sich den richtigen Platz nach dem Bearbeitungsmodus (`AB.LearnSpots`) und holt sie zurück (`AB.RescueBars`) – nie im Kampf, nie ohne gemerkten Platz, nie eine Leiste am Standardplatz. Die Ursache ist im Quelltext der Spieloberfläche nachgelesen, am Rechner des Spielers noch nicht bestätigt.
### Hinzugefügt
- `/wcui prüfen` nennt je sichtbarer Leiste, woran sie hängt und ob der Rahmen ausgeblendet ist.

## [1.1.40.1] – 2026-12-29
### Behoben
- Meldung eines Spielers (Jäger, Stufe 60): nach dem Einloggen kam nur „Neuer Sim empfohlen“, aber keine Erklärung dazu. Der Hinweis kam vor der Anleitung und auch in Instanzen, wo die Anleitung wartet. Steht die Anleitung noch aus, kommt sie jetzt zuerst und der Hinweis nach dem Schließen (`SG.Waiting`, `SP.Offer`).
- Die Anleitung galt schon beim Aufgehen als gesehen. Ein Neuladen oder ESC im falschen Moment, und sie kam nie wieder. Jetzt zählt sie erst beim Schließen und nur, wenn sie mindestens fünf Sekunden offen war (`SG.OnClosed`). `SG.EDITION` steigt auf 2: sie erscheint bei allen noch einmal, weil sie manchen in 1.1.40.0 entgangen ist.

## [1.1.40.0] – 2026-12-28

### Neu
- Bebilderte Sim-Anleitung (`modules/simguide.lua`, Wunsch des Besitzers): acht Seiten, „Dein Stand“ mit fünf Zeilen (unbekannt ≠ fehlt), einmal je Account von selbst auf Stufe 60 (25 s nach dem Einloggen, 60 s nach dem Aufstieg; nie im Kampf, in einer Instanz, tot oder neben Einführung und Willkommen), „Später“ fragt beim nächsten Einloggen. Aufruf: `/wc sim hilfe`, Einstellungen → Zugriff & Daten, Suche, „Anleitung“ im Fenster „Neuer Sim empfohlen“, Aufgabe „Sim einrichten“ auf der Startseite. Vertrag und Gegenstück der Companion (ab 1.9.0): `../Companion-Forever/docs/sim-bridge.md`, Abschnitt *Die Anleitung*.
- `.github/scripts/make_simguide.py` mit `simguide/shots.html`: neun eigene Zeichnungen, BLP für das Addon und PNG für die Companion.
- `SG.SupportText`: welche Talentbäume der eigenen Klasse wowsims nicht oder nur vorläufig rechnet, aus `support` in `data/companion_sim.lua` (Companion ab 1.9.0). Fehlt die Angabe, sagt die Anleitung nichts dazu.

### Behoben
- Meldung mit Bild (frischer Magier): „Rüstung (Frost, Eis oder Magie) fehlt“, obwohl die Frostrüstung anliegt. `R.OnlyPrereq` hielt jeden Zauber, der im Lehrerbestand nur als Voraussetzung steht, für ein Talent und überging seine Aura. Das trifft Startzauber, die kein Lehrer lehrt: Frostrüstung Rang 1 (168) und Dämonenhaut Rang 1 (687). Jetzt zählt nur `requiredTalentId`.

### Geändert
- Die kurze Frage nach der Sim-Anfrage (`SE.Ask`) wartet, bis die Anleitung gesehen ist; das Hinweisfenster geht nicht auf, solange sie offen ist.

## [1.1.39.3] – 2026-12-28

### Geändert
- `data/boss_timers_logs.lua` und `data/boss_ids_logs.lua` neu erzeugt (Stand 28.12.2026, 2995 Dungeonberichte, bis 30 Siege je Boss): 246 Bosse mit Zeiten (vorher 237, mit den von Hand gepflegten 241), 21 gemessen ohne feste Zeit, 706 Zauberfenster (vorher 642). Jarien und Sothos an der Encounter-Nummer erkannt (3760). Keine festen Zeiten mehr: Lady Sarevess, Whitemane, Obsidian Sentinel – die früheren hingen an wenigen Kämpfen.

### Behoben
- `import_wcl_timers.py`: Fähigkeiten zählten gegen **alle** Kämpfe, auch gegen die, die vor ihrem ersten Einsatz vorbei waren. Mit kürzeren Siegen fielen so sichere späte Zeiten weg. Jetzt zählen nur Kämpfe, die lang genug waren (`ENOUGH`), das gilt auch für die Wiederholung. Reicht die Gelegenheit nicht, bleibt die frühere Messung stehen (`carry`): nicht gemessen ist nicht „gibt es nicht“. Raids bis 8 statt 6 Zauber je Boss.
- Zwei Zaubernummern mit demselben Namen (Umbrinoth, Del'lynar): die gemessene überschrieb die von Hand gepflegte Zeit. Jetzt gilt je Name der erste Eintrag, und das ist der von Hand.

## [1.1.39.2] – 2026-12-28

### Behoben
- Meldung eines Spielers: Die Hauptleiste rückt ab und zu nach oben und kurz darauf wieder runter. Die Knöpfe hingen an der Oberkante der Leiste, die Leiste selbst am unteren Bildschirmrand; bemisst das Spiel sie neu (`Layout`), nahm sie die Knöpfe mit, und im Kampf durfte WeintCodex sie erst danach zurechtschneiden. Neu `AB.Origin`: Knöpfe und Fläche hängen an dem Punkt, an dem die Leiste selbst hängt. Aus dem Quelltext des Spiels hergeleitet, beim Spieler nicht gemessen.

### Neu
- `AB.WatchBar` (nur Lesen, zweimal je Sekunde): Springt die erste Taste, steht in der Spur der Fehlerberichte und in `/wcui prüfen` („Leiste 1“), was sich geändert hat – Höhe, Unterkante, Größe, Mikromenü, Kampf.

## [1.1.39.1] – 2026-12-28

### Behoben
- Fehlerbericht „Verboten: CopyToClipboard()“ (1.1.38.1): Rechtsklick auf den Namen **im Text** des Flüsterfensters öffnete das Menü des Spiels ohne `ER.NoteMenu`, das Auffangnetz von 1.0.6.20 griff dort nicht. Neu `MS.ClickLink` und `ER.OwnMenu`: In jedem Menü, das WeintCodex selbst öffnet, bekommt „Charaktername kopieren“ den eigenen Weg (`ER.FixMenu`), statt auf die Sperre zu warten.
- Linksklick auf denselben Namen und „Flüstern“ in diesem Menü öffneten die Chatzeile des Spiels aus WeintCodex heraus – genau das, was der Messenger seit 1.1.18.0 nicht mehr darf. Beides führt jetzt ins eigene Fenster.

## [1.1.39.0] – 2026-12-28

Wunsch: „Schau dir alle Addons an und aktualisiere Codex so gut wie möglich. Wichtig sind ALLE Sachen, die die anderen Addons auch haben.“ (Archiv vom 28.12.). Alle Datenbestände neu erzeugt, die fehlenden Funktionen mit eigenem Code gebaut. Neue Schalter sind ab Werk aus.

### Neu
- Inventar: Ansichten „Vergleich“ und „Goldbuch“ (`ui/charlog.lua`), „Schnäppchen“ (`ui/deals.lua`). Gold wird dem Fenster oder Ereignis davor zugeordnet, 60 Tage, Rest „Sonstiges“. Spielzeit nur aus `/played` (mitgehört oder auf Wunsch einmal je Einloggen gefragt).
- Gruppencheck: Spalte „Talente“, fehlende Verzauberungen als Befund, „Ø Stufe“ der Gruppe.
- Komfortseiten: „Weniger Klicks“ (`ui/fewerclicks.lua`), „Aufräumen“ (`ui/declutter.lua`), „Chatfilter“ (`ui/chatfilter.lua`), „Automatische Makros“ (`ui/smartitems.lua`), „Leistenbelegung“ (`ui/barsets.lua`), „Wenig Leben“ (`ui/lowhealth.lua`), „Taschen-Helfer“ (`ui/bagmarks.lua`), „Notizen zu Spielern“ (`ui/playernotes.lua`), „Rezepthändler“ (`ui/recipevendors.lua`).
- PvP: Zeiten im Schlachtfeld (`ui/bgtimers.lua`). Questhilfe: Warnung vor Quests, die eine andere schließen (`ui/questlead.lua`); Questgeber mit Umschalt+Rechtsklick ausblenden.
- Erinnerungen: kein Gesundheits-/Manastein, Angel oder leere Hand, Schmuckstück der Argentumdämmerung nicht angelegt (`ui/reminderextra.lua`).
- „Bequem“: Nummern im Tooltip (`/wcui nummer`), erfüllte Wünsche abhaken (`ui/tipids.lua`).
- Taschen: Kategorie „Ausrüstungssets“.

### Geändert
- Daten neu: Quests, Dungeonbeute, Bossfähigkeiten, Berufe und Rezeptquellen, Questgebiete, Raidkarten, Reals. Wochenquest 96919 ergänzt.
- Rat der Dornen: Hurrikan 30,0/48,2 s, neu Rindenhaut (10,9/20,65 s) und Insektenschwarm (46,25/46,16 s). Del'lynar: Inexorable Advance frühestens nach 42,2 s. Fähigkeitenlisten von sechs Raidbossen ergänzt.

- Berufe: Herkunft für vier Verzauberungen (Quest „Dust to Dust“), Preise für zwei Klauen bei Aendel Windspear und drei Winterrezepte. Dieselbe Quest oder derselbe Händler aus zwei Sammlungen steht nur noch einmal da (`PRO.NFSources`).

### Behoben
- Vier Rezepte nannten falsche Materialien: bei SAF-T Nitro Boosts, SAF-T Teleport und EZ-Thro Magnetic Displacer fehlte das Grundgerät, Truesilver Conduit braucht zwei kleine strahlende Splitter statt einem.

### Geprüft, nichts zu tun
- Die übrigen 2171 vergleichbaren Rezepte stimmen in den Materialien mit dem Stand nach den Dezember-Änderungen überein. Fahrpläne der Schiffe und Zeppeline: gleich.

### Bewusst nicht übernommen
- BiS-Listen (Wertung ohne eigene Grundlage); Kick-Reihenfolge, Raid-Abklingzeiten, Bitten um Seele der Macht/Anregen und Gruppen-Erfahrung (bräuchten neue Nachrichten an andere Spieler).

### Offen
- Nichts davon ist im Spiel gemessen; Belege sind die Tests gegen den nachgebauten Client.

## [1.1.38.1] – 2026-12-27

### Behoben
- Die Chatmeldung „Der Container des Spiels zeigte keine Symbole, obwohl das Spiel N Auren nennt“ beruhte auf einer einzigen Messung 0,6 s nach dem Setzen der Einheit und riet zu „Selbst lesen“, das im Kampf leer ist. Jetzt drei Messungen im Abstand von 5 s, das Ergebnis steht nur noch in `/wcui auren`. Warum die eine Messung leer war, ist nicht geklärt.

## [1.1.38.0] – 2026-12-27

Wunsch eines Paladins mit Bild: „Immer bei 3 Stapeln soll er sein Siegel wechseln … das müsste man auch links im Symbol sehen.“ Die Stapel gehören nicht zum Siegel, sondern zum „Echo“ des Talents Unsealed Wrath (1310735) – ein eigener Buff mit demselben Bild.

### Neu
- Stapelzahl des Echos am Symbol des laufenden Siegels, in den Buffzeiten und im Abklingzeitmanager (Reihe Buffs und eigene Reihen). Ab 3 Stapeln Rand und pulsierender Schein. Zahl und Vergleich kommen vom Auren-Container des Spiels (`SetApplicationCount`, `SetApplicationBar` mit `minApplications`), darum auch im Kampf (`BT.DrawEcho`, `countOnly`/`fullAt` in `ui/auras.lua`). Schalter „Stapel am Siegel zeigen“ (`echoStacks`, ab Werk an).

### Behoben
- Restzeit am Siegel zu hoch (im Bild 29 s statt 18 s): der Treffer „Siegel des Befehls“ (20424) heißt wie das Siegel und stellte über den Namen die Uhr neu. Solche Nummern (`procs`) werden jetzt übergangen; ebenso bei Blitzschlagschild und Waffe des Windzorns.

### Offen
- Im Spiel nicht gemessen: Anzeige im Kampf und Nummern der Echo-Auren (aus wowsims/forever, Namen im Client gegengeprüft).

## [1.1.37.0] – 2026-12-25

Fehlerbericht (1.1.32.2, Magier, Zul'Farrak, im Kampf): „Blockiert: SendChatMessage()“ beim Enter in der Chatzeile des Spiels. **Ursache nicht bewiesen**: Öffnet Addon-Code die Zeile, bleibt sie bis zum Neuladen verunreinigt, und im Kampf sperrt das Spiel dann das Senden. Welche Stelle es war, sagt der Bericht nicht; in Frage kommen Danke, Link-Rettung, Melden, Flugspiele, Pfeiltasten und das Übergeben an den Messenger (1.1.32.1).

### Behoben
- „Danke für Buffs“ öffnet die Chatzeile nicht mehr, wenn das Spiel das Flüstern sperrt (`TH.Offer`: Hinweis mit anklickbarem Namen). Es war die einzige Stelle, die das ohne Zutun des Spielers tat.

### Neu
- `K.ChatTouch`/`K.ChatTaintNote`/`K.ChatTaintReport` (`ui/kit.lua`): jede Stelle, die die Chatzeile anfasst, wird mit Zustand vorher/nachher (`issecurevariable`) mitgeschrieben; hängt am Fehlerbericht (`ER.Extra`) und steht in `/wcui prüfen` → „Chat: Senden im Kampf“. Nie Text, Empfänger oder Namen.
- Sperrt das Spiel eine Nachricht aus der Chatzeile, sagt WeintCodex es sofort.

### Offen
- Melden der Schadensanzeige, Flugspiele, Link-Rettung und Pfeiltasten fassen die Zeile auf Klick bzw. Taste weiter an.

## [1.1.36.0] – 2026-12-24

Meldung einer Spielerin: Menschen können „Verzweifeltes Gebet“ nicht annehmen. Sie hat recht – der Client führt Zauber 13908 nur für Zwerge (SkillLineAbility, Völkermaske 4).

### Behoben
- **Klassenquests mit falschem Volk oder Geber** (`data/classquests_fix.lua`, **erzeugt** von `.github/scripts/import_classquest_fix.lua`): Volk, Geber und Abgabe nach `data/questdb.lua` statt nach der älteren Sammlung. 66 Quests entfernt, die in Forever gesperrt oder durch eine neue Nummer ersetzt sind (Belohnungen übernommen).
- **Skyborne in der Völkermaske** (`import_questdb.py`): Die Maske wurde auf 32 Bit gekappt; Quests nur für Skyborne galten dadurch für alle Völker. `K.RaceBit` ordnet Volk 95/96 den Stellen 33/34 zu.
- **Quests späterer Phasen** (`np` in `data/questdb.lua`, 470) werden weder auf der Karte noch unter „Jetzt möglich“ angeboten.

### Neu
- 201 fehlende Klassenquests, darunter „Göttliche Anmut“ (Mensch), „Verwirrender Lichtblitz“ und „Notfallplan“ (Gnom).
- Gleichwertige Quests bei mehreren Gebern stehen in einer Zeile (`Q.GROUP`, `CQ.Merge`), mit dem nächsten Geber.
- Name und Lage der Geber aus der Questdatenbank (`CQ.Npc`).
- Fach „Noch nicht im Spiel“.

### Bewusst ausgelassen
- Klassenquests im Nummernbereich der Saison der Entdeckungen und ohne Geber: Ob Forever sie anbietet, ist nicht belegt.

## [1.1.35.0] – 2026-12-23

Updaterunde 23.12.: alle beiliegenden Addons verglichen (Naowh Forever 2.8.0, OneForAll 6.20.0, BigWigs_Forever 12.1.17, DBM r846, MapUtils 1.10.87, DungeonNav 2.9.7, Dungeon Journal 3.0.15, CraftersJournal 0.80.8, Questie/QuestieDB, AtlasLoot); übernommen werden nur Fakten.

### Behoben
- **Raidfortschritt blieb auf deutschen Clients leer** (`modules/encounter_tracking.lua`). Der Lockout wurde gesucht, indem der englische Raidname im Namen des Clients stecken musste – „Hyjal Summit“ steckt nicht in „Hyjalgipfel“. Jetzt an der Instanznummer, sonst am Namen in jeder bekannten Sprache (`RaidData.Find`).
- Gelegte Bosse wurden dem Platz in der Liste zugeordnet statt dem Boss; unsere Reihenfolge wich vom Client ab. Jetzt über den Namen (`RaidData.FindBoss`), Unbekanntes bleibt aus.
- Wipes und bester Versuch zählten nur mit `SetActiveContext`, das niemand mehr aufrief. Jetzt an der Encounter-Nummer. Geheimes Bossleben ergibt keinen besten Versuch.
- **Flugzeit nach früher Landung über den Knopf des Spiels** galt als Zeit der ganzen Strecke (`ui/flighttimer.lua`, `FT.NoteEarly`; denselben Fehler hat OneForAll 6.20.0 behoben, eigener Code).
- „Wappen von Lordaeron“ (Horde, 95204) nennt den richtigen Gegenstand (275521).
- Schwächungszauber der Gruppe: „Raid Debuffs“ in Naowh 2.8.0 fasst nach Wirkung zusammen; der Import trennt wieder nach Zauber, sonst trügen Felder den falschen Namen.
- `/wc abgleich` vergleicht Raids und Bosse in beiden Sprachen.

### Geändert
- **Raids und Bosse mit deutschem Namen** aus den Datentabellen des Live-Clients (Build 1.60.1.71619); englischer, gesammelter und früherer Name bleiben für Beute, Bot-Notizen, Suche und Erkennung (`en`, `alt`, `was`). Reihenfolge nach demselben Bestand. Ebenen der Raidkarten ebenso.

### Neu
- Bosszeiten: Del'lynar Sangholz, Sonya Darkhallow, Rat der Dornen (Hurrikan, Machtvolles Brüllen, Bärengestalt), Berserker bei Sonya, Stillwind und Umbrinoth; Ravus und Darlissa und Umbrinoth nachgezogen. Brunnen des Kummers: zwei Quellen nennen 240 und 300 s – keine Leiste.
- Bosszeiten können Abstände im Wechsel (`gaps`) und Folgezauber je Einsatz (`phase`).
- „Feld der Ehre“ Woche 7, 20 neue Quests, Raidbeute und Rezeptquellen; Fähigkeiten von Del'lynar, Umbrinoth und dem Wildniskönig.
- Rezepte, deren Preis in „Gunst“ niemand kennt, werden nicht mit 0 geführt, sondern ausgelassen.

## [1.1.34.0] – 2026-12-23

### Behoben
- **Angenommene Wochenquest leuchtete weiter als annehmbar** (Bild: „Die Quest habe ich angenommen, aber weiterhin leuchtet in Codex auf …“, `modules/endgame.lua`). 96087 „Gefragt: Seuchenaufzeichnungen“ fehlte in `data/weeklies.lua` und in der erzeugten Questdatenbank. Nachgetragen mit Gegenständen (272023–272025) und Bossen; `WS.MergeFacts` ergänzt damit Questdatenbank, Dungeonkarte und den gegenseitigen Ausschluss der Reihe, ohne erzeugte Dateien anzufassen.
- **„Mehrere Weeklys angezeigt, aber ich finde nur eine“**: Jede Möglichkeit der Reihe stand einzeln als „neue ID – wieder annehmbar“. Der Stand gilt jetzt für die ganze Reihe (`phase` in `EG.Weeklies`), auch in der Übersicht.
- „Her mit dem Geld!“ leuchtet ohne Undermine-Real nicht mehr (`phase = "wait"`); der Knopf führt zur Rubrik „Reals“.
- Meldet der Client mehrere Quests einer Reihe als erledigt, nennt die Seite keine davon beim Namen.
- „neue ID seit 04:59“ ist jetzt auf die Minute gerundet.

### Neu
- Unbekannte Quests einer Reihe lernt WeintCodex aus Questlog und Gespräch mit dem Geber (`WS.Learn`, `SavedData.weeklyExtra`).
- Die offene Seite zeichnet sich nach Annehmen, Abbrechen und Abgeben neu.
- „Feld der Ehre“ kennt auch Woche 5 und 6 (Ziele unbekannt).

## [1.1.33.0] – 2026-12-23

### Neu
- **Foto für die Companion** (Wunsch: „Auch das jeweilige Charaktermodell wäre cool inkl Transmog“, `modules/charphoto.lua`, `/wc foto`, Einstellungen „Sim mit der Companion“). Der Charakter steht kurz angehalten vor einer schwarzen und einer weißen Fläche, das Spiel macht je ein Bildschirmfoto; die Companion (ab 1.8.0) stellt ihn frei. Gespeichert werden nur Zeitpunkte und Lage (`SavedData.sim[Name-Realm].photo`), nichts geht ins Netz. Nur auf Knopfdruck, nie im Kampf; die Güte der Bildschirmfotos wird danach zurückgestellt. **Im Spiel nicht gemessen.** Vertrag: `../Companion-Forever/docs/sim-bridge.md`, Abschnitt *Foto*.

## [1.1.32.2] – 2026-12-23

### Behoben
- **„Sim starten“ gesperrt, Anfrage „unvollständig“** (Bild: „Ich kann mich nicht simmen? Auch ein Neu einlesen bringt keine Besserung“, Companion: „Die Talente hat der Client nicht genannt. Keine Ausrüstung in der Anfrage.“, `modules/simexport.lua`). Beim Abmelden schreibt `SE.Capture` die Anfrage neu; dort beantwortet der Client Ausrüstung, Munition, Köcher und Talente nicht mehr, Stufe und Klasse schon. Die leere Antwort überschrieb die gute Anfrage. Aus dem Bild abgeleitet, im Spiel nicht nachgemessen. Eine unvollständige Antwort ersetzt jetzt nie eine vollständige Anfrage (`SE.Complete`).
- Schweigt der Client nach dem Einloggen noch, fragt WeintCodex bis zu fünfmal alle 5 s nach; eine leer gespeicherte Anfrage heilt sich so von selbst. `/wc sim` sagt, wenn die Companion mit der Anfrage nicht rechnen kann.
- **„Feingefühl“ statt „Täuschung“ im Spieler-Tooltip** (Bild: „Spezialisierung ‚Feingefühl‘ gibt es nicht in WoW“, `ui/playertip.lua`). Der Name kam vom Client; WeintCodex zeigte ihn ungeprüft, und ohne Treffer in `data/specs.lua` fehlte auch die Rolle. Einen Namen, den es im Spiel nicht gibt, ersetzt jetzt der Baum an derselben Stelle (`Specs.Match`), für alle 27 Bäume geprüft. Reihenfolge abgeglichen mit `data/talenttrees.lua`. Ebenso Punktetafel, Arena, Minikarten-Symbol und die Überschriften im Talentfenster.
- Der Talentplaner nahm die Baumnamen vom Client, also immer die der eigenen Klasse (`ui/talentbuilds.lua`).

## [1.1.32.1] – 2026-12-23

### Behoben
- **Messenger meldete „Flüstern nicht zu sehen (Fenster nicht offen)“, obwohl nichts kaputt war** (Fehlerbericht, `ui/messenger.lua`). Das Fenster stand in `UISpecialFrames`; diese Liste schließt das Spiel nicht nur bei Esc, sondern auch bei Fenstern in der Mitte oder über den ganzen Schirm, beim Tod, bei Kontrollverlust und nach jedem Ladebildschirm. Dort steht jetzt ein leerer Stellvertreter (`WeintCodexMessengerEsc`); geht er ohne Esc zu, bleibt der Messenger offen.
- **Die erste Nachricht schrieb man unten im Chat** (Meldung: „wenn man als erstes jemanden anwhispern will“). Seit 1.1.11.4 ließ WeintCodex die offene Chatzeile in Ruhe, weil sie zu schließen sie verunreinigt. Jetzt schließt sie der `SecureStateDriver` des Spiels selbst (`MS.CloseGameEdit`), danach nimmt das Fenster den Fokus; Getipptes kommt mit, die Zeile steht wieder auf der Chatart davor. Nur außerhalb des Kampfes. `MS.CheckTaken` misst mit `issecurevariable` nach und schaltet den Weg ab, falls er doch verunreinigt. **Im Spiel nicht gemessen.**
- Selbst geschlossen ist kein Fehler mehr (`MS.CloseWindow`): was höchstens `MS.GLANCE` = 1,5 s alt ist, bleibt ungelesen; ohne Symbol steht es im Chat. Verbirgt etwas anderes das Fenster, öffnet WeintCodex es wieder (`MS.Heal`) und meldet nur, was sich nicht beheben lässt – mit dem Dateinamen des Verursachers.
- **Halb getippter Text konnte an den Falschen gehen**: er blieb im Feld, wenn das Gespräch wechselte. Jetzt je Gespräch (`c.draft`).
- **Battle.net-Namen und -Nummern aus früheren Sitzungen** (`|Kq…|k`, `bn:7`) gelten nicht mehr als dieselbe Person; erkannt wird nur über den Prüfwert. Ist der Freund nicht eindeutig, wird nicht gesendet.
- Jede neue Nachricht sprang ans Ende des Gesprächs und zerstörte beim Markieren die Auswahl; im Verlauf war das Feld zum Markieren leer.
- Nachrichten galten als gelesen, während Verlauf, Markieren oder eine ältere Stelle offen war. Ein im Verlauf geschlossenes Fenster ging beim nächsten Flüstern im Verlauf auf; ein offenes ohne Gespräch zeigte das neue nicht.
- „/w anna“ und „Anna“ waren zwei Gespräche. Die Obergrenze verwarf auch angeheftete und das offene Gespräch.

### Geändert
- × in der Liste nimmt das Gespräch aus der Liste (`MS.Dismiss`), im Verlauf löscht es.
- Zeile der Liste neu geordnet (Name und Zeit oben, Text und Zahl unten), Tooltip mit Beziehung und letzter Nachricht, Knopf „Neue Nachricht“. Fenster ab Werk 470 × 280, höchstens 80 Gespräche.
- Vorschau-Szene `messenger`.

## [1.1.32.0] – 2026-12-23

### Hinzugefügt
- **Spezialisierung im Spieler-Tooltip** (Wunsch: „neben der Skillung welchen Specc“, `ui/playertip.lua`): eigene Zeile mit Symbol und Name des Baums mit den meisten Punkten und der Rolle dieses Baums aus `data/specs.lua`; die Punkte stehen darunter. Gleichstand: beide Namen ohne Rolle; „Wilder Kampf“ trägt keine Rolle.
- Nennt der Client den Baum nicht, kommt der Name aus `data/specs.lua` über die Klasse. Bisher stand dann nur die Verteilung da.

## [1.1.31.2] – 2026-12-23

### Behoben
- **Der Vollscan galt nach dem ersten Stück als fertig** (Meldung: „Der Scan dauert manchmal echt schon ziemlich lang“, `ui/auctionprices.lua`). Der Server schickt rund 450.000 Auktionen über etwa 50 s, die erste `REPLICATE_ITEM_LIST_UPDATE` kommt mit etwa 40 % (gemessen von anderen Addons, 14./15.12.2026). Der Rest fehlte und stand als „nicht mehr im Angebot“ – auch bei der Gilde. Fertig ist jetzt, wenn die Zahl still steht (`AP.STILL`, `AP.STILL_SHORT`); was danach noch kommt, wird nachgelesen (`AP.restUntil`).
- Die Zeilen des vorigen Scans, die noch im Client liegen, galten nach 3 s ohne Meldung als neuer Scan. Jetzt zählt nur eine geänderte Zahl (`scan.startN`, `AP.baseN`).
- Eine verworfene Anfrage (`AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED`) wird wiederholt, und gefragt wird erst, wenn das Auktionshaus Anfragen nimmt.
- Ein abgebrochener Vollscan hebt keinen frischen, niedrigeren Preis mehr an (`AP.KeepLower`).

### Geändert
- Gelesen wird schon während des Ankommens, höchstens `AP.FRAME_MS` = 5 ms je Bild; Stichproben prüfen am Ende, dass die Liste nicht ersetzt wurde.
- Die Suche Seite um Seite startet nur noch ohne brauchbare Preise (jünger als ein Tag) oder auf den zweiten Klick (`AP.WantsSlow`). Schweigt der Server, wartet WeintCodex bis zu 5 Minuten im Hintergrund weiter.
- Die Suche liest nur die neue Seite aus dem Ereignis statt jedes Mal die ganze Liste.
- Knopf mit Sekunden und Prozent, `/wcui auktion` mit den Zeiten des Servers und der Dauer des letzten Scans.

## [1.1.31.1] – 2026-12-23

### Behoben
- **„Nur Quests des Gebiets“ zeigte falsche Quests** (Meldung eines Spielers, `ui/questtracker.lua`). `info.isOnMap` meint die Karte, auf die das Questsystem des Spiels zuletzt gestellt war (`QuestLogMixin:SyncQuestSystemWithCurrentMap` → `SetMapForQuestPOIs`) – bei offener Weltkarte die angesehene, nicht die eigene. Jetzt `C_QuestLog.GetQuestsOnMap` für die Karte, auf der man steht, samt Elternkarten bis zum Gebiet (`QT.PlayerMaps`).
- Dazu zählen Quests, bei denen es hier voranging (`QUEST_WATCH_UPDATE`), und solche, deren Abgabe oder Ziele laut Bestand der Questhilfe hier liegen (höchstens `QT.MAX_MAPS` = 3 Karten).
- **„Nur Quests des Dungeons“** hatte denselben Fehler: in Instanzen ohne Karte blieben Quests von draußen stehen. Jetzt Überschrift, Dungeonkarte des Spiels und die Quests des Kompendiums zur Instanz.
- Ein Gebietswechsel, der während des Wartens auf eine andere Meldung kam, ging verloren (`QT.Soon`); nach dem Wechsel ein zweiter Blick nach 6 s; ein noch leeres Questlog beim Einloggen nimmt nichts mehr heraus; Unterzonen rechnen nur neu, wenn sich Gebiet oder Karte ändert.
- `/wcui questliste` nennt je Quest, warum sie zum Gebiet zählt oder nicht.

## [1.1.31.0] – 2026-12-23

### Neu
- **Spieler im Tooltip** (Wunsch, `ui/playertip.lua`): Gegenstandsstufe (`C_PaperDollInfo.GetInspectItemLevel`), Talentbaum mit Punkteverteilung (`C_Traits` mit `INSPECT_TRAIT_CONFIG_ID`, dieselbe Quelle wie das Betrachten-Fenster des Spiels) und auf Stufe 60 die Zahl der Plätze ohne Verzauberung. Kein GearScore. Drei Schalter unter „Tooltip & Fenster“ (`tipIlvl`, `tipTalents`, `tipEnchants`), ab Werk an, auch ohne Hauptschalter.
- Gefragt wird nach 0,25 s Stillstand, nie im Kampf, nie bei offenem Betrachten-Fenster und erst 3 s nach der Frage eines anderen Addons oder Moduls; gemerkt für 5 Minuten bis zum Ausloggen. „zu weit weg“, „keine Antwort“ und „unbekannt“ stehen so da. Nennt das Spiel keinen Durchschnitt, zählt der der angelegten Teile mit „~“ (`GroupCheck.ItemLevelOf`), nur wenn jedes Teil eine Stufe nannte.

## [1.1.30.3] – 2026-12-23

### Geändert
- **Gruppenbuffs von allen** (Wunsch): HoT-Felder mit Arkaner Intelligenz, Machtwort: Seelenstärke, Göttlichem Willen, Schattenschutz oder Mal der Wildnis (samt Gruppenfassung) zeigen den Buff unabhängig davon, wer ihn gewirkt hat (`GF.FROM_ANYONE`, `GF.HotFilter`: `HELPFUL` statt `HELPFUL|PLAYER`). HoTs und Segen bleiben die eigenen. Der Tooltip des Rahmens nennt dieselben Buffs, nichts doppelt.
- Schattenschutz steht beim Priester jetzt in der Auswahl der HoT-Felder (`GF.CLASS_HOTS`); bisher war er dort nicht wählbar.

## [1.1.30.2] – 2026-12-23

### Behoben
- **Arkane Brillanz im Gruppenrahmen** (Meldung eines Magiers): `GF.RankSet` kannte nur die Rangkette von Arkaner Intelligenz; die Gruppenfassung hat eigene Nummern und stand darum nicht im HoT-Feld, sondern höchstens unten in der Buffreihe. Neu `GF.GROUP_VERSIONS` für Magier, Priester, Druide und Paladin – Feld und Ausschluss der Buffreihe lesen dieselbe Menge. Nummern und Namen geprüft an den Zauberdaten des Clients (1.60.1.71619).
- **Buffzeiten:** Arkane Intelligenz, Machtwort: Seelenstärke und Mal der Wildnis dauern auf Forever 60 Minuten (`SpellDuration`), hinterlegt waren 30 aus Classic. Alle übrigen Gruppen mit Zauberdauer stimmen; Waffenverzauberungen nennen in den Daten keine. Arkane Brillanz und Gabe der Wildnis zählen über den Namen mit.

## [1.1.30.1] – 2026-12-22

### Behoben
- **Restzeit an Buffs der Gruppenrahmen** (Meldung: ein Magier sieht nicht, wie lange Arkane Intelligenz noch läuft). Seit 1.1.14.0 war die Zahl ab Werk aus und der Tooltip am Symbol (1.1.12.0) der einzige Weg – und der konnte im Container des Spiels nie gehen. Geprüft am Quelltext der Oberfläche von Forever (`Blizzard_CustomAuraButton.lua`, `Blizzard_AuraContainerUtil.lua`): Bild und Sichtbarkeit eines Knopfs setzt das Spiel über `secretwrap`, die Aura liegt in einer gesperrten Tabelle. Außerdem baut das Spiel den Tooltip eines Rahmens fünfmal je Sekunde neu auf und hätte ihn überschrieben. `GF.TipTick`, `A.ShowIconTip`, `A.IdentifyIcon` und `Obj:HoveredIcon` sind ausgebaut.
  - **Zahl auf dem Symbol** (`auraTime`, ab Werk an, löst `hotTimer` ab): Buffreihe und HoT-Felder, vom Spiel gezeichnet über `SetDurationText` in unsere Schrift (8 px auf 14-px-Symbolen, mittig am unteren Rand), darum auch im Kampf. Kurz „58m“ (`A.ShortTimeFormatter`, `StripIgnoreLocale`); kennt der Client das nicht, die Vorgabe des Spiels, sonst die Zahl seiner Uhr – immer genau eine.
  - **Tooltip des Spielers** (`GF.TipBuffs`, `auraTips`): bis zu sechs Buffs mit Name und Restzeit, höchstens einmal je Sekunde gelesen. Im Kampf geheim: keine Zeile, nichts geraten.
- Beispielgruppe im Testmodus zeigt einen Buff mit Restzeit. „Nur bannbare Debuffs“ steht jetzt unter „Erweitert“.
- Im Spiel nicht gesehen; `/wcui prüfen` → „Tooltips, Questlinks, Töne“ zählt angemeldete Symbole und Tooltips.

## [1.1.30.0] – 2026-12-22

### Neu
- **Dungeonkarte öffnet auf der Ebene des Spielers** (`ui/dungeonfloor.lua`, Meldung aus Stratholme: „Aber ich bin gerade im Dienstboteneingang“). Hinweise: Unterzone jetzt, letzte erkannte Unterzone dieses Besuchs, Ebene des zuletzt gefallenen Bosses; ohne Hinweis bleibt alles wie vorher. Namen je Ebene: `data/dungeonfloors.lua`, erzeugt von `.github/scripts/import_dungeonfloors.py` aus `WMOAreaTable` des Clients (elf Instanzen; für Burg Shadowfang, Düsterbruch, Ahn'Qiraj und die neuen Dungeons kennt die Tabelle keine Namen je Ebene). Eine Wahl von Hand gilt, bis die Karte zugeht oder du die Ebene wechselst.
- **Bossliste nach Ebene geordnet** (`DM.ShownList`, `DM.SideOf`): ein Boss ohne Punkt gehört zur Ebene, auf der die meisten seines Flügels liegen.

### Geändert
- **Bosszeiten aus Kampfaufzeichnungen neu ausgewertet** (`import_wcl_timers.py --offline`, gleiche Berichte, bis zu 100 statt 30 Kämpfe je Boss): Zauber mit stark streuenden Zeiten stehen in Dungeons als weites Fenster (`loose`) statt gar nicht; Begleitzauber werden je Kampf erkannt statt über alle Kämpfe vermischt; je Zauber steht, welches geheime Ereignis seine Uhr stellen darf (`sync = "cast"`/`"instant"`/`false`). Raidwerte unverändert. Bosse mit wiederkehrender Zeit: 211 von 288 (vorher 143), nur erster Einsatz 42, ohne Uhr 35, davon 12 nie gemessen. Sechs Zauber fielen durch die größere Stichprobe weg.

### Behoben
- **Bosskampf blieb stehen, wenn keine Leiste lief** (Meldung: Baronin Anastari): `BM.Refresh` hielt den Takt an, sobald die Liste leer war. Das letzte Zeichen des vorigen Bosses blieb auf der Zeitleiste, Lebensschwellen und wartende Vorhersagen kamen nicht mehr.
- **Kette riss ab**, wenn eine eigene Messung noch keinen Abstand hatte oder der gemerkte Ablauf kürzer war als der Kampf; jetzt übernimmt der Bestand (`BT.Resume`).
- **Kampf ohne gemeldetes Ende** versperrte dem nächsten Boss den Platz: ein anderer Boss löst ihn ab (nach Tod des Bosses oder Verlassen des Kampfes), ein toter Boss beendet ihn nach 5 s, `BM.EncounterStale` versucht es mehrmals.
- Das Ende einer geheimen Zauberleiste zählte als eigener Sofortzauber.
- Dunkle Schrift auf hellen Reitern der Dungeonkarte ohne Kontur; Titel neben der Ebenenwahl der Weltkarte.

## [1.1.29.1] – 2026-12-22

### Behoben
- **„Blockiert: SetPassThroughButtons“ / „SetPropagateMouseClicks“ aus der Weltkarte** (zwei Fehlerberichte aus Stratholme). Geprüft am Quelltext der Oberfläche von Forever (`Gethe/wow-ui-source`, Zweig `forever`):
  - `DM.ShowInstance` öffnete die Weltkarte mit `ToggleWorldMap` aus dem Addon (Dungeonseite, Schlachtzugseite, seit 1.1.29.0 auch die kleine Karte). Damit baut die Karte alle Nadeln in unserem Aufruf; jede trägt die Verunreinigung in `owningMap` und gibt sie beim Neuaufbau weiter – bis zum Neuladen, auch wenn `mapID` längst wieder sauber ist. Jetzt liegt der Makroknopf darüber (`DM.AttachOpen` → `WeintCodex.AttachMapToggle`, neu mit `before`).
  - `SUPER_TRACKING_CHANGED` ist im Client ein `UniqueEvent` und kommt erst nach unserem Aufruf; `K.QuietMap` kann es nicht abfangen. Die eigene Lage gab die Verfolgung bei `PLAYER_REGEN_DISABLED` zurück, die Karte baute ihre Questnadeln darum schon unter der Kampfsperre neu (auch geschlossen). War die Karte in dieser Sitzung verunreinigt, wartet das jetzt bis nach dem Kampf (`DP.LateRestore`); eine Wahl des Spielers dazwischen bleibt.
- Taint-Bericht: misst auch die Nadeln (`K.MapPinTaint`), merkt sich eigenes Öffnen sofort (`K.MapOpenedByUs`) und schiebt es nicht mehr dem nächsten Wegpunkt zu.

### Bekannt
- „Auf der Karte zeigen“ (Lehrer, Quests, Wildtiere) öffnet weiter mit `C_Map.OpenWorldMap`: nur so lässt sich eine andere Zone einstellen. `WORLD_MAP_OPEN` ist laut Quelltext ein `SynchronousEvent`, verunreinigt die Karte also vermutlich ebenso. Im Spiel nicht gemessen; der Bericht nennt es ab jetzt.

## [1.1.29.0] – 2026-12-22

### Neu
- **Dungeonkarte mit Bossliste und Bosskarte** (`ui/dungeonmappanel.lua`, Wunsch: „die Dungeonkarte aufgehübschter, informativer und übersichtlicher“): Liste rechts, Bosskarte unten, Ebenen im Kopf, einklappbar (`comfort.dungeonPanel`). Die gezeichnete Karte steht zuerst, der Lageplan nur, wenn er zuletzt gewählt war (`comfort.dungeonPlan`). Bosspunkte weichen einander aus (`DM.Spread`), der wahre Ort bleibt markiert.
- **Eingänge, Treppen, weitere mögliche Orte** (`data/dungeonways.lua`, erzeugt von `.github/scripts/import_dungeonways.py`, `community`).
- **Besiegt in diesem Lauf** (`ui/dungeonrun.lua`, `SavedData.dungeonRun` je Charakter): Dungeon verfällt nach 30 Minuten draußen, Schlachtzug bis zum Zurücksetzen oder einer anderen Instanz.
- **„Dein Stand“** (`DungeonPages.Standing`, `RaidPages.Standing`) statt der überall gleichen Rollenliste; Unbekanntes fehlt, statt als Null dazustehen.
- **Kleine Karte im Codex** (`DM.Preview`) im Reiter „Karte“ und auf der Schlachtzugseite.
- **Wer in der Gruppe die Quest auch hat** (`EV.GroupText`, `C_QuestLog.IsUnitOnQuest`) – nichts wird gesendet.
- **Vorschauwerkzeug** `.github/preview/`: zeichnet Seiten des Addons ohne Spiel als Bild.

### Geändert
- Bosskarten: hellere Bilder, Haken und Questzeichen, Eckdaten (`DungeonPages.BossLine`) ab 80 px Höhe.

- **Endgame neu gegliedert** (Wunsch: „strukturiere auch den Bereich Endgame übersichtlicher“, `modules/endgameview.lua`; Daten weiter in `modules/endgame.lua`): Spalte in Gruppen mit sprechendem Stand („2 von 8 Teilen“ statt „10“), Fahrplan mit Karte für den nächsten Lauf und knappen Meilensteinen, Tier 0 nach Dungeon, Tier 0.5 als „Als Nächstes / Danach / Erledigt“, Ruf nach erreichbaren Belohnungen; Erledigtes eingeklappt. Mehrere Dungeons mit fertigen Quests sind eine Zeile. Dungeons heißen dort deutsch. Im kleinen Fenster wird der Detailbereich schmaler, statt der Liste 200 px zu lassen.

### Behoben
- **Endgame**: ohne Auswahl stand im Detailbereich nur eine leere Überschrift („Meilensteine“); der Einleitungstext lief in die erste Zeile; „Einstimmungen fertig“ zählte im Fahrplan anders als in der Rubrik.
- **Bosstipp beim Anvisieren** (Meldung: „der Tipp geht nicht bei jedem Boss auf, sondern meist erst im Kampf, und auch das nicht immer“, `ui/bosstarget.lua`). In Instanzen verbirgt das Spiel Name und GUID des Ziels; darum:
  - Die Suche über die eigene Lage gab nach 12 s auf – jetzt läuft sie, solange der Gegner im Ziel ist (höchstens 180 s), und nach dem Kampf mit dem Gefolge erneut.
  - In den acht neuen Dungeons mit Bosspunkten fand sie nie etwas: keine Kartengrenzen, und Entfernungen nennt das Spiel dort seit 1.60.1.71309 nicht mehr. Mitte und Rahmen kommen jetzt aus der Weltlage der Bosse (`DP.Extent`) – damit geht dort auch die eigene Lage auf dem Lageplan.
  - Stufe, Rang, Art, Geschlecht und Klasse gegen alle Gegner der alten Instanzen (`data/boss_sigs.lua`, erzeugt von `.github/scripts/import_boss_sigs.py`, `classic`): passt genau ein lebender Boss und sonst niemand, kommt das Fenster sofort. Bestand durchgerechnet: 87 von 265 Bossen sofort, 139 beim Näherkommen, 39 erst im Kampf; kein falscher Boss, kein Gefolge als Boss. Mehrere Treffer: weiter nie geraten.
  - Beim Kampfbeginn hing das Fenster am Komfort-Modul der Bosskämpfe – jetzt hört es `ENCOUNTER_START` selbst und fragt ohne bekannte Nummer die Bossrahmen.
  - Bosse ohne Tipp und Fähigkeiten zeigten stumm nichts – jetzt steht das im Fenster.
  - `/wcui bosse` nennt die gelesenen Merkmale, den Stand der Suche und wie oft die Vorhersage beim Kampfbeginn stimmte.
- **Hinweis „Neuer Sim empfohlen“** (Meldung: „2 Teile gewechselt über einen längeren Zeitraum, allerdings kam nichts“, `modules/simresults.lua`, `modules/simprompt.lua`). Er kam erst ab drei Teilen und wurde nur beim Einloggen oder im Moment des Anlegens geprüft. Jetzt:
  - ein neues Teil zählt, sobald es insgesamt 30 Minuten getragen wurde (`SR.WORN_SECS`, ohne AFK, `SavedData.sim[…].worn`); drei neue Teile weiter sofort;
  - höchstens einmal am Tag (`SR.MayTell`, `told`) statt nach jedem Neuladen wieder; früher nur mit einem neuen Grund oder drei weiteren Teilen;
  - das Fenster nennt die Plätze; dazu eine Karte auf der Startseite, solange der Sim fällig ist;
  - vertauschte Ringe/Schmuckstücke und eine Angel sind kein Wechsel;
  - `SavedData.sim[…].due` sagt der Companion (ab 1.7.0), dass und warum ein Sim fällig ist – Vertrag in `../Companion-Forever/docs/sim-bridge.md`.
- Kennzahlen im Seitenkopf überdeckten sich bei langen Werten („8 + 1 optional“), ebenso „Jetzt lernbar“ und „Dein Gold“ beim Lehrer; der Text im Suchfeld brach um; eine Messzeile in „Beute“ ist entfernt; der Text der Companion-Seite zum Sim stimmte nicht mehr.
- Quests teilen: keine Antwort des Clients galt als „hat die Quest nicht“.

## [1.1.28.0] – 2026-12-22

### Neu
- **Questziele an den Bossen der Dungeonkarte** (Wunsch: „wie im DungeonJournal, wenn nicht besser“): `data/dungeonbossquests.lua` (erzeugt von `.github/scripts/import_dungeonbossquests.py`, `community`) verknüpft 395 Quests mit 147 Bossen in 29 Dungeons – aus Ziel-NPCs und verlangten Gegenständen der Questdatenbank (mit den NPCs, die sie fallen lassen) und der Zuordnung aus Naowh Forever. Blauer Ring + Marke: eine Quest im Log braucht den Boss noch (Ziel des Clients noch nicht erfüllt); graue Marke: Quest dieses Dungeons, annehmbar. Fraktion und Klasse werden beachtet. Tooltip mit Quest, Art (Ziel/Beute mit Namen) und Zielen des Clients.
- **„Deine Quests hier“** oben links auf der Dungeonkarte: alle Quests im Log, die zu dieser Instanz gehören, mit Stand und Ort; Klick wechselt auf die Ebene und lässt die Stelle aufleuchten. Ohne bekannte Lage (Trash-Gegner): „Ort im Dungeon nicht bekannt“, nie ein geratener Punkt.
- **Questgegenstände: wo und wovon** (Wunsch: „die Karte aufmachen und sehen, wo ich spezielle Questitems einsammeln kann“): Geprüft – keine unserer Sammlungen kennt Questobjekte oder Trash-Gegner *in* den Dungeons (QuestieDB führt sie mit `-1,-1`). Darum fragt die Karte das Spiel: `data/dungeonmapids.lua` (erzeugt von `.github/scripts/import_dungeonmapids.py` aus UiMapXMapArt/UiMapArtTile, `classic`) nennt die Kartennummer jeder Ebene (62 von 63), `C_QuestLog.GetQuestsOnMap` die Questgebiete darauf – blauer Ring „Questgebiet“, Ort vom Spiel. Ob der Forever-Client in klassischen Dungeons antwortet, ist **ungemessen**; `/wcui dungeonkarte` zählt es. Dazu in Worten aus der Questdatenbank, wovon ein Gegenstand kommt (Objekt, Gegner) und was man benutzen muss; ohne Ort „… · Ort unbekannt“.
- **Questverfolgung im Dungeon aus** (Schalter `dungeonUntrack`, ab Werk an): beim Betreten eines Dungeons/Schlachtzugs `ClearAllSuperTracked` über `DP.Quiet`, nie im Kampf; stellt das Spiel die alte Verfolgung in den ersten Sekunden wieder her, geht sie wieder aus. Wählt der Spieler drinnen eine Quest, bleibt sie, und ein Hinweis (Mitte + Chat, einmal je Quest) sagt, dass die eigene Lage ggf. fehlerhaft ist. Nach dem Verlassen kommt nichts zurück (kein `SetSuperTrackedQuestID`).
- **Procs deiner Klasse am Charakter** (Wunsch: „Anzeige für den Schattenblitz-Proc am Charakter … allgemein Procs für alle Klassen“, `ui/procalert.lua`, Schalter `classProcs` ab Werk an, Größe `classProcSize` 44 px, Rahmen `procs_class` über der Bildschirmmitte): ein Auren-Container des Spiels am Spieler mit `includeSpellIDs` – Lua liest keine Aura, darum auch im Kampf (derselbe Weg wie die HoT-Felder). Je Klasse nur Procs, die die *nächste* Fähigkeit verändern oder freischalten (`PA.CLASS_PROCS`, 1–4 je Klasse), Aura-Nummern von Forever aus wowsims/forever (MIT; `spell_data_auto_gen.go`, Wirkung aus `tooltips.json`) – Hexenmeister: Schattentrance 17941 (Talent Nightfall), Decimation 440873; Magier: Clearcasting 12536, Missile Barrage 400589, Heating Up 400625, Fingers of Frost 400669; Druide: Clearcasting 16870, Eclipse 408255; Schamane: Clearcasting 16246, Maelstrom Weapon 408505; Krieger: Overpower 1282733, Victorious 402975; Schurke: Remorseless 14143, Ghostly Strike 1329326; Jäger: Expose Prey 1310726, Rapid Killing 415407; Paladin: Infusion of Light 437063, Echo of Fury 1311701; Priester: Holy Purpose 1284536. Keine Dauer-Buffs, keine Manaregeneration. Symbole mit pulsierendem Schein im Akzent (`opts.glow` in `ui/auras.lua`), Restzeit und Stapel vom Spiel. `/wcui auren` nennt Klasse, Nummern und Weg. **Ungemessen:** ob die Nummern im Forever-Client genau so anliegen (wowsims liest sie aus den Spieldaten von Forever, im Spiel geprüft ist keine).

### Geändert
- „Weltkarte verschiebbar“ steht jetzt unter „Erweitert“ der Seite Karte (Platz für den neuen Schalter, höchstens 15 sichtbare Einstellungen).

## [1.1.27.1] – 2026-12-21

### Behoben
- **Chat-Knöpfe, Fehlermeldung ohne Fehler** (Meldung einer Spielerin: „Knöpfe oben rechts im Chat verdeckt von (Rahmen) (FULLSCREEN_DIALOG) – nicht angehoben“, nach einem einzigen Klick): Über Schicht HIGH liegen Menüs und Dialoge – hier sehr wahrscheinlich das Menü des Spiels, das ein Chat-Knopf selbst geöffnet hatte (namenlos, ohne Eltern, FULLSCREEN_DIALOG/521). Ein sichtbares Menü oder ein Dialog über der Knopfleiste wird nicht mehr gemeldet; gemeldet wird dort nur noch ein leerer Rahmen (unsichtbar, durchsichtig oder ohne Inhalt – ein Klickfänger), der auch den nächsten Klick binnen 10 Sekunden fängt. „Derselbe Rahmen“ heißt jetzt derselbe Rahmen, nicht derselbe Name (namenlose hießen alle „(Rahmen)“). Das Protokoll nennt zusätzlich Art, Größe, Sichtbarkeit, Durchsichtigkeit und Eltern des verdeckenden Rahmens.

## [1.1.27.0] – 2026-12-21

Update_21_12: neue Fassungen der Datenquellen (Naowh Forever 2.6.1, AtlasLootClassic 1.7.4, Crafter's Journal 0.80.6, OneForAll 6.19.1, MapUtils 1.10.77, WhatsTraining 12.1.1) mit allen Importern neu eingelesen.

### Neu
- **Undermine Reals** (Endgame, Reiter „Reals (täglich)“, `modules/reals.lua`): je Dungeon, welche Bosse heute noch einen Real werfen – je Charakter aus `ENCOUNTER_END` bis zum täglichen Neustart, ohne Neustart-Zeit „Stand unbekannt“. Bossliste aus Naowh Forever (`data/reals.lua`, erzeugt von `.github/scripts/import_reals.py`, `community`); was WeintCodex selbst sieht (Währung steigt bis 5 Minuten nach einem Sieg), geht vor und ergänzt die Liste. Händler Pix Xizzix (Beutebucht): Preise aus Naowh und OneForAll, wo sie übereinstimmen; beim Händler Gelesenes geht vor. Zahl der Reals aus Währung + Gegenstand, unbekannt ≠ 0.

### Geändert
- **Raidbeute:** AtlasLoot 1.7.4 ordnet die Beute von Barrow Deeps und Hyjal selbst je Boss zu; OneForAll muss nichts mehr nachtragen. 278943 steht jetzt bei Del'lynar Songwood (vorher Sonya), Umbrinoth hat seine ganze Liste, Onyxia drei Classic-Teile mehr.
- Neu erzeugt: Dropchancen und Bossnummern (Naowh, Build 1.60.2.71567; ein Teil mehr bei General Drakkisath), Rezeptherkunft, Rufbelohnungen, Truhen, Questdatenbank-Abgleich, Skyborne-Orte.

### Entfernt
- Acht neue Forever-Rezepte (u. a. Prowler Steak, Grand Lobster Banquet, Crusader's Knapsack): Crafter's Journal 0.80.6 führt sie nicht mehr; Naowh nennt sie mit Herkunft „unbekannt“ und ohne Namen – ohne Namen kein Eintrag.

### Nicht übernommen
- „Biome“ aus Naowh Forever 2.6.0 (neue Funktion ohne Bestand in Codex), DungeonNav 2.9.6 und ForeverDungeonJournal 3.0.14 (keine Lizenz), ProfessionMaster 7.3.12 (nur Code).

## [1.1.26.0] – 2026-12-19

Rückmeldung eines Spielers zu den Profilen der Oberfläche: „Wenn ich den Kopie-Button klicke, legt er Profile an, die ich nicht auswählen kann, und individuelle Namen scheinen auch nicht möglich.“

### Behoben
- **Profil anlegen und wählen ohne Realm vom Client:** Hatte das Konto Charaktere auf mehreren Realms und nannte der Client keinen Realm, gab es keinen Schlüssel für den Charakter – „Als Kopie anlegen“ legte „Profil“, „Profil 2“ … an, die Auswahl tat still nichts. Jetzt gilt in diesem Fall der Name allein als Schlüssel (`K.RawCharKey`, `WeintCodex.Names.RealmUnknown`); kommt der Realm zurück, zieht die Profilwahl auf „Name-Realm“ um. Ohne jeden Namen wird nichts angelegt und eine Meldung erscheint im Chat.

### Geändert
- **Namen beim Anlegen:** „Als Kopie anlegen …“ und „Neues Profil frisch …“ öffnen einen Dialog mit Eingabefeld, vorbelegt mit dem Namen des Charakters. Ein leerer, vergebener oder zu langer Name lässt den Dialog offen und nennt den Grund.
- **Umbenennen:** Statt des Eingabefelds „Name des Profils“ (nur für das gewählte Profil, bei „Standard“ gesperrt, änderte bei jedem Buchstaben) eine Auswahl „Profil umbenennen“ für jedes Profil außer „Standard“, mit demselben Dialog.

## [1.1.25.0] – 2026-12-18

Update_18_12: neue Fassungen der Datenquellen (Naowh Forever 2.4.0, BigWigs_Forever 12.1.16, DBM-Raids-Forever r845, AtlasLootClassic 1.7.3, MapUtils 1.10.63, OneForAll 6.18.0, WhatsTraining 12.1.0, Questie 12.21.0) mit allen Importern neu eingelesen.

### Geändert
- **Raidbeute:** AtlasLoot 1.7.3 führt Barrow Deeps jetzt je Boss; was dort noch unter „Boss noch unbekannt“ steht, legt `import_loot.py` zu dem Boss, den OneForAll (`Data/Dungeons/<Raid>.lua`, GPL-3.0, nur Daten) für genau diesen Gegenstand nennt – nur die Unbekannten, nie gegen eine Zuordnung von AtlasLoot (16 Gegenstände; je einer in Barrow Deeps und Hyjal bleibt unbekannt). „Umbrinoth (Bonus Boss)“ heißt im Spiel „Umbrinoth (optional)“.
- **Bosszeiten** (`data/boss_timers_live.lua`, nur Zahlen): BigWigs_Forever 12.1.16 – Tangleclaw Summon Totem ab 13,0/42,4 s, Ravus Primal Attraction als Abklingzeit (24,8–25,4, dann 39,5–40,15 s), Umbrinoth Rain of Chaos 30,1/30,7 s; DBM r845 – Ancient of Decay Abstand bis 53,5 s, neu Bandalar (Force of Nature als Kanalisieren, Uhr stellt sich nach) und Old Gloomlurker (Mournful Blow 35,2, dann 35,1–36,3 s). Priestess of the Eclipse (Phasen) und Sylvestris (nach Wirkende) nicht übernommen.
- **Fähigkeiten:** Sonya 1292832 (Assimilate), Umbrinoth 1295983 (Cave In) aus Naowh Forever 2.4.0, beide auch in BigWigs_Forever.
- **Raidkarte:** Umbrinoth auf den Ebenen 3 und 4 (MapUtils 1.10.63).
- Neu erzeugt: Dropchancen und Bossnummern (Naowh, Build 1.60.2.71347), Questdatenbank (neue Sperrlisten von Questie: einige Quests, die es auf Forever nicht gibt, fallen weg), Rezeptherkunft (WhatsTraining 12.1.0), Berufe/Rufbelohnungen/Dungeonquests aus OneForAll 6.18.0.

### Nicht übernommen
- DBM r845 nennt Ravus and Darlissa „Torment of the Sayaad“ (gleiche Encounter-Nummer, dort selbst „CHECK“); Naowh, BigWigs und Dungeon Journal bleiben beim alten Namen – der Name bleibt.
- Deutsche Bossnamen der Raids aus der neuen deutschen Übersetzung von DBM: nur eine Quelle, teils mit „CHECK“ markiert oder halb übersetzt („Ältester Tangleclaw“).
- DungeonNav 2.9.5, ForeverDungeonJournal 3.0.12 (ohne Lizenz), ProfessionMaster 7.3.11 (nur Code), NaowhForever_Bags (Funktion, keine Daten).

## [1.1.24.0] – 2026-12-18

Wunsch: „Ein Fenster bei Codex, wenn man lange nicht mehr gesimmt hat oder Items gewechselt hat. Codex bereitet alles für einen Sim vor, mit einem Knopfdruck, damit man in der Companion weitermachen kann.“ Umgesetzt ohne „lange nicht gesimmt“ als Grund: ein alter Sim mit gleicher Ausrüstung und gleichen Talenten ist nicht falsch.

### Neu
- **Hinweisfenster „Neuer Sim empfohlen“** (`modules/simprompt.lua`, `WeintCodex.SimPrompt`): Gründe nur, was das Ergebnis ändert – noch kein Sim, ab `SR.STALE_SLOTS` (3) gewechselten Teilen, geänderte Talente, beim Jäger Tier/Munition/Köcher anders als im Sim (oder unbekannt, womit er rechnete), neuere wowsims-Fassung in der Companion-Datei. Nur mit eingeschalteter Sim-Anfrage, ab Stufe 60 und rechnender Companion. Höchstens einmal je Sitzung, nie im Kampf, im Bosskampf oder tot (danach erneut versucht). Ersetzt die Chatzeile von `SR.Remind`; „Nicht mehr anzeigen“ schaltet es je Charakter ab (`SavedData.sim[…].prompt = false`), dann bleibt die Chatzeile.
- **„Bereitlegen & neu laden“**: legt die Anfrage an, merkt `asked` (Zeitpunkt des Knopfdrucks, bleibt bis zum nächsten Druck) und lädt über den sicheren Makroknopf neu (`WeintCodex.AttachReload`) – erst dann steht sie in der Datei. Die Companion (ab 1.6.0) bemerkt die Anfrage von selbst. `/wc sim bereit` öffnet das Fenster von Hand, `/wc sim hinweis an|aus` schaltet es; Schalter auch unter Einstellungen → Sim mit der Companion.
- **Jäger: Fingerabdruck von Tier, Munition, Köcher je Sim gemerkt** (`SavedData.sim[…].hprints`), damit ein Tierwechsel als Grund erkannt wird.
- Talentänderungen (`TRAIT_CONFIG_UPDATED`, `CHARACTER_POINTS_CHANGED`) lösen die Prüfung aus, nicht erst der nächste Teilewechsel.
- **Sim-Profile, gewählt nach Talenten** (Wunsch: „Sims benennen, für DualSpec mehrere Speccs und Sims“). Die Anfrage trägt `tfp` (Abdruck nur der Talente, `SE.Fingerprint({}, talents)`). Der Rückweg kann je Charakter `profiles` enthalten (Companion ab 1.6.0); `SR.Result` nimmt das Profil, dessen Talentabdruck (`tfp`, sonst der zur Anfrage gemerkte `prints`) zu den gelernten Talenten passt – genau eines: dieses; mehrere: der Standard (`results[key]`), falls darunter, sonst das neueste; keines oder Talente unbekannt: der Standard. Bewusst **nicht** von Hand in der Companion umzuschalten: das wäre der Schritt, den man vor dem Bosskampf vergisst; die Companion legt nur fest, welches Profil Standard ist. Tooltip-Kopf „Sim „Name“: …“ und Status nennen das Profil, sobald es mehrere gibt; passt keines, sagt das Hinweisfenster „Für deine jetzige Skillung gibt es noch kein Sim-Profil“. Ob Forever eine zweite Talentgruppe (Dual Spec) hat, ist offen – die Wahl nach Talenten funktioniert so oder so, auch nach dem Umskillen beim Lehrer.

## [1.1.23.0] – 2026-12-17

Spieler (Jäger mit Tier, ohne „Einsamer Wolf“): „Mich irritiert die Auswahl in der Companion, wenn man sich meine Skillung anschaut.“ Nachgemessen: die Vorlage rechnete ohne Tier, der Sim war deutlich zu niedrig.

### Neu
- **Sim-Anfrage des Jägers nennt Tier, Munition und Köcher** (`modules/simexport.lua`, `SE.Hunter`): `hunter = { pet = { f, n, away }, ammo, quiver, ammoN, quiverN }`. Die Familie (`UnitCreatureFamily("pet")`) wird über die Familientabelle des Forever-Clients in `data/beasts.lua` auf den englischen Schlüssel gelegt; eine unbekannte Familie kommt nur mit Namen, nie geraten. Ist kein Tier draußen, das zuletzt gesehene mit `away = true` (je Charakter in `SavedData.sim[…].pet`); nie eines gesehen = fehlt. Munition aus dem Munitionsplatz (Platz 0), Köcher = angelegte Tasche der Gegenstandsklasse 11; `false` = leer, fehlend = der Client antwortet nicht. Namen nur zum Anzeigen. Neu geschrieben auch bei `UNIT_PET`.
- **Fingerabdruck des Jägers** enthält Tierfamilie, Munition und Köcher – ein anderes Tier ändert das Ergebnis. Ältere Ergebnisse eines Jägers gelten nach dem Update deshalb einmal als veraltet; für andere Klassen bleibt der Abdruck gleich. Vertrag: `../Companion-Forever/docs/sim-bridge.md` (ab Companion 1.5.0).

## [1.1.22.0] – 2026-12-17

Wunsch (Companion, Sim): „Die Sims, die vollzogen wurden kann man anklicken und sieht dann, welches Equip angelegt war. Auch Talente sollen einsehbar sein. Ggf wäre es super, wenn man sich auch hier durchklicken kann und vielleicht andere Talente auswählen und einfach mal durchsimmen kann.“

### Neu
- **Sim-Anfrage nennt, was das Spiel über jedes angelegte Teil sagt** (`modules/simexport.lua`, `SE.ItemInfo`): `items[Platz] = { n = Name aus dem Link, q = Qualität, l = Gegenstandsstufe, e = Verzauberung }` – nur was der Client beantwortet, fehlende Felder bleiben weg (unbekannt ≠ 0). Die Verzauberung liest `WeintCodex.UIEnchants.EnchantText` wie im Charakterfenster. Nicht Teil des Fingerabdrucks: ein neuer Name macht keinen neuen Sim nötig. Vertrag: `../Companion-Forever/docs/sim-bridge.md` (ab Companion 1.5.0).
- **Sim-Anfrage nennt alle Talente der Klasse mit Namen und Beschreibung** (`modules/simexport.lua`, `SE.TalentInfo`): `talentInfo[definitionID] = { n = Name, d = Beschreibung für Rang 1 }` – auch ungelernte Talente, damit die Companion die ganzen Bäume auf Deutsch zeigen kann. Name aus `C_Traits.GetDefinitionInfo` (`overrideName`, sonst Zaubername), Beschreibung aus `C_Traits.GetTraitDescription`, sonst `C_Spell.GetSpellDescription`; nur was der Client beantwortet, einmal je Sitzung gelesen. Nicht im Fingerabdruck.

## [1.1.21.0] – 2026-12-17

Wunsch: „Schau auch noch mal im hochgeladenen Zip, wo die einzelnen Berufslehrer zu finden sind. Das muss ENDLICH in Codex enthalten sein.“

### Neu
- **Berufslehrer auf der Weltkarte** (`comfort.mapProfTrainers`, ab Werk **an**, unabhängig von „Städte“; `ui/mapmarks.lua`): je Lehrer das Buch der Stadt-Pins mit dem Symbol des Berufs vom Client (`C_Spell.GetSpellTexture` des Berufszaubers aus `data/professions.lua`), Tooltip Beruf + Name; zusammengefasste Pins nennen jeden Lehrer. Tierausbilder, Reit-, Portallehrer und Waffenmeister (bei Naowh unter „profession“) mit eigenem Namen. Im Filter an der Karte oben statt unter „In Städten“.
- **Berufsseite:** `PRO.TownTrainers(key)` ergänzt `PRO.Trainers` um Lehrer, die weder `data/proftrainers_nf.lua` noch Classic kennen (nach NPC-Nummer), **ohne Rang**.

### Daten
- `data/towns.lua` neu aus Naowh Forever 2.2.0 (`import_naowh_qol.lua`, jetzt mit Fassung als zweitem Argument): Berufslehrer tragen `p` (Beruf aus dem Titel), `npc`, `n` (Name), 255 Einträge. Lagen gegenüber 1.2.33 unverändert; Grimoires/Kassetten ohne Änderung außer der Kopfzeile.
- Neu in den Lehrerlisten (zehn, ohne Rang): Halassa Fernbreeze (Kräuterkunde), Ishlee Breezewhisper und Mendalass Tattermend (Kürschnerei), Taliaa Brightsky (Schneiderei), Ergaan Eastwind und Caryssia Moonhunter (Lederverarbeitung), Melanie Sable (Verzauberkunst), Melbin Powderfuse (Ingenieurskunst), Patricia Egan und Alchemist Narett (Alchemie). Die übrigen Lehrer für Kräuterkunde und Kürschnerei kannte Codex schon aus Classic, an denselben Stellen.

### Bewusst nicht
- **Kein Rang aus dem Titel.** „Journeyman/Expert/Artisan/Master …“ widerspricht dem Rang, den Naowhs RecipeData je Lehrer nennt, in 119 von 121 Fällen (z. B. „Journeyman Tailor“ Lawrence Schneider lehrt bis 225). Wo RecipeData nichts sagt – Kräuterkunde und Kürschnerei fehlen dort ganz –, bleibt der Rang unbekannt.

## [1.1.20.1] – 2026-12-16

Spieler mit Bild: „Die Nachricht von Ari Goldfeather ist möglicherweise anstößig. [Nachricht anzeigen]“ – „Der Schimpfwortfilter von Blizzard ist aber nicht an. Nachricht anzeigen ist auch nicht klickbar.“

### Neu
- **„Möglicherweise anstößig“ verbergen bei** (`comfort.censorExclude`, Komfort → Bequem → Erweitert, `EV.ApplyCensor` in `ui/everyday.lua`): setzt die Spieleinstellung `excludedCensorSources` über `PF.SetCVar` (alter Wert gemerkt). Ab Werk Freunde **und Gilde** ausgenommen; wählbar „nur Freunde“ (Wert des Spiels von Werk), „niemand“, „Wie im Spiel“ (gibt den gemerkten Wert zurück, nur wenn noch unserer steht). Kennt der Client die Einstellung nicht: nichts.

### Hintergrund
- Das ist nicht der Schimpfwortfilter (`profanityFilter`), sondern das Verbergen von Zeilen, die das Spiel als anstößig einstuft (`C_ChatInfo.IsChatLineCensored`). Retail bietet dafür im Menü „Soziales“ eine Auswahl; der Forever-Client lädt sie nicht (`Blizzard_SettingsDefinitions_Frame.toc`: `[Family]\SocialOverrides.lua [ExcludeLoadGameType camelot classic]`, Quelltext 12.1.7). Es galt also stumm „alle außer Freunden“ – auch die eigene Gilde.

### Bekannt
- Warum „[Nachricht anzeigen]“ nicht reagiert, ist nicht gemessen. WeintCodex fängt den Link nicht ab; ein Ersatz wird nicht gebaut, solange die Ursache nicht feststeht. Bereits verborgene Zeilen bleiben verborgen.

## [1.1.20.0] – 2026-12-16

Zwei Bilder aus dem Alteractal: die Schlachtzugsrahmen („Das ist viel zu viel. Besser wäre 4 Gruppen in 2 Reihen oder so“) und die Gegnerliste („keine Ahnung, was das sein soll“).

### Geändert
- **Schlachtzug in Blöcken** (`ui/groupframes.lua`): neue Einstellung `raidGroupsPerRow` (ab Werk 4, 1–8; 8 = wie bis 1.1.19.0). Nach Gruppe sortiert gibt es jetzt einen Kopfrahmen je Gruppe (`WeintCodexRaidGroup1..8`, `groupFilter`), jeder an seinem Platz im Raster (`GF.RaidGroupOffset`, `GF.RaidSize`) – leere Gruppen behalten ihren Platz. Nach Rolle, Klasse oder Name bleibt es ein Kopfrahmen (`WeintCodexRaidHeader`), der nach derselben Zahl Spalten umbricht (`unitsPerColumn = 5 × Blöcke`, `maxColumns = je Reihe`), also dieselbe Fläche belegt. Zusammen weiter vierzig Knöpfe; wer die Sortierung zwischen „nach Gruppe“ und Liste wechselt, bekommt den anderen Satz erst dann (`GF.SwitchRaidMode`), der alte ruht bis zum Neuladen. Testmodus zeichnet dasselbe Raster.
- **Gegnerliste im Schlachtfeld** (`ui/pvpframes.lua`): Kopf „Gegnerisches Team (n)“ und Zeile „Heiler oben · Klick: ins Ziel · 15 von n“; Platz `bgenemies`/`arenaframes` links neben Boss-/Arenarahmen des Spiels an der Oberkante der Questliste (`TOPRIGHT`, −500/−305) statt rechts mitten auf der Questliste.

### Behoben
- **Namen in der Gegnerliste und in den Arenarahmen unsichtbar**: die Schrift lag auf dem Knopf, der Balken ist ein Kindrahmen darüber. Schrift jetzt auf dem Balken, Heilerkreuz der Arena darüber.
- **„10…“ statt „100%“** in jedem Schlachtzugsrahmen: die Spalte der Lebensanzeige war bei 88 Breite 26 Einheiten schmal; jetzt mindestens so breit, wie „100%“ in der eingestellten Schrift braucht (`fs × 3,4`).

### Bekannt
- Im Spiel nicht geprüft. Mit den Rahmen des Spiels (Einstellung „Rahmen: des Spiels“) gilt der Umbruch nicht – das Spiel bietet dafür keine Einstellung, die WeintCodex setzen könnte.
- Im Alteractal zeigt die Gegnerliste höchstens 15 von 40 – Heiler zuerst. Wer sie dort nicht braucht, schaltet sie unter Komfort → PvP ab.

## [1.1.19.0] – 2026-12-16

Wunsch: „im Dungeon Journal ist auf einer Instanzkarte auch eingezeichnet, wenn man irgendwo Quests machen muss – das wäre für meine Karten in Codex auch gut“.

### Neu
- **Quests auf den Ebenen der Dungeonkarte** (`DM.PlaceQuestPins`, `ui/dungeonmap.lua`): Questgeber und Questobjekte in der Instanz mit Stand **nur vom Client** (`DungeonPages.QuestState`): gelbes „!“ neu, gelbes „?“ abgabebereit, blaue Scheibe „hier etwas tun“ (Quest im Log), grau nicht fertig/Stufe zu niedrig, blass erledigt; ohne Antwort des Clients ein neutraler Punkt ohne Zeichen. Nur Quests der eigenen Fraktion. Tooltip mit Titel und Stand je Quest, Rechtsklick öffnet den Dungeon im Codex; neu eingefärbt bei Questereignissen, nur bei offener Karte. Schalter `dungeonQuests` (Feineinstellungen, ab Werk an).
- **`data/dungeonquestpins.lua`** (erzeugt von `.github/scripts/import_dungeonquestpins.py`, `community`): aus Naowh Forever 2.2.0 nur die Lage und welche Quests dort beginnen, enden oder etwas benutzen, über denselben Bildabgleich wie die Bosspunkte auf unsere Ebenen gelegt (`dump_naowh_maps.lua` gibt dafür `Q`-Zeilen aus), Mindestübereinstimmung 0,90. 37 Punkte in 16 Instanzen. „Dungeon Journal“ (Exehn) hat keine Lizenz – daraus nichts.

### Bekannt
- 22 Questgeber/-objekte ohne Lage bei Naowh (u. a. Düsterbruch, Scholomance, Teile der Schwarzfelsspitze) und die gezeichneten Ebenen 2–5 des Tempels von Atal'Hakkar haben keinen Punkt. Questziele aus Beute (Truhen, Gegner) führt die Quelle nicht.
- Im Spiel nicht geprüft; die Lage ist am Bild geprüft (Gnomeregan, Tiefschwarze Grotte, Uldaman).

## [1.1.18.1] – 2026-12-16

Fehlerbericht (10×, 14.–16.12., Jäger, Terrasse des Formers, im Kampf): `ChatFrameUtil.lua:638: attempt to compare local 'value' (a secret string value, while execution tainted by 'WeintCodex')` in `GetLastTellTarget` nach `ReplyTell` (Taste R). Dazu der Wunsch: „wenn ich bei jemandem auf Flüstern klicke, dass der Messenger aufgeht und ich dort dann schreiben kann. Auch im Kampf.“

### Behoben
- **Ursache 1: WeintCodex öffnete die Chatzeile des Spiels** (`OpenChat`/`SendBNetTell` aus `OpenGameReply`, `ToGameChat`, `FocusOrReply`). Dabei schreibt das Spiel `LAST_ACTIVE_CHAT_EDIT_BOX`/`ACTIVE_CHAT_EDIT_BOX` aus WeintCodex heraus; jeder spätere Zugriff liest und schreibt sie wieder verunreinigt – bis zum Neuladen. Im Kampf ist der Name des letzten Flüsternden geheim, `ReplyTell` → `ChooseBoxForSend` → `GetLastTellTarget` scheitert am Vergleich. Der Messenger öffnet die Chatzeile **nie** mehr; was nicht gesendet werden kann, bleibt im Feld (`MS.stats.chatLineKept`).
- **Ursache 2: der Chatfilter ließ Geheimes durch** (Rückgabe `false`): der Rest von `MessageEventHandler` lief dann verunreinigt, `SetLastTellTarget` schrieb einen verunreinigten (geheimen) Eintrag. Der Filter läuft jetzt nur mit „direkt senden“, außerhalb von Instanzen (`MS.InInstance`) und außerhalb der Chatsperre (`MS.ChatLockdown`), wie bisher nie im Kampf.
- **Taste R, solange der Chat verbirgt**: das Spiel kennt den letzten Flüsternden dann nicht. Statt die Chatzeile umzurichten, liegt jede Taste „Antworten“ per `SetOverrideBindingClick` auf `WeintCodexReplyButton` (Fenster beim Letzten, Fokus ins eigene Feld) – nur außerhalb des Kampfes; bei `PLAYER_REGEN_DISABLED` (vor der Sperre) fällt sie weg, ebenso beim Betreten einer Instanz. `UPDATE_BINDINGS` belegt neu. Der Tastenwächter liest im Kampf nichts mit (`MS.WatchKeys`).
- **Gesperrt im Kampf schaltet „direkt senden“ nicht mehr ab** (`MS.OnBlocked`): eine Sperre im Kampf sagt nichts über danach; der Text bleibt. In der Chatsperre des Spiels wird gar nicht erst gesendet.
- **„Rechtsklick schreibt an die Gilde“ ab Werk aus** (`ui/chat.lua`, `rightGuild`): es öffnet die Chatzeile aus WeintCodex heraus, mit derselben Folge.

### Neu
- **„Im Messenger flüstern“ im Rechtsklickmenü** (`MS.HookMenus` über `Menu.ModifyMenu`, wie das Aufspürmenü): Spieler, Ziel, Fokus, Gruppe, Schlachtzug, Freunde, Battle.net, Gilde, Communitys, Chatliste. Öffnet das Fenster auch im Kampf und setzt die Schreibmarke ins eigene Feld; nie die Chatzeile. Kein Eintrag für NPCs, für sich selbst oder bei geheimem Namen. Der Eintrag „Flüstern“ des Spiels lässt sich nicht umlenken, ohne Code des Spiels zu ersetzen – er öffnet den Messenger jetzt aber auch im Kampf (bisher erst danach).
- `/wcui prüfen` nennt die Belegung von R, die Menüs und wie oft der Eintrag genutzt wurde.

### Bekannt
- Andere Funktionen öffnen die Chatzeile auf Klick weiter selbst (Schadensanzeige → Melden an Gilde/Sagen/Flüstern, Flugspiele → an die Gilde, Danke-Flüstern, Rettung eines Links beim Shift-Klick). Danach kann R im Kampf bis zum Neuladen wieder scheitern.
- Ob direktes Flüstern im Kampf in der offenen Welt durchgeht, ist nicht gemessen; gesperrt bleibt der Text im Feld.

## [1.1.18.0] – 2026-12-16

Sim mit der Companion (Wunsch des Besitzers: „geschlossener Kreislauf“), Phasen 1, 3 und 4: Das Addon legt die Anfrage bereit, die Companion 1.0.12 rechnet sie mit wowsims, das Ergebnis steht im Tooltip und am Auktionshaus, und Gegenstände mit Effekten misst der Bulk-Sim. Dazu Update_16_12: Umbrinoth als optionaler neunter Boss der Barrow Deeps, Fähigkeiten und Zeiten für weitere Raidbosse.

### Neu
- **Sim-Anfrage für die Companion** (`modules/simexport.lua`, je Charakter, **ab Werk aus**): auf Stufe 60 stehen Ausrüstung (Itemstrings je Platzname des Spiels, `empty` und `unknown` getrennt), Talente (`C_Traits` definitionID → Rang, ohne Antwort `nil`), Berufe, Klasse/Volk/Fraktion und ein Fingerabdruck in `WeintCodex_SavedData.sim[Name-Realm].request`. Geschrieben 8 s nach dem Betreten der Welt und entprellt bei Ausrüstungs-, Stufen- und Talentwechsel. **Keine** Nachricht der Warteschlange: die Companion 1.0.11 gäbe unbekannte Arten an den Bot weiter. Die Companion liest die Datei wie den Bestand; nichts geht ins Netz.
- **Frage beim zweiten Einloggen auf Stufe 60** (echte Anmeldungen, kein `/reload`), aber nur, wenn eine Companion den Rückweg `data/companion_sim.lua` (`WeintCodex_CompanionSim`, ausgeliefert leer) schon angelegt hat. Vorher wäre es eine Frage nach etwas, das nichts tut. Escape entscheidet nichts.
- Schalter unter Einstellungen → Zugriff & Daten („Sim mit der Companion“), `/wc sim` (`an`/`aus`) zeigt den Stand.
- Vertrag: `../Companion-Forever/docs/sim-bridge.md`. Der Eintrag „Simmen, Statgewichte“ in CLAUDE.md nennt jetzt diese Ausnahme: das Addon rechnet weiter nichts selbst.
- **Sim-Ergebnis im Tooltip** (`modules/simresults.lua`, Phase 3): liest `WeintCodex_CompanionSim` und vergleicht jeden tragbaren Gegenstand mit dem Angelegten, ausgedrückt als „Wert“ in Einheiten des Bezugswerts („Besser als angelegt (statt Finger 1): Wert +12,0 (±1,1)“), darunter die Gründe: „Dafür: Stärke +6 (Wert +12,0)“, „Dagegen: Trefferchance (Wert −0,8)“ (Menge wie im Spiel, Wertungen nur mit Anteil), „Zählt nicht für deinen Schaden: Rüstung +35 · Willenskraft +22“ (was sich ändert, aber unter 0,05 wiegt) und in einem Satz, was die Zahl ist („Wert +12,0 = so viel Schaden wie 12,0 Angriffskraft mehr.“). Wogegen verglichen wird, steht mit dem Namen aus dem Client („Besser als Stolperläufer-Latzhose (Beine)“); trägt das Angelegte eine Verzauberung: „Verzauberung des Angelegten nicht mitgerechnet.“ Im Test hieß es erst „entspricht +11,3 Beweglichkeit“ – bei einer Waffe ohne Beweglichkeit las sich das wie ein Wert des Gegenstands; danach „Woher: Beweglichkeit +1“, und +22 Willenskraft, −3 Stärke aus dem Tooltip des Spiels blieben unerklärt. Die Zeile der Ausmist-Hilfe heißt deshalb jetzt „Goldwert (Ausmisten)“ statt „Wert im Vergleich“ – zwei „Wert“ untereinander lasen sich als einer. Werte der Gegenstände **nicht aus dem Client** (seine Schlüssel auf Forever hat niemand gelesen), sondern aus der Tabelle, die die Companion aus der wowsims-Datenbank mitschickt (`items`, `suffixes`); Zufallssuffixe wie wowsims (`round(Anteil × Punkte / 10000)`). Was dort fehlt, bekommt keine Zeile. Unterschied innerhalb von zwei Standardfehlern: „kein messbarer Unterschied“. Ringe/Schmuck gegen den schwächeren Platz, Zweihand gegen Waffen- und Schildhand, Einhand bei Beidhändigkeit gegen beide. Effekte und Setboni: „nicht bewertet“. Tanks: Bedrohung und Überleben getrennt (Überleben auf Rüstung bezogen wie im wowsims-Server – Entscheidung des Besitzers). Nur auf Stufe 60, nicht bei ausgeschaltetem Sim.
- **Neuer Sim empfohlen**: „veraltet“ im Tooltip, sobald Ausrüstung oder Talente vom Gesimten abweichen; ab 3 gewechselten Teilen oder neuen Talenten einmal je Sitzung ein Hinweis im Chat mit Verweis auf die Companion. Neue Talente erkennt das Addon an `SavedData.sim[…].prints` (Fingerabdruck der Talente je Anfrage, höchstens 20). `/wc sim` und die Einstellungen zeigen den letzten Sim.
- **Bulk-Sim für Gegenstände mit Effekten** (Phase 4): die Anfrage trägt `candidates` (`SR.Candidates`, nicht im Fingerabdruck) – aus Taschen und Auktionshaus je Platz zuerst der beste Gegenstand mit Effekt oder Setbonus, dann der beste nach Gewichten, höchstens 16; Gegenstände mit Zufallswerten aus dem Auktionshaus nicht (der Preis gilt je Nummer). Geschrieben auch beim Abmelden, damit die Taschen der Sitzung mitkommen. Die Companion misst sie mit dem Bulk-Sim von wowsims gegen die gesimte Ausrüstung und schickt `bulk` zurück (Prozent Schaden, gepaarter Standardfehler). Im Tooltip „Im Sim gemessen: +1,07 % Schaden (±0,07) – mit Effekten und Setboni“; gemessen geht vor geschätzt. Nur für Schaden: Tanks (`split`) und Heiler (Bezug Heilung) bekommen keine Kandidaten.
- **Reiter „Ausrüstung“ am Auktionshaus** (`ui/simauction.lua`, auf Wunsch statt des unscheinbaren Reiters „Sim“ in der Verkaufsliste): ein eigener Reiter unten rechts neben „Auktionen“ – nicht in der Reiterliste des Spiels, eine eigene deckende Fläche; ein Reiter des Spiels schließt sie. Links der Charakter mit seinen Plätzen (Zähler = Upgrades im Limit), rechts für den gewählten Platz das Angelegte, **Höchstpreis je Platz in Gold** (leer = kein Limit, nie 0; „für alle Plätze“), „Nur aktuelle Preise“ und die Angebote, die an genau diesem Platz besser sind (`SR.AuctionOffers`: ein Ring für Finger 2 gegen den Ring in Finger 2), bestes zuerst, mit Wert oder gemessenem Prozent und Preis; „Preis unbekannt“ fällt durch kein Limit. Was nicht passt, steht als Zahl darunter („3 über deinem Limit“). Klick: Reiter „Kaufen“ mit der Suche. Einstellungen je Charakter in `SavedData.sim[…].ah`. Die Verkaufsliste (`ui/auctionsell.lua`) ist wieder 250 px breit und ohne Sim.

- **Sim erst ab Stufe 60, auch der Schalter**: der Schalter „Sim-Anfrage für diesen Charakter“ in den Einstellungen erscheint erst auf Stufe 60 (darunter nur der Hinweis); `SE.SetEnabled(true)` lehnt unter 60 und bei unbekannter Stufe ab. Beim Schalten steht die Stufe im Eintrag (`SavedData.sim[…].level`), damit die Companion – deren Seite „Sim“ jetzt erst ab 60 nutzbar ist – einen abgelehnten 60er als 60er erkennt.

### Geändert (Update_16_12, neue Fassungen der Datenquellen)
- **Umbrinoth, optionaler Boss der Barrow Deeps** (`data/raids.lua`, `community`): NPC 259913, Encounter 3488, vier Fähigkeiten – drei Sammlungen nennen ihn übereinstimmend (BigWigs_Forever 12.1.12, ForeverDungeonJournal 3.0.11 als optionaler Boss, DungeonNav 2.8.0 nur zum Gegenlesen). Neu `optional = true` **ohne** `order`: seinen Platz nennt niemand. Die Seite zählt „8 + 1 optional“ (`RaidData.CountBosses`/`CountText`), der Pull-Platz steht bei ihm als „optional“, bei den anderen weiter „x/8“. `data_test.lua`: ein optionaler Boss trägt kein `order` und steht hinter den Pflichtbossen. Beute zu Umbrinoth führt die Beutetabelle noch nicht.
- **Fähigkeiten für Del'lynar Songwood, Ravus and Darlissa und Sonya Darkhallow** aus Naowh Forever 2.2.0 (MIT), dieselben Nummern in BigWigs_Forever 12.1.12 – bisher führte niemand eine Liste.
- **Bosszeiten (`data/boss_timers_live.lua`, nur Zahlen) aus BigWigs_Forever 12.1.12**: Ravus and Darlissa (Out With a Bang 15,65 s/30,4 s, Primal Attraction 25,4 s/40,15 s, Passion Nova 15,4 s/ab 17,0 s) und Umbrinoth (Infernal Slash 10,0 s/ab 16,9 s, Marks of the Legion 15,6 s/40,1 s, Rain of Chaos 30,2 s/ab 31,5 s). Sonya und Del'lynar laufen dort in Phasen – als Uhr nicht abbildbar, nicht übernommen.
- Importer neu gelaufen (AtlasLootClassic 1.7.1, MapUtils 1.10.54, Naowh Forever 2.2.0, OneForAll 6.17.0, QuestieDB): eine Dropchance (Rift Bracers 3 → 2), vier Scholomance-Einträge und zwei PvP-Sets aus OneForAll gestrichen, der Auktionator-Punkt Fayran Elthas am Hyjal entfernt, ein Kraut am Hyjal neu zugeordnet – jeweils wie die Quelle.

### Behoben (vor dem Release, im Test gefunden)
- **Escape blockierte `SpellStopCasting`/`SpellStopTargeting`** („Vom Spiel blockiert“, je Escape einmal): `modules/simexport.lua` wies `StaticPopupDialogs` neu zu (`= StaticPopupDialogs or {}`) und verunreinigte damit die Variable, die das Spielmenü bei jedem Escape liest. Jetzt nur noch ein eigener Eintrag in der Tabelle; `load_test.lua` schlägt fehl, wenn eine Datei `StaticPopupDialogs`, `UISpecialFrames`, `UIPanelWindows`, `SlashCmdList` oder `ChatTypeInfo` neu zuweist.

## [1.1.17.0] – 2026-12-15

Update_15_12: neue Fassungen der Datenquellen eingelesen. Bosszeiten für Barrow Deeps, Beute am Hyjal und PvP-Beute von Forever, Questdaten. Neu: Gold pro Stunde (ab Werk aus).

### Neu
- **Gold pro Stunde** (`ui/qolextra.lua`, Komfort → Helfer, Schalter `gphBox`, **ab Werk aus**; Wunsch nach Naowh 2.1.6, eigener Code): Feld mit Gold je Stunde, Dauer und Summe; Klick zeigt die Sitzung mit Start/Stopp und Zurücksetzen. Unter „Erweitert“ „erst auf Klick starten“ und „Sitzung behalten“ (über das Ausloggen; `/reload` beendet sie nie). Geld nur, wenn eine Zunahme mit `CHAT_MSG_MONEY` zusammenfällt (Händler, Post, Handel zählen nicht, Text der Meldung nie gelesen); Gegenstände mit Händler- oder eigenem Auktionspreis, ohne bekannten Preis getrennt („ohne Preis“, nie 0). Sitzung je Charakter in `K.CharState().gph`. Damit die Seite bei höchstens 15 sichtbaren Einstellungen bleibt, steht die Zauber-Warteschlange jetzt unter „Erweitert“.

### Geändert
- **Bosszeiten (`data/boss_timers_live.lua`, nur Zahlen):** DBM-Raids-Forever r844 misst Barrow Deeps neu.
  - Amethrax: fester Ablauf von 60,7 s (1 Pull), von 28 aufgezeichneten Kämpfen bestätigt; Geode Pulse und Crystal Breaker als feste Zeitpunkte (`seq`), Attunement/Expulsion alle 60,7 s, Unstable Amethyst 3,9–4,5 s nach jedem 3-s-Zauber.
  - Elder Tangleclaw: Summon Totem 13,4–15,6 s, dann 42,6–52,3 s (6 Pulls); Chain Lightning bleibt aus den Aufzeichnungen.
  - Khalith: Pierce/Blight gehören zu Broodweaver Arrax; Pierce 8,9–10,8 / 13,3–17,0 s, Blight 18,6–20,6 / 25,4–27,9 s (3 Pulls), Fixate als sein einziges Kanalisieren alle 21,0–21,9 s (`sync = "channel"`).
  - Well of Sorrow: **widerrufen** – die feste Folge von Merciless Flood (22,6/46,9/76,1/105,2/131,3, aus 3 Pulls) gibt es laut DBM nach 4 Pulls nicht („no visible pattern“). Jetzt Fenster 21,8–25,2 s, dann 23,0–31,7 s. Power Overwhelming und Summon Tears bleiben im festen Takt; fallen sie in eine Flut, kommen sie bis zu ~2,4 s später (nicht nachgebildet – ohne sichtbare Flut gibt es nichts zum Abgleichen).
  - BigWigs_Forever 12.1.7 ändert nur Onyxia (Zeiten im Code, Kampf in Phasen) – Onyxia bleibt ohne Zeiten von Hand.
- **Beute (`data/loot.lua`, AtlasLoot 1.7.0):** Hyjal Summit – 9 Gegenstände von „Boss noch unbekannt“ zu Elder Minderel, Anara Chillwind, Council of Thorns und Nythus; ein Gegenstand mehr bei Trash, je einer in Barrow Deeps.
- **PvP-Beute von Forever (`data/loot.lua`, `import_loot.py`):** der Import nahm aus `AtlasLootClassic_PvP` nur die Tafeln aus `PVP_DE` (Classic) – die Forever-Tafeln (`ForeverSets`, `ForeverArmor`, `ForeverWeapons`, `ForeverMounts`) fehlten seit jeher still, AtlasLoot 1.7.0 bringt dazu `ForeverDarkspearIslands` (Rufbelohnungen). Jetzt `PVP_FOREVER_DE`, Art `community`; „Darkspear Islands“ ohne deutschen Namen (keiner belegt). Unbekannte Tafeln nennt der Import beim Lauf. `label()` füllt `format("%s & %s", …)` jetzt ganz („Freundlich & Wohlwollend“ statt „Freundlich“). 5 Bereiche, 70 Gruppen, 450 Gegenstände mehr.
- **Gegenprobe ForeverGuide 1.40.0 `RaidLoot.lua`** (neu, nach den Begegnungstabellen von Wowhead): alle 259 Gegenstände beim selben Boss wie bei uns; die 21 Gegenstände ohne Boss am Hyjal kennt auch dort niemand. Nichts übernommen, nichts zu ändern.
- **ForeverGuide 1.40.1 (`data/dungeon_journal_fg.lua`):** Death Knight Darkreaver, Arugal's Voidwalker, Obsidian Sentinel und Hydromancer Velratha tragen ihre Classic-Beute jetzt beim Boss statt unter „Sonstige“.
- **QuestieDB 1.1.15 (`data/questdb.lua`):** 23 Quests für beide Fraktionen (Hyjal, Gelkis, Bibliothek, Magram von Orgrul …), Questerfahrung neu, Rexxars Weg; Übersetzungen neu. Vier NPC-Namen der Rezeptquellen kommen dabei halb englisch („Troll der Witherbark“, „Augur der Burning Blade“) – so liefert es die Quelle, nicht von uns übersetzt und nicht zurückgedreht.
- **Rezeptquellen (`data/recipe_sources.lua`):** 42 Gegenstände mehr. **Reagenzien (`data/professions_ofa.lua`, OneForAll 6.16.1):** 25 Alchemie-Rezepte mit Mengen.
- **Questgeber (`data/dungeon_questgivers.lua`):** Rexxar (Obere Schwarzfelsspitze) versetzt.

### Nicht übernommen
- DungeonNav 2.7.0 (neu: Taktiken für Hyjal und Onyxia) – All Rights Reserved. ForeverDungeonJournal 3.0.10 – keine Lizenz. Naowh 2.1.6 – nur Funktionen (Beute-Feed, Raid-Abklingzeiten), keine Daten. ForeverCore 1.18.11, ProfessionMaster 7.3.9 – nichts für Codex.

## [1.1.16.3] – 2026-12-15

Dornen-Erinnerung mit Wichtel endgültig ruhig im Kampf; Chat-Rettung setzt nur sendbare Links ein.

### Behoben
- Dritte Meldung derselben Person (26.11., 29.11., 12.12.: „Das Problem besteht immer noch“): „Dornen fehlt“ stand im Kampf, obwohl der Wichtel eines Hexers Feuerschild gewirkt hatte. 1.0.10.5 (Feuerschild zählt für Dornen) und 1.0.14.7 (im Kampf gilt ein vor dem Kampf gesehener Feuerschild weiter) deckten den häufigsten Fall nicht: der Wichtel wirkt Feuerschild **im** Kampf und überschreibt die Dornen – der Ersatz war nie „gesehen“. Im Kampf gibt der Client fremde Auren nicht heraus. Jetzt gilt für jede Regel mit Ersatz (`R.ALSO`): fehlt der eigene Buff im Kampf, heißt das „weiß nicht“, nie „fehlt“. Die Nummern von Feuerschild (2947, 8316, 8317, 11770, 11771) sind für Forever gegen die Daten eines Forever-Addons geprüft – identisch.
- Fehlerbericht (Loch Modan, Krieger 52, mit einem Leveling-Addon): `SendChatMessage(): Invalid escape code in chat message`, Lua Taint: WeintCodex, beim Enter in der Chatzeile. Wahrscheinliche Ursache: die Link-Rettung (`CH.OnLink`/`CH.Verify`/`CH.Reopen`) setzte jeden Link ein, den jemand an die Chatzeile gab – auch Farbe ohne Link, Bilder, halbe Links. Jetzt nur, was `K.ChatSendable` besteht; eingesetzter Text geht durch `K.ChatSafe`, ebenso „In den Chat melden“ der Schadensanzeige und das Teilen der Flugspiele.
- `K.ChatSafe` ließ die Farbe von Gegenstandslinks des 12.x-Clients (`|cnIQ4:…|r`) fallen; sie bleibt jetzt ganz.

## [1.1.16.2] – 2026-12-15

Autorennen: Straße ohne Treppenkanten. Taste „Antworten“ ohne Fehler: der Chatfilter des Messengers ruht, wo Geheimes kommen kann.

### Behoben
- Fehlerbericht (1.1.16.0, Sturmwind, außerhalb des Kampfes): `ChatFrameUtil.lua:638: attempt to compare local 'value' (a secret string value, while execution tainted by 'WeintCodex')` in `GetLastTellTarget` nach der Taste R. Der Chat ruft den Filter mitten in seiner Behandlung des Flüsterns; bleibt eine geheime Zeile im Chat, merkt sich das Spiel ihren Absender mit dem Makel von WeintCodex. `MS.SyncFilter` meldet den Filter nur an, solange er etwas verbergen soll und nichts Geheimes kommen kann: nicht im Kampf, nicht mehr nach Geheimem außerhalb des Kampfes (bis zum Neuladen), nie mit „Nur im Fenster“ aus. `/wcui prüfen` nennt den Zustand.

- Meldung mit Bild: im offenen Messenger stand um 23:56 an einer Nachricht von 23:52 noch „jetzt“ – die Zeit in der Liste ging erst beim nächsten Klick weiter. `MS.RefreshAges` frischt alle `MS.AGE_EVERY` (15) Sekunden nur die Vorschauzeilen auf (der Verlauf bleibt, wo er ist).

### Geändert
- Im Kampf steht Geflüstertes auch im Chat (das Fenster bekommt es weiterhin).
- Rückmeldung mit Bild: „Die Streifen sehen immer noch schrecklich aus.“ Die Straße waren 50 waagerechte Rechtecke à 5 px – jede Kante eine Treppe. Jetzt 24 Trapeze (`SetVertexOffset`, `A.Quad`), deren Ecken auf der Kurve liegen; Farben je Stück als Verlauf, kein Einrasten an ganze Bildpunkte. Ohne `SetVertexOffset` Rechtecke von 3 px.
- Mittelstreifen als Trapeze zwischen ihren Tiefen: folgen der Kurve, nah breiter.
- Gras als eine Fläche mit Verlauf (`A.ground`), Dunst nur noch am Horizont – fern wirkte es vorher wie Wasser.
- Je Bild 96 statt 250 gesetzte Flächen.

## [1.1.16.1] – 2026-12-14

Berufslink eines Gildenmitglieds öffnet sein Rezeptbuch.

### Behoben
- Meldung mit Bild: Klick auf das verlinkte Verzauberkunst-Buch eines Gildenmitglieds → „Von Laramos Runenstein kennt WeintCodex Verzauberkunst nicht“. `GetPlayerInfoByGUID` nennt auf Forever den Namen mit Nachnamen, `guildProfs` ist aber unter dem Absender der `WCPR`-Nachrichten („Laramos“) gespeichert – die Suche schlug immer fehl. `PT.FindOwner` sucht mit dem ersten Wort (Charakternamen haben kein Leerzeichen), ohne Groß/Klein, in der Gilde und unter den eigenen Charakteren.

### Geändert
- Ist der Besitzer bekannt, öffnet `PT.OpenBookPage` sein Rezeptbuch auf der Seite „Berufe“ → Gilde (wie ein Klick in der Gildenliste), statt nur eine Chatzeile zu schreiben. Unbekannt: Meldung nur mit Vornamen und dem Hinweis, dass Teilen WeintCodex und den Schalter braucht.
- Dass das Spiel den Link selbst nicht öffnet (seit 1.0.7.44 bekannt, Ursache offen), ändert sich damit nicht.

## [1.1.16.0] – 2026-12-14

Solitär als siebtes Flugspiel; Autorennen ohne Flackern; Mahjong, Hühnerjagd, Paare und Runenfolge erweitert und neu gestaltet. Dazu der Addon-Schwung Update_14_12: Barrow Deeps als Zeichnung, mehr Raidfähigkeiten, Khalith-Zeiten, Materialmengen nach dem Hotfix.

### Neu
- Wunsch: „Ich möchte, dass die anderen Spiele auch noch etwas erweitert werden, zusätzlich soll auch noch Solitär dazukommen … Die Spiele sollen alle insgesamt hochwertiger wirken.“
- **Solitär** (`FG.S`, Patience mit sieben Reihen, eigener Code, Code `k` für `WCFG`): Klick legt eine Karte auf den besten Platz (`S.Target`: Ablage, sonst Reihe, leere Reihe nur für einen König, der nicht schon unten liegt), Stapel zieht eine Karte, leer kommt der Ablagestapel zurück. Punkte: Ablage +10, Umdrehen +5, Ablagestapel → Reihe +5, alles abgelegt +500, danach neues Spiel. Alle Karten offen → Selbst-Ablegen (`S.AutoStep`). Tipp nach 10 s oder auf Knopf (`S.FindMove`, nur Züge mit Wirkung), „Keine Züge mehr“ nach einem ganzen Durchgang ohne Zug (`S.Stuck`). Karten gleiten (feste Liste `S.moving`, kein Müll je Bild). Karten, Rückseite (im Akzent eingefärbt) und Farbsymbole eigene Bilder; Rot/Schwarz neu in `core/ui.lua` (`cardRed`, `cardBlack`).
- **Mahjong**: drei Aufbauten (`M.LAYOUTS`: Pyramide 36, Brücke 44, Festung 50), je Stufe der nächste; vier Farben × 9 mit Zeichen (`suit_*.tga`) statt zwei; Serie für Paare innerhalb von 4 s; Knopf „Tipp“ (`M.Hint`, kostet die Serie).
- **Hühnerjagd**: Himmel mit Verlauf, Sonne, Berge/Hügel, ziehende Wolken, Fadenkreuz an der Maus (`H.Mouse`), Federn aus festem Vorrat (`H.Burst`); „Rausch“ nach 8 Treffern in Serie: 6 s doppelte Punkte, Hühner doppelt so oft.
- **Paare**: Tische 4 × 4 → 5 × 4 → 6 × 5 (15 Paare, fünf weitere Symbole, alle schon anderswo im Addon benutzt), +200 ohne Fehlgriff, +50 je Tisch; Karten drehen sich sichtbar (`P.Tick` nur bei offener Ansicht), Rückseite wie Solitär, Paare golden gerahmt.
- **Runenfolge**: Steintafeln mit eigenen Runenzeichen (`rune1..4.tga`), Glühen beim Aufleuchten, Länge der Folge in der Mitte; zwei Versuche je Folge (`R.Press` → `"retry"`), Tempo steigt mit der Länge (`R.Times`).
- **Autorennen**: Schild (blauer Ring, fängt einen Unfall ab), Münzserie bis x5 (verpasste Münze reißt sie), Etappen alle 900 m mit Bonus 100 × Etappe; Anzeige oben mit Herzen, Tempo, Strecke.
- Auswahl 4 + 3 Karten (letzte Reihe mittig), Bestenliste mit Spielen in zwei Reihen zu vier; jedes Brett mit Schatten und Rand (`FG.Inset`), Zeile über dem Brett je Spiel (`FG.StatusLine`), Fenster mit Schatten und leisem Akzentschein oben.
- Bilder: `.github/scripts/make_flightgames_media.py` (Karten, Farben, Wagen, Münze, Öl, Leitpfosten, Bergkette, Hügel, Feder, Runen).

### Behoben
- Rückmeldung von Spielern: das Autorennen sei „grafisch sehr anstrengend zu schauen“. Ursache: Gras, Straße und rot-weiße Kante wechselten je Streifen hell/dunkel nach der gefahrenen Strecke – bei Höchsttempo knapp 20 Wechsel je Sekunde über das ganze Brett, ein Flackern genau im unangenehmen Bereich; dazu blinkte der Wagen nach einem Unfall achtmal je Sekunde. Jetzt hat jeder Streifen eine feste Farbe (zum Horizont hin im Dunst), Bewegung zeigen Mittelstreifen und Leitpfosten mit Tiefe (`A.DrawRoad`), der Wagen pulsiert weich, ein Unfall färbt das Bild nur kurz und sanft. Der Prüflauf zählt, dass während der Fahrt keine Fläche ihre Farbe wechselt.

### Neu (Update_14_12)
- Wunsch: „Hier ist der neuen Schwung an Updates der verschiedensten Addons. Aktualisiere Codex danach.“
- **Barrow Deeps gezeichnet:** MapUtils 1.10.49 liefert die drei Zeichnungen von Santiago Reyes (Barrow Deeps, Vor'danaar Prison, The Shadow Expanse; veröffentlicht auf sreyesmaps.com unter `/mapas/las-cavernas-del-tumulo`, geprüft 14.12.2026). Bilder unverändert aus MapUtils' `media/3052*.blp`, gepackt mit `make_dungeonmaps.py` (+1,2 MB), als Ebenen 1–3 vor der Kachel-Ebene. MapUtils verteilt die acht Bosse jetzt auf die drei Ebenen; die Gefängnisebenen haben keine eigenen Kacheln. `import_raidmaps.py` legt ihre Bosse über ihre eigenen Grenzen auf die geteilten Kacheln (`MM.art`), sonst hätte die Geländeebene drei Bosse verloren. Gegenprobe mit eingezeichneten Punkten: alle acht auf den Räumen der Zeichnungen.
- **Raidfähigkeiten:** OneForAll 6.16.0 führt neu `Data/BossAbilities.lua` (Zaubernummern aus ForeverDungeons, MIT; Namen im Client geprüft). Als Vereinigung 42 Nummern bei 13 Bossen in `data/raids.lua`; vier Nummern, die beim selben Boss denselben Namen tragen wie eine schon geführte (Zauber und Wirkung), weggelassen.
- **Khalith:** BigWigs_Forever 12.1.6 („Improve timers“) – Dreadful Pierce (zuerst 10 s, dann 12,1 s) und Ruinous Blight (20,55 s, dann 25,54 s, bis ~2,4 s später, wenn er in ein Dreadful Pierce fällt) in `data/boss_timers_live.lua`, nur Zahlen. Die übrigen BigWigs-Änderungen sind Umbauten im Code ohne neue Zeiten.

### Geändert (Update_14_12)
- OneForAll 6.16.0: Materialmengen nach dem Hotfix von Forever, 189 Rezepte in `P.OFA_REAG` (`data/professions_ofa.lua`, erzeugt).
- QuestieDB 52ebcc9 (über OneForAll): `data/questmissable.lua` nur Stand.
- Ohne Änderung an erzeugten Dateien: Naowh 2.1.4 (Dungeon Journal, Berufe, Trainer, Debuffs unverändert; neue Buff-Erinnerungen sind Funktionen, keine Daten), AtlasLoot 1.6.9 (nur Fassungsnummer), ShortestPath 1.59.4 (nur Code).
- Nicht übernommen (keine Lizenz): DungeonNav 2.6.1, ForeverDungeonJournal 3.0.9 – beide mit neuen Barrow-Deeps-Bildern.

## [1.1.15.0] – 2026-12-14

Juwelen mit Sondersteinen, Tauschkombinationen und Schlussbonus.

### Neu
- Wunsch: „In Juwelen möchte ich gerne noch einen Zusatz haben. Boni für 4er oder 5, vielleicht auch andere Sachen. Das, was CandyCrush zum Beispiel auch macht. Alles, was CandyCrush macht“. Gebaut sind die **Regeln des Genres** mit eigenen Namen und eigenem Bild, keine Nachbildung eines bestimmten Spiels: Blitzstein aus vier in einer Reihe (`h`/`v`, räumt Reihe bzw. Spalte), Sprengstein aus L-/T-Form (`b`, 3 × 3), Prisma aus fünf (`p`, Art 7, `media/ui/gem7.tga` aus `make_gems.py`, räumt beim Tausch die Farbe des Partners). Mitgerissene Sondersteine zünden (`J.Plan` → Schlange in `Chain`); ein mitgerissenes Prisma nimmt die häufigste Farbe. Sondertausch ohne Dreierreihe (`J.PlanSwap`): Kreuzblitz, Feuerkreuz (3 Reihen + 3 Spalten), Großsprengung (5 × 5), Blitzgewitter/Sprengregen (jeder Stein der Farbe wird Blitz- bzw. Sprengstein und zündet), zwei Prismen = ganzes Brett. Punkte: 10 je Stein × Kette, +60/+100/+200 fürs Erschaffen, +100 für einen Sondertausch; Lob ab Kette 3. Ein Prisma oder zwei benachbarte Sondersteine gelten als Zug (`J.FindMove`). Schlussbonus beim Landen (`J.Leftover` in `FG.Record`: 50/80/150 je übrigem Stein, im Ergebnis genannt). Lichter über dem Brett aus einem festen Vorrat (`J.StartFX`/`J.FXTick`), Sondersteine pulsieren (`J.DecoTick`) – je Bild ohne neue Tabellen (Prüflauf). **Nicht gebaut**, weil es zu einem Spiel für die Dauer eines Flugs nicht passt: Levels mit Zielen, Leben, Laden, Hindernisse.

### Behoben
- Der Hinweis unter den Flugspielen (`win.note`) hatte keine Breite – der lange erste Tipp der Juwelen lief über den Fensterrand. Jetzt `FG.W - 32` mit Umbruch.

## [1.1.14.2] – 2026-12-14

Juwelen hängen nicht mehr, Tipp nach acht Sekunden; Bestenliste mit Strecke und Flugdauer; Beliebtheit der Spiele.

### Behoben
- Meldung eines Spielers über den Inhaber: bei Juwelen „kann er nichts mehr drücken“. Ein möglicher Zug war immer da (`J.Fill`/`TryPop` mischen neu); was hängen konnte, ist die Animation: während einer Animation nimmt das Brett keinen Klick (`J.Busy`), und ein Fehler im Takt ließ sie für immer „laufen“ – ohne Hinweis. Jetzt läuft der Takt geschützt (`J.Tick` → `pcall(J.Step)`), ein Wächter auf der Ansicht (`J.Watch`) gibt eine Animation frei, deren Takt über viele Bilder steht (ein Ruckler zählt nicht), räumt dabei stehende Treffer ab (`J.Unstick` → `J.Resolve`), und ein Klick auf ein hängendes Brett tut dasselbe. Geht wirklich nichts mehr (Fehler im Takt, kein Zug nach dem Mischen), liegt ein Hinweis über dem Brett mit „Neu starten“ (`J.ShowStuck`).
- Prüflauf: „Dauerlauf: keine Fahrt“ im Autorennen hing vom Zufall ab – niemand lenkte, zufällige Kurven trieben den Wagen von der Straße (Geschwindigkeit 8), und ein Zusammenstoß kurz vor Schluss setzt auf die Startgeschwindigkeit. Sichtbar wurde das, weil die Juwelen jetzt mehr Zufallszahlen ziehen. Im Test steht die Maus jetzt in der Mitte, geprüft wird `>=` Start.

### Neu
- Wunsch: „nach gewissen Sekunden ein Hinweis, was man machen kann“. Nach `J.HINT_AFTER` = 8 s ohne Zug leuchten zwei tauschbare Steine (`J.FindMove`), unten der Text – beim ersten Tipp eines Spiels die Erklärung, danach kurz. Klick löscht den Tipp.
- Wunsch: „Bestenlisten sollten auch die Route anzeigen und wie lange man geflogen ist“. Einträge der Bestenliste tragen jetzt Strecke und Flugdauer (`{ Punkte, Zeit, Strecke, Sekunden }`), aus dem eigenen Ergebnis und aus den Ergebnissen der Gilde (`s`-Zeile, enthielt die Dauer schon). Antworten auf „q“ (`b`/`r`) kennen keine Dauer – dann steht nur, was bekannt ist; gleiche Punkte mit Dauer ergänzen sie. Zweite Zeile unter dem Namen: „Strecke · Dauer“, auf „Dieser Flug“ nur die Dauer. Nie gesehene Flugpunkte heißen wie in den Reisedaten (`data/travel.lua`, englisch) statt Nummer. **Nichts Neues nach außen.**
- Wunsch: „einsehen, welches Spiel am beliebtesten ist“. Dritter Reiter „Beliebt“: Runden mit Punkten je Spiel, Spieler, eigene Runden, Balken (`FG.CountPlay`, `FG.Popularity`, `SavedData.flightGames.board.plays`). Gezählt aus dem eigenen Landen und den `s`-Zeilen der Gilde – also nur, was dieser Client gesehen hat, ab dieser Fassung. Eine Zählung der Gilde über alle Zeiten bräuchte eine neue Zeile nach außen (eigene Rundenzahl je Spiel) – nicht gebaut, weil nicht ausdrücklich gewünscht.

## [1.1.14.1] – 2026-12-13

Auswahl der Flugspiele neu gestaltet.

### Geändert
- Wunsch des Inhabers (Bild der Auswahl): „Mach auch das etwas schöner – das sieht noch sehr amateurhaft aus“. `ui/flightgames.lua`: Karten 196 statt 128 px hoch, feiner Rand statt grünem Streifen, Akzentschimmer oben, Bild auf einem Schein, kurze Zeile zweizeilig (vorher „Überholen und auswe…“), Bestwert je Karte in Gold mit Tausenderpunkt statt einer umbrechenden Zeile „Bestwerte: …“ (nie gespielt: „noch nicht gespielt“, nie 0), Hover mit Rand/Schein im Akzent und gehobenem Bild, Karten erscheinen beim Öffnen nacheinander. Fußzeile statt drei verstreuter Knöpfe: links leise „Nicht mehr fragen“, rechts „Bestenliste der Gilde“ und „Nein danke“. Alle Knöpfe der Flugspiele mit feinem Rand, unter der Maus im Akzent. Im Spiel nicht gesehen; Verlauf und Animationen in `pcall`.

## [1.1.14.0] – 2026-12-13

Flugzeit mit Bewegung. Gruppenrahmen ohne große Restzeit und ohne doppelte Buffs.

### Behoben
- Meldung des Inhabers (Bild: „58 m“ groß über den Buffs eines Gruppenrahmens): „Der Buff Timer in der Gruppe ist zu groß. Das stört. Schöner wäre es, wenn man einfach mit der Maus über das Icon geht und dann eine kleine Info bekommt … dass das doppelt ist“. Ursache: HoT-Feld 1 (Platz „Rechts“) trägt beim Magier ab Werk Arkane Intelligenz; mit „Restzeit als Zahl“ (ab Werk an) zeichnete das Spiel seine Zahl in seiner eigenen, großen Schrift über ein 14-px-Symbol – und dieselbe Aura stand zusätzlich in der Buffreihe (Filter „nur eigene“). Jetzt: `hotTimer` ab Werk aus; Tooltip mit Restzeit auch an den HoT-Feldern (`GF.TipTick`); Zahl, wenn eingeschaltet, in der Größe des Symbols (`A.TimerFontSize`); die Buffreihe schließt die Zauber der belegten HoT-Felder aus (`GF.BuffExclude`). Wer die Zahl selbst eingeschaltet hatte, behält sie (dann klein).

### Geändert
- Wunsch des Inhabers (Bild der Flugzeit): „Kann man die Flugzeitübersicht etwas cooler gestalten? Ein paar Animationen von links nach rechts oder so. Informativ ist es auf jeden Fall schon, nur schöner wäre cooler“. `ui/flighttimer.lua`: der Balken wird je Bild aus der Uhr gesetzt (`FT.Part`/`FT.Animate`, vorher alle 0,25 s), Verlauf im Akzent (gedämpft → hell), leuchtender Kopf am Ende des Geflogenen (pulsiert), Lichtstreif von links nach rechts, beschnitten auf das Geflogene (`SetClipsChildren`; ohne Beschneiden kein Streif), Schimmer auf der Kachel bis zum Kopf, Halte hinter dem Kopf im Akzent und beim Erreichen einmal aufblitzend, Einblenden von links beim Abheben, Restzeit golden ab 10 s. Unbekannte Dauer: kein Kopf, kein Fortschritt, nur ein wanderndes Licht über die leere Bahn. Inhalt und Texte unverändert. Je Bild nur Rechnen und Setzen – der Prüflauf misst 2000 Bilder ohne angelegten Speicher. Im Spiel nicht gesehen: Verlauf (`SetGradient`) und Animationen sind in `pcall` gebaut, fehlt etwas, bleibt der Balken einfarbig wie bisher.

## [1.1.13.0] – 2026-12-13

Bossmod: Vorhersage riss nach dem ersten Einsatz ab. Daten aus Update_13_12.

### Behoben
- Meldung des Inhabers: „beim BossMod kommen zwar die Fähigkeiten, aber nach den ersten Fähigkeiten kommt nichts mehr“. Ursache in `ui/bosstimers.lua`: 162 Zeilen der Zeitbestände (98 gemessen aus Kampfaufzeichnungen, 61 aus Classic, 3 von Hand) haben ein Fenster unter 0,5 s (früh = spät, z. B. Power Overwhelming „nach 10,5 s, dann alle 30,3 s“). Die „~“-Leiste endete genau beim frühesten Zeitpunkt; `Show` fand dann kein offenes Fenster mehr und legte keine „jederzeit“-Leiste an – und nur deren Ende rechnete die Wiederholung bzw. den nächsten festen Zeitpunkt. Ohne offen gemeldeten Zauber (in Dungeons und Raids meist geheim) war nach dem ersten Einsatz Schluss. Jetzt: ein schmales Fenster steht mindestens 1,5 s auf „– jetzt“ (`BT.MIN_WINDOW`), ein verpasstes Fenster rechnet sofort weiter (`BT.Advance`, Zähler „Fenster verpasst, weitergerechnet“ in `/wcui bosse`). Der Prüflauf hatte nur das erste Fenster geprüft, nie das zweite – jetzt läuft er Well of Sorrow über drei Einsätze.
- Meldung des Inhabers (Bild): „Die Interaktionstaste erlaubt Interaktion mit NSCs und Objekten per Tastendruck – Weist der Interaktionstaste … eine Tastenbelegung zu“ – „Fix das, dass das nicht mehr auftaucht. Das nervt“. Ursache bei uns: Glitzern (`ui/sparkles.lua`) und Angeln (`ui/fishing.lua`) setzen `SoftTargetInteract` direkt; über die Optionen lässt das Spiel das nur mit belegter Taste zu (`ENABLE_INTERACT_KEY_ERROR`) und mahnt sonst bei jedem Objekt. Neu `ui/interacthint.lua`: schließt genau den Hinweis mit dem Text `INTERACT_KEY_TUTORIAL_NO_INTERACT_KEY_ASSIGNED` (Schlüssel über die GlobalStrings des Clients auf wago.tools gefunden) – als `HelpTip` und als Zeiger der Einführung (`NPE_TutorialPointerFrame`), nur angehängt (`hooksecurefunc`). Eine Taste wird nie belegt. Zeile in `/wcui prüfen`. Welcher der beiden Wege im Forever-Client greift, ist nicht gemessen – der Prüflauf sagt, ob überhaupt einer eingehängt ist.
- Dazu (gefunden beim Suchen): eine eigene Vorhersage, die auf das Ende der Zauberleiste wartet (`pending`), wartete bis Kampfende, wenn das Ende nie kam (Plakette verschwunden, Ereignis für eine andere Einheit) – im eigenen Ablauf auch jeder spätere Eintrag dieser Fähigkeit. Jetzt nach 15 s freigegeben (`BM.FlushStale`, `BM.PENDING_MAX`).
- Raidkarten (`import_raidmaps.py`): MapUtils 1.10.43 zeigt Hyjal jetzt mit den Zeichnungen von Santiago Reyes; die Kacheln des Clients stehen nur noch in `data/classic/instanceminimap.lua`, die Bosspunkte gelten für die Zeichnung. Der alte Importer hätte Hyjal stillschweigend verloren. Jetzt Kacheln aus der Minikarten-Tabelle (nur Schlachtzüge), Punkte über `minimap = {x, y}` oder umgerechnet wie MapUtils (Grenzen aus `instance_pos_data.lua`, `wx`/`wy`/`ps`); Abweichung zu den Punkten von 1.10.39 höchstens 0,013. Ebene 2 heißt dort jetzt „The Undergrove“ statt „Hyjal Caverns“.

### Neu
- Wunsch: „Mach diese beiden Punkte“ (Hyjal-Zeichnungen, Warcraft Logs neu). Hyjal Summit mit den vier Zeichnungen von Santiago Reyes (veröffentlicht auf sreyesmaps.com, `/mapas/la-cima-hyjal`) als Ebenen 1–4 vor den vier Ebenen aus Kacheln des Clients. Bilder unverändert aus MapUtils' `media/2981*.blp` (dort mit Nennung, Wasserzeichen sichtbar – wie Atal'Hakkar 1.0.10.8), gepackt mit `make_dungeonmaps.py` (+1,6 MB). `import_raidmaps.py` setzt eine Zeichnung nur, wenn ihre Dateien in `media/dungeonmaps/` liegen; Bosspunkte darauf ohne Umrechnung. Gegenprobe: alle 13 Punkte auf den Plattformen der Zeichnungen. Kachel-Ebenen tragen jetzt die Zeile „Gelände aus den Kartenbildern des Spiels“.
- Bosszeiten aus Warcraft Logs Forever neu (`data/boss_timers_logs.lua`, `data/boss_ids_logs.lua`, Stand 13.12.2026, bis 30 Kämpfe je Boss). Import (`import_wcl_timers.py`) dabei dreifach korrigiert: frische Listen ersetzen frühere nicht mehr (sonst fielen Wailing Caverns und Jergosh weg); **doppelt hochgeladene Kämpfe** zählen einmal (gleicher Boss, gleiche Dauer auf 0,1 s – 4104 verworfen; viele alte Fenster wie „11,2–11,2 s“ waren ein einziger Kampf in 20 Kopien, leere Kopien eines kaputten Berichts hatten Minloths feste Zeiten weggerechnet); an der Stundengrenze bis zu zwei Stunden warten statt abbrechen. 257 Bosse, 459 Zeilen statt 544. Encounter 243 (The Seven) nicht mehr eindeutig – aus `boss_ids_logs` entfernt.

### Geändert (Update_13_12)
- QuestieDB 1.1.14: `data/questdb.lua` (u. a. die Ruf-Quests von Barkskin Burrow am Hyjal, neue NPCs am Hyjal) und `data/recipe_sources.lua` neu erzeugt; `data/questmissable.lua` nur der Stand.
- AtlasLoot 1.6.8: Barrow Deeps je Boss ein Gegenstand mehr, Onyxia vier mehr (`data/loot.lua`).
- Naowh Forever 2.1.1: Onyxia `abilities` um 1298428 und 1298437 (auch in BigWigs_Forever, nur Nummern verglichen). Barkskin Burrow steht dort ohne Rufbelohnungen – in `data/reprewards.lua` daher nichts.
- DBM-Raids-Forever/Vanilla r842: keine Zeit geändert (nur `logsNeeded`), `data/boss_timers_live.lua` bleibt.
- Ohne Wirkung auf erzeugte Dateien: OneForAll 6.15.0, ShortestPathForever 1.59.2, die übrigen Naowh-Module. Nicht übernommen wie bisher: DungeonNav, ProfessionMaster, Attune, ForeverCore (Lizenz).

## [1.1.12.2] – 2026-12-12

Battle.net-Gespräche aus dem Verlauf: Antworten nach dem Neuladen.

### Behoben
- Bild des Inhabers: „Svalbra: Antworten geht erst wieder, wenn eine neue Nachricht kommt – nach dem Neuladen kennt das Spiel das Battle.net-Gespräch nicht mehr.“ („bei mir ging es vorher“). Kein neuer Fehler aus 1.1.12.x: der Hinweis steht seit 1.0.2.1 da, wenn man ein Battle.net-Gespräch aus dem Verlauf beantwortet – die Kontonummer gilt nur eine Sitzung und wird nicht gespeichert; das Neuladen für das Update hat das Gespräch zu einem aus dem Verlauf gemacht. Jetzt `MS.ResolveBN` (vor jedem Senden und jeder Antwort über die Chatzeile): Suche in der Freundesliste (`BNGetNumFriends`, `C_BattleNet.GetFriendAccountInfo`) über einen Prüfwert des BattleTags (`MS.TagHash`, 32 Bit, gespeichert als `tagHash` – nie der BattleTag selbst), sonst über den Kontonamen, nur wenn genau ein Freund passt. Sonst der Hinweis, jetzt mit „oder flüstere über die Freundesliste“. Ergebnis im Protokoll von `/wcui prüfen`. Gespräche, die vor diesem Stand gespeichert wurden, haben noch keinen Prüfwert und werden nur über den Namen gefunden.

## [1.1.12.1] – 2026-12-12

Battle.net-Flüstern: Antwort über die Chatzeile zielte auf die Nummer statt auf den Namen.

### Behoben
- Meldung mit Bild: bei jedem Battle.net-Flüstern „'6' kann nicht angeflüstert werden. Möglicherweise sind die Blizzard-Dienste nicht verfügbar.“, direkt antworten ging nicht. Ursache: `OpenGameReply` (Messenger, ohne „direkt senden“, Taste R, Klick in die Antwortzeile) gab `ChatFrame_SendBNetTell` die Kontonummer des Gesprächs (`c.target`) statt des Namens; das Spiel nimmt `tellTarget` als Namen (wie `ChatFrame_ReplyTell` mit dem Absender) und meldete beim Senden `BN_UNABLE_TO_RESOLVE_NAME` mit „6“. `MS.EditAimsAt` verglich schon mit dem Namen – darum zielte R jedes Mal neu. Der Prüflauf hatte die Nummer als richtig festgeschrieben. Jetzt `MS.BNetName`: Name vom Client (`C_BattleNet.GetAccountInfoByID(...).accountName`), sonst der Absendername; ohne Namen ein Hinweis statt einer falschen Zeile. Direktes Senden (`BNSendWhisper` mit Nummer) war richtig und bleibt. Die Rettung beim Verlinken (`CH.Reopen`) öffnet Battle.net-Flüstern ebenfalls über `SendBNetTell` mit Namen statt „/w Name“.
- Dieselbe Spielerin bekommt Battle.net-Flüstern gar nicht zu sehen (vom Inhaber getestet; bei einem anderen Battle.net-Freund geht alles). **Ursache nicht gefunden** – „Nur im Fenster“ verbirgt erfasstes Flüstern im Chat, und wenn das Fenster bei ihr nicht zu sehen ist, ist die Nachricht weg. Jetzt `MS.CheckShown` eine Sekunde nach jedem verborgenen eingehenden Flüstern: ist das Fenster nicht offen, unsichtbar, durchsichtig, außerhalb des Bildschirms oder winzig (`MS.ShownProblem`) – und nicht absichtlich (Kampf eingeklappt, Alt+Z, Gesprächsfenster) –, kommt die Nachricht als eigene Zeile in den Chat und das Fehlerfenster bietet „Melden“ an (Art `lua`; Anhang: Grund, Zustand des Fensters, Einstellungen, Protokoll – ohne Namen und Text).

### Neu
- Wunsch des Inhabers („wcui prüfen soll mit melden, warum ihre Whisper nicht richtig gehen“): Protokoll je Flüstern (`MS.Log`, 30 Zeilen: Art, erfasst/nicht lesbar, im Chat verborgen, Fenster offen/eingeklappt/zu, Prüfung nach einer Sekunde, Antwort über die Chatzeile mit/ohne Namen, direkt gesendet/abgelehnt – nie Namen, nie Text). `/wcui prüfen` → „Flüstern“: Zähler, Zustand des Fensters, rote Zeile bei „verborgen, aber nicht zu sehen“ oder „Battle.net ohne Namen“, die letzten zwölf Protokollzeilen.

## [1.1.12.0] – 2026-12-12

Vier Wünsche einer Spielerin: Gespräche mit einem Klick, Restzeit an Gruppenbuffs, Questlinks mit Status, Ton beim Entfluchen.

### Geändert
- Gespräche (`ui/dialogue.lua`): „immer doppelt klicken auf Questannahme, Abgabe etc.“ Befund: `DL.Primary` zeigte beim ersten Druck erst den einlaufenden Text ganz (`DL.Advance`), und mit „Text in Sprechabschnitten“ (ab Werk an) trug der Knopf auf jedem Abschnitt vor dem letzten nur „Weiter“ – je Abschnitt bis zu zwei Klicks, bei drei Abschnitten bis zu sechs bis zur Annahme. Jetzt: der Knopf (`DL.Click`) trägt die Handlung schon ab dem ersten Abschnitt und handelt beim ersten Klick (`DL.Act`), auch während der Text einläuft; ohne Handlung (reines Gespräch, Belohnung noch nicht gewählt) blättert er sofort. Leertaste/Enter und Klick in den Text lesen wie bisher (erst ganz, dann blättern, dann handeln). Zähler in `/wcui prüfen`.

### Neu
- Gruppenrahmen (`ui/groupframes.lua`, `ui/auras.lua`): Tooltip an Buff- und Debuff-Symbolen mit Restzeit, Schalter „Tooltip an Buffs und Debuffs“ (`auraTips`, ab Werk an, unter „Erweitert“). Die Symbole bekommen **keine** Maus – Klickzauber und `[@mouseover]` am Rahmen bleiben; solange der Zeiger auf einem Rahmen steht, prüft ein Rahmen zehnmal je Sekunde (`GF.TipTick`) über `IsMouseOver`, welches Symbol darunter liegt (`Obj:HoveredIcon`). Welche Aura: alter Weg aus dem Knopf (Index, Instanz); im Container des Spiels aus einem Feld des Knopfs, falls der Client eins hat, sonst über das Bild gegen `GetAuraDataByIndex` – nur mit offenen Werten, also im Kampf womöglich nicht. Tooltip des Spiels (`SetUnitAuraByAuraInstanceID`/`SetUnitAura`), sonst eigene Zeile mit Name; Restzeit („noch 29 Min.“) dazu, wenn der Tooltip keine nennt. Ohne erkennbare Aura bleibt der Tooltip des Spielers. **Ob das Feld des Containers im Forever-Client existiert, ist nicht gemessen**; `/wcui prüfen` → „Tooltips, Questlinks, Töne“ zeigt, worüber erkannt wurde.
- Questhilfe (`ui/questhelper.lua`): Klick auf einen Questlink im Chat – darunter „Bereits abgeschlossen“, „Im Questlog“, „Im Questlog – fertig zum Abgeben“ oder „Noch nicht abgeschlossen“, nur aus dem Client (`IsQuestFlaggedCompleted`, `GetLogIndexForQuestID`, `IsComplete`); antwortet er nicht, keine Zeile. Schalter `qhLinkDone` (ab Werk an), unabhängig von der Karte. Nachhaken an `ItemRefTooltip`/`GameTooltip:SetHyperlink`.
- Entfluchen (`ui/dispel.lua`): Ton, wenn ein Feld aufleuchtet (`DP.Chime`, höchstens alle zwei Sekunden, `DP.SOUND_GAP`), Auswahl aus der Tonliste von „Raus da!“, ab Werk „Glocke der Nachtelfen“ (Datei des Spiels über ihre Nummer), „Kein Ton“ schaltet ab; Probe beim Auswählen. Keine Datei von Decursive. Im Kampf gibt der Client die Art eines Debuffs womöglich nicht heraus – dann leuchtet kein Feld und es klingt nichts.

## [1.1.11.6] – 2026-12-12

Knöpfe des Spiels in der Reiterzeile wieder bedienbar, mit Selbstprüfung.

### Behoben
- Meldung mit Bild: eine Spielerin kann die Knöpfe oben rechts im Chat (Knöpfe des Spiels „Klein in der Reiterzeile“, ab Werk) nicht mehr bedienen; Einstellungen ab Werk. Befund im Code: die Knopfleiste `WeintCodexChatTabRow` lag auf der Schicht des Chatfensters (LOW, Stufe +5), die Reiterleiste `GeneralDockManager` hebt WeintCodex mit „Flache Reiter“ auf MEDIUM (`RaiseDock`) – sie spannt über die ganze Reiterzeile, also auch über die Knöpfe. Ob sie dort Klicks fängt, hängt vom Client ab; **gemessen ist es nicht**, auch nicht, warum es nur bei ihr auffällt. Jetzt: `CH.LiftTabRow` legt die Leiste auf die höhere Schicht von Chatfenster und Reiterleiste, Stufe +10 (auch nach jedem `RaiseDock`). Zusätzlich `CH.OnMouseDown` auf `GLOBAL_MOUSE_DOWN`: liegt die Maus über der Leiste und bekommt ein fremder Rahmen den Klick, hebt WeintCodex die Leiste über ihn (höchstens Schicht HIGH, nie über Menüs/Dialoge, nie im Kampf) und schreibt es mit (`CH.Log`); fängt derselbe Rahmen wieder oder ist er höher, Fehlerfenster mit „Melden“ (`CH.FailButtons`, Anhang: Protokoll, Schicht/Stufe von Leiste, Reiterleiste und jedem Knopf, `CH.ButtonLines`). `/wcui prüfen` → „Chat: Knöpfe“.

## [1.1.11.5] – 2026-12-12

Verlinken in den Chat: Rettung nachgebessert, Nachprüfung, Meldung mit Protokoll.

### Behoben
- Rückmeldung zu 1.1.11.4: „hat einmal geklappt, danach nicht mehr – die Zeile schließt sich kurz und öffnet dann leer“. `CH.NoteEdit` merkte den Text nur mit Fokus; kam der Link in die schon fokuslose (noch aktive) Zeile, fehlte er, und `CH.Reopen` öffnete leer. Jetzt: mitgeschrieben, solange die Zeile aktiv ist (ohne Fokus nur dazu, nie geleert – das Spiel leert sie beim Schließen); der Link wird für sich gemerkt und beim Öffnen angehängt, wenn er nicht im Text steht; jeder Link in die Chatzeile wird nach `CH.VERIFY` (0,15 s) nachgeprüft – fehlt er, wird er nachgetragen oder die Zeile ein zweites Mal geöffnet (`CH.TRIES` = 2). Die Sperre „höchstens einmal je Sekunde“ ist weg (Schleifen begrenzt `CH.TRIES`).

### Neu
- Wunsch des Inhabers („falls der nächste Fix nicht greift, einsehen, woran es liegt – am besten ein direkter Fehler mit Melde-Knopf“): `CH.Fail` legt einen Eintrag im Fehlerfenster an (`ER.Record("lua", "Chat: …")` + `ER.Announce`, einmal je Sitzung je Anlass, Melden & neu laden wie jeder Fehler; Art bleibt `lua`, der Vertrag der Fehlerberichte kennt nur `lua|blocked`). Anlässe: Link nach zwei Versuchen nicht in der Zeile; Zeile ging nicht wieder auf; Zeile bei gedrückter Umschalt- und Maustaste geschlossen und gar kein Link angekommen (nicht bei Klick in die Spielwelt). Anhang: Protokoll `CH.Log` (letzte 20 Zeilen: Zeile zu mit Umschalt/Maus/Tastaturfokus/Rahmen unter der Maus/Aufrufkette, wenn Lua-Code die Zeile schloss; Link angekommen; `HandleModifiedItemClick` erreicht; Rettung; Prüfung), Zähler, Chatstil, „Erst mit Enter zeigen“. Kein getippter Text im Protokoll, nur Längen.
- `/wcui prüfen` → „Chat: Verlinken“: Zähler und die letzten zwölf Protokollzeilen.

## [1.1.11.4] – 2026-12-12

Messenger ohne Fehler bei offener Chatzeile, Link-Rettung im Chat, Skill-Weg bei ausgelerntem Beruf zu.

### Behoben
- Fehlerbericht (Eisenschmiede, nicht im Kampf): `ChatFrameEditBox.lua:713: attempt to perform arithmetic on a secret number value (execution tainted by 'WeintCodex')`, über `MS.SafeFocus` ← `MS.TakeFocus`/`OnReply`. Nimmt Addon-Code einer offenen Chatzeile des Spiels den Fokus (`input:SetFocus()`), schließt das Spiel diese Zeile in unserer Ausführung, und `UpdateHeader` rechnet mit geheimen Breiten. Der bisherige Schutz (`Guarded`) verhinderte das nicht. Jetzt nimmt `MS.SafeFocus` den Fokus nie, solange eine Chatzeile des Spiels aktiv ist (`MS.stats.focusKept`); `MS.FocusOrReply` richtet dann die Chatzeile auf das Gespräch (`/w Name `). Folge, ehrlich: mit „direkt senden“ schreibt man nach R bei offener Chatzeile dort weiter, nicht im Fenster.
- Meldung einer Spielerin (im Stream nachgestellt, auch nur mit WeintCodex, ohne Fehlermeldung, `chatStyle` „im“ wie bei allen): „/p getippt, Shift+Linksklick auf ein Item – die Eingabe schließt sich, kein Link“. Bei allen anderen geht es; die **Ursache ist nicht gefunden**. `ui/chat.lua` fängt den Fall auf statt zu raten: was in der Chatzeile geschrieben wird, merkt `CH.NoteEdit` (Art, Ziel, Kanal, Text); schließt sie sich ohne Enter/Escape (`CH.OnClosed`, `CH.OnSent`) und kommt binnen `CH.LINK_RESCUE` (0,8 s) ein Link über `ChatEdit_InsertLink`/`ChatFrameUtil.InsertLink` ohne aktive Zeile an, öffnet `CH.Reopen` sie mit dem Präfix der Art (`CH.Prefix`: /p, /g, /w Name …) und setzt Getipptes + Link ein. Schließt sie sich binnen 0,3 s nach einem Link, ebenso. Nie im Kampf, nie wenn eine andere Eingabe den Fokus hat, höchstens einmal je Sekunde; das danach aufspringende Teilen-Fenster wird verborgen (wie im Messenger). Nur mit dem Modul Chat. Ob es bei ihr greift, zeigt erst das Spiel.

### Geändert
- Wunsch eines Spielers: „wenn man in einem Beruf auf 300 ist, braucht der Skillweg nicht mehr eingeblendet zu werden“. `PT.Maxed()` (Fertigkeit ≥ `PRO.RANK_CAP[#PRO.RANK_CAP]`, unbekannt = nicht ausgelernt) hält den Planer am Berufsfenster zu; der Knopf „Skill-Weg“ öffnet ihn (`PT.sideOpened`) bis zum Schließen des Fensters.

## [1.1.11.3] – 2026-12-12

Update_12_12: Beute, Raidfähigkeiten, Time-Lost Battalion, Wege.

### Geändert
- Update_12_12 (Draft): AtlasLootClassic 1.6.7 → `data/loot.lua` (Hyjal/Barrow Deeps/Onyxia neu gefasst, 5000 → 5069 Einträge; die Gruppe „UNCONFIRMED WICH BOSS DROPS THIS“ heißt im Spiel „Boss noch unbekannt“, `import_loot.py`). ShortestPathForever 1.59.1 → `data/travel.lua` (Aufzüge mit getrennten Haltepunkten oben/unten). MapUtils 1.10.39 → `data/raidmaps.lua` (Bosspunkt Time-Lost Battalion). QuestItemCleanerForever 0.5.11 → `data/questitems.lua` (nur Kopfzeile).
- `data/raids.lua`: Naowh Forever 2.0.1 führt in `RaidTools/Data/Raids.lua` nur noch die Fähigkeiten, auf die BigWigs_Forever eine Leiste hat – eine Auswahl, keine Streichung. Übernommen als Vereinigung mit 1.9.7: neu Priestess 1293989, Council 1281765/1280472/1289141/1289238, Wild King 1269868, Nythus 1296416/1315237/1271000, Onyxia 22686/1297517/1297589.
- Time-Lost Battalion: `parts = { 250081, 250080, 261790 }` (Vaelorian, Basaltus, Astraea; BigWigs_Forever 12.1.4, nur Nummern). `modules/bossid.lua` und `import_raidmaps.py` lesen `parts`.
- Ohne Änderung: alle übrigen Naowh-Importer (2.0.1), DungeonNav 2.5.5 und ForeverDungeonJournal 3.0.8 (keine Lizenz, nicht gelesen). DBM-Raids-Forever r841 bringt vor allem Aurenwarnungen und eine Berserker-Zeit für Well of Sorrow (240 s) – keine neuen Abstände, `data/boss_timers_live.lua` unverändert. BigWigs_Forever 12.1.4: Amethrax Geode Pulse erster Einsatz 5,0 s statt 5,6 s – nicht übernommen (Codex führt für Amethrax keine Zeit aus BigWigs, nur aus Kampfaufzeichnungen).
- Neu im Draft, nicht übernommen: ForeverCore 1.18.9 (Bibliothek, keine Daten), DoesItDie 1.0.0 (MIT, DoT-Restschaden auf der Lebensleiste – eine Funktion, keine Daten), DBM-Core/GUI/Midnight (keine Forever-Daten).

## [1.1.11.2] – 2026-12-12

Chat und Flüsterfenster ab Werk in der Schrift des Spiels.

### Behoben
- Meldung einer Spielerin: „eine Art Schimpfwortfilter an, obwohl der von Blizzard aus ist – kann manchmal nicht alle Sätze richtig lesen“. WeintCodex schreibt keine Nachricht um und fasst den Sprachfilter des Spiels nicht an (kein `profanityFilter`, kein Nachrichtenfilter außer dem Verbergen der Flüstern im Messenger). Gefunden aber: der Chat stand in `K.FontPath()` – ab Werk IBM Plex Sans Condensed, ohne Kyrillisch, Griechisch und ohne Zeichen wie ♥ ★ ✓ ♪ (mit fontTools gegen alle Schriften in `media/fonts` gezählt; keine unserer Schriften hat ♪, japanische oder koreanische Zeichen). Fehlende Zeichen lässt das Spiel weg. Neue Einstellung `chat.chatFont` (Chat → Allgemein): `"game"` (ab Werk) = die Schrift, die das Spiel dem Fenster gab (beim ersten Mal gemerkt, `CH.FontFor`), sonst `ChatFontNormal`; `"ui"` = die eigene wie bisher. Gilt für Text und Eingabezeile. Auch der Messenger (`ui/messenger.lua`, `msgFont`) steht ab Werk auf `"game"` (Rückfrage: „im Whisper wird gefiltert, in der Gruppe nicht“ – Flüstern stehen ab Werk nur im Fenster, das bisher Plex Sans nahm: Kyrillisch ja, Symbole nein); „Schrift des Spiels“ ist jetzt die Schrift von `ChatFontNormal`, nicht `STANDARD_TEXT_FONT`.

### Bekannt
- Ob das die Ursache bei der Spielerin ist, ist nicht bestätigt – zeigt der Chat statt Wörtern Zeichenfolgen wie „%$#@!“, ist es der Filter des Spiels, nicht die Schrift.

## [1.1.11.1] – 2026-12-12

Auktionshaus: Verkaufsliste ohne Doppelte und ohne leere Namen; Scanmeldung zählt Auktionen.

### Behoben
- Verkaufsliste (`ui/auctionsell.lua`, Bild eines Spielers): achtmal „[Genaue Patronen] ×200“ untereinander und eine Zeile „[] ×7“. `AS.BagItems` fasst gleiche Gegenstände zu einer Zeile zusammen (Menge und Wert aller Stapel, Klick legt weiter den ersten Stapel in den Verkauf, Tooltip nennt die Zahl der Stapel). Ein leerer Link (Gegenstand noch nicht im Speicher des Clients) wird über `C_Item.GetItemNameByID` ersetzt, sonst „Gegenstand N lädt …“ mit `RequestLoadItemDataByID` und neuem Aufbau nach `GET_ITEM_INFO_RECEIVED` (`AS.Label`).
- Meldung nach dem Scan (`AP.DoneText`, `ui/auctionprices.lua`): „34.908 Angebote“ las sich wie Stück, während das Auktionshaus bei einem Geschoss 187.334 verfügbare Stück zeigte. Jetzt „N Gegenstände aus M Auktionen“ mit dem Hinweis, dass eine Auktion ein ganzer Stapel ist; die seitenweise Suche liest keine Auktionen und nennt nur die Gegenstände.

## [1.1.11.0] – 2026-12-11

Charakterfenster nach Art von ElvUI; Flugspiel Autorennen; Spieleauswahl 2 × 3; Rahmen bei Debuffs einfärben; Einstimmungen in feinen Schritten mit Übersicht je Charakter.

### Neu
- Charakterfenster (`ui/charilvl.lua`, Schalter `general.slotInfo`, an): Wunsch mit Bild eines anderen Charakterfensters („gerade der Itemlevel – sowas hat ElvUI ja auch“). Neben jedem Platz die Stufe vom Client in der Farbe der Qualität, darunter die Verzauberung aus dem Tooltip des Spiels („Verzaubert: …“, `EN.EnchantText`) oder „ohne Verzauberung“, wenn `ui/enchants.lua` den Platz als fehlend zählt. Unter Name und Stufe die durchschnittliche Gegenstandsstufe (`GetAverageItemLevel`, angelegt, zwei Stellen; „möglich“ mit den Taschen). Keine Antwort/0 = keine Zeile. Verhalten nach ElvUI, eigener Code. Einstellung unter Tooltip & Fenster.
- Flugspiel „Autorennen“ (`ui/flightgames.lua`, `FG.A`, Code `a` in der Bestenliste `WCFG` – sonst nichts Neues nach außen): in Pseudo-3D (Straße mit Horizont und Fluchtpunkt aus Streifen, Kurven, Gegner wachsen aus der Ferne), drei Spuren, Wagen folgt der Maus, Verkehr, Münzen, Ölflecken, Straßenrand bremst, drei Leben, Tempo steigt; „Neues Rennen“ nach dem Totalschaden.
- Spieleauswahl in zwei Reihen à drei Karten (Bild, Name, kurze Zeile, Erklärung im Tooltip); Bestenliste mit den Spielen in zwei Reihen.
- Einstimmungen nach Art von Attune (Wunsch mit dem Addon als Anhang: „wie dieses Addon die Vorbereitungen für die Dungeons und die Voraussetzungen zeigt“; Entscheidung: mit Übersicht je Charakter). Verhalten nachgebaut, eigener Code – Attune steht unter „Copyright … Antoine Desmarets“ ohne Lizenz, nichts daraus übernommen. `AT.Steps` (`ui/attunements.lua`) zerlegt jede Quest der Kette aus `data/questdb.lua` in Stufe, Annehmen, Ziel, Benutzen, Besorgen (mit Fundort), Ruf, Abgeben und den Zugang; Stand je Schritt vom Client (true/false/nil). Endgame → Einstimmungen: Zeile mit „n von m · als Nächstes …“, Gruppe „Beim Leveln“, rechts der Weg als Ablauf (`AT.FlowWidget`: Kasten je Quest, Knoten „ab Stufe“, Klick = Questpfeil). Neu im Bestand (`data/attunements.lua`, `community`, alles aus eigenen Daten belegt): Wässrige Quintessenz (7486, Wohlwollend bei den Hydraxianischen Wasserfürsten), Kanalschlüssel von Dalaran (Allianz 92458, Horde 96984), Scharlachroter Schlüssel (Arkanist Doan). Der Foliant von Dalaran fehlt mit Absicht: nur eine Quelle, und die widerspricht `data/dungeons.lua` (Lyn als seltener Elite).
- Endgame → Je Charakter (`AT.Snapshot`/`AT.Characters`/`AT.Forget`): Stand aller Zugänge je Charakter in `WeintCodex_SavedData.attune.chars` (beim Einloggen, nach Abgaben, Stufenaufstieg, beim Öffnen) – nur lokal, nichts gesendet. Andere Charaktere mit „Stand vom“, entfernbar.
- Rahmen bei Debuffs einfärben (Rückmeldung einer Spielerin: „bei einem Debuff das Spielerfenster komplett eingefärbt – blau bei Magie, grün bei Gift, rot bei Krankheit, lila bei Fluch“): `UIAuras.DispelFill` (`ui/auras.lua`), Technik wie der Bannring – ein Auren-Container des Spiels, dessen Knopf eine Fläche über dem ganzen Rahmen besitzt; das Spiel zeigt sie nur bei passendem Debuff und färbt sie über eine Kurve (`A.FillCurve`, Deckkraft einstellbar, ohne Art durchsichtig). Lua liest keine Aura, deshalb auch im Kampf. Spielerrahmen: `unitframes.player_dispelFill` (aus), `player_dispelFillAll` (jede Art, an), `player_dispelFillAlpha` (40 %). Eigene Gruppenrahmen: `groupframes.dispelFill` (aus), `dispelFillAll` (aus = nur Bannbares, `HARMFUL|RAID`), `dispelFillAlpha`. Alles mit Neuladen. Farben wie Ring und Entfluchen-Felder (`GameColors.dispel*`): Krankheit braun, nicht rot – Rot steht in den Rahmen schon für Aggro und Treffer.

### Bekannt
- Nichts davon im Spiel geprüft. Offen vor allem: ob die Schrift neben den Plätzen über der Figur gut lesbar ist und ob Forever `GetAverageItemLevel` beantwortet (sonst fehlt nur die Zeile); ob der Container des Spiels die Deckkraft der Kurve übernimmt und bei Debuffs ohne Art (Filter `HARMFUL`) wirklich nichts zeichnet; ob die Ziel-NPCs und Fundorte der Questdatenbank für die Zugänge auf Forever stimmen.

## [1.1.10.3] – 2026-12-11

Questpfeil: Ort aus dem Bestand, wenn der Client keinen nennt; Ziel-Balken der Gruppe weicht aus.

### Behoben
- Gruppenrahmen (`ui/groupextra.lua`): Spieler mit Bild eines 10er-Schlachtzugs: „Das Ziel des Ziels überlappt im 10er und mehr“. Der Balken mit dem Ziel jedes Mitspielers stand immer rechts neben dem Rahmen – ab zwei Spalten auf dem Rahmen daneben. Neu `GX.Sides`: an der gemessenen Bildschirmlage aller Rahmen rechts, wenn frei; sonst links, wenn der Bildschirm reicht; sonst (mittlere Spalten) die Zeile „» Zielname“ statt des Balkens. Nur außerhalb des Kampfes neu bestimmt. `/wcui gruppe`: „Ziel-Balken: rechts n, links n, als Zeile im Rahmen n“.
- Spieler (Allianz, Onyxias Hort, Schritt 15 „Das Großdrachenauge“, 6501, erfüllt): „Pfeil zur Quest“ zeigte „Ort unbekannt“, obwohl die Questhilfe auf der Weltkarte Haleh in Winterquell (54,5/51,2) als Abgabe zeigt. Der Pfeil fragte nur den Client (`C_QuestLog.GetNextWaypoint`, `GetQuestsOnMap` auf der eigenen und der Karte der Quest) – für diese Quest nennt er nichts. Neu `QA.OwnQuestLocation` (`ui/questarrow.lua`) über `QH.QuestPlaces`/`QH.EachPlace` (`ui/questhelper.lua`): erfüllt der Abgabe-NPC/-Objekt aus `data/questdb.lua` (`community`), offen die Ziele; die nächste Lage auf dem Kontinent des Spielers, sonst eine auf der eigenen Karte, sonst die erste. Nur wenn der Client nichts nennt; die Navigation des Spiels (Höhe, Zielmarke) gilt dann nicht. Kennt auch der Bestand nichts, bleibt es bei „Ort unbekannt“.

### Bekannt
- Der Pfeil zeigt in Luftlinie auf Haleh (Gipfel von Mazthoril). Den Weg hinauf (in Classic durch die Höhle und eine Rune) kennt WeintCodex nicht; auf Forever nicht geprüft.

## [1.1.10.2] – 2026-12-11

Gesperrte Auren gelten als „weiß nicht“, nicht als „fehlt“; hängender Bosskampf endet.

### Behoben
- Zweiter Prüfbericht des Jägers (1.1.10.1, Gruppe, Blackrocktiefen, **außer Kampf**): „Index: Fehler: GetAuraDataByIndex(): Auras cannot be accessed when secret while tainted by 'WeintCodex'“, ebenso `GetAuraSlots`; `UnitBuff` fehlt. Der Client sperrt die eigenen Auren also auch außerhalb des Kampfes, und `GetPlayerAuraBySpellID` antwortet dann mit `nil` statt einer Sperre – das war die eigentliche Ursache von „Aspekt fehlt“ / „Aura des Volltreffers fehlt“; Ränge (1.1.10.0/1.1.10.1) waren es nicht allein. Neu `R.AurasLocked()` (`ui/reminders.lua`): meldet die Liste „secret“/„geheim“, gibt `R.PlayerAura` `nil` zurück – keine Buff-Erinnerung, solange gesperrt. `/wcui prüfen` nennt „Auren gesperrt: ja“ und die Art der Instanz.

- Bosskämpfe (`ui/bossmod.lua`): Spieler: „Der Bossmod blieb nach dem Kampf (Dagran Thaurissan) weiterhin aktiv, links die Leiste mit den ablaufenden Fähigkeiten. Seitdem war das so mit den Erinnerungen, auch nach einem Reload … nach dem Dungeon war die Erinnerung weg.“ Das Spiel schickte kein `ENCOUNTER_END` und hielt den Kampf bis zum Verlassen der Instanz für laufend – daher auch die Sperre der Auren über den Reload hinweg. Ein Kampf aus `ENCOUNTER_START` endete bisher nur mit `ENCOUNTER_END`. Neu `BM.RegenEnabled`/`BM.EncounterStale`: `BM.STALE_WAIT` (8 s) nach dem Verlassen des Kampfes endet er, wenn niemand der Gruppe mehr kämpft und kein lebender Boss in den Bossrahmen kämpft (Totstellen beendet ihn nicht). Sieg nur mit `BOSS_KILL` oder totem Boss, sonst ohne Ergebnis. `/wcui prüfen` → Bosskämpfe: „Bosskampf laut Spiel“ (`IsEncounterInProgress`), eigener Kampf, Zahl der so beendeten.

### Bekannt
- Solange die Sperre gilt, erinnert WeintCodex an keinen fehlenden Buff (auch nicht an einen wirklich fehlenden). Gemessen: nach einem Bosskampf ohne `ENCOUNTER_END` bis zum Verlassen der Instanz. Die Sperre selbst kommt vom Spiel; WeintCodex kann sie nicht aufheben.

## [1.1.10.1] – 2026-12-11

Aspekt und Aura des Volltreffers: jeder Rang direkt gefragt.

### Behoben
- `/wcui prüfen` eines Jägers (Stufe 60, Gruppe, außer Kampf) nach 1.1.10.0: „Aspekt: nicht gefunden“, „Aura des Volltreffers: nicht gefunden · Ränge 19506,20905,20906,1299346,1299348“, „Eigene Buffs: nicht lesbar“. Die Liste der eigenen Buffs gibt der Client nicht heraus – die Ränge wurden aber nur in dieser Liste gesucht. `R.ScanAura` fragt jetzt zuerst jeden Rang mit `C_UnitAuras.GetPlayerAuraBySpellID` (dazu die Nummer, die der Client für den Namen nennt), erst dann die Liste. `R.OwnAuras` versucht drei Wege (Index, `GetAuraSlots`/`GetAuraDataBySlot`, `UnitBuff`) und merkt den Grund (`R._own.why`).
- Ränge: 1299348 lehrt der Lehrer (Rang 1 der Aura des Volltreffers auf Forever), 1299346 ist das Talent – es heißt im Client genauso. `R.OnlyPrereq`: eine Nummer, die im Lehrerbestand nur als Voraussetzung steht, ist kein Rang; ihre (passive) Aura zählt nirgends, auch nicht über den Namen, und eine Regel, deren Name sich zum Talent auflöst, gilt für die gelehrten Zauber gleichen Namens.
- `/wcui prüfen` → „Erinnerungen: Buffs“ nennt den Weg des Fundes („über Nummer 14322“), den Grund, warum die Liste nicht lesbar ist, und den Weg, über den sie gelesen wurde.

### Nicht im Spiel geprüft
- Dass `GetPlayerAuraBySpellID` für Rang 6/3 antwortet, wo die Liste gesperrt ist, ist eine Erwartung (für Rang 1 antwortete sie mit „nicht da“, also gesperrt war sie nicht).

## [1.1.10.0] – 2026-12-11

Öl und Feuerstein getrennt gemessen, Buffs in höherem Rang erkannt; Karten der Schlachtzüge aus MapUtils.

### Behoben
- Spieler (Hexenmeister): mit Feuerstein auf der Waffe ging die Öl-Erinnerung nach frischem Zauberöl nicht weg, „noch 3 min“. Auf Forever liegt der Feuer-/Zauberstein als Verzauberung der Art *Imbue* (2 h) auf der Waffe, Öle/Wetzsteine als *Temporary* – beide zugleich; das alte `GetWeaponEnchantInfo()` nennt nur die erste je Hand. Neu `R.WeaponEnchants`/`R.WeaponHas` (`ui/reminders.lua`) über `C_Item.GetWeaponEnchantInfo(0|1)` mit `Enum.ItemEnchantType`, je Regel die gewünschte Art (`R.EnchantKind`: Öl → temp, Stein/Schurke/Schamane → imbue). Ohne Art aus dem Client zählt jede Verzauberung wie bisher. Texte je Art. `BT.MainHandEnchant` (`ui/bufftimes.lua`) fragt nach *imbue*; `/wcui prüfen` listet je Hand die Arten.

- Bild eines Jägers: „Aspekt fehlt“ und „Aura des Volltreffers fehlt“, beide Buffs in der Leiste. Gefragt wurde nach Rang 1 (13165, 19506), der Jäger trägt höhere Ränge, und die Abfrage nach dem Namen (`GetAuraDataBySpellName`) fand sie nicht. Neu in `ui/reminders.lua`: `R.Ranks` (alle Ränge aus `data/trainer.lua` – Rangkette, sonst `requiredIds`, verknüpft nur bei gleichem Namen im Client, ein vorausgesetztes Talent zählt nicht) und `R.ScanAura`/`R.OwnAuras` (alle eigenen Buffs nach Index, Treffer über Nummer oder Namen, ohne Unterschied der Groß-/Kleinschreibung; nicht lesbar = alte Antwort). Gilt auch für die Ersatz-Buffs (`R.ALSO`, Namen). `/wcui prüfen` → „Erinnerungen: Buffs“ nennt je Regel Fund, Ränge und die eigenen Buffs mit Nummer.

### Neu
- Wunsch: „dass alles separat gemessen wird“ – Art `stone` („Feuer- oder Zauberstein auf der Waffe“) mit eigener Regel, Vorschlag für Hexenmeister, einmalig für bestehende nachgetragen (`R.SeedStone`).
- Wunsch: „bau die Raidkarten aus MapUtils ein“. `data/raidmaps.lua`, **erzeugt** von `.github/scripts/import_raidmaps.py` aus MapUtils (GPL-3.0, nur Daten: Bildnummern der Kacheln mit Lage, Bosspunkte mit NPC-Nummer; `community`): Hyjal Summit (4 Ebenen) und Barrow Deeps. Neue Ebenenart `place` in `ui/dungeonmap.lua` (frei gesetzte Kacheln, `flip` für 180°). Bosspunkte als `WeintCodex.RaidPins`, getrennt von den Dungeonpunkten; 20 Punkte, Hyjal ohne Time-Lost Battalion (keine NPC-Nummer bekannt). Knopf „Karte öffnen“ auf der Schlachtzugseite (`DM.ShowInstance`).

### Nicht im Spiel geprüft
- Die Arten der Waffenverzauberung stammen aus der Beschreibung der Schnittstelle in NaowhForever, nicht aus einer eigenen Messung. Ob der Client die Kachelnummern der Raidkarten so setzt und ob die Bosspunkte sitzen, ist nicht gesehen.

## [1.1.9.0] – 2026-12-11

Seelenstein-Erinnerung nur mit Heiler in der Gruppe.

### Geändert
- Spieler: „Seelenstein vergeben wird auch in Gruppen ab zwei Personen angezeigt“; Wunsch: nur erinnern, wenn ein Heiler in der Gruppe ist. `R.SoulstoneHit` (`ui/reminders.lua`) verlangt jetzt `R.GroupHealer(units) == true`: Rolle `HEALER` aus `UnitGroupRolesAssigned`, ohne Rolle bei Priester/Druide/Schamane/Paladin der Baum mit den meisten Punkten (Betrachten über die Warteschlange von „Segen verteilen“, `PB.TREE_ROLE`). Unbekannt = keine Erinnerung; die Klasse allein zählt nicht (Vergelter, Schattenpriester).
- `ui/paladinbuffs.lua`: eine unbeantwortete Betrachten-Frage gilt nach 5 s als verloren (`PB.INSPECT_WAIT`) – vorher blieb die Warteschlange stehen, wenn ein anderes Addon dazwischen fragte.

### Nicht im Spiel geprüft
- Ob Forever bei selbst gebildeten Gruppen Rollen vergibt und ob das Betrachten die Talentpunkte der Mitspieler liefert. Ohne beides bleibt die Erinnerung lieber still.

## [1.1.8.0] – 2026-12-11

Seite „Bosse“ wie DBM/BigWigs: jeder Boss, jede Fähigkeit, einzeln einstellbar.

### Neu
- Wunsch: „nach der Bossauswahl eine Auflistung der Fähigkeiten und kann die dann individuell einstellen, so wie bei BigWigs und DBM – Töne, wichtige Meldung, Countdown“. Die Einstellungen je Fähigkeit gab es seit 1.10.13.0, aber nur für selbst gesehene Fähigkeiten selbst gekämpfter Bosse; vor dem ersten Kampf war die Seite leer.
- Auswahl Bereich → Instanz → Boss aus dem ganzen Kompendium (`BM.Catalog`, `BM.BANDS`: Dungeons bis 29 / 30–49 / ab 50, Schlachtzüge, „Weitere – selbst gemessen“; keine Liste über 15 Einträge, `load_test.lua` prüft es). `BM.sel.inst` = `d:<Dungeon>` oder `i:<Name im Client>`; Anzeige mit dem Namen im Client, wo ein gemessener Boss ihn kennt (Mehrheit je Name). Suche über alle Bosse des Kompendiums (deutsch/englisch).
- Fähigkeiten = Gemessenes ∪ Bestand (`BM.CatalogSpells`): neu `data/boss_abilities.lua`, **erzeugt** von `.github/scripts/import_naowh_abilities.py` aus Naowh Forever `Data/Abilities.lua` (MIT, nur Zaubernummern aus den Clienttabellen, `community`) – 247 Dungeonbosse, 905 Fähigkeiten; Schlachtzüge aus `abilities` in `data/raids.lua`; dazu die Zauber aus `boss_timers_*`. Name und Symbol nur vom Client.
- Nie gesehene Fähigkeit = Entwurf (`BM.RecOf`), in `SavedData.bossLearn` erst mit der ersten Einstellung (`BM.Keep`). Tabelle mit Symbol und Kurzform (`BM.Tags`), „~ zuerst nach …“ aus dem Bestand (`BM.CatalogText`), Erklärung mit Herkunft („aus Classic“ / „von Spielern gesammelt“), „Wie vorhergesagt (…)“ unter Ankündigen.
- Vorhersage aus dem Bestand folgt der Einstellung (`BT.Prefs`, `ui/bosstimers.lua`): „aus“ → keine Leiste, Ton vorher/Vorwarnung/Herunterzählen an der „~“-Leiste, große Warnung beim Öffnen des Fensters; eine eigene Lebens-/Energieschwelle ersetzt die Vorhersage.

### Daten (Update_11_12, 11.12.2026)
- `data/raids.lua`: `abilities` aller Raidbosse aus Naowh Forever 1.9.7 (`RaidTools/Data/Raids.lua`, MIT) – neu für Chillhowl, Khalith, Amethrax, Elder Tangleclaw, Bandalar, Time-Lost Battalion, Council of Thorns; neu gefasst für die übrigen (Naowh hat alte Nummern gestrichen, übernommen wie dort). Stimmen mit den Bossdateien von BigWigs_Forever 12.1.2 und DBM-Raids-Forever r840 überein (nur Nummern verglichen). Ohne Liste bleiben Del'lynar Songwood, Ravus and Darlissa, Sonya Darkhallow.
- Bosszeiten **nicht** geändert: DBM-Raids-Forever r840 misst neu Bandalar, Gharalis, Kathris und Old Gloomlurker (1–7 Pulls); `data/boss_timers_logs.lua` hat für alle 20 Kämpfe je Boss und stimmt auf Zehntel überein. Kathris' Seelenfessel hängt am Leben des Bosses, das geheim ist – keine Uhr.
- Eingänge: MapUtils 1.10.33 nennt Barrow Deeps wie bisher (70, 62), Hyjal bei 89, 32 statt 85, 33 (Dungeon Journal 3.0.7 unverändert). Ohne dritte Quelle bleibt die alte Stelle, im Kommentar vermerkt.
- `data/loot.lua` neu erzeugt (AtlasLootClassic 1.6.6): Onyxias Hort (Forever) mit mehr Gegenständen; die Classic-Beute von Onyxia ist aus der Vorlage entfernt und damit auch hier.
- `data/dungeon_journal_ofa.lua` (OneForAll 6.14.0): weitere Vorquests in Questketten. `data/questmissable.lua`: Stand QuestieDB.
- Alle übrigen Importer gegen die neuen Fassungen gelaufen (Naowh 1.9.7, Dungeon Journal 3.0.7, ShortestPathForever 1.58.1, ProfessionMaster 7.3.7, DungeonNav 2.5.1): keine Änderung.

### Nicht geändert
- Ton und große Warnung **beim Wirken** brauchen weiter den offenen Zaubernamen – in Dungeons gibt das Spiel ihn oft nicht heraus. Nicht im Spiel geprüft.

## [1.1.7.0] – 2026-12-11

Flüstern aus dem Messenger: nur Kodes, die der Server annimmt.

### Behoben
- Fehlerbericht (1.1.0.11, Messenger offen, außerhalb des Kampfes): „SendChatMessage(): Invalid escape code in chat message“, *Lua Taint: WeintCodex*, aus `ChatFrameEditBox.lua:306` (Flüstern aus der Chatzeile des Spiels). Ursache, soweit aus dem Stack ablesbar: `MS.Send` sendet direkt in `pcall`; scheitert das (auch an einem ungültigen `|`-Kode), legte `OpenGameReply` denselben Text unverändert als „/w Name …“ in die Chatzeile – dort kam der Fehler beim Enter, WeintCodex zugeschrieben. Zweiter Weg: „/w Name-Realm “ vor bis zu 255 Zeichen Messenger-Text, die Chatzeile kürzt auf 255 und schnitt einen Link am Ende mittendurch. Welcher Text es im gemeldeten Fall war, sagt der Bericht nicht.
- Neu `K.ChatSafe(text, max)` (`ui/kit.lua`): lässt nur `||`, vollständige Links (`|H…|h…|h`, auch in `|cXXXXXXXX…|r`) und `|K…|k` stehen, entfernt Farben ohne Link, `|T`/`|A`-Bilder und `|r`, verdoppelt ein loses `|`; mit `max` (Bytes) wird nur an ganzen Stücken geschnitten (nie in Link, `||` oder UTF-8-Zeichen), bevorzugt an einem Leerzeichen, der Rest kommt zurück.
- Messenger: direktes Senden und `OpenGameReply` (Flüstern und Battle.net) bereinigen und kürzen vorher; was nicht passt, bleibt im Eingabefeld (`MS.Leftover`, Hinweis im Chat). Nach einem gescheiterten Direktsenden geht die ganze bereinigte Nachricht in die Chatzeile, gekürzt nur an ganzen Stücken.
- Danke-Flüstern (`ui/thanks.lua`): eigener Text ebenso bereinigt und gekürzt.
- `load_test.lua`: Kodes, Kürzen an Links und UTF-8, direktes Senden, Rest im Feld, Rückfall in die Chatzeile.

## [1.1.6.0] – 2026-12-11

Enter nach einer Flüster-Antwort gehört wieder dem Chat.

### Geändert
- Messenger (`ui/messenger.lua`): „Enter öffnet nach dem Senden wieder das Gespräch“ (1.0.7.18, `MS.OnEnterKey`, bis `MS.ENTER_FOR` = 600 s) ist jetzt der Schalter `msgEnterBack`, **ab Werk aus**. Rückmeldung vieler Spieler über den Besitzer: nach der Antwort auf ein Flüstern landete das nächste Enter wieder im Flüstern statt in der Chatzeile für Gruppe/Gilde. Aus: `OnEnterKey` vergisst das Gespräch und lässt Enter beim Spiel. Schalter auf der Seite „Flüstern“ unter „Nach dem Senden weiterschreiben“, nur mit „Direkt aus dem Fenster senden“. `load_test.lua`: aus bleibt Enter beim Spiel, an wie bisher.

## [1.1.5.0] – 2026-12-11

Stille Kanäle hinter die Kanäle des Spiels; Endgame erst auf der Höchststufe.

### Geändert
- Navigation „Endgame“ erst ab der Höchststufe (Wunsch des Besitzers: ein Spieler auf Stufe 55 hielt den Fahrplan – Untere Schwarzfelsspitze – für seinen nächsten Schritt). `Navigation.LEVEL_GATE`/`LevelOpen`/`ApplyLevelGate` in `core/navigation.lua`: Stufe aus `UnitLevel` (beim Aufstieg aus `PLAYER_LEVEL_UP`), Höchststufe `Fireworks.MaxLevel` (sonst 60), unbekannte Stufe = offen. Eintrag bleibt stehen, gedimmt und mit Schloss (`btn._lock`, eigenes Bild `media/icons/nav_lock.tga` aus `.github/scripts/make_nav_lock.py`) und Tooltip, `SwitchTo` zeigt `ShowLevelLock` (Sperrkarte ohne Zugriffsprofil, `EnsureLockFrame` mit `ShowAccessLock` geteilt); gilt für Klick, `/wc endgame`, Suche und jeden `GoToTab`. Unabhängig von `Access.Apply`. `load_test.lua`: 55 gesperrt, 59 + Aufstieg auf 60 offen, unbekannt offen.

### Behoben
- Kanalnummern: `WCBossmod` (Bosskämpfe teilen) und `FGLayers` (Auktionspreise anderer Addons) standen beim Einloggen vor Allgemein (Bild des Spielers: „1.FGLayers, 2.WCBossmod, 3.Allgemein“), /1 war dann nicht mehr Allgemein. Neu `ui/hiddenchannels.lua`: `HC.Register` je stillem Kanal, `HC.Tidy` schiebt je Runde einen falsch stehenden Kanal über `C_ChatInfo.SwapChatChannelsByChannelIndex` ans Ende (Verhalten wie MapUtils und OneForAll, eigener Code), 2 s nach `PLAYER_ENTERING_WORLD`, Beitritt, `CHANNEL_UI_UPDATE`/`CHAT_MSG_CHANNEL_NOTICE`; nie im Kampf (danach nachgeholt); bleibt ein Tausch ohne Wirkung, hört es für die Sitzung auf; höchstens 12 Runden. Zeile in `/wcui prüfen` → Bosskämpfe. `load_test.lua` stellt die Liste aus dem Bild nach.

## [1.1.4.0] – 2026-12-11

Eingänge der Schlachtzüge auf der Weltkarte.

### Neu
- `ui/mapentrances.lua`: Schlachtzüge als eigene Stellen (`spot.raid`, Schlüssel `r:`), dasselbe Symbol wie die Dungeons, entsättigt und in `C.green` (`ME.Tint`, bei jedem Stellen gesetzt). Tooltip „Schlachtzug · N Spieler“ ohne Stufe; Klick `RaidPages.Select` + Reiter „raids“, Rechtsklick Questpfeil. Wunsch des Spielers: „dasselbe Symbol wie für die Dungeons, allerdings in grün“.
- `data/raids.lua`: `entrances` je Schlachtzug, `community`. Onyxias Hort 1445 / 52.6, 76.8 (Dungeon Journal 3.0.5, MapUtils 1.10.26 und OneForAll 6.13.0 übereinstimmend; Lage aus Classic). Barrow Deeps 2482 / 70, 62 und Hyjal Summit 2482 / 85, 33 nur aus Dungeon Journal 3.0.5 (runde Werte, eher ungefähr; OneForAll bestätigt nur die Zone Mount Hyjal).
- Kontinentkarte: Instanzsymbole lassen den Klick zur Karte durch (`ME.Clickable`, `SetMouseClickEnabled(false)`, Tooltip bleibt; ohne die Funktion ganz taub), Tooltip dort ohne Klick-Hinweise. Wunsch des Spielers: kleine Zonen ließen sich nicht anwählen, der Klick öffnete den Codex statt in die Zone zu zoomen.
- `load_test.lua`: Karte – drei Schlachtzugsstellen, nie mit Dungeons zusammengefasst, grün nur am Schlachtzug (auch nach Wiederverwendung der Nadel), Tooltip mit Größe, Klick auf die Schlachtzugseite; Kalimdor 15 Symbole, Bestand 34 an 32 Stellen.

## [1.1.3.0] – 2026-12-10

Bosszeiten aus Kampfaufzeichnungen (Warcraft Logs Forever) für Raids und Dungeons.

### Neu
- `data/boss_timers_logs.lua` **erzeugt** von `.github/scripts/import_wcl_timers.py` aus öffentlichen Berichten von Warcraft Logs Forever (API v2, nur Zahlen: Encounter, Zauber, Zeitpunkte; `community`). 17 der 22 Raidkämpfe; von 264 Dungeonbossen 205 mit Zeiten und 21 gemessen ohne feste Zeit (`{ n = Kämpfe }`), jede Instanz mit mindestens drei Bossen. Raids über die Siege der Ranglisten, Dungeons über `dungeonPulls` der Berichte, gefunden über die Zone, die zuletzt hochgeladenen Berichte von 600 Spielern und Besitzer/Gilden (656 Berichte). Bosse ohne Encounter-Nummer über ihre NPC-Nummer (Beginn des Abschnitts bis Tod).
- `data/boss_ids_logs.lua` **erzeugt** vom selben Import: Encounter-Nummern, die `boss_ids_nf` nicht kennt, über die NPC-Nummer eines Codex-Bosses (≥ 3 Siege, ≥ 80 %): 230 Ring of Law, 243 The Seven, 548 The Lost Dwarves, 2791 Watchman Doomgrip, 2797 Fras Siabi. `modules/bossid.lua` liest sie nach dem Bestand, lernt nie darüber.
- `BTM.NoClock`, `/wcui bosse`: „gemessen ohne feste Zeit“ getrennt gezählt und je Kampf genannt; solche Bosse verlieren die Uhr aus Classic, Lebensschwellen bleiben. Erster Einsatz p10–p90 (unter 5 Kämpfen min–max), Wiederholung nur wenn eng, Begleitzauber entfernt, höchstens 6 Zauber je Boss; Raideinträge `sync = false`.
- `ui/bosstimers.lua` (`BTM.Of`): von Hand vor gemessen vor Classic; Lebensschwellen aus Classic bleiben, auch statt einer gemessenen Zeit desselben Zaubers (`BTM.merged`). `BTM.Count` zählt Hand und Messung zusammen.
- `data/raids.lua`: Encounter 3485 (Ravus and Darlissa), 3487 (Del'lynar Songwood), 3489 (Khalith the Dreadspinner) aus den Ranglisten.
- `load_test.lua`: Block „Bosszeiten: gemessen aus Kampfaufzeichnungen“ (Schlüssel = Codex-Boss, heile Fenster, Raid `sync = false`, Vorrang, Lebensschwellen); Classic- und Raidtest laufen ohne Messdaten.

### Geändert
- Auktionspreise für alle frischer: `ahAutoScan` (ab Werk an) scannt beim Öffnen über den Vollscan, wenn der eigene oder der von der Gilde empfangene Stand älter als 30 min ist (`AP.AutoScan`); Vollscans anderer Addons werden mitgelesen (`AP.Capture`, `AP.HookClient`) und zählen für die 15 Minuten. Beides geht wie ein eigener Scan an die Gilde. Kein neuer Weg nach draußen.

### Behoben
- Auktionshaus-Scan (`ui/auctionprices.lua`, Verhalten nach Naowh Forever und OneForAll, kein Code): Vollscan wartet 60 statt 35 s (`AP.REPLICATE_WAIT`), eine späte Antwort wird bis `AP.LATE` = 180 s noch gelesen (auch mitten in der Suche oder beim nächsten Öffnen). Schweigen sperrte den Vollscan drei Tage – jetzt erst nach drei Mal hintereinander einen Tag (`store.silent`, `AP.SILENT_PAUSE`). Eine andere Suche während der seitenweisen Suche (Haken an `SendBrowseQuery`/`SearchForFavorites`/`SearchForItemKeys`) und `AUCTION_HOUSE_BROWSE_FAILURE` beenden sie als unvollständig – vorher konnte `HasFullBrowseResults` der fremden Suche den Scan als vollständig ablegen und alles andere als „nicht mehr im Angebot“ zeigen. Suche: alle Qualitäten, Preis dann Name; `AP.STALL` 30 statt 15 s.
- Bücher der Bibliothek (`data/books.lua`, `.github/scripts/import_foreverguide.py`): Abgleich mit Naowh Forever 1.9.4. Die letzte Belohnung (Quest 84394, beim Magierlehrer) verlangt 35 Bücher, nicht 30 (Naowh-README: Kommentare auf Wowhead Forever zu 84394, 28.11.2026, „exactly 35 hand-ins“; weiter `community`, von Spielern berichtet). Schlüssel `library30` → `library35`. 79092 Theocritus, 79093 Rumi, 79094 Ta'zo, 79095 Apothecary's Primer nehmen beide Bibliothekare an (Wowhead Forever, 07.11./24.11.2026; ForeverGuide führt sie je einer Fraktion) – `NF_LIBRARY_SIDE` im Importer. Je Fraktion jetzt 37 Bücher (vorher 35 – die 35er hieß damit faktisch „alle“). Die zwei Bücher, die es auf Forever nicht gibt (79953, 81951), standen nie im Bestand. `load_test.lua` prüft 35, 37 je Fraktion und die vier Bücher.
- Wildtierkunde (`modules/beasts.lua`): die Suche verlor nach jedem Buchstaben den Fokus – `BL.Draw` versteckte die eigene Seite beim Neuzeichnen (wie 1.0.16.8 bei den Berufen). Die Seite bleibt jetzt stehen, ein Fokus kommt sicher zurück; `load_test.lua` prüft es.

### Offen
- Ohne Messung: Ravus and Darlissa, Del'lynar Songwood, Sonya Darkhallow (keine Siege in den Ranglisten); The Restoration of Ala'ro, The Wild King (keine feste Zeit). Dungeons ohne alles: Lyn the Ignored, Mana Wraith, Deathless Marrow, Gill, Pyromancer Braxton, Umbra, Highland Horror, Lordaeron Captain, Mograine, Bruegal, Deviate Faerie Dragon. Encounter 3055 (Kormok) und 3478 („Deathless Guardian“) keinem Codex-Boss zuzuordnen.
- Fenster aus 3–4 Kämpfen (Ruins of Lordaeron, Shadowfang Keep, City of Dalaran, Wailing Caverns) sind dünn belegt. Nichts davon im Spiel geprüft.

## [1.1.2.0] – 2026-12-10

Update_10_12: alle Addons des Drafts durchgesehen.

### Neu
- Schlachtzüge live (seit 09.12.2026): `S.LIVE_RAIDS` (`data/sources.lua`, `community`, Live-Client 1.60.1.71309) ersetzt den Beta-Client als Quelle aller drei Listen. Je Boss `npc`, `encounter` (fehlt = ungemessen), `abilities`, `was` (Beta-Name); je Schlachtzug `instance` und `lootKey`. Umbenannt (Kennung bleibt): Chillhowl, The Restoration of Ala'ro, Sylvestris Dusksong, Priestess of the Eclipse. Onyxias Hort: Onyxia (Encounter 1084, NPC 10184). Herkunft (nur Betreuer): Naowh Forever 1.9.4 RaidTools (MIT); DBM-Raids-Vanilla r839 nur Nummern (Encounter 3483, Zauber dreier Kämpfe). Reihenfolge weiter aus der Beta – keine bessere Quelle.
- `data_test.lua`: Raidquelle darf `community` sein; Vorbehalt-Etikett nicht mehr an „Beta“ gebunden.
- Bot-Notizen unter dem Beta-Namen gelten für den Live-Namen (`data/roles.lua`, `Entry`), der neue gewinnt. Bossseite: „Früher: …“, Fähigkeiten (Namen vom Client, höchstens 8), Beute (höchstens 16, Namen vom Client).
- `modules/bossid.lua`: Raidbosse über Encounter, NPC, Instanz und Namen (auch `was`); Einträge mit `raid = true`, bekannte Raid-Encounter werden nicht gelernt. `BM.LooksLikeBoss`: Raidboss = Stufe −1.
- `data/boss_timers_live.lua` (von Hand, nur Zahlen, `community`): Chillhowl, Well of Sorrow, Ancient of Decay. `ui/bosstimers.lua`: Live vor Classic, Formen `"after"`, `"seq"`, `sync` (`"channel"`/`false`), `BTM.Cast(id, channel)`; `/wcui bosse` zählt Live und Classic getrennt.
- Fenster beim Anvisieren: Fähigkeiten der Raidbosse (`RaidData.Abilities`).
- `data/loot.lua` neu erzeugt (AtlasLootClassic 1.6.5): Bereiche „Hyjal Summit“, „Barrow Deeps“, „Onyxias Hort (Forever)“ mit Beute für elf Bosse.
- `data/professions_wt.lua` **erzeugt** von `.github/scripts/import_wt_recipesources.py` (+ `wt_rs_dump.lua`) aus „What's Training? – Recipe Sources“ 12.0.0 (Camelot, MIT, nur Daten): Herkunft für 54 Rezepte ohne Naowh-Herkunft; `PRO.NFSources` hängt sie an.

### Geändert
- Spielertexte zu Raids (Raidseite, Einstellungen „Über“, Tour): „von Spielern gesammelt“ statt „aus dem Beta-Client“, Onyxias Hort nicht mehr leer.
- Neu erzeugt: `data/questdb.lua` (QuestieDB 1.1.13), `data/questmissable.lua`, `data/nav/*` (ShortestPathForever 1.57.1), `data/boss_ids_nf.lua` (Isalien, Mor Grayhoof), `data/dungeon_journal_nf.lua` (Stand 9 Dec 2026). `questie_blacklist.lua`: neue Abfrage `IsInvasionActiveForCurrentFlavor` (Forever: keine).
- Unverändert nach Vergleich alt/neu: Berufe (Naowh), Rezeptquellen (QuestieDB), OneForAll 6.13, MapUtils 1.10.26, Naowh QoL/Combat/Training.

### Nicht übernommen
- DBM/BigWigs: Code, Texte, Töne (All Rights Reserved); Onyxias Zeiten (nur mit Kampflog gültig). ProfessionMaster, DungeonNav (All Rights Reserved), ForeverDungeonJournal (keine Lizenz). Quest Item Cleaner fehlt im Draft – `data/questitems.lua` bleibt.

## [1.1.1.0] – 2026-12-10

### Neu
- Bosse erkennen an einer Stelle: `modules/bossid.lua` (`WeintCodex.BossID`). Reihenfolge: Encounter-Nummer (`ENCOUNTER_START`, Bestand oder gelernt) → NPC-Nummer aus dem GUID → Name, nur unter den Bossen der Instanz (Instanznummer = 8. Wert von `GetInstanceInfo`), ohne bekannte Instanz nur ein eindeutiger Name. Genutzt von Bosskämpfen (`BM.CodexBoss`, `BM.BossIndex`, `BM.IsFightUnit`, `BM.EncounterStart`), Plaketten (`NP.IsBossNpc`/`NP.IsBossName`) und Bossfenster (`BT.BossName`).
- `data/boss_ids_nf.lua` **erzeugt** von `.github/scripts/import_naowh_bossids.py` (Naowh Forever Dungeon Journal 1.2.33, Clienttabellen Build 1.60.1.71309, Art `community`): 283 NPC-Nummern (19 als Teil eines Kampfes), 246 Encounter-Nummern, 28 Instanzen, deutsche Clientnamen. Die Sieben, Wache Grimmgriff, Blutdiener, Jarien & Sothos, Fras Siabi, Verek und Gyth aus Classic von Hand im Skript (`EXTRA_PARTS`).
- Gelernte Encounter-Nummern (`SavedData.bossEnc`): nur Nummern, die der Bestand nicht kennt, und nur, wenn Name in der Instanz und Bossrahmen/Kampf denselben Boss sagen.
- `/wcui bosse` (`BM.Report`, `BID.Probe`): Instanznummer → Dungeon, Bestand, letzter `ENCOUNTER_START` mit Weg der Zuordnung, je Einheit GUID/Name offen oder geheim, NPC, Stufe, Einstufung, `UnitIsBossMob`.

- Vorhersage aus den Kampfskripten (`ui/bosstimers.lua`, `data/boss_timers_classic.lua` **erzeugt** von `.github/scripts/import_classic_timers.py` aus ACID für CMaNGOS-Classic, GPL, nur Daten, Art `classic`): je Boss erster Einsatz und Wiederholung als Fenster (früh–spät), Lebensschwellen über `BM.watch`. Gegenprobe mit den Fähigkeiten je NPC aus den Clienttabellen (Naowh Forever): nur Zauber, die der Boss in Forever noch hat (47 verworfen). 158 von 264 Bossen, die neuen Forever-Dungeons und Bosse mit eigenem Skript (Thaurissan, Thermaplugg u. a.) nicht. Leiste „~“ bis zum frühesten Einsatz, dann „jederzeit“ bis zum spätesten; ein Zauber des Bosses – auch mit geheimem Namen – verankert neu, wenn genau ein Fenster offen ist (`BTM.Cast`), sonst wird nichts geraten. Eigene Messung geht vor. `/wcui bosse` zählt Zuordnungen.
- Bossfenster je Boss abschaltbar (Kompendium, Bossseite: „Fenster beim Anvisieren dieses Bosses“, `SavedData.bossTargetOff`); der Schalter für alle bleibt unter Verweise & Seiten. Das X schließt nur, bis der Boss wieder ins Ziel kommt (vorher galt es für diesen Gegner dauerhaft).
- Gestaltungsmodus übersichtlicher (Spieler: „man erkennt nicht, wo man was hat … man bekommt meist einen anderen Balken an die Maus“): Liste „Rahmen“ links nach Themen (Einheiten, Bosse & Gruppe, Eigener Kampf, Unterwegs & Info, Leisten & Menüs, Weitere – `E.CATEGORIES`); ein Thema zeigt nur dessen Flächen (`K.SetMoverFilter`), ein Klick auf einen Rahmen wählt genau ihn. Kleinere Flächen liegen über größeren (`K.StackMovers`), der angewählte ganz oben, die anderen treten zurück. Mausrad wechselt zwischen Rahmen unter dem Zeiger (`K.CycleMover`), Ziehen nimmt den angewählten, wenn er unter dem Zeiger liegt (`K.DragTarget`). Namen klein oben links, nur wo sie passen, sonst beim Zeigen.
- Meldungen des Spiels verschieben (`ui/alertmove.lua`, `/wcui meldungen`): ziehbarer Platzhalter für `AlertFrame` (Beute „Ihr habt erhalten“, Erfolge), Rechtsklick zurück, `SavedData.alertPos`, nie im Kampf, nach `AlertFrame:UpdateAnchors` erneut gesetzt.

### Behoben
- In Instanzen gibt der Client Name und GUID der Gegner oft geheim heraus (gemessen 1.0.17.6, Targorr) – Erkennung über Nummer und Namen ging dort ins Leere, und `ENCOUNTER_START` ordnete die Nummer keinem Boss zu. Jetzt zuerst die Nummer.
- Kämpfe aus mehreren Gegnern: Sieg erst beim Tod des Hauptgegners; ohne Hauptgegner (die Sieben, Ring des Gesetzes) erst, wenn alle gesehenen tot sind (`fight.seen`).
- `BM.CodexEngage` nur noch, wenn der Spieler selbst kämpft – sonst begann ein Kampf, dessen Ende (`PLAYER_REGEN_ENABLED`) nie kam.
- Kampfname bei geheimem Namen: der Name des Bosses statt keinem.
- Plaketten: Bossrahmen (`UnitIsUnit` mit `boss1–5`) und `UnitIsBossMob` (auf Forever ungemessen) zählen als Boss.
- Fenster beim Anvisieren eines Bosses (Spieler: „kein PopUp, wenn man einen Boss anvisiert“): bei geheimem Namen/GUID zusätzlich `BT.FromGame` – Ziel im Bossrahmen eines Kampfes mit bekannter Encounter-Nummer, oder `UnitIsBossMob` und genau ein Boss der Instanz passt zur Stufe (mehrere → keiner). Beim `ENCOUNTER_START` öffnet `BT.OnEncounter` das Fenster, wenn der Boss im Ziel steht. `/wcui bosse` sagt, warum das Fenster kam oder nicht (`BT.last`).
- Bossfenster nach einem Neustart des Dungeons (Spieler: „nach dem Reset kam es bei Hamhock nicht mehr“): `ENCOUNTER_START` öffnet das Fenster jetzt immer über die Encounter-Nummer und hebt ein früheres Schließen per X auf; ein Add im Ziel schließt es im Kampf nicht.
- Bossfenster vor dem Pull über die Lage: Stufe nur noch genau (Hamhock: 3 Kandidaten), 45 m statt 30 m (Targorr aus Jägerreichweite), 12 s Suche; `/wcui bosse` sagt, ob eine eigene Lage vorlag und wie weit der nächste passende Boss lag (`BT.LageText`). Gemessen 1.1.1.0: `UnitIsBossMob` gibt es, sagt bei Targorr und Hamhock aber „nein“.
- Zeitleiste blieb leer („Noch nichts angekündigt“): GUID und Name des Bosses sind in Instanzen geheim, alte Dungeons haben keine Bossrahmen – Zauber des Bosses zählten nie als seine, gelernt wurde nichts. `BM.LooksLikeBoss`: ohne Nummer zählt eine Einheit als Boss des Kampfes, wenn `UnitIsBossMob` es sagt oder sie angreifbar, Elite und genau auf der Stufe des Bosses ist (`J.BOSS_LEVEL`). Preis: Begleiter derselben Stufe zählen mit. Gemessen im Verlies: Name und Zeit der Bosszauber kommen geheim – gelernt wird dort trotzdem nichts, bis das Spiel sie offen gibt. `/wcui bosse` zählt gesehene Zauber, solche ohne offene Zeit und ohne offenen Namen.

## [1.1.0.11] – 2026-12-10

### Geändert
- Dungeonkarte: „Wo bin ich?“ auch mit `dungeonPos` an (nicht bei ruhender Lage, nie im Kampf). Dann `DP.Stop()` und neuer Beginn, der Lageplan folgt wieder der eigenen Ebene (`MM.manual = false`).

## [1.1.0.10] – 2026-12-09

### Neu
- Dungeonkarte: Knopf „Wo bin ich?“ (`DM.WhereAmI`, `DM.ASK_TIME` = 10 s, Halter `ask` in `ui/dungeonpos.lua`) – nur in der eigenen Instanz, nur mit „Eigene Lage“ aus, nie im Kampf; dieselbe Abschirmung und derselbe Wächter wie die laufende Messung.

## [1.1.0.9] – 2026-12-09

### Neu
- `/wcui segen` (`PB.Report`): je Gruppenmitglied Soll-Segen, Erkennung (`PB.Remaining`) und alle hilfreichen Auren mit Name und Nummer – zur Messung, warum Segen der Weisheit als fehlend galt.

### Behoben
- Eigene Lage auf der Dungeonkarte verunreinigte die Weltkarte (Fehlerbericht Tempel, 1.1.0.8: 1587 stille Aufrufe, `mapID` von WeintCodex, im Kampf `SetPassThroughButtons`/`SetPropagateMouseClicks` blockiert). `K.QuietMap` schaltete nur Welt- und Schlachtfeldkarte stumm; das Spiel verteilt die Meldungen aber sofort an jeden Hörer (Questlog, Navigation, EventRegistry …), deren Code dann als Addon-Code in die Karte schreibt. Jetzt außerhalb des Kampfes alle Hörer über `GetFramesRegisteredForEvent`.
- Wächter (`DP.halted`): wird die Karte trotzdem verunreinigt oder war sie es schon, ruht die Messung bis zum Neuladen; Hinweis und Knopf „Neu laden“ auf der Karte, Zeile im Taint-Bericht.

## [1.1.0.8] – 2026-12-09

### Geändert
- Ruhe und Kampf: ein Ziel holt immer zurück, auch mit `presenceCombatOnly`; der Schalter heißt „Leben und Zauber egal“.

### Neu
- Ruhe und Kampf: Regler für Chat (`fade_chat`), Minikarte (`fade_minimap`), Questliste (`fade_quests`), Buffs & Debuffs (`fade_buffs`), ab Werk 100 % (`P.EXTRAS`).
- `/wcui rahmen`: „Gerade keine Ruhe: …“ (`P.Reason`).

## [1.1.0.7] – 2026-12-09

### Behoben
- Segen verteilen: Auren werden zuerst an der Zaubernummer erkannt (`PB.IdKey`: alle Ränge und große Segen), dann am Namen, auch als Teil. Segen der Weisheit galt vorher bei Spielern, die ihn hatten, als fehlend. Ursache im Spiel nicht gemessen; vermutlich weicht die Aura in Nummer/Name vom Zauber ab.
- Ruhe und Kampf: jedes Ereignis (Lebens-Tick, Zauberbeginn) startete die Nachlaufzeit neu – wer regenerierte, kam nie in die Ruhe. Jetzt läuft ein Weg in die Ruhe zu Ende. Einstellungen bestimmen den Zustand sofort neu (`P.Evaluate(true)`), ein verlorenes OnLeave hält kein Element mehr dauerhaft sichtbar (`P.ClearStaleHover`).

## [1.1.0.6] – 2026-12-09

### Behoben
- Plaketten, Tank: Gegner, die den Spieler anvisieren (`NP.TargetsMe`), gelten als gehalten – Farbe `tankAggro`, nie `dpsAggro`. Vorher wurden mit „Bedrohungsfarben“ alle Gegner außer dem Ziel rot, weil die Abfrage über `nameplateN` nicht verlässlich antwortet.
- Einstellung „Wer die Aggro hat“ → eigener Abschnitt „Name unter der Plakette“, Optionen „Nur bei Fehlern (nicht beim Tank)“/„Immer“/„Nie“, Erklärung im Abschnittstext (die Beschreibung am Auswahlfeld wurde nicht gezeigt).

### Neu
- Tempel von Atal'Hakkar: Reihenfolge der Statuen (S, N, SW, SO, NW, NO; Wowhead/Icy Veins/wow.gg) im Kompendium bei Atal'alarion und nummeriert auf der Dungeonkarte (`data/dungeonmarks.lua`, Lage nach Himmelsrichtung, nicht gemessen).

## [1.1.0.5] – 2026-12-09

### Daten (Update_09_12)
- Neu eingelesen: NaowhForever 1.9.2, OneForAll 6.12.0, Questie 12.19.0 / QuestieDB 1.1.12, AtlasLootClassic 1.6.4, MapUtils 1.10.21, QuestItemCleanerForever 0.5.9. Geändert: `questdb`, `dungeon_questgivers`, `dungeon_journal_ofa`, `boss_npcs_ofa`, `dungeonroutes`, `loot`, `questitems`, `questmissable`, `reprewards`.
- `questie_blacklist.lua`: `ContentPhases.BlacklistForeverQuestsByPhase` (neu in Questie 12.19) wird bewusst nicht angewandt – Raid-/Einstimmungsquests (MC/BWL/ZG/AQ/Naxx) bleiben im Bestand.
- Nicht übernommen: `professions_nf.lua`/`recipe_sources.lua` bleiben auf dem alten Stand – ohne Crafter's Journal (nicht im Archiv) fielen die abgeglichenen Rezepte und Korrekturen weg. AtlasBIStooltips und QuestieTrace nicht gelesen.
- Folgen der Quellen: OneForAll führt Die Sieben nur noch unter einer NPC-Nummer (9039) und Quest 7581 nicht mehr; Handwerksverfügungen sind seit dem Hotfix vom 08.12. einmalig (Questie folgt dem). Tests angepasst.

## [1.1.0.4] – 2026-12-09

### Neu
- Wochenquests: `SavedData.weekDone[Charakter][Quest]` = Ende der Woche der Abgabe (`QUEST_TURNED_IN`, sonst beim ersten Sehen als erledigt); ist sie vorbei, Stand `new` – „Neue ID – wieder annehmbar (seit …)“, auch wenn der Client noch „erledigt“ meldet. Übersicht stellt sie als ersten Schritt vor den Fahrplan (`EG.RenewedWeeklies`).
- Wochenquests: Art (`kind` PvE/PvP in `data/weeklies.lua`), Ziel und Dungeons der Quest dieser Woche in der Zeile (`EG.WeekTodo`/`EG.WeekDungeons`), Art auch rechts.
- `WeintCodex.Pulse(btn, on)`: Schein im Akzent, Animation des Spiels; an für den ersten Schritt der Übersicht, wenn er dringend ist, und für „Pfeil zum Geber“ bei neuer ID. Abschaltbar über `SavedData.noPulse`.
- Erstes Öffnen nach dem Einloggen: Übersicht (`WeintCodex.OpenLast`); in der Sitzung bleibt die Seite stehen.

### Behoben
- Taschen: „Sortieren“/„Schlüssel“ als gefüllte Knöpfe; Messenger: „Verlauf“, „Markieren“, Einladen/Freund/Ignorieren mit Fläche – auf „Transparent“ vorher kaum zu sehen.

## [1.1.0.3] – 2026-12-09

### Behoben
- Willkommens-Assistent: ein Charakter, den WeintCodex schon kennt (eigene Einstellungen in `ui.chars`, Profil, Bestand oder über Stufe 1), gilt als gefragt (`WL.KnownBefore`). Anlass: neuer Charakter ohne Realm bekam erst mit 1.1.0.1 einen Schlüssel und sah danach den Assistenten, obwohl er schon eingerichtet war.

### Neu
- Schnellstart: Vorschaubild beim Zeigen auf eine Stufe (`O.LevelPreview`, Bilder aus `media/welcome`); für „Ausgewogen“ ein eigenes Bild `balanced` (Rahmen des Spiels mit Questpfeil, Schadensanzeige, Erinnerung).
- Dungeonseite: Reiter als `CreateSegmentedControl{ prominent, fillWidth }` – gleich breite, gefüllte Felder über die ganze Breite, Wahl hell mit Akzentstrich unten; Höhe unverändert (Seite ist mit 716 px voll); `bar:Refit` lässt rechts Platz für die Herkunft.
- `CreateButton`: Breite mindestens aus der Zeichenzahl geschätzt – `GetStringWidth` ist beim Bauen oft 0 („Zum Endgame“ ragte links heraus).
- Messenger (`ui/messenger.lua`): Gespräch auf deckender Fläche mit Akzentlinie, Tagestrenner (`MS.DaySep`, nur wenn das Gespräch über heute hinausreicht), Kopf mit Klasse/Volk (`GetPlayerInfoByGUID`) und Gilde/Gruppe (`MS.Relation`, Gildenliste bei `GUILD_ROSTER_UPDATE` außerhalb des Kampfes); Liste: Ungelesen als Kreis, Marke Gilde/Gruppe/angeheftet, Alt+Klick heftet an (`c.pinned`, gespeichert); Schnellaktionen Einladen/Freund/Ignorieren (`C_PartyInfo.InviteUnit`, `C_FriendList`) unten rechts, nicht für Battle.net.
- Schadensanzeige: Zeitraum als Liste (`Win:SessionMenu`, `DM.SessionItems`: Aktuell, Gesamt, frühere Kämpfe mit Name und Dauer), Mausrad blättert; Leeren erst beim zweiten Klick binnen 3 s (`DM.ArmReset`); Schalter „Neue Instanz: Messungen leeren“ (`autoReset`, aus; nie nach /reload, nicht bei Rückkehr in dieselbe Instanz); Bestwert je Charakter und Gegnername (`SavedData.dmBest`, Schaden/Heilung pro Sekunde, nur offene Zahlen nach dem Kampf, ab 15 s) und Kampf davor im Tooltip der eigenen Zeile (`bestCompare`); Akzentlinie unter der Kopfzeile, eigene Zeile heller hinterlegt.

## [1.1.0.2] – 2026-12-08

### Behoben
- Abfahrtszeiten: `RT.Anchor` nimmt den Fahrplan nach der Uhr des Servers (`RT.ClockAnchor`, `data/transport_times.lua`) vor eigener oder geteilter Messung – so rechnen auch Azeroth Tripview, OneForAll und DockWatch. Der Umlauf einer Linie mit Fahrplan kommt aus dem Fahrplan (`tt.p`), nicht aus `data/travel.lua` (bis 0,5 s je Umlauf daneben, nach zwei Stunden eine Viertelminute). Messung nur noch für Linien ohne Fahrplan.
- Questpfeil: Abfahrt als fester Zeitpunkt (`hop.departAt`). Wurde die Route beim Weiterlaufen behalten (`RT.StillGood`), setzte der Planer ihre Zeitmarke neu und die Zeit unter dem Pfeil blieb stehen – Pfeil 3:46, Karte 2:36.

## [1.1.0.1] – 2026-12-08

### Behoben
- Realm für neue Charaktere: Nennt der Client keinen Realm (seit Build 71037) und ist für den Namen nichts gemerkt, gilt der Realm des Kontos, wenn alle gespeicherten Charaktere auf genau einem Realm stehen (`Names.Realm`, Schritt 4; wird in `lastRealm` gemerkt). Mehrere Realms: weiter nicht raten. Vorher hatte ein neuer Charakter keinen Schlüssel, `K.CharState()` blieb nil, der Abklingzeitmanager meldete „kein Speicher für diesen Charakter“ und nichts ließ sich verschieben.

## [1.1.0.0] – 2026-12-08

Sammelfassung aller Änderungen seit 1.0.17.6: neues gemeinsames Einstellungsfenster, neue Navigation, einheitliche Dungeonseiten mit Karte, alle 265 Bossbilder, Stufe-60-Übersicht, Abklingzeitmanager und viele Korrekturen.

### Aus 1.0.30.2

#### Geändert
- Abklingzeitmanager: `OC.Place` liefert den Grund eines Fehlschlags; `ST.PlaceSay` (Ziehen und Auswahl „Steht in Reihe“) prüft danach, ob die Reihe gelesen wird, meldet sonst im Chat und zeichnet die Bühne sofort neu. Im Spiel bewegte sich nichts, im Test schon – die Meldung soll die Ursache zeigen.

### Aus 1.0.30.1

#### Behoben
- Klickzauber „Menü“: `CC.MenuWhich` wählt wie das Spiel (SELF, PET, RAID_PLAYER, PARTY, PLAYER, ENEMY_PLAYER) – vorher bekamen Ziel/Fokus-Spieler „TARGET“, das kurze NPC-Menü.
- Dungeonkarte von außerhalb: `DM.PlacePlayer` misst die Position (über Super-Tracking) nur noch in der gezeigten Instanz – vorher blinkte der Pfeil an der Minikarte.
- Rangabzeichen (`EnsureBadge`) an der Beschriftung des Companion-Eintrags verankert statt über „Lieferung“.
- Test: Abklingzeitmanager – Zauber per `OC.Place` und über die Auswahl „Steht in Reihe“ in den Vorrat und zurück.

### Aus 1.0.30.0

#### Geändert
- Übersicht ab Stufe 60 im Aufbau der Levelansicht (`Build60`/`HM.Fill60` neu): große Karte „Als Nächstes“ mit Kachel Stufe/Klasse, erstem Schritt aus dem Fahrplan (`HM.Now60`) und Knopf; statt Erfahrung die erste Fortschrittsreihe mit bekanntem Stand (nie 0 % für unbekannt). „Außerdem“ (`HM.More60`): weitere Fahrplanschritte, Wochenquests, Raidtage, gespeicherte IDs. Statt „Dein Weg“ die Leiste „Dein Endgame“ (Tier 0, Tier 0.5, Ruf; bis 4 Spalten, `HM.END_COLS`). Gleiche Höhen wie die Levelseite – nichts scrollt.

### Aus 1.0.29.0

#### Geändert
- Dungeonseite immer in voller Breite (kein Detailbereich rechts mehr): Hall of Thanes und Wailing Caverns sehen gleich aus. Herkunft steht weiter rechts an der Reiterleiste.
- Reiter Bosse/Quests/Beute/Karte als Segmentleiste (`CreateSegmentedControl`) statt Text mit Strich; `TAB_H` 38, Abstand darunter 1 (Scholomance 716 von 716 px).
- „Dungeonkarte öffnen“ öffnet die Weltkarte mit der Dungeonkarte darüber (`DM.ShowDungeon`, `DM.InstOf` über Bosspunkte, sonst Kartenname); vorher sprang es nur auf die Seite im Kompendium. Alle Dungeons finden ihre Karte.
- Quests mit Vorquests: Anfang der Reihe mit Geber, Gebiet, Mindeststufe, Beruf/weitere Bedingung und „Pfeil zum Anfang“ (`QH.ChainStart`, Questhilfe-Bestand, `community`).
- Berufe links als Liste (deine mit Fertigkeit, dann die übrigen) statt Reiterreihe oben – wie Dungeons und Entdecken.
- Schnellstart: drei Stufen als Karten in einer Zeile, gewählte mit Akzentrahmen.
- Rangmarke („OFFIZIER“) sitzt rechts im Companion-Eintrag statt fest 68 px über dem Fuß (lag seit 1.0.18.0 auf dem Eintrag).
- Herkunft: „Von Spielern gesammelt · von Spielern gesammelt“ nur noch einmal (`S.Label`).

#### Korrigiert
- Buch „Necromancy 101“: Fundort 69,2 / 72,3, 1. Etage der Burg (im Spiel nachgemessen; `BOOK_FIX` in `import_foreverguide.py`, neues Feld „Genau“).

### Aus 1.0.28.0

#### Geändert
- Einstellungen: Rubriken nach Spielsituation sortiert (Aussehen, Rahmen & Plaketten, Aktionsleisten – Kampf & Ruhe, Klasse & Gruppe – Karte & Quests, Taschen & Handel, Chat & Soziales – System). Nur Anzeige, kein Schlüssel ändert sich.
- Kopf jeder Einstellungsseite zeigt das aktive Profil („· Profil: Standard“), Klick führt zu den Profilen.
- Schnellstart: „Am häufigsten geändert“ heißt „Von dir oft geändert“ – gezählt werden nur die eigenen Änderungen, lokal.
- Schnellstart: bei eigener Auswahl fragt ein Klick auf eine Stufe nach (`O.ChooseLevel`), statt still Module umzuschalten.

### Aus 1.0.27.0

#### Hinzugefügt
- Eigene Bilder für die dreizehn Bosse ohne Bild (Shaper's Terrace sechs, Drowned City, Stratholme, Burg Schattenfang, Uldaman, Zul'Farrak, Untere Schwarzfelsspitze, Scholomance): 512x128 BLP2/DXT1 ohne Mipmaps (je 32 KB) plus rundes Bild (16 KB), Ausschnitte in `.github/scripts/make_artwork.py`. Damit haben alle 265 Bosse ein Bild; zusammen rund 630 KB.

### Aus 1.0.26.0

#### Hinzugefügt
- Ausmisten bei vollen Taschen: schützt zusätzlich Schlüssel und Gegenstände, die zu einer noch nicht erledigten Quest gehören oder sie ausgeben (`BT.QuestItemNeeded`, `data/questitems.lua`: 2658 Gegenstände, 64 Schlüssel). Erzeugt von `.github/scripts/import_questitems.py` aus QuestItemCleanerForever 0.5.8, `Data/QuestProviders.lua` (ALL THE THINGS, MIT); nur Daten, eigener Code. Antwortet der Client nicht, gilt die Quest als offen.

### Aus 1.0.25.0

#### Hinzugefügt
- Fünf Bosse, die ForeverDungeonJournal 3.0.4 und Naowh 1.9.0 beide als Boss führen (`community`, `optional`, ohne Platz in der Reihenfolge, ohne Beschwörungstext – keine Quelle nennt einen): Arugal's Voidwalker (Burg Schattenfang), Obsidian Sentinel (Uldaman), Hydromancer Velratha (Zul'Farrak), Mor Grayhoof (Untere Schwarzfelsspitze), Death Knight Darkreaver (Scholomance). Beute steht jetzt am Boss; noch ohne Bild.

#### Nicht übernommen
- Balnazzar (= Grand Crusader Dathrohan), Ruuzlu (Kampf von Ukorz), Gyth (Kampf von Rend), Cho'Rush (Kampf von König Gordok): stehen schon als Teil eines Bosses im Kompendium.
- Kormok (Scholomance): die Seite hätte 769 von 716 px gebraucht („Nichts muss scrollen“); Beute weiter unter „weitere Beute“.

#### Tests
- Bosskampf-Test nutzt einen erfundenen Boss statt Gyth (der jetzt im Kompendium steht).

### Aus 1.0.24.0

#### Hinzugefügt
- Shaper's Terrace: sechs weitere Bosse (Titanosaur, Venomridge, Thunderhoof, Direhorn Matriarch, Vitrix, Izha'Rel and Tor'Rel) – ForeverDungeonJournal 3.0.4 und Naowh 1.9.0 führen sie beide als Boss mit derselben NPC-Nummer (`community`, weiter nicht vollständig, ohne Reihenfolge). Ihre Beute steht jetzt am Boss statt unter „weitere Beute“; noch ohne Bild.

### Aus 1.0.23.0

#### Geändert
- Importe gegen Update_08_12: OneForAll 6.11.0, Naowh 1.9.0, CraftersJournal 0.77.0, AtlasLoot 1.6.3, MapUtils 1.10.16.
  - OneForAll: Vorquests der Schamanen-Klassenquests „Call of Earth“ je Volk, eine Lage eines Questgebers (Alaana Stormwalker) genauer, neue verpassbare Quests (`data/questmissable.lua`).
  - AtlasLoot: je ein Gegenstand mehr bei Durgen Dirgehammer und Shade of the Archmage.
  - Naowh, Crafter's Journal, MapUtils: gegenüber Update_07_12 keine geänderten Daten.
- Importskripte: Naowh-Berufsdaten werden aus `NaowhForever_ProfessionsData` gelesen (`nf_prof_dump.lua` nimmt mehrere Ordner, `import_naowh_proftrainers.lua` sucht dort); OneForAll teilt Stratholme in „Living“/„Undead“ – beide Hälften gehen in die eine Instanz `stratholme` (sonst fielen Stratholme-Quests, -Beute und -Bossnummern weg).

#### Nicht übernommen
- ForeverDungeonJournal 3.0.4: ohne Importskript und ohne Vergleichsstand 3.0.1 – nicht abgeglichen. ProfessionMaster, BigWigs, DBM, QuestItemCleaner, AtlasBIStooltips: Codex liest davon keine Daten.

### Aus 1.0.22.0

#### Geändert
- Namensplaketten: Reiter „Bedrohung & Farben“ heißt „Aggro & Farben“; die Reiterleiste passt damit in eine Zeile (vorher zwei), beide Teile des Namens bleiben. Schlüssel `farben` und Hilfe-Pfad bleiben. Der Test verlangt wieder für jede Leiste eine Zeile.

### Aus 1.0.21.0

Neues Design: Einstellungsrubriken genau nach Tabelle C2 der Funktionsinventur.

#### Geändert
- Taschen & Handel: „Bequem“ und die Schalter des Inventars (eigene Seite „Inventar“ im Komfort).
- Kampf & Ruhe: Erinnerungen; Klasse & Gruppe: Abklingzeitmanager, Gruppenwerkzeuge, Seelensplitter (Seite „Helfer“); Chat & Soziales: Farben je NPC. Module werden dafür in Ansichten geteilt (`O.PLACE` je Seite), Schlüssel und Befehle bleiben.

#### Behoben
- Seelensplitter hängen sich erst beim Login an die Seite „Helfer“ (die lädt später).

#### Bekannt
- Die Reiterleiste der Plaketten bricht weiter in zwei Zeilen um (vorher 8, jetzt 7 Reiter); der Test hält sie bei höchstens zwei.

### Aus 1.0.20.0

Neues Design, Rest von Etappe 5 (`docs/design/2026-12/umsetzungsbericht.md`).

#### Geändert
- Navigation: Muster „Reiter oben, Liste links, Detail rechts“ (`Navigation.BuildSidebar(title, items, { tabs = … })`); kompakt stehen die Reiter am Ende des Menüs, die Nummern der Einträge bleiben.
- Berufe: eigene Berufe als Reiter (mit Fertigkeit), „Weitere Berufe …“ als letzter Reiter mit der Liste der übrigen links (`PRO.Tabs`); ohne eigenen Beruf nur die Liste.
- Beute: Rubriken als Reiterleiste oben, Zahl der Wünsche im Reiter (`LB.TabLabel`); Bereiche links in der Seite, Beute rechts wie bisher.
- Raidplanung: Anmeldung | Kalender als Reiter, Tage bzw. Ansichten links; je Reiter weiter mit eigener Freigabe (`Navigation.planTab`).

### Aus 1.0.19.0

Neues Design, Etappe 6 (`docs/design/2026-12/umsetzungsbericht.md`).

#### Geändert
- Ein Einstellungsfenster für Codex und Oberfläche (`ui/options.lua`): Schnellstart + zwölf Rubriken (`O.CATEGORIES`, Zuordnung je Modul/Seite in `O.PLACE`, Ansichten über `O.Views`). Module, Seiten, gespeicherte Schlüssel (auch `store`) und alle `/wc`- und `/wcui`-Befehle unverändert.
- Komfort › Anzeigen zeilenweise verteilt: Hinweise → Kampf & Ruhe, Würfe → Klasse & Gruppe, Stufenaufstieg → Aktionsleisten, Koordinaten → Karte & Quests (Seite Karte), Codex-Verweise → Codex-Fenster, Fehler → Diagnose.
- Codex-Einstellungen (Fenster & Ansicht, Zugriff & Daten, Diagnose) zeichnen im Fenster (`Settings.RenderInto`, für die Suche `Settings.Record`); die Ansicht „Oberfläche“ entfällt, der Eintrag „Einstellungen“ im Codex öffnet das Fenster.
- Schnellstart: Stufen Nur der Codex / Ausgewogen / Alles (nur Modulschalter, `O.SetLevel`; ohne `OPT_IN` der Hinweis), „Am häufigsten geändert“ (höchstens 6, Zähler `SavedData.optChanges`), Assistent, „Was ist aus?“.
- Suche springt zur Zeile (`O.ScrollToLabel`); Marke „Neu laden“ an Einstellungen mit `reload`, Leiste „X Änderungen werden nach dem Neuladen aktiv · Später · Jetzt neu laden“ (`K.ReloadCount`, `K.ReloadLater`).
- Schalter von Seiten (Inventar, Boss-Fenster beim Anvisieren, Einstimmungen) zusätzlich unter Codex-Fenster › Verweise & Seiten, an denselben Werten.

### Aus 1.0.18.0

Neues Design, Etappen 1–4 und ein Teil von Etappe 5 (`docs/design/2026-12/umsetzungsbericht.md`).

#### Geändert
- Navigationsleiste neu gruppiert (Heute, Fortschritt, Instanzen, Gruppe & Gilde); Companion (mit Lieferstand, ersetzt die Kontozeile) und Einstellungen unten angeheftet. Beschriftung „Taschen“ → Inventar, „Materialien“ → Gildenbank; IDs, SUBTABS und Befehle unverändert, alte Namen bleiben in der Suche.
- Suchfeld oben in der Leiste (kompakt in der Titelzeile), Taste `/` neben Strg+K; Pfad klickbar (erster Teil → Anfang des Bereichs); Zähler auch in der Symbolleiste.
- Übersicht in zwei Fassungen: unter 60 wie bisher, ab 60 Fahrplan „Jetzt“, Fortschritt, Diese Woche (`HM.Now60`, `HM.Progress60`, `HM.Week60`).
- Dungeonkompendium mit Reitern Bosse · Quests · Beute · Karte (`DP.Tabs`, `DP.SetTab`), Herkunft in der Reiterleiste, Kopfknöpfe in der Titelzeile, Wunschliste per Rechtsklick an jeder Beutezeile.
- Dungeonliste nach Passt jetzt · Bald · Später · Hinter dir (`DP.FitGroups`, Rückfall auf `D.Brackets`).
- Berufe: Reagenzien mit vorhanden/benötigt und Sprung ins Inventar (`Bags.SearchFor`); Knopf „Aufträge (n)“ im Reiter Gilde (`CraftOrders.OpenCount`).

## [1.0.30.2] – 2026-12-08

### Geändert
- Abklingzeitmanager: `OC.Place` liefert den Grund eines Fehlschlags; `ST.PlaceSay` (Ziehen und Auswahl „Steht in Reihe“) prüft danach, ob die Reihe gelesen wird, meldet sonst im Chat und zeichnet die Bühne sofort neu. Im Spiel bewegte sich nichts, im Test schon – die Meldung soll die Ursache zeigen.

## [1.0.30.1] – 2026-12-08

### Behoben
- Klickzauber „Menü“: `CC.MenuWhich` wählt wie das Spiel (SELF, PET, RAID_PLAYER, PARTY, PLAYER, ENEMY_PLAYER) – vorher bekamen Ziel/Fokus-Spieler „TARGET“, das kurze NPC-Menü.
- Dungeonkarte von außerhalb: `DM.PlacePlayer` misst die Position (über Super-Tracking) nur noch in der gezeigten Instanz – vorher blinkte der Pfeil an der Minikarte.
- Rangabzeichen (`EnsureBadge`) an der Beschriftung des Companion-Eintrags verankert statt über „Lieferung“.
- Test: Abklingzeitmanager – Zauber per `OC.Place` und über die Auswahl „Steht in Reihe“ in den Vorrat und zurück.

## [1.0.30.0] – 2026-12-08

### Geändert
- Übersicht ab Stufe 60 im Aufbau der Levelansicht (`Build60`/`HM.Fill60` neu): große Karte „Als Nächstes“ mit Kachel Stufe/Klasse, erstem Schritt aus dem Fahrplan (`HM.Now60`) und Knopf; statt Erfahrung die erste Fortschrittsreihe mit bekanntem Stand (nie 0 % für unbekannt). „Außerdem“ (`HM.More60`): weitere Fahrplanschritte, Wochenquests, Raidtage, gespeicherte IDs. Statt „Dein Weg“ die Leiste „Dein Endgame“ (Tier 0, Tier 0.5, Ruf; bis 4 Spalten, `HM.END_COLS`). Gleiche Höhen wie die Levelseite – nichts scrollt.

## [1.0.29.0] – 2026-12-08

### Geändert
- Dungeonseite immer in voller Breite (kein Detailbereich rechts mehr): Hall of Thanes und Wailing Caverns sehen gleich aus. Herkunft steht weiter rechts an der Reiterleiste.
- Reiter Bosse/Quests/Beute/Karte als Segmentleiste (`CreateSegmentedControl`) statt Text mit Strich; `TAB_H` 38, Abstand darunter 1 (Scholomance 716 von 716 px).
- „Dungeonkarte öffnen“ öffnet die Weltkarte mit der Dungeonkarte darüber (`DM.ShowDungeon`, `DM.InstOf` über Bosspunkte, sonst Kartenname); vorher sprang es nur auf die Seite im Kompendium. Alle Dungeons finden ihre Karte.
- Quests mit Vorquests: Anfang der Reihe mit Geber, Gebiet, Mindeststufe, Beruf/weitere Bedingung und „Pfeil zum Anfang“ (`QH.ChainStart`, Questhilfe-Bestand, `community`).
- Berufe links als Liste (deine mit Fertigkeit, dann die übrigen) statt Reiterreihe oben – wie Dungeons und Entdecken.
- Schnellstart: drei Stufen als Karten in einer Zeile, gewählte mit Akzentrahmen.
- Rangmarke („OFFIZIER“) sitzt rechts im Companion-Eintrag statt fest 68 px über dem Fuß (lag seit 1.0.18.0 auf dem Eintrag).
- Herkunft: „Von Spielern gesammelt · von Spielern gesammelt“ nur noch einmal (`S.Label`).

### Korrigiert
- Buch „Necromancy 101“: Fundort 69,2 / 72,3, 1. Etage der Burg (im Spiel nachgemessen; `BOOK_FIX` in `import_foreverguide.py`, neues Feld „Genau“).

## [1.0.28.0] – 2026-12-08

### Geändert
- Einstellungen: Rubriken nach Spielsituation sortiert (Aussehen, Rahmen & Plaketten, Aktionsleisten – Kampf & Ruhe, Klasse & Gruppe – Karte & Quests, Taschen & Handel, Chat & Soziales – System). Nur Anzeige, kein Schlüssel ändert sich.
- Kopf jeder Einstellungsseite zeigt das aktive Profil („· Profil: Standard“), Klick führt zu den Profilen.
- Schnellstart: „Am häufigsten geändert“ heißt „Von dir oft geändert“ – gezählt werden nur die eigenen Änderungen, lokal.
- Schnellstart: bei eigener Auswahl fragt ein Klick auf eine Stufe nach (`O.ChooseLevel`), statt still Module umzuschalten.

## [1.0.27.0] – 2026-12-08

### Hinzugefügt
- Eigene Bilder für die dreizehn Bosse ohne Bild (Shaper's Terrace sechs, Drowned City, Stratholme, Burg Schattenfang, Uldaman, Zul'Farrak, Untere Schwarzfelsspitze, Scholomance): 512x128 BLP2/DXT1 ohne Mipmaps (je 32 KB) plus rundes Bild (16 KB), Ausschnitte in `.github/scripts/make_artwork.py`. Damit haben alle 265 Bosse ein Bild; zusammen rund 630 KB.

## [1.0.26.0] – 2026-12-08

### Hinzugefügt
- Ausmisten bei vollen Taschen: schützt zusätzlich Schlüssel und Gegenstände, die zu einer noch nicht erledigten Quest gehören oder sie ausgeben (`BT.QuestItemNeeded`, `data/questitems.lua`: 2658 Gegenstände, 64 Schlüssel). Erzeugt von `.github/scripts/import_questitems.py` aus QuestItemCleanerForever 0.5.8, `Data/QuestProviders.lua` (ALL THE THINGS, MIT); nur Daten, eigener Code. Antwortet der Client nicht, gilt die Quest als offen.

## [1.0.25.0] – 2026-12-08

### Hinzugefügt
- Fünf Bosse, die ForeverDungeonJournal 3.0.4 und Naowh 1.9.0 beide als Boss führen (`community`, `optional`, ohne Platz in der Reihenfolge, ohne Beschwörungstext – keine Quelle nennt einen): Arugal's Voidwalker (Burg Schattenfang), Obsidian Sentinel (Uldaman), Hydromancer Velratha (Zul'Farrak), Mor Grayhoof (Untere Schwarzfelsspitze), Death Knight Darkreaver (Scholomance). Beute steht jetzt am Boss; noch ohne Bild.

### Nicht übernommen
- Balnazzar (= Grand Crusader Dathrohan), Ruuzlu (Kampf von Ukorz), Gyth (Kampf von Rend), Cho'Rush (Kampf von König Gordok): stehen schon als Teil eines Bosses im Kompendium.
- Kormok (Scholomance): die Seite hätte 769 von 716 px gebraucht („Nichts muss scrollen“); Beute weiter unter „weitere Beute“.

### Tests
- Bosskampf-Test nutzt einen erfundenen Boss statt Gyth (der jetzt im Kompendium steht).

## [1.0.24.0] – 2026-12-08

### Hinzugefügt
- Shaper's Terrace: sechs weitere Bosse (Titanosaur, Venomridge, Thunderhoof, Direhorn Matriarch, Vitrix, Izha'Rel and Tor'Rel) – ForeverDungeonJournal 3.0.4 und Naowh 1.9.0 führen sie beide als Boss mit derselben NPC-Nummer (`community`, weiter nicht vollständig, ohne Reihenfolge). Ihre Beute steht jetzt am Boss statt unter „weitere Beute“; noch ohne Bild.

## [1.0.23.0] – 2026-12-08

### Geändert
- Importe gegen Update_08_12: OneForAll 6.11.0, Naowh 1.9.0, CraftersJournal 0.77.0, AtlasLoot 1.6.3, MapUtils 1.10.16.
  - OneForAll: Vorquests der Schamanen-Klassenquests „Call of Earth“ je Volk, eine Lage eines Questgebers (Alaana Stormwalker) genauer, neue verpassbare Quests (`data/questmissable.lua`).
  - AtlasLoot: je ein Gegenstand mehr bei Durgen Dirgehammer und Shade of the Archmage.
  - Naowh, Crafter's Journal, MapUtils: gegenüber Update_07_12 keine geänderten Daten.
- Importskripte: Naowh-Berufsdaten werden aus `NaowhForever_ProfessionsData` gelesen (`nf_prof_dump.lua` nimmt mehrere Ordner, `import_naowh_proftrainers.lua` sucht dort); OneForAll teilt Stratholme in „Living“/„Undead“ – beide Hälften gehen in die eine Instanz `stratholme` (sonst fielen Stratholme-Quests, -Beute und -Bossnummern weg).

### Nicht übernommen
- ForeverDungeonJournal 3.0.4: ohne Importskript und ohne Vergleichsstand 3.0.1 – nicht abgeglichen. ProfessionMaster, BigWigs, DBM, QuestItemCleaner, AtlasBIStooltips: Codex liest davon keine Daten.

## [1.0.22.0] – 2026-12-08

### Geändert
- Namensplaketten: Reiter „Bedrohung & Farben“ heißt „Aggro & Farben“; die Reiterleiste passt damit in eine Zeile (vorher zwei), beide Teile des Namens bleiben. Schlüssel `farben` und Hilfe-Pfad bleiben. Der Test verlangt wieder für jede Leiste eine Zeile.

## [1.0.21.0] – 2026-12-08

Neues Design: Einstellungsrubriken genau nach Tabelle C2 der Funktionsinventur.

### Geändert
- Taschen & Handel: „Bequem“ und die Schalter des Inventars (eigene Seite „Inventar“ im Komfort).
- Kampf & Ruhe: Erinnerungen; Klasse & Gruppe: Abklingzeitmanager, Gruppenwerkzeuge, Seelensplitter (Seite „Helfer“); Chat & Soziales: Farben je NPC. Module werden dafür in Ansichten geteilt (`O.PLACE` je Seite), Schlüssel und Befehle bleiben.

### Behoben
- Seelensplitter hängen sich erst beim Login an die Seite „Helfer“ (die lädt später).

### Bekannt
- Die Reiterleiste der Plaketten bricht weiter in zwei Zeilen um (vorher 8, jetzt 7 Reiter); der Test hält sie bei höchstens zwei.

## [1.0.20.0] – 2026-12-08

Neues Design, Rest von Etappe 5 (`docs/design/2026-12/umsetzungsbericht.md`).

### Geändert
- Navigation: Muster „Reiter oben, Liste links, Detail rechts“ (`Navigation.BuildSidebar(title, items, { tabs = … })`); kompakt stehen die Reiter am Ende des Menüs, die Nummern der Einträge bleiben.
- Berufe: eigene Berufe als Reiter (mit Fertigkeit), „Weitere Berufe …“ als letzter Reiter mit der Liste der übrigen links (`PRO.Tabs`); ohne eigenen Beruf nur die Liste.
- Beute: Rubriken als Reiterleiste oben, Zahl der Wünsche im Reiter (`LB.TabLabel`); Bereiche links in der Seite, Beute rechts wie bisher.
- Raidplanung: Anmeldung | Kalender als Reiter, Tage bzw. Ansichten links; je Reiter weiter mit eigener Freigabe (`Navigation.planTab`).

## [1.0.19.0] – 2026-12-08

Neues Design, Etappe 6 (`docs/design/2026-12/umsetzungsbericht.md`).

### Geändert
- Ein Einstellungsfenster für Codex und Oberfläche (`ui/options.lua`): Schnellstart + zwölf Rubriken (`O.CATEGORIES`, Zuordnung je Modul/Seite in `O.PLACE`, Ansichten über `O.Views`). Module, Seiten, gespeicherte Schlüssel (auch `store`) und alle `/wc`- und `/wcui`-Befehle unverändert.
- Komfort › Anzeigen zeilenweise verteilt: Hinweise → Kampf & Ruhe, Würfe → Klasse & Gruppe, Stufenaufstieg → Aktionsleisten, Koordinaten → Karte & Quests (Seite Karte), Codex-Verweise → Codex-Fenster, Fehler → Diagnose.
- Codex-Einstellungen (Fenster & Ansicht, Zugriff & Daten, Diagnose) zeichnen im Fenster (`Settings.RenderInto`, für die Suche `Settings.Record`); die Ansicht „Oberfläche“ entfällt, der Eintrag „Einstellungen“ im Codex öffnet das Fenster.
- Schnellstart: Stufen Nur der Codex / Ausgewogen / Alles (nur Modulschalter, `O.SetLevel`; ohne `OPT_IN` der Hinweis), „Am häufigsten geändert“ (höchstens 6, Zähler `SavedData.optChanges`), Assistent, „Was ist aus?“.
- Suche springt zur Zeile (`O.ScrollToLabel`); Marke „Neu laden“ an Einstellungen mit `reload`, Leiste „X Änderungen werden nach dem Neuladen aktiv · Später · Jetzt neu laden“ (`K.ReloadCount`, `K.ReloadLater`).
- Schalter von Seiten (Inventar, Boss-Fenster beim Anvisieren, Einstimmungen) zusätzlich unter Codex-Fenster › Verweise & Seiten, an denselben Werten.

## [1.0.18.0] – 2026-12-08

Neues Design, Etappen 1–4 und ein Teil von Etappe 5 (`docs/design/2026-12/umsetzungsbericht.md`).

### Geändert
- Navigationsleiste neu gruppiert (Heute, Fortschritt, Instanzen, Gruppe & Gilde); Companion (mit Lieferstand, ersetzt die Kontozeile) und Einstellungen unten angeheftet. Beschriftung „Taschen“ → Inventar, „Materialien“ → Gildenbank; IDs, SUBTABS und Befehle unverändert, alte Namen bleiben in der Suche.
- Suchfeld oben in der Leiste (kompakt in der Titelzeile), Taste `/` neben Strg+K; Pfad klickbar (erster Teil → Anfang des Bereichs); Zähler auch in der Symbolleiste.
- Übersicht in zwei Fassungen: unter 60 wie bisher, ab 60 Fahrplan „Jetzt“, Fortschritt, Diese Woche (`HM.Now60`, `HM.Progress60`, `HM.Week60`).
- Dungeonkompendium mit Reitern Bosse · Quests · Beute · Karte (`DP.Tabs`, `DP.SetTab`), Herkunft in der Reiterleiste, Kopfknöpfe in der Titelzeile, Wunschliste per Rechtsklick an jeder Beutezeile.
- Dungeonliste nach Passt jetzt · Bald · Später · Hinter dir (`DP.FitGroups`, Rückfall auf `D.Brackets`).
- Berufe: Reagenzien mit vorhanden/benötigt und Sprung ins Inventar (`Bags.SearchFor`); Knopf „Aufträge (n)“ im Reiter Gilde (`CraftOrders.OpenCount`).

## [1.0.17.6] – 2026-12-07

### Neu
- Boss im Ziel in Instanzen: Name, GUID, Leben, Modell und Breite des Namens sind geheim (gemessen). Erkennung über ein Elite-Ziel, dessen Stufe zu einem Boss der Instanz passt (`J.BOSS_LEVEL`), und die eigene Lage höchstens 30 yd von seiner Stelle (`data/dungeonpins.lua`). Messung geteilt mit der Dungeonkarte (`DP.Hold`/`DP.Release`).

### Behoben
- Aktionsleisten: die Tastenzeile des Spiels wird nicht mehr beschrieben (Verdacht auf Taint beim Gestaltwechsel im Kampf, `ClassSpellFlyout`), eigene Zeile darüber.
- Karte: das Reise-Symbol (`ui/mapmarks.lua`) zeigt die Abfahrten des Anlegers darunter (`MP.DockNear`, `MP.AddDockLines`).

## [1.0.17.5] – 2026-12-07

### Behoben
- Eigene Lage im Dungeon: Pfeil sprang (jede Bildschirm-Lage aus anderen Punkten, dazu Vorausschätzung aus verrauschter Geschwindigkeit). Jetzt keine Vorausschätzung im Bildschirm-Modus, Anzeige weich nachgeführt (`DP.EASE` 0,25 s, `DP.EASE_TURN` 0,15 s, Sprung > 25 yd sofort).

## [1.0.17.4] – 2026-12-07

### Hinzugefügt
- Eigene Lage im Dungeon über die Bildschirmlage der Navigationsmarke (`ui/dungeonpos.lua`, Verfahren wie MapUtils/DungeonNav, eigener Code): Kamerapose per Levenberg-Marquardt aus ≥ 3–4 Punkten, Flugmeister + 200 Gebietspunkte (`POIS` in `data/dungeonpos.lua`, `import_dungeonpos.py`), Richtung = Kameradrehung. Grund: `C_Navigation.GetDistance` in Instanzen stumm seit Client 1.60.1.71309.
- Buffzeiten: Gruppe `soulstone` (Hexenmeister) – auf jedem Ziel (`anyTarget`), keine Aura am Spieler (`noAura`), über den Namen „Seelenstein-Auferstehung“, 30 min; ab Werk 2 min vorher, groß, Ton wie Dämonenrüstung (`same:armor`).

## [1.0.17.3] – 2026-12-07

### Behoben
- Boss im Ziel/Bossmod: in Instanzen ist der GUID verborgen, erkannt wird über den Namen – 82 von 242 Bossen hatten nur den englischen. `make_boss_npcs.py` übernimmt den deutschen Namen aus Naowhs `Names/deDE.lua` (MIT), ein abweichender Name im Client als 5. Feld; `BM.BossIndex` liest es.

## [1.0.17.2] – 2026-12-07

### Behoben
- Seelenstein-Erinnerung: eine geheime fremde Aura brach die Prüfung ab – jetzt zuerst eigene Auren (`HELPFUL|PLAYER`), Geheimes überspringt nur sich; Stein auch über den Namen in der Tasche; ohne Stein, aber mit gelerntem Zauber (`R.SOULSTONE_CREATE`): „erst einen herstellen“; Abklingzeit über alle Steine.

## [1.0.17.1] – 2026-12-07

### Behoben
- Erinnerungen: Gruppenfassung (Gebet der Seelenstärke, Arkane Brillanz, Gabe der Wildnis) galt nur für Rang 1 der Regel – `R.ALSO` jetzt für alle Ränge und Namen. Buffzeiten: Gebet über den Namen in der Gruppe `fortitude`. Gruppenbuff-Prüfung: Gebet Rang 2 (21564).

## [1.0.17.0] – 2026-12-07

### Hinzugefügt
- Dungeons: Tipps je Boss (199 Bosse, `J.BOSS_TIPS`/`J.Tip`, aus Naowh `Tips.lua`, MIT, deutsch in `.github/scripts/boss_tips_de.py`, `community`); Fenster beim Anvisieren eines Bosses (`ui/bosstarget.lua`, Schalter `SavedData.bossTargetPopup` auf der Bossseite); Regel „keine Taktiken“ auf Wunsch gelockert (CLAUDE.md).
- Routen: Fahrplan der Boote, Zeppeline und Tiefenbahn nach der Uhr des Servers (`data/transport_times.lua`, erzeugt von `.github/scripts/import_transporttimes.py` aus OneForAll/Azeroth Tripview, GPL-3.0, nur Daten); 12 von 14 Linien, Unterstadt–Grom'gol und Zephras abweichender Umlauf → weiter nur gemessen. Messung/geteilte Zeit geht vor, geteilt wird nur Gemessenes (`RT.OwnAnchor`).

### Geändert
- Importe gegen Update_07_12: OneForAll 6.10.0, Naowh 1.8.3 (Rezeptdaten jetzt in NaowhForever_ProfessionsData), CraftersJournal 0.76.0, QuestieDB 1.1.11, ShortestPath 1.54.2, MapUtils 1.10.11, AtlasLoot 1.6.2.
- Season-of-Discovery-Rezepte entfernt (Naowh), Tinkerbox fehlt bei Naowh → raus.
- Braxton: Beute jetzt von Naowh, `J.HAND_NF_LOOT` leer.

### Behoben
- Bossmod: Gelerntes lag je nach Startweg (Bossrahmen/ENCOUNTER_START/Kompendium) unter `n:`, `e` oder `c:` – der nächste Pull suchte unter einem anderen Schlüssel. `BM.MergeAlias` führt unter dem `c:`-Schlüssel zusammen; `EncounterStart` sucht das Kompendium über alle Einheiten (`BM.CodexFind`), behält GUID/Ablauf und sagt neu voraus, wenn sich der Schlüssel ändert; verdeckte Zauber werden gezählt; `/wcui prüfen` zeigt den letzten Kampf (`BM.LastLine`).

## [1.0.16.10] – 2026-12-05

### Behoben
- Klickzauber: Liste mit Seiten (je zehn, ‹ Zurück / Weiter ›) statt „… und N weitere“; Entfernen trifft die Zeile der gezeigten Seite.

## [1.0.16.9] – 2026-12-04

### Hinzugefügt
- Versunkene Stadt: seltener Gegner „Pyromancer“ Braxton (NPC 260468) mit Beute (`J.HAND_NF_LOOT`).
- Maraudon: Forever-Eingänge Lila und Orange (`J.MEASURED_ENTRANCES`, MapUtils 1.10.1).
- Lehrer: Quest je Volk an Zaubern über Quests (`T.QUEST_OF`, Naowh 1.8.0 TrainingQuests).

### Geändert
- Daten aus Update_04_12: Naowh 1.8.0, OneForAll 6.8.1, AtlasLoot 1.5.9, MapUtils 1.10.1.

## [1.0.16.8] – 2026-12-04

### Behoben
- Berufe: Händlerlisten nicht mehr abgeschnitten (Naowh höchstens 6, Questie-Import 4); `PRO.Vendors` führt beide zusammen, je NPC einmal.
- Rezeptsuche: `PRO.Show` versteckt die eigene Seite nicht mehr – das Suchfeld verlor nach jedem Buchstaben den Fokus.

### Geändert
- Crafter's Journal (nur Daten) als zweite Quelle: Händler, Quests, Ersatz-Rezeptgegenstände (`alt`), Lernstufen (`NF_FIX.lf`), fünf Kochrezepte und weitere ohne bekannte Herkunft.
- Leckere Raptorhäppchen: Gegner statt „Weltbeute“.

## [1.0.16.7] – 2026-12-03

### Geändert
- Dungeonkarte: Lageplan ab Werk flach (`MM.stacked = false`).
- Dungeonkarte: bei verfolgter Quest Hinweis und Knopf „Verfolgung aus“ (`DM.Untrack`, `ClearAllSuperTracked` über `QuietMap`, nie im Kampf; eine Quest wird nie gesetzt).
- PvP-Markierung des Spielers mit eigenem Platz im Gestaltungsmodus (`uf_pvp`).

## [1.0.16.6] – 2026-12-03

### Neu
- Einheitenrahmen: „PvP“/„FFA“ über dem Lebensbalken von Spieler, Ziel und Fokus (nur Spieler), am eigenen Rahmen mit Restzeit der Markierung (`UF.PvPText`, `Frame:UpdatePvP`, `PLAYER_FLAGS_CHANGED`).

## [1.0.16.5] – 2026-12-03

### Neu
- Erinnerungen: „Seelenstein nicht vergeben“ (`R.SoulstoneHit`, Schalter `soulstone`, ab Werk an) – Hexenmeister in Gruppe/Schlachtzug, außerhalb des Kampfes, Stein in der Tasche und bereit, niemand trägt die Aura. Gegenstände/Auren aus Classic, zusätzlich am Namen erkannt; unlesbare Auren = keine Erinnerung.

## [1.0.16.4] – 2026-12-03

### Behoben
- Auren: im Modus „Automatisch“ fällt Codex nicht mehr selbst auf „Selbst lesen“ zurück (im Kampf geheim, Felder leer). Das Urteil der Selbstprüfung wird nur vermerkt (`/wcui auren`); umschalten nur von Hand.
- Erinnerungen: Erfahrungsessen auf Stufe 60 – Höchststufe über `R.MaxLevel()`, nie über 60 (der Client nennt offenbar eine höhere).

## [1.0.16.3] – 2026-12-03

### Behoben
- Taschen: Abklingzeiten über Tage (Salzstreuer) zeigten nach einem Neustart die volle Dauer – Start „in der Zukunft“ (Umlauf 2^32 ms) wird zurückgerechnet (`BG.FixCooldownStart`).

## [1.0.16.2] – 2026-12-03

### Daten
- Update_03_12: QuestieDB 1.1.10 (`questdb.lua`, `dungeon_questgivers.lua`, `recipe_sources.lua`, `towns.lua`); Naowh 1.7.1, MapUtils 1.10.0, DungeonNav 1.12.0 ohne Änderung.
- Stratholme: Schwertschmied der Schwarzen Wache als beschwörbarer Zusatzboss mit Beute (ForeverDungeonJournal 3.0.1, `community`).

## [1.0.16.1] – 2026-12-03

### Behoben
- Questhilfe: Quest im Tooltip doppelt, wenn das Spiel sie schon nennt (`QH.TipTexts`).

## [1.0.16.0] – 2026-12-03

### Geändert
- Plaketten: „Reichen meine DoTs?“ als Haken/Kreuz über eine Leiste mit geheimem Maximum (`ui/timetodie.lua`, `TD.Ensure`, `TD.wins`); Beschreibungen vorgelesen (`TD.Preload`).

### Entfernt
- Sterbezeit (`ttd`): Leben von Gegnern ist im Kampf geheim (gemessen auf Priester und Jäger).

### Behoben
- `TD.ParseDot` kennt „N Sek. lang X Punkt(e) …schaden“ und „über N Sek.“ – Schlangenbiss wurde nicht erkannt.

## [1.0.15.0] – 2026-12-03

### Neu
- Endgame-Fahrplan als roter Faden: „Schon geschafft“ (`EG.Achieved`), Block „Jetzt“ mit dem nächsten Dungeonlauf (`EG.Runs`, `EG.RunLine`), „Diese Woche“ mit Wochenneustart (`EG.WeekReset`), „Meilensteine“ (`EG.Path`, Nebenbei-Schritte `ongoing`). „Als Nächstes“ ist im Fahrplan aufgegangen; die Begrüßung auf Stufe 60 öffnet den Fahrplan.

### Behoben
- Endgame: „Dungeons ab Stufe 55“ las nur die Forever-Dungeons – jetzt auch die klassischen (`D.AllInstances`).

## [1.0.14.8] – 2026-12-02

### Behoben
- Erinnerungen: die Stufe des Lehrers gilt für jede Buff-Regel der eigenen Klasse, auch für eigene mit Namen (`R.AllTooLow`, `R.TrainerIdByName`) – Inneres Feuer wurde auf Stufe 8 angemahnt.

## [1.0.14.7] – 2026-12-02

### Behoben
- Erinnerungen: ein Ersatzbuff (Feuerschild für Dornen), der vor dem Kampf anlag, gilt im Kampf weiter (`R.alsoSeen`) – der Client gibt fremde Auren im Kampf nicht heraus.

## [1.0.14.6] – 2026-12-02

### Behoben
- Endgame: Schritt im Questlog – der Knopf heißt „Pfeil zur Quest“ und wählt die Quest am Questpfeil (`AT.LogQuest`, `AT.GuideText`).

## [1.0.14.5] – 2026-12-02

### Behoben
- Einheitenrahmen: Zauberereignisse des Spielers erreichen den Zauberbalken auch bei ausgeblendetem Spielerrahmen (seit 1.0.8.18 verworfen).

## [1.0.14.4] – 2026-12-02

### Neu
- Berufe: Rezepte gegen Händlergunst auf der Seite „Kisten“ (`PT.DrawFavorRecipes`), Kosten aus OneForAll (`P.OFA_FAVOR`).
- Komfort: Vorräte beim Händler auffüllen (`restock`, Liste je Charakter, nur Gold).
- Questhilfe: Quests im Tooltip von Gegnern und NPCs (`qhTooltip`).

### Behoben
- Questhilfe: Geber, die nur der anderen Fraktion freundlich sind, zählen nicht (`nf` in `data/questdb.lua`); was ein Geber im Gespräch nicht anbietet, bleibt bis zum Stufenaufstieg aus (`QH.LearnFromGossip`).

### Daten
- Update_02_12: Naowh 1.7.0, OneForAll 6.7.1, QuestieDB 1.1.9, ShortestPath 1.51.5, MapUtils 1.9.14.

## [1.0.14.3] – 2026-12-02

### Behoben
- Routen: Zuschlag fürs Neu-Aufsteigen nach einer Landung (`RT.REBOARD`).
- Questpfeil: Gebietswechsel zählt als Wahl des Spiels (`AUTO`), eigene Wahl bleibt; ohne Planung `QA.playerPick`.
- Gelände: Sperrlinien (`data/nav_walls.lua`, `NV.CrossesWall`), erste am Kamm Sengende Schlucht/Brennende Steppe.

### Neu
- Questpfeil: offene Dungeonquests zum Eingang (`QA.DungeonEntrance`).

## [1.0.14.2] – 2026-12-02

### Neu
- Dungeonkompendium: teilbar/nicht teilbar (`C_QuestLog.IsPushableQuest`), Teilen per Klick in der Gruppe (`DungeonPages.ShareQuest`).

### Behoben
- Kompakt: Charakterseite (Breiten, Hinweis über der Liste), Import (an den Rand gebunden), Raidplanung (Listenbreite), Rangabzeichen.

## [1.0.14.1] – 2026-12-02

### Neu
- Kompaktes Codex (`WeintCodex.ApplyCompactLayout`, `Navigation.SetCompact`): Symbolleiste, Menü der Unterpunkte, Details als Überlagerung; eigene Fenstergröße.
- Entdecken: rote Tasche ab Strandbot (`data/redbag.lua`, `SleepingBag.Use`).

## [1.0.14.0] – 2026-12-01

### Neu
- Letzte Rubrik beim Öffnen (`WeintCodex.OpenLast`, `window.lastTab`), kleines Fenster (`WeintCodex.ToggleCompact`).
- Planer: Lehrer/Händler je Schritt mit Ort und Questpfeil (`PT.TrainerFor`).
- Wochenquests: je Woche eine Variante, Ziele, Undermine-Real; Mitlesen beim Geber und Teilen mit der Gilde (`modules/weeklyshare.lua`, Prefix `WCWK`).

## [1.0.13.1] – 2026-12-01

### Behoben
- Endgame: Zeilen überlappten (Untertitel einzeilig), Dungeon-IDs statt Namen (`EG.DungeonById` auch klassische Dungeons).

## [1.0.13.0] – 2026-12-01

### Neu
- Planer: Rechnung auf Knopfdruck mit Ladebalken (`PT.StartPlan`, Coroutine), Hinweis auf den AH-Scan, Herstellzeit (`PT.PlanTime`).
- Sammelberufe: bestes Gebiet je Bereich.
- Endgame: Fahrplan (`EG.Path`) mit Schlüsseln, Wochenquests (`data/weeklies.lua`).

### Geändert
- Feuerwerk zu Stufe 60 gut 4 s länger; kein Erfahrungsessen auf der Höchststufe.

## [1.0.12.2] – 2026-12-01

### Geändert
- Übersicht „Dein Weg“: endet an der Höchststufe (`FW.MaxLevel`), Ziel in Gold, Spalten über die Breite verteilt.

## [1.0.12.1] – 2026-12-01

### Neu
- Lageplan: alle Bosse (MapUtils 1.9.9, OneForAll 6.6.0), Wege (`data/dungeonroutes.lua`), Questgeber/Seltene.
- Verpassbare Dungeonquests (`data/questmissable.lua`), Questschritte zu Schlüsseln.
- Planer: Sammelberufe (`data/gatherguide.lua`).
- Weltkarte: Kraftorte der Skyborne (`data/skyborne.lua`).

### Geändert
- Daten aus Update_01_12 (Naowh 1.6.2, OneForAll 6.6.0, ShortestPath 1.51.4, SkillUp 1.15.8, AtlasLoot 1.5.6); Entzaubertabelle abgeglichen; doppelte Rezepte nur einmal.

## [1.0.12.0] – 2026-12-01

### Neu
- Berufe → Kisten: Kisten für die Händlergunst, günstigste Füllung (`data/favorcrates.lua`, `PT.DrawCrates`).
- Marktsignale und Entzauberwert im Tooltip (`ui/marketinfo.lua`).

### Geändert
- Gewinn: Zwischenprodukte über `PT.UnitCost`, Händlerverkauf, Mengenvorschlag.
- Planer: „selbst sammelbar“ in der Einkaufsliste.
- Taschen: Suchfeld mit Hinweis und Kante.

## [1.0.11.6] – 2026-11-29

### Geändert
- `/wcui dungeonkarte`: Zeile „Messung“ mit Grund und Zahl der Anker der Instanz.

## [1.0.11.5] – 2026-11-29

### Geändert
- Daten aus Update_29_11: Naowh Forever 1.6.0, QuestieDB 1.1.7/Questie 12.16, OneForAll 6.4.0, AtlasLoot 1.5.4. Import fasst Düsterbruch Ost/West/Nord zusammen; Gegenstandsdaten aus dem Naowh-Hauptaddon; Rezepte ohne Namen nicht angelegt.

## [1.0.11.4] – 2026-11-28

### Behoben
- Questbeschreibung in Instanzen: Dungeonkarte tritt zurück, wenn eine Quest geöffnet wird oder die Karte des Spiels das Gebiet wechselt.

## [1.0.11.3] – 2026-11-28

### Behoben
- Bücher/Questtext: Inhalt im Bildlauf (Bilder der Buchseite) wird nicht mehr ausgeblendet; Fensterbericht misst die Buchseite.

## [1.0.11.2] – 2026-11-28

### Behoben
- Bücher und Questtext: dunkle Schrift auf ausgeblendetem Pergament wieder hell (Buchseiten als SimpleHTML, nach jeder neuen Seite).

## [1.0.11.1] – 2026-11-28

### Geändert
- Lageplan: Mausrad zoomt um den Zeiger (bis 8×), Ziehen verschiebt; Ebenenwechsel dort nur noch über die Pfeile.

## [1.0.11.0] – 2026-11-28

### Hinzugefügt
- **Lageplan aller 28 Dungeons** (`ui/dungeonmm.lua`, `data/dungeonminimap.lua`
  aus `.github/scripts/import_dungeonminimap.py`: Minikarten-Bilder des
  Forever-Clients 1.60.1.71139 über wago.tools, nur Dateinummern): Ebene 0 der
  Dungeonkarte, Ebenen nach Höhe, schräg gestapelt oder flach, eigene Lage
  mit Ebenenwahl. Idee nach DungeonNav (keine Lizenz – nichts übernommen).
- **Bosse auf dem Lageplan**: klassische über die Grenzen ihrer Ebene,
  Forever-Zeichnungen eingepasst (`data/dungeonpingeo.lua`: Drowned City,
  Ruinen, Krol'dok, Hall of Thanes per Passpunkte/ECC; Alcaz, Dalaran
  raumweise). Offen: Shaper's Terrace, Ausgrabungsstätte (8 Bosse).

## [1.0.10.11] – 2026-11-28

### Behoben
- **`Builder:Row` verlor ab der dritten Zelle alles** (`ui/options.lua`):
  „Eigene Lage“ (seit 1.0.10.6) und „Weltkarte verschiebbar“ fehlten auf der
  Seite Karte. Überzählige Zellen kommen jetzt in die nächste Zeile (auch in
  der Suche); Bosspunkte und eigene Lage unter Feineinstellungen.
- **Ringe im Kampf** (`ui/rings.lua`): Felder der Wahl als geschützte Rahmen
  (`SecureFrameTemplate`) – vorher brach die Wahl im Kampf vermutlich ab und
  der Ring stand bis zum Kampfende; ohne sichtbaren Platz öffnet kein Ring.

## [1.0.10.10] – 2026-11-28

### Geändert
- **Richtung aus der Geschwindigkeit** (`ui/dungeonpos.lua`): Geschwindigkeit
  aus der Änderung der Entfernungen (`DP.Velocity`, kleinste Quadrate),
  Richtung ab 1,5 yd/s; ältere Entfernungen auf „jetzt“ umgerechnet, Lage bis
  0,3 s vorausgeschätzt; `PLAYER_STARTED/STOPPED_MOVING` setzen zurück; 6 statt
  10 Messpunkte. Ideen aus DungeonNav (keine Lizenz – kein Code übernommen).

### Hinzugefügt
- **Schalter „Weltkarte verschiebbar“** (`ui/movewindows.lua`, Seite Karte,
  `comfort.mapMovable`, ab Werk aus, mit Warnung): auf Wunsch trotz der Sperre
  seit 1.0.6.6.

## [1.0.10.9] – 2026-11-28

### Behoben
- **Eigene Lage beim Laufen** (`ui/dungeonpos.lua`): nach dem Zielwechsel
  nennt die Navigation kurz noch die Entfernung zum vorigen Ziel – beim
  Laufen wurde fast jede Lage verworfen, der Pfeil kam nie. Entfernungen
  müssen zur letzten Lage passen (`DP.Plausible`), ohne solche wird nach dem
  Wechsel `DP.SETTLE` gewartet. `/wcui dungeonkarte` zählt „alt“ und nennt
  die Richtung.

## [1.0.10.8] – 2026-11-28

### Hinzugefügt
- **Tempel von Atal'Hakkar: vier Zeichnungen von Santiago Reyes**
  (`data/dungeonmaps_forever.lua`, `media/dungeonmaps/109_2..5`): Entrance,
  Hall of the Cursed, Pit of Refuse, Hall of Serpents als Ebenen 2–5 hinter
  der Karte des Spiels; veröffentlicht 12.02.2025 auf sreyesmaps.com
  (Season of Discovery), Bilder unverändert aus MapUtils 1.8.2, gepackt mit
  `make_dungeonmaps.py`. Eigene Lage nur auf Ebene 1.

## [1.0.10.7] – 2026-11-28

### Geändert
- **Route meidet Orte der anderen Fraktion** (`ui/navmesh.lua`): Flugmeister
  der anderen Fraktion aus `data/travel.lua` markieren Orte (Umkreis 150,
  Hauptstädte 350/500); ein eigener oder neutraler Flugmeister daneben hebt
  das auf (Beutebucht). Ein Meter darin kostet das Vierfache – im Gitter, im
  Wegenetz und beim Glätten. Kein Verbot. Offline 300 Strecken: keine
  verloren, Suche 5–7 % länger.
- **Spielerpfeil auf der Dungeonkarte** (`ui/dungeonpos.lua`,
  `ui/dungeonmap.lua`): `GetPlayerFacing` ist in Instanzen leer – die
  Richtung kommt aus der Bewegung zwischen zwei Lagen (ab 8 Yards,
  `DP.Heading`).

## [1.0.10.6] – 2026-11-27

### Hinzugefügt
- **Eigene Lage auf der Dungeonkarte** (`ui/dungeonpos.lua`, Daten
  `data/dungeonpos.lua` aus `.github/scripts/import_dungeonpos.py`, MapUtils
  1.8.2, GPL-3.0, nur Daten): Entfernungen zu Flugmeistern über
  `C_SuperTrack.SetSuperTrackedMapPin` + `C_Navigation.GetDistance`,
  Trilateration. Nur bei offener Karte, nie im Kampf, nie bei verfolgter
  Quest; jede Änderung über `K.QuietMap`. 25 Instanzen, 62 Ebenen.
  Schalter `dungeonPos`, Stand in `/wcui dungeonkarte`.

### Geändert
- Daten aus Naowh Forever 1.5.0 (Build 71139): Kompendium, Questorte ohne
  Season of Discovery, Malor der Eifrige mit NPC-Nummer.

### Behoben
- `make_boss_npcs.py` dekodiert Lua-Zeichenketten: Umlaute in
  `data/boss_npcs.lua` standen als `\\195\\164` im Spiel und wurden je Lauf
  erneut maskiert.

## [1.0.10.5] – 2026-11-26

### Behoben
- Erinnerungen (`ui/reminders.lua`): Feuerschild des Wichtels (2947, 8316,
  8317, 11770, 11771 und Name, Art classic) gilt für Dornen (`R.ALSO`).
  `R.Also` prüft auch Text und aufgelösten Zauber; `R.PlayerAura` fragt den
  Ersatz auch bei einzelnen, selbst angelegten Regeln ohne `any`.

## [1.0.10.4] – 2026-11-26

### Geändert
- **Straßen im Routenplaner** (`ui/navmesh.lua`, `import_nav.py`): Feld
  `road` je Abschnitt (Straßenanteil je Zelle und je Knoten aus Shortest Path
  Forever `Data/RoadCells.lua`/`RoadEdges.lua`, nur Daten), Kanten mit
  Aufschlag abseits (`D.offroad` 1,5) in den Kosten, echte Länge daneben;
  Straßenkanten dazu, Grundkanten nie gekürzt. `RoadF` in `NV.Grid` und
  `NV.Bridge`, Glätten kreuzt nie mehr Zellen abseits als das ersetzte
  Stück. Die Suche überspringt veraltete Einträge (sonst scheiterten lange
  Suchen an `NV.MAX_EXPAND`), Schätzung zum Ziel × `st.hw`. Offline über
  300 Strecken: Straßenanteil 7,4 → 18,7 %, Wege +1,4 %; ohne Straßendaten
  unverändert. Daten 23,7 statt 20,9 MB.

### Behoben
- Verzauberungen (`ui/enchants.lua`): Rezepte über
  `WeintCodex.Professions.Recipes` statt roh aus `P.RAW` – 50 von 172 hatten
  im Tooltip eine veraltete Lernstufe, Vorschläge und „stärkste“ folgten
  daraus.

## [1.0.10.3] – 2026-11-26

### Behoben
- Geländekarte (`ui/navmesh.lua`): 1.0.10.1 räumte nach jeder Suche auf,
  die nächste entpackte alles neu (Bericht: 323 KB/s Abfall, weniger
  Bilder je Sekunde). Jetzt `NV.IdleTrim` erst nach `NV.IDLE_TRIM` (30 s)
  ohne Suche, `NV.CELLS` 24; `NV.Surf` baut die Übergänge in festen
  Arbeitslisten statt einer Tabelle je Übergang. Offline bei 120
  Neusuchen 387 → 60 MB Abfall (1.0.10.0: 75 MB), Ergebnisse gleich.
- Codex-Knöpfe (`ui/codexlinks.lua`): `CL.TitleEdge` kennt weitere Namen
  und nimmt jeden kleinen sichtbaren Knopf in der Zeile des Kreuzes direkt
  links davon (`CL.LeftNeighbour`) – Zauberbuch: Maximieren war verdeckt.

## [1.0.10.2] – 2026-11-26

### Behoben
- Codex-Knöpfe an Fenstern des Spiels (`ui/codexlinks.lua`): sichtbar nur,
  wenn das Fenster samt Eltern sichtbar ist (`CL.HostVisible`, `IsVisible`).
  Der Ruf-Reiter blieb nach dem Schließen des Charakterfensters für sich
  „gezeigt“; jedes Auffrischen legte den Knopf (an `UIParent`) über die Welt.
- Weltkarte: die Reihe der Titelknöpfe beginnt links vom sichtbaren
  `MaximizeMinimizeFrame` (`CL.TitleEdge`, `CL.TITLE_NEIGHBOURS`), sonst
  am Kreuz.

## [1.0.10.1] – 2026-11-26

### Geändert
- **Geländekarte aus dem Live-Client** (`data/nav/*.lua`, 25 Dateien):
  `.github/scripts/import_nav.py` liest das neue Format von Shortest Path
  Forever 1.45.12 (Format 4, wowf 1.60.1, mmaps von TrinityCore) und rechnet
  es in das alte um, das `ui/navmesh.lua` liest. Schritte und
  Ebenenübergänge nur in beide Richtungen, Sprünge über mehrere Zellen
  entfallen. Offline über 300 Strecken: keine verloren, 45 neu, Wege im
  Mittel kürzer. `data/nav_blocked.lua` neu gerechnet
  (`scan_nav_edges.lua` brauchte einen Stub für `WeintCodex.Hold`); der
  Test prüft die Liste gegen die Karte statt einer Knotennummer.
- **Speicher der Geländekarte** (`/wcui speicher`: 17,7 MB): Übergänge der
  Ebenen flach (`sf.lkAt`/`sf.lkL`), `NV.CELLS` 32 → 8, `NV.Trim` nach
  jeder Suche auf `NV.CACHE_IDLE` (150) Wegenetze und `NV.CELLS_IDLE` (3)
  Gitter. Offline nach 120 Suchen 14,1 → 6,4 MB, Ergebnisse gleich.
- Endgame: Einstimmungen mit `leveling = true` (Maraudon, 46–55) entfallen
  (`data/attunements.lua`, `EG.Attunements`).

## [1.0.10.0] – 2026-11-26

### Hinzugefügt
- Rubrik **Endgame** (`modules/endgame.lua`, Navigation Leveln nach Beute,
  Symbol `media/icons/nav_endgame.tga` aus `.github/scripts/make_nav_endgame.py`;
  `/wc endgame`, `/wc 60`). Die Spalte rückt zusammen (`NAV_ITEM_H` 33,
  `NAV_ITEM_GAP` 1): 15 Einträge, 670 von 684 px, kein Rollen.
  Unterseiten: **Als Nächstes** (`EG.Next`, nur Folgerungen aus Daten und
  Client), Einstimmungen (`ui/attunements.lua`), **Tier 0.5**
  (`data/tier05.lua`, erzeugt von `.github/scripts/import_naowh_tier05.lua`
  aus Naowh Forever 1.4.11 Discovery, `community`; Namen/Geber aus
  `data/questdb.lua` und dem Client; `EG.StepDone` true/false/nil), Tier 0
  (`EG.T0`, Teile aus `data/loot.lua`, `GetItemCount(id, true)`), Dungeons
  ab 55, Ruf.
- **Stufe 60** (`modules/fireworks.lua`): Feuerwerk beim Aufstieg auf
  `GetMaxPlayerLevel()` (6 Raketen, je 48 Funken, `media/ui/disc` additiv,
  Bahnen als Formel, Teile einmal gebaut), nach 2,6 s Kasten „Stufe 60!“ mit
  „Endgame öffnen“; schon 60: Kasten einmal je Charakter beim Einloggen
  (`SavedData.endgame.greeted`). `/wc feuerwerk`.

### Geändert
- Bestände vom 26.11. neu eingelesen: ForeverGuide 1.39.24, Naowh Forever
  1.4.11, OneForAll 6.2.17, QuestieDB 1.1.6, AtlasLootClassic 1.5.1,
  Shortest Path Forever 1.45.12 (Reisedaten). `import_naowh.py`: kurze
  Datensätze der Questdatenbank gelten als unbekannt (brach ab).
  Geländekarte (`import_nav.py`) nicht neu: neues Datenformat, Skript bricht ab.

## [1.0.9.2] – 2026-11-26

### Behoben
- Entfluchen, Felder zum Anklicken: nur das eigene Feld war zu sehen
  (Spielerin, Magierin). `RegisterUnitWatch` liest das Attribut `unit`, die
  Felder hatten nur das Lua-Feld `c.unit` – jedes Mitglied galt als nicht
  vorhanden. `NewCell` setzt jetzt `c:SetAttribute("unit", unit)`;
  `load_test.lua` prüft es für alle Felder.

## [1.0.9.1] – 2026-11-25

### Behoben
- Stadt-Pins: kein Auktionshaus in der Sengenden Schlucht (1427, 38.8/28.5).
  Naowh Forever führt „Master Smith Burninate“ (Thoriumbruderschaft) als
  `auction`; `.github/scripts/import_naowh_qol.lua` nimmt Auktionshäuser nur
  noch, wenn Name oder Titel „Auctioneer“ enthält. Neu erzeugt ist
  `data/towns.lua` bis auf diese Zeile unverändert.

## [1.0.9.0] – 2026-11-25

### Hinzugefügt
- Abklingzeitmanager **neu aufgebaut** (Spieler: „alles oben einsehbar …
  das Einzustellende viel zu weit unten“). Drei Teile auf der Seite
  Erinnerungen → Abklingzeitmanager:
  - **Bühne** (`ui/cdstage.lua`, neu) fest oben über dem Bildlauf –
    neue **Vorschau je Seite** in `ui/options.lua` (`pages[i].preview(host,
    Breite)`, `b.pagePrev`, `O.SetPreviewHeight`, `O.PreviewRoom`; nur auf
    ihrer Seite sichtbar). Je Reihe eine Bahn mit der Reihe wie im Spiel
    (`OC.DrawSpells`, `row._preview`: kein Ton, kein Zustand); zu hoch =
    als Ganzes verkleinert (`ST.Fit`, mind. 50 %). Ziehen mit Einfügemarke
    (`ST.Target`, `ST.Track`, `OC.Place`), Hinzufügen per Ziehen aus
    Zauberbuch/Taschen an die Stelle; eine Bühne je Sitzung (`ST.current`).
  - **Auswahl** (`ST.CreateInspector`) gleich darunter: Klick auf eine
    Fähigkeit oder einen Bahnkopf (`ST.Select`, Rahmen `selBox` bzw. helle
    Bahn) zeigt alle Einstellungen – je Fähigkeit Reihe, Darstellung,
    Laufzeit-Balken (wo, was, wenn nichts läuft), Farbe, Leuchten, Rang,
    Ton; je Reihe Symbolgröße, Richtung, je Zeile, Abstand, Balkenlänge/-dicke,
    liegend/stehend, leeren/füllen, Symbol/Name am Balken, nur im Kampf.
    Rechtsklick: Schnellmenü (`ST.Menu`, `OC.RowMenu`).
  - **Vorrat** (`ST.CreatePool`) darunter; außerhalb des sichtbaren
    Bildlaufs nimmt er nichts an (`pool.clip`).
  Allgemeines und die kleinen Helfer stehen unter den Feineinstellungen;
  die alten Regler „Größe: Wichtig/Weitere“, „Anordnung“, „Symbole je
  Zeile“ sind fort (die Auswahl stellt das je Reihe ein; gespeicherte Werte
  gelten weiter als Vorgabe). Mit „Blizzard“ oder „Keiner“ zeigt die Seite
  statt Auswahl und Vorrat nur einen Hinweis.
- Abklingzeitmanager: **Darstellung je Fähigkeit** Symbol oder Balken
  (`ocd.display`), gemischte Reihen (`OC.Layout`, reine Rechnung; `Arrange`
  ordnet Teile verschiedener Größe). Balken: Wirkung (`OC.EffectOf`: eigener
  DoT, eigener Buff aus `BT.active`), dann Abklingzeit (Client offen, sonst
  `OC.EstimateEnd`), dann bereit; unbekannt = leer mit „?“. Farbe der
  Wirkung je Fähigkeit (`ocd.barColor`), neue Farben
  `GameColors.ocdCooldown`/`ocdReady`. Mehrere Wirkungen zugleich
  (`OC.Effects`: `BT.active[..].earlier` + aktuelle) = je eine ein Balken.
  `OC.BuffGroup` erkennt Gruppen auch über den Namen (`g.names`,
  `BT.byId`) – „Falke beschwören“ (Forever, Nummer unbekannt; Spieler mit
  Tooltip: 18 s je Falke, bis zu zwei, 6 s Abklingzeit).
- Abklingzeitmanager: **Laufzeit-Balken** getrennt vom Symbol
  (`ocd.track[key]` = Reihe oder `"self"` direkt daneben, `ocd.trackWhat`
  `effect`/`cd`/`both`, `ocd.trackIdle`, Reihenfolge `ocd.trackOrder`;
  `OC.Track`, `OC.PlaceTrack`, `OC.TrackedInto`, Zeichnen über `AddTrack`
  und `OC.DrawBar(…, what)`). Steht auch, wenn das Symbol „Aus“ ist.
  Laufzeit-Balken haben kein Leuchten und keinen Ton (das macht die
  Fähigkeit selbst); die Vorschau zeigt wartende blass (`b._ghost`).
  Umschalt + Ziehen legt nur den Balken (`ST.Begin(…, track)`), einen
  Laufzeit-Balken in den Vorrat ziehen nimmt ihn weg. Der Zwischenstand
  „Symbol + Balken der Wirkung“ (`display = "both"`, nie veröffentlicht)
  wird einmal zu `track = "self"` (`ocd.trackV`).
- Abklingzeitmanager: **Reihen** neu je Reihe (`m.rowOpt`): Richtung
  (`reverse` zu `vertical`: nach rechts/links/unten/oben, `OC.Direction`,
  `OC.SetDirection`; `OC.Layout(…, rev)` spiegelt in der Zeile),
  `barVertical` (stehende Balken: Symbol unten, Leiste wächst nach oben,
  ohne Namen; `OC.BarSize` gibt dann Dicke × Länge), `barFill`
  (`fill`: Balken füllen sich), `barIcon`, `barName` (`OC.SizeBar`).
- `/wcui speicher`: „Interne Tabellen der Dateien“ – jede Datei unter
  `core/`, `modules/`, `ui/` meldet ihre Tabellen der obersten Ebene am
  Dateiende über `WeintCodex.Hold(datei, function() … end)` an (131
  Dateien, erzeugt aus `local x = {}`-Zeilen); geschätzt wie die übrigen
  Daten. Anlass: das Wachstum lag weder in Fenstern noch in den an
  `WeintCodex` hängenden Tabellen.
- `/wcui speicher` (`ui/kit.lua`): ab 20 s nach dem Betreten der Welt zählt
  jede Anlage eines Fensters, Bildes (`CreateTexture`, `CreateMaskTexture`,
  `CreateLine`) oder Textes, deren Aufrufer in WeintCodex liegt – je Datei
  und Zeile (`K.CountMade`, `K.MadeWhere`; Helfer aus `ui/kit.lua` zählen
  beim Aufrufer). Nachgestellte Haken an `CreateFrame` und an den
  Methodentabellen der gängigen Fensterarten. Anlass: nach längerem Spielen
  106 statt 55 MB nach dem Aufräumen, 2300 Fenster mehr (alle Addons).

### Behoben
- Geländekarte (`ui/navmesh.lua`): auf dem Greifen (`UnitOnTaxi`) startet
  `NV.Path` keine Suche, eine laufende wird verworfen (`NV.OnTaxi`,
  Zähler `NV.stats.taxi`). Anlass: im Flug „Geländekarte“ 71 ms/s, 227 KB/s –
  jede Suche wurde vom Abrücken vom Weg ersetzt, bevor sie fertig war.

- Post (`ui/postal.lua`): der Takt für „An mehrere“ (`PO.multiTick`) läuft
  nur während eines solchen Versands. Anlass: „Post“ 143 Aufrufe/s und bis
  42 KB/s ohne offenen Briefkasten.

## [1.0.8.26] – 2026-11-24

### Geändert
- Gruppenrahmen (`ui/groupframes.lua`): der Kopfrahmen des Schlachtzugs
  entsteht erst im Schlachtzug (`GF.EnsureRaid`, bei `GROUP_ROSTER_UPDATE`
  und im Testmodus ab sechs, immer außerhalb des Kampfes); Anker und Platz
  im Gestaltungsmodus gleich (`Anchor`). Anlass: `/wcui speicher` maß beim
  Einschalten 4057 Fenster, ~25 MB und 289 ms – 40 Knöpfe mit je rund 80
  Teilen auf Vorrat.
- Questhilfe auf der Karte (`ui/questhelper.lua`): `QH.MapIndex` – ein
  Verzeichnis Karte → Quests mit Geber, Abgabe, Ziel, Beutequelle oder
  Questgebiet dort, einmal je Sitzung beim Anmelden. `QH.ForMap` liest nur
  noch diese Quests statt aller 5602. Im Prüflauf je Neuaufbau ~12 MB
  Abfall/60–90 ms → 0,4–0,8 MB/2–4 ms; der Lauf vergleicht das Ergebnis mit
  dem Durchgehen aller Quests. Anlass: „Karte: Questhilfe“ 515 KB/s, 65 ms.
- Fenster-Takt, Schritt „Atlas“ (`HideByAtlas`): Urteil je Atlasname
  einmal (`W.AtlasClass`, neu bei geänderten Listen) statt bis zu 63
  Suchmustern je Bild und Takt. Anlass: „Fenster: CharacterFrame · Atlas“
  bis 17 ms in einem Lauf.
- Berufe (`modules/proftools.lua`): `PRO.SpellIndex` beim ersten
  `PLAYER_ENTERING_WORLD` statt beim ersten eigenen Zauber (im Prüflauf
  25 ms, 5 MB). Anlass: „Berufe-Werkzeuge“ 40 ms in einem Aufruf.
- Questpfeil: Planen, Drehen, Neu bestimmen und Kompass einzeln gemessen.
- Fenster-Takt: die Schritte je Fenster einzeln gemessen
  („Fenster: CharacterFrame · Grau“ …), Anlass: 34,6 ms im Charakterfenster.
- Fenster-Takt (`ui/windows.lua`): `W.Tick` gestaltet je Lauf nur noch EIN
  offenes Fenster (`W.InnerStep`, reihum, Karte als letzter Platz);
  `W.Inner` macht beim Öffnen, Blättern und in Gesprächen weiter alles auf
  einmal. Anlass: `/wcui speicher` meldete 28,5 ms in einem Aufruf.
- Erfahrungsbalken (`ui/xpbar.lua`): `XB.QuestXP` rechnet einmal je
  Ereignis statt je Abfrage (zweimal je Ereignis); Schübe von
  Questereignissen zeichnen einmal nach 0,2 s. Anlass: 26,5 KB/s Abfall.
- `/wcui speicher` (`ui/kit.lua`): `K.HeldSize` betritt keine Fenster und
  Bilder mehr (`K.IsWidget`, Griff an `[0]`) – „UIAuction ~15 MB“ war das
  Auktionshaus des Spiels. Neu: Kosten je Teil beim Einschalten
  (`K.enableCost`: Speicher mit Abfall, Zeit, Fenster über einen
  nachgestellten Haken an `CreateFrame`) und Teilschritte je Fenster
  (`K.MeasureSub`, nicht in der Summe).

## [1.0.8.25] – 2026-11-24

### Behoben
- Bosspunkte der Dungeonkarte blieben leer (1.0.8.23 schwarz, 1.0.8.24 beige):
  `art.file` aus `data/artwork.lua` ist relativ zu `media/`
  (`dungeons/<Dungeon>/<Boss>`); `ui/dungeonmap.lua` setzte ihn ohne
  `Interface\AddOns\WeintCodex\media\` und mit Schrägstrichen – das Spiel
  fand die Datei nie. Die Maske war nicht die Ursache. Jetzt voller Pfad wie
  in `core/ui.lua`; der Lauf prüft ihn.

## [1.0.8.24] – 2026-11-24

### Behoben
- Bosspunkte der Dungeonkarte blieben schwarz (Bild aus dem Spiel,
  Alcaz Island Prison): das Bild lag hinter einer Maske
  (`CreateMaskTexture` mit `disc_hd`), die im Spiel nichts zeigte. Jetzt
  fertig runde Bilder ohne Maske: `media/dungeons/<Dungeon>/<Boss>_pin.tga`
  (64 × 64, Ecken durchsichtig, oben links wie `media/ui`), erzeugt von
  `.github/scripts/make_boss_pins.py` aus den eigenen Bossbildern (252).
  `data_test.lua` prüft je Bossbild das runde.

## [1.0.8.23] – 2026-11-24

### Behoben
- Routenplaner kippte unterwegs (Beta-Test: Buch im Hinterland – „Flug zur
  Zuflucht“, nach ein paar Schritten „Flug ins Hinterland“). Gemessen über
  alle Allianz-Flugpunkte des Kontinents mit dem Pfeil folgend: vorher
  Wechsel, jetzt keiner. Drei Ursachen: (1) die Fußweg-Schätzung
  „Wegstrecke zwischen festen Orten minus Abstand“ wuchs, wenn man auf das
  Ziel zulief, und sprang, wenn der nächste feste Ort wechselte – jetzt
  Umwegfaktor (Wegstrecke ÷ Luftlinie) gewichtet über alle festen Orte im
  Umkreis, mal der eigenen Luftlinie (`RT.Detour`), stetig; Berg-Schutz
  (Gnomeregan) und Teldrassil-Regel bleiben; (2) Hysterese in `RT.Plan`: eine
  neue Route löst nur ab, wenn sie von der jetzigen Lage aus nachgerechnet
  ≥ 45 s und ≥ 12 % schneller ist (`RT.Remaining`, `RT.StillGood`);
  (3) Geschwindigkeit = schnellste gesehene der Sitzung (max. 14, nicht im
  Flug) statt der jetzigen. Ob Zuflucht oder Nistgipfel im Hinterland
  wirklich schneller ist, kann der Planer ohne Gelände nicht sicher sagen –
  er bleibt jetzt aber bei seiner Wahl.
- Seite „Bücher“ brach ab (Fehlerbericht 1.0.8.22: `core/navigation.lua:2142:
  attempt to call a nil value` in `GetItemInfo`): der Baustein `itemlist` des
  Detailbereichs rief das globale `GetItemInfo`/`GetItemIcon`/
  `GetItemQualityColor` – auf Forever gibt es nur `C_Item`. Neu
  `WeintCodex.ItemInfo`/`WeintCodex.ItemQualityColor` (C_Item zuerst, alles
  über `pcall`), auch in `modules/materials.lua`. Die Attrappe kannte das
  globale `GetItemInfo`, deshalb fiel es nicht auf; der Lauf prüft es jetzt
  ohne.

### Neu
- Questgegenstände prüfen (Wunsch: Quest Item Cleaner Forever „muss auch in
  Codex vorhanden sein“; dort „All Rights Reserved“ – nur das Verhalten,
  eigener Code): `ui/questitems.lua`, Tooltip und Seite „Taschen“ →
  „Questgegenstände“ (Leiste je Zustand, Klick = Regel „behalten“).
  Vorsichtig: unklar ist nie „kann weg“, gelöscht wird nichts. Bestand:
  `data/questdb.lua` mit `qi` (Gegenstand → Quests) und `rq` (wiederholbar),
  erzeugt von `import_questdb.py` aus derselben QuestieDB wie bisher.
  Doku: `docs/systems/ui.md`, *Questgegenstände prüfen*.
- Klassenquests: Belohnungen im Detailbereich (Klick auf eine Quest), fest /
  zur Wahl / „in Forever dazu“, Name und Symbol vom Client; Vergleich nur nach
  Gegenstandsstufe gegen den angelegten Platz (`CQ.Compare`, Plätze über
  `GetInventorySlotInfo`), Hinweis „Belohnung besser als angelegt“ in der
  Liste. Keine Wertung von Werten (kein Sim). Forever-Belohnungen:
  `data/classquests_rewards.lua`, erzeugt von
  `.github/scripts/import_classquest_rewards.lua` aus OneForAll 6.2.13
  (GPL-3.0, nur Daten; dort QuestieDB Forever) – nur, was dem Bestand fehlt
  (5 Quests, z. B. Totem der geladenen Flammen, Götze der wechselnden Gezeiten).
  Klick auf eine Quest öffnet nicht mehr die Karte; dafür der Knopf rechts.
- Dungeonjournal: Questgeber auf der Karte für 113 weitere Quests, 5 Punkte
  versetzt (Stockade 386/388, Dalaran 92457/92458/96984 – in Forever an
  anderer Stelle als in den Classic-Berichten); 199 bestehende Punkte stimmen
  mit Forever überein (≤ 5 % der Kartenbreite). Quelle: der eigene
  Questbestand (QuestieDB Forever: Geber je Quest, Lagen der NPCs/Objekte),
  erzeugt von `.github/scripts/import_questgivers.lua` →
  `data/dungeon_questgivers.lua`. Geber in Instanzen, Quests aus Beute und 25
  Geber ohne Lage in Forever bleiben ohne Punkt. Quests ohne Gebertext
  bekommen „Beginnt: Name, Gebiet“.
- Dungeonkarte: Bosspunkte mit dem eigenen Bossbild (`WeintCodex.Art.Boss`,
  quadratischer Ausschnitt um `focusX` des Banners, rund maskiert über
  `disc_hd`), 40 statt 26 px bei 100 %, Nummer auf eigener Plakette unten
  rechts. Ohne Bild oder ohne Maske im Client: der bisherige Punkt.
- Addon-Liste: `## IconTexture` mit dem Logo (`media/ui/logo_64`) statt des
  roten Fragezeichens. Den Ordner „WeintCodex Töne“ schreibt die Companion.

## [1.0.8.22] – 2026-11-24

### Neu
- Bücher der Bibliothek: Belohnungen je Stufe im Detailbereich der Seite
  (Wunsch mit Bild aus dem Spiel: „Belohnung für 25 Bücher aktualisieren“).
  Die Gegenstände standen schon richtig im Bestand (277254, 277258, 277260 –
  Bogen, Wappen, Nachtlicht), die Seite zeigte sie nur nie; jetzt als
  `itemlist`, Name und Symbol vom Client.
- Stufe für 30 Bücher (Quest 84394, Wahl aus 281637, 281636, 277202, ab
  Stufe 50, abzugeben beim Magierlehrer Jennea Cannon / Oran Snakewrithe):
  nur aus Naowh Forever 1.4.9 (`NaowhForever_Discovery/Data/Books.lua`,
  dort „reported“), übernommen im Importer
  (`.github/scripts/import_foreverguide.py`, `NF_LIBRARY_*`), nur Fakten.

### Geändert
- Mindeststufen: 25 Bücher ab 35 (Naowh Forever und OneForAll; ForeverGuide
  sagt 30), 20 Bücher ab 20 (nur Naowh). `LB.Progress` meldet eine erreichte,
  aber zu frühe Belohnung als `wait` statt `claim`; ohne Stufe vom Client
  gilt sie als erreicht. `LB.TurnIn` nennt, wo abzuholen ist; die Startseite
  nutzt es.

## [1.0.8.21] – 2026-11-24

### Neu
- Bosse auf den Dungeonkarten, zweite Quelle (Wunsch: „Info_Updates …
  Instanzenkarten inkl. Bosse und Position – erkennen, wo die Bosse sind“):
  Naowh Forever 1.4.9 (`NaowhForever_DungeonJournal/Data/Maps.lua`, „all
  rights reserved“) – übernommen nur die Lage je Boss (NPC-Nummer über
  `BossNpcs`/`ForeverBossNpcs`), kein Code, kein Bild. Jedes Naowh-Bild
  wird per Bildabgleich (`.github/scripts/register_naowh_maps.py`, OpenCV
  ECC affin) auf unsere Ebenen gelegt; unsere klassischen Ebenen aus den
  Kacheln des Clients (wago.tools). Fast alle Ebenen pixelgleich (cc ≥ 0,99);
  Scholomance und vier Tempel-Ebenen nutzen andere Bilder (cc < 0,9) und
  fallen weg. Abgleich mit der Spieltabelle (1.0.8.20): 105 von 111
  gemeinsamen Bossen auf derselben Ebene, Median 0,6 % der Kartenbreite
  auseinander. Regel in `import_mappins.py`: gleiche Ebene und ≤ 10 % →
  Spieltabelle; Widerspruch → kein Punkt (Ring of Law, Mr. Smite,
  Lethtendris, Mother Smolderweb, Tinkerer Gizlock, Roogug, Agathelos,
  Charlga Razorflank, Baron Silverlaine, Commander Springvale); nur Naowh → Naowh
  (`community`). 212 Bosse (116 Spieltabelle, 96 Naowh). Blackmaw Hold hat
  in keiner Quelle Punkte.
- Punkte auch auf den gezeichneten Karten; Tooltip nennt die Herkunft
  („Lage aus Classic“ / „Lage von Spielern gesammelt“).

### Daten (Info_Updates, 24.11.2026)
- Import-Skripte neu gelaufen: Naowh Forever 1.4.9 (Daten vom 20.11.,
  Build 1.60.1.71037; Dungeon-Journal +12 KB, Berufe, Lehrer, Stadt-Pins
  +41 Zeilen, Questziele, Debuffs, Talente, Feldbuch), AtlasLootClassic für
  Forever 1.60.1 (`data/loot.lua`), QuestieDB 1.1.5 mit Questie 12.13.0
  (`data/questdb.lua`: 5602 Quests, 4563 NPCs, 1021 Objekte),
  Rezeptherkünfte (`data/recipe_sources.lua`). ForeverGuide 1.39.22: Daten
  unverändert gegenüber 1.36.0, nur die Versionsangabe.
- Nicht übernommen: ForeverDungeonJournal 2.1.5 (keine Lizenz), Naowh BiS
  und AtlasBIStooltips (keine BiS, siehe CLAUDE.md), Naowh Market/
  AuctionData (fremde Preise), QuestieTrace (Werkzeug).

## [1.0.8.20] – 2026-11-24

### Neu
- Bosse auf den Dungeonkarten (`ui/dungeonmap.lua`, Wunsch: „auf den
  Dungeon Maps genau positioniert die Bosse; mit Rechtsklick ins
  Dungeonjournal von Codex – die Bosse und wo sie sind in Codex
  enthalten“): `data/dungeonpins.lua`, **erzeugt** von
  `.github/scripts/import_mappins.py` aus den Spieltabellen
  JournalEncounter (Lage des Bosses auf der Kartengrafik), UiMapXMapArt und
  UiMapArtTile (Classic- und aktuelle Fassung, über wago.tools). Ein Punkt
  steht nur, wo die Kartengrafik aus genau denselben Bilddateien besteht wie
  die Ebene in `data/dungeonmaps.lua`. Zuordnung über den Namen,
  `ALIAS` für denselben Kampf unter späterem Namen (Sneed, The Lost Dwarves,
  Nekrum & Sezz'ziz, Ring of Law, Stratholme). 126 Bosse in 16 Instanzen;
  keine in Ragefire, Verlies, Scharlachrotem Kloster, Scholomance
  (Classic-Bosse) und den gezeichneten Forever-Karten – dort kennt das
  Kompendium nur die Bosse späterer Fassungen. Herkunft `classic`. Kein
  Addon kopiert (ForeverDungeonJournal hat keine Lizenz – nur das
  Verhalten). Punkt: goldener Ring mit Reihenfolge, Tooltip, Rechtsklick
  `DungeonPages.Select(dungeon, boss)`; Größe `dungeonPinSize` (0–150 %,
  0 = aus) auf der Komfortseite „Karte“.
- Dungeonkarte über Karten anderer Addons (Ebene mindestens `DM.LEVEL` 9300).
- `CL.CurrentDungeon` findet den Dungeon auch, wenn der Kartenname vom
  Codex-Namen abweicht („Deadmines“ / „The Deadmines“).

## [1.0.8.19] – 2026-11-23

### Behoben (Verdacht, nicht im Spiel bestaetigt)
- Angeln mit einer Taste (`ui/fishing.lua`, Rueckmeldung: „F wirft nicht
  aus, sondern nutzt die Faehigkeit auf F“): `FI.Apply` setzte die
  Vorrang-Belegung nur bei geaendertem Wunsch (`state.applied`). Laedt das
  Spiel die Tastenbelegung neu (`UPDATE_BINDINGS`), wird jetzt neu gesetzt;
  `PLAYER_EQUIPMENT_CHANGED` prueft jeden Platz statt nur Platz 16.
- `/wcui angeln` (`FI.Report`): Schalter, Taste, Haupthand mit Klasse/
  Unterklasse und ob als Angel erkannt, Zauber, gewollt/gesetzt, was die
  Taste gerade ausloest (`GetBindingAction(key, true)`).

## [1.0.8.18] – 2026-11-23

### Behoben
- Spielerrahmen und Zauberbalken „verschwinden“ (Bericht `/wcui rahmen`
  des Spielers: „In Gruppe ausblenden: ja · Treiber aktiv: ja“): die
  Ursache ist die Einstellung `player_hideInGroup` (1.0.5.12) – in jeder
  Gruppe blendet der Sichtbarkeits-Treiber den Rahmen aus. Der eigene
  Zauberbalken war ein Kind des Rahmens und verschwand mit, waehrend der des
  Spiels durch `replacePlayerCast` versteckt blieb – in der Gruppe gab es
  gar keinen. Der Zauberbalken des Spielers liegt jetzt an `UIParent`
  (Anker am Rahmen, Ebene darueber) und bleibt sichtbar.
- `/wcui rahmen` nennt „In Gruppe ausblenden“ mit Weg zum Abschalten.

### Geaendert
- Erinnerungen (Wunsch: „Waffenverzauberung individuell einstellbar, bis
  1 min vor Ablauf“): `weaponMinutes` (1–30 min, ab Werk 5) gab es seit
  langem, aber unter „Anzeige“. Jetzt eigener Abschnitt „Waffe“ auf der
  Seite „Regeln“.

## [1.0.8.17] – 2026-11-23

### Neu
- `/wcui rahmen` (`UF.FrameReport`, Rueckmeldung: „Spielerfenster und
  Zauberbalken verschwinden haeufig, auch nach Neustart und Aus/An der
  Module“): Schalter, gezeigt/sichtbar, Deckkraft (auch wirksam), Lage und
  Bildschirm, Gruppen-Treiber, Ruhe und Kampf (Zustand, `fade_player`),
  Spielerrahmen des Spiels. Ursache nicht reproduziert – der Bericht soll
  sie zeigen. Verdacht: „Ruhe und Kampf“ mit `fade_player` nahe 0 (wirkt
  genau ausserhalb des Kampfes, ist eine Einstellung und ueberlebt daher
  jeden Neustart; der Zauberbalken haengt am Spielerrahmen).
- `/wcui rahmen zurück` (`UF.RescueFrame`): Standardplatz, volle Deckkraft,
  verwaister Gruppen-Treiber geloest; aendert keine Einstellung.

## [1.0.8.16] – 2026-11-23

### Behoben
- Berufe doppelt (`modules/professions.lua`, Rueckmeldung: „bei den Berufen
  ist das aehnlich“ – nach dem doppelten Gold): eine Anmeldung ohne Realm
  legte `professions["Shooty-"]` neben `professions["Shooty-Realm"]` an.
  `PRO.Dedupe` beim Einloggen legt zusammen, mit denselben Regeln wie
  `IV.Dedupe` (gleicher Name, Realm gleich nach `Names.RealmKey` oder leer
  bei genau einem echten Realm): Rezepte und Namen vereint, je Beruf der
  juengste Scan, Fertigkeiten vom juengeren Stand. Verschiedene Realms
  bleiben getrennt.
- `IV.RealmKey` ist jetzt `WeintCodex.Names.RealmKey` (`core/names.lua`),
  von Bestand und Berufen gemeinsam genutzt.

## [1.0.8.15] – 2026-11-23

### Geaendert
- Taschen (`ui/bags.lua`, Rueckmeldung: „Questitems haben keinen richtigen
  Hinweis mehr“ – seit 1.0.8.14 traegt nur der Quest-Starter das „!“):
  Questgegenstaende mit Rand in Gold `BG.QUEST_EDGE` (2 px statt 1) und
  ruhigem goldenem Schimmer auf dem Symbol (`BG.QUEST_TINT`, additiv);
  Quest-Starter pulsieren weiter, ohne den Schimmer.
- „Was ist aus?“ (`ui/offlist.lua`, Wunsch: „die neuen Funktionen muessen
  drin sein“): Schalter mit `feature = true` gelten als Funktion, auch wenn
  ihre Beschriftung mit „Nur“ beginnt oder „ausblenden“ enthaelt. Markiert:
  „Nur Quests des Gebiets“, „Nur Quests des Dungeons“, „Chat/Questliste im
  Kampf ausblenden“, „Fehlermeldungen im Kampf ausblenden“, „Knopf zum
  Ausblenden des Chats“. Einschraenkungen anderer Funktionen bleiben draussen.
  Test mit eingeschalteter Oberflaeche (vorher lief der Teil ohne sie).

## [1.0.8.14] – 2026-11-22

### Geaendert
- Taschen (`ui/bags.lua`, Wunsch: „Quests, die man erst anklicken muss,
  besser erkennen – vielleicht blinken“): Gegenstaende mit Quest-ID und
  `isActive == false` (`BG.QuestInfo`, bisher berechnet, aber ungenutzt)
  pulsieren in Gold (Schein + Flaeche, Alpha-Animation der Engine,
  `BG.SetStartPulse` startet nur bei Wechsel) und tragen das „!“; andere
  Questgegenstaende nur noch den goldenen Rand. Schalter `questStartPulse`,
  ab Werk an (auf Wunsch).

- Ringmenues (`ui/rings.lua`, `ui/reminderpick.lua`, Wunsch: „zu pixelig“):
  statt `Interface\Common\CommonMaskCircle` (kleine Maske des Spiels, harte
  Kante, auf ~250 px gezogen) eigene Kreise `media/ui/disc_hd.tga` (256 px,
  weiche Kante) und fuer Halo/Schein der Wahl `glow_hd.tga` (128 px,
  Verlauf), erzeugt von `.github/scripts/make_ui_media.py`
  (`make_ring_media`). Halo `RG.HALO` 0.35 statt 0.10 (Verlauf statt Scheibe).

- Questliste (`ui/questtracker.lua`, Wunsch: „mit den Quests fuellen, die ich
  im Land habe, wo ich bin; beim Wechsel automatisch – optional“): Schalter
  `zoneOnly` (ab Werk aus). `QT.ApplyZone` verfolgt genau die Quests mit
  Ueberschrift = Gebiet (`GetRealZoneText`) oder `isOnMap`; neu bei
  `ZONE_CHANGED_NEW_AREA`, `PLAYER_ENTERING_WORLD`, `QUEST_ACCEPTED`,
  `QUEST_REMOVED`, `QUEST_TURNED_IN` (gebuendelt, nach dem Kampf). Vorherige
  Auswahl je Charakter in `zoneBefore`, beim Ausschalten zurueck. Dungeonfilter
  hat Vorrang; die einmalige Reparatur laeuft mit dem Schalter nicht.
- Runenfolge (`ui/flightgames.lua`, Wunsch: „Toene besser“): neu gerechnet
  von `.github/scripts/make_rune_sounds.py` – Kristallklang (Obertoene,
  Chorus, FM-Anschlag, 6 ms Einsatz) auf G4/C5/E5/G5 statt Sinus-Glocken auf
  C5–C6, Stereo mit kleinem Hall (Schroeder), Arpeggio fuer „geschafft“,
  zwei weiche Toene abwaerts statt Schwebung fuer „Fehler“. Dateinamen gleich.

### Behoben
- „Loeschbestaetigung ausfuellen“ (`ui/comfort.lua`, Wunsch: „beim Loeschen
  von Questgegenstaenden muss wirklich noch eine Nachfrage kommen“): fuellte
  auch `DELETE_GOOD_QUEST_ITEM` aus. Jetzt nur `DELETE_GOOD_ITEM`
  (`QoL.FILL_DELETE`); Questgegenstaende behalten die volle Nachfrage des
  Spiels. Ausmisten (`ui/bagtriage.lua`) nahm Questgegenstaende schon nie.
- Flugpunkt-Erinnerung (`ui/qolextra.lua`, Bildschirmfoto: „Flugpunkt in der
  Naehe: zzOLDRiverglades, Farholde Keep (510 m)“ im Vorgebirge des
  Huegellands, im Flug): `C_TaxiMap.GetAllTaxiNodes` liefert stillgelegte
  Punkte mit; `QX.DeadNode` (`^zz`, „deprecated“, „unused“) nimmt sie aus
  Entfernung und Name und loescht frueher Gemerktes beim naechsten Lesen der
  Flugkarte. `QX.CheckFlightNear`/`QX.CheckFlight` schweigen auf einer
  Flugroute (`UnitOnTaxi`).
- Gold und Taschen doppelt (Bericht: „seit der Aenderung am Client am Freitag“, Zeilen
  „Shooty“ und „Shooty-“): derselbe Charakter unter zwei Schluesseln.
  `IV.Dedupe` (`ui/inventory.lua`, beim Einloggen) legt zusammen bei gleichem
  Namen und gleichem Realm nach `IV.RealmKey` (ohne Gross/Klein, Leerraum,
  Bindestrich, Apostroph, unsichtbare Zeichen) oder bei leerem Realm und genau
  einem anderen echten; behalten wird der zuletzt gelesene. Verschiedene
  Realm-Namen nie. `WeintCodex.Names.Blank`: ein Realm aus Leerraum/
  unsichtbaren Zeichen gilt nicht (`core/names.lua`). `/wcui bestand` listet
  jeden Charakter mit Realm in Anfuehrungszeichen und Laenge. Dieselbe Regel
  in der Companion 1.0.9 (`core/inventory.py` `dedupe`). Ursache nicht
  bestaetigt: ob der Realm leer oder anders geschrieben war, zeigt erst der
  Bericht.

## [1.0.8.13] – 2026-11-22

### Geaendert
- Befehle (Wunsch: „alle Befehle mit Ausgabe in einem Popup wie /wcui
  pruefen“): `K.RunCommand` (`ui/report.lua`) faengt `print` ein, solange
  `/wc` (`WeintCodex.Slash`) oder `/wcui` (`O.Slash`) laeuft, und zeigt das
  Gesammelte im Bericht (`K.ShowReport`), Praefix `[WeintCodex]` und Farben
  weg. Ohne Ausgabe kein Fenster; oeffnet der Befehl selbst einen Bericht,
  stehen seine Zeilen oben darin; bei Fehler ist `print` wieder das alte.
  Was ein Befehl spaeter (Timer) schreibt, bleibt im Chat. Berichtsfenster
  jetzt `solid`.

### Behoben
- Buff-Essen-Erinnerung (Spieler: „geht nicht in der offenen Welt“,
  `/wcui essen` sah die Fische als `xp`): `R.BagItemKind` merkte sich ein
  „kein Buff“ fuer die ganze Sitzung, auch aus einem Tooltip, der beim
  frisch Gelooteten erst nur den Namen hat. Jetzt ohne Zeile
  „Benutzen:“/„Use:“ unbekannt (`nil`, naechster Takt fragt wieder), und
  jedes „kein Buff“ gilt nur `R.BAG_NO_TTL` (60 s). Dass der Spieler den
  Zusammenhang mit der Ruhezone sah, erklaert das nicht sicher – nicht im
  Spiel bestaetigt.
- `K.PaintKachel`: `solid` verhinderte im Aussehen „Transparent“ nur das
  Absenken unter die Deckkraft des Aussehens – der Grundwert war aber schon
  diese Deckkraft (45 %), also blieb jede `solid`-Kachel ohne eigenes
  `alpha` durchsichtig („Was ist aus?“, Hilfe, Designwechsel, Teilen unter
  Bequem; im Spiel gemessen). Jetzt mindestens `K.SOLID_ALPHA` (0.96).
  Test misst die gemalte Deckkraft.

## [1.0.8.12] – 2026-11-22

### Behoben
- „Was ist aus?“ (`ui/offlist.lua`), Treffer der Einstellungssuche
  (`ui/options.lua`) und der Hilfe (`ui/help.lua`): die Hover-Flaeche lag
  in der Ebene `HIGHLIGHT` – die liegt ueber `OVERLAY`, also ueber dem Text –
  und war deckend (`surface2`), Name und Pfad verschwanden unter der Maus.
  Jetzt `BACKGROUND` mit OnEnter/OnLeave. Neuer Test sucht deckende
  HIGHLIGHT-Flaechen im ganzen Code.
- „Was ist aus?“ und Hilfe: Kachel `solid`, im Aussehen „Transparent“ nicht
  mehr durchscheinend.

### Hinzugefuegt
- Wappenrock (`TabardFrame`, `ui/tabard.lua`) im Codex-Design, Gold, aus
  Bausteinen nach `/wcui fenster` (1.0.8.11): Metall und Streifen ueber den
  allgemeinen Durchlauf, Zierrahmen 136862/136863 weg, Leisten 131143 und
  Geld 525911 flach, Innenflaechen 374154/374155. Wappen, Modell, Pfeile,
  Drehknoepfe bleiben.

## [1.0.8.11] – 2026-11-22

### Geaendert
- Suche (Wunsch: „intelligenter, auch Saetze verstehen“): neue gemeinsame
  Regel `core/searchtext.lua` fuer Titelleiste (`core/search.lua`),
  Einstellungen (`O.Search`/`O.SearchScored`) und Hilfe (`H.Search`).
  Fuellwoerter `ST.FILL` fallen weg, `ST.SOFT` („einstellen“, „anzeigen“ …)
  nur, wenn sonst etwas bleibt; Treffer als ganzes Wort, Schlagwort
  (`HelpData.SYNONYMS`), Stamm (`ST.Stem`) oder Tippfehler (ein Zeichen,
  ab 5 Buchstaben, zweiter Durchgang bei < 3 Treffern, nicht fuer grosse
  Listen); bei mehr als zwei Woertern reichen 60 % (`ST.NEED`); Wertung
  nach Feld (Name 3, Ort 1,5, Beschreibung 1) mit Bonus fuer die ganze
  Frage im Namen, `ST.Rank`. Die Titelleiste zeigt jetzt bis zu 10 Treffer
  und findet auch Hilfetexte (HILFE) und Einstellungen (EINSTELLUNG).
- Hilfe „Entdecken“ nennt die Ruf-Belohnungen; neue Schlagwoerter (Geld,
  Fraktion, Ruestmeister, Level, Mount, Brief).

### Neu
- „Was ist aus?“ (Wunsch: Knopf unter Allgemein, der auflistet, was nicht
  aktiviert ist, und dort einschalten): `ui/offlist.lua`, Knopf neben
  „Deckkraft“ und `/wcui aus`. Gelistet: Hauptschalter der Oberflaeche
  (dann ohne ihre Module), Module, die aus sind, und Hauptschalter laufender
  Module (Schalter ohne `disabled`, nicht unter „Erweitert“, keine
  Abschalter „…ausblenden/abschalten“, keine Einschraenkungen „Nur/Auch/Für
  alle …“). „Einschalten“ nutzt Lese-/Schreibweg aus dem Mitschrieb
  (`Recorder:Add` speichert jetzt `spec` und `store`), Neuladen-Hinweis mit
  Knopf, Filter mit der Suche von 1.0.8.11, Klick auf die Zeile oeffnet die
  Seite. „Weiche Schatten“ unter „Erweitert“ (15 sichtbare Einstellungen).

## [1.0.8.10] – 2026-11-21

### Geaendert
- Ruf-Belohnungen (Bild: Kopierfenster mit `#274745`, Preisen „1 10 42“,
  „du: 1“, Fraktionen der Gegenseite): statt `K.ShowReport` eine Seite unter
  „Entdecken“ (`modules/reppage.lua`, Eintrag „Ruf-Belohnungen“ in
  `SidebarItems`). Fraktionen nach Ruf sortiert, Klick klappt die
  Belohnungen auf (Symbol, Name/Qualitaet ueber `LootBook.Info`, Rufstufe,
  Preis mit Muenzen, Tooltip, gruen = schon kaeuflich); Detailbereich mit
  Ruestmeister, Karte, Questpfeil. Hasserfuellt (`reaction` 1) = andere
  Seite, ausgeblendet und gezaehlt. `FJ.STANDING` kennt 1–3. Knopf am
  Ruffenster und `/wcui ruf` oeffnen die Seite (`BP.OpenRep`).

### Behoben
- Buecher-Seite: `PaintProgress` rief `t:Hide()` auf den Marken
  (`{ mark, text }`) – Abbruch, sobald der Client den Stand nicht nannte.

## [1.0.8.9] – 2026-11-21

### Behoben
- Suche im Wechsel (Kraeuter/Erz): „der Inhalt der Leisten bewegt sich die
  ganze Zeit, wie ein Timer“ (Meldung, Kriegerin; weg mit Wechsel aus).
  Jeder Wechsel ist ein Zauber, das Spiel zeigt die globale Abklingzeit auf
  jedem Aktionsknopf. `GT.HideGcd`: nach dem eigenen Wechsel (nie im Kampf)
  werden Spiralen bis `GT.GCD_MAX` s, die mit dem Wechsel begannen, bis zu
  dessen Ende auf Deckkraft 0 gesetzt, danach zurueck; Schalter
  `gatherHideGcd` (ab Werk an, Erweitert). Die Abklingzeit selbst bleibt.
- Kein Wechsel, solange ein lebender Gegner im Ziel ist (`GT.HostileTarget`,
  Pause „Gegner im Ziel“) – sonst kostete der Wechsel beim Angriff die
  globale Abklingzeit.

## [1.0.8.8] – 2026-11-21

### Behoben
- Pfeiltasten in der Chatzeile holten nichts zurueck (Meldung: Gilde
  geschrieben, gesendet, Pfeil hoch - leer). `EV.ApplyArrows` stellte nur
  beim Anmelden `SetAltArrowKeyMode(false)` und verliess sich auf den
  Verlauf des Spiels; der antwortet auf Forever nicht, und die Zeile stellt
  die Pfeile beim Schreiben zurueck. Jetzt eigene Liste (`EV.hist`, 10
  Zeilen, nur Sitzung, nie gespeichert) mit Art/Ziel, Pfeile bei jedem
  `OnEditFocusGained` frei, `OnArrowPressed` holt zurueck; Befehle (`/...`)
  nicht, im Kampf nichts. Ausgeschaltet gilt wieder die Pfeil-Einstellung
  des Spiels von vorher. Verhalten wie OneForAll (GPL-3.0), eigener Code.
- Automatische Questannahme hakte manchmal (Meldung: „dann geht es nicht
  weiter“). Bis 1.0.8.7: `AcceptQuest` einmal, Fenster nach 0,1 s blind zu
  (Quest evtl. nicht angenommen), Schliessen sah nur den `QuestFrame` (im
  Codex-Stil blieb die Detailseite stehen), Abgeben/Belohnung fragten nur
  einmal. Jetzt `EV.TryAccept`: bis `EV.ACCEPT_TRIES` Versuche, geschlossen
  erst nach Bestaetigung (Questlog oder `QUEST_ACCEPTED`), sonst bleibt das
  Fenster offen; `EV.QuestPage` kennt auch `DL.state`; Abgeben/Belohnung
  fragen nach `EV.RETRY` noch einmal, `QUEST_ITEM_UPDATE` fasst nach;
  Quests, die das Spiel selbst annimmt, nur bestaetigt.

### Daten
- Neu abgeglichen: OneForAll 6.2.13 (Kraeuter je Gebiet, Wildtierlagen,
  eine Klassenquest-Fraktion, Reagenzhaendler, eine Dungeonquest weniger),
  QuestieDB 1.1.3 mit Questie 12.11.1 (`data/questdb.lua`: 59 Quests neu,
  8 weg, 234 geaendert, meist deutsche Namen und Ziele; `data/recipe_sources.lua`),
  SkillUp Forever 1.14.17 mit Naowh Professions 1.4.4 (25 Rezepte mehr in
  `P.SU_RAW`). QuestieTrace sammelt nur Daten - nichts zu uebernehmen.
- Naowh Professions 1.4.4: `data/professions_nf.lua` (15 Rezepte als vom
  Lehrer, Herkunft weiterer Rezepte), `data/proftrainers_nf.lua` (Raenge
  einzelner Lehrer: Shurome lehrt Alchemie nur bis Rang 2, Verzauberkunst
  Kitta Firewind/Hgarth/Vanessa Sellers bis Rang 3). `import_naowh_prof.py`
  liest Reagenzien jetzt auch mit dem neuen Feld `made`.

## [1.0.8.7] – 2026-11-21

### Behoben
- Codex-Knopf der Titelleiste lag im Auktionshaus ueber „Preise scannen“
  (Bild). Neues Feld `after` je Eintrag in `CL.LINKS`: steht dort schon ein
  eigener Knopf, beginnt `CL.Arrange` die Reihe links davon (Breite zaehlt
  fuer `CL.TitleFits`); `AP.EnsureButton` ordnet nach dem Anlegen neu.

## [1.0.8.6] – 2026-11-21

### Behoben
- Auktionshaus-Scan nach dem Patch des Clients (Meldung): kamen beim
  Vollscan Angebote, aber kein lesbarer Wert (`GetReplicateItemInfo` geheim
  oder Fehler), endete der Scan mit „nichts erhalten“. Jetzt zaehlt
  `ReadBatch` geheime/fehlerhafte Zeilen, schreibt den Grund ins Protokoll,
  setzt `store.noReplicate` und liest ueber die Suche weiter
  (`AP.StartBrowse`). Ob das die Ursache im Spiel ist, ist nicht gemessen.
- „Blockiert: SendChatMessage()“ aus `ChatFrameEditBox` (Kampf, Dungeon,
  Messenger offen): `MS.OnEnterKey`/`MS.OnReply` nahmen der Chatzeile den
  Fokus (`TakeFocus`/`SafeFocus`), `OpenGameReply`/`ToGameChat` oeffneten sie
  (`OpenChat`) – aus Addon-Code, die Zeile galt als verunreinigt. Im Kampf
  (`MS.Fighting`) jetzt keiner dieser Wege; nicht Gesendetes bleibt im Feld
  des Messengers, ein Hinweis je Kampf. Nicht im Spiel geprueft, ob auch eine
  Beruehrung ausserhalb des Kampfes noch nachwirkt.

## [1.0.8.5] – 2026-11-21

### Entfernt
- „Layer wechseln“ (`ui/layer.lua`, seit 6.62.0.0; Wunsch des Besitzers:
  „Layer Swap ist nicht mehr möglich“): Modul, TOC-Eintrag, Hilfetext
  `minimap/layer` und Pruefung entfernt. Damit entfaellt die dritte Ausnahme
  nach aussen (Kanal `layer`, Praefix `LayerSwap`, CLAUDE.md).

## [1.0.8.4] – 2026-11-20

### Behoben
- HoTs an den Gruppenrahmen wieder weg (Meldung): `Obj:AutoCheck` zaehlte
  Auren mit, die das Feld mit Absicht ausblendet (`exclude`, z. B.
  `GF.NOISE` an den Buff-Feldern) – „Spiel nennt 1, gezeigt 0“ hiess
  „Container kaputt“, `engineBroken` schickte ALLE Felder auf den alten Weg,
  im Kampf geheim, HoT-Felder leer. `ApiCount(unit, filter, exclude)` zaehlt
  sie nicht mehr; Felder mit Zauberliste (`spells`) folgen dem allgemeinen
  Rueckfall nie (nur ihrem eigenen `SpellCheck`).
- Klickzauber: Feld „Taste zuweisen“ nahm beim Scrollen der Seite das
  Mausrad (`OnMouseWheel` bei blossem Darueberfahren). `CC.ArmWheel`: erst
  nach einem Klick ins Feld, beim Verlassen wieder aus.
- Taschen, gemeinsame Ansicht: Luecken nach „Sortieren“ (Spezialtaschen,
  Sortierung von rechts). Schalter `compact` (ab Werk an): `BG.Order` stellt
  belegte Plaetze nach vorn, leere ans Ende, bei
  `GetSortBagsRightToLeft` umgedreht; Plaetze bleiben an ihrer Taschenstelle.
- Runenfolge ohne Toene (Rueckmeldung): `R.Sound` spielt je Rune einen
  eigenen Glockenton (C5, E5, G5, C6) beim Abspielen und Klicken,
  `rune_ok` nach einer Runde, `rune_fail` beim Fehler; Schalter
  `flightGamesSound`. Toene gerechnet mit `.github/scripts/make_rune_sounds.py`
  (`media/sounds/rune_*.ogg`, eigene Dateien).

## [1.0.8.3] – 2026-11-20

### Behoben
- Oberflaeche weiter aus nach dem Patch (Bericht 1.0.8.2: „Realm: Peng ·
  Schlüssel nil“): `GetRealmName()` liefert seit Build 71037 nichts,
  `UnitFullName` nennt als zweiten Wert den Nachnamen. Neu
  `WeintCodex.Names.Realm()` / `WeintCodex.RealmName()` (+ `…Normalized`):
  Client, sonst gemerkter Realm (`SavedData.lastRealm[Name]`), sonst der
  eine Realm, unter dem der Name gespeichert ist (Oberflaeche, Bestand);
  mehrere: nil. Alle 17 Aufrufe von `GetRealmName`/`GetNormalizedRealmName`
  umgestellt (Bestand, Auktionspreise, Berufe, Post, Seltene, Fluestern,
  Flugspiele, Routen, Companion, Kalender). Ohne neue Tabelle je Aufruf.
- `core/comm.lua:114`: geheimer Text in `CHAT_MSG_SYSTEM` (Kampf) verglichen
  – jetzt vorher `issecretvalue`.

### Neu
- Einheitenrahmen: Kraft als Zahl in der Kraftleiste (`<u>_powerText`:
  Nichts/Zahl/Zahl / Maximum/Prozent, ab Werk Nichts, `UF.FillPower`;
  Prozent nur aus offenen Werten, sonst die Zahl; ab 8 px Leiste).
  „Farbe der Kraftleiste“ von jedem Reiter nach „Allgemein“ (gilt fuer alle,
  15 sichtbare Einstellungen je Seite).

## [1.0.8.2] – 2026-11-20

### Behoben
- Nach dem Patch des Clients (Build 71037) „Oberfläche aus“ (Bericht: Bestand
  nennt „Shooty“, Rahmen „Shooty Peng“): `K.CharKey` las nur
  `UnitName-GetRealmName`; liefert der Client das anders, fehlte der Stand
  (`ui.chars`, `profileOf`) und ein neuer, leerer entstand. Jetzt alle
  Schreibweisen (`UnitName`, `GetUnitName`, `UnitFullName`, `GetRealmName`,
  `GetNormalizedRealmName`), sonst ein eindeutiger gespeicherter Charakter
  mit gleichem Vornamen und Realm (oder gleichem Namen, Realm anders
  geschrieben); gewichtet nach Profil/Oberflaeche an, nie geraten bei
  mehreren. `/wcui prüfen` zeigt Name, Realm und gespeicherte Schluessel
  (`K.CharKeyReport`). Andere Bestaende je Charakter (Bestand, Berufe …)
  lesen weiter `UnitName` – offen, bis der Bericht zeigt, was sich aenderte.
- Abklingzeitmanager: Eintraege liessen sich nicht mehr in eine andere
  Spalte ziehen. `CooldownViewerSettings` aus `MW.WINDOWS` (`MW.NEVER`):
  das Fenster wird nicht mehr zum Verschieben angemeldet.

## [1.0.8.1] – 2026-11-20

### Behoben
- Meldung des Spiels „Die Anzahl der Nachrichten, die versendet werden
  können, ist begrenzt“ (Bild eines Spielers, viermal): sechs stille Sender
  (`WCPR`, `WCAH`, `WCGA`, `WCFG`, `WCRT`, `WCBM`) hatten je eine eigene
  Schlange mit etwa 1/s – zusammen mehr, als der Server annimmt. Neu
  `core/comm.lua` (`WeintCodex.Comm.Send`): gemeinsamer Takt (500 B/s,
  Vorrat 1000 B, mindestens 0,75 s Abstand, Kanal 4 s), nach Drosselung
  (Rueckgabe 3/8/9 oder `ERR_CHAT_THROTTLED` im Systemchat) 20 s Stille;
  „wait“ laesst die Nachricht in der Schlange (`RT.SendNext` nahm sie
  vorher heraus). Zeile in `/wcui prüfen`.

## [1.0.8.0] – 2026-11-20

### Neu
- Gespräche als Szene (`ui/dialogue.lua`): sprechende Büste (`PlayerModel`,
  Animation nach Satzende, Rückfall aufs Bild), Sprechabschnitte
  (`DL.Paginate`, `DL.Advance`/`DL.Back`), Erzählung in `<…>` gedämpft,
  Antworten kursiv, Titel des NPCs, Knöpfe in der Sprache des Spiels,
  Klänge des Spiels, Bühne mit Kinobalken (`dlgStage`, ab Werk an – wie alles auf der Seite;
  wer etwas abgeschaltet hat, behält es).
  Kamera-Feinheiten unter „Erweitert“.
- Wildtierkunde: Spawnkarte im Detailbereich (`BL.MapBlock`, eigener
  Inspector-Block): `BP.MapWidget`/`BP.PaintMap` aus der Bücherseite, Punkte
  aus `BL.Spots` (höchstens `BL.MAP_DOTS_MAX`), Gebietswahl über Knöpfe
  (`BL.mapZone`), Gebiet mit den meisten Punkten zuerst.
- `ui/codexlinks.lua`: Knopf „Codex: …“ an Fenstern des Spiels (`CL.LINKS`):
  `ProfessionsFrame`/`TradeSkillFrame` → Berufe (Vorauswahl über
  `PT.OpenProfession` + `PRO.Select`), `ClassTrainerFrame` → Lehrer bzw.
  Berufe (`IsTradeskillTrainer`), `CharacterFrame` → Charakter,
  `SpellBookFrame`/`PlayerSpellsFrame` → Lehrer, `BankFrame`/
  `ContainerFrameCombinedBags` → Taschen, `LFGParentFrame`/`PVEFrame`/
  `EncounterJournal` → Dungeons, `WorldMapFrame` (nur in einem bekannten
  Dungeon) → dieser Dungeon (`DP.Select`, Instanznummer → Name aus
  `data/dungeonmaps.lua` → `data/dungeons.lua`), `LootFrame` (dito) → Beute.
  Eigener Knopf an UIParent, nur verankert und über OnShow/OnHide des
  Fensters gezeigt; spät geladene Fenster über `ADDON_LOADED`. Schalter
  `comfort.codexLinks`, ab Werk an.
- Dazu: `PlayerTalentFrame`/`TalentFrame` → Talentplaner (`TB.Open`),
  `ReputationFrame` → Ruf-Belohnungen (`FJ.RepReport`), `AuctionHouseFrame`
  → Berufe, `InspectFrame` (nur in einer Gruppe) → Gruppencheck,
  `LootFrame` beim Angeln (`IsFishingLoot`) → Feldbuch. Knöpfe je Eintrag
  (ein Fenster kann mehrere tragen, `belowleft`).
- `ui/combataids.lua` (nach „All in One“, nur Verhalten): Zauberverlauf
  (Ring aus festen Einträgen, Mover `spellhistory`), Heiler unter Kontrolle
  (Gruppenrolle HEALER, `CA.CC` Classic-IDs, Leiste `healercc`), große
  Abklingzeiten gegnerischer Spieler (`CA.BIG`, Classic), Talentbaum an der
  Plakette (Name des Zaubers gegen einrangige Talente aus
  `data/talenttrees.lua`, Baumname aus `data/specs.lua`), Questliste/Chat im
  Kampf durchsichtig. Einstellungen auf „Helfer“ und „PvP“, alles ab Werk aus.
- Einheitenrahmen: `debuffNever` – Debuffs nie zeigen (Nummern sofort,
  Namen außerhalb des Kampfes gelernt, `ui.debuffIds`; `excludeSpellIDs` des
  Behälters, gilt auch im Kampf).
- Flugspiele: „Paare“ (`FG.P`, 20 Karten, 10 Paare aus Zaubersymbolen) und
  „Runenfolge“ (`FG.R`, Folge nachklicken, je Runde +1); Codes `p`/`f` in
  `WCFG`; Fenster 620 hoch, Karten 72, Reiter der Bestenliste 72 breit.
- Berufe · Gilde: Suchfeld verlor nach jedem Buchstaben den Fokus (`PT.Draw`
  versteckt die Seite kurz); danach `SetFocus` + Zeiger ans Ende.
  Danach ersetzte jeder Buchstabe den alten: `InputBoxTemplate` markiert beim
  Fokus den ganzen Text. `PT.Draw` versteckt die eigene Seite nicht mehr,
  `PT.KeepTyping` hebt die Markierung auf.
- Codex-Knopf am Berufsfenster in der Titelleiste neben dem Kreuz
  (`where = "title"`, `CL.Gold`: Rand und Schrift `frameAccent`, Logo).
- Questhilfe: `QUEST_LOG_UPDATE` warf den Kartenspeicher (`forMap`) jedes Mal
  weg (Bericht: 501 + 462 KB/s, Einzelaufrufe 69 ms). `QH.ReadLog` vergleicht
  jetzt in wiederverwendeten Tabellen, `Refresh(force)` rechnet nur bei
  Aenderung (Stufe/Questreihen erzwingen); Minikarte 10 statt 20 Takte und
  ohne Bewegung kein Neusetzen (`QH.mmLast`).
- Bosskämpfe nach BigWigs (nur Verhalten): Zeitleiste ohne Quelle 1 (Script),
  Quelle 2 als „Probe des Spiels“, `maxQueueDuration` haelt die Leiste auf
  „jetzt“ (`t.queue`, `BM.QUEUE_MAX` 30 s); Schalter `bossGameWarnOff`
  (`encounterWarningsEnabled` ueber `PF.SetCVar`, ab Werk aus).
- Codex-Knopf in der Titelleiste eine Schicht ueber dem Fenster (`CL.ABOVE`).
  Beruf aus dem Fenster (`CL.ProfessionOfWindow`: Nummer, Name, Titel), nie
  „irgendein gescannter Beruf“; `CL.OpenProfession` setzt Werkzeug-Reiter,
  Suche und Lagerfeuer zurueck und zeichnet nach dem Wechsel neu (war
  „Berufe“ offen, tat der Klick auf den Bereich nichts). Aussehen: eckig,
  goldgetoente Flaeche, eigener Rand, hell mit der Maus.
- Titelleiste fuer alle passenden Fenster (Lehrer, Charakter, Zauberbuch,
  Bank, Gruppensuche, Kompendium, Weltkarte, Talente, Auktionshaus,
  Betrachten; Ruf im Charakterfenster gereiht): `CL.Arrange` reiht vom Kreuz
  nach links, `CL.TitleFits` misst gegen den mittigen Titel, sonst `fallback`
  (danach alle folgenden). Kreuz auch unter `BorderFrame` (Weltkarte).
  Taschen und Beute bleiben ausserhalb, alle Knoepfe in Gold mit Logo.
- Bequem: nach `AcceptQuest` blieb das leere Questfenster offen (Client schliesst
  nicht selbst) – `EV.CloseDetail` nach 0,1 s, nur solange `QuestFrameDetailPanel` steht.
- `K.HeldSize`: geheime Schluessel uebersprungen („cannot be indexed with
  secret keys“).
- `ui/everyday.lua` (Seite „Bequem“, nach OneForAll, nur Verhalten): Quests
  annehmen/abgeben (nie bei mehr als einer Belohnung, zweimal gezählt),
  Gespräch: erst abgeben, dann annehmen; Flugkarte sofort (eine Wahl, Symbol
  oder „flug/flieg“); Tooltip am Zeiger (`GameTooltip_SetDefaultAnchor`);
  Fenstergröße mit Strg + Mausrad (`ui.winScale`); Einladen auf ein Wort
  (Freunde/Gilde, ohne Gruppe oder als Leiter); Duelle ablehnen;
  `SetAltArrowKeyMode(false)`; Chat-Knopf + Ausblenden nach Zeit;
  Entzauberungswert (Ertrag Classic, eigene Auktionspreise, sonst keine Zahl);
  Quests im Dungeon teilen (`C_QuestLog.IsUnitOnQuest`, `QuestLogPushQuest`).
- `data/dungeonkeys.lua` (Daten aus OneForAll, GPL – nur Daten, Sätze eigen,
  `community`), Abschnitt „Schlüssel“ auf der Dungeonseite.
- Einheitenrahmen: `classBright`.
- Abgleich mit OneForAll (`.github/scripts/import_oneforall.lua`, nur Daten):
  `data/professions_ofa.lua` – 425 Lern-/Farbstufen (`OFA_FIX`, vor allem
  Lernstufe ≠ orange), 14 Reagenzien (`OFA_REAG`), 1 Rezept (`OFA_ADD`);
  `data/zonegather.lua` – Fische (Feldbuch, mit Anteil), Kräuter und Erze
  (Fundorte QuestieDB Forever) je Gebiet, auf der Gebietstafel (`ZI.Gather`,
  `ZI.Names`, bis 10 Zeilen). Zephras Isle zweite Kartennummer 2665.
  `data/beasts_ofa.lua` – 9 zähmbare Tiere (8 neu in Forever) mit Lage, 3
  Familien nach wow-petopia (Shriekling: Raubvogel, Vulgara: Fuchs).
  `data/dungeon_journal_ofa.lua` – 338 in Forever gemessene Dropchancen (gelten
  vor dem Bestand), 95 Classic-Chancen, wo keine Zahl stand (ganze Prozent ≥ 1),
  42 fehlende Dungeon-Quests (`J.MergeOneForAll`, `J.ApplyOfaDrop` auch nach
  dem späten Classic-Abgleich). Nur für Beute, die der Bestand führt.
  Berufe (an `data/professions_ofa.lua` angehängt, nur Lücken): 23 Lehrer
  (`OFA_TRAINERS` → `NF_TRAINERS`), 65 Lerngebühren (`OFA_FEES` → `NF_SRC` k,
  CMaNGOS), 2 Rangkosten, 53 Reagenzien mit Händler (`OFA_REAGENT_VENDORS`).
  `data/classquests_ofa.lua` – 12 Klassenquests (Geber ohne NPC-Nummer in
  `Q.OFA_NPCS`, negativer Schlüssel, `CQ.Npc`). `J.OFA_CHAIN` – 134 ganze
  Questketten mit freiwilligen Vorquests („Kette davor“ auf der Dungeonseite).
  `data/maps_ofa.lua` – 5 Flugmeister, 7 Übergänge (Richtung aus der Lage).
  `data/loot_ofa.lua` – Beute → Sets: Bereich „Sets aus Forever“ (28 Sets,
  Stand 1/2), `D.SET_STATUS` für 214 Sets (`LB.SetNote`, Sortierung
  erhältlich → unbekannt → Quelle unbekannt → noch nicht in Forever).
  Verglichen ohne Übernahme: Einstimmung Onyxia (deckungsgleich), Ruf-
  Belohnungen (alle 270 vorhanden), Flugrouten (fehlend nur Transporte/
  Questflüge/Schlachtfelder), Rang-Kosten (im Spiel gemessen gilt).
  Lehrerzauber verglichen: keine Stufe anders, Unterschiede sind Talente,
  Start-/Volkszauber und Buchränge – nicht übernommen.
- `ui/petstable.lua`: `PetStableFrame` in Gold (W.WINDOWS + CalmParts,
  Bilder gemessen mit `/wcui fenster`).

## [1.0.7.64] – 2026-11-19

### Behoben
- Erinnerungen/Buffzeiten (`ui/reminders.lua`, `ui/bufftimes.lua`):
  (1) `BT.Reconcile` direkt bei `PLAYER_REGEN_ENABLED` – der Client nannte
  noch keine Auren („nichts“, nicht geheim), die Uhr wurde entfernt,
  `ClockState` sagte im nächsten Kampf „expired“ → „Mal der Wildnis fehlt“
  in jedem Kampf. Entfernen jetzt nur, wenn `GetAuraDataByIndex` überhaupt
  Buffs nennt (`BT.readable`); zweiter Abgleich 1,5 s nach dem Kampf.
  (2) `R.fighting`/`BT.fighting` blieben stehen, wenn `PLAYER_REGEN_ENABLED`
  ausblieb (Kampfende hinter dem Ladebildschirm) – im Dungeon nur noch die
  Uhr, keine Auren, bis zum Neuanmelden. Das Ereignis zählt jetzt nur
  `FIGHT_LAG` (3 s) bis zur Sperre; `PLAYER_ENTERING_WORLD` setzt zurück.
- Designwechsel auf „Konsole“ (`ui/lookswitch.lua`, `ui/minimap.lua`):
  (1) `MM.PlaceMap` setzte die Karte nur mit `minimap.atTop` – aus, blieb
  der Ring leer; jetzt `MM.Places()` (oder Konsole). (2) `LS.Prepare` setzt
  `actionbars.layout = "wc"` – Größe/Reihen der Konsole (`K.ConsoleBar`)
  gelten nur mit der Anordnung von WeintCodex; `LS.Check` prüft es.
  (3) Ein Charakter, der das Design über ein geteiltes Profil erbt, hatte
  das Layout „WeintCodex-Konsole“ nicht aktiv und bekam nichts angeboten –
  jetzt einmal `LS.Ask(…, hereOnly)` mit Modus `"layout"` (nur das Layout,
  Profil und gezogene Plätze bleiben). Text am Dropdown ohne
  „/wcui einrichten“. Ganzer Weg als Test (`load_test.lua`).
- Bosskämpfe (`ui/bossmod.lua`): Boss oft nicht erkannt. (1) Elf Bosse ohne
  NPC-Nummer im Bestand – auf dem deutschen Client griff der englische Name
  nie. `data/boss_npcs_ofa.lua` (erzeugt von `import_oneforall.lua`, Nummern
  aus QuestieDB Forever über OneForAll, nur bei gleichem Namen im selben
  Dungeon) ergänzt sieben Bosse, `WeintCodex.BossNpcParts` vier weitere
  Gegner desselben Kampfes (Sneeds Schredder, Anger'rel, Doom'rel,
  Balnazzar). (2) Erkennung nur über Ziel, Fokus und Plaketten im Moment
  von `PLAYER_REGEN_DISABLED` – jetzt auch die Ziele der Gruppe (wie DBM)
  und zwei Nachblicke nach 0,5 s und 2 s (`BM.ScanSoon`). (3) Zauberleisten
  und gelernte Zeiten nur vom eigenen Ziel oder Bossrahmen – jetzt auch vom
  erkannten Boss über Plakette/Fokus (`BM.IsFightUnit`, ohne Doppel bei
  Plakette = Ziel); Leben/Energie ebenso.
- Aktionsleisten „nur bei Maus darüber“ (`ui/actionbars.lua`): FadeStep
  verglich nur mit der eigenen gemerkten Deckkraft – setzte das Spiel oder
  ein anderes Addon `SetAlpha(1)`, blieb die Leiste sichtbar. Jetzt hält ein
  Haken an `SetAlpha` die eigene Zahl (`fadeOn`/`HoldAlpha`), und FadeStep
  prüft die echte Deckkraft nach. `ACTIONBAR_SHOWGRID` zählt nur, solange
  `GetCursorInfo()` etwas meldet (blieb sonst nach verlorenem `HIDEGRID` an).
- Betrachten: `GT.OnInspect` (Gruppenwerkzeug) rief bei JEDEM
  `INSPECT_READY` `ClearInspectPlayer()` – auch auf die Antwort zum
  Betrachten des Spielers; die Plätze im offenen `InspectFrame` blieben leer.
  Jetzt nur die eigene Frage (`asking`), nie bei offenem Fenster; `GT.Next`
  fragt nicht, solange es offen ist. Dasselbe für Segen verteilen
  (`PB.OnInspect`) und den Gruppencheck (`ClearInspect`).

## [1.0.7.63] – 2026-11-19

### Neu
- Buffzeiten je Gruppe (`bt_<Gruppe>_show|warn|snd|big` im Modul
  `reminders`, Standard aus `BT.GROUP_DEFAULTS`): ausblenden, Vorwarnung
  0–60 s (0 = beim Ablauf), Ton (`FA.PlayKey`), große Meldung
  (`RaidNotice_AddMessage`). `BT.CheckAlerts` im Sekundentakt, einmal je
  Wirken (`a.warned`, zurückgesetzt bei neuem Wirken/Verlängerung).

## [1.0.7.62] – 2026-11-19

### Behoben
- Totems: `PLAYER_REGEN_DISABLED` zeigte alle Plätze, das folgende
  `TT.Update` versteckte die leeren sofort wieder (Sperre noch nicht aktiv) –
  ein im Kampf gesetztes Totem konnte nicht erscheinen. `TT.combat` gilt ab
  dem Ereignis als gesperrt.

## [1.0.7.61] – 2026-11-19

### Neu
- `ui/lookswitch.lua`: geführter Designwechsel. Auslöser: Wahl von
  `general.look` mit Wechsel der Anordnung, oder Neuladen mit anderem Design
  als zuletzt eingerichtet (`ui.lookSwitch[Char].look`). Wahl: eigenes Profil
  (Kopie, bisheriges behält sein Design), dieses Profil, oder zurück zum
  vorherigen Profil (`back`). `LS.Prepare`: Plätze aus `K.LOOK_LAYOUT`/
  `K.LOOK_SHIFT` beider Designs frei, Einheitenrahmen/Aktionsleisten/
  Minikarte an, Erfahrungsbalken an + Spielbalken aus, Größen von Spieler/
  Ziel ab Werk; dann `ES.Apply` im Zielprofil (zurück: nur
  `ES.ActivateExisting`) und Neuladen in einem Klick. Nach dem Laden
  `LS.Check`: Layout aktiv, Module laufen, Minikarte (Konsole: Mitte unten),
  Spielbalken aus, Spielerrahmen sichtbar – mit „Noch einmal einrichten“.
- `ES.CheckLook` schweigt, solange der Dialog offen ist.
- Konsole: Spieler/Ziel 30 hoch (Leben 24, Kraft 5, `K.CONSOLE_UF_H`/`_P`).

## [1.0.7.60] – 2026-11-18

### Behoben
- `TT.Secret`: geheim ist auch Name/Symbol/Start/Dauer allein, nicht nur
  „hat Totem“ – sonst machte `TT.Info` aus einem Totem im Kampf „keins“ und
  versteckte den Platz.

## [1.0.7.59] – 2026-11-18

### Geändert
- Konsole: Leben 11 (`K.CONSOLE_UF_H`), rundes Porträt Höhe + 10 statt
  1,5 × Höhe + 10.

## [1.0.7.58] – 2026-11-18

### Geändert
- Konsole: Spieler/Ziel 170 breit, Leben 13, Kraft 3 (nur bei Werten ab Werk).

## [1.0.7.57] – 2026-11-18

### Geändert
- Konsole: Breite von Spieler/Ziel wieder ab Werk (200); stattdessen Leben 16
  und Kraft 4 (`K.CONSOLE_UF_H`/`_P`), nur bei Werten ab Werk.

## [1.0.7.56] – 2026-11-18

### Geändert
- Konsole: `K.CONSOLE_UF_W` 170 → 140.
- Sammelknopf: Liste in Schicht DIALOG; in der Konsole links vom Knopf.

## [1.0.7.55] – 2026-11-18

### Geändert
- Konsole: Erhöhung `console_deck.tga` (1120 × 72, unter der Konsole, Fuß 14
  in der Leiste); `CO.SeatUnits` verankert Spieler/Ziel außerhalb des Kampfes
  an der Konsole (Oberkante + 4, `K.CONSOLE_RING` seitlich, Skalierung
  ausgeglichen); Begleiter außen links neben dem Spieler, Ziel des Ziels
  außen rechts neben dem Ziel (`CO.UNIT_GAP`).
- `MM.ArcButtons`: Knöpfe in Schicht der Karte, Stufe + 12.

## [1.0.7.54] – 2026-11-18

### Geändert
- Konsole: Zierplatten/Schultern entfernt (`UnitPlate`, `console_unit.tga`,
  `unit_plate()`); `K.CONSOLE_RING` 290 → 150, `PY` 115 → 132; Porträt von
  Spieler/Ziel innen, solange `_portraitRight` ab Werk ist.

## [1.0.7.53] – 2026-11-18

### Geändert
- Konsole: `K.CONSOLE_RING` 213 → 290, Spieler/Ziel 170 breit
  (`K.CONSOLE_UF_W`, nur bei Breite ab Werk), Schulter `CO.UNIT_X` 180,
  `CO.UNIT_IN` 200, `CO.UNIT_Y` 71 → 40; `console_unit.tga` mit langen
  flachen Ausläufern.

## [1.0.7.52] – 2026-11-18

### Geändert
- Konsole: `console_unit.tga` als Schulter (außen langer Anstieg, innen Abfall
  zum Ring), `CO.UNIT_X`/`CO.UNIT_IN` 175, `K.CONSOLE_RING` 128 → 213 (Rahmen mittig auf der Schulter); immer sichtbar, unabhängig vom
  Ziel.
- Konsole: Rahmen vorn auf der Schulter (`PY` 170 → 115, `CO.UNIT_Y` 71).
- `MM.ArcButtons`: nur sichtbare Knöpfe, 145° in 19°-Schritten nach unten; neu
  gesetzt bei OnShow/OnHide.
- `console_side.tga`: Zierlinie beginnt auf Höhe und Stärke des Mittelstücks.

## [1.0.7.51] – 2026-11-18

### Geändert
- Konsole: `console_unit.tga` neu (außen S-Bogen hinab zur Konsole, innen gerundet), als
  eigener Rahmen unter der Konsole (Stufe 1 gegen 3), Breite aus dem Rahmen
  (`CO.UNIT_X`/`CO.UNIT_IN`), taucht 24 ein (`CO.UNIT_SINK`).
- `K.CONSOLE_RING` 182 → 128 (Spieler/Ziel mittiger).
- `MM.CONSOLE_TEXT_Y` 14 → 24, `LY.CONSOLE_Y` 44 → 56.
- `MM.ArcButtons`: `AddonCompartmentFrame` mit im Bogen.
- Konsole: eckiger Schatten unter der Karte (`MM.under`) aus.

## [1.0.7.50] – 2026-11-18

### Behoben
- Konsole: Höhe der Zierplatte aus der echten Lage des Rahmens bis 10 unter
  die Oberkante der Seitenteile (`CO.TOP`, `CO.UNIT_SINK`); Platte folgt
  Zeigen/Verbergen des Rahmens (Ziel ohne Ziel).
- Konsole: Gebiet, Uhr (`MM.CONSOLE_TEXT_Y`) und Layer (`LY.CONSOLE_Y`) über
  dem Ring statt in der runden Karte; nur Koordinaten bleiben darin.

## [1.0.7.49] – 2026-11-18

### Geändert
- Konsole: Zierplatten hinter `WeintCodexUF_player`/`_target` (`console_unit.tga`,
  gespiegelt fürs Ziel, an den Rahmen verankert), Kartenknöpfe im Bogen
  (`MM.ArcButtons`, `console_knob.tga`, 205° in 23°-Schritten), Uhr oben/
  Koordinaten unten mittig in der runden Karte, kein eckiger Gebietsstreifen.

## [1.0.7.48] – 2026-11-18

### Behoben
- `qolextra.lua:443` „attempt to call a nil value“: `QX.BigFlight` wurde in
  1.0.7.47 aufgerufen, aber nie angelegt (Einfügen griff ins Leere). Jetzt
  definiert; Prüflauf ruft sie auf.

## [1.0.7.47] – 2026-11-18

### Behoben
- Konsole fehlte im Willkommens-Assistenten: fünfte Karte (`WL.LOOK_CARDS`,
  Karten 58 + 6 hoch, passen in die Höhe von vier), Vorschau
  `media/welcome/look_konsole.blp` aus den Konsolenbildern
  (`make_console_media.py`, `welcome_preview`).
- Designwechsel: eigenes Layout `WeintCodex-Konsole` (`PF.LayoutName`,
  `PF.IsOwnName`, `ES.LayoutName`); beide bleiben als Sicherung. `ES.CheckLook`
  schaltet nach dem Neuladen das Layout des Designs aktiv oder bietet
  „Einrichten“ an.
- Namensplaketten (Fehlerbericht, `nameplates.lua:2254`, „anchor family
  connection“ seit 1.0.7.44): die Debuff-Liste des Spiels hing an unserer
  Plakette, die wiederverwendet wird; jetzt an der Plakette des Spiels
  (CENTER + halbe Höhe). `Attach` baut bei abgelehntem Anker eine frische.
- Flugpunkt in der Nähe/hier (`QX.BigFlight`): groß in der Mitte wie
  `RT.RemindTaxi`, dazu Chat und Ton.

## [1.0.7.46] – 2026-11-18

### Geändert
- Berufslink: 1.0.7.45 zeigte nach dem Klick keinerlei Antwort des Spiels
  (kein `TRADE_SKILL_SHOW`, nichts blockiert). Laut Blizzard-Quelltext geht
  „trade“ ohne eigenen Handler an `ItemRefTooltip:SetHyperlink`. `PT.TaintLines`
  prüft mit `issecurevariable` 17 Stellen dieses Wegs und nennt das Addon, das
  eine verändert hat; dazu Zustand des `ItemRefTooltip` und fremde Fehler im
  Ablauf.

## [1.0.7.45] – 2026-11-18

### Geändert
- Berufslink (Meldung: im Standard-UI geht er): `PT.flow` protokolliert nach
  einem Klick 10 s lang `TRADE_SKILL_*` (mit `IsTradeSkillLinked`), Laden von
  Blizzard_Professions, Zeigen/Schließen des Berufsfensters mit Aufrufer
  (Datei:Zeile), `ADDON_ACTION_BLOCKED/FORBIDDEN` jedes Addons, Fehlermeldungen
  des Spiels; in `/wcui prüfen` → Berufe. Hinweis im Chat ohne „Seite geöffnet“.

## [1.0.7.44] – 2026-11-18

### Neu
- Design „Konsole“ (`WeintCodex.LOOKS.konsole`, Wunsch: „so ähnlich wie möglich
  Richtung Spartan UI, mit Ornamenten“ – Anordnung der Classic-Vorlage
  nachgestellt, Bilder eigen aus `.github/scripts/make_console_media.py`:
  Mittelstück mit Buckel, Fassung und Dornen, Seitenteile mit Ziernaht,
  Schächte). `K.LOOK_LAYOUT`/`K.LOOK_SHIFT`/`K.CONSOLE_BARS`: Leiste 1/2 links,
  3/6 rechts (je zwei Reihen, 34), 4/5 als Kästen außen (3 je Reihe, 28),
  Spieler/Ziel ±182, Erfahrung unter Leiste 2, Karte rund 160 in der Fassung,
  Chat höher, Mikromenü/Taschenleiste oben rechts. `ui/console.lua` zeichnet
  Konsole und Schächte (an den Leisten verankert).

### Behoben
- Namensplaketten: Debuffs des Spiels bei Ausrichtung „links“ lagen auf dem
  Namen – Liste wird verschoben, sobald oben ein Text steht; Abstand nach
  Zeilenhöhe (1,25 × Schriftgröße).
- Berufslink im Chat still: WeintCodex fängt ihn nirgends ab, das Spiel öffnet
  ihn nicht. `PT.OnTradeLink` (Haken an `SetItemRef`): ohne Berufsfenster nach
  0,6 s Hinweis mit dem Bekannten aus `guildProfs` und Seite „Berufe“;
  `/wcui prüfen` → Berufe zeigt die letzten Klicks.
- Buffzeiten: Schlachtruf 3 min (Forever) statt 2 min (Classic).

## [1.0.7.43] – 2026-11-18

### Geändert
- Schlüsselbund separat (`BG.keyMode`): nicht mehr in `BagIDs`; `ToggleKeyRing`
  und Knopf „Schlüssel“ zeigen ihn allein, normales Öffnen schaltet zurück.

### Behoben
- Transparent: Dialoge (`W.SkinPopup`, Stapel teilen, kleine Dialoge) und ihre
  Knöpfe als `solid`-Kachel – nicht auf die eingestellte Deckkraft gekappt.

## [1.0.7.42] – 2026-11-18

### Behoben
- Rettung der SpartanUI-Minikarte: der Anker an `SUI_Art_<Stil>_Center`
  wird vom Client abgelehnt, die Notlösung (UIParent, y 140) lag zu hoch.
  Jetzt nacheinander SpartanUIs Ziel, `SUI_Art_<Stil>` (gleicher Platz),
  `SUI_BottomAnchor`, UIParent – immer mit SpartanUIs Versatz; erneut gesetzt
  direkt nach jedem `ClearAllPoints` von SpartanUI (gemessen: alle paar
  Sekunden). `/wcui prüfen` nennt jeden Versuch und den Verschieber.

## [1.0.7.41] – 2026-11-18

### Behoben
- Minikarte mit SpartanUI: `SUI_Mover_Minimap` ohne Anker (gemessen mit
  1.0.7.40 – SpartanUIs SetPoint an `SUI_Art_<Stil>_Center` scheitert), damit
  `SUI_Minimap` und Karte ohne Lage. `MM.RescueSpartan` setzt den Verschieber
  nach SpartanUIs eigener Einstellung, sonst an `SUI_BottomAnchor`; nur ohne
  Anker, nur außerhalb des Kampfes.

### Geändert
- `/wcui prüfen`: aktiver SUI-Stil und dessen Rahmen, Fehler anderer Addons
  (`ER.foreign`, nur gemerkt), Ergebnis der Rettung; Zugriffsprotokoll nennt
  den echten Aufrufer statt der eigenen Hakenzeile.

## [1.0.7.40] – 2026-11-18

### Geändert
- `MM.WhereLine`: ganze Ankerkette (bis 8 Glieder) mit Anker, Ziel, Lage,
  Sichtbarkeit – Meldung SpartanUI: `SUI_Minimap` selbst ohne Lage.
- `/wcui prüfen` → Minikarte: Ankerbaum mit allen Ankern und Kreiserkennung,
  Cluster/Container, SpartanUI (Stil, Modul, Versatz-Rahmen, Sockel), alle
  Rahmen mit Anker auf Karte/Halter, Zugriffsprotokoll (`MM.HookTouch`:
  SetPoint/ClearAllPoints/SetParent/Hide/SetAlpha/SetScale/SetSize mit
  aufrufender Datei:Zeile, ab dem Laden).

## [1.0.7.39] – 2026-11-18

### Behoben
- Minikarte mit fremder Oberfläche (`/wcui prüfen`: sichtbar, 155×155,
  aber ohne Lage): `ES.Adjust` lässt das System Minimap im Layout
  „WeintCodex“ unberührt, `BM.Entries` ohne Platzhalter, wenn
  `BM.ForeignMinimap()`. `MM.WhereLine` nennt Anker und Eltern.

## [1.0.7.38] – 2026-11-18

### Geändert
- Berufe-Planer (`modules/proftools.lua`), nach dem Verhalten von OneForAll
  (GPL-3, kein Code): `PT.Route` (dynamische Programmierung über die Punkte,
  einmalige Kosten `OneTime` = Lehrergebühr/Rezeptpreis), `PT.UnitCost`
  (Händler oder Auktion, oder herstellen, eine Stufe tief), zwei Durchgänge
  mit eigenem Material (`cover`), Weg im Speicher (`PT.planCache`, „Neu
  berechnen“), Ziel wählbar (`PT.planTarget`), Einkaufsliste mit „hast /
  fehlen / Händler|Auktion“. `PT.CraftCost` nimmt `PT.BuyPrice`. Prüflauf.

### Behoben
- Minikarte mit fremder Oberfläche (Meldung mit SpartanUI: Karte weg, Modul
  an oder aus): `BM.MinimapInsets` setzt Klemm-Abstände nur, wenn die Karte
  im `MinimapCluster` sitzt und keine fremde Oberfläche sie verwaltet
  (`BM.ForeignMinimap`), sonst zurück auf 0; `ui/minimap.lua` `Apply` fasst
  sie dann nicht an. `/wcui prüfen` → Minikarte (`MM.WhereLine`).

## [1.0.7.37] – 2026-11-18

### Behoben
- Taschen (`ui/bags.lua`): Schlüsselbund (`KEYRING_CONTAINER`, Classic −2)
  fehlte in `BagIDs` – die Taschenfenster des Spiels sind ausgeblendet,
  die Schlüssel also unsichtbar. Jetzt eigener Block „Schlüsselbund“
  (`BG.SpecialBag`), nie Ziel beim Umlagern (`BG.FreeSlot`),
  `ToggleKeyRing` öffnet die Taschen.

## [1.0.7.36] – 2026-11-18

### Behoben
- Klassenquests: `CQ.State` = „done“, wenn der Charakter den gelehrten
  Zauber kennt (`CQ.Learned`, `TR.Known`). Zuordnung Quest → Zauber neu
  `data/questspell_map.lua` (127 Quests, `import_wt_questspells.lua` aus
  What's Training 11.4.8, MIT).

## [1.0.7.35] – 2026-11-18

### Behoben
- **Ursache:** `initializeFrame` setzte keine Größe – jeder Knopf des
  Containers war 0 × 0 (VoidBox 2.8.1 setzt `button:SetSize(size, size)`
  zuerst). Jetzt Größe und `EnableMouse(false)` zuerst; Prüflauf prüft es.
- Aurencontainer zeichneten an den Gruppenrahmen nichts (`/wcui auren`:
  „Spiel nennt 2, gezeigt 0, Rahmen sichtbar“). Wie VoidBox (MIT):
  `SetEnabled(true)` (auch in `Obj:SetShown`), Wachstum als Vorzeichen
  `(1, -1)`, Achse waagerecht. Buffreihe ab Werk `HELPFUL|PLAYER`
  (`buffFilter = "mine"`). `GF.DiagLine` nennt die eingestellten HoT-Werte.

## [1.0.7.34] – 2026-11-18

### Geändert
- `/wcui auren`: `GF.DiagLine` (Quelle, an, HoT-Einstellung, belegte
  Zauber, Buff-Filter) und je Symbolreihe an player/party/raid: Filter,
  Weg, vom Spiel genannt, gezeigt, sichtbar.

## [1.0.7.33] – 2026-11-18

### Behoben / Geändert
- `includeSpellIDs` wieder als Menge (VoidBox, MIT, bestätigt; 1.0.7.32
  war falsch).
- Selbstprüfung je Feld auch nach globalem „ok“ (`Obj:SpellCheck` für alle
  Felder): ein leerer Container fällt allein auf Selbstlesen zurück.
- Gruppenrahmen: Buffreihe `buffFilter` (raid/mine/all, ab Werk
  `HELPFUL|RAID`) und `exclude = GF.NOISE` (Aufspüren), Container über
  `excludeSpellIDs`, alter Weg filtert selbst. `/wcui auren` sagt, wenn
  keine HoT-Felder eingerichtet sind.

## [1.0.7.32] – 2026-11-18

### Behoben
- HoT-Felder leer (seit 1.0.7.31 auch außerhalb des Kampfes):
  `includeSpellIDs` bekam eine Menge `{ [id] = true }` statt einer Liste.
  Jetzt sortierte Liste. Absicherung `Obj:SpellCheck`: zeigt der Container
  außerhalb des Kampfes nichts, obwohl ein Zauber der Liste nachweislich
  liegt, liest nur dieses Feld selbst. `/wcui auren` nennt jedes HoT-Feld.

## [1.0.7.31] – 2026-11-18

### Behoben
- Auren im Kampf leer (Gruppenrahmen, HoT-Felder): die Selbstprüfung
  (`Obj:AutoCheck`, ui/auras.lua) sah an einem HoT-Feld mit Zauberliste
  „Spiel nennt eigene Buffs, Container zeigt keinen“ und schaltete ALLE
  Symbole auf den alten Weg – der liest im Kampf geheime Werte, also
  nichts. Felder mit `spells` urteilen jetzt nie. Prüflauf ergänzt.

## [1.0.7.30] – 2026-11-18

### Geändert
- Flugpunkt-Erinnerung (`ui/qolextra.lua`): Lage je Punkt aus der Flugkarte
  (`st.flights.pos`, Weltkoordinaten), Prüfung alle 3 s nach Entfernung
  (`QX.NearFlight`, `QX.FLIGHT_YARDS = 600`); die Erinnerung über den
  Ortsnamen bleibt zusätzlich.

## [1.0.7.29] – 2026-11-17

### Behoben
- Kartensymbole: `NewPin` legte die alten Scheiben (Geistheiler, Pfeil) noch
  an und blendete sie nie aus – grün unter jedem Symbol. Übergang jetzt
  `media/mapicons/arrow` (eine Lage, gedreht).

### Neu
- Importer `import_naowh_journeys.lua` → `data/questspots_nf.lua` (1326
  Quests, Zielgebiete aus Naowh JourneysData 1.3.2, nur Lagen).
  `QH.Camps` zeigt sie, wenn der Questbestand keine Ziellage kennt.
- Vergleich `wt_dump.lua` (What's Training 11.4.8, MIT): einzige
  Abweichung – Druide 1328616/414644/1235826/1235827 `requiredTalentId`.

## [1.0.7.28] – 2026-11-17

### Behoben
- Eingang Scharlachrotes Kloster: neu `J.MEASURED_ENTRANCES` (von Spielern
  in Forever abgelesen, ersetzt den erzeugten Classic-Wert 82,6/33,8):
  1420 · 0,810/0,322.

### Daten (Abgleich 17.11.2026)
- Neu erzeugt: `data/questdb.lua` (QuestieDB 1.1.2, Questie 12.10.0:
  +29, −45, 214 geändert), `data/recipe_sources.lua`,
  `data/dungeon_journal_nf.lua` (Naowh 1.3.2), `data/professions_su.lua`
  (SkillUpForever 1.13.0, Schwellen Build 70938). Naowh QoL/Combat/
  Training/Extra/Berufslehrer ohne Änderung.
- Eingang Drowned City (Dungeon Journal 2.0.9) in `J.HAND_ENTRANCES`.
  Hall of Thanes: Journal 0,435/0,520 gegen Codex 0,318/0,464 – nicht
  übernommen, ungeklärt.
- Importer schreiben die neuen Herkunftstexte (keine „Wissensstand“/
  „unbestätigt“ mehr).

## [1.0.7.27] – 2026-11-17

### Geändert
- Kartensymbole: Stadtdienste über `MK.Icon` – zuerst das Symbol des
  Aufspürmenüs vom Client (`C_Minimap.GetTrackingInfo`, Zuordnung nach
  Namen, `MK.TRACK_WORDS`), sonst eigene gemalte Symbole `media/mapicons/`
  (`.github/scripts/make_map_icons.py`). Geistheiler, Flugmeister (mit
  Fraktionspunkt), Reisen gemalt; Eingänge Atlas `Dungeon` falls vorhanden,
  sonst Portal, Stufenbereich darunter (`ME.LevelText`).

## [1.0.7.26] – 2026-11-17

### Behoben
- Minikarte: „?“ einer fertigen Quest fiel in die freie Mitte um den Pfeil
  (`QH.UnderArrow`, 1.0.7.5) – Abgaben sind davon jetzt ausgenommen.
- Glitzern: zu niedrige Fertigkeit malte `textMuted` (addiert ≈ weiß) statt
  der gewählten Farbe; jetzt die Farbe halb ins Grau, dunkler.

## [1.0.7.25] – 2026-11-17

### Behoben
- Questhilfe: Quests mit Stufe 0 im Bestand (14, z. B. „Your Reward has
  Arrived!“, „Field of Honor: Week 1“) galten als annehmbar. `QH.Offer`
  bietet sie nicht mehr an – Stufe unbekannt ist kein „!“.

## [1.0.7.24] – 2026-11-16

### Behoben
- Glitzerfarben sahen weiß aus: jede Schicht war mit 20–70 % Weiß gemischt
  und wird ADDIERT – Grün/Blau summierten sich über die Schichten zu Weiß.
  Jetzt reine Farbe, wenig Weiß nur an Sternen/Kern. `/wcui prüfen` nennt
  die Farbe (`SP.ColorLine`).

## [1.0.7.23] – 2026-11-16

### Neu
- Glitzern (`ui/sparkles.lua`): Effekt `sparkleEffect` (Funken, Schein,
  Lichtsäule, Ring, Leuchtfeuer, Wirbel – `SP.EFFECTS`), Stärke nur noch
  Menge/Helligkeit, Größe `sparkleSize` 50–200 % (`glow:SetScale`), Farbe
  `sparkleColor` gold/Klasse/je Art mit `sparkleHerbColor`/`sparkleOreColor`
  (ab Werk `GameColors.sparkleHerb/Ore`), `sparkleCalm`, Knopf „Vorschau“
  (`SP.Preview`, 5 s Bildschirmmitte).

### Behoben
- Ring „Reittiere“ leer nach Aufsitzen/drinnen: `RG.Mounts` filterte nach
  `isUsable` (Augenblickswert), `SPELLS_CHANGED` füllte neu. Jetzt nur
  gesammelt und nicht `shouldHideOnChar`.

## [1.0.7.22] – 2026-11-16

### Geändert
- Glitzern an Kräutern/Erz (`ui/sparkles.lua`) neu nach dem Verhalten von
  Lueur, eigene Bilder (`media/ui/spark_*.tga` aus
  `.github/scripts/make_sparkle_media.py`, Rand exakt leer): Schleier,
  flacher Schein, zwei gegenläufige Schwaden, Kern, Lichtsäule; Stufe 3
  Ring, Kometen, Wellen (`SP.DrawBig`, `SP.GROUND`). Der harte Querbalken
  (altes `glow.tga` als Boden) ist weg. Keine fremden Addonnamen mehr auf
  der Seite.
- Herkunft im Spiel (Forever ist live): „Unbestätigt“/„Wissensstand aus
  der Beta“ → „Von Spielern gesammelt“; Vorsatz `beta` „Aus der Beta“;
  Naowh-Beute „im Spiel gezählt“; Classic ohne Warnsatz. Arten bleiben.
- `repairGuild` ab Werk aus.

### Behoben
- Ringe: Reittiere als Zauber (`type=spell`) taten nichts – Reittierzauber
  stehen nicht im Zauberbuch. Jetzt `RG.MountSlot`: sicheres Makro
  `/cast <Name>` (kein `/run`); auch gezogene/eingetragene
  Reittierzauber (`RG.MountOfSpell`), Eintragsart `mount`.

## [1.0.7.21] – 2026-11-16

### Behoben
- „Blockiert: WeintCodexTrinketBar:SetPoint()/ClearAllPoints()“ und
  „UNKNOWN()“ aus `K.RefitAll` (Ladebildschirm, im Kampf): Schmuckleiste
  als `secure` angemeldet; `K.MoverSecure` zählt zusätzlich jeden Rahmen,
  der `IsProtected` sagt. Verschoben/geklemmt wird er erst nach dem Kampf.

## [1.0.7.20] – 2026-11-16

### Behoben
- Messenger (Rückmeldung zu 1.0.7.18: „man kann gar nicht mehr in die Gilde
  schreiben“): Enter auf leerem Feld öffnet die Chatzeile des Spiels und
  beendet den Enter-Weg (`MS.ToGameChat`); Esc beendet ihn ebenfalls.

## [1.0.7.19] – 2026-11-16

Enthält auch die nicht einzeln veröffentlichte 1.0.7.18.

### Behoben
- Minikarte im Gestaltungsmodus nicht bis an den unteren Rand: Platzhalter
  und `MinimapCluster` sind größer als die Karte. Klemm-Abstände in Größe
  des leeren Rands (`BM.MinimapGaps`, `BM.MinimapInsets`), auch beim
  Anwenden der Minikarte, nie im Kampf.

## [1.0.7.18] – 2026-11-16

### Neu
- Messenger: nach dem Senden aus dem Fenster öffnet die Taste mit der
  Belegung OPENCHAT (Enter) das Fenster bei diesem Gespräch (`MS.OnEnterKey`,
  `MS.enterKey`, höchstens `MS.ENTER_FOR` = 10 min; eine Nachricht über die
  Chatzeile des Spiels beendet es). Taste nie verschluckt; mit „direkt
  senden“ nimmt das Fenster den Fokus, sonst „/w Name“ in der Chatzeile.

## [1.0.7.17] – 2026-11-16

### Neu
- Aktionsleisten: je Leiste „Knopf 1 steht“ (`b<n>_start`: topleft ab Werk,
  bottomleft, topright, bottomright; `AB.Cell`). Wunsch: unterste Reihe 1–4,
  darüber 5–8, oben 9–12. Nur mit dem Leisten-Layout von WeintCodex.

## [1.0.7.16] – 2026-11-16

### Geändert
- Glitzern: weich ein (`SP.FADE_IN` 1,2 s, Kurve `SP.Ease`) und aus
  (`SP.FADE_OUT` 0,5 s), große Teile wachsen mit (Wunsch: „da erschrickt
  man sich“). Im Kampf und beim Ausschalten weiter sofort weg.

## [1.0.7.15] – 2026-11-16

### Geändert
- Glitzern auf Kraut/Erz (Wunsch: „viel mehr Glitzer, mehr Effekte, von
  weiter weg“, Vorbild Lueur – keine Lizenz, nur Verhalten): Stärke 1–3
  (`sparkleStrength`, ab Werk 2), bis 56 Punkte und 18 Sterne, Lichtsäule,
  Schein am Boden, Ring (`SP.LEVELS`, `SP.ApplyLevel`); eigene Bilder.
  `SoftTargetInteractRangeIsHard = 0`. Reichweite: das Spiel verliert Kraut
  und Erz bei etwa 15 m (Messung in Lueur, Forever 1.60.1) – weiter geht nicht.

## [1.0.7.14] – 2026-11-16

### Behoben
- Gruppenrahmen „Plastisch“: nach Tod und Wiederbeleben blieb der Balken in
  `gfGone` – `GF.Paint` merkte die Klassenfarbe in `c._wcRel` und malte den
  Verlauf nicht neu. Tot setzt `_wcRel` zurück.

## [1.0.7.13] – 2026-11-16

### Neu
- Tooltip eines Rezept-Gegenstands (`recipeItem` in `data/professions.lua`,
  `PT.RecipeOfBook`, `PT.BookStatus`): je eigenem Charakter mit dem Beruf
  „Gelernt“ / „Kann es lernen“ / „Braucht N (hat M)“ / „Noch nicht gelesen“
  aus `SavedData.professions` (known, scanned, skills). Wunsch eines Spielers.

## [1.0.7.12] – 2026-11-16

### Neu
- Chat: Rechtsklick in ein Chatfenster öffnet die Eingabe mit `/g`
  (`rightGuild`, an; nur mit Gilde; `CH.RightGuild` über `OnMouseUp`, Links
  behalten ihr Menü). Wunsch einer Spielerin – im Code gab es das vorher nicht.

## [1.0.7.11] – 2026-11-16

### Behoben
- Gespräche im Codex-Stil: höchstens 12 Zeilen (`DL.MAX_ROWS`) – die
  Stadtwache von Sturmwind hat 14 Antworten, Klassen- und Berufslehrer
  fehlten. Jetzt 20.

## [1.0.7.10] – 2026-11-15

### Behoben
- Die doppelte Zahl der Bilder seit 1.0.7.5 war die Reihe „Beschwörungen“
  (`ui/bufftimes.lua`): Uhr mit Zahl plus `b.state` mit Sekunden. Zahl der
  Uhr immer aus; Sekunden folgen `numbers` des Abklingzeitmanagers.
- Debuff-Felder: Alpha der eigenen Restzeit auch im Kampf; Teile des Spiels
  nur außerhalb (im Kampf gesperrt, Fehlerbericht `GetRegions` aus
  `/wcui debuffs`).

## [1.0.7.9] – 2026-11-15

### Behoben
- Debuff-Felder: Zahlen blieben trotz Schalter (Bild nach 1.0.7.8) – das
  Spiel schaltet die Zahlen, die es dem Feld gibt, selbst an. Jetzt fest:
  jede fremde Schrift im Feld (bis in Enkel, auch die der Uhr, außerhalb des
  Kampfes alle 3 s neu gesucht, `OC.ScanSlot`) dauerhaft Alpha 0; die
  Restzeit schreibt das Spiel über `SetDurationText` in unsere Schrift in
  einem eigenen Rahmen, dessen Alpha allein dem Schalter folgt. `/wcui debuffs` nennt je Feld Kinder
  und gefundene Schriften mit Text und Alpha.

## [1.0.7.8] – 2026-11-15

### Behoben
- Debuff-Felder weiter doppelt: das Feld des Spiels hat eine eigene Zahl.
  Fremde Schriften des Feldes werden gesammelt (`OC.SlotNumbers`); genau eine
  Zahl, die des Feldes, sonst die unserer Uhr, beide nach `numbers`.
- „Restzeit in Zahlen“ wirkte nur auf einer Reihe: `SetHideCountdownNumbers`
  hielt nicht überall; zusätzlich die Schrift der Uhr über Alpha
  (`OC.CountdownShown`, auch `ui/auras.lua`).

## [1.0.7.7] – 2026-11-15

### Behoben
- Aurensymbole im Engine-Weg (`ui/auras.lua`): keine eigene Restzeit mehr über
  `SetDurationText` neben der Zahl der Uhr des Spiels (Bild: „17“ und „18“).

## [1.0.7.6] – 2026-11-15

### Behoben
- Debuff-Felder des Abklingzeitmanagers: Restzeit doppelt (eigene Zahl über
  `SetDurationText` und die Zahl der Uhr des Spiels). Jetzt nur die Uhr,
  Zahl je nach Schalter „Restzeit“.

## [1.0.7.5] – 2026-11-15

### Geändert
- Minikarte: kein eigenes Symbol näher als 12 Bildpunkte an der Mitte
  (`QH.UnderArrow`, gilt für Stadt-Pins, Questhilfe und Sammel-Atlas) – der
  Spielerpfeil gehört der Minikarte selbst, Kinder liegen immer darüber.
- Stadt-Pins auf der Minikarte nur Bank, Auktionshaus, Briefkasten, Gasthaus,
  Reparieren (`MK.MM_TOWN`).

## [1.0.7.4] – 2026-11-15

### Neu
- Stadt-Pins auf der Minikarte (`mapTownMinimap`, an, wirkt nur mit `mapTown`),
  zusammengefasst unter 11 Bildpunkten Abstand, Tooltip mit allen Arten.

### Geändert
- Zusammenfassen auf der Weltkarte hängt am Zoom (`MK.TOWN_MERGE_PX` = 34
  Bildpunkte, `MK.Visible`, neu gerechnet nur bei spürbarer Zoomänderung).

## [1.0.7.3] – 2026-11-15

### Geändert
- Stadt-Pins (Bild: „sieht echt nicht geil aus“): Pins näher als 5 % der
  Karte werden zusammengefasst (`MK.ClusterTowns`, Symbol der wichtigsten Art,
  Zahl, Tooltip mit allen Arten); runde, kleinere Symbole; Berufslehrer ab
  Werk aus. Sturmwind ab Werk: 61 → 26 Pins.

## [1.0.7.2] – 2026-11-15

### Geändert
- Stadt-Pins (Bild: „nicht zu erkennen, was wer ist“): Symbol je Art
  (`MK.TOWN_ICON`, Symbole aus dem Client), Filter je Art (`mapTown_<Art>`)
  und Knopf auf der Weltkarte (`MK.FilterMenu`) für alle Kartenmarken.

### Neu
- Taschendiebstahl: Beute und Geld binnen 10 s nach dem eigenen Zauber 921
  in Grün über `UIErrorsFrame` (`pickpocketMsg`, an).

## [1.0.7.1] – 2026-11-15

### Behoben
- Debuff-Felder zeigten nie, was am Ziel liegt (Bild aus dem Spiel). Jetzt ein
  Behälter je Reihe mit einem Feld je Debuff (`AddAuraSlot` mit
  `candidateFilters`, wie Naowh Forever „Raid Debuffs“; eigener Code) statt
  eines `AddAuraGroup` je Feld. Nummern: Ränge + Forever-Fassungen
  (`data/debuffids_nf.lua`, erzeugt) + gelernt außerhalb des Kampfes
  (`OC.LearnDebuffs`, `SavedData.debuffIds`). Fluch der Elemente unter
  Forevers 402792. Prüfbefehl `/wcui debuffs`.

## [1.0.7.0] – 2026-11-15

Großes Paket (Wunsch: „Ich will das alles haben“, nach dem Verhalten von
Naowh Forever – kein Code, dessen Lizenz ist „All Rights Reserved“).
Enthält auch die nie einzeln veröffentlichten 1.0.6.26 und 1.0.6.27.

### Neu
- Abklingzeitmanager, Reihe „Eigene Debuffs“: feste Felder je Klasse
  (`OC.DEBUFFS`, Rang 1 aus Classic/Lehrerbestand, alle Ränge über
  `GF.RankSet`), je Feld ein eigenes Fehlt-Symbol unter einem Aurenbehälter
  des Spiels (`HARMFUL|PLAYER`, `spells`), Auswahl je Debuff und „Fehlende
  hervorheben“ im Menü der Reihe; ohne Liste der Klasse alle eigenen Debuffs.
  Gezeigt nur mit feindlichem Ziel, gebaut nur außerhalb des Kampfes.
  `OC.DEBUFF_UNTRAINED`: Nummern ohne Lehrer, ungeprüft.
- `ui/combathelp.lua`: Abklingzeit an der Maus (`cursorCd`, ab Werk aus,
  `UNIT_SPELLCAST_FAILED` + Meldung binnen 0,3 s), GCD-Leiste (`gcd`,
  Grundzauber je Klasse, nur offene Werte), Co-Tank (`coTank`, Aurenbehälter
  auf dem anderen Tank). Plätze `gcd`, `cotank` in `ui/layout.lua`.

- `ui/swingtimer.lua`: Swing-Timer aus `PLAYER_SWING` (Dauer, `Enum.PlayerSwingType`),
  ohne das Ereignis aus, geheime Dauer = kein Balken; Schalter `swing`, Platz `swing`.
- `ui/gearsets.lua`: Leiste der Sets aus `C_EquipmentSet` (im Kampf gemerkt bis
  `PLAYER_REGEN_ENABLED`), „+“ legt ein Set an, Rechtsklick überschreiben/löschen;
  Schmuckleiste aus zwei `SecureActionButtonTemplate` (Platz 13/14), Rechtsklick
  außerhalb des Kampfes legt Schmuck aus den Taschen an. Schalter `gearBar`, `trinketBar`.
- `ui/auctionsell.lua`: Verkaufsliste neben dem Auktionshaus (Wert aus
  `AP.Lookup`, unbekannt = „Preis unbekannt“, `SetPostItem`), automatisch
  unterbieten (1 Silber unter dem günstigsten fremden Angebot, ohne
  `containsOwnerItem`); Preisfeld über Retail-Namen gesucht, ungemessen.
- Lehrer: Abschnitt „Über Quests“ aus `data/trainer_quests.lua` (erzeugt von
  `import_naowh_training.py`, 45 Zauber, `community`).
- Questpfeil: Nadel außerhalb des Bildschirms als Pfeil auf einem Oval
  (`QA.EdgePoint`, `QA.EDGE_RING`), Marke auf Schicht BACKGROUND, Wegpunkt der
  Weltkarte wird verfolgt (`QA.TrackUserWaypoint`, nach dem Schließen der
  Karte, nie im Kampf).

- `ui/talentbuilds.lua` + `data/talenttrees.lua` (erzeugt von
  `import_naowh_talents.lua`, nur Bäume aus dem Client, keine Builds):
  Talentplaner `/wcui talente`, Regeln (Ränge, 5 je Reihe, Vorbedingung, 51),
  Speichern je Konto (`SavedData.talentBuilds`), Teilen `WCTB1:KLASSE:…`,
  Folgen je Charakter mit Hinweis bei freien Punkten.
- `ui/consumables.lua`: Verbrauchsleiste (Klasse 0, sichere Knöpfe, Verteilung
  nur außerhalb des Kampfes). `ui/smallhelpers.lua`: Druiden-Mana, Fokus-
  Zauberleiste, Tarnungserinnerung.
- `ui/attunements.lua` + `data/attunements.lua`: Einstimmungen, Ketten aus der
  Questdatenbank, Tracker, `/wcui einstimmung`.
- `ui/auctionsell.lua`: Ansichten „Meine Auktionen“ (`QueryOwnedAuctions`,
  „vielleicht unterboten“, Zurückziehen per Klick) und „Einkaufsliste“
  (`ui/shopping.lua`, je Charakter, Knopf auf der Berufsseite).
- `ui/fieldjournal.lua` + `data/fieldjournal.lua`, `data/reprewards.lua`
  (erzeugt von `import_naowh_extra.lua`): Tooltip, gezählte eigene Fänge,
  `/wcui feldbuch`, `/wcui ruf`.

- Lehrer: Preise vom Lehrer (`TRAINER_SHOW`, Zuordnung über Name und Rang,
  je Charakter `trainerPrices`), Dämonenbücher des gerufenen Dämons
  (`data/grimoires.lua`, `IsSpellKnown(id, true)`).
- Weltkarte: Stadt-Pins (`mapTown`, `data/towns.lua`: Dienste, Briefkästen,
  Klassenlehrer nur der eigenen Klasse), Farben `townPin`/`mailPin`.
- `ui/qolextra.lua`, Komfortseite „Helfer“ (alles ab Werk aus): Fadenkreuz,
  Mausring, Kampftimer, Heiler-Mana, `SpellQueueWindow` über `PF.SetCVar`,
  Beute-Feed aus `CHAT_MSG_LOOT`, Schließkassetten (`data/lockboxes.lua`),
  Flugpunkt-Erinnerung nach `TAXIMAP_OPENED`.
- `ui/grouptools.lua`: Instanz-Tracker (kontoweit, 10 je Stunde laut
  Gemeinschaft, Kopie über zoneUID), Gruppe betrachten `/wcui inspekt`.
- Bereits vorhanden, nicht doppelt gebaut: Haltbarkeit, „Begleiter fehlt“,
  Sperren, Gebietsübergänge, Laufwege, Makros, Aktionsleisten.

- Berufslehrer: Ränge auf Forever aus `data/proftrainers_nf.lua` (erzeugt von
  `import_naowh_proftrainers.lua` aus Naowh Forever, dort je Rang die Lehrer –
  „von Hand aus Wowhead Forever“), ersetzen Classic ganz (`PRO.Trainers`).
  233 Lehrer, bei 126 wich der Rang ab, 51 waren ohne Rang. Nennt die Quelle
  für einen Rang keine Lehrer: Classic, wenn es den Lehrer dort gibt
  (`classic`), sonst „mindestens bis …“ (`known`). Kräuterkunde und
  Kürschnerei ohne Forever-Daten: weiter Classic.
- Ab Werk aus (Wunsch: bestehende Oberflächen unverändert): `debuffs`, `gcd`,
  `coTank`, `swing`, `gearBar`, `trinketBar`, `consumables`, `druidMana`,
  `focusCast`, `stealthWarn`, `attuneTracker` (OC), `summonTimes` (Falken,
  Erinnerungen), `ahSell`, `ahUndercut`.

### Daten
- Abgleich mit Naowh Forever 1.2.33 (`import_naowh.py`, `NF_VERSION`;
  `import_naowh_prof.py`): Beute u. a. Shaper's Terrace, +153 Questzeilen,
  Fundort Demonsage. Lehrer verglichen, nichts übernommen (Details
  `docs/systems/dungeons.md`).

## [1.0.6.27] – 2026-11-15

### Neu
- Eigener Abklingzeitmanager: Reihe „Eigene Debuffs“ (`ocd_debuffs`,
  Schalter `debuffs`, ab Werk an) – Aurenbehälter des Spiels am Ziel mit
  `HARMFUL|PLAYER`, Restzeit vom Behälter; Größe/Anordnung über
  `OC.RowMenu(…, "debuffs")`, angewandt nur außerhalb des Kampfes, Zeigen
  über Deckkraft. Wunsch nach dem Verhalten von Naowh Forever (Raid Debuffs
  über AuraContainer), kein Code übernommen (ohne Lizenz).

## [1.0.6.26] – 2026-11-15

### Behoben
- Buffzeiten: zweiter Falke setzte die Uhr des ersten neu (Bilder: 14 s →
  beide 17 s). Vermutlich meldet der Client die Beschwörung doppelt; bei
  `stack`-Gruppen zählt eine Wiederholung binnen 0,5 s nicht.

### Geändert
- Buffzeiten: Gruppen mit `ownRow` (Falke) in eigener Reihe
  `WeintCodexSummonTimes` (Mover `summontimes`, „Beschwörungen“,
  `ui/layout.lua`), nicht mehr beim Aspekt und nicht im Abklingzeitmanager
  (`BT.Entries(..., own)`).

## [1.0.6.25] – 2026-11-15

### Geändert
- Gruppenrahmen „Plastisch“: dunkle Schrift auf hellen Klassen zurückgenommen
  (Rückmeldung: „sieht richtig schlecht aus“, „lass den Namen in weiß“) –
  weiß mit schwarzem Schatten auf allen Klassen.

## [1.0.6.24] – 2026-11-15

### Geändert
- Buffzeiten: Gruppen mit `stack` (Falke) zeigen je Beschwörung ein Symbol
  mit eigener Uhr (`a.earlier`, Eintrag `e.start`); „×2“ entfällt.
- Gruppenrahmen „Plastisch“: dunkle Schrift, wenn die Klassenfarbe heller als
  0,8 (Luminanz) ist; „Wird belebt“ → „Belebt …“ (passte nicht).

## [1.0.6.23] – 2026-11-15

### Behoben
- Buffzeiten: „Falke beschwören“ fehlte in 1.0.6.22 ganz – die Gruppe kam
  nie in `BT.CLASSES.HUNTER` (Ersetzung im Code griff nicht, ungeprüft).
  Jetzt drin, mit `noAura` (der Abgleich ohne Aura auf dem Spieler hätte sie
  sofort wieder entfernt). Prüflauf im load_test.

### Geändert
- Gruppenrahmen „Plastisch“ (Rückmeldung: Glanz irritiert, Rollen schwer zu
  erkennen): `gfGloss` 0,22 → 0,07, `gfShade` 0,35 → 0,22, `gfBevelHi`
  0,30 → 0,18; Rolle/Krone 14 px mit schwarzem Umriss aus demselben Symbol.

## [1.0.6.22] – 2026-11-15

### Geändert
- Gruppenrahmen (Wunsch: „mehr dreidimensional, mehr Pepp“): Aussehen
  `relief` ab Werk – Lebensbalken mit senkrechtem Verlauf
  (`gfReliefLow`/`gfReliefHigh`), Glanz oben (`gfGloss`), Schatten unten
  (`gfShade`), Kanten (`gfBevelHi`/`gfBevelLo`), Hintergrund `gfReliefBack`.

### Neu
- Buffzeiten: Jäger-Gruppe `falcon` („Falke beschwören“, neu auf Forever,
  Nummer unbekannt – über den Namen erkannt), 18 s laut Tooltip, Restzeit als
  Zahl, bis zu zwei Falken (`stack`). Im Kampf nur, wenn der Client die
  Zaubernummer nicht geheim liefert.

## [1.0.6.21] – 2026-11-15

### Geändert
- Gruppenrahmen (Wunsch: „muss schöner“, Bild der Beispielgruppe): Aussehen
  `look` – `dark` (ab Werk: Balken `gfDarkFill`, fehlendes Leben als
  Hintergrund in Klassenfarbe × `gfMissing`, Name in Klassenfarbe) oder
  `class` (Balken in Klassenfarbe × 0,85, Name weiß). `GF.Paint`. Name oben
  links hinter Rolle/Krone (`Btn:PlaceName`), Leben oben rechts, Schatten
  hinter Text, Rolle/Krone ohne Plakette (12 px), Zielmarkierung mittig,
  Rand um das eigene Ziel (`targetRing`, `PLAYER_TARGET_CHANGED`), helle
  Fläche beim Überfahren, Tote/Offline `gfGone`. „Ziel der Mitspieler“ und
  „Fehlende Buffs“ unter „Erweitert“ (15 sichtbare Einstellungen).

## [1.0.6.20] – 2026-11-15

### Neu (nicht im Spiel bestätigt)
- Gruppenrahmen 2.0 (Wunsch: „wie VuhDo oder VoidBox, mit Klickzaubern“):
  `source` ab Werk `own` (die eigenen Rahmen); die Rahmen des Spiels bleiben
  wählbar. Wer `game` ausdrücklich gewählt hatte, behält es.
  - HoT-Felder (`hot1..4`, `hotNPos`, `hotSize`, `hotTimer`): je Feld ein
    Container `HELPFUL|PLAYER` mit `includeSpellIDs` (alle Ränge:
    `T.RankChain` und Lehrer-Voraussetzungen mit gleichem Namen,
    `GF.RankSet`). Vorschläge je Klasse `GF.CLASS_HOTS` (Classic-Nummern).
  - Bannring (`UIAuras.DispelRing`, `dispelRing`): Container `HARMFUL|RAID`,
    vier Randstreifen, Farbe über eine Kurve des Spiels
    (`GameColors.dispel*`).
  - Sortierung (`partySort`/`raidSort`: Gruppe, Rolle, Klasse, Name) über
    Attribute des Kopfrahmens; Tankrahmen (`tankEnabled`, `roleFilter TANK`,
    Platz `gf_tank`).
  - Vorschau `/wcui gruppentest N` (bis 40, ab 6 im Schlachtzugsrahmen).
  - Klickzauber nach jedem Neuaufbau (`GF.ApplyClicks`), Seitentasten über
    das Überfahren (1.0.6.18).
  - Technik der Aurenbehälter mit Zauberfilter und des Bannrings nach
    VoidBox (MIT, Copyright (c) 2026 VoiD911); eigener Code. Aus VuhDo
    (keine Lizenz gefunden) nichts übernommen.

### Behoben (nicht im Spiel bestätigt)
- „Verboten: CopyToClipboard()“ (Bericht, Krieger 29): „Name kopieren“ im
  Menü einer Einheit, das WeintCodex selbst geöffnet hat (Flüsterfenster,
  Menü mit Zusatztaste), ist für Addons gesperrt. Statt des Fehlers öffnet
  sich ein Fenster mit dem Namen zum Kopieren (`ER.NoteMenu`,
  `ER.CopyFallback`, zwei Minuten nach dem Öffnen).

### Fehlerberichte
- Jeder Bericht trägt jetzt „--- Umstände ---“ (`ER.Context`: Kampf und
  Sperre, Instanz, Unterzone, Gruppe/Leiter, tot/Geist/beritten, Ziel nur als
  Art, Rahmen unter der Maus samt Eltern, offene Fenster, Gruppenrahmen,
  Profil, andere geladene Addons) und „--- Spur ---“ (`ER.Trace`, letzte 180 s:
  Fenster auf/zu über `ShowUIPanel`/`HideUIPanel`, Kampf, Zonen, Händler/
  Post/Bank/Handel/Beute, Bosskampf, gewirkte Zauber, `/wc`- und
  `/wcui`-Befehle, Menüs und Klickzauber von WeintCodex). Keine Namen anderer
  Spieler, kein Chat. Aufrufkette 20 statt 14 Zeilen. Kommt über `stack` ohne
  Änderung an der Companion mit; der Bot hängt lange Berichte ganz als
  `bericht.txt` an (WeintCodex-Bot, gleicher Branch).

## [1.0.6.19] – 2026-11-15

### Behoben (nicht im Spiel bestätigt)
- `ChatFrameEditBox.lua:713: attempt to perform arithmetic on a secret number
  value (execution tainted by 'WeintCodex')` beim Klick auf einen Chatreiter:
  `UpdateHeader` rechnet mit der Breite der Kopfzeile; `K.SetFont` auf
  `editBox.header` (`ui/chat.lua`) entfernt. Woher die verunreinigte
  Ausführung kommt, ist nicht gemessen.

## [1.0.6.18] – 2026-11-15

### Behoben (nicht im Spiel bestätigt)
- Klickzauber auf Maustaste 3–12: gemessen mit 1.0.6.17 – Rahmen auf „jede
  Maustaste“, Taste 8 belegt, trotzdem kommt nur Links an. Jetzt legt ein
  geschützter Schnipsel beim Überfahren eines Rahmens die Taste auf einen
  eigenen Knopf (`CC.ApplyHover`, `SecureHandlerBaseTemplate`, `WrapScript`
  OnEnter/OnLeave, `SetBindingClick`/`ClearBindings`), Makro
  `/cast [@mouseover,exists] Zauber`. Verhalten wie Clique, eigener Code.

## [1.0.6.17] – 2026-11-15

### Behoben (nicht im Spiel bestätigt)
- Klickzauber: Rahmen mit einer Belegung ab Maustaste 3 bekommen
  `RegisterForClicks("AnyUp")` (`CC.ApplyTo`, `allClicks`). Die Gruppenrahmen
  des Spiels nehmen ab Werk nur Links/Rechts – Taste 8 erreichte den Rahmen
  nie (gemessen: „Letzte Klicks: noch keiner“) und lief zur Tastenbelegung
  des Spiels durch. Verhalten wie bei Clique (nur Tatsache, kein Code – „All
  rights reserved“). Linksklick wirkt auf solchen Rahmen beim Loslassen.
- Automark: „erledigt“ gilt nicht mehr, wenn der Client offen sagt, dass die
  Markierung fehlt (`Lost`, `RAID_TARGET_UPDATE`); nachgereichtes Einklappen
  schließt kein frisches Angebot mehr (`AM.WithdrawLater`); Grund im Chat,
  wenn niemand eine Rolle hat oder der Spieler nicht markieren darf
  (`AM.Tell`); `/wcui markieren` (`AM.Again`). Ursache der Meldung nicht
  gemessen.

## [1.0.6.16] – 2026-11-15

### Behoben (nicht im Spiel bestätigt)
- Klickzauber: Maustasten mit „überall“ auch als Attribut auf den Rahmen
  (bisher nur Vorrang-Belegung; ein Klick auf einen Rahmen erreicht die
  Belegung womöglich nicht). Weiter Segen des Schutzes auf Taste 8.
- `/wcui klick`: Maustasten 1–12 statt 1–2 (Taste 8 fehlte im Bericht), dazu
  Makrotext jeder Tasten-/„überall“-Belegung.

## [1.0.6.15] – 2026-11-15

### Behoben (nicht im Spiel bestätigt)
- Klickzauber (Meldung: „Segen des Schutzes auf Maustaste 8 landet in der
  Gruppe beim Paladin selbst“): jede Zauber-Belegung an Rahmen ist jetzt ein
  Makro `/cast [@mouseover,exists] Zauber` – bisher nur mit Zusatztaste
  (1.0.5.45). Ursache nicht gemessen; Verdacht: Selbstzauber-Taste von der
  Maussoftware mitgeschickt oder automatisches Selbstzaubern.

## [1.0.6.14] – 2026-11-15

### Behoben
- Taschen: Kopf „Leer“ mit Taschennamen lief über den Block hinaus; die
  Taschen stehen jetzt im Tooltip (`BG.EmptyLines`).

## [1.0.6.13] – 2026-11-15

### Behoben (nicht im Spiel bestätigt)
- Taschen (Meldung: „Inventar voll, laut Anzeige 2 Plätze frei“): die
  Reagenzientasche (`Enum.BagIndex.ReagentBag`) gilt als Spezialtasche, auch
  wenn der Client Taschenart 0 meldet; der Kopf „Leer“ nennt die Taschen der
  freien Plätze (`BG.EmptyText`). Ursache der Meldung nicht gesichert.

## [1.0.6.12] – 2026-11-14

### Behoben
- „Blockiert: UNKNOWN()“ aus `MS.Send` (`ui/messenger.lua:1120`): die Sperre
  des direkten Flüsterns war erwartet und wurde aufgefangen (Text in die
  Chatzeile, `msgDirect` aus), das Fehlerfenster meldete sie trotzdem.
  `ER.Expect`/`ER.Expected` (`ui/errors.lua`): eine angekündigte Sperre ist
  kein Fehler. Gemessen damit: direktes Flüstern ist auf Forever gesperrt
  (mindestens in der Lage des Spielers – welche, nennt der Bericht nicht).

## [1.0.6.11] – 2026-11-14

### Neu (nicht im Spiel bestätigt)
- Bosskämpfe: Wirkung einer Fähigkeit (`BM.EFFECTS`, `BM.EffectOf`) – gelesen
  aus `C_Spell.GetSpellDescription` über Stichworte (deutsch/englisch), keine
  eigene Angabe. An Zauberleisten und gelernten Leisten („Name · Furcht“),
  groß in der Mitte bei Furcht, Rückstoß, Übernahme, Schlaf, Verwandlung,
  Betäubung, Stille (`BM.EffectWarn`, auch bei Sofortzaubern), zum Pull eine
  Zeile aus `J.Abilities` (`BM.EffectAnnounce`). Schalter `bossEffects`, ab
  Werk an. Dieselbe Kennzeichnung an den Fähigkeiten im Dungeonkompendium.

## [1.0.6.10] – 2026-11-14

### Neu
- `/wcui dungeonkarte` (`DM.Probe`, `ui/dungeonmap.lua`): Instanz und Nummer,
  Karte im Codex, Zone/Unterzone/Minikarte, Karte des Spiels mit Art,
  `C_Map.GetPlayerMapPosition`, `UnitPosition`, Blickrichtung – im Chat und im
  Fenster zum Kopieren. Nur gelesen. Messung für: Position auf der
  Dungeonkarte, Ebene nach Unterzone.

## [1.0.6.9] – 2026-11-14

### Neu
- Karten von Santiago Reyes für Drowned City (2 Ebenen), Krol'dok, Alcaz (2),
  Blackmaw Hold (6) und Shaper's Terrace (2) – auf seiner neuen Seite
  (sreyesmaps.com) inzwischen veröffentlicht. `data/dungeonmaps_forever.lua`,
  `media/dungeonmaps/` (+5 MB im Paket, geladen erst beim Anzeigen).
  Instanz-IDs 2970, 3039, 2994, 2974, 3001 aus dem Journal-Abgleich, im Spiel
  nicht geprüft.

## [1.0.6.8] – 2026-11-14

### Neu
- Dungeonquests abgeglichen mit der Questliste des Naowh-Journals vom 13.11.
  (`J.NF_QUESTS`, erzeugt von `import_naowh.py`): 46 Quests in 18 Dungeons,
  darunter alle der vier neuen (Krol'dok 4, Alcaz 3, Blackmaw 7, Shaper's
  Terrace 5). Welche Quest zu welchem Dungeon gehört, sagt die Liste; Stufe,
  Seite, Geber und Abgabe kommen aus `data/questdb.lua`. Keine Texte, keine
  Belohnungen. 9 ohne Geber, 12 ohne Abgabe (im Bestand nicht bekannt).

### Behoben (nicht im Spiel bestätigt)
- Erinnerungen: die Gruppenfassung eines Klassenbuffs erfüllt die Regel
  (`R.ALSO`: Arkane Brillanz, Gebet der Seelenstärke, Gabe der Wildnis, Große
  Segen). Meldung „Lagerfeuerbuffs ersetzen die Klassenbuffs“: wird der eigene
  Buff mit „Ein mächtigerer Zauber ist bereits aktiv“ abgewiesen, schweigt die
  Regel, bis einer der Buffs von dem Moment endet (`R.SpellBounced`).

## [1.0.6.7] – 2026-11-14

### Behoben (nicht im Spiel bestätigt)
- „Blockiert: SetPassThroughButtons / SetPropagateMouseClicks“ aus der Weltkarte:
  - Karte öffnen über den Kartenknopf des Spiels (`WeintCodex.AttachMapToggle`,
    Makroknopf `/click …`) statt `ToggleWorldMap` aus dem Addon: Minikarte
    (Rechtsklick, `MC.Overlay`) und Koordinaten der Chat-Infozeile. Ohne
    Kartenknopf bleibt der alte Weg.
  - Wegpunkt (Zielmarke im Raum) und Questverfolgung im Dungeon über
    `UIKit.QuietMap`: die Karte hört währenddessen nicht mit.
- Zielmarke im Raum bleibt ab Werk an.

### Neu
- `UIKit.MapTaintReport` (`issecurevariable` auf Feldern der Weltkarte): `/wcui karte`
  und Anhang an Fehlerberichte aus der Weltkarte.

### Offen
- „Auf der Karte zeigen“ (`C_Map.OpenWorldMap` mit Zone) läuft weiter aus dem Addon.

## [1.0.6.6] – 2026-11-14

### Behoben
- „Blockiert: SetPassThroughButtons“ beim Öffnen der Weltkarte: `WorldMapFrame`
  nicht mehr in `MW.WINDOWS` (ein vom Addon gesetzter Platz verunreinigte den
  Aufbau über `ShowUIPanel`). Nicht im Spiel bestätigt.

## [1.0.6.5] – 2026-11-14

### Behoben
- Sammel-Atlas: Stellen werden auf die Gebietskarte (Kartentyp 3) umgerechnet
  (`GA.ZoneOf`, `GA.Normalize`, `K.WorldToMap`), alte einmal verschoben
  (`GA.Migrate`); höhere Ränge von Kräutersammeln/Bergbau in `GA.SPELLS`.

## [1.0.6.4] – 2026-11-14

### Behoben
- Ruckler nach dem Kampf: `K.AfterCombat` nimmt dieselbe Funktion nur einmal
  in die Warteschlange (gemessen: „Grundlage“ ~0,8 s, ~10 MB nach dem Kampf).
- `K.HeldSize` überspringt Tabellen, die ein Addon nicht lesen darf.

## [1.0.6.3] – 2026-11-14

### Neu
- `/wcui speicher`: längster Einzelaufruf je gemessenem Teil (`K.prof`, `peak`),
  um Ruckler nach dem Kampf zuzuordnen.

## [1.0.6.2] – 2026-11-13

### Neu
- Eingänge (`J.HAND_ENTRANCES`) für Krol'dok Stronghold, Alcaz Island Prison,
  Blackmaw Hold; Shaper's Terrace korrigiert (Un'Goro statt Tausend Nadeln).

## [1.0.6.1] – 2026-11-13

### Neu
- Dungeonkompendium: 37 Bossbilder und vier Kopfbilder, damit jeder Dungeon
  und jeder Boss bebildert (`data/artwork.lua`, `make_artwork.py`).
- Bosslisten (`community`, unvollständig, nur was zwei Sammlungen übereinstimmend
  nennen): Krol'dok Stronghold 6, Alcaz Island Prison 5, Blackmaw Hold 8
  (vorher umstritten), Drowned City +2.
- Beute: Naowh Dungeon Journal 1.2.30 neu eingelesen; von Hand Blazeroar und
  Shaper's Terrace; Classic-Beute für Theldren, Blood Steward of Kirtonos,
  Crimson Hammersmith, Jarien and Sothos (`J.CLASSIC_LOOT_HAND`).
- Questdatenbank (653 neue Quests), Rezeptherkunft, Naowh Professions neu
  eingelesen; Seite „Beute“ aus AtlasLoot v1.3.8.
- `data/boss_npcs.lua`: NPC-Nummern der neuen Bosse aus Naowh (240 von 250).

### Technisch
- `import_naowh.py` und `make_boss_npcs.py` behalten Namen bzw. Nummern der
  vorigen Fassung, wo die neue Quelle keine mehr liefert.

## [1.0.6.0] – 2026-11-13

### Technisch
- Durchsicht mit statischer Prüfung über `core/`, `modules/`, `ui/`: keine
  versehentlichen globalen Variablen, keine fehlerhaften Zuweisungen gefunden.
  Fünf nirgends aufgerufene lokale Funktionen entfernt. Kein geändertes
  Verhalten.

## [1.0.5.69] – 2026-11-13

### Neu
- Komfort (`ui/selftext.lua`, Schalter `selfText`, aus): Schaden und Heilung
  am Spieler als schwebende Zahl aus `UNIT_COMBAT`, eigener Anker `selftext`.
- Erinnerungen: „Kräuter- oder Mineraliensuche aus“ (`trackRemind`,
  `GT.TrackHit`) und „Dein Gruppenbuff fehlt jemandem“ (`groupBuffs`,
  `GX.GroupMissing`; nicht für Paladine).

### Geändert
- Suche wechseln: nach drei wirkungslosen Wechseln 60 s Pause statt
  dauerhaft aus; ganz aus nur noch bei Sperre durch das Spiel.

## [1.0.5.68] – 2026-11-13

### Behoben
- Erinnerungen: ohne „Auch im Kampf“ wurde im Kampf nichts gemeldet – auch
  nicht ein selbst gewirkter Buff, den die eigene Uhr als abgelaufen kennt
  (`R.ClockHit`). Der kommt jetzt immer; läuft er im Kampf ab, wird sofort
  neu geprüft. `/wcui erinnerungen prüfen` nennt Uhr und Schalter.

## [1.0.5.67] – 2026-11-12

### Behoben
- Bestand: Banktaschen kommen aus `Enum.BagIndex` (sonst gerechnet); ein
  Platz, der schon eigene Tasche ist (Reagenzientasche), zählt nie als Bank.

### Neu
- `/wcui erinnerungen prüfen` (`R.Diagnose`): je Regel gelernt, Rolle, gilt,
  Buff lesbar, erinnert.

## [1.0.5.66] – 2026-11-12

### Geändert
- Glitzern an Kraut und Erz (`ui/sparkles.lua`): 14 weiche Punkte, die
  aufsteigen und verglimmen, dazu 4 kurze Sterne – statt sechs fester Sterne.

## [1.0.5.65] – 2026-11-12

### Behoben
- Questpfeil: „Höhenunterschied ≈ 371 m“ bei 12 m zum Ziel. Die Rechnung aus
  der Navigation des Spiels gilt nur noch, wo die Geländekarte keine Höhen
  kennt, und nur glaubhafte Werte (≤ 150 m, nicht steiler als 1,5 × Abstand,
  bis 60 m frei).

## [1.0.5.64] – 2026-11-12

### Neu
- Questpfeil (3D-Stil): zwei weitere Bildtafeln `arrow3d_up`/`arrow3d_down`
  (Spitze +32° / −17°, je 64 Drehungen, aus `make_ui_media.py`); gewählt über
  `QA.pitch`. Richtung aus der Geländekarte hält bis 5 m (Hysterese).

## [1.0.5.63] – 2026-11-12

### Neu
- Questpfeil: Klick auf den Pfeil öffnet eine Liste der Quests (höchstens 12,
  eigener Kontinent); die Wahl bleibt beim Pfeil, kein C_SuperTrack.
- Questpfeil: Schalter „Erst alles erledigen, dann abgeben“ (`collect`).
- Questpfeil: Schalter „Symbole vor den Quests“ – setzt die Spieleinstellung
  `questPOI` über das Profil (gemerkt, zurückgegeben); `/wcui pfeil` nennt sie.
- Questpfeil: höher/tiefer aus den Höhen der Geländekarte (`NV.HeightsAt`,
  `QA.TerrainHeight`), kleiner Pfeil mit Bewegung.
- Berufe: Knopf „Lagerfeuer“ – Lagergegenstände aller Berufe auf einer Seite.

### Behoben
- Questpfeil: zeigte neben dem Laufweg bis zu zwei Sekunden auf eine schon
  passierte Ecke zurück. Jetzt Fortschritt entlang des Wegs (`QA.Follow`),
  Vorausschau wächst mit dem Abstand zum Weg, Drehung geglättet (`QA.Ease`).

## [1.0.5.62] – 2026-11-12

### Geändert
- Berufe: deutsche Namen dreier Forever-Gegner, die Baupläne fallen lassen.

## [1.0.5.61] – 2026-11-12

### Neu
- Berufe: Abschnitt „Fürs Lagerfeuer“ – Lagergegenstände je Beruf (Nummern
  279930–279999), nach Lernstufe, mit Herkunft; Sonderzutaten ohne bekannte
  Herkunft werden so benannt.

### Behoben
- Rezeptsuche: Feld in eigener Zeile, überlappte „Alle zeigen“.

## [1.0.5.60] – 2026-11-12

### Neu
- Berufe: Rezeptsuche über alle Berufe (deutscher Name aus dem Spiel, Name im
  Bestand, hergestellter Gegenstand), je Treffer Beruf und Herkunft,
  höchstens 40 Treffer; Klick öffnet die Details.

## [1.0.5.59] – 2026-11-12

### Behoben
- Rolle aus den Talenten: Punkte je Baum zuerst aus dem 3. Wert (alte Form),
  sonst aus dem 5.; vorher galt ein Schutzpaladin womöglich als „ohne Talente“
  und bekam keine Erinnerung an Zorn der Gerechtigkeit.
- Erinnerungen: Regeln mit Rolle zeigen „als Tank“ in der Liste.

## [1.0.5.58] – 2026-11-11

### Behoben
- Flüstern als Messenger: Lua-Fehler „secret number value … tainted by
  WeintCodex“ in der Chatzeile, wenn das Fenster im Kampf oder in einer
  Instanz der offenen Chatzeile den Fokus nahm. Dort bleibt sie jetzt offen.

## [1.0.5.57] – 2026-11-11

### Behoben
- Segen verteilen: „noch 1 ohne Segen“ blieb nach dem Segnen stehen. Die
  Schwelle „Neu segnen ab Restzeit“ (5 Minuten) lag über der Dauer eines
  kurzen Segens; sie gilt jetzt höchstens für ein Viertel der gelesenen Dauer.

## [1.0.5.56] – 2026-11-11

- Berufe: Hinweis auf Ränge ohne Lehrer oben in der Lehrerkarte; ist der nächste Rang
  Buch oder Quest, steht der Abschnitt vor den Lehrern.

## [1.0.5.55] – 2026-11-11

- Berufe: Sammelstellen im Gegenstands-Tooltip (`PRO.GatherLine`, `P.NF_NODES`);
  Detailbereich je Seite einstellbar (`WeintCodex.SetDetailWidth`, `SetInspector(blocks, width)`),
  Berufe 300 px, Rezeptkarte 58 %, Lehrerzeilen 48 px.

## [1.0.5.54] – 2026-11-11

- Berufe: Abgleich mit Naowh Forever: Professions (`data/professions_nf.lua`, erzeugt von
  `.github/scripts/import_naowh_prof.py`, nur Fakten, `community`): Herkunft je Rezept
  (`PRO.NFSources`), Lehrerkosten, Ränge (`P.NF_RANKS`), 49 Lehrer (`P.NF_TRAINERS`),
  Reagenzhändler (`PRO.ReagentVendor`), Lehrer-Kennung korrigiert, fehlende Lernstufen.

## [1.0.5.53] – 2026-11-11

- Berufe: Lehrerzeile mit Knopf oben rechts, zweite Zeile über die ganze Breite;
  `BookRow` dreizeilig; Rezeptkarte 64 % (vorher 62 %), Fertigkeitszahlen 10 pt.
- CI: Lua 5.1.5 im Repo (`.github/vendor/lua-5.1`), ohne Netz gebaut.

## [1.0.5.52] – 2026-11-11

- Berufe: `PRO.RankBookLines` setzt `req` auch für Ränge über eine Quest – `DrawRankBooks`
  brach mit „attempt to concatenate field 'req'“ ab (Erste Hilfe, Kochkunst). Test zeichnet jetzt.

## [1.0.5.51] – 2026-11-11

- Berufe: Rangbücher als Zeilen je Händler mit Questpfeil (`BookRow`), Kopfzeile ohne Zahl
  leer (vorher Rest „… Rezepte“ aus dem Vorrat).
- Angel-Logbuch: Fang auch ohne `IsFishingLoot` (Beute ≤ 35 s nach eigenem Wurf, auch
  `LOOT_READY`), Wurf auch über den Namen „Angeln“.
- CI: Lua 5.1 aus dem Quelltext (`.github/scripts/install_lua.sh`), Läufer `ubuntu-24.04`.

## [1.0.5.50] – 2026-11-11

- Berufe: `data/recipe_sources.lua` (erzeugt von `.github/scripts/import_recipesources.py`
  aus der Questie-Datenbank für Forever, `community`): Händler, Beute, Objekte, Quests je
  Rezeptgegenstand und Rangbuch. `PRO.Vendors` nimmt sie vor den Classic-Händlern,
  `PRO.Origin` nennt Beute/Quest/Weltbeute; Lehrerkarte „Ränge ohne Lehrer“
  (`PRO.RankBookLines`), Weg zum Maximalwert nennt den Händler des Buchs.

## [1.0.5.49] – 2026-11-11

- Klickzauber: Selbstzauber-Taste (`SetModifiedClick("SELFCAST", "NONE")`, ohne `SaveBindings`)
  für die Sitzung aus, solange ein Zauber auf ihrer Zusatztaste liegt; alter Wert zurück, wenn
  keine mehr da ist. Gemessen: mit Alt als Selbstzauber-Taste ging das Schild trotz Makro mit
  ausdrücklichem Ziel auf den Priester (Clique warnt in demselben Fall nur).

## [1.0.5.48] – 2026-11-11

- Auftragsfenster: Eckmasken der Knöpfe in der Farbe der Fläche (vorher `bgDark` auf
  `surface3` = dunkle Ecken); Annehmen/Erledigt primär, Ablehnen/Stornieren rot ohne Rand
  (`CreateButton{ border = false }`); Fußleiste 4 px höher.

## [1.0.5.47] – 2026-11-11

- Aufträge: Fenster nach jedem Einloggen/`/reload`, solange einer offen oder angenommen ist
  (vorher nur bei neuen offenen); Zeile dreigeteilt (Titel + Status mit Farbstreifen, Zeile,
  Knopfstreifen), Ablehnen/Stornieren als schlichte Knöpfe.

## [1.0.5.46] – 2026-11-11

- Bestand-Tooltip: eingeloggter Charakter als „Du“ zuerst (auch ohne Bestand), Twinks
  darunter unter „Twinks“ (Bericht: Bank eines Twinks für den eigenen gehalten).
- Aufträge: Statuszeile nach dem Einloggen (bei offenen Aufträgen) und bei `/wc aufträge`,
  inkl. „von der Companion noch nie etwas bekommen“ – Diagnose, Ursache noch offen.

## [1.0.5.45] – 2026-11-10

- Klickzauber auf Rahmen mit Zusatztaste: `type=macro` mit `/cast [@mouseover,exists] Zauber`
  statt `type=spell` – gemessen (`/wcui klick`): Alt + Rechts auf den Gruppenrahmen ging mit
  Selbstzauber-Taste Alt und autoSelfCast auf den Priester.

## [1.0.5.44] – 2026-11-10

- Klickzauber „überall“: hilfreiche Zauber (`C_Spell.IsSpellHelpful`/`IsHelpfulSpell`) nur auf
  Freunde – Maus, Ziel, Ziel des Ziels, dann selbst. Vorher nahm `@target,exists` auch Gegner,
  und das Spiel legte das Schild auf den Priester.

## [1.0.5.43] – 2026-11-10

- Speicher nach `/wcui speicher`: Abklingzeitmanager liest Uhren nur nach Ereignis/alle 2 s,
  ordnet nur bei Änderung an; Bestand gebündelt (2 s, nie im Kampf); `GG.Frames` gemerkt;
  Erfahrungsbalken ohne Mausabfrage je Bild; Minikarte/Chat-Infozeile nur in Bewegung bzw.
  bei Ereignissen; Bosskämpfe prüfen Nicht-Bosse einmal je GUID.

## [1.0.5.42] – 2026-11-10

- `/wcui speicher`: 131 bisher ungemessene Ereignis-/Takt-Behandler über `WeintCodex.Measured`
  (core/main.lua, auch für core/modules), Top 25 statt 12, „Meiste Zeit“, geschätzte Größe
  der gespeicherten Daten und Datentabellen (`K.HeldReport`), Ergebnis im Kopierfenster.

## [1.0.5.41] – 2026-11-10

- Plaketten: Bosse zusätzlich per Namensabgleich, nur in Instanzen (`NP.BossNames`,
  `NP.IsBossName`): Dungeonseiten mit Zweitnamen, Kompendium de/en, neue Dungeons.

## [1.0.5.40] – 2026-11-10

- Berufe der Gilde: Rezeptbuch je Person (`PT.OpenBook`, Suche, Details rechts) und
  Suche über alle auf der Übersicht (`PT.GuildSearch`).
- Plaketten: Bosse auch über ihre NPC-Nummer (`NP.IsBossNpc`, `data/boss_npcs.lua` und
  neu `data/boss_npcs_forever.lua`, 23 Bosse der neuen Dungeons aus der Questie-Datenbank).

## [1.0.5.39] – 2026-11-10

- Talentpunkte: eigene Kachel `WeintCodexTalentNote`, wenn das Modul Erinnerungen aus ist;
  neue Stufe aus `PLAYER_LEVEL_UP` (`R.levelHint`), Nachprüfung nach 1 und 3 s; nie im Kampf.

## [1.0.5.38] – 2026-11-09

- Dungeonkarten der neuen Forever-Dungeons (Dalaran 2 Ebenen, Ruinen von Lordaeron, Hall of
  Thanes, Ausgrabungsstätte): Zeichnungen von Santiago Reyes – Atlas de Azeroth: Forever, mit
  seiner Erlaubnis für Addons, Wasserzeichen unverändert, Nennung unter der Karte.
  `data/dungeonmaps_forever.lua`, `media/dungeonmaps/` (DXT1, je Ebene 384 KB statt 1,4 MB,
  `.github/scripts/make_dungeonmaps.py`).

## [1.0.5.37] – 2026-11-09

- Berufe: Gelb/Grün/Grau von 23 Rezepten aus SkillUp Forever (Client-Build 1.60.1.70862),
  als `THRESHOLD_FIX` in `import_foreverguide.py`; Lernstufen und Grün-Rundung unverändert.

## [1.0.5.36] – 2026-11-09

- Lehrer: `data/trainer.lua` abgeglichen mit What's Training 11.4.0 (901 Preise, 5 Stufen,
  10 neu, 18 weg); gegengeprüft mit Naowh Forever (Client-Build 1.60.1): Stufen gleich.
- Lehrer: Reiter „Teleport & Portale“ (nur Magier), Portallehrer aus der Questie-Datenbank
  (`data/portaltrainers.lua`), Karte und Pfeil; Teleport: Dalaran ohne bekannten Lehrer.
- Erinnerung „Segen“ (Paladin) ohne Rettung/Licht – nicht mehr beim Lehrer.

## [1.0.5.35] – 2026-11-09

- Erinnerungen: Talentpunkte unabhängig von ruhigen Orten/„Wo“; Zahl = höchster Wert aus
  `UnitCharacterPoints`, `GetUnspentTalentPoints` und Stufe − 9 − verteilte Punkte.

## [1.0.5.34] – 2026-11-09

- Gespräche im Codex-Stil: Antwortzeilen mit Umbruch, Höhe geschätzt (`DL.RowHeight`, bis 4 Zeilen).
- Plaketten: Titel freundlicher NPCs unter dem Namen (`NP.NpcTitle`, Zeile 2 der Tooltipdaten).

## [1.0.5.33] – 2026-11-09

- Post: Kontakte/Entwürfe als Ansicht in der Seitenleiste (`PO.ShowView`), „Zurück“,
  „Bearbeiten“ (Favoriten, Bereiche aus/ein `postal.hidden`, Zuletzt/Entwürfe löschen);
  Battle.net nur noch eigener Realm.
- Taschen: Questgegenstände mit goldenem Rand und gelbem „!“ (`GameColors.questBang`).

## [1.0.5.32] – 2026-11-09

- Post-Kontakte: Favoriten (`postal.favs`, über das Feld „An“ merken),
  Freunde (`C_FriendList`), Battle.net-Freunde online in WoW; je Bereich höchstens 10.

## [1.0.5.31] – 2026-11-09

- Post: alle Knöpfe, Suche und Filter in einer Leiste „Post-Hilfe“ neben dem
  Postfenster (`WeintCodexPostSide`); die Posttasche rückt daneben.

## [1.0.5.30] – 2026-11-09

- Klickzauber „überall“: Makro `/cast [@mouseover,exists,nodead][@target,exists,nodead][] Name`
  statt `/cast Name` – ohne Ziel oder mit Alt ging es auf den Spieler.

## [1.0.5.29] – 2026-11-08

- Neu `ui/postal.lua` (Komfortseite „Post“, ab Werk aus): Posteingang,
  Posttasche, Schreiben, Versandregeln – Verhalten nach Kerzo Postal Suite,
  eigener Code (Vorlage ohne Lizenz). Post im Bestand (`IV.SetMail`/`AddMail`).

## [1.0.5.28] – 2026-11-08

- Fehlerfenster freundlich (`ER.FRIENDLY`), Knopf „Melden & neu laden“
  (`ER.MarkReport`, `WeintCodex.AttachReload`) nur mit Companion
  (`ER.HasCompanion`); Companion sendet an `POST /companion/bug-report`.

## [1.0.5.27] – 2026-11-08

- `K.ClassicRace`: Volk über den Namen (Forever nennt z. B. 95 statt 1),
  sonst Fraktion (`QH.RaceOK`). Questhilfe zeigte deshalb keine „!“;
  Lehrer las volksgebundene Zauber falsch.

## [1.0.5.26] – 2026-11-08

- Diagnose der Questhilfe unter `/wcui questhilfe` (und `questkarte`);
  `/wcui quests` war schon die Questliste.

## [1.0.5.25] – 2026-11-08

- Questhilfe: Angebote des Spiels (`C_QuestLine.GetAvailableQuestLines`) als
  „!“ auf der Weltkarte, ergänzend zum Bestand, nie doppelt (`QH.GameOffers`).
- `/wcui questhilfe`: Diagnose je Karte (`QH.Diagnose`).

## [1.0.5.24] – 2026-11-08

- Questhilfe: `import_questdb.py` liest Lagen auch als CBOR-Liste (Gebiet 1 =
  Dun Morogh); `data/questdb.lua` neu erzeugt – Dun Morogh 115 statt 5 Quests.

## [1.0.5.23] – 2026-11-08

- Taschen: `bgAlpha`, `slotAlpha`, `showBorder`, `showShadow`, `showTitle`
  (`BG.ApplyLook`).

## [1.0.5.22] – 2026-11-08

- Ruhe und Kampf: `presenceCombatOnly`, `fade_pet`, `fade_micro`, je Leiste
  `fade_bar_<Name>` („all“ = folgt `fade_bars`, `P.BarFade`); Leisten einzeln
  als Elemente `bar_<Name>`.

## [1.0.5.21] – 2026-11-08

- Sicherung der Einstellungen in `WeintCodex_Backup` (SavedVariablesPerCharacter,
  zweite Datei): beim Abmelden ohne grosse Sammlungen geschrieben, beim Laden
  zurueckgeholt, wenn der Hauptstand fehlt (`saveProbe` nil) – nur ergaenzt.
  Anlass: kaputte `WeintCodex.lua` („unexpected symbol“), alle Einstellungen weg.

## [1.0.5.20] – 2026-11-08

- Lehrer: Abschnitt „Vorstufe fehlt“ nennt je Zauber die fehlende Vorstufe
  (`TR.NeedText`, `missingReq` aus `TR.Categorize`) – Griff der Natur Rang 2
  braucht auch Wucherwurzeln Rang 2, sah aber nach falschem Rang aus.

## [1.0.5.19] – 2026-11-08

- Auktionspreise teilen: `AS.Short` trennt an Bindestrich oder Leerzeichen –
  Absender kamen als „Name Realm“, `IsMe` erkannte die Bitte („W“) nie.
- Vollscan: zu früh geschlossen = „abgebrochen“ mit Hinweis, nicht „keine
  Preise erhalten“.

## [1.0.5.18] – 2026-11-07

- Erinnerungen: Seite „Essen“ (`foodWhere`, `foodResting`, `foodOnTarget`,
  `foodPreferXp`); `R.FoodAllowed` statt der allgemeinen Sperren (ruhige
  Orte, Wo, erst mit Gegner, Erinnerungen aus); `/wcui essen` nennt sie.
- Fenstermodus: `K.Windowed` (gxWindow/gxMaximize) – Versatz 0, keine
  Breitbild-Meldung.

## [1.0.5.17] – 2026-11-07

- Gruppe: statt aller fremden Buffs nur fehlende Gruppenbuffs der eigenen
  Klasse (`GX.CLASS_GROUP_BUFFS`, `GX.MyBuffs`), nur gelernte, über Nummer
  oder Namen; tot/offline/außer Sicht/unlesbar = kein Symbol.

## [1.0.5.16] – 2026-11-07

- Gruppe: `isFromPlayerOrPlayerPet` heißt „von irgendeinem Spieler“ – nur
  `sourceUnit` = Spieler gilt als eigener Buff; Zielbalken 72×14 rechts
  daneben mit Name und Prozent (`UnitHealthPercent`).
- Fehlerfänger (`ER.Ours`): Zeilen des eigenen Fehlerwegs zählen nicht –
  vorher galt jeder Lua-Fehler des Spiels als WeintCodex-Fehler.

## [1.0.5.15] – 2026-11-07

- Gruppe: `GX.UnitOf` (unit, displayedUnit, Attribut „unit“), je Rahmen in
  `pcall`, Bericht mit Rahmenzahl und letztem Fehler.
- `GG.Inspect`: geschützte Teile nicht anfassen („forbidden object“).

## [1.0.5.14] – 2026-11-07

- Gruppe: `GX.BuffAt` liest über `C_UnitAuras`, sonst `UnitBuff`/`UnitAura`,
  ohne Vergleiche mit geheimen Werten; unlesbar = zeigen.
- Gruppe: `groupTargetBar` – Leben des Ziels rechts neben dem Rahmen.
- `/wcui gruppe`: Lesweg und gelesen/gezeigt je Einheit.

## [1.0.5.13] – 2026-11-07

- Neu: `ui/groupextra.lua` – Ziel der Mitspieler (`groupTargets`), Buffs
  anderer Spieler (`groupOtherBuffs`, außerhalb des Kampfes gelesen) für die
  Rahmen des Spiels und die eigenen Kacheln.
- Gruppenrahmen: Rollensymbol/Bereitschaftscheck unter „Erweitert“.
- Fenstermodus: `K.RefitAll` nach `DISPLAY_SIZE_CHANGED`/`UI_SCALE_CHANGED`;
  Hauptfenster `SetClampedToScreen`.

## [1.0.5.12] – 2026-11-07

- Neu: `ui/cursor.lua` (Komfortseite „Maus & Pfeil“): Ring/Schein am
  Mauszeiger, Zeigergröße über `cursorSizePreferred`, eigener Spielerpfeil
  auf der Minikarte (`GetPlayerFacing`, ohne Richtung kein eigener Pfeil);
  `media/ui/ring.tga` aus `.github/scripts/make_ring.py`.
- Einheitenrahmen: `player_hideInGroup` über Sichtbarkeits-Treiber
  `[group] hide; show`; „Symbol für Kampf und Ruhe“ unter „Erweitert“.

## [1.0.5.11] – 2026-11-07

- Tooltip: `AP.FRESH_DAYS` (3) – nur frische Preise als „ab“, ältere und nicht
  mehr angebotene gedämpft als „zuletzt“; alter Preis der eigenen Seite weicht
  einem frischeren neutralen.
- Gilde (`ui/auctionshare.lua`): Live-Preise „P“ aus eigener Suche/Kauf
  (`AS.LIVE_GAP`), empfangene Scans bis `AS.RELAY_MAX_AGE` weiterreichen
  (`AS.OfferInfo`), Frage auch für das neutrale Auktionshaus.

## [1.0.5.10] – 2026-11-07

- Infozeile: eigene Deckkraft des Hintergrunds (`chat.infoBgAlpha`, `CH.PaintInfoBg`).
- Taschenleiste: Größe (`actionbars.bagsScale`); Schalter WeintCodex-Stil der
  Taschenleiste unter „Erweitert“.

## [1.0.5.9] – 2026-11-07

- Stufenfarbe nach klassischer EP-Regel (`K.GrayLevel`, `K.DifficultyColor`)
  statt `GetCreatureDifficultyColor`: Namensplaketten, Einheitenrahmen,
  Questhilfe. Farben in `GameColors.diff*`.

## [1.0.5.8] – 2026-11-07

- Infozeile: über der Minikarte rechtsbündig (`CH.FlowInfo`).

## [1.0.5.7] – 2026-11-07

- Taschen: kein `CloseAllBags()` mehr beim Schließen per Kreuz/Esc; das
  Fenster folgt der Absicht aus den Haken (umschalten/öffnen/schließen).
  Ursache von „Verboten: UNKNOWN()“ beim Verkaufen (Händler/Bank/Post beim
  Öffnen tainted).
- Chat-Infozeile: kein `ToggleAllBags()` mehr.
- Händlerfenster groß ziehen: wirklich ab Werk aus (`vendorGrow2`), nicht
  mehr im Willkommens-Assistenten.
- Messenger: Teilen-Fenster nur verbergen statt `Cancel()`.
- `load_test.lua`: direkte Aufrufe von Taschenfunktionen des Spiels schlagen fehl.

## [1.0.5.6] – 2026-11-07

- Infozeile: Ampelfarben je Wert (`CH.Tone`), Platz „Über der Minikarte“
  (`infoPlace = "minimapTop"`).
- Chat: `FCF_SetChatWindowFontSize` übernimmt die Größe in `chat.fontSize`
  (`CH.TakeFontSize`); vorher setzte `ApplyAll` sie bei neuen Fenstern zurück.

## [1.0.5.5] – 2026-11-07

- Neu: `data/help.lua` (Hilfetext je Seite des Codex-Fensters und der
  Einstellungen, Schlagwörter) und `ui/help.lua` („?“ im Codex-Fenster und
  im Einstellungsfenster, Fenster mit Suche, `/wc hilfe`, `/wcui hilfe`).
- Suche der Einstellungen: jedes Wort einzeln, Reihenfolge egal, Schlagwörter
  (`O.MatchWords`), Schlagwörter der Seite im Suchtext.
- Tour, letzter Schritt: Hinweis auf „?“ und `/wc hilfe`.
- Questgegenstand verkauft: Name des Questziels muss ganz passen
  (`QS.ObjectiveName`), „Geiferzahnschnauze“ ≠ „Große Geiferzahnschnauze“.

## [1.0.5.4] – 2026-11-07

- Taschen: keine Haken mehr an `Show`/`Hide` der Taschenrahmen des Spiels,
  stattdessen an den globalen Taschenfunktionen, Zustand einen Augenblick
  später gelesen (Taint von `MerchantFrame.selectedTab`/
  `BankFrame.currentBankPage` beim Öffnen, „Verboten: UNKNOWN()“ bei
  `UseContainerItem`).

## [1.0.5.3] – 2026-11-07

- Neu: `ui/questsell.lua` – nach einem Verkauf (Rückkaufliste,
  `MERCHANT_UPDATE`) Warnung, wenn eine Quest im Log den Gegenstand braucht
  (Questbestand Feld „Gegenstand“, sonst Questziele des Spiels), mit
  „Zurückkaufen“ (`BuybackItem`). Vorher anhalten ginge nur über den Klick
  des Spiels (Taint).

## [1.0.5.2] – 2026-11-07

Datenstand vom 07.11.2026.

- Quests: QuestieDB 1.0.11 (Sperrliste von Questie wie bisher), 166 Quests
  geändert, 3 NPCs/Objekte neu.
- Dungeon-Journal: Naowh Forever 1.2.11 (Build 1.60.1.70790) – geteilte
  Muster/Pläne an Bossen, Eingänge Drowned City und Shaper's Terrace;
  Abgleich mit Dungeon Journal 1.7.0 – sechs Quests der Drowned City, Boss
  Gill, Old Fire-Eye (95140) in drei Dungeons, 78307 und 78699.
- Berufe: SkillUp 1.0.23 (Schwellen Build 70790); 118 Rezepte, die der
  Bestand nicht kannte (`P.SU_RAW`), nur mit Herkunft laut Naowh Forever
  Professions 1.2.11.
- Unverändert: AtlasLoot (Beute), Shortest Path (Wegnetz, Reisen). Boss-
  Nummern bewusst nicht neu erzeugt (vier Zuordnungen wären verloren).

## [1.0.5.1] – 2026-11-06

- Freundliche Plaketten in Instanzen: `ShowClassColorInFriendlyNameplate`
  über `PF.SetCVar` (Besitzer „nameplates“), wenn Klassenfarbe gewählt;
  auf Forever ungemessen.

## [1.0.5.0] – 2026-11-06

- Neu: Taschen nach Kategorien zeigen Spezialtaschen (Taschenart ≠ 0,
  `BG.SpecialBag`) als eigenen Block mit „frei / Plätze“.

## [1.0.4.9] – 2026-11-06

- Behoben: „Gut erholt“ (Erholung, Erfahrung, Laufzeit) galt als satt;
  Erholungs-Buffs (`R.REST_WORDS`) zählen nicht mehr.

## [1.0.4.8] – 2026-11-06

- Behoben: Buff-Essen-Erinnerung blieb bei einem lang laufenden
  Erfahrungsbuff aus; „satt durch Erfahrung“ nur bei Buffs bis
  `R.FOOD_MAX_DURATION` (2 h, geschätzt). `/wcui essen` nennt den Buff.

## [1.0.4.7] – 2026-11-06

- Behoben: Buff-Essen-Erinnerung blieb aus, wenn ein dauerhafter Buff im
  Tooltip „Erfahrung“ nennt; Erfahrung zählt nur bei Buffs mit Laufzeit
  (`R.FedReason`). `/wcui essen` nennt Grund und Schalter.

## [1.0.4.6] – 2026-11-06

- Freundliche Plaketten in Instanzen (gesperrt für Addons, die des
  Spiels): `nameplateShowOnlyNames` über `PF.SetCVar` (Besitzer
  „nameplates“), wenn „nur Name“ gewählt ist; auf Forever ungemessen.
- Würfe in der Gruppe: frei ziehbar (`K.DragToMove`), X zum Schließen.

## [1.0.4.5] – 2026-11-06

- Behoben: Würfe in der Gruppe – die Texte des Clients beginnen mit
  `|HlootHistory:%d|h`; die Nummer verschob alle Rollen.
- Behoben: Gruppenmitglieder bekamen in Instanzen die Gegner-Plakette
  (als Geist `UnitIsFriend` unbekannt); Gruppe immer freundlich, sonst
  `UnitReaction`.

## [1.0.4.4] – 2026-11-06

- Behoben: Quest- und Farmleiste bei großer Karte übereinander am
  Bildrand; jetzt in der Karte untereinander (`QH.LayoutBars`), die
  Gebietszeile rückt darüber (`ZI.Place`).
- Behoben: Questpfeil nahm den Wegpunkt des Spiels auch im Kampf ab →
  „Blockiert: SetPassThroughButtons“ je Questnadel; jetzt nach dem Kampf.

## [1.0.4.3] – 2026-11-06

- Behoben: Knopf „Kopieren“ lag bei vielen Reitern über dem letzten;
  jetzt im Fenster oben rechts, sichtbar nur mit der Maus über dem Chat.

## [1.0.4.2] – 2026-11-06

- Neu: Klickzauber-Aktion „Makro“ (`b.macro`, Name des Spielmakros):
  am Rahmen `type`=`macro` + `macro`, auf Tasten Knopf mit `macro`
  statt `macrotext`; Tafel liest `GetMacroInfo` (`CC.Macros`).

## [1.0.4.1] – 2026-11-06

- Neu: Schalter `buffsOnTarget` – Buffs und Buff-Essen nur mit
  angreifbarem Ziel (`R.HostileTarget`), ab Werk aus.
- Neu: beim Angeln keine Erinnerungen (`FI.Busy`, bis 20 s nach dem Wurf).
- Abschnitt „Symbole“ der Anzeige-Seite unter „Erweitert“ (höchstens
  15 sichtbare Einstellungen).

## [1.0.4.0] – 2026-11-06

- Neu: Makro-Helfer, Art „In Haltung wechseln, Zauber, zurück“ – Haltung
  je Zeile (`[nostance:N]` davor, `[stance:N]` zurück), `#showtooltip` mit
  dem Zauber.

## [1.0.3.9] – 2026-11-06

- Neu: Erinnerung „N Talentpunkte zu vergeben“ (`R.TalentHit`, Schalter
  `talentPoints`, ab Werk an; `UnitCharacterPoints`/`GetUnspentTalentPoints`,
  auf Forever ungemessen).

## [1.0.3.8] – 2026-11-06

- Taint-Bericht der Taschen auch bei „Verboten: PurchaseBankTab()“
  (Ursache dort weiter unbekannt).

## [1.0.3.7] – 2026-11-06

- Behoben: Koordinaten-Feld der Infozeile öffnete die Weltkarte auch im
  Kampf (`ToggleWorldMap` aus Addon-Code → „Blockiert:
  SetPassThroughButtons“ je Kartennadel).
- Taint-Bericht der Taschen auch bei „Verboten: UNKNOWN()“, wenn der
  Stapel `UseContainerItem` nennt.

## [1.0.3.6] – 2026-11-06

- Behoben: Dungeon-Questfilter merkte kontoweit (`ui.questWatch`); ein
  anderer Charakter „stellte“ fremde Quests wieder her. Jetzt je Charakter
  (`ui.questWatchChars`), altes Gemerktes verworfen, einmalige Reparatur
  ohne verfolgte Quest.
- Neu: `/wcui questliste` – Bericht zur Zielverfolgung des Spiels.

## [1.0.3.5] – 2026-11-06

- Neu: Namen gelernter Rezepte aus dem Client (`professions[Charakter].names`,
  beim Scan, beim Lernen und zehn Sekunden nach dem Einloggen nachgetragen) –
  die Companion (ab 1.0.3) meldet sie statt der englischen an den Bot.

## [1.0.3.4] – 2026-11-06

- Behoben: Angeln mit einer Taste warf beim Anbiss neu aus – die Taste
  wechselte erst auf `INTERACTTARGET`, wenn der Schwimmer als weiches
  Ziel gemeldet war. Jetzt während des ganzen Wurfs; ein Kanal direkt
  nach dem eigenen Wurf zählt auch ohne bekannte Zauber-ID.

## [1.0.3.3] – 2026-11-06

- Neu: flache Chatreiter leuchten bei neuen Nachrichten (Haken an
  `FCF_StartAlertFlash`/`FCF_StopAlertFlash`, eigene pulsierende Fläche);
  das Leuchten des Spiels war auf den flachen Reitern kaum zu sehen.

## [1.0.3.2] – 2026-11-05

- Behoben: Plaketten der Oberfläche hielten als Geist jeden Gegner für
  freundlich (`UnitCanAttack` = nein) und blieben so bis zum Neuaufbau.
  Jetzt `NP.IsFriendly` (`UnitIsFriend`, tot nur das) und `NP.Reattach` bei
  `PLAYER_DEAD`/`PLAYER_ALIVE`/`PLAYER_UNGHOST`.

## [1.0.3.1] – 2026-11-05

- Gespräche im Codex-Stil: Gesprächsoptionen zeigen das Symbol des Spiels
  (`C_GossipInfo.GetOptions().icon`) statt „›“; ohne Symbol bleibt der Pfeil.

## [1.0.3.0] – 2026-11-05

- Gestaltungsmodus: Rechtsklick/Doppelklick auf den Platzhalter einer
  Leiste des Spiels (`gbar_*`) öffnet die Seite „Leisten“ mit dieser Leiste
  als `editBar` (`E.BarTarget`); Chat und Minikarte ihre eigene Seite.

## [1.0.2.9] – 2026-11-05

- Spielmenü: „WeintCodex UI“ zwischen „Addons“ und „Bearbeitungsmodus“ –
  die Knöpfe darunter rücken nach jedem Anordnen per Anker eine Knopfhöhe
  tiefer; weiterhin nichts im Knopf-Vorrat des Menüs.

## [1.0.2.8] – 2026-11-05

- Spielmenü: „WeintCodex UI“ wieder im Menüfenster – eigener Knopf in der
  Vorlage der Menüknöpfe unter „Zurück zum Spiel“, das Fenster wächst um
  eine Knopfhöhe. Weiter nicht im Knopf-Vorrat des Menüs (Taint im
  Bearbeitungsmodus, 1.0.2.2).

## [1.0.2.7] – 2026-11-05

- Klickzauber: „Ziel wählen“ mit Zusatztaste über ein Makro
  (`/target [@mouseover,exists]`); „Menü“ mit Zusatztaste öffnet WeintCodex
  nach dem Klick selbst (`CC.OpenUnitMenu`, gesperrte Einträge darin nur
  ohne Zusatztaste). Neu: „Überall wirken (ohne Rahmen)“ für Tasten, Mausrad
  und Maustasten 3–12 (`/cast Zauber`, Vorrang-Belegung).
- Aktionsleisten: auf der Seite „Leisten“ ist die gewählte Leiste markiert
  (`AB.MarkBar`, Rahmen in der Akzentfarbe, nur solange die Seite offen ist).

## [1.0.2.6] – 2026-11-05

- Behoben: Rechtsklick → Flüstern öffnete den Messenger beim falschen
  Gespräch (Gespräche nur aus dem Verlauf galten als unsichtbar, das
  Fenster sprang aufs erste sichtbare und blieb im Verlauf). Jetzt gilt das
  angeflüsterte Gespräch als laufend, der Verlauf wird verlassen.

## [1.0.2.5] – 2026-11-05

- Klickzauber: `clickHelpfulOnly` ab Werk aus – die Tafel zeigt alle aktiven
  Zauber; auf Mausrad und Tastatur-Tasten (wirken auf jede Einheit unter der
  Maus) immer alle.

## [1.0.2.4] – 2026-11-05

- Behoben: Der Strich unter dem aktiven Chat-Reiter folgte dem zuletzt
  per Rechtsklick geöffneten Menü (`FCF_GetCurrentChatFrame`) statt dem
  gewählten Fenster, und der Linksklick zeichnete nicht neu. Jetzt
  `FCFDock_GetSelectedWindow` und ein Haken am Reiter selbst.

## [1.0.2.3] – 2026-11-05

- Erinnerungen: Buff-Essen wird auch erkannt, wenn der Tooltip den Buff
  nicht nennt (Essen mit Wirkdauer in Minuten, `R.EAT_TIP_WORDS`); „gut
  genährt“/„genährt“ zählen als satt. Reines Heilessen bleibt außen vor.

## [1.0.2.2] – 2026-11-05

- Behoben: Lua-Fehler „secret number value, while execution tainted by
  WeintCodex“ (CompactUnitFrame) beim Öffnen des Bearbeitungsmodus. Der
  Eintrag „WeintCodex UI“ kam über `GameMenuFrame:AddButton` aus einem
  Haken auf `InitButtons` in den Knopf-Vorrat des Menüs. Jetzt ein eigener
  Knopf unter dem Menü.

## [1.0.2.1] – 2026-11-05

- Behoben: Lua-Fehler `GetAutoCompletePresenceID` beim Senden. Der
  Messenger öffnete für Battle.net-Gespräche aus dem Verlauf (nach dem
  Neuladen ohne Ziel) eine Flüsterzeile ohne Empfänger. Jetzt keine Zeile,
  ein Hinweis im Chat.

## [1.0.2.0] – 2026-11-05

- Messung: `/wcui taschen` und der Taint-Wächter prüfen auch `BankPanel`
  (`selectedTabID`, `bankType`). Anlass: Fehlerbericht „Verboten:
  PurchaseBankTab()“ beim Öffnen der Bank – Ursache offen.

## [1.0.1.9] – 2026-11-05

- Behoben: „Verboten: CopyToClipboard()“ beim Klick auf den Wegpunkt der
  Weltkarte. Der Questpfeil setzte den Wegpunkt des Spiels auch bei offener
  Karte – die Wegpunkt-Marke entstand dabei im Aufruf von WeintCodex. Jetzt
  erst nach dem Schließen der Karte.

## [1.0.1.8] – 2026-11-05

- Behoben: `CompanionAtLeast` verglich mit Schwellen der alten Zählung
  (1.7, 2.0.1). Die Forever-Companion zählt seit dem Start ab 1.0.0 – sie
  galt als zu alt, `character` und `character_sheet` gingen nie raus. Ohne
  verfolgte Charaktere meldete die Companion auch keine Berufe an den Bot.
  Fassungen unter 5 gelten jetzt als 5.5.

## [1.0.1.7] – 2026-11-05

- Behoben: `PRO.Skills` hielt eine Antwort von `GetProfessions` ohne einen
  einzigen Beruf für gültig und fragte die Fertigkeitsliste
  (`GetSkillLineInfo`) nie – gespeichert wurde „keine Berufe“, Companion und
  Discord zeigten keine. Jetzt fragt sie, sobald nichts erkannt ist; dazu
  englische Berufsnamen („First Aid“).

## [1.0.1.6] – 2026-11-05

- Behoben: Die Fertigkeit je Beruf (für Companion und Discord) konnte beim
  Einloggen durch eine leere Antwort des Clients überschrieben werden. Leer
  überschreibt nie einen gemerkten Stand; 10 s nach dem Einloggen wird noch
  einmal gelesen.

## [1.0.1.5] – 2026-11-05

- Behoben: Im Gestaltungsmodus fehlten die Platzhalter für Aktionsleiste
  6–8 (`MultiBar5–7`, `ExtraBar1–3` fehlten in `ui/layout.lua`). Dazu
  bekommt eine eingeschaltete, noch nicht gezeigte Leiste einen Platzhalter
  in der Größe von zwölf Knöpfen.

## [1.0.1.4] – 2026-11-05

- Klickzauber-Seite: Hinweis, dass Links (Ziel) und Rechts (Menü) auf allen
  Rahmen fest vom Spiel kommen und nur ohne Zusatztaste gehen; der alte,
  falsche Satz zu Zusatztasten im Hinweis unten ist ersetzt.

## [1.0.1.3] – 2026-11-05

- Geändert: „Ziel wählen“ bei den Klickzaubern nur noch ohne Zusatztaste
  (gemessen: Alt+Links auf „Ziel des Ziels“ wechselt das Ziel nicht). Alte
  Belegungen tragen den Hinweis „wirkt nicht“. Zauber mit Zusatztaste
  bleiben.

## [1.0.1.2] – 2026-11-05

- Geändert: „Menü“ bei den Klickzaubern nur noch ohne Zusatztaste. Gemessen
  mit `/wcui klick`: Alt/Strg+Rechts kommt als `togglemenu` an, der Client
  öffnet das Menü aber nur ohne Zusatztaste. Alte Belegungen tragen den
  Hinweis „wirkt nicht“.

## [1.0.1.1] – 2026-11-05

- Neu: `/wcui klick` – Messung für Klickzauber: Belegung des Rahmens unter
  der Maus, Selbstzauber-Taste, „Aktion beim Drücken“, die letzten Klicks auf
  belegte Rahmen samt aufgelöstem Typ (`SecureButton_GetModifiedAttribute`).
  Für den Bericht „Alt+Links/Rechts wirken nicht“.

## [1.0.1.0] – 2026-11-05

- Behoben: Ohne eigene Einheitenrahmen bekamen die Rahmen des Spiels
  (`PlayerFrame`, `TargetFrame`, `FocusFrame`, `PetFrame`, Ziel des Ziels)
  keine Klickbelegung – Alt+Links (Ziel) und Alt+Rechts (Menü) wirkten dort
  nicht. Schalter „Auch Einheitenrahmen“.

## [1.0.0.9] – 2026-11-05

- Behoben: Die Entfluchen-Felder wirkten nur mit Linksklick, und mit
  „Aktion beim Drücken“ gar nicht. Jetzt jede Maustaste (`type`/`spell`)
  und `useOnKeyDown = false`; ebenso an den Gruppen- und Einheitenrahmen
  der Oberfläche (Klickzauber).

## [1.0.0.8] – 2026-11-05

- Behoben: Nach dem Tod waren Namensplaketten weg. „Danke“ mit unsichtbaren
  freundlichen Plaketten hielt jede nicht angreifbare Einheit für freundlich
  – als Geist also jeden Gegner. Jetzt zählt `UnitIsFriend`; tot wird nichts
  unsichtbar, beim Tod und bei der Wiederbelebung kommt alles zurück.
- Behoben: Questhilfe zeigte in Ironforge Dutzende Quests der Stufe 60
  (Kriegsanstrengung von Ahn'Qiraj, „ab Stufe 1“). Gesperrt wie bei Questie
  ab Werk, dazu Invasionen; nie mehr als 10 Stufen über dem Charakter.

## [1.0.0.7] – 2026-11-05

- Neu: Unter Profile „Neues Profil frisch“ (eigenes Profil mit den
  Grundeinstellungen, Leisten 2–5 beim nächsten Einloggen an – auch über
  Stufe 5) und „Profil-Frage zeigen“ (die Frage vom ersten Einloggen).

## [1.0.0.6] – 2026-11-05

- Behoben: Seit 1.0.0.2 standen die beim ersten Einloggen eingeschalteten
  Leisten 2–5 bis zum nächsten Laden falsch (erst der Bearbeitungsmodus
  ordnete sie). Jetzt fragt WeintCodex danach einmal nach dem Neuladen
  (gesicherter Knopf, Enter).

## [1.0.0.5] – 2026-11-05

- Behoben: Mit der Oberfläche zeigte die Hauptleiste die Trennstriche des
  Spiels (Client 1.60.1, `…Frame-Divider-ThreeSlice`) – bei leeren Plätzen
  standen sie allein. Sie werden jetzt ausgeblendet (nur Deckkraft).

## [1.0.0.4] – 2026-11-05

- Behoben: In 1.0.0.3 waren zwei Felder der Questdatenbank vertauscht
  (Höchststufe und „Zauber nötig“) – Quests mit Wegweiser-Quests fehlten zu
  Unrecht, die Höchststufe wirkte nicht. Dazu prüft die Questhilfe jetzt
  wie Questie: Elternquest im Log, Wegweiser-Quests, „erst ab“/„nur bis“
  einer anderen Quest; Ruf-Obergrenze, Berufsrang und Spezialisierung
  gelten als nicht annehmbar.

## [1.0.0.3] – 2026-11-05

- Behoben: Die Questhilfe zeigte auf Welt- und Minikarte viele Quests, die
  man nicht annehmen kann. Der Bestand übernimmt jetzt die Sperrliste von
  Questie für Forever (außer Quests der Feste) und prüft je Quest Beruf,
  Höchststufe, Ruf/Zauber und eine schon erledigte Folgequest.

## [1.0.0.2] – 2026-11-05

- Behoben: Bei neuen Charakteren meldete das Spiel „Vom Spiel blockiert“
  (`SetPointBase`/`ClearAllPointsBase` der unteren Aktionsleisten). Das
  Einschalten der Leisten beim ersten Einloggen ruft
  `MultiActionBar_Update` nicht mehr aus Addon-Code auf.

## [1.0.0.1] – 2026-11-04

Fassung zum Start von Forever.

- Datenbestände aus den aktualisierten Quellen neu erzeugt: Quests,
  Questgeber und Objekte, Dungeondaten (Quests, Eingänge, Seltene,
  Bücher), Wegnetz und Reisestrecken, Beute, Boss-Nummern.

## [1.10.30.0] – 2026-11-04

### Neu
- Makro-Helfer für komplexe Makros (`ui/macros.lua`): neue Arten „Ohne Taste, Umschalt, Strg, Alt – je ein Zauber“ (`mods`), „Erst A, wenn möglich – sonst B (C, D)“ (`fallback`, mehrere `/cast`-Zeilen), „Unter einer Bedingung A, sonst B“ (`switch`: verstohlen, Kampf, Gegner/Verbündeter, Reittier, Gruppe, Begleiter); vier Zauberfelder; Abfolge mit eigenen Sekunden, auch mit neuem Ziel (`reset=8/target`); „Wann“ auch verstohlen/nicht verstohlen; Extras mit Zusatztaste: Aura abbrechen (`/cancelaura [mod:…]`, der Rest dann `[nomod]`) und Gegenstand benutzen (`/use [mod:…]`); `/startattack` folgt Verstohlenheit und Abbruchtaste. Vorschau wächst mit dem Text. „Speichern“, „Laufenden Zauber abbrechen“ und „Klick füllt“ unter Erweitert (15 sichtbare Einstellungen).

## [1.10.29.0] – 2026-11-04

### Geändert
- Ab Werk an (Wunsch des Besitzers): Messenger (`msgOn`), Gespräche im Codex-Stil (`dlgOn`), Questhilfe (`qhOn`, auch graue `qhLow`), Angeln mit einer Taste (`fishKeyOn`, wirkt erst mit gewählter Taste), Paladin-Segen (`blessOn`), PvP-Feindmeldung (`pvpAlert`), Händlerfenster groß ziehen (`vendorGrow`), Warnungen im Bosskampf (`bossWarnings`), seltene Gegner in Instanzen (`rareInstances`), Grünes beim Ausmisten (`triageGreens`), Bestand anderer Realms und Fraktion (`invAllRealms`, `invOtherFaction`). Aus bleiben Bildrate/Latenz, Löschbestätigung und Seelensplitter begrenzen (löscht) – ein Hexenmeister bekommt einmal je Charakter einen Hinweis im Chat (`SS.Hint`), im Assistenten ist es `optional`.
- Willkommens-Assistent: neuer Schritt „Quests, Klasse, PvP, Angeln“ (Questhilfe, Angeln, Segen nur Paladin, Seelensplitter nur Hexenmeister, Feind in der Nähe), Händlerfenster unter Handel; Messenger und Gespräche jetzt in „Empfohlen“; „Filmsequenzen überspringen“ nur noch auf ausdrückliche Wahl (`optional`), ab Werk aus. Sechs neue Bilder (`shots.html`, `make_welcome.py`).

## [1.10.28.0] – 2026-11-04

### Neu
- Neuer Rang gelernt, alter in der Leiste (`ui/rankcheck.lua`, Komfort → Anzeigen, ab Werk an): Rang aus dem Untertext des Clients gegen den höchsten Rang desselben Namens; Fenster mit „Ersetzen“ (`PickupSpell`/`PlaceAction`, nur außerhalb des Kampfes), „Verstanden – so lassen“ (je Charakter `SavedData.rankKeep`) und „Später“ (bis zum nächsten gelernten Zauber). Unbekannter Rang = still.

- Auktionspreise ab Werk an (`ahPrices = true`). Alle Teilen-Schalter waren schon ab Werk an und gelten, sobald die Funktion an ist: Auktionspreise (`ahShareGuild`, `ahListenFG`), Sammel-Atlas (`gatherShare`), Abfahrtszeiten (`shareTimes`), Flugspiele (`flightGamesShare`), Berufe (`profShare`), Bosskämpfe (`bossShare`).

### Behoben
- Sammeln: nach Tod und Wiederbeleben schaltete sich der Wechsel der Suche als „ohne Wirkung“ ab. Tod/Wiederbeleben setzen die Zähler zurück, 3 s Pause nach dem Wiederbeleben, 30 s lang kein Abschalten; war er im Tod abgeschaltet, geht er wieder an (`GT.OnLife`).

## [1.10.27.0] – 2026-11-04

### Behoben
- Planer neben dem Berufsfenster kam nach dem Wegklicken (×) nicht wieder: Zurücksetzen jetzt auch über `OnShow`/`OnHide` des Fensters (`PT.HookHost`), der Planer zieht an ein später entstehendes `ProfessionsFrame` um, und „Skill-Weg“ steht dort, wo der Planer stand.

## [1.10.26.0] – 2026-11-03

### Neu
- Bild für Mana Wraith (City of Dalaran), eigenes Artwork des Besitzers (`media/dungeons/city_of_dalaran/mana_wraith.blp`, Ausschnitt in `make_artwork.py`).

## [1.10.25.0] – 2026-11-03

### Neu
- Entfluchen: eigener Bannzauber aus dem Zauberbuch mit gewählter Art (`dispelOwnSpell`/`dispelOwnType`) – für Zauber, die die Classic-Liste nicht kennt (z. B. Magie). Eigenes Feld; Zusatztaste + Klick nur, solange Links/Rechts frei sind. Die Seite nennt, was die Klasse entfernen kann.

## [1.10.24.0] – 2026-11-03

### Neu
- Entfluchen als eigener Reiter neben den Klickzaubern (`DP.BuildPage`, Rang 12.5).
- Felder zum Anklicken wie Decursive (`DP.ApplyBar`): je Mitglied (Gruppe 5, Schlachtzug 40) ein Feld je Zauber der Klasse, leuchtet in der Farbe der Debuff-Art, die dieser Zauber entfernt; Linksklick wirkt ihn. Geschützte Knöpfe, Zauber nur außerhalb des Kampfes gesetzt, Sichtbarkeit über Statustreiber; verschiebbar (`dispelbar`). Im Kampf grau, wenn der Client die Art nur geheim nennt.
- Warnungen in Rot auf der Seite und einmal im Chat (`DP.Problems`/`DP.Warn`): kein Zauber gelernt, Klasse ohne Bannen, Zusatztaste + Klick schon durch eigenen Klickzauber belegt. Hinweis: auf Namensplaketten gehen keine Klickzauber.

## [1.10.23.0] – 2026-11-03

### Behoben
- Plakettenvorschau: zweiter Balken links (Gegner ohne Ziel) entfernt – lag unter dem Questfortschritt und sah wie ein Fehler aus.

## [1.10.22.0] – 2026-11-03

### Neu
- Vorschau der Namensplaketten zeigt jede Einstellung: Ziel-/Bedrohungsfarbe am Balken, Questfortschritt, Beispiel-Auren (Größe, Anzahl, Ausrichtung, Zeit), links ein Gegner ohne Ziel (Deckkraft, Farbe außerhalb des Kampfes), rechts ein Freund (Farbe, Klassenfarbe, Lebensbalken, Namensgröße) – `NP.PreviewAuras`, `NP.PreviewSides`.

### Behoben
- Bosskämpfe: „script ran too long“ – waren mehr Leisten kurz vor „jetzt“ als Plätze „gleich dran“, riefen sich `Refresh` und `Tick` endlos auf (`BM._inRefresh`, `t._noEmph`).

## [1.10.21.0] – 2026-11-03

### Geändert
- „Danke für Buffs“ wieder ab Werk an (Entscheidung des Besitzers, 1.10.19.0 rückgängig).

### Behoben
- Sterbezeit an der Plakette lag über den Zielmarken rechts: jetzt hinter der Zielmarke, neben der Bedrohung (`p.ttd`-Anker in der Plakettenanordnung).
- Vorschau der Namensplaketten zeigt die Sterbezeit (grün mit „Reichen meine DoTs?“).

## [1.10.20.0] – 2026-11-03

### Behoben
- Schadensanzeige: Kampfdauer läuft im Kampf mit (`DM.FightSecs`: Client, sonst eigene Uhr ab `PLAYER_REGEN_DISABLED` für „Aktuell“) und steht vor dem Namen der Anzeige – hinten wurde sie abgeschnitten.

### Entfernt
- `THIRD_PARTY.md` wieder entfernt (Wunsch des Besitzers).

## [1.10.19.0] – 2026-11-03

### Geändert
- Keine mitlaufende Kampfleiste mehr unter den Bossleisten (`BM.Start("fight")` entfernt); die Kampfdauer steht in der Kopfzeile der Schadensanzeige (`showTime`). `bossFight` steuert nur noch Bestzeit und Meldung im Chat.

- „Danke für Buffs“ ab Werk aus (`thanks = false`): automatisches Flüstern an Fremde wird schnell als Spam gemeldet.
- Willkommens-Assistent, Schritt „Bereit“: ein Satz, dass nur Messwerte still geteilt werden.
- `THIRD_PARTY.md`: Herkunft und Lizenzstand aller übernommenen Daten und Medien, offene Punkte benannt.

### Behoben
- Sterbezeit an der Plakette: „integer overflow“ bei unsinnig großer Restzeit (`TD.Format`, ab 1 h nichts).

## [1.10.18.0] – 2026-11-03

### Neu
- Ablauf wird geteilt (`ui/bossshare.lua`, Art `Q`: `1|Q|dungeon/boss|dauer|teil|teile|id:t,…`, bis 8 Teile à 14 Einträge, geprüft: Boss im Kompendium, Zeiten aufsteigend). Je Absender gespeichert (`bossShared[code]._seq`), genutzt wird der längste, nur wenn kein eigener Ablauf da ist (`BM.SeqOf`).

### Behoben
- Fähigkeiten mit Zauberleiste wurden zusätzlich über Sofort-„Erfolge“ der Aura gezählt (Glubtok: Fäuste doppelt/dreifach, Zähler zu hoch). Nach der ersten Leiste zählt nur noch die Leiste (`rec.cast`). Alte Abläufe (`v` fehlt) gelten nicht mehr (`BM.SEQ_V = 2`).

## [1.10.17.0] – 2026-11-03

### Neu
- Ablauf aus dem längsten eigenen Kampf (`store._seq`, `BM.SeqStart`/`SeqCast`/`SeqPlan`): Leisten und Zeitleiste zeigen die nächsten Einsätze je Fähigkeit mit Zähler („~ Frostfäuste (3)“), auch wenn sich Fähigkeiten abwechseln. Jeder echte Einsatz richtet den Ablauf neu aus, ein ausgelassener wird nach `OVERDUE` übersprungen. Eigene Zeiten (zuerst/Abstand) gehen vor. Der Ablauf wird (noch) nicht geteilt.

## [1.10.16.0] – 2026-11-03

### Behoben
- Gemessene Fähigkeiten mit kurzem Abstand (Glubtok: Frost-/Flammenfäuste) hingen auf „jetzt“ und die Zeitleiste stand still: das Weiterzählen springt jetzt immer auf den nächsten Einsatz in der Zukunft (`TickRow`).
- Was öfter als alle 8 s kommt (`BM.SPAM_GAP`), bekommt keine Vorhersage und keine Zeitleiste mehr – Dauerfeuer ist kein Timer.
- Derselbe Zauber über mehrere Einheiten innerhalb von `LEARN_MIN` wird nur einmal gezählt.

## [1.10.15.0] – 2026-11-03

### Neu
- Pull-Leiste zählt die letzten 5 s laut (`t.count` in `BM.PullBar`, für eigenen Pull, Countdown des Spiels und gehörte Pulls von BigWigs/DBM), außer `bossCount` = off.

## [1.10.14.2] – 2026-11-03

### Geändert
- `media/sounds/count_1..5.ogg` aus der zweiten ElevenLabs-Aufnahme (längere Pausen zwischen den Zahlen); Schnitt in `.github/scripts/make_count_sounds.py`.

## [1.10.14.1] – 2026-11-03

### Geändert
- `media/sounds/count_1..5.ogg` aus der ElevenLabs-Aufnahme des Besitzers (eins bis zehn, die ersten fünf geschnitten) statt espeak-ng; Herkunft und Schnitt in `.github/scripts/make_count_sounds.py`.

## [1.10.14.0] – 2026-11-03

### Neu
- Bosskämpfe: laut von 5 herunterzählen (`BM.Count`, `media/sounds/count_1..5.ogg`). Je Fähigkeit `edit.count` („Wichtig“, in der Tabelle mit „!“), Grundeinstellung `bossCount` = off | important (ab Werk) | all (dann auch die Zeitleiste des Spiels); jede Zahl einmal je Leiste (`t.lastCount`), neu beim Weiterrollen. Stimme vorläufig eigene Sprachausgabe mit espeak-ng (`.github/scripts/make_count_sounds.py`, `speak_espeak.py`); `data_test.lua` prüft die fünf Dateien.

## [1.10.13.0] – 2026-11-03

### Behoben
- „~ Fähigkeit“ und die echte Zauberleiste standen gleichzeitig da: die Vorhersage wartet jetzt auf das Ende der Leiste (`pending`, `BM.FlushPending` in `BM.CastStop`) und rechnet ab Zauberbeginn.
- Eine gemessene Fähigkeit stand nur einmal in Leisten/Zeitleiste und verschwand bei 0 bis zum nächsten Wirken. Jetzt: `t.gap` an der Vorhersage, bei 0 `BM.OVERDUE` (3 s) „jetzt“, danach der nächste Abstand ab dem erwarteten Zeitpunkt; die Zeitleiste zeigt die folgenden Einsätze blasser.

### Neu
- Nach dem Kampf wie bei DBM: Siege/Wipes je Charakter und Boss (`SavedData.bossKills[Name-Realm][Schlüssel] = { k, w }`, `BM.Tally`), „erste Bestzeit“/„neue Bestzeit (vorher …)“, „3. Sieg mit diesem Charakter, 1 Wipe davor“; Kopfzeile je Boss auf der Seite „Bosse“ (`BM.BossSummary`, `_best`). Schlüssel über `BM.FightKey`.
- Je Fähigkeit: Ton vorher (`edit.sound`), Ton beim Wirken (`edit.castSound`), große Warnung beim Wirken (`edit.warn`), eigene Vorwarnzeit (`edit.soon`). Zauber-Nummer je Fähigkeit (`rec.id`) aus `UnitCastingInfo`/`UnitChannelInfo`/`UNIT_SPELLCAST_SUCCEEDED`.
- Alle Messdaten in der Ansicht: eigene (gesehen, Kämpfe, zuerst, Abstand, je Kampf, Leben, Energie, Zauber-Nummer) und die anderer Spieler (Median, Anzahl).
- **Siebte Ausnahme** (auf Wunsch): `ui/bossshare.lua` teilt die eigene Messung still – Kennung `WCBM`, Gilde, Gruppe, versteckter Kanal `WCBossmod` (aus allen Chatfenstern entfernt); `1|S|Dungeon/Boss|Zauber|erst|abstand|n` in Zehntelsekunden, nur Bosse des Kompendiums, nie Einstellungen, nie im Kampf/Bosskampf, 1 Nachricht je 1,2 s. Empfang geprüft (Kompendium, Grenzen, nicht von dir, nur Gilde/Gruppe/Kanal), je Absender gemerkt (`SavedData.bossShared`, bis 20), Median zählt; eigene Einstellung > eigene Messung > Messung anderer. Fähigkeiten, die nur andere sahen, stehen unter dem Namen des eigenen Clients in der Liste (`BS.MergeInto`). Schalter `bossShare` (ab Werk an); `/wcui prüfen` zeigt gesendet/empfangen/verworfen.

## [1.10.12.0] – 2026-11-02

### Neu
- Seite „Bosse“: Suchfeld (`BM.CreateSearch`, `BM.Search`, `BM.Jump`) über Instanz, Bossname im Client und englischen Namen des Kompendiums, bis 8 Treffer schwebend unter dem Feld, Enter nimmt den ersten.
- Zeitstrahl je Fähigkeit mit Auslöser „nach Zeit“ (`BM.CreateTimeline`): Achse 60–600 s (`BM.AxisMax`), Griff „erster Einsatz“ verschiebt alles, Griff „nächster Einsatz“ setzt den Abstand (`BM.DragTo`, Raster 0,5 s, Abstand ≥ 2 s), weitere Einsätze als Striche, gemessene Zeiten blass; Mauszeiger „bewegen“ über den Griffen; je Bild nur während des Ziehens.

## [1.10.11.0] – 2026-11-02

### Geändert
- Seite „Bosse“: vorbelegt mit der aktuellen Instanz (`GetInstanceInfo`, „(hier)“), sonst der zuletzt besuchten; darin der zuletzt gekämpfte Boss (`_last`). Instanzen nach „zuletzt besucht“, Bosse in der Reihenfolge des Kompendiums (`_codex`). Statt der Auswahlliste für Fähigkeiten eine Tabelle (`BM.CreateSpellList`, 8 Zeilen je Seite, blättern statt rollen): Haken = ankündigen (`BM.ToggleSpell`), „Kommt“ (`BM.HowText`), „×“ gesehen; Klick wählt. Darunter nur die Felder des Auslösers (Leben: Schwelle; Zeit: zuerst/alle mit der Messung im Feldnamen). Löschen und Lernen an/aus unter Feineinstellungen.

### Behoben
- Vorschlag „bei voller Energie/Mana“ für Bosse, deren Mana immer voll ist (Schattenjägerin Vosh'gajin, 19× Verhexung bei ≥ 97 %). `BM.Suggest(rec, st)` schlägt Energie nur vor, wenn sie im Kampf auch unter 50 % fiel (`st._pwMin`, tiefster Stand je Kampf aus `BM.BossVitals`). Ältere Messungen ohne diesen Wert bekommen den Vorschlag nicht mehr.

## [1.10.10.0] – 2026-11-02

### Behoben
- Bosskämpfe: Hochlord Omokk (LBRS, MoP Classic) erschien nach dem Kill nicht unter „Bosse“ – kein `ENCOUNTER_START`, keine Bossrahmen, also kein Kampf; und ein Boss wurde nur angelegt, wenn er einen Zauber wirkte.

### Neu
- Abgleich mit dem Dungeonkompendium: `data/boss_npcs.lua` (**erzeugt** von `.github/scripts/make_boss_npcs.py`) ordnet 170 Bossen des Kompendiums NPC-Nummer und deutschen Namen aus `data/loot.lua` zu – über gleiche Beute (Journal ↔ Beute), nie über Namen; mehrdeutige Nummern (Gruppen) bekommt keiner. `BM.CodexBoss`: NPC-Nummer aus dem GUID (sprachunabhängig), sonst deutscher oder englischer Name. Kampfbeginn bei `PLAYER_REGEN_DISABLED` (Ziel, Fokus, Plaketten), `UNIT_THREAT_LIST_UPDATE`, `NAME_PLATE_UNIT_ADDED`, Zielwechsel; Tod über `UNIT_HEALTH` am GUID; Ende beim Verlassen des Kampfes (tot = Sieg, lebt = Wipe, nicht zu sehen = unbekannt).
- Schlüssel `c:<Dungeon>/<Boss>` für Bosse des Kompendiums, gleich ob der Kampf über `ENCOUNTER_START`, Bossrahmen oder den Abgleich begann; der Boss wird schon zum Pull angelegt (`BM.LearnStart` mit `create`). `data_test.lua` prüft, dass jede Nummer auf einen Boss des Kompendiums zeigt und jeder Boss höchstens eine hat.

## [1.10.9.0] – 2026-11-02

### Neu
- Bosskämpfe als eigene Rubrik im Einstellungsfenster (`QoL.THEMES` `komfort_boss`, Ränge 16–16.3; „Kampf & Gruppe“ jetzt bis 16): Reiter Allgemein (`boss`), Leisten (`boss_bars`, das Aussehen auch als Einstellungen, nicht nur im Einrichten-Fenster), Töne (`boss_sounds`), Bosse (`boss_bosses`). Die Seitenleiste ist damit **voll** (654 von 680 px, Entscheidung des Besitzers); `load_test.lua` verlangt keine Luft für einen weiteren Eintrag mehr.
- Seite „Bosse“: Instanz → Boss → Fähigkeit aus `SavedData.bossLearn` (`_inst` aus `GetInstanceInfo`, `_name`, `_pulls`); je Fähigkeit `rec.edit = { mode = timer|hp|power|off, first, gap, hp, sound }` vor der Messung (`BM.Effective`), leer = gemessen, „Auf Messung zurücksetzen“, Boss löschen.
- Messung je Wirken: Leben und Energie des Bosses in % (`BM.BossVitals`, nur offene Werte, sonst nil – nie geraten), je 6 Werte, `maxPull`. Vorschlag `BM.Suggest`: jedes Mal ≥ 95 % Energie → Energie; höchstens einmal je Kampf bei Leben innerhalb 6 % → Leben (Schwelle = höchster Wert); sonst Zeit.
- Schwellen im Kampf (`BM.watch`, `BM.CheckWatches` im 0,1-s-Takt): Leben 5 % vor der Schwelle, Energie ab 90 % (neu scharf unter 50 %) → Leiste „~ Fähigkeit (50 %)“ am Platz „gleich dran“ und Vorwarnton (eigener Ton je Fähigkeit über `BM.Sound(event, force, key)`).
- Sofortzauber über `UNIT_SPELLCAST_SUCCEEDED` (`BM.CastSucceeded`); das Ende einer schon gezählten Zauberleiste zählt nicht doppelt (15-s-Fenster). Höchstens 30 Fähigkeiten je Boss.

## [1.10.8.0] – 2026-11-02

### Neu
- Bosskämpfe: Zeiten aus eigenen Kämpfen (`bossLearn`, ab Werk an; `SavedData.bossLearn[e<Encounter>|n:<Name>][Zauber] = { first, gap, icon, n }`): frühester erster Einsatz nach dem Pull und kürzester Abstand (≥ 2 s), nur Zauber des Bosses (Bossrahmen oder Name des Kampfes), nur offene Namen, höchstens 20 je Boss. Vorhersage als Leiste `nx<Zauber>` „~ Zauber“ (`textMuted`, Vorwarnton wie die Zeitleiste) nach jedem Wirken und zum Pull (`BM.LearnStart`); „Alles vergessen“ (`BM.LearnForget`). Grund: BigWigs/DBM tragen dafür je Boss hinterlegte Zeiten (All Rights Reserved), für Forever gibt es keine.

### Geändert
- Zeitleiste bleibt im Bosskampf sichtbar, mit Hinweis, solange nichts angekündigt ist (vorher nur, solange ein Timer lief).
- Zauber-Leisten heißen wie der Zauber, nicht „Boss: Zauber“ (langer Bossname schnitt den Zauber ab).

### Behoben
- PvP: Heilerkreuz über Kriegshäuptling Rend – `PV.IsHealSpell` nahm jede Beschreibung mit „heil“, auch „verringert die erhaltene Heilung“ (Tödlicher Stoß). Jetzt: nicht hilfreich laut `C_Spell.IsSpellHelpful` → keine Heilung; Sätze mit Verringern/Verhindern (`PV.HEAL_NOT`) zählen nicht; Bosse (`worldboss`, Stufe -1, `boss1`–`5`) nie.

## [1.10.7.0] – 2026-11-02

### Geändert
- Bossleisten: Takt jedes Bild statt alle 0,1 s (das ruckelte) – Werte der Leisten und Zeitleiste je Bild, Zahlen weiter alle 0,1 s (`BM.Tick(doText)`). Eine Leiste behält ihre Zeile, solange sie am selben Anker bleibt (`t._row`, `Assign`), und gleitet an ihren neuen Platz (`BM.Animate`, `BM.SLIDE`); neue blenden ein (`BM.FADE`). Felder der Zeilen mit Unterstrich (Konvention der Attrappe).

### Neu
- Zeitleiste von oben nach unten (`bossTrack`, ab Werk aus; `bossTrackSecs` 15/30/60, `bossTrackH` 160–500), Platz `bosstrack`, bis `BM.TRACK_N` = 12 Symbole auf der Höhe ihrer Restzeit, Markierungen je Sekundenstufe; Kampftimer ohne Dauer nie. Im Einrichten-Fenster und mit eigener Fläche zum Ziehen.

## [1.10.6.0] – 2026-11-02

### Neu
- Bosskämpfe nach dem Verhalten von DBM (eigener Code, DBM ist „All Rights Reserved“): Zeitleiste mit Restzeit als zweitem Wert von `ENCOUNTER_TIMELINE_EVENT_ADDED`, `ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED` (0 läuft, 1 pausiert → Leiste hält, 2/3 → weg; weiter mit `GetEventTimeRemaining`), Nachholen über `HasActiveEvents`/`GetEventList`/`GetEventInfo` bei `ENCOUNTER_START` (`BM.CatchUp`).
- Ohne Zeitleiste (Classic-Clients, alte Dungeons): Zauber von `boss1`–`boss5` als Leisten aus `UnitCastingInfo`/`UnitChannelInfo` (ohne Bossrahmen das Ziel, wenn feindlicher Elitegegner in einer Instanz; Gold = unterbrechbar; verdeckte Zeiten → keine Leiste, gezählt), Schalter `bossCasts`, Ton `bossSndCast`; `RAID_BOSS_EMOTE`/`RAID_BOSS_WHISPER` wie Warnungen; Kampf über `INSTANCE_ENCOUNTER_ENGAGE_UNIT`/Kampfbeginn mit Bossrahmen, Ende beim Verlassen des Kampfes – Sieg nur mit `BOSS_KILL` oder totem Boss, Wipe mit lebendem, sonst „Kampf vorbei“ ohne Bestzeit (unbekannt ≠ Wipe); Bestzeit ohne Encounter-ID unter `n:<Name>`.
- 17 Töne des Spiels über ihre Dateinummer (`fid`): Warntöne 7670697/7670699/7670701, Glocke, PvP-Flagge, zwölf Stimmen – Auswahl wie bei DBM, keine Datei ausgeliefert. `FA.PlayKey` gibt zurück, ob der Client spielt (`willPlay`); `FA.Preview` sagt es bei der Probe, der Alarm selbst bleibt still (`FA.Play`/`FA.PlayProbe`). Die Tondateien von DBM sind nicht übernommen: Stimmen nur mit Erlaubnis für DBM, VPVEM „All Rights Reserved“, Blizzard-Clips mit Erlaubnis für DBM.
- Fünftes Meme `meme_alarm` („Alarm“), 14,00–18,00 s der gelieferten mp3, vom Besitzer festgelegt; `len = 4.0`, in `FA.ORDER` nach `meme_hallo`; nur Tonspur (Titelbild der mp3 nicht übernommen).

## [1.10.4.0] – 2026-11-02

### Neu
- Bosskämpfe: Ton je Anlass (`bossSndPull/Break/Soon/Warn/Kill/Wipe`, Schlüssel aus `FA.SOUNDS` oder `"none"`), Vorwarnung vor einer Fähigkeit der Zeitleiste (`bossSoonSecs` 2/3/5, einmal je Leiste), `bossWhere` wie bei „Raus da!“, `bossChannel` (Master/SFX/Dialog), Probekampf (`BM.Demo`), Knopf zum Gestaltungsmodus. Eine Auswahl spielt den Ton vor. Lange Töne werden nicht überspielt (`BM.busyUntil`).
- Bosskämpfe: Leisten einstellen wie BigWigs/DBM – `BM.Setup` mit Testleisten in Schleife, ziehbaren Flächen über `bossbars`, `bossemph`, `bosswarn` und Fenster `WeintCodexBossSetup` (Breite, Höhe, Schrift, Anzahl, Schrift der Warnung, Richtung, Symbol, Füllen, „gleich dran“, Zurücksetzen); nie im Kampf. Zweiter Anker `bossemph`: Leisten unter `bossEmphSecs` (ab Werk 5 s) größer und rot. Takt auf eigenem Rahmen `BM.clock`.
- `FA.PlayKey(key, channel)` und `FA.Items(withNone)` – eine Stelle zum Spielen und Auflisten der Töne für „Raus da!“ und Bosskämpfe.

### Geändert
- Der Warnton kommt jetzt unabhängig von der großen Anzeige (ab Werk „Kein Ton“ statt vorher Schlachtzugswarnung nur mit Anzeige). Pull-Ende ab Werk wie bisher Bereitschaftscheck; Pause vorbei neu mit „Wecker, kurz“.

## [1.10.3.0] – 2026-11-02

### Neu
- Viertes Meme für „Raus da!“: `meme_hallo` („Hallo, was machen Sachen?“), 17,50–20,80 s der gelieferten mp3, vom Besitzer festgelegt; `len = 3.3`, in `FA.ORDER` nach `meme_rose`. `make_meme_sounds.py` nimmt optional Schlüssel, damit ein neues Meme die vorhandenen nicht neu kodiert.

### Behoben
- `meme_raus`, `meme_fahr`, `meme_rose` blieben im Spiel stumm: die Quell-mp3s trugen ein Titelbild, das ffmpeg als Theora-Videospur mit in die `.ogg` schrieb – eine Ogg mit Videospur spielt `PlaySoundFile` nicht ab. Die Tonspur ist verlustfrei herauskopiert (`-c:a copy`, gleiche Längen), `make_meme_sounds.py` nimmt nur noch `0:a:0`. `data_test.lua` prüft jede mitgelieferte Tondatei auf genau eine Vorbis-Spur ohne Theora.

## [1.10.2.0] – 2026-11-02

### Geändert
- `meme_rose` neu geschnitten: 1,94–7,33 s (5,39 s) statt 0,25–4,10 s, vom Besitzer nach Gehör festgelegt; der erste Schnitt nach dem Spektrogramm lag daneben. `len` angepasst.
- Eigene Töne: `FA.MergeCustom` übernimmt `len` (Zahl > 0 bis 60) aus `WeintCodex_CustomSounds` – die Companion schreibt sie ab 1.4.1 (`../Companion-Forever/docs/custom-sounds-bridge.md`); `FA.Gap()` gilt damit auch für eigene Töne (Companion erlaubt jetzt 6 s).

 – 2026-11-02

### Neu
- „Raus da!“: drei Memes als Töne (`meme_raus` 1,75 s, `meme_fahr` 4,7 s, `meme_rose` 3,85 s; `media/sounds/meme_*.ogg`), Wunsch des Besitzers. Geschnitten mit `.github/scripts/make_meme_sounds.py` nach Lautstärke und Spektrogramm (keine Spracherkennung verfügbar): nur der Spruch, ohne Vor- und Nachlauf; mono Ogg Vorbis, Lautheit -16 LUFS. Fremde Aufnahmen, nicht gerechnet wie die übrigen Alarme.
- `FA.Gap()`: ein Ton mit `len` wird nicht überspielt – der nächste Alarm wartet, bis er zu Ende ist (vorher höchstens ein Ton je Sekunde, ein Meme hätte sich im Feuer gestapelt).

 – 2026-11-02

### Neu
- Bosskämpfe (`ui/bossmod.lua`, Komfortseite „Bosskämpfe“ unter Kampf & Gruppe; Wunsch „sowas wie BigWigs“, Verhalten nach BigWigs v427.8, eigener Code – BigWigs ist „All Rights Reserved“ und bringt für Forever kein Bossmodul mit):
  - `/pull N` über `C_PartyInfo.DoCountdown` (die Gruppe sieht den Countdown des Spiels), `/break N` Minuten lokal; nur wenn die Befehle frei sind, sonst `/wcpull`/`/wcbreak`. Leiste auch bei `START_PLAYER_COUNTDOWN` anderer.
  - Pull und Pause von BigWigs (`BigWigs`, `P^Pull^N`) und DBM (`D5`, `PT`/`BT`) nur gehört, nie gesendet (`bossListen`).
  - Kampftimer `ENCOUNTER_START`/`END`, „besiegt in …“ mit Bestzeit je Boss und Schwierigkeit (`SavedData.bossTimes`), „Wipe nach …“.
  - Leisten aus `ENCOUNTER_TIMELINE_EVENT_ADDED/REMOVED` nur mit offener Dauer (geheim → keine Leiste, gezählt), Warnungen aus `ENCOUNTER_WARNING` groß in der Mitte (ab Werk aus), Ton auf Wunsch.
  - `/wcui prüfen` → „Bosskämpfe“: Kämpfe, Zeitleiste (davon ohne offene Dauer), Warnungen, Countdowns, gehörte Timer. Ob Forever Zeitleiste und Warnungen schickt, ist nicht gemessen.
- Keine Taktiken je Boss: für keinen Kampf in Forever gibt es eine Quelle.

 – 2026-11-01

### Behoben
- `local a, b = f and f()` kappt in Lua auf einen Wert – `b` war immer nil (statische Prüfung mit luacheck):
  - Sammel-Atlas, Kräuter/Erz im Wechsel (`ui/gatheratlas.lua`): `ore` und `SetTracking` kamen nie an, die Wahl meldete immer „nicht gelernt“ und schaltete nichts um.
  - Klasse aus `UnitClass` nie gelesen: „Aggro: Name“ (`ui/nameplates.lua`) und Bedrohungsliste (`ui/damagemeter.lua`) ohne Klassenfarbe, `SavedData.inventory` ohne `class` (`ui/inventory.lua`), Diagnose der Kombopunkte (`ui/unitframes.lua`).
  - Koordinaten beim Ziehen im Gestaltungsmodus (`ui/editmode.lua`); seltene Gegner (`ui/rares.lua`, harmlos, aufgeräumt).
  - Ladetest: neue Prüfung gegen das Muster (nur `and`/`or` auf oberster Ebene, `pcall(…)` ausgenommen).
- `GameColors.hitFlash` stand zweimal in der Tabelle: die rote Fläche der Gruppenknöpfe wurde vom weißen Aufblitzen der Plakette überschrieben. Jetzt `groupHitFlash` (`core/ui.lua`, `ui/groupframes.lua`).

 – 2026-10-30

### Geändert
- Berufe-Planer nach Abgleich mit SkillUp Forever 0.20.3 (nur Daten, GPL-3.0; `.github/scripts/import_skillup.py` → `data/professions_su.lua`, erzeugt):
  - Schwellen aus den Clienttabellen von Build 1.60.1.70707 (`P.SU_THRESH`, 576 Rezepte): Gelb 24, Grau 19, Grün 557 (der Client rundet ab, der alte Bestand auf), „Lernen“ 20 (nur wo es über Gelb lag, z. B. Kochen 1270633 Gelb 20 < Lernen 25). Herkunft bleibt `community`.
  - Ränge je Beruf (`P.RANKS`, `classic`, aus CMaNGOS classic-db): Lehrer, Buch beim Händler (Erste Hilfe/Kochen/Angeln Experte) oder Quest je Seite (Erste Hilfe/Kochen Fachmann), mit Fertigkeit und Stufe. Vorher schickte der Planer immer zum Lehrer. Das Ziel endet am letzten lernbaren Rang, der Weg sagt „hier endet der Weg“.
  - Anzahl je Herstell-Schritt für 90 % Sicherheit (`PT.Covered`, Verteilung der Punkte je Versuch) statt des Erwartungswerts; Einkaufsliste und Kosten folgen. Orange bleibt genau, sonst „bis zu N×“, der Schnitt im Tooltip.
- Nicht übernommen: Rezepte, die nur SkillUp kennt (die vier Lehrer-Heiltränke der Alchemie liegen in Forever in der Ersten Hilfe), Mehrfachpunkte je Herstellen, Lehrergebühren, Unterrezepte.

 – 2026-10-30

### Neu
- Auktionspreise: `store.names[id]` – der Name aus dem Scan (Vollscan: erste Rückgabe von `GetReplicateItemInfo`; Suche: `C_Item.GetItemNameByID`, nur offene Werte), nur für Gegenstände mit Preis, fällt mit dem Preis heraus (`AP.Prune`). Für die Preisverläufe der Companion 1.3.0 (`../Companion-Forever/docs/auction-history-bridge.md`); das Spiel selbst braucht ihn nicht. Etwa 25 Byte je Gegenstand im Spielstand.

## [1.8.0.0] – 2026-10-30

### Neu
- Sterbezeit an der Plakette (`ui/timetodie.lua`, Wunsch des Besitzers): Namensplaketten → Texte → „Sterbezeit“, ab Werk aus (`ttd`, `ttdDots`, `ttdTargetOnly` = an). Je Gegner (GUID) die Lebensstände der letzten 12 s aus `UNIT_HEALTH`, Schaden je Sekunde per kleinster Quadrate über alle, die draufhauen; Anzeige rechts neben dem Balken („14 s“, ab einer Minute „1:23“), zählt sekündlich herunter. Rechnet nur mit offenen Lebenspunkten – geheim (12.x im Kampf) heißt kein Text, gezählt in `/wcui prüfen` („Sterbezeit“). Unter 2 s Messung oder ohne sinkendes Leben keine Zeit; Heilung setzt den Verlauf zurück.
- „Reichen meine DoTs?“: eigenes Wirken (`UNIT_SPELLCAST_SUCCEEDED`) auf ein angreifbares Ziel, Schaden und Dauer aus der Zauberbeschreibung des Clients („im Verlauf von N Sek. X …schaden“ / „X … damage over N sec“) – kein Bestand von Hand; kanalisierte Zauber zählen nie. Restschaden = Gesamt × Rest / Dauer je DoT, gegen das aktuelle Leben: grün „DoTs reichen“, rot „DoTs reichen nicht“. Schätzung ohne Kritische und Talente; im Kampf auf das Ziel zum Zeitpunkt des Wirkens bezogen (Maus-/Fokuszauber werden dem Ziel zugeschrieben).
- Nichts davon sendet etwas.

## [1.7.0.0] – 2026-10-29

### Neu
- Makro-Helfer (`ui/macros.lua`) für komplexere Makros: Ziele als Ketten (`conds`) – `smartheal` (`[@mouseover,help,nodead][@target,help,nodead][@player]`), `smartharm` (`[@mouseover,harm,nodead][harm,nodead]`), `targettarget`, `pet`, `mouseovercursor` (`[@mouseover,exists,nodead][@cursor]`). Bedingungen für jede Klammer: Wann (`combat`/`nocombat`/`nomounted`), Haltung/Gestalt (`stance:N`, geprüft). Extras: `/use 13`+`/use 14`, `/petattack`, eine eigene Zeile am Ende (muss mit `/` oder `#` beginnen). Neue Einstellungen unter „Erweitert“.

## [1.6.0.0] – 2026-10-28

### Neu
- Würfe in der Gruppe (`ui/rollwatch.lua`, Wunsch aus der Gilde): nur in Dungeons (Instanzart `party`) ein Fenster mit den letzten vier Gegenständen – Wahl je Spieler (Bedarf/Gier/Entzaubern/Transmog/Passen), Wurf, Gewinner. Quelle: Beutezeilen im Chat, Muster beim Laden aus den Texten des Clients (`LOOT_ROLL_*`, auch `%2$s`), geheime Zeilen werden nicht gelesen. Schalter `rollWatch` (Komfort → Anzeigen, ab Werk an), Platz `rollwatch`.
- PvP (`ui/pvpframes.lua`, neue Komfortseite „PvP“ unter Kampf & Gruppe; Verhalten nach Gladius Reloaded und Healers Have To Die, eigener Code – Gladius ist „All rights reserved“):
  - Gegnerrahmen in der Arena: `SecureUnitButtonTemplate` für arena1–5, Links Ziel, Rechts Fokus; Leben/Name auch als geheime Werte an Balken und Text; Spezialisierung aus `GetArenaOpponentSpec`, wo vorhanden.
  - Gegnerliste im Schlachtfeld aus der Punktetafel (`C_PvP.GetScoreInfo`/`GetBattlefieldScore`), Heiler oben, Klick `/targetexact`; Leben nur bei sichtbaren Gegnern (Plakette, Ziel, Fokus); belegt nur außerhalb des Kampfes.
  - Heiler-Kreuz an der Plakette: Spieler nur nach Spezialisierung (Rolle aus `data/specs.lua`), Gegner in Instanzen nach einem gewirkten Zauber, dessen Beschreibung im Client vom Heilen spricht.
  - Feind in der Nähe (ab Werk aus): außerhalb von Instanzen, auf Wunsch nur beim Rasten; Chat, Ton, Hinweis der seltenen Gegner mit Zielknopf (`RA.TargetToast`); je Name höchstens alle zwei Minuten.
- Nichts davon sendet etwas; jedes Ziel ist ein Klick des Spielers.

## [1.5.0.0] – 2026-10-27

### Geändert
- Navigation: „Bücher“ heißt jetzt „Entdecken“ (Oberkategorie, Wunsch des Besitzers). Die Unternavigation hat zwei Abschnitte: „Bücher der Bibliothek“ (Alle Bücher und die Gruppen nach Einschätzung) und „Questreihen“ mit „Gemütlicher Schlafsack“. Der Seitentitel folgt der Auswahl. Die Kennung der Seite bleibt `buecher`; `/wc entdecken` und `/wc schlafsack` öffnen sie zusätzlich. Suche: Bücher stehen unter „Entdecken › Bücher“.

## [1.4.0.0] – 2026-10-27

### Neu
- Dungeon-Journal: Abgleich mit „Naowh Forever: Dungeon Journal“ 1.1.47 (Daten vom 21.10.2026, Build 1.60.1.70532), erzeugt von `.github/scripts/import_naowh.py` → `data/dungeon_journal_nf.lua`, nur Fakten. Beute mit Dropchance (1115 von 1408 Zeilen; alte Bosse zählen Classic- und Forever-Kills zusammen, das steht an der Herkunft), ersetzt die Classic-Beute bis auf 7 Bosse (`J.LOOT_KIND = "nf"`); Gegner unterwegs, seltene Gegner und Truhen als weitere Beute; Stufe je Boss (`J.BOSS_LEVEL`); 718 Gegenstände, die der Server nicht kennt, als „noch nicht im Spiel“ statt ewigem „lädt …“; Eingänge der Drowned City und der Shaper's Terrace. Bosslisten von Hand: Drowned City fünf Gegner (Zin'aka gestrichen), Shaper's Terrace vier, Alcaz Island Prison einer, Highland Horror und Mana Wraith als optionale Kämpfe, Lordaeron Captain als seltener Elite. Nicht übernommen: Reihenfolge, Schlachtzüge, Quests, Tipps.
- Fähigkeiten je Boss (`J.BOSS_ABILITIES`, 206 Bosse, Zaubernummern aus dem Abgleich): Abschnitt „Fähigkeiten“ auf der Bossseite, Name und Beschreibung vom Client (`C_Spell`), ohne Namen keine Zeile. Keine selbst geschriebenen Taktiken; Rollen-Anweisungen weiter nur vom Bot.
- Flugzeit mit Zwischenstopps (nach dem Flugtimer von Naowh Forever, eigener Code): Halte aus `GetNumRoutes`/`TaxiGetNodeSlot`, Ankunft je Halt aus gemessenen Etappen (`SavedData.flightLegs`, Position auf der Flugkarte gegen die Lage des Halts), „Landen“ am nächsten Halt (`TaxiRequestEarlyLanding`, ungemessen auf Forever – ohne Funktion kein Knopf), „Spiele“ öffnet die Flugspiele. Anzeige „Start › Ziel“, Restzeit, Halte auf dem Balken.
- Gemütlicher Schlafsack (nach dem Discovery-Bereich von Naowh Forever; nur Fakten, eigene Texte): `data/sleepingbag.lua`, `modules/sleepingbag.lua`, Eintrag „Schlafsack“ auf der Seite „Bücher“ – sieben Schritte je Fraktion plus Feuerstelle, Stand vom Client (versteckte Quests), Karte, Weg, Questpfeil.
- Berufe: Werkzeug „Gewinn“ – Auktionspreis × Stückzahl (Client, `GetRecipeSchematic`) minus 5 % Gebühr, minus Reagenzien zum günstigsten bekannten Preis (selbst gesehener Händler, `data/vendorprices.lua`, Auktionshaus); fehlt eine Zahl, kein Gewinn.

### Geändert
- Die Werkzeugleiste der Berufe bricht um, wenn sie nicht passt (schon sechs Einträge liefen bei kleinem Fenster mit Detailbereich über den Rand).

## [1.3.0.0] – 2026-10-27

### Neu
- Angeln mit einer Taste (Wunsch des Spielers, Verhalten von SKTools „Easy Fishing“, eigener Code – SKTools nennt keine Lizenz): `ui/fishing.lua`, Komfortseite „Sammeln“. Eine frei wählbare Taste (Feld: anklicken, Taste drücken; Esc/Entf) liegt als Vorrang-Belegung an einem eigenen Rahmen: auswerfen (geschützter Makroknopf `/cast Angeln`), Schwimmer einholen, sobald er weiches Interaktionsziel ist (`INTERACTTARGET`, Spielobjekt 35591), Angelbeute nehmen, wenn „Automatisch plündern“ aus ist. Nur mit Angel in der Hand, Änderungen nur außerhalb des Kampfes; die Belegung des Spielers wird nie geschrieben, die Seite nennt, was dort im Spiel liegt. Während eines Wurfs Reichweite der Interaktion (mind. 30 m) und auf Wunsch Ton (Effekte voll, Ton im Hintergrund, Symbol über dem Schwimmer) über `PF.SetCVar` mit Besitzer „fishing“; zurück nach dem Wurf, beim Ausloggen und nach einem Absturz beim Einloggen (`PF.ReleaseOwner`), nur wo noch unser Wert steht. Was ein anderer Teil schon gesetzt hat (Glitzern), bleibt ihm (`PF.Record`).
- Angel-Logbuch (nach dem „Fishing Log“ von SKTools, eigener Code): `modules/fishlog.lua`, Werkzeug „Angeln“ auf der Seite „Berufe“ (`PT.DrawFishing`). Je Gebiet (`GetRealZoneText`) Würfe (eigener Angel-Kanal) und Fänge (`IsFishingLoot`, ein Beutefenster zählt einmal, Münzen nicht) mit Gegenständen und Anteil; eine Quote erst ab einem Fang. Kontoweit in `SavedData.fishLog`; „Logbuch leeren“ mit zweitem Klick.

### Geändert
- Sammeln: „Wechsel alle … s“ (Kräuter-/Mineraliensuche) steht unter „Erweitert“ – die Seite zeigt zugeklappt höchstens 15 Einstellungen.

## [1.2.0.0] – 2026-10-26

### Neu
- Aufträge aus der Gilde (Wunsch des Spielers): `modules/craftorders.lua`, eigenes Fenster am Bildschirm (nicht im Hauptfenster), öffnet sich nach dem Einloggen bei einem noch nicht gezeigten eingehenden Auftrag (`CO.ShowIfNew`, nach dem Kampf), sonst `/wc aufträge`. Inbox-Typ `craft_orders` (immer der volle Stand, `SavedData.craftOrders`). Annehmen/Erledigt/Ablehnen bzw. Stornieren reiht `craft_order_status` („id|status“) an die Companion; bis die Antwort des Bots ankommt, steht „wird gemeldet“ und es gibt keinen zweiten Klick. „Neue Aufträge holen“ über `WeintCodex.AttachReload`. Vertrag: `../Companion-Forever/docs/craft-orders-bridge.md`.

## [1.1.0.0] – 2026-10-25

### Neu
- Dungeon-Einladungen aus dem Discord: neuer Inbox-Typ `dungeon_invites` (`modules/companion.lua`), immer der volle Stand in `SavedData.dungeonInvites` (leere Liste = keine mehr). Die Dungeonseite zeigt sie unter „Besonderheiten“ in der Detailkarte (`DungeonPages.InvitesFor`/`InviteLines`), bis drei Stunden nach Beginn; ohne Zahl keine erfundene 0. Zuordnung über die Dungeon-Kennung, nicht den Namen. Vertrag: `../Companion-Forever/docs/raid-schedule-bridge.md`, Abschnitt *Dungeon-Einladungen*.

## [1.0.0.0] – 2026-10-24

### Geändert
- Umstellung auf Forever: die Zählung der Fassungen beginnt neu bei 1.0.0.0 (vorher 6.146.0.0). Die Companion vergleicht Fassungen auf Ungleichheit, nicht auf „höher“ – bestehende Installationen bekommen 1.0.0.0 deshalb als Update angeboten, ab Companion 1.0.0 mit dem Knopf „Umstellung auf Forever“. Das Changelog-Popup sucht die zuletzt gesehene Fassung nach Position in `data/changelog.lua`, nicht nach Größe – es zeigt also genau diesen Eintrag.

### Neu
- Berufe: `PRO.RememberSkills()` merkt sich beim Einloggen und bei `SKILL_LINES_CHANGED` die Fertigkeit je Beruf in `SavedData.professions[Name-Realm].skills` (`{ rank, max }`) und `skillsAt` – nur wenn der Client geantwortet hat. Gelesen von der Seite „Berufe“ der Companion (`core/professions.py` drüben).

## [6.146.0.0] – 2026-10-24

### Neu
- Raus da! (Wunsch des Spielers): eigene Töne aus der Companion. Sie liegen im Begleitordner `WeintCodex_Sounds` (ein Update von WeintCodex ersetzt ihn nie), `sounds.lua` setzt `WeintCodex_CustomSounds`; `FA.MergeCustom()` liest sie erst beim Gebrauch (Liste, Probe, Alarm, Töne der Abklingzeiten) und stellt sie vorn in die Auswahl. `FA.FileOf()` ist der eine Pfad für mitgelieferte und eigene Dateien. Vertrag: `../Companion-Forever/docs/custom-sounds-bridge.md`.

## [6.145.0.0] – 2026-10-23

### Geändert
- Berufe → Gilde (Wunsch des Spielers): Namen in der Klassenfarbe (`PT.ClassMap`: Klasse aus `GetGuildRosterInfo`, eigene Charaktere aus dem Bestand; `RAID_CLASS_COLORS`). Unbekannte Klasse: Farbe wie bisher.

## [6.144.1.0] – 2026-10-22

### Geändert
- Skill-Weg am Berufsfenster (Beta-Test): × blendet nur bis zum Schließen des Fensters aus (`PT.sideClosed`, zurückgesetzt bei `TRADE_SKILL_SHOW`/`TRADE_SKILL_CLOSE`) statt dauerhaft (`profPathHidden` entfällt).

## [6.144.0.1] – 2026-10-22

### Behoben
- Kartenausschnitt (Beta-Test: Punkte der Holzhändler auf der Karte eines Kochrezepts): die Karte gibt es einmal (`BP.MapWidget`), die Händlerpunkte der Merkliste blieben daran hängen und der eigene Punkt ausgeblendet. `BP.PaintMap` blendet zusätzliche Punkte (`BP.mapExtra`) aus und zeigt den eigenen wieder.

## [6.144.0.0] – 2026-10-22

### Geändert
- Händler teilen: auf die Nachfrage `Q` eines Gildenmitglieds (nach dessen Einloggen) gehen neben den Berufen auch die eigenen Händler raus (`PT.QueueOwnVendors`, höchstens 40, höchstens alle 10 Minuten wie bisher).

## [6.143.0.0] – 2026-10-22

### Neu
- Händler still mit der Gilde teilen (Wunsch des Spielers): Prefix `WCPR`, Zeile `V|Gegenstand|Karte|x|y|Preis|Menge|Name|Titel`, nur `GUILD`, Schalter `profShare` (der der Berufe). Gesendet bei neuem oder geändertem Händler und einmal nach dem Einloggen (höchstens 40); empfangen in `vendorSeen` mit Kennung `s`/`by` – überschreibt nie Eigenes, Eigenes bleibt beim Kürzen zuerst. Detailbereich: „· von <Name>“.

## [6.142.0.0] – 2026-10-22

### Behoben
- Erinnerungen (Spielerbericht: Gift wurde angewendet, obwohl ein Fenster darüber lag): die sicheren Knöpfe auf den Zeilen lagen in der Ebene DIALOG über jedem Fenster. Jetzt Ebene LOW wie die Erinnerungen selbst (`RP.LINE_STRATA`, Stufe Erinnerung + 20); Fenster des Spiels liegen darüber. Der Auswahlring bleibt oben.

## [6.141.0.0] – 2026-10-22

### Geändert
- Planer (Beta-Test: „es muss irgendwo stehen, dass man das anklicken kann“): Tipp unter „Weg“ und „Einkaufsliste“, dazu eine Zeile „+ Ganze Einkaufsliste auf die Merkliste“.

## [6.140.0.0] – 2026-10-22

### Geändert
- Merkliste (Beta-Test: „60× vorgeschlagen – 60 mal klicken zum Löschen“): Zeilen vorgemerkter Rezepte und Gegenstände tragen ein Zahlenfeld (Enter oder Fokus weg übernimmt, Esc verwirft, 0 entfernt) und ein ×.

## [6.139.0.0] – 2026-10-22

### Geändert
- Questpfeil (Wunsch des Spielers): eigene Ziele (`custom`: Händler, Buch …; `waypoint`: Kartenmarkierung) gelten nach der Ankunft als erledigt, sobald man `QA.OWN_LEAVE` (25) Yards über den Ankunftsabstand hinaus weg ist (`QA.OwnArrival`) – eigenes Ziel gelöst bzw. Kartenmarkierung entfernt. Quests unverändert.

## [6.138.0.0] – 2026-10-22

### Geändert
- Merkliste, Händler im Detailbereich (Beta-Test): `PT.VendorBlock` – je Händler eine Zeile, alle Händler auf der Karte des gewählten als Punkte (gewählter in Gold), Maus über eine Zeile lässt ihren Punkt pulsieren, Klick wählt (`PT.selVendor`), „Questpfeil zu <Name>“ führt zum gewählten.

## [6.137.0.0] – 2026-10-22

### Neu
- Händler gemerkt (Beta-Test: „wo das Holz gekauft wurde, inkl. Map-Pin“): `PT.RecordMerchant` beim Öffnen eines Händlers – für Reagenzien aus den Rezepten und Vorgemerktes Name, Titel (Tooltipzeile 2), Karte, Lage, Preis; je Gegenstand bis 3 Händler (`SavedData.vendorSeen`). Detailbereich der Merkliste: „Beim Händler – von dir gesehen“ mit Karte und Questpfeil.

### Geändert
- Markierung im Händlerfenster deutlicher: um den ganzen Platz, 3 px Rand, goldener Schimmer, Schild „Merkliste · fehlt N“.

## [6.136.0.0] – 2026-10-22

### Neu
- Addon-Liste (`AddonList`, Beta-Test „muss auch noch bearbeitet werden“): in `W.WINDOWS` und den Fenstern in Gold (`ui/calm.lua`), `ui/addonlist.lua` über `CP.New` – Rahmen, rote Knöpfe und Innenfläche über den allgemeinen Durchlauf, Rand des Suchfelds als flache Leiste.

## [6.135.0.0] – 2026-10-22

### Neu
- Merkliste beim Händler (Wunsch des Spielers): `PT.MarkMerchant` legt um Waren, die auf der Merkliste noch fehlen, einen pulsierenden goldenen Rand mit „Merkliste: N“ (nach `MerchantFrame_UpdateMerchantInfo`, `MERCHANT_SHOW/UPDATE`, nach Käufen); Tooltip jedes Gegenstands „Merkliste: dir fehlen noch N“.

## [6.134.0.1] – 2026-10-22

### Behoben
- Merkliste (Beta-Test: „Das überlappt“): Zeilen wurden in der Breite vor dem Detailbereich gezeichnet und liefen unter ihn. `PT.Draw` setzt jetzt erst den Detailbereich, dann misst es; Klick auf einen Gegenstand zeichnet die Liste neu.

## [6.134.0.0] – 2026-10-22

### Neu
- Merkliste der Berufe (Wunsch des Spielers): Gegenstände aus der Einkaufsliste per Klick vormerken (`SavedData.profWatchItems`); Klick auf einen Gegenstand der Merkliste zeigt rechts Auktionspreis, Preisverlauf der letzten 7 Tage (Balken je Tag) und Fundorte – eigene Sammelstellen aus dem Sammel-Atlas mit Karte, sonst Dungeonbeute (`classic`); ohne Bestand sagt er das.
- Auktionspreise: Verlauf je Gegenstand, niedrigster Preis je Tag, 7 Tage (`AP.Remember`/`AP.History`, `store.hist` als kurzer Text).
- Sammel-Atlas: merkt, welche Gegenstände eine Fundstelle hergab (`g.yields`, `GA.WhereItem`) – erst ab dieser Fassung.

## [6.133.0.0] – 2026-10-22

### Geändert
- Berufe-Planer und Skill-Weg (Wunsch des Spielers): geplant bis zum höchsten Grau der Rezepte (höchstens 300, `PT.Goal`), mit Schritten „Lehrer: X lernen“ (Lehrerrezepte, die du noch nicht kannst), „Händler: Rezept X kaufen“ (nur wenn weder Gelerntes noch Lehrer passt) und „Lehrer: Rang … lernen“ alle 75 Punkte ab deiner Obergrenze. Beim selben Rezept bleiben, solange die Chance ≥ 70 % (`PT.STICKY`); Farbwechsel teilen keinen Schritt mehr. Gemeinsame Zeilen `PT.PlanLines` für Seite und Berufsfenster.

## [6.132.0.1] – 2026-10-22

### Behoben
- Skill-Weg lag über den Berufsreitern rechts am Fenster (Beta-Test): `PT.PlaceSide` setzt ihn rechts neben alles, was am Fenster heraussteht, mindestens `PT.TAB_W` (58 px); Fläche über `K.LookFill` in der Optik der Oberfläche.

## [6.132.0.0] – 2026-10-22

### Neu
- Skill-Weg am Berufsfenster (Beta-Test): eigene Fläche rechts neben `ProfessionsFrame` (`PT.RefreshSide`, `PT.FillSide`) mit dem Plan des offenen Berufs (`PT.OpenProfession`: `C_TradeSkillUI.GetBaseProfessionInfo`, sonst `GetTradeSkillLine`, sonst der letzte Lesedurchgang), bis 14 Schritte, Tooltip mit den Reagenzien. Einklappbar (`SavedData.profPathHidden`), Knopf „Skill-Weg“ über dem Fenster.

## [6.131.4.0] – 2026-10-22

### Geändert
- Fenster „Taschen voll“ (Beta-Test: „Alles in der Tasche geschützt? warum?“): `BT.Scan` zählt die Gründe je Platz (`stats.why`), `BT.WhyNothing` nennt die zwei häufigsten und den Weg zu „Auch Grünes vorschlagen“. Was geschützt ist, bleibt gleich.

## [6.131.3.0] – 2026-10-22

### Behoben
- Gruppenrahmen (Beta-Test „immer noch“): `DispelOverlay` liegt jetzt 3 px eingerückt (`GG.OVERLAY_INSET`) – seine Randbilder sitzen außerhalb des eigenen Rahmens; bei jedem `OnShow` (auch im Kampf) neu eingepasst. `/wcui gruppe` zeigt die Lage der Randbilder.

## [6.131.2.0] – 2026-10-22

### Behoben
- Gruppenrahmen (Beta-Test: orangener Rand bei Krankheit ragt in den Spieler darunter): `GG.FitOverlays` legt die Hervorhebung bannbarer Debuffs des Spiels (eine für alle Arten, nur die Farbe wechselt) genau auf den Rahmen; gesucht nach Feldnamen mit „Dispel“ + Overlay/Highlight/Border. `/wcui gruppe` nennt die gefundenen Hervorhebungen.

## [6.131.1.0] – 2026-10-22

### Behoben
- Berufe-Planer sprang auf den ersten Beruf zurück (Beta-Test: Kochkunst gewählt, Lederverarbeitung geplant): ein Klick auf einen Beruf in der Seitenleiste lässt das Werkzeug offen, der Planer nimmt `PRO.Selected()`; „Beruf wechseln“ wählt den Beruf auch links.

## [6.131.0.2] – 2026-10-22

### Behoben
- Gruppenrahmen (Beta-Test: Lebensbalken über dem gelben Auswahlrahmen): Lebensbalken ringsum 2 px vom Rand.

## [6.131.0.1] – 2026-10-22

### Behoben
- Gruppenrahmen (Beta-Test: „der blaue Rahmen ragt in den anderen Spieler“): Kraftleiste 2 px vom unteren und seitlichen Rand, innerhalb von Rand und Auswahlrahmen; Lebensbalken endet 1 px darüber.

## [6.131.0.0] – 2026-10-22

### Geändert
- Berufe-Planer (Beta-Test: „grün ist kein garantierter Punkt, grau gibt keinen“): `PT.Color` wie im Berufsfenster; je Punkt erst unter orangen und gelben Rezepten das günstigste je erwartetem Punkt, grün nur als Ausweg (markiert „Glückssache“, Hinweis), grau nie. Schritte in der Farbe des Rezepts, Anzahl bei gelb/grün als „ca.“, Tooltip mit der Chance.

## [6.130.0.1] – 2026-10-22

### Behoben
- Lua-Fehler „Cannot anchor to a region dependent on it“ (`CompactPartyFrameMember1PowerBar:SetPoint`): das Spiel hängt die Kraftleiste an den Lebensbalken, `GG.Layout` hängte den Lebensbalken an die Kraftleiste. Der Lebensbalken hängt jetzt nur am Rahmen.

## [6.130.0.0] – 2026-10-22

### Geändert
- Gruppenrahmen des Spiels (Beta-Test: „sieht richtig blöd aus“): `GG.Layout` legt außerhalb des Kampfes die Kraftleiste dünn (Höhe der Kraftleiste, 3 px) an den unteren Rand und den Lebensbalken darüber – kein dickes Band mit dunklem Streifen mehr; Rollensymbol oben links (12 px), Krone oben rechts statt darüber; Name mit Kontur.

## [6.129.0.0] – 2026-10-22

### Neu
- Werkzeuge der Berufe (`modules/proftools.lua`, Wunsch des Spielers, Verhalten von Profession Master ohne Code – „All Rights Reserved“): Umschalter unter dem Kopf der Seite „Berufe“ (Spalte voll). **Gilde:** eigene gelernte Rezepte still an die Gilde (Prefix `WCPR`, nur Beruf/Fertigkeit/Zaubernummern, Schalter `profShare`, an), Tooltip „Herstellbar von …“, „Wer es kann“ in den Rezeptdetails. **Planer:** günstigster Weg bis zur Obergrenze, Chance wie Classic, Preise nur aus eigenen Auktionspreisen (unbekannt ≠ 0), Einkaufsliste. **Merkliste:** fehlende Reagenzien, Twinks über den Bestand. **Abklingzeiten:** vom Client beim Herstellen gemerkt, je Charakter.

### Behoben
- Goldmünze der wertvollsten Wahlbelohnung fehlte im Questfenster des Spiels (Beta-Test): `DL.MarkGameRewards` bei `QUEST_COMPLETE`/`QUEST_DETAIL`.

## [6.128.0.0] – 2026-10-22

### Neu
- Gespräche im Codex-Stil (Wunsch einer Spielerin, wie Immersion): die Wahlbelohnung mit dem höchsten Verkaufswert (Stückpreis × Anzahl, `DL.SellValue`/`DL.MarkBestValue`) trägt eine Goldmünze, im Tooltip „Höchster Verkaufswert“. Nur wenn alle Preise bekannt sind und genau einer vorn liegt; noch nicht geladene Gegenstände lösen einmal ein Neuzeichnen nach 0,5 s aus. Immer an, keine Einstellung.

## [6.127.0.0] – 2026-10-22

### Geändert
- Leistung (`/wcui speicher` aus dem Beta-Test: „Plaketten: Neu bauen 108 KB/s“, „Taschen 99,9 KB/s“): `NP.Prewarm` baut außerhalb des Kampfes bis zu 12 Plaketten in den Vorrat (eine je 0,2 s) – die Kosten fallen in die Ruhe statt in den Kampf. Taschen: Ereignisse werden 0,05 s gebündelt und nur bei offenem Fenster verarbeitet; `BAG_UPDATE_COOLDOWN` setzt nur noch die Uhren (`BG.RefreshCooldowns`) statt das Fenster neu aufzubauen.

## [6.126.2.0] – 2026-10-22

### Behoben
- Kategorie „Verbrauchbar“ bewegte per Rechtsklick nichts (Beta-Test): Gegenstände mit Zauber wurden übersprungen. Sie gehen jetzt über `PickupContainerItem` in den ersten freien Platz der anderen Seite (`BG.FreeSlot`, `BG.IsBankBag`); liegt nichts ab, zurück an den alten Platz. Gestapelt wird dabei nicht.

## [6.126.1.0] – 2026-10-22

### Behoben
- Kategorie per Rechtsklick in die Bank bzw. heraus: auf einmal geschickt, verwarf das Spiel die meisten Bewegungen (Beta-Test: „mehrmals rechtsklicken, manchmal gar nicht“). Warteschlange `BG.queue`/`BG.Step` (alle 0,12 s ein Gegenstand, gesperrte bis zu 25-mal neu versucht, Abbruch im Kampf oder bei geschlossener Bank); `ui/bankcats.lua` nutzt sie mit.

## [6.126.0.0] – 2026-10-22

### Hinzugefügt
- Bank nach Kategorien (`ui/bankcats.lua`, `bags.bankCats`, ab Werk aus): Fenster neben `BankFrame` mit Hauptfach und Bankfächern/-taschen (`Enum.BagIndex.CharacterBankTab_*` oder `BANK_CONTAINER` + Banktaschen), Kategorien der Taschen, Rechtsklick `UseContainerItem`, Linksklick `PickupContainerItem`, Überschrift nimmt die Kategorie.

### Entfernt
- Gildenbank nach Kategorien (`ui/guildbankcats.lua`, `bags.guildCats`) und das Einlagern in die Gildenbank (Wunsch).

## [6.125.1.0] – 2026-10-22

### Geändert
- `bags.categories` und `bags.guildCats` ab Werk aus (Wunsch: während der Beta optional).

## [6.125.0.0] – 2026-10-22

### Hinzugefügt
- Taschen: Reihenfolge der Kategorien (`bags.catOrder`, `BG.MoveCategory`), eigene Seite „Kategorien“ (eigene Kategorien, Gildenbank, Reihenfolge und Schalter unter Feineinstellungen).
- Gildenbank nach Kategorien (`ui/guildbankcats.lua`, `bags.guildCats`): Fenster neben `GuildBankFrame` mit dem offenen Fach, `BG.CategoryOfItem`, Rechtsklick `AutoStoreGuildBankItem`, Linksklick `PickupGuildBankItem`, Überschrift nimmt die Kategorie. Taschen-Überschrift lagert bei offener Gildenbank dort ein.

## [6.124.0.0] – 2026-10-22

### Hinzugefügt
- Taschen: eigene Kategorien (`bags.customCats`, nach „Neu“ vor den eingebauten), Zuordnung je Gegenstand (`bags.assign`) durch Ziehen auf eine Überschrift (`BG.DropOn`, auch für eingebaute Kategorien). Leere eigene Kategorien bleiben als Ziel sichtbar („hierher ziehen“). Löschen nimmt die Zuordnungen mit.

## [6.123.2.0] – 2026-10-22

### Hinzugefügt
- Taschen nach Kategorien: Überschriften sind Knöpfe; bei offener Bank (`BANKFRAME_OPENED`) lagert Rechtsklick die ganze Kategorie ein (`BG.Transfer`, `UseContainerItem` im Klick, nie im Kampf; gesperrte und zauberwirkende Gegenstände bleiben liegen). Nach dem Verhalten von Baganator.

## [6.123.1.0] – 2026-10-22

### Behoben
- Einstellungen: beim Öffnen stand „Jetzt neu laden“ (Beta-Test). Der Abgleich eines Reglers beim Zeigen (`row.Sync` → `SetValue`) löste `OnValueChanged` und damit `set` aus – beim neuen Regler „Deckkraft (Transparent)“ mit Neuladen. Abgleich ruft `set` nicht mehr; zusätzlich markiert der Builder ein Neuladen nur, wenn sich der Wert ändert.

## [6.123.0.0] – 2026-10-22

### Hinzugefügt
- Taschen nach Kategorien (`bags.categories`, ab Werk an; nach dem Verhalten von Baganator, ohne Code): `BG.CATEGORIES` nach Gegenstandsklasse (`GetItemInfoInstant`), Quest über `GetContainerItemQuestInfo`, Schrott = Qualität 0, „Neu“ = seit dem letzten Schließen dazugekommen (`BG.Snapshot`), „Leer“ zum Hineinziehen. Blöcke nebeneinander, solange sie passen. Je Kategorie ein Schalter (`cat_<key>`, Feineinstellungen); abgeschaltete landen unter „Verschiedenes“. „Taschen einzeln“ nur ohne Kategorien.

## [6.122.3.0] – 2026-10-22

### Behoben
- Gift-Auswahl der Erinnerungen: links war immer die Haupthand, auch an der Erinnerung „Nebenhand“ (Beta-Test). `RP.Hands`: links die Hand der Erinnerung, rechts die andere; Texte im Ring und Tooltip passend.
- Transparent: Deckkraft wirkte nur auf Kacheln. `GC.lookFade` (1 bei 45 %, darunter bis 0) auch für den Grund der Aktionsknöpfe, Lebens-/Ressourcenbalken und Zauberleiste der Einheitenrahmen.

### Geändert
- Taschenfenster: Holz gedämpft (`K.LookFill` mit `shade` 0,55), Rand nach Aussehen.

## [6.122.2.0] – 2026-10-22

### Geändert
- Design „Klassisch“ heißt „Holz“ (Schlüssel bleibt `klassisch`).
- Holz auch an: Knöpfen der Fenster/Spielmenü (`SetBase` statt fester Farbe, additiver warmer Schein `lift`), Reiterzeile des Chats und Kopf der Schadensanzeige (`K.LookStrip`, nur ein Hauch Schatten), Schadensanzeige und Questliste (`K.LookFill` mit eigener Randfarbe ohne Holz), Rand der Minikarte (`K.LookEdge`).

## [6.122.1.0] – 2026-10-22

### Geändert
- Klassisch: Rand 1 px statt 2 px (`edgeSize`), Ring der runden Bilder 2 px statt 3 px bei Holz.

## [6.122.0.0] – 2026-10-22

### Behoben
- Fenster des Spiels blieben bei „Klassisch“ schwarz (Beta-Test mit Bild): sie werden oft vor dem Einloggen gestaltet, als das Aussehen noch nicht galt, und Charakterfenster/Tafeln überschrieben die Füllung mit eigener Farbe. Jede Kachel ist jetzt angemeldet und wird nach `SetLook` neu gemalt (`K.PaintKachel`, `K.RepaintKacheln`); eigene Grundfarben über `kachel:SetBase` gelten nur ohne Holz.
- Tooltip, Chat, Swing-Leiste und Gruppen-Abzeichen über `K.LookFill`: Holz bzw. Farbe des Aussehens, Rand mit.
- Transparent gilt auch für Fenster mit eigener Deckkraft (höchstens die gewählte).

## [6.121.0.0] – 2026-10-22

### Hinzugefügt
- Allgemein: Regler „Deckkraft (Transparent)“ (`general.lookAlpha`, 0–100, Standard 45, 0 = ausgeblendet), nur beim Design Transparent; Rand geht mit (`SetLook(key, alphaPct)`).

### Geändert
- Klassisch: Holzmaserung auf den Kacheln (`media/ui/wood.tga`, eigene Textur aus `.github/scripts/make_wood.py`, gekachelt) und 2 px gelber Rand (`kachelWood`, `kachelEdgeSize`). Flächen, die nur eine Farbe kennen, nehmen den Mittelton des Holzes. Bild im Willkommens-Assistenten neu.

## [6.120.0.0] – 2026-10-22

### Geändert
- Willkommens-Assistent wieder nur mit eigenen Zeichnungen (Wunsch: keine Bildschirmfotos); `import_welcome_shot.py` entfernt, alle Bilder neu aus `shots.html`.
- Je Helfer ein eigenes Bild (23 neue Szenen, `h.shot = h.key`, Unterschrift aus Name und Text) und je Aussehen eines (`look_none`, `look_schwarz`, `look_transparent`, `look_klassisch`) statt der Farbfläche über dem Bild. `make_welcome.py` nimmt einzelne Szenen als Argumente.

## [6.119.1.0] – 2026-10-22

### Geändert
- Willkommens-Assistent: `plates`, `damage`, `helpers` als Bildschirmfotos (Beta-Test). Nur `group` bleibt Zeichnung.

## [6.119.0.0] – 2026-10-22

### Geändert
- Willkommens-Assistent: `overview`, `windows`, `reminders`, `arrow` sind Bildschirmfotos des Spielers (Beta-Test) statt Zeichnungen; neues `.github/scripts/import_welcome_shot.py` (Ausschnitt 2:1 → 512×256 BLP). `plates`, `group`, `damage`, `helpers` bleiben vorerst Zeichnungen.

## [6.118.2.0] – 2026-10-22

### Behoben
- Listen-Kopfzeilen (`W.ListHeader`): weiterverwendete Zeilen behielten Raute, Linie und Schrift der Überschrift. `FitList` prüft je Durchlauf, ob das Bild noch eine Kopfzeile ist (Atlas, vom Spiel versteckt) – sonst Verzierung weg und Schrift des Spiels zurück; jeder Durchlauf prüft alle offenen Kopfzeilen.
- Scrollen: `W.HookScrollBoxes` meldet sich an `OnDataRangeChanged`/`OnLayout` jeder ScrollBox in gestalteten Fenstern an und gestaltet sofort (höchstens einmal je Bild), statt auf den Takt (0,3 s bzw. 5 s) zu warten.

## [6.118.1.0] – 2026-10-22

### Behoben
- Erinnerungen: gespeicherte Regelliste (Account) bekam die Vorschläge einer neuen Klasse nie (Beta-Test: neuer Schamane, Liste leer). `R.SeedClass` ergänzt sie beim Einloggen einmal je Klasse (`seeded`), nur wenn es für die Klasse noch keine Regel gibt.

## [6.118.0.0] – 2026-10-22

### Hinzugefügt
- Regelliste der Erinnerungen: Regeln der eigenen Klasse, die nur an der Stufe scheitern (`R.UnlockLevel`, Lehrerstufe bzw. `R.KIND_NEEDS`), stehen ausgegraut mit „(aktiv ab Stufe N)“ statt ausgeblendet.

## [6.117.0.0] – 2026-10-22

### Behoben
- Erinnerungen: „Aspekt des Falken fehlt“ auf Stufe 1. `R.TooLow` (über `T.SpellLevel` aus `data/trainer.lua`) zählt einen Zauber unterhalb seiner Lehrerstufe nie als gelernt, auch wenn der Client ihn kennt.
- Waffe/Begleiter/Laune je Klasse erst mit Voraussetzung (`R.KIND_NEEDS`): Jäger Begleiter rufen/Wildtier zähmen, Hexenmeister ein Beschwören, Schamane eine Waffenverzauberung, Schurke ab Stufe 20. Gilt auch für gespeicherte Regeln.

### Hinzugefügt
- Paladin: Zorn der Gerechtigkeit als Vorschlag nur in der Rolle Tank (`role`, `PB.RoleOf`).

## [6.116.0.0] – 2026-10-22

### Hinzugefügt
- `ui/barmover.lua`: auch Chat (`ChatFrame`) und Minikarte (`Minimap`) als Platzhalter, Platz über das Layout „WeintCodex“ (`BM.SYSTEMS`).

## [6.115.0.0] – 2026-10-22

### Hinzugefügt
- Leisten des Spiels im Gestaltungsmodus verschieben (`ui/barmover.lua`): Platzhalter in Größe der Leiste (`gbar_<key>`), beim Loslassen/Pfeiltasten/Zahlen/Zurücksetzen schreibt `ES.SetBarAnchors` den Platz ins Layout „WeintCodex“ (`SaveLayouts`, dann `SetActiveLayout`) – das Spiel setzt die Leiste, WeintCodex nie direkt. Nur im eigenen, aktiven Layout, nie im Kampf. Startplatz des Platzhalters aus dem Layout (`ES.BarAnchor`).
- `K.RegisterMover` nimmt `onPlaced`, gerufen nur nach Handlungen des Spielers.

## [6.114.0.0] – 2026-10-22

### Geändert
- Neuer Charakter (bis Stufe 5, noch kein `barsFrom`): `SH.NewBars` schaltet mindestens Leiste 2–5 ein, zusätzlich zu den Leisten des Profils (vorher nur, wenn das Profil welche hatte).

### Hinzugefügt
- Aktionsleisten → Leisten: Schalter „Aktionsleiste 2“ bis „8“ (`SH.SetBar`/`SH.BarOn` über `SetActionBarToggles`, nie im Kampf, ins Profil gemerkt). Kann der Client es nicht, bleibt der Verweis auf die Optionen des Spiels.

## [6.113.4.0] – 2026-10-22

### Behoben
- Stufe am runden Bild: Zahl 1 px zurück nach links (Textfeld links +1, rechts 0).

## [6.113.3.0] – 2026-10-22

### Behoben
- Stufe am runden Bild: Zahl 1,5 px nach rechts (Textfeld links +2, rechts +1).

## [6.113.2.0] – 2026-10-22

### Behoben
- Stufe am runden Bild: Zahl über die volle Breite des kleinen Kreises gespannt und mittig gesetzt; Versatz des Kreises zurück auf 4 (6.113.1.0 hatte den Kreis statt der Zahl verschoben).

## [6.113.1.0] – 2026-10-22

### Behoben
- Rundes Bild am Zielrahmen: Stufe 5 px weiter nach rechts in den Kreis (Versatz 4 → 9).

## [6.113.0.0] – 2026-10-22

### Behoben
- Auktionspreise: Tooltip zeigte ein längst verkauftes billiges Angebot (45 Kupfer statt 1 Silber 80), bis zum nächsten Scan. `AP.CollectSearch` liest `COMMODITY_SEARCH_RESULTS_UPDATED`/`ITEM_SEARCH_RESULTS_UPDATED` (Angebotsliste beim Kaufen, auch nach jedem Kauf) und ersetzt den gemerkten Preis durch das günstigste Angebot; leere Liste ändert nichts.
- Tooltip nennt fremde Preise wieder „(von Spielern)“, auch von heute.

## [6.112.0.0] – 2026-10-21

### Geändert
- Willkommens-Assistent: „Übernehmen“ setzt `countdownForCooldowns` und `autoLootDefault` auf 1 (`WL.START_CVARS`, `WL.ApplyStartCVars`). Einmalige Startwerte über `PF.RawSet`, ohne Besitz – nie zurückgestellt. Nicht im Kampf.

## [6.111.0.0] – 2026-10-21

### Hinzugefügt
- Kameraabstand (`ui/camera.lua`, `comfort.camZoom`, 0 = wie im Spiel, sonst 1,0–4,0): `cameraDistanceMaxZoomFactor` über `PF.SetCVar` (Besitzer `comfort`, alter Wert gemerkt, `PF.Release` bei 0 bzw. Sweep). Nach dem Setzen zurückgelesen; nimmt das Spiel weniger, wird dessen Wert gemerkt und in der Einstellung genannt. Nie im Kampf.

## [6.110.5.0] – 2026-10-21

### Behoben
- Erinnerungen (Tasche): abgewiesene Verbrauchsgüter (`R.bounced`): Hooks hinter `C_Container.UseContainerItem`/`UseItemByName` merken den Gegenstand, `UI_ERROR_MESSAGE` mit `SPELL_FAILED_AURA_BOUNCED` binnen 2 s sperrt ihn, bis ein Buff vom Moment des Abweisens fehlt (`R.Bounced`). Anlass: Rolle des Schutzes aktiv (nicht mehr in der Tasche), schwächeres Verteidigungselixier vorgeschlagen.

## [6.110.4.0] – 2026-10-21

### Behoben
- Flugspiele: Flugzeitleiste (`UIFlightTimer.frame`) beim Öffnen über das Fenster gesetzt (`FG.DockTimer`, Anker und Ebene gemerkt), beim Schließen zurück. Vorher verdeckte das Fenster (Mitte, 544 hoch, DIALOG) die Leiste (oben −230, MEDIUM).

## [6.110.3.0] – 2026-10-21

### Behoben
- Runde Form: Text auf der Seite des Porträts um den Überstand des Rings eingerückt (`_roundOver`, Abstand Überstand + 2 statt 5; bei Standardhöhe etwa 10 px). Anlass: Bild aus dem Beta-Test.

## [6.110.2.0] – 2026-10-21

### Geändert
- Runde Form: immer das Bild (`UF.ROUND_MODEL = false`). Modelle lassen sich nur rechteckig beschneiden – 6.110.0.0 schnitt den Kopf ab, 6.110.1.0 ragte er über den Ring (zwei Bilder aus dem Beta-Test). Code des Modells bleibt, abgeschaltet. „Porträt“ in runder Form wieder ausgegraut.

## [6.110.1.0] – 2026-10-21

### Behoben
- Runde Form: Modell in voller Kreisgröße mit `UF.ROUND_CAM = 1.45` statt einbeschriebenem Quadrat (Kanten schnitten Haare ab, Bild aus dem Beta-Test); Stufenplakette auf der Innenseite.

## [6.110.0.0] – 2026-10-21

### Hinzugefügt
- Runde Form: 3D-Modell (`r.model`, `<u>_portrait = "3d"`) im einbeschriebenen Quadrat (0,7 × Durchmesser) – Modelle lassen sich nicht maskieren, zeichnen aber keinen Hintergrund. Ohne Modelldatei oder außer Sicht das Bild. Auswahl „Porträt“ in runder Form wieder bedienbar.

## [6.109.0.0] – 2026-10-21

### Geändert
- Runde Form der Einheitenrahmen: Ring und Plakette aus `kachelEdge`/`kachelFill` (folgen `general.look`) statt fest `classicGold`.

## [6.108.0.0] – 2026-10-21

### Hinzugefügt
- Einheitenrahmen Spieler/Ziel: Form (`<u>_style`: `auto` folgt `general.look`, `flat`, `round`; `UF.IsRound`). Rund: Bild der Einheit mit Kreismaske (`Interface\Common\CommonMaskCircle`), Ring und Stufenplakette in `GameColors.classicGold` (neu, gleicher Ton wie `frameAccent`, aber eigener Schlüssel), halb über den Rand (`Frame:Round`, `Frame:UpdateRound`); eckiges Porträt dann aus.

## [6.107.0.0] – 2026-10-21

### Geändert
- Ruhe und Kampf: `fade_bars` ab Werk 100 statt 0 (weitere Aktionsleisten außerhalb des Kampfes sichtbar). Gilt für alle, die den Regler nie bewegt haben.

### Hinzugefügt
- Profilfrage: „Frisch beginnen“ (`PR.New(name, fresh)`, `PR.AskCreate(true)`) – leeres Profil, also die Grundeinstellungen. Dialog 256 hoch.

## [6.106.0.0] – 2026-10-21

### Geändert
- Eigener Abklingzeitmanager ab Werk (`OC.DEFAULT_MODE = "weintcodex"`); noch nie gewählt → beim Laden einmal `OC.SetMode` (Anzeige des Spiels aus, nach dem Kampf). Gespeicherte Wahl gilt weiter.
- Sammel-Atlas ab Werk an (`gatherAtlas = true`); damit gilt auch `gatherShare` (ab Werk an) – stilles Teilen mit der Gilde, `WCGA`.
- „Design der Oberfläche“ (`O.LOOK_CELL`, `general.look`) oben im Abschnitt Hauptschalter statt unter Schrift und Balken.

## [6.105.0.0] – 2026-10-21

### Geändert
- Willkommens-Assistent: kurzer Weg mit vier Schritten (`WL.SHORT`: start, ui, komfort, bereit), Karten statt Knöpfe (`WL.Card`, `WL.LOOK_CARDS`), Vorschau des Erscheinungsbilds (`WL.ShowLook`); „Empfohlen“ (`WL.Recommend`: alle Helfer an, `optional` – Messenger, Gespräche, Danke – bleiben wie gespeichert) oder „Selbst auswählen“ (`choice.custom`, die Themen-Schritte). Texte gekürzt. Anlass: Rückmeldung „überwältigend“.

### Hinzugefügt
- Erscheinungsbild (`WeintCodex.LOOKS`, `WeintCodex.SetLook` in core/ui.lua; `general.look`, Standard „schwarz“ = bisher): Füllung und Rand der Kachel (`GameColors.kachelEdge` neu, `UIKit.Kachel` nimmt ihn). Transparent 45 %, Klassisch warmes Dunkel mit `frameAccent`-Rand. Angewandt vor dem Aufbau (`K.ResetHighlight`), Wechsel nach dem Neuladen. Einstellung unter Allgemein.

## [6.104.0.0] – 2026-10-21

### Hinzugefügt
- Lehrerseite: Zauber wählbar (`TR.selSpell`, Klick; Umschalt-Klick verlinkt weiter). Detailbereich oben: Rang, Stufe, Kosten, nächster Lehrer der Klasse und Fraktion (`TR.NearestTrainer` über `CQ.Trainers`, Lage aus den Klassenquest-Daten, `community`), Karte mit Pin (`BP.MapWidget`/`BP.PaintMap` wie bei Berufen), „Questpfeil hierhin“ (`TR.GuideToTrainer` → `QA.SetCustom`). Waffen nicht wählbar (Waffenmeister haben schon „Karte“).

## [6.103.5.0] – 2026-10-20

### Geändert
- Questpfeil „Ziel zuerst“ (`QA.OnCourse`): Richtung aufs Ziel, solange kein Punkt des restlichen Laufwegs weiter als 35 Einheiten bzw. 15 % der Entfernung neben der Luftlinie liegt und der Weg höchstens 1,3-mal so lang ist; sonst Punkt voraus auf dem Weg. Hysterese (zurück unter 60 % bzw. 1,15). Entfernung und Minikarte bleiben beim Laufweg. Anlass: Beta-Test, Pfeil zittert auf langer Strecke.

## [6.103.4.0] – 2026-10-20

### Behoben
- Geländekarte: liegen Start und Ziel in benachbarten Abschnitten, zusätzlich direkte Suche über die Zellen beider (`NV.Bridge` in `NV.Search`, Grenze 1,6 × Luftlinie + 16, nur am Boden); der kürzere Weg gewinnt (`NV.stats.direct`). Vorher immer über die Eingänge an der Grenze – Prüffall: 810 statt 133 Einheiten. Anlass: Beta-Test mit Bild, Questgeber 81 m geradeaus, Pfeil nach rechts mit 115 m.

## [6.103.3.0] – 2026-10-20

### Behoben
- Erinnerungen (Tasche): statt Rolle-gegen-Elixier pauschal (6.103.2.0, falsch verstanden) zählt der gemeinsame Wert: liegt der Buff eines bekannten Verbrauchsguts an, das einen Wert des Kandidaten hebt, kein Vorschlag (`R.SameStatActive`, in der Schleife – das nächste Elixier der Tasche kommt weiter dran). Anlass: schwaches Verteidigungselixier vorgeschlagen, stärkere Rüstungsrolle aktiv.

## [6.103.2.0] – 2026-10-20

### Behoben
- Erinnerungen (Tasche): Rolle und Elixier schließen sich aus – liegt der Buff einer bekannten Rolle (bzw. eines Elixiers) an, wird die andere Sorte nicht vorgeschlagen. Bekannt = in dieser Sitzung in einer Tasche gesehen (`bagCache`); Vergleich über den ganzen Namen (`R.ExactName`). Anlass: Beta-Test.

## [6.103.1.0] – 2026-10-20

### Behoben
- Erinnerungen: im Kampf zählt für Buff-Regeln die eigene Uhr der Buffzeiten (`R.ClockHit`, `BT.ClockState`: selbst gewirkt und abgelaufen = fehlt); vorher meldete WeintCodex im Kampf nie einen fehlenden Buff (Auren blind). Paladin-Gruppe `fury` (Zorn der Gerechtigkeit 25780, 30 min, Classic). Anlass: Beta-Test, Erinnerung kam beim Auslaufen nicht.

## [6.103.0.0] – 2026-10-20

### Geändert
- Einstellungsfenster: Module mit `themes` erscheinen als mehrere Einträge (`O.Views`, `O.Mod`, `O.Locate`); Komfort in vier Themen nach Rang der Seite (`QoL.THEMES`, `upTo`), gespeichert weiter unter `comfort` (`proxy`), ein Schalter „Komfort an“ in jedem Thema. `O.Show("comfort", i)` landet im passenden Thema. Seitenleiste 28/30 statt 34/36.
- `Builder:Advanced` klappt nicht mehr zu: Überschrift „Feineinstellungen“, immer sichtbar (`general.showAdvanced` schaltet nichts mehr). Anlass: Rückmeldung vieler Spieler, der Knopf wurde übersehen.
- Flugspiele Rang 24 (Welt & Karte). Hinweise „Komfort → Seite“ nennen das Thema.

### Hinzugefügt
- Taschen-Taint-Bericht: Wächter `BG.TaintScan` merkt den ersten Moment, in dem `MailFrame.selectedTab/activeSubFrame`, `BankFrame.currentBankPage`, `MerchantFrame.selectedTab` tainted sind, mit den Ereignissen davor. Anlass: Fehlerbericht „Verboten: UseContainerItem()“ (Ursache weiter offen).

## [6.102.2.0] – 2026-10-20

### Behoben
- Segen: `SetEnabled` am Knopf unter dem sicheren Knopf nicht im Kampf (`ADDON_ACTION_BLOCKED UNKNOWN()`), Merker `PB.fighting` ab `PLAYER_REGEN_DISABLED`.

## [6.102.1.0] – 2026-10-20

### Geändert
- Segen: Seite beim Einloggen entfernt, wenn kein Paladin (`PB.DropPageIfNotPaladin`).

## [6.102.0.0] – 2026-10-20

### Geändert
- Segen: große Segen (`PB.GREATER_OF`, `PB.BestGreater`, `PB.AllOfClassWant`, Schalter `blessGreater`), Aura des großen Segens zählt; Auswahl nur Macht/Weisheit/Könige/Licht.

## [6.101.0.0] – 2026-10-20

### Hinzugefügt
- Segen: Zuweisung `bless_KLASSE_ROLLE` (`PB.CLASS_ROLES`), Rolle aus dem Talentbaum (`GetTalentTabInfo`, andere über `NotifyInspect`/`INSPECT_READY`, Zuordnung `PB.TREE_ROLE`), sonst Gruppenrolle; Einstellungsseite Klasse → Rollen.

## [6.100.1.0] – 2026-10-20

### Geändert
- Segen: Rahmen direkt ziehbar (`K.SavePosition`), versteckt bei „alle gesegnet“.

## [6.100.0.0] – 2026-10-20

### Hinzugefügt
- `ui/paladinbuffs.lua`: Segensverteilung je Klasse/Rolle, sicherer Knopf `WeintCodexBlessButton` (PreClick setzt Ziel und Zauber außerhalb des Kampfes), Tastenbelegung, keine Addon-Nachrichten.

## [6.99.1.0] – 2026-10-20

### Behoben
- Seelensplitter: `DeleteCursorItem` nur noch in einer Eingabe des Spielers (Tastenwächter mit Weitergabe, `WorldFrame` OnMouseDown) – vorher „Blockiert: DeleteCursorItem()“.

## [6.99.0.0] – 2026-10-20

### Hinzugefügt
- `ui/soulshards.lua`: Seelensplitter (6265) begrenzen, `shardLimit`/`shardMax`, ein Splitter je Taschenänderung; bei `ADDON_ACTION_BLOCKED` Knopf statt selbsttätig.

## [6.98.2.0] – 2026-10-20

### Hinzugefügt
- Abklingzeitmanager: Einstellungen je Reihe (`ocd.rowOpt`, `OC.RowOpt`/`SetRowOpt`), Menü am Spaltenkopf für alle Reihen außer „Aus“.

## [6.98.1.0] – 2026-10-20

### Behoben
- Einstellungen: `O.Rebuild` baut die aktuelle Seite neu (Seiten waren gemerkt, `OC.Relayout` wirkte nicht); Zeichen ▾ fehlte in der Schrift.
- Profil-Export/-Import: `ocd` (eigener Abklingzeitmanager, je Charakter) als eigener Eintrag; „Reihe löschen …“ unter Erweitert.

## [6.98.0.0] – 2026-10-20

### Hinzugefügt
- Abklingzeitmanager: eigene Reihen (`ocd.rowsDef`, `OC.AddRow`/`RenameRow`/`RemoveRow`), Mover `ocd_x_<id>`, Spalten in Bändern zu je drei.

## [6.97.3.0] – 2026-10-20

### Behoben
- Abklingzeitmanager: Grau bei geheimer Abklingzeit über eigene Rechnung (`OC.lastCast`, `OC.cdLen`, `OC.Estimate`).

### Geändert
- Tauschfenster schmal (300 px), zweizeilig.

## [6.97.2.0] – 2026-10-20

### Behoben
- Volle Taschen: Fenster nur bei lohnendem Tausch – kam meist nie. Jetzt `BT.offer` je Beute ohne Platz, mit „Trotzdem tauschen“ bzw. Hinweis ohne Kandidat.

## [6.97.0.0] – 2026-10-20

### Hinzugefügt
- Abklingzeitmanager: Ziehbild an der Maus (`OC.GhostStart`), Ziel hervorgehoben; Erklärung über den Spalten.

## [6.96.0.0] – 2026-10-20

### Hinzugefügt
- Abklingzeitmanager: grau bei laufender Abklingzeit; Leuchten mit Farbe (`glowColor`), Stärke (`glowStrength`) und Pulsieren (`glowPulse`, Alpha-Animation).

## [6.95.1.0] – 2026-10-20

### Behoben
- `ui/bagtriage.lua` lädt nach `ui/gathertrack.lua` – vorher gab es die Seite „Sammeln“ noch nicht, der Abschnitt fehlte.

## [6.95.0.0] – 2026-10-20

### Hinzugefügt
- Abklingzeitmanager: Tonliste des Spiels (`OC.GAME_SOUNDS`, Nummern aus `CooldownViewerSoundAlertData.lua`, Namen über `CDMSND_*`/Kategorien vom Client), Schlüssel `cdm:<id>`.

## [6.94.0.0] – 2026-10-20

### Geändert
- Ausmisten: Seite (`modules/bagtrash.lua`) und Knopf im Taschenfenster entfernt; Fenster „Löschen & looten“ (`BT.ShowPopup`, `BT.Swap`); Schalter auf Komfort → Sammeln.
- Schutz: Berufswerkzeuge (`BT.TOOLS`, Angelruten), Handwerksmaterial unabhängig von der Qualität.
- Abklingzeitmanager: DoT-Uhr je Ziel (`OC.dots[Name][GUID]`), Ton „ausgelaufen“ nicht beim Zielwechsel.

## [6.93.2.0] – 2026-10-20

### Behoben
- Abklingzeitmanager: Zeilen über den Spalten (Rahmenebene), Klick und Ziehen kommen an.

## [6.93.1.0] – 2026-10-20

### Behoben
- Abklingzeitmanager: Klickfeld am UIParent statt in der Rollfläche (wurde abgeschnitten).

### Hinzugefügt
- Einstellungsfenster: Höhe per Griff, Skalierung per Strg + Mausrad (`general.optHeight`, `general.optScale`).

## [6.93.0.0] – 2026-10-20

### Hinzugefügt
- Abklingzeitmanager: Tonmenü über `MenuUtil` (`OC.SOUND_GROUPS`, SOUNDKIT nur wenn vorhanden, Vorlesen), „Ton wann“; Leuchten je Zauber „bereit / DoT fehlt / aus“; Ausgrauen über `IsSpellUsable` (nur offene Antwort).

## [6.92.1.0] – 2026-10-20

### Behoben
- Abklingzeitmanager: Ziehen zwischen Spalten über die Mausposition statt `IsMouseOver`; Spaltenwahl im Klickfeld; Markierung „Licht“ entfernt.

### Hinzugefügt
- Taschenfenster: Knopf „Ausmisten“ (`BT.SetShowSuggest`), Summe in der Fußzeile.

## [6.92.0.0] – 2026-10-20

### Geändert
- Eigener Abklingzeitmanager: Liste in drei Spalten (`OC.Place`), Feinheiten je Zauber (`ocd.rank`, `ocd.glowOf`, `ocd.sound`), Ton beim Wechsel auf bereit.
- Blizzards Abschnitt ausgegraut bzw. ausgeblendet, solange nicht „Blizzard“ gewählt ist.

### Hinzugefügt
- DoT-Laufzeit aus dem eigenen Wirken (`OC.DOTS`, Dauer `classic`, an das Ziel gebunden).

## [6.91.0.0] – 2026-10-20

### Hinzugefügt
- Eigener Abklingzeitmanager: alle aktiven Zauber aus dem Zauberbuch (`OC.Spellbook`, höchster Rang je Name), Reihenfolge per Ziehen (`ocd.order`), eigene Zauber/Gegenstände (`ocd.custom`, Ziehen auf die Liste, Name/ID), Abklingzeit von Gegenständen.

### Geändert
- Feineinstellungen (Anordnung, Zahl, Leuchten, Voreinstellung) unter „Erweitert“.

## [6.90.1.0] – 2026-10-20

### Behoben
- Eigener Abklingzeitmanager: Leuchten hinter dem Symbol (deckte es ganz zu).

### Hinzugefügt
- Anordnung waagerecht/senkrecht, Symbole je Zeile; Rang (`GetSpellSubtext`) und Tooltip in der Zauberliste, doppelte Namen nur einmal.

## [6.90.0.0] – 2026-10-20

### Hinzugefügt
- Eigener Abklingzeitmanager (`ui/owncooldowns.lua`): Wahl Blizzard/WeintCodex/Keiner je Charakter, drei Reihen, Voreinstellung je Klasse, `cooldownViewerEnabled` über `PF.SetCVar`.
- Taschen → Ausmisten (`ui/bagtriage.lua`, `modules/bagtrash.lua`): billigste Plätze, Behalten-Liste, Markierung beim Looten mit vollen Taschen.

### Behoben
- Messenger: Tastenwächter liest die Belegung „REPLY“, öffnet das Fenster auch bei eigener Taste.

## [6.89.1.0] – 2026-10-20

### Geändert
- Beute: Suchfeld als Pille über die ganze Breite (32 px), Lupe
  `icon_search`, Rand im Akzent bei Fokus/Text.

## [6.89.0.0] – 2026-10-20

### Neu
- Flugspiele: Bestenliste der Gilde (Präfix `WCFG`, `flightGamesShare`,
  `SavedData.flightGames.board`), Ansicht „Bestenliste“, Platz im Ergebnis;
  fünfte Ausnahme in CLAUDE.md.

## [6.88.0.0] – 2026-10-20

### Neu
- `ui/crafttimer.lua`: Anzahl aus `C_TradeSkillUI.CraftRecipe`/
  `DoTradeSkill`/`DoCraft` (nachgehängt) bzw. `GetRecipeRepeatCount`,
  Dauer aus `UnitCastingInfo`; Leiste `crafttimer` im Layout.

## [6.87.9.0] – 2026-10-19

### Behoben
- Buffzeiten: Abgleich außerhalb des Kampfes auch über die Namen der
  eigenen Buffs (`BT.ScanAuraNames`), merkt die Nummer des Clients.

## [6.87.8.0] – 2026-10-19

### Behoben
- `/rl`: Inhalt auf die Fläche gelegt, Knöpfe mit Radius 13; Fenster nach
  dem Bau verborgen, damit OnShow die Enter-Belegung setzt.

## [6.87.7.0] – 2026-10-19

### Behoben
- Bindings.xml: Kopf `WEINTCODEX` nur am ersten Eintrag.

## [6.87.6.0] – 2026-10-19

### Behoben
- Messenger: `StackSplitFrame` schließt sich, wenn gerade ein Link ins
  eigene Feld ging (`MS.linkedAt`).
- Buffzeiten: unbekannte Zaubernummer → Erkennung über den Namen
  (`BT.ByName`), gemerkt je Nummer; `/wcui prüfen` nennt die letzte
  unbekannte.

## [6.87.5.0] – 2026-10-19

### Neu
- Tastenbelegung „Oberfläche neu laden“: `CLICK WeintCodexReloadDirect:LeftButton`
  auf einen gesicherten /reload-Makroknopf (Bindings.xml).

## [6.87.4.0] – 2026-10-19

### Neu
- `/rl` (`WeintCodex.ReloadPrompt`, core/ui.lua): Frage mit gesichertem
  /reload-Knopf, Enter über `SetOverrideBindingClick` solange offen; nur
  wenn kein anderes Addon `/rl` belegt.

## [6.87.3.0] – 2026-10-19

### Behoben
- Buffzeiten: Paladin-Siegel ohne `consumedBy` (Richturteil verbraucht auf
  Forever nicht, laut Tooltips des Spiels).

## [6.87.2.0] – 2026-10-19

### Behoben
- Buffzeiten: „fehlt“ zeigt das zuletzt gewirkte Mitglied der Gruppe
  (`BT.last`) statt Rang 1, dessen Bild der Client nicht liefert.

## [6.87.1.0] – 2026-10-19

### Geändert
- Messenger: Links über `ChatEdit_InsertLink`/`ChatFrameUtil.InsertLink`
  (nachgehängt) ins eigene Feld, wenn es den Cursor hat.
- `CS.Apply(true)` legt „WeintCodex“ neben eigene Layouts, merkt das
  vorher aktive (`cdm.before`), `CS.Restore` kehrt dorthin zurück;
  Siegel des Furors (20163) in der Buffreihe, `CS.MAX.buffs` 12.

## [6.87.0.0] – 2026-10-19

### Neu
- `ui/bufftimes.lua`: eigene Buffzeiten aus `UNIT_SPELLCAST_SUCCEEDED`
  je Klasse (Gruppen, Verbraucher, Dauer aus Classic), Abgleich mit Auren
  außerhalb des Kampfes, „fehlt“ im Kampf; Startzauber in `BT.STARTER`.

## [6.86.0.0] – 2026-10-19

### Neu
- `ui/cdmsetup.lua`: Layout „WeintCodex“ im Abklingzeitmanager des Spiels
  je Klasse (`C_CooldownViewer.GetLayoutData`/`SetLayoutData`), nur ohne
  eigene Layouts des Spielers; Schalter `cdmClassSetup`; Buffreihe im
  WeintCodex-Bearbeitungslayout zwischen Wichtig und Hilfreich.

## [6.85.0.0] – 2026-10-19

### Geändert
- Beute: Dungeons nach Mindeststufe sortiert (`LB.InstancesOf`), Forever-
  Dungeons mit „Forever neu“; Anfragen gedrosselt (`LB.REQ_MAX` 20/s).

## [6.84.9.0] – 2026-10-19

### Behoben
- Beute: Namen zusätzlich über `C_Item.GetItemNameByID`,
  `C_TooltipInfo.GetItemByID` und `Item:ContinueOnItemLoad`; nach
  `LB.TRIES` Anfragen „vom Spiel nicht genannt“; Messzeile `LB.diag`.

## [6.84.8.0] – 2026-10-19

### Behoben
- Beute: erneute Anfrage nach `LB.RETRY` s und Nachmalen alle 2 s,
  solange Namen fehlen; Stern als `media/ui/star.tga`; Hinweiszeile
  (`f.Count`) unter der Suche, links/rechts begrenzt.

## [6.84.7.0] – 2026-10-19

### Geändert
- `gather_ring.tga` dünner mit größerem Loch, `GA.MINI_PIN` 22.

## [6.84.6.0] – 2026-10-19

### Geändert
- `gather_ring.tga` neu: dünner Ring mit weichem Schatten; `GA.MINI_PIN`
  26 → 18. Knopf „Weiter“ als Pille (Kappen aus `disc`, `Paint`).

## [6.84.5.0] – 2026-10-19

### Neu
- Knopf „Weiter“ rechts am Questpfeil (`GA.SyncSkipButton`), nur beim
  Folgen einer Farmroute.

## [6.84.4.0] – 2026-10-19

### Neu
- Farmroute: `GA.Skip` über Knopf, Taste (`Bindings.xml`,
  `WEINTCODEX_FARM_SKIP`) und `/wcui weiter`; im Kampf nur Pfeil, kein
  Wegpunkt des Spiels.

## [6.84.3.0] – 2026-10-19

### Geändert
- Minikarten-Ringe blenden nahe am Spielerpfeil aus (`GA.MINI_FADE` 34 px,
  `GA.MINI_GONE` 10 px), über die Deckkraft des Rahmens.

## [6.84.2.0] – 2026-10-19

### Behoben
- Farmroute: `GA.CheckFollow` geht weiter, wenn das Ziel des Pfeils am Halt
  gelöst wurde (nah am Halt), statt aufzuhören; `GA.REACH` 10 → 15.

## [6.84.1.0] – 2026-10-19

### Geändert
- Minikarten-Ring 26 px, dünner, großes Loch, 70 % (`GA.MINI_PIN`,
  `GA.MINI_ALPHA`). Unter die Vorkommen des Spiels legen geht nicht.

## [6.84.0.0] – 2026-10-19

### Neu
- Beute (`modules/lootbook.lua`, `data/loot.lua` erzeugt von
  `.github/scripts/import_loot.py` aus AtlasLootClassic-Daten, GPL-2.0):
  eigener Eintrag unter Dungeons, Wunschliste in `SavedData.loot.wish`.

### Behoben
- 6.83.4.0 enthielt nur das Bild des Rings; die Änderung in
  `ui/gatheratlas.lua` kommt jetzt.

## [6.83.4.0] – 2026-10-19

### Geändert
- Sammel-Atlas, Minikarte: offener Ring `media/ui/gather_ring.tga`
  (`GA.MINI_RING`, 16 px, 80 %) statt des Symbols.

## [6.83.3.0] – 2026-10-19

### Geändert
- Farm-Leiste: gewählte Pille erneut → `gaMapHerb`/`gaMapOre` aus,
  `GA.Choice()` = "none"; Suche des Spiels unverändert.

## [6.83.2.0] – 2026-10-19

### Behoben
- Sammel-Atlas teilt auch Stellen ohne Objektnummer (`t,map,art,x,y,name`,
  `GA.FormatName`/`GA.Parse`) und den eigenen Bestand nach dem Einloggen
  (`GA.QueueBacklog`, höchstens 400 Zeilen, 2 s Abstand, alle 30 min).

## [6.83.1.0] – 2026-10-19

### Geändert
- `NV.Steer`: Vorausschau über Ecken, die höchstens `NV.CUT` (5) neben der
  Linie vom Lotpunkt zum Zielpunkt liegen; sonst wie bisher bis zur Ecke.

## [6.83.0.0] – 2026-10-19

### Neu
- Wildtierkunde (`modules/beasts.lua`, `data/beasts.lua` erzeugt von
  `.github/scripts/import_beasts.py`; Daten: pfQuest MIT, cMaNGOS GPL-3.0,
  EG Link CC BY 4.0, Spieldaten) als Reiter unter Lehrer, nur für Jäger.
- Suche (`core/search.lua`): Lehrer, Klassenquests, Berufe/Rezepte, Taschen,
  Bücher, Wildtiere, alle Seiten; `Search.Fold` für Groß/Klein und Umlaute.

## [6.82.2.0] – 2026-10-19

### Behoben
- Laufweg: Ziel in Ironforge von draußen → erst zum Tor (`NV.GATED`,
  `NV.GateFor`). Kantensperren und Zielebenen-Wahl wurden geprüft und
  verworfen (neue unerreichbare Wege bzw. Ziel im Fels ohne Fläche).

## [6.82.1.0] – 2026-10-19

### Geändert
- Farm-Leiste (`WeintCodexFarmBar`, `GA.FARM`, `GA.Choose`) unter der
  Quest-Leiste ersetzt die Knöpfe auf der Karte; Auswahl stellt
  `gaRouteKind`, Kartenfilter und die Suche des Spiels (Wechsel ruht).
- `data/travel.lua` neu eingespielt (Shortest Path Forever 1.20.1);
  Geländedaten unverändert.

### Behoben
- Sammel-Atlas: Beute vor `UNIT_SPELLCAST_SUCCEEDED` und `LOOT_READY`
  werden gezählt – ohne sie fehlte die Objektnummer und damit das Teilen.

## [6.82.0.0] – 2026-10-19

### Neu
- Sammel-Atlas (`ui/gatheratlas.lua`, `WeintCodex.FarmRoute`): Fundorte
  aufzeichnen, Pins auf Welt- und Minikarte, Filter, Farmrouten (automatisch
  per Nächster-Nachbar + 2-opt oder per Klick), Pfeilführung, stilles Teilen
  über `WCGA` an die Gilde. Symbole aus `.github/scripts/make_gather_icons.py`.
- Questpfeil: Winkel-Totband und Textcache, Geistheiler (`ghostHealer`),
  Hysterese an Wegecken und Einstieg, nächster Fundort statt Gebietsmitte,
  mehr in `/wcui pfeil`.

### Behoben
- Geländekarte: `data/nav_blocked.lua` (erzeugt von
  `.github/scripts/scan_nav_edges.lua`) sperrt 688 Kanten, die steiler als
  45° und ohne Weg im Raster sind. Ironforge nach Osten noch offen.

## [6.81.0.0] – 2026-10-19

### Geändert
- Juwelen: sechs eigene Kristallbilder `media/ui/gem1..6.tga`, erzeugt mit
  `.github/scripts/make_gems.py` (Pillow); Farbe im Bild, `JColor` entfällt.

## [6.80.6.0] – 2026-10-19

### Geändert
- Flugspiele: Fenster nicht mehr verschiebbar; zweite Kopfzeile mit Ziel und
  laufender Flugzeit (`FG.FlightLine`, `FG.PaintFlight`) und Punkten; Titel
  begrenzt, „Anderes Spiel“ rückt an die übrigen Knöpfe.

## [6.80.5.0] – 2026-10-19

### Behoben
- Mahjong: Ausblendung des letzten Paars versteckte zwei Steine des neuen
  Spiels (`b.fade:Stop()` in `M.Start`, `OnFinished` prüft `b.fading`).
- Danke: `TH.Peek` nicht in Instanzen; Zurückschalten der CVar über
  `K.AfterCombat`.
- Taschen: `st.chars[BG.sel]` ohne Eintrag warf einen Fehler; ohne lesbaren
  Realm schloss `IV.Included` alle Charaktere aus.
- `K.MatchFont`: Größe auch für die Chatschrift, neue Größe wird übernommen.

## [6.80.4.0] – 2026-10-18

### Behoben
- Zielmarke im Raum: unter 15 m Abstand am Boden (`QA.MarkerText`), unter
  2 m „hier“ – die Navigation misst schräg bis über den Kopf.

## [6.80.3.0] – 2026-10-18

### Geändert
- Zielmarke im Raum: Ausblenden nach Ankunft nur bei Questzielen; Abgeben,
  Questgeber und eigene Wegpunkte bleiben sichtbar.

## [6.80.2.0] – 2026-10-18

### Behoben
- Zielmarke im Raum blendete bei 57 m aus: die Questgebiet-Erkennung
  (Fundort im Umkreis von 45 m) zählt nur noch als Ankunft, wenn auch das
  Ziel höchstens `QA.AREA` entfernt ist; danach gilt die Rückkehr ab 80 m.
- 6.80.1.0 zurückgenommen: verdeckt wieder 50 %.

## [6.80.1.0] – 2026-10-18

### Geändert
- Zielmarke im Raum: verdeckt nur noch auf 80 % gedämpft statt 50 %
  (`QA.MARK_HIDDEN`); halb durchsichtig wirkte sie wie ausgeblendet.

## [6.80.0.0] – 2026-10-18

### Geändert
- Zielmarke im Raum: nach echter Ankunft am Ziel langsam ausgeblendet,
  ab etwa 80 m Abstand langsam wieder eingeblendet (`QA.MarkerReach`,
  `QA.MarkerFade`). Neues Ziel setzt den Zustand zurück.

## [6.79.3.0] – 2026-10-18

### Geändert
- `K.NeedsWideFont`/`K.MatchFont`: Zeilen mit Zeichen außerhalb Latein/Kyrillisch (UTF-8-Leitbytes 0xD8–0xDB, 0xE3–0xED) nehmen `ChatFontNormal` (Schriftfamilie mit Ausweichschriften). In der Spruchliste von Danke und in allen Eingabefeldern der Einstellungen. Arabisch unterstützt WoW nicht.

## [6.79.2.0] – 2026-10-18

### Geändert
- Hühnerjagd: zuerst Töne des Spiels per FileDataID (`H.GAME_SOUNDS`, `sound/creature/bushchicken/*`, IDs 545684–545705 aus wago.tools), Rückfall auf `media/sounds/huhn_*.ogg`, wenn `PlaySoundFile` nicht abspielt. Zombiehuhn beim ersten Treffer: Wundlaut.

## [6.79.1.0] – 2026-10-18

### Geändert
- Flugspiele, Auswahl: Karten je Spiel (Bild, Name, Erklärung, ganze Karte klickbar), Bestwerte darunter, Knöpfe unten ohne Überlappung (Beta-Test mit Bild). „Ton“ in die Kopfzeile.

## [6.79.0.0] – 2026-10-18

### Neu
- Bestand: `IV.Included` (Realm, Fraktion `comfort.invOtherFaction` – ab Werk aus, Ausschluss je Charakter kontoweit in `st.excluded`) für Tooltip und Gold; Seite Taschen mit Knöpfen „Andere Fraktion“ und je Charakter „Im Tooltip und beim Gold“. Andere Fraktion im Tooltip als „(Horde)/(Allianz)“.
- Flugspiele: Knopf „Ton“ im Fenster.

### Geändert
- Hühnertöne neu gerechnet (Impulsfolge mit Jitter durch Formant-Resonatoren, `scipy.signal.lfilter`).
- `comfort.vendorGrow` ab Werk aus: zweiter Bericht „Verboten: UseContainerItem()“ mit `MerchantFrame.itemIndex/selectedTab` tainted durch WeintCodex (`MerchantFrame_Update` aus Addon-Code). Hinweis an der Einstellung. `BankFrame.currentBankPage` tainted – Ursache noch offen.

## [6.78.3.0] – 2026-10-18

### Neu
- Hühnerjagd mit Tönen: `media/sounds/huhn_{gack,pock,bwaak,piep,zombie,bumm,gold}.ogg`, gerechnet von `.github/scripts/make_chicken_sounds.py` (keine Aufnahmen), je Art in `H.KINDS[].sounds`, `PlaySoundFile` auf „Master“. Schalter `comfort.flightGamesSound` (an).

## [6.78.2.0] – 2026-10-18

### Geändert
- Flugspiele: Start/Ziel aus `TakeTaxiNode` (mitgelesen per `hooksecurefunc`, Start = Knoten `CURRENT`), sonst Minikartenort beim Abheben/Landen; Flugzeit aus `GetTime`. `FG.Route` im Ergebnis und in der Gildenzeile.
- Mahjong neu gestaltet: Schatten, Seitenkante, Elfenbeinfläche mit Verlauf, Rand, Zahl + Zeichen (Raute/Kreis) je Sorte, Filzbrett, abgedunkelt wenn gesperrt, Auswahl angehoben mit Akzentrand, Verblassen beim Abräumen. Neue Farben `GameColors.tileFace/tileFaceTop/tileSide/tileFelt`.

## [6.78.1.0] – 2026-10-18

### Geändert
- Juwelen animiert (`J.Tick`, Phasen swap/unswap/pop/fall, ein Takt nur während der Animation, keine Klicks dabei, Brett schneidet ab); aufsteigende Punkte und „Kette xN“.
- Hühnerjagd: Arten `H.KINDS` (Huhn, Küken, Flatterhuhn, Zombiehuhn mit 2 Treffern, Bombenhuhn −50, Goldhuhn +150), gewichtet gezogen, eingefärbt mit `GameColors.raidMarkN`; Sprüche als aufsteigender Text (Pool), Serie ab 3 Treffern, Fehlschuss reißt sie.

## [6.78.0.1] – 2026-10-18

### Behoben
- Flugspiele: `SetSize` mit Tabelle – `FG.H` war Fensterhöhe und Hühnerjagd zugleich. Höhe heißt jetzt `FG.WIN_H`.

## [6.78.0.0] – 2026-10-18

### Neu
- Flugspiele (`ui/flightgames.lua`, Komfort → Flugspiele, `comfort.flightGames`/`flightGamesAsk`, an): Frage beim Abflug (`PLAYER_CONTROL_LOST` + `UnitOnTaxi`), drei eigene Spiele – Juwelen (Match-3, 8×8), Mahjong (36 Steine in drei Lagen, immer lösbar verteilt, bei festgefahrener Lage neu gemischt), Hühnerjagd (Pool von 6, Takt ohne Allokation). Ergebnis bei der Landung, Bestwerte kontoweit in `WeintCodex_SavedData.flightGames`. „Der Gilde zeigen“ legt `/g …` in die Chatzeile (Senden per Enter). `/wcui spiele`. Keine Namen oder Bilder der Vorbilder.

## [6.77.2.0] – 2026-10-18

### Behoben
- Hinrichtungsmarke lag unter der Markierungsfarbe: eigener Rahmen (`health`-Ebene + 2). Bei Stern, Mond, Totenkopf dunkel über `media/ui/exd1..8.tga` (dunkel bzw. leer) als Bild im Text, an der Marke abgeschnitten – auch bei geheimem Index.

## [6.77.1.0] – 2026-10-18

### Behoben
- Markierungsfarbe ließ den Rand frei: das Bild im Text wird mit der Schrift skaliert und war kleiner als der Balken. Jetzt `NP.MARK_OVER` (2,5-fach) groß und mittig, der Rahmen an der Füllung schneidet ab. `media/ui/mark1..8.tga` als 8×16 mit vertikalem Verlauf 0,72 → 1 wie `K.PaintBar` (Stil „Verlauf“).

## [6.77.0.0] – 2026-10-18

### Geändert
- Eigene Dankessprüche und Erkennungswörter kontoweit in `WeintCodex_SavedData.thanksOwn` (`lines`, `words`) statt im Profil (`comfort.thanksLines/thanksWords`); nie in eine Ersatztabelle vor dem Laden (`TH.Own`). `TH.MigrateOwn` holt beim Einloggen Profilwerte herüber (überschreibt keine vorhandene Sorte) und löscht sie im Profil.

## [6.76.8.0] – 2026-10-18

### Geändert
- Markierungsfarbe ersetzt die Füllung: deckendes Bild (`media/ui/mark1..8.tga`, Alpha 255) als Bild im Text, in einem Rahmen an der Fülltextur des Balkens mit `SetClipsChildren` – färbt genau den gefüllten Teil, auch bei geheimem Index und geheimem Leben. Beobachtung: auf Forever ist der Index auch außerhalb des Kampfes nicht offen lesbar.

## [6.76.7.0] – 2026-10-18

### Geändert
- Markierungsfarbe zurück auf den Stand von 6.76.4.0 (Beta-Test: „sieht echt nicht gut aus“): kein Rahmen (`markb*.tga` entfernt), Fläche Alpha 140, bei Mond und Totenkopf 100.

## [6.76.6.0] – 2026-10-18

### Geändert
- Markierungsfarbe aus den Einheitenrahmen entfernt (Wunsch: nur die Namensplakette). `NP.TintByMark` bleibt ungenutzt im Bestand der Plaketten.

## [6.76.5.0] – 2026-10-18

### Geändert
- Markierungsfarbe kräftiger: Fläche Alpha 140 → 175; dazu Rahmen als deckendes Bild `media/ui/markb1..8.tga` hinter dem Balken, ringsum `NP.MARK_EDGE` (3 px) größer (`NP.ShowMarkTint(..., edge)`). Plaketten und Einheitenrahmen.

## [6.76.4.0] – 2026-10-18

### Geändert
- Markierungsfarbe ohne Lesen des Index: Farbfläche als Bild im Text (`NP.ShowMarkTint`, `|T…media/ui/mark%d:h:w|t` über `SetFormattedText` mit dem – auch geheimen – Index, wie das Symbol in `K.ShowRaidIndex`). Neue Bilder `media/ui/mark1..8.tga` (8×8, Alpha 140). Auf Plaketten und Einheitenrahmen. Anlass: Farbkurve wirkte im Kampf nicht (Beta-Test, zwei Bilder).

## [6.76.3.0] – 2026-10-18

### Behoben
- Markierungsfarbe über Kurve (geheimer Index) wirkungslos beim Balkenstil „Verlauf“: der Verlauf trug die alte Farbe, `SetVertexColor` multiplizierte nur. `NP.ClearGradient` stellt den Verlauf vorher auf Weiß (Plaketten und Einheitenrahmen).

## [6.76.2.0] – 2026-10-18

### Geändert
- Einheitenrahmen (Ziel, Fokus …): feindliche markierte Einheiten bekommen die Markierungsfarbe (`NP.TintByMark`, offen über `GameColors.raidMarkN`, geheim über `NP.MarkCurve`). Schalter wie bei den Plaketten (`nameplates.raidMarkColor`).

## [6.76.1.0] – 2026-10-18

### Behoben
- Markierungsfarbe fehlte im Kampf (geheimer `GetRaidTargetIndex`): `NP.MarkCurve` (Stufenkurve `C_CurveUtil.CreateColorCurve`, Punkte 1–8) wertet den geheimen Index aus, die geheime Farbe geht direkt an Balken und Schein (`NP.PaintMarkSecret`); die Bedrohungsfärbung über Kurve tritt dann zurück. Stand in der Selbstprüfung der Plaketten. Ungemessen auf Forever.

## [6.76.0.0] – 2026-10-18

### Neu
- Namensplaketten: „In der Farbe der Markierung“ (`nameplates.raidMarkColor`, an): Balkenfarbe aus `GameColors.raidMark1..8` vor Ziel-/Fokusfarbe, Schein (`media/ui/halo`, ADD) hinter dem Symbol; nur bei offen lesbarem `GetRaidTargetIndex` (geheim → keine Farbe). `RAID_TARGET_UPDATE` färbt neu. Standardgröße des Symbols 20 → 24.

## [6.75.3.0] – 2026-10-18

### Geändert
- Zielmarke im Raum: Questgebiet nicht mehr aus der Entfernung zur Mitte geschätzt, sondern aus den Fundorten der Ziele (`QH.TargetSpots`: Ziel-NPCs, -Objekte, Quellen der Gegenstände aus `data/questdb.lua`). Innerhalb `QA.AREA` (45) eines Fundorts auf der eigenen Karte gilt man als im Gebiet (`QA.InArea`, einmal je Sekunde). Ohne Fundorte bleibt die Nadel. `/wcui pfeil` nennt „Questgebiet aus Fundorten“.

## [6.75.2.0] – 2026-10-18

### Geändert
- Zielmarke im Raum: Forever meldet `NavigationState.InRange` nicht (gemessen: „im Zielgebiet nein“ mitten im Gebiet). Ersatz: bei offenen Quests (nicht „Abgeben:“, nicht eigenes Ziel) gilt flache Entfernung ≤ `QA.AREA` (90) als im Gebiet. Geschätzt.

## [6.75.1.0] – 2026-10-18

### Geändert
- Zielmarke im Raum: aus, wenn `C_Navigation.GetTargetState()` = `Enum.NavigationState.InRange` (im Zielgebiet). `/wcui pfeil` nennt „im Zielgebiet ja/nein“.

## [6.75.0.0] – 2026-10-18

### Neu
- Danke: „Freundliche Plaketten unsichtbar an“ (`comfort.thanksHidden`, an, unter Erweitert): `nameplateShowFriends` = 1 über `PF.SetCVar` (Besitzer comfort, zurück beim Ausschalten), jede freundliche Plakette Deckkraft 0 (`TH.PlateAdded`), `C_NamePlate.SetNamePlateFriendlyClickThrough(true)` (vorheriger Wert zurück). Nur wenn der Spieler sie aus hatte, nie im Kampf, nicht in Instanzen (dort sind freundliche Plaketten für Addons gesperrt). Anlass: Messung des Besitzers – mit Plaketten an klappt Danke zuverlässig, aus nur sporadisch. Fehlerbericht-Zeile wandert unter Erweitert (15 sichtbare Einstellungen).

## [6.74.0.0] – 2026-10-18

### Geändert
- Zielmarke im Raum neu gestaltet nach der Form des Pings (`BuildMarker`): Scheibe mit Raute (`media/ui/disc`, `diamond`), Strahl 96 px mit Verlauf, Schein am Boden, atmender Halo per AnimationGroup. Sichtbar erst ab `questarrow.markerNear` (Standard 100, Regler 25–400), 25 m weiches Einblenden, Größe 0,85–1,15 (`QA.MarkerLook`).

## [6.73.3.0] – 2026-10-18

### Behoben
- Zielmarke im Raum fehlte trotz „Wegpunkt gesetzt, verfolgt, auf dem Bildschirm ja“: `PlaceMarker` trat zurück, wenn `SuperTrackedFrame` sichtbar war – auf Forever sichtbar, aber leer. Die eigene Marke steht jetzt immer; `/wcui pfeil` nennt, ob sie steht und ob die des Spiels sichtbar ist.

## [6.73.2.0] – 2026-10-18

### Geändert
- Schussprotokoll (`ui/shotlog.lua`): `PLAYER_SOFT_INTERACT_CHANGED` wird mit Name/Gegner/tot/„= dein Ziel“ protokolliert (`SL.UnitText`), zu Kampfbeginn die CVars `SoftTargetInteract`, `SoftTargetEnemy`, `SoftTargetIconInteract`, `autoInteract`. Anlass: Leiche mit Interaktionsname in Feindfarbe, danach Nahkampf statt Autoshot – auch mit Glitzern aus.

## [6.73.1.0] – 2026-10-18

### Behoben
- Einstellungsfenster im Kampf blockiert (`Hide`, `StartMoving`, `SetShown`/`SetHeight`/`SetVerticalScroll` beim Seitenwechsel): die `SecureActionButtonTemplate`-Überlagerungen von `WeintCodex.AttachReload` und `ui/editmode.lua` machten das ganze Fenster geschützt. `WeintCodex.DetachInCombat` hängt sie bei `PLAYER_REGEN_DISABLED` an einen versteckten Halter und bei `PLAYER_REGEN_ENABLED` zurück.

## [6.73.0.0] – 2026-10-18

### Neu
- Zielmarke im Raum für eigene Ziele (`QA.SetCustom` → `QA.PinGame`): setzt `C_Map.SetUserWaypoint` + `C_SuperTrack.SetSuperTrackedUserWaypoint`, damit `C_Navigation.GetFrame` einen Bildschirmpunkt liefert, an dem die vorhandene Marke hängt. Nie im Kampf, nur wenn `CanSetUserWaypointOnMap`; beim Lösen (`QA.ClearCustom`) wird ein vorheriger Spieler-Wegpunkt wiederhergestellt, ein inzwischen selbst gesetzter bleibt. Die verfolgte Quest wird bewusst nicht zurückgesetzt (`SetSuperTrackedQuestID` bleibt verboten). Schalter: „Zielmarke im Raum“. Stand in `/wcui pfeil`. Verhalten nach NaowhForever, kein Code übernommen.
- Rechtsklick auf einen Instanzeingang der Weltkarte führt hin (`ME.Guide`).

## [6.72.0.0] – 2026-10-18

### Neu
- Dungeonkarten (`ui/dungeonmap.lua`, Komfort → Karte, `comfort.dungeonMaps`, an): in Instanzen mit bekannter Karte liegt beim Öffnen der Weltkarte die Karte der Instanz über der des Spiels (4 × 3 Kacheln, Ebenen per Pfeil/Mausrad). Bildnummern aus dem Client, Bestand `data/dungeonmaps.lua` (25 Instanzen, 63 Ebenen) erzeugt von `.github/scripts/import_dungeonmaps.py` aus OpenMap (MIT, Lizenztext in der Datei). Nie, wo das Spiel selbst eine Dungeonkarte hat; setzt der Client eine Kachel nicht, bleibt die Karte des Spiels.

## [6.71.1.0] – 2026-10-18

### Geändert
- Danke: `C_ChatInfo.InChatMessagingLockdown()` – gesperrtes Flüstern wird alle 2 s bis 30 s nachgeholt, danach Fehlerbericht; `C_Secrets.ShouldAurasBeSecret()` – geheime Auren werden übergangen. Verhalten nach einem anderen Forever-Addon (NaowhForever, „all rights reserved“ – kein Code übernommen).

## [6.71.0.0] – 2026-10-18

### Neu
- Danke: `TH.Peek` – ist `nameplateShowFriends` aus, für 0,4 s an (direkt über `C_CVar`, bewusst nicht `PF.SetCVar`: kein Profilwert), entstehende Plaketten Deckkraft 0 und beim Entfernen zurück; danach `0` nur, wenn noch unser Wert steht. Nie im Kampf, höchstens alle 5 s; Schalter `comfort.thanksPeek` (an). Ungemessen auf Forever.

## [6.70.0.0] – 2026-10-18

### Neu
- Danke: Buffs ohne Spender werden 90 s vorgemerkt (`TH.Remember`) und bei Zielwechsel, Mouseover, neuer Namensplakette, Gruppenänderung, Tooltip des Buffs und jede Sekunde neu gefragt (`TH.Recheck`, `GetAuraDataByAuraInstanceID` – `sourceUnit` wird beim Fragen aufgelöst; auf Forever ungemessen). Tooltip eigener Buffs: „Von: Name“ (`TH.TipSource`).

## [6.69.3.0] – 2026-10-18

### Behoben
- Danke: nach Anmelden/Neuladen meldet das Spiel getragene Buffs als `addedAuras` – jetzt nur frische (Restdauer ≈ volle Dauer, `TH.Fresh`), `isFullUpdate` übergangen. Fehlerbericht einer Spielerin direkt nach dem Login.
- „Spender unbekannt“ (Spiel nennt `sourceUnit` nicht) ist kein Fehlerbericht mehr, sondern ein einmaliger Hinweis je Sitzung (`TH.HintUnknown`: freundliche Namensplaketten helfen).

## [6.69.2.0] – 2026-10-18

### Behoben
- Erinnerungen: Klassenbuff-Regeln (`learned = true`) schwiegen, wenn nur ein höherer Rang gelernt war (Daemonenhaut Rang 2, 696, Regel nennt 687; die Rangkette fehlt im Lehrerbestand). `R.Learned` prüft jetzt auch über den Namen (`R.KnownByName`).

## [6.69.1.0] – 2026-10-18

### Behoben
- Knopf „Kopieren“ (`ui/chatcopy.lua`) über dem Chatfenster rechts auf Höhe der Reiter statt im Fenster, wo der Chattext darüber lief; gedämpft 60 % statt 25 %.

## [6.69.0.0] – 2026-10-18

### Neu
- Danke für Buffs: Protokoll der letzten 25 Buffs mit Ergebnis (`TH.Trace`), Fehlerbericht über `K.ShowReport` bei ungewollten Gründen (`TH.Fail`: Spender/Name nicht lesbar bei Spielerbuffs, keine Sätze, Flüstern gesperrt, vom Spiel nicht per `CHAT_MSG_WHISPER_INFORM` bestätigt – mit Systemmeldung), höchstens alle 120 s und dreimal je Sitzung; Schalter `comfort.thanksReport` (an), Knopf „Bericht jetzt zeigen“, `/wcui danke` öffnet ihn.

## [6.68.0.0] – 2026-10-18

### Neu
- Chat kopieren (`ui/chatcopy.lua`, Komfort, Schalter `comfort.chatCopy`, an): Knopf an jedem Chatfenster, Verlauf (höchstens 500 Zeilen) über `K.ShowReport`; Farben, Symbole und Links als Text, geheime Zeilen gezählt statt verschluckt.

## [6.67.1.0] – 2026-10-18

### Behoben (Verdacht, ungemessen)
- „Verboten: UseContainerItem()“ beim Klick in die Tasche (Fehlerbericht einer Spielerin, Paladin 16): `ui/merchantsize.lua` schreibt `MerchantFrame.page` nicht mehr und `MERCHANT_ITEMS_PER_PAGE` nur, wenn sich die Zahl ändert – beides liest der Klick des Spiels über den Händler.

### Geändert
- Taint-Bericht der Taschen: zuerst die Felder/Namen, die `ContainerFrameItemButton_OnClick` liest (`BG.CLICK_FRAMES`, `BG.CLICK_GLOBALS`); Tooltipzeilen und LibDBIcon aus der Liste der globalen Namen gefiltert.

## [6.67.0.0] – 2026-10-18

### Neu
- Berufe: Klick auf ein Rezept wählt es und zeigt im Detailbereich Herkunft (`PRO.Origin`: Lehrer/Händler/Händlergunst/Fundstück/Gegenstand/unbekannt – nur aus dem Bestand, keine geratene Quelle), beim Händler Karte, Gebiet, Lage und „Questpfeil hierhin“, dazu die Reagenzien. Tooltip nennt die Herkunft.

### Geändert
- Klick auf eine Rezeptzeile setzt den Pfeil nicht mehr direkt, sondern wählt das Rezept (Pfeil über den Knopf rechts).

## [6.66.0.0] – 2026-10-18

### Neu
- Berufe: kaufbare Rezepte mit Kennzeichen „Händler“, im Tooltip Händler mit Gebiet und Koordinaten (nur eigene Fraktion, `PRO.Vendors`), Klick setzt den Questpfeil zum Händler (`PRO.GuideToVendor`). Händlerbestand weiter `classic` (262 Rezepte).

## [6.65.0.0] – 2026-10-17

### Neu
- Bewertung vorhandener Verzauberungen (`EN.Judge`): Zeile „Verzaubert: …“ aus `C_TooltipInfo.GetInventoryItem` gegen die Beschreibung der Rezeptzauber (Zahlen gleich, ein Wort gemeinsam; mehrdeutig/kein Treffer = unbekannt, kein Wort). Beim Leveln „passt zu Klasse“ bzw. passendere Rezepte; auf der Höchststufe „stärkste passende“ oder goldener Punkt mit „Stärker möglich“.

## [6.64.1.0] – 2026-10-17

### Behoben
- Verzauberungshinweis im Tooltip des Platzes verschwand nach dem ersten Neubau des Tooltips: angehängt jetzt nach jedem Aufbau (`TooltipDataProcessor`, sonst `SetInventoryItem`) statt einmal bei `OnEnter`.

## [6.64.0.0] – 2026-10-17

### Neu
- Tooltip eines unverzauberten Platzes: bis zu drei Rezepte der Verzauberkunst als Vorschlag (`EN.Suggest`) – Wirkung passend zur Klasse (`EN.CLASS_WORDS`, Faustregel), Fertigkeit bis Stufe × 6, sonst die kleinsten mit Hinweis „erst auf höherer Stufe“. Zweihand-Rezepte nur für Zweihandwaffen. Namen vom Client.

### Geändert
- Beim Leveln nur Punkt (größer) und Tooltip; die Zeile über den Waffen erst auf der Höchststufe.

## [6.63.1.0] – 2026-10-17

### Behoben
- Hinweis auf fehlende Verzauberungen nennt auch unter der Höchststufe die Plätze – die bloße Zahl über der Waffenhand las sich wie „Waffe fehlt“.

## [6.63.0.0] – 2026-10-17

### Neu
- Fehlende Verzauberungen im Charakterfenster (`ui/enchants.lua`, Schalter `general.enchantHint`): Punkt am Platz, Zeile über den Waffen, Hinweis im Tooltip. Plätze aus den Rezepten der Verzauberkunst (`data/professions.lua`, zur Laufzeit gelesen – ein neuer Import zieht mit), Verzauberung aus dem Link; unlesbar zählt nie als fehlend. Unter der Höchststufe gedämpft, auf der Höchststufe rot.

## [6.62.4.0] – 2026-10-17

### Geändert
- Dialog „Neuer Channel“ (`CreateChannelPopup`) in Gold: `W.SkinDialog` (ui/windows.lua) – Rahmen, Grund und Titelband weg, Eingabefelder flach mit 1 px Rand, Knöpfe flach. Ungemessen.

## [6.62.3.0] – 2026-10-17

### Geändert
- Chat-Kanäle (`ChannelFrame`) in Gold (`ui/channels.lua`): Rahmen, Innenflächen und Kante wie die übrigen Fenster; Gruppenköpfe als Leiste ohne Rand, Zeilenhintergründe weg, Leuchten und Auswahl bleiben.

## [6.62.2.0] – 2026-10-17

### Geändert
- Layer: Einstellungen als eigene Seite „Layer“ im Modul Minikarte (statt Komfort → Karte), Schalter `layerOn`. Schild: Zahl der in dieser Zone in der letzten Stunde gesehenen Layer (`LY.Seen`), während einer Bitte die Restzeit (120 s), danach Hinweis „vermutlich hostet niemand“.

## [6.62.1.0] – 2026-10-17

### Behoben
- Kampfprotokoll: „Blockiert: UNKNOWN()“ – `CheckInteractDistance` ist im Kampf geschützt (pcall fängt die Sperre nicht). Entfernung entfällt.

### Neu
- Danke für Buffs: Schalter `thanksAlways` („Immer danken“) – hebt Kampf, 20-s-Pause und 15 Minuten je Spieler auf; Gruppe, Gilde, Instanz und Mindestdauer bleiben.

## [6.62.0.0] – 2026-10-17

### Neu
- `ui/layer.lua`: Layer aus Gegner-GUIDs (Server + Zonen-UID, zwei Gegner einig, Wechsel bei 3 von 5; Begleiter zählen nicht; vergessen bei `SHARD_TRANSFER`/Zonenwechsel), Buchstabe je Sitzung, Schild oben mittig an der Minikarte, Klick öffnet Komfort → Karte. Dort „Um anderen Layer bitten“: Kanal `layer` betreten, Notizen `zone`/`not` (Präfix `LayerSwap`), Zeile `inv layer <LS zone not id>` – das Format von LayerSwap, nach seinem Verhalten ohne Code (keine Lizenz). Gruppe beigetreten: Wechsel erkannt oder nach 8 s „Host auf deinem Layer“. Kein Hosten. Dritte Nachricht nach außen, nur auf Klick (CLAUDE.md).

## [6.61.26.0] – 2026-10-17

### Behoben
- Scrollbalken des Codex (`core/ui.lua`, Griff): blieb nach dem Ziehen an der Maus, wenn `OnMouseUp` nicht beim Griff ankam. Das Ziehen prüft jetzt in jedem Takt `IsMouseButtonDown("LeftButton")`, endet auch beim Verbergen.

## [6.61.25.0] – 2026-10-17

### Behoben
- Danke für Buffs: erneuerte Buffs kamen nur als `updatedAuraInstanceIDs`, nie als `addedAuras` – kein Dank. `TH.Refreshed` nimmt Auren, die wieder (fast) die volle Dauer haben. Grund für jeden ausgebliebenen Dank (`st.why`) in der Statuszeile und mit `/wcui danke`.

## [6.61.24.0] – 2026-10-17

### Geändert
- Kampfprotokoll: „ZIEL STIRBT“ (`UNIT_HEALTH` target + `UnitIsDead`), `PLAYER_SOFT_ENEMY_CHANGED`. Bericht 3 zeigte „Ziel verloren“ jeweils kurz nach einem Treffer – zu klären, ob das Spiel nach dem Tod selbst ein neues Ziel wählt.

## [6.61.23.0] – 2026-10-17

### Behoben
- Seltene Gegner (`ui/rares.lua`): der geschützte Zielknopf (`/cleartarget` + `/targetexact`) blieb im Kampf scharf, auch wenn der Hinweis nur noch unsichtbar war. Kampfprotokoll (`/wcui schuss`): „AUTOSHOT AUS · Ziel verloren“, im selben Augenblick neues Ziel. Bei `PLAYER_REGEN_DISABLED` jetzt entschärft (`RA.DisarmForCombat`), nach dem Kampf wieder scharf, wenn der Hinweis noch steht.

## [6.61.22.0] – 2026-10-17

### Behoben
- Erinnerungen: fehlender Buff erst nach `R.BUFF_GRACE` (2 s) gemeldet, `R.missingSince` je Regel, Nachsehen per Timer. Beta-Test: „Aspekt des Falken“ ploppte beim Aspektwechsel kurz vor dem Kampf auf.

## [6.61.21.0] – 2026-10-17

### Geändert
- Kampfprotokoll (`/wcui schuss`): Ziel mit Existenz, Freund/Feind, tot, Name falls lesbar, Nahkampfnähe (`CheckInteractDistance` 3) – auch bei „Autoshot aus“ und „Nahkampf an“. Gescheitert + Meldung als eine Zeile, Wiederholungen mit Zähler (erster Bericht: über 200 Zeilen „zu nah“ in einer Sekunde).

## [6.61.20.0] – 2026-10-17

### Neu
- `ui/shotlog.lua`, `/wcui schuss`: Protokoll der letzten zwei Kämpfe (nur im Speicher) – `START/STOP_AUTOREPEAT_SPELL`, `PLAYER_ENTER/LEAVE_COMBAT`, eigene Zauber (gesendet/gewirkt/gescheitert/unterbrochen, Name und ID), Zielwechsel, `UI_ERROR_MESSAGE`. Für den Beta-Test „Jäger fällt nach Schlangengift/Arkanem Schuss in den Nahkampf“.

## [6.61.19.0] – 2026-10-17

### Behoben
- Makro-Helfer: „Angriff starten“ schrieb auch beim Jäger `/startattack` (Beschreibung empfahl es sogar „für Jäger“) – das ist der Nahkampfangriff und ersetzt den Autoshot. Beim Jäger jetzt `/cast !<Autoshot>` (Name vom Client, Zauber 75).

## [6.61.18.0] – 2026-10-17

### Behoben
- Questlog: gemessen „common-button-list-collapseExpand 20× SOLLTE WEG SEIN“ – kein Hotfix, sondern `QuestScrollFrame.Contents` mit über `W.MAX_KIDS` (100) Kindern bei 31 Quests; der Durchlauf lässt so große Rahmen aus, auch `QL.Headers` (6.61.17.0) über `W.Children`. Jetzt direkt über die Argumentliste (`select`), ohne Tabelle.

## [6.61.17.0] – 2026-10-17

### Behoben
- Questlog an der Karte: Zonen-Kopfzeilen wieder braun (Balken mit neuem Atlasnamen, vermutlich Hotfix). `QL.Headers` erkennt Kopfzeilen jetzt am `.CollapseButton` statt nur am Atlas, blendet ihre Bilder aus und macht sie zu `W.ListHeader`.

## [6.61.16.0] – 2026-10-17

### Behoben
- Erinnerungen: Buff-Regeln meldeten beim Kampfbeginn „fehlt“ – der Client gibt im Kampf keine Auren heraus (Antwort leer, nicht geheim), und `PLAYER_REGEN_DISABLED` kommt vor `InCombatLockdown`. `R.Fighting()` (Sperre oder Ereignis); im Kampf keine Buff-Regel (`R.BLIND_IN_COMBAT`), auch mit „Auch im Kampf“.

## [6.61.15.0] – 2026-10-17

### Behoben
- Suche (`core/search.lua`): „Blockiert: WeintCodexMainFrame:SetPropagateKeyboardInput()“ bei Tastendruck mit offenem Codex im Kampf. Durchreichen steht immer auf an; nur Strg+K außerhalb des Kampfes schaltet es für einen Takt ab.

## [6.61.14.0] – 2026-10-17

### Neu
- Eigene Gruppenrahmen: Buffs (`HELPFUL`, über `UIAuras` wie die Debuffs) unten links; Schalter `buffs`, `buffSize` (14), `buffMax` (4).

## [6.61.13.0] – 2026-10-17

### Geändert
- Klickzauber: Tooltip der Zaubertafel nennt die Zauber-ID (Beta-Test: zwei „Wiederbeleb…“ beim Druiden, einer falsch – Kennung fehlt zum Aussortieren).

## [6.61.12.0] – 2026-10-17

### Behoben
- Klickzauber: Wiederbelebungen fehlten unter „nur hilfreiche“ – der Client nennt Zauber auf Tote nicht hilfreich. `CC.REVIVE` (alle Ränge von Wiedergeburt, Auferstehung, Erlösung, Geist der Ahnen) gilt immer als hilfreich.

## [6.61.11.0] – 2026-10-17

### Neu
- Weltkarten-Marke (`modules/questmap.lua`): Linksklick setzt den Questpfeil (`QM.Guide` → `QA.SetCustom`); erledigt in der Instanz (Eingänge, `place.gate`) oder näher als `QM.ARRIVE` auf der Karte.

### Geändert
- Marke neu gezeichnet: runde Plakette (Rand, Akzentring, dunkler Grund, Zeichen – Tor bei Eingängen, sonst Punkt) mit Spitze statt Tropfen; Namensschild am Kopf.

## [6.61.10.0] – 2026-10-17

### Behoben
- Routenplaner: Linie 295 (Schiff Menethil ↔ Auberdine direkt) entfernt – auf Forever fährt nur das Dreieck Menethil → Süderstade → Auberdine → Menethil (11167, war schon im Bestand). `import_travel.py` lässt sie über `DROP_ROUTES` weg; `data_test.lua` prüft beides.

## [6.61.9.0] – 2026-10-17

### Behoben
- Stapel teilen: `StackSplitText` war dunkel (fürs helle Feld des Spiels) – jetzt `textBright` mit Schatten, Ebene OVERLAY.

## [6.61.8.0] – 2026-10-17

### Neu
- `StackSplitFrame` in Gold wie die Dialoge (`W.SkinStackSplit`): Grund `.SingleItemSplitBackground` aus, eigenes Zahlenfeld zwischen den Pfeilen, OK/Abbrechen als Flächenknöpfe. Nur Bilder, kein Skript.

## [6.61.7.0] – 2026-10-17

### Geändert
- Questhilfe: Ziele derselben Quest und Art näher als 6 % der Kartenbreite werden ein Punkt in ihrer Mitte (`QH.Cluster`, `e.count` im Tooltip). Iverrons Gegengift in Teldrassil: 105 → 7 Punkte. Gilt für Weltkarte und Minikarte.

## [6.61.6.0] – 2026-10-17

### Entfernt
- Taschen: geschützter Rechtsklick-Knopf (6.54.3.0) ausgebaut (`BG.SECURE_USE = false`). 6.61.5.0 hängte ihn im Kampf nur aus, „Blockiert: WeintCodexBags:Show()/Hide()“ kam weiter. Folge: Zauberöl & Co. können per Rechtsklick in unserer Tasche wieder „UseContainerItem“ blockiert melden.

## [6.61.5.0] – 2026-10-17

### Behoben
- Taschen: „Blockiert: WeintCodexBags:Show()/Hide()“ im Kampf. Die geschützten Rechtsklick-Knöpfe (6.54.3.0) machten den Taschenrahmen geschützt. Bei `PLAYER_REGEN_DISABLED` hängen sie aus (`BG.Unhook`, geparkt), bei `PLAYER_REGEN_ENABLED` wieder ein (`BG.Rehook`, im Kampf angelegte Plätze bekommen ihren Knopf nach).

## [6.61.4.0] – 2026-10-17

### Behoben
- Questhilfe (`QH.Offer`): „eine vorher“ (Feld 14) galt schon als erfüllt, solange die Vorquest im Questlog stand – z. B. Waldweberei (917) neben Waldwebergift (916). Jetzt nur abgegeben.

### Neu
- Klick auf „!“ (Weltkarte und Minikarte): Questpfeil zum Geber (`QH.GuideTo` → `QA.SetCustom`), bis eine seiner Quests im Questlog steht. Minikartensymbole nehmen dafür Klicks.

## [6.61.3.0] – 2026-10-17

### Geändert
- Zahl der lernbaren Zauber an Sammelknopf und Codex-Symbol: nach dem Öffnen des Codex weg bis zum nächsten Laden (`LU.seen`, nicht gespeichert); steigt die Zahl danach, steht sie wieder da.

## [6.61.2.0] – 2026-10-17

### Behoben
- Minikarte, Sammelknopf: Tooltip verdeckte die aufgeklappte Addon-Liste. Bei offener Liste kein Tooltip (Klick schließt ihn), sonst `ANCHOR_BOTTOMLEFT` – die Liste wächst nach oben.

## [6.61.1.0] – 2026-10-17

### Geändert
- Navigation: „Anmeldung“ und „Kalender“ sind ein Eintrag „Raidplanung“ (`Navigation.ShowPlanning`, Gruppen je Freigabe `PLAN_FEATURES`; `kalender` ist Reiter in `SUBTABS`, `/wc kalender` bleibt). Die Navigationsspalte hat damit wieder einen Platz frei.

### Behoben
- `AttachReload`: „Cannot anchor protected frames to regions“ beim Öffnen der Anmeldung. Hängt der Knopf an einem Text oder Bild, liegt der geschützte Knopf jetzt am Bildschirm an der gemessenen Stelle (`WeintCodex.FollowRect`) und folgt ihr außerhalb des Kampfes.

## [6.61.0.0] – 2026-10-17

### Neu
- Artwork für die Obere Schwarzfelsspitze (`media/dungeons/upper_blackrock_spire/`, Kopfbild und acht Bosse, `data/artwork.lua`, Ausschnitte in `make_artwork.py`).

## [6.60.4.0] – 2026-10-17

### Behoben
- Rechtsklick beim Händler verkauft wieder: der geschützte Knopf aus 6.54.3.0
  wurde in 6.60.3.0 nur geleert, fing den Rechtsklick aber weiter ab. Er wird
  jetzt versteckt; ob ein Fenster offen ist, sagt zusätzlich das Fenster selbst
  (`PLAYER_INTERACTION_MANAGER_FRAME_SHOW/HIDE`, Nachprüfung nach 0,2 s).

## [6.60.3.0] – 2026-10-17

### Behoben
- Taschen: Rechtsklick beim Händler legte an statt zu verkaufen (seit 6.54.3.0 – der geschützte Knopf wirkt wie `/use`). Solange Händler, Bank, Gildenbank, Post, Handel oder Auktionshaus offen sind, ruht er (`BG.SetUseMode`, kein `type2`), der Klick geht an die Vorlage.

## [6.60.2.0] – 2026-10-17

### Behoben
- Routenplaner (`RT.WalkYards`): die Strecke zwischen festen Orten (`walkTo`) gilt nur, wenn Start und Ziel nicht näher beieinander liegen als an ihren Orten (`nearD`). Teldrassil: Start/Ziel je ~1800 von Ort 77 (Baumfuß) und 78 (Darnassus), zwischen denen nur das Portal führt – Route lief hinunter, durchs Portal und zurück. Offline nachgerechnet; das Spinnengebiet im Norden des Schattenhains hat zudem keine Verbindung im Wegenetz (Pfeil dort: Luftlinie).

## [6.60.1.0] – 2026-10-17

### Behoben
- Bücher: Knöpfe als deckende Pillen (`BP.Pill`) statt `CreateButton` (dessen Eckenrundung passt nur zu einem Untergrund); Inspector-Knopf über Block `custom`. Kurze Beschriftungen der Schwellen, Liste tiefer.
- Questpfeil: eigenes Ziel (Buch) wird gelöst, sobald der Spieler eine Quest wählt (`SUPER_TRACKING_CHANGED`-Pfad und `QH.SetFocus`).

## [6.60.0.0] – 2026-10-17

### Neu
- Artwork Stratholme: Kopfbild und 19 Begegnungen (Originale 1514×1039, Ramstein 1983×793), Ausschnitt je Bild am Kopf. Datentest prüft den Rückfall jetzt an der Oberen Schwarzfelsspitze.

## [6.59.0.0] – 2026-10-17

### Neu
- Codex-Seite „Bücher“ (`modules/books.lua`, Spalte unter Taschen, Symbol `nav_buecher` aus `make_nav_buecher.py`): Unternavigation nach Einschätzung, Stand mit Schwellen, Liste mit Questpfeil, Detailbereich mit Kartenausschnitt aus `C_Map.GetMapArtLayerTextures` (neuer Inspector-Block `custom`). Einschätzung `LB.Rate`: abgeraten, wenn das Gebiet mehr als 3 Stufen über dir beginnt (`zoneinfo`, classic); empfohlen auf deinem Kontinent nach Luftlinie. `/wc bücher`, Suche.

### Geändert
- Navigationsspalte voll (Entscheidung des Projektinhabers): Prüfung auf Luft für einen weiteren Eintrag ersetzt durch Obergrenze 14 Einträge.

## [6.58.0.0] – 2026-10-17

### Neu
- Artwork Scholomance: Kopfbild und 14 Begegnungen, Originale 1514×1039 – Ausschnitt 4:1 je Bild am Kopf.

## [6.57.0.0] – 2026-10-17

### Neu
- Bücher: Fundorte (`LB.Missing`, `LB.Nearest` über `K.ToWorld`), Kartenmarken in der Questhilfe (Art `book`, Filter `qhBooks`, Klick → Pfeil), Questpfeil mit eigenem Ziel (`QA.SetCustom`, endet bei Buch in der Tasche/abgegeben oder `QA.Skip`), Startseite: nächstes Buch mit „Pfeil zum Buch“.

## [6.56.0.0] – 2026-10-17

### Neu
- Bücher der Bibliothek (`modules/library.lua`, `data/books.lua` **erzeugt** von `import_foreverguide.py`, Art `community`): 37 Bücher mit Abgabequest, Belohnungsquests bei 10/20/25. Gezählt über `C_QuestLog.IsQuestFlaggedCompleted` je Fraktion; ohne Antwort keine Zahl. Startseite: Karte „Bibliothek“ (nur wer angefangen hat), Tooltip jedes Buches.

### Geändert
- Daten aus ForeverGuide 1.36.0 neu erzeugt (Dungeon-Journal, Berufe, Klassenquests, seltene Gegner).

## [6.55.1.0] – 2026-10-17

### Behoben
- Questhilfe, Filterleiste: Pillen deckend gemischt (Akzent auf `kachelFill`), Kappen und Mittelstück überlappten halb durchsichtig – helle Ringe an den Enden.

## [6.55.0.0] – 2026-10-17

### Geändert
- Questhilfe (Aussehen, Wunsch „viel professioneller“): Zielmarken rund (`pinDisc`-Grund, Ring in `questHue1..6` je Quest, `QH.Hue`), andere Quests bei gewählter auf 50 %; „!“/„?“ auf `halo`; Marke wächst unter der Maus. Tooltip: Art farbig, Quests mit Stufe in `GetQuestDifficultyColor`, rechts fertig/offen, Ziele aus `C_QuestLog.GetQuestObjectives` (`QH.Objectives`). Filterleiste: Pillen-Schalter, Questsymbol im Titel. Nur Verhalten von Questie (GPL), kein Code.

## [6.54.3.0] – 2026-10-17

### Behoben
- Taschen: „Verboten: UseContainerItem()“ (Zauberöl, dreimal gemeldet). Rechtsklick über `SecureActionButtonTemplate` (`type2 = "item"`, `item = "Tasche Platz"`, `BG.SecureUse`/`BG.ArmUse`, nur außerhalb des Kampfes gesetzt), Linksklick per `SetPassThroughButtons` an die Vorlage, Maus per `SetPropagateMouseMotion`. Ohne Durchreichen im Client: wie bisher.
- Fehlerfänger: Anhang (Taint-Bericht) auch bei wiederholtem Fehler.

## [6.54.2.0] – 2026-10-17

### Behoben
- Flugzeit: gelandet, sobald `UnitOnTaxi` falsch ist (im Takt geprüft) – `PLAYER_CONTROL_GAINED` kam, während der Client noch „im Flug“ meldete.
- Fehlerfänger: „tainted by '<anderes Addon>'“ gilt nicht als WeintCodex-Fehler (`ER.Ours`). Anlass: Questie-Fehler im Fenster.

## [6.54.1.0] – 2026-10-17

### Behoben
- Plaketten: „SetPoint would result in anchor family connection“ (nameplates.lua und Blizzard_NamePlateUnitFrame.lua:877) seit 6.53.0.0. `NP.PlaceCC` verankerte die `CrowdControlListFrame` an unserer Plakette, die aus dem Vorrat an eine andere Plakette des Spiels wandert – Kreis. Jetzt an der Plakette des Spiels selbst, Abstand gerechnet.

## [6.54.0.0] – 2026-10-17

### Neu
- Flugzeit (`ui/flighttimer.lua`): Ziel aus `TakeTaxiNode` + `C_TaxiMap.GetAllTaxiNodes` (slotIndex), Start = Punkt „Current“. Dauer: eigene Messung (`SavedData.flightTimes`, kontoweit) → Messung des Routenplaners → `TravelData.flights` (classic) → sonst „unbekannt“ mit Zeit seit Abflug. Mover `flighttimer`, Schalter `flightTimer` (an) auf der Komfortseite „Karte“.

## [6.53.3.0] – 2026-10-17

### Neu
- Danke: Schalter `thanksInstance` („Auch in Instanzen“, aus). Bisher in Instanzen fest aus (`TH.Where`).

## [6.53.2.0] – 2026-10-17

### Geändert
- Lehrerdaten abgeglichen mit What's Training? 11.0.0-beta20 (15 Unterschiede, danach 0): Siegel des Furors 20163 ab 26; Anspringen 5221 ab 20/2400; Schamane 17354→38, 17359→48, 1238299→40, 1238300 entfernt, neu 1325256 (58) und 1326047 (60), 36936 kostet 2200; Magier neu 1326053–55 und 1326080–82.

## [6.53.1.0] – 2026-10-16

### Behoben
- Aktionsleisten, roter Punkt: Exorzismus (879) und Heiliger Zorn (2812) nur auf Untote/Dämonen (`AB.CC_RULES`, Art `classic`).

## [6.53.0.0] – 2026-10-16

### Neu
- Plaketten: `AurasFrame.CrowdControlListFrame` (Kontrollverlust, gemessen per `/wcui fenster`) Maßstab 1,8 links neben der Plakette (`NP.PlaceCC`, Stand in `/wcui auren`).
- Plaketten: „PvP“ unter Spielern mit `UnitIsPVP` (`NP.PvPMark`, Schalter `pvpMark`, an; aktualisiert bei `UNIT_FLAGS`).

### Behoben
- `K.NameOf`: geheimer Name (Abklingspirale an Plaketten) wurde verglichen – Fehler bei `/wcui fenster`.

## [6.52.3.0] – 2026-10-16

### Behoben
- Berufe: auf deDE der eigene Name aus `data/professions.lua` statt des Zaubernamens (`C_Spell.GetSpellName(2259)` liefert „Alchimie“).

## [6.52.2.0] – 2026-10-16

### Behoben
- Totems: `GetTotemInfo` meldet auf Forever einen Platz als belegt ohne Namen und Symbol (gemessen per `/wcui fenster`: `WeintCodexTotem2` sichtbar, Symbol leer). `TT.Info` wertet das als leer.

## [6.52.1.0] – 2026-10-16

### Geändert
- Gestaltungsmodus: über den sichtbaren Anzeigen des Abklingzeitmanagers (`CD.VIEWERS`) eine graue Markierung mit Hinweis und Tooltip, Klick öffnet den Bearbeitungsmodus des Spiels (`E.AttachGame`). Anlass: Anzeigen sahen ziehbar aus, waren es aber nicht (`CD.MarkGame` am Ereignis `unlock`).

## [6.52.0.0] – 2026-10-16

### Neu
- Charakterfenster: Gegenstandsstufe an den Ausrüstungsplätzen (`ui/charilvl.lua`), aus `C_Item.GetCurrentItemLevel` am Platz, Farbe der Qualität; ohne Meldung keine Zahl. Schrift auf eigenem Kind-Rahmen, keine Felder in den Knöpfen des Spiels. Nur mit Oberfläche.

## [6.51.3.0] – 2026-10-16

### Behoben
- Totems: leerer Platz außerhalb des Kampfes `Hide()` statt nur Alpha 0 (`TT.Visible`), Symbol und Spirale geleert; vor dem Kampf (`PLAYER_REGEN_DISABLED`) stehen alle Plätze unsichtbar bereit, danach wieder versteckt.

## [6.51.2.0] – 2026-10-16

### Geändert
- Fehlerfänger: Sperre von `UseContainerItem`/`UseItem` hängt den Taint-Bericht der Taschen (`BG.TaintReport`) an den Eintrag (`ER.Extra`). Anlass: Fehlerbericht „Verboten: UseContainerItem()“ aus `ContainerFrameItemButton_OnClick`, Ursache noch nicht gefunden.

## [6.51.1.0] – 2026-10-16

### Behoben
- Erinnerungen: „Cannot anchor protected frames to regions“ (reminderpick.lua:234). Der sichere Knopf hing am Symbol der Zeile; er steht jetzt an UIParent, Lage aus `GetRect` (`RP.Place`), wie `RA.ArmClick` seit 6.48.3.0.

## [6.51.0.0] – 2026-10-16

### Neu
- Minikarte: Aufspüren, Kalender und Post als Kachel mit eigenen Zeichen (`icon_search`/`icon_calendar`/`icon_mail` aus `make_ui_media.py`), Bilder des Spiels stumm, Klick bleibt beim Spiel. Punkt im Akzent bei offener Einladung. Schalter `skinButtons` (an).

## [6.50.2.0] – 2026-10-16

### Neu
- Artwork Untere Schwarzfelsspitze: Kopfbild und 9 Begegnungen, Originale hochkant – Ausschnitt je Bild. Datentest prüft den Rückfall jetzt an Stratholme.

## [6.50.1.0] – 2026-10-16

### Neu
- Artwork Düsterbruch: Kopfbild und 19 Begegnungen; Banner und die Oger im Norden mit eigenem Ausschnitt (andere Originalmaße). Datentest prüft den Rückfall jetzt an der Unteren Schwarzfelsspitze.

## [6.50.0.0] – 2026-10-16

### Neu
- Fehlerfänger `ui/errors.lua`: eigene Lua-Fehler und blockierte Aufrufe, gezählt und gespeichert (20), Bericht zum Kopieren mit Fassung, Build, Klasse/Stufe/Gebiet und Aufrufkette; vorheriger Fehlerweg (BugSack, Spiel) bleibt. `/wcui fehler`, `/wcui fehler leeren`, Schalter `comfort.errorCatch`.

## [6.49.1.0] – 2026-10-16

### Neu
- Artwork Blackrocktiefen: Kopfbild und 22 Begegnungen (Banner y 80, Bosse y 60); Datentest prüft den Rückfall jetzt an Düsterbruch.

## [6.49.0.0] – 2026-10-16

### Neu
- Artwork für Uldaman (7 Bosse), Zul'Farrak (8), Maraudon (9) und Tempel von Atal'Hakkar (9), je Kopfbild; Ausschnitte in `make_artwork.py` (Banner y 80, Bosse y 60), Einträge in `data/artwork.lua`. Datentest prüft den Rückfall jetzt an Blackrocktiefen.

## [6.48.3.0] – 2026-10-16

### Behoben
- Profil-Import: `SH.ImportLayout(str, activate)` setzt „WeintCodex“ aktiv, wenn die Oberfläche an ist (vorher nur gespeichert; neuer Charakter blieb auf der Vorlage). Layout von vorher wird gemerkt (`PF.Remember`).
- Seltene Gegner: Zielknopf an UIParent an der Lage des Hinweises statt `SetAllPoints(toast)` – der Hinweis wurde dadurch selbst geschützt (`ADDON_ACTION_BLOCKED WeintCodexRareAlert:Hide()`).

## [6.48.2.0] – 2026-10-16

### Behoben
- Einstellungen: Suchfeld rechts mittig im Kopf, Modul-/Oberflächenschalter oben am Schließen-Knopf – vorher überlappten sie.

## [6.48.1.0] – 2026-10-16

### Behoben
- Suchfeld der Einstellungen als echte Pille (Mittelstück + runde Kappen) statt Eckmasken – auf dem Verlauf des Kopfes blieben Ecken sichtbar.

## [6.48.0.0] – 2026-10-16

### Geändert
- Einstellungsfenster runder: Eingabe und Suche als Fläche mit Radius 8/12 statt Strichrahmen, Auswahllisten Radius 8, Knöpfe Radius 8 (vorher 6), `Builder:Note` als runde Karte mit innerer Akzentpille, Auswahl der Seitenleiste mit runden Ecken.

## [6.47.0.0] – 2026-10-16

### Geändert
- Logo der Oberfläche neu, aus Zahlen gezeichnet (`.github/scripts/make_logo_mark.py` → `logo/wcui.png` → `make_logo.py`); das Wappen von 6.9.0.2 liegt als `logo/wcui_2026_09.png` daneben.

## [6.46.0.0] – 2026-10-16

### Geändert
- `WeintCodex.Spaced` sperrt nicht mehr (`WeintCodex.SPACED = false`); Eyebrow, Chips, Pfad und Version in Sans-Halbfett statt Mono.
- Schlanke Bildlaufleiste: `WeintCodex.SlimRail` – eigene Schiene und ziehbarer Griff über der stummgeschalteten Leiste des Spiels, in jeder `CreateScrollArea(…, slim)`.

## [6.45.1.0] – 2026-10-16

### Behoben
- Flugpunkt-Erinnerung: `RT.LearnHere` merkt den nächsten Flugpunkt (≤ 60) als bekannt bei `TAXIMAP_OPENED` und bei „Neue Flugroute entdeckt“ (`UI_INFO_MESSAGE`, `ERR_NEWTAXIPATH`) – bisher nur, wenn die Kennung des Clients zu unseren Daten passte.

## [6.45.0.0] – 2026-10-16

### Geändert
- Einstellungsfenster, nur Aussehen: Schalter als Pille mit rundem Knauf (Knauf hell/dunkel nach Helligkeit des Akzents), Erläuterungen in Sans 11 statt Mono 9, Abschnittsköpfe Halbfett 14 statt gesperrter Versalien, `Builder:Note` als Karte mit Akzentkante, Seitenleiste mit Zustandspunkt (Text nur bei „Neu laden“, sonst im Tooltip), Gruppenköpfe und Kopfzeile ohne Sperrung.

## [6.44.1.0] – 2026-10-16

### Behoben (vermutlich)
- Minikarte: bei offenem Bearbeitungsmodus des Spiels (`EditModeManagerFrame:IsEditModeActive`) kein `PlaceMap`/`LayoutButtons`, danach einmal neu; Nachziehen nach fremdem `SetPoint` je Takt höchstens einmal (`MM.Later`). Berichte: Gestaltungsmodus stürzt nach dem Einrichten ab, meist bei der Karte. Ursache nicht im Spiel bestätigt.

## [6.44.0.0] – 2026-10-16

### Neu
- Balkentexturen: `K.BAR_STYLES` mit sieben eigenen Texturen (`media/ui/bar_*.tga`), Auswahl mit Vorschau (`item.texture` in Auswahllisten); gilt für alle Balken.

### Geändert
- Glanz: Einstellungen unter Allgemein (`general`) statt Komfort; einmalige Übernahme (`migrated.glanzGeneral`).

## [6.43.0.0] – 2026-10-16

### Neu
- Glanz (`ui/glanz.lua`, Seite `ui/glanzpage.lua`): Schimmer, Gleiten und Schadensspur für Einheitenrahmen, Gruppenrahmen, Schadensanzeige, Zauberleiste (nur Schimmer) und Erfahrungsbalken. Standard aus; je Bereich und Wirkung schaltbar, Stärke/Ruhe/Dauer einstellbar. Keine Rechnung mit Werten (geheim möglich), kein Lua je Bild.

## [6.42.0.0] – 2026-10-16

### Neu
- Profil: Aktionsleisten an/aus (`GetActionBarToggles`) als `profile.bars` – gemerkt beim Ausloggen und Export, beim Import als eigener Haken („Aktionsleisten (n zusätzliche an)“) und sofort gesetzt (`SetActionBarToggles`, nie im Kampf). Ein Charakter bis Stufe 5, der das Profil zum ersten Mal nutzt, bekommt die Leisten beim Einloggen; ältere Charaktere werden nur vermerkt (`chars[..].barsFrom`).

## [6.41.9.0] – 2026-10-16

### Behoben
- Minikarte: Knöpfe der Spalte mittig auf einer Achse (`MM.AXIS` = 22) statt bündig an der Karte – der Kalender des neuen Builds stand versetzt.

### Geändert
- Plaketten: „Neu bauen“, „NPC erkennen“, „Lösen“ einzeln gemessen (Erscheinen noch ~30 KB je Aufruf, Einrichten 0).

## [6.41.8.0] – 2026-10-16

### Geändert
- Willkommens-Assistent: „Danke für Buffs“ (`comfort.thanks`) als Eintrag in `WL.HELPERS`, Gruppe „handel“ – es flüstert Fremde an, darum gefragt statt still an.

## [6.41.7.0] – 2026-10-16

### Geändert
- Danke für Buffs (`comfort.thanks`) ab Werk an (Wunsch des Spielers); wer es selbst ausgeschaltet hat, behält aus.

## [6.41.6.0] – 2026-10-16

### Geändert
- Questdatenbank neu eingelesen (Stand 16.10.): 402 Einträge neu, 11 weg; Ladetest-Stichprobe Silberblatt (765) statt Quellwasser (159, kein Questgegenstand mehr).
- Dungeon-Journal abgeglichen mit „Dungeon Journal“ 1.6.3: 20 Quests (Dalaran, Excavation Site, Gnomeregan, Kloster, Paladin 1806), 168 Gegenstände, `J.HAND_ENTRANCES`, 15 Orte. Erfahrung (andere Maßstäbe) und Gegenstände ohne Nummer bewusst nicht übernommen.
- ForeverGuide 1.35.1, Leatrix Maps 1.60.23, What's Training beta19, Shortest Path Forever 1.15.0 geprüft: inhaltlich unverändert.

### Behoben
- Glitzern: `SoftTargetNameplateInteract` bei `PLAYER_REGEN_DISABLED` zu – sonst Plakette mit 0 % an getöteten Gegnern (wie ForeverLootSparkles 1.2.1).

## [6.41.5.0] – 2026-10-15

### Behoben
- Plaketten: `Layout` beim Erscheinen nur, wenn `NP.layoutGen` (steigt mit
  `Resolve`) oder Freund/Feind sich geändert hat (gemessen: „Erscheinen“
  159 KB/s bei 2 Aufrufen/s). Schritte einzeln gemessen: Einrichten,
  Zauber/Auren verbinden, Spiel ausblenden, Werte.

## [6.41.4.0] – 2026-10-15

### Geändert
- Plaketten: `Attach`, Questziele, `UNIT_HEALTH`, Bedrohung einzeln über
  `K.Measured` (Beta-Messung: „Plaketten 45,8 KB/s bei 4 Aufrufen/s“, Quelle
  offen). `K.ProfileReport` zeigt 12 statt 8 Teile.
- `ui/auctionshare.lua`: Treiber per `C_Timer.NewTicker(AS.TICK)` statt
  `OnUpdate` in jedem Bild (gemessen 142 Aufrufe/s).

## [6.41.3.0] – 2026-10-15

### Geändert
- Ringe: Farbe je Ring (`ring.color`, `RG.COLORS`, `ringNeonA2..6`/`B2..6`,
  Vorgabe je Inhalt `RG.PRESET_COLOR`, `RG.Paint`). Öffnen in der
  Bildschirmmitte (`ringCenter`, an ab Werk; Schnipsel `$parent`), Raster
  der Felder dann über den ganzen Bildschirm (`RG.LayoutZones`).
- Geländekarte: `data/nav/*` mit den rohen zlib-Bytes als Lua-Zeichenkette
  (`bin = true`, Steuerzeichen als `\ddd`) statt Base64 – gemessen 17,5 → 14,6 MB
  für alle Daten. `.gitattributes`: `data/nav/*.lua -diff -text`.

## [6.41.2.0] – 2026-10-15

### Behoben
- Danke, Segen: „Deine Bubble ein Lebensstil“ statt „Blase“; `TH.FIXES`
  berichtigt den Satz auch in schon gespeicherten eigenen Listen.

## [6.41.1.0] – 2026-10-15

### Geändert
- Danke-Seite: Spruchliste blättert (`edit.top`, Mausrad, ▲/▼, „x–y von n“);
  ein neuer Spruch wird sichtbar; Sortenwechsel beginnt oben.

## [6.41.0.0] – 2026-10-15

### Geändert
- Ringe: Wahl über ein Raster unsichtbarer Felder (`RG.ZONES`², je Feld `zx/zy`)
  statt `GetMousePosition` im Schnipsel (Beta-Test: nur auf dem Symbol).
  Öffnen als Schnipsel `open`: Bedingungen je Platz (`cond`,
  `SecureCmdOptionParse`), sichtbare Plätze neu im Kreis (Richtungen je Anzahl
  vorberechnet `u<n>_<i>x/y`). Abklingzeiten und Anzahl beim Öffnen
  (`RG.Refresh`). Aussehen: Neonband `ringNeonA/B`, Kern `ringCore`, runde
  Symbole, Puls, Zeiger. Editor: Eintrag wählen, Bedingung aus Liste oder Text.
- `RG.List`/`TH.OwnLines`/`TH.SetWords`: nach `K.Set` die gespeicherte Tabelle
  holen (`K.Set` kopiert) – Änderungen der ersten Sitzung gingen verloren.
- Danke: eigene Komfortseite „Danke“ – Sorten (`TH.KINDS`), Erkennungswörter
  (`thanksWords`), Sprüche (`thanksLines`), Wartezeit `thanksDelay`, Anteil
  allgemeiner Sprüche `thanksMix`.

## [6.40.1.0] – 2026-10-15

### Behoben
- Geländekarte: `data/nav/*` jetzt mit `floor` (vollständig) und `height`
  (`import_nav.py`, +7,8 MB). `NV.Surf` dekodiert je Abschnitt die Ebenen und
  ihre Übergänge (Schritte zur Fläche nächster Höhe, ausdrückliche
  Übergänge, Umkehrung zur Grundfläche); `NV.Grid` sucht über alle Flächen,
  Start und Ziel von allen Flächen der Zelle (Höhe des Spielers unbekannt).
- `NV.Anchor`: Start/Ziel nur an Flächen, von denen ein Eingang erreichbar
  ist (Beta-Test Shadowglen: Tasche aus sieben Zellen → Umweg über den
  Kartenrand). Ausdrücklich offene Schrägen (Schalter 4/8) beachtet.
- Linie: Kanten über die Abschnittsgrenze über `NV.Bridge` gezeichnet,
  Kanten zu Ebenen über die Ebenen; Weg beginnt am Spieler, endet am Ziel.

## [6.40.0.0] – 2026-10-15

### Hinzugefügt
- `ui/rings.lua` (Komfort, Seite „Ringe“, `rings`/`ringList`/`ringScale`):
  Ringmenüs nach dem Verhalten von OPie („All rights reserved“ – kein Code,
  keine Bilder). Ring = `SecureHandlerBaseTemplate`, Plätze =
  `SecureActionButtonTemplate`, Taste = `SetOverrideBindingClick` auf einen
  Auslöser mit umhülltem `OnClick`: Drücken zeigt den Ring am Mauszeiger
  (`$cursor`), Loslassen wählt (Symbol unter der Maus, sonst größtes
  Skalarprodukt mit der Richtung je Platz – keine Winkel im Schnipsel) und
  benutzt. Modus „Klicken“. Feste Ringe: Reittiere (`C_MountJournal`, sonst
  Reittier-Gegenstände), Reisen und Berufe (IDs `classic`, nur gelernt),
  Markierungen (`/tm`). Umwandeln in eigene Ringe; Eintrag per Ziehen
  (`GetCursorInfo`) oder Eintippen. Inhalte nur außerhalb des Kampfes.

## [6.39.0.0] – 2026-10-15

### Hinzugefügt
- `ui/reminderpick.lua` (Erinnerungen, `clickPick`): Erinnerungen mit `pick`
  (Waffe: Gift/Öl/Wetzstein/Gewichtsstein nach Name und Klasse 0, `R.BagItems`;
  Buff-Essen; Elixier) als sichere Makro-Knöpfe auf UIParent; mehrere Sorten
  als Ring um den Mauszeiger (Verhalten nach OPie, „All rights reserved“ –
  kein Code). Links `/use 16`, rechts `/use 17`. Mit `PLAYER_REGEN_DISABLED`
  weg, nie im Kampf.
- `ui/spellinfo.lua` (Komfort, `spellEfficiency`): Zeile im Zauber-Tooltip –
  Menge aus dem Tooltiptext, Mana aus `GetSpellPowerCost`, Zeit aus
  `castTime` (mind. 1,5 s); nichts Geratenes.
- `ui/thanks.lua` (Komfort, `thanks`, ab Werk aus): Dank-Flüstern an Fremde
  für Buffs ≥ 60 s, außerhalb von Gruppe/Instanz/Kampf, nur mit bekannter
  `sourceUnit`; 15 min je Spieler, 20 s gesamt. Sperre gemessen →
  `thanksBlocked`, ab dann über die Chatzeile.

## [6.38.3.0] – 2026-10-15

### Behoben
- `ui/merchantsize.lua`: seit 6.38.2.0 verborgene leere Plätze zeigte das
  Spiel beim Zurückblättern nie wieder (es ruft für sie kein `Show`) –
  `MS.Layout` zeigt die Plätze bis zur letzten Ware jetzt selbst.

## [6.38.2.0] – 2026-10-15

### Behoben
- `ui/merchantsize.lua`: leere Plätze hinter der letzten Ware der Seite
  verborgen; Abstand nie enger als Platz + `MS.GAP`; Rückkauf-Platz (im Spiel
  an Ware 10 verankert) in den Fuß gezwungen, wenn er beim Messen darüber lag.

## [6.38.1.0] – 2026-10-15

### Hinzugefügt
- `ui/swingskin.lua` (Einheitenrahmen, `swingSkin`): Schwungtimer des Clients
  über seine Beschriftung (`INVTYPE_WEAPONMAINHAND` …) gefunden – Name
  unbekannt, nimmt keine Maus an; gesucht bei Kampf-/Angriffsbeginn, höchstens
  alle 10 s, bis drei gefunden. Textur, Grund, Rand, Schrift; Zierrahmen
  unsichtbar. Selbstprüfung „Schwungtimer“.
- `/wcui fenster <Name oder Text>` (`K.FindFrame`).

## [6.38.0.0] – 2026-10-15

### Hinzugefügt
- `ui/merchantsize.lua` (Komfort, `vendorGrow`, an ab Werk): `MerchantFrame`
  am Griff größer ziehen; `MERCHANT_ITEMS_PER_PAGE` nach Größe, fehlende
  `MerchantItemN` aus `MerchantItemTemplate` (höchstens 60), Raster nach den
  beim ersten Öffnen gemessenen Abständen; Rückkauf-Platz und Blättern an
  ihrer Ecke gehalten. Größe in `vendorW`/`vendorH`. Verhalten nach Extended
  Vendor Forever (ohne Lizenz) – kein Code übernommen. `ui/merchant.lua`:
  Fläche über das ganze Raster. Selbstprüfung „Händler“.

## [6.37.1.0] – 2026-10-15

### Behoben
- Geländekarte (`ui/navmesh.lua`): `GridChain` behielt jede vierte Zelle, die
  Linie dazwischen schnitt Ecken durch Wände (Beta-Test Ironforge). Jetzt
  Glätten über Sicht im Gitter (`NV.Sees`: Wände, gesperrte Zellen, Wasser),
  höchstens `NV.PULL` Zellen weit. `NV.Steer` zeigt nie über eine Ecke hinweg
  (erst `NV.CORNER` davor um sie herum). Prüfung mit Wand und Lücke.

## [6.37.0.1] – 2026-10-15

### Behoben
- Questhilfe: Schleife `SetAbsMonth` → `CALENDAR_UPDATE_EVENT_LIST` →
  `Refresh` → `SetAbsMonth` (gemessen 36 MB/s, 298 ms/s). Monat nur stellen,
  wenn der Kalender einen anderen zeigt; Kalender-Ereignis rechnet nur bei
  geänderten Festen neu; `Refresh` liest den Kalender nicht mehr.

## [6.37.0.0] – 2026-10-15

### Hinzugefügt
- `data/questevents.lua` (Art `classic`): Festquests je Fest, nur Kennungen,
  die im Bestand stehen. Questhilfe: `qhEvents` (Leiste „Feste“), `qhEventsAll`;
  laufende Feste aus `C_Calendar` (heutige Feiertage, `QH.ReadCalendar`);
  ohne Kalender gilt keines als laufend. Tooltip nennt das Fest.

### Behoben
- Buff-Stil startete nicht (hing am Einschalten der Minikarte): eigene
  Ereignisse `PLAYER_LOGIN`/`PLAYER_ENTERING_WORLD`; Zeile in `/wcui prüfen`.

## [6.36.0.0] – 2026-10-15

### Hinzugefügt
- `ui/buffskin.lua`: Buff-/Debuff-/Waffenknöpfe des Spiels gestaltet
  (Schalter `buffSkin` bei der Minikarte): TexCoord-Zuschnitt, eigener Rand
  in Debuff-Farbe (vom Rand des Spiels gelesen), Restzeit/Stapel in eigener
  Schrift. Neue Clients (`AuraContainer`) und alte (`BuffButtonN`).

## [6.35.3.2] – 2026-10-15

### Behoben
- `ui/navmesh.lua`: Ergebnisse je Ziel gemerkt (`NV.MEMO` 6, auch
  Fehlschläge), laufende Suche erst nach `NV.MIN_RUN` 3 s ersetzt,
  `NV.MAX_EXPAND` 30000, Zähler `NV.stats` in `/wcui pfeil`. Gemessen vorher:
  „Geländekarte“ 45 Aufrufe/s über 30 s, 260 KB/s.

## [6.35.3.1] – 2026-10-15

### Behoben
- `ui/navmesh.lua`: Wegenetz und Gitter getrennt gecacht (`NV.CACHE` 600
  Netze, `NV.CELLS` 32 Gitter, je LRU); Gitter erst bei Bedarf (`NV.Cells`).
  Gemessen vorher: „Geländekarte“ 4,4 MB/s, Suche lief ohne Ende.
- Glitzern: weiches Ziel auch über `UnitGUID` (`SP.HasSoft`) – `UnitExists`
  ist bei Objekten leer; `/wcui prüfen` nennt die Werte der Zielerfassung.

## [6.35.3.0] – 2026-10-15

### Geändert
- Spielmenü: Eintrag farbig (`brandWeint`, `brandCodex`, `brandUI` in
  `core/ui.lua`, bewusst nicht das Akzent-Violett) und per `layoutIndex`
  direkt hinter dem Bearbeitungsmodus (`O.PlaceGameMenuButton`).

## [6.35.2.0] – 2026-10-15

### Geändert
- `ui/navmesh.lua`: feste Arbeitstabellen für Start-/Zielgitter, Kosten,
  Herkunft und Haufen (vorher je Suche neu, Gitter kopiert); Cache verdrängt
  den am längsten ungenutzten Abschnitt (`NV.Evict`) statt alles zu leeren,
  `NV.CACHE` 48; Verfeinern über eigene Tabelle (`scratchR`, überschrieb vorher
  das Startgitter mitten in der Kette); Pumpe gemessen („Geländekarte“).
- Kompass: Entfernungstext nur bei neuer Zahl, gemessen („Kompass“).
- Glitzern: `SP.PlateFor` sucht die Plakette des weichen Ziels auch über
  `GetNamePlates` + `UnitIsUnit`; `/wcui prüfen` nennt, wie sie gefunden wurde.

## [6.35.1.0] – 2026-10-15

### Geändert
- `ui/layout.lua`: Standardplätze oben Mitte nach Höhen gestaffelt (Kompass
  -106, Haltbarkeit -160, Erinnerungen -186, Markieren -255, Seltene -340,
  Kampfhinweis Mitte +110). Gespeicherte Plätze bleiben.
- Gestaltungsmodus: Leiste ziehbar (`positions.designbar`, `E.BarPos`).
- Testmodus: Band aus, solange der Gestaltungsmodus offen ist (`T.SyncBanner`).

### Hinzugefügt
- Spielmenü: Eintrag „WeintCodex UI“ über `GameMenuFrame:AddButton` nach
  `InitButtons` (`O.HookGameMenu`).

## [6.35.0.0] – 2026-10-15

### Hinzugefügt
- `ui/compass.lua`: linearer Kompass zum Questpfeil (Einstellung `compass`
  off/both/only, `compassScale`, Mover `compass`). Striche alle 15°, N/W/S/O,
  Ausblenden zu den Enden, weiches Nachdrehen; Zeichen für Ziel, nächsten Halt
  und Punkt voraus mit Entfernung, Verdecken nach Rang. Daten aus `QA.cmp`.
  Verhalten nach Shortest Path Forever, eigener Code (Vorbild ist GPL).

## [6.34.0.0] – 2026-10-14

### Hinzugefügt
- Chat, Seite „Infozeile“: `infoPlace` (chat/minimap) und je Wert ein Schalter
  (`infoClock`, `infoMoney`, `infoCoords`, `infoGuild`, `infoBags`, `infoDur`,
  `infoFps`, `infoMs`). Neue Werte Koordinaten (`CH.Coords`) und Gilde online
  (`CH.GuildOnline`). Felder fließen und brechen um (`CH.FlowInfo`). Unter der
  Minikarte keine Kopplung an die Eingabezeile und keine Klemmränder dafür.

## [6.33.7.1] – 2026-10-14

### Geändert
- Plaketten: `NP.DrawCombo` auch für die Vorschau (3 von 5); Reihe unter der
  Bedrohungsleiste; `NP.ComboSpace` schiebt den Zauberbalken darunter.

## [6.33.7.0] – 2026-10-14

### Hinzugefügt
- Plaketten, Seite „Kombopunkte“: `comboMode` (steps/pips/single),
  `comboColor1..5` (Standard `GameColors.combo1..5`), `comboColor`,
  `comboHeight`, `comboGap`, `comboSide`, `comboOffset`, `comboEmpty`.
  „steps“ braucht den Stand als Zahl; geheim → wie „pips“.

## [6.33.6.0] – 2026-10-14

### Hinzugefügt
- Plaketten: Kombopunkte unter der Plakette des Ziels (`NP.UpdateCombo`,
  Schalter `comboPoints`). Klasse/Gestalt und Stand aus dem Zielrahmen
  (`UF.UsesCombo`, `UF.ComboPoints`); Segmente als Balken i-1..i, geheime
  Werte werden nur weitergereicht.

## [6.33.5.0] – 2026-10-14

### Behoben
- Chat bei `bgAlpha` 0: Schatten (`d.shadow`) und die Grundflächen des
  Spiels als Felder des Fensters (`CH.GAME_BG`) ebenfalls aus.
- Mikromenü/Taschenleiste: Ziehen im Bearbeitungsmodus des Spiels wird
  übernommen (`OnDragStart`/`OnDragStop` gehakt, `AB.Adopt` speichert die
  linke untere Ecke); während des Ziehens setzt `AB.HoldPlace` nichts zurück.

## [6.33.4.0] – 2026-10-14

### Behoben
- Chat: bei `bgAlpha` 0 auch Reiterzeile, Linie, Rand und Kachel der
  Infozeile aus.
- Chat: nach dem ersten eigenen `SetClampRectInsets` einmal je Fenster den
  gespeicherten Platz neu setzen lassen (`ApplySystemAnchor` bzw.
  `FCF_RestorePositionAndDimensions`) – das Spiel klemmte beim Laden mit
  seinen eigenen Rändern nach innen.
- Mikromenü/Taschenleiste: `AB.HoldPlace` – jedes fremde `SetPoint`
  wird mit dem eigenen Platz beantwortet (nicht beim Ziehen, nicht im
  Kampf), `ignoreFramePositionManager` gesetzt.

### Hinzugefügt
- Erinnerungen: Art „Zauberöl auf der Waffe“ (`weapon` + `oil`). Regeln ohne
  Klasse mit/ohne `oil` gelten nur, wo die Klasse genau diese vorschlägt.

## [6.33.3.0] – 2026-10-14

### Hinzugefügt
- Erinnerungen: Regel `weapon` mit `oil = true` als Vorschlag für Magier,
  Priester, Hexenmeister, Druide, Paladin (`R.OIL_CLASSES`). Meldet nur,
  wenn die Waffe keine Verzauberung trägt **und** ein Öl aus `R.OILS`
  (Zauber-/Manaöle, Item-IDs aus Classic, Art `classic`) in der Tasche
  liegt; Text „<Öl> auftragen“ mit Symbol. Bestehende Regellisten bekommen
  den Vorschlag über „Für meine Klasse“.

## [6.33.2.0] – 2026-10-14

### Geändert
- Weltkarte: Ebene der Route über `ME.BaseLevel` (über Erkundetem und
  `ui/mapreveal.lua`), knapp unter den eigenen Kartensymbolen.
- Aktionsleisten: `AB.SkinMicro` (Schalter `microSkin`, Erweitert) blendet
  `MicroMenu.BackgroundArt/BorderArt`, je Knopf `Background`/`Shadow` aus,
  Kachel dahinter; `AB.HideArt` nimmt der Taschenleiste `BorderArt` und die
  Trenner (`TopEdge/BottomEdge/Center`); `KeyRingButton` wird mitgestaltet.

## [6.33.1.0] – 2026-10-14

### Geändert
- `MP.Curve`: Biegung folgt der Richtung (links→rechts steigend nach oben,
  fallend nach unten) statt immer zur selben Seite.
- Route nicht auf der Weltkarte (`MP.IsWorld`, mapType ≤ 1); Linien und
  Anleger bleiben dort.

## [6.33.0.0] – 2026-10-14

### Hinzugefügt
- Weltkarte (`ui/maproute.lua`): Schiffs-/Zeppelinlinien und die Route darüber
  als quadratische Bezierkurve (`MP.Curve`, Scheitel 16 % der Strecke, Seite
  nur von den Endpunkten abhängig). Anleger als Punkte (`MP.Pin`) mit
  Tooltip je Linie: Ziel (Gebietsname vom Client), „liegt an · fährt in“ bzw.
  „kommt in · fährt in“ aus dem gemessenen/geteilten Takt, sonst „noch nicht
  gemessen“; Alter der Messung. Gestrichelte Linien entfallen.
- Artwork: Razorfen Downs (Kopf + sechs Bosse) und Drowned City (Kopf +
  Zul'Alai). Die übrigen sechs gelieferten Bilder der Drowned City zeigen
  Bosse, die nicht im Bestand stehen – nicht eingebaut (Herkunftsregel).
  Bossbilder 512x128, Köpfe 1024x256, BLP2/DXT1 ohne Mipmaps (≈0,5 MB).

## [6.32.6.0] – 2026-10-14

### Geändert
- `RT.Anchor`: eine Linie ohne eigenen Takt übernimmt den einer Geschwister-
  linie mit gleichem Umlauf (`RT.OwnAnchor` für den eigenen). Grund: alle
  Bahnen laufen ab dem Serverstart (Fahrplanmodell des Bestands, cmangos),
  die Fahrpläne im Bestand sind gegeneinander schon versetzt. Im Spiel
  bestätigt (Beta-Test): zweiter Zug kam an, der gemessene fuhr laut Plan
  85 s später – der Pfeil zeigte „Abfahrt in 1:25“. Der schlechteste Fall
  für Geschwister aus 6.32.5.0 entfällt; längste Wartezeit an der Tiefenbahn
  ~75 statt ~143 s.

## [6.32.5.0] – 2026-10-14

### Behoben
- Tiefenbahn „Fahrplan unbekannt“ trotz gemessenem Takt: zwei Züge fahren
  über dieselben Anleger; der ungemessene rechnete mit dem halben Umlauf und
  schlug die echte, längere Wartezeit des gemessenen. Linien gleicher Art
  über dieselben Anleger sind jetzt Geschwister (`route.siblings`); ist eines
  gemessen, rechnet das ungemessene mit einem ganzen Umlauf.
- Abfahrt fehlte, wenn vor der Bahn noch das Portal in die Tiefenbahn lag:
  `RT.BuildNext` schaut bis zur ersten Fahrt mit Fahrplan voraus.

## [6.32.4.0] – 2026-10-14

### Behoben
- Tiefenbahn (Karte 369, keine Karte des Spiels): „Position unbekannt“. Neu
  `K.RAW_WORLD`/`K.PlayerWorldRaw` – nur dort gilt UnitPosition ohne Abgleich
  mit der Karte; der Pfeil nimmt das zuletzt gefundene Ziel, der Planer
  misst dort Takte (vorher nie, deshalb „0 Fahrpläne“).
- Weltkarte: die Route begann am Ort der Planung und wurde nur bei neuer Route
  neu gelegt. Jetzt ab dem eigenen Ort, neu gelegt nach 6 Einheiten Bewegung,
  der Laufweg ab dem Stück, auf dem man steht; umgerechnet wird der Weg
  einmal je Karte.
- Geländekarte: zwischen zwei Eingängen im selben Abschnitt verband die Linie
  gerade; jetzt A* über die Zellen der Grundfläche (`NV.Grid` mit Ziel).
  Rotkammgebirge → Gnomeregan: 314 statt 55 Punkte, gleiche Länge.

## [6.32.3.0] – 2026-10-14

### Geändert
- Route auf Welt- und Minikarte in Gelb (`routeYellow`) statt der
  Klassenfarbe, auf der Weltkarte immer mit dunkler Kontur darunter
  (`routeOutline`, 3 px breiter, eigene Unterebene). Automatisch Türkis
  (`routeAlt`) auf Karten bis zur Art „Kontinent“ (Welt, Kontinent – dort ist
  der Grund durchgehend gelb-orange). Einstellung `routeColor`:
  `auto`/`yellow`/`alt`. Die Farbe der Karte an einer Stelle nennt der Client
  nicht; deshalb Kontur plus Art der Karte, keine Farbmessung.

## [6.32.2.0] – 2026-10-14

### Behoben
- Weltkarte: Linien wurden mit der Größe der eigenen Ebene platziert, die
  direkt nach dem Anlegen 0 ist – die Route lag unsichtbar in der Ecke und
  wurde im Stand nie neu gezeichnet. Jetzt mit der Größe der Karte.
- Schiffslinien: statt der Bahn (Anlegemanöver, „Kringel“) gestrichelt von
  Anleger zu Anleger; über Kontinente auf der Weltkarte ganz durch, auf der
  Kontinentkarte bis zum Wechselpunkt der Fahrt (`MP.Connect`).
- Höhenunterschied: gerechnet gegen den Punkt 30 Einheiten voraus auf dem
  Laufweg statt gegen das Ziel (414 m bei 570 m Weg). Jetzt Luftlinie zum Ziel.
- Pfeil fand den Einstieg nicht, wenn der Laufweg über Zwischenpunkte führte
  (Sturmwind → Tiefenbahn); jetzt die erste Etappe, die nicht Laufen ist.
  Tiefenbahn heißt „Tiefenbahn nehmen“.

### Hinzugefügt
- Erinnerung an unbekannte Flugpunkte der eigenen Fraktion im Umkreis von
  80 Einheiten (`taxiReminder`, ab Werk an): Bildschirmmitte, Chat, Ton;
  einmal je Flugpunkt und Sitzung, nie im Kampf oder Flug.
- `/wcui pfeil` nennt einen Fehler beim letzten Planen.

### Speicher
- Geländekarte: Gitter je Abschnitt als Zeichenkette (4,5 KB statt rund
  140 KB in zwei Tabellen), höchstens 32 Abschnitte entpackt.
- Planer: keine Funktionen, Knotenabbilder und „a>b“-Texte je Plan mehr;
  Teleport-Einträge und reine Laufroute wiederverwendet (8,4 → 2,8 KB je Plan
  mit Umweg, 6,5 → 0 KB ohne).
- Pfeil: Texte (Entfernung, Ankunft, Titel, Routenzeile) und der nächste
  Wegpunkt nur neu gebaut, wenn sich die angezeigte Zahl ändert.

## [6.32.1.0] – 2026-10-14

### Hinzugefügt
- Weltkarte (`ui/maproute.lua`): Route des Questpfeils (Laufweg aus der
  Geländekarte, sonst gerade; Flug von Knoten zu Knoten; Schiff/Zeppelin/Bahn
  auf der Bahn ihrer Fahrt zwischen Abfahrt und Ankunft) und alle Linien der
  eigenen Fraktion (`mapRoute`, `mapLines`, ab Werk an). Eigene Ebene mit
  `CreateLine`, neu gezeichnet nur bei neuer Karte, Route oder Weg.
- Planer: jede Etappe kennt ihren Ausgangspunkt, die Route Start und Ziel.

### Behoben
- Weltkarte: das harte Rechteck blieb (6.32.0.0 traf die falsche Ursache).
  Es war ein erkundetes Gebiet des Spiels, letztes Stück 256 × 43, unter der
  Mindestfläche der Maske (128 × 128). In den Ebenen der Karte genügt jetzt
  eine Seite ab 128 (`W.MAP_TILE_SIDE`); Marken bleiben unmaskiert.

### Nicht gebaut
- Höhendaten der Geländekarte: der Client nennt auf Forever keine eigene Höhe
  (`/wcui pfeil`: „Höhe 0.0“). Ohne sie lässt sich keine Ebene wählen; 7,5 MB
  Daten ohne Wirkung.

## [6.32.0.0] – 2026-10-14

### Hinzugefügt
- Geländekarte für den Questpfeil (`ui/navmesh.lua`, Daten `data/nav/*.lua`
  **erzeugt** von `.github/scripts/import_nav.py` aus den Geländedaten von
  Shortest Path Forever – nur Daten, Art `beta`; Wegenetz und Gitter
  unverändert gepackt, je Ebene nur die Zelle, ohne Höhen: 5,2 MB). Suche:
  Dijkstra über die Zellen im Abschnitt von Start und Ziel, A* über die
  Eingänge dazwischen, in einer Coroutine mit 2 ms je Bild, nie im Kampf neu.
  Pfeil zeigt 30 Einheiten voraus auf den Weg, Entfernung = Rest des Weges,
  Minikarte zeichnet den Weg (`terrain`, ab Werk an).
- Abfahrtszeiten teilen (`shareTimes`, ab Werk an; Prefix `WCRT`, Gilde und
  Gruppe, höchstens eine Nachricht je Sekunde; „A:Linie:Takt:Zeit“, „Q“
  fragt). Empfangen nur jüngere Takte, nie vom eigenen Namen, nie aus dem
  Flüstern.
- Ruhestein: Lage wird gemessen, wenn man im Bindeort rastet (`IsResting`,
  Gebietsname = `GetBindLocation`); bis dahin der Flugpunkt, dessen Name mit
  dem Bindeort beginnt. Der Zauber des Ruhesteins kommt vom Client
  (`GetItemSpell`), nicht nur 8690; eine Messung nach dem Ruhestein wartet bis
  zu 60 s auf die Lage (vorher ging sie im Ladebildschirm verloren).

### Behoben
- Weltkarte: Kacheln von „Karte aufdecken“, die nach dem Maskieren entstanden,
  lagen ohne weichen Rand hart und hell über der Karte (Rotkammgebirge unten
  rechts). `W.MaskMapLayer` maskiert sie beim Zeichnen.

## [6.31.2.0] – 2026-10-14

### Geändert
- Routenplaner (`ui/route.lua`) neu auf `data/travel.lua`, **erzeugt** von
  `.github/scripts/import_travel.py` aus den Datendateien von Shortest Path
  Forever (nur gelesen, nie ausgeführt; Herkunft dort: wago.tools DB2
  1.60.1.70338, cmangos classic-db, InFlight/MIT). Flugpunkte mit Kennung
  (Abgleich mit `C_TaxiMap.GetAllTaxiNodes` über `nodeID` statt Lage),
  Flugzeit je Strecke, Fahrpläne (Umlauf, Halte, Bahn), Portale, Teleports,
  Inseln, vorberechnete Laufstrecken zwischen festen Orten. Spieler/Ziel:
  Luftlinie, mindestens echte Strecke ab dem nächsten festen Ort minus dessen
  Abstand (`RT.NEAR`).
- Gespeichert in `WeintCodex_SavedData.route` (je Charakter: Flugpunkte,
  Namen, gemessene Flugzeiten, Ruhesteinort; je Realm: gemessene Takte).

### Hinzugefügt
- Ruhestein (nur mit ≥ 120 s Gewinn) und Teleports (bekannt, Reagenzien,
  Abklingzeit) als erste Etappe. Ort des Ruhesteins aus `HEARTHSTONE_BOUND`
  oder der Ankunft danach; gilt nur, solange `GetBindLocation` gleich bleibt.
- Abfahrtszeiten: Mitfahren misst die Lage auf der Bahn (Richtung, Tempo,
  ≤ 25 Einheiten), fünf übereinstimmende Proben ergeben den Takt, sechs
  Stunden gültig. Ohne Messung halber Umlauf und „Fahrplan unbekannt“.
- Minikarte: gepunktete gerade Linie zum nächsten Wegpunkt.
- Hinweis „Flugpunkte unbekannt – öffne beim Flugmeister die Flugkarte“.
- Prüflauf: Rotkammgebirge → Gnomeregan landet mit dem echten Bestand in
  Eisenschmiede.

## [6.31.1.0] – 2026-10-14

### Geändert
- Questpfeil: **eigener Routenplaner** (`ui/route.lua`) statt der Anbindung an
  Shortest Path Forever – kein zusätzliches Addon mehr. Die Einstellungen
  `route`/`routeArrow` und `## OptionalDeps` sind entfernt; neu ist
  `routePlan` (ab Werk an).
- Graph aus `data/mapmarks.lua` (Flugmeister mit Fraktion, Schiffe,
  Zeppeline, Tiefenbahn, Portale – Lagen aus Classic, auf Forever
  ungeprüft), Dijkstra über Start, Ziel und alle Knoten. Laufen als
  Luftlinie mit `GetUnitSpeed`; Flug nur zwischen Flugpunkten, die der Client
  beim Öffnen einer Flugkarte als bekannt meldet (`C_TaxiMap.GetAllTaxiNodes`,
  je Charakter gespeichert); Flugzeit gemessen (Start bis Landung) oder
  geschätzt aus der Luftlinie; Schiffe & Co. mit fester Annahme je Art. Ein
  Umweg nur ab 30 s Gewinn. Der Pfeil zeigt auf den nächsten Wegpunkt, darunter
  „Route ca. …“ und die nächste Etappe; „Im Flug“ während des Flugs.
  `/wcui pfeil` nennt Knoten, bekannte Flugpunkte und gemessene Zeiten.

## [6.31.0.0] – 2026-10-14

### Hinzugefügt
- Questpfeil: Anbindung an das Addon **Shortest Path Forever** über dessen
  öffentliche Schnittstelle `ShortestPathForever.API` (version 1) – kein Code
  daraus übernommen (GPL-3.0). Neue Einstellung „Routenplaner“ (`route`:
  `guide`/`info`/`off`, ab Werk `guide`) und „Eigenen Pfeil zusätzlich“
  (`routeArrow`, ab Werk aus). Bei `guide` übergibt der Pfeil sein Ziel per
  `API.Navigate` (Besitzer „WeintCodex“), Shortest Path führt mit eigenem
  Pfeil; der Questpfeil zeigt Reisezeit und erste Etappe aus
  `API.EstimateDetail`, auch bei „Anderer Kontinent“. Eine Reise des Spielers
  wird nie ersetzt, eine abgebrochene für dasselbe Ziel nicht neu gestartet,
  die Leiche bleibt beim Pfeil. Ohne das Addon ändert sich nichts.
- `WeintCodex.toc`: `## OptionalDeps: ShortestPathForever`.

## [6.30.55.7] – 2026-10-13

### Hinzugefügt
- Messenger: Schalter „Nach dem Senden weiterschreiben“ (`msgStayTyping`, ab
  Werk aus, nur mit „Direkt aus dem Fenster senden“). An: das Feld bleibt nach
  dem Senden aktiv. Enter auf leerem Feld gibt die Tastatur in jedem Fall frei.

## [6.30.55.6] – 2026-10-13

### Geändert
- Messenger („direkt senden“): Enter sendet und verlässt das Eingabefeld, statt
  im Schreibmodus zu bleiben – Bewegungstasten gehen sofort wieder. Weiter-
  schreiben per Klick ins Feld oder mit R.

## [6.30.55.5] – 2026-10-13

### Behoben
- Erinnerung „Munition knapp“ nach dem Kauf einer neuen Sorte: war die alte
  verschossen, zählte nur sie (0). Jetzt meldet die Erinnerung neue Munition in
  der Tasche als „nicht angelegt“; bei angelegter Munition gilt die größere
  Zahl aus Platz und Taschen.

## [6.30.55.4] – 2026-10-13

### Behoben
- Erinnerungen aus der Tasche: die Abklingzeit im Tooltip („(8 Min.
  Abklingzeit)“) galt als Wirkdauer, die Rolle der geringeren Hervorrufung
  löste darum weiter eine Erinnerung aus. Abklingzeiten zählen nicht mehr.

## [6.30.55.3] – 2026-10-13

### Behoben
- Erinnerungen aus der Tasche: Rollen, Elixiere und Fläschchen zählen nur noch,
  wenn ihr Tooltip eine Wirkdauer in Minuten oder Stunden nennt. Sofortwirkungen
  (z. B. Rolle der geringen Hervorrufung: Mana) lösten beim vollen Magier eine
  Erinnerung aus. Ohne lesbaren Tooltip bleibt es beim bisherigen Verhalten.

## [6.30.55.2] – 2026-10-13

### Behoben
- Erinnerungen „Elixiere, Fläschchen, Rollen“: Schriftrollen werden am Tooltip
  unterschieden – Werte (Stärke, Beweglichkeit, Intelligenz, Willenskraft,
  Ausdauer, Rüstung) und verlangte Waffenart. Keine Erinnerung, wenn der Wert
  der Klasse nicht nützt (Zuordnung Wissensstand aus Classic, unbekannte Klasse
  wird nicht gefiltert), wenn die Waffe nicht getragen wird (Dolch statt Stab),
  wenn auf der Hand schon eine Verzauberung liegt oder ein Buff denselben Wert
  hebt. Mehrere Rollen in der Tasche: erinnert wird an die erste, die fehlt.

## [6.30.55.1] – 2026-10-13

### Behoben
- Namensplaketten: Elite-Drache und linke Zielmarke lagen übereinander, die
  Zielmarken berührten den goldenen Elite-Rahmen. Reihenfolge links neben
  dem Balken jetzt fest: Zielmarke, Drache, Markierung, Questfortschritt.

## [6.30.55.0] – 2026-10-13

### Geändert
- Profil-Import fragt nach dem Einfügen, was übernommen wird: Liste zum
  Anhaken je WeintCodex-Bereich, Plätze der Rahmen, Layouts, Spieleinstellungen,
  Minikarten-Symbol, Hauptschalter und Tastenbelegung; „Alle“/„Keine“.
  Nicht Angehaktes bleibt unverändert. Die Tastenbelegung ist nie vorgewählt.

## [6.30.54.0] – 2026-10-13

### Behoben
- `/wcui sperre` brach ab, sobald die Taschen offen waren: die Liste der
  Sperren teilte sich den Namen mit den Abschnitten je Tasche.

## [6.30.53.0] – 2026-10-13

### Behoben
- Der Taint-Bericht war unter `/wcui taschen` nicht erreichbar (der Befehl
  öffnete schon die Codex-Seite „Taschen“). Jetzt `/wcui sperre`
  (auch `taint`, `taschenbericht`).

## [6.30.52.0] – 2026-10-13

### Neu
- `/wcui taschen` im Berichtsfenster: letzte `ADDON_ACTION_FORBIDDEN/BLOCKED`
  gegen WeintCodex mit Funktion, tainted Felder an Knopf und Halter, globale
  Namen, die WeintCodex angefasst hat (`issecurevariable`).

## [6.30.51.0] – 2026-10-13

### Behoben
- Taschen: keine Helfer der Vorlage mehr (`SetItemButtonTexture/Count/
  Desaturated` schreiben Felder in den Knopf → tainted → Benutzen eines
  Gegenstands mit Zauber `ADDON_ACTION_FORBIDDEN`); nur noch Bild und Text.
  Neu `/wcui taschen` (`BG.TaintReport`, `issecurevariable`).

## [6.30.50.0] – 2026-10-12

### Geändert
- Plaketten: Platz der Zielmarken vor dem Questfortschritt nur bei
  `targetStyle` „glow“/„both“.

## [6.30.49.0] – 2026-10-12

### Behoben
- Plaketten: Questfortschritt links neben dem Balken lässt Platz für die
  Zielmarken (Höhe × 1,35 + `NP.MARK_SWAY`) – lag unter dem linken Pfeil.

## [6.30.48.0] – 2026-10-12

### Neu
- Aktionsleisten: roter Punkt oben links, wenn eine Kontrolle beim Ziel nicht
  wirkt (`AB.CC_RULES`, Art `classic`: Verwandlung, Winterschlaf, Untote
  fesseln, Verbannen, Kopfnuss, Wildtier ängstigen, Untote vertreiben;
  Kreaturenart vom Client, unbekannt = kein Punkt). Schalter `ccDot`.

## [6.30.47.0] – 2026-10-12

### Geändert / Behoben
- Flüstern, Verlauf: links alle Gespräche (`MS.VisibleOrder` im Verlauf),
  Auswahl zeigt das ganze Gespräch mit Tagen (`MS.HistorySelect`,
  `MS.DrawHistoryConv`); Knopf heißt im Verlauf „Zurück“.
- Links im Verlauf als Nummer (`MS.histKeys`): Schlüssel mit „|“ (andere
  Charaktere) zerbrachen den Link („|Hwcmsg:…“ stand als Text da).

## [6.30.46.0] – 2026-10-12

### Geändert
- Flüstern: Gespeichertes nur im Verlauf (`MS.Visible`, `MS.VisibleOrder`,
  `MS.ShownLines`); in Liste und Gespräch erst mit neuer Nachricht dieser
  Sitzung (`c.live`) und dann nur die Zeilen der Sitzung; aus dem Verlauf
  geöffnet (`c.showAll`) das ganze Gespräch.

## [6.30.45.0] – 2026-10-12

### Neu
- Flüstern: Knopf „Verlauf“ (`MS.SetHistoryMode`, `MS.DrawHistory`): alle
  Nachrichten nach Zeit mit Tagesüberschriften, Empfänger, BN/W; Namen als
  Link `wcmsg:` ins Gespräch (`MS.OpenFromHistory`).

## [6.30.44.0] – 2026-10-12

### Geändert
- Flüstern: Verlauf kontoweit in `WeintCodex_WhispersAccount` (`chars[Name-Realm]`),
  Gespräche anderer Charaktere als `Char|key` mit Empfänger (`MS.Receiver`);
  die Datei je Charakter aus 6.30.43.0 wird einmal übernommen und geleert.
  Auf ausdrücklichen Wunsch – die Datei liegt im Konto-Ordner, den auch die
  Companion liest.

## [6.30.43.0] – 2026-10-12

### Neu
- Flüstern: Verlauf 7 Tage (`msgKeep`, ab Werk an) in
  `SavedVariablesPerCharacter: WeintCodex_Whispers` – nicht in
  `WeintCodex_SavedData`, das die Companion liest. `MS.Restore`/`MS.Snapshot`
  (PLAYER_LOGIN/LOGOUT), `MS.Prune`; Battle.net-Gespräche über den Namen
  zusammengeführt; Liste bis 40 Gespräche mit Bildlauf; Datum vor älteren Zeilen.

## [6.30.42.0] – 2026-10-12

### Geändert
- Betrachten: kein Klassenbild, der Grund des Spiels (je Volk) bleibt.

## [6.30.41.0] – 2026-10-12

### Behoben
- Betrachten: Stil S.CALM statt S.CHARACTER_INFO (Akzent wäre die eigene
  Klasse); `InspectModelFrameBackgroundOverlay` ausgeblendet.

## [6.30.40.0] – 2026-10-12

### Neu
- Betrachten (`ui/inspect.lua`, `InspectFrame` in `W.WINDOWS`, Stil
  S.CHARACTER_INFO): Plätze flach (`W.SkinSlots` auch `Inspect…Slot`, nicht in
  `W.SlotList`), Modellgrund und -rahmen weg, Klassenbild des Betrachteten
  (`TM.ClassScene`, gemeinsam mit Transmogrifizieren).

## [6.30.39.0] – 2026-10-12

### Neu
- Transmogrifizieren (`ui/transmog.lua`, `TransmogFrame` in `W.WINDOWS`):
  Gold (S.CALM) aus Bausteinen, Atlanten gemessen mit `/wcui fenster`;
  Klassenbild aus `data/classthemes.lua` hinter der Vorschau statt
  `transmog-locationBG`, mit Abdunklung zu den Rändern.

## [6.30.38.0] – 2026-10-12

### Neu
- Profil teilen, Fassung 2 (`ui/share.lua`): Hauptschalter, aktives Layout
  des Spielers (`SH.ImportGameLayout`, als „<Name> (Import)“), abweichende
  CVars der Kategorien Spiel/Kampf/Standard/Ton (`SH.CVarList`, Grafik, Netz,
  Konto ausgeschlossen), Tastenbelegung (`SH.ApplyBindings`), Platz des
  Minikarten-Symbols. Fassung 1 bleibt lesbar. Import nicht im Kampf.

## [6.30.37.0] – 2026-10-12

### Neu
- Flüstern: Herkunft je Gespräch – „BN“ (`Colors.battlenet`) oder „W“
  (`Colors.whisper`) in der Liste, Untertitel „Battle.net“/„Flüstern im Spiel“.

## [6.30.36.0] – 2026-10-12

### Neu
- Flüstern: Zahnrad in der Kopfzeile (`MS.OpenSettings`, Seite „Flüstern“);
  Abschnitt „Schrift“ mit `msgFont` (`MS.FONTS`), `msgSize` 9–20,
  `msgColorIn`/`msgColorOut`/`msgColorMe` (`MS.ApplyFont`).

## [6.30.35.0] – 2026-10-12

### Behoben
- Flüstern: öffnet die Chatzeile ein Gespräch (Menü „Flüstern“, „/w Name“),
  nimmt mit „direkt senden“ das Eingabefeld des Fensters den Fokus
  (`MS.TakeFocus`), solange in der Chatzeile nichts getippt ist.

## [6.30.34.0] – 2026-10-12

### Geändert
- Flüstern: `msgDirect` ab Werk an (Sperre schaltet weiter selbst ab und
  fällt auf die Chatzeile zurück); Platzhalter im Eingabefeld, Fokus bleibt
  nach Enter; Liste zweizeilig mit letzter Nachricht und Zeit (`MS.Preview`);
  Blöcke je Absender innerhalb von 2 Min. (`MS.SameBlock`); Größe ziehbar
  (`msgW`/`msgH`, 380×220 bis 900×700).

## [6.30.33.0] – 2026-10-12

### Neu
- Schadensanzeige, Aufschlüsselung: `creatureName` am Namen, Tooltip mit
  `overkillAmount`, `isAvoidable`, `isDeadly` und Zielen aus
  `combatSpellDetails` (`DM.SpellExtra`). Gemessen mit `/wcui messung`:
  Treffer, Krits und Uptime liefert `C_DamageMeter` nicht.

## [6.30.32.0] – 2026-10-12

### Neu
- Schadensanzeige: Ziehen an der Kopfzeile (`locked`, Schalter „Fenster
  fixieren“); gespeichert wie im Gestaltungsmodus (`K.SavePosition`).

## [6.30.31.0] – 2026-10-12

### Neu
- Schadensanzeige: `/wcui messung` (`DM.FieldReport`) listet alle Felder,
  die `C_DamageMeter` für Zeitraum, eigenen Eintrag und ersten Zauber
  liefert, dazu die Funktionen der Schnittstelle. Grundlage für Krit,
  Treffer, Uptime – nur was der Client hergibt.

## [6.30.30.0] – 2026-10-12

### Behoben
- Seltene Gegner: `ADDON_ACTION_BLOCKED` „WeintCodexRareAlert:Hide()“ –
  der geschützte Zielknopf liegt auf dem Hinweis; `RA.HideToast` blendet im
  Kampf nur aus und versteckt danach, `Show` im Kampf unterbleibt.

## [6.30.29.0] – 2026-10-12

### Behoben
- Erinnerungen: „Einsamer Wolf“ über `C_Traits` (aktive Knoten), Zauber
  (`IsPlayerSpell`) und Aura statt `GetTalentInfo`, das Forever nicht
  beantwortet. Neu `/wcui wolf` (`R.PetlessReport`).

## [6.30.28.0] – 2026-10-12

### Behoben
- Erinnerungen, Essen: jedes benutzbare Verbrauchsgut (nicht nur
  Unterklasse 5) wird über den Tooltip geprüft; „gesättigt“ zählt als satt.
  Neu `/wcui essen` (`R.FoodReport`): Unterklasse, Zauber, Urteil je Gegenstand.

## [6.30.27.0] – 2026-10-12

### Geändert
- Klickzauber, Mausrad: Belegung nur beim Drüberfahren über einen Rahmen
  (`CC.HookWheel`, `CC.WheelOn/Off/Sync`, eigener Besitzer
  `WeintCodexClickWheel`); im Kampf durchgehend von `PLAYER_REGEN_DISABLED`
  bis `PLAYER_REGEN_ENABLED`, weil Lua dort keine Belegung ändern darf.

## [6.30.26.0] – 2026-10-12

### Behoben
- Klickzauber: kein `/run` mehr im Makro des Mausrads – es löste die
  Skript-Warnung des Spiels aus. `load_test.lua` verbietet `/run` und
  `/script` in `core`, `modules`, `ui`.

## [6.30.25.0] – 2026-10-12

### Behoben
- Gespräche: Wächter `DL.Watch` – Fenster zu bei ausgeblendeter Oberfläche
  blendet zurück; NPC (`npc`) seit 0,75 s fort schließt das Gespräch.
  Zwei Spieler meldeten verschwundene Leisten, wenn der Questgeber weglief.

## [6.30.24.0] – 2026-10-12

### Behoben
- Fenster: `W.Children`/`W.Regions` lassen verbotene Rahmen aus; behebt
  „calling '?' on bad self … forbidden object“ in `SkinSlots`.

## [6.30.23.0] – 2026-10-12

### Behoben
- Minikarte: `MinimapCluster` nimmt selbst keine Maus mehr; Auren unter
  seiner Fläche zeigen wieder Tooltips (gemessen mit `/wcui maus`).

## [6.30.22.0] – 2026-10-12

### Behoben
- Erinnerungen: „Begleiter fehlt“ schweigt, wenn das Talent „Einsamer Wolf“
  gelernt ist (`R.Petless`, Talente des Clients nach Namen, alle 5 s).
  Wirkt auf bestehende Regeln ohne Änderung.

## [6.30.21.0] – 2026-10-12

### Neu
- Klickzauber: Mausrad hoch/runter (`CC.WHEEL`, Weg der Tasten); Aufnahme
  per Scrollen im Feld; ohne Zusatztaste zoomt das Rad ohne Einheit unter
  der Maus weiter (`/run CameraZoomIn/Out`).

## [6.30.20.0] – 2026-10-12

### Neu
- Einheitenrahmen: Farbe der Kraftleiste (`powerColorMode` game/bright/custom,
  `powerCustom`, `UF.Brighten`); Höhe aus „Erweitert“ nach vorn.
- `/wcui maus`: Rahmen unter der Maus samt Eltern (`O.MouseReport`).

## [6.30.19.0] – 2026-10-12

### Geändert
- Questhilfe: auf der Minikarte keine grauen „?“ (nicht fertige Abgaben).

## [6.30.18.0] – 2026-10-12

### Geändert
- Nach Messung im Kampf: Glitzern ordnet ein Objekt je GUID nur einmal ein
  (Tooltip-Tabelle); Erfahrungsbalken prüft die Maus alle 0,05 s statt je Bild.

## [6.30.17.0] – 2026-10-12

### Geändert
- Nach Messung `/wcui speicher`: `W.TICK_SLOW` 2 → 5 s; Suche wechseln ruht
  ohne beide Suchen (`GT.IDLE` 30 s); Minikarte formatiert Koordinaten und
  Uhr nur bei Änderung.

## [6.30.16.0] – 2026-10-12

### Neu
- Reisen (Schiffe, Zeppeline, Trams, Portale) auf der Minikarte
  (`mapTravelMinimap`, `MK.PlaceMinimap`, Umrechnung über `QH.MinimapOffset`).

## [6.30.15.0] – 2026-10-12

### Geändert
- Objekt-Plaketten: `SoftTargetFrame` an den unteren Rand der Plakette
  (`NP.SOFT_Y`). Glitzern: Beschreibung nennt, dass der Beruf nötig ist.

## [6.30.14.0] – 2026-10-12

### Behoben
- Dunkler Kasten an Objekten: seit 6.29.24.0 blieb die Plakette des Spiels
  an Objekten ganz stehen (leerer Lebensbalken). `NP.DimObject` blendet alle
  Teile aus außer `SoftTargetFrame`; `NP.UndimObject` beim Entfernen.

## [6.30.13.0] – 2026-10-12

### Behoben
- Gespräche: Vergleichs-Tooltips unsichtbar – ShoppingTooltip1/2 hängen an
  der ausgeblendeten UIParent. Jetzt eigene ohne Elternteil (`DL.CompareTips`).

## [6.30.12.0] – 2026-10-12

### Behoben
- Bedrohungsleiste grau: gemessen offen über „target“, geheim über
  „nameplateN“. `NP.ThreatToken` fragt über target/focus/mouseover, wenn die
  Plakette diese Einheit ist. Bericht: Sollfarbe richtig gelesen, Werte je Kennung.

## [6.30.11.0] – 2026-10-12

### Geändert
- `K.PaintBar` setzt die Farbe zusätzlich über `SetStatusBarColor`.
- `/wcui prüfen` → Bedrohung: Zustand der Leiste am Ziel (sichtbar, Wert,
  Höhe, Ist- und Sollfarbe, Contested, Schwellen).

## [6.30.10.0] – 2026-10-12

### Behoben
- Plaketten: Bedrohungsleiste blieb grau, wenn nur die Prozentzahl geheim
  und der Status offen war – jetzt geht jede geheime Prozentzahl an die
  Farbkurve des Spiels (`NP.PaintSecret`), außer der Status sagt Aggro.

## [6.30.9.0] – 2026-10-12

### Neu
- `/wcui prüfen`: Zeilen „Glitzern“ (mit `SP.Probe`: Name, Kennung, Leben,
  Mauszeiger, Tooltip, Plakette und ob WeintCodex sie bemalt) und
  „Questhilfe“ (Bestand, `IsQuestFlaggedCompleted`, Minikarte).

## [6.30.8.0] – 2026-10-12

### Behoben
- Plaketten: Objekte mit Lebensangabe (Briefkasten) bekamen eine Plakette –
  `NP.IsObjectPlate` prüft zuerst die Kennung (`UnitGUID` „GameObject-“).

## [6.30.7.0] – 2026-10-12

### Neu
- Questhilfe auf der Minikarte (`qhMinimap`, ab Werk an mit der Questhilfe):
  Lagen einmal in Weltkoordinaten (`K.ToWorld`), im Takt nur der Abstand;
  Halbmesser je Zoom drinnen/draußen, `rotateMinimap`, rund/eckig.

### Geändert
- Questhilfe: bis zu 25 Lagen je Ziel und Karte (vorher 10).

## [6.30.6.0] – 2026-10-12

### Geändert
- Questhilfe: „!“/„?“ als Questsymbole des Spiels (Atlas `QuestNormal`/
  `QuestTurnin`, wenn der Client ihn kennt, sonst `GossipFrame`-Bilder),
  grau entsättigt. Ziele als Schwert/Beutel/Zahnrad (`media/questhelper/`,
  aus pfQuest unter MIT, Lizenz beiliegend).

## [6.30.5.0] – 2026-10-12

### Geändert
- Questhilfe: Bestand je Eintrag als ein Text statt verschachtelter Tabellen
  (7,3 → 1,6 MB Lua-Speicher, gemessen offline); gelesen bei Bedarf
  (`QH.Parse`, `QH.Places`, `QH.Item`, `QH.Name`).

## [6.30.4.0] – 2026-10-12

### Geändert
- Questhilfe: „!“/„?“ im Stil der Questsymbole des Spiels (gefüllter
  Kreis gold/grau, dunkles Zeichen) statt dunkler Punkt mit goldenem Zeichen.

## [6.30.3.0] – 2026-10-12

### Behoben
- Komfort „Koordinaten auf der Weltkarte“: tritt zurück, wenn die Karte
  schon Koordinaten zeigt (`QoL.MapHasCoords`, Suche beim Öffnen).

## [6.30.2.0] – 2026-10-12

### Behoben
- Questhilfe: Filterleiste unter dem Kartenfenster statt auf der Karte –
  sie verdeckte den Spielerpfeil.

## [6.30.1.0] – 2026-10-12

### Geändert
- Questhilfe: Ziele ab Werk nur der gewählten Quest (`QH.Focus`: eigener
  Klick, sonst `C_SuperTrack`, sonst Questpfeil); `qhAllTargets` für alle.
  Klick auf ein Symbol wählt, Rechtsklick löst; die Leiste nennt die Wahl.

## [6.30.0.0] – 2026-10-12

### Neu
- Questhilfe auf der Weltkarte (`ui/questhelper.lua`, Komfort → Questhilfe,
  ab Werk aus): neue Quests („!“), Abgabe („?“), Ziele (Punkte) mit
  Filterleiste auf der Karte. Bestand `data/questdb.lua`, erzeugt von
  `.github/scripts/import_questdb.py` (5010 Quests, Herkunft `community`).

## [6.29.30.0] – 2026-10-12

### Neu
- Plaketten: Elite mit goldenem Rahmen und Drachen-Atlas, Bosse rot
  (`eliteFrame`, `NP.EliteFrame`).

### Behoben
- Gespräche: zweites Gespräch während des Zurückblendens merkte sich den
  Zwischenstand als Deckkraft „vorher“ – Oberfläche blieb fast unsichtbar
  bis `/reload`.

## [6.29.29.0] – 2026-10-12

### Behoben
- Glitzern (Kräuter/Erz): zweiter Erkennungsweg über den Tooltip
  (`C_TooltipInfo.GetUnit`, Kräuterkunde/Bergbau), wenn der Mauszeiger nichts
  hergibt; `/wcui prüfen` zählt „über Tooltip“, „ohne Plakette“ und ob die
  Mauszeiger-Abfrage existiert.

## [6.29.28.0] – 2026-10-12

### Behoben
- Totems: im Kampf gestellte Totems (geheime Werte aus `GetTotemInfo`)
  wurden als leer gelesen – Knopf unsichtbar, Rechtsklick ging ins Leere.
  Werte gehen jetzt ungelesen an Textur, `SetAlphaFromBoolean` und eine
  Abklingspirale.

## [6.29.27.0] – 2026-10-12

### Neu
- Minikarte: Seite der Knöpfe (Aufspüren, Kalender, Post, Schwierigkeit)
  wählbar – links, rechts, darüber, darunter (`buttonSide`).

## [6.29.26.0] – 2026-10-11

### Geändert

- **Skalierung bleibt die des Spielers** (viele Berichte: „Leisten extrem groß,
  bevor eingerichtet war“): `uiScale`/`useUiScale` stehen nicht mehr in
  `ES.CVARS`, sondern in `ES.SCALE_CVARS` und werden nur mit
  `general.uiScaleMode = "fixed"` gesetzt (ab Werk „game“). Wer vor dieser
  Fassung eingerichtet hat, behält „fest“ (einmal je Charakter,
  `scaleChoice`); „Wie im Spiel“ gibt eine von WeintCodex gesetzte Skalierung
  sofort zurück (`ES.ApplyScaleChoice`). Die Warnung zur Höhe 768 kommt nur
  noch mit „fest“. Seite Allgemein: Skalierung und Breitbild als ein Abschnitt
  „Bildschirm“, Testmodus und Fenstergröße unter „Erweitert“ (15 sichtbare
  Einstellungen). Im Spiel ungeprüft.

## [6.29.25.0] – 2026-10-11

### Behoben

- **Kein Willkommensbildschirm nach Neuinstallation:** `Onboarding.Check`
  zeigte beim ersten Einloggen die Tour im Hauptfenster; `WL.MaybeAsk` wartet,
  bis sie zu ist. Jetzt hat der Assistent den Vortritt (`WL.Pending`), die
  Tour kommt beim nächsten Einloggen.
- **Codex größer als der Bildschirm:** Vorgabe 1500 × 800 bei einer
  Oberfläche von 768 Höhe. `WeintCodex.WindowFit` verkleinert das Fenster über
  die Skalierung auf den Bildschirm (24 Rand), neu bei `PLAYER_LOGIN`,
  `UI_SCALE_CHANGED`, `DISPLAY_SIZE_CHANGED`. Größe in Einheiten unverändert
  (Seiten bleiben für ≥ 780 gerechnet). Im Spiel ungeprüft.

## [6.29.24.0] – 2026-10-11

### Behoben

- **Leere Plakette an Objekten** (Client 1.60.1 Build 70338: Interaktions-
  symbole an Objekten in der Nähe): `NP.IsObjectPlate` erkannte ein Objekt
  ohne `UnitIsGameObject` nur als weiche Interaktion („softinteract“). Jetzt
  zählt jede Plakette ohne Spieler und mit fehlendem oder 0 Höchstleben als
  Objekt; geheime Werte gelten als Einheit. Im Spiel ungeprüft.

## [6.29.23.0] – 2026-10-11

### Neu

- **Krone beim Gruppenleiter an den Rahmen des Spiels** (`GG.Leader`,
  `ui/gamegroup.lua`): eigene Textur oben links, Bild und Farbe wie an den
  eigenen Kacheln, Schalter `leaderIcon`. Neu bei `PARTY_LEADER_CHANGED`
  (auch im Kampf) und nach jedem `CompactUnitFrame_UpdateAll`.
  Im Spiel ungeprüft.

## [6.29.22.0] – 2026-10-11

### Behoben

- **Namensplaketten ohne Oberfläche nicht abschaltbar:** der Schalter „Modul
  an“ war ohne Oberfläche gesperrt und zeigte „aus“, während das Spiel seine
  Plaketten zeigte. Jetzt schaltet er ohne Oberfläche `offGamePlates`
  (`offToggle` am Modul, `ui/options.lua`); `NP.WantHideGame` verlangt die
  Oberfläche nicht mehr, die Spieleinstellungen gehören dem eigenen Besitzer
  „npoff“ (`PF.OwnerWants`) und überstehen das Aufräumen beim Anmelden.

## [6.29.21.0] – 2026-10-11

### Geändert

- **Taschen ohne Gestaltungsmodus ziehbar:** `WeintCodexBags` ist `Movable`,
  Ziehen an der Fläche (nicht an den Fächern) speichert über `BG.SavePlace`
  in `positions.bags` – derselbe Platz wie im Gestaltungsmodus.
- **Questfortschritt an Plaketten** stand an der oberen linken Ecke; die
  Namenszeile ist 20 breiter als der Balken und lief darunter. Jetzt links
  neben dem Balken auf seiner Höhe (bei Zielmarke links: links daneben),
  in Namensgröße. Im Spiel ungeprüft.

## [6.29.20.0] – 2026-10-11

### Neu

- **Plaketten des Spiels mit ausblenden** (`offGamePlates`, „show“ ab Werk):
  Bericht „Modul aus, trotzdem Plaketten“ – das waren die des Spiels, die
  WeintCodex bei laufendem Modul nur überdeckt. Mit „hide“ setzt `NP.ApplyOff`
  bei ausgeschaltetem Modul `nameplateShowEnemies`/`nameplateShowFriends` auf 0
  (über `PF.SetCVar`, Besitzer „ui“) und gibt sie zurück, sobald das Modul
  wieder an ist oder „zeigen“ gewählt wird. Nur außerhalb des Kampfes.

## [6.29.19.0] – 2026-10-11

### Behoben

- **Kombopunkte (Schurke) blieben leer:** gelesen wurde nur
  `GetComboPoints("player", "target")` (gemessen auf Client 1.60.1 von
  EllesmereUI). Jetzt `UF.ComboPoints`: liest auch
  `UnitPower("player", ComboPoints)` und entscheidet nach Auskunft des
  Clients (`UF.cpSource`) – GetComboPoints einmal > 0 → am Ziel; UnitPower > 0
  bei GetComboPoints = 0 → am Spieler. Geheime Werte werden nicht verglichen.
  `/wcui kombo` nennt beide Werte. Ursache im Spiel nicht gemessen.

## [6.29.18.0] – 2026-10-11

### Geändert

- **Senkrechtes Klappen der Gruppenwerkzeuge:** `RT.Corner` liefert eine
  Achse – näher am oberen/unteren Rand als an der Seite → „V“. Dann ist die
  eingeklappte Fläche ein waagerechter Streifen (56 × 14), der Griff liegt
  quer darunter bzw. darüber, Pfeile `v`/`^`; sonst wie bisher („H“).
  Im Spiel ungeprüft.

## [6.29.17.0] – 2026-10-11

### Behoben

- **Gruppenwerkzeuge richteten sich nach dem Loslassen nicht neu aus:**
  `RT.Orient` setzt Griff und Pfeil schon während des Ziehens
  (`K.dragging`, im Takt), nach dem Loslassen läuft `RT.Reanchor` sofort und
  im nächsten Bild noch einmal – falls der Client die neue Lage erst dann
  meldet. Die Ursache im Spiel ist nicht gemessen.

## [6.29.16.0] – 2026-10-11

### Behoben

- **„Alle Bodenmarkierungen entfernen“ tat nichts:** `/cwm all` ersetzt durch
  ein Makro mit `/cwm 1` … `/cwm 8`.

### Neu

- **Rechtsklick auf ein Bodenzeichen** entfernt nur dieses (`macrotext2` =
  `/cwm n` am geschützten Knopf).

## [6.29.15.0] – 2026-10-11

### Geändert

- **Gruppenwerkzeuge klappen zur Mitte auf:** `RT.Corner` wählt die Ecke zur
  nächsten Bildschirmkante (untere Hälfte → unten, rechte Hälfte → rechts),
  `RT.Reanchor` rechnet den gespeicherten Platz nach dem Ziehen und vor jedem
  Ein-/Ausklappen auf diese Ecke um (gleiche Stelle). Der Griff sitzt auf der
  Seite zur Mitte, der Pfeil zeigt die Richtung. Im Spiel ungeprüft.

## [6.29.14.0] – 2026-10-11

### Behoben

- **Gruppenwerkzeuge blieben blass:** Mouseover fragte das globale
  `MouseIsOver` über einen `C_Timer`-Takt; jetzt wie die Aktionsleisten
  `frame:IsMouseOver` mit 6 Einheiten Luft, Antwort über `K.Bool`, Takt über
  `OnUpdate` (0,1 s). Welcher der beiden Teile im Spiel versagte, ist nicht
  gemessen – der neue Weg ist der, der an den Leisten läuft.

## [6.29.13.0] – 2026-10-11

### Neu

- **Gruppenwerkzeuge** (`ui/raidtools.lua`) statt `CompactRaidFrameManager`:
  Bereitschaftscheck (`DoReadyCheck`), Rollenabfrage (`InitiateRolePoll`),
  Countdown (`C_PartyInfo.DoCountdown`, rechts bricht ab), Ziel- und
  Bodenmarkierungen als geschützte Makroknöpfe (`/tm n`, `/tm 0`, `/wm n`,
  `/cwm all` – Addons dürfen nicht markieren), Pings beschränken (nur
  Anführer, `C_PartyInfo.SetRestrictPings`), Gruppe/Instanzgruppe verlassen
  mit zweitem Klick. Nur in der Gruppe und im Gestaltungsmodus (Mover
  `raidtools`), Mouseover über Deckkraft (geschützte Knöpfe dürfen im Kampf
  nicht ein-/ausgeblendet werden), Einklappen nur außerhalb des Kampfes.
  Einstellungen als Reiter der Gruppenrahmen (`rt*`) – die Seitenleiste fasst
  kein Modul mehr. Das Menü des Spiels weicht (`rtHideBlizzard`); trägt es die
  Schlachtzugsrahmen des Spiels als Kind, nur unsichtbar und ohne Maus. Nicht
  übernommen: Auswahl Gruppe/Schlachtzug der Rahmen des Spiels, Knopf in den
  Bearbeitungsmodus. Im Spiel ungeprüft.

## [6.29.12.0] – 2026-10-11

### Neu

- **Auren am Zielrahmen unter dem Rahmen:** `targetAuraSide` („above“ ab
  Werk, „below“). Gilt für den Aurenbehälter des Spiels (nicht gespiegelt,
  wächst nach unten) und für die eigenen Symbole. Darunter beginnt die Reihe
  unter dem Platz des Zauberbalkens (`castHeight` + 4 + Abstand), damit sie
  beim Zaubern nicht springt. Buffs und Debuffs wandern zusammen – getrennt
  geht über den Behälter des Spiels nicht (ein Behälter, das Spiel füllt
  ihn). Im Spiel ungeprüft.

## [6.29.11.0] – 2026-10-11

### Behoben

- **Klickzauber auf Tastatur-Tasten nach dem Einloggen weg:** Beim ersten
  Einloggen lädt das Spiel die Tastenbelegung erst nach
  `PLAYER_ENTERING_WORLD`; die dort gesetzten Vorrang-Belegungen waren danach
  nicht mehr da. Jetzt: `CC.KeysIntact` prüft nach jedem `UPDATE_BINDINGS`
  (und 2 s nach dem Laden), ob `GetBindingAction(key, true)` noch auf
  `WeintCodexClickKeyN` zeigt, und legt sonst neu. Außerdem mit Vorrang
  (`SetOverrideBindingClick(…, true, …)`), damit Leisten-Addons, die später
  laden, die Taste nicht überdecken. Ursache im Spiel nicht gemessen – beides
  zusammen deckt die zwei plausiblen Wege ab.

### Geändert

- **Gestaltungsmodus + Bearbeitungsmodus des Spiels gleichzeitig:** Der Knopf
  in der Leiste heißt „Rahmen des Spiels: an/aus“ und öffnet den
  Bearbeitungsmodus zusätzlich (`E.NoteOrigin(true)`, kein Rückweg, keine
  zweite Leiste); ein zweiter geschützter Knopf darüber klickt das X des
  Spiels (`E.AttachGameClose`). Aus Einstellungsseiten bleibt der Weg
  hinüber und zurück wie bisher. Im Spiel ungeprüft.

## [6.29.10.0] – 2026-10-11

### Neu

- **Breitbild:** `general.wideArea` („169“ ab Werk, „219“, „edge“).
  `K.WideInset` rechnet aus Breite und Höhe von UIParent, wie weit Rahmen am
  linken/rechten Rand zur Mitte rücken; `K.Layout` und der Platz der Rahmen
  des Spiels in der Einrichtung (`ES.Target`) wenden es an, das Cockpit an
  der Mitte bleibt. Auf 16:9 und schmaler: Versatz 0. Gespeicherte Positionen
  gehen weiter vor. Erkennung von selbst aus der Breite; passt das Layout des
  Bearbeitungsmodus nicht mehr zur Breite beim Einrichten (`root.wideInset`,
  `ES.WideMismatch`, auch nach `DISPLAY_SIZE_CHANGED`), ein Hinweis auf
  `/wcui einrichten` – nie ungefragt neu eingerichtet. Im Spiel ungeprüft.

## [6.29.9.0] – 2026-10-11

### Geändert

- **Klickzauber mit vielen Maustasten:** Fläche „Taste zuweisen“ (Maus drüber,
  Taste drücken, Zusatztaste wird mitgenommen). Maustasten 6–12 über die
  Attribute `type-ButtonN`. Tastatur-Tasten (Seitentasten von Scimitar/Naga ab
  Werk) als Vorrang-Belegung auf einen geschützten Knopf mit
  `/cast [@mouseover,exists] Zauber` – wirkt auf jede Einheit unter der Maus,
  die Taste verliert solange ihre eigene Belegung; „Menü“ nur mit Maustasten.
  Im Spiel ungeprüft.
- **Chat bis an den Rand:** die Klemmränder des Chats (`SetClampRectInsets`)
  entsprechen jetzt der Kachel statt der ausgeblendeten Knopfleiste des Spiels;
  oben links/rechts bündig möglich. Im Spiel ungeprüft.

## [6.29.8.0] – 2026-10-11

### Geändert

- **Beute verschiebbar:** `LootFrame` behält seinen Platz dauerhaft (Profil),
  `GroupLootFrame1..4` ziehen den `GroupLootContainer`. Umschalt + Rechtsklick
  setzt zurück.
- **Bedrohungsleiste nach Prozent** (außer Tank): ab 50 % grün, 75 % gelb, 90 %
  rot, Aggro rot; „Aggro: Du“ entfällt, solange die Leiste an ist. Geheime Werte
  im Kampf färbt eine Stufenkurve des Spiels, wenn der Client sie hat.

## [6.29.7.0] – 2026-10-11

### Geändert

- **Kleiner:** alle Bossbilder 512x128 statt 1024x256 (83 Dateien, je 32 statt
  128 KB), Klassenbilder 1024x512 statt 1024x1024 (je 256 statt 512 KB).
  ZIP rund 15,1 → 9,8 MB, entpackt 25,5 → 19,1 MB. Köpfe der Dungeonseiten
  bleiben 1024x256. `make_artwork.py shrink` verkleinert aus den vorhandenen
  BLPs; neue Bossbilder entstehen gleich in 512x128.

## [6.29.6.0] – 2026-10-11

### Behoben

- **Bossbilder in Dungeons ohne Reihenfolge und Kennzeichen** (Excavation Site):
  die Karten blieben flach und zeigten kein Bild. Ein Bossbild erlaubt jetzt die
  hohe Karte.

## [6.29.5.0] – 2026-10-11

### Neu

- **Razorfen Kraul bebildert:** Banner und alle sechs Bosse (512x128).

## [6.29.4.0] – 2026-10-11

### Neu

- **Bebildert:** Blackfathom Deeps (8 Bosse), The Stockade (6), City of Dalaran
  (8), Scarlet Monastery – nur Friedhof (5), Gnomeregan (6). Bossbilder 512x128.

## [6.29.3.0] – 2026-10-11

### Neu

- **Excavation Site bebildert:** Banner und Bilder für Saltspine, Shadetooth und
  Relic Guardian. Die Bossbilder sind 512x128 statt 1024x256 (32 statt 128 KB).

## [6.29.2.0] – 2026-10-11

### Neu

- **Messenger: Rechtsklick auf einen Namen** öffnet das Menü des Spiels wie im
  Chat (Einladen, Flüstern, Freund, Melden …) – im Verlauf und in der Liste.

## [6.29.1.0] – 2026-10-11

### Behoben

- Startseite „Auf der Karte zeigen“ (Beta-Test: „Karte hinter WeintCodex, und nur da, wo ich stehe“): `HM.ShowTurnIn` nimmt die erste fertige Quest (`XB.FirstReadyQuest`), ihren Ort vom Client (`QA.QuestLocation` – Wegpunkt oder Questmarke auf der Karte) und zeigt ihn über `QM.Show` mit Marke; dort schließt sich der Codex, sobald die Karte steht, und bietet den Weg zurück. Ohne Ort vom Client: Codex zu, Karte auf der eigenen Zone.

## [6.29.0.1] – 2026-10-11

### Geändert

- Willkommens-Assistent: „Glitzern“ im Schritt „Welt und Karte“ (`keys = { sparkleLoot, sparkleNodes }`). Damit der Schritt in die Höhe passt (Prüflauf: 408 von 390 px), sind „Ganze Karte zeigen“ und „Stufen und Sammelberufe“ eine Zeile (`keys = { mapReveal, mapZoneInfo }`); einzeln bleiben beide auf der Seite „Karte“.

## [6.29.0.0] – 2026-10-11

### Neu

- Glitzern (Wunsch: ForeverLootSparkles als Komfort): `ui/sparkles.lua`, Seite „Glitzern“. Nach dem Verhalten des Addons, eigener Code (es steht unter GPL-3.0, WeintCodex unter MIT). `sparkleLoot`: Umrisse aus, Glitzern an (`outlineModeShowLootEffectWhenDisabled`, `graphicsOutlineMode` u. a.), neu gesetzt 1 s nach jeder Grafikänderung (`CVAR_UPDATE`), nie im Kampf. `sparkleNodes`: weiche Zielerfassung (`SoftTargetInteract` u. a.), Art des Ziels aus dem Mauszeiger des Spiels (`SetUnitCursorTexture`), Funken (`Interface\Cooldown\star4`) an der Plakette des Krauts/der Erzader, grau bei „Unable…“; die Plakette des Objekts nur dann an. Alle Werte über `PF.SetCVar`, beim Ausschalten zurück. Beide ab Werk aus.
- Plaketten bemalen keine Objekte mehr (`NP.IsObjectPlate`) – die weiche Zielerfassung gibt Kräutern und Truhen eine Plakette ohne Leben.

## [6.28.1.0] – 2026-10-11

### Geändert

- Daten neu abgeglichen mit ForeverGuide 1.34.0 (vorher 1.25.6; `import_foreverguide.py`): neue Beute für City of Dalaran (Forever-Gegenstände) und Excavation Site, Quests, Rezepte, Klassenquests, seltene Gegner. Leatrix Maps 1.60.20: Kartenteile und Symbole unverändert (nur Fassung). What's Training? 11.0.0-beta18: `data/trainer.lua` neu erzeugt (Werkzeug außerhalb des Repos) – weg beim Lehrer: Tigerfuror, Katzengestalt, Schleichen, Klaue, Zerfetzen, Lichtbrunnen-Ränge; neu Urbiss 2–4; 117 Preise geändert; Tierausbildung mit Vorstufen.
- City of Dalaran (Dungeon Journal 1.6.2): „Mana Elemental“ heißt Arcanic Enigma, Mana Wraith ist kein Boss mehr – acht statt neun Kämpfe.

### Behoben

- Startseite „4 Quests abgabebereit“, obwohl keine fertig war (Beta-Test): `XB.QuestReady` zählt nur ein klares Ja (`true`/`1` – eine `0` ist in Lua wahr, `-1` heißt gescheitert) und verlangt alle Ziele erfüllt (`GetQuestObjectives`). Gilt auch für den Questpfeil. `/wcui prüfen` → „Quests“ zeigt je Quest, was der Client sagt.

## [6.28.0.1] – 2026-10-11

### Behoben

- Export-Fenster lag hinter /wcui (Beta-Test): beide in der Schicht `DIALOG`. Bericht (`ui/report.lua`) und Import-Fenster (`ui/share.lua`) jetzt `FULLSCREEN_DIALOG` und `Raise()`; das Import-Fenster weicht vor der Rückfrage des Spiels.

## [6.28.0.0] – 2026-10-11

### Neu

- Profil exportieren/importieren (Beta-Test: „komplettes Layout inkl. aller Einstellungen – Backup und Teilen“): `ui/share.lua`, Seite Profile → „Sichern und teilen“. Text `WCUI1:` + Base64 eines eigenen Datenformats (Zahl, Text, Wahrheitswert, Tabelle) mit dem gewählten Profil und – wo der Client es kann – dem Layout „WeintCodex“ (`C_EditMode.ConvertLayoutInfoToString`). Eingelesen mit eigenem Leser, nie als Code (kein `loadstring`), Grenzen für Tiefe und Länge. Import nach Rückfrage, ersetzt nur das gewählte Profil und nur das Layout „WeintCodex“, wirkt nach dem Neuladen. Nicht im Text: Hauptschalter, Willkommen, Änderungen am Spiel.

## [6.27.4.0] – 2026-10-11

### Geändert

- Auktionspreise im Tooltip (Beta-Test: „oben der Verkaufspreis mit Silbermünze, unten K und S – wirkt nicht stimmig, zu viel zu lesen“): `AP.Money` zeichnet ohne `GetCoinTextureString` (fehlt offenbar auf Forever) die Münzen des Spiels als Bild im Text (`AP.COIN`, `Interface\MoneyFrame\UI-*Icon`). `AP.TooltipLines`: keine Stückzahl, kein „von Spielern“; eine Alterszeile nur, wenn der Preis nicht von heute ist („Preis von gestern“) oder zuletzt fehlte.

## [6.27.3.0] – 2026-10-11

### Neu

- Erinnerungen (Beta-Test: „Skalierung geht nicht … Transparenz … an ruhigen Orten nichts sichtbar“): Die Liste der Erinnerungen hatte keine Größe – nur die Symbole. Neu `bannerScale` (50–250 %), `alpha` (10–100 %, für Liste, Procs und Abklingzeiten), `hideResting` (aus; `R.Quiet`: `IsResting()` – Stadt und Gasthaus – dann keine Erinnerung und kein Symbol, neu gezeichnet bei `PLAYER_UPDATE_RESTING`). Im Gestaltungsmodus bleibt alles voll sichtbar.

## [6.27.2.1] – 2026-10-11

### Behoben

- „Raus da“: Dauerton beim Heilen des Dämons per Lebenslinie (Beta-Test). `FA.Casting` – solange ein eigener Zauber läuft oder kanalisiert wird (auch verdeckt), zählt ein Treffer außerhalb des Kampfes nicht, danach `FA.CAST_GRACE` (1,5 s) Nachfrist. Bericht zählt „wegen eigenem Zauber still“. Im Kampf unverändert (dort entscheidet das Spiel, was vermeidbar ist).
- Erinnerung Schamane: Wasserschild wurde nicht erkannt, verlangt wurde Blitzschlagschild. `R.ALSO` – nennt eine Regel Blitzschlagschild (324), zählen auch Wasserschild (IDs 24398/52127 aus TBC/WotLK) und eine Aura namens „Wasserschild“/„Water Shield“; gilt auch für schon gespeicherte Regeln. Text: „Blitzschlagschild oder Wasserschild fehlt“.
- Totems per Rechtsklick (Beta-Test: „klappt nicht“): die Leiste wurde beim Einloggen gebaut, bevor es den Spielerrahmen gab – also nie. Jetzt baut sie der Spielerrahmen selbst (`TT.Enable` am Ende von `Build`), dazu `PLAYER_ENTERING_WORLD`. Die Knöpfe lösen auf Loslassen aus (`useOnKeyDown = false`, `AnyUp` – wie Automark). `/wcui prüfen` → „Totems“.

## [6.27.2.0] – 2026-10-10

### Neu

- Gruppenrahmen waagerecht/senkrecht (Beta-Test: „vertikal als auch horizontal einstellbar“). `partyHorizontal` gab es, wirkte aber nur auf die eigenen Kacheln – ab Werk laufen die Rahmen des Spiels (`source = "game"`). Jetzt schreibt `ES.SetGroupHorizontal` die Einstellung `UseHorizontalGroups` des Bearbeitungsmodus – **nur** in das eigene Layout „WeintCodex“, nie in eines des Spielers (dann ein Hinweis im Chat, wo es im Bearbeitungsmodus geht); `ES.Adjust` übernimmt sie beim Einrichten. Neu `raidHorizontal` für den Schlachtzug (eigene Kacheln: je Gruppe eine Zeile statt Spalte).

## [6.27.1.0] – 2026-10-10

### Geändert

- Bedrohungsleiste an den Plaketten (Beta-Test: „grau hervorragend, grün geht noch, gelb Achtung, rot Aggro“): vier Stufen über `NP.BarTint` – rot/gelb wie `NP.ThreatTint`, darunter grün ab `threatOkAt` (50 %, einstellbar unter „Bedrohungsleiste fein“), sonst grau. Neue Farbe `GameColors.threatOk`; `dpsAggro` jetzt rot statt orange, `dpsNear` gelb statt bernstein. Der Lebensbalken nimmt weiter nur rot und gelb. Wie bisher nur, wenn dir jemand die Aggro abnehmen kann (Gruppe oder Begleiter). Wer die Farben schon selbst gesetzt hatte, behält sie.

## [6.27.0.7] – 2026-10-10

### Behoben

- Flüstern-Symbol „schwirrte irgendwo rum“ (Beta-Test): `K.Layout` gab `rel` nie weiter – der Standardplatz an der Minikarte (seit 6.26.10.0 gedacht) galt nie, das Symbol stand unten links am Bildschirm. `K.Layout` reicht `rel` jetzt durch; neuer Platz unten rechts in der Minikarte über dem Gebietsstreifen. Ein früher gespeicherter Platz wird einmal je Profil verworfen (`MS.ResetIconOnce`, `ui.msgIconAtMap`); danach bleibt jeder selbst gewählte.

## [6.27.0.6] – 2026-10-10

### Neu

- Totems (Beta-Test: „im Original Rechtsklick auf das Totem an der Spielerleiste entfernt es – im Addon nicht“): `ui/totems.lua`, vier geschützte Knöpfe unter dem eigenen Spielerrahmen (`type2 = "destroytotem"`, `totem-slot`), Symbol und Restzeit aus `GetTotemInfo`, Tooltip `SetTotem`. Leerer Platz unsichtbar (Alpha 0 – geschützte Knöpfe lassen sich im Kampf nicht verstecken). Nur Schamane, Schalter `player_totems` (an), wirkt nach dem Neuladen.

### Geändert

- Plaketten (Beta-Test: „Debuffs auf dem Ziel vergrößern“): `gameAuraScale` ab Werk 140 % (bis 250 %), eigene Symbole `auraSize` 28 px (bis 56). Wer die Größe schon eingestellt hatte, behält seine.

## [6.27.0.5] – 2026-10-10

### Behoben

- Schamane: „Waffe des Felsbeißers … fehlt“, obwohl aktiv (gemessen 6.27.0.4). Der Tooltip der Waffe nennt den Buff ohne „Waffe des“ und ohne Genitiv („Felsbeißer 3“) – gesucht wurde der volle Name. `R.WeaponTipHas` prüft jetzt drei Wege: Aura gleichen Namens am Spieler, Kern des Namens (`R.ImbueStem`) im Tooltip, oder eine Tooltipzeile mit Restzeit („(30 Min.)“). `/wcui prüfen` → „Waffe“ zeigt `GetWeaponEnchantInfo` und die Tooltipzeilen.

## [6.27.0.4] – 2026-10-10

### Behoben

- Gespräche im Codex-Stil: Belohnungen zur Wahl zeigten keinen Vergleich mit dem Angelegten (Beta-Test). `DL.Compare` gibt dem eigenen Tooltip die Vergleichs-Tooltips des Spiels (`ShoppingTooltip1/2`) und ruft `GameTooltip_ShowCompareItem`; `DL.HideCompare` beim Verlassen.
- Erinnerungen, Schamane (Beta-Test: „Verzauberung Waffe fehlt“ – gewünscht „Waffe der Flammenzunge“/„des Felsbeißers“): `R.ImbueNames` nennt die gelernten Waffenbuffs (`R.SHAMAN_IMBUES`, IDs aus Classic, Art `classic`) mit dem Namen vom Client. Meldet der Client keinen Waffenbuff, steht aber einer davon im Tooltip der Waffe (`R.WeaponTipHas`), gilt er als da.

## [6.27.0.3] – 2026-10-10

### Behoben

- Rechtsklick auf die Minikarte pingte zusätzlich (Beta-Test). `ui/minimapclick.lua` hängt sich nicht mehr mit `HookScript` an, sondern ersetzt `OnMouseUp` der Minikarte: rechts (Schalter an) öffnet die Weltkarte und geht nicht an das Spiel weiter, alles andere ruft den gemerkten Klick des Spiels (`MC.orig`).

## [6.27.0.2] – 2026-10-10

### Behoben

- Erinnerung ans Essen (Beta-Test mit Video: verlangte die Suppe – das erste Essen in der Tasche –, obwohl das Fleisch mit demselben Erfahrungsbuff gegessen war; mit getauschter Tasche wechselte die Forderung). `R.BagBuffs` nennt keine Sorte mehr, nur „Nicht satt – Essen mit (Erfahrungs-)Buff in der Tasche (n Sorten)“. Satt ist, wer einen Buff namens „Satt“/„Wohlgenährt“ hat **oder** einen beliebigen Buff, dessen Tooltip (`C_TooltipInfo.GetUnitBuffByAuraInstanceID`, je Zauber gemerkt in `R._auraTips`) Erfahrung oder Sättigung nennt. Im Video lief noch 6.27.0.0, das „Satt“ nicht kannte.

## [6.27.0.1] – 2026-10-10

### Behoben

- Erinnerung ans Essen: der Essensbuff heißt auf Forever „Satt“ (Meldung des Spielers). `R.FED_WORDS` erkennt „satt“ als ganzes Wort (nicht „Sattel“), in Aurennamen und Tooltips; der Text der Erinnerung nennt „Satt“.

## [6.27.0.0] – 2026-10-10

### Neu

- „Raus da“ (Beta-Test: „Gift-Dot beim Leveln … jeder Gegner verpasst mir einen Dot – NOWAY“): Unterpunkte `fireInCombat`, `fireWhere` (überall / Gruppe / Instanz) und `fireNoDots` (ab Werk an) in `ui/firealarm.lua`. Mit `fireNoDots` zählt ein Treffer außerhalb des Kampfes nicht, solange ein schädlicher Effekt auf dem Spieler liegt (`FA.HasDebuff`; sagt der Client es nicht, zählt der Treffer wie bisher). Lagerfeuer und Lava legen keinen Effekt auf einen – ungemessen, ob das auf Forever durchweg gilt.
- Seltene Gegner (Beta-Test: „über die Meldung ins Ziel nehmen … und gleich ein Mark“): Klick auf den Hinweis nimmt ins Ziel (`/cleartarget`, `/targetexact`) und markiert auf Wunsch (`/tm [@target,exists] n`, Standard Totenkopf) – über einen geschützten Knopf (`RA.ClickButton`, an `UIParent`, nur außerhalb des Kampfes scharf). Automatisch ins Ziel nehmen oder markieren ist für Addons gesperrt; der Wunsch geht so nicht.
- Ziel- und Fokusrahmen (Beta-Test: „Elite/Rare von den normalen abheben“): Schild „Elite“, „Selten“, „Seltene Elite“, „Boss“ und Rand in derselben Farbe (`UF.Classification`, `classBadge`), nur aus `UnitClassification`. Neue Farbe `GameColors.rare`. Gilt für die Rahmen der WeintCodex-Oberfläche.
- Erinnerungen (Beta-Test: „Essensbuff 5 % EP … Items in der Tasche scannen“): `R.BagBuffs` – Essen, dessen Tooltip „Wohlgenährt“ oder Erfahrung nennt, Buff fehlt → Erinnerung (Erfahrungsessen nur unter Höchststufe; nicht beim Essen, reitend, tot). Schalter `bagFood` (an), `bagElixir` (aus) für Elixiere, Fläschchen, Rollen. Keine Liste von Gegenständen; wie der Erfahrungsbuff auf Forever heißt, ist ungemessen – erkannt an „Erfahrung“/„Experience“ im Aurennamen.
- Komfort → Karte: Rechtsklick auf die Minikarte öffnet die Weltkarte (`ui/minimapclick.lua`, `minimapRightMap`, an), außerhalb des Kampfes.

## [6.26.20.0] – 2026-10-10

### Behoben

- „Filmsequenzen überspringen“ übersprang das Anfangsvideo eines neuen Charakters (Beta-Test: „überhaupt nicht gut“) – der Assistent wählt den Helfer mit der Oberfläche vor, und die Einstellung gilt für den Account. `QoL.SkipAllowed` in `ui/comfort.lua`: auf Stufe 1 (und ohne bekannte Stufe) nie überspringen.

## [6.26.19.0] – 2026-10-10

### Neu

- Taschen (Beta-Test: „als einzelne anzeigen, mit Abständen und eigener Slotzahl – für Jäger/Hexer wegen Pfeilen und Splittern“): Schalter `split` in `ui/bags.lua`. Ein Fenster bleibt; je Tasche ein Block mit Kopfzeile (`BG.BagLabel`: Rucksack, Name vom Client, sonst „Tasche n“) und „X frei von Y“, voll in Warnfarbe, `BG.BAG_GAP` Abstand. `BG.blocks` für den Prüflauf.

## [6.26.18.1] – 2026-10-10

### Behoben

- Bearbeitungsmodus sprang nach jedem Charakterwechsel zurück auf „WeintCodex“ (Beta-Test nach 6.26.18.0): `ES.MaybeAsk` schaltete ein vorhandenes, nicht aktives Layout bei jedem Einloggen still um. Jetzt nur, solange der Charakter noch keinen Eintrag in `ui.setupAsked` hat – das Umschalten selbst setzt ihn. Ein danach gewähltes eigenes Layout fasst WeintCodex nie wieder an.

## [6.26.18.0] – 2026-10-10

### Behoben

- Einrichten-Fenster bei jedem Einloggen und auf jedem Charakter (Beta-Test: „nach ‚Alles einrichten‘ muss ich das Profil und die UI-Einstellung von Blizzard wieder laden“): `ES.MaybeAsk` schaltet ein vorhandenes Layout „WeintCodex“ nur aktiv (`ES.ActivateExisting`, kein `SaveLayouts`), fragt nur, wenn es fehlt, und das höchstens einmal je Charakter (`ui.setupAsked[Name-Realm]`, auch „Später“). Der Willkommens-Assistent schaltet ebenfalls nur aktiv, statt neu zu bauen.

### Geändert

- Einrichten der Oberfläche (Beta-Test: „muss einfacher gemacht werden, der Nutzer mehr an die Hand genommen“): das Fenster in `ui/setup.lua` als „Schritt 1 von 2“/„Schritt 2 von 2“ mit drei Sätzen statt einer Seite. `ES.Apply` merkt `ui.setupVerify` vor; nach dem Neuladen (3 s, nicht im Kampf) zeigt `ES.Verify` → `ES.ShowResult` das Ergebnis aus `ES.Check` in einem Satz (`ES.ResultText`: nicht aktiv, Größe, Rahmen daneben, alles steht, nicht prüfbar) mit dem nächsten Schritt als Knopf.

## [6.26.17.0] – 2026-10-10

### Behoben

- Erste Einrichtung je Charakter (Beta-Test: „nach der Installation sehr durcheinander“): Layouts des Bearbeitungsmodus gelten für den Account, das aktive je Charakter. Willkommen (`WL.Apply`) und die Frage beim Einloggen (`ES.MaybeAsk`) richteten nur ein, wenn es das Layout „WeintCodex“ noch nicht gab – ein weiterer Charakter blieb auf der Vorlage des Spiels. Jetzt zählt `ES.LayoutActive()`: eingerichtet wird, solange es bei diesem Charakter nicht aktiv ist (auch, wenn der Client es nicht sagt).

## [6.26.16.0] – 2026-10-10

### Geändert

- Gestaltungsmodus (Beta-Test): Rechtsklick auf einen Rahmen öffnet seine Einstellungen (`moverOpen`, wie der Doppelklick); zurücksetzen auf den Standardplatz jetzt mit Umschalt+Rechtsklick. Texte in Leiste, Tooltip und Aktionsleisten angepasst.

## [6.26.15.0] – 2026-10-10

### Neu

- Gestaltungsmodus (Beta-Test: „x und y Koordinaten und einen Einraster wie bei ElvUI“): Feld mit X/Y des gewählten Rahmens unter der Leiste (`E.coords`, `E.ApplyCoords`, `K.SetMoverPosition`), live beim Ziehen aus `GetPoint(1)` (`K.dragging`). Einrasten an Kanten anderer sichtbarer Rahmen und des Bildschirms (`E.MagnetOffset`, `E.MAGNET` = 10, Luft `E.MAGNET_GAP` = 2) geht vor Mittelachse und Raster.

## [6.26.14.0] – 2026-10-10

### Behoben

- Auflösung (Beta-Test auf 2560 × 1440: „alles verschoben“): `ui/layout.lua` rechnet mit einer Oberfläche von 768 Einheiten Höhe. Die hängt an der Skalierung (768 / `uiScale`), ohne „UI-Skalierung verwenden“ rechnet das Spiel sie aus der Bildschirmhöhe – auf 1440p und 4K deutlich höher. Die Einrichtung setzt jetzt `uiScale = 1` und `useUiScale = 1` (über `PF.SetCVar`, beim Ausschalten zurück). Der Prüfbericht (`ES.ScreenLine`) nennt Bildpunkte und Einheiten und warnt, wenn die Höhe nicht passt.

## [6.26.13.0] – 2026-10-10

### Neu

- Erinnerungen: Dauerbuffs je Klasse (`R.CLASS_BUFFS` in `ui/reminders.lua`) als Vorschläge – Magier (Arkane Intelligenz; Frost-/Eis-/Magische Rüstung), Priester (Seelenstärke, Inneres Feuer), Druide (Mal der Wildnis), Paladin (ein Segen, eine Aura), Hexenmeister (Dämonenhaut/-rüstung), Jäger (ein Aspekt), Schamane (Blitzschlagschild). IDs aus Classic, jede im Lehrerbestand (`load_test.lua` prüft das). Neue Regelfelder `any` (einer der Reihe genügt), `label`, `learned` (gilt nur, wenn der Client einen davon als gelernt meldet). Krieger und Schurke ohne Buff (Schlachtruf kostet Wut; Gifte deckt die Waffe ab). Wer noch keine eigenen Regeln hat, bekommt sie sofort; sonst über „Für meine Klasse“.

## [6.26.12.0] – 2026-10-10

### Geändert

- Auktionspreise: `ahShareGuild` und `ahListenFG` ab Werk an (Beta-Test). Wirken weiter nur mit `ahPrices`; wer einen Schalter selbst gesetzt hat, behält seinen Wert. Willkommen nennt das Teilen beim Helfer „Auktionspreise“.

## [6.26.11.1] – 2026-10-10

### Behoben

- Rückweg aus den Optionen des Spiels (Beta-Test: „WeintCodexUI kommt nicht wieder“): statt eines `OnHide`-Hakens an `SettingsPanel` ein Wächter (`O.SettingsTick`): erst offen gesehen, dann zu – zurück. Vermutung: das Spiel blendet die Optionen beim Öffnen einer Kategorie einmal aus und ein, der Haken verbrauchte den Rückweg dabei. Geht die Seite nie auf, nach 3 s zurück.

## [6.26.11.0] – 2026-10-10

### Neu

- Aktionsleisten → Leisten: Knopf „Leiste hinzufügen (Optionen des Spiels)“ (`Builder:GameSettings`, `O.OpenGameSettings` in `ui/options.lua`). Schließt `/wcui`, öffnet `Settings.OpenToCategory` mit der Kategorie, die der Client „Aktionsleisten“ nennt (`ACTIONBARS_LABEL`, nie eine geratene Nummer), und kehrt beim Schließen von `SettingsPanel` an dieselbe Stelle zurück (`O.Return`). Nicht im Kampf.

## [6.26.10.1] – 2026-10-10

### Behoben

- Gespräche: Leertaste mitten im einlaufenden Text ließ ihn stehen (Beta-Test). `DL.Primary` zeigt jetzt sofort alles statt über den nächsten Takt, `DL.ShowAll` setzt den Verlauf mit Länge 1 statt 0 – Verdacht: Länge 0 nimmt der Client nicht an, `pcall` verschluckte das.

## [6.26.10.0] – 2026-10-10

### Neu

- Zahl der lernbaren Zauber am Sammelknopf der Minikarte (`WeintCodexMinimapAddons`) und am Symbol von WeintCodex (`LibDBIcon10_WeintCodex`): `LU.UpdateBadges` in `ui/levelup.lua`, dieselbe Rechnung wie das Fenster nach dem Aufstieg, am Schalter „Neues beim Lehrer zeigen“. Kennt der Client zu wenig, keine Zahl.
- Abklingzeit-Einstellungen (`CooldownViewerSettings`) in Gold: in `W.WINDOWS` und `LF.HOSTS`; `LF.Cooldown` blendet das Leder (`character-panel-background`) aus und dunkelt die Kopfzeilen der Gruppen (`Options_ListExpand_*`).

### Geändert

- Flüster-Symbol: Standardplatz links an der Minikarte über dem Addon-Knopf (`rel = "Minimap"` in `ui/layout.lua`, neu von `K.ApplyPosition` verstanden), 26 statt 32 Bildpunkte. Gespeicherte Plätze bleiben.

## [6.26.9.4] – 2026-10-10

### Behoben

- Profilfrage bei einem neuen Charakter (Beta-Test: „MUSS die Frage der Profilanlegung kommen“): sie lief nur 2,5 s nach dem Einloggen und wich dem Willkommen aus, das dann noch stand – danach fragte niemand mehr. Jetzt fragt das Schließen des Willkommens (`WL.Close`, nicht vor „Jetzt neu laden“) sofort; `PR.ShouldAsk` verlangt die Oberfläche nicht mehr, das Profil trägt auch den Komfort.

## [6.26.9.3] – 2026-10-10

### Neu

- Weicher Rubrikwechsel (Beta-Test: „die Animation auf alle Punkte in Codex und UI ausweiten“): `Navigation.SwitchTo` blendet `WeintCodex.ContentPanel` ein, `ShowPage` in `ui/options.lua` die neue Seite – über denselben Takt wie das Öffnen (`WeintCodex.FadeIn`). Nicht, solange das Fenster selbst noch einblendet.

## [6.26.9.2] – 2026-10-10

### Behoben

- `/wcui` ging hart auf (Beta-Test): `WeintCodex.SoftWindow` hängte sich vor `frame:SetScript("OnShow", SyncChrome)` ein – `SetScript` ersetzt einen vorher eingehängten Haken. Jetzt danach; der Prüflauf ruft das zuletzt gesetzte `OnShow`.

### Geändert

- Auftritt: Logo 220 → 300 Bildpunkte (`media/ui/logo_512.tga` statt `logo_256.tga`), Schweben 0,95 → 1,35 s.

## [6.26.9.1] – 2026-10-10

### Geändert

- Codex-Fenster und Einstellungen der Oberfläche blenden weich auf (0,2 s, jedes Öffnen über `OnShow`) und zu (0,18 s; Kreuz, `/wc`, `/wcui`, Minikartenknopf über `WeintCodex.FadeHide`). Ein gemeinsamer Takt in `core/ui.lua` (`WeintCodex.SoftWindow`), läuft nur während einer Blende. **Esc schließt sofort** – Esc läuft über `UISpecialFrames` im Code des Spiels; ein eigenes `Hide` dort würde ihn beschmutzen (Taint). Prüflauf: `WeintCodex.NoFade`.
- Auftritt des Gestaltungsmodus (Beta-Test: „Logo etwas größer, etwas länger schweben“): `E.LOGO_BIG` 160 → 220, Schweben 0,55 → 0,95 s (`E.FLY` 1,3 → 1,7).

## [6.26.9.0] – 2026-10-10

### Neu

- Auftritt des Gestaltungsmodus (`ui/editmode.lua`, `E.Intro`/`E.Outro`, Beta-Test: „schön animieren, Logo groß, schwebt an den Reiter“): Einstellungsfenster blendet aus (0,3 s), Logo groß in der Mitte (`media/ui/logo_256.tga`, neu aus `.github/scripts/make_logo.py`), schwebt in 0,55 s weich an seinen Platz am Anfang der Leiste und wird dabei klein, die Leiste blendet ein und gleitet 14 px herab. „Fertig“/Esc: Leiste blendet aus, Fenster weich ein. Ein Rahmen, OnUpdate nur während des Auftritts, keine Tabellen je Bild; im Kampf ohne Auftritt; Abbruch setzt alles ans Ziel (`E.Settle`).

## [6.26.8.0] – 2026-10-10

### Geändert

- Oberfläche je Charakter (Beta-Test: „für jeden einzelnen Charakter entscheiden“): Hauptschalter, gemerktes Layout und gemerkte Spieleinstellungen liegen in `ui.chars[Name-Realm]` (`K.CharState`; `K.UIEnabled`/`K.SetUIEnabled`, `ui/profile.lua` liest dort). Übernahme der Account-Werte von vorher (`ui.enabled`, `ui.before`, `ui.cvars`) nur für Charaktere, die WeintCodex kennt (`K.KnownChar`: Willkommen, Profilfrage, Bestand, Stufe > 1); ist die Stufe beim Laden noch unbekannt, wird nicht entschieden. `ui.enabled` bleibt unberührt. Grenze: Spieleinstellungen, die das Spiel für den Account speichert, teilen sich die Charaktere weiterhin.

### Behoben

- Willkommens-Assistent bei neuem Charakter (Beta-Test: „kommt nicht“): die Antwort galt für den Account (`ui.asked`). Jetzt je Charakter (`ui.welcomed[Name-Realm]`), `ui.asked` bleibt als „Account hat geantwortet“. `WL.Migrate` beim ersten Einloggen nach dem Update: bekannte Charaktere (Profilfrage, `profileOf`, Bestand) und der einloggende ab Stufe 2 gelten als gefragt. `MaybeAsk` fragt jetzt auch bei eingeschalteter Oberfläche; die Profilfrage wartet auf die Antwort dieses Charakters (`WL.Asked`).

## [6.26.7.0] – 2026-10-10

### Geändert

- Prüfung „was braucht die Oberfläche?“ (Beta-Test): alle Seiten unter Komfort hängen am Modul `comfort` (`group = "qol"`) und laufen ohne Hauptschalter; Entfluchen speichert bei `groupframes`, wirkt aber auch an den Rahmen des Spiels. An die Oberfläche gebunden bleiben nur die Module, die Rahmen des Spiels ersetzen (`group = "ui"`: Plaketten, Einheiten-/Gruppenrahmen, Leisten, Minikarte, Chat, Taschen, Questliste) und die Fenster in Gold. Nichts verschoben – die Trennung stimmte; `load_test.lua` hält jetzt fest, dass jeder Schalter im Assistenten eine echte Einstellung außerhalb der Oberflächenmodule ist.
- Willkommens-Assistent (`ui/welcome.lua`) mit allen Komfortfunktionen: acht Schritte (Willkommen, Oberfläche, Anzeigen, Alltag, Kampf und Gruppe, Welt und Karte, Handel und Gespräche, Bereit), `WL.GROUPS`, `WL.HELPERS` mit `group`; Sammelschalter für Geistheiler/Wege/Flugmeister/Reisen (`keys`). Mit Oberfläche ist jeder Helfer vorgewählt („komplettes Programm“), ohne steht er wie gespeichert. Zusammenfassung je Thema („alles“, „nichts“ oder die Namen).
- Neu: Fenster nach dem Stufenaufstieg (`ui/levelup.lua`, Komfort → Anzeigen, Schalter `levelUpPopup`, an; Beta-Test: „Pop-up bei Level Up, wenn neue Zauber lernbar sind, egal ob mit UI oder ohne“). Rechnung wie die Seite „Lehrer“ (`TR.Categorize` mit der Stufe aus `PLAYER_LEVEL_UP`): neu mit dieser Stufe (grün) zuerst, dann von früher Offenes, Kosten, Goldrechnung, Waffenfertigkeiten; nichts lernbar oder Klasse unbekannt → kein Fenster. Auch im Assistenten (Alltag).
- Komfortseiten nach Thema (`QoL.PAGE_ORDER`, `O.SortPages`): Automatik, Anzeigen · Raus da, Automark, Klickzauber, Makros · Karte, Sammeln, Seltene Gegner · Auktionshaus, Flüstern, Gespräche.

## [6.26.6.0] – 2026-10-10

### Geändert

- Gebietstafel auf der Weltkarte (`ui/zoneinfo.lua`) eingeklappt (Beta-Test: „stört, wenn dort eine Quest ist“): auf der Zonenkarte nur die Kopfzeile, so breit wie ihr Text; `OnEnter` klappt Angeln/Kräuter/Erz/Herkunft auf, `OnLeave` zu. Auf dem Kontinent wie bisher ganz.

## [6.26.5.0] – 2026-10-09

### Neu

- Stufen und Sammelberufe auf der Weltkarte (`ui/zoneinfo.lua`, `data/zoneinfo.lua`, Seite „Karte“, an; Beta-Test: „Levelbereich und welche Berufe dort, wie bei Leatrix“). Tafel unten links: Stufenbereich (Farbe nach eigener Stufe), Angeln ab, Kräuter, Erz, Herkunft. Auf dem Kontinent die Zone unter der Maus (`C_Map.GetMapInfoAtPosition`). Stufen und Angeln aus der Tabelle von Leatrix Maps (Classic; vier neue Gebiete nur Stufen, `community`); Kräuter und Erze aus Classic von Hand – **nicht** gegen Forever geprüft.
- Kartensymbole dezenter (Beta-Test: „sehr prägnant“): Geistheiler 20→14, Pfeile 30→22 Bildpunkte, Hof und Rand leiser, Deckkraft 0,8, unter der Maus 1.
- Schadensanzeige: Linksklick auf den Titel öffnet die Messarten als Liste (`MenuUtil.CreateContextMenu`, Radio je Messart, `Win:SetMode`); Rechtsklick und Mausrad blättern weiter (Beta-Test: „direkt per Dropdown statt durchklicken“). Ohne `MenuUtil` wie vorher.
- Acht weitere Schriften für die Spielwelt (Beta-Test: „mehr Schriftarten“): Barlow Condensed, Roboto Condensed, Fira Sans Condensed, Oswald, Rajdhani, Exo 2, Inter – alle OFL, statisch, Umlaute geprüft, Lizenz je Familie in `media/fonts/` – und Arial Narrow aus dem Client (`Fonts\ARIALN.TTF`; fehlt sie, greift der Rückfall in `K.SetFont`). `load_test.lua` prüft je Wahl Datei und Lizenz.

### Behoben

- Harte Kante am Kartenrand (Beta-Test, Wald von Elwynn rechts): `ui/mapreveal.lua` schneidet die aufgedeckten Teile in Stücke, das letzte am Rand ist oft schmal und lag unter `W.MAP_TILE_MIN` – ohne Maske. `MaskTiles` maskiert in der Ebene von `MR.layer` jedes Stück.
- Infozeile unter dem Chat nach dem Einloggen manchmal weg, bis zweimal Enter (Beta-Test). Vermutung: die Eingabezeile hat beim Einloggen kurz den Fokus, das Ende meldet der Client nicht (`OnEditFocusLost` kommt nicht). Der Sekundentakt der Infozeile ruft jetzt auch `CH.UpdateEditState` auf.
- Zielrahmen nach kaltem Einloggen ohne Texte (Beta-Test, Screenshot: Balken da, Name/Stufe/Prozent leer, kommt „nach und nach“). Die eigene Schrift ist beim ersten `SetFont` noch nicht geladen; die Zeile zeichnet dann nichts, auch nicht bei neuem `SetText`. `UF.RedrawTexts` übersprang versteckte Rahmen – das Ziel ist beim Einloggen versteckt. Neu `K.Refont` (SetFont mit Größe+1 und zurück); aufgerufen bei jedem `OnShow` eines Einheitenrahmens und in `UF.RedrawTexts` für alle Rahmen.

## [6.26.4.0] – 2026-10-09

### Geändert

- „Raus da“ außerhalb des Kampfes, gemessen 6.26.3.0: „Treffer gemeldet 4“, aber kein Ton. Vermutung: die Treffer lagen weiter als `FA.OUT_WINDOW` (3 s) auseinander. Fenster jetzt 5 s. Der Bericht nennt zusätzlich die Art des letzten `UNIT_COMBAT` (offen/verdeckt), wie viele andere Arten verworfen wurden und den kürzesten Abstand zweier Treffer – ungeklärt, bis eine Messung das bestätigt.

## [6.26.3.0] – 2026-10-09

### Geändert

- Kalender (`CalendarFrame`, Blizzard_Calendar) in Gold, gemessen mit `/wcui fenster`: neu in `W.WINDOWS` und `LF.HOSTS`. Die Teile sind Bilder per Nummer, kein Atlas – `LF.CALENDAR_FILE` nach den Regeln des Vermächtnisses: Rahmen (235430/235431) weg, Pergament (235428) dunkel, Kante je Tag (235438) und heute (235433) in Gold, Wochentage (`CalendarWeekday%dBackground`) gedämpftes Gold. Feiertagsbilder, Fledermaus-Rahmen und Termine bleiben. Bericht: „Kalender: ausgeblendet · dunkel · Gold“.

## [6.26.2.0] – 2026-10-09

### Behoben

- Gold-Tooltip erschien nicht (Beta-Test: „mit der Maus drüber passiert gar nichts“): `ChatFrame1EditBox` liegt an derselben Stelle wie die Infozeile, mit Deckkraft 0, und fing die Maus ab. `CH.UpdateEditState` schaltet ihre Maus ab, solange die Infozeile zu sehen ist, und beim Schreiben wieder an.

### Geändert

- Kamera, gemessen 6.26.1.0: alle Werte aus `DL.REPAIR` ab Werk, die Kamera folgt trotzdem nicht. Der Bericht nennt jetzt zusätzlich `DL.WATCH` (`cameraView`, `cameraSmoothStyle`, `cameraSmoothTrackingStyle`, `CameraKeepCharacterCentered`, `CameraReduceUnexpectedMovement`, `test_cameraDynamicPitch`, `test_cameraHeadMovementStrength`) mit Wert ab Werk; „Kamera zurücksetzen“ setzt auf Klick auch diese zurück (`DL.RepairCamera(true)`), die Automatik nicht. Ursache weiter ungeklärt.

## [6.26.1.0] – 2026-10-08

### Behoben

- Kamera folgt beim Laufen nicht mehr (Beta-Test: „seit dem Dialogue-Feature … verfolgt die Kamera nicht mehr meinen Char“). Ursache: `PF.Release` gab eine Einstellung nur zurück, wenn der Text gleich war – gesetzt „-1“, der Client meldet „-1.000000“. Der Merker wurde trotzdem gelöscht, die Testeinstellung (am ehesten `test_cameraOverShoulder`, die Schulter der Action Cam) blieb dauerhaft stehen. `PF.Same` vergleicht Zahlen als Zahlen (auch in `PF.SetCVar`).
- `DL.RepairCamera`: setzt `test_cameraOverShoulder`, die drei `test_cameraTargetFocusInteract*` und `cameraZoomSpeed` auf `GetCVarDefault`, einmal je Konto beim Einloggen (`dlgCamRepair`, `DL.REPAIR_VERSION`) und auf Knopfdruck („Kamera zurücksetzen“, Seite Gespräche). Die Schalter gegen Reiseübelkeit fasst sie nicht an. `/wcui prüfen` → Gespräche: Werte und „nicht ab Werk“.

### Technisch

- Prüflauf mit Attrappe, die Zahlen wie der Client mit sechs Stellen zurückgibt; drei Gegenproben gefangen.

## [6.26.0.0] – 2026-10-08

### Neu

- Gold im Tooltip der Chat-Infozeile (Wunsch: „Ausgabe und Einnahme der Sitzung, zusätzlich das Gold aller anderen Charaktere“). `ui/inventory.lua`: `IV.OnMoney` (über `PLAYER_MONEY` und jedes Lesen der Taschen) zählt Einnahmen/Ausgaben seit dem Einloggen (`IV.session`, nur im Speicher) und merkt `c.money`/`c.moneyAt` je Charakter in `SavedData.inventory`. `IV.MoneyLines`/`IV.MoneyTooltip`: Sitzung, eigener Charakter zuerst, dann nach Gold, Summe, Realm wie der Bestand (`invAllRealms`); Charaktere ohne Stand werden gezählt genannt, nie als 0. `ui/chat.lua`: `InfoCell` nimmt als Tooltip auch eine Funktion.

### Technisch

- Prüflauf: Sitzung, Merken, Reihenfolge, Summe, anderer Realm, unbekannt; drei Gegenproben gefangen.

## [6.25.5.0] – 2026-10-08

### Geändert

- Vermächtnis (`LegacySystemFrame`), alle drei Seiten gemessen (Fortschritt, Herausforderungen, Baum): statt einzelner Felder eine Regel je Atlas (`LF.LEGACY_ATLAS`) über das ganze Fenster (`LegacyWalk`, 7 tief, `W.Regions`/`W.Children`, keine Tabellen je Durchlauf). `hide`: Leder der drei Seiten, Metallrahmen der Leisten. `dark` (entsättigt, `LF.DARK` 0.32): offene Karten und ihre Symbolrahmen, Zeilen der Kategorien, Baumkarten, Punkteleiste, Leistengrund. `gold` (`frameAccent`): erreichte Karte und ihr Rahmen, Füllungen, gewählte Zeile, senkrechter Trenner. Bericht: „ausgeblendet · dunkel · Gold“.

## [6.25.4.0] – 2026-10-08

### Behoben

- Berufsfenster, gemessen 6.25.3.0: „2 fremde Bilder ausgeblendet“, aber `ProfessionsFrameNormalTexture` (130841) und `ProfessionsFrameIconTexture` je einmal noch sichtbar – zwei Knöpfe tragen dieselben Namen, `_G` kennt nur einen. `PR.CleanOutputIcon` läuft jetzt die ganze `CraftingPage` ab (ohne `RecipeList`, 4 tief, `W.Regions`/`W.Children`, ohne Tabellen je Durchlauf) und blendet jedes Bild mit genau diesem Namen aus.

### Neu

- Vermächtnis (`LegacySystemFrame`), gemessen 6.25.3.0: Rahmen und Reiter waren weg, Inhalt unverändert. `LF.Legacy`: `RewardTrackPage.Background` (Leder) und `ProgressBarFrame` (Metall) aus, `ProgressBarBackground` dunkel (`surface1`), Füllung in `frameAccent`. Zeile „Vermächtnis“ in `/wcui fenster`.

## [6.25.3.0] – 2026-10-08

### Behoben

- Client-Update (Build 70291): Charakterfenster zeigte einen hellen Streifen oben (`PaperDollFrame.TopBackgroundStripHost`: Bild 374155, `_UI-Frame-InnerTopTile`) – Bilder ausgeblendet (`CS.HideTopStrip`, Zeile im Bericht).
- Berufsfenster: am Rezeptsymbol (`SchematicForm.OutputIcon`) neu ein dunkles Fach (Bild 130841, `ProfessionsFrameNormalTexture`) und eine Farbfläche (`ProfessionsFrameIconTexture`) – ausgeblendet (`PR.CleanOutputIcon`); `.Icon`/`.IconBorder` bleiben, auch wenn sie so heißen.
- Raus da außerhalb des Kampfes, gemessen 6.25.2.0: „Blicke aufs Leben 228 · verdeckt 228“ – das eigene Leben kommt auf Forever auch ohne Kampf verdeckt. Dazu jetzt `UNIT_COMBAT` (Art offen „WOUND“ oder verdeckt = Treffer), gleiche Regel: zwei binnen 3 s. Zähler „Treffer gemeldet“ im Bericht. Ungemessen, ob das Ereignis bei Lagerfeuern kommt.

### Neu

- Fenster in Gold: `LegacySystemFrame` (Vermächtnis/Fortschrittsanzeige, neu mit 70291) in `W.WINDOWS`, `LF.HOSTS` (Stil ruhig), verschiebbar. Inhalt (Karten, Leiste, Krone) unverändert; ungemessen.

## [6.25.2.0] – 2026-10-08

### Behoben

- Raus da außerhalb des Kampfes blieb im Lagerfeuer stumm (Bericht: „außerhalb des Kampfes 0“). Ursache: `UNIT_HEALTH` wurde nur in `Apply` angemeldet, und `Apply` lief nur beim Umschalten, nie beim Einloggen. Jetzt `PLAYER_LOGIN` → `Apply`, und statt des Ereignisses ein eigener Takt (`FA.OUT_TICK` 0,25 s, `FA.outTicker`) – unabhängig davon, ob der Client das Ereignis so nennt.

### Technisch

- `/wcui prüfen` → Raus da: „Takt läuft/steht · Blicke aufs Leben · verdeckt · Verluste“. Prüflauf: Takt startet beim Einloggen und steht abgeschaltet; Gegenprobe (Einloggen ohne `Apply`) gefangen.

## [6.25.1.0] – 2026-10-08

### Neu

- Raus da: vier Töne nach den Arten von GTFO, nachgebaut statt kopiert (Wunsch: „etwas Ähnliches wie GTFO“, Weg 1): `raus` (Standard), `achtung`, `fehler`, `trill` – `media/sounds/`, `.github/scripts/make_sounds.py`.
- Raus da außerhalb des Kampfes (Frage: „im Lagerfeuer kommt der Ton nicht – gewollt?“ – nein, eine Lücke: der vermeidbare Schaden zählt nur im Kampf, und Lagerfeuer/Lava setzen einen nicht in den Kampf). Ersatz: `UNIT_HEALTH` des Spielers außerhalb des Kampfes, Ton, wenn das Leben zweimal binnen `FA.OUT_WINDOW` (3 s) sinkt; einmal (Sturz) nicht. Schalter `fireOutside`, ab Werk an.

### Technisch

- `FA.OnHealth`, Zähler „außerhalb des Kampfes“ in `/wcui prüfen`. Prüflauf: zweiter Verlust → Ton, erster und nach Pause nicht, im Kampf nicht, abgestellt nicht; drei Gegenproben gefangen (eine erst nach Schärfen des Tests). Ungemessen: ob Lebenswerte außerhalb des Kampfes auf Forever offen kommen – geheim heißt stumm, nie geraten.

## [6.25.0.0] – 2026-10-08

### Neu

- Seite **Taschen** im Codex (Spalte Leveln, nach Berufe), statt des Fensters aus 6.24 (Wunsch: „standardmäßig in WeintCodex … kein neues Fenster, sondern ein interaktives Fenster direkt in der Rubrik“; das Fenster lag hinter dem Codex). Charaktere in der Unternavigation, Suche mit Löschknopf (×, auch Esc), Filter, Raster mit Spalten aus der Breite, Detailbereich mit Bankstand und Schaltern (Tooltip, andere Realms).
- Raus da: fünf eigene Alarme als Datei (hoch, tief, dreifach, Hupe, Sirene), „hoch“ ist Standard. Wunsch: „prägnantere Töne, so wie GTFO“ – gerechnet, keine Dateien aus GTFO.
- Sammeln: Haken „Kräuter + Erz im Wechsel“ unter der Überschrift „WeintCodex“ im Aufspürmenü des Spiels; Seite sagt deutlich, dass im Kampf nicht gewechselt wird.
- Minikarte: „Liste nach der Auswahl schließen“ (ab Werk an) – ein Klick auf ein Addon im Sammelknopf klappt die Liste zu.

### Technisch

- `modules/bags.lua` (`WeintCodex.Bags`), Navigationseintrag `taschen` mit `media/icons/nav_taschen.tga` (`.github/scripts/make_nav_taschen.py`); `ui/bagswin.lua` entfernt. `/wc taschen|bestand`, `/wcui taschen` öffnen die Seite. Spalte: `NAV_ITEM_H` 38 → 35, `NAV_GROUP_TOP` 14 → 13 – sonst 0 px Luft (Prüflauf verlangt 40), jetzt 43.
- `IV.Active` hängt nicht mehr am Komfortmodul (nur `invOn`); neu `invTooltip` (`IV.TooltipOn`); die Komfortseite „Bestand“ ist weg, die Werte bleiben im Speicher des Komforts. Der Bestand zeichnet die Seite nach jedem Lesen neu (`BG.Redraw`).
- `FA.SOUNDS` mit `file`, gespielt über `PlaySoundFile` aus `media/sounds/`; Dateien aus `.github/scripts/make_sounds.py` (numpy, soundfile, Ogg Vorbis).
- `GT.HookMenu`: `Menu.ModifyMenu("MENU_MINIMAP_TRACKING", …)`, Zähler in `/wcui prüfen`. Ungemessen, ob Forever das Menü unter dieser Kennung baut.
- `MM.HookClose` hängt an jeden eingesammelten Knopf ein `OnClick`, `addonBagClose`.
- Prüflauf: Seite Taschen (Alle, Charakter, Filter, Suche leeren per × und Esc, Spalten, Detailbereich, ohne Komfort), Tooltip-Schalter, Töne als Datei, Menüeintrag, Sammelknopf schließt / bleibt offen.

## [6.24.0.0] – 2026-10-08

**Bestand aller Charaktere.** Fährst du über einen Gegenstand, steht im Tooltip, welche deiner Charaktere ihn haben und wo – Taschen, Bank, angelegt – samt Summe. Dazu ein eigenes Fenster „Taschen aller Charaktere“ (/wcui taschen oder Komfort → Bestand): links deine Charaktere oder alle zusammen, oben Suche und Filter Taschen, Bank, Angelegt, rechts alles als Symbole mit Anzahl. Mit /wcui bestand <Name> suchst du auch im Chat. Jeder Charakter wird nach dem Einloggen erfasst, seine Bank beim nächsten Besuch. Unter Komfort → Bestand auch für andere Realms.

**Raus da: mehr Töne.** Neun statt drei Warntöne zur Auswahl, alle aus dem Spiel – von Bosswarnung bis Flüstern.

### Technisch

- Beta-Test: „accountweite Taschen“. Neu `ui/inventory.lua` (Seite „Bestand“ im Komfort, `invOn` an, `invAllRealms` aus): je Charakter in `WeintCodex_SavedData.inventory.chars["Realm|Name"]` nur Gegenstandsnummer → Anzahl für Taschen (`C_Container`, 0..NUM_BAG_SLOTS + Reagenzientasche), angelegt (`GetInventoryItemID` 1–19) und Bank (Fach + Taschen, nur zwischen `BANKFRAME_OPENED` und `…CLOSED` – sonst liest der Client sie nicht); Namen aus dem Link für die Suche. Tooltip über `TooltipDataProcessor` (Rückfall `OnTooltipSetItem`), eigener Charakter zuerst, Klassenfarbe, Summe ab zwei. `/wcui bestand` (Stand) und `/wcui bestand <Name>` (Suche, höchstens 40 Treffer). Stand, nicht live; Post und Auktionen zählen nicht. `/wcui prüfen` → „Bestand“.
- Fenster „Taschen aller Charaktere“ (`ui/bagswin.lua`, Wunsch: „eine Option Taschen in WeintCodex, die das managed“): Charakterliste (eigener Realm, mit `invAllRealms` alle), Suche, Filter Taschen/Bank/Angelegt, Raster 12 Spalten mit Anzahl, rollbar; Tooltip des Spiels per `SetItemByID` (mit den Bestandszeilen). Nur Anzeige – für andere Charaktere kann ein Addon nichts bewegen. Fuß sagt „Bank unbekannt“, wenn sie nie offen war. `/wcui taschen`, Knopf auf der Seite „Bestand“. Prüflauf: Alle, ein Charakter, Filter, Suche, unbekannte Auswahl; drei Gegenproben gefangen.
- „Raus da“: neun Töne des Spiels (`FA.ORDER`), je SOUNDKIT-Name mit Zahl als Rückfall.
- Prüfläufe: Bestand (Bank nur offen, Realm, eigener zuerst, Suche, Tooltip, aus) mit fünf Gegenproben; Töne vollständig und ohne Doppel.

## [6.23.4.0] – 2026-10-08

**Gespräche: die Kamera schaut dein Gegenüber an.** Sprichst du jemanden an, schwenkt die Kamera auf ihn – egal, wie du davor stehst. Der Text beginnt schon während der Fahrt und steht jetzt größer in einer Serifenschrift da, wie in einem Buch.

### Technisch

- Beta-Test 6.23.3.0: gemerkter Blick passt nicht, wenn man anders steht; Bild aus DialogueUI als Ziel; Text klein; Text soll während des Zooms starten.
- Blick auf den NPC (`dlgFocus`, ab Werk an, Vorrang vor dem gemerkten Blick): die Ziel-Kamera des Spiels (`test_cameraTargetFocusInteractEnable` = 1, `…StrengthYaw` = 1, `…StrengthPitch` = 0,6) mit `CameraKeepCharacterCentered` und `CameraReduceUnexpectedMovement` = 0 – ohne die greift sie nicht. Alle über `DL.QuietSet` (Wert von vorher gemerkt, Warnung still) und `PF.Release` zurück, auch beim Einloggen nach Absturz. Welche Einstellungen nötig sind, aus dem Verhalten von DialogueUI abgelesen – kein Code übernommen. `/wcui prüfen` zeigt die fünf Werte.
- Text startet nach `DL.TEXT_DELAY` (0,4 s) statt nach der ganzen Kamerafahrt.
- Schrift: Name und Erzähltext in Newsreader (liegt in `media/fonts`, freie Lizenz), Text 17 pt mit 6 px Zeilenabstand, Antworten 15 pt; Fenster 560 px, Bild 60 px.
- Prüflauf: Atemzug statt Kamerafahrt, Fokus gesetzt und zurück, kein gemerkter Blick bei Fokus; vier Gegenproben gefangen (eine erst, nachdem der Prüflauf alle Aufrufe ansah).

## [6.23.3.0] – 2026-10-08

**Gespräche: dein Blickwinkel.** Stell die Kamera einmal so ein, wie sie im Gespräch stehen soll, und drück unter Komfort → Gespräche auf „Diesen Blick merken“. Ab dann gleitet sie bei jedem Gespräch in genau diesen Blick und danach zurück in deinen alten. Der Text wartet, bis sie angekommen ist.

### Technisch

- Beta-Test 6.23.2.3: Text nach der Kamera bestätigt; Wunsch: fester Blickwinkel wie auf dem Bild. Einen Winkel ausrechnen geht nicht (Lage des NPCs und Richtung der Kamera bekommen Addons nicht). Statt dessen die Ansichten des Spiels: `DL.RememberView` → `SaveView(5)`; im Gespräch `SaveView(4)` (Blick von vorher) und `SetView(5)`, danach `SetView(4)`. Belegt die Ansichten 4 und 5 des Spiels; gilt relativ zum Charakter. Text wartet `DL.VIEW_TIME` (1,5 s) aufs Gleiten. Mit gemerktem Blick keine Schulterkamera (sie verschöbe ihn). Schalter `dlgView` (an, wirkt erst mit gemerktem Blick), `/wcui prüfen` zeigt den Stand.
- Prüflauf „Gespräche 3“ mit vier Gegenproben (alten Blick sichern, zurück, keine Schulter, Warten).

## [6.23.2.3] – 2026-10-08

**Gespräche: kein Vorblitzen mehr.** Sprachst du jemanden ein zweites Mal an, stand der Text kurz ganz da und lief dann neu ein. Jetzt bleibt er unsichtbar, bis die Kamera da ist, und erscheint Zeichen für Zeichen. Die Leertaste zeigt ihn sofort, auch während die Kamera noch fährt.

### Technisch

- Beta-Test 6.23.2.2: nach Tempo ändern und erneutem Ansprechen Text erst ganz, dann Kamera, dann neu einlaufend. Vom letzten Gespräch steht „alles sichtbar“ (`DL.ShowAll`); der Verlauf auf 0 griff offenbar erst nach dem neuen Text. Jetzt Textfeld `SetAlpha(0)` beim Aufbau und während des Wartens auf die Kamera zusätzlich jedes Bild Verlauf 0; sichtbar erst mit dem ersten Zeichen. Leertaste beendet auch das Warten (`camWait`). Ursache im Spiel nicht gemessen – der Fix hält in beiden Fällen.
- Prüflauf: zweites Ansprechen unsichtbar bis zur Kamera, danach sichtbar, Leertaste während der Fahrt; drei Gegenproben gefangen (die dritte erst mit eigenem Prüfschritt).

## [6.23.2.2] – 2026-10-08

**Gespräche: abgabebereit auf einen Blick.** Quests, die du abgeben kannst, stehen golden mit grünem „Abgeben“ da, laufende grau mit „Läuft noch“, neue mit „Neu“. Die kurze Meldung des Spiels zur Testeinstellung beim ersten Gespräch schließt sich jetzt selbst und stört das Ausblenden nicht mehr. Die Kamera hält ab Werk 6 Meter Abstand.

### Technisch

- Beta-Test 6.23.2.1: Kamera gemessen von 21,9 auf 4,0 in 3 s (0,5 s: 17,8 · 1 s: 13,8 · 2 s: 5,8) – sie fährt sofort los. Alles ausgeblendet wie gewünscht.
- Warnung zur Testeinstellung kam beim ersten Gespräch trotz abgemeldetem `EXPERIMENTAL_CVAR_WARNING` als Dialog und holte über den Dialog-Schutz die Oberfläche zurück. `DL.OnPopup` (an `StaticPopup1–4`) schließt sie (`which` = Warnung oder enthält „EXPERIMENTAL“), zählt sie in `/wcui prüfen` und lässt die Oberfläche aus; jeder andere Dialog holt sie weiter sofort zurück.
- Status der Zeilen (`DL.LOOK`): abgabebereit Gold + „Abgeben“ grün, läuft grau + „Läuft noch“, neu Gold + „Neu“; im Questgruß aus der zweiten Rückgabe von `GetActiveTitle`, ohne Antwort kein Etikett.
- `dlgCamDist` ab Werk 6 m.
- Prüflauf: Warnung still, Status unterscheidbar, laufende nicht als abgabebereit; zwei Gegenproben gefangen (die zweite erst mit einer laufenden Quest im Prüflauf).

## [6.23.2.1] – 2026-10-08

**Gespräche: der Text bleibt stehen.** Nach dem Einlaufen verschwand der Text bis auf die ersten Worte – jetzt steht er ganz da. Beim Ausblenden verschwinden auch die Porträts der Rahmen und die Minikarte mit Spielerpfeil und Symbolen; nach dem Gespräch kommen sie zurück.

### Technisch

- Beta-Test 6.23.2.0, Bild: nach dem Einlaufen nur „Ich kenne die W…“. Das Ende rief `SetAlphaGradient(0, 0)` – „ab Zeichen 0 nichts“. Jetzt `DL.ShowAll` mit dem Verlauf hinter dem letzten Zeichen (`DL.ALL`), auch ohne Einlaufen.
- Porträts (3D-Modelle) und Minikarte (Spielerpfeil, Symbole) folgen der Durchsichtigkeit von `UIParent` nicht. Neu `K.TrackModel` (`ui/kit.lua`), die Modelle der Einheitenrahmen melden sich an; `DL.HideExtras` versteckt sie und `MinimapCluster`/`Minimap` auf halbem Weg des Ausblendens, `DL.ShowExtras` zeigt nur die vorher sichtbaren zurück.
- Prüflauf: Text am Ende ganz, Modell und Minikarte weg und zurück; drei Gegenproben gefangen.

## [6.23.2.0] – 2026-10-08

**Gespräche zum Eintauchen.** Sprichst du einen NPC an, blendet die Oberfläche langsam aus – nur das Gespräch bleibt, mit dem Bild des NPCs im goldenen Ring, Zierlinien und Antworten als Karten. Der Text läuft erst ein, wenn die Kamera angekommen ist, im Tempo, das du unter Komfort → Gespräche einstellst. Danach kommen Leisten und Rahmen sanft zurück; im Kampf oder bei einer Rückfrage des Spiels sofort.

### Technisch

- Beta-Test 6.23.1.1, Bild: Text fertig, Kamera noch weit weg; „alles ausblenden außer Questtext“, „schöner, für Rollenspieler“, Tempo des Textes einstellbar.
- `ui/dialogue.lua`: Text wartet, bis `GetCameraZoom` am Ziel ist (höchstens `DL.CAM_MAX` 3 s); Tempo `dlgSpeed` (10–120 Zeichen/s, ab Werk 35). Messung in `/wcui prüfen`: Abstand beim Start und nach 0,5/1/2/3 s.
- Oberfläche ausblenden (`dlgFade`, ab Werk an): `UIParent` weich auf 0 (0,8 s), danach zurück (0,5 s). Fenster und Tooltip (`WeintCodexDialogueTip`) ohne Elternteil, Maßstab von `UIParent` übernommen. Nie im Kampf; `PLAYER_REGEN_DISABLED` und `StaticPopup1–4` holen sie sofort zurück, ebenso Scheitern und Ausschalten.
- Gestaltung: 500 px, Bild des NPCs (`SetPortraitTexture`) rund maskiert mit eigenem `disc` im goldenen Ring, Name 18 pt, Titel in Versalien, Zierlinie Linie–Raute–Linie mit Verlauf, Text 14 pt mit Zeilenabstand, Antworten als Karten mit Zahl im Rahmen und goldener Kante beim Überfahren, Belohnungen in Rahmen, Knöpfe mit Fläche, Fenster blendet ein. Alles Gold (`frameAccent`).
- Prüflauf „Gespräche 2“ mit sieben Gegenproben (Warten, Höchstwartezeit, Tempo, Kampf, Dialog, nicht im Kampf, weiches Ausblenden).

## [6.23.1.1] – 2026-10-08

**Gespräche: nur noch ein Fenster.** Beim Questgeber ging zusätzlich das Fenster des Spiels auf – jetzt nicht mehr. Das Gesprächsfenster steht ab Werk dort, wo sonst das Questfenster steht, und merkt sich, wohin du es ziehst. Die Kamera fährt sofort und langsamer heran, der NPC rückt nach rechts, weg vom Fenster.

### Technisch

- Beta-Test 6.23.1.0, Bild: altes Gesprächsfenster links und neues zugleich. Auf dem neuen Client öffnet `CustomGossipFrameManager` das Gespräch, nicht `GossipFrame` – jetzt in `DL.EVENTS`. Zeigt sich ein Fenster des Spiels trotzdem, zählt `/wcui prüfen` es („Fenster des Spiels trotzdem offen“).
- Platz: ab Werk oben links wie das Questfenster (`DL.HOME`, 16/−116), gezogen in `dlgPos` gemerkt; Knopf „Zurück an den Platz des Questfensters“. Schulter darum −1,0 (NPC nach rechts).
- Kamera: `DL.CamIn` vor dem Aufbau statt danach; `cameraZoomSpeed` = 8 für das Gespräch über `PF.SetCVar`, 2 s nach dem Ende über `PF.Release` zurück (das Herauszoomen bleibt sanft), auch nach Absturz beim Einloggen.
- Prüflauf: Verwalter abgemeldet, Tempo gesetzt und erst nach dem Herauszoomen zurück; drei Gegenproben gefangen (die erste erst, nachdem der Prüflauf die Ereignisse des Verwalters fest anmeldet).

## [6.23.1.0] – 2026-10-08

**Gespräche: die Kamera kommt näher.** Sprichst du einen NPC an, fährt die Kamera heran und rückt ihn neben das Gesprächsfenster – nach dem Gespräch zurück auf deinen Abstand. Wechselst du nur vom Gespräch in den Questtext, bleibt sie nah; hast du selbst weiter herausgezoomt, bleibt es so. Abstand unter Komfort → Gespräche.

### Technisch

- Beta-Test 6.23.0.0: „reinzoomen der Kamera und automatisch rauszoomen“. `ui/dialogue.lua`: `DL.CamIn` beim ersten Fenster (`GetCameraZoom`, `CameraZoomIn` auf `dlgCamDist`, ab Werk 4 m, 2–10), `DL.CamOut` erst `DL.CAM_WAIT` (0,3 s) nach dem Schließen und nur ohne neues Fenster (Zustandswechsel schließen kurz); zurück nur, wenn der Spieler nicht selbst weiter herausgezoomt hat. Auf Wunsch des Spielers auch die Schulterkamera (`dlgShoulder`, ab Werk an): `test_cameraOverShoulder` = 1,5 über `PF.SetCVar` (Wert von vorher gemerkt), zurück über `PF.Release`, auch beim Einloggen nach einem Absturz. Die Warnung des Spiels zu Testeinstellungen (`EXPERIMENTAL_CVAR_WARNING` an `UIParent`) wird nur für diesen Aufruf abgemeldet, 0,5 s später wieder angemeldet und ein offenes Fenster geschlossen; die Seite sagt, dass es eine Testeinstellung ist. Prüflauf mit sechs Gegenproben (Wechsel, eigener Abstand, schon nah, Warnung zurück, Warnung still, Schulter zurück) gefangen; ungemessen im Spiel.

## [6.23.0.0] – 2026-10-08

**Gespräche im Codex-Stil.** Unter Komfort → Gespräche: Gespräche mit NPCs und Questtexte erscheinen in einem ruhigen Fenster neben der Mitte. Zahlen 1–9 wählen eine Antwort oder Belohnung, die Leertaste nimmt an oder schließt ab, Esc beendet das Gespräch. Belohnungen, Gold und Erfahrung stehen auf einen Blick da, der Text läuft auf Wunsch Zeichen für Zeichen ein.

### Technisch

- Beta-Test: „so etwas wie DialogueUI, nur im Codex-Stil“. Neu `ui/dialogue.lua` (Seite „Gespräche“ im Komfort, `dlgOn` ab Werk aus, `dlgKeys`, `dlgType`, `dlgScale`). Nach dem **Verhalten** von DialogueUI – das Paket nennt keine Lizenz, also kein Code, keine Bilder, keine Klänge. `GossipFrame`/`QuestFrame` werden ihre Ereignisse abgemeldet (`DL.TakeOver`) und beim Ausschalten oder Scheitern genau diese wieder angemeldet (`DL.Release`), ohne Neuladen. Gewählt wird über dieselben Aufrufe wie im Spiel (`C_GossipInfo.SelectOption`/`SelectAvailableQuest`/`SelectActiveQuest`, `SelectAvailableQuest(i)` im Questgruß, `AcceptQuest`, `CompleteQuest`, `GetQuestReward`). Gold (`frameAccent`), weil Gespräche nicht zur Klasse gehören. Tasten über `SetPropagateKeyboardInput`, im Kampf aus. Einlaufen über `SetAlphaGradient`, falls der Client es kennt. `/wcui prüfen` → „Gespräche“. Ungemessen auf Forever: alles davon. Prüflauf mit vier Gegenproben (Reihenfolge der Optionen, Rückgabe der Ereignisse, Belohnung vor dem Abschließen, gewählte Option) gefangen.

## [6.22.0.2] – 2026-10-08

**Geistheiler und Pfeile wieder überall sichtbar.** Mitten in einem Gebiet lagen sie unter den Bildern der erkundeten Gegenden – mit der Maus fand man sie, sehen konnte man sie nicht. Jetzt liegen sie obenauf, auf jeder Karte; die Instanzeingänge auch.

### Technisch

- Beta-Test 6.22.0.1 (Eschental): von sieben Geistheilern nur die zwei am Kartenrand sichtbar, die übrigen nur per Tooltip; ebenso die Pfeile im Inneren. Ort der Daten gegen das Bild gehalten: sichtbar ist nur, was außerhalb der Gebietsbilder liegt. Die erkundeten Gebiete (`MapExplorationPinTemplate`) liegen höher als Fläche + 1490/1500. Neu `ME.BaseLevel` (`ui/mapentrances.lua`): höchste Nadel dieser Art über `EnumeratePinsByTemplate` und die Schicht von „Ganze Karte“, + 20, gemeinsam für `ui/mapmarks.lua` und die Eingänge (+ 10); einmal je Sekunde, ohne neue Tabellen im Takt. `/wcui prüfen` zeigt die Ebenen. Prüflauf mit Gebietsnadel auf Fläche + 3000; Gegenprobe (alte Ebene) gefangen.
- Messung eingetragen: Suche wechseln ist auf Forever erlaubt (6.22.0.1, 20 Wechsel, gesperrt 0).

## [6.22.0.1] – 2026-10-08

**Kräuter und Erz im Wechsel ohne Fehlermeldung.** Der Wechsel brach mit einer Lua-Fehlermeldung ab, sobald du nicht gerade gezaubert hast – also fast immer. Jetzt wechselt er wirklich.

### Technisch

- Beta-Test 6.22.0.0: `gathertrack.lua:126: bad argument #1 to 'type' (value expected)`, 20×. `UnitCastingInfo`/`UnitChannelInfo` geben ohne Zauber **keinen** Wert zurück (nicht `nil`); `type(f())` bricht dann ab. Erst in eine Variable. Die Attrappe im Prüflauf gab `nil` zurück und verdeckte es – sie gibt jetzt nichts zurück wie das Spiel; Prüflauf deckt auch die Pause beim Zaubern ab. Gegenprobe (alter Code) fällt mit derselben Meldung wie im Spiel.

## [6.22.0.0] – 2026-10-08

**Kräuter und Erz zugleich suchen.** Unter Komfort → Sammeln wechselt WeintCodex außerhalb des Kampfes zwischen Kräuter- und Mineraliensuche, ab Werk alle 2 Sekunden. Im Kampf und beim Zaubern macht es Pause. Lässt das Spiel den Wechsel nicht zu, schaltet er sich ab und sagt es dir.

### Technisch

- Beta-Test 6.21.2.0: beide Suchen zugleich. Neu `ui/gathertrack.lua` (Seite „Sammeln“ im Komfort, `gatherSwap`/`gatherEvery`): Takt über `C_Minimap.SetTracking` (Rückfall `SetTracking`), Suchen über die Zauber 2383/2580 bzw. deren Namen; Pause im Kampf, tot, beim Zaubern. Nicht unter 1,5 s (globale Abklingzeit); gewünscht waren 0,5 s. Ungemessen, ob Forever den Wechsel von Addons zulässt: `ADDON_ACTION_BLOCKED/FORBIDDEN` bis 0,5 s nach einem Wechsel oder dreimal ohne Wirkung schaltet ab; `/wcui prüfen` → „Sammeln“. Eigene Symbole für Kraut und Erz auf der Minikarte gehen nicht: die Punkte zeichnet das Spiel, Lage und Art erfahren Addons nicht. Prüflauf mit drei Gegenproben (Kampfpause, Mindesttakt, Abschalten ohne Wirkung) gefangen.

## [6.21.2.0] – 2026-10-08

**Kontinentkarte aufgeräumt.** Auf Kalimdor und den Östlichen Königreichen im Ganzen stehen nur noch Schiffe, Zeppeline, Trams und Portale. Geistheiler, Pfeile und Flugmeister siehst du, sobald du in ein Gebiet hineingehst.

### Technisch

- Beta-Test 6.21.1.2: „wenn ich die Map groß mache … nur die Schiffsrouten“. `ui/mapmarks.lua` `AddZone` nimmt auf dem Kontinent (`small`) nur noch `travel`; der Schalter heißt „Reisen auch auf der Kontinentkarte“. Prüflauf verlangt dort nur Reisen; Gegenprobe (Geistheiler zurück) gefangen.

## [6.21.1.2] – 2026-10-08

**Kontinentkarte: Symbole an der richtigen Stelle.** Geistheiler, Pfeile, Flugmeister und Reisen standen auf Kalimdor und den Östlichen Königreichen zusammengedrängt am linken Rand. Jetzt stehen sie dort, wo sie hingehören.

### Technisch

- Beta-Test 6.21.1.1: auf dem Kontinent alle Symbole in einer Spalte links. `ui/mapmarks.lua` verkleinert die Symbole dort mit `SetScale(MK.SMALL / s)` – der Abstand von `SetPoint` gilt aber im Maßstab des Rahmens selbst, also landete alles bei 70 % des Wegs von der linken oberen Ecke. Jetzt wird der Abstand durch denselben Faktor geteilt. Prüflauf hält Maßstab × Abstand gegen die Lage; Gegenprobe gefangen.

## [6.21.1.1] – 2026-10-08

**Kein Absturz mehr an der Karte.** Mit vielen Kartensymbolen (Geistheiler, Flugmeister, Reisen auf der Kontinentkarte) stürzte das Spiel ab. Behoben.

### Technisch

- Beta-Test 6.21.1.0: Absturz des Clients („Assertion failure! L->top < L->ci->top“, lapi.c) beim Einstellen der Karte. Ursache laut Stapel: der Fensterdurchlauf (`W.SoftMap` → `W.Children`) las die Fläche der Weltkarte mit `pcall(f:GetChildren())` – mit über zweihundert eigenen Symbolen als Kindern lief der Stapel des Clients über. Zwei Riegel: die Symbole hängen jetzt in **einem** Rahmen auf der Fläche (`MK.Holder`); `W.Regions`/`W.Children` lesen keinen Rahmen mit mehr als `W.MAX_KIDS` = 100 Kindern oder Flächen (gezählt in `W.tooMany`).
- Lehre: kein Rahmen mit Hunderten Kindern dort, wo ein Durchlauf `GetChildren` liest.

## [6.21.1.0] – 2026-10-07

**Neu im Komfort: Raus da!** Ein Warnton, sobald du in etwas stehst, das dir schadet und dem man ausweichen kann – nicht nur Feuer, alles am Boden, dazu Kegel und Wellen vor dem Gegner. Drei Töne zur Wahl, höchstens einer je Sekunde. Einschalten unter Komfort → Raus da.

**Die ganze Welt auf der Karte.** Neben Geistheilern und Übergängen zeigt die Karte auf Wunsch Flugmeister, Schiffe, Zeppeline, Trams und Portale – in allen Gebieten und jetzt auch auf der Kontinentkarte. Ab Werk nur deine Fraktion und die neutralen; einstellbar unter Komfort → Karte.

**Deine eigene Farbe.** Unter „Farbe der Oberfläche“ gibt es jetzt neben Klassenfarbe und Lila eine eigene Farbe zum Aussuchen. Sie gilt nach dem Neuladen.

### Technisch

- **Warnton** (`ui/firealarm.lua`, Seite „Feuer“, `fireAlarm` ab Werk aus, `fireSound`): Verhalten wie GTFO, ohne Code und ohne Zauberliste. Addons haben kein Kampflog; statt dessen fragt der Takt im Kampf (0,2 s) die eigene Summe des **vermeidbaren Schadens** aus `C_DamageMeter` (`AvoidableDamageTaken`, Sitzung „Current“). Wächst sie: Ton (`SOUNDKIT` Schlachtzugswarnung/Bereitschaftscheck/Wecker), höchstens einer je Sekunde; Kampfbeginn setzt zurück. Geheime Summe: kein Ton, gezählt – `/wcui prüfen` → „Feuer“. **Ungemessen:** ob die Summe auf Forever im Kampf offen kommt; die Schadensanzeige sah 6.6.2.3 geheime Summen im Kampf. Dann bleibt der Ton stumm.
- **Eigene Farbe** (`general.highlight = "custom"`, `highlightColor`, Vorgabe das Lila über `WeintCodex.VioletRGB`): `K.ResetHighlight` setzt sie mit `SetAccent` – weiter ein Akzent, der Prüflauf hält accent = purple = violet = brandA.
- **Karte azerothweit** (`ui/mapmarks.lua`): Bestand aller 50 Karten erweitert um 65 Flugmeister (Fraktion) und 28 Reisen (Schiff, Zeppelin, Tram, Portal; Fraktion, Zielkarte – Name vom Client); `mapFlight`, `mapTravel`, `mapMarksOther` (ab Werk nur eigene + neutrale), `mapMarksContinent` (ab Werk an: jede Zone unter dem Kontinent über `GetMapRectOnMap`, Symbole auf 70 %). Farben `GameColors.alliance`/`horde`/`neutral`. Seite „Raus da“ statt „Feuer“ – es geht um allen vermeidbaren Schaden.
- 7 Gegenproben, alle gefangen.

## [6.21.0.1] – 2026-10-07

**Geistheiler und Pfeile auf der Karte besser zu sehen.** Sie sind größer, in hellerem Grün und haben einen hellen Rand – auf dem Grün und Braun der Karte gingen sie vorher unter.

### Technisch

- Beta-Test 6.21.0.0: „Pfeile und Geistheiler sind zwar drin, aber nicht gut zu sehen.“ `ui/mapmarks.lua`: Punkt 14 → 20 px, Pfeil 22 → 30 px; je drei Lagen – dunkler Hof bzw. Schatten, heller Rand (`textBright`), Kern in neuem `GameColors.mapMark` (helleres, satteres Grün statt `friendly`). Schatten und Rand drehen mit dem Pfeil.
- Kontakte: `/wcui fenster` nennt als Abschnitt „Freundesliste 0/2“ – die Verzierung hängt jetzt an der Zeile mit dem Text (6.21.0.0).
- 5 Gegenproben, alle gefangen.

## [6.21.0.0] – 2026-10-07

**Geistheiler und Wege in andere Gebiete auf der Karte.** Auf Wunsch zeigt die Weltkarte, wo Geistheiler stehen (grüner Punkt) und wo der Weg ins nächste Gebiet führt (grüner Pfeil – Maus darauf zeigt, wohin). Einschalten unter Komfort → Karte.

**Mehr vom Kopf im Balken.** Der animierte Kopf im Lebensbalken ist ab Werk weiter herausgezoomt. Wie weit, stellst du unter Feinheiten mit „Kopf im Balken: Abstand“ ein.

**Erklärungen in den Einstellungen ganz lesbar.** Die Sätze unter den Schaltern brachen nach einer Zeile mit „…“ ab. Jetzt stehen sie vollständig da.

**Kontakte: „Freundesliste“ nicht mehr durchgestrichen.** Die Zierlinie lief mitten durch die Überschrift. Jetzt beginnt sie hinter dem Text.

**Herkunft einfacher gesagt.** Wo der Codex sagt, woher Quests, Rezepte, Lehrer, Eingänge oder seltene Gegner stammen, steht jetzt „Wissensstand aus der Beta“. Im Auktionshaus heißt der Schalter „Preise von anderen Auktionshaus-Addons, die wie WeintCodex arbeiten, übernehmen“.

### Technisch

- **Geistheiler und Übergänge** (`ui/mapmarks.lua`, Seite „Karte“, `mapSpirit`/`mapCrossings` ab Werk aus): `data/mapmarks.lua` **erzeugt** von `.github/scripts/import_mapmarks.py` aus der Symboltabelle eines Karten-Addons (nur Lagen) – 103 Geistheiler, 110 Übergänge, vier Pfeile innerhalb einer Karte weggelassen. Name des Ziels vom Client (`C_Map.GetMapInfo`), ohne Namen kein Pfeil. Eigene Rahmen auf der Fläche der Karte wie die Eingänge, unter ihnen, nie `SetMapID` (kein Klick hinüber), nur auf Zonen. Farbe `GameColors.friendly`.
- **Kopf im Balken:** Abstand der Kamera `<einheit>_barCam` (Prozent auf den des Porträts, ab Werk 150, 100–300, `UF.BarCam`).
- **Erläuterungen unter Schaltern** (`core/ui.lua`, `CreateToggle`): Beschriftung und Erläuterung hingen oben links und am Punkt `RIGHT` der Zeile – der liegt in ihrer Mitte und legte die Höhe fest (eine Zeile, dann „…“). Jetzt oben links mit Breite; die Zeile wächst mit (gemessen und geschätzt, das Größere). Alle 900 Texte der Einstellungsseiten mit der echten Schrift nachgemessen: sonst läuft nichts über; die Beschreibung der Gruppenrahmen ging im Seitenkopf in die dritte Zeile – gekürzt, der Prüflauf hält jede auf zwei.
- **Kopfzeile einer Liste** (`W.ListHeader`): Titel ist eine Textzeile **mit** Text (vorher die erste, auch leere – dann standen Raute und Linie am Anfang und liefen durch den Text), die Verzierung beginnt hinter dem letzten Text der Zeile, ohne Text keine. `/wcui fenster` nennt je Abschnitt Titel und Anschluss. Die Ursache ist eine Annahme, nicht gemessen.
- **Herkunft ohne fremde Namen:** Herkunftsangaben, Tooltips, Hinweise, Berichte und die Neuigkeiten nennen kein fremdes Addon mehr als Quelle; die Art der Herkunft bleibt (`community` = „Unbestätigt“). Ältere gespeicherte Angaben beim Teilen von Preisen werden beim Zeigen übersetzt (`AS.ViaName`). Der Prüflauf sucht in jeder Zeichenkette außerhalb von Kommentaren danach.
- 24 Gegenproben, alle gefangen – eine erst nach geschärfter Prüfung (nur Pfeile, Geistheiler aus). Die Prüfung der Seitenköpfe zählte erst Zeichen und ließ die alte, dreizeilige Beschreibung durch; jetzt bricht sie nach Wörtern um (6 px je Zeichen), dafür sind zwei Beschreibungen kürzer.

## [6.20.0.0] – 2026-10-07

**Neu im Komfort: Instanzeingänge auf der Karte.** Öffnest du die Weltkarte, steht an jedem Dungeoneingang, den der Codex kennt, ein Symbol – auch auf der Karte von Kalimdor und den Östlichen Königreichen. Maus darauf zeigt Dungeon und Stufe, ein Klick schlägt ihn im Codex auf. Einschalten unter Komfort → Karte.

**Die ganze Karte auf einen Blick.** Auf Wunsch zeigt die Weltkarte auch die Gebiete, in denen du noch nicht warst – abgedunkelt, damit du siehst, wo du noch hin musst. Passt eine Zone nicht zu dem, was du schon erkundet hast, bleibt sie, wie sie ist.

**Der Kopf im Balken.** Spieler- und Zielrahmen können das Porträt jetzt auch animiert im Lebensbalken zeigen – halb durchsichtig hinter Namen und Werten. Einstellen unter Einheitenrahmen → Porträt → „Im Balken (animiert)“, die Deckkraft unter Feinheiten.

**Das neue Kontaktfenster im Codex-Stil.** Das Spiel hat die Kontakte neu gebaut – jetzt sehen sie wieder aus wie die anderen Fenster: ruhiger Grund statt Metall, die Reiter rechts als Kacheln, der gewählte in Gold, Suche und Status flach. Ziehen kannst du es auch.

**Die Marke aus dem Codex bleibt.** „Eingang auf der Karte“ auf einer Dungeonseite setzt weiter die große Marke wie bisher.

### Technisch

- **Kontakte neu** (`ui/friends.lua`, Beta-Test: „Blizzard hat das Kontaktfenster neu gemacht“): `SocialUIFrame` in `W.WINDOWS`, `MW.WINDOWS` und den Fenstern in Gold (`ui/calm.lua`); eigene Teile als zweites Baustein-Fenster `FR.Social` (Tiefe 3): Symbol, Verlauf oben/unten, Band hinter der BattleTag, Linien um die Liste weg; der blaue Kasten eine Leiste ohne Rand (`strip`), Status und Suchfeld flach. Filterknopf und Karten je Freund bleiben. Metall, roter Knopf und Seitenreiter nimmt der allgemeine Durchlauf – sie standen im Bericht schon als „SOLLTE WEG SEIN“. `FriendsFrame` bleibt eingetragen. 12 Gegenproben, alle gefangen – eine erst nach geschärfter Prüfung (Karten der Liste werden im Takt nicht abgelaufen).
- Ungemessen: die Reiter „Kürzliche Verbündete“, „Schlachtzug“, „Anfragen“ des neuen Fensters.
- **Porträt im Balken** (`ui/unitframes.lua`, Wunsch des Spielers „wie bei ElvUI“, nur das Verhalten): neue Porträt-Art `bar` für Spieler und Ziel (`UF.PortraitItems`). Ein zweites `PlayerModel` (`_barModel`) über dem ganzen Lebensbalken, Ebene Balken + 1 – über der Füllung, unter Heilung/Schild und Text; Kamera wie beim Porträt, die Bewegung zeichnet der Client. Deckkraft `<einheit>_barAlpha` (35 %, Feinheiten; `SetAlpha` und, wo es das gibt, `SetModelAlpha`). Balken über die ganze Breite. Außer Sichtweite, ohne Modelldatei (0,4 s nach `SetUnit`) und im Testmodus des Ziels kein Kopf. 11 Gegenproben, alle gefangen – zwei erst nach geschärfter Prüfung (Testmodus beim Neuzeichnen, kein Bild nebenbei).

- **Karte aufdecken** (`ui/mapreveal.lua`, auf der Seite „Karte“: `mapReveal` ab Werk aus, `mapRevealTint` an). Der Client gibt nur erkundete Kartenteile heraus (`C_MapExplorationInfo.GetExploredMapTextures`); die ganze Liste steht in `data/mapreveal.lua` – **erzeugt** von `.github/scripts/import_mapreveal.py` aus der Tabelle „Reveal Data for Forever“ von Leatrix Maps 1.60.15 (vom Spieler hochgeladen; nur die Daten – Bildnummern, Größe, Lage –, kein Code; eine Lizenzdatei liegt dem Addon nicht bei). 44 Zonen, 569 Teile; das Skript prüft, dass jedes Teil so viele Bilder hat, wie Kacheln zu 256 hineinpassen. Gebaut erst, wenn jemand aufdeckt (`build()`).
- **Gegenprobe im Spiel** (`MR.Check`): die erkundeten Teile, die der Client nennt, gegen die Tabelle – fehlt eins oder trägt es andere Bilder, bleibt die Zone, wie sie ist („passt nicht“, ein falsches Bild wäre eine grüne Fläche); ohne Erkundetes „ungeprüft“, aufgedeckt. `/wcui prüfen` → „Karte“ zählt beides.
- Gezeichnet nur die **unerkundeten** Teile (die erkundeten zeichnet das Spiel), in einem eigenen Rahmen auf der Fläche, auf der Ebene der erkundeten Teile des Spiels (gefunden über `pinTemplate` unter den Kindern der Fläche, nur gelesen); Kacheln zu 256 Zeile für Zeile, der Rest auf die nächste Zweierpotenz zugeschnitten; abgedunkelt auf `MR.TINT` = 0,45. Neu gezeichnet nur bei Zonen- oder Flächenwechsel und `MAP_EXPLORATION_UPDATED`. Ist Leatrix Maps geladen, deckt es auf, WeintCodex nicht.
- 17 Gegenproben für das Aufdecken, 16 gefangen – zwei erst nach geschärfter Prüfung (Kacheln von vorher, Ereignis allein); die übrige ist gleichwertig (Zweierpotenz einer vollen Kachel ist 256).

- Neues `ui/mapentrances.lua` (Seite „Karte“ im Komfort, `mapEntrances` ab Werk aus, `mapContinent` an). Daten: `J.ENTRANCES` (Abgleich mit ForeverGuide, 6.14.0.0, `community`) – 22 Eingänge an 20 Stellen; Eingänge an derselben Stelle (Schwarzfels: Tiefen, untere und obere Spitze) werden ein Symbol mit allen Namen im Tooltip (`ME.Spots`).
- Wie die Marke (`modules/questmap.lua`, 6.6.0.1): eigene Rahmen auf der Fläche der Karte (`QM.Canvas`, jetzt nach außen gegeben, ebenso `QM.CurrentMap`), Kehrwert des Zooms, nie `AddDataProvider`, nie in Rahmen des Spiels geschrieben. Taktgeber als Kind der Weltkarte (läuft nur, solange sie offen ist); die Liste je Karte entsteht beim Wechsel (`ME.ForMap`, gemerkt), im Takt wird nur gestellt.
- Kontinent: `C_Map.GetMapRectOnMap(Zone, Kontinent)`, nur für Zonen, deren Eltern zum Kontinent führen (`mapType` 2); die Weltkarte als Ganzes bleibt leer. Liefert `C_EncounterJournal.GetDungeonEntrancesForMap` etwas, zeigt das Spiel selbst Eingänge – dann bleiben unsere auf dieser Karte weg.
- Symbol aus eigenen Bildern (`disc`, `icon_gate`), neutral statt Akzent: die Karte ist mit der Oberfläche ein Fenster in Gold.
- `/wcui prüfen` → „Karte“: Bestand, ob der Client Kontinent-Rechteck und eigene Eingänge kennt, was zuletzt gezeigt wurde.
- 17 Gegenproben, alle gefangen – vier erst nach geschärfter Prüfung (nur Kontinente, Zonen nach Eltern, Zoom, neue Fläche).
- Darin auch 6.19.1.3 (nie einzeln veröffentlicht).



**Flüstern: kein „r“ mehr in der Chatzeile.** Nach der Taste „Antworten“ stand der Buchstabe der Taste schon in der Zeile. Jetzt ist sie leer und bereit für deine Antwort.

### Technisch

- Beta-Test 6.19.1.2: „wenn ich r drücke, ist im Chat auch schon direkt r im Eingabefenster“. `MS.OnReply` lief hinter `ChatFrame_ReplyTell` noch während des Tastendrucks und öffnete die Chatzeile mit „/w Name“ sofort – das Zeichen der Taste kam danach und landete in ihr (mit „Direkt senden“ ebenso in der Antwortzeile des Fensters). Jetzt öffnet die Taste das Fenster sofort, die Chatzeile bzw. den Fokus aber erst im nächsten Bild (`C_Timer.After(0, …)`); „/w Name“ ersetzt dann, was darin steht. Ist der Helfer bis dahin aus oder das Gespräch geschlossen, passiert nichts.
- Prüflauf mit einem Zeitgeber, den der Test selbst auslöst: im Augenblick der Taste weder Chatzeile noch Fokus, im nächsten Bild beides. 5 Gegenproben, alle gefangen – eine erst nach geschärfter Prüfung (abgeschaltet zwischen Taste und nächstem Bild).
- Ungemessen: ob ein Bild auf Forever reicht. Steht das „r“ weiter da, muss die Wartezeit länger werden.



**Flüstern: die Taste „Antworten“ öffnet das Fenster.** Drückst du R (oder deine Taste dafür), geht das Gespräch mit dem auf, der dir zuletzt geflüstert hat – auch im Kampf. Die Chatzeile zielt dabei auf ihn, auch wenn das Flüstern nicht im Chat stand.

### Technisch

- `hooksecurefunc` hinter `ChatFrame_ReplyTell` (und `ChatFrameUtil.ReplyTell`, wo es das gibt) → `MS.OnReply`: Fenster beim zuletzt Flüsternden (`MS.lastIn`, nur eingehend, nur Gelesenes), ausdrücklich, also auch im Kampf und als gelesen. Das Spiel kennt bei verborgenem Flüstern einen alten Namen oder keinen; zielt die offene Chatzeile (`ChatEdit_GetActiveWindow`, Attribute nur gelesen, `MS.EditAimsAt`) woanders hin, öffnet WeintCodex sie neu mit „/w Name“ (`OpenGameReply`, derselbe Weg wie der Klick in die Antwortzeile seit 6.19.0.0; Battle.net `ChatFrame_SendBNetTell`). Mit „Direkt senden“ stattdessen der Fokus in die Antwortzeile des Fensters. Nie `ChatEdit_SetLastTellTarget` (taint).
- Damit ist die Einschränkung aus 6.19.1.0 („R kennt nur, was der Chat zeigte“) aufgehoben, soweit WeintCodex den Absender lesen konnte.
- 13 Gegenproben, alle gefangen – zwei erst nach geschärfter Prüfung (geschlossenes Gespräch, Battle.net-Ziel).



**Flüstern: die Zahl am Symbol.** Ein Punkt in deiner Farbe zeigt, wie viele Nachrichten du noch nicht gelesen hast. Geht das Fenster von selbst auf, bleiben sie ungelesen, bis du mit der Maus darüberfährst, in die Antwortzeile klickst oder das Gespräch wählst.

### Technisch

- **Warum bisher keine Zahl kam** (Beta-Test mit Bild: Symbol nur weiß, keine Zahl): das Fenster ging beim Flüstern von selbst auf, und `MS.Show` setzte das Gespräch dabei auf gelesen – am Symbol stand also nie etwas, außer im Kampf. Jetzt `MS.Show(key, auto)`: von selbst aufgegangen (Flüstern, nach dem Kampf) bleibt Ungelesenes ungelesen. Gelesen (`MS.MarkRead`) wird es, wenn die Maus über dem Fenster liegt (`OnUpdate` nur bei Ungelesenem, alle `MS.SEEN_EVERY` = 0,2 s, ohne Tabellen), beim Klick in die Antwortzeile, bei „Markieren“, beim Wählen des Gesprächs oder Öffnen über Symbol oder Befehl. Solange das offene Gespräch Ungesehenes hat, zählt jede weitere Nachricht dazu.
- **Symbol:** die Zahl steht auf einem Punkt im Akzent (`media/ui/disc.tga`) über der Ecke, ab 100 „99+“; ohne Ungelesenes kein Punkt.
- **Fehler behoben, den der Prüflauf fand:** `MS.SystemTarget` lieferte ohne Muster des Spiels (`ERR_CHAT_PLAYER_NOT_FOUND_S`) `false` statt `nil`, und der Chatfilter fragte `~= nil` – er hätte dann **jede** Systemzeile im Chat verborgen. Jetzt `nil`, der Filter fragt `and true or false`, und das Muster wird neu gebaut, wenn sich die Vorlage des Spiels ändert (vorher blieb ein fehlendes für immer gemerkt).
- 15 Gegenproben, 14 gefangen – drei erst nach geschärfter Prüfung; die eine übrige ist gleichwertig (`~= nil` gegen `and true or false`, seit `SystemTarget` nie `false` liefert).



**Flüstern nur noch im Fenster.** Was dir zugeflüstert wird, steht nicht mehr zusätzlich im Chat – nur im Messenger, mit eigenem Ton. Was das Spiel dem Fenster während einer Sperre nicht verrät, bleibt im Chat, damit nichts verloren geht. Antworte im Fenster: Die Taste R kennt nur, was im Chat stand.

**Im Kampf klappt es ein.** Das Fenster verschwindet, sobald der Kampf beginnt, und geht danach von selbst wieder auf – mit dem, was in der Zwischenzeit kam.

**„/w Name“ öffnet das Gespräch.** Ebenso ein Klick auf einen Namen im Chat. Geschrieben wird weiter in der Chatzeile.

**Neues Symbol:** Ein Klick öffnet die Gespräche jederzeit, die Zahl zeigt Ungelesenes. Fenster und Symbol lassen sich mit der Maus verschieben.

### Technisch

- **Entscheidung geändert** (Beta-Test 6.19.0.1: „Whisper sollen nicht parallel auch im Chat zu sehen sein“): `msgHideChat` (ab Werk an) meldet einen Chatfilter an (`ChatFrameUtil.AddMessageEventFilter`, sonst `ChatFrame_AddMessageEventFilter`) für Flüstern, Battle.net-Flüstern, Abwesend/Beschäftigt und „nicht online“. Er gibt nur `true` zurück – verbirgt, schreibt nie um – und nur für das, was das Fenster selbst liest: Filter und Fenster fragen `MS.Capturable` bzw. `MS.SystemTarget`. Geheimes bleibt im Chat. Ton und blinkendes Symbol macht jetzt `MS.Ping` (höchstens alle 3 s). Die Taste R kennt nur gezeigte Zeilen; den Absender selbst einzutragen hieße, die Chatzeile des Spiels zu verunreinigen (taint) – danach sperrt das Spiel `/cast` aus ihr. Darum nicht.
- **Kampf:** `PLAYER_REGEN_DISABLED` klappt ein offenes Fenster ein (`MS.folded`), `PLAYER_REGEN_ENABLED` öffnet es wieder – mit dem Gespräch aus dem Kampf (`MS.pending`), sonst dem von vorher. `msgCombat` heißt jetzt „Im Kampf offen lassen“.
- **„/w Name“ und Klick auf einen Namen:** `HookScript` auf `OnShow`/`OnTextChanged` der Eingabezeilen und `hooksecurefunc("ChatEdit_UpdateHeader")`; gelesen werden nur `chatType`/`tellTarget` (`MS.OnChatEdit`, einmal je Ziel). Die Zeile wird nie angefasst – der Prüflauf hält fest, dass weder `SetText` noch `Hide`, `ClearFocus` oder `SetFocus` auf ihr laufen.
- **Symbol** `WeintCodexMessengerIcon` (Sprechblase `media/ui/icon_report.tga`, Ungelesene `MS.Unread`), Platz `messengerIcon` in `ui/layout.lua`, abschaltbar (`msgIcon`).
- **Ziehen ohne Gestaltungsmodus:** neues `K.DragToMove(handle, key)` in `ui/kit.lua`, speichert wie der Gestaltungsmodus in `ui.positions`.
- `/wcui prüfen` nennt den Chatfilter. 25 Gegenproben, alle gefangen – drei erst nach geschärfter Prüfung (Wechsel im offenen Fenster, andere Chatarten mit stehengebliebenem Ziel, Battle.net über den Namen).

## [6.19.0.1] – 2026-10-07

**Flüstern: Text markieren und kopieren.** Der Knopf „Markieren“ oben im Fenster zeigt das Gespräch als Text – mit der Maus markieren, Strg+C kopiert, Esc führt zurück.

**Komfort: alle Reiter im Fenster.** Mit „Flüstern“ lief die Reiterleiste über den Rand. Reicht eine Zeile nicht, bricht sie jetzt in eine zweite um.

### Technisch

- **Reiterleiste** (`WeintCodex.CreateSegmentedControl`, Beta-Test mit Bild: der achte Reiter „Flüstern“ stand im Komfort über dem Rand): neues `opts.maxWidth` – reicht die Breite nicht, bricht die Leiste in weitere Zeilen um (je 34 px, `bar.rows`, `bar.segs`); gerechnet mit mindestens `WeintCodex.SEG_CHAR_W` = 7 px je Zeichen, weil die Attrappe 6 px misst und das Spiel mehr. `ui/options.lua` gibt `CONTENT_W` mit und rückt den Inhalt um die echte Höhe der Leiste (`O.tabsBottom`). Nur das Einstellungsfenster nutzt `maxWidth`; Navigation und Dungeonseiten bleiben, wie sie sind.
- **Prüflauf neu:** jede Reiterleiste jedes Moduls passt in `CONTENT_W`, jeder Reiter mindestens so breit wie im Spiel gerechnet, der Inhalt beginnt unter der ganzen Leiste; der Komfort bricht um (zwei Zeilen). Vorher prüfte nichts die Breite – deshalb fiel der achte Reiter erst im Spiel auf.
- **Markieren** (`ui/messenger.lua`): das Nachrichtenfeld des Spiels (`ScrollingMessageFrame`) kann keinen Text markieren. Knopf „Markieren“ tauscht es gegen ein Textfeld nur zum Lesen an derselben Stelle (`MS.SetCopyMode`, `MS.PlainHistory`: ohne Farben, Bilder und Link-Kodes – „[Donnerzorn]“ statt `|Hitem:…|h`); Tippen stellt den Text wieder her, Esc oder der Knopf kehrt zurück.
- 12 Gegenproben, alle gefangen – zwei erst nach geschärfter Prüfung (Breite je Zeichen, Höhe der Leiste).

## [6.19.0.0] – 2026-10-07

**Neu im Komfort: Flüstern wie im Messenger.** Wird dir etwas zugeflüstert, geht ein Fenster auf – links deine Gespräche mit der Zahl ungelesener Nachrichten, rechts der Verlauf in der Klassenfarbe des anderen. Auch Battle.net-Freunde. Im Kampf geht es erst danach auf. Einschalten unter Komfort → Flüstern, jederzeit öffnen mit /wcui flüstern.

**Im Chat bleibt alles, wie es ist.** Jedes Flüstern steht weiter auch dort, und der Verlauf im Fenster gilt nur bis zum Ausloggen – nichts davon wird gespeichert.

**Antworten:** Ein Klick in die Antwortzeile öffnet die Chatzeile mit „/w Name“, Enter sendet. Wer es ausprobieren will: „Direkt aus dem Fenster senden“ – lässt das Spiel es nicht zu, schaltet es sich von selbst wieder ab.

### Technisch

- **Neu** `ui/messenger.lua` (`WeintCodex.UIMessenger`), Seite „Flüstern“ im Komfort (`msgOn`, `msgCombat`, `msgOutgoing`, `msgStamps`, `msgDirect` unter `comfort`, der Helfer ab Werk aus). Nach dem Verhalten von WIM 3.18.1 – WIM ist „All Rights Reserved“, kein Code, keine Bilder, keine Töne daraus.
- **Mit dem Spieler entschieden:** kein Chatfilter, keine Chatzeile wird verändert (Grundsatz); Verlauf nur im Speicher der Sitzung (`MS.conv`, höchstens `MS.MAX_LINES` = 200 Zeilen je Gespräch, `MS.MAX_CONV` = 8 Gespräche) – nie in `WeintCodex_SavedData`, die Datei liest die Companion-App; nur Flüstern und Battle.net-Flüstern.
- **Ereignisse:** `CHAT_MSG_WHISPER(_INFORM)` (GUID an 12. Stelle → Klasse über `GetPlayerInfoByGUID`), `CHAT_MSG_BN_WHISPER(_INFORM)` (Konto an 13. Stelle), `CHAT_MSG_AFK`/`DND` und „nicht online“ (Muster aus `ERR_CHAT_PLAYER_NOT_FOUND_S`) als Zeile in ein offenes Gespräch. Geheimer Text (Sperre des Spiels): nie gelesen, nur gezählt („N während einer Sperre nur im Chat“).
- **Fenster:** Kachel 420 × 260, links die Gespräche (neuestes oben, Ungelesene als Zahl, × schließt), rechts `ScrollingMessageFrame` (Uhrzeit, Name in Klassenfarbe, du im Akzent, Links klickbar, Mausrad), Esc schließt (`UISpecialFrames`), verschieben im Gestaltungsmodus (`messenger` in `ui/layout.lua`). Geht auf, wenn es zu ist – ein neues Flüstern bei offenem Fenster wechselt das Gespräch nicht; im Kampf erst nach `PLAYER_REGEN_ENABLED` (Schalter `msgCombat`).
- **Antworten:** ab Werk öffnet ein Klick in die Antwortzeile die Chatzeile des Spiels (`ChatFrame_OpenChat("/w Name ")` bzw. `ChatFrame_SendBNetTell`) – das Spiel sendet selbst. `msgDirect` (ungemessen) sendet über `C_ChatInfo.SendChatMessage`/`BNSendWhisper`; kommt binnen `MS.BLOCK_WINDOW` = 1 s `ADDON_ACTION_BLOCKED`/`FORBIDDEN` für WeintCodex, schaltet es sich ab, merkt die Messung (`ui.msgDirectBlocked`) und gibt den Text an die Chatzeile.
- **`/wcui flüstern`** öffnet und schließt; **`/wcui prüfen`**: Zeile „Flüstern“ (Wege zum Antworten, direkt senden gemessen gesperrt?, Gespräche, Gesperrtes).
- Prüflauf: aus/an, Gespräch mit Klasse, Fenster geht auf, offenes Gespräch nicht ungelesen, zweites ungelesen ohne Wechsel, Kampf und danach, Schalter Kampf, geheimer Text/Absender/Konto nur gezählt, eigenes Flüstern, Battle.net, abwesend, nicht online (nur offene Gespräche), Klick in die Antwortzeile, Chatzeile, Battle.net-Antwort, direkt gesendet, direkt gesperrt → aus und gemerkt, fremde Sperre zählt nicht, Grenzen, Schließen, **nichts in den gespeicherten Daten**, Selbstprüfung, Seite. 25 Gegenproben, alle gefangen – drei erst nach geschärfter Prüfung (offenes Gespräch als ungelesen, geheimer Absender, Klick in die Antwortzeile).
- Dazu die unveröffentlichte 6.18.0.2 (Zählung in `/wcui auktion`).

## [6.18.0.2] – 2026-10-07

**/wcui auktion zählt richtig.** Was verworfen wird, weil es älter ist als dein eigener Scan, steht jetzt als Zahl der Nachrichten da – vorher hieß es „ganze Scans“, gezählt wurden aber einzelne Nachrichten.

### Technisch

- `AS.Lines`: `stats.ignored` zählt je Nachricht (`AS.OnBulk`), die Zeile sagte „ganze Scans älter als deiner: 37“ (Beta-Test). Jetzt „verworfen, weil älter als dein Scan: 37 Nachrichten“.
- **Gemessen** (Beta-Test, `/wcui auktion` mit 6.18.0.1): Vollscan antwortet auf Forever mit `REPLICATE_ITEM_LIST_UPDATE` – 66.155 Angebote, 2.982 Gegenstände, ohne Fehler; Kanal von ForeverGuide: 3.750 Preise von zwei Spielern, 10 Ausreißer zurückgehalten, Empfänge abgeschlossen, kyrillische Namen kommen durch. In den Kommentaren von `ui/auctionprices.lua`, `ui/auctionshare.lua` und in `docs/systems/ui.md` nachgetragen. Ungemessen bleiben die Suche als Rückfall und die Gilde.

## [6.18.0.1] – 2026-10-07

**Keine Fehlermeldungen mehr beim Übernehmen von Preisen anderer Auktions-Addons.** Sobald Preise von anderen Spielern ankamen, meldete das Spiel laufend einen Fehler. Behoben – die Preise selbst kamen schon an und bleiben erhalten.

### Technisch

- Fehler aus 6.18.0.0 (Beta-Test, BugGrabber 125×: `auctionshare.lua:376: attempt to perform arithmetic on field 'last' (a string value)`): der Ereignis-Handler reichte alle Angaben von `CHAT_MSG_ADDON` an `AS.OnAddonMessage(prefix, text, channel, sender, now)` weiter – die fünfte ist das Ziel, im Kanal dessen Name („5. FGLayers“), und landete als Uhrzeit in `ib.last`; jeder Takt (`FinishInbound`) brach danach ab. Jetzt nur die ersten vier; `now` und `ib.last` nehmen nur Zahlen an.
- Gemessen dabei: der Kanal von ForeverGuide antwortet auf Forever, Preise kommen an (24 von einem Spieler, bevor der Takt abbrach).
- Prüflauf: `CHAT_MSG_ADDON` jetzt auch über das Ereignis mit allen neun Angaben wie im Spiel (vorher nur direkt aufgerufen – deshalb unentdeckt). Gegenprobe: alle drei Stellen zurückgedreht → gefangen mit derselben Meldung wie im Spiel; jede allein fängt die beiden anderen ab.
- Release-Lauf zuerst rot: zwei Empfänge mit gleichem Zeitstempel (der neue Prüflauf) – welcher als „zuletzt von Spielern“ blieb, hing von der Reihenfolge von `pairs()` ab, und die von den Zeitstempeln, also von der Uhrzeit (lokal 2 von 12 Läufen rot). Jetzt eindeutig: neuer vor älter, bei gleicher Zeit mehr Preise, dann der Name.

## [6.18.0.0] – 2026-10-07

**Auktionspreise von anderen Spielern.** Du musst nicht mehr selbst scannen, um frische Preise zu haben: Wer in deiner Gilde mit WeintCodex gescannt hat, teilt seine Preise mit dir – und du deine mit ihm. Im Tooltip steht dann „von Spielern“. Einschalten unter Komfort → Auktionshaus → „Mit der Gilde teilen“.

**Preise anderer Auktions-Addons übernehmen.** Manche Auktions-Addons verschicken ihre Scans an alle Spieler deines Realms, die dasselbe Addon nutzen. WeintCodex kann mithören und diese Preise übernehmen – es schickt selbst nie etwas dorthin. Ebenfalls unter Komfort → Auktionshaus.

**Dein eigener Scan geht immer vor.** Ein fremder Preis, der mehr als dreimal so hoch oder niedrig ist wie der bekannte, zählt erst, wenn ein zweiter Spieler ihn bestätigt.

### Technisch

- **Anlass** (Beta-Test): ForeverGuide zeigte Preise „vor 6 Minuten“, ohne dass der Spieler am Auktionshaus war. Belegt in ForeverGuide 1.25.6, `Net.lua`: Spielernetz über den versteckten Kanal `FGLayers`, Kennung `FGD`, Senden und Empfangen ab Werk an.
- **Neu** `ui/auctionshare.lua` (`WeintCodex.UIAuctionShare`), zwei Schalter auf der Seite Auktionshaus (`ahShareGuild`, `ahListenFG` unter `comfort`, ab Werk aus, nur mit `ahPrices`).
- **Gilde** (Kennung `WCAH`, `GUILD`, eigenes Format `Art:1:Seite:Zeit36[:…]`, Zeit nach der Uhr des Servers): nach eigenem vollständigen Scan anbieten (`O`), alle 20 min fragen, wenn die eigenen Preise älter als 20 min sind (`Q`), wer ≥ 20 min frischer ist, bietet nach 1–4 s an und schweigt, wenn ein gleich gutes Angebot kommt; der Fragende wählt nach 4 s den frischesten (`W`), der schickt seinen Scan in Stücken (`B`, `id,preis,menge` in Basis 36) – je Seite höchstens alle 30 min, nur Eigenes aus dem letzten vollständigen Scan, nie Weitergereichtes, nie Scans älter als 6 h. Eine Nachricht je Sekunde, nicht im Kampf; lehnt das Spiel ab, 5 s Pause.
- **ForeverGuide nur zuhören**: Beitritt zu `FGLayers` 12 s nach dem Einloggen, Kennung `FGD` angemeldet, gelesen werden nur `B:1:…`-Nachrichten im Kanal – WeintCodex sendet dort nie. Format aus dem Kopf von `ForeverGuide/Net.lua`, kein Code. Ausschalten verlässt den Kanal nur, wenn ForeverGuide selbst nicht läuft.
- **Regeln für fremde Preise** (`AS.ApplyPrice`, `AS.OnBulk`): nur eigener Realm, nie von dir selbst, ganzer Scan nicht älter als deiner, Zeit aus der Zukunft verworfen; je Gegenstand gilt ein neuerer Tag, dein Preis vom selben Tag geht vor; mehr als 3× abweichend erst mit einem zweiten Absender (höchstens 2.000 wartende).
- **„von Spielern“ in derselben Zahl**: `AP.Pack` addiert `AP.SHARED` = 5000 zum Tag (Tage bis 4999, also bis 2039), `AP.Unpack` gibt es als viertes zurück; Tooltip „von Spielern, heute · …“. Je Ablage `shared` = Zeit, Absender, Weg, Anzahl des letzten fremden Scans.
- **Bericht**: `/wcui auktion` mit Spielernetz (an/aus, gesendet, empfangen, zurückgehalten, Schritte); `/wcui prüfen` zeigt, ob `SendAddonMessage` und `JoinTemporaryChannel` da sind.
- **CLAUDE.md**: der Grundsatz „nie nach außen“ nennt jetzt diese eine Ausnahme im Spiel.
- Prüflauf: Basis 36, aus/an, Angebot nur mit Eigenem, Antwort auf Frage, zuvorgekommen, Wahl gesendet in Stücken, im Kampf nicht, nicht zweimal, fremder „Ich“, Empfang neuer Gegenstände, eigener Preis vom selben Tag, Ausreißer erst mit zweitem Absender, Tooltip „von Spielern“, fremder Realm, ich selbst, Zukunft, alter Scan, Wahl des frischeren, regelmäßig fragen, ForeverGuide verzögert beitreten, nur `B:1` im Kanal, nie in den Kanal gesendet, Kanal bleibt bei laufendem ForeverGuide, aus heißt taub, Bericht, Selbstprüfung. Ein Fehler vor dem ersten grünen Lauf gefunden: derselbe Scan von zwei Absendern landete in einem Empfang, die Bestätigung eines Ausreißers griff dadurch nie. 29 Gegenproben, alle gefangen – zehn erst nach geschärfter Prüfung (eigener Preis vom selben Tag, Bestätigung nur durch einen anderen, Wahl des frischesten, gewählt ist ein anderer, Schlange nach dem Ausschalten, nicht fragen, wenn frisch, kein Angebot ohne Vorsprung, Empfang erst nach der Stille fertig, Geflüstertes und Eigenes, Meldung des eigenen Scans).

## [6.17.0.0] – 2026-10-07

**Neu im Komfort: Auktionspreise im Tooltip.** Oben am Auktionshaus liest der Knopf „Preise scannen“ alle Angebote. Danach steht in jedem Tooltip eines Gegenstands das günstigste Angebot je Stück – mit der Menge im Angebot und dem Tag, an dem du es gesehen hast; in den Taschen auch der Preis des ganzen Stapels. Einschalten unter Komfort → Auktionshaus.

**Auch beim Stöbern.** Was deine eigene Suche im Auktionshaus zeigt, wird nebenbei gemerkt – je Realm und Auktionshaus (Allianz, Horde, neutral), höchstens 30 Tage.

**/wcui auktion** zeigt, wann zuletzt gelesen wurde und auf welchem Weg.

### Technisch

- **Neu** `ui/auctionprices.lua` (`WeintCodex.UIAuctionPrices`), Seite „Auktionshaus“ im Komfort (`ahPrices`, `ahStack`, `ahPassive` unter `comfort`, der Helfer ab Werk aus). Verhalten nach ForeverGuide 1.25.6 (Auktionshaus-Scan, Preis im Tooltip, Rückfall auf die Suche, wenn der Server den Vollscan nicht beantwortet, neutrale Auktionshäuser) – kein Code daraus.
- **Drei Wege, der Reihe nach:** Vollscan (`C_AuctionHouse.ReplicateItems`, höchstens alle 15 min, gelesen zu je `AP.BATCH` = 1000 Angeboten je Bild; fertig mit `REPLICATE_ITEM_LIST_UPDATE` oder, ohne Ereignis, wenn die Zahl zweimal gleich bleibt); ohne Antwort nach `AP.REPLICATE_WAIT` = 35 s die Suche (`SendBrowseQuery` mit leerem Text, zwei Formen der Anfrage, `RequestMoreBrowseResults` erst, wenn `IsThrottledMessageSystemReady`/`AUCTION_HOUSE_THROTTLED_SYSTEM_READY`; fertig mit `HasFullBrowseResults`, unvollständig nach `AP.STALL` = 15 s ohne Seite) und drei Tage lang gleich die Suche; nebenbei die eigene Suche (`AUCTION_HOUSE_BROWSE_RESULTS_UPDATED/ADDED`).
- **Die Zahl:** günstigstes Sofortkauf-Angebot je Stück (Gebote ohne Sofortkauf zählen nicht), Menge zusammen. **Eine Zahl je Gegenstand** (`AP.Pack`: Preis · 10⁷ + Menge · 10⁴ + Tag seit 1.1.2026, gekappt bei ~90.000 Gold und 999 Stück) in `SavedData.auction["Realm|Seite"]`; Seite neutral in Tanaris, Schlingendorntal, Winterquell (Karten 1446, 1434, 1452). Nach 30 Tagen fällt ein Eintrag heraus. Beim letzten vollständigen Scan nicht dabei: „zuletzt vor N Tagen · beim letzten Scan nicht im Angebot“. Kein Eintrag: keine Zeile.
- **Tooltip** über `TooltipDataProcessor` (sonst `OnTooltipSetItem`), nur `GameTooltip`/`ItemRefTooltip`; Stapel aus `GetPrimaryTooltipInfo` (`GetBagItem`) bzw. `GetBagID` des Besitzers und `C_Container.GetContainerItemInfo`. Zuerst das Auktionshaus, an dem du stehst (sonst deiner Fraktion), dann das neutrale.
- **Knopf** „Preise scannen“ in der Titelzeile des Auktionshauses (ungemessen) mit Fortschritt; **`/wcui auktion`** Bericht mit den letzten Schritten, **`/wcui auktion scan`**; **`/wcui prüfen`**: Zeile „Auktionspreise“.
- Prüflauf: Packen an den Grenzen, Tag, Vollscan stückweise mit 0-basierten Nummern, Sofortkauf, Tooltip mit Stapel, unbekannt schweigt, fremder Tooltip, Schweigen → Suche, abgelehnte Anfrage, Drosselung, vollständig, nicht mehr im Angebot, drei Tage Suche, Stillstand, eigene Suche, Schließen im Scan, neutral, 30 Tage, Bericht, Selbstprüfung. 28 Gegenproben, alle gefangen – fünf erst nach geschärfter Prüfung (fremder Tooltip, „vollständig“ nur bei vollständigem Scan, 15 Minuten, Vollscan ohne Ereignis, Drosselung ohne Ereignis); eine Schutzzeile in `AP.Unpack` war nachweislich unerreichbar und ist entfernt.

## [6.16.0.0] – 2026-10-06

**Neu im Komfort: seltene Gegner melden.** Taucht einer als Namensplakette, im Ziel, unter der Maus oder als Symbol auf der Minikarte auf, gibt es einen Ton, eine Zeile im Chat und oben einen Hinweis mit Stufe, Elite und wie lange er in Classic zum Wiederkommen brauchte. Derselbe meldet sich höchstens alle fünf Minuten. Einschalten unter Komfort → Seltene Gegner.

**/wcui selten** listet die seltenen Gegner deines Gebiets – mit dem Zeitpunkt, an dem du jeden zuletzt gesehen hast.

### Technisch

- **Daten** (`data/rares.lua`, erzeugt von `.github/scripts/import_foreverguide.py`, `fg_dump.lua` liest `RareData.lua`): 404 seltene Gegner aus ForeverGuide 1.25.6 (Questie-Datenbank für Forever, `community`), je eine Zeile, gelesen bei Bedarf: Name, Stufen, Merkmale, Wiederkehr (`classic`, aus cmangos), Lagen. Keine Fähigkeiten, keine Beute, keine Texte. 365 mit Lage.
- **Erkennen** (`ui/rares.lua`, `WeintCodex.UIRares`): selten, wenn der Client es sagt (`UnitClassification`) oder die NPC-Nummer aus der GUID im Bestand steht (`RA.NpcId`, nur Kreaturen); Plakette, Ziel, Maus, Vignetten (`C_VignetteInfo`, nur Bestand oder `VignetteKill*`). Geheime Werte: keine Meldung.
- **Melden**: Ton über `SOUNDKIT.RAID_WARNING` (ohne Tabelle kein Ton), Chatzeile, Hinweis (Kachel, Mover `rarealert`), je Gegner höchstens alle 5 min, tot/Instanz nur auf Wunsch, Spieler nie.
- **Seite im Komfort** (`rareAlert` … `rareDead` unter `comfort`, ab Werk aus) statt eines eigenen Moduls – das hätte die Seitenleiste des Einstellungsfensters über ihr Maß gehoben (Prüflauf: 648 von 680 px).
- **Gedächtnis** je Realm (`SavedData.rares`): zuletzt gesehen, wo (deine Lage), tot. **`/wcui selten`**: Bericht des Gebiets. **`/wcui prüfen`**: Zeile „Seltene Gegner“.
- Prüflauf: GUID, Bestand, Wiederkehr („1:30–2:30 h“ – die erste Fassung schrieb „1:30 h–2:30 h“), aus/an, Plakette/Ziel/Maus, 5 Minuten, nur vom Client selten, tot, Instanz, Spieler, Vignette, Bericht, Selbstprüfung; Datenprüfung der Zeilen. 13 Gegenproben, alle gefangen (eine erst nach geschärfter Prüfung).

## [6.15.0.0] – 2026-10-06

**Neu beim Lehrer: Klassenquests.** Ein zweiter Reiter zeigt die Quests nur für deine Klasse und dein Volk – vor allem die, die einen Zauber lehren, den kein Lehrer hat: Begleiter, Zähmen, Totems, Haltungen, Gestalten. Was du schon erledigt hast und was im Questlog steht, sagt dein Spiel; ein Klick setzt die Marke am Questgeber, wo er bekannt ist. Auch mit /wc klassenquests.

**Der nächste Klassenlehrer.** Neben den Klassenquests stehen die Lehrer deiner Klasse, der nächstgelegene oben, mit Marke auf der Karte.

**Die Übersicht meldet Klassenquests.** Ist eine Quest dran, die dir einen Zauber beibringt, steht sie als Schritt auf der Startseite.

### Technisch

- **Daten** (`data/classquests.lua`, erzeugt von `.github/scripts/import_foreverguide.py`, `fg_dump.lua` liest jetzt auch `ClassData.lua`): 801 Klassenquests aus ForeverGuide 1.25.6 (Questie-Datenbank für Forever, `community`), 90 lehren einen Zauber; Nummer, Stufe, Mindeststufe, Völker, Geber/Abgabe (NPC-Nummer), Start an Gegenstand/Objekt, Vor-/Folgequest, Zauber, Belohnungen (`classic`, aus cmangos). Keine Ziele, keine Texte, der englische Name nur als Rückfall. Je Klasse gebaut beim ersten Zugriff. Lage nur für 220 NPCs (vor allem Klassenlehrer) – 658 Quests nennen ihren Geber nur als Nummer, die Seite sagt „Geber nicht hinterlegt“.
- **Seite** (`modules/classquests.lua`, `WeintCodex.ClassQuests`): Fächer Abgabebereit, Im Questlog, Jetzt möglich, Bald (+5), Stand unbekannt, Nach einer Vorquest, Später, Erledigt (die letzten drei zugeklappt); Stand über `DungeonPages.QuestState`; Vorquest sperrt erst, wenn der Client zu jeder antwortet und keine erledigt ist (Questie nennt sie oft als Wahl je Volk); Namen vom Client (`RequestLoadQuestByID`, `QUEST_DATA_LOAD_RESULT`); Zeilen wiederverwendet; Klassenlehrer nach Entfernung (`K.ToWorld`/`K.PlayerWorld`).
- **Lehrer** mit Reiterleiste (`TR.Show(view)`, `TR.view`, `TR.DrawView`, `TR.DrawSpells`); `Navigation.SUBTABS.klassenquests`, Suche „Klassenquests“, `/wc klassenquests|kq`.
- **Startseite**: Schritt „Klassenquest“ (`CQ.NextSpellQuest`) nach dem Reparieren, vor den Dungeons.
- Prüflauf: Volksfilter, Stand nur vom Client (ohne Antwort „unbekannt“), Vorquest (auch ohne Antwort), Fächer, Reiter, Startseite, Lehrer nach Fraktion und Entfernung; Datenprüfung: Nummern, Stufen, Geber, keine Texte, Lagen auf Karten der Welt, gebaut erst bei Bedarf. 14 Gegenproben, alle gefangen (eine erst nach geschärfter Prüfung).

## [6.14.0.2] – 2026-10-06

**Weniger Speicher.** Questpfeil, Namensplaketten, Minikarte und die Koordinaten an der Weltkarte erzeugen beim Laufen nur noch einen Bruchteil des Abfalls, und Lehrerdaten anderer Klassen und die Classic-Beute der alten Dungeons werden erst geladen, wenn du sie aufschlägst. An dem, was du siehst, ändert sich nichts.

**/wcui speicher sagt jetzt auch, was davon Abfall war:** Nach der Messung räumt es einmal auf und nennt, wie viel WeintCodex wirklich belegt.

**Berufe:** Über den Lehrern heißt es jetzt „der nächstgelegene steht oben“.

### Technisch

- **Beta-Messung** (`/wcui speicher`, 30 s gelaufen und geplündert): 17,5 MB, +62,6 KB/s; Questpfeil 26,2 KB/s, Plaketten 11,0, Schadensanzeige 4,0, Minikarte 3,6, Einheitenrahmen 2,8.
- **Eigene Lage ohne Vektoren** (`ui/kit.lua`: `K.BestMap`, `K.PlayerWorld`, `K.PlayerMapXY`, `K.ToWorld`, `K.MapPosSlow`): `GetPlayerMapPosition`/`GetWorldPosFromMapPos` legen je Aufruf eine Mixin-Tabelle an, `UnitPosition` nennt Zahlen. Genommen nur nach Abgleich mit dem Weg über die Karte (gleicher Kontinent, ±2, nicht auf der Diagonale), erneut alle 10 s (`K.POS_CHECK_EVERY`); sonst der alte Weg. Genutzt von Questpfeil, Minikarte und den Koordinaten an der Weltkarte (Komfort).
- **Questpfeil**: Planen aus dem Zwischenspeicher (`FillPlanCache`, neu nur nach `QA.PlanDirty` – jedes Ereignis aus `REPLAN` – oder Kartenwechsel), Kandidaten wiederverwendet, Sortierung ohne Closure; Ziel ohne Ereignis alle 3 s statt jede Sekunde (`QA.RESOLVE_EVERY`), Weltlage des Ziels nur bei neuem Ort; `QA.Nav` eine Tabelle; Höhentext ohne Liste. Prüflauf mit Vektoren wie im Spiel: 48,7 → 6,0 KB/s.
- **Plaketten**: `FillTexts` ohne Tabelle je `UNIT_HEALTH` (`TEXT_KEYS`), `BarColor` ohne Closure, Questfortschritt je Schub `QUEST_LOG_UPDATE` einmal (`NP.QueueQuestRefresh`, 0,5 s). Prüflauf: 107,5 → 33,7 KB/s.
- **Ruhender Bestand**: `T.CLASSES` baut je Klasse beim ersten Zugriff (Metatabelle, gut 270 KB weniger); Classic-Beute je Dungeon als Funktion (Generator angepasst), eingemischt beim ersten `J.Loot`/`J.Others`/`J.LootSource` (`J.MergeClassic`, `J.EnsureClassic`, `J.EnsureAllClassic` für die Datenprüfung). Beim Laden in der Attrappe 2.563 → 1.979 KB Daten.
- **`/wcui speicher`**: „Nach dem Aufräumen … (… waren Abfall)“ nach `collectgarbage("collect")`.
- Nicht geändert: Schadensanzeige (ihr Takt läuft nur im Kampf, die 4 KB/s sind die Kampfdaten des Clients) und Einheitenrahmen (8 Byte je Aufruf).
- Prüflauf: Haushalt Questpfeil (100 Läufe < 6 KB, höchstens 3 Kartenabfragen) und Plakette (100 Treffer < 2 KB), Abgleich der Lage (Tausch, Diagonale, anderer Kontinent, Wiederholung), Kartenkoordinaten, Planen ohne Ereignis, ein Schub Questlog = ein Lesen, Beute erst beim ersten Blick; 20 Gegenproben, alle gefangen (drei erst nach geschärften Prüfungen).

## [6.14.0.1] – 2026-10-06

**Der nächste Berufslehrer steht oben.** Unter allen, die deinen nächsten Rang lehren, kommt der zuerst, der dir am nächsten ist – nicht mehr der Fachmann am anderen Ende des Kontinents. Die Zeile nennt den Ort und bis wohin er lehrt, den Rang zeigt der Tooltip.

**Berufe: ehrlichere Zahlen.** Solange du dein Berufsfenster nicht geöffnet hast, heißt es „bis zu“ und „mindestens“ – und über den Rezepten steht, was die vier Zahlen bedeuten.

### Technisch

- **Beta-Test 6.14.0.0** (Lederverarbeitung 1/75, Allianz): Die Lehrer standen Fachmann → Experte → Geselle, Drakk Stonehand im Hinterland vor Gretta Finespindle in Eisenschmiede – `PRO.Trainers` sortierte unter „lehrt den nächsten Rang“ nach Rang absteigend. Jetzt: Entfernung aus `C_Map.GetWorldPosFromMapPos` (Lehrer und Spieler, nur gleicher Kontinent), ohne Weltlage eigene Karte, dann Rang aufsteigend. Zeile „Ort · bis 150“ statt „Fachmann · bis 300 · Hinterl…“, Rangname im Tooltip; Hinweis „Grün: lehrt deinen nächsten Rang“ über der Liste.
- **Detailbereich** (`InspectorBlocks`, jetzt `PRO.InspectorBlocks`): Die Liste zeigte 6 „Bringt noch Fertigkeit“ (vom Client als gelernt bestätigt), der Detailbereich „—“. Ohne Berufsfenster jetzt „mind. 6“ und „bis zu 4“, mit Berufsfenster feste Zahlen.
- **Legende** über den Rezepten (`PRO.Legend`), `Note` aus `SectionHead` herausgelöst.
- **`/wcui prüfen` „Berufe“**: Der Bericht sagte „noch kein Berufsfenster gelesen“ – offen, ob es nicht geöffnet wurde oder das Ereignis nie kam. Jetzt zählt `PRO.eventCount` die Ereignisse seit dem Laden, `PRO.lastScan` nennt Nummern vom Client, davon im Bestand, gelernt und die Abfrage; Nummern ohne Treffer sind ein Befund.
- Prüflauf: Entfernung, anderer Kontinent, Rückfall nach Rang, Grenzen im Detailbereich, Messung im Bericht; 10 Gegenproben, alle gefangen (das Zählen der Ereignisse erst nach geschärfter Prüfung).

## [6.14.0.0] – 2026-10-06

**Neu: Berufe.** Links deine Berufe mit Fertigkeit, in der Mitte die Rezepte: was du jetzt beim Lehrer oder als Rezept lernen kannst, was dir noch Punkte bringt (in den Farben des Berufsfensters), was bald kommt – und was neu oder geändert in Forever ist. Rechts die Lehrer deiner Fraktion, der deinen nächsten Rang lehrt zuerst, mit Marke auf der Karte. Öffne einmal dein Berufsfenster, dann weiß WeintCodex, was du schon kannst. Auch mit /wc berufe.

**Dungeons: viel mehr Quests.** Blackrock-Tiefen, Düsterbruch, Schwarzfelsspitze, Uldaman, Stratholme, Scholomance und weitere haben jetzt ihre Quests – mit Geber, Abgabe, Belohnungen und welche Quest davor und danach kommt.

**Eingang auf der Karte.** Für die meisten Dungeons setzt ein Knopf die Marke am Eingang, Stratholme hat zwei.

**Beute auch in den alten Dungeons.** Was die Bosse in Classic fallen ließen, steht jetzt dabei – als Classic-Liste gekennzeichnet, denn Forever hat die Beute überarbeitet.

**Die Übersicht kennt deine Berufe.** Kannst du beim Berufslehrer etwas lernen, steht es als Schritt auf der Startseite.

### Technisch

- **Abgleich mit dem Addon ForeverGuide 1.25.6**, erzeugt statt abgetippt: `.github/scripts/import_foreverguide.py <Ordner>` liest dessen Datendateien in leerer Umgebung (`fg_dump.lua`: `setfenv` ohne `os`/`io`), den eigenen Bestand über `codex_dump.lua`, schreibt `data/dungeon_journal_fg.lua` und `data/professions.lua` und druckt einen Bericht. ForeverGuide nennt keine Lizenz – übernommen sind wie beim Dungeon Journal (6.9.0.6) nur Fakten (Nummern, Stufen, Lagen, Zuordnungen, englische Namen), keine Texte, kein Code. Bücher bewusst nicht.
- **Dungeons** (`data/dungeon_journal_fg.lua`, `J.MergeForeverGuide` in `data/dungeon_journal.lua`): 266 Quests in 17 Dungeons ohne Ziel (abgeschrieben wird nicht), Geber/Abgabe als NPC mit Lage (`giverNpc`/`turninNpc`; „Name, Gebiet“ aus dem Client oder „im Dungeon“ – Questie legt drinnen stehende NPCs auf den Eingang, 87 ohne Ort), Klassen, Geld, Wahl- und feste Belohnungen; Vor-/Folgequest für 178 (`J.CHAIN`, nur benannte Glieder); 162 Orte; 22 Eingänge (`J.ENTRANCES`); Beute der alten Dungeons an Bossen ohne Journal-Beute – 738 an Bossen, 91 als „weitere Beute“ – mit Herkunft `classic` (`J.CLASSIC_LOOT_SOURCE`, `J.LOOT_KIND`), Qualität aus den Clienttabellen (45 ohne). Feste Zuordnungen: Ring of Law, The Seven, Balnazzar → Dathrohan, Eric/Olaf → The Lost Dwarves. Nicht übernommen: 11 Quests ohne Nummer, 2 ohne Stufe, Dropchancen, Bossfähigkeiten, Stufenbereiche (dieselben Classic-Werte). Nie ersetzt wird Handgepflegtes; zweimal einmischen ändert nichts.
- **Dungeonseite** (`modules/dungeonpages.lua`): Ziel nur mit eigenem Text; „Beginnt/Abgabe“ über `NpcText`; „Vorher/Danach“; „Dazu:“ für feste Belohnungen; „Nur Krieger/…“; Mindeststufe darf fehlen; Herkunft je Abschnitt (`JournalSource(src)`: Journal, „Quests: Addon ForeverGuide“, „Beute aus Classic“); Knopf „Eingang auf der Karte“ (`MapLink` mit eigener Beschriftung).
- **Berufe** (`modules/professions.lua`, `data/professions.lua`, Navigation unter Leveln, Symbol `media/icons/nav_berufe.tga` – eigener Amboss): 2.216 Rezepte in zwölf Berufen ohne „Season of Discovery“ (280 weggelassen), 223 Lehrer, Händler für Rezepte aus Classic. Rezepte als Zeilen, gelesen erst beim Aufschlagen. Fertigkeit: `GetProfessions` (sechs Plätze mit Lücken – `ipairs` hätte Kochen und Erste Hilfe verloren, der Prüflauf fand es), sonst `GetSkillLineInfo`. Gelernt: aus dem Berufsfenster (`C_TradeSkillUI`, sonst `GetTradeSkillRecipeLink`/`GetCraftRecipeLink`), je Charakter in `SavedData.professions`, `NEW_RECIPE_LEARNED` trägt nach; vorher nur ein „ja“ des Clients, sonst „ab deiner Fertigkeit, vielleicht schon gelernt“. Fächer, Schwierigkeitsfarben (`skillOrange`… neu in `core/ui.lua`), Lehrer des nächsten Rangs zuerst, Zeilen wiederverwendet. `/wc berufe`, Suche „Berufe“, Einführung.
- **Startseite**: Schritt „Beruf“ (`HM.Professions`) nur mit bekanntem Gelernten.
- **`/wcui prüfen`, „Berufe“**: Fertigkeit gelesen, welche Abfragen es gibt, welche Berufsfenster gemerkt sind.
- `load_test.lua`: zwei neue Abschnitte (Dungeons aus dem Abgleich: Herkunft, Ketten, NPC-Texte, Einmischen ersetzt nichts und ist wiederholbar, Seite mit Gebern, Ketten, festen Belohnungen, Herkunftszeilen, Eingängen; Berufe: Schwierigkeit, Fertigkeit aus beiden Abfragen und ohne, Gelerntes aus beiden Fenstern, `NEW_RECIPE_LEARNED`, je Charakter, Lehrer nach Fraktion und Rang, Seite mit Spaltenhöhe, Zuklappen, Startseite, Selbstprüfung). `data_test.lua`: Journal-Regeln für Abgleich-Quests (kein abgeschriebener Text), Eingänge, Ketten mit Namen, Classic-Beute ausgewiesen; Berufe wohlgeformt (Nummern, Schwierigkeit aufsteigend – die Lernstufe darf darüber liegen –, Lehrer, Händler). Gegenproben: 36, alle gefangen – sieben erst nach geschärftem Test (Einmischen wiederholbar, Herkunft der Quests, Lehrer/Rezept, Lehrer-Reihenfolge mit einem Lehrer „hier“, Zuklappen).
- **Ungeprüft im Spiel:** welche Abfrage Fertigkeit und Gelerntes auf Forever liefert (`/wcui prüfen`), die Seite selbst (Breiten der Karten, Spalte mit zwölf Berufen), ob die Lagen der Questgeber und Eingänge auf Forever stimmen (Classic-Kartennummern wie bisher), Speicher mit den neuen Daten.

## [6.13.5.0] – 2026-10-06

**Die Übersicht schlägt keine Dungeons der anderen Fraktion mehr vor.** Wer in der Allianz spielt, bekommt Ragefire Chasm in Orgrimmar nicht mehr als „passt“, wer in der Horde spielt, Hall of Thanes und The Stockade nicht. Im Dungeonkompendium stehen weiter alle.

### Technisch

- Beta-Test (Allianz-Jäger, Stufe 13): „Hall of Thanes · ein weiterer passt“ – der weitere war Ragefire Chasm in Orgrimmar.
- Neues Feld `faction` („Alliance“/„Horde“, Schreibweise von `UnitFactionGroup`) an genau drei Dungeons: **Hall of Thanes** (die Daten beschreiben ihn schon als „nur für die Allianz“, Herkunft wie der Eintrag: `community`), **Ragefire Chasm** und **The Stockade** (Eingang in Orgrimmar bzw. Sturmwind, Classic). Sonst keiner – die Deadmines in Westfall oder die Wailing Caverns im Brachland erreicht jede Seite, und für die Forever-Dungeons ist nichts belegt.
- `D.ForFaction(dungeon, faction)` (`data/dungeons.lua`): ohne `faction` am Dungeon oder ohne bekannte Fraktion des Spielers `true` – „weiß nicht“ schließt nichts aus. `modules/home.lua`: `AllDungeons(faction)` filtert; `HM.Dungeons(level, faction)` („passt“, nächster darüber) und der Weg nutzen die Fraktion aus dem Kontext. Quests im Questlog zählen ungefiltert (was im Log steht, ist eine Tatsache); das Dungeonkompendium bleibt vollständig.
- `data_test.lua`: Fraktion nur „Alliance“/„Horde“ und an genau diesen drei. `load_test.lua`: `ForFaction` in allen vier Fällen; Stufe 13 Allianz ohne Ragefire, Horde ohne Hall of Thanes, ohne Fraktion beide; Stockade nur Allianz, Deadmines beide; die Übersicht fragt mit Fraktion. Gegenproben: 8, alle gefangen.

## [6.13.4.0] – 2026-10-06

**Dein Weg zeigt wieder jeden Dungeon.** Öffnen sich auf einer Stufe zwei Dungeons, stehen beide da – bisher war der zweite hinter „…“ verschwunden, etwa The Deadmines neben Wailing Caverns. Bei mehr als zweien steht „+N weitere“, alle Namen im Tooltip.

### Technisch

- Beta-Test, Stufe 13: „Es fehlen im Zeitstrahl auf jeden Fall Dungeons, Todesminen wären da auch schon möglich.“ Ursache: `FillColumn` (`modules/home.lua`) setzte zwei Dungeons mit `\n` in **einen** Text, der mit `SetWordWrap(false)` einzeilig ist – im Spiel „Wailing Caverns…“, The Deadmines (ebenfalls ab 17) unsichtbar. Seit 6.11.0.2 so; der Test prüfte nur, dass der erste Name im Text steht.
- Jetzt zwei Texte je Spalte (`s.text`, `s.text2` bei `HM.LINE2_Y = 96`, innerhalb `HM.WEG_H`), Inhalt aus `HM.ColumnText(m)`: erster Dungeon; zweiter Dungeon, bei mehr als zweien „+N weitere“, sonst die Zauber (gedämpft). Die zweite Zeile wird bei jedem Füllen geleert.
- **Nicht geändert, mit Absicht:** die Stufenbereiche. The Deadmines steht ab 17, weil `data/dungeons_classic.lua` die Bereiche von Classic führt (17–26) – für Forever hat Blizzard keine veröffentlicht, und die Gruppensuche des Clients nennt beim ersten Abgleich nur eine Stufe je Dungeon (Todesminen 16), ohne zu sagen, ob es Zugang oder Empfehlung ist. The Stockade (24–32) liegt bei Stufe 13 jenseits der acht Stufen des Wegs und steht deshalb dort noch nicht – im Dungeonkompendium ist es.
- `load_test.lua`: kein Zeilenumbruch im einzeiligen Text; zwei Dungeons auf einer Stufe stehen in zwei Zeilen, drei als „+2 weitere“, ein Dungeon mit Zaubern darunter (gedämpft), ohne zweiten Inhalt keine zweite Zeile; auf anderen Stufen bleibt keine zweite Zeile stehen. Gegenproben: 6, alle gefangen.
- **Ungeprüft im Spiel:** Abstand der zweiten Zeile.

## [6.13.3.0] – 2026-10-06

**Zweiter Versuch für die Laune deines Begleiters.** WeintCodex fragt jetzt dort, wo Forever sie führt. Erscheint der Punkt am Begleiterrahmen weiterhin nicht, gibt das Spiel die Laune nur verschlüsselt heraus – /wcui prüfen zeigt dann, was genau es antwortet.

### Technisch

- **Gemessen mit 6.13.2.0** (`/wcui prüfen`, Client 1.60.1, Build 70235): `GetPetHappiness` gibt es nicht; die einzige Funktion mit „Happiness“ im Namen ist `C_PetInfo.GetPetHappiness`. Energieart `Enum.PowerType.Happiness = 27`, `UnitPowerMax` 1000, `UnitPower` **geheim, auch außer Kampf**. `UNIT_HAPPINESS` kennt der Client. Am Rahmen des Spiels (`PetPaperDollPetHappinessInfo`) keine einfachen Werte; sein Bild ist der ganze Atlas `UI-PetHappiness` (Ausschnitt 0–1) – die Laune lässt sich dort nicht ablesen.
- **Zweite Quelle** (`ui/kit.lua`): `K.PetHappinessSource()` – `GetPetHappiness` (Classic), sonst `C_PetInfo.GetPetHappiness`; gefragt ohne Argument, ohne Antwort einmal mit `"pet"`. **Gegenprobe** (`K.HAPPY_DAMAGE`): liefert die Abfrage als zweiten Wert den Schaden in Prozent, muss er zur Laune passen (75/100/125 wie in Classic) – sonst ist die Bedeutung eine andere, und es gibt keinen Punkt statt einer falschen Farbe. Geheim oder Fehler: nil wie bisher.
- `/wcui prüfen`, „Begleiter“: Antworten beider Abfragen ohne und mit `"pet"` (vier Werte, geheim als Wort) und die genutzte Quelle.
- `load_test.lua`: C_PetInfo gelesen, unpassender Schaden abgelehnt, ohne zweiten Wert angenommen, `"pet"` als zweiter Versuch, Fehler (auch mit einer Zahl als Fehlerwert) und geheim ergeben nichts; der Bericht nennt die Antworten und die Quelle. Gegenproben: 8, alle gefangen – eine erst nach geschärftem Test (Fehler mit Zahl).
- **Ungeprüft im Spiel:** was `C_PetInfo.GetPetHappiness` zurückgibt. Ist der Wert geheim wie die Energieart, kann Lua ihn nicht vergleichen – dann bleibt nur, ihn an eine Leiste des Spiels durchzureichen (Füllstand statt Farbe); das kommt erst mit dem Bericht.

## [6.13.2.0] – 2026-10-06

**Die Erinnerungen zeigen nur noch die Regeln deiner Klasse.** Die der anderen Charaktere stehen als eine Zeile darunter; „Alle zeigen“ holt sie zum Aufräumen dazu. Eine alte Regel „Begleiter fehlt“ gilt nur noch für Jäger und Hexenmeister.

**Die Laune deines Begleiters lässt sich messen.** Der Punkt am Begleiterrahmen bleibt aus, weil das Spiel die Laune nicht dort herausgibt, wo WeintCodex fragt. /wcui prüfen mit Begleiter zeigt jetzt, wo das Spiel sie führt – mit diesem Bericht kommt der Punkt.

### Technisch

- **Regelliste je Charakter** (`ui/reminders.lua`), Beta-Test: „Ich sehe in den Erinnerungen alle Erinnerungen von allen Charakteren … das macht das alles sehr unübersichtlich.“ Die Regeln bleiben accountweit gespeichert; `R.ListedRules()` liefert, was hier gilt (`R.Applies`), mit der Stelle in der gespeicherten Liste, und zählt den Rest („3 Regeln anderer Klassen ausgeblendet“). Knopf „Alle zeigen“/„Nur diese Klasse“ (`R.listAll`, nicht gespeichert), nur wenn es fremde Regeln gibt. **Entfernen trifft die Regel der Zeile** (`row.index`) – mit gefilterter Liste wäre die n-te gespeicherte die falsche. Leere Liste mit fremden Regeln: „Für diese Klasse noch keine Regel“.
- **Alte Regeln ohne Klasse** (`R.CLASS_KINDS`): Begleiter, Laune und Munition gelten wie die Waffe nur, wo die Klasse sie vorschlägt (bis 6.13.1.0 galt der Begleiter überall – „Begleiter fehlt“ stand auch beim Krieger).
- **Laune: Messung statt zweiter Vermutung.** Gemessen mit 6.13.1.0: kein Punkt am Begleiterrahmen, das Charakterfenster des Spiels zeigt das Gesicht – `GetPetHappiness()` antwortet auf Forever nicht (oder nicht mit 1–3). `/wcui prüfen`, neue Prüfung „Begleiter“ (`ui/selfcheck.lua`): gelesene Laune, `GetPetHappiness()` mit allen Rückgabewerten, jede Funktion mit „Happiness“ im Namen global und in `C_*` (`SC.HappinessNames`), Energieart `Enum.PowerType.Happiness` mit `UnitPower`, ob der Client `UNIT_HAPPINESS` kennt, die einfachen Werte am Rahmen des Spiels `PetPaperDollPetHappinessInfo` (höchstens 12), Atlas und Ausschnitt seines Bilds, Zustand des eigenen Punkts. Ändert nichts.
- `load_test.lua`, neuer Abschnitt: alte Regeln je Klasse (Jäger, Krieger, Hexenmeister, Schamane mit Nebenhand), Liste gefiltert mit richtigen Stellen, Zählzeile, Entfernen je Zeile, „Alle zeigen“ hin und zurück, Hinweis bei nur fremden Regeln, kein Knopf ohne fremde (auch im Modus „alle“); Prüfung „Begleiter“ ohne Begleiter offen, ohne Abfrage ein Befund, Funktion in `C_*` gefunden, Werte und Bild des Spielrahmens, gelesene Laune. Gegenproben: 14, alle gefangen – zwei erst nach geschärftem Test (Hand der Waffe, Knopf im Modus „alle“).
- **Ungeprüft im Spiel:** der Knopf unter der Liste (Platz, Breite); die Laune selbst – sie braucht den Bericht.

## [6.13.1.0] – 2026-10-06

**Du siehst, wie glücklich dein Begleiter ist.** Am Begleiterrahmen steht links ein Punkt: grün für glücklich, gelb für zufrieden, rot für unglücklich – im Tooltip als Wort.

**Neue Erinnerung: Begleiter nicht glücklich.** Unter Erinnerungen → Regeln wählst du, ob sie schon bei „zufrieden“ kommt oder erst bei „unglücklich“. Jäger bekommen sie als Vorschlag; wer schon eigene Regeln hat, ergänzt sie mit „Für meine Klasse“.

### Technisch

- Beta-Test als Jäger: „Ich brauche die Möglichkeit, dass ich sehen kann, wie glücklich mein Pet ist. Am besten als Reminder.“ Die Oberfläche versteckt den Begleiterrahmen des Spiels (`PetFrame`) samt seinem Gesicht; zu sehen war die Laune nur noch im Charakterfenster.
- **Laune lesen** (`ui/kit.lua`, `K.PetHappiness`, `K.HAPPINESS`): `GetPetHappiness()` der Classic-Clients, 1 unglücklich, 2 zufrieden, 3 glücklich. Gemessen ist nur, dass der Forever-Client die Laune kennt (`PetPaperDollPetHappinessInfo` mit Atlas `UI-PetHappiness` im Bericht `/wcui fenster`) – **die Funktion selbst ist im Spiel ungeprüft.** Ohne Funktion, ohne Laune (Dämonen des Hexenmeisters), außerhalb 1–3 oder geheim: `nil`, und dann zeigt nichts eine Laune.
- **Begleiterrahmen** (`ui/unitframes.lua`): Punkt (`media/ui/dot`, 8 px) links neben dem Rahmen in `success`/`warning`/`danger` – Statusfarben, nie die Klasse; eigene Grafik statt der Gesichter des Spiels, deren Ausschnitte im Atlas niemand gemessen hat. `Frame:UpdateHappiness` bei `Refresh`, `UNIT_HAPPINESS` und den Energie-Ereignissen des Begleiters; Tooltip-Zeile „Laune: …“ (`Frame:HappinessTooltip`). Testmodus: glücklich, danach wieder, was der Client sagt.
- **Erinnerung** (`ui/reminders.lua`): neue Art `happy` mit Schwelle `below` (3 „nicht glücklich“, Standard; 2 „unglücklich“), Text „Begleiter zufrieden – füttern“ bzw. „… unglücklich – füttern“. Vorschlag für Jäger (nicht Hexenmeister). Editor: Auswahl „Laune (bei Begleiter): erinnern, wenn“ in der Zeile der Vorschläge, aktiv nur bei dieser Art. `UNIT_HAPPINESS` wird zusätzlich gehört; ohne das Ereignis greift der Takt alle fünf Sekunden. Im Kampf ruht sie wie jede Erinnerung.
- Jäger ohne eigene Regeln bekommen die Erinnerung sofort (Vorschläge gelten, solange keine Regel gespeichert ist); mit eigenen Regeln über „Für meine Klasse“ – eine Laune-Regel mit anderer Schwelle zählt als vorhanden.
- `load_test.lua`, neuer Abschnitt: Laune lesen (fehlt, 0, geheim), Erinnerung bei beiden Schwellen und ohne Schwelle, keine ohne Laune oder Abfrage, fremde Klasse, Editor, „Für meine Klasse“ nicht doppelt; Punkt in drei Farben, aus ohne Laune, `Refresh` und `UNIT_HAPPINESS` zeichnen nach, Tooltip, Testmodus. Gegenproben: 16, alle gefangen – zwei erst nach geschärftem Test (geheim als Zahl statt Tabelle; Weg über `Refresh`).
- **Ungeprüft im Spiel:** ob `GetPetHappiness` auf Forever antwortet und `UNIT_HAPPINESS` kommt; ob „füttern“ dort der Weg zur guten Laune ist; der Platz des Punkts neben dem Rahmen.

## [6.13.0.0] – 2026-10-06

**Die Navigation ist neu geordnet.** Vier Gruppen, je eine Frage: Leveln (Übersicht, Charakter, Lehrer, Dungeons), Gruppe (Gruppencheck, Schlachtzüge, Anmeldung, Kalender), Gilde (Materialien) und System (Companion, Einstellungen). Es fehlt nichts – nur der Platz hat sich geändert.

**Import steht jetzt unter Companion.** Dort gibt es zwei Reiter: Synchronisierung und Import. /wc import führt weiter direkt dorthin.

**Die Suche findet die Übersicht wieder.** Der Treffer „Übersicht“ tat bisher nichts.

### Technisch

- **Informationsarchitektur der Spalte** (`core/navigation.lua`): Leveln (Übersicht, Charakter, Lehrer, Dungeons), **Gruppe** (Gruppencheck, Schlachtzüge, Anmeldung, Kalender – vorher Gruppencheck unter Leveln, die Gruppe hieß „Schlachtzug“), Gilde (Materialien), System (Companion, Einstellungen). IDs, Freigaben (`raids.view`, `calendar.view`, `materials.view`) und Sperrseite unverändert; nichts blendet sich nach Stufe ein oder aus. 11 statt 12 Einträge (Spalte 604 von 684 px).
- **Import unter Companion**: kein Eintrag mehr in der Spalte; `Navigation.SUBTABS = { import = { tab = "companion", sub = "import" } }`. `GoToTab("import")` markiert Companion und schlägt den Reiter auf (auch wenn Companion schon offen ist), `SwitchTo("import")` ebenso. `modules/companionpage.lua`: Reiterleiste (`BuildSidebar`, dieselbe wie auf Charakter/Materialien) mit „Synchronisierung“ (die bisherige Seite, Brotkrume „Companion · Synchronisierung“) und „Import“ (der bisherige Dialog aus `modules/sync.lua`, Brotkrume „Companion · Import“); der Knopf „Import öffnen“ wechselt den Reiter. `ShowImportDialog` räumt die Reiterleiste nicht mehr ab.
- **Bestehende Fehler, gefunden beim Prüfen der Wege:** `Sync.ShowImportDialog` setzte Brotkrume und Detailbereich nur beim ersten Aufbau – ein zweites Öffnen ließ die der vorigen Seite stehen (jetzt `ImportContext()` bei jedem Mal). Die Suche führte „Übersicht“ unter der ID `übersicht`, die die Navigation nicht kennt – der Treffer tat nichts (jetzt `uebersicht`; Treffer in der Reihenfolge der Spalte). Der Rechtsklick auf das Minikartensymbol rief `SwitchTo("raids")` – links blieb der alte Eintrag markiert (jetzt `GoToTab`).
- Der Punkt für wartende Nachrichten an die Companion (`modules/home.lua`) steht an Companion statt an Import. Einführung (`core/onboarding.lua`): Gruppen und „Companion → Import“. README, `docs/architecture/overview.md`, Prüfliste.
- `media/icons/nav_import.tga` bleibt liegen, ungenutzt.
- `load_test.lua`, neuer Abschnitt „Navigation“: Gruppen und Reihenfolge (`Navigation.Tabs()`), Freigaben, Import ohne Eintrag; jeder Eintrag und jeder Suchtreffer erreichbar und links markiert; Import aus Companion heraus, zurück, Brotkrume beim zweiten Öffnen; `/wc` import, companion, einstellungen, dungeons, raids, anmeldung, kalender, charakter, materialien, lehrer, gruppe; Sperre (Materialien gesperrt, Import offen); Minikarte über `GoToTab`; Punkt an Companion. Gegenproben: 11, alle gefangen.
- **Ungeprüft im Spiel:** die Reiterleiste auf der Companion-Seite (Abstand zum Kopf der Seite), die Gruppenköpfe in der Spalte.

## [6.12.0.1] – 2026-10-06

**WeintCodex fragt nach deinem Profil.** Loggst du mit einem Charakter ein, der noch kein eigenes Profil hat, fragt WeintCodex einmal: eigenes Profil anlegen, ein vorhandenes wählen oder „Standard“ behalten. Mit dem Kreuz oder Esc kommt die Frage beim nächsten Einloggen wieder.

### Technisch

- **Frage beim Einloggen** (`ui/profiles.lua`), Beta-Test mit 6.12.0.0: „Gut wäre, wenn man direkt darauf hingewiesen wird, ein Profil anzulegen, beim Start vom Spiel.“ Eigener kleiner Dialog (Kachel, 560 × 214, verschiebbar, Esc), zwei Zustände:
  - **frage**: „Eigenes Profil für Name?“ – „Eigenes Profil anlegen“ (`PR.New`, Kopie des Gewählten), „Profil wählen …“ (nur mit mehr als „Standard“, öffnet die Seite), „Standard behalten“; „×“/Esc = später.
  - **angelegt**: „Profil „Name“ angelegt“, gilt nach dem Neuladen – „Jetzt neu laden“ (`K.ReloadButton`, Makro auf sicherem Knopf) und „Später“.
- **Wann** (`PR.ShouldAsk`): einmal je Charakter ohne eigene Wahl (`ui.profileOf`) und ohne Antwort (`ui.profileAsked["Name-Realm"]`, ganzes Konto); nur mit Oberfläche; nie vor dem Willkommen (`ui.asked`) und nie daneben; nicht neben dem Hinweis auf ein Update (`Onboarding.IsShowing`, danach über `OnClosed`); nach `/reload` nur, wenn der Client speichert (`WL.ReloadBlocks`, dieselbe Regel wie beim Willkommen – sonst Schleife); nie im Kampf (`K.AfterCombat`). 2,5 s nach `PLAYER_ENTERING_WORLD`, nach Willkommen (1,5 s). „Später“ endet mit dem Einloggen.
- `load_test.lua`: gefragt nur ohne Wahl und Antwort, mit Oberfläche, nach dem Willkommen, nicht neben Willkommen, Update-Hinweis oder einem Neuladen ohne Speichern, nicht doppelt; „Standard behalten“ für immer; „×“ bis zum Einloggen; „Eigenes Profil anlegen“ legt an, wählt und zeigt „Jetzt neu laden“; „Profil wählen“ nur mit Auswahl, öffnet die Seite; Charakter mit Profil nie gefragt. Gegenproben: 14, alle gefangen – zwei erst nach geschärftem Test; eine war gleichwertig (Anlegen wählt, das beantwortet), die Zeile ist raus.
- **Ungeprüft im Spiel:** der Dialog selbst (Breite der Knöpfe, Umbruch), ob der Zeitpunkt nach dem Hinweis auf ein Update passt.

## [6.12.0.0] – 2026-10-05

**Profile für deine Charaktere.** Jeder Charakter kann seine eigene Oberfläche haben – Einstellungen und Plätze der Rahmen. Unter /wcui → Allgemein → Profile (oder /wcui profil) legst du ein Profil als Kopie an, gibst ihm einen Namen, wählst es für einen Charakter, übernimmst Einstellungen aus einem anderen oder setzt es zurück. Mehrere Charaktere können ein Profil teilen.

**Nichts geht verloren.** Alles, was du bisher eingestellt hast, steht jetzt im Profil „Standard“ – damit starten auch neue Charaktere. Ein Wechsel gilt nach dem Neuladen.

### Technisch

- **Profile** (`ui/kit.lua`, neu `ui/profiles.lua`), Beta-Test: „wcui bräuchte Profile – ein großer Vorteil, wenn man mehrere Charaktere hat.“ Speicher: `ui.profiles[name] = { modules, positions }`, Zuordnung `ui.profileOf["Name-Realm"]` (ohne Eintrag „Standard“). Beim ersten Laden ziehen `ui.modules`/`ui.positions` nach „Standard“ und werden geräumt. Alles über `UIKit.Profile()`: `Store`, `ResetModule`, alle Plätze (Speichern, Anwenden, Ziehen, Pfeiltasten, Rechtsklick, alle zurücksetzen), die Übernahme der Plakettenbewegung (`ui/nameplates.lua`), die Vorauswahl im Willkommen (`ui/welcome.lua`).
- **Fest bis zum Neuladen**: das Profil einer Sitzung wird beim ersten Zugriff gewählt und gehalten (nur wenn der Client den Charakter nennt) – laufende Module lesen nie mitten im Spiel aus einem anderen. Wählen, Kopie, Übernehmen und Zurücksetzen des laufenden Profils melden „Neu laden“.
- **Regeln**: „Standard“ gibt es immer (wird notfalls angelegt), nicht umbenennbar, nicht löschbar; gelöscht wird nur, was weder läuft noch gewählt ist, wer es nutzte, landet bei „Standard“. Namen getrimmt, nicht leer, höchstens 32 Zeichen, nicht vergeben. Kopien tief (keine geteilten Tabellen). Rückfrage über einen Dialog des Spiels vor Übernehmen, Zurücksetzen, Löschen.
- **Nicht im Profil** (ganzes Konto): Hauptschalter, Willkommen, Layout und Spieleinstellungen von vorher (`ui/profile.lua`), Minikartensymbol, verfolgte Quests, Fensterplätze.
- **Seite** Allgemein → Profile (`/wcui profil`, `O.PageIndex`): Profil wählen, „Als Kopie anlegen“ (Name des Charakters, sonst „Name 2“ …), Name ändern, wer es nutzt und ob ein Neuladen aussteht, Einstellungen übernehmen von, Profil zurücksetzen, Profil löschen.
- `load_test.lua`, neuer Abschnitt „Profile“: Umzug nach „Standard“ (Konto-Werte bleiben), „Standard“ immer da, Kopie tief und gewählt, Neuladen gemeldet und Sitzung fest, Einstellungen und Plätze (auch Pfeiltasten) im laufenden Profil, zweiter Charakter bei „Standard“, geteiltes Profil, Umbenennen (Zuordnungen und laufendes Profil ziehen mit – auch wenn ein anderes gewählt ist), ungültige Namen, Übernehmen, Zurücksetzen, Löschen und seine Grenzen, ohne Charakternamen keine Wahl, Willkommen liest aus dem Profil, Seite und Befehl. Bestehende Prüfungen lesen über `UIKit.Profile()`. Gegenproben: 28, alle gefangen – sechs erst nach geschärftem Test; dabei gefunden: **Umbenennen des laufenden Profils, während ein anderes gewählt war, warf die Sitzung auf das gewählte** (die Frage „läuft es?“ kam nach dem Umzug), behoben. Eine Gegenprobe war gleichwertig (leeres Profil), die Zeile ist raus.
- **Ungeprüft im Spiel:** ob `UnitName`/`GetRealmName` beim ersten Zugriff schon antworten (sonst gilt bis zum ersten Zugriff mit Namen „Standard“), der Dialog zur Rückfrage, die Seite.

## [6.11.0.4] – 2026-10-05

**Keine Schrift mehr übereinander.** Auf den Karten unter „Außerdem“ lief eine lange Zeile – etwa die Namen der Waffen – unter „es fehlen …“ durch. Jetzt endet sie davor.

### Technisch

- **Karte „Außerdem“** (`modules/home.lua`), Beta-Test mit 6.11.0.3: „Einhandäxte, … beim Waffenmeister“ lief unter „es fehlen 38s 67k“ durch. Satz und kurze Zeile endeten vor den **Kosten** („70s“, schmal), nicht vor dem breiteren Fehlbetrag darunter. Jetzt stehen beide rechtsbündig in einer Spalte `c.money`, so breit wie der längere (`HM.FitMoney`: gemessen, nie schmaler als geschätzt; `HM.Visible` zählt ohne Farbcodes und eine Münze wie zwei Zeichen); Satz und Zeile enden 18 davor.
- **Gemessen mit 6.11.0.3:** Namen der lernbaren Zauber unter „Als Nächstes“ erscheinen („wenn ich Zauber erlernen kann, stehen diese auch da“); Schraffur der Erfahrung und ihre Legende sichtbar; die Waffenkarte nennt sieben Waffen. **Münzen:** die Karte zeigt „70s“ in Worten – der Rückfall ohne `GetCoinTextureString` greift, die Münzbilder des Spiels erscheinen auf Forever nicht.
- `load_test.lua`: Spalte mindestens so breit wie „es fehlen 27s 20k“, ohne Fehlbetrag mindestens wie die Kosten, ohne Kosten 0; Satz und Zeile an `c.money` verankert (Quelltext geprüft – die Attrappe merkt sich keine Anker); `HM.Visible`. Gegenproben: 8, alle gefangen – eine erst nach zusätzlichem Fall (nur Kosten); eine war gleichwertig, die Bedingung ist raus.

## [6.11.0.3] – 2026-10-05

**Die Übersicht nennt deine Zauber.** Kannst du beim Lehrer etwas lernen, stehen die Zauber mit Symbol und Rang gleich unter „Als Nächstes“ – ohne erst zum Lehrer zu wechseln. Fährst du mit der Maus darüber, zeigt das Spiel den Zauber. Bei den Waffen stehen die Namen ebenso da.

**Dein Weg verrät, was kommt.** Fahr mit der Maus über eine Stufe in „Dein Weg“, und du siehst, welche Zauber sie bringt und welcher Dungeon sich öffnet – auch die Namen, die unten nicht ganz hinpassen.

### Technisch

- **Startseite, Namen** (`modules/home.lua`), Beta-Test mit 6.11.0.2: „Cool wäre eine Auflistung, welche Zauber das sind, statt erst auf die Lehrerkarte zu klicken.“ Die Schritte Lehrer und Waffen tragen `spells` (IDs der jetzt lernbaren; Waffen nur `key == "now"`), `unnamed` und bei den Waffen `where`. Namen, Rang und Symbol nennt erst beim Zeichnen der Client (`HM.SpellLabel` über `Trainer.SpellInfo`; fehlt ein Name noch, „Zauber 123“ wie auf der Lehrerseite, `SPELL_DATA_LOAD_RESULT` füllt neu). `HM.Steps` bleibt ohne Client.
- **Als Nächstes**: Namenszeile unter der Einzelheit (`HM.LayoutChips`): Symbol 20, Name 13, Rang 11, Abstand 18, höchstens `HM.CHIPS` (8); was nicht in die Breite bis zum Knopf passt (`HM.ChipRoom`, gemessen, Breiten der Namen gemessen und nie schmaler als geschätzt), steht als „+N weitere“ dahinter; der erste steht immer, notfalls gekürzt. Tooltip des Spiels je Name (`SetSpellByID`). Mit Namenszeile rückt der Textblock an die Oberkante der Stufenkachel und die Erfahrung um `HM.LIST_H` (10) tiefer (`HM.PlaceXP`); volle Seite jetzt 704 (`HM.PageHeight`, Grenze 716).
- **Außerdem**: Karte Waffen mit Namen – „Einhandäxte, Bogen – optional, beim Waffenmeister“ (zu lang kürzt die Zeile am Ende).
- **Dein Weg**: jede Spalte mit neuen Zaubern oder Dungeon ist ein Knopf mit Tooltip (`HM.ColumnLines`: Zauber mit Symbol und Rang, „Dungeon: …“ in Blau) und leichtem Schein beim Drüberfahren; „du“ und leere Stufen ohne. `HM.Levels` trägt dafür `ids`.
- Vorschau vor dem Release gerendert (breit und kleinstes Fenster).
- `load_test.lua`: IDs am Schritt (Waffen nur lernbare), Namenszeile mit Namen und Knöpfen, Erfahrung darunter, Überlauf „+N weitere“/„+1 weiterer“, erster Name auch im schmalsten Fall, fehlender Name „Zauber 2“, ohne Liste alles am alten Platz, Karte Waffen mit Namen, Weg-Tooltip (Zauber mit Symbol und Rang, Dungeon in Blau, nichts bei „du“), gerechnete = gezeichnete Seitenhöhe. Gegenproben: 21, alle gefangen – drei erst nach geschärftem Test (Einzahl, Seitenhöhe; eine Bedingung war überflüssig und ist raus).
- **Ungeprüft im Spiel:** wie breit die Namen tatsächlich laufen (Schätzung 0,56 je Zeichen), ob die Symbole erscheinen, Tooltips.

## [6.11.0.2] – 2026-10-05

**Die Übersicht nach deinem Entwurf.** Oben „Als Nächstes“ mit deiner Stufe, dem wichtigsten Schritt und deiner Erfahrung – schraffiert siehst du, wie weit dich die abgabebereiten Quests bringen. Darunter „Außerdem“ als eigene Karten mit Kosten in Münzen, und „Dein Weg“ zeigt die nächsten acht Stufen nebeneinander: neue Zauber, Dungeons, die sich öffnen.

**Quests auf der Karte.** Sind Quests abgabebereit, öffnet „Auf der Karte zeigen“ die Weltkarte.

**Kein seltsames Zeichen mehr in Überschriften.** Ein „ß“ in einer Überschrift in Großbuchstaben stand als kleines Zeichen zwischen den Versalien – jetzt heißt es „AUSSERDEM“.

### Technisch

- **Startseite nach dem Entwurf des Spielers** (`modules/home.lua`), Beta-Test mit 6.11.0.1: „So wie du das in Design gemacht hast, wäre es am besten – das hätte ich gerne so“ (Design-Leinwand „WeintCodex Übersicht“). Nachgebaut mit den Maßen des Entwurfs, innen höchstens 1.040 breit (`HM.MAX_W`):
  - **Als Nächstes**: Karte mit Rahmen (Radius 14), Feld der Stufe 96 (Beschriftung, Zahl 40, Klasse in der Klassenfarbe), Art in Versalien mit Laufweite, Satz 30, Einzelheit 14 (Erfahrung hervorgehoben), Knopf 42. Darunter die Erfahrung: „2.160 / 4.500 EP bis Stufe 8 · 48 %“, rechts „nach Abgabe 75 % · erholt …“ (über 100 %: „nach Abgabe Stufe 8“), Leiste 10 hoch mit erreichtem Teil, schraffiertem Teil für abgabebereite Quests und Trennstrich, Legende. Ohne Antwort zur Erfahrung kein Block (nie 0 %).
  - **Außerdem**: Überschrift mit Zahl, je weiterem Schritt eine Karte (Symbol im Feld 44, Satz, kurze Zeile `sub`, Kosten und Fehlbetrag in Münzen über `GetCoinTextureString`, Knopf). Fehlbetrag bei Waffen in Bernstein (`optional`), beim Lehrer in Rot. Ohne weiteren Schritt fällt der Abschnitt weg.
  - **Dein Weg**: die nächsten acht Stufen einzeln (`HM.Levels`): Kreis = du, Quadrat = neue Zauber, Raute = Dungeon öffnet (Namen in Blau, zwei Zeilen), kleiner Punkt = nichts Neues. Linie durch die Marken, vom Kreis aus in der Klassenfarbe so weit, wie die Erfahrung zur nächsten Stufe reicht. Legende rechts in der Überschrift.
  - **Quests**: Knopf „Auf der Karte zeigen“ über `QuestMap._OpenMap` (nur `C_Map.OpenWorldMap`, nie im Kampf – die Regel aus 6.6.0.1).
- **Eigene Grafiken** (`.github/scripts/make_ui_media.py`, `make_home_media`): Ecken mit Rahmen für die Radien 8/12/14 (Maske in der Farbe des Untergrunds + Bogen in der Farbe des Rahmens – `CutCorners` allein schnitte den Rahmen an den Ecken ab), Kreis, Raute, kachelbare Schraffur, Linien-Symbole Buch, Ausrufezeichen, Tor, Hammer (Waffen: die gekreuzten Schwerter von 6.3). Weiß, gefärbt per `SetVertexColor`.
- **Abweichungen vom Entwurf**, weil das Spiel es nicht hergibt: Laufweite über Haar-Leerzeichen (U+200A, in IBM Plex Sans vorhanden, mit fontTools geprüft) statt 0,12 em; Newsreader statt IBM Plex Serif (die Anzeigeschrift des ganzen Addons); Knöpfe aus dem Baukasten (Radius 6, ohne Rahmen); Symbole als Texturen; Navigationsspalte und Titelleiste unverändert – der Entwurf zeigt sie anders (Sätze statt Versalien, Symbole, Konto unten), das ist ein eigener Schritt.
- Vorschau vor dem Release als Bild gerendert (HTML mit denselben Maßen, breit und im kleinsten Fenster) – dabei gefunden: „STUFE“ stieß an die große Zahl.
- `WeintCodex.Upper` (`core/ui.lua`), Beta-Test mit 6.11.0.1: „AUßERDEM“ – `UTF8_UPPER` kannte kein „ß“, es blieb klein und sah in der Monoschrift wie ein Beta aus. Jetzt „SS“ (Duden; das große ẞ fehlt in vielen Schriften). Gilt für jede versale Überschrift.
- **Gemessen mit 6.11.0.1:** Startseite wie die Vorschau – Kachel mit Stufe, Klasse und Erfahrung, Symbol der Waffen erscheint, Linie im Weg sichtbar.
- `load_test.lua`: das Bild des Entwurfs (Stufe 7, 2 Quests mit 1.220 EP, 4 Waffen bei 12s 80k) → Kachel, Erfahrung „48 %“/„nach Abgabe 75 %“, Leiste 0,48/0,75, eine Karte „Außerdem“ mit „40s“ und „es fehlen 27s 20k“ in Bernstein, Weg 7–14 mit Kreis, Punkt bei 8, Raute bei 13, Linie 48 %; drei Schritte → zwei Karten; ohne Erfahrung kein Block; nichts offen ohne „Außerdem“; ohne Stufe „–“; Karte nur über questmap; Laufweite trennt kein „ä“; ß → SS. Gegenproben: 16, alle gefangen – eine (Laufweite) erst nach geschärftem Test.
- **Ungeprüft im Spiel:** alles Neue – Ecken mit Rahmen, Schraffur (Kachelung über „REPEAT“), Haar-Leerzeichen, Münzen, ob die Weltkarte aufgeht.

## [6.11.0.1] – 2026-10-05

**Die Übersicht ist aufgeräumt.** Oben steht groß, was als Nächstes dran ist – mit deiner Stufe und wie weit es bis zur nächsten ist. Darunter links, was sonst noch ansteht, mit Symbol, und rechts dein Weg als Liste der nächsten Stufen.

### Technisch

- **Startseite, Gestalt** (`modules/home.lua`), Beta-Test mit 6.11.0.0: „sieht noch nicht schön aus“ (Inhalt passte). Das Bild: eine Tabelle über 1.400 Bildpunkte, die Überschrift ein zweites Mal als erste Zeile, gesperrte Kleinschrift als Zeilenkopf, der Weg als Punkte in einer langen leeren Leiste, die halbe Seite leer.
- Neu: **Kachel** oben mit dem wichtigsten Schritt (Satz, Einzelheit, Knopf), links ein Feld mit der Stufe, unten die Erfahrung zur nächsten Stufe (`UIXPBar.Experience`; ohne Antwort keine Leiste, nie 0 %). Darunter zwei gleich hohe Karten: **Außerdem** (die übrigen Schritte, Symbol aus `HM.ICONS` – nur Symbole, die WeintCodex schon zeigt –, Einzelheit bis zwei Zeilen) und **Dein Weg** senkrecht, eine Stufe je Zeile mit Linie. Innen höchstens 1.180 breit, mittig (`HM.InnerWidth`). Der erste Schritt steht nur noch in der Kachel.
- Vorschau vor dem Release als Bild gerendert (HTML mit denselben Schriften, Farben und Maßen), breit und im kleinsten Fenster – dabei gefunden: im schmalen Fenster schnitt der Knopf „es fehlen …“ ab, daher zwei Zeilen.
- `load_test.lua`: Kachel (Satz, Knopf, Stufe, Klasse, „21 % bis Stufe 4“), erster Schritt nicht doppelt, drei Schritte verteilt (Kachel + zwei Zeilen mit Symbol), ohne Erfahrung keine Leiste, Weg mit Linie, „du bist hier“, ohne Stufe „–“, Breite höchstens 1.180, Karten hoch genug für ihre Zeilen, volle Höhe 480. Gegenproben: 9, alle gefangen.
- **Ungeprüft im Spiel:** wie Kachel und Karten im Spiel wirken; ob die Symbole erscheinen.

## [6.11.0.0] – 2026-10-05

**Die Übersicht sagt dir, was als Nächstes dran ist.** Statt Datum, Erfahrungsleiste und drei vollen Spalten stehen dort höchstens drei Schritte, das Wichtigste zuerst – Zauber beim Lehrer, Quests zur Abgabe, ein zerbrochener Gegenstand, ein Dungeon, für den du Quests hast. Ein Knopf bringt dich jeweils hin.

**Dein Weg.** Darunter siehst du die nächsten Stufen, an denen etwas Neues kommt: neue Zauber beim Lehrer und Dungeons, die sich öffnen.

**Leere Ausrüstungsplätze sind kein Mangel mehr.** Mit Stufe 3 hat jeder noch keinen Helm und keinen Umhang – die Übersicht und der rote Punkt am Charakter melden nur noch zerbrochene Gegenstände. Reicht dein Gold für Zauber oder Waffen nicht, steht das dabei.

### Technisch

- **Startseite neu** (`modules/home.lua`, `WeintCodex.Home`; raus aus `core/navigation.lua`, dort −600 Zeilen). Beta-Test mit 6.10.4.9 (Paladin, Stufe 3): „sehr schwierig, das muss anders“ – Forever ist ein neues Spiel, alle fangen neu an, Raids sind erst einmal egal. Das Bild zeigte: Überschrift „11 Dinge sind noch offen“ (leere Plätze), „0 lernbar“ neben „4 Waffenfertigkeiten lernbar“ und „Alles gelernt“, überlappender Text („BEKANNTFÜR“), „Gegenstandsstufe 0.3“, drei fast leere Karten, Companion-Zeile.
- Aufbau: Kopf (Stufe · Klasse, Überschrift = erster Schritt), **Als Nächstes** (`HM.Steps`, höchstens 3: Lehrer → Quests abgabebereit → zerbrochen → Dungeon mit Quests im Log → Waffen → Dungeon für die Stufe), **Dein Weg** (`HM.Path`, die nächsten 5 Stufen mit neuen Zaubern bzw. Dungeons). `HM.Context()` fragt, `Steps`/`Path` sind rein, `HM.Fill` füllt eine einmal gebaute Seite. Ereignisse (Stufe, Zauber, Questlog, Gold, Haltbarkeit) füllen neu, gebündelt.
- Weg: Datum, Erfahrungsleiste, Gegenstandsstufe, Spalte Ausrüstung, Companion-Zeile, Zahl an „Schlachtzüge“. Leere Plätze setzen den roten Punkt am Charakter nicht mehr (`SetTabBadge`, nur `broken`).
- Ehrlich bleibt: ohne Stufe kein Dungeon und kein Weg („Willkommen zurück“), ohne Gold „unbekannt“, Quests ohne Antwort des Clients zählen nicht.
- Tour (`core/onboarding.lua`) und `docs/architecture/overview.md` beschreiben die neue Seite.
- `load_test.lua`: das Bild aus dem Beta-Test (11 leere Plätze, 4 Waffen) → ein Schritt „Waffen“, kein „offen“, Gold fehlt 38s 17k ohne Rot; Lehrer reicht/fehlt/unbekannt; Quests; Reparieren; Reihenfolge und Obergrenze; Dungeon mit Quests vor passendem; ohne Stufe nichts geraten; Weg aufsteigend, ohne Vergangenes, höchstens 5; Seite einmal gebaut, Zeilen und Weg gefüllt, Knopf wählt den Dungeon vor; volle Höhe 500 ≤ kleinstes Fenster. Gegenproben: 13, alle gefangen.
- **Ungeprüft im Spiel:** alles an der neuen Seite – Aussehen, ob die Schritte stimmen, ob der Dungeon-Knopf auf dem richtigen Dungeon landet.

## [6.10.4.9] – 2026-10-05

**Nichts Neues im Spiel.** Diese Fassung hält fest, was in der letzten Testrunde im Spiel geprüft wurde – und was noch nicht.

### Technisch

- Keine Änderung am Code; Version, damit Release, `main` und CHANGELOG auf einem Stand sind.
- **Ende der Testrunde 6.10.4.2–6.10.4.8.** Im Spiel bestätigt: Linie in Zauberbuch und Talenten, Gildenbank ohne Wappen, Gildenmitglieder (klein und groß), Gilde „Info“, Post ohne Fläche daneben, Gildenchat, Melden an Gilde und Sagen über die Eingabezeile, Brief (`ItemTextFrame`), Questtext, Questlog, Klassen- und Berufslehrer, Händler.
- **Ungeprüft** (nicht ausprobiert – kein Fehler bekannt, aber auch nichts gesehen):
  - Handel mit einem anderen Spieler.
  - Würfeln um Beute und Rolle festlegen – brauchen eine Gruppe.
  - Fächer der Gildenbank – fehlendes Recht.
  - Auktionshaus, Reiter „Verkaufen“ und „Auktionen“.
  - Geöffneter Brief in der Post (`OpenMailFrame`).
  - Währungen, Ignorierliste.
  - Leiste beim Berufslehrer in 6.10.4.8: dass die Füllung nach dem Wechsel auf `K.BAR_TEXTURE` blau bleibt und nicht weiß wird. Bei 1/75 nicht zu erkennen.
  - Melden mit Flüstern über die Eingabezeile (Gilde und Sagen gemessen, derselbe Weg).

## [6.10.4.8] – 2026-10-05

**Die Leiste beim Berufslehrer ist wieder blau.** Dunkel war sie schlecht zu erkennen – jetzt trägt sie das Blau, das du von der Fertigkeit kennst, flach und ohne grauen Rahmen.

### Technisch

- **Berufslehrer** (`ui/classtrainer.lua`), Beta-Test mit 6.10.4.7: „dunkel kann man schlecht erkennen, der Wiedererkennungswert ist nicht gegeben“. Gold (6.10.4.6) und dunkle Rinne (6.10.4.7) sind zurückgenommen: die Farbe der Füllung bleibt die des Spiels (kein `SetStatusBarColor` mehr, auch nicht je Durchlauf), `ClassTrainerStatusBarBackground` (blaue Farbfläche) bleibt sichtbar. Weiter weg: der Rahmen `…Left/Middle/Right`; weiter flach: Füllung `K.BAR_TEXTURE`, 1 px Rand. Kein eigener Blauton – die Farbe kommt aus dem Spiel, nicht aus `core/ui.lua`. Blau ist hier keine zweite Akzentfarbe, sondern die Farbe, an der man die Leiste der Fertigkeit erkennt – wie die Zustandsfarben.
- `load_test.lua`: Rahmen weg, flach, blaue Fläche sichtbar, Farbe der Füllung nie gesetzt. Gegenproben: 3, alle gefangen.

## [6.10.4.7] – 2026-10-05

**Berufslehrer ohne blauen Rest.** Hinter der Leiste mit deinem Fertigkeitsstand lag noch eine blaue Fläche des Spiels; jetzt ist die Rinne dunkel wie bei den anderen Leisten.

### Technisch

- **Berufslehrer** (`ui/classtrainer.lua`), gemessen mit 6.10.4.6 (Angeln, 1/75): sichtbar `ClassTrainerStatusBarBackground` – eine Farbfläche des Spiels (FileData ID 0) in Blau auf `BACKGROUND` 0, also **über** unserer Rinne (−8). Bei 1/75 ist die goldene Füllung kaum breiter als ein Strich, die Leiste wirkte deshalb ganz blau. Jetzt Teil von `CT.BAR_PARTS`, Deckkraft 0. Die Füllung meldet 130871 – vermutlich `WHITE8X8` (`K.BAR_TEXTURE`), nicht nachgeschlagen.
- **Gemessen mit 6.10.4.6:** Melden an Gilde und Sagen über die Eingabezeile klappt. Brief (`ItemTextFrame`) ohne Rest: Kante in Gold, Bildlauf des Spiels, Text lesbar. Berufslehrer sonst passend (Zeilen flach, Markierung bleibt).
- `load_test.lua`: die Farbfläche (ID 0) ist nach dem Durchlauf weg. Gegenprobe: 1, gefangen.

## [6.10.4.6] – 2026-10-05

**Schadensanzeige in die Gilde ohne Fehlermeldung.** Das Spiel lässt Addons nicht selbst in die Gilde schreiben – die Meldung brach mit einem Lua-Fehler ab. Für Gilde, Sagen und Flüstern legt die Sprechblase die Meldung jetzt als eine Zeile in die Eingabezeile des Chats; mit Enter schickst du sie ab. In die Gruppe meldet sie weiter direkt.

**Berufslehrer in Gold.** Die Leiste mit deinem Fertigkeitsstand oben im Fenster ist flach und golden statt blau mit grauem Rahmen.

### Technisch

- **In den Chat melden** (`ui/damagemeter.lua`), gemessen 05.10.2026: an die Gilde → `ADDON_ACTION_BLOCKED` („geschützte Funktion UNKNOWN()“, `damagemeter.lua:2365` im `pcall`), obwohl der Aufruf synchron im Klick lief. `pcall` fängt eine Sperre nicht – der Spieler sah einen Lua-Fehler, gemeldet wurde nichts. Selbst geschrieben wird nur noch in `DM.DIRECT` (Gruppe – gemessen; Schlachtzug, Instanz – dieselbe Sorte, ungemessen). Gilde, Sagen, Flüstern: `DM.OneLine` fasst Kopf und Plätze in **eine** Zeile (ganze Plätze, höchstens 255 Bytes samt „/g “, „/s “ bzw. „/w Name “), `DM.ToChatBox` legt sie über `ChatFrame_OpenChat` (sonst `ChatFrameUtil.OpenChat`) in die Eingabezeile; Enter sendet – dann schreibt das Spiel. Menü: „Gilde (Enter sendet)“ usw., Hinweis im eigenen Chat. Ungemessen: ob die Eingabezeile auf Forever so aufgeht (sonst ein Hinweis, kein Fehler).
- **Berufslehrer** (`ui/classtrainer.lua`), gemessen (Schmiedekunst): `ClassTrainerStatusBar` mit Rahmen `…Left/Middle/Right` (410251) und blauer Füllung (136570). Rahmen weg, Füllung `K.BAR_TEXTURE` in Gold, je Durchlauf nachgefärbt, wenn das Spiel sie umfärbt (nur bei Abweichung), dunkle Rinne, 1 px Rand. Bericht: „Leiste der Fertigkeit flach“ (beim Klassenlehrer „–“).
- **Gemessen:** Zauberbuch und Talente – die Linie hinter den Überschriften steht (Bildschirmfoto). Gilde „Info“ passt. Questtext (Quest annehmen), Questlog an der Karte, Klassenlehrer, Händler ohne Rest.
- `load_test.lua`: Gilde/Sagen/Flüstern nichts gesendet, eine Zeile mit „/g “, „/w Freund “, „/s “ in der Eingabezeile, Hinweis auf Enter; Gruppe weiter direkt; 30 Plätze → höchstens 255 Bytes, nur ganze; ohne oder mit fehlerhafter Eingabezeile ein Hinweis. Lehrer: Rahmen weg, flach, Gold, nicht je Durchlauf neu gefärbt, nach Umfärben des Spiels wieder Gold, Bericht. Gegenproben: 12, alle gefangen – eine erst nach geschärftem Test.

## [6.10.4.5] – 2026-10-05

**Der Reiter „Info“ der Gilde ohne Pergament.** Nachricht des Tages, Gildeninformation und Gildenneuigkeiten stehen jetzt auf ruhigen dunklen Flächen statt auf braunem Pergament mit grauen Rändern und Holzleiste.

### Technisch

- **Gilde & Communitys, Reiter „Info“** (`ui/community.lua`, `CO.SkinDetails`), Beta-Test mit 6.10.4.4: „muss auch noch angeglichen werden“. Gemessen (`/wcui fenster`): `CommunitiesFrameGuildDetailsFrame` mit den Flächen `Info` und `News` – je Pergament und Kopfbalken (410251), in `Info` eine Holzleiste (130968, `Bar2Left`), am Rahmen graue Ränder (`InsetBorder*`, auch die „…2“ zwischen den Flächen, „UI-Frame-Inner*“), Leder hinter dem Bildlauf der News (374154). Flächen über `W.OwnBackground` (eigene Bilder weg, Innenfläche), Ränder je Durchlauf nach Atlas weg, Leder weg. Überschriften, Texte, „Log ansehen“ bleiben. Bericht: „Info: Flächen n, Ränder weg n“.
- **Gemessen mit 6.10.4.4:** große Mitgliederansicht ohne hellen Rand. Zauberbuch: „Linie: 611 breit, 1.00 hoch = 1.00 Bildpunkte, **Oberkante bei Bildpunkt 918.00**“ – die Verschiebung aus 6.10.4.3 wirkt; ob die Linie im Bild zu sehen ist, steht noch aus.
- `load_test.lua`: Ränder nach Atlas weg (Fremdes bleibt), Pergament, Kopfbalken, Holzleiste und Leder weg, Überschrift bleibt, Bericht. Gegenproben: 6, alle gefangen.

## [6.10.4.4] – 2026-10-05

**Gildenmitglieder ohne hellen Rand.** In der großen Mitgliederansicht saß um die Liste und die Spaltenköpfe noch ein grauer Rahmen, hinter den Köpfen Marmor – beides ist weg.

### Technisch

- **Mitgliederliste, Ansicht „Mitglieder groß“** (`ui/community.lua`, `CO.SkinMembers`), Beta-Test mit 6.10.4.3: „ein hellerer Rand, das ist noch fehlerhaft“. `/wcui fenster` auf dem Reiter: die Spaltenköpfe `MemberList.ColumnDisplay` tragen einen **zweiten** grauen Rahmen (`InsetBorderTop/Left/TopLeft/TopRight/BottomLeft`, „UI-Frame-Inner*“) und Marmor (`Background`, 374155) – in 6.10.4.3 nicht gemessen, weil nur die kleine Ansicht neben dem Chat vorlag. Weg (`CO.COLUMN_PARTS`, je Durchlauf). Der Rahmen der Liste (`InsetFrame.NineSlice`) wird jetzt zusätzlich Bild für Bild ausgeblendet – nur den Rahmen auf 0 zu setzen, ließ sich im Bericht nicht von „sichtbar“ unterscheiden.
- **Gemessen mit 6.10.4.3:** Gildenbank ohne Wappen, Mitgliederzeilen ohne Bänder (Rang, Klasse, Namensfarben bleiben) – „passt alles soweit“.
- `load_test.lua`: alle gemessenen Teile der Spaltenköpfe weg (Namen fest im Test, nicht aus `CO.COLUMN_PARTS` – sonst prüft der Test die Liste gegen sich selbst), jedes Bild des Rahmens weg. Gegenproben: 5, alle gefangen – eine erst nach dem festen Namen im Test.

## [6.10.4.3] – 2026-10-05

**Die Linie hinter den Überschriften, zweiter Anlauf.** Im Zauberbuch und an den Talentbäumen lag die feine Linie genau zwischen zwei Bildpunkten und wurde deshalb nicht gezeichnet. Jetzt liegt sie auf ganzen Bildpunkten.

**Gildenbank ohne Wappen.** Das Wappen ragte allein über den oberen Rand des Fensters; jetzt beginnt die Gildenbank so ruhig wie die anderen Fenster.

**Die Mitgliederliste der Gilde passt dazu.** Grauer Rand, Leder hinter dem Bildlauf und die grauen Bänder hinter jedem Namen sind weg – die Liste steht auf derselben Fläche wie Chat und Communitys, ohne dunkler zu werden. Rang, Status und Namensfarben bleiben.

### Technisch

- **Linie hinter Überschriften – die Vermutung aus 6.10.4.2 war falsch.** Gemessen mit 6.10.4.2 (`/wcui fenster`, Zauberbuch): „Linie: 614 breit, 1.00 hoch = 1.00 Bildpunkte, Oberkante bei Bildpunkt 866.50, sichtbar ja“ – und im Bild nichts. Die Höhe war schon ein Bildpunkt. Die Linie ist mit ihrer **Mitte** an der Mitte der Raute verankert (`LEFT` an `CENTER`); liegt die auf einem ganzen Bildpunkt, liegen Ober- und Unterkante auf halben, und das Spiel rundet beide auf dieselbe Zeile. Ohne die Zeile im Bericht wäre das ein vierter Rateversuch geworden. **`S.PixelY(t, y)`** (`ui/style.lua`): der Versatz in y, mit dem die Oberkante auf einem ganzen Bildpunkt liegt – je Durchlauf (Blättern, Ziehen), gesetzt nur bei Änderung, Versatz bleibt unter einem Bildpunkt. Zauberbuch (`h.lineY`) und Talente. `S.PixelLine` bleibt (schadet nicht, hilft bei kleiner Skalierung). Betrifft im Prinzip jede an ihrer Mitte verankerte Linie von einem Bildpunkt; umgestellt sind nur die zwei gemessenen.
- **Gildenbank** (`ui/bank.lua`), Beta-Test mit 6.10.4.2: „sieht oben in der Mitte ziemlich blöd aus“ – ohne Flügel ragte das Wappen allein über die Kachel. Jetzt ganz weg: `GuildBankEmblemBackground*`, `GuildBankEmblem*`, `GuildBankEmblemBorder*` je Ecke (12, gemessen), Bericht „Wappen weg n“. In Gilde & Communitys bleibt es, dort sitzt es im Fenster.
- **Mitgliederliste** (`ui/community.lua`, `CO.SkinMembers`), Beta-Test: „die Gildenmitgliederliste etwas besser einarbeiten“. Weg: `MemberList.InsetFrame.NineSlice` („UI-Frame-Inner*“), Leder `ScrollBar.Background` (374154), je Zeile die Bänder 410251 und 131128 (Zeilen werden beim Blättern weiterverwendet – je Durchlauf, ohne neue Tabelle). Keine Innenfläche darüber: 6.6.3.3 wollte die Liste „nicht verdunkelt“, `W.INSET_KEEP` bleibt. Rang, Anwesenheit, Sprachchat, Namensfarben, Wasserzeichen bleiben. Bericht „Zeilen ohne Band n“.
- **Gemessen:** Post – die Fläche neben dem Fenster ist weg (`CP.Clamp` aus 6.10.4.2 wirkt). Gildenchat – Eingabe flach.
- `load_test.lua`: Linie mit Oberkante bei 866,5 → um einen halben Bildpunkt verschoben, danach ganz, nicht je Durchlauf neu gesetzt, Bericht 866.00; `S.PixelY` selbst (fast ganz bleibt, Versatz wandert nicht, ohne Lage nichts); dasselbe an den Talenten. Gildenbank: alle 12 Teile des Wappens weg, Bericht. Mitgliederliste: Rand, Leder, beide Bänder weg, Rang bleibt, nicht verdunkelt, Bericht. Gegenproben: 16, alle gefangen – zwei erst nach geschärftem Test.

## [6.10.4.2] – 2026-10-05

**Die Linie hinter den Überschriften ist jetzt einen Bildpunkt hoch.** Im Zauberbuch („Allgemein“) und an den Namen der Talentbäume stand bisher nur die Raute. Die feine Linie dahinter war vermutlich schmaler als ein Bildpunkt und verschwand. Fehlt sie noch, sagt /wcui fenster jetzt, wie hoch sie ist.

**Der Reiter der Sammlung ist flach.** „Gegenstände“ unter den Vorlagen trug noch das Gold des Spiels; jetzt sieht er aus wie die Reiter in Händler, Post und Kontakten, der gewählte mit goldenem Rand.

**Kein dunkles Rechteck mehr neben der Post.** Die Fläche hinter dem Posteingang ragte rechts und unten über das Fenster hinaus; jetzt endet sie am Rand.

**Gildenbank und Gildenchat ohne Reste des Spiels.** Die Reiter der Gildenbank sind flach, der Betrag steht ohne Goldrahmen, die goldenen Flügel am Wappen sind weg – das Wappen selbst bleibt. Die Eingabezeile im Gildenchat ist eine flache Leiste statt des hellen runden Rahmens.

### Technisch

Messrunde im Spiel (05.10.2026, Client 1.60.1): Raute zu sehen, Linie nicht – im Zauberbuch **und** an den Talentbäumen, im Bildschirmfoto Bildpunkt für Bildpunkt nachgeprüft. Zweimal vergeblich behoben: 6.7.8.0 (Anker), 6.8.0.4 (Deckkraft 0.9 an den Talenten). Dunkler Grund und Raute am selben Rahmen sind zu sehen – übrig bleibt die Höhe.

- **`S.PixelLine(t)`** (`ui/style.lua`): Höhe = ein Bildpunkt (`768 / GetPhysicalScreenSize-Höhe / GetEffectiveScale`), nie unter 1 Einheit. Bei kleiner Skalierung ist eine Einheit weniger als ein Bildpunkt; das Spiel rundet Ober- und Unterkante je nach Lage auf dieselbe Zeile, und die Linie hat die Höhe 0. Dieselbe Linie in den Berufen traf zufällig. Läuft in jedem Durchlauf (Skalierung ändert sich), setzt nur bei Änderung, ohne Tabelle. **Vermutung, nicht gemessen** – deshalb:
- **`S.LineReport(t)`**: `/wcui fenster` nennt im Zauberbuch und in den Talenten die Linie – Breite, Höhe in Einheiten und Bildpunkten, Oberkante in Bildpunkten, sichtbar. Ist sie wieder nicht zu sehen, sagt der Bericht, woran es nicht lag.
- **Sammlung** (`ui/calm.lua`, `LF.TABS`): `/wcui fenster` auf „Vorlagen“ zeigte `WardrobeCollectionFrameTab1` mit `uiframe-activetab-*`/`uiframe-tab-*` – der einzige Rest des Spiels. Flach über `W.SkinTab`, gewählt nach `WardrobeCollectionFrame.selectedTab` (Tab2 „Sets“, falls der Client ihn hat); der Bericht nennt „Reiter oben n“. Erst falsch geschrieben: `selected == i or nil` machte aus „nicht gewählt“ ein „weiß nicht“, und beide Reiter wurden gold – die Falle `x and false or nil`, vom Test gefangen.
- **Post** (`ui/calmparts.lua`, `CP.Clamp`), Beta-Test: „transparenter Rahmen neben dem Fenster“. Das Pergament des Posteingangs (530419) ist ein Bild von 512 × 512, größer als das Fenster; der Rest war durchsichtig, unsere Innenfläche an seiner Stelle (`Patch`, Art `bg`) nicht. Jede Innenfläche an der Stelle eines Bildes wird jetzt am Fenster abgeschnitten: verankert am Bild, mit Abständen, wo es übersteht – beim Ziehen bleiben sie gleich, gesetzt wird nur bei Änderung. Gilt für alle Fenster aus Bausteinen (Handel, Bank, Post, Kontakte, Gildenbank).
- **Gildenbank** (`ui/bank.lua`, `WeintCodex.UIGuildBank`, neu aus Bausteinen; gemessen ohne Befugnis für die Fächer): Reiter unten `GuildBankFrameTab1–4` („uiframe-tab-*“) flach, gewählt nach `selectedTab`; Goldrahmen um „Verfügbarer Betrag“ (525911 wie an der Bank, `GuildBankFrameLeft/Middle/Right`) als Leiste ohne Rand; goldene Flügel am Wappen (132069, `Emblem.Left/Right`) weg. Das Wappen selbst bleibt wie in Gilde & Communitys (Beta-Test 6.6.2.2 wollte es dort zurück). Fächer und Plätze: ungemessen.
- **Gilde & Communitys** (`ui/community.lua`): die Eingabezeile `.ChatEditBox` trug Left/Mid/Right (375507, 389190, 375508) – heller runder Rahmen. Weg, das Feld flach wie die Felder der Post (`CP.Flat`); der Bericht nennt „Eingabe flach“. Mitgliederliste mit Rahmen und Leder hinter dem Bildlauf bleibt wie gewollt („im Normalzustand“, 6.6.3.3), ebenso das Wappen oben links.
- **Gemessen in dieser Runde:** `Enum.StatusBarInterpolation` gibt es, die Plaketten gleiten. Zauberbuch: Überschrift „Allgemein“ gefunden. Talente: Wolken und Funken liegen richtig. Berufe: Titel der Rezeptkarte gefunden, Rahmen des Spiels 0 Bilder. Sammlung: Seitenreiter gestaltet, Plätze der Vorlagen, Klassenauswahl, Suche und Filter bleiben wie gewollt. Kontakte: „Kürzliche Verbündete“ (Einladen-Knöpfe je Zeile und Trennlinien des Spiels bleiben – Inhalt) und „Schlachtzug“ (Knöpfe flach, Häkchen bleibt) ohne Rest. Auktionshaus „Kaufen“ (leer) und Händler ohne Rest. Währungen, Ignorierliste, Fächer der Gildenbank, „Verkaufen“/„Auktionen“: noch nicht messbar.
- `load_test.lua`: Linie ohne Bildschirmmaß 1 hoch, bei Skalierung 0,5 auf 1920×1080 genau ein Bildpunkt (1,42), bei 1,0 nicht unter 1, folgt der Skalierung ohne neuen Text, Bericht mit Bildpunkten; dasselbe an den Talenten. Sammlung: Gold des Spiels am Reiter weg, gewählter in Gold, folgt der Wahl, Bericht. Post: Fläche am Fenster abgeschnitten, beim Ziehen nicht neu gesetzt, innen genau am Bild. Gildenbank: Reiter, Geld, Flügel, Wappen bleibt. Gildenchat: Eingabe flach, Bericht ohne Eingabe. Gegenproben: 9 (Linie), 6 (Sammlung) und 14 (Post, Gildenbank, Gildenchat), alle gefangen – eine erst nach geschärftem Test.

## [6.10.4.1] – 2026-10-04

**Gegner per Mouseover markieren.** In Dungeons und Schlachtzügen: Maus über einen Gegner, mittlere Maustaste – er bekommt die nächste freie Markierung, Totenkopf zuerst, und niemand wird doppelt markiert. Taste, Orte und Markierungen stellst du unter /wcui → Komfort → Automark ein. Nur außerhalb des Kampfes, und nur mit Tastendruck: von sich aus lässt das Spiel Addons nicht markieren.

**Geschlossene Fenster kommen an ihren Platz zurück.** Ein verschobenes Fenster bleibt dort, solange es offen ist; nach dem Schließen öffnet es wieder an seinem gewohnten Platz.

### Technisch

- **Fenster** (`ui/movewindows.lua`), Beta-Test: „wenn ein Fenster geschlossen wurde, soll es wieder dort auftauchen, wo es eigentlich sein sollte“. Der Platz gilt nur noch, solange das Fenster offen ist (`MW.open`, nicht gespeichert); auch nach `UpdateUIPanelPositions` (zweites Fenster geht auf) bleibt es dort. Beim Schließen (`OnHide`) an den Platz des Spiels (`MW.default`) – nur, wenn es verschoben war; ein geschütztes im Kampf danach. Die dauerhaften Plätze aus 6.10.4.0 (`ui.windowPos`) werden beim Start einmal gelöscht (`MW.Forget`). `/wcui fenster zurück` gilt für die offenen.
- **Markieren per Mouseover** (`ui/hovermark.lua`, `WeintCodex.UIHoverMark`, Seite „Automark“ im Komfort): **nur Drüberfahren geht nicht** – Markieren ist für Addons geschützt (gemessen 6.9.0.1, `ADDON_ACTION_FORBIDDEN`). Eine Taste (Standard mittlere Maustaste; Maustaste 4/5, Umschalt/Strg/Alt + mittlere) liegt als Vorrang-Belegung (`SetOverrideBindingClick`) auf einem geschützten Knopf mit `/tm [@mouseover,harm,nodead] n` – nur dort, wo markiert wird (Dungeons und Schlachtzüge, nur Dungeons, überall), gesetzt und entfernt außerhalb des Kampfes. `n` wählt `UPDATE_MOUSEOVER_UNIT`: erste freie in Totenkopf, Kreuz, Quadrat, Mond, Dreieck, Diamant, Kreis, Stern (jede abwählbar, unter „Erweitert“), ohne die Automark-Markierungen von Tank und Heiler. Je Gegner (GUID) gemerkt: schon markiert → kein Makro (dieselbe Markierung nähme sie ab). Nur Angreifbare, keine Spieler, keine Toten. **Nie im Kampf:** bei `PLAYER_REGEN_DISABLED` geleert (sonst wanderte die Markierung), ein Druck im Kampf sagt es einmal im Chat. Nach dem Kampf frei, was tot ist oder keine Plakette mehr hat; beim Gebietswechsel alles. Komfort: von Haus aus aus.
- **Ungemessen:** ob `/tm` aus einem Makro auf Forever markiert (wie bei Automark) und ob die Belegung der mittleren Maustaste greift.
- `load_test.lua`: Fenster – unverschobenes beim Schließen nicht angefasst (auch mit bekanntem Platz des Spiels), offen nach dem Ordnen am Platz, zu → Platz des Spiels, wieder offen dort, im Kampf geschlossen → danach, alte Plätze gelöscht, `/wcui fenster zurück`. Markieren – aus von Haus aus, draußen keine Taste, im Dungeon mit Vorrang, Totenkopf/Kreuz/Quadrat der Reihe nach, nicht doppelt, Tank-Markierung frei nur mit Automark, abgewählte ausgelassen, Spieler/Freund/Toter nicht, Kampf geleert und einmaliger Hinweis, nach dem Kampf Toter frei/Lebender gemerkt, Taste wählbar, nur Dungeons, Gebietswechsel im Kampf, aus → Taste frei, drei Einstellungen sichtbar und acht unter „Erweitert“. Gegenproben: 10 (Fenster) und 19 (Markieren), alle gefangen – drei erst nach geschärftem Test.

## [6.10.4.0] – 2026-10-04

**Fenster lassen sich verschieben.** Charakter, Zauberbuch, Bank, Post, Händler, Karte, Berufe und viele mehr: an einer freien Stelle (Titel, Rand) mit der linken Maustaste ziehen. Der Platz bleibt gemerkt und gilt beim nächsten Öffnen wieder. Umschalt + Rechtsklick auf ein Fenster setzt es an seinen alten Platz zurück, /wcui fenster zurück alle.

### Technisch

Beta-Test: „Das Verschieben von Fenstern [wie in MoveAny] finde ich richtig gut und das soll auch in Codex drin sein. Nur Fenster, die man öffnet. Keine Einstellungsoption, von vornherein drin.“

- **Kein Code aus MoveAny.** Seine Lizenz ist „All Rights Reserved“ (Ansehen ja, Weitergeben nein) – dieselbe Lage wie bei EllesmereUI. Übernommen ist nur das Verhalten, der Code ist eigen.
- **`ui/movewindows.lua`** (`WeintCodex.UIMoveWindows`), kein Modul, kein Schalter, unabhängig vom Hauptschalter der Oberfläche; Start bei `PLAYER_LOGIN`, nachgeladene Fenster (`Blizzard_*`) bei `ADDON_LOADED`. Liste `MW.WINDOWS` (53 Namen; was der Client nicht kennt, fällt heraus). Nur oberste Fenster (Eltern = `UIParent`) – ein Reiter wie `SpellBookFrame` löst sich nicht von seinem Fenster.
- **Ziehen:** `SetMovable`, `RegisterForDrag("LeftButton")`, am Bildschirm gehalten; Fenster ohne Maus bekommen sie. Nach dem Loslassen `SetUserPlaced(false)` (sonst speicherte der Client den Platz im eigenen Layout und nähme das Fenster aus seiner Anordnung) und ein fester Anker `TOPLEFT` an `UIParent BOTTOMLEFT`.
- **Merken:** obere linke Ecke je Fenster, kontoweit in `WeintCodex_SavedData.ui.windowPos`. Gesetzt bei `OnShow` **und** nach `UpdateUIPanelPositions` (`hooksecurefunc`) – das Spiel ordnet seine Fenster beim Zeigen neu an. Nicht während des Ziehens, nicht bei vergrößerter Karte.
- **Kampf:** geschützte Fenster werden im Kampf weder gezogen, gesetzt noch eingerichtet; nachgeholt bei `PLAYER_REGEN_ENABLED`.
- **Zurück:** Umschalt + Rechtsklick (`MW.Reset`: der erste Anker, den das Spiel gesetzt hatte – gemerkt, solange er nicht unserer ist); `/wcui fenster zurück` (`MW.ResetAll`). Hinweis (keine Einstellung) auf der Seite „Tooltip & Fenster“; `/wcui fenster` nennt den Stand.
- **MoveAny oder BlizzMove geladen:** WeintCodex tritt zurück (zwei Addons, die dasselbe Fenster setzen, kämpfen bei jedem Öffnen).
- `load_test.lua`: Vorrang für MoveAny, oberstes Fenster ja/Teilfenster nein, Maus, Ziehen und Merken (gerundet, verankert, nicht im Layout des Spiels), nach dem Ordnen des Spiels wieder hin, Platz des Spiels gemerkt und beim erneuten Öffnen nicht überschrieben, nicht beim Ziehen versetzt, Kampf (setzen und einrichten nachgeholt), vergrößerte Karte, Umschalt+Rechtsklick, `/wcui fenster zurück`. Gegenproben: 17, alle gefangen – drei erst nach geschärftem Test.
- **Ungemessen:** ob Forever beim Verschieben aus Addon-Code Fehler („blockiert“) meldet, vor allem an Zauberbuch und Talenten im Kampf. Gebaut ist es so, dass geschützte Fenster im Kampf nicht angefasst werden.

## [6.10.3.4] – 2026-10-04

**Die Bedrohungsleiste lässt sich einstellen.** Unter Namensplaketten → Bedrohung & Farben hat die Leiste jetzt einen eigenen Abschnitt: ab wie viel Prozent sie warnt, ob sie auch allein erscheint, ob sie dir als Tank den Nächsten oder deine eigene Bedrohung zeigt – und alle Farben, auch das Grau für „weit weg“. Die Vorschau oben zeigt sofort, was sich ändert.

### Technisch

Beta-Test: „ich würde die Bedrohungsleiste auch einstellen wollen in den Einstellungen bzgl. Farbe, Prozent etc.“ Fest war bis hier: die Schwelle (80 %), das Grau der Leiste (`GameColors.threatLow`), „allein keine Leiste“, „Tank sieht den Nächsten“. Die vier Farben gab es, aber unter „Erweitert“ zwischen den Gegnerfarben.

- Neue Einstellungen (`ui/nameplates.lua`, `defaults`): `threatWarn` (50–100 %, Schritt 5, Standard 80; `NP.Warn()`, `NP.WARN` nur noch Rückfall), `threatSolo` (Standard aus; `NP.Contested` gibt dann immer wahr), `tankLead` (Standard an; aus: eigene Bedrohung), `threatLow` (Farbe „weit weg“, Standard aus `GameColors.threatLow`).
- Seite „Bedrohung & Farben“ neu geordnet, alles **sichtbar** (13 Einstellungen, Grenze 15): Bedrohung (Farben am Leben, Prozentzahl, wer die Aggro hat) – Bedrohungsleiste (an/aus, Höhe, Warnen ab, auch allein, Tank: den Nächsten) – Farben der Bedrohung (fünf, „Tank: verliert sie“ heißt jetzt „Tank: der Nächste ist nah“). Unter „Erweitert“ bleiben nur Gegner, Ziel und Fokus.
- Vorschau: das Beispiel (84 %, `NP.PREVIEW_THREAT`) wird über `NP.ThreatTint` gefärbt – „Warnen ab“ und die Farben sind sofort zu sehen.
- `load_test.lua`: auch allein, Warnen ab 90 (85 % ungefärbt, 95 % orange), eigene Farbe „weit weg“, Tank mit Nächstem unter der Schwelle grün, Tank ohne „den Nächsten zeigen“, Vorschau folgt der Schwelle, alle neun sichtbar (nicht unter „Erweitert“). Gegenproben: 9, alle gefangen.

## [6.10.3.3] – 2026-10-04

**Aggro auf einen Blick an der Farbe.** Die Namensplaketten färben sich jetzt ab Werk nach der Bedrohung: rot, wenn du die Aggro hast, orange, wenn du kurz davor bist – als Tank grün, solange du sicher hältst, und orange, wenn der Nächste nah dran ist. Leiste, Prozentzahl und Lebensbalken zeigen dieselbe Farbe. Allein ohne Begleiter bleibt alles in seiner gewohnten Farbe. Abschaltbar unter Namensplaketten → Bedrohung & Farben.

### Technisch

Beta-Test nach 6.10.3.2: „ich sehe den Balken mit der Aggro, aber schön wäre es, wenn es auch farblich erkannt werden kann“. Zwei Gründe, warum man es nicht sah:

- **Lebensbalken:** `threatColors` war ab Werk **aus** (Vorlage `tankHasAggroEnabled = false`). Jetzt an. Wer es nie umgestellt hat, bekommt es; gespeichert war nur, was vom Standard abwich.
- **Leiste:** ein DD wurde nur bei Status 1 orange – den gibt es in Classic nur im schmalen Fenster über dem Tank, also grau, grau, rot. Jetzt orange ab `NP.WARN` (80 %) auch bei Status 0.
- **Eine Farbe** (`NP.ThreatTint(status, scaled, tank, lead)`), berechnet in `UpdateThreatText` und gemerkt (`p._threatTint`): Leiste, Prozentzahl und Lebensbalken (`BarColor`, statt eigener Abfrage von `UnitThreatSituation`). Tank: grün, orange bei Status 2 oder Nächstem ab 80 %, rot ohne Aggro. DD: rot ab Status 2, orange bei Status 1 oder ab 80 %, sonst keine. Nur wenn jemand die Aggro abnehmen kann (`NP.Contested`) – allein ohne Begleiter färbt nichts, auch die Prozentzahl nicht mehr rot.
- Reihenfolge: bei `UNIT_THREAT_*` und beim Erscheinen einer Plakette erst die Lage, dann die Farbe – sonst trüge das Leben die Lage vom letzten Ereignis.
- `NP.LEAD_WARN` heißt jetzt `NP.WARN` (eine Schwelle für Tank und DD).
- `load_test.lua`: ab Werk an; DD mit Aggro rot (Leiste und Leben), bei 85 % orange, bei 50 % ungefärbt und Leiste grau; Tank ohne Aggro rot; abgeschaltet färbt das Leben nicht, die Leiste schon; beide Ereignisse und eine neue Plakette folgen der Lage sofort; allein ohne Begleiter ungefärbt. Gegenproben: 12, alle gefangen – drei (Reihenfolge bei beiden Ereignissen und beim Erscheinen) erst nach geschärftem Test.

## [6.10.3.2] – 2026-10-04

**Die Bedrohungsleiste unter den Namensplaketten sagt jetzt etwas.** Als Tank zeigt sie, wie nah der Nächste an der Aggro ist – grün mit Abstand, orange, wenn es eng wird – statt immer voll grün. Allein ohne Begleiter fällt sie weg: dann hast du die Aggro ohnehin immer, und jeder Gegner trug eine volle rote Leiste. Dazu ein feiner Rand wie am Leben darüber.

### Technisch

Beta-Test: „die Leiste unter der Namensplakette ist noch nicht richtig gut wegen der Aggro“. Die Leiste (6.9.0.8) zeigte immer die **eigene** `scaledPercentage` – in zwei häufigen Lagen ohne Aussage:

- **Allein ohne Begleiter** immer 100 %, also an jedem Gegner voll rot. Jetzt nur, wenn jemand die Aggro abnehmen kann (`NP.Contested`: Gruppe oder `UnitExists("pet")`). Die Prozentzahl (`threatText`) bleibt eine eigene Wahl und unverändert.
- **Als Tank** (Rolle `TANK` und du hältst ihn) immer voll grün. Jetzt der Nächste (`NP.RunnerUp`): die höchste `scaledPercentage` eines anderen auf diesem Gegner – Gruppe: `pet`, `party1..4`, `partypet1..4`; Schlachtzug: `pet`, `raid1..40` ohne dich selbst. Grün, ab `NP.LEAD_WARN` (80) oder bei Status 2 orange. Niemand sonst auf der Liste ist 0 (gemessen, nicht unbekannt); ist ein Wert geheim, bleibt die eigene Bedrohung. Die Bedrohung der Mitspieler kommt offen (gemessen 04.10.2026, Build 70205). Feste Listen der Einheiten, nichts wird je Aufruf angelegt.
- Ohne Tankrolle (auch ohne zugewiesene Rollen) bleibt es bei der eigenen Bedrohung – wer als DD die Aggro hält, soll Rot sehen.
- **Rand:** 1 px Schwarz um die Leiste (`threatBar.edge`), oben auf derselben Linie wie der Rand des Lebens.
- `load_test.lua`: Tank sieht den Nächsten (der Höchste nicht zuletzt in der Liste), grün/orange, niemand sonst = 0, geheim = eigene, Schlachtzug ohne sich selbst, DD mit Aggro = eigene, allein ohne Begleiter keine Leiste, mit Begleiter ja, Rand. Gegenproben: 10, alle gefangen – zwei (Maximum, sich selbst im Schlachtzug) erst nach geschärftem Test.

## [6.10.3.1] – 2026-10-04

**Würfeln um Beute im neuen Stil.** Das kleine Fenster für Bedarf, Gier und Passen steht jetzt auf einer ruhigen Fläche statt auf dem dunklen Toast: das Symbol mit einem feinen Rand in der Farbe seiner Qualität, die verbleibende Zeit als schlichter Balken in Gold. Die Knöpfe bleiben, wie sie sind.

### Technisch

- **`ui/lootroll.lua`** (`WeintCodex.UILootRoll`), aus `W.Apply` (nur mit „Fenster im Stil“): `GroupLootFrame1..4` in Gold (`S.CALM`). `.Background` und `.Border` (beide `Interface\LootFrame\LootToast`) weg, Kachel, Licht und Kante in Gold wie die Dialoge. Symbol beschnitten, `IconFrame.Border` (Atlas `loottoast-itemborder-*`) weg, 1 px in der Qualität ab „Selten“ (`GetLootRollItemInfo`, `C_Item.GetItemQualityColor`), sonst schwarz. Name in der Schrift der Oberfläche, 134 statt 125 px breit. Zeit flach in Gold auf dunkler Rinne mit Rand – und **über** die Kachel gehoben: das Spiel legt sie bei jedem Zeigen eine Ebene unter das Fenster (der Toast hatte dort ein Loch), deshalb ein angehängtes `OnShow`. Bedarf, Gier, Passen, Transmog, Würfel-Animation, Positionen: unverändert.
- **Nicht gemessen.** `/wcui fenster` im Beta-Test meldete nur `BottomManagedFrameContainer` ohne Bild – der Wurf war schon vorbei. Gebaut nach dem Quelltext des Spiels (`Blizzard_UIPanels_Game/Mainline/GroupLootFrame.xml`) und dem Bildschirmfoto. `/wcui fenster` über einem laufenden Wurf nennt jetzt zusätzlich, was die Gestaltung getan hat.
- Doku: Messprotokoll zum ersten Lauf von `/wc abgleich` in `docs/systems/dungeons.md` (Gruppensuche = alte Classic-Liste mit Platzhalterkämpfen, Kompendium leer, kein Forever-Dungeon im Client; nichts übernommen).
- `load_test.lua`: Toast und Rand weg, Kachel eigen, Gold, Symbol beschnitten, Zeit flach/Gold/dunkel/über der Kachel (auch beim nächsten Zeigen), Rand in der Qualität und schwarz darunter und ohne Wurf, Name breiter, keine doppelte Gestaltung, `W.Apply` nimmt die Würfe mit, `/wcui fenster` über dem Wurf. Gegenproben: 17, alle gefangen.

## [6.10.3.0] – 2026-10-04

**Dungeons mit dem Spiel abgleichen.** /wc abgleich liest, was das Spiel selbst über Dungeons und Schlachtzüge weiß – Namen, Stufen, Bosse und ihre Reihenfolge – und stellt es neben das, was der Codex sagt. Ergebnis zum Kopieren; am Codex ändert der Befehl nichts.

### Technisch

- **`/wc abgleich`** (`modules/clientcheck.lua`, `WeintCodex.ClientCheck`): liest die Gruppensuche (`GetLFGDungeonInfo` für die Kennungen 1–3000, `GetLFGDungeonNumEncounters`/`GetLFGDungeonEncounterInfo`) und, falls vorhanden, das Dungeonkompendium (`EJ_GetNumTiers`, `EJ_GetInstanceByIndex`, `EJ_GetEncounterInfoByIndex`; die gewählte Erweiterung wird zurückgesetzt). Zuordnung zu Forever-, Classic-Dungeons und Schlachtzügen des Codex: über den Namen (ohne Groß/klein, Satzzeichen, „The“) mit Vergleich Boss für Boss und Reihenfolge, wo der Codex eine behauptet; sonst über den Stufenbereich als **vermutlich**, ohne Bossvergleich (ein deutscher Client nennt andere Namen); sonst „kein Gegenstück“. Am Ende der ganze Bestand des Clients, Unzugeordnetes markiert. Geheime Namen werden nicht gelesen. **Schreibt nichts** – was übernommen wird, trägt ein Mensch mit einer Quelle `beta` (Build, Datum) ein.
- Selbstprüfung: das Melden in den Chat ist gemessen (Gruppe, Client 1.60.1, Build 70205) und steht nicht mehr bei jedem Lauf als offen da.
- `load_test.lua`: Kopf (Einträge, fehlendes Kompendium, deutscher Client), Name mit Boss für Boss (gleich, nur Codex, nur Client, Reihenfolge), „The“, nur Stufen (vermutlich), kein Gegenstück, Bestand mit Unzugeordnetem, geheimer Name (als Zeichenkette, wie im Client), Kompendium mit Schlachtzug und zurückgesetzter Erweiterung, fehlende Gruppensuche, Codex unverändert, `/wc abgleich`. Gegenproben: 11, gefangen – zwei („The“, geheimer Name) erst nach geschärftem Test.

## [6.10.2.1] – 2026-10-04

**Genauere Selbstprüfung.** /wcui prüfen meldet Fenster, die das Spiel erst beim ersten Öffnen lädt, nicht mehr als fehlend, und in einer Gruppe prüft sie auch die Bedrohung eines Mitspielers – einmal im Kampf in einer Gruppe ausführen hilft.

### Technisch

Nach dem ersten Lauf von `/wcui prüfen` im Beta-Client (Client 1.60.1, Build 70205):

- **Fenster** (`ui/selfcheck.lua`): 14 von 29 als „nicht im Client“ war fast nur Lärm. Neu: Gruppen von Alternativen (`SC.ALTERNATIVES`, eine genügt) und Pakete des Spiels (`SC.ADDON_OF`, `SC.AddonState` über `C_AddOns.GetAddOnInfo`/`IsAddOnLoaded`): „lädt beim ersten Öffnen“ ist kein Befund; Paket geladen, Fenster fehlt ist ein `[!]`; nur weder da noch Paket bekannt bleibt `[?]`.
- **Bedrohung** (`SC.ThreatOf`, `SC.GroupMate`): in einer Gruppe zusätzlich ein Mitspieler am selben Ziel; allein ein `[?]` mit Hinweis.
- **Messergebnisse dokumentiert** (`docs/systems/ui.md`, Messprotokoll): eigene Bedrohung im Kampf offen (alle fünf Werte), alle elf Messarten vorhanden, Chat für Addons nicht gesperrt, Mikromenü nicht geschützt, Speichern funktioniert. Ungemessen: Bedrohung anderer Spieler, ob eine Meldung ankommt.
- `load_test.lua`: allein, Mitspieler geheim bei eigener offener Bedrohung, du selbst nicht als Mitspieler, Alternative da, Paket lädt beim Öffnen (einzeln und als Gruppe), Paket geladen ohne Fenster (einzeln und als Gruppe), unbekannt, kaputte Abfrage. Gegenproben: 8, gefangen – eine (Gruppe mit geladenem Paket) erst nach einem zusätzlichen Testfall.

## [6.10.2.0] – 2026-10-04

**Selbstprüfung.** /wcui prüfen (oder der Knopf unter Einstellungen → Tooltip & Fenster) fragt das Spiel, was nur es beantworten kann – etwa ob die Bedrohung lesbar ist und welche Messarten es gibt – und zeigt das Ergebnis zum Kopieren. Geändert wird nichts.

**Berichte zum Kopieren.** /wcui fenster schreibt nicht mehr in den Chat, sondern in ein Fenster: alles markiert, Strg+C, fertig – ohne Bildschirmfoto und ohne abgeschnittene Zeilen. Jedes Bild steht dort mit allen Stellen, an denen es vorkommt.

### Technisch

Antwort auf die zweite Einschätzung: „im Spiel abgesichert“ war mit 4 von 10 der schwächste Bereich, und jede Messung kam als Bildschirmfoto vom Chat.

- **Bericht zum Kopieren** (`ui/report.lua`, `K.ShowReport`, `K.PlainText`): eigenes Fenster an `UIParent` (der Export-Dialog in `core/ui.lua` hängt am Hauptfenster des Codex), Textfeld ohne Grenze, nur lesen, Farbcodes und Symbole entfernt, Esc schließt (`UISpecialFrames`).
- **`/wcui fenster`** (`K.InspectWindow`): je Bild jeder Fundort mit Anzahl, als Name des Bildes selbst (`.BG`, `.NormalTexture`, `.selectedTex`); Adressen namenloser Rahmen werden `*` (`K.PatternName`), die Zeilen einer Liste also eine Zeile; keine Grenze bei 24 Bildern; unsichtbare (Deckkraft 0) gezählt; die Art, unter der die Bausteine des Fensters ein noch sichtbares Bild kennen („Baustein: slot – Symbol oder Fehler?“). Anlass: Beim Lehrer klang „404984 · 10× · in ClassTrainerFrame“ nach zehn Bildern am Fenster – es waren Pergament, Zeilengrund und Markierung, verteilt.
- **`/wcui prüfen`** (`ui/selfcheck.lua`, `SC.Run`, auch `/wcui check` und ein Knopf in den Einstellungen): Speichern, Fehler seit dem Laden (`K.errors`, gefüllt von `K.Report`), geheime Werte, Bedrohung am Ziel (jedes der fünf Felder offen/geheim/leer), Messarten (fehlende **und** neue im Client), Chat (Senden vorhanden, Sperre für Addons), Mikromenü (geschützt?), Fenster in Gold (gestaltet / vorhanden / nicht im Client), Speicherbedarf. Stand je Zeile `[ok]`/`[!]`/`[?]`, Summe am Ende. Jede Prüfung für sich (`pcall`). Schickt nichts in den Chat und ändert nichts.
- `load_test.lua`: Farbcodes weg, Namen zusammengefasst, Bericht nur lesen und Esc, Fenster je Fundort (Zeilen zusammengefasst, Art, Unsichtbare, 32 Bilder ohne Grenze), Selbstprüfung (ohne Ziel, offen, geheim, fehlende und neue Messarten, geschütztes Mikromenü, Fehler eines Teils, scheiternde Prüfung nimmt den Rest nicht mit, Summe stimmt), `/wcui prüfen` und `/wcui check`. Gegenproben: 17, gefangen – eine (`K.Report` füllt `K.errors`) erst, nachdem der Test den echten Weg statt eines direkten Eintrags nahm.

## [6.10.1.0] – 2026-10-04

**Lehrer im neuen Aussehen.** Das Fenster beim Lehrer ohne Pergament und rotbraune Zeilen – die gewählte Zeile bleibt in Gold markiert, dein Gold steht wie gewohnt unten links.

**Kontakte im neuen Aussehen.** Freundesliste, BattleTag und Status in Gold wie Post und Bank – ohne Metallrahmen und rote Knöpfe. Wer online ist und wer nicht, siehst du weiter an der Farbe der Zeile.

**Aufgeräumte Einstellungen in allen großen Bereichen.** Auch Gruppenrahmen, Aktionsleisten, Questpfeil, Minikarte, Chat und die Seiten der einzelnen Einheitenrahmen zeigen zuerst das Wichtige; Randfarben, Schriftgrößen und Kleinigkeiten liegen unter „Erweitert“. Die Suche findet alles weiter.

**Deine Plaketten-Bewegung bleibt.** Wer sich vorher einzelne Bewegungen ab- und andere angeschaltet hatte, behält genau diese Wahl – sie steht jetzt unter „Bewegung: Eigene“.

### Technisch

Zweite Selbsteinschätzung (7 von 10), die offenen Punkte:

- **Kontakte** (`ui/friends.lua`): das erste Fenster, das von Anfang an aus Bausteinen besteht (`CP.New`) – 526421 (Symbol oben links) `decor`, 632259 (BattleTag) `field`, `common-dropdown-textholder` (Status) `field`, Reiter unten `FriendsFrameTab1–4`. Metall, Porträtring, Streifen, rote Knöpfe und die Reiter oben nimmt der allgemeine Durchlauf (`W.WINDOWS`), Licht und Kante `ui/calm.lua`. Der Schein der Zeile (136809) bleibt. Gemessen nur der Reiter „Freunde“; „Kürzliche Verbündete“, „Schlachtzug“ und die Ignorierliste haben Hülle und Gold, ungemessen.
- **Lehrer** (`ui/classtrainer.lua`): Pergament, Grund jeder Zeile, Schein unter der Maus und Markierung der gewählten Zeile sind **ein** Bild (404984, `trainertextures`, nur andere Ausschnitte – Quelltext `Blizzard_TrainerUI.xml`). Nach Bild sortiert verschwände die Markierung mit; deshalb nach Rolle im `after`: `BG` weg, `NormalTexture` jeder Zeile weg und Zeile flach (ScrollBox und `skillStepButton`), Markierung, Schein, Grau und Symbol bleiben. Geldrahmen (237619) weg, eine Leiste auf Ebene -6 – eine Leiste der Bausteine (-8) läge unter der Kachel (-7). Dateinummern mit `wowdev/wow-listfile` aufgelöst. Ungemessen: Berufslehrer (Leiste der Fertigkeit).
- **„Erweitert“ in allen Modulen mit Feineinstellungen:** Gruppenrahmen, Aktionsleisten, Questpfeil, Minikarte, Chat und die Einheitenseiten (Spieler, Ziel, …) neu sortiert. Ohne: Erinnerungen, Komfort, Taschen, Questliste – dort ist jede Einstellung ein eigener Schalter für eine Funktion. Zugeklappt zeigt keine Seite mehr als 15 Einstellungen (vorher bis 19, Zielrahmen); `load_test.lua` hält die Grenze. Korrektur der Einschätzung: Der Knopf „Erweitert“ stand schon in 6.10.0.0 nur auf Seiten mit Feineinstellungen, ins Leere griff er nirgends.
- **Plaketten** `NP.MigrateMotion` (einmal je Konto, `ui.migrated.npMotion`): eine gespeicherte Mischung der vier Bewegungen ohne gespeicherte Stufe wird `custom`. Alles aus bleibt `calm`, nichts gespeichert folgt dem neuen Standard.
- Komfort: Hinweis „mit ‚Rahmen entsperren‘ verschieben“ (seit 6.3 Gestaltungsmodus) berichtigt.
- `load_test.lua`: Übernahme (Mischung, einmal, alles aus, nichts, gespeicherte Stufe, läuft beim Einschalten), höchstens 15 sichtbare Einstellungen je Seite und „Erweitert“ in acht Modulen, Kontakte (Gold, Metall gemessen weg, Symbol, BattleTag, Status, Innenfläche, Schein der Zeile bleibt, Reiter, Bericht, kein Müll im Takt). Lehrer (Gold, Pergament, alle Zeilen flach, Markierung/Schein/Symbol bleiben, fremdes Bild wieder sichtbar, Geldleiste, Innenfläche, kein Müll). Gegenproben: Übernahme 5, Einstellungen 2, Kontakte 6, Lehrer 8 – gefangen bis auf eine gleichwertige (eigene Liste für die Zeilen: heute nicht nötig, steht so im Code).

## [6.10.0.0] – 2026-10-04

**Einstellungen suchen.** Oben rechts im Einstellungsfenster: ein Wort tippen, auf den Treffer klicken – die richtige Seite öffnet sich.

**Weniger Schalter auf einen Blick.** Feineinstellungen wie einzelne Farben, Schriftgrößen und Textplätze liegen unter „Erweitert“ und sind zugeklappt. Ein Klick blendet sie auf allen Seiten ein; was du dort eingestellt hast, gilt weiter.

**Ruhigere Namensplaketten.** Neue Wahl „Bewegung“: Ruhig (Standard), Lebendig oder Eigene. Ruhig: Das Ziel leuchtet, aber nichts atmet, glänzt oder blitzt mehr. Wer es lebendig mag, stellt es um.

**Schadensanzeige ohne Überlappen.** Titel, Zeitraum und Knöpfe teilen sich die Kopfzeile, Name und Zahl die Zeile – nichts liegt mehr übereinander. Das Fenster ist dafür mindestens 220 Punkte breit.

### Technisch

Antwort auf die eigene Einschätzung der Oberfläche (6,5 von 10), alle fünf Punkte:

- **Bausteine für Fenster in Gold** (`ui/calmparts.lua`, `CP.New`): Handel, Bank und Post beschreiben nur noch ihre gemessenen Bilder (Art `slot`/`field`/`strip`/`bg`/`decor`), der Ablauf steht an einer Stelle. Unterm Strich rund 120 Zeilen weniger. Verhalten unverändert; die Tests der drei Fenster laufen unverändert. Dabei gefunden: `spec.money or {}` legte im Takt eine Tabelle je Aufruf an. Auktionshaus, Händler, Beute, Makros und Gespräche sind noch nicht umgestellt.
- **Einstellungen zweistufig** (`Builder:Advanced`/`EndAdvanced`/`FinishAdvanced`, `general.showAdvanced`, `O.SetAdvanced`) und **Suche** (`O.SearchIndex` mit Mitschreiber, `O.Search`, `O.ShowSearch`, Feld im Kopf). Dabei gefunden: Der Mitschreiber gab für jedes unbekannte Feld eine Funktion zurück, auch für „Abschnitt“ und „Erweitert“ – alles stand als „Erweitert“ im Index.
- **Prüfliste im Spiel** vor jedem Release: `docs/development/release-checklist.md`, verlinkt in `releases.md`.
- **Plaketten**: `motion` (`calm` Standard, `lively`, `custom`) schaltet Atmen, Glanz, Trefferblitz und bewegte Marken beim Einlesen, ohne die eigenen Schalter zu überschreiben. Seite „Farben“ heißt „Bedrohung & Farben“, die Bedrohung steht oben.
- **Schadensanzeige**: `DM.HeaderWidths` (Kopfzeile), `DM.MIN_WIDTH = 220` (darunter geht die Rechnung mit fünf Knöpfen nicht auf, ältere Werte werden gehoben), `Win:FitName` (Name nach gemessener Zahl, bei geheimer Breite 55 %).
- `load_test.lua`: Bausteine (Anmeldung, unbekannte Arten), „Erweitert“ (zu mit Zahl, kein Hinweis gebaut, auf mit mehr Elementen und allen Listen, wieder zu), Suche (Index, Umlaute, „%“, Klick klappt auf, Seite links ersetzt Treffer), Bewegung (Ruhig still, Lebendig, Eigene), Kopfzeile bei jeder Breite und Knopfzahl, Name gegen Zahl. Gegenproben: Bausteine 16, Einstellungen/Suche/Bewegung 17, Breiten 6 – alle gefangen, fünf erst nach geschärften Tests.

## [6.9.1.3] – 2026-10-04

**Ruhe im Chat.** Die Zeilen „WeintCompanion: … aktualisiert“ und „… zur Warteschlange hinzugefügt“ erscheinen nicht mehr – sie kamen bei jeder Fertigkeitsstufe und jedem Ausrüstungswechsel. Was für die Companion bereitliegt, steht weiter auf der Companion-Seite.

### Technisch

- `modules/companion.lua`, `Companion.Send`: beide `print` entfernt (Beta-Test: `character_sheet` wird bei jeder Änderung des Ausrüstungsstands neu eingereiht, auch bei Fertigkeitsstufen). Die Warteschlange selbst ist unverändert; die Zahl wartender Nachrichten zeigen Companion-Seite und Einstellungen, die Materialien bestätigen ihr Senden mit eigenem Dialog, eine verweigerte Freigabe meldet der Aufrufer weiter selbst.
- `load_test.lua`: neue und ersetzte Nachricht landen in der Warteschlange, nichts im Chat; der Test schlägt mit dem alten Code an.

## [6.9.1.2] – 2026-10-03

**Die Post im neuen Stil.** Posteingang und Post versenden ohne Metallrahmen, Pergament und Stein: ruhige Flächen, flache Plätze und Eingabefelder, Gold als Akzent wie bei Bank und Auktionshaus. Der Brief, den du schreibst, steht in heller Schrift.

### Technisch

- Neu `ui/mail.lua` (Gast an `MailFrame`, `S.CALM`), nach der Messung aus dem Beta-Test (`/wcui fenster`, beide Reiter): Pergament (530419, 136859, 136860) → Innenflächen, Zeilenrahmen (136383) weg und `MailItem1..7Button` flach, Anhänge (130862, 130718) flach, Eingabefelder (130975) als flache Leisten, Trennleisten (130968) und Briefkasten (136382) weg, `SendMailMoneyBg` und `MailFrameInset` als Innenflächen, Reiter `MailFrameTab1/2` über `W.SkinTab`. `SendMailBodyEditBox` hell – nur wenn das Pergament weg ist. Symbole und Qualität bleiben; eine Region, die später ein anderes Bild zeigt, wird wieder sichtbar.
- `OpenMailFrame` in `W.WINDOWS` und `ui/calm.lua`: Hülle und Gold; das Pergament des geöffneten Briefs ist ungemessen.
- `load_test.lua`: Post in Gold, Pergament weg und Schrift hell, Zeilen/Anhänge flach, Symbole bleiben (auch mit demselben Bild), Felder, Geld, Innenfläche, Reiter, Rückkehr eines Bilds, kein Neusetzen im Takt, kein Müll. 18 Gegenproben, alle gefangen.

## [6.9.1.1] – 2026-10-03

**Die Bank im neuen Stil.** Kein Metallrahmen, kein Stein und kein Leder mehr: flache Plätze mit feinem Rand auf ruhiger Fläche, Gold als Akzent wie beim Händler und im Auktionshaus. Symbole, Qualitätsfarben und die Schlösser ungekaufter Taschenplätze bleiben.

**Gildenbank in Gold.** Rahmen und Akzent wie die Bank. Die Plätze darin folgen, sobald sie vermessen sind.

### Technisch

- Neu `ui/bank.lua` (Gast an `BankFrame`, `S.CALM`), nach der Messung aus dem Beta-Test (`/wcui fenster`): „bank-frame-background“ → Innenfläche (`W.Insets`), „bank-divider“ und Randschatten weg, Plätze („bags-item-bankslot64“, „bank-frame-item-slotframe“, Bild 130718) und Taschenplätze („bank-frame-bag-*“) flach mit 1 px Rand, `BankPanel.MoneyFrame.Border` als Innenfläche. Symbol, `IconBorder`, `IconOverlay` und „bankslot-icon-lock“ bleiben; eine Region, die später ein anderes Bild zeigt, wird wieder sichtbar. Hülle, Seitenreiter und Knöpfe über den allgemeinen Durchlauf (`W.WINDOWS`), Licht und Kante über `ui/calm.lua`.
- `GuildBankFrame` in `W.WINDOWS` und `ui/calm.lua`: Hülle und Gold; Plätze und Reiter ungemessen.
- `load_test.lua`: Bank in Gold, Plätze/Taschenplätze flach, Symbol/Qualität/Überlagerung/Schloss bleiben (auch wenn sie dasselbe Bild tragen), Grund und Geld auf Fläche, Schmuck weg, Rückkehr eines Bilds, kein Neusetzen im Takt, kein Müll. 16 Gegenproben, alle gefangen (zwei erst nach geschärftem Test).

## [6.9.1.0] – 2026-10-02

**Mikromenü und Taschenleiste frei verschiebbar.** Beide stehen jetzt im Gestaltungsmodus: ziehen, und sie bleiben dort – auch wenn das Spiel seine Leisten neu anordnet. Rechtsklick setzt sie zurück. Bisher sprangen sie immer wieder nach unten links bzw. rechts.

### Technisch

- Fehler seit 6.0.0.5 (Beta-Test: „das Mikromenü lässt sich nicht frei verschieben“): `AB.Place` setzte Mikromenü und Taschenleiste fest auf unten links/rechts (4/4) – nach jedem `ApplySystemAnchor` und `ExitEditMode`. Im Bearbeitungsmodus verschoben, sprangen sie zurück; im Gestaltungsmodus gab es sie nicht. Jetzt Rahmen des Gestaltungsmodus `hud_micro`/`hud_bags` (als geschützt behandelt: nicht im Kampf ziehen, setzen erst danach), Standardplatz in `K.LAYOUT` (bisher Zahlen im Code), auch für das Layout im Bearbeitungsmodus (`K.GAME_LAYOUT` mit `from`). Doppelklick öffnet die Aktionsleisten (`hud_` in `MODULE_OF`). Mit „Wie im Spiel“ fasst WeintCodex beide nicht an. `SetUserPlaced(false)` nach dem Setzen: den Platz merkt sich WeintCodex, nicht die Layout-Datei des Spiels.
- `UIKit.RegisterMover`: Ziehen und Fläche folgen dem zuletzt angemeldeten Rahmen (`m.frame`) statt dem vom ersten Anmelden.
- `load_test.lua`: Standardplatz, Ziehen, Platz bleibt nach dem Anordnen des Spiels, Kampf (weder versetzt noch skaliert), Rechtsklick, „Wie im Spiel“, Fläche auf dem neuen Rahmen. Neun Gegenproben, alle gefangen (zwei erst nach geschärftem Test).

## [6.9.0.9] – 2026-10-02

**Aufschlüsselung mit Platz für alles.** Das Fenster, das sich mit einem Klick auf einen Namen in der Schadensanzeige öffnet, wird so breit, wie die Reiter der Messarten es brauchen – keiner läuft mehr rechts hinaus.

### Technisch

- Fehler aus 6.9.0.8 (Beta-Test, Bildschirmfoto): mit Absorption, vermeidbarem Schaden und Gegnern passten die Reiter nicht mehr in die feste Breite von 360 px, „Bannungen“ stand außerhalb. `BuildTabs` misst jetzt die Reiterzeile und setzt die Breite (`ApplyWidth`: Rahmen, Kennzahlen, Hinweis; mindestens 360 px, mit wenigen Reitern wieder schmal). Zauber, Verlauf und Auren rechneten schon beim Zeichnen mit der Breite. `load_test.lua` prüft alle elf Messarten und zwei; fünf Gegenproben.

## [6.9.0.8] – 2026-10-02

**Bedrohung in der Schadensanzeige.** Neue Messart „Bedrohung“: alle aus deiner Gruppe auf der Bedrohungsliste deines Ziels, Tank zuerst. Ein voller Balken heißt: diese Person zieht die Aggro – die 110 % im Nahkampf und 130 % auf Distanz rechnet das Spiel schon ein.

**Bedrohung an den Namensplaketten.** Unter dem Leben läuft eine dünne Leiste, die sich bis zur Aggro füllt – grau weit weg, orange kurz davor, rot mit Aggro, als Tank grün, solange du sie hältst. Liegt die Aggro nicht beim Tank, steht darunter, wer sie hat („Aggro: Tamsin“, auch „Aggro: Du“).

**Mehr Messarten.** Schaden und Heilung pro Sekunde als eigene Ranglisten, Absorption, vermeidbarer Schaden und Schaden an Gegnern – sofern das Spiel sie misst.

**In den Chat melden.** Die Sprechblase in der Kopfzeile schreibt die ersten Plätze in Gruppe, Schlachtzug, Instanz, Gilde, Sagen oder als Flüstern an dein Ziel – nach dem Kampf, wenn die Zahlen offen sind.

### Technisch

- `ui/damagemeter.lua`: Messarten mit `perSecond` (Balken und erste Zahl nach `amountPerSecond`, `base` für Aufschlüsselung und Tooltip-Zauber) und `threat`. Neue Arten nur, wenn `Enum.DamageMeterType` sie nennt; ohne Enum bleiben die sechs Grundarten. Bedrohung aus `UnitDetailedThreatSituation(einheit, ziel)` für Spieler, Gruppe/Schlachtzug und Begleiter; ist das Ziel freundlich, dessen Ziel. Sortiert (Tank zuerst, dann Bedrohung, dann roher Anteil) nur, wenn alle Werte offen sind – sonst Reihenfolge der Gruppe ohne Platznummern. Einheitenlisten und Einträge einmal angelegt, keine Tabelle je Takt. Eigene Ereignisse (`UNIT_THREAT_*`, Zielwechsel, Gruppe) zeichnen nur, wenn ein Fenster Bedrohung zeigt.
- Melden (`DM.ReportLines`/`DM.Report`/`DM.ReportChannels`): nur mit offenen Zahlen, nicht im Kampf (`InCombatLockdown`), nie aus dem Testmodus; sonst ein Hinweis im eigenen Chatfenster. Neues Symbol `media/ui/icon_report.tga` aus `.github/scripts/make_ui_media.py`.
- `ui/nameplates.lua`: `p.threatBar` unter dem Leben (Zauberbalken rückt um ihre Höhe nach unten), `p.aggro` rechts darunter bzw. unter dem Zauberbalken. Halter: du selbst, wenn du tankst, sonst das Ziel des Gegners – nur freundlich und unter Spielerkontrolle (`NP.AggroHolder`). Einstellungen `threatBar`, `threatBarHeight`, `aggroName` (`problem`/`always`/`none`). Farben `threatLow`, `threatBarBg` in `core/ui.lua`.
- `load_test.lua`: Messarten nach Enum, pro Sekunde, Melden (offen, Kampf, geheim, Beispiel, Kanäle), Bedrohung (sortiert, geheim unsortiert, freundliches Ziel, kein Ziel, ohne Client-Funktion), Plakette (Leiste, Aggro nach Rolle, Wache, allein, nicht auf der Liste, abgeschaltet). 27 Gegenproben, alle gefangen (zwei erst nach zusätzlichen Fällen: Gleichstand mit dem Tank, Gegner schlägt eine Wache).

## [6.9.0.7] – 2026-10-02

**Zurück genau dorthin, wo du warst.** Schließt du den Bearbeitungsmodus des Spiels, geht das Einstellungsfenster wieder auf – auf derselben Seite und an derselben Stelle. Bisher blieb es zu, weil das Spiel es beim Öffnen selbst geschlossen hatte.

**Lage und Größe ganz oben.** Bei den Aktionsleisten steht der Knopf zum Bearbeitungsmodus des Spiels jetzt am Anfang der Seite statt ganz unten.

**Queststatus im Dungeonkompendium.** Jede Quest eines Dungeons zeigt, ob du sie schon hast, abgeben kannst, erledigt hast oder ob sie noch fehlt – mit farbigem Streifen und einer Summe über der Liste. Kein Vergleichen mit dem Questlog mehr.

### Technisch

- Fehler aus 6.9.0.5 (Beta-Test): das Spiel schließt beim Öffnen seines Bearbeitungsmodus das Einstellungsfenster selbst (`UISpecialFrames`); der Knopf prüfte die Herkunft erst im `PostClick` und fand nichts. Jetzt `E.NoteOrigin` im `PreClick` (Herkunft samt `O.Where()`: Modul, Seite, Bildlauf), `E.MakeRoom` im `PostClick`; zurück mit `O.Return`, auch über Gestaltungsmodus → „Fertig“. `load_test.lua` bildet das Schließen durch das Spiel nach; fünf Gegenproben, darunter das alte Verhalten.
- `modules/dungeonpages.lua`: `DungeonPages.QuestState(q)` → `done`/`ready`/`active`/`open`/`later` oder `nil`, wenn der Client nicht antwortet (`IsQuestFlaggedCompleted`, `GetLogIndexForQuestID`/`IsOnQuest`, `IsComplete`, `UnitLevel`; geheime Werte über `UIKit.Plain`). Status rechts in der Kachel, Streifen links, Summe neben „Quests“ (nur wenn jede Quest beantwortet ist). Umgefärbt bei Questereignissen, nur sichtbare Zeilen, ohne neue Tabellen. Sechs Gegenproben.

## [6.9.0.6] – 2026-10-02

**Beute und Quests für sechs weitere Dungeons.** Im Dungeonkompendium stehen jetzt auch für The Stockade, Gnomeregan, Razorfen Kraul, den Friedhof des Scharlachroten Klosters, die Excavation Site und die City of Dalaran die Beute je Boss und – wo bekannt – die Quests mit Questgebern auf der Weltkarte.

**Dalaran und die Excavation Site haben Bosse.** Für Dalaran sind jetzt alle neun Kämpfe benannt, für die Excavation Site drei Bosse – beides aus Beta-Berichten, nicht von Blizzard bestätigt, und ohne Reihenfolge.

**Beute unterwegs.** In The Deadmines, Wailing Caverns, Shadowfang Keep und Blackfathom Deeps steht jetzt auch, was die Gegner zwischen den Bossen fallen lassen.

### Technisch

- Abgleich mit dem Addon *Dungeon Journal* 1.4.2 (Exehn), maschinell (beide Bestände als JSON ausgelesen und verglichen). `data/dungeon_journal.lua`: 7 → 13 Dungeons, 153 → 277 Gegenstände, 50 → 80 Quests, 33 → 55 Orte. Nur Fakten übernommen (Nummern, Stufen, Erfahrung, Orte, Namen aus dem Spiel), deutsche Texte eigene. Nicht übernommen: Erfahrung, die das Addon selbst als Classic-Wert kennzeichnet; fünf Quests der Excavation Site ohne Nummer; die abweichenden Stufenbereiche (Hall of Thanes 13–20, Ruins of Lordaeron 15–22, Wailing Caverns 15–24, Shadowfang Keep 20–30, Blackfathom Deeps 22+) – Community gegen Community, ohne Beleg.
- `data/dungeons.lua`: City of Dalaran 9 Bosse (`community`, `bossesComplete = true`, `orderKnown = false`, Lyn the Ignored `optional`), Excavation Site 3 Bosse (`community`, unvollständig, ohne Reihenfolge; „Highland Horror“ ist ein Questziel) – `bossCount`/`partial` bzw. `conflict` entfallen. Blackmaw Hold bleibt umstritten.
- Korrekturen: `startItem` bei 96393 und 971 entfernt (kein Startgegenstand), Hinweis „0 Erfahrung beobachtet“ bei 92422 statt `xp = 0`.
- *What's Training?* 11.0.0-beta10: Zauber, Ränge, Tierausbildung, Waffenfertigkeiten und Waffenmeister unverändert; nur Herkunftsvermerk in `data/trainer.lua` aktualisiert.
- `load_test.lua`: die Zustände „gezählt, Namen offen“ und „Quellen widersprechen sich“ werden mit geliehenen Tabellen gezeichnet und geprüft – „gezählt“ hat keinen echten Fall mehr. `wow_stub.lua` gibt dafür `M.Methods` heraus.

## [6.9.0.5] – 2026-10-02

**Ein Knopf zum Bearbeitungsmodus des Spiels.** Was WeintCodex nicht selbst verschiebt – Aktionsleisten, Minikarte, Buffs, Questliste, Abklingzeitmanager, Chat, die Gruppenrahmen des Spiels –, erreichst du jetzt mit einem Klick: oben im Gestaltungsmodus, unter „Allgemein“ und auf jeder Seite, deren Rahmen das Spiel stellt.

**Und wieder zurück.** Schließt du den Bearbeitungsmodus des Spiels, bist du wieder dort, wo du herkamst – im Gestaltungsmodus oder auf derselben Einstellungsseite. Und unter dem Bearbeitungsmodus des Spiels steht ein Knopf „Zum Gestaltungsmodus“: er schließt ihn wie sein X – mit Rückfrage, falls noch etwas ungespeichert ist – und öffnet den Gestaltungsmodus von WeintCodex.

### Technisch

- `ui/editmode.lua`, Abschnitt *Brücke*: `E.AttachGame(button)` macht aus einem Knopf den Weg hinüber. Gibt es den Befehl des Spiels (`SLASH_EDITMODE1` mit `SlashCmdList.EDITMODE`), legt es darüber einen `SecureActionButtonTemplate` mit `type = "macro"`, `macrotext = "/editmode"`, `useOnKeyDown = false` – das Spiel öffnet seinen Modus selbst, kein Addon-Code ruft `EditModeManagerFrame` auf (Taint). Platz gemacht (Gestaltungsmodus zu, Einstellungsfenster zu, Rückweg gemerkt) wird erst in `PostClick`: der Knopf liegt in der Leiste, die dabei zugeht. Ohne Befehl: `ShowUIPanel(EditModeManagerFrame)` direkt. Welcher Weg gilt, sagt `/wcui einrichten prüfen`. Im Kampf kein sicherer Knopf (nachgeholt über `K.AfterCombat`) und kein Öffnen.
- Rückweg über `HookScript("OnShow"/"OnHide")` am Fenster des Spiels: `E.bridge.from` (`design`/`options`) und `reopen` (nach dem Gestaltungsmodus noch ins Fenster). Geht der Modus nicht auf (Kampf, Befehl unbekannt), nach 0,3 s sofort zurück mit einem Satz im Chat. Die Leiste `WeintCodexGameEditBar` steht unter dem Fenster des Spiels, als Zahlen gesetzt statt daran verankert.
- Zurück: die Leiste `WeintCodexGameEditBar` unter dem Modus des Spiels trägt „Zum Gestaltungsmodus“ (`E.AttachBack`): ein `SecureActionButtonTemplate` mit `type = "click"`, `clickbutton = EditModeManagerFrame.CloseButton` – das Spiel schließt selbst, samt Rückfrage bei ungespeicherten Änderungen; `PreClick` merkt den Rückweg, der Gestaltungsmodus geht erst in `OnHide` auf. WeintCodex ruft nie `HideUIPanel` auf. Ohne `CloseButton`: Rückweg gemerkt, ein Satz im Chat. Die Leiste wird beim Kampfbeginn (`PLAYER_REGEN_DISABLED`, vor der Sperre) ausgeblendet, sonst nach dem Kampf – sie trägt jetzt einen geschützten Knopf.
- `ui/options.lua`: `Builder:GameEditMode(note)` (Satz + Knopf) und `gameEditMode = true` an Knopfzellen; eingesetzt auf Allgemein, Aktionsleisten (zwei Seiten), Minikarte, Questliste, Abklingzeitmanager und Gruppenrahmen statt „Esc → Bearbeitungsmodus“. Die Leiste des Gestaltungsmodus wird so breit wie ihre Knöpfe.
- `load_test.lua`: hinüber und zurück aus Gestaltungsmodus und Fenster, Fenster → Gestaltung → Spiel, Knopf zurück (sicher und ohne X), nicht aufgegangen, Kampf, `/editmode` als Makro auf sicherem Knopf, Knopf auf jeder betroffenen Seite; Gegenproben.
- Ungeprüft auf Forever: ob es `/editmode` gibt, ob der direkte Weg Folgen hat und ob das Fenster des Spiels sein X als `CloseButton` führt.

## [6.9.0.4] – 2026-10-02

**Das Auktionshaus im ruhigen Stil.** Ohne Metall, Marmor und Holz: die Kategorien links als schlichte Kacheln, die gewählte mit feinem Goldrand, Listen und Geld auf ruhigen Flächen, die Spaltenköpfe flach. Suche, Filter, Preise und Kaufen bleiben, wie sie sind.

**Keine Fehlermeldung mehr beim Anvisieren.** Seit dem letzten Update meldete das Spiel beim Anvisieren mancher NPCs (etwa des Auktionators) einen Fehler im Zielrahmen. Behoben – der rote Zauberbalken des Spiels über dem Ziel bleibt trotzdem weg.

### Technisch

- Fehler aus 6.9.0.3 (BugGrabber: `TargetFrame.lua:829: attempt to call a nil value` aus `SignalAuraContainerAnchorsChanged`): `UF.HideGameCastBar` hing `TargetFrameSpellBar` über `K.HideBlizzard` an einen leeren Rahmen; `TargetSpellBarMixin:AdjustPosition` ruft `self:GetParent():ShouldAnchorSpellBarToAuraContainer()` – am leeren Rahmen nil. Jetzt bleibt der Balken an seinem Rahmen: `UnregisterAllEvents` (das Spiel schaltet ihn nur über Ereignisse ein), `Hide`, und Haken hinter `Show`/`SetShown` halten ihn versteckt.
- Neu `ui/auction.lua`: `AuctionHouseFrame` in Gold (`W.WINDOWS`, `S.SCOPES`, Gast in `ui/calm.lua`). `W.HIDE_ATLAS` um `auctionhouse-nav-button*` (→ `W.NavEntry`, wie Gilde & Communitys) und `auctionhouse-background-*` (→ Innenfläche an derselben Stelle, `W.Insets`); Spaltenköpfe (Bild 131139) flach, Sortierpfeil (136580) bleibt; Geld (`MoneyFrameBorder`, `MoneyFrameInset`) über `W.OwnBackground`; Reiter über `W.SkinTab`. Prüfung mit neun Gegenproben.
- `load_test.lua`: Balken bleibt am eigenen Rahmen, `AdjustPosition` wie im Quelltext des Spiels läuft, `Show`/`SetShown` halten ihn nicht; sechs Gegenproben, darunter die Fassung aus 6.9.0.3.

## [6.9.0.3] – 2026-10-02

**Kein Zauberbalken des Spiels mehr über dem Ziel.** Unterbrichst du dein Ziel, erschien über dem Zielrahmen noch der rote Balken des Spiels. Er ist jetzt an Ziel und Fokus ganz weg – es bleibt der eigene.

**Die Oberfläche hat ein Logo.** Das Symbol an der Minikarte zeigt jetzt das WCUI-Wappen statt eines Zahnrads; dasselbe Wappen steht oben im Willkommens-Assistenten und in den Einstellungen der Oberfläche (/wcui).

### Technisch

- `ui/unitframes.lua`: `UF.HideGameCastBar(u)` hängt `TargetFrameSpellBar`/`FocusFrameSpellBar` (sonst `.spellbar`) über `K.HideBlizzard` ab, für jeden ersetzten Rahmen. Ursache: mit den Auren des Spiels lebt der Zielrahmen des Spiels (Alpha 0), und die Animation „Unterbrochen“ seines Balkens setzt die Deckkraft an `SetAlpha` vorbei. Prüfung mit vier Gegenproben.
- Quelle `.github/scripts/logo/wcui.png` (512×512, vom Projektinhaber vorgegeben), gebaut mit `.github/scripts/make_logo.py` zu `media/ui/logo_32.tga` (Minikarte, Tooltip) und `logo_64.tga` (Assistent 64 px, Seitenleiste von `/wcui` 40 px) – je Datei nahe der Anzeigegröße, verkleinert mit vormultipliziertem Alpha, oben links gespeichert wie die anderen Grafiken.
- `ui/launcher.lua`: `LN.ICON = logo_32`, `iconCoords = {0,1,0,1}` (LibDBIcon schneidet sonst 5 % je Rand ab); Logo auch im Tooltip.
- `load_test.lua`: jede Grafik, die `ui/` über `K.MEDIA` anfordert, muss in `media/ui` liegen (sonst grünes Rechteck im Spiel); Logo in beiden Größen mit Alpha und Ausrichtung; Logo in Assistent und Seitenleiste. Fünf Gegenproben.

## [6.9.0.2] – 2026-10-01

**Automark fragt jetzt nach – ohne Fehlermeldung.** Das Spiel lässt Addons nicht selbst markieren; beim Betreten eines Dungeons gab es deshalb eine Fehlermeldung, und markiert wurde nichts. Jetzt fragt Automark beim Betreten nach, wer welche Markierung bekäme – „Markieren“ setzt sie, „Nicht jetzt“ lässt dich bis zum nächsten Betreten in Ruhe. Auf eine Taste legen: /click WeintCodexAutoMarkButton in einem Makro.

**Handeln im ruhigen Stil.** Das Handelsfenster ohne Metall, Marmor und Leder: die Plätze flach wie die Aktionsknöpfe, die Namen der Gegenstände auf schlichten Leisten, das Geld auf einer ruhigen Fläche, feine Kante in Gold. Gegenstände, Geld und die Knöpfe zum Handeln bleiben, wie sie sind.

**Auch im Fensterbericht fehlt kein Abschnitt mehr.** Er nennt die Abschnitte ohne Linie jetzt in fester Reihenfolge.

### Technisch

- Gemessen (BugGrabber, Beta-Test 6.9.0.1): `pcall(SetRaidTarget, …)` in `ui/automark.lua` löst `ADDON_ACTION_FORBIDDEN` aus – Markieren ist für Addons geschützt. `pcall` fängt das nicht ab (blockiert, aber „erfolgreich“), die Einstellungen zeigten deshalb „markiert“.
- Seit 12.0.0 ist `SetRaidTarget` auch in Retail für Addons geschützt (in und außerhalb des Kampfes), `GetRaidTargetIndex` liefert geheime Werte; offen bleibt nur ein geschützter Knopf mit Klick des Spielers.
- `ui/automark.lua`: kein `SetRaidTarget` mehr. `AM.Dialog` – eine Abfrage („Tank und Heiler markieren?“, Namen und Markierungen, „Markieren“ / „Nicht jetzt“) an `K.LAYOUT.automark`; über „Markieren“ liegt der geschützte Knopf `WeintCodexAutoMarkButton` (`SecureActionButtonTemplate`, `type1 = "macro"`, `macrotext1` = je Rolle `/tm [@einheit] n`, `useOnKeyDown = false`). `AM.Clicked`: links → `state.done`, „Nicht jetzt“ oder rechts → `state.dismissed` bis zum nächsten Betreten. Zeigen, Belegen, Verstecken nur außerhalb des Kampfes (`K.AfterCombat`). Status „(wartet auf Klick)“ statt einer behaupteten Markierung.
- Neu `ui/trade.lua`: `TradeFrame` in Gold (`W.WINDOWS`, `S.SCOPES`, Gast in `ui/calm.lua` für Kante und Schatten der Innenflächen). Innenflächen über `.Bg` + `.NineSlice`, Geld (`TradeRecipientMoneyBg`) über `W.OwnBackground`; Plätze (Bilder 130718/130766/130841/137072) aus, Knopf flach; Namensfeld (136796) als Leiste; Namen oben hell. Symbolregionen nie, und was später ein anderes Bild zeigt, wird wieder sichtbar (`TR.hidden`). Prüfung mit neun Gegenproben (u. a. Symbol mit dem Bild des leeren Platzes, Rückgabe nach einem Gegenstand, kein Setzen je Durchlauf).
- `W.HeaderReport`: fehlende Linien erst sortieren, dann auf sechs kürzen („und N weitere“) – vorher entschied die Reihenfolge der Tabelle, und der Prüflauf schlug je nach Lauf fehl.
- `load_test.lua`: verbietet `SetRaidTarget` im ganzen Code (wie `ReloadUI`); Automark-Prüfung neu für den Knopf; zehn Gegenproben (direkter Aufruf, `type` statt `type1`, Klick ohne Merken, Angebot im Kampf, Rechtsklick als Markierung, Ausblenden ignoriert, Verstecken im Kampf, Status ohne Warten, Namen statt Einheiten).

## [6.9.0.1] – 2026-10-01

**Der Willkommens-Assistent kommt auch nach einem Neuladen.** Wer WeintCodex im laufenden Spiel aktualisiert und neu lädt, bekommt ihn jetzt gleich zu sehen – nicht erst beim nächsten Einloggen. Nach „Später“ fragt er bis dahin nicht noch einmal.

### Technisch

- `ui/welcome.lua`: Nach einem `/reload` fragt der Assistent, wenn `WeintCodex.SaveHealth()` „ok“ meldet (`WL.ReloadBlocks`) – bis dahin nie, wer in der Sitzung aktualisierte, sah ihn nicht. Bei „verloren“/„unbekannt“ wie bisher erst beim Einloggen. „Später“ merkt `ui.later` bis zum nächsten Einloggen.
- Die Sperre stammt aus 6.0.0.1 (Frageschleife eines Clients, der nicht speicherte); bei „unbekannt“ bleibt sie, weil dort eine Schleife möglich wäre. `load_test.lua`: alle drei Zustände nach `/reload`, „Später“ über ein `/reload` hinweg und gelöscht beim Einloggen; sechs Gegenproben.

## [6.9.0.0] – 2026-10-01

**Die WeintCodex-Oberfläche ist wieder freiwillig.** Das Spiel merkt sich Einstellungen jetzt, also fragt WeintCodex einmal, ob du sie verwenden möchtest – auch, wenn du sie bisher hattest. Ein- und ausschalten kannst du sie jederzeit mit /wcui.

**Dein Profil bleibt deins.** Die Oberfläche bekommt im Bearbeitungsmodus ihr eigenes Layout. Dein bisheriges Layout, deine Chatreiter und deine Spieleinstellungen werden nicht überschrieben – schaltest du sie aus, ist dein Layout wieder aktiv, und was WeintCodex an Einstellungen geändert hat, steht wie vorher.

**Ein Willkommens-Assistent nimmt dich an die Hand.** Fünf kurze Schritte mit Bildern: was die Oberfläche kann und warum sie sich lohnt, dann – mit oder ohne sie – welche Anzeigen und Helfer du haben möchtest, jeweils mit einem Satz, was sie tun. Erst „Übernehmen“ stellt um; mit Oberfläche wird dabei gleich ihr Layout eingerichtet, ein Neuladen genügt. Wieder zeigen: /wcui willkommen.

**Ein Symbol für die Oberfläche an der Minikarte.** Wer die Oberfläche nutzt, öffnet ihre Einstellungen mit einem Linksklick; ein Rechtsklick verschiebt die Rahmen. Ohne Oberfläche gibt es das Symbol nicht, abschalten geht unter /wcui → Allgemein.

**Beute, Makros und Optionen im ruhigen Stil.** Das Makrofenster ohne Metall, Marmor und Steinplätze – die Plätze flach wie die Aktionsknöpfe, Liste und Textfeld auf ruhigen Flächen. Das Beutefenster liegt ohne Metallrahmen und Sand auf einer ruhigen Fläche mit feiner Kante in Gold, die Gegenstände ohne eigene Rahmen. Die Optionen des Spiels (Esc → Optionen) ebenso: Kategorien und Einstellungen auf ruhigen Flächen, Gameplay, Zugänglichkeit und System als Abschnitte statt brauner Balken. Schalter, Regler und Farben der Qualität bleiben.

**Komfort auch ohne Oberfläche.** Schadensanzeige, Erinnerungen, Questpfeil, Klickzauber mit Entfluchen, Makro-Helfer, Automark und die kleinen Helfer stehen jetzt unter Komfort und laufen auch mit den Rahmen des Spiels – Klickzauber dann direkt auf dessen Gruppenrahmen. Das Komplettpaket ist mit der Oberfläche von Haus aus an; ohne sie wählst du selbst.

**Jeder Abschnitt hat wieder seine Linie.** Im Questlog fehlte bei manchen Zonen die feine Linie hinter Name und Raute – je nachdem, wo die Zeile gerade lag. Behoben für alle Listen mit Abschnitten: Questlog, Ruf, Fertigkeiten, Abzeichen, Berufe, Gilde, Gruppensuche, Sammlung, PvP und die Optionen des Spiels.

### Technisch

- `UIKit.OPT_IN = true` (6.0.0.3–6.8.1.0 `false`, weil der Beta-Client nicht speicherte). Frage beim Einloggen wieder aktiv; wer die Oberfläche vorher ungefragt hatte, hat keine gespeicherte Antwort und wird einmal gefragt.
- Neu `ui/profile.lua`: `PF.Remember()` merkt das aktive Layout des Bearbeitungsmodus vor dem Einschalten (einmal, nur wenn der Client antwortet) in `ui.before`; `PF.Leave()` setzt es beim Ausschalten zurück, nur wenn „WeintCodex“ noch aktiv ist, sonst ehrlich gemeldeter Ersatz. `PF.SetCVar(name, wert, besitzer)` merkt den ersten Wert in `ui.cvars`; `PF.Sweep()` gibt ihn zurück, sobald der Besitzer nicht mehr läuft – nur, wenn noch unser Wert steht. `K.SetUIEnabled` ruft `PF.OnSwitch`, Anmelden und Modulschalter rufen `PF.Sweep`.
- `ui/setup.lua`: kein `FCF_ResetChatWindows` mehr; Spieleinstellungen über `PF.SetCVar(…, "ui")`.
- `ui/damagemeter.lua`: `damageMeterEnabled` über `PF.SetCVar(…, "damagemeter")` – die Anzeige des Spiels kommt zurück, wenn die Schadensanzeige oder ihr Schalter aus ist (vorher blieb sie für immer aus).
- Schadensanzeige und Erinnerungen: `group = "qol"`, `defaultEnabled = "ui"` (neu in `K.ModuleEnabled`), `reload = true`. Klickzauber und Makro-Helfer als Seiten im Komfort mit `store =` (Einstellungen bleiben bei Gruppenrahmen bzw. Aktionsleisten). `CC.GameFrames()`: ohne Gruppenrahmen von WeintCodex gelten Klickzauber auf denen des Spiels, neu angewendet bei `GROUP_ROSTER_UPDATE`; Komfort aus → keine Belegung.
- `ui/welcome.lua` neu: Assistent in fünf Schritten statt der Ja/Nein-Frage (`WL.Decide`, `WL.Apply`, erst „Übernehmen“ schaltet; mit Oberfläche `ES.Apply` gleich dabei). Acht eigene Vorschaubilder `media/welcome/*.blp` (512×256, BLP2/DXT1) aus `.github/scripts/welcome/shots.html` über `.github/scripts/make_welcome.py`. `/wcui willkommen`, Knopf „Assistenten zeigen“.
- Neu `ui/loot.lua`: `LootFrame` in Gold (S.CALM), Liste (`ScrollBox`) auf `surfaceRaised` mit Kante in Gold, Titel hell. `W.WINDOWS` um `LootFrame` und `SettingsPanel`; `W.HIDE_ATLAS` um `UIFrameBackground-NineSlice-*`, `Looting_ItemCard_BG`, `Looting_ItemCard_Stroke_Normal` (nur „Normal“), `Looting_RarityTag_Frame`, `Options_InnerFrame`, `Options_CategoryHeader_*`; letztere auch in `W.HEADER_ATLAS` (Abschnitt mit Raute und Linie). `ui/calm.lua`: `SettingsPanel` als Gast, `LF.INSETS` (`CategoryList`, `Container` → `W.OwnBackground`), Titel `NineSlice.Text` hell.
- Neu `ui/macroframe.lua`: `MacroFrame` (Blizzard_MacroUI) in Gold – Plätze (Bilder 130764/130718) flach mit 1 px Rand, Reiter `MacroFrameTab1/2` über `W.SkinTab`; Liste und Textfeld über `LF.INSETS` (jetzt auch globale Namen) als Innenflächen.
- Neu `ui/launcher.lua`: Symbol „WeintCodexUI“ an der Minikarte (LibDataBroker/LibDBIcon, Zahnrad `media/ui/icon_gear`), nur mit Oberfläche, folgt dem Hauptschalter sofort; Zustand in `WeintCodex_SavedData.ui.launcher`, Schalter auf `/wcui` → Allgemein.
- `ui/windows.lua`: Die Linie eines Abschnitts (`W.ListHeader`/`FitList`) hing an zwei Punkten – links an der Raute, rechts am Balken des Spiels (bzw. am Zeichen zum Auf- und Zuklappen). Liegen deren Mitten nicht auf einer Höhe („RIGHT“ = halbe Höhe der jeweiligen Region), zeichnet das Spiel die 1-px-Linie nicht. Jetzt nur links verankert, Breite aus den Kanten gerechnet (`W.SizeLine`, `W.EdgeOf`), neu bei jeder gewanderten Kante; ohne gemessene Kante keine Linie statt einer geratenen. Dasselbe für die rechte Linie der mittigen Kopfzeilen vor dem Zeichen (`FitStop`). Zauberbuch, Talente und Berufsübersicht hatten das seit 6.7.8.0. `/wcui fenster` meldet „Abschnitte: N, mit Linie M · ohne: …“.
- `load_test.lua`: Prüflauf als Spieler mit „Ja“; neue Abschnitte „Profil“, „Ohne Oberfläche“, „Willkommens-Assistent“ (beide Wege, Später, Zurückblättern, Paket bleibt Standard, Platz je Schritt, Bilder vorhanden); elf Gegenproben (Original überschrieben, fremder Wert zurückgedreht, eigene Wahl überstimmt, leeres Vorher, falscher Ersatz, Einrichtung ohne Merken, Fenster ohne Wahl, Klickzauber ohne Rahmen des Spiels, Klickzauber trotz Komfort aus, Schadensanzeige an der Oberfläche, Hauptschalter ohne Profil).

## [6.8.1.0] – 2026-10-01

**Namensplaketten mit Leben.** Was ein Treffer nimmt, bleibt einen Moment hell stehen und schmilzt dann weg; das Leben gleitet, statt zu springen. Dein Ziel atmet: das Leuchten pulsiert, eine feine Kante trägt deine Klassenfarbe, ab und zu läuft ein Glanz über den Balken, jeder Treffer blitzt kurz auf und die Zielmarken bewegen sich. Jeder Effekt lässt sich einzeln abschalten.

**Automark.** Betrittst du als Gruppenleiter einen Dungeon oder Schlachtzug, bekommen Tank und Heiler ihre Markierung – welche, wählst du. Markiert wird nur, wer vom Spiel eine Rolle hat; geraten wird nichts. Zu finden unter Komfort, von Haus aus aus.

**Makro-Helfer.** Statt Makrosprache drei Fragen: was, auf wen, welcher Zauber. Der Text entsteht Zeile für Zeile erklärt, ein Klick legt das Makro an, ein zweiter legt es auf den Mauszeiger. Unter Aktionsleisten, Seite „Makros“.

**Entfluchen auf Klick.** Ein Schalter bei den Klickzaubern legt die Zauber deiner Klasse gegen Flüche, Gifte, Krankheiten und Magie auf Strg + Links und Rechts – ein Klick auf den Gruppenrahmen entflucht. Deine eigene Belegung bleibt, wie sie ist.

### Technisch

- `ui/nameplates.lua` (Entwurf „8 · Namensplaketten 3.0“, Varianten B + C): Schadensspur `p.trail` (zweiter Balken hinter dem Leben, derselbe Wert `NP.TRAIL_DELAY` = 0,35 s später; der erste Treffer startet die Uhr), Gleiten über `Enum.StatusBarInterpolation` mit Rückfall (`NP.smoothBroken`), am Ziel Alpha-/Translation-Animationen des Spiels (`NP.Anim`, `NP.Motion`): Leuchten atmet, Kante in Klassenfarbe, Glanz (`SetClipsChildren`), Aufblitzen bei `UNIT_HEALTH`, Zielmarken ±3 px. Grund `p.bg` jetzt am Plakettenrahmen. Sieben Schalter (Abschnitt „Bewegung“). Neu in `core/ui.lua`: `damageTrail`, `hitFlash`, `plateSheen`. Auch eine Heilung blitzt – ob das Leben sank, ist geheim.
- Neu `ui/automark.lua` (Seite im Komfort): Rolle nur aus `UnitGroupRolesAssigned`, nur als Gruppenleiter (abschaltbar), je Instanz einmal je Spieler und Markierung – dieselbe Markierung noch einmal nähme sie ab, der Index ist geheim –, nie im Kampf.
- Neu `ui/macros.lua` (Seite der Aktionsleisten): `MH.Build` erzeugt `/cast`, `/cast [mod:…]`, `/castsequence reset=…` mit Zielbedingungen (`@mouseover`, `@focus`, `@player`, `@cursor`), `#showtooltip`, `/stopcasting`, `/startattack`; Zähler in Bytes gegen 255; `CreateMacro`/`EditMacro`/`PickupMacro`, nie im Kampf; Name mit `Utf8Sub`.
- Neu `ui/dispel.lua`: Entfluch-Zauber je Klasse als Classic-IDs (Herkunft „classic“), angeboten nur, wenn der Client einen Namen nennt und er im Zauberbuch steht; `CC.Effective()` in `ui/clickcast.lua` legt sie nur auf freie Tasten.
- Automark und Makro-Helfer sind Seiten bestehender Module, weil die Seitenleiste der Einstellungen sonst keinen Platz mehr hätte („Nichts muss scrollen“).
- Testattrappe: `SetBlendMode`/`GetBlendMode`. `load_test.lua`: je Feature eine Prüfung mit Gegenproben (Spur-Uhr, Kante, Blitz nur am Ziel, Markieren ohne Leiter/Rolle/im Kampf, Makrotext und Grenzen, Entfluchen mit eigener Belegung).

## [6.8.0.9] – 2026-09-29

**Quests an der Karte ohne Pergament.** Öffnest du eine Quest, liegt ihr Text auf derselben ruhigen Fläche mit feiner Kante in Gold wie der Questlog – ohne Pergament, ohne braunen Balken, ohne Metallstriche zwischen den Knöpfen, in heller Schrift. Farben, die etwas sagen, bleiben.

**Die Karte läuft jetzt wirklich weich vor der Quest aus.** Der weiche Rand endet vor der geöffneten Quest statt unter ihr.

### Technisch

- 6.8.0.8 suchte die Details unter `QuestMapFrame.DetailsFrame` (Quelltext des Spiels); gemessen (`/wcui fenster`) liegen sie unter `QuestMapFrame.QuestsFrame.DetailsFrame` – gefunden wurde nichts, der Rand blieb hart. `W.MAP_COVERS` sind jetzt Pfade (`{ "QuestsFrame", "DetailsFrame" }`, `{ "DetailsFrame" }`); eine Tafel, die mehr als die halbe Karte deckt, zählt nicht. Der Bericht nennt ohne Überdeckung beide Kanten („Karte rechts …, Tafel links …“).
- `W.HIDE_ATLAS`: `QuestDetailsBackgrounds` (Pergament), `QuestLog-reward-*` (Balken mit „Zurück“, Rahmen der Belohnungen), `UI-Frame-BtnDiv*` (Metallstriche zwischen den Knöpfen) – gemessen.
- `ui/questlog.lua`: `QL.Details(f)`; Fläche mit Schatten und Kante in Gold unter `QuestMapDetailsScrollFrame` bis zur Bildlaufleiste, aus mit den Details; `W.LightenText` auf die Details (nur dunkle Schrift, ohne Farbcodes). Bericht: „Details auf Fläche, Schrift hell“.
- `W.SkinMap` baute je Durchlauf eine Liste seiner Teile – jetzt eine für alle.
- `load_test.lua`: Details wie gemessen (Pergament, Balken, Striche weg; Titel hell, Grün bleibt; Fläche, kein Müll; zu → Fläche weg); Überdeckung unter dem gemessenen Pfad.

## [6.8.0.8] – 2026-09-29

**Die Karte bleibt weich, auch neben einer Quest.** Öffnest du eine Quest auf der Karte, legt sich die Beschreibung über den rechten Teil der Karte – der weiche Rand lief bisher darunter aus, zu sehen war eine harte Kante. Jetzt läuft die Karte vor der Beschreibung weich aus.

### Technisch

- Beta-Test 6.8.0.6 (Karte mit Questdetails, „wieder abgehackt“): `QuestMapFrame.DetailsFrame` liegt über dem rechten Teil des Kartenausschnitts; die Maske (`W.SoftMap`, am ganzen Ausschnitt) lief unter ihm aus.
- `ui/windows.lua`: `W.MapCut(map, sc)` misst, wie weit die Tafel rechts (sichtbare `W.MAP_COVERS` – `DetailsFrame` –, sonst `QuestMapFrame`) in den Ausschnitt ragt; die Masken enden um so viel früher (`PlaceMask`, neu verankert nur bei Änderung, auch für später angelegte Masken). Bericht: „rechts … px früher (Tafel über der Karte)“.
- `load_test.lua`: Details über der Karte → Maske endet 120 px früher; Details zu → wieder am Rand; kein Neuverankern im Takt.

## [6.8.0.7] – 2026-09-29

**Der dunkle Grund unter den Bäumen bleibt beim Baum.** Er ist so breit wie ein Baum, beginnt am Symbol und läuft nach rechts weich aus, statt als Balken weit über den Baum hinaus zu reichen; die Linie hinter dem Namen endet vor ihm.

### Technisch

- Beta-Test 6.8.0.6: der Grund (6.8.0.5) reichte vom Symbol bis zum Ende der 200-px-Linie – rund 330 px, weit rechts über den Baum (etwa 200 px) hinaus, dazu als harter Balken (die weiche Maske als Neunteiler bei 40 px Höhe).
- `ui/talents.lua`: Grund aus zwei Verläufen – 18 px von null auf 55 % Schwarz, dann auf null – mit **fester** Breite `TL.ROW` (220 px ab 64 px links vom Namen), nur links verankert; Linie `TL.LineWidth(tw)` füllt, was der Name übrig lässt, und endet 24 px vor dem Ende (mindestens 24 px).
- `load_test.lua`: Grund so breit wie `TL.ROW` (≤ 240), Linie endet vor dem Grund, Linie bei langem Namen begrenzt.

## [6.8.0.6] – 2026-09-29

**Der Händler in der ruhigen Oberfläche.** Kein brauner Schein deiner Klasse mehr über den Waren; sie liegen auf einer Fläche mit weichem Schatten und feiner Kante in Gold, das Geld unten auf einer ruhigen Innenfläche statt auf Leder, und die Reiter „Händler“ und „Rückkauf“ sind flach, der gewählte in Gold. Plätze, Preise, Reparieren und Müll verkaufen bleiben, wie das Spiel sie zeigt – auch das Rot an Waren, die du nicht benutzen kannst.

### Technisch

- Neu `ui/merchant.lua` (`WeintCodex.UIMerchant`), **gemessen** (6.8.0.4, `/wcui fenster`): `MerchantFrame` in `S.CALM` (Schein der Klasse aus), neutrales Licht und Kante in Gold; Fläche von `MerchantItem1` bis zur letzten sichtbaren Ware (Händler 10, Rückkauf 12 – neu verankert nur beim Wechsel), Kante in Gold an der Fläche; `MerchantMoneyInset` (Leder, Bild 374154) über `W.OwnBackground` zur Innenfläche, `MerchantMoneyBg` (Bild 525911) ohne eigene Bilder; `MerchantFrameTab1/2` über `W.SkinTab` flach, gewählt = `MerchantFrame.selectedTab`, in Gold. Namen der Plätze und Reiter einmal gebaut.
- `ui/windows.lua`: `SkinTab(tab, accent, sel)` – gewählt vom Aufrufer, wenn der Reiter es nicht selbst sagt (PanelTabButton); `W.SkinTab`, `W.HideOwnTextures`.
- **Speicher:** `K.Border(...):SetColor/SetShown/SetAlpha` legten bei jedem Aufruf eine Liste an – `SkinTab` setzt die Randfarbe in jedem Durchlauf, also an jedem Reiter jedes offenen Fensters. Jetzt einmal gebaut (`o.parts`). Gefunden vom Speichertest des Händlers (5 KB je 20 Durchläufe).
- `load_test.lua`: Händler wie gemessen – Gold, kein Schein, Fläche bis Ware 10 bzw. 12, Geld als Innenfläche, gewählter Reiter in Gold (auch nach dem Wechsel), Plätze unberührt, kein Müll.

## [6.8.0.5] – 2026-09-29

**Die Bäume stehen sichtbar auf dem Nebel.** Symbol, Name und Linie jedes Baums liegen auf einem dunklen, weichen Grund, die Linie in deiner Klassenfarbe ist kräftiger, und das Licht deiner Klasse oben leuchtet jetzt durch den Nebel, statt in ihm zu verschwinden. Wolken, Funken und Talente bleiben, wie sie sind.

### Technisch

- Beta-Test 6.8.0.4: die Namen werden gefunden (`/wcui fenster`: „Bäume „Furor“, „Waffen“, „Schutz““), zu sehen war aber nur die Raute – Linie (55 %) und Licht (16 %) gingen im hellgrauen Nebel unter.
- `ui/talents.lua`: Linie 90 %, 200 px; unter jeder Zeile eines Baums ein dunkler weicher Grund (`GC.shadowSoft`, 60 %, `ARTWORK` −8 am Rahmen des Namens, vom Symbol bis zum Ende der Linie); Licht oben additiv (`SetBlendMode("ADD")`). Bericht nennt den Rahmen, an dem die Zeilen hängen.
- Testattrappe: `SetBlendMode`/`GetBlendMode`. `load_test.lua`: dunkler Grund unter der Raute, Linie ≥ 85 %, Licht additiv.

## [6.8.0.4] – 2026-09-29

**Die Talente zeigen jetzt, was versprochen war.** Die Namen der Bäume – etwa Waffen, Furor, Schutz – tragen jetzt wirklich Raute und Linie in deiner Klassenfarbe, und das Licht deiner Klasse liegt über dem Nebel statt unsichtbar darunter. Wolken, Funken und Talente bleiben, wie sie sind.

**Gespräche in der ruhigen Oberfläche.** Kein brauner Schein deiner Klasse mehr über Stadtwachen, Gastwirten und Lehrern; Begrüßung und Optionen liegen auf einer Fläche mit weichem Schatten und feiner Kante in Gold, oben am Fenster ebenfalls Gold – wie Spielmenü und Dialoge. Auch Questtexte, Bücher und Briefe tragen Gold statt deiner Klasse.

### Technisch

- Talente, **gemessen** (6.8.0.3, `/wcui fenster`): „Bäume keine gefunden“ – der Forever-Client nennt die Bäume über `GetTalentTabInfo` nicht. `TL.Names()` fragt jetzt `GetTalentTabInfo`, `GetSpecializationInfo` und, für die eigene Klasse, `data/specs.lua` (`WeintCodex.Specs.ForClass`); Suche bis Tiefe 6. Findet sie keinen Namen, nennt der Bericht, was gesucht wurde und woher, und bis zu sechs Schriftzeilen des Fensters – die nächste Messung sagt dann, wie die Bäume dort heißen.
- Talente: Licht und Kante auf `OVERLAY` 6/7 des Talentfensters (über Wolken und Landschaften, unter den Talenten im Kindrahmen), Licht 16 % über 220 px statt `GC.classLight` (7 %) – im Spiel war davon nichts zu sehen.
- Neu `ui/gossip.lua` (`WeintCodex.UIGossip`): `GossipFrame`, `QuestFrame`, `ItemTextFrame` in `S.CALM` (Schein der Klasse aus über `W.HoldGlow`), neutrales Licht und Kante in Gold; **gemessen** `GossipFrame.GreetingPanel.ScrollBox` auf der angehobenen Fläche mit Schatten und Kante in Gold, `.ScrollBar` als Ecke. Questtext und Bücher ungemessen: keine Fläche.
- Testattrappe: `SetDrawLayer` merkt sich die Ebene. `load_test.lua`: Talente ohne `GetTalentTabInfo` (Namen aus `data/specs.lua`, fremde Klasse: Bericht mit Hinweis), Licht/Kante auf `OVERLAY`; Gespräche in Gold, Fläche, kein Schein, kein Müll.

## [6.8.0.3] – 2026-09-29

**Die Talente passen zum Zauberbuch.** Statt des großen Scheins in deiner Klassenfarbe fällt ein Hauch Licht in deiner Klasse von oben, oben liegt eine feine Kante in deiner Klasse, und die Namen der Bäume – etwa Waffen, Furor, Schutz – tragen Raute und Linie wie die Überschriften im Zauberbuch.

**Die Animation bleibt.** Wolken, Funken und die Landschaften hinter den Bäumen sind unverändert, ebenso die Talente mit ihren farbigen Rahmen, die Punkte je Baum und „Änderungen anwenden“.

### Technisch

- Neu `ui/talents.lua` (`WeintCodex.UITalents`): `PlayerSpellsFrame.TalentsFrame` in `S.CHARACTER_INFO`, in `W.HOSTED.PlayerSpellsFrame` neben dem Zauberbuch. Licht in der Klassenfarbe (`GC.classLight`, 180 px) und Kante (50 %) **auf** dem Talentfenster (`BORDER`/`ARTWORK` 7 – darunter läge es hinter den Landschaften); Schein der Klasse aus, solange die Talente offen sind (`GlowOff`). Namen der Bäume: Schriftzeilen, deren Text ein Name aus `GetTalentTabInfo` ist (beide Fassungen: `name, …` und `id, name, …`), gesucht bis alle da sind, höchstens 30 Durchläufe; Raute und Linie (140 px, nur links verankert) am Rahmen der Zeile.
- Animation (`talents-animations-*`) und Landschaften (`talent-background-*`) unberührt.
- `load_test.lua`: Talente wie gemessen – Licht und Kante in der Klassenfarbe auf dem Talentfenster, drei Namen gefunden (kein Rang eines Talents), Animation unberührt, Suche endet, Schein zurück bei geschlossenen Talenten.

## [6.8.0.2] – 2026-09-29

**Die Sammlung in der ruhigen Oberfläche.** Kein Schein in deiner Klassenfarbe mehr oben im Fenster; die Vorlagen liegen auf einer Fläche mit weichem Schatten und feiner Kante in Gold, gewählte Reiter tragen Gold – wie Suche nach Gruppe, Gilde und Karte. Plätze, Klassenauswahl, Suche, Filter und Blättern bleiben, wie das Spiel sie zeigt.

### Technisch

- `ui/lfg.lua` heißt jetzt `ui/calm.lua` (`WeintCodex.UICalm`): „Fenster in Gold mit Innenflächen“, allgemein – Suche nach Gruppe und neu `CollectionsJournal` (gemessen: Vorlagen in `WardrobeCollectionFrame.ItemsCollectionFrame`, seit 6.6.3.3 Innenfläche). Bericht je Fenster („Sammlung (Stil ruhig): …“).
- `SkinTabSystems`/`SkinTab`: der gewählte Reiter eines Reitersystems trägt den Akzent seines Fensters (Gold in einem Fenster in Gold) statt immer die Klassenfarbe – wie die Seitenreiter seit 6.7.5.0.
- `load_test.lua`: Sammlung wie gemessen (Innenfläche mit Kante, kein Schein, Bericht), Reiter oben in Gold.

## [6.8.0.1] – 2026-09-29

**„Gruppen durchsuchen“ und „Spielersuche“ ohne Stein.** Der graue Stein, der Marmor und die goldenen Linien über und unter der Liste sind weg; beide Reiter liegen auf derselben ruhigen Fläche mit weichem Schatten und feiner Kante in Gold wie der erste Reiter. Texte, Filter, Suche und Knöpfe bleiben, wie das Spiel sie zeigt.

### Technisch

- Gemessen (`/wcui fenster` auf beiden Reitern): `LFGBrowseFrame` und `LFGWhoListFrame` tragen Marmor (Bild 374155), `groupfinder-Stat-StoneBG` und zwei `groupfinder-ScrollLine`; der Bericht nannte auf der Spielersuche „0 Innenflächen“. Beide stehen jetzt in `W.OWN_BG_PATHS` (eigene Bilder weg, Innenfläche wie die Sammlung) – damit findet `ui/lfg.lua` sie über `W.Insets` und gibt Schatten und Kante in Gold. Die beiden Atlanten zusätzlich in `W.HIDE_ATLAS`.
- `load_test.lua`: beide Reiter wie gemessen – Bilder weg, Texte bleiben, Innenfläche mit Kante.

## [6.8.0.0] – 2026-09-29

**„Suche nach Gruppe“ in der ruhigen Oberfläche.** Kein Schein in deiner Klassenfarbe mehr oben im Fenster, sondern ein Hauch neutrales Licht; die Flächen im Fenster tragen einen weichen Schatten und oben eine feine Kante in Gold, der gewählte Seitenreiter ebenfalls Gold – wie Spielmenü, Gilde und Karte.

**Rollen und Hinweise unverändert.** Rollensymbole, die Fahne für neue Spieler, die Auswahl der Rolle, Texte und Knöpfe bleiben, wie das Spiel sie zeigt.

### Technisch

- Neu `ui/lfg.lua` (`WeintCodex.UILFG`): `LFGParentFrame` (gemessen) und `PVEFrame` (Quelltext des Spiels) in `S.CALM`, in `W.HOSTED`. Schein der Klasse aus (`W.HoldGlow`), neutrales Licht (120 px). Jede Innenfläche des Fensters (`W.Insets`, von `W.SkinInsets` seit 6.6.2.2 gestaltet; nur die, die unter dem Fenster hängen) bekommt Schatten und Kante in Gold, aus mit ihr – gefunden ohne Namen, die Messung zeigte keinen.
- Version 6.8.0.0 statt 6.7.10.0: ob irgendwo Fassungen als Text verglichen werden („6.7.10.0“ < „6.7.9.0“), ist ungeprüft.
- `load_test.lua`: Innenfläche mit Kante und Schatten, die eines anderen Fensters nicht, aus mit ihr, kein Schein, Gold.

## [6.7.9.0] – 2026-09-29

**Das Spielmenü in der ruhigen Oberfläche.** Statt des Scheins in deiner Klassenfarbe ein Hauch Licht von oben und eine feine Kante in Gold; unter „Spielmenü“ eine Linie mit Raute, und zwischen den Gruppen – Optionen, Addons bis Makros, Ausloggen und Spiel verlassen, Zurück zum Spiel – je eine zarte Trennlinie.

**Dialoge wie „20 Sekunden bis zum Verlassen“ passen dazu.** Kein Schein in der Klassenfarbe mehr über dem ganzen Dialog, sondern dasselbe ruhige Licht und dieselbe Kante in Gold. Texte, Knöpfe und was sie tun bleiben unverändert.

**Karte & Questlog im selben Stil.** Der Questlog liegt auf einer ruhigen, leicht angehobenen Fläche mit feiner Kante in Gold; Zonen wie „Die Todesminen“ stehen links als Abschnitte mit Raute und Linie, wie im Ruf. Der weiche Rand um die Karte bleibt genau so, wie er ist, und die Farben der Quests zeigen weiter ihre Schwierigkeit.

### Technisch

- Neu `ui/gamemenu.lua` (`WeintCodex.UIGameMenu`): `GameMenuFrame` in `S.CALM`, in `W.HOSTED`. Neutrales Licht (110 px), Kante oben in Gold, Linie mit Raute unter dem Titel (`.Header.Text`, sonst oberste Zeile des Kopfes), Haarlinie in jeder Lücke > 6 px zwischen sichtbaren Knöpfen – je Durchlauf an deren Lage gemessen, ohne Anlage, höchstens sechs. Schein der Klasse aus (`W.HoldGlow`). Nichts bewegt.
- `W.SkinPopup` (`StaticPopup1..4`): statt des Scheins in der Klassenfarbe neutrales Licht (60 px) und Kante in Gold, Stil `S.CALM`.
- `load_test.lua`: Menü mit drei Gruppen (Linien in den Lücken, eine weniger ohne Knopf), Dialog ohne Klassenfarbe.
- Neu `ui/questlog.lua` (`WeintCodex.UIQuestLog`): `WorldMapFrame` in `S.CALM`; `QuestScrollFrame` auf der angehobenen Fläche (Schatten klein, 8 px – links liegt die Karte), Kante in Gold, aus mit der Seitenleiste. `W.SkinMap` gestaltet die Kopfzeilen mit dem Stil des Fensters (Zonen als Abschnitte wie im Ruf); `W.Inner` ruft für die Karte `W.HOSTED.WorldMapFrame` und `W.HoldGlow`. Die Karte selbst (weicher Rand, `W.SoftMap`) wird nicht berührt.
- `load_test.lua`: Karte & Questlog – Zone als Abschnitt in Gold, Fläche an der Karte (nicht auf ihr), weicher Rand unverändert, nichts Neues auf der Karte.

## [6.7.8.0] – 2026-09-29

**Ein bisschen Klassenfarbe im Zauberbuch.** Von oben fällt ein Hauch Licht in deiner Klassenfarbe, die Fläche mit deinen Zaubern trägt oben eine feine Kante in deiner Klasse – wie die Karten in Ruf und Fertigkeiten. Nicht mehr der große Schein über der halben Seite.

**Die Linie hinter „Allgemein“ ist da.** Hinter Überschriften im Zauberbuch und hinter Schmiedekunst und Bergbau in der Berufsübersicht fehlte die feine Linie nach der Raute – sie war falsch befestigt und wurde nicht gezeichnet.

**Gilde & Communitys in der ruhigen Oberfläche.** Liste, Chat und Mitglieder liegen auf eigenen, leicht angehobenen Flächen mit weichem Schatten und feiner Kante in Gold; dezente Randabdunklung und ein Hauch Licht. Die Gilde gehört nicht zu deiner Klasse – deshalb Gold statt Klassenfarbe, auch am gewählten Eintrag links und am Seitenreiter, und kein Schein in der Klassenfarbe mehr.

**Namen und Farben bleiben.** Chat, Mitgliederliste, Wappen, Kronen und „online“ zeigen alles, wie das Spiel es zeigt; die Mitgliederliste behält innen ihren gewohnten Grund.

### Technisch

- `ui/spellbook.lua`: Licht von oben in der Klassenfarbe (`GC.classLight`, 7 %, 180 px statt neutral 3,5 %/140 px), Kante über der Fläche in der Klassenfarbe (50 %) statt weiß.
- `ui/spellbook.lua`, `ui/profbook.lua`: die Linie hinter einer Überschrift war links an der Raute und rechts an `"RIGHT"` der Seite bzw. Karte verankert – das ist deren **halbe Höhe**, nicht die Höhe der Zeile; im Spiel wurde sie nicht gezeichnet (Screenshot: nur die Raute). Jetzt nur links verankert, Breite gerechnet (Rand minus Einzug minus Text), neu bei geänderter Lage.
- `load_test.lua`: Breite der Linie, nur ein Anker (links), Licht und Kante in der Klassenfarbe.
- Neu `ui/community.lua` (`WeintCodex.UICommunity`): `CommunitiesFrame` in `S.CALM` (Gold), in `W.HOSTED`. Vignette und neutrales Licht; je Spalte (Liste `CommunitiesFrameCommunitiesList`, Chat `.Chat` samt `.ChatEditBox`, `.MemberList`) die angehobene Fläche mit Schatten und Kante in Gold, sichtbar nur mit ihrer Spalte. Schein der Klasse aus (`W.HoldGlow`, Fenster in Gold).
- `W.NavEntry` (Einträge links): der gewählte trägt den Akzent des Bereichs (Gilde: Gold) statt immer die Klassenfarbe.
- `load_test.lua`: Gilde wie gemessen – Gold, drei Spalten, Spalte zu = Fläche weg, Eintrag in Gold, kein Schein.

## [6.7.7.0] – 2026-09-29

**Das Zauberbuch in der ruhigen Oberfläche.** Statt des großen Scheins in deiner Klassenfarbe über der halben Seite liegen deine Zauber auf derselben ruhigen, leicht angehobenen Fläche wie Ruf und Fertigkeiten, mit dezenter Randabdunklung und einem Hauch Licht. Überschriften wie „Allgemein“ tragen Raute und Linie in deiner Klassenfarbe.

**Zauber unverändert.** Symbole, Namen, „Passiv“, der Schein an Zaubern, die noch auf keiner Leiste liegen, Reiter, Suche und Blättern bleiben, wie das Spiel sie zeigt. Die Talente behalten ihr Aussehen.

**Im Berufsfenster kein Schein in der Klassenfarbe mehr.** Es trägt nur noch sein Gold.

### Technisch

- Neu `ui/spellbook.lua` (`WeintCodex.UISpellBook`): `PlayerSpellsFrame.SpellBookFrame` (gemessen), in `W.HOSTED.PlayerSpellsFrame`, Stil `S.CHARACTER_INFO` nur für das Zauberbuch (nicht die Talente). Fläche unter `PagedSpellsFrame`, Vignette und neutrales Licht, Überschrift = Eintrag in `View1`/`View2` ohne `.Button` → Raute und Linie hinter dem Text (Schrift und Lage bleiben).
- `ui/windows.lua`: `W.HoldGlow` – der Schein der Klasse (`W.AddGlow`) ist in Fenstern in Gold (`S.CALM`) immer aus, sonst aus, solange ein gestalteter Teil es will (`GlowOff`, Zauberbuch); versteckt und je Durchlauf gehalten. Behebt die Klassenfarbe im Berufsfenster seit 6.7.5.0.
- `load_test.lua`: Zauberbuch wie gemessen, Schein im Zauberbuch aus und bei den Talenten zurück, im Berufsfenster nie.

## [6.7.6.0] – 2026-09-29

**Die Berufsübersicht passt zur Rezeptseite.** Jeder Beruf liegt auf einer ruhigen, leicht angehobenen Karte mit weichem Schatten statt der braunen Fläche; der Name des Berufs ist die Überschrift der Karte, mit Raute und Linie in Gold. Die Bilder hinter den Nebenberufen sind weg – hinter Text steht nichts mehr.

**Fortschrittsbalken mit Tiefe, Farbe unverändert.** Wie bei den Fertigkeiten: Schatten und Lichtkante an der Füllung; Farbe, Glanz und Werte wie „Kochkunst 8/75“ bleiben, wie das Spiel sie zeigt. Symbole, Rang, Zauber und der Knopf zum Verlernen sind unverändert.

### Technisch

- Neu `ui/profbook.lua` (`WeintCodex.UIProfessionBook`): Übersicht des Berufsfensters (`BookPage.ProfessionsContentFrame`, gemessen), in `W.HOSTED.ProfessionsFrame` neben der Rezeptseite. Je Karte (`PrimaryProfession1/2`, `SecondaryProfession1..3`): Fläche des Registers, Titel (oberste Zeile) als Abschnitt – links mit Raute und Linie, mittig mit Linie darunter –, `S.BarFinish` am `.StatusBar`, Rahmen der Karte (`NineSlice`/`Border`) weg.
- `ui/windows.lua`: `Profession-overview-Card` und `Profession-overview-card-generic-*` ausgeblendet statt gedämpft (standen hinter Text); `W.TONE_ATLAS` nur noch der Dungeonbrowser.
- `load_test.lua`: Übersicht wie gemessen, Gold statt Klassenfarbe, nichts bewegt.

## [6.7.5.0] – 2026-09-29

**Die Rezepte deiner Berufe im neuen Stil.** Die Rezeptliste liegt wie Ruf und Fertigkeiten auf einer ruhigen, leicht angehobenen Fläche, Kategorien wie „Alltägliche Mahlzeiten“ stehen als eigene Abschnitte mit Raute und Linie, Rezepte sind fein voneinander abgesetzt, das gewählte trägt einen schmalen Streifen. Rechts ist das Rezept eine Karte: Name oben größer in seiner Farbe, Beschreibung, darunter abgesetzt Reagenzien und was es braucht.

**Berufe tragen Gold statt deiner Klassenfarbe.** Sie gehören nicht zu deiner Klasse – deshalb ein ruhiges Gold für Abschnitte, Linien und den gewählten Seitenreiter. Das große Bild hinter dem Rezept und die Hintergründe der Seite sind weg, hinter Text steht nichts mehr. Rangbalken, Symbole, Reagenzien und Knöpfe bleiben, wie das Spiel sie zeigt.

### Technisch

- Neu `ui/professions.lua` (`WeintCodex.UIProfessions`): `ProfessionsFrame.CraftingPage` als Register, gemessen (`/wcui fenster` auf der Kochkunst): Liste `RecipeList.ScrollBox`, Zeilen mit `Professions_Recipe_Hover/_Active`, Rezept `SchematicForm`. Stil `S.CALM` für das ganze Berufsfenster – das erste Fenster in Gold.
- `ui/register.lua`: `host` (Register außerhalb des Charakterfensters, über `W.HOSTED` in `W.Inner` und `/wcui fenster`), Pfade in `listKeys`/`scrollBarKeys`, `highlightAtlas`, `titleColor = false`.
- `ui/style.lua`: `S.CALM` mit Band und 14 pt wie `S.CHARACTER_INFO` – nur der Akzent unterscheidet sich.
- `ui/windows.lua`: der gewählte Seitenreiter trägt den Akzent seines Fensters (Gold in den Berufen); ausgeblendet `Profession-Background-Template*`, `Professions-background-summarylist`, `Profession-background-card-*`.

## [6.7.4.0] – 2026-09-29

**Die Statistiken im neuen Stil.** Die lange Liste liegt wie Ruf, Fertigkeiten und Abzeichen auf einer ruhigen, leicht angehobenen Fläche; „Charakter“ steht als Abschnitt mit Raute und Linie in deiner Klassenfarbe links, wo das Spiel ihn hinsetzt, die Einträge sind fein voneinander abgesetzt und leuchten unter der Maus in deiner Klasse auf. Werte, Gruppen wie „Vermögen“ und ihre Knöpfe zum Auf- und Zuklappen bleiben, wie das Spiel sie zeigt.

### Technisch

- Neu `ui/statistics.lua` (`WeintCodex.UIStatistics`): `StatisticsFrame` als viertes Register, gemessen (`/wcui fenster`): Zeilen unter `ScrollBox.ScrollTarget` mit `.Content.BackgroundHighlight` wie im Ruf, Gruppen mit `.ToggleCollapseButton`.
- `ui/register.lua`: `listOnly` – Register ohne Detailansicht (keine Suche, keine Auswahl, Bericht „nur die Liste“).
- `load_test.lua`: Statistiken wie gemessen.

## [6.7.3.0] – 2026-09-29

**Die Abzeichen im neuen Stil.** Deine Währungen liegen wie Ruf und Fertigkeiten auf einer ruhigen, leicht angehobenen Fläche; Gruppen stehen als eigene Abschnitte mit Raute und Linie in deiner Klassenfarbe, die Einträge sind fein voneinander abgesetzt, die gewählte Währung trägt einen schmalen Streifen. Symbol, Name und Anzahl bleiben, wie das Spiel sie zeigt.

**Die Detailansicht der Abzeichen ist eine Karte.** Name oben, darunter die Beschreibung, was folgt in einem eigenen, abgesetzten Bereich; die Karte endet unter ihrem Inhalt. Ist noch keine Währung gewählt, bleibt es bei der ruhigen Fläche mit dem Hinweis des Spiels.

### Technisch

- Neu `ui/currency.lua` (`WeintCodex.UICurrency`): `TokenFrame` als drittes Register. Gemessen nur der Leerzustand (Liste leer, Hinweis rechts); Liste, Zeilen und Detailansicht über mehrere Schlüssel, dann Suche.
- `ui/register.lua`, allgemein: **Leerzustand** – zeigt die Detailansicht nur eine Schriftzeile (Hinweis), werden Titel und Beschreibung noch nicht bestimmt (sonst wäre der Hinweis für immer Titel in 16 pt); `listKeys`; Beschreibung und Titel nur aus sichtbaren Zeilen; gefundene Detailansicht nur gemerkt, solange sichtbar; `R.Options` legt ohne Häkchen keine Tabelle mehr an (traf auch die Fertigkeiten: eine leere Tabelle je Durchlauf).
- `load_test.lua`: Abzeichen leer und mit Währung, mit Fallen (Hinweis über dem Titel und länger als die Beschreibung).

## [6.7.2.2] – 2026-09-29

**Das PvP-Fenster ist jetzt wirklich im neuen Stil.** Bisher erkannte WeintCodex den Reiter „Spieler gegen Spieler“ nicht und ließ ihn, wie er war. Jetzt steht dein Wappen als Mittelpunkt vor einem weichen dunklen Hof, Rang, Medaillon und Rangpunkte liegen gemeinsam auf einer ruhigen, leicht angehobenen Fläche.

**Rang und Belohnung rechts als Karte wie bei Ruf und Fertigkeiten.** Der Rang oben größer, darunter eine feine Linie und die Beschreibung; „Nächste Belohnungen auf Rang …“ steht als Abschnitt mit Raute und Linie in deiner Klassenfarbe, die Belohnung auf einer eigenen, leicht vertieften Fläche. Farben und Texte des Spiels bleiben unverändert.

### Technisch

- `ui/pvp.lua` auf den gemessenen Aufbau gestellt (`/wcui fenster` nach 6.7.2.0): Fenster `PVPRankFrame` (fehlte – 6.7.2.0 griff im Spiel nicht), Detailansicht `.DetailFrame`, Rangsymbol über den Atlas `UI-Character-Info-Honor-Icon…` (das größte Bild ist der Schein des Medaillons), Medaillon = Rahmen des Symbols im Fenster (in den Rangbereich), Rang nur eine Zeile mit Wort (die „0“ im Ring ist die nächste Belohnungsstufe), Belohnung auch als Rahmen ohne Knopf. Ist die Überschrift eine Kopfzeile des Spiels, gestaltet sie `W.ListHeader` wie bei den Fertigkeiten; dann kein zweites Ornament.
- `W.Resolve` ohne `gmatch`: legte in jedem Durchlauf eine Closure an, sobald ein Fenster über einen Pfad gesucht wurde (PvP, Fertigkeiten).
- `load_test.lua`: der gemessene Aufbau als zweiter PvP-Fall mit den drei Fallen (Schein, „0“, Rahmen statt Knopf); Medaillon außerhalb des Fensters.

## [6.7.2.1] – 2026-09-29

**Die Detailansicht im Ruf ist gegliedert wie die Fertigkeiten.** Fraktionsname, Rufstufe und Rufbalken bilden gemeinsam den Kopf der Karte, die feine Linie in deiner Klassenfarbe steht jetzt unter dem Balken, darunter beginnt die Beschreibung. Die Farben der Rufstufen bleiben, wie das Spiel sie zeigt.

**Die Karte im Ruf endet immer unter ihrem Inhalt.** Auch wenn „Im Krieg“, „Inaktiv“ und „Als Erfahrungsleiste anzeigen“ an ihrem gewohnten Platz bleiben, reicht die Fläche nur bis knapp unter die Optionen.

### Technisch

- `ui/reputation.lua`: `barLine = "below"` und `compact = true` – dieselben Einstellungen des Registers wie `ui/skills.lua`. Kein neuer Baustein, keine Änderung an `ui/register.lua` oder `ui/style.lua`. Ruf behält als Eigenheit nur das Codex-Zeichen und das Rücken der Häkchen.
- `load_test.lua`: Linie unter dem Balken (−89), Karte endet unter den Häkchen – gerückt (−252) und ungerückt (−362).

## [6.7.2.0] – 2026-09-29

**Das PvP-Fenster ist ein PvP-Profil.** Dein Rangsymbol steht als Mittelpunkt vor einem weichen dunklen Hof mit einem Hauch Licht; Symbol, Rang, Rangpunkte und Fortschritt liegen gemeinsam auf einer ruhigen, leicht angehobenen Fläche unter einer feinen Linie mit Raute. Die Rangpunkte sind etwas größer, ihre Farbe bleibt, wie das Spiel sie zeigt.

**Rang und Belohnung rechts als Karte.** Der Rang oben groß in seiner Farbe, darunter eine feine Linie und die Beschreibung; vor „Nächste Belohnungen“ eine Linie mit Raute, die Belohnung – Symbol, Name in ihrer Qualitätsfarbe, Beschreibung – auf einer eigenen, leicht vertieften Fläche. Die Karte endet unter ihrem Inhalt.

**Etwas mehr Atmosphäre im PvP.** Eine kräftigere Randabdunklung und unten am Rand zwei kaum sichtbare, entfernte Fackeln – kein Bild, nichts hinter Text.

### Technisch

- Neu `ui/pvp.lua` (`WeintCodex.UIPvP`): PvP-Reiter als Profil. Ungemessen – alles über Lage und Form gefunden (Detailansicht = Kind mit dem längsten Text, Rangsymbol = größtes etwa quadratisches Bild außerhalb, Rangpunkte = „Zahl / Zahl“, Rang = Zeile nächst dem Symbol, Belohnung = Knopf mit Symbol, Überschrift = Zeile direkt darüber). Nichts bewegt, keine Farbe des Spiels überschrieben; `/wcui fenster` nennt, was gefunden wurde.
- `ui/style.lua`, generisch: `S.Stage`/`S.FitStage` (Mittelpunkt), `S.Ornament`/`S.PlaceOrnament` (Linie mit Raute), `S.PlaceRect` (Fläche nach Zahlen), `S.Title(fs, size, false)` behält die Farbe des Spiels. `core/ui.lua`: `stageShade`, `stageLight`, `torchGlow`.
- `W.TABS` in `ui/windows.lua`: gestaltete Reiter des Charakterfensters tragen sich selbst ein (Register und PvP); `RG.FindBar`/`RG.BarFill` und weitere Werkzeuge aus dem Register herausgelöst.

## [6.7.1.0] – 2026-09-29

**Die Fertigkeiten im neuen Stil.** Berufe, Sekundäre Fertigkeiten und Waffenfertigkeiten stehen als eigene Abschnitte mit Raute und Linie in deiner Klassenfarbe, die Einträge sind fein voneinander abgesetzt, die gewählte Fertigkeit trägt einen schmalen Streifen in deiner Klasse. Die Liste liegt auf einer ruhigen, leicht angehobenen Fläche wie im Ruf.

**Fortschrittsbalken mit Tiefe, Farbe unverändert.** Dunklere Bahn, Schatten und Lichtkante an der Füllung – die Farbe und die Werte wie „32 / 75“ bleiben genau so, wie das Spiel sie zeigt.

**Die Detailansicht der Fertigkeiten ist eine Karte.** Name und Fortschritt oben, darunter eine feine Linie, dann die Beschreibung; was darunter folgt, steht in einem eigenen, abgesetzten Bereich, und die Karte endet unter ihrem Inhalt.

### Technisch

- Neuer Baustein `ui/register.lua` (`WeintCodex.UIRegister.New(cfg)`): Liste des Spiels + Detailkarte, entstanden aus dem Ruf. `ui/reputation.lua` ist jetzt ein Einstellungssatz davon (Verhalten und Test unverändert), `ui/skills.lua` der zweite. `W.Inner` und `/wcui fenster` bedienen alle Register (`UIRegister.all`).
- Fenster tragen ihren Stil selbst in `S.SCOPES` ein; `S.Register` löst auch Pfade auf (`CharacterFrame.SkillsFrame`). `ui/style.lua` kennt keinen Fensternamen mehr.
- Neu im Register (allgemein, per Einstellung): Detailansicht per Suche (`detailSearch`), Titel als oberste Schriftzeile (`titleTop`), Titel im Balken bleibt unverändert, Linie unter dem Balken (`barLine = "below"`), abgesetzter Bereich für das, was unter der Beschreibung folgt (`tail`, nichts wird bewegt), Karte endet unter dem Inhalt (`compact`), Zeilenbalken auch ohne bekannten Schlüssel.
- `SkillsFrame` in `W.PANELS`. Kein Codex-Zeichen bei den Fertigkeiten: kein passendes Motiv unter den Grafiken, keines erzwungen.

## [6.7.0.3] – 2026-09-29

**Die Detailansicht im Ruf ist jetzt eine kompakte Karte.** Name, Rufstufe, Fortschritt und Beschreibung stehen oben; „Im Krieg“, „Inaktiv“ und „Als Erfahrungsleiste anzeigen“ rücken direkt unter die Beschreibung in ihren eigenen, abgesetzten Bereich, und die Karte endet kurz darunter – kein leerer schwarzer Raum mehr bis zum unteren Rand. Ist eine Beschreibung lang, bleiben die Optionen an ihrem gewohnten Platz; sie funktionieren unverändert.

### Technisch

- `ui/reputation.lua`, „Die Karte“: die Häkchen der Detailansicht rücken per `SetPoint` gemeinsam unter den Text der Beschreibung (`RP.DetailDescription`: Schlüssel oder längster Text; Ende = Oberkante − `GetStringHeight`), nur nach oben, nie tiefer als das Spiel sie setzt, mit den Abständen des Spiels (`RP.Options` misst einmal vor jeder Bewegung). Nicht gerückt, wenn eine Beschriftung nicht am Häkchen hängt oder ein weiterer Knopf sichtbar ist (`d.why`). Schiebt das Spiel sie zurück, rückt der nächste Durchlauf sie wieder hin.
- Fläche und Schatten der Karte enden unter den Optionen (`RP.PlaceCard`); die Beschreibungsfläche aus 6.7.0.2 ist weg (im Spiel nicht zu sehen).
- `/wcui fenster`: „Ruf, Karte: …“ und „Ruf, Optionen: um N px nach oben gerückt / nicht gerückt (Grund)“.

## [6.7.0.2] – 2026-09-29

**Die Detailansicht im Ruf ist eine Codex-Tafel.** Der Fraktionsname steht größer als Hauptinformation, darunter die Rufstufe. Eine feine Linie in deiner Klassenfarbe trennt sie vom Rufbalken, der mit weichem Schatten deutlicher hervortritt. Die Beschreibung liegt auf einer eigenen, leicht vertieften Fläche; „Im Krieg“, „Inaktiv“ und „Als Erfahrungsleiste anzeigen“ stehen unter einer Linie mit Raute in einem eigenen, ruhigen Optionsbereich.

**Gruppen im Ruf sind eigene Abschnitte.** Jede Gruppe beginnt mit einer feinen Linie und einem Hauch Licht von links; die Überschrift ist etwas größer. Zwischen den Fraktionen liegen zarte Trennlinien, die Einrückung des Spiels bleibt.

**Die gewählte Fraktion leuchtet dezenter, aber klar.** Schmaler Streifen und ein kurzer Schein in deiner Klassenfarbe, die Zeile eine Spur heller – kein farbiger Block mehr. Die Farben der Rufstufen (Neutral gelb, Freundlich grün …) bleiben, wie das Spiel sie zeigt.

**Mehr Tiefe im Ruf.** Liste und Detailansicht liegen auf unterschiedlich dichten Flächen mit weichem Schatten; unten rechts in der Liste liegt, kaum sichtbar, ein Astrolab als Zeichen des Codex.

### Technisch

- `ui/style.lua`: `S.Band` (Kopfzeile als Sektion), `S.Hairline`, `S.Under`, `S.Shadow`, `S.PlaceBand`; `S.PlaceTop` mit Höhe und Kante; Auswahl mit `lift` und schmalem Schein (`S.SELECT_SPREAD`). `S.CHARACTER_INFO` mit `band`/`headerSize`.
- `core/ui.lua`: `surfaceDetail`, `surfaceSunken`, `shadowSoft`, `sectionBand`, `hairline`, `selectLift`, `codexSigil` – alles neutral, keine Farbe.
- `ui/reputation.lua`: Tafel der Detailansicht (`RP.DetailBar`, `RP.OptionTop`, `RP.DetailLayout`): Grenzen nach Oberkante des Balkens und des obersten Häkchens, neu gelegt nur bei Änderung; kein Rahmen des Spiels wird verschoben. Hervorhebung des Spiels 30 % statt 55 %.
- `media/ui/sigil.tga` (256×256, erzeugt von `make_ui_media.py`): eigenes Astrolab.
- Nicht umgesetzt: echter Abstand zwischen Gruppen – dafür müsste die Liste des Spiels anders angeordnet werden.

## [6.7.0.1] – 2026-09-29

**Der Ruf trägt deine Klassenfarbe.** Er gehört zum Charakterfenster – Rauten und Linien der Gruppen, die gewählte Fraktion und die Zeile unter der Maus stehen jetzt in deiner Klasse statt in Gold. Rot beim Krieger, Grün beim Jäger, Weiß beim Priester.

**Mehr Tiefe statt Schwarz.** Liste und Detailansicht liegen auf einer leicht helleren, weich auslaufenden Fläche mit einer feinen Lichtkante oben; darum herum sehr dunkles Anthrazit, eine dezente Randabdunklung und neutrales Licht von oben. Keine harten schwarzen Kästen mehr nebeneinander.

**Die Detailansicht gehört zur selben Oberfläche.** Kein eigener schwarzer Kasten mehr: dieselbe Fläche wie die Liste, oben eine feine Kante in deiner Klassenfarbe.

**Rufbalken mit Tiefe, jetzt wirklich.** Schatten und Lichtkante an der Füllung, eine weichere Kante um die Bahn – Farbe und Text der Rufstufe bleiben, wie das Spiel sie zeigt.

### Technisch

- Neuer Stil `S.CHARACTER_INFO` (Klassenfarbe, Kopfzeilen als Listenzeile) für die Informations-Reiter des Charakterfensters; `S.SCOPES.ReputationFrame` nutzt ihn. `S.CALM` (Gold) bleibt für Fenster außerhalb des Charakters, zurzeit in keinem Gebrauch.
- Flächen: `GameColors.surfaceRaised` (heller als die Basis) statt `panelWell` (dunkler), `atmosLight` (neutral), `barTrack` dunkler, Rand der Balken weich (`barEdge`).
- Balken gemessen: `Content.ReputationBar` ist in diesem Client kein Statusbalken, die Füllung ist das Bild `common-stat-bar-white` – 6.7.0.0 fand deshalb 0 Balken. `RP.BarFill`, `S.BarFinish(bar, fill)`.
- Hervorhebung des Spiels (`Content.BackgroundHighlight`, `charactercreate-customize-dropdown-linemouseover-*`) entsättigt und in der Klassenfarbe getönt (`S.Tint`); eigene Mausfläche nur ohne sie.
- Detailansicht im Fenster: `RP.Surface` statt Tafel, Kante oben in der Klassenfarbe (`S.PlaceTop`) statt Trennlinie unter dem Titel.

## [6.7.0.0] – 2026-09-29

**Der Ruf im neuen Stil der Fenster.** Dunkle, ruhige Fläche wie im Charakterfenster, die Liste liegt auf einem weich auslaufenden dunklen Grund, oben ein Hauch warmes Gold. Gruppen tragen eine Raute und eine feine goldene Linie und bleiben so eingerückt wie im Spiel – Gruppen in Gruppen sind wieder als solche zu erkennen.

**Die gewählte Fraktion ist auf einen Blick zu sehen.** Links ein goldener Strich, dahinter ein Hauch Gold – es ist die, die rechts in der Detailansicht steht. Unter der Maus wird jede Zeile heller.

**Rufbalken mit mehr Tiefe.** Dunklere Bahn, Schatten und Lichtkante an der Füllung; Farbe und Text der Rufstufe bleiben, wie das Spiel sie zeigt.

**Detailansicht als eigene dunkle Tafel.** Statt des Dialograhmens, mit größerem Fraktionsnamen und einer goldenen Trennlinie darunter. Beschreibung, Häkchen und Knöpfe bleiben unverändert.

### Technisch

- Neue Stil-Schicht `ui/style.lua` (`WeintCodex.UIStyle`): Akzente, Stile je Bereich (`S.SCOPES`), Verlauf, Raute, Trennlinie, weiche Fläche, Vignette, Licht von oben, Tafel, Maus, Auswahl, Balken-Veredelung, Schrift. `W.Diamond`, `W.Fade`, `W.own` und `UICharacter.Gradient` sind jetzt diese Bausteine.
- Zweiter Akzent `GameColors.frameAccent` (gedämpftes Gold) für Fenster, die nicht der Klasse gehören; nie in derselben Fläche wie die Klassenfarbe, nicht von `SetAccent` umgerechnet.
- `W.HideByAtlas` reicht den Stil eines Rahmens an alles darunter weiter; im Stil `S.CALM` werden Kopfzeilen `W.ListHeader` (Text bleibt stehen) und Balkenbahnen `barTrack`.
- `ui/reputation.lua` (`WeintCodex.UIReputation`): Atmosphäre, Zeilen, Auswahl, Detailansicht, Bericht in `/wcui fenster`. Charakter, Fertigkeiten und alle anderen Fenster bleiben unverändert.

## [6.6.4.5] – 2026-09-29

**Alle Klassen haben jetzt ihre Szene im Charakterfenster.** Krieger stehen in einer Waffenkammer mit Thron und Esse, Druiden in einem Hain mit Geweihtor, Magier in einer arkanen Halle unter einer Armillarsphäre, Schurken in einem nächtlichen Versteck mit Laternen, Hexenmeister vor einem grünen Portal, Paladine in einer Lichthalle vor dem Altar, Schamanen in einem Steinkreis unter dem Sturm. Jede Figur nimmt das Licht ihrer Szene an; Aufbau, Werte und deine Klassenfarbe als Akzent bleiben dieselben.

## [6.6.4.4] – 2026-09-29

**Jäger bekommen ihre eigene Szene im Charakterfenster.** Hinter deiner Figur steht ein Jägerlager im Wald – Tor mit Hirschbanner, zwei Wölfe, Wasserfall und Fackeln –, weich auslaufend wie beim Priester. Die Figur nimmt das Licht der Szene an: warme Sonne, ein Hauch Grün vom Laub, Schatten und Dunst am Boden. Aufbau und Werte bleiben dieselben; dein Grün erscheint nur in Linien, Rauten, belegten Plätzen und unter der Maus.

## [6.6.4.3] – 2026-09-29

**Die Kopfzeile im Charakterfenster zeigt immer deinen Namen.** Nach einem Wechsel vom Reiter PvP stand dort „SPIELER GEGEN SPIELER“ – sie las den Fenstertitel statt deines Namens.

**Andere Reiter bleiben, wie sie waren.** Beim Wechsel auf Ruf, Währung oder PvP kommen nur die Zeilen zurück, die die Kopfzeile ersetzt hat, und zwar so, wie sie vorher waren.

## [6.6.4.2] – 2026-09-29

**Dein Name steht nur noch einmal im Charakterfenster.** Der kleine Titel des Spiels über dem Fenster ist ausgeblendet, solange die große Kopfzeile zu sehen ist; auf Ruf, Währung usw. steht er wie gewohnt.

**Keine graue Fläche mehr oben rechts.** Der helle Schein oben im Fenster ist aus, und die Werte liegen durchgehend von oben bis unten auf der dunklen Fläche, die weich in die Szene übergeht.

## [6.6.4.1] – 2026-09-29

**Der rechte Bereich des Charakterfensters beginnt mit „Allgemein“.** Die doppelte Zeile mit Stufe und Klasse samt ihrer grauen Fläche ist weg – Name, Klasse und Stufe stehen nur noch einmal oben über der Figur.

**Weicher Übergang statt Kante.** Kein heller Schein mehr oben im Fenster; die Werte liegen auf einer leichteren, dunklen Fläche, und zwischen Figur und Werten verläuft eine breitere dunkle Zone. Deine Klassenfarbe bleibt nur in Linien, Rauten und aktiven Zuständen.

## [6.6.4.0] – 2026-09-29

**Das Charakterfenster ist neu aufgebaut.** Deine Figur steht im Mittelpunkt einer Szene statt vor einem grauen Fenster: sehr dunkle, ruhige Basis, die Szene deiner Klasse läuft zu den Rändern dunkel aus und ist hinter der Figur ruhiger, ein Schatten unter den Füßen und Dunst am Boden stellen sie hinein. Die Werte liegen rechts auf einer dunklen Glasebene über der Szene.

**Name, Klasse und Stufe einmal, oben.** Dein Name steht groß über der Figur, darunter z. B. „PRIESTERIN · STUFE 13“ und eine feine Linie in deiner Klassenfarbe – nicht mehr zusätzlich rechts.

**Deine Klassenfarbe als Akzent, nicht als Anstrich.** Belegte Ausrüstungsplätze tragen einen feinen Rand in deiner Klassenfarbe, unter der Maus voll; leere Plätze bleiben neutral und gedämpft. Die Namen der Werte sind ruhig grau statt gold.

## [6.6.3.6] – 2026-09-29

**Deine Figur steht im Bild statt davor.** Im Charakterfenster nimmt die Figur das Licht des Hintergrunds an: gedämpftes, warmes Umgebungslicht und goldenes Hauptlicht statt neutraler Studiobeleuchtung, dazu ein warmer Schein hinter ihr, ein Schatten unter den Füßen und leichter Dunst am Boden. Nur bei Klassen mit eigenem Bild.

**Die Zeile unter deinem Namen bleibt lesbar.** Klasse und Stufe liegen jetzt über der Figur – vorher konnte eine Waffe auf dem Rücken einen Buchstaben verdecken.

## [6.6.3.5] – 2026-09-29

**Das Charakterfenster bekommt Atmosphäre.** Hinter deiner Figur steht ein eigenes Bild deiner Klasse – für Priester eine Kathedrale mit Lichtkreuz und Kerzen –, das zu den Rändern weich ausläuft. Klassen ohne eigenes Bild behalten den Hintergrund des Spiels; weitere folgen.

**Name, Klasse und Stufe als Kopfzeile.** Dein Name steht größer über dem Fenster, darunter in deiner Klassenfarbe z. B. „PRIESTERIN · STUFE 13“ mit einer Zierlinie – nur auf dem Reiter Charakter.

## [6.6.3.4] – 2026-09-29

**Die Questliste reicht nicht mehr bis zum Boden.** Die Einrichtung gibt ihr jetzt eine Höchsthöhe – von unter der Minikarte bis über den Tooltip unten rechts; was nicht passt, blendet das Spiel aus. Sofort, ohne neue Einrichtung: Bearbeitungsmodus → Zielverfolgung → „Höhe“.

**Dialoge des Spiels im Stil von WeintCodex.** Rückfragen wie „19 Sekunden bis zum Verlassen“, Einladungen oder „Gegenstand zerstören?“ stehen auf der dunklen Kachel mit dem Schein deiner Klassenfarbe statt im Diamantrahmen, die roten Knöpfe sind flach. Was die Dialoge tun, bleibt unberührt.

## [6.6.3.3] – 2026-09-29

**Die Sammlung im Stil von WeintCodex.** Das Fenster der Vorlagen trägt die dunkle Kachel mit dem Schein deiner Klassenfarbe; Metallrahmen, Porträt, Marmor und das Leder mit den Eckverzierungen hinter den Vorlagen sind weg, innen liegt eine ruhige Innenfläche.

**Das Spielmenü (Esc) im Stil von WeintCodex.** Statt Diamantmetall-Rahmen und roten Knöpfen dieselbe dunkle Kachel wie jedes andere Fenster, mit dem Schein deiner Klassenfarbe oben; die Knöpfe sind flach und werden unter der Maus heller.

**Mitgliederliste wieder wie im Spiel.** In Gilde & Communitys trägt die Mitgliederliste wieder ihren eigenen Hintergrund statt der dunkleren Fläche von WeintCodex.

## [6.6.3.2] – 2026-09-28

**Die Karte läuft jetzt wirklich weich aus.** Der Rand war dunkel – neben dem hellen Kopf des Fensters wirkte das wieder wie eine Kante. Jetzt blendet die Karte selbst an allen vier Seiten aus, genau wie das Charakterbild, und geht in den Grund des Fensters samt Schein über. Questmarken bleiben scharf.

## [6.6.3.1] – 2026-09-28

**Die Karte läuft weich in den Rahmen aus.** Wie beim Charakterbild endet die Weltkarte (M) nicht mehr mit harter Kante: an allen vier Seiten geht sie in einem weichen Verlauf in das Fenster über. Die Knöpfe auf der Karte bleiben klar, die Karte selbst bleibt unverändert.

**Alles in deiner Klassenfarbe.** Die Farbe von WeintCodex ist jetzt überall die deiner Klasse: das WeintCodex-Fenster und die Einstellungen, Knöpfe, gewählte Reiter und Einträge, Überschriften, Zauber- und Erfahrungsbalken, Zielleuchten, Chatmeldungen, sogar diese Hervorhebung hier. Grün, Rot, Gold und Blau bleiben, weil sie etwas bedeuten. Unter Allgemein → „Farbe der Oberfläche“ gibt es das Lila zurück.

## [6.6.3.0] – 2026-09-28

**Überschriften in Charakter, Ruf und Fertigkeiten fallen auf.** Größerer Titel mit Schatten, dahinter ein weicher Lichthof in deiner Klassenfarbe, links und rechts eine Raute mit dunklem Kern, ein kleiner Punkt und eine leuchtende Linie. Zu lange Titel werden etwas kleiner, damit nichts über die Spalte ragt.

## [6.6.2.9] – 2026-09-28

**Ruf und Fertigkeiten mit derselben Zierlinie.** Die Überschriften der Ruf- und Fertigkeitenliste tragen jetzt dasselbe Design wie die Werte im Charakterfenster: Titel mittig, feine Linien mit Rauten in deiner Klassenfarbe. Das Zeichen zum Auf- und Zuklappen bleibt rechts, unter der Maus wird die Zeile heller.

## [6.6.2.8] – 2026-09-28

**Kategorien im Charakterfenster als Zierlinie.** Statt eines dunklen Balkens steht der Titel wieder mittig, links und rechts läuft je eine feine Linie in deiner Klassenfarbe nach außen aus, am Titel sitzt eine kleine Raute – gegliedert, ohne Löcher ins Fenster zu schneiden.

## [6.6.2.7] – 2026-09-28

**Der Questpfeil plant selbst.** Statt stur der Quest zu folgen, die das Spiel gerade verfolgt – oft am anderen Ende des Gebiets –, zeigt er auf das nächste lohnende Ziel aus deinem ganzen Questlog: offene Quests an ihrem Zielgebiet, erfüllte an der Abgabe. Quests weit über deiner Stufe und Gruppenquests zählen weiter weg, und er springt nicht wegen ein paar Metern hin und her. Klickst du selbst eine Quest an, gilt sie bis zur Abgabe. /wcui pfeil weiter überspringt ein Ziel; unter Komfort → Questpfeil → „Welches Ziel“ gibt es das alte Verhalten zurück.

**Kategorien im Charakterfenster heben sich ab.** „Allgemein“, „Primäre Eigenschaften“, „Waffen“ und die anderen Überschriften der Werte stehen jetzt auf einem eigenen Band mit einem Streifen in deiner Klassenfarbe, links ausgerichtet und etwas größer – die Werte darunter lesen sich als Gruppe.

## [6.6.2.6] – 2026-09-28

**Offene Fenster fressen keinen Speicher mehr.** Solange ein Spielfenster offen war, wuchs der Speicher schnell an, und das Spiel ruckelte kurz, wenn es aufräumte. Das ist behoben: Nachgesehen wird nur noch in offenen Fenstern, dicht nach dem Öffnen und nach einem Klick, sonst alle zwei Sekunden.

## [6.6.2.5] – 2026-09-28

**Weicher Rand ums Charaktermodell, dritter Anlauf.** Das Hintergrundbild ist an seinen Rändern selbst fast schwarz, ein dunkler Übergang darüber änderte nichts. Jetzt läuft das Bild selbst an allen vier Seiten aus, und darunter erscheint der Grund des Fensters samt Schein. Deine Figur bleibt scharf.

## [6.6.2.4] – 2026-09-28

**Weicher Rand ums Charaktermodell, jetzt sichtbar.** Der Übergang saß an der richtigen Stelle, war im Spiel aber nicht zu sehen. Er liegt jetzt auf der obersten Ebene über dem Hintergrundbild, sodass das Bild an allen vier Seiten in den Rahmen ausläuft.

## [6.6.2.3] – 2026-09-28

**Rahmen in deiner Klassenfarbe.** Gewählte Reiter, das Zielleuchten der Plaketten, deine Zeile in der Schadensanzeige und die Rahmen im Gestaltungsmodus tragen jetzt die Farbe deiner Klasse statt Lila. Unter Allgemein → „Rahmen und Hervorhebungen“ lässt sich das Lila zurückholen.

**Verlauf der Schadensanzeige zeigt den ganzen Kampf.** Das Spiel nennt die Zahlen im Kampf nur verdeckt – deshalb stand bisher nur eine Säule am Ende. Jetzt zeigt der Verlauf die Summe über den Kampf: steil heißt viel Schaden, flach heißt keiner.

**Gilde & Communitys: Wappen zurück, Liste links neu.** Das Gildenwappen oben links ist wieder da. Die Einträge links sind schlichte Kacheln, der gewählte im Akzent; das Wappen im Eintrag bleibt.

**Weicherer Rand ums Charaktermodell.** Der Übergang sitzt jetzt an den Kanten des Hintergrundbilds selbst und ist breiter – auch oben und rechts.

## [6.6.2.2] – 2026-09-28

**Plaketten nach NPC.** Neuer Reiter „NPCs“ bei den Namensplaketten. Gegner, die zaubern, sind jetzt blau – was unterbrochen werden muss, fällt sofort auf. Erkannt am NPC selbst oder daran, dass er schon einmal einen Zauber begonnen hat. Dazu eigene Farben: Namen eingeben, WeintCodex findet den NPC unter denen, die du schon gesehen hast, oder du übernimmst dein Ziel.

**Seitenreiter zeigen die richtige Wahl.** Bei den Berufen standen alle Reiter im Akzent. Jetzt ist nur der gewählte markiert – und wenn das Spiel nicht eindeutig sagt, welcher es ist, keiner statt aller.

**Suche nach Gruppe im neuen Stil.** Der Dungeonbrowser als Kachel statt Metall und Marmor, die Kategorien mit schlichtem Rand und gedämpften Bildern, die Reiter rechts wie bei den Berufen.

**Feinschliff an Questlog und Gilde.** Suchfeld flach, braune Pfeilknöpfe und die goldenen Bildlaufleisten grau, das Wappen oben links an Gilde & Communitys weg.

## [6.6.2.1] – 2026-09-28

**WeintCodex auf Forever-Niveau.** Die Navigation ist neu geordnet: oben steht, was beim Leveln hilft – Übersicht, Charakter, Lehrer, Dungeons, Gruppencheck. Schlachtzüge, Anmeldung und Kalender stehen darunter in einer eigenen Gruppe – weg ist nichts.

**Neue Übersicht fürs Leveln.** Oben deine Stufe, Erfahrung, Erholung und die Quests, die zur Abgabe bereit sind. Darunter: was du beim Lehrer noch nicht gelernt hast, deine Ausrüstung und die Dungeons, die zu deiner Stufe passen. Die Zahl lernbarer Zauber steht auch links am Lehrer.

**Lehrer rechnet mit.** Oben in der Zauberliste steht die Rechnung: was jetzt lernbar ist, dein Gold, und was danach bleibt oder fehlt – dazu, für wie viele Zauber es reicht und was die nächsten zwei Stufen zusammen kosten. Preise werden rot, sobald dein Gold der Reihe nach nicht mehr reicht.

**Weltkarte im neuen Stil.** Karte & Questlog (M) als Kachel statt Metall und Pergament, die Leiste „Welt › …“ mit flachen Knöpfen. Die Karte selbst bleibt, wie sie ist. Einzeln abschaltbar unter Tooltip & Fenster.

**Berufe und Gilde & Communitys im neuen Stil.** Beide Fenster als Kachel statt Metall und Holz: Fortschrittsbalken flach, Berufssymbole mit schlichtem Rand, die Reiter am rechten Rand als kleine Kacheln – der gewählte im Akzent. Die Bilder der Berufe bleiben gedämpft sichtbar, fehlende Reagenzien bleiben rot.

**Aufschlüsselung der Schadensanzeige ausgebaut.** Frei verschiebbar (Rechtsklick setzt sie zurück), dazu drei Ansichten: Zauber, Verlauf – Schaden oder Heilung je Sekunde über den Kampf als Säulen – und Auren: alle Buffs samt Essen und Fläschchen, so wie sie vor dem Kampf waren. Mit „Vergleich“ stehen zwei Spieler nebeneinander: Kennzahlen, Zauber, Verlauf und Auren.

**Weicher Rand ums Charaktermodell.** Der Hintergrund hinter deinem Charakter läuft an den Kanten weich in das Fenster aus, statt hart abzubrechen.

**Ränge direkt am Zauber.** Klickst du in der Zaubertafel der Klickzauber auf einen Zauber mit mehreren Rängen, klappt am Symbol die Liste der Ränge auf – „Höchster Rang“ steigt mit, jeder andere bleibt fest. Zauber mit nur einem Rang liegen wie bisher sofort auf der Taste.

## [6.6.2.0] – 2026-09-28

**Klickzauber mit Rang.** Unter der Zaubertafel wählst du für die belegte Taste einen Rang – zum Beispiel einen kleinen Heilzauber, der Mana spart. Ohne Wahl wirkt die Taste wie bisher den höchsten Rang und steigt mit, wenn du einen neuen lernst.

## [6.6.1.9] – 2026-09-28

**Deutlich weniger Speicher.** Die Messung hat es gezeigt: fast neun Zehntel des Wegwerf-Speichers kamen vom Einblenden der Aktionsleisten bei Maus darüber – bei jedem Bild. Das ist behoben, und der Questpfeil rechnet nur noch fünfmal je Sekunde alles neu; dazwischen dreht er sich nur.

## [6.6.1.8] – 2026-09-28

**Weniger Speicher im Kampf.** Erinnerungen, Schadensanzeige und Aktionsleisten fassen Ereignisse zusammen, die im Kampf dutzendfach je Sekunde kommen, statt jedes einzeln auszuwerten. /wcui speicher misst 30 Sekunden lang, welcher Teil wie viel Speicher belegt.

## [6.6.1.7] – 2026-09-28

**Nur deine ausgewählten Buffs am Spielerrahmen.** Über dem Spielerrahmen stehen klein die Buffs, die du im Abklingzeitmanager des Spiels auswählst (z. B. Schild, Inneres Feuer) – auch im Kampf. Alle Buffs, auch die von anderen, stehen wieder oben rechts. Einmal /wcui einrichten, dann neu laden.

**Treffer und Heilung im Rahmen.** Spieler- und Zielrahmen zeigen kurz, was gerade ankam: erlittener Schaden in kleinen roten Zahlen mit Minus, erhaltene Heilung grün mit Plus. Abschaltbar unter Einheitenrahmen → Allgemein.

## [6.6.1.6] – 2026-09-28

**Buffs am Spielerrahmen.** Deine Buffs stehen direkt über deinem Spielerrahmen – auch im Kampf. Einmal /wcui einrichten, dann neu laden. Der Fokusrahmen rückt dafür nach links.

**Schilde sichtbar, auch bei vollem Leben.** Ein Schild liegt als blaue Fläche vom rechten Rand her über dem Lebensbalken von Spieler und Ziel.

## [6.6.1.5] – 2026-09-28

**Abklingzeiten wie eine WeakAura.** Unter dem Charakter nur noch deine Fähigkeiten und wie lange ihre Wirkung läuft – kleiner, ohne doppelte Symbole und ohne lange Buffs wie Ausdauer. Einmal /wcui einrichten, dann neu laden; die Buff-Anzeigen des Spiels lassen sich im Bearbeitungsmodus wieder einschalten.

## [6.6.1.4] – 2026-09-28

**Gespräche im WeintCodex-Stil.** Questgeber, Gastwirte, Questtexte und Bücher stehen auf der dunklen Kachel statt auf Pergament, mit heller Schrift.

**Einrichtung lässt deine Plätze in Ruhe.** Deine WeintCodex-Rahmen bleiben, wo du sie hingezogen hast, und der Abklingzeitmanager behält die Plätze aus deinem bisherigen Layout. /wcui einrichten pruefen funktioniert jetzt, und die Questliste rutscht unter den Knopf „Issue Reporter“. Der eigene Zauberbalken passt zwischen Spieler- und Zielrahmen, und die Schadensanzeige steht wieder oben links. Die Questliste schließt rechts bündig mit der Minikarte ab (nach /wcui einrichten). Das Blinken bei automatischem Angriff und Schießen ist ein flaches Leuchten statt eines schiefen roten Rahmens.

## [6.6.1.3] – 2026-09-27

**Einrichtung stellt jetzt alles.** Jeder Rahmen des Spiels bekommt seinen festen Platz – Aktionsleisten, Chat, Minikarte, Buffs, Questliste, Taschen, Menü, Gruppe –, egal was ein früheres Addon eingestellt hatte. Dazu Chatfenster zurück auf Allgemein und Kampflog, einige Spieleinstellungen und die eigenen Rahmen auf ihre Plätze. Einmal /wcui einrichten, neu laden, und /wcui einrichten pruefen zeigt, ob alles sitzt.

## [6.6.1.2] – 2026-09-27

**Einrichtung behält deine Leisten.** Das Layout „WeintCodex“ baut jetzt auf deinem bisherigen Layout auf – Aktionsleisten, Questliste und alles andere bleiben, wo sie waren; nur Gruppe und Schlachtzug ändern sich. Wer schon eingerichtet hat: /wcui einrichten noch einmal ausführen.

## [6.6.1.1] – 2026-09-27

**Einrichtung mit einem Klick.** Beim ersten Einloggen stellt WeintCodex die Oberfläche für dich ein – wie EllesmereUI: ein eigenes Layout „WeintCodex“ im Bearbeitungsmodus mit schlachtzugsartigen Gruppenrahmen an den richtigen Plätzen, dann einmal neu laden. Verschieben geht danach wie gewohnt. Jederzeit wieder mit /wcui einrichten oder unter Gruppenrahmen → Allgemein.

## [6.6.1.0] – 2026-09-27

**Gruppenrahmen wie die eigenen Kacheln.** Die Rahmen des Spiels tragen jetzt Klassenfarbe statt Grün, den Namen oben mittig, den Zustand in der Mitte, Grund, Rand und Schatten der Kacheln – die Überschrift „Gruppe“ und Blizzards Linien sind weg. HoTs, Buffs und Schilde zeigt weiter das Spiel. Tote und Getrennte bleiben grau.

## [6.6.0.9] – 2026-09-27

**Gruppenrahmen mit HoTs, Buffs und Schilden.** Die Gruppe und der Schlachtzug nutzen jetzt die Rahmen des Spiels im WeintCodex-Stil – nur sie zeigen HoTs, Buffs, Schilde und bannbare Debuffs auch im Kampf. Lage und Größe im Bearbeitungsmodus des Spiels; in der Gruppe dort „Schlachtzugsartige Gruppenrahmen“ einschalten. Die eigenen Kacheln gibt es weiter unter Gruppenrahmen → Rahmen.

**Klickzauber auch auf den Rahmen des Spiels.** Deine Belegung wirkt auf die neuen Gruppen- und Schlachtzugsrahmen genauso.

## [6.6.0.8] – 2026-09-27

**Questpfeil: höher oder tiefer.** Nennt das Spiel deine eigene Höhe, erkennt der Pfeil beim Bergauf- oder Bergabgehen, ob das Ziel über oder unter dir liegt – „Ziel ≈ 25 m höher“ und ein kleiner Pfeil nach oben oder unten. Ob dein Spiel die Höhe nennt, sagt /wcui pfeil.

## [6.6.0.7] – 2026-09-27

**Klickzauber.** Zauber auf Maustasten legen und mit einem Klick auf einen Rahmen wirken – Gruppe, Schlachtzug, Spieler, Ziel –, ohne die Einheit erst anzuwählen. Taste wählen, Zauber aus deinem Zauberbuch anklicken – nichts tippen. Einstellen unter Gruppenrahmen → Klickzauber; die Belegung gilt je Klasse, und die Maus über einem Rahmen zeigt, was welche Taste tut.

## [6.6.0.6] – 2026-09-27

**Eingehende Heilung an Spieler und Ziel.** Wie in den Gruppenrahmen zeigt ein heller grüner Balken hinter dem Leben, wie weit gerade gewirkte Heilungen reichen, ein weißer dahinter die Schilde. Beides abschaltbar unter Einheitenrahmen → Allgemein.

**Erinnerung bei knapper Munition.** Neue Regel „Munition knapp“: WeintCodex liest, was im Munitionsplatz steckt, und erinnert unter einer Menge, die du festlegst (ohne Angabe 200) – und wenn sie ganz verschossen ist. „Für meine Klasse“ legt sie beim Jäger gleich mit an.

**Erinnerung bei knappem Vorrat.** Neue Regel „Vorrat knapp“ für jeden Gegenstand, den du nennst (Name oder ID): Tränke, Reagenzien, Essen – mit eigener Mindestmenge.

## [6.6.0.5] – 2026-09-27

**Erinnerungen gelten je Klasse.** Eine Regel gilt jetzt für die Klasse, auf der du sie anlegst – der Schlachtruf deines Kriegers erinnert deinen Jäger nicht mehr. Für Buffs, die andere geben, wählst du „Alle Klassen“. Regeln aus der Zeit davor gelten dort, wo der Charakter den Zauber kennt; fremde stehen blass mit „(hier aus)“ in der Liste.

## [6.6.0.4] – 2026-09-27

**Aurenleisten wieder entfernt.** Im Kampf gibt das Spiel Addons weder die Auren des Ziels noch deine eigenen heraus – die Leisten verschwanden genau dann, wenn du sie brauchst. Leisten mit Restzeit im Kampf bekommst du über die verfolgten Leisten des Abklingzeitmanagers; am Zielrahmen zeigen weiter die Symbole des Spiels deine Debuffs.

## [6.6.0.3] – 2026-09-27

**Aurenleisten nur noch über deinem Spielerrahmen.** Die Auren des Ziels hält das Spiel im Kampf vor Addons geheim – Leisten über dem Ziel blieben genau dann leer. Dort zeigen weiter die Symbole des Spiels deine Debuffs.

**Aurenleisten zeigen zuerst deine Buffs.** Umschaltbar auf die Debuffs auf dir.

## [6.6.0.2] – 2026-09-27

**Aurenleisten zeigen sich.** Über Spieler- und Zielrahmen stehen die Leisten jetzt wirklich – mit Zaubername, Restzeit und einer Leiste, die mit der Zeit leerläuft. Die Einstellung „Weg“ bei den Auren spielt dafür keine Rolle mehr.

## [6.6.0.1] – 2026-09-27

**Neue Marke auf der Weltkarte.** Eine Stecknadel mit pulsierendem Schein und Namensschild statt der kleinen Raute – auf Pergament und Gelände schnell zu finden.

**Zurück zum Codex, aufgeräumt.** Oben in der Mitte der Karte steht eine Leiste im Stil des Codex: wer markiert ist, wo, und der Knopf zurück. Sie verdeckt keinen Knopf des Spiels mehr.

**Lehrer: Waffenkarte repariert.** Stand, Kosten und „Karte“ stehen wieder in der Waffenkarte statt daneben.

**Erfahrung aus Quests im Balken.** Ein grünes Stück zeigt, wie weit der Erfahrungsbalken käme, wenn du jetzt alle fertigen Quests abgibst; die Maus darüber nennt die Summe, deinen Stand danach – oder die nächste Stufe – und was alle Quests im Log zusammen bringen.

**Dein Name steht wieder auf dem Spielerrahmen.** Beim Einloggen blieb er manchmal leer – jetzt zeichnet der Rahmen nach, bis das Spiel ihn kennt.

**Aurenleisten über Spieler- und Zielrahmen (Test).** Leisten mit Restzeit wie bei ElvUI. Im Kampf gibt das Spiel Addons vermutlich keine Auren heraus – dann bleiben sie dort leer; bitte prüfen und /wcui auren schicken.

**Der Questpfeil kennt die Höhe.** In der Nähe nennt er den Höhenunterschied zum Ziel und ob es verdeckt ist – in einer Höhle, einem Gebäude oder hinter einem Hang. Eine Nadel steht genau am Ziel im Raum, oben am Berg oder unten am Höhleneingang.

**Kein Fehler mehr beim Umstellen der Questpriorität im Kampf.** WeintCodex stellt die Weltkarte nicht mehr selbst ein und wählt keine Quest mehr für das Spiel aus – der Questpfeil merkt sich seine Wahl selbst. „Zurück zum Codex“ legt den Codex über die Karte; sie schließt du wie gewohnt mit Esc oder M. Im Kampf öffnet der Kartenknopf die Weltkarte nicht.

### Technisch

- Neu: `media/ui/pin.tga`, `dot.tga`, `halo.tga` – eigene Grafiken
  (Stecknadel, Kreis, weicher Schein), kein Spielmaterial.
- `modules/questmap.lua`: Nadel mit Spitze auf dem Ort (`BOTTOM`),
  Rand/Verlauf/Kern, pulsierender Schein (AnimationGroup, ADD),
  Namensschild; Leiste `WeintCodexQuestMapBar` oben mittig mit
  Markenzeichen, Zone, Name und Knopf „Zurück zum Codex“.
- `ui/unitframes.lua`: Name ohne Wert („Unbekannt“) → Wiederholversuch
  (höchstens zehnmal, je Sekunde); nach `PLAYER_ENTERING_WORLD`
  `UF.RedrawTexts` nach 1 und 4 s. Aurenleisten `player_auraBars`/
  `target_auraBars` (Filter, Anzahl, Höhe), am Ziel über zwei Symbolreihen.
- `ui/auras.lua`: Leistenform (`opts.bar`), `StyleBar`, `BindBar`
  (Dauerleiste des Aurenknopfs, Name der Methode wird probiert und in
  `/wcui auren` genannt), alter Weg mit Name und Restzeit.
  `GameColors.auraBarDebuff`/`auraBarBuff`.
- `ui/questarrow.lua`: `QA.Nav()` (C_Navigation: Luftlinie, Occluded,
  Bildschirmpunkt), `QA.Height()`, Zeile `height` unter dem Pfeil,
  Zielmarke `QA.marker` am Navigationspunkt; nur bei gleichem Ziel wie die
  Navigation des Spiels. Schalter `showHeight`, `worldMarker`.
- `ui/xpbar.lua`: `XB.QuestXP()` (je Quest `GetQuestLogRewardXP`,
  abgabebereit über `C_QuestLog.ReadyForTurnIn`/`IsComplete`), dritte
  Balkenschicht `frame.quest` in `GameColors.xpQuest`, Tooltipzeilen,
  Schalter `xpQuests`. Ohne Funktion des Clients keine Auskunft.
- ADDON_ACTION_BLOCKED `Button:SetPassThroughButtons()` (Beta-Test, im
  Kampf beim Umstellen der Questpriorität): `QuestDataProvider:RefreshAllData`
  liest die Kartennummer der Weltkarte, und die hatte WeintCodex seit
  6.5.1.0 selbst geschrieben (`WorldMapFrame:SetMapID`, Lua-`OpenWorldMap`,
  `HideUIPanel`). Jetzt nur `C_Map.OpenWorldMap` (die Karte stellt ihre
  Zone im eigenen Ereignis `WORLD_MAP_OPEN` ein), nicht im Kampf, und kein
  Schließen durch das Addon. Der Questpfeil wählt die nächste Quest nur
  noch für sich (`QA.Chosen`) statt über `C_SuperTrack.SetSuperTrackedQuestID`.
  `load_test.lua` sucht in `core/`, `modules/`, `ui/` nach solchen Aufrufen.
- `modules/trainer.lua`: Detailbereich vor dem Messen setzen (er macht die
  Fläche schmaler – vorher lag alles Rechtsbündige der Waffenkarte im
  Detailbereich); bei Größenänderung neu zeichnen.

## [6.6.0.0] – 2026-09-27

**Neu: Lehrer.** Was dir dein Klassenlehrer jetzt beibringt, was dafür noch fehlt, was in den nächsten Stufen kommt – und was das alles kostet. Unter Charakter in der Seitenleiste.

**Waffenfertigkeiten mit Weg dorthin.** Welche Waffen du lernen kannst und welcher Waffenmeister sie lehrt – ein Klick zeigt ihn auf der Weltkarte.

**Was du kannst, sagt dein Spiel.** Stufen und Kosten stammen aus Beta-Berichten und sind als unbestätigt gekennzeichnet; ob ein Zauber schon gelernt ist, fragt WeintCodex deinen Client.

### Technisch

- Neu: `data/trainer.lua` (`WeintCodex.TrainerData`): 1406 Lehrereinträge
  der neun Klassen, Rangketten, 14 Waffenfertigkeiten, 8 Waffenmeister.
  Herkunft `community`, übernommen aus *What's Training?* (Forever-Fassung,
  MIT-Lizenz, Lizenztext im Dateikopf); nur Daten.
- Neu: `modules/trainer.lua` (`WeintCodex.Trainer`): Einordnung über den
  Client (`C_SpellBook`, `IsPlayerSpell`), ersetzte Ränge zählen als
  gelernt; Seite mit zwei rollenden Karten (Zauber, Waffen) und
  Zusammenfassung im Detailbereich. Tierausbildung ohne Zustand.
- Navigation: Eintrag „Lehrer“ (Symbol `media/icons/nav_lehrer.tga`,
  eigenes Buch), Suche, `/wc lehrer`. Die Spalte ist damit voll
  (644/684 px, 40 px Luft).
- `modules/questmap.lua`: `QM.Show(place, quest, line)` – `line` ersetzt
  die Tooltipzeile der Marke (Waffenmeister: „Lehrt: …“).
- Nicht übernommen: Grimoires, Rufrabatte, Ignorierliste, Einbindung ins
  Zauberbuch.
- **Im Spiel ungeprüft.**

## [6.5.1.2] – 2026-09-27

**Die Weltkarte liegt vorn.** Zeigst du einen Questgeber auf der Karte, geht der Codex so lange zu – die Karte liegt nicht mehr dahinter.

**Zurück zum Codex mit einem Klick.** Oben links auf der Karte bringt dich ein Knopf auf dieselbe Seite zurück, zum nächsten Questgeber.

### Technisch

- `modules/questmap.lua`: `QM.Show` schließt den offenen Codex
  (`WeintCodex.MainFrame:Hide()`, Seite bleibt) und zeigt auf der
  Weltkarte „Zurück zum Codex“ (`WeintCodex.CreateButton`, primär).
  `QM.Back` schließt die Karte (`HideUIPanel`) und öffnet den Codex.
  Wird die Karte anders geschlossen, verschwindet der Knopf
  (`OnHide` des Taktgebers).

## [6.5.1.1] – 2026-09-27

**Jede Quest in ihrer eigenen Kachel.** Im Dungeonkompendium ist auf einen Blick zu sehen, wo eine Quest endet und die nächste beginnt.

**Der Kartenknopf fällt auf.** „Questgeber auf der Karte zeigen“ ist jetzt ein Knopf mit Fläche und Rand statt einer kleinen Textzeile.

### Technisch

- `modules/dungeonpages.lua`: `DrawQuest` zeichnet in eine Kachel
  (`surface2`, Rand `borderStrong`, 10 px Innenabstand, 10 px Luft
  dazwischen); der Inhalt steht in `DrawQuestBody`. `MapLink` ist ein
  24 px hoher Knopf (`surface3`, Rand `accentDim`, unter der Maus
  `accentDim`-Fläche). Titel 14 statt 13.
- Rückmeldung aus dem Beta-Test: Link „sehr unscheinbar“, Quests „nacheinander weg“.

## [6.5.1.0] – 2026-09-27

**Questgeber auf der Weltkarte.** Unter einer Quest im Dungeonkompendium öffnet ein Klick die Weltkarte auf der richtigen Zone und markiert, wo die Quest beginnt – bei 33 Quests. Rechtsklick auf die Marke entfernt sie.

**Die Lage ist unbestätigt.** Sie stammt aus Beta-Berichten und folgt den bekannten Orten aus Classic; der Tooltip der Marke sagt das.

### Technisch

- `data/dungeon_journal.lua`: `J.PLACES[questId] = { map, x, y, who, item }`
  (33 Orte, Classic-Kartennummern), `J.Place`.
- Neu: `modules/questmap.lua` (`WeintCodex.QuestMap`): Weltkarte öffnen
  (`OpenWorldMap`, dann einige Takte `SetMapID`), eigene Marke auf
  `WorldMapFrame:GetCanvas()`, Zoom ausgeglichen, nur auf ihrer Zone,
  Rechtsklick entfernt sie. Kein `C_Map.SetUserWaypoint`.
- `modules/dungeonpages.lua`: Link „Questgeber auf der Karte zeigen“
  bzw. „Fundort auf der Karte“ je Quest mit bekanntem Ort.
- `data_test.lua`: jeder Ort an einer Quest des Journals, Lage 0..1.
- **Im Spiel ungeprüft.**

## [6.5.0.0] – 2026-09-27

**Beute im Dungeonkompendium.** Für Hall of Thanes, Ragefire Chasm, Wailing Caverns, Ruins of Lordaeron, The Deadmines, Shadowfang Keep und Blackfathom Deeps zeigt jeder Boss, was er fallen lässt – mit dem Tooltip des Spiels und Umschalt+Klick in den Chat.

**Quests zu jedem dieser Dungeons.** Wo sie beginnen, was zu tun ist, wo man sie abgibt und was sie bringen – nur für deine Fraktion, die andere wird gezählt.

**Unbestätigt, und so gekennzeichnet.** Die Angaben stammen aus Beta-Berichten, nicht aus dem Client. Die Erfahrung ist ein beobachteter Wert; Namen und Werte der Gegenstände nennt dein Spiel selbst.

**Mehr Addon-Knöpfe im Sammelknopf der Minikarte.** Auch Addons mit eigenem Kartenknopf kommen hinein, und Knöpfe, die ein Addon erst spät anlegt, ebenfalls. Fehlt trotzdem eines, zeigt `/wcui addons`, was gefunden wurde und was nur im Addon-Menü des Spiels steht.

**Die Reiter Primär und Sekundär im Talentfenster sehen wieder aus wie Reiter.** Sie trugen einen Rand mitten auf der Schrift statt ihrer Kachel.

### Technisch

- `ui/minimap.lua`: `MM.AddonButtons` nimmt neben LibDBIcon auch Kinder
  von `Minimap`, `MinimapBackdrop` und `MinimapCluster`, deren Name wie
  ein Kartenknopf aussieht (`MM.LooksLikeAddonButton`: `…MinimapButton`,
  Knöpfe des Spiels über ihren Anfang ausgeschlossen). Gefundene Knöpfe
  bleiben gemerkt, auch wenn sie in der Kachel keine Kinder der Karte mehr
  sind. `LibDBIcon_IconCreated` ordnet neu, statt nur in der ersten Minute
  nachzusehen.
- `/wcui addons` (`MM.InspectAddons`): gefundene Knöpfe, im Addon
  ausgeblendete, übrige Rahmen an der Karte, Einträge im Addon-Menü des
  Spiels (`AddonCompartmentFrame`).
- Minikarte: Es gab keine Grenze von zwei Knöpfen; die Liste kannte
  bisher nur LibDBIcon.
- `ui/windows.lua`: Ein Reiter ist nur dann ein Bildreiter, wenn er keine
  sichtbare Beschriftung hat (`W.HasLabel`) und sein Bild sichtbar ist
  und etwas zeigt (`W.ShowsPicture`). Die Textreiter im Talentfenster
  tragen ein leeres, verstecktes `.Icon`; 6.4.1.7 hatte jedes `.Icon`
  genommen.
- Neu: `data/dungeon_journal.lua` (`WeintCodex.DungeonJournal`): 153
  Gegenstände an 52 Gegnern, 50 Quests, Herkunft `community`.
  Zugriff `Loot/Others/Quests/Has`.
- `data/dungeons.lua`: *The Butcher* trägt `nameAlt = "The Baron"`
  (so heißt er in den Berichten zu Beute und Quests).
- `modules/dungeonpages.lua`: Abschnitt „Beute“ in der Bosskarte,
  „Quests“ und „Weitere Beute“ in der Dungeonkarte; Name, Farbe und Bild
  vom Client (`C_Item`, `GET_ITEM_INFO_RECEIVED`), Rückfall englisch.
- `data_test.lua`: jede Beute an einem vorhandenen Boss, jede Nummer
  eine ganze Zahl, jede Quest mit Geber, Ziel, Abgabe, Fraktion.
- Bilder der Vorlage (Porträts, Dungeonbilder, Wappen) sind
  Blizzard-Material und nicht übernommen.
- **Im Spiel ungeprüft.**

## [6.4.1.8] – 2026-09-27

**Keine wandernden Balken mehr im Zauberbuch.** Die dunkle Fläche hinter den Kategorie-Bildern ist weg – sie schaute seitlich heraus, wo ein Reiter breiter war als sein Bild.

### Technisch

- Gemessen mit `/wcui maus` (Beta-Test 6.4.1.7): der Kategorie-Reiter
  trägt sein Bild als `.Icon` und dahinter eine Farbfläche
  (`FileData ID 0`, BACKGROUND), die den ganzen Reiter füllt. Die Breite
  folgt der (leeren) Beschriftung, und der gewählte Reiter hat eine andere
  Schrift – daher „wanderte“ der Balken. `ui/windows.lua`: am Bildreiter
  wird jede Textur außer dem Bild und unseren eigenen ausgeblendet; das
  Bild wird bevorzugt über `.Icon` gefunden.
- **Im Spiel ungeprüft.**

## [6.4.1.7] – 2026-09-27

**Klassenbild im Zauberbuch ohne Balken.** Die dunklen Streifen links und rechts am Klassen-Reiter sind weg; alle Kategorie-Bilder sind gleich zugeschnitten.

### Technisch

- `ui/windows.lua`, `W.CropRelative`: Reiter-Bilder werden relativ zum
  Ausschnitt des Spiels geschnitten (10 % je Seite) statt absolut
  (0,08..0,92). Das Klassenbild kommt aus einem Bogen bzw. Atlas, dessen
  Ausschnitt das Spiel bei jeder Auffrischung neu setzt – der absolute
  Schnitt ging verloren, die dunklen Ränder des Bildes blieben. Geschnitten
  wird neu, sobald das Spiel den Ausschnitt ändert.
- **Im Spiel ungeprüft.**

## [6.4.1.6] – 2026-09-27

**Kategorien im Zauberbuch aufgeräumt.** Die Bilder oben stoßen nicht mehr aneinander, der goldene Schein ist weg; die gewählte Kategorie trägt einen Rand im Akzent.

### Technisch

- `ui/windows.lua`: Reiter mit Bild statt Text (größte Textur ohne
  Atlas, `W.TabIcon`) bekommen keine Kachel, sondern einen Rand innen am
  Bild – 1 px schwarz, gewählt 2 px im Akzent; `spellbook-Tab-Frame-*`
  (Rahmen und Schein) weg, bei jedem Takt neu, weil das Spiel den Schein
  beim Wechsel wieder zeigt. `IsSelected` ohne Antwort lässt das Feld
  `isSelected` gelten.
- **Im Spiel ungeprüft.**

## [6.4.1.5] – 2026-09-27

**Klassenschein deutlicher.** Oben in Charakterfenster, Zauberbuch und Talenten jetzt gut zu sehen statt nur zu ahnen.

**Reiter und Knöpfe ohne Gold.** „Primär/Sekundär“ und „Änderungen anwenden“ als Kachel, der gewählte Reiter mit Rand im Akzent; Schließen- und Pfeilknöpfe grau statt rot und gelb. Das runde Symbol oben links im Talentfenster ist weg.

**Werte lesbar.** Im Charakterfenster läuft ein langer Name wie „Bewegungsgeschwindigkeit“ nicht mehr in die Zahl, er wird davor gekürzt.

### Technisch

- `GameColors.windowGlow` 0,22 → 0,40.
- `ui/windows.lua`, dritte Stufe: Reiter des `TabSystem` (Teile
  Left/Middle/Right, *Active, *Highlight ausgeblendet, Kachel, Rand im
  Akzent nach `IsSelected`), Knöpfe der Vorlage `UIPanelButtonTemplate`
  (Left/Middle/Right und Glanz weg, Kachel), Atlanten `RedButton-*` und
  `common-dropdown-a-button` entsättigt, Porträt-Rahmen als Ganzes
  ausgeblendet (`PortraitContainer`/`PortraitFrame`/`PortraitButton`).
- Werte im Charakterfenster: `Label` rechts an `Value` verankert, ohne
  Umbruch.
- **Im Spiel ungeprüft.**

## [6.4.1.4] – 2026-09-27

**Stimmung statt Schwarz.** Oben in Charakterfenster, Zauberbuch und Talenten ein Schein in deiner Klassenfarbe; die Landschaften hinter den Talentbäumen bleiben – gedämpft, damit Symbole und Schrift vorne stehen. Abschaltbar: /wcui → Tooltip & Fenster.

**Kein Goldschmuck mehr.** Goldrahmen der Zauberbuch-Reiter, Ringe um die Spezialisierungen, Goldlinien und der Goldkasten der Talentpunkte sind weg. Was etwas anzeigt – gewählter Reiter, verfügbare und volle Talente – bleibt.

### Technisch

- `ui/windows.lua`: `windowArt` (Standard an). Große Bilder unter
  `PlayerSpellsFrame.TalentsFrame` (bzw. einem Fenster mit „Talent“ im
  Namen) werden gedämpft statt ausgeblendet (`Tone`: Entsättigung 0,6,
  Farbe und Deckkraft aus `GameColors.artTone`, Haken auf `SetAlpha`);
  das Pergament des Zauberbuchs bleibt weg. `W.AddGlow`: Verlauf in der
  Klassenfarbe (`RAID_CLASS_COLORS`), 260 px, Deckkraft
  `GameColors.windowGlow`; ohne Antwort des Spiels kein Schein.
- Gemessen mit `/wcui fenster` (Beta-Test 6.4.1.3) und ausgeblendet:
  `spellbook-Tab-Frame-C60`, `Talents-Main-Ring-*`, `Talents-divider-*`,
  `Talents-small-divider-*`, `Talents-Square-Box-*`. Bleiben: Schein des
  gewählten Reiters, `talents-node-square-*` (Zustand), Schatten, Glanz.
- **Im Spiel ungeprüft.**

## [6.4.1.3] – 2026-09-27

**Zauberbuch ohne Pergament, Talente ohne Landschaften.** Große Hintergrundbilder beider Fenster verschwinden, darunter liegt die WeintCodex-Kachel. Symbole, Pfeile, Reiter und die farbigen Rahmen der Talente bleiben.

### Technisch

- `ui/windows.lua`: Im Beta-Test blieb das Pergament – der Forever-Client
  nennt es anders als der Quelltext des Spiels. In Fenstern, deren Name
  „Spell“ oder „Talent“ enthält, verschwinden zusätzlich Texturen ab
  15 % der Fensterfläche (`W.HideLarge`); eigene Flächen (Kachel,
  Schatten, Innenflächen) sind in `W.own` ausgenommen.
- Fenster über den Namen finden (`W.Adopt`, Haken auf `ShowUIPanel`),
  dazu `PlayerTalentFrame`, `TalentFrame`, `ClassTalentFrame` in der
  Liste.
- **Im Spiel ungeprüft.**

## [6.4.1.2] – 2026-09-27

**Zauberbuch im WeintCodex-Stil.** Kachel statt Pergament, Titel und Schrift hell, Zaubersymbole eckig mit dem Rand der Aktionsleisten statt der runden und goldenen Zierrahmen.

### Technisch

- `ui/windows.lua`: `PlayerSpellsFrame` und `SpellBookFrame` in
  `W.WINDOWS`; Atlanten `spellbook-background*`, `-corner*`, `-divider`,
  `-list-backplate`, `-item-backplate` und der Trenner der Rotationshilfe
  ausgeblendet (Lehrer-Schatten, Glyphen, Hervorhebungen bleiben).
  Zauber erkannt an `Button.Icon`/`Border`/`IconMask`: Rahmen weg, Maske
  ab, 1-px-Rand am Bild. Dunkle Schrift (Helligkeit < 0,4) wird
  `textNormal`, ein Haken auf `SetTextColor` hält sie hell; farbige
  Schrift bleibt.
- Fenster werden jetzt auch nach dem Nachladen eines Teils des Spiels
  (`ADDON_LOADED`, das Zauberbuch lädt beim ersten Öffnen) gestaltet, je
  Fenster mit eigenem Takt, solange es offen ist.
- **Im Spiel ungeprüft** – der Screenshot aus dem Forever-Client sieht
  anders aus als das Zauberbuch im Quelltext des Spiels.

## [6.4.1.1] – 2026-09-27

**Abklingzeitmanager mit Luft.** Die eckigen Symbole überlappten sich; jetzt bleiben 2 px zwischen ihnen, auch wenn du den Abstand im Bearbeitungsmodus änderst.

**Neu-laden-Knöpfe ohne Fehlermeldung.** Ein Klick auf „Neu laden“ meldete „hat versucht die geschützte Funktion RunMacroText() aufzurufen“ und lud nicht neu.

### Technisch

- `ui/cooldowns.lua`: das Spiel setzt die Symbole 4 px enger als
  eingestellt (`GetAdditionalPaddingOffset`), weil die runde Maske Luft
  lässt. Bild, Abdeckung und Reichweiten-Schatten rücken um
  `CD.Inset(viewer) = ceil((8 - iconPadding) / 2)` ein, Grund und Rand
  sitzen am eingerückten Bild; neu gesetzt bei jedem Holen aus dem Vorrat.
- `core/ui.lua`, `AttachReload`: `SecureActionButtonTemplate` statt
  `InsecureActionButtonTemplate` (ADDON_ACTION_FORBIDDEN auf
  `RunMacroText`, gemeldet aus dem Beta-Client). Im Kampf erst danach
  angelegt; kein Feld am geschützten Knopf (`WeintCodex.ReloadArmed`).

## [6.4.1.0] – 2026-09-27

**Abklingzeitmanager im WeintCodex-Stil.** Eckige Symbole mit Rand wie auf den Aktionsleisten, ohne den runden Rahmen des Spiels, Abklingzahlen und Stapel in der WeintCodex-Schrift, flache Buff-Balken. Einstellungen: /wcui abklingzeiten (Reiter der Erinnerungen).

**Zählwerk und Zauberauswahl bleiben die des Spiels.** Im Kampf nennt der Client Abklingzeiten und Buffs nur seinem eigenen Manager – ein nachgebauter bliebe dort leer.

### Technisch

- Neu: `ui/cooldowns.lua` (`WeintCodex.UICooldowns`), Reiter
  „Abklingzeitmanager“ des Moduls `reminders` (die Seitenleiste ist voll).
  Gestaltet die vier Anzeigen des Spiels (`Essential`/`Utility`/
  `BuffIcon`/`BuffBarCooldownViewer`): Maske vom Symbol
  (`RemoveMaskTexture`), Schmuck-Atlanten ausgeblendet (Außer-Reichweite-
  Schatten bleibt), eckige Abdeckung, `SetCountdownFont`, Balkentextur.
  Neue Symbole per `hooksecurefunc` auf `OnAcquireItemFrame`; kein Feld
  am Rahmen des Spiels geschrieben.
- Schalter für die CVar `cooldownViewerEnabled`, Knopf auf
  `CooldownViewerSettings:TogglePanel()`.
- `/wcui abklingzeiten`. Farbe `cooldownBar` in `core/ui.lua`.
- Attrappe: `CreateFont`.
- **Im Spiel ungeprüft.**

## [6.4.0.4] – 2026-09-27

**Symbole am Zielrahmen einstellbar.** Links- oder rechtsbündig, Abstand zum Rahmen und Größe – die Größe jetzt scharf statt hochskaliert. Einheitenrahmen → Ziel.

### Technisch

- `ui/unitframes.lua`: `targetAuraAlign` (left/right) und `targetAuraGap`
  (px) für beide Wege. Symbole des Spiels: rechtsbündig über
  `SetFlowLayoutAnchorPoint("BOTTOMRIGHT")` und
  `SetFlowLayoutGrowthDirection(Left, Up)` nach
  `SetFlowLayoutMirroredVertically` (das setzt den Anker auf BOTTOMLEFT
  zurück). Größe über `SetSmall/LargeAuraSize` (Ausgangswerte des Spiels
  gemerkt), `SetScale` nur als Rückfall.
- `UF.AuraBaseY`: Abstand plus Kombopunkte, nur wenn sie über dem Rahmen
  stehen und eingeschaltet sind.

## [6.4.0.3] – 2026-09-27

**Debuffs über dem Zielrahmen – auch im Kampf.** Der Zielrahmen zeigt jetzt die Symbole des Spiels, dieselben wie auf der Namensplakette. Die eigenen Symbole blieben im Kampf leer, weil der Client Auren dort nur an seine eigenen Symbole herausgibt. Umschalten und Größe: Einheitenrahmen → Ziel.

### Technisch

- `ui/unitframes.lua`: `targetAuraSource = "game"` (neu, Standard) lässt
  den Zielrahmen des Spiels am Leben und blendet alles an ihm aus außer
  `TargetFrameContent.TargetFrameContentContextual.Auras` (Aurenbehälter
  laut 12.x-Quelltext); keine Maus, kein Feld am Blizzard-Rahmen
  geschrieben. `hooksecurefunc` auf `ConfigureAuraContainer`
  (nach oben wachsen, keine verkürzten Reihen, Reihenbreite = unser
  Rahmen) und `AnchorAuraContainer` (über unserem Zielrahmen). Geschützt
  im Kampf → nach dem Kampf. Fehlt der Behälter: wie bisher versteckt,
  eigene Symbole. `targetGameScale` für die Größe.
- `/wcui auren` nennt den Stand (`UF.gameAuraState`).
- **Im Spiel ungeprüft**, ob der Forever-Client den Behälter so nennt.

## [6.4.0.2] – 2026-09-27

**„Für meine Klasse“ ergänzt nur noch.** Selbst angelegte Regeln bleiben stehen; gibt es für deine Klasse keine Vorschläge, sagt der Knopf das, statt die Liste zu leeren.

**Kalender neben der Karte.** Der Kalenderknopf verdeckt die Uhrzeit nicht mehr, er steht jetzt links in der Knopfspalte unter der Verfolgung.

### Technisch

- `ui/reminders.lua`: `R.AddSuggestions` ergänzt fehlende Vorschläge
  (gleiche Art, Hand, Zauber zählt als vorhanden) statt `R.SetRules`
  mit der Vorschlagsliste – beim Krieger (keine Vorschläge) war die
  Liste danach leer. Rückmeldung im Chat.
- `ui/minimap.lua`: `GameTimeFrame` in `ColumnButtons` (nach der
  Verfolgung), außer bei „Kalenderknopf ausblenden“ oder wenn er selbst
  die Tageszeit ist.

## [6.4.0.1] – 2026-09-27

**Erinnerungen direkt öffnen.** /wcui erinnerungen springt sofort zu den Erinnerungen; läuft noch eine ältere Fassung, sagt der Befehl das.

**Vorschläge für deine Klasse repariert.** „Für meine Klasse“ erkannte die Klasse nicht und schlug deshalb für niemanden etwas vor.

### Technisch

- `ui/reminders.lua`: `local _, class = _G.UnitClass and _G.UnitClass("player")`
  – das `and` kappt auf einen Rückgabewert, die Klasse (der zweite) kam
  nie an. Jetzt erst prüfen, dann rufen.
- `/wcui erinnerungen` (`O.Show("reminders")`), mit Hinweis auf die
  Fassung, falls das Modul fehlt.

## [6.4.0.0] – 2026-09-27

**Neu: Erinnerungen.** Was früher WeakAuras konnte, soweit das Spiel es heute noch erlaubt: WeintCodex erinnert dich vor dem Kampf an fehlende Buffs, an Waffen ohne (oder mit bald ablaufender) Verzauberung und an einen fehlenden Begleiter.

**Procs und Abklingzeiten als Symbole.** Eigene Buffs und Procs erscheinen groß über dem Cockpit, solange sie laufen; wichtige Fähigkeiten stehen darunter als Leiste mit Abklingzeit. Verschiebbar im Gestaltungsmodus.

**Deine Regeln.** Unter Erinnerungen → Regeln legst du selbst an, was beobachtet wird – Zauber mit Namen oder ID. „Für meine Klasse“ schlägt vor, was ohne Zauber geht (Waffe, Begleiter).

**Was nicht geht, ehrlich:** Im Kampf verschlüsselt das Spiel viele Werte. Symbole und Uhren zeigen, was es herausgibt; Erinnerungen ruhen dort, statt zu raten.

### Technisch

- Neu `ui/reminders.lua` (`WeintCodex.UIReminders`, Modul „Erinnerungen“):
  Regeln `buff`, `weapon`, `pet`, `proc`, `cooldown` in den Einstellungen
  des Moduls (`rules`; nil = Vorschläge der Klasse). Auren über
  `C_UnitAuras.GetPlayerAuraBySpellID` bzw. `GetAuraDataBySpellName`
  (Rückfall `AuraUtil.FindAuraByName`), alles in `pcall`; geheim oder ohne
  Auskunft = „weiß nicht“. Abklingzeit über
  `C_Spell.GetSpellCooldownDuration` (Dauerobjekt), sonst
  `C_Spell.GetSpellCooldown` unverändert an `SetCooldown`.
- Plätze `reminders`, `procs`, `cooldowns` in `ui/layout.lua`.
- Einstellungs-Baukasten: Zellen `input` und `custom`; Seitenleiste 36
  statt 40 px je Eintrag (zwölf Module, Luft für eins mehr).
- CLAUDE.md: Zeile „WeakAuras“ neu gefasst – das Addon bleibt
  unerreichbar, die Erinnerungen bauen nach, was 12.x zulässt.

## [6.3.2.9] – 2026-09-26

**Rollensymbole gut lesbar.** Schild, Kreuz, Schwert und Krone in den Gruppenrahmen stehen jetzt größer auf einer kleinen dunklen Plakette, statt auf der Klassenfarbe unterzugehen; das Schwert ist kräftiger gezeichnet.

### Technisch

- Gruppenrahmen: `Badge` (15 px, Grund `kachelFill` 90 %, 1 px Rand,
  Symbol 13 px statt 11 px) für Rolle und Krone; verhält sich nach außen
  wie eine Textur (`SetTexture`/`SetVertexColor`).
- `icon_dps` mit breiterer Klinge, Parierstange und Griff
  (`make_ui_media.py`).

## [6.3.2.8] – 2026-09-26

**Im Dungeon nur seine Quests.** Betrittst du einen Dungeon, zeigt die Questliste nur noch die Quests dieses Dungeons; beim Verlassen ist alles wieder wie vorher. Abschaltbar unter Questliste → „Nur Quests des Dungeons“.

**Questpfeil in Dungeons aus.** In Dungeons, Schlachtzügen, auf Schlachtfeldern und in Arenen verschwindet der Pfeil – dort nennt das Spiel ohnehin keine Position. Draußen ist er sofort wieder da. Abschaltbar unter Questpfeil → „In Dungeons ausblenden“.

### Technisch

- `ui/questarrow.lua`: `hideInInstance` (Standard an), `QA.InInstance()`
  aus `IsInInstance()` (Art ≠ „none“; geheim → Wahrheitswert, sonst
  „nicht in einer Instanz“). Geprüft in `QA.Update`, das bei
  `PLAYER_ENTERING_WORLD` und Gebietswechseln ohnehin läuft. Als Geist
  steht man draußen – der Weg zur Leiche bleibt.
- `ui/questtracker.lua`: `dungeonOnly` (Standard an). Beim Betreten
  einer Instanz (party/raid/scenario, `PLAYER_ENTERING_WORLD`,
  `ZONE_CHANGED_NEW_AREA`, 2 s später, nach dem Kampf) werden alle
  verfolgten Quests, die nicht zum Dungeon gehören, aus der Verfolgung
  genommen (`C_QuestLog.RemoveQuestWatch`) und die des Dungeons
  aufgenommen. Zum Dungeon gehört, was im Questlog unter der Kopfzeile
  mit dem Namen der Instanz (`GetInstanceInfo`) steht oder `isOnMap`
  trägt. Beim Verlassen wird genau das Geänderte zurückgenommen.
  Gemerkt in `WeintCodex_SavedData.ui.questWatch` – solange die Beta
  nichts speichert, geht es bei einem Neuladen im Dungeon verloren.

## [6.3.2.7] – 2026-09-26

**Markierungen wirklich sichtbar.** Totenkopf, Kreuz und Co. erscheinen jetzt an Namensplaketten, am Ziel-, Fokus- und Spielerrahmen und in der Gruppe – auch wenn der Client verschlüsselt, welche Markierung ein Gegner trägt.

### Technisch

- `/wcui auren` im Beta-Test: „Markierung geheim“. `GetRaidTargetIndex`
  ist im 12.x-Client geheim; `SetRaidTargetIconTexture` rechnet mit dem
  Index (Kachel der Sammeldatei) und darf das nicht. Die Ausweichlösung
  aus 6.3.2.6 (Markierung des Spiels stehen lassen) blieb ebenfalls
  unsichtbar und ist entfernt.
- Neu `UIKit.NewRaidIcon`/`ShowRaidIcon`/`ShowRaidIndex`: eine
  Schriftzeile mit `|TInterface\TargetingFrame\UI-RaidTargetingIcon_%d:n:n|t`
  über `SetFormattedText` – der Client setzt die (geheime) Zahl ein,
  Lua sieht sie nie; die Einzeldateien sind dieselben wie `{rt8}` im
  Chat. Genutzt von Plaketten, Einheiten- und Gruppenrahmen.

## [6.3.2.6] – 2026-09-26

**Markierungen an der Namensplakette.** Totenkopf, Kreuz und die übrigen Zielmarkierungen stehen oben rechts an der Plakette (Größe und Lage unter Namensplaketten → Texte). Verschlüsselt der Client die Markierung, zeigt WeintCodex an derselben Stelle die Markierung des Spiels.

**Deine Bedrohung an der Namensplakette.** Rechts neben dem Balken steht in Prozent, wie viel Bedrohung du auf diesem Gegner hast – 100 % heißt: du hast die Aggro. Gelb kurz davor, rot mit Aggro; als Tank grün, solange du sie hältst. Nur im Kampf und solange du auf seiner Liste stehst. Einstellbar unter Namensplaketten → Farben → Bedrohung.

### Technisch

- Plaketten: `threatText` (right | topleft | none), Wert aus
  `UnitDetailedThreatSituation("player", unit)` (skalierter Anteil) in
  `pcall`; geheim geht er nur an `SetFormattedText`. Kein Wert (nicht auf
  der Liste) oder offen 0 → nichts angezeigt. Farbe aus dem Status wie die
  Bedrohungsfarben des Balkens (Rolle aus `UnitGroupRolesAssigned`), bei
  geheimem Status weiß. Aktualisiert bei `UNIT_THREAT_LIST_UPDATE` und
  `UNIT_THREAT_SITUATION_UPDATE`.
- Markierungen: Das eigene Symbol gab es seit 6.0; es braucht den Index
  offen (`SetRaidTargetIconTexture` rechnet mit ihm). Ist
  `GetRaidTargetIndex` geheim, wird die Markierung des Spiels
  (`UnitFrame.RaidTargetFrame`) nicht mehr mit ausgeblendet und per
  `NP.RaidAnchor` an unsere Stelle gesetzt (gesetzt, nie gelesen, in
  `pcall`). Das geht, solange die Plakette des Spiels Teil für Teil
  ausgeblendet ist (Debuffs „die des Spiels“, Standard). `/wcui auren`
  nennt, welcher Weg griff.

## [6.3.2.5] – 2026-09-26

**Auf wen der Gegner zaubert.** Der Zauberbalken auf Namensplaketten, am Ziel- und am Fokusrahmen nennt rechts das Ziel des Zaubers: „» Dich“ in Rot, wenn er auf dich geht, andere Spieler in ihrer Klassenfarbe. Wechselt der Gegner mitten im Zauber das Ziel, wechselt die Anzeige mit. Abschaltbar bei den Zauberbalken der Plaketten und Rahmen.

### Technisch

- `ui/castbar.lua`: `style.target`, `Bar:UpdateTarget` (Ziel der
  zaubernden Einheit, `<unit>target`), `Bar:AnchorText` (der Zaubername
  endet vor dem Ziel). Das Spiel nennt kein eigenes Zauberziel – das
  Ziel der Einheit ist bei Gegnern fast immer dasselbe; Plater und ElvUI
  zeigen dasselbe. Der Name kann geheim sein und geht nur an
  `SetFormattedText`; „Dich“ über `UnitIsUnit`. Höchstens 38 % der
  Balkenbreite. Bei „Unterbrochen“ verschwindet es.
- Plaketten: `castTarget` (Standard an), `UNIT_TARGET` zieht das Ziel
  während des Zaubers nach. Einheitenrahmen: `castTarget` für Ziel und
  Fokus (beim eigenen Zauber nicht – das Ziel steht im Zielrahmen).
  Farbe `castTargetMe` in `core/ui.lua`.

## [6.3.2.4] – 2026-09-26

**Gruppenrahmen mit mehr Einblick.** Eingehende Heilung als heller grüner Balken hinter dem Leben, Schilde als weißer Balken, ein Rollensymbol (Schild, Kreuz, Schwert) und eine Krone beim Gruppenleiter.

**Bereitschaftscheck im Rahmen.** Haken, Kreuz oder „?“ mitten im Knopf; das Ergebnis bleibt ein paar Sekunden stehen.

**Treffer und Wiederbelebung.** Wer getroffen wird, blitzt kurz rot auf; wer gerade wiederbelebt oder beschworen wird, steht unter dem Namen. Alles einzeln abschaltbar unter Gruppenrahmen → Allgemein.

### Technisch

- Heilung/Schild: zwei Balken (`UIKit.NewBar`) so breit wie der
  Lebensbalken, links an der Kante seiner Füllung bzw. der Heilfüllung,
  in einer Klammer (`SetClipsChildren`) über dem Lebensbalken. Wert und
  Höchstwert gehen unverändert an den Client (`UnitGetIncomingHeals`,
  `UnitGetTotalAbsorbs`, `UnitHealthMax`) – Lua rechnet nie mit
  geheimen Zahlen. Ohne Wert kein Balken.
- Rolle aus `UnitGroupRolesAssigned` (ohne zugewiesene Rolle kein
  Symbol), Krone aus `UnitIsGroupLeader`, Bereitschaft aus
  `GetReadyCheckStatus`; Zielmarkierung wandert nach oben rechts.
- Status: `UnitHasIncomingResurrection` → „Wird belebt“,
  `C_IncomingSummon.HasIncomingSummon` → „Beschwörung“, vor „Tot“.
- Treffer: `UNIT_COMBAT` mit Aktion `WOUND` (die Zahl wird nicht
  gelesen) lässt eine rote Fläche 0,35 s ausklingen. Ob der Beta-Client
  `UNIT_COMBAT` an Addons gibt, ist nicht gemessen.
- Eigene Grafiken `icon_tank`, `icon_dps`, `icon_leader`, `icon_check`
  (`make_ui_media.py`); Heiler nutzt `icon_plus`, „nicht bereit“
  `icon_close`. Farben in `core/ui.lua`. `K.Border` kann jetzt `SetAlpha`.

## [6.3.2.3] – 2026-09-26

**Kein Lua-Fehler mehr in der Gruppe.** Wechselte ein Gruppenmitglied oder dessen Begleiter die Fraktion, meldeten die Namensplaketten einen Fehler („unit tokens are not allowed“). Behoben.

### Technisch

- `UNIT_FACTION` kommt für jede Einheit; der Behandler fragte
  `C_NamePlate.GetNamePlateForUnit` auch mit `partypet4`, und der
  Beta-Client wirft bei Gruppen-/Schlachtzugskennungen („Raid<n>/Party<n>
  unit tokens are not allowed“, 14× in BugSack). Jetzt nur für
  `nameplateN` (`NP.IsPlateToken`), und der Aufruf steht in `pcall` –
  auch in `Attach`.

## [6.3.2.2] – 2026-09-26

**„zZ“ statt Mond.** Beim Ausruhen im Gasthaus oder in der Stadt zeigt der Spielerrahmen jetzt ein schlichtes „zZ“.

### Technisch

- Ruhe als Text (`UIKit.NewText`, 13 px, Farbe `stateRest`) statt der
  Grafik `icon_rest.tga`; die Grafik und ihre Form in `make_ui_media.py`
  sind entfernt. Kampf bleibt `icon_combat.tga`.

## [6.3.2.1] – 2026-09-26

**Kampf und Ruhe am Spielerrahmen.** Oben links am Rahmen: gekreuzte Schwerter im Kampf (leicht pulsierend), eine Mondsichel beim Ausruhen im Gasthaus oder in der Stadt. Abschaltbar unter Einheitenrahmen → Spieler.

**Deine Stufe im Spielerrahmen.** Vor dem Namen, wie beim Ziel.

**Eingabezeile wirklich erst mit Enter.** Die halbdurchsichtige Leiste unter dem Chat ist weg, solange du nicht schreibst; dort steht die Infozeile.

### Technisch

- Chat: 6.3.2.0 stellte die CVar `chatStyle` auf `im` – im Beta-Client
  ohne Wirkung, die inaktive Zeile stand weiter mit 0,35 Deckkraft da.
  Jetzt nur Deckkraft (`CH.UpdateEditState`, `CH.HookEdit`): nicht
  geschrieben = 0 (ein Haken auf `SetAlpha` hält das gegen das Spiel),
  beim Schreiben = 1; die Infozeile umgekehrt. Gezeigt und verborgen
  wird die Zeile weiter vom Spiel, die CVar wird nicht mehr angefasst.
- Spielerrahmen: Standardtext links `levelname`; `player_stateIcon` mit
  eigenen Grafiken `icon_combat`/`icon_rest` (`make_ui_media.py`),
  Farben `stateCombat`/`stateRest` in `core/ui.lua`. Kampf
  (`UnitAffectingCombat`) geht vor Ruhe (`IsResting`); Ereignisse
  `PLAYER_REGEN_*`, `PLAYER_UPDATE_RESTING`.

## [6.3.2.0] – 2026-09-26

**Debuffs mittig und rechts über der Plakette.** Bei „mittig“ standen die Symbole des Spiels unter der Namensplakette; jetzt stehen sie darüber, über dem Namen.

**Eingabezeile erst mit Enter.** Die Zeile zum Schreiben erscheint erst, wenn du Enter drückst, und verschwindet danach wieder; darunter bleibt die Infozeile frei. Abschaltbar unter Chat → Eingabezeile.

**Haltungsleiste passt sich an.** Sie ist so breit wie die Haltungen deiner Klasse und wächst mit, wenn du eine neue lernst – keine leere Fläche mehr neben zwei Knöpfen. Größe, Abstand, Anordnung, Fläche und „nur bei Maus“ stellst du wie bei jeder Leiste unter Aktionsleisten → Leisten → „Haltungen“ ein.

### Technisch

- `LayoutBar`: für `StanceButton` begrenzt `GetNumShapeshiftForms()` die
  Zahl der Plätze (nur, wenn der Client eine Zahl > 0 nennt; sonst gilt
  die Einstellung). `UPDATE_SHAPESHIFT_FORMS` ordnet nach dem Kampf neu.
- Plaketten: `AlignGameAuras` setzt `DebuffListFrame` an die
  WeintCodex-Plakette (`BOTTOM` → `TOP`, rechts `BOTTOMRIGHT` →
  `TOPRIGHT`), über dem Namen, Versatz im Maßstab der Symbole des
  Spiels. 6.3.1.9 setzte sie an die Unterkante des Aurenrahmens des
  Spiels – der reicht bis unter die Plakette.
- Chat: `editOnEnter` (Standard an) setzt die CVar `chatStyle` auf `im`
  – die Einstellung „Chatstil“ des Spiels, kein eigenes Verstecken der
  Eingabezeile (sie trägt geschützte Befehle). Außerhalb des Kampfes;
  ausgeschaltet stellt sie nur zurück, was WeintCodex in dieser Sitzung
  selbst geändert hat. Die CVar steht in der Konfiguration des Spiels und
  übersteht deshalb auch in der Beta das Neuladen.

## [6.3.1.9] – 2026-09-26

**Name in der Namensplakette.** Unter Namensplaketten → Texte → „Name steht“: über der Plakette, im Balken links mit Stufe davor oder im Balken mittig. Die Textplätze darunter lassen sich weiter einzeln belegen, neu auch mit „Stufe und Name“.

**Debuffs links, mittig oder rechts.** Unter Namensplaketten → Auren → Ausrichtung. Bei den Symbolen des Spiels ist das ein Versuch – /wcui auren sagt, ob das Spiel es annimmt.

**Leere Aktionsplätze sichtbar.** Die Plätze einer Leiste stehen jetzt auch leer dezent da, nicht erst beim Ziehen eines Zaubers. Wie bisher einstellbar unter Aktionsleisten → Leere Plätze.

### Technisch

- Plaketten: Textart `levelName` (Stufe in ihrer Farbe vor dem Namen,
  `SetFormattedText`, der Name darf geheim sein). „Name steht“ ist eine
  Voreinstellung über `textTop/Left/Center/Right` (`NP.NamePlace`,
  `NP.SetNamePlace`), kein eigener gespeicherter Wert. Steht ein Name
  links oder rechts im Balken, bekommt diese Seite 70 % der Breite; die
  Mitte schrumpft auf 55 %, wenn links oder rechts Text steht. Das
  Aufhellen bei Ziel/Maus gilt jedem Platz mit Namen, nicht nur oben.
- `auraAlign` (left | center | right). Eigene Symbole: Anker und
  Wachstumsrichtung; mittig steht der Block, weniger Symbole als Plätze
  beginnen links in ihm. Symbole des Spiels: links unverändert; sonst
  wird `AurasFrame.DebuffListFrame` an Mitte bzw. rechte Kante gesetzt
  (nur gesetzt, nie gelesen, in `pcall`) – ob die Liste so heißt und mit
  dem Inhalt wächst, ist nicht gemessen; `/wcui auren` nennt das Ergebnis.
- Aktionsleisten: `emptySlots` Standard `faint` statt `hide`; leere
  Plätze deutlicher (Rand 60 %, Grund 35 %).

## [6.3.1.8] – 2026-09-26

**Reiter rechts am Charakterfenster im neuen Stil.** Kleine Kacheln statt Goldrahmen, der gewählte mit Rand im Akzent, unter der Maus heller.

**Ruf und Fertigkeiten ohne Holz.** Die Balken sind flach mit feinem Rand, die Trennlinien zwischen den Spalten und über den Listen sind weg.

**/wcui fenster sagt mehr.** Die Ausgabe nennt jetzt die Fassung von WeintCodex, wie oft das Fenster gestaltet wurde, und markiert Bilder, die eigentlich weg sein sollten.

### Technisch

- Im Beta-Test zeigte 6.3.1.7 im Charakterfenster keine Wirkung. Ob die
  Fassung nicht ankam, die zweite Stufe nicht lief oder das Spiel die
  Deckkraft zurücksetzt, ist aus dem Bild nicht zu sagen. `W.stats`
  (Läufe, ausgeblendet, „ohne Wirkung“ = Alpha nach dem Setzen nicht 0,
  letzter Fehler) und `W.Status()` stehen jetzt in `/wcui fenster`,
  dazu die Fassung und je Atlas „SOLLTE WEG SEIN“, wenn `W.HidesAtlas`
  ihn trifft und er trotzdem sichtbar ist.
- Neue Muster aus `/wcui fenster` auf Ruf und Fertigkeiten:
  `common-sidetab*`, `common-stat-bar-BG`, `common-framedivider`,
  `UI-Character-Info-ScrollLine*`. Balken bekommen einen flachen Grund
  (`plateBg`) und 1 px Rand; `CharacterFrameModeTab1..` eine Kachel,
  deren Rand dem `SelectedTexture` folgt.

## [6.3.1.7] – 2026-09-26

**Charakterfenster auch innen im neuen Stil.** Holz- und Steinhintergründe, der Klassenhintergrund hinter den Werten, die Holzbalken der Kopfzeilen, die Streifen hinter den Werten und die Metallrahmen der Ausrüstungsplätze sind weg; die Plätze sind flach mit feinem Rand wie die Aktionsknöpfe. Die Bühne des Modells bleibt.

### Technisch

- `ui/windows.lua`: `W.HIDE_ATLAS` – Atlasmuster aus `/wcui fenster`
  im Beta-Test (`UI-Character-Info-General-BG`, `-Stat-BG`,
  `-Stat-StoneBG`, `-<Klasse>-BG`, `-Title`, `-Line-Bounce*`,
  `-GearSlot`, `-Divider`, `common-insideframe`); `RaceBG` bleibt.
  `HideByAtlas` läuft bei jedem Zeigen und, solange das Fenster offen
  ist, zweimal je Sekunde über einen eigenen Kindrahmen (neue
  Listenzeilen beim Blättern und Reiterwechsel), kein Skript am Fenster
  des Spiels.
- Ausrüstungsplätze (`Character…Slot`, am Namen erkannt): Normaltextur
  unsichtbar, 1 px schwarzer Rand.

## [6.3.1.6] – 2026-09-26

**Charakterfenster im neuen Stil.** Das Fenster hinter Taste C – mit Ruf, Fertigkeiten, PvP und Abzeichen – steht auf einer Kachel statt auf Holz und Metall, ohne das runde Porträt, der Titel in der Schrift der Oberfläche. Erste Stufe: die Hülle; das Innere folgt.

**Tageszeit in jeder Ecke.** Unter Minikarte wählst du, ob die Tageszeit unten rechts, unten links, oben rechts oder oben links in der Karte sitzt.

**Addon-Knöpfe hell, zweiter Anlauf.** Die Knöpfe anderer Addons froren ihre Zeichenebene ein und blieben so unter der dunklen Kachel; jetzt liegen sie darüber.

**Neu: /wcui fenster.** Maus über ein Fenster halten und abschicken: Der Chat nennt die größten Bilder darin.

### Technisch

- Neu `ui/windows.lua` (`WeintCodex.UIWindows`), Einstellung
  `windowSkin` beim Modul „general“ (Seite „Tooltip & Fenster“).
  `W.Skin` macht nur Schmuck der Fenstervorlage durchsichtig
  (`NineSlice`, `Bg`, `Inset`, Porträt, eigene Texturen des obersten
  Rahmens; `KeepHidden`) und legt eine Kachel darunter; Teilfenster
  (`ReputationFrame`, `SkillFrame`, `TokenFrame`, PvP …) verlieren nur
  ihren Schmuck. Inhalte (Plätze, Balken, Listen, Modell) bleiben
  unberührt. Die Namen der Teilfenster auf Forever sind nicht gemessen.
- Minikarte: `dayCorner` (vier Ecken); oben rückt die Tageszeit unter
  Uhrzeit bzw. Koordinaten.
- Sammelknopf: LibDBIcon setzt `SetFixedFrameStrata`/`-Level` (MEDIUM/8);
  `SetFrameStrata` wirkte deshalb nicht, und die Liste in `DIALOG` lag
  über den Knöpfen. Die Liste steht jetzt in `MEDIUM` auf Stufe 1, die
  Knöpfe werden vor dem Setzen gelöst.
- `K.InspectWindow` (`/wcui fenster`): oberstes Fenster unter der Maus,
  sichtbare Texturen bis Tiefe 6, nach Bild zusammengefasst, größte
  Fläche zuerst.

## [6.3.1.5] – 2026-09-26

**Neuer Erfahrungsbalken.** Schmal, im Stil der Oberfläche, mit erholter Erfahrung als blasser Verlängerung. Auf Höchststufe zeigt er den beobachteten Ruf. Die goldene Leiste des Spiels ist weg.

**Nur bei Maus darüber.** Der Balken kann unsichtbar bleiben, bis die Maus darauf zeigt; die Zahlen stehen wahlweise immer, bei Maus darüber oder nie im Balken.

**Tempo je Stunde.** Die Maus über dem Balken zeigt Werte, was bis zur nächsten Stufe fehlt, erholte Erfahrung und – sobald in dieser Sitzung Erfahrung dazukam – Erfahrung je Stunde samt Schätzung bis zum Aufstieg. Einstellbar unter Aktionsleisten → Erfahrung.

### Technisch

- Neu `ui/xpbar.lua` (`WeintCodex.UIXPBar`), geladen nach
  `ui/actionbars.lua`: hängt Standardwerte (`xp*`), den Reiter
  „Erfahrung“, das Einschalten und die Einstellungen an das Modul
  „Aktionsleisten“. Ein eigener Eintrag hätte die Seitenleiste des
  Einstellungsfensters überfüllt (`load_test.lua`: 664 von 680 px).
- Balken aus `UIKit.NewBar` auf einer Kachel, Farben `xpBar`/`xpRested`
  (= Akzent: Fortschritt, wie `cast`) in `core/ui.lua`, Platz `xpbar` in
  `ui/layout.lua`, verschiebbar im Gestaltungsmodus.
- Erfahrung nur, wenn der Client sie nennt und es welche gibt; auf
  Höchststufe oder bei gesperrter Erfahrung der beobachtete Ruf
  (`C_Reputation.GetWatchedFactionData`, sonst `GetWatchedFactionInfo`),
  ohne ihn kein Balken. Tempo erst nach gemessener Erfahrung und einer
  Minute Sitzung; ein Aufstieg zählt den Rest der alten Stufe mit.
- Die Leiste des Spiels (`MainStatusTrackingBarContainer` u. a.) wird
  nur unsichtbar (`KeepHidden`) und nimmt keine Maus mehr; verschoben
  oder umgehängt wird sie nicht (Bearbeitungsmodus, vgl. 6.3.0.6).

## [6.3.1.4] – 2026-09-26

**Keine Namensplakette mehr am falschen Gegner.** Manchmal blieb eine Plakette eingefroren stehen – mit Namen, Leben und Zielleuchten eines anderen Gegners – und wanderte an den nächsten. Das ist behoben.

**Tageszeit unten rechts in der Minikarte.** Die Sonne heißt in diesem Client anders als in allen bisherigen; jetzt wird sie gefunden und sitzt über dem Gebietsstreifen.

**Questliste ganz ohne Fläche.** Deckkraft 0 % unter Questliste blendet die Fläche samt Rand und Schatten aus.

**Addon-Knöpfe und Chat-Reiter.** Addon-Knöpfe in der Kachel des Sammelknopfs bleiben voll deckend, und die Reiterzeile des Chats liegt eine Schicht über dem Chatfenster. /wcui maus nennt jetzt auch Texte, Farbflächen und die Deckkraft unter dem Zeiger.

### Technisch

- Minikarte: Die Tageszeit ist im Beta-Client `MinimapCluster.DielFrame`
  (Atlas `UI-HUD-Minimap-DayCycle`, keine Mausannahme – deshalb nannte
  `GetMouseFoci` nur `Minimap`). `MM.TimeButton` prüft ihn zuerst, die
  Namenssuche kennt zusätzlich „Diel“.
- Addon-Knöpfe in der Liste: `KeepOpaque` hält sie auf Alpha 1 (Haken
  auf `SetAlpha`, nur solange die Liste ihr Elternrahmen ist). Verdacht:
  LibDBIcon blendet Knöpfe ab, wenn die Maus nicht über der Karte steht.
  Nicht gemessen.
- Chat: `RaiseDock` setzt `GeneralDockManager` in die Schicht `MEDIUM`
  (Haken auf `SetFrameStrata`). Die Reiter blieben mit der Fläche in
  `BACKGROUND` unsichtbar; das Chatfenster steht in `LOW` drei Stufen über
  ihnen. Ebenfalls ein Verdacht, keine Messung.
- `K.UnderCursor`: auch `FontString`s (mit Text), Farbflächen, Zeichenebene
  und Deckkraft; Regionen mit Alpha 0 fallen weg; bis zu 18 Zeilen.
- Questliste: `bgAlpha = 0` blendet `WeintCodexQuestPanel` ganz aus.
- Plaketten: `Attach` löst vorher ab, was schon an derselben Einheit
  (`plates[unit]`) oder an derselben Plakette des Spiels (`byPlate`) hängt.
  Bisher überschrieb ein zweites `NAME_PLATE_UNIT_ADDED` (Neuladen: die
  Schleife in `Enable` und das Ereignis) den Eintrag, und die alte
  Plakette blieb sichtbar, ohne Updates, an der Plakette des Spiels – die
  das Spiel dem nächsten Gegner gibt.

## [6.3.1.3] – 2026-09-26

**Die Chat-Reiter sind wieder zu sehen.** Die dunkle Fläche des Chats lag über „Allgemein“ und „Kampflog“ und hat sie fast ganz verdeckt; jetzt liegt sie darunter.

**/wcui maus sieht mehr.** Neben den Rahmen, die auf die Maus reagieren, nennt der Befehl jetzt auch Bilder und Rahmen ohne Mausklick unter dem Zeiger, samt Bilddatei.

### Technisch

- Chat: Die eigene Fläche (`d.back`, Kind des Chatrahmens) stand seit
  6.3.0.9 in `LOW` eine Stufe unter den Reitern. `/wcui chat` im
  Beta-Test zeigte sie auf `LOW/5` (Stufe des Chatrahmens), die Reiter auf
  `LOW/2`: Das Spiel hebt die Stufe, und die Reiterzeile (`d.strip`, Alpha
  bis 0,75) lag über den Reitern. `CH.PinBack` setzt sie jetzt in die
  Schicht `BACKGROUND`, hält sie mit `SetFixedFrameStrata`/
  `SetFixedFrameLevel` und setzt sie nach jedem `SetFrameStrata` des
  Chatrahmens neu.
- `K.UnderCursor`: alle sichtbaren Rahmen aus `EnumerateFrames` und deren
  Texturen, die die Mausposition überdecken, nach Fläche sortiert (die
  kleinsten zuerst), mit Atlas oder Bilddatei. `/wcui maus` zeigt die
  ersten zehn. Anlass: Über der Tageszeit-Sonne meldete `GetMouseFoci`
  nur `Minimap`.

## [6.3.1.2] – 2026-09-26

**Addon-Knöpfe in voller Helligkeit.** In der aufgeklappten Kachel des Sammelknopfs lagen die Knöpfe hinter deren dunkler Fläche; jetzt liegen sie darüber.

**Tageszeit wird breiter gesucht.** Heißt sie in diesem Client anders als erwartet, findet WeintCodex sie jetzt auch über die Rahmen an der Minikarte.

**Neu: /wcui maus.** Maus über ein Ding am Bildschirm halten und /wcui maus abschicken: Der Chat nennt Name, Elternrahmen und Anker aller Rahmen darunter.

### Technisch

- Minikarte: Addon-Knöpfe setzen ihre Schicht selbst (LibDBIcon: `MEDIUM`);
  unter der Liste (`DIALOG`) lag deren Kachel über ihnen. `MM.LayoutBag`
  gibt ihnen Schicht und Stufe + 2 der Liste. Ist `addonBag` aus, hängt
  `ColumnButtons` sie von der versteckten Liste zurück an die Karte.
- `MM.TimeButton` sucht nach den drei Namen zusätzlich die Kinder von
  `Minimap` und `MinimapCluster` nach „GameTime“/„DayNight“ im Namen
  (`GetDebugName`).
- `K.Describe` (aus `ui/chat.lua` nach `ui/kit.lua` gezogen, nennt
  Elternrahmen jetzt per `GetDebugName`) und `K.InspectMouse` für
  `/wcui maus`: alle Rahmen aus `GetMouseFoci` mit Elternkette und Ankern,
  alles in `pcall`.

## [6.3.1.1] – 2026-09-26

**Ein Knopf für alle Addons an der Minikarte.** Unten links neben der Minikarte sitzt ein Knopf mit neun Punkten; ein Klick klappt alle Addon-Knöpfe in einer Kachel auf, ein zweiter klappt sie wieder zu. Kartenmarkierungen anderer Addons (Wegpunkte, Fundorte) bleiben auf der Karte. Abschaltbar unter Minikarte → „Addon-Knöpfe sammeln“.

**Tageszeit unten rechts.** Die Tageszeit-Sonne (zugleich der Kalender) steht unten rechts in der Karte, über dem Gebietsstreifen.

**Genauere Chat-Prüfung.** /wcui chat nennt jetzt auch Textfarbe, laufende Blendanimationen und ob die Andockleiste ihre Reiter abschneidet.

### Technisch

- Minikarte: `addonBag` – `MM.AddonButtons` sammelt nur LibDBIcon-Knöpfe
  (`LibStub("LibDBIcon-1.0").objects` und Kinder der Karte namens
  `LibDBIcon10_*`), gezeigte, nach Namen sortiert, und hängt sie in eine
  Kachel über dem Sammelknopf (vier je Reihe). Die breite Suche aus
  6.3.1.0 (jeder kleine Knopf) ist zurückgenommen: sie hätte
  Kartenmarkierungen anderer Addons eingesammelt. `MM.TimeButton`
  (`GameTimeFrame`, sonst `MinimapCluster.GameTimeFrame`) unten rechts in
  der Karte, nicht mehr in der Spalte.
- `/wcui chat`: Textfarbe von Reiter 1, Animationsgruppen (laufend?) von
  Reiter und Text, `DoesClipChildren` von Andockleiste, Chatfenster und
  Elternrahmen, Unterkanten.
- `load_test.lua`: Sammelknopf (Addon-Knopf hinein, Wegpunkt nicht, Klick
  klappt auf), Tageszeit unten rechts, Spalte ohne beides.

## [6.3.1.0] – 2026-09-26

**Minikarte: alle Knöpfe neben die Karte.** Die Tageszeit-Sonne und Knöpfe anderer Addons lagen mitten auf der Karte, weil sie auf keiner festen Liste standen. Jetzt kommt jeder kleine Knopf auf oder an der Karte in die Spalte links daneben – reicht die Höhe nicht, in eine zweite Spalte.

**Chat-Prüfung.** /wcui chat schreibt in den Chat, was WeintCodex über Chatfenster, Reiter, Knöpfe und Eingabezeile sieht. Die Reiter blieben im Beta-Test unsichtbar, und ohne diese Auskunft wäre jeder weitere Versuch geraten.

### Technisch

- Minikarte: `ColumnButtons` nimmt außer der festen Liste jeden
  gezeigten `Button` von 10–48 px unter `Minimap`, `MinimapCluster`,
  `MinimapBackdrop` und `MinimapCluster.MinimapContainer` auf (ohne
  Zoomknöpfe und eigene Rahmen). Mehrspaltig, wenn die Kartenhöhe nicht
  reicht. In der ersten Minute alle fünf Sekunden neu (Addons legen
  Knöpfe spät an).
- Chat: `UIChat.Inspect` / `/wcui chat` – Zustand von Chatfenster 1,
  eigener Fläche, Reitern 1–4, Andockleiste, Knöpfen, Knopfleiste,
  Eingabezeile und Infozeile (gezeigt, sichtbar, Alpha, wirksames Alpha,
  Schicht/Stufe, Lage, Elternrahmen).
- `load_test.lua`: Addon-Knopf in der Spalte, großer Rahmen nicht;
  `/wcui chat` antwortet.

## [6.3.0.9] – 2026-09-25

**Chat: Reiter sichtbar, keine Bildlaufleiste.** Die Reiter sind wieder zu sehen – die WeintCodex-Fläche lag über ihnen statt darunter. Die halbdurchsichtige Bildlaufleiste und der Pfeil nach unten am rechten Rand sind weg; blättern geht mit dem Mausrad (abschaltbar).

**Tooltip im neuen Design.** Die Hinweisfenster sind eine Kachel wie der Rest der Oberfläche. Spielernamen stehen in Klassenfarbe, der Rand leuchtet in Klassenfarbe bzw. bei Gegenständen ab „selten“ in ihrer Qualität, der Lebensbalken ist flach und angedockt. Einstellbar unter Allgemein → Tooltip.

**Minikarte ohne leeren Platz.** Die Karte rückt nach oben, wo die ausgeblendete Kopfleiste des Spiels stand. Eine zweite Koordinatenzeile, die nicht von WeintCodex stammt, wird ausgeblendet.

### Technisch

- Chat: die Kachel liegt auf einem eigenen Kindrahmen eine Stufe unter
  Chatrahmen und Reiter (`SetFrameLevel(min(cf, tab) - 1)`). Auf dem
  Chatrahmen selbst deckte sie die Reiter, die eine Stufe tiefer stehen.
  `hideScrollBar`: `ScrollBar`, `ScrollToBottomButton` auf Alpha 0 per
  `SetAlpha`-Haken, keine Maus.
- Neu: `ui/tooltip.lua` (`WeintCodex.UITooltip`), Einstellungen beim
  Modul „general“ (Seite „Tooltip“) – ein eigenes Modul hätte die
  Seitenleiste überfüllt. Kachel als Kindrahmen unter dem Tooltip,
  `NineSlice` auf Alpha 0, `TooltipDataProcessor.AddTooltipPostCall` für
  Einheit (Klassenfarbe, nur bei offenem `unit`/`class`) und Gegenstand
  (Qualität ≥ 2). `GameTooltipStatusBar` flach, 5 px, mit Rand. Kein
  Text wird gelesen.
- Minikarte: `atTop` setzt `Minimap` an `MinimapCluster` TOPRIGHT
  (Haken auf `SetPoint` holt sie zurück). `hideOtherCoords`: sucht im
  Kartenbereich (drei Ebenen) Schriften, die wie Koordinaten aussehen und
  nicht von WeintCodex sind, und blendet sie aus; in der ersten Minute
  alle fünf Sekunden.
- `load_test.lua`: Bildlaufleiste, Tooltip, Minikarte oben, fremde
  Koordinaten.

## [6.3.0.8] – 2026-09-25

**Der Zauberbalken im neuen Kleid.** Der Zaubername steht wieder da (das Spiel lieferte einen leeren Anzeigetext). Der eigene Zauberbalken in der Mitte ist größer (20 px hoch, 240 breit, einstellbar), das Symbol steht abgesetzt mit eigenem Rand, eine helle Kante läuft am Ende der Füllung mit, und rot am Ende zeigt die Latenz: ab da darfst du den nächsten Zauber schon drücken.

**Mikromenü und Taschenleiste nur bei Maus darüber.** Unter Aktionsleisten → Anordnung stellst du beide auf „Nur bei Maus darüber“: unsichtbar, bis die Maus in die Nähe kommt, dann blenden sie weich ein. Anklicken geht auch unsichtbar.

### Technisch

- Aktionsleisten: `microShow`, `bagsShow` (`always` | `mouseover`) über
  dieselbe Blende wie die Leisten (`Faded()` sammelt Leisten, Mikromenü,
  Taschenleiste samt Fläche). Mausprüfung mit 6 px Luft
  (`IsMouseOver(6, -6, -6, 6)`). Zurück auf „Immer“: Mikromenü und
  Taschen bekommen Alpha 1 von hier (sie hängen nicht an „Ruhe und
  Kampf“).
- Zauberbalken (`ui/castbar.lua`): Text = Zaubername (`UnitCastingInfo`
  Wert 1), nicht der Anzeigetext (Wert 2 kam im Beta-Client leer).
  Symbol auf eigenem Rahmen mit Rand, 3 px abgesetzt; Grund und Rand nur
  am Balken. Kante (`castSpark`) an der Füllung verankert, läuft also
  auch mit `SetTimerDuration`. Latenz (`castLatency`, `style.latency`):
  Weltlatenz aus `GetNetStats` im Verhältnis zur Zauberdauer, nur mit
  offenen Zeiten, nicht bei Kanalzaubern. Einheitenrahmen:
  `playerCastHeight` 20, `playerCastWidth` 240, `playerCastLatency`.
- `load_test.lua`: Mikromenü/Taschen aus, Maus darüber, zurück auf
  „Immer“; Zauberbalken mit Name, Kante, Latenz.

## [6.3.0.7] – 2026-09-25

**Schadensanzeige: Aufschlüsselung wie bei Details.** Klick auf einen Namen in der Schadensanzeige öffnet daneben ein eigenes Fenster: Gesamt, je Sekunde, Anteil und Rang, darunter jeder Zauber mit Balken, Summe, Wert je Sekunde und Anteil. Oben schaltest du zwischen Schaden, Heilung und erlittenem Schaden desselben Spielers um, die Pfeile blättern zum nächsten. Es läuft im Kampf live mit; Esc oder ein zweiter Klick schließt.

**Der Chat im neuen Kleid.** Die Reiter bleiben sichtbar – das Spiel hatte sie trotz Einstellung ausgeblendet. Unter dem Chat steht eine Infozeile wie bei ElvUI: Uhrzeit, Gold, freie Taschenplätze, Haltbarkeit, Bildrate und Latenz; beim Schreiben liegt die Eingabezeile darüber. Klick auf die Uhrzeit öffnet den Kalender, auf Gold oder Taschen die Taschen.

**Taschenleiste im Stil der Aktionsleisten.** Die Taschenplätze unten rechts sind flach mit feinem Rand und stehen auf einer Fläche, wie die Aktionsleisten – die goldenen Rahmen sind weg.

### Technisch

- Schadensanzeige: `DM.OpenBreakdown(w, src)` (Zeile `OnMouseUp`),
  `DM.RefreshBreakdown` im Takt von `DM.Refresh`, `DM.StepBreakdown`.
  Spieler über GUID, sonst Namen wiedergefunden (`SameSource`), damit der
  Wechsel der Messart denselben Spieler zeigt. Zauber über
  `DM.Spells`; je Sekunde aus `amountPerSecond` des Zaubers, sonst aus
  der Kampfdauer (nur offene Werte). `UISpecialFrames` für Esc.
  Beispielzauber `DM.TEST_SPELLS` für den Testmodus.
- Chat: Haken auf `SetAlpha` jedes Reiters (die `CHAT_FRAME_TAB_*_NOMOUSE_ALPHA`-
  Werte wirkten im Beta-Client nicht). Infozeile `WeintCodexChatInfo`
  (`infoBar`): `GetMoney`, `C_Container.GetContainerNumFreeSlots`,
  `GetInventoryItemDurability`, `GetFramerate`, `GetNetStats` – geheim
  oder fehlend → „–“. Die Eingabezeile von Fenster 1 liegt darüber und
  blendet sie beim Schreiben aus.
- Aktionsleisten: `bagsSkin` – die Taschenknöpfe durch dieselbe
  Umgestaltung wie die Aktionsknöpfe, `IconBorder` aus, offene Tasche
  flach im Akzent, Kachel hinter `BagsBar`.
- `load_test.lua`: Aufschlüsselung, Infozeile, Taschenleiste.

## [6.3.0.6] – 2026-09-25

**Aktionsleisten verschiebst du wieder im Bearbeitungsmodus des Spiels.** Das Spiel stapelt Leiste 2, Haltungs- und Begleiterleiste auch im Kampf selbst neu, etwa wenn dein Begleiter verschwindet – nachdem WeintCodex die Leisten verschoben hatte, blockierte das Spiel diesen eigenen Schritt und meldete einen Fehler. Verschieben geht jetzt nur noch im Bearbeitungsmodus des Spiels (Esc → Bearbeitungsmodus); dort verschobene Leisten lässt das Spiel an ihrem Platz. Größe, Abstand, Reihen und Anzahl der Knöpfe stellst du weiter unter Aktionsleisten → Leisten ein.

### Technisch

- Beta-Test: `ADDON_ACTION_BLOCKED` in `SetPointBase`, aufgerufen aus
  `EditModeManager:UpdateBottomActionBarPositions` ← `PetActionBar:Update`
  (Begleiterleiste verschwindet im Kampf). Das Spiel stapelt die unteren
  Leisten in Standardlage selbst, auch im Kampf; nach dem Verschieben
  durch WeintCodex (6.3.0.4) und dem Anker-Haken (6.3.0.5) lief dieser
  Aufruf verunreinigt.
- Zurückgenommen: Aktionsleisten im Gestaltungsmodus (`ab_<n>`), der
  `SetPoint`/`SetPointBase`-Haken und `RegisterMover`-Option `external`.
  `ui/kit.lua` steht wieder wie in 6.3.0.0.
- Bleibt: die Anordnung der Knöpfe je Leiste (`layout = "wc"`) – ob auch
  sie im Kampf etwas blockieren lässt, ist nicht geprüft; `layout =
  "game"` schaltet sie ab.
- `load_test.lua`: keine Aktionsleiste im Gestaltungsmodus.

## [6.3.0.5] – 2026-09-25

**Verschobene Aktionsleisten bleiben, wo du sie hinstellst.** Leiste 2 und 3 stehen im Spiel in einem Bereich, den das Spiel selbst ordnet, sobald sich unten etwas ändert – etwa die Erfahrungsleiste. Dabei rückte es eine verschobene Leiste alle paar Minuten ein Stück zur Seite. Jetzt kommt sie jedes Mal sofort an ihren Platz zurück.

### Technisch

- `UIKit.RegisterMover(…, { external = true })`: Haken auf `SetPoint` und
  `SetPointBase` des fremden Rahmens. Setzt das Spiel einen Rahmen mit
  eigenem Platz neu (verwalteter Bereich unten, `UIParent_ManageFramePositions`),
  setzt WeintCodex ihn einen Augenblick später zurück (`C_Timer.After(0)`,
  nie im Kampf). `m.applying` verhindert, dass der eigene Anker den Haken
  auslöst. Vorher kam er nur nach `ApplySystemAnchor` zurück.
- `load_test.lua`: ein fremder Anker bringt die Leiste zurück.

## [6.3.0.4] – 2026-09-25

**Aktionsleisten einstellen wie bei EllesmereUI.** Unter Oberfläche → Aktionsleisten → Leisten stellst du für jede Leiste Symbolgröße, Abstand, Knöpfe je Reihe und Anzahl ein, dazu die Fläche und „Nur bei Maus darüber“. Verschieben geht im Gestaltungsmodus, ein Doppelklick auf eine Leiste öffnet ihre Einstellungen, Rechtsklick gibt sie dem Bearbeitungsmodus des Spiels zurück. Leisten ohne belegten Knopf bekommen keine leere Fläche mehr.

### Technisch

- `ui/actionbars.lua`: `layout` (`wc` Standard, `game`). Je Leiste flach
  `b<n>_size|spacing|perRow|count|backdrop|show`. `AB.LayoutAll` setzt
  außerhalb des Kampfes Größe und Anker der Knöpfe (an ihrer eigenen
  Leiste) und schneidet die Leiste auf ihre Knöpfe zu; Knöpfe jenseits der
  Anzahl: Alpha 0, keine Maus (`AB.cut`). Haken auf `UpdateGridLayout`/
  `Layout` ordnen nach dem Spiel neu. „Nur bei Maus darüber“: eigene
  Blende, solche Leisten nimmt `UIPresence` aus. Fläche: bei eigener
  Anordnung auf der Leiste, sonst gemessen; ohne belegten Knopf keine.
- `UIKit.RegisterMover(…, { external = true, onReset })`: Rahmen, die sonst
  der Bearbeitungsmodus stellt – kein Standardplatz, Position als linke
  untere Ecke zu UIParent, Rechtsklick → `onReset`
  (`ApplySystemAnchor`). Leisten als `ab_<n>` im Gestaltungsmodus,
  Doppelklick öffnet ihre Seite.
- **Ungeprüft im Spiel**, vor allem: ob das Anordnen der Knöpfe des Spiels
  Taint im Kampf erzeugt.
- `load_test.lua`: Anordnung, Zuschnitt, ausgeblendete Knöpfe, Maus
  darüber, fremde Rahmen im Gestaltungsmodus, Seite „Leisten“.

## [6.3.0.3] – 2026-09-25

**Jede Aktionsleiste steht auf einer eigenen Fläche.** Eine dunkle Kachel mit feinem Rand hinter den Knöpfen, die jeder Anordnung aus dem Bearbeitungsmodus folgt. Tastenkürzel oben rechts, Stapelzahl unten rechts, die Blätterpfeile neben Leiste 1 sind weg (Umblättern weiter mit Umschalt+Mausrad). Beides unter Aktionsleisten → Leisten abschaltbar.

**Keine Auren-Prüfung mehr im Chat.** Die Debuffs auf den Plaketten sind bestätigt; /wcui auren gibt die Auskunft weiter auf Wunsch und sagt ehrlich „nicht messbar“, wo das Spiel die Symbole geheim hält.

### Technisch

- Aktionsleisten: `barBackdrop` – `UIKit.Kachel` auf einem Rahmen, der
  Kind der Leiste ist (blendet mit Ruhe/Kampf ab) und an der linken
  oberen und rechten unteren sichtbaren Taste verankert wird
  (`AB.UpdateBackdrops`, nur außerhalb des Kampfes, bei Weltbetreten und
  nach dem Bearbeitungsmodus). Unmessbare Knöpfe → keine Fläche.
  `hidePaging` (`AB.HidePaging`, über `AB.KeepHidden`). HotKey/Count/Name
  an festen Plätzen.
- Auren: Beta-Test zeigt, dass `C_UnitAuras.GetAuraDataByIndex` im Kampf
  für Addon-Code gesperrt ist („Auras cannot be accessed when secret“) –
  der alte Weg (eigenes Lesen) kann im Kampf nichts. `Visible` gibt `nil`
  statt „0 sichtbar“, wenn der Client die Container-Knöpfe nicht messen
  lässt; die Selbstprüfung urteilt dann nicht (vorher hätte sie auf den
  alten Weg umschalten können). `UIAuras.AUTO_REPORT = false`.
- `load_test.lua`: Fläche, Schalter, unmessbare Knöpfe, Blätterpfeile.

## [6.3.0.2] – 2026-09-25

**Aktionsleisten mit einem Rahmen.** Der innere Rahmen des Spiels um jedes Symbol bleibt weg – das Spiel hatte ihn bei jedem Aktualisieren neu gesetzt. Das Symbol füllt den Knopf, darum liegt nur noch eine feine Kante.

**/wcui auren funktioniert wieder.** Die Auren-Prüfung brach an Werten ab, die das Spiel geheim hält, und schrieb dabei Lua-Fehler – jetzt steht dort „?“.

### Technisch

- Aktionsleisten: `NormalTexture` (und `SlotArt`, `SlotBackground`,
  `IconMask`, `Border` …) über `AB.KeepHidden` – ein
  `hooksecurefunc`-Haken auf `SetAlpha` und auf `SetNormalAtlas`/
  `SetNormalTexture` des Knopfs hält sie auf Alpha 0. Symbol und
  Abklingspirale auf die ganze Knopffläche (nur außerhalb des Kampfes).
- Auren-Prüfung: die Knöpfe des AuraContainers sind im Beta-Client
  verboten oder haben geheime Breiten („secret number“, „forbidden
  object“) – `IsForbidden`, `pcall`, `UIKit.Plain`; je Objekt eine Zeile,
  auch wenn sie nicht lesbar ist. `/wcui auren` brach daran ab.
- `load_test.lua`: beide Fälle.

## [6.3.0.1] – 2026-09-25

**Debuffs stehen an ihrem Platz, ohne Lua-Fehler.** Die Debuff-Symbole der Plakette des Spiels bleiben, wo das Spiel sie hinsetzt – WeintCodex blendet nur den Rest der Spielplakette aus. Der weiße Balken über dem Namen und der Fehler „Can't measure restricted regions“ sind weg.

### Technisch

- Plaketten, `auraSource = "game"`: kein Umhängen mehr. 6.3.0.0 las die
  Anker des Aurenrahmens (`GetPoint`) – im Beta-Client verboten
  („Can't measure restricted regions“, Taint), und umgehängt zeichnete er
  einen weißen Balken. Jetzt bleibt der Blizzard-UnitFrame sichtbar
  (Alpha 1), alle Kinder und Regionen außer dem Aurenrahmen gehen auf
  Alpha 0; setzt das Spiel eine Deckkraft zurück, blendet ein
  `hooksecurefunc`-Haken wieder aus und merkt sich den neuen Wert fürs
  Zurückgeben. Kein Anker wird gelesen oder gesetzt. Beantwortet der
  Client `GetChildren`/`GetRegions` nicht, bleibt es beim Ausblenden der
  ganzen Plakette (wie `own`).
- `load_test.lua`: kein Ankerlesen, Symbole bleiben am UnitFrame, Rest
  ausgeblendet, Rückgabe beim Freigeben und beim Wechsel auf `own`.

## [6.3.0.0] – 2026-09-25

Antworten auf den vierten Beta-Test.

**Der Zielrahmen ist beim Anklicken sofort gefüllt.** Manchmal erschien er als weißer Balken ohne Namen – er wurde sichtbar, bevor er seine Werte bekam.

**Debuffs auf den Namensplaketten kommen jetzt vom Spiel selbst.** WeintCodex hängt die Debuff-Symbole der Plakette des Spiels an die eigene Plakette. Die eigenen Symbole bleiben unter Namensplaketten → Auren wählbar. Beim ersten Kampf mit einem Ziel schreibt WeintCodex einmal eine kurze Auren-Prüfung in den Chat – ein Screenshot davon hilft bei der Fehlersuche.

**Der Chat ist eine ruhige Fläche.** Reiterzeile oben mit feiner Linie, die Reiter bleiben sichtbar, die Knöpfe des Spiels stehen klein rechts in der Reiterzeile, die Eingabezeile sitzt bündig darunter.

**Die Schadensanzeige kann mehr.** Klassensymbole, Anteil in Prozent, deine eigene Zeile immer sichtbar und markiert, Maus über einer Zeile zeigt die Zauber dieses Spielers, und der Zeitraum schaltet auch auf frühere Kämpfe. Die unsinnige Kampfdauer („70889:57“) ist weg.

**Rahmen verschieben im Gestaltungsmodus.** Das Einstellungsfenster schließt sich von selbst, oben erscheint eine Leiste mit Testdaten, Raster, Einrasten, Zurücksetzen und „Fertig“. Rahmen anklicken, mit den Pfeiltasten genau schieben (Umschalt: 8), Doppelklick öffnet seine Einstellungen, Esc beendet – und das Fenster ist wieder da.

**Aktionsleisten ohne leere Kästen.** Leere Plätze sind weg und erscheinen nur, wenn du einen Zauber ziehst. Flache Hervorhebung, ein leichter Schatten am Symbol, die Abklingzahl in der WeintCodex-Schrift, kein Reichweitenpunkt mehr.

### Technisch

- Einheitenrahmen: `RefreshUnit` zeichnet, sobald die Einheit existiert
  (nicht erst, wenn der Rahmen sichtbar ist), und `OnShow` zeichnet noch
  einmal. Ursache des weißen Zielrahmens: UnitWatch zeigt den Rahmen erst
  nach `PLAYER_TARGET_CHANGED`.
- Plaketten: `auraSource` (`game` Standard, `own`). `game` hängt
  `UnitFrame.AurasFrame` (bzw. `BuffFrame`) der Plakette des Spiels an
  unsere, meldet am UnitFrame nur `UNIT_AURA` wieder an, holt den Rahmen
  per Haken zurück, wenn das Spiel Anker oder Elternrahmen neu setzt, und
  gibt ihn beim Freigeben mit den ursprünglichen Ankern zurück.
  `gameAuraScale`. `UIAuras.AUTO_REPORT`: einmal je Sitzung vier
  Sekunden nach Kampfbeginn mit Ziel die Zeilen von `/wcui auren`
  (solange der Container-Weg nicht bestätigt ist); jetzt mit der
  Plakette des Ziels. **Im Spiel ungeprüft.**
- Chat: Kachel über Reiter und Text (Grund, Reiterzeile, Linie, Rand,
  Schatten), `buttons = "tabrow"`, `tabsVisible` setzt
  `CHAT_FRAME_TAB_*_NOMOUSE_ALPHA`, Eingabezeile bündig.
- Schadensanzeige: `classIcons` (`CLASS_ICON_TCOORDS`), `showPercent`
  (nur offene Zahlen; Summe vom Client oder selbst gezählt), `pinSelf`
  (`isLocalPlayer`/GUID), Tooltip mit `GetCombatSessionSourceFromType/
  FromID` → `combatSpells`, Zeitraum über `GetAvailableCombatSessions`
  (`GetCombatSessionFromID`), Kampfdauer nur unter sechs Stunden.
- Gestaltungsmodus (`ui/editmode.lua`): Leiste, Raster, Einrasten
  (`UIKit.SnapOffset`), Auswahl, `UIKit.NudgeMover`, Doppelklick →
  Einstellungsseite, Esc; Fenster zu und wieder auf.
- Aktionsleisten: `emptySlots` (ausblenden, beim Ziehen über
  `ACTIONBAR_SHOWGRID` sichtbar), `iconShade`, Hervorhebung/gedrückt/
  aktiv flach, `cooldownFont` (`SetCountdownFont`), `hideRangeDot`.
- `load_test.lua`: alle sechs Punkte.

## [6.2.0.0] – 2026-09-24

UI 2.0, Phase 2: das Cockpit – und ein neuer Anlauf bei den Debuffs.

**Debuffs: WeintCodex hilft sich jetzt selbst.** Nennt das Spiel Auren am Gegner und die Symbole erscheinen trotzdem nicht, liest WeintCodex sie selbst und sagt es einmal im Chat. /wcui auren zeigt mit einem Gegner als Ziel, was das Spiel meldet und was davon zu sehen ist; unter Namensplaketten → Auren lässt sich der Weg auch von Hand wählen.

**Spieler- und Zielrahmen reagieren wie die Plaketten.** Die Maus hellt sie auf, fehlendes Leben ist dunkel in der Balkenfarbe, und die Stufe des Ziels steht in der Farbe ihrer Schwierigkeit, Elite mit „+“. Ein Porträt ohne Modell zeigt das Bild statt eines schwarzen Kästchens.

**Kombopunkte als fünf einzelne Segmente** mittig unter der Figur.

**Kurze Tastenkürzel auf den Aktionsknöpfen:** „M4“ statt „Maustaste 4“, „S1“ statt „s-1“.

**Die Schadensanzeige ist so hoch wie ihr Inhalt.** Keine leere schwarze Fläche mehr unter einer einzigen Zeile.

**Hinrichtungsmarke auf Wunsch:** ein fester Strich im Plakettenbalken zeigt, ab wann Hinrichten wirkt (Namensplaketten → Allgemein).

### Technisch

- Auren: Der Container war 1 × 1 groß – ordnet oder beschneidet er seine
  Symbole innerhalb seiner Fläche, blieb kein Platz. Jetzt so groß wie
  alle Symbole zusammen, `SetClipsChildren(false)`. Weg umschaltbar im
  laufenden Spiel (`UIAuras.SetMode`: auto / engine / legacy).
  Selbstheilung in „Automatisch“: nennt `GetAuraDataByIndex` Auren (nur
  gezählt, kein Feld gelesen) und der Container zeigt 0,6 s später keine,
  wird für alle Objekte auf den alten Weg umgebaut und einmal gemeldet.
  `/wcui auren`: Weg, Zustand, was das Spiel am Ziel nennt, und je
  Objekt angelegte/gezeigte Symbole und Rahmengröße. **Im Spiel
  ungeprüft.**
- Kombopunkte: fünf Balken mit Bereich i-1..i, alle mit demselben Stand –
  kein Vergleich mit einem geheimen Wert.
- Einheitenrahmen: `tintedBg`, `hover`, Stufe über `LevelParts`
  (Schwierigkeitsfarbe, `+` für Elite, `??` unbekannt); 3D-Porträt setzt
  die Kamera bei `OnModelLoaded` und fällt ohne Modelldatei auf das Bild
  zurück.
- Aktionsleisten: `AB.ShortHotkey`, Haken an `UpdateHotkeys`.
- Schadensanzeige: `fitRows`.
- Plaketten: `executeMark`/`executeAt` (fester Strich, keine Rechnung mit
  dem Leben).
- `load_test.lua`: Kombosegmente, Stufe, Tastenkürzel, Höhe der
  Schadensanzeige, Hinrichtungsmarke, Auren-Weg und Selbstheilung. Die
  Attrappe merkt sich Bereich und Stand von Balken.

## [6.1.0.0] – 2026-09-24

UI 2.0, erster Teil: das Fundament aus dem neuen Konzept
(`docs/design/ui-2.0.md`) und die neuen Namensplaketten.

**Die Oberfläche hat ein neues Gesicht.** Balken mit leichtem Glanz,
weiche Schatten statt harter Kanten und eine schmale Schrift, die Namen
und Zahlen mehr Platz lässt.

**Namensplaketten, die auf dich reagieren.** Die Maus hellt eine
Plakette auf, dein Ziel leuchtet und trägt Marken links und rechts, alle
anderen treten zurück. Fehlendes Leben ist dunkel in der Farbe des
Gegners statt schwarz.

**Spieler und Ziel stehen spiegelbildlich um die Bildschirmmitte.**
Kombopunkte und dein Zauberbalken liegen mittig darunter, die Gruppe
links neben dir, die Schadensanzeige unten rechts.

**Außerhalb des Kampfes wird es ruhig.** Ohne Ziel und bei vollem Leben
treten Spielerrahmen und Leisten zurück. Ein Ziel, ein Treffer oder die
Maus holen sie sofort zurück – einstellbar unter /wcui, Reiter „Ruhe und
Kampf“.

**Testmodus: alles auf einen Blick.** /wcui test zeigt Ziel, Fokus, eine
Beispielgruppe, Zauberbalken und Schadensanzeige mit Beispielwerten –
ohne Gruppe und ohne Kampf.

### Technisch

- Konzept und Entwurf der Neugestaltung: `docs/design/ui-2.0.md`.
- Stil: `UIKit.NewBar` (Glanztextur `media/ui/bar`, Lichtkante,
  Stilwechsel erreicht alle Balken), `UIKit.Glow` (Neunteiler aus
  `media/ui/glow`/`glow_wide`, ohne `SetTextureSliceMargins` aus),
  `UIKit.Kachel`; Schalter „Weiche Schatten“. Neue Farbwerte nur in
  `core/ui.lua` (`GameColors.shadow`, `targetGlow`, `hoverFill` …).
- Schrift: IBM Plex Sans Condensed (OFL) als `Fonts.hud*`, Standard der
  Spielwelt; die breite Plex bleibt wählbar.
- Plaketten: 150 × 14, `targetStyle` (Leuchten und Marken / Rand /
  beides / nichts) statt `targetRing`, `hover` über
  `UPDATE_MOUSEOVER_UNIT` mit Takt nur während einer Hervorhebung,
  `tintedBg`, `shadow`; `nonTargetAlpha` 70, `targetScale` 110.
- `ui/layout.lua`: alle Standardpositionen an einer Stelle
  (`UIKit.Layout`); Einheitenrahmen 200 × 31, eigene Plätze für
  Kombopunkte und eigenen Zauberbalken.
- `ui/presence.lua`: Ruhe/Bereit/Kampf, nur `SetAlpha`; Spieler,
  Aktionsleisten, Schadensanzeige angemeldet.
- `ui/testmode.lua`: Beispieldaten mit Band und „Beispiel“ in der
  Schadensanzeige; endet bei Kampfbeginn.
- `load_test.lua`: Cockpit spiegelbildlich, Stil 2.0, Plaketten 2.0
  (Ziel, Maus, 70 %), Ruhe/Kampf, Testmodus. Die Attrappe merkt sich
  `SetAlpha`. **Nichts davon ist im Spiel geprüft.**

## [6.0.0.6] – 2026-09-24

Dritter Test im Beta-Client.

**Debuffs auf Namensplaketten und am Zielrahmen sollten jetzt
erscheinen.** Bisher blieben sie unsichtbar. Klappt es noch nicht,
meldet WeintCodex im Chat einmal, woran es scheitert – unter /wcui →
Namensplaketten → Auren steht dasselbe.

**Die Questliste ohne goldenes Banner.** Kopfzeilen hell in der Schrift
von WeintCodex, dahinter die dunkle Fläche.

**Chatreiter lesbar.** Die Namen werden nicht mehr abgeschnitten, der
aktive Reiter ist hell und unterstrichen.

**Der Questpfeil steht ganz oben.** Er lag mitten in den roten
Fehlermeldungen des Spiels.

**Aufgeräumte Minikarte.** Tageszeit-Symbol und WeintCodex-Knopf stehen
mit den anderen Knöpfen in der Spalte links, statt auf der Karte zu
liegen.

**Energie ist gelb.** Die Kraftleiste nahm bei manchen Klassen die
falsche Farbe. Leere Aktionsplätze sind nur noch angedeutet.

### Technisch

- Auren: Im Spiel erschienen weder auf Plaketten noch am Zielrahmen
  Symbole; die Ursache war von außen nicht zu sehen, weil jeder Schritt
  in `pcall` lief. Wahrscheinlichster Grund (nach EllesmereUI): der
  Container bekam seinen Anker erst nach `AddAuraGroup`, das Spiel
  arbeitet Auren aber nur für einen zeichenbaren Rahmen ab. Jetzt
  `SetPoint` vor der ersten Gruppe; scheitert `AddAuraGroup`, folgt ein
  vereinfachter Versuch; jeder erste Fehlschlag je Schritt geht einmal
  in den Chat und steht in `UIAuras.StatusText()` (Seite „Auren“).
  Plaketten filtern mit `INCLUDE_NAME_PLATE_ONLY` wie Blizzard.
  `load_test.lua` stellt den Container jetzt nach: `initializeFrame`
  läuft, Anker vor der Gruppe, Fehlschlag gemeldet. **Im Spiel ungeprüft.**
- Questliste: alle Texturen der Kopfzeilen über `GetRegions()` statt
  einer mit geratenem Namen; Kopfzeilen in der WeintCodex-Schrift.
- Chat: Reiterschrift bleibt die des Spiels (es misst die Breite daran).
- Minikarte: Knöpfe der Spalte melden fremdes `SetPoint` (Haken), dann
  wird neu geordnet; `LibDBIcon10_WeintCodex` gehört dazu.
- Questpfeil: Standardplatz oben (`y = -8`) statt in `UIErrorsFrame`.
- Kraftfarbe über den Namen **und** die Nummer der Kraftart
  (Einheiten- und Gruppenrahmen). Leere Aktionsplätze mit 35 % Rand und
  15 % Grund (`HasAction`).

## [6.0.0.5] – 2026-09-24

Zweiter Test im Beta-Client, und der Abgleich mit EllesmereUI.

**Keine Fehlermeldung „Font not set“ mehr beim Angreifen.** Sie kam, wenn
ein Gegner schon zauberte, während seine Namensplakette erschien.

**Der Questpfeil ist dreidimensional und zeigt mit der Farbe, wie gut du
liegst.** Grün geradeaus, gelb quer, rot in die falsche Richtung. Als
Geist zeigt er von selbst zu deiner Leiche, und nach dem Abgeben wählt
er die nächstgelegene Quest aus deinem Questlog – wenn du willst, schon
sobald die Ziele erfüllt sind.

**Die Schadensanzeige kann bis zu vier Fenster.** Jedes mit eigener
Messart und eigenem Zeitraum, dazu Kampfdauer in der Kopfzeile und
Knöpfe für neues Fenster, Leeren und Einstellungen. Pro Sekunde steht
jetzt eine runde Zahl statt vieler Nachkommastellen.

**Namensplaketten zeigen deinen Questfortschritt und die Restzeit deiner
Debuffs.** Gehört ein Gegner zu einer deiner Quests, steht links vom
Namen, wie weit du bist, etwa „8/10“. Über jedem Debuff-Symbol stehen
die verbleibenden Sekunden.

**Spieler, Ziel und Fokus zeigen ein Porträt.** Als 3D-Modell oder Bild,
einstellbar je Rahmen; beim Ziel rechts, gespiegelt zum Spieler.

**Minikarte und Chat aufgeräumt.** Koordinaten und Uhrzeit oben in der
Karte, das Gebiet unten; die Knöpfe des Spiels stehen bei Karte und Chat
in einer Spalte am Rand. Der aktive Chatreiter ist hell und
unterstrichen.

**Mikromenü unten links, Taschenleiste unten rechts, die Questliste auf
eigener Fläche.** Jeweils abschaltbar, wenn du die Anordnung des Spiels
behalten willst.

### Technisch

- „Font not set“ (7x, BugGrabber mit geheimem Stack): `ui/nameplates.lua`
  verband in `Attach` den Zauberbalken (`p.cast:SetUnit`) vor `Layout`;
  zaubert der Gegner schon, schrieb der Balken Text ohne Schrift. Die
  Klasse ist geschlossen: `UIKit.NewText` setzt die Schrift beim
  Anlegen, `load_test.lua` verbietet `CreateFontString` außerhalb von
  `ui/kit.lua`, und `UIKit.SetFont` fällt bei `false` auf die Schrift
  des Spiels zurück.
- Questpfeil: `media/ui/arrow3d.tga` (8×8 Ansichten, 512×512, erzeugt
  von `.github/scripts/make_ui_media.py` – kleiner Rasterer ohne
  Bibliothek), `QA.Frame`, `QA.CourseColor`, `QA.NearestQuest`;
  Leiche über `C_DeathInfo.GetCorpseMapPosition` (eigene Karte und
  Elternkarten), nächste Quest über `C_SuperTrack.SetSuperTrackedQuestID`
  nach `QUEST_TURNED_IN`/`QUEST_REMOVED`.
- Schadensanzeige neu geschrieben: bis zu vier Fenster, flach
  gespeichert (`w1mode` … `w4session`), `CreateAbbreviateConfig` für
  runde Zahlen, `GetSessionDurationSeconds` für die Kampfdauer, eigene
  Symbole `media/ui/icon_*.tga`.
- Plaketten: Questfortschritt aus `C_TooltipInfo.GetUnit` (Zeilen
  `QuestTitle`/`QuestObjective`, nur Quests aus dem eigenen Log über
  `C_QuestLog.IsOnQuest`, geheime Werte = unbekannt, ohne lesbaren Stand
  ein „!“ statt einer geratenen Zahl, nicht in Instanzen, je Einheit
  zwischengespeichert bis `QUEST_LOG_UPDATE`). Symbole 24 px mit
  Restzeit: `ui/auras.lua` registriert im Engine-Weg
  `SetDurationText` (das Spiel zählt, auch geheime Werte), im alten Weg
  ein Takt je Objekt.
- Neu: `ui/questtracker.lua` (Fläche hinter `ObjectiveTrackerFrame`,
  Höhe aus der untersten sichtbaren Zeile). Einheitenrahmen mit Porträt
  (`PlayerModel` bzw. `SetPortraitTexture`), Spieler- und Zielrahmen
  220 px breit. Mikromenü/Taschenleiste in `ui/actionbars.lua`, gesetzt
  nach `ApplySystemAnchor`/`ExitEditMode`, nie im Kampf – auf Forever
  ungeprüft, ob das den Bearbeitungsmodus unberührt lässt.

## [6.0.0.4] – 2026-09-24

Erster Test der Oberfläche im Beta-Client, und was dabei zerbrach.

**Gruppen- und Schlachtzugsrahmen erscheinen.** Beim Einloggen brach ihr
Aufbau mit einer Fehlermeldung ab.

**Die Schadensanzeige öffnet sich.** Ihr Fenster brach beim Aufbau ab,
und im Chat stand eine Fehlermeldung.

**Die Taschen zeigen ihre Gegenstände.** Die Plätze standen da, aber
leer. Unten im Fenster steht jetzt, wie viele Plätze belegt sind.

**Der Chat bekommt seinen Stil wirklich.** Sein Umbau brach beim Start
ab; die Knöpfe am Rand und die Rahmen der Reiter blieben stehen.

**Über der Minikarte stehen Gebiet und Uhrzeit nur noch einmal.** Die
Kopfleiste des Spiels verschwindet, solange die eigenen Texte an sind.

### Technisch

Drei Fehlerklassen, die die Client-Attrappe durchgelassen hat und die
sie jetzt ablehnt wie der Client:

- `SetText`/`SetFormattedText` auf einem FontString ohne Schrift
  („Font not set“). Daran scheiterte der Aufbau der Schadensanzeige
  (`ui/damagemeter.lua`); dieselbe Lücke hatten die Gruppenknöpfe.
- `Show()` eines `SecureGroupHeaderTemplate` ohne Attribut `point`
  (`SecureGroupHeaders.lua:79`, gemeldet aus dem Beta-Client).
  `ui/groupframes.lua` setzt die Anordnung jetzt vor dem ersten `Show()`.
- `CreateTexture`/`CreateFontString` auf einer Textur. `ui/chat.lua`
  hängte den Rand der Eingabezeile an eine Textur.

Taschen: Die Symbolmaske der Vorlage wird abgenommen und das Symbol auf
den ganzen Knopf gezogen, Knopf und Symbol werden ausdrücklich gezeigt
(wie in EllesmereUI). Ob das die leeren Plätze behebt, ist im Spiel
nicht geprüft; die Zeile „X von Y Plätzen belegt“ zeigt beim nächsten
Test, ob der Client die Gegenstände liefert. Chat: Knöpfe am Rand und
Knopfleiste werden über `UIKit.HideBlizzard` versteckt statt
durchsichtig gemacht (das Spiel blendet sie selbst wieder ein);
Reiter-Texturen werden über `GetRegions()` gefunden statt über Namen.
Gruppenrahmen: Nach jeder Gruppenänderung werden noch nicht
eingerichtete Knöpfe außerhalb des Kampfes nachgezogen – ob der
Kopfrahmen allein beim Anmelden wirklich alle Knöpfe auf Vorrat anlegt,
ist nicht geprüft. `p.friendly` auf Plaketten heißt jetzt `p._friendly` (Attrappen-Regel
für eigene Felder).

## [6.0.0.3] – 2026-09-24

**Die WeintCodex-Oberfläche ist jetzt für alle eingeschaltet.** Der
Forever-Client speichert Addon-Einstellungen derzeit nicht über ein
Neuladen hinweg – eine Wahl „an“ oder „aus“ wäre danach vergessen.
Sobald er wieder speichert, wird sie wieder freiwillig. Einzelne Teile
schaltest du mit `/wcui` ab.

**Gruppen- und Schlachtzugsrahmen im Stil von WeintCodex.** Klassenfarbe,
Name, Leben in Prozent oder fehlendes Leben, abgeblendet außer
Reichweite, roter Rand bei Aggro und die Debuffs, die du bannen kannst.

**Debuffs über gegnerischen Plaketten, und freundliche Plaketten.** Deine
Debuffs stehen über dem Gegner; Freunde zeigen ihren Namen in
Klassenfarbe. In Dungeons und Schlachtzügen bleiben die freundlichen
Plaketten die des Spiels – das Spiel sperrt sie dort für Addons.

**Aktionsleisten, Minikarte und Chat im Stil von WeintCodex.** Flache
Knöpfe mit feinem Rand und roter Schicht außer Reichweite; eine eckige
Minikarte mit Mausrad-Zoom, Koordinaten und Uhrzeit; Chatfenster mit
eigener Schrift, ruhigem Hintergrund und schlichter Eingabezeile.

**Alle Taschen in einem Fenster.** Suche, Sortieren, Gold,
Gegenstandsstufe auf Ausrüstung und Rand in Qualitätsfarbe. Benutzen,
Anlegen und Verkaufen funktionieren wie gewohnt.

**Eine Schadensanzeige.** Schaden, Heilung, erlittener Schaden,
Unterbrechungen, Bannungen und Tode, für den laufenden Kampf oder die
ganze Sitzung – gemessen vom Spiel selbst.

**Optionen, die von Haus aus an sind, lassen sich jetzt ausschalten.**
Vorher sprangen sie beim nächsten Lesen wieder auf „an“.

### Technisch

`UIKit.OPT_IN = false` (`ui/kit.lua`): `UIEnabled()` ist immer wahr, die
Frage beim Einloggen ruht, der Hauptschalter wird zum Hinweis; eine
Zeile zurück auf `true` stellt alles wieder her (`load_test.lua` prüft
beide Zustände). Neue Module: `ui/auras.lua` (Auren-Container des
Spiels, sonst `GetAuraDataByIndex`), `ui/groupframes.lua`
(`SecureGroupHeaderTemplate` ohne Secure Snippets: alle Knöpfe per
`startingIndex` beim Anmelden angelegt, außerhalb des Kampfes
eingerichtet), `ui/actionbars.lua` (Blizzard-Knöpfe umgestaltet, keine
eigenen Leisten), `ui/minimap.lua`, `ui/chat.lua` (keine veränderten
Nachrichten – geheime Chatzeilen), `ui/bags.lua`
(`ContainerFrameItemButtonTemplate`, Vorrat von 180 außerhalb des
Kampfes, Öffnen über Haken an `Show`/`Hide` der Blizzard-Taschen),
`ui/damagemeter.lua` (`C_DamageMeter`, `damageMeterEnabled = 0`).
Nameplates: freundliche Plaketten (nicht in gesperrten Instanzen) und
Debuffs; Zielauren im Einheitenrahmen laufen über `ui/auras.lua`;
`UIKit.HideBlizzard` ist jetzt gemeinsam. Fehler behoben:
`UIKit.Set` speicherte `false` nie (`x and false or nil`),
`UIKit.SetFont` stürzte an einem Feld ab, das keine Schriftzeile ist.
Nichts davon ist im echten Client geprüft.

## [6.0.0.2] – 2026-09-24

**Die Frage zur WeintCodex-Oberfläche kommt nach einem Neuladen nicht
mehr wieder.** Sie erscheint nur noch beim Einloggen. Vorher konnte sie
nach „Ja, verwenden“ und „Jetzt neu laden“ in einer Schleife
wiederkehren.

**WeintCodex sagt dir, wenn der Client nicht gespeichert hat.** Die
Forever-Beta speichert Addon-Einstellungen beim Neuladen nicht immer.
Passiert das, steht es im Chat – und unter Einstellungen → Diagnose
steht, ob das letzte Neuladen gespeichert hat.

### Technisch

Ursache der Schleife: Der Beta-Client hatte `WeintCodex_SavedData`
beim Neuladen nicht geschrieben (Antwort und Hauptschalter fehlten
danach beide); im Addon selbst verwirft nichts diese Werte.
`ui/welcome.lua` fragt nach `PLAYER_ENTERING_WORLD` mit
`isReloadingUi` nicht mehr automatisch. Der erste Versuch dieser Sperre
war wirkungslos (ein `local` unterhalb der Funktion, die ihn liest – dort
eine immer leere globale Variable); `load_test.lua` prüft jetzt per
`luac -l` jede Datei unter `ui/` auf versehentliche Globale.
`core/main.lua`: `WeintCodex.SaveHealth()` aus einem Zeitstempel, den
`PLAYER_LOGOUT` schreibt (`ok`/`failed`/`unknown`).

## [6.0.0.1] – 2026-09-24

**„Jetzt neu laden“ funktioniert auf Forever.** Der Knopf nach der Frage
zur WeintCodex-Oberfläche und der im Einstellungsfenster meldeten
vorher nur, dass eine geschützte Funktion blockiert wurde – jetzt laden
sie neu.

**Auch „Synchronisation starten“ und „Anmeldungen abrufen“ laden wieder
neu.** Beide Knöpfe hatten denselben Fehler.

### Technisch

Neuladen ist auf Forever für Addons geschützt: `ReloadUI()` bzw.
`C_UI.Reload()` aus Lua endet in `ADDON_ACTION_BLOCKED` (im Beta-Client
gemeldet). Alle fünf Neuladeknöpfe gehen jetzt über
`WeintCodex.AttachReload` (`core/ui.lua`): ein unsichtbarer
`InsecureActionButton` über dem sichtbaren Knopf führt das Makro
`/reload` aus, ausgelöst vom Klick selbst; im Kampf wird er erst danach
scharf und verweist bis dahin auf `/reload`. `UIOptions.ReloadNow`
entfällt. `load_test.lua` schlägt bei jedem direkten Aufruf von
`ReloadUI`/`C_UI.Reload` in `core/`, `modules/` und `ui/` an.

## [6.0.0.0] – 2026-09-24

**WeintCodex bringt jetzt ein eigenes Interface mit – ganz freiwillig.**
Namensplaketten und Einheitenrahmen im Stil von WeintCodex,
einstellbar in einem eigenen Fenster (`/wcui`, oder `/wc ui`). Beim
ersten Einloggen fragt WeintCodex, ob du es verwenden möchtest. Bei
„Nein“ bleibt alles, wie das Spiel es zeigt, und du kannst es jederzeit
in den Einstellungen von WeintCodex unter „Oberfläche“ nachholen.

**Gegnerische Namensplaketten zeigen auf einen Blick, woran du bist.**
Farbe nach Lage (im Kampf, noch nicht im Kampf, neutral, von anderen
markiert, Boss, Elite), die Stufe links, das Leben rechts, dazu ein
Zauberbalken, der zeigt, ob sich der Zauber unterbrechen lässt, und ein
Rahmen um dein Ziel. Jeder Textplatz ist frei belegbar; eine Vorschau im
Einstellungsfenster zeigt jede Änderung sofort.

**Spieler, Ziel, Ziel des Ziels, Fokus und Begleiter bekommen schlichte
Rahmen.** Mit Zauberbalken, den Buffs und Debuffs deines Ziels und
Kombopunkten für Schurken und Druiden in Katzengestalt. Mit „Rahmen
entsperren“ ziehst du alles an seinen Platz; Rechtsklick setzt zurück.

**Ein Questpfeil zeigt dir den Weg zur ausgewählten Quest.** Wähle eine
Quest im Questlog oder setze eine Kartenmarkierung – der Pfeil zeigt die
Richtung, darunter stehen Entfernung und ungefähre Ankunftszeit. „m“ ist
dabei dieselbe Einheit, die das Spiel bei Zauberreichweiten „Meter“
nennt; echte Meter oder Yards lassen sich einstellen. In Dungeons steht
„Position unbekannt“, weil das Spiel dort keine Position nennt. Der Pfeil
funktioniert auch ohne das neue Interface (`/wc pfeil`).

**Kleine Helfer für den Alltag, jeder einzeln zuschaltbar.** Automatisch
reparieren (wahlweise aus der Gildenbank), graue Gegenstände verkaufen,
schneller plündern, Löschbestätigung ausfüllen, Filmsequenzen
überspringen, Fehlermeldungen im Kampf ausblenden, Kampfhinweis,
Bildrate, Haltbarkeitswarnung und Koordinaten auf der Weltkarte. Alle
sind von Haus aus aus, und keiner hängt am neuen Interface.

**WeintCodex erkennt den Forever-Client unter einer weiteren Kennung.**
Damit sollte das Addon in der Addon-Liste nicht mehr als „veraltet“
erscheinen.

### Technisch

Neuer Ordner `ui/` (lädt nach `modules/`): `kit.lua` (Speicher unter
`WeintCodex_SavedData.ui`, nur Abweichungen vom Standard; Modulregister;
Hauptschalter; Kampfsperre; Verschieben), `castbar.lua`, `nameplates.lua`,
`unitframes.lua`, `questarrow.lua`, `comfort.lua`, `options.lua`,
`welcome.lua`. Aufbau, Optionsnamen und Voreinstellungen folgen
EllesmereUI 9.2.6 – **kein Code und keine Grafik daraus** (Lizenz „all
rights reserved“); der Questpfeil entsteht aus
`.github/scripts/make_ui_media.py`. Werte des 12.x-Clients werden als
möglicherweise geheim behandelt (`type(x) == "nil"`, kein `a or b`,
`SetFormattedText`, Dauerobjekte für Zauberbalken). Neu in
`core/ui.lua`: `CreateDropdown`, `CreateColorSwatch`,
`WeintCodex.GameColors`. `## Interface` nennt zusätzlich `16001`.
`load_test.lua` baut jede Einstellungsseite, lässt Plaketten,
Einheitenrahmen und Komfortfunktionen gegen die Attrappe laufen, rechnet
die Geometrie des Questpfeils nach und spielt die Frage beim Einloggen
in beiden Antworten durch. Nichts davon ist im echten Client geprüft.
Details: `docs/systems/ui.md`.

## [5.2.1.1] – 2026-09-23

**Das Update ist jetzt kleiner.** Die Dungeon-Bilder sparen sich
unnötige, nie angezeigte Zusatzstufen für Distanzansichten, die eine
UI-Kachel fester Größe ohnehin nie anfordert. An der Darstellung
ändert sich nichts.

### Technisch

`.github/scripts/make_artwork.py` schreibt BLP2/DXT1 jetzt ohne
Mipmap-Kette (nur Stufe 0, `hasMips = 0`); die 49 bestehenden Dateien
unter `media/dungeons/` und `media/logo.blp` wurden entsprechend neu
gepackt, Stufe 0 bytegleich zum Original. Ausserdem schliessen beide
Release-Workflows `graphify-out/` (generierte Wissensgraph-Reports)
und die ungenutzten `media/logo.png`/`media/logo.blp` vom Addon-ZIP
aus – zusammen gut 10 MB, die nie zum Client gehörten.

## [5.2.1.0] – 2026-09-23

**Vier weitere klassische Dungeons bekommen ihr eigenes Gesicht.** Ruins of
Lordaeron, Wailing Caverns, The Deadmines und Shadowfang Keep zeigen jeweils
ein eigenes Header-Artwork und individuell bebilderte Bosskarten.

**Das Artwork-System wächst weiter.** Neue Dungeons werden über dieselbe
zentrale Struktur eingebunden, ohne eigene UI-Sonderlogik pro Dungeon.

## [5.2.0.9] – 2026-09-23

**Ragefire Chasm bekommt ein eigenes Gesicht.** Der Dungeon-Header verwendet
nun ein eigenes Artwork und auch die vier Bosskarten sind individuell
bebildert.

**Das Artwork-System wächst mit.** Ragefire Chasm ist der zweite bebilderte
Dungeon und verwendet dieselbe zentrale Artwork-Struktur wie Hall of Thanes.
Weitere Dungeons können damit ergänzt werden, ohne die Dungeon-UI selbst
anzupassen.

## [5.2.0.8] – 2026-09-23

**Hall of Thanes bekommt ein eigenes Gesicht.** Der Dungeon-Header verwendet
nun ein eigenes Artwork und auch die vier Bosskarten sind individuell
bebildert. Die Bilder werden über die neue Artwork-Struktur des Addons
eingebunden und können damit künftig auch für weitere Dungeons verwendet
werden.

**Die Darstellung bleibt funktional.** Artwork liegt hinter einer dunklen
Überlagerung, sodass Namen, Nummern und Dungeoninformationen weiterhin
lesbar bleiben. Dungeons ohne eigenes Artwork fallen sauber auf die bisherige
Darstellung zurück.

## [5.2.0.7] – 2026-09-22

**Dieselbe Seite, anders gewichtet.** Die Informationsarchitektur aus
5.2.0.5/5.2.0.6 bleibt unverändert — Kopfkarte, Bossraster, Kontextkarte,
rechter Detailbereich, gerechnetes Raster. Was sich ändert, ist, wie schwer
die drei Ebenen *aussehen*: in 5.2.0.6 war die Struktur geordnet, aber alle
drei Flächen lasen sich noch gleich laut, und die unterste war die
grösste — für die nachrangigste Auskunft.

**Die Bosskarte ist ein Eintrag geworden, kein breiter Knopf.** Eine Zeile
Text in einem Rahmen bleibt eine Zeile Text in einem Rahmen, egal wie sie
gefüllt ist. Drei Dinge ändern das, und keines davon ist ein Bild: die
Karte ist höher und in zwei Zonen geteilt (Nummer oben, Name unten,
dazwischen Luft); die untere Zone läuft nach unten hin dunkler aus, sodass
der Name **auf** etwas steht statt in einem Kasten zu schweben; und der
Name steht in der Serife — der Überschriftenschrift des Addons, dieselbe
wie der Dungeonname darüber. Auf der ausgewählten Karte ist derselbe Sockel
akzentfarben: der Zustand färbt die Fläche, auf der der Name steht, nicht
nur seinen Rahmen.

Wie hoch eine Karte wird, ist **gerechnet wie die Spaltenzahl**: die hohe
Karte, solange unter dem Raster noch eine Kontextkarte steht und kein
Schlitz; im breiten Fenster wächst sie mit der Breite mit (gedeckelt, denn
was darüber hinausginge, wäre Fläche ohne Inhalt); bei Instanzen mit sehr
vielen Bossen fällt sie im kleinsten Fenster auf die enge Fassung zurück —
dieselbe Karte, nur gedrängter, **keine verlorene Auskunft**.

**Die Kopfkarte hat zwei Zonen.** Der Name steht grösser, der Themensatz
steht als Spalte (62 % der Breite) statt über die ganze Fläche, und rechts
daneben läuft die Fläche in den Akzent aus — so schwach, dass sich der Ton
nicht als Farbe lesen lässt. Das ist die Stelle, an der in jedem Entwurf
ein Dungeonbild steht; es gibt keines, und Licht ist das, was dieses Addon
dort ehrlich zeichnen kann (siehe *Bilder: keine, und warum*). Das
Tatsachenband darunter steht auf eigenem, dunklerem Grund — ein Band auf
eigenem Grund wird überflogen, dieselben Werte auf derselben Fläche wie der
Titel wären die vierte Textzeile. Die Stufenzelle steht dabei **rechts
aussen für sich**: sie ist die einzige Auskunft des Bandes, die nicht vom
Dungeon kommt, sondern von der eigenen Figur.

**Der Bossabschnitt führt die Seite an.** Die Rubrik ist eine Graustufe
heller als die Rubriken der Kontextkarte und zieht eine Haarlinie bis zum
Herkunftsvorsatz — aus einer Zeile Text wird damit ein Abschnitt.

**Und die Fläche darunter ist nur noch so gross wie ihr Inhalt.** Drei
Ursachen, alle drei behoben:

* Die Kontextkarte hatte eine **Mindesthöhe** von 160 px. Eine Karte mit
  drei kurzen Zeilen war damit eine halbleere Fläche.
* Texthöhen wurden gegen die Breite des **kleinsten** Fensters geschätzt.
  Ein Absatz, der bei 652 px vier Zeilen braucht, braucht bei 1036 px zwei
  — die Karte wurde für vier gebaut und zeichnete zwei. Das war der grösste
  Anteil am leeren Raum. Geschätzt wird weiterhin gerechnet und nie aus der
  Schriftmetrik des Clients gelesen, nur eben gegen die Breite, in der der
  Text wirklich steht.
* Besonderheiten, Aufstellung und Herkunft sind enger gesetzt: kleinere
  Abstände, ein knapperer Innenrand, und die Herkunft steht in **zwei**
  Zeilen statt in vier — die Rubrik neben der Quelle statt darüber.
  Vollständig bleibt alles: welche Bäume eine Rolle tragen, steht weiter
  ungekürzt da.

Bei einem Fenster von 1702 × 1001 mit offenem Detailbereich belegt Maraudon
damit 800 von 937 px — die Karte ist inhaltsgross, statt bis zum Rand
gestreckt zu werden.

### Technisch

* `BOSS_H_TALL` (66) / `BOSS_H_MED` (46) / `BOSS_H_FLAT` (34) plus die
  mitwachsende Fassung (`cardW × BOSS_ASPECT`, gedeckelt bei
  `BOSS_H_WIDE` = 80). `GridCardHeight(top, rowCount, headline, reserve,
  cardW)` wählt absteigend; „passt" heisst: unter dem Raster bleiben noch
  `CARD_ROOM` (168 px). Das ist bewusst **nicht** `MIN_DETAIL_H` (120 px),
  die Grenze, unter der die Seite sich im Prüflauf selbst anzeigt — wären
  es zwei Namen für eine Zahl, müsste jede Kartenhöhe am schlimmsten Fall
  gemessen werden. `reserve` zählt die Vollständigkeitszeile mit, die bei
  geöffnetem Boss unter dem Raster steht.
* `LayoutWidth()` ersetzt `MinContentWidth()` als Schätzbreite für
  Absätze. Wo der Rahmen die Verschmälerung durch den Detailbereich in
  derselben Runde noch nicht kennt (`SetInspector` läuft vor dem
  Zeichnen), erkennt die Funktion das am Abstand zum Wirtsrahmen und
  rechnet die 420 px selbst heraus — eine zu grosse Breite hiesse
  abgeschnittener Text, und das ist die teurere Richtung.
* `GridLayout` rechnet die Spaltenzahl weiter mit `BOSS_FIT` (12) und
  nicht mit dem grösseren Schriftgrad der hohen Karte; dort darf der Name
  stattdessen in eine zweite Zeile umbrechen. Eine Spalte weniger kostet
  eine Rasterzeile mehr, und die kostet die Kontextkarte ihre Höhe.
* `PackCells` ist die eine Packung des Tatsachenbandes, die `DrawMetaStrip`
  und `MetaStripHeight` gemeinsam lesen — zwei Rechnungen für dieselbe
  Packung waren zwei Gelegenheiten für ein Band, das tiefer endet als
  seine Karte. Die Zelle mit `tail = true` wird rechts aussen gesetzt.
* Vier neue Verlaufs-Token in `core/ui.lua` (`washNone`, `washAccent`,
  `washAccentUp`, `washDark`) und `ApplyHorizontalGradient`. Sie sind keine
  zweite Bedeutungsfarbe: `washAccent` **ist** der Akzent, bei 8 %
  Deckung, und sie werden ausschliesslich mit einem Verlauf gebraucht.
* `RolePanel.Roster(..., { compact = true })` zieht dieselben drei Zeilen
  enger, ohne eine wegzulassen.
* `load_test.lua` und `data_test.lua` unverändert grün; schlimmster Fall
  im kleinsten Fenster ist Hall of Thanes mit 716 von 716 px.

## [5.2.0.6] – 2026-09-22

**Die Dungeonseite bekommt die Gestalt, die 5.2.0.5 ihr geordnet hat.**
Die Informationsarchitektur aus 5.2.0.5 bleibt unverändert — Kopf, Bosse,
Kontextkarte, rechter Detailbereich, gerechnetes Raster. Was sich ändert,
ist die *Gewichtung*: die drei Ebenen sahen bis hierher gleich schwer aus,
weil alle drei auf demselben Grund standen und nur Abstand sie trennte.

**Der Dungeonkontext steht auf einer eigenen Fläche.** Eine Kopfkarte mit
dem Kartenverlauf des Addons (`CreateSurface`, `tone = "plain"`), einem
Akzentstreifen an der linken Kante und, in ihr, dem gewohnten Seitenkopf:
Kennzeichnung, Name in der Serife, Themensatz in der ruhigen Kursiven. Sie
ist die eine Fläche der Seite, die eine *Überschrift* trägt statt eines
Bestands — dass sie einen eigenen Grund hat, sagt genau das. Der
Akzentstreifen ist dasselbe Zeichen, das in der Spalte links am
ausgewählten Dungeon steht und auf der ausgewählten Bosskarte: drei
Stellen, ein Zeichen.

**Aus der Tatsachenzeile ist ein Tatsachenband geworden.** Bis 5.2.0.5
stand *„Desolace · Stufe 46 – 55 · 5 Spieler · 9 Bosse · Deine Stufe 10 ·
zu niedrig"* als umbrechender Absatz da. Das ist ein **Satz**, und ein Satz
wird gelesen, nicht überflogen — wer wissen will, ob seine Stufe passt,
sucht die Auskunft zwischen vier anderen heraus. Jetzt trägt jede Tatsache
eine eigene Spalte: oben der Wert in Lesegrösse, darunter die Rubrik als
gesperrte Versalie (`GEBIET`, `STUFEN`, `SPIELER`, `BOSSE`). Das ist
dieselbe Form wie die Kennzahlen im Seitenkopf der anderen Seiten
(`WeintCodex.PageHead`, `stats`) — nur von links nach rechts gelesen statt
von rechts nach links gesetzt, weil es hier fünf sind und keine zwei.

Wie viele Zellen in eine Zeile des Bandes passen, ist **gerechnet wie die
Spaltenzahl des Bossrasters**: jede Zelle ist so breit wie ihr breiterer
der beiden Texte, was nicht mehr in die Zeile passt, fällt in die nächste.
Eine feste Spaltenzahl gibt es nicht, und abgeschnitten wird nichts.

Die fünf Formulierungen der Bosszahl bleiben, sie stehen nur anders:
`9 · BOSSE`, `4 / 9 · BOSSE BENANNT`, `9 · KÄMPFE · NAMEN OFFEN`,
`— · QUELLEN WIDERSPRECHEN SICH`, `— · BOSSE UNBEKANNT`. Keine davon ist
eine `0`. Die Stufenzelle ist die einzige, die von der eigenen Figur
abhängt, und sie färbt beide Zeilen; nennt der Client keine Stufe, **fehlt
sie ganz**.

**Die Bosskarten sehen aus wie Karten.** Bis 5.2.0.5 waren sie eine flache
Fläche (`surface2`) mit dünnem Rahmen und blassem Namen — genau das Bild,
das in jeder Oberfläche ein *Textfeld* ist. Sie tragen jetzt denselben
Kartenverlauf mit 1-px-Oberkante wie jede andere Fläche des Addons, und der
Name steht in Lesefarbe statt in Beschriftungsfarbe: was hier zählt, ist
der Boss, nicht die Karte. Das Kennzeichen (`BESCHWÖREN`, `OPTIONAL`,
`TIPPS`) ist eine Pille (`WeintCodex.Chip`) statt einer frei schwebenden
Versalie; ihre Breite wird gerechnet und nicht gemessen, damit sie im
Prüflauf und im Spiel dieselbe ist.

Der **ausgewählte** Boss trägt den Akzentton der Seite (`tone = "accent"`:
violett getönter Verlauf, Akzent-Oberkante, Akzentrand) und nicht mehr nur
einen Balken. Er ist damit die eine Akzentfläche der Ansicht, wie der
Entwurf es vorsieht — die Kopfkarte trägt ihren Akzent als Kantenstreifen,
nicht als Fläche.

**Die Kontextkarte hat zwei Spalten.** Links `BESONDERHEITEN`, rechts
`AUFSTELLUNG`, getrennt durch eine Haarlinie. Bis 5.2.0.5 war das eine
schmale Säule Text in einer breiten Karte, mit viel Fläche rechts daneben,
die nichts tat.

Was unter *Besonderheiten* steht, ist **abgeleitet und nicht erfunden**:
wie viele Flügel die Instanz hat, wie viele Bosse nur auf Beschwörung
erscheinen, wie viele neben dem Hauptweg stehen, ob die Reihenfolge bekannt
ist, ob die Liste vollständig ist, ob der Dungeon aus Classic stammt. Ein
Satz über „viel Laufweg" oder „schwierige Trashpacks" wäre zu jedem Dungeon
dieser Welt zu schreiben und zu keinem belegt; hier steht er nicht. Liegt
zu einem Dungeon keine einzige dieser Auskünfte vor, **fällt die Spalte
weg** und die Aufstellung nimmt die volle Breite.

Die Karte trägt deshalb keinen eigenen Titel mehr: ein Titel „Aufstellung"
über einer Spalte „Aufstellung" wäre dasselbe Wort zweimal, und die Zeile
dafür wäre Luft.

**Die Herkunft ist eine Fusszeile geworden.** Bis 5.2.0.5 standen dort zwei
Zwischentitel und zwei Absätze — die grösste zusammenhängende Textfläche
der Seite für die nachrangigste Auskunft, die sie hat. Jetzt sind es drei
Zeilen unter einer Haarlinie: Rubrik, Vorsatz mit Quelle, Begründung.
Verloren geht nichts, und die Regel bleibt dieselbe wie seit 5.2.0.3: ist
der Detailbereich rechts offen, steht sie dort; steht die Seite in voller
Breite, steht sie hier. **In jedem Zustand genau einmal sichtbar.**

Dieselbe Regel gilt seit dieser Fassung für die Vollständigkeitszeile
(*„14 Kämpfe sind bekannt, ihre Reihenfolge nicht"*): ohne ausgewählten
Boss trägt sie die Spalte *Besonderheiten*, mit ausgewähltem Boss gibt es
die Spalte nicht — dann steht sie unter dem Raster.

**Der geöffnete Boss trägt seinen Namen in der Überschriftenschrift.** Bis
5.2.0.5 stand er in der Grotesk — derselben Schrift wie auf den
Bosskarten, den Rollenzeilen und den Knöpfen; der Name des geöffneten
Bosses sah damit aus wie eine weitere Beschriftung und nicht wie der Titel
dessen, was darunter steht. Seine Notiz ist vom Abschnitt *„Dazu"* zum
**Aufschlag** geworden: der eine Satz, der sagt, *was* dieser Boss ist,
steht direkt unter seinem Namen, in derselben ruhigen Kursiven wie der
Themensatz des Dungeons oben.

**Der rechte Detailbereich führt die Herkunft als Kennzahl.** `HERKUNFT ·
Aus Classic` in der Kennzahlenliste (neu: `S.Prefix()` in
`data/sources.lua`), die Quelle und der Warum-Satz darunter — statt Vorsatz
und Quelle zusammengezogen in einem Absatz und die Art nirgends auf einen
Blick. Kennzahlenzeilen brechen nicht um (`InspectorRows`), deshalb steht
dort der kurze Vorsatz und nicht das ganze `S.Label()`.

**Keine Bilder, und der Grund ist unverändert.** Die Referenzentwürfe zu
dieser Fassung zeigen Dungeon- und Bossbilder. Es gibt sie nicht: Blizzard
hat für Forever kein Kartenmaterial veröffentlicht, im Beta-Client liegt
für vier der neun Instanzen überhaupt welches, und es gehört Blizzard. Ein
geratener Texturpfad zeichnet im Spiel ein grünes Rechteck. Die Atmosphäre
kommt deshalb aus Fläche, Kante, Schrift und dem einen Akzent — und `wo`
ein Boss steht, sagt weiterhin `boss.position` in Worten.

**Gemessen:** schlimmster Fall der Seite unverändert **716 von 716 px**
(die Kontextkarte füllt bis zum Rand und rollt — der vorgesehene Fall), die
Spalte links unverändert **642 von 716 px**.

## [5.2.0.5] – 2026-09-22

**Die Dungeonseite ist neu geordnet — drei Ebenen statt acht
gleichberechtigter Einzelteile.** Titel, Metadaten, Bosszahl,
Stufenhinweis, Herkunftsvorsatz, Bosszeile, Aufstellung und eine
leere Detailkarte standen bis 5.2.0.4 nebeneinander, ohne dass eines
davon wichtiger aussah als das andere. Jetzt liest sich die Seite in
drei Stufen: **Dungeonkontext**, **Bosse**, **ergänzende Auskünfte**.

**Die Bosse sind ein Raster aus Karten, keine Kette aus Pillen.** Eine
Reihe schmaler, gerundeter Schaltflächen ist das Bild, mit dem jede
Oberfläche „hier wechselst du die Ansicht" sagt — was der Dungeon
*enthält*, sah damit aus wie ein Bedienelement. Eine Karte trägt die
Nummer oben links (nur wo die Reihenfolge bekannt ist), das
Kennzeichen oben rechts (`BESCHWÖREN` > `OPTIONAL` > `TIPPS`) und den
Namen darunter in Lesegrösse.

Wie viele Spalten das Raster bekommt, ist **gerechnet, nicht gesetzt**
(`GridLayout()`): drei, solange eine Karte darin noch 150 px breit ist
*und* der längste Name der gezeigten Liste ganz hineinpasst — sonst
zwei, sonst eine. *Blackrock Depths* hat Bosse mit 26 Zeichen; in
210 px stünden die nicht, sondern endeten in einem abgeschnittenen
Wort. Gerechnet wird mit derselben Kennzahl wie überall (0,60 em je
Zeichen), damit Spiel und Prüflauf dasselbe Raster bauen. Beim
Vergrössern des Fensters rücken die Karten still nach; neu gezeichnet
wird die Seite nur, wenn die Spaltenzahl wirklich kippt.

**Der Dungeonkontext steht in einer Zeile, nicht an vier Stellen.**
Gebiet, Stufenbereich, Gruppengrösse, Bosszahl und — wenn der Client
eine Stufe nennt — ob sie passt. Die Kennzahl rechts oben (*BOSSE 9*)
ist damit weg: sie stand so weit von allem anderen entfernt, dass sie
zu keiner Auskunft mehr gehörte, und weil ihr Platz je nach Titel
wechselte, gab es drei Rechnungen dafür, wo eine Zahl hingehört. Die
Zeile ist ein umbrechender Absatz und keine freilaufende Zeile — bei
offenem Detailbereich bleiben dem Kopf 232 px. Die Kennzeichnung
darüber ist auf ein Wort zusammengezogen (*CLASSIC* / *FOREVER*); das
Gebiet stand dort gesperrt und versal mit drin und lief aus dem Kopf
heraus.

**Die Aufstellung dominiert nicht mehr.** Sie steht als dritte Ebene
unter den Bossen — und wo die Seite in voller Breite steht, trägt
dieselbe Karte darunter, **woher die Bossliste stammt**, im Klartext
statt nur im Tooltip. Ist der Detailbereich rechts offen, steht es
dort; zweimal derselbe Absatz nebeneinander wäre keine Betonung. So
steht die Herkunft in **jedem** Zustand der Seite genau einmal
sichtbar.

**Der ausgewählte Boss ersetzt die Übersicht nicht.** Das Raster
bleibt stehen, die angeklickte Karte trägt einen Akzentbalken an der
linken Kante, und der Kartenkopf darunter trägt die Einordnung
(*BOSS 03 · SCARLET · OPTIONAL*), den Namen und rechts den Weg
zurück — beschriftet, wo er danebenpasst, sonst als Kreuz an
derselben Stelle.

**Weggefallen: „Ein Klick auf einen Boss zeigt ihn hier".** Der
Wegweiser aus 5.2.0.4 stand im Kopf einer Karte, die ohne Boss nichts
anderes zu sagen hatte, und beschrieb damit vor allem ihre eigene
Leere. Eine Karte, die Aufstellung *und* Herkunft trägt, braucht
keine Bedienungsanleitung.

**Der Detailbereich rechts hat einen zweiten Grund bekommen, zu
weichen.** Bis 5.2.0.4 wich er nur, wenn die Seite sonst nicht ins
Budget passte. Jetzt weicht er auch, wenn das Raster dadurch auf
**eine** Spalte fiele, in voller Breite aber mehr bekäme: 232 px
tragen eine Karte je Zeile, und eine Spalte ist keine Übersicht,
sondern eine Liste. Im voreingestellten Fenster (1500 px) greift das
nicht — dort bleiben dem Inhalt auch mit Bereich 552 px, und das sind
drei Spalten. Ein Detailbereich **ohne Inhalt** nimmt ausserdem keine
Breite mehr: für die Dungeons ohne Bestand und ohne Herkunft reservierte
die Seite bisher 420 px für einen Bereich, der nichts zeigte.

Gemessen (kleinstes zulässiges Fenster, 1180 × 780): schlimmster Fall
**716 von 716 px** — die Kontextkarte füllt bis zum Rand und rollt,
der vorgesehene Fall. Die Spalte links ist unverändert bei **642 von
716 px**.

## [5.2.0.4] – 2026-09-22

**Die Dungeonnamen in der Spalte stehen wieder vollständig da.** Das
gesperrte Kennzeichen *FOREVER* am rechten Rand nahm der Beschriftung
rund **70 der 176 px**, die eine Zeile hat — sichtbar war das als
abgeschnittener Name („Temple of Atal'Hakk…", „Alcaz Island Priso…").
Der Name ist aber das, wonach man in einer Liste von neunundzwanzig
Dungeons sucht; er bekommt die ganze Breite, und die zweite Zeile
trägt beides: *Forever · Stufe 13 – 18* oder *Classic · Stufe 17 – 26*.

**Die zweite Zeile ist nicht mehr gesperrt geschrieben.** Gesperrte
Versalien sind in dieser Oberfläche die Form einer **Rubrik** —
Eyebrow, Abschnittstitel, Gruppenkopf. Ein Stufenbereich ist keine
Rubrik, sondern ein Wert: „S T U F E   1 3   –   1 8" liest sich als
Muster und ist doppelt so breit wie nötig, und eine lange zweite Zeile
lief rechts aus der Spalte heraus, ohne dass etwas fehlschlug. Die
Zeile ist jetzt auf die Spaltenbreite beschnitten, bricht nicht um und
hellt beim ausgewählten Eintrag mit auf. Das ist derselbe Fehler, den
5.2.0.2 am **Gruppenkopf** behoben hat — er stand nur an zwei Stellen.

**Die Stufenabschnitte haben Luft bekommen**, und zwar oben mehr als
unten: ein Zwischentitel gehört zu dem, was unter ihm steht. Kosten:
6 px je Abschnitt, gemessen **642 statt 612 von 716 px**, 74 px frei
(gefordert sind 60).

**Die Bosszahl steht als Kennzahl rechts im Kopf**, wie im Kopf der
Schlachtzugseite — aber an genau *einer* Stelle, und welche das ist,
entscheidet der Platz. Mit offenem Detailbereich bleiben dem Kopf
232 px; ein Kennzahlenblock ist 64 px breit und rechtsbündig, ein
Titel wie „Temple of Atal'Hakkar" in 30 px liefe ihm darunter. Passt
sie daneben, steht sie dort (4 Dungeons in voller Breite, dazu die
kurznamigen); passt sie nicht, trägt sie der Detailbereich als Zeile
*Bosse* — und die Faktenzeile trägt sie dann **nicht** noch einmal.
Dreimal dieselbe Zahl auf einer Seite ist keine Betonung, sondern
Lärm.

Dazu: die Aufstellungskarte sagt im Kopf, was als Nächstes zu tun ist
(*„Ein Klick auf einen Boss zeigt ihn hier"*) — dort, wo Platz dafür
ist und wo es etwas anzuklicken gibt.

### Technisch

`core/navigation.lua`: `SUBNAV_GROUP_TOP`/`SUBNAV_GROUP_BOT` lösen die
an vier Stellen eingetragene `8` ab; `MeasureSidebar` rechnet mit
denselben Konstanten, und `load_test.lua` hält beide gegeneinander.
Die Statuszeile bekommt eine gesetzte Breite und `SetWordWrap(false)`
statt sich auf ihre Textlänge zu verlassen, und merkt sich ihren
Grundton (`_statusTone`/`_statusHot`), damit ein eigener Farbton
(Warnung, Erfolg) beim Aktivieren **nicht** überschrieben wird.
`modules/dungeonpages.lua`: `HeadStatFits()` und `HintFits()`
entscheiden mit derselben Schätzung wie `WeintCodex.Paragraph`
(0,60 em je Zeichen), ob Kennzahl bzw. Wegweiser hinpassen — gerechnet
gegen die **schmalste** mögliche Breite, damit Spiel und Prüflauf
dieselbe Seite bauen. `PillEdge()` ruft jetzt
`WeintCodex.DrawBorder()` aus `core/ui.lua` auf, statt dessen vier
Kanten selbst nachzubauen; die Akzentlinie der aktiven Pille liegt
dafür auf `OVERLAY`/3 statt `ARTWORK`, damit die Unterkante des
Rahmens sie nicht zudeckt (unter den Eckmasken auf Unterebene 6 bleibt
sie).

## [5.2.0.3] – 2026-09-21

**Die Dungeonseite zeigt jetzt denselben rechten Detailbereich wie die
Schlachtzugseite** (`WeintCodex.Navigation.SetInspector`) — für ein
einheitliches Bild zwischen beiden Seiten. Der Bereich trägt
Kennzahlen (Gebiet, Stufe, Gruppengröße, Bosszahl) und, wo eine Quelle
vorliegt, eine dauerhaft sichtbare "Woher die Bossliste stammt"-Karte
mit Begründung — vorher stand die Begründung nur im Tooltip des
Vorsatzes an der Bosszeile.

**Das ist kein bedingungsloser Rückbau auf das Vier-Flächen-Layout vor
5.2.0.0.** Der Detailbereich beansprucht 420 px (372 px Karte + 16 px
Abstand + 32 px Innenrand); von den 716 px Inhaltsbreite beim
kleinsten Fenster bleiben dann 296 px für die Bosszeile. Bei den
meisten der 29 Dungeons passt das — bei den wenigen mit vielen Bossen
in einem Flügel (Stratholme, Blackrock Depths, Scholomance, Lower
Blackrock Spire) würde die Bosszeile bei dieser Breite so viele Zeilen
brauchen, dass für die Detailkarte darunter nicht einmal die
Mindesthöhe von 160 px übrig bliebe. Die Seite zeichnet sich deshalb
zunächst mit Detailbereich, misst sich selbst gegen dasselbe Budget,
das `load_test.lua` prüft (`PageHeight()` gegen `PageBudget()`), und
zeichnet bei Überlauf sofort noch einmal in voller Breite ohne
Detailbereich — dieselbe Messung, keine separate Schätzung, die davon
abweichen könnte.

### Technisch

`core/navigation.lua`: `BuildColumn` unverändert seit 5.2.0.2, aber
`core/ui.lua`s `WeintCodex.Metrics` trägt jetzt zusätzlich
`DETAIL_GAP`. `modules/dungeonpages.lua`: `MinContentWidth()` liest ein
neues `inspectorShown`-Flag und zieht bei offenem Detailbereich
`DETAIL_W + DETAIL_GAP + PAD_X` von der Budgetbreite ab; `DrawDungeon`
probiert über die neue `DrawDungeonAt(f, dungeon, withInspector)`
zunächst den schmalen Entwurf und wiederholt bei Überlauf mit
`withInspector = false`. `.github/tests/load_test.lua` setzt die
Breite der Client-Attrappe jetzt auf die schmalere, detailbereich-
bewusste Zahl (die Attrappe kennt `SetPoint` nicht und würde sonst mit
mehr Platz rechnen, als im Spiel tatsächlich da ist).

## [5.2.0.2] – 2026-09-21

**Die Stufenabschnitte links sind jetzt als Knöpfe zu erkennen, nicht
als blasse Zwischenüberschrift.** Ein Aufklapp-Pfeil (`>` geschlossen,
`v` geöffnet) und ein Hover-Schimmer — derselbe wie bei jeder anderen
anklickbaren Zeile — sagen es, bevor man es zufällig herausfindet.
Geschlossene Abschnitte stehen zudem in einem lesbaren Grauton statt im
fast unsichtbaren vorherigen.

Der Stufenbereich selbst ("Stufe 13 – 22") lief in der 232 px schmalen
Spalte vorher in die rechts stehende Anzahl der Dungeons hinein: die
gesamte Zeile war komplett buchstabengesperrt geschrieben, und das
machte aus einer kurzen Zahl eine zu breite. Jetzt ist nur noch der
kurze Vorsatz *Stufe* gesperrt, die Zahlen selbst stehen eng und ohne
Kollision daneben.

Die Boss-Pillen auf der Dungeonseite haben jetzt eine dünne Kontur —
unausgewählt verschwammen sie zuvor mit dem dunklen Seitenhintergrund
und sahen aus wie Fliesstext, nicht wie ein Knopf. Die Kontur färbt sich
beim Überfahren und bei Auswahl mit, in derselben Zustandssprache wie
die Fläche dahinter.

### Technisch

`core/navigation.lua`: `BuildColumn` nimmt für Gruppenköpfe optional
`rangeLo`/`rangeHi` entgegen und rendert dann Vorsatz und Zahlenbereich
getrennt statt eines einzigen, komplett gesperrten Strings; ohne die
beiden Felder bleibt die alte Darstellung (z. B. für den Testfall in
`load_test.lua`) unverändert. `modules/dungeonpages.lua` übergibt
`bucket.min`/`bucket.max` aus `DungeonData.Brackets()` und zeichnet mit
dem neuen `PillEdge`-Helfer eine Kontur um jede Boss- und Ghost-Pille,
die von den bestehenden Eckmasken (`WeintCodex.CutCorners`) automatisch
mitgerundet wird.

## [5.2.0.1] – 2026-09-21

**Die Dungeonseite ist eine Seite, keine vier Spalten.** Bis hierher
teilten sich Navigation, ein Baum aus Stufen, Instanzen *und* Bossen,
ein 212 px schmaler Inhalt und ein Detailbereich rechts die
Aufmerksamkeit — und die Bosskarte in der Mitte sagte, dass die Bosse
links stehen. Jetzt führt die Spalte links nur noch Dungeons, nach
Stufe; die Seite selbst hat die volle Breite und liest sich von oben
nach unten: Kopf (Name, Stufe, Gruppe, Bosse, und ob die eigene Stufe
passt), die **Bosse als nummerierte Pillen** in einer Zeile (bei
Flügeln ein Reiter je Flügel), darunter **eine** Karte — die
Aufstellung, oder nach einem Klick auf eine Pille der Boss: wo er
steht, wie er kommt, was die Rollen tun. Der Detailbereich rechts
bleibt auf dieser Seite zu.

Die Aufstellung nennt zu jeder Rolle die Plätze und die Talentbäume
**nach Klasse gruppiert** statt als Liste von zwanzig Zeilen. Zu einem
Boss ohne Rollenhinweise steht das **einmal** da, nicht dreimal; mit
Hinweisen bekommt jede Rolle ihre Zeile, ungekürzt — die Karte rollt,
wenn der Bot mehr schickt, als das Fenster zeigt.

Woher eine Bossliste stammt, steht als Vorsatz an der Bosszeile; die
Begründung erscheint, wenn man ihn überfährt. Neun berichtete Kämpfe
ohne Namen (City of Dalaran) sind **neun leere Pillen**, nicht eine
leere Liste. Die neun Dungeons von Forever tragen in der Spalte das
Kennzeichen *Forever*.

### Technisch

Texthöhen werden mit `WeintCodex.Paragraph` aus Zeichen je Zeile
geschätzt statt vom Client gemessen, damit Prüflauf und Spiel dieselbe
Seite bauen. `load_test.lua` misst die Seite bei der Breite des
kleinsten Fensters (`Navigation.ContentBudgetWidth()`), zeichnet jeden
Dungeon-Boss (auch mit dreissig Tipps und mit gesperrtem
Zugriffsprofil) und prüft, dass eine Bosskarte mit zu vielen Tipps das
Fenster genau füllt. Die Client-Attrappe misst Textbreiten jetzt
proportional zur Zeichenzahl. `modules/rolepanel.lua` hat zwei neue
Bausteine (`Roster`, `BossRoleRows`); die alten bleiben für die
Schlachtzugseite.

## [5.2.0.0] – 2026-09-21

**Die zwanzig klassischen Dungeons stehen jetzt mit im Bestand.** Forever
ersetzt sie nicht, es stellt neun daneben — wer mit Stufe 32 einen Dungeon
suchte, bekam von einer Neunerliste die falsche Antwort. Die Liste links
führt jetzt **neunundzwanzig** Instanzen, sortiert nach Stufe, und die
Suche findet sie alle.

Ihre Herkunft ist eine andere als alles andere hier, und das steht dran:
dass es *Darkmaster Gandling* in der Scholomance gibt, ist seit zwanzig
Jahren nachprüfbar — dass Forever ihn unverändert übernimmt, ist es
**nicht**. Blizzard hat angekündigt, die Beute jedes Bosses überarbeitet zu
haben, und über die Kämpfe selbst nichts gesagt.

**Bosslisten für Hall of Thanes und Ruins of Lordaeron**, dazu die zwei
Bosse der *Drowned City*, die auf der BlizzCon spielbar waren. Sie stammen
**nicht aus dem Client**, sondern aus Beta-Berichten — niemand in diesem
Projekt hat den Forever-Client gelesen. Genau das steht an jeder Liste, und
es ist eine schwächere Aussage als die „vorläufig" der Schlachtzüge.

Dafür gibt es seit dieser Fassung fünf Arten von Herkunft statt zwei
(`data/sources.lua`): `release`, `announced`, `beta`, `community`,
`classic`. Nur `release` gilt als bestätigt — alles andere trägt auf der
Oberfläche einen Zusatz **und** eine Begründung, warum es nicht feststeht.

**Zu jedem Boss steht, wo er steht.** Witherfang patrouilliert den ersten
langen Gang, Durgen Dirgehammer wartet mit zwei Steingolems, Ambassador
Flamelash steht allein in der Kammer der Verzauberung.

**Bilder gibt es keine, und das bleibt so.** Blizzard hat für Forever keine
Dungeonkarten veröffentlicht; im Beta-Client liegt für vier der neun
Instanzen überhaupt Kartenmaterial. Unabhängig davon gehört es Blizzard.
Auf Texturpfade des Clients zu zeigen wäre möglich — welche Forever
vergibt, weiss hier aber niemand, und ein geratener Pfad zeichnet im Spiel
ein grünes Rechteck. Wo ein Boss steht, lässt sich **sagen**; das ist der
Teil, der geht.

**Elf beschwörbare Zusatzbosse, mit eigener Übersicht.** Viktor the Vile
hinter dem Kohlenbecken in Lordaeron, Kirtonos the Herald, der Avatar von
Hakkar, Atal'alarion, Urok Doomhowl, Lord Valthalak, Gahz'rilla, Postmaster
Malown, Jarien und Sothos, Lord Hel'nurath, Mutanus. An jedem steht, wie er
kommt. Dazu die Unterscheidung, die ständig verwechselt wird: **Spieler**
beschwört in Forever nur der Hexenmeister — Rufsteine sind nicht
freigeschaltet.

**Wo Quellen sich widersprechen, steht der Widerspruch da.** Für
*Excavation Site* kursieren vier Bossnamen, die eine andere Darstellung
bestreitet. Für *Blackmaw Hold* kursiert eine Liste, die nachweislich die
der Drowned City ist. Für *City of Dalaran* sind neun Kämpfe berichtet und
fünf Namen — die Seite nennt deshalb die **Anzahl** und weist die Namen als
Ausschnitt aus, statt eine Fünferliste zu zeigen, wo neun Kämpfe stehen.

**Die Liste links läuft trotzdem nicht über.** Neunundzwanzig Instanzen mit
Stufenzeile wären 1334 px in einer Spalte von 716. Sie öffnet deshalb einen
Stufenabschnitt nach dem anderen, und grosse Instanzen (Blackrock Depths,
Dire Maul, Stratholme, Scarlet Monastery) einen Flügel nach dem anderen.
Der Prüflauf rechnet **jede** Instanz in **jedem** Flügel gegen das Budget
und klickt den Aufklappweg einmal komplett durch.

### Zum Client-Build 1.60.1.69913

Danach war gefragt, und die ehrliche Antwort ist: er bringt für die
Bosslisten nichts. Er ist vom 18.09.2026, das erste Update nach dem
Beta-Start, und hat nach allem, was berichtet wird, Starter,
Absturzmeldung und ein paar Grafikdateien angefasst — Talente, Zauber und
Gegenstände nicht. Die Schlachtzugslisten behalten deshalb ihren Bezug auf
1.60.1.69876: eine hochgezählte Buildnummer wäre eine Prüfung, die nie
stattgefunden hat.

## [5.1.0.0] – 2026-09-20

**Die Dungeons sind da — alle neun.** Ein eigener Punkt in der
Navigation, mit Gebiet und Stufenbereich zu jeder Instanz: von *Hall of
Thanes* unter Eisenschmiede (13–18) bis *Shaper's Terrace* im Krater
von Un'Goro (58–60). Ob die eigene Stufe passt, steht im Detailbereich —
und wenn der Client keine Stufe nennt, steht dort „noch nicht bekannt"
und nicht „passt nicht". Die Suche findet Dungeons über Namen **und**
Stufenbereich.

**Tank, Heiler und Schaden haben einen eigenen Bereich bekommen.** Zu
jeder Instanz steht, wie viele Plätze jede Rolle hat und welche
Talentbäume sie tragen können; zu jedem Boss, was der Discord-Bot an
Taktik geliefert hat. Das Format dafür gibt es seit jeher
(`WCIMPORT:BOSS` trägt genau diese drei Rollenfelder) — sichtbar wird es
mit den Bosslisten.

Drei Bestände, die dabei **nicht** zusammenfallen: welcher Baum welche
Rolle trägt (bekannt), wie viele Plätze eine Rolle hat (für Fünfergruppen
bekannt, für Schlachtzüge nicht) und was eine Rolle an einem Boss tut
(für keinen Kampf in Forever bekannt). *„Tank: dreh den Boss weg"* wäre
billig zu haben, passte zu jedem Spiel und zu keinem Kampf in Forever.
Steht nicht drin.

**Barrow Deeps und Hyjal Summit haben Bosslisten — vorläufig.**
Einundzwanzig Bosse, anklickbar, mit Fortschritt und Rollen-Tipps. Sie
stammen aus dem Beta-Client (Build 1.60.1.69876 vom 17.09.2026) und sind
von Blizzard nicht bestätigt; Namen und Reihenfolge können sich bis zum
Erscheinen ändern.

Das ist **kein Bruch** der Regel, die diese Fassung ausmacht, sondern ihr
Ergebnis. Die Regel lautete nie „hier darf nichts stehen", sondern: es
darf nichts dastehen, dessen Herkunft sich nicht benennen lässt. Genau
deshalb durften die Listen aus Mists of Pandaria nicht hierher. Jede
gefüllte Bossliste trägt jetzt ihre Quelle mit sich, und eine
vorläufige wird überall als vorläufig ausgewiesen — im Seitenkopf, im
Detailbereich, auf der Übersicht und in der Diagnose. Eine Bossliste
ohne Herkunft lässt den Prüflauf durchfallen.

**Onyxias Hort bleibt leer, die Dungeonbosse auch.** Dass Onyxia die
einzige Bossin ihres Horts ist, weiss jeder aus zwanzig Jahren Azeroth —
im Beta-Client steht dazu trotzdem keine Liste, und Blizzard hat nichts
gesagt. „Weiss man doch" ist keine Quelle. Bei den Dungeons liegen Namen
für einen Teil vor, für andere keine, und die vorhandenen widersprechen
sich zwischen den Builds; eine Liste, die vier Dungeons stillschweigend
als bosslos führte, wäre schlechter als gar keine.

**Man sieht jederzeit, wo man ist — und nichts muss dafür scrollen.**
Die Spalte links zeigt jetzt zwei Ebenen: die Instanzen, und darunter
eingerückt die Bosse der Instanz, in der man gerade steckt. Beide
Antworten auf *wo bin ich* stehen damit gleichzeitig und dauerhaft da,
statt nacheinander in einer Brotkrume. Je Boss ein Punkt für „gelegt"
und, wo Taktik vorliegt, ein `TIPPS` daneben.

Der Inhaltsbereich zeigt dafür den **ausgewählten Boss** mit seinen drei
Rollen — also das, wofür links kein Platz ist. Eine Liste, die man ohnehin
zur Orientierung braucht, ein zweites Mal in der Mitte zu zeigen und dann
ausgerechnet die Mitte scrollen zu lassen, war der falsche Weg herum.

**Die Suche landet auf dem Treffer.** Wer „Sonya Darkhallow" eingibt,
kommt bei Sonya Darkhallow heraus und nicht auf einer Schlachtzugseite,
die gerade etwas anderes aufgeschlagen hat.

**Die Stufenbereiche der Dungeons stehen endlich da.** Die zweite Zeile
eines Eintrags in der Spalte erwartete bisher eine andere Form, als die
Schlachtzugseite lieferte — die Zeile wurde gebaut und blieb leer. Kein
Fehler, keine Meldung, nur eine Auskunft, die nie ankam. Jetzt steht bei
jedem Dungeon sein Stufenbereich und bei jedem Schlachtzug seine Grösse.

**Ausserdem:** die Einführung hat ein Kapitel über Instanzen und Rollen
bekommen, `/wc dungeons` führt direkt hin, und die Diagnose unter
*Einstellungen* zählt Dungeons und Dungeonbosse getrennt — weil sie einen
anderen Zustand haben als die Schlachtzugsbosse.

## [5.0.0.0] – 2026-09-18

**WeintCodex gibt es jetzt für World of Warcraft: Forever.**

Eigenes Addon, eigenes Repository, eigener Update-Kanal. Die Fassung für
Mists of Pandaria Classic läuft unverändert weiter.

Diese Fassung ist aus der MoP-Fassung hervorgegangen — durch **Wegnehmen,
nicht durch Neubau**, genau wie WeintCompanion 5. Die Oberfläche, die
Companion-Brücke, das Zugriffsprofil, die Anmeldeliste, der Kalender, die
Materialien und der Gruppencheck sind dieselben, erprobten Teile. Was an
Zahlen aus Mists of Pandaria hing, ist weg.

**Neues Aussehen („Graphit").** Ruhiger, neutraler und eine Spur kühler
Grund, eine Serifenschrift (Newsreader) für Überschriften, IBM Plex für
alles Bedienbare und Zahlen — und genau **ein** Akzent, der ausschliesslich
Bedeutung trägt. Dasselbe Bild wie in WeintCompanion; die Farbwerte sind
die Übersetzung von dessen `gui/theme/tokens.py`.

**Was wegfällt, und warum.** Simmen, WeakAuras, Sockelsteine,
Verzauberungsempfehlungen, Umschmieden, Tempo-Schwellen, BiS-Listen, der
Rotationshelfer, die Academy und WeintTV sind **nicht** dabei. Sie hingen
alle an Zahlen aus Mists of Pandaria — Spec-Profile, Statgewichte, Caps,
Sockelboni, Bossmechaniken. Für Forever sagt keine davon etwas aus, und
eine übernommene Bewertung hätte nicht geschwiegen, sondern jedem Spieler
Mängel vorgeworfen, die es in seinem Spiel gar nicht gibt.

**Die Bosslisten sind leer, und das mit Absicht.** Benannt sind die drei
Schlachtzüge des Erscheinungsinhalts — Barrow Deeps (10), Hyjal Summit (20),
Onyxias Hort (40) — und ihre Gruppengrösse, sonst nichts. Die Seite
*Schlachtzüge* sagt deshalb „noch nicht bekannt" statt „0 Bosse", und es
gibt dort keinen Fortschrittsbalken bei null Prozent. Was der Server
wirklich beantwortet — ob dieser Charakter eine gespeicherte ID trägt —
steht trotzdem da.

**Was bleibt:**

* *Übersicht* — was heute Abend zu tun ist, in drei Spalten.
* *Schlachtzüge* — Instanzen, gespeicherte IDs, Bossnotizen des Bots.
* *Anmeldung* — wer sich für Mittwoch und Donnerstag eingetragen hat.
* *Kalender* — Termin und Ingame-Einladung.
* *Gruppencheck* — Ausrüstung der ganzen Gruppe vor dem Pull.
* *Charakter* — was angelegt ist, und welche Twinks der Bot kennen soll.
* *Materialien* — Gildenbank-Bestand.
* *Import* — der `WCIMPORT:`-Weg aus Discord.
* *Companion* — Zustand der Brücke, in Klartext.
* *Einstellungen* — Fenster, Diagnose, Zugriffsprofil.

### Technisch

**Neue Dateien.** `data/raids.lua` (drei Schlachtzüge, leere Bosslisten mit
Zugriffsfunktionen, die „unbekannt" von „keine" trennen), `data/specs.lua`
(neun Klassen mal drei Talentbäume, Spiegelung von
`analyzer/data/specs.py` der Companion), `modules/raidpages.lua`,
`modules/companionpage.lua`.

**`modules/charakter.lua`** ist vollständig neu und von rund 7 900 auf gut
400 Zeilen geschrumpft. Die Ausrüstungsplätze werden über
`GetInventorySlotInfo` beim Client erfragt statt fest verdrahtet — ob es in
Forever einen Distanzplatz gibt, weiss der Client und nicht diese Datei.
`Snapshot()` liefert `nil`, wenn der Client nicht antwortet; das ist etwas
anderes als eine leere Ausrüstung, und die Übersicht unterscheidet das.

**`modules/groupcheck.lua`** zählt statt Verzauberungen und Sockeln jetzt
leere Plätze, zerbrochene Gegenstände und die durchschnittliche
Gegenstandsstufe. Eine unbekannte Stufe fällt aus dem Durchschnitt heraus,
statt ihn nach unten zu ziehen.

**`modules/companion.lua`** sendet `character_sheet` weiterhin, lässt aber
die Abschnitte ZÄHLER und BIS leer und die Felder `score`, `grade` und
`quality` unbesetzt. Der Vertrag sieht das ausdrücklich vor: `readiness()`
auf der Companion-Seite liefert dann `None` statt `0.0` — ein leerer Ring
statt eines roten.

**`modules/materials.lua`** führt keine Beobachtungsliste mehr. Ohne sie
nimmt der Gildenbankscan auf, was wirklich in den Fächern liegt, und setzt
**kein** Soll. Ein Posten ohne Soll bekommt keinen Statuspunkt und keinen
Balken — bis 3.x rechnete diese Stelle `pct = 0` und stellte jeden solchen
Posten rot als Engpass dar.

**Zwei kopflose Prüfläufe** unter `.github/tests/`, beide in der CI:
`load_test.lua` lädt das ganze Addon gegen eine Attrappe des Clients in der
Reihenfolge der `.toc`, `data_test.lua` prüft die Datentabellen und die
Fassungsangaben. Sie sind für dieses Repo wichtiger als für die
MoP-Fassung: es gibt kein Spiel, in dem sich etwas ausprobieren liesse.

**Die Schnittstellennummer `120000` in der `.toc` ist eine benannte
Vermutung.** Forever ist nicht erschienen. Stimmt sie nicht, gilt das Addon
als veraltet und lädt nur mit gesetztem Haken — eine Zeile, die dann zu
ändern ist.
