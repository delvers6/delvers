-- Server main: player join, profile state machine, race roll.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Disable character autoload FIRST, before anything can yield
Players.CharacterAutoLoads = false

-- Load modules
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Races = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Races"))

-- Init remotes FIRST so clients can find them
Remotes.Init()
local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local startIntroEvent = remotesFolder:WaitForChild("StartIntro")
local introFinishedEvent = remotesFolder:WaitForChild("IntroFinished")
local clientReadyEvent = remotesFolder:WaitForChild("ClientReady")
local startRaceRollEvent = remotesFolder:WaitForChild("StartRaceRoll")
local chooseGenderEvent = remotesFolder:WaitForChild("ChooseGender")
local showRaceEvent = remotesFolder:WaitForChild("ShowRace")
local raceAcceptedEvent = remotesFolder:WaitForChild("RaceAccepted")
local startCreatorEvent = remotesFolder:WaitForChild("StartCreator")
local stageReadyEvent = remotesFolder:WaitForChild("StageReady")

print("[Main] started")

-- Random generator for race rolls
local rng = Random.new()

-- Track players and their state
local clientReadyPlayers = {} -- {player -> true}
local introStarted = {} -- {player -> true}
local genderChosenPlayers = {} -- {player -> true} (to prevent re-choosing)
local raceAcceptedPlayers = {} -- {player -> true}
local raceReadyPlayers = {} -- {player -> true}
local creatorReadyPlayers = {} -- {player -> true}
local lastResync = {} -- {player -> os.clock() of last resend}

