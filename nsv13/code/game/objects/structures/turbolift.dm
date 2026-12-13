/obj/structure/spawner/turbolift
	name = "Turbolift"
	desc = "A high-speed lift that leads elsewhere in the ship, and constantly brings in new security officers."

	icon = 'icons/obj/turbolift_door.dmi'
	icon_state = "closed"

	faction = list("solgovprivate")
	max_mobs = 3
	max_integrity = 1000
	spawn_text = "walks out of the"
	mob_types = list(/mob/living/simple_animal/hostile/redshirt, /mob/living/simple_animal/hostile/redshirt/rocksfall)
	density = TRUE
	opacity = 1
	move_resist=INFINITY // lol no
	anchored = TRUE
	resistance_flags = INDESTRUCTIBLE | UNACIDABLE | FIRE_PROOF | LAVA_PROOF
	spawn_time = 1000

/*
/obj/structure/spawner/turbolift/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/structure/spawner/turbolift/process(delta_time)
	if(spawn_time >= 100)
		spawn_time -= 1
		return
	else
		STOP_PROCESSING(SSobj, src)
*/
