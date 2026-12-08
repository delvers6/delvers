--[[
	SoulCutscene.client.lua
	Delvers - opening scene: the memoryless soul and the goddess.

	Based on story_soul_cutscene.lua (the original look is kept).
	Changes from the original:
	  1. It does not start by itself. The server starts it with the StartIntro remote.
	  2. Image IDs come from ReplicatedStorage.Shared.AssetIds.Story.
	  3. When it ends it fires IntroFinished to the server (the local BindableEvent is kept).
	  4. Chat, player list and backpack are hidden during the scene and always restored.
	  5. Nothing is created until StartIntro arrives, and a second StartIntro is ignored.

	Order of events (this order matters, do not change it):
	  wait for remotes -> connect StartIntro -> fire ClientReady
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Remotes"))
local AssetIds = require(Shared:WaitForChild("AssetIds"))

----------------------------------------------------------------------
-- CONFIG  (change these, not the code below)
----------------------------------------------------------------------
local CONFIG = {
	ASSETS = {
		SOUL = AssetIds.Story.Soul, -- story_soul_idle_4f_16.png   (64x16, 4 frames)
		GODDESS = AssetIds.Story.Goddess, -- story_goddess_32x48.png
		VOID = AssetIds.Story.Void, -- tile_void_3var_16.png       (48x16, 3 tiles)
		PARTICLES = AssetIds.Story.Particles, -- fx_soul_particles_4.png     (8x4, 2 sprites)
	},

	-- Draft whisper lines. Placeholder wording, change freely.
	LINES = {
		"You carry a weight you cannot name.",
		"Pain remains, though the memory is gone.",
		"Lay it down. This life belongs to no one but you.",
		"Go. Be free.",
	},

	SOUL_FRAME_TIME = 0.2, -- seconds per soul frame
	FONT = Enum.Font.Arcade, -- change if you prefer another font
	TEXT_COLOR = Color3.fromHex("A8E3EA"),
	VOID_COLOR = Color3.fromHex("1B1626"),
	BURST_COUNT = 28,
}

----------------------------------------------------------------------
-- Remotes (get them first, then connect, then tell the server we are ready)
----------------------------------------------------------------------
local startIntroEvent, introFinishedEvent, clientReadyEvent = Remotes.WaitForRemotes()
print("[Intro] waiting for StartIntro")

local introStarted = false

-- Hide or show Roblox core UI. pcall because it can fail very early in a session.
local function setCoreUi(enabled)
	for _, coreType in ipairs({
		Enum.CoreGuiType.Chat,
		Enum.CoreGuiType.PlayerList,
		Enum.CoreGuiType.Backpack,
	}) do
		for _ = 1, 5 do
			local ok = pcall(function()
				StarterGui:SetCoreGuiEnabled(coreType, enabled)
			end)
			if ok then
				break
			end
			task.wait(0.2)
		end
	end
end

----------------------------------------------------------------------
-- The scene. Everything is created inside this function.
----------------------------------------------------------------------
local function playCutscene()
	local playerGui = player:WaitForChild("PlayerGui")
	local camera = workspace.CurrentCamera or workspace:WaitForChild("Camera")

	-- Pixel scale: whole numbers only, so pixels stay sharp.
	local viewport = camera.ViewportSize
	local S = math.max(3, math.floor(viewport.Y / 180)) -- about 6 at 1080p

	-- Local "finished" signal (kept from the original script).
	local finishedEvent = ReplicatedStorage:FindFirstChild("SoulCutsceneFinished")
	if not finishedEvent then
		finishedEvent = Instance.new("BindableEvent")
		finishedEvent.Name = "SoulCutsceneFinished"
		finishedEvent.Parent = ReplicatedStorage
	end

	setCoreUi(false)

	local gui = Instance.new("ScreenGui")
	gui.Name = "SoulCutscene"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 100
	gui.Parent = playerGui

	local skipped = false

	local function sleep(seconds)
		local t0 = os.clock()
		while os.clock() - t0 < seconds and not skipped do
			task.wait()
		end
	end

	local function tween(obj, seconds, props, style, direction)
		local info = TweenInfo.new(seconds, style or Enum.EasingStyle.Sine, direction or Enum.EasingDirection.InOut)
		local t = TweenService:Create(obj, info, props)
		t:Play()
		return t
	end

	local function pixelImage(parent, image, pixelSize, rectOffset, rectSize)
		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.Image = image
		img.ResampleMode = Enum.ResamplerMode.Pixelated
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Size = UDim2.fromOffset(pixelSize.X * S, pixelSize.Y * S)
		if rectSize then
			img.ImageRectSize = rectSize
			img.ImageRectOffset = rectOffset or Vector2.zero
		end
		img.Parent = parent
		return img
	end

	------------------------------------------------------------------
	-- Layers
	------------------------------------------------------------------
	-- 1) Void background (random mix of the 3 tile variants)
	local background = Instance.new("Frame")
	background.Name = "Void"
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = CONFIG.VOID_COLOR
	background.BorderSizePixel = 0
	background.ZIndex = 1
	background.Parent = gui

	do
		local rng = Random.new(7)
		local tilePx = 16 * S
		local cols = math.ceil(math.max(viewport.X, gui.AbsoluteSize.X) / tilePx) + 2
		local rows = math.ceil(math.max(viewport.Y, gui.AbsoluteSize.Y) / tilePx) + 2
		for row = 0, rows - 1 do
			for col = 0, cols - 1 do
				local variant = rng:NextInteger(0, 2)
				local tile = Instance.new("ImageLabel")
				tile.BackgroundTransparency = 1
				tile.Image = CONFIG.ASSETS.VOID
				tile.ResampleMode = Enum.ResamplerMode.Pixelated
				tile.ImageRectSize = Vector2.new(16, 16)
				tile.ImageRectOffset = Vector2.new(variant * 16, 0)
				tile.Size = UDim2.fromOffset(tilePx, tilePx)
				tile.Position = UDim2.fromOffset(col * tilePx, row * tilePx)
				tile.ZIndex = 1
				tile.Parent = background
			end
		end
	end

	-- 2) Goddess
	local goddess = pixelImage(gui, CONFIG.ASSETS.GODDESS, Vector2.new(32, 48))
	goddess.Name = "Goddess"
	goddess.Position = UDim2.fromScale(0.5, 0.36)
	goddess.ImageTransparency = 1
	goddess.ZIndex = 3

	-- 3) Soul (4-frame sheet, 16x16 per frame)
	local soul = pixelImage(gui, CONFIG.ASSETS.SOUL, Vector2.new(16, 16), Vector2.zero, Vector2.new(16, 16))
	soul.Name = "Soul"
	local SOUL_HOME = UDim2.fromScale(0.5, 0.7)
	soul.Position = SOUL_HOME
	soul.ImageTransparency = 1
	soul.ZIndex = 4

	-- 4) Whisper text
	local text = Instance.new("TextLabel")
	text.Name = "Whisper"
	text.BackgroundTransparency = 1
	text.AnchorPoint = Vector2.new(0.5, 0.5)
	text.Position = UDim2.fromScale(0.5, 0.88)
	text.Size = UDim2.fromScale(0.8, 0.08)
	text.Font = CONFIG.FONT
	text.TextSize = math.max(18, S * 5)
	text.TextColor3 = CONFIG.TEXT_COLOR
	text.TextStrokeTransparency = 0.5
	text.TextTransparency = 1
	text.TextWrapped = true
	text.Text = ""
	text.ZIndex = 5
	text.Parent = gui

	-- 5) Black cover for fades
	local cover = Instance.new("Frame")
	cover.Name = "Cover"
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundColor3 = Color3.new(0, 0, 0)
	cover.BorderSizePixel = 0
	cover.ZIndex = 10
	cover.Parent = gui

	-- 6) Skip button
	local skip = Instance.new("TextButton")
	skip.Name = "Skip"
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.new(1, -16, 1, -16)
	skip.Size = UDim2.fromOffset(90, 34)
	skip.BackgroundTransparency = 0.6
	skip.BackgroundColor3 = Color3.new(0, 0, 0)
	skip.BorderSizePixel = 0
	skip.Font = CONFIG.FONT
	skip.TextSize = 18
	skip.TextColor3 = Color3.new(1, 1, 1)
	skip.Text = "Skip"
	skip.ZIndex = 11
	skip.Parent = gui
	skip.MouseButton1Click:Connect(function()
		skipped = true
	end)

	------------------------------------------------------------------
	-- Soul animation (frame stepping + gentle bob)
	------------------------------------------------------------------
	local soulAnimating = true
	task.spawn(function()
		local frame = 0
		while soulAnimating and gui.Parent do
			soul.ImageRectOffset = Vector2.new(frame * 16, 0)
			frame = (frame + 1) % 4
			task.wait(CONFIG.SOUL_FRAME_TIME)
		end
	end)

	local bob = TweenService:Create(
		soul,
		TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Position = UDim2.new(0.5, 0, 0.7, -8) }
	)

	------------------------------------------------------------------
	-- Effects
	------------------------------------------------------------------
	local function showLine(line, hold)
		text.Text = line
		tween(text, 1.0, { TextTransparency = 0 })
		sleep(1.0 + hold)
		tween(text, 0.8, { TextTransparency = 1 })
		sleep(0.9)
	end

	-- The gift of freedom: the soul breaks into particles.
	local function burst()
		local origin = soul.AbsolutePosition + soul.AbsoluteSize / 2
		for i = 1, CONFIG.BURST_COUNT do
			local sparkle = (i % 2 == 0)
			local p = pixelImage(
				gui,
				CONFIG.ASSETS.PARTICLES,
				Vector2.new(4, 4),
				Vector2.new(sparkle and 0 or 4, 0),
				Vector2.new(4, 4)
			)
			p.Position = UDim2.fromOffset(origin.X, origin.Y)
			p.ZIndex = 6
			local angle = math.random() * math.pi * 2
			local dist = math.random(80, 320)
			local target = UDim2.fromOffset(origin.X + math.cos(angle) * dist, origin.Y + math.sin(angle) * dist)
			local t = tween(p, 1.6 + math.random() * 0.8, {
				Position = target,
				ImageTransparency = 1,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			t.Completed:Connect(function()
				p:Destroy()
			end)
		end
	end

	------------------------------------------------------------------
	-- Sequence
	------------------------------------------------------------------
	local function run()
		-- 1. Fade in from black
		tween(cover, 2.0, { BackgroundTransparency = 1 })
		sleep(2.0)
		if skipped then
			return
		end

		-- 2. The soul appears
		tween(soul, 1.5, { ImageTransparency = 0 })
		bob:Play()
		sleep(3.0)
		if skipped then
			return
		end

		-- 3. The goddess fades in
		tween(goddess, 3.0, { ImageTransparency = 0 })
		sleep(3.5)
		if skipped then
			return
		end

		-- 4. The whispers
		for i, line in ipairs(CONFIG.LINES) do
			showLine(line, 1.6)
			if skipped then
				return
			end
			if i == 3 then
				-- The soul brightens a little as the weight is lifted.
				tween(soul, 1.0, { ImageColor3 = Color3.fromRGB(255, 255, 255) })
			end
		end

		-- 5. The gift: the soul breaks into particles and fades
		burst()
		tween(soul, 0.6, { ImageTransparency = 1 })
		sleep(2.5)
	end

	local function finish()
		soulAnimating = false
		bob:Cancel()
		skip.Visible = false
		local fade = tween(cover, 1.5, { BackgroundTransparency = 0 })
		fade.Completed:Wait()
		gui:Destroy()
	end

	-- If something fails inside the scene, we still clean up and tell the server.
	local ok, err = pcall(run)
	if not ok then
		warn("[Intro] scene error: " .. tostring(err))
	end
	pcall(finish)
	if gui.Parent then
		gui:Destroy()
	end

	setCoreUi(true)
	print("[Intro] finished")

	finishedEvent:Fire()
	introFinishedEvent:FireServer()
end

----------------------------------------------------------------------
-- Connect first, then tell the server we are ready
----------------------------------------------------------------------
startIntroEvent.OnClientEvent:Connect(function()
	if introStarted then
		print("[Intro] duplicate StartIntro ignored")
		return
	end
	introStarted = true
	print("[Intro] started")
	playCutscene()
end)

-- Fire ClientReady now. Repeat every 2 seconds (up to 5 times) until StartIntro arrives.
-- The server accepts only the first ClientReady per player.
print("[Intro] ready sent")
task.spawn(function()
	for attempt = 1, 5 do
		clientReadyEvent:FireServer()
		if introStarted then
			return
		end
		if attempt < 5 then
			task.wait(2)
			if introStarted then
				return
			end
		end
	end
end)
