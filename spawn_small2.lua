




Spawn_Vehicle_2 = SPAWN:New( "Spawn Vehicle 2" )  -- (SpawnTemplatePrefix [ name of group in ME ] )
  :InitLimit( 20, 600 )  -- (MaxUnitsAlive, MaxGroups )
  :InitArray(200, 20 , -8,-10 )   -- (angle, width, deltaX, deltaY ) 
  --:InitRandomizeRoute( 1, 3, 2000 ) -- Randomize route starting from point 1 till point 3, with a radius of 200 meters around each point.
  :SpawnScheduled( 5, 0.5, true )  -- (SpawnTime-seconds, SpawnVariation-[0-1] , 1stGroupWithDelay-boolean )
  


  




