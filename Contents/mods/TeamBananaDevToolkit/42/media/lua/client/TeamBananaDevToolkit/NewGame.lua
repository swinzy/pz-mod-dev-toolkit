-- Goes through the screens before a new game as the settings say.
-- If a setting cannot be used, such as a name that does not exist, the screen stays open for the player.
local settings = require("TeamBananaDevToolkit/Settings")
local saveName = require("TeamBananaDevToolkit/SaveName")

local function press(screen, name)
	screen:onOptionMouseDown({ internal = name }, 0, 0)
end

local function chosenMode()
	return settings.MODES[settings.getValue("Rules") - settings.RULES_ASK]
end

-- Only from the main menu: whoever goes back to the rules wants to choose.
local onMenuItem = MainScreen.onMenuItemMouseDownMainMenu
function MainScreen.onMenuItemMouseDownMainMenu(item, x, y)
	onMenuItem(item, x, y)
	local mode = item.internal == "SOLO" and chosenMode()
	local screen = MainScreen.instance.soloScreen
	if not mode or not screen:isVisible() then return end
	for i, panel in ipairs(screen.panels) do
		if panel.data and panel.data.mode == mode:toString() then
			screen:selectNewPanel(i)
			screen:clickPlay()
			return
		end
	end
end

local function findPlace(items, name)
	for i, entry in ipairs(items) do
		local region = entry.item.region
		if region and (region.name:lower() == name:lower() or entry.item.name:lower() == name:lower()) then return i end
	end
end

local function choosePlace(screen)
	if MainScreen.instance.createWorld then
		local seed = settings.getText("Seed")
		if seed ~= "" then screen.seedTextBox:setText(seed) end
		if not saveName.fillIn(screen) then return end
	end
	local choice = settings.getValue("Place")
	if choice == settings.PLACE_ASK then return end
	-- The game adds "Random" to the list if there is more than one place; it has no region.
	local items, places = screen.listbox.items, {}
	for i, entry in ipairs(items) do
		if entry.item.region then places[#places + 1] = i end
	end
	if #places == 0 then return end
	local index, point
	if choice == settings.PLACE_RANDOM then
		index = places[ZombRand(#places) + 1]
	elseif choice == settings.PLACE_TYPED then
		local typed = settings.getText("TypedPlace")
		local x, y, z = typed:match("^(%d+)%s*,%s*(%d+)%s*,?%s*(%-?%d*)$")
		if not x then
			index = findPlace(items, typed)
		elseif not isClient() then
			-- The game needs the name of a real place as well.
			index, point = places[1], { posX = tonumber(x), posY = tonumber(y), posZ = tonumber(z) or 0 }
		end
	else
		index = findPlace(items, settings.PLACES[choice - settings.PLACE_TYPED])
	end
	if not index then return end
	screen.listbox.selected = index
	screen:clickNext()
	if point then
		screen.selectedRegion = { name = screen.selectedRegion.name, points = { [CharacterProfession.UNEMPLOYED:getName()] = { point } } }
	end
end

local function chooseSandbox(screen)
	local name = settings.getText("SandboxPreset")
	if chosenMode() ~= GameMode.SANDBOX or name == "" then return end
	for i, preset in ipairs(screen.presets) do
		if preset.name == name then
			screen.presetList.selected = i
			screen:onPresetChange()
			return press(screen, "PLAY")
		end
	end
end

-- An occupation or trait of a mod that is not loaded is left out by the game without a word.
local function isComplete(screen, build)
	local found = { [screen:getSelectedProf():getType():getName()] = true }
	for _, entry in ipairs(screen.listboxTraitSelected.items) do found[entry.item:getType():getName()] = true end
	for _, name in ipairs(luautils.split(build, ";")) do
		if name ~= "" and not found[name] then return false end
	end
	return true
end

local function chooseOccupation(screen)
	local choice = settings.getValue("Occupation")
	if choice == settings.CHOICE_ASK then return end
	if choice == settings.CHOICE_RANDOM then
		press(screen, "RANDOMIZE")
		-- The game's choice can cost more points than there are.
		if screen:PointToSpend() < 0 then press(screen, "RESETTRAITS") end
	else
		local name = settings.getText("SavedOccupation")
		local build = BCRC.readSaveFile()[name]
		if not build then return end
		screen:loadBuild({ options = { name }, selected = 1 })
		if not isComplete(screen, build) or screen:PointToSpend() < 0 then return end
	end
	press(screen, "NEXT")
end

local function chooseLooks(screen)
	local choice = settings.getValue("Looks")
	if choice == settings.CHOICE_ASK then return end
	if choice == settings.CHOICE_RANDOM then
		press(screen, "RANDOM")
	else
		local name = settings.getText("SavedLooks")
		if not CharacterCreationMain.readSavedOutfitFile()[name] then return end
		screen:loadOutfit({ options = { name }, selected = 1 })
	end
	press(screen, "NEXT")
end

local function isShown(screen)
	return screen ~= nil and screen:isReallyVisible()
end

local lastStep = 0

Events.OnFETick.Add(function()
	local main = MainScreen.instance
	if not main or main.inGame then return end
	local steps = {
		{ MapSpawnSelect.instance, choosePlace },
		{ main.sandOptions, chooseSandbox },
		{ main.charCreationProfession, chooseOccupation },
		{ main.charCreationMain, chooseLooks },
	}
	local current = 0
	for i, step in ipairs(steps) do
		if isShown(step[1]) then current = i end
	end
	-- Once each time a screen opens, and not after going back.
	local isForward = current > lastStep
	lastStep = current
	if isForward then steps[current][2](steps[current][1]) end
end)
