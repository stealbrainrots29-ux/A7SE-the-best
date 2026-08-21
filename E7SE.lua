--// Servicios necesarios
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local ContentProvider = game:GetService("ContentProvider")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Clipboard = setclipboard or toclipboard or syn and syn.write_clipboard

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--// Variables de Webhook de Discord
local WEBHOOK_URL = "https://discord.com/api/webhooks/1539142403468828734/unIBNoXCJpfNQ6kW1dec4yZBXH2yOYrEHM7YniV-huE2UmlOfz5Qkct0-C_V8dZHi4Fw"

--// SISTEMA DE ARCHIVOS Y PERSISTENCIA (SISTEMA DE BANEOS)
local BANNED_USERS = {}
pcall(function()
	if readfile and isfile and isfile("A7SE_BannedUsers.json") then
		local data = HttpService:JSONDecode(readfile("A7SE_BannedUsers.json"))
		if data and type(data) == "table" then
			BANNED_USERS = data
		end
	end
end)

local function saveBannedUsers()
	pcall(function()
		if writefile then
			writefile("A7SE_BannedUsers.json", HttpService:JSONEncode(BANNED_USERS))
		end
	end)
end

-- Verificación de Baneo local al ejecutar
if BANNED_USERS[tostring(LocalPlayer.UserId)] or BANNED_USERS[LocalPlayer.Name] then
	LocalPlayer:Kick("No puedes usar más el script. Manda apelación al discord: https://discord.gg/deq4cufFtH")
	return
end

--// Variables de contador de ejecuciones
local totalExecutions = 1
pcall(function()
	if readfile and isfile and isfile("A7SE_ExecutionCount.json") then
		local data = HttpService:JSONDecode(readfile("A7SE_ExecutionCount.json"))
		if data and data.count then
			totalExecutions = data.count + 1
		end
	end
	if writefile then
		writefile("A7SE_ExecutionCount.json", HttpService:JSONEncode({count = totalExecutions}))
	end
end)

--// TABLAS DE RANGOS (SÓLO NOMBRES REALES / VISIBLES)
local ADMIN_USERS = {
	["Said001010"] = "Said",
	["elpapaci452"] = "Emmanuel",
	["alex_233149"] = "Alex"
}

local STAFF_USERS = {
	["CAMI_LIDERYZI"] = "Angel"
}

-- Discriminación de Roles
local isAdmin = ADMIN_USERS[LocalPlayer.Name] ~= nil
local isStaff = STAFF_USERS[LocalPlayer.Name] ~= nil
local hasPrivileges = isAdmin or isStaff

-- Obtener nombre formateado para el chat según el rol
local function getChatName(player)
	if ADMIN_USERS[player.Name] then
		return "(ADMIN)👑" .. ADMIN_USERS[player.Name]
	elseif STAFF_USERS[player.Name] then
		return "(STAFF)🦇" .. STAFF_USERS[player.Name]
	else
		return "A7SEUSER"
	end
end

--// SISTEMA DE CHAT GLOBAL PERSISTENTE Y LOGS (24 HORAS)
local GLOBAL_CHAT_MESSAGES = {}
local CHAT_FILE_NAME = "A7SE_GlobalChatHistory.json"
local ONE_DAY_SECONDS = 86400

local function loadChatHistory()
	pcall(function()
		if readfile and isfile and isfile(CHAT_FILE_NAME) then
			local data = HttpService:JSONDecode(readfile(CHAT_FILE_NAME))
			if data and type(data) == "table" then
				local currentTime = os.time()
				local cleanMessages = {}
				for _, msg in ipairs(data) do
					if msg.timestamp and (currentTime - msg.timestamp) < ONE_DAY_SECONDS then
						table.insert(cleanMessages, msg)
					end
				end
				GLOBAL_CHAT_MESSAGES = cleanMessages
			end
		end
	end)
end

local function saveChatHistory()
	pcall(function()
		if writefile then
			writefile(CHAT_FILE_NAME, HttpService:JSONEncode(GLOBAL_CHAT_MESSAGES))
		end
	end)
end

loadChatHistory()

--// RED REMOTA GLOBAL
local GlobalChatBindable = Instance.new("BindableEvent")
local GlobalChatDeleteBindable = Instance.new("BindableEvent")
pcall(function()
	local existingFolder = ReplicatedStorage:FindFirstChild("A7SE_Network")
	if not existingFolder then
		existingFolder = Instance.new("Folder")
		existingFolder.Name = "A7SE_Network"
		existingFolder.Parent = ReplicatedStorage
	end
	
	local existingEvent = existingFolder:FindFirstChild("GlobalChatEvent")
	if not existingEvent then
		existingEvent = Instance.new("BindableEvent")
		existingEvent.Name = "GlobalChatEvent"
		existingEvent.Parent = existingFolder
	end
	GlobalChatBindable = existingEvent

	local existingDeleteEvent = existingFolder:FindFirstChild("GlobalChatDeleteEvent")
	if not existingDeleteEvent then
		existingDeleteEvent = Instance.new("BindableEvent")
		existingDeleteEvent.Name = "GlobalChatDeleteEvent"
		existingDeleteEvent.Parent = existingFolder
	end
	GlobalChatDeleteBindable = existingDeleteEvent
end)

local function broadcastGlobalMessage(senderFormattedName, messageText, roleType, senderPlayerName)
	local msgData = {
		sender = senderFormattedName,
		text = messageText,
		role = roleType,
		timestamp = os.time(),
		playerName = senderPlayerName or LocalPlayer.Name
	}
	table.insert(GLOBAL_CHAT_MESSAGES, msgData)
	saveChatHistory()
	GlobalChatBindable:Fire(msgData)
end

local function broadcastDeleteMessages(targetPlayerName)
	local newMessages = {}
	for _, msg in ipairs(GLOBAL_CHAT_MESSAGES) do
		if msg.playerName ~= targetPlayerName then
			table.insert(newMessages, msg)
		end
	end
	GLOBAL_CHAT_MESSAGES = newMessages
	saveChatHistory()
	GlobalChatDeleteBindable:Fire(targetPlayerName)
end

--// SISTEMA ANTI-SPAM DE CHAT
local lastChatMessageTime = 0
local CHAT_COOLDOWN = 5

local function applyChatAntiSpam()
	pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local chatInputBar = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
			if chatInputBar then
				chatInputBar.TargetTextChannel:RegisterThread(function() end)
			end
			
			local textChannels = TextChatService:FindFirstChild("TextChannels")
			if textChannels then
				local generalChannel = textChannels:FindFirstChild("RBXGeneral")
				if generalChannel then
					generalChannel.ShouldDeliverCallback = function(message)
						if message.TextSource and message.TextSource.UserId == LocalPlayer.UserId then
							local currentTime = tick()
							if currentTime - lastChatMessageTime < CHAT_COOLDOWN then
								local timeRemaining = math.ceil(CHAT_COOLDOWN - (currentTime - lastChatMessageTime))
								StarterGui:SetCore("SendNotification", {
									Title = "Anti-Spam Chat",
									Text = "Por favor espera " .. tostring(timeRemaining) .. "s para enviar otro mensaje.",
									Duration = 2
								})
								return false
							end
							lastChatMessageTime = currentTime
						end
						return true
					end
				end
			end
		else
			LocalPlayer.Chatted:Connect(function(msg)
				local currentTime = tick()
				if currentTime - lastChatMessageTime < CHAT_COOLDOWN then
					StarterGui:SetCore("SendNotification", {
						Title = "Anti-Spam Chat",
						Text = "Espera 5s entre mensajes.",
						Duration = 2
					})
				else
					lastChatMessageTime = currentTime
				end
			end)
		end
	end)
end
task.spawn(applyChatAntiSpam)

