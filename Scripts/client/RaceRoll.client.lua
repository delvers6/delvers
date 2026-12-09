-- Race roll: gender choice, race roll animation, race preview.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))
local AssetIds = require(Shared:WaitForChild("AssetIds"))
local Races = require(Shared:WaitForChild("Races"))
local UiKit = require(Shared:WaitForChild("UiKit"))

-- Get remotes
local _startIntroEvent, _introFinishedEvent, _clientReadyEvent, startRaceRollEvent, chooseGenderEvent, showRaceEvent, raceAcceptedEvent, _startCreatorEvent =
	Remotes.WaitForRemotes()
local stageReadyEvent = Remotes.Get("StageReady")

print("[RaceRoll] waiting for StartRaceRoll")

local raceRollStarted = false

local function playRaceRoll(payload)
	local playerGui = player:WaitForChild("PlayerGui")

	UiKit.HideCoreUi()

	local gui = Instance.new("ScreenGui")
	gui.Name = "RaceRoll"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 100
	gui.Parent = playerGui

	-- Background with void tiles
	UiKit.MakeVoid(gui, AssetIds.Story.Void)

	-- Goddess
	local goddess = UiKit.PixelImage(gui, AssetIds.Story.Goddess, Vector2.new(32, 48))
	goddess.Name = "Goddess"
	goddess.Position = UDim2.fromScale(0.5, 0.36)
	goddess.ImageTransparency = 1
	goddess.ZIndex = 3

	-- Text area
	local textArea = Instance.new("TextLabel")
	textArea.Name = "TextArea"
	textArea.BackgroundTransparency = 1
	textArea.Position = UDim2.fromScale(0.5, 0.6)
	textArea.Size = UDim2.fromScale(0.8, 0.2)
	textArea.AnchorPoint = Vector2.new(0.5, 0.5)
	textArea.Font = Enum.Font.Arcade
	textArea.TextSize = 24
	textArea.TextColor3 = Color3.fromHex("A8E3EA")
	textArea.TextTransparency = 1
	textArea.TextWrapped = true
	textArea.ZIndex = 5
	textArea.Parent = gui

	-- Black cover
	local cover = Instance.new("Frame")
	cover.Name = "Cover"
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundColor3 = Color3.new(0, 0, 0)
	cover.BorderSizePixel = 0
	cover.ZIndex = 10
	cover.Parent = gui

	-- Common intro: fade from black and show goddess
	UiKit.Tween(cover, 1, { BackgroundTransparency = 1 })
	task.wait(1)

	UiKit.Tween(goddess, 1, { ImageTransparency = 0 })
	task.wait(0.5)

	-- If gender is not set, show gender choice screen
	if payload.gender == nil then
		-- Setup race reception and timeout tracking
		local raceId = nil
		local clickedAt = nil
		showRaceEvent.OnClientEvent:Connect(function(id)
			raceId = id
			print("[RaceRoll] ShowRace received: " .. tostring(id))
		end)

		textArea.Position = UDim2.fromScale(0.5, 0.55)
		textArea.Text = "What form will you wear in this new life?"
		UiKit.Tween(textArea, 1, { TextTransparency = 0 })
		task.wait(1)

		-- Gender buttons
		local buttonParent = Instance.new("Frame")
		buttonParent.Name = "ButtonParent"
		buttonParent.BackgroundTransparency = 1
		buttonParent.Position = UDim2.fromScale(0.5, 0.72)
		buttonParent.Size = UDim2.fromScale(0.6, 0.1)
		buttonParent.AnchorPoint = Vector2.new(0.5, 0.5)
		buttonParent.ZIndex = 5
		buttonParent.Parent = gui

		local function makeButton(text, side)
			local btn = Instance.new("TextButton")
			btn.Name = text
			btn.Text = text
			btn.Font = Enum.Font.Arcade
			btn.TextSize = 20
			btn.BackgroundColor3 = Color3.fromHex("333333")
			btn.TextColor3 = Color3.fromHex("A8E3EA")
			btn.BorderSizePixel = 0
			btn.Size = UDim2.fromScale(0.4, 1)
			if side == "left" then
				btn.Position = UDim2.fromScale(0, 0)
			else
				btn.Position = UDim2.fromScale(0.6, 0)
			end
			btn.ZIndex = 5
			btn.Parent = buttonParent
			return btn
		end

		local maleBtn = makeButton("Male", "left")
		local femaleBtn = makeButton("Female", "right")
		local chosen = false

		local function chooseGender(gender)
			if chosen then
				return
			end
			chosen = true
			clickedAt = os.clock()
			print("[RaceRoll] gender chosen: " .. gender)
			maleBtn.Interactable = false
			femaleBtn.Interactable = false
			buttonParent:Destroy()
			textArea.Position = UDim2.fromScale(0.5, 0.6)
			textArea.Text = "The goddess is choosing your fate..."
			chooseGenderEvent:FireServer(gender)
		end

		maleBtn.MouseButton1Click:Connect(function()
			chooseGender("Male")
		end)
		femaleBtn.MouseButton1Click:Connect(function()
			chooseGender("Female")
		end)

		-- 1) Wait for the player to choose. NO timeout here.
		repeat
			task.wait(0.1)
		until chosen

		-- 2) Wait for ShowRace: 15 seconds counted from the click.
		local resyncSent = false
		repeat
			task.wait(0.1)
			local waited = os.clock() - (clickedAt or os.clock())
			if not raceId and not resyncSent and waited > 6 then
				resyncSent = true
				print("[RaceRoll] no ShowRace after 6s, asking the server to resend")
				stageReadyEvent:FireServer("race_resync")
			end
		until raceId or (os.clock() - (clickedAt or os.clock())) > 15

		if not raceId then
			print("[RaceRoll] timeout after click")
			textArea.Text = "The goddess is silent. Please rejoin the game."
			return
		end

		payload.race = raceId
	end

	-- Race roll animation
	if payload.race ~= nil then
		-- Show rolling race names
		local rollDuration = 4
		local startTime = os.clock()

		local function animateRoll()
			while os.clock() - startTime < rollDuration do
				local randomRace = Races.List[math.random(1, #Races.List)]
				textArea.Text = randomRace.Name
				task.wait(0.05)
			end
			-- Land on the correct race
			local race = Races.ById[payload.race]
			textArea.Text = race.Name
		end

		animateRoll()
		task.wait(0.5)
	end

	-- Screen 2: show race details
	if payload.race then
		local race = Races.ById[payload.race]
		local details = "You are born as a " .. race.Name .. " of " .. race.Realm .. "."
		for _, trait in ipairs(race.Traits) do
			details = details .. "\n" .. trait
		end

		textArea.Text = details
		textArea.TextSize = 18
		task.wait(0.5)

		-- Continue button
		local continueBtn = Instance.new("TextButton")
		continueBtn.Name = "Continue"
		continueBtn.Text = "Continue"
		continueBtn.Font = Enum.Font.Arcade
		continueBtn.TextSize = 20
		continueBtn.BackgroundColor3 = Color3.fromHex("333333")
		continueBtn.TextColor3 = Color3.fromHex("A8E3EA")
		continueBtn.BorderSizePixel = 0
		continueBtn.Size = UDim2.fromOffset(120, 40)
		continueBtn.Position = UDim2.fromScale(0.5, 0.88)
		continueBtn.AnchorPoint = Vector2.new(0.5, 0.5)
		continueBtn.ZIndex = 5
		continueBtn.Parent = gui

		local accepted = false
		continueBtn.MouseButton1Click:Connect(function()
			if accepted then
				return
			end
			accepted = true
			continueBtn.Interactable = false
			raceAcceptedEvent:FireServer()
		end)

		repeat
			task.wait(0.1)
		until accepted
	end

	-- Fade to black
	UiKit.Tween(cover, 1, { BackgroundTransparency = 0 })
	task.wait(1)

	-- Cleanup
	gui:Destroy()
	print("[RaceRoll] finished")
end

-- Tell server we are ready for race roll
stageReadyEvent:FireServer("race")
print("[RaceRoll] ready sent")

-- Connect StartRaceRoll handler
startRaceRollEvent.OnClientEvent:Connect(function(payload)
	if raceRollStarted then
		print("[RaceRoll] duplicate StartRaceRoll ignored")
		return
	end
	raceRollStarted = true
	print("[RaceRoll] started")
	playRaceRoll(payload)
end)
