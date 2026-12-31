--------------------------------------------------
-- WeintCodex :: Sim-Anleitung (1.1.40.0)
--------------------------------------------------
-- Wunsch des Besitzers (Dezember 2026): „Spieler, die schon 60 sind oder
-- irgendwann 60 erreichen, sollen eine Einweisung bekommen. Schön bebildert,
-- richtig gut und übersichtlich – und man muss sie wieder aufrufen können.“
--
-- Ein Fenster, acht Seiten: links die Seiten zum Anklicken und darunter
-- „Dein Stand“ (was schon erledigt ist, Klick fuehrt zur passenden Seite),
-- rechts Bild und kurzer Text. Die Zahlen im Text sind die Marken im Bild.
-- Die Companion hat dieselbe Anleitung aus ihrer Sicht (dort
-- core/sim_guide.py); die Bilder sind ein Satz fuer beide
-- (.github/scripts/make_simguide.py).
--
-- Von selbst einmal je Account: beim Einloggen auf Stufe 60 oder eine Minute
-- nach dem Aufstieg (vor dem Hinweis auf einen neuen Sim), nur in Ruhe (nicht im Kampf, in einer Instanz, tot, neben
-- Einfuehrung oder Willkommen). „Später“ = naechstes Einloggen; sonst gilt
-- gesehen ist gesehen. Wieder auf: /wc sim hilfe, Einstellungen → Zugriff &
-- Daten, Suche, Knopf im Fenster „Neuer Sim empfohlen“.
--
-- Bewusst kein sicherer Knopf in diesem Fenster (Neuladen): es muss sich
-- jederzeit schliessen lassen. „Jetzt bereitlegen“ oeffnet das Fenster aus
-- modules/simprompt.lua - das, das der Spieler danach immer wieder sieht.
--------------------------------------------------

WeintCodex.SimGuide = {}
local SG = WeintCodex.SimGuide
local SE = WeintCodex.SimExport
local SR = WeintCodex.SimResults
local SP = WeintCodex.SimPrompt
local C = WeintCodex.Colors

SG.EDITION = 2          -- steigt sie, bekommen alle die Anleitung noch einmal (2: 1.1.40.1, siehe SG.OnClosed)
SG.WIDTH, SG.HEIGHT = 850, 600
SG.NAV_W = 206
SG.IMG_W, SG.IMG_H = 600, 300
SG.LOGIN_DELAY = 25     -- nach der Sim-Anfrage (simexport.lua, 8 + 12 s)
SG.LEVEL_DELAY = 60     -- nach Feuerwerk und Begruessung
SG.RETRY = 30
SG.SEEN_SECS = 5        -- so lange muss sie offen gewesen sein, um als gesehen zu gelten
SG.MEDIA = "Interface\\AddOns\\WeintCodex\\media\\simguide\\"
SG.URL = "https://github.com/daddler/Companion-Forever/releases/latest"

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a = pcall(fn, ...)
    if not ok then return nil end
    return a
end
local function A(text) return WeintCodex.AC .. text .. "|r" end

--------------------------------------------------
-- Seiten
--------------------------------------------------
-- rows: { Marke im Bild oder nil, Text }. q = Frage (nur die letzte Seite).

