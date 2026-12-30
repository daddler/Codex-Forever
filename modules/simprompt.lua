--------------------------------------------------
-- WeintCodex :: Hinweis „Neuer Sim empfohlen“ (1.1.24.0)
--------------------------------------------------
-- Wunsch des Besitzers (Dezember 2026): „Ein Fenster bei Codex, wenn man
-- lange nicht mehr gesimmt hat oder Items gewechselt hat. Codex bereitet
-- alles für einen Sim vor, mit einem Knopfdruck, damit man in der
-- Companion weitermachen kann.“
--
-- Was das Fenster tut: es nennt die Gruende fuer einen neuen Sim und hat
-- einen Knopf „Bereitlegen & neu laden“. Der legt die Anfrage an
-- (SE.Prepare, mit `asked` = jetzt) und laedt neu - erst dann steht sie in
-- der Datei, denn WoW schreibt SavedVariables nur beim Neuladen oder
-- Abmelden. Neu geladen wird ueber den sicheren Makroknopf
-- (WeintCodex.AttachReload); ReloadUI() aus Addon-Code ist auf Forever
-- gesperrt. Die Companion bemerkt die Anfrage von selbst (ab 1.6.0).
--
-- Bewusst NICHT „lange nicht gesimmt“: ein alter Sim mit derselben
-- Ausruestung und denselben Talenten ist nicht falsch, nur alt. Gruende
-- sind nur, was das Ergebnis wirklich aendert (SP.Reasons).
--
-- Teile (1.1.29.0): drei neue sofort, eines oder zwei, sobald sie eine halbe
-- Stunde getragen wurden (SR.GearDue).
--
-- Fuer die Companion (1.1.29.0, ab Companion 1.7.0): SavedData.sim[…].due =
-- { at, why, slots } steht, solange ein Sim faellig ist (SP.UpdateDue) - so
-- erfaehrt sie es auch ohne den Knopf.
--
-- Wann es erscheint: hoechstens einmal am Tag je Ergebnis (SR.MayTell), nie
-- im Kampf, nie in einem Bosskampf, nie tot. „Später“ = heute nicht mehr; „Nicht
-- mehr anzeigen“ = je Charakter aus (SavedData.sim[…].prompt = false),
-- dann bleibt die alte Chatzeile (SR.Remind). Wieder an: Einstellungen →
-- Zugriff & Daten oder /wc sim hinweis an. Von Hand: /wc sim bereit.
--------------------------------------------------

WeintCodex.SimPrompt = {}
local SP = WeintCodex.SimPrompt
local SE = WeintCodex.SimExport
local SR = WeintCodex.SimResults
local C = WeintCodex.Colors

SP.WIDTH = 440

local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if not ok then return nil end
    return a, b
end
local function Now() return (_G.time and _G.time()) or 0 end

-- An, solange der Spieler es nicht abgeschaltet hat (je Charakter).
function SP.Enabled()
    local m = SE and SE.Memory and SE.Memory(false)
    return not (m and m.prompt == false)
end

function SP.SetEnabled(on)
    local m = SE and SE.Memory and SE.Memory(true)
    if not m then return false end
    -- (nicht `x and false or nil` - das ergibt nie false)
    if on == false then m.prompt = false else m.prompt = nil end
    return true
end

--------------------------------------------------
-- Gruende
--------------------------------------------------

