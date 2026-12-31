-- Moves the clock forward at once. Nothing in between is simulated.
-- The game counts a date at 0:00 and a survived day at 7:00, and only if the clock passes them by itself.
-- So the clock stops just before each of them on the way.
local DAY_COUNTS_AT = 7
local JUST_BEFORE = 0.00001 -- hours

local jump = {}

local endAge, endTime

local function onTick()
	local time = getGameTime()
	local now = time:getTimeOfDay()
	local left = endAge - time:getWorldAgeHours()
	local stop = now <= DAY_COUNTS_AT and DAY_COUNTS_AT or 24
	if left > 0 and now + left >= stop then
		if now < stop - 2 * JUST_BEFORE then time:setTimeOfDay(stop - JUST_BEFORE) end
		return
	end
	if left > 0 then time:setTimeOfDay(endTime) end
	jump.stop()
end

function jump.isRunning()
	return endAge ~= nil
end

function jump.stop()
	Events.OnTick.Remove(onTick)
	endAge = nil
end

function jump.start(hours)
	jump.stop()
	local time = getGameTime()
	endAge = time:getWorldAgeHours() + hours
	endTime = (time:getTimeOfDay() + hours) % 24
	Events.OnTick.Add(onTick)
end

return jump
