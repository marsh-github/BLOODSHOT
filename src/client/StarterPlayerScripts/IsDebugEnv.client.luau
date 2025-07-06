local ReplicatedStorage = game:GetService("ReplicatedStorage")
local _SYNC = require(ReplicatedStorage.Shared._SYNC)

local debounce = false

_SYNC:OnChanged("YZ_INTRO_FINISH_").Event:Connect(function()
	if _SYNC.YZ_INTRO_FINISH_ == true and debounce == false then
		if (game["Run Service"]:IsStudio() == false) or _SYNC.YZ_DEBUG_ then
			game.Players.LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson

			debounce = true
		end
	end
end)
