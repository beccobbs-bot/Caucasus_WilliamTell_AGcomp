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

local MIN_RELEASE_ALT_FT = 4000
local FT_TO_METERS = 0.3048
local EXPORT_DIR = (lfs and lfs.writedir() or "") .. "Logs/"
local JSON_EXPORT_PATH = EXPORT_DIR .. "RangeSouth_Grades.json"
local CSV_EXPORT_PATH = EXPORT_DIR .. "RangeSouth_Grades.csv"

RangeSouth = RANGE:New("SouthRange")
	RangeSouth:SetRangeZone(ZONE:New("ZoneRangeSouth"))
	RangeSouth:SetScoreBombDistance(500) -- distance in meters
	--RangeSouth:AddBombingTargets( UNIT:FindByName("SouthTarget"), 30)
	RangeSouth:AddBombingTargets( SouthTarget, 30)
	RangeSouth:AddBombingTargets( bombCircleS, 30)
	RangeSouth:SetDefaultPlayerSmokeBomb(true)
	RangeSouth:SetRangeControl(250, "XmitSouth")
	RangeSouth:SetInstructorRadio(250, "XmitSouth")
	RangeSouth:SetMessageTimeDuration(20)
	RangeSouth:SetRangeRadius(5.0)  -- radius in km's
	--RangeSouth:SetSomkeTimeDelay(3) -- time delay in seconds to smoke impact point
	RangeSouth:TrackBombsON()
	RangeSouth:TrackMissilesOFF()
	RangeSouth:TrackRocketsOFF()
	RangeSouth:SetBombTargetSmokeColor(Red)
	RangeSouth:SetBombtrackThreshold(5)
	RangeSouth:SetAutosaveOn()
	--RangeSouth:DebugON()
RangeSouth:Start()

-- ---------------------------------------------------------------------------
-- 2. Separate grading table (qualifying drops only) + disqualified counter
-- ---------------------------------------------------------------------------
RangeSouthGrading = {
  range = "SouthRange",
  minReleaseAltFt = MIN_RELEASE_ALT_FT,
  disqualifiedCount = 0,
  pilots = {},   -- keyed by pilot/callsign: { drops, totalDistanceM, bestDistanceM, avgDistanceM, lastUpdate }
  history = {},  -- array of qualifying drop records
}

local BombReleaseAltFt = {}

local function EscapeJson(str)
  str = tostring(str or "")
  str = str:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n"):gsub("\r", "\\r")
  return str
end

local function EscapeCsv(val)
  local s = tostring(val or "")
  if s:find('[,"\n]') then
    return '"' .. s:gsub('"', '""') .. '"'
  end
  return s
end

