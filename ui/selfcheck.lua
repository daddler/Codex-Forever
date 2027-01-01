--------------------------------------------------
-- WeintCodex :: Oberflaeche - Selbstpruefung im Spiel (6.10.2.0)
--------------------------------------------------
-- /wcui pruefen. Seit 6.9.0.8 steht eine Liste von Fragen offen, die nur der
-- Client beantworten kann: Gibt er die Bedrohung offen oder geheim heraus?
-- Heissen die Messarten der Schadensanzeige so, wie WeintCodex sie nennt?
-- Darf ein Addon in den Chat schreiben? Ist das Mikromenue geschuetzt?
-- Welche Fenster in Gold gibt es im Client unter ihrem Namen? Bis hierher
-- fielen Antworten nur nebenbei auf - jetzt fragt ein Befehl sie ab und
-- schreibt einen Bericht zum Kopieren (K.ShowReport). Jedes Release wird
-- so zur Messung; die Pruefliste im Spiel bleibt fuer das, was nur ein
-- Auge sieht (Aussehen, Bedienung).
--
-- Jede Zeile beginnt mit ihrem Stand:
--   [ok]  der Client antwortet, wie WeintCodex es erwartet
--   [!]   der Client antwortet anders - das ist ein Befund
--   [?]   nicht zu beantworten, gerade (kein Ziel, nicht geladen) - die
--         Zeile sagt, was zu tun ist
-- Jede Pruefung laeuft fuer sich (pcall): eine, die scheitert, steht als
-- [!] im Bericht und nimmt die anderen nicht mit.
-- Geaendert wird nichts - nur gelesen. Insbesondere wird KEINE Nachricht
-- in den Chat geschickt, um das Senden zu pruefen.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.UISelfCheck = {}

local SC = WeintCodex.UISelfCheck
local K = WeintCodex.UIKit

SC.OK, SC.BAD, SC.OPEN = "[ok]", "[!]", "[?]"

-- Ein Wert des Clients in Worten: geheim, leer oder er selbst.
local function Show(v)
    if K.IsSecret(v) then return "geheim" end
    if type(v) == "nil" then return "leer" end
    return tostring(v)
end
SC.Show = Show

