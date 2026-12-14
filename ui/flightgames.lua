--------------------------------------------------
-- WeintCodex :: Komfort - Spiele waehrend des Flugs (6.78.0.0)
--------------------------------------------------
-- Wunsch: "waehrend der Flugzeit eine Abfrage, ob man ein Spiel spielen
-- will - Candy Crush, Mahjong, Moorhuhn. Am Ende des Fluges der Highscore,
-- und man kann ihn der Gilde mitteilen. Alles optional."
--
-- Drei eigene Spiele nach bekannten Spielideen - Namen und Bilder der
-- Vorbilder sind geschuetzte Marken und kommen hier nicht vor:
--   Juwelen     Drei gleiche in eine Reihe tauschen (Match-3).
--   Mahjong     Paare freier Steine abraeumen (Mahjong-Solitaer).
--   Huehnerjagd Ueber den Himmel flatternde Huehner anklicken.
-- Farben aus core/ui.lua (GameColors.raidMark1..8), das Huhn ist das
-- Symbol des Spiels (Interface\Icons, nichts mitgeliefert).
--
-- ABLAUF. Beim Abflug (PLAYER_CONTROL_LOST, danach UnitOnTaxi) fragt ein
-- kleines Fenster, ob und was man spielen will - "Nein" und "Nicht mehr
-- fragen" inklusive. Beim Landen (PLAYER_CONTROL_GAINED, nicht mehr
-- UnitOnTaxi) schliesst das Spiel, und ein Ergebnis nennt die Punkte des
-- Flugs und den Bestwert. "Der Gilde zeigen" schreibt eine Zeile in die
-- Chatzeile ("/g ..."), gesendet wird erst mit Enter durch den Spieler -
-- Addons duerfen nicht selbst in die Gilde schreiben (gemessen, 6.10.4.6).
-- Bestwerte kontoweit in WeintCodex_SavedData.flightGames, nie vor dem
-- Laden in eine Ersatztabelle. /wcui spiele oeffnet die Auswahl jederzeit.
--
-- Kein Takt ausser bei der Huehnerjagd, und der legt nichts je Bild an.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UIFlightGames = {}

local FG = WeintCodex.UIFlightGames
local K = WeintCodex.UIKit
local C = WeintCodex.Colors
local GC = WeintCodex.GameColors
local KEY = "comfort"

FG.DEFAULTS = { flightGames = true, flightGamesShare = true }
FG.GAMES = {
    { key = "jewels",  name = "Juwelen",     hint = "Zwei Nachbarn tauschen – drei Gleiche in einer Reihe verschwinden. Vier ergeben einen Blitzstein (räumt Reihe oder Spalte), L oder T einen Sprengstein (räumt 3 × 3), fünf ein Prisma (räumt eine ganze Farbe). Zwei Sondersteine miteinander tauschen – das gibt Extras. Übrige Sondersteine zählen beim Landen als Schlussbonus." },
    { key = "mahjong", name = "Mahjong",     hint = "Zwei gleiche freie Steine anklicken. Frei ist ein Stein ohne Stein darauf und mit freier linker oder rechter Seite." },
    { key = "hunt",    name = "Hühnerjagd",  hint = "Hühner anklicken: Küken und Goldhuhn bringen viel, Zombiehühner brauchen zwei Treffer – Finger weg vom roten Bombenhuhn!" },
    -- 1.0.8.0 (Wunsch: "zwei neue Flugspiele"): Gedaechtnis und Folge.
    { key = "pairs",   name = "Paare",       hint = "Zwei Karten aufdecken – gleiche Zauber bleiben liegen. Wer sich mehr merkt, verdeckt weniger." },
    { key = "runes",   name = "Runenfolge",  hint = "Die Runen leuchten nacheinander auf – klick sie in derselben Folge nach. Jede Runde eine mehr." },
    -- 1.1.11.0 (Wunsch: "ein Autorennen").
    { key = "race",    name = "Autorennen",  hint = "Rennen in 3D: Dein Wagen folgt der Maus. Langsamere Wagen überholen, Münzen einsammeln, Ölflecken meiden, auf der Straße bleiben. Drei Leben – es wird immer schneller." },
}
-- 1.1.11.0 (Wunsch: "2 Reihen à 3 Spiele, kompakter"): kurze Zeile auf der
-- Karte, die ganze Erklaerung im Tooltip der Karte.
FG.SHORT = { jewels = "Drei in eine Reihe", mahjong = "Paare abräumen", hunt = "Hühner treffen",
    pairs = "Merken und aufdecken", runes = "Folge nachspielen", race = "Überholen und ausweichen" }
FG.W, FG.WIN_H = 440, 620   -- nicht FG.H: das ist die Huehnerjagd
FG.CARD_COLS, FG.CARD_GAP, FG.CARD_H = 3, 10, 196  -- Auswahl: 2 Reihen a 3 (1.1.11.0; 1.1.14.0 mit Bestwert je Karte)
FG.BOARD = 400
FG.FOOT_Y = 42       -- Linie ueber der Fusszeile der Auswahl (1.1.14.0)
FG.HUHN = "Interface\\Icons\\Spell_Magic_PolymorphChicken"

local win, views = nil, {}
local BuildPairs, BuildRunes   -- weiter unten (1.0.8.0)
local BuildRace               -- weiter unten (1.1.11.0)
local Build   -- Fenster (weiter unten)
FG.views = views
FG.flight = { on = false, scores = {}, game = nil, to = nil }

local function Rand(n) return math.random(1, n) end

function FG.Active() return K.IsActive(KEY) and K.Get(KEY, "flightGames") ~= false end

-- Bestwerte, kontoweit. nil vor dem Laden.
function FG.Best(create)
    local sd = _G.WeintCodex_SavedData
    if type(sd) ~= "table" then return nil end
    if type(sd.flightGames) ~= "table" then
        if not create then return nil end
        sd.flightGames = { best = {} }
    end
    if type(sd.flightGames.best) ~= "table" then sd.flightGames.best = {} end
    return sd.flightGames.best
end

function FG.NameOf(key)
    for _, g in ipairs(FG.GAMES) do if g.key == key then return g.name end end
    return key
end

-- Punkte im laufenden Spiel; merkt sich je Flug das Beste je Spiel.
function FG.AddScore(n)
    local f = FG.flight
    f.points = (f.points or 0) + n
    if f.game and (f.scores[f.game] or 0) < f.points then f.scores[f.game] = f.points end
    if win and win.score then win.score:SetText(tostring(f.points) .. " Punkte") end
end

--------------------------------------------------
-- Bausteine
--------------------------------------------------

local function Button(parent, text, w, h, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w or 120, h or 26)
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(b)
    local s = C.surface2 or C.surface1
    bg:SetColorTexture(s[1], s[2], s[3], 0.95)
    b.bg = bg
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(b)
    hl:SetColorTexture(1, 1, 1, 0.06)
    -- 1.1.14.0 ("sieht noch sehr amateurhaft aus"): feiner Rand, unter der
    -- Maus im Akzent - wie die Karten der Auswahl.
    local bc = C.border
    b.edge = K.Border(b, 1, bc[1], bc[2], bc[3], 1)
    b:HookScript("OnEnter", function(self) FG.EdgeHot(self.edge, true) end)
    b:HookScript("OnLeave", function(self) FG.EdgeHot(self.edge, false) end)
    b.text = K.NewText(b, 12)
    b.text:SetPoint("CENTER")
    b.text:SetText(text or "")
    if onClick then b:SetScript("OnClick", onClick) end
    return b
end
FG.Button = Button

-- Rand unter der Maus: Akzent, sonst die ruhige Randfarbe.
function FG.EdgeHot(edge, on)
    if not edge then return end
    local c = on and C.accent or C.border
    edge:SetColor(c[1], c[2], c[3], on and 0.9 or 1)
end

-- 14633 -> "14.633" (Bestwerte auf den Karten).
function FG.Points(n)
    if type(n) ~= "number" then return nil end
    local s = tostring(math.floor(n + 0.5))
    local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
    return (out:gsub("^%.", ""))
end

-- Einblenden einer Karte: kurz unsichtbar und tiefer, dann hinauf und
-- sichtbar - je Karte etwas spaeter (1.1.14.0). Gebaut einmal, nie ein Fehler.
local function Rise(f, delay)
    local ok, ag = pcall(f.CreateAnimationGroup, f)
    if not ok or not ag then return nil end
    local done = pcall(function()
        local j = ag:CreateAnimation("Translation") j:SetOffset(0, -12) j:SetDuration(0) j:SetOrder(1)
        local w = ag:CreateAnimation("Alpha") w:SetFromAlpha(0) w:SetToAlpha(0) w:SetDuration(delay) w:SetOrder(1)
        local u = ag:CreateAnimation("Translation") u:SetOffset(0, 12) u:SetDuration(0.3) u:SetOrder(2)
        if u.SetSmoothing then u:SetSmoothing("OUT") end
        local a = ag:CreateAnimation("Alpha") a:SetFromAlpha(0) a:SetToAlpha(1) a:SetDuration(0.25) a:SetOrder(2)
    end)
    return done and ag or nil
end

local function View(name)
    local v = CreateFrame("Frame", nil, win)
    v:SetPoint("TOPLEFT", win, "TOPLEFT", 20, -68)
    v:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -20, 20)
    v:Hide()
    views[name] = v
    return v
end

local function Show(name)
    for k, v in pairs(views) do v:SetShown(k == name) end
    if win.score then win.score:SetShown(FG.CODE[name] ~= nil) end
end
FG.ShowView = Show

--------------------------------------------------
-- Juwelen (Match-3)
--------------------------------------------------

local J = { N = 8, KINDS = 6, PRISM = 7, grid = {}, spec = {}, cells = {}, sel = nil }
J.GEMS = { "gem1", "gem2", "gem3", "gem4", "gem5", "gem6", "gem7" }
FG.J = J

