---@meta _
---@diagnostic disable: lowercase-global

-- Register the Thomas the Tank Engine animation in Melinoe_1Base_VFX.sjson
local vfxFile = rom.path.combine(rom.paths.Content, "Game/Animations/Melinoe_1Base_VFX.sjson")
sjson.hook(vfxFile, function(data)
	table.insert(data.Animations, {
		Name = "ThomasTheTrain",
		FilePath = "thomas\\GR2\\thomas",
		GroupName = "Standing",
		StartFrame = 1,
		EndFrame = 1,
		NumFrames = 1,
		Duration = 1.0,
		Loop = true,
		Scale = 0.5,
		OffsetY = -40,
		SortMode = "Id",
		ColorFromOwner = "Ignore",
		ScaleFromOwner = "Ignore",
		AngleFromOwner = "Ignore",
	})
	return data
end)

local thomasObjectId = nil
local isCurrentlyThomas = false
local monitorThreadActive = false

local function SpawnThomasObject(heroId)
	if thomasObjectId ~= nil and IsAlive({ Id = thomasObjectId }) then
		return thomasObjectId
	end
	thomasObjectId = SpawnObstacle({
		Name = "BlankObstacle",
		Group = "Standing",
		DestinationId = heroId,
		TriggerOnSpawn = false,
	})
	Attach({ Id = thomasObjectId, DestinationId = heroId })
	SetAnimation({ Name = "ThomasTheTrain", DestinationId = thomasObjectId })
	return thomasObjectId
end

local function DestroyThomasObject()
	if thomasObjectId ~= nil then
		if IsAlive({ Id = thomasObjectId }) then
			StopAnimation({ Name = "ThomasTheTrain", DestinationId = thomasObjectId, PreventChain = true })
			Destroy({ Id = thomasObjectId })
		end
		thomasObjectId = nil
	end
end

local function SetThomasAppearance(heroId, enable)
	if enable then
		SetAlpha({ Id = heroId, Fraction = 0, Duration = 0 })
		SpawnThomasObject(heroId)
	elseif isCurrentlyThomas then
		DestroyThomasObject()
		SetAlpha({ Id = heroId, Fraction = 1, Duration = 0.05 })
	end
	isCurrentlyThomas = enable
end

local function MonitorMelinoeSprinting()
	if monitorThreadActive then
		return
	end
	monitorThreadActive = true

	while true do
		wait(0.02)
		if CurrentRun ~= nil and CurrentRun.Hero ~= nil and CurrentRun.Hero.ObjectId ~= nil then
			local heroId = CurrentRun.Hero.ObjectId
			if IsAlive({ Id = heroId }) then
				local isSprinting = (SessionMapState ~= nil and SessionMapState.SprintActive) == true
				SetThomasAppearance(heroId, isSprinting)
			else
				DestroyThomasObject()
				isCurrentlyThomas = false
			end
		else
			DestroyThomasObject()
			isCurrentlyThomas = false
		end
	end
end

modutil.mod.Path.Wrap("SetupHeroObject", function(base, ...)
	LoadPackages({ Names = { "thomas" } })
	local result = base(...)
	DestroyThomasObject()
	isCurrentlyThomas = false
	thread(MonitorMelinoeSprinting)
	return result
end)
