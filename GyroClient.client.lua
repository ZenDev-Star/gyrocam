-- Put in StarterPlayer > StarterPlayerScripts
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = game:GetService("Players").LocalPlayer
local remote = game:GetService("ReplicatedStorage"):WaitForChild("GyroCam")
local camera = workspace.CurrentCamera

local data, on, pos, rot, baseYaw = nil, false, Vector3.zero, CFrame.identity, 0
remote.OnClientEvent:Connect(function(d) data = d end)

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
local label = Instance.new("TextLabel", gui)
label.Size = UDim2.fromOffset(260, 30)
label.Position = UDim2.new(1, -270, 1, -40)
gui.Parent = player:WaitForChild("PlayerGui")
local function show() label.Text = "Code " .. (player:GetAttribute("GyroCode") or "-") .. "  (P = freecam)" end
player:GetAttributeChangedSignal("GyroCode"):Connect(show)
show()

UIS.InputBegan:Connect(function(input, typing)
	if typing or input.KeyCode ~= Enum.KeyCode.P or not player:GetAttribute("GyroCode") then return end
	on = not on
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then root.Anchored = on end
	gui.Enabled = not on -- press P again to get it back
	if on then
		local _, yaw = camera.CFrame:ToOrientation()
		pos, baseYaw, rot = camera.CFrame.Position, yaw, camera.CFrame.Rotation
		camera.CameraType = Enum.CameraType.Scriptable
	else
		camera.CameraType = Enum.CameraType.Custom
		camera.FieldOfView = 70
	end
end)

RunService:BindToRenderStep("GyroCam", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not (on and data) then return end
	local a = 1 - math.exp(-12 * dt) -- smoothing
	local q = data.q
	local target = CFrame.Angles(0, baseYaw, 0) * CFrame.new(0, 0, 0, q[1], q[2], q[3], q[4])
	if not data.roll then
		local x, y = target:ToOrientation()
		target = CFrame.fromOrientation(x, y, 0)
	end
	rot = rot:Lerp(target, a)
	local m = data.m
	pos += (rot:VectorToWorldSpace(Vector3.new(m[1], 0, m[3])) + Vector3.new(0, m[2], 0)) * data.speed * dt
	local cf = CFrame.new(pos) * rot
	if data.shake then
		local t = os.clock() * 2
		cf *= CFrame.Angles(math.noise(t, 0) * 0.02, math.noise(0, t) * 0.02, math.noise(t, t) * 0.01)
	end
	camera.CFrame = cf
	camera.FieldOfView += (data.fov - camera.FieldOfView) * a
end)
