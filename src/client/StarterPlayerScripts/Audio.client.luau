local ReplicatedStorage = game:GetService("ReplicatedStorage")
local _SYNC = require(ReplicatedStorage.Shared._SYNC) or require(ReplicatedStorage.Shared:WaitForChild("_SYNC"))
local RunService = game:GetService("RunService")
local camera = workspace.CurrentCamera

-- Create invisible ear parts
local leftEar = Instance.new("Part")
leftEar.Name = "LeftEar"
leftEar.Anchored = true
leftEar.CanCollide = false
leftEar.Transparency = 1
leftEar.Size = Vector3.new(1, 1, 1)
leftEar.Parent = workspace

local rightEar = leftEar:Clone()
rightEar.Name = "RightEar"
rightEar.Parent = workspace

-- Create stereo wind sounds
local wind_left = Instance.new("Sound")
wind_left.Name = "wind_left"
wind_left.SoundId = "rbxassetid://91306681238473"
wind_left.Looped = true
wind_left.Volume = 0 -- Start silent
wind_left.RollOffMode = Enum.RollOffMode.Linear
wind_left.EmitterSize = 30
wind_left.MaxDistance = 100
wind_left.Parent = leftEar

local wind_right = wind_left:Clone()
wind_right.Name = "wind_right"
wind_right.Parent = rightEar

-- Variables
local debounce = false
local time_accumulator = 0
local fade_timer = 0
local fade_in_duration = 5
local volume_multiplier = 0.5 -- master control (can be faded externally)
_SYNC.YZ_AMBIENT_VOLUME_ = volume_multiplier

-- Easing function
local function easeInOutSine(t)
	return -(math.cos(math.pi * t) - 1) / 2
end

_SYNC:OnChanged("YZ_AMBIENT_VOLUME_").Event:Connect(function()
	volume_multiplier = _SYNC.YZ_AMBIENT_VOLUME_
end)

-- Sync to game start
_SYNC:OnChanged("YZ_LOADED_FINISH_").Event:Connect(function()
	if _SYNC.YZ_LOADED_FINISH_ == true and not debounce then
		debounce = true

		wind_left:Play()
		wind_right:Play()

		RunService.RenderStepped:Connect(function(dt)
			time_accumulator += dt

			-- Position "ears" on either side of camera
			local camCF = camera.CFrame
			local rightVector = camCF.RightVector
			local offset = 1.5 -- spacing between ears

			leftEar.Position = camCF.Position - rightVector * offset
			rightEar.Position = camCF.Position + rightVector * offset

			-- Stereo simulation via volume
			local raw_pan = (math.sin(time_accumulator * 0.3) + 1) / 2
			local pan_factor = easeInOutSine(raw_pan)

			local left_volume = (1 - pan_factor) * volume_multiplier
			local right_volume = pan_factor * volume_multiplier

			-- Smooth fade-in (you can also fade these manually from another script)
			if fade_timer < fade_in_duration then
				fade_timer += dt
				local fade_alpha = math.clamp(fade_timer / fade_in_duration, 0, 1)
				wind_left.Volume = left_volume * fade_alpha
				wind_right.Volume = right_volume * fade_alpha
			else
				wind_left.Volume = left_volume
				wind_right.Volume = right_volume
			end

			-- Subtle pitch modulation
			local pitch_variation = 1 + 0.02 * math.cos(time_accumulator * 0.2)
			wind_left.PlaybackSpeed = pitch_variation
			wind_right.PlaybackSpeed = pitch_variation
		end)
	end
end)
