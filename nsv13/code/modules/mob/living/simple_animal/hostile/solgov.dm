/mob/living/simple_animal/hostile/redshirt
	name = "\improper Goverment of Sol Security Officer"
	desc = "An officer part of Solgov's onboard security force, they seem rather unpleased to meet you."
	icon = 'icons/mob/simple_human.dmi'
	icon_state = "solgov"
	icon_living = "solgov"
	deathmessage = "seizes up and falls limp, their weapon falling to the ground in smoking ruins"
	loot = list(/obj/effect/mob_spawn/human/corpse/redshirt)
	speak = list("Freeze!", "You are trespassing on a Solar Goverment vessel", "Weapons set to kill", "Just you wait and see")
	projectiletype = /obj/item/projectile/beam/laser
	projectilesound = 'sound/weapons/laser.ogg'
	ranged = 1
	retreat_distance = 3
	minimum_distance = 5
	icon_dead = null
	icon_gib = "syndicate_gib"
	del_on_death = TRUE
	mob_biotypes = list(MOB_ORGANIC, MOB_HUMANOID)
	speak_chance = 12
	turns_per_move = 5
	response_help = "pokes"
	response_disarm = "shoves"
	response_harm = "hits"
	speed = 0
	stat_attack = UNCONSCIOUS
	robust_searching = 0
	maxHealth = 100
	health = 100
	melee_damage = 12
	attacktext = "punches"
	attack_sound = 'sound/weapons/punch1.ogg'
	a_intent = INTENT_HARM
	atmos_requirements = list("min_oxy" = 5, "max_oxy" = 0, "min_tox" = 0, "max_tox" = 1, "min_co2" = 0, "max_co2" = 5, "min_n2" = 0, "max_n2" = 0)
	unsuitable_atmos_damage = 15
	faction = list("solgovprivate")
	status_flags = CANPUSH | CANUNCONSCIOUS | CANSTUN | CANKNOCKDOWN
	do_footstep = TRUE
	check_friendly_fire = 1
	vision_range = 11
	dodging = 1
	dextrous = TRUE


/mob/living/simple_animal/hostile/redshirt/Aggro()
	..()
	summon_backup(60)
	say("Boarders on Deck 2!")

/mob/living/simple_animal/hostile/redshirt/rocksfall
	name = "\improper Solgov Marine"
	icon = 'nsv13/icons/mob/simple_human.dmi'
	icon_state = "solgov_marine"
	icon_living = "solgov_marine"
	unsuitable_atmos_damage = 0
	maxHealth = 250
	health = 250
	rapid = 3


