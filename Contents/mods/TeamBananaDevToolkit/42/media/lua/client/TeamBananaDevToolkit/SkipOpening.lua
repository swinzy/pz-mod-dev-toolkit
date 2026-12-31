-- Goes into the game as soon as it is loaded, without the opening text and the click.
local settings = require("TeamBananaDevToolkit/Settings")

local WAIT_MS = 300 -- lets the game show a loading error first, which removes the watcher

local isWorldLoaded = false

local function newWatcher()
	local watcher = ISUIElement:new(0, 0, 1, 1)
	local since
	-- The game updates no windows while it loads. When it starts again, loading has ended.
	function watcher:update()
		if not isWorldLoaded then return end
		since = since or getTimestampMs()
		if getTimestampMs() - since < WAIT_MS then return end
		self:removeFromUIManager()
		-- The state that comes after loading, as if the player had clicked.
		forceChangeState(GameLoadingState.new():redirectState())
	end
	return watcher
end

Events.OnPreMapLoad.Add(function()
	isWorldLoaded = false
	-- On a server the game also waits for the server's answer, which Lua cannot see.
	if isClient() or not settings.isOn("SkipOpening") then return end
	local watcher = newWatcher()
	watcher:initialise()
	watcher:addToUIManager()
end)

-- This event does not come if the world cannot be loaded.
Events.OnGameTimeLoaded.Add(function() isWorldLoaded = true end)
