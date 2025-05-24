local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local RemoteEvent = ReplicatedStorage:FindFirstChild("ConsoleLogEvent")

local LOG_DATA = {}
local OnChanged = Instance.new("BindableEvent")

local ConsoleLog = setmetatable({}, {
	__index = LOG_DATA,
})

ConsoleLog.OnChanged = OnChanged.Event

-- Internal function to add a log entry (used by both server and client)
local function addLogInternal(message, color, italic, bold, prefix)
	table.insert(LOG_DATA, {
		log_message = prefix .. message,
		log_color = color,
		log_italic = italic,
		log_bold = bold,
	})
	OnChanged:Fire()
	return #LOG_DATA
end

function ConsoleLog.AddLog(message: string, color: Color3, italic: boolean, bold: boolean)
	local prefix = RunService:IsServer() and "[SERVER]: " or "[CLIENT]: "
	local logId = addLogInternal(message, color, italic, bold, prefix)
	if RunService:IsServer() then
		-- Sync to all clients
		RemoteEvent:FireAllClients(message, color, italic, bold)
	end
	return logId
end

if RunService:IsClient() then
	RemoteEvent.OnClientEvent:Connect(function(message, color, italic, bold)
		addLogInternal(message, color, italic, bold, "[SERVER]: ")
	end)
end

function ConsoleLog.QueryLog(id: number)
	return LOG_DATA[tonumber(string.format("%.0f", id))]
end

function ConsoleLog.QueryMessage(message: string)
	for log_id, entry in ipairs(LOG_DATA) do
		if entry.log_message == message then
			return log_id
		end
	end
	return nil
end

function ConsoleLog.GetAll()
	return LOG_DATA
end

function ConsoleLog.Clear()
	table.clear(LOG_DATA)
	OnChanged:Fire()
end

return ConsoleLog
