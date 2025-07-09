local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local camera = workspace.CurrentCamera
local _SYNC = require(ReplicatedStorage.Shared._SYNC) or require(ReplicatedStorage.Shared:WaitForChild("_SYNC"))
local cutscenes_folder = ReplicatedStorage.Cutscenes or ReplicatedStorage:WaitForChild("Cutscenes")
local start_cutscene_folder = cutscenes_folder.Start or cutscenes_folder:WaitForChild("Start")
local main_animation = start_cutscene_folder.Main or start_cutscene_folder:WaitForChild("Main")
local AnimPlayer = require(start_cutscene_folder.AnimPlayer)
	or require(start_cutscene_folder:WaitForChild("AnimPlayer"))

local function fromMatrix(px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22)
	return CFrame.new(px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22)
end

-- Each entry: {frameNumber, CFrame, easingStyle, optional easingDirection}
local Keyframes = {
	{
		0,
		fromMatrix(
			-8.896678,
			34.902187,
			-0.181541,
			-0.283524,
			0,
			0.958965,
			-2.48e-08,
			1,
			-3.58e-09,
			-0.958965,
			-2.48e-08,
			-0.283524
		),
		Enum.EasingStyle.Linear,
	},
	{
		150,
		fromMatrix(-8.896678, 34.902187, -0.181543, -0.283524, 0, 0.958965, 0, 1, 0, -0.958965, 0, -0.283524),
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.InOut,
	},
	{
		240,
		fromMatrix(
			-8.896679,
			34.902180,
			-0.181542,
			0.776397,
			0.045754,
			-0.628581,
			0,
			0.997361,
			0.072597,
			0.630244,
			-0.056364,
			0.774349
		),
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.InOut,
	},
	{
		419,
		fromMatrix(
			-8.896679,
			34.902180,
			-0.181542,
			0.776397,
			0.045754,
			-0.628581,
			0,
			0.997361,
			0.072597,
			0.630244,
			-0.056364,
			0.774349
		),
		Enum.EasingStyle.Linear,
	},
	{
		420,
		fromMatrix(
			117.972862,
			11.152423,
			-9.895151,
			0.958258,
			0.020079,
			0.285200,
			-0.238565,
			0.605925,
			0.758908,
			-0.157572,
			-0.795268,
			0.585423
		),
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.InOut,
	},
	{
		779,
		fromMatrix(
			117.972794,
			11.153276,
			-9.894966,
			0.965659,
			0.089335,
			-0.243970,
			-0.048509,
			0.984508,
			0.168496,
			0.255243,
			-0.150875,
			0.955033
		),
		Enum.EasingStyle.Linear,
	},
	{
		780,
		fromMatrix(
			56.997871,
			22.542389,
			29.945952,
			-0.683812,
			-0.252933,
			0.684417,
			0.016031,
			0.932562,
			0.360654,
			-0.729482,
			0.257592,
			-0.633642
		),
		Enum.EasingStyle.Linear,
	},
	{
		1079,
		fromMatrix(
			56.997910,
			22.542288,
			29.945889,
			-0.683812,
			-0.252929,
			0.684418,
			0.016031,
			0.932564,
			0.360649,
			-0.729482,
			0.257588,
			-0.633644
		),
		Enum.EasingStyle.Linear,
	},
	{
		1080,
		fromMatrix(
			32.378006,
			6.918660,
			49.843739,
			-0.734255,
			0.011865,
			0.678770,
			0.016078,
			0.999871,
			-8.45e-05,
			-0.678684,
			0.010851,
			-0.734351
		),
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.Out,
	},
	{
		1379,
		fromMatrix(
			58.247208,
			6.949833,
			18.687159,
			-0.734255,
			0.011865,
			0.678770,
			0.016078,
			0.999871,
			-8.45e-05,
			-0.678684,
			0.010851,
			-0.734351
		),
		Enum.EasingStyle.Linear,
	},
	{
		1380,
		fromMatrix(
			73.478844,
			11.058312,
			2.305861,
			-0.734253,
			-0.126157,
			0.667051,
			0.016073,
			0.979076,
			0.202861,
			-0.678685,
			0.159673,
			-0.716862
		),
		Enum.EasingStyle.Linear,
	},
	{
		1679,
		fromMatrix(
			73.478821,
			11.057948,
			2.305686,
			-0.734255,
			-0.126152,
			0.667050,
			0.016078,
			0.979076,
			0.202860,
			-0.678684,
			0.159676,
			-0.716863
		),
		Enum.EasingStyle.Linear,
	},
	{
		1680,
		fromMatrix(
			78.050690,
			10.207742,
			-0.154119,
			-0.734253,
			0.017823,
			0.678642,
			0.016073,
			0.999831,
			-0.008868,
			-0.678685,
			0.004397,
			-0.734416
		),
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.InOut,
	},
	{
		1770,
		fromMatrix(
			77.305023,
			10.223475,
			-0.843519,
			-0.734255,
			0.017830,
			0.678640,
			0.016078,
			0.999831,
			-0.008873,
			-0.678684,
			0.004397,
			-0.734417
		),
		Enum.EasingStyle.Linear,
	},
	{
		1949,
		fromMatrix(
			77.304977,
			10.223769,
			-0.843538,
			-0.734255,
			0.017826,
			0.678640,
			0.016078,
			0.999832,
			-0.008867,
			-0.678684,
			0.004401,
			-0.734418
		),
		Enum.EasingStyle.Linear,
	},
	{
		1950,
		fromMatrix(
			14.3123245,
			10.0748901,
			-105.544746,
			0.708699167,
			0.0306083243,
			-0.704846621,
			-0,
			0.999058604,
			0.0433846228,
			0.705510914,
			-0.0307466462,
			0.708031893
		),
		Enum.EasingStyle.Linear,
	},
	{
		2648,
		fromMatrix(
			14.3123245,
			10.0748901,
			-105.544746,
			0.708699167,
			0.0306083243,
			-0.704846621,
			-0,
			0.999058604,
			0.0433846228,
			0.705510914,
			-0.0307466462,
			0.708031893
		),
		Enum.EasingStyle.Linear,
	},
}

