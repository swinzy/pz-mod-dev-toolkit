-- The logos before the main menu fade in and out with the game's clock, so a very fast clock ends them within a few frames.
local settings = require("TeamBananaDevToolkit/Settings")

local FAST, NORMAL = 10000, 1

local function backToNormal()
	Events.OnGameStateEnter.Remove(backToNormal)
	Events.OnMainMenuEnter.Remove(backToNormal)
	getGameTime():setMultiplier(NORMAL)
end

-- This event comes once, when the program starts. After the logos come the terms of service, then the main menu.
Events.OnGameBoot.Add(function()
	if not settings.isOn("SkipLogos") then return end
	Events.OnGameStateEnter.Add(backToNormal)
	Events.OnMainMenuEnter.Add(backToNormal)
	getGameTime():setMultiplier(FAST)
end)
