--------------------------------------------------
-- WeintCodex :: Schlachtzüge
--
-- Was es zu einem Schlachtzug zu sagen gibt - und was nicht.
--
-- DIE UNTERNAVIGATION IST DER BAUM, NICHT DIE SEITE. Links stehen die
-- drei Schlachtzüge, und unter dem ausgewählten eingerückt seine
-- Bosse. Wer hinsieht, liest beide Antworten auf "wo bin ich?"
-- gleichzeitig und dauerhaft: in welcher Instanz, an welchem Boss.
--
-- Bis 5.1.0.0 stand die Bossliste im Inhaltsbereich, und Hyjal
-- Summits dreizehn Bosse passten dort nicht hinein - die Liste bekam
-- ein Bildlauffeld. Das war zweimal falsch: eine Liste, die man
-- ohnehin links braucht, noch einmal in der Mitte zu zeigen, und dann
-- ausgerechnet die Mitte scrollen zu lassen. Jetzt zeigt die Mitte
-- den AUSGEWÄHLTEN Boss - also das, wofür links kein Platz ist.
--
-- VIER BESTÄNDE, die diese Seite auseinanderhält:
--
--   1. DIE BOSSLISTE (data/raids.lua). Fehlt sie, steht "noch nicht
--      bekannt" - nicht "0 Bosse", nicht "0/0 gelegt". Ist sie da,
--      steht ihre HERKUNFT daneben: eine vorläufige Liste, die sich
--      als feststehend ausgibt, wäre genau der Fehler, den die leere
--      Liste vermieden hat.
--   2. DER LOCKOUT (Server). Eine echte Auskunft, unabhängig von der
--      Bossliste.
--   3. DER FORTSCHRITT (modules/encounter_tracking.lua). Gelegt oder
--      offen, je Boss - links als Statuspunkt am Bosseintrag.
--   4. DIE ROLLEN-TIPPS DES BOTS (SavedData.bossData, über
--      WCIMPORT:BOSS). Was Tank, Heiler und Schadensausteiler an
--      einem Boss zu tun haben, weiss dieses Addon aus genau einer
--      Quelle. Die Mechaniken von Forever sind nicht veröffentlicht,
--      und WeintCodex denkt sich keine aus. Siehe
--      modules/rolepanel.lua.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.RaidPages = {}

local C = WeintCodex.Colors

local page         = nil
local rows         = {}
local selectedId   = nil
local selectedBoss = nil

-- Schutz gegen Selbstaufruf: der Baum wird neu gebaut, und das
-- Wiederherstellen der Auswahl klickt einen Eintrag an - dessen
-- onClick würde sonst denselben Aufbau erneut anstossen.
local building = false

local function ClearRows()
    for _, row in ipairs(rows) do row:Hide() end
    wipe(rows)
end

--------------------------------------------------
-- Bossnotizen des Bots ohne Zuordnung
--------------------------------------------------
-- SavedData.bossData[<Bossname>] ist nach Bossnamen abgelegt und
-- kennt keine Instanz. Mit Bosslisten lässt sich der grösste Teil
-- davon zuordnen - was übrig bleibt, gehört zu einem Boss, den keine
-- unserer Listen führt (ein Dungeonboss, ein Boss aus einem neueren
-- Build). Diese Reste stehen gesammelt im Detailbereich, statt sie
-- einem Schlachtzug zuzuschlagen, zu dem sie vielleicht nicht gehören.