local function ExportGradingFiles()
  if not io or not io.open then
    env.warning("[RangeSouthGrading] io.open unavailable; check MissionScripting.lua sanitization.")
    return false
  end

  -- Export JSON
  local jsonLines = {
    "{",
    string.format('  "range": "%s",', EscapeJson(RangeSouthGrading.range)),
    string.format('  "minReleaseAltFt": %d,', RangeSouthGrading.minReleaseAltFt),
    string.format('  "disqualifiedCount": %d,', RangeSouthGrading.disqualifiedCount),
    string.format('  "exportedAt": %.2f,', timer.getTime()),
    '  "pilots": {',
  }

  local pilotKeys = {}
  for k in pairs(RangeSouthGrading.pilots) do
    table.insert(pilotKeys, k)
  end
  table.sort(pilotKeys)

  for i, name in ipairs(pilotKeys) do
    local p = RangeSouthGrading.pilots[name]
    local comma = (i < #pilotKeys) and "," or ""
    table.insert(jsonLines, string.format(
      '    "%s": {"drops": %d, "bestDistanceM": %.2f, "avgDistanceM": %.2f, "lastUpdate": %.2f}%s',
      EscapeJson(name), p.drops, p.bestDistanceM, p.avgDistanceM, p.lastUpdate, comma
    ))
  end

  table.insert(jsonLines, "  },")
  table.insert(jsonLines, '  "qualifiedDrops": [')

  for i, d in ipairs(RangeSouthGrading.history) do
    local comma = (i < #RangeSouthGrading.history) and "," or ""
    table.insert(jsonLines, string.format(
      '    {"time": %.2f, "pilot": "%s", "target": "%s", "distanceM": %.2f, "releaseAltFt": %.1f, "weapon": "%s"}%s',
      d.time, EscapeJson(d.pilot), EscapeJson(d.target), d.distanceM, d.releaseAltFt, EscapeJson(d.weapon), comma
    ))
  end

  table.insert(jsonLines, "  ]")
  table.insert(jsonLines, "}")

  local jf, jerr = io.open(JSON_EXPORT_PATH, "w")
  if jf then
    jf:write(table.concat(jsonLines, "\n"))
    jf:close()
  else
    env.warning("[RangeSouthGrading] Failed JSON export: " .. tostring(jerr))
  end

  -- Export CSV (qualified drops only)
  local csvLines = { "time_s,pilot,target,distance_m,release_alt_ft_agl,weapon" }
  for _, d in ipairs(RangeSouthGrading.history) do
    table.insert(csvLines, table.concat({
      string.format("%.2f", d.time),
      EscapeCsv(d.pilot),
      EscapeCsv(d.target),
      string.format("%.2f", d.distanceM),
      string.format("%.1f", d.releaseAltFt),
      EscapeCsv(d.weapon),
    }, ","))
  end

  local cf, cerr = io.open(CSV_EXPORT_PATH, "w")
  if cf then
    cf:write(table.concat(csvLines, "\n") .. "\n")
    cf:close()
  else
    env.warning("[RangeSouthGrading] Failed CSV export: " .. tostring(cerr))
  end

  return true
end

local function RecordQualifiedDrop(pilotName, targetName, distanceM, releaseAltFt, weaponName)
  local now = timer.getTime()

  table.insert(RangeSouthGrading.history, {
    time = now,
    pilot = pilotName,
    target = targetName,
    distanceM = distanceM,
    releaseAltFt = releaseAltFt,
    weapon = weaponName,
  })

  local p = RangeSouthGrading.pilots[pilotName]
  if not p then
    p = {
      drops = 0,
      totalDistanceM = 0,
      bestDistanceM = distanceM,
      avgDistanceM = distanceM,
      lastUpdate = now,
    }
    RangeSouthGrading.pilots[pilotName] = p
  end

  p.drops = p.drops + 1
  p.totalDistanceM = p.totalDistanceM + distanceM
  if distanceM < p.bestDistanceM then
    p.bestDistanceM = distanceM
  end
  p.avgDistanceM = p.totalDistanceM / p.drops
  p.lastUpdate = now

  ExportGradingFiles()
end

-- ---------------------------------------------------------------------------
-- 3. Capture release altitude AGL on ordnance release
-- ---------------------------------------------------------------------------
local ShotWatcher = EVENTHANDLER:New()
ShotWatcher:HandleEvent(EVENTS.Shot)

function ShotWatcher:OnEventShot(EventData)
  if not EventData or not EventData.IniDCSUnit or not EventData.Weapon then
    return
  end

  local unit = UNIT:Find(EventData.IniDCSUnit)
  if not unit or not unit:IsAlive() then
    return
  end

  local altAGL_m = unit:GetAltitude(false)
  if not altAGL_m then
    return
  end

  local record = {
    alt_ft = altAGL_m / FT_TO_METERS,
    player = unit:GetPlayerName() or unit:GetName(),
    weapon = EventData.Weapon:getTypeName() or "Unknown",
    time = timer.getTime(),
  }

  local weaponId = EventData.Weapon.getID and EventData.Weapon:getID() or nil
  if weaponId then
    BombReleaseAltFt[weaponId] = record
  end
  BombReleaseAltFt[unit:GetName()] = record
end

-- ---------------------------------------------------------------------------
-- 4. Gate impacts: disqualify < 4000 ft AGL; grade only valid drops
-- ---------------------------------------------------------------------------
function RangeSouth:OnAfterImpact(From, Event, To, Result)
  if not Result then
    return
  end

  local playerName = Result.player or (Result.unit and Result.unit:GetName()) or "Unknown"
  local targetName = Result.name or "Target"
  local distanceM = tonumber(Result.distance) or 0
  local weaponId = Result.weaponId

  local releaseRecord = (weaponId and BombReleaseAltFt[weaponId])
    or (Result.unit and BombReleaseAltFt[Result.unit:GetName()])

  local releaseAltFt = releaseRecord and releaseRecord.alt_ft or nil
  local weaponName = (releaseRecord and releaseRecord.weapon) or Result.weapon or "Bomb"

  if releaseAltFt and releaseAltFt < MIN_RELEASE_ALT_FT then
    RangeSouthGrading.disqualifiedCount = RangeSouthGrading.disqualifiedCount + 1
    local msg = string.format(
      "%s: Bomb DISQUALIFIED (not graded) — released at %.0f ft AGL (min %d ft).",
      playerName,
      releaseAltFt,
      MIN_RELEASE_ALT_FT
    )
    MESSAGE:New(msg, 15, "RangeSouth"):ToAll()
  else
    RecordQualifiedDrop(
      playerName,
      targetName,
      distanceM,
      releaseAltFt or MIN_RELEASE_ALT_FT,
      weaponName
    )
  end

  if weaponId then
    BombReleaseAltFt[weaponId] = nil
  end
end