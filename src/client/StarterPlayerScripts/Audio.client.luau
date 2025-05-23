local run_service = game:GetService("RunService")

game.ReplicatedStorage.IntroFinish.OnClientEvent:Connect(function()
	game.Workspace.Ambience.Volume = 0

	run_service.RenderStepped:Connect(function()
		if game.Workspace.Ambience.Volume < 0.5 then
			game.Workspace.Ambience.Volume += 0.001
		end
	end)
end)