SG.STEPS = {
    { key = "ziel", nav = "Worum es geht", shot = "kreislauf",
      title = "Welcher Gegenstand bringt dir mehr?",
      rows = {
        { nil, "Ein Sim spielt deinen Kampf auf dem Rechner tausende Male durch. Danach weiß WeintCodex, was dir jeder Wert wirklich bringt, und sagt es dir direkt am Gegenstand." },
        { 1, "Im Spiel legst du deinen Charakter bereit." },
        { 2, "Das Programm WeintCompanion rechnet." },
        { 3, "Zurück im Spiel steht an jedem Teil, ob es besser ist als dein angelegtes." },
        { nil, "Tanks bekommen Bedrohung und Überleben, Heiler ihre Heilung.", extra = "support" },
      } },
    { key = "brauchst", nav = "Was du brauchst", shot = "brauchst",
      title = "Einmal einrichten",
      rows = {
        { nil, A("Stufe 60.") .. " Der Sim kennt nur die Höchststufe." },
        { nil, A("WeintCompanion.") .. " Das Programm hält auch WeintCodex aktuell. Es muss einmal gestartet worden sein und deinen Spielordner kennen." },
        { nil, A("Die Sim-Anfrage.") .. " Du schaltest sie für jeden Charakter einzeln ein, mit dem Knopf hier unten oder unter Einstellungen → Zugriff & Daten." },
        { nil, "Ausrüstung und Talente bleiben auf deinem Rechner. Links unter „Dein Stand“ siehst du, was noch fehlt." },
      } },
    { key = "bereitlegen", nav = "1 · Bereitlegen", shot = "bereitlegen",
      title = "Schritt 1: Im Spiel bereitlegen",
      rows = {
        { 1, "Klick auf " .. A("„Bereitlegen & neu laden“") .. ". Das Fenster kommt von selbst, sobald sich ein neuer Sim lohnt." },
        { 2, "Oder öffne es jederzeit selbst: auf der Seite „Charakter“ mit " .. A("„Sim bereitlegen“") .. " oder mit " .. A("/wc sim bereit") .. "." },
        { nil, "Das Neuladen muss sein: Erst dabei schreibt das Spiel deine Daten in die Datei, die die Companion liest. Ausloggen geht genauso." },
      } },
    { key = "rechnen", nav = "2 · Rechnen", shot = "starten",
      title = "Schritt 2: In der Companion rechnen",
      rows = {
        { nil, "Öffne in der Companion die Seite " .. A("Sim") .. ". Dein Charakter ist kurz nach dem Neuladen da." },
        { 1, "Vorlage: „Automatisch“ nimmt die, die deinen Talenten am nächsten kommt." },
        { 2, "Kampf: Schlachtzug, ein bestimmter Boss, Dungeon oder allein. „Kampf anpassen“ zeigt Gruppe und Buffs." },
        { 3, "Durchläufe: 5.000 reichen meistens. Mehr ist genauer und dauert länger." },
        { 4, A("„Sim starten“.") .. " Beim ersten Mal lädt sie dafür das Rechenprogramm wowsims herunter." },
      } },
    { key = "tooltip", nav = "3 · Vergleichen", shot = "tooltip",
      title = "Schritt 3: Neu laden und vergleichen",
      rows = {
        { nil, "Nach dem Sim einmal " .. A("/reload") .. ". Danach steht der Vergleich an jedem Teil, das du tragen kannst: in den Taschen, bei Questbelohnungen und in Links im Chat." },
        { 1, "Besser, schlechter oder kein messbarer Unterschied. Das ± ist die Unsicherheit." },
        { 2, "Warum: Diese Werte sprechen dafür, diese dagegen, und diese zählen nicht." },
        { 3, A("„Im Sim gemessen“") .. " ist am genauesten: Das Teil wurde mit Effekten und Setboni durchgerechnet. Das gibt es für Schaden, nicht für Tanks und Heiler." },
      } },
    -- 1.1.50.0 (Nachfrage: "ist das neue Feature auch schon in der Erklärung drin?")
    { key = "taschen", nav = "Taschen vergleichen", shot = "taschen",
      title = "Welche Teile aus deinen Taschen sind die besten?",
      rows = {
        { 1, "Öffne einmal deine Bank und leg danach den Sim bereit. Sonst fehlen die Teile von dort." },
        { 2, "In der Companion auf der Seite „Sim“ den Reiter " .. A("Taschen") .. " wählen und anklicken, was du vergleichen willst." },
        { 3, A("„Auswahl simmen“") .. " rechnet jede Kombination mit dem, was du trägst, samt Effekten und Setboni." },
        { 4, "Oben steht deine beste Ausrüstung, darunter das beste Teil für jeden Platz." },
      } },
    { key = "auktion", nav = "Auktionshaus", shot = "auktion",
      title = "Bessere Teile im Auktionshaus finden",
      rows = {
        { 1, "Unten am Auktionshaus gibt es den Reiter " .. A("Ausrüstung") .. ", sobald dein erster Sim im Spiel ist." },
        { 2, "Klick auf einen Platz. Die grüne Zahl sagt, wie viele bessere Teile angeboten werden." },
        { 3, "Klick auf ein Angebot: WeintCodex sucht es im Reiter „Kaufen“. Mit „Höchstens“ legst du fest, was es kosten darf." },
        { nil, "Dafür braucht WeintCodex Preise. Scanne das Auktionshaus also vorher einmal." },
      } },
    { key = "neu", nav = "Wann neu rechnen?", shot = "neu",
      title = "Wann sich ein neuer Sim lohnt",
      rows = {
        { nil, "WeintCodex meldet sich von selbst, aus demselben Grund höchstens einmal am Tag und nie im Kampf. Abschalten kannst du das unter Einstellungen → Zugriff & Daten." },
        { nil, A("Zwei Skillungen?") .. " Speichere in der Companion für jede ein eigenes Profil. Im Spiel gilt immer das, das zu deinen gelernten Talenten passt." },
        { nil, A("Jäger:") .. " Auch ein anderes Tier, andere Munition oder ein anderer Köcher ändern das Ergebnis." },
      } },
    { key = "hilfe", nav = "Wenn etwas hakt",
      title = "Wenn etwas nicht klappt",
      rows = {
        { q = "Mein Charakter fehlt in der Companion.", "Ist die Sim-Anfrage für ihn eingeschaltet? Danach einmal /reload." },
        { q = "Mein neues Teil fehlt in der Companion.", "Das Spiel speichert nur beim Neuladen und Ausloggen. Also /reload, dann zehn Sekunden warten." },
        { q = "In der Companion fehlen Teile aus meiner Bank.", "Öffne die Bank einmal mit diesem Charakter und leg den Sim neu bereit. Nur solange sie offen ist, sieht WeintCodex hinein." },
        { q = "Im Tooltip steht nichts vom Sim.", "Nach dem Rechnen einmal /reload. Verglichen wird nur, was deine Klasse trägt und was wowsims kennt." },
        { q = "Da steht „veraltet“.", "Du trägst anderes als beim letzten Sim. Die Vergleiche bleiben ein Anhalt, ein neuer Sim macht sie wieder genau." },
        { q = "Was heißt „kein messbarer Unterschied“?", "Die beiden Teile liegen so nah beieinander, dass der Zufall größer ist. Nimm, was dir lieber ist." },
        { q = "Im Kampf mache ich weniger Schaden als im Sim.", "Das ist normal. Der Sim rechnet mit allen Buffs der Vorlage und macht keine Fehler. Nutze ihn zum Vergleichen, nicht als Ziel." },
        { q = "Wo finde ich diese Anleitung wieder?", "Mit /wc sim hilfe, unter Einstellungen → Zugriff & Daten oder über die Suche mit „Sim“." },
      } },
}