local function UnassignedBossNotes()
    local sd   = WeintCodex.SavedData
    local data = sd and sd.bossData
    if type(data) ~= "table" then return {} end

    local assigned = {}
    for _, raid in ipairs(WeintCodex.RaidData.All()) do
        for _, boss in ipairs(raid.bosses or {}) do
            for _, n in ipairs({ boss.name, boss.en or boss.name, boss.alt or boss.name, boss.was or boss.name }) do assigned[n] = true end
        end
    end
    for _, dungeon in ipairs((WeintCodex.DungeonData
            and WeintCodex.DungeonData.AllInstances()) or {}) do
        for _, boss in ipairs(dungeon.bosses or {}) do
            assigned[boss.name] = true
        end
    end

    local out = {}
    for name in pairs(data) do
        if not assigned[name] then out[#out + 1] = name end
    end
    table.sort(out)
    return out
end

--------------------------------------------------
-- Seite
--------------------------------------------------

local function BuildPage()
    if page then return page end

    local cp = WeintCodex.ContentPanel
    local f  = CreateFrame("Frame", nil, cp)
    f:SetAllPoints(cp)

    page = f
    return f
end

local function Lockout(raid)
    local lockouts = WeintCodex.EncounterTracking
        and WeintCodex.EncounterTracking.SavedLockouts
        and WeintCodex.EncounterTracking.SavedLockouts() or {}
    return lockouts[raid.id]
end

--------------------------------------------------
-- Detailbereich: der Schlachtzug selbst
--------------------------------------------------

-- "09.12.2026" -> liegt der Tag schon hinter uns? nil = nicht lesbar.
local function Opened(raid)
    local d, m, y = tostring(raid.opensAt or ""):match("^(%d+)%.(%d+)%.(%d+)$")
    if not d or not (_G.time and _G.date) then return nil end
    return _G.date("%Y%m%d") >= string.format("%04d%02d%02d", tonumber(y), tonumber(m), tonumber(d))
end

local function InstanceInspector(raid, lock)
    local known  = WeintCodex.RaidData.HasBosses(raid)
    local source = WeintCodex.RaidData.BossSourceLabel(raid)

    local bossValue, bossColor
    if not known then
        bossValue, bossColor = "noch nicht bekannt", "textFaint"
    elseif source then
        -- Die Zahl steht da, aber nicht allein: "8 (gesammelt)" ist
        -- eine andere Aussage als "8" (10.12.2026: seit dem Start der
        -- Schlachtzüge von Spielern gesammelt, nicht mehr vorläufig).
        bossValue, bossColor = WeintCodex.RaidData.CountText(raid) .. " (gesammelt)", "textNormal"
    else
        bossValue, bossColor = WeintCodex.RaidData.CountText(raid), "textNormal"
    end

    local blocks = {
        { type = "header", text = "Schlachtzug" },
        { type = "rows", rows = {
            { label = "Gruppengröße", value = raid.size .. " Spieler" },
            { label = "Inhalt",       value = raid.release or "—" },
            { label = Opened(raid) and "Offen seit" or "Öffnet", value = raid.opensAt or "—" },
            { label = "Bosse",        value = bossValue, valueColor = bossColor },
            { label = "Diese Woche",
              value = lock and "ID gespeichert" or "keine ID",
              valueColor = lock and "warningBright" or "textFaint" },
        }},
    }

    -- 1.1.45.0: Ruf und Zugang - was die Bosse verlangen und wo es ihn gibt.
    for _, b in ipairs(WeintCodex.RaidRep and WeintCodex.RaidRep.InstanceBlocks(raid) or {}) do
        blocks[#blocks + 1] = b
    end

    if source then
        blocks[#blocks + 1] = { type = "card",
            title    = "Woher die Bossliste stammt",
            subtitle = source,
            lines    = {
                "Namen und Reihenfolge stehen so in den",
                "Daten des Spiels, alles andere haben",
                "Spieler seit dem Start gesammelt.",
            },
        }
    end

    blocks[#blocks + 1] = { type = "divider" }

    for _, block in ipairs(WeintCodex.RolePanel.InstanceBlocks(raid)) do
        blocks[#blocks + 1] = block
    end

    local notes = UnassignedBossNotes()
    if #notes > 0 then
        blocks[#blocks + 1] = { type = "divider" }
        blocks[#blocks + 1] = { type = "header", text = "Notizen ohne Zuordnung" }
        blocks[#blocks + 1] = { type = "card", lines = {
            "Importierte Bossnotizen zu Namen, die in",
            "keiner unserer Listen stehen.",
        }}
        for _, name in ipairs(notes) do
            blocks[#blocks + 1] = { type = "text", text = "• " .. name,
                color = "textMuted", size = 12 }
        end
    end

    return blocks
end

--------------------------------------------------
-- Die Instanz: Lockout, Aufstellung, Wegweiser
--------------------------------------------------

-- Dein Stand (1.1.29.0) - dieselbe Bauart wie auf der Dungeonseite: Siege
-- dieses Charakters, dieser Lauf, Wunschliste. Unbekanntes fehlt.
-- Die ID dieser Woche als Zeile. "Keine" ist eine echte Aussage: der Server
-- hat geantwortet und nichts gemeldet.
local function LockText(lock)
    if not lock then return "keine gespeicherte ID" end
    local t = "gespeicherte ID"
    if lock.difficulty and lock.difficulty ~= "" then t = t .. "  ·  " .. lock.difficulty end
    if lock.reset and lock.reset > 0 then
        local hours = math.floor(lock.reset / 3600)
        t = t .. "  ·  läuft in " .. (hours >= 24 and (math.floor(hours / 24) .. " Tagen") or (hours .. " Stunden")) .. " ab"
    end
    return t
end

function WeintCodex.RaidPages.Standing(raid, lock)
    local out = {}
    out[1] = { label = "Diese Woche", value = LockText(lock), tone = lock and "accentBright" or nil }
    local access = WeintCodex.RaidRep and WeintCodex.RaidRep.AccessLine(raid.id)
    if access then out[2] = access end
    local bosses = raid.bosses or {}
    local BM, LB, DM, DR = WeintCodex.UIBossMod, WeintCodex.LootBook, WeintCodex.UIDungeonMap, WeintCodex.UIDungeonRun
    local run = DR and raid.instance and DR.Count(raid.instance) or 0
    if run > 0 then
        out[#out + 1] = { label = "Diese ID", value = run .. " von " .. #bosses .. " Bossen besiegt", tone = "successBright" }
    end
    if BM and BM.TallyOf and #bosses > 0 then
        local had, kills, wipes = 0, 0, 0
        for _, b in ipairs(bosses) do
            local t = BM.TallyOf("c:" .. raid.id .. "/" .. b.id)
            if t then
                if (t.k or 0) > 0 then had, kills = had + 1, kills + t.k end
                wipes = wipes + (t.w or 0)
            end
        end
        if had + wipes > 0 then
            out[#out + 1] = { label = "Bisher", value = had .. " von " .. #bosses .. " Bossen  ·  " .. kills .. (kills == 1 and " Sieg" or " Siege")
                .. (wipes > 0 and ("  ·  " .. wipes .. (wipes == 1 and " Wipe" or " Wipes")) or "") }
        else
            out[#out + 1] = { label = "Bisher", value = "noch kein Kampf aufgezeichnet" }
        end
    end
    -- 1.2.0.0: fruehere Laeufe mit Zeiten (ui/splits.lua).
    local SP = WeintCodex.UISplits
    local runs = SP and raid.instance and SP.Standing(raid.instance)
    if runs then out[#out + 1] = runs end
    if LB and LB.IsWished and DM and DM.LootOf then
        local n, names = 0, {}
        for _, b in ipairs(bosses) do
            local here = 0
            for _, e in ipairs(DM.LootOf(raid.id, b.id)) do if LB.IsWished(e[1]) then here = here + 1 end end
            n = n + here
            if here > 0 and #names < 3 then names[#names + 1] = b.name end
        end
        if n > 0 then
            out[#out + 1] = { label = "Wunschliste", value = n .. (n == 1 and " Gegenstand" or " Gegenstände") .. " bei " .. table.concat(names, ", "), tone = "gold" }
        end
    end
    local tips = WeintCodex.RolePanel.TipsSummary(raid)
    if tips and WeintCodex.Roles.TipsAllowed() and WeintCodex.Roles.TippedBossCount(raid) > 0 then
        out[#out + 1] = { label = "Vom Bot", value = tips }
    end
    out[#out + 1] = { label = "Gruppe", value = raid.size .. " Spieler  ·  Verteilung der Rollen nicht bekannt" }
    return out
end

-- 1.1.48.0: die Breite, die der Inhalt nach dem Zeichnen hat. Beim ersten
-- Oeffnen ist der Detailbereich noch zu (er kommt erst mit SetInspector),
-- und die Seite rechnete mit seinen 372 px zu viel.
local function PageWidth(f)
    local w = tonumber(f:GetWidth()) or 600
    if WeintCodex.IsCompact and WeintCodex.IsCompact() then return w end
    local M, host = WeintCodex.Metrics, WeintCodex.ContentHost
    local hw = host and tonumber(host:GetWidth())
    if hw and hw - w < M.DETAIL_W then w = w - (M.DETAIL_W + M.DETAIL_GAP + M.PAD_X) end
    return math.max(300, w)
end
WeintCodex.RaidPages.PageWidth = PageWidth

local function DrawInstance(f, raid)
    ClearRows()

    local PAD_X = WeintCodex.Metrics.PAD_X
    local PAD_Y = WeintCodex.Metrics.PAD_Y
    local GAP   = WeintCodex.Metrics.GAP

    local lock   = Lockout(raid)
    local known  = WeintCodex.RaidData.HasBosses(raid)
    local source = WeintCodex.RaidData.BossSourceLabel(raid)

    --------------------------------------------------
    -- Kopf
    --------------------------------------------------

    local stats = {
        { key = "size", label = "Gruppe", value = raid.size, tone = "textNormal" },
    }

    -- Die Bosszahl steht NUR da, wenn sie bekannt ist. Eine 0 wäre
    -- keine leere Auskunft, sondern eine falsche.
    if known then
        stats[#stats + 1] = { key = "bosses", label = "Bosse",
            value = WeintCodex.RaidData.CountText(raid), tone = "textNormal" }
    end

    -- Die Unterzeile trägt die Einschränkung, nicht das Kleingedruckte
    -- im Detailbereich: wer die Bosszahl im Kopf liest, liest die
    -- Herkunft im selben Blick.
    local sub, subColor
    if not known then
        sub, subColor = "Bosse noch nicht bekannt", "textFaint"
    elseif source then
        sub, subColor = source, "warningBright"
    else
        sub, subColor = WeintCodex.RolePanel.TipsSummary(raid) or "", "textMuted"
    end

    local head = WeintCodex.PageHead(f, {
        eyebrow   = raid.release or "Schlachtzug",
        title     = raid.name,
        titleSize = 28,
        sub       = sub,
        subColor  = subColor,
        height    = 92,
        stats     = stats,
    })
    rows[#rows + 1] = head

    local y = -(PAD_Y + 92)

    --------------------------------------------------
    -- Was die letzten Bosse verlangen (1.1.45.0)
    --------------------------------------------------
    -- Nur wo ein Schlachtzug Ruf braucht (data/raidrep.lua). Damit die Karte
    -- der Instanz darunter Platz behaelt, steht die ID dieser Woche seitdem
    -- als Zeile in "Dein Stand" und nicht mehr in einer eigenen Flaeche.

    local fw = PageWidth(f)
    local RR = WeintCodex.RaidRep
    if RR then
        local repCard, repH = RR.Card(f, raid, fw - 2 * PAD_X)
        if repCard then
            repCard:SetPoint("TOPLEFT",  f, "TOPLEFT",   PAD_X, y)
            repCard:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD_X, y)
            rows[#rows + 1] = repCard
            y = y - repH - GAP
        end
    end

    --------------------------------------------------
    -- Aufstellung
    --------------------------------------------------

    -- 1.1.29.0: solange die Plaetze je Rolle unbekannt sind, sagte die Karte
    -- dreimal "Plätze unbekannt" (die Talentbaeume nennt der Bereich rechts).
    -- Stattdessen: dein Stand in diesem Schlachtzug.
    local roleCard, roleH
    if WeintCodex.Roles.Frame(raid.size) then
        roleCard, roleH = WeintCodex.RolePanel.Card(f, raid)
    else
        local list = WeintCodex.RaidPages.Standing(raid, lock)
        local inner = math.max(120, fw - 2 * PAD_X - 40)
        roleCard = WeintCodex.CreateSurface(f, { tone = lock and "accent" or "plain", radius = 14, backdrop = "bgDark", height = 60 })
        local eb = WeintCodex.Eyebrow(roleCard, "Dein Stand", { color = "textFaint", size = 10 })
        eb:SetPoint("TOPLEFT", roleCard, "TOPLEFT", 20, -14)
        local box = CreateFrame("Frame", nil, roleCard)
        box:SetPoint("TOPLEFT", roleCard, "TOPLEFT", 20, -36)
        box:SetPoint("BOTTOMRIGHT", roleCard, "BOTTOMRIGHT", -20, 4)
        -- Hoehe aus den gezeichneten Zeilen: eine umgebrochene braucht mehr.
        roleH = 40 - WeintCodex.DungeonPages.DrawStanding(box, 0, list, inner)
        roleCard:SetHeight(roleH)
    end
    roleCard:SetPoint("TOPLEFT",  f, "TOPLEFT",   PAD_X, y)
    roleCard:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD_X, y)
    rows[#rows + 1] = roleCard

    y = y - roleH - GAP

    --------------------------------------------------
    -- Der Wegweiser bzw. der Leerzustand
    --------------------------------------------------

    local hint = WeintCodex.CreateSurface(f, {
        tone = "plain", radius = 14, backdrop = "bgDark",
    })
    hint:SetPoint("TOPLEFT",     f, "TOPLEFT",      PAD_X, y)
    hint:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -PAD_X, PAD_Y)
    rows[#rows + 1] = hint

    local hintTitle = hint:CreateFontString(nil, "OVERLAY")
    hintTitle:SetFont(WeintCodex.Fonts.sansSemi, 14, "")
    hintTitle:SetPoint("TOPLEFT", hint, "TOPLEFT", 20, -16)
    hintTitle:SetTextColor(C.textBright[1], C.textBright[2], C.textBright[3])
    hintTitle:SetText("Bosse")

    -- 1.1.10.0: die Karte des Schlachtzugs (data/raidmaps.lua) auch von hier.
    local DM = WeintCodex.UIDungeonMap
    if DM and DM.HasInstance and DM.HasInstance(raid.instance) then
        local mapBtn = WeintCodex.CreateButton(hint, { text = "Karte öffnen", kind = "secondary", height = 26,
            tooltip = "Öffnet die Weltkarte mit der Karte dieses Schlachtzugs darüber – auch von außerhalb.",
            onClick = function() DM.ShowInstance(raid.instance) end })
        if DM.AttachOpen then DM.AttachOpen(mapBtn, raid.instance) end
        mapBtn:SetWidth(140)
        mapBtn:SetPoint("TOPRIGHT", hint, "TOPRIGHT", -16, -10)
    end

    local hintText, hintNote
    if known then
        hintText = (#raid.bosses == 1 and "Der Boss steht links in der Spalte. Ein Klick darauf "
            or (#raid.bosses .. " Bosse stehen links in der Spalte. Ein Klick auf einen davon "))
            .. "zeigt hier, was für Tank, Heiler und "
            .. "Schadensausteiler zu beachten ist."
        hintNote = source
    else
        -- Der ehrliche Leerzustand. Er sagt, WARUM nichts da ist und
        -- ab wann etwas da sein wird.
        hintText = "Welche Bosse in " .. raid.name .. " stehen, ist noch nicht "
            .. "bekannt – auch seit dem Start hat niemand eine Liste gesammelt. "
            .. "WeintCodex trägt sie nach, sobald sie feststehen, und "
            .. "erfindet sie bis dahin nicht."
        hintNote = "Schlachtzüge öffnen am " .. (raid.opensAt or "—")
    end

    local hintLbl = WeintCodex.Label(hint, hintText,
        { color = "textMuted", size = 13 })
    hintLbl:SetPoint("TOPLEFT",  hint, "TOPLEFT",   20, -50)
    hintLbl:SetPoint("TOPRIGHT", hint, "TOPRIGHT", -20, -50)

    if hintNote then
        local note = WeintCodex.Eyebrow(hint, hintNote,
            { color = "textFaint", size = 10 })
        note:SetPoint("TOPLEFT", hintLbl, "BOTTOMLEFT", 0, -14)
    end

    -- 1.1.29.0: die Karte mit den Bossen gleich hier; hoechstens so gross, wie
    -- die Flaeche es hergibt (die Seite rollt nicht). Zu wenig Platz: keine.
    if DM and DM.Preview and raid.instance then
        local w, h = fw, tonumber(f:GetHeight())
        if w and h then
            local top = 122
            local map = DM.Preview(hint, raid.instance, w - 2 * PAD_X - 40, h + y - PAD_Y - top - 12, function(_, bossId)
                WeintCodex.RaidPages.Select(raid.id, bossId)
            end)
            if map then map:SetPoint("TOPLEFT", hint, "TOPLEFT", 20, -top) end
        end
    end

    WeintCodex.Navigation.SetInspector(InstanceInspector(raid, lock))
end

--------------------------------------------------
-- Ein Boss: die drei Rollen
--------------------------------------------------

local function DrawBoss(f, raid, boss, index)
    ClearRows()

    local PAD_Y = WeintCodex.Metrics.PAD_Y
    local GAP   = WeintCodex.Metrics.GAP

    local status = WeintCodex.EncounterTracking
        and WeintCodex.EncounterTracking.GetStatus
        and WeintCodex.EncounterTracking.GetStatus(raid.id, boss.id)

    local source = WeintCodex.RaidData.BossSourceLabel(raid)

    local sub = source or ((status and status.cleared) and "Diese Woche gelegt" or "Noch offen")
    local subColor = source and "warningBright"
        or ((status and status.cleared) and "successBright" or "textFaint")
    -- 1.1.45.0: hinter der Tuer - das geht der Herkunft vor (sie steht rechts).
    local RR = WeintCodex.RaidRep
    if RR then
        local locked, have = RR.Locked(raid.id, boss.id)
        if locked then
            sub = have == true and "Hinter der Tür – deine Brosche öffnet sie"
                or ("Hinter der Tür – nur mit der " .. RR.ItemName(RR.Get(raid.id).key))
            subColor = have == true and "successBright" or "warningBright"
        end
    end

    local head = WeintCodex.PageHead(f, {
        eyebrow   = raid.name,
        title     = boss.name or "?",
        titleSize = 26,
        sub       = sub,
        subColor  = subColor,
        height    = 86,
        stats     = {
            { key = "pull", label = "Pull",
              -- 1.1.18.0: ein optionaler Boss hat keinen Platz - "optional"
              -- statt einer erfundenen Nummer; gezaehlt wird gegen die
              -- Pflichtbosse.
              value = boss.optional and "optional"
                  or ((boss.order or index) .. "/" .. (WeintCodex.RaidData.CountBosses(raid))),
              tone = "textNormal" },
        },
    })
    rows[#rows + 1] = head

    local y = -(PAD_Y + 86) - (GAP - 8)

    local cards = WeintCodex.RolePanel.BossCards(f, y, raid, boss)
    for _, card in ipairs(cards) do rows[#rows + 1] = card end

    -- Der Zugang gehoert gleich hinter die Kopfzeilen des Bosses.
    local blocks = WeintCodex.RolePanel.BossBlocks(raid, boss)
    local at = 3
    for _, b in ipairs(RR and RR.BossBlocks(raid, boss) or {}) do
        table.insert(blocks, math.min(at, #blocks + 1), b)
        at = at + 1
    end
    WeintCodex.Navigation.SetInspector(blocks)
end

--------------------------------------------------
-- Der Baum links
--------------------------------------------------
-- Instanzen auf der ersten, die Bosse des AUSGEWÄHLTEN Schlachtzugs
-- auf der zweiten Ebene. Nur die des ausgewählten: alle einundzwanzig
-- gleichzeitig wären wieder eine Spalte, die scrollen müsste - und
-- Bosse eines Schlachtzugs, in dem man gerade nicht steckt, beantworten
-- keine Frage.

local function BuildTree(f)
    building = true

    local raids  = WeintCodex.RaidData.All()
    local items  = {}
    local active = 1

    -- Ohne Auswahl der erste Schlachtzug: irgendeine Seite muss
    -- aufgeschlagen sein, und die Spalte soll nicht leer wirken.
    local current = WeintCodex.RaidData.Get(selectedId) or raids[1]
    selectedId = current and current.id or nil

    for _, raid in ipairs(raids) do
        items[#items + 1] = {
            label   = raid.name,
            status  = raid.size .. "er",
            onClick = function()
                local changed = (selectedId ~= raid.id)
                selectedId   = raid.id
                selectedBoss = nil
                WeintCodex.SetBreadcrumb("Schlachtzüge", raid.name)
                DrawInstance(f, raid)
                -- Der Baum ändert sich: die Bosse hängen unter dem
                -- ausgewählten Schlachtzug.
                if changed and not building then BuildTree(f) end
            end,
        }

        if current and raid.id == current.id and not selectedBoss then
            active = #items
        end

        if current and raid.id == current.id then
            for index, boss in ipairs(raid.bosses or {}) do
                local st = WeintCodex.EncounterTracking
                    and WeintCodex.EncounterTracking.GetStatus
                    and WeintCodex.EncounterTracking.GetStatus(raid.id, boss.id)
                local locked, have = false, nil
                if WeintCodex.RaidRep then locked, have = WeintCodex.RaidRep.Locked(raid.id, boss.id) end

                items[#items + 1] = {
                    label  = boss.name,
                    indent = true,
                    -- Leerer Punkt heisst "offen", nicht "unbekannt
                    -- ob offen" - der Lockout beantwortet das.
                    dot    = (st and st.cleared) and "success" or nil,
                    -- 1.1.45.0: "Brosche", solange du sie nicht (sicher) hast.
                    mark   = (locked and have ~= true and "Brosche")
                        or (WeintCodex.Roles.HasTips(boss.name) and "Tipps") or nil,
                    markColor = "textMuted",
                    onClick = function()
                        selectedBoss = boss.id
                        WeintCodex.SetBreadcrumb("Schlachtzüge", raid.name, boss.name)
                        DrawBoss(f, raid, boss, index)
                    end,
                }

                if selectedBoss == boss.id then active = #items end
            end
        end
    end

    WeintCodex.Navigation.BuildSidebar("Schlachtzüge", items)
    WeintCodex.Navigation.ActivateIndex(active)

    building = false
end

--------------------------------------------------
-- Von aussen auf einen Schlachtzug oder Boss zeigen
--------------------------------------------------
-- Gebraucht von der globalen Suche: wer dort "Sonya Darkhallow"
-- eingibt, will bei Sonya Darkhallow landen und nicht auf der
-- Schlachtzugseite, die gerade irgendetwas anderes aufgeschlagen hat.
--
-- Setzt nur die Auswahl. Der Aufruf danach (GoToTab) oeffnet die
-- Seite, und die baut ihren Baum damit auf. Ist die Seite schon
-- offen, wird er sofort neu gebaut.

function WeintCodex.RaidPages.Select(raidId, bossId)
    local raid = WeintCodex.RaidData.Get(raidId)
    if not raid then return false end

    selectedId   = raid.id
    selectedBoss = nil

    -- Eine Bosskennung, die es in diesem Schlachtzug nicht gibt,
    -- waehlt die Instanz aus und nicht irgendeinen Boss.
    if bossId then
        for _, boss in ipairs(raid.bosses or {}) do
            if boss.id == bossId then selectedBoss = bossId break end
        end
    end

    if page and page:IsShown() then BuildTree(page) end
    return true
end

--------------------------------------------------

function WeintCodex.RaidPages.Show()
    local cp = WeintCodex.ContentPanel
    for _, child in pairs({ cp:GetChildren() }) do child:Hide() end

    local f = BuildPage()
    f:Show()

    BuildTree(f)
end
