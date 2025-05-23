local ReplicatedStorage = game:GetService("ReplicatedStorage")
local _SYNC = require(ReplicatedStorage.Shared._SYNC)

game.ReplicatedStorage.IntroFinish.OnClientEvent:Connect(function()
	if game["Run Service"]:IsStudio() == false then
		game.Players.LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
		_SYNC.YZ_DEBUG_ = true
	end
end)
