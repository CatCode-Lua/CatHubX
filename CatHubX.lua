-- CatHubX Velocity Script para Móvil
-- Por: [Tu nombre]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

-- Variables globales
local velocityPart = nil
local isActive = false
local isInvisible = false
local gui = nil
local minimized = false
local touchControls = {}
local touchStartPos = nil
local touchStartTime = 0

-- Detectar si es un dispositivo móvil
local function isMobile()
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and not UserInputService.MouseEnabled
end

-- Crear la partícula de velocidad
function createVelocityPart()
	velocityPart = Instance.new("Part")
	velocityPart.Name = "CatHubXVelocity"
	velocityPart.Size = Vector3.new(2, 2, 2)
	velocityPart.Transparency = 0.5
	velocityPart.Color = Color3.fromRGB(255, 0, 0)
	velocityPart.Material = Enum.Material.Neon
	velocityPart.Anchored = true
	velocityPart.CanCollide = false
	velocityPart.Parent = workspace
	
	-- Crear efecto de partículas
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 0, 0))
	particleEmitter.Size = NumberSequence.new(0.5)
	particleEmitter.Lifetime = NumberRange.new(0.5, 1)
	particleEmitter.Rate = 50
	particleEmitter.Speed = NumberRange.new(5)
	particleEmitter.Parent = velocityPart
	
	return velocityPart
end

-- Crear botones táctiles para móvil
function createTouchControls()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "CatHubXTouchControls"
	screenGui.Parent = player.PlayerGui
	screenGui.ResetOnSpawn = false
	
	-- Botón de activar/desactivar velocidad
	local velocityButton = Instance.new("ImageButton")
	velocityButton.Name = "VelocityButton"
	velocityButton.Size = UDim2.new(0, 80, 0, 80)
	velocityButton.Position = UDim2.new(0.1, 0, 0.7, 0)
	velocityButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	velocityButton.Image = "rbxassetid://3570695787"
	velocityButton.ScaleType = Enum.ScaleType.Slice
	velocityButton.SliceCenter = Rect.new(100, 100, 100, 100)
	velocityButton.Parent = screenGui
	
	local velocityIcon = Instance.new("ImageLabel")
	velocityIcon.Name = "Icon"
	velocityIcon.Size = UDim2.new(0, 50, 0, 50)
	velocityIcon.Position = UDim2.new(0.5, -25, 0.5, -25)
	velocityIcon.BackgroundTransparency = 1
	velocityIcon.Image = "rbxassetid://9759912385" -- Icono de rayo
	velocityIcon.Parent = velocityButton
	
	-- Botón de invisibilidad
	local invisButton = Instance.new("ImageButton")
	invisButton.Name = "InvisButton"
	invisButton.Size = UDim2.new(0, 80, 0, 80)
	invisButton.Position = UDim2.new(0.1, 0, 0.55, 0)
	invisButton.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
	invisButton.Image = "rbxassetid://3570695787"
	invisButton.ScaleType = Enum.ScaleType.Slice
	invisButton.SliceCenter = Rect.new(100, 100, 100, 100)
	invisButton.Parent = screenGui
	
	local invisIcon = Instance.new("ImageLabel")
	invisIcon.Name = "Icon"
	invisIcon.Size = UDim2.new(0, 50, 0, 50)
	invisIcon.Position = UDim2.new(0.5, -25, 0.5, -25)
	invisIcon.BackgroundTransparency = 1
	invisIcon.Image = "rbxassetid://9759922496" -- Icono de invisibilidad
	invisIcon.Parent = invisButton
	
	-- Joystick para movimiento
	local joystickFrame = Instance.new("Frame")
	joystickFrame.Name = "JoystickFrame"
	joystickFrame.Size = UDim2.new(0, 120, 0, 120)
	joystickFrame.Position = UDim2.new(0.85, -60, 0.7, -60)
	joystickFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	joystickFrame.BackgroundTransparency = 0.5
	joystickFrame.BorderSizePixel = 0
	joystickFrame.Parent = screenGui
	
	local joystick = Instance.new("Frame")
	joystick.Name = "Joystick"
	joystick.Size = UDim2.new(0, 40, 0, 40)
	joystick.Position = UDim2.new(0.5, -20, 0.5, -20)
	joystick.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	joystick.BorderSizePixel = 0
	joystick.Parent = joystickFrame
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = joystick
	
	local corner2 = Instance.new("UICorner")
	corner2.CornerRadius = UDim.new(1, 0)
	corner2.Parent = joystickFrame
	
	-- Conectar eventos de los botones
	velocityButton.MouseButton1Click:Connect(function()
		if isActive then
			deactivateVelocity()
			velocityButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
		else
			activateVelocity()
			velocityButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
		end
	end)
	
	invisButton.MouseButton1Click:Connect(function()
		if isActive then
			toggleInvisibility()
			if isInvisible then
				invisButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
			else
				invisButton.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
			end
		end
	end)
	
	-- Configurar joystick
	local joystickActive = false
	local joystickPosition = UDim2.new(0.5, -20, 0.5, -20)
	
	joystickFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			joystickActive = true
		end
	end)
	
	joystickFrame.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			joystickActive = false
			joystick.Position = UDim2.new(0.5, -20, 0.5, -20)
		end
	end)
	
	UserInputService.TouchMoved:Connect(function(input, processed)
		if not processed and joystickActive and isActive and velocityPart then
			local touchPosition = input.Position
			local joystickCenter = joystickFrame.AbsolutePosition + Vector2.new(60, 60)
			local delta = (touchPosition - joystickCenter)
			local direction = delta.Unit
			local distance = math.min(50, delta.Magnitude)
			
			joystick.Position = UDim2.new(0.5, direction.X * distance - 20, 0.5, direction.Y * distance - 20)
			
			-- Mover la partícula de velocidad en la dirección del joystick
			if velocityPart then
				velocityPart.Position = velocityPart.Position + Vector3.new(direction.X * 5, 0, direction.Y * 5)
			end
		end
	end)
	
	touchControls = {
		ScreenGui = screenGui,
		VelocityButton = velocityButton,
		InvisButton = invisButton,
		Joystick = joystick
	}
	
	return touchControls
