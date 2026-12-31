-- The name of a new save. With numbering on, it gets the number after the highest there is, or once the number
-- that the player wrote. A name or number that the player wrote replaces the save that has it.
local settings = require("TeamBananaDevToolkit/Settings")

local saveName = {}

local replacing -- the name that may replace a save
local numberedByPlayer -- the name with the number that the player wrote

local function folderOf(name)
	return getWorld():getGameMode():toString() .. getFileSeparator() .. name
end

local function isValid(name)
	return name ~= "" and not luautils.stringStarts(name, ".") and not luautils.stringEnds(name, ".")
end

-- The highest number in use after this name, in all game modes.
local function highestNumber(name)
	local highest = 0
	for _, folder in ipairs(getFullSaveDirectoryTable()) do
		local other, number = folder:match("([^/\\]+)%-(%d+)$")
		if other and other:lower() == name:lower() then highest = math.max(highest, tonumber(number)) end
	end
	return highest
end

-- The name for these settings, or nil if the game cannot use them, and the number that comes next by itself.
local function newName(written, isNumbered, writtenNumber)
	local name = sanitizeWorldName(written)
	if not isValid(name) then return nil end
	if not isNumbered then return name end
	local nextNumber = highestNumber(name) + 1
	if writtenNumber == "" then return string.format("%s-%d", name, nextNumber), nextNumber end
	if not writtenNumber:match("^%d+$") then return nil, nextNumber end
	return string.format("%s-%d", name, tonumber(writtenNumber)), nextNumber
end

local NEW_SAVE = "UI_TeamBananaDevToolkit_NewSave"
local label

-- Shows under Options > Mods what the settings on the screen lead to: the next number in its empty field, and the name.
local function showNewName()
	local name, isNumbered = settings.getOption("SaveName").element, settings.getOption("NumberSaves").element
	local number = settings.getOption("NextNumber").element
	if not name or not isNumbered or not number or not label then return end
	local written = luautils.trim(name:getInternalText())
	local result, nextNumber = newName(written, isNumbered:isSelected(1), luautils.trim(number:getInternalText()))
	number:setPlaceholderText(nextNumber and string.format("%d", nextNumber) or "")
	if written == "" then
		result = getText(NEW_SAVE .. "_Date")
	elseif not result then
		result = getText(NEW_SAVE .. "_Invalid")
	end
	label:setName(getText(NEW_SAVE, result))
end

for _, id in ipairs({ "SaveName", "NumberSaves", "NextNumber" }) do
	settings.getOption(id).onChange = showNewName
end

local toUI = MainOptions.toUI
function MainOptions:toUI()
	toUI(self)
	showNewName()
end

-- The game keeps no hold of the descriptions that it adds, so their text could not change.
local addDescription = MainOptions.addDescription
function MainOptions:addDescription(x, y, text)
	if text ~= getText(settings.NEW_SAVE_LABEL) then return addDescription(self, x, y, text) end
	local height = getTextManager():getFontHeight(UIFont.Small) + 6
	label = ISLabel:new(x + 20, y + self.addY, height, "", 1, 1, 1, 1, UIFont.Small, true)
	label:initialise()
	self.mainPanel:addChild(label)
	self.addY = self.addY + height + 10
end

-- Fills in the name. Returns false if the game cannot use it.
function saveName.fillIn(screen)
	replacing, numberedByPlayer = nil, nil
	local written, writtenNumber = settings.getText("SaveName"), settings.getText("NextNumber")
	if written == "" then return true end
	local isNumbered = settings.isOn("NumberSaves")
	local name = newName(written, isNumbered, writtenNumber)
	screen.textEntry:setText(name or sanitizeWorldName(written))
	if not name then return false end
	if not isNumbered or writtenNumber ~= "" then
		replacing = name
		-- The screen looks up once for each name whether it is taken, and then blocks it.
		screen.checkExistsName, screen.checkExist = folderOf(name), false
	end
	if isNumbered and writtenNumber ~= "" then numberedByPlayer = name end
	return true
end

local function isReplaced(name)
	return MainScreen.instance.createWorld and not MainScreen.instance.inGame
		and name ~= nil and name == replacing and checkSaveFolderExists(folderOf(name))
end

-- The old save goes only when the new one is made, so that going back loses nothing.
local onLooksButton = CharacterCreationMain.onOptionMouseDown
function CharacterCreationMain:onOptionMouseDown(button, x, y)
	if button.internal == "NEXT" and MainScreen.instance.createWorld and not MainScreen.instance.inGame then
		local name = getWorld():getWorld()
		if isReplaced(name) then
			print("TeamBananaDevToolkit: replacing the save " .. folderOf(name))
			deleteSave(folderOf(name))
		end
		-- The number counts once; from then on the saves are counted.
		if name == numberedByPlayer then settings.setValue("NextNumber", "") end
		replacing, numberedByPlayer = nil, nil
	end
	onLooksButton(self, button, x, y)
end

-- With the old save still there, the game takes its sandbox settings as given and leaves out their screen.
local clickNext = MapSpawnSelect.clickNext
function MapSpawnSelect:clickNext()
	clickNext(self)
	local main = MainScreen.instance
	if getWorld():getGameMode() ~= GameMode.SANDBOX or not main.charCreationProfession:isVisible() then return end
	if not isReplaced(getWorld():getWorld()) then return end
	main.charCreationProfession:setVisible(false)
	main.sandOptions.previousScreen = "MapSpawnSelect"
	main.sandOptions:setVisible(true, self.joyfocus)
end

return saveName
