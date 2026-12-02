--------------------------------------------------
-- WeintCodex :: Rote Tasche - Questreihe ab „Strandbot“ (1.0.14.1)
--------------------------------------------------
-- Wunsch: "Nimm die Quest Strandbot unten in Tanaris mit auf für eine
-- große Tasche" (Rubrik Entdecken). Quests, Objekte, Geber und Lagen aus der
-- Questdatenbank (data/questdb.lua, `community`): 84135 Strandbot
-- (Halbvergrabener Mech / Zugangsluke, Tanaris 59,3 91,5), 84137 Mechanische
-- Romanze (Sebastian Jürgens, Tanaris 55,3 95,5), 84138 Frostige Gefallen
-- (Nami, Winterquell 61,3 36,9), 84146 Roter Taschenblues (Rote Tasche,
-- Brennende Steppe 53,0 24,2); danach nebenbei 84211/84212. Dass am Ende eine
-- Tasche mit 16 Plätzen steht, der Trank aus dem Strandbot schnelles
-- Schwimmen gibt und die Tasche beim Tragen die Verstohlenheit um 2 senkt,
-- sagen Spielerleitfäden (Stand Dezember 2026). Stand vom Client (erledigte
-- Quests). Die Sätze hier selbst geschrieben.
--------------------------------------------------

WeintCodex = WeintCodex or {}

local STEPS = {
    { object = "Strandbot", map = 1446, x = 59.3, y = 91.5, done = 84135,
      place = "Halbvergrabener Mech am Südstrand",
      tip = "Den halb vergrabenen Mech anklicken: annehmen, dann an der Zugangsluke gleich abgeben. Du bekommst einen Trank, mit dem du schnell schwimmst." },
    { object = "Mechanische Romanze", map = 1446, x = 55.3, y = 95.5, done = 84137,
      place = "Sebastian Jürgens auf der Insel im Süden",
      tip = "Den Trank trinken und zur kleinen Insel südwestlich hinüberschwimmen." },
    { object = "Frostige Gefallen", map = 1452, x = 61.3, y = 36.9, done = 84138,
      place = "Nami in Ewige Warte",
      tip = "Sebastian schickt dich nach Winterquell, zu Nami in Ewige Warte." },
    { object = "Roter Taschenblues", map = 1428, x = 53.0, y = 24.2, done = 84146,
      place = "Lager mit der roten Tasche",
      tip = "Im Lager in der Brennenden Steppe liegt die rote Tasche – 16 Plätze. Beim Tragen sinkt die Verstohlenheit um 2 (Schurken und Druiden merken das)." },
}

WeintCodex.RedBagData = {
    source = { kind = "community", date = "02.12.2026" },
    title = "Rote Tasche",
    short = "Rote Tasche (16 Plätze)",
    level = 55,
    intro = { "Eine Questreihe ab einem Mech am", "Strand von Tanaris – am Ende liegt", "eine Tasche mit 16 Plätzen bereit.", "Ab Stufe 55." },
    sub = "Eine Questreihe vom Strand in Tanaris bis zur roten Tasche mit 16 Plätzen – jeder Schritt mit Karte und Questpfeil, der Stand kommt aus dem Spiel.",
    doneText = "Tasche erhalten",
    guidePrefix = "Rote Tasche",
    steps = { Alliance = STEPS, Horde = STEPS },
    extras = {
        { object = "Plündererhöhle", map = 1428, x = 53.0, y = 24.2, done = 84211, quest = "Plündererhöhle",
          place = "Rote Tasche, zurück zu Nami",
          tip = "Nach der Tasche geht es weiter (ab Stufe 58) – für die Tasche nicht nötig." },
        { object = "Rückbuchung", map = 1452, x = 61.3, y = 36.9, done = 84212, quest = "Rückbuchung",
          place = "Nami, zurück zu Sebastian Jürgens",
          tip = "Führt zu einem Elitegolem – nur, wenn du weitermachen willst." },
    },
}