-- Was der Sim fuer die eigene Klasse (noch) nicht kann - nur aus der Datei der
-- Companion (`support`, ab 1.9.0, Baeume in der Reihenfolge von
-- data/specs.lua). Steht dort nichts, sagt die Anleitung nichts: unbekannt ist
-- nicht "geht nicht". Kann wowsims mehr, verschwindet der Satz von selbst.
function SG.SupportText()
    local cs = SR.File()
    local all = cs and type(cs.support) == "table" and cs.support or nil
    local class
    if type(_G.UnitClass) == "function" then
        local ok, _name, file = pcall(_G.UnitClass, "player")
        class = ok and Plain(file) or nil
    end
    local levels = all and type(class) == "string" and all[class] or nil
    if type(levels) ~= "table" or type(_G.WeintCodex_Specs) ~= "table" then return nil end
    local none, rough, tree = {}, {}, 0
    for _, s in ipairs(_G.WeintCodex_Specs) do
        if s.class == class then
            tree = tree + 1
            local l = levels[tree]
            if l == "none" then none[#none + 1] = s.name
            elseif l == "test" or l == "near" then rough[#rough + 1] = s.name end
        end
    end
    local out = {}
    if #none > 0 then out[#out + 1] = "Für " .. table.concat(none, " und ") .. " gibt es noch keinen Sim." end
    if #rough > 0 then
        out[#out + 1] = "Für " .. table.concat(rough, " und ") .. " ist der Sim noch nicht ausgereift, nimm ihn als Anhalt."
    end
    return #out > 0 and table.concat(out, " ") or nil
end

local function Index(key)
    for i, s in ipairs(SG.STEPS) do if s.key == key then return i end end
    return nil
end

--------------------------------------------------
-- Dein Stand
--------------------------------------------------

-- { label, state = true (erledigt) / false (fehlt) / nil (unbekannt), text,
-- step = Seite, die weiterhilft }. Unbekannt ist nicht „fehlt“.
function SG.Checks()
    local out = {}
    local function Put(label, state, text, step)
        out[#out + 1] = { label = label, state = state, text = text, step = step }
    end
    local lvl = SE.Level()
    if type(lvl) ~= "number" then Put("Stufe 60", nil, "unbekannt", "brauchst")
    else Put("Stufe 60", lvl >= SE.LEVEL, lvl >= SE.LEVEL and "ja" or ("jetzt " .. lvl), "brauchst") end

    -- Nur ob je eine Companion mit Sim da war - ob sie gerade laeuft, weiss
    -- das Addon nicht.
    local can = SE.CompanionCanSim()
    Put("Companion", can, can and "gefunden" or "noch nicht", "brauchst")

    local on = SE.Enabled() == true
    Put("Sim-Anfrage", on, on and "an" or "aus", "brauchst")

    local m = SE.Memory(false)
    local r = m and m.request
    local ready = type(r) == "table" and SE.Complete(r) and true or false
    local at = ready and type(r.updated) == "number" and _G.date and _G.date("%d.%m.", r.updated)
    Put("Bereitgelegt", ready, ready and (at or "ja") or "noch nicht", "bereitlegen")

    local res = SR.Result()
    local when = res and type(res.at) == "number" and _G.date and _G.date("%d.%m.", res.at)
    local s = res and SR.Staleness(res)
    if res and s and s.stale then Put("Sim im Spiel", false, "veraltet", "neu")
    else Put("Sim im Spiel", res ~= nil, res and (when or "ja") or "noch keiner", res and "tooltip" or "rechnen") end
    return out
end

-- Der Knopf der Seite: Beschriftung und Aktion, oder nil.
function SG.Action(step)
    local lvl = SE.Level()
    if type(lvl) ~= "number" or lvl < SE.LEVEL then return nil end
    if step.key == "brauchst" then
        if not SE.CompanionCanSim() then
            return "Link zur Companion", function()
                local K = WeintCodex.UIKit
                if K and K.ShowReport then K.ShowReport("WeintCompanion herunterladen", { SG.URL }) else print(SG.URL) end
            end
        elseif SE.Enabled() ~= true then
            return "Für diesen Charakter einschalten", function() SE.SetEnabled(true) SG.Render() end
        end
    elseif (step.key == "bereitlegen" or step.key == "taschen") and SE.Enabled() == true then
        return "Jetzt bereitlegen", function()
            SG.Hide()
            SP.Open()
        end
    end
    return nil
end

--------------------------------------------------
-- Fenster
--------------------------------------------------

local frame, img, imgEdge, title, action, back, nextBtn, later, stepText
local navs, checks, rows = {}, {}, {}
local current, auto = 1, false

local function Bg(f, key, a) local c = C[key] WeintCodex.SetSolidBg(f, c[1], c[2], c[3], a or 1) end

local function Rule(parent, x1, y, x2)
    local t = parent:CreateTexture(nil, "ARTWORK")
    t:SetHeight(1)
    t:SetPoint("TOPLEFT", parent, "TOPLEFT", x1, y)
    t:SetPoint("TOPRIGHT", parent, "TOPLEFT", x2, y)
    t:SetColorTexture(C.border[1], C.border[2], C.border[3], 1)
    return t
end

local function Build()
    if frame then return frame end
    frame = CreateFrame("Frame", "WeintCodexSimGuide", UIParent)
    frame:SetSize(SG.WIDTH, SG.HEIGHT)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetClampedToScreen(true)
    -- Kleiner Bildschirm bei grosser Oberflaeche: verkleinern statt abschneiden.
    local h = Plain(Call(UIParent.GetHeight, UIParent))
    if type(h) == "number" and h > 0 and h < SG.HEIGHT + 20 then frame:SetScale(h / (SG.HEIGHT + 20)) end
    Bg(frame, "surface2", 0.985)
    WeintCodex.DrawBorder(frame, C.borderStrong[1], C.borderStrong[2], C.borderStrong[3], 1, 1)
    if type(_G.UISpecialFrames) == "table" then tinsert(_G.UISpecialFrames, "WeintCodexSimGuide") end
    frame:Hide()
    frame:SetScript("OnHide", function() SG.OnClosed() end)

    -- Linke Spalte
    local nav = CreateFrame("Frame", nil, frame)
    nav:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
    nav:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, 1)
    nav:SetWidth(SG.NAV_W)
    Bg(nav, "surface1", 1)
    local eb = WeintCodex.Eyebrow(nav, "Anleitung", { size = 9 })
    eb:SetPoint("TOPLEFT", nav, "TOPLEFT", 18, -20)
    local head = WeintCodex.Label(nav, "So geht der Sim", { size = 16, font = WeintCodex.Fonts.sansBold, color = "textBright" })
    head:SetPoint("TOPLEFT", nav, "TOPLEFT", 18, -36)
    for i, s in ipairs(SG.STEPS) do
        local b = CreateFrame("Button", nil, nav)
        b:SetSize(SG.NAV_W, 30)
        b:SetPoint("TOPLEFT", nav, "TOPLEFT", 0, -70 - (i - 1) * 32)
        b.bg = b:CreateTexture(nil, "BACKGROUND")
        b.bg:SetAllPoints(b)
        b.mark = b:CreateTexture(nil, "ARTWORK")
        b.mark:SetWidth(3)
        b.mark:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
        b.mark:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
        b.mark:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1)
        b.text = WeintCodex.Label(b, s.nav, { size = 13 })
        b.text:SetPoint("LEFT", b, "LEFT", 18, 0)
        b:SetScript("OnEnter", function() if current ~= i then b.bg:SetColorTexture(1, 1, 1, 0.04) end end)
        b:SetScript("OnLeave", function() if current ~= i then b.bg:SetColorTexture(1, 1, 1, 0) end end)
        b:SetScript("OnClick", function() SG.Go(i) end)
        navs[i] = b
    end

    -- Dein Stand
    local y = -70 - #SG.STEPS * 32 - 18
    Rule(nav, 18, y, SG.NAV_W - 18)
    local st = WeintCodex.Eyebrow(nav, "Dein Stand", { size = 9 })
    st:SetPoint("TOPLEFT", nav, "TOPLEFT", 18, y - 16)
    for i = 1, 5 do
        local b = CreateFrame("Button", nil, nav)
        b:SetSize(SG.NAV_W, 24)
        b:SetPoint("TOPLEFT", nav, "TOPLEFT", 0, y - 34 - (i - 1) * 24)
        b.dot = b:CreateTexture(nil, "ARTWORK")
        b.dot:SetSize(7, 7)
        b.dot:SetPoint("LEFT", b, "LEFT", 18, 0)
        b.text = WeintCodex.Label(b, "", { size = 12, color = "textNormal" })
        b.text:SetPoint("LEFT", b.dot, "RIGHT", 9, 0)
        b.value = WeintCodex.Label(b, "", { size = 11, justify = "RIGHT" })
        b.value:SetPoint("RIGHT", b, "RIGHT", -16, 0)
        b:SetScript("OnClick", function() local n = b.step and Index(b.step) if n then SG.Go(n) end end)
        checks[i] = b
    end

    -- Rechte Seite
    local x = SG.NAV_W + 22
    img = frame:CreateTexture(nil, "ARTWORK")
    img:SetSize(SG.IMG_W, SG.IMG_H)
    img:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -22)
    imgEdge = CreateFrame("Frame", nil, frame)
    imgEdge:SetPoint("TOPLEFT", img, "TOPLEFT", -1, 1)
    imgEdge:SetPoint("BOTTOMRIGHT", img, "BOTTOMRIGHT", 1, -1)
    WeintCodex.DrawBorder(imgEdge, C.border[1], C.border[2], C.border[3], 1, 1)

    title = WeintCodex.PageTitle(frame, "", { size = 20 })

    local close = CreateFrame("Button", nil, frame)
    close:SetSize(22, 22)
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    close:SetFrameLevel(frame:GetFrameLevel() + 5)
    local cx = WeintCodex.Label(close, "\195\151", { size = 15, justify = "CENTER" })
    cx:SetPoint("CENTER", close, "CENTER", 0, 0)
    close:SetScript("OnClick", function() SG.Hide() end)
    frame.close = close

    -- Fuss
    Rule(frame, x, -(SG.HEIGHT - 54), x + SG.IMG_W)
    action = WeintCodex.CreateButton(frame, { text = "", height = 30, kind = "secondary", backdrop = "surface2",
        onClick = function() if action.run then action.run() end end })
    action:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", x, 13)
    nextBtn = WeintCodex.CreateButton(frame, { text = "Weiter", width = 100, height = 30, kind = "primary", backdrop = "surface2",
        onClick = function() if current >= #SG.STEPS then SG.Hide() else SG.Go(current + 1) end end })
    nextBtn:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -20, 13)
    back = WeintCodex.CreateButton(frame, { text = "Zurück", width = 84, height = 30, kind = "secondary", backdrop = "surface2",
        onClick = function() SG.Go(current - 1) end })
    back:SetPoint("RIGHT", nextBtn, "LEFT", -8, 0)
    later = WeintCodex.CreateButton(frame, { text = "Später", width = 84, height = 30, kind = "ghost", backdrop = "surface2",
        tooltip = "Beim nächsten Einloggen noch einmal zeigen.", onClick = function() SG.Later() end })
    later:SetPoint("RIGHT", nextBtn, "LEFT", -8, 0)
    stepText = WeintCodex.Label(frame, "", { size = 11, color = "textDim" })
    stepText:SetPoint("RIGHT", back, "LEFT", -14, 0)
    return frame
end

local function Row(i)
    local r = rows[i]
    if not r then
        r = {
            n = WeintCodex.Label(frame, "", { size = 13, font = WeintCodex.Fonts.sansBold, color = "accentBright" }),
            t = WeintCodex.Label(frame, "", { size = 13, color = "textNormal" }),
        }
        r.t:SetJustifyV("TOP")
        r.t:SetWordWrap(true)
        if r.t.SetSpacing then r.t:SetSpacing(2) end
        rows[i] = r
    end
    return r
end

function SG.Render()
    if not frame then return end
    local s = SG.STEPS[current]
    for i, b in ipairs(navs) do
        local on = i == current
        b.bg:SetColorTexture(1, 1, 1, on and 0.07 or 0)
        b.mark:SetShown(on)
        local c = on and C.textBright or C.textMuted
        b.text:SetTextColor(c[1], c[2], c[3])
    end
    for i, c in ipairs(SG.Checks()) do
        local b = checks[i]
        local col = c.state == true and C.green or (c.state == false and (C.gold or C.textMuted)) or C.textDim
        b.dot:SetColorTexture(col[1], col[2], col[3], 1)
        b.text:SetText(c.label)
        b.value:SetText(c.text)
        b.step = c.step
    end

    local x = SG.NAV_W + 22
    local top = 24
    img:SetShown(s.shot ~= nil)
    imgEdge:SetShown(s.shot ~= nil)
    if s.shot then
        img:SetTexture(SG.MEDIA .. s.shot)
        top = 22 + SG.IMG_H + 16
    end
    title:SetText(s.title)
    title:ClearAllPoints()
    title:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -top)

    -- Jede Zeile haengt unter der vorigen: so braucht es keine gemessene Hoehe.
    local above, count = title, 0
    local function Line(mark, text, gap, color)
        count = count + 1
        local r = Row(count)
        local c = C[color or "textNormal"]
        r.t:SetTextColor(c[1], c[2], c[3])
        r.t:SetWidth(SG.IMG_W - (mark and 20 or 0))
        r.t:SetText(text)
        r.t:ClearAllPoints()
        -- Eingerueckte Zeilen haengen am linken Rand der Zeile darueber.
        local dx = (mark and 20 or 0) - (above ~= title and above.indent or 0)
        r.t:SetPoint("TOPLEFT", above, "BOTTOMLEFT", dx, -gap)
        r.t.indent = mark and 20 or 0
        r.n:SetText(mark and tostring(mark) or "")
        r.n:ClearAllPoints()
        r.n:SetPoint("TOPLEFT", r.t, "TOPLEFT", -20, 0)
        r.t:Show()
        r.n:SetShown(mark ~= nil)
        above = r.t
    end
    for _, r in ipairs(s.rows) do
        if r.q then
            Line(nil, r.q, 14, "textBright")
            Line(nil, r[1], 3, "textMuted")
        else
            local more = r.extra == "support" and SG.SupportText() or nil
            Line(r[1], more and (r[2] .. " " .. more) or r[2], 7)
        end
    end
    for i = count + 1, #rows do rows[i].t:Hide() rows[i].n:Hide() end

    local label, run = SG.Action(s)
    action.run = run
    action:SetShown(label ~= nil)
    if label then action:SetText(label) end
    WeintCodex.Pulse(action, label ~= nil)
    later:SetShown(auto and current == 1)
    back:SetShown(current > 1)
    nextBtn:SetText(current >= #SG.STEPS and "Fertig" or "Weiter")
    stepText:SetText(current > 1 and (current .. " / " .. #SG.STEPS) or "")
end

function SG.Go(i)
    if type(i) == "string" then i = Index(i) end
    if type(i) ~= "number" or not SG.STEPS[i] then return false end
    current = i
    SG.Render()
    return true
end

function SG.IsShown() return frame ~= nil and frame:IsShown() and true or false end
function SG.Current() return SG.STEPS[current].key end
function SG.Hide() if frame then frame:Hide() end end
-- Fuer den Prueflauf: Text der gezeigten Zeilen und der Knopf der Seite.
function SG.Lines()
    local out = {}
    for _, r in ipairs(rows) do if r.t:IsShown() then out[#out + 1] = r.t:GetText() end end
    return out
end
function SG.ActionButton() return action and action:IsShown() and action or nil end

--------------------------------------------------
-- Aufrufen
--------------------------------------------------

local function Store(create)
    local sd = WeintCodex.SavedData
    if type(sd) ~= "table" then return nil end
    if create and type(sd.simGuide) ~= "table" then sd.simGuide = {} end
    return type(sd.simGuide) == "table" and sd.simGuide or nil
end

local waiting, skip, shownAt = false, false, nil

local function MarkSeen()
    local st = Store(true)
    if st then st.edition = SG.EDITION end
end

local function Show(page, byItself)
    Build()
    auto = byItself
    current = page and Index(page) or 1
    SG.Render()
    frame:Show()
end

-- Von Hand: immer. page = Schluessel einer Seite.
function SG.Open(page)
    shownAt = nil
    Show(page, false)
    MarkSeen()
    return true
end

-- Von selbst aufgegangen gilt sie erst beim Schliessen als gesehen, und nur,
-- wenn sie wenigstens SEEN_SECS offen war (1.1.40.1). Vorher zaehlte schon das
-- Aufgehen: ein Neuladen oder ESC im falschen Moment, und sie kam nie wieder.
function SG.OnClosed()
    local at = shownAt
    shownAt = nil
    if not at then return end
    if (_G.GetTime and _G.GetTime() or 0) - at >= SG.SEEN_SECS then MarkSeen() end
    skip = true    -- in dieser Sitzung nicht noch einmal
    -- Der Hinweis auf einen neuen Sim hat auf sie gewartet.
    local t = _G.C_Timer
    if t and t.After then t.After(1, function() SP.Offer() end) end
end

-- Steht die Anleitung noch aus? Unbekannte Stufe = nein.
function SG.Pending()
    local lvl = SE.Level()
    if type(lvl) ~= "number" or lvl < SE.LEVEL then return false end
    if not WeintCodex.SavedData then return false end
    local st = Store(false)
    return (tonumber(st and st.edition) or 0) < SG.EDITION
end

-- Darf sie jetzt von selbst aufgehen?
function SG.Calm()
    if SP.Calm() ~= true then return false end
    if Plain(Call(_G.IsInInstance)) == true then return false end
    if SP.IsShown() then return false end    -- von Hand geoeffnet: abwarten
    local OB, WL = WeintCodex.Onboarding, WeintCodex.UIWelcome
    if OB and OB.IsShowing and OB.IsShowing() then return false end
    if WL and ((WL.IsShown and WL.IsShown()) or (WL.Pending and WL.Pending())) then return false end
    return true
end

-- Kommt sie in dieser Sitzung noch von selbst? Dann wartet der Hinweis auf
-- einen neuen Sim (modules/simprompt.lua): erst erklaeren, dann auffordern.
function SG.Waiting()
    return not skip and SG.Pending()
end

local function After(s, fn)
    local t = _G.C_Timer
    if t and t.After then t.After(s, fn) return true end
    return false
end

local function Retry()
    waiting = false
    SG.Offer()
end

function SG.Offer()
    if skip or SG.IsShown() or not SG.Pending() then return false end
    if not SG.Calm() then
        if not waiting then waiting = true After(SG.RETRY, Retry) end
        return false
    end
    Show(nil, true)
    shownAt = _G.GetTime and _G.GetTime() or 0
    return true
end

function SG.Later()
    local st = Store(true)
    if st then st.edition = nil end
    skip = true    -- bis zum naechsten Einloggen
    if shownAt then shownAt = math.huge end    -- "Spaeter" ist nicht "gesehen"
    SG.Hide()
    print(WeintCodex.AC .. "[WeintCodex]|r Die Sim-Anleitung kommt beim nächsten Einloggen wieder. Oder jetzt: /wc sim hilfe")
end
SG._reset = function() waiting, skip, auto, shownAt = false, false, false, nil end   -- nur fuer den Ladetest

local ev = CreateFrame("Frame")
SG.events = ev
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:SetScript("OnEvent", WeintCodex.Measured("Sim-Anleitung", function(self, event, a1)
    if event == "PLAYER_ENTERING_WORLD" then
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
        After(SG.LOGIN_DELAY, SG.Offer)
    else
        local lvl = Plain(a1)
        if type(lvl) == "number" and lvl >= SE.LEVEL then After(SG.LEVEL_DELAY, SG.Offer) end
    end
end))

-- /wcui speicher: interne Tabellen dieser Datei.
WeintCodex.Hold("modules/simguide.lua", function() return { rows = rows, navs = navs, checks = checks } end)
