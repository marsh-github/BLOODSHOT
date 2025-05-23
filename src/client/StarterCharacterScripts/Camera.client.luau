--[[
-- File:            Camera.client.luau
-- Purpose:         Apply smoothing to the mouse when in first-person.
-- Author:          NotMarshh
-- Date:            5/22/2025
-- Last updated:    5/22/2025
-- ]]
local run_service = game:GetService("RunService")
local players = game:GetService("Players")
local user_input_service = game:GetService("UserInputService")

local player = players.LocalPlayer
local camera = workspace.CurrentCamera

-- Configurable parameters
local sensitivity = 0.2
local filtering_enabled = true -- Mimics GoldSrc's "m_filter 1"

local previous_delta = Vector2.new(0, 0)
local rotation = Vector2.new(0, 0)

--- Returns true if the camera is in first-person mode
-- First-person is determined by proximity between camera position and focus
-- @return boolean
local function IsFirstPerson()
	local camera_subject = camera.CameraSubject
	local character = player.Character
	if not character or not camera_subject then
		return false
	end

	-- Check if the camera is within 1 stud of the focus point (approximates first-person)
	return (camera.Focus.Position - camera.CFrame.Position).Magnitude < 1
end

-- Main loop: apply GoldSrc-style filtered input if in first-person
run_service.RenderStepped:Connect(function(delta_time)
	if not IsFirstPerson() then
		return
	end

	local current_delta = user_input_service:GetMouseDelta() * sensitivity

	-- GoldSrc-style filtering: average with previous frame
	local used_delta = filtering_enabled and (current_delta + previous_delta) * 0.5 or current_delta

	-- Store for next frame
	previous_delta = current_delta

	-- Update rotation
	rotation += Vector2.new(-used_delta.Y, -used_delta.X)
	rotation = Vector2.new(math.clamp(rotation.X, -80, 80), rotation.Y)

	-- Apply the camera rotation (first-person override)
	camera.CFrame = CFrame.new(camera.CFrame.Position)
		* CFrame.Angles(0, math.rad(rotation.Y), 0)
		* CFrame.Angles(math.rad(rotation.X), 0, 0)
end)
