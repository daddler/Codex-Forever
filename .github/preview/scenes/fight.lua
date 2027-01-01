-- Kampfbericht und Schadensanzeige mit erfundenen Zahlen.
-- VIEW=over|dead|spells|tries (Bericht)  VIEW=meter|death (Anzeige)
local DM, DR, K = WeintCodex.UIDamageMeter, WeintCodex.UIDamageReport, WeintCodex.UIKit
local view = os.getenv("VIEW") or "over"
DM.Available = function() return true end
local SPELLS = { [75] = "Automatischer Schuss", [3044] = "Arkaner Schuss", [1978] = "Schlangenbiss", [19434] = "Gezielter Schuss", [2643] = "Mehrfachschuss" }
DM.SpellName = function(id) return SPELLS[id] end
local CC = { HUNTER = { .67, .83, .45 }, WARRIOR = { .78, .61, .43 }, PRIEST = { 1, 1, 1 }, MAGE = { .25, .78, .92 }, ROGUE = { 1, .96, .41 } }
RAID_CLASS_COLORS = {}
for k, v in pairs(CC) do RAID_CLASS_COLORS[k] = { r = v[1], g = v[2], b = v[3] } end
local function Fight(at, secs, res, k, dead)
    return { at = at, secs = secs, n = "Lord Kobaltfaust", key = "c:x/y", res = res, boss = true, zone = "Probehöhle", sm = "d", diff = 1,
        p = { { n = "Varek", c = "ROGUE", dmg = 21400 * k, taken = 1900, int = 4 }, { n = "Orwen", c = "HUNTER", me = true, dmg = 19800 * k, taken = 800 },
              { n = "Tamsin", c = "MAGE", dmg = 18100 * k, taken = 2600, int = 1, dead = dead and 1 }, { n = "Brunhild", c = "WARRIOR", dmg = 9400 * k, taken = 31800, int = 2 },
              { n = "Liora", c = "PRIEST", dmg = 900 * k, heal = 29700 * k, taken = 1100, disp = 6 } },
        d = dead and { { n = "Tamsin", c = "MAGE", t = 74, h = { { 0, "Schattenblitz", "Lord Kobaltfaust", 1240, 31, true }, { 1.4, "Nahkampf", "Kobaltwache", 410, 46 }, { 2.6, "Schattenblitz", "Lord Kobaltfaust", 1180, 88, true } } },
            { n = "Liora", c = "PRIEST", t = 81 } } or {},
        s = { { 75, 7600 * k }, { 19434, 5100 * k }, { 3044, 3300 * k }, { 2643, 2400 * k }, { 1978, 1400 * k } } }
end
local t0 = 1798740000
DR.mem = { Fight(t0 + 900, 151, "kill", 1.7), Fight(t0 + 400, 98, "wipe", 1, true), Fight(t0, 62, "wipe", 0.6, true) }
DR.Store = function() return nil end
if view == "meter" or view == "death" then
    DM._test = true
    DM.TEST_SOURCES[3].recap = { sum = 2830, hits = { { before = 0, name = "Schattenblitz", source = "Kobaltfaust", amount = 1240, hp = .31, avoid = true },
        { before = 1.4, name = "Nahkampf", source = "Kobaltwache", amount = 410, hp = .46 }, { before = 2.6, name = "Schattenblitz", source = "Kobaltfaust", amount = 1180, hp = .88, avoid = true } } }
    DM.TestWindow()
    local w = DM.Window(1)
    w:Refresh()
    Preview.root = w.frame
    if view == "death" then
        DM.OpenBreakdown(w, DM.TEST_SOURCES[3])
        local bd = DM.Breakdown()
        bd.death, bd.view = { src = DM.TEST_SOURCES[3], at = 74, recap = DM.TEST_SOURCES[3].recap }, "death"
        DM.RefreshBreakdown()
        Preview.root = bd.frame
    end
else
    DR.view = view
    DR.Open(DR.mem[view == "dead" and 2 or 1])
    Preview.root = DR.frame
end
