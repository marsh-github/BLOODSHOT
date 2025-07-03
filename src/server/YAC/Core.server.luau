--[[
-- File:            Core.server.luau
-- Purpose:         CoreScript of the yahzah anti-cheat system.
-- Author:          NotMarshh
-- Date:            5/22/2025
-- Last updated:    5/22/2025
-- ]]
local Common = require(script.Parent.Common)

game.Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart")

		--! First Speed Test
		spawn(function()
			local average
			local samples = { Vector3.new(0, 0, 0) }

			table.clear(samples)
			while task.wait() do
				task.wait(3)
				if not player.Parent then
					return
				end

				local previous_pos = character.HumanoidRootPart.Position
				task.wait(3)
				local current_pos = character.HumanoidRootPart.Position

				local difference = (current_pos - previous_pos).Magnitude
				table.insert(samples, difference)

				if #samples > 10 then
					table.remove(samples, 1)
				end

				local sum = 0
				for _, diff in ipairs(samples) do
					sum = sum + diff
				end
				average = sum / #samples

				if difference > average * 2 then
					local inst_value = Instance.new("IntValue")
					inst_value.Parent = script.Parent:FindFirstChild("SuspicousPlayers")
					inst_value.Name = player.Name
					inst_value.Value = player.UserId
				end
			end
		end)

		--! Second Speed Test
		local test_duration = 2 -- This is the amount of time we want to wait in between collecting character positions
		spawn(function()
			while task.wait() do
				-- Iterate all players that were previously flagged as suspicous
				for _, lp_player in ipairs(script.Parent.SuspicousPlayers:GetChildren()) do
					-- Just some integrity checks
					if not lp_player:IsA("IntValue") then
						continue
					end

					if not (player.Name == lp_player.Name) and not (player.UserId == lp_player.Value) then
						continue
					end

					local root = character:WaitForChild("HumanoidRootPart")
					local spos = Vector3.new(root.Position.X, 0, root.Position.Z)
					task.wait(test_duration)
					local epos = Vector3.new(root.Position.X, 0, root.Position.Z)
					local client_walkspeed = ((spos - epos) * Vector3.new(1, 0, 1)).Magnitude / test_duration
					-- If the players estimated walkspeed is bigger than the MaxVelocity, proceed
					if math.round(client_walkspeed) > script.Parent.MaxVelocity.Value then
						-- If the serversided WalkSpeed value for the player doesnt match up with the client one, punish
						if character.Humanoid.WalkSpeed ~= math.round(client_walkspeed) then
							Common.PunishPlayer(player, "Suspicous character model positions!")
						end
					end
				end
			end
		end)

		local void: boolean = false

		--! Void test
		spawn(function()
			local humanoid_root_part = character.HumanoidRootPart
			local humanoid = character:WaitForChild("Humanoid")
			local min_height = game.Workspace.FallenPartsDestroyHeight

			while task.wait() do
				if not humanoid_root_part.Parent then
					return
				end

				local velocity = humanoid_root_part.Velocity
				local ray_origin = humanoid_root_part.Position
				local ray_direction = Vector3.new(0, min_height - humanoid_root_part.Position.Y, 0)

				local ray_parameters = RaycastParams.new()
				ray_parameters.FilterDescendantsInstances = { character }
				ray_parameters.FilterType = Enum.RaycastFilterType.Exclude

				local result = workspace:Raycast(ray_origin, ray_direction, ray_parameters)

				-- Skip void check if climbing, jumping, or swimming
				local state = humanoid:GetState()
				if
					state == Enum.HumanoidStateType.Climbing
					or state == Enum.HumanoidStateType.Jumping
					or state == Enum.HumanoidStateType.Swimming
				then
					void = false
					continue
				end

				if not result and velocity.Y > -5 then
					void = true
				else
					void = false
				end
			end
		end)

		--! Air test
		spawn(function()
			local fly_start_time = nil
			local last_ground_time = tick()

			local humanoid_root_part = character.HumanoidRootPart
			local humanoid = character:WaitForChild("Humanoid")

			while task.wait() do
				if not humanoid_root_part.Parent then
					return
				end

				local velocity = humanoid_root_part.Velocity
				local ray_origin = humanoid_root_part.Position
				local ray_direction = Vector3.new(0, -10, 0)

				local ray_parameters = RaycastParams.new()
				ray_parameters.FilterDescendantsInstances = { character }
				ray_parameters.FilterType = Enum.RaycastFilterType.Exclude

				local result = workspace:Raycast(ray_origin, ray_direction, ray_parameters)

				local state = humanoid:GetState()
				-- Skip air/fly check if climbing, jumping, or swimming
				if
					state == Enum.HumanoidStateType.Climbing
					or state == Enum.HumanoidStateType.Jumping
					or state == Enum.HumanoidStateType.Swimming
				then
					fly_start_time = nil
					last_ground_time = tick()
					continue
				end

				if result then
					last_ground_time = tick()
				end

				local time_since_grounded = tick() - last_ground_time

				-- If player is not touching the ground for too long and not falling naturally
				if not result and time_since_grounded > 3 and velocity.Y > -5 then
					if not fly_start_time then
						fly_start_time = tick()
					end

					-- If flying for too long, proceed with void test
					if tick() - fly_start_time > 2 then
						-- And if the player doesn't pass the void test, punish
						if void == false then
							print("not falling in void, punish!")
							Common.PunishPlayer(player, "Raycast distance too high!")
						end
					end
				else
					fly_start_time = nil
				end
			end
		end)
	end)
end)
