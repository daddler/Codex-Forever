--------------------------------------------------
-- WeintCodex :: Start (Forever Edition)
--
-- Drei Dinge, und sonst nichts: die Fassung, die Slash-Befehle und was
-- beim Laden zu geschehen hat.
--------------------------------------------------

WeintCodex = WeintCodex or {}

-- MUSS mit "## Version" in WeintCodex.toc und dem obersten Eintrag in
-- data/changelog.lua uebereinstimmen, und der Release-Tag muss genau
-- "v" plus diese Zahl sein. Die CI prueft alle vier gegeneinander und
-- bricht sonst ab - siehe .github/scripts/release_notes.py und
-- docs/development/releases.md.
WeintCodex.Version = "1.1.41.2"

-- /wcui speicher (1.0.5.43): Messhuelle fuer Teile, die vor ui/kit.lua
-- laden (core, modules) oder bisher ohne Messung liefen. Kostet ohne
-- laufende Messung eine Abfrage; gezaehlt wird in UIKit.prof. Nur um
-- Behandler, die einmal gesetzt werden - eine Huelle je Takt waere Muell.
function WeintCodex.Measured(name, fn)
    return function(...)
        local K = WeintCodex.UIKit
        if not (K and K.prof and K.prof.on and K.MeasureCall) then return fn(...) end
        return K.MeasureCall(name, fn, ...)
    end
end