local ethan_keyframes = {
	{
		0,
		CFrame.new(
			25.7976589,
			4.97922277,
			57.6441002,
			0.769679189,
			0,
			-0.638430893,
			0,
			1,
			0,
			0.638430893,
			0,
			0.769679189
		),
		Enum.EasingStyle.Linear,
	},
	{
		780,
		CFrame.new(
			25.7976589,
			4.97922277,
			57.6441002,
			0.769679189,
			0,
			-0.638430893,
			0,
			1,
			0,
			0.638430893,
			0,
			0.769679189
		),
		Enum.EasingStyle.Linear,
	},
	{
		1440,
		CFrame.new(
			56.3042221,
			4.97924185,
			20.8660183,
			0.769679189,
			0,
			-0.638430893,
			0,
			1,
			0,
			0.638430893,
			0,
			0.769679189
		),
		Enum.EasingStyle.Linear,
	},
	{
		1494,
		CFrame.new(
			59.0922813,
			5.09066916,
			18.1302872,
			0.769679189,
			0,
			-0.638430834,
			0,
			1,
			0,
			0.638430834,
			0,
			0.769679189
		),
		Enum.EasingStyle.Linear,
	},
	{
		1527,
		CFrame.new(
			60.7960968,
			5.19241714,
			16.4584522,
			0.769679189,
			0,
			-0.638430774,
			0,
			1,
			0,
			0.638430774,
			0,
			0.769679189
		),
		Enum.EasingStyle.Linear,
	},
	{
		1563,
		CFrame.new(
			62.6548042,
			5.72672319,
			14.6346321,
			0.769679189,
			0,
			-0.638430893,
			0,
			1,
			0,
			0.638430893,
			0,
			0.769679189
		),
		Enum.EasingStyle.Linear,
	},
	{
		1590,
		CFrame.new(
			64.0488358,
			5.90483665,
			13.2667675,
			0.769679189,
			0,
			-0.638430834,
			0,
			1,
			0,
			0.638430834,
			0,
			0.769679189
		),
		Enum.EasingStyle.Linear,
	},
	{
		1620,
		CFrame.new(
			65.5977554,
			6.43636513,
			11.7469177,
			0.769679189,
			0,
			-0.638430774,
			0,
			1,
			0,
			0.638430774,
			0,
			0.769679189
		),
		Enum.EasingStyle.Linear,
	},
	{
		1800,
		CFrame.new(
			74.8912888,
			8.87036705,
			2.62781739,
			0.769679189,
			0,
			-0.638430893,
			0,
			1,
			0,
			0.638430893,
			0,
			0.769679189
		),
		Enum.EasingStyle.Linear,
	},
	{
		1951,
		CFrame.new(
			74.8912888,
			8.87036705,
			2.62781739,
			0.769679189,
			0,
			-0.638430893,
			0,
			1,
			0,
			0.638430893,
			0,
			0.769679189
		),
		Enum.EasingStyle.Linear,
	},
	{
		1952,
		CFrame.new(
			26.7587528,
			4.9412632,
			-99.8673248,
			0.995789647,
			0,
			-0.0916683227,
			0,
			1,
			0,
			0.0916683227,
			0,
			0.995789647
		),
		Enum.EasingStyle.Linear,
	},
	{
		2640,
		CFrame.new(
			29.123806,
			4.9412632,
			-145.085526,
			0.999168277,
			0,
			0.0407786593,
			0,
			1,
			0,
			-0.0407786593,
			0,
			0.999168277
		),
		Enum.EasingStyle.Linear,
	},
	{
		2648,
		CFrame.new(
			29.123806,
			4.9412632,
			-145.085526,
			0.999168277,
			0,
			0.0407786593,
			0,
			1,
			0,
			-0.0407786593,
			0,
			0.999168277
		),
		Enum.EasingStyle.Linear,
	},
}

