-- Runs the game very fast until a given time, single player only. Everything in between is simulated.
-- The game goes back to normal speed for many reasons, such as a zombie close by, so the speed is set again and again.
local MAX_SPEED = 125 -- how fast the game itself runs while everybody sleeps
local MAX_MINUTES_PER_FRAME = 0.9 -- so that EveryOneMinute comes for every minute
local LET_GO_MS = 3000 -- the longest wait for zombies to end an attack

local speedUp = {}

local endAge
local isHidden
local waitUntil
local hiddenPlayers = {}
local calmZombies = {}

local function eachPlayer(call)
	for i = 0, getNumActivePlayers() - 1 do
		local player = getSpecificPlayer(i)
		if player then call(player) end
	end
end

local function hide(player)
	-- The game allows this only in debug mode. There it also keeps a zombie close by from slowing down the player's needs.
	if player:isGhostMode() then return end
	player:setGhostMode(true)
	hiddenPlayers[#hiddenPlayers + 1] = player
end

local function calm(zombie)
	if not instanceof(zombie:getTarget(), "IsoPlayer") then return end
	zombie:setTarget(nil)
	if zombie:isUseless() then return end
	zombie:setUseless(true)
	calmZombies[#calmZombies + 1] = zombie
end

local function isAttacked()
	local zombies = getCell():getZombieList()
	for i = 0, zombies:size() - 1 do
		if zombies:get(i):isZombieAttacking() then return true end
	end
	return false
end

local function isMovedByPlayer(player)
	local vehicle = player:getVehicle()
	if vehicle then return math.abs(vehicle:getCurrentSpeedKmHour()) > 1 end
	return player:isJustMoved() and not player:hasPath() and not player:isCurrentActionPathfinding()
end

local function setSpeed()
	-- Paused: go on when the game does.
	if waitUntil or getGameSpeed() == 0 then return end
	local time = getGameTime()
	local left = endAge - time:getWorldAgeHours()
	if left <= 0 then return end
	local minutesPerFrame = 60 * time:getMultiplier() / time:getTrueMultiplier() / time:getMinutesPerDay() / 120
	local minutes = math.min(MAX_MINUTES_PER_FRAME, left * 60)
	time:setMultiplier(math.max(1, math.min(MAX_SPEED, minutes / minutesPerFrame)))
end

local function onZombieUpdate(zombie)
	if isHidden then calm(zombie) end
	setSpeed()
end

local function onTick()
	local isOver = getGameTime():getWorldAgeHours() >= endAge
	eachPlayer(function(player) isOver = isOver or player:isDead() or isMovedByPlayer(player) end)
	if isOver then return speedUp.stop() end
	-- An attack that has begun goes on, and at this speed it kills within a few frames.
	if waitUntil and (getTimestampMs() > waitUntil or not isAttacked()) then waitUntil = nil end
	setSpeed()
end

function speedUp.isRunning()
	return endAge ~= nil
end

function speedUp.stop()
	if not endAge then return end
	endAge = nil
	Events.OnTick.Remove(onTick)
	Events.OnPlayerUpdate.Remove(setSpeed)
	Events.OnZombieUpdate.Remove(onZombieUpdate)
	for _, player in ipairs(hiddenPlayers) do player:setGhostMode(false) end
	for _, zombie in ipairs(calmZombies) do zombie:setUseless(false) end
	hiddenPlayers, calmZombies = {}, {}
	if getGameSpeed() ~= 0 then setGameSpeed(1) end
end

function speedUp.start(hours, areZombiesCalm)
	speedUp.stop()
	endAge = getGameTime():getWorldAgeHours() + hours
	isHidden = areZombiesCalm
	waitUntil = isHidden and getTimestampMs() + LET_GO_MS or nil
	if isHidden then eachPlayer(hide) end
	setGameSpeed(1)
	Events.OnTick.Add(onTick)
	-- The game looks for zombies close by after the first of these events and moves the clock after the second.
	Events.OnPlayerUpdate.Add(setSpeed)
	Events.OnZombieUpdate.Add(onZombieUpdate)
end

-- So that nothing of this gets into a saved game.
Events.OnSave.Add(speedUp.stop)

return speedUp
