local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Gizmos = require(ReplicatedStorage.Shared.Gizmo)
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local controls = require(player.PlayerScripts:FindFirstChild("PlayerModule")):GetControls()
local character = player.Character or script.Parent.Parent or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")

local VELOCITY_CLAMP_VALUE = 80 -- Velocity speed cap, even while bhopping
local MAX_VELOCITY_AIR = 2.2
local MAX_VELOCITY_GROUND = 21.5
local STOP_SPEED = 5.4
local FRICTION = 4
local GROUNDED_VALUE = false
local DRAW_DEBUG = false

local velocity = Vector3.new()
local isCrouching = false
local isSliding = false

local function isOnWall()
	local boxcastParams = OverlapParams.new()
	boxcastParams.FilterDescendantsInstances = { character }
	boxcastParams.FilterType = Enum.RaycastFilterType.Exclude
	boxcastParams.RespectCanCollide = true
	boxcastParams.MaxParts = 1
	local boxResult = workspace:GetPartBoundsInBox(root.CFrame, root.Size * 2.5, boxcastParams)
	return #boxResult > 0
end

local function getWallNormal()
	local boxcastParams = OverlapParams.new()
	boxcastParams.FilterDescendantsInstances = { character }
	boxcastParams.FilterType = Enum.RaycastFilterType.Exclude
	boxcastParams.RespectCanCollide = true
	boxcastParams.MaxParts = 1
	local boxResult = workspace:GetPartBoundsInBox(root.CFrame, root.Size * 2.5, boxcastParams)
	if #boxResult > 0 then
		local raycastParams = RaycastParams.new()
		raycastParams.RespectCanCollide = true
		raycastParams.FilterDescendantsInstances = { character }
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		local rayResult = workspace:Raycast(root.Position, boxResult[1].Position - root.Position, raycastParams)
		if rayResult then
			return rayResult.Normal
		end
	end
	return Vector3.zero
end

local function getFloorNormal()
	local raycastParams = RaycastParams.new()
	raycastParams.RespectCanCollide = true
	raycastParams.FilterDescendantsInstances = { character, CollectionService:GetTagged("Surf") }
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local rayResult = workspace:Raycast(root.Position, root.CFrame.UpVector * -3.3, raycastParams)
	if rayResult then
		return rayResult.Normal
	end
	return Vector3.zero
end

local function isOnFloorRaycast()
	local raycastParams = RaycastParams.new()
	raycastParams.RespectCanCollide = true
	raycastParams.FilterDescendantsInstances = { character, CollectionService:GetTagged("Surf") }
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local rayResult = workspace:Raycast(root.Position, root.CFrame.UpVector * -3.3, raycastParams)
	return rayResult ~= nil
end

local function normalizeVector(vec)
	if vec.Magnitude > 0.01 then
		return vec.Unit
	end
	return vec
end

local function isOnFloor()
	return isOnFloorRaycast()
end

local function shouldSurf()
	if isOnFloor() then
		return false
	end
	local boxcastParams = OverlapParams.new()
	boxcastParams.FilterDescendantsInstances = { character }
	boxcastParams.FilterType = Enum.RaycastFilterType.Exclude
	boxcastParams.RespectCanCollide = true
	boxcastParams.MaxParts = 1
	local boxResult = workspace:GetPartBoundsInBox(root.CFrame, root.Size * 2.5, boxcastParams)
	if #boxResult > 0 then
		return boxResult[1]:HasTag("Surf")
	end
	return false
end

local function clipVelocity(normal, overbounce)
	local correctionAmount = 0
	local correctionDir = Vector3.zero
	local moveVector = normalizeVector(root.AssemblyLinearVelocity)

	correctionAmount = moveVector:Dot(normal) * overbounce
	correctionDir = normal * correctionAmount
	root.AssemblyLinearVelocity -= correctionDir
end

local function accelerate(wishDir, maxVelocity, delta)
	local currentSpeed = velocity:Dot(wishDir)
	local addSpeed = math.clamp(maxVelocity - currentSpeed, 0, (10 * MAX_VELOCITY_GROUND) * delta)
	return velocity + addSpeed * wishDir
end

