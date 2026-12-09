--!strict
-- Shared UI utilities for pixel-based UI rendering
local UiKit = {}

local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")

local coreUiHideCount: number = 0

-- Get pixel scale based on viewport height
function UiKit.PixelScale(): number
	local camera = workspace.CurrentCamera
	if not camera then
		camera = workspace:WaitForChild("Camera")
	end
	local viewport = camera.ViewportSize
	return math.max(3, math.floor(viewport.Y / 180))
end

-- Tween an object
function UiKit.Tween(obj: Instance, seconds: number, props: { [string]: any }, style: Enum.EasingStyle?, direction: Enum.EasingDirection?): Tween
	local info = TweenInfo.new(seconds, style or Enum.EasingStyle.Sine, direction or Enum.EasingDirection.InOut)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

-- Hide core UI elements (Chat, PlayerList, Backpack)
function UiKit.HideCoreUi(): nil
	coreUiHideCount += 1
	for _, coreType in ipairs({
		Enum.CoreGuiType.Chat,
		Enum.CoreGuiType.PlayerList,
		Enum.CoreGuiType.Backpack,
	}) do
		for _ = 1, 5 do
			local ok = pcall(function()
				StarterGui:SetCoreGuiEnabled(coreType, false)
			end)
			if ok then
				break
			end
			task.wait(0.2)
		end
	end
	return nil
end

-- Show core UI elements (only when hide count reaches 0)
function UiKit.ShowCoreUi(): nil
	coreUiHideCount = math.max(0, coreUiHideCount - 1)
	if coreUiHideCount == 0 then
		for _, coreType in ipairs({
			Enum.CoreGuiType.Chat,
			Enum.CoreGuiType.PlayerList,
			Enum.CoreGuiType.Backpack,
		}) do
			for _ = 1, 5 do
				local ok = pcall(function()
					StarterGui:SetCoreGuiEnabled(coreType, true)
				end)
				if ok then
					break
				end
				task.wait(0.2)
			end
		end
	end
	return nil
end

-- Create a pixel image
function UiKit.PixelImage(parent: Instance, image: string, pixelSize: Vector2, rectOffset: Vector2?, rectSize: Vector2?): ImageLabel
	if type(image) ~= "string" then
		warn("[UiKit] PixelImage needs an image id")
	end

	local S = UiKit.PixelScale()
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.Image = image or ""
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

-- Make a void background with tiles
function UiKit.MakeVoid(parent: Instance, voidImageId: string): Frame
	if type(voidImageId) ~= "string" then
		warn("[UiKit] MakeVoid needs a void image id")
	end

	local S = UiKit.PixelScale()

	-- Background frame
	local background = Instance.new("Frame")
	background.Name = "Void"
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = Color3.fromHex("1B1626")
	background.BorderSizePixel = 0
	background.ZIndex = 1
	background.Parent = parent

	-- Void tiles
	if type(voidImageId) == "string" then
		local rng = Random.new(7)
		local tilePx = 16 * S
		local camera = workspace.CurrentCamera
		if not camera then
			camera = workspace:WaitForChild("Camera")
		end
		local viewport = camera.ViewportSize

		local cols = math.ceil(math.max(viewport.X, (parent :: GuiObject).AbsoluteSize.X) / tilePx) + 2
		local rows = math.ceil(math.max(viewport.Y, (parent :: GuiObject).AbsoluteSize.Y) / tilePx) + 2

		for row = 0, rows - 1 do
			for col = 0, cols - 1 do
				local variant = rng:NextInteger(0, 2)
				local tile = Instance.new("ImageLabel")
				tile.BackgroundTransparency = 1
				tile.Image = voidImageId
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

	return background
end

return UiKit
