-- Remotes setup and waiter for the client.
local Remotes = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Server creates the remotes folder and events if they don't exist
function Remotes.Init()
	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotesFolder then
		remotesFolder = Instance.new("Folder")
		remotesFolder.Name = "Remotes"
		remotesFolder.Parent = ReplicatedStorage
	end

	if not remotesFolder:FindFirstChild("StartIntro") then
		local startIntro = Instance.new("RemoteEvent")
		startIntro.Name = "StartIntro"
		startIntro.Parent = remotesFolder
	end

	if not remotesFolder:FindFirstChild("IntroFinished") then
		local introFinished = Instance.new("RemoteEvent")
		introFinished.Name = "IntroFinished"
		introFinished.Parent = remotesFolder
	end

	if not remotesFolder:FindFirstChild("ClientReady") then
		local clientReady = Instance.new("RemoteEvent")
		clientReady.Name = "ClientReady"
		clientReady.Parent = remotesFolder
	end

	if not remotesFolder:FindFirstChild("StartRaceRoll") then
		local startRaceRoll = Instance.new("RemoteEvent")
		startRaceRoll.Name = "StartRaceRoll"
		startRaceRoll.Parent = remotesFolder
	end

	if not remotesFolder:FindFirstChild("ChooseGender") then
		local chooseGender = Instance.new("RemoteEvent")
		chooseGender.Name = "ChooseGender"
		chooseGender.Parent = remotesFolder
	end

	if not remotesFolder:FindFirstChild("ShowRace") then
		local showRace = Instance.new("RemoteEvent")
		showRace.Name = "ShowRace"
		showRace.Parent = remotesFolder
	end

	if not remotesFolder:FindFirstChild("RaceAccepted") then
		local raceAccepted = Instance.new("RemoteEvent")
		raceAccepted.Name = "RaceAccepted"
		raceAccepted.Parent = remotesFolder
	end

	if not remotesFolder:FindFirstChild("StartCreator") then
		local startCreator = Instance.new("RemoteEvent")
		startCreator.Name = "StartCreator"
		startCreator.Parent = remotesFolder
	end

	if not remotesFolder:FindFirstChild("StageReady") then
		local stageReady = Instance.new("RemoteEvent")
		stageReady.Name = "StageReady"
		stageReady.Parent = remotesFolder
	end
end

-- Client waits for remotes to exist and returns them
function Remotes.WaitForRemotes()
	local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
	local startIntro = remotesFolder:WaitForChild("StartIntro")
	local introFinished = remotesFolder:WaitForChild("IntroFinished")
	local clientReady = remotesFolder:WaitForChild("ClientReady")
	local startRaceRoll = remotesFolder:WaitForChild("StartRaceRoll")
	local chooseGender = remotesFolder:WaitForChild("ChooseGender")
	local showRace = remotesFolder:WaitForChild("ShowRace")
	local raceAccepted = remotesFolder:WaitForChild("RaceAccepted")
	local startCreator = remotesFolder:WaitForChild("StartCreator")
	return startIntro, introFinished, clientReady, startRaceRoll, chooseGender, showRace, raceAccepted, startCreator
end

-- Get one remote by name and wait for it
function Remotes.Get(name)
	local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
	return remotesFolder:WaitForChild(name)
end

return Remotes
