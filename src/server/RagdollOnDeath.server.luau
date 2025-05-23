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
				for i, v in pairs(character:GetChildren()) do
					if v:IsA("BasePart") and v.Name ~= "Head" then
						for i, j in pairs(v:GetChildren()) do
							if j:IsA("Motor6D") then
								local part0 = j.Part0
								local part1 = j.Part1
								local c0 = j.C0
								local c1 = j.C1

								local constraint = Instance.new("BallSocketConstraint", v)
								constraint.Attachment0 = Instance.new("Attachment", part0)
								constraint.Attachment1 = Instance.new("Attachment", part1)

								constraint.Attachment0.CFrame = c0
								constraint.Attachment1.CFrame = c1

								j:Destroy()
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