-- Roll a race with equal odds for all races
local function rollRace(profile)
	local race = Races.List[rng:NextInteger(1, #Races.List)]
	profile.race = race.Id
end

-- On player join
local function onPlayerAdded(player)
	print("[Main] waiting for client " .. player.Name)

	-- Destroy existing character
	if player.Character then
		player.Character:Destroy()
	end

	-- Start a timeout thread for ClientReady (15 seconds)
	task.delay(15, function()
		if player.Parent ~= nil and not clientReadyPlayers[player] then
			print("[Main] WARNING: ClientReady not received from " .. player.Name .. " after 15 seconds")
		end
	end)
end

-- On ClientReady from client
local function onClientReady(player)
	-- Accept only once per player
	if clientReadyPlayers[player] then
		return
	end
	clientReadyPlayers[player] = true

	-- Decide by profile stage
	local profile = PlayerData.Get(player)
	if not profile or player.Parent == nil then
		return
	end

	if profile._loadFailed and not game:GetService("RunService"):IsStudio() then
		player:Kick("We could not load your data. Please rejoin in a minute.")
		return
	end

	if profile.stage == "intro" then
		introStarted[player] = true
		startIntroEvent:FireClient(player)
		print("[Main] StartIntro fired to " .. player.Name)
	else
		print("[Main] waiting for StageReady from " .. player.Name)
	end
end

-- On IntroFinished from client
local function onIntroFinished(player)
	-- Accept only if intro was actually started for this player
	if not introStarted[player] then
		return
	end

	local profile = PlayerData.Get(player)
	if not profile or player.Parent == nil then
		return
	end
	if profile.stage ~= "intro" then
		return
	end

	introStarted[player] = nil

	-- Mark intro as done
	profile.introDone = true
	profile.stage = "race"

	print("[Main] IntroFinished from " .. player.Name .. " - moving to race stage")

	-- Fire race roll before saving
	if player.Parent == nil then
		return
	end
	startRaceRollEvent:FireClient(player, { gender = profile.gender, race = profile.race })

	-- Save after firing
	PlayerData.Save(player)
end

-- On StageReady from client
local function onStageReady(player, name)
	-- Handle race_resync first, before validation
	if name == "race_resync" then
		local profile = PlayerData.Get(player)
		if not profile or player.Parent == nil then
			return
		end
		if profile.stage == "race" and profile.race ~= nil then
			if not lastResync[player] or os.clock() - lastResync[player] > 3 then
				lastResync[player] = os.clock()
				showRaceEvent:FireClient(player, profile.race)
				print("[Main] ShowRace resent to " .. player.Name)
			end
		end
		return
	end

	-- Accept only "race" or "creator"
	if name ~= "race" and name ~= "creator" then
		return
	end

	local profile = PlayerData.Get(player)
	if not profile or player.Parent == nil then
		return
	end

	if name == "race" then
		-- Only once per player for race
		if raceReadyPlayers[player] then
			return
		end
		raceReadyPlayers[player] = true

		if profile.stage == "race" then
			-- Handle half-finished state: gender chosen but race not rolled
			if profile.gender ~= nil and profile.race == nil then
				rollRace(profile)
				PlayerData.Save(player)
				if not profile or player.Parent == nil then
					return
				end
			end
			startRaceRollEvent:FireClient(player, { gender = profile.gender, race = profile.race })
			print("[Main] StartRaceRoll fired to " .. player.Name)
		end
	elseif name == "creator" then
		-- Only once per player for creator
		if creatorReadyPlayers[player] then
			return
		end
		creatorReadyPlayers[player] = true

		if profile.stage == "creator" then
			startCreatorEvent:FireClient(player, { gender = profile.gender, race = profile.race })
			print("[Main] StartCreator fired to " .. player.Name)
		end
	end
end

-- On ChooseGender from client
local function onChooseGender(player, gender)
	local profile = PlayerData.Get(player)
	if not profile or player.Parent == nil then
		return
	end
	if profile._loadFailed then
		return
	end

	-- Validation: stage must be "race", gender must be nil, choice must be valid
	if profile.stage ~= "race" then
		return
	end
	if profile.gender ~= nil then
		return
	end
	if gender ~= "Male" and gender ~= "Female" then
		return
	end

	-- Only process once per player
	if genderChosenPlayers[player] then
		return
	end
	genderChosenPlayers[player] = true

	-- Set gender and roll race
	profile.gender = gender
	rollRace(profile)

	print("[Main] " .. player.Name .. " chose " .. gender .. ", rolled " .. Races.ById[profile.race].Name)

	-- Fire ShowRace before saving
	if player.Parent == nil then
		return
	end
	showRaceEvent:FireClient(player, profile.race)

	-- Save after firing
	PlayerData.Save(player)
end

-- On RaceAccepted from client
local function onRaceAccepted(player)
	local profile = PlayerData.Get(player)
	if not profile or player.Parent == nil then
		return
	end

	-- Validation: race must exist, stage must be "race"
	if not profile.race then
		return
	end
	if profile.stage ~= "race" then
		return
	end

	-- Only accept once per player
	if raceAcceptedPlayers[player] then
		return
	end
	raceAcceptedPlayers[player] = true

	-- Move to next stage
	profile.stage = "creator"

	local race = Races.ById[profile.race]
	print(
		"[Main] "
			.. player.Name
			.. " accepted race "
			.. (race and race.Name or profile.race)
			.. " - starting character creator"
	)

	-- Fire StartCreator before saving
	if player.Parent == nil then
		return
	end
	startCreatorEvent:FireClient(player, { gender = profile.gender, race = profile.race })

	-- Save after firing
	PlayerData.Save(player)
end

-- On player leaving
local function onPlayerRemoving(player)
	-- Clear all tracking tables
	clientReadyPlayers[player] = nil
	introStarted[player] = nil
	genderChosenPlayers[player] = nil
	raceAcceptedPlayers[player] = nil
	raceReadyPlayers[player] = nil
	creatorReadyPlayers[player] = nil
	lastResync[player] = nil
end

-- Setup listeners
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
clientReadyEvent.OnServerEvent:Connect(onClientReady)
introFinishedEvent.OnServerEvent:Connect(onIntroFinished)
stageReadyEvent.OnServerEvent:Connect(onStageReady)
chooseGenderEvent.OnServerEvent:Connect(onChooseGender)
raceAcceptedEvent.OnServerEvent:Connect(onRaceAccepted)

-- Handle players who rejoin during server startup
for _, player in pairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end
