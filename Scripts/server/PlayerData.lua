-- Player profile loader and saver with DataStore retry logic.
local PlayerData = {}

local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local DEFAULT_PROFILE = {
	version = Config.DATA_VERSION,
	stage = "intro",
	gender = nil,
	race = nil,
	introDone = false,
}

local profiles = {} -- {player -> profile}
local loading = {} -- {player -> list of waiting threads}
local dsStore = nil
local dsAvailable = false
local dsNamePrinted = false

-- Choose DataStore name based on environment
local function getDataStoreName()
	if RunService:IsStudio() then
		return Config.DATASTORE_NAME_STUDIO
	else
		return Config.DATASTORE_NAME
	end
end

-- Try to get the datastore with 3 retries
local function getDataStore()
	if dsStore then
		return dsStore
	end

	local dsName = getDataStoreName()
	if not dsNamePrinted then
		print("[PlayerData] Using DataStore: " .. dsName)
		dsNamePrinted = true
	end

	local attempts = 0
	while attempts < 3 do
		local ok, store = pcall(function()
			return DataStoreService:GetDataStore(dsName)
		end)
		if ok and store then
			dsStore = store
			dsAvailable = true
			return store
		end
		attempts += 1
		task.wait(1)
	end

	-- DataStore unavailable, use memory fallback
	print(
		"[PlayerData] DataStore access failed after 3 retries. Using in-memory profiles. Set Studio API access or ignore this in a live game."
	)
	dsAvailable = false
	return nil
end

-- Load a player's profile from DataStore or use default
local function loadProfile(player)
	-- Check for dev reset flag
	if Config.DEV_RESET_PROFILE_ON_JOIN and RunService:IsStudio() then
		return table.clone(DEFAULT_PROFILE)
	end

	local store = getDataStore()
	if not store then
		return table.clone(DEFAULT_PROFILE)
	end

	local attempts = 0
	while attempts < 3 do
		local ok, data = pcall(function()
			return store:GetAsync("Player_" .. player.UserId)
		end)
		if ok then
			if data then
				-- Shallow merge: fill missing fields from DEFAULT_PROFILE
				local profile = table.clone(data)
				for key, value in pairs(DEFAULT_PROFILE) do
					if profile[key] == nil then
						profile[key] = value
					end
				end
				return profile
			else
				-- Empty key (no saved data) is normal
				return table.clone(DEFAULT_PROFILE)
			end
		end
		-- Error occurred, retry
		attempts += 1
		task.wait(1)
	end

	-- Load failed after 3 retries - mark it
	print(
		"[PlayerData] Failed to load profile for " .. player.Name .. " after 3 retries. Using default with error flag."
	)
	local profile = table.clone(DEFAULT_PROFILE)
	profile._loadFailed = true
	return profile
end

-- Get a player's profile, with caching to prevent multiple concurrent loads
function PlayerData.Get(player)
	if profiles[player] then
		return profiles[player]
	end

	if loading[player] then
		table.insert(loading[player], coroutine.running())
		coroutine.yield()
		return profiles[player]
	end

	loading[player] = {}
	local profile = loadProfile(player)
	if player.Parent ~= nil then
		profiles[player] = profile
	end
	local waiting = loading[player]
	loading[player] = nil
	for _, thread in ipairs(waiting) do
		task.spawn(thread)
	end
	return profile
end

-- Save a player's profile with 3 retries
function PlayerData.Save(player)
	local profile = profiles[player]
	if not profile then
		return
	end

	-- Do not save if load failed
	if profile._loadFailed then
		print("[PlayerData] WARNING: Not saving profile for " .. player.Name .. " - load had failed.")
		return
	end

	local store = getDataStore()
	if not store then
		return
	end

	-- Copy profile and remove internal keys before saving
	local toSave = table.clone(profile)
	for key in pairs(toSave) do
		if key:sub(1, 1) == "_" then
			toSave[key] = nil
		end
	end

	local attempts = 0
	while attempts < 3 do
		local ok = pcall(function()
			store:SetAsync("Player_" .. player.UserId, toSave)
		end)
		if ok then
			return
		end
		attempts += 1
		task.wait(1)
	end

	print("[PlayerData] Failed to save profile for " .. player.Name .. " after 3 retries.")
end

-- Save and clear on player leave
local function onPlayerRemoving(player)
	PlayerData.Save(player)
	-- Leave loading[player] as is
	profiles[player] = nil
end

-- Save all on shutdown
local function onBindToClose()
	local Players = game:GetService("Players")
	local playerList = Players:GetPlayers()
	local done = 0

	for _, player in pairs(playerList) do
		task.spawn(function()
			PlayerData.Save(player)
			done += 1
		end)
	end

	-- Wait until done equals the number of players or 25 seconds have passed
	local startTime = os.clock()
	while done < #playerList and os.clock() - startTime < 25 do
		task.wait(0.1)
	end
end

-- Setup listeners
local Players = game:GetService("Players")
Players.PlayerRemoving:Connect(onPlayerRemoving)
game:BindToClose(onBindToClose)

return PlayerData