-- 1.0.8.27 (Bericht nach laengerem Spielen: nach dem Aufraeumen 78-106 statt
-- 55 MB, Fenster und Bilder erklaeren es nicht): die Schaetzung sah nur, was
-- an WeintCodex haengt - nicht die Tabellen, die eine Datei fuer sich behaelt
-- (local x = {} auf oberster Ebene). Jede Datei meldet sie am Ende hier an,
-- als Funktion: sie liefert die Tabellen, wie sie beim Bericht SIND (auch
-- wenn eine Datei sie inzwischen ersetzt hat). Gelesen nur von /wcui speicher.
local holds = {}
function WeintCodex.Hold(file, get)
    if type(file) == "string" and type(get) == "function" then holds[#holds + 1] = { file, get } end
end
function WeintCodex.Holds() return holds end

SLASH_WEINTCODEX1 = "/wc"
SLASH_WEINTCODEX2 = "/weintcodex"

--------------------------------------------------
-- Slash-Befehle
--------------------------------------------------
-- Jeder davon hat eine Entsprechung in der Oberflaeche. Der Befehl ist
-- der schnelle Weg mitten in der Aufstellung, nicht die einzige
-- Bedienung - eine Einstellung, die es nur als Befehl gibt, kennt nur,
-- wer sie schon kennt (siehe modules/settings.lua).

local function Open(tabId)
    if not (WeintCodex.MainFrame and WeintCodex.Navigation) then return end
    WeintCodex.MainFrame:Show()
    if WeintCodex.Navigation.GoToTab then
        WeintCodex.Navigation.GoToTab(tabId)
    end
end

local function SlashCodex(msg)
    local ER = WeintCodex.UIErrors
    if ER and ER.Trace then ER.Trace("Befehl /wc " .. tostring(msg or "")) end
    local cmd = msg and msg:lower() or ""

    -- Erstes Wort plus Rest: die Befehle unten vergleichen exakt, nur
    -- "access" und "gruppe" nehmen ein Argument.
    local verb, rest = cmd:match("^(%S+)%s*(.-)$")
    verb = verb or ""
    rest = rest or ""

    -- 1.0.5.5: Hilfe - Text zur offenen Seite und Suche mit Schlagwoertern.
    if verb == "hilfe" or verb == "help" or verb == "?" then
        if WeintCodex.UIHelp then WeintCodex.UIHelp.Show((msg or ""):match("^%S+%s*(.-)$"), "codex") end
        return
    end

    -- Zugriffsprofil anzeigen / Verknuepfung aufheben
    if verb == "access" or verb == "zugriff" then
        if not WeintCodex.Access then return end
        if rest == "reset" then
            WeintCodex.Access.Reset(false)
        elseif rest == "reset bestaetigen" or rest == "reset bestätigen" then
            WeintCodex.Access.Reset(true)
        else
            WeintCodex.Access.Print()
        end
        return
    end

    -- Gruppencheck sofort oeffnen: der schnelle Weg mitten in der
    -- Aufstellung, wenn niemand erst durch die Navigation klicken will.
    if verb == "gruppe" or verb == "gruppencheck" then
        Open("gruppe")
        if rest == "pruefen" or rest == "prüfen" then
            if WeintCodex.GroupCheck and WeintCodex.GroupCheck.Run then
                WeintCodex.GroupCheck.Run()
            end
        end
        return
    end

    if verb == "raids" or verb == "schlachtzug" or verb == "schlachtzüge"
       or verb == "schlachtzuege" then
        Open("raids")
        return
    end

    if verb == "dungeons" or verb == "dungeon" or verb == "inis"
       or verb == "ini" then
        Open("dungeons")
        return
    end

    if verb == "anmeldung" or verb == "anmeldungen" then
        Open("anmeldung")
        return
    end

    if verb == "charakter" or verb == "char" then
        Open("charakter")
        return
    end

    if verb == "lehrer" or verb == "training" or verb == "lernen" then
        Open("lehrer")
        return
    end

    if verb == "klassenquests" or verb == "klassenquest" or verb == "kq" then
        Open("klassenquests")
        return
    end

    if verb == "wildtiere" or verb == "wildtierkunde" or verb == "tiere" then
        Open("wildtierkunde")
        return
    end

    if verb == "beute" or verb == "loot" or verb == "wunschliste" then
        Open("beute")
        return
    end

    if verb == "aufträge" or verb == "auftraege" or verb == "auftrag" or verb == "orders" then
        if WeintCodex.CraftOrders then WeintCodex.CraftOrders.Show() end
        return
    end

    if verb == "berufe" or verb == "beruf" or verb == "rezepte" then
        Open("berufe")
        return
    end

    if verb == "taschen" or verb == "bags" or verb == "bestand" then
        Open("taschen")
        return
    end
    if verb == "bücher" or verb == "buecher" or verb == "books" or verb == "bibliothek"
        or verb == "entdecken" or verb == "schlafsack" then
        Open("buecher")
        return
    end

    if verb == "feuerwerk" or verb == "fireworks" then
        if WeintCodex.Fireworks then WeintCodex.Fireworks.Celebrate() end
        return
    end
    if verb == "endgame" or verb == "60" or verb == "level60" or verb == "stufe60" then
        Open("endgame")
        return
    end

    if verb == "material" or verb == "materialien" then
        Open("materialien")
        return
    end

    -- 1.1.18.0: Stand der Sim-Anfrage (modules/simexport.lua); "an"/"aus"
    -- schaltet fuer diesen Charakter, wie der Schalter in den Einstellungen.
    if verb == "sim" then
        local SE = WeintCodex.SimExport
        if not SE then return end
        if rest == "an" or rest == "ein" then SE.SetEnabled(true)
        elseif rest == "aus" then SE.SetEnabled(false)
        -- 1.1.24.0: Hinweisfenster von Hand / ein- und ausschalten
        -- (modules/simprompt.lua).
        elseif rest == "bereit" or rest == "bereitlegen" then
            local SP = WeintCodex.SimPrompt
            if SP then SP.Open() end
            return
        -- 1.1.40.0: bebilderte Anleitung (modules/simguide.lua).
        elseif rest == "hilfe" or rest == "anleitung" or rest == "help" or rest == "?" then
            local SG = WeintCodex.SimGuide
            if SG then SG.Open() end
            return
        elseif rest == "hinweis an" or rest == "hinweis aus" then
            local SP = WeintCodex.SimPrompt
            if SP then
                SP.SetEnabled(rest == "hinweis an")
                print(WeintCodex.AC .. "[WeintCodex]|r Hinweis auf neue Sims: " .. (rest == "hinweis an" and "an" or "aus"))
            end
            return
        end
        SE.Print()
        return
    end

    -- 1.1.33.0: Foto des Charakters fuer die Sim-Seite der Companion
    -- (modules/charphoto.lua).
    if verb == "foto" then
        local CP = WeintCodex.CharPhoto
        if CP then CP.Start() end
        return
    end

    if verb == "companion" or verb == "bruecke" or verb == "brücke" then
        Open("companion")
        return
    end

    -- 6.10.3.0: Dungeons und Schlachtzuege aus dem Client lesen und gegen
    -- den Codex halten (modules/clientcheck.lua). Schreibt nichts.
    if verb == "abgleich" or verb == "compare" then
        local CC = WeintCodex.ClientCheck
        if not (CC and CC.Run) then return end
        local lines = CC.Run()
        local K = WeintCodex.UIKit
        if K and K.ShowReport then
            K.ShowReport("Abgleich mit dem Client", lines)
            local c = CC.last or {}
            print(WeintCodex.AC .. "[WeintCodex]|r " .. string.format(
                "Abgleich: %d über den Namen, %d vermutlich, %d ohne Gegenstück – Bericht im Fenster, Strg+C kopiert.",
                c.name or 0, c.level or 0, c.none or 0))
        else
            for _, line in ipairs(lines) do print(line) end
        end
        return
    end

    if verb == "import" then
        if WeintCodex.Sync and WeintCodex.Sync.ShowImportDialog then
            Open("import")
        end
        return
    end

    -- Kalender-Diagnose: was gibt der Client an Einladungsfunktionen her,
    -- welchen Realm vergleicht das Addon, und welcher Name wuerde je
    -- Spieler angefragt? Eigener Befehl, weil "24 von 25 nicht gefunden"
    -- bei einer fehlenden Client-Funktion, einem falsch verglichenen
    -- Realm und einem wirklich falschen Charakternamen identisch aussieht.
    if verb == "kalender" or verb == "calendar" then
        if rest == "pruefen" or rest == "prüfen" or rest == "dump" then
            if WeintCodex.Calendar and WeintCodex.Calendar.Dump then
                WeintCodex.Calendar.Dump()
            end
            return
        end
        Open("kalender")
        return
    end

    -- Einstellungsseite. Sie ist der Ort, an dem jeder Befehl hier oben
    -- auch als Schaltflaeche steht - deshalb ist dieser eine Befehl der
    -- einzige, den man sich merken muesste.
    if verb == "einstellungen" or verb == "optionen" or verb == "settings"
       or verb == "config" then
        -- Etappe 6 (Design 12/2026): ein Fenster fuer Codex und Oberflaeche.
        if WeintCodex.Settings and WeintCodex.Settings.Open then
            WeintCodex.Settings.Open()
        else
            Open("settings")
        end
        return
    end

    -- Die optionale Oberflaeche (ui/options.lua). /wcui fuehrt ebenfalls
    -- dorthin; hier steht sie, damit /wc der eine Befehl bleibt, den man
    -- sich merken muss.
    if verb == "ui" or verb == "oberflaeche" or verb == "oberfläche" then
        if WeintCodex.UIOptions then WeintCodex.UIOptions.Show("general") end
        return
    end
    if verb == "pfeil" or verb == "questpfeil" then
        if WeintCodex.UIOptions then WeintCodex.UIOptions.Show("questarrow") end
        return
    end

    -- Einfuehrung erneut aufrufen
    if verb == "tour" or verb == "einfuehrung" or verb == "einführung" then
        if WeintCodex.Onboarding and WeintCodex.Onboarding.ShowTour then
            WeintCodex.Onboarding.ShowTour()
        end
        return
    end

    if WeintCodex.MainFrame:IsShown() then
        WeintCodex.FadeHide(WeintCodex.MainFrame)
    else
        if WeintCodex.OpenLast then WeintCodex.OpenLast()
        elseif WeintCodex.ResetToHome then WeintCodex.ResetToHome() end
        WeintCodex.MainFrame:Show()
    end
end
-- 1.0.8.13: Ausgabe im Fenster statt im Chat (UIKit.RunCommand, ui/report.lua -
-- laedt spaeter, wird erst beim Tippen gebraucht).
WeintCodex.Slash = SlashCodex
SlashCmdList["WEINTCODEX"] = function(msg)
    local K = WeintCodex.UIKit
    if K and K.RunCommand then
        K.RunCommand("/wc " .. tostring(msg or ""), SlashCodex, msg)
    else
        SlashCodex(msg)
    end
end

--------------------------------------------------
-- Laden
--------------------------------------------------

local function OnEvent(self, event, addonName)

    if event == "PLAYER_LOGIN" then

        -- Meldet den eingeloggten Charakter an die Companion, damit der
        -- Bot den echten WoW-Namen statt des Discord-Namens fuers
        -- Kalender-Invite kennt (siehe modules/companion.lua).
        if WeintCodex.Companion and WeintCodex.Companion.ReportCharacter then
            WeintCodex.Companion.ReportCharacter()
        end

        -- Und getrennt davon: WER von diesen Charakteren gerade spielt.
        -- Die obige Meldung ist die ganze Twinkliste ohne Kennzeichnung -
        -- die Companion koennte daraus nicht ablesen, wer angemeldet ist,
        -- und muesste die Frage raten. Diese Nachricht bleibt auf dem
        -- Rechner des Spielers.
        if WeintCodex.Companion and WeintCodex.Companion.ReportLoggedInCharacter then
            WeintCodex.Companion.ReportLoggedInCharacter()
        end

        -- Bereits importierte Rosterdaten erneut aufloesen: UnitClass und
        -- UnitName sind bei ADDON_LOADED (dem Zeitpunkt des urspruenglichen
        -- Imports ueber ProcessInbox) noch nicht zuverlaessig verfuegbar.
        if WeintCodex.Signup and WeintCodex.Signup.ResolveNames and WeintCodex.SavedData then
            WeintCodex.Signup.ResolveNames(WeintCodex.SavedData.raidWednesday)
            WeintCodex.Signup.ResolveNames(WeintCodex.SavedData.raidThursday)
        end

        -- Erststart-Tour bzw. Update-Changelog (core/onboarding.lua).
        if WeintCodex.Onboarding and WeintCodex.Onboarding.Check then
            WeintCodex.Onboarding.Check()
        end

        return
    end

    if addonName ~= "WeintCodex" then return end

    ------------------------------------------------------
    -- SavedVariables
    ------------------------------------------------------
    -- WICHTIG: hier wird ausschliesslich in WeintCodex_SavedData
    -- geschrieben, niemals in eine frisch angelegte Ersatztabelle. WoW
    -- speichert nur, was in der .toc unter SavedVariables steht; eine
    -- Ersatztabelle verlaere die Daten beim Abmelden, ohne dass
    -- irgendetwas fehlschlaegt.
    ------------------------------------------------------

    WeintCodex.RestoreBackup()

    if not WeintCodex_SavedData then
        WeintCodex_SavedData = {
            raidData          = {},
            materialData      = {},
            twinks            = {},
            encounterProgress = {},

            window = {
                scale  = 1.0,
                width  = 1500,
                height = 800,
            },

            minimap = {
                angle = 225,
                hide  = false,
            },
        }
    end

    WeintCodex_SavedData.window =
        WeintCodex_SavedData.window or { scale = 1.0, width = 1500, height = 800 }
    WeintCodex_SavedData.window.width  = WeintCodex_SavedData.window.width  or 1500
    WeintCodex_SavedData.window.height = WeintCodex_SavedData.window.height or 800

    -- Ausdruecklich `== nil` und nicht `or`: sonst liesse sich escClose
    -- nie abschalten.
    if WeintCodex_SavedData.window.escClose == nil then
        WeintCodex_SavedData.window.escClose = true
    end
    if WeintCodex_SavedData.window.topmost == nil then
        WeintCodex_SavedData.window.topmost = false
    end

    -- Die Navigationsspalte und der Detailbereich brauchen Breite. Eine
    -- zu klein gespeicherte Groesse einmalig anheben.
    if WeintCodex_SavedData.window.width < 1180 then
        WeintCodex_SavedData.window.width = 1500
    end
    if WeintCodex_SavedData.window.height < 780 then
        WeintCodex_SavedData.window.height = 800
    end

    WeintCodex_SavedData.twinks            = WeintCodex_SavedData.twinks or {}
    WeintCodex_SavedData.encounterProgress = WeintCodex_SavedData.encounterProgress or {}
    WeintCodex_SavedData.minimap           = WeintCodex_SavedData.minimap or {
        angle = 225,
        hide  = false,
    }

    WeintCodex.SavedData = WeintCodex_SavedData

    -- Zugriffsprofil bereitstellen, BEVOR die Inbox verarbeitet wird: die
    -- Herkunftspruefung der Nachrichten haengt daran (core/access.lua).
    if WeintCodex.Access and WeintCodex.Access.Init then
        WeintCodex.Access.Init()
    end

    -- Companion-Inbox verarbeiten (z. B. der automatisch abgerufene
    -- Raid-Roster-Export von einem verknuepften Raidlead).
    if WeintCodex.Companion and WeintCodex.Companion.ProcessInbox then
        WeintCodex.Companion.ProcessInbox()
    end

    -- Ein neuer Auftrag aus der Gilde: das kleine Fenster, auch wenn
    -- WeintCodex selbst zu ist (modules/craftorders.lua).
    if WeintCodex.CraftOrders and WeintCodex.CraftOrders.ShowIfNew then
        WeintCodex.CraftOrders.ShowIfNew()
    end

    -- Sperren aus dem Zugriffsprofil anwenden. Muss nach ProcessInbox
    -- laufen (das Profil kann in genau diesem Login angekommen sein) und
    -- vor ResetToHome, damit die Uebersicht nicht einmal mit Zahlen
    -- aufblitzt, die der Spieler nicht sehen darf.
    if WeintCodex.Access and WeintCodex.Access.Apply then
        WeintCodex.Access.Apply()
        if WeintCodex.Navigation and WeintCodex.Navigation.ApplyLevelGate then WeintCodex.Navigation.ApplyLevelGate() end
    end

    if WeintCodex.ApplySavedWindow then
        WeintCodex.ApplySavedWindow()
        if WeintCodex.UpdateCompactButton then WeintCodex.UpdateCompactButton() end
    end

    -- ESC-Verhalten und Fensterebene aus denselben SavedData (core/ui.lua).
    if WeintCodex.ApplyWindowBehaviour then
        WeintCodex.ApplyWindowBehaviour()
    end

    if WeintCodex.ResetToHome then
        WeintCodex.ResetToHome()
    end

    print(WeintCodex.AC .. "[WeintCodex]|r |cff34C77Bv" .. WeintCodex.Version
        .. "|r geladen. |cff8A8A98/wc zum Öffnen, /wc einstellungen für die Optionen.|r")
end

--------------------------------------------------
-- Hat der Client beim letzten Neuladen gespeichert?
--------------------------------------------------
-- Der Forever-Beta-Client schreibt SavedVariables laut EllesmereUI nur
-- manchmal. Mit 6.0.0.1 gemeldet: "WeintCodex-Oberflaeche verwenden? Ja"
-- und neu laden - danach war die Antwort weg und die Frage kam wieder.
-- Ohne diese Pruefung sieht das aus wie ein Fehler des Addons.
--
-- Beim Abmelden bzw. Neuladen (PLAYER_LOGOUT kommt vor dem Schreiben)
-- steht die Uhrzeit in SavedData. Nach einem NEULADEN muss sie Sekunden
-- alt sein. Ist sie viel aelter, stammt die Datei aus einer frueheren
-- Sitzung: der Client hat nicht geschrieben. Fehlt sie ganz, weiss
-- niemand etwas (erste Sitzung mit dieser Fassung) - "unbekannt", nicht
-- "in Ordnung" und nicht "kaputt".

--------------------------------------------------
-- Sicherung der Einstellungen (1.0.5.21)
--------------------------------------------------
-- Gemeldet 08.11.2026: WeintCodex.lua liess sich nicht laden ("unexpected
-- symbol"), das Spiel startete WeintCodex mit leeren Daten und schrieb
-- diesen leeren Stand beim Neuladen zurueck - alle Einstellungen weg.
-- Laedt die Datei nicht, kann kein Addon sie retten. Deshalb liegt eine
-- Kopie in einer ANDEREN Datei: SavedVariablesPerCharacter
-- (WTF/.../<Realm>/<Charakter>/SavedVariables/WeintCodex.lua). Ohne die
-- grossen Sammlungen (Preise, Bestand, Fundorte, Messungen) - die kommen
-- wieder, Einstellungen nicht.
--
-- Zurueckgeholt wird nur, wenn der Hauptstand fehlt: kein saveProbe (das
-- schreibt jede Fassung ab 1.0.5.21 beim Abmelden). Ergaenzt wird nur, was
-- fehlt - nie ueberschrieben.
local BACKUP_SKIP = { auction = true, inventory = true, gather = true, bossShared = true,
    bossLearn = true, errors = true, fishLog = true, beasts = true }
WeintCodex.BACKUP_SKIP = BACKUP_SKIP

local function Copy(v, depth)
    if type(v) ~= "table" then
        local t = type(v)
        if t == "string" or t == "number" or t == "boolean" then return v end
        return nil
    end
    if depth > 30 then return nil end
    local out = {}
    for k, x in pairs(v) do
        local tk = type(k)
        if tk == "string" or tk == "number" or tk == "boolean" then
            local c = Copy(x, depth + 1)
            if c ~= nil then out[k] = c end
        end
    end
    return out
end
WeintCodex.CopyPlain = Copy

function WeintCodex.WriteBackup(sd)
    if type(sd) ~= "table" then return false end
    local ok, data = pcall(function()
        local out = {}
        for k, v in pairs(sd) do
            if type(k) == "string" and not BACKUP_SKIP[k] then
                local c = Copy(v, 1)
                if c ~= nil then out[k] = c end
            end
        end
        return out
    end)
    if not ok then return false end
    _G.WeintCodex_Backup = { at = time(), version = WeintCodex.Version, data = data }
    return true
end

function WeintCodex.RestoreBackup()
    local bk = _G.WeintCodex_Backup
    if type(bk) ~= "table" or type(bk.data) ~= "table" then return false end
    local sd = _G.WeintCodex_SavedData
    if type(sd) == "table" and sd.saveProbe ~= nil then return false end
    if type(sd) ~= "table" then
        sd = {}
        _G.WeintCodex_SavedData = sd
    end
    for k, v in pairs(bk.data) do
        if sd[k] == nil then sd[k] = Copy(v, 1) end
    end
    WeintCodex.restoredBackup = bk.at
    local when = type(bk.at) == "number" and date("%d.%m.%Y %H:%M", bk.at) or "?"
    print(WeintCodex.AC .. "[WeintCodex]|r |cffF0A63ADie gespeicherten Daten fehlten|r"
        .. " (Datei des Spiels nicht lesbar). Einstellungen aus der Sicherung vom "
        .. when .. " zurückgeholt.")
    return true
end

local SAVE_STALE_AFTER = 300   -- Sekunden; ein Neuladen dauert keine fuenf Minuten

local saveHealth = "unknown"   -- "ok" | "failed" | "unknown"
function WeintCodex.SaveHealth() return saveHealth end

local saveProbe = CreateFrame("Frame")
saveProbe:RegisterEvent("PLAYER_LOGOUT")
saveProbe:RegisterEvent("PLAYER_ENTERING_WORLD")
saveProbe:SetScript("OnEvent", WeintCodex.Measured("Start", function(_, event, isInitialLogin, isReloadingUi)
    local sd = WeintCodex.SavedData
    if not sd then return end
    if event == "PLAYER_LOGOUT" then
        sd.saveProbe = time()
        WeintCodex.WriteBackup(sd)
        return
    end
    if not isReloadingUi then return end
    local stamp = sd.saveProbe
    if type(stamp) ~= "number" then
        saveHealth = "unknown"
    elseif time() - stamp > SAVE_STALE_AFTER then
        saveHealth = "failed"
        print(WeintCodex.AC .. "[WeintCodex]|r |cffF0A63ADer Client hat die Einstellungen"
            .. " beim letzten Neuladen nicht gespeichert.|r Das ist ein bekannter"
            .. " Fehler der Forever-Beta, kein Fehler von WeintCodex – was du vor"
            .. " dem Neuladen geändert hast, ist verloren.")
    else
        saveHealth = "ok"
    end
end))

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", WeintCodex.Measured("Start", OnEvent))

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("core/main.lua", function() return { holds = holds } end)
