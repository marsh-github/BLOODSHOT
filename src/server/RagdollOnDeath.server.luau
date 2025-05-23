--[[
-- File:            RagdollOnDeath.luau
-- Purpose:         To allow for realistic character ragdolling physics on death.
-- Author:          NotMarshh
-- Date:            5/22/2025
-- Last updated:    5/22/2025
-- ]]
-- i wrote this in like 2 seconds sorry for sloppy code djsjsjsjsjsj

game.Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function(character)
		character.Humanoid.BreakJointsOnDeath = false

		-- R6 port
		character.Humanoid.Died:Connect(function()
			-- humanoidrootpart integrity check
			if character.HumanoidRootPart then
				for _, child in pairs(character:GetChildren()) do
					if child:IsA("BasePart") and child.Name ~= "Head" then
						for _, decendant in pairs(child:GetChildren()) do
							if decendant:IsA("Motor6D") then
								local part0 = decendant.Part0
								local part1 = decendant.Part1
								local c0 = decendant.C0
								local c1 = decendant.C1

								local attachment0 = Instance.new("Attachment")
								attachment0.Parent = part0
								local attachment1 = Instance.new("Attachment")
								attachment1.Parent = part1

								local constraint = Instance.new("BallSocketConstraint")
								constraint.Parent = child
								constraint.Attachment0 = attachment0
								constraint.Attachment1 = attachment1
								constraint.LimitsEnabled = true
								constraint.TwistLimitsEnabled = true

								constraint.Attachment0.CFrame = c0
								constraint.Attachment1.CFrame = c1

								decendant:Destroy()
							end
						end
					end
				end

				local force = 100
				local direction = character.HumanoidRootPart.CFrame.LookVector
				character.HumanoidRootPart:ApplyImpulse(direction * force)
			end
		end)
	end)
end)