local CHECKS = {}
SC.CHECKS = CHECKS
local function Check(name, fn) CHECKS[#CHECKS + 1] = { name = name, fn = fn } end

-- Jede Pruefung bekommt `add(stand, text)` und schreibt beliebig viele Zeilen.

Check("Speichern", function(add)
    local h = WeintCodex.SaveHealth and WeintCodex.SaveHealth() or "unknown"
    if h == "ok" then
        add(SC.OK, "Einstellungen wurden beim letzten Neuladen gespeichert.")
    elseif h == "failed" then
        add(SC.BAD, "Einstellungen wurden beim letzten Neuladen NICHT gespeichert (Fehler des Clients).")
    else
        add(SC.OPEN, "Speichern noch nicht geprüft – einmal /reload, dann wiederholen.")
    end
end)

-- 1.0.8.2: unter welchem Namen WeintCodex diesen Charakter fuehrt - nach
-- einem Patch des Clients kann sich die Schreibweise aendern.
Check("Charakter", function(add)
    if not K.CharKeyReport then return end
    local changed = K.RawCharKey() ~= K.CharKey()
    add(SC.OK, K.CharKeyReport())
    if changed then add("", "   Gespeicherter Stand unter anderer Schreibweise gefunden und übernommen.") end
end)

Check("Fehler", function(add)
    local errs = K.errors or {}
    if #errs == 0 then
        add(SC.OK, "Seit dem Laden hat kein Teil der Oberfläche einen Fehler gemeldet.")
    else
        add(SC.BAD, string.format("%d Fehler seit dem Laden:", #errs))
        for _, e in ipairs(errs) do add("", "   " .. e) end
    end
end)

-- 1.1.11.5 (Meldung: "Shift-Klick schliesst die Chatzeile, kein Link" -
-- nur bei einer Spielerin): Zaehler und Protokoll der Absicherung in
-- ui/chat.lua - wer schloss die Zeile, kam der Link an, half das Oeffnen.
Check("Chat: Verlinken", function(add)
    local CH = WeintCodex.UIChat
    if not (CH and CH.stats) then return end
    if not (K.IsActive and K.IsActive("chat")) then
        add(SC.OPEN, "Modul Chat ist aus – die Absicherung beim Verlinken ruht.")
        return
    end
    local st = CH.stats
    local style = _G.GetCVar and K.Plain(_G.GetCVar("chatStyle"))
    add(st.failed > 0 and SC.BAD or SC.OK, string.format(
        "%d Links in die Chatzeile, %d nach Schließen wieder geöffnet, %d geprüft ok, %d verloren, %d mal beim Shift-Klick geschlossen (Chatstil %s).",
        st.links, st.rescues, st.verified, st.failed, st.closedShift, Show(style)))
    local lines = CH.LogLines and CH.LogLines(12) or {}
    if #lines == 0 then
        add("", "   Noch nichts mitgeschrieben – einmal mit Shift einen Gegenstand in den Chat verlinken, dann wiederholen.")
    else
        add("", "   Zuletzt (Sekunden seit dem Laden):")
        for _, l in ipairs(lines) do add("", "   " .. l) end
    end
end)

-- 1.1.37.0 ("Blockiert: SendChatMessage()" im Kampf): ist die Chatzeile
-- verunreinigt, und was von WeintCodex hat sie zuletzt angefasst?
Check("Chat: Senden im Kampf", function(add)
    local key, by = K.ChatTainted()
    add(key and (by == "WeintCodex" and SC.BAD or SC.OPEN) or key == nil and SC.OPEN or SC.OK,
        key and "Die Chatzeile ist verunreinigt – im Kampf kann das Spiel das Senden sperren. /reload behebt es."
        or key == nil and "Nicht messbar." or "Die Chatzeile ist sauber.")
    for _, l in ipairs(K.ChatTaintReport()) do add("", "   " .. l) end
end)

-- 1.1.11.6 (Meldung: "Knoepfe oben rechts im Chat lassen sich nicht mehr
-- bedienen"): Lage der Knopfleiste und was einen Klick darauf zuletzt fing.
Check("Chat: Knöpfe", function(add)
    local CH = WeintCodex.UIChat
    if not (CH and CH.buttonStats and CH.ButtonLines) then return end
    if not (K.IsActive and K.IsActive("chat")) or K.Get("chat", "buttons") ~= "tabrow" then
        add(SC.OK, "Knöpfe des Spiels nicht in der Reiterzeile – nichts zu prüfen.")
        return
    end
    local st = CH.buttonStats
    add(st.covered > st.lifted and SC.BAD or SC.OK, string.format(
        "%d Klicks auf die Knopfleiste, %d davon verdeckt, %d mal angehoben.", st.clicks, st.covered, st.lifted))
    for _, l in ipairs(CH.ButtonLines()) do add("", "   " .. l) end
end)

-- 1.1.12.0: Wuensche einer Spielerin - was davon im Spiel ankommt.
Check("Tooltips, Questlinks, Töne", function(add)
    local A, QH, DP, DL = WeintCodex.UIAuras, WeintCodex.UIQuestHelper, WeintCodex.UIDispel, WeintCodex.UIDialogue
    local GF = WeintCodex.UIGroupFrames
    local t = GF and GF.tipStats
    if t then
        add(SC.OK, string.format("Gruppenrahmen, Buffs im Tooltip: %d mit Restzeit, %d ohne Buff, %d vom Spiel geheim gehalten",
            t.shown, t.none, t.secret))
    end
    if A and A.stats and A.stats.engine and K.IsActive("groupframes") and K.Get("groupframes", "auraTime") then
        local n = A.stats.smallTimes or 0
        add(n > 0 and SC.OK or SC.OPEN, string.format("Restzeit auf Buffs: %d Symbole angemeldet%s%s", n,
            A.ShortTimeFormatter() and "" or ", lange Schreibweise",
            A.stats.errors.SetDurationText and (" · " .. A.stats.errors.SetDurationText) or ""))
    end
    local l = QH and QH.linkStats
    if l then
        add(l.unknown > 0 and l.shown == 0 and SC.OPEN or SC.OK, string.format(
            "Questlinks angeklickt: %d, mit Status %d, Client ohne Antwort %d", l.links, l.shown, l.unknown))
    end
    local d = DP and DP.soundStats
    if d then
        add(SC.OK, string.format("Entfluchen-Ton: %d gespielt, %d gedrosselt · gewählt: %s",
            d.played, d.quiet, tostring(K.Get("groupframes", "dispelSound"))))
        -- 1.2.0.0: die Felder faerbt im Kampf das Spiel selbst.
        local line = DP.DiagLine()
        if line then
            add(DP.marks.failed > 0 and SC.BAD or SC.OK, line .. (A and A.stats.errors["Bannfeld"] and (" · " .. A.stats.errors["Bannfeld"]) or ""))
            for _, l in ipairs(DP.ClickLines()) do add("", "   " .. l) end
        end
    end
    local g = DL and DL.stats
    if g then
        add(SC.OK, string.format("Gespräche: %d Klicks auf den Knopf, %d davon während der Text noch lief",
            g.clicks or 0, g.early or 0))
    end
    -- 1.1.13.0: Mahnung „Interaktionstaste ohne Taste“ (ui/interacthint.lua).
    local IHm = WeintCodex.UIInteractHint
    if IHm and IHm.StatusLine then
        add((IHm.stats.helptip or IHm.stats.pointer) and SC.OK or SC.OPEN, IHm.StatusLine())
    end
end)

Check("Geheime Werte", function(add)
    if type(_G.issecretvalue) == "function" then
        add(SC.OK, "Der Client kennt geheime Werte (issecretvalue) – WeintCodex rechnet nur mit offenen.")
    else
        add(SC.OPEN, "Kein issecretvalue – der Client ist älter als erwartet; alles gilt als offen.")
    end
end)

local THREAT_FIELDS = { "isTanking", "status", "scaledPercent", "rawPercent", "threatValue" }
SC.THREAT_FIELDS = THREAT_FIELDS
-- Die fuenf Werte einer Einheit am Ziel: wie viele geheim, wie viele da,
-- und die Zeile "isTanking=..., status=...".
local threatVals = { n = 0 }
local function PackThreat(...)
    threatVals.n = select("#", ...)
    for i = 1, #THREAT_FIELDS do threatVals[i] = (select(i, ...)) end
end
function SC.ThreatOf(unit)
    PackThreat(_G.UnitDetailedThreatSituation(unit, "target"))
    local parts, secret, filled = {}, 0, 0
    for i, name in ipairs(THREAT_FIELDS) do
        local v = threatVals[i]
        if K.IsSecret(v) then secret = secret + 1 end
        if type(v) ~= "nil" then filled = filled + 1 end
        parts[#parts + 1] = name .. "=" .. Show(v)
    end
    return secret, filled, table.concat(parts, ", ")
end

-- Ein anderer Spieler aus der Gruppe (nicht du), oder nil.
function SC.GroupMate()
    local raid = _G.IsInRaid and K.Bool(_G.IsInRaid(), false)
    local group = raid or (_G.IsInGroup and K.Bool(_G.IsInGroup(), false))
    if not group then return nil end
    local prefix, count = raid and "raid" or "party", raid and 40 or 4
    for i = 1, count do
        local u = prefix .. i
        if _G.UnitExists and K.Bool(_G.UnitExists(u), false)
            and not (_G.UnitIsUnit and K.Bool(_G.UnitIsUnit(u, "player"), false)) then
            return u
        end
    end
    return nil
end

Check("Bedrohung", function(add)
    local fn = _G.UnitDetailedThreatSituation
    if type(fn) ~= "function" then
        add(SC.BAD, "UnitDetailedThreatSituation fehlt – Bedrohungsleiste und Messart 'Bedrohung' bleiben aus.")
        return
    end
    local exists = _G.UnitExists and K.Bool(_G.UnitExists("target"), false)
    local hostile = exists and _G.UnitCanAttack and K.Bool(_G.UnitCanAttack("player", "target"), false)
    if not hostile then
        add(SC.OPEN, "Kein angreifbares Ziel – einen Gegner anvisieren (am besten im Kampf) und /wcui prüfen wiederholen.")
        return
    end
    local combat = _G.InCombatLockdown and K.Bool(_G.InCombatLockdown(), false)
    local where = combat and "im Kampf" or "außerhalb des Kampfes"
    -- Deine eigene, dann (6.10.2.1) die eines anderen aus der Gruppe: der
    -- Client kann die Werte anderer Spieler anders behandeln als deine.
    local function Judge(who, unit)
        local secret, filled, parts = SC.ThreatOf(unit)
        if secret > 0 then
            add(SC.BAD, string.format("%s %s: %d von %d Werten geheim – Rangfolge nur nach Gruppe, ohne Zahlen. %s",
                who, where, secret, #THREAT_FIELDS, parts))
        elseif filled == 0 then
            add(SC.OPEN, string.format("%s %s: keine Werte – nicht auf der Bedrohungsliste dieses Ziels. Im Kampf wiederholen, wenn %s angreift.",
                who, where, unit == "player" and "du" or "er oder sie"))
        else
            add(SC.OK, string.format("%s %s offen: %s", who, where, parts))
        end
    end
    Judge("Bedrohung", "player")
    -- 6.30.11.0 (Beta-Test: "weiterhin keine Farbe" bei offenen Werten):
    -- was die Leiste an der Plakette des Ziels wirklich zeigt.
    local NP = WeintCodex.UINameplates
    local np = _G.C_NamePlate and _G.C_NamePlate.GetNamePlateForUnit
    local plate = np and select(2, pcall(np, "target"))
    local mine
    if type(plate) == "table" and NP and NP.plates then
        for _, p in pairs(NP.plates) do if p.nameplate == plate then mine = p end end
    end
    if not mine then
        add(SC.OPEN, "Leiste: keine Plakette von WeintCodex am Ziel.")
    else
        local bar = mine.threatBar
        local tex = bar.GetStatusBarTexture and bar:GetStatusBarTexture()
        local r, g, b = 0, 0, 0
        if tex and tex.GetVertexColor then r, g, b = tex:GetVertexColor() end
        r, g, b = K.Plain(r), K.Plain(g), K.Plain(b)
        local v = K.Plain(bar:GetValue())
        local _, _, st, sc = pcall(fn, "player", NP.ThreatToken(mine.unit))
        local want = NP.BarTint(st, sc, false, nil)
        local _, _, st2, sc2 = pcall(fn, "player", mine.unit)
        add("", "   Über " .. tostring(mine.unit) .. ": Status " .. (K.Plain(st2) ~= nil and tostring(st2) or "geheim")
            .. " · Prozent " .. (K.Plain(sc2) ~= nil and tostring(sc2) or "geheim")
            .. " · gefragt wird über " .. NP.ThreatToken(mine.unit))
        add(SC.OK, string.format("Leiste: %s · Wert %s · Höhe %s · Farbe %s · soll %s · Gruppe/Begleiter (Contested) %s · Schwellen %s/%s/%s",
            bar:IsShown() and "sichtbar" or "versteckt", tostring(v), tostring(K.Plain(bar:GetHeight())),
            type(r) == "number" and string.format("%.2f %.2f %.2f", r, g or 0, b or 0) or "geheim",
            want and string.format("%.2f %.2f %.2f", want.r, want.g, want.b) or "keine",
            tostring(NP.Contested and NP.Contested()), tostring(NP.Resolved("threatOkAt")),
            tostring(NP.Resolved("threatYellowAt")), tostring(NP.Resolved("threatRedAt"))))
    end
    local mate = SC.GroupMate()
    if mate then
        Judge("Bedrohung von " .. mate, mate)
    else
        add(SC.OPEN, "Allein: ob der Client die Bedrohung anderer Spieler offen herausgibt, zeigt erst ein Lauf in einer Gruppe – dort im Kampf wiederholen.")
    end
end)

Check("Messarten", function(add)
    local DM = WeintCodex.UIDamageMeter
    local cdm = _G.C_DamageMeter
    if type(cdm) ~= "table" then
        add(SC.BAD, "C_DamageMeter fehlt – die Schadensanzeige hat keine Quelle.")
        return
    end
    local e = _G.Enum and _G.Enum.DamageMeterType
    if type(e) ~= "table" then
        add(SC.BAD, "Enum.DamageMeterType fehlt – nur die Grundarten werden gezeigt.")
        return
    end
    local known, have, missing = {}, {}, {}
    for _, m in ipairs(DM and DM.MODES or {}) do
        if not m.threat then
            known[m.key] = true
            if type(e[m.key]) ~= "nil" then have[#have + 1] = m.key else missing[#missing + 1] = m.key end
        end
    end
    local extra = {}
    for name in pairs(e) do
        if type(name) == "string" and not known[name] then extra[#extra + 1] = name end
    end
    table.sort(extra)
    if #missing == 0 then
        add(SC.OK, string.format("Alle %d Messarten kennt der Client.", #have))
    else
        add(SC.BAD, string.format("Der Client kennt %d von %d Messarten. Fehlen (bleiben ausgeblendet): %s",
            #have, #have + #missing, table.concat(missing, ", ")))
    end
    if #extra > 0 then
        add(SC.OPEN, "Der Client hat Messarten, die WeintCodex nicht zeigt: " .. table.concat(extra, ", "))
    end
end)

Check("Chat", function(add)
    local send = (_G.C_ChatInfo and _G.C_ChatInfo.SendChatMessage) or _G.SendChatMessage
    if type(send) ~= "function" then
        add(SC.BAD, "Keine Funktion zum Senden – 'In den Chat melden' kann nichts schicken.")
        return
    end
    local lock = _G.C_ChatInfo and _G.C_ChatInfo.InChatMessagingLockdown
    if type(lock) == "function" then
        local ok, v = pcall(lock)
        local locked = ok and K.Bool(v, false)
        add(locked and SC.BAD or SC.OK, "Chat gesperrt für Addons gerade: " .. (ok and Show(v) or "Abfrage scheiterte"))
    end
    -- Gemessen 04.10.2026 (Client 1.60.1, Build 70205): eine Meldung an die
    -- Gruppe kommt an. Kein [?] mehr bei jedem Lauf - nur noch ein Hinweis.
    add("", "   Gemessen: eine Meldung an die Gruppe kommt an (Client 1.60.1, Build 70205).")
end)

Check("Mikromenü", function(add)
    local found = false
    for _, name in ipairs({ "MicroMenuContainer", "MicroMenu" }) do
        local f = _G[name]
        if type(f) == "table" and f.IsProtected then
            found = true
            local ok, prot, explicit = pcall(f.IsProtected, f)
            local p = ok and K.Bool(prot, false)
            add(p and SC.BAD or SC.OK, string.format("%s: geschützt %s%s", name, ok and Show(prot) or "?",
                (ok and K.Bool(explicit, false)) and " (ausdrücklich)" or "")
                .. (p and " – Verschieben geht nur außerhalb des Kampfes" or ""))
        end
    end
    if not found then add(SC.OPEN, "Kein Mikromenü unter MicroMenuContainer/MicroMenu gefunden.") end
end)

-- 1.1.39.2: Leiste 1 rueckte bei einem Spieler ab und zu nach oben.
Check("Leiste 1", function(add)
    local AB, ES = WeintCodex.UIActionBars, WeintCodex.UISetup
    local bar = AB and AB.BarFrame and AB.BarFrame(AB.BARS[1])
    if not bar then add(SC.OPEN, "Leiste 1 des Spiels nicht gefunden.") return end
    local active = ES and ES.LayoutActive and ES.LayoutActive()
    local box = AB.box[bar]
    add(SC.OK, string.format("Layout „WeintCodex“ aktiv: %s · Knöpfe hängen an: %s",
        active == nil and "unbekannt" or active and "ja" or "nein", box and box.p or "Anordnung des Spiels"))
    if #AB.moves == 0 then add(SC.OK, "Seit dem Laden nicht gewandert.") return end
    add(SC.OPEN, "Seit dem Laden gewandert (auch beim Verschieben oder Einstellen):")
    for _, t in ipairs(AB.moves) do add("", "   " .. t) end
end)

-- 1.1.41.0: Leisten 2 und 3 lagen nach dem Einloggen oben links.
Check("Weitere Leisten", function(add)
    local AB = WeintCodex.UIActionBars
    if not (AB and AB.DescribeBars) then return end
    local lines = AB.DescribeBars()
    if #lines == 0 then add(SC.OK, "Keine weitere Leiste sichtbar.") return end
    add(SC.OK, "Woran sie hängen:")
    for _, t in ipairs(lines) do add("", "   " .. t) end
end)

-- Fenster, von denen der Client immer nur EINES hat (je nach Fassung des
-- Spiels) - fehlen die anderen, ist das richtig so.
SC.ALTERNATIVES = {
    { "PlayerSpellsFrame", "SpellBookFrame" },
    { "PlayerTalentFrame", "TalentFrame", "ClassTalentFrame" },
    { "PVPFrame", "HonorFrame" },
    { "LFGParentFrame", "PVEFrame" },
}
-- Fenster, die das Spiel erst beim ersten Oeffnen laedt, und ihr Paket.
-- Ob es das Paket gibt, sagt der Client (GetAddOnInfo); ein falscher Name
-- hier faellt als "nicht gefunden" auf, nicht als gefundenes Fenster.
SC.ADDON_OF = {
    PlayerSpellsFrame = "Blizzard_PlayerSpells",
    PlayerTalentFrame = "Blizzard_TalentUI", TalentFrame = "Blizzard_TalentUI",
    ClassTalentFrame = "Blizzard_ClassTalentUI",
    ProfessionsFrame = "Blizzard_Professions",
    CommunitiesFrame = "Blizzard_Communities",
    CollectionsJournal = "Blizzard_Collections",
    MacroFrame = "Blizzard_MacroUI",
    AuctionHouseFrame = "Blizzard_AuctionHouseUI",
    GuildBankFrame = "Blizzard_GuildBankUI",
    ClassTrainerFrame = "Blizzard_TrainerUI",
}

-- "loaded", "ondemand" oder "missing" - was der Client ueber ein Paket sagt.
function SC.AddonState(name)
    local A = type(_G.C_AddOns) == "table" and _G.C_AddOns or nil
    local info = (A and A.GetAddOnInfo) or _G.GetAddOnInfo
    if type(info) ~= "function" then return "missing" end
    local ok, n, _, _, _, reason = pcall(info, name)
    if not ok or type(n) == "nil" or reason == "MISSING" then return "missing" end
    local isLoaded = (A and A.IsAddOnLoaded) or _G.IsAddOnLoaded
    local lok, loaded = false, false
    if type(isLoaded) == "function" then lok, loaded = pcall(isLoaded, name) end
    return (lok and K.Bool(loaded, false)) and "loaded" or "ondemand"
end

Check("Fenster in Gold", function(add)
    local W = WeintCodex.UIWindows
    if not (W and W.WINDOWS) then
        add(SC.OPEN, "Fenster des Spiels nicht geladen (Oberfläche aus?).")
        return
    end
    local function Present(n) return type(_G[n]) == "table" end
    local groupOf = {}
    for _, g in ipairs(SC.ALTERNATIVES) do for _, n in ipairs(g) do groupOf[n] = g end end
    local styled, waiting, later, alt, broken, unknown = {}, {}, {}, {}, {}, {}
    local seen = {}
    for _, n in ipairs(W.WINDOWS) do
        local f = _G[n]
        local g = groupOf[n]
        if Present(n) then
            if W.done and W.done[f] then styled[#styled + 1] = n else waiting[#waiting + 1] = n end
        elseif g and not seen[g] then
            seen[g] = true
            local have
            for _, m in ipairs(g) do if Present(m) then have = m end end
            if have then
                alt[#alt + 1] = have
            else
                -- Keins aus der Gruppe da: ueber die Pakete der Mitglieder.
                local state, pkg = "missing", nil
                for _, m in ipairs(g) do
                    local a = SC.ADDON_OF[m]
                    local st = a and SC.AddonState(a) or "missing"
                    if st == "loaded" then state, pkg = "loaded", a break end
                    if st == "ondemand" and state == "missing" then state, pkg = "ondemand", a end
                end
                local label = table.concat(g, "/")
                if state == "ondemand" then later[#later + 1] = label .. " (" .. pkg .. ")"
                elseif state == "loaded" then broken[#broken + 1] = label .. " (" .. pkg .. " geladen)"
                else unknown[#unknown + 1] = label end
            end
        elseif not g then
            local a = SC.ADDON_OF[n]
            local st = a and SC.AddonState(a) or "missing"
            if st == "ondemand" then later[#later + 1] = n .. " (" .. a .. ")"
            elseif st == "loaded" then broken[#broken + 1] = n .. " (" .. a .. " geladen)"
            else unknown[#unknown + 1] = n end
        end
    end
    add(SC.OK, string.format("Gestaltet %d · noch nicht geöffnet %d · lädt beim ersten Öffnen %d · Alternative im Client %d",
        #styled, #waiting, #later, #alt))
    if #waiting > 0 then add("", "   Noch nicht geöffnet: " .. table.concat(waiting, ", ")) end
    if #later > 0 then add("", "   Lädt beim ersten Öffnen: " .. table.concat(later, ", ")) end
    if #alt > 0 then add("", "   Aus einer Gruppe von Alternativen da: " .. table.concat(alt, ", ")) end
    if #broken > 0 then
        add(SC.BAD, "Paket geladen, aber kein Fenster unter diesem Namen – heißt im Client anders: " .. table.concat(broken, ", "))
    end
    if #unknown > 0 then
        add(SC.OPEN, "Nicht gefunden und kein Paket des Spiels dazu bekannt – heißt anders oder gibt es nicht: "
            .. table.concat(unknown, ", "))
    end
    if W.Status then add("", "   " .. W.Status()) end
end)

-- Laune des Begleiters (6.13.2.0). Beta-Test 6.13.1.0: kein Punkt am
-- Begleiterrahmen, obwohl das Charakterfenster des Spiels das Gesicht zeigt
-- - GetPetHappiness (Classic) antwortet auf Forever offenbar nicht. Statt
-- eine andere Abfrage zu raten, sammelt diese Pruefung, wo der Client die
-- Laune fuehrt: Funktionen mit "Happiness" im Namen (global und in C_*),
-- eine Energieart, das Ereignis UNIT_HAPPINESS und was der Rahmen des
-- Spiels (PetPaperDollPetHappinessInfo) an Werten traegt.
SC.HAPPY_FRAME = "PetPaperDollPetHappinessInfo"
SC.HAPPY_MAX = 12

-- Namen mit "appiness" (Happiness/happiness), global und in C_*-Tabellen.
function SC.HappinessNames()
    local out = {}
    for k, v in pairs(_G) do
        if type(k) == "string" then
            if k:find("appiness", 1, true) and type(v) == "function" then
                out[#out + 1] = k
            elseif k:sub(1, 2) == "C_" and type(v) == "table" then
                for m, f in pairs(v) do
                    if type(m) == "string" and m:find("appiness", 1, true) and type(f) == "function" then
                        out[#out + 1] = k .. "." .. m
                    end
                end
            end
        end
    end
    table.sort(out)
    return out
end

-- 6.27.0.5: was der Client zur Verzauberung der Waffe sagt (Schamane:
-- "Waffe des Felsbeißers ist aktiv", Erinnerung kam trotzdem).
-- 6.28.1.0: abgabebereite Quests (Beta-Test: "4 abgabebereit, keine fertig").
Check("Quests", function(add)
    local ql = _G.C_QuestLog
    local XB = WeintCodex.UIXPBar
    if not (ql and ql.GetNumQuestLogEntries and ql.GetInfo and XB and XB.QuestReady) then
        add(SC.OPEN, "Questlog nicht lesbar.") return
    end
    local n, ready = 0, 0
    for i = 1, (K.Plain(ql.GetNumQuestLogEntries()) or 0) do
        local info = ql.GetInfo(i)
        local id = type(info) == "table" and K.Plain(info.questID)
        if type(id) == "number" and id > 0 and not info.isHeader then
            n = n + 1
            local rt = ql.ReadyForTurnIn and select(2, pcall(ql.ReadyForTurnIn, id))
            local ic = ql.IsComplete and select(2, pcall(ql.IsComplete, id))
            local objs = ql.GetQuestObjectives and select(2, pcall(ql.GetQuestObjectives, id))
            local fin, all = 0, 0
            for _, o in ipairs(type(objs) == "table" and objs or {}) do
                all = all + 1
                if type(o) == "table" and o.finished == true then fin = fin + 1 end
            end
            local yes = XB.QuestReady(id)
            if yes then ready = ready + 1 end
            add("", string.format("   %d: Abgabe %s · fertig %s · Ziele %d/%d → %s", id, tostring(K.Plain(rt)),
                tostring(K.Plain(ic)), fin, all, yes and "abgabebereit" or "nicht fertig"))
        end
    end
    add(SC.OK, string.format("%d Quests im Log, %d abgabebereit.", n, ready))
end)

-- 6.27.2.1: Totemleiste (Beta-Test: "Rechtsklick auf das Totem klappt nicht").
Check("Totems", function(add)
    local TT = WeintCodex.UITotems
    if not (TT and TT.StatusLines) then add(SC.OPEN, "Totemleiste nicht geladen.") return end
    local lines = TT.StatusLines()
    add(#TT.buttons > 0 and SC.OK or SC.OPEN, lines[1])
    for i = 2, #lines do add("", "   " .. lines[i]) end
end)

-- 1.1.10.0 (Bild: "Aspekt fehlt", der Aspekt stand in der Leiste): je
-- Buff-Erinnerung, ob und wie er gefunden wurde, und die eigenen Buffs
-- mit Nummer - damit eine abweichende Nummer oder Schreibweise sichtbar wird.
Check("Erinnerungen: Buffs", function(add)
    local R = WeintCodex.UIReminders
    if not (R and R.Here and R.PlayerAura) then add(SC.OPEN, "Erinnerungen nicht geladen.") return end
    local n = 0
    for _, rule in ipairs(R.Here()) do
        if rule.kind == "buff" then
            n = n + 1
            local ok, a = pcall(R.PlayerAura, rule)
            local sp = R.Resolve(rule.spell) or {}
            local what = rule.label or sp.name or tostring(rule.spell)
            local ranks = sp.id and R.Ranks and R.Ranks(sp.id)
            add(ok and a and SC.OK or SC.OPEN, what .. ": " .. (not ok and "Fehler" or a == nil and "weiß nicht"
                or a and ("gefunden" .. (K.Plain(a.spellId) and (" (" .. tostring(K.Plain(a.spellId)) .. ")") or "")
                         .. (R._scanHow and (" über " .. R._scanHow) or ""))
                or "nicht gefunden") .. (ranks and (" · Ränge " .. table.concat(ranks, ",")) or ""))
        end
    end
    if n == 0 then add(SC.OPEN, "Keine Buff-Erinnerung für diesen Charakter.") end
    local own = R.OwnAuras and R.OwnAuras()
    if not own then
        add("", "   Eigene Buffs: nicht lesbar – " .. tostring(R._own and R._own.why or "?"))
        local inst, kind = false, nil
        if _G.IsInInstance then inst, kind = _G.IsInInstance() end
        add("", "   Auren gesperrt: " .. (R.AurasLocked() and "ja – Buffs gelten als „weiß nicht“, keine Erinnerung" or "nein")
            .. " · Instanz: " .. tostring(K.Plain(kind) or K.Plain(inst))
            .. " · Bosskampf laut Spiel: " .. tostring(type(_G.IsEncounterInProgress) == "function"
                and K.Plain(select(2, pcall(_G.IsEncounterInProgress))) or "unbekannt"))
        return
    end
    if R._own.why and R._own.why ~= "" then add("", "   Vorher versucht: " .. R._own.why) end
    add("", "   Gelesen über: " .. tostring(R._own.via))
    local parts = {}
    for _, a in ipairs(own.list) do
        parts[#parts + 1] = tostring(K.Plain(a.name) or "?") .. " " .. tostring(K.Plain(a.spellId) or "?")
    end
    add("", "   Eigene Buffs: " .. (#parts > 0 and table.concat(parts, ", ") or "keine"))
end)

Check("Waffe", function(add)
    local R = WeintCodex.UIReminders
    if _G.GetWeaponEnchantInfo then
        local ok, hasMain, expMain, _, idMain = pcall(_G.GetWeaponEnchantInfo)
        add("", "   GetWeaponEnchantInfo: " .. (ok and (tostring(K.Plain(hasMain)) .. ", Rest " .. tostring(K.Plain(expMain))
            .. ", ID " .. tostring(K.Plain(idMain))) or "Fehler"))
    else
        add("", "   GetWeaponEnchantInfo: gibt es nicht")
    end
    -- 1.1.10.0: alle Verzauberungen je Hand mit ihrer Art (Imbue/Temporary).
    if R and R.WeaponEnchants then
        for _, hand in ipairs({ "main", "off" }) do
            local list, typed = R.WeaponEnchants(hand)
            local parts = {}
            for _, e in ipairs(list or {}) do
                parts[#parts + 1] = tostring(e.kind or "?") .. " " .. (e.left and (math.floor(e.left / 60000) .. " min") or "?")
            end
            add("", "   " .. (hand == "main" and "Haupthand" or "Nebenhand") .. (typed and " (mit Art)" or " (ohne Art)") .. ": "
                .. (list and (#parts > 0 and table.concat(parts, ", ") or "nichts") or "keine Auskunft"))
        end
    end
    local ti = _G.C_TooltipInfo
    if ti and ti.GetInventoryItem then
        local ok, data = pcall(ti.GetInventoryItem, "player", 16)
        if ok and type(data) == "table" and type(data.lines) == "table" then
            for i, l in ipairs(data.lines) do
                local t = K.Plain(l.leftText)
                if i > 1 and i <= 8 and type(t) == "string" then add("", "   Tooltip " .. i .. ": " .. t) end
            end
        end
    end
    local names = R and R.ImbueNames and R.ImbueNames()
    if names then
        add(R.WeaponTipHas(16, names) and SC.OK or SC.OPEN,
            "Waffenbuff " .. (R.WeaponTipHas(16, names) and "erkannt" or "nicht erkannt") .. " (" .. table.concat(names, ", ") .. ")")
    else
        add(SC.OPEN, "Kein Waffenbuff gelernt (Schamane) – die Zeilen oben zeigen, was der Client zur Waffe sagt.")
    end
end)

Check("Begleiter", function(add)
    local has = K.Bool(_G.UnitExists and _G.UnitExists("pet"), false)
    if not has then
        add(SC.OPEN, "Kein Begleiter – mit Begleiter (Jäger) wiederholen.")
        return
    end
    local h = K.PetHappiness()
    if h then
        add(SC.OK, "Laune gelesen: " .. h .. " (" .. K.HAPPINESS[h].text .. ").")
    else
        add(SC.BAD, "Laune nicht lesbar – kein Punkt am Begleiterrahmen, keine Erinnerung.")
    end
    -- Was jede bekannte Abfrage zurueckgibt - ohne Argument und mit "pet".
    local function Answer(label, f)
        if type(f) ~= "function" then
            add("", "   " .. label .. ": gibt es nicht")
            return
        end
        for _, arg in ipairs({ false, "pet" }) do
            local ok, a, b, c, d
            if arg then ok, a, b, c, d = pcall(f, arg) else ok, a, b, c, d = pcall(f) end
            add("", string.format("   %s(%s): %s", label, arg and '"pet"' or "",
                ok and (Show(a) .. ", " .. Show(b) .. ", " .. Show(c) .. ", " .. Show(d)) or ("Fehler " .. tostring(a))))
        end
    end
    Answer("GetPetHappiness", _G.GetPetHappiness)
    Answer("C_PetInfo.GetPetHappiness", type(_G.C_PetInfo) == "table" and _G.C_PetInfo.GetPetHappiness or nil)
    local _, src = K.PetHappinessSource()
    add("", "   Quelle: " .. (src or "keine"))
    local names = SC.HappinessNames()
    add("", "   Funktionen mit „Happiness“: " .. (#names > 0 and table.concat(names, ", ") or "keine"))
    local pt = type(_G.Enum) == "table" and type(_G.Enum.PowerType) == "table" and _G.Enum.PowerType.Happiness
    if type(pt) ~= "nil" and _G.UnitPower then
        local okP, p = pcall(_G.UnitPower, "pet", pt)
        local okM, m = pcall(_G.UnitPowerMax, "pet", pt)
        add("", string.format("   Energieart Happiness = %s: %s von %s", Show(pt),
            okP and Show(p) or "Fehler", okM and Show(m) or "Fehler"))
    else
        add("", "   Energieart Happiness: gibt es nicht")
    end
    local probe = CreateFrame("Frame")
    local okE = pcall(probe.RegisterEvent, probe, "UNIT_HAPPINESS")
    if okE and probe.UnregisterEvent then pcall(probe.UnregisterEvent, probe, "UNIT_HAPPINESS") end
    add("", "   Ereignis UNIT_HAPPINESS: " .. (okE and "bekannt" or "unbekannt"))
    -- Was der Rahmen des Spiels traegt: einfache Werte, Bild, Tooltip.
    local f = _G[SC.HAPPY_FRAME]
    if type(f) ~= "table" then
        add("", "   " .. SC.HAPPY_FRAME .. ": nicht da – Charakterfenster einmal mit dem Begleiter-Reiter öffnen, dann wiederholen")
    else
        local fields = {}
        for k, v in pairs(f) do
            local t = type(v)
            if type(k) == "string" and (t == "string" or t == "number" or t == "boolean") and #fields < SC.HAPPY_MAX then
                fields[#fields + 1] = k .. "=" .. Show(v)
            end
        end
        table.sort(fields)
        add("", "   " .. SC.HAPPY_FRAME .. ": " .. (#fields > 0 and table.concat(fields, ", ") or "keine einfachen Werte"))
        local tex = f.Texture
        if type(tex) == "table" then
            local okA, atlas = false, nil
            if tex.GetAtlas then okA, atlas = pcall(tex.GetAtlas, tex) end
            if not okA then atlas = nil end
            local coords = tex.GetTexCoord and { pcall(tex.GetTexCoord, tex) } or { false }
            local cs = {}
            for i = 2, (coords[1] and #coords or 1) do cs[#cs + 1] = type(coords[i]) == "number" and string.format("%.3f", coords[i]) or Show(coords[i]) end
            add("", "   Bild: Atlas " .. Show(atlas) .. " · Ausschnitt " .. (#cs > 0 and table.concat(cs, " ") or "leer"))
        end
    end
    local UF = WeintCodex.UIUnitFrames
    local pf = UF and UF.frames and UF.frames.pet
    if pf and pf._happy then
        add("", "   Punkt am Begleiterrahmen: " .. (pf._happy:IsShown() and "sichtbar" or "aus"))
    end
end)

-- Berufe (6.14.0.0): woher die Berufe-Seite Fertigkeit und Gelerntes
-- nimmt. Ungemessen auf Forever ist, welche der Abfragen antwortet -
-- ForeverGuide nutzt GetSkillLineInfo und GetTradeSkillRecipeLink, der
-- Codex fragt zuerst GetProfessions und C_TradeSkillUI.
-- Seltene Gegner (6.16.0.0): woran WeintCodex sie erkennt. Ungemessen auf
-- Forever ist, ob GUIDs und Vignetten offen sind.
Check("Seltene Gegner", function(add)
    local RA, RD = WeintCodex.UIRares, WeintCodex.RareData
    if not (RA and RD) then
        add(SC.OPEN, "Seltene Gegner nicht geladen.")
        return
    end
    local n = 0
    for _ in pairs(RD.RAW or {}) do n = n + 1 end
    local active = RA.Active()
    add(active and SC.OK or SC.OPEN, (active and "An" or "Aus (Welt & Karte → Seltene Gegner)") .. " · " .. n .. " im Bestand")
    local function has(f) return type(f) == "function" and "ja" or "nein" end
    local vi = _G.C_VignetteInfo
    add("", "   UnitClassification: " .. has(_G.UnitClassification) .. " · UnitGUID: " .. has(_G.UnitGUID)
        .. " · C_VignetteInfo.GetVignettes: " .. has(type(vi) == "table" and vi.GetVignettes or nil))
    local g = _G.UnitGUID and _G.UnitGUID("target")
    if type(g) ~= "nil" then
        local plain = K.Plain(g)
        add("", "   GUID des Ziels: " .. (type(plain) == "string" and ("offen, NPC " .. tostring(RA.NpcId(plain) or "–")) or "geheim"))
    end
    if RA.lastVignettes then add("", "   Letzter Blick auf die Minikarte: " .. RA.lastVignettes .. " seltene als Symbol") end
    if RA.last then
        add("", "   Zuletzt gemeldet: " .. RA.last.name .. " (über " .. (RA.last.how or "?") .. (RA.last.known and ", im Bestand)" or ", nur vom Client)"))
    else
        add("", "   Seit dem Laden keiner gemeldet")
    end
end)

-- Auktionspreise (6.17.0.0): welche Wege das Spiel anbietet und welcher
-- zuletzt lief. Ungemessen auf Forever ist, ob der Server den Vollscan
-- beantwortet (laut ForeverGuide nicht immer) und ob die Suche alles schickt.
Check("Auktionspreise", function(add)
    local AP = WeintCodex.UIAuctionPrices
    if not AP then
        add(SC.OPEN, "Auktionspreise nicht geladen.")
        return
    end
    local active = AP.Active()
    add(active and SC.OK or SC.OPEN, active and "An" or "Aus (Handel & Gespräche → Auktionshaus)")
    local function has(f) return type(f) == "function" and "ja" or "nein" end
    local ah = type(_G.C_AuctionHouse) == "table" and _G.C_AuctionHouse or {}
    add("", "   Vollscan (ReplicateItems): " .. has(ah.ReplicateItems) .. " · Suche (SendBrowseQuery): "
        .. has(ah.SendBrowseQuery) .. " · Tooltip über " .. (AP.hookedVia or "– (noch nicht eingehängt)"))
    for _, line in ipairs(AP.StatusLines(AP.Faction())) do add("", "   " .. line) end
    local last = AP.last
    if last then
        add("", "   Letzter Scan: " .. (last.ok and ((last.full and "vollständig" or "unvollständig") .. " über " .. last.via
            .. ", " .. last.n .. " Gegenstände") or ("ohne Ergebnis (" .. (last.why or last.via) .. ")")))
    end
    if AP.lastTooltip then add("", "   Zuletzt im Tooltip: Gegenstand " .. AP.lastTooltip) end
    -- 6.18.0.0: Preise von anderen Spielern. Ungemessen, ob Nachrichten
    -- an die Gilde und im Kanal von ForeverGuide ankommen.
    if AP.ShareLines then
        local cc = type(_G.C_ChatInfo) == "table" and _G.C_ChatInfo or {}
        add("", "   SendAddonMessage: " .. has(cc.SendAddonMessage) .. " · JoinTemporaryChannel: " .. has(_G.JoinTemporaryChannel))
        for _, line in ipairs(AP.ShareLines()) do
            if line:sub(1, 2) ~= "  " then add("", "   " .. line) end
        end
    end
end)

-- Fluestern (6.19.0.0): welche Wege zum Antworten der Client anbietet und
-- ob "direkt senden" gemessen gesperrt ist.
Check("Flüstern", function(add)
    local MS = WeintCodex.UIMessenger
    if not MS then
        add(SC.OPEN, "Flüstern nicht geladen.")
        return
    end
    local active = MS.Active()
    add(active and SC.OK or SC.OPEN, active and "An" or "Aus (Handel & Gespräche → Flüstern)")
    for _, line in ipairs(MS.StatusLines()) do add("", "   " .. line) end
    -- 1.1.12.1: warum Fluestern nicht ankommt oder Antworten scheitern.
    local st = MS.stats or {}
    if (st.notShown or 0) > 0 then
        add(SC.BAD, "Flüstern war im Chat verborgen, das Fenster aber nicht zu sehen: " .. tostring(st.notShownWhy))
    end
    if (st.bnNoName or 0) > 0 then
        add(SC.BAD, "Battle.net-Antwort ohne Namen des Freundes – die Chatzeile wurde nicht geöffnet.")
    end
    if MS.LogLines and #MS.log > 0 then
        add("", "   Protokoll (ohne Namen und Text):")
        for _, l in ipairs(MS.LogLines(12)) do add("", "     " .. l) end
    end
end)

-- Karte (6.20.0.0): Eingaenge im Bestand, ob der Client Kontinent und
Check("Minikarte", function(add)
    local MM = WeintCodex.UIMinimap
    if MM and MM.DiagLines then
        for _, l in ipairs(MM.DiagLines()) do add("", l) end
    elseif MM and MM.WhereLine then add("", MM.WhereLine()) end
end)

-- eigene Eingaenge kennt.
Check("Karte", function(add)
    local ME = WeintCodex.UIMapEntrances
    if not ME then
        add(SC.OPEN, "Karte nicht geladen.")
        return
    end
    local active = ME.Active()
    add(active and SC.OK or SC.OPEN, active and "Instanzeingänge an" or "Instanzeingänge aus (Welt & Karte → Karte)")
    for _, line in ipairs(ME.StatusLines()) do add("", "   " .. line) end
    local MK = WeintCodex.UIMapMarks
    if MK then
        local sp, cr = MK.Wants("spirit"), MK.Wants("crossing")
        add((sp or cr) and SC.OK or SC.OPEN, "Geistheiler " .. (sp and "an" or "aus") .. " · Übergänge " .. (cr and "an" or "aus"))
        for _, line in ipairs(MK.StatusLines()) do add("", "   " .. line) end
    end
    local MR = WeintCodex.UIMapReveal
    if MR then
        add(MR.Active() and SC.OK or SC.OPEN, MR.Active() and "Ganze Karte an" or "Ganze Karte aus")
        for _, line in ipairs(MR.StatusLines()) do add("", "   " .. line) end
    end
end)

-- Feuer (6.21.1.0): kommt die eigene Summe offen oder geheim?
Check("Raus da", function(add)
    local FA = WeintCodex.UIFireAlarm
    if not FA then add(SC.OPEN, "Warnton nicht geladen.") return end
    add(FA.Active() and SC.OK or SC.OPEN, FA.Active() and "Warnton an" or "Warnton aus (Kampf & Gruppe → Raus da)")
    for _, line in ipairs(FA.StatusLines()) do add("", "   " .. line) end
end)

-- Suche wechseln (6.22.0.0): darf ein Addon die Suche selbst setzen?
Check("Sammeln", function(add)
    local GT = WeintCodex.UIGatherTrack
    if not GT then add(SC.OPEN, "Suche wechseln nicht geladen.") return end
    local bad = GT.stopped or GT.stats.blocked > 0
    add(bad and SC.BAD or (GT.Active() and SC.OK or SC.OPEN),
        GT.Active() and "Kräuter/Erz wechseln an" or "Kräuter/Erz wechseln aus (Welt & Karte → Sammeln)")
    for _, line in ipairs(GT.StatusLines()) do add("", "   " .. line) end
end)

-- Talentplan (1.2.0.5): kennt der Client unsere Talente, darf WeintCodex vormerken?
Check("Talentplan", function(add)
    local TB = WeintCodex.UITalentBuilds
    if not (TB and TB.CheckLines) then add(SC.OPEN, "nicht geladen") return end
    local lines, good = TB.CheckLines()
    add(good and SC.OK or SC.BAD, lines[1])
    if lines[2] then add("", "   " .. lines[2]) end
end)

-- Quests automatisch (1.1.52.0): was geschah, und warum zuletzt nichts.
Check("Quests automatisch", function(add)
    local EV = WeintCodex.UIEveryday
    if not EV then add(SC.OPEN, "Nicht geladen.") return end
    local q = EV.quest
    add(q.stuck > 0 and SC.BAD or q.accepted + q.turned > 0 and SC.OK or SC.OPEN,
        q.accepted + q.turned > 0 and "Hat in dieser Sitzung gehandelt" or "In dieser Sitzung noch nichts angenommen oder abgegeben")
    for _, line in ipairs(EV.QuestLines()) do add("", "   " .. line) end
end)

-- Passende Faehrte (1.1.49.0): nennt Forever die Art des Gegners im Kampf?
Check("Passende Fährte", function(add)
    local TF = WeintCodex.UITrackFit
    if not TF or not TF.IsHunter() then add(SC.OPEN, "Nur für Jäger.") return end
    -- 1.1.51.0: verschluesselt ist kein Fehler mehr - das Feld uebernimmt das Spiel.
    add(TF.stats.failed > 0 and SC.BAD or TF.stats.open + TF.stats.secret > 0 and SC.OK or SC.OPEN,
        TF.stats.open + TF.stats.secret > 0 and "Art des Gegners abgefragt"
            or "Noch nichts gemessen – im Dungeon einen Gegner anvisieren")
    for _, line in ipairs(TF.StatusLines()) do add("", "   " .. line) end
end)

-- Sammel-Atlas (6.82.0.0): sieht die Erkennung eine Beutequelle (GUID) oder
-- wenigstens das Ziel des Sammelzaubers? Ungemessen auf Forever.
Check("Sammel-Atlas", function(add)
    local GA = WeintCodex.UIGatherAtlas
    if not GA then add(SC.OPEN, "Sammel-Atlas nicht geladen.") return end
    local L = GA.last
    local seen = L.spell and (L.objectID or L.target)
    add(GA.Active() and (L.spell and (seen and SC.OK or SC.BAD) or SC.OPEN) or SC.OPEN,
        GA.Active() and (L.spell and (L.objectID and "Erkennung: Beutequelle mit Objektnummer gesehen"
            or L.target and "Erkennung: nur das Ziel des Zaubers (keine Objektnummer)"
            or "Erkennung: weder Beutequelle noch Ziel") or "Sammel-Atlas an – einmal sammeln, dann wieder prüfen")
            or "Sammel-Atlas aus (Welt & Karte → Sammeln)")
    for _, line in ipairs(GA.StatusLines()) do add("", "   " .. line) end
end)

-- Bestenliste der Flugspiele (6.89.0.0): WCFG, nur Gilde.
Check("Flugspiele: Bestenliste", function(add)
    local FG = WeintCodex.UIFlightGames
    if not (FG and FG.StatusLines) then add(SC.OPEN, "Flugspiele nicht geladen.") return end
    add(FG.Sharing() and SC.OK or SC.OPEN, FG.Sharing() and "Bestenliste mit der Gilde teilen an"
        or "Bestenliste teilen aus (Welt & Karte → Flugspiele)")
    for _, line in ipairs(FG.StatusLines()) do add("", "   " .. line) end
end)

-- Abklingzeitmanager je Klasse (Layout "WeintCodex" ueber C_CooldownViewer)
Check("Abklingzeitmanager", function(add)
    local CS = WeintCodex.UICooldownSetup
    if not CS then add(SC.OPEN, "Einrichtung je Klasse nicht geladen.") return end
    local on = K.Get("reminders", "cdmClassSetup")
    local A = CS.Api()
    add(A and (on and SC.OK or SC.OPEN) or SC.BAD,
        on and "Je Klasse einrichten an" or "Je Klasse einrichten aus (Erinnerungen → Abklingzeitmanager)")
    for _, line in ipairs(CS.StatusLines()) do add("", "   " .. line) end
end)

-- Buffzeiten aus Zaubern (ui/bufftimes.lua)
Check("Buffzeiten", function(add)
    local BT = WeintCodex.UIBuffTimes
    if not BT then add(SC.OPEN, "Buffzeiten nicht geladen.") return end
    local on = K.Get("reminders", "castTimes") ~= false
    add(on and SC.OK or SC.OPEN, on and "Buffzeiten aus Zaubern an" or "Buffzeiten aus Zaubern aus (Erinnerungen → Buffzeiten)")
    for _, line in ipairs(BT.StatusLines()) do add("", "   " .. line) end
end)

-- Bosskaempfe (1.10.0.0, ui/bossmod.lua): was das Spiel schickte.
Check("Bosskämpfe", function(add)
    local BM = WeintCodex.UIBossMod
    if not BM then add(SC.OPEN, "Bosskämpfe nicht geladen.") return end
    local s = BM.stats
    -- Zeitleiste kam, aber nie mit offener Dauer: dann gibt es keine Leisten.
    add((s.timeline > 0 and s.secret >= s.timeline) and SC.BAD or (s.encounters > 0 and SC.OK or SC.OPEN), BM.StatusLine())
    local BS = WeintCodex.UIBossShare
    if BS then add((BS.stats.taken > 0 or BS.stats.sent > 0) and SC.OK or SC.OPEN, BS.StatusLine()) end
    local GC = WeintCodex.UIGroupCDs
    if GC then add((GC.stats.taken > 0 or GC.stats.seen > 0) and SC.OK or SC.OPEN, GC.StatusLine()) end
    local HC = WeintCodex.HiddenChannels
    if HC then add(HC.Misplaced() and SC.OPEN or SC.OK, HC.StatusLine()) end
    local CM = WeintCodex.Comm
    if CM and CM.StatusLine then add(CM.stats.throttled > 0 and SC.BAD or SC.OK, CM.StatusLine()) end
end)

-- Reichen meine DoTs? (1.8.0.0, seit 1.0.16.0 Haken/Kreuz, ui/timetodie.lua)
Check("DoTs", function(add)
    local TD = WeintCodex.UITimeToDie
    if not TD then add(SC.OPEN, "Reichen meine DoTs nicht geladen.") return end
    local s = TD.stats
    -- Leiste mit geheimem Maximum abgelehnt: dann zeigt nichts.
    add((s.failed > 0 and s.shown == 0) and SC.BAD or (s.dots > 0 and SC.OK or SC.OPEN), TD.Report())
end)

-- Buffs im WeintCodex-Stil (6.37.0.0)
Check("Buffs", function(add)
    local BS = WeintCodex.UIBuffSkin
    if not BS then add(SC.OPEN, "Buff-Stil nicht geladen.") return end
    add(BS.Active() and SC.OK or SC.OPEN, BS.StatusLine())
end)

-- Schwungtimer des Spiels (6.38.1.0)
Check("Schwungtimer", function(add)
    local SW = WeintCodex.UISwingSkin
    if not SW then add(SC.OPEN, "Schwungtimer-Stil nicht geladen.") return end
    add(SW.state.found > 0 and SC.OK or SC.OPEN, SW.StatusLine())
end)

-- Ringe (6.40.0.0)
Check("Ringe", function(add)
    local RG = WeintCodex.UIRings
    if not RG then add(SC.OPEN, "Ringe nicht geladen.") return end
    add(RG.Active() and SC.OK or SC.OPEN, RG.StatusLine())
end)

-- Danke fuer Buffs (6.39.0.0)
Check("Danke", function(add)
    local TH = WeintCodex.UIThanks
    if not TH then add(SC.OPEN, "Danke für Buffs nicht geladen.") return end
    add(TH.Active() and SC.OK or SC.OPEN, TH.StatusLine())
end)

-- Haendlerfenster gross ziehen (6.38.0.0)
Check("Händler", function(add)
    local MS = WeintCodex.UIMerchantSize
    if not MS then add(SC.OPEN, "Händlerfenster nicht geladen.") return end
    add(MS.Active() and SC.OK or SC.OPEN, MS.StatusLine())
end)

-- Glitzern und Questhilfe (6.30.9.0 - fehlten bis dahin im Bericht)
Check("Glitzern", function(add)
    local SP = WeintCodex.UISparkles
    if not SP then add(SC.OPEN, "Glitzern nicht geladen.") return end
    local on = SP.LootActive() or SP.NodesActive()
    add(on and SC.OK or SC.OPEN, on and "Glitzern an" or "Glitzern aus (Welt & Karte → Glitzern)")
    for _, line in ipairs(SP.StatusLines()) do add("", "   " .. line) end
end)

Check("Questhilfe", function(add)
    local QH = WeintCodex.UIQuestHelper
    if not QH then add(SC.OPEN, "Questhilfe nicht geladen.") return end
    add(QH.Active() and SC.OK or SC.OPEN, QH.Active() and "Questhilfe an" or "Questhilfe aus (Welt & Karte → Questhilfe)")
    for _, line in ipairs(QH.StatusLines()) do add("", "   " .. line) end
end)

-- Bestand aller Charaktere (6.24.0.0)
Check("Bestand", function(add)
    local IV = WeintCodex.UIInventory
    if not IV then add(SC.OPEN, "Bestand nicht geladen.") return end
    add(IV.Active() and SC.OK or SC.OPEN, IV.Active() and "Bestand an" or "Bestand aus (Komfort → Bestand)")
    for _, line in ipairs(IV.StatusLines()) do add("", "   " .. line) end
end)

-- Gespraeche im Codex-Stil (6.23.0.0)
Check("Gespräche", function(add)
    local DL = WeintCodex.UIDialogue
    if not DL then add(SC.OPEN, "Gespräche nicht geladen.") return end
    add(DL.stats.failed > 0 and SC.BAD or (DL.Active() and SC.OK or SC.OPEN),
        DL.Active() and "Gespräche im Codex-Stil an" or "Gespräche im Codex-Stil aus (Handel & Gespräche → Gespräche)")
    for _, line in ipairs(DL.StatusLines()) do add("", "   " .. line) end
end)

Check("Berufe", function(add)
    local PTl = WeintCodex.ProfTools
    for _, l in ipairs(PTl and PTl.LinkLines and PTl.LinkLines() or {}) do add("", "   " .. l) end
    local PRO = WeintCodex.Professions
    if not (PRO and PRO.Skills) then
        add(SC.OPEN, "Berufe-Seite nicht geladen.")
        return
    end
    local skills, answered = PRO.Skills()
    local names = {}
    for key, s in pairs(skills) do
        names[#names + 1] = PRO.ProfName(key) .. " " .. s.rank .. (s.max and ("/" .. s.max) or "")
    end
    table.sort(names)
    if #names > 0 then
        add(SC.OK, "Fertigkeit gelesen: " .. table.concat(names, ", ") .. ".")
    elseif answered then
        add(SC.OPEN, "Der Client nennt keinen Beruf – keiner gelernt?")
    else
        add(SC.BAD, "Fertigkeit nicht lesbar – die Seite zeigt Rezepte nur nach Rängen.")
    end
    local function has(f) return type(f) == "function" and "ja" or "nein" end
    add("", "   GetProfessions: " .. has(_G.GetProfessions) .. " · GetSkillLineInfo: " .. has(_G.GetSkillLineInfo))
    local ts = _G.C_TradeSkillUI
    add("", "   C_TradeSkillUI.GetAllRecipeIDs: " .. has(type(ts) == "table" and ts.GetAllRecipeIDs or nil)
        .. " · GetTradeSkillRecipeLink: " .. has(_G.GetTradeSkillRecipeLink)
        .. " · GetCraftRecipeLink: " .. has(_G.GetCraftRecipeLink))
    local mem = PRO.Memory and PRO.Memory()
    local scanned, known = {}, 0
    for key in pairs(mem and mem.scanned or {}) do scanned[#scanned + 1] = PRO.ProfName(key) end
    for _ in pairs(mem and mem.known or {}) do known = known + 1 end
    table.sort(scanned)
    if #scanned > 0 then
        add("", "   Aus dem Berufsfenster gemerkt: " .. table.concat(scanned, ", ") .. " (" .. known .. " Rezepte)")
    else
        add("", "   Noch kein Berufsfenster gelesen – einmal öffnen (Rezepte), dann wiederholen")
    end
    local ls = PRO.lastScan
    if ls then
        add("", "   Letzter Blick ins Berufsfenster: " .. ls.ids .. " Nummern vom Client (" .. (#ls.via > 0 and table.concat(ls.via, ", ") or "keine Abfrage")
            .. "), " .. ls.matched .. " im Bestand, " .. ls.count .. " gelernt")
        if ls.ids > 0 and ls.matched == 0 then
            add(SC.BAD, "Die Rezeptnummern des Clients passen nicht zum Bestand – „gelernt“ bleibt unbekannt.")
        end
    else
        add("", "   Seit dem Laden kein Blick ins Berufsfenster")
    end
    local evs = {}
    for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "CRAFT_SHOW", "NEW_RECIPE_LEARNED" }) do
        evs[#evs + 1] = e .. " " .. ((PRO.eventCount and PRO.eventCount[e]) or 0)
    end
    add("", "   Ereignisse seit dem Laden: " .. table.concat(evs, " · "))
end)

Check("Speicherbedarf", function(add)
    local kb = K.AddonKB and K.AddonKB()
    if type(kb) == "number" then
        add(SC.OK, string.format("WeintCodex belegt gerade %.1f MB (Schwankung ist normal; /wcui speicher misst je Teil).", kb / 1024))
    else
        add(SC.OPEN, "Speicher nicht messbar.")
    end
end)

-- Der Kopf: Fassung, Client, Lage. Dann jede Pruefung, dann die Summe.
function SC.Run()
    local out = {}
    local v, build, date, toc
    if type(_G.GetBuildInfo) == "function" then v, build, date, toc = _G.GetBuildInfo() end
    out[1] = string.format("WeintCodex %s · Client %s (Build %s, %s, TOC %s)", tostring(WeintCodex.Version),
        Show(v), Show(build), Show(date), Show(toc))
    local class = _G.UnitClass and select(2, _G.UnitClass("player"))
    local level = _G.UnitLevel and _G.UnitLevel("player")
    local combat = _G.InCombatLockdown and K.Bool(_G.InCombatLockdown(), false)
    local group = (_G.IsInRaid and K.Bool(_G.IsInRaid(), false) and "Schlachtzug")
        or (_G.IsInGroup and K.Bool(_G.IsInGroup(), false) and "Gruppe") or "allein"
    out[2] = string.format("%s Stufe %s · %s · %s · Oberfläche %s", Show(class), Show(level), group,
        combat and "im Kampf" or "außer Kampf", (K.UIEnabled and K.UIEnabled()) and "an" or "aus")
    out[3] = ""
    local bad, open = 0, 0
    for _, c in ipairs(CHECKS) do
        local function add(mark, text)
            if mark == SC.BAD then bad = bad + 1 elseif mark == SC.OPEN then open = open + 1 end
            -- Folgezeilen (ohne Stand) stehen eingerueckt unter ihrer Pruefung.
            out[#out + 1] = mark == "" and text or (mark .. " " .. c.name .. ": " .. text)
        end
        local ok, err = pcall(c.fn, add)
        if not ok then add(SC.BAD, "Prüfung selbst scheiterte – " .. tostring(err)) end
    end
    out[#out + 1] = ""
    out[#out + 1] = string.format("Summe: %d Befunde [!], %d offen [?].", bad, open)
    SC.last = { bad = bad, open = open }
    return out
end

-- /wcui speicher: interne Tabellen dieser Datei (1.0.8.27).
WeintCodex.Hold("ui/selfcheck.lua", function() return { CHECKS = CHECKS, THREAT_FIELDS = THREAT_FIELDS, threatVals = threatVals } end)