end

-- Crear la interfaz de usuario
function createGUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "CatHubXGUI"
	screenGui.Parent = player.PlayerGui
	screenGui.ResetOnSpawn = false
	
	-- Marco principal
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(0, 300, 0, 200)
	mainFrame.Position = UDim2.new(0.5, -150, 0.1, 0)
	mainFrame.AnchorPoint = Vector2.new(0.5, 0)
	mainFrame.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
	mainFrame.BorderColor3 = Color3.fromRGB(255, 0, 0)
	mainFrame.BorderSizePixel = 2
	mainFrame.Parent = screenGui
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = mainFrame
	
	-- Título
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, 0, 0, 30)
	title.Position = UDim2.new(0, 0, 0, 0)
	title.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	title.Text = "CatHubX - Velocidad Activada"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Font = Enum.Font.SciFi
	title.TextSize = 16
	title.Parent = mainFrame
	
	local titleCorner = Instance.new("UICorner")
	titleCorner.CornerRadius = UDim.new(0, 8)
	titleCorner.Parent = title
	
	-- Botón de minimizar
	local minimizeButton = Instance.new("TextButton")
	minimizeButton.Name = "MinimizeButton"
	minimizeButton.Size = UDim2.new(0, 30, 0, 30)
	minimizeButton.Position = UDim2.new(1, -30, 0, 0)
	minimizeButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
	minimizeButton.Text = "_"
	minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	minimizeButton.Font = Enum.Font.SciFi
	minimizeButton.TextSize = 16
	minimizeButton.Parent = mainFrame
	
	local minimizeCorner = Instance.new("UICorner")
	minimizeCorner.CornerRadius = UDim.new(0, 8)
	minimizeCorner.Parent = minimizeButton
	
	-- Información del estado
	local statusText = Instance.new("TextLabel")
	statusText.Name = "StatusText"
	statusText.Size = UDim2.new(1, -20, 0, 100)
	statusText.Position = UDim2.new(0, 10, 0, 40)
	statusText.BackgroundTransparency = 1
	statusText.Text = "Estado: Activo\nVelocidad: 50 studs/s\nInvisibilidad: Desactivada\n\nToca el botón de invisibilidad para activarla"
	statusText.TextColor3 = Color3.fromRGB(255, 150, 150)
	statusText.Font = Enum.Font.Code
	statusText.TextSize = 14
	statusText.TextXAlignment = Enum.TextXAlignment.Left
	statusText.TextYAlignment = Enum.TextYAlignment.Top
	statusText.Parent = mainFrame
	
	-- Botón de cerrar/desactivar
	local closeButton = Instance.new("TextButton")
	closeButton.Name = "CloseButton"
	closeButton.Size = UDim2.new(0, 100, 0, 30)
	closeButton.Position = UDim2.new(0.5, -50, 1, -40)
	closeButton.AnchorPoint = Vector2.new(0.5, 0)
	closeButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	closeButton.Text = "Desactivar"
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.Font = Enum.Font.SciFi
	closeButton.TextSize = 14
	closeButton.Parent = mainFrame
	
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 8)
	closeCorner.Parent = closeButton
	
	-- Función de minimizar
	minimizeButton.MouseButton1Click:Connect(function()
		minimized = not minimized
		if minimized then
			mainFrame.Size = UDim2.new(0, 300, 0, 30)
			statusText.Visible = false
			closeButton.Visible = false
			minimizeButton.Text = "+"
		else
			mainFrame.Size = UDim2.new(0, 300, 0, 200)
			statusText.Visible = true
			closeButton.Visible = true
			minimizeButton.Text = "_"
		end
	end)
	
	-- Función de cerrar
	closeButton.MouseButton1Click:Connect(function()
		deactivateVelocity()
		screenGui:Destroy()
		gui = nil
	end)
	
	return screenGui