local scientist_keyframes = {
	{
		0,
		CFrame.new(
			45.6320381,
			5.02573109,
			-120.045616,
			-0.0292065758,
			0,
			0.99957341,
			0,
			1,
			0,
			-0.99957341,
			0,
			-0.0292065758
		),
		Enum.EasingStyle.Linear,
	},
	{
		2648,
		CFrame.new(
			45.6320381,
			5.02573109,
			-120.045616,
			-0.0292065758,
			0,
			0.99957341,
			0,
			1,
			0,
			-0.99957341,
			0,
			-0.0292065758
		),
		Enum.EasingStyle.Linear,
	},
}

-- Convert frame number to seconds (assuming 60 fps)

local debounce = false

_SYNC:OnChanged("YZ_LOADED_FINISH_").Event:Connect(function()
	if _SYNC.YZ_LOADED_FINISH_ == true and debounce == false then
		debounce = true

		local player = game.Players.LocalPlayer
		local player_gui = player.PlayerGui
		local intro_gui = player_gui.Intro
		local background = intro_gui.background
		local Common = require(intro_gui.Common)

		player.Character.HumanoidRootPart.Anchored = true

		local scientist = ReplicatedStorage.Assets.scientist:Clone()
		scientist.Parent = workspace
		local ethan_ward = ReplicatedStorage.Assets.ethan_ward:Clone()
		ethan_ward.Parent = workspace

		main_animation.AnimationId = "rbxassetid://136979673367960"
		AnimPlayer:PlayAnimation(ethan_ward, ethan_keyframes)

		main_animation.AnimationId = "rbxassetid://124072978754989"
		AnimPlayer:PlayAnimation(scientist, scientist_keyframes)

		AnimPlayer:AnimateCamera(Keyframes)

		task.wait(13)

		local ethan_character_sound = ethan_ward.HumanoidRootPart.character_sound
		ethan_character_sound.SoundId = "rbxassetid://9064714296"
		ethan_character_sound.PlaybackSpeed = 0.4
		ethan_character_sound.Looped = true
		ethan_character_sound:Play()

		task.wait(17)

		ethan_character_sound:Pause()

		task.wait(2.5)

		ethan_character_sound.SoundId = "rbxassetid://277067660"
		ethan_character_sound.PlaybackSpeed = 0.4
		ethan_character_sound.Looped = true
		ethan_character_sound:Play()

		task.wait(9)

		local wind_left = workspace.LeftEar.wind_left or workspace:WaitForChild("LeftEar").wind_left
		local wind_right = workspace.RightEar.wind_right or workspace:WaitForChild("RightEar").wind_right

		local connection: RBXScriptConnection
		connection = RunService.RenderStepped:Connect(function()
			if wind_left.Volume > 0 or wind_right.Volume > 0 then
				local new_volume = _SYNC.YZ_AMBIENT_VOLUME_ - 0.001
				_SYNC.YZ_AMBIENT_VOLUME_ = new_volume
			else
				connection:Disconnect()
			end
		end)

		local connection2: RBXScriptConnection
		connection2 = RunService.RenderStepped:Connect(function()
			if ethan_character_sound.Volume > 0 then
				ethan_character_sound.Volume -= 0.001
			else
				connection2:Disconnect()
			end
		end)

		Common.FadeInElement(background)

		task.wait(1)

		ethan_ward:Destroy()
		scientist:Destroy()

		Common.FadeInElement(background.pre_text)
		task.wait(1.5)
		Common.FadeOutElement(background.pre_text)

		Common.FadeInElement(background.bloodshot)
		task.wait(4)
		Common.FadeOutElement(background.bloodshot)

		task.wait(2.5)

		_SYNC.SafeSet("YZ_INTRO_FINISH_", true)
		_SYNC.LockIndex("YZ_INTRO_FINISH_", math.random(1, 999999))
		Common.FadeOutElement(background)

		player.Character.HumanoidRootPart.Anchored = false
	end
end)
