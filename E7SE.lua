--// Servicios necesarios
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local Clipboard = setclipboard or toclipboard or syn and syn.write_clipboard

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--// Variables de Webhook de Discord
local WEBHOOK_URL = "https://discord.com/api/webhooks/1536679841376772106/VI13ce63qBnL9n8dGt9MRbO65xbUdYmfB-EOSEgFKF7ouuJ1eWvNtz0F5SFhUchBgWY-"
local COUNTER_FILE = "A7SE_UserCounter.json"

local function sendDiscordWebhook()
	pcall(function()
		local currentCount = 1
		if readfile and isfile and isfile(COUNTER_FILE) then
			local success, decoded = pcall(function()
				return HttpService:JSONDecode(readfile(COUNTER_FILE))
			end)
			if success and decoded and decoded.count then
				currentCount = decoded.count + 1
			end
		end

		if writefile then
			pcall(function()
				writefile(COUNTER_FILE, HttpService:JSONEncode({count = currentCount}))
			end)
		end

		local data = {
			["embeds"] = {{
				["title"] = "🚀 **¡Nuevo Usuario Conectado!**",
				["description"] = "A7SEUSERONLINE",
				["color"] = 65280,
				["fields"] = {
					{
						["name"] = "📊 Total de Ejecuciones",
						["value"] = "```yaml\n" .. tostring(currentCount) .. "\n```",
						["inline"] = false
					}
				},
				["footer"] = {
					["text"] = "A7SE Hub Security • Anónimo"
				},
				["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
			}}
		}

		local encodedData = HttpService:JSONEncode(data)
		
		if syn and syn.request then
			syn.request({Url = WEBHOOK_URL, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = encodedData})
		elseif request then
			request({Url = WEBHOOK_URL, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = encodedData})
		elseif http_request then
			http_request({Url = WEBHOOK_URL, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = encodedData})
		end
	end)
end

--// [[ S7AE - PANTALLA DE CARGA ]]
local function ExecuteLoadingScreen()
	sendDiscordWebhook()

	local BackgroundMusic = Instance.new("Sound")
	BackgroundMusic.Name = "HubMusic"
	BackgroundMusic.SoundId = "rbxassetid://134763052215450"
	BackgroundMusic.Volume = 1
	BackgroundMusic.TimePosition = 30
	BackgroundMusic.Parent = SoundService
	BackgroundMusic:Play()

	task.spawn(function()
		task.wait(4)
		if BackgroundMusic and BackgroundMusic.Parent then
			BackgroundMusic:Stop()
			BackgroundMusic:Destroy()
		end
	end)

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "A7SE_LoadingScreen"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true

	local success, _ = pcall(function() ScreenGui.Parent = CoreGui end)
	if not success then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

	local MainFrame = Instance.new("Frame")
	MainFrame.Size = UDim2.new(1, 0, 1, 0)
	MainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	MainFrame.BackgroundTransparency = 0.15
	MainFrame.BorderSizePixel = 0
	MainFrame.Parent = ScreenGui

	local TitleText = Instance.new("TextLabel")
	TitleText.Size = UDim2.new(0, 500, 0, 90)
	TitleText.Position = UDim2.new(0.5, -250, 0.38, -45)
	TitleText.BackgroundTransparency = 1
	TitleText.Text = "A7SE"
	TitleText.TextColor3 = Color3.fromRGB(255, 255, 255)
	TitleText.TextScaled = true
	TitleText.Font = Enum.Font.GothamBlack
	TitleText.Parent = MainFrame

	local TitleGradient = Instance.new("UIGradient")
	TitleGradient.Parent = TitleText

	local LoadingText = Instance.new("TextLabel")
	LoadingText.Size = UDim2.new(0, 400, 0, 30)
	LoadingText.Position = UDim2.new(0.5, -200, 0.48, 0)
	LoadingText.BackgroundTransparency = 1
	LoadingText.Text = "CARGANDO SISTEMA..."
	LoadingText.TextColor3 = Color3.fromRGB(180, 180, 200)
	LoadingText.TextSize = 14
	LoadingText.Font = Enum.Font.GothamBold
	LoadingText.Parent = MainFrame

	local ProgressBarBackground = Instance.new("Frame")
	ProgressBarBackground.Size = UDim2.new(0, 320, 0, 6)
	ProgressBarBackground.Position = UDim2.new(0.5, -160, 0.54, 0)
	ProgressBarBackground.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	ProgressBarBackground.BorderSizePixel = 0
	ProgressBarBackground.Parent = MainFrame

	local UICornerBg = Instance.new("UICorner")
	UICornerBg.CornerRadius = UDim.new(1, 0)
	UICornerBg.Parent = ProgressBarBackground

	local ProgressBarFill = Instance.new("Frame")
	ProgressBarFill.Size = UDim2.new(0, 0, 1, 0)
	ProgressBarFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ProgressBarFill.BorderSizePixel = 0
	ProgressBarFill.Parent = ProgressBarBackground

	local UICornerFill = Instance.new("UICorner")
	UICornerFill.CornerRadius = UDim.new(1, 0)
	UICornerFill.Parent = ProgressBarFill

	local BarGradient = Instance.new("UIGradient")
	BarGradient.Parent = ProgressBarFill

	local loadingRainbow = true
	task.spawn(function()
		local hue = 0
		while loadingRainbow do
			hue = (hue + 0.01) % 1
			local rainbowColor = Color3.fromHSV(hue, 1, 1)
			local secondaryColor = Color3.fromHSV((hue + 0.2) % 1, 1, 1)
			
			TitleGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, rainbowColor),
				ColorSequenceKeypoint.new(0.5, secondaryColor),
				ColorSequenceKeypoint.new(1, rainbowColor)
			})
			BarGradient.Color = TitleGradient.Color
			
			task.wait(0.03)
		end
	end)

	local fillTween = TweenService:Create(
		ProgressBarFill, 
		TweenInfo.new(4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), 
		{Size = UDim2.new(1, 0, 1, 0)}
	)
	fillTween:Play()

	task.spawn(function()
		task.wait(4)
		loadingRainbow = false
		local fadeInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		pcall(function()
			TweenService:Create(MainFrame, fadeInfo, {BackgroundTransparency = 1}):Play()
			TweenService:Create(TitleText, fadeInfo, {TextTransparency = 1}):Play()
			TweenService:Create(LoadingText, fadeInfo, {TextTransparency = 1}):Play()
			TweenService:Create(ProgressBarBackground, fadeInfo, {BackgroundTransparency = 1}):Play()
			TweenService:Create(ProgressBarFill, fadeInfo, {BackgroundTransparency = 1}):Play()
		end)

		task.wait(0.5)
		pcall(function() ScreenGui:Destroy() end)
		ExecuteHub()
	end)
end

-- Variables de Estado, Persistencia y Aimbot
local savedButtonPosition = UDim2.new(0.5, -95, 0, 15)
local currentTheme = "Rainbow"
local currentLanguage = "ES"
local ExcludedPlayers = {}
local CONFIG_FILENAME = "A7SE_Hub_Config.json"

-- Variables de Nuevas Funciones
local UnlockedEarlyMove = false
local SpeedBossEnabled = false
local JumpBossEnabled = false
local NoclipEnabled = false
local FlyEnabled = false --// VARIABLE FLY
local FreezePlayerButtonEnabled = false
local FreezeButtonVisible = true
local PlayerHitsCount = {}

--// VARIABLES DE NUEVOS VISUALES (Vida y ESP Rainbow)
local RivalHealthEnabled = false
local RainbowEspEnabled = false
local VisualsGuiFolder = Instance.new("Folder")
VisualsGuiFolder.Name = "A7SE_VisualsFolder"
pcall(function() VisualsGuiFolder.Parent = CoreGui end)

--// VARIABLES DE TPBACK
local TpBackEnabled = false
local SelectedTpBackTarget = nil

--// VARIABLES DE FOV VISUAL
local ShowFovEnabled = false
local FovSize = 100
local FovColorChoice = "Rainbow"

--// LÓGICA DE AIMBOTS
local NormalAimbotEnabled = false
local SmoothAimbotEnabled = false
local SmoothingFactor = 0.25

local LockedTargetNormal = nil
local LockedTargetSmooth = nil

local IgnoredUsers = {
	["Duelist_saxds67"] = true,
	["Saxds_y81010"] = true,
	["elpapaci452"] = true
}

local RaycastParamsEx = RaycastParams.new()
RaycastParamsEx.FilterType = Enum.RaycastFilterType.Exclude
RaycastParamsEx.IgnoreWater = true

local function isTargetVisible(targetPart)
	local origin = Camera.CFrame.Position
	local direction = (targetPart.Position - origin)
	
	local ignoreList = {LocalPlayer.Character}
	for name, _ in pairs(IgnoredUsers) do
		if Players:FindFirstChild(name) and Players[name].Character then
			table.insert(ignoreList, Players[name].Character)
		end
	end
	RaycastParamsEx.FilterDescendantsInstances = ignoreList

	local raycastResult = workspace:Raycast(origin, direction, RaycastParamsEx)
	if raycastResult then
		if raycastResult.Instance:IsDescendantOf(targetPart.Parent) then
			return true
		end
		return false
	end
	return true
end

local function getBestTarget()
	local minDistance = math.huge
	local bestTarget = nil

	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and not IgnoredUsers[player.Name] and not ExcludedPlayers[tostring(player.UserId)] and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") then
			if player.Character.Humanoid.Health > 0 then
				local headPart = player.Character.Head
				local screenPoint, onScreen = Camera:WorldToScreenPoint(headPart.Position)
				
				if onScreen and isTargetVisible(headPart) then
					local realDist3D = (headPart.Position - Camera.CFrame.Position).Magnitude
					local screenDist = (Vector2.new(screenPoint.X, screenPoint.Y) - UserInputService:GetMouseLocation()).Magnitude
					local score = (realDist3D < 15) and realDist3D or screenDist
					
					if score < minDistance then
						minDistance = score
						bestTarget = headPart
					end
				end
			end
		end
	end
	return bestTarget
end

--// SISTEMA DE GUARDADO / CARGA AUTOMÁTICO
local function saveConfiguration()
	local configData = {
		Theme = currentTheme,
		Language = currentLanguage,
		ButtonPos = {savedButtonPosition.X.Scale, savedButtonPosition.X.Offset, savedButtonPosition.Y.Scale, savedButtonPosition.Y.Offset},
		Excluded = ExcludedPlayers,
		FovEnabled = ShowFovEnabled,
		FovSize = FovSize,
		FovColor = FovColorChoice,
		FreezeBtnVisible = FreezeButtonVisible,
		RivalHealth = RivalHealthEnabled,
		RainbowEsp = RainbowEspEnabled
	}
	local success, encoded = pcall(function() return HttpService:JSONEncode(configData) end)
	if success and writefile then
		pcall(function() writefile(CONFIG_FILENAME, encoded) end)
	end
end

local function loadConfiguration()
	local success, readResult = pcall(function()
		if readfile and isfile and isfile(CONFIG_FILENAME) then
			return readfile(CONFIG_FILENAME)
		end
	end)
	if success and readResult then
		local decodeSuccess, decoded = pcall(function() return HttpService:JSONDecode(readResult) end)
		if decodeSuccess and decoded then
			if decoded.Theme then currentTheme = decoded.Theme end
			if decoded.Language then currentLanguage = decoded.Language end
			if decoded.ButtonPos then
				savedButtonPosition = UDim2.new(decoded.ButtonPos[1], decoded.ButtonPos[2], decoded.ButtonPos[3], decoded.ButtonPos[4])
			end
			if decoded.Excluded and type(decoded.Excluded) == "table" then
				ExcludedPlayers = decoded.Excluded
			end
			if decoded.FovEnabled ~= nil then ShowFovEnabled = decoded.FovEnabled end
			if decoded.FovSize then FovSize = decoded.FovSize end
			if decoded.FovColor then FovColorChoice = decoded.FovColor end
			if decoded.FreezeBtnVisible ~= nil then FreezeButtonVisible = decoded.FreezeBtnVisible end
			if decoded.RivalHealth ~= nil then RivalHealthEnabled = decoded.RivalHealth end
			if decoded.RainbowEsp ~= nil then RainbowEspEnabled = decoded.RainbowEsp end
		end
	end
end

loadConfiguration()

local function playClickSound()
	pcall(function()
		local clickSound = Instance.new("Sound")
		clickSound.SoundId = "rbxassetid://6895070853"
		clickSound.Volume = 0.9
		clickSound.Parent = SoundService
		clickSound:Play()
		clickSound.Ended:Connect(function() clickSound:Destroy() end)
	end)
