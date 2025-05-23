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
				local existing_gui = game.Players.LocalPlayer.PlayerGui:FindFirstChild(gui_name)

				if lp_gui then
					if existing_gui then
						for _, child in ipairs(lp_gui:GetChildren()) do
							local gui_child_clone = child:Clone()
							gui_child_clone.Parent = existing_gui
						end
					else
						local gui_clone = lp_gui:Clone()
						gui_clone.Parent = game.Players.LocalPlayer.PlayerGui
					end
				end
			end
		end)
	end
end)
