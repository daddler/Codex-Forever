--------------------------------------------------
-- WeintCodex :: Changelog-Daten
--
-- Wird von core/onboarding.lua fuer das Update-Popup genutzt. Neueste
-- Version zuerst! Bei jedem Release hier einen Eintrag ergaenzen -
-- parallel zu CHANGELOG.md und zu den beiden Versionsangaben in
-- WeintCodex.toc und core/main.lua. Die CI prueft, dass alle vier
-- dieselbe Fassung nennen (siehe .github/scripts/release_notes.py).
--
-- Stil der Notizen (gilt auch fuer die Tour und jeden anderen Text,
-- den ein Spieler zu sehen bekommt):
--
--   * Was der Spieler MERKT, nicht was umgebaut wurde.
--   * Erster Halbsatz farbig hervorgehoben, Rest in Ruhe.
--   * Kein "wir", kein "Bugfix", keine Dateinamen, keine Versionen
--     im Fliesstext.
--
-- Die Hervorhebung ist |cff7C6CFF...|r - der Akzent der Palette
-- "Graphit" (core/ui.lua). Wer hier eine andere Farbe setzt, setzt
-- eine zweite Bedeutungsfarbe in die Welt.
--------------------------------------------------

WeintCodex_ChangelogData = {
    {
        version = "1.2.0.5",
        date    = "02.01.2027",
        notes   = {
            "|cff7C6CFFDeinen Talentplan mit einem Klick vormerken|r: Folgst du einem Plan, steht oben im Talentfenster „Plan vormerken“ mit der Zahl der Punkte. Ein Klick setzt sie, etwa nach dem Verlernen. Gelernt wird erst, wenn du im Talentfenster selbst bestätigst. Lässt das Spiel das Vormerken nicht zu, sagt WeintCodex es dir.",
            "|cff7C6CFFZwei Spezialisierungen, zwei Pläne|r: WeintCodex merkt sich für jede deiner beiden Talentspezialisierungen, welchem Plan du folgst.",
            "|cff7C6CFFNummern und rote Kreuze stehen nur noch an deinen eigenen Talenten|r, nicht mehr bei Spielern, die du betrachtest, und nicht im Reiter der anderen Spezialisierung.",
        },
    },
    {
        version = "1.2.0.4",
        date    = "02.01.2027",
        notes   = {
            "|cff7C6CFFDer Talentplaner sieht jetzt nach Codex aus|r: deine Pläne links, die drei Bäume als Karten, darunter die Reihenfolge von Stufe 10 bis 60. Oben wechselst du die Klasse, etwa für Twinks.",
            "|cff7C6CFFVerskillt? Der Talentplaner zeigt es dir|r: Talente, die nicht in deinem Plan stehen, tragen ein rotes Kreuz, auch im Talentfenster des Spiels. Folgst du dem Plan, sagt dir WeintCodex einmal im Chat Bescheid. Mit „Plan anpassen“ rechnet er mit deinen gelernten Talenten weiter und nennt dir, was dafür wegfällt.",
            "|cff7C6CFFDeinen Stand aus dem Spiel übernehmen|r: Ist der Planer leer, füllst du ihn mit einem Klick mit den Talenten, die du schon gelernt hast.",
        },
    },
    {
        version = "1.2.0.3",
        date    = "01.01.2027",
        notes   = {
            "|cff7C6CFFDer Talentplaner ist jetzt zu finden|r: Oben im Talentfenster steht ein Knopf dafür. Bisher fehlte er, und der Planer öffnete sich nur mit /wcui talente. Auch die Suche und die Einstellungen unter „Stufenaufstieg“ führen hin.",
        },
    },
    {
        version = "1.2.0.2",
        date    = "01.01.2027",
        notes   = {
            "|cff7C6CFFKampfbericht zeigt jetzt auch Kämpfe von vorher|r: Nach dem Neuladen oder Aktualisieren blieb er leer, obwohl die Schadensanzeige den Kampf noch kannte. Auch Kämpfe, auf die sofort der nächste folgte, gehen nicht mehr verloren. Weiß das Spiel die Uhrzeit nicht mehr, steht „früher“ da.",
            "|cff7C6CFFPaladin: Das Feld zum Entfluchen leuchtet nur noch, wenn dein Zauber hilft|r: Mit „Läutern“ leuchtete es auch bei Magie, und der Klick bewirkte nichts. Was ein Zauber entfernt, liest das Addon jetzt aus seiner Beschreibung.",
        },
    },
    {
        version = "1.2.0.1",
        date    = "01.01.2027",
        notes   = {
            "|cff7C6CFF„Nachricht anzeigen“ klappt jetzt auch im Messenger|r: Stuft das Spiel Geflüstertes als möglicherweise anstößig ein, zeigt ein Klick die Nachricht direkt an dieser Stelle.",
            "|cff7C6CFFHält das Spiel deine eigene Nachricht zurück, siehst du das jetzt|r. Im Messenger steht dann „Nicht gesendet“ mit „Trotzdem senden“ und „Ändern“ – vorher sah sie aus wie verschickt.",
        },
    },
    {
        version = "1.2.0.0",
        date    = "01.01.2027",
        notes   = {
            "|cff7C6CFFKampfbericht nach jedem Kampf|r: wer wie viel Schaden und Heilung gemacht hat, wer unterbrochen hat, wer gestorben ist, deine Zauber gegen den Versuch davor und alle Versuche am selben Boss nebeneinander. Bosskämpfe bleiben auch nach dem Ausloggen da. Öffnen mit Klick auf die neue Zeile unten an der Schadensanzeige oder mit /wcui kampfbericht.",
            "|cff7C6CFFWoran bist du gestorben?|r Stell die Schadensanzeige auf „Tode“ und klick auf einen Namen: die letzten Treffer, von wem, wie viel, und wie viel Leben noch da war. Nennt das Spiel die Treffer nicht, steht das dort.",
            "|cff7C6CFFSchadensanzeige zeigt mehr|r: unten die ganze Gruppe, dein Platz und die Tode, im Tooltip alle Werte einer Person auf einen Blick, dazu „Ziele“ – gegen wen der Schaden ging. „Schaden an Gegnern“ lässt sich jetzt aufschlüsseln. Auf Wunsch: im Kampf dieser Kampf, danach die ganze Sitzung, und Fenster nur im Kampf, in der Gruppe oder in Instanzen.",
            "|cff7C6CFFUhrzeit vor jeder Chatnachricht|r. Ab Werk Stunde und Minute, auf Wunsch mit Sekunden – unter Chat in den Einstellungen. Hast du im Spiel schon selbst eine Anzeige gewählt, bleibt sie.",
            "|cff7C6CFFBeute: Alle Gegenstände|r. Über 25.000 Gegenstände nach Namen durchsuchen, für jede Klasse, mit Filtern für Art, Qualität, Stufe und „für mich tragbar“. Wo bekannt, steht dabei, woher das Teil kommt. Auch die Suche oben links findet sie.",
            "|cff7C6CFFEntfluchen auf Klick leuchtet jetzt auch im Kampf|r. Bisher gingen die Kästchen aus, sobald der Kampf begann, und kamen erst danach wieder. Ob auch der Ton im Kampf kommt, entscheidet das Spiel.",
            "|cff7C6CFFAbklingzeiten der Gruppe|r: ein kleines Fenster zeigt, wer Unterbrechen, Spott oder Schutzzauber bereit hat. Es ist ab Werk aus, einschalten unter „Hinweise & Warnungen“ → „Abklingzeiten“. Ausgetauscht wird still und nur mit deiner Gruppe; in Bosskämpfen sperrt das Spiel den Austausch, dann steht „bereit?“ für den Stand von vorher.",
            "|cff7C6CFFFilter neben der Gruppensuche|r: welche Rolle noch fehlt, etwa deine Stufe, Gilde und Freunde, dazu eine Suche und wer in jeder Gruppe ist. Unpassende Einträge werden in der Liste des Spiels blasser.",
            "|cff7C6CFFZwischenzeiten und Läufe|r: im Schlachtzug siehst du bei jedem Boss, wie weit du vor oder hinter deinem besten Lauf liegst. Auf der Dungeon- und Raidseite stehen unter „Dein Stand“ deine letzten Läufe mit Zeit.",
            "|cff7C6CFFSo viel Leben nehmen deine DoTs noch|r: ein heller Abschnitt auf dem Lebensbalken, an Plaketten und am Ziel. Liegt er über dem ganzen Leben, reichen sie.",
            "|cff7C6CFFNächste Talente direkt im Talentfenster|r: folgst du einem Talentplan, sind dort die nächsten fünf Punkte markiert. Auch der Hinweis beim Stufenaufstieg, welches Talent dran ist, erscheint jetzt wirklich.",
            "|cff7C6CFFDaten nachgezogen|r: Beute, Quests, Rezeptquellen und die Zeiten für mehrere Raidbosse sind auf dem Stand vom 1. Januar. Einige Quests der Baumrindenfurbolgs erscheinen jetzt erst ab neutralem Ruf.",
        },
    },
    {
        version = "1.1.52.0",
        date    = "31.12.2026",
        notes   = {
            "|cff7C6CFFQuests automatisch annehmen klappt jetzt auch mit Gesprächen im Codex-Stil|r. Dort wurde aus einem Gespräch heraus oft gar nicht angenommen.",
            "|cff7C6CFFDie Automatik bleibt nicht mehr hängen|r: Eine Quest, die sich nicht abgeben lässt oder die du ablehnst, versperrt nicht länger die übrigen. Nimmt das Spiel eine Belohnung nicht gleich an oder kommt die Questliste zu spät, wird noch einmal nachgefasst.",
            "|cff7C6CFFManches bleibt jetzt bewusst dir überlassen|r: wiederholbare Spenden, Quests, deren Abgabe Gold kostet, und solche, die dich für PvP markieren. Umschalt beim Ansprechen hält das ganze Gespräch an, nicht nur den Moment.",
            "|cff7C6CFFQuests aus Gegenständen|r werden ebenfalls angenommen, statt nur als Hinweis in der Questliste zu landen.",
        },
    },
    {
        version = "1.1.51.0",
        date    = "31.12.2026",
        notes   = {
            "|cff7C6CFFJäger: Der Hinweis auf die passende Fährte soll jetzt auch im Dungeon erscheinen|r. Dort nennt das Spiel die Art des Gegners nur verschlüsselt, und der Hinweis schwieg. Jetzt wählt das Spiel die passende Zeile selbst aus – die Fährte stellst du dann von Hand um, anklicken geht dabei nicht.",
            "|cff7C6CFFDer Hinweis kommt auch im Kampf|r, ohne dass „Auch im Kampf“ an sein muss. Kommt trotzdem keiner, nennt /wcui prüfen unter „Passende Fährte“ den Grund.",
        },
    },
    {
        version = "1.1.50.0",
        date    = "31.12.2026",
        notes   = {
            "|cff7C6CFFDie Sim-Anleitung erklärt jetzt auch den Vergleich deiner Taschen|r: ein eigener Schritt mit Bild, vom Öffnen der Bank bis zur besten Ausrüstung. Du findest ihn mit /wc sim hilfe unter „Taschen vergleichen“.",
        },
    },
    {
        version = "1.1.49.1",
        date    = "31.12.2026",
        notes   = {
            "|cff7C6CFFVon „Kompakt“ zurück auf „Groß“ geht wieder|r: War vorher die Raidplanung offen, brach das Umschalten mit einer Fehlermeldung ab, und das Fenster blieb halb umgebaut stehen.",
        },
    },
    {
        version = "1.1.49.0",
        date    = "30.12.2026",
        notes   = {
            "|cff7C6CFFWelche Teile aus deinen Taschen sind die besten?|r Codex legt der Companion jetzt auch bereit, was an Ausrüstung in deinen Taschen und in der Bank liegt. In der Companion klickst du unter „Sim“ → „Taschen“ an, was du vergleichen willst, und bekommst die beste Zusammenstellung und das beste Teil je Platz.",
            "|cff7C6CFF„Raus da!“ warnt jetzt auch mitten im Kampf|r: Stehst du in Feuer, Blizzard, einer Giftwolke oder einer Pfütze eines Bosses, kommt der Ton sofort. Bisher blieb er im Kampf meistens stumm, weil das Spiel den Schaden dort verdeckt. Fast 200 Bodeneffekte sind hinterlegt, dazu erkennt Codex Lava und Schaden im Sekundentakt.",
            "|cff7C6CFFSim bereitlegen, wann du willst|r: Auf der Seite „Charakter“ gibt es dafür jetzt einen Knopf, ebenso in den Einstellungen und in der Suche. Ist der Sim für den Charakter noch aus, schaltet „Bereitlegen“ ihn ein.",
            "|cff7C6CFFBosse stehen auf den Dungeonkarten dort, wo sie wirklich stehen|r: Ihre Orte sind jetzt aus echten Kämpfen gemessen. 48 Bosse, die bisher ganz fehlten, sind eingezeichnet, darunter alle in Blackmaw Hold und fast alle der Scholomance; 22 falsche Punkte sind berichtigt, etwa Lord Pythas, Skum und Jed Runewatcher.",
            "|cff7C6CFFTreppen sind auf den Karten klar zu erkennen|r: Ein dunkles Schild mit Stufen und einer Zahl zeigt, auf welche Ebene der Weg führt; ein Klick wechselt dorthin. Das gibt es jetzt für fast alle Dungeons mit mehreren Ebenen. Kennt Codex den Ort eines Bosses nicht, sagt es die Karte.",
            "|cff7C6CFFJäger: Codex nennt die passende Fährte|r – hast du Verbessertes Fährtenlesen und im Dungeon einen Gegner im Ziel, zu dem deine Fährte nicht passt, steht die richtige da. Ein Klick stellt sie um. Abschalten: Erinnerungen → Anzeige.",
            "|cff7C6CFFJäger: Deine Fährte bleibt, wie du sie wählst|r: Läuft „Wildtiere aufspüren“ oder eine andere Suche, meldet WeintCodex nicht mehr, dass die Mineraliensuche aus ist, und der Wechsel zwischen Kräutern und Erz stellt sie nicht mehr um. In Dungeons und Schlachtzügen kommt dieser Hinweis gar nicht mehr.",
            "|cff7C6CFFFür den Vergleich brauchst du|r Companion 1.12.0 und Stufe 60. Damit auch die Bank dabei ist, öffne sie vorher einmal.",
        },
    },
    {
        version = "1.1.48.0",
        date    = "30.12.2026",
        notes   = {
            "|cff7C6CFFKeine Wege mehr umsonst|r: Die Seite der Tiefengrabhügel nennt jetzt den nächsten Schritt zur Brosche. Der Pfeil zur Händlerin in Winterquell erscheint erst, wenn dein Ruf für ihre Ware reicht.",
            "|cff7C6CFFDie Eulenstatuette zählt nur einmal|r: Die Seite rechnete bisher mit mehreren. Jetzt steht dort, wie viele Bosssiege dir mit und ohne sie fehlen. Hast du sie in der Tasche, führt dich ein Pfeil zu Thera Duskwhisper.",
            "|cff7C6CFFKeine Bank, wo keine ist|r: Im Westen von Dalaran (Die Abendruh) stand auf Karte und Minikarte ein Banksymbol, dort gibt es aber keine Bank.",
            "|cff7C6CFFDer Rufbalken bleibt in seiner Karte|r: Beim ersten Öffnen lief er quer über die rechte Spalte.",
        },
    },
    {
        version = "1.1.47.0",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFKeine Quests mehr, für die dir der Ruf fehlt|r: Die Questhilfe vergleicht jede Quest mit deinem Ruf. Im Bau der Baumrindenfurbolgs am Hyjal stehen die Quests zum Beispiel erst auf der Karte, wenn die Furbolgs dir nicht mehr feindlich gesinnt sind.",
            "|cff7C6CFFRufquests erscheinen, sobald du sie annehmen kannst|r: Bisher blieben Quests mit bekannter Rufbedingung immer ausgeblendet, auch wenn dein Ruf längst reichte. Das betrifft etwa Holzschlundfeste, Argentumdämmerung und die Zentauren in Desolace.",
            "|cff7C6CFFWelcher Ruf fehlt?|r Klickst du im Chat auf einen Questlink, steht unter dem Tooltip, ab welcher Rufstufe es die Quest gibt und wo du gerade stehst.",
        },
    },
    {
        version = "1.1.46.0",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFWo farme ich das am besten?|r Unter „Berufe“ gibt es jetzt „Farmen“: für Kräuter, Erz, Stoff, Leder, Elementares, Kochzutaten und Fisch die ergiebigsten Gebiete, passend zu deiner Stufe und Fertigkeit – mit Karte, Gegnern und Chancen.",
            "|cff7C6CFFWelche Gegner sich lohnen|r: „Lohnt sich“ ordnet die Gegner deiner Stufe nach dem Wert ihrer Materialien, gerechnet mit den Preisen aus deinen Scans im Auktionshaus.",
            "|cff7C6CFFFarmroute auf Knopfdruck|r: Für Kräuter und Erz legt Codex in dem Gebiet eine Route an, der Questpfeil führt dich. Eine vorhandene Route wird erst nach einem zweiten Klick ersetzt. Der Sammel-Atlas muss dafür an sein.",
            "|cff7C6CFFMerkliste mit Fundorten|r: Bei jedem Material steht jetzt auch, wo es wächst, liegt oder wer es fallen lässt.",
            "|cff7C6CFF52 weitere seltene Gegner|r, die meisten in den Flusslanden, am Hyjal und in den Östlichen Pestländern.",
            "|cff7C6CFFBehälter von selbst öffnen|r (Taschen-Helfer, ab Werk aus): Muscheln, Kisten und Beutel gehen nacheinander auf, nie im Kampf und nie, solange Händler, Post oder Bank offen ist.",
            "|cff7C6CFF„Material für“ im Tooltip|r (Taschen-Helfer, ab Werk aus): welche Berufe ein Material brauchen und wie viele Rezepte davon du schon kannst.",
            "|cff7C6CFFBosszeiten|r: Tigerfuror beim Rat der Dornen ist neu, Mehrfachschuss bei Fährtenleser Stillwind genauer, und Del'lynars Unaufhaltsamer Vorstoß steht nicht mehr doppelt da.",
            "|cff7C6CFFBlackrockspitze|r: Im Stadion von Blackrock zeigt die Dungeonkarte die richtige Ebene.",
            "|cff7C6CFFFraktion nicht in deiner Rufliste?|r Die Schlachtzugseite sagt jetzt, woran das vermutlich liegt.",
        },
    },
    {
        version = "1.1.45.0",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFRuf für die letzten Bosse der Tiefengrabhügel|r: Qual der Sayaad, Del'lynar Sangholz, Sonya Darkhallow und Umbrinoth stehen hinter einer Tür. Die Schlachtzugseite zeigt jetzt, welchen Ruf du dafür brauchst, wo du stehst und wie viel noch fehlt.",
            "|cff7C6CFFWo du den Ruf bekommst|r: Gegner, Bosse und Eulenstatuetten mit ihren Mengen stehen daneben, dazu ein Questpfeil zur Rüstmeisterin in Winterquell.",
            "|cff7C6CFFDer Weg zur Brosche Schritt für Schritt|r: von den fünf Splittern bis zur letzten Quest, mit deinem Stand. Du findest ihn auch unter „Endgame · Einstimmungen“ und im Tracker.",
            "|cff7C6CFFJeder Boss sagt, was er damit zu tun hat|r: Die ersten fünf nennen ihren Splitter, die übrigen tragen „Brosche“ in der Liste, bis du sie hast.",
            "|cff7C6CFFHyjalgipfel und Onyxias Hort|r brauchen keinen Ruf. Das steht jetzt ebenfalls dort, bei Onyxia mit dem Amulett, das jeder selbst braucht.",
        },
    },
    {
        version = "1.1.44.0",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFReihenfolge deiner Zauber ändern|r: Unter „Gruppenrahmen · Symbole“ legt „In eine Reihe“ alle eigenen Zauber nebeneinander. Zieh einen an eine andere Stelle, und die übrigen rücken zur Seite.",
            "|cff7C6CFFPlätze tauschen|r: Lässt du einen Zauber auf einem anderen los, wechseln beide den Platz. Vorher lagen sie übereinander.",
            "|cff7C6CFFDie ganze Reihe auf einmal|r: Über den Griff „Reihe ziehen“ verschiebst du alle zusammen und stellst eine gemeinsame Größe ein. Einzelne Zauber kannst du jederzeit wieder herausziehen.",
        },
    },
    {
        version = "1.1.43.0",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFHoTs und Symbole selbst platzieren|r: Unter „Gruppenrahmen · Symbole“ ziehst du jeden Zauber in ein großes Vorschaubild deines Rahmens, genau dorthin, wo du ihn sehen willst. Du kommst auch von den Klickzaubern dorthin.",
            "|cff7C6CFFAlles lässt sich verschieben|r: eigene Zauber, Buffs, Debuffs, Rolle, Krone, Zielmarkierung und fehlende Buffs. Jedes Symbol hat seine eigene Größe. Aus dem Bild gezogen, ist es weg, und „Rückgängig“ holt es zurück.",
            "|cff7C6CFFBis zu acht Zauber|r statt vier, auch aus deinem Zauberbuch. Jede Klasse merkt sich ihre eigenen.",
            "|cff7C6CFFGilt für die eigenen Gruppenrahmen|r von WeintCodex. Nutzt du die Rahmen des Spiels, bestimmt weiter das Spiel die Plätze.",
        },
    },
    {
        version = "1.1.42.0",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFRezeptbücher der ganzen Gilde|r: Unter „Berufe · Gilde“ stehen jetzt auch Mitglieder ohne WeintCodex, mit Fertigkeit und allen gelernten Rezepten. Die Angaben kommen von Blizzard und zeigen den Stand vom letzten Ausloggen.",
            "|cff7C6CFFBerufslinks öffnen das echte Buch|r: Kann das Spiel einen Link nicht öffnen, zeigt WeintCodex das Rezeptbuch des Spielers. Fremde Spieler schlägst du vorher in der Companion nach.",
            "|cff7C6CFFDafür brauchst du die Companion|r ab Fassung 1.10.0. Sie holt die Bücher, im Spiel sind sie nach dem nächsten Einloggen oder /reload da.",
            "|cff7C6CFFGleiche Vornamen|r in der Gilde werden nicht mehr verwechselt: Überall steht der volle Name, wenn er bekannt ist.",
            "|cff7C6CFFErste Hilfe|r wird jetzt auch mit der Gilde geteilt, bisher kam sie bei anderen nie an.",
        },
    },
    {
        version = "1.1.41.4",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFWarum ein Berufslink nicht aufgeht|r: Das Spiel öffnet ihn nur, wenn ihr beide im Hintergrund zum selben Server gehört. Ist das nicht so, sagt WeintCodex es dir sofort. Ein Treffen in derselben Stadt hilft leider nicht.",
            "|cff7C6CFFKeine Rezeptliste auf Verdacht|r: Nach einem Klick auf einen Berufslink öffnet sich nur noch ein Buch, dessen Rezepte wirklich bekannt sind.",
        },
    },
    {
        version = "1.1.41.3",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFBerufsbücher der Gilde werden gemerkt|r: Geht der Berufslink eines Gildenmitglieds einmal auf, kennt WeintCodex dessen Rezepte ab dann – auch wenn der andere kein WeintCodex nutzt und der Link später nicht aufgeht.",
            "|cff7C6CFFHilfe, wenn ein Berufslink nicht aufgeht|r: WeintCodex sagt, wo der andere gerade ist, und öffnet alle Rezepte des Berufs zum Nachschlagen. Am ehesten klappt der Link in derselben Stadt mit gleicher Nummer im Handelschannel.",
            "|cff7C6CFFFremde Rezepte landen nicht mehr bei dir|r: Ein geöffnetes Berufsbuch eines anderen zählte bisher als dein eigenes. Hast du so eines im selben Beruf angesehen, öffne einmal dein eigenes Berufsfenster, dann stimmt wieder alles.",
            "|cff7C6CFFSuchfeld bei den Berufen der Gilde|r: Es wird nicht mehr vom Knopf „Aufträge“ verdeckt.",
        },
    },
    {
        version = "1.1.41.2",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFBerufslinks im Chat laufen nicht mehr ins Leere|r: Öffnet das Spiel den verlinkten Beruf eines Gildenmitglieds nicht, zeigt WeintCodex ein Rezeptbuch mit allem, was mit dessen Fertigkeit möglich ist – auch wenn der andere kein WeintCodex nutzt. Was wirklich gelernt ist, musst du dann noch erfragen.",
        },
    },
    {
        version = "1.1.41.1",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFVerschwundene Aktionsleisten kommen zurück|r: War eine Leiste nach dem Einloggen gar nicht zu sehen und erst im Bearbeitungsmodus wieder da, setzt WeintCodex sie jetzt an ihren gemerkten Platz.",
        },
    },
    {
        version = "1.1.41.0",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFAktionsleisten bleiben nicht mehr oben links hängen|r: Lag eine Leiste nach dem Einloggen in der Ecke, bis du den Bearbeitungsmodus geöffnet hast, holt WeintCodex sie jetzt zurück. Dafür musst du den Bearbeitungsmodus einmal öffnen und schließen, dann ist der Platz gemerkt.",
        },
    },
    {
        version = "1.1.40.1",
        date    = "29.12.2026",
        notes   = {
            "|cff7C6CFFErst die Anleitung, dann der Hinweis|r: Auf Stufe 60 erklärt dir die Sim-Anleitung zuerst, was der Sim ist und was er dir bringt. „Neuer Sim empfohlen“ kommt erst danach.",
            "|cff7C6CFFDie Anleitung geht nicht mehr verloren|r: Schließt du sie sofort wieder oder lädst neu, kommt sie beim nächsten Einloggen noch einmal. Mit diesem Update erscheint sie bei allen auf Stufe 60 ein weiteres Mal.",
        },
    },
    {
        version = "1.1.40.0",
        date    = "28.12.2026",
        notes   = {
            "|cff7C6CFFNeue Sim-Anleitung mit Bildern|r: Acht kurze Seiten zeigen, wie du auf Stufe 60 herausfindest, welcher Gegenstand dir mehr bringt. Vom Bereitlegen im Spiel über die Companion bis zum Vergleich im Tooltip.",
            "|cff7C6CFFDein Stand auf einen Blick|r: Links siehst du, was schon erledigt ist und was noch fehlt. Ein Klick darauf führt zur passenden Seite.",
            "|cff7C6CFFSie kommt einmal von selbst|r: Beim Einloggen auf Stufe 60 oder kurz nach dem Aufstieg. Mit „Später“ meldet sie sich beim nächsten Einloggen noch einmal.",
            "|cff7C6CFFEhrlich zu deiner Klasse|r: Gibt es für eine deiner Skillungen noch keinen oder nur einen vorläufigen Sim, steht das dabei. Der Hinweis verschwindet von selbst, sobald sie unterstützt wird.",
            "|cff7C6CFFJederzeit wieder da|r: Mit /wc sim hilfe, unter Einstellungen → Zugriff & Daten oder über die Suche. Die letzte Seite hilft, wenn etwas nicht klappt.",
            "|cff7C6CFFKeine falsche Erinnerung mehr bei neuen Magiern und Hexenmeistern|r: Frostrüstung und Dämonenhaut auf Rang 1 werden jetzt erkannt. Bisher stand „fehlt“ da, obwohl der Buff aktiv war.",
        },
    },
    {
        version = "1.1.39.3",
        date    = "28.12.2026",
        notes   = {
            "|cff7C6CFFBosszeiten neu gemessen|r: 246 Bosse haben jetzt vorhergesagte Zeiten, bisher waren es 241. Die Fenster beruhen auf bis zu 30 Siegen je Boss aus aktuellen Kampfaufzeichnungen.",
            "|cff7C6CFFMehr Fähigkeiten bei Raidbossen|r: Zum Beispiel bei Sylvestris und Sturmgeist und beim Rat der Dornen. Auch späte Fähigkeiten zählen jetzt, die in schnellen Kämpfen oft gar nicht mehr kommen.",
        },
    },
    {
        version = "1.1.39.2",
        date    = "28.12.2026",
        notes   = {
            "|cff7C6CFFAktionsleisten bleiben stehen|r: Bemisst das Spiel eine Leiste neu, rutschen ihre Tasten nicht mehr nach oben und kurz darauf wieder zurück.",
            "|cff7C6CFFWandert die Hauptleiste trotzdem?|r Dann /wcui prüfen eingeben: Unter „Leiste 1“ steht, was sich dabei geändert hat.",
        },
    },
    {
        version = "1.1.39.1",
        date    = "28.12.2026",
        notes   = {
            "|cff7C6CFFName kopieren im Flüsterfenster|r: Rechtsklick auf den Namen, dann „Charaktername kopieren“ zeigt jetzt ein kleines Fenster mit dem markierten Namen für Strg+C statt einer Fehlermeldung.",
            "|cff7C6CFFKlick auf den Namen im Flüsterfenster|r: Ein Linksklick setzt die Schreibmarke ins Fenster, und „Flüstern“ im Menü bleibt auch dort. Bisher ging dabei die Chatzeile des Spiels auf, und das konnte den Chat bis zum Neuladen sperren.",
        },
    },
    {
        version = "1.1.39.0",
        date    = "28.12.2026",
        notes   = {
            "|cff7C6CFFAlles Neue ist erst einmal aus|r: Was hier steht, schaltest du in den Einstellungen selbst ein. Nur die neuen Ansichten im Inventar und im Gruppencheck sind gleich da.",
            "|cff7C6CFFCharaktere im Vergleich|r: Im Inventar stehen alle Charaktere nebeneinander – Stufe, Erholung, Ausrüstung, Spielzeit und Gold. Dazu, wie lange deine letzten Stufen gedauert haben.",
            "|cff7C6CFFGoldbuch|r: Woher dein Gold kommt und wohin es geht, für heute, 7, 30 oder 60 Tage. Auch im Inventar.",
            "|cff7C6CFFSchnäppchen|r: Was im letzten Scan des Auktionshauses weniger kostete, als der Händler zahlt oder das Entzaubern bringt.",
            "|cff7C6CFFGruppencheck sieht mehr|r: Talente und fehlende Verzauberungen jedes Spielers, dazu die durchschnittliche Gegenstandsstufe der Gruppe.",
            "|cff7C6CFFLeistenbelegung sichern|r: Alles, was auf deinen Aktionsleisten liegt, unter einem Namen speichern und nach dem Umskillen zurückholen.",
            "|cff7C6CFFWeniger Klicks|r: Beschwörungen, Wiederbelebungen und Einladungen von Freunden annehmen lassen, Seelenbindung beim Plündern bestätigen, im Schlachtfeld gleich freilassen.",
            "|cff7C6CFFMakros, die sich selbst aktualisieren|r: Heiltrank, Verband, Essen, Gesundheits- und Manastein – das Makro nimmt immer das Beste aus deiner Tasche.",
            "|cff7C6CFFTaschen-Helfer|r: Mit Alt+Klick behalten oder als Schrott markieren, nicht Benutzbares rot, Wert der Taschen am Gold.",
            "|cff7C6CFFNotizen zu Spielern|r: Rechtsklick auf einen Namen: guter Tank, guter Heiler, meiden oder ein eigener Satz. Nur du siehst es.",
            "|cff7C6CFFRezepthändler auf der Weltkarte|r: Wo es ein Rezept gibt, das dir fehlt, und auf Wunsch ein Hinweis, wenn du daran vorbeikommst.",
            "|cff7C6CFFBildschirm und Chat aufräumen|r: Gebietsnamen, Banner und nervige Klänge ausblenden, Werbung im Handelskanal verbergen.",
            "|cff7C6CFFMehr Hinweise|r: wenig Leben, fehlender Gesundheits- oder Manastein, Angel oder leere Hand im Kampf, Zeiten im Schlachtfeld, und eine Warnung, wenn eine Quest eine andere schließt.",
            "|cff7C6CFFKarte und Beute|r: Umschalt+Rechtsklick blendet einen Questgeber aus. Erfüllte Wünsche verschwinden auf Wunsch von der Wunschliste.",
            "|cff7C6CFFRaidbosse genauer|r: Beim Rat der Dornen gibt es Leisten für Rindenhaut und Insektenschwarm, sechs Raidbosse zeigen mehr Fähigkeiten. Dazu neue Quests und Beute.",
            "|cff7C6CFFBerufe|r: Vier Rezepte nannten falsche Materialien, etwa die SAF-T-Geräte der Ingenieure. Bei vier Verzauberungen steht jetzt, welche Quest sie gibt.",
        },
    },
    {
        version = "1.1.38.1",
        date    = "27.12.2026",
        notes   = {
            "|cff7C6CFFKein falscher Alarm zu Auren mehr|r: Die Meldung, der Container des Spiels zeige keine Symbole, konnte nach einer einzigen Prüfung erscheinen, obwohl alles funktionierte. Codex prüft jetzt mehrmals und schreibt dazu nichts mehr in den Chat.",
        },
    },
    {
        version = "1.1.38.0",
        date    = "27.12.2026",
        notes   = {
            "|cff7C6CFFPaladin: Stapel am Siegel|r: Sammelt dein Talent Kopien des Siegels, steht ihre Zahl jetzt direkt am Siegel-Symbol, auch im Kampf. Bei 3 bekommt es einen leuchtenden Rand: Zeit, das Siegel zu wechseln. Abschaltbar bei den Buffzeiten.",
            "|cff7C6CFFRestzeit am Siegel stimmt wieder|r: Treffer deines Siegels konnten die Uhr am Symbol zurück auf 30 Sekunden stellen, obwohl das Siegel weiter ablief. Dasselbe galt für Blitzschlagschild und Waffe des Windzorns beim Schamanen.",
        },
    },
    {
        version = "1.1.37.0",
        date    = "25.12.2026",
        notes   = {
            "|cff7C6CFFDein Chat bleibt im Kampf eher frei|r: Durfte „Danke für Buffs“ nicht selbst flüstern, öffnete es ungefragt die Chatzeile. Danach konnte das Spiel im Kampf das Senden sperren. Jetzt kommt nur ein Hinweis mit dem Namen zum Anklicken.",
            "|cff7C6CFFNachricht nicht gesendet?|r Sperrt das Spiel deine Nachricht, sagt WeintCodex es dir sofort und was hilft.",
            "|cff7C6CFFGenauere Fehlerberichte zum Chat|r: „Melden“ nennt jetzt, was die Chatzeile zuletzt angefasst hat – nie, was du schreibst oder wem.",
        },
    },
    {
        version = "1.1.36.0",
        date    = "24.12.2026",
        notes   = {
            "|cff7C6CFFKlassenquests passen zu deinem Volk|r: „Verzweifeltes Gebet“ bekommen nur Zwerge. Menschen sehen dafür „Göttliche Anmut“, Gnome „Verwirrender Lichtblitz“ und „Notfallplan“. Auch bei anderen Klassen stimmten Völker und Geber nicht immer.",
            "|cff7C6CFFDieselbe Quest steht nur noch einmal da|r: Gibt es sie bei mehreren Lehrern, nennt die Zeile den nächsten. Die übrigen stehen im Tooltip und rechts.",
            "|cff7C6CFFGeber mit Namen und Ort|r: Fast jede Klassenquest nennt jetzt, bei wem sie beginnt, und führt dich dorthin.",
            "|cff7C6CFF„Noch nicht im Spiel“|r: Quests zu Raids, die Forever noch nicht hat, stehen nicht mehr unter „Jetzt möglich“ und nicht mehr auf der Karte.",
            "|cff7C6CFFQuests nur für Skyborne|r erscheinen auf der Karte nicht mehr bei allen anderen Völkern.",
        },
    },
    {
        version = "1.1.35.0",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFFGelegte Raidbosse werden wieder abgehakt|r: Auf deutschen Clients kam der Stand dieser Woche nie an, weil die Raids dort anders heißen. Wipes und der beste Versuch zählen jetzt auch, ohne dass der Boss im Codex aufgeschlagen ist.",
            "|cff7C6CFFRaids und Bosse heißen wie im Spiel|r: „Hyjalgipfel“, „Die Tiefengrabhügel“, „Frostheuler“. Den englischen Namen nennt die Bossseite daneben, und die Suche findet beide. Auch die Karten der Raids sind deutsch beschriftet, und die Bosse stehen in der Reihenfolge des Spiels.",
            "|cff7C6CFFMehr Zeiten im Bossmod|r: Del'lynar Sangholz und Sonya Darkhallow sind neu dabei, dazu der Rat der Dornen und die Zeit bis zum Berserker bei Sonya, Fährtenleser Stillwind und Umbrinoth.",
            "|cff7C6CFFFlugzeiten stimmen, auch wenn du früher landest|r: Wer über den Knopf des Spiels am nächsten Halt ausstieg, bekam die kurze Zeit als Dauer der ganzen Strecke. Falsche Zeiten berichtigt der nächste ganze Flug.",
            "|cff7C6CFF„Feld der Ehre“|r kennt auch die siebte Woche. Neue Quests, Beute der Raids und Rezeptquellen sind nachgetragen.",
        },
    },
    {
        version = "1.1.34.0",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFFAngenommene Wochenquests leuchten nicht mehr|r: „Gefragt: Seuchenaufzeichnungen“ war noch unbekannt und wurde darum weiter als annehmbar angezeigt. Jetzt steht sie mit ihren drei Bossen da, auch in der Übersicht und auf der Dungeonkarte.",
            "|cff7C6CFFNur eine „Gefragt“-Quest je Woche|r: Solange nicht klar ist, welche dran ist, nennt die Seite die vier Möglichkeiten und nicht mehr jede als annehmbar.",
            "|cff7C6CFF„Her mit dem Geld!“|r leuchtet erst, wenn du einen Undermine-Real hast. Vorher führt der Knopf zu den Bossen, die ihn fallen lassen.",
            "|cff7C6CFFNeue Wochenquests erkennt die Seite selbst|r, sobald du sie annimmst.",
        },
    },
    {
        version = "1.1.33.0",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFFDein Charakter als Bild in der Companion|r: Mit „/wc foto“ fotografiert das Spiel deinen Charakter, so wie er gerade aussieht, mit Transmogrifikation. Danach einmal neu laden. Die Companion zeigt ihn auf der Seite „Sim“ zwischen deiner Ausrüstung.",
        },
    },
    {
        version = "1.1.32.2",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFFSims gehen auch nach dem Ausloggen|r: Ausrüstung und Talente für die Companion bleiben gespeichert. Bisher konnte beim Ausloggen eine leere Anfrage übrig bleiben, und „Sim starten“ war gesperrt. Einmal einloggen, kurz warten und wieder ausloggen genügt.",
            "|cff7C6CFFSpezialisierungen heißen überall richtig|r: Beim Schurken steht im Tooltip „Täuschung“ statt „Feingefühl“, dazu wieder die Rolle.",
            "|cff7C6CFFDer Talentplaner|r zeigt die Baumnamen der gewählten Klasse, nicht die deiner eigenen.",
        },
    },
    {
        version = "1.1.32.1",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFFDas Flüsterfenster bleibt offen|r: Talente, die große Karte, ein Ladebildschirm oder der Tod schließen es nicht mehr. Nur Esc, das × und das Symbol schließen es.",
            "|cff7C6CFFAuch die erste Nachricht schreibst du im Fenster|r: Nach „/w Name“ oder Rechtsklick → Flüstern steht die Schreibmarke gleich im Flüsterfenster, nicht mehr unten im Chat. Im Kampf bleibt die Chatzeile offen – klick dann ins Fenster.",
            "|cff7C6CFFKeine Fehlermeldung mehr, wenn du es selbst schließt|r: Was in diesem Augenblick ankam, bleibt ungelesen und steht als Zahl am Symbol.",
            "|cff7C6CFFHalb Getipptes gehört zu einem Gespräch|r: Meldet sich jemand anderes, steht dein Entwurf nicht mehr in dessen Feld. In der Liste ist er als „Entwurf“ zu sehen.",
            "|cff7C6CFFDeine Lesestelle bleibt stehen|r: Kommt beim Hochblättern etwas Neues, erscheint unten „Neue Nachricht“. Auch markierter Text bleibt markiert.",
            "|cff7C6CFFDas × nimmt ein Gespräch nur aus der Liste|r: Im Verlauf bleibt es stehen. Ganz löschen lässt es sich dort.",
            "|cff7C6CFFEine aufgeräumte Liste|r: Name, Zeit, Text und Zahl überdecken sich nicht mehr. Der Rest steht im Tooltip der Zeile.",
            "|cff7C6CFFJede Person nur einmal|r: „/w anna“ und „Anna“ landen im selben Gespräch. Battle.net-Freunde aus älteren Sitzungen werden nicht mehr verwechselt.",
        },
    },
    {
        version = "1.1.32.0",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFFSpezialisierung im Spieler-Tooltip|r: Eine eigene Zeile zeigt Symbol, Name und Rolle, zum Beispiel „Schutz · Tank“. Darunter steht wie bisher die Verteilung der Talentpunkte.",
        },
    },
    {
        version = "1.1.31.2",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFFAuktionspreise sind vollständig|r: Der Server schickt die Auktionen in Stücken über fast eine Minute. Bisher war der Scan nach dem ersten Stück fertig, und viele Gegenstände standen zu Unrecht als „nicht mehr im Angebot“ da.",
            "|cff7C6CFFWeniger Warten beim Scannen|r: Sind deine Preise frisch, springt „Preise scannen“ nicht mehr in die langsame Suche Seite für Seite. Du siehst stattdessen, wie alt sie sind und wann der nächste Scan geht; ein zweiter Klick sucht trotzdem.",
            "|cff7C6CFFDer Knopf zeigt, was gerade passiert|r: wie lange der Server schon braucht und wie viel geladen ist. Handeln kannst du währenddessen, nur das Auktionshaus muss offen bleiben.",
            "|cff7C6CFFSeltener vergeblich gewartet|r: Ist das Auktionshaus beim Öffnen beschäftigt, wartet die Anfrage kurz, statt verloren zu gehen.",
        },
    },
    {
        version = "1.1.31.1",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFF„Nur Quests des Gebiets“ trifft jetzt das richtige Gebiet|r: Bisher konnte die Liste Quests von der Karte zeigen, die du zuletzt auf der Weltkarte angesehen hast. Jetzt zählt nur, wo du stehst.",
            "|cff7C6CFFMehr Quests am richtigen Ort|r: Auch Klassen- und Berufsquests erscheinen, wenn ihre Ziele oder ihre Abgabe im Gebiet liegen. Dasselbe gilt für Quests, bei denen du hier gerade vorankommst.",
            "|cff7C6CFF„Nur Quests des Dungeons“|r: Quests von draußen bleiben nicht mehr in der Liste stehen, und die Quests des Dungeons aus dem Kompendium sind dabei.",
        },
    },
    {
        version = "1.1.31.0",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFFMehr über Spieler im Tooltip|r: Halte die Maus kurz auf einem Spieler in deiner Nähe, dann stehen dort seine Gegenstandsstufe und sein Talentbaum mit der Verteilung der Punkte. Auf Stufe 60 auch, wie viele Plätze keine Verzauberung tragen.",
            "|cff7C6CFFWann etwas dort steht|r: Das Spiel gibt diese Angaben nur aus der Nähe und außerhalb des Kampfes her, nicht für Gegner. Ist jemand zu weit weg, steht das da. Wen du schon angesehen hast, den zeigt der Tooltip danach auch aus der Ferne.",
            "|cff7C6CFFEinzeln abschaltbar|r: Einstellungen → Tooltip & Fenster, Abschnitt „Spieler im Tooltip“. Es geht auch ohne die Oberfläche von WeintCodex.",
        },
    },
    {
        version = "1.1.30.3",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFFGruppenbuffs von allen|r: Der feste Platz im Gruppenrahmen zeigt Arkane Intelligenz und Brillanz jetzt auch, wenn ein anderer Magier sie gewirkt hat – mit Restzeit. Ebenso Seelenstärke, Göttlicher Willen, Schattenschutz und Mal der Wildnis samt Gruppenfassung. Segen und Heilung über Zeit bleiben deine eigenen.",
        },
    },
    {
        version = "1.1.30.2",
        date    = "23.12.2026",
        notes   = {
            "|cff7C6CFFArkane Brillanz im Gruppenrahmen|r: Sie erscheint jetzt mit Restzeit am selben Platz wie Arkane Intelligenz. Ebenso Gebet der Seelenstärke, der Willenskraft und des Schattenschutzes, Gabe der Wildnis und die Großen Segen.",
            "|cff7C6CFFBuffzeiten stimmen|r: Arkane Intelligenz, Machtwort: Seelenstärke und Mal der Wildnis zählen 60 statt 30 Minuten herunter. Bisher konnten sie im Kampf zu früh als abgelaufen gelten.",
        },
    },
    {
        version = "1.1.30.1",
        date    = "22.12.2026",
        notes   = {
            "|cff7C6CFFRestzeit der Buffs im Gruppenrahmen|r: Auf jedem Buff steht jetzt klein, wie lange er noch läuft – etwa „24m“ auf Arkaner Intelligenz, auch im Kampf. Abschalten unter Gruppenrahmen → „Restzeit auf Buffs“.",
            "|cff7C6CFFBuffs mit Restzeit im Tooltip|r: Maus über einen Gruppenrahmen zeigt unter dem Spieler seine Buffs mit Namen und Restzeit. Der bisherige Tooltip am einzelnen Symbol erschien nicht. Im Kampf nennt das Spiel die Zeiten nur auf dem Symbol.",
        },
    },
    {
        version = "1.1.30.0",
        date    = "22.12.2026",
        notes   = {
            "|cff7C6CFFDie Dungeonkarte öffnet dort, wo du bist|r: Stehst du in Stratholme im Dienstboteneingang, zeigt sie diese Seite, und die Bossliste beginnt mit ihren Bossen. Ein grüner Punkt markiert deine Ebene, und die Karte geht mit, wenn du sie wechselst. In Dungeons, in denen das Spiel die Ebene nicht verrät, zählt der zuletzt besiegte Boss.",
            "|cff7C6CFFDie Leisten der Bosskämpfe laufen den ganzen Kampf durch|r: Bei Bossen ohne laufende Leiste blieb die Anzeige stehen – mit dem letzten Zeichen des vorigen Bosses, und Warnungen bei wenig Leben fielen aus.",
            "|cff7C6CFFFür viel mehr Bosse gibt es wiederkehrende Leisten|r: Alle 288 Bosse sind neu durchgesehen, bei 211 läuft jetzt mindestens eine Fähigkeit weiter, vorher bei 143. Schwankt der Abstand stark, steht nach der frühesten Zeit „jederzeit“ da.",
            "|cff7C6CFFSelbst gemessene Bosse hören nicht mehr mitten im Kampf auf|r: Dauert ein Kampf länger als der gemerkte, übernehmen die Zeiten aus anderen Kämpfen.",
            "|cff7C6CFFEhrlicher Hinweis neben der Zeitleiste|r: Hat ein Boss keine festen Zeiten, steht das jetzt da.",
            "|cff7C6CFFLesbarer Kopf der Dungeonkarte|r: Die gewählte Ebene ist nicht mehr verwaschen, der Name des Dungeons liegt frei, und Bossnamen haben in der Liste mehr Platz.",
        },
    },
    {
        version = "1.1.29.1",
        date    = "22.12.2026",
        notes   = {
            "|cff7C6CFFWeniger „Vom Spiel blockiert“ rund um die Weltkarte|r: Die Karte aus dem Codex heraus zu öffnen – auf der Dungeonseite, bei den Schlachtzügen und über die kleine Karte – löst die Meldungen im Kampf nicht mehr aus.",
            "|cff7C6CFFRuhiger Kampfbeginn im Dungeon|r: Hat das Spiel die Karte vorher schon als verändert markiert, wartet WeintCodex mit dem Aufräumen der Standortsuche bis nach dem Kampf.",
        },
    },
    {
        version = "1.1.29.0",
        date    = "22.12.2026",
        notes   = {
            "|cff7C6CFFDungeonkarte neu gestaltet|r: Rechts stehen alle Bosse des Dungeons, unten die Karte des gewählten Bosses mit Bild, Tipp, Fähigkeiten und Beute. Klick auf einen Boss wechselt auf seine Ebene und zeigt ihn. Punkte liegen nie mehr übereinander, und beides lässt sich einklappen.",
            "|cff7C6CFFEingang, Treppen und besiegte Bosse auf der Karte|r: Du siehst, wo du hereinkommst und welche Treppe wohin führt – ein Klick darauf wechselt die Ebene. Bosse, die in diesem Lauf schon liegen, tragen einen Haken.",
            "|cff7C6CFF„Dein Stand“ auf Dungeon- und Schlachtzugseite|r: offene und erledigte Quests, die Erfahrung daraus, was von deiner Wunschliste hier fällt, wen du schon besiegt hast und welche Rolle deine Klasse spielen kann. Vorher stand dort in jedem Dungeon dasselbe.",
            "|cff7C6CFFDie Karte gleich auf der Seite|r: Der Reiter „Karte“ und die Schlachtzüge zeigen die Karte mit allen Bossen direkt im Codex, mit Ebenen zum Umschalten. Klick auf einen Boss öffnet ihn, Klick auf die Karte die große.",
            "|cff7C6CFFWer in der Gruppe dieselbe Quest hat|r, steht jetzt an der Dungeonquest und im Tooltip der Dungeonkarte.",
            "|cff7C6CFFBosskarten zeigen mehr|r: Die Bilder sind heller, ein Haken zeigt besiegte Bosse, ein blaues Zeichen eine offene Quest – und bei genug Platz stehen Stufe, Fähigkeiten und Beute darunter.",
            "|cff7C6CFFDer Bosstipp geht jetzt viel öfter schon beim Anvisieren auf|r: WeintCodex erkennt Bosse im Dungeon auch an Stufe und Art und sucht weiter, bis du bei ihnen stehst – auch in den neuen Dungeons. Beim Kampfbeginn kommt er auch, wenn die Bosskämpfe ausgeschaltet sind. Ist zu einem Boss noch nichts gesammelt, sagt das Fenster das.",
            "|cff7C6CFFDer Hinweis auf einen neuen Sim kommt jetzt auch bei ein oder zwei neuen Teilen|r, sobald du sie eine halbe Stunde trägst – vorher erst ab drei. Er nennt die Plätze, erscheint höchstens einmal am Tag und steht zusätzlich auf der Startseite. Vertauschte Ringe und die Angel zählen nicht. Die Companion erfährt davon ab Fassung 1.7.0 auch ohne Knopfdruck.",
            "|cff7C6CFFEndgame übersichtlicher|r: Links nach Themen gruppiert statt einer langen Liste. Der Fahrplan zeigt oben den nächsten Lauf mit Bild und Gründen, darunter die Woche und die Meilensteine mit Balken – auf einen Blick. Tier 0 ist nach Dungeon sortiert, Offenes steht zuerst, Erledigtes ist eingeklappt.",
            "|cff7C6CFFDein Standort auch in den neuen Dungeons|r: Der Lageplan kann dich dort jetzt anzeigen.",
            "|cff7C6CFFAufgeräumt|r: Zahlen im Kopf der Schlachtzüge und die Kosten beim Lehrer überdecken sich nicht mehr, der Text in der Suche bricht nicht mehr um.",
        },
    },
    {
        version = "1.1.28.0",
        date    = "22.12.2026",
        notes   = {
            "|cff7C6CFFDungeonkarte zeigt, wo deine Quests hinwollen|r: Bosse, die eine Quest aus deinem Log noch brauchen – als Ziel oder weil sie den Gegenstand fallen lassen –, tragen einen blauen Ring mit Marke; Quests dieses Dungeons, die du noch annehmen kannst, eine graue. Maus darauf: welche Quest, was genau und dein Fortschritt. Oben links listet die Karte alle deine Quests dieses Dungeons mit ihrem Ort – ein Klick springt auf die richtige Ebene und lässt die Stelle aufleuchten. Gegner, die keine Bosse sind, haben keinen bekannten Ort; das steht dann auch so da.",
            "|cff7C6CFFWo du Questgegenstände einsammelst|r: Nennt das Spiel für eine Quest ein Gebiet im Dungeon, zeigt die Karte es als blauen Ring auf der richtigen Ebene. Und für jede Quest steht dabei, wovon der Gegenstand kommt – aus welcher Truhe, von welchen Gegnern, was du benutzen musst. Einen geratenen Ort gibt es nicht: Wo niemand die Stelle kennt, steht „Ort unbekannt“.",
            "|cff7C6CFFKeine Questverfolgung im Dungeon|r: Beim Betreten eines Dungeons oder Schlachtzugs schaltet WeintCodex die Questverfolgung aus – deine Quests bleiben in der Liste rechts. Wählst du drinnen eine Quest an, kommt ein deutlicher Hinweis: Solange eine Quest verfolgt wird, ist dein Standort auf der Dungeonkarte ggf. fehlerhaft. Nach dem Dungeon wählst du die Quest wieder selbst an. Abschaltbar unter Einstellungen → Karte.",
            "|cff7C6CFFProcs deiner Klasse am Charakter|r: Liegt ein Proc an, der deine nächste Fähigkeit sofort, billiger oder stärker macht oder erst freischaltet – etwa der, mit dem der nächste Schattenblitz ohne Zauberzeit kommt –, steht sein Symbol groß und leuchtend über deiner Figur, mit Restzeit und Stapeln. Für alle Klassen, auch im Kampf: Das Spiel füllt die Symbole selbst. Ohne das passende Talent bleibt die Stelle leer. Größe und Schalter unter Einstellungen → Hinweise & Warnungen, verschieben im Gestaltungsmodus.",
        },
    },
    {
        version = "1.1.27.1",
        date    = "21.12.2026",
        notes   = {
            "|cff7C6CFFKeine falsche Fehlermeldung mehr am Chat|r: Liegt ein Menü des Spiels über den Knöpfen oben rechts im Chat – etwa das, das ein Chat-Knopf gerade selbst geöffnet hat –, gehört der Klick dem Menü. WeintCodex meldet das nicht mehr als Fehler.",
        },
    },
    {
        version = "1.1.27.0",
        date    = "21.12.2026",
        notes   = {
            "|cff7C6CFFReals im Endgame|r: Ein neuer Reiter „Reals (täglich)“ zeigt je Dungeon, welche Bosse dir heute noch einen Real werfen – für jeden Charakter, bis zum täglichen Neustart. Dazu, wie viele du hast und was Pix Xizzix in Beutebucht dafür anbietet; sprichst du einmal mit ihm, gelten seine Preise.",
            "|cff7C6CFFFrische Daten|r: Beute, Dropchancen, Raidbeute je Boss, Berufe, Quests und Karten auf dem neuesten Stand der Spieler-Sammlungen. Einige Kochrezepte ohne bekannte Herkunft fallen weg.",
        },
    },
    {
        version = "1.1.26.0",
        date    = "19.12.2026",
        notes   = {
            "|cff7C6CFFProfile je Charakter funktionieren wieder|r: Auf Konten mit Charakteren auf mehreren Realms entstanden beim Anlegen Profile wie „Profil 2“, die sich nicht auswählen ließen. Jetzt gehört ein neues Profil sofort dem Charakter, und lässt sich der Charakter einmal gar nicht erkennen, sagt WeintCodex das im Chat.",
            "|cff7C6CFFEigene Namen für Profile|r: „Als Kopie anlegen“ und „Neues Profil frisch“ fragen nach einem Namen. Unter „Profil umbenennen“ bekommt jedes eigene Profil einen neuen Namen – nicht nur das gerade gewählte.",
        },
    },
    {
        version = "1.1.25.0",
        date    = "18.12.2026",
        notes   = {
            "|cff7C6CFFBeute der Barrow Deeps je Boss|r: Was bisher unter „Boss noch unbekannt“ stand, steht jetzt fast vollständig beim richtigen Boss – Del'lynar Songwood, Ravus and Darlissa, Sonya Darkhallow und der optionale Umbrinoth haben ihre Listen. In Hyjal ist nur noch ein Teil ohne Boss.",
            "|cff7C6CFFBosskämpfe genauer|r: Neue gemessene Zeiten für Bandalar und Old Gloomlurker, nachgezogene Zeiten für Elder Tangleclaw, Ravus and Darlissa, Umbrinoth und Ancient of Decay. Umbrinoth hat seine Fähigkeit „Cave In“ in der Liste, Sonya „Assimilate“, und Umbrinoth steht auf der Raidkarte.",
            "|cff7C6CFFFrische Daten|r: Dropchancen der Dungeons, Quests, Berufsrezepte und ihre Herkunft auf dem neuesten Stand der Spieler-Sammlungen.",
        },
    },
    {
        version = "1.1.24.0",
        date    = "18.12.2026",
        notes   = {
            "|cff7C6CFFCodex sagt dir, wann ein neuer Sim fällig ist|r: Hast du seit deinem letzten Sim mehrere Teile gewechselt, neue Talente gelernt, beim Jäger ein anderes Tier dabei, oder rechnet die Companion inzwischen mit einer neueren wowsims-Fassung, öffnet sich ein kleines Fenster mit den Gründen. Höchstens einmal je Sitzung und nie im Kampf. Nur „lange her“ ist kein Grund – ein alter Sim mit derselben Ausrüstung stimmt noch.",
            "|cff7C6CFFEin Knopf legt alles für die Companion bereit|r: „Bereitlegen & neu laden“ schreibt Ausrüstung, Talente und Taschen und lädt die Oberfläche neu, damit die Datei sofort aktuell ist. Die Companion bemerkt die neue Anfrage dann von selbst. Von Hand jederzeit mit /wc sim bereit; abschalten mit „Nicht mehr anzeigen“ oder in den Einstellungen.",
            "|cff7C6CFFMehrere Sims je Charakter, passend zur Skillung|r: In der Companion lassen sich Sims jetzt benennen, etwa „Schutz“ und „Furor“. WeintCodex nimmt im Tooltip von selbst den Sim, der zu deinen gerade gelernten Talenten passt – umskillen genügt, umschalten musst du nichts. Die erste Zeile im Tooltip nennt, welcher gilt. Passt keiner, gilt der Standard aus der Companion, und das Hinweisfenster sagt, dass für diese Skillung noch ein Sim fehlt.",
        },
    },
    {
        version = "1.1.23.0",
        date    = "17.12.2026",
        notes   = {
            "|cff7C6CFFDer Sim rechnet beim Jäger mit deinem Tier|r: Die Sim-Anfrage nennt jetzt die Art deines Tieres, deine Munition und deinen Köcher, so wie das Spiel sie kennt. Die Companion rechnet damit, statt mit dem Tier der Vorlage – wer mit Tier spielt, wurde bisher ohne gerechnet und kam deutlich zu niedrig heraus. Ältere Ergebnisse eines Jägers gelten deshalb einmal als veraltet.",
        },
    },
    {
        version = "1.1.22.0",
        date    = "17.12.2026",
        notes   = {
            "|cff7C6CFFDie Companion zeigt deinen Charakter mit deutschen Namen|r: Wer einen Sim anfordert, gibt jetzt auch Name, Qualität, Stufe und Verzauberung jedes angelegten Teils mit, so wie das Spiel sie nennt. In der Charakteransicht der Companion stehen dann die Namen aus deinem Spiel statt der englischen.",
            "|cff7C6CFFDie Talente in der Companion heißen wie im Spiel|r: Mit der Sim-Anfrage gehen auch Name und Beschreibung jedes Talents deiner Klasse mit. In der Companion kannst du damit deine Talentbäume ansehen, Punkte umverteilen und mit den neuen Talenten simmen – auf Deutsch statt auf Englisch.",
        },
    },
    {
        version = "1.1.21.0",
        date    = "17.12.2026",
        notes   = {
            "|cff7C6CFFJeder Berufslehrer steht jetzt auf der Weltkarte|r: ein Buch mit dem Symbol des Berufs, Maus darauf nennt Beruf und Namen; liegen mehrere beieinander, stehen alle im Tooltip. Ab Werk an, auch ohne die Stadt-Symbole – abschalten an der Karte (Knopf oben rechts) oder unter Komfort → Karte.",
            "|cff7C6CFFZehn Lehrer mehr auf der Berufsseite|r: neue Lehrer von Forever, die bisher fehlten – unter anderem für Kräuterkunde, Kürschnerei, Schneiderei, Lederverarbeitung und Ingenieurskunst. Bei ihnen steht „Rang unbekannt“, solange niemand weiß, bis wohin sie lehren; „Karte“ zeigt, wo sie stehen.",
        },
    },
    {
        version = "1.1.20.1",
        date    = "16.12.2026",
        notes   = {
            "|cff7C6CFF„Die Nachricht von … ist möglicherweise anstößig“|r kommt bei Freunden und deiner Gilde nicht mehr. Das ist nicht der Schimpfwortfilter, sondern eine eigene Einstellung des Spiels, für die es in Forever keine Auswahl im Menü gibt. Einstellen unter Komfort → Bequem → Erweitert: nur Freunde, Freunde und Gilde, niemand – oder wie im Spiel. Gilt für neue Nachrichten.",
        },
    },
    {
        version = "1.1.20.0",
        date    = "16.12.2026",
        notes   = {
            "|cff7C6CFFSchlachtzug in zwei Reihen|r: im Schlachtfeld und im 40er-Schlachtzug stehen jetzt vier Gruppen nebeneinander und die anderen vier darunter, statt acht in einer langen Reihe. Wie viele Gruppen je Reihe, stellst du unter Gruppenrahmen → Schlachtzug ein („Umbruch nach … Gruppen“, 8 = wie bisher).",
            "|cff7C6CFFDie Lebensanzeige passt wieder in den Rahmen|r: statt „10…“ steht dort wieder „100%“.",
            "|cff7C6CFFDie Gegnerliste im Schlachtfeld ist lesbar|r: die Namen lagen unter den farbigen Balken. Oben steht jetzt „Gegnerisches Team“ und was ein Klick tut, und die Liste liegt nicht mehr auf der Questliste, sondern links daneben. Abschalten unter Komfort → PvP.",
        },
    },
    {
        version = "1.1.19.0",
        date    = "16.12.2026",
        notes   = {
            "|cff7C6CFFQuests auf der Dungeonkarte|r: in vielen Dungeons zeigt die Karte jetzt, wo eine Quest beginnt, wo du sie abgibst und wo du etwas tun musst – gelbes ! für eine neue Quest, gelbes ? zum Abgeben, ein blauer Punkt, wo du für eine Quest im Log etwas benutzen musst. Grau heißt: noch nicht fertig oder Stufe zu niedrig, blass: erledigt. Den Stand sagt dein Spiel, Quests der anderen Fraktion stehen nicht da. Maus darauf zeigt die Quests, Rechtsklick öffnet den Dungeon im Codex. Abschalten unter Dungeonkarten → Feineinstellungen.",
        },
    },
    {
        version = "1.1.18.1",
        date    = "16.12.2026",
        notes   = {
            "|cff7C6CFFFlüstern im Messenger, auch im Kampf|r: Rechtsklick auf einen Spieler – im Ziel, in der Gruppe, bei Freunden oder in der Gilde – zeigt den neuen Eintrag „Im Messenger flüstern“. Das Fenster geht auf, auch mitten im Kampf, und du schreibst gleich darin. Auch der Eintrag „Flüstern“ des Spiels öffnet den Messenger jetzt im Kampf; geschrieben wird dort aber in der Chatzeile des Spiels.",
            "|cff7C6CFF„Antworten“ (R) im Kampf geht wieder|r: WeintCodex öffnet die Chatzeile des Spiels nie mehr selbst – genau das ließ R im Kampf bis zum Neuladen scheitern. Was nicht gesendet werden kann, bleibt im Messenger stehen. In Instanzen und im Kampf steht Geflüstertes immer auch im Chat, und R gehört dort ganz dem Spiel.",
            "|cff7C6CFFSperrt das Spiel das Senden im Kampf|r, bleibt dein Text im Feld, und „Direkt aus dem Fenster senden“ bleibt an – nach dem Kampf mit Enter senden.",
            "|cff7C6CFFRechtsklick in den Chat schreibt an die Gilde|r ist ab Werk aus: auch das öffnete die Chatzeile aus WeintCodex heraus. Wer es will, schaltet es unter Chat wieder ein.",
        },
    },
    {
        version = "1.1.18.0",
        date    = "16.12.2026",
        notes   = {
            "|cff7C6CFFNeu: Sim mit der Companion|r – auf Stufe 60 legt WeintCodex deine angelegte Ausrüstung und Talente für die Companion bereit (ab Werk aus; WeintCodex fragt beim zweiten Einloggen auf 60, sobald deine Companion rechnen kann). Die Companion rechnet daraus mit wowsims, was dir jeder Wert bringt. Nach einem /reload steht im Tooltip jedes Gegenstands, ob er besser ist als dein angelegter – mit Unsicherheit, und „kein messbarer Unterschied“, wo der Sim es nicht sagen kann. Tanks sehen Bedrohung und Überleben getrennt. Effekte und Setboni bewertet der Sim nicht; das steht dabei.",
            "|cff7C6CFFNeuer Sim empfohlen|r: hast du drei Teile gewechselt oder neue Talente, sagt WeintCodex es einmal im Chat und verweist auf die Companion. Stand mit /wc sim, Schalter unter Einstellungen → Zugriff & Daten. Die Daten bleiben auf deinem Rechner.",
            "|cff7C6CFFAusrüstung im Auktionshaus|r: unten am Auktionshaus neben „Auktionen“ steht der neue Reiter „Ausrüstung“ – dein Charakter mit allen Plätzen. Klick auf einen Platz zeigt, was im Auktionshaus dort besser wäre, mit Preis; je Platz legst du fest, wie viel Gold du höchstens ausgeben willst. Ein Klick auf ein Angebot sucht es unter „Kaufen“. Der Tooltip sagt, womit er vergleicht („Besser als Stolperläufer-Latzhose“), was dafür und was dagegen spricht und welche Werte für deinen Schaden gar nicht zählen (z. B. Willenskraft beim Jäger). Schmuck und Waffen mit Effekten, die kein Statgewicht bewerten kann, misst die Companion beim nächsten Sim gleich mit; danach steht im Tooltip „Im Sim gemessen: +1,1 % Schaden“. Gemessen wird nur für Schadensklassen.",
            "|cff7C6CFFUmbrinoth in den Barrow Deeps|r: der optionale Boss steht jetzt im Kompendium – die Seite zählt „8 + 1 optional“, statt ihm einen erfundenen Platz in der Reihenfolge zu geben. Für ihn und für Ravus and Darlissa sagen die Bosskämpfe die ersten Fähigkeiten voraus; Del'lynar Songwood, Ravus and Darlissa und Sonya Darkhallow haben jetzt eine Fähigkeitenliste.",
        },
    },
    {
        version = "1.1.17.0",
        date    = "15.12.2026",
        notes   = {
            "|cff7C6CFFBosskämpfe in Barrow Deeps mit besseren Vorhersagen|r: Amethrax folgt jetzt seinem festen Ablauf – Geode Pulse, Crystal Breaker, Attunement, Expulsion und Unstable Amethyst kommen zur richtigen Zeit, auch nach Minuten. Elder Tangleclaw sagt die nächsten Totems voraus, bei Khalith stehen Fixate, Dreadful Pierce und Ruinous Blight auf den neu gemessenen Zeiten.",
            "|cff7C6CFFMerciless Flood am Well of Sorrow ehrlich angesagt|r: die Flut hat keinen festen Takt – statt genauer Zeitpunkte zeigt die Leiste jetzt das Fenster, in dem sie kommen kann.",
            "|cff7C6CFFBeute am Mount Hyjal genauer zugeordnet|r: viele Gegenstände, die bisher unter „Boss noch unbekannt“ standen, hängen jetzt am richtigen Boss. Auch einige Beute in Scholomance, Burg Schattenfang, Uldaman und Zul'Farrak steht jetzt beim Boss statt unter „Sonstige“.",
            "|cff7C6CFFNeu: Gold pro Stunde|r – ein kleines Feld zeigt, wie viel Gold und Beute du je Stunde erbeutest; ein Klick darauf listet alles aus dieser Sitzung mit Start/Stopp und Zurücksetzen. Ab Werk aus – einschalten unter Komfort → Helfer. Gegenstände ohne bekannten Preis zählen nicht als 0, sie stehen extra da.",
            "|cff7C6CFFPvP-Beute von Forever im Beutebuch|r: unter PvP stehen jetzt auch die Klassensets, Rüstung, Waffen und Reittiere von Forever sowie die Rufbelohnungen der Darkspear Islands – bisher fehlten sie, nur die Classic-Tafeln waren da.",
            "|cff7C6CFFQuests, Rezeptquellen und Reagenzien auf neuem Stand|r: 23 Quests, die bisher nur eine Fraktion sah, gelten jetzt für beide (u. a. am Hyjal, „Erkaufte Freundschaft: Gelkis“, „Großer Freund der Bibliothek“), Rexxar steht am richtigen Ort, dazu neue Rezeptquellen und die Mengen vieler Alchemie-Rezepte.",
        },
    },
    {
        version = "1.1.16.3",
        date    = "15.12.2026",
        notes   = {
            "|cff7C6CFFDornen und Feuerschild – jetzt auch, wenn der Wichtel erst im Kampf zaubert|r: im Kampf kann WeintCodex einen Buff, den ein anderer wirkt, nicht sehen. „Dornen fehlt“ erscheint deshalb nur noch außerhalb des Kampfes – dort zählt Feuerschild sicher mit.",
            "|cff7C6CFFKein „Invalid escape code“ mehr beim Senden im Chat|r: rettet WeintCodex einen Link in die Chatzeile, dann nur noch einen, den das Spiel auch senden kann.",
        },
    },
    {
        version = "1.1.16.2",
        date    = "15.12.2026",
        notes   = {
            "|cff7C6CFFAutorennen mit glatter Straße|r: Ränder, Randlinien und Mittelstreifen sind jetzt gerade bzw. sauber gebogen statt treppig, auch in Kurven. Die Mittelstreifen folgen der Kurve und werden zu dir hin breiter. Das Gras ist grün bis zum Horizont und sieht nicht mehr wie Wasser aus.",
            "|cff7C6CFFDie Taste „Antworten“ (R) bricht nicht mehr mit einem Fehler ab|r: nach Flüstern im Kampf konnte das Antworten später scheitern. „Nur im Fenster“ ruht dafür im Kampf – Geflüstertes steht dort auch im Chat, das Fenster bekommt es weiterhin.",
            "|cff7C6CFFDer Flüster-Messenger zählt die Zeit von selbst weiter|r: in der Liste stand bei offenem Fenster bis zum nächsten Klick „jetzt“ – jetzt wird daraus nach und nach „4 Min.“, „10 Min.“ usw.",
        },
    },
    {
        version = "1.1.16.1",
        date    = "14.12.2026",
        notes   = {
            "|cff7C6CFFBerufslinks aus der Gilde öffnen das Rezeptbuch|r: klickst du auf den verlinkten Beruf eines Gildenmitglieds, das seine Rezepte teilt, geht in WeintCodex sein Rezeptbuch auf – mit Suche. Bisher kam nur die Meldung, der Spieler sei unbekannt, weil Forever den Namen mit Nachnamen nennt.",
        },
    },
    {
        version = "1.1.16.0",
        date    = "14.12.2026",
        notes   = {
            "|cff7C6CFFNeues Flugspiel: Solitär|r – die Patience mit sieben Reihen. Ein Klick legt eine Karte auf den passenden Platz, ein Klick auf den Stapel zieht. Sind alle Karten offen, legt sich der Rest selbst ab; „Tipp“ zeigt einen möglichen Zug.",
            "|cff7C6CFFDas Autorennen ist ruhig fürs Auge|r: die Straße blinkt nicht mehr hell-dunkel. Die Fahrt zeigen jetzt Mittelstreifen und Leitpfosten, die stetig näherkommen. Dazu Himmel mit Sonne, Berge, gezeichnete Wagen und oben eine Anzeige mit Leben, Tempo und Strecke. Neu sind ein Schild, der einen Unfall abfängt, Münzserien bis x5 und alle 900 m eine Etappe mit Bonus.",
            "|cff7C6CFFMahjong in Stufen|r: Pyramide, Brücke, Festung – jede Stufe mehr Steine. Vier Farben mit eigenem Zeichen, eine Serie für schnelle Paare und ein Knopf „Tipp“.",
            "|cff7C6CFFHühnerjagd mit Landschaft|r: Himmel, Sonne, Berge und ziehende Wolken, ein Fadenkreuz an der Maus, Federn beim Treffer. Acht Treffer in Serie lösen den Rausch aus: sechs Sekunden doppelte Punkte.",
            "|cff7C6CFFPaare: jeder Tisch größer|r – 4 × 4, 5 × 4, dann 6 × 5. Die Karten drehen sich sichtbar um, gefundene Paare sind golden gerahmt, und ein Tisch ohne Fehlgriff bringt einen Bonus.",
            "|cff7C6CFFRunenfolge auf Steintafeln|r mit leuchtenden Runenzeichen; in der Mitte steht die Länge der Folge. Nach einem Fehler kommt die Folge noch einmal, erst der zweite beginnt neu – und lange Folgen spielen schneller.",
            "|cff7C6CFFDie Spielauswahl zeigt alle sieben Spiele|r in zwei Reihen, und jedes Brett liegt mit Schatten und feinem Rand im Fenster.",
            "|cff7C6CFFBarrow Deeps als gezeichnete Karte|r: die drei Bereiche des Schlachtzugs – die Höhlen, „Vor'danaar Prison“ und „The Shadow Expanse“ – gibt es jetzt als Zeichnung von Santiago Reyes, jeder Boss auf seiner Ebene. Blätterst du weiter, kommt wie bisher das Gelände aus den Kartenbildern des Spiels, mit allen acht Bossen.",
            "|cff7C6CFFMehr Fähigkeiten der Raidbosse|r: auf der Seite „Bosse“ stehen bei dreizehn Kämpfen in Hyjal Summit, Barrow Deeps und Onyxias Hort weitere Fähigkeiten, die du mit Ton, Warnung oder Herunterzählen belegen kannst – am meisten neu bei Kathris und Elder Minderel.",
            "|cff7C6CFFKhalith kündigt sich an|r: für zwei seiner Fähigkeiten sagt die Bossvorhersage jetzt die Zeit voraus, nicht erst nach einer eigenen Messung.",
            "|cff7C6CFFRezepte mit weniger Material|r: rund 190 Rezepte zeigen die Mengen, die Forever mit einem Hotfix gesenkt hat.",
        },
    },
    {
        version = "1.1.15.0",
        date    = "14.12.2026",
        notes   = {
            "|cff7C6CFFSondersteine bei den Juwelen|r: vier in einer Reihe ergeben einen Blitzstein, der seine Reihe oder Spalte räumt; eine L- oder T-Form einen Sprengstein, der alles um sich herum räumt; fünf in einer Reihe ein Prisma, das mit einem Stein getauscht dessen ganze Farbe vom Brett holt. Wird ein Sonderstein mit abgeräumt, zündet er – Ketten inklusive.",
            "|cff7C6CFFZwei Sondersteine miteinander tauschen|r: Kreuzblitz, Feuerkreuz, Großsprengung, Blitzgewitter, Sprengregen – und zwei Prismen räumen das ganze Brett. Lange Ketten bringen ein „Stark!“, „Großartig!“ oder „Unglaublich!“.",
            "|cff7C6CFFSchlussbonus beim Landen|r: jeder Sonderstein, der noch auf dem Brett liegt, zählt am Ende extra – das Ergebnis nennt den Bonus.",
            "|cff7C6CFFLange Tipps passen ins Fenster|r: der Hinweis unter dem Spiel bricht jetzt um, statt über den Rand zu laufen.",
        },
    },
    {
        version = "1.1.14.2",
        date    = "14.12.2026",
        notes   = {
            "|cff7C6CFFJuwelen bleiben nie mehr hängen|r: blieb eine Animation stehen, nahm das Brett keinen Klick mehr an. Jetzt gibt das Spiel das Brett von selbst wieder frei – und wenn wirklich nichts mehr geht, steht da, dass du neu starten kannst, mit einem Knopf dafür. Einen möglichen Zug gibt es immer.",
            "|cff7C6CFFTipp, wenn du nicht weiterweißt|r: nach acht Sekunden ohne Zug leuchten bei den Juwelen zwei Steine, die du tauschen kannst, und unten steht, wie das Spiel geht.",
            "|cff7C6CFFBestenliste mit Strecke und Flugdauer|r: unter jedem Namen steht, auf welcher Strecke die Punkte geholt wurden und wie lange der Flug dauerte – soweit bekannt.",
            "|cff7C6CFFWelches Flugspiel ist am beliebtesten?|r: der neue Reiter „Beliebt“ in der Bestenliste zählt die gespielten Runden je Spiel, deine und die der Gilde, mit Balken und der Zahl der Spieler.",
        },
    },
    {
        version = "1.1.14.1",
        date    = "13.12.2026",
        notes   = {
            "|cff7C6CFFFlugspiele mit neuer Auswahl|r: größere Karten mit feinem Rand, das Bild leuchtet, und unten auf jeder Karte steht dein Bestwert – oder „noch nicht gespielt“. Unter der Maus hebt sich die Karte im Akzent, beim Öffnen erscheinen die Spiele nacheinander. Die Knöpfe stehen jetzt in einer Fußzeile statt verstreut im Fenster.",
        },
    },
    {
        version = "1.1.14.0",
        date    = "13.12.2026",
        notes   = {
            "|cff7C6CFFDie Flugzeit fliegt mit|r: der Balken läuft flüssig statt in kleinen Sprüngen, vorn leuchtet ein Kopf, ein Lichtstreif zieht von links nach rechts über die geflogene Strecke, erreichte Halte blitzen kurz auf, und die Anzeige gleitet beim Abheben herein. Kurz vor der Landung wird die Zeit golden. Ist die Flugzeit einer Strecke noch unbekannt, wandert nur ein Licht über die leere Bahn – geraten wird weiterhin nichts.",
            "|cff7C6CFFRuhigere Gruppenrahmen|r: die große Restzeit auf einem HoT-Feld (etwa „58 m“ über Arkaner Intelligenz) ist ab Werk weg – fahr mit der Maus über das Symbol, dann steht die Restzeit im Tooltip. Was ein HoT-Feld zeigt, steht nicht mehr zusätzlich in der Buffreihe. Wer die Zahl will, schaltet sie bei den HoT-Feldern wieder ein; sie ist dann so klein wie das Symbol.",
        },
    },
    {
        version = "1.1.13.0",
        date    = "13.12.2026",
        notes   = {
            "|cff7C6CFFBosskämpfe: die Vorhersage bleibt dran|r: Fähigkeiten, die zu einem festen Zeitpunkt kommen, hörten nach der ersten Leiste auf – danach kam nichts mehr, wenn das Spiel den Zauber nicht beim Namen nannte. Jetzt steht so eine Fähigkeit kurz auf „jetzt“, und die nächste Leiste folgt.",
            "|cff7C6CFFNeue Daten von Spielern|r: Quests mit Gebern und Zielen, Herkunft der Rezepte, Beute aus Barrow Deeps und Onyxias Hort, zwei weitere Fähigkeiten von Onyxia und die Bosspunkte auf der Karte von Hyjal Summit sind auf dem neuesten Stand.",
            "|cff7C6CFFBosszeiten neu gemessen|r: die Zeiten der Bossfähigkeiten in Dungeons und Raids kommen jetzt aus bis zu 30 echten Kämpfen je Boss. Manche Zeiten beruhten bisher auf einem einzigen, vielfach hochgeladenen Kampf und wirkten genauer, als sie sind – die Fenster sind jetzt ehrlicher, und Bosse wie Minloth haben ihre Zeiten wieder.",
            "|cff7C6CFFKeine Mahnung mehr zur Interaktionstaste|r: das Glitzern an Kräutern und Erzen und das Angeln mit einer Taste ließen das Spiel ständig daran erinnern, der Interaktionstaste eine Taste zuzuweisen. Dieser Hinweis schließt sich jetzt sofort – alle anderen Hinweise des Spiels bleiben.",
            "|cff7C6CFFHyjal Summit als gezeichnete Karte|r: alle vier Bereiche des Schlachtzugs gibt es jetzt auch als Zeichnung von Santiago Reyes, mit den Bossen darauf – wie bei den neuen Dungeons. Blätterst du weiter, kommt wie bisher das Gelände aus den Kartenbildern des Spiels.",
        },
    },
    {
        version = "1.1.12.2",
        date    = "12.12.2026",
        notes   = {
            "|cff7C6CFFBattle.net-Gespräche nach dem Neuladen weiterführen|r: Antwortest du auf ein Gespräch von vor dem Neuladen, sucht Codex deinen Freund in der Battle.net-Freundesliste – du musst nicht mehr warten, bis er wieder schreibt.",
        },
    },
    {
        version = "1.1.12.1",
        date    = "12.12.2026",
        notes   = {
            "|cff7C6CFFBattle.net-Freunden antworten geht wieder|r: Wer dir über Battle.net flüsterte, bekam deine Antwort über die Chatzeile nicht – stattdessen kam „'6' kann nicht angeflüstert werden“. Die Chatzeile zielt jetzt auf den Namen deines Freundes.",
            "|cff7C6CFFKein Flüstern geht mehr verloren|r: Ist das Flüsterfenster einmal nicht zu sehen, steht die Nachricht trotzdem im Chat – und du kannst es mit einem Klick melden.",
        },
    },
    {
        version = "1.1.12.0",
        date    = "12.12.2026",
        notes   = {
            "|cff7C6CFFQuests annehmen und abgeben mit einem Klick|r: Im Gesprächsfenster tut der Knopf sofort, was draufsteht – auch während der Text noch einläuft und schon auf dem ersten Abschnitt. Weiterlesen geht wie gewohnt mit einem Klick in den Text oder der Leertaste.",
            "|cff7C6CFFRestzeit der Buffs an den Gruppenrahmen|r: Fahr mit der Maus über ein Buff- oder Debuff-Symbol im Gruppenrahmen – ein kleiner Tooltip zeigt Name und Restzeit. Klicks und Mouseover-Makros wirken weiter auf den Spieler.",
            "|cff7C6CFFSchon erledigt?|r: Klick auf eine Quest, die jemand in Gilde oder Gruppe gepostet hat – unter dem Tooltip steht, ob du sie abgeschlossen hast, sie im Questlog hast oder noch nicht.",
            "|cff7C6CFFEntfluchen mit Ton|r: Leuchtet ein Feld beim Entfluchen auf, klingt ein leiser Ton – höchstens alle zwei Sekunden einmal. Welcher, oder gar keiner, stellst du auf der Seite „Entfluchen“ ein.",
        },
    },
    {
        version = "1.1.11.6",
        date    = "12.12.2026",
        notes   = {
            "|cff7C6CFFDie Knöpfe oben rechts im Chat reagieren wieder|r: Die kleinen Knöpfe des Spiels in der Reiterzeile konnten unter der Leiste mit den Chatreitern liegen und nahmen dann keinen Klick an. Sie liegen jetzt immer obenauf. Fängt trotzdem etwas anderes den Klick ab, hebt Codex sie darüber – und wenn auch das nicht hilft, kannst du es mit einem Klick melden.",
        },
    },
    {
        version = "1.1.11.5",
        date    = "12.12.2026",
        notes   = {
            "|cff7C6CFFVerlinken in den Chat zuverlässiger|r: Schließt sich die Chatzeile beim Shift-Klick auf einen Gegenstand, öffnet Codex sie wieder – jetzt mit dem Link und dem schon Getippten, nicht mehr leer. Codex prüft kurz danach, ob der Link wirklich drinsteht, und versucht es sonst noch einmal.",
            "|cff7C6CFFGeht der Link trotzdem verloren, kannst du es melden|r: Dann erscheint das Fehlerfenster von Codex mit dem Knopf zum Melden – mit einem kurzen Protokoll, woran es lag. Was du schreibst, steht nicht darin.",
        },
    },
    {
        version = "1.1.11.4",
        date    = "12.12.2026",
        notes   = {
            "|cff7C6CFFKein Fehler mehr beim Flüstern, wenn die Chatzeile offen ist|r: Stand die Chatzeile des Spiels offen, während das Flüsterfenster die Eingabe übernehmen wollte, meldete das Spiel einen Fehler. Das Fenster nimmt der offenen Chatzeile die Eingabe nicht mehr weg – du schreibst dann dort weiter, schon an die richtige Person gerichtet.",
            "|cff7C6CFFGegenstände verlinken klappt auch, wenn sich die Chatzeile schließt|r: Bei manchen schloss sich die Chatzeile beim Shift-Klick auf einen Gegenstand, und der Link ging verloren. Codex öffnet die Zeile jetzt gleich wieder – mit derselben Art (Gruppe, Gilde, Flüstern …) und dem schon Getippten – und setzt den Link ein.",
            "|cff7C6CFFBei 300 bleibt der Skill-Weg zu|r: Hast du einen Beruf ausgelernt, öffnet sich der Skill-Weg neben dem Berufsfenster nicht mehr von selbst. Mit dem Knopf „Skill-Weg“ holst du ihn bei Bedarf trotzdem hervor.",
        },
    },
    {
        version = "1.1.11.3",
        date    = "12.12.2026",
        notes   = {
            "|cff7C6CFFMehr Beute aus Hyjal|r: Die Beutelisten von Hyjal Summit und Barrow Deeps sind auf dem Stand der Spielersammlungen vom 12. Dezember – fast 70 Gegenstände mehr. Was die Sammler noch keinem Boss zuordnen können, steht unter „Boss noch unbekannt“.",
            "|cff7C6CFFRaidbosse vollständiger|r: Council of Thorns, The Wild King, Nythus, die Priestess of the Eclipse und Onyxia haben weitere Fähigkeiten auf der Seite Bosse. Das Time-Lost Battalion erkennt Codex jetzt an jedem seiner drei Gegner, und es steht auf der Raidkarte.",
            "|cff7C6CFFWege und Aufzüge genauer|r: Die Aufzüge in Donnerfels und anderswo haben genauere Haltepunkte für den Questpfeil.",
        },
    },
    {
        version = "1.1.11.2",
        date    = "12.12.2026",
        notes   = {
            "|cff7C6CFFIm Chat fehlen keine Zeichen mehr|r: Mit der Oberfläche schrieb der Chat in einer Schrift ohne kyrillische und griechische Buchstaben und ohne Zeichen wie Herzen oder Sterne – solche Zeichen ließ das Spiel einfach weg, und manche Sätze sahen aus wie zensiert. Der Chat liest jetzt ab Werk in der Schrift des Spiels. Die eigene Schrift gibt es weiter unter Chat → Schrift im Chat.",
            "|cff7C6CFFAuch das Flüsterfenster schreibt in der Schrift des Spiels|r: Dort fehlten aus demselben Grund Zeichen wie Herzen, Sterne oder Noten. Eine andere Schrift wählst du weiter auf der Seite Flüstern.",
        },
    },
    {
        version = "1.1.11.1",
        date    = "12.12.2026",
        notes   = {
            "|cff7C6CFFDie Verkaufsliste am Auktionshaus ist aufgeräumt|r: Jeder Gegenstand steht nur noch einmal, mit allem, was du davon in den Taschen hast – acht Stapel Patronen sind eine Zeile. Gegenstände, deren Namen das Spiel noch nicht geschickt hat, stehen nicht mehr als leere Klammer da, sondern mit „lädt …“, bis der Name kommt.",
            "|cff7C6CFFDie Meldung nach dem Preisscan sagt, was sie zählt|r: Gezählt werden Auktionen, nicht Stück – eine Auktion ist ein ganzer Stapel. Darum kann ein einzelnes Geschoss im Auktionshaus mehr Stück haben, als der Scan Auktionen meldet.",
        },
    },
    {
        version = "1.1.11.0",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFCharakterfenster mit Gegenstandsstufe und Verzauberung neben jedem Platz|r: Die Stufe steht jetzt in der Farbe der Qualität neben dem Gegenstand, darunter die Verzauberung – oder „ohne Verzauberung“, wo eine fehlt. Unter deinem Namen steht die durchschnittliche Gegenstandsstufe, und ob deine Taschen mehr hergeben. Abschaltbar unter Tooltip & Fenster.",
            "|cff7C6CFFNeues Flugspiel: Autorennen in 3D|r: Die Straße läuft auf den Horizont zu, mit Kurven, und die anderen Wagen tauchen in der Ferne auf. Dein Wagen folgt der Maus. Überhol langsamere Wagen, sammel Münzen, meide Ölflecken und bleib auf der Straße – mit drei Leben, und es wird immer schneller.",
            "|cff7C6CFFDie Spieleauswahl ist kompakter|r: Sechs Spiele in zwei Reihen zu drei Karten. Die ganze Erklärung steht im Tooltip der Karte.",
            "|cff7C6CFFEinstimmungen Schritt für Schritt|r: Unter Endgame → Einstimmungen zerlegt Codex jeden Zugang in kleine Schritte – ab welcher Stufe, wo du die Quest annimmst, wen du suchen oder was du besorgen musst, wo du abgibst. Rechts steht der ganze Weg als Ablauf; ein Klick auf einen Schritt setzt den Questpfeil. Neu dabei: Wässrige Quintessenz, der Kanalschlüssel von Dalaran und der Scharlachrote Schlüssel.",
            "|cff7C6CFFAlle deine Charaktere auf einen Blick|r: Endgame → Je Charakter zeigt, wie weit jeder deiner Charaktere mit seinen Einstimmungen ist – gemerkt bei jedem Einloggen, nur bei dir.",
            "|cff7C6CFFRahmen färben sich bei Debuffs ein|r: Auf Wunsch färbt sich dein Spielerrahmen ganz ein, sobald Magie (blau), ein Fluch (lila), eine Krankheit (braun) oder ein Gift (grün) auf dir liegt – auch im Kampf. Dasselbe gibt es für die Gruppenrahmen, dort ab Werk nur für das, was du bannen kannst. Einschalten unter Einheitenrahmen → Spieler und Gruppenrahmen → Bannen.",
        },
    },
    {
        version = "1.1.10.3",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFDer Questpfeil findet auch Quests, für die das Spiel keinen Ort nennt|r: Bei „Das Großdrachenauge“ stand nur „Ort unbekannt“. Nennt das Spiel nichts, zeigt der Pfeil jetzt auf die Lage, die auch die Questhilfe auf der Karte zeigt: bei erfüllten Zielen den Abgabe-NPC, sonst das nächste Ziel.",
            "|cff7C6CFFDas Ziel deiner Mitspieler liegt im Schlachtzug nicht mehr auf dem Rahmen daneben|r: Der kleine Balken mit dem Ziel stand immer rechts – ab zwei Spalten mitten auf der nächsten. Jetzt steht er rechts, wo Platz ist, sonst links; in mittleren Spalten zeigt der Rahmen das Ziel als Zeile unter dem Namen.",
        },
    },
    {
        version = "1.1.10.2",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFKein „Aspekt fehlt“ mehr, wenn das Spiel die Buffs sperrt|r: In Gruppen in Instanzen gibt das Spiel deine Buffs für Addons teils auch außerhalb des Kampfes nicht heraus – die Erinnerung las das als „fehlt“. Jetzt schweigt sie in dieser Lage, statt zu raten. Außerhalb der Sperre erinnert sie wie gewohnt.",
            "|cff7C6CFFDer Bosskampf endet auch, wenn das Spiel das Ende nicht meldet|r: Nach Imperator Dagran Thaurissan liefen die Leisten der Fähigkeiten weiter. Jetzt endet der Kampf, sobald einige Sekunden niemand aus der Gruppe mehr kämpft und kein Boss mehr lebt und kämpft.",
        },
    },
    {
        version = "1.1.10.1",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFAspekt und Aura des Volltreffers werden jetzt wirklich erkannt|r: Das Spiel gibt die Liste deiner Buffs nicht heraus, beantwortet aber die Frage nach einem einzelnen Zauber. WeintCodex fragt deshalb jeden Rang einzeln ab. Ein gleichnamiges Talent zählt nicht als Buff.",
        },
    },
    {
        version = "1.1.10.0",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFÖl und Feuerstein werden getrennt gemessen|r: Liegt ein Feuer- oder Zauberstein auf der Waffe, verdeckte er bisher ein frisch aufgetragenes Öl – die Erinnerung blieb stehen und zeigte die Restzeit des Steins. Jetzt zählt jede Verzauberung für sich, mit eigenem Namen („Zauberöl: noch …“, „Feuer-/Zauberstein: noch …“). Hexenmeister bekommen dazu eine eigene Erinnerung für den Stein auf der Waffe.",
            "|cff7C6CFFBuffs in höherem Rang werden erkannt|r: „Aspekt fehlt“ oder „Aura des Volltreffers fehlt“ kam, obwohl der Buff aktiv war – gesucht wurde nur nach dem ersten Rang. Jetzt zählt jeder Rang, und WeintCodex sieht zur Sicherheit in der Liste deiner Buffs nach. Unter /wcui prüfen steht je Erinnerung, ob der Buff gefunden wurde.",
            "|cff7C6CFFKarten für die Schlachtzüge|r: Hyjal Summit mit allen vier Ebenen und Barrow Deeps zeigen in der Instanz ihre Karte über der Weltkarte, mit den Bossen darauf – Rechtsklick auf einen Boss öffnet ihn im Codex. Auf der Schlachtzugseite öffnet „Karte öffnen“ sie auch von außerhalb.",
        },
    },
    {
        version = "1.1.9.0",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFDie Seelenstein-Erinnerung kommt nur noch mit Heiler in der Gruppe|r: Zu zweit beim Questen oder ohne Heiler schweigt sie jetzt. Heiler ist, wer die Rolle aus der Gruppensuche hat – sonst schaut WeintCodex außerhalb des Kampfes nach, ob ein Priester, Druide, Schamane oder Paladin den Heilerbaum geskillt hat.",
        },
    },
    {
        version = "1.1.8.0",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFBosskämpfe einstellen wie in den großen Boss-Addons|r: Unter Bosskämpfe → Bosse wählst du Bereich, Instanz und Boss – jetzt jeden Boss, auch ohne ihn schon gekämpft zu haben. Darunter stehen seine Fähigkeiten mit Symbol; je Fähigkeit stellst du Ton vorher, Ton beim Wirken, große Warnung, Herunterzählen und Vorwarnung ein oder schaltest sie ab.",
            "|cff7C6CFFDie Vorhersage hält sich an deine Einstellung|r: Abgeschaltete Fähigkeiten bekommen keine Leiste mehr, Ton, Vorwarnung und Herunterzählen gelten auch für „~“-Leisten, und die große Warnung kommt, sobald das Fenster der Fähigkeit beginnt – in Dungeons nennt das Spiel den Zauber oft gar nicht.",
            "|cff7C6CFFDie Schlachtzugbosse haben ihre Fähigkeiten|r: Barrow Deeps und Hyjal Summit zeigen jetzt zu fast jedem Boss die Fähigkeiten, die Spieler im Live-Spiel gesammelt haben – auch auf der Seite „Bosse“, zum Einstellen. Dazu die Beute von Onyxia auf dem neuesten Stand und weitere Vorquests in den Questketten.",
        },
    },
    {
        version = "1.1.7.0",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFFlüstern aus dem Messenger scheitert nicht mehr an Sonderzeichen|r: Ein einzelner senkrechter Strich, eingefügte Farben oder Symbole ließen das Senden mit „Invalid escape code“ abbrechen. Jetzt geht die Nachricht so raus, wie der Chat sie annimmt.",
            "|cff7C6CFFLange Nachrichten werden nicht mehr mitten in einem Link abgeschnitten|r: Passt eine Antwort nicht in eine Nachricht, bleibt der Rest im Messenger stehen und du schickst ihn mit Enter hinterher.",
        },
    },
    {
        version = "1.1.6.0",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFNach einer Flüster-Antwort bist du mit Enter wieder im normalen Chat|r – für Gruppe, Gilde oder Sagen. Bisher öffnete Enter danach noch bis zu zehn Minuten das Flüster-Fenster. Wer das so mag, schaltet es unter Komfort → Flüstern mit „Enter führt zurück ins Gespräch“ wieder an.",
        },
    },
    {
        version = "1.1.5.0",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFAllgemein bleibt /1|r: Die stillen Kanäle, über die WeintCodex im Hintergrund Daten austauscht, rücken jetzt hinter Allgemein, Handel und die anderen Kanäle des Spiels – vorher konnten sie sich beim Einloggen auf /1 und /2 setzen.",
            "|cff7C6CFFEndgame öffnet sich auf Stufe 60|r: Vorher führte der Fahrplan schon beim Leveln zu Instanzen der Höchststufe und sah aus wie der nächste Schritt. Bis dahin steht der Eintrag mit einem Schloss da und sagt, wie viele Stufen noch fehlen; durchs Leveln führt die Übersicht.",
        },
    },
    {
        version = "1.1.4.0",
        date    = "11.12.2026",
        notes   = {
            "|cff7C6CFFDie Eingänge der Schlachtzüge stehen auf der Weltkarte|r – mit demselben Symbol wie die Dungeons, aber in Grün: Onyxias Hort in den Düstermarschen, Barrow Deeps und Hyjal Summit in Mount Hyjal. Maus darauf zeigt Name und Größe, ein Klick öffnet den Schlachtzug im Codex, ein Rechtsklick setzt den Questpfeil. Die Lage in Mount Hyjal ist noch ungefähr.",
            "|cff7C6CFFAuf der Kontinentkarte zoomt ein Klick auf ein Instanzsymbol in die Zone|r, statt den Codex zu öffnen – kleine Zonen lassen sich wieder anwählen. Der Tooltip bleibt; in der Zone öffnet der Klick den Codex wie bisher.",
        },
    },
    {
        version = "1.1.3.0",
        date    = "10.12.2026",
        notes   = {
            "|cff7C6CFFVorhersage für fast alle Bosse – in Dungeons und Schlachtzügen|r: Die Zeiten ihrer Fähigkeiten stammen jetzt aus Kämpfen, die Spieler im Live-Spiel aufgezeichnet haben – bis zu 20 Siege je Boss. Das gilt für über 200 Dungeonbosse – in jedem Dungeon mindestens drei – und 17 Raidkämpfe, Onyxia eingeschlossen. Wo deine eigenen Kämpfe schon Zeiten haben, gehen diese weiter vor.",
            "|cff7C6CFFFähigkeiten bei bestimmtem Leben bleiben an ihrer Schwelle|r – ein Wutanfall bei 30 % kommt bei 30 %, nicht nach einer festen Zeit.",
            "|cff7C6CFFDer Auktionshaus-Scan läuft zuverlässiger|r: WeintCodex wartet länger auf den Server und liest eine späte Antwort noch. Einmal keine Antwort sperrt den schnellen Scan nicht mehr für drei Tage. Suchst du selbst, während WeintCodex seitenweise liest, bricht der Scan sauber ab – vorher galt dann alles andere als „nicht mehr im Angebot“.",
            "|cff7C6CFFFrischere Preise für alle|r: Beim Öffnen des Auktionshauses scannt WeintCodex selbst, wenn dein Stand älter als eine halbe Stunde ist, und scannt ein anderes Addon, liest WeintCodex mit. Beides geht an deine Gilde. Abschaltbar unter Auktionshaus → „Beim Öffnen scannen“.",
            "|cff7C6CFFBücher der Bibliothek: die letzte Belohnung gibt es für 35 Bücher, nicht für 30|r – so berichten es Spieler, die sie abgeholt haben. Vier Bücher nehmen beide Bibliothekare an – die Bücher von Theocritus, Rumi und Ta'zo und das des Apothekers aus Brill; sie zählen jetzt für Allianz und Horde. Damit sind je Fraktion 37 Bücher zu finden.",
            "|cff7C6CFFWildtierkunde: in der Suche schreibst du wieder am Stück|r – vorher sprang das Feld nach jedem Buchstaben heraus.",
            "|cff7C6CFFMehr Bosse werden erkannt|r – darunter Ring of Law, die Sieben und Watchman Doomgrip in den Blackrocktiefen und die verlorenen Zwerge in Uldaman.",
            "|cff7C6CFFNoch ohne Vorhersage|r: Bosse, die selten jemand legt, und Bosse, deren Fähigkeiten keiner festen Zeit folgen – bei denen ist das gemessen, nicht vergessen. Bei Ravus and Darlissa, Del'lynar Songwood und Sonya Darkhallow fehlen noch genug Siege.",
        },
    },
    {
        version = "1.1.2.0",
        date    = "10.12.2026",
        notes   = {
            "|cff7C6CFFDie Schlachtzüge sind offen – und WeintCodex kennt sie aus dem Spiel|r: Barrow Deeps, Hyjal Summit und jetzt auch Onyxias Hort mit Onyxia. Vier Bosse heißen im Spiel anders als in der Beta – etwa Chillhowl statt Deepscar Matriarch. Der alte Name steht auf der Bossseite dabei, und Notizen deiner Gilde unter dem alten Namen gelten weiter.",
            "|cff7C6CFFRaidbosse werden im Kampf erkannt|r – über die Nummer des Kampfes, auch wenn das Spiel den Namen verschweigt. Das Fenster beim Anvisieren und die Bossseite nennen ihre Fähigkeiten, mit Namen und Text aus dem Spiel.",
            "|cff7C6CFFVorhersage für die ersten Raidkämpfe|r – Chillhowl, Well of Sorrow und Ancient of Decay, mit Zeiten, die Spieler im Live-Spiel gemessen haben. Bei Chillhowl richtet sich die Leiste nach der einen Fähigkeit, die er kanalisiert – seine Folgeangriffe zählen ab da. Für die übrigen Raidbosse gibt es noch keine Messung – deine eigenen Kämpfe füllen sie.",
            "|cff7C6CFFErste Raidbeute|r – für elf Bosse, soweit gesammelt: im Beutebuch unter Schlachtzüge und direkt auf der Bossseite.",
            "|cff7C6CFFBerufe: Herkunft für 54 Rezepte, die bisher ohne standen|r – Händler, Quests mit Geber und Lage, Gegner und Bosse.",
            "|cff7C6CFFDaten aufgefrischt|r – Quests (Hexenmeister-Ketten), Wegfindung im Gelände.",
        },
    },
    {
        version = "1.1.1.0",
        date    = "10.12.2026",
        notes   = {
            "|cff7C6CFFBosse in Dungeons werden über die Nummer des Kampfes erkannt|r – in Instanzen verrät das Spiel Namen und Kennung der Gegner oft nicht mehr. Jetzt reicht die Nummer, die es beim Kampfbeginn meldet – bekannt für die meisten Bosse aller Dungeons, der Rest wird beim Kämpfen gelernt, wo das Spiel genug verrät.",
            "|cff7C6CFFKämpfe aus mehreren Gegnern zählen als einer|r – Die Sieben, Sneed mit Schredder, der Ring des Gesetzes. Der erste Tote ist kein Sieg mehr.",
            "|cff7C6CFFDas Bossfenster kommt öfter|r – auch wenn das Spiel den Namen verschweigt: sobald es das Ziel selbst als Boss meldet oder der Kampf beginnt. In /wcui bosse steht, warum es kam oder nicht. Schließen gilt nur, bis du ihn wieder anvisierst – wer ihn für einen Boss nicht will, nimmt im Kompendium auf dessen Seite den Haken heraus.",
            "|cff7C6CFFDie Bosskämpfe sagen die Fähigkeiten der Bosse voraus|r – auch in Dungeons, wo das Spiel die Zauber verschweigt. Die Zeiten stammen aus Classic: für die meisten Bosse der alten Dungeons, als Fenster von „frühestens“ bis „spätestens“. Wirkt der Boss, rechnet die Leiste ab da neu. Für die neuen Forever-Dungeons gibt es noch keine Zeiten.",
            "|cff7C6CFFDer Gestaltungsmodus ist aufgeräumt|r – links eine Liste nach Themen: wählst du eines, siehst du nur dessen Rahmen, und ein Klick auf einen Namen wählt genau diesen. Liegen Rahmen übereinander, wechselt das Mausrad zwischen ihnen, und gezogen wird der gewählte.",
            "|cff7C6CFFMeldungen wie „Ihr habt erhalten“ lassen sich verschieben|r – mit /wcui meldungen erscheint ein Platzhalter zum Ziehen, Rechtsklick setzt ihn zurück.",
            "|cff7C6CFFKein Bosskampf mehr im Vorbeilaufen|r – ein Boss, der gegen andere kämpft, startet nur dann einen Kampf, wenn du selbst kämpfst. Namen zählen nur noch für Bosse der Instanz, in der du bist.",
            "|cff7C6CFF/wcui bosse|r zeigt, was das Spiel über dein Ziel verrät und woran der Boss erkannt wurde.",
        },
    },
    {
        version = "1.1.0.11",
        date    = "10.12.2026",
        notes   = {
            "|cff7C6CFF„Wo bin ich?“ immer da|r – auch bei eingeschalteter eigener Lage: ein Klick verwirft alte Messwerte, misst neu und holt den Lageplan auf deine Ebene.",
        },
    },
    {
        version = "1.1.0.10",
        date    = "09.12.2026",
        notes   = {
            "|cff7C6CFF„Wo bin ich?“ auf der Dungeonkarte|r – ist die laufende eigene Lage aus, misst ein Klick zehn Sekunden lang, wo du stehst. Danach ruht die Messung wieder.",
        },
    },
    {
        version = "1.1.0.9",
        date    = "09.12.2026",
        notes   = {
            "|cff7C6CFFSegen-Bericht|r – „/wcui segen“ zeigt je Gruppenmitglied, welcher Segen vorgesehen ist, ob WeintCodex ihn erkennt und welche Auren das Spiel meldet. Zum Kopieren mit Strg+C.",
            "|cff7C6CFFEigene Lage im Dungeon ohne gesperrte Weltkarte|r – die Messung schirmt die Karte jetzt vollständig ab. Merkt WeintCodex trotzdem eine Veränderung, ruht die Lage bis zum Neuladen (Knopf auf der Karte) – im Kampf wird die Karte nicht mehr gesperrt.",
        },
    },
    {
        version = "1.1.0.8",
        date    = "09.12.2026",
        notes   = {
            "|cff7C6CFFZiel holt den Spielerrahmen zurück|r – auch mit „Leben und Zauber egal“ (vorher „Nur der Kampf zählt“) ist er da, sobald du etwas anvisierst.",
            "|cff7C6CFFMehr tritt in Ruhe zurück|r – Chat, Minikarte, Questliste und Buffs haben eigene Regler unter Ruhe und Kampf.",
            "|cff7C6CFFRahmen-Bericht sagt den Grund|r – „/wcui rahmen“ nennt, warum gerade keine Ruhe ist.",
        },
    },
    {
        version = "1.1.0.7",
        date    = "09.12.2026",
        notes   = {
            "|cff7C6CFFSegen der Weisheit wird erkannt|r – wer ihn schon hat, gilt nicht mehr als „ohne Segen“; auch der große Segen zählt.",
            "|cff7C6CFFRuhe außerhalb des Kampfes greift zuverlässig|r – wer regeneriert oder oft zaubert, kommt jetzt in die Ruhe; „Nur der Kampf zählt“ wirkt sofort, auch mit Ziel.",
        },
    },
    {
        version = "1.1.0.6",
        date    = "09.12.2026",
        notes   = {
            "|cff7C6CFFTanks: gehaltene Gegner bleiben grün|r – wer mehrere Gegner an sich bindet, sieht nicht mehr rote Plaketten an allem außer dem Ziel. Was dich anvisiert, hältst du.",
            "|cff7C6CFFAggro-Halter klarer einstellbar|r – „Nur bei Fehlern“, „Immer“ oder „Nie“, mit Erklärung direkt darüber.",
            "|cff7C6CFFTempel von Atal'Hakkar: Statuen in Reihenfolge|r – das Kompendium nennt die Folge der sechs Statuen, die Dungeonkarte zeigt sie nummeriert um die Grube.",
        },
    },
    {
        version = "1.1.0.5",
        date    = "09.12.2026",
        notes   = {
            "|cff7C6CFFDaten aufgefrischt|r – Quests, Questgeber, Beute, Dungeonrouten und Ruf-Belohnungen auf dem Stand der Spielersammlungen vom 9. Dezember.",
            "|cff7C6CFFQuestgegenstände genauer|r – Handwerksverfügungen sind jetzt einmalige Quests; ihre Gegenstände dürfen nach der Abgabe weg.",
        },
    },
    {
        version = "1.1.0.4",
        date    = "09.12.2026",
        notes   = {
            "|cff7C6CFFNeue ID: Wochenquests wieder annehmbar|r – nach dem Wochenneustart sagt die Übersicht ganz oben, welche Wochenquest du wieder annehmen kannst, und seit wann die neue ID gilt.",
            "|cff7C6CFFWochenquests mit Aufgabe|r – jede Zeile sagt PvE oder PvP, was zu tun ist und in welche Dungeons du dafür musst.",
            "|cff7C6CFFWichtiges pulsiert|r – der Knopf, der gerade wirklich dran ist, atmet sanft in deiner Klassenfarbe.",
            "|cff7C6CFFNach dem Einloggen zur Übersicht|r – das erste Öffnen zeigt, was als Nächstes dran ist; danach bleibt Codex, wo du zuletzt warst.",
            "|cff7C6CFFKnöpfe auch auf „Transparent“ erkennbar|r – Taschen und Flüstern zeigen ihre Knöpfe auf eigener Fläche.",
        },
    },
    {
        version = "1.1.0.3",
        date    = "09.12.2026",
        notes   = {
            "|cff7C6CFFKein Willkommensbildschirm mehr für bekannte Charaktere|r – wer WeintCodex mit einem Charakter schon eingerichtet hat, wird nicht noch einmal gefragt. Nur ein wirklich neuer Charakter sieht den Assistenten.",
            "|cff7C6CFFVorschaubild im Schnellstart|r – zeigst du auf „Nur der Codex“, „Ausgewogen“ oder „Alles“, siehst du, wie es aussieht.",
            "|cff7C6CFFKnöpfe so breit wie ihr Text|r – „Zum Endgame“ auf der Übersicht ragte aus seinem Knopf.",
            "|cff7C6CFFReiter der Dungeonseite deutlicher|r – Bosse, Quests, Beute und Karte stehen als gleich breite, gefüllte Felder über die Breite, ohne die Herkunft daneben zu verdecken, der gewählte mit einem Strich in deiner Klassenfarbe.",
            "|cff7C6CFFFlüstern: ruhiger und mit Schnellaktionen|r – das Gespräch steht auf eigener Fläche, Tage sind getrennt, oben stehen Klasse, Volk und ob die Person in deiner Gilde oder Gruppe ist. Unten rechts: Einladen, Freund, Ignorieren.",
            "|cff7C6CFFFlüstern: Liste mit Anheften|r – Alt+Klick heftet ein Gespräch oben an; Ungelesenes steht als Kreis in deiner Klassenfarbe, Gilde und Gruppe sind markiert.",
            "|cff7C6CFFSchadensanzeige: frühere Kämpfe aus einer Liste|r – Klick auf den Zeitraum zeigt alle Kämpfe der Sitzung mit Namen und Dauer; Mausrad blättert.",
            "|cff7C6CFFSchadensanzeige: Bestwert je Gegner|r – Maus über deiner Zeile zeigt deinen Wert pro Sekunde im Kampf davor und deinen Bestwert gegen denselben Gegner.",
            "|cff7C6CFFSchadensanzeige: Leeren nur mit zweitem Klick|r – und auf Wunsch automatisch beim Betreten einer neuen Instanz. Dazu eine Akzentlinie unter der Kopfzeile und deine Zeile deutlicher hervorgehoben.",
        },
    },
    {
        version = "1.1.0.2",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFAbfahrtszeiten nach dem Fahrplan des Spiels|r – Schiffe, Zeppeline und Tiefenbahn richten sich jetzt nach der Uhr des Servers wie bei anderen Reise-Addons. Gemessene Zeiten gelten nur noch für Linien ohne Fahrplan.",
            "|cff7C6CFFPfeil und Karte zeigen dieselbe Abfahrt|r – die Zeit unter dem Questpfeil zählt jetzt sauber herunter.",
        },
    },
    {
        version = "1.1.0.1",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFNeue Charaktere werden wieder gespeichert|r – nennt das Spiel keinen Realm, nimmt WeintCodex den Realm deiner anderen Charaktere, wenn alle auf demselben spielen. Damit lassen sich im Abklingzeitmanager Fähigkeiten wieder verschieben und ausblenden.",
        },
    },
    {
        version = "1.1.0.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFEin Fenster für alle Einstellungen|r – Codex und Oberfläche gemeinsam, mit Schnellstart, Rubriken und Suche.",
            "|cff7C6CFFNeue Navigation|r – nach Heute, Fortschritt, Instanzen und Gruppe & Gilde geordnet, mit Suchfeld oben.",
            "|cff7C6CFFDungeonseiten einheitlich|r – Reiter oben, Karte direkt aus dem Kompendium, Bilder für alle 265 Bosse.",
            "|cff7C6CFFÜbersicht auf Stufe 60|r – nächster Schritt, Wochenquests, Raidtermine und „Dein Endgame“ auf einen Blick.",
            "Dazu viele Korrekturen – die einzelnen Punkte stehen darunter.",
        },
    },
    {
        version = "1.0.30.2",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager sagt, wenn etwas nicht klappt|r – lässt sich eine Fähigkeit nicht verschieben oder ausblenden, steht der Grund jetzt im Chat.",
        },
    },
    {
        version = "1.0.30.1",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFVolles Spielermenü auf Klick|r – das Einheitenmenü über Klickzauber zeigt bei Spielern jetzt das Menü des Spiels für Spieler, Gruppe und Schlachtzug statt des kurzen.",
            "|cff7C6CFFKein blinkender Pfeil mehr|r – die Dungeonkarte von außerhalb lässt den Pfeil an der Minikarte in Ruhe; deine Position wird nur in der Instanz gesucht.",
            "|cff7C6CFFRangabzeichen|r steht jetzt in der Zeile des Companion-Eintrags und überdeckt nichts mehr.",
        },
    },
    {
        version = "1.0.30.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFÜbersicht auf Stufe 60 wie beim Leveln|r – oben groß der nächste Schritt aus deinem Fahrplan mit Knopf und deinem Tier-Fortschritt, darunter Wochenquests, Raidtermine und gespeicherte IDs, unten „Dein Endgame“ mit Tier 0, Tier 0.5 und Ruf.",
        },
    },
    {
        version = "1.0.29.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFDungeonkarte direkt|r – „Dungeonkarte öffnen“ zeigt jetzt die Karte des Dungeons auf der Weltkarte, auch von außerhalb.",
            "|cff7C6CFFJede Dungeonseite gleich|r – volle Breite, große Bosskarten, und die Reiter Bosse, Quests, Beute und Karte sind deutlich als Leiste zu sehen.",
            "|cff7C6CFFWo eine Questreihe beginnt|r – bei Quests mit Vorquests steht, bei wem die Reihe anfängt und ab welcher Stufe, mit Pfeil dorthin.",
            "|cff7C6CFFBerufe links in der Liste|r – wie bei Dungeons und Entdecken; oben bleiben nur die Werkzeuge.",
            "|cff7C6CFFSchnellstart als Karten|r – die drei Stufen nebeneinander, die gewählte hervorgehoben.",
            "|cff7C6CFFAufgeräumt|r – der Rang sitzt im Companion-Eintrag statt darüber, und „Einführung in die Nekromantie“ liegt jetzt richtig im 1. Stock der Burg.",
        },
    },
    {
        version = "1.0.28.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFEinstellungen aufgeräumt|r – Kampf & Ruhe steht jetzt neben Klasse & Gruppe, oben siehst du immer, welches Profil gilt, und wer eine eigene Auswahl hat, wird vor einem Wechsel im Schnellstart gefragt.",
        },
    },
    {
        version = "1.0.27.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFJeder Boss hat ein Bild|r – auch die dreizehn zuletzt hinzugekommenen Bosse zeigen jetzt ihr eigenes Bild auf der Dungeonseite.",
        },
    },
    {
        version = "1.0.26.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFAusmisten schont Quests|r – bei vollen Taschen schlägt WeintCodex keine Schlüssel mehr vor und keine Gegenstände, die du noch für eine offene Quest brauchst.",
        },
    },
    {
        version = "1.0.25.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFFünf weitere Bosse|r – in Burg Schattenfang, Uldaman, Zul'Farrak, der Unteren Schwarzfelsspitze und der Scholomance, mit ihrer Beute. Bilder folgen.",
        },
    },
    {
        version = "1.0.24.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFTerrasse des Formers|r – sechs weitere Bosse mit ihrer Beute, von Spielern gesammelt. Bilder dazu folgen.",
        },
    },
    {
        version = "1.0.23.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFDaten aktualisiert|r – Klassenquests der Schamanen mit den richtigen Vorquests je Volk, mehr Quests, die man verpassen kann, und neue Beute bei zwei Bossen.",
        },
    },
    {
        version = "1.0.22.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFPlaketten in einer Zeile|r – der Reiter „Bedrohung & Farben“ heißt jetzt „Aggro & Farben“, damit alle Reiter der Namensplaketten nebeneinander passen.",
        },
    },
    {
        version = "1.0.21.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFEinstellungen sortiert|r – Erinnerungen stehen unter Kampf & Ruhe, Abklingzeitmanager, Gruppenwerkzeuge und Seelensplitter unter Klasse & Gruppe, „Bequem“ und das Inventar unter Taschen & Handel, die Farben je NPC unter Chat & Soziales. Befehle und Einstellungen bleiben, wie sie waren.",
        },
    },
    {
        version = "1.0.20.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFBerufe mit Reitern|r – deine Berufe stehen oben als Reiter mit Fertigkeit, „Weitere Berufe …“ zeigt links alle anderen. Rezeptliste und Werkzeuge haben dadurch mehr Breite.",
            "|cff7C6CFFBeute und Raidplanung|r – die Rubriken der Beute und Anmeldung | Kalender stehen als Reiter oben, darunter links die Bereiche bzw. Tage. Im kompakten Codex stehen die Reiter am Ende des Menüs.",
        },
    },
    {
        version = "1.0.19.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFEin Fenster für alle Einstellungen|r – Codex und Oberfläche teilen sich jetzt das Einstellungsfenster. /wc einstellungen und /wcui öffnen es; links stehen der Schnellstart und zwölf Rubriken von Codex-Fenster bis Diagnose.",
            "|cff7C6CFFSchnellstart|r – Nur der Codex, Ausgewogen oder Alles mit einem Klick, darunter, was du am häufigsten umstellst, der Assistent und „Was ist aus?“.",
            "|cff7C6CFFSuche springt zur Zeile|r – ein Treffer öffnet die Seite und rollt zur Einstellung, auch bei den Einstellungen des Codex. Was erst nach dem Neuladen wirkt, trägt die Marke „Neu laden“; unten steht, wie viele Änderungen warten.",
        },
    },
    {
        version = "1.0.18.0",
        date    = "08.12.2026",
        notes   = {
            "|cff7C6CFFNeue Leiste|r – links jetzt in vier Gruppen: Heute, Fortschritt, Instanzen, Gruppe & Gilde. „Taschen“ heißt Inventar, „Materialien“ heißt Gildenbank. Companion mit dem Stand der Lieferung und Einstellungen stehen unten. Alle Befehle bleiben, wie sie waren.",
            "|cff7C6CFFSuchen oder springen|r – das Suchfeld steht oben in der Leiste. Die Taste / setzt den Cursor hinein, Enter springt zum ersten Treffer. Der Pfad über der Seite führt mit einem Klick zum Anfang des Bereichs zurück.",
            "|cff7C6CFFÜbersicht ab Stufe 60|r – mit Stufe 60 zeigt die Übersicht, was im Endgame als Nächstes ansteht, deinen Fortschritt bei Tier 0, Tier 0.5 und Ruf und was diese Woche ansteht: Raidtage mit deiner Anmeldung und gespeicherte IDs.",
            "|cff7C6CFFDungeons mit Reitern|r – Bosse, Quests, Beute und Karte stehen jetzt in eigenen Reitern. Oben „Gruppe prüfen“ und „Eingang auf Karte“. Rechtsklick auf Beute setzt sie auf die Wunschliste.",
            "|cff7C6CFFDungeonliste nach deiner Stufe|r – Passt jetzt, Bald, Später, Hinter dir.",
            "|cff7C6CFFBerufe|r – zu jeder Reagenz steht, wie viel du hast, und ein Klick sucht sie im Inventar. Unter Gilde führt „Aufträge“ mit Anzahl zu den Aufträgen.",
        },
    },
    {
        version = "1.0.17.6",
        date    = "07.12.2026",
        notes   = {
            "|cff7C6CFFBoss im Ziel auch im Dungeon|r – im Dungeon verbirgt das Spiel den Namen deines Ziels. Visierst du einen Elitegegner an, dessen Stufe zu einem Boss passt, und stehst du an dessen Stelle, öffnet sich das Fenster mit Tipp und Fähigkeiten trotzdem. Das geht in den klassischen Dungeons, nicht im Kampf und nicht, solange eine Quest mit dem Pfeil verfolgt wird.",
            "|cff7C6CFFAktionsleisten|r – kurze Tastennamen stehen jetzt in einer eigenen Zeile. Der Text des Spiels bleibt unangetastet. Das soll die Sperren beheben, die beim Gestaltwechsel im Kampf auftraten.",
            "|cff7C6CFFAbfahrtszeiten auf der Karte|r – das Symbol für Schiff und Zeppelin verdeckte die Abfahrtszeit des Anlegers darunter. Jetzt steht sie in seinem Tooltip und zählt herunter.",
        },
    },
    {
        version = "1.0.17.5",
        date    = "07.12.2026",
        notes   = {
            "|cff7C6CFFRuhiger Pfeil im Dungeon|r – der eigene Pfeil auf der Dungeonkarte springt nicht mehr hin und her. Er folgt deiner Lage und Richtung jetzt weich.",
        },
    },
    {
        version = "1.0.17.4",
        date    = "07.12.2026",
        notes   = {
            "|cff7C6CFFEigene Lage im Dungeon wieder da|r – das Spiel nennt in Instanzen keine Entfernungen mehr. WeintCodex liest jetzt, wo die Navigationsmarke auf dem Bildschirm steht, und berechnet daraus deinen Standort und deine Blickrichtung. Dungeonkarte öffnen (M), kurz stehen bleiben.",
            "|cff7C6CFFSeelenstein mit Uhr|r – nach dem Benutzen läuft eine Uhr über 30 Minuten. Zwei Minuten vor Ablauf kommt eine große Meldung mit Ton, ab Werk derselbe wie bei der Dämonenrüstung. Einstellbar unter Buffzeiten.",
        },
    },
    {
        version = "1.0.17.3",
        date    = "07.12.2026",
        notes   = {
            "|cff7C6CFFBoss im Ziel auch im Verlies|r – in manchen Dungeons erkennt WeintCodex den Boss nur am Namen. Jetzt kennt es die deutschen Namen aller Bosse – das Fenster mit Tipp und Fähigkeiten geht auf, und die Bosskämpfe erkennen den Kampf.",
        },
    },
    {
        version = "1.0.17.2",
        date    = "07.12.2026",
        notes   = {
            "|cff7C6CFFSeelenstein-Erinnerung|r – kommt jetzt zuverlässig, wenn in der Gruppe niemand deinen Seelenstein trägt. Ohne Stein in der Tasche erinnert sie ans Herstellen.",
        },
    },
    {
        version = "1.0.17.1",
        date    = "07.12.2026",
        notes   = {
            "|cff7C6CFFGebet der Seelenstärke zählt|r – nach dem Gebet meldet die Erinnerung nicht mehr, dass Machtwort: Seelenstärke fehlt, bei jedem Rang. Ebenso Arkane Brillanz und Gabe der Wildnis. Die Buffzeiten zeigen die Restzeit auch nach dem Gebet.",
        },
    },
    {
        version = "1.0.17.0",
        date    = "07.12.2026",
        notes   = {
            "|cff7C6CFFAbfahrtszeiten ohne Mitfahren|r – Boote, Zeppeline und die Tiefenbahn zeigen gleich, wann sie fahren, berechnet nach der Uhr des Servers. Eine eigene Messung geht weiter vor.",
            "|cff7C6CFFTipps zu fast 200 Bossen|r – auf der Seite jedes Dungeons steht beim Boss, worauf es ankommt, von Spielern gesammelt.",
            "|cff7C6CFFBoss im Ziel|r – ein kleines Fenster zeigt Tipp und Fähigkeiten, sobald du einen Boss anvisierst. Abschalten auf der Bossseite im Dungeonkompendium.",
            "|cff7C6CFFAktuellere Daten|r – Beute und Dropchancen (Düsterbruch, Versunkene Stadt), Klassenquests der Schamanen je Volk, Herkunft von Rezepten, Teleports nach Ewige Warte und Gadgetzan, Korrekturen an Quests.",
            "|cff7C6CFFRezepte aufgeräumt|r – Rezepte aus Season of Discovery, die es in Forever nicht gibt, sind raus.",
            "|cff7C6CFFBosskämpfe lernen wieder|r – je nachdem, wie ein Kampf begann, landete das Gelernte unter einem anderen Boss als beim nächsten Pull. Jetzt gehört alles dem Boss des Kompendiums, früher Gelerntes wird übernommen. /wcui prüfen zeigt den letzten Kampf.",
        },
    },
    {
        version = "1.0.16.10",
        date    = "05.12.2026",
        notes   = {
            "|cff7C6CFFAlle Klickzauber im Blick|r – mehr als zehn Belegungen stehen auf Seiten zum Blättern, jede lässt sich ansehen und entfernen.",
        },
    },
    {
        version = "1.0.16.9",
        date    = "04.12.2026",
        notes   = {
            "|cff7C6CFFNeuer seltener Gegner in der Versunkenen Stadt|r – „Pyromancer“ Braxton, mit seiner Beute.",
            "|cff7C6CFFMaraudon mit zwei Eingängen|r – Lila und Orange auf der Weltkarte.",
            "|cff7C6CFFWelche Quest lehrt den Zauber?|r – im Lehrer-Reiter steht unter Zaubern aus Quests die Quest deines Volkes.",
            "|cff7C6CFFAktuellere Daten|r – Beute der Versunkenen Stadt, Klassenquests der Schamanen, Kräuter je Gebiet.",
        },
    },
    {
        version = "1.0.16.8",
        date    = "04.12.2026",
        notes   = {
            "|cff7C6CFFAlle Händler eines Rezepts|r – die Fischrezepte und alle anderen zeigten nur einen Teil der Händler; jetzt stehen alle da.",
            "|cff7C6CFFRezeptsuche ohne Abbruch|r – im Suchfeld der Berufe kannst du wieder durchgehend tippen.",
            "|cff7C6CFFKochkunst nachgeprüft|r – fünf neue Rezepte, richtige Lernstufen und fehlende Quellen ergänzt.",
        },
    },
    {
        version = "1.0.16.7",
        date    = "03.12.2026",
        notes   = {
            "|cff7C6CFFDungeonkarte zuerst flach|r – Norden oben; die gestapelte Ansicht gibt es weiter auf Knopfdruck.",
            "|cff7C6CFFVerfolgung aus per Knopf|r – verfolgst du eine Quest, sagt die Dungeonkarte, warum deine Lage fehlt, und ein Klick schaltet die Verfolgung aus.",
            "|cff7C6CFFPvP-Markierung verschiebbar|r – im Gestaltungsmodus hat sie einen eigenen Platz.",
        },
    },
    {
        version = "1.0.16.6",
        date    = "03.12.2026",
        notes   = {
            "|cff7C6CFFPvP-Markierung am eigenen Rahmen|r – ein rotes „PvP“ über deinem Lebensbalken, mit der Restzeit, solange die Markierung ausläuft; dasselbe für Spieler im Ziel.",
        },
    },
    {
        version = "1.0.16.5",
        date    = "03.12.2026",
        notes   = {
            "|cff7C6CFFErinnerung an den Seelenstein|r – als Hexenmeister in einer Gruppe meldet sie sich, wenn du einen Stein bereit hast und ihn noch niemand trägt; anklicken legt ihn auf dein Ziel.",
        },
    },
    {
        version = "1.0.16.4",
        date    = "03.12.2026",
        notes   = {
            "|cff7C6CFFHoTs und Debuffs an den Gruppenrahmen auch im Kampf|r – sie verschwinden nicht mehr, sobald der Kampf beginnt.",
            "|cff7C6CFFKeine Erinnerung an Erfahrungsessen auf Stufe 60|r – auf der Höchststufe wird nur noch normales Buff-Essen genannt.",
        },
    },
    {
        version = "1.0.16.3",
        date    = "03.12.2026",
        notes   = {
            "|cff7C6CFFLange Abklingzeiten in den Taschen stimmen wieder|r – etwa der Salzstreuer zeigt nach einem Neustart die Restzeit statt der vollen drei Tage.",
        },
    },
    {
        version = "1.0.16.2",
        date    = "03.12.2026",
        notes   = {
            "|cff7C6CFFNeuer Zusatzboss in Stratholme|r – der Schwertschmied der Schwarzen Wache erscheint, wenn du die Schmiedepläne rechts der Treppe zu Baronin Anastari berührst; mit seiner Beute.",
            "|cff7C6CFFAktuellere Questdaten|r – Quests, Questgeber in den Dungeons und Herkunft von Rezepten auf neuem Stand.",
        },
    },
    {
        version = "1.0.16.1",
        date    = "03.12.2026",
        notes   = {
            "|cff7C6CFFQuests nicht mehr doppelt im Tooltip|r – nennt das Spiel Quest und Ziel eines Gegners schon selbst, lässt Codex seine Zeilen dazu weg.",
        },
    },
    {
        version = "1.0.16.0",
        date    = "03.12.2026",
        notes   = {
            "|cff7C6CFFReichen meine DoTs? – jetzt als Haken oder Kreuz|r neben dem Balken der Namensplakette: Haken, wenn deine laufenden DoTs das Ziel töten, sonst Kreuz. Nur du siehst es, nichts wird markiert. Funktioniert auch im Kampf, obwohl das Spiel das Leben der Gegner dort verbirgt.",
            "|cff7C6CFFSchlangenbiss, Verderbnis und Co. werden erkannt|r – viele DoTs wurden bisher gar nicht gezählt.",
            "|cff7C6CFFDie Sterbezeit ist entfernt|r – das Spiel gibt das Leben der Gegner im Kampf nicht heraus, sie konnte nie etwas zeigen.",
        },
    },
    {
        version = "1.0.15.0",
        date    = "03.12.2026",
        notes   = {
            "|cff7C6CFFEin roter Faden für Stufe 60|r – der Fahrplan unter Endgame zeigt oben, was du schon geschafft hast, auch vor Stufe 60, dann den nächsten Dungeonlauf, der am meisten auf einmal erledigt: Wochenziel, fehlende Teile von Tier 0, Quests und ob dir ein Schlüssel fehlt.",
            "|cff7C6CFFDiese Woche|r – deine Wochenquests mit Stand und der Zeit bis zum Neustart, direkt im Fahrplan; darunter die Meilensteine. Was nebenbei läuft, wie Ruf, hält den Faden nicht mehr an.",
            "|cff7C6CFFAlle Dungeons ab Stufe 55|r – Blackrocktiefen, Schwarzfelsspitze, Stratholme, Scholomance und Düsterbruch fehlten in der Liste unter Endgame.",
        },
    },
    {
        version = "1.0.14.8",
        date    = "02.12.2026",
        notes   = {
            "|cff7C6CFFErinnerungen erst ab der richtigen Stufe|r – auch selbst angelegte Buffs wie Inneres Feuer melden sich erst, wenn der Lehrer sie lehrt; bis dahin steht in der Liste „ab Stufe 12“.",
        },
    },
    {
        version = "1.0.14.7",
        date    = "02.12.2026",
        notes   = {
            "|cff7C6CFFDornen und Feuerschild auch im Kampf|r – hat dir der Wichtel eines Hexers vor dem Kampf Feuerschild gegeben, steht „Dornen fehlt“ nicht mehr den ganzen Kampf im Bild.",
        },
    },
    {
        version = "1.0.14.6",
        date    = "02.12.2026",
        notes   = {
            "|cff7C6CFFPfeil zur Quest im Endgame|r – steht ein Schritt einer Einstimmung, von Tier 0.5 oder eine Wochenquest schon im Questlog, führt der Knopf zu ihren Zielen und zur Abgabe statt zum Geber.",
        },
    },
    {
        version = "1.0.14.5",
        date    = "02.12.2026",
        notes   = {
            "|cff7C6CFFZauberbalken bleibt in der Gruppe|r – ist dein Spielerrahmen ausgeblendet (z. B. „In Gruppe ausblenden“), zeigt der Zauberbalken trotzdem jeden Zauber.",
        },
    },
    {
        version = "1.0.14.4",
        date    = "02.12.2026",
        notes   = {
            "|cff7C6CFFRezepte gegen Händlergunst|r – auf der Seite „Kisten“ im Berufe-Werkzeug je Beruf, was du dir mit Gunst noch kaufen kannst, nach Preis.",
            "|cff7C6CFFWeniger falsche „!“ auf Karte und Minikarte|r – Geber der anderen Fraktion fallen weg, und was ein Geber im Gespräch nicht anbietet, verschwindet bis zum nächsten Stufenaufstieg.",
            "|cff7C6CFFQuests im Tooltip|r – am Gegner oder NPC: für welche Quest er Ziel ist, was du bei ihm abgibst und was er dir anbietet.",
            "|cff7C6CFFVorräte auffüllen|r – unter Komfort → Automatik festlegen, was du immer dabeihaben willst; der Händler füllt es für Gold auf.",
            "|cff7C6CFFNeue Daten|r – Beute, Questdatenbank und Wege auf dem neuesten Stand.",
        },
    },
    {
        version = "1.0.14.3",
        date    = "02.12.2026",
        notes   = {
            "|cff7C6CFFFlüge ohne unnötige Zwischenlandung|r – der Pfeil nennt den durchgehenden Flug, statt erst zu A und dann nach B zu schicken.",
            "|cff7C6CFFDeine Quest-Wahl bleibt beim Gebietswechsel|r – was das Spiel dabei selbst verfolgt, ersetzt deine Wahl nicht mehr.",
            "|cff7C6CFFDurch den Schwarzfels statt über die Berge|r – kein Weg mehr über den Kamm in die Brennende Steppe; Dungeonquests führen zum Eingang.",
        },
    },
    {
        version = "1.0.14.2",
        date    = "02.12.2026",
        notes   = {
            "|cff7C6CFFQuests teilen im Dungeonkompendium|r – bei Quests im Questlog steht, ob sie teilbar sind; in einer Gruppe teilt ein Klick auf den Status.",
            "|cff7C6CFFKompaktes Codex ohne Überlauf|r – Charakterseite, Import und Raidplanung passen sich der schmalen Breite an.",
        },
    },
    {
        version = "1.0.14.1",
        date    = "02.12.2026",
        notes   = {
            "|cff7C6CFFKompaktes Codex|r – oben rechts „Kompakt“: halb so breit, Symbolleiste links, Unterpunkte im Menü oben, Details zum Aufklappen; alle Inhalte bleiben.",
            "|cff7C6CFFRote Tasche unter Entdecken|r – die Questreihe ab dem Strandbot in Tanaris bis zur Tasche mit 16 Plätzen, jeder Schritt mit Karte und Questpfeil.",
        },
    },
    {
        version = "1.0.14.0",
        date    = "01.12.2026",
        notes   = {
            "|cff7C6CFFCodex öffnet, wo du aufgehört hast|r – die zuletzt offene Rubrik kommt beim nächsten Öffnen wieder.",
            "|cff7C6CFFKleines Fenster|r – oben rechts „Kleiner“: alle Inhalte, nur kleiner, damit du nebenbei mehr vom Spiel siehst.",
            "|cff7C6CFFDer Planer zeigt, wo Lehrer und Händler stehen|r – Klick auf den Schritt setzt den Questpfeil.",
            "|cff7C6CFFWochenquests: welche diese Woche dran ist|r – Codex merkt es sich beim Geber und sagt es still der Gilde; dazu „Her mit dem Geld!“ und die Ziele jeder Variante.",
        },
    },
    {
        version = "1.0.13.1",
        date    = "01.12.2026",
        notes   = {
            "|cff7C6CFFEndgame ohne Überlappungen|r – jede Zeile bleibt einzeilig, Dungeons stehen mit Namen da, die Bosse der Wochenquests rechts.",
        },
    },
    {
        version = "1.0.13.0",
        date    = "01.12.2026",
        notes   = {
            "|cff7C6CFFDer Planer rechnet auf Knopfdruck|r – erst das Auktionshaus scannen, dann „Besten Weg berechnen“ mit Ladebalken; dazu die Zeit fürs Herstellen.",
            "|cff7C6CFFSammelberufe nennen das beste Gebiet|r für deinen Fertigkeitsbereich und deine Fraktion.",
            "|cff7C6CFFEndgame hat einen Fahrplan|r – Schritt für Schritt von Stufe 60 bis zu den Einstimmungen, mit den Schlüsseln, die du vor den Dungeons brauchst.",
            "|cff7C6CFFWochenquests|r – wer sie vergibt, wo er steht und zu welchen Bossen du musst.",
            "|cff7C6CFFDas Feuerwerk zu Stufe 60 dauert länger|r, und auf der Höchststufe erinnert nichts mehr an Erfahrungsessen.",
        },
    },
    {
        version = "1.0.12.2",
        date    = "01.12.2026",
        notes   = {
            "|cff7C6CFF„Dein Weg“ endet bei der Höchststufe|r – keine Stufen mehr über 60; die Höchststufe steht als goldenes Ziel da, die übrigen Stufen verteilen sich über die ganze Breite.",
        },
    },
    {
        version = "1.0.12.1",
        date    = "01.12.2026",
        notes   = {
            "|cff7C6CFFAlle Bosse auf dem Lageplan|r – auch in der Ausgrabungsstätte und auf Shaper's Terrace; Alcaz und Dalaran stehen jetzt genau statt geschätzt.",
            "|cff7C6CFFWege und Questgeber auf dem Lageplan|r – eine Linie von Boss zu Boss, goldene Punkte für Questgeber, rote für seltene Gegner. Abschaltbar unter den Feineinstellungen der Dungeonkarten.",
            "|cff7C6CFFVerpassbare Dungeonquests|r – die Dungeonseite sagt, welche Quest sich schließt, sobald eine andere erledigt ist, und zeigt „Verpasst“.",
            "|cff7C6CFFSchlüssel mit Questweg|r – bei Scholomance, Dalaran, Krol'dok und weiteren stehen die Quests auf dem Weg dorthin, mit „erledigt“.",
            "|cff7C6CFFSammelberufe im Planer|r – Kräuterkunde, Bergbau und Kürschnerei: was du wo in welchem Bereich sammelst.",
            "|cff7C6CFFKraftorte der Skyborne|r – Leylinien und Elementarkonvergenzen auf der Weltkarte, für Skyborne von selbst an.",
            "|cff7C6CFFDaten auf neuem Stand|r – Beute, Dropchancen, Wegnetz, Reisen und Rezeptstufen aus den neuesten Sammlungen der Spieler.",
        },
    },
    {
        version = "1.0.12.0",
        date    = "01.12.2026",
        notes   = {
            "|cff7C6CFFKisten für die Händlergunst|r – neues Werkzeug „Kisten“ auf der Seite Berufe: für jede Kiste die günstigste Füllung, mit dem, was deine Charaktere schon haben, und deiner aktuellen Gunst.",
            "|cff7C6CFFGewinn genauer|r – Zwischenprodukte kaufen oder selbst herstellen, je nachdem was billiger ist; der Händler, wenn er mehr zahlt; dazu wie viele du herstellen solltest, ohne den Markt zu fluten.",
            "|cff7C6CFFMarkt und Entzaubern im Tooltip|r – ob ein Preis fällt, steigt oder steht und ob viel im Angebot ist; bei Ausrüstung ungefähr, was Entzaubern bringt (Tabelle aus Classic).",
            "|cff7C6CFFPlaner: selbst sammeln|r – die Einkaufsliste zeigt, was du mit Kräuterkunde oder Bergbau selbst sammeln kannst, mit einem Gebiet dazu.",
            "|cff7C6CFFSuchfeld der Taschen sichtbar|r – im leeren Feld steht „Suchen …“, dazu eine feine Kante.",
        },
    },
    {
        version = "1.0.11.6",
        date    = "29.11.2026",
        notes   = {
            "|cff7C6CFFBericht der Dungeonkarte sagt, warum die eigene Lage fehlt|r – verfolgte Quest, Kampf oder Karte zu, dazu die Zahl der Bezugspunkte im Dungeon.",
        },
    },
    {
        version = "1.0.11.5",
        date    = "29.11.2026",
        notes   = {
            "|cff7C6CFFDaten auf neuem Stand|r – Beute mit Dropchancen, Quests, Questgeber, Rezeptherkunft, Klassenquests und Wildtierorte aus den neuesten Sammlungen der Spieler; der Düsterbruch hat seine Beute und Quests wieder vollständig.",
        },
    },
    {
        version = "1.0.11.4",
        date    = "28.11.2026",
        notes   = {
            "|cff7C6CFFQuests in Instanzen wieder lesbar|r – eine angeklickte Quest öffnete in Dungeons keine Beschreibung, die Dungeonkarte lag darüber. Jetzt tritt sie zurück, bis du die Karte wieder öffnest.",
        },
    },
    {
        version = "1.0.11.3",
        date    = "28.11.2026",
        notes   = {
            "|cff7C6CFFBücher zeigen ihren Inhalt wieder|r – Bilder und Text auf der Seite wurden zusammen mit dem Pergament ausgeblendet.",
        },
    },
    {
        version = "1.0.11.2",
        date    = "28.11.2026",
        notes   = {
            "|cff7C6CFFText in Büchern und Quests wieder lesbar|r – die Schrift blieb dunkel auf dunklem Grund und war scheinbar weg; sie ist jetzt hell, auch nach dem Umblättern.",
        },
    },
    {
        version = "1.0.11.1",
        date    = "28.11.2026",
        notes   = {
            "|cff7C6CFFLageplan zoomen|r – das Mausrad zoomt den Lageplan um den Mauszeiger, mit gedrückter linker Maustaste verschiebst du ihn. Die Ebene wechselst du dort nur noch mit den Pfeilen oben.",
        },
    },
    {
        version = "1.0.11.0",
        date    = "28.11.2026",
        notes   = {
            "|cff7C6CFFLageplan für alle Dungeons|r – die Dungeonkarte (M) zeigt zuerst eine Draufsicht aus den Kartenbildern des Spiels, für alle 28 Dungeons, auch die neuen. Die Ebenen liegen schräg übereinander; unten links wählst du eine Ebene, unten rechts schaltest du auf „Flach“. Mit den Pfeilen oben geht es weiter zu den bisherigen Karten.",
            "|cff7C6CFFBosse und eigene Lage auf dem Lageplan|r – die Bosse stehen an ihrer Stelle (wo nur ungefähr, sagt es der Tooltip), dein Pfeil läuft mit und die Ebene springt mit, bis du selbst eine wählst. Bei Shaper's Terrace und der Ausgrabungsstätte fehlen die Bosse noch.",
        },
    },
    {
        version = "1.0.10.11",
        date    = "28.11.2026",
        notes   = {
            "|cff7C6CFFFehlende Schalter auf der Seite Karte|r – „Weltkarte verschiebbar“ und „Eigene Lage auf der Dungeonkarte“ waren nicht zu sehen. Jetzt sind sie da.",
            "|cff7C6CFFRinge im Kampf|r – ein im Kampf geöffneter Ring blieb stehen, bis der Kampf vorbei war. Jetzt schließt er beim Loslassen. Ein Ring ohne Eintrag, der gerade gilt, öffnet gar nicht erst.",
        },
    },
    {
        version = "1.0.10.10",
        date    = "28.11.2026",
        notes   = {
            "|cff7C6CFFPfeil auf der Dungeonkarte, schneller und genauer|r – die Laufrichtung kommt jetzt aus dem Tempo, mit dem sich die Entfernungen ändern, statt erst nach einigen Metern Weg. Die Lage läuft beim Laufen mit, statt hinterherzuhinken.",
            "|cff7C6CFFWeltkarte verschiebbar|r – auf Wunsch lässt sich die Karte an der Kopfzeile ziehen (Welt & Karte → Karte, ab Werk aus). Das Spiel mag das nicht immer: Kommt es im Kampf zu Fehlermeldungen, schalte es wieder aus.",
        },
    },
    {
        version = "1.0.10.9",
        date    = "28.11.2026",
        notes   = {
            "|cff7C6CFFPfeil auf der Dungeonkarte, diesmal beim Laufen|r – die eigene Lage wurde beim Laufen fast immer verworfen, deshalb blieb es beim Punkt. Jetzt folgt sie dir, und nach ein paar Schritten zeigt der Pfeil, wohin du läufst.",
        },
    },
    {
        version = "1.0.10.8",
        date    = "28.11.2026",
        notes   = {
            "|cff7C6CFFMehr Karten für den Tempel von Atal'Hakkar|r – hinter der Karte des Spiels liegen jetzt vier gezeichnete Ebenen von Santiago Reyes: Eingang, Halle der Verfluchten, Grube des Unrats und Halle der Schlangen. Blättern mit den Pfeilen oben; deine eigene Lage zeigt nur die erste Karte.",
        },
    },
    {
        version = "1.0.10.7",
        date    = "28.11.2026",
        notes   = {
            "|cff7C6CFFNicht mehr durch feindliche Orte|r – die Route führt um Städte und Lager der anderen Fraktion herum, statt mitten hindurch. Liegt dein Ziel selbst dort oder gibt es keinen anderen Weg, geht sie trotzdem hinein. Neutrale Orte wie Beutebucht bleiben normal.",
            "|cff7C6CFFPfeil auf der Dungeonkarte|r – statt des Punkts zeigt ein Pfeil, wohin du läufst. Das Spiel verrät in Instanzen nicht, wohin du schaust, deshalb folgt er deiner Laufrichtung und erscheint nach ein paar Schritten; Drehen auf der Stelle sieht er nicht.",
        },
    },
    {
        version = "1.0.10.6",
        date    = "27.11.2026",
        notes   = {
            "|cff7C6CFFDu bist hier|r – auf der Dungeonkarte der klassischen Instanzen zeigt ein Punkt, wo du gerade stehst. Er erscheint bei offener Karte außerhalb des Kampfes und wenn keine Quest verfolgt wird; ist etwas davon nicht erfüllt, sagt die Karte unten links, warum. Abschalten auf der Seite „Karte“.",
            "|cff7C6CFFBossnamen mit Umlauten|r – Reliktwächter, Salzrücken, Theka der Märtyrer und andere standen mit Zeichensalat im Spiel. Jetzt richtig.",
            "|cff7C6CFFDungeondaten aktualisiert|r – Kompendium auf dem neuesten Spielstand, Quests aus der Season of Discovery, die es hier nicht gibt, sind von der Karte verschwunden.",
        },
    },
    {
        version = "1.0.10.5",
        date    = "26.11.2026",
        notes   = {
            "|cff7C6CFFDornen und Feuerschild|r – wirkt der Wichtel eines Hexers Feuerschild auf dich, überschreibt das deine Dornen. Die Erinnerung „Dornen fehlt“ gibt sich damit jetzt zufrieden, statt die ganze Instanz im Bild zu stehen. Das gilt auch für Erinnerungen, die du selbst angelegt hast.",
        },
    },
    {
        version = "1.0.10.4",
        date    = "26.11.2026",
        notes   = {
            "|cff7C6CFFQuestpfeil nimmt lieber die Straße|r – statt quer durch die Prärie führt der Weg jetzt über Straßen, wenn der Umweg klein ist. Abseits der Straße zählt jeder Meter anderthalbfach; auch die geglättete Linie bleibt auf der Straße.",
            "|cff7C6CFFVerzauberungen im Charakterfenster|r – der Tooltip nannte bei vielen Rezepten eine falsche Fertigkeit (z. B. 70 statt 15). Jetzt stehen dort dieselben Werte wie auf der Seite Berufe, und damit stimmen auch die Vorschläge und „Stärkste passende Verzauberung“.",
        },
    },
    {
        version = "1.0.10.3",
        date    = "26.11.2026",
        notes   = {
            "|cff7C6CFFWieder flüssig mit dem Questpfeil|r – seit dem letzten Update rechnete der Pfeil beim Laufen ständig neu und kostete Bilder pro Sekunde. Jetzt entsteht beim Neuberechnen nur noch ein Bruchteil davon, weniger als vor der neuen Geländekarte.",
            "|cff7C6CFFCodex-Knöpfe am Fenster|r – im Zauberbuch und überall, wo neben dem Kreuz noch ein Knopf des Spiels sitzt (Maximieren), liegt der Codex-Knopf jetzt links daneben statt darüber.",
        },
    },
    {
        version = "1.0.10.2",
        date    = "26.11.2026",
        notes   = {
            "|cff7C6CFFKein schwebender Knopf mehr|r – „WeintCodex: Ruf-Belohnungen“ blieb manchmal mitten auf dem Bildschirm stehen, nachdem das Charakterfenster beim Ruf geschlossen wurde, und ging nur mit /reload weg. Jetzt erscheint er nur, wenn der Ruf-Reiter wirklich offen ist.",
            "|cff7C6CFFWeltkarte|r – der Codex-Knopf liegt nicht mehr halb über dem Knopf zum Maximieren, sondern links daneben.",
        },
    },
    {
        version = "1.0.10.1",
        date    = "26.11.2026",
        notes   = {
            "|cff7C6CFFQuestpfeil mit neuer Geländekarte|r – das Gelände stammt jetzt aus dem fertigen Spiel statt aus der Beta. Der Pfeil findet mehr Wege und macht weniger Umwege; der alte Abstecher über den Berg in Eisenschmiede ist weg.",
            "|cff7C6CFFWeniger Speicher|r – der Questpfeil hält nach einer Suche nur noch das Nötige im Speicher, statt viele Megabyte liegen zu lassen.",
            "|cff7C6CFFMaraudon nicht mehr im Endgame|r – der Zugang zu Maraudon gehört zum Leveln und steht nur noch bei den Einstimmungen, nicht mehr in der Endgame-Rubrik.",
        },
    },
    {
        version = "1.0.10.0",
        date    = "26.11.2026",
        notes   = {
            "|cff7C6CFFNeue Rubrik „Endgame“|r – links in der Spalte, mit einer Krone. Ganz oben „Als Nächstes“: was du jetzt tun kannst, aus deinem Stand im Spiel – abgabebereite Dungeonquests, Einstimmungen im Questlog, der nächste Schritt deiner Questreihen, fehlende Tier-0-Teile mit Fundort und Ruf-Belohnungen, die du schon kaufen kannst. Jede Zeile mit Knopf: Questpfeil, Dungeon, Beute oder Rüstmeister.",
            "|cff7C6CFFTier 0.5 Schritt für Schritt|r – die ganze Questreihe zu Dungeon-Set 2 für deine Klasse und Fraktion, mit Stand, Geber und Questpfeil. Dazu Einstimmungen, dein Tier-0-Set (was du hast, wo der Rest fällt), die Dungeons ab Stufe 55 mit ihren Quests und dein Ruf.",
            "|cff7C6CFFStufe 60 mit Feuerwerk|r – erreichst du die Höchststufe, steigt ein kleines Feuerwerk über den Bildschirm, danach führt dich ein Kasten direkt ins Endgame. Wer schon 60 ist, bekommt den Hinweis einmal beim Einloggen. Zum Ansehen: /wc feuerwerk.",
            "|cff7C6CFFNeue Daten|r – Quests und Questgeber, neue Klassenquests, Rare-Gegner in Blackmaw Hold und Shaper's Terrace mit Beute, Berufe (z. B. Wolltaschen brauchen fünf Ballen), ein weiteres Buch der Bibliothek, Sets und neue Flugpunkte in der Mondlichtung.",
        },
    },
    {
        version = "1.0.9.2",
        date    = "26.11.2026",
        notes   = {
            "|cff7C6CFFEntfluchen zeigt wieder alle Mitspieler|r – bei den Feldern zum Anklicken stand nur dein eigenes Feld da, die deiner Gruppe blieben unsichtbar. Jetzt hat jedes Gruppenmitglied sein Feld.",
        },
    },
    {
        version = "1.0.9.1",
        date    = "25.11.2026",
        notes   = {
            "|cff7C6CFFKein Auktionshaus mehr in der Sengenden Schlucht|r – die Karte zeigte am Thoriumspitzen-Lager ein Auktionshaus, das es dort nicht gibt. Der Schmied der Thoriumbruderschaft war fälschlich als Auktionator eingetragen.",
        },
    },
    {
        version = "1.0.9.0",
        date    = "25.11.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager ganz neu: oben siehst du, wie es aussieht|r – auf der Seite des Abklingzeitmanagers steht ganz oben, fest beim Blättern, die Bühne: deine Reihen genau so, wie sie im Spiel stehen, mit laufenden Uhren. Fähigkeiten greifst du mit der Maus und ziehst sie an die Stelle, an der sie stehen sollen – eine Marke zeigt, wo sie landen. Aus dem Zauberbuch oder den Taschen ziehst du Neues direkt in eine Reihe.",
            "|cff7C6CFFKlicken und einstellen|r – ein Klick auf eine Fähigkeit oder den Kopf einer Reihe, und gleich unter der Bühne stehen alle ihre Einstellungen. Für eine Fähigkeit: in welcher Reihe, Symbol oder Balken, Laufzeit als eigener Balken, Farbe, Leuchten, Rang und Ton. Für eine Reihe: Größe, Richtung (nach rechts, links, unten oder oben), wie viele je Zeile, Abstand und das Aussehen ihrer Balken – Länge, Dicke, liegend oder stehend, leeren oder füllen sich, mit oder ohne Symbol und Name.",
            "|cff7C6CFFLaufzeit als eigener Balken, wo du willst|r – jede Fähigkeit mit Wirkdauer kann ihre Laufzeit zusätzlich als Balken zeigen: direkt neben dem Symbol oder in einer anderen Reihe, auch einer eigenen nur für Balken. Das Symbol bleibt, wo es ist – oder ganz weg. Der Balken zeigt die Wirkung, die Abklingzeit oder erst das eine, dann das andere; läuft nichts, verschwindet er oder bleibt leer stehen. Mit gedrückter Umschalttaste ziehst du auf der Bühne nur den Balken an seinen Platz.",
            "|cff7C6CFFFalken als Balken|r – „Falke beschwören“ zeigt die Laufzeit deiner Falken: je Falke ein eigener Balken über seine 18 Sekunden. Das Symbol mit der Abklingzeit legst du in eine Reihe, die Falken-Balken in eine andere.",
            "|cff7C6CFFQuestpfeil ruht im Flug|r – auf dem Greifen suchte die Geländekarte ununterbrochen neue Wege, weil man schneller vorankam, als eine Suche fertig wurde. Das kostete im Flug spürbar Leistung. Jetzt sucht sie erst nach der Landung wieder.",
            "|cff7C6CFFPost ruht ohne Briefkasten|r – ein Taktgeber der Post lief in jedem Bild mit, auch ohne Versand. Jetzt nur noch, solange ein Brief an mehrere Empfänger unterwegs ist.",
            "|cff7C6CFF/wcui speicher findet Speicherlecks|r – der Bericht nennt jetzt, welche Stelle von WeintCodex seit dem Einloggen neue Fenster, Bilder und Texte angelegt hat, und wie groß die Tabellen sind, die jede Datei für sich behält. Wächst der Speicher beim längeren Spielen, zeigt das die Ursache.",
        },
    },
    {
        version = "1.0.8.26",
        date    = "24.11.2026",
        notes   = {
            "|cff7C6CFFDeutlich weniger Speicher beim Einloggen|r – die Schlachtzugsrahmen werden erst angelegt, wenn du in einen Schlachtzug kommst, nicht mehr auf Vorrat für jeden. Das spart gut 20 MB und etwa eine Viertelsekunde beim Laden. Wirst du mitten im Kampf in einen Schlachtzug geholt, erscheinen die Rahmen nach dem Kampf.",
            "|cff7C6CFFWeltkarte ohne Hänger|r – die Questhilfe auf der Karte ging bei jedem Neuaufbau alle 5600 Quests durch und hielt das Spiel dabei bis zu 65 ms an. Jetzt liest sie nur die Quests der gezeigten Karte – gleiche Symbole, ein Bruchteil der Arbeit.",
            "|cff7C6CFFWeniger Ruckler bei offenen Fenstern|r – offene Fenster werden im Hintergrund nacheinander nachgestaltet, nicht mehr alle im selben Moment, und jedes deutlich schneller: was bei einem Bild des Spiels schon einmal geprüft wurde, wird nicht bei jedem Takt neu geprüft. Beim Öffnen bleibt alles wie gewohnt.",
            "|cff7C6CFFKein Hänger beim ersten Zauber|r – nach dem Einloggen hielt der erste eigene Zauber das Spiel kurz an (bis zu 40 ms), weil erst dann die Rezepte aller Berufe gelesen wurden. Das passiert jetzt unter dem Ladebildschirm.",
            "|cff7C6CFFErfahrungsbalken sparsamer|r – die Erfahrung aus abgabebereiten Quests wird einmal je Änderung im Questlog gerechnet, nicht mehrmals hintereinander.",
            "|cff7C6CFF/wcui speicher genauer|r – die Schätzung zählt die Fenster des Spiels nicht mehr als Daten von WeintCodex mit (das Auktionshaus stand dort mit 15 MB). Neu: was jeder Teil beim Einschalten anlegt, und welches Fenster im Takt wie lange braucht.",
        },
    },
    {
        version = "1.0.8.25",
        date    = "24.11.2026",
        notes   = {
            "|cff7C6CFFBossbilder auf der Dungeonkarte – jetzt wirklich|r – die runden Punkte blieben leer, weil das Bild am falschen Ort gesucht wurde. Jetzt steht in jedem das Bild des Bosses.",
        },
    },
    {
        version = "1.0.8.24",
        date    = "24.11.2026",
        notes   = {
            "|cff7C6CFFBossbilder auf der Dungeonkarte sichtbar|r – die Punkte waren seit der letzten Fassung größer, blieben aber schwarz. Jetzt steht in jedem das runde Bild des Bosses.",
        },
    },
    {
        version = "1.0.8.23",
        date    = "24.11.2026",
        notes   = {
            "|cff7C6CFFQuestpfeil bleibt bei seiner Route|r – unterwegs wechselt er nicht mehr nach ein paar Schritten zwischen zwei fast gleich schnellen Wegen hin und her. Eine andere Route nimmt er erst, wenn sie deutlich schneller ist – etwa weil du in eine andere Richtung läufst. Auf- und Absitzen ändert die Rechnung nicht mehr.",
            "|cff7C6CFFBücher öffnen sich wieder|r – ein Klick auf „Bücher“ brach mit einem Fehler ab, seit die Seite die Belohnungen zeigt.",
            "|cff7C6CFFQuestgegenstände prüfen|r – der Tooltip eines Questgegenstands sagt, ob du ihn noch brauchst: behalten, kann weg oder unklar, mit den Quests dazu. Unter Taschen → Questgegenstände siehst du alle auf einen Blick, das Unnötige zuerst. Ein Klick merkt sich einen Gegenstand als „immer behalten“. Gelöscht wird nie etwas – „kann weg“ steht nur, wenn alle seine Quests erledigt oder nicht für deinen Charakter sind.",
            "|cff7C6CFFKlassenquests: lohnt sich das?|r – ein Klick auf eine Klassenquest zeigt rechts ihre Belohnungen mit Symbol und Tooltip, fest und zur Wahl, dazu was Forever neu gibt. Neben jedem Gegenstand steht seine Stufe gegen das, was du im selben Platz trägst; in der Liste markiert „Belohnung besser als angelegt“ die Quests, die dich weiterbringen.",
            "|cff7C6CFFBosse auf der Dungeonkarte mit Bild|r – statt eines dunklen Punkts steht jeder Boss als rundes Porträt im goldenen Ring auf der Karte, die Reihenfolge klein daneben. Die Größe stellst du wie bisher unter „Bosse auf der Karte“ ein.",
            "|cff7C6CFFQuestgeber der Dungeons leichter finden|r – über 100 Dungeonquests zeigen jetzt „Questgeber auf der Karte“, wo bisher nichts stand, darunter alle neuen Dungeons von Forever. Fünf Geber, die in Forever woanders stehen als früher, stehen jetzt an ihrem neuen Platz.",
            "|cff7C6CFFWeintCodex-Logo in der Addon-Liste|r – statt des roten Fragezeichens.",
        },
    },
    {
        version = "1.0.8.22",
        date    = "24.11.2026",
        notes   = {
            "|cff7C6CFFBelohnungen der Bibliothek zum Ansehen|r – auf der Bücherseite steht rechts, was jede Stufe zur Wahl gibt, mit Symbol und Tooltip, so wie im Spiel: für 25 Bücher Bogen des Wahrheitssuchers, Wappen der Aufklärung oder Nachtlicht des Forschers.",
            "|cff7C6CFFNeu: die Belohnung für 30 Bücher|r – abzuholen ab Stufe 50 beim Magierlehrer, nicht beim Bibliothekar.",
            "|cff7C6CFFAbholen erst mit der richtigen Stufe|r – die Belohnung für 20 Bücher ab Stufe 20, für 25 Bücher ab Stufe 35. Bis dahin steht, ab wann sie wartet, statt „abholen“.",
        },
    },
    {
        version = "1.0.8.21",
        date    = "24.11.2026",
        notes   = {
            "|cff7C6CFFBosse auch auf den neuen Dungeonkarten|r – Hall of Thanes, Ruinen von Lordaeron, Ausgrabungsstätte, Dalaran, Drowned City, Krol'dok, Alcaz und Shaper's Terrace zeigen ihre Bosse jetzt ebenfalls auf der Karte, dazu viele, die bisher fehlten: Flammenschlund, Verlies, Burg Schattenfang, Scharlachrotes Kloster und mehr. Über 200 Bosse stehen auf der Karte; beim Drüberfahren steht, woher die Lage stammt. Wo zwei Quellen sich widersprechen, steht lieber kein Punkt als ein falscher.",
            "|cff7C6CFFDaten aufgefrischt|r – Beute mit Dropchancen, Quests und ihre Geber, Herkunft der Rezepte, Lehrer und die Stadtkarten auf dem neuesten gesammelten Stand.",
        },
    },
    {
        version = "1.0.8.20",
        date    = "24.11.2026",
        notes   = {
            "|cff7C6CFFBosse auf der Dungeonkarte|r – drückst du im Dungeon M, stehen die Bosse an ihrer Stelle auf der Karte, auf der richtigen Ebene, mit ihrer Nummer in der Reihenfolge. Drüberfahren nennt den Namen, Rechtsklick öffnet den Boss im Codex. Die Größe der Punkte (oder aus) stellst du unter Komfort → Karte ein. Die Lagen stammen aus dem Spiel selbst, aus Classic; für die umgebauten und die neuen Dungeons gibt es noch keine.",
            "|cff7C6CFFDungeonkarte obenauf|r – die Dungeonkarte liegt jetzt auch über den Karten anderer Karten-Addons.",
        },
    },
    {
        version = "1.0.8.19",
        date    = "23.11.2026",
        notes   = {
            "|cff7C6CFFAngeln mit einer Taste zuverlässiger|r – lädt das Spiel die Tastenbelegung neu (etwa beim Anmelden oder mit Belegung je Charakter), wird die Angel-Taste neu gesetzt, und jeder Ausrüstungswechsel wird geprüft. Wirft die Taste trotzdem nicht aus, zeigt „/wcui angeln“, woran es liegt: ob die Angel erkannt wird und was die Taste gerade auslöst.",
        },
    },
    {
        version = "1.0.8.18",
        date    = "23.11.2026",
        notes   = {
            "|cff7C6CFFZauberbalken bleibt in der Gruppe|r – ist „In Gruppe ausblenden“ für den Spielerrahmen eingeschaltet, verschwand in jeder Gruppe auch der eigene Zauberbalken, und der des Spiels war ebenfalls aus. Jetzt bleibt der Zauberbalken an seinem Platz, nur der Rahmen tritt zurück. „/wcui rahmen“ nennt die Einstellung ausdrücklich.",
            "|cff7C6CFFWaffen-Erinnerung einstellbar, wo man sie sucht|r – wann die Erinnerung vor dem Ablauf von Gift, Öl, Wetzstein oder Waffenbuff kommt (1 bis 30 Minuten, ab Werk 5), steht jetzt unter Erinnerungen → Regeln → Waffe statt versteckt unter „Anzeige“.",
        },
    },
    {
        version = "1.0.8.17",
        date    = "23.11.2026",
        notes   = {
            "|cff7C6CFFSpielerrahmen verschwunden?|r – „/wcui rahmen“ zeigt, warum der Spielerrahmen samt Zauberbalken nicht zu sehen ist: ausgeschaltet, in der Gruppe ausgeblendet, in Ruhe zurückgetreten (Allgemein → Ruhe und Kampf) oder verschoben. „/wcui rahmen zurück“ holt ihn sofort an seinen Platz zurück.",
        },
    },
    {
        version = "1.0.8.16",
        date    = "23.11.2026",
        notes   = {
            "|cff7C6CFFBerufe nicht mehr doppelt|r – seit der Änderung am Spiel konnte ein Charakter seine Berufe zweimal gespeichert haben, einmal ohne Realm. Beim Einloggen werden beide Einträge zusammengelegt; gelernte Rezepte gehen dabei nicht verloren, die Fertigkeit kommt vom neueren Stand.",
        },
    },
    {
        version = "1.0.8.15",
        date    = "23.11.2026",
        notes   = {
            "|cff7C6CFFQuestgegenstände deutlicher|r – in den Taschen tragen Gegenstände, die für eine Quest gebraucht werden, wieder einen gut sichtbaren Hinweis: einen breiteren goldenen Rand und einen ruhigen goldenen Schimmer. Gegenstände, die eine Quest starten, pulsieren weiter und tragen das „!“.",
            "|cff7C6CFFWas ist aus? vollständiger|r – „Nur Quests des Gebiets“, „Nur Quests des Dungeons“, „Chat im Kampf ausblenden“, „Questliste im Kampf ausblenden“, „Fehlermeldungen im Kampf ausblenden“ und „Knopf zum Ausblenden des Chats“ stehen jetzt in der Liste und lassen sich dort einschalten.",
        },
    },
    {
        version = "1.0.8.14",
        date    = "22.11.2026",
        notes   = {
            "|cff7C6CFFQuestliste folgt dem Gebiet|r – neu und abschaltbar unter /wcui → Questliste → „Nur Quests des Gebiets“: die Liste zeigt immer die Quests des Gebiets, in dem du gerade bist, und wechselt beim Gebietswechsel von selbst. Neue Quests kommen dazu, abgegebene gehen; Ausschalten stellt deine vorherige Auswahl wieder her. Im Dungeon gilt weiter „Nur Quests des Dungeons“.",
            "|cff7C6CFFNeue Töne für die Runenfolge|r – statt dünner Pieptöne klingt jede Rune jetzt wie ein Kristall, wärmer und mit etwas Raum; eine geschaffte Runde endet mit einem aufsteigenden Akkord, ein Fehler mit zwei weichen, tiefen Tönen statt eines Brummens.",
            "|cff7C6CFFRingmenüs mit glatten Kanten|r – die Ringe (Reittiere und eigene) und der Auswahlring der Erinnerungen hatten treppige Ränder. Sie sind jetzt aus eigenen, großen Kreisen mit weicher Kante gebaut; Schein und Hervorhebung der Wahl laufen weich aus statt mit harter Kante.",
            "|cff7C6CFFQuest-Starter leuchten|r – Gegenstände in den Taschen, die eine Quest starten (erst per Rechtsklick), pulsieren jetzt in Gold und tragen das „!“. Andere Questgegenstände haben nur noch den goldenen Rand, so sticht hervor, was noch anzunehmen ist. Abschaltbar unter Taschen → Anzeigen.",
            "|cff7C6CFFQuestgegenstände löschen fragt immer|r – „Löschbestätigung ausfüllen“ schrieb das Bestätigungswort auch bei Questgegenständen vor. Jetzt fragt das Spiel dort immer ganz nach; vorgeschrieben wird nur noch bei gewöhnlichen Gegenständen.",
            "|cff7C6CFFGold und Taschen nicht mehr doppelt|r – seit der Änderung am Spielclient stand derselbe Charakter manchmal zweimal in der Goldübersicht und im Tooltip „wer hat das?“, einmal mit leerem oder anders geschriebenem Realm. Beim Einloggen legt WeintCodex solche Einträge jetzt zusammen; Charaktere gleichen Namens auf wirklich verschiedenen Realms bleiben getrennt. /wcui bestand zeigt alle gemerkten Charaktere mit ihrem Realm.",
            "|cff7C6CFFFlugpunkt-Erinnerung ohne Geisterpunkte|r – die Meldung „Flugpunkt in der Nähe“ nannte auch stillgelegte Punkte, die das Spiel noch mitliefert (etwa „zzOLDRiverglades“), mit alter Lage irgendwo. Die zählen nicht mehr. Und während des Flugs kommt keine Meldung mehr – landen kann man da ohnehin nicht.",
        },
    },
    {
        version = "1.0.8.13",
        date    = "22.11.2026",
        notes   = {
            "|cff7C6CFFBefehle antworten im Fenster|r – was /wc und /wcui melden (z. B. /wcui essen, /wcui auren, /wc zugriff), steht jetzt in einem Fenster wie bei /wcui prüfen, zum Lesen und Kopieren, statt im Chat. Befehle, die nur etwas öffnen, öffnen weiter nur das.",
            "|cff7C6CFFBuff-Essen nach dem Angeln|r – frisch geangelter oder gelooteter Fisch wurde manchmal bis zum nächsten Einloggen nicht als Buff-Essen erkannt, und die Erinnerung blieb aus. Jetzt prüft WeintCodex nach, bis der Gegenstand vollständig geladen ist.",
            "|cff7C6CFFDeckend im Design „Transparent“|r – „Was ist aus?“, die Hilfe und die Dialoge, die eine Entscheidung verlangen (Design wechseln, Teilen), und das Berichtsfenster schienen trotzdem durch. Jetzt sind sie wirklich deckend; alles andere bleibt so durchsichtig, wie du es eingestellt hast.",
        },
    },
    {
        version = "1.0.8.12",
        date    = "22.11.2026",
        notes   = {
            "|cff7C6CFFWas ist aus? lesbar|r – mit der Maus über einer Zeile verschwanden Name und Ort; jetzt bleibt beides stehen. Dasselbe in den Treffern der Einstellungssuche und der Hilfe. Das Fenster ist auch im Design „Transparent“ deckend.",
            "|cff7C6CFFWappenrock im Codex-Design|r – das Fenster zum Entwerfen des Gildenwappenrocks trägt jetzt die ruhige Gestaltung in Gold wie Stall, Bank und Post; Wappen, Modell und Preis bleiben.",
        },
    },
    {
        version = "1.0.8.11",
        date    = "22.11.2026",
        notes   = {
            "|cff7C6CFFDie Suche versteht Fragen|r – „Wie kann ich meine Taschen sortieren?“ oder „Wo sehe ich, was ich beim Lehrer lernen kann?“ finden jetzt die passende Seite. Füllwörter fallen weg, Wortformen und kleine Tippfehler passen, nicht jedes Wort muss stimmen, und das Beste steht oben.",
            "|cff7C6CFFEine Suche für alles|r – das Suchfeld oben im Codex findet jetzt auch die Einstellungen der Oberfläche und die Hilfetexte. Die Suche in /wcui und /wc hilfe folgt denselben Regeln.",
            "|cff7C6CFFWas ist aus?|r – unter /wcui → Allgemein listet ein Knopf alle Module und Funktionen, die gerade ausgeschaltet sind, mit „Einschalten“ in jeder Zeile und einem Filter. Auch mit /wcui aus. „Weiche Schatten“ steht dafür jetzt unter „Erweitert“.",
        },
    },
    {
        version = "1.0.8.10",
        date    = "21.11.2026",
        notes   = {
            "|cff7C6CFFRuf-Belohnungen als richtige Seite|r – der Codex-Knopf am Ruffenster öffnet jetzt im Codex unter „Entdecken“ eine Liste der Fraktionen. Ein Klick klappt die Belohnungen auf: mit Symbol, Namen, Rufstufe, Preis in Münzen und Tooltip; grün, was du mit deinem Ruf schon kaufen kannst. Rechts der Rüstmeister mit Karte und Questpfeil. Fraktionen der anderen Seite sind ausgeblendet.",
            "|cff7C6CFFBücher der Bibliothek|r – die Seite brach ab, wenn das Spiel nicht verriet, welche Bücher schon abgegeben sind.",
        },
    },
    {
        version = "1.0.8.9",
        date    = "21.11.2026",
        notes   = {
            "|cff7C6CFFKräuter- und Mineraliensuche im Wechsel: Leisten bleiben ruhig|r – jeder Wechsel löst die globale Abklingzeit aus, und das Spiel ließ dafür alle paar Sekunden eine Spirale über alle Aktionsleisten laufen. Die verbirgt WeintCodex jetzt (abschaltbar unter Komfort → Sammeln, Erweitert); lange Abklingzeiten bleiben sichtbar.",
            "|cff7C6CFFKein Wechsel mit Gegner im Ziel|r – solange du einen lebenden Gegner im Ziel hast, bleibt die Suche, wie sie ist. So kostet dich der Wechsel beim Angreifen keine globale Abklingzeit.",
        },
    },
    {
        version = "1.0.8.8",
        date    = "21.11.2026",
        notes   = {
            "|cff7C6CFFPfeiltasten holen Gesendetes wirklich zurück|r – mit „Pfeiltasten holen Gesendetes zurück“ (Komfort → Bequem) bringt Pfeil hoch in der Chatzeile die letzten zehn gesendeten Zeilen zurück, samt Gilde, Gruppe oder Flüsterziel. Bisher kam nichts. Gilt bis zum Ausloggen, nicht im Kampf; Befehle mit „/“ kommen nicht hinein.",
            "|cff7C6CFFQuests automatisch: hakt nicht mehr|r – nahm das Spiel eine Quest nicht gleich an, schloss WeintCodex das Fenster trotzdem, und mit Gesprächen im Codex-Stil blieb eine angenommene Quest manchmal stehen. Jetzt fasst WeintCodex nach, schließt erst, wenn die Quest wirklich im Log ist, und lässt sonst das Fenster für dich offen. Abgeben und Belohnung warten kurz, wenn das Spiel die Gegenstände noch lädt.",
            "|cff7C6CFFDaten aufgefrischt|r – Quests mit mehr deutschen Namen und Zielen, Herkunft von Rezepten, welcher Lehrer welchen Rang lehrt, Kräuter je Gebiet, Lagen einiger Wildtiere und Händler für Reagenzien auf dem neuesten Stand der Spielergemeinschaft.",
        },
    },
    {
        version = "1.0.8.7",
        date    = "21.11.2026",
        notes   = {
            "|cff7C6CFFAuktionshaus: Knöpfe nebeneinander|r – „Codex: Berufe“ lag oben im Auktionshaus über „Preise scannen“. Jetzt steht er links daneben.",
        },
    },
    {
        version = "1.0.8.6",
        date    = "21.11.2026",
        notes   = {
            "|cff7C6CFFAuktionshaus-Scan nach dem Patch|r – liefert das Spiel beim Vollscan die Angebote, gibt ihre Preise aber nicht heraus, endete der Scan mit „keine Preise erhalten“. Jetzt liest WeintCodex dann über die Suche weiter und versucht den Vollscan eine Weile nicht mehr. /wcui auktion zeigt, was passiert ist.",
            "|cff7C6CFFChat im Kampf: kein „Blockiert: SendChatMessage“ mehr|r – hatte das Flüsterfenster die Chatzeile des Spiels geöffnet oder ihr die Eingabe abgenommen, ließ das Spiel im Kampf danach nichts mehr aus dieser Zeile senden. Im Kampf rührt das Flüsterfenster die Chatzeile jetzt nicht mehr an: Enter und R gehören dann dem Spiel, und was gerade nicht gesendet werden darf, bleibt im Flüsterfenster stehen.",
        },
    },
    {
        version = "1.0.8.5",
        date    = "21.11.2026",
        notes   = {
            "|cff7C6CFFLayer wechseln entfernt|r – auf Forever lässt sich der Layer nicht mehr auf diesem Weg wechseln. Die Anzeige an der Minikarte und die Seite „Layer“ sind deshalb weg; WeintCodex schreibt nichts mehr in den Kanal „layer“.",
        },
    },
    {
        version = "1.0.8.4",
        date    = "20.11.2026",
        notes   = {
            "|cff7C6CFFHoTs im Gruppenfenster, auch im Kampf|r – die eigenen HoTs an den Gruppenrahmen verschwanden wieder. Hatte ein Mitspieler nur Buffs, die das Feld mit Absicht ausblendet (z. B. Aufspüren), hielt WeintCodex die Anzeige des Spiels für kaputt und las ab da alles selbst – im Kampf gibt das Spiel dafür nichts heraus. Das passiert nicht mehr, und die HoT-Felder bleiben in jedem Fall bei der Anzeige des Spiels.",
            "|cff7C6CFFKlickzauber: Scrollen geht wieder|r – beim Scrollen der Seite schnappte sich das Feld „Taste zuweisen“ das Mausrad, sobald es unter den Mauszeiger kam. Das Mausrad zählt dort jetzt erst, nachdem du ins Feld geklickt hast.",
            "|cff7C6CFFTaschen ohne Lücken|r – alle Taschen zusammen (ohne Kategorien, ohne „Taschen einzeln“): belegte Plätze stehen oben in der Reihenfolge der Sortierung, leere unten – keine Lücken mehr durch Köcher, Berufs- oder halbvolle Taschen. Abschaltbar: Taschen → „Leere Plätze ans Ende“.",
            "|cff7C6CFFRunenfolge mit Tönen|r – jede Rune hat jetzt ihren eigenen Glockenton, beim Aufleuchten und beim Anklicken. So lässt sich die Folge auch mit dem Ohr merken. Eine geschaffte Runde klingt hell aufwärts, ein Fehler tief. „Ton: aus“ schaltet alles ab.",
        },
    },
    {
        version = "1.0.8.3",
        date    = "20.11.2026",
        notes   = {
            "|cff7C6CFFOberfläche nach dem Patch wieder da – wirklich|r – seit dem letzten Update des Spiels nennt der Client keinen Realm mehr. Ohne Realm fand WeintCodex weder deine Einstellungen noch Bestand, Preise und Berufe dieses Charakters. Jetzt nimmt WeintCodex den Realm, unter dem dein Charakter schon gespeichert ist, und merkt ihn sich für später.",
            "|cff7C6CFFMana als Zahl in der Kraftleiste|r – auf Wunsch steht mitten in der Kraftleiste, wie viel Mana (oder Wut, Energie) du hast: als Zahl, als Zahl mit Maximum oder in Prozent. Einheitenrahmen → Spieler (und jeder andere Rahmen) → Texte → „In der Kraftleiste“, ab Werk aus. Die Farbe der Kraftleiste steht jetzt einmal für alle Rahmen unter Einheitenrahmen → Allgemein.",
            "|cff7C6CFFKein Fehler mehr zu Beginn eines Bosskampfes|r – eine Meldung des Spiels im Chat konnte im Kampf einen Lua-Fehler auslösen.",
        },
    },
    {
        version = "1.0.8.2",
        date    = "20.11.2026",
        notes   = {
            "|cff7C6CFFOberfläche nach dem Patch wieder da|r – seit dem letzten Update des Spiels nennt der Client deinen Charakter teils anders. WeintCodex hielt ihn dann für einen neuen Charakter: Oberfläche aus, Leisten und Rahmen des Spiels, eigenes Profil weg. Jetzt erkennt WeintCodex deinen Charakter auch unter der neuen Schreibweise wieder.",
            "|cff7C6CFFAbklingzeitmanager: Ziehen geht wieder|r – Fähigkeiten lassen sich wieder in eine andere Spalte ziehen. Das Fenster verschiebt WeintCodex dafür nicht mehr.",
        },
    },
    {
        version = "1.0.8.1",
        date    = "20.11.2026",
        notes   = {
            "|cff7C6CFFKeine Meldung „Die Anzahl der Nachrichten ist begrenzt“ mehr|r – was WeintCodex still mit der Gilde teilt (Berufe, Auktionspreise, Sammelorte, Bestenlisten, Abfahrtszeiten, Bossdaten), ging bisher in mehreren Schlangen gleichzeitig hinaus. Kurz nach dem Anmelden war das zu viel auf einmal, und das Spiel meldete es gelb im Chat. Jetzt teilen sich alle einen gemeinsamen, ruhigeren Takt; meldet das Spiel trotzdem „zu viel“, wartet WeintCodex eine Weile ganz.",
        },
    },
    {
        version = "1.0.8.0",
        date    = "20.11.2026",
        notes   = {
            "|cff7C6CFFDirekt zu Codex|r – unter vielen Fenstern des Spiels sitzt jetzt ein Knopf, der Codex genau an der passenden Stelle öffnet – gut sichtbar in Gold oben in der Titelleiste neben dem Kreuz (wo der Platz neben dem Titel nicht reicht, unter dem Fenster): Berufsfenster → Berufe mit dem offenen Beruf, Lehrer → Lehrer bzw. Berufe, Charakter → Charakter, Zauberbuch → Lehrer, Bank und Taschen → Taschen, Gruppensuche und Kompendium → Dungeons.",
            "|cff7C6CFFIm Dungeon|r – auf der Weltkarte führt „Codex: dieser Dungeon“ zu Bossen, Beute und Quests der Instanz, in der du stehst; am Beutefenster geht es zur Beute.",
            "|cff7C6CFFAuch zu den Helfern|r – Talentfenster → Talentplaner, Ruf → Ruf-Belohnungen, Auktionshaus → Berufe (für die Einkaufsliste), Betrachten in einer Gruppe → Gruppencheck, Beute beim Angeln → Feldbuch.",
            "Abschalten lässt sich das unter Komfort → Anzeigen → Codex.",
            "|cff7C6CFFZauberverlauf|r – deine letzten Zauber als Symbole, ältere verblassen. Zum Lernen einer Rotation und gegen Fehlklicks (Komfort → Kampf & Gruppe → Helfer, ab Werk aus).",
            "|cff7C6CFFHeiler unter Kontrolle|r – wird ein Heiler deiner Gruppe betäubt, verwandelt oder gefürchtet, steht oben eine Leiste mit Name, Zauber und Restzeit (Seite PvP, ab Werk aus).",
            "|cff7C6CFFGegnerische Spieler|r – große Abklingzeiten wie Gottesschild oder Eisblock als Meldung, und an der Plakette der Talentbaum, sobald ein Gegner einen Zauber wirkt, den nur dieser Baum lehrt (Seite PvP, ab Werk aus).",
            "|cff7C6CFFDebuffs nie zeigen|r – am Ziel- und Fokusrahmen eine eigene Liste von Debuffs, die nie erscheinen sollen, auch im Kampf (Einheitenrahmen → Ziel bzw. Fokus → Erweitert → Auren im Einzelnen; nur mit den eigenen Symbolen).",
            "|cff7C6CFFIm Kampf ausblenden|r – Questliste und Chat des Spiels auf Wunsch im Kampf durchsichtig (Helfer, ab Werk aus).",
            "|cff7C6CFFZwei neue Flugspiele|r – „Paare“: Zauberkarten aufdecken und Paare finden. „Runenfolge“: die Runen leuchten nacheinander auf, klick sie nach – jede Runde eine mehr. Beide mit Bestwert und Bestenliste der Gilde.",
            "|cff7C6CFFGespräche als Szene|r – dein Gegenüber spricht: statt des Bildes eine Büste, die redet, fragt oder ruft, solange der Text kommt. Langer Text kommt in Abschnitten wie gesprochen (Leertaste oder Klick blättert, Rücktaste zurück), Erzählungen wie „<Er seufzt.>“ stehen gedämpft da, deine Antworten kursiv als eigene Worte, unter dem Namen der Titel des NPCs, Knöpfe wie „Auftrag annehmen“ und „Lebt wohl“, leises Blättern. Dazu eine Bühne mit Kinobalken oben und unten. Alles davon ist ab Werk an; was du selbst abgeschaltet hattest, bleibt aus (Komfort → Handel & Gespräche → Gespräche).",
            "|cff7C6CFFErinnerungen an Buffs|r – zwei Fehler behoben: Im Kampf kam „Mal der Wildnis fehlt“ (und Ähnliches), obwohl der Buff da war – direkt nach dem Kampf nennt das Spiel kurz keine Buffs, und das galt als „weg“. Und im Dungeon blieb die Erinnerung an einen ausgelaufenen Buff aus, bis man sich neu anmeldete – endete ein Kampf hinter einem Ladebildschirm, glaubte WeintCodex weiter an Kampf.",
            "|cff7C6CFFWechsel auf „Konsole“|r – drei Lücken geschlossen: Die Minikarte kommt jetzt auch in den Ring, wenn „Karte oben im Bereich“ aus war. Die Aktionsleisten ordnet in der Konsole immer WeintCodex an – mit der Anordnung des Spiels ragten sie in den Ring. Und ein zweiter Charakter mit demselben Profil bekommt beim Einloggen das Layout der Konsole angeboten, statt mit den Plätzen des alten Designs zu starten.",
            "|cff7C6CFFBosskämpfe erkennen mehr Bosse|r – sieben Bosse werden jetzt an ihrer Nummer erkannt, auch auf dem deutschen Client: Malor, Crimson Hammersmith, The Butcher, Lordaeron Captain, Viktor the Vile, Mana Wraith und Highland Horror. Kämpfe aus mehreren Gegnern zählen jetzt auch, wenn ein anderer Gegner anfängt – Sneeds Schredder, zwei der Sieben, Balnazzar. Der Boss wird auch erkannt, wenn ihn nur ein Mitspieler im Ziel hat, und kurz nach Kampfbeginn noch einmal gesucht. Zauberleisten und gelernte Zeiten des Bosses kommen auch ohne eigenes Ziel – über seine Namensplakette.",
            "|cff7C6CFFBosskämpfe: Leisten wie bei BigWigs|r – verzögert ein Boss eine Fähigkeit, bleibt ihre Leiste auf „jetzt“, statt bei 0 zu verschwinden. Leisten, die BigWigs oder DBM selbst in die Zeitleiste des Spiels setzen, erscheinen nicht doppelt. Neu und ab Werk aus: „Warnungen des Spiels ausblenden“ – dann stehen sie nur einmal groß da (Bosskämpfe → Allgemein).",
            "|cff7C6CFFLeisten „nur bei Maus darüber“|r – tauchten immer wieder ohne Maus auf, wenn das Spiel sie zurücksetzte (Fahrzeug, Bearbeitungsmodus, Neuordnen der Leisten). Sie bleiben jetzt unsichtbar, bis die Maus darüber ist oder du etwas auf die Leisten ziehst.",
            "|cff7C6CFFSuche in Berufe · Gilde|r – erst ließ sich nach dem ersten Buchstaben nicht weitertippen, dann ersetzte jeder neue Buchstabe den alten. Jetzt tippst du ganz normal.",
            "|cff7C6CFFQuesthilfe sparsamer|r – Weltkarte und Minikarte rechneten alle Quests neu, sobald das Spiel das Questlog meldete, auch wenn sich nichts geändert hatte. Das kostete bis zu 70 ms am Stück und fast 1 MB Speicher je Sekunde. Neu gerechnet wird jetzt nur, wenn sich wirklich etwas ändert; auf der Minikarte bleibt alles still, solange du stillstehst.",
            "|cff7C6CFFNeue Seite „Bequem“|r (Komfort → Alltag, alles ab Werk aus): Quests ohne Klick annehmen und abgeben – nie, wenn du eine Belohnung wählen musst; Umschalt hält an; nach dem Annehmen schließt sich das Questfenster. Flugkarte sofort am Flugmeister. Tooltip am Mauszeiger. Entzauberungswert im Tooltip. Fenster des Spiels mit Strg + Mausrad größer oder kleiner. Einladen auf ein Wort für Freunde und Gilde. Duelle ablehnen. Chat: Pfeiltasten holen Gesendetes zurück, ein Knopf blendet ihn aus – auf Wunsch von selbst.",
            "|cff7C6CFFQuests der Gruppe im Dungeon|r – welche Quests des Dungeons du hast und wer sie noch braucht, mit „Teilen“ (Seite Bequem, auch /wcui teilen).",
            "|cff7C6CFFSchlüssel der Dungeons|r – auf der Dungeonseite, was du zum Betreten brauchst oder was eine Abkürzung öffnet, mit „hast du“.",
            "|cff7C6CFFHellere Klassenfarben|r – auf Wunsch an Spieler- und Zielrahmen (Einheitenrahmen → Allgemein).",
            "|cff7C6CFFBerufe: richtige Lernstufen|r – über 400 Rezepte lassen sich früher lernen, als Codex bisher annahm (Kupferstreitkolben ab 15, nicht erst ab 55). Planer und Skillweg rechnen jetzt damit; dazu neue Farben und Reagenzien, wo der Forever-Client anders sagt.",
            "|cff7C6CFFWeltkarte: im Spiel gemeldet|r – die Gebietstafel nennt zusätzlich, welche Fische (mit Anteil am Fang), Kräuter und Erze im Spiel gemeldet sind – auch für Zephras Isle.",
            "|cff7C6CFFWildtierkunde: Spawnkarte|r – rechts beim gewählten Tier zeigt eine Karte alle bekannten Spawnpunkte, wie auf den großen Datenbankseiten. Lebt das Tier in mehreren Gebieten, wählst du das Gebiet über Knöpfe über der Karte.",
            "|cff7C6CFFWildtierkunde|r – neun zähmbare Tiere mehr, acht davon neu in Forever (Schneeleoparden in Dun Morogh, Daggerfang in Loch Modan, Carnage im Sumpfland, Spinnen in den Ruinen von Lordaeron …); drei Tiere tragen jetzt die richtige Familie.",
            "|cff7C6CFFDungeons: Dropchancen und Quests|r – über 300 Dropchancen sind jetzt in Forever gemessen (Bosse mit mehr als 100 Kills), knapp 100 fehlende kommen dazu; 42 Quests, die in Dungeons noch fehlten, stehen jetzt dabei.",
            "|cff7C6CFFBerufe: Lehrer, Gebühren, Händler|r – 23 Berufslehrer mehr (auch auf Zephras Isle), Lerngebühren für 65 Rezepte, und bei 53 Reagenzien steht jetzt, welcher Händler sie verkauft.",
            "|cff7C6CFFKlassenquests|r – die neue Totem-Reihe der Schamanen („Call of Air“, „Storm, Earth, and Fire“) und weitere fehlende Klassenquests, mit Geber und Lage.",
            "|cff7C6CFFQuestketten|r – auf der Dungeonseite steht bei 134 Quests die ganze Kette davor, freiwillige Vorquests als solche gekennzeichnet.",
            "|cff7C6CFFKarte|r – fehlende Flugmeister am Berg Hyjal, in den Riverglades und (für Druiden) in Mondlichtung, dazu sieben Übergänge zwischen Gebieten.",
            "|cff7C6CFFBeute → Sets auf Forever-Stand|r – neuer Bereich „Sets aus Forever“ mit 28 Sets, darunter Forever Tier 1 und Sets aus Dalaran, Krol'dok und den Ruinen von Lordaeron. Bei jedem Set steht, ob es in Forever schon zu bekommen ist; erhältliche stehen oben, „noch nicht in Forever“ unten.",
            "|cff7C6CFFStall in Gold|r – das Stallfenster des Jägers trägt jetzt das Codex-Design: flache Plätze, dunkle Fläche, Rahmen in Gold.",
        },
    },
    {
        version = "1.0.7.64",
        date    = "19.11.2026",
        notes   = {
            "|cff7C6CFFBetrachten zeigt die Ausrüstung wieder|r – beim Betrachten eines Spielers blieben die Plätze leer, weil eine Abfrage im Hintergrund die Antwort des Spiels gelöscht hat. Solange das Fenster offen ist, fragt WeintCodex jetzt nichts nebenher.",
        },
    },
    {
        version = "1.0.7.63",
        date    = "19.11.2026",
        notes   = {
            "|cff7C6CFFBuffzeiten je Buff einstellen|r – Schlachtruf, Siegel, Rüstungen und Co. lassen sich einzeln ausblenden, vor dem Ablauf ankündigen (beim Ablauf oder bis 60 s vorher), mit einem Ton aus der Liste von „Raus da!“ und auf Wunsch groß auf dem Bildschirm. Zu finden unter Komfort → Erinnerungen → Buffzeiten.",
        },
    },
    {
        version = "1.0.7.62",
        date    = "19.11.2026",
        notes   = {
            "|cff7C6CFFTotems im Kampf, wirklich|r – ein Totem, das du im Kampf setzt, erscheint jetzt unter dem Spielerrahmen. Die leeren Plätze verschwanden bisher genau beim Kampfbeginn.",
        },
    },
    {
        version = "1.0.7.61",
        date    = "19.11.2026",
        notes   = {
            "|cff7C6CFFDesign wechseln mit Führung|r – wer unter Allgemein „Konsole“ wählt (oder von ihr zurück), wird in einem Schritt durch alles geführt: auf Wunsch ein eigenes Profil, Plätze und Größen des Designs, Minikarte, Aktionsleisten und Erfahrungsbalken, das Layout im Bearbeitungsmodus. Nach dem Neuladen prüft WeintCodex, ob alles steht, und richtet es auf Knopfdruck noch einmal ein.",
            "|cff7C6CFFKonsole: Rahmen 30 hoch|r – Spieler und Ziel sind in der Konsole wieder besser lesbar: 30 statt 15 hoch.",
            "|cff7C6CFFZurück ohne Verlust|r – dein bisheriges Profil bleibt unverändert; beim Wechsel zurück bietet WeintCodex es direkt an.",
        },
    },
    {
        version = "1.0.7.60",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFTotems im Kampf|r – im Kampf gesetzte Totems erscheinen wieder unter dem Spielerrahmen, mit Symbol und Restzeit, und lassen sich per Rechtsklick entfernen.",
        },
    },
    {
        version = "1.0.7.59",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: Rahmen flacher|r – Spieler und Ziel sind niedriger, das runde Porträt ragt kaum noch über den Rahmen.",
        },
    },
    {
        version = "1.0.7.58",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: Rahmen noch flacher|r – Spieler und Ziel sind niedriger und etwas schmaler. Eigene Einstellungen bleiben.",
        },
    },
    {
        version = "1.0.7.57",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: flachere Rahmen|r – Spieler und Ziel haben wieder ihre normale Breite, sind aber niedriger und passen so ins Ornament. Eigene Einstellungen bleiben.",
        },
    },
    {
        version = "1.0.7.56",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: schmalere Rahmen|r – Spieler und Ziel passen jetzt in die Erhöhung der Leiste.",
            "|cff7C6CFFAddon-Knöpfe sichtbar|r – die Liste des Sammelknopfs liegt über allem und klappt in der Konsole nach links auf, statt unter dem Kalender zu verschwinden.",
        },
    },
    {
        version = "1.0.7.55",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: Rahmen eingebettet|r – die Leiste hebt sich in der Mitte flach an, Spieler, Ziel und Karte sitzen darin. Die Rahmen stehen fest auf dieser Erhöhung; der Begleiter sitzt kleiner links neben dem Spieler, das Ziel des Ziels rechts neben dem Ziel.",
            "|cff7C6CFFKonsole: Kartenknöpfe vorn|r – der Sammelknopf und die anderen Knöpfe im Bogen liegen über der Fassung, nicht mehr dahinter.",
        },
    },
    {
        version = "1.0.7.54",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: schlank|r – keine Schultern mehr. Spieler und Ziel sitzen direkt auf der Oberkante der Leiste, dicht an der Karte, das Porträt jeweils innen am Ring. Ohne Ziel bleibt die Seite einfach frei.",
        },
    },
    {
        version = "1.0.7.53",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: dezenter|r – Spieler und Ziel sind schmaler und stehen weiter von der Karte weg, die Schultern darunter sind niedriger und laufen nach beiden Seiten lang und flach aus, innen bis an den Ring. Eine selbst eingestellte Breite bleibt.",
        },
    },
    {
        version = "1.0.7.52",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: Schultern statt Platten|r – unter Spieler und Ziel steigt die Konsole außen flach aus der Leiste an und fällt innen zum Ring der Karte ab. Die Rahmen sitzen vorn auf der Schulter, beide Schultern sind immer da, auch ohne Ziel.",
            "|cff7C6CFFKonsole: Kartenknöpfe frei|r – im Bogen links stehen nur sichtbare Knöpfe, von oben nach unten; der Sammelknopf der Addons liegt nicht mehr unter dem Ring.",
            "|cff7C6CFFKonsole: Zierlinie ohne Bruch|r – die Linie läuft vom Mittelstück ohne Absatz in die Seitenteile weiter.",
        },
    },
    {
        version = "1.0.7.51",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: Platten schließen mit der Leiste ab|r – die Steinplatte unter Spieler und Ziel läuft außen in einem weichen Bogen in die Leiste aus und liegt hinter dem Ornament, statt darüber zu ragen. Beide Rahmen stehen näher an der Karte.",
            "|cff7C6CFFKonsole: Gebiet frei lesbar|r – Gebiet, Uhr und Layer stehen etwas höher und werden nicht mehr von Knöpfen der Karte verdeckt. Der Addon-Knopf des Spiels steht mit im Bogen der Kartenknöpfe, statt halb unter der Fassung. Hinter der runden Karte liegt kein eckiger Schatten mehr.",
        },
    },
    {
        version = "1.0.7.50",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: Platten ohne Lücke|r – die Steinplatte unter Spieler und Ziel reicht jetzt bis in die Leiste hinein, wo immer der Rahmen steht. Ohne Ziel verschwindet ihre Platte mit.",
            "|cff7C6CFFKonsole: Karte aufgeräumt|r – Gebiet, Uhr und Layer stehen über dem Ring, in der Karte bleiben nur die Koordinaten.",
        },
    },
    {
        version = "1.0.7.49",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole: Spieler und Ziel im Ornament|r – beide Rahmen liegen auf Zierplatten aus Stein, die zum Buckel hin in die Konsole auslaufen.",
            "|cff7C6CFFKonsole: Knöpfe an der Karte|r – im Bogen links um die Fassung, jeder auf einem runden Steinknopf. Uhr oben und Koordinaten unten stehen jetzt im Kreis.",
        },
    },
    {
        version = "1.0.7.48",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFFlugpunkt in der Nähe ohne Fehler|r – 1.0.7.47 meldete statt des großen Hinweises einen Fehler. Jetzt erscheint er wie gedacht groß in der Mitte.",
        },
    },
    {
        version = "1.0.7.47",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKonsole im Willkommens-Assistenten|r – das vierte Design steht jetzt mit eigenem Vorschaubild zur Auswahl.",
            "|cff7C6CFFEigenes Layout „WeintCodex-Konsole“|r – die Konsole bekommt im Bearbeitungsmodus ein eigenes Layout. Wer zwischen den Designs wechselt, behält beide; nach dem Neuladen wird das passende aktiv oder einmal angelegt.",
            "|cff7C6CFFFlugpunkt in der Nähe groß in der Mitte|r – wie die Erinnerung des Questpfeils, mit leisem Ton; im Chat steht er weiterhin.",
            "|cff7C6CFFNamensplaketten ohne Fehler|r – „SetPoint would result in anchor family connection“ beim Erscheinen einer Plakette ist behoben.",
        },
    },
    {
        version = "1.0.7.46",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFF/wcui prüfen sucht weiter nach dem stillen Berufslink|r – geprüft wird jetzt, ob ein Addon den Weg des Klicks verändert hat, was das Link-Fenster des Spiels zeigt und welche Fehler anderer Addons dabei auftreten.",
        },
    },
    {
        version = "1.0.7.45",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFF/wcui prüfen verfolgt Berufslinks|r – nach einem Klick steht unter „Berufe“, was das Spiel geantwortet hat und wer das Berufsfenster geschlossen hat. Der Hinweis im Chat behauptet nicht mehr, eine Seite geöffnet zu haben.",
        },
    },
    {
        version = "1.0.7.44",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFNeues Design „Konsole“|r – unten eine Konsole aus Stein mit Ornamenten: in der Mitte ein Buckel mit runder Fassung für die Minikarte, links und rechts je zwei Reihen Aktionsleisten in eingelassenen Schächten, Leiste 4 und 5 als Kästen außen, Spieler und Ziel neben der Mitte. Unter /wcui → Allgemein → Design der Oberfläche, danach neu laden und /wcui einrichten.",
            "|cff7C6CFFDebuffs an den Namensplaketten wieder frei|r – steht der Name über der Plakette, rücken die Symbole jetzt über ihn statt auf ihn.",
            "|cff7C6CFFBerufslinks im Chat nicht mehr stumm|r – öffnet das Spiel einen verlinkten Beruf nicht, nennt WeintCodex, was es vom Besitzer weiß (Fertigkeit und Rezepte, wenn er in der Gilde teilt), und öffnet die Seite „Berufe“.",
            "|cff7C6CFFSchlachtruf hält 3 Minuten|r – die Buffzeit zeigte noch die alten 2 Minuten.",
        },
    },
    {
        version = "1.0.7.43",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFSchlüsselbund für sich|r – die Schlüssel stehen nicht mehr in den Taschen. Die Taste des Schlüsselbunds oder der Knopf „Schlüssel“ im Taschenfenster zeigt sie allein.",
            "|cff7C6CFFDialoge bleiben lesbar|r – mit dem transparenten Aussehen waren etwa beim Stapel teilen „Okay“ und „Abbrechen“ kaum zu sehen. Fenster, die eine Entscheidung verlangen, sind jetzt immer deckend; alles andere bleibt so durchsichtig wie eingestellt.",
        },
    },
    {
        version = "1.0.7.42",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFMinikarte mit SpartanUI am richtigen Platz|r – sie sitzt wieder im Kreis des Kunstwerks statt darüber und bleibt dort, auch wenn SpartanUI sie neu ausrichtet.",
        },
    },
    {
        version = "1.0.7.41",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFMinikarte mit SpartanUI wieder da|r – findet SpartanUI keinen Platz für seine Minikarte, setzt WeintCodex sie dorthin, wo SpartanUI sie haben will.",
        },
    },
    {
        version = "1.0.7.40",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFF/wcui prüfen untersucht die Minikarte vollständig|r – woran jeder Rahmen hängt, ob die Anker im Kreis laufen, was SpartanUI eingestellt hat und welches Addon die Karte seit dem Einloggen verschoben oder versteckt hat.",
        },
    },
    {
        version = "1.0.7.39",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFMinikarte mit SpartanUI und Co.|r – WeintCodex verschiebt die Minikarte auch im Layout des Bearbeitungsmodus nicht mehr, wenn eine andere Oberfläche sie verwaltet.",
        },
    },
    {
        version = "1.0.7.38",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFDer Berufe-Planer sucht den günstigsten Weg über alle Punkte|r – Rezepte vom Lehrer und Händler mit Gebühr und Preis eingerechnet, statt Punkt für Punkt das gerade Billigste.",
            "|cff7C6CFFMaterial: Händler oder Auktionshaus, was billiger ist – oder selbst herstellen|r. Was du schon hast (Taschen, Bank, Twinks), zählt als bezahlt; die Einkaufsliste sagt, was noch fehlt und wo es das gibt.",
            "|cff7C6CFFMinikarte mit SpartanUI, ElvUI und Co.|r – verwaltet eine andere Oberfläche die Karte, lässt WeintCodex sie in Ruhe; /wcui prüfen sagt, wo sie steckt.",
            "|cff7C6CFFZiel wählbar und ein fester Weg|r – bis zum nächsten Rang oder ganz nach oben; der Weg bleibt derselbe, bis du „Neu berechnen“ klickst.",
        },
    },
    {
        version = "1.0.7.37",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFDer Schlüsselbund steht in den Taschen|r – als eigener Block mit allen Schlüsseln; bisher waren sie nirgends zu sehen.",
        },
    },
    {
        version = "1.0.7.36",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFKlassenquests für Zauber, die du schon kannst, gelten als erledigt|r – z. B. der Wichtel: je Volk gibt es eine eigene Quest, und wer sie in Dun Morogh gemacht hat, bekam bisher die aus Elwynn vorgeschlagen.",
        },
    },
    {
        version = "1.0.7.35",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFBuffs und HoTs an den Gruppenrahmen sind zu sehen – auch im Kampf|r. Das Spiel legte jedes Symbol ohne Größe an, und WeintCodex hat keine gesetzt: die Symbole waren da, aber 0 Pixel groß. Ab Werk zeigt die Reihe deine eigenen Buffs und HoTs.",
        },
    },
    {
        version = "1.0.7.34",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFF/wcui auren sagt mehr über die Gruppenrahmen|r – je Symbolreihe, was das Spiel nennt und was davon zu sehen ist, dazu die HoT-Felder. Damit lässt sich klären, warum HoTs fehlen.",
        },
    },
    {
        version = "1.0.7.33",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFDie Buffs in den Gruppenrahmen sind gefiltert|r – ab Werk nur, was du selbst wirken kannst (wie Erneuerung, Seelenstärke); Aufspüren von Kräutern, Mineralien und Co. erscheint nie. Einstellbar unter Gruppenrahmen → „Welche Buffs“.",
            "|cff7C6CFFHoT-Felder|r – die Zauberliste geht wieder so ans Spiel, wie es sie erwartet; ein Feld, das trotzdem nichts zeigt, liest außerhalb des Kampfes selbst.",
        },
    },
    {
        version = "1.0.7.32",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFHoT-Felder an den Gruppenrahmen zeigen wieder an|r – die Zauberliste ging falsch ans Spiel. Klappt es auf einem Client trotzdem nicht, liest das Feld wenigstens außerhalb des Kampfes selbst.",
        },
    },
    {
        version = "1.0.7.31",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFHoTs, Buffs und Debuffs an den Gruppenrahmen bleiben im Kampf sichtbar|r – bisher verschwanden sie dort oft, sobald ein HoT-Feld eingerichtet war.",
        },
    },
    {
        version = "1.0.7.30",
        date    = "18.11.2026",
        notes   = {
            "|cff7C6CFFDie Flugpunkt-Erinnerung kommt früher|r – schon, wenn ein noch nicht entdeckter Flugpunkt etwa 600 m entfernt ist, nicht erst vor dem Greifenmeister. Dafür einmal eine Flugkarte öffnen.",
        },
    },
    {
        version = "1.0.7.29",
        date    = "17.11.2026",
        notes   = {
            "|cff7C6CFFÜbergänge und Geistheiler sehen auf der Karte jetzt sauber aus|r – ein gemalter Pfeil in Laufrichtung, keine grünen Scheiben mehr darunter.",
            "|cff7C6CFFQuestziele auch dort, wo bisher keins stand|r – für über 1300 Quests zeigt die Questhilfe jetzt das Gebiet ihrer Ziele.",
            "|cff7C6CFFLehrer|r – vier Druidenzauber nennen jetzt das Talent, das sie voraussetzen.",
        },
    },
    {
        version = "1.0.7.28",
        date    = "17.11.2026",
        notes   = {
            "|cff7C6CFFDatenstand vom 17.11.|r – Quests (29 neu, 45 nicht mehr im Spiel, 214 berichtigt), Herkunft der Rezepte, Dungeonbeute, Fertigkeitsstufen der Berufe und der Eingang der Versunkenen Stadt.",
            "|cff7C6CFFDer Eingang des Scharlachroten Klosters liegt jetzt an der richtigen Seite|r – nach der Rückmeldung eines Spielers auf 81, 32 in Tirisfal.",
        },
    },
    {
        version = "1.0.7.27",
        date    = "17.11.2026",
        notes   = {
            "|cff7C6CFFNeue Symbole auf Weltkarte und Minikarte|r – Bank, Gasthaus, Briefkasten, Lehrer und Co. zeigen die Symbole, die das Spiel selbst im Aufspürmenü benutzt; Dungeoneingänge das Dungeon-Symbol des Spiels mit den Stufen darunter; Geistheiler, Schiffe und alles Übrige eigene gemalte Symbole statt Punkten.",
        },
    },
    {
        version = "1.0.7.26",
        date    = "17.11.2026",
        notes   = {
            "|cff7C6CFFFertige Quests zeigen ihr Fragezeichen auf der Minikarte auch, wenn du direkt davorstehst|r – bisher verschwand es unter deinem Pfeil.",
            "|cff7C6CFFDie Glitzerfarbe bleibt, auch wenn deine Fertigkeit noch zu niedrig ist|r – dann nur gedämpft statt grau-weiß.",
        },
    },
    {
        version = "1.0.7.25",
        date    = "17.11.2026",
        notes   = {
            "|cff7C6CFFKeine Sonderquests mehr als „Neue Quest“|r – Belohnungs-, Wochen- und Ereignisquests ohne bekannte Stufe erscheinen nicht mehr auf Karte und Minikarte.",
        },
    },
    {
        version = "1.0.7.24",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFDie Farben des Glitzerns kommen jetzt durch|r – bisher sah jede Farbe fast weiß aus.",
        },
    },
    {
        version = "1.0.7.23",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFDas Glitzern an Kräutern und Erz hat jetzt sechs Effekte|r – Funken, Schein, Lichtsäule, Ring, Leuchtfeuer und Wirbel, dazu Stärke und Größe frei wählbar.",
            "|cff7C6CFFEigene Farben|r – Gold, deine Klassenfarbe oder je eine eigene Farbe für Kräuter und für Erz.",
            "|cff7C6CFFDer Reittier-Ring bleibt voll|r – nach dem Aufsitzen oder drinnen war er auf einmal leer, bis zum Neuladen.",
            "|cff7C6CFFRuhigere Bewegung und Vorschau|r – auf Wunsch dreht und pulsiert es langsamer, und ein Knopf zeigt den Effekt mitten auf dem Bildschirm, ohne dass ein Kraut in der Nähe sein muss.",
        },
    },
    {
        version = "1.0.7.22",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFDas Glitzern an Kräutern und Erz ist neu gezeichnet|r – ein weicher Schein am Boden mit drehenden Schwaden, ein funkelnder Kern, eine Lichtsäule mit sanften Enden, bei „sehr kräftig“ dazu ein Ring mit Kometen und Wellen. Keine harten Kanten mehr.",
            "|cff7C6CFFRuhigere Herkunftshinweise|r – statt „unbestätigt“ und „Wissensstand aus der Beta“ steht jetzt „von Spielern gesammelt“; was im Spiel gezählt wurde, wie die Dropchancen, braucht keinen Hinweis mehr.",
            "|cff7C6CFFReittiere im Ring rufen jetzt wirklich|r – loslassen über dem Reittier ruft es; bisher passierte nichts.",
            "|cff7C6CFFReparieren aus der Gildenbank ist ab Werk aus|r – wer es will, schaltet es unter Komfort → Alltag ein.",
        },
    },
    {
        version = "1.0.7.21",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFKeine Fehlermeldung mehr nach dem Ladebildschirm im Kampf|r – die Schmuckleiste und andere geschützte Leisten werden erst nach dem Kampf an ihren Platz gerückt.",
        },
    },
    {
        version = "1.0.7.20",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFNach dem Flüstern wieder normal in die Gilde schreiben|r – öffnet Enter den Messenger, bringt dich ein zweites Enter (ohne Text) in die normale Chatzeile. Auch Esc im Messenger gibt Enter wieder an den Chat zurück.",
        },
    },
    {
        version = "1.0.7.19",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFDie Minikarte lässt sich bis ganz an den Bildschirmrand ziehen|r – im Gestaltungsmodus hielt vorher der leere Rand unter der Karte sie ein Stück zu hoch.",
        },
    },
    {
        version = "1.0.7.18",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFEnter öffnet den Messenger wieder|r – hast du gerade aus dem Messenger geflüstert, bringt dich das nächste Enter zurück ins Gespräch, auch wenn noch keine Antwort kam. Schreibst du zwischendurch in den normalen Chat, gehört Enter wieder dem Chat.",
        },
    },
    {
        version = "1.0.7.17",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFAktionsleisten: du bestimmst, wo Knopf 1 steht|r – oben oder unten, links oder rechts. Mit „Unten links“ liegen bei drei Reihen 1–4 unten, 5–8 in der Mitte und 9–12 oben. Je Leiste unter Aktionsleisten → Leisten.",
        },
    },
    {
        version = "1.0.7.16",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFDas Glitzern blendet sanft ein|r – über gut eine Sekunde, Lichtsäule und Schein wachsen dabei aus der Mitte; beim Weggehen verglimmt es, statt einfach zu verschwinden.",
        },
    },
    {
        version = "1.0.7.15",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFKräuter und Erz glitzern viel kräftiger|r – mehr als doppelt so viele Funken, eine Lichtsäule und ein Schein am Boden; auf „Sehr kräftig“ dazu ein pulsierender Ring. Einstellbar unter Komfort → Glitzern.",
        },
    },
    {
        version = "1.0.7.14",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFNach dem Wiederbeleben wieder in Farbe|r – im Gruppenrahmen „Plastisch“ blieb der Lebensbalken nach einem Tod schwarz, obwohl der Spieler wieder lebte.",
        },
    },
    {
        version = "1.0.7.13",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFRezepte zeigen, wer sie lernen kann|r – über Plänen, Mustern und Formeln steht je Charakter mit dem Beruf: gelernt, kann es lernen, oder welche Fertigkeit noch fehlt. War das Berufsfenster eines Charakters noch nie offen, steht dort „noch nicht gelesen“ statt einer Vermutung.",
        },
    },
    {
        version = "1.0.7.12",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFRechtsklick in den Chat schreibt an die Gilde|r – die Eingabe öffnet sich gleich im Gildenchat. Rechtsklick auf Namen und Links bleibt wie gewohnt; abschaltbar unter Chat → Allgemein.",
        },
    },
    {
        version = "1.0.7.11",
        date    = "16.11.2026",
        notes   = {
            "|cff7C6CFFStadtwachen nennen wieder alle Ziele|r – im Gespräch fehlten ab der zwölften Antwort Klassen- und Berufslehrer.",
        },
    },
    {
        version = "1.0.7.10",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFDein Falke zeigt seine Sekunden nur noch einmal|r – die Reihe „Beschwörungen“ hatte die Zahl der Uhr und die eigenen Sekunden übereinander. Sie folgt jetzt auch „Restzeit in Zahlen“.",
            "|cff7C6CFFDebuff-Restzeit reagiert sofort auf den Schalter|r – auch mitten im Kampf, und „/wcui debuffs“ wirft im Kampf keinen Fehler mehr.",
        },
    },
    {
        version = "1.0.7.9",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFDebuffs mit genau einer Restzeit|r – in der Mitte des Symbols, und sie folgt „Restzeit in Zahlen“ wie alle anderen Reihen.",
        },
    },
    {
        version = "1.0.7.8",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFEigene Debuffs mit genau einer Restzeit|r – das Feld des Spiels brachte eine eigene Zahl mit; jetzt steht nur noch eine da.",
            "|cff7C6CFF„Restzeit in Zahlen“ gilt für alle Reihen|r – auch für eigene Reihen und die Debuffs, nicht nur für die untere.",
        },
    },
    {
        version = "1.0.7.7",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFAuch die übrigen Aurensymbole zeigen ihre Restzeit nur einmal|r – Debuff-Reihe, Buffs und Rahmen hatten noch eine zweite, um eine Sekunde versetzte Zahl.",
        },
    },
    {
        version = "1.0.7.6",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFDebuffs zeigen ihre Restzeit nur noch einmal|r – vorher stand die Zahl doppelt auf dem Symbol.",
        },
    },
    {
        version = "1.0.7.5",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFDein Pfeil auf der Minikarte bleibt frei|r – Stadt-, Quest- und Sammelsymbole direkt um dich herum werden ausgeblendet, damit sie den Spielerpfeil nicht mehr verdecken.",
            "|cff7C6CFFMinikarte ruhiger|r – dort stehen von den Städten nur noch Bank, Auktionshaus, Briefkasten, Gasthaus und Reparieren.",
        },
    },
    {
        version = "1.0.7.4",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFStadt-Pins vereinzeln sich beim Reinzoomen|r – je näher du auf der Weltkarte heranscrollst, desto mehr Pins stehen einzeln an ihrem Platz.",
            "|cff7C6CFFStädte auch auf der Minikarte|r – Bank, Briefkasten, Reparieren und Co. in deiner Nähe, dicht beieinander mit Zahl; Maus darauf zeigt, was es ist. Abschaltbar unter Karte (erweitert).",
        },
    },
    {
        version = "1.0.7.3",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFStädte auf der Karte aufgeräumt|r – Dienste, die dicht beieinander liegen, teilen sich jetzt einen Pin mit einer Zahl; fährst du darüber, steht alles im Tooltip. Die Symbole sind rund und kleiner, Berufslehrer ab Werk aus (lassen sich im Filter oben rechts wieder anhaken).",
        },
    },
    {
        version = "1.0.7.2",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFStädte auf der Karte lesbar|r – jede Art hat jetzt ihr eigenes Symbol (Amboss, Brief, Münzen …), und ein neuer Knopf oben rechts auf der Weltkarte lässt dich an- und abhaken, was du sehen willst. Ab Werk ohne Gemischtwaren-, Handwerks-, Essens-, Reagenzien- und Munitionshändler.",
            "|cff7C6CFFTaschendiebstahl in Grün|r – was du gestohlen hast, steht jetzt groß in der Bildschirmmitte, wo bei Fehlschlag die rote Meldung erscheint.",
        },
    },
    {
        version = "1.0.7.1",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFDebuffs am Ziel werden angezeigt|r – die Felder der eigenen Debuffs zeigen jetzt, was liegt, mit Restzeit. Kennt WeintCodex die Nummer eines Debuffs auf Forever noch nicht, lernt es sie, sobald du ihn außerhalb des Kampfes auf ein Ziel wirkst. Stand prüfen: /wcui debuffs.",
        },
    },
    {
        version = "1.0.7.0",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFDas große Paket|r – viele neue Helfer, alle ab Werk aus, damit deine Oberfläche bleibt, wie du sie eingerichtet hast. Einschalten: Abklingzeitmanager → Erweitert (Kampfhelfer, Leisten, Einstimmungen), Komfort → Helfer, Komfort → Karte, Komfort → Auktionshaus, Erinnerungen → Buffzeiten (Falken).",
            "|cff7C6CFFDeine Debuffs im Blick|r – der Abklingzeitmanager hat eine neue Reihe mit festen Feldern für die Debuffs deiner Klasse (Schlangenbiss, Verderbnis, Rüstung zerreißen …): liegt er auf dem Ziel, siehst du ihn mit Restzeit, fehlt er, erscheint er abgedunkelt – auch im Kampf. Welche Felder, und ob Fehlende rot hervorgehoben werden, stellst du im Menü der Reihe ein.",
            "|cff7C6CFFGCD-Leiste|r – die globale Abklingzeit als schmale Leiste unter deinen wichtigsten Zaubern.",
            "|cff7C6CFFCo-Tank-Rahmen|r – bist du Tank, siehst du den anderen Tank mit Leben und seinen Debuffs.",
            "|cff7C6CFFAbklingzeit an der Maus|r – auf Wunsch: drückst du etwas, das noch abklingt, stehen Symbol, Name und Restzeit kurz an der Maus. Ab Werk aus.",
            "|cff7C6CFFFalken in eigener Reihe|r – die Laufzeiten der Falken stehen getrennt von den Aspekten, der zweite Falke setzt die Uhr des ersten nicht mehr neu.",
            "|cff7C6CFFGruppenrahmen|r – der Name bleibt auf allen Klassen weiß mit Schatten.",
            "|cff7C6CFFSwing-Timer|r – eine Leiste je Waffe bis zum nächsten automatischen Schlag, mit der Dauer, die das Spiel selbst meldet.",
            "|cff7C6CFFAusrüstungssets und Schmuckleiste|r – deine Sets als Leiste zum Anklicken (im Kampf wartet der Wechsel bis danach), „+“ speichert, was du trägst; deine beiden Schmuckstücke zum Benutzen, Rechtsklick legt anderen Schmuck an.",
            "|cff7C6CFFLeichter verkaufen|r – neben dem Auktionshaus stehen deine Taschen, die wertvollsten zuerst; ein Klick legt den Gegenstand in den Verkauf (Komfort → Auktionshaus). Auf Wunsch setzt WeintCodex den Preis 1 Silber unter das günstigste fremde Angebot (Komfort → Auktionshaus, ab Werk aus).",
            "|cff7C6CFFDie richtigen Berufslehrer|r – welcher Lehrer dir den nächsten Rang beibringt, stimmt jetzt für Forever: bei über der Hälfte der Lehrer war bisher der Stand aus Classic hinterlegt. Grün steht, wer deinen nächsten Rang lehrt, der nächstgelegene oben.",
            "|cff7C6CFFLehrer: Zauber aus Quests|r – die Lehrerseite zeigt jetzt auch, was du nicht beim Lehrer, sondern als Belohnung einer Quest lernst.",
            "|cff7C6CFFNadel am Bildschirmrand|r – liegt dein Ziel außerhalb des Bildschirms, zeigt ein Pfeil um die Mitte herum die Richtung, statt dass die Nadel verschwindet. Ein Wegpunkt, den du auf der Weltkarte setzt, wird jetzt gleich verfolgt.",
            "|cff7C6CFFTalentplaner|r – mit /wcui talente planst du deine Talente Punkt für Punkt nach den Regeln des Spiels, speicherst mehrere Builds, teilst sie als Text und lässt dir beim Leveln das nächste Talent laut Plan nennen.",
            "|cff7C6CFFVerbrauchsleiste|r – Tränke, Elixiere, Fläschchen, Essen und Verbände aus deinen Taschen zum Anklicken, mit Anzahl und Abklingzeit.",
            "|cff7C6CFFEinstimmungen|r – für Maraudon, Schwarzfelstiefen, Scholomance, Obere Schwarzfelsspitze, Geschmolzenen Kern und Onyxias Hort zeigt ein kleiner Kasten den nächsten Schritt der Questkette; ein Klick setzt den Questpfeil.",
            "|cff7C6CFFAuktionshaus: Meine Auktionen und Einkaufsliste|r – deine Auktionen mit Hinweis, wenn sie unterboten sein könnten, Zurückziehen per Klick; Rezepte kommen auf der Berufsseite auf die Einkaufsliste, am Auktionshaus siehst du, was noch fehlt.",
            "|cff7C6CFFFeldbuch und Ruf-Belohnungen|r – Fische, Kräuter und Gerichte nennen im Tooltip, wo es sie gibt und wie man das Rezept lernt; Belohnungen der Fraktionen zeigen Rufstufe und Preis. Alles als Liste: /wcui feldbuch und /wcui ruf.",
            "|cff7C6CFFDruiden-Mana, Fokus-Zauberleiste, Tarnungserinnerung|r – drei kleine Helfer, einzeln abschaltbar beim Abklingzeitmanager.",
            "|cff7C6CFFLehrer mit echten Preisen und Dämonenbüchern|r – warst du einmal beim Lehrer, zeigt die Lehrerseite seine Preise (mit deinem Rabatt); Hexenmeister sehen die Bücher, die ihr gerufener Dämon noch lernen kann.",
            "|cff7C6CFFStädte auf der Weltkarte|r – auf Wunsch Punkte für Händler, Reparieren, Lehrer, Bank, Auktionshaus, Gasthaus und Briefkästen (Komfort → Karte, unter „Erweitert“).",
            "|cff7C6CFFNeue Komfortseite „Helfer“|r – Fadenkreuz, Mausring, Kampftimer, Mana der Heiler, Zauber-Warteschlange, Beute-Feed, Schließkassetten im Tooltip, Erinnerung an unentdeckte Flugpunkte und ein Zähler für neue Instanzen je Stunde – alles ab Werk aus.",
            "|cff7C6CFFGruppe betrachten|r – /wcui inspekt zeigt Stufe und Gegenstandsstufe aller in deiner Gruppe.",
            "|cff7C6CFFDungeons auf aktuellem Stand|r – Beute der Shaper's Terrace und weiterer Bosse, über 150 zusätzliche Questangaben und ein weiterer Kräuterfundort.",
        },
    },
    {
        version = "1.0.6.26",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFZweiter Falke ohne Verwechslung|r – beschwörst du einen zweiten Falken, läuft die Uhr des ersten weiter, statt neu zu starten.",
            "|cff7C6CFFFalken in eigener Reihe|r – die Laufzeiten der Falken stehen getrennt von den Aspekten und lassen sich im Gestaltungsmodus als „Beschwörungen“ frei verschieben.",
        },
    },
    {
        version = "1.0.6.25",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFPriester wieder lesbar|r – Name und Leben stehen wieder weiß mit schwarzem Schatten, wie bei allen anderen Klassen.",
        },
    },
    {
        version = "1.0.6.24",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFJeder Falke mit eigener Uhr|r – sind zwei Falken unterwegs, zeigen die Buffzeiten zwei Symbole, jedes mit seinen verbleibenden Sekunden.",
            "|cff7C6CFFLesbare Gruppenrahmen auf hellen Klassen|r – auf dem Priester stehen Name und Leben jetzt dunkel statt weiß auf weiß, und „Belebt …“ wird nicht mehr abgeschnitten.",
        },
    },
    {
        version = "1.0.6.23",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFFalke beschwören wird jetzt angezeigt|r – Jäger sehen in der Reihe der Buffzeiten ein Symbol mit den verbleibenden Sekunden des Falken, bei zwei Falken mit „×2“. In der letzten Fassung fehlte er noch.",
            "|cff7C6CFFRuhigere Gruppenrahmen|r – der Glanz auf „Plastisch“ ist dezenter, Rolle und Krone sind größer und schwarz umrandet, damit sie auf jeder Klassenfarbe erkennbar sind.",
        },
    },
    {
        version = "1.0.6.22",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFGruppenrahmen mit Tiefe|r – neues Aussehen „Plastisch“ ab Werk: Balken in Klassenfarbe mit Verlauf, Glanz oben, Schatten unten und Kanten, sodass jeder Rahmen gewölbt wirkt. „Dunkel“ und „Klassenfarbe“ bleiben unter Gruppenrahmen → Aussehen wählbar.",
            "|cff7C6CFFFalke beschwören im Blick|r – Jäger sehen in der Reihe der Buffzeiten ein Symbol mit den verbleibenden Sekunden des Falken, bei zwei Falken mit „×2“.",
        },
    },
    {
        version = "1.0.6.21",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFGruppenrahmen in neuem Look|r – dunkle Balken, das fehlende Leben leuchtet in der Klassenfarbe auf, der Name steht in Klassenfarbe oben links, das Leben oben rechts. Rolle und Krone ohne Plakette, ein feiner Rand um dein Ziel, Tote und Offline deutlich abgedunkelt. Der klassische Balken in Klassenfarbe bleibt unter Gruppenrahmen → Aussehen wählbar.",
        },
    },
    {
        version = "1.0.6.20",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFNeue Gruppen- und Schlachtzugsrahmen|r – ab jetzt eigene Rahmen statt der des Spiels, gebaut für Heiler: bis zu vier HoT-Felder je Rahmen an frei wählbaren Plätzen (auch im Kampf, alle Ränge), ein farbiger Ring, wenn jemand etwas trägt, das du bannen kannst, Sortierung nach Gruppe, Rolle, Klasse oder Name und auf Wunsch ein eigener Rahmen für die Tanks.",
            "|cff7C6CFFKlickzauber auf allen Maustasten|r – auf den neuen Rahmen wirken Links, Rechts, Mitte, Seitentasten und Mausrad zuverlässig auf den Spieler unter der Maus. Einstellen unter Komfort → Klickzauber.",
            "|cff7C6CFF„Name kopieren“ ohne Fehlermeldung|r – im Menü, das WeintCodex öffnet (z. B. Rechtsklick im Flüsterfenster), sperrt das Spiel das Kopieren; jetzt erscheint stattdessen ein Fenster mit dem Namen zum Kopieren.",
            "|cff7C6CFFGenauere Fehlerberichte|r – ein Bericht nennt jetzt auch die Lage im Moment des Fehlers (Kampf, Instanz, Gruppe, offene Fenster) und die letzten Schritte davor. So lässt sich ein Fehler finden, ohne zu raten. Namen anderer Spieler und Chat bleiben draußen.",
            "|cff7C6CFFVorschau|r – „/wcui gruppentest 20“ zeigt eine Beispielgruppe mit 5, 10, 20 oder 40 Spielern, damit du ohne Gruppe einstellen kannst. Die Rahmen des Spiels bleiben unter Gruppenrahmen → Allgemein wählbar.",
        },
    },
    {
        version = "1.0.6.19",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFKein Fehler mehr beim Wechseln der Chatreiter|r („secret number value“ aus der Eingabezeile) – die Kopfzeile der Eingabe („Sagen:“, „An …:“) behält dafür die Schrift des Spiels.",
        },
    },
    {
        version = "1.0.6.18",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber auf Seitentasten, zweiter Anlauf|r – fährt die Maus über einen Gruppenrahmen, liegt der Zauber für Maustaste 3 bis 12 jetzt direkt auf der Taste, auch im Kampf. Die Rahmen des Spiels nehmen diese Tasten selbst nicht an.",
        },
    },
    {
        version = "1.0.6.17",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber auf den Seitentasten der Maus|r – die Gruppenrahmen des Spiels nahmen nur Links- und Rechtsklick an; ein Zauber auf Maustaste 3 bis 12 kam dort nie an und landete bei dir. Jetzt erreicht jede Maustaste den Rahmen.",
            "|cff7C6CFFAutomark fragt wieder|r – fehlt eine Markierung oder ist sie verschwunden, kommt die Abfrage erneut; hat niemand eine Rolle, sagt Automark das im Chat. „/wcui markieren“ fragt jederzeit noch einmal.",
        },
    },
    {
        version = "1.0.6.16",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber „überall“ auch auf den Rahmen|r – eine Maustaste, die überall zaubert, wirkt beim Klick auf einen Gruppenrahmen jetzt auf diesen Spieler.",
            "|cff7C6CFF„/wcui klick“|r nennt alle Maustasten des Rahmens und was jede Tasten-Belegung wirklich auslöst.",
        },
    },
    {
        version = "1.0.6.15",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber landen beim angeklickten Rahmen|r – auch ohne Zusatztaste wirkt ein Klickzauber jetzt ausdrücklich auf den Spieler unter der Maus. Bisher konnte das Spiel ihn auf dich selbst umlenken, etwa Segen des Schutzes auf einer Seitentaste der Maus.",
        },
    },
    {
        version = "1.0.6.14",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFTaschen|r – die Zeile über den freien Plätzen läuft nicht mehr in den Nachbarblock; in welcher Tasche sie liegen, zeigt jetzt der Tooltip über „Leer“.",
        },
    },
    {
        version = "1.0.6.13",
        date    = "15.11.2026",
        notes   = {
            "|cff7C6CFFTaschen: freie Plätze ehrlicher|r – „Leer“ nennt jetzt, in welcher Tasche die freien Plätze liegen, und die Reagenzientasche (nimmt nur Handwerksmaterial) steht als eigener Block statt unter „Leer“.",
        },
    },
    {
        version = "1.0.6.12",
        date    = "14.11.2026",
        notes   = {
            "|cff7C6CFFKeine Fehlermeldung mehr beim Antworten im Flüsterfenster|r („Blockiert: UNKNOWN()“) – lässt das Spiel WeintCodex nicht selbst flüstern, landet dein Text wie bisher in der Chatzeile und Enter sendet; das Fehlerfenster bleibt dabei zu.",
        },
    },
    {
        version = "1.0.6.11",
        date    = "14.11.2026",
        notes   = {
            "|cff7C6CFFBosskämpfe nennen die Wirkung|r – hinter dem Namen einer Fähigkeit steht jetzt, was sie tut: Furcht, Rückstoß, Betäubung, Stille, Raserei und mehr. Was dich aus dem Spiel nimmt oder wegschiebt, erscheint zusätzlich groß in der Mitte, und zum Pull kommt eine Zeile mit dem, was dieser Boss kann. Abschaltbar unter Bosskämpfe.",
            "|cff7C6CFFDungeonkompendium|r – die Fähigkeiten eines Bosses tragen dieselbe Kennzeichnung.",
        },
    },
    {
        version = "1.0.6.10",
        date    = "14.11.2026",
        notes   = {
            "|cff7C6CFF„/wcui dungeonkarte“|r – zeigt in einem Dungeon, was das Spiel dort über Ort und Position herausgibt, zum Kopieren. Damit prüfen wir, ob die Dungeonkarte deine Position oder wenigstens die richtige Ebene zeigen kann.",
        },
    },
    {
        version = "1.0.6.9",
        date    = "14.11.2026",
        notes   = {
            "|cff7C6CFFKarten für fünf weitere Dungeons|r – The Drowned City, Krol'dok Stronghold, Alcaz Island Prison, Blackmaw Hold und Shaper's Terrace zeigen jetzt eine Karte, mit allen Ebenen. Zeichnungen von Santiago Reyes, keine Karten des Spiels.",
        },
    },
    {
        version = "1.0.6.8",
        date    = "14.11.2026",
        notes   = {
            "|cff7C6CFFQuests der neuen Dungeons|r – Krol'dok Stronghold, Alcaz Island Prison, Blackmaw Hold und Shaper's Terrace zeigen jetzt ihre Quests mit Geber und Abgabeort; dazu fehlende Quests in 14 weiteren Dungeons (46 insgesamt), etwa in der Ausgrabungsstätte, der Versunkenen Stadt und den Schwarzfelstiefen.",
            "|cff7C6CFFErinnerung an Klassenbuffs|r – Arkane Brillanz, Gebet der Seelenstärke, Gabe der Wildnis und die Großen Segen zählen wie der einfache Buff. Weist das Spiel deinen Buff ab, weil ein stärkerer anliegt (etwa vom Lagerfeuer), schweigt die Erinnerung, bis der endet.",
        },
    },
    {
        version = "1.0.6.7",
        date    = "14.11.2026",
        notes   = {
            "|cff7C6CFF„Blockiert“-Meldungen aus der Weltkarte|r – die Karte öffnet sich per Rechtsklick auf die Minikarte und per Klick auf die Koordinaten jetzt über den Kartenknopf des Spiels, und die Zielmarke im Raum setzt ihren Wegpunkt, ohne dass die Karte dabei mitläuft. Nach dem Update einmal neu laden.",
            "|cff7C6CFFRechtsklick auf die Minikarte im Kampf|r pingt jetzt wie im Spiel, statt nichts zu tun.",
            "|cff7C6CFF„/wcui karte“|r zeigt, ob und wodurch die Weltkarte gestört ist – steht auch automatisch im Fehlerbericht.",
        },
    },
    {
        version = "1.0.6.6",
        date    = "14.11.2026",
        notes   = {
            "|cff7C6CFFKeine Fehlermeldung mehr beim Öffnen der Weltkarte|r („Blockiert: SetPassThroughButtons“) – dafür lässt sich die Weltkarte nicht mehr verschieben, sie steht wieder dort, wo das Spiel sie hinstellt.",
        },
    },
    {
        version = "1.0.6.5",
        date    = "14.11.2026",
        notes   = {
            "|cff7C6CFFSammel-Atlas: Fundstellen aus Höhlen und Minen auf der Gebietskarte|r – eigene wie von der Gilde. Bisher fehlten sie dort; schon gespeicherte werden beim ersten Öffnen der Karte umgezogen.",
            "|cff7C6CFFSammeln auf höherem Rang|r wird jetzt auch erkannt.",
        },
    },
    {
        version = "1.0.6.4",
        date    = "14.11.2026",
        notes   = {
            "|cff7C6CFFKein Ruckler mehr nach dem Kampf|r – was im Kampf warten musste, lief danach teils hundertfach hintereinander. Jetzt nur noch einmal.",
            "|cff7C6CFF„/wcui speicher“ ohne Fehlermeldung|r am Ende der Ausgabe.",
        },
    },
    {
        version = "1.0.6.3",
        date    = "14.11.2026",
        notes   = {
            "|cff7C6CFFRuckler aufspüren|r – „/wcui speicher“ nennt jetzt auch die längsten Einzelaufrufe. Kurz vor Kampfende eingeben und die Zeile „Längste Einzelaufrufe“ melden.",
        },
    },
    {
        version = "1.0.6.2",
        date    = "13.11.2026",
        notes   = {
            "|cff7C6CFFEingänge für Krol'dok Stronghold, Alcaz Island Prison und Blackmaw Hold|r – auf der Weltkarte und im Kompendium wie bei den anderen Dungeons; der Eingang von Shaper's Terrace liegt jetzt richtig am Nordrand von Un'Goro.",
        },
    },
    {
        version = "1.0.6.1",
        date    = "13.11.2026",
        notes   = {
            "|cff7C6CFFDungeonkompendium komplett bebildert|r – jeder Dungeon und jeder Boss hat jetzt ein eigenes Bild.",
            "|cff7C6CFFBosse für Krol'dok Stronghold, Alcaz Island Prison und Blackmaw Hold|r – mit ihrer Beute; dazu zwei neue Gegner in der Drowned City und Beute für Shaper's Terrace.",
            "|cff7C6CFFMehr Quests auf der Karte|r – über 600 neue Quests in der Questhilfe, dazu neue Fundorte für Rezepte.",
            "|cff7C6CFFBosskämpfe erkennen die neuen Forever-Bosse|r – Siege und Bestzeiten zählen jetzt auch dort.",
        },
    },
    {
        version = "1.0.6.0",
        date    = "13.11.2026",
        notes   = {
            "|cff7C6CFFDurchsicht des ganzen Addons|r – keine neue Funktion, keine geänderte: geprüft, aufgeräumt, neue Zählung 1.0.6.",
        },
    },
    {
        version = "1.0.5.69",
        date    = "13.11.2026",
        notes   = {
            "|cff7C6CFFSchaden und Heilung an dir als schwebende Zahl|r – neu und ab Werk aus: Einstellungen, Alltag, Seite „Anzeigen“. Rot, was du abbekommst, grün, was dich heilt.",
            "|cff7C6CFFErinnerung: Suche aus|r – kannst du Kräuter- oder Mineraliensuche und läuft keine, sagt WeintCodex Bescheid.",
            "|cff7C6CFFErinnerung: dein Buff fehlt jemandem|r – verliert ein Gruppenmitglied Mal der Wildnis, Arkane Intelligenz oder Seelenstärke, steht sein Name da.",
            "|cff7C6CFFDer Wechsel der Suche schaltet sich nicht mehr ab|r – bewirkt er dreimal nichts, macht er eine Minute Pause und versucht es wieder.",
        },
    },
    {
        version = "1.0.5.68",
        date    = "13.11.2026",
        notes   = {
            "|cff7C6CFFZorn der Gerechtigkeit erinnert auch im Dungeon|r – läuft ein Buff ab, den du selbst gewirkt hast, kommt die Erinnerung jetzt auch mitten im Kampf.",
        },
    },
    {
        version = "1.0.5.67",
        date    = "12.11.2026",
        notes   = {
            "|cff7C6CFFBestand zählt nicht mehr doppelt|r – was in einer zusätzlichen Tasche liegt, stand auch als Bank da. Öffne einmal die Bank, dann stimmt die Zahl.",
            "|cff7C6CFFErinnerungen prüfen|r – /wcui erinnerungen prüfen zeigt je Regel, was gerade erkannt wird: gelernt, Rolle, Buff.",
        },
    },
    {
        version = "1.0.5.66",
        date    = "12.11.2026",
        notes   = {
            "|cff7C6CFFSchöneres Glitzern an Kräutern und Erz|r – viele kleine Lichtpunkte steigen auf und verglimmen, dazwischen blitzt es kurz auf, wie beim Questgeber.",
        },
    },
    {
        version = "1.0.5.65",
        date    = "12.11.2026",
        notes   = {
            "|cff7C6CFFKein falscher Höhenunterschied mehr|r – der Questpfeil nennt keine Hunderte Meter Höhe mehr, wenn das Ziel direkt vor dir liegt.",
        },
    },
    {
        version = "1.0.5.64",
        date    = "12.11.2026",
        notes   = {
            "|cff7C6CFFDer Questpfeil kippt|r – liegt das Ziel höher, richtet sich die Spitze auf; liegt es tiefer, senkt sie sich.",
        },
    },
    {
        version = "1.0.5.63",
        date    = "12.11.2026",
        notes   = {
            "|cff7C6CFFQuest am Pfeil wählen|r – ein Klick auf den Questpfeil öffnet deine Quests, die nächste zuerst; wähle dort, wohin er zeigen soll.",
            "|cff7C6CFFErst alles erledigen, dann abgeben|r – neuer Schalter am Questpfeil: Abgaben kommen erst, wenn im Gebiet nichts Offenes mehr liegt.",
            "|cff7C6CFFDer Pfeil bleibt ruhig neben dem Weg|r – läufst du ein paar Meter neben der Route, zeigt er nicht mehr zurück, und er dreht weich statt zu springen.",
            "|cff7C6CFFHöher oder tiefer|r – der Pfeil sagt aus der Geländekarte, ob das Ziel über oder unter dir liegt; der kleine Pfeil daneben steigt oder sinkt dazu.",
            "|cff7C6CFFSymbole vor den Quests|r – der Questpfeil schaltet die Spieleinstellung ein, an der die runden Symbole in der Zielverfolgung hängen.",
            "|cff7C6CFFRubrik Lagerfeuer|r – ein Knopf auf der Seite Berufe zeigt die Lagergegenstände aller Berufe mit Fertigkeit und Fundort.",
        },
    },
    {
        version = "1.0.5.62",
        date    = "12.11.2026",
        notes   = {
            "|cff7C6CFFBaupläne mit deutschen Fundorten|r – Schemenzahn, Reliktwächter und Instabile Schildwache heißen jetzt auch so.",
        },
    },
    {
        version = "1.0.5.61",
        date    = "12.11.2026",
        notes   = {
            "|cff7C6CFFFürs Lagerfeuer|r – jeder Beruf zeigt oben seine drei Lagergegenstände mit Fertigkeit und Herkunft; die stärkere Fassung ist ein eigenes Rezept.",
            "|cff7C6CFFRezeptsuche in eigener Zeile|r – das Suchfeld überdeckt „Alle zeigen“ nicht mehr.",
        },
    },
    {
        version = "1.0.5.60",
        date    = "12.11.2026",
        notes   = {
            "|cff7C6CFFRezeptsuche über alle Berufe|r – auf der Seite Berufe ein Suchfeld: jeder Treffer nennt Beruf und Herkunft (Lehrer, Händler mit Preis, Beute, Quest), ein Klick zeigt die Details mit Pfeil.",
        },
    },
    {
        version = "1.0.5.59",
        date    = "12.11.2026",
        notes   = {
            "|cff7C6CFFZorn der Gerechtigkeit erinnert den Schutzpaladin|r – die Talentpunkte werden richtig gelesen; die Liste der Erinnerungen sagt „nur Paladin als Tank“.",
        },
    },
    {
        version = "1.0.5.58",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFKein Fehler mehr beim Antworten im Dungeon|r – ist die Chatzeile offen, nimmt das Flüsterfenster ihr im Kampf und in Instanzen nicht mehr die Eingabe weg.",
        },
    },
    {
        version = "1.0.5.57",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFSegen-Knopf zählt richtig|r – ist ein Segen kürzer als „Neu segnen ab Restzeit“, meldet der Knopf ihn nicht mehr gleich nach dem Segnen als fehlend.",
        },
    },
    {
        version = "1.0.5.56",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFRänge ohne Lehrer gleich oben|r – die Lehrerkarte sagt zuerst, welche Ränge Buch oder Quest sind; ist es dein nächster, steht er ganz oben.",
        },
    },
    {
        version = "1.0.5.55",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFKräuter und Erze sagen, ab wann|r – im Tooltip „Sammeln: Kräuterkunde ab 70“, grün oder rot nach deiner Fertigkeit.",
            "|cff7C6CFFMehr Platz für die Lehrer|r – auf der Berufe-Seite ist die rechte Spalte schmaler, die Lehrerliste breiter und luftiger.",
        },
    },
    {
        version = "1.0.5.54",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFJedes Rezept mit Herkunft|r – Händler mit Preis und Lage, Gegner mit Dropchance, Bosse, Quests mit Geber und Pfeil, Ruf; Kosten beim Lehrer.",
            "|cff7C6CFFRänge und Lehrer vollständiger|r – Preis der Rangbücher, Quest-Ränge mit ihrem Lehrer, fehlende Lehrer ergänzt, Materialien vom Händler gekennzeichnet.",
        },
    },
    {
        version = "1.0.5.53",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFBerufe-Seite aufgeräumt|r – Lehrer mit Ort in voller Länge, Rangbücher in drei Zeilen (Rang, Buch, Händler), breitere Rezeptspalte.",
        },
    },
    {
        version = "1.0.5.52",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFBerufe-Seite öffnet wieder|r – Erste Hilfe und Kochkunst brachen beim Rang über eine Quest mit einem Fehler ab.",
        },
    },
    {
        version = "1.0.5.51",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFRangbücher mit Questpfeil|r – je Händler eine Zeile mit Buch, Ort und Knopf „Pfeil“; nichts überdeckt mehr die Überschrift.",
            "|cff7C6CFFAngel-Logbuch zählt deine Fänge|r – auch wenn das Spiel Angelbeute nicht eigens meldet.",
        },
    },
    {
        version = "1.0.5.50",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFWoher Rezepte und Rangbücher kommen|r – Händler, Beute und Quests je Rezept; Erste Hilfe, Kochkunst und Angeln zeigen an der Lehrerkarte, bei wem das Buch für Experte liegt und welcher Rang über eine Quest kommt.",
        },
    },
    {
        version = "1.0.5.49",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber auf Alt gehen aufs Ziel|r – liegt ein Klickzauber auf der Selbstzauber-Taste des Spiels, schaltet WeintCodex sie für die Sitzung aus und sagt das im Chat; ohne solche Belegung kommt sie zurück.",
        },
    },
    {
        version = "1.0.5.48",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFRunde Knöpfe im Auftragsfenster|r – keine dunklen Ecken mehr; Annehmen und Erledigt in deiner Farbe, Ablehnen rot.",
        },
    },
    {
        version = "1.0.5.47",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFAufträge melden sich bei jedem Einloggen|r – solange einer offen oder angenommen ist, geht das Fenster nach dem Laden auf; die Zeilen sind aufgeräumt, Status und Knöpfe überdecken nichts mehr.",
        },
    },
    {
        version = "1.0.5.46",
        date    = "11.11.2026",
        notes   = {
            "|cff7C6CFFBestand im Tooltip getrennt|r – oben steht, was du selbst dabeihast, darunter die Twinks mit Namen; hat nur ein Twink etwas, steht bei dir „nichts dabei“.",
            "|cff7C6CFFAufträge im Chat|r – nach dem Einloggen eine Zeile, wie viele Aufträge offen sind; „/wc aufträge“ sagt auch, ob von der Companion schon etwas kam.",
        },
    },
    {
        version = "1.0.5.45",
        date    = "10.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber mit Alt treffen den Rahmen|r – ein Zauber mit Zusatztaste auf einem Gruppenrahmen geht auf das angeklickte Mitglied, auch wenn Alt im Spiel die Selbstzauber-Taste ist.",
        },
    },
    {
        version = "1.0.5.44",
        date    = "10.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber „überall“ treffen Freunde|r – hilfreiche Zauber wie Machtwort: Schild gehen auf die Einheit unter der Maus, dein Ziel oder dessen Ziel, nicht mehr auf dich, nur weil du einen Gegner im Ziel hast.",
        },
    },
    {
        version = "1.0.5.43",
        date    = "10.11.2026",
        notes   = {
            "|cff7C6CFFWeniger Speicher und Rechenzeit|r – Abklingzeiten, Bestand, Gruppenwerkzeuge, Erfahrungsbalken, Minikarte, Chat-Infozeile und Bosskämpfe arbeiten deutlich sparsamer.",
        },
    },
    {
        version = "1.0.5.42",
        date    = "10.11.2026",
        notes   = {
            "|cff7C6CFF/wcui speicher misst mehr|r – auch die neuen Funktionen (Post, Bosskämpfe, Flugspiele, Gespräche …), zeigt, was viel Zeit kostet und was WeintCodex dauerhaft hält, und öffnet das Ergebnis zum Kopieren.",
        },
    },
    {
        version = "1.0.5.41",
        date    = "10.11.2026",
        notes   = {
            "|cff7C6CFFBosse am Namen erkannt|r – in Dungeons tragen Bosse die Bossfarbe jetzt auch, wenn das Spiel sie nicht als Boss meldet: über ihren Namen, z. B. in der Versunkenen Stadt und auf der Terrasse der Former.",
        },
    },
    {
        version = "1.0.5.40",
        date    = "10.11.2026",
        notes   = {
            "|cff7C6CFFRezepte der Gilde|r – unter Berufe → Gilde öffnet ein Klick auf eine Person ihr Rezeptbuch, mit Suche. Das Suchfeld der Übersicht zeigt, wer in der Gilde ein Rezept kann.",
            "|cff7C6CFFBosse der neuen Dungeons|r – Hall of Thanes, Ruinen von Lordaeron, Ausgrabungsstätte und Dalaran: die Namensplaketten zeigen sie jetzt in der Bossfarbe.",
        },
    },
    {
        version = "1.0.5.39",
        date    = "10.11.2026",
        notes   = {
            "|cff7C6CFFTalentpunkt-Erinnerung|r – kommt jetzt nach jedem Stufenaufstieg, sobald du aus dem Kampf bist, überall und auch ohne die übrigen Erinnerungen. Ein Klick blendet sie aus.",
        },
    },
    {
        version = "1.0.5.38",
        date    = "09.11.2026",
        notes   = {
            "|cff7C6CFFKarten für neue Dungeons|r – Dalaran, Ruinen von Lordaeron, Hall of Thanes und Ausgrabungsstätte zeigen auf der Weltkarte (M) eine Karte, gezeichnet von Santiago Reyes (Atlas de Azeroth: Forever).",
        },
    },
    {
        version = "1.0.5.37",
        date    = "09.11.2026",
        notes   = {
            "|cff7C6CFFBerufe: Farbschwellen korrigiert|r – 23 Rezepte, vor allem beim Kochen, zeigen jetzt die richtigen Stufen für Gelb, Grün und Grau.",
        },
    },
    {
        version = "1.0.5.36",
        date    = "09.11.2026",
        notes   = {
            "|cff7C6CFFLehrer auf neuem Stand|r – Zauber, Stufen und Kosten neu abgeglichen; neue Zauber für Druide, Paladin und Schurke, Weggefallenes entfernt.",
            "|cff7C6CFFTeleport & Portale|r – Magier sehen unter Lehrer, welche Teleports und Portale es gibt und welcher Portallehrer sie lehrt, mit Karte und Pfeil. Dazu Teleport: Dalaran.",
        },
    },
    {
        version = "1.0.5.35",
        date    = "09.11.2026",
        notes   = {
            "|cff7C6CFFTalentpunkt-Erinnerung|r – meldet sich jetzt auch in Stadt und Gasthaus und zählt freie Punkte zuverlässiger.",
        },
    },
    {
        version = "1.0.5.34",
        date    = "09.11.2026",
        notes   = {
            "|cff7C6CFFLange Antworten im Gespräch|r – brechen jetzt um und werden nicht mehr abgeschnitten.",
            "|cff7C6CFFTitel freundlicher NPCs|r – unter dem Namen steht wieder, was sie sind, z. B. „<Kräuterkundelehrerin>“.",
        },
    },
    {
        version = "1.0.5.33",
        date    = "09.11.2026",
        notes   = {
            "|cff7C6CFFKontakte und Entwürfe neben der Post|r – große Liste mit „Zurück“, über „Bearbeiten“ Favoriten eintragen, Bereiche ausblenden, Einträge löschen.",
            "|cff7C6CFFQuestgegenstände in den Taschen|r – goldener Rand und das vertraute gelbe „!“.",
        },
    },
    {
        version = "1.0.5.32",
        date    = "09.11.2026",
        notes   = {
            "|cff7C6CFFKontakte in der Post|r – neben deinen Twinks jetzt auch Favoriten, Freunde und Battle.net-Freunde, die gerade in WoW sind.",
        },
    },
    {
        version = "1.0.5.31",
        date    = "09.11.2026",
        notes   = {
            "|cff7C6CFFPost-Hilfe neben dem Postfenster|r – Knöpfe, Suche und Filter stehen in einer eigenen Leiste rechts, nichts überdeckt mehr das Fenster.",
        },
    },
    {
        version = "1.0.5.30",
        date    = "09.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber „überall“|r – Zauber wie Machtwort: Schild gehen auf die Einheit unter der Maus oder dein Ziel, nicht mehr auf dich selbst.",
        },
    },
    {
        version = "1.0.5.29",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFFPost|r – neu unter Komfort → Handel & Gespräche (ab Werk aus): alle oder ausgewählte Briefe öffnen, Suche und Filter, Posttasche mit allem auf einen Blick, Kontakte und Entwürfe beim Schreiben, Versandregeln für deine Twinks.",
            "|cff7C6CFFBestand|r – der Tooltip zeigt auch, was im Postfach deiner Charaktere liegt.",
        },
    },
    {
        version = "1.0.5.28",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFFFehler mit einem Klick melden|r – das Fehlerfenster sagt jetzt verständlich, was los ist, und hat den Knopf „Melden & neu laden“: mit der Companion landet der Fehler direkt beim Entwickler, ohne Kopieren.",
        },
    },
    {
        version = "1.0.5.27",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFFQuests auf der Karte|r – die Questhilfe zeigt auf der großen Karte und der Minikarte wieder alle Questgeber. Forever nennt dein Volk mit einer neuen Nummer, daran scheiterte jede Quest.",
            "|cff7C6CFFLehrer|r – Zauber nur für dein Volk werden wieder richtig erkannt.",
        },
    },
    {
        version = "1.0.5.26",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFF/wcui questhilfe|r – die Prüfung der Questhilfe auf der Karte hat ihren eigenen Befehl; /wcui quests bleibt bei der Questliste.",
        },
    },
    {
        version = "1.0.5.25",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFFQuests auf der großen Karte|r – was das Spiel auf der Minikarte als Questgeber zeigt, steht jetzt auch auf der Weltkarte, sobald du ein Land öffnest.",
            "|cff7C6CFF/wcui questhilfe|r – sagt bei offener Karte, warum welche Quest gezeigt wird oder nicht.",
        },
    },
    {
        version = "1.0.5.24",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFFQuests in Dun Morogh|r – die Questhilfe zeigt dort wieder alle Questgeber auf Karte und Minikarte; vorher fehlten fast alle.",
        },
    },
    {
        version = "1.0.5.23",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFFTaschen durchsichtig|r – der Hintergrund des Taschenfensters lässt sich stufenlos bis ganz durchsichtig stellen; unter „Erweitert“ auch die leeren Plätze, Rand, Schatten und Überschrift.",
        },
    },
    {
        version = "1.0.5.22",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFFRuhe und Kampf mit mehr Wahl|r – Begleiter, Mikromenü und Taschen mit eigenem Regler, unter „Erweitert“ jede Leiste einzeln, und „Nur der Kampf zählt“: dann treten Rahmen und Leisten auch mit Ziel zurück. 0 % heißt außerhalb des Kampfes weg.",
        },
    },
    {
        version = "1.0.5.21",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFFSicherung deiner Einstellungen|r – kann das Spiel die Datei von WeintCodex nicht lesen, sind deine Einstellungen nicht mehr weg: WeintCodex holt sie aus einer zweiten Sicherung zurück und sagt es im Chat. Die Sicherung entsteht ab jetzt bei jedem Abmelden.",
        },
    },
    {
        version = "1.0.5.20",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFFLehrer: welche Vorstufe fehlt|r – unter „Vorstufe fehlt“ steht jetzt bei jedem Zauber, was du zuerst lernen musst. Das ist nicht immer der Rang davor (Griff der Natur Rang 2 braucht auch Wucherwurzeln Rang 2).",
        },
    },
    {
        version = "1.0.5.19",
        date    = "08.11.2026",
        notes   = {
            "|cff7C6CFFAuktionspreise in der Gilde|r – die Bitte um frischere Preise kommt jetzt beim Gefragten an; vorher wurde sie bei manchen Namen nie beantwortet.",
            "|cff7C6CFFVollscan abgebrochen|r – wird das Auktionshaus zu früh geschlossen, sagt WeintCodex das klar und wie lange es offen bleiben muss.",
        },
    },
    {
        version = "1.0.5.18",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFEssen hat eine eigene Seite|r – Erinnerungen → Essen: an/aus, wo, auch in Stadt und Gasthaus, erst mit Gegner. Ab Werk an, und die allgemeinen Sperren der Erinnerungen bremsen das Essen nicht mehr aus.",
            "|cff7C6CFFFenstermodus|r – keine Meldung „Bildschirm breiter oder schmaler als beim Einrichten“ mehr; im Fenster rückt nichts für Breitbild ein.",
        },
    },
    {
        version = "1.0.5.17",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFFehlende Buffs deiner Klasse in den Gruppenrahmen|r – Magier sehen, wem Intelligenz fehlt, Druiden Mal der Wildnis, Priester Seelenstärke & Co., Paladine einen Segen. Rot oben rechts am Rahmen, nur was du gelernt hast.",
        },
    },
    {
        version = "1.0.5.16",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFBuffs von anderen in den Gruppenrahmen|r – erscheinen jetzt wirklich, auch Selbstbuffs eines Mitspielers.",
            "|cff7C6CFFZiel der Mitspieler als kleiner Balken|r – direkt rechts neben dem Rahmen, wie der Fokusbalken: Name und Leben in Prozent.",
            "|cff7C6CFFFehlerfenster nur noch für WeintCodex|r – Fehler des Spiels (etwa im Auktionshaus) werden nicht mehr als WeintCodex-Fehler gemeldet.",
        },
    },
    {
        version = "1.0.5.15",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFBuffs von anderen in den Gruppenrahmen|r – die Rahmen des Spiels werden jetzt zuverlässig erkannt; vorher konnten Buffs und Zielbalken ganz ausbleiben.",
            "|cff7C6CFF/wcui gruppe|r – stürzt nicht mehr ab und sagt, ob und wie viele Buffs gelesen wurden.",
        },
    },
    {
        version = "1.0.5.14",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFBuffs von anderen in den Gruppenrahmen|r – werden jetzt zuverlässiger gelesen, auch Selbstbuffs anderer (z. B. Intelligenz des Magiers).",
            "|cff7C6CFFLeben des Ziels neben dem Gruppenrahmen|r – ein schmaler Balken rechts zeigt, wie es dem Ziel jedes Mitspielers geht.",
        },
    },
    {
        version = "1.0.5.13",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFZiel der Mitspieler|r – in den Gruppenrahmen steht unter jedem Namen, wen er im Ziel hat; dasselbe Ziel wie deins in deiner Farbe.",
            "|cff7C6CFFBuffs von anderen in den Gruppenrahmen|r – Intelligenz, Mal der Wildnis, Segen und Co. erscheinen jetzt auch, wenn du sie selbst nicht wirken kannst.",
            "|cff7C6CFFFenstermodus|r – nach dem Verändern der Fenstergröße rücken alle Rahmen wieder an ihren Platz und bleiben im Bild.",
        },
    },
    {
        version = "1.0.5.12",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFMauszeiger hervorheben|r – Ring oder Schein um den Zeiger, in Klassen- oder eigener Farbe, Größe einstellbar, auf Wunsch nur im Kampf (Komfort → Maus & Pfeil).",
            "|cff7C6CFFEigener Spielerpfeil auf der Minikarte|r – größer, farbig, mit Kreis auf Wunsch.",
            "|cff7C6CFFSpielerrahmen in der Gruppe ausblenden|r – neue Option unter Einheitenrahmen → Spieler.",
        },
    },
    {
        version = "1.0.5.11",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFAuktionspreise im Tooltip ehrlicher|r – nur Preise der letzten drei Tage stehen als Angebot. Ältere oder nicht mehr angebotene erscheinen gedämpft als „zuletzt“ mit Alter.",
            "|cff7C6CFFPreise in der Gilde schneller verteilt|r – was du im Auktionshaus suchst oder kaufst, geht gleich an die Gilde. Empfangene Scans werden an später Eingeloggte weitergereicht, und auch das neutrale Auktionshaus wird geteilt.",
        },
    },
    {
        version = "1.0.5.10",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFBalken hinter der Infozeile|r – eigener Hintergrund mit einstellbarer Deckkraft (Chat → Infozeile), damit die Werte gut lesbar sind.",
            "|cff7C6CFFGröße der Taschenleiste|r – einstellbar wie beim Mikromenü (Aktionsleisten → Anordnung).",
        },
    },
    {
        version = "1.0.5.9",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFStufenfarbe stimmt mit den EP überein|r – Gegner und Quests sind erst grau, wenn sie keine Erfahrung mehr geben (Namensplaketten, Rahmen, Questhilfe).",
        },
    },
    {
        version = "1.0.5.8",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFInfozeile über der Minikarte rechtsbündig|r – die Knöpfe der Minikarte oben links verdecken die Werte nicht mehr.",
        },
    },
    {
        version = "1.0.5.7",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFVerkaufen beim Händler wieder frei|r – der Rechtsklick in die Tasche wird nicht mehr vom Spiel gesperrt („WeintCodex wurde geblockt“), auch an Bank und Post.",
            "|cff7C6CFFGroßes Händlerfenster nur noch auf Wunsch|r – es war ungewollt eingeschaltet und konnte das Verkaufen sperren. Wer es will, schaltet es unter Komfort → Händler wieder ein.",
        },
    },
    {
        version = "1.0.5.6",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFInfozeile in Ampelfarben|r – freie Taschenplätze, Haltbarkeit, Bildrate und Latenz werden grün, gelb oder rot.",
            "|cff7C6CFFInfozeile über der Minikarte|r – neuer Platz unter Chat → Infozeile → „Infozeile steht“.",
            "|cff7C6CFFSchriftgröße im Chat bleibt|r – die im Menü des Chat-Reiters gewählte Größe springt nicht mehr zurück.",
        },
    },
    {
        version = "1.0.5.5",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFHilfe zur offenen Seite|r – das „?“ oben rechts im Fenster und in den Einstellungen erklärt die Seite in zwei, drei Sätzen.",
            "|cff7C6CFFHilfesuche|r – /wc hilfe Wort sucht in Hilfe und Einstellungen. Jedes Wort zählt einzeln, und Wörter wie „Aggro“ oder „Taschen sortieren“ finden die passende Einstellung. Auch das Suchfeld der Einstellungen sucht jetzt so.",
            "|cff7C6CFFWarnung bei verkauftem Questgegenstand|r – meldet nur noch Gegenstände mit genau dem Namen aus dem Questziel (vorher zählte ein Teil des Namens).",
        },
    },
    {
        version = "1.0.5.4",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFVerkaufen beim Händler|r – der Rechtsklick in die Tasche sollte nicht mehr gelegentlich vom Spiel blockiert werden (auch an der Bank).",
        },
    },
    {
        version = "1.0.5.3",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFWarnung bei verkauftem Questgegenstand|r – verkaufst du etwas, das eine Quest in deinem Log braucht, nennt ein Fenster die Quest und bietet „Zurückkaufen“ an. Schalter unter Komfort → Händler.",
        },
    },
    {
        version = "1.0.5.2",
        date    = "07.11.2026",
        notes   = {
            "|cff7C6CFFDaten auf den neuesten Stand|r – Quests und Questgeber (166 Quests mit neuen Stufen oder Gebern), Beute der Dungeons mit neuen Mustern und Plänen, Schwellen der Berufe aus dem aktuellen Spiel.",
            "|cff7C6CFF118 weitere Rezepte bei den Berufen|r – vor allem Leder, Schneiderei und Schmiedekunst, jeweils mit Reagenzien und Herkunft (Lehrer, Händler, Beute, Quest).",
            "|cff7C6CFFDie Versunkene Stadt mit ihren Quests|r – sechs Quests für Horde und Allianz und der Boss Gill. Dazu „Old Fire-Eye“ (Paladine der Horde) und zwei Schurkenquests.",
        },
    },
    {
        version = "1.0.5.1",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFFreundliche Namen im Dungeon in Klassenfarbe|r – dort zeichnet das Spiel die Plaketten selbst; WeintCodex schaltet jetzt auch dessen Klassenfarbe ein, wie draußen.",
        },
    },
    {
        version = "1.0.5.0",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFKöcher, Munitions- und Seelentaschen auch nach Kategorien|r – jede Spezialtasche steht als eigener Block mit Namen und freien Plätzen, statt in den Kategorien unterzugehen.",
        },
    },
    {
        version = "1.0.4.9",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFErinnerung an Buff-Essen auch mit „Gut erholt“|r – der Erholungsbuff gibt Erfahrung und galt deshalb als „satt“. Erholung zählt jetzt nicht mehr als Essen.",
        },
    },
    {
        version = "1.0.4.8",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFErinnerung an Buff-Essen trotz Erfahrungsbonus|r – ein lang laufender Buff, der Erfahrung erwähnt (etwa von einem Ereignis), galt als „satt“. Jetzt zählen nur Buffs bis zwei Stunden, wie Essen. /wcui essen nennt den Buff beim Namen.",
        },
    },
    {
        version = "1.0.4.7",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFErinnerung an Buff-Essen zuverlässiger|r – ein dauerhafter Buff, der Erfahrung erwähnt, galt als „satt“ und unterdrückte die Erinnerung. Jetzt zählen dafür nur Buffs mit Laufzeit. /wcui essen nennt außerdem, warum du als satt giltst.",
        },
    },
    {
        version = "1.0.4.6",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFFreundliche Plaketten im Dungeon nur mit Namen|r – in Instanzen darf WeintCodex freundliche Plaketten nicht gestalten; jetzt kürzt das Spiel sie selbst auf den Namen, wie draußen.",
            "|cff7C6CFFWürfe in der Gruppe: ziehen und schließen|r – das Fenster lässt sich mit der Maus verschieben und mit dem X schließen; beim nächsten Wurf ist es wieder da.",
        },
    },
    {
        version = "1.0.4.5",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFWürfe in der Gruppe stimmen wieder|r – statt Gegenstand und Wurf standen Zahlen in der Liste. Jetzt mit Gegenstand, Symbol, Wahl, Wurf und Gewinner.",
            "|cff7C6CFFGruppenmitglieder im Dungeon mit Namensplakette wie draußen|r – sie bekamen teils die Plakette eines Gegners. Wer in deiner Gruppe ist, gilt jetzt immer als Freund.",
        },
    },
    {
        version = "1.0.4.4",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFLeisten bei großer Karte|r – Quest- und Farmleiste lagen bei großer Karte übereinander am Bildrand. Jetzt stehen sie dann unten links in der Karte, sauber untereinander.",
            "|cff7C6CFFKeine Fehlerflut der Karte im Kampf|r – erreichte der Questpfeil im Kampf sein Ziel, sperrte das Spiel den Neuaufbau der Kartennadeln. Der Wegpunkt des Spiels wird jetzt erst nach dem Kampf abgenommen.",
        },
    },
    {
        version = "1.0.4.3",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFF„Kopieren“ verdeckt keinen Chatreiter mehr|r – der Knopf sitzt jetzt oben rechts im Chatfenster und erscheint nur, solange die Maus über dem Chat ist.",
        },
    },
    {
        version = "1.0.4.2",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFMakros in den Klickzaubern|r – deine Makros stehen jetzt in der Tafel neben den Zaubern und lassen sich auf Maustasten und Tasten legen, auch „überall“. Auf wen ein Makro wirkt, sagt das Makro selbst – für den Rahmen unter der Maus [@mouseover].",
        },
    },
    {
        version = "1.0.4.1",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFBuff-Erinnerungen erst mit Gegner im Ziel|r – auf Wunsch erinnern fehlende Buffs und Buff-Essen erst, wenn du einen Gegner anvisierst. Schalter unter Erinnerungen → Anzeige.",
            "|cff7C6CFFRuhe beim Angeln|r – während du angelst, zeigt WeintCodex keine Erinnerungen.",
        },
    },
    {
        version = "1.0.4.0",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFMakro-Helfer: in Haltung wechseln, Zauber, zurück|r – etwa Sturmangriff aus jeder Haltung und danach wieder in die Verteidigungshaltung. Zu finden unter Komfort → Makros → „Was“.",
        },
    },
    {
        version = "1.0.3.9",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFErinnerung an freie Talentpunkte|r – nach dem Stufenaufstieg steht bei den Erinnerungen, wie viele Talentpunkte du vergeben kannst, bis alle verteilt sind. Abschaltbar unter Erinnerungen.",
        },
    },
    {
        version = "1.0.3.8",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFFehlerberichte an der Bank vollständiger|r – sperrt das Spiel beim Öffnen der Bank den ersten Bankreiter, hängt der Bericht an, was an der Bank verändert war. Damit lässt sich die Ursache finden.",
        },
    },
    {
        version = "1.0.3.7",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFKarte im Kampf ohne Fehlerflut|r – ein Klick auf die Koordinaten unter dem Chat öffnete die Weltkarte auch im Kampf, und das Spiel sperrte ihren Aufbau dutzendfach. Im Kampf bleibt der Klick jetzt ohne Wirkung.",
            "|cff7C6CFFFehlerberichte aus der Tasche vollständiger|r – nennt das Spiel die gesperrte Funktion nicht, hängt der Bericht trotzdem an, was an der Tasche verändert war.",
        },
    },
    {
        version = "1.0.3.6",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFQuests nach dem Dungeon zurück|r – „Nur Quests des Dungeons“ merkte sich die herausgenommenen Quests für alle Charaktere gemeinsam; wer im Dungeon ausloggte, bekam sie nie zurück. Jetzt je Charakter, und wer ohne verfolgte Quest dasteht, verfolgt einmal alle wieder.",
            "|cff7C6CFF/wcui questliste|r zeigt, was mit der Questliste los ist – zum Kopieren, falls sie bei einem Charakter fehlt.",
        },
    },
    {
        version = "1.0.3.5",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFRezeptsuche im Discord auf Deutsch|r – WeintCodex merkt sich die Namen deiner Rezepte so, wie das Spiel sie nennt, und die Companion meldet sie so weiter. Öffne nach dem Update einmal deine Berufsfenster.",
        },
    },
    {
        version = "1.0.3.4",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFAngeln mit einer Taste holt wieder ein|r – beim Anbiss warf die Taste die Angel neu aus, statt den Fang zu holen. Solange die Angel draußen ist, holt sie jetzt immer ein.",
        },
    },
    {
        version = "1.0.3.3",
        date    = "06.11.2026",
        notes   = {
            "|cff7C6CFFChatreiter leuchten bei neuen Nachrichten|r – kommt in einem anderen Reiter etwas an (etwa im Gildenchat), pulsiert er wie im Standard-UI, bis du ihn anklickst.",
        },
    },
    {
        version = "1.0.3.2",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFNamensplaketten bleiben nach dem Tod da|r – als Geist galten Gegner als Freunde und verloren ihre Plakette bis zum Aus- und Einschalten. Beim Sterben und Wiederbeleben richtet WeintCodex alle Plaketten neu ein.",
        },
    },
    {
        version = "1.0.3.1",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFGespräche zeigen vor jeder Antwort ihr Symbol|r – Ruhestein für den Heimatort, Beutel für den Händler, Lehrer, Flugmeister und Co. auf einen Blick statt überall ein Pfeil.",
        },
    },
    {
        version = "1.0.3.0",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFRechtsklick auf eine Aktionsleiste im Gestaltungsmodus führt direkt zu ihren Einstellungen|r – mit genau dieser Leiste gewählt und markiert.",
        },
    },
    {
        version = "1.0.2.9",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFF„WeintCodex UI“ steht im Spielmenü wieder zwischen „Addons“ und „Bearbeitungsmodus“|r.",
        },
    },
    {
        version = "1.0.2.8",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFF„WeintCodex UI“ steht wieder im Spielmenü|r – als letzter Knopf unter „Zurück zum Spiel“, im Stil der anderen Menüknöpfe.",
        },
    },
    {
        version = "1.0.2.7",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber: Ziel wählen und Menü gehen auch mit Zusatztaste|r – und ein Zauber wie Donnerknall lässt sich „überall“ auf eine Taste, das Mausrad oder Maustaste 3–12 legen, ohne Rahmen unter der Maus.",
            "|cff7C6CFFDie Leiste, die du gerade einstellst, ist markiert|r – auf der Seite „Leisten“ leuchtet die gewählte Aktionsleiste in deiner Farbe, mit ihrem Namen.",
        },
    },
    {
        version = "1.0.2.6",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFFlüstern öffnet den Messenger jetzt bei der richtigen Person|r – auch wenn es mit ihr nur ein altes Gespräch im Verlauf gab; das Fenster wechselt dabei aus dem Verlauf.",
        },
    },
    {
        version = "1.0.2.5",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber: alle Zauber aus dem Zauberbuch zum Belegen|r – nicht mehr nur die hilfreichen. Auf Mausrad und Tasten stehen immer alle; „Nur hilfreiche Zauber“ lässt sich weiter einschalten.",
        },
    },
    {
        version = "1.0.2.4",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFDer Strich unter dem Chat-Reiter wechselt jetzt beim Anwählen|r – vorher folgte er nur dem Rechtsklick.",
        },
    },
    {
        version = "1.0.2.3",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFDie Erinnerung an Buff-Essen kennt mehr Speisen|r – auch Essen, das seinen Buff nicht beim Namen nennt („Wenn Ihr mindestens 10 Sek. lang esst, erhaltet Ihr … für 15 Min.“), und der Buff „Gut genährt“.",
        },
    },
    {
        version = "1.0.2.2",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKein Lua-Fehler mehr beim Öffnen des Bearbeitungsmodus über das Spielmenü|r – der Knopf „WeintCodex UI“ steht jetzt unter dem Esc-Menü statt darin und stört das Menü des Spiels nicht mehr.",
        },
    },
    {
        version = "1.0.2.1",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKein Chat-Fehler mehr beim Antworten auf Battle.net-Freunde nach dem Neuladen|r – ohne bekannten Empfänger öffnet WeintCodex keine leere Flüsterzeile mehr; mit der nächsten Nachricht geht das Antworten wieder.",
        },
    },
    {
        version = "1.0.2.0",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFDer Taschen-Bericht schaut jetzt auch in die neue Bank|r – meldet das Spiel „Vom Spiel blockiert“ beim Öffnen der Bank, hilft /wcui taschen, die Ursache zu finden.",
        },
    },
    {
        version = "1.0.1.9",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKein „Vom Spiel blockiert“ mehr beim Klick auf den Wegpunkt der Karte|r – der Questpfeil setzt den Wegpunkt des Spiels jetzt erst, wenn die Weltkarte zu ist.",
        },
    },
    {
        version = "1.0.1.8",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFDeine Charaktere kommen wieder in der Companion an|r – und damit auch Berufe und Fertigkeit im Discord. WeintCodex hielt die neue Companion für zu alt und schickte ihr nichts.",
        },
    },
    {
        version = "1.0.1.7",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFBerufe und Fertigkeit werden jetzt zuverlässig erkannt|r – auch wenn das Spiel sie nur über die Fertigkeitsliste nennt oder auf Englisch läuft. Damit erscheinen sie in der Companion und im Discord.",
        },
    },
    {
        version = "1.0.1.6",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFBerufe und ihre Fertigkeit gehen nicht mehr verloren|r – direkt nach dem Einloggen kennt das Spiel die Berufe oft noch nicht; diese leere Antwort überschreibt den gemerkten Stand nicht mehr, und kurz danach wird noch einmal nachgesehen.",
        },
    },
    {
        version = "1.0.1.5",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFAktionsleisten 6 bis 8 lassen sich im Gestaltungsmodus verschieben|r – und frisch eingeschaltete Leisten bekommen ihren Platzhalter schon vor dem Neuladen.",
        },
    },
    {
        version = "1.0.1.4",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber: die Seite sagt jetzt, was fest ist|r – auf allen Rahmen, auch Spieler und Ziel, wählt Links das Ziel und Rechts öffnet das Menü, beides nur ohne Zusatztaste.",
        },
    },
    {
        version = "1.0.1.3",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber: auch „Ziel wählen“ nur noch ohne Zusatztaste|r – wie beim Menü führt das Spiel es mit Alt, Strg oder Umschalt nicht aus. Zauber mit Zusatztaste wirken weiter.",
        },
    },
    {
        version = "1.0.1.2",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber: „Menü“ nur noch ohne Zusatztaste|r – das Spiel öffnet das Menü eines Rahmens nur bei einem einfachen Klick. Mit Alt, Strg oder Umschalt wird es nicht mehr angeboten, und alte Belegungen zeigen, dass sie nicht wirken.",
        },
    },
    {
        version = "1.0.1.1",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFNeu: /wcui klick|r – zeigt die Klickbelegung des Rahmens unter der Maus, die Selbstzauber-Taste und deine letzten Klicks samt dem, was das Spiel daraus macht. Hilft, wenn ein Klickzauber nicht wirkt.",
        },
    },
    {
        version = "1.0.1.0",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKlickzauber wirken jetzt auch auf Spieler-, Ziel-, Fokus- und Begleiterrahmen des Spiels|r – ohne die Oberfläche bekamen diese Rahmen bisher keine Belegung, Alt+Links für Ziel oder Alt+Rechts für das Menü taten dort nichts.",
        },
    },
    {
        version = "1.0.0.9",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFEntfluchen per Klick wirkt wieder|r – die Felder zum Anklicken entfluchen mit Links- und Rechtsklick, und Klicks gehen auch, wenn im Spiel „Aktion beim Drücken“ an ist. Das gilt auch für die Gruppen- und Einheitenrahmen der Oberfläche.",
        },
    },
    {
        version = "1.0.0.8",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFNamensplaketten bleiben nach dem Tod an|r – als Geist galten alle Gegner als freundlich, ihre Plaketten wurden unsichtbar und blieben es auch nach der Wiederbelebung.",
            "|cff7C6CFFKeine Quests der Stufe 60 mehr für niedrige Charaktere|r – die Kriegsanstrengung von Ahn'Qiraj und die Invasionen gibt es auf Forever nicht, und Quests mehr als 10 Stufen über dir erscheinen nicht auf der Karte.",
        },
    },
    {
        version = "1.0.0.7",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFEin frisches Profil geht jetzt auch im Nachhinein|r – unter Profile legt „Neues Profil frisch“ ein eigenes Profil mit den Grundeinstellungen an, alle Leisten sichtbar, wie beim ersten Einloggen. „Profil-Frage zeigen“ holt die Frage vom Anfang zurück. Hilft, wenn ein importiertes Profil nicht passt.",
        },
    },
    {
        version = "1.0.0.6",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFNeue Charaktere: keine verrutschten Aktionsleisten mehr|r – nach dem Einschalten der Leisten fragt WeintCodex einmal nach dem Neuladen, dann ordnet das Spiel sie richtig an.",
        },
    },
    {
        version = "1.0.0.5",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKeine einzelnen Trennstriche mehr auf der Hauptleiste|r – die Striche, die das Spiel zwischen die Plätze zeichnet, passen nicht zu den flachen Knöpfen und standen bei leeren Plätzen allein da.",
        },
    },
    {
        version = "1.0.0.4",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFNoch weniger Quests auf der Karte, die du nicht annehmen kannst|r – Folgequests, die erst mit einer anderen Quest im Log gehen, Wegweiser-Quests und Quests mit Höchststufe werden jetzt richtig erkannt. Dafür erscheinen Quests wieder, die zuletzt zu Unrecht fehlten.",
        },
    },
    {
        version = "1.0.0.3",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKarte und Minikarte zeigen nur noch Quests, die du wirklich annehmen kannst|r – Quests, die es im Spiel nicht gibt, die einen Beruf, Ruf oder Zauber verlangen, für die du zu hoch bist oder deren Folgequest du schon erledigt hast, stehen nicht mehr da.",
        },
    },
    {
        version = "1.0.0.2",
        date    = "05.11.2026",
        notes   = {
            "|cff7C6CFFKeine Meldung „Vom Spiel blockiert“ mehr bei neuen Charakteren|r – das Einschalten der Aktionsleisten beim ersten Einloggen stört das Spiel nicht mehr beim Ordnen der Leisten. Neu eingeschaltete Leisten erscheinen notfalls nach dem nächsten Neuladen.",
        },
    },
    {
        version = "1.0.0.1",
        date    = "04.11.2026",
        notes   = {
            "|cff7C6CFFBereit für den Start von Forever|r – Quests, Questgeber, Wege, Flugstrecken, Beute und Dungeondaten sind auf dem neuesten Stand.",
        },
    },
    {
        version = "1.10.30.0",
        date    = "04.11.2026",
        notes   = {
            "|cff7C6CFFDer Makro-Helfer baut jetzt auch komplexe Makros|r – je ein Zauber für ohne Taste, Umschalt, Strg und Alt; „erst A, sonst B“; „verstohlen A, sonst B“; Abfolgen mit eigenen Sekunden; mit Zusatztaste eine Aura abbrechen oder einen Trank benutzen. Jede Zeile bleibt erklärt.",
        },
    },
    {
        version = "1.10.29.0",
        date    = "04.11.2026",
        notes   = {
            "|cff7C6CFFMehr ist ab Werk an|r – Messenger, Gespräche im Codex-Stil, Questhilfe auf der Karte, Angeln mit einer Taste, Segen, Feind in der Nähe und das große Händlerfenster. Alles einzeln abschaltbar. Hexenmeister erfahren einmal, dass WeintCodex ihre Seelensplitter begrenzen kann.",
            "|cff7C6CFFNeuer Schritt im Willkommens-Assistenten|r – Quests, deine Klasse, PvP und Angeln. Filmsequenzen überspringst du nur noch, wenn du es dort ausdrücklich wählst.",
            "|cff7C6CFFNeuer Rang, alter in der Leiste?|r – WeintCodex erinnert dich und ersetzt ihn auf Klick. Willst du bewusst den niedrigeren Rang behalten, reicht „Verstanden – so lassen“.",
            "|cff7C6CFFAuktionspreise sind ab Werk an|r – Preise im Tooltip und am Auktionshaus, geteilt mit der Gilde.",
            "|cff7C6CFFKräuter- und Erzsuche nach dem Tod|r – der Wechsel läuft nach dem Wiederbeleben von selbst weiter.",
            "|cff7C6CFFDer Planer am Berufsfenster kommt wieder|r – weggeklickt ist er nur, bis du das Fenster schließt; beim nächsten Öffnen ist er da. Zurückholen geht sofort mit „Skill-Weg“ an seinem Platz.",
        },
    },
    {
        version = "1.10.26.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFMana Wraith hat ein Bild|r – damit sind in der Stadt Dalaran alle Bosse bebildert.",
        },
    },
    {
        version = "1.10.25.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFEigener Bannzauber beim Entfluchen|r – kann deine Klasse in Forever etwas Neues entfernen, etwa Magie, wähle den Zauber aus deinem Zauberbuch und die Art. Er bekommt ein eigenes Feld.",
        },
    },
    {
        version = "1.10.24.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFEntfluchen mit einem Klick auf ein Feld|r – kleine Felder je Gruppenmitglied leuchten in der Farbe des Debuffs (Magie, Fluch, Krankheit, Gift), ein Klick entfernt ihn. Eigener Reiter „Entfluchen“ unter Kampf & Gruppe, verschiebbar im Gestaltungsmodus.",
            "|cff7C6CFFWas beim Entfluchen nicht klappt, sagt WeintCodex jetzt|r – kein Zauber gelernt, Taste schon belegt. Auf Namensplaketten lässt das Spiel keine Klickzauber zu.",
        },
    },
    {
        version = "1.10.23.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFAufgeräumte Plakettenvorschau|r – der zweite Balken links ist weg.",
        },
    },
    {
        version = "1.10.22.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFDie Vorschau der Namensplaketten zeigt jetzt alles|r – Farben, Symbole, Questfortschritt, dazu ein Gegner, der nicht Ziel ist, und ein Freund. Jede Änderung siehst du sofort.",
            "|cff7C6CFFKein Hänger mehr bei vielen Bossfähigkeiten gleichzeitig|r – das Spiel brach das Addon mit „script ran too long“ ab.",
        },
    },
    {
        version = "1.10.21.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFDie Sterbezeit ist besser lesbar|r – sie steht jetzt hinter den Zielpfeilen statt darüber, und die Vorschau in den Einstellungen zeigt sie.",
            "|cff7C6CFF„Danke für Buffs“ ist wieder ab Werk an|r.",
        },
    },
    {
        version = "1.10.20.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFDie Schadensanzeige zeigt die Kampfdauer|r – vorne in der Kopfzeile, sie läuft im Kampf sekundengenau mit.",
        },
    },
    {
        version = "1.10.19.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFWeniger Leisten im Bosskampf|r – die mitlaufende Kampfzeit ist weg. Wie lange ein Kampf läuft, steht oben in der Schadensanzeige; Bestzeit und Wipes meldet der Chat wie bisher.",
            "|cff7C6CFF„Danke für Buffs“ ist ab Werk aus|r – automatisches Flüstern an Fremde wird schnell als Spam gemeldet. Wer weiter danken will, schaltet es unter Komfort wieder ein.",
            "|cff7C6CFFKein Fehlerfenster mehr durch die Sterbezeit|r – bei Zielen, auf die kaum Schaden ging, kam es zu einer Fehlermeldung.",
        },
    },
    {
        version = "1.10.18.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFDer Ablauf eines Bosskampfs wird geteilt|r – hast du einen Boss noch nie gelegt, zeigen Leisten und Zeitleiste den Ablauf, den andere mit WeintCodex gemessen haben.",
            "|cff7C6CFFKeine doppelten Fähigkeiten mehr|r – Fähigkeiten mit Zauberleiste wurden mehrfach gezählt, die Zähler waren zu hoch. Der Ablauf wird ab dem nächsten Kampf neu aufgezeichnet.",
        },
    },
    {
        version = "1.10.17.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFBosskämpfe laufen wie beim letzten Mal ab|r – Leisten und Zeitleiste zeigen die kommenden Fähigkeiten in ihrer Reihenfolge, mit Zähler: „Frostfäuste (2)“, dann „Flammenfäuste (3)“. Ab dem zweiten Kampf gegen einen Boss.",
        },
    },
    {
        version = "1.10.16.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFGemessene Fähigkeiten zählen wieder herunter|r – Leisten blieben bei Bossen mit schnellen Fähigkeiten auf „jetzt“ stehen, die Zeitleiste lief nicht. Was alle paar Sekunden kommt, bekommt gar keine Leiste mehr.",
        },
    },
    {
        version = "1.10.15.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFDer Pull zählt laut herunter|r – „fünf, vier, drei, zwei, eins“ zu jedem Pull, auch wenn ihn jemand anderes startet. Abschalten: unter „Töne“ das Herunterzählen auf „Aus“.",
        },
    },
    {
        version = "1.10.14.2",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFHerunterzählen klarer|r – neu aufgenommene Zahlen, sauber voneinander getrennt.",
        },
    },
    {
        version = "1.10.14.1",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFNeue Stimme beim Herunterzählen|r – „fünf, vier, drei, zwei, eins“ jetzt mit einer echten Sprecherstimme statt der Computerstimme.",
        },
    },
    {
        version = "1.10.14.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFWichtige Fähigkeiten werden laut heruntergezählt|r – „fünf, vier, drei, zwei, eins“. Unter „Bosse“ markierst du je Fähigkeit, was wichtig ist; unter „Töne“ stellst du ein: aus, nur wichtige oder alle.",
        },
    },
    {
        version = "1.10.13.0",
        date    = "03.11.2026",
        notes   = {
            "|cff7C6CFFKein doppelter Zauber mehr|r – während der Boss wirkt, steht nur die echte Zauberleiste; die Vorhersage für den nächsten Einsatz kommt danach.",
            "|cff7C6CFFZählt herunter wie ein Bossmod|r – eine gemessene Fähigkeit verschwindet nicht nach dem ersten Mal: kommt sie nicht pünktlich, steht sie kurz auf „jetzt“ und zählt dann den nächsten Abstand herunter. Die Zeitleiste zeigt auch die folgenden Einsätze.",
            "|cff7C6CFFNach dem Kill wie bei DBM|r – der wievielte Sieg mit diesem Charakter, Wipes davor, Bestzeit oder neue Bestzeit.",
            "|cff7C6CFFJede Fähigkeit mit eigenen Tönen|r – Ton vorher, Ton beim Wirken, große Warnung und eigene Vorwarnzeit.",
            "|cff7C6CFFMessdaten werden geteilt|r – still mit Gilde, Gruppe und allen anderen mit WeintCodex, nur Messungen, nie deine Einstellungen. Was andere gemessen haben, steht dabei und hilft, solange du einen Boss noch nicht kennst.",
        },
    },
    {
        version = "1.10.12.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFBosse suchen|r – ein Suchfeld über der Auswahl findet Instanzen und Bosse, auf Deutsch wie auf Englisch; ein Klick springt hin.",
            "|cff7C6CFFZeitstrahl zum Ziehen|r – wann eine Fähigkeit zuerst und danach wieder kommt, stellst du mit der Maus auf einer Zeitleiste ein. Die Messung steht blass dahinter, weitere Einsätze siehst du gleich mit.",
        },
    },
    {
        version = "1.10.11.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFBosse einstellen geht schneller|r – die Seite öffnet in der Instanz, in der du gerade bist, beim zuletzt gekämpften Boss. Instanzen stehen nach „zuletzt besucht“, Bosse in der Reihenfolge des Dungeons.",
            "|cff7C6CFFAlle Fähigkeiten eines Bosses auf einen Blick|r – als Tabelle: wie sie kommt, wie oft gesehen, und ein Haken zum Abschalten. Ein Klick auf die Zeile zeigt darunter nur die Felder, die zu ihrem Auslöser passen.",
            "|cff7C6CFFKein falscher Energie-Vorschlag mehr|r – Bosse, deren Mana nie sinkt, bekommen „bei voller Energie“ nicht mehr vorgeschlagen.",
        },
    },
    {
        version = "1.10.10.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFBosse alter Dungeons werden erkannt|r – auch wenn das Spiel keinen Bosskampf meldet: WeintCodex gleicht jeden Gegner im Kampf mit den Bossen des Dungeonkompendiums ab, mit deutschem und englischem Client. Kampftimer, Bestzeit und Messung laufen dann wie bei jedem Boss.",
            "|cff7C6CFFJeder erkannte Boss steht unter „Bosse“|r – gleich ab dem Pull, auch wenn er nichts wirkt.",
        },
    },
    {
        version = "1.10.9.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFBosskämpfe haben eine eigene Rubrik|r – links im Einstellungsfenster, mit vier Reitern: Allgemein, Leisten, Töne und Bosse.",
            "|cff7C6CFFJe Boss einstellen, wann seine Fähigkeiten kommen|r – unter „Bosse“ Instanz, Boss und Fähigkeit wählen: nach Zeit, bei einem Lebensstand des Bosses, bei voller Energie oder Mana – oder gar nicht. Mit eigenem Ton je Fähigkeit.",
            "|cff7C6CFFDie Messung macht einen Vorschlag|r – kam eine Fähigkeit in jedem Kampf einmal bei etwa demselben Leben, schlägt WeintCodex diese Schwelle vor; kam sie immer bei voller Energie, das. Festlegen tust du.",
            "|cff7C6CFFAuch Sofortzauber zählen|r – Fähigkeiten ohne Zauberleiste werden mitgemessen, wo das Spiel sie meldet.",
        },
    },
    {
        version = "1.10.8.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFBosse lernen|r – WeintCodex merkt sich in deinen Kämpfen, wann ein Boss was wirkt. Beim nächsten Mal stehen seine Fähigkeiten vorher als Leiste und auf der Zeitleiste, mit „~“ davor: gemessen von dir, nicht vom Spiel angesagt.",
            "|cff7C6CFFZeitleiste bleibt im Bosskampf stehen|r – statt nur kurz aufzublitzen, solange ein Zauber läuft.",
            "|cff7C6CFFLeisten nennen den Zauber|r – „Wirbelwind“ statt eines abgeschnittenen Bossnamens.",
            "|cff7C6CFFKein Heilerkreuz mehr über Bossen|r – und Zauber, die Heilung verringern, gelten nicht mehr als Heilung.",
        },
    },
    {
        version = "1.10.7.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFBossleisten laufen flüssig|r – sie bewegen sich jetzt in jedem Bild statt zehnmal je Sekunde, gleiten an ihren neuen Platz, wenn sich die Reihenfolge ändert, und blenden sanft ein.",
            "|cff7C6CFFZeitleiste von oben nach unten|r – auf Wunsch neben den Leisten: jede Fähigkeit wandert als Symbol nach unten, unten ist „jetzt“. Höhe und Zeitraum (15, 30 oder 60 Sekunden) unter „Leisten einstellen“.",
        },
    },
    {
        version = "1.10.6.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFBosskämpfe auch in alten Dungeons|r – was ein Boss gerade wirkt, steht als Leiste mit Restzeit da (Gold heißt: unterbrechbar), seine Emotes auf Wunsch groß in der Mitte. Der Kampftimer erkennt Bosse jetzt auch an den Bossrahmen.",
            "|cff7C6CFFZeitleiste des Spiels vollständiger|r – Fähigkeiten halten an, wenn das Spiel sie pausiert, verschwinden, wenn es sie abbricht, und kommen nach einem Neuladen mitten im Kampf zurück.",
            "|cff7C6CFF17 neue Töne aus dem Spiel|r – die Warntöne der Bosskämpfe (niedrig, mittel, kritisch), Glocke, PvP-Flagge und bekannte Stimmen wie Illidan oder Yogg-Saron. Kennt dein Spiel einen davon nicht, sagt es die Probe.",
            "|cff7C6CFFNoch ein Meme|r – „Alarm“ steht in der Auswahl der Töne, für „Raus da!“ und die Bosskämpfe.",
        },
    },
    {
        version = "1.10.4.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFBosskämpfe: ein Ton für jeden Anlass|r – Pull zu Ende, Pause vorbei, kurz vor einer Fähigkeit, Warnung des Spiels, Sieg und Wipe bekommen je einen eigenen Ton oder keinen. Zur Auswahl stehen alle Töne von „Raus da!“ samt Memes und deinen eigenen.",
            "|cff7C6CFFProbekampf auf Knopfdruck|r – spielt Pull, Vorwarnung, Warnung und Sieg mit deinen Tönen einmal durch, nur bei dir.",
            "|cff7C6CFFWo und wie laut|r – Töne überall, nur in der Gruppe oder nur in Instanzen; dazu, über welchen Lautstärkeregler des Spiels sie laufen.",
            "|cff7C6CFFLeisten einstellen wie bei BigWigs und DBM|r – Testleisten laufen, du ziehst sie an ihren Platz und stellst Breite, Höhe, Schrift, Anzahl, Richtung und Symbol direkt daneben ein.",
            "|cff7C6CFFWas gleich dran ist, steht groß extra|r – eine Leiste springt in ihren letzten Sekunden größer und rot an einen eigenen Platz; einstellbar ab wie vielen Sekunden, oder ganz aus.",
        },
    },
    {
        version = "1.10.3.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFNeues Meme für „Raus da!“|r – „Hallo, was machen Sachen?“ steht in der Auswahl der Töne.",
            "|cff7C6CFFDie drei Memes sind zu hören|r – „Ton abspielen“ und der Warnton blieben bei ihnen stumm.",
        },
    },
    {
        version = "1.10.2.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFF„Aua, die Rose!“ richtig geschnitten|r – das Meme für „Raus da!“ enthält jetzt den ganzen Spruch.",
            "|cff7C6CFFLange eigene Töne laufen zu Ende|r – ein eigener Ton aus der Companion wird bei Dauerschaden nicht mehr jede Sekunde neu gestartet, sondern spielt erst zu Ende.",
        },
    },
    {
        version = "1.10.1.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFDrei Memes für „Raus da!“|r – „Ich muss raus!“, „Fahr weiter!“ und „Aua, hat mich gebissen, die Rose!“ stehen jetzt in der Auswahl der Töne, zugeschnitten auf den Spruch. Ein langes Meme wird nicht mitten im Feuer neu gestartet, es läuft erst zu Ende.",
        },
    },
    {
        version = "1.10.0.0",
        date    = "02.11.2026",
        notes   = {
            "|cff7C6CFFPull- und Pausentimer|r – /pull 10 startet den Countdown für die ganze Gruppe, /break 5 eine Pause von fünf Minuten, 0 bricht ab. Startet jemand mit BigWigs oder DBM einen Pull, siehst du die Leiste auch.",
            "|cff7C6CFFKampftimer mit Bestzeit|r – wie lange der Bosskampf läuft, und am Ende „besiegt in 3:12“ mit deiner Bestzeit für diesen Boss.",
            "|cff7C6CFFFähigkeiten des Bosses als Leisten|r – was das Spiel im Kampf ankündigt, läuft als Leiste herunter; Warnungen auf Wunsch groß in der Mitte. Eigene Taktiken gibt es nicht – für Forever kennt sie niemand. Alles unter Komfort → Bosskämpfe.",
        },
    },
    {
        version = "1.9.1.0",
        date    = "01.11.2026",
        notes   = {
            "|cff7C6CFFKräuter und Erz im Wechsel aus dem Sammel-Atlas|r – die Wahl „Kräuter“ oder „Erz“ schaltet die Suche des Spiels jetzt wirklich um, statt immer „nicht gelernt“ zu melden.",
            "|cff7C6CFFKlassenfarben, wo sie fehlten|r – „Aggro: Name“ an den Namensplaketten und die Bedrohungsliste der Schadensanzeige zeigen den Namen wieder in seiner Klassenfarbe, und der Bestand merkt sich die Klasse jedes Charakters.",
            "|cff7C6CFFTreffer an den Gruppenrahmen in Rot|r – das kurze Aufblitzen bei einem Treffer ist wieder rot statt weiß.",
            "|cff7C6CFFKoordinaten beim Verschieben|r – im Gestaltungsmodus laufen die Zahlen beim Ziehen wieder mit.",
        },
    },
    {
        version = "1.9.0.0",
        date    = "30.10.2026",
        notes   = {
            "|cff7C6CFFDer Berufe-Planer plant mit Pech|r – die Anzahl je Schritt reicht jetzt in 9 von 10 Fällen, nicht mehr nur im Schnitt. Die Einkaufsliste geht dir also nicht mitten im Gelb aus; wie viel es im Schnitt sind, steht im Tooltip.",
            "|cff7C6CFFRänge richtig|r – Erste Hilfe, Kochen und Angeln lernst du ab Experte nicht beim Lehrer: der Planer schickt dich zum Buch beim Händler oder zur Quest und nennt, ab welcher Fertigkeit und Stufe es geht. Er plant nicht mehr über den letzten Rang hinaus, den es gibt.",
            "|cff7C6CFFFarben wie im Spiel|r – die Schwellen von fast 600 Rezepten stimmen jetzt mit dem aktuellen Client überein; manche Kochrezepte waren bisher deutlich zu früh gelb.",
        },
    },
    {
        version = "1.8.1.0",
        date    = "30.10.2026",
        notes   = {
            "|cff7C6CFFPreisverläufe in der Companion|r – deine Scans am Auktionshaus merken sich jetzt auch die Namen der Gegenstände. Die Companion zeigt damit auf der Seite „Berufe“ unter „Preise“, was diese Woche billiger oder teurer geworden ist, und den Verlauf über Monate.",
        },
    },
    {
        version = "1.8.0.0",
        date    = "30.10.2026",
        notes   = {
            "|cff7C6CFFSterbezeit an der Plakette|r – auf Wunsch steht rechts neben dem Lebensbalken, in wie vielen Sekunden dein Ziel stirbt, gerechnet aus dem Schaden, den alle in den letzten Sekunden auf ihm gemacht haben.",
            "|cff7C6CFFReichen meine DoTs?|r – grün „DoTs reichen“, wenn deine laufenden Schadenszauber den Gegner auch ohne einen weiteren Zauber töten. Lass sie auslaufen und spar dir das Mana. Rot heißt: noch nachlegen.",
            "|cff7C6CFFBeides ist optional|r – Namensplaketten → Texte → Sterbezeit, ab Werk aus. Nennt das Spiel die Lebenspunkte im Kampf nicht offen, bleibt der Platz leer statt zu raten.",
        },
    },
    {
        version = "1.7.0.0",
        date    = "29.10.2026",
        notes   = {
            "|cff7C6CFFKomplexere Makros mit dem Makro-Helfer|r – neue Ziele: Heilen auf Maus, sonst Ziel, sonst dich; Angriff auf den Gegner unter der Maus; Ziel deines Ziels; dein Begleiter; Flächenzauber auf das Maus-Ziel, sonst am Mauszeiger.",
            "|cff7C6CFFBedingungen und Extras|r – unter „Erweitert“: nur im Kampf, außerhalb oder ohne Reittier, nur in einer Haltung oder Gestalt, Begleiter greift an, Schmuckstücke und eine eigene Zeile am Ende.",
        },
    },
    {
        version = "1.6.0.0",
        date    = "28.10.2026",
        notes   = {
            "|cff7C6CFFWer würfelt worauf|r – im Dungeon zeigt ein kleines Fenster, wer bei welchem Gegenstand Bedarf, Gier oder Passen gewählt hat, mit Wurf und Gewinner. Schalter: Komfort → Anzeigen.",
            "|cff7C6CFFGegnerrahmen in der Arena|r – Name, Leben, Klasse und Spezialisierung jedes Gegners; Links ins Ziel, Rechts Fokus.",
            "|cff7C6CFFGegnerliste im Schlachtfeld|r – schon vor dem Start siehst du, wer gegen dich steht, Heiler zuerst. Ein Klick nimmt ihn ins Ziel, sobald er in Sichtweite ist.",
            "|cff7C6CFFHeiler markieren|r – ein grünes Kreuz über gegnerischen Heilern, im PvP nach Spezialisierung und in Dungeons über Gegnern, die heilen.",
            "|cff7C6CFFFeind in der Nähe|r – auf Wunsch eine Meldung mit Klick ins Ziel, wenn ein feindlicher Spieler in deine Stadt kommt. Alles unter Komfort → PvP.",
        },
    },
    {
        version = "1.5.0.0",
        date    = "27.10.2026",
        notes   = {
            "|cff7C6CFFEntdecken statt Bücher|r – der Eintrag in der Navigation heißt jetzt „Entdecken“. Darin stehen die Bücher der Bibliothek und, als eigener Abschnitt, der Gemütliche Schlafsack.",
        },
    },
    {
        version = "1.4.0.0",
        date    = "27.10.2026",
        notes   = {
            "|cff7C6CFFDungeonbeute mit Dropchance|r – an fast allen Bossen steht jetzt, was in Forever fällt und wie oft, dazu die Stufe des Bosses. Was es im Spiel noch nicht gibt, sagt das, statt ewig zu laden. Neue Bosse in der Drowned City, der Shaper's Terrace und der Alcaz-Insel.",
            "|cff7C6CFFFähigkeiten der Bosse|r – unter jedem Boss steht, was er kann: Name und Beschreibung jeder Fähigkeit, direkt aus dem Spiel.",
            "|cff7C6CFFFlugzeit mit Zwischenstopps|r – wann du an jedem Halt bist, und auf Wunsch landest du schon am nächsten. Ein Knopf öffnet die Flugspiele.",
            "|cff7C6CFFGemütlicher Schlafsack|r – auf der Seite „Bücher“ die ganze versteckte Questreihe: jeder Schritt mit Karte, Weg und Questpfeil, erledigt oder offen.",
            "|cff7C6CFFGewinn beim Herstellen|r – auf der Seite „Berufe“ unter „Gewinn“: was jedes deiner Rezepte nach dem Auktionshaus-Scan einbringt, nach Gebühr und Materialkosten.",
        },
    },
    {
        version = "1.3.0.0",
        date    = "27.10.2026",
        notes   = {
            "|cff7C6CFFAngeln mit einer Taste|r – eine Taste wirft aus, holt den Schwimmer ein, wenn er anbeißt, und nimmt die Beute. Welche Taste, wählst du im Komfort unter „Sammeln“. Sie gilt nur mit Angel in der Hand; sonst bleibt deine eigene Belegung.",
            "|cff7C6CFFAngel-Logbuch|r – auf der Seite „Berufe“ unter „Angeln“ steht je Gebiet, wie oft du geworfen hast und was am Haken war, mit Anteil je Fang.",
        },
    },
    {
        version = "1.2.0.0",
        date    = "26.10.2026",
        notes   = {
            "|cff7C6CFFAufträge aus der Gilde|r – hat jemand im Discord etwas bei dir bestellt, öffnet sich nach dem Einloggen ein kleines Fenster: was, wie viel, für welchen Charakter, ob das Material gestellt wird. Annehmen, Erledigt oder Ablehnen geht direkt dort; mit „/wc aufträge“ holst du es jederzeit zurück.",
        },
    },
    {
        version = "1.1.0.0",
        date    = "25.10.2026",
        notes   = {
            "|cff7C6CFFGruppen aus dem Discord auf der Dungeonseite|r – wird im Discord eine Runde für einen Dungeon geplant, steht sie bei diesem Dungeon unter „Besonderheiten“: wann, wie viele dabei sind und ob du schon zugesagt hast. Dafür braucht es die Companion.",
        },
    },
    {
        version = "1.0.0.0",
        date    = "24.10.2026",
        notes   = {
            "|cff7C6CFFWeintCodex heißt jetzt ganz Forever|r – die Zählung beginnt neu bei 1.0. Alles, was du eingestellt hast, bleibt, wie es ist.",
            "|cff7C6CFFDeine Berufe in der Companion|r – WeintCodex merkt sich die Fertigkeit jedes Berufs, damit du am Desktop siehst, welcher Charakter was herstellen kann.",
        },
    },
    {
        version = "6.146.0.0",
        date    = "24.10.2026",
        notes   = {
            "|cff7C6CFFEigene Töne für „Raus da!“|r – in der Companion ausgewählt, stehen sie hier oben in der Liste der Töne. Neue Töne hört das Spiel nach einem Neustart.",
        },
    },
    {
        version = "6.145.0.0",
        date    = "23.10.2026",
        notes   = {
            "|cff7C6CFFBerufe der Gilde in Klassenfarben|r – jeder Name steht in der Farbe seiner Klasse.",
        },
    },
    {
        version = "6.144.1.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDer Skill-Weg ist beim nächsten Öffnen wieder da|r – × blendet ihn nur aus, bis du das Berufsfenster schließt.",
        },
    },
    {
        version = "6.144.0.1",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFKarten zeigen nur noch ihre eigenen Punkte|r – die Händlerpunkte aus der Merkliste blieben auf der Karte anderer Rezepte stehen.",
        },
    },
    {
        version = "6.144.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFHändler erreichen auch Spätkommer|r – wer sich später einloggt, fragt nach und bekommt die Händler der Gilde, wie schon die Berufe.",
        },
    },
    {
        version = "6.143.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFGefundene Händler teilt die Gilde still|r – wer Handwerkswaren verkauft, siehst du jetzt auch, wenn ein Gildenmitglied mit WeintCodex den Händler geöffnet hat („von …“).",
        },
    },
    {
        version = "6.142.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFErinnerungen schlucken keine Klicks mehr|r – liegt ein Fenster über einer Erinnerung (z. B. Gift), bekommt das Fenster den Klick, nicht die Waffe.",
        },
    },
    {
        version = "6.141.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDer Planer sagt, was ein Klick tut|r – Hinweise über Weg und Einkaufsliste, dazu „Ganze Einkaufsliste auf die Merkliste“.",
        },
    },
    {
        version = "6.140.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFMerkliste: Menge direkt eintippen|r – jedes vorgemerkte Rezept und jeder Gegenstand hat ein Feld für die Anzahl (Enter übernimmt) und ein × zum Entfernen.",
        },
    },
    {
        version = "6.139.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFEigene Ziele erledigen sich selbst|r – hast du eine selbst gesetzte Markierung (oder einen Händler, ein Buch …) erreicht und gehst wieder weg, verschwinden Pfeil und Markierung. Quests bleiben wie bisher.",
        },
    },
    {
        version = "6.138.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFAlle Händler auf der Karte|r – jeder gesehene Händler eines Gegenstands hat seinen Punkt; Maus über den Händler lässt seinen Punkt pulsieren, ein Klick wählt ihn, und der Questpfeil führt zu genau diesem.",
        },
    },
    {
        version = "6.137.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFMerkliste beim Händler deutlicher|r – der ganze Platz leuchtet golden mit dickem Rand und „Merkliste · fehlt N“ auf einem Schild.",
            "|cff7C6CFFWeintCodex merkt sich, wer Handwerkswaren verkauft|r – in der Merkliste steht rechts der Händler mit Titel, Gebiet, Preis und Karte samt Pin, dazu der Questpfeil dorthin.",
        },
    },
    {
        version = "6.136.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDie Addon-Liste im Stil der Oberfläche|r – ohne Metallrahmen und rote Knöpfe, mit flacher Suche, wie die anderen Fenster.",
        },
    },
    {
        version = "6.135.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDie Merkliste leuchtet beim Händler|r – was dir noch fehlt (z. B. Verbleite Phiolen), pulsiert im Händlerfenster mit der fehlenden Menge; auch der Tooltip sagt es.",
        },
    },
    {
        version = "6.134.0.1",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFMerkliste überlappt die Details nicht mehr|r – die Liste wird schmaler, sobald rechts ein Gegenstand gezeigt wird.",
        },
    },
    {
        version = "6.134.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFEinkaufsliste auf die Merkliste|r – ein Klick auf einen Gegenstand im Planer merkt ihn vor.",
            "|cff7C6CFFGegenstände der Merkliste mit Details|r – Klick zeigt rechts Auktionspreis, Preisverlauf der letzten 7 Tage und wo du es findest: eigene Sammelstellen auf der Karte oder Dungeonbeute.",
        },
    },
    {
        version = "6.133.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDer Skill-Weg führt dich bis zum Ende des Berufs|r – „mach so viele hiervon, dann zum Lehrer, lerne dieses Rezept, dann so viele davon“, mit dem nächsten Rang beim Lehrer und Händlerrezepten, wo der Lehrer nichts hat. Ein Rezept bleibt, solange es noch fast sicher Punkte bringt.",
        },
    },
    {
        version = "6.132.0.1",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFSkill-Weg rechts neben den Berufsreitern|r – er lag über ihnen und folgt jetzt der gewählten Optik (z. B. Transparent).",
        },
    },
    {
        version = "6.132.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFSkill-Weg direkt am Berufsfenster|r – neben dem Fenster steht, was du am besten herstellst, um den offenen Beruf hochzubringen: Rezept, Anzahl und Fertigkeitsbereich in den Farben des Berufsfensters. Mit × einklappen, mit „Skill-Weg“ wieder zeigen.",
        },
    },
    {
        version = "6.131.4.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFF„Taschen voll“ sagt, warum nichts zum Tauschen da ist|r – statt „alles geschützt“ steht dort, was deine Taschen füllt (z. B. Grünes, Verbrauchbares, Handwerk) und wie du Grünes zuschaltest.",
        },
    },
    {
        version = "6.131.3.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDebuff-Rand im Gruppenrahmen eingerückt|r – er liegt jetzt innerhalb des Rahmens, auch wenn das Spiel ihn im Kampf neu zeigt.",
        },
    },
    {
        version = "6.131.2.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDie Debuff-Hervorhebung bleibt im Gruppenrahmen|r – der farbige Rand bei Krankheit, Gift, Magie und Fluch ragte in den Spieler darunter.",
        },
    },
    {
        version = "6.131.1.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDer Planer plant den Beruf, den du links wählst|r – ein Werkzeug bleibt dabei offen, statt zu den Rezepten zurückzuspringen.",
        },
    },
    {
        version = "6.131.0.2",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDer Auswahlrahmen der Gruppe ist wieder ganz zu sehen|r – der Lebensbalken lag über seinem Rand.",
        },
    },
    {
        version = "6.131.0.1",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDie Kraftleiste bleibt im eigenen Gruppenrahmen|r – sie ragte bis an den Rahmen darunter.",
        },
    },
    {
        version = "6.131.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDer Berufe-Planer kennt die Farben|r – orange und gelbe Rezepte gehen vor, grüne nur, wenn es nichts anderes gibt, und dann als „Glückssache“ markiert. Graue plant er nie.",
        },
    },
    {
        version = "6.130.0.1",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFKein Fehler mehr an den Gruppenrahmen|r – beim Aufbau der Gruppe meldete das Spiel einen Lua-Fehler.",
        },
    },
    {
        version = "6.130.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFAufgeräumte Gruppenrahmen|r – Namen mit Kontur gut lesbar, Rollensymbol und Leiterkrone liegen nicht mehr übereinander, die Kraftleiste ist eine dünne Linie am unteren Rand.",
        },
    },
    {
        version = "6.129.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFWerkzeuge für Berufe|r – auf der Seite „Berufe“ oben: wer in der Gilde und unter deinen Charakteren welches Rezept kann (auch im Tooltip „Herstellbar von …“), ein Planer mit dem günstigsten Weg und Einkaufsliste, eine Merkliste mit fehlenden Reagenzien und die Abklingzeiten aller Charaktere.",
            "|cff7C6CFFDie Goldmünze erscheint jetzt auch im Questfenster des Spiels|r – nicht nur im Gespräch im Codex-Stil.",
        },
    },
    {
        version = "6.128.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDie wertvollste Belohnung trägt eine Goldmünze|r – bei Quests mit Auswahl siehst du sofort, welcher Gegenstand beim Händler am meisten bringt.",
        },
    },
    {
        version = "6.127.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFRuhigere Kämpfe|r – Namensplaketten werden in ruhigen Momenten vorbereitet statt erst, wenn viele Gegner auftauchen, und das Taschenfenster baut sich beim Umräumen nicht mehr bei jeder Kleinigkeit neu auf.",
        },
    },
    {
        version = "6.126.2.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFAuch Verbrauchbares wandert in die Bank|r – Essen, Tränke und alles mit Wirkung wird jetzt wie mit der Maus in einen freien Platz gelegt.",
        },
    },
    {
        version = "6.126.1.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFEin Rechtsklick genügt|r – Kategorien wandern jetzt Stück für Stück zwischen Taschen und Bank, statt dass das Spiel die meisten Gegenstände verwirft.",
        },
    },
    {
        version = "6.126.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDeine Bank nach Kategorien|r – neben der Bank zeigt ein Fenster alles, was darin liegt, geordnet wie deine Taschen. Rechtsklick nimmt heraus, Rechtsklick auf eine Überschrift die ganze Kategorie. Einschalten unter Taschen → Kategorien.",
            "Die Ansicht der Gildenbank ist wieder entfernt.",
        },
    },
    {
        version = "6.125.1.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFTaschen nach Kategorien und Gildenbank nach Kategorien|r sind während der Beta ab Werk aus – einschalten unter Taschen → Allgemein bzw. Taschen → Kategorien.",
        },
    },
    {
        version = "6.125.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFKategorien umsortieren|r – unter Taschen → Kategorien legst du die Reihenfolge fest.",
            "|cff7C6CFFGildenbank nach Kategorien|r – neben der Gildenbank zeigt ein Fenster das offene Fach geordnet wie deine Taschen. Rechtsklick nimmt heraus, Rechtsklick auf eine Überschrift die ganze Kategorie. Und bei offener Gildenbank lagert der Rechtsklick auf eine Taschen-Kategorie dort ein.",
        },
    },
    {
        version = "6.124.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFEigene Kategorien in den Taschen|r – unter Taschen → Allgemein anlegen, dann im Taschenfenster einen Gegenstand auf die Überschrift ziehen. Er bleibt dort, auch beim nächsten Plündern. Das geht genauso mit den eingebauten Kategorien.",
        },
    },
    {
        version = "6.123.2.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFGanze Kategorien in die Bank|r – bei offener Bank legt ein Rechtsklick auf eine Überschrift in den Taschen (etwa „Handwerk“) alles daraus in die Bank.",
        },
    },
    {
        version = "6.123.1.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFKein „Jetzt neu laden“ mehr beim bloßen Öffnen|r der Einstellungen – nur, wenn du wirklich etwas änderst, das ein Neuladen braucht.",
        },
    },
    {
        version = "6.123.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFTaschen nach Kategorien|r – Quest, Ausrüstung, Verbrauchbar, Handwerk, Schrott und mehr, nebeneinander gepackt. Neu Geplündertes steht oben unter „Neu“ und sortiert sich beim nächsten Öffnen von selbst ein. Kategorien an- und abschaltbar unter Taschen → Allgemein.",
        },
    },
    {
        version = "6.122.3.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFGift auf die Nebenhand|r – an der Erinnerung „Nebenhand“ legt der Linksklick das Gift jetzt auf die Nebenhand (rechts: Haupthand).",
            "|cff7C6CFFDeckkraft bei Transparent wirkt weiter|r – auch der Grund der Aktionsknöpfe, der Lebens- und Ressourcenbalken und der Zauberleiste wird durchsichtiger.",
            "|cff7C6CFFTaschen mit dezentem Holz|r beim Aussehen Holz.",
        },
    },
    {
        version = "6.122.2.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFF„Klassisch“ heißt jetzt „Holz“|r – und reicht weiter: Schadensanzeige, Questliste, Minikarte, die Leiste über dem Chat und die Knöpfe im Spielmenü tragen Holz und gelben Rand.",
        },
    },
    {
        version = "6.122.1.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFKlassisch: dünnerer gelber Rand|r – an allen Flächen 1 statt 2 Bildpunkte, der Ring um die runden Bilder schmaler.",
        },
    },
    {
        version = "6.122.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDas Aussehen gilt jetzt auch für die Fenster des Spiels|r – Charakter, Gilde, Händler, Taschen und Co. tragen bei Klassisch Holz, bei Transparent lassen sie die Welt durchscheinen.",
            "|cff7C6CFFAuch Tooltip, Chat und Swing-Leiste|r folgen dem gewählten Aussehen.",
        },
    },
    {
        version = "6.121.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFTransparent nach Wunsch|r – unter Allgemein stellst du die Deckkraft ein, von fast deckend bis ganz ausgeblendet.",
            "|cff7C6CFFKlassisch ist jetzt aus Holz|r – Rahmen, Leisten und Fenster mit Holzmaserung und gelbem Rand.",
        },
    },
    {
        version = "6.120.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFJede Funktion im Willkommens-Assistenten hat ihr eigenes Bild|r – fahr mit der Maus über einen Helfer, und rechts siehst du, was er tut.",
            "|cff7C6CFFDie vier Arten auszusehen als eigene Bilder|r – Wie bisher, Schwarz, Transparent und Klassisch nebeneinander vergleichbar.",
        },
    },
    {
        version = "6.119.1.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFWeitere echte Bilder im Willkommens-Assistenten|r – Namensplaketten, Schadensanzeige und die kleinen Helfer.",
        },
    },
    {
        version = "6.119.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFDer Willkommens-Assistent zeigt echte Bilder aus dem Spiel|r – Übersicht, Fenster, Erinnerungen und Questpfeil.",
        },
    },
    {
        version = "6.118.2.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFNur Überschriften tragen Raute und Linie|r – in Listen, die ihre Zeilen weiterverwenden (Vermächtnis, Ruf, Charakter …), behielten einfache Einträge die Verzierung einer früheren Überschrift.",
            "|cff7C6CFFBeim Scrollen sofort im WeintCodex-Stil|r – neue Zeilen einer Liste werden gestaltet, sobald sie erscheinen, statt einen Augenblick später.",
        },
    },
    {
        version = "6.118.1.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFNeue Klassen bekommen ihre Erinnerungen|r – wer schon Regeln für andere Klassen hatte, bekam beim ersten Charakter einer neuen Klasse keine Vorschläge. Jetzt kommen sie einmal je Klasse dazu.",
        },
    },
    {
        version = "6.118.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFRegeln, die erst später greifen, stehen schon in der Liste|r – unter Erinnerungen → Regeln ausgegraut mit „aktiv ab Stufe …“.",
        },
    },
    {
        version = "6.117.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFErinnerungen nur für das, was du schon kannst|r – ein Buff, den der Lehrer erst auf einer höheren Stufe lehrt, wird nicht verlangt. Begleiter erst mit Zähmen bzw. Beschwören, Gifte ab Stufe 20, Waffenzauber des Schamanen erst, wenn einer gelernt ist.",
            "|cff7C6CFFPaladine als Tank|r werden an Zorn der Gerechtigkeit erinnert.",
        },
    },
    {
        version = "6.116.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFChat und Minikarte im Gestaltungsmodus verschieben|r – genauso wie die Aktionsleisten, ohne Bearbeitungsmodus des Spiels.",
        },
    },
    {
        version = "6.115.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFAktionsleisten im Gestaltungsmodus verschieben|r – ziehen, loslassen, und die Leiste steht am neuen Platz. Der Bearbeitungsmodus des Spiels wird dafür nicht mehr gebraucht. Nur außerhalb des Kampfes.",
        },
    },
    {
        version = "6.114.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFNeue Charaktere starten mit den Aktionsleisten 2 bis 5|r – sie sind gleich beim ersten Einloggen an.",
            "|cff7C6CFFLeisten an- und ausschalten in WeintCodex|r – unter Aktionsleisten → Leisten, ohne Umweg über die Optionen des Spiels.",
        },
    },
    {
        version = "6.113.4.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFStufe im kleinen Kreis|r einen Bildpunkt zurück nach links.",
        },
    },
    {
        version = "6.113.3.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFStufe im kleinen Kreis|r rückt das letzte Stück in die Mitte.",
        },
    },
    {
        version = "6.113.2.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFStufe im kleinen Kreis am runden Bild|r steht mittig; der Kreis sitzt wieder an seinem alten Platz.",
        },
    },
    {
        version = "6.113.1.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFStufe am runden Zielbild|r sitzt weiter im Kreis.",
        },
    },
    {
        version = "6.113.0.0",
        date    = "22.10.2026",
        notes   = {
            "|cff7C6CFFAuktionspreise bleiben ohne Scan aktueller|r – wenn du im Auktionshaus einen Gegenstand anklickst oder kaufst, merkt sich WeintCodex das jetzt günstigste Angebot. Ein billiges Angebot, das längst weg ist, steht so nicht mehr im Tooltip.",
            "|cff7C6CFFPreise von anderen Spielern|r sind im Tooltip wieder als solche gekennzeichnet.",
        },
    },
    {
        version = "6.112.0.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFZahlen auf Abklingzeiten und Schnell-Plündern|r sind nach der ersten Einrichtung an. Danach gehören beide Einstellungen dir – ausschalten bleibt aus.",
        },
    },
    {
        version = "6.111.0.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFWeiter wegzoomen|r – unter Komfort → Alltag → Anzeigen stellst du ein, wie weit die Kamera vom Charakter weg darf. „Wie im Spiel“ gibt die Einstellung des Spiels zurück.",
        },
    },
    {
        version = "6.110.5.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFKein Dauer-Hinweis für schwächere Elixiere|r – sagt das Spiel beim Benutzen „Ein mächtigerer Zauber ist bereits aktiv“, schweigt die Erinnerung zu diesem Elixier, bis der stärkere Buff ausgelaufen ist.",
        },
    },
    {
        version = "6.110.4.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFFlugzeit über den Flugspielen|r – solange ein Flugspiel offen ist, steht die Flugzeitleiste direkt über dem Fenster statt darunter verdeckt. Danach wieder an ihrem Platz.",
        },
    },
    {
        version = "6.110.3.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFRunde Rahmen: Schrift frei|r – Name beim Spieler und Leben beim Ziel rücken ein Stück vom runden Porträt weg, statt unter dem Ring zu beginnen.",
        },
    },
    {
        version = "6.110.2.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFRundes Porträt wieder als Bild|r – ein bewegter Kopf lässt sich im Spiel nicht rund zuschneiden: er wurde abgeschnitten oder ragte über den Ring. Rund zeigt jetzt sauber das Bild; bewegt bleibt der Kopf in der flachen Form.",
        },
    },
    {
        version = "6.110.1.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFRundes Porträt ohne Kanten|r – der bewegte Kopf wurde an einem kleinen Quadrat abgeschnitten. Jetzt füllt er den Kreis mit etwas Abstand. Die Stufe sitzt auf der Seite zum Balken.",
        },
    },
    {
        version = "6.110.0.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFRundes Porträt bewegt sich|r – mit Porträt „3D-Modell“ ist der Kopf im runden Rahmen animiert. „Bild“ zeigt wie bisher das stehende Bild.",
        },
    },
    {
        version = "6.109.0.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFRundes Porträt im eigenen Design|r – Ring und Stufenplakette tragen Rand und Fläche des gewählten Designs: schwarz, transparent oder golden (Klassisch).",
        },
    },
    {
        version = "6.108.0.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFSpieler- und Zielrahmen klassisch|r – rundes Porträt mit goldenem Ring und die Stufe als kleine Plakette. Kommt von selbst mit dem Design „Klassisch“; je Rahmen unter Einheitenrahmen → Form auch einzeln.",
        },
    },
    {
        version = "6.107.0.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFAlle Leisten ab Werk sichtbar|r – weitere Aktionsleisten verschwanden außerhalb des Kampfes ganz. Neue Spieler sehen jetzt alles; ausblenden geht unter Allgemein → Ruhe und Kampf.",
            "|cff7C6CFFNeuer Charakter: „Frisch beginnen“|r – in der Profilfrage ein eigenes Profil mit den Grundeinstellungen statt einer Kopie.",
        },
    },
    {
        version = "6.106.0.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeiten von WeintCodex ab Werk|r – wer noch nie gewählt hat, bekommt den eigenen Manager; die Anzeige des Spiels geht dafür aus. Zurück auf Blizzard: Erinnerungen → Abklingzeitmanager.",
            "|cff7C6CFFSammel-Atlas ab Werk an|r – Fundstellen von Kräutern, Erz und Truhen auf Welt- und Minikarte.",
            "|cff7C6CFFDesign jederzeit wechseln|r – „Design der Oberfläche“ steht jetzt ganz oben unter Einstellungen → Allgemein.",
        },
    },
    {
        version = "6.105.0.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFWillkommen, einfacher|r – vier Schritte statt acht: Willkommen, Aussehen, Helfer, fertig. Bei den Helfern reicht ein Klick auf „Empfohlen“; wer mag, wählt selbst.",
            "|cff7C6CFFErscheinungsbild wählbar|r – Schwarz, Transparent (die Welt scheint durch) oder Klassisch (warm, mit goldenem Rand). Im Willkommen mit Vorschau, später unter Einstellungen → Allgemein.",
        },
    },
    {
        version = "6.104.0.0",
        date    = "21.10.2026",
        notes   = {
            "|cff7C6CFFLehrer: wo lerne ich das?|r – ein Klick auf einen Zauber zeigt rechts den nächsten Lehrer deiner Klasse mit kleiner Karte und Pin. „Questpfeil hierhin“ führt dich hin. Noch ein Klick wählt ab.",
        },
    },
    {
        version = "6.103.5.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFQuestpfeil ruhiger|r – er zeigt jetzt aufs Ziel, solange der Weg ungefähr geradeaus geht. Nur wenn wirklich etwas im Weg ist (Berg, Wasser, Mauer), folgt er dem Laufweg. Kein Zittern mehr bei jedem kleinen Knick.",
        },
    },
    {
        version = "6.103.4.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFQuestpfeil ohne Umweg|r – nahe einer unsichtbaren Abschnittsgrenze der Welt zeigte der Pfeil oft zur Seite und nannte eine zu große Entfernung. Jetzt sucht er auch den direkten Weg über das Gelände und nimmt den kürzeren.",
        },
    },
    {
        version = "6.103.3.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFElixiere und Schriftrollen genauer|r – kein Vorschlag mehr, wenn schon ein Elixier oder eine Rolle für denselben Wert wirkt (etwa Rüstung). Für andere Werte schlägt die Erinnerung beides wieder vor – die pauschale Sperre der letzten Fassung war zu grob.",
        },
    },
    {
        version = "6.103.2.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFElixier oder Schriftrolle|r – ist eine Schriftrolle aktiv, schlägt die Erinnerung kein Elixier mehr vor, und umgekehrt. Beides zugleich geht auf Forever nicht.",
        },
    },
    {
        version = "6.103.1.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFZorn der Gerechtigkeit|r hat jetzt eine eigene Uhr (30 Minuten) bei den Buffzeiten. Läuft er ab, meldet die Erinnerung „fehlt“ auch im Kampf – wenn „Auch im Kampf“ an ist. Das gilt für jeden selbst gewirkten Buff mit bekannter Dauer.",
        },
    },
    {
        version = "6.103.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFEinstellungen aufgeräumt|r – Komfort ist nicht mehr ein Eintrag mit 17 Reitern, sondern vier Themen in der Seitenleiste: Alltag, Kampf & Gruppe, Welt & Karte, Handel & Gespräche. Alles steht, wo man es sucht; Gespeichertes bleibt, wie es war.",
            "|cff7C6CFFNichts mehr versteckt|r – den Knopf „Erweitert“ gibt es nicht mehr. Seltener Gebrauchtes steht immer sichtbar unten auf der Seite unter „Feineinstellungen“.",
            "|cff7C6CFFFlugspiele|r stehen jetzt unter Welt & Karte.",
            "|cff7C6CFFTaschen-Fehlerbericht genauer|r – der Bericht nennt jetzt den Moment, in dem Bank- oder Postfenster gestört wurden. Hilft, „Verboten: UseContainerItem()“ endlich zu finden.",
        },
    },
    {
        version = "6.102.2.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFSegen: kein Fehler mehr beim Angreifen|r – der Knopf wurde beim Kampfbeginn noch umgestellt, das sperrt das Spiel. Im Kampf ändert sich jetzt nur die Zeile „Im Kampf“.",
        },
    },
    {
        version = "6.102.1.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFKomfort → Segen nur für Paladine|r – andere Klassen sehen die Seite nicht mehr.",
        },
    },
    {
        version = "6.102.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFSegen: große Segen|r – kennst du einen großen Segen und sollen alle einer Klasse denselben bekommen, segnet ein Klick die ganze Klasse (abschaltbar). Die falsche Aussage „gibt es auf Forever nicht“ ist weg.",
            "|cff7C6CFFNur noch 60-Minuten-Segen zur Wahl|r – Macht, Weisheit, Könige, Licht.",
        },
    },
    {
        version = "6.101.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFSegen je Klasse und Rolle|r – erst die Klasse wählen, dann je Rolle den Segen: Druide Tank/Heiler/Nahkampf/Zauberschaden, Schamane Heiler/Nahkampf/Zauberschaden usw. Darunter steht der Überblick aller Klassen.",
            "|cff7C6CFFRolle aus den Talenten|r – WeintCodex liest, wie jemand geskillt ist: deine Talente direkt, die der anderen durch kurzes Betrachten (nur außerhalb des Kampfes, einer nach dem anderen). Ohne Talente gilt die Gruppenrolle.",
        },
    },
    {
        version = "6.100.1.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFSegen: frei verschiebbar und verschwindet|r – den Rahmen einfach mit der Maus ziehen (außerhalb des Kampfes), der Platz wird gemerkt. Sind alle gesegnet, verschwindet er und kommt wieder, sobald jemand seinen Segen braucht.",
        },
    },
    {
        version = "6.100.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFPaladine: Segen verteilen|r – neue Seite Komfort → Segen: je Klasse (und unter „Erweitert“ je Rolle) einen Segen festlegen. Ein kleiner Rahmen mit „Buffen“ setzt bei jedem Klick den nächsten fehlenden Segen auf das richtige Gruppenmitglied – nachdenken entfällt. Auch als Taste belegbar. Nur außerhalb des Kampfes.",
        },
    },
    {
        version = "6.99.1.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFSeelensplitter: löschen wie früher|r – das Spiel löscht nur während einer Eingabe. WeintCodex löscht überzählige Splitter deshalb beim nächsten Tastendruck oder Klick in die Welt (laufen, zaubern) – fühlt sich an wie von selbst, die Taste wirkt trotzdem. Keine Fehlermeldung mehr.",
        },
    },
    {
        version = "6.99.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFHexenmeister: Seelensplitter begrenzen|r – unter Komfort → Automatik stellst du ein, wie viele Seelensplitter du behältst (1–40); jeder weitere wird gleich gelöscht. Nur Seelensplitter, nie im Kampf. Lässt das Spiel das Löschen nur auf Klick zu, erscheint ein Knopf „… zu viel – löschen“.",
        },
    },
    {
        version = "6.98.2.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: jede Reihe einzeln einstellen|r – Klick auf den Kopf einer Spalte („Menü ›“): Symbolgröße, waagerecht oder senkrecht, Symbole je Zeile, Abstand und „Nur im Kampf zeigen“ – für Wichtig, Weitere und jede eigene Reihe. Die Buffs-Reihe unter „Erweitert“.",
        },
    },
    {
        version = "6.98.1.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: neue Reihen erscheinen sofort|r – die Einstellungsseite baut sich nach „Reihe hinzufügen“, Umbenennen, Löschen und Ziehen neu auf; die neue Spalte steht direkt da (bis drei nebeneinander, „Aus“ rutscht darunter).",
            "|cff7C6CFFEigene Reihen löschen|r – über den Kopf der Spalte („Menü ›“) oder unter „Erweitert“ → „Reihe löschen …“.",
            "|cff7C6CFFProfil-Export mit Abklingzeitmanager|r – Export und Import nehmen jetzt auch den eigenen Abklingzeitmanager mit: Wahl, Zauber und Reihenfolge, eigene Reihen, Töne, Leuchten.",
        },
    },
    {
        version = "6.98.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: eigene Reihen|r – bis zu sechs weitere Reihen mit eigenem Namen anlegen („Neue Reihe“ → „Reihe hinzufügen“). Jede ist eine Spalte zum Hineinziehen und ein eigener Rahmen im Gestaltungsmodus. Klick auf ihren Spaltenkopf: umbenennen, Symbolgröße, löschen.",
        },
    },
    {
        version = "6.97.3.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: grau auch im Kampf|r – im Kampf hält das Spiel die Abklingzeit geheim; WeintCodex rechnet sie jetzt ab deinem Wirken selbst mit (Länge einmal außerhalb des Kampfes gelernt), Arkaner Schuss und Co. werden grau.",
            "|cff7C6CFFTauschfenster kompakter|r – Beute oben, Taschenplatz darunter, Knopf darunter; schmal statt langgezogen. Daneben steht klar „Lohnt sich“ oder „Lohnt nicht – dein Platz ist mehr wert“.",
        },
    },
    {
        version = "6.97.2.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFVolle Taschen: Fenster kommt immer|r – passt Beute nicht mehr hinein, zeigt das Fenster jetzt jedes Mal den Vergleich mit deinem billigsten Platz. Lohnt der Tausch nicht, steht dort „Trotzdem tauschen“; ist alles geschützt, sagt es das.",
            "|cff7C6CFFHändler- und Auktionspreis|r – im Fenster stehen für Beute und Taschenplatz beide Preise nebeneinander.",
        },
    },
    {
        version = "6.97.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: Ziehen sichtbar|r – der gezogene Zauber hängt an der Maus, und die Zeile, vor der er landet, leuchtet auf.",
            "|cff7C6CFFErklärung über den Spalten|r – kurz, was Wichtig/Weitere/Aus bedeuten und wie Ziehen und Klicken funktionieren.",
        },
    },
    {
        version = "6.96.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: grau bei Abklingzeit|r – ein Zauber ist jetzt auch grau, solange seine Abklingzeit läuft, nicht nur wenn er gerade nicht geht.",
            "|cff7C6CFFLeuchten einstellbar|r – unter „Erweitert“: pulsieren an/aus, Farbe (Grün, Gold, Klassenfarbe, Rot, Blau, Weiß) und Stärke.",
        },
    },
    {
        version = "6.95.1.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFKomfort → Sammeln: „Volle Taschen beim Looten“|r – der Abschnitt mit dem Schalter für das Fenster „Löschen & looten“ steht jetzt wirklich dort (Grünes und Auktionspreis unter „Erweitert“).",
        },
    },
    {
        version = "6.95.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: alle Töne des Spiels|r – das Tonmenü bietet jetzt dieselben Töne wie der Abklingzeitmanager von Blizzard: Tiere, Geräte, Treffer, Instrumente, Kurz, Warcraft 2 und Warcraft 3, mit den Namen des Spiels. Dazu die eigenen Töne und Vorlesen.",
        },
    },
    {
        version = "6.94.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFVolle Taschen beim Looten|r – passt Beute nicht mehr und ist sie mehr wert als dein billigster Platz, öffnet sich ein Fenster: Beute gegen Taschenplatz, Knopf „Löschen & looten“. Gelöscht wird nur auf deinen Klick. Die Seite „Ausmisten“ ist dafür weg.",
            "|cff7C6CFFNie vorgeschlagen|r – Werkzeuge der Berufe (Kürschnermesser, Spitzhacke, Angel …), Handwerksmaterial und Questgegenstände.",
            "|cff7C6CFFDoT-Zeit je Ziel|r – liegt Schlangenbiss auf zwei Gegnern, zeigt der Abklingzeitmanager beim Zielwechsel die Restzeit des jeweiligen Ziels.",
        },
    },
    {
        version = "6.93.2.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: Klicken und Ziehen|r – geht in den drei Spalten wieder; die Spalten lagen über den Zaubern und schluckten jeden Klick.",
        },
    },
    {
        version = "6.93.1.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: Klickfeld erscheint|r – Rang, Leuchten, Ton und Spalte öffnen sich jetzt wirklich neben dem Zauber; vorher schnitt die Seite das Feld ab.",
            "|cff7C6CFFEinstellungen: Größe ändern|r – Griff unten rechts zieht das Fenster höher oder niedriger, Strg + Mausrad über der linken Leiste macht es größer oder kleiner. Beides wird gemerkt.",
        },
    },
    {
        version = "6.93.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: Tonhinweis wie im Spiel|r – Menü mit Gruppen (WeintCodex, Warnungen und Hinweise des Spiels, Huhn) und „Vorlesen“, dazu „Ton wann“: verfügbar oder DoT ausgelaufen.",
            "|cff7C6CFFAusgegraut, wenn nicht nutzbar|r – kann ein Zauber gerade nicht gewirkt werden (Proc fehlt, kein Mana), ist sein Symbol grau und wird wieder farbig, sobald er geht.",
            "|cff7C6CFFLeuchten für DoTs|r – „Leuchten: wenn DoT fehlt/ausläuft“ macht Schlangenbiss und Co. hell, wenn sie auf deinem Ziel fehlen oder in 3 s auslaufen. Ab Werk für DoTs gewählt.",
        },
    },
    {
        version = "6.92.1.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: Ziehen zwischen Spalten|r – klappt wieder; zusätzlich schaltet „Spalte“ im Klickfeld eines Zaubers um. Das verwirrende „Licht“ hinter jedem Zauber ist weg, rechts steht nur noch „Ton“, wenn einer eingestellt ist.",
            "|cff7C6CFFTaschen: Ausmisten im Taschenfenster|r – neuer Knopf „Ausmisten“ neben „Sortieren“ umrandet die billigsten Plätze gold; unten steht, wie viele es sind und was sie wert sind.",
        },
    },
    {
        version = "6.92.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: drei Spalten|r – Wichtig, Weitere und Aus nebeneinander. Ziehen ordnet innerhalb einer Spalte oder schiebt in eine andere.",
            "|cff7C6CFFJe Zauber einstellbar|r – ein Klick öffnet Rang, Leuchten und Ton, wenn der Zauber bereit ist.",
            "|cff7C6CFFDoT-Laufzeit|r – eigene DoTs wie Schlangenbiss zeigen am Symbol, wie lange sie auf deinem Ziel noch laufen (rückwärts laufende Uhr).",
            "|cff7C6CFFBlizzards Manager ausgegraut|r – solange oben nicht „Blizzard“ gewählt ist.",
        },
    },
    {
        version = "6.91.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: alle Zauber|r – die Liste liest jetzt dein ganzes Zauberbuch, je Zauber den höchsten Rang. Was nicht in der Voreinstellung steht, ist zunächst „Aus“.",
            "|cff7C6CFFAbklingzeitmanager: Reihenfolge per Ziehen|r – einen Zauber in der Liste auf einen anderen ziehen setzt ihn davor.",
            "|cff7C6CFFAbklingzeitmanager: selbst hinzufügen|r – Zauber oder Gegenstand per Name oder Nummer eintragen oder direkt aus Zauberbuch und Taschen auf die Liste ziehen; Rechtsklick entfernt ihn wieder. Gegenstände zeigen ihre Abklingzeit.",
        },
    },
    {
        version = "6.90.1.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager: Leuchten|r – liegt jetzt als Rand um das Symbol statt als grüne Fläche darüber.",
            "|cff7C6CFFAbklingzeitmanager: Anordnung|r – waagerecht oder senkrecht und „Symbole je Zeile“ zum Umbrechen; in der Zauberliste steht der Rang, ein Tooltip zeigt den Zauber.",
        },
    },
    {
        version = "6.90.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFEigener Abklingzeitmanager|r – unter Erinnerungen → Abklingzeitmanager wählst du jetzt „Blizzard“, „WeintCodex“ oder „Keiner“. Der eigene zeigt drei Reihen (Wichtig, Weitere, Buffs) mit Voreinstellung je Klasse; ein Klick auf einen Zauber schaltet Wichtig → Weitere → Aus. Blizzards Anzeige wird dabei ausgeblendet und beim Zurückwechseln wiederhergestellt.",
            "|cff7C6CFFTaschen: Ausmisten|r – zeigt die billigsten Plätze in deinen Taschen mit Wert und Grund, „Behalten“ je Gegenstand. Sind die Taschen beim Looten voll, markiert eine Goldmünze Beute, die mehr wert ist, und der Platz, der dafür weichen könnte, leuchtet. Gelöscht wird nie von selbst.",
            "|cff7C6CFFMessenger: Antworten-Taste|r – „Auf Flüstern antworten“ (R oder deine eigene Belegung) öffnet jetzt verlässlich das Fenster.",
        },
    },
    {
        version = "6.89.1.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFBeute: Suchfeld|r – deutlich sichtbar: eine runde Leiste über die ganze Breite mit Lupe, größerer Schrift und einem Rand in deiner Klassenfarbe, sobald du tippst. Ein Klick irgendwo in die Leiste setzt den Cursor.",
        },
    },
    {
        version = "6.89.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFFlugspiele: Bestenliste der Gilde|r – je Spiel die besten 10 aller Zeiten und die Besten auf deiner Flugstrecke, dein Eintrag hervorgehoben. Nach jedem Spiel steht dein Platz im Ergebnis. Dafür gehen Spiel, Punkte, Strecke und Flugdauer still an die Gilde; ausschaltbar unter Komfort → Flugspiele → „Bestenliste mit der Gilde teilen“.",
        },
    },
    {
        version = "6.88.0.0",
        date    = "20.10.2026",
        notes   = {
            "|cff7C6CFFHerstellzeit|r – stellst du mehrere Stücke auf einmal her (Barren verhütten, Stoff, Tränke …), zeigt eine Leiste oben: was, wie viele von wie vielen und wie lange es noch dauert. Die Dauer je Stück nennt das Spiel beim Herstellen. Komfort → Sammeln, ab Werk an; verschiebbar im Gestaltungsmodus.",
        },
    },
    {
        version = "6.87.9.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFBuffzeiten: Siegel des Furors|r – vor dem Kampf gewirkt, verschwand es gleich wieder, und im Kampf stand „fehlt“: der Abgleich mit deinen Buffs suchte es unter der Classic-Nummer und fand es nicht. Jetzt erkennt der Abgleich Buffs auch am Namen.",
        },
    },
    {
        version = "6.87.8.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFF/rl|r – das Fenster war leer bis auf „Abbrechen“: Text und Knopf „Neu laden“ lagen unter der Fläche. Jetzt sichtbar, beide Knöpfe rund; Enter funktioniert auch beim ersten Öffnen.",
        },
    },
    {
        version = "6.87.7.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFTastenbelegung|r – die Warnung „Binding header WEINTCODEX was attempted to be loaded more than once“ beim Laden ist behoben.",
        },
    },
    {
        version = "6.87.6.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFMessenger|r – Shift-Klick auf einen Stapel in den Taschen verlinkt ihn, ohne dass das Fenster zum Teilen des Stapels aufgeht – wie beim Verlinken in der Gilde.",
            "|cff7C6CFFBuffzeiten: Siegel des Furors|r – Forever wirkt manche Zauber unter einer anderen Nummer als Classic. Erkennt WeintCodex eine Nummer nicht, vergleicht es jetzt den Namen des Zaubers. /wcui prüfen nennt die zuletzt unbekannte Nummer.",
        },
    },
    {
        version = "6.87.5.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFDirekt neu laden|r – unter Tastenbelegung → AddOns → WeintCodex → „Oberfläche neu laden“ eine Taste vergeben: ein Druck lädt sofort neu, ohne Frage. Ein Chatbefehl wie /rl darf das auf Forever nicht direkt, darum fragt /rl weiter kurz nach.",
        },
    },
    {
        version = "6.87.4.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFF/rl|r – lädt die Oberfläche neu: eine kleine Frage, Enter bestätigt. Direkt neu laden dürfen Addons auf Forever nicht, darum der eine Tastendruck mehr. /reload geht wie immer. Hat schon ein anderes Addon /rl, bleibt es dessen.",
        },
    },
    {
        version = "6.87.3.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFBuffzeiten: Siegel|r – Richturteil beendet das Siegel nicht mehr. Auf Forever „entfesselt“ Richturteil nur seine Energie, das Siegel bleibt seine 30 Sekunden aktiv – WeintCodex hatte es wie in Classic als verbraucht gezählt und darum „fehlt“ gezeigt.",
        },
    },
    {
        version = "6.87.2.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFBuffzeiten|r – nach Richturteil im Kampf zeigte das „fehlt“-Symbol ein weißes Feld. Jetzt steht dort grau mit „!“ das Siegel, das du zuletzt gewirkt hast.",
        },
    },
    {
        version = "6.87.1.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFMessenger|r – Shift-Linksklick auf einen Gegenstand verlinkt ihn ins Eingabefeld, wie in der Chatzeile des Spiels.",
            "|cff7C6CFFAbklingzeitmanager|r – „Jetzt einrichten“ legt ein eigenes Profil „WeintCodex“ neben deine Profile, auch wenn du schon eins hast; dein Profil bleibt unverändert, und beim Ausschalten kehrt das vorher aktive zurück. Von selbst richtet WeintCodex weiterhin nur ein, wenn du keins hast. Siegel des Furors steht jetzt in der Buffreihe.",
        },
    },
    {
        version = "6.87.0.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFBuffzeiten aus Zaubern|r – für alle Klassen eine kleine Symbolreihe unter dem Charakter: Siegel (30 s, Richturteil verbraucht es), Aspekte, Rüstungen, Inneres Feuer, Schilde und Waffenbuffs, Schlachtruf und Haltungen, Zerhäckseln, Gestalten, Mal und Dornen. Gezählt wird ab deinem Zauber, weil das Spiel Buffs im Kampf nicht herausgibt; außerhalb des Kampfes gleicht WeintCodex mit den echten Buffs ab. Fehlt im Kampf ein Siegel oder Aspekt, wird das Symbol grau mit „!“. Erinnerungen → Buffzeiten, ab Werk an.",
        },
    },
    {
        version = "6.86.0.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager je Klasse|r – WeintCodex richtet den Abklingzeitmanager des Spiels für deine Klasse ein: oben klein deine Buffs (Siegel und Auren, Aspekte, Rüstungen, Schilde …), darunter die wichtigen Fähigkeiten. In einem eigenen Layout „WeintCodex“ – hast du schon ein eigenes, ändert sich nichts. Wirkt nach dem Neuladen. Erinnerungen → Abklingzeitmanager, ab Werk an, mit „Jetzt einrichten“.",
        },
    },
    {
        version = "6.85.0.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFBeute: Forever-Dungeons|r – stehen jetzt nach Stufe an ihrem Platz zwischen den alten Dungeons statt ganz unten und tragen „Forever neu“.",
            "|cff7C6CFFBeute: große Listen|r – WeintCodex fragt höchstens 20 Namen je Sekunde an. Bei den Sets flutete es den Server, eingegrenzt kam alles an; jetzt füllt sich auch die volle Liste nach und nach.",
        },
    },
    {
        version = "6.84.9.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFBeute|r – Namen fragt WeintCodex jetzt auf vier Wegen beim Spiel an statt nur auf einem. Nennt das Spiel nach mehreren Versuchen keinen Namen, steht „vom Spiel nicht genannt“ statt endlos „lädt …“. Rechts zeigt „Namen vom Client“, welcher Weg geantwortet hat.",
        },
    },
    {
        version = "6.84.8.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFBeute|r – Namen, die nicht kommen, fragt WeintCodex nach ein paar Sekunden erneut an (bei großen Listen wie den Sets ließ der Server Anfragen fallen – es blieb bei „lädt …“). Der Stern zum Merken ist ein Bild statt eines Zeichens, das die Schrift nicht kannte (es stand „?“). Der Hinweis über der Liste hat eine eigene Zeile und läuft nicht mehr über Suche und Liste.",
        },
    },
    {
        version = "6.84.7.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFSammel-Atlas auf der Minikarte|r – der Ring ist hauchdünn mit großem Loch: ein Vorkommen des Spiels steht ganz frei darin und wird nicht mehr angeschnitten.",
        },
    },
    {
        version = "6.84.6.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFSammel-Atlas|r – Ringe auf der Minikarte kleiner und sauberer: dünn, mit weichem Schatten statt dickem dunklem Rand. Der Knopf „Weiter“ am Pfeil ist jetzt rund wie die Farm-Leiste.",
        },
    },
    {
        version = "6.84.5.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFFarmroute: „Weiter“ am Pfeil|r – solange du einer Farmroute folgst, steht rechts am Questpfeil ein kleiner Knopf „Weiter“: ein Klick lässt den Halt aus. Auch im Kampf.",
        },
    },
    {
        version = "6.84.4.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFFarmroute: Halt überspringen|r – zu viele Gegner an einem Halt? Knopf „Halt überspringen“ in der Farm-Leiste, eine eigene Taste (Tastenbelegung → AddOns → WeintCodex) oder /wcui weiter – der Pfeil zeigt zum nächsten. Taste und Befehl gehen auch im Kampf.",
        },
    },
    {
        version = "6.84.3.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFSammel-Atlas auf der Minikarte|r – kommt dein Spielerpfeil einem Ring nahe, blendet der Ring weich aus und kommt beim Weggehen wieder.",
        },
    },
    {
        version = "6.84.2.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFFarmroute folgen|r – am Halt angekommen geht der Pfeil jetzt zum nächsten weiter. Bisher löste das Spiel beim Erreichen seinen Wegpunkt, und WeintCodex hielt das für „aufgehört“. Ein Halt gilt ab 15 m als erreicht.",
        },
    },
    {
        version = "6.84.1.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFSammel-Atlas auf der Minikarte|r – der Ring ist größer und dünner, das Vorkommen des Spiels steht ganz frei in seiner Mitte.",
        },
    },
    {
        version = "6.84.0.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFBeute|r – neue Seite unter „Dungeons“: Beute aller Dungeons, Schlachtzüge, Weltbosse, Ruf, PvP und Sets nach Instanz und Boss, mit Symbol, Qualität, Platz und Dropchance. Tooltip beim Zeigen, Shift-Klick verlinkt, Strg-Klick zeigt die Anprobe, Stern setzt auf die Wunschliste. Classic-Inhalte „aus Classic“, neue Forever-Inhalte „unbestätigt“. /wc beute",
            "|cff7C6CFFSammel-Atlas auf der Minikarte|r – der offene Ring aus 6.83.4.0 ist jetzt wirklich drin (dort fehlte die Änderung am Code).",
        },
    },
    {
        version = "6.83.4.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFSammel-Atlas auf der Minikarte|r – statt eines Symbols ein offener Ring um die gemerkte Stelle: das echte Vorkommen des Spiels bleibt in der Mitte sichtbar.",
        },
    },
    {
        version = "6.83.3.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFFarmen|r – ein zweiter Klick auf Kräuter, Erz oder Beides blendet die Fundstellen auf der Karte aus, ohne den Sammel-Atlas abzuschalten. Ein weiterer Klick zeigt sie wieder.",
        },
    },
    {
        version = "6.83.2.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFSammel-Atlas mit der Gilde|r – geteilt wurde bisher nur, was beim Sammeln eine Objektnummer hatte, und nur im selben Moment. Jetzt auch nach Name, und deine bisherigen Fundstellen gehen nach dem Einloggen langsam an die Gilde (eine Zeile alle 2 s, alle 30 Minuten erneut). Wer sie sehen will, braucht den Sammel-Atlas eingeschaltet – einen Beruf braucht man nicht.",
        },
    },
    {
        version = "6.83.1.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFQuestpfeil weniger streng|r – kleine Knicke im Laufweg schickt er nicht mehr einzeln an: läufst du die Straße entlang, zeigt er voraus statt „10 m nach links, dann wieder geradeaus“. An echten Kurven und Hindernissen zeigt er wie bisher um die Ecke.",
        },
    },
    {
        version = "6.83.0.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFWildtierkunde für Jäger|r – neuer Reiter unter „Lehrer“, nur für Jäger: alle zähmbaren Tiere nach Familien, mit Stufe, Zonen, Angriffstempo und was sie lehren, Suche, Favoriten und „neu gesehen“. Wildtierkunde auf ein Tier wirken oder es anvisieren merkt es sich. „Auf der Karte zeigen“ und „Pfeil hierhin“ führen zu den Fundorten. /wc wildtiere",
            "|cff7C6CFFSuche|r – findet jetzt auch Zauber beim Lehrer, Klassenquests, Berufe und Rezepte, Gegenstände in den Taschen aller Charaktere, Bücher, Wildtiere und jede Seite beim Namen. Umlaute dürfen als ae, oe, ue getippt werden.",
        },
    },
    {
        version = "6.82.2.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFLaufweg nach Ironforge|r – liegt das Ziel in der Stadt und du bist draußen, führt der Weg jetzt erst zum Tor statt über den Berg. Drinnen und überall sonst bleibt alles wie bisher.",
        },
    },
    {
        version = "6.82.1.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFFarmen|r – eigene Leiste unter der Quest-Leiste statt Knöpfen auf der Karte: runde Knöpfe mit Erklärung beim Zeigen. Kräuter, Erz oder Beides wählt, was Karte und Route zeigen, und stellt die Kräuter- bzw. Mineraliensuche deines Charakters mit um.",
            "|cff7C6CFFSammel-Atlas|r – erkennt die Beute jetzt auch, wenn sie vor dem Ende des Sammelzaubers oder per Schnellplündern kommt. Erst damit gehen Fundorte an die Gilde.",
            "|cff7C6CFFRoutenplaner|r – Fahrpläne, Portale und Teleports auf den neuesten Stand gebracht.",
        },
    },
    {
        version = "6.82.0.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFSammel-Atlas|r – merkt sich, wo du Kräuter, Erz, Truhen und Fischschwärme gesammelt hast, und zeigt sie auf Weltkarte und Minikarte, mit Filtern je Art. Farmroute automatisch aus einer Zone oder selbst angeklickt, der Pfeil führt von Punkt zu Punkt. Fundorte gehen still an die Gilde (nur Karte, Art und Ort). Ab Werk aus, unter Komfort → Sammeln oder /wcui sammeln.",
            "|cff7C6CFFQuestpfeil|r – ruhigere Spitze ohne Zittern; bei mehreren Fundorten eines Questziels zeigt er auf den nächsten statt auf die Gebietsmitte; Wegecken springen nicht mehr hin und her; als Geist auf Wunsch zum Geistheiler, wenn der deutlich näher ist. /wcui pfeil zeigt mehr.",
            "|cff7C6CFFLaufweg|r – 688 unmögliche Verbindungen in den Geländedaten gesperrt (vom Boden einer Stadt oder Höhle direkt auf den Berg). Ironforge in Richtung Osten ist damit noch nicht ganz behoben.",
        },
    },
    {
        version = "6.81.0.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFFlugspiele – Juwelen|r – echte Kristalle statt einfarbiger Rauten: sechs eigene, geschliffene Steine mit Facetten, Glanz und Funkeln – rund in Rot, Sechseck in Orange, Achteck in Gelb, Smaragdschliff in Grün, Dreieck in Blau, Raute in Violett. Auch an der Form unterscheidbar.",
        },
    },
    {
        version = "6.80.6.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFFlugspiele|r – das Fenster steht fest und lässt sich beim Spielen nicht mehr verschieben. Eine eigene Zeile unter dem Titel zeigt Ziel und Flugzeit, die mitläuft, und rechts die Punkte; nichts überlappt mehr die Knöpfe oder die Hinweise der Spiele.",
        },
    },
    {
        version = "6.80.5.0",
        date    = "19.10.2026",
        notes   = {
            "|cff7C6CFFGroße Prüfung vor dem Ende der Beta|r – Mahjong: nach einem abgeräumten Brett verschwanden zwei Steine des neuen Spiels, das Spiel war dann nicht mehr lösbar. Behoben.",
            "|cff7C6CFFDanke|r – schaltet die freundlichen Plaketten nicht mehr in Instanzen kurz ein (dort wären sie sichtbar) und schaltet sie nach Kampfbeginn erst nach dem Kampf zurück, statt eine Sperrmeldung auszulösen.",
            "|cff7C6CFFTaschen|r – Fehler beim Öffnen eines gelöschten Charakters behoben; solange der Realm noch nicht lesbar ist, fehlt im Tooltip niemand mehr.",
            "|cff7C6CFFFremde Schriften|r – japanische und chinesische Sprüche in derselben Größe wie die übrigen.",
        },
    },
    {
        version = "6.80.4.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielmarke im Raum|r – in der Nähe zählt der Abstand am Boden statt schräg zum Punkt über dem Kopf; direkt davor steht „hier“ statt „2 m“, und Springen ändert die Zahl nicht mehr.",
        },
    },
    {
        version = "6.80.3.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielmarke im Raum|r – blendet nur noch bei Questzielen aus (Gegner, Objekte, Gebiet). Beim Abgeben, bei Questgebern und eigenen Wegpunkten bleibt sie stehen, damit du die Person auch im Gewühl findest.",
        },
    },
    {
        version = "6.80.2.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielmarke im Raum|r – blendet nicht mehr schon am Rand des Questgebiets aus. Sie verschwindet erst, wenn du am Ziel bist (im Questgebiet: höchstens 45 m davon), und kommt ab etwa 80 m wieder. Verdeckt ist sie wieder halb durchsichtig.",
        },
    },
    {
        version = "6.80.1.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielmarke im Raum|r – steht das Ziel hinter einem Baum oder Fels, wird die Marke nur noch leicht gedämpft statt halb durchsichtig. Sie sah sonst aus, als wäre sie schon ausgeblendet.",
        },
    },
    {
        version = "6.80.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielmarke im Raum|r – hast du das Ziel ganz erreicht, blendet die Marke langsam aus und taucht erst ab etwa 80 m Abstand langsam wieder auf. Vor der Ankunft bleibt sie wie bisher.",
        },
    },
    {
        version = "6.79.3.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFDankessprüche in fremden Schriften|r – steht in einem eigenen Spruch Japanisch, Chinesisch oder Koreanisch, zeigen Liste und Eingabefeld ihn in der Chatschrift des Spiels statt in Rechtecken – soweit dein Spiel diese Schriften installiert hat.",
        },
    },
    {
        version = "6.79.2.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFEchte Hühner|r – die Hühnerjagd spielt jetzt die Hühnerstimmen aus dem Spiel selbst: Gackern beim Treffer, Schmerzlaut beim Zombiehuhn, Todesschrei beim Bombenhuhn. Kennt dein Spiel sie nicht, kommen die eigenen Töne.",
        },
    },
    {
        version = "6.79.1.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFFlugspiele: aufgeräumte Auswahl|r – jedes Spiel hat eine eigene Karte mit Bild, Namen und Erklärung; nichts überlappt mehr. Der Tonschalter sitzt jetzt oben neben dem Schließen-Knopf.",
        },
    },
    {
        version = "6.79.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFBestand: welche Charaktere zählen|r – Charaktere der anderen Fraktion zählen in Tooltip und Gold nur noch, wenn du es willst („Andere Fraktion“ auf der Seite Taschen). Jeden Charakter kannst du dort einzeln aus Tooltip und Gold nehmen. Steht die andere Fraktion drin, ist sie im Tooltip gekennzeichnet.",
            "|cff7C6CFFHühner klingen nach Hühnern|r – neue Töne: raues „bok bok bok BAAK!“, Küken-Piepsen, gurgelnder Zombie, Kikeriki beim Goldhuhn. Unten links im Spielfenster schaltet „Ton“ sie stumm.",
            "|cff7C6CFFHändlerfenster groß ziehen ab Werk aus|r – es kann dazu führen, dass Klicks in die Taschen vom Spiel verboten werden. Wer es möchte, schaltet es im Komfort wieder ein.",
        },
    },
    {
        version = "6.78.3.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFDie Hühner gackern|r – jeder Treffer in der Hühnerjagd ist zu hören: Gackern, Glucken und Bwaak beim Huhn, Piepen beim Küken, Grollen beim Zombiehuhn, ein Bumm beim Bombenhuhn und Glitzern beim Goldhuhn. Abschaltbar unter Komfort → Flugspiele → Töne.",
        },
    },
    {
        version = "6.78.2.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFFlugspiele: Strecke und Flugzeit|r – Ergebnis und Gildenzeile nennen jetzt, von wo nach wo du geflogen bist und wie lange, etwa „Flug Sturmwind nach Eisenschmiede, 2:31 min – Flugspiele: 340 Punkte in Juwelen“.",
            "|cff7C6CFFSchöneres Mahjong|r – Steine aus Elfenbein mit Schatten und Kante, Zahl und Zeichen in der Farbe ihrer Sorte, auf grünem Filz. Gesperrte Steine sind abgedunkelt, der gewählte hebt sich leuchtend an, abgeräumte Paare verblassen.",
        },
    },
    {
        version = "6.78.1.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFJuwelen in Bewegung|r – Steine gleiten beim Tauschen, Treffer blähen sich auf und verpuffen, alles rutscht nach und Neue fallen von oben herein. Ketten zählen hoch („Kette x3!“), Punkte steigen auf.",
            "|cff7C6CFFHühnerjagd mit Hühnerzoo|r – Küken (klein und flink), Flatterhuhn (Zickzack), Zombiehuhn (braucht zwei Treffer), Goldhuhn (selten, sehr schnell, viele Punkte) und das rote Bombenhuhn, das Punkte kostet. Jeder Treffer gackert zurück, Trefferserien bringen Extrapunkte.",
        },
    },
    {
        version = "6.78.0.1",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFFlugspiele öffnen sich wieder|r – das Fenster ließ sich nicht öffnen, weder beim Abflug noch über die Einstellungen oder /wcui spiele.",
        },
    },
    {
        version = "6.78.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFFlugspiele|r – beim Abheben fragt WeintCodex, ob du bis zur Landung spielen willst: Juwelen (drei Gleiche tauschen), Mahjong (Paare abräumen) oder Hühnerjagd. Nach der Landung stehen deine Punkte und dein Bestwert da, auf Wunsch als Zeile für den Gildenchat. Alles abschaltbar unter Komfort → Flugspiele, jederzeit spielbar mit /wcui spiele.",
        },
    },
    {
        version = "6.77.2.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFHinrichtungsmarke auf markierten Gegnern|r – der Strich liegt jetzt über der Farbe der Markierung und wird bei hellen Markierungen (Totenkopf, Mond, Stern) dunkel, damit man ihn weiter sieht.",
        },
    },
    {
        version = "6.77.1.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFBalken ganz in der Farbe der Markierung|r – an den Rändern schaute noch die alte Farbe heraus. Jetzt füllt die Markierungsfarbe den Balken vollständig, mit demselben Verlauf wie eine selbst gewählte Balkenfarbe.",
        },
    },
    {
        version = "6.77.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFEigene Dankessprüche bleiben|r – was du dir selbst ausdenkst, liegt jetzt fest für dein ganzes Konto gespeichert: es übersteht jedes Update, gilt auf allen Charakteren und in jedem Profil. Was du schon geschrieben hattest, wird beim Einloggen übernommen.",
        },
    },
    {
        version = "6.76.8.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFLebensbalken in der Farbe der Markierung|r – markierte Gegner haben jetzt einen Balken ganz in ihrer Farbe: Totenkopf weiß, Kreuz rot, Quadrat blau, Mond silbern, Stern gelb, Kreis orange, Diamant lila, Dreieck grün. Auch im Kampf.",
        },
    },
    {
        version = "6.76.7.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFMarkierte Gegner wieder dezenter|r – der farbige Rahmen ist weg, die Fläche wieder so zart wie vorher; bei Totenkopf und Mond noch etwas zarter, damit Name und Leben lesbar bleiben.",
        },
    },
    {
        version = "6.76.6.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielrahmen wieder wie gewohnt|r – die Farbe der Markierung zeigt nur noch die Namensplakette.",
        },
    },
    {
        version = "6.76.5.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFMarkierte Gegner noch deutlicher|r – die Farbfläche über dem Balken ist kräftiger, und um den Balken liegt ein voller Rahmen in der Farbe der Markierung. Auf Namensplakette und Zielrahmen, auch im Kampf.",
        },
    },
    {
        version = "6.76.4.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFMarkierte Gegner – neuer Weg|r – über dem Lebensbalken liegt jetzt eine Fläche in der Farbe der Markierung. Sie kommt auf demselben Weg wie das Symbol selbst und funktioniert deshalb auch im Kampf, wo das Spiel die Markierung verschlüsselt. Auf Namensplakette und Zielrahmen.",
        },
    },
    {
        version = "6.76.3.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFMarkierungsfarbe im Kampf wirklich sichtbar|r – mit dem Balkenstil „Verlauf“ blieb die Plakette eines markierten Gegners im Kampf in ihrer alten Farbe. Jetzt nimmt sie die Farbe der Markierung an.",
        },
    },
    {
        version = "6.76.2.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFMarkierungsfarbe auch im Zielrahmen|r – ist dein Ziel markiert, zeigt jetzt auch der Zielrahmen oben den Lebensbalken in der Farbe der Markierung, nicht nur die Namensplakette.",
        },
    },
    {
        version = "6.76.1.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFMarkierungsfarbe auch im Kampf|r – dort nennt das Spiel die Markierung nur verschlüsselt. Die Farbe kommt jetzt über einen Weg des Spiels selbst, der verschlüsselte Werte in Farben übersetzen darf.",
        },
    },
    {
        version = "6.76.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFMarkierte Gegner fallen auf|r – der Lebensbalken nimmt die Farbe der Markierung an (Stern gelb, Kreis orange, Diamant lila, Dreieck grün, Mond silbern, Quadrat blau, Kreuz rot, Totenkopf weiß), hinter dem Symbol leuchtet ein Schein in derselben Farbe, und das Symbol ist etwas größer. Abschaltbar bei den Namensplaketten unter Schlachtzugsmarkierung.",
        },
    },
    {
        version = "6.75.3.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielmarke erkennt das Questgebiet|r – statt zu schätzen schaut WeintCodex jetzt, wo die Gegner, Objekte und Beute einer Quest zu finden sind. Stehst du in ihrer Nähe, verschwindet die Nadel; verlässt du das Gebiet, kommt sie wieder.",
        },
    },
    {
        version = "6.75.2.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielmarke im Questgebiet, zweiter Anlauf|r – das Spiel meldet nicht, wann du im Gebiet einer Quest stehst. Bei offenen Quests verschwindet die Nadel jetzt, sobald du nah an der Mitte des Gebiets bist. Bei Abgaben und eigenen Zielen bleibt sie bis zum Ziel.",
        },
    },
    {
        version = "6.75.1.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielmarke verschwindet im Questgebiet|r – stehst du schon im Gebiet einer Quest, braucht es keine Nadel mehr; sie geht weg, sobald das Spiel dich dort meldet.",
        },
    },
    {
        version = "6.75.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFDanke findet jeden Spender|r – wer die Namensplaketten freundlicher Spieler aus hat, bekommt sie jetzt unsichtbar und nicht anklickbar eingeschaltet. So kennt das Spiel jeden, der dich bufft, und das Dankeschön geht zuverlässig raus. Du siehst davon nichts. Abschaltbar unter Danke → Erweitert; dann kommt deine Einstellung zurück. In Instanzen bleibt alles, wie du es eingestellt hast.",
        },
    },
    {
        version = "6.74.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFNeue Zielmarke im Raum|r – im Stil eines Pings: Plakette mit Raute, Lichtstrahl bis zum Boden, leuchtender Schein, größer als vorher und in deiner Akzentfarbe. Sie erscheint erst in der Nähe (ab 100 m, einstellbar beim Questpfeil unter „Der Pfeil im Einzelnen“), blendet weich ein und wächst beim Näherkommen.",
        },
    },
    {
        version = "6.73.3.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielmarke im Raum sichtbar|r – die Nadel am Ziel trat bisher zurück, sobald das Spiel meinte, selbst eine Marke zu zeigen. Die blieb aber unsichtbar. Jetzt steht die Nadel von WeintCodex immer.",
        },
    },
    {
        version = "6.73.2.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFSchussprotokoll genauer|r – /wcui schuss hält jetzt auch fest, welche Leiche oder welches Objekt das Spiel gerade zum Plündern anvisiert, ob sie tot ist, und wie die weiche Zielerfassung eingestellt ist. Damit lässt sich klären, warum der Jäger manchmal vom Schießen ins Zuschlagen wechselt.",
        },
    },
    {
        version = "6.73.1.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFEinstellungen im Kampf|r – das Fenster lässt sich jetzt auch im Kampf schließen, verschieben und durchblättern, ohne dass das Spiel Meldungen „blockiert“ wirft. Die Knöpfe „Neu laden“ und „Bearbeitungsmodus des Spiels“ wirken im Kampf nur als Hinweis und sind danach wieder voll da.",
        },
    },
    {
        version = "6.73.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFZielmarke im Raum für eigene Ziele|r – führt dich der Questpfeil zu einem Instanzeingang, Rezepthändler oder Buch, steht jetzt auch eine Nadel genau am Ziel in der Welt, mit Entfernung. Rechtsklick auf einen Instanzeingang auf der Weltkarte führt dich hin. Dafür setzt WeintCodex den Wegpunkt des Spiels und nimmt ihn danach wieder ab; dein eigener Wegpunkt kommt zurück.",
        },
    },
    {
        version = "6.72.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFDungeonkarten|r – in den klassischen Dungeons und Schlachtzügen zeigt die Weltkarte (M) jetzt die Karte der Instanz, wie man es aus WoW kennt. Ebenen wechselst du mit den Pfeilen oder dem Mausrad, „Weltkarte“ blendet sie aus. Abschaltbar im Komfort unter Karte.",
        },
    },
    {
        version = "6.71.1.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFDanke geht nicht mehr ins Leere|r – sperrt das Spiel das Flüstern gerade, wartet WeintCodex und holt den Dank nach. Sind Buffs gerade geheim, versucht es gar nicht erst.",
        },
    },
    {
        version = "6.71.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFDanke findet den Spender öfter|r – verrät das Spiel nicht, wer dich gebufft hat, schaltet WeintCodex die Namensplaketten freundlicher Spieler für einen Augenblick unsichtbar ein und gleich wieder aus. Dann kennt das Spiel den Spender meist, und der Dank geht raus. Nie im Kampf; wer die Plaketten selbst an hat, merkt keinen Unterschied. Abschaltbar auf der Seite Danke.",
        },
    },
    {
        version = "6.70.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFDanke auch, wenn der Spender erst später sichtbar wird|r – verrät das Spiel beim Buff nicht, wer gebufft hat, merkt sich WeintCodex den Buff 90 Sekunden. Fährst du in der Zeit mit der Maus über den Spieler, klickst ihn an oder erscheint seine Namensplakette, geht der Dank noch raus. Im Tooltip deiner Buffs steht jetzt „Von: Name“, wenn das Spiel den Spender kennt.",
        },
    },
    {
        version = "6.69.3.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFDanke: kein Fehlalarm mehr nach dem Login|r – Buffs, die du beim Anmelden schon hast, zählen nicht mehr als neu. Nennt das Spiel den Spender nicht, gibt es keinen Fehlerbericht mehr, sondern einmal einen Hinweis, was hilft.",
        },
    },
    {
        version = "6.69.2.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFErinnerung an Dämonenhaut und andere Ränge|r – wer einen höheren Rang eines Klassenbuffs gelernt hat, bekommt die Erinnerung jetzt wieder. Bisher galt der Buff dann als nicht gelernt, und die Erinnerung blieb stumm.",
        },
    },
    {
        version = "6.69.1.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFChat kopieren: Knopf gut sichtbar|r – er sitzt jetzt über dem Chatfenster auf Höhe der Reiter, statt unter dem Text der anderen zu verschwinden.",
        },
    },
    {
        version = "6.69.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFDanke: Fehlerbericht, wenn kein Flüstern rausgeht|r – bekommst du einen Buff und WeintCodex kann nicht danken, obwohl es sollte, öffnet sich ein Bericht zum Kopieren. Er enthält die letzten Buffs und den Grund. Gewollte Gründe wie Gruppe, Kampf oder „gerade erst gedankt“ lösen keinen Bericht aus. Auch mit /wcui danke oder auf der Seite Danke.",
        },
    },
    {
        version = "6.68.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFChat kopieren|r – oben rechts an jedem Chatfenster sitzt ein kleiner Knopf „Kopieren“. Er öffnet den Verlauf des offenen Reiters (Allgemein, Handel …) als Text zum Markieren und Kopieren mit Strg+C. Abschaltbar im Komfort.",
        },
    },
    {
        version = "6.67.1.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFTaschen: weniger Sperren beim Rechtsklick|r – „Händlerfenster groß ziehen“ fasst den Händler des Spiels nur noch an, wenn das Fenster wirklich vergrößert ist. Der Fehlerbericht zu „Verboten: UseContainerItem()“ nennt jetzt zuerst, was der Klick des Spiels liest.",
        },
    },
    {
        version = "6.67.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFRezepte: Details rechts wie bei den Büchern|r – ein Klick auf ein Rezept zeigt rechts, woher es kommt (Lehrer, Händler, Händlergunst oder selbst finden), beim Händler mit Karte, Lage und dem Knopf „Questpfeil hierhin“. Auch der Tooltip sagt jetzt, ob ein Rezept käuflich ist.",
        },
    },
    {
        version = "6.66.0.0",
        date    = "18.10.2026",
        notes   = {
            "|cff7C6CFFRezepte vom Händler: Klick führt hin|r – in den Berufen tragen kaufbare Rezepte das Zeichen „Händler“. Der Tooltip nennt Händler, Gebiet und Lage (nur deiner Fraktion), ein Klick setzt den Pfeil zum Händler. Umschalt-Klick verlinkt das Rezept weiter im Chat.",
        },
    },
    {
        version = "6.65.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFVerzauberungen: hast du die richtige drauf?|r – der Tooltip eines verzauberten Platzes sagt beim Leveln, ob die Verzauberung zu deiner Klasse passt, und nennt sonst passendere. Auf Stufe 60 zeigt er, ob es die stärkste passende ist; wenn nicht, bekommt der Platz einen goldenen Punkt und die Zeile über den Waffen nennt ihn unter „Stärker möglich“.",
        },
    },
    {
        version = "6.64.1.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFVerzauberungs-Vorschläge bleiben im Tooltip stehen|r – sie verschwanden nach einem Augenblick, weil das Spiel den Tooltip laufend neu aufbaut.",
        },
    },
    {
        version = "6.64.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFVerzauberungen: Vorschläge direkt am Gegenstand|r – Maus über einen Platz mit Punkt zeigt, welche Verzauberungen des Verzauberers zu deiner Klasse und Stufe passen (Faustregel, keine Wertung). Beim Leveln steht der Hinweis nur noch am Platz, die Zeile über den Waffen erst auf Stufe 60.",
        },
    },
    {
        version = "6.63.1.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFVerzauberungen: der Platz steht jetzt dabei|r – „Ohne Verzauberung: Hände“ statt nur einer Zahl, die über der Waffe nach der Waffe aussah.",
        },
    },
    {
        version = "6.63.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFFehlende Verzauberungen im Charakterfenster|r – ein Punkt an jedem Platz ohne Verzauberung, für jeden Platz, den die Verzauberkunst in Forever bedienen kann – auch die Halskette. Die Nebenhand nur mit Schild oder Waffe. Beim Leveln dezent, auf 60 deutlich mit den Namen der Plätze. Abschaltbar unter Tooltip & Fenster.",
        },
    },
    {
        version = "6.62.4.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFNeuer Channel in Gold|r – der Dialog hinter „Hinzufügen“ in den Chat-Kanälen passt jetzt zum Fenster: dunkle Fläche, flache Eingabefelder und Knöpfe.",
        },
    },
    {
        version = "6.62.3.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFChat-Kanäle in Gold|r – das Fenster der Chat-Kanäle trägt jetzt den Stil der übrigen Fenster: kein Metallrahmen, dunkle Flächen, die Gruppenköpfe als ruhige Leisten.",
        },
    },
    {
        version = "6.62.2.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFLayer: eigene Seite unter Minikarte, abschaltbar|r – Einstellungen → Minikarte → Layer. Das Schild zeigt jetzt auch, wie viele Layer du in der Zone gesehen hast, und während einer Bitte die Restzeit. Nach 2 Minuten ohne Einladung sagt WeintCodex Bescheid.",
        },
    },
    {
        version = "6.62.1.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKein „Blockiert“ mehr beim Zielwechsel im Kampf|r – das Kampfprotokoll fragte eine Entfernung ab, die das Spiel im Kampf sperrt.",
            "|cff7C6CFFDanke: „Immer danken“|r – neuer Schalter: auch im Kampf und für jeden Buff, ohne Pausen zwischen den Danksagungen.",
        },
    },
    {
        version = "6.62.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDein Layer an der Minikarte|r – oben mittig steht „Layer A“, „Layer B“ …, gelesen an den Gegnern um dich herum. Ein Klick öffnet die Einstellungen.",
            "|cff7C6CFFLayer wechseln auf Klick|r – Komfort → Karte → „Um anderen Layer bitten“ fragt im Kanal „layer“ nach einer Einladung; Spieler mit LayerSwap verstehen die Bitte. Solange du in der Gruppe bleibst, bleibst du auf dem neuen Layer.",
        },
    },
    {
        version = "6.61.26.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDer Scrollbalken klebt nicht mehr an der Maus|r – Loslassen beendet das Ziehen jetzt immer, auch wenn die Maus dabei neben dem Balken steht.",
        },
    },
    {
        version = "6.61.25.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDanke auch für erneuerte Buffs|r – frischt ein Fremder einen Buff auf, den du schon hattest, bedankt sich WeintCodex jetzt ebenfalls. „/wcui danke“ sagt, warum zuletzt kein Dank kam.",
        },
    },
    {
        version = "6.61.24.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKampfprotokoll: Tod des Ziels|r – „/wcui schuss“ schreibt jetzt mit, wann dein Ziel stirbt und wann die weiche Zielerfassung des Spiels wechselt.",
        },
    },
    {
        version = "6.61.23.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDein Ziel springt im Kampf nicht mehr weg|r – der Klickbereich des Hinweises „seltener Gegner“ blieb im Kampf unsichtbar liegen; ein Klick in die Welt an dieser Stelle wechselte das Ziel und beendete beim Jäger den Autoshot. Er ist jetzt im Kampf immer aus.",
        },
    },
    {
        version = "6.61.22.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKein kurzes Aufploppen mehr beim Wechsel eines Aspekts|r – ein fehlender Buff wird erst gemeldet, wenn er zwei Sekunden lang fehlt. Beim Wechsel von Aspekt, Segen oder Rüstung fällt der alte einen Augenblick vor dem neuen weg.",
        },
    },
    {
        version = "6.61.21.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKampfprotokoll genauer|r – „/wcui schuss“ nennt beim Ziel jetzt, ob es eins gibt, Gegner oder nicht und ob es in Nahkampfnähe steht; Wiederholungen stehen als eine Zeile mit Zähler.",
        },
    },
    {
        version = "6.61.20.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKampfprotokoll für Autoshot|r – „/wcui schuss“ zeigt nach einem Kampf, wann Autoshot und Nahkampf an- und ausgingen und welche Fähigkeiten dazwischen kamen. Zum Kopieren, für die Fehlersuche.",
        },
    },
    {
        version = "6.61.19.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFJäger-Makros starten den Autoshot statt den Nahkampf|r – „Angriff starten“ im Makro-Helfer schreibt beim Jäger jetzt „/cast !Automatischer Schuss“. Bereits angelegte Makros bitte neu erstellen oder die Zeile „/startattack“ entfernen.",
        },
    },
    {
        version = "6.61.18.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie braunen Balken im Questlog sind wirklich weg|r – bei vielen Quests war die Liste zu lang für den Durchlauf und wurde übersprungen.",
        },
    },
    {
        version = "6.61.17.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Zonen im Questlog sind wieder Abschnitte|r – nach einer Änderung des Spiels trugen sie wieder braune Balken.",
        },
    },
    {
        version = "6.61.16.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKeine falsche Buff-Erinnerung mehr beim Kampfbeginn|r – im Kampf verrät das Spiel die eigenen Buffs nicht; „Mal der Wildnis fehlt“ erschien deshalb, obwohl er da war. Im Kampf meldet WeintCodex keinen Buff mehr als fehlend.",
        },
    },
    {
        version = "6.61.15.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKein „Blockiert“ mehr bei offenem Codex im Kampf|r – Tasten gehen dann immer ans Spiel; Strg+K für die Suche wirkt außerhalb des Kampfes.",
        },
    },
    {
        version = "6.61.14.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFBuffs in den Gruppenrahmen|r – Segen, Intelligenz, Mal der Wildnis & Co. stehen unten links in jedem Rahmen, die Debuffs weiter unten rechts. Größe und Anzahl unter Gruppenrahmen einstellbar.",
        },
    },
    {
        version = "6.61.13.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKlickzauber zeigen ihre Nummer|r – im Tooltip der Zaubertafel steht jetzt „Zauber 12345“, damit ein falscher Eintrag eindeutig gemeldet werden kann.",
        },
    },
    {
        version = "6.61.12.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFWiederbelebungen bei den Klickzaubern|r – Wiedergeburt, Auferstehung, Erlösung und Geist der Ahnen stehen jetzt in der Auswahl der hilfreichen Zauber.",
        },
    },
    {
        version = "6.61.11.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKlick auf die Marke schickt den Questpfeil hin|r – ob Dungeoneingang, Lehrer oder Questgeber aus dem Codex: ein Klick auf die Marke auf der Weltkarte, und der Pfeil führt dich dorthin.",
            "|cff7C6CFFNeue Marke auf der Karte|r – rund mit Ring in deiner Farbe und kleiner Spitze, Eingänge mit Tor-Zeichen.",
        },
    },
    {
        version = "6.61.10.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDas Schiff Menethil–Auberdine fährt im Planer wie im Spiel|r – über Süderstade im Dreieck. Die alte Direktfahrt, die es nicht mehr gibt, schlägt der Routenplaner nicht mehr vor.",
        },
    },
    {
        version = "6.61.9.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Zahl beim Stapel teilen ist lesbar|r – hell auf dem dunklen Feld statt dunkel.",
        },
    },
    {
        version = "6.61.8.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFStapel teilen im WeintCodex-Stil|r – das kleine Fenster mit Zahl, OK und Abbrechen sieht jetzt aus wie die übrigen Dialoge.",
        },
    },
    {
        version = "6.61.7.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKarte und Minikarte sind wieder lesbar|r – Questziele, die nah beieinander liegen, sind jetzt ein Punkt statt Dutzender. Der Tooltip sagt, wie viele Fundstellen er umfasst.",
        },
    },
    {
        version = "6.61.6.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Tasche öffnet und schließt im Kampf ohne Meldung|r – der Sonder-Rechtsklick für Zauberöl ist ausgebaut, der Rechtsklick ist wieder der des Spiels.",
        },
    },
    {
        version = "6.61.5.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Tasche öffnet im Kampf wieder ohne Meldung|r – „Blockiert: WeintCodexBags“ kam vom Rechtsklick-Knopf für Zauberöl. Im Kampf ruht er; danach wirkt Zauberöl wieder per Rechtsklick.",
        },
    },
    {
        version = "6.61.4.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKein „!“ mehr für Quests, die du noch nicht annehmen kannst|r – eine Folgequest erscheint erst, wenn die Vorquest abgegeben ist, nicht schon, solange sie im Questlog steht.",
            "|cff7C6CFFKlick auf ein „!“ führt dich hin|r – auf Karte und Minikarte setzt ein Klick den Questpfeil auf den Questgeber, bis du seine Quest angenommen hast.",
        },
    },
    {
        version = "6.61.3.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Zahl an der Minikarte verschwindet, sobald du den Codex öffnest|r – beim nächsten Einloggen erinnert sie wieder, und neue Zauber nach einem Stufenaufstieg zeigt sie sofort.",
        },
    },
    {
        version = "6.61.2.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Addon-Liste an der Minikarte ist frei|r – der Hinweis zum Sammelknopf verschwindet beim Aufklappen und steht sonst darunter statt über der Liste.",
        },
    },
    {
        version = "6.61.1.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKalender und Anmeldung sind ein Eintrag|r – „Raidplanung“ zeigt beide nebeneinander in der Spalte.",
            "|cff7C6CFFKein Fehler mehr beim Öffnen der Anmeldung|r – der Knopf „Neu laden“ löste beim Anwählen eine Lua-Meldung aus.",
        },
    },
    {
        version = "6.61.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Obere Schwarzfelsspitze ist bebildert|r – ein Kopfbild und alle acht Bosse, von Feuerwache Glutseher bis General Drakkisath.",
        },
    },
    {
        version = "6.60.4.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFVerkaufen per Rechtsklick geht jetzt wirklich|r – der Knopf für Zauberöl lag beim Händler leer, aber weiter über der Tasche, und schluckte den Klick. Jetzt verschwindet er, solange Händler, Bank, Post, Handel oder Auktionshaus offen sind.",
        },
    },
    {
        version = "6.60.3.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFRechtsklick beim Händler verkauft wieder.|r Seit dem Zauberöl-Fix legte er den Gegenstand an, statt ihn zu verkaufen. Ebenso wieder richtig an Bank, Post, Handel und Auktionshaus.",
        },
    },
    {
        version = "6.60.2.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKeine Umwege mehr über Portale zu Zielen in der Nähe.|r In Teldrassil schickte die Route vom Schattenhain zu einer nahen Quest hinunter, durchs Portal nach Darnassus und zurück.",
        },
    },
    {
        version = "6.60.1.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Knöpfe auf der Bücherseite sind sauber rund.|r In der Liste „Pfeil hierhin“, rechts „Questpfeil hierhin“ in deiner Klassenfarbe.",
            "|cff7C6CFFWählst du nach einem Buch doch eine Quest, folgt der Pfeil der Quest.|r Bisher blieb er beim Buch hängen.",
            "Die Marken der Belohnungen und die erste Zeile der Liste überlappen nicht mehr.",
        },
    },
    {
        version = "6.60.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFStratholme ist bebildert.|r Ein Kopfbild und Bilder zu allen neunzehn Begegnungen – auf der scharlachroten Seite wie auf der untoten, bis zu Baron Totenschwur.",
        },
    },
    {
        version = "6.59.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFNeu im Codex: „Bücher“.|r Alle Bücher der Bibliothek in einer Liste – mit deinem Stand bis zur nächsten Belohnung, einem Kartenausschnitt mit Fundort und dem Questpfeil auf Klick.",
            "Nach deiner Stufe und deinem Standort sortiert: Empfohlen (passt und liegt auf deinem Kontinent, das nächste zuerst), Möglich (anderer Kontinent) und Abgeraten (das Gebiet ist deutlich über deiner Stufe). Auch mit /wc bücher.",
        },
    },
    {
        version = "6.58.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Scholomance ist bebildert.|r Ein Kopfbild und Bilder zu allen vierzehn Begegnungen – vom Blutdiener Kirtonos' bis zu Dunkelmeister Gandling.",
        },
    },
    {
        version = "6.57.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Bücher der Bibliothek stehen auf der Karte.|r Jedes Buch, das dir noch fehlt, hat ein goldenes Buchsymbol am Fundort – ein Klick darauf stellt den Questpfeil dorthin. Filter „Bücher“ in der Leiste der Questhilfe.",
            "Auf der Startseite nennt die Karte „Bibliothek“ das nächste fehlende Buch; „Pfeil zum Buch“ führt hin. Liegt es in der Tasche, gibt der Pfeil frei.",
        },
    },
    {
        version = "6.56.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFNeu: die Bücher der Bibliothek.|r Die Startseite zeigt, wie viele du abgegeben hast und wie viele bis zur nächsten Belohnung fehlen – Halskette bei 10, Ring bei 20. Steht eine Belohnung zum Abholen bereit, sagt sie es auch.",
            "Im Tooltip jedes Buches steht, ob es schon abgegeben ist, dein Stand und wo du es abgibst.",
        },
    },
    {
        version = "6.55.1.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Schalter der Questhilfe sind sauber rund.|r Keine hellen Ringe mehr an den Enden; eingeschaltet eine ruhige Fläche in deiner Klassenfarbe.",
        },
    },
    {
        version = "6.55.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Questhilfe sieht aufgeräumter aus.|r Questziele sind runde Marken in einer eigenen Farbe je Quest; ist eine Quest gewählt, treten die anderen zurück. „!“ und „?“ stehen auf einem weichen Schatten und bleiben auch auf heller Karte lesbar.",
            "Der Tooltip zeigt je Quest die Stufe in ihrer Schwierigkeitsfarbe und bei Quests im Log den Stand der Ziele – Erledigtes mit Haken.",
            "Die Filterleiste unter der Karte hat runde Schalter: eingeschaltet in deiner Klassenfarbe.",
        },
    },
    {
        version = "6.54.3.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFZauberöl, Wetzsteine & Co. lassen sich wieder aus den Taschen benutzen.|r Der Rechtsklick geht jetzt über einen geschützten Knopf des Spiels – das Spiel sperrte ihn bisher als Addon-Aktion.",
        },
    },
    {
        version = "6.54.2.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDie Flugzeit verschwindet nach der Landung.|r Die Leiste blieb manchmal mit „Landung gleich“ stehen.",
            "|cff7C6CFFDas Fehlerfenster meldet keine Fehler anderer Addons mehr.|r Nennt ein Fehler selbst ein anderes Addon als Verursacher, bleibt er dessen Sache.",
        },
    },
    {
        version = "6.54.1.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFKeine Fehlermeldungen mehr an den Plaketten beim Einloggen.|r Das große Symbol für Betäubung und Furcht hing an der falschen Stelle fest und brachte die Plaketten des Spiels durcheinander.",
        },
    },
    {
        version = "6.54.0.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFNeu: die Flugzeit.|r Beim Fliegen zeigt eine Leiste, wohin es geht, wann du landest und wie weit du bist. Verschieben im Gestaltungsmodus, abschaltbar unter Komfort → Karte.",
            "Kennt WeintCodex eine Strecke noch nicht, steht dort ehrlich „unbekannt“ und die Zeit seit dem Abflug – nach der Landung ist sie gemessen, für alle deine Charaktere.",
        },
    },
    {
        version = "6.53.3.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDanke lässt sich jetzt auch in Instanzen einschalten.|r Ab Werk dankt WeintCodex nur in der freien Welt; der neue Schalter „Auch in Instanzen“ nimmt Dungeons, Schlachtzüge und Schlachtfelder dazu.",
        },
    },
    {
        version = "6.53.2.0",
        date    = "17.10.2026",
        notes   = {
            "|cff7C6CFFDer Lehrer kennt den neuesten Stand.|r Siegel des Furors erst ab Stufe 26, neue Zauber für Magier und Schamanen, einige Stufen und Preise angepasst.",
        },
    },
    {
        version = "6.53.1.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDer rote Punkt kennt jetzt auch Exorzismus und Heiligen Zorn.|r Auf alles außer Untote und Dämonen zeigt der Knopf, dass der Zauber dort nicht wirkt.",
        },
    },
    {
        version = "6.53.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFBetäubung und Furcht sind an den Plaketten gut zu sehen.|r Das Symbol steht jetzt groß links neben dem Balken statt klein und blass am Rand.",
            "|cff7C6CFFSpieler mit PvP-Markierung erkennst du sofort.|r Unter ihrer Plakette steht ein rotes „PvP“ – abschaltbar bei den Plaketten.",
            "|cff7C6CFF„/wcui fenster“ über einer Plakette löst keinen Fehler mehr aus.|r",
        },
    },
    {
        version = "6.52.3.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFAlchemie heißt wieder Alchemie.|r Die Berufsseite schrieb „Alchimie“, so wie das Spiel den Zauber nennt.",
        },
    },
    {
        version = "6.52.2.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDas leere Kästchen unter dem Spielerrahmen ist weg.|r Ein Totemplatz, den das Spiel als belegt meldet, ohne Totem darin, bleibt jetzt versteckt.",
        },
    },
    {
        version = "6.52.1.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDer Abklingzeitmanager ist im Gestaltungsmodus klar gekennzeichnet.|r Seine Anzeigen gehören dem Spiel: sie tragen jetzt eine graue Markierung, und ein Klick darauf öffnet den Bearbeitungsmodus des Spiels, wo sie sich verschieben lassen.",
        },
    },
    {
        version = "6.52.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDas Charakterfenster zeigt die Gegenstandsstufe.|r An jedem angelegten Gegenstand steht oben links seine Stufe in der Farbe seiner Qualität – wie in den Taschen.",
        },
    },
    {
        version = "6.51.3.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFKein leeres Kästchen mehr unter dem Spielerrahmen.|r Ohne gesetztes Totem verschwinden die Totemplätze außerhalb des Kampfes ganz.",
        },
    },
    {
        version = "6.51.2.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFFehlerberichte zu gesperrten Taschengegenständen sind ausführlicher.|r Wird ein Gegenstand aus der Tasche vom Spiel gesperrt, hängt der Bericht gleich an, woran es liegt – bitte einfach mitschicken.",
        },
    },
    {
        version = "6.51.1.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFKein Fehler mehr beim Klick-Knopf der Erinnerungen.|r Der Knopf zum Anwenden eines fehlenden Buffs löste beim Erscheinen des Hinweises einen Fehler aus.",
        },
    },
    {
        version = "6.51.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDie Knöpfe an der Minikarte tragen das WeintCodex-Design.|r Aufspüren, Kalender und Post sind dunkle Kacheln mit schlichtem Zeichen statt goldener Knöpfe; eine offene Kalendereinladung zeigt ein Punkt. Abschaltbar unter Minikarte → Bedienung.",
        },
    },
    {
        version = "6.50.2.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDie Untere Schwarzfelsspitze ist bebildert.|r Ein Kopfbild und Bilder zu allen neun Begegnungen – von Hochlord Omokk bis Oberanführer Wyrmthalak.",
        },
    },
    {
        version = "6.50.1.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDer Düsterbruch ist bebildert.|r Ein Kopfbild und Bilder zu allen 19 Begegnungen in Ost, West und Nord – von Pusillin bis König Gordok.",
        },
    },
    {
        version = "6.50.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFFehler direkt zum Kopieren.|r Geht in WeintCodex etwas schief, öffnet sich ein Fenster mit allem, was zum Beheben nötig ist – markieren, Strg+C, an den Entwickler schicken. Im Kampf erst danach. Alle gespeicherten Fehler: /wcui fehler. Abschaltbar unter Komfort › Anzeigen.",
        },
    },
    {
        version = "6.49.1.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDie Blackrocktiefen sind bebildert.|r Ein Kopfbild und Bilder zu allen 22 Begegnungen in Gefängnistrakt, Schattenschmiede und Kaisersitz – vom Ring des Gesetzes bis zu Imperator Dagran Thaurissan.",
        },
    },
    {
        version = "6.49.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFVier weitere Dungeons bebildert.|r Uldaman, Zul'Farrak, Maraudon und der Tempel von Atal'Hakkar haben jetzt ein eigenes Kopfbild und Bilder zu jedem Boss – auch zu Gahz'rilla, Atal'alarion und dem Avatar von Hakkar.",
        },
    },
    {
        version = "6.48.3.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFProfil-Import übernimmt das Layout ganz.|r Mit Oberfläche wird das importierte Layout „WeintCodex“ jetzt auch gleich aktiv – ein neuer Charakter blieb vorher auf der Vorlage des Spiels.",
            "|cff7C6CFFKein Fehler mehr beim Hinweis auf seltene Gegner.|r Das Ausblenden im oder kurz vor dem Kampf wurde vom Spiel blockiert.",
        },
    },
    {
        version = "6.48.2.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFSuche und Hauptschalter haben Platz.|r Die Suche steht rechts in der Mitte des Kopfes, der Schalter oben daneben – nichts überlappt mehr.",
        },
    },
    {
        version = "6.48.1.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDas Suchfeld oben ist jetzt wirklich rund.|r Vorher blieben auf dem farbigen Kopf trotz Rundung Ecken sichtbar.",
        },
    },
    {
        version = "6.48.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDie Einstellungen sind runder.|r Felder, Suche, Auswahllisten, Knöpfe, Hinweise und die Auswahl in der Seitenleiste haben weiche Ecken – passend zum neuen Logo, deine Klassenfarbe bleibt.",
        },
    },
    {
        version = "6.47.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFEin neues, ruhiges Logo.|r Eine dunkle Münze mit Goldrand und einem klaren W – gut erkennbar auch klein an der Minikarte, in den Einstellungen und im Willkommens-Assistenten.",
        },
    },
    {
        version = "6.46.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFAuch das Codex-Fenster wirkt ruhiger.|r Überschriften, Pfad, Marken und Versionsangabe ohne gesperrte Schreibmaschinenschrift, und überall eine eigene, schlanke Bildlaufleiste mit Griff zum Ziehen statt der Reste der Leiste des Spiels.",
        },
    },
    {
        version = "6.45.1.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDie Flugpunkt-Erinnerung merkt sich eingesammelte Punkte.|r Wer einen Flugpunkt entdeckt oder beim Flugmeister die Karte öffnet, hat ihn ab dann für diesen Charakter gespeichert – die Erinnerung kommt dort nicht wieder.",
        },
    },
    {
        version = "6.45.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDie Einstellungen wirken ruhiger und klarer.|r Runde Schalter, gut lesbare Erläuterungen, sachliche Überschriften, Hinweise als eigene Karte und in der Seitenleiste ein Punkt statt „an/aus“ unter jedem Eintrag – in Worten nur noch, wenn etwas zu tun ist.",
        },
    },
    {
        version = "6.44.1.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDie Minikarte gehört im Bearbeitungsmodus dem Spiel.|r Solange er offen ist, rückt WeintCodex Karte und Knöpfe nicht mehr zurecht und ordnet sie erst nach dem Schließen neu – Spiel und WeintCodex haben sich die Karte vorher gegenseitig zugeschoben.",
        },
    },
    {
        version = "6.44.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFZehn Balkentexturen für alles.|r Unter Allgemein wählst du die Textur mit Vorschau in der Liste – sie gilt für jeden Balken: Rahmen, Plaketten, Schadensanzeige, Zauber- und Erfahrungsbalken. Neu: Seide, Kante, Glas, Matt, Neon, Rillen und Streifen.",
            "|cff7C6CFFGlanz steht jetzt unter Allgemein.|r Es gehört zum Aussehen, nicht zum Komfort – deine Einstellungen ziehen mit um.",
        },
    },
    {
        version = "6.43.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFGlanz für deine Balken.|r Einheiten- und Gruppenrahmen, Schadensanzeige, Zauberleiste und Erfahrungsbalken können jetzt leben wie die Namensplaketten: ein Schimmer läuft ab und zu darüber, Werte gleiten, und was ein Treffer nahm, bleibt kurz hell stehen. Einschalten und einstellen unter Komfort › Glanz – je Bereich, je Wirkung, Stärke und Takt.",
        },
    },
    {
        version = "6.42.0.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDas Profil kennt jetzt deine Aktionsleisten.|r Export und Import nehmen mit, welche Leisten an sind, und ein neuer Charakter mit dem Profil bekommt sie beim Einloggen gleich eingeschaltet – kein Haken mehr in den Optionen des Spiels.",
        },
    },
    {
        version = "6.41.9.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDie Knöpfe neben der Minikarte stehen in einer Linie.|r Der Kalender saß seit dem neuen Spielstand versetzt unter der Verfolgung – jetzt stehen alle mittig in ihrer Spalte.",
            "|cff7C6CFF/wcui speicher zeigt beim Erscheinen der Namensplaketten den Rest.|r Neu bauen, NPC erkennen und Lösen stehen einzeln da.",
        },
    },
    {
        version = "6.41.8.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDer Willkommens-Assistent fragt nach dem Danke für Buffs.|r Wer neu anfängt, entscheidet dort bei Handel und Gespräche selbst, ob Fremde für ihre Buffs ein Flüstern bekommen.",
        },
    },
    {
        version = "6.41.7.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFDanke für Buffs ist ab Werk an.|r Fremde, die dich draußen buffen, bekommen ein kurzes Flüstern – ausschalten lässt es sich wie bisher in den Komforteinstellungen unter „Danke“.",
        },
    },
    {
        version = "6.41.6.0",
        date    = "16.10.2026",
        notes   = {
            "|cff7C6CFFMehr Quests auf der Karte.|r Die Questhilfe kennt rund 400 Einträge mehr, mit zusätzlichen Gebern, Objekten und Lagen.",
            "|cff7C6CFFDungeons vollständiger.|r Die ersten Quests in Dalaran, Quests der Ausgrabungsstätte, Gnomeregan und Kloster, dazu rund 170 Gegenstände an Bossen und Gegnern und neue Questgeber auf der Karte.",
            "|cff7C6CFFKein Leichnam mehr mit leerer Plakette.|r Ein getöteter Gegner zeigte mit eingeschaltetem Glitzern für Kraut und Erz bis zum Plündern eine Plakette mit 0 % Leben.",
        },
    },
    {
        version = "6.41.5.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFNamensplaketten erscheinen sparsamer.|r Eine Plakette wird nur noch neu eingerichtet, wenn sich etwas an den Einstellungen geändert hat – bisher bei jedem Erscheinen. /wcui speicher zeigt die Schritte jetzt einzeln.",
        },
    },
    {
        version = "6.41.4.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFGenauer messen, wo Speicher entsteht.|r /wcui speicher zeigt die Namensplaketten jetzt aufgeteilt (Erscheinen, Questziele, Leben, Bedrohung) und bis zu zwölf Teile. Das Teilen der Auktionspreise läuft nur noch in einem ruhigen Takt statt in jedem Bild.",
        },
    },
    {
        version = "6.41.3.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFRinge in eigenen Farben und in der Mitte.|r Jeder Ring hat seine Farbe – Reittiere Glut, Reisen Eis, Markierungen Blut, Berufe Gift, eigene Neon –, wählbar unter Komfort → Ringe. Ein Ring öffnet jetzt in der Bildschirmmitte, gezielt wird von dort zur Maus, egal wo sie steht (abschaltbar).",
            "|cff7C6CFFWeniger Speicher für den Questpfeil.|r Die Geländekarte liegt ein Viertel kleiner im Speicher (rund 3 MB weniger).",
        },
    },
    {
        version = "6.41.2.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFDanke für Segen: „Bubble“ statt „Blase“.|r Auch wer die Sprüche schon bearbeitet hatte, bekommt den Satz berichtigt.",
        },
    },
    {
        version = "6.41.1.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFDanke: alle Sprüche erreichbar.|r Hat eine Sorte mehr als acht Sprüche, blätterst du mit dem Mausrad über der Liste oder mit den Pfeilen; darunter steht, welche du gerade siehst. Ein neuer Spruch springt gleich ins Bild.",
        },
    },
    {
        version = "6.41.0.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFRinge: zielen statt treffen.|r Die Richtung reicht – die Maus muss nicht mehr auf dem Symbol liegen. Neues Aussehen mit Neonband, runden Symbolen, pulsierender Wahl und Zeiger.",
            "|cff7C6CFFRinge: Bedingungen und Abklingzeiten.|r Jeder Eintrag eines eigenen Rings kann nur im Kampf, nur beritten, nur drinnen … erscheinen – oder mit eigener Bedingung wie [combat,group]. Abklingzeiten laufen auf den Symbolen.",
            "|cff7C6CFFDanke für Buffs: eigene Seite.|r Alle Sprüche je Sorte einsehen, bearbeiten, löschen und hinzufügen, die Erkennungswörter anpassen, die Wartezeit vor dem Flüstern und den Anteil allgemeiner Sprüche einstellen.",
        },
    },
    {
        version = "6.40.1.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFDer Questpfeil kennt jetzt alle Ebenen.|r Wurzeln, Äste, Rampen, Brücken und Städte unter dem Berg fehlten bisher – in Teldrassil lief der Weg deshalb erst an den Kartenrand und zurück, anderswo quer durch Fels. Der Weg beginnt außerdem nie mehr in einer abgeschlossenen Ecke, sondern an der nächsten Stelle, die wirklich irgendwohin führt.",
        },
    },
    {
        version = "6.40.0.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFRinge auf einer Taste.|r Taste halten, Maus in eine Richtung, loslassen – oder drücken und klicken. Dabei: Reittiere, Reisen (Ruhestein, Teleporte, Portale), Markierungen und Berufe; dazu bis zu acht eigene Ringe mit Zaubern, Gegenständen, Reittieren und Makros – hineinziehen oder eintippen. Komfort → Ringe, die Tasten legst du dort fest.",
        },
    },
    {
        version = "6.39.0.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFErinnerungen zum Anklicken.|r Fehlt Gift, Öl, Wetzstein oder Essen und liegt etwas davon in der Tasche, genügt ein Klick: eine Sorte wird gleich benutzt, bei mehreren öffnet sich ein Ring um den Mauszeiger. Bei Waffen links Haupthand, rechts Nebenhand. Nicht im Kampf.",
            "|cff7C6CFFManaeffizienz im Zauber-Tooltip.|r Heilung oder Schaden je Mana und je Sekunde, aus den Zahlen des Tooltips – praktisch, um Ränge zu vergleichen. Komfort → Anzeigen.",
            "|cff7C6CFFDanke für Buffs.|r Bufft dich draußen ein Fremder, flüstert WeintCodex ihm einen Dank mit Augenzwinkern, passend zum Buff. Ab Werk aus, Komfort → Automatik.",
        },
    },
    {
        version = "6.38.3.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFHändler: nach dem Blättern fehlen keine Waren mehr.|r Wer auf „Weiter“ und wieder „Zurück“ klickte, sah auf der ersten Seite nur noch so viele Waren wie auf der letzten.",
        },
    },
    {
        version = "6.38.2.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFGroßes Händlerfenster aufgeräumt.|r Leere Plätze stehen nicht mehr verstreut im Raster, zwischen den Zeilen bleibt Luft, und der Rückkauf-Platz bleibt unten im Fuß statt mitten im Fenster.",
        },
    },
    {
        version = "6.38.1.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFDer Schwungtimer des Spiels im WeintCodex-Stil.|r Die Balken bekommen Textur, Rand und Schrift von WeintCodex – sie werden beim ersten Angriff gefunden. Abschaltbar unter Einheitenrahmen → Allgemein.",
            "|cff7C6CFF/wcui fenster mit Namen oder Text.|r Für Fenster, die keine Maus annehmen: „/wcui fenster Waffenhand“ findet den Rahmen über seine Beschriftung.",
        },
    },
    {
        version = "6.38.0.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFDas Händlerfenster lässt sich groß ziehen.|r Am Griff unten rechts – so viele Waren, wie hineinpassen, stehen nebeneinander und untereinander, Blättern nur noch, wenn es mehr sind. Die Größe bleibt gemerkt. Abschaltbar unter Komfort → Automatik.",
        },
    },
    {
        version = "6.37.1.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFDer Laufweg geht nicht mehr durch Wände.|r Die Linie auf der Minikarte knickt jetzt an den Ecken, statt sie abzuschneiden, und der Pfeil zeigt auf die nächste Ecke statt durch einen Raum ohne Tür. Gemeldet aus Ironforge.",
        },
    },
    {
        version = "6.37.0.1",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFKein Ruckeln mehr mit der Questhilfe.|r Das Nachsehen im Kalender löste sich selbst immer wieder aus, und die Minikarte rechnete dadurch jedes Bild alle Quests neu. Jetzt wird nur neu gerechnet, wenn sich die laufenden Feste wirklich ändern.",
        },
    },
    {
        version = "6.37.0.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFFestquests nur, wenn das Fest läuft.|r Die Questhilfe kennt die Quests von Mondfest, Liebe liegt in der Luft, Kinderwoche, Sonnenwendfest, Erntedankfest, Schlotternächte, Winterhauchfest und Dunkelmond-Jahrmarkt und zeigt sie nur, solange der Kalender des Spiels das Fest nennt. Eigener Schalter „Feste“ unter der Karte; auf Wunsch auch alle.",
            "|cff7C6CFFBuffs im WeintCodex-Stil greifen jetzt.|r Die Gestaltung lief bisher gar nicht an. /wcui prüfen zeigt, wie viele Symbole gestaltet sind.",
        },
    },
    {
        version = "6.36.0.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFBuffs im WeintCodex-Stil.|r Die Symbole oben rechts sind beschnitten wie die Aktionsknöpfe, mit feinem dunklem Rand und kleiner Restzeit in der Schrift von WeintCodex. Debuffs zeigen ihre Art weiter als Farbe am Rand. Abschaltbar bei der Minikarte.",
        },
    },
    {
        version = "6.35.3.2",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFDie Wegsuche rechnet nicht mehr im Dauerlauf.|r Wechselte der Pfeil sein Ziel, begann sie von vorn und wurde nie fertig. Jetzt merkt sie sich Wege je Ziel und lässt eine laufende Suche zu Ende rechnen. /wcui pfeil zeigt, wie oft sie sucht.",
        },
    },
    {
        version = "6.35.3.1",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFDie Wegsuche übers Gelände frisst keinen Speicher mehr.|r Bei langen Wegen packte sie Kartenabschnitte immer wieder neu aus und wurde dadurch nie fertig – jetzt behält sie das kleine Wegenetz und entpackt das große Gitter nur, wo sie es braucht.",
            "|cff7C6CFFGlitzern erkennt Erz und Kräuter vor dir.|r Das Spiel meldet ein Objekt nicht als Einheit; jetzt reicht seine Kennung.",
        },
    },
    {
        version = "6.35.3.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFWeintCodex UI im Spielmenü an seinem Platz.|r Direkt unter „Bearbeitungsmodus“, in Farbe: Weint grün, Codex lila, UI türkis.",
        },
    },
    {
        version = "6.35.2.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFDeutlich weniger Speicherabfall beim Laufen mit dem Questpfeil.|r Die Wegsuche übers Gelände legte bei jeder Neuberechnung große Tabellen neu an und packte Kartenabschnitte immer wieder aus; jetzt nutzt sie dieselben Tabellen weiter und behält die zuletzt gebrauchten Abschnitte. Die Wege bleiben dieselben.",
            "|cff7C6CFFErz und Kräuter finden ihre Plakette zuverlässiger.|r Fand das Glitzern die Plakette des Objekts nicht direkt, blieb es aus – jetzt sucht es sie unter allen Plaketten.",
        },
    },
    {
        version = "6.35.1.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFGestaltungsmodus aufgeräumt.|r Questpfeil, Kompass, Haltbarkeit, Erinnerungen, Markieren, Seltene Gegner und Kampfhinweis liegen ab Werk untereinander statt übereinander. Die Leiste des Gestaltungsmodus lässt sich wegziehen, und das Band des Testmodus verschwindet, solange der Gestaltungsmodus offen ist – seine Leiste zeigt „Testdaten“ ohnehin.",
            "|cff7C6CFF„WeintCodex UI“ im Spielmenü.|r Esc drücken und den Eintrag wählen – die Einstellungen öffnen sich.",
        },
    },
    {
        version = "6.35.0.0",
        date    = "15.10.2026",
        notes   = {
            "|cff7C6CFFKompass für den Questpfeil.|r Auf Wunsch ein schmales Band oben am Bildschirm mit N, O, S, W: das Ziel als Nadel, der nächste Flugmeister oder Anleger und der Punkt voraus auf dem Weg mit Entfernung. Wahlweise neben dem Pfeil oder statt ihm, Größe einstellbar, verschiebbar im Gestaltungsmodus.",
        },
    },
    {
        version = "6.34.0.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFInfozeile auch unter der Minikarte.|r Beim Chat gibt es dafür eine eigene Seite: unter dem Chat oder unter der Minikarte, und jeder Wert einzeln an oder aus. Neu dabei: Koordinaten (Klick öffnet die Karte) und Gildenmitglieder online (Klick öffnet die Gilde). Passt nicht alles nebeneinander, bricht die Zeile um.",
        },
    },
    {
        version = "6.33.7.1",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFKombopunkte in der Vorschau.|r Die Plakette in den Einstellungen zeigt 3 von 5 mit deinen Farben und deiner Form – bei jeder Klasse. Die Punkte liegen unter der Bedrohungsleiste, der Zauberbalken rückt darunter.",
        },
    },
    {
        version = "6.33.7.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFKombopunkte nach Wunsch einfärben.|r Eigene Seite bei den Plaketten: eine Farbe je Stand von 1 bis 5 – ab Werk von Rot bis Grün –, alle Punkte in der Farbe des Stands, jeder Punkt in seiner Farbe oder eine Farbe für alle. Dazu Höhe, Abstände, über oder unter der Plakette und leere Plätze an oder aus.",
        },
    },
    {
        version = "6.33.6.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFKombopunkte an der Namensplakette.|r Schurken und Druiden in Katzengestalt sehen ihre Punkte als Reihe unter der Plakette ihres Ziels – andere Klassen und Gestalten nicht. Abschaltbar bei den Plaketten.",
        },
    },
    {
        version = "6.33.5.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFChat bei 0 % wirklich unsichtbar.|r Auch der Schatten um das Fenster und der Grund des Spiels verschwinden – sichtbar bleibt nur die Schrift, in jedem Chatfenster.",
            "|cff7C6CFFMikromenü im Bearbeitungsmodus verschieben.|r Wo du es dort loslässt, bleibt es jetzt stehen, statt nach unten links zurückzuspringen.",
        },
    },
    {
        version = "6.33.4.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFChat bei 0 % Deckkraft ganz durchsichtig.|r Reiterzeile, Rand und Infozeile verschwinden mit, nur die Schrift bleibt.",
            "|cff7C6CFFChat bleibt nach dem Neuladen bündig am Rand.|r Vorher rückte ihn das Spiel beim Laden ein Stück nach innen.",
            "|cff7C6CFFMikromenü und Taschenleiste bleiben, wo du sie hinziehst.|r Das Spiel setzte sie bei manchen nach dem Anordnen zurück.",
            "|cff7C6CFFNeue Regelart „Zauberöl auf der Waffe“.|r Kein Öl auswählen nötig – die Regel nimmt das stärkste Öl in deiner Tasche und schweigt, wenn keins da ist.",
        },
    },
    {
        version = "6.33.3.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFErinnerung an Zauberöl für Zauberwirker.|r Magier, Priester, Hexenmeister, Druiden und Paladine werden erinnert, wenn ein Zauber- oder Manaöl in der Tasche liegt und die Waffe keins trägt – mit dem stärksten Öl als Vorschlag. Ohne Öl in der Tasche bleibt es still. Wer schon eigene Regeln hat, ergänzt sie mit „Für meine Klasse“.",
        },
    },
    {
        version = "6.33.2.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFDie Route liegt über dem Unerkundeten der Karte.|r Vorher verschwand sie unter der Abdunklung, sobald sie durch ein Gebiet lief, das du noch nicht aufgedeckt hast.",
            "|cff7C6CFFMikromenü und Taschenleiste ohne goldene Rahmen.|r Das Mikromenü steht auf einer Kachel wie die Aktionsleisten, die Taschenleiste verliert ihren Rahmen und die Trenner; auch der Schlüsselbund ist flach.",
        },
    },
    {
        version = "6.33.1.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFRuhigere Weltkarte.|r Schiffslinien biegen jetzt mit ihrer Richtung – steigende nach oben, fallende nach unten – statt alle gleich. Deine Route erscheint erst auf der Karte des Kontinents oder Gebiets, nicht mehr quer über die ganze Welt.",
        },
    },
    {
        version = "6.33.0.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFSchiffs- und Zeppelinlinien auf der Weltkarte geschwungen, mit Abfahrten am Anleger.|r Fährst du mit der Maus über einen Anleger, steht dort jede Linie mit Ziel und – sobald gemessen – „liegt an · fährt in 0:47“ oder „kommt in 3:23“. Ungemessene Linien sagen das, statt eine Zeit zu raten.",
            "|cff7C6CFFRazorfen Downs und die Drowned City sind bebildert.|r Kopfbild und Bossbilder; in der Drowned City nur Zul'Alai, weil die anderen Bosse noch nicht feststehen.",
        },
    },
    {
        version = "6.32.6.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFBeide Züge der Tiefenbahn im Fahrplan.|r Eine Fahrt reicht: Der zweite Zug fährt im selben Takt versetzt, und der Pfeil nennt immer den, der zuerst abfährt. Verpasst du einen, steht sofort die Abfahrt des anderen da.",
        },
    },
    {
        version = "6.32.5.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFAbfahrtszeit der Tiefenbahn wird angezeigt.|r Nach einer Fahrt steht unter dem Pfeil „Tiefenbahn nehmen, Abfahrt in 1:20“ – auch, solange du noch vor dem Eingang stehst. Vorher wählte er manchmal den zweiten, nie gemessenen Zug und schrieb „Fahrplan unbekannt“.",
        },
    },
    {
        version = "6.32.4.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFIn der Tiefenbahn weiß der Pfeil jetzt, wo du bist.|r Statt „Position unbekannt“ führt er weiter zum Ziel – und misst dabei die Abfahrtszeiten der Bahn.",
            "|cff7C6CFFDie Route auf der Karte läuft mit.|r Sie beginnt bei dir, nicht dort, wo geplant wurde, und folgt dem Gelände auch in der Ferne statt von Abschnitt zu Abschnitt gerade zu laufen.",
        },
    },
    {
        version = "6.32.3.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFDie Route ist jetzt gelb – mit dunkler Kontur.|r So hebt sie sich auf der Karte am besten ab, auch auf gelbem Grund. Auf der Welt- und den Kontinentkarten, die selbst gelb-orange sind, wechselt sie von selbst auf Türkis. Unter „Farbe der Route“ lässt sich das festlegen.",
        },
    },
    {
        version = "6.32.2.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFDie Route auf der Weltkarte ist jetzt zu sehen.|r Sie lag bisher unsichtbar in der Ecke der Karte.",
            "|cff7C6CFFSchiffslinien neu gezeichnet:|r gestrichelt und gerade von Anleger zu Anleger, auf der Weltkarte quer übers Meer – statt der Kringel an den Häfen.",
            "|cff7C6CFFHöhenunterschied stimmt wieder.|r Er rechnete gegen einen Punkt auf dem Weg statt gegen das Ziel und zeigte deshalb Hunderte Meter, wo keine sind.",
            "|cff7C6CFFAn Flugpunkte erinnern.|r Kommst du an einem Flugmeister vorbei, dessen Flugpunkt du noch nicht hast, sagt WeintCodex Bescheid – fürs spätere Reisenetz.",
            "|cff7C6CFFTiefenbahn:|r Der Pfeil sagt jetzt „Tiefenbahn nehmen“ und führt zum Eingang, statt die Luftlinie zu zeigen.",
            "|cff7C6CFFWeniger Speicher:|r Die Geländekarte braucht im Spiel ein Dreißigstel des Speichers, der Questpfeil legt einen Bruchteil des Abfalls an.",
        },
    },
    {
        version = "6.32.1.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFDie Route steht jetzt auch auf der Weltkarte.|r Öffnest du die Karte, siehst du den ganzen Weg des Questpfeils: zu Fuß dem Gelände nach, Flüge von Flugmeister zu Flugmeister, Schiffe und Zeppeline auf ihrer echten Fahrstrecke.",
            "|cff7C6CFFSchiffslinien auf der Karte.|r Alle Schiffe, Zeppeline und die Tiefenbahn deiner Fraktion als Linien zwischen den Anlegern. Beides einzeln abschaltbar im Questpfeil.",
            "|cff7C6CFFWeltkarte:|r Das helle Rechteck am Rand (Rotkammgebirge unten rechts) ist jetzt wirklich weg – schmale Randstücke erkundeter Gebiete bekommen den weichen Rand.",
        },
    },
    {
        version = "6.32.0.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFDer Pfeil folgt jetzt dem Gelände.|r Statt der Luftlinie zeigt er auf den echten Laufweg um Berge, Seen und Schluchten herum, und die Minikarte zeichnet ihn gepunktet. Die Entfernung ist die des Weges, nicht der Luftlinie. Ausschaltbar unter „Laufweg übers Gelände“.",
            "|cff7C6CFFRuhestein wird erkannt.|r Rastest du im Gasthaus deines Bindeorts, merkt sich der Planer die Lage; bis dahin nimmt er den Flugpunkt des Ortes. Der Ruhestein muss dafür nicht mehr benutzt werden.",
            "|cff7C6CFFAbfahrtszeiten mit Gilde und Gruppe teilen.|r Wer mitfährt, misst den Takt – und alle anderen mit WeintCodex sehen danach „Abfahrt in 1:20“. Geteilt wird nur der Takt, nie dein Ort.",
            "|cff7C6CFFWeltkarte:|r Ein hartes, helles Rechteck am Rand (z. B. unten rechts im Rotkammgebirge) ist weg – aufgedeckte Kartenteile bekommen jetzt auch den weichen Rand.",
        },
    },
    {
        version = "6.31.2.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFDer Routenplaner kennt jetzt die echten Wege.|r Echte Flugzeiten jeder Strecke, echte Laufwege zwischen Flugmeistern, Anlegern und Portalen – er lässt dich nicht mehr über Berge laufen, die man nicht überqueren kann. Inseln wie Teldrassil erreicht er nur per Schiff oder Portal.",
            "|cff7C6CFFRuhestein, Teleports, Abfahrtszeiten.|r Spart der Ruhestein mindestens zwei Minuten, schlägt der Pfeil ihn vor; Magier-Teleports ebenso. Fährst du einmal mit einem Schiff, Zeppelin oder der Tiefenbahn, kennt er ihren Takt auf deinem Realm und sagt „Abfahrt in 1:20“ – vorher ehrlich „Fahrplan unbekannt“.",
            "|cff7C6CFFLinie auf der Minikarte.|r Gepunktet bis zum nächsten Wegpunkt. Und: kennt er noch keinen deiner Flugpunkte, sagt er dir, dass du beim Flugmeister einmal die Flugkarte öffnen musst.",
        },
    },
    {
        version = "6.31.1.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFDer Questpfeil plant den Weg jetzt selbst.|r Ist ein Flug, ein Schiff, ein Zeppelin, die Tiefenbahn oder ein Portal schneller als laufen, zeigt er zuerst zum Flugmeister oder Anleger und sagt, wohin es von dort geht – mit ungefährer Reisezeit, auch auf einen anderen Kontinent. Kein zusätzliches Addon nötig.",
            "|cff7C6CFFFlugpunkte lernt er von dir.|r Öffne einmal beim Flugmeister die Flugkarte: dann kennt er deine Flugpunkte. Jeder Flug, den du machst, ersetzt seine Schätzung durch die gemessene Zeit. Ein- und ausschalten im Questpfeil unter „Routenplaner“.",
        },
    },
    {
        version = "6.31.0.0",
        date    = "14.10.2026",
        notes   = {
            "|cff7C6CFFQuestpfeil und Routenplaner arbeiten zusammen.|r Ist Shortest Path Forever installiert, wählt der Questpfeil weiter das nächste lohnende Ziel – und lässt sich von Shortest Path den schnellsten Weg dorthin planen, mit Flugrouten, Schiffen und Portalen. Unter dem Pfeil steht dann die echte Reisezeit und die nächste Etappe, auch auf einem anderen Kontinent.",
            "|cff7C6CFFDeine eigenen Reisen bleiben deine.|r Startest du in Shortest Path selbst eine Reise, ersetzt der Questpfeil sie nie; brichst du seine ab, fragt er für dieses Ziel nicht wieder. Einstellbar im Questpfeil unter „Routenplaner“.",
        },
    },
    {
        version = "6.30.55.7",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFFMessenger: „Nach dem Senden weiterschreiben“.|r Neuer Schalter, ab Werk aus. An bleibt das Eingabefeld nach Enter aktiv für die nächste Nachricht; Enter auf leerem Feld gibt die Tastatur immer frei.",
        },
    },
    {
        version = "6.30.55.6",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFFNach dem Senden im Messenger kannst du sofort weiterlaufen.|r Enter schickt die Nachricht ab und gibt die Tastatur frei – wie die Chatzeile des Spiels. Weiterschreiben: ins Feld klicken oder R drücken.",
        },
    },
    {
        version = "6.30.55.5",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFFMunition erinnert auch nach dem Sortenwechsel.|r Liegt neue Munition in der Tasche, die alte ist aber verschossen, heißt es „nicht angelegt“ statt „leer“; angelegt zählt die Menge in den Taschen.",
        },
    },
    {
        version = "6.30.55.4",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFFDie Rolle der geringeren Hervorrufung erinnert nicht mehr.|r Ihre Abklingzeit von 8 Minuten wurde als Wirkdauer gelesen.",
        },
    },
    {
        version = "6.30.55.3",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFFKeine Erinnerung mehr an Rollen mit Sofortwirkung.|r Was sofort Mana oder Leben gibt – etwa die Rolle der geringen Hervorrufung – ist kein fehlender Buff; erinnert wird nur an Rollen, Elixiere und Fläschchen, die über Minuten wirken.",
        },
    },
    {
        version = "6.30.55.2",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFFSchriftrollen erinnern nur noch, wenn es passt.|r Eine Rolle, deren Wert deiner Klasse nichts bringt, bleibt still; ebenso eine, die auf eine Waffe gehört, die du nicht trägst (kein Stab, keine Rune für den Stab). Hebt schon ein Buff denselben Wert oder liegt die Rune auf der Waffe, gilt sie als aktiv.",
        },
    },
    {
        version = "6.30.55.1",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFFNamensplaketten von Elite-Gegnern überlappen nicht mehr.|r Der Drache steht jetzt links neben den Zielpfeilen statt auf ihnen, und die Pfeile halten Abstand zum goldenen Rahmen.",
        },
    },
    {
        version = "6.30.55.0",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFFProfil-Import mit Auswahl.|r Nach dem Einfügen hakst du an, was übernommen wird – jeder WeintCodex-Bereich einzeln, Plätze, Layouts, Spieleinstellungen, Tastenbelegung. „Alle“ und „Keine“ inklusive; die Tastenbelegung ist nicht vorgewählt.",
        },
    },
    {
        version = "6.30.54.0",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFF/wcui sperre öffnet jetzt immer|r – auch nachdem die Taschen geöffnet waren.",
        },
    },
    {
        version = "6.30.53.0",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFFSperr-Bericht heißt jetzt „/wcui sperre“.|r „/wcui taschen“ öffnete weiter die Taschen-Seite im Codex – der Bericht zum Kopieren kommt mit „/wcui sperre“.",
        },
    },
    {
        version = "6.30.52.0",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFF„/wcui taschen“ als Bericht zum Kopieren.|r Zeigt die letzten Sperren gegen WeintCodex und alles, was an den Taschenknöpfen und im Spiel als von WeintCodex angefasst gilt – Grundlage, um die Sperre beim Benutzen aus den Taschen zu finden.",
        },
    },
    {
        version = "6.30.51.0",
        date    = "13.10.2026",
        notes   = {
            "|cff7C6CFFGegenstände aus den Taschen benutzen, ohne Sperrmeldung.|r Wer etwa eine Fackel mit „Benutzen“-Zauber aus den WeintCodex-Taschen anklickte, bekam „WeintCodex wurde geblockt“. Die Taschen fassen die Knöpfe des Spiels jetzt so an, dass das Spiel den Klick als seinen eigenen erkennt.",
        },
    },
    {
        version = "6.30.50.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFQuestfortschritt rückt nur bei Zielpfeilen zur Seite.|r Ohne Zielpfeile (Ziel hervorheben: Ring) steht die Zahl wieder direkt neben dem Balken.",
        },
    },
    {
        version = "6.30.49.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFQuestfortschritt und Zielpfeile überlappen nicht mehr.|r Die Zahl neben der Namensplakette rückt um den Platz der Zielpfeile nach links.",
        },
    },
    {
        version = "6.30.48.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFRoter Punkt, wenn Kontrolle nicht wirkt.|r Verwandlung auf einen Untoten, Fesseln auf einen Humanoiden: oben links am Knopf zeigt ein roter Punkt, dass der Zauber beim Ziel nicht greift. Abschaltbar unter Aktionsleisten → Erweitert.",
        },
    },
    {
        version = "6.30.47.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFVerlauf mit Gesprächsliste und „Zurück“.|r Im Verlauf stehen links alle Gespräche der letzten 7 Tage – ein Klick zeigt das ganze Gespräch nach Tagen. „Zurück“ verlässt den Verlauf. Die Namen im Verlauf sind wieder richtige Links.",
        },
    },
    {
        version = "6.30.46.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFAlte Nachrichten nur noch im Verlauf.|r Liste und Gespräch zeigen nur, was in dieser Sitzung geschrieben wurde. Die letzten 7 Tage stehen hinter dem Knopf „Verlauf“ – ein Klick auf einen Namen dort öffnet das ganze Gespräch.",
        },
    },
    {
        version = "6.30.45.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFKnopf „Verlauf“ im Flüster-Messenger.|r Zeigt alle Nachrichten der letzten 7 Tage aller Charaktere nach Zeit, mit „Heute“, „Gestern“ und Datum. Ein Klick auf einen Namen öffnet das Gespräch.",
        },
    },
    {
        version = "6.30.44.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFFlüster-Verlauf für das ganze Konto.|r Jeder Charakter sieht auch, was die anderen in den letzten 7 Tagen geflüstert bekommen haben – mit „@Name“ in der Liste und „erhalten mit …“ oben im Gespräch.",
        },
    },
    {
        version = "6.30.43.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDer Flüster-Messenger merkt sich 7 Tage.|r Wer dir geschrieben hat und was, bleibt über das Ausloggen hinaus – je Charakter, in einer eigenen Datei. Ältere Nachrichten tragen das Datum, das Mausrad blättert durch die Liste. Abschaltbar unter „Verlauf 7 Tage behalten“.",
        },
    },
    {
        version = "6.30.42.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDas Klassenbild bleibt dir vorbehalten.|r Beim Betrachten anderer Spieler steht hinter der Figur wieder der Hintergrund des Spiels, passend zu ihrem Volk.",
        },
    },
    {
        version = "6.30.41.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFBetrachten trägt nicht mehr deine Klassenfarbe.|r Ein fremder Charakter bekommt das neutrale Gold; seine Klasse zeigen Name und Klassenbild. Die schwarze Fläche über dem Klassenbild ist weg.",
        },
    },
    {
        version = "6.30.40.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFBetrachten anderer Spieler im WeintCodex-Design.|r Ohne Metallrahmen, flache Ausrüstungsplätze – und hinter der Figur das Bild ihrer Klasse.",
        },
    },
    {
        version = "6.30.39.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFTransmogrifizieren im WeintCodex-Design.|r Ohne Metallrahmen und roten Knöpfe, ruhige Flächen in Gold – und hinter deiner Figur das große Bild deiner Klasse, wie im Charakterfenster.",
        },
    },
    {
        version = "6.30.38.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFProfil-Export nimmt jetzt alles mit.|r Neben allen WeintCodex-Einstellungen auch das aktive Layout des Bearbeitungsmodus (auch ein eigenes), die Einstellungen des Spiels (ohne Grafik), die Tastenbelegung und ob die Oberfläche an ist. Ein importiertes Layout kommt als neues Layout dazu, nie über ein bestehendes.",
        },
    },
    {
        version = "6.30.37.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFBattle.net oder Flüstern im Spiel – auf einen Blick.|r In der Gesprächsliste steht vor jedem Namen ein blaues „BN“ oder ein rosa „W“, oben im Gespräch „Battle.net“ oder „Flüstern im Spiel“.",
        },
    },
    {
        version = "6.30.36.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFZahnrad und Schrift im Flüster-Messenger.|r Das Zahnrad oben im Fenster führt zu seinen Einstellungen. Dort lassen sich Schriftart, Größe und die Farben für fremden Text, eigenen Text und „Du“ einstellen.",
        },
    },
    {
        version = "6.30.35.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFF„Flüstern“ aus dem Menü schreibt im Messenger.|r Öffnet „/w Name“ oder „Flüstern“ im Rechtsklickmenü den Messenger, liegt die Eingabe gleich dort – nicht mehr zusätzlich unten im Chat.",
        },
    },
    {
        version = "6.30.34.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDer Flüster-Messenger fühlt sich mehr nach Messenger an.|r Schreiben und Enter direkt im Fenster, das Feld bleibt zum Weiterschreiben aktiv. Die Liste zeigt die letzte Nachricht und wann, aufeinanderfolgende Nachrichten stehen als Block, und das Fenster lässt sich unten rechts größer ziehen.",
        },
    },
    {
        version = "6.30.33.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFMehr in der Aufschlüsselung.|r Fähigkeiten des Begleiters tragen seinen Namen, der Tooltip einer Fähigkeit zeigt Overkill, Ziele mit Anteil und ob sie vermeidbar oder tödlich war – soweit das Spiel es nennt.",
        },
    },
    {
        version = "6.30.32.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFSchadensanzeige direkt verschieben.|r An der Kopfzeile ziehen setzt das Fenster um – ohne Gestaltungsmodus. „Fenster fixieren“ in den Einstellungen hält es fest.",
        },
    },
    {
        version = "6.30.31.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFNeu: „/wcui messung“.|r Zeigt nach einem Kampf, welche Zahlen das Spiel der Schadensanzeige überhaupt gibt – Grundlage für kritische Treffer, Trefferzahlen und mehr in der Aufschlüsselung.",
        },
    },
    {
        version = "6.30.30.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFKein Lua-Fehler mehr beim Hinweis auf seltene Gegner im Kampf.|r Der Hinweis wird im Kampf nur unsichtbar und verschwindet ganz, sobald der Kampf vorbei ist.",
        },
    },
    {
        version = "6.30.29.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFF„Einsamer Wolf“ wird jetzt erkannt.|r Das Talent wird über die Talente des Spiels, den Zauber und deine Buffs gesucht – dann schweigt „Begleiter fehlt“. „/wcui wolf“ zeigt, was gefunden wurde.",
        },
    },
    {
        version = "6.30.28.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDie Essens-Erinnerung erkennt mehr Essen.|r Auch Essen, das das Spiel anders einsortiert – etwa Kräutergebackenes Ei oder Essen für mehr Erfahrung – zählt jetzt, sobald sein Tooltip satt macht oder Erfahrung gibt. „/wcui essen“ zeigt, was erkannt wird.",
        },
    },
    {
        version = "6.30.27.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFMausrad-Klickzauber nur über den Rahmen.|r Außerhalb des Kampfes zoomt das Mausrad wie gewohnt und zaubert nur über Gruppen- und Einheitenrahmen. Im Kampf wirkt es auf jede Einheit unter der Maus – dort lässt das Spiel keinen Wechsel zu.",
        },
    },
    {
        version = "6.30.26.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFKeine Skript-Warnung mehr beim Mausrad-Klickzauber.|r Die Belegung nutzt keinen Skriptbefehl mehr. Dafür zoomt das Mausrad ohne Umschalt, Strg oder Alt die Kamera nicht mehr, solange es belegt ist.",
        },
    },
    {
        version = "6.30.25.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFLeisten kommen nach Gesprächen zuverlässig zurück.|r Läuft ein Questgeber weg, schließt sich das Gespräch jetzt selbst und die Oberfläche blendet wieder ein – auch wenn das Spiel das Ende nicht meldet.",
        },
    },
    {
        version = "6.30.24.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFKeine Fehlermeldung „forbidden object“ mehr im Chat.|r Beim Einkleiden der Fenster stieß WeintCodex auf geschützte Teile des Spiels – die werden jetzt übergangen.",
        },
    },
    {
        version = "6.30.23.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFTooltips für Buffs und Debuffs neben der Minikarte.|r Der Bereich um die Karte fing die Maus ab, sodass Auren dort keinen Tooltip zeigten.",
        },
    },
    {
        version = "6.30.22.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFKeine Begleiter-Erinnerung mit „Einsamer Wolf“.|r Wer als Jäger das Talent gelernt hat, lässt den Begleiter absichtlich weg – „Begleiter fehlt“ meldet sich dann nicht mehr. Bestehende Erinnerungen gelten sofort.",
        },
    },
    {
        version = "6.30.21.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFKlickzauber auf dem Mausrad.|r Mausrad hoch und runter lassen sich belegen, auch mit Umschalt, Strg oder Alt – einfach über dem Feld „Taste zuweisen“ scrollen. Ohne Einheit unter der Maus zoomt das Rad weiter die Kamera.",
        },
    },
    {
        version = "6.30.20.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDie Kraftleiste lässt sich besser lesen.|r Farbe „Heller“ macht Mana zu einem klaren Hellblau, oder du wählst eine eigene Farbe – und die Höhe steht jetzt direkt daneben statt unter „Erweitert“. Einheitenrahmen → Spieler.",
            "|cff7C6CFF/wcui maus|r nennt, was unter der Maus liegt – hilft, wenn ein Symbol keinen Tooltip zeigt.",
        },
    },
    {
        version = "6.30.19.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFKein graues Fragezeichen mehr auf der Minikarte.|r Dort steht ein „?“ nur noch, wenn du die Quest abgeben kannst – grau verwechselt man sonst mit einer Abgabe im Gebäude.",
        },
    },
    {
        version = "6.30.18.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFNoch weniger Arbeit im Hintergrund.|r Glitzern prüft dasselbe Objekt nur einmal, der Erfahrungsbalken schaut seltener nach der Maus.",
        },
    },
    {
        version = "6.30.17.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFWeintCodex arbeitet sparsamer im Hintergrund.|r Offene Fenster werden seltener nachgestaltet, der Suchwechsel ruht ohne Kräuter- und Bergbau, die Minikarte schreibt Koordinaten und Uhr nur neu, wenn sie sich ändern.",
        },
    },
    {
        version = "6.30.16.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFSchiffe, Zeppeline, Trams und Portale auch auf der Minikarte.|r In der Farbe der Fraktion, Maus darauf zeigt, wohin es geht. Abschalten: Komfort → Karte → „Reisen auch auf der Minikarte“.",
        },
    },
    {
        version = "6.30.15.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDas Interaktionssymbol über Objekten sitzt tiefer.|r Es steht jetzt dicht über Briefkasten, Kraut oder Erz statt weit darüber.",
        },
    },
    {
        version = "6.30.14.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDer dunkle Kasten an Briefkästen, Kräutern und anderen Objekten ist weg.|r Es war der leere Lebensbalken der Plakette des Spiels – WeintCodex blendet ihn jetzt aus und lässt nur das Interaktionssymbol stehen.",
        },
    },
    {
        version = "6.30.13.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDer Vergleich mit deiner Ausrüstung erscheint im Gespräch.|r Fährst du über eine Belohnung, steht daneben wieder, was du gerade trägst – auch wenn die Oberfläche im Gespräch ausgeblendet ist.",
        },
    },
    {
        version = "6.30.12.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDie Bedrohungsleiste deines Ziels färbt sich.|r Das Spiel verriet die Bedrohung über die Plakette nur verschlüsselt, über dein Ziel aber offen – WeintCodex fragt jetzt dort. Für Ziel, Fokus und den Gegner unter der Maus.",
        },
    },
    {
        version = "6.30.11.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFBedrohungsleiste: Farbe auch über den Balken selbst.|r Dazu nennt /wcui prüfen im Kampf, welche Farbe die Leiste am Ziel gerade hat und welche sie haben sollte.",
        },
    },
    {
        version = "6.30.10.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDie Bedrohungsleiste färbt sich im Kampf.|r Sie blieb grau, wenn das Spiel die Prozentzahl im Kampf verbirgt – jetzt färbt sie das Spiel selbst nach deinen Schwellen grün, gelb und rot.",
        },
    },
    {
        version = "6.30.9.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFF/wcui prüfen nennt Glitzern und Questhilfe.|r Stell dich vor ein Kraut und prüfe: der Bericht zeigt, was WeintCodex über das Objekt vor dir weiß – daran lässt sich sehen, warum es nicht glitzert.",
        },
    },
    {
        version = "6.30.8.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFKein dunkler Kasten mehr am Briefkasten.|r Objekte, die dem Spiel ein Leben nennen, bekamen noch eine Namensplakette – jetzt erkennt WeintCodex sie an ihrer Kennung.",
        },
    },
    {
        version = "6.30.7.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDie Questhilfe auch auf der Minikarte.|r Dieselben Symbole und Filter wie auf der Weltkarte, solange sie in Reichweite der Minikarte liegen – auch mit gedrehter Minikarte. Abschalten: Komfort → Questhilfe → „Auch auf der Minikarte“.",
            "|cff7C6CFFMehr Fundorte für Questziele.|r Je Ziel und Gebiet zeigt die Karte jetzt bis zu 25 Stellen statt 10.",
        },
    },
    {
        version = "6.30.6.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDie Questhilfe nutzt die Questsymbole des Spiels.|r Gelbes „!“ und „?“ wie beim Questgeber, grau, wenn eine Quest zu leicht oder noch nicht fertig ist. Ziele zeigen, was zu tun ist: Schwert zum Besiegen, Beutel für Beute, Zahnrad für Objekte.",
        },
    },
    {
        version = "6.30.5.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFWeintCodex braucht deutlich weniger Speicher.|r Der Bestand der Questhilfe belegte über 7 MB – jetzt knapp 2, gelesen wird nur, was die Karte gerade zeigt.",
        },
    },
    {
        version = "6.30.4.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDie Symbole der Questhilfe sehen aus wie die des Spiels.|r Goldener Kreis mit dunklem „!“ oder „?“ für das, was jetzt geht, grauer Kreis für zu leichte oder noch nicht fertige Quests.",
        },
    },
    {
        version = "6.30.3.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFKeine doppelten Koordinaten mehr auf der Weltkarte.|r Zeigt die Karte schon eigene Koordinaten, blendet WeintCodex seine Zeile aus.",
        },
    },
    {
        version = "6.30.2.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDie Filterleiste der Questhilfe verdeckt nichts mehr.|r Sie hängt jetzt unter dem Kartenfenster statt oben links auf der Karte, wo sie deinen Pfeil zudeckte.",
        },
    },
    {
        version = "6.30.1.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDie Questhilfe zeigt nur noch die Ziele der Quest, die du gerade machst.|r Wählen: Klick auf ihr „?“ auf der Karte oder auf die Quest im Questlog – der Questpfeil folgt mit. Rechtsklick löst die Wahl. Alle Ziele auf einmal gibt es weiter über „Alle Ziele“.",
        },
    },
    {
        version = "6.30.0.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFQuesthilfe auf der Weltkarte.|r Ein „!“ zeigt, wo neue Quests auf dich warten, ein „?“, wo du abgibst – gold, wenn die Quest fertig ist –, blaue Punkte, wo die Ziele deiner Quests sind. Oben links auf der Karte schaltest du, was du sehen willst. Einschalten: Komfort → Questhilfe.",
        },
    },
    {
        version = "6.29.30.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFElite-Gegner fallen auf.|r Ihre Plakette trägt einen goldenen Rahmen und den Drachen des Spiels, Bosse einen roten – auch im Kampf. Abschalten: Namensplaketten → Stufe.",
            "|cff7C6CFFDie Oberfläche bleibt nach Questgebern mit mehreren Quests sichtbar.|r Begann das nächste Gespräch, während sie noch zurückblendete, blieb sie danach fast unsichtbar.",
        },
    },
    {
        version = "6.29.29.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFKräuter und Erz glitzern zuverlässiger.|r Erkennt WeintCodex ein Kraut oder eine Erzader nicht am Mauszeiger des Spiels, liest es jetzt den Tooltip (Kräuterkunde/Bergbau). Was dabei geschieht, zeigt /wcui prüfen in der Zeile „Glitzern“.",
        },
    },
    {
        version = "6.29.28.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFTotems aus dem Kampf erscheinen unter dem Spielerrahmen.|r Im Kampf gestellte Totems fehlten dort und ließen sich nicht per Rechtsklick entfernen. Im Kampf läuft die Restzeit als Spirale statt als Zahl.",
        },
    },
    {
        version = "6.29.27.0",
        date    = "12.10.2026",
        notes   = {
            "|cff7C6CFFDie Knöpfe an der Minikarte stehen, wo du willst.|r Aufspüren, Kalender, Post und Schwierigkeit lassen sich links, rechts, über oder unter die Karte setzen: Minikarte → Allgemein → „Seite der Knöpfe“.",
        },
    },
    {
        version = "6.29.26.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFDie Oberfläche behält deine Größe.|r Beim Einrichten stellte WeintCodex die Skalierung des Spiels fest auf 1 – auf 1440p und 4K wurden Leisten und Rahmen dadurch fast doppelt so groß. Jetzt bleibt die Skalierung, die du im Spiel hast. Wer das feste Raster will: Allgemein → Bildschirm → „Fest auf 1“.",
        },
    },
    {
        version = "6.29.25.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFNach der Installation kommt zuerst der Willkommensbildschirm.|r Bisher öffnete sich die Einführung im Codex und der Willkommensbildschirm wartete dahinter – oft für immer. Die Einführung folgt jetzt beim nächsten Einloggen.",
            "|cff7C6CFFDer Codex passt immer auf den Bildschirm.|r Ist er größer als das Bild, wird er verkleinert, statt über den Rand zu ragen.",
        },
    },
    {
        version = "6.29.24.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFKein dunkler Kasten mehr unter Zahnrad und Sprechblase.|r An Tischen, Laternen und anderen Objekten in der Nähe zeigt das Spiel jetzt seine Hinweise – WeintCodex legte dort eine leere Plakette darunter. Objekte bekommen keine mehr.",
        },
    },
    {
        version = "6.29.23.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFDie Gruppe zeigt, wer führt.|r Eine Krone oben links am Rahmen des Gruppenleiters – jetzt auch an den Gruppenrahmen des Spiels im WeintCodex-Stil, nicht nur an den eigenen Kacheln. Abschaltbar unter Gruppenrahmen.",
        },
    },
    {
        version = "6.29.22.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFNamensplaketten lassen sich auch ohne Oberfläche abschalten.|r Ohne die Oberfläche von WeintCodex heißt der Schalter bei den Namensplaketten „Plaketten an“ – aus heißt: gar keine Plaketten, auch nicht die des Spiels. Mit V holst du sie jederzeit zurück.",
        },
    },
    {
        version = "6.29.21.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFTaschen frei verschieben.|r Das Taschenfenster ziehst du jetzt jederzeit mit der Maus an seiner Fläche – ohne Gestaltungsmodus. Der Platz bleibt.",
            "|cff7C6CFFQuestfortschritt neben der Plakette.|r Die Zahl („8/10“) steht jetzt links neben dem Balken und liegt nicht mehr über dem Namen.",
        },
    },
    {
        version = "6.29.20.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFNamensplaketten ganz aus.|r Wer die Plaketten von WeintCodex abschaltet, sah bisher die des Spiels. Unter Namensplaketten → Allgemein → „Plaketten des Spiels: Ausblenden“ sind dann gar keine mehr da; mit V holst du sie jederzeit zurück.",
        },
    },
    {
        version = "6.29.19.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFKombopunkte beim Schurken zeigen wieder etwas.|r WeintCodex liest sie jetzt auf beiden Wegen des Spiels und merkt selbst, welcher stimmt. Zeigt es trotzdem nichts: /wcui kombo nennt, was das Spiel meldet.",
        },
    },
    {
        version = "6.29.18.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFGruppenwerkzeuge klappen am oberen und unteren Rand senkrecht.|r Oben öffnet das Menü nach unten, unten nach oben – der Griff liegt dann quer unter bzw. über der Fläche. An der Seite bleibt es wie gehabt.",
        },
    },
    {
        version = "6.29.17.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFGriff und Pfeil der Gruppenwerkzeuge folgen beim Ziehen.|r Im Gestaltungsmodus wandert der Griff schon beim Ziehen auf die Seite zur Bildschirmmitte, und nach dem Loslassen am Rand richtet sich das Menü sofort neu aus.",
        },
    },
    {
        version = "6.29.16.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFBodenmarkierungen einzeln entfernen.|r Rechtsklick auf ein Zeichen unter „Boden markieren“ nimmt genau dieses weg. „Alle entfernen“ räumt jetzt wirklich alle acht ab.",
        },
    },
    {
        version = "6.29.15.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFGruppenwerkzeuge klappen zur Bildschirmmitte auf.|r Am unteren Rand nach oben, am rechten Rand nach links, oben nach unten – der Griff sitzt immer auf der Seite zur Mitte.",
        },
    },
    {
        version = "6.29.14.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFGruppenwerkzeuge werden beim Drüberfahren wieder voll sichtbar.|r Die Fläche blieb blass, auch mit der Maus darauf.",
        },
    },
    {
        version = "6.29.13.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFEigene Gruppenwerkzeuge statt des Menüs links.|r In der Gruppe: Ziel und Boden markieren, Bereitschaftscheck, Rollenabfrage, Countdown, Pings beschränken, Gruppe verlassen. Blass, bis die Maus darüber ist, mit dem Griff am Rand ein- und ausklappbar, im Gestaltungsmodus frei verschiebbar. Einstellungen: Gruppenrahmen → Gruppenwerkzeuge.",
        },
    },
    {
        version = "6.29.12.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFDebuffs am Zielrahmen auch darunter.|r Unter Einheitenrahmen → Ziel → Auren im Einzelnen wählst du „Über dem Rahmen“ oder „Unter dem Rahmen“ – darunter stehen sie unter dem Platz des Zauberbalkens, links- oder rechtsbündig.",
        },
    },
    {
        version = "6.29.11.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFKlickzauber auf Tastatur-Tasten bleiben nach dem Einloggen.|r Die Seitentasten mehrtastiger Mäuse wirkten bis zum nächsten Einloggen – danach war die Belegung weg. Jetzt legt WeintCodex sie neu, sobald das Spiel seine Tastenbelegung geladen hat, und vor der von Leisten-Addons.",
            "|cff7C6CFFIm Gestaltungsmodus den Bearbeitungsmodus des Spiels dazuschalten.|r „Rahmen des Spiels: an“ oben in der Leiste öffnet ihn zusätzlich – du siehst, wo Blizzards Rahmen liegen, und verschiebst beides nebeneinander. Noch ein Klick schließt ihn wieder.",
        },
    },
    {
        version = "6.29.10.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFBreitbild wird unterstützt.|r Auf 21:9 und 32:9 rücken Chat, Minikarte, Questliste, Schadensanzeige und Taschen in einen Bereich in der Mitte, statt am äußersten Rand zu kleben. Einstellbar unter Allgemein: 16:9, 21:9 oder bis an den Rand. Das Seitenverhältnis erkennt WeintCodex selbst; ändert sich der Bildschirm, sagt es Bescheid, dass /wcui einrichten Chat, Minikarte und Questliste zurechtrückt.",
        },
    },
    {
        version = "6.29.9.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFKlickzauber nehmen jede Maustaste.|r Auf der Seite Klickzauber die Maus auf „Taste zuweisen“, Taste drücken – Maustasten bis 12 wirken direkt auf dem Rahmen. Schickt deine Maus Tastatur-Tasten (Corsair Scimitar, Razer Naga), wirkt die Taste auf die Einheit unter der Maus und tut sonst nichts mehr, solange sie belegt ist.",
            "|cff7C6CFFDer Chat geht bis in die Ecke.|r Oben links und rechts lässt er sich jetzt bündig an den Bildschirmrand schieben.",
        },
    },
    {
        version = "6.29.8.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFBeute und Würfeln lassen sich verschieben.|r Das Beutefenster und die Würfelfenster in der Gruppe ziehst du mit der Maus, der Platz bleibt. Umschalt + Rechtsklick setzt sie zurück.",
            "|cff7C6CFFDie Bedrohungsleiste zeigt Farbe nach Prozent.|r Ab 50 % grün, ab 75 % gelb, ab 90 % rot, mit Aggro immer rot – statt „Aggro: Du“. Die Grenzen sind einstellbar.",
        },
    },
    {
        version = "6.29.7.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFDas Addon ist ein gutes Drittel kleiner.|r Boss- und Klassenbilder liegen jetzt in der Größe vor, in der das Fenster sie zeigt – zu sehen ist derselbe Ausschnitt in derselben Schärfe, nur der Download ist kleiner.",
        },
    },
    {
        version = "6.29.6.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFBossbilder auch in Excavation Site.|r Die Bosskarten blieben flach und ohne Bild, weil die Reihenfolge der Bosse unbekannt ist. Gibt es ein Bild, ist die Karte jetzt hoch und zeigt es.",
        },
    },
    {
        version = "6.29.5.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFRazorfen Kraul hat jetzt Bilder.|r Ein Banner oben auf der Seite und ein Bild für jeden der sechs Bosse.",
        },
    },
    {
        version = "6.29.4.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFFünf weitere Dungeons mit Bildern.|r Blackfathom Deeps, Das Verlies, City of Dalaran, Scharlachrotes Kloster (Friedhof) und Gnomeregan haben jetzt ein Banner und Bilder ihrer Bosse.",
        },
    },
    {
        version = "6.29.3.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFExcavation Site hat jetzt Bilder.|r Ein Banner oben auf der Seite und ein eigenes Bild für jeden der drei Bosse.",
        },
    },
    {
        version = "6.29.2.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFRechtsklick auf einen Namen im Messenger.|r Er öffnet dasselbe Menü wie im Chat – einladen, anflüstern, als Freund hinzufügen, melden. Das geht auf dem Namen im Verlauf und auf dem Gespräch in der Liste links.",
        },
    },
    {
        version = "6.29.1.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFF„Auf der Karte zeigen“ zeigt den Abgabeort.|r Die Startseite öffnet die Weltkarte jetzt dort, wo die fertige Quest abgegeben wird, mit Marke – und der Codex geht dafür zu, statt die Karte zu verdecken.",
        },
    },
    {
        version = "6.29.0.1",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFGlitzern im Willkommens-Assistenten.|r Im Schritt „Welt und Karte“ lässt es sich gleich beim ersten Einloggen wählen. Dafür stehen „Ganze Karte“ und „Stufen und Sammelberufe“ dort jetzt in einer Zeile.",
        },
    },
    {
        version = "6.29.0.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFGlitzern.|r Neue Komfortseite: Questgegenstände glitzern immer – auch nach einem Wechsel der Grafikstufe –, und über dem nächsten Kraut oder der nächsten Erzader funkelt es golden (grau, wenn du es noch nicht sammeln kannst). Beides einzeln einschaltbar.",
        },
    },
    {
        version = "6.28.1.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFLehrer auf neuem Stand.|r Was der Lehrer lehrt und kostet, ist neu abgeglichen – Tigerfuror und andere Zauber, die es beim Lehrer nicht mehr gibt, stehen nicht mehr in „Als Nächstes“, und viele Preise stimmen jetzt.",
            "|cff7C6CFF„Abgabebereit“ zählt nur fertige Quests.|r Die Startseite meldete Quests als abgabebereit, die es nicht waren. Jetzt zählt eine Quest erst, wenn alle Ziele erfüllt sind.",
            "|cff7C6CFFCity of Dalaran mit acht Bossen.|r Arcanic Enigma statt Mana Elemental, Mana Wraith ist kein Boss mehr – dazu Beute für die Bosse von Dalaran und neue Daten zu Quests, Rezepten und seltenen Gegnern.",
        },
    },
    {
        version = "6.28.0.1",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFExport und Import liegen vorn.|r Das Fenster mit dem Text erscheint jetzt über den Einstellungen statt dahinter – das gilt auch für die Berichte aus /wcui prüfen.",
        },
    },
    {
        version = "6.28.0.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFProfil exportieren und importieren.|r Unter Allgemein → Profile → „Sichern und teilen“ wird dein Profil zu einem Text: alle Einstellungen, die Plätze der Rahmen und das Layout „WeintCodex“. Zum Sichern ablegen oder mit anderen teilen – eingefügt ersetzt er das gewählte Profil nach Rückfrage.",
        },
    },
    {
        version = "6.27.4.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFAuktionspreise mit Münzen.|r Im Tooltip stehen Gold, Silber und Kupfer jetzt als Münzen wie beim Verkaufspreis – keine G, S, K mehr.",
            "|cff7C6CFFWeniger Text im Tooltip.|r Keine Stückzahl mehr; eine Zeile zum Alter nur, wenn der Preis nicht von heute ist.",
        },
    },
    {
        version = "6.27.3.0",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFFErinnerungen in Größe und Deckkraft einstellbar.|r Unter Erinnerungen → Anzeige → Aussehen: „Größe der Erinnerungen“ (50–250 %) und „Deckkraft“ für Erinnerungen, Buffs/Procs und Abklingzeiten.",
            "|cff7C6CFFRuhe in Stadt und Gasthaus.|r Mit „An ruhigen Orten ausblenden“ zeigen die Erinnerungen dort nichts – kein Hinweis, kein Symbol.",
        },
    },
    {
        version = "6.27.2.1",
        date    = "11.10.2026",
        notes   = {
            "|cff7C6CFF„Raus da“ schweigt bei eigenen Zaubern.|r Wer mit Lebenslinie seinen Dämon heilt (oder einen anderen Zauber wirkt, der eigenes Leben kostet), bekommt außerhalb des Kampfes keinen Dauerton mehr.",
            "|cff7C6CFFWasserschild zählt.|r Die Erinnerung des Schamanen nimmt Blitzschlagschild oder Wasserschild – egal welches du trägst.",
            "|cff7C6CFFTotems per Rechtsklick entfernen – zweiter Anlauf.|r Die Totemleiste unter dem Spielerrahmen entsteht jetzt zuverlässig und reagiert auf den Rechtsklick. /wcui prüfen zeigt unter „Totems“, ob sie gebaut ist.",
        },
    },
    {
        version = "6.27.2.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFGruppe und Schlachtzug waagerecht oder senkrecht.|r Unter Gruppenrahmen → Gruppe „Nebeneinander“ und → Schlachtzug „Gruppen nebeneinander“. Gilt jetzt auch für die Rahmen des Spiels, nicht nur für die eigenen Kacheln.",
        },
    },
    {
        version = "6.27.1.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDie Bedrohungsleiste in vier Farben.|r Grau: hervorragend. Grün: geht noch. Gelb: Achtung, kurz vor der Aggro. Rot: du hast sie. Ab wann grün und gelb gelten, stellst du bei den Plaketten ein.",
        },
    },
    {
        version = "6.27.0.7",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDas Flüstern-Symbol sitzt an der Minikarte.|r Unten rechts in der Karte statt irgendwo am Bildschirmrand. Ziehen verschiebt es wie bisher – dein neuer Platz bleibt.",
        },
    },
    {
        version = "6.27.0.6",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFTotems am Spielerrahmen.|r Als Schamane stehen deine gestellten Totems mit Restzeit unter dem Rahmen – Rechtsklick entfernt eins, wie im Spiel.",
            "|cff7C6CFFGrößere Debuffs auf den Plaketten.|r Gifte, Blutungen und Co. sind ab Werk deutlich größer und lassen sich bis zur zweieinhalbfachen Größe einstellen.",
        },
    },
    {
        version = "6.27.0.5",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDer Waffenbuff des Schamanen wird erkannt.|r Ist Felsbeißer oder Flammenzunge auf der Waffe, bleibt die Erinnerung still. Falls nicht: /wcui prüfen zeigt unter „Waffe“, was das Spiel meldet.",
        },
    },
    {
        version = "6.27.0.4",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFBelohnungen im Gespräch mit Vergleich.|r Fährst du über einen Gegenstand zur Wahl, steht wieder dein angelegter daneben – wie im Spiel.",
            "|cff7C6CFFSchamanen werden an ihren Waffenbuff erinnert.|r Statt „ohne Verzauberung“ steht da „Waffe der Flammenzunge oder Waffe des Felsbeißers fehlt“ – nur, was du gelernt hast.",
        },
    },
    {
        version = "6.27.0.3",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFRechtsklick auf die Minikarte ohne Ping.|r Er öffnet nur noch die Weltkarte – der Linksklick pingt wie gewohnt.",
        },
    },
    {
        version = "6.27.0.2",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDie Erinnerung ans Essen schreibt dir nichts mehr vor.|r Sie sagt nur noch „Nicht satt – Essen mit Erfahrungsbuff in der Tasche“ und wie viele Sorten du dabeihast – welches du isst, entscheidest du.",
            "|cff7C6CFFJeder Erfahrungsbuff zählt.|r Ob Fleisch, Suppe oder etwas anderes: gibt ein Buff auf dir laut seiner Beschreibung Erfahrung, bleibt die Erinnerung still.",
        },
    },
    {
        version = "6.27.0.1",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDie Erinnerung ans Essen kennt „Satt“.|r So heißt der Essensbuff auf Forever – ist er auf dir, bleibt die Erinnerung still.",
        },
    },
    {
        version = "6.27.0.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFF„Raus da“ lässt dich beim Leveln in Ruhe.|r Neue Unterpunkte: im Kampf, außerhalb des Kampfes, wo (überall, in Gruppe, in Dungeons) – und von Haus aus kein Ton mehr, solange Gift, Krankheit oder Fluch auf dir liegt. Aus einem Dot kann man nicht herausgehen.",
            "|cff7C6CFFSeltene Gegner per Klick ins Ziel.|r Ein Klick auf den Hinweis nimmt ihn ins Ziel und setzt auf Wunsch gleich einen Totenkopf. Ganz von selbst lässt das Spiel Addons kein Ziel wählen.",
            "|cff7C6CFFElite und Seltene auf einen Blick.|r Ziel- und Fokusrahmen tragen ein Schild „Elite“, „Selten“, „Seltene Elite“ oder „Boss“, der Rand in derselben Farbe.",
            "|cff7C6CFFErinnerung ans Essen.|r Liegt Essen mit „Wohlgenährt“ oder Erfahrungsbuff in der Tasche und der Buff fehlt, erinnern die Erinnerungen daran – Erfahrungsessen nur beim Leveln. Auf Wunsch auch Elixiere, Fläschchen und Rollen.",
            "|cff7C6CFFRechtsklick auf die Minikarte öffnet die Weltkarte.|r Abschaltbar unter Komfort → Karte.",
        },
    },
    {
        version = "6.26.20.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDas Anfangsvideo läuft wieder.|r „Filmsequenzen überspringen“ lässt das Video eines neuen Charakters (Stufe 1) immer laufen und überspringt erst danach.",
        },
    },
    {
        version = "6.26.19.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFTaschen einzeln anzeigen.|r Unter Taschen → „Taschen einzeln“: jede Tasche bleibt im selben Fenster, aber als eigener Block mit Namen und „frei von Plätzen“ – Köcher, Munitions- und Seelentaschen auf einen Blick. Ist eine Tasche voll, steht die Zeile in Warnfarbe.",
        },
    },
    {
        version = "6.26.18.1",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDein eigenes Layout bleibt aktiv.|r WeintCodex schaltet das Layout im Bearbeitungsmodus höchstens einmal je Charakter um. Wählst du danach ein eigenes, bleibt es – auch nach einem Charakterwechsel oder Neustart.",
        },
    },
    {
        version = "6.26.18.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFKein Einrichten-Fenster mehr bei jedem Einloggen.|r Gibt es das Layout „WeintCodex“ schon, schaltet WeintCodex es beim Charakter still aktiv – ohne es neu zu bauen, deine Änderungen darin bleiben. Gefragt wird höchstens einmal je Charakter, auch nach „Später“; danach geht es nur noch über /wcui einrichten.",
            "|cff7C6CFFEinrichten in zwei Schritten.|r Das Fenster sagt in drei Sätzen, was passiert: „Einrichten“, dann „Jetzt neu laden“.",
            "|cff7C6CFFWeintCodex prüft danach selbst.|r Nach dem Neuladen siehst du, ob alles steht – und wenn nicht, was zu tun ist, mit dem passenden Knopf („Noch einmal einrichten“ oder „Gestaltungsmodus“).",
        },
    },
    {
        version = "6.26.17.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFJeder Charakter bekommt die fertige Anordnung.|r Wählst du im Willkommen die Oberfläche, richtet WeintCodex das Layout jetzt auch dann ein, wenn ein anderer Charakter es schon angelegt hat – vorher blieb ein neuer Charakter auf der Vorlage des Spiels, und die Rahmen lagen übereinander.",
        },
    },
    {
        version = "6.26.16.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFRechtsklick öffnet die Einstellungen.|r Im Gestaltungsmodus führt ein Rechtsklick auf einen Rahmen direkt zu seiner Einstellungsseite. Zurück an den Standardplatz geht jetzt mit Umschalt+Rechtsklick.",
        },
    },
    {
        version = "6.26.15.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFKoordinaten im Gestaltungsmodus.|r Unter der Leiste stehen X und Y des gewählten Rahmens – sie laufen beim Ziehen mit, und du kannst sie eintippen (Enter übernimmt).",
            "|cff7C6CFFRahmen rasten aneinander ein.|r Schiebst du einen Rahmen nah an einen anderen oder an den Bildschirmrand, springt er bündig oder mit kleinem Abstand daneben. „Einrasten“ in der Leiste schaltet das ab.",
        },
    },
    {
        version = "6.26.14.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFGleiches Bild auf 1080p, 1440p und 4K.|r Die Einrichtung der Oberfläche stellt jetzt auch die UI-Skalierung ein, damit alles dort steht, wofür es entworfen ist. Schaltest du die Oberfläche aus, gilt wieder deine Skalierung.",
            "|cff7C6CFFSchon eingerichtet und etwas steht schief?|r Einmal /wcui einrichten, dann neu laden. „/wcui einrichten prüfen“ nennt Bildschirm und Größe der Oberfläche.",
        },
    },
    {
        version = "6.26.13.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFErinnerungen kennen jetzt die Buffs deiner Klasse.|r Magier: Arkane Intelligenz und Rüstung. Priester: Seelenstärke und Inneres Feuer. Druide: Mal der Wildnis. Paladin: Segen und Aura. Hexenmeister: Dämonenhaut/-rüstung. Jäger: Aspekt. Schamane: Blitzschlagschild. Erinnert wird nur an Gelerntes.",
            "|cff7C6CFFSchon eigene Regeln angelegt?|r Dann holt „Für meine Klasse“ unter Erinnerungen die neuen Vorschläge dazu – ohne deine Regeln anzufassen.",
        },
    },
    {
        version = "6.26.12.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFAuktionspreise teilen von Haus aus.|r Mit Auktionspreisen an sind jetzt auch „Mit der Gilde teilen“ und „Preise von anderen Auktionshaus-Addons übernehmen“ an. Beides lässt sich im Komfort unter Auktion abschalten; eigene Einstellungen bleiben.",
        },
    },
    {
        version = "6.26.11.1",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFZurück aus den Optionen des Spiels.|r Schließt du die Optionen nach „Leiste hinzufügen“, öffnen sich die Einstellungen der Oberfläche wieder.",
        },
    },
    {
        version = "6.26.11.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFLeisten hinzufügen mit einem Klick.|r Unter Aktionsleisten → Leisten führt ein Knopf direkt in die Optionen des Spiels zu den Aktionsleisten; schließt du sie, bist du wieder in den Einstellungen der Oberfläche.",
        },
    },
    {
        version = "6.26.10.1",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFLeertaste zeigt den ganzen Text.|r Drückst du beim Questgeber die Leertaste, während der Text noch einläuft, steht er sofort vollständig da, statt stehen zu bleiben.",
        },
    },
    {
        version = "6.26.10.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFNeue Zauber beim Lehrer zeigen eine Zahl.|r Am Addon-Knopf neben der Minikarte und am Symbol von WeintCodex steht, wie viele Zauber du gerade lernen kannst.",
            "|cff7C6CFFDas Flüster-Symbol sitzt neben der Minikarte.|r Von Haus aus über dem Addon-Knopf; wer es verschoben hat, behält seinen Platz.",
            "|cff7C6CFFDie Abklingzeit-Einstellungen in Gold.|r Rahmen, Leder und Seitenreiter des Spiels sind weg, die Gruppen haben dunkle Kopfzeilen.",
        },
    },
    {
        version = "6.26.9.4",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDie Profilfrage kommt bei jedem neuen Charakter.|r Direkt nach dem Willkommen fragt WeintCodex, ob der Charakter ein eigenes Profil bekommt – auch ohne die Oberfläche. Wer nach dem Willkommen neu lädt, wird danach gefragt.",
        },
    },
    {
        version = "6.26.9.3",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFWeiche Übergänge beim Rubrikwechsel.|r Im Codex und im Menü der Oberfläche blendet jede neue Seite sanft ein, statt hart umzuspringen.",
        },
    },
    {
        version = "6.26.9.2",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDas Menü der Oberfläche blendet jetzt auch weich ein.|r Bisher ging nur das Ausblenden.",
            "|cff7C6CFFNoch größerer Auftritt.|r Das Logo im Gestaltungsmodus ist größer und schwebt langsamer an seinen Platz.",
        },
    },
    {
        version = "6.26.9.1",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFGrößerer Auftritt.|r Das Logo beim Betreten des Gestaltungsmodus ist größer und schwebt gemächlicher an die Leiste.",
            "|cff7C6CFFCodex und Einstellungen blenden weich auf und zu.|r Jedes Öffnen blendet ein, Schließen über das Kreuz, den Befehl oder den Minikartenknopf blendet aus. Esc schließt weiter sofort.",
        },
    },
    {
        version = "6.26.9.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDer Gestaltungsmodus hat einen Auftritt.|r Das Einstellungsfenster blendet aus, das WCUI-Logo erscheint groß in der Mitte, schwebt nach oben an die Leiste und macht sich dort fest, während die Leiste einblendet. Bei „Fertig“ blendet sie wieder aus und das Fenster weich ein.",
        },
    },
    {
        version = "6.26.8.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFOberfläche je Charakter.|r Ob ein Charakter die WeintCodex-Oberfläche nutzt, entscheidest du jetzt für jeden einzeln – an auf dem einen heißt nicht an auf allen. Deine bisherigen Charaktere behalten, was sie hatten.",
            "|cff7C6CFFNeuer Charakter, neuer Willkommensgruß.|r Der Assistent kommt jetzt für jeden neuen Charakter, nicht nur einmal je Account – deine bisherigen Charaktere fragt er nicht noch einmal.",
        },
    },
    {
        version = "6.26.7.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFDer Willkommens-Assistent kennt jetzt alle Komfortfunktionen.|r Nach Themen – Alltag, Kampf und Gruppe, Welt und Karte, Handel und Gespräche – je ein Satz und ein Schalter. Mit der Oberfläche ist alles vorgewählt; ohne sie wählst du selbst. Wieder zeigen: /wcui willkommen.",
            "|cff7C6CFFNeues beim Lehrer nach dem Stufenaufstieg.|r Ein Fenster zeigt, welche Zauber du jetzt lernen kannst, was sie kosten und ob dein Gold reicht – ein Klick führt zur Seite „Lehrer“. Geht mit und ohne Oberfläche; abschalten unter Komfort → Anzeigen.",
            "|cff7C6CFFKomfort nach Themen geordnet.|r Die Seiten stehen in derselben Reihenfolge wie im Assistenten: Gespräche neben Flüstern, Karte neben Sammeln.",
        },
    },
    {
        version = "6.26.6.0",
        date    = "10.10.2026",
        notes   = {
            "|cff7C6CFFGebietsinfo auf der Karte eingeklappt.|r Unten links steht nur noch eine Zeile mit Name und Stufe – Angeln, Kräuter und Erze erst mit der Maus darauf. So deckt sie keine Quest mehr zu. Auf dem Kontinent bleibt die ganze Tafel für die Zone unter der Maus.",
        },
    },
    {
        version = "6.26.5.0",
        date    = "09.10.2026",
        notes   = {
            "|cff7C6CFFAcht neue Schriften.|r Unter Allgemein → Schrift und Balken: Barlow, Roboto, Fira, Oswald, Rajdhani, Exo 2 und Inter, dazu Arial Narrow aus dem Spiel – für Plaketten, Rahmen und Hinweise.",
            "|cff7C6CFFStufen und Sammelberufe auf der Karte.|r Unten links steht, für welche Stufen ein Gebiet ist, ab welcher Fertigkeit man dort angeln kann und welche Kräuter und Erze es gibt – auf dem Kontinent für die Zone unter der Maus. Stand aus Classic. Abschalten unter Komfort → Karte.",
            "|cff7C6CFFDezentere Kartensymbole.|r Geistheiler, Pfeile, Flugmeister und Reisen sind kleiner und leiser; unter der Maus wieder voll.",
            "|cff7C6CFFMessart der Schadensanzeige direkt wählen.|r Ein Klick auf den Titel öffnet die Liste aller Messarten; Rechtsklick oder Mausrad blättert weiter wie bisher.",
            "|cff7C6CFFKein harter Rand mehr auf der Karte.|r Mit „Ganze Karte“ stand am Rand mancher Zonen (Wald von Elwynn rechts) ein abgehacktes Stück – jetzt läuft auch das weich aus.",
            "|cff7C6CFFInfozeile unter dem Chat bleibt da.|r Nach dem Einloggen fehlte sie manchmal, bis man zweimal Enter drückte – jetzt kommt sie von selbst zurück.",
            "|cff7C6CFFZielrahmen nach dem Einloggen mit Namen.|r Beim ersten Einloggen blieben Name, Stufe und Leben am Ziel leer, bis man ein paar Mal das Ziel gewechselt hatte – jetzt sind sie gleich da.",
        },
    },
    {
        version = "6.26.4.0",
        date    = "09.10.2026",
        notes   = {
            "|cff7C6CFFRaus da außerhalb des Kampfes geduldiger.|r Zwei Treffer binnen 5 statt 3 Sekunden lösen den Ton aus – Lagerfeuer treffen seltener, als gedacht. /wcui prüfen nennt jetzt auch, welche Art Treffer kam und wie dicht sie aufeinander folgten.",
        },
    },
    {
        version = "6.26.3.0",
        date    = "09.10.2026",
        notes   = {
            "|cff7C6CFFKalender in Gold.|r Pergament und Holzrahmen sind weg: dunkle Tage mit goldener Kante, die Wochentage als goldene Kopfzeile, heute in Gold. Feiertage und Termine bleiben, wie sie sind.",
        },
    },
    {
        version = "6.26.2.0",
        date    = "09.10.2026",
        notes   = {
            "|cff7C6CFFGold-Tooltip erscheint.|r Die unsichtbare Eingabezeile des Chats lag über der Zeile darunter und fing die Maus ab – jetzt zeigt das Gold Einnahmen, Ausgaben und alle Charaktere.",
            "|cff7C6CFFKamera zurücksetzen, gründlicher.|r Der Knopf unter Komfort → Gespräche setzt jetzt auch Ansicht, Verfolgungsstil und „Charakter zentriert halten“ auf den Wert ab Werk.",
        },
    },
    {
        version = "6.26.1.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFDie Kamera folgt wieder.|r Nach Gesprächen blieben Testeinstellungen der Kamera stehen – dadurch folgte die Kamera beim Laufen nicht mehr wie eingestellt. Sie werden beim ersten Einloggen einmal auf den Wert ab Werk gesetzt und nach jedem Gespräch jetzt zuverlässig zurückgegeben. Unter Komfort → Gespräche gibt es dafür auch „Kamera zurücksetzen“.",
        },
    },
    {
        version = "6.26.0.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGold auf einen Blick.|r Mit der Maus über dein Gold in der Zeile unter dem Chat: Einnahmen, Ausgaben und Saldo seit dem Einloggen, darunter das Gold all deiner Charaktere auf diesem Realm samt Summe. Jeder Charakter wird beim nächsten Einloggen erfasst.",
        },
    },
    {
        version = "6.25.5.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFVermächtnis durchgehend im Codex-Stil.|r Fortschritt, Herausforderungen und Vermächtnisbaum ohne Leder und Metall: offene Karten und Zeilen dunkel, Erreichtes, die gewählte Zeile und die Leisten in Gold. Symbole, Krone und Haken bleiben, wie sie sind.",
        },
    },
    {
        version = "6.25.4.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFBerufsfenster wieder sauber.|r Über dem Rezeptsymbol lagen noch ein dunkles Fach und eine Farbfläche – jetzt weg.",
            "|cff7C6CFFFortschrittsanzeige im Gold der anderen Fenster.|r Das Leder dahinter und der Metallrahmen der Leiste sind weg, die Leiste füllt sich in Gold. Karten, Krone und Haken bleiben.",
        },
    },
    {
        version = "6.25.3.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFNach dem Spiel-Update aufgeräumt.|r Der helle Streifen oben im Charakterfenster ist weg, das Rezeptsymbol im Berufsfenster wieder sauber. Das neue Fenster „Fortschrittsanzeige“ (Vermächtnis) trägt jetzt das Gold der anderen Fenster.",
            "|cff7C6CFFRaus da außerhalb des Kampfes, zweiter Anlauf.|r Das Spiel verrät dein Leben nicht – WeintCodex hört jetzt darauf, ob du getroffen wirst. Zwei Treffer kurz hintereinander ohne Kampf, und der Ton kommt.",
        },
    },
    {
        version = "6.25.2.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFRaus da außerhalb des Kampfes wirkt jetzt.|r Im Lagerfeuer blieb es still – die Wache lief nach dem Einloggen gar nicht. Jetzt läuft sie von Anfang an.",
        },
    },
    {
        version = "6.25.1.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFRaus da: vier neue Warntöne.|r „Raus!“ (steigend, hart – der neue Standard), „Achtung“ (tiefes Brummen), „Fehler“ (fallend) und „Trillern“ – kurz, unverwechselbar, eigens gebaut.",
            "|cff7C6CFFRaus da auch außerhalb des Kampfes.|r Stehst du in einem Lagerfeuer, in Lava oder Ähnlichem, ohne zu kämpfen, kommt der Ton jetzt auch: sobald dein Leben zweimal kurz hintereinander sinkt. Ein einzelner Sturz löst nichts aus. Abstellbar auf der Seite „Raus da“.",
        },
    },
    {
        version = "6.25.0.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFTaschen als eigene Seite.|r Was deine Charaktere tragen, steht jetzt unter Leveln → Taschen direkt im Codex statt in einem Extrafenster: links deine Charaktere oder alle zusammen, oben die Suche – mit × zum Leeren, Esc leert auch – und die Filter Taschen, Bank, Angelegt, darunter alles als Symbole mit Anzahl. Rechts, ob die Bank bekannt ist, und die Schalter für Tooltip und andere Realms. Läuft immer, auch ohne Oberfläche. /wc taschen öffnet die Seite.",
            "|cff7C6CFFRaus da: fünf neue Alarme.|r Eigene, kurze und laute Warntöne – hoch, tief, dreifach, Hupe, Sirene; „Alarm hoch“ ist der neue Standard. Die Töne des Spiels bleiben zur Auswahl.",
            "|cff7C6CFFSammeln aus dem Aufspürmenü.|r Unten im Aufspürmenü an der Minikarte steht jetzt „WeintCodex – Kräuter + Erz im Wechsel“ zum An- und Ausschalten. Im Kampf wechselt die Suche nicht – das steht jetzt auch auf der Seite.",
            "|cff7C6CFFAddon-Knöpfe klappen zu.|r Ein Klick auf ein Addon schließt die gesammelten Knöpfe an der Minikarte wieder. Abstellbar unter Minikarte → Bedienung.",
        },
    },
    {
        version = "6.24.0.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFBestand aller Charaktere.|r Fährst du über einen Gegenstand, steht im Tooltip, welche deiner Charaktere ihn haben und wo – Taschen, Bank, angelegt – samt Summe. Dazu ein eigenes Fenster „Taschen aller Charaktere“ (/wcui taschen oder Komfort → Bestand): links deine Charaktere oder alle zusammen, oben Suche und Filter Taschen, Bank, Angelegt, rechts alles als Symbole mit Anzahl. Mit /wcui bestand <Name> suchst du auch im Chat. Jeder Charakter wird nach dem Einloggen erfasst, seine Bank beim nächsten Besuch. Unter Komfort → Bestand auch für andere Realms.",
            "|cff7C6CFFRaus da: mehr Töne.|r Neun statt drei Warntöne zur Auswahl, alle aus dem Spiel – von Bosswarnung bis Flüstern.",
        },
    },
    {
        version = "6.23.4.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGespräche: die Kamera schaut dein Gegenüber an.|r Sprichst du jemanden an, schwenkt die Kamera auf ihn – egal, wie du davor stehst. Der Text beginnt schon während der Fahrt und steht jetzt größer in einer Serifenschrift da, wie in einem Buch.",
        },
    },
    {
        version = "6.23.3.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGespräche: dein Blickwinkel.|r Stell die Kamera einmal so ein, wie sie im Gespräch stehen soll, und drück unter Komfort → Gespräche auf „Diesen Blick merken“. Ab dann gleitet sie bei jedem Gespräch in genau diesen Blick und danach zurück in deinen alten. Der Text wartet, bis sie angekommen ist.",
        },
    },
    {
        version = "6.23.2.3",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGespräche: kein Vorblitzen mehr.|r Sprachst du jemanden ein zweites Mal an, stand der Text kurz ganz da und lief dann neu ein. Jetzt bleibt er unsichtbar, bis die Kamera da ist, und erscheint Zeichen für Zeichen. Die Leertaste zeigt ihn sofort, auch während die Kamera noch fährt.",
        },
    },
    {
        version = "6.23.2.2",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGespräche: abgabebereit auf einen Blick.|r Quests, die du abgeben kannst, stehen golden mit grünem „Abgeben“ da, laufende grau mit „Läuft noch“, neue mit „Neu“. Die kurze Meldung des Spiels zur Testeinstellung beim ersten Gespräch schließt sich jetzt selbst und stört das Ausblenden nicht mehr. Die Kamera hält ab Werk 6 Meter Abstand.",
        },
    },
    {
        version = "6.23.2.1",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGespräche: der Text bleibt stehen.|r Nach dem Einlaufen verschwand der Text bis auf die ersten Worte – jetzt steht er ganz da. Beim Ausblenden verschwinden auch die Porträts der Rahmen und die Minikarte mit Spielerpfeil und Symbolen; nach dem Gespräch kommen sie zurück.",
        },
    },
    {
        version = "6.23.2.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGespräche zum Eintauchen.|r Sprichst du einen NPC an, blendet die Oberfläche langsam aus – nur das Gespräch bleibt, mit dem Bild des NPCs im goldenen Ring, Zierlinien und Antworten als Karten. Der Text läuft erst ein, wenn die Kamera angekommen ist, im Tempo, das du unter Komfort → Gespräche einstellst. Danach kommen Leisten und Rahmen sanft zurück; im Kampf oder bei einer Rückfrage des Spiels sofort.",
        },
    },
    {
        version = "6.23.1.1",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGespräche: nur noch ein Fenster.|r Beim Questgeber ging zusätzlich das Fenster des Spiels auf – jetzt nicht mehr. Das Gesprächsfenster steht ab Werk dort, wo sonst das Questfenster steht, und merkt sich, wohin du es ziehst. Die Kamera fährt sofort und langsamer heran, der NPC rückt nach rechts, weg vom Fenster.",
        },
    },
    {
        version = "6.23.1.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGespräche: die Kamera kommt näher.|r Sprichst du einen NPC an, fährt die Kamera heran und rückt ihn neben das Gesprächsfenster – nach dem Gespräch zurück auf deinen Abstand. Wechselst du nur vom Gespräch in den Questtext, bleibt sie nah; hast du selbst weiter herausgezoomt, bleibt es so. Abstand unter Komfort → Gespräche.",
        },
    },
    {
        version = "6.23.0.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGespräche im Codex-Stil.|r Unter Komfort → Gespräche: Gespräche mit NPCs und Questtexte erscheinen in einem ruhigen Fenster neben der Mitte. Zahlen 1–9 wählen eine Antwort oder Belohnung, die Leertaste nimmt an oder schließt ab, Esc beendet das Gespräch. Belohnungen, Gold und Erfahrung stehen auf einen Blick da, der Text läuft auf Wunsch Zeichen für Zeichen ein.",
        },
    },
    {
        version = "6.22.0.2",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFGeistheiler und Pfeile wieder überall sichtbar.|r Mitten in einem Gebiet lagen sie unter den Bildern der erkundeten Gegenden – mit der Maus fand man sie, sehen konnte man sie nicht. Jetzt liegen sie obenauf, auf jeder Karte; die Instanzeingänge auch.",
        },
    },
    {
        version = "6.22.0.1",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFKräuter und Erz im Wechsel ohne Fehlermeldung.|r Der Wechsel brach mit einer Lua-Fehlermeldung ab, sobald du nicht gerade gezaubert hast – also fast immer. Jetzt wechselt er wirklich.",
        },
    },
    {
        version = "6.22.0.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFKräuter und Erz zugleich suchen.|r Unter Komfort → Sammeln wechselt WeintCodex außerhalb des Kampfes zwischen Kräuter- und Mineraliensuche, ab Werk alle 2 Sekunden. Im Kampf und beim Zaubern macht es Pause. Lässt das Spiel den Wechsel nicht zu, schaltet er sich ab und sagt es dir.",
        },
    },
    {
        version = "6.21.2.0",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFKontinentkarte aufgeräumt.|r Auf Kalimdor und den Östlichen Königreichen im Ganzen stehen nur noch Schiffe, Zeppeline, Trams und Portale. Geistheiler, Pfeile und Flugmeister siehst du, sobald du in ein Gebiet hineingehst.",
        },
    },
    {
        version = "6.21.1.2",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFKontinentkarte: Symbole an der richtigen Stelle.|r Geistheiler, Pfeile, Flugmeister und Reisen standen auf Kalimdor und den Östlichen Königreichen zusammengedrängt am linken Rand. Jetzt stehen sie dort, wo sie hingehören.",
        },
    },
    {
        version = "6.21.1.1",
        date    = "08.10.2026",
        notes   = {
            "|cff7C6CFFKein Absturz mehr an der Karte.|r Mit vielen Kartensymbolen (Geistheiler, Flugmeister, Reisen auf der Kontinentkarte) stürzte das Spiel ab. Behoben.",
        },
    },
    {
        version = "6.21.1.0",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFNeu im Komfort: Raus da!|r Ein Warnton, sobald du in etwas stehst, das dir schadet und dem man ausweichen kann – nicht nur Feuer, alles am Boden, dazu Kegel und Wellen vor dem Gegner. Drei Töne zur Wahl, höchstens einer je Sekunde. Einschalten unter Komfort → Raus da.",
            "|cff7C6CFFDie ganze Welt auf der Karte.|r Neben Geistheilern und Übergängen zeigt die Karte auf Wunsch Flugmeister, Schiffe, Zeppeline, Trams und Portale – in allen Gebieten und jetzt auch auf der Kontinentkarte. Ab Werk nur deine Fraktion und die neutralen; einstellbar unter Komfort → Karte.",
            "|cff7C6CFFDeine eigene Farbe.|r Unter „Farbe der Oberfläche“ gibt es jetzt neben Klassenfarbe und Lila eine eigene Farbe zum Aussuchen. Sie gilt nach dem Neuladen.",
        },
    },
    {
        version = "6.21.0.1",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFGeistheiler und Pfeile auf der Karte besser zu sehen.|r Sie sind größer, in hellerem Grün und haben einen hellen Rand – auf dem Grün und Braun der Karte gingen sie vorher unter.",
        },
    },
    {
        version = "6.21.0.0",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFGeistheiler und Wege in andere Gebiete auf der Karte.|r Auf Wunsch zeigt die Weltkarte, wo Geistheiler stehen (grüner Punkt) und wo der Weg ins nächste Gebiet führt (grüner Pfeil – Maus darauf zeigt, wohin). Einschalten unter Komfort → Karte.",
            "|cff7C6CFFMehr vom Kopf im Balken.|r Der animierte Kopf im Lebensbalken ist ab Werk weiter herausgezoomt. Wie weit, stellst du unter Feinheiten mit „Kopf im Balken: Abstand“ ein.",
            "|cff7C6CFFErklärungen in den Einstellungen ganz lesbar.|r Die Sätze unter den Schaltern brachen nach einer Zeile mit „…“ ab. Jetzt stehen sie vollständig da.",
            "|cff7C6CFFKontakte: „Freundesliste“ nicht mehr durchgestrichen.|r Die Zierlinie lief mitten durch die Überschrift. Jetzt beginnt sie hinter dem Text.",
            "|cff7C6CFFHerkunft einfacher gesagt.|r Wo der Codex sagt, woher Quests, Rezepte, Lehrer, Eingänge oder seltene Gegner stammen, steht jetzt „Wissensstand aus der Beta“. Im Auktionshaus heißt der Schalter „Preise von anderen Auktionshaus-Addons, die wie WeintCodex arbeiten, übernehmen“.",
        },
    },
    {
        version = "6.20.0.0",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFNeu im Komfort: Instanzeingänge auf der Karte.|r Öffnest du die Weltkarte, steht an jedem Dungeoneingang, den der Codex kennt, ein Symbol – auch auf der Karte von Kalimdor und den Östlichen Königreichen. Maus darauf zeigt Dungeon und Stufe, ein Klick schlägt ihn im Codex auf. Einschalten unter Komfort → Karte.",
            "|cff7C6CFFDie ganze Karte auf einen Blick.|r Auf Wunsch zeigt die Weltkarte auch die Gebiete, in denen du noch nicht warst – abgedunkelt, damit du siehst, wo du noch hin musst. Passt eine Zone nicht zu dem, was du schon erkundet hast, bleibt sie, wie sie ist.",
            "|cff7C6CFFDer Kopf im Balken.|r Spieler- und Zielrahmen können das Porträt jetzt auch animiert im Lebensbalken zeigen – halb durchsichtig hinter Namen und Werten. Einstellen unter Einheitenrahmen → Porträt → „Im Balken (animiert)“, die Deckkraft unter Feinheiten.",
            "|cff7C6CFFDas neue Kontaktfenster im Codex-Stil.|r Das Spiel hat die Kontakte neu gebaut – jetzt sehen sie wieder aus wie die anderen Fenster: ruhiger Grund statt Metall, die Reiter rechts als Kacheln, der gewählte in Gold, Suche und Status flach. Ziehen kannst du es auch.",
            "|cff7C6CFFDie Marke aus dem Codex bleibt.|r „Eingang auf der Karte“ auf einer Dungeonseite setzt weiter die große Marke wie bisher.",
        },
    },
    {
        version = "6.19.1.3",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFFlüstern: kein „r“ mehr in der Chatzeile.|r Nach der Taste „Antworten“ stand der Buchstabe der Taste schon in der Zeile. Jetzt ist sie leer und bereit für deine Antwort.",
        },
    },
    {
        version = "6.19.1.2",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFFlüstern: die Taste „Antworten“ öffnet das Fenster.|r Drückst du R (oder deine Taste dafür), geht das Gespräch mit dem auf, der dir zuletzt geflüstert hat – auch im Kampf. Die Chatzeile zielt dabei auf ihn, auch wenn das Flüstern nicht im Chat stand.",
        },
    },
    {
        version = "6.19.1.1",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFFlüstern: die Zahl am Symbol.|r Ein Punkt in deiner Farbe zeigt, wie viele Nachrichten du noch nicht gelesen hast. Geht das Fenster von selbst auf, bleiben sie ungelesen, bis du mit der Maus darüberfährst, in die Antwortzeile klickst oder das Gespräch wählst.",
        },
    },
    {
        version = "6.19.1.0",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFFlüstern nur noch im Fenster.|r Was dir zugeflüstert wird, steht nicht mehr zusätzlich im Chat – nur im Messenger, mit eigenem Ton. Was das Spiel dem Fenster während einer Sperre nicht verrät, bleibt im Chat, damit nichts verloren geht. Antworte im Fenster: Die Taste R kennt nur, was im Chat stand.",
            "|cff7C6CFFIm Kampf klappt es ein.|r Das Fenster verschwindet, sobald der Kampf beginnt, und geht danach von selbst wieder auf – mit dem, was in der Zwischenzeit kam.",
            "|cff7C6CFF„/w Name“ öffnet das Gespräch.|r Ebenso ein Klick auf einen Namen im Chat. Geschrieben wird weiter in der Chatzeile.",
            "|cff7C6CFFNeues Symbol:|r Ein Klick öffnet die Gespräche jederzeit, die Zahl zeigt Ungelesenes. Fenster und Symbol lassen sich mit der Maus verschieben.",
        },
    },
    {
        version = "6.19.0.1",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFFlüstern: Text markieren und kopieren.|r Der Knopf „Markieren“ oben im Fenster zeigt das Gespräch als Text – mit der Maus markieren, Strg+C kopiert, Esc führt zurück.",
            "|cff7C6CFFKomfort: alle Reiter im Fenster.|r Mit „Flüstern“ lief die Reiterleiste über den Rand. Reicht eine Zeile nicht, bricht sie jetzt in eine zweite um.",
        },
    },
    {
        version = "6.19.0.0",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFNeu im Komfort: Flüstern wie im Messenger.|r Wird dir etwas zugeflüstert, geht ein Fenster auf – links deine Gespräche mit der Zahl ungelesener Nachrichten, rechts der Verlauf in der Klassenfarbe des anderen. Auch Battle.net-Freunde. Im Kampf geht es erst danach auf. Einschalten unter Komfort → Flüstern, jederzeit öffnen mit /wcui flüstern.",
            "|cff7C6CFFIm Chat bleibt alles, wie es ist.|r Jedes Flüstern steht weiter auch dort, und der Verlauf im Fenster gilt nur bis zum Ausloggen – nichts davon wird gespeichert.",
            "|cff7C6CFFAntworten:|r Ein Klick in die Antwortzeile öffnet die Chatzeile mit „/w Name“, Enter sendet. Wer es ausprobieren will: „Direkt aus dem Fenster senden“ – lässt das Spiel es nicht zu, schaltet es sich von selbst wieder ab.",
        },
    },
    {
        version = "6.18.0.2",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFF/wcui auktion zählt richtig.|r Was verworfen wird, weil es älter ist als dein eigener Scan, steht jetzt als Zahl der Nachrichten da – vorher hieß es „ganze Scans“, gezählt wurden aber einzelne Nachrichten.",
        },
    },
    {
        version = "6.18.0.1",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFKeine Fehlermeldungen mehr beim Übernehmen von Preisen anderer Auktions-Addons.|r Sobald Preise von anderen Spielern ankamen, meldete das Spiel laufend einen Fehler. Behoben – die Preise selbst kamen schon an und bleiben erhalten.",
        },
    },
    {
        version = "6.18.0.0",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFAuktionspreise von anderen Spielern.|r Du musst nicht mehr selbst scannen, um frische Preise zu haben: Wer in deiner Gilde mit WeintCodex gescannt hat, teilt seine Preise mit dir – und du deine mit ihm. Im Tooltip steht dann „von Spielern“. Einschalten unter Komfort → Auktionshaus → „Mit der Gilde teilen“.",
            "|cff7C6CFFPreise anderer Auktions-Addons übernehmen.|r Manche Auktions-Addons verschicken ihre Scans an alle Spieler deines Realms, die dasselbe Addon nutzen. WeintCodex kann mithören und diese Preise übernehmen – es schickt selbst nie etwas dorthin. Ebenfalls unter Komfort → Auktionshaus.",
            "|cff7C6CFFDein eigener Scan geht immer vor.|r Ein fremder Preis, der mehr als dreimal so hoch oder niedrig ist wie der bekannte, zählt erst, wenn ein zweiter Spieler ihn bestätigt.",
        },
    },
    {
        version = "6.17.0.0",
        date    = "07.10.2026",
        notes   = {
            "|cff7C6CFFNeu im Komfort: Auktionspreise im Tooltip.|r Oben am Auktionshaus liest der Knopf „Preise scannen“ alle Angebote. Danach steht in jedem Tooltip eines Gegenstands das günstigste Angebot je Stück – mit der Menge im Angebot und dem Tag, an dem du es gesehen hast; in den Taschen auch der Preis des ganzen Stapels. Einschalten unter Komfort → Auktionshaus.",
            "|cff7C6CFFAuch beim Stöbern.|r Was deine eigene Suche im Auktionshaus zeigt, wird nebenbei gemerkt – je Realm und Auktionshaus (Allianz, Horde, neutral), höchstens 30 Tage.",
            "|cff7C6CFF/wcui auktion|r zeigt, wann zuletzt gelesen wurde und auf welchem Weg.",
        },
    },
    {
        version = "6.16.0.0",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFNeu im Komfort: seltene Gegner melden.|r Taucht einer als Namensplakette, im Ziel, unter der Maus oder als Symbol auf der Minikarte auf, gibt es einen Ton, eine Zeile im Chat und oben einen Hinweis mit Stufe, Elite und wie lange er in Classic zum Wiederkommen brauchte. Derselbe meldet sich höchstens alle fünf Minuten. Einschalten unter Komfort → Seltene Gegner.",
            "|cff7C6CFF/wcui selten|r listet die seltenen Gegner deines Gebiets – mit dem Zeitpunkt, an dem du jeden zuletzt gesehen hast.",
        },
    },
    {
        version = "6.15.0.0",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFNeu beim Lehrer: Klassenquests.|r Ein zweiter Reiter zeigt die Quests nur für deine Klasse und dein Volk – vor allem die, die einen Zauber lehren, den kein Lehrer hat: Begleiter, Zähmen, Totems, Haltungen, Gestalten. Was du schon erledigt hast und was im Questlog steht, sagt dein Spiel; ein Klick setzt die Marke am Questgeber, wo er bekannt ist. Auch mit /wc klassenquests.",
            "|cff7C6CFFDer nächste Klassenlehrer.|r Neben den Klassenquests stehen die Lehrer deiner Klasse, der nächstgelegene oben, mit Marke auf der Karte.",
            "|cff7C6CFFDie Übersicht meldet Klassenquests.|r Ist eine Quest dran, die dir einen Zauber beibringt, steht sie als Schritt auf der Startseite.",
        },
    },
    {
        version = "6.14.0.2",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFWeniger Speicher.|r Questpfeil, Namensplaketten, Minikarte und die Koordinaten an der Weltkarte erzeugen beim Laufen nur noch einen Bruchteil des Abfalls, und Lehrerdaten anderer Klassen und die Classic-Beute der alten Dungeons werden erst geladen, wenn du sie aufschlägst. An dem, was du siehst, ändert sich nichts.",
            "|cff7C6CFF/wcui speicher sagt jetzt auch, was davon Abfall war:|r Nach der Messung räumt es einmal auf und nennt, wie viel WeintCodex wirklich belegt.",
            "|cff7C6CFFBerufe:|r Über den Lehrern heißt es jetzt „der nächstgelegene steht oben“.",
        },
    },
    {
        version = "6.14.0.1",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFDer nächste Berufslehrer steht oben.|r Unter allen, die deinen nächsten Rang lehren, kommt der zuerst, der dir am nächsten ist – nicht mehr der Fachmann am anderen Ende des Kontinents. Die Zeile nennt den Ort und bis wohin er lehrt, den Rang zeigt der Tooltip.",
            "|cff7C6CFFBerufe: ehrlichere Zahlen.|r Solange du dein Berufsfenster nicht geöffnet hast, heißt es „bis zu“ und „mindestens“ – und über den Rezepten steht, was die vier Zahlen bedeuten.",
        },
    },
    {
        version = "6.14.0.0",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFNeu: Berufe.|r Links deine Berufe mit Fertigkeit, in der Mitte die Rezepte: was du jetzt beim Lehrer oder als Rezept lernen kannst, was dir noch Punkte bringt (in den Farben des Berufsfensters), was bald kommt – und was neu oder geändert in Forever ist. Rechts die Lehrer deiner Fraktion, der deinen nächsten Rang lehrt zuerst, mit Marke auf der Karte. Öffne einmal dein Berufsfenster, dann weiß WeintCodex, was du schon kannst. Auch mit /wc berufe.",
            "|cff7C6CFFDungeons: viel mehr Quests.|r Blackrock-Tiefen, Düsterbruch, Schwarzfelsspitze, Uldaman, Stratholme, Scholomance und weitere haben jetzt ihre Quests – mit Geber, Abgabe, Belohnungen und welche Quest davor und danach kommt.",
            "|cff7C6CFFEingang auf der Karte.|r Für die meisten Dungeons setzt ein Knopf die Marke am Eingang, Stratholme hat zwei.",
            "|cff7C6CFFBeute auch in den alten Dungeons.|r Was die Bosse in Classic fallen ließen, steht jetzt dabei – als Classic-Liste gekennzeichnet, denn Forever hat die Beute überarbeitet.",
            "|cff7C6CFFDie Übersicht kennt deine Berufe.|r Kannst du beim Berufslehrer etwas lernen, steht es als Schritt auf der Startseite.",
        },
    },
    {
        version = "6.13.5.0",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFDie Übersicht schlägt keine Dungeons der anderen Fraktion mehr vor.|r Wer in der Allianz spielt, bekommt Ragefire Chasm in Orgrimmar nicht mehr als „passt“, wer in der Horde spielt, Hall of Thanes und The Stockade nicht. Im Dungeonkompendium stehen weiter alle.",
        },
    },
    {
        version = "6.13.4.0",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFDein Weg zeigt wieder jeden Dungeon.|r Öffnen sich auf einer Stufe zwei Dungeons, stehen beide da – bisher war der zweite hinter „…“ verschwunden, etwa The Deadmines neben Wailing Caverns. Bei mehr als zweien steht „+N weitere“, alle Namen im Tooltip.",
        },
    },
    {
        version = "6.13.3.0",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFZweiter Versuch für die Laune deines Begleiters.|r WeintCodex fragt jetzt dort, wo Forever sie führt. Erscheint der Punkt am Begleiterrahmen weiterhin nicht, gibt das Spiel die Laune nur verschlüsselt heraus – /wcui prüfen zeigt dann, was genau es antwortet.",
        },
    },
    {
        version = "6.13.2.0",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFDie Erinnerungen zeigen nur noch die Regeln deiner Klasse.|r Die der anderen Charaktere stehen als eine Zeile darunter; „Alle zeigen“ holt sie zum Aufräumen dazu. Eine alte Regel „Begleiter fehlt“ gilt nur noch für Jäger und Hexenmeister.",
            "|cff7C6CFFDie Laune deines Begleiters lässt sich messen.|r Der Punkt am Begleiterrahmen bleibt aus, weil das Spiel die Laune nicht dort herausgibt, wo WeintCodex fragt. /wcui prüfen mit Begleiter zeigt jetzt, wo das Spiel sie führt – mit diesem Bericht kommt der Punkt.",
        },
    },
    {
        version = "6.13.1.0",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFDu siehst, wie glücklich dein Begleiter ist.|r Am Begleiterrahmen steht links ein Punkt: grün für glücklich, gelb für zufrieden, rot für unglücklich – im Tooltip als Wort.",
            "|cff7C6CFFNeue Erinnerung: Begleiter nicht glücklich.|r Unter Erinnerungen → Regeln wählst du, ob sie schon bei „zufrieden“ kommt oder erst bei „unglücklich“. Jäger bekommen sie als Vorschlag; wer schon eigene Regeln hat, ergänzt sie mit „Für meine Klasse“.",
        },
    },
    {
        version = "6.13.0.0",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFDie Navigation ist neu geordnet.|r Vier Gruppen, je eine Frage: Leveln (Übersicht, Charakter, Lehrer, Dungeons), Gruppe (Gruppencheck, Schlachtzüge, Anmeldung, Kalender), Gilde (Materialien) und System (Companion, Einstellungen). Es fehlt nichts – nur der Platz hat sich geändert.",
            "|cff7C6CFFImport steht jetzt unter Companion.|r Dort gibt es zwei Reiter: Synchronisierung und Import. /wc import führt weiter direkt dorthin.",
            "|cff7C6CFFDie Suche findet die Übersicht wieder.|r Der Treffer „Übersicht“ tat bisher nichts.",
        },
    },
    {
        version = "6.12.0.1",
        date    = "06.10.2026",
        notes   = {
            "|cff7C6CFFWeintCodex fragt nach deinem Profil.|r Loggst du mit einem Charakter ein, der noch kein eigenes Profil hat, fragt WeintCodex einmal: eigenes Profil anlegen, ein vorhandenes wählen oder „Standard“ behalten. Mit dem Kreuz oder Esc kommt die Frage beim nächsten Einloggen wieder.",
        },
    },
    {
        version = "6.12.0.0",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFProfile für deine Charaktere.|r Jeder Charakter kann seine eigene Oberfläche haben – Einstellungen und Plätze der Rahmen. Unter /wcui → Allgemein → Profile (oder /wcui profil) legst du ein Profil als Kopie an, gibst ihm einen Namen, wählst es für einen Charakter, übernimmst Einstellungen aus einem anderen oder setzt es zurück. Mehrere Charaktere können ein Profil teilen.",
            "|cff7C6CFFNichts geht verloren.|r Alles, was du bisher eingestellt hast, steht jetzt im Profil „Standard“ – damit starten auch neue Charaktere. Ein Wechsel gilt nach dem Neuladen.",
        },
    },
    {
        version = "6.11.0.4",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFKeine Schrift mehr übereinander.|r Auf den Karten unter „Außerdem“ lief eine lange Zeile – etwa die Namen der Waffen – unter „es fehlen …“ durch. Jetzt endet sie davor.",
        },
    },
    {
        version = "6.11.0.3",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFDie Übersicht nennt deine Zauber.|r Kannst du beim Lehrer etwas lernen, stehen die Zauber mit Symbol und Rang gleich unter „Als Nächstes“ – ohne erst zum Lehrer zu wechseln. Fährst du mit der Maus darüber, zeigt das Spiel den Zauber. Bei den Waffen stehen die Namen ebenso da.",
            "|cff7C6CFFDein Weg verrät, was kommt.|r Fahr mit der Maus über eine Stufe in „Dein Weg“, und du siehst, welche Zauber sie bringt und welcher Dungeon sich öffnet – auch die Namen, die unten nicht ganz hinpassen.",
        },
    },
    {
        version = "6.11.0.2",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFDie Übersicht nach deinem Entwurf.|r Oben „Als Nächstes“ mit deiner Stufe, dem wichtigsten Schritt und deiner Erfahrung – schraffiert siehst du, wie weit dich die abgabebereiten Quests bringen. Darunter „Außerdem“ als eigene Karten mit Kosten in Münzen, und „Dein Weg“ zeigt die nächsten acht Stufen nebeneinander: neue Zauber, Dungeons, die sich öffnen.",
            "|cff7C6CFFQuests auf der Karte.|r Sind Quests abgabebereit, öffnet „Auf der Karte zeigen“ die Weltkarte.",
            "|cff7C6CFFKein seltsames Zeichen mehr in Überschriften.|r Ein „ß“ in einer Überschrift in Großbuchstaben stand als kleines Zeichen zwischen den Versalien – jetzt heißt es „AUSSERDEM“.",
        },
    },
    {
        version = "6.11.0.1",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFDie Übersicht ist aufgeräumt.|r Oben steht groß, was als Nächstes dran ist – mit deiner Stufe und wie weit es bis zur nächsten ist. Darunter links, was sonst noch ansteht, mit Symbol, und rechts dein Weg als Liste der nächsten Stufen.",
        },
    },
    {
        version = "6.11.0.0",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFDie Übersicht sagt dir, was als Nächstes dran ist.|r Statt Datum, Erfahrungsleiste und drei vollen Spalten stehen dort höchstens drei Schritte, das Wichtigste zuerst – Zauber beim Lehrer, Quests zur Abgabe, ein zerbrochener Gegenstand, ein Dungeon, für den du Quests hast. Ein Knopf bringt dich jeweils hin.",
            "|cff7C6CFFDein Weg.|r Darunter siehst du die nächsten Stufen, an denen etwas Neues kommt: neue Zauber beim Lehrer und Dungeons, die sich öffnen.",
            "|cff7C6CFFLeere Ausrüstungsplätze sind kein Mangel mehr.|r Mit Stufe 3 hat jeder noch keinen Helm und keinen Umhang – die Übersicht und der rote Punkt am Charakter melden nur noch zerbrochene Gegenstände. Reicht dein Gold für Zauber oder Waffen nicht, steht das dabei.",
        },
    },
    {
        version = "6.10.4.9",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFNichts Neues im Spiel.|r Diese Fassung hält nur fest, was in der letzten Testrunde geprüft wurde und was noch nicht.",
        },
    },
    {
        version = "6.10.4.8",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFDie Leiste beim Berufslehrer ist wieder blau.|r Dunkel war sie schlecht zu erkennen – jetzt trägt sie das Blau, das du von der Fertigkeit kennst, flach und ohne grauen Rahmen.",
        },
    },
    {
        version = "6.10.4.7",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFBerufslehrer ohne blauen Rest.|r Hinter der Leiste mit deinem Fertigkeitsstand lag noch eine blaue Fläche des Spiels; jetzt ist die Rinne dunkel wie bei den anderen Leisten.",
        },
    },
    {
        version = "6.10.4.6",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFSchadensanzeige in die Gilde ohne Fehlermeldung.|r Das Spiel lässt Addons nicht selbst in die Gilde schreiben – die Meldung brach mit einem Lua-Fehler ab. Für Gilde, Sagen und Flüstern legt die Sprechblase die Meldung jetzt als eine Zeile in die Eingabezeile des Chats; mit Enter schickst du sie ab. In die Gruppe meldet sie weiter direkt.",
            "|cff7C6CFFBerufslehrer in Gold.|r Die Leiste mit deinem Fertigkeitsstand oben im Fenster ist flach und golden statt blau mit grauem Rahmen.",
        },
    },
    {
        version = "6.10.4.5",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFDer Reiter „Info“ der Gilde ohne Pergament.|r Nachricht des Tages, Gildeninformation und Gildenneuigkeiten stehen jetzt auf ruhigen dunklen Flächen statt auf braunem Pergament mit grauen Rändern und Holzleiste.",
        },
    },
    {
        version = "6.10.4.4",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFGildenmitglieder ohne hellen Rand.|r In der großen Mitgliederansicht saß um die Liste und die Spaltenköpfe noch ein grauer Rahmen, hinter den Köpfen Marmor – beides ist weg.",
        },
    },
    {
        version = "6.10.4.3",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFDie Linie hinter den Überschriften, zweiter Anlauf.|r Im Zauberbuch und an den Talentbäumen lag die feine Linie genau zwischen zwei Bildpunkten und wurde deshalb nicht gezeichnet. Jetzt liegt sie auf ganzen Bildpunkten.",
            "|cff7C6CFFGildenbank ohne Wappen.|r Das Wappen ragte allein über den oberen Rand des Fensters; jetzt beginnt die Gildenbank so ruhig wie die anderen Fenster.",
            "|cff7C6CFFDie Mitgliederliste der Gilde passt dazu.|r Grauer Rand, Leder hinter dem Bildlauf und die grauen Bänder hinter jedem Namen sind weg – die Liste steht auf derselben Fläche wie Chat und Communitys, ohne dunkler zu werden. Rang, Status und Namensfarben bleiben.",
        },
    },
    {
        version = "6.10.4.2",
        date    = "05.10.2026",
        notes   = {
            "|cff7C6CFFDie Linie hinter den Überschriften ist jetzt einen Bildpunkt hoch.|r Im Zauberbuch („Allgemein“) und an den Namen der Talentbäume stand bisher nur die Raute. Die feine Linie dahinter war vermutlich schmaler als ein Bildpunkt und verschwand. Fehlt sie noch, sagt /wcui fenster jetzt, wie hoch sie ist.",
            "|cff7C6CFFDer Reiter der Sammlung ist flach.|r „Gegenstände“ unter den Vorlagen trug noch das Gold des Spiels; jetzt sieht er aus wie die Reiter in Händler, Post und Kontakten, der gewählte mit goldenem Rand.",
            "|cff7C6CFFKein dunkles Rechteck mehr neben der Post.|r Die Fläche hinter dem Posteingang ragte rechts und unten über das Fenster hinaus; jetzt endet sie am Rand.",
            "|cff7C6CFFGildenbank und Gildenchat ohne Reste des Spiels.|r Die Reiter der Gildenbank sind flach, der Betrag steht ohne Goldrahmen, die goldenen Flügel am Wappen sind weg – das Wappen selbst bleibt. Die Eingabezeile im Gildenchat ist eine flache Leiste statt des hellen runden Rahmens.",
        },
    },
    {
        version = "6.10.4.1",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFGegner per Mouseover markieren.|r In Dungeons und Schlachtzügen: Maus über einen Gegner, mittlere Maustaste – er bekommt die nächste freie Markierung, Totenkopf zuerst, und niemand wird doppelt markiert. Taste, Orte und Markierungen stellst du unter /wcui → Komfort → Automark ein. Nur außerhalb des Kampfes, und nur mit Tastendruck: von sich aus lässt das Spiel Addons nicht markieren.",
            "|cff7C6CFFGeschlossene Fenster kommen an ihren Platz zurück.|r Ein verschobenes Fenster bleibt dort, solange es offen ist; nach dem Schließen öffnet es wieder an seinem gewohnten Platz.",
        },
    },
    {
        version = "6.10.4.0",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFFenster lassen sich verschieben.|r Charakter, Zauberbuch, Bank, Post, Händler, Karte, Berufe und viele mehr: an einer freien Stelle (Titel, Rand) mit der linken Maustaste ziehen. Der Platz bleibt gemerkt und gilt beim nächsten Öffnen wieder. Umschalt + Rechtsklick auf ein Fenster setzt es an seinen alten Platz zurück, /wcui fenster zurück alle.",
        },
    },
    {
        version = "6.10.3.4",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFDie Bedrohungsleiste lässt sich einstellen.|r Unter Namensplaketten → Bedrohung & Farben hat die Leiste jetzt einen eigenen Abschnitt: ab wie viel Prozent sie warnt, ob sie auch allein erscheint, ob sie dir als Tank den Nächsten oder deine eigene Bedrohung zeigt – und alle Farben, auch das Grau für „weit weg“. Die Vorschau oben zeigt sofort, was sich ändert.",
        },
    },
    {
        version = "6.10.3.3",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFAggro auf einen Blick an der Farbe.|r Die Namensplaketten färben sich jetzt ab Werk nach der Bedrohung: rot, wenn du die Aggro hast, orange, wenn du kurz davor bist – als Tank grün, solange du sicher hältst, und orange, wenn der Nächste nah dran ist. Leiste, Prozentzahl und Lebensbalken zeigen dieselbe Farbe. Allein ohne Begleiter bleibt alles in seiner gewohnten Farbe. Abschaltbar unter Namensplaketten → Bedrohung & Farben.",
        },
    },
    {
        version = "6.10.3.2",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFDie Bedrohungsleiste unter den Namensplaketten sagt jetzt etwas.|r Als Tank zeigt sie, wie nah der Nächste an der Aggro ist – grün mit Abstand, orange, wenn es eng wird – statt immer voll grün. Allein ohne Begleiter fällt sie weg: dann hast du die Aggro ohnehin immer, und jeder Gegner trug eine volle rote Leiste. Dazu ein feiner Rand wie am Leben darüber.",
        },
    },
    {
        version = "6.10.3.1",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFWürfeln um Beute im neuen Stil.|r Das kleine Fenster für Bedarf, Gier und Passen steht jetzt auf einer ruhigen Fläche statt auf dem dunklen Toast: das Symbol mit einem feinen Rand in der Farbe seiner Qualität, die verbleibende Zeit als schlichter Balken in Gold. Die Knöpfe bleiben, wie sie sind.",
        },
    },
    {
        version = "6.10.3.0",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFDungeons mit dem Spiel abgleichen.|r /wc abgleich liest, was das Spiel selbst über Dungeons und Schlachtzüge weiß – Namen, Stufen, Bosse und ihre Reihenfolge – und stellt es neben das, was der Codex sagt. Ergebnis zum Kopieren; am Codex ändert der Befehl nichts.",
        },
    },
    {
        version = "6.10.2.1",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFGenauere Selbstprüfung.|r /wcui prüfen meldet Fenster, die das Spiel erst beim ersten Öffnen lädt, nicht mehr als fehlend, und in einer Gruppe prüft sie auch die Bedrohung eines Mitspielers – einmal im Kampf in einer Gruppe ausführen hilft.",
        },
    },
    {
        version = "6.10.2.0",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFSelbstprüfung.|r /wcui prüfen (oder der Knopf unter Einstellungen → Tooltip & Fenster) fragt das Spiel, was nur es beantworten kann – etwa ob die Bedrohung lesbar ist und welche Messarten es gibt – und zeigt das Ergebnis zum Kopieren. Geändert wird nichts.",
            "|cff7C6CFFBerichte zum Kopieren.|r /wcui fenster schreibt nicht mehr in den Chat, sondern in ein Fenster: alles markiert, Strg+C, fertig – ohne Bildschirmfoto und ohne abgeschnittene Zeilen. Jedes Bild steht dort mit allen Stellen, an denen es vorkommt.",
        },
    },
    {
        version = "6.10.1.0",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFLehrer im neuen Aussehen.|r Das Fenster beim Lehrer ohne Pergament und rotbraune Zeilen – die gewählte Zeile bleibt in Gold markiert, dein Gold steht wie gewohnt unten links.",
            "|cff7C6CFFKontakte im neuen Aussehen.|r Freundesliste, BattleTag und Status in Gold wie Post und Bank – ohne Metallrahmen und rote Knöpfe. Wer online ist und wer nicht, siehst du weiter an der Farbe der Zeile.",
            "|cff7C6CFFAufgeräumte Einstellungen in allen großen Bereichen.|r Auch Gruppenrahmen, Aktionsleisten, Questpfeil, Minikarte, Chat und die Seiten der einzelnen Einheitenrahmen zeigen zuerst das Wichtige; Randfarben, Schriftgrößen und Kleinigkeiten liegen unter „Erweitert“. Die Suche findet alles weiter.",
            "|cff7C6CFFDeine Plaketten-Bewegung bleibt.|r Wer sich vorher einzelne Bewegungen ab- und andere angeschaltet hatte, behält genau diese Wahl – sie steht jetzt unter „Bewegung: Eigene“.",
        },
    },
    {
        version = "6.10.0.0",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFEinstellungen suchen.|r Oben rechts im Einstellungsfenster: ein Wort tippen, auf den Treffer klicken – die richtige Seite öffnet sich.",
            "|cff7C6CFFWeniger Schalter auf einen Blick.|r Feineinstellungen wie einzelne Farben, Schriftgrößen und Textplätze liegen unter „Erweitert“ und sind zugeklappt. Ein Klick blendet sie auf allen Seiten ein; was du dort eingestellt hast, gilt weiter.",
            "|cff7C6CFFRuhigere Namensplaketten.|r Neue Wahl „Bewegung“: Ruhig (Standard), Lebendig oder Eigene. Ruhig: Das Ziel leuchtet, aber nichts atmet, glänzt oder blitzt mehr. Wer es lebendig mag, stellt es um.",
            "|cff7C6CFFSchadensanzeige ohne Überlappen.|r Titel, Zeitraum und Knöpfe teilen sich die Kopfzeile, Name und Zahl die Zeile – nichts liegt mehr übereinander. Das Fenster ist dafür mindestens 220 Punkte breit.",
        },
    },
    {
        version = "6.9.1.3",
        date    = "04.10.2026",
        notes   = {
            "|cff7C6CFFRuhe im Chat.|r Die Zeilen „WeintCompanion: … aktualisiert“ und „… zur Warteschlange hinzugefügt“ erscheinen nicht mehr – sie kamen bei jeder Fertigkeitsstufe und jedem Ausrüstungswechsel. Was für die Companion bereitliegt, steht weiter auf der Companion-Seite.",
        },
    },
    {
        version = "6.9.1.2",
        date    = "03.10.2026",
        notes   = {
            "|cff7C6CFFDie Post im neuen Stil.|r Posteingang und Post versenden ohne Metallrahmen, Pergament und Stein: ruhige Flächen, flache Plätze und Eingabefelder, Gold als Akzent wie bei Bank und Auktionshaus. Der Brief, den du schreibst, steht in heller Schrift.",
        },
    },
    {
        version = "6.9.1.1",
        date    = "03.10.2026",
        notes   = {
            "|cff7C6CFFDie Bank im neuen Stil.|r Kein Metallrahmen, kein Stein und kein Leder mehr: flache Plätze mit feinem Rand auf ruhiger Fläche, Gold als Akzent wie beim Händler und im Auktionshaus. Symbole, Qualitätsfarben und die Schlösser ungekaufter Taschenplätze bleiben.",
            "|cff7C6CFFGildenbank in Gold.|r Rahmen und Akzent wie die Bank. Die Plätze darin folgen, sobald sie vermessen sind.",
        },
    },
    {
        version = "6.9.1.0",
        date    = "02.10.2026",
        notes   = {
            "|cff7C6CFFMikromenü und Taschenleiste frei verschiebbar.|r Beide stehen jetzt im Gestaltungsmodus: ziehen, und sie bleiben dort – auch wenn das Spiel seine Leisten neu anordnet. Rechtsklick setzt sie zurück. Bisher sprangen sie immer wieder nach unten links bzw. rechts.",
        },
    },
    {
        version = "6.9.0.9",
        date    = "02.10.2026",
        notes   = {
            "|cff7C6CFFAufschlüsselung mit Platz für alles.|r Das Fenster, das sich mit einem Klick auf einen Namen in der Schadensanzeige öffnet, wird so breit, wie die Reiter der Messarten es brauchen – keiner läuft mehr rechts hinaus.",
        },
    },
    {
        version = "6.9.0.8",
        date    = "02.10.2026",
        notes   = {
            "|cff7C6CFFBedrohung in der Schadensanzeige.|r Neue Messart „Bedrohung“: alle aus deiner Gruppe auf der Bedrohungsliste deines Ziels, Tank zuerst. Ein voller Balken heißt: diese Person zieht die Aggro – die 110 % im Nahkampf und 130 % auf Distanz rechnet das Spiel schon ein.",
            "|cff7C6CFFBedrohung an den Namensplaketten.|r Unter dem Leben läuft eine dünne Leiste, die sich bis zur Aggro füllt – grau weit weg, orange kurz davor, rot mit Aggro, als Tank grün, solange du sie hältst. Liegt die Aggro nicht beim Tank, steht darunter, wer sie hat.",
            "|cff7C6CFFMehr Messarten.|r Schaden und Heilung pro Sekunde als eigene Ranglisten, Absorption, vermeidbarer Schaden und Schaden an Gegnern – sofern das Spiel sie misst.",
            "|cff7C6CFFIn den Chat melden.|r Die Sprechblase in der Kopfzeile schreibt die ersten Plätze in Gruppe, Schlachtzug, Gilde, Sagen oder als Flüstern an dein Ziel – nach dem Kampf, wenn die Zahlen offen sind.",
        },
    },
    {
        version = "6.9.0.7",
        date    = "02.10.2026",
        notes   = {
            "|cff7C6CFFZurück genau dorthin, wo du warst.|r Schließt du den Bearbeitungsmodus des Spiels, geht das Einstellungsfenster wieder auf – auf derselben Seite und an derselben Stelle. Bisher blieb es zu, weil das Spiel es beim Öffnen selbst geschlossen hatte.",
            "|cff7C6CFFLage und Größe ganz oben.|r Bei den Aktionsleisten steht der Knopf zum Bearbeitungsmodus des Spiels jetzt am Anfang der Seite statt ganz unten.",
            "|cff7C6CFFQueststatus im Dungeonkompendium.|r Jede Quest eines Dungeons zeigt, ob du sie schon hast, abgeben kannst, erledigt hast oder ob sie noch fehlt – mit farbigem Streifen und einer Summe über der Liste. Kein Vergleichen mit dem Questlog mehr.",
        },
    },
    {
        version = "6.9.0.6",
        date    = "02.10.2026",
        notes   = {
            "|cff7C6CFFBeute und Quests für sechs weitere Dungeons.|r Im Dungeonkompendium stehen jetzt auch für The Stockade, Gnomeregan, Razorfen Kraul, den Friedhof des Scharlachroten Klosters, die Excavation Site und die City of Dalaran die Beute je Boss und – wo bekannt – die Quests mit Questgebern auf der Weltkarte.",
            "|cff7C6CFFDalaran und die Excavation Site haben Bosse.|r Für Dalaran sind jetzt alle neun Kämpfe benannt, für die Excavation Site drei Bosse – beides aus Beta-Berichten, nicht von Blizzard bestätigt, und ohne Reihenfolge.",
            "|cff7C6CFFBeute unterwegs.|r In The Deadmines, Wailing Caverns, Shadowfang Keep und Blackfathom Deeps steht jetzt auch, was die Gegner zwischen den Bossen fallen lassen.",
        },
    },
    {
        version = "6.9.0.5",
        date    = "02.10.2026",
        notes   = {
            "|cff7C6CFFEin Knopf zum Bearbeitungsmodus des Spiels.|r Was WeintCodex nicht selbst verschiebt – Aktionsleisten, Minikarte, Buffs, Questliste, Abklingzeitmanager, Chat, die Gruppenrahmen des Spiels –, erreichst du jetzt mit einem Klick: oben im Gestaltungsmodus, unter „Allgemein“ und auf jeder Seite, deren Rahmen das Spiel stellt.",
            "|cff7C6CFFUnd wieder zurück.|r Schließt du den Bearbeitungsmodus des Spiels, bist du wieder dort, wo du herkamst – im Gestaltungsmodus oder auf derselben Einstellungsseite. Und unter dem Bearbeitungsmodus des Spiels steht ein Knopf „Zum Gestaltungsmodus“: er schließt ihn wie sein X – mit Rückfrage, falls noch etwas ungespeichert ist – und öffnet den Gestaltungsmodus von WeintCodex.",
        },
    },
    {
        version = "6.9.0.4",
        date    = "02.10.2026",
        notes   = {
            "|cff7C6CFFDas Auktionshaus im ruhigen Stil.|r Ohne Metall, Marmor und Holz: die Kategorien links als schlichte Kacheln, die gewählte mit feinem Goldrand, Listen und Geld auf ruhigen Flächen, die Spaltenköpfe flach. Suche, Filter, Preise und Kaufen bleiben, wie sie sind.",
            "|cff7C6CFFKeine Fehlermeldung mehr beim Anvisieren.|r Seit dem letzten Update meldete das Spiel beim Anvisieren mancher NPCs (etwa des Auktionators) einen Fehler im Zielrahmen. Behoben – der rote Zauberbalken des Spiels über dem Ziel bleibt trotzdem weg.",
        },
    },
    {
        version = "6.9.0.3",
        date    = "02.10.2026",
        notes   = {
            "|cff7C6CFFKein Zauberbalken des Spiels mehr über dem Ziel.|r Unterbrichst du dein Ziel, erschien über dem Zielrahmen noch der rote Balken des Spiels. Er ist jetzt an Ziel und Fokus ganz weg – es bleibt der eigene.",
            "|cff7C6CFFDie Oberfläche hat ein Logo.|r Das Symbol an der Minikarte zeigt jetzt das WCUI-Wappen statt eines Zahnrads; dasselbe Wappen steht oben im Willkommens-Assistenten und in den Einstellungen der Oberfläche (/wcui).",
        },
    },
    {
        version = "6.9.0.2",
        date    = "01.10.2026",
        notes   = {
            "|cff7C6CFFAutomark fragt jetzt nach – ohne Fehlermeldung.|r Das Spiel lässt Addons nicht selbst markieren; beim Betreten eines Dungeons gab es deshalb eine Fehlermeldung, und markiert wurde nichts. Jetzt fragt Automark beim Betreten nach, wer welche Markierung bekäme – „Markieren“ setzt sie, „Nicht jetzt“ lässt dich bis zum nächsten Betreten in Ruhe. Auf eine Taste legen: /click WeintCodexAutoMarkButton in einem Makro.",
            "|cff7C6CFFHandeln im ruhigen Stil.|r Das Handelsfenster ohne Metall, Marmor und Leder: die Plätze flach wie die Aktionsknöpfe, die Namen der Gegenstände auf schlichten Leisten, das Geld auf einer ruhigen Fläche, feine Kante in Gold. Gegenstände, Geld und die Knöpfe zum Handeln bleiben, wie sie sind.",
            "|cff7C6CFFAuch im Fensterbericht fehlt kein Abschnitt mehr.|r Er nennt die Abschnitte ohne Linie jetzt in fester Reihenfolge.",
        },
    },
    {
        version = "6.9.0.1",
        date    = "01.10.2026",
        notes   = {
            "|cff7C6CFFDer Willkommens-Assistent kommt auch nach einem Neuladen.|r Wer WeintCodex im laufenden Spiel aktualisiert und neu lädt, bekommt ihn jetzt gleich zu sehen – nicht erst beim nächsten Einloggen. Nach „Später“ fragt er bis dahin nicht noch einmal.",
        },
    },
    {
        version = "6.9.0.0",
        date    = "01.10.2026",
        notes   = {
            "|cff7C6CFFDie WeintCodex-Oberfläche ist wieder freiwillig.|r Das Spiel merkt sich Einstellungen jetzt, also fragt WeintCodex einmal, ob du sie verwenden möchtest – auch, wenn du sie bisher hattest. Ein- und ausschalten kannst du sie jederzeit mit /wcui.",
            "|cff7C6CFFDein Profil bleibt deins.|r Die Oberfläche bekommt im Bearbeitungsmodus ihr eigenes Layout. Dein bisheriges Layout, deine Chatreiter und deine Spieleinstellungen werden nicht überschrieben – schaltest du sie aus, ist dein Layout wieder aktiv, und was WeintCodex an Einstellungen geändert hat, steht wie vorher.",
            "|cff7C6CFFEin Willkommens-Assistent nimmt dich an die Hand.|r Fünf kurze Schritte mit Bildern: was die Oberfläche kann und warum sie sich lohnt, dann – mit oder ohne sie – welche Anzeigen und Helfer du haben möchtest, jeweils mit einem Satz, was sie tun. Erst „Übernehmen“ stellt um; mit Oberfläche wird dabei gleich ihr Layout eingerichtet, ein Neuladen genügt. Wieder zeigen: /wcui willkommen.",
            "|cff7C6CFFEin Symbol für die Oberfläche an der Minikarte.|r Wer die Oberfläche nutzt, öffnet ihre Einstellungen mit einem Linksklick; ein Rechtsklick verschiebt die Rahmen. Ohne Oberfläche gibt es das Symbol nicht, abschalten geht unter /wcui → Allgemein.",
            "|cff7C6CFFBeute, Makros und Optionen im ruhigen Stil.|r Das Makrofenster ohne Metall, Marmor und Steinplätze – die Plätze flach wie die Aktionsknöpfe, Liste und Textfeld auf ruhigen Flächen. Das Beutefenster liegt ohne Metallrahmen und Sand auf einer ruhigen Fläche mit feiner Kante in Gold, die Gegenstände ohne eigene Rahmen. Die Optionen des Spiels (Esc → Optionen) ebenso: Kategorien und Einstellungen auf ruhigen Flächen, Gameplay, Zugänglichkeit und System als Abschnitte statt brauner Balken. Schalter, Regler und Farben der Qualität bleiben.",
            "|cff7C6CFFKomfort auch ohne Oberfläche.|r Schadensanzeige, Erinnerungen, Questpfeil, Klickzauber mit Entfluchen, Makro-Helfer, Automark und die kleinen Helfer stehen jetzt unter Komfort und laufen auch mit den Rahmen des Spiels – Klickzauber dann direkt auf dessen Gruppenrahmen. Das Komplettpaket ist mit der Oberfläche von Haus aus an; ohne sie wählst du selbst.",
            "|cff7C6CFFJeder Abschnitt hat wieder seine Linie.|r Im Questlog fehlte bei manchen Zonen die feine Linie hinter Name und Raute – je nachdem, wo die Zeile gerade lag. Behoben für alle Listen mit Abschnitten: Questlog, Ruf, Fertigkeiten, Abzeichen, Berufe, Gilde, Gruppensuche, Sammlung, PvP und die Optionen des Spiels.",
        },
    },
    {
        version = "6.8.1.0",
        date    = "01.10.2026",
        notes   = {
            "|cff7C6CFFNamensplaketten mit Leben.|r Was ein Treffer nimmt, bleibt einen Moment hell stehen und schmilzt dann weg; das Leben gleitet, statt zu springen. Dein Ziel atmet: das Leuchten pulsiert, eine feine Kante trägt deine Klassenfarbe, ab und zu läuft ein Glanz über den Balken, jeder Treffer blitzt kurz auf und die Zielmarken bewegen sich. Jeder Effekt lässt sich einzeln abschalten.",
            "|cff7C6CFFAutomark.|r Betrittst du als Gruppenleiter einen Dungeon oder Schlachtzug, bekommen Tank und Heiler ihre Markierung – welche, wählst du. Markiert wird nur, wer vom Spiel eine Rolle hat; geraten wird nichts. Zu finden unter Komfort, von Haus aus aus.",
            "|cff7C6CFFMakro-Helfer.|r Statt Makrosprache drei Fragen: was, auf wen, welcher Zauber. Der Text entsteht Zeile für Zeile erklärt, ein Klick legt das Makro an, ein zweiter legt es auf den Mauszeiger. Unter Aktionsleisten, Seite „Makros“.",
            "|cff7C6CFFEntfluchen auf Klick.|r Ein Schalter bei den Klickzaubern legt die Zauber deiner Klasse gegen Flüche, Gifte, Krankheiten und Magie auf Strg + Links und Rechts – ein Klick auf den Gruppenrahmen entflucht. Deine eigene Belegung bleibt, wie sie ist.",
        },
    },
    {
        version = "6.8.0.9",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFQuests an der Karte ohne Pergament.|r Öffnest du eine Quest, liegt ihr Text auf derselben ruhigen Fläche mit feiner Kante in Gold wie der Questlog – ohne Pergament, ohne braunen Balken, ohne Metallstriche zwischen den Knöpfen, in heller Schrift. Farben, die etwas sagen, bleiben.",
            "|cff7C6CFFDie Karte läuft jetzt wirklich weich vor der Quest aus.|r Der weiche Rand endet vor der geöffneten Quest statt unter ihr.",
        },
    },
    {
        version = "6.8.0.8",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Karte bleibt weich, auch neben einer Quest.|r Öffnest du eine Quest auf der Karte, legt sich die Beschreibung über den rechten Teil der Karte – der weiche Rand lief bisher darunter aus, zu sehen war eine harte Kante. Jetzt läuft die Karte vor der Beschreibung weich aus.",
        },
    },
    {
        version = "6.8.0.7",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDer dunkle Grund unter den Bäumen bleibt beim Baum.|r Er ist so breit wie ein Baum, beginnt am Symbol und läuft nach rechts weich aus, statt als Balken weit über den Baum hinaus zu reichen; die Linie hinter dem Namen endet vor ihm.",
        },
    },
    {
        version = "6.8.0.6",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDer Händler in der ruhigen Oberfläche.|r Kein brauner Schein deiner Klasse mehr über den Waren; sie liegen auf einer Fläche mit weichem Schatten und feiner Kante in Gold, das Geld unten auf einer ruhigen Innenfläche statt auf Leder, und die Reiter „Händler“ und „Rückkauf“ sind flach, der gewählte in Gold. Plätze, Preise, Reparieren und Müll verkaufen bleiben, wie das Spiel sie zeigt – auch das Rot an Waren, die du nicht benutzen kannst.",
        },
    },
    {
        version = "6.8.0.5",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Bäume stehen sichtbar auf dem Nebel.|r Symbol, Name und Linie jedes Baums liegen auf einem dunklen, weichen Grund, die Linie in deiner Klassenfarbe ist kräftiger, und das Licht deiner Klasse oben leuchtet jetzt durch den Nebel, statt in ihm zu verschwinden. Wolken, Funken und Talente bleiben, wie sie sind.",
        },
    },
    {
        version = "6.8.0.4",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Talente zeigen jetzt, was versprochen war.|r Die Namen der Bäume – etwa Waffen, Furor, Schutz – tragen jetzt wirklich Raute und Linie in deiner Klassenfarbe, und das Licht deiner Klasse liegt über dem Nebel statt unsichtbar darunter. Wolken, Funken und Talente bleiben, wie sie sind.",
            "|cff7C6CFFGespräche in der ruhigen Oberfläche.|r Kein brauner Schein deiner Klasse mehr über Stadtwachen, Gastwirten und Lehrern; Begrüßung und Optionen liegen auf einer Fläche mit weichem Schatten und feiner Kante in Gold, oben am Fenster ebenfalls Gold – wie Spielmenü und Dialoge. Auch Questtexte, Bücher und Briefe tragen Gold statt deiner Klasse.",
        },
    },
    {
        version = "6.8.0.3",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Talente passen zum Zauberbuch.|r Statt des großen Scheins in deiner Klassenfarbe fällt ein Hauch Licht in deiner Klasse von oben, oben liegt eine feine Kante in deiner Klasse, und die Namen der Bäume – etwa Waffen, Furor, Schutz – tragen Raute und Linie wie die Überschriften im Zauberbuch.",
            "|cff7C6CFFDie Animation bleibt.|r Wolken, Funken und die Landschaften hinter den Bäumen sind unverändert, ebenso die Talente mit ihren farbigen Rahmen, die Punkte je Baum und „Änderungen anwenden“.",
        },
    },
    {
        version = "6.8.0.2",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Sammlung in der ruhigen Oberfläche.|r Kein Schein in deiner Klassenfarbe mehr oben im Fenster; die Vorlagen liegen auf einer Fläche mit weichem Schatten und feiner Kante in Gold, gewählte Reiter tragen Gold – wie Suche nach Gruppe, Gilde und Karte. Plätze, Klassenauswahl, Suche, Filter und Blättern bleiben, wie das Spiel sie zeigt.",
        },
    },
    {
        version = "6.8.0.1",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFF„Gruppen durchsuchen“ und „Spielersuche“ ohne Stein.|r Der graue Stein, der Marmor und die goldenen Linien über und unter der Liste sind weg; beide Reiter liegen auf derselben ruhigen Fläche mit weichem Schatten und feiner Kante in Gold wie der erste Reiter. Texte, Filter, Suche und Knöpfe bleiben, wie das Spiel sie zeigt.",
        },
    },
    {
        version = "6.8.0.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFF„Suche nach Gruppe“ in der ruhigen Oberfläche.|r Kein Schein in deiner Klassenfarbe mehr oben im Fenster, sondern ein Hauch neutrales Licht; die Flächen im Fenster tragen einen weichen Schatten und oben eine feine Kante in Gold, der gewählte Seitenreiter ebenfalls Gold – wie Spielmenü, Gilde und Karte.",
            "|cff7C6CFFRollen und Hinweise unverändert.|r Rollensymbole, die Fahne für neue Spieler, die Auswahl der Rolle, Texte und Knöpfe bleiben, wie das Spiel sie zeigt.",
        },
    },
    {
        version = "6.7.9.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDas Spielmenü in der ruhigen Oberfläche.|r Statt des Scheins in deiner Klassenfarbe ein Hauch Licht von oben und eine feine Kante in Gold; unter „Spielmenü“ eine Linie mit Raute, und zwischen den Gruppen – Optionen, Addons bis Makros, Ausloggen und Spiel verlassen, Zurück zum Spiel – je eine zarte Trennlinie.",
            "|cff7C6CFFDialoge wie „20 Sekunden bis zum Verlassen“ passen dazu.|r Kein Schein in der Klassenfarbe mehr über dem ganzen Dialog, sondern dasselbe ruhige Licht und dieselbe Kante in Gold. Texte, Knöpfe und was sie tun bleiben unverändert.",
            "|cff7C6CFFKarte & Questlog im selben Stil.|r Der Questlog liegt auf einer ruhigen, leicht angehobenen Fläche mit feiner Kante in Gold; Zonen wie „Die Todesminen“ stehen links als Abschnitte mit Raute und Linie, wie im Ruf. Der weiche Rand um die Karte bleibt genau so, wie er ist, und die Farben der Quests zeigen weiter ihre Schwierigkeit.",
        },
    },
    {
        version = "6.7.8.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFEin bisschen Klassenfarbe im Zauberbuch.|r Von oben fällt ein Hauch Licht in deiner Klassenfarbe, die Fläche mit deinen Zaubern trägt oben eine feine Kante in deiner Klasse – wie die Karten in Ruf und Fertigkeiten. Nicht mehr der große Schein über der halben Seite.",
            "|cff7C6CFFDie Linie hinter „Allgemein“ ist da.|r Hinter Überschriften im Zauberbuch und hinter Schmiedekunst und Bergbau in der Berufsübersicht fehlte die feine Linie nach der Raute – sie war falsch befestigt und wurde nicht gezeichnet.",
            "|cff7C6CFFGilde & Communitys in der ruhigen Oberfläche.|r Liste, Chat und Mitglieder liegen auf eigenen, leicht angehobenen Flächen mit weichem Schatten und feiner Kante in Gold; dezente Randabdunklung und ein Hauch Licht. Die Gilde gehört nicht zu deiner Klasse – deshalb Gold statt Klassenfarbe, auch am gewählten Eintrag links und am Seitenreiter, und kein Schein in der Klassenfarbe mehr.",
            "|cff7C6CFFNamen und Farben bleiben.|r Chat, Mitgliederliste, Wappen, Kronen und „online“ zeigen alles, wie das Spiel es zeigt; die Mitgliederliste behält innen ihren gewohnten Grund.",
        },
    },
    {
        version = "6.7.7.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDas Zauberbuch in der ruhigen Oberfläche.|r Statt des großen Scheins in deiner Klassenfarbe über der halben Seite liegen deine Zauber auf derselben ruhigen, leicht angehobenen Fläche wie Ruf und Fertigkeiten, mit dezenter Randabdunklung und einem Hauch Licht. Überschriften wie „Allgemein“ tragen Raute und Linie in deiner Klassenfarbe.",
            "|cff7C6CFFZauber unverändert.|r Symbole, Namen, „Passiv“, der Schein an Zaubern, die noch auf keiner Leiste liegen, Reiter, Suche und Blättern bleiben, wie das Spiel sie zeigt. Die Talente behalten ihr Aussehen.",
            "|cff7C6CFFIm Berufsfenster kein Schein in der Klassenfarbe mehr.|r Es trägt nur noch sein Gold.",
        },
    },
    {
        version = "6.7.6.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Berufsübersicht passt zur Rezeptseite.|r Jeder Beruf liegt auf einer ruhigen, leicht angehobenen Karte mit weichem Schatten statt der braunen Fläche; der Name des Berufs ist die Überschrift der Karte, mit Raute und Linie in Gold. Die Bilder hinter den Nebenberufen sind weg – hinter Text steht nichts mehr.",
            "|cff7C6CFFFortschrittsbalken mit Tiefe, Farbe unverändert.|r Wie bei den Fertigkeiten: Schatten und Lichtkante an der Füllung; Farbe, Glanz und Werte wie „Kochkunst 8/75“ bleiben, wie das Spiel sie zeigt. Symbole, Rang, Zauber und der Knopf zum Verlernen sind unverändert.",
        },
    },
    {
        version = "6.7.5.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Rezepte deiner Berufe im neuen Stil.|r Die Rezeptliste liegt wie Ruf und Fertigkeiten auf einer ruhigen, leicht angehobenen Fläche, Kategorien wie „Alltägliche Mahlzeiten“ stehen als eigene Abschnitte mit Raute und Linie, Rezepte sind fein voneinander abgesetzt, das gewählte trägt einen schmalen Streifen. Rechts ist das Rezept eine Karte: Name oben größer in seiner Farbe, Beschreibung, darunter abgesetzt Reagenzien und was es braucht.",
            "|cff7C6CFFBerufe tragen Gold statt deiner Klassenfarbe.|r Sie gehören nicht zu deiner Klasse – deshalb ein ruhiges Gold für Abschnitte, Linien und den gewählten Seitenreiter. Das große Bild hinter dem Rezept und die Hintergründe der Seite sind weg, hinter Text steht nichts mehr. Rangbalken, Symbole, Reagenzien und Knöpfe bleiben, wie das Spiel sie zeigt.",
        },
    },
    {
        version = "6.7.4.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Statistiken im neuen Stil.|r Die lange Liste liegt wie Ruf, Fertigkeiten und Abzeichen auf einer ruhigen, leicht angehobenen Fläche; „Charakter“ steht als Abschnitt mit Raute und Linie in deiner Klassenfarbe links, wo das Spiel ihn hinsetzt, die Einträge sind fein voneinander abgesetzt und leuchten unter der Maus in deiner Klasse auf. Werte, Gruppen wie „Vermögen“ und ihre Knöpfe zum Auf- und Zuklappen bleiben, wie das Spiel sie zeigt.",
        },
    },
    {
        version = "6.7.3.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Abzeichen im neuen Stil.|r Deine Währungen liegen wie Ruf und Fertigkeiten auf einer ruhigen, leicht angehobenen Fläche; Gruppen stehen als eigene Abschnitte mit Raute und Linie in deiner Klassenfarbe, die Einträge sind fein voneinander abgesetzt, die gewählte Währung trägt einen schmalen Streifen. Symbol, Name und Anzahl bleiben, wie das Spiel sie zeigt.",
            "|cff7C6CFFDie Detailansicht der Abzeichen ist eine Karte.|r Name oben, darunter die Beschreibung, was folgt in einem eigenen, abgesetzten Bereich; die Karte endet unter ihrem Inhalt. Ist noch keine Währung gewählt, bleibt es bei der ruhigen Fläche mit dem Hinweis des Spiels.",
        },
    },
    {
        version = "6.7.2.2",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDas PvP-Fenster ist jetzt wirklich im neuen Stil.|r Bisher erkannte WeintCodex den Reiter „Spieler gegen Spieler“ nicht und ließ ihn, wie er war. Jetzt steht dein Wappen als Mittelpunkt vor einem weichen dunklen Hof, Rang, Medaillon und Rangpunkte liegen gemeinsam auf einer ruhigen, leicht angehobenen Fläche.",
            "|cff7C6CFFRang und Belohnung rechts als Karte wie bei Ruf und Fertigkeiten.|r Der Rang oben größer, darunter eine feine Linie und die Beschreibung; „Nächste Belohnungen auf Rang …“ steht als Abschnitt mit Raute und Linie in deiner Klassenfarbe, die Belohnung auf einer eigenen, leicht vertieften Fläche. Farben und Texte des Spiels bleiben unverändert.",
        },
    },
    {
        version = "6.7.2.1",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Detailansicht im Ruf ist gegliedert wie die Fertigkeiten.|r Fraktionsname, Rufstufe und Rufbalken bilden gemeinsam den Kopf der Karte, die feine Linie in deiner Klassenfarbe steht jetzt unter dem Balken, darunter beginnt die Beschreibung. Die Farben der Rufstufen bleiben, wie das Spiel sie zeigt.",
            "|cff7C6CFFDie Karte im Ruf endet immer unter ihrem Inhalt.|r Auch wenn „Im Krieg“, „Inaktiv“ und „Als Erfahrungsleiste anzeigen“ an ihrem gewohnten Platz bleiben, reicht die Fläche nur bis knapp unter die Optionen.",
        },
    },
    {
        version = "6.7.2.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDas PvP-Fenster ist ein PvP-Profil.|r Dein Rangsymbol steht als Mittelpunkt vor einem weichen dunklen Hof mit einem Hauch Licht; Symbol, Rang, Rangpunkte und Fortschritt liegen gemeinsam auf einer ruhigen, leicht angehobenen Fläche unter einer feinen Linie mit Raute. Die Rangpunkte sind etwas größer, ihre Farbe bleibt, wie das Spiel sie zeigt.",
            "|cff7C6CFFRang und Belohnung rechts als Karte.|r Der Rang oben groß in seiner Farbe, darunter eine feine Linie und die Beschreibung; vor „Nächste Belohnungen“ eine Linie mit Raute, die Belohnung – Symbol, Name in ihrer Qualitätsfarbe, Beschreibung – auf einer eigenen, leicht vertieften Fläche. Die Karte endet unter ihrem Inhalt.",
            "|cff7C6CFFEtwas mehr Atmosphäre im PvP.|r Eine kräftigere Randabdunklung und unten am Rand zwei kaum sichtbare, entfernte Fackeln – kein Bild, nichts hinter Text.",
        },
    },
    {
        version = "6.7.1.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Fertigkeiten im neuen Stil.|r Berufe, Sekundäre Fertigkeiten und Waffenfertigkeiten stehen als eigene Abschnitte mit Raute und Linie in deiner Klassenfarbe, die Einträge sind fein voneinander abgesetzt, die gewählte Fertigkeit trägt einen schmalen Streifen in deiner Klasse. Die Liste liegt auf einer ruhigen, leicht angehobenen Fläche wie im Ruf.",
            "|cff7C6CFFFortschrittsbalken mit Tiefe, Farbe unverändert.|r Dunklere Bahn, Schatten und Lichtkante an der Füllung – die Farbe und die Werte wie „32 / 75“ bleiben genau so, wie das Spiel sie zeigt.",
            "|cff7C6CFFDie Detailansicht der Fertigkeiten ist eine Karte.|r Name und Fortschritt oben, darunter eine feine Linie, dann die Beschreibung; was darunter folgt, steht in einem eigenen, abgesetzten Bereich, und die Karte endet unter ihrem Inhalt.",
        },
    },
    {
        version = "6.7.0.3",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Detailansicht im Ruf ist jetzt eine kompakte Karte.|r Name, Rufstufe, Fortschritt und Beschreibung stehen oben; „Im Krieg“, „Inaktiv“ und „Als Erfahrungsleiste anzeigen“ rücken direkt unter die Beschreibung in ihren eigenen, abgesetzten Bereich, und die Karte endet kurz darunter – kein leerer schwarzer Raum mehr bis zum unteren Rand. Ist eine Beschreibung lang, bleiben die Optionen an ihrem gewohnten Platz; sie funktionieren unverändert.",
        },
    },
    {
        version = "6.7.0.2",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Detailansicht im Ruf ist eine Codex-Tafel.|r Der Fraktionsname steht größer als Hauptinformation, darunter die Rufstufe. Eine feine Linie in deiner Klassenfarbe trennt sie vom Rufbalken, der mit weichem Schatten deutlicher hervortritt. Die Beschreibung liegt auf einer eigenen, leicht vertieften Fläche; „Im Krieg“, „Inaktiv“ und „Als Erfahrungsleiste anzeigen“ stehen unter einer Linie mit Raute in einem eigenen, ruhigen Optionsbereich.",
            "|cff7C6CFFGruppen im Ruf sind eigene Abschnitte.|r Jede Gruppe beginnt mit einer feinen Linie und einem Hauch Licht von links; die Überschrift ist etwas größer. Zwischen den Fraktionen liegen zarte Trennlinien, die Einrückung des Spiels bleibt.",
            "|cff7C6CFFDie gewählte Fraktion leuchtet dezenter, aber klar.|r Schmaler Streifen und ein kurzer Schein in deiner Klassenfarbe, die Zeile eine Spur heller – kein farbiger Block mehr. Die Farben der Rufstufen (Neutral gelb, Freundlich grün …) bleiben, wie das Spiel sie zeigt.",
            "|cff7C6CFFMehr Tiefe im Ruf.|r Liste und Detailansicht liegen auf unterschiedlich dichten Flächen mit weichem Schatten; unten rechts in der Liste liegt, kaum sichtbar, ein Astrolab als Zeichen des Codex.",
        },
    },
    {
        version = "6.7.0.1",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDer Ruf trägt deine Klassenfarbe.|r Er gehört zum Charakterfenster – Rauten und Linien der Gruppen, die gewählte Fraktion und die Zeile unter der Maus stehen jetzt in deiner Klasse statt in Gold. Rot beim Krieger, Grün beim Jäger, Weiß beim Priester.",
            "|cff7C6CFFMehr Tiefe statt Schwarz.|r Liste und Detailansicht liegen auf einer leicht helleren, weich auslaufenden Fläche mit einer feinen Lichtkante oben; darum herum sehr dunkles Anthrazit, eine dezente Randabdunklung und neutrales Licht von oben. Keine harten schwarzen Kästen mehr nebeneinander.",
            "|cff7C6CFFDie Detailansicht gehört zur selben Oberfläche.|r Kein eigener schwarzer Kasten mehr: dieselbe Fläche wie die Liste, oben eine feine Kante in deiner Klassenfarbe.",
            "|cff7C6CFFRufbalken mit Tiefe, jetzt wirklich.|r Schatten und Lichtkante an der Füllung, eine weichere Kante um die Bahn – Farbe und Text der Rufstufe bleiben, wie das Spiel sie zeigt.",
        },
    },
    {
        version = "6.7.0.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDer Ruf im neuen Stil der Fenster.|r Dunkle, ruhige Fläche wie im Charakterfenster, die Liste liegt auf einem weich auslaufenden dunklen Grund, oben ein Hauch warmes Gold. Gruppen tragen eine Raute und eine feine goldene Linie und bleiben so eingerückt wie im Spiel – Gruppen in Gruppen sind wieder als solche zu erkennen.",
            "|cff7C6CFFDie gewählte Fraktion ist auf einen Blick zu sehen.|r Links ein goldener Strich, dahinter ein Hauch Gold – es ist die, die rechts in der Detailansicht steht. Unter der Maus wird jede Zeile heller.",
            "|cff7C6CFFRufbalken mit mehr Tiefe.|r Dunklere Bahn, Schatten und Lichtkante an der Füllung; Farbe und Text der Rufstufe bleiben, wie das Spiel sie zeigt.",
            "|cff7C6CFFDetailansicht als eigene dunkle Tafel.|r Statt des Dialograhmens, mit größerem Fraktionsnamen und einer goldenen Trennlinie darunter. Beschreibung, Häkchen und Knöpfe bleiben unverändert.",
        },
    },
    {
        version = "6.6.4.5",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFAlle Klassen haben jetzt ihre Szene im Charakterfenster.|r Krieger stehen in einer Waffenkammer mit Thron und Esse, Druiden in einem Hain mit Geweihtor, Magier in einer arkanen Halle unter einer Armillarsphäre, Schurken in einem nächtlichen Versteck mit Laternen, Hexenmeister vor einem grünen Portal, Paladine in einer Lichthalle vor dem Altar, Schamanen in einem Steinkreis unter dem Sturm. Jede Figur nimmt das Licht ihrer Szene an; Aufbau, Werte und deine Klassenfarbe als Akzent bleiben dieselben.",
        },
    },
    {
        version = "6.6.4.4",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFJäger bekommen ihre eigene Szene im Charakterfenster.|r Hinter deiner Figur steht ein Jägerlager im Wald – Tor mit Hirschbanner, zwei Wölfe, Wasserfall und Fackeln –, weich auslaufend wie beim Priester. Die Figur nimmt das Licht der Szene an: warme Sonne, ein Hauch Grün vom Laub, Schatten und Dunst am Boden. Aufbau und Werte bleiben dieselben; dein Grün erscheint nur in Linien, Rauten, belegten Plätzen und unter der Maus.",
        },
    },
    {
        version = "6.6.4.3",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Kopfzeile im Charakterfenster zeigt immer deinen Namen.|r Nach einem Wechsel vom Reiter PvP stand dort „SPIELER GEGEN SPIELER“ – sie las den Fenstertitel statt deines Namens.",
            "|cff7C6CFFAndere Reiter bleiben, wie sie waren.|r Beim Wechsel auf Ruf, Währung oder PvP kommen nur die Zeilen zurück, die die Kopfzeile ersetzt hat, und zwar so, wie sie vorher waren.",
        },
    },
    {
        version = "6.6.4.2",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDein Name steht nur noch einmal im Charakterfenster.|r Der kleine Titel des Spiels über dem Fenster ist ausgeblendet, solange die große Kopfzeile zu sehen ist; auf Ruf, Währung usw. steht er wie gewohnt.",
            "|cff7C6CFFKeine graue Fläche mehr oben rechts.|r Der helle Schein oben im Fenster ist aus, und die Werte liegen durchgehend von oben bis unten auf der dunklen Fläche, die weich in die Szene übergeht.",
        },
    },
    {
        version = "6.6.4.1",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDer rechte Bereich des Charakterfensters beginnt mit „Allgemein“.|r Die doppelte Zeile mit Stufe und Klasse samt ihrer grauen Fläche ist weg – Name, Klasse und Stufe stehen nur noch einmal oben über der Figur.",
            "|cff7C6CFFWeicher Übergang statt Kante.|r Kein heller Schein mehr oben im Fenster; die Werte liegen auf einer leichteren, dunklen Fläche, und zwischen Figur und Werten verläuft eine breitere dunkle Zone. Deine Klassenfarbe bleibt nur in Linien, Rauten und aktiven Zuständen.",
        },
    },
    {
        version = "6.6.4.0",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDas Charakterfenster ist neu aufgebaut.|r Deine Figur steht im Mittelpunkt einer Szene statt vor einem grauen Fenster: sehr dunkle, ruhige Basis, die Szene deiner Klasse läuft zu den Rändern dunkel aus und ist hinter der Figur ruhiger, ein Schatten unter den Füßen und Dunst am Boden stellen sie hinein. Die Werte liegen rechts auf einer dunklen Glasebene über der Szene.",
            "|cff7C6CFFName, Klasse und Stufe einmal, oben.|r Dein Name steht groß über der Figur, darunter z. B. „PRIESTERIN · STUFE 13“ und eine feine Linie in deiner Klassenfarbe – nicht mehr zusätzlich rechts.",
            "|cff7C6CFFDeine Klassenfarbe als Akzent, nicht als Anstrich.|r Belegte Ausrüstungsplätze tragen einen feinen Rand in deiner Klassenfarbe, unter der Maus voll; leere Plätze bleiben neutral und gedämpft. Die Namen der Werte sind ruhig grau statt gold.",
        },
    },
    {
        version = "6.6.3.6",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDeine Figur steht im Bild statt davor.|r Im Charakterfenster nimmt die Figur das Licht des Hintergrunds an: gedämpftes, warmes Umgebungslicht und goldenes Hauptlicht statt neutraler Studiobeleuchtung, dazu ein warmer Schein hinter ihr, ein Schatten unter den Füßen und leichter Dunst am Boden. Nur bei Klassen mit eigenem Bild.",
            "|cff7C6CFFDie Zeile unter deinem Namen bleibt lesbar.|r Klasse und Stufe liegen jetzt über der Figur – vorher konnte eine Waffe auf dem Rücken einen Buchstaben verdecken.",
        },
    },
    {
        version = "6.6.3.5",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDas Charakterfenster bekommt Atmosphäre.|r Hinter deiner Figur steht ein eigenes Bild deiner Klasse – für Priester eine Kathedrale mit Lichtkreuz und Kerzen –, das zu den Rändern weich ausläuft. Klassen ohne eigenes Bild behalten den Hintergrund des Spiels; weitere folgen.",
            "|cff7C6CFFName, Klasse und Stufe als Kopfzeile.|r Dein Name steht größer über dem Fenster, darunter in deiner Klassenfarbe z. B. „PRIESTERIN · STUFE 13“ mit einer Zierlinie – nur auf dem Reiter Charakter.",
        },
    },
    {
        version = "6.6.3.4",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Questliste reicht nicht mehr bis zum Boden.|r Die Einrichtung gibt ihr jetzt eine Höchsthöhe – von unter der Minikarte bis über den Tooltip unten rechts; was nicht passt, blendet das Spiel aus. Sofort, ohne neue Einrichtung: Bearbeitungsmodus → Zielverfolgung → „Höhe“.",
            "|cff7C6CFFDialoge des Spiels im Stil von WeintCodex.|r Rückfragen wie „19 Sekunden bis zum Verlassen“, Einladungen oder „Gegenstand zerstören?“ stehen auf der dunklen Kachel mit dem Schein deiner Klassenfarbe statt im Diamantrahmen, die roten Knöpfe sind flach. Was die Dialoge tun, bleibt unberührt.",
        },
    },
    {
        version = "6.6.3.3",
        date    = "29.09.2026",
        notes   = {
            "|cff7C6CFFDie Sammlung im Stil von WeintCodex.|r Das Fenster der Vorlagen trägt die dunkle Kachel mit dem Schein deiner Klassenfarbe; Metallrahmen, Porträt, Marmor und das Leder mit den Eckverzierungen hinter den Vorlagen sind weg, innen liegt eine ruhige Innenfläche.",
            "|cff7C6CFFDas Spielmenü (Esc) im Stil von WeintCodex.|r Statt Diamantmetall-Rahmen und roten Knöpfen dieselbe dunkle Kachel wie jedes andere Fenster, mit dem Schein deiner Klassenfarbe oben; die Knöpfe sind flach und werden unter der Maus heller.",
            "|cff7C6CFFMitgliederliste wieder wie im Spiel.|r In Gilde & Communitys trägt die Mitgliederliste wieder ihren eigenen Hintergrund statt der dunkleren Fläche von WeintCodex.",
        },
    },
    {
        version = "6.6.3.2",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFDie Karte läuft jetzt wirklich weich aus.|r Der Rand war dunkel – neben dem hellen Kopf des Fensters wirkte das wieder wie eine Kante. Jetzt blendet die Karte selbst an allen vier Seiten aus, genau wie das Charakterbild, und geht in den Grund des Fensters samt Schein über. Questmarken bleiben scharf.",
        },
    },
    {
        version = "6.6.3.1",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFDie Karte läuft weich in den Rahmen aus.|r Wie beim Charakterbild endet die Weltkarte (M) nicht mehr mit harter Kante: an allen vier Seiten geht sie in einem weichen Verlauf in das Fenster über. Die Knöpfe auf der Karte bleiben klar, die Karte selbst bleibt unverändert.",
            "|cff7C6CFFAlles in deiner Klassenfarbe.|r Die Farbe von WeintCodex ist jetzt überall die deiner Klasse: das WeintCodex-Fenster und die Einstellungen, Knöpfe, gewählte Reiter und Einträge, Überschriften, Zauber- und Erfahrungsbalken, Zielleuchten, Chatmeldungen, sogar diese Hervorhebung hier. Grün, Rot, Gold und Blau bleiben, weil sie etwas bedeuten. Unter Allgemein → „Farbe der Oberfläche“ gibt es das Lila zurück.",
        },
    },
    {
        version = "6.6.3.0",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFÜberschriften in Charakter, Ruf und Fertigkeiten fallen auf.|r Größerer Titel mit Schatten, dahinter ein weicher Lichthof in deiner Klassenfarbe, links und rechts eine Raute mit dunklem Kern, ein kleiner Punkt und eine leuchtende Linie. Zu lange Titel werden etwas kleiner, damit nichts über die Spalte ragt.",
        },
    },
    {
        version = "6.6.2.9",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFRuf und Fertigkeiten mit derselben Zierlinie.|r Die Überschriften der Ruf- und Fertigkeitenliste tragen jetzt dasselbe Design wie die Werte im Charakterfenster: Titel mittig, feine Linien mit Rauten in deiner Klassenfarbe. Das Zeichen zum Auf- und Zuklappen bleibt rechts, unter der Maus wird die Zeile heller.",
        },
    },
    {
        version = "6.6.2.8",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFKategorien im Charakterfenster als Zierlinie.|r Statt eines dunklen Balkens steht der Titel wieder mittig, links und rechts läuft je eine feine Linie in deiner Klassenfarbe nach außen aus, am Titel sitzt eine kleine Raute – gegliedert, ohne Löcher ins Fenster zu schneiden.",
        },
    },
    {
        version = "6.6.2.7",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFDer Questpfeil plant selbst.|r Statt stur der Quest zu folgen, die das Spiel gerade verfolgt – oft am anderen Ende des Gebiets –, zeigt er auf das nächste lohnende Ziel aus deinem ganzen Questlog: offene Quests an ihrem Zielgebiet, erfüllte an der Abgabe. Quests weit über deiner Stufe und Gruppenquests zählen weiter weg, und er springt nicht wegen ein paar Metern hin und her. Klickst du selbst eine Quest an, gilt sie bis zur Abgabe. /wcui pfeil weiter überspringt ein Ziel; unter Komfort → Questpfeil → „Welches Ziel“ gibt es das alte Verhalten zurück.",
            "|cff7C6CFFKategorien im Charakterfenster heben sich ab.|r „Allgemein“, „Primäre Eigenschaften“, „Waffen“ und die anderen Überschriften der Werte stehen jetzt auf einem eigenen Band mit einem Streifen in deiner Klassenfarbe, links ausgerichtet und etwas größer – die Werte darunter lesen sich als Gruppe.",
        },
    },
    {
        version = "6.6.2.6",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFOffene Fenster fressen keinen Speicher mehr.|r Solange ein Spielfenster offen war, wuchs der Speicher schnell an, und das Spiel ruckelte kurz, wenn es aufräumte. Das ist behoben: Nachgesehen wird nur noch in offenen Fenstern, dicht nach dem Öffnen und nach einem Klick, sonst alle zwei Sekunden.",
        },
    },
    {
        version = "6.6.2.5",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFWeicher Rand ums Charaktermodell, dritter Anlauf.|r Das Hintergrundbild ist an seinen Rändern selbst fast schwarz, ein dunkler Übergang darüber änderte nichts. Jetzt läuft das Bild selbst an allen vier Seiten aus, und darunter erscheint der Grund des Fensters samt Schein. Deine Figur bleibt scharf.",
        },
    },
    {
        version = "6.6.2.4",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFWeicher Rand ums Charaktermodell, jetzt sichtbar.|r Der Übergang saß an der richtigen Stelle, war im Spiel aber nicht zu sehen. Er liegt jetzt auf der obersten Ebene über dem Hintergrundbild, sodass das Bild an allen vier Seiten in den Rahmen ausläuft.",
        },
    },
    {
        version = "6.6.2.3",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFRahmen in deiner Klassenfarbe.|r Gewählte Reiter, das Zielleuchten der Plaketten, deine Zeile in der Schadensanzeige und die Rahmen im Gestaltungsmodus tragen jetzt die Farbe deiner Klasse statt Lila. Unter Allgemein → „Rahmen und Hervorhebungen“ lässt sich das Lila zurückholen.",
            "|cff7C6CFFVerlauf der Schadensanzeige zeigt den ganzen Kampf.|r Das Spiel nennt die Zahlen im Kampf nur verdeckt – deshalb stand bisher nur eine Säule am Ende. Jetzt zeigt der Verlauf die Summe über den Kampf: steil heißt viel Schaden, flach heißt keiner.",
            "|cff7C6CFFGilde & Communitys: Wappen zurück, Liste links neu.|r Das Gildenwappen oben links ist wieder da. Die Einträge links sind schlichte Kacheln, der gewählte im Akzent; das Wappen im Eintrag bleibt.",
            "|cff7C6CFFWeicherer Rand ums Charaktermodell.|r Der Übergang sitzt jetzt an den Kanten des Hintergrundbilds selbst und ist breiter – auch oben und rechts.",
        },
    },
    {
        version = "6.6.2.2",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFPlaketten nach NPC.|r Neuer Reiter „NPCs“ bei den Namensplaketten. Gegner, die zaubern, sind jetzt blau – was unterbrochen werden muss, fällt sofort auf. Erkannt am NPC selbst oder daran, dass er schon einmal einen Zauber begonnen hat. Dazu eigene Farben: Namen eingeben, WeintCodex findet den NPC unter denen, die du schon gesehen hast, oder du übernimmst dein Ziel.",
            "|cff7C6CFFSeitenreiter zeigen die richtige Wahl.|r Bei den Berufen standen alle Reiter im Akzent. Jetzt ist nur der gewählte markiert – und wenn das Spiel nicht eindeutig sagt, welcher es ist, keiner statt aller.",
            "|cff7C6CFFSuche nach Gruppe im neuen Stil.|r Der Dungeonbrowser als Kachel statt Metall und Marmor, die Kategorien mit schlichtem Rand und gedämpften Bildern, die Reiter rechts wie bei den Berufen.",
            "|cff7C6CFFFeinschliff an Questlog und Gilde.|r Suchfeld flach, braune Pfeilknöpfe und die goldenen Bildlaufleisten grau, das Wappen oben links an Gilde & Communitys weg.",
        },
    },
    {
        version = "6.6.2.1",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFWeintCodex auf Forever-Niveau.|r Die Navigation ist neu geordnet: oben steht, was beim Leveln hilft – Übersicht, Charakter, Lehrer, Dungeons, Gruppencheck. Schlachtzüge, Anmeldung und Kalender stehen darunter in einer eigenen Gruppe – weg ist nichts.",
            "|cff7C6CFFNeue Übersicht fürs Leveln.|r Oben deine Stufe, Erfahrung, Erholung und die Quests, die zur Abgabe bereit sind. Darunter: was du beim Lehrer noch nicht gelernt hast, deine Ausrüstung und die Dungeons, die zu deiner Stufe passen. Die Zahl lernbarer Zauber steht auch links am Lehrer.",
            "|cff7C6CFFLehrer rechnet mit.|r Oben in der Zauberliste steht die Rechnung: was jetzt lernbar ist, dein Gold, und was danach bleibt oder fehlt – dazu, für wie viele Zauber es reicht und was die nächsten zwei Stufen zusammen kosten. Preise werden rot, sobald dein Gold der Reihe nach nicht mehr reicht.",
            "|cff7C6CFFWeltkarte im neuen Stil.|r Karte & Questlog (M) als Kachel statt Metall und Pergament, die Leiste „Welt › …“ mit flachen Knöpfen. Die Karte selbst bleibt, wie sie ist. Einzeln abschaltbar unter Tooltip & Fenster.",
            "|cff7C6CFFBerufe und Gilde & Communitys im neuen Stil.|r Beide Fenster als Kachel statt Metall und Holz: Fortschrittsbalken flach, Berufssymbole mit schlichtem Rand, die Reiter am rechten Rand als kleine Kacheln – der gewählte im Akzent. Die Bilder der Berufe bleiben gedämpft sichtbar, fehlende Reagenzien bleiben rot.",
            "|cff7C6CFFAufschlüsselung der Schadensanzeige ausgebaut.|r Frei verschiebbar (Rechtsklick setzt sie zurück), dazu drei Ansichten: Zauber, Verlauf – Schaden oder Heilung je Sekunde über den Kampf als Säulen – und Auren: alle Buffs samt Essen und Fläschchen, so wie sie vor dem Kampf waren. Mit „Vergleich“ stehen zwei Spieler nebeneinander: Kennzahlen, Zauber, Verlauf und Auren.",
            "|cff7C6CFFWeicher Rand ums Charaktermodell.|r Der Hintergrund hinter deinem Charakter läuft an den Kanten weich in das Fenster aus, statt hart abzubrechen.",
            "|cff7C6CFFRänge direkt am Zauber.|r Klickst du in der Zaubertafel der Klickzauber auf einen Zauber mit mehreren Rängen, klappt am Symbol die Liste der Ränge auf – „Höchster Rang“ steigt mit, jeder andere bleibt fest. Zauber mit nur einem Rang liegen wie bisher sofort auf der Taste.",
        },
    },
    {
        version = "6.6.2.0",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFKlickzauber mit Rang.|r Unter der Zaubertafel wählst du für die belegte Taste einen Rang – zum Beispiel einen kleinen Heilzauber, der Mana spart. Ohne Wahl wirkt die Taste wie bisher den höchsten Rang und steigt mit, wenn du einen neuen lernst.",
        },
    },
    {
        version = "6.6.1.9",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFDeutlich weniger Speicher.|r Die Messung hat es gezeigt: fast neun Zehntel des Wegwerf-Speichers kamen vom Einblenden der Aktionsleisten bei Maus darüber – bei jedem Bild. Das ist behoben, und der Questpfeil rechnet nur noch fünfmal je Sekunde alles neu; dazwischen dreht er sich nur.",
        },
    },
    {
        version = "6.6.1.8",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFWeniger Speicher im Kampf.|r Erinnerungen, Schadensanzeige und Aktionsleisten fassen Ereignisse zusammen, die im Kampf dutzendfach je Sekunde kommen, statt jedes einzeln auszuwerten. /wcui speicher misst 30 Sekunden lang, welcher Teil wie viel Speicher belegt.",
        },
    },
    {
        version = "6.6.1.7",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFNur deine ausgewählten Buffs am Spielerrahmen.|r Über dem Spielerrahmen stehen klein die Buffs, die du im Abklingzeitmanager des Spiels auswählst (z. B. Schild, Inneres Feuer) – auch im Kampf. Alle Buffs, auch die von anderen, stehen wieder oben rechts. Einmal /wcui einrichten, dann neu laden.",
            "|cff7C6CFFTreffer und Heilung im Rahmen.|r Spieler- und Zielrahmen zeigen kurz, was gerade ankam: erlittener Schaden in kleinen roten Zahlen mit Minus, erhaltene Heilung grün mit Plus. Abschaltbar unter Einheitenrahmen → Allgemein.",
        },
    },
    {
        version = "6.6.1.6",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFBuffs am Spielerrahmen.|r Deine Buffs stehen direkt über deinem Spielerrahmen – auch im Kampf. Einmal /wcui einrichten, dann neu laden. Der Fokusrahmen rückt dafür nach links.",
            "|cff7C6CFFSchilde sichtbar, auch bei vollem Leben.|r Ein Schild liegt als blaue Fläche vom rechten Rand her über dem Lebensbalken von Spieler und Ziel.",
        },
    },
    {
        version = "6.6.1.5",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFAbklingzeiten wie eine WeakAura.|r Unter dem Charakter nur noch deine Fähigkeiten und wie lange ihre Wirkung läuft – kleiner, ohne doppelte Symbole und ohne lange Buffs wie Ausdauer. Einmal /wcui einrichten, dann neu laden; die Buff-Anzeigen des Spiels lassen sich im Bearbeitungsmodus wieder einschalten.",
        },
    },
    {
        version = "6.6.1.4",
        date    = "28.09.2026",
        notes   = {
            "|cff7C6CFFGespräche im WeintCodex-Stil.|r Questgeber, Gastwirte, Questtexte und Bücher stehen auf der dunklen Kachel statt auf Pergament, mit heller Schrift.",
            "|cff7C6CFFEinrichtung lässt deine Plätze in Ruhe.|r Deine WeintCodex-Rahmen bleiben, wo du sie hingezogen hast, und der Abklingzeitmanager behält die Plätze aus deinem bisherigen Layout. /wcui einrichten pruefen funktioniert jetzt, und die Questliste rutscht unter den Knopf „Issue Reporter“. Der eigene Zauberbalken passt zwischen Spieler- und Zielrahmen, und die Schadensanzeige steht wieder oben links. Die Questliste schließt rechts bündig mit der Minikarte ab (nach /wcui einrichten). Das Blinken bei automatischem Angriff und Schießen ist ein flaches Leuchten statt eines schiefen roten Rahmens.",
        },
    },
    {
        version = "6.6.1.3",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFEinrichtung stellt jetzt alles.|r Jeder Rahmen des Spiels bekommt seinen festen Platz – Aktionsleisten, Chat, Minikarte, Buffs, Questliste, Taschen, Menü, Gruppe –, egal was ein früheres Addon eingestellt hatte. Dazu Chatfenster zurück auf Allgemein und Kampflog, einige Spieleinstellungen und die eigenen Rahmen auf ihre Plätze. Einmal /wcui einrichten, neu laden, und /wcui einrichten pruefen zeigt, ob alles sitzt.",
        },
    },
    {
        version = "6.6.1.2",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFEinrichtung behält deine Leisten.|r Das Layout „WeintCodex“ baut jetzt auf deinem bisherigen Layout auf – Aktionsleisten, Questliste und alles andere bleiben, wo sie waren; nur Gruppe und Schlachtzug ändern sich. Wer schon eingerichtet hat: /wcui einrichten noch einmal ausführen.",
        },
    },
    {
        version = "6.6.1.1",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFEinrichtung mit einem Klick.|r Beim ersten Einloggen stellt WeintCodex die Oberfläche für dich ein – wie EllesmereUI: ein eigenes Layout „WeintCodex“ im Bearbeitungsmodus mit schlachtzugsartigen Gruppenrahmen an den richtigen Plätzen, dann einmal neu laden. Verschieben geht danach wie gewohnt. Jederzeit wieder mit /wcui einrichten oder unter Gruppenrahmen → Allgemein.",
        },
    },
    {
        version = "6.6.1.0",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFGruppenrahmen wie die eigenen Kacheln.|r Die Rahmen des Spiels tragen jetzt Klassenfarbe statt Grün, den Namen oben mittig, den Zustand in der Mitte, Grund, Rand und Schatten der Kacheln – die Überschrift „Gruppe“ und Blizzards Linien sind weg. HoTs, Buffs und Schilde zeigt weiter das Spiel. Tote und Getrennte bleiben grau.",
        },
    },
    {
        version = "6.6.0.9",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFGruppenrahmen mit HoTs, Buffs und Schilden.|r Die Gruppe und der Schlachtzug nutzen jetzt die Rahmen des Spiels im WeintCodex-Stil – nur sie zeigen HoTs, Buffs, Schilde und bannbare Debuffs auch im Kampf. Lage und Größe im Bearbeitungsmodus des Spiels; in der Gruppe dort „Schlachtzugsartige Gruppenrahmen“ einschalten. Die eigenen Kacheln gibt es weiter unter Gruppenrahmen → Rahmen.",
            "|cff7C6CFFKlickzauber auch auf den Rahmen des Spiels.|r Deine Belegung wirkt auf die neuen Gruppen- und Schlachtzugsrahmen genauso.",
        },
    },
    {
        version = "6.6.0.8",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFQuestpfeil: höher oder tiefer.|r Nennt das Spiel deine eigene Höhe, erkennt der Pfeil beim Bergauf- oder Bergabgehen, ob das Ziel über oder unter dir liegt – „Ziel ≈ 25 m höher“ und ein kleiner Pfeil nach oben oder unten. Ob dein Spiel die Höhe nennt, sagt /wcui pfeil.",
        },
    },
    {
        version = "6.6.0.7",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFKlickzauber.|r Zauber auf Maustasten legen und mit einem Klick auf einen Rahmen wirken – Gruppe, Schlachtzug, Spieler, Ziel –, ohne die Einheit erst anzuwählen. Taste wählen, Zauber aus deinem Zauberbuch anklicken – nichts tippen. Einstellen unter Gruppenrahmen → Klickzauber; die Belegung gilt je Klasse, und die Maus über einem Rahmen zeigt, was welche Taste tut.",
        },
    },
    {
        version = "6.6.0.6",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFEingehende Heilung an Spieler und Ziel.|r Wie in den Gruppenrahmen zeigt ein heller grüner Balken hinter dem Leben, wie weit gerade gewirkte Heilungen reichen, ein weißer dahinter die Schilde. Beides abschaltbar unter Einheitenrahmen → Allgemein.",
            "|cff7C6CFFErinnerung bei knapper Munition.|r Neue Regel „Munition knapp“: WeintCodex liest, was im Munitionsplatz steckt, und erinnert unter einer Menge, die du festlegst (ohne Angabe 200) – und wenn sie ganz verschossen ist. „Für meine Klasse“ legt sie beim Jäger gleich mit an.",
            "|cff7C6CFFErinnerung bei knappem Vorrat.|r Neue Regel „Vorrat knapp“ für jeden Gegenstand, den du nennst (Name oder ID): Tränke, Reagenzien, Essen – mit eigener Mindestmenge.",
        },
    },
    {
        version = "6.6.0.5",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFErinnerungen gelten je Klasse.|r Eine Regel gilt jetzt für die Klasse, auf der du sie anlegst – der Schlachtruf deines Kriegers erinnert deinen Jäger nicht mehr. Für Buffs, die andere geben, wählst du „Alle Klassen“. Regeln aus der Zeit davor gelten dort, wo der Charakter den Zauber kennt; fremde stehen blass mit „(hier aus)“ in der Liste.",
        },
    },
    {
        version = "6.6.0.4",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFAurenleisten wieder entfernt.|r Im Kampf gibt das Spiel Addons weder die Auren des Ziels noch deine eigenen heraus – die Leisten verschwanden genau dann, wenn du sie brauchst. Leisten mit Restzeit im Kampf bekommst du über die verfolgten Leisten des Abklingzeitmanagers; am Zielrahmen zeigen weiter die Symbole des Spiels deine Debuffs.",
        },
    },
    {
        version = "6.6.0.3",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFAurenleisten nur noch über deinem Spielerrahmen.|r Die Auren des Ziels hält das Spiel im Kampf vor Addons geheim – Leisten über dem Ziel blieben genau dann leer. Dort zeigen weiter die Symbole des Spiels deine Debuffs.",
            "|cff7C6CFFAurenleisten zeigen zuerst deine Buffs.|r Umschaltbar auf die Debuffs auf dir.",
        },
    },
    {
        version = "6.6.0.2",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFAurenleisten zeigen sich.|r Über Spieler- und Zielrahmen stehen die Leisten jetzt wirklich – mit Zaubername, Restzeit und einer Leiste, die mit der Zeit leerläuft. Die Einstellung „Weg“ bei den Auren spielt dafür keine Rolle mehr.",
        },
    },
    {
        version = "6.6.0.1",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFNeue Marke auf der Weltkarte.|r Eine Stecknadel mit pulsierendem Schein und Namensschild statt der kleinen Raute – auf Pergament und Gelände schnell zu finden.",
            "|cff7C6CFFZurück zum Codex, aufgeräumt.|r Oben in der Mitte der Karte steht eine Leiste im Stil des Codex: wer markiert ist, wo, und der Knopf zurück. Sie verdeckt keinen Knopf des Spiels mehr.",
            "|cff7C6CFFLehrer: Waffenkarte repariert.|r Stand, Kosten und „Karte“ stehen wieder in der Waffenkarte statt daneben.",
            "|cff7C6CFFErfahrung aus Quests im Balken.|r Ein grünes Stück zeigt, wie weit der Erfahrungsbalken käme, wenn du jetzt alle fertigen Quests abgibst; die Maus darüber nennt die Summe, deinen Stand danach – oder die nächste Stufe – und was alle Quests im Log zusammen bringen.",
            "|cff7C6CFFDein Name steht wieder auf dem Spielerrahmen.|r Beim Einloggen blieb er manchmal leer – jetzt zeichnet der Rahmen nach, bis das Spiel ihn kennt.",
            "|cff7C6CFFAurenleisten über Spieler- und Zielrahmen (Test).|r Leisten mit Restzeit wie bei ElvUI. Im Kampf gibt das Spiel Addons vermutlich keine Auren heraus – dann bleiben sie dort leer; bitte prüfen und /wcui auren schicken.",
            "|cff7C6CFFDer Questpfeil kennt die Höhe.|r In der Nähe nennt er den Höhenunterschied zum Ziel und ob es verdeckt ist – in einer Höhle, einem Gebäude oder hinter einem Hang. Eine Nadel steht genau am Ziel im Raum, oben am Berg oder unten am Höhleneingang.",
            "|cff7C6CFFKein Fehler mehr beim Umstellen der Questpriorität im Kampf.|r WeintCodex stellt die Weltkarte nicht mehr selbst ein und wählt keine Quest mehr für das Spiel aus – der Questpfeil merkt sich seine Wahl selbst. „Zurück zum Codex“ legt den Codex über die Karte; sie schließt du wie gewohnt mit Esc oder M. Im Kampf öffnet der Kartenknopf die Weltkarte nicht.",
        },
    },
    {
        version = "6.6.0.0",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFNeu: Lehrer.|r Was dir dein Klassenlehrer jetzt beibringt, was dafür noch fehlt, was in den nächsten Stufen kommt – und was das alles kostet. Unter Charakter in der Seitenleiste.",
            "|cff7C6CFFWaffenfertigkeiten mit Weg dorthin.|r Welche Waffen du lernen kannst und welcher Waffenmeister sie lehrt – ein Klick zeigt ihn auf der Weltkarte.",
            "|cff7C6CFFWas du kannst, sagt dein Spiel.|r Stufen und Kosten stammen aus Beta-Berichten und sind als unbestätigt gekennzeichnet; ob ein Zauber schon gelernt ist, fragt WeintCodex deinen Client.",
        },
    },
    {
        version = "6.5.1.2",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFDie Weltkarte liegt vorn.|r Zeigst du einen Questgeber auf der Karte, geht der Codex so lange zu – die Karte liegt nicht mehr dahinter.",
            "|cff7C6CFFZurück zum Codex mit einem Klick.|r Oben links auf der Karte bringt dich ein Knopf auf dieselbe Seite zurück, zum nächsten Questgeber.",
        },
    },
    {
        version = "6.5.1.1",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFJede Quest in ihrer eigenen Kachel.|r Im Dungeonkompendium ist auf einen Blick zu sehen, wo eine Quest endet und die nächste beginnt.",
            "|cff7C6CFFDer Kartenknopf fällt auf.|r „Questgeber auf der Karte zeigen“ ist jetzt ein Knopf mit Fläche und Rand statt einer kleinen Textzeile.",
        },
    },
    {
        version = "6.5.1.0",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFQuestgeber auf der Weltkarte.|r Unter einer Quest im Dungeonkompendium öffnet ein Klick die Weltkarte auf der richtigen Zone und markiert, wo die Quest beginnt – bei 33 Quests. Rechtsklick auf die Marke entfernt sie.",
            "|cff7C6CFFDie Lage ist unbestätigt.|r Sie stammt aus Beta-Berichten und folgt den bekannten Orten aus Classic; der Tooltip der Marke sagt das.",
        },
    },
    {
        version = "6.5.0.0",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFBeute im Dungeonkompendium.|r Für Hall of Thanes, Ragefire Chasm, Wailing Caverns, Ruins of Lordaeron, The Deadmines, Shadowfang Keep und Blackfathom Deeps zeigt jeder Boss, was er fallen lässt – mit dem Tooltip des Spiels und Umschalt+Klick in den Chat.",
            "|cff7C6CFFQuests zu jedem dieser Dungeons.|r Wo sie beginnen, was zu tun ist, wo man sie abgibt und was sie bringen – nur für deine Fraktion, die andere wird gezählt.",
            "|cff7C6CFFUnbestätigt, und so gekennzeichnet.|r Die Angaben stammen aus Beta-Berichten, nicht aus dem Client. Die Erfahrung ist ein beobachteter Wert; Namen und Werte der Gegenstände nennt dein Spiel selbst.",
            "|cff7C6CFFMehr Addon-Knöpfe im Sammelknopf der Minikarte.|r Auch Addons mit eigenem Kartenknopf kommen hinein, und Knöpfe, die ein Addon erst spät anlegt, ebenfalls. Fehlt trotzdem eines, zeigt /wcui addons, was gefunden wurde und was nur im Addon-Menü des Spiels steht.",
            "|cff7C6CFFDie Reiter Primär und Sekundär im Talentfenster sehen wieder aus wie Reiter.|r Sie trugen einen Rand mitten auf der Schrift statt ihrer Kachel.",
        },
    },
    {
        version = "6.4.1.8",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFKeine wandernden Balken mehr im Zauberbuch.|r Die dunkle Fläche hinter den Kategorie-Bildern ist weg – sie schaute seitlich heraus, wo ein Reiter breiter war als sein Bild.",
        },
    },
    {
        version = "6.4.1.7",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFKlassenbild im Zauberbuch ohne Balken.|r Die dunklen Streifen links und rechts am Klassen-Reiter sind weg; alle Kategorie-Bilder sind gleich zugeschnitten.",
        },
    },
    {
        version = "6.4.1.6",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFKategorien im Zauberbuch aufgeräumt.|r Die Bilder oben stoßen nicht mehr aneinander, der goldene Schein ist weg; die gewählte Kategorie trägt einen Rand im Akzent.",
        },
    },
    {
        version = "6.4.1.5",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFKlassenschein deutlicher.|r Oben in Charakterfenster, Zauberbuch und Talenten jetzt gut zu sehen statt nur zu ahnen.",
            "|cff7C6CFFReiter und Knöpfe ohne Gold.|r „Primär/Sekundär“ und „Änderungen anwenden“ als Kachel, der gewählte Reiter mit Rand im Akzent; Schließen- und Pfeilknöpfe grau statt rot und gelb. Das runde Symbol oben links im Talentfenster ist weg.",
            "|cff7C6CFFWerte lesbar.|r Im Charakterfenster läuft ein langer Name wie „Bewegungsgeschwindigkeit“ nicht mehr in die Zahl, er wird davor gekürzt.",
        },
    },
    {
        version = "6.4.1.4",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFStimmung statt Schwarz.|r Oben in Charakterfenster, Zauberbuch und Talenten ein Schein in deiner Klassenfarbe; die Landschaften hinter den Talentbäumen bleiben – gedämpft, damit Symbole und Schrift vorne stehen. Abschaltbar: /wcui → Tooltip & Fenster.",
            "|cff7C6CFFKein Goldschmuck mehr.|r Goldrahmen der Zauberbuch-Reiter, Ringe um die Spezialisierungen, Goldlinien und der Goldkasten der Talentpunkte sind weg. Was etwas anzeigt – gewählter Reiter, verfügbare und volle Talente – bleibt.",
        },
    },
    {
        version = "6.4.1.3",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFZauberbuch ohne Pergament, Talente ohne Landschaften.|r Große Hintergrundbilder beider Fenster verschwinden, darunter liegt die WeintCodex-Kachel. Symbole, Pfeile, Reiter und die farbigen Rahmen der Talente bleiben.",
        },
    },
    {
        version = "6.4.1.2",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFZauberbuch im WeintCodex-Stil.|r Kachel statt Pergament, Titel und Schrift hell, Zaubersymbole eckig mit dem Rand der Aktionsleisten statt der runden und goldenen Zierrahmen.",
        },
    },
    {
        version = "6.4.1.1",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager mit Luft.|r Die eckigen Symbole überlappten sich; jetzt bleiben 2 px zwischen ihnen, auch wenn du den Abstand im Bearbeitungsmodus änderst.",
            "|cff7C6CFFNeu-laden-Knöpfe ohne Fehlermeldung.|r Ein Klick auf „Neu laden“ meldete „hat versucht die geschützte Funktion RunMacroText() aufzurufen“ und lud nicht neu.",
        },
    },
    {
        version = "6.4.1.0",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFAbklingzeitmanager im WeintCodex-Stil.|r Eckige Symbole mit Rand wie auf den Aktionsleisten, ohne den runden Rahmen des Spiels, Abklingzahlen und Stapel in der WeintCodex-Schrift, flache Buff-Balken. Einstellungen: /wcui abklingzeiten (Reiter der Erinnerungen).",
            "|cff7C6CFFZählwerk und Zauberauswahl bleiben die des Spiels.|r Im Kampf nennt der Client Abklingzeiten und Buffs nur seinem eigenen Manager – ein nachgebauter bliebe dort leer.",
        },
    },
    {
        version = "6.4.0.4",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFSymbole am Zielrahmen einstellbar.|r Links- oder rechtsbündig, Abstand zum Rahmen und Größe – die Größe jetzt scharf statt hochskaliert. Einheitenrahmen → Ziel.",
        },
    },
    {
        version = "6.4.0.3",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFDebuffs über dem Zielrahmen – auch im Kampf.|r Der Zielrahmen zeigt jetzt die Symbole des Spiels, dieselben wie auf der Namensplakette. Die eigenen Symbole blieben im Kampf leer, weil der Client Auren dort nur an seine eigenen Symbole herausgibt. Umschalten und Größe: Einheitenrahmen → Ziel.",
        },
    },
    {
        version = "6.4.0.2",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFF„Für meine Klasse“ ergänzt nur noch.|r Selbst angelegte Regeln bleiben stehen; gibt es für deine Klasse keine Vorschläge, sagt der Knopf das, statt die Liste zu leeren.",
            "|cff7C6CFFKalender neben der Karte.|r Der Kalenderknopf verdeckt die Uhrzeit nicht mehr, er steht jetzt links in der Knopfspalte unter der Verfolgung.",
        },
    },
    {
        version = "6.4.0.1",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFErinnerungen direkt öffnen.|r /wcui erinnerungen springt sofort zu den Erinnerungen; läuft noch eine ältere Fassung, sagt der Befehl das.",
            "|cff7C6CFFVorschläge für deine Klasse repariert.|r „Für meine Klasse“ erkannte die Klasse nicht und schlug deshalb für niemanden etwas vor.",
        },
    },
    {
        version = "6.4.0.0",
        date    = "27.09.2026",
        notes   = {
            "|cff7C6CFFNeu: Erinnerungen.|r Was früher WeakAuras konnte, soweit das Spiel es heute noch erlaubt: WeintCodex erinnert dich vor dem Kampf an fehlende Buffs, an Waffen ohne (oder mit bald ablaufender) Verzauberung und an einen fehlenden Begleiter.",
            "|cff7C6CFFProcs und Abklingzeiten als Symbole.|r Eigene Buffs und Procs erscheinen groß über dem Cockpit, solange sie laufen; wichtige Fähigkeiten stehen darunter als Leiste mit Abklingzeit. Verschiebbar im Gestaltungsmodus.",
            "|cff7C6CFFDeine Regeln.|r Unter Erinnerungen → Regeln legst du selbst an, was beobachtet wird – Zauber mit Namen oder ID. „Für meine Klasse“ schlägt vor, was ohne Zauber geht (Waffe, Begleiter).",
            "|cff7C6CFFWas nicht geht, ehrlich:|r Im Kampf verschlüsselt das Spiel viele Werte. Symbole und Uhren zeigen, was es herausgibt; Erinnerungen ruhen dort, statt zu raten.",
        },
    },
    {
        version = "6.3.2.9",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFRollensymbole gut lesbar.|r Schild, Kreuz, Schwert und Krone in den Gruppenrahmen stehen jetzt größer auf einer kleinen dunklen Plakette, statt auf der Klassenfarbe unterzugehen; das Schwert ist kräftiger gezeichnet.",
        },
    },
    {
        version = "6.3.2.8",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFIm Dungeon nur seine Quests.|r Betrittst du einen Dungeon, zeigt die Questliste nur noch die Quests dieses Dungeons; beim Verlassen ist alles wieder wie vorher. Abschaltbar unter Questliste → „Nur Quests des Dungeons“.",
            "|cff7C6CFFQuestpfeil in Dungeons aus.|r In Dungeons, Schlachtzügen, auf Schlachtfeldern und in Arenen verschwindet der Pfeil – dort nennt das Spiel ohnehin keine Position. Draußen ist er sofort wieder da. Abschaltbar unter Questpfeil → „In Dungeons ausblenden“.",
        },
    },
    {
        version = "6.3.2.7",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFMarkierungen wirklich sichtbar.|r Totenkopf, Kreuz und Co. erscheinen jetzt an Namensplaketten, am Ziel-, Fokus- und Spielerrahmen und in der Gruppe – auch wenn der Client verschlüsselt, welche Markierung ein Gegner trägt.",
        },
    },
    {
        version = "6.3.2.6",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFMarkierungen an der Namensplakette.|r Totenkopf, Kreuz und die übrigen Zielmarkierungen stehen oben rechts an der Plakette (Größe und Lage unter Namensplaketten → Texte). Verschlüsselt der Client die Markierung, zeigt WeintCodex an derselben Stelle die Markierung des Spiels.",
            "|cff7C6CFFDeine Bedrohung an der Namensplakette.|r Rechts neben dem Balken steht in Prozent, wie viel Bedrohung du auf diesem Gegner hast – 100 % heißt: du hast die Aggro. Gelb kurz davor, rot mit Aggro; als Tank grün, solange du sie hältst. Nur im Kampf und solange du auf seiner Liste stehst. Einstellbar unter Namensplaketten → Farben → Bedrohung.",
        },
    },
    {
        version = "6.3.2.5",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFAuf wen der Gegner zaubert.|r Der Zauberbalken auf Namensplaketten, am Ziel- und am Fokusrahmen nennt rechts das Ziel des Zaubers: „» Dich“ in Rot, wenn er auf dich geht, andere Spieler in ihrer Klassenfarbe. Wechselt der Gegner mitten im Zauber das Ziel, wechselt die Anzeige mit. Abschaltbar bei den Zauberbalken der Plaketten und Rahmen.",
        },
    },
    {
        version = "6.3.2.4",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFGruppenrahmen mit mehr Einblick.|r Eingehende Heilung als heller grüner Balken hinter dem Leben, Schilde als weißer Balken, ein Rollensymbol (Schild, Kreuz, Schwert) und eine Krone beim Gruppenleiter.",
            "|cff7C6CFFBereitschaftscheck im Rahmen.|r Haken, Kreuz oder „?“ mitten im Knopf; das Ergebnis bleibt ein paar Sekunden stehen.",
            "|cff7C6CFFTreffer und Wiederbelebung.|r Wer getroffen wird, blitzt kurz rot auf; wer gerade wiederbelebt oder beschworen wird, steht unter dem Namen. Alles einzeln abschaltbar unter Gruppenrahmen → Allgemein.",
        },
    },
    {
        version = "6.3.2.3",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFKein Lua-Fehler mehr in der Gruppe.|r Wechselte ein Gruppenmitglied oder dessen Begleiter die Fraktion, meldeten die Namensplaketten einen Fehler („unit tokens are not allowed“). Behoben.",
        },
    },
    {
        version = "6.3.2.2",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFF„zZ“ statt Mond.|r Beim Ausruhen im Gasthaus oder in der Stadt zeigt der Spielerrahmen jetzt ein schlichtes „zZ“.",
        },
    },
    {
        version = "6.3.2.1",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFKampf und Ruhe am Spielerrahmen.|r Oben links am Rahmen: gekreuzte Schwerter im Kampf (leicht pulsierend), eine Mondsichel beim Ausruhen im Gasthaus oder in der Stadt. Abschaltbar unter Einheitenrahmen → Spieler.",
            "|cff7C6CFFDeine Stufe im Spielerrahmen.|r Vor dem Namen, wie beim Ziel.",
            "|cff7C6CFFEingabezeile wirklich erst mit Enter.|r Die halbdurchsichtige Leiste unter dem Chat ist weg, solange du nicht schreibst; dort steht die Infozeile.",
        },
    },
    {
        version = "6.3.2.0",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFDebuffs mittig und rechts über der Plakette.|r Bei „mittig“ standen die Symbole des Spiels unter der Namensplakette; jetzt stehen sie darüber, über dem Namen.",
            "|cff7C6CFFEingabezeile erst mit Enter.|r Die Zeile zum Schreiben erscheint erst, wenn du Enter drückst, und verschwindet danach wieder; darunter bleibt die Infozeile frei. Abschaltbar unter Chat → Eingabezeile.",
            "|cff7C6CFFHaltungsleiste passt sich an.|r Sie ist so breit wie die Haltungen deiner Klasse und wächst mit, wenn du eine neue lernst – keine leere Fläche mehr neben zwei Knöpfen. Größe, Abstand, Anordnung, Fläche und „nur bei Maus“ stellst du wie bei jeder Leiste unter Aktionsleisten → Leisten → „Haltungen“ ein.",
        },
    },
    {
        version = "6.3.1.9",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFName in der Namensplakette.|r Unter Namensplaketten → Texte → „Name steht“: über der Plakette, im Balken links mit Stufe davor oder im Balken mittig. Die Textplätze darunter lassen sich weiter einzeln belegen, neu auch mit „Stufe und Name“.",
            "|cff7C6CFFDebuffs links, mittig oder rechts.|r Unter Namensplaketten → Auren → Ausrichtung. Bei den Symbolen des Spiels ist das ein Versuch – /wcui auren sagt, ob das Spiel es annimmt.",
            "|cff7C6CFFLeere Aktionsplätze sichtbar.|r Die Plätze einer Leiste stehen jetzt auch leer dezent da, nicht erst beim Ziehen eines Zaubers. Wie bisher einstellbar unter Aktionsleisten → Leere Plätze.",
        },
    },
    {
        version = "6.3.1.8",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFReiter rechts am Charakterfenster im neuen Stil.|r Kleine Kacheln statt Goldrahmen, der gewählte mit Rand im Akzent, unter der Maus heller.",
            "|cff7C6CFFRuf und Fertigkeiten ohne Holz.|r Die Balken sind flach mit feinem Rand, die Trennlinien zwischen den Spalten und über den Listen sind weg.",
            "|cff7C6CFF/wcui fenster sagt mehr.|r Die Ausgabe nennt jetzt die Fassung von WeintCodex, wie oft das Fenster gestaltet wurde, und markiert Bilder, die eigentlich weg sein sollten.",
        },
    },
    {
        version = "6.3.1.7",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFCharakterfenster auch innen im neuen Stil.|r Holz- und Steinhintergründe, der Klassenhintergrund hinter den Werten, die Holzbalken der Kopfzeilen, die Streifen hinter den Werten und die Metallrahmen der Ausrüstungsplätze sind weg; die Plätze sind flach mit feinem Rand wie die Aktionsknöpfe. Die Bühne des Modells bleibt.",
        },
    },
    {
        version = "6.3.1.6",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFCharakterfenster im neuen Stil.|r Das Fenster hinter Taste C – mit Ruf, Fertigkeiten, PvP und Abzeichen – steht auf einer Kachel statt auf Holz und Metall, ohne das runde Porträt, der Titel in der Schrift der Oberfläche. Erste Stufe: die Hülle; das Innere folgt.",
            "|cff7C6CFFTageszeit in jeder Ecke.|r Unter Minikarte wählst du, ob die Tageszeit unten rechts, unten links, oben rechts oder oben links in der Karte sitzt.",
            "|cff7C6CFFAddon-Knöpfe hell, zweiter Anlauf.|r Die Knöpfe anderer Addons froren ihre Zeichenebene ein und blieben so unter der dunklen Kachel; jetzt liegen sie darüber.",
            "|cff7C6CFFNeu: /wcui fenster.|r Maus über ein Fenster halten und abschicken: Der Chat nennt die größten Bilder darin.",
        },
    },
    {
        version = "6.3.1.5",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFNeuer Erfahrungsbalken.|r Schmal, im Stil der Oberfläche, mit erholter Erfahrung als blasser Verlängerung. Auf Höchststufe zeigt er den beobachteten Ruf. Die goldene Leiste des Spiels ist weg.",
            "|cff7C6CFFNur bei Maus darüber.|r Der Balken kann unsichtbar bleiben, bis die Maus darauf zeigt; die Zahlen stehen wahlweise immer, bei Maus darüber oder nie im Balken.",
            "|cff7C6CFFTempo je Stunde.|r Die Maus über dem Balken zeigt Werte, was bis zur nächsten Stufe fehlt, erholte Erfahrung und – sobald in dieser Sitzung Erfahrung dazukam – Erfahrung je Stunde samt Schätzung bis zum Aufstieg. Einstellbar unter Aktionsleisten → Erfahrung.",
        },
    },
    {
        version = "6.3.1.4",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFKeine Namensplakette mehr am falschen Gegner.|r Manchmal blieb eine Plakette eingefroren stehen – mit Namen, Leben und Zielleuchten eines anderen Gegners – und wanderte an den nächsten. Das ist behoben.",
            "|cff7C6CFFTageszeit unten rechts in der Minikarte.|r Die Sonne heißt in diesem Client anders als in allen bisherigen; jetzt wird sie gefunden und sitzt über dem Gebietsstreifen.",
            "|cff7C6CFFQuestliste ganz ohne Fläche.|r Deckkraft 0 % unter Questliste blendet die Fläche samt Rand und Schatten aus.",
            "|cff7C6CFFAddon-Knöpfe und Chat-Reiter.|r Addon-Knöpfe in der Kachel des Sammelknopfs bleiben voll deckend, und die Reiterzeile des Chats liegt eine Schicht über dem Chatfenster. /wcui maus nennt jetzt auch Texte, Farbflächen und die Deckkraft unter dem Zeiger.",
        },
    },
    {
        version = "6.3.1.3",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFDie Chat-Reiter sind wieder zu sehen.|r Die dunkle Fläche des Chats lag über „Allgemein“ und „Kampflog“ und hat sie fast ganz verdeckt; jetzt liegt sie darunter.",
            "|cff7C6CFF/wcui maus sieht mehr.|r Neben den Rahmen, die auf die Maus reagieren, nennt der Befehl jetzt auch Bilder und Rahmen ohne Mausklick unter dem Zeiger, samt Bilddatei.",
        },
    },
    {
        version = "6.3.1.2",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFAddon-Knöpfe in voller Helligkeit.|r In der aufgeklappten Kachel des Sammelknopfs lagen die Knöpfe hinter deren dunkler Fläche; jetzt liegen sie darüber.",
            "|cff7C6CFFTageszeit wird breiter gesucht.|r Heißt sie in diesem Client anders als erwartet, findet WeintCodex sie jetzt auch über die Rahmen an der Minikarte.",
            "|cff7C6CFFNeu: /wcui maus.|r Maus über ein Ding am Bildschirm halten und /wcui maus abschicken: Der Chat nennt Name, Elternrahmen und Anker aller Rahmen darunter.",
        },
    },
    {
        version = "6.3.1.1",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFEin Knopf für alle Addons an der Minikarte.|r Unten links neben der Minikarte sitzt ein Knopf mit neun Punkten; ein Klick klappt alle Addon-Knöpfe in einer Kachel auf, ein zweiter klappt sie wieder zu. Kartenmarkierungen anderer Addons (Wegpunkte, Fundorte) bleiben auf der Karte. Abschaltbar unter Minikarte → „Addon-Knöpfe sammeln“.",
            "|cff7C6CFFTageszeit unten rechts.|r Die Tageszeit-Sonne (zugleich der Kalender) steht unten rechts in der Karte, über dem Gebietsstreifen.",
            "|cff7C6CFFGenauere Chat-Prüfung.|r /wcui chat nennt jetzt auch Textfarbe, laufende Blendanimationen und ob die Andockleiste ihre Reiter abschneidet.",
        },
    },
    {
        version = "6.3.1.0",
        date    = "26.09.2026",
        notes   = {
            "|cff7C6CFFMinikarte: alle Knöpfe neben die Karte.|r Die Tageszeit-Sonne und Knöpfe anderer Addons lagen mitten auf der Karte, weil sie auf keiner festen Liste standen. Jetzt kommt jeder kleine Knopf auf oder an der Karte in die Spalte links daneben – reicht die Höhe nicht, in eine zweite Spalte.",
            "|cff7C6CFFChat-Prüfung.|r /wcui chat schreibt in den Chat, was WeintCodex über Chatfenster, Reiter, Knöpfe und Eingabezeile sieht. Die Reiter blieben im Beta-Test unsichtbar, und ohne diese Auskunft wäre jeder weitere Versuch geraten.",
        },
    },
    {
        version = "6.3.0.9",
        date    = "25.09.2026",
        notes   = {
            "|cff7C6CFFChat: Reiter sichtbar, keine Bildlaufleiste.|r Die Reiter sind wieder zu sehen – die WeintCodex-Fläche lag über ihnen statt darunter. Die halbdurchsichtige Bildlaufleiste und der Pfeil nach unten am rechten Rand sind weg; blättern geht mit dem Mausrad (abschaltbar).",
            "|cff7C6CFFTooltip im neuen Design.|r Die Hinweisfenster sind eine Kachel wie der Rest der Oberfläche. Spielernamen stehen in Klassenfarbe, der Rand leuchtet in Klassenfarbe bzw. bei Gegenständen ab „selten“ in ihrer Qualität, der Lebensbalken ist flach und angedockt. Einstellbar unter Allgemein → Tooltip.",
            "|cff7C6CFFMinikarte ohne leeren Platz.|r Die Karte rückt nach oben, wo die ausgeblendete Kopfleiste des Spiels stand. Eine zweite Koordinatenzeile, die nicht von WeintCodex stammt, wird ausgeblendet.",
        },
    },
    {
        version = "6.3.0.8",
        date    = "25.09.2026",
        notes   = {
            "|cff7C6CFFDer Zauberbalken im neuen Kleid.|r Der Zaubername steht wieder da (das Spiel lieferte einen leeren Anzeigetext). Der eigene Zauberbalken in der Mitte ist größer (20 px hoch, 240 breit, einstellbar), das Symbol steht abgesetzt mit eigenem Rand, eine helle Kante läuft am Ende der Füllung mit, und rot am Ende zeigt die Latenz: ab da darfst du den nächsten Zauber schon drücken.",
            "|cff7C6CFFMikromenü und Taschenleiste nur bei Maus darüber.|r Unter Aktionsleisten → Anordnung stellst du beide auf „Nur bei Maus darüber“: unsichtbar, bis die Maus in die Nähe kommt, dann blenden sie weich ein. Anklicken geht auch unsichtbar.",
        },
    },
    {
        version = "6.3.0.7",
        date    = "25.09.2026",
        notes   = {
            "|cff7C6CFFSchadensanzeige: Aufschlüsselung wie bei Details.|r Klick auf einen Namen in der Schadensanzeige öffnet daneben ein eigenes Fenster: Gesamt, je Sekunde, Anteil und Rang, darunter jeder Zauber mit Balken, Summe, Wert je Sekunde und Anteil. Oben schaltest du zwischen Schaden, Heilung und erlittenem Schaden desselben Spielers um, die Pfeile blättern zum nächsten. Es läuft im Kampf live mit; Esc oder ein zweiter Klick schließt.",
            "|cff7C6CFFDer Chat im neuen Kleid.|r Die Reiter bleiben sichtbar – das Spiel hatte sie trotz Einstellung ausgeblendet. Unter dem Chat steht eine Infozeile wie bei ElvUI: Uhrzeit, Gold, freie Taschenplätze, Haltbarkeit, Bildrate und Latenz; beim Schreiben liegt die Eingabezeile darüber. Klick auf die Uhrzeit öffnet den Kalender, auf Gold oder Taschen die Taschen.",
            "|cff7C6CFFTaschenleiste im Stil der Aktionsleisten.|r Die Taschenplätze unten rechts sind flach mit feinem Rand und stehen auf einer Fläche, wie die Aktionsleisten – die goldenen Rahmen sind weg.",
        },
    },
    {
        version = "6.3.0.6",
        date    = "25.09.2026",
        notes   = {
            "|cff7C6CFFAktionsleisten verschiebst du wieder im Bearbeitungsmodus des Spiels.|r Das Spiel stapelt Leiste 2, Haltungs- und Begleiterleiste auch im Kampf selbst neu, etwa wenn dein Begleiter verschwindet – nachdem WeintCodex die Leisten verschoben hatte, blockierte das Spiel diesen eigenen Schritt und meldete einen Fehler. Verschieben geht jetzt nur noch im Bearbeitungsmodus des Spiels (Esc → Bearbeitungsmodus); dort verschobene Leisten lässt das Spiel an ihrem Platz. Größe, Abstand, Reihen und Anzahl der Knöpfe stellst du weiter unter Aktionsleisten → Leisten ein.",
        },
    },
    {
        version = "6.3.0.5",
        date    = "25.09.2026",
        notes   = {
            "|cff7C6CFFVerschobene Aktionsleisten bleiben, wo du sie hinstellst.|r Leiste 2 und 3 stehen im Spiel in einem Bereich, den das Spiel selbst ordnet, sobald sich unten etwas ändert – etwa die Erfahrungsleiste. Dabei rückte es eine verschobene Leiste alle paar Minuten ein Stück zur Seite. Jetzt kommt sie jedes Mal sofort an ihren Platz zurück.",
        },
    },
    {
        version = "6.3.0.4",
        date    = "25.09.2026",
        notes   = {
            "|cff7C6CFFAktionsleisten einstellen wie bei EllesmereUI.|r Unter Oberfläche → Aktionsleisten → Leisten stellst du für jede Leiste Symbolgröße, Abstand, Knöpfe je Reihe und Anzahl ein, dazu die Fläche und „Nur bei Maus darüber“. Verschieben geht im Gestaltungsmodus, ein Doppelklick auf eine Leiste öffnet ihre Einstellungen, Rechtsklick gibt sie dem Bearbeitungsmodus des Spiels zurück. Leisten ohne belegten Knopf bekommen keine leere Fläche mehr.",
        },
    },
    {
        version = "6.3.0.3",
        date    = "25.09.2026",
        notes   = {
            "|cff7C6CFFJede Aktionsleiste steht auf einer eigenen Fläche.|r Eine dunkle Kachel mit feinem Rand hinter den Knöpfen, die jeder Anordnung aus dem Bearbeitungsmodus folgt. Tastenkürzel oben rechts, Stapelzahl unten rechts, die Blätterpfeile neben Leiste 1 sind weg (Umblättern weiter mit Umschalt+Mausrad). Beides unter Aktionsleisten → Leisten abschaltbar.",
            "|cff7C6CFFKeine Auren-Prüfung mehr im Chat.|r Die Debuffs auf den Plaketten sind bestätigt; /wcui auren gibt die Auskunft weiter auf Wunsch und sagt ehrlich „nicht messbar“, wo das Spiel die Symbole geheim hält.",
        },
    },
    {
        version = "6.3.0.2",
        date    = "25.09.2026",
        notes   = {
            "|cff7C6CFFAktionsleisten mit einem Rahmen.|r Der innere Rahmen des Spiels um jedes Symbol bleibt weg – das Spiel hatte ihn bei jedem Aktualisieren neu gesetzt. Das Symbol füllt den Knopf, darum liegt nur noch eine feine Kante.",
            "|cff7C6CFF/wcui auren funktioniert wieder.|r Die Auren-Prüfung brach an Werten ab, die das Spiel geheim hält, und schrieb dabei Lua-Fehler – jetzt steht dort „?“.",
        },
    },
    {
        version = "6.3.0.1",
        date    = "25.09.2026",
        notes   = {
            "|cff7C6CFFDebuffs stehen an ihrem Platz, ohne Lua-Fehler.|r Die Debuff-Symbole der Plakette des Spiels bleiben, wo das Spiel sie hinsetzt – WeintCodex blendet nur den Rest der Spielplakette aus. Der weiße Balken über dem Namen und der Fehler „Can't measure restricted regions“ sind weg.",
        },
    },
    {
        version = "6.3.0.0",
        date    = "25.09.2026",
        notes   = {
            "|cff7C6CFFDer Zielrahmen ist beim Anklicken sofort gefüllt.|r Manchmal erschien er als weißer Balken ohne Namen – er wurde sichtbar, bevor er seine Werte bekam.",
            "|cff7C6CFFDebuffs auf den Namensplaketten kommen jetzt vom Spiel selbst.|r WeintCodex hängt die Debuff-Symbole der Plakette des Spiels an die eigene Plakette. Die eigenen Symbole bleiben unter Namensplaketten → Auren wählbar. Beim ersten Kampf mit einem Ziel schreibt WeintCodex einmal eine kurze Auren-Prüfung in den Chat – ein Screenshot davon hilft bei der Fehlersuche.",
            "|cff7C6CFFDer Chat ist eine ruhige Fläche.|r Reiterzeile oben mit feiner Linie, die Reiter bleiben sichtbar, die Knöpfe des Spiels stehen klein rechts in der Reiterzeile, die Eingabezeile sitzt bündig darunter.",
            "|cff7C6CFFDie Schadensanzeige kann mehr.|r Klassensymbole, Anteil in Prozent, deine eigene Zeile immer sichtbar und markiert, Maus über einer Zeile zeigt die Zauber dieses Spielers, und der Zeitraum schaltet auch auf frühere Kämpfe. Die unsinnige Kampfdauer („70889:57“) ist weg.",
            "|cff7C6CFFRahmen verschieben im Gestaltungsmodus.|r Das Einstellungsfenster schließt sich von selbst, oben erscheint eine Leiste mit Testdaten, Raster, Einrasten, Zurücksetzen und „Fertig“. Rahmen anklicken, mit den Pfeiltasten genau schieben (Umschalt: 8), Doppelklick öffnet seine Einstellungen, Esc beendet – und das Fenster ist wieder da.",
            "|cff7C6CFFAktionsleisten ohne leere Kästen.|r Leere Plätze sind weg und erscheinen nur, wenn du einen Zauber ziehst. Flache Hervorhebung, ein leichter Schatten am Symbol, die Abklingzahl in der WeintCodex-Schrift, kein Reichweitenpunkt mehr.",
        },
    },
    {
        version = "6.2.0.0",
        date    = "24.09.2026",
        notes   = {
            "|cff7C6CFFDebuffs: WeintCodex hilft sich jetzt selbst.|r Nennt das Spiel Auren am Gegner und die Symbole erscheinen trotzdem nicht, liest WeintCodex sie selbst und sagt es einmal im Chat. /wcui auren zeigt mit einem Gegner als Ziel, was das Spiel meldet und was davon zu sehen ist; unter Namensplaketten → Auren lässt sich der Weg auch von Hand wählen.",
            "|cff7C6CFFSpieler- und Zielrahmen reagieren wie die Plaketten.|r Die Maus hellt sie auf, fehlendes Leben ist dunkel in der Balkenfarbe, und die Stufe des Ziels steht in der Farbe ihrer Schwierigkeit, Elite mit „+“. Ein Porträt ohne Modell zeigt das Bild statt eines schwarzen Kästchens.",
            "|cff7C6CFFKombopunkte als fünf einzelne Segmente|r mittig unter der Figur.",
            "|cff7C6CFFKurze Tastenkürzel auf den Aktionsknöpfen:|r „M4“ statt „Maustaste 4“, „S1“ statt „s-1“.",
            "|cff7C6CFFDie Schadensanzeige ist so hoch wie ihr Inhalt.|r Keine leere schwarze Fläche mehr unter einer einzigen Zeile.",
            "|cff7C6CFFHinrichtungsmarke auf Wunsch:|r ein fester Strich im Plakettenbalken zeigt, ab wann Hinrichten wirkt (Namensplaketten → Allgemein).",
        },
    },
    {
        version = "6.1.0.0",
        date    = "24.09.2026",
        notes   = {
            "|cff7C6CFFDie Oberfläche hat ein neues Gesicht.|r Balken mit leichtem Glanz, weiche Schatten statt harter Kanten und eine schmale Schrift, die Namen und Zahlen mehr Platz lässt.",
            "|cff7C6CFFNamensplaketten, die auf dich reagieren.|r Die Maus hellt eine Plakette auf, dein Ziel leuchtet und trägt Marken links und rechts, alle anderen treten zurück. Fehlendes Leben ist dunkel in der Farbe des Gegners statt schwarz.",
            "|cff7C6CFFSpieler und Ziel stehen spiegelbildlich um die Bildschirmmitte.|r Kombopunkte und dein Zauberbalken liegen mittig darunter, die Gruppe links neben dir, die Schadensanzeige unten rechts.",
            "|cff7C6CFFAußerhalb des Kampfes wird es ruhig.|r Ohne Ziel und bei vollem Leben treten Spielerrahmen und Leisten zurück. Ein Ziel, ein Treffer oder die Maus holen sie sofort zurück – einstellbar unter /wcui, Reiter „Ruhe und Kampf“.",
            "|cff7C6CFFTestmodus: alles auf einen Blick.|r /wcui test zeigt Ziel, Fokus, eine Beispielgruppe, Zauberbalken und Schadensanzeige mit Beispielwerten – ohne Gruppe und ohne Kampf.",
        },
    },
    {
        version = "6.0.0.6",
        date    = "24.09.2026",
        notes   = {
            "|cff7C6CFFDebuffs auf Namensplaketten und am Zielrahmen sollten jetzt erscheinen.|r Bisher blieben sie unsichtbar. Klappt es noch nicht, meldet WeintCodex im Chat einmal, woran es scheitert – unter /wcui → Namensplaketten → Auren steht dasselbe.",
            "|cff7C6CFFDie Questliste ohne goldenes Banner.|r Kopfzeilen hell in der Schrift von WeintCodex, dahinter die dunkle Fläche.",
            "|cff7C6CFFChatreiter lesbar.|r Die Namen werden nicht mehr abgeschnitten, der aktive Reiter ist hell und unterstrichen.",
            "|cff7C6CFFDer Questpfeil steht ganz oben.|r Er lag mitten in den roten Fehlermeldungen des Spiels.",
            "|cff7C6CFFAufgeräumte Minikarte.|r Tageszeit-Symbol und WeintCodex-Knopf stehen mit den anderen Knöpfen in der Spalte links, statt auf der Karte zu liegen.",
            "|cff7C6CFFEnergie ist gelb.|r Die Kraftleiste nahm bei manchen Klassen die falsche Farbe. Leere Aktionsplätze sind nur noch angedeutet.",
        },
    },
    {
        version = "6.0.0.5",
        date    = "24.09.2026",
        notes   = {
            "|cff7C6CFFKeine Fehlermeldung „Font not set“ mehr beim Angreifen.|r Sie kam, wenn ein Gegner schon zauberte, während seine Namensplakette erschien.",
            "|cff7C6CFFDer Questpfeil ist dreidimensional und zeigt mit der Farbe, wie gut du liegst.|r Grün geradeaus, gelb quer, rot in die falsche Richtung. Als Geist zeigt er von selbst zu deiner Leiche, und nach dem Abgeben wählt er die nächstgelegene Quest aus deinem Questlog – wenn du willst, schon sobald die Ziele erfüllt sind.",
            "|cff7C6CFFDie Schadensanzeige kann bis zu vier Fenster.|r Jedes mit eigener Messart und eigenem Zeitraum, dazu Kampfdauer in der Kopfzeile und Knöpfe für neues Fenster, Leeren und Einstellungen. Pro Sekunde steht jetzt eine runde Zahl statt vieler Nachkommastellen.",
            "|cff7C6CFFNamensplaketten zeigen deinen Questfortschritt und die Restzeit deiner Debuffs.|r Gehört ein Gegner zu einer deiner Quests, steht links vom Namen, wie weit du bist, etwa „8/10“. Über jedem Debuff-Symbol stehen die verbleibenden Sekunden.",
            "|cff7C6CFFSpieler, Ziel und Fokus zeigen ein Porträt.|r Als 3D-Modell oder Bild, einstellbar je Rahmen; beim Ziel rechts, gespiegelt zum Spieler.",
            "|cff7C6CFFMinikarte und Chat aufgeräumt.|r Koordinaten und Uhrzeit oben in der Karte, das Gebiet unten; die Knöpfe des Spiels stehen bei Karte und Chat in einer Spalte am Rand. Der aktive Chatreiter ist hell und unterstrichen.",
            "|cff7C6CFFMikromenü unten links, Taschenleiste unten rechts, die Questliste auf eigener Fläche.|r Jeweils abschaltbar, wenn du die Anordnung des Spiels behalten willst.",
        },
    },
    {
        version = "6.0.0.4",
        date    = "24.09.2026",
        notes   = {
            "|cff7C6CFFGruppen- und Schlachtzugsrahmen erscheinen.|r Beim Einloggen brach ihr Aufbau mit einer Fehlermeldung ab.",
            "|cff7C6CFFDie Schadensanzeige öffnet sich.|r Ihr Fenster brach beim Aufbau ab, und im Chat stand eine Fehlermeldung.",
            "|cff7C6CFFDie Taschen zeigen ihre Gegenstände.|r Die Plätze standen da, aber leer. Unten im Fenster steht jetzt, wie viele Plätze belegt sind.",
            "|cff7C6CFFDer Chat bekommt seinen Stil wirklich.|r Sein Umbau brach beim Start ab; die Knöpfe am Rand und die Rahmen der Reiter blieben stehen.",
            "|cff7C6CFFÜber der Minikarte stehen Gebiet und Uhrzeit nur noch einmal.|r Die Kopfleiste des Spiels verschwindet, solange die eigenen Texte an sind.",
        },
    },
    {
        version = "6.0.0.3",
        date    = "24.09.2026",
        notes   = {
            "|cff7C6CFFDie WeintCodex-Oberfläche ist jetzt für alle eingeschaltet.|r Der Forever-Client speichert Addon-Einstellungen derzeit nicht über ein Neuladen hinweg – eine Wahl „an“ oder „aus“ wäre danach vergessen. Sobald er wieder speichert, wird sie wieder freiwillig. Einzelne Teile schaltest du mit /wcui ab.",
            "|cff7C6CFFGruppen- und Schlachtzugsrahmen im Stil von WeintCodex.|r Klassenfarbe, Name, Leben in Prozent oder fehlendes Leben, abgeblendet außer Reichweite, roter Rand bei Aggro und die Debuffs, die du bannen kannst.",
            "|cff7C6CFFDebuffs über gegnerischen Plaketten, und freundliche Plaketten.|r Deine Debuffs stehen über dem Gegner; Freunde zeigen ihren Namen in Klassenfarbe. In Dungeons und Schlachtzügen bleiben die freundlichen Plaketten die des Spiels – das Spiel sperrt sie dort für Addons.",
            "|cff7C6CFFAktionsleisten, Minikarte und Chat im Stil von WeintCodex.|r Flache Knöpfe mit feinem Rand und roter Schicht außer Reichweite; eine eckige Minikarte mit Mausrad-Zoom, Koordinaten und Uhrzeit; Chatfenster mit eigener Schrift, ruhigem Hintergrund und schlichter Eingabezeile.",
            "|cff7C6CFFAlle Taschen in einem Fenster.|r Suche, Sortieren, Gold, Gegenstandsstufe auf Ausrüstung und Rand in Qualitätsfarbe. Benutzen, Anlegen und Verkaufen funktionieren wie gewohnt.",
            "|cff7C6CFFEine Schadensanzeige.|r Schaden, Heilung, erlittener Schaden, Unterbrechungen, Bannungen und Tode, für den laufenden Kampf oder die ganze Sitzung – gemessen vom Spiel selbst.",
            "|cff7C6CFFOptionen, die von Haus aus an sind, lassen sich jetzt ausschalten.|r Vorher sprangen sie beim nächsten Lesen wieder auf „an“.",
        },
    },
    {
        version = "6.0.0.2",
        date    = "24.09.2026",
        notes   = {
            "|cff7C6CFFDie Frage zur WeintCodex-Oberfläche kommt nach einem Neuladen nicht mehr wieder.|r Sie erscheint nur noch beim Einloggen. Vorher konnte sie nach „Ja, verwenden“ und „Jetzt neu laden“ in einer Schleife wiederkehren.",
            "|cff7C6CFFWeintCodex sagt dir, wenn der Client nicht gespeichert hat.|r Die Forever-Beta speichert Addon-Einstellungen beim Neuladen nicht immer. Passiert das, steht es im Chat – und unter Einstellungen → Diagnose steht, ob das letzte Neuladen gespeichert hat.",
        },
    },
    {
        version = "6.0.0.1",
        date    = "24.09.2026",
        notes   = {
            "|cff7C6CFF„Jetzt neu laden“ funktioniert auf Forever.|r Der Knopf nach der Frage zur WeintCodex-Oberfläche und der im Einstellungsfenster meldeten vorher nur, dass eine geschützte Funktion blockiert wurde – jetzt laden sie neu.",
            "|cff7C6CFFAuch „Synchronisation starten“ und „Anmeldungen abrufen“ laden wieder neu.|r Beide Knöpfe hatten denselben Fehler.",
        },
    },
    {
        version = "6.0.0.0",
        date    = "24.09.2026",
        notes   = {
            "|cff7C6CFFWeintCodex bringt jetzt ein eigenes Interface mit – ganz freiwillig.|r Namensplaketten und Einheitenrahmen im Stil von WeintCodex, einstellbar in einem eigenen Fenster (/wcui). Beim ersten Einloggen fragt WeintCodex, ob du es verwenden möchtest; bei „Nein“ bleibt alles, wie das Spiel es zeigt, und du kannst es jederzeit in den Einstellungen unter „Oberfläche“ nachholen.",
            "|cff7C6CFFGegnerische Namensplaketten zeigen auf einen Blick, woran du bist.|r Farbe nach Lage (im Kampf, noch nicht im Kampf, neutral, von anderen markiert, Boss, Elite), die Stufe links, das Leben rechts, dazu Zauberbalken mit Unterbrechbarkeit und ein Rahmen um dein Ziel.",
            "|cff7C6CFFSpieler, Ziel, Ziel des Ziels, Fokus und Begleiter bekommen schlichte Rahmen.|r Mit Zauberbalken, den Buffs und Debuffs deines Ziels und Kombopunkten für Schurken und Druiden in Katzengestalt. Mit „Rahmen entsperren“ ziehst du alles an seinen Platz.",
            "|cff7C6CFFEin Questpfeil zeigt dir den Weg zur ausgewählten Quest.|r Wähle eine Quest im Questlog oder setze eine Kartenmarkierung – der Pfeil zeigt die Richtung, darunter stehen Entfernung und ungefähre Ankunftszeit. Er funktioniert auch ohne das neue Interface.",
            "|cff7C6CFFKleine Helfer für den Alltag, jeder einzeln zuschaltbar.|r Automatisch reparieren, graue Gegenstände verkaufen, schneller plündern, Löschbestätigung ausfüllen, Filmsequenzen überspringen, Kampfhinweis, Bildrate, Haltbarkeitswarnung und Koordinaten auf der Weltkarte. Alle sind von Haus aus aus.",
            "|cff7C6CFFWeintCodex erkennt den Forever-Client unter einer weiteren Kennung.|r Damit sollte das Addon in der Addon-Liste nicht mehr als „veraltet“ erscheinen.",
        },
    },
        {
        version = "5.2.1.1",
        date    = "23.09.2026",
        notes   = {
            "|cff7C6CFFDas Update ist jetzt kleiner.|r Die Dungeon-Bilder sparen sich unnötige, nie angezeigte Zusatzstufen - ohne dass sich an der Darstellung etwas ändert.",
        },
    },
    {
        version = "5.2.1.0",
        date    = "23.09.2026",
        notes   = {
            "|cff7C6CFFVier weitere klassische Dungeons sind jetzt bebildert.|r Ruins of Lordaeron, Wailing Caverns, The Deadmines und Shadowfang Keep zeigen jeweils ein eigenes Header-Artwork und eigene Bossdarstellungen.",
            "|cff7C6CFFDas Dungeon-Artwork-System ist weiter ausgebaut.|r Neue Dungeons werden über dieselbe gemeinsame Struktur eingebunden, ohne eigene UI-Sonderlogik pro Dungeon.",
        },
    },
    {
        version = "5.2.0.8",
        date    = "23.09.2026",
        notes   = {
            "|cff7C6CFFHall of Thanes ist jetzt bebildert.|r Der Dungeon zeigt ein eigenes Header-Artwork und jeder Boss seine eigene Darstellung.",
            "|cff7C6CFFDie Dungeon-Bilder geben den Einträgen mehr Atmosphäre.|r Die Informationen bleiben dabei unverändert und weiterhin klar lesbar.",
        },
    },
    {
        version = "5.2.0.7",
        date    = "22.09.2026",
        notes   = {
            "|cff7C6CFFDie Bosse eines Dungeons sehen aus wie Einträge, nicht wie Schaltflächen.|r Jede Karte hat oben ihre Nummer und unten den Namen in der Überschriftenschrift, auf einem Grund, der nach unten hin dunkler wird. Die ausgewählte Karte färbt die Fläche, auf der ihr Name steht – nicht nur ihren Rand.",
            "|cff7C6CFFDer Dungeon wird oben aufgeschlagen, nicht angesagt.|r Sein Name steht grösser, der Themensatz steht als Spalte darunter statt quer über die Fläche, und nach rechts hin läuft die Fläche in den Akzent aus. Die Eckdaten stehen darunter auf eigenem, dunklerem Grund – und ob deine Stufe passt, steht am rechten Rand für sich.",
            "|cff7C6CFFDer Bossbereich hat jetzt das Gewicht, das ihm zusteht.|r Die Rubrik darüber zieht eine Linie bis zur Herkunft, und die Karten werden so hoch, wie die Seite es hergibt – in einem grösseren Fenster höher als in einem kleinen. Bei Dungeons mit sehr vielen Bossen bleiben sie eng, damit unten nichts abgeschnitten wird.",
            "|cff7C6CFFDie Fläche unter den Bossen ist nur noch so gross wie ihr Inhalt.|r Vorher stand dort eine halbleere Karte, weil die Seite mit der Breite des kleinsten Fensters rechnete statt mit deinem. Besonderheiten, Aufstellung und Herkunft stehen jetzt dicht beieinander, vollständig und ohne Leerlauf darunter.",
            "|cff7C6CFFWoher eine Bossliste stammt, braucht nur noch zwei Zeilen.|r Die Überschrift steht neben der Quelle statt darüber – dieselbe Auskunft, in der Grösse, die ihr zusteht.",
        },
    },
    {
        version = "5.2.0.6",
        date    = "22.09.2026",
        notes   = {
            "|cff7C6CFFDer Dungeon wird aufgeschlagen, nicht aufgelistet.|r Name, Themensatz und alle Eckdaten stehen auf einer eigenen Fläche am Seitenkopf – mit einem Akzentstreifen an der Kante, der sagt, wo du bist.",
            "|cff7C6CFFGebiet, Stufen, Spieler und Bosse stehen als Band, nicht als Satz.|r Jede Angabe hat ihre eigene Spalte: die Zahl oben, wofür sie steht darunter. Ob deine Stufe passt, steht in derselben Reihe und in der Farbe, die es meint. Wie viele Spalten in eine Zeile passen, rechnet die Seite aus der wirklichen Breite aus.",
            "|cff7C6CFFDie Bosskarten sehen aus wie Karten, nicht wie Eingabefelder.|r Sie tragen den Kartenverlauf des Addons, der Name steht in Lesefarbe, und „Optional\" oder „Beschwören\" hängt als Pille oben rechts statt frei daneben. Der ausgewählte Boss bekommt den violetten Ton der Auswahl, nicht nur einen Strich.",
            "|cff7C6CFFUnter den Bossen stehen zwei Spalten statt einer.|r Links „Besonderheiten\" – wie viele Bereiche der Dungeon hat, welcher Boss nur auf Beschwörung erscheint, welche neben dem Hauptweg stehen, ob die Reihenfolge bekannt ist. Rechts die Aufstellung. Nichts davon ist erfunden; alles kommt aus dem Bestand.",
            "|cff7C6CFFWoher die Bossliste stammt, ist eine Fusszeile geworden.|r Drei Zeilen unter einer Haarlinie statt zweier Absätze mitten auf der Seite – dieselbe Auskunft, an der Stelle, die ihr zusteht.",
            "|cff7C6CFFDer geöffnete Boss trägt seinen Namen in der Überschriftenschrift.|r Und seine Notiz steht als ruhiger Satz direkt darunter, nicht als vierter Abschnitt zwischen den anderen.",
        },
    },
    {
        version = "5.2.0.5",
        date    = "22.09.2026",
        notes   = {
            "|cff7C6CFFDie Bosse stehen als Karten, nicht mehr als Knopfreihe.|r Nummer, Name und – wo es eines gibt – das Kennzeichen, in drei Spalten, solange die Namen darin ganz dastehen. Eine Reihe schmaler Knöpfe sah aus wie eine zweite Navigation; was der Dungeon enthält, sieht jetzt aus wie Inhalt.",
            "|cff7C6CFFWas der Dungeon ist, steht in einer Zeile.|r Gebiet, Stufenbereich, Gruppengrösse, Bosszahl – und ob deine Stufe passt. Vorher verteilte sich das auf vier Stellen im Kopf, und die Bosszahl stand so weit rechts, dass sie zu nichts mehr gehörte.",
            "|cff7C6CFFDie Aufstellung ist nicht mehr der grösste Block der Seite.|r Sie steht unter den Bossen, und wo der Infobereich rechts zu ist, steht daneben, woher die Bossliste stammt – im Klartext, nicht nur im Tooltip.",
            "|cff7C6CFFDer ausgewählte Boss ersetzt die Übersicht nicht mehr.|r Die Karten bleiben stehen, die angeklickte trägt einen Balken, und im Kopf des Bosses steht der Weg zurück zur Übersicht.",
            "|cff7C6CFFDer Satz „Ein Klick auf einen Boss zeigt ihn hier\" ist weg.|r Er stand über einer Fläche, die sonst nichts zu sagen hatte. Jetzt steht dort etwas.",
        },
    },
    {
        version = "5.2.0.4",
        date    = "22.09.2026",
        notes   = {
            "|cff7C6CFFDie Dungeonnamen links stehen wieder vollständig da.|r Das Kennzeichen am rechten Rand nahm der Zeile so viel Platz, dass lange Namen abgeschnitten waren. Jetzt gehört die Zeile dem Namen – und darunter steht in einem Zug, aus welchem Spiel der Dungeon ist und für welche Stufen er gedacht ist.",
            "|cff7C6CFFDie zweite Zeile links liest sich als Auskunft, nicht als Muster.|r Sie ist nicht mehr weit gesperrt geschrieben, sie läuft nicht mehr aus der Spalte heraus, und beim ausgewählten Dungeon hellt sie mit auf.",
            "|cff7C6CFFDie Stufenabschnitte haben Luft bekommen.|r Über einem Abschnitt steht mehr Abstand als darunter – so sieht man, was zu welchem Abschnitt gehört.",
            "|cff7C6CFFDie Bosszahl steht rechts im Kopf, wie beim Schlachtzug.|r Wo der Infobereich rechts offen ist, steht sie dort – und nicht ein zweites Mal in der Zeile darunter.",
            "|cff7C6CFFDie Karte sagt, was als Nächstes zu tun ist.|r „Ein Klick auf einen Boss zeigt ihn hier\" – dort, wo Platz dafür ist und es etwas anzuklicken gibt.",
        },
    },
    {
        version = "5.2.0.3",
        date    = "21.09.2026",
        notes   = {
            "|cff7C6CFFDie Dungeonseite zeigt jetzt denselben rechten Infobereich wie die Schlachtzugseite.|r Stufe, Gruppengröße, Bosszahl und woher die Bossliste stammt stehen dort auf einen Blick – vorher stand die Herkunft nur versteckt im Tooltip.",
            "|cff7C6CFFBei den wenigen sehr großen Dungeons bleibt die Seite in voller Breite.|r Stratholme, Blackrock Depths, Scholomance und Lower Blackrock Spire haben so viele Bosse, dass der Infobereich der Bosszeile den Platz nehmen würde – dort zeigt die Seite lieber alle Bosse übersichtlich als einen Infobereich, der eng wird.",
        },
    },
    {
        version = "5.2.0.2",
        date    = "21.09.2026",
        notes   = {
            "|cff7C6CFFDie Stufenabschnitte links sind jetzt klar als Knopf zu erkennen.|r Ein Pfeil davor und ein Schimmer beim Überfahren zeigen, dass sich hier etwas öffnet – vorher sah ein geschlossener Abschnitt aus wie blasser Fliesstext.",
            "|cff7C6CFFDie Zahlen im Stufenabschnitt laufen nicht mehr ineinander.|r \"Stufe 13–22\" und die Anzahl der Dungeons dahinter standen sich vorher im Weg, weil der ganze Text gesperrt geschrieben war.",
            "|cff7C6CFFDie Boss-Pillen haben jetzt eine sichtbare Kontur.|r Auch unausgewählt heben sie sich vom Hintergrund ab, statt mit ihm zu verschwimmen.",
        },
    },
    {
        version = "5.2.0.1",
        date    = "21.09.2026",
        notes   = {
            "|cff7C6CFFDie Dungeonseite ist eine Seite, keine vier Spalten mehr.|r Links stehen nur noch die Dungeons, nach Stufe. Die Seite selbst hat die volle Breite: oben der Dungeon mit Stufe, Gruppengrösse und Bosszahl – und ob deine Stufe passt –, darunter die Bosse, darunter eine Karte mit allem Weiteren.",
            "|cff7C6CFFDie Bosse stehen als anklickbare Reihe auf der Seite.|r Nummeriert, wo die Reihenfolge bekannt ist; mit Kennzeichen, wenn einer beschworen werden muss oder optional ist. Ein Klick öffnet den Boss darunter: wo er steht, wie er kommt, was die Rollen tun. Grosse Instanzen zeigen einen Flügel nach dem anderen.",
            "|cff7C6CFFDie Aufstellung liest sich in einem Blick.|r Zu jeder Rolle die Plätze und die Talentbäume, nach Klasse gruppiert statt als Liste von zwanzig Zeilen.",
            "|cff7C6CFFRollenhinweise vom Bot stehen vollständig da.|r Nichts wird mehr gekürzt – schickt der Bot mehr, als das Fenster zeigt, rollt die Karte. Liegt zu einem Boss nichts vor, steht das einmal da und nicht dreimal.",
            "|cff7C6CFFWoher eine Bossliste stammt, steht an der Bossreihe.|r Wer den Hinweis überfährt, liest, warum sie nicht feststeht. Neun berichtete Kämpfe ohne Namen sind neun leere Plätze, keine leere Liste.",
        },
    },
    {
        version = "5.2.0.0",
        date    = "21.09.2026",
        notes   = {
            "|cff7C6CFFDie alten Dungeons stehen jetzt mit drin – alle zwanzig.|r Forever ersetzt sie nicht, es stellt neun daneben. Wer mit Stufe 32 einen Dungeon sucht, bekam bisher zwei angeboten; jetzt sind es alle, die passen, sortiert nach Stufe.",
            "|cff7C6CFFHall of Thanes und Ruins of Lordaeron haben Bosslisten.|r Dazu die zwei Bosse der Drowned City, die auf der BlizzCon spielbar waren. Sie kommen aus Beta-Berichten und nicht von Blizzard – an jeder Liste steht, woher sie stammt und warum sie nicht feststeht.",
            "|cff7C6CFFZu jedem Boss steht, wo er steht.|r Welche Patrouille man abwartet, in welcher Kammer er wartet, wer neben ihm steht. Bilder gibt es keine: Karten hat Blizzard für Forever nicht veröffentlicht, und die des Spiels gehören Blizzard. Wo einer steht, lässt sich aber sagen.",
            "|cff7C6CFFElf Bosse im Spiel erscheinen erst, wenn du etwas dafür tust.|r Viktor the Vile hinter dem Kohlenbecken in Lordaeron, Kirtonos, der Avatar von Hakkar, Urok Doomhowl und sieben weitere. Eine eigene Übersicht zeigt, wo es welche gibt, und an jedem steht, wie er kommt.",
            "|cff7C6CFFDie Liste links bleibt übersichtlich, auch bei neunundzwanzig Instanzen.|r Sie öffnet einen Stufenabschnitt nach dem anderen; grosse Instanzen wie Blackrock Depths oder Dire Maul zeigen einen Flügel nach dem anderen. Gescrollt wird nirgends.",
            "|cff7C6CFFWo sich Quellen widersprechen, steht der Widerspruch da.|r Für Excavation Site kursieren vier Bossnamen, die eine andere Darstellung bestreitet. Für City of Dalaran sind neun Kämpfe berichtet und fünf Namen. Beides steht so da – und nicht als Liste, die es nicht gibt.",
        },
    },
    {
        version = "5.1.0.0",
        date    = "20.09.2026",
        notes   = {
            "|cff7C6CFFDie Dungeons sind da – alle neun.|r Ein eigener Punkt in der Navigation, mit Gebiet und Stufenbereich zu jeder Instanz. \"Welche Ini passt zu Stufe 42?\" beantwortet jetzt auch die Suche.",
            "|cff7C6CFFTank, Heiler und Schaden haben einen eigenen Platz bekommen.|r Zu jeder Instanz steht, wie viele Plätze jede Rolle hat und welche Talentbäume sie tragen können – und zu jedem Boss, was der Discord-Bot an Taktik geliefert hat.",
            "|cff7C6CFFBarrow Deeps und Hyjal Summit haben Bosslisten.|r Einundzwanzig Bosse, anklickbar, mit Fortschritt. Sie stammen aus dem Beta-Client und sind nicht bestätigt – deshalb steht an jeder Stelle \"vorläufig\" dabei, im Seitenkopf wie auf der Übersicht.",
            "|cff7C6CFFOnyxias Hort bleibt leer, und die Dungeons auch.|r Dazu liegt keine Liste vor. Dass man ahnt, wer in Onyxias Hort steht, ist keine Quelle – WeintCodex trägt nach, was nachzutragen ist, und erfindet den Rest nicht.",
            "|cff7C6CFFDu siehst jederzeit, wo du bist – ohne zu scrollen.|r Die Spalte links zeigt die Instanzen und darunter eingerückt die Bosse der Instanz, in der du gerade bist. Ein Punkt sagt, was gelegt ist, ein \"Tipps\" daneben, wozu Taktik vorliegt. In der Mitte steht dafür der ausgewählte Boss mit seinen drei Rollen.",
            "|cff7C6CFFDie Suche landet auf dem Treffer.|r Tippst du einen Bossnamen ein, kommst du bei diesem Boss heraus – und nicht auf einer Seite, die gerade etwas anderes aufgeschlagen hat.",
        },
    },
    {
        version = "5.0.0.0",
        date    = "18.09.2026",
        notes   = {
            "|cff7C6CFFWeintCodex gibt es jetzt für World of Warcraft: Forever.|r Eigenes Addon, eigener Update-Kanal - die Fassung für Mists of Pandaria Classic läuft unverändert weiter.",
            "|cff7C6CFFNeues Aussehen.|r Ruhiger, kühler Grund, eine Serifenschrift für Überschriften und genau ein Akzent, der ausschliesslich Bedeutung trägt - dasselbe Bild wie in WeintCompanion.",
            "|cff7C6CFFWas es für Forever nicht gibt, behauptet WeintCodex auch nicht.|r Simmen, WeakAuras, Sockelsteine, Verzauberungsempfehlungen und Umschmieden sind nicht dabei: sie hingen an Zahlen aus Mists of Pandaria, die für dieses Spiel nichts aussagen.",
            "|cff7C6CFFDie Bosslisten sind leer, und das mit Absicht.|r Sie sind nicht veröffentlicht. Das Addon sagt \"noch nicht bekannt\" statt etwas zu erfinden - und trägt nach, sobald es etwas nachzutragen gibt.",
            "|cff7C6CFFGeblieben ist alles, was schon heute trägt:|r Schlachtzüge und Anmeldungen, der Gildenkalender, deine Charaktere, der Gruppencheck vor dem Pull, Materialien, Lootverteilung und die Brücke zu WeintCompanion.",
        },
    },
}
