/area/nsv/boarding_pod
	name = "Syndicate Boarding Pod"
	icon_state = "syndie-ship"
	requires_power = FALSE

//Legacy areas.
/area/ruin/powered/nsv13/prisonship
	name = "Syndicate prison ship"


/area/ruin/powered/nsv13/trooptransport
	name = "Syndicate troop transport"


/area/ruin/powered/nsv13/gunship
	name = "Syndicate corvette"


/area/ruin/powered/nsv13/yacht
	name = "Luxury yacht"

//Use this area on your boarding maps.
/area/ruin/powered/nsv13/boarding_interior
	name = "Boarding Interior Map"
	requires_power = FALSE
	dynamic_lighting = DYNAMIC_LIGHTING_FORCED
	has_gravity = STANDARD_GRAVITY
	always_unpowered = FALSE

/area/ruin/unpowered/boarding_interior
	name = "Boarding Interior Map (Requires Power)"
	dynamic_lighting = DYNAMIC_LIGHTING_FORCED
	has_gravity = STANDARD_GRAVITY

/area/ruin/powered/nsv13/boarding_interior/noteleport
	name = "Boarding Interior Map(No Teleportation)"
	teleport_restriction = TELEPORT_ALLOW_NONE
	clockwork_warp_allowed = FALSE // Can servants warp into this area from Reebe?
	clockwork_warp_fail = "A hum of techological power lingers at the edges of your senses, unspoken threat gathering, attempting to teleport here would be a very bad idea."
	ambient_buzz = 'nsv13/sound/ambience/bridge.ogg'