-- Liste von Saetzen - leer, wenn kein neuer Sim noetig ist oder keiner
-- moeglich ist (aus, unter 60, Companion kann nicht rechnen). Dazu
-- dieselben Gruende als Schluessel ("first", "gear", "talents", "hunter",
-- "wowsims") und SR.Staleness.
function SP.Reasons()
    local out, why = {}, {}
    if not (SE and SR) or SE.Enabled() ~= true then return out, why, {} end
    local lvl = SE.Level()
    if type(lvl) ~= "number" or lvl < SE.LEVEL then return out, why, {} end
    if not SE.CompanionCanSim() then return out, why, {} end

    local r = SR.Result()
    if not r then
        out[#out + 1] = "Für diesen Charakter gibt es noch keinen Sim."
        why[1] = "first"
        return out, why, {}
    end
    local s = SR.Staleness(r) or {}
    -- Ein gerade erst angelegtes Teil allein ist noch kein Grund - mit
    -- einem anderen Grund zusammen aber erwaehnenswert (unten).
    local gear = SR.GearDue(s)
    if gear then
        out[#out + 1] = "Seit deinem letzten Sim hast du " .. SR.SlotText(s, 6) .. "."
        why[#why + 1] = "gear"
    end
    if s.talents then
        why[#why + 1] = "talents"
        -- 1.1.24.0: mit Profilen heisst das, keines passt zur Skillung.
        local others = SR.OtherProfiles and SR.OtherProfiles(r) or {}
        if #others > 0 then
            local names = { r.profile or "?" }
            for _, n in ipairs(others) do names[#names + 1] = n end
            out[#out + 1] = "Für deine jetzige Skillung gibt es noch kein Sim-Profil (gerechnet: "
                .. table.concat(names, ", ") .. ")."
        else
            out[#out + 1] = "Deine Talente haben sich geändert."
        end
    end
    if s.hunter then why[#why + 1] = "hunter" end
    if s.hunter == "changed" then
        out[#out + 1] = "Dein Tier, deine Munition oder dein Köcher haben sich geändert."
    elseif s.hunter == "unknown" then
        out[#out + 1] = "Zu deinem letzten Sim ist nicht gemerkt, mit welchem Tier, welcher Munition"
            .. " und welchem Köcher er gerechnet hat."
    end
    local f = SR.File()
    if f and type(f.wowsims) == "string" and type(r.wowsims) == "string" and f.wowsims ~= r.wowsims then
        why[#why + 1] = "wowsims"
        out[#out + 1] = "Die Companion rechnet inzwischen mit einer neueren Fassung von wowsims ("
            .. f.wowsims .. ", dein Sim: " .. r.wowsims .. ")."
    end
    if #out > 0 and (s.slots or 0) > 0 and not gear then
        out[#out + 1] = "Außerdem " .. SR.SlotText(s, 6) .. "."
    end
    return out, why, s
end

-- Haelt SavedData.sim[…].due auf dem Stand: { at = seit wann, why =
-- { Schluessel }, slots = { Plaetze } } oder nil. `at` bleibt stehen,
-- solange die Gruende dieselben sind - daran erkennt die Companion, was sie
-- schon gemeldet hat.
function SP.UpdateDue()
    local m = SE and SE.Memory and SE.Memory(false)
    if not m then return nil end
    local reasons, why, s = SP.Reasons()
    if #reasons == 0 then
        m.due = nil
        return nil
    end
    local r = SR.Result()
    local of = table.concat(why, "+") .. "@" .. tostring(r and r.fingerprint or "-") .. "@" .. tostring(r and r.at or 0)
    local slots = {}
    for _, c in ipairs(s.list or {}) do slots[#slots + 1] = c.key end
    local old = type(m.due) == "table" and m.due or nil
    m.due = { at = (old and old.of == of and tonumber(old.at)) or Now(), of = of, why = why, slots = slots }
    return m.due
end

--------------------------------------------------
-- Bereitlegen
--------------------------------------------------

SP.OFF_TEXT = "Für diesen Charakter ist der Sim noch aus. „Bereitlegen“ schaltet ihn ein: Codex merkt sich dann"
    .. " Ausrüstung, Talente und Taschen für die Companion. Die Daten bleiben auf deinem Rechner."

function SP.AtLevel()
    local lvl = SE and SE.Level()
    return type(lvl) == "number" and lvl >= SE.LEVEL
end

-- Legt die Anfrage jetzt an und merkt, dass der Spieler gefragt hat
-- (`asked`, bleibt bis zur naechsten Anfrage von Hand - auch durch das
-- Schreiben beim Abmelden). Gibt zurueck, ob etwas bereitliegt.
function SP.Prepare()
    if not SE then return false, "client" end
    -- 1.1.49.0: wer selbst auf „Bereitlegen“ drueckt, schaltet damit ein
    -- (das Fenster sagt es vorher, SP.OFF_TEXT).
    if SE.Enabled() ~= true and SP.AtLevel() then SE.SetEnabled(true) end
    local m = SE.Memory(true)
    if m and SE.Enabled() == true then m.asked = Now() end
    return SE.Capture("knopf")
end

--------------------------------------------------
-- Fenster
--------------------------------------------------

local frame, title, body, prepare, later, never
SP._reset = function() if SR then SR._resetRemind() end end   -- nur fuer den Ladetest

local function NewText(parent, size, fontKey, color)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(WeintCodex.Fonts[fontKey or "sans"], size, "")
    local c = C[color or "textNormal"]
    fs:SetTextColor(c[1], c[2], c[3])
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    return fs
end

local function Ensure()
    if frame then return frame end
    frame = CreateFrame("Frame", "WeintCodexSimPrompt", UIParent)
    frame:SetSize(SP.WIDTH, 220)
    frame:SetPoint("TOP", UIParent, "TOP", 0, -160)
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetClampedToScreen(true)
    WeintCodex.SetSolidBg(frame, C.surface2[1], C.surface2[2], C.surface2[3], 0.97)
    WeintCodex.DrawBorder(frame, C.borderStrong[1], C.borderStrong[2], C.borderStrong[3], 1.0, 1)
    if type(_G.UISpecialFrames) == "table" then tinsert(_G.UISpecialFrames, "WeintCodexSimPrompt") end
    frame:Hide()

    local edge = frame:CreateTexture(nil, "ARTWORK")
    edge:SetHeight(1)
    edge:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, 0)
    edge:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -8, 0)
    edge:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.5)

    title = NewText(frame, 16, "sansBold", "textBright")
    title:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -16)

    -- 1.1.40.0: die Anleitung (modules/simguide.lua) genau dort, wo die Frage entsteht.
    local how = WeintCodex.CreateButton(frame, {
        text = "Anleitung", width = 84, height = 24, kind = "ghost", size = 11,
        onClick = function()
            local SG = WeintCodex.SimGuide
            if SG then frame:Hide() SG.Open("bereitlegen") end
        end,
    })
    how:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -10, -12)
    frame.how = how

    body = NewText(frame, 12, "sans", "textNormal")
    body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -10)
    body:SetWidth(SP.WIDTH - 36)
    body:SetWordWrap(true)

    prepare = WeintCodex.CreateButton(frame, {
        text = "Bereitlegen & neu laden", width = 200, height = 30, kind = "primary",
    })
    prepare:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 18, 16)
    -- Neuladen nur ueber den sicheren Makroknopf; vorher die Anfrage.
    WeintCodex.AttachReload(prepare, function()
        SP.Prepare()
        frame:Hide()
    end)

    later = WeintCodex.CreateButton(frame, {
        text = "Später", width = 90, height = 30, kind = "secondary",
        onClick = function() frame:Hide() end,
    })
    later:SetPoint("LEFT", prepare, "RIGHT", 8, 0)

    never = WeintCodex.CreateButton(frame, {
        text = "Nicht mehr anzeigen", width = 120, height = 30, kind = "ghost", size = 11,
        onClick = function()
            SP.SetEnabled(false)
            frame:Hide()
            print(WeintCodex.AC .. "[WeintCodex]|r Hinweis auf neue Sims aus. Wieder an: /wc sim hinweis an"
                .. " oder Einstellungen → Zugriff & Daten.")
        end,
    })
    never:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -18, 16)
    return frame
end

-- Text und Hoehe fuer die Gruende; ohne Gruende (von Hand geoeffnet)
-- sagt das Fenster, dass keiner noetig ist.
function SP.Fill(reasons)
    Ensure()
    if #reasons > 0 then
        title:SetText("Neuer Sim empfohlen")
    else
        title:SetText("Sim bereitlegen")
    end
    local lines = {}
    for _, r in ipairs(reasons) do lines[#lines + 1] = "•  " .. r end
    if SE.Enabled() ~= true then
        lines[#lines + 1] = SP.OFF_TEXT
    elseif #reasons == 0 then
        lines[#lines + 1] = "Dein letzter Sim passt noch zu Ausrüstung und Talenten. Bereitlegen kannst du trotzdem."
    end
    lines[#lines + 1] = ""
    lines[#lines + 1] = WeintCodex.ColorText("textMuted",
        "„Bereitlegen“ schreibt Ausrüstung, Talente und Taschen für die Companion"
        .. " und lädt dafür die Oberfläche neu. Danach rechnest du in der Companion unter „Sim“.")
    body:SetText(table.concat(lines, "\n"))
    local h = (body.GetStringHeight and body:GetStringHeight()) or 0
    if type(h) ~= "number" or h <= 0 then
        -- Ohne Messung (kopflos): grob je Zeile - nur fuer die Hoehe.
        h = (#lines + 2) * 15
    end
    frame:SetHeight(16 + 20 + 10 + h + 16 + 30 + 18)
    return lines
end

-- 1.1.49.0 (Wunsch: "einen Button in Codex, wo ich aktiv einen Sim bereit
-- legen kann"): der feste Knopf. Er oeffnet das Fenster oben; neu geladen
-- wird erst dort - ein geschuetzter Knopf im Codex-Fenster selbst wuerde es
-- im Kampf festhalten.
function SP.Button(parent)
    return WeintCodex.CreateButton(parent, { text = "Sim bereitlegen", kind = "secondary", height = 30,
        tooltip = "Schreibt Ausrüstung, Talente und Taschen für die Companion. Dort rechnest du unter „Sim“ weiter.",
        onClick = function() SP.Open() end })
end

function SP.IsShown() return frame ~= nil and frame:IsShown() and true or false end

-- Darf jetzt ein Fenster aufgehen?
function SP.Calm()
    if Plain(Call(_G.InCombatLockdown)) == true then return false, "kampf" end
    if Plain(Call(_G.IsEncounterInProgress)) == true then return false, "boss" end
    if Plain(Call(_G.UnitIsDeadOrGhost, "player")) == true then return false, "tot" end
    return true
end

-- Von Hand (Knopf auf der Charakterseite, Einstellungen, Suche, /wc sim
-- bereit): immer, mit oder ohne Gruende. 1.1.49.0: auch bei ausgeschalteter
-- Anfrage - dann sagt das Fenster, dass „Bereitlegen“ sie einschaltet.
function SP.Open()
    if not SP.AtLevel() then
        print(WeintCodex.AC .. "[WeintCodex]|r Sims gibt es erst ab Stufe " .. (SE and SE.LEVEL or 60) .. ".")
        return false
    end
    if SP.Calm() ~= true then
        print(WeintCodex.AC .. "[WeintCodex]|r Nicht im Kampf – danach noch einmal /wc sim bereit.")
        return false
    end
    SP.Fill(SP.Reasons())
    frame:Show()
    return true
end

-- Von selbst: hoechstens einmal am Tag, wenn es Gruende gibt und Ruhe ist. Im
-- Kampf wird es nach dem Kampf noch einmal versucht.
local waiter
function SP.Offer()
    if not SP.Enabled() then return false end
    local reasons, why, s = SP.Reasons()
    if #reasons == 0 or not SR.MayTell(why, s.slots) then return false end
    local SG = WeintCodex.SimGuide
    if SG and SG.IsShown() then return false end   -- nicht vor die Anleitung
    -- 1.1.40.1 (Spieler, Jaeger auf 60: "nur die Info, dass ich einen neuen Sim
    -- starten soll, aber nicht, dass es das Feature gibt"): steht die Anleitung
    -- noch aus, kommt sie zuerst; danach fragt sie hier selbst nach.
    if SG and SG.Waiting() then SG.Offer() return false end
    local calm = SP.Calm()
    if calm ~= true then
        if not waiter and CreateFrame then
            waiter = CreateFrame("Frame")
            waiter:SetScript("OnEvent", WeintCodex.Measured("Sim-Hinweis", function(self)
                self:UnregisterAllEvents()
                local t = _G.C_Timer
                if t and t.After then t.After(3, SP.Offer) else SP.Offer() end
            end))
        end
        if waiter then
            -- Nach Kampf, Bosskampf oder Tod noch einmal.
            for _, e in ipairs({ "PLAYER_REGEN_ENABLED", "ENCOUNTER_END", "PLAYER_UNGHOST", "PLAYER_ALIVE" }) do
                pcall(waiter.RegisterEvent, waiter, e)
            end
        end
        return false
    end
    SR.MarkTold(why, s.slots)
    SP.Fill(reasons)
    frame:Show()
    return true
end
