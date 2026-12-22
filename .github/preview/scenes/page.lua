-- Eine Seite des Codex: TAB=dungeons|charakter|berufe|...  DUNGEON=<id> BOSS=<id>  VIEW=quests
WeintCodex.MainFrame:Show()
local tab = os.getenv("TAB") or "uebersicht"
WeintCodex.Navigation.SwitchTo(tab)
if WeintCodex.Navigation.GoToTab then WeintCodex.Navigation.GoToTab(tab) end
local DP = WeintCodex.DungeonPages
if os.getenv("DUNGEON") then DP.Select(os.getenv("DUNGEON"), os.getenv("BOSS")) end
if os.getenv("VIEW") then DP.SetTab(os.getenv("VIEW")) end
if os.getenv("DO") then assert(loadstring(os.getenv("DO")))() end
Preview.root = WeintCodex.MainFrame
