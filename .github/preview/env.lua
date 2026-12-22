-- Was die Attrappe nicht beantwortet, die Vorschau aber braucht.
LOCALIZED_CLASS_NAMES_MALE = { WARRIOR = "Krieger", PALADIN = "Paladin", HUNTER = "Jäger", ROGUE = "Schurke", PRIEST = "Priester",
    SHAMAN = "Schamane", MAGE = "Magier", WARLOCK = "Hexenmeister", DRUID = "Druide" }
LOCALIZED_CLASS_NAMES_FEMALE = LOCALIZED_CLASS_NAMES_MALE
UnitClass = function() return "Krieger", "WARRIOR", 1 end
C_QuestLog = C_QuestLog or {}
local n = 0
C_QuestLog.IsQuestFlaggedCompleted = function(id) return id % 3 == 0 end
C_QuestLog.GetLogIndexForQuestID = function(id) return id % 3 == 1 and 1 or nil end
C_QuestLog.IsComplete = function(id) return id % 7 == 0 end