local function updateVelocityLadder(wishDir, delta)
	return velocity:Lerp(wishDir * MAX_VELOCITY_GROUND, delta * 5)
end

local function updateVelocityGround(wishDir, delta)
	if humanoid:GetState() == Enum.HumanoidStateType.Climbing then
		return updateVelocityLadder(wishDir, delta)
	end

	local speed = velocity.Magnitude
	if speed ~= 0 then
		local control = math.max(STOP_SPEED, speed)
		local drop = control * FRICTION * delta
		velocity *= math.max(speed - drop, 0) / speed
	end

	clipVelocity(getFloorNormal(), 1)
	return accelerate(wishDir, MAX_VELOCITY_GROUND, delta)
end

local function updateVelocityAir(wishDir, delta)
	if humanoid:GetState() == Enum.HumanoidStateType.Climbing then
		return updateVelocityLadder(wishDir, delta)
	end
	local acceledVel = accelerate(wishDir, MAX_VELOCITY_AIR, delta)
	if isOnWall() then
		clipVelocity(getWallNormal(), 1)
		if shouldSurf() then
			humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		end
	end
	return acceledVel
end

local function processMovement(delta)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Landed, not shouldSurf())
	local wishDir = humanoid.MoveDirection
	if isOnFloor() then
		if humanoid.Jump then
			velocity = updateVelocityAir(wishDir, delta)
		else
			velocity = updateVelocityGround(wishDir, delta)
		end
	else
		velocity = updateVelocityAir(wishDir, delta)
	end

	local velocityHumanoid = velocity * Vector3.new(1, 0, 1)
	local clampedSpeed = math.min(velocityHumanoid.Magnitude, VELOCITY_CLAMP_VALUE)
	humanoid.WalkSpeed = clampedSpeed
	if velocityHumanoid.Magnitude > 0 then
		player:Move(velocityHumanoid.Unit * clampedSpeed)
	else
		player:Move(Vector3.zero)
	end
end

local function crouch()
	isCrouching = true
	humanoid.WalkSpeed = MAX_VELOCITY_GROUND / 2
	humanoid.JumpPower = 0
	-- Play crouch animation here
end

local function stopCrouch()
	isCrouching = false
	humanoid.WalkSpeed = MAX_VELOCITY_GROUND
	humanoid.JumpPower = 50
	-- Stop crouch animation here
end

local function slide()
	isSliding = true
	humanoid.WalkSpeed = MAX_VELOCITY_GROUND * 1.5
	humanoid.JumpPower = 0
	-- Play slide animation here

	local slideDuration = 1.5
	local slideStartTime = tick()

	while isSliding and tick() - slideStartTime < slideDuration do
		humanoid.WalkSpeed = humanoid.WalkSpeed * 0.95
		wait(0.1)
	end

	isSliding = false
	humanoid.WalkSpeed = MAX_VELOCITY_GROUND
	humanoid.JumpPower = 50
	-- Stop slide animation here
end

local debugMoveVector = humanoid.MoveDirection
local function debugDraw(delta)
	local wishInput = normalizeVector(controls:GetMoveVector())
	debugMoveVector = debugMoveVector:Lerp(
		(root.CFrame.RightVector * wishInput.X) + (root.CFrame.LookVector * -wishInput.Z),
		delta * 10
	)
	Gizmos.setColor3(Color3.new(0, 1, 0))
	Gizmos.drawArrow(root.Position, root.Position + velocity)
	Gizmos.setScale(4)
	if controls:GetMoveVector().Magnitude > 0.01 then
		Gizmos.setColor3(Color3.new(0, 0, 1))
		Gizmos.drawArrow(root.Position, root.Position + (debugMoveVector * 5))
	end
end

RunService.RenderStepped:Connect(function(delta)
	GROUNDED_VALUE = isOnFloor()
	processMovement(delta)
	if DRAW_DEBUG then
		debugDraw(delta)
	end
end)

-- Bind crouch and slide actions to keys
local UserInputService = game:GetService("UserInputService")

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftControl then
		if velocity.Magnitude > MAX_VELOCITY_GROUND * 0.8 then
			slide()
		else
			crouch()
		end
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftControl then
		stopCrouch()
	end
end)
