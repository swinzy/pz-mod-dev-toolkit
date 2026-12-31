-- A small window that moves the time forward, either at once or by running the game very fast.
require("ISUI/ISCollapsableWindow")
local settings = require("TeamBananaDevToolkit/Settings")
local jump = require("TeamBananaDevToolkit/JumpTime")
local speedUp = require("TeamBananaDevToolkit/SpeedUpTime")

local FONT_HEIGHT = getTextManager():getFontHeight(UIFont.Small)
local GAP = 10
local ROW = FONT_HEIGHT + 6
local MODE_JUMP, MODE_SPEED_UP = 1, 2
local ONE_SECOND = 1 / 3600 -- added to a time of day, so that rounding cannot show the minute before

local function text(id)
	return getText("UI_TeamBananaDevToolkit_" .. id)
end

local TimePanel = ISCollapsableWindow:derive("TeamBananaDevToolkitTimePanel")

function TimePanel:addButton(x, y, width, title, onClick, hours)
	local button = ISButton:new(x, y, width, ROW, title, self, onClick)
	button.hours = hours
	button:initialise()
	button:instantiate()
	self:addChild(button)
	return button
end

function TimePanel:addEntry(x, y, width, value)
	local entry = ISTextEntryBox:new(value, x, y, width, ROW)
	entry:initialise()
	entry:instantiate()
	entry:setOnlyNumbers(true)
	entry.onCommandEntered = function() self:onSetTime() end
	self:addChild(entry)
	return entry
end

function TimePanel:addTickBox(x, y, width, onChange)
	local box = ISTickBox:new(x, y, width, ROW, "", self, onChange)
	box:initialise()
	box:instantiate()
	self:addChild(box)
	return box
end

function TimePanel:createChildren()
	ISCollapsableWindow.createChildren(self)
	local inner = self.width - 2 * GAP
	local y = self:titleBarHeight() + GAP
	self.clockY = y
	y = y + FONT_HEIGHT + GAP

	self.mode = self:addTickBox(GAP, y, inner, nil)
	self.mode.onlyOnePossibility = true
	self.mode:addOption(text("TimePanel_Jump"))
	self.mode:addOption(text("TimePanel_SpeedUp"))
	self.mode:setSelected(MODE_JUMP, true)
	if isClient() then self.mode:disableOption(text("TimePanel_SpeedUp"), true) end
	y = self.mode:getBottom() + GAP

	local width = (inner - 2 * GAP) / 3
	self:addButton(GAP, y, width, text("TimePanel_TenMinutes"), self.onForward, 1 / 6)
	self:addButton(GAP + width + GAP, y, width, text("TimePanel_OneHour"), self.onForward, 1)
	self:addButton(GAP + 2 * (width + GAP), y, width, text("TimePanel_OneDay"), self.onForward, 24)
	y = y + ROW + GAP

	local half = (width - GAP) / 2
	self.hour = self:addEntry(GAP, y, half, "12")
	self.minute = self:addEntry(GAP + half + GAP, y, half, "00")
	self.colonX, self.colonY = GAP + half + GAP / 2, y + 3
	self:addButton(GAP + width + GAP, y, 2 * width + GAP, text("TimePanel_SetTime"), self.onSetTime)
	y = y + ROW + GAP

	self.hide = self:addTickBox(GAP, y, inner, nil)
	self.hide:addOption(text("TimePanel_Hide"))
	self.hide:setSelected(1, true)
	if isClient() then self.hide:disableOption(text("TimePanel_Hide"), true) end
	y = self.hide:getBottom() + GAP

	self.stop = self:addButton(GAP, y, inner, text("TimePanel_Stop"), self.onStop)
	self:setHeight(self.stop:getBottom() + GAP)
end

function TimePanel:forward(hours)
	self:onStop()
	if self.mode:isSelected(MODE_SPEED_UP) then
		speedUp.start(hours, self.hide:isSelected(1))
	elseif isClient() then
		sendClientCommand("TeamBananaDevToolkit", "jumpTime", { hours = hours })
	else
		jump.start(hours)
	end
end

function TimePanel:onForward(button)
	self:forward(button.hours)
end

function TimePanel:onSetTime()
	local hour, minute = tonumber(self.hour:getText()), tonumber(self.minute:getText())
	if not hour or not minute or hour > 23 or minute > 59 then return end
	local hours = hour + minute / 60 + ONE_SECOND - getGameTime():getTimeOfDay()
	-- Never back: the game cannot undo a day.
	if hours <= 0 then hours = hours + 24 end
	self:forward(hours)
end

function TimePanel:onStop()
	jump.stop()
	speedUp.stop()
end

function TimePanel:prerender()
	self.stop:setEnable(jump.isRunning() or speedUp.isRunning())
	ISCollapsableWindow.prerender(self)
end

function TimePanel:render()
	ISCollapsableWindow.render(self)
	if self.isCollapsed then return end
	local time = getGameTime()
	local now = string.format("%d-%02d-%02d  %02d:%02d", time:getYear(), time:getMonth() + 1, time:getDay() + 1,
		time:getHour(), time:getMinutes())
	self:drawTextCentre(now, self.width / 2, self.clockY, 1, 1, 1, 1, UIFont.Small)
	self:drawTextCentre(":", self.colonX, self.colonY, 1, 1, 1, 1, UIFont.Small)
end

local function newPanel()
	local measure = getTextManager()
	local button = 0
	for _, id in ipairs({ "TenMinutes", "OneHour", "OneDay" }) do
		button = math.max(button, measure:MeasureStringX(UIFont.Small, text("TimePanel_" .. id)) + 2 * GAP)
	end
	local width = math.max(3 * button + 4 * GAP, measure:MeasureStringX(UIFont.Small, text("TimePanel_Hide")) + ROW + 4 * GAP)
	local panel = TimePanel:new(getCore():getScreenWidth() - width - 100, 100, width, 100)
	panel.title = text("TimePanel")
	panel:setResizable(false)
	panel:initialise()
	panel:addToUIManager()
	return panel
end

local panel

Events.OnGameStart.Add(function() panel = nil end)

Events.OnKeyPressed.Add(function(key)
	if key ~= settings.getValue("TimePanelKey") or key == Keyboard.KEY_NONE then return end
	local main = MainScreen.instance
	if not getPlayer() or not main or not main.inGame or main:getIsVisible() then return end
	if not panel then
		panel = newPanel()
	else
		panel:setVisible(not panel:isVisible())
	end
end)
