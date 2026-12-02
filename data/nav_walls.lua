--------------------------------------------------
-- WeintCodex :: Sperrlinien der Gelaendekarte (1.0.14.3)
--------------------------------------------------
-- Von Hand, nach Berichten aus dem Spiel: Stellen, an denen die Gelaende-
-- karte (data/nav, gebacken) einen Weg erlaubt, den man im Spiel nicht
-- gehen kann. Ein Laufweg darf eine dieser Linien nicht kreuzen.
-- Je Kontinent eine Liste von Strecken { n1, w1, n2, w2 } in Weltkoordinaten
-- (n = Nord-Sued wie UnitPosition y, w = West-Ost wie x).
--
-- Kontinent 0, Kamm zwischen Sengender Schlucht und Brennender Steppe (Bild
-- 02.12.2026: Weg ueber die Berge in den Norden der Brennenden Steppe).
-- Hinueber geht es nur durch den Schwarzfels (Eingang Sengende Schlucht
-- 34,8/85,3 = Welt -7368/-1099, Ausgang Brennende Steppe 36,2/21,3 =
-- -7447/-1327): dort bleibt eine Luecke von w -950 bis -1450.
-- Grenzen der Gebiete (Weltmeter): Sengende Schlucht n -7587..-6100,
-- w -2554..-323; Brennende Steppe n -8983..-7031, w -3196..-267.
-- Linie bei n -7395: suedlich des Begehbaren der Schlucht (y 0,87), noerdlich
-- des Nordrands der Steppe (y 0,19; Ragged John bei 0,23 liegt suedlich).
--------------------------------------------------

WeintCodex = WeintCodex or {}
WeintCodex.NavWalls = {
    [0] = {
        { -7395, -100, -7395, -950 },
        { -7395, -1450, -7395, -3300 },
    },
}
