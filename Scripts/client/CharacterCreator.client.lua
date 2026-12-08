-- Character creator placeholder: shows race/gender confirmation and eventual customization.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))
local Races = require(Shared:WaitForChild("Races"))
local UiKit = require(Shared:WaitForChild("UiKit"))

-- Get remotes (last one is StartCreator)
local startIntroEvent, introFinishedEvent, clientReadyEvent, startRaceRollEvent, chooseGenderEvent, showRaceEvent, raceAcceptedEvent, startCreatorEvent =
	Remotes.WaitForRemotes()
local stageReadyEvent = Remotes.Get("StageReady")

print("[Creator] waiting for StartCreator")

local creatorStarted = false

local function playCreator(payload)
	-- Validate payload
	if not payload or not payload.gender or not payload.race then
		print("[Creator] WARNING: invalid payload - missing data")
		return
	end

	local race = Races.ById[payload.race]
	if not race then
		print("[Creator] WARNING: unknown race " .. tostring(payload.race))
		return
	end

	local playerGui = player:WaitForChild("PlayerGui")

	UiKit.HideCoreUi()

	local gui = Instance.new("ScreenGui")
	gui.Name = "CharacterCreator"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 100
	gui.Parent = playerGui

	-- Background
	local background = Instance.new("Frame")
	background.Name = "Void"
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = Color3.fromHex("1B1626")
	background.BorderSizePixel = 0
	background.ZIndex = 1
	background.Parent = gui

	-- Void tiles
	UiKit.MakeVoid(background)

	-- Black cover for fade-in
	local cover = Instance.new("Frame")
	cover.Name = "Cover"
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundColor3 = Color3.new(0, 0, 0)
	cover.BorderSizePixel = 0
	cover.ZIndex = 10
	cover.Parent = gui

	-- Title
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromScale(0.5, 0.2)
	title.Size = UDim2.fromScale(0.8, 0.1)
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Font = Enum.Font.Arcade
	title.TextSize = 32
	title.TextColor3 = Color3.fromHex("A8E3EA")
	title.TextTransparency = 1
	title.Text = "Character Creator"
	title.ZIndex = 5
	title.Parent = gui

	-- Content area
	local content = Instance.new("TextLabel")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Position = UDim2.fromScale(0.5, 0.5)
	content.Size = UDim2.fromScale(0.8, 0.5)
	content.AnchorPoint = Vector2.new(0.5, 0.5)
	content.Font = Enum.Font.Arcade
	content.TextSize = 20
	content.TextColor3 = Color3.fromHex("A8E3EA")
	content.TextTransparency = 1
	content.TextWrapped = true
	content.TextScaled = false
	content.ZIndex = 5
	content.Parent = gui

	-- Fade from black
	UiKit.Tween(cover, 1.5, { BackgroundTransparency = 1 })
	task.wait(1.5)

	-- Show title
	UiKit.Tween(title, 1, { TextTransparency = 0 })
	task.wait(0.5)

	-- Show character info
	local info = "Customizing your " .. payload.gender .. " " .. race.Name .. " of " .. race.Realm
	content.Text = info
	UiKit.Tween(content, 1, { TextTransparency = 0 })
	task.wait(2)

	-- Placeholder message (stays on screen, no fade-out or cleanup)
	content.Text = "Character customization is coming soon."
	print("[Creator] finished - placeholder displayed")
end

-- Tell server we are ready for character creation
stageReadyEvent:FireServer("creator")
print("[Creator] ready sent")

-- Connect StartCreator handler
startCreatorEvent.OnClientEvent:Connect(function(payload)
	if creatorStarted then
		print("[Creator] duplicate StartCreator ignored")
		return
	end
	creatorStarted = true
	print("[Creator] started")
	playCreator(payload)
end)
