-- Fluesterfenster mit Beispielgespraechen.  MODE=verlauf|unten|leer
local K, MS = WeintCodex.UIKit, WeintCodex.UIMessenger
local mode = os.getenv("MODE")
RAID_CLASS_COLORS = RAID_CLASS_COLORS or {}
for class, hex in pairs({ MAGE = "ff3fc7eb", WARRIOR = "ffc69b6d", PRIEST = "ffffffff" }) do
    RAID_CLASS_COLORS[class] = RAID_CLASS_COLORS[class] or { r = 1, g = 1, b = 1 }
    RAID_CLASS_COLORS[class].colorStr = hex
end
K.Set("comfort", "msgOn", true)
K.Set("comfort", "msgFont", "sans")
MS.Build()
-- Das Nachrichtenfeld gibt es nur im Spiel: hier Textzeilen von unten nach oben.
local lines, texts, offset = {}, {}, 0
MS.smf.Clear = function() lines, offset = {}, 0 end
MS.smf.AddMessage = function(_, t) lines[#lines + 1] = t end
MS.smf.GetScrollOffset = function() return offset end
MS.smf.SetScrollOffset = function(_, v) offset = v end
MS.guildNames.Brunhild = true
local function Conv(name, class, list, bn)
    local c = MS.Ensure((bn and "bn:" or "w:") .. name, name, name, bn)
    c.class = class
    for _, l in ipairs(list) do MS.Add(c, l[1], l[2]) c.lines[#c.lines].t = os.time() - (l[3] or 0) end
    return c
end
if mode ~= "leer" then
    Conv("Freundin", nil, { { "in", "Raid heute um acht?", 4000 } }, true)
    Conv("Orwen", "WARRIOR", { { "in", "Brauchst du noch einen Tank für Stratholme?", 700 } }).unread = 2
    Conv("Tamsin", "PRIEST", { { "out", "Danke dir!", 300 } })
    Conv("Brunhild", "MAGE", {
        { "in", "Hey, hast du kurz Zeit?", 900 }, { "out", "Klar, was gibt es?", 860 },
        { "in", "Kannst du mir ein Portal nach Eisenschmiede machen?", 800 }, { "in", "Ich stehe bei der Bank.", 790 },
        { "out", "Bin in zwei Minuten da.", 60 } }).pinned = true
end
MS.Show("w:Brunhild")
if mode == "verlauf" then MS.SetHistoryMode(true) end
if mode == "unten" then
    offset = 3
    MS.OnWhisper("CHAT_MSG_WHISPER", "Bist du schon unterwegs?", "Brunhild", nil)
end
local y = 0
for i = #lines - offset, 1, -1 do
    local t = K.NewText(MS.win, 12)
    t:SetPoint("BOTTOMLEFT", MS.smf, "BOTTOMLEFT", 0, y)
    t:SetText(lines[i])
    y = y + 15
    if y > 150 then break end
end
Preview.root = MS.win