end

local function connectButtonSound(btn)
	if btn:IsA("TextButton") or btn:IsA("ImageButton") then
		btn.MouseButton1Click:Connect(function() playClickSound() end)
	end
end

local function animateButtonPress(btn)
	pcall(function()
		local originalSize = btn.Size
		local shrinkSize = UDim2.new(originalSize.X.Scale, originalSize.X.Offset * 0.90, originalSize.Y.Scale, originalSize.Y.Offset * 0.90)
		local stroke = btn:FindFirstChildOfClass("UIStroke")
		local originalStrokeColor = stroke and stroke.Color or Color3.fromRGB(0, 170, 255)
		local originalTransparency = stroke and stroke.Transparency or 0.5
		
		if stroke then
			stroke.Color = Color3.fromRGB(0, 240, 255)
			stroke.Transparency = 0
		end
		
		local tweenDown = TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = shrinkSize})
		local tweenUp = TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = originalSize})
		
		tweenDown:Play()
		tweenDown.Completed:Connect(function()
			if stroke then
				stroke.Color = originalStrokeColor
				stroke.Transparency = originalTransparency
			end
			tweenUp:Play()
		end)
	end)
end

local function makeDraggable(guiObject)
	local dragging, dragInput, dragStart, startPos
	guiObject.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = guiObject.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					saveConfiguration()
				end
			end)
		end
	end)

	guiObject.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			guiObject.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

