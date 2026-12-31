-- On a server the time is the server's, so the panel asks the server to move it.
if not isServer() then return end

local jump = require("TeamBananaDevToolkit/JumpTime")

local MAX_HOURS = 24

Events.OnClientCommand.Add(function(module, command, player, args)
	if module ~= "TeamBananaDevToolkit" or command ~= "jumpTime" then return end
	-- The same right as for the game's own command /setTimeSpeed.
	if not player:getRole():hasCapability(Capability.ConnectWithDebug) then return end
	local hours = tonumber(args.hours)
	if hours and hours > 0 and hours <= MAX_HOURS then jump.start(hours) end
end)
