--------------------------------------------------
-- WeintCodex :: Ruf und Zugang der Schlachtzuege (1.1.45.0)
--------------------------------------------------
-- Was ein Schlachtzug an Ruf oder Schluesseln verlangt, wie weit du bist und
-- wo der Ruf herkommt. Bestand: data/raidrep.lua; die Schritte zur Brosche
-- (Splitter, Questreihe) sind ein Zugang wie jeder andere und kommen aus
-- data/attunements.lua ueber AT.Steps - eine Liste, zwei Seiten.
--
-- UNBEKANNT IST NICHT NULL: nennt der Client die Fraktion nicht (vor der
-- ersten Begegnung), steht "noch unbekannt" da, ohne Balken und ohne "noch
-- 9.000". Dasselbe gilt fuer die Brosche in der Tasche.
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.RaidRep = {}

local RR = WeintCodex.RaidRep
local C = WeintCodex.Colors

local function Data() return WeintCodex.RaidRepData end
local function AT() return WeintCodex.UIAttunements end
local function Plain(v)
    local K = WeintCodex.UIKit
    if K and K.Plain then return K.Plain(v) end
    return v
end
local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
local function Thousands(n)
    local HM = WeintCodex.Home
    if HM and HM.Thousands then return HM.Thousands(n) end
    return (tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", ""))
end

function RR.Get(raidId)
    local d = Data()
    return d and d.raids[raidId] or nil
end

function RR.FactionName(fid)
    local cr = _G.C_Reputation
    if cr and cr.GetFactionDataByID then
        local ok, e = pcall(cr.GetFactionDataByID, fid)
        local n = ok and type(e) == "table" and Plain(e.name) or nil
        if type(n) == "string" and n ~= "" then return n end
    end
    return Data().factionNames[fid] or ("Fraktion " .. fid)
end

function RR.StandingName(n)
    local a = AT()
    return a and a.STANDING and a.STANDING[n] or ("Stufe " .. tostring(n))
end

-- Dein Ruf: { reaction, cur, lo, hi } (cur/lo/hi ab Neutral gezaehlt) oder
-- nil, wenn der Client nichts sagt. `cur` fehlt, wenn nur die Stufe bekannt ist.
function RR.Rep(fid)
    local cr = _G.C_Reputation
    if not (fid and cr and cr.GetFactionDataByID) then return nil end
    local ok, e = pcall(cr.GetFactionDataByID, fid)
    if not ok or type(e) ~= "table" then return nil end
    local r = Num(e.reaction)
    if not r or r < 1 or r > 8 then return nil end
    local out = { reaction = r }
    local cur, lo, hi = Num(e.currentStanding), Num(e.currentReactionThreshold), Num(e.nextReactionThreshold)
    if cur and lo and hi and hi > lo and cur >= lo and cur <= hi then
        out.cur, out.lo, out.hi = cur, lo, hi
    end
    return out
end

-- Stand zu einem Zugang mit Ruf: { rep, has (Stufe reicht: true/false/nil),
-- missing (fehlender Ruf oder nil), key (Brosche in der Tasche: true/false/nil) }.
function RR.State(raidId)
    local d = RR.Get(raidId)
    if not (d and d.standing) then return nil end
    local s = { need = d, rep = RR.Rep(d.faction) }
    if s.rep then
        s.has = s.rep.reaction >= d.standing
        local goal = Data().THRESHOLD[d.standing]
        s.goal = goal
        if not s.has and s.rep.cur and goal then s.missing = math.max(0, goal - s.rep.cur) end
    end
    local a = AT()
    if a and a.Owned then s.key = a.Owned(d.key) end
    return s
end

RR.UNSEEN = "Steht die Fraktion nicht in deiner Rufliste? Sie erscheint vermutlich erst, wenn du das erste Mal Ruf bei ihr bekommen hast."

-- "Freundlich, 1.200 von 6.000" | "Freundlich" | "noch unbekannt"
function RR.StandingText(rep)
    if not rep then return "noch unbekannt" end
    local t = RR.StandingName(rep.reaction)
    if rep.cur then t = t .. ", " .. Thousands(rep.cur - rep.lo) .. " von " .. Thousands(rep.hi - rep.lo) end
    return t
end

-- Die Statuette zaehlt nur einmal je Charakter: abgegeben true/false/nil.
function RR.ItemUsed(d)
    local q = WeintCodex.UIQuestHelper
    if not (d and d.itemQuest and q and q.Done) then return nil end
    return q.Done(d.itemQuest)
end

-- "Noch 5.400 Ruf: 8 Bosssiege (5 je Woche), mit der Eulenstatuette 6".
-- Unter Freundlich "hoechstens": bis dahin zaehlen auch die Gegner.
function RR.MissingText(s)
    if not (s and s.missing) then return nil end
    local d = s.need
    local b, week = math.ceil(s.missing / d.perBoss), 0
    for _ in pairs(d.shards) do week = week + 1 end
    local t = "Noch " .. Thousands(s.missing) .. " Ruf: " .. (s.rep.reaction < 5 and "höchstens " or "")
        .. b .. (b == 1 and " Bosssieg" or " Bosssiege") .. (b > week and (" (" .. week .. " je Woche)") or "")
    if RR.ItemUsed(d) ~= true then
        local i = math.ceil((s.missing - d.perItem) / d.perBoss)
        t = t .. (i > 0 and (", mit der Eulenstatuette " .. i) or " oder die Eulenstatuette")
    end
    return t
end

local function ItemName(id)
    local a = AT()
    return a and a.ItemLabel and a.ItemLabel(id) or ("Gegenstand " .. id)
end
RR.ItemName = ItemName

-- Ueberschrift der Karte: Text, Farbe.
function RR.Headline(s)
    local d = s.need
    local need, who = RR.StandingName(d.standing), "„" .. RR.FactionName(d.faction) .. "“"
    if s.key == true then return "Du hast die " .. ItemName(d.key), "successBright" end
    if s.has == true then return "Dein Ruf reicht: " .. RR.StandingName(s.rep.reaction) .. " bei " .. who, "successBright" end
    return need .. " bei " .. who .. " nötig", "textNormal"
end

-- Der Zugang als Ablauf (AT.Steps) oder nil.
function RR.Model(d)
    local a, list = AT(), WeintCodex.AttunementData
    if not (d and d.attune and a and a.Steps and list) then return nil end
    for _, e in ipairs(list.list) do
        if e.id == d.attune then return a.Steps(e), e end
    end
    return nil
end

-- Ist dieser Boss hinter der Tuer? Dazu: hast du die Brosche (true/false/nil)?
function RR.Locked(raidId, bossId)
    local d = RR.Get(raidId)
    if not (d and d.locked and d.locked[bossId]) then return false end
    local a = AT()
    return true, a and a.Owned and a.Owned(d.key)
end

function RR.GuideVendor(raidId)
    local d, a, QA = RR.Get(raidId), AT(), WeintCodex.UIQuestArrow
    if not (d and d.vendor and a and QA and QA.SetCustom) then return false end
    local map, x, y = a.Place(d.vendor)
    if not map then return false end
    QA.SetCustom({ map = map, x = x, y = y, title = "Kaufen bei " .. (a.NpcName(d.vendor) or "der Rüstmeisterin") .. ": " .. ItemName(d.part) })
    return true
end

function RR.GuideStatuette(raidId)
    local d, a, QA = RR.Get(raidId), AT(), WeintCodex.UIQuestArrow
    if not (d and d.giver and a and QA and QA.SetCustom) then return false end
    local map, x, y = a.Place(d.giver)
    if not map then return false end
    QA.SetCustom({ map = map, x = x, y = y, title = "Abgeben bei " .. (a.NpcName(d.giver) or "?") .. ": Unbefleckte Eulenstatuette" })
    return true
end

-- 1.1.48.0 (Spieler: "bin zum Questgeber hingelaufen, aber sie hat keine
-- Quests fuer mich, ist nur der Ruestmeister"): was JETZT dran ist, und
-- Pfeile nur dorthin, wo du jetzt etwas tun kannst. Zur Haendlerin erst,
-- wenn dein Ruf zum Kaufen reicht; bei unbekanntem Ruf nicht.
function RR.NextBlocks(raidId, s, m)
    local d, a = RR.Get(raidId), AT()
    local blocks = {}
    if not (d and a and s) or s.key == true or (m and m.state == "done") then return blocks end
    local nxt = m and m.next
    if nxt then
        blocks[#blocks + 1] = { type = "text", size = 12,
            text = WeintCodex.ColorText("accent", "Als Nächstes: ") .. a.StepLine(nxt) }
        if a.CanGuideStep(nxt) then
            blocks[#blocks + 1] = { type = "button", label = "Questpfeil zum nächsten Schritt", style = "primary",
                onClick = function() a.GuideStep(nxt) end }
        end
    end
    local vendor = a.NpcName(d.vendor) or "die Rüstmeisterin"
    if s.has == true then
        if not (nxt and nxt.item == d.part) and a.Owned(d.part) == false and a.Place(d.vendor) then
            blocks[#blocks + 1] = { type = "button", label = "Pfeil zur Händlerin " .. vendor,
                onClick = function() RR.GuideVendor(raidId) end }
        end
    else
        local q = WeintCodex.QuestDBData and WeintCodex.QuestDBData.q[d.vendorQuest]
        q = type(q) == "string" and q:match("^([^\t]+)") or nil
        blocks[#blocks + 1] = { type = "text", size = 11, color = "textMuted",
            text = vendor .. " ist nur die Rüstmeisterin: Mit der Reihe zur Brosche hat sie nichts zu tun, außer dass sie ab "
                .. RR.StandingName(d.standing) .. " die " .. ItemName(d.part) .. " verkauft."
                .. (q and (" Ab Freundlich hat sie die Quest „" .. q .. "“.") or "")
                .. (nxt and nxt.boss and (" Die Reihe selbst beginnt, sobald du aus den fünf Splittern „" .. ItemName(277154)
                    .. "“ gemacht hast; abgegeben wird bei " .. (a.NpcName(d.giver) or "?") .. " neben ihr.") or "") }
    end
    if a.Owned(d.repItem) == true and RR.ItemUsed(d) ~= true and a.Place(d.giver) then
        if s.rep and s.rep.reaction < 5 then
            blocks[#blocks + 1] = { type = "text", size = 11, color = "textMuted",
                text = "Eulenstatuette in der Tasche: Heb sie dir bis Freundlich auf. Bis dahin bringen auch die Gegner Ruf, danach nicht mehr." }
        end
        blocks[#blocks + 1] = { type = "button", label = "Eulenstatuette abgeben: Pfeil",
            onClick = function() RR.GuideStatuette(raidId) end }
    end
    return blocks
end

--------------------------------------------------
-- Karte auf der Schlachtzugseite
--------------------------------------------------
-- Nur fuer Schlachtzuege, die Ruf verlangen. Rueckgabe: Karte, Hoehe; sonst nil.

function RR.Card(parent, raid, width)
    local s = RR.State(raid.id)
    if not s then return nil end
    local done = s.key == true
    local card = WeintCodex.CreateSurface(parent, { height = 60, tone = done and "plain" or "accent", radius = 14, backdrop = "bgDark" })
    local inner = math.max(120, width - 40)

    local eb = WeintCodex.Eyebrow(card, "Ruf für die letzten Bosse", { color = done and "textFaint" or "accentBright", size = 10 })
    eb:SetPoint("TOPLEFT", card, "TOPLEFT", 20, -14)

    -- Der Questpfeil steht im Detailbereich, nicht doppelt hier.
    local y = -34
    local text, color = RR.Headline(s)
    local h1, h1H = WeintCodex.Paragraph(card, text, { width = inner, size = 14, color = color })
    h1:SetPoint("TOPLEFT", card, "TOPLEFT", 20, y)
    h1:SetPoint("TOPRIGHT", card, "TOPRIGHT", -20, y)
    card.head = h1
    y = y - h1H - 2

    -- Balken nur bei gemessenem Ruf unter dem Ziel.
    if not done and s.missing and s.goal then
        local track = card:CreateTexture(nil, "ARTWORK")
        track:SetPoint("TOPLEFT", card, "TOPLEFT", 20, y - 3)
        -- 1.1.48.0: rechts an der Karte verankert - eine zu breit gerechnete
        -- Leiste lief sonst quer ueber den Detailbereich.
        track:SetPoint("TOPRIGHT", card, "TOPRIGHT", -20, y - 3)
        track:SetHeight(4)
        card.track = track
        track:SetColorTexture(C.surface3[1], C.surface3[2], C.surface3[3], 1)
        local pct = math.max(0, math.min(1, s.rep.cur / s.goal))
        if pct > 0 then
            local fill = card:CreateTexture(nil, "OVERLAY")
            fill:SetPoint("TOPLEFT", card, "TOPLEFT", 20, y - 3)
            fill:SetSize(math.max(2, math.floor(inner * pct)), 4)
            fill:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1)
            card.fill = fill
        end
        y = y - 13
    end

    local line
    if done then
        line = "Damit öffnet sich die Tür zu " .. RR.LockedNames(raid) .. "."
    elseif s.has then
        line = "Jetzt die fünf Splitter und die Zutaten: der Weg steht rechts."
    else
        line = "Du: " .. RR.StandingText(s.rep)
        local m = RR.MissingText(s)
        if m then line = line .. "  ·  " .. m end
    end
    local sub, subH = WeintCodex.Paragraph(card, line, { width = inner, size = 12, spacing = 2, color = "textMuted" })
    sub:SetPoint("TOPLEFT", card, "TOPLEFT", 20, y)
    sub:SetPoint("TOPRIGHT", card, "TOPRIGHT", -20, y)
    card.sub = sub
    local height = -y + subH + 12
    card:SetHeight(height)
    return card, height
end

function RR.LockedNames(raid)
    local d, names = RR.Get(raid.id), {}
    for _, b in ipairs(raid.bosses or {}) do
        if d and d.locked and d.locked[b.id] then names[#names + 1] = b.name end
    end
    if #names < 2 then return names[1] or "" end
    local last = table.remove(names)
    return table.concat(names, ", ") .. " und " .. last
end

-- Zeile "Zugang" in "Dein Stand" fuer Schlachtzuege OHNE noetigen Ruf.
function RR.AccessLine(raidId)
    local d = RR.Get(raidId)
    if not (d and d.none) then return nil end
    if not d.key then return { label = "Zugang", value = "kein Ruf nötig" } end
    local a = AT()
    local have = a and a.Owned and a.Owned(d.key)
    return { label = "Zugang", value = ItemName(d.key) .. (have == true and ": hast du" or have == false and ": fehlt dir" or " nötig")
        .. "  ·  kein Ruf nötig",
        tone = have == true and "successBright" or nil }
end

--------------------------------------------------
-- Detailbereich
--------------------------------------------------

-- Wo der Ruf herkommt; auch auf der Ruf-Seite.
function RR.FarmBlocks(fid)
    local d = Data()
    local list = d and d.farm[fid]
    if not list then return {} end
    local blocks = { { type = "header", text = "Ruf sammeln: " .. RR.FactionName(fid) } }
    for _, e in ipairs(list) do
        blocks[#blocks + 1] = { type = "text", size = 11, color = "textMuted",
            text = WeintCodex.ColorText("textNormal", e[1]) .. (e[2] and (" – " .. e[2]) or "") .. (e[3] and (", " .. e[3]) or "") .. "." }
    end
    local note = d.farmNote and d.farmNote[fid]
    if note then blocks[#blocks + 1] = { type = "text", size = 11, color = "textMuted", text = note } end
    return blocks
end

local function Append(to, from) for _, b in ipairs(from) do to[#to + 1] = b end end

function RR.InstanceBlocks(raid)
    local d = RR.Get(raid.id)
    local blocks = {}
    if not d then return blocks end
    if d.none then
        if d.key then
            blocks[#blocks + 1] = { type = "header", text = "Zugang" }
            blocks[#blocks + 1] = { type = "text", size = 11, text = "Ruf brauchst du hier keinen. Hinein kommt nur, wer sein eigenes "
                .. ItemName(d.key) .. " in der Tasche hat; es kommt aus einer Questreihe." }
            local EG = WeintCodex.Endgame
            if EG and WeintCodex.Navigation.GoToTab then
                blocks[#blocks + 1] = { type = "button", label = "Schritte unter Endgame", style = "primary", onClick = function()
                    EG.cat, EG.sel = "att", "att:" .. d.attune
                    WeintCodex.Navigation.GoToTab("endgame")
                end }
            end
        else
            blocks[#blocks + 1] = { type = "header", text = "Zugang" }
            blocks[#blocks + 1] = { type = "text", size = 11, text = "Kein Boss verlangt Ruf. Der Ruf bei „" .. RR.FactionName(d.faction)
                .. "“ bringt nur Belohnungen bei der Fraktion." }
            blocks[#blocks + 1] = { type = "rows", rows = { { label = "Dein Ruf", value = RR.StandingText(RR.Rep(d.faction)) } } }
            Append(blocks, RR.FarmBlocks(d.faction))
        end
        blocks[#blocks + 1] = { type = "text", text = "Von Spielern gesammelt.", color = "textFaint", size = 10 }
        return blocks
    end

    local s = RR.State(raid.id)
    blocks[#blocks + 1] = { type = "header", text = "Ruf für die letzten Bosse" }
    blocks[#blocks + 1] = { type = "text", size = 11, color = "textMuted", text = RR.LockedNames(raid)
        .. " stehen hinter einer Tür. Sie öffnet sich mit der " .. ItemName(d.key) .. ". Dafür brauchst du die "
        .. ItemName(d.part) .. ", und die verkauft Nelanna Keeneye in Winterquell erst ab "
        .. RR.StandingName(d.standing) .. " (200 Gold)." }
    local rows = {
        { label = "Fraktion", value = RR.FactionName(d.faction) },
        { label = "Nötig", value = RR.StandingName(d.standing) },
        { label = "Du", value = RR.StandingText(s.rep), valueColor = (s.has and "green") or (s.rep and "textNormal") or "textFaint" },
    }
    if s.missing then rows[#rows + 1] = { label = "Es fehlen", value = Thousands(s.missing) .. " Ruf" } end
    blocks[#blocks + 1] = { type = "rows", rows = rows }
    -- 1.1.46.0 (Rueckfrage: "ich finde hier nichts, dass wir eine solche
    -- Fraktion haben"): "vermutlich", gemessen hat es niemand.
    if not s.rep then
        blocks[#blocks + 1] = { type = "text", size = 11, color = "textMuted", text = RR.UNSEEN }
    end
    local a, m = AT(), RR.Model(d)
    Append(blocks, RR.NextBlocks(raid.id, s, m))
    Append(blocks, RR.FarmBlocks(d.faction))
    if m then
        blocks[#blocks + 1] = { type = "header", text = "Der Weg zur Brosche" }
        blocks[#blocks + 1] = { type = "custom", create = function(parent, width) return a.FlowWidget(parent, width, m) end }
    end
    blocks[#blocks + 1] = { type = "header", text = "Noch ungeklärt" }
    blocks[#blocks + 1] = { type = "text", size = 11, color = "textMuted",
        text = "Ob eine Brosche für die ganze Gruppe reicht: Die meisten Berichte sagen ja, einer rät jedem zur eigenen. Was die letzten Bosse an Ruf bringen, hat noch niemand gesammelt." }
    blocks[#blocks + 1] = { type = "text", color = "textFaint", size = 10,
        text = "Nötiger Ruf und Preis stehen so in den Daten des Spiels, dein Stand kommt vom Spiel. Rufmengen, Orte und Quests: von Spielern gesammelt." }
    return blocks
end

-- Bossseite: was dieser Boss mit der Brosche zu tun hat.
function RR.BossBlocks(raid, boss)
    local d = RR.Get(raid.id)
    local blocks = {}
    if not (d and d.standing) then return blocks end
    local a = AT()
    local locked, have = RR.Locked(raid.id, boss.id)
    if locked then
        local s = RR.State(raid.id)
        blocks[#blocks + 1] = { type = "header", text = "Zugang" }
        blocks[#blocks + 1] = { type = "text", size = 11, color = "textMuted",
            text = "Steht hinter der Tür zum Vord'anaargefängnis. Sie öffnet sich mit der " .. ItemName(d.key)
                .. " – nötig ist " .. RR.StandingName(d.standing) .. " bei „" .. RR.FactionName(d.faction) .. "“."
                .. (boss.id == "umbrinoth" and " Umbrinoth erscheint erst, wenn ihr Sonya Darkhallow nach ihrem Tod wiederbelebt." or "") }
        blocks[#blocks + 1] = { type = "rows", rows = {
            { label = "Brosche", value = (have == true and "hast du") or (have == false and "fehlt dir") or "unbekannt",
              valueColor = have == true and "green" or "textNormal" },
            { label = "Dein Ruf", value = RR.StandingText(s.rep) },
        } }
        blocks[#blocks + 1] = { type = "button", label = "Was du dafür brauchst", style = "primary",
            onClick = function() WeintCodex.RaidPages.Select(raid.id) end }
    elseif d.shards and d.shards[boss.id] then
        local id = d.shards[boss.id]
        local own = a and a.Owned and a.Owned(id)
        blocks[#blocks + 1] = { type = "header", text = "Für die Brosche" }
        blocks[#blocks + 1] = { type = "text", size = 11, color = "textMuted",
            text = "Lässt " .. WeintCodex.ColorText("textNormal", ItemName(id)) .. " fallen, einen von fünf Splittern für die "
                .. ItemName(d.key) .. ". Jeder Sieg bringt " .. d.perBoss .. " Ruf bei „" .. RR.FactionName(d.faction) .. "“." }
        blocks[#blocks + 1] = { type = "rows", rows = {
            { label = "Splitter in der Tasche", value = (own == true and "ja") or (own == false and "nein") or "unbekannt",
              valueColor = own == true and "green" or "textNormal" },
        } }
    end
    return blocks
end
