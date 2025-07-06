local ReplicatedStorage = game:GetService("ReplicatedStorage")
local _SYNC = require(ReplicatedStorage.Shared._SYNC) or require(ReplicatedStorage.Shared:WaitForChild("_SYNC"))
local RunService = game:GetService("RunService")

local debounce = false

_SYNC:OnChanged("YZ_LOADED_FINISH_").Event:Connect(function()
	if _SYNC.YZ_LOADED_FINISH_ == true and debounce == false then
		game.Workspace.Ambience.Volume = 0

		local connection: RBXScriptConnection
		connection = RunService.RenderStepped:Connect(function()
			if game.Workspace.Ambience.Volume < 0.5 then
				game.Workspace.Ambience.Volume += 0.001
			else
				connection:Disconnect()
			end
		end)

		debounce = true
	end
end)
