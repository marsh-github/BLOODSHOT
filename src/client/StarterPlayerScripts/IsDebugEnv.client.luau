local ReplicatedStorage = game:GetService("ReplicatedStorage")
local _SYNC = require(ReplicatedStorage.Shared._SYNC)

game.ReplicatedStorage.IntroFinish.OnClientEvent:Connect(function()
	if (game["Run Service"]:IsStudio() == false) or _SYNC.YZ_DEBUG_ then
		game.Players.LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	end
end)