--------------------------------------------------
-- Sondersteine (1.1.15.0, Wunsch: "Boni fuer 4er oder 5er, alles, was
-- Candy Crush macht"). Die Regeln des Genres, eigene Namen, eigenes Bild:
--   4 in einer Reihe  -> Blitzstein ("h"/"v"): raeumt seine Reihe bzw. Spalte
--   L- oder T-Form    -> Sprengstein ("b"): raeumt 3 x 3 um sich
--   5 in einer Reihe  -> Prisma ("p", Art 7, media/ui/gem7.tga): mit einem
--                        Stein getauscht verschwindet dessen ganze Farbe
-- Zwei Sondersteine getauscht: Kreuzblitz (Reihe + Spalte), Feuerkreuz
-- (drei Reihen + drei Spalten), Grosssprengung (5 x 5), Prisma mit
-- Blitz-/Sprengstein (jeder Stein der Farbe wird dazu und zuendet), zwei
-- Prismen (das ganze Brett). Wird ein Sonderstein mit abgeraeumt, zuendet
-- er - Ketten zaehlen weiter. Beim Landen gibt jeder uebrige Sonderstein
-- einen Schlussbonus. Keine Levels, keine Leben, kein Laden: es ist ein
-- Spiel fuer die Dauer eines Flugs.
--------------------------------------------------
J.BONUS = { h = 60, v = 60, b = 100, p = 200 }      -- fuers Erschaffen
J.SWAP_BONUS = 100                                  -- zwei Sondersteine getauscht
J.LEFT_BONUS = { h = 50, v = 50, b = 80, p = 150 }  -- Schlussbonus je Stein
J.NAMES = { h = "Blitzstein", v = "Blitzstein", b = "Sprengstein", p = "Prisma" }
J.PRAISE = { [3] = "Stark!", [4] = "Großartig!", [5] = "Unglaublich!" }
J.RANK = { h = 1, v = 1, b = 2, p = 3 }

local function Spec(r, c)
    local row = J.spec[r]
    return row and row[c] or nil
end
local function SetSpec(r, c, v)
    local row = J.spec[r]
    if not row then row = {} J.spec[r] = row end
    row[c] = v
end
J.Spec, J.SetSpec = Spec, SetSpec

-- Darstellung je Feld: Versatz (dx, dy), Groesse und Deckkraft des Steins
-- - nur die Animation aendert sie, JPaint setzt sie auf Ruhe zurueck.
-- Die Zeichen der Sondersteine haengen am Stein und wandern mit.
local function JPlace(cell)
    cell.gem:ClearAllPoints()
    cell.gem:SetPoint("CENTER", cell, "CENTER", cell.dx or 0, cell.dy or 0)
    local s = (J.GEM or 38) * (cell.scale or 1)
    cell.gem:SetSize(s, s)
    local a = cell.alpha or 1
    cell.gem:SetAlpha(a)
    cell.l1:SetAlpha(a)
    cell.l2:SetAlpha(a)
end

-- Zeichen eines Sondersteins: Blitzstein zwei helle Streifen in seiner
-- Richtung, Sprengstein ein goldener Ring mit Schein, Prisma ein weisser
-- Schein. Nur beim Wechsel neu verankert.
local function JDeco(cell, sp)
    if cell.sp == sp then return end
    cell.sp = sp
    local g = cell.gem
    cell.l1:ClearAllPoints()
    cell.l2:ClearAllPoints()
    if sp == "h" then
        cell.l1:SetPoint("LEFT", g, "LEFT", 4, 4) cell.l1:SetPoint("RIGHT", g, "RIGHT", -4, 4) cell.l1:SetHeight(3)
        cell.l2:SetPoint("LEFT", g, "LEFT", 4, -4) cell.l2:SetPoint("RIGHT", g, "RIGHT", -4, -4) cell.l2:SetHeight(3)
    elseif sp == "v" then
        cell.l1:SetPoint("TOP", g, "TOP", -4, -4) cell.l1:SetPoint("BOTTOM", g, "BOTTOM", -4, 4) cell.l1:SetWidth(3)
        cell.l2:SetPoint("TOP", g, "TOP", 4, -4) cell.l2:SetPoint("BOTTOM", g, "BOTTOM", 4, 4) cell.l2:SetWidth(3)
    end
    cell.l1:SetShown(sp == "h" or sp == "v")
    cell.l2:SetShown(sp == "h" or sp == "v")
    cell.ring:SetShown(sp == "b")
    cell.aura:SetShown(sp == "b" or sp == "p")
    local c = (sp == "b") and (C.goldBright or C.gold) or C.textBright
    cell.aura:SetVertexColor(c[1], c[2], c[3], 1)
end

local function JPaint()
    J.nSpecial = 0
    for r = 1, J.N do
        for c = 1, J.N do
            local cell, kind = J.cells[r][c], J.grid[r][c]
            -- 6.81.0.0 (Wunsch: "sollen nach Kristallen aussehen"): je Art ein
            -- eigener geschliffener Stein (media/ui/gem1..7.tga, gebaut mit
            -- .github/scripts/make_gems.py), Farbe im Bild - kein Einfaerben.
            if kind ~= 0 and cell.kind ~= kind then
                cell.gem:SetTexture(K.MEDIA .. J.GEMS[kind])
                cell.kind = kind
            end
            cell.gem:SetShown(kind ~= 0)
            local sp = kind ~= 0 and Spec(r, c) or nil
            if sp then J.nSpecial = J.nSpecial + 1 end
            JDeco(cell, sp)
            cell.sel:SetShown(J.sel ~= nil and J.sel[1] == r and J.sel[2] == c)
            cell.dx, cell.dy, cell.scale, cell.alpha = 0, 0, 1, 1
            JPlace(cell)
        end
    end
end

J.Paint = JPaint

local function Key(r, c) return r * 100 + c end
local function RC(k) return math.floor(k / 100), k % 100 end

-- Alle Reihen von drei oder mehr gleichen Steinen (Prismen passen zu nichts).
function J.Runs(g)
    g = g or J.grid
    local runs, N, P = {}, J.N, J.PRISM
    for r = 1, N do
        local c = 1
        while c <= N do
            local k, e = g[r][c], c
            while e < N and g[r][e + 1] == k do e = e + 1 end
            if k ~= 0 and k ~= P and e - c >= 2 then runs[#runs + 1] = { k = k, r = r, c = c, len = e - c + 1, dir = "h" } end
            c = e + 1
        end
    end
    for c = 1, N do
        local r = 1
        while r <= N do
            local k, e = g[r][c], r
            while e < N and g[e + 1][c] == k do e = e + 1 end
            if k ~= 0 and k ~= P and e - r >= 2 then runs[#runs + 1] = { k = k, r = r, c = c, len = e - r + 1, dir = "v" } end
            r = e + 1
        end
    end
    return runs
end

local function RunKey(run, i)
    if run.dir == "h" then return Key(run.r, run.c + i) end
    return Key(run.r + i, run.c)
end

-- Alle Steine, die in einer Dreierreihe (oder laenger) liegen.
function J.Matches(g)
    local hit, n = {}, 0
    for _, run in ipairs(J.Runs(g)) do
        for i = 0, run.len - 1 do
            local k = RunKey(run, i)
            if not hit[k] then hit[k] = true n = n + 1 end
        end
    end
    return hit, n
end

-- Haeufigste Farbe auf dem Brett (ein Prisma, das mitgerissen wird, nimmt sie).
function J.MostColour()
    local cnt, best, bk = {}, 0, nil
    for r = 1, J.N do
        for c = 1, J.N do
            local k = J.grid[r][c]
            if k >= 1 and k <= J.KINDS then
                cnt[k] = (cnt[k] or 0) + 1
                if cnt[k] > best or (cnt[k] == best and k < bk) then best, bk = cnt[k], k end
            end
        end
    end
    return bk
end

-- Ein Feld dazu; ein Sonderstein darin, der noch nicht gezuendet hat, kommt
-- in die Schlange.
local function Add(st, r, c)
    if r < 1 or c < 1 or r > J.N or c > J.N or J.grid[r][c] == 0 then return end
    local k = Key(r, c)
    if st.hit[k] then return end
    st.hit[k] = true
    if Spec(r, c) and not st.fired[k] then st.queue[#st.queue + 1] = k end
end

-- Wirkung eines Sondersteins: Felder in st.hit, Bild in st.fx.
function J.Fire(st, r, c, sp)
    local fx = st.fx
    if sp == "h" then
        for x = 1, J.N do Add(st, r, x) end
        fx[#fx + 1] = { "row", r }
    elseif sp == "v" then
        for y = 1, J.N do Add(st, y, c) end
        fx[#fx + 1] = { "col", c }
    elseif sp == "b" then
        for y = r - 1, r + 1 do for x = c - 1, c + 1 do Add(st, y, x) end end
        fx[#fx + 1] = { "area", r, c, 1 }
    elseif sp == "p" then
        local k = J.MostColour()
        if k then
            for y = 1, J.N do for x = 1, J.N do if J.grid[y][x] == k then Add(st, y, x) end end end
        end
        fx[#fx + 1] = { "board" }
    end
end

-- Schlange abarbeiten: jeder getroffene Sonderstein zuendet einmal.
local function Chain(st)
    local qi = 1
    while qi <= #st.queue do
        local k = st.queue[qi]
        qi = qi + 1
        if not st.fired[k] then
            st.fired[k] = true
            local r, c = RC(k)
            J.Fire(st, r, c, Spec(r, c))
        end
    end
end

local function Finish(st)
    local n = 0
    for _ in pairs(st.hit) do n = n + 1 end
    st.n = n
    return st
end

local function NewState()
    return { hit = {}, fired = {}, queue = {}, fx = {}, spawns = {} }
end

-- Was nach einem Zug (a1/a2: die getauschten Felder) oder einem Nachrutschen
-- abgeraeumt wird und welche Sondersteine dabei entstehen. nil: nichts.
function J.Plan(a1, a2)
    local runs = J.Runs()
    if #runs == 0 then return nil end
    -- Gruppen: Reihen derselben Farbe, die sich ein Feld teilen (L, T, +).
    local owner, groups = {}, {}
    for _, run in ipairs(runs) do
        local g
        for i = 0, run.len - 1 do
            local og = owner[RunKey(run, i)]
            if og and not og.dead and og ~= g then
                if g then
                    for kk in pairs(og.cells) do g.cells[kk] = true owner[kk] = g end
                    for _, rr in ipairs(og.runs) do g.runs[#g.runs + 1] = rr end
                    og.dead = true
                else
                    g = og
                end
            end
        end
        if not g then
            g = { k = run.k, cells = {}, runs = {} }
            groups[#groups + 1] = g
        end
        g.runs[#g.runs + 1] = run
        for i = 0, run.len - 1 do
            local k = RunKey(run, i)
            g.cells[k] = true
            owner[k] = g
        end
    end
    local st = NewState()
    for _, g in ipairs(groups) do
        if not g.dead then
            local maxLen, long, hasH, hasV = 0, nil, false, false
            for _, run in ipairs(g.runs) do
                if run.len > maxLen then maxLen, long = run.len, run end
                if run.dir == "h" then hasH = true else hasV = true end
            end
            local sp
            if maxLen >= 5 then sp = "p" elseif hasH and hasV then sp = "b" elseif maxLen == 4 then sp = long.dir end
            for k in pairs(g.cells) do st.hit[k] = true end
            if sp then
                local at
                if a1 and g.cells[a1] then at = a1 elseif a2 and g.cells[a2] then at = a2 end
                if not at and sp == "b" then
                    -- wo sich die Reihen kreuzen
                    local seen = {}
                    for _, run in ipairs(g.runs) do
                        for i = 0, run.len - 1 do
                            local k = RunKey(run, i)
                            if seen[k] then at = k end
                            seen[k] = true
                        end
                    end
                end
                at = at or RunKey(long, math.floor((long.len - 1) / 2))
                st.spawns[at] = { kind = (sp == "p") and J.PRISM or g.k, spec = sp }
                if not st.made or J.RANK[sp] > J.RANK[st.made] then st.made = sp end
            end
        end
    end
    -- Mitgerissene Sondersteine zuenden.
    for k in pairs(st.hit) do
        local r, c = RC(k)
        if Spec(r, c) then st.queue[#st.queue + 1] = k end
    end
    Chain(st)
    -- Wo ein neuer Sonderstein entsteht, bleibt ein Stein liegen.
    for k in pairs(st.spawns) do st.hit[k] = nil end
    return Finish(st)
end

-- Zwei Sondersteine (oder ein Prisma mit irgendeinem Stein) getauscht.
-- Nach dem Tausch stehen sie auf (r1, c1) und (r2, c2). nil: kein solcher Tausch.
function J.PlanSwap(r1, c1, r2, c2)
    local s1, s2 = Spec(r1, c1), Spec(r2, c2)
    if not (s1 == "p" or s2 == "p" or (s1 and s2)) then return nil end
    local st = NewState()
    local k1, k2 = Key(r1, c1), Key(r2, c2)
    st.hit[k1], st.hit[k2], st.fired[k1], st.fired[k2] = true, true, true, true
    st.special = true
    if s1 == "p" and s2 == "p" then
        for y = 1, J.N do for x = 1, J.N do Add(st, y, x) end end
        st.fx[#st.fx + 1] = { "board" }
        st.label = "Alles abgeräumt!"
    elseif s1 == "p" or s2 == "p" then
        local orow, ocol, os = r2, c2, s2
        if s2 == "p" then orow, ocol, os = r1, c1, s1 end
        local kind = J.grid[orow][ocol]
        for y = 1, J.N do
            for x = 1, J.N do
                if J.grid[y][x] == kind and not (y == orow and x == ocol) then
                    if os == "h" or os == "v" then SetSpec(y, x, (Rand(2) == 1) and "h" or "v")
                    elseif os == "b" then SetSpec(y, x, "b") end
                    Add(st, y, x)
                end
            end
        end
        if os == "h" or os == "v" or os == "b" then
            st.fired[Key(orow, ocol)] = nil
            st.queue[#st.queue + 1] = Key(orow, ocol)
        end
        st.fx[#st.fx + 1] = { "board" }
        st.label = (os == "b" and "Sprengregen!") or ((os == "h" or os == "v") and "Blitzgewitter!") or "Prisma!"
    else
        local bombs = ((s1 == "b") and 1 or 0) + ((s2 == "b") and 1 or 0)
        if bombs == 2 then
            for y = r2 - 2, r2 + 2 do for x = c2 - 2, c2 + 2 do Add(st, y, x) end end
            st.fx[#st.fx + 1] = { "area", r2, c2, 2 }
            st.label = "Großsprengung!"
        elseif bombs == 1 then
            for d = -1, 1 do
                for i = 1, J.N do Add(st, r2 + d, i) Add(st, i, c2 + d) end
                if r2 + d >= 1 and r2 + d <= J.N then st.fx[#st.fx + 1] = { "row", r2 + d } end
                if c2 + d >= 1 and c2 + d <= J.N then st.fx[#st.fx + 1] = { "col", c2 + d } end
            end
            st.label = "Feuerkreuz!"
        else
            for i = 1, J.N do Add(st, r2, i) Add(st, i, c2) end
            st.fx[#st.fx + 1] = { "row", r2 }
            st.fx[#st.fx + 1] = { "col", c2 }
            st.label = "Kreuzblitz!"
        end
    end
    Chain(st)
    return Finish(st)
end

-- Punkte eines Abraeumens.
function J.Points(st, combo)
    local p = st.n * 10 * (combo or 1)
    if st.made then p = p + J.BONUS[st.made] end
    if st.special then p = p + J.SWAP_BONUS end
    return p
end

local function Swap(r1, c1, r2, c2)
    J.grid[r1][c1], J.grid[r2][c2] = J.grid[r2][c2], J.grid[r1][c1]
    local s1, s2 = Spec(r1, c1), Spec(r2, c2)
    SetSpec(r1, c1, s2)
    SetSpec(r2, c2, s1)
end

-- Ein moeglicher Zug: r, c, r2, c2 - oder nil. Ein Prisma geht immer, zwei
-- benachbarte Sondersteine auch.
function J.FindMove()
    local N = J.N
    for r = 1, N do
        for c = 1, N do
            if Spec(r, c) == "p" and J.grid[r][c] ~= 0 then
                if c < N then return r, c, r, c + 1 end
                return r, c - 1, r, c
            end
        end
    end
    for r = 1, N do
        for c = 1, N do
            for d = 1, 2 do
                local r2, c2 = r + (d == 2 and 1 or 0), c + (d == 1 and 1 or 0)
                if r2 <= N and c2 <= N then
                    if Spec(r, c) and Spec(r2, c2) then return r, c, r2, c2 end
                    Swap(r, c, r2, c2)
                    local _, n = J.Matches()
                    Swap(r, c, r2, c2)
                    if n > 0 then return r, c, r2, c2 end
                end
            end
        end
    end
    return nil
end

-- Gibt es noch einen Zug?
function J.HasMove() return J.FindMove() ~= nil end

function J.Fill()
    for r = 1, J.N do
        J.grid[r] = J.grid[r] or {}
        J.spec[r] = {}
        for c = 1, J.N do
            local k
            repeat
                k = Rand(J.KINDS)
            until not ((c > 2 and J.grid[r][c - 1] == k and J.grid[r][c - 2] == k)
                    or (r > 2 and J.grid[r - 1][c] == k and J.grid[r - 2][c] == k))
            J.grid[r][c] = k
        end
    end
    if not J.HasMove() then return J.Fill() end
end

local function Fall(r, c, n)
    local row = J.cells[r]
    if row and row[c] then row[c].fall = n end
end

-- Abraeumen, neue Sondersteine setzen, nachrutschen, oben auffuellen. Jede
-- Zelle merkt sich, wie weit ihr Stein faellt (fuer die Animation).
function J.Apply(st)
    for k in pairs(st.hit) do
        local r, c = RC(k)
        J.grid[r][c] = 0
        SetSpec(r, c, nil)
    end
    for k, s in pairs(st.spawns) do
        local r, c = RC(k)
        J.grid[r][c] = s.kind
        SetSpec(r, c, s.spec)
    end
    for c = 1, J.N do
        local w = J.N
        for r = J.N, 1, -1 do
            if J.grid[r][c] ~= 0 then
                if w ~= r then
                    J.grid[w][c] = J.grid[r][c]
                    SetSpec(w, c, Spec(r, c))
                    J.grid[r][c] = 0
                    SetSpec(r, c, nil)
                end
                Fall(w, c, w - r)
                w = w - 1
            end
        end
        for r = w, 1, -1 do
            J.grid[r][c] = Rand(J.KINDS)
            SetSpec(r, c, nil)
            Fall(r, c, w)
        end
    end
end

-- Abraeumen, nachrutschen, auffuellen - bis nichts mehr passt (ohne Bild).
function J.Resolve()
    local combo, total = 0, 0
    while true do
        local st = J.Plan()
        if not st then break end
        combo = combo + 1
        total = total + J.Points(st, combo)
        J.Apply(st)
    end
    for r = 1, J.N do for c = 1, J.N do Fall(r, c, 0) end end
    if total > 0 then FG.AddScore(total) end
    if not J.HasMove() then J.Fill() end
    return total
end

-- Schlussbonus beim Landen: jeder uebrige Sonderstein zaehlt (und ist dann weg).
function J.Leftover()
    local sum = 0
    for r = 1, J.N do
        for c = 1, J.N do
            local sp = Spec(r, c)
            if sp and J.grid[r] and J.grid[r][c] ~= 0 then
                sum = sum + (J.LEFT_BONUS[sp] or 0)
                SetSpec(r, c, nil)
            end
        end
    end
    J.lastBonus = sum > 0 and sum or nil
    if sum > 0 then FG.AddScore(sum) end
    return sum
end

--------------------------------------------------
-- Juwelen: Animation (6.78.1.0, Wunsch: "Animationen wie bei Candy Crush")
--------------------------------------------------
-- Tauschen gleitet, Treffer blaehen sich auf und verblassen, Steine fallen
-- nach, neue fallen von oben herein, Ketten zaehlen hoch ("Kette x2!").
-- Ein Takt nur, solange etwas laeuft; je Bild keine neue Tabelle. Waehrend
-- einer Animation nimmt das Brett keinen Klick an.
J.anim = { phase = nil, t = 0, dur = 0 }
J.SWAP, J.POP, J.FALL = 0.14, 0.2, 0.24
local pop = { t = 9, dur = 0.9 }

local function Ease(p) return p * p * (3 - 2 * p) end

function J.PopText(text)
    if not J.popText then return end
    J.popText:SetText(text)
    pop.t = 0
    J.popText:Show()
    J.board:SetScript("OnUpdate", J.Tick)
end

local function JNow() return _G.GetTime and K.Plain(_G.GetTime()) or 0 end

local function StartPhase(phase, dur)
    local a = J.anim
    a.phase, a.t, a.dur, a.since = phase, 0, dur, JNow()
    J.idle = 0
    J.board:SetScript("OnUpdate", J.Tick)
end

--------------------------------------------------
-- Juwelen: Lichter der Sondersteine (1.1.15.0). Ein fester Vorrat an
-- Flaechen - Strahl ueber Reihe oder Spalte, Blitz ueber einer Flaeche, ein
-- Aufleuchten des Bretts -, je Bild nur Deckkraft und Groesse.
--------------------------------------------------
J.FX_N, J.FX_DUR = 14, 0.4
J.fx = {}

function J.StartFX(list)
    if not J.fxTop then return end
    local size, N = J.SIZE, J.N
    for _, e in ipairs(list or {}) do
        local slot
        for i = 1, J.FX_N do
            local s = J.fx[i]
            if s.t >= J.FX_DUR then slot = s break end
        end
        if not slot then return end
        local t = slot.tex
        t:ClearAllPoints()
        local col = C.textBright
        if e[1] == "row" then
            t:SetPoint("LEFT", J.board, "TOPLEFT", 0, -(e[2] - 0.5) * size)
            t:SetPoint("RIGHT", J.board, "TOPRIGHT", 0, -(e[2] - 0.5) * size)
            slot.kind, slot.full = "row", size * 0.8
            t:SetHeight(2)
        elseif e[1] == "col" then
            t:SetPoint("TOP", J.board, "TOPLEFT", (e[2] - 0.5) * size, 0)
            t:SetPoint("BOTTOM", J.board, "BOTTOMLEFT", (e[2] - 0.5) * size, 0)
            slot.kind, slot.full = "col", size * 0.8
            t:SetWidth(2)
        elseif e[1] == "area" then
            local w = (2 * e[4] + 1) * size
            t:SetPoint("CENTER", J.board, "TOPLEFT", (e[3] - 0.5) * size, -(e[2] - 0.5) * size)
            t:SetSize(w, w)
            slot.kind, slot.full = "area", w
            col = C.goldBright or C.gold
        else
            t:SetAllPoints(J.board)
            slot.kind, slot.full = "board", 0
        end
        t:SetVertexColor(col[1], col[2], col[3], 1)
        t:SetAlpha(slot.kind == "board" and 0.35 or 0.9)
        t:Show()
        slot.t = 0
    end
end

function J.FXTick(el)
    for i = 1, J.FX_N do
        local s = J.fx[i]
        if s and s.t < J.FX_DUR then
            s.t = s.t + el
            local p = math.min(1, s.t / J.FX_DUR)
            local fade = (1 - p) * (1 - p)
            if s.kind == "row" then
                s.tex:SetHeight(2 + s.full * math.min(1, p * 3))
                s.tex:SetAlpha(0.9 * fade)
            elseif s.kind == "col" then
                s.tex:SetWidth(2 + s.full * math.min(1, p * 3))
                s.tex:SetAlpha(0.9 * fade)
            elseif s.kind == "area" then
                local w = s.full * (0.6 + 0.4 * math.min(1, p * 2))
                s.tex:SetSize(w, w)
                s.tex:SetAlpha(0.8 * fade)
            else
                s.tex:SetAlpha(0.35 * fade)
            end
            if p >= 1 then s.tex:Hide() end
        end
    end
end

-- Sondersteine pulsieren leicht (Ring und Schein), nur wenn welche da sind.
J.glowT = 0
function J.DecoTick(el)
    if (J.nSpecial or 0) == 0 then return end
    J.glowT = J.glowT + el
    local pulse = 0.55 + 0.45 * math.sin(J.glowT * 4)
    for r = 1, J.N do
        for c = 1, J.N do
            local cell = J.cells[r][c]
            local sp = cell.sp
            if sp then
                local a = cell.alpha or 1
                if sp == "b" then
                    cell.ring:SetAlpha(a * (0.6 + 0.4 * pulse))
                    cell.aura:SetAlpha(a * 0.55 * pulse)
                elseif sp == "p" then
                    cell.aura:SetAlpha(a * (0.35 + 0.5 * pulse))
                else
                    cell.l1:SetAlpha(a * (0.7 + 0.3 * pulse))
                    cell.l2:SetAlpha(a * (0.7 + 0.3 * pulse))
                end
            end
        end
    end
end

-- Treffer suchen und, wenn welche da sind, aufblaehen lassen.
local function StartPop(st)
    local a = J.anim
    a.combo = (a.combo or 0) + 1
    a.plan, a.hit, a.n = st, st.hit, st.n
    J.StartFX(st.fx)
    StartPhase("pop", J.POP)
end

local function TryPop(a1, a2)
    local st = J.Plan(a1, a2)
    if not st then
        J.anim.phase = nil
        if not J.HasMove() then
            J.Fill()
            JPaint()
            J.PopText("Neu gemischt")
        end
        return false
    end
    StartPop(st)
    return true
end

-- Treffer weg, Punkte, neue Sondersteine, nachrutschen.
local function Collapse()
    local a = J.anim
    local st = a.plan
    local pts = J.Points(st, a.combo)
    FG.AddScore(pts)
    local word = st.label or (st.made and (J.NAMES[st.made] .. "!")) or J.PRAISE[math.min(a.combo, 5)]
    local text = "+" .. pts
    if word then text = text .. "   " .. word end
    if a.combo > 1 then text = text .. "   Kette x" .. a.combo end
    J.PopText(text)
    J.Apply(st)
    JPaint()
    local size = J.SIZE
    for r = 1, J.N do
        for c = 1, J.N do
            local cell = J.cells[r][c]
            cell.dy = (cell.fall or 0) * size
            JPlace(cell)
        end
    end
    StartPhase("fall", J.FALL)
end

-- 1.1.14.2 (Meldung: "er kann nichts mehr druecken"): ein Fehler im Takt
-- liess die Animation fuer immer "laufen" - und waehrend einer Animation
-- nimmt das Brett keinen Klick. Der Takt laeuft jetzt geschuetzt; scheitert
-- er, steht das Brett still und sagt, dass man neu starten kann.
function J.Tick(self, el)
    local ok, err = pcall(J.Step, self, el)
    if not ok then
        J.lastError = tostring(err)
        J.anim.phase = nil
        if self and self.SetScript then self:SetScript("OnUpdate", nil) end
        J.ShowStuck()
    end
end

function J.Step(self, el)
    el = el or 0
    if pop.t < pop.dur then
        pop.t = pop.t + el
        local p = math.min(1, pop.t / pop.dur)
        J.popText:SetAlpha(1 - p * p)
        J.popText:ClearAllPoints()
        J.popText:SetPoint("CENTER", self, "CENTER", 0, 20 + 30 * p)
        if p >= 1 then J.popText:Hide() end
    end
    local a = J.anim
    if a.phase then
        a.t = a.t + el
        local p = math.min(1, a.t / a.dur)
        local e = Ease(p)
        if a.phase == "swap" or a.phase == "unswap" then
            local k = (a.phase == "swap") and e or (1 - e)
            a.c1.dx, a.c1.dy = a.vx * k, a.vy * k
            a.c2.dx, a.c2.dy = -a.vx * k, -a.vy * k
            JPlace(a.c1) JPlace(a.c2)
        elseif a.phase == "pop" then
            for key in pairs(a.hit) do
                local cell = J.cells[math.floor(key / 100)][key % 100]
                cell.scale, cell.alpha = 1 + 0.5 * e, 1 - e
                JPlace(cell)
            end
        elseif a.phase == "fall" then
            for r = 1, J.N do
                for c = 1, J.N do
                    local cell = J.cells[r][c]
                    if (cell.fall or 0) > 0 then
                        cell.dy = cell.fall * J.SIZE * (1 - p * p)
                        JPlace(cell)
                    end
                end
            end
        end
        if p >= 1 then
            local ph = a.phase
            a.phase = nil
            if ph == "swap" then
                Swap(a.r1, a.c1r, a.r2, a.c2r)
                JPaint()
                a.combo = 0
                -- Sondersteine getauscht: wirken ohne Dreierreihe.
                local sp = J.PlanSwap(a.r1, a.c1r, a.r2, a.c2r)
                if sp then
                    StartPop(sp)
                elseif not TryPop(Key(a.r2, a.c2r), Key(a.r1, a.c1r)) then
                    -- Kein Treffer: zurueck tauschen, sichtbar zurueckgleiten.
                    Swap(a.r1, a.c1r, a.r2, a.c2r)
                    JPaint()
                    a.c1.dx, a.c1.dy, a.c2.dx, a.c2.dy = a.vx, a.vy, -a.vx, -a.vy
                    JPlace(a.c1) JPlace(a.c2)
                    StartPhase("unswap", J.SWAP)
                end
            elseif ph == "unswap" then
                JPaint()
            elseif ph == "pop" then
                Collapse()
            elseif ph == "fall" then
                for r = 1, J.N do for c = 1, J.N do J.cells[r][c].fall = 0 end end
                JPaint()
                TryPop()
            end
        end
    end
    if not J.anim.phase and pop.t >= pop.dur then self:SetScript("OnUpdate", nil) end
end

function J.Busy() return J.anim.phase ~= nil end

function J.Click(r, c)
    if J.Busy() then
        -- Haengt die Animation (Takt stand still), gibt der Klick sie frei.
        if JNow() - (J.anim.since or 0) > J.STUCK_AFTER then J.Unstick() end
        if J.Busy() then return end
    end
    J.idle = 0
    J.ClearHint()
    local s = J.sel
    if not s then J.sel = { r, c } JPaint() return end
    J.sel = nil
    if math.abs(s[1] - r) + math.abs(s[2] - c) ~= 1 then
        J.sel = { r, c }
        JPaint()
        return
    end
    JPaint()
    local a = J.anim
    a.r1, a.c1r, a.r2, a.c2r = s[1], s[2], r, c
    a.c1, a.c2 = J.cells[s[1]][s[2]], J.cells[r][c]
    -- Weg von Stein 1 zu Stein 2 in Bildpunkten (y nach oben positiv).
    a.vx, a.vy = (c - s[2]) * J.SIZE, -(r - s[1]) * J.SIZE
    StartPhase("swap", J.SWAP)
end

local function BuildJewels()
    local v = View("jewels")
    local size = FG.BOARD / J.N
    J.SIZE, J.GEM = size, size - 12
    local board = CreateFrame("Frame", nil, v)
    board:SetSize(FG.BOARD, FG.BOARD)
    board:SetPoint("TOP", v, "TOP", 0, -30)
    if board.SetClipsChildren then board:SetClipsChildren(true) end
    J.board = board
    local tb, gold = C.textBright, C.goldBright or C.gold
    for r = 1, J.N do
        J.cells[r] = {}
        for c = 1, J.N do
            local b = CreateFrame("Button", nil, board)
            b:SetSize(size, size)
            b:SetPoint("TOPLEFT", board, "TOPLEFT", (c - 1) * size, -(r - 1) * size)
            local bg = b:CreateTexture(nil, "BACKGROUND")
            bg:SetAllPoints(b)
            local s = ((r + c) % 2 == 0) and (C.surface1 or C.bgPanel) or (C.surface2 or C.bgPanel)
            bg:SetColorTexture(s[1], s[2], s[3], 1)
            b.gem = b:CreateTexture(nil, "ARTWORK", nil, 1)
            b.gem:SetTexture(K.MEDIA .. "gem1")
            b.gem:SetSize(size - 12, size - 12)
            b.gem:SetPoint("CENTER")
            -- Sondersteine (1.1.15.0): Schein dahinter, Streifen und Ring darauf
            b.aura = b:CreateTexture(nil, "ARTWORK", nil, 0)
            b.aura:SetTexture(K.MEDIA .. "spark_glow")
            b.aura:SetPoint("TOPLEFT", b.gem, "TOPLEFT", -9, 9)
            b.aura:SetPoint("BOTTOMRIGHT", b.gem, "BOTTOMRIGHT", 9, -9)
            if b.aura.SetBlendMode then b.aura:SetBlendMode("ADD") end
            b.aura:Hide()
            b.ring = b:CreateTexture(nil, "ARTWORK", nil, 3)
            b.ring:SetTexture(K.MEDIA .. "ring")
            b.ring:SetPoint("TOPLEFT", b.gem, "TOPLEFT", -3, 3)
            b.ring:SetPoint("BOTTOMRIGHT", b.gem, "BOTTOMRIGHT", 3, -3)
            b.ring:SetVertexColor(gold[1], gold[2], gold[3], 1)
            b.ring:Hide()
            b.l1 = b:CreateTexture(nil, "ARTWORK", nil, 4)
            b.l1:SetColorTexture(tb[1], tb[2], tb[3], 1)
            b.l1:Hide()
            b.l2 = b:CreateTexture(nil, "ARTWORK", nil, 4)
            b.l2:SetColorTexture(tb[1], tb[2], tb[3], 1)
            b.l2:Hide()
            b.sel = b:CreateTexture(nil, "OVERLAY")
            b.sel:SetAllPoints(b)
            b.sel:SetColorTexture(1, 1, 1, 0.22)
            b.sel:Hide()
            -- Tipp: leuchtendes Feld unter dem Stein (1.1.14.2)
            b.hint = b:CreateTexture(nil, "BORDER")
            b.hint:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
            b.hint:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
            b.hint:SetColorTexture(gold[1], gold[2], gold[3], 1)
            b.hint:SetAlpha(0)
            b.hint:Hide()
            local rr, cc = r, c
            b:SetScript("OnClick", function() J.Click(rr, cc) end)
            J.cells[r][c] = b
        end
    end
    local top = CreateFrame("Frame", nil, board)
    top:SetAllPoints(board)
    top:SetFrameLevel(board:GetFrameLevel() + 20)
    -- Lichter der Sondersteine: ueber den Steinen, unter dem Text
    J.fxTop = top
    for i = 1, J.FX_N do
        local t = top:CreateTexture(nil, "ARTWORK")
        t:SetTexture(K.BAR_TEXTURE)
        if t.SetBlendMode then t:SetBlendMode("ADD") end
        t:Hide()
        J.fx[i] = { tex = t, t = J.FX_DUR, kind = nil, full = 0 }
    end
    J.popText = K.NewText(top, 22)
    J.popText:SetPoint("CENTER", board, "CENTER", 0, 20)
    J.popText:SetTextColor(tb[1], tb[2], tb[3])
    J.popText:Hide()
    -- Wenn gar nichts mehr geht: Hinweis ueber dem Brett, ein Knopf.
    local stuck = CreateFrame("Frame", nil, board)
    stuck:SetAllPoints(board)
    stuck:SetFrameLevel(board:GetFrameLevel() + 30)
    stuck:EnableMouse(true)
    local sbg = stuck:CreateTexture(nil, "BACKGROUND")
    sbg:SetAllPoints(stuck)
    local p = C.bgPanel
    sbg:SetColorTexture(p[1], p[2], p[3], 0.88)
    stuck.text = K.NewText(stuck, 14)
    stuck.text:SetPoint("CENTER", stuck, "CENTER", 0, 24)
    stuck.text:SetWidth(FG.BOARD - 60)
    stuck.text:SetText("Hier geht gerade nichts mehr weiter.\nStarte das Spiel neu – deine Punkte dieses Flugs bleiben gezählt.")
    stuck.again = Button(stuck, "Neu starten", 140, 30, function() FG.Play("jewels") end)
    stuck.again:SetPoint("TOP", stuck.text, "BOTTOM", 0, -16)
    stuck:Hide()
    J.stuck = stuck
    -- Waechter und Tipp: laeuft nur, solange die Juwelen zu sehen sind.
    v:SetScript("OnUpdate", J.Watch)
end

-- 1.1.14.2 (Wunsch: "nach gewissen Sekunden ein Hinweis, was man machen
-- kann"): steht das Brett J.HINT_AFTER Sekunden ohne Zug, leuchten zwei
-- Steine, die man tauschen kann, und unten steht, was zu tun ist. Der
-- erste Tipp eines Spiels erklaert das Spiel, die weiteren sind kurz.
J.HINT_AFTER = 8
J.STUCK_AFTER = 2.5     -- so lange darf eine Animation hoechstens dauern
J.idle, J.hints, J.stall, J.stallN = 0, 0, 0, 0
J.hint = { on = false, r1 = 0, c1 = 0, r2 = 0, c2 = 0, t = 0 }
J.TIP_FIRST = "Tipp: Klick einen Stein und dann einen Nachbarn daneben – liegen danach drei gleiche in einer Reihe, verschwinden sie. Die beiden leuchtenden gehen."
J.TIP = "Tipp: Die beiden leuchtenden Steine kannst du tauschen."
-- 1.1.15.0: einmal je Spiel, sobald der erste Sonderstein liegt.
J.TIP_SPECIAL = "Vier in einer Reihe: Blitzstein · L oder T: Sprengstein · fünf: Prisma. Tausch zwei davon miteinander – oder das Prisma mit einer Farbe."

local function Note(text)
    if win and win.note then win.note:SetText(text or "") end
end

function J.ClearHint()
    local h = J.hint
    if not h.on then return end
    h.on = false
    J.cells[h.r1][h.c1].hint:Hide()
    J.cells[h.r2][h.c2].hint:Hide()
    Note("")
end

function J.ShowHint()
    local r1, c1, r2, c2 = J.FindMove()
    if not r1 then
        -- Kein Zug (darf nach jedem Zug nicht sein): neu mischen.
        J.Fill()
        JPaint()
        J.PopText("Neu gemischt")
        r1, c1, r2, c2 = J.FindMove()
        if not r1 then J.ShowStuck() return false end
    end
    local h = J.hint
    h.on, h.r1, h.c1, h.r2, h.c2, h.t = true, r1, c1, r2, c2, 0
    J.cells[r1][c1].hint:Show()
    J.cells[r2][c2].hint:Show()
    J.hints = J.hints + 1
    Note(J.hints == 1 and J.TIP_FIRST or J.TIP)
    return true
end

-- Eine Animation, deren Takt stehen blieb: Brett in Ruhe zuruecksetzen.
function J.Unstick()
    J.anim.phase = nil
    J.unsticks = (J.unsticks or 0) + 1
    if J.board then J.board:SetScript("OnUpdate", nil) end
    J.sel = nil
    J.stall, J.stallN = 0, 0
    -- Mitten im Aufblaehen stehen die Treffer noch: sofort abraeumen
    -- (zaehlt, fuellt nach, mischt notfalls).
    J.Resolve()
    JPaint()
    if not J.HasMove() then J.ShowStuck() end
end

function J.ShowStuck()
    J.ClearHint()
    if J.stuck then J.stuck:Show() end
end

-- Je Bild, nur mit sichtbaren Juwelen: keine Tabelle, keine Funktion.
function J.Watch(_, el)
    el = el or 0
    J.FXTick(el)
    J.DecoTick(el)
    if J.stuck and J.stuck:IsShown() then return end
    local a = J.anim
    if a.phase then
        -- Steht der Takt (a.t waechst nicht) ueber viele Bilder, haengt es.
        -- Viele Bilder, nicht nur Zeit: ein Ruckler ist kein Haenger.
        if a.t == J.lastT then
            J.stall, J.stallN = J.stall + el, J.stallN + 1
            if J.stallN >= 10 and J.stall > 1 then J.Unstick() end
        else
            J.lastT, J.stall, J.stallN = a.t, 0, 0
        end
        return
    end
    J.stall, J.stallN = 0, 0
    -- Erster Sonderstein dieses Spiels: einmal sagen, was er kann.
    if (J.nSpecial or 0) > 0 and not J.toldSpecial and not J.hint.on then
        J.toldSpecial = true
        Note(J.TIP_SPECIAL)
    end
    local h = J.hint
    if h.on then
        h.t = h.t + el
        local al = 0.18 + 0.22 * (0.5 + 0.5 * math.sin(h.t * 5))
        J.cells[h.r1][h.c1].hint:SetAlpha(al)
        J.cells[h.r2][h.c2].hint:SetAlpha(al)
        return
    end
    J.idle = J.idle + el
    if J.idle >= J.HINT_AFTER then J.ShowHint() end
end

function J.Start()
    J.sel = nil
    J.anim.phase = nil
    J.idle, J.hints, J.stall, J.stallN = 0, 0, 0, 0
    J.toldSpecial, J.lastBonus = nil, nil
    J.ClearHint()
    if J.stuck then J.stuck:Hide() end
    if J.popText then J.popText:Hide() end
    pop.t = pop.dur
    for i = 1, #J.fx do J.fx[i].t = J.FX_DUR J.fx[i].tex:Hide() end
    if J.board then J.board:SetScript("OnUpdate", nil) end
    J.Fill()
    JPaint()
end

--------------------------------------------------
-- Mahjong (Solitaer)
--------------------------------------------------

local M = { tiles = {}, sel = nil, TW = 52, TH = 64 }
FG.M = M

-- 36 Steine in drei Lagen: 6 x 4, darauf 4 x 2, darauf 2 x 2.
M.LAYOUT = {}
for y = 0, 3 do for x = 0, 5 do M.LAYOUT[#M.LAYOUT + 1] = { x = x, y = y, z = 0 } end end
for y = 1, 2 do for x = 1, 4 do M.LAYOUT[#M.LAYOUT + 1] = { x = x, y = y, z = 1 } end end
for y = 1, 2 do for x = 2, 3 do M.LAYOUT[#M.LAYOUT + 1] = { x = x, y = y, z = 2 } end end

local function At(list, x, y, z)
    for _, t in ipairs(list) do
        if t.alive and t.x == x and t.y == y and t.z == z then return t end
    end
    return nil
end

function M.Free(t, list)
    list = list or M.tiles
    if not t.alive then return false end
    if At(list, t.x, t.y, t.z + 1) then return false end
    return not At(list, t.x - 1, t.y, t.z) or not At(list, t.x + 1, t.y, t.z)
end

-- Ein loesbares Spiel: rueckwaerts abraeumen und dabei Paare vergeben.
function M.Deal()
    for _ = 1, 60 do
        local list = {}
        for i, p in ipairs(M.LAYOUT) do list[i] = { x = p.x, y = p.y, z = p.z, alive = true } end
        local faces, ok = {}, true
        for i = 1, #list / 2 do faces[i] = ((i - 1) % 18) + 1 end
        for i = #faces, 2, -1 do local j = Rand(i) faces[i], faces[j] = faces[j], faces[i] end
        for pair = 1, #list / 2 do
            local free = {}
            for _, t in ipairs(list) do if M.Free(t, list) then free[#free + 1] = t end end
            if #free < 2 then ok = false break end
            local a = table.remove(free, Rand(#free))
            local b = free[Rand(#free)]
            a.face, b.face = faces[pair], faces[pair]
            a.alive, b.alive = false, false
        end
        if ok then
            for _, t in ipairs(list) do t.alive = true end
            return list
        end
    end
    return nil
end

-- Zwei Farben (rot, blau) je 1-9, dazu ein Zeichen: Kreis oder Raute.
local function MFace(face)
    local red = face <= 9
    return tostring(((face - 1) % 9) + 1), GC["raidMark" .. (red and 7 or 6)], red and "diamond" or "disc"
end

local function MPaint()
    for _, t in ipairs(M.tiles) do
        local b = t.btn
        b:SetShown(t.alive or b.fading or false)
        if t.alive then
            local free = M.Free(t)
            b.face:SetTextColor(t.col[1], t.col[2], t.col[3], 1)
            b.suit:SetVertexColor(t.col[1], t.col[2], t.col[3], 1)
            b.dim:SetShown(not free)
            local on = (M.sel == t)
            b.sel:SetShown(on)
            b.top:ClearAllPoints()
            b.top:SetPoint("TOPLEFT", b, "TOPLEFT", on and -2 or 0, on and 2 or 0)
            b.top:SetSize(M.TW - 6, M.TH - 6)
        end
    end
end

function M.HasPair()
    local seen = {}
    for _, t in ipairs(M.tiles) do
        if M.Free(t) then
            if seen[t.face] then return true end
            seen[t.face] = true
        end
    end
    return false
end

function M.Click(t)
    if not M.Free(t) then return end
    local s = M.sel
    if not s or s == t then M.sel = (s == t) and nil or t MPaint() return end
    if s.face == t.face then
        s.alive, t.alive, M.sel = false, false, nil
        for _, x in ipairs({ s, t }) do
            local bb = x.btn
            if bb.fade then
                bb.fading = true
                pcall(bb.fade.Play, bb.fade)
            end
        end
        FG.AddScore(20)
        local left = 0
        for _, x in ipairs(M.tiles) do if x.alive then left = left + 1 end end
        if left == 0 then
            FG.AddScore(200)
            M.Start()
            return
        end
        if not M.HasPair() then M.Shuffle() end
    else
        M.sel = t
    end
    MPaint()
end

-- Kein Paar mehr frei: die Gesichter der uebrigen Steine neu mischen.
function M.Shuffle()
    local alive, faces = {}, {}
    for _, t in ipairs(M.tiles) do if t.alive then alive[#alive + 1] = t faces[#faces + 1] = t.face end end
    for _ = 1, 20 do
        for i = #faces, 2, -1 do local j = Rand(i) faces[i], faces[j] = faces[j], faces[i] end
        for i, t in ipairs(alive) do
            t.face = faces[i]
            t.label, t.col, t.icon = MFace(t.face)
            t.btn.face:SetText(t.label)
            t.btn.suit:SetTexture(K.MEDIA .. t.icon)
        end
        if M.HasPair() then break end
    end
    if win and win.note then win.note:SetText("Keine Paare mehr frei – neu gemischt.") end
end

-- 6.78.2.0 (Wunsch: "Mahjong schoener"): Steine mit Schatten, Seitenkante
-- (Dicke), Elfenbeinflaeche mit Verlauf, feinem Rand in der Farbe der
-- Sorte, Zahl und Zeichen; gesperrte Steine abgedunkelt, der gewaehlte
-- hebt sich an und leuchtet; abgeraeumte verblassen. Brett auf Filz.
local function BuildMahjong()
    local v = View("mahjong")
    local felt = CreateFrame("Frame", nil, v)
    felt:SetSize(6 * M.TW + 40, 4 * M.TH + 40)
    felt:SetPoint("TOP", v, "TOP", 0, -40)
    local fb = felt:CreateTexture(nil, "BACKGROUND")
    fb:SetAllPoints(felt)
    local fc = GC.tileFelt
    fb:SetColorTexture(fc[1], fc[2], fc[3], 1)
    local glow = felt:CreateTexture(nil, "BORDER")
    glow:SetTexture(K.MEDIA .. "halo")
    glow:SetAllPoints(felt)
    glow:SetVertexColor(fc[1] * 3, fc[2] * 3, fc[3] * 3, 0.35)
    local side = GC.tileSide
    K.Border(felt, 2, side[1], side[2], side[3], 0.9)
    local board = CreateFrame("Frame", nil, felt)
    board:SetSize(6 * M.TW, 4 * M.TH)
    board:SetPoint("CENTER", felt, "CENTER", 4, -2)
    M.board = board
    local face, top, acc = GC.tileFace, GC.tileFaceTop, C.accentBright or C.accent
    for i = 1, #M.LAYOUT do
        local b = CreateFrame("Button", nil, board)
        b:SetSize(M.TW, M.TH)
        -- Schatten und Seitenkante (die Dicke des Steins)
        local sh = b:CreateTexture(nil, "BACKGROUND", nil, 1)
        sh:SetColorTexture(0, 0, 0, 0.45)
        sh:SetPoint("TOPLEFT", b, "TOPLEFT", 5, -5)
        sh:SetSize(M.TW - 4, M.TH - 4)
        local sd = b:CreateTexture(nil, "BACKGROUND", nil, 2)
        sd:SetColorTexture(side[1], side[2], side[3], 1)
        sd:SetPoint("TOPLEFT", b, "TOPLEFT", 3, -3)
        sd:SetSize(M.TW - 5, M.TH - 5)
        -- Flaeche als eigener Rahmen: hebt sich beim Waehlen an.
        local t = CreateFrame("Frame", nil, b)
        t:SetSize(M.TW - 6, M.TH - 6)
        t:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
        t:EnableMouse(false)
        b.top = t
        local f = t:CreateTexture(nil, "BACKGROUND")
        f:SetAllPoints(t)
        f:SetColorTexture(1, 1, 1, 1)
        if f.SetGradient and _G.CreateColor then
            pcall(f.SetGradient, f, "VERTICAL", _G.CreateColor(face[1], face[2], face[3], 1), _G.CreateColor(top[1], top[2], top[3], 1))
        else
            f:SetVertexColor(face[1], face[2], face[3], 1)
        end
        local inner = CreateFrame("Frame", nil, t)
        inner:SetPoint("TOPLEFT", t, "TOPLEFT", 3, -3)
        inner:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", -3, 3)
        b.ring = K.Border(inner, 1, side[1], side[2], side[3], 0.8)
        b.face = K.NewText(t, 22)
        b.face:SetPoint("CENTER", t, "CENTER", 0, 7)
        b.suit = t:CreateTexture(nil, "ARTWORK")
        b.suit:SetSize(13, 13)
        b.suit:SetPoint("BOTTOM", t, "BOTTOM", 0, 7)
        b.dim = t:CreateTexture(nil, "OVERLAY", nil, 1)
        b.dim:SetAllPoints(t)
        b.dim:SetColorTexture(0, 0, 0, 0.38)
        b.sel = CreateFrame("Frame", nil, t)
        b.sel:SetPoint("TOPLEFT", t, "TOPLEFT", -2, 2)
        b.sel:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", 2, -2)
        K.Border(b.sel, 2, acc[1], acc[2], acc[3], 1)
        local sg = b.sel:CreateTexture(nil, "OVERLAY")
        sg:SetAllPoints(t)
        sg:SetColorTexture(acc[1], acc[2], acc[3], 0.12)
        b.sel:Hide()
        local hl = t:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints(t)
        hl:SetColorTexture(1, 1, 1, 0.12)
        b:SetHighlightTexture(hl)
        pcall(function()
            local ag = b:CreateAnimationGroup()
            local al = ag:CreateAnimation("Alpha")
            al:SetFromAlpha(1)
            al:SetToAlpha(0)
            al:SetDuration(0.22)
            ag:SetScript("OnFinished", function() if not b.fading then return end b.fading = nil b:Hide() b:SetAlpha(1) end)
            b.fade = ag
        end)
        M.btns = M.btns or {}
        M.btns[i] = b
    end
end

function M.Start()
    local list = M.Deal()
    if not list then return false end
    M.tiles, M.sel = list, nil
    for i, t in ipairs(list) do
        local b = M.btns[i]
        t.btn = b
        t.label, t.col, t.icon = MFace(t.face)
        b.face:SetText(t.label)
        b.suit:SetTexture(K.MEDIA .. t.icon)
        if b.fade then pcall(b.fade.Stop, b.fade) end  -- 6.80.5.0: alte Ausblendung trifft sonst Steine des neuen Spiels
        b.fading = nil
        b:SetAlpha(1)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", M.board, "TOPLEFT", t.x * M.TW - t.z * 5, -(t.y * M.TH) + t.z * 5)
        b:SetFrameLevel(M.board:GetFrameLevel() + 1 + t.z * 3)
        local tt = t
        b:SetScript("OnClick", function() M.Click(tt) end)
    end
    if win and win.note then win.note:SetText("") end
    MPaint()
    return true
end

--------------------------------------------------
-- Huehnerjagd
--------------------------------------------------

local H = { birds = {}, POOL = 7, spawnIn = 0, texts = {}, streak = 0 }
FG.H = H

-- 6.78.1.0 (Wunsch: "verschiedene witzige Huehner"): jedes Huhn hat seine
-- Art - Farbe, Groesse, Tempo, Flugbahn, Punkte, Spruch. Gewichte = wie oft.
H.KINDS = {
    { key = "huhn",    w = 46, tint = nil, min = 34, max = 52, v1 = 60,  v2 = 140, pts = 10, words = { "Gack!", "Bwaak!", "Pock pock!" }, sounds = { "gack", "bwaak", "pock" } },
    { key = "kueken",  w = 16, tint = 1,   min = 22, max = 28, v1 = 170, v2 = 240, pts = 40, words = { "Piep!", "Piiiep?" }, sounds = { "piep" } },
    { key = "flatter", w = 12, tint = 3,   min = 30, max = 42, v1 = 90,  v2 = 140, pts = 30, zig = 46, words = { "Wuiii!", "Huiii!" }, sounds = { "bwaak", "gack" } },
    { key = "zombie",  w = 10, tint = 4,   min = 40, max = 54, v1 = 45,  v2 = 70,  pts = 35, hp = 2, words = { "Grrbwak?", "Hirrrn…", "Gaaarg!" }, sounds = { "zombie" } },
    { key = "bombe",   w = 10, tint = 7,   min = 34, max = 46, v1 = 80,  v2 = 130, pts = -50, words = { "BUMM!", "Autsch!" }, sounds = { "bumm" } },
    { key = "gold",    w = 4,  tint = 2,   min = 36, max = 40, v1 = 230, v2 = 300, pts = 150, words = { "GOLDHUHN!", "Kikeriki – Jackpot!" }, sounds = { "gold" } },
}
local weightSum = 0
for _, k in ipairs(H.KINDS) do weightSum = weightSum + k.w end

local function PickKind()
    local x = math.random() * weightSum
    for _, k in ipairs(H.KINDS) do
        x = x - k.w
        if x <= 0 then return k end
    end
    return H.KINDS[1]
end

-- 6.78.3.0 (Beta-Test: "die Gackertoene gehen noch nicht"): eigene,
-- gerechnete Toene (media/sounds/huhn_*.ogg, .github/scripts/make_chicken_sounds.py).
FG.SOUND_PATH = "Interface\\AddOns\\WeintCodex\\media\\sounds\\huhn_"
-- 6.79.2.0 (Beta-Test: "klingt nicht nach Huhn"): zuerst die echten
-- Huehner des Spiels - Buschhuhn, sound/creature/bushchicken (FileDataIDs
-- vom Spieler aus wago.tools). WeintCodex spielt sie nur ab, liefert nichts
-- aus. Kennt der Client eine Nummer nicht (PlaySoundFile: willPlay false),
-- springen die eigenen gerechneten Toene ein.
H.GAME_SOUNDS = {
    huhn    = { 545686, 545688, 545685, 545698, 545703, 545700, 545701, 545704, 545705 },
    kueken  = { 545698, 545703, 545685 },
    flatter = { 545700, 545701, 545704, 545705 },
    zombie  = { 545692, 545695, 545699, 545694, 545702 },
    bombe   = { 545690, 545691, 545693 },
    gold    = { 545684, 545697 },
    wound   = { 545687, 545689, 545696 },
}
H.gameSounds = nil   -- zuletzt: hat der Client das Huhn des Spiels gespielt?

function H.Sound(kind, which)
    if K.Get(KEY, "flightGamesSound") == false or not _G.PlaySoundFile then return false end
    local ids = H.GAME_SOUNDS[which or (kind and kind.key) or ""]
    if ids then
        local ok, willPlay = pcall(_G.PlaySoundFile, ids[math.random(1, #ids)], "Master")
        willPlay = ok and K.Plain(willPlay)
        H.gameSounds = willPlay and true or false
        if willPlay then return true end
    end
    local list = kind and kind.sounds
    if not list or #list == 0 then return false end
    local name = list[math.random(1, #list)]
    return pcall(_G.PlaySoundFile, FG.SOUND_PATH .. name .. ".ogg", "Master")
end

-- Ein Wort, das kurz aufsteigt und verblasst (Pool, keine neuen Tabellen).
function H.Say(x, y, text, good)
    local t
    for _, f in ipairs(H.texts) do if not f.live then t = f break end end
    t = t or H.texts[1]
    if not t then return end
    t.live, t.t, t.x, t.y = true, 0, x, y
    t:SetText(text)
    local c = good and (C.textBright) or GC.raidMark7
    t:SetTextColor(c[1], c[2], c[3], 1)
    t:Show()
end

local function Spawn(b)
    local k = PickKind()
    b.kind = k
    local s = math.random(k.min, k.max)
    b.size, b.hp = s, k.hp or 1
    b:SetSize(s, s)
    b:SetAlpha(1)
    b.dir = (math.random() < 0.5) and 1 or -1
    b.speed = math.random(k.v1, k.v2)
    b.x = b.dir > 0 and -s or FG.BOARD
    b.y = math.random(20, FG.BOARD - s - 60)
    b.wob = math.random() * 6
    b.icon:SetTexCoord(b.dir > 0 and 0.92 or 0.08, b.dir > 0 and 0.08 or 0.92, 0.08, 0.92)
    local c = k.tint and GC["raidMark" .. k.tint]
    if c then b.icon:SetVertexColor(c[1], c[2], c[3], 1) else b.icon:SetVertexColor(1, 1, 1, 1) end
    b.live = true
    b:Show()
end

function H.Hit(b)
    if not b.live then return end
    local k = b.kind or H.KINDS[1]
    b.hp = (b.hp or 1) - 1
    local bx, by = b.x + b.size / 2, b.y
    if b.hp > 0 then
        H.Sound(k, "wound")
        b:SetAlpha(0.55)
        b.speed = b.speed * 1.8
        H.Say(bx, by, "Noch nicht tot!", true)
        return
    end
    H.Sound(k)
    b.live = false
    b:Hide()
    local pts = k.pts
    if pts > 0 then
        H.streak = H.streak + 1
        pts = pts + (b.kind.key == "huhn" and (52 - b.size) or 0)
        if H.streak >= 3 then pts = pts + 5 * H.streak end
    else
        H.streak = 0
    end
    FG.AddScore(pts)
    local word = k.words[math.random(1, #k.words)]
    H.Say(bx, by, word .. "  " .. (pts > 0 and "+" or "") .. pts .. (H.streak >= 3 and ("  Serie " .. H.streak) or ""), pts > 0)
end

local function Tick(_, el)
    el = el or 0
    H.spawnIn = H.spawnIn - el
    if H.spawnIn <= 0 then
        H.spawnIn = 0.5 + math.random() * 0.8
        for _, b in ipairs(H.birds) do
            if not b.live then Spawn(b) break end
        end
    end
    for _, b in ipairs(H.birds) do
        if b.live then
            b.x = b.x + b.dir * b.speed * el
            b.wob = b.wob + el * ((b.kind and b.kind.zig) and 6 or 4)
            local y = b.y + math.sin(b.wob) * ((b.kind and b.kind.zig) or 8)
            if b.x < -b.size - 2 or b.x > FG.BOARD + 2 then
                b.live = false
                b:Hide()
                if b.kind and b.kind.pts > 0 then H.streak = 0 end
            else
                b:SetPoint("TOPLEFT", H.sky, "TOPLEFT", b.x, -y)
            end
        end
    end
    for _, t in ipairs(H.texts) do
        if t.live then
            t.t = t.t + el
            local p = t.t / 1.1
            if p >= 1 then
                t.live = false
                t:Hide()
            else
                t:SetAlpha(1 - p * p)
                t:ClearAllPoints()
                t:SetPoint("CENTER", H.sky, "TOPLEFT", t.x, -t.y + 24 * p)
            end
        end
    end
end
H.Tick = Tick

local function BuildHunt()
    local v = View("hunt")
    local sky = CreateFrame("Frame", nil, v)
    sky:SetSize(FG.BOARD, FG.BOARD)
    sky:SetPoint("TOP", v, "TOP", 0, -30)
    if sky.SetClipsChildren then sky:SetClipsChildren(true) end
    local bg = sky:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(sky)
    local b6, b5 = GC.raidMark6, GC.raidMark5
    bg:SetColorTexture(b6[1] * 0.35, b6[2] * 0.35, b6[3] * 0.45, 1)
    local hill = sky:CreateTexture(nil, "BORDER")
    hill:SetPoint("BOTTOMLEFT", sky, "BOTTOMLEFT")
    hill:SetPoint("BOTTOMRIGHT", sky, "BOTTOMRIGHT")
    hill:SetHeight(40)
    local g4 = GC.raidMark4
    hill:SetColorTexture(g4[1] * 0.3, g4[2] * 0.35, g4[3] * 0.3, 1)
    local cloud = sky:CreateTexture(nil, "BORDER")
    cloud:SetTexture(K.MEDIA .. "halo")
    cloud:SetSize(160, 60)
    cloud:SetPoint("TOPLEFT", sky, "TOPLEFT", 40, -50)
    cloud:SetVertexColor(b5[1], b5[2], b5[3], 0.25)
    H.sky = sky
    for i = 1, H.POOL do
        local b = CreateFrame("Button", nil, sky)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetAllPoints(b)
        b.icon:SetTexture(FG.HUHN)
        b:SetScript("OnMouseDown", function(self) H.Hit(self) end)
        b:SetFrameLevel(sky:GetFrameLevel() + 2)
        b:Hide()
        H.birds[i] = b
    end
    -- Daneben geschossen: die Serie reisst.
    sky:EnableMouse(true)
    sky:SetScript("OnMouseDown", function() H.streak = 0 end)
    local over = CreateFrame("Frame", nil, sky)
    over:SetAllPoints(sky)
    over:SetFrameLevel(sky:GetFrameLevel() + 10)
    for i = 1, 5 do
        local t = K.NewText(over, 14)
        t:Hide()
        H.texts[i] = t
    end
    v:SetScript("OnShow", function() sky:SetScript("OnUpdate", Tick) end)
    v:SetScript("OnHide", function() sky:SetScript("OnUpdate", nil) end)
end

function H.Start()
    H.spawnIn, H.streak = 0.3, 0
    for _, t in ipairs(H.texts) do t.live = false t:Hide() end
    for _, b in ipairs(H.birds) do b.live = false b:Hide() end
end

--------------------------------------------------
-- Paare (Gedaechtnis, 1.0.8.0)
--------------------------------------------------
-- 20 verdeckte Karten, zehn Paare aus Zaubersymbolen des Spiels. Gleiche
-- bleiben offen (+100, jedes Paar in Folge +25 mehr), ungleiche drehen
-- sich nach einem Augenblick zurueck. Alles abgeraeumt: +300 und ein neuer
-- Tisch. Kein Takt; das Zurueckdrehen ist ein einzelner Zeitgeber.
local P = { COLS = 5, ROWS = 4, cards = {}, open = nil, busy = false, combo = 0, left = 0 }
P.ICONS = { "Spell_Fire_FlameBolt", "Spell_Frost_FrostBolt02", "Spell_Holy_HolyBolt", "Spell_Nature_Lightning",
            "Spell_Shadow_ShadowBolt", "Ability_Warrior_Charge", "Ability_Rogue_Sprint", "Spell_Holy_PowerWordShield",
            "Spell_Nature_Regeneration", "Spell_Nature_StarFall" }
P.BACK = GC.tileSide
FG.P = P

P.gen = 0
function P.Deal()
    P.gen = P.gen + 1
    local deck = {}
    for i = 1, #P.ICONS do deck[#deck + 1] = i deck[#deck + 1] = i end
    for i = #deck, 2, -1 do local j = Rand(i) deck[i], deck[j] = deck[j], deck[i] end
    for i, c in ipairs(P.cards) do
        c.kind, c.up, c.done = deck[i], false, false
        P.PaintCard(c)
    end
    P.open, P.busy, P.left = nil, false, #P.ICONS
end

function P.PaintCard(c)
    if c.up or c.done then
        c.icon:SetTexture("Interface\\Icons\\" .. P.ICONS[c.kind])
        c.icon:SetVertexColor(1, 1, 1, 1)
        c:SetAlpha(c.done and 0.55 or 1)
    else
        c.icon:SetColorTexture(P.BACK[1], P.BACK[2], P.BACK[3], 1)
        c:SetAlpha(1)
    end
end

-- Eine Karte anklicken. Gibt zurueck: "open", "pair", "miss" oder nil.
function P.Flip(c)
    if P.busy or c.up or c.done then return nil end
    c.up = true
    P.PaintCard(c)
    local first = P.open
    if not first then P.open = c return "open" end
    P.open = nil
    if first.kind == c.kind then
        first.done, c.done = true, true
        P.PaintCard(first) P.PaintCard(c)
        FG.AddScore(100 + 25 * P.combo)
        P.combo = P.combo + 1
        P.left = P.left - 1
        if P.left <= 0 then
            FG.AddScore(300)
            P.busy = true
            local gen = P.gen
            local function again() if gen == P.gen then P.Deal() end end
            if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0.8, again) else again() end
        end
        return "pair"
    end
    P.combo = 0
    P.busy = true
    local gen = P.gen
    local function back()
        if gen ~= P.gen then return end   -- neuer Tisch inzwischen
        first.up, c.up = false, false
        P.PaintCard(first) P.PaintCard(c)
        P.busy = false
    end
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0.8, back) else back() end
    return "miss"
end

BuildPairs = function()
    local v = View("pairs")
    local gap = 8
    local cw = math.floor((FG.BOARD - (P.COLS - 1) * gap) / P.COLS)
    for r = 1, P.ROWS do
        for col = 1, P.COLS do
            local c = CreateFrame("Button", nil, v)
            c:SetSize(cw, cw)
            c:SetPoint("TOPLEFT", v, "TOP", -FG.BOARD / 2 + (col - 1) * (cw + gap), -30 - (r - 1) * (cw + gap))
            c.icon = c:CreateTexture(nil, "ARTWORK")
            c.icon:SetPoint("TOPLEFT", c, "TOPLEFT", 2, -2)
            c.icon:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -2, 2)
            c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            K.Border(c, 1, 0, 0, 0, 1, "OVERLAY")
            c:SetScript("OnClick", function(self) P.Flip(self) end)
            P.cards[#P.cards + 1] = c
        end
    end
end

function P.Start()
    P.combo = 0
    P.Deal()
end

--------------------------------------------------
-- Runenfolge (1.0.8.0)
--------------------------------------------------
-- Vier Runen leuchten in einer Folge auf; der Spieler klickt sie nach.
-- Richtig: +30 je Rune der Folge, die naechste Runde hat eine mehr. Falsch:
-- die Runen blinken, die Folge beginnt wieder mit drei. Die Folge spielt
-- ueber Zeitgeber ab (einer je Schritt), kein Takt.
local R = { runes = {}, seq = {}, pos = 0, playing = false, START = 3, ON = 0.45, OFF = 0.15 }
R.COLORS = { 1, 3, 4, 6 }
FG.R = R

-- 1.0.8.4 (Rueckmeldung: "Beim Spiel Runenfolge gibt es keine Toene"): jede
-- Rune ein eigener Glockenton (C, E, G, hohes C - .github/scripts/
-- make_rune_sounds.py, eigene Dateien), dazu Aufstieg fuer eine geschaffte
-- Runde und ein tiefer Ton fuer einen Fehler. Schalter "Ton" wie die
-- anderen Spiele (flightGamesSound).
R.SOUND_PATH = "Interface\\AddOns\\WeintCodex\\media\\sounds\\rune_"
R.played = 0
function R.Sound(name)
    if K.Get(KEY, "flightGamesSound") == false or not _G.PlaySoundFile then return false end
    local ok = pcall(_G.PlaySoundFile, R.SOUND_PATH .. name .. ".ogg", "Master")
    if ok then R.played = R.played + 1 end
    return ok
end

function R.Light(i, on)
    local b = R.runes[i]
    if not b then return end
    local c = GC["raidMark" .. R.COLORS[i]]
    local f = on and 1 or 0.35
    b.fill:SetColorTexture(c[1] * f, c[2] * f, c[3] * f, 1)
end

-- Jede Wiedergabe hat ihre Nummer: startet eine neue (Neustart mitten in
-- der Folge), hoert die alte still auf, statt mitzuleuchten.
R.gen = 0
function R.Play()
    R.playing, R.pos = true, 0
    R.gen = R.gen + 1
    local gen, step = R.gen, 0
    local function nxt()
        if gen ~= R.gen then return end
        if not FG.views.runes or not FG.views.runes:IsShown() then R.playing = false return end
        step = step + 1
        if step > #R.seq then R.playing = false return end
        local i = R.seq[step]
        R.Light(i, true)
        R.Sound(tostring(i))
        _G.C_Timer.After(R.ON, function()
            if gen ~= R.gen then return end
            R.Light(i, false)
            _G.C_Timer.After(R.OFF, nxt)
        end)
    end
    if _G.C_Timer and _G.C_Timer.After then _G.C_Timer.After(0.6, nxt) else R.playing = false end
end

-- Neue Folge mit n Runen.
function R.NewSeq(n)
    for i = #R.seq, 1, -1 do R.seq[i] = nil end
    for i = 1, n do R.seq[i] = Rand(4) end
end

-- Klick auf Rune i. Gibt zurueck: "ok", "round", "miss" oder nil.
function R.Press(i)
    if R.playing or #R.seq == 0 then return nil end
    R.pos = R.pos + 1
    if R.seq[R.pos] == i then
        R.Sound(tostring(i))
        if R.pos == #R.seq then
            FG.AddScore(30 * #R.seq)
            if _G.C_Timer and _G.C_Timer.After then
                _G.C_Timer.After(0.2, function() R.Sound("ok") end)
            else
                R.Sound("ok")
            end
            R.NewSeq(#R.seq + 1)
            R.Play()
            return "round"
        end
        return "ok"
    end
    R.Sound("fail")
    for j = 1, 4 do R.Light(j, true) end
    if _G.C_Timer and _G.C_Timer.After then
        _G.C_Timer.After(0.35, function() for j = 1, 4 do R.Light(j, false) end end)
    else
        for j = 1, 4 do R.Light(j, false) end
    end
    R.NewSeq(R.START)
    R.Play()
    return "miss"
end

BuildRunes = function()
    local v = View("runes")
    local size, gap = 170, 16
    for i = 1, 4 do
        local b = CreateFrame("Button", nil, v)
        b:SetSize(size, size)
        b:SetPoint("TOPLEFT", v, "TOP", -size - gap / 2 + ((i - 1) % 2) * (size + gap),
            -40 - math.floor((i - 1) / 2) * (size + gap))
        b.fill = b:CreateTexture(nil, "ARTWORK")
        b.fill:SetAllPoints(b)
        K.Border(b, 1, 0, 0, 0, 1, "OVERLAY")
        b:SetScript("OnMouseDown", function() R.Light(i, true) end)
        b:SetScript("OnMouseUp", function() R.Light(i, false) end)
        b:SetScript("OnClick", function() R.Press(i) end)
        R.runes[i] = b
    end
    for i = 1, 4 do R.Light(i, false) end
end

function R.Start()
    for i = 1, 4 do R.Light(i, false) end
    R.NewSeq(R.START)
    R.Play()
end

--------------------------------------------------
-- Autorennen (1.1.11.0, in 3D)
--------------------------------------------------
-- Wunsch: "ein neues Flugspiel - ein Autorennen", dann: "kann man das
-- Rennen vielleicht 3D machen?". Pseudo-3D wie die alten Spielhallen-Rennen,
-- eigener Code: die Strasse besteht aus waagerechten Streifen unter dem
-- Horizont; je Streifen gibt die Tiefe z = ZK / dy (dy = Abstand zum
-- Horizont) die Breite (proportional zu dy) und - ueber die gefahrene
-- Strecke - den Wechsel hell/dunkel, der die Fahrt sichtbar macht. Kurven
-- verschieben die fernen Streifen seitlich (quadratisch zum Horizont hin)
-- und druecken den Wagen nach aussen. Gegner, Muenzen und Oel haben eine
-- Tiefe z und eine Spur; gezeichnet mit SetScale(dy / DYMAX), naehere ueber
-- fernere. Der eigene Wagen steht unten in der Mitte, die Strasse bewegt
-- sich unter ihm (A.p = seitliche Lage, -1..1 = Strassenrand).
-- Steuern: waagerecht mit der Maus. Drei Leben, Muenzen +50, Oel schleudert,
-- neben der Strasse wird man langsamer. Ein Takt nur bei offenem Brett,
-- alles aus festen Pools - nichts je Bild angelegt.
local A = { cars = {}, coins = {}, oils = {}, rows = {}, hills = {},
    HORIZON = 150, DYMAX = 250, ROWH = 5, ZK = 250, HW = 230, SEG = 2.2,
    CURVE_PX = 170, ZFAR = 60, ZGONE = 0.55, PY = 394,
    START = 14, MAX = 42, ACCEL = 0.35, STEER = 2.4, PULL = 1.1,
    POOL = 6, COINS = 4, OILS = 2, LIVES = 3, SAFE = 1.6, SKID = 0.7, COIN_PTS = 50,
    CAR_W = 90, CAR_H = 60, HIT_CAR = 0.40, HIT_COIN = 0.32, HIT_OIL = 0.36 }
A.LANES = { -0.62, 0, 0.62 }
A.CURVES = { -1, -0.6, 0, 0, 0.6, 1 }
A.TRAFFIC = { 1, 2, 3, 6, 7, 5 }
A.SOUND_PATH = "Interface\\AddOns\\WeintCodex\\media\\sounds\\"
A.PZ = A.ZK / (A.PY - A.HORIZON)      -- Tiefe des eigenen Wagens
A.PSCALE = (A.PY - A.HORIZON) / A.DYMAX  -- gleich gross wie andere in dieser Tiefe
FG.A = A

function A.Sound(name)
    if K.Get(KEY, "flightGamesSound") == false or not _G.PlaySoundFile then return false end
    return pcall(_G.PlaySoundFile, A.SOUND_PATH .. name .. ".ogg", "Master")
end

-- Ein Wagen von hinten, aus Flaechen (90 x 60 bei Massstab 1): Schatten,
-- Raeder, Karosserie, Dach mit Heckscheibe, zwei Ruecklichter.
local function Car(parent, col)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(A.CAR_W, A.CAR_H)
    local function Box(layer, sub, w, h, point, x, y)
        local t = f:CreateTexture(nil, layer, nil, sub)
        t:SetSize(w, h)
        t:SetPoint(point, f, point, x, y)
        return t
    end
    f.shadow = Box("BACKGROUND", 0, 96, 12, "BOTTOM", 0, -4)
    f.shadow:SetTexture(K.MEDIA .. "disc")
    f.shadow:SetVertexColor(0, 0, 0, 0.45)
    f.wheelL = Box("ARTWORK", 0, 18, 16, "BOTTOMLEFT", 2, 0)
    f.wheelR = Box("ARTWORK", 0, 18, 16, "BOTTOMRIGHT", -2, 0)
    for _, w in ipairs({ f.wheelL, f.wheelR }) do w:SetColorTexture(0.06, 0.06, 0.07, 1) end
    f.body = Box("ARTWORK", 1, 90, 30, "BOTTOM", 0, 8)
    f.roof = Box("ARTWORK", 1, 62, 20, "BOTTOM", 0, 38)
    f.glass = Box("ARTWORK", 2, 52, 13, "BOTTOM", 0, 40)
    f.glass:SetColorTexture(0, 0, 0, 0.6)
    f.bumper = Box("ARTWORK", 2, 70, 5, "BOTTOM", 0, 10)
    f.bumper:SetColorTexture(0, 0, 0, 0.35)
    local r = GC.raidMark7
    f.lightL = Box("ARTWORK", 3, 16, 7, "TOPLEFT", 6, -26)
    f.lightR = Box("ARTWORK", 3, 16, 7, "TOPRIGHT", -6, -26)
    for _, l in ipairs({ f.lightL, f.lightR }) do l:SetColorTexture(r[1], r[2], r[3], 1) end
    function f.Paint(c)
        f.body:SetColorTexture(c[1] * 0.85, c[2] * 0.85, c[3] * 0.85, 1)
        f.roof:SetColorTexture(c[1] * 0.65, c[2] * 0.65, c[3] * 0.65, 1)
    end
    if col then f.Paint(col) end
    f._scale, f._level = 1, -1
    return f
end
A.Car = Car

-- Lage eines Streifens: Mitte der Strasse und halbe Breite bei Abstand dy.
function A.Center(dy)
    local k = 1 - dy / A.DYMAX
    return 200 + A.curve * A.CURVE_PX * k * k - A.p * A.HW * dy / A.DYMAX
end
function A.HalfWidth(dy) return A.HW * dy / A.DYMAX end

-- Freie Spur ganz hinten? Nie alle drei Spuren in derselben Ferne dicht.
A.busy = {}
function A.FreeLane()
    local busy, nb = A.busy, 0
    for i = 1, 3 do busy[i] = false end
    for _, c in ipairs(A.cars) do
        if c.live and c.z > A.ZFAR - 14 then busy[c.lane] = true end
    end
    for i = 1, 3 do if busy[i] then nb = nb + 1 end end
    if nb >= 2 then return nil end
    local start = Rand(3)
    for k = 0, 2 do
        local l = (start + k - 1) % 3 + 1
        if not busy[l] then return l end
    end
    return nil
end

function A.SpawnCar()
    local lane = A.FreeLane()
    if not lane then return false end
    for _, c in ipairs(A.cars) do
        if not c.live then
            c.live, c.lane, c.z = true, lane, A.ZFAR
            c.speed = 3 + math.random() * 7
            c.Paint(GC["raidMark" .. A.TRAFFIC[Rand(#A.TRAFFIC)]])
            return true
        end
    end
    return false
end

local function SpawnThing(list)
    for _, t in ipairs(list) do
        if not t.live then
            t.live, t.lane, t.z = true, Rand(3), A.ZFAR
            return true
        end
    end
    return false
end

-- Ein Ding mit Tiefe z und Spur zeichnen (oder verstecken).
local function Place(o, w)
    local z = o.z
    if z > A.ZFAR or z < A.ZGONE then o:Hide() return end
    local dy = A.ZK / z
    local scale = dy / A.DYMAX
    if scale < 0.035 then o:Hide() return end
    if math.abs(o._scale - scale) > 0.001 then o:SetScale(scale) o._scale = scale end
    local x = A.Center(dy) + A.LANES[o.lane] * A.HalfWidth(dy)
    o:SetPoint("BOTTOM", A.board, "TOPLEFT", x / scale, -(A.HORIZON + dy) / scale)
    local lvl = A.level + 2 + math.floor(scale * 24)
    if o._level ~= lvl then o:SetFrameLevel(lvl) o._level = lvl end
    o:Show()
end

function A.Paint()
    if A.info then
        A.info:SetText("Leben " .. A.lives .. "   ·   " .. math.floor(A.speed * 4) .. " km/h")
    end
end

function A.Crash(c)
    A.lives = A.lives - 1
    if c then c.live = false c:Hide() end
    A.speed = math.max(A.START, A.speed * 0.5)
    A.safe = A.SAFE
    A.Paint()
    if A.lives <= 0 then
        A.over = true
        A.Sound("fehler")
        A.msg:SetText("Totalschaden!")
        A.again:Show()
        return "over"
    end
    A.Sound("tief")
    return "crash"
end

-- Strasse zeichnen: je Streifen Lage, Breite und (bei Wechsel) Farbe.
function A.DrawRoad()
    local G, R = A.colGrass, A.colRoad
    for j, row in ipairs(A.rows) do
        local dy = (j - 0.5) * A.ROWH
        local hw = A.HalfWidth(dy)
        local c = A.Center(dy)
        local par = math.floor((A.ZK / dy + A.dist) / A.SEG) % 2
        if row.par ~= par then
            row.par = par
            local g, r = G[par + 1], R[par + 1]
            row.grass:SetColorTexture(g[1], g[2], g[3], 1)
            row.road:SetColorTexture(r[1], r[2], r[3], 1)
            local k = A.colKerb[par + 1]
            row.kerbL:SetColorTexture(k[1], k[2], k[3], 1)
            row.kerbR:SetColorTexture(k[1], k[2], k[3], 1)
            row.line1:SetShown(par == 0)
            row.line2:SetShown(par == 0)
        end
        local y = -(A.HORIZON + (j - 1) * A.ROWH)
        local kw = math.max(1, hw * 0.09)
        local lw = math.max(1, hw * 0.025)
        row.road:SetWidth(math.max(1, 2 * hw))
        row.road:SetPoint("TOPLEFT", A.board, "TOPLEFT", c - hw, y)
        row.kerbL:SetWidth(kw)
        row.kerbL:SetPoint("TOPLEFT", A.board, "TOPLEFT", c - hw - kw, y)
        row.kerbR:SetWidth(kw)
        row.kerbR:SetPoint("TOPLEFT", A.board, "TOPLEFT", c + hw, y)
        row.line1:SetWidth(lw)
        row.line1:SetPoint("TOPLEFT", A.board, "TOPLEFT", c - hw * 0.31 - lw / 2, y)
        row.line2:SetWidth(lw)
        row.line2:SetPoint("TOPLEFT", A.board, "TOPLEFT", c + hw * 0.31 - lw / 2, y)
    end
    for _, h in ipairs(A.hills) do
        local x = (h.x0 + A.hill) % 560 - 80
        h:SetPoint("BOTTOM", A.board, "TOPLEFT", x, -A.HORIZON - 2)
    end
end

-- Waagerechte Lage der Maus auf dem Brett (0..400) oder nil.
function A.MouseX()
    local b = A.board
    if not (b and _G.GetCursorPosition and b.GetLeft and b.GetEffectiveScale) then return nil end
    local cx = K.Plain((_G.GetCursorPosition()))
    local l, sc = K.Plain(b:GetLeft()), K.Plain(b:GetEffectiveScale())
    if type(cx) ~= "number" or type(l) ~= "number" or type(sc) ~= "number" or sc <= 0 then return nil end
    return cx / sc - l
end

local function Near(o, width)
    return o.live and o.z <= A.PZ + 0.35 and o.z >= A.PZ - 0.3 and math.abs(A.LANES[o.lane] - A.p) < width
end

-- Ein Schritt um `el` Sekunden.
function A.Tick(_, el)
    el = el or 0
    if el > 0.1 then el = 0.1 end
    if A.over then return end
    local off = math.abs(A.p) > 1.05
    if off then
        A.speed = math.max(8, A.speed - 18 * el)
    else
        A.speed = math.min(A.MAX, A.speed + A.ACCEL * el)
    end
    local dz = A.speed * el
    A.dist = A.dist + dz
    A.meter = A.meter + dz
    if A.meter >= 1 then
        local n = math.floor(A.meter)
        A.meter = A.meter - n
        FG.AddScore(n)
    end
    -- Kurven: Ziel wechselt alle paar Sekunden, die Strasse folgt weich.
    A.curveIn = A.curveIn - el
    if A.curveIn <= 0 then
        A.curveT = A.CURVES[Rand(#A.CURVES)]
        A.curveIn = 3 + math.random() * 3
    end
    local dc = A.curveT - A.curve
    local cs = 0.6 * el
    if dc > cs then dc = cs elseif dc < -cs then dc = -cs end
    A.curve = A.curve + dc
    A.hill = (A.hill - A.curve * A.speed * el * 1.2) % 560
    -- Lenken: zur Maus; die Kurve zieht nach aussen; Oel schleudert.
    if A.skid > 0 then
        A.skid = A.skid - el
        A.p = A.p + A.drift * el
    else
        local mx = A.MouseX()
        if mx then
            local t = (mx - 200) / 160
            if t > 1.3 then t = 1.3 elseif t < -1.3 then t = -1.3 end
            local d = t - A.p
            local st = A.STEER * el
            if d > st then d = st elseif d < -st then d = -st end
            A.p = A.p + d
        end
    end
    A.p = A.p - A.curve * (A.speed / A.MAX) * A.PULL * el
    if A.p > 1.5 then A.p = 1.5 elseif A.p < -1.5 then A.p = -1.5 end
    A.DrawRoad()
    -- Eigener Wagen: rueckt ein wenig in die Richtung, in die er lenkt.
    if el > 0 then
        local k = el * 8
        if k > 1 then k = 1 end
        A.vel = A.vel + ((A.p - A.lastP) / el - A.vel) * k
    end
    A.lastP = A.p
    A.player:SetPoint("BOTTOM", A.board, "TOPLEFT", (200 + A.vel * 12) / A.PSCALE, -A.PY / A.PSCALE)
    if A.safe > 0 then
        A.safe = A.safe - el
        A.player:SetAlpha((math.floor(A.safe * 8) % 2 == 0) and 0.35 or 1)
    else
        A.player:SetAlpha(1)
    end
    -- Verkehr, Muenzen, Oel
    A.spawnIn = A.spawnIn - el
    if A.spawnIn <= 0 then
        A.SpawnCar()
        A.spawnIn = (0.8 + math.random() * 0.9) * A.START / A.speed + 0.3
        if math.random() < 0.4 then SpawnThing(A.coins) end
        if math.random() < 0.12 then SpawnThing(A.oils) end
    end
    for _, c in ipairs(A.cars) do
        if c.live then
            c.z = c.z - (A.speed - c.speed) * el
            if c.z < A.ZGONE then c.live = false c:Hide()
            else
                Place(c)
                if A.safe <= 0 and Near(c, A.HIT_CAR) then
                    if A.Crash(c) == "over" then return end
                end
            end
        end
    end
    for _, t in ipairs(A.coins) do
        if t.live then
            t.z = t.z - A.speed * el
            if t.z < A.ZGONE then t.live = false t:Hide()
            elseif Near(t, A.HIT_COIN) then
                t.live = false
                t:Hide()
                FG.AddScore(A.COIN_PTS)
                A.coinsGot = A.coinsGot + 1
                A.Sound("hoch")
            else
                Place(t)
            end
        end
    end
    for _, t in ipairs(A.oils) do
        if t.live then
            t.z = t.z - A.speed * el
            if t.z < A.ZGONE then t.live = false t:Hide()
            else
                Place(t)
                if A.skid <= 0 and Near(t, A.HIT_OIL) then
                    A.skid = A.SKID
                    A.drift = (math.random() < 0.5 and -1 or 1) * (1.2 + math.random() * 0.6)
                    A.Sound("trill")
                end
            end
        end
    end
    A.clock = A.clock + el
    if A.clock >= 0.5 then A.clock = 0 A.Paint() end
end

BuildRace = function()
    local v = View("race")
    local board = CreateFrame("Frame", nil, v)
    board:SetSize(FG.BOARD, FG.BOARD)
    board:SetPoint("TOP", v, "TOP", 0, -30)
    if board.SetClipsChildren then board:SetClipsChildren(true) end
    A.board = board
    A.level = board:GetFrameLevel()
    -- Farben: alles aus GameColors (core/ui.lua), nur abgedunkelt.
    local b6, g4, w8, r7 = GC.raidMark6, GC.raidMark4, GC.raidMark8, GC.raidMark7
    A.colGrass = { { g4[1] * 0.20, g4[2] * 0.34, g4[3] * 0.20 }, { g4[1] * 0.16, g4[2] * 0.27, g4[3] * 0.16 } }
    A.colRoad = { { w8[1] * 0.24, w8[2] * 0.24, w8[3] * 0.26 }, { w8[1] * 0.21, w8[2] * 0.21, w8[3] * 0.23 } }
    A.colKerb = { { w8[1] * 0.9, w8[2] * 0.9, w8[3] * 0.9 }, { r7[1] * 0.85, r7[2] * 0.85, r7[3] * 0.85 } }
    local sky = board:CreateTexture(nil, "BACKGROUND", nil, 0)
    sky:SetPoint("TOPLEFT", board, "TOPLEFT", 0, 0)
    sky:SetPoint("TOPRIGHT", board, "TOPRIGHT", 0, 0)
    sky:SetHeight(A.HORIZON)
    sky:SetColorTexture(b6[1] * 0.35, b6[2] * 0.42, b6[3] * 0.62, 1)
    local glow = board:CreateTexture(nil, "BACKGROUND", nil, 1)
    glow:SetPoint("BOTTOMLEFT", board, "TOPLEFT", 0, -A.HORIZON)
    glow:SetPoint("BOTTOMRIGHT", board, "TOPRIGHT", 0, -A.HORIZON)
    glow:SetHeight(40)
    glow:SetColorTexture(b6[1] * 0.55, b6[2] * 0.6, b6[3] * 0.75, 0.6)
    for i = 1, 5 do
        local h = board:CreateTexture(nil, "BACKGROUND", nil, 2)
        h:SetTexture(K.MEDIA .. "disc")
        local w = 120 + (i % 3) * 50
        h:SetSize(w, w * 0.45)
        h:SetVertexColor(g4[1] * 0.12, g4[2] * 0.2, g4[3] * 0.14, 1)
        h.x0 = (i - 1) * 112
        A.hills[i] = h
    end
    local n = math.floor(A.DYMAX / A.ROWH)
    for j = 1, n do
        local row = {}
        local y = -(A.HORIZON + (j - 1) * A.ROWH)
        row.grass = board:CreateTexture(nil, "BORDER", nil, 0)
        row.grass:SetPoint("TOPLEFT", board, "TOPLEFT", 0, y)
        row.grass:SetPoint("TOPRIGHT", board, "TOPRIGHT", 0, y)
        row.grass:SetHeight(A.ROWH)
        row.road = board:CreateTexture(nil, "BORDER", nil, 1)
        row.kerbL = board:CreateTexture(nil, "BORDER", nil, 2)
        row.kerbR = board:CreateTexture(nil, "BORDER", nil, 2)
        row.line1 = board:CreateTexture(nil, "BORDER", nil, 3)
        row.line2 = board:CreateTexture(nil, "BORDER", nil, 3)
        for _, t in ipairs({ row.road, row.kerbL, row.kerbR, row.line1, row.line2 }) do t:SetHeight(A.ROWH) end
        local lc = A.colKerb[1]
        row.line1:SetColorTexture(lc[1], lc[2], lc[3], 0.9)
        row.line2:SetColorTexture(lc[1], lc[2], lc[3], 0.9)
        A.rows[j] = row
    end
    local y1 = GC.raidMark1
    for i = 1, A.COINS do
        local t = CreateFrame("Frame", nil, board)
        t:SetSize(34, 34)
        t.tex = t:CreateTexture(nil, "ARTWORK")
        t.tex:SetAllPoints(t)
        t.tex:SetTexture(K.MEDIA .. "disc")
        t.tex:SetVertexColor(y1[1], y1[2], y1[3], 1)
        t._scale, t._level = 1, -1
        t:Hide()
        A.coins[i] = t
    end
    for i = 1, A.OILS do
        local t = CreateFrame("Frame", nil, board)
        t:SetSize(110, 26)
        t.tex = t:CreateTexture(nil, "ARTWORK")
        t.tex:SetAllPoints(t)
        t.tex:SetTexture(K.MEDIA .. "disc")
        t.tex:SetVertexColor(0, 0, 0, 0.85)
        t._scale, t._level = 1, -1
        t:Hide()
        A.oils[i] = t
    end
    for i = 1, A.POOL do
        local c = Car(board)
        c:Hide()
        A.cars[i] = c
    end
    A.player = Car(board, C.accent)
    A.player:SetScale(A.PSCALE)
    A.player:SetFrameLevel(A.level + 40)
    local over = CreateFrame("Frame", nil, board)
    over:SetAllPoints(board)
    over:SetFrameLevel(A.level + 50)
    A.info = K.NewText(over, 12)
    A.info:SetPoint("TOPLEFT", board, "TOPLEFT", 8, -8)
    A.info:SetJustifyH("LEFT")
    local tb = C.textBright
    A.info:SetTextColor(tb[1], tb[2], tb[3])
    A.msg = K.NewText(over, 22)
    A.msg:SetPoint("CENTER", board, "CENTER", 0, 30)
    A.msg:SetTextColor(tb[1], tb[2], tb[3])
    A.again = Button(over, "Neues Rennen", 160, 30, function() FG.Play("race") end)
    A.again:SetPoint("CENTER", board, "CENTER", 0, -14)
    A.again:Hide()
    v:SetScript("OnShow", function() board:SetScript("OnUpdate", A.Tick) end)
    v:SetScript("OnHide", function() board:SetScript("OnUpdate", nil) end)
end

function A.Start()
    A.speed, A.lives, A.over, A.safe, A.skid, A.drift = A.START, A.LIVES, false, 0, 0, 0
    A.p, A.lastP, A.vel, A.dist, A.meter, A.spawnIn, A.clock, A.coinsGot = 0, 0, 0, 0, 0, 0.8, 0, 0
    A.curve, A.curveT, A.curveIn, A.hill = 0, 0, 2, 0
    for _, list in ipairs({ A.cars, A.coins, A.oils }) do
        for _, t in ipairs(list) do t.live = false t:Hide() end
    end
    for _, row in ipairs(A.rows) do row.par = nil end
    if A.msg then A.msg:SetText("") end
    if A.again then A.again:Hide() end
    if A.board then A.DrawRoad() end
    A.Paint()
end

--------------------------------------------------
-- Bestenliste der Gilde (6.89.0.0)
--------------------------------------------------
-- Wunsch: "Bestenlisten - best erreichte Punkte und pro Flug innerhalb der
-- Gilde." Fuenfte Ausnahme nach aussen (CLAUDE.md): Addon-Nachrichten mit
-- dem Praefix WCFG, nur an die Gilde, nur Spiel, Punkte, Knoten der
-- Flugstrecke und Flugdauer - kein freier Text. Der Name kommt aus dem
-- Absenderfeld, nie aus der Nachricht. Schalter flightGamesShare (ab Werk
-- an, nur mit den Flugspielen).
--   s,<g>,<Punkte>,<von|0>,<nach|0>,<Sekunden|0>  nach jedem Spiel eines Flugs
--   q                                            Bitte um Bestwerte (Einloggen +40 s, alle 30 min)
--   b,<g>,<Punkte>                               eigener Bestwert je Spiel (Antwort)
--   r,<g>,<Punkte>,<von>,<nach>                  eigener Bestwert je Strecke (Antwort)
-- Gespeichert in WeintCodex_SavedData.flightGames.board.

FG.PREFIX = "WCFG"
FG.CODE = { jewels = "j", mahjong = "m", hunt = "h", pairs = "p", runes = "f", race = "a" }
FG.GAME_OF = { j = "jewels", m = "mahjong", h = "hunt", p = "pairs", f = "runes", a = "race" }
FG.SCORE_MAX = 5000000
FG.NODE_MAX = 99999
FG.SECS_MAX = 7200
FG.MSG_MAX = 64
FG.SEND_GAP = 1.0
FG.QUEUE_MAX = 40
FG.ANSWER_MAX = 20
FG.ANSWER_GAP = 600
FG.REQUEST_EVERY = 1800
FG.RATE_WINDOW, FG.RATE_MAX, FG.SENDER_MAX = 60, 30, 300
FG.NAMES_MAX, FG.ROUTES_MAX, FG.NODES_MAX = 200, 300, 600
FG.stats = { sent = 0, received = 0, rejected = 0, answered = 0 }

local bqueue = {}
FG.queue = bqueue
local fgSenders, fgSenderN = {}, 0

function FG.Sharing() return FG.Active() and K.Get(KEY, "flightGamesShare") ~= false end

local function Epoch()
    local t = _G.time and K.Plain(_G.time())
    return type(t) == "number" and t or 0
end
local function Clock()
    local t = _G.GetTime and K.Plain(_G.GetTime())
    return type(t) == "number" and t or 0
end
local function FGInGuild() return _G.IsInGuild and K.Bool(_G.IsInGuild(), false) or false end
local function FGInCombat() return _G.InCombatLockdown and K.Bool(_G.InCombatLockdown(), true) or false end

local function Realm()
    local r = WeintCodex.RealmNameNormalized()
    return (type(r) == "string" and r ~= "") and r or nil
end
-- "Name-Realm" wie das Absenderfeld; nil ohne Antwort des Clients.
function FG.Me()
    local n = _G.UnitName and K.Plain(_G.UnitName("player"))
    if type(n) ~= "string" or n == "" then return nil end
    local r = Realm()
    return r and (n .. "-" .. r) or n
end
function FG.FullName(sender)
    sender = K.Plain(sender)
    if type(sender) ~= "string" or sender == "" or #sender > 60 or sender:find("[%c|,]") then return nil end
    if not sender:find("-", 1, true) then
        local r = Realm()
        if r then sender = sender .. "-" .. r end
    end
    return sender
end

function FG.Board(create)
    local sd = _G.WeintCodex_SavedData
    if type(sd) ~= "table" then return nil end
    local fg = sd.flightGames
    if type(fg) ~= "table" then
        if not create then return nil end
        fg = { best = {} }
        sd.flightGames = fg
    end
    local b = fg.board
    if type(b) ~= "table" then
        if not create then return nil end
        b = {}
        fg.board = b
    end
    if type(b.all) ~= "table" then b.all = {} end
    if type(b.route) ~= "table" then b.route = {} end
    if type(b.nodes) ~= "table" then b.nodes = {} end
    return b
end

function FG.RouteKey(from, to)
    if type(from) ~= "number" or type(to) ~= "number" or from < 1 or to < 1 or from == to then return nil end
    return from .. ">" .. to
end

-- Ein Eintrag je Name und Spiel: nur Besseres ersetzt. Voll -> der aelteste geht.
-- 1.1.14.2 (Wunsch: "Bestenlisten sollten auch die Route anzeigen und wie
-- lange man geflogen ist"): { Punkte, Zeit, Strecke "von>nach", Flugdauer s }
-- - Strecke und Dauer nur, wenn sie zu DIESEN Punkten bekannt sind.
local function Put(list, name, score, t, rk, secs)
    local e = list[name]
    if e then
        if e[1] == score and not e[3] and not e[4] and (rk or secs) then
            e[3], e[4] = rk, secs
            return true
        end
        if e[1] >= score then return false end
        e[1], e[2], e[3], e[4] = score, t, rk, secs
        return true
    end
    local n, oldK, oldT = 0, nil, nil
    for k, v in pairs(list) do
        n = n + 1
        if not oldT or (v[2] or 0) < oldT then oldK, oldT = k, v[2] or 0 end
    end
    if n >= FG.NAMES_MAX and oldK then list[oldK] = nil end
    list[name] = { score, t, rk, secs }
    return true
end

local function Newest(r)
    local m = 0
    for _, list in pairs(r) do for _, v in pairs(list) do if (v[2] or 0) > m then m = v[2] or 0 end end end
    return m
end

function FG.Enter(game, name, score, routeKey, t, secs)
    local b = FG.Board(true)
    if not (b and FG.CODE[game] and type(name) == "string" and type(score) == "number" and score > 0) then return false end
    t = t or Epoch()
    if type(secs) ~= "number" or secs <= 0 then secs = nil end
    b.all[game] = b.all[game] or {}
    local changed = Put(b.all[game], name, score, t, routeKey, secs)
    if routeKey then
        local r = b.route[routeKey]
        if not r then
            local n, oldK, oldT = 0, nil, nil
            for k, v in pairs(b.route) do
                n = n + 1
                local nt = Newest(v)
                if not oldT or nt < oldT then oldK, oldT = k, nt end
            end
            if n >= FG.ROUTES_MAX and oldK then b.route[oldK] = nil end
            r = {}
            b.route[routeKey] = r
        end
        r[game] = r[game] or {}
        changed = Put(r[game], name, score, t, routeKey, secs) or changed
    end
    return changed
end

-- 1.1.14.2 (Wunsch: "einsehen, welches Spiel am beliebtesten ist"): jede
-- Runde mit Punkten zaehlt einmal - die eigenen beim Landen, die der Gilde
-- aus den Ergebnissen, die sie ohnehin schickt (WCFG "s"). Es geht dafuer
-- nichts Neues hinaus; gezaehlt wird also nur, was dieser Client gesehen
-- hat. plays[Spiel][Name] = Runden.
function FG.CountPlay(game, name)
    local b = FG.Board(true)
    if not (b and FG.CODE[game] and type(name) == "string") then return false end
    if type(b.plays) ~= "table" then b.plays = {} end
    local list = b.plays[game]
    if not list then list = {} b.plays[game] = list end
    if not list[name] then
        local n = 0
        for _ in pairs(list) do n = n + 1 end
        if n >= FG.NAMES_MAX then return false end
    end
    list[name] = (list[name] or 0) + 1
    return true
end

-- Spiele nach Runden: { {key, name, rounds, players, mine}, ... }, alle sechs,
-- auch ungespielte (0 Runden gesehen ist hier eine Zaehlung, keine Luecke).
function FG.Popularity()
    local b, me = FG.Board(), FG.Me()
    local plays = b and type(b.plays) == "table" and b.plays or {}
    local out = {}
    for i, g in ipairs(FG.GAMES) do
        local rounds, players, mine = 0, 0, 0
        for name, n in pairs(plays[g.key] or {}) do
            rounds, players = rounds + n, players + 1
            if name == me then mine = n end
        end
        out[#out + 1] = { key = g.key, name = g.name, rounds = rounds, players = players, mine = mine, i = i }
    end
    table.sort(out, function(x, y)
        if x.rounds ~= y.rounds then return x.rounds > y.rounds end
        return x.i < y.i
    end)
    return out
end

function FG.NoteNode(id, name)
    if type(id) ~= "number" or type(name) ~= "string" or name == "" then return end
    local b = FG.Board(true)
    if not b then return end
    if not b.nodes[id] then
        local n = 0
        for _ in pairs(b.nodes) do n = n + 1 end
        if n >= FG.NODES_MAX then return end
    end
    b.nodes[id] = name
end

function FG.RouteName(key)
    if type(key) ~= "string" then return nil end
    local a, z = key:match("^(%d+)>(%d+)$")
    if not a then return nil end
    local b = FG.Board()
    local na, nz = b and b.nodes[tonumber(a)], b and b.nodes[tonumber(z)]
    -- Nie auf der eigenen Flugkarte gesehen: Name aus den Reisedaten
    -- (classic, englisch) statt einer Nummer.
    local td = WeintCodex.TravelData and WeintCodex.TravelData.taxi
    local function Data(id)
        local e = td and td[tonumber(id)]
        return e and type(e[5]) == "string" and (e[5]:match("^([^,]+)") or e[5]) or nil
    end
    na, nz = na or Data(a), nz or Data(z)
    if na and nz then return na .. " → " .. nz end
    return "Strecke " .. (na or a) .. " → " .. (nz or z)
end

-- Strecke des laufenden, sonst des letzten Flugs.
function FG.CurrentRouteKey()
    local f = FG.flight
    return FG.RouteKey(f.fromID, f.toID) or FG.lastRouteKey
end

-- Rangliste: { {name, score, t, own}, ... } absteigend, Gleichstand: frueher vorn.
function FG.Ranking(game, routeKey)
    local b = FG.Board()
    local list
    if b then
        if routeKey then list = b.route[routeKey] and b.route[routeKey][game]
        else list = b.all[game] end
    end
    local out, me = {}, FG.Me()
    for name, v in pairs(list or {}) do
        out[#out + 1] = { name = name, score = v[1], t = v[2] or 0, own = (name == me), route = v[3], secs = v[4] }
    end
    table.sort(out, function(x, y)
        if x.score ~= y.score then return x.score > y.score end
        if x.t ~= y.t then return x.t < y.t end
        return x.name < y.name
    end)
    return out
end

function FG.RankOf(game, routeKey, name)
    name = name or FG.Me()
    for i, e in ipairs(FG.Ranking(game, routeKey)) do if e.name == name then return i end end
    return nil
end

-- Bestwerte von vor der Bestenliste nachtragen (eigener Name).
function FG.SeedOwn()
    local me, best = FG.Me(), FG.Best()
    if not (me and best) then return end
    for g in pairs(FG.CODE) do
        if type(best[g]) == "number" and best[g] > 0 then FG.Enter(g, me, best[g], nil, nil) end
    end
end

-- Nachrichten bauen und strikt pruefen ------------------------------

function FG.FormatScore(game, score, from, to, secs)
    return "s," .. FG.CODE[game] .. "," .. math.floor(score) .. "," .. math.floor(from or 0) .. ","
        .. math.floor(to or 0) .. "," .. math.floor(secs or 0)
end

local function Num(s, max)
    if type(s) ~= "string" or #s > 8 then return nil end
    local n = tonumber(s)
    if not n or n < 0 or n > max or n ~= math.floor(n) then return nil end
    return n
end

-- Liefert kind, game, score, from, to, secs - oder nil.
function FG.Parse(text)
    if type(text) ~= "string" or #text > FG.MSG_MAX then return nil end
    if text == "q" then return "q" end
    local g, s, a, z, d = text:match("^s,(%l),(%d+),(%d+),(%d+),(%d+)$")
    if g then
        local game = FG.GAME_OF[g]
        s, a, z, d = Num(s, FG.SCORE_MAX), Num(a, FG.NODE_MAX), Num(z, FG.NODE_MAX), Num(d, FG.SECS_MAX)
        if not (game and s and s > 0 and a and z and d) then return nil end
        if (a == 0) ~= (z == 0) or (a > 0 and a == z) then return nil end
        return "s", game, s, a, z, d
    end
    g, s = text:match("^b,(%l),(%d+)$")
    if g then
        local game = FG.GAME_OF[g]
        s = Num(s, FG.SCORE_MAX)
        if not (game and s and s > 0) then return nil end
        return "b", game, s
    end
    g, s, a, z = text:match("^r,(%l),(%d+),(%d+),(%d+)$")
    if g then
        local game = FG.GAME_OF[g]
        s, a, z = Num(s, FG.SCORE_MAX), Num(a, FG.NODE_MAX), Num(z, FG.NODE_MAX)
        if not (game and s and s > 0 and a and z and a > 0 and z > 0 and a ~= z) then return nil end
        return "r", game, s, a, z
    end
    return nil
end

function FG.Push(line)
    if not (FG.Sharing() and FGInGuild()) or #bqueue >= FG.QUEUE_MAX then return false end
    bqueue[#bqueue + 1] = line
    if FG.sendFrame then FG.sendFrame:Show() end
    return true
end

-- Eigenes Ergebnis: in die eigene Liste und (wenn geteilt) an die Gilde.
function FG.Submit(game, score, from, to, secs)
    local me = FG.Me()
    local rk = FG.RouteKey(from, to)
    if me then
        FG.Enter(game, me, score, rk, nil, secs)
        FG.CountPlay(game, me)
    end
    if not rk then from, to = 0, 0 end
    if type(secs) ~= "number" or secs < 0 then secs = 0 end
    if secs > FG.SECS_MAX then secs = FG.SECS_MAX end
    score = math.min(score, FG.SCORE_MAX)
    return FG.Push(FG.FormatScore(game, score, from, to, secs))
end

local fgNextSend = 0
function FG.SendNext(now)
    if #bqueue == 0 then return true end
    if now < fgNextSend or FGInCombat() then return false end
    local cc = _G.C_ChatInfo
    if not (cc and cc.SendAddonMessage and FG.Sharing()) then
        for i = #bqueue, 1, -1 do bqueue[i] = nil end
        return true
    end
    local ok, res = WeintCodex.Comm.Send(FG.PREFIX, bqueue[1], "GUILD")
    if ok and (res == nil or res == true or res == 0) then
        table.remove(bqueue, 1)
        FG.stats.sent = FG.stats.sent + 1
        fgNextSend = now + FG.SEND_GAP
    else
        fgNextSend = now + 5
    end
    return #bqueue == 0
end

local sendFrame = CreateFrame("Frame")
sendFrame:Hide()
local fgAcc = 0
sendFrame:SetScript("OnUpdate", WeintCodex.Measured("Flugspiele", function(self, el)
    fgAcc = fgAcc + (el or 0)
    if fgAcc < 0.25 then return end
    fgAcc = 0
    if FG.SendNext(Clock()) then self:Hide() end
end))
FG.sendFrame = sendFrame

-- Antwort auf "q": hoechstens einmal je FG.ANSWER_GAP s, hoechstens
-- FG.ANSWER_MAX Zeilen - Bestwerte je Spiel, dann die besten Strecken.
function FG.AnswerLines()
    local lines, best, me = {}, FG.Best(), FG.Me()
    for _, g in ipairs(FG.GAMES) do
        local s = best and best[g.key]
        if type(s) == "number" and s > 0 then lines[#lines + 1] = "b," .. FG.CODE[g.key] .. "," .. math.min(math.floor(s), FG.SCORE_MAX) end
    end
    local b, mine = FG.Board(), {}
    for key, r in pairs(b and b.route or {}) do
        local a, z = key:match("^(%d+)>(%d+)$")
        for game, list in pairs(r) do
            local e = me and list[me]
            if e and FG.CODE[game] and a then mine[#mine + 1] = { game = game, score = e[1], a = a, z = z } end
        end
    end
    table.sort(mine, function(x, y) return x.score > y.score end)
    for _, e in ipairs(mine) do
        if #lines >= FG.ANSWER_MAX then break end
        lines[#lines + 1] = "r," .. FG.CODE[e.game] .. "," .. math.min(math.floor(e.score), FG.SCORE_MAX) .. "," .. e.a .. "," .. e.z
    end
    return lines
end

FG.lastAnswer = nil
function FG.QueueAnswer()
    local n = 0
    for _, l in ipairs(FG.AnswerLines()) do if FG.Push(l) then n = n + 1 end end
    if n > 0 then FG.stats.answered = FG.stats.answered + 1 end
    return n
end

function FG.OnQuery(now)
    if FG.lastAnswer and now - FG.lastAnswer < FG.ANSWER_GAP then return false end
    FG.lastAnswer = now
    local later = _G.C_Timer and _G.C_Timer.After
    if later then later(math.random() * 5, FG.QueueAnswer) else FG.QueueAnswer() end
    return true
end

FG.lastRequest = nil
function FG.Request()
    if not (FG.Sharing() and FGInGuild()) then return false end
    local now = Clock()
    if FG.lastRequest and now - FG.lastRequest < 60 then return false end
    FG.lastRequest = now
    return FG.Push("q")
end

function FG.Allow(sender, now)
    local r = fgSenders[sender]
    if not r then
        if fgSenderN >= FG.SENDER_MAX then return false end
        r = { now, 0 }
        fgSenders[sender] = r
        fgSenderN = fgSenderN + 1
    end
    if now - r[1] > FG.RATE_WINDOW then r[1], r[2] = now, 0 end
    r[2] = r[2] + 1
    return r[2] <= FG.RATE_MAX
end

function FG.OnAddonMessage(prefix, text, channel, sender, now)
    prefix, text, channel = K.Plain(prefix), K.Plain(text), K.Plain(channel)
    if prefix ~= FG.PREFIX then return false end
    if channel ~= "GUILD" or not FG.Sharing() then FG.stats.rejected = FG.stats.rejected + 1 return false end
    local name = FG.FullName(sender)
    if not name then FG.stats.rejected = FG.stats.rejected + 1 return false end
    if name == FG.Me() then return false end
    now = type(now) == "number" and now or Clock()
    if not FG.Allow(name, now) then FG.stats.rejected = FG.stats.rejected + 1 return false end
    local kind, game, score, a, z, d = FG.Parse(text)
    if not kind then FG.stats.rejected = FG.stats.rejected + 1 return false end
    FG.stats.received = FG.stats.received + 1
    if kind == "q" then return FG.OnQuery(now) or true end
    if kind == "b" then FG.Enter(game, name, score, nil, nil)
    elseif kind == "s" then
        FG.Enter(game, name, score, FG.RouteKey(a, z), nil, d)
        FG.CountPlay(game, name)
    else FG.Enter(game, name, score, FG.RouteKey(a, z), nil) end
    if FG.views and FG.views.board and FG.views.board:IsShown() then FG.PaintBoard() end
    return true
end

-- Klassen aus der Gildenliste (fuer die Farbe des Namens).
FG.roster = {}
function FG.ScanRoster()
    if not (_G.GetNumGuildMembers and _G.GetGuildRosterInfo) then return 0 end
    local ok, n = pcall(_G.GetNumGuildMembers)
    n = ok and K.Plain(n) or 0
    if type(n) ~= "number" then return 0 end
    for i = 1, math.min(n, 1000) do
        local ok2, name, _, _, _, _, _, _, _, _, _, class = pcall(_G.GetGuildRosterInfo, i)
        name, class = ok2 and K.Plain(name), ok2 and K.Plain(class)
        if type(name) == "string" and type(class) == "string" then
            FG.roster[FG.FullName(name) or name] = class
        end
    end
    return n
end
function FG.ClassColor(name)
    local class = FG.roster[name]
    if not class then return nil end
    local cc
    if _G.C_ClassColor and _G.C_ClassColor.GetClassColor then
        local ok, col = pcall(_G.C_ClassColor.GetClassColor, class)
        if ok and type(col) == "table" then cc = col end
    end
    if not cc and type(_G.RAID_CLASS_COLORS) == "table" then cc = _G.RAID_CLASS_COLORS[class] end
    if type(cc) ~= "table" or type(cc.r) ~= "number" then return nil end
    return cc
end

function FG.StatusLines()
    local b, n, r = FG.Board(), 0, 0
    for _, list in pairs(b and b.all or {}) do for _ in pairs(list) do n = n + 1 end end
    for _ in pairs(b and b.route or {}) do r = r + 1 end
    return {
        string.format("Gilde: %s · gesendet %d · empfangen %d · abgewiesen %d · beantwortet %d",
            FG.Sharing() and "teilen an" or "teilen aus", FG.stats.sent, FG.stats.received, FG.stats.rejected, FG.stats.answered),
        string.format("Bestenliste: %d Einträge (alle Zeiten) · %d Strecken", n, r),
    }
end

-- Pillen mit runden Enden (wie die Farm-Leiste des Sammel-Atlas).
FG.PILL_H = 22
local function PaintPill(b, on, hot)
    local a, base = K.Highlight(), GC.kachelFill
    local r, g, bl
    if on then
        local k = hot and 0.55 or 0.40
        r, g, bl = base[1] + (a[1] - base[1]) * k, base[2] + (a[2] - base[2]) * k, base[3] + (a[3] - base[3]) * k
    else
        local s1 = hot and (C.borderStrong or C.surface3) or C.surface3
        r, g, bl = s1[1], s1[2], s1[3]
    end
    b.fill:SetColorTexture(r, g, bl, 1)
    b.capL:SetVertexColor(r, g, bl, 1)
    b.capR:SetVertexColor(r, g, bl, 1)
    local tc = on and C.textBright or C.textNormal
    b.text:SetTextColor(tc[1], tc[2], tc[3], on and 1 or 0.85)
    b.on = on
end
FG.PaintPill = PaintPill

local function Pill(parent, text, w, onClick)
    local H = FG.PILL_H
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, H)
    b.fill = b:CreateTexture(nil, "BACKGROUND")
    b.fill:SetPoint("TOPLEFT", b, "TOPLEFT", H / 2, 0)
    b.fill:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -H / 2, 0)
    b.capL = b:CreateTexture(nil, "BACKGROUND")
    b.capL:SetSize(H, H)
    b.capL:SetPoint("LEFT", b, "LEFT", 0, 0)
    b.capL:SetTexture(K.MEDIA .. "disc")
    b.capR = b:CreateTexture(nil, "BACKGROUND")
    b.capR:SetSize(H, H)
    b.capR:SetPoint("RIGHT", b, "RIGHT", 0, 0)
    b.capR:SetTexture(K.MEDIA .. "disc")
    b.text = K.NewText(b, 12)
    b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.text:SetText(text)
    b:SetScript("OnEnter", function(self) self._hot = true PaintPill(self, self.on, true) end)
    b:SetScript("OnLeave", function(self) self._hot = nil PaintPill(self, self.on, false) end)
    if onClick then b:SetScript("OnClick", onClick) end
    PaintPill(b, false, false)
    return b
end
FG.Pill = Pill

-- Masse der Ansicht (Breite der Ansicht = FG.W - 40). Spalten: Platz,
-- Name, Punkte, Datum - nichts reicht ueber die Ansicht hinaus.
FG.BL = {
    -- 1.1.11.0: sechs Spiele in zwei Reihen a drei (wie die Auswahl).
    GAME_W = 124, GAME_COLS = 3, SCOPE_W = 120, SCOPES = 3, GAP = 10,
    Y_GAMES = -4, Y_GAMES2 = -36, Y_SCOPE = -68, Y_LABEL = -100, Y_HEAD = -124, Y_ROWS = -144, ROW_H = 28, ROWS = 10,
    COLS = { { x = 8, w = 28 }, { x = 42, w = 176 }, { x = 224, w = 84 }, { x = 314, w = 78 } },
    BACK_W = 140, BACK_H = 28,
}
FG.bstate = { game = "jewels", scope = "all", from = "ask" }
FG.HEAD_BEST = { "#", "Name", "Punkte", "Datum" }
FG.HEAD_POP = { "#", "Spiel", "Runden", "Spieler" }

local function DateText(t)
    if type(t) ~= "number" or t <= 0 or not _G.date then return "" end
    local ok, s = pcall(_G.date, "%d.%m.%y", t)
    return ok and type(s) == "string" and s or ""
end

local function BuildBoardView()
    local v = View("board")
    local L, vw = FG.BL, FG.W - 40
    v.games = {}
    local cols = L.GAME_COLS
    local gx = (vw - (cols * L.GAME_W + (cols - 1) * L.GAP)) / 2
    for i, g in ipairs(FG.GAMES) do
        local key = g.key
        local p = Pill(v, g.name, L.GAME_W, function()
            FG.bstate.game = key
            if FG.bstate.scope == "pop" then FG.bstate.scope = "all" end
            FG.PaintBoard()
        end)
        p:SetPoint("TOPLEFT", v, "TOPLEFT", gx + ((i - 1) % cols) * (L.GAME_W + L.GAP),
            math.floor((i - 1) / cols) == 0 and L.Y_GAMES or L.Y_GAMES2)
        p.key = key
        v.games[i] = p
    end
    local sx = (vw - (L.SCOPES * L.SCOPE_W + (L.SCOPES - 1) * L.GAP)) / 2
    v.scopeAll = Pill(v, "Alle Zeiten", L.SCOPE_W, function() FG.bstate.scope = "all" FG.PaintBoard() end)
    v.scopeAll:SetPoint("TOPLEFT", v, "TOPLEFT", sx, L.Y_SCOPE)
    v.scopeRoute = Pill(v, "Dieser Flug", L.SCOPE_W, function() FG.bstate.scope = "route" FG.PaintBoard() end)
    v.scopeRoute:SetPoint("TOPLEFT", v, "TOPLEFT", sx + L.SCOPE_W + L.GAP, L.Y_SCOPE)
    -- 1.1.14.2: welches Spiel am meisten gespielt wird
    v.scopePop = Pill(v, "Beliebt", L.SCOPE_W, function() FG.bstate.scope = "pop" FG.PaintBoard() end)
    v.scopePop:SetPoint("TOPLEFT", v, "TOPLEFT", sx + 2 * (L.SCOPE_W + L.GAP), L.Y_SCOPE)
    local m, tb = C.textMuted, C.textBright
    v.label = K.NewText(v, 12)
    v.label:SetPoint("TOPLEFT", v, "TOPLEFT", 0, L.Y_LABEL)
    v.label:SetWidth(vw)
    v.label:SetJustifyH("CENTER")
    v.label:SetWordWrap(false)
    v.label:SetTextColor(m[1], m[2], m[3])
    local function Cell(parent, i, size, y, right)
        local c = L.COLS[i]
        local t = K.NewText(parent, size)
        t:SetPoint("TOPLEFT", parent, "TOPLEFT", c.x, y)
        t:SetWidth(c.w)
        t:SetJustifyH(right and "RIGHT" or "LEFT")
        t:SetWordWrap(false)
        return t
    end
    v.head = {}
    for i, h in ipairs(FG.HEAD_BEST) do
        local t = Cell(v, i, 11, L.Y_HEAD, i >= 3)
        t:SetText(h)
        t:SetTextColor(m[1], m[2], m[3])
        v.head[i] = t
    end
    v.rows = {}
    local s1, acc = C.surface1 or C.bgCard, C.accent
    for i = 1, L.ROWS do
        local r = CreateFrame("Frame", nil, v)
        r:SetSize(vw, L.ROW_H - 2)
        r:SetPoint("TOPLEFT", v, "TOPLEFT", 0, L.Y_ROWS - (i - 1) * L.ROW_H)
        r.bg = r:CreateTexture(nil, "BACKGROUND")
        r.bg:SetAllPoints(r)
        r.bg:SetColorTexture(s1[1], s1[2], s1[3], (i % 2 == 1) and 0.9 or 0.55)
        r.mark = r:CreateTexture(nil, "BORDER")
        r.mark:SetAllPoints(r)
        r.mark:SetColorTexture(acc[1], acc[2], acc[3], 0.18)
        r.mark:Hide()
        r.strip = r:CreateTexture(nil, "ARTWORK")
        r.strip:SetPoint("TOPLEFT") r.strip:SetPoint("BOTTOMLEFT")
        r.strip:SetWidth(3)
        r.strip:SetColorTexture(acc[1], acc[2], acc[3], 1)
        r.strip:Hide()
        -- Beliebtheit: Balken hinter der Zeile, so lang wie die Runden
        r.bar = r:CreateTexture(nil, "BORDER", nil, 1)
        r.bar:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
        r.bar:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
        r.bar:SetColorTexture(acc[1], acc[2], acc[3], 0.22)
        r.bar:Hide()
        r.cells = {}
        for c = 1, 4 do
            local t = Cell(r, c, 12, -7, c >= 3)
            t:SetTextColor(tb[1], tb[2], tb[3])
            r.cells[c] = t
        end
        -- Zweite Zeile unter dem Namen: Strecke und Flugdauer (1.1.14.2)
        r.sub = Cell(r, 2, 9, -16, false)
        r.sub:SetTextColor(m[1], m[2], m[3])
        r.sub:Hide()
        r:Hide()
        v.rows[i] = r
    end
    v.empty = K.NewText(v, 13)
    v.empty:SetPoint("TOP", v, "TOP", 0, L.Y_ROWS - 60)
    v.empty:SetWidth(vw - 40)
    v.empty:SetJustifyH("CENTER")
    v.empty:SetTextColor(m[1], m[2], m[3])
    v.back = Button(v, "Zurück", L.BACK_W, L.BACK_H, function() FG.BoardBack() end)
    v.back:SetPoint("BOTTOM", v, "BOTTOM", 0, 0)
end

function FG.PaintBoard()
    local v = views.board
    if not v then return end
    local st = FG.bstate
    for _, p in ipairs(v.games) do PaintPill(p, p.key == st.game, p._hot) end
    local rk = FG.CurrentRouteKey()
    PaintPill(v.scopeAll, st.scope == "all", v.scopeAll._hot)
    PaintPill(v.scopeRoute, st.scope == "route", v.scopeRoute._hot)
    PaintPill(v.scopePop, st.scope == "pop", v.scopePop._hot)
    local heads = st.scope == "pop" and FG.HEAD_POP or FG.HEAD_BEST
    for i, h in ipairs(v.head) do h:SetText(heads[i]) end
    if st.scope == "pop" then return FG.PaintPopular(v) end
    for _, p in ipairs(v.games) do p:SetAlpha(1) end
    local list, empty = {}, nil
    if st.scope == "route" then
        if rk then
            v.label:SetText(FG.RouteName(rk) or "")
            list = FG.Ranking(st.game, rk)
        else
            v.label:SetText("Strecke unbekannt")
            empty = "Für diesen Flug ist die Strecke nicht bekannt – sie steht fest, wenn du am Flugmeister ein Ziel wählst."
        end
    else
        v.label:SetText(FG.NameOf(st.game) .. " · beste Punkte aller Zeiten")
        list = FG.Ranking(st.game, nil)
    end
    if not empty and #list == 0 then
        empty = "Noch keine Ergebnisse aus der Gilde."
            .. (FG.Sharing() and "" or "\nTeilen ist aus (Welt & Karte → Flugspiele).")
    end
    local tb, acc = C.textBright, C.accentBright or C.accent
    for i, r in ipairs(v.rows) do
        local e = list[i]
        if e and not empty then
            r.cells[1]:SetText(tostring(i))
            r.cells[2]:SetText(WeintCodex.Truncate and WeintCodex.Truncate(e.name, 24) or e.name)
            r.cells[3]:SetText(tostring(e.score))
            r.cells[4]:SetText(DateText(e.t))
            r.bar:Hide()
            local extra = FG.EntryLine(e, st.scope == "route")
            r.sub:SetText(extra or "")
            r.sub:SetShown(extra ~= nil)
            r.cells[2]:ClearAllPoints()
            r.cells[2]:SetPoint("TOPLEFT", r, "TOPLEFT", FG.BL.COLS[2].x, extra and -3 or -7)
            local cc = (not e.own) and FG.ClassColor(e.name)
            if e.own then r.cells[2]:SetTextColor(acc[1], acc[2], acc[3])
            elseif cc then r.cells[2]:SetTextColor(cc.r, cc.g, cc.b)
            else r.cells[2]:SetTextColor(tb[1], tb[2], tb[3]) end
            r.mark:SetShown(e.own)
            r.strip:SetShown(e.own)
            r.own = e.own
            r:Show()
        else
            r.own = nil
            r:Hide()
        end
    end
    for _, h in ipairs(v.head) do h:SetShown(not empty) end
    v.empty:SetText(empty or "")
    v.empty:SetShown(empty ~= nil)
    v.list = list
end

-- Zweite Zeile eines Eintrags: "Orgrimmar → Ratchet · 2:10 min". Auf der
-- Ansicht "Dieser Flug" steht die Strecke schon oben - dann nur die Dauer.
-- Unbekanntes faellt weg; nichts bekannt: nil.
function FG.EntryLine(e, routeShown)
    local route = (not routeShown) and e.route and FG.RouteName(e.route) or nil
    local dur = e.secs and FG.Duration(e.secs) or nil
    if route and dur then return route .. " · " .. dur end
    if dur then return (routeShown and "geflogen " or "Flug ") .. dur end
    return route
end

-- Beliebtheit: Spiele nach gezaehlten Runden, Balken je Zeile.
function FG.PaintPopular(v)
    local list = FG.Popularity()
    local top = list[1] and list[1].rounds or 0
    for _, p in ipairs(v.games) do PaintPill(p, false, p._hot) p:SetAlpha(0.5) end
    v.label:SetText("Gespielte Runden mit Punkten – deine und die der Gilde, soweit gesehen")
    local empty = (top == 0) and ("Noch keine Runden gezählt. Ab jetzt zählt jede Runde mit Punkten – deine beim Landen, die der Gilde, wenn sie ihre Ergebnisse teilt."
        .. (FG.Sharing() and "" or "\nTeilen ist aus (Welt & Karte → Flugspiele).")) or nil
    local tb = C.textBright
    local vw = FG.W - 40
    for i, r in ipairs(v.rows) do
        local e = list[i]
        if e and not empty then
            r.cells[1]:SetText(tostring(i))
            r.cells[2]:ClearAllPoints()
            r.cells[2]:SetPoint("TOPLEFT", r, "TOPLEFT", FG.BL.COLS[2].x, e.mine > 0 and -3 or -7)
            r.cells[2]:SetText(e.name)
            r.cells[2]:SetTextColor(tb[1], tb[2], tb[3])
            r.cells[3]:SetText(tostring(e.rounds))
            r.cells[4]:SetText(e.players > 0 and tostring(e.players) or "–")
            r.sub:SetText(e.mine > 0 and ("davon du: " .. e.mine) or "")
            r.sub:SetShown(e.mine > 0)
            r.bar:SetWidth(math.max(1, vw * e.rounds / top))
            r.bar:SetShown(e.rounds > 0)
            r.mark:SetShown(i == 1 and e.rounds > 0)
            r.strip:SetShown(i == 1 and e.rounds > 0)
            r.own = nil
            r:Show()
        else
            r.own = nil
            r:Hide()
        end
    end
    for _, h in ipairs(v.head) do h:SetShown(not empty) end
    v.empty:SetText(empty or "")
    v.empty:SetShown(empty ~= nil)
    v.list = list
    v.popular = list
end

function FG.ShowBoard(from, game)
    Build()
    FG.SeedOwn()
    local st = FG.bstate
    st.from = from or "ask"
    if game and FG.CODE[game] then st.game = game end
    win.title:SetText("Flugspiele – Bestenliste")
    win.back:Hide()
    win.note:SetText("")
    Show("board")
    FG.PaintBoard()
    win:Show()
    return true
end

function FG.BoardBack()
    if FG.bstate.from == "result" and FG.lastResult then
        win.title:SetText("Flugspiele – Ergebnis")
        Show("result")
    else
        FG.Ask(true)
    end
end

--------------------------------------------------
-- Fenster, Frage, Ergebnis
--------------------------------------------------

-- Flugzeitleiste ueber dem Fenster (oder zurueck an ihren Platz).
function FG.DockTimer(on)
    local FT = WeintCodex.UIFlightTimer
    local tf = FT and FT.frame
    if not (tf and win) then return false end
    if on then
        if not FG.timerPts then
            local pts = {}
            for i = 1, (tf:GetNumPoints() or 0) do pts[i] = { tf:GetPoint(i) } end
            FG.timerPts, FG.timerStrata = pts, tf:GetFrameStrata()
        end
        tf:ClearAllPoints()
        tf:SetPoint("BOTTOM", win, "TOP", 0, 6)
        tf:SetFrameStrata("DIALOG")
        if tf.SetClampedToScreen then tf:SetClampedToScreen(true) end
    elseif FG.timerPts then
        tf:ClearAllPoints()
        for _, pt in ipairs(FG.timerPts) do tf:SetPoint(unpack(pt)) end
        tf:SetFrameStrata(FG.timerStrata or "MEDIUM")
        FG.timerPts, FG.timerStrata = nil, nil
    end
    return true
end

Build = function()
    if win then return win end
    win = CreateFrame("Frame", "WeintCodexFlightGames", UIParent)
    win:SetSize(FG.W, FG.WIN_H)
    win:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    win:SetFrameStrata("DIALOG")
    -- 6.80.6.0 (Wunsch): fest an seinem Platz - beim Spielen verschob ein
    -- Ziehen auf dem Brett das ganze Fenster.
    win:EnableMouse(true)
    win:SetClampedToScreen(true)
    -- 6.110.4.0 (Wunsch: "die Flugzeitleiste darf nicht vom Flugspielfenster
    -- ueberdeckt werden"): solange das Fenster offen ist, steht die Leiste
    -- (ui/flighttimer.lua) direkt darueber; beim Schliessen zurueck.
    win:HookScript("OnShow", function() FG.DockTimer(true) end)
    win:HookScript("OnHide", function() FG.DockTimer(false) end)
    local bg = win:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(win)
    local p = C.bgPanel
    bg:SetColorTexture(p[1], p[2], p[3], 0.97)
    local a = C.accent
    K.Border(win, 1, a[1], a[2], a[3], 0.6)
    win.title = K.NewText(win, 14)
    win.title:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -14)
    local t = C.textBright
    win.title:SetTextColor(t[1], t[2], t[3])
    -- 6.80.6.0 (Wunsch: Flugzeit erkennbar, nichts ueberlappt): zweite
    -- Kopfzeile nur fuer Flug und Punkte, eigene Plaetze, kein Teilen mit
    -- Hinweisen der Spiele (win.note unten).
    win.flight = K.NewText(win, 12)
    win.flight:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -42)
    win.flight:SetWidth(FG.W - 150)
    win.flight:SetJustifyH("LEFT")
    win.flight:SetWordWrap(false)
    local ac = C.accent
    win.flight:SetTextColor(ac[1], ac[2], ac[3])
    win.score = K.NewText(win, 13)
    win.score:SetPoint("TOPRIGHT", win, "TOPRIGHT", -16, -42)
    win.score:SetJustifyH("RIGHT")
    local line = win:CreateTexture(nil, "ARTWORK")
    line:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -60)
    line:SetPoint("TOPRIGHT", win, "TOPRIGHT", -16, -60)
    line:SetHeight(1)
    line:SetColorTexture(ac[1], ac[2], ac[3], 0.25)
    win.title:SetWidth(FG.W - 260)
    win.title:SetJustifyH("LEFT")
    win.title:SetWordWrap(false)
    win.close = Button(win, "×", 26, 22, function() FG.Close() end)
    win.close:SetPoint("TOPRIGHT", win, "TOPRIGHT", -12, -10)

    -- Frage
    local ask = View("ask")
    -- 6.79.1.0 (Beta-Test mit Bild: Erklaerungen liefen in die Knoepfe):
    -- je Spiel eine Karte - Bild, Name, Erklaerung, die ganze Karte klickbar.
    ask.text = K.NewText(ask, 16)
    ask.text:SetPoint("TOP", ask, "TOP", 0, -4)
    ask.text:SetText("Lust auf ein Spiel, bis du landest?")
    local tq = C.textBright
    ask.text:SetTextColor(tq[1], tq[2], tq[3])
    -- 1.1.11.0 (Wunsch: "2 Reihen a 3 Spiele, dann ist das kompakter"):
    -- drei Karten je Reihe - Bild oben, Name, eine kurze Zeile; die ganze
    -- Erklaerung im Tooltip.
    local COLS, GAP = FG.CARD_COLS, FG.CARD_GAP
    local CARD_W, CARD_H = (FG.BOARD - (COLS - 1) * GAP) / COLS, FG.CARD_H
    local m, tb, acc = C.textMuted, C.textBright, C.accent
    ask.cards = {}
    for i, g in ipairs(FG.GAMES) do
        local card = CreateFrame("Button", nil, ask)
        card:SetSize(CARD_W, CARD_H)
        card:SetPoint("TOPLEFT", ask, "TOP", -FG.BOARD / 2 + ((i - 1) % COLS) * (CARD_W + GAP),
            -36 - math.floor((i - 1) / COLS) * (CARD_H + GAP))
        card.key = g.key
        ask.cards[i] = card
        -- 1.1.14.0 ("sieht noch sehr amateurhaft aus"): Flaeche mit feinem
        -- Rand statt Streifen am Rand, das Bild auf einem Schein im Akzent,
        -- unten der eigene Bestwert; unter der Maus heller, Rand und Schein
        -- im Akzent, das Bild hebt sich.
        local bg = card:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(card)
        local s1 = C.surface2 or C.bgCard
        bg:SetColorTexture(s1[1], s1[2], s1[3], 1)
        card.bg = bg
        local bc = C.border
        card.edge = K.Border(card, 1, bc[1], bc[2], bc[3], 1)
        local wash = card:CreateTexture(nil, "BORDER")
        wash:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
        wash:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, 0)
        wash:SetHeight(CARD_H * 0.6)
        wash:SetTexture(K.BAR_TEXTURE)
        local okW = wash.SetGradient and _G.CreateColor and pcall(wash.SetGradient, wash, "VERTICAL",
            _G.CreateColor(acc[1], acc[2], acc[3], 0), _G.CreateColor(acc[1], acc[2], acc[3], 0.10))
        if not okW then wash:Hide() end
        card.wash = wash
        local pic = CreateFrame("Frame", nil, card)
        pic:SetSize(64, 64)
        pic:SetPoint("TOP", card, "TOP", 0, -18)
        card.pic = pic
        card.glow = K.Glow(pic, { color = { acc[1], acc[2], acc[3], 1 }, spread = 10, blend = "ADD" })
        card.glow.tex:SetAlpha(0.25)
        local pbg = pic:CreateTexture(nil, "BACKGROUND")
        pbg:SetAllPoints(pic)
        local s2 = C.surface2 or C.bgPanel
        pbg:SetColorTexture(s2[1], s2[2], s2[3], 1)
        if g.key == "jewels" then
            for j, mk in ipairs({ 7, 6, 4, 1 }) do
                local d = pic:CreateTexture(nil, "ARTWORK")
                d:SetTexture(K.MEDIA .. "diamond")
                d:SetSize(24, 24)
                d:SetPoint("TOPLEFT", pic, "TOPLEFT", 5 + ((j - 1) % 2) * 26, -5 - math.floor((j - 1) / 2) * 26)
                local c = GC["raidMark" .. mk]
                d:SetVertexColor(c[1], c[2], c[3], 1)
            end
        elseif g.key == "mahjong" then
            local face, side = GC.tileFace, GC.tileSide
            local sd = pic:CreateTexture(nil, "ARTWORK", nil, 1)
            sd:SetColorTexture(side[1], side[2], side[3], 1)
            sd:SetSize(36, 46) sd:SetPoint("CENTER", pic, "CENTER", 3, -3)
            local tf = pic:CreateTexture(nil, "ARTWORK", nil, 2)
            tf:SetColorTexture(face[1], face[2], face[3], 1)
            tf:SetSize(36, 46) tf:SetPoint("CENTER", pic, "CENTER", 0, 0)
            local n = K.NewText(pic, 22)
            n:SetPoint("CENTER", pic, "CENTER", 0, 2)
            n:SetText("8")
            local r = GC.raidMark7
            n:SetTextColor(r[1], r[2], r[3])
        elseif g.key == "pairs" then
            for j, icon in ipairs({ FG.P.ICONS[1], FG.P.ICONS[1] }) do
                local d = pic:CreateTexture(nil, "ARTWORK")
                d:SetTexture("Interface\\Icons\\" .. icon)
                d:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                d:SetSize(24, 24)
                d:SetPoint("CENTER", pic, "CENTER", (j == 1) and -13 or 13, 0)
            end
        elseif g.key == "runes" then
            for j = 1, 4 do
                local d = pic:CreateTexture(nil, "ARTWORK")
                local c = GC["raidMark" .. FG.R.COLORS[j]]
                d:SetColorTexture(c[1], c[2], c[3], 1)
                d:SetSize(22, 22)
                d:SetPoint("TOPLEFT", pic, "TOPLEFT", 6 + ((j - 1) % 2) * 26, -6 - math.floor((j - 1) / 2) * 26)
            end
        elseif g.key == "race" then
            local w8 = GC.raidMark8
            local lane = pic:CreateTexture(nil, "ARTWORK")
            lane:SetColorTexture(w8[1] * 0.75, w8[2] * 0.75, w8[3] * 0.75, 1)
            lane:SetSize(3, 14)
            lane:SetPoint("TOP", pic, "TOP", 0, -4)
            local lane2 = pic:CreateTexture(nil, "ARTWORK")
            lane2:SetColorTexture(w8[1] * 0.75, w8[2] * 0.75, w8[3] * 0.75, 1)
            lane2:SetSize(3, 14)
            lane2:SetPoint("BOTTOM", pic, "BOTTOM", 0, 4)
            -- Zwei Wagen von hinten, der eigene vorn (wie im Spiel).
            local c7 = GC.raidMark7
            local other = FG.A.Car(pic, c7)
            other:SetScale(0.28)
            other:SetPoint("BOTTOM", pic, "BOTTOM", 10 / 0.28, 30 / 0.28)
            other:SetFrameLevel(pic:GetFrameLevel() + 2)
            local car = FG.A.Car(pic, acc)
            car:SetScale(0.5)
            car:SetPoint("BOTTOM", pic, "BOTTOM", -6 / 0.5, 6 / 0.5)
            car:SetFrameLevel(pic:GetFrameLevel() + 4)
        else
            local h = pic:CreateTexture(nil, "ARTWORK")
            h:SetTexture(FG.HUHN)
            h:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            h:SetPoint("TOPLEFT", pic, "TOPLEFT", 4, -4)
            h:SetPoint("BOTTOMRIGHT", pic, "BOTTOMRIGHT", -4, 4)
        end
        local name = K.NewText(card, 14)
        name:SetPoint("TOP", pic, "BOTTOM", 0, -10)
        name:SetWidth(CARD_W - 8)
        name:SetJustifyH("CENTER")
        name:SetWordWrap(false)
        name:SetText(g.name)
        name:SetTextColor(tb[1], tb[2], tb[3])
        local short = K.NewText(card, 10)
        short:SetPoint("TOP", name, "BOTTOM", 0, -4)
        short:SetWidth(CARD_W - 12)
        short:SetJustifyH("CENTER")
        -- zwei Zeilen statt "Überholen und auswe…"
        short:SetWordWrap(true)
        if short.SetMaxLines then pcall(short.SetMaxLines, short, 2) end
        short:SetText(FG.SHORT[g.key] or "")
        short:SetTextColor(m[1], m[2], m[3])
        -- Bestwert: Trennlinie, darunter Wort und Zahl. Nie gespielt ist
        -- nicht 0 - dann steht das so da.
        local sep = card:CreateTexture(nil, "ARTWORK")
        sep:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 12, 36)
        sep:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -12, 36)
        sep:SetHeight(1)
        sep:SetColorTexture(bc[1], bc[2], bc[3], 1)
        local bl = K.NewText(card, 9)
        bl:SetPoint("BOTTOM", card, "BOTTOM", 0, 23)
        bl:SetText("BESTWERT")
        bl:SetTextColor(m[1], m[2], m[3])
        local bv = K.NewText(card, 13)
        bv:SetPoint("BOTTOM", card, "BOTTOM", 0, 7)
        card.name, card.short, card.bestLabel, card.best = name, short, bl, bv
        card.rise = Rise(card, 0.05 * (i - 1))
        card:SetScript("OnClick", function() FG.Play(g.key) end)
        card:SetScript("OnEnter", function(self)
            FG.CardHot(self, true)
            local tip = _G.GameTooltip
            if not tip then return end
            tip:SetOwner(self, "ANCHOR_RIGHT")
            tip:SetText(g.name, tb[1], tb[2], tb[3])
            tip:AddLine(g.hint, m[1], m[2], m[3], true)
            tip:Show()
        end)
        card:SetScript("OnLeave", function(self)
            FG.CardHot(self, false)
            if _G.GameTooltip then _G.GameTooltip:Hide() end
        end)
    end
    -- 1.1.14.0: eine Fusszeile statt drei Knoepfen im Leeren - links leise
    -- "Nicht mehr fragen", rechts Bestenliste und "Nein danke".
    local foot = ask:CreateTexture(nil, "ARTWORK")
    foot:SetPoint("BOTTOMLEFT", ask, "BOTTOMLEFT", 0, FG.FOOT_Y)
    foot:SetPoint("BOTTOMRIGHT", ask, "BOTTOMRIGHT", 0, FG.FOOT_Y)
    foot:SetHeight(1)
    foot:SetColorTexture(acc[1], acc[2], acc[3], 0.25)
    local no = Button(ask, "Nein danke", 112, 28, function() FG.Close() end)
    no:SetPoint("BOTTOMRIGHT", ask, "BOTTOMRIGHT", 0, 0)
    ask.no = no
    local never = Button(ask, "Nicht mehr fragen", 130, 28, function()
        K.Set(KEY, "flightGamesAsk", false)
        FG.Close()
        print(WeintCodex.ColorText("accent", "[WeintCodex]") .. " Keine Frage mehr beim Fliegen. Spielen geht weiter mit /wcui spiele; wieder fragen: Welt & Karte → Flugspiele.")
    end)
    never:SetPoint("BOTTOMLEFT", ask, "BOTTOMLEFT", 0, 0)
    -- leise: ohne Flaeche und Rand, nur Text
    never.bg:Hide()
    never.edge:SetShown(false)
    never.edge = nil
    never.text:SetTextColor(m[1], m[2], m[3])
    never:HookScript("OnEnter", function(self) self.text:SetTextColor(tb[1], tb[2], tb[3]) end)
    never:HookScript("OnLeave", function(self) self.text:SetTextColor(m[1], m[2], m[3]) end)
    ask.never = never
    ask.board = Button(ask, "Bestenliste der Gilde", 170, 28, function() FG.ShowBoard("ask") end)
    ask.board:SetPoint("RIGHT", no, "LEFT", -8, 0)

    -- Ergebnis
    local res = View("result")
    res.text = K.NewText(res, 14)
    res.text:SetPoint("TOP", res, "TOP", 0, -30)
    res.text:SetWidth(FG.W - 60)
    res.text:SetSpacing(6)
    res.guild = Button(res, "Der Gilde zeigen", 180, 30, function() FG.ToGuild() end)
    res.guild:SetPoint("BOTTOM", res, "BOTTOM", -100, 20)
    res.ok = Button(res, "Schließen", 140, 30, function() FG.Close() end)
    res.ok:SetPoint("BOTTOM", res, "BOTTOM", 100, 20)
    -- 6.89.0.0: eigene Zeile ueber den beiden Knoepfen.
    res.board = Button(res, "Bestenliste", 160, 28, function()
        local first = FG.lastResult and FG.lastResult[1]
        FG.ShowBoard("result", first and first.key)
    end)
    res.board:SetPoint("BOTTOM", res, "BOTTOM", 0, 60)

    BuildJewels()
    BuildMahjong()
    BuildHunt()
    BuildPairs()
    BuildRunes()
    BuildRace()
    BuildBoardView()
    win.note = K.NewText(win, 11)
    win.note:SetPoint("BOTTOM", win, "BOTTOM", 0, 14)
    -- 1.1.15.0: feste Breite, damit lange Tipps umbrechen statt ueber den
    -- Fensterrand zu laufen.
    win.note:SetWidth(FG.W - 32)
    if win.note.SetWordWrap then win.note:SetWordWrap(true) end

    -- 6.79.0.0 (Wunsch: "Ton muten"): Knopf unten links, gleicher Schalter
    -- wie in den Einstellungen (Komfort -> Flugspiele -> Toene).
    win.mute = Button(win, "", 72, 22, function()
        K.Set(KEY, "flightGamesSound", K.Get(KEY, "flightGamesSound") == false)
        FG.PaintMute()
    end)
    win.mute:SetPoint("TOPRIGHT", win, "TOPRIGHT", -44, -10)
    -- Zurueck zur Auswahl waehrend des Spiels.
    win.back = Button(win, "Anderes Spiel", 120, 22, function() FG.Ask(true) end)
    win.back:SetSize(108, 22)
    win.back:SetPoint("TOPRIGHT", win, "TOPRIGHT", -122, -10)
    local acc = 1
    win:SetScript("OnUpdate", function(_, el)
        acc = acc + el
        if acc < 1 then return end
        acc = 0
        FG.PaintFlight()
    end)
    win:Hide()
    table.insert(_G.UISpecialFrames or {}, "WeintCodexFlightGames")
    FG.win = win
    return win
end

-- Kopfzeile: "Flug nach Eisenschmiede · 1:23 min" (live, einmal je Sekunde).
function FG.FlightLine(now)
    local f = FG.flight
    if not (f and f.on) then return "" end
    local secs = (type(now) == "number" and type(f.start) == "number") and (now - f.start) or nil
    local d = FG.Duration(secs)
    local where = f.to and ("Flug nach " .. f.to) or "Im Flug"
    return d and (where .. " · " .. d) or where
end
function FG.PaintFlight()
    if not (win and win.flight) then return end
    win.flight:SetText(FG.FlightLine(_G.GetTime and K.Plain(_G.GetTime()) or nil))
end

function FG.PaintMute()
    if win and win.mute then
        win.mute.text:SetText(K.Get(KEY, "flightGamesSound") == false and "Ton: aus" or "Ton: an")
    end
end

function FG.Ask(force)
    Build()
    FG.PaintCards()
    local wasShown = views.ask:IsShown() and win:IsShown()
    win.title:SetText("Flugspiele")
    FG.PaintFlight()
    win.back:Hide()
    win.note:SetText("")
    FG.PaintMute()
    Show("ask")
    win:Show()
    if not wasShown then
        for _, card in ipairs(views.ask.cards) do
            if card.rise then card.rise:Stop() card.rise:Play() end
        end
    end
    return true
end

-- Bestwert je Karte: Zahl in Gold, oder ehrlich "noch nicht gespielt".
function FG.PaintCards()
    local best = FG.Best()
    local gb, m = C.goldBright or C.gold, C.textMuted
    for _, card in ipairs(views.ask.cards) do
        local v = best and best[card.key]
        local txt = FG.Points(v)
        -- "noch nicht gespielt" passt in 13 nicht auf eine Karte (~127 px)
        K.SetFont(card.best, txt and 13 or 11)
        if txt then
            card.best:SetText(txt)
            card.best:SetTextColor(gb[1], gb[2], gb[3])
            card.bestLabel:Show()
        else
            card.best:SetText("noch nicht gespielt")
            card.best:SetTextColor(m[1], m[2], m[3])
            card.bestLabel:Hide()
        end
    end
end

-- Karte unter der Maus: heller, Rand und Schein im Akzent, Bild hebt sich.
function FG.CardHot(card, on)
    local c = on and (C.surface3 or C.surface2) or (C.surface2 or C.bgCard)
    card.bg:SetColorTexture(c[1], c[2], c[3], 1)
    FG.EdgeHot(card.edge, on)
    if card.glow and card.glow.tex then card.glow.tex:SetAlpha(on and 0.7 or 0.25) end
    card.pic:ClearAllPoints()
    card.pic:SetPoint("TOP", card, "TOP", 0, on and -15 or -18)
end

function FG.Play(key)
    Build()
    local f = FG.flight
    f.game, f.points = key, 0
    win.title:SetText(FG.NameOf(key))
    FG.PaintFlight()
    win.score:SetText("0 Punkte")
    win.back:Show()
    win.note:SetText("")
    Show(key)
    if key == "jewels" then J.Start() elseif key == "mahjong" then M.Start()
    elseif key == "pairs" then FG.P.Start() elseif key == "runes" then FG.R.Start()
    elseif key == "race" then FG.A.Start() else H.Start() end
    win:Show()
end

function FG.Close()
    if win then win:Hide() end
    if FG.flight.game and not FG.flight.on then FG.Record() end
end

-- Bestwerte eintragen. Liefert die Liste fuer das Ergebnis.
function FG.Record()
    -- 1.1.15.0: uebrige Sondersteine der Juwelen zaehlen beim Landen.
    J.lastBonus = nil
    if FG.flight.game == "jewels" then pcall(J.Leftover) end
    local best = FG.Best(true)
    local out = {}
    for _, g in ipairs(FG.GAMES) do
        local s = FG.flight.scores[g.key]
        if s and s > 0 then
            local rec = best and (best[g.key] or 0) < s
            if rec then best[g.key] = s end
            out[#out + 1] = { key = g.key, name = g.name, score = s, record = rec, best = best and best[g.key],
                bonus = (g.key == "jewels") and J.lastBonus or nil }
            pcall(FG.Submit, g.key, s, FG.flight.fromID, FG.flight.toID, FG.flight.secs)
        end
    end
    FG.flight.scores, FG.flight.game, FG.flight.points = {}, nil, 0
    return out
end

function FG.Result(list)
    Build()
    FG.lastResult = list
    local lines = {}
    for _, r in ipairs(list) do
        lines[#lines + 1] = r.name .. ": " .. r.score .. " Punkte" .. (r.bonus and (" (Schlussbonus +" .. r.bonus .. ")") or "") .. (r.record and "  – neuer Bestwert!" or ("  (Bestwert " .. tostring(r.best) .. ")"))
        local rank = FG.RankLine(r.key)
        if rank then lines[#lines + 1] = rank end
    end
    local f = FG.flight
    local route = FG.Route()
    views.result.text:SetText("Gelandet" .. (f.to and (" in " .. f.to) or "") .. "!"
        .. (route and ("\n" .. route) or "") .. "\n\n" .. table.concat(lines, "\n"))
    local guild = _G.IsInGuild and K.Bool(_G.IsInGuild(), false)
    views.result.guild:SetShown(guild and true or false)
    win.title:SetText("Flugspiele – Ergebnis")
    win.back:Hide()
    win.score:SetText("")
    Show("result")
    win:Show()
end

-- "Platz 2 in der Gilde (alle Zeiten) · Platz 1 auf dieser Strecke" -
-- nur, was bekannt ist; allein ohne andere Eintraege nichts.
function FG.RankLine(game)
    local a = FG.RankOf(game, nil)
    local rk = FG.CurrentRouteKey()
    local b = rk and FG.RankOf(game, rk)
    local nA, nB = #FG.Ranking(game, nil), rk and #FG.Ranking(game, rk) or 0
    local parts = {}
    if a and nA > 1 then parts[#parts + 1] = "Platz " .. a .. " in der Gilde (alle Zeiten)" end
    if b and nB > 1 then parts[#parts + 1] = "Platz " .. b .. " auf dieser Strecke" end
    if #parts == 0 then return nil end
    return "   " .. table.concat(parts, " · ")
end

-- Eine Zeile in die Chatzeile - Enter schickt sie, der Spieler entscheidet.
-- "Flug Sturmwind nach Eisenschmiede, 2:31 min" - was bekannt ist.
function FG.Route()
    local f = FG.flight
    local out
    if f.from and f.to and f.from ~= f.to then out = "Flug " .. f.from .. " nach " .. f.to
    elseif f.to then out = "Flug nach " .. f.to end
    local d = FG.Duration(f.secs)
    if d then out = (out or "Flug") .. ", " .. d end
    return out
end

function FG.GuildLine(list)
    local parts = {}
    for _, r in ipairs(list or {}) do
        parts[#parts + 1] = r.score .. " Punkte in " .. r.name .. (r.record and " (neuer Bestwert)" or "")
    end
    if #parts == 0 then return nil end
    local route = FG.Route()
    return "/g " .. (route and (route .. " – ") or "") .. "Flugspiele: " .. table.concat(parts, ", ") .. "!"
end

function FG.ToGuild()
    local line = FG.GuildLine(FG.lastResult)
    if not line then return false end
    local open = (_G.ChatFrameUtil and _G.ChatFrameUtil.OpenChat) or _G.ChatFrame_OpenChat
    if open then pcall(open, line) end
    FG.Close()
    return true
end

--------------------------------------------------
-- Abflug und Landung
--------------------------------------------------

local function OnTaxi() return _G.UnitOnTaxi and K.Bool(_G.UnitOnTaxi("player"), false) or false end

-- 6.78.2.0 (Wunsch: "im Gildenpost von wo nach wo, Flugzeit, Punkte"):
-- Start und Ziel aus der Flugkarte, wenn der Spieler dort klickt
-- (TakeTaxiNode, nur mitgelesen), sonst der Ort beim Abheben und Landen.
local function Place(name)
    name = K.Plain(name)
    if type(name) ~= "string" or name == "" then return nil end
    return (name:gsub(",.*$", ""))
end
FG.Place = Place

local function HereName()
    local f = _G.GetMinimapZoneText or _G.GetSubZoneText
    local n = f and Place(f())
    if not n and _G.GetZoneText then n = Place(_G.GetZoneText()) end
    return n
end

function FG.NoteTaxi(index)
    local from, to
    if _G.TaxiNodeName then to = Place(select(2, pcall(_G.TaxiNodeName, index))) end
    if _G.NumTaxiNodes and _G.TaxiNodeGetType and _G.TaxiNodeName then
        local ok, n = pcall(_G.NumTaxiNodes)
        for i = 1, (ok and K.Plain(n) or 0) do
            if K.Plain(_G.TaxiNodeGetType(i)) == "CURRENT" then from = Place(_G.TaxiNodeName(i)) break end
        end
    end
    local okI, fromID, toID = pcall(FG.TaxiIDs, index)
    if not okI then fromID, toID = nil, nil end
    FG.pending = { from = from, to = to, fromID = fromID, toID = toID, at = _G.GetTime and K.Plain(_G.GetTime()) or 0 }
end
if type(_G.TakeTaxiNode) == "function" and _G.hooksecurefunc then
    pcall(_G.hooksecurefunc, "TakeTaxiNode", function(i) pcall(FG.NoteTaxi, i) end)
end

-- 6.89.0.0: Knotennummern der Flugkarte (fuer die Bestenliste je Strecke);
-- Namen der Knoten merkt sich die Bestenliste. Ohne Antwort nil.
function FG.TaxiIDs(index)
    local TM = _G.C_TaxiMap
    if not (TM and TM.GetAllTaxiNodes and _G.GetTaxiMapID) then return nil end
    local okM, mid = pcall(_G.GetTaxiMapID)
    mid = okM and K.Plain(mid)
    if type(mid) ~= "number" then return nil end
    local ok, nodes = pcall(TM.GetAllTaxiNodes, mid)
    if not ok or type(nodes) ~= "table" then return nil end
    local from, to
    for _, n in ipairs(nodes) do
        local id, slot, st = K.Plain(n.nodeID), K.Plain(n.slotIndex), K.Plain(n.state)
        if type(id) == "number" and id >= 1 and id <= FG.NODE_MAX then
            FG.NoteNode(id, Place(n.name))
            if slot == index then to = id end
            if st == 0 then from = id end   -- Enum.FlightPathState.Current
        end
    end
    return from, to
end

-- "2:31 min" bzw. "45 s".
function FG.Duration(sec)
    if type(sec) ~= "number" or sec < 0 then return nil end
    sec = math.floor(sec + 0.5)
    if sec < 60 then return sec .. " s" end
    return string.format("%d:%02d min", math.floor(sec / 60), sec % 60)
end

function FG.Takeoff()
    if FG.flight.on or not OnTaxi() then return false end
    local f = FG.flight
    f.on, f.scores, f.game, f.points = true, {}, nil, 0
    local now = _G.GetTime and K.Plain(_G.GetTime()) or 0
    local pend = FG.pending
    local fresh = pend and type(now) == "number" and now - (pend.at or 0) < 30
    f.from = (fresh and pend.from) or HereName()
    f.to = fresh and pend.to or nil
    f.fromID, f.toID = fresh and pend.fromID or nil, fresh and pend.toID or nil
    FG.lastRouteKey = FG.RouteKey(f.fromID, f.toID)
    f.start = now
    FG.pending = nil
    if not FG.Active() or K.Get(KEY, "flightGamesAsk") == false then return false end
    return FG.Ask()
end

function FG.Landing()
    if not FG.flight.on or OnTaxi() then return false end
    local f = FG.flight
    f.on = false
    f.to = f.to or HereName()
    local now = _G.GetTime and K.Plain(_G.GetTime()) or nil
    f.secs = (type(now) == "number" and type(f.start) == "number") and (now - f.start) or nil
    local played = FG.flight.game ~= nil or _G.next(FG.flight.scores) ~= nil
    if not played then
        if win then win:Hide() end
        return false
    end
    local list = FG.Record()
    f.fromID, f.toID = nil, nil   -- spaeter Gespieltes (/wcui spiele) zaehlt nicht fuer diese Strecke
    if #list == 0 then
        if win then win:Hide() end
        return false
    end
    FG.Result(list)
    return true
end

local ev = CreateFrame("Frame")
FG.events = ev
for _, e in ipairs({ "PLAYER_CONTROL_LOST", "PLAYER_CONTROL_GAINED", "PLAYER_ENTERING_WORLD", "CHAT_MSG_ADDON", "GUILD_ROSTER_UPDATE" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", WeintCodex.Measured("Flugspiele", function(_, event, a, b, c, d)
    if event == "CHAT_MSG_ADDON" then
        if a == FG.PREFIX then pcall(FG.OnAddonMessage, a, b, c, d) end
        return
    elseif event == "GUILD_ROSTER_UPDATE" then
        pcall(FG.ScanRoster)
        return
    end
    local later = _G.C_Timer and _G.C_Timer.After
    if event == "PLAYER_ENTERING_WORLD" and not FG.requestTimer then
        FG.requestTimer = true
        local cc = _G.C_ChatInfo
        if cc and cc.RegisterAddonMessagePrefix then pcall(cc.RegisterAddonMessagePrefix, FG.PREFIX) end
        if later then later(40, function() pcall(FG.Request) end) end
        if _G.C_Timer and _G.C_Timer.NewTicker then
            _G.C_Timer.NewTicker(FG.REQUEST_EVERY, function() pcall(FG.Request) end)
        end
    end
    if event == "PLAYER_CONTROL_LOST" then
        if later then later(1, function() pcall(FG.Takeoff) end) else pcall(FG.Takeoff) end
    else
        if later then later(0.5, function() pcall(FG.Landing) end) else pcall(FG.Landing) end
    end
end))

--------------------------------------------------
-- Seite im Komfort
--------------------------------------------------

local function BuildPage(B)
    B:Section("Flugspiele", "Während du mit dem Greifen, Hippogryphen oder Windreiter fliegst: ein kleines Spiel. Am Ende des Fluges stehen deine Punkte und dein Bestwert da – auf Wunsch als Zeile für den Gildenchat.")
    B:Row({ type = "toggle", label = "Flugspiele", key = "flightGames",
            description = "Aus: kein Fenster, keine Frage. /wcui spiele öffnet die Auswahl jederzeit." },
          { type = "toggle", label = "Beim Abflug fragen", key = "flightGamesAsk",
            disabled = function() return K.Get(KEY, "flightGames") == false end,
            description = "Beim Abheben fragt ein kleines Fenster, ob du spielen willst. Aus: nur über /wcui spiele." })
    B:Row({ type = "button", label = "Ausprobieren", text = "Spiele jetzt öffnen", onClick = function() FG.Ask(true) end },
          { type = "toggle", label = "Töne", key = "flightGamesSound",
            disabled = function() return K.Get(KEY, "flightGames") == false end,
            description = "Gackern, Piepen und Bumm in der Hühnerjagd." })
    B:Row({ type = "toggle", label = "Bestenliste mit der Gilde teilen", key = "flightGamesShare",
            disabled = function() return K.Get(KEY, "flightGames") == false end,
            description = "Schickt nach jedem Spiel nur Spiel, Punkte, Flugstrecke und Flugdauer an die Gilde und empfängt deren Bestwerte. Aus: die Bestenliste zeigt nur dich." })
    B:Note("„Der Gilde zeigen“ schreibt die Zeile nur in die Chatzeile – erst Enter schickt sie ab.")
end
FG.BuildPage = BuildPage

local mod = K.Module(KEY)
if mod then
    if mod.defaults.flightGames == nil then mod.defaults.flightGames = true end
    if mod.defaults.flightGamesAsk == nil then mod.defaults.flightGamesAsk = true end
    if mod.defaults.flightGamesSound == nil then mod.defaults.flightGamesSound = true end
    if mod.defaults.flightGamesShare == nil then mod.defaults.flightGamesShare = true end
    mod.pages[#mod.pages + 1] = { key = "flugspiele", label = "Flugspiele", build = BuildPage }
    -- 6.103.0.0: Rang 24 statt 33 - Thema Welt & Karte, nicht Handel.
    if type(mod.pageOrder) == "table" then mod.pageOrder.flugspiele = 24 end
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/flightgames.lua", function() return { pop = pop, bqueue = bqueue } end)
