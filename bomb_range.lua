-- _SETTINGS:SetPlayerMenuOff()

-- Create a new missile trainer object.
--fox=FOX:New()
--fox:SetDefaultLaunchAlerts(false)
--fox:SetDefaultLaunchMarks(false)
--fox:SetDisableF10Menu(true)
--fox:SetExplosionDistance(100)
-- fox:SetExplosionDistanceBigMissiles(200)
-- fox:Start()

-- Bomb Range Caucasus
--local bombCircleN = {NorthTarget}


-- RangeNorth = RANGE:New("NorthRange (with custom objects)")
	--RangeNorth:SetRangeZone(ZONE:New("ZoneRangeNorth"))
	--RangeNorth:SetScoreBombDistance(200)
	--RangeNorth:AddBombingTargets( bombCircleN, 30)
	--RangeNorth:SetDefaultPlayerSmokeBomb(false)
	--RangeNorth:SetRangeControl(260, XmitNorth)
	--RangeNorth:SetInstructorRadio(260, XmitNorth )
	--RangeNorth:SetMessageTimeDuration(20)
	--RangeNorth:SetRangeRadius(2.5)  -- radius in km's
	--RangeNorth:SetScoreBombDistance(500) -- distance in meters
	----RangeNorth:SetSomkeTimeDelay(3) -- time delay in seconds to smoke impact point
	--RangeNorth:TrackBombsON()
	--RangeNorth:TrackMissilesOFF()
	--RangeNorth:TrackRocketsOFF()
	--RangeNorth:SetBombTargetSmokeColor(Red)
	--RangeNorth:SetBombtrackThreshold(5)  
	-- --RangeNorth:SetAutosave()
	--RangeNorth:DebugON()
-- RangeNorth:Start()

-- in example it was an infantry GROUP/UNIT local name = {"a","b","c"}
local bombCircleS = {"SouthTarget"}

RangeSouth = RANGE:New("SouthRange")
	RangeSouth:SetRangeZone(ZONE:New("ZoneRangeSouth"))
	RangeSouth:SetScoreBombDistance(200)
	--RangeSouth:AddBombingTargets( UNIT:FindByName("SouthTarget"), 30)
	--RangeSouth:AddBombingTargets( SouthTarget, 30)
	RangeSouth:AddBombingTargets( bombCircleS, 30)
	RangeSouth:SetDefaultPlayerSmokeBomb(false)
	RangeSouth:SetRangeControl(250, "XmitSouth")
	RangeSouth:SetInstructorRadio(250, "XmitSouth")
	RangeSouth:SetMessageTimeDuration(20)
	RangeSouth:SetRangeRadius(2.5)  -- radius in km's
	RangeSouth:SetScoreBombDistance(500) -- distance in meters
	--RangeSouth:SetSomkeTimeDelay(3) -- time delay in seconds to smoke impact point
	RangeSouth:TrackBombsON()
	RangeSouth:TrackMissilesOFF()
	RangeSouth:TrackRocketsOFF()
	RangeSouth:SetBombTargetSmokeColor(Yellow)
	RangeSouth:SetBombtrackThreshold(5)
	RangeSouth:SetAutosaveOn()
	--RangeSouth:DebugON()
RangeSouth:Start()