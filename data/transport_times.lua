-- WeintCodex :: Fahrplan der Boote, Zeppeline und der Tiefenbahn
--
-- ERZEUGT von .github/scripts/import_transporttimes.py - nicht von Hand aendern.
-- Herkunft: OneForAll Data/TransportTimes.lua, dort aus Azeroth Tripview 1.16.3
-- (GPL-3.0, nur Daten; erzeugt aus TaxiPathNode des Clients). Art: community.
-- Je Linie aus data/travel.lua: p = Umlauf in s (genauer als der Bestand),
-- q = so viele s kann der Plan danebenliegen. Platz im Umlauf = Zeit seit dem
-- letzten Ueberlauf der Unixzeit (2^32 ms) modulo p. Gelesen von ui/route.lua.

WeintCodex.TransportTimes = {
    [241] = { p = 350.82235, q = 4 }, -- RA_BB
    [285] = { p = 303.46620, q = 10 }, -- OG_GG
    [292] = { p = 329.31492, q = 4 }, -- MH_TH
    [293] = { p = 316.10283, q = 4 }, -- RT_AU
    [302] = { p = 356.28720, q = 10 }, -- OG_UC
    [303] = { p = 317.04420, q = 10 }, -- FM_FC
    [11167] = { p = 486.20714, q = 4 }, -- MH_AU
    [11391] = { p = 271.03630, q = 25 }, -- RG_TA
    [11398] = { p = 358.81310, q = 25 }, -- ZI_DA
    [11616] = { p = 246.63489, q = 4 }, -- SW_AU
    [176080] = { p = 143.33300, q = 2 }, -- TRAM_N
    [176082] = { p = 143.33300, q = 2 }, -- TRAM_N
}
