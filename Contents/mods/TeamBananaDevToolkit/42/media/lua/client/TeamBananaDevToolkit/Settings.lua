-- The settings under Options > Mods.
local ID = "TeamBananaDevToolkit"
local TEXT = "UI_TeamBananaDevToolkit_"

local settings = {}

settings.NEW_SAVE_LABEL = "TeamBananaDevToolkit_NewSaveLabel" -- not shown: SaveName.lua puts its own label there

-- The game saves the number of the chosen entry, so the order of these lists must stay as it is.
settings.CHOICE_ASK, settings.CHOICE_RANDOM, settings.CHOICE_SAVED = 1, 2, 3 -- occupation and looks
settings.RULES_ASK = 1 -- then one entry for each of these
settings.MODES = { GameMode.APOCALYPSE, GameMode.OUTBREAK, GameMode.EXTINCTION, GameMode.RISING, GameMode.SANDBOX }
settings.PLACE_ASK, settings.PLACE_RANDOM, settings.PLACE_TYPED = 1, 2, 3 -- then one entry for each of these
settings.PLACES = {
	"Muldraugh, KY", "Riverside, KY", "Rosewood, KY", "West Point, KY", "Brandenburg, KY", "Echo Creek, KY",
	"Ekron, KY", "Fallas Lake, KY", "Irvington, KY", "March Ridge, KY", "Valley Station, KY",
}

local options = PZAPI.ModOptions:create(ID, TEXT .. "Title")

local function addTickBox(id)
	options:addTickBox(id, TEXT .. id, true, TEXT .. id .. "_Tooltip")
end

local function addTextEntry(id)
	options:addTextEntry(id, TEXT .. id, "", TEXT .. id .. "_Tooltip")
end

local function addComboBox(id, entries, default)
	local option = options:addComboBox(id, TEXT .. id)
	for i, entry in ipairs(entries) do option:addItem(entry, i == default) end
end

local function placeNames()
	local names = { TEXT .. "Ask", TEXT .. "Random", TEXT .. "Place_Typed" }
	for _, place in ipairs(settings.PLACES) do
		local info = getMapInfo(place)
		local name = info and info.title or place
		if info and info.only_for_game_mode then name = getText(TEXT .. "Place_SandboxOnly", name) end
		names[#names + 1] = name
	end
	return names
end

addTickBox("SkipLogos")
addTickBox("SkipOpening")
addTickBox("HideSurvivalGuide")
options:addKeyBind("TimePanelKey", TEXT .. "TimePanelKey", Keyboard.KEY_HOME)

options:addTitle(TEXT .. "NewGame")
local rules = { TEXT .. "Ask" }
for _, mode in ipairs(settings.MODES) do rules[#rules + 1] = mode:getTitle() end
addComboBox("Rules", rules, 2)
addTextEntry("SandboxPreset")
addTextEntry("SaveName")
addTickBox("NumberSaves")
addTextEntry("NextNumber")
options:addDescription(settings.NEW_SAVE_LABEL)
addTextEntry("Seed")
addComboBox("Place", placeNames(), settings.PLACE_RANDOM)
addTextEntry("TypedPlace")
addComboBox("Occupation", { TEXT .. "Ask", TEXT .. "Random", TEXT .. "Saved" }, settings.CHOICE_RANDOM)
addTextEntry("SavedOccupation")
addComboBox("Looks", { TEXT .. "Ask", TEXT .. "Random", TEXT .. "Saved" }, settings.CHOICE_RANDOM)
addTextEntry("SavedLooks")

local isLoaded = false

function settings.getOption(id)
	return options:getOption(id)
end

function settings.getValue(id)
	-- The game reads the saved settings when it makes its options screen, which is later than the logos.
	if not isLoaded then
		isLoaded = true
		PZAPI.ModOptions:load()
	end
	return options:getOption(id):getValue()
end

function settings.setValue(id, value)
	settings.getValue(id) -- so that saving does not lose what was saved before
	options:getOption(id):setValue(value)
	PZAPI.ModOptions:save()
end

function settings.isOn(id)
	return settings.getValue(id) == true
end

function settings.getText(id)
	return luautils.trim(settings.getValue(id) or "")
end

return settings
