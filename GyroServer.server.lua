-- Put in ServerScriptService
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local URL = "https://YOUR-APP.onrender.com/poll"
local ALLOWED = { [game.CreatorId] = true } -- add UserIds here

local remote = Instance.new("RemoteEvent")
remote.Name = "GyroCam"
remote.Parent = game:GetService("ReplicatedStorage")

local codes = {}
local function add(player)
	if not (RunService:IsStudio() or ALLOWED[player.UserId]) then return end
	local code = tostring(math.random(100000, 999999))
	codes[player] = code
	player:SetAttribute("GyroCode", code)
end
Players.PlayerAdded:Connect(add)
for _, p in Players:GetPlayers() do add(p) end
Players.PlayerRemoving:Connect(function(p) codes[p] = nil end)

while true do
	local list = {}
	for _, code in codes do table.insert(list, code) end
	if #list > 0 then
		local ok, data = pcall(function()
			return HttpService:JSONDecode(HttpService:PostAsync(URL, HttpService:JSONEncode({ codes = list })))
		end)
		if ok then
			for player, code in codes do
				if data[code] then remote:FireClient(player, data[code]) end
			end
		else
			warn(data)
			task.wait(2)
		end
	end
	task.wait(0.13) -- stays under Roblox's 500 requests per minute
end
