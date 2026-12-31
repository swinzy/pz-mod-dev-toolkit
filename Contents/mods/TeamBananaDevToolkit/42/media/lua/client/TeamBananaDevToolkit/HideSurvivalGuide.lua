-- Closes the survival guide that opens with every new game. The key for it still works, and the game's own setting stays.
local settings = require("TeamBananaDevToolkit/Settings")

Events.OnGameStart.Add(function()
	local guide = SurvivalGuide.instance
	if settings.isOn("HideSurvivalGuide") and guide and guide:isVisible() then guide:setVisible(false) end
end)