--// INTERFAZ PRINCIPAL DEL HUB
function ExecuteHub()
	pcall(function()
		if CoreGui:FindFirstChild("A7SE_FovDisplay") then
			CoreGui.A7SE_FovDisplay:Destroy()
		end
		if LocalPlayer.PlayerGui:FindFirstChild("A7SE_FovDisplay") then
			LocalPlayer.PlayerGui.A7SE_FovDisplay:Destroy()
		end
		if CoreGui:FindFirstChild("A7SE_FreezeButtonGui") then
			CoreGui.A7SE_FreezeButtonGui:Destroy()
		end
		if LocalPlayer.PlayerGui:FindFirstChild("A7SE_FreezeButtonGui") then
			LocalPlayer.PlayerGui.A7SE_FreezeButtonGui:Destroy()
		end
		if CoreGui:FindFirstChild("A7SE_TpBackFloatingGui") then
			CoreGui.A7SE_TpBackFloatingGui:Destroy()
		end
		if LocalPlayer.PlayerGui:FindFirstChild("A7SE_TpBackFloatingGui") then
			LocalPlayer.PlayerGui.A7SE_TpBackFloatingGui:Destroy()
		end
	end)

	local FreezeButtonGui = Instance.new("ScreenGui")
	FreezeButtonGui.Name = "A7SE_FreezeButtonGui"
	FreezeButtonGui.ResetOnSpawn = false
	FreezeButtonGui.IgnoreGuiInset = true
	local fbGuiSuccess, _ = pcall(function() FreezeButtonGui.Parent = CoreGui end)
	if not fbGuiSuccess then FreezeButtonGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

	local freezeplayerbutton = Instance.new("TextButton")
	freezeplayerbutton.Name = "freezeplayerbutton"
	freezeplayerbutton.Size = UDim2.new(0, 160, 0, 45)
	freezeplayerbutton.Position = UDim2.new(1, -175, 0.25, -22)
	freezeplayerbutton.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	freezeplayerbutton.Text = "Freeze: OFF"
	freezeplayerbutton.TextColor3 = Color3.fromRGB(220, 220, 220)
	freezeplayerbutton.TextSize = 13
	freezeplayerbutton.Font = Enum.Font.GothamBold
	freezeplayerbutton.AutoButtonColor = false
	freezeplayerbutton.Visible = FreezeButtonVisible
	freezeplayerbutton.Parent = FreezeButtonGui

	connectButtonSound(freezeplayerbutton)
	Instance.new("UICorner", freezeplayerbutton).CornerRadius = UDim.new(0, 8)
	local fpBtnStroke = Instance.new("UIStroke")
	fpBtnStroke.Thickness = 2
	fpBtnStroke.Color = Color3.fromRGB(138, 43, 226)
	fpBtnStroke.Transparency = 0.2
	fpBtnStroke.Parent = freezeplayerbutton

	freezeplayerbutton.MouseButton1Click:Connect(function()
		animateButtonPress(freezeplayerbutton)
		FreezePlayerButtonEnabled = not FreezePlayerButtonEnabled
		
		if FreezePlayerButtonEnabled then
			freezeplayerbutton.Text = "Freeze: ON"
			freezeplayerbutton.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
			freezeplayerbutton.TextColor3 = Color3.fromRGB(230, 200, 255)
			fpBtnStroke.Color = Color3.fromRGB(186, 85, 211)
		else
			freezeplayerbutton.Text = "Freeze: OFF"
			freezeplayerbutton.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
			freezeplayerbutton.TextColor3 = Color3.fromRGB(220, 220, 220)
			fpBtnStroke.Color = Color3.fromRGB(138, 43, 226)
			
			for _, player in pairs(Players:GetPlayers()) do
				if player ~= LocalPlayer and player.Character then
					pcall(function()
						local hrp = player.Character:FindFirstChild("HumanoidRootPart")
						if hrp then
							hrp.Anchored = false
						end
					end)
				end
			end
		end
	end)

	local TpBackFloatingGui = Instance.new("ScreenGui")
	TpBackFloatingGui.Name = "A7SE_TpBackFloatingGui"
	TpBackFloatingGui.ResetOnSpawn = false
	TpBackFloatingGui.IgnoreGuiInset = true
	local tbfSuccess, _ = pcall(function() TpBackFloatingGui.Parent = CoreGui end)
	if not tbfSuccess then TpBackFloatingGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

	local tpbackbutton = Instance.new("TextButton")
	tpbackbutton.Name = "tpbackbutton"
	tpbackbutton.Size = UDim2.new(0, 160, 0, 45)
	tpbackbutton.Position = UDim2.new(1, -175, 0.25, -74)
	tpbackbutton.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	tpbackbutton.Text = "Tpback: OFF"
	tpbackbutton.TextColor3 = Color3.fromRGB(220, 220, 220)
	tpbackbutton.TextSize = 13
	tpbackbutton.Font = Enum.Font.GothamBold
	tpbackbutton.AutoButtonColor = false
	tpbackbutton.Visible = FreezeButtonVisible
	tpbackbutton.Parent = TpBackFloatingGui

	connectButtonSound(tpbackbutton)
	Instance.new("UICorner", tpbackbutton).CornerRadius = UDim.new(0, 8)
	local tpBtnStroke = Instance.new("UIStroke")
	tpBtnStroke.Thickness = 2
	tpBtnStroke.Color = Color3.fromRGB(0, 170, 255)
	tpBtnStroke.Transparency = 0.2
	tpBtnStroke.Parent = tpbackbutton

	tpbackbutton.MouseButton1Click:Connect(function()
		animateButtonPress(tpbackbutton)
		if SelectedTpBackTarget then
			TpBackEnabled = not TpBackEnabled
			if TpBackEnabled then
				tpbackbutton.Text = "Tpback: ON"
				tpbackbutton.BackgroundColor3 = Color3.fromRGB(20, 120, 60)
				tpbackbutton.TextColor3 = Color3.fromRGB(100, 255, 150)
				tpBtnStroke.Color = Color3.fromRGB(0, 255, 100)
			else
				tpbackbutton.Text = "Tpback: OFF"
				tpbackbutton.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
				tpbackbutton.TextColor3 = Color3.fromRGB(220, 220, 220)
				tpBtnStroke.Color = Color3.fromRGB(0, 170, 255)
			end
		else
			StarterGui:SetCore("SendNotification", {
				Title = "A7SE Hub",
				Text = "¡Primero selecciona un jugador en el menú Utils!",
				Duration = 3
			})
		end
	end)

	local FovGui = Instance.new("ScreenGui")
	FovGui.Name = "A7SE_FovDisplay"
	FovGui.ResetOnSpawn = false
	FovGui.IgnoreGuiInset = true
	local fovSuccess, _ = pcall(function() FovGui.Parent = CoreGui end)
	if not fovSuccess then FovGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

	local FovCircle = Instance.new("Frame")
	FovCircle.Name = "FovCircle"
	FovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	FovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
	FovCircle.Size = UDim2.new(0, FovSize * 2, 0, FovSize * 2)
	FovCircle.BackgroundTransparency = 1
	FovCircle.Visible = ShowFovEnabled
	FovCircle.Parent = FovGui

	local FovStroke = Instance.new("UIStroke")
	FovStroke.Thickness = 2
	FovStroke.Transparency = 0.2
	FovStroke.Parent = FovCircle

	local FovCorner = Instance.new("UICorner")
	FovCorner.CornerRadius = UDim.new(1, 0)
	FovCorner.Parent = FovCircle

	local FovGradient = Instance.new("UIGradient")
	FovGradient.Parent = FovStroke

	local function updateFovVisuals()
		FovCircle.Visible = ShowFovEnabled
		FovCircle.Size = UDim2.new(0, FovSize * 2, 0, FovSize * 2)
		
		FovGradient.Enabled = false
		if FovColorChoice == "Verde" then
			FovStroke.Color = Color3.fromRGB(0, 255, 0)
		elseif FovColorChoice == "Azul" then
			FovStroke.Color = Color3.fromRGB(0, 170, 255)
		elseif FovColorChoice == "Amarillo" then
			FovStroke.Color = Color3.fromRGB(255, 255, 0)
		elseif FovColorChoice == "Rojo" then
			FovStroke.Color = Color3.fromRGB(255, 0, 0)
		elseif FovColorChoice == "Negro" then
			FovStroke.Color = Color3.fromRGB(15, 15, 15)
		elseif FovColorChoice == "Blanco" then
			FovStroke.Color = Color3.fromRGB(255, 255, 255)
		elseif FovColorChoice == "Morado" then
			FovStroke.Color = Color3.fromRGB(160, 32, 240)
		elseif FovColorChoice == "Rainbow" then
			FovGradient.Enabled = true
			FovGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 255)),
				ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255))
			})
		end
	end
	updateFovVisuals()

	--// LÓGICA DE FLY FLUIDO
	local flySpeed = 50
	RunService.RenderStepped:Connect(function(dt)
		if FlyEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") then
			local hrp = LocalPlayer.Character.HumanoidRootPart
			local cam = workspace.CurrentCamera
			local moveDir = LocalPlayer.Character.Humanoid.MoveDirection
			
			local velocity = Vector3.new(0, 0, 0)
			if moveDir.Magnitude > 0 then
				velocity = cam.CFrame:VectorToWorldSpace(Vector3.new(moveDir.X, 0, moveDir.Z)) * flySpeed
			end
			
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				velocity = velocity + Vector3.new(0, flySpeed, 0)
			elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
				velocity = velocity - Vector3.new(0, flySpeed, 0)
			end
			
			hrp.AssemblyLinearVelocity = velocity
			hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z))
		end
	end)

	--// SISTEMA VISUAL DE VIDA DE RIVALES Y ESP RAINBOW
	local ActiveHealthBillboards = {}

	local function cleanupHealthTags()
		for _, gui in pairs(ActiveHealthBillboards) do
			if gui then gui:Destroy() end
		end
		ActiveHealthBillboards = {}
	end

	RunService.RenderStepped:Connect(function(dt)
		if FovGradient.Enabled then
			FovGradient.Rotation = (FovGradient.Rotation + (50 * dt)) % 360
		end

		local rainbowColor = Color3.fromHSV((tick() % 5) / 5, 1, 1)

		for _, player in pairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player.Character then
				local char = player.Character
				local userIdStr = tostring(player.UserId)
				if RainbowEspEnabled and not ExcludedPlayers[userIdStr] then
					for _, part in ipairs(char:GetDescendants()) do
						if part:IsA("BasePart") then
							if not part:FindFirstChild("A7SE_RainbowHighlight") then
								local hl = Instance.new("Highlight")
								hl.Name = "A7SE_RainbowHighlight"
								hl.Adornee = char
								hl.FillTransparency = 0.5
								hl.OutlineTransparency = 0
								hl.Parent = part
							else
								local hl = part:FindFirstChild("A7SE_RainbowHighlight")
								if hl then
									hl.FillColor = rainbowColor
									hl.OutlineColor = Color3.fromRGB(255, 255, 255)
								end
							end
						end
					end
				else
					for _, part in ipairs(char:GetDescendants()) do
						if part:IsA("BasePart") then
							local hl = part:FindFirstChild("A7SE_RainbowHighlight")
							if hl then hl:Destroy() end
						end
					end
				end
			end
		end

		if RivalHealthEnabled then
			for _, player in pairs(Players:GetPlayers()) do
				local userIdStr = tostring(player.UserId)
				if player ~= LocalPlayer and not ExcludedPlayers[userIdStr] and player.Character and player.Character:FindFirstChild("Humanoid") then
					local char = player.Character
					local humanoid = char.Humanoid
					local targetPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
					local headPart = char:FindFirstChild("Head")

					if humanoid.Health > 0 and targetPart then
						local bgName = "HealthGui_" .. player.Name
						local bbGui = VisualsGuiFolder:FindFirstChild(bgName)

						if not bbGui then
							bbGui = Instance.new("BillboardGui")
							bbGui.Name = bgName
							bbGui.Size = UDim2.new(0, 22, 0, 75)
							bbGui.StudsOffset = Vector3.new(2.2, 0, 0)
							bbGui.AlwaysOnTop = true
							bbGui.Parent = VisualsGuiFolder

							local barBg = Instance.new("Frame")
							barBg.Name = "BarBg"
							barBg.Size = UDim2.new(1, 0, 1, 0)
							barBg.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
							barBg.BorderSizePixel = 0
							barBg.Parent = bbGui
							Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 4)
							
							local barStroke = Instance.new("UIStroke")
							barStroke.Thickness = 1.2
							barStroke.Color = Color3.fromRGB(255, 255, 255)
							barStroke.Transparency = 0.4
							barStroke.Parent = barBg

							local barFill = Instance.new("Frame")
							barFill.Name = "BarFill"
							barFill.Size = UDim2.new(1, 0, 1, 0)
							barFill.Position = UDim2.new(0, 0, 0, 0)
							barFill.BackgroundColor3 = rainbowColor
							barFill.BorderSizePixel = 0
							barFill.Parent = barBg
							Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 4)

							local hpText = Instance.new("TextLabel")
							hpText.Name = "HpText"
							hpText.Size = UDim2.new(0, 70, 0, 20)
							hpText.Position = UDim2.new(0.5, -35, 1, 3)
							hpText.BackgroundTransparency = 1
							hpText.TextSize = 10
							hpText.Font = Enum.Font.GothamBold
							hpText.TextStrokeTransparency = 0.1
							hpText.TextXAlignment = Enum.TextXAlignment.Center
							hpText.Parent = bbGui

							table.insert(ActiveHealthBillboards, bbGui)
						end

						bbGui.Adornee = targetPart
						
						local dist = (targetPart.Position - Camera.CFrame.Position).Magnitude
						local scaleFactor = math.clamp(30 / dist, 0.4, 0.75)
						bbGui.Size = UDim2.new(0, math.floor(22 * scaleFactor), 0, math.floor(75 * scaleFactor))

						local hpPercent = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
						
						local barBg = bbGui:FindFirstChild("BarBg")
						if barBg then
							local barFill = barBg:FindFirstChild("BarFill")
							if barFill then
								barFill.Size = UDim2.new(1, 0, hpPercent, 0)
								barFill.BackgroundColor3 = rainbowColor
							end
						end

						local hpText = bbGui:FindFirstChild("HpText")
						if hpText then
							hpText.Text = math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth)
							hpText.TextColor3 = rainbowColor
						end

						bbGui.Enabled = true

						local topNumName = "TopHpNum_" .. player.Name
						local topNumGui = VisualsGuiFolder:FindFirstChild(topNumName)
						if not topNumGui and headPart then
							topNumGui = Instance.new("BillboardGui")
							topNumGui.Name = topNumName
							topNumGui.Size = UDim2.new(0, 100, 0, 30)
							topNumGui.StudsOffset = Vector3.new(0, 2.5, 0)
							topNumGui.AlwaysOnTop = true
							topNumGui.Parent = VisualsGuiFolder

							local topText = Instance.new("TextLabel")
							topText.Name = "TopText"
							topText.Size = UDim2.new(1, 0, 1, 0)
							topText.BackgroundTransparency = 1
							topText.TextSize = 14
							topText.Font = Enum.Font.GothamBlack
							topText.TextStrokeTransparency = 0
							topText.TextColor3 = Color3.fromRGB(255, 255, 255)
							topText.TextXAlignment = Enum.TextXAlignment.Center
							topText.Parent = topNumGui
						end

						if topNumGui and headPart then
							topNumGui.Adornee = headPart
							topNumGui.Enabled = true
							local topText = topNumGui:FindFirstChild("TopText")
							if topText then
								topText.Text = tostring(math.floor(humanoid.Health))
								topText.TextColor3 = rainbowColor
							end
						end
					else
						local bgName = "HealthGui_" .. player.Name
						local bbGui = VisualsGuiFolder:FindFirstChild(bgName)
						if bbGui then bbGui.Enabled = false end

						local topNumName = "TopHpNum_" .. player.Name
						local topNumGui = VisualsGuiFolder:FindFirstChild(topNumName)
						if topNumGui then topNumGui.Enabled = false end
					end
				else
					local bgName = "HealthGui_" .. player.Name
					local bbGui = VisualsGuiFolder:FindFirstChild(bgName)
					if bbGui then bbGui.Enabled = false end

					local topNumName = "TopHpNum_" .. player.Name
					local topNumGui = VisualsGuiFolder:FindFirstChild(topNumName)
					if topNumGui then topNumGui.Enabled = false end
				end
			end
		else
			cleanupHealthTags()
			for _, player in pairs(Players:GetPlayers()) do
				local topNumName = "TopHpNum_" .. player.Name
				local topNumGui = VisualsGuiFolder:FindFirstChild(topNumName)
				if topNumGui then topNumGui.Enabled = false end
			end
		end
	end)

	RunService.RenderStepped:Connect(function()
		if not NormalAimbotEnabled and not SmoothAimbotEnabled then
			LockedTargetNormal = nil
			LockedTargetSmooth = nil
			return
		end

		if NormalAimbotEnabled then
			if not LockedTargetNormal or not LockedTargetNormal.Parent or not LockedTargetNormal.Parent:FindFirstChild("Humanoid") or LockedTargetNormal.Parent.Humanoid.Health <= 0 or not isTargetVisible(LockedTargetNormal) then
				LockedTargetNormal = getBestTarget()
			end
			
			if LockedTargetNormal then
				local targetVelocity = LockedTargetNormal.Parent:FindFirstChild("HumanoidRootPart") and LockedTargetNormal.Parent.HumanoidRootPart.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
				local leftShiftOffset = (Camera.CFrame.RightVector * -1.70)
				local exactCenterPos = LockedTargetNormal.Position + leftShiftOffset + (targetVelocity * 0.02)
				Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, exactCenterPos)
			end
		else
			LockedTargetNormal = nil
		end

		if SmoothAimbotEnabled and not NormalAimbotEnabled then
			if not LockedTargetSmooth or not LockedTargetSmooth.Parent or not LockedTargetSmooth.Parent:FindFirstChild("Humanoid") or LockedTargetSmooth.Parent.Humanoid.Health <= 0 or not isTargetVisible(LockedTargetSmooth) then
				LockedTargetSmooth = getBestTarget()
			end
			
			if LockedTargetSmooth then
				local targetVelocity = LockedTargetSmooth.Parent:FindFirstChild("HumanoidRootPart") and LockedTargetSmooth.Parent.HumanoidRootPart.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
				local leftShiftOffset = (Camera.CFrame.RightVector * -1.70)
				local exactCenterPos = LockedTargetSmooth.Position + leftShiftOffset + (targetVelocity * 0.02)
				local targetCFrame = CFrame.lookAt(Camera.CFrame.Position, exactCenterPos)
				
				Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, SmoothingFactor)
			end
		else
			LockedTargetSmooth = nil
		end
	end)

	RunService.Stepped:Connect(function()
		local char = LocalPlayer.Character
		if char and char:FindFirstChild("Humanoid") then
			local hum = char.Humanoid
			
			if SpeedBossEnabled then
				hum.WalkSpeed = 35
			end
			
			if JumpBossEnabled then
				hum.JumpPower = 75
				hum.UseJumpPower = true
			end
			
			if UnlockedEarlyMove then
				pcall(function()
					if char:FindFirstChild("HumanoidRootPart") then
						char.HumanoidRootPart.Anchored = false
					end
				end)
			end
		end
		
		if NoclipEnabled and LocalPlayer.Character then
			for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end

		if FreezeButtonVisible and FreezePlayerButtonEnabled then
			for _, player in pairs(Players:GetPlayers()) do
				if player ~= LocalPlayer then
					local userIdStr = tostring(player.UserId)
					if not ExcludedPlayers[userIdStr] then
						pcall(function()
							if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
								local hrp = player.Character.HumanoidRootPart
								hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
								hrp.Anchored = true
							end
						end)
					else
						pcall(function()
							if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
								player.Character.HumanoidRootPart.Anchored = false
							end
						end)
					end
				end
			end
		end

		if TpBackEnabled and SelectedTpBackTarget and SelectedTpBackTarget.Character then
			local targetChar = SelectedTpBackTarget.Character
			local targetHum = targetChar:FindFirstChild("Humanoid")
			local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
			local localHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

			if targetHum and targetHum.Health > 0 and targetHrp and localHrp then
				local backOffset = targetHrp.CFrame * CFrame.new(0, 0, 2.5)
				localHrp.CFrame = backOffset
			else
				TpBackEnabled = false
				tpbackbutton.Text = "Tpback: OFF"
				tpbackbutton.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
				tpbackbutton.TextColor3 = Color3.fromRGB(220, 220, 220)
				tpBtnStroke.Color = Color3.fromRGB(0, 170, 255)
			end
		end
	end)

	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			player.CharacterAdded:Connect(function(char)
				local humanoid = char:WaitForChild("Humanoid", 5)
				if humanoid then
					humanoid.HealthChanged:Connect(function(health)
						local maxHealth = humanoid.MaxHealth
						if health < maxHealth then
							PlayerHitsCount[player.Name] = (PlayerHitsCount[player.Name] or 0) + 1
						end
					end)
				end
			end)
		end
	end

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(char)
			local humanoid = char:WaitForChild("Humanoid", 5)
			if humanoid then
				humanoid.HealthChanged:Connect(function(health)
					local maxHealth = humanoid.MaxHealth
					if health < maxHealth then
						PlayerHitsCount[player.Name] = (PlayerHitsCount[player.Name] or 0) + 1
					end
				end)
			end
		end)
	end)

	local translations = {
		ES = {
			Title = "A7SE HUB",
			Welcome = "¡Script ejecutado con éxito!\n\nBienvenido a la interfaz principal.",
			Kill = "kills",
			Utils = "Utils",
			Visual = "Visual",
			Info = "Info",
			Advertencia = "Advertencia",
			Credits = "Créditos",
			Config = "Configuración",
			WarningTitle = "🟢 ADVERTENCIA DE USO / USAGE WARNING",
			WarningText = "No se preocupen el script tiene bypass solo que no los clipen ni los graben descarandose no se descaren\n\nEste script está diseñado strictly con fines de entretenimiento y pruebas. Utilízalo bajo tu propia y absoluta responsabilidad.\n\nEl uso excesivo o indebido de funciones de trampa (cheats) en juegos públicos o protegidos puede resultar en reportes de la comunidad o baneos automáticos por parte de los administradores. ¡Sé siempre prudente y diviértete con responsabilidad!",
			CreditsTitle = "👥 CRÉDITOS DE DESARROLLO",
			CreditsText = "Desarrollado y diseñado por:\n\n• SAID\n• EMMANUEL\n• ALEX\n\nGracias por utilizar A7SE Hub.",
			ConfigTitle = "⚙️ CONFIGURACIÓN DEL HUB",
			ThemeLabel = "Tema de Color:",
			LangLabel = "Idioma / Language:",
			SaveCfg = "Guardar Configuración",
			LoadCfg = "Cargar Configuración",
			Excluir = "Excluir",
			Move = "Move",
			ExcluirTitle = "🛡️ JUGADORES EXCLUIDOS",
			KillTitle = "🎯 KILL OPTIONS",
			UtilsTitle = "🛠️ UTILS OPTIONS",
			VisualTitle = "👁️ VISUAL & FOV OPTIONS"
		},
		EN = {
			Title = "A7SE HUB",
			Welcome = "Script successfully executed!\n\nWelcome to the main interface.",
			Kill = "kills",
			Utils = "Utils",
			Visual = "Visual",
			Info = "Info",
			Advertencia = "Warning",
			Credits = "Credits",
			Config = "Settings",
			WarningTitle = "🟢 USAGE WARNING / ADVERTENCIA DE USO",
			WarningText = "Don't worry, the script has a bypass, just don't clip them or record yourself blatantly, don't be obvious.\n\nThis script is strictly designed for entertainment and testing purposes. Use it at your own risk.\n\nExcessive or improper use of cheat features in public or protected games may result in player reports or automatic bans by game administrators. Always be careful and have fun responsibly!",
			CreditsTitle = "👥 DEVELOPMENT CREDITS",
			CreditsText = "Developed and designed by:\n\n• SAID\n• EMMANUEL\n• ALEX\n\nThank you for using A7SE Hub.",
			ConfigTitle = "⚙️ HUB SETTINGS",
			ThemeLabel = "Color Theme:",
			LangLabel = "Language / Idioma:",
			SaveCfg = "Save Configuration",
			LoadCfg = "Load Configuration",
			Excluir = "Exclude",
			Move = "Move",
			ExcluirTitle = "🛡️ EXCLUDED PLAYERS",
			KillTitle = "🎯 KILL OPTIONS",
			UtilsTitle = "🛠️ UTILS OPTIONS",
			VisualTitle = "👁️ VISUAL & FOV OPTIONS"
		}
	}

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "A7SEMainScreen"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true

	local success, _ = pcall(function() ScreenGui.Parent = CoreGui end)
	if not success then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

	local MainMenu = Instance.new("Frame")
	MainMenu.Name = "A7SEMenu"
	MainMenu.Size = UDim2.new(0, 650, 0, 370)
	MainMenu.Position = UDim2.new(0.5, 0, 0.5, 0)
	MainMenu.AnchorPoint = Vector2.new(0.5, 0.5)
	MainMenu.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	MainMenu.BorderSizePixel = 0
	MainMenu.Visible = true
	MainMenu.ClipsDescendants = true
	MainMenu.Parent = ScreenGui

	local MenuCorner = Instance.new("UICorner")
	MenuCorner.CornerRadius = UDim.new(0, 16)
	MenuCorner.Parent = MainMenu

	makeDraggable(MainMenu)

	local MenuStroke = Instance.new("UIStroke")
	MenuStroke.Thickness = 2
	MenuStroke.Color = Color3.fromRGB(255, 255, 255)
	MenuStroke.Transparency = 0.2
	MenuStroke.Parent = MainMenu

	local StrokeGradient = Instance.new("UIGradient")
	StrokeGradient.Parent = MenuStroke

	local function updateThemeColors()
		if currentTheme == "Azul" then
			StrokeGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 230, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(140, 0, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 230, 255))
			})
		elseif currentTheme == "Verde" then
			StrokeGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 255, 50)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 80, 10)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 255, 50))
			})
		elseif currentTheme == "Amarillo" then
			StrokeGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 50)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 100, 10)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 50))
			})
		elseif currentTheme == "Negro" then
			StrokeGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 40, 40)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 10, 10)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 40, 40))
			})
		elseif currentTheme == "Rosa" then
			StrokeGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 0, 100)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 105, 180))
			})
		elseif currentTheme == "Rainbow" then
			StrokeGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 255)),
				ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255))
			})
		end
		saveConfiguration()
	end

	updateThemeColors()

	local renderConn
	renderConn = RunService.RenderStepped:Connect(function(deltaTime)
		if StrokeGradient and StrokeGradient.Parent then
			StrokeGradient.Rotation = (StrokeGradient.Rotation + (60 * deltaTime)) % 360
		else
			renderConn:Disconnect()
		end
	end)

	local CloseButton = Instance.new("TextButton")
	CloseButton.Name = "CloseButton"
	CloseButton.Size = UDim2.new(0, 28, 0, 28)
	CloseButton.Position = UDim2.new(1, -38, 0, 10)
	CloseButton.BackgroundColor3 = Color3.fromRGB(25, 15, 20)
	CloseButton.BorderSizePixel = 0
	CloseButton.Text = "✕"
	CloseButton.TextColor3 = Color3.fromRGB(255, 80, 80)
	CloseButton.TextSize = 14
	CloseButton.Font = Enum.Font.GothamBold
	CloseButton.AutoButtonColor = false
	CloseButton.ZIndex = 10
	CloseButton.Parent = MainMenu

	connectButtonSound(CloseButton)

	local CloseCorner = Instance.new("UICorner")
	CloseCorner.CornerRadius = UDim.new(1, 0)
	CloseCorner.Parent = CloseButton

	CloseButton.MouseButton1Click:Connect(function()
		animateButtonPress(CloseButton)
		saveConfiguration()
		local closeTween = TweenService:Create(MainMenu, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)})
		closeTween:Play()
		closeTween.Completed:Connect(function()
			ScreenGui:Destroy()

			local ReopenGui = Instance.new("ScreenGui")
			ReopenGui.Name = "A7SEReopenGui"
			ReopenGui.ResetOnSpawn = false
			ReopenGui.IgnoreGuiInset = true

			local pSuccess, _ = pcall(function() ReopenGui.Parent = CoreGui end)
			if not pSuccess then ReopenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

			local ReopenBtn = Instance.new("TextButton")
			ReopenBtn.Name = "ReopenButton"
			ReopenBtn.Size = UDim2.new(0, 190, 0, 52)
			ReopenBtn.Position = savedButtonPosition
			ReopenBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
			ReopenBtn.Text = "       A7SE"
			ReopenBtn.TextColor3 = Color3.fromRGB(0, 230, 255)
			ReopenBtn.TextSize = 16
			ReopenBtn.Font = Enum.Font.GothamBlack
			ReopenBtn.AutoButtonColor = false
			ReopenBtn.Parent = ReopenGui

			connectButtonSound(ReopenBtn)

			local ReopenImage = Instance.new("ImageLabel")
			ReopenImage.Size = UDim2.new(0, 36, 0, 36)
			ReopenImage.Position = UDim2.new(0, 10, 0.5, -18)
			ReopenImage.BackgroundTransparency = 1
			ReopenImage.Image = "rbxassetid://76853130217922"
			ReopenImage.ScaleType = Enum.ScaleType.Fit
			ReopenImage.Parent = ReopenBtn

			local BtnCorner = Instance.new("UICorner")
			BtnCorner.CornerRadius = UDim.new(0, 10)
			BtnCorner.Parent = ReopenBtn

			local BtnStroke = Instance.new("UIStroke")
			BtnStroke.Thickness = 2
			BtnStroke.Color = Color3.fromRGB(0, 170, 255)
			BtnStroke.Transparency = 0.2
			BtnStroke.Parent = ReopenBtn

			makeDraggable(ReopenBtn)
			
			ReopenBtn.MouseButton1Click:Connect(function()
				animateButtonPress(ReopenBtn)
				savedButtonPosition = ReopenBtn.Position
				saveConfiguration()
				ReopenGui:Destroy()
				pcall(function() FovGui:Destroy() end)
				pcall(function() FreezeButtonGui:Destroy() end)
				pcall(function() TpBackFloatingGui:Destroy() end)
				ExecuteHub()
			end)
		end)
	end)

	local function createMenuButton(name, textKey, position)
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.Size = UDim2.new(0, 150, 0, 32)
		btn.Position = position
		btn.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
		btn.BorderSizePixel = 0
		btn.Text = translations[currentLanguage][textKey]
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.TextSize = 13
		btn.Font = Enum.Font.GothamBold
		btn.AutoButtonColor = false
		btn.Parent = MainMenu

		connectButtonSound(btn)

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = btn

		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1
		stroke.Color = Color3.fromRGB(0, 170, 255)
		stroke.Transparency = 0.5
		stroke.Parent = btn

		btn.MouseButton1Click:Connect(function() animateButtonPress(btn) end)
		return btn
	end

	local KillButton = createMenuButton("KillButton", "Kill", UDim2.new(0, 20, 0, 15))
	local UtilsButton = createMenuButton("UtilsButton", "Utils", UDim2.new(0, 20, 0, 53))
	local VisualButton = createMenuButton("VisualButton", "Visual", UDim2.new(0, 20, 0, 91))
	local InfoButton = createMenuButton("InfoButton", "Info", UDim2.new(0, 20, 0, 129))
	local AdvertenciaButton = createMenuButton("AdvertenciaButton", "Advertencia", UDim2.new(0, 20, 0, 167))
	local ExcluirButton = createMenuButton("ExcluirButton", "Excluir", UDim2.new(0, 20, 0, 205))
	local MoveButton = createMenuButton("MoveButton", "Move", UDim2.new(0, 20, 0, 243))

	local CreditsButton = createMenuButton("CreditsButton", "Credits", UDim2.new(0, 20, 1, -86))
	local ConfigButton = createMenuButton("ConfigButton", "Config", UDim2.new(0, 20, 1, -48))

	local MainContentFrame = Instance.new("Frame")
	MainContentFrame.Size = UDim2.new(1, -210, 1, 0)
	MainContentFrame.Position = UDim2.new(0, 190, 0, 0)
	MainContentFrame.BackgroundTransparency = 1
	MainContentFrame.Visible = true
	MainContentFrame.Parent = MainMenu

	local MenuTitle = Instance.new("TextLabel")
	MenuTitle.Size = UDim2.new(0, 260, 0, 30)
	MenuTitle.Position = UDim2.new(0, 10, 0, 25)
	MenuTitle.BackgroundTransparency = 1
	MenuTitle.Text = translations[currentLanguage].Title
	MenuTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	MenuTitle.TextSize = 24
	MenuTitle.TextXAlignment = Enum.TextXAlignment.Left
	MenuTitle.Font = Enum.Font.GothamBlack
	MenuTitle.Parent = MainContentFrame

	local MenuWelcome = Instance.new("TextLabel")
	MenuWelcome.Size = UDim2.new(0, 300, 0, 180)
	MenuWelcome.Position = UDim2.new(0, 10, 0, 65)
	MenuWelcome.BackgroundTransparency = 1
	MenuWelcome.Text = translations[currentLanguage].Welcome
	MenuWelcome.TextColor3 = Color3.fromRGB(180, 180, 200)
	MenuWelcome.TextSize = 14
	MenuWelcome.TextXAlignment = Enum.TextXAlignment.Left
	MenuWelcome.TextYAlignment = Enum.TextYAlignment.Top
	MenuWelcome.Font = Enum.Font.GothamMedium
	MenuWelcome.TextWrapped = true
	MenuWelcome.Parent = MainContentFrame

	local MenuImage = Instance.new("ImageLabel")
	MenuImage.Size = UDim2.new(0, 330, 0, 330)
	MenuImage.Position = UDim2.new(1, -340, 0, 20)
	MenuImage.BackgroundTransparency = 1
	MenuImage.Image = "rbxassetid://121971847555169"
	MenuImage.ScaleType = Enum.ScaleType.Fit
	MenuImage.Parent = MainMenu

	--// PANEL INFO
	local InfoFrame = Instance.new("ScrollingFrame")
	InfoFrame.Size = UDim2.new(1, -220, 1, -30)
	InfoFrame.Position = UDim2.new(0, 190, 0, 15)
	InfoFrame.BackgroundTransparency = 1
	InfoFrame.Visible = false
	InfoFrame.CanvasSize = UDim2.new(0, 0, 0, 380)
	InfoFrame.ScrollBarThickness = 4
	InfoFrame.Parent = MainMenu

	local InfoTitleLabel = Instance.new("TextLabel")
	InfoTitleLabel.Size = UDim2.new(1, -15, 0, 35)
	InfoTitleLabel.Position = UDim2.new(0, 0, 0, 5)
	InfoTitleLabel.BackgroundTransparency = 1
	InfoTitleLabel.Text = "💬 INFORMACIÓN DEL SCRIPT"
	InfoTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	InfoTitleLabel.TextSize = 17
	InfoTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	InfoTitleLabel.Font = Enum.Font.GothamBlack
	InfoTitleLabel.Parent = InfoFrame

	local InfoTextLabel = Instance.new("TextLabel")
	InfoTextLabel.Size = UDim2.new(1, -15, 0, 220)
	InfoTextLabel.Position = UDim2.new(0, 0, 0, 45)
	InfoTextLabel.BackgroundTransparency = 1
	InfoTextLabel.Text = "Este es el discord del script se llama LW7 el mejor script del mundo nos tomó mucho esfuerzo a mi y mis ayudantes pero ya lo terminamos y este es el discord:\n\nhttps://discord.gg/deq4cufFtH"
	InfoTextLabel.TextColor3 = Color3.fromRGB(200, 200, 220)
	InfoTextLabel.TextSize = 13
	InfoTextLabel.TextXAlignment = Enum.TextXAlignment.Left
	InfoTextLabel.TextYAlignment = Enum.TextYAlignment.Top
	InfoTextLabel.Font = Enum.Font.GothamMedium
	InfoTextLabel.TextWrapped = true
	InfoTextLabel.Parent = InfoFrame

	local CopyDiscordBtn = Instance.new("TextButton")
	CopyDiscordBtn.Size = UDim2.new(1, -15, 0, 42)
	CopyDiscordBtn.Position = UDim2.new(0, 0, 0, 280)
	CopyDiscordBtn.BackgroundColor3 = Color3.fromRGB(20, 120, 60)
	CopyDiscordBtn.Text = "Copiar Discord"
	CopyDiscordBtn.TextColor3 = Color3.fromRGB(100, 255, 150)
	CopyDiscordBtn.TextSize = 13
	CopyDiscordBtn.Font = Enum.Font.GothamBold
	CopyDiscordBtn.AutoButtonColor = false
	CopyDiscordBtn.Parent = InfoFrame

	connectButtonSound(CopyDiscordBtn)
	Instance.new("UICorner", CopyDiscordBtn).CornerRadius = UDim.new(0, 8)
	local copyStroke = Instance.new("UIStroke")
	copyStroke.Thickness = 1
	copyStroke.Color = Color3.fromRGB(0, 255, 100)
	copyStroke.Parent = CopyDiscordBtn

	CopyDiscordBtn.MouseButton1Click:Connect(function()
		animateButtonPress(CopyDiscordBtn)
		if Clipboard then
			Clipboard("https://discord.gg/deq4cufFtH")
		end
		StarterGui:SetCore("SendNotification", {
			Title = "LW7 Script",
			Text = "Discord copiado con éxito",
			Duration = 3
		})
	end)

	--// PANEL KILL
	local KillFrame = Instance.new("ScrollingFrame")
	KillFrame.Size = UDim2.new(1, -220, 1, -30)
	KillFrame.Position = UDim2.new(0, 190, 0, 15)
	KillFrame.BackgroundTransparency = 1
	KillFrame.Visible = false
	KillFrame.CanvasSize = UDim2.new(0, 0, 0, 300)
	KillFrame.ScrollBarThickness = 4
	KillFrame.Parent = MainMenu

	local KillTitleLabel = Instance.new("TextLabel")
	KillTitleLabel.Size = UDim2.new(1, -15, 0, 35)
	KillTitleLabel.Position = UDim2.new(0, 0, 0, 5)
	KillTitleLabel.BackgroundTransparency = 1
	KillTitleLabel.Text = translations[currentLanguage].KillTitle
	KillTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	KillTitleLabel.TextSize = 17
	KillTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	KillTitleLabel.Font = Enum.Font.GothamBlack
	KillTitleLabel.Parent = KillFrame

	local NormalAimbotBtn = Instance.new("TextButton")
	NormalAimbotBtn.Size = UDim2.new(1, -15, 0, 42)
	NormalAimbotBtn.Position = UDim2.new(0, 0, 0, 45)
	NormalAimbotBtn.BackgroundColor3 = NormalAimbotEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	NormalAimbotBtn.Text = "Normal Aimbot: " .. (NormalAimbotEnabled and "ON" or "OFF")
	NormalAimbotBtn.TextColor3 = NormalAimbotEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	NormalAimbotBtn.TextSize = 13
	NormalAimbotBtn.Font = Enum.Font.GothamBold
	NormalAimbotBtn.AutoButtonColor = false
	NormalAimbotBtn.Parent = KillFrame

	connectButtonSound(NormalAimbotBtn)

	local aimbotCorner = Instance.new("UICorner")
	aimbotCorner.CornerRadius = UDim.new(0, 8)
	aimbotCorner.Parent = NormalAimbotBtn

	local aimbotStroke = Instance.new("UIStroke")
	aimbotStroke.Thickness = 1
	aimbotStroke.Color = NormalAimbotEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	aimbotStroke.Parent = NormalAimbotBtn

	local SmoothAimbotBtn = Instance.new("TextButton")
	SmoothAimbotBtn.Size = UDim2.new(1, -15, 0, 42)
	SmoothAimbotBtn.Position = UDim2.new(0, 0, 0, 95)
	SmoothAimbotBtn.BackgroundColor3 = SmoothAimbotEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	SmoothAimbotBtn.Text = "Aimbot Disimulado: " .. (SmoothAimbotEnabled and "ON" or "OFF")
	SmoothAimbotBtn.TextColor3 = SmoothAimbotEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	SmoothAimbotBtn.TextSize = 13
	SmoothAimbotBtn.Font = Enum.Font.GothamBold
	SmoothAimbotBtn.AutoButtonColor = false
	SmoothAimbotBtn.Parent = KillFrame

	connectButtonSound(SmoothAimbotBtn)

	local smoothCorner = Instance.new("UICorner")
	smoothCorner.CornerRadius = UDim.new(0, 8)
	smoothCorner.Parent = SmoothAimbotBtn

	local smoothStroke = Instance.new("UIStroke")
	smoothStroke.Thickness = 1
	smoothStroke.Color = SmoothAimbotEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	smoothStroke.Parent = SmoothAimbotBtn

	NormalAimbotBtn.MouseButton1Click:Connect(function()
		animateButtonPress(NormalAimbotBtn)
		NormalAimbotEnabled = not NormalAimbotEnabled
		if NormalAimbotEnabled then
			SmoothAimbotEnabled = false
			SmoothAimbotBtn.Text = "Aimbot Disimulado: OFF"
			SmoothAimbotBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
			SmoothAimbotBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
			smoothStroke.Color = Color3.fromRGB(60, 60, 80)
		end
		NormalAimbotBtn.Text = "Normal Aimbot: " .. (NormalAimbotEnabled and "ON" or "OFF")
		NormalAimbotBtn.BackgroundColor3 = NormalAimbotEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		NormalAimbotBtn.TextColor3 = NormalAimbotEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		aimbotStroke.Color = NormalAimbotEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	end)

	SmoothAimbotBtn.MouseButton1Click:Connect(function()
		animateButtonPress(SmoothAimbotBtn)
		SmoothAimbotEnabled = not SmoothAimbotEnabled
		if SmoothAimbotEnabled then
			NormalAimbotEnabled = false
			NormalAimbotBtn.Text = "Normal Aimbot: OFF"
			NormalAimbotBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
			NormalAimbotBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
			aimbotStroke.Color = Color3.fromRGB(60, 60, 80)
		end
		SmoothAimbotBtn.Text = "Aimbot Disimulado: " .. (SmoothAimbotEnabled and "ON" or "OFF")
		SmoothAimbotBtn.BackgroundColor3 = SmoothAimbotEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		SmoothAimbotBtn.TextColor3 = SmoothAimbotEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		smoothStroke.Color = SmoothAimbotEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	end)

	--// PANEL VISUAL
	local VisualFrame = Instance.new("ScrollingFrame")
	VisualFrame.Size = UDim2.new(1, -220, 1, -30)
	VisualFrame.Position = UDim2.new(0, 190, 0, 15)
	VisualFrame.BackgroundTransparency = 1
	VisualFrame.Visible = false
	VisualFrame.CanvasSize = UDim2.new(0, 0, 0, 470)
	VisualFrame.ScrollBarThickness = 4
	VisualFrame.Parent = MainMenu

	local VisualTitleLabel = Instance.new("TextLabel")
	VisualTitleLabel.Size = UDim2.new(1, -15, 0, 35)
	VisualTitleLabel.Position = UDim2.new(0, 0, 0, 5)
	VisualTitleLabel.BackgroundTransparency = 1
	VisualTitleLabel.Text = translations[currentLanguage].VisualTitle
	VisualTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	VisualTitleLabel.TextSize = 17
	VisualTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	VisualTitleLabel.Font = Enum.Font.GothamBlack
	VisualTitleLabel.Parent = VisualFrame

	local RivalHealthBtn = Instance.new("TextButton")
	RivalHealthBtn.Size = UDim2.new(1, -15, 0, 42)
	RivalHealthBtn.Position = UDim2.new(0, 0, 0, 45)
	RivalHealthBtn.BackgroundColor3 = RivalHealthEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	RivalHealthBtn.Text = "Vida de los rivales: " .. (RivalHealthEnabled and "ON" or "OFF")
	RivalHealthBtn.TextColor3 = RivalHealthEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	RivalHealthBtn.TextSize = 13
	RivalHealthBtn.Font = Enum.Font.GothamBold
	RivalHealthBtn.AutoButtonColor = false
	RivalHealthBtn.Parent = VisualFrame

	connectButtonSound(RivalHealthBtn)
	Instance.new("UICorner", RivalHealthBtn).CornerRadius = UDim.new(0, 8)
	local rhStroke = Instance.new("UIStroke")
	rhStroke.Thickness = 1
	rhStroke.Color = RivalHealthEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	rhStroke.Parent = RivalHealthBtn

	RivalHealthBtn.MouseButton1Click:Connect(function()
		animateButtonPress(RivalHealthBtn)
		RivalHealthEnabled = not RivalHealthEnabled
		RivalHealthBtn.Text = "Vida de los rivales: " .. (RivalHealthEnabled and "ON" or "OFF")
		RivalHealthBtn.BackgroundColor3 = RivalHealthEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		RivalHealthBtn.TextColor3 = RivalHealthEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		rhStroke.Color = RivalHealthEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
		saveConfiguration()
	end)

	local RainbowEspBtn = Instance.new("TextButton")
	RainbowEspBtn.Size = UDim2.new(1, -15, 0, 42)
	RainbowEspBtn.Position = UDim2.new(0, 0, 0, 95)
	RainbowEspBtn.BackgroundColor3 = RainbowEspEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	RainbowEspBtn.Text = "ESP Rainbow: " .. (RainbowEspEnabled and "ON" or "OFF")
	RainbowEspBtn.TextColor3 = RainbowEspEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	RainbowEspBtn.TextSize = 13
	RainbowEspBtn.Font = Enum.Font.GothamBold
	RainbowEspBtn.AutoButtonColor = false
	RainbowEspBtn.Parent = VisualFrame

	connectButtonSound(RainbowEspBtn)
	Instance.new("UICorner", RainbowEspBtn).CornerRadius = UDim.new(0, 8)
	local reStroke = Instance.new("UIStroke")
	reStroke.Thickness = 1
	reStroke.Color = RainbowEspEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	reStroke.Parent = RainbowEspBtn

	RainbowEspBtn.MouseButton1Click:Connect(function()
		animateButtonPress(RainbowEspBtn)
		RainbowEspEnabled = not RainbowEspEnabled
		RainbowEspBtn.Text = "ESP Rainbow: " .. (RainbowEspEnabled and "ON" or "OFF")
		RainbowEspBtn.BackgroundColor3 = RainbowEspEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		RainbowEspBtn.TextColor3 = RainbowEspEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		reStroke.Color = RainbowEspEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
		saveConfiguration()
	end)

	local ShowFovBtn = Instance.new("TextButton")
	ShowFovBtn.Size = UDim2.new(1, -15, 0, 42)
	ShowFovBtn.Position = UDim2.new(0, 0, 0, 145)
	ShowFovBtn.BackgroundColor3 = ShowFovEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	ShowFovBtn.Text = "Show FOV: " .. (ShowFovEnabled and "ON" or "OFF")
	ShowFovBtn.TextColor3 = ShowFovEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	ShowFovBtn.TextSize = 13
	ShowFovBtn.Font = Enum.Font.GothamBold
	ShowFovBtn.AutoButtonColor = false
	ShowFovBtn.Parent = VisualFrame

	connectButtonSound(ShowFovBtn)
	Instance.new("UICorner", ShowFovBtn).CornerRadius = UDim.new(0, 8)
	local sfStroke = Instance.new("UIStroke")
	sfStroke.Thickness = 1
	sfStroke.Color = ShowFovEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	sfStroke.Parent = ShowFovBtn

	ShowFovBtn.MouseButton1Click:Connect(function()
		animateButtonPress(ShowFovBtn)
		ShowFovEnabled = not ShowFovEnabled
		ShowFovBtn.Text = "Show FOV: " .. (ShowFovEnabled and "ON" or "OFF")
		ShowFovBtn.BackgroundColor3 = ShowFovEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		ShowFovBtn.TextColor3 = ShowFovEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		sfStroke.Color = ShowFovEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
		updateFovVisuals()
	end)

	local FovSizeLabel = Instance.new("TextLabel")
	FovSizeLabel.Size = UDim2.new(1, -15, 0, 25)
	FovSizeLabel.Position = UDim2.new(0, 0, 0, 195)
	FovSizeLabel.BackgroundTransparency = 1
	FovSizeLabel.Text = "Tamaño FOV: " .. tostring(FovSize)
	FovSizeLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	FovSizeLabel.TextSize = 13
	FovSizeLabel.TextXAlignment = Enum.TextXAlignment.Left
	FovSizeLabel.Font = Enum.Font.GothamBold
	FovSizeLabel.Parent = VisualFrame

	local decreaseFovBtn = Instance.new("TextButton")
	decreaseFovBtn.Size = UDim2.new(0, 100, 0, 30)
	decreaseFovBtn.Position = UDim2.new(0, 0, 0, 225)
	decreaseFovBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	decreaseFovBtn.Text = "- 10"
	decreaseFovBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	decreaseFovBtn.TextSize = 12
	decreaseFovBtn.Font = Enum.Font.GothamBold
	decreaseFovBtn.AutoButtonColor = false
	decreaseFovBtn.Parent = VisualFrame
	connectButtonSound(decreaseFovBtn)
	Instance.new("UICorner", decreaseFovBtn).CornerRadius = UDim.new(0, 6)

	decreaseFovBtn.MouseButton1Click:Connect(function()
		animateButtonPress(decreaseFovBtn)
		FovSize = math.clamp(FovSize - 10, 20, 400)
		FovSizeLabel.Text = "Tamaño FOV: " .. tostring(FovSize)
		updateFovVisuals()
	end)

	local increaseFovBtn = Instance.new("TextButton")
	increaseFovBtn.Size = UDim2.new(0, 100, 0, 30)
	increaseFovBtn.Position = UDim2.new(0, 110, 0, 225)
	increaseFovBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	increaseFovBtn.Text = "+ 10"
	increaseFovBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	increaseFovBtn.TextSize = 12
	increaseFovBtn.Font = Enum.Font.GothamBold
	increaseFovBtn.AutoButtonColor = false
	increaseFovBtn.Parent = VisualFrame
	connectButtonSound(increaseFovBtn)
	Instance.new("UICorner", increaseFovBtn).CornerRadius = UDim.new(0, 6)

	increaseFovBtn.MouseButton1Click:Connect(function()
		animateButtonPress(increaseFovBtn)
		FovSize = math.clamp(FovSize + 10, 20, 400)
		FovSizeLabel.Text = "Tamaño FOV: " .. tostring(FovSize)
		updateFovVisuals()
	end)

	local FovColorLabel = Instance.new("TextLabel")
	FovColorLabel.Size = UDim2.new(1, -15, 0, 25)
	FovColorLabel.Position = UDim2.new(0, 0, 0, 265)
	FovColorLabel.BackgroundTransparency = 1
	FovColorLabel.Text = "Color FOV:"
	FovColorLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	FovColorLabel.TextSize = 13
	FovColorLabel.TextXAlignment = Enum.TextXAlignment.Left
	FovColorLabel.Font = Enum.Font.GothamBold
	FovColorLabel.Parent = VisualFrame

	local fovColors = {"Verde", "Azul", "Amarillo", "Rojo", "Negro", "Blanco", "Morado", "Rainbow"}
	for i, colName in ipairs(fovColors) do
		local cBtn = Instance.new("TextButton")
		cBtn.Name = "FovCol_" .. colName
		cBtn.Size = UDim2.new(0, 95, 0, 28)
		local row = math.floor((i - 1) / 3)
		local col = (i - 1) % 3
		cBtn.Position = UDim2.new(0, col * 105, 0, 295 + (row * 34))
		cBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
		cBtn.Text = colName
		cBtn.TextColor3 = (FovColorChoice == colName) and Color3.fromRGB(0, 240, 255) or Color3.fromRGB(180, 180, 180)
		cBtn.TextSize = 11
		cBtn.Font = Enum.Font.GothamBold
		cBtn.AutoButtonColor = false
		cBtn.Parent = VisualFrame

		connectButtonSound(cBtn)
		Instance.new("UICorner", cBtn).CornerRadius = UDim.new(0, 6)
		local cStroke = Instance.new("UIStroke")
		cStroke.Thickness = 1
		cStroke.Color = (FovColorChoice == colName) and Color3.fromRGB(0, 230, 255) or Color3.fromRGB(60, 60, 80)
		cStroke.Parent = cBtn

		cBtn.MouseButton1Click:Connect(function()
			animateButtonPress(cBtn)
			FovColorChoice = colName
			updateFovVisuals()
			for _, child in ipairs(VisualFrame:GetChildren()) do
				if child:IsA("TextButton") and child.Name:sub(1, 7) == "FovCol_" then
					local selected = (child.Name == "FovCol_" .. FovColorChoice)
					child.TextColor3 = selected and Color3.fromRGB(0, 240, 255) or Color3.fromRGB(180, 180, 180)
					local s = child:FindFirstChildOfClass("UIStroke")
					if s then s.Color = selected and Color3.fromRGB(0, 240, 255) or Color3.fromRGB(60, 60, 80) end
				end
			end
		end)
	end

	--// PANEL UTILS (CON LA OPCIÓN FLY AGREGADA)
	local UtilsFrame = Instance.new("ScrollingFrame")
	UtilsFrame.Size = UDim2.new(1, -220, 1, -30)
	UtilsFrame.Position = UDim2.new(0, 190, 0, 15)
	UtilsFrame.BackgroundTransparency = 1
	UtilsFrame.Visible = false
	UtilsFrame.CanvasSize = UDim2.new(0, 0, 0, 600)
	UtilsFrame.ScrollBarThickness = 4
	UtilsFrame.Parent = MainMenu

	local UtilsTitleLabel = Instance.new("TextLabel")
	UtilsTitleLabel.Size = UDim2.new(1, -15, 0, 35)
	UtilsTitleLabel.Position = UDim2.new(0, 0, 0, 5)
	UtilsTitleLabel.BackgroundTransparency = 1
	UtilsTitleLabel.Text = translations[currentLanguage].UtilsTitle
	UtilsTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	UtilsTitleLabel.TextSize = 17
	UtilsTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	UtilsTitleLabel.Font = Enum.Font.GothamBlack
	UtilsTitleLabel.Parent = UtilsFrame

	--// BOTÓN FLY EN UTILS
	local FlyBtn = Instance.new("TextButton")
	FlyBtn.Size = UDim2.new(1, -15, 0, 42)
	FlyBtn.Position = UDim2.new(0, 0, 0, 45)
	FlyBtn.BackgroundColor3 = FlyEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	FlyBtn.Text = "Fly: " .. (FlyEnabled and "ON" or "OFF")
	FlyBtn.TextColor3 = FlyEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	FlyBtn.TextSize = 13
	FlyBtn.Font = Enum.Font.GothamBold
	FlyBtn.AutoButtonColor = false
	FlyBtn.Parent = UtilsFrame

	connectButtonSound(FlyBtn)
	Instance.new("UICorner", FlyBtn).CornerRadius = UDim.new(0, 8)
	local flyStroke = Instance.new("UIStroke")
	flyStroke.Thickness = 1
	flyStroke.Color = FlyEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	flyStroke.Parent = FlyBtn

	FlyBtn.MouseButton1Click:Connect(function()
		animateButtonPress(FlyBtn)
		FlyEnabled = not FlyEnabled
		FlyBtn.Text = "Fly: " .. (FlyEnabled and "ON" or "OFF")
		FlyBtn.BackgroundColor3 = FlyEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		FlyBtn.TextColor3 = FlyEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		flyStroke.Color = FlyEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	end)

	local NoclipBtn = Instance.new("TextButton")
	NoclipBtn.Size = UDim2.new(1, -15, 0, 42)
	NoclipBtn.Position = UDim2.new(0, 0, 0, 95)
	NoclipBtn.BackgroundColor3 = NoclipEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	NoclipBtn.Text = "Noclip: " .. (NoclipEnabled and "ON" or "OFF")
	NoclipBtn.TextColor3 = NoclipEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	NoclipBtn.TextSize = 13
	NoclipBtn.Font = Enum.Font.GothamBold
	NoclipBtn.AutoButtonColor = false
	NoclipBtn.Parent = UtilsFrame

	connectButtonSound(NoclipBtn)
	Instance.new("UICorner", NoclipBtn).CornerRadius = UDim.new(0, 8)
	local noclipStroke = Instance.new("UIStroke")
	noclipStroke.Thickness = 1
	noclipStroke.Color = NoclipEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	noclipStroke.Parent = NoclipBtn

	NoclipBtn.MouseButton1Click:Connect(function()
		animateButtonPress(NoclipBtn)
		NoclipEnabled = not NoclipEnabled
		NoclipBtn.Text = "Noclip: " .. (NoclipEnabled and "ON" or "OFF")
		NoclipBtn.BackgroundColor3 = NoclipEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		NoclipBtn.TextColor3 = NoclipEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		noclipStroke.Color = NoclipEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	end)

	local FreezeToggleBtn = Instance.new("TextButton")
	FreezeToggleBtn.Size = UDim2.new(1, -15, 0, 42)
	FreezeToggleBtn.Position = UDim2.new(0, 0, 0, 145)
	FreezeToggleBtn.BackgroundColor3 = FreezeButtonVisible and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	FreezeToggleBtn.Text = "Botones Flotantes (Freeze/Tp): " .. (FreezeButtonVisible and "ON" or "OFF")
	FreezeToggleBtn.TextColor3 = FreezeButtonVisible and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	FreezeToggleBtn.TextSize = 13
	FreezeToggleBtn.Font = Enum.Font.GothamBold
	FreezeToggleBtn.AutoButtonColor = false
	FreezeToggleBtn.Parent = UtilsFrame

	connectButtonSound(FreezeToggleBtn)
	Instance.new("UICorner", FreezeToggleBtn).CornerRadius = UDim.new(0, 8)
	local freezeToggleStroke = Instance.new("UIStroke")
	freezeToggleStroke.Thickness = 1
	freezeToggleStroke.Color = FreezeButtonVisible and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	freezeToggleStroke.Parent = FreezeToggleBtn

	FreezeToggleBtn.MouseButton1Click:Connect(function()
		animateButtonPress(FreezeToggleBtn)
		FreezeButtonVisible = not FreezeButtonVisible
		FreezeToggleBtn.Text = "Botones Flotantes (Freeze/Tp): " .. (FreezeButtonVisible and "ON" or "OFF")
		FreezeToggleBtn.BackgroundColor3 = FreezeButtonVisible and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		FreezeToggleBtn.TextColor3 = FreezeButtonVisible and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		freezeToggleStroke.Color = FreezeButtonVisible and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
		
		freezeplayerbutton.Visible = FreezeButtonVisible
		tpbackbutton.Visible = FreezeButtonVisible
		saveConfiguration()
	end)

	local TpBackUtilsTitle = Instance.new("TextLabel")
	TpBackUtilsTitle.Size = UDim2.new(1, -15, 0, 30)
	TpBackUtilsTitle.Position = UDim2.new(0, 0, 0, 195)
	TpBackUtilsTitle.BackgroundTransparency = 1
	TpBackUtilsTitle.Text = "🎯 Seleccionar Objetivo Tpback:"
	TpBackUtilsTitle.TextColor3 = Color3.fromRGB(0, 230, 255)
	TpBackUtilsTitle.TextSize = 13
	TpBackUtilsTitle.TextXAlignment = Enum.TextXAlignment.Left
	TpBackUtilsTitle.Font = Enum.Font.GothamBold
	TpBackUtilsTitle.Parent = UtilsFrame

	local TpBackPlayersScroll = Instance.new("ScrollingFrame")
	TpBackPlayersScroll.Size = UDim2.new(1, -15, 0, 160)
	TpBackPlayersScroll.Position = UDim2.new(0, 0, 0, 230)
	TpBackPlayersScroll.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
	TpBackPlayersScroll.BackgroundTransparency = 0.5
	TpBackPlayersScroll.BorderSizePixel = 0
	TpBackPlayersScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	TpBackPlayersScroll.ScrollBarThickness = 4
	TpBackPlayersScroll.Parent = UtilsFrame
	Instance.new("UICorner", TpBackPlayersScroll).CornerRadius = UDim.new(0, 8)
	local tpScrollStroke = Instance.new("UIStroke")
	tpScrollStroke.Thickness = 1
	tpScrollStroke.Color = Color3.fromRGB(60, 60, 80)
	tpScrollStroke.Parent = TpBackPlayersScroll

	local TpBackListLayout = Instance.new("UIListLayout")
	TpBackListLayout.Parent = TpBackPlayersScroll
	TpBackListLayout.SortOrder = Enum.SortOrder.Name
	TpBackListLayout.Padding = UDim.new(0, 5)

	TpBackListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		TpBackPlayersScroll.CanvasSize = UDim2.new(0, 0, 0, TpBackListLayout.AbsoluteContentSize.Y + 10)
	end)

	local function refreshUtilsTpBackList()
		for _, child in ipairs(TpBackPlayersScroll:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer then
				local userIdStr = tostring(player.UserId)
				if not ExcludedPlayers[userIdStr] then
					local pBtn = Instance.new("TextButton")
					pBtn.Size = UDim2.new(1, -10, 0, 35)
					pBtn.BackgroundColor3 = (SelectedTpBackTarget == player) and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 30)
					pBtn.Text = player.DisplayName .. " (@" .. player.Name .. ")"
					pBtn.TextColor3 = (SelectedTpBackTarget == player) and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
					pBtn.TextSize = 11
					pBtn.Font = Enum.Font.GothamBold
					pBtn.AutoButtonColor = false
					pBtn.Parent = TpBackPlayersScroll

					connectButtonSound(pBtn)
					Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 6)

					pBtn.MouseButton1Click:Connect(function()
						animateButtonPress(pBtn)
						if SelectedTpBackTarget == player then
							SelectedTpBackTarget = nil
							TpBackEnabled = false
							tpbackbutton.Text = "Tpback: OFF"
							tpbackbutton.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
							tpbackbutton.TextColor3 = Color3.fromRGB(220, 220, 220)
							tpBtnStroke.Color = Color3.fromRGB(0, 170, 255)
						else
							SelectedTpBackTarget = player
						end
						refreshUtilsTpBackList()
					end)
				end
			end
		end
	end

	local ClearTpTargetBtn = Instance.new("TextButton")
	ClearTpTargetBtn.Size = UDim2.new(1, -15, 0, 35)
	ClearTpTargetBtn.Position = UDim2.new(0, 0, 0, 398)
	ClearTpTargetBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
	ClearTpTargetBtn.Text = "Quitar Objetivo Seleccionado"
	ClearTpTargetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	ClearTpTargetBtn.TextSize = 11
	ClearTpTargetBtn.Font = Enum.Font.GothamBold
	ClearTpTargetBtn.AutoButtonColor = false
	ClearTpTargetBtn.Parent = UtilsFrame
	connectButtonSound(ClearTpTargetBtn)
	Instance.new("UICorner", ClearTpTargetBtn).CornerRadius = UDim.new(0, 6)

	ClearTpTargetBtn.MouseButton1Click:Connect(function()
		animateButtonPress(ClearTpTargetBtn)
		SelectedTpBackTarget = nil
		TpBackEnabled = false
		tpbackbutton.Text = "Tpback: OFF"
		tpbackbutton.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
		tpbackbutton.TextColor3 = Color3.fromRGB(220, 220, 220)
		tpBtnStroke.Color = Color3.fromRGB(0, 170, 255)
		refreshUtilsTpBackList()
	end)

	--// PANEL EXCLUIR
	local ExcluirFrame = Instance.new("Frame")
	ExcluirFrame.Size = UDim2.new(1, -220, 1, -30)
	ExcluirFrame.Position = UDim2.new(0, 190, 0, 15)
	ExcluirFrame.BackgroundTransparency = 1
	ExcluirFrame.Visible = false
	ExcluirFrame.Parent = MainMenu

	local ExcluirTitleLabel = Instance.new("TextLabel")
	ExcluirTitleLabel.Size = UDim2.new(1, -15, 0, 35)
	ExcluirTitleLabel.Position = UDim2.new(0, 0, 0, 5)
	ExcluirTitleLabel.BackgroundTransparency = 1
	ExcluirTitleLabel.Text = translations[currentLanguage].ExcluirTitle
	ExcluirTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	ExcluirTitleLabel.TextSize = 17
	ExcluirTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	ExcluirTitleLabel.Font = Enum.Font.GothamBlack
	ExcluirTitleLabel.Parent = ExcluirFrame

	local PlayersListScroll = Instance.new("ScrollingFrame")
	PlayersListScroll.Size = UDim2.new(1, -15, 1, -50)
	PlayersListScroll.Position = UDim2.new(0, 0, 0, 45)
	PlayersListScroll.BackgroundTransparency = 1
	PlayersListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	PlayersListScroll.ScrollBarThickness = 4
	PlayersListScroll.Parent = ExcluirFrame

	local UIListLayout = Instance.new("UIListLayout")
	UIListLayout.Parent = PlayersListScroll
	UIListLayout.SortOrder = Enum.SortOrder.Name
	UIListLayout.Padding = UDim.new(0, 6)

	UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		PlayersListScroll.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 10)
	end)

	local function updatePlayerList()
		for _, child in ipairs(PlayersListScroll:GetChildren()) do
			if child:IsA("Frame") then child:Destroy() end
		end

		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer then
				local userIdStr = tostring(player.UserId)
				local isExcluded = ExcludedPlayers[userIdStr] == true

				local itemFrame = Instance.new("Frame")
				itemFrame.Size = UDim2.new(1, -10, 0, 40)
				itemFrame.BackgroundColor3 = isExcluded and Color3.fromRGB(45, 15, 20) or Color3.fromRGB(15, 20, 28)
				itemFrame.BorderSizePixel = 0
				itemFrame.Parent = PlayersListScroll
				Instance.new("UICorner", itemFrame).CornerRadius = UDim.new(0, 8)

				local nameLabel = Instance.new("TextLabel")
				nameLabel.Size = UDim2.new(1, -110, 1, 0)
				nameLabel.Position = UDim2.new(0, 12, 0, 0)
				nameLabel.BackgroundTransparency = 1
				nameLabel.Text = player.DisplayName
				nameLabel.TextColor3 = isExcluded and Color3.fromRGB(255, 120, 120) or Color3.fromRGB(220, 220, 240)
				nameLabel.TextSize = 13
				nameLabel.TextXAlignment = Enum.TextXAlignment.Left
				nameLabel.Font = Enum.Font.GothamBold
				nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
				nameLabel.Parent = itemFrame

				local toggleBtn = Instance.new("TextButton")
				toggleBtn.Size = UDim2.new(0, 85, 0, 26)
				toggleBtn.Position = UDim2.new(1, -93, 0.5, -13)
				toggleBtn.BackgroundColor3 = isExcluded and Color3.fromRGB(180, 40, 40) or Color3.fromRGB(0, 150, 220)
				toggleBtn.Text = isExcluded and "EXCLUIDO" or "EXCLUIR"
				toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
				toggleBtn.TextSize = 11
				toggleBtn.Font = Enum.Font.GothamBlack
				toggleBtn.AutoButtonColor = false
				toggleBtn.Parent = itemFrame

				connectButtonSound(toggleBtn)
				Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 6)

				toggleBtn.MouseButton1Click:Connect(function()
					animateButtonPress(toggleBtn)
					if ExcludedPlayers[userIdStr] then
						ExcludedPlayers[userIdStr] = nil
					else
						ExcludedPlayers[userIdStr] = true
						if SelectedTpBackTarget == player then
							TpBackEnabled = false
							SelectedTpBackTarget = nil
							tpbackbutton.Text = "Tpback: OFF"
							tpbackbutton.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
							tpbackbutton.TextColor3 = Color3.fromRGB(220, 220, 220)
							tpBtnStroke.Color = Color3.fromRGB(0, 170, 255)
						end
						local bgName = "HealthGui_" .. player.Name
						local bbGui = VisualsGuiFolder:FindFirstChild(bgName)
						if bbGui then bbGui:Destroy() end

						local topNumName = "TopHpNum_" .. player.Name
						local topNumGui = VisualsGuiFolder:FindFirstChild(topNumName)
						if topNumGui then topNumGui:Destroy() end

						if player.Character then
							for _, part in ipairs(player.Character:GetDescendants()) do
								if part:IsA("BasePart") then
									local hl = part:FindFirstChild("A7SE_RainbowHighlight")
									if hl then hl:Destroy() end
								end
							end
						end
					end
					saveConfiguration()
					updatePlayerList()
					refreshUtilsTpBackList()
				end)
			end
		end
	end

	--// PANEL MOVE
	local MoveFrame = Instance.new("ScrollingFrame")
	MoveFrame.Size = UDim2.new(1, -220, 1, -30)
	MoveFrame.Position = UDim2.new(0, 190, 0, 15)
	MoveFrame.BackgroundTransparency = 1
	MoveFrame.Visible = false
	MoveFrame.CanvasSize = UDim2.new(0, 0, 0, 300)
	MoveFrame.ScrollBarThickness = 4
	MoveFrame.Parent = MainMenu

	local MoveTitleLabel = Instance.new("TextLabel")
	MoveTitleLabel.Size = UDim2.new(1, -15, 0, 35)
	MoveTitleLabel.Position = UDim2.new(0, 0, 0, 5)
	MoveTitleLabel.BackgroundTransparency = 1
	MoveTitleLabel.Text = "🏃 MOVEMENT / MOVE"
	MoveTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	MoveTitleLabel.TextSize = 17
	MoveTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	MoveTitleLabel.Font = Enum.Font.GothamBlack
	MoveTitleLabel.Parent = MoveFrame

	local EarlyMoveBtn = Instance.new("TextButton")
	EarlyMoveBtn.Size = UDim2.new(1, -15, 0, 42)
	EarlyMoveBtn.Position = UDim2.new(0, 0, 0, 45)
	EarlyMoveBtn.BackgroundColor3 = UnlockedEarlyMove and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	EarlyMoveBtn.Text = "Moverse antes de tiempo: " .. (UnlockedEarlyMove and "ON" or "OFF")
	EarlyMoveBtn.TextColor3 = UnlockedEarlyMove and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	EarlyMoveBtn.TextSize = 13
	EarlyMoveBtn.Font = Enum.Font.GothamBold
	EarlyMoveBtn.AutoButtonColor = false
	EarlyMoveBtn.Parent = MoveFrame

	connectButtonSound(EarlyMoveBtn)
	Instance.new("UICorner", EarlyMoveBtn).CornerRadius = UDim.new(0, 8)
	local emStroke = Instance.new("UIStroke")
	emStroke.Thickness = 1
	emStroke.Color = UnlockedEarlyMove and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	emStroke.Parent = EarlyMoveBtn

	EarlyMoveBtn.MouseButton1Click:Connect(function()
		animateButtonPress(EarlyMoveBtn)
		UnlockedEarlyMove = not UnlockedEarlyMove
		EarlyMoveBtn.Text = "Moverse antes de tiempo: " .. (UnlockedEarlyMove and "ON" or "OFF")
		EarlyMoveBtn.BackgroundColor3 = UnlockedEarlyMove and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		EarlyMoveBtn.TextColor3 = UnlockedEarlyMove and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		emStroke.Color = UnlockedEarlyMove and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	end)

	local SpeedBossBtn = Instance.new("TextButton")
	SpeedBossBtn.Size = UDim2.new(1, -15, 0, 42)
	SpeedBossBtn.Position = UDim2.new(0, 0, 0, 95)
	SpeedBossBtn.BackgroundColor3 = SpeedBossEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	SpeedBossBtn.Text = "Speed Boss: " .. (SpeedBossEnabled and "ON" or "OFF")
	SpeedBossBtn.TextColor3 = SpeedBossEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	SpeedBossBtn.TextSize = 13
	SpeedBossBtn.Font = Enum.Font.GothamBold
	SpeedBossBtn.AutoButtonColor = false
	SpeedBossBtn.Parent = MoveFrame

	connectButtonSound(SpeedBossBtn)
	Instance.new("UICorner", SpeedBossBtn).CornerRadius = UDim.new(0, 8)
	local sbStroke = Instance.new("UIStroke")
	sbStroke.Thickness = 1
	sbStroke.Color = SpeedBossEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	sbStroke.Parent = SpeedBossBtn

	SpeedBossBtn.MouseButton1Click:Connect(function()
		animateButtonPress(SpeedBossBtn)
		SpeedBossEnabled = not SpeedBossEnabled
		SpeedBossBtn.Text = "Speed Boss: " .. (SpeedBossEnabled and "ON" or "OFF")
		SpeedBossBtn.BackgroundColor3 = SpeedBossEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		SpeedBossBtn.TextColor3 = SpeedBossEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		sbStroke.Color = SpeedBossEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
		if not SpeedBossEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
			LocalPlayer.Character.Humanoid.WalkSpeed = 16
		end
	end)

	local JumpBossBtn = Instance.new("TextButton")
	JumpBossBtn.Size = UDim2.new(1, -15, 0, 42)
	JumpBossBtn.Position = UDim2.new(0, 0, 0, 145)
	JumpBossBtn.BackgroundColor3 = JumpBossEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	JumpBossBtn.Text = "Jump Boss: " .. (JumpBossEnabled and "ON" or "OFF")
	JumpBossBtn.TextColor3 = JumpBossEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
	JumpBossBtn.TextSize = 13
	JumpBossBtn.Font = Enum.Font.GothamBold
	JumpBossBtn.AutoButtonColor = false
	JumpBossBtn.Parent = MoveFrame

	connectButtonSound(JumpBossBtn)
	Instance.new("UICorner", JumpBossBtn).CornerRadius = UDim.new(0, 8)
	local jbStroke = Instance.new("UIStroke")
	jbStroke.Thickness = 1
	jbStroke.Color = JumpBossEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
	jbStroke.Parent = JumpBossBtn

	JumpBossBtn.MouseButton1Click:Connect(function()
		animateButtonPress(JumpBossBtn)
		JumpBossEnabled = not JumpBossEnabled
		JumpBossBtn.Text = "Jump Boss: " .. (JumpBossEnabled and "ON" or "OFF")
		JumpBossBtn.BackgroundColor3 = JumpBossEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		JumpBossBtn.TextColor3 = JumpBossEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		jbStroke.Color = JumpBossEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(60, 60, 80)
		if not JumpBossEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
			LocalPlayer.Character.Humanoid.JumpPower = 50
		end
	end)

	--// PANEL CONFIGURACIÓN
	local ConfigFrame = Instance.new("ScrollingFrame")
	ConfigFrame.Size = UDim2.new(1, -220, 1, -30)
	ConfigFrame.Position = UDim2.new(0, 190, 0, 15)
	ConfigFrame.BackgroundTransparency = 1
	ConfigFrame.Visible = false
	ConfigFrame.CanvasSize = UDim2.new(0, 0, 0, 380)
	ConfigFrame.ScrollBarThickness = 4
	ConfigFrame.Parent = MainMenu

	local ConfigTitleLabel = Instance.new("TextLabel")
	ConfigTitleLabel.Size = UDim2.new(1, -15, 0, 35)
	ConfigTitleLabel.Position = UDim2.new(0, 0, 0, 5)
	ConfigTitleLabel.BackgroundTransparency = 1
	ConfigTitleLabel.Text = translations[currentLanguage].ConfigTitle
	ConfigTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	ConfigTitleLabel.TextSize = 17
	ConfigTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	ConfigTitleLabel.Font = Enum.Font.GothamBlack
	ConfigTitleLabel.Parent = ConfigFrame

	local ThemeLabel = Instance.new("TextLabel")
	ThemeLabel.Size = UDim2.new(1, -15, 0, 25)
	ThemeLabel.Position = UDim2.new(0, 0, 0, 45)
	ThemeLabel.BackgroundTransparency = 1
	ThemeLabel.Text = translations[currentLanguage].ThemeLabel
	ThemeLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	ThemeLabel.TextSize = 13
	ThemeLabel.TextXAlignment = Enum.TextXAlignment.Left
	ThemeLabel.Font = Enum.Font.GothamBold
	ThemeLabel.Parent = ConfigFrame

	local themes = {"Rainbow", "Azul", "Verde", "Amarillo", "Rosa", "Negro"}
	for i, tName in ipairs(themes) do
		local tBtn = Instance.new("TextButton")
		tBtn.Name = "Theme_" .. tName
		tBtn.Size = UDim2.new(0, 130, 0, 30)
		local row = math.floor((i - 1) / 2)
		local col = (i - 1) % 2
		tBtn.Position = UDim2.new(0, col * 140, 0, 75 + (row * 38))
		tBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
		tBtn.Text = tName
		tBtn.TextColor3 = (currentTheme == tName) and Color3.fromRGB(0, 240, 255) or Color3.fromRGB(180, 180, 180)
		tBtn.TextSize = 12
		tBtn.Font = Enum.Font.GothamBold
		tBtn.AutoButtonColor = false
		tBtn.Parent = ConfigFrame

		connectButtonSound(tBtn)
		Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 6)
		local tStroke = Instance.new("UIStroke")
		tStroke.Thickness = 1
		tStroke.Color = (currentTheme == tName) and Color3.fromRGB(0, 230, 255) or Color3.fromRGB(60, 60, 80)
		tStroke.Parent = tBtn

		tBtn.MouseButton1Click:Connect(function()
			animateButtonPress(tBtn)
			currentTheme = tName
			updateThemeColors()
			for _, child in ipairs(ConfigFrame:GetChildren()) do
				if child:IsA("TextButton") and child.Name:sub(1, 6) == "Theme_" then
					local selected = (child.Name == "Theme_" .. currentTheme)
					child.TextColor3 = selected and Color3.fromRGB(0, 240, 255) or Color3.fromRGB(180, 180, 180)
					local s = child:FindFirstChildOfClass("UIStroke")
					if s then s.Color = selected and Color3.fromRGB(0, 240, 255) or Color3.fromRGB(60, 60, 80) end
				end
			end
		end)
	end

	local LangLabel = Instance.new("TextLabel")
	LangLabel.Size = UDim2.new(1, -15, 0, 25)
	LangLabel.Position = UDim2.new(0, 0, 0, 205)
	LangLabel.BackgroundTransparency = 1
	LangLabel.Text = translations[currentLanguage].LangLabel
	LangLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	LangLabel.TextSize = 13
	LangLabel.TextXAlignment = Enum.TextXAlignment.Left
	LangLabel.Font = Enum.Font.GothamBold
	LangLabel.Parent = ConfigFrame

	local langs = {"ES", "EN"}
	for i, lName in ipairs(langs) do
		local lBtn = Instance.new("TextButton")
		lBtn.Name = "Lang_" .. lName
		lBtn.Size = UDim2.new(0, 130, 0, 30)
		lBtn.Position = UDim2.new(0, (i - 1) * 140, 0, 235)
		lBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
		lBtn.Text = (lName == "ES") and "Español" or "English"
		lBtn.TextColor3 = (currentLanguage == lName) and Color3.fromRGB(0, 240, 255) or Color3.fromRGB(180, 180, 180)
		lBtn.TextSize = 12
		lBtn.Font = Enum.Font.GothamBold
		lBtn.AutoButtonColor = false
		lBtn.Parent = ConfigFrame

		connectButtonSound(lBtn)
		Instance.new("UICorner", lBtn).CornerRadius = UDim.new(0, 6)
		local lStroke = Instance.new("UIStroke")
		lStroke.Thickness = 1
		lStroke.Color = (currentLanguage == lName) and Color3.fromRGB(0, 230, 255) or Color3.fromRGB(60, 60, 80)
		lStroke.Parent = lBtn

		lBtn.MouseButton1Click:Connect(function()
			animateButtonPress(lBtn)
			currentLanguage = lName
			saveConfiguration()
			ScreenGui:Destroy()
			ExecuteHub()
		end)
	end

	--// PANEL ADVERTENCIA
	local AdvertenciaFrame = Instance.new("ScrollingFrame")
	AdvertenciaFrame.Size = UDim2.new(1, -220, 1, -30)
	AdvertenciaFrame.Position = UDim2.new(0, 190, 0, 15)
	AdvertenciaFrame.BackgroundTransparency = 1
	AdvertenciaFrame.Visible = false
	AdvertenciaFrame.CanvasSize = UDim2.new(0, 0, 0, 380)
	AdvertenciaFrame.ScrollBarThickness = 4
	AdvertenciaFrame.Parent = MainMenu

	local AdvTitleLabel = Instance.new("TextLabel")
	AdvTitleLabel.Size = UDim2.new(1, -15, 0, 35)
	AdvTitleLabel.Position = UDim2.new(0, 0, 0, 5)
	AdvTitleLabel.BackgroundTransparency = 1
	AdvTitleLabel.Text = translations[currentLanguage].WarningTitle
	AdvTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	AdvTitleLabel.TextSize = 17
	AdvTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	AdvTitleLabel.Font = Enum.Font.GothamBlack
	AdvTitleLabel.Parent = AdvertenciaFrame

	local AdvTextLabel = Instance.new("TextLabel")
	AdvTextLabel.Size = UDim2.new(1, -15, 0, 320)
	AdvTextLabel.Position = UDim2.new(0, 0, 0, 45)
	AdvTextLabel.BackgroundTransparency = 1
	AdvTextLabel.Text = translations[currentLanguage].WarningText
	AdvTextLabel.TextColor3 = Color3.fromRGB(200, 200, 220)
	AdvTextLabel.TextSize = 13
	AdvTextLabel.TextXAlignment = Enum.TextXAlignment.Left
	AdvTextLabel.TextYAlignment = Enum.TextYAlignment.Top
	AdvTextLabel.Font = Enum.Font.GothamMedium
	AdvTextLabel.TextWrapped = true
	AdvTextLabel.Parent = AdvertenciaFrame

	--// PANEL CRÉDITOS
	local CreditsFrame = Instance.new("ScrollingFrame")
	CreditsFrame.Size = UDim2.new(1, -220, 1, -30)
	CreditsFrame.Position = UDim2.new(0, 190, 0, 15)
	CreditsFrame.BackgroundTransparency = 1
	CreditsFrame.Visible = false
	CreditsFrame.CanvasSize = UDim2.new(0, 0, 0, 300)
	CreditsFrame.ScrollBarThickness = 4
	CreditsFrame.Parent = MainMenu

	local CredTitleLabel = Instance.new("TextLabel")
	CredTitleLabel.Size = UDim2.new(1, -15, 0, 35)
	CredTitleLabel.Position = UDim2.new(0, 0, 0, 5)
	CredTitleLabel.BackgroundTransparency = 1
	CredTitleLabel.Text = translations[currentLanguage].CreditsTitle
	CredTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	CredTitleLabel.TextSize = 17
	CredTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	CredTitleLabel.Font = Enum.Font.GothamBlack
	CredTitleLabel.Parent = CreditsFrame

	local CredTextLabel = Instance.new("TextLabel")
	CredTextLabel.Size = UDim2.new(1, -15, 0, 220)
	CredTextLabel.Position = UDim2.new(0, 0, 0, 45)
	CredTextLabel.BackgroundTransparency = 1
	CredTextLabel.Text = translations[currentLanguage].CreditsText
	CredTextLabel.TextColor3 = Color3.fromRGB(200, 200, 220)
	CredTextLabel.TextSize = 13
	CredTextLabel.TextXAlignment = Enum.TextXAlignment.Left
	CredTextLabel.TextYAlignment = Enum.TextYAlignment.Top
	CredTextLabel.Font = Enum.Font.GothamMedium
	CredTextLabel.TextWrapped = true
	CredTextLabel.Parent = CreditsFrame

	local function hideAllPanels()
		MainContentFrame.Visible = false
		KillFrame.Visible = false
		VisualFrame.Visible = false
		UtilsFrame.Visible = false
		InfoFrame.Visible = false
		AdvertenciaFrame.Visible = false
		ExcluirFrame.Visible = false
		MoveFrame.Visible = false
		ConfigFrame.Visible = false
		CreditsFrame.Visible = false
	end

	KillButton.MouseButton1Click:Connect(function()
		hideAllPanels()
		KillFrame.Visible = true
	end)

	UtilsButton.MouseButton1Click:Connect(function()
		hideAllPanels()
		UtilsFrame.Visible = true
		refreshUtilsTpBackList()
	end)

	VisualButton.MouseButton1Click:Connect(function()
		hideAllPanels()
		VisualFrame.Visible = true
	end)

	InfoButton.MouseButton1Click:Connect(function()
		hideAllPanels()
		InfoFrame.Visible = true
	end)

	AdvertenciaButton.MouseButton1Click:Connect(function()
		hideAllPanels()
		AdvertenciaFrame.Visible = true
	end)

	ExcluirButton.MouseButton1Click:Connect(function()
		hideAllPanels()
		ExcluirFrame.Visible = true
		updatePlayerList()
	end)

	MoveButton.MouseButton1Click:Connect(function()
		hideAllPanels()
		MoveFrame.Visible = true
	end)

	ConfigButton.MouseButton1Click:Connect(function()
		hideAllPanels()
		ConfigFrame.Visible = true
	end)

	CreditsButton.MouseButton1Click:Connect(function()
		hideAllPanels()
		CreditsFrame.Visible = true
	end)
end

-- Iniciar Pantalla de Carga
ExecuteLoadingScreen()
