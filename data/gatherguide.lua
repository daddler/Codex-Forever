--------------------------------------------------
-- WeintCodex :: Sammelberufe skillen (1.0.12.1)
--------------------------------------------------
-- Wo man Kraeuterkunde, Bergbau und Kuerschnerei je Fertigkeitsbereich
-- skillt. Bereiche, Gegenstaende, Gebiete und Gegner aus OneForAll 6.6.0
-- (Data/GatheringGuide.lua, GPL-3.0 - nur Fakten; dort nach den Forever-
-- Leitfaeden von wow-professions.com). Die Saetze hier selbst geschrieben.
-- Art `community`: von Spielern gesammelt. Namen der Gegenstaende nennt der
-- Client; neue Forever-Gebiete ohne deutschen Namen bleiben englisch.
--   [Beruf] = { tool = Gegenstand, rule = Satz, steps = {
--       { von, bis, items = {...}, A = {Gebiete}, H = {...}, B = {...}, mobs = Satz, note = Satz } } }
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.GatherGuide = {
    herbalism = {
        rule = "„Kräutersuche“ im Zauberbuch zeigt Kräuter auf der Minikarte – nach dem Tod neu einschalten.",
        steps = {
            { 1, 70, items = { 2447, 765, 2449 }, A = { "Wald von Elwynn", "Dun Morogh", "Teldrassil", "Zephras Isle" },
              H = { "Durotar", "Mulgore", "Tirisfal", "Zephras Isle" }, note = "In den Startgebieten wachsen Kräuter schnell nach – einfach mitnehmen, was am Weg liegt." },
            { 70, 115, items = { 785, 2450, 3820 }, A = { "Loch Modan", "Dunkelküste" }, H = { "Silberwald" },
              note = "Die Dunkelküste hat die meisten Kräuter; kleine Runden reichen." },
            { 115, 170, items = { 2453, 3355, 3820, 3356, 3357 }, B = { "Vorgebirge des Hügellands", "Steinkrallengebirge" } },
            { 170, 205, items = { 3356, 3357, 3818, 3821, 3358 }, B = { "Schlingendorntal", "Arathihochland" } },
            { 205, 230, items = { 8831, 4625 }, B = { "Tanaris", "Sengende Schlucht" },
              note = "Vorher bei 200 Fachmann lernen – in beiden Gebieten gibt es keinen Lehrer." },
            { 230, 270, items = { 8838, 8831, 8845, 13464 }, B = { "Hinterland" }, note = "Geisterpilze wachsen in Höhlen und brauchen 245." },
            { 270, 300, items = { 8838, 8846, 13464, 13463, 13465, 13466 }, B = { "Teufelswald" } },
        },
    },
    mining = {
        tool = 2901,
        rule = "„Mineraliensuche“ im Zauberbuch zeigt Erzadern auf der Minikarte – nach dem Tod neu einschalten. Ohne Spitzhacke geht nichts.",
        steps = {
            { 1, 65, items = { 2770 }, A = { "Wald von Elwynn", "Dun Morogh", "Zephras Isle" }, H = { "Durotar", "Mulgore", "Tirisfal", "Zephras Isle" },
              note = "Kupfer nach jeder Runde an der nächsten Schmiede verhütten – Verhütten bringt auch Punkte." },
            { 65, 125, items = { 2771, 2775, 2770, 3340 }, A = { "Sumpfland", "Westfall" }, H = { "Silberwald", "Vorgebirge des Hügellands", "Brachland" },
              B = { "Eschental", "Steinkrallengebirge" }, note = "Bronze vorher verhütten: sie bringt nur bis etwa 105 Punkte." },
            { 125, 175, items = { 2772, 2776 }, B = { "Tausend Nadeln", "Riverglades", "Arathihochland", "Desolace" },
              note = "In Riverglades gibt es viele Eisenvorkommen; die Höhlen dort sind für höhere Stufen." },
            { 175, 245, items = { 3858, 7911 }, B = { "Hinterland", "Tanaris" }, note = "In manchen Höhlen dort stehen Elitegegner der Stufe 60." },
            { 245, 275, items = { 3858, 10620 }, B = { "Krater von Un'Goro", "Teufelswald", "Verwüstete Lande" } },
            { 275, 300, items = { 10620 }, B = { "Krater von Un'Goro", "Östliche Pestländer", "Winterquell", "Brennende Steppe" },
              note = "Reiche Thoriumadern brauchen 275." },
        },
        -- Verhuetten: { von, bis, Barren, etwa so viele }
        smelt = { { 1, 65, 2840, 140 }, { 65, 75, 3576, 70 }, { 75, 105, 2841, 70 }, { 105, 120, 2842, 43 }, { 125, 138, 3575, 20 }, { 155, 175, 3577, 25 } },
        smeltNote = "Von 138 bis 155 bringt kein Verhütten Punkte – dort Eisen abbauen.",
    },
    skinning = {
        tool = 7005,
        rule = "Bis Stufe 10 lässt sich jedes Tier häuten; danach 10 Fertigkeit je Stufe bis Stufe 20, darüber fünfmal die Stufe des Tiers.",
        steps = {
            { 1, 75, items = { 2934, 2318 }, mobs = "Stufe 1–10", A = { "Wald von Elwynn", "Dun Morogh", "Teldrassil", "Zephras Isle" },
              H = { "Durotar", "Mulgore", "Tirisfal", "Zephras Isle" }, note = "Jedes Tier der Startgebiete zählt bis 75." },
            { 75, 130, items = { 2318, 2319 }, mobs = "Stufe 14–18: Raptoren, Zhevras, Ebenenschreiter, Eber, Bären, Krokilisken",
              B = { "Brachland", "Loch Modan" }, note = "Das Raptorenlager westlich von Nordwacht wächst schnell nach und trägt bis 150." },
            { 130, 150, items = { 2319 }, mobs = "Stufe 25–27: gefleckte Raptoren", B = { "Sumpfland" } },
            { 150, 160, items = { 2319, 4234 }, mobs = "Stufe 22–24: Bären und Berglöwen", B = { "Vorgebirge des Hügellands" } },
            { 160, 225, items = { 4234 }, mobs = "Stufe 26–32: Yetis, Worgen", B = { "Vorgebirge des Hügellands", "Dämmerwald" },
              note = "Die Yetis in der Höhle des Hügellands wachsen schnell nach – man kann drin bleiben." },
            { 225, 280, items = { 4304 }, mobs = "Stufe 43–46: Yetis der Narbenhöhle", B = { "Feralas" },
              note = "Bei 200 Fachmann lernen; die stärksten Yetis brauchen 230." },
            { 280, 300, items = { 8170 }, mobs = "Stufe 50–55: Diemetradons und Pterrordaxe", B = { "Krater von Un'Goro" } },
        },
    },
}