end

-- Activar la velocidad
function activateVelocity()
	if isActive then return end
	
	isActive = true
	createVelocityPart()
	gui = createGUI()
	
	if isMobile() then
		createTouchControls()
	end
	
	-- Configurar la partícula en la posición del jugador
	velocityPart.Position = humanoidRootPart.Position
	
	-- Hacer que el jugador siga la partícula
	local connection
	connection = RunService.Heartbeat:Connect(function()
		if not isActive or not velocityPart or not humanoidRootPart then
			connection:Disconnect()
			return
		end
		
		-- Mover el jugador a la posición de la partícula
		humanoidRootPart.CFrame = CFrame.new(velocityPart.Position)
	end)
end

-- Desactivar la velocidad
function deactivateVelocity()
	isActive = false
	isInvisible = false
	
	if velocityPart then
		velocityPart:Destroy()
		velocityPart = nil
	end
	
	if touchControls.ScreenGui then
		touchControls.ScreenGui:Destroy()
		touchControls = {}
	end
end

-- Función de invisibilidad
function toggleInvisibility()
	if not isActive then return end
	
	isInvisible = not isInvisible
	
	if isInvisible then
		-- Hacer invisible para otros jugadores
		for _, part in pairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 0 -- Tú ves tu cuerpo
				part:SetAttribute("OriginalTransparency", part.Transparency)
				part.Transparency = 1 -- Otros no te ven
			end
		end
		
		-- Actualizar UI
		if gui and gui:FindFirstChild("MainFrame") then
			local statusText = gui.MainFrame.StatusText
			statusText.Text = "Estado: Activo\nVelocidad: 50 studs/s\nInvisibilidad: Activada\n\nToca el botón de invisibilidad para desactivarla"
		end
	else
		-- Restaurar visibilidad
		for _, part in pairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 0
				local originalTransparency = part:GetAttribute("OriginalTransparency")
				if originalTransparency then
					part.Transparency = originalTransparency
				else
					part.Transparency = 0
				end
			end
		end
		
		-- Actualizar UI
		if gui and gui:FindFirstChild("MainFrame") then
			local statusText = gui.MainFrame.StatusText
			statusText.Text = "Estado: Activo\nVelocidad: 50 studs/s\nInvisibilidad: Desactivada\n\nToca el botón de invisibilidad para activarla"
		end
	end
end

-- Detectar doble toque para activar velocidad
UserInputService.TouchStarted:Connect(function(input, processed)
	if processed then return end
	
	local currentTime = tick()
	
	if touchStartPos and (currentTime - touchStartTime) < 0.5 then
		-- Doble toque detectado
		if not isActive then
			activateVelocity()
		end
		touchStartPos = nil
	else
		touchStartPos = input.Position
		touchStartTime = currentTime
	end
end)

-- Mensaje de inicio
print("CatHubX Velocity Script para Móvil Cargado")
print("Haz doble toque en la pantalla para activar la velocidad")
print("Usa los botones en pantalla para controlar")

-- Limpieza cuando el personaje muere
character.DescendantRemoving:Connect(function(descendant)
	if descendant == humanoidRootPart then
		deactivateVelocity()
		if gui then
			gui:Destroy()
			gui = nil
		end
	end
end)

-- Reconectar cuando el personaje respawnea
player.CharacterAdded:Connect(function(newCharacter)
	character = newCharacter
	humanoid = character:WaitForChild("Humanoid")
	humanoidRootPart = character:WaitForChild("HumanoidRootPart")
	
	-- Reactivar si estaba activo
	if isActive then
		deactivateVelocity()
		activateVelocity()
	end
end)