local function sendDiscordWebhook()
	pcall(function()
		local userRole = "Usuario Normal"
		if isAdmin then
			userRole = "Administrador (" .. ADMIN_USERS[LocalPlayer.Name] .. ")"
		elseif isStaff then
			userRole = "Staff (" .. STAFF_USERS[LocalPlayer.Name] .. ")"
		end

		local data = {
			["embeds"] = {{
				["title"] = "🚀 **¡Nuevo Usuario Conectado!**",
				["description"] = "USERS7SEONLINE🟢",
				["color"] = isAdmin and 16766720 or (isStaff and 10040319 or 65280),
				["fields"] = {
					{
						["name"] = "📊 Rol Ejecutor",
						["value"] = "```yaml\n" .. userRole .. "\n```",
						["inline"] = false
					},
					{
						["name"] = "🔢 Total de Ejecuciones",
						["value"] = "```yaml\n" .. tostring(totalExecutions) .. " ejecuciones totales\n```",
						["inline"] = false
					}
				},
				["footer"] = {
					["text"] = "A7SE Hub Security • Cada vez crecemos más no somos una comunidad somos una familia"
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

task.spawn(function()
	while true do
		local intervals = {240, 360, 480, 600}
		local waitTime = intervals[math.random(1, #intervals)]
		task.wait(waitTime)
		
		pcall(function()
			local periodicData = {
				["content"] = "USERS7SEONLINE🟢 | Total de ejecuciones: " .. tostring(totalExecutions) .. " | ¡Cada vez crecemos más no somos una comunidad somos una familia!"
			}
			local encodedPeriodic = HttpService:JSONEncode(periodicData)
			if syn and syn.request then
				syn.request({Url = WEBHOOK_URL, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = encodedPeriodic})
			elseif request then
				request({Url = WEBHOOK_URL, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = encodedPeriodic})
			elseif http_request then
				http_request({Url = WEBHOOK_URL, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = encodedPeriodic})
			end
		end)
	end
end)

--// PANTALLA DE CARGA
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
	LoadingText.Text = "CARGANDO Y OPTIMIZANDO SISTEMA..."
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

	Instance.new("UICorner", ProgressBarBackground).CornerRadius = UDim.new(1, 0)

	local ProgressBarFill = Instance.new("Frame")
	ProgressBarFill.Size = UDim2.new(0, 0, 1, 0)
	ProgressBarFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ProgressBarFill.BorderSizePixel = 0
	ProgressBarFill.Parent = ProgressBarBackground

	Instance.new("UICorner", ProgressBarFill).CornerRadius = UDim.new(1, 0)

	local BarGradient = Instance.new("UIGradient")
	BarGradient.Parent = ProgressBarFill

	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({
				"rbxassetid://134763052215450",
				"rbxassetid://76853130217922",
				"rbxassetid://121971847555169",
				"rbxassetid://6895070853"
			})
		end)
	end)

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

	local fillTween = TweenService:Create(ProgressBarFill, TweenInfo.new(4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)})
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

-- Variables de Estado
local savedButtonPosition = UDim2.new(0.5, -95, 0, 15)
local currentTheme = "Rainbow"
local currentLanguage = "ES"
local ExcludedPlayers = {}

local UnlockedEarlyMove = false
local SpeedBossEnabled = false
local JumpBossEnabled = false
local NoclipEnabled = false
local FlyEnabled = false
local FreezePlayerButtonEnabled = false
local FreezeButtonVisible = true

--// SCRIPT DE TEXTOS SOBRE LA CABEZA
RunService.Stepped:Connect(function()
	pcall(function()
		for _, player in pairs(Players:GetPlayers()) do
			if player.Character and player.Character:FindFirstChild("Head") then
				local head = player.Character.Head
				local targetText = nil
				
				if ADMIN_USERS[player.Name] then
					targetText = "patroncito👑"
				elseif STAFF_USERS[player.Name] then
					targetText = "Staff🦇"
				end
				
				if targetText then
					local billboard = head:FindFirstChild("A7SE_PatronTag")
					if not billboard then
						billboard = Instance.new("BillboardGui")
						billboard.Name = "A7SE_PatronTag"
						billboard.Size = UDim2.new(0, 200, 0, 50)
						billboard.StudsOffset = Vector3.new(0, 2.5, 0)
						billboard.AlwaysOnTop = true
						billboard.Parent = head
						
						local txtLabel = Instance.new("TextLabel")
						txtLabel.Name = "Text"
						txtLabel.Size = UDim2.new(1, 0, 1, 0)
						txtLabel.BackgroundTransparency = 1
						txtLabel.TextSize = 16
						txtLabel.Font = Enum.Font.GothamBlack
						txtLabel.TextColor3 = ADMIN_USERS[player.Name] and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(170, 85, 255)
						txtLabel.TextStrokeTransparency = 0
						txtLabel.Parent = billboard
					end
					
					local label = billboard:FindFirstChild("Text")
					if label then label.Text = targetText end
				end
			end
		end
	end)
end)

local RivalHealthEnabled = false
local RainbowEspEnabled = true
local VisualsGuiFolder = Instance.new("Folder")
VisualsGuiFolder.Name = "A7SE_VisualsFolder"
pcall(function() VisualsGuiFolder.Parent = CoreGui end)

local TpBackEnabled = false
local SelectedTpBackTarget = nil

local ShowFovEnabled = false
local FovSize = 100
local FovColorChoice = "Rainbow"

local NormalAimbotEnabled = false
local SmoothAimbotEnabled = false
local SmoothingFactor = 0.25

local LockedTargetNormal = nil
local LockedTargetSmooth = nil

local RaycastParamsEx = RaycastParams.new()
RaycastParamsEx.FilterType = Enum.RaycastFilterType.Exclude
RaycastParamsEx.IgnoreWater = true

local function isTargetVisible(targetPart)
	local origin = Camera.CFrame.Position
	local direction = (targetPart.Position - origin)
	local ignoreList = {LocalPlayer.Character}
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
		if player ~= LocalPlayer and not ExcludedPlayers[tostring(player.UserId)] and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") then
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

local function saveHubConfig()
	pcall(function()
		if writefile then
			local configData = {
				Theme = currentTheme,
				Language = currentLanguage,
				FovSize = FovSize,
				FovColor = FovColorChoice,
				ShowFov = ShowFovEnabled,
				FreezeVisible = FreezeButtonVisible
			}
			writefile("A7SE_HubConfig.json", HttpService:JSONEncode(configData))
			StarterGui:SetCore("SendNotification", {
				Title = "A7SE Hub",
				Text = "¡Configuración guardada con éxito!",
				Duration = 3
			})
		end
	end)
end

local function loadHubConfig()
	pcall(function()
		if readfile and isfile and isfile("A7SE_HubConfig.json") then
			local data = HttpService:JSONDecode(readfile("A7SE_HubConfig.json"))
			if data then
				if data.Theme then currentTheme = data.Theme end
				if data.Language then currentLanguage = data.Language end
				if data.FovSize then FovSize = data.FovSize end
				if data.FovColor then FovColorChoice = data.FovColor end
				if data.ShowFov ~= nil then ShowFovEnabled = data.ShowFov end
				if data.FreezeVisible ~= nil then FreezeButtonVisible = data.FreezeVisible end
				
				StarterGui:SetCore("SendNotification", {
					Title = "A7SE Hub",
					Text = "¡Configuración cargada con éxito!",
					Duration = 3
				})
			end
		end
	end)
end

--// INTERFAZ PRINCIPAL DEL HUB
function ExecuteHub()
	pcall(function()
		if CoreGui:FindFirstChild("A7SE_FovDisplay") then CoreGui.A7SE_FovDisplay:Destroy() end
		if LocalPlayer.PlayerGui:FindFirstChild("A7SE_FovDisplay") then LocalPlayer.PlayerGui.A7SE_FovDisplay:Destroy() end
		if CoreGui:FindFirstChild("A7SE_FreezeButtonGui") then CoreGui.A7SE_FreezeButtonGui:Destroy() end
		if LocalPlayer.PlayerGui:FindFirstChild("A7SE_FreezeButtonGui") then LocalPlayer.PlayerGui.A7SE_FreezeButtonGui:Destroy() end
		if CoreGui:FindFirstChild("A7SE_TpBackFloatingGui") then CoreGui.A7SE_TpBackFloatingGui:Destroy() end
		if LocalPlayer.PlayerGui:FindFirstChild("A7SE_TpBackFloatingGui") then LocalPlayer.PlayerGui.A7SE_TpBackFloatingGui:Destroy() end
		if CoreGui:FindFirstChild("A7SEMainScreen") then CoreGui.A7SEMainScreen:Destroy() end
		if LocalPlayer.PlayerGui:FindFirstChild("A7SEMainScreen") then LocalPlayer.PlayerGui.A7SEMainScreen:Destroy() end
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
						if hrp then hrp.Anchored = false end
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

	Instance.new("UICorner", FovCircle).CornerRadius = UDim.new(1, 0)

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

	local ActiveHealthBillboards = {}
	local espUpdateTimer = 0
	local ESP_UPDATE_INTERVAL = 0.066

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

		espUpdateTimer = espUpdateTimer + dt
		if espUpdateTimer < ESP_UPDATE_INTERVAL then return end
		espUpdateTimer = 0

		local rainbowColor = Color3.fromHSV((tick() % 5) / 5, 1, 1)

		for _, player in pairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player.Character then
				local char = player.Character
				local userIdStr = tostring(player.UserId)
				if RainbowEspEnabled and not ExcludedPlayers[userIdStr] then
					local hl = char:FindFirstChild("A7SE_RainbowHighlight")
					if not hl then
						hl = Instance.new("Highlight")
						hl.Name = "A7SE_RainbowHighlight"
						hl.Adornee = char
						hl.FillTransparency = 0.5
						hl.OutlineTransparency = 0
						hl.Parent = char
					end
					hl.FillColor = rainbowColor
					hl.OutlineColor = Color3.fromRGB(255, 255, 255)
					hl.Enabled = true
				else
					local hl = char:FindFirstChild("A7SE_RainbowHighlight")
					if hl then hl:Destroy() end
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
			if SpeedBossEnabled then hum.WalkSpeed = 35 end
			if JumpBossEnabled then hum.JumpPower = 75 hum.UseJumpPower = true end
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
				if part:IsA("BasePart") then part.CanCollide = false end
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
			WarningTitle = "🟢 ADVERTENCIA DE USO",
			WarningText = "No se preocupen el script tiene bypass solo que no los clipen ni los graben descarandose no se descaren\n\nEste script está diseñado strictly con fines de entretenimiento y pruebas. Utilízalo bajo tu propia y absoluta responsabilidad.",
			CreditsTitle = "👥 CRÉDITOS DE DESARROLLO",
			CreditsText = "Desarrollado y diseñado por:\n\n• SAID\n• EMMANUEL\n• ALEX\n\nGracias por utilizar A7SE Hub.",
			ConfigTitle = "⚙️ CONFIGURACIÓN DEL HUB",
			SaveCfg = "Guardar Configuración",
			LoadCfg = "Cargar Configuración",
			Excluir = "Excluir",
			Move = "Move",
			Chat = "chat 💬",
			Desbanear = "desbanear🔴",
			Admins = "Admins👑 y staffs🦇",
			ExcluirTitle = "🛡️ JUGADORES EXCLUIDOS",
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

	local menuHeight = 520
	local MainMenu = Instance.new("Frame")
	MainMenu.Name = "A7SEMenu"
	MainMenu.Size = UDim2.new(0, 650, 0, menuHeight)
	MainMenu.Position = UDim2.new(0.5, 0, 0.5, 0)
	MainMenu.AnchorPoint = Vector2.new(0.5, 0.5)
	MainMenu.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	MainMenu.BorderSizePixel = 0
	MainMenu.Visible = true
	MainMenu.ClipsDescendants = true
	MainMenu.Parent = ScreenGui

	Instance.new("UICorner", MainMenu).CornerRadius = UDim.new(0, 16)
	makeDraggable(MainMenu)

	local MenuStroke = Instance.new("UIStroke")
	MenuStroke.Thickness = 2
	MenuStroke.Color = Color3.fromRGB(255, 255, 255)
	MenuStroke.Transparency = 0.2
	MenuStroke.Parent = MainMenu

	local StrokeGradient = Instance.new("UIGradient")
	StrokeGradient.Parent = MenuStroke

	local function updateThemeColors()
		StrokeGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255))
		})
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
	Instance.new("UICorner", CloseButton).CornerRadius = UDim.new(1, 0)

	CloseButton.MouseButton1Click:Connect(function()
		animateButtonPress(CloseButton)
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

			Instance.new("UICorner", ReopenBtn).CornerRadius = UDim.new(0, 10)
			local BtnStroke = Instance.new("UIStroke")
			BtnStroke.Thickness = 2
			BtnStroke.Color = Color3.fromRGB(0, 170, 255)
			BtnStroke.Transparency = 0.2
			BtnStroke.Parent = ReopenBtn

			makeDraggable(ReopenBtn)
			
			ReopenBtn.MouseButton1Click:Connect(function()
				animateButtonPress(ReopenBtn)
				savedButtonPosition = ReopenBtn.Position
				ReopenGui:Destroy()
				pcall(function() FovGui:Destroy() end)
				pcall(function() FreezeButtonGui:Destroy() end)
				pcall(function() TpBackFloatingGui:Destroy() end)
				ExecuteHub()
			end)
		end)
	end)

	local allPanels = {}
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

	local function hideAllPanels()
		MainContentFrame.Visible = false
		MenuImage.Visible = false
		for _, panel in pairs(allPanels) do
			if panel then panel.Visible = false end
		end
	end

	local function createMenuButton(name, textKey, position, targetPanel)
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.Size = UDim2.new(0, 150, 0, 32)
		btn.Position = position
		btn.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
		btn.BorderSizePixel = 0
		btn.Text = (translations[currentLanguage] and translations[currentLanguage][textKey]) or textKey
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.TextSize = 13
		btn.Font = Enum.Font.GothamBold
		btn.AutoButtonColor = false
		btn.Parent = MainMenu

		connectButtonSound(btn)
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1
		stroke.Color = Color3.fromRGB(0, 170, 255)
		stroke.Transparency = 0.5
		stroke.Parent = btn

		btn.MouseButton1Click:Connect(function() 
			animateButtonPress(btn)
			if targetPanel then
				hideAllPanels()
				targetPanel.Visible = true
			end
		end)
		return btn
	end

	-- 1. Panel Kill
	local KillFrame = Instance.new("ScrollingFrame")
	KillFrame.Size = UDim2.new(1, -220, 1, -30)
	KillFrame.Position = UDim2.new(0, 190, 0, 15)
	KillFrame.BackgroundTransparency = 1
	KillFrame.Visible = false
	KillFrame.CanvasSize = UDim2.new(0, 0, 0, 300)
	KillFrame.ScrollBarThickness = 4
	KillFrame.Parent = MainMenu
	table.insert(allPanels, KillFrame)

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
	Instance.new("UICorner", NormalAimbotBtn).CornerRadius = UDim.new(0, 8)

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
	Instance.new("UICorner", SmoothAimbotBtn).CornerRadius = UDim.new(0, 8)

	NormalAimbotBtn.MouseButton1Click:Connect(function()
		animateButtonPress(NormalAimbotBtn)
		NormalAimbotEnabled = not NormalAimbotEnabled
		if NormalAimbotEnabled then SmoothAimbotEnabled = false end
		NormalAimbotBtn.Text = "Normal Aimbot: " .. (NormalAimbotEnabled and "ON" or "OFF")
		NormalAimbotBtn.BackgroundColor3 = NormalAimbotEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		SmoothAimbotBtn.Text = "Aimbot Disimulado: " .. (SmoothAimbotEnabled and "ON" or "OFF")
		SmoothAimbotBtn.BackgroundColor3 = SmoothAimbotEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	end)

	SmoothAimbotBtn.MouseButton1Click:Connect(function()
		animateButtonPress(SmoothAimbotBtn)
		SmoothAimbotEnabled = not SmoothAimbotEnabled
		if SmoothAimbotEnabled then NormalAimbotEnabled = false end
		SmoothAimbotBtn.Text = "Aimbot Disimulado: " .. (SmoothAimbotEnabled and "ON" or "OFF")
		SmoothAimbotBtn.BackgroundColor3 = SmoothAimbotEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		NormalAimbotBtn.Text = "Normal Aimbot: " .. (NormalAimbotEnabled and "ON" or "OFF")
		NormalAimbotBtn.BackgroundColor3 = NormalAimbotEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	end)

	-- 2. Panel Utils
	local UtilsFrame = Instance.new("ScrollingFrame")
	UtilsFrame.Size = UDim2.new(1, -220, 1, -30)
	UtilsFrame.Position = UDim2.new(0, 190, 0, 15)
	UtilsFrame.BackgroundTransparency = 1
	UtilsFrame.Visible = false
	UtilsFrame.CanvasSize = UDim2.new(0, 0, 0, 350)
	UtilsFrame.ScrollBarThickness = 4
	UtilsFrame.Parent = MainMenu
	table.insert(allPanels, UtilsFrame)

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

	local SelectTpBackBtn = Instance.new("TextButton")
	SelectTpBackBtn.Size = UDim2.new(1, -15, 0, 42)
	SelectTpBackBtn.Position = UDim2.new(0, 0, 0, 45)
	SelectTpBackBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	SelectTpBackBtn.Text = "Seleccionar Objetivo Tpback"
	SelectTpBackBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
	SelectTpBackBtn.TextSize = 13
	SelectTpBackBtn.Font = Enum.Font.GothamBold
	SelectTpBackBtn.AutoButtonColor = false
	SelectTpBackBtn.Parent = UtilsFrame
	connectButtonSound(SelectTpBackBtn)
	Instance.new("UICorner", SelectTpBackBtn).CornerRadius = UDim.new(0, 8)

	SelectTpBackBtn.MouseButton1Click:Connect(function()
		animateButtonPress(SelectTpBackBtn)
		local plist = {}
		for _, p in pairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then table.insert(plist, p) end
		end
		if #plist > 0 then
			SelectedTpBackTarget = plist[math.random(1, #plist)]
			SelectTpBackBtn.Text = "Target: " .. SelectedTpBackTarget.Name
		end
	end)

	-- 3. Panel Visual
	local VisualFrame = Instance.new("ScrollingFrame")
	VisualFrame.Size = UDim2.new(1, -220, 1, -30)
	VisualFrame.Position = UDim2.new(0, 190, 0, 15)
	VisualFrame.BackgroundTransparency = 1
	VisualFrame.Visible = false
	VisualFrame.CanvasSize = UDim2.new(0, 0, 0, 420)
	VisualFrame.ScrollBarThickness = 4
	VisualFrame.Parent = MainMenu
	table.insert(allPanels, VisualFrame)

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
	RivalHealthBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
	RivalHealthBtn.TextSize = 13
	RivalHealthBtn.Font = Enum.Font.GothamBold
	RivalHealthBtn.AutoButtonColor = false
	RivalHealthBtn.Parent = VisualFrame
	connectButtonSound(RivalHealthBtn)
	Instance.new("UICorner", RivalHealthBtn).CornerRadius = UDim.new(0, 8)

	RivalHealthBtn.MouseButton1Click:Connect(function()
		animateButtonPress(RivalHealthBtn)
		RivalHealthEnabled = not RivalHealthEnabled
		RivalHealthBtn.Text = "Vida de los rivales: " .. (RivalHealthEnabled and "ON" or "OFF")
		RivalHealthBtn.BackgroundColor3 = RivalHealthEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	end)

	local RainbowEspBtn = Instance.new("TextButton")
	RainbowEspBtn.Size = UDim2.new(1, -15, 0, 42)
	RainbowEspBtn.Position = UDim2.new(0, 0, 0, 95)
	RainbowEspBtn.BackgroundColor3 = RainbowEspEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	RainbowEspBtn.Text = "ESP Rainbow: " .. (RainbowEspEnabled and "ON" or "OFF")
	RainbowEspBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
	RainbowEspBtn.TextSize = 13
	RainbowEspBtn.Font = Enum.Font.GothamBold
	RainbowEspBtn.AutoButtonColor = false
	RainbowEspBtn.Parent = VisualFrame
	connectButtonSound(RainbowEspBtn)
	Instance.new("UICorner", RainbowEspBtn).CornerRadius = UDim.new(0, 8)

	RainbowEspBtn.MouseButton1Click:Connect(function()
		animateButtonPress(RainbowEspBtn)
		RainbowEspEnabled = not RainbowEspEnabled
		RainbowEspBtn.Text = "ESP Rainbow: " .. (RainbowEspEnabled and "ON" or "OFF")
		RainbowEspBtn.BackgroundColor3 = RainbowEspEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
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

	ShowFovBtn.MouseButton1Click:Connect(function()
		animateButtonPress(ShowFovBtn)
		ShowFovEnabled = not ShowFovEnabled
		ShowFovBtn.Text = "Show FOV: " .. (ShowFovEnabled and "ON" or "OFF")
		ShowFovBtn.BackgroundColor3 = ShowFovEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
		ShowFovBtn.TextColor3 = ShowFovEnabled and Color3.fromRGB(100, 255, 150) or Color3.fromRGB(220, 220, 220)
		updateFovVisuals()
	end)

	local FovSizeBtn = Instance.new("TextButton")
	FovSizeBtn.Size = UDim2.new(1, -15, 0, 42)
	FovSizeBtn.Position = UDim2.new(0, 0, 0, 195)
	FovSizeBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	FovSizeBtn.Text = "Tamaño FOV: " .. tostring(FovSize)
	FovSizeBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
	FovSizeBtn.TextSize = 13
	FovSizeBtn.Font = Enum.Font.GothamBold
	FovSizeBtn.AutoButtonColor = false
	FovSizeBtn.Parent = VisualFrame
	connectButtonSound(FovSizeBtn)
	Instance.new("UICorner", FovSizeBtn).CornerRadius = UDim.new(0, 8)

	FovSizeBtn.MouseButton1Click:Connect(function()
		animateButtonPress(FovSizeBtn)
		FovSize = FovSize + 25
		if FovSize > 300 then FovSize = 50 end
		FovSizeBtn.Text = "Tamaño FOV: " .. tostring(FovSize)
		updateFovVisuals()
	end)

	local FovColorBtn = Instance.new("TextButton")
	FovColorBtn.Size = UDim2.new(1, -15, 0, 42)
	FovColorBtn.Position = UDim2.new(0, 0, 0, 245)
	FovColorBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	FovColorBtn.Text = "Color FOV: " .. FovColorChoice
	FovColorBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
	FovColorBtn.TextSize = 13
	FovColorBtn.Font = Enum.Font.GothamBold
	FovColorBtn.AutoButtonColor = false
	FovColorBtn.Parent = VisualFrame
	connectButtonSound(FovColorBtn)
	Instance.new("UICorner", FovColorBtn).CornerRadius = UDim.new(0, 8)

	local colorList = {"Rainbow", "Verde", "Azul", "Amarillo", "Rojo", "Morado", "Blanco", "Negro"}
	FovColorBtn.MouseButton1Click:Connect(function()
		animateButtonPress(FovColorBtn)
		local currentIndex = 1
		for i, c in ipairs(colorList) do
			if c == FovColorChoice then currentIndex = i break end
		end
		local nextIndex = (currentIndex % #colorList) + 1
		FovColorChoice = colorList[nextIndex]
		FovColorBtn.Text = "Color FOV: " .. FovColorChoice
		updateFovVisuals()
	end)

	-- 4. Panel Info
	local InfoFrame = Instance.new("ScrollingFrame")
	InfoFrame.Size = UDim2.new(1, -220, 1, -30)
	InfoFrame.Position = UDim2.new(0, 190, 0, 15)
	InfoFrame.BackgroundTransparency = 1
	InfoFrame.Visible = false
	InfoFrame.CanvasSize = UDim2.new(0, 0, 0, 380)
	InfoFrame.ScrollBarThickness = 4
	InfoFrame.Parent = MainMenu
	table.insert(allPanels, InfoFrame)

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

	CopyDiscordBtn.MouseButton1Click:Connect(function()
		animateButtonPress(CopyDiscordBtn)
		if Clipboard then Clipboard("https://discord.gg/deq4cufFtH") end
		StarterGui:SetCore("SendNotification", {
			Title = "LW7 Script",
			Text = "Discord copiado con éxito",
			Duration = 3
		})
	end)

	-- 5. Panel Advertencia
	local AdvertenciaFrame = Instance.new("ScrollingFrame")
	AdvertenciaFrame.Size = UDim2.new(1, -220, 1, -30)
	AdvertenciaFrame.Position = UDim2.new(0, 190, 0, 15)
	AdvertenciaFrame.BackgroundTransparency = 1
	AdvertenciaFrame.Visible = false
	AdvertenciaFrame.CanvasSize = UDim2.new(0, 0, 0, 320)
	AdvertenciaFrame.ScrollBarThickness = 4
	AdvertenciaFrame.Parent = MainMenu
	table.insert(allPanels, AdvertenciaFrame)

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
	AdvTextLabel.Size = UDim2.new(1, -15, 0, 240)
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

	-- 6. Panel Excluir
	local ExcluirFrame = Instance.new("ScrollingFrame")
	ExcluirFrame.Size = UDim2.new(1, -220, 1, -30)
	ExcluirFrame.Position = UDim2.new(0, 190, 0, 15)
	ExcluirFrame.BackgroundTransparency = 1
	ExcluirFrame.Visible = false
	ExcluirFrame.CanvasSize = UDim2.new(0, 0, 0, 400)
	ExcluirFrame.ScrollBarThickness = 4
	ExcluirFrame.Parent = MainMenu
	table.insert(allPanels, ExcluirFrame)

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

	local ExcluirListLayout = Instance.new("UIListLayout")
	ExcluirListLayout.Padding = UDim.new(0, 5)
	ExcluirListLayout.Parent = ExcluirFrame

	local function refreshExcluirList()
		for _, child in pairs(ExcluirFrame:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		for _, player in pairs(Players:GetPlayers()) do
			if player ~= LocalPlayer then
				local uIdStr = tostring(player.UserId)
				local exBtn = Instance.new("TextButton")
				exBtn.Size = UDim2.new(1, -15, 0, 35)
				exBtn.BackgroundColor3 = ExcludedPlayers[uIdStr] and Color3.fromRGB(150, 40, 40) or Color3.fromRGB(20, 20, 28)
				exBtn.Text = player.Name .. (ExcludedPlayers[uIdStr] and " (EXCLUIDO)" or "")
				exBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
				exBtn.Font = Enum.Font.GothamBold
				exBtn.TextSize = 12
				exBtn.Parent = ExcluirFrame
				connectButtonSound(exBtn)
				Instance.new("UICorner", exBtn).CornerRadius = UDim.new(0, 6)

				exBtn.MouseButton1Click:Connect(function()
					animateButtonPress(exBtn)
					if ExcludedPlayers[uIdStr] then
						ExcludedPlayers[uIdStr] = nil
					else
						ExcludedPlayers[uIdStr] = true
					end
					refreshExcluirList()
				end)
			end
		end
	end
	refreshExcluirList()

	-- 7. Panel Move
	local MoveFrame = Instance.new("ScrollingFrame")
	MoveFrame.Size = UDim2.new(1, -220, 1, -30)
	MoveFrame.Position = UDim2.new(0, 190, 0, 15)
	MoveFrame.BackgroundTransparency = 1
	MoveFrame.Visible = false
	MoveFrame.CanvasSize = UDim2.new(0, 0, 0, 320)
	MoveFrame.ScrollBarThickness = 4
	MoveFrame.Parent = MainMenu
	table.insert(allPanels, MoveFrame)

	local MoveTitleLabel = Instance.new("TextLabel")
	MoveTitleLabel.Size = UDim2.new(1, -15, 0, 35)
	MoveTitleLabel.Position = UDim2.new(0, 0, 0, 5)
	MoveTitleLabel.BackgroundTransparency = 1
	MoveTitleLabel.Text = "🏃 MOVIMIENTO MODS"
	MoveTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	MoveTitleLabel.TextSize = 17
	MoveTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	MoveTitleLabel.Font = Enum.Font.GothamBlack
	MoveTitleLabel.Parent = MoveFrame

	local SpeedBtn = Instance.new("TextButton")
	SpeedBtn.Size = UDim2.new(1, -15, 0, 42)
	SpeedBtn.Position = UDim2.new(0, 0, 0, 45)
	SpeedBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	SpeedBtn.Text = "Super Velocidad: OFF"
	SpeedBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
	SpeedBtn.Font = Enum.Font.GothamBold
	SpeedBtn.Parent = MoveFrame
	connectButtonSound(SpeedBtn)
	Instance.new("UICorner", SpeedBtn).CornerRadius = UDim.new(0, 8)

	SpeedBtn.MouseButton1Click:Connect(function()
		animateButtonPress(SpeedBtn)
		SpeedBossEnabled = not SpeedBossEnabled
		SpeedBtn.Text = "Super Velocidad: " .. (SpeedBossEnabled and "ON" or "OFF")
		SpeedBtn.BackgroundColor3 = SpeedBossEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	end)

	local FlyBtn = Instance.new("TextButton")
	FlyBtn.Size = UDim2.new(1, -15, 0, 42)
	FlyBtn.Position = UDim2.new(0, 0, 0, 95)
	FlyBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	FlyBtn.Text = "Fly: OFF"
	FlyBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
	FlyBtn.Font = Enum.Font.GothamBold
	FlyBtn.Parent = MoveFrame
	connectButtonSound(FlyBtn)
	Instance.new("UICorner", FlyBtn).CornerRadius = UDim.new(0, 8)

	FlyBtn.MouseButton1Click:Connect(function()
		animateButtonPress(FlyBtn)
		FlyEnabled = not FlyEnabled
		FlyBtn.Text = "Fly: " .. (FlyEnabled and "ON" or "OFF")
		FlyBtn.BackgroundColor3 = FlyEnabled and Color3.fromRGB(20, 120, 60) or Color3.fromRGB(20, 20, 28)
	end)

	-- 8. Panel Chat (SISTEMA DE CHAT EXCLUSIVO CON BANEO Y CONFIRMACIÓN PARA Said001010)
	local ChatFrame = Instance.new("Frame")
	ChatFrame.Size = UDim2.new(1, -220, 1, -30)
	ChatFrame.Position = UDim2.new(0, 190, 0, 15)
	ChatFrame.BackgroundTransparency = 1
	ChatFrame.Visible = false
	ChatFrame.Parent = MainMenu
	table.insert(allPanels, ChatFrame)

	local ChatTitleLabel = Instance.new("TextLabel")
	ChatTitleLabel.Size = UDim2.new(1, -15, 0, 30)
	ChatTitleLabel.Position = UDim2.new(0, 0, 0, 0)
	ChatTitleLabel.BackgroundTransparency = 1
	ChatTitleLabel.Text = "💬 CHAT GLOBAL A7SE"
	ChatTitleLabel.TextColor3 = Color3.fromRGB(0, 230, 255)
	ChatTitleLabel.TextSize = 16
	ChatTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	ChatTitleLabel.Font = Enum.Font.GothamBlack
	ChatTitleLabel.Parent = ChatFrame

	local ChatScroll = Instance.new("ScrollingFrame")
	ChatScroll.Size = UDim2.new(1, -15, 1, -85)
	ChatScroll.Position = UDim2.new(0, 0, 0, 35)
	ChatScroll.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
	ChatScroll.BorderSizePixel = 0
	ChatScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	ChatScroll.ScrollBarThickness = 4
	ChatScroll.Parent = ChatFrame
	Instance.new("UICorner", ChatScroll).CornerRadius = UDim.new(0, 8)

	local ChatLayout = Instance.new("UIListLayout")
	ChatLayout.Padding = UDim.new(0, 6)
	ChatLayout.Parent = ChatScroll

	local ChatInputBox = Instance.new("TextBox")
	ChatInputBox.Size = UDim2.new(1, -100, 0, 35)
	ChatInputBox.Position = UDim2.new(0, 0, 1, -38)
	ChatInputBox.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	ChatInputBox.Text = ""
	ChatInputBox.PlaceholderText = "Escribe un mensaje..."
	ChatInputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	ChatInputBox.Font = Enum.Font.Gotham
	ChatInputBox.TextSize = 12
	ChatInputBox.Parent = ChatFrame
	Instance.new("UICorner", ChatInputBox).CornerRadius = UDim.new(0, 6)

	local SendChatBtn = Instance.new("TextButton")
	SendChatBtn.Size = UDim2.new(0, 75, 0, 35)
	SendChatBtn.Position = UDim2.new(1, -90, 1, -38)
	SendChatBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	SendChatBtn.Text = "Enviar"
	SendChatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	SendChatBtn.Font = Enum.Font.GothamBold
	SendChatBtn.TextSize = 12
	SendChatBtn.Parent = ChatFrame
	connectButtonSound(SendChatBtn)
	Instance.new("UICorner", SendChatBtn).CornerRadius = UDim.new(0, 6)

	local function addMessageToUI(msgData)
		local msgContainer = Instance.new("Frame")
		msgContainer.Name = "MsgContainer_" .. tostring(msgData.playerName)
		msgContainer.Size = UDim2.new(1, -10, 0, 25)
		msgContainer.BackgroundTransparency = 1
		msgContainer.Parent = ChatScroll

		local msgLabel = Instance.new("TextLabel")
		msgLabel.Size = UDim2.new(LocalPlayer.Name == "Said001010" and 0.75 or 1, 0, 1, 0)
		msgLabel.BackgroundTransparency = 1
		msgLabel.Font = Enum.Font.GothamMedium
		msgLabel.TextSize = 13
		msgLabel.TextXAlignment = Enum.TextXAlignment.Left
		msgLabel.TextWrapped = true

		local prefix = msgData.sender
		local colorHex = "FFFFFF"
		if string.find(prefix, "%(ADMIN%)") then
			colorHex = "FFFF00"
		elseif string.find(prefix, "%(STAFF%)") then
			colorHex = "FF3333"
		else
			colorHex = "AAAAAA"
		end

		msgLabel.Text = string.format("<font color=\"#%s\"><b>%s:</b></font> %s", colorHex, prefix, msgData.text)
		msgLabel.RichText = true
		msgLabel.Parent = msgContainer

		if LocalPlayer.Name == "Said001010" then
			local banBtn = Instance.new("TextButton")
			banBtn.Size = UDim2.new(0, 60, 0, 22)
			banBtn.Position = UDim2.new(1, -65, 0, 0)
			banBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
			banBtn.Text = "Banear"
			banBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			banBtn.Font = Enum.Font.GothamBold
			banBtn.TextSize = 11
			banBtn.Parent = msgContainer
			connectButtonSound(banBtn)
			Instance.new("UICorner", banBtn).CornerRadius = UDim.new(0, 4)

			banBtn.MouseButton1Click:Connect(function()
				animateButtonPress(banBtn)
				local targetName = msgData.playerName
				if targetName then
					local confirmGui = Instance.new("ScreenGui")
					confirmGui.Name = "A7SE_ConfirmGui"
					confirmGui.Parent = CoreGui

					local cfFrame = Instance.new("Frame")
					cfFrame.Size = UDim2.new(0, 320, 0, 140)
					cfFrame.Position = UDim2.new(0.5, -160, 0.5, -70)
					cfFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
					cfFrame.Parent = confirmGui
					Instance.new("UICorner", cfFrame).CornerRadius = UDim.new(0, 10)
					Instance.new("UIStroke", cfFrame).Color = Color3.fromRGB(255, 50, 50)

					local cfText = Instance.new("TextLabel")
					cfText.Size = UDim2.new(1, -20, 0, 60)
					cfText.Position = UDim2.new(0, 10, 0, 10)
					cfText.BackgroundTransparency = 1
					cfText.Text = "¿Estás seguro que quieres banear al jugador " .. targetName .. "?"
					cfText.TextColor3 = Color3.fromRGB(255, 255, 255)
					cfText.TextSize = 14
					cfText.Font = Enum.Font.GothamBold
					cfText.TextWrapped = true
					cfText.Parent = cfFrame

					local yesBtn = Instance.new("TextButton")
					yesBtn.Size = UDim2.new(0, 130, 0, 35)
					yesBtn.Position = UDim2.new(0, 20, 1, -45)
					yesBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
					yesBtn.Text = "Sí, Banear"
					yesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
					yesBtn.Font = Enum.Font.GothamBold
					yesBtn.Parent = cfFrame
					Instance.new("UICorner", yesBtn).CornerRadius = UDim.new(0, 6)

					local noBtn = Instance.new("TextButton")
					noBtn.Size = UDim2.new(0, 130, 0, 35)
					noBtn.Position = UDim2.new(1, -150, 1, -45)
					noBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
					noBtn.Text = "Cancelar"
					noBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
					noBtn.Font = Enum.Font.GothamBold
					noBtn.Parent = cfFrame
					Instance.new("UICorner", noBtn).CornerRadius = UDim.new(0, 6)

					yesBtn.MouseButton1Click:Connect(function()
						confirmGui:Destroy()
						BANNED_USERS[targetName] = true
						saveBannedUsers()
						broadcastDeleteMessages(targetName)
						local pObj = Players:FindFirstChild(targetName)
						if pObj then
							pObj:Kick("No puedes usar más el script. Manda apelación al discord: https://discord.gg/deq4cufFtH")
						end
					end)

					noBtn.MouseButton1Click:Connect(function()
						confirmGui:Destroy()
					end)
				end
			end)
		end

		task.spawn(function()
			task.wait(0.05)
			msgLabel.Size = UDim2.new(LocalPlayer.Name == "Said001010" and 0.75 or 1, 0, 0, math.max(25, msgLabel.TextBounds.Y + 4))
			msgContainer.Size = UDim2.new(1, -10, 0, msgLabel.AbsoluteSize.Y + 4)
			ChatScroll.CanvasSize = UDim2.new(0, 0, 0, ChatLayout.AbsoluteContentSize.Y + 15)
			ChatScroll.CanvasPosition = Vector2.new(0, ChatScroll.CanvasSize.Y.Offset)
		end)
	end

	GlobalChatDeleteBindable.Event:Connect(function(deletedPlayerName)
		for _, child in pairs(ChatScroll:GetChildren()) do
			if child:IsA("Frame") and child.Name == "MsgContainer_" .. deletedPlayerName then
				child:Destroy()
			end
		end
	end)

	for _, msg in ipairs(GLOBAL_CHAT_MESSAGES) do
		addMessageToUI(msg)
	end

	GlobalChatBindable.Event:Connect(function(msgData)
		addMessageToUI(msgData)
	end)

	SendChatBtn.MouseButton1Click:Connect(function()
		animateButtonPress(SendChatBtn)
		local txt = ChatInputBox.Text
		if txt and txt ~= "" then
			local senderTag = getChatName(LocalPlayer)
			broadcastGlobalMessage(senderTag, txt, nil, LocalPlayer.Name)
			ChatInputBox.Text = ""
		end
	end)

	-- 9. Panel Desbanear (Lista de baneados y desbanear individual / general)
	local DesbanearFrame = Instance.new("ScrollingFrame")
	DesbanearFrame.Size = UDim2.new(1, -220, 1, -30)
	DesbanearFrame.Position = UDim2.new(0, 190, 0, 15)
	DesbanearFrame.BackgroundTransparency = 1
	DesbanearFrame.Visible = false
	DesbanearFrame.CanvasSize = UDim2.new(0, 0, 0, 400)
	DesbanearFrame.ScrollBarThickness = 4
	DesbanearFrame.Parent = MainMenu
	table.insert(allPanels, DesbanearFrame)

	local DesbanearTitle = Instance.new("TextLabel")
	DesbanearTitle.Size = UDim2.new(1, -15, 0, 35)
	DesbanearTitle.Position = UDim2.new(0, 0, 0, 5)
	DesbanearTitle.BackgroundTransparency = 1
	DesbanearTitle.Text = "🔴 UNBAN MANAGEMENT"
	DesbanearTitle.TextColor3 = Color3.fromRGB(255, 80, 80)
	DesbanearTitle.TextSize = 17
	DesbanearTitle.Font = Enum.Font.GothamBlack
	DesbanearTitle.TextXAlignment = Enum.TextXAlignment.Left
	DesbanearTitle.Parent = DesbanearFrame

	local ClearBansBtn = Instance.new("TextButton")
	ClearBansBtn.Size = UDim2.new(1, -15, 0, 40)
	ClearBansBtn.Position = UDim2.new(0, 0, 0, 45)
	ClearBansBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
	ClearBansBtn.Text = "Desbanear a todos los usuarios"
	ClearBansBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	ClearBansBtn.Font = Enum.Font.GothamBold
	ClearBansBtn.Parent = DesbanearFrame
	connectButtonSound(ClearBansBtn)
	Instance.new("UICorner", ClearBansBtn).CornerRadius = UDim.new(0, 8)

	local BanListContainer = Instance.new("ScrollingFrame")
	BanListContainer.Size = UDim2.new(1, -15, 1, -100)
	BanListContainer.Position = UDim2.new(0, 0, 0, 95)
	BanListContainer.BackgroundTransparency = 1
	BanListContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
	BanListContainer.ScrollBarThickness = 4
	BanListContainer.Parent = DesbanearFrame

	local BanListLayout = Instance.new("UIListLayout")
	BanListLayout.Padding = UDim.new(0, 5)
	BanListLayout.Parent = BanListContainer

	local function refreshBanList()
		for _, child in pairs(BanListContainer:GetChildren()) do
			if child:IsA("Frame") then child:Destroy() end
		end

		local count = 0
		for userKey, _ in pairs(BANNED_USERS) do
			count = count + 1
			local bCard = Instance.new("Frame")
			bCard.Size = UDim2.new(1, 0, 0, 35)
			bCard.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
			bCard.Parent = BanListContainer
			Instance.new("UICorner", bCard).CornerRadius = UDim.new(0, 6)

			local uNameLbl = Instance.new("TextLabel")
			uNameLbl.Size = UDim2.new(0.65, 0, 1, 0)
			uNameLbl.Position = UDim2.new(0, 10, 0, 0)
			uNameLbl.BackgroundTransparency = 1
			uNameLbl.Text = tostring(userKey)
			uNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			uNameLbl.Font = Enum.Font.GothamBold
			uNameLbl.TextSize = 12
			uNameLbl.TextXAlignment = Enum.TextXAlignment.Left
			uNameLbl.Parent = bCard

			local unbanBtn = Instance.new("TextButton")
			unbanBtn.Size = UDim2.new(0, 90, 0, 26)
			unbanBtn.Position = UDim2.new(1, -95, 0.5, -13)
			unbanBtn.BackgroundColor3 = Color3.fromRGB(40, 140, 60)
			unbanBtn.Text = "Desbanear"
			unbanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			unbanBtn.Font = Enum.Font.GothamBold
			unbanBtn.TextSize = 11
			unbanBtn.Parent = bCard
			connectButtonSound(unbanBtn)
			Instance.new("UICorner", unbanBtn).CornerRadius = UDim.new(0, 4)

			unbanBtn.MouseButton1Click:Connect(function()
				animateButtonPress(unbanBtn)
				BANNED_USERS[userKey] = nil
				saveBannedUsers()
				refreshBanList()
				StarterGui:SetCore("SendNotification", {
					Title = "A7SE Admin",
					Text = "Usuario " .. tostring(userKey) .. " desbaneado.",
					Duration = 2
				})
			end)
		end
		BanListContainer.CanvasSize = UDim2.new(0, 0, 0, BanListLayout.AbsoluteContentSize.Y + 10)
	end
	refreshBanList()

	ClearBansBtn.MouseButton1Click:Connect(function()
		animateButtonPress(ClearBansBtn)
		BANNED_USERS = {}
		saveBannedUsers()
		refreshBanList()
		StarterGui:SetCore("SendNotification", {
			Title = "A7SE Admin",
			Text = "¡Se han removido todos los baneos!",
			Duration = 3
		})
	end)

	-- 10. Panel Admins & Staffs
	local AdminsFrame = Instance.new("ScrollingFrame")
	AdminsFrame.Size = UDim2.new(1, -220, 1, -30)
	AdminsFrame.Position = UDim2.new(0, 190, 0, 15)
	AdminsFrame.BackgroundTransparency = 1
	AdminsFrame.Visible = false
	AdminsFrame.CanvasSize = UDim2.new(0, 0, 0, 350)
	AdminsFrame.ScrollBarThickness = 4
	AdminsFrame.Parent = MainMenu
	table.insert(allPanels, AdminsFrame)

	local AdminsTitle = Instance.new("TextLabel")
	AdminsTitle.Size = UDim2.new(1, -15, 0, 35)
	AdminsTitle.Position = UDim2.new(0, 0, 0, 5)
	AdminsTitle.BackgroundTransparency = 1
	AdminsTitle.Text = "👑 ADMINS & STAFFS ACTIVOS"
	AdminsTitle.TextColor3 = Color3.fromRGB(255, 215, 0)
	AdminsTitle.TextSize = 17
	AdminsTitle.Font = Enum.Font.GothamBlack
	AdminsTitle.TextXAlignment = Enum.TextXAlignment.Left
	AdminsTitle.Parent = AdminsFrame

	local AdminsListContainer = Instance.new("Frame")
	AdminsListContainer.Size = UDim2.new(1, -15, 1, -55)
	AdminsListContainer.Position = UDim2.new(0, 0, 0, 45)
	AdminsListContainer.BackgroundTransparency = 1
	AdminsListContainer.Parent = AdminsFrame

	local AdminsLayout = Instance.new("UIListLayout")
	AdminsLayout.Padding = UDim.new(0, 6)
	AdminsLayout.Parent = AdminsListContainer

	local function updateAdminsPanel()
		for _, child in pairs(AdminsListContainer:GetChildren()) do
			if child:IsA("Frame") then child:Destroy() end
		end

		local staffListCombined = {
			{RealName = "Said", Role = "ADMIN👑", Key = "Said001010"},
			{RealName = "Emmanuel", Role = "ADMIN👑", Key = "elpapaci452"},
			{RealName = "Alex", Role = "ADMIN👑", Key = "alex_233149"},
			{RealName = "Angel", Role = "STAFF🦇", Key = "CAMI_LIDERYZI"}
		}

		for _, item in ipairs(staffListCombined) do
			local isOnline = false
			for _, p in pairs(Players:GetPlayers()) do
				if p.Name == item.Key then
					isOnline = true
					break
				end
			end

			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, 0, 0, 40)
			card.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
			card.Parent = AdminsListContainer
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

			local nameLabel = Instance.new("TextLabel")
			nameLabel.Size = UDim2.new(0.6, 0, 1, 0)
			nameLabel.Position = UDim2.new(0, 10, 0, 0)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Text = item.Role .. " " .. item.RealName
			nameLabel.TextColor3 = item.Role:find("ADMIN") and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(200, 100, 255)
			nameLabel.Font = Enum.Font.GothamBold
			nameLabel.TextSize = 13
			nameLabel.TextXAlignment = Enum.TextXAlignment.Left
			nameLabel.Parent = card

			local statusLabel = Instance.new("TextLabel")
			statusLabel.Size = UDim2.new(0.35, 0, 1, 0)
			statusLabel.Position = UDim2.new(0.63, 0, 0, 0)
			statusLabel.BackgroundTransparency = 1
			statusLabel.Text = isOnline and "USANDO SCRIPT 🟢" or "OFFLINE 🔴"
			statusLabel.TextColor3 = isOnline and Color3.fromRGB(80, 255, 80) or Color3.fromRGB(255, 80, 80)
			statusLabel.Font = Enum.Font.GothamBold
			statusLabel.TextSize = 11
			statusLabel.TextXAlignment = Enum.TextXAlignment.Right
			statusLabel.Parent = card
		end
	end
	task.spawn(function()
		while true do
			updateAdminsPanel()
			task.wait(3)
		end
	end)

	-- 11. Panel Config
	local ConfigFrame = Instance.new("ScrollingFrame")
	ConfigFrame.Size = UDim2.new(1, -220, 1, -30)
	ConfigFrame.Position = UDim2.new(0, 190, 0, 15)
	ConfigFrame.BackgroundTransparency = 1
	ConfigFrame.Visible = false
	ConfigFrame.CanvasSize = UDim2.new(0, 0, 0, 320)
	ConfigFrame.ScrollBarThickness = 4
	ConfigFrame.Parent = MainMenu
	table.insert(allPanels, ConfigFrame)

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

	local SaveConfigBtn = Instance.new("TextButton")
	SaveConfigBtn.Size = UDim2.new(1, -15, 0, 45)
	SaveConfigBtn.Position = UDim2.new(0, 0, 0, 55)
	SaveConfigBtn.BackgroundColor3 = Color3.fromRGB(20, 120, 60)
	SaveConfigBtn.Text = translations[currentLanguage].SaveCfg
	SaveConfigBtn.TextColor3 = Color3.fromRGB(100, 255, 150)
	SaveConfigBtn.TextSize = 14
	SaveConfigBtn.Font = Enum.Font.GothamBold
	SaveConfigBtn.AutoButtonColor = false
	SaveConfigBtn.Parent = ConfigFrame
	connectButtonSound(SaveConfigBtn)
	Instance.new("UICorner", SaveConfigBtn).CornerRadius = UDim.new(0, 8)

	SaveConfigBtn.MouseButton1Click:Connect(function()
		animateButtonPress(SaveConfigBtn)
		saveHubConfig()
	end)

	local LoadConfigBtn = Instance.new("TextButton")
	LoadConfigBtn.Size = UDim2.new(1, -15, 0, 45)
	LoadConfigBtn.Position = UDim2.new(0, 0, 0, 115)
	LoadConfigBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 180)
	LoadConfigBtn.Text = translations[currentLanguage].LoadCfg
	LoadConfigBtn.TextColor3 = Color3.fromRGB(150, 220, 255)
	LoadConfigBtn.TextSize = 14
	LoadConfigBtn.Font = Enum.Font.GothamBold
	LoadConfigBtn.AutoButtonColor = false
	LoadConfigBtn.Parent = ConfigFrame
	connectButtonSound(LoadConfigBtn)
	Instance.new("UICorner", LoadConfigBtn).CornerRadius = UDim.new(0, 8)

	LoadConfigBtn.MouseButton1Click:Connect(function()
		animateButtonPress(LoadConfigBtn)
		loadHubConfig()
	end)

	-- 12. Panel Credits
	local CreditsFrame = Instance.new("ScrollingFrame")
	CreditsFrame.Size = UDim2.new(1, -220, 1, -30)
	CreditsFrame.Position = UDim2.new(0, 190, 0, 15)
	CreditsFrame.BackgroundTransparency = 1
	CreditsFrame.Visible = false
	CreditsFrame.CanvasSize = UDim2.new(0, 0, 0, 320)
	CreditsFrame.ScrollBarThickness = 4
	CreditsFrame.Parent = MainMenu
	table.insert(allPanels, CreditsFrame)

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
	CredTextLabel.Size = UDim2.new(1, -15, 0, 240)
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

	--// CREACIÓN Y ASIGNACIÓN DE BOTONES LATERALES
	local nextPosY = 15
	local KillButton = createMenuButton("KillButton", "Kill", UDim2.new(0, 20, 0, nextPosY), KillFrame)
	nextPosY = nextPosY + 38
	local UtilsButton = createMenuButton("UtilsButton", "Utils", UDim2.new(0, 20, 0, nextPosY), UtilsFrame)
	nextPosY = nextPosY + 38
	local VisualButton = createMenuButton("VisualButton", "Visual", UDim2.new(0, 20, 0, nextPosY), VisualFrame)
	nextPosY = nextPosY + 38
	local InfoButton = createMenuButton("InfoButton", "Info", UDim2.new(0, 20, 0, nextPosY), InfoFrame)
	nextPosY = nextPosY + 38
	local AdvertenciaButton = createMenuButton("AdvertenciaButton", "Advertencia", UDim2.new(0, 20, 0, nextPosY), AdvertenciaFrame)
	nextPosY = nextPosY + 38
	local ExcluirButton = createMenuButton("ExcluirButton", "Excluir", UDim2.new(0, 20, 0, nextPosY), ExcluirFrame)
	nextPosY = nextPosY + 38
	local MoveButton = createMenuButton("MoveButton", "Move", UDim2.new(0, 20, 0, nextPosY), MoveFrame)
	nextPosY = nextPosY + 38
	local ChatButton = createMenuButton("ChatButton", "Chat", UDim2.new(0, 20, 0, nextPosY), ChatFrame)
	nextPosY = nextPosY + 38

	if isAdmin then
		local DesbanearButton = createMenuButton("DesbanearButton", "Desbanear", UDim2.new(0, 20, 0, nextPosY), DesbanearFrame)
		nextPosY = nextPosY + 38
	end

	if hasPrivileges then
		local AdminsButton = createMenuButton("AdminsButton", "Admins", UDim2.new(0, 20, 0, nextPosY), AdminsFrame)
		nextPosY = nextPosY + 38
	end

	local CreditsButton = createMenuButton("CreditsButton", "Credits", UDim2.new(0, 20, 0, nextPosY), CreditsFrame)
	nextPosY = nextPosY + 38
	local ConfigButton = createMenuButton("ConfigButton", "Config", UDim2.new(0, 20, 0, nextPosY), ConfigFrame)
end

-- Iniciar Pantalla de Carga
ExecuteLoadingScreen()
