local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local remote = ReplicatedStorage:WaitForChild("EquipSequenceEvent")
local player = Players.LocalPlayer
local player_gui = player:WaitForChild("PlayerGui")
local assets_folder = ReplicatedStorage:WaitForChild("Assets")

local function InsertGui(gui_names)
	for _, gui_name in ipairs(gui_names) do
		task.spawn(function()
			local source_gui = assets_folder:FindFirstChild(gui_name)
			if not source_gui then
				warn("[EquipSequence] GUI not found in Assets:", gui_name)
				return
			end
			local existing_gui = player_gui:FindFirstChild(gui_name)
			if existing_gui then
				for _, child in ipairs(source_gui:GetChildren()) do
					child:Clone().Parent = existing_gui
				end
			else
				source_gui:Clone().Parent = player_gui
			end
		end)
	end
end

local function PlaySounds(sounds)
	for _, sound_name in ipairs(sounds) do
		task.spawn(function()
			local sound = assets_folder:FindFirstChild(sound_name)
			if not sound then
				warn("[EquipSequence] Sound not found in Assets:", sound_name)
				return
			end
			local sound_clone = sound:Clone()
			sound_clone.Parent = workspace
			sound_clone:Play()
			sound_clone.Ended:Wait()
			sound_clone:Destroy()
		end)
	end
end

remote.OnClientEvent:Connect(function(sounds, guis)
	if guis and #guis > 0 then
		InsertGui(guis)
	end
	if sounds and #sounds > 0 then
		PlaySounds(sounds)
	end
end)
