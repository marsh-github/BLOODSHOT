local remote = game.ReplicatedStorage["EquipSequenceEvent"]

remote.OnClientEvent:Connect(function(sounds, gui)
	if sounds and #sounds > 0 then
		task.spawn(function()
			for _, sound_name in ipairs(sounds) do
				local sound = game.ReplicatedStorage[sound_name]

				if sound then
					local sound_clone = sound:Clone()
					sound_clone.Parent = workspace
					sound_clone:Play()
					sound_clone.Ended:Wait()
					sound_clone:Destroy()
				end
			end
		end)
	end

	if gui and #gui > 0 then
		task.spawn(function()
			for _, gui_name in ipairs(gui) do
				local lp_gui = game.ReplicatedStorage[gui_name]

				if lp_gui then
					local gui_clone = lp_gui:Clone()
					gui_clone.Parent = game.Players.LocalPlayer.PlayerGui
				end
			end
		end)
	end
end)
