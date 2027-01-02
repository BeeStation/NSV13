/mob/living/carbon/human/ai_boarder/solgov/armored
	outfit = /datum/outfit/solgov/knpc/armored
	faction = list("solgovprivate")
	taunts = list(
		"How dare you, traitors.",
		"Not one step further.",
		"You can't outrun the law",
		"For Luna!",
		"Treason is unforgivable"
	)
	knpc_traits = KNPC_IS_MARTIAL_ARTIST | KNPC_IS_DODGER | KNPC_IS_MERCIFUL | KNPC_IS_AREA_SPECIFIC

/mob/living/carbon/human/ai_boarder/solgov/armored/Initialize(mapload)
	. = ..()
	set_species(pick(/datum/species/human/felinid, /datum/species/human, /datum/species/ethereal, /datum/species/ipc, /datum/species/oozeling, /datum/species/lizard, /datum/species/moth))
	randomize_human(src)

/mob/living/carbon/human/ai_boarder/solgov/armored/marine
	outfit = /datum/outfit/solgov/knpc/armored/marine

/mob/living/carbon/human/ai_boarder/solgov/officer/armored/
	outfit = /datum/outfit/solgov/knpc/officer/armor
	knpc_traits = KNPC_IS_MARTIAL_ARTIST | KNPC_IS_DODGER | KNPC_IS_MERCIFUL | KNPC_IS_AREA_SPECIFIC | KNPC_IS_DOOR_HACKER

/mob/living/carbon/human/ai_boarder/solgov/officer
	outfit = /datum/outfit/solgov/knpc/officer
	faction = list("solgovprivate")
	taunts = list(
		"Who- STOP THEM!.",
		"You've gone too far.",
		"You've crossed the line",
		"For Luna!",
		"Treason is unforgivable"
	)
	knpc_traits = KNPC_IS_MARTIAL_ARTIST | KNPC_IS_DODGER | KNPC_IS_MERCIFUL | KNPC_IS_AREA_SPECIFIC | KNPC_IS_DOOR_HACKER

/mob/living/carbon/human/ai_boarder/solgov/officer/Initialize(mapload)
	. = ..()
	set_species(pick(/datum/species/human, /datum/species/lizard))
	randomize_human(src)

/datum/outfit/solgov/knpc/armored
	name = "Solgov redshirt - Balistic Laser (KNPC)"
	uniform = /obj/item/clothing/under/ship/solgov/engsec
	accessory = /obj/item/clothing/accessory/solgov_jacket/engsec
	suit = /obj/item/clothing/suit/armor/bulletproof
	gloves = /obj/item/clothing/gloves/combat
	id = /obj/item/card/id/job/security_officer
	l_pocket = /obj/item/ammo_box/magazine/recharge
	r_pocket = /obj/item/ammo_box/magazine/recharge
	l_hand = /obj/item/gun/ballistic/automatic/laser
	can_be_admin_equipped = FALSE // This presents problems

/datum/outfit/solgov/knpc
	name = "Solgov midshipman - Laser gun (KNPC)"
	uniform = /obj/item/clothing/under/ship/solgov
	accessory = /obj/item/clothing/accessory/solgov_jacket
	shoes = /obj/item/clothing/shoes/combat
	ears = /obj/item/radio/headset/headset_sec
	id = /obj/item/card/id/job/assistant
	back = /obj/item/storage/backpack/satchel/leather
	l_hand = /obj/item/gun/energy/laser/retro
	can_be_admin_equipped = FALSE // This presents problems

/datum/outfit/solgov/knpc/officer
	name = "Solgov officer - PTSD (KNPC)"
	uniform = /obj/item/clothing/under/ship/solgov/command
	accessory = /obj/item/clothing/accessory/solgov_jacket/command
	belt = /obj/item/clothing/belt/shielded
	gloves = /obj/item/clothing/gloves/combat
	head = /obj/item/clothing/head/beret/durathread
	ears = /obj/item/radio/headset/headset_bridge
	id = /obj/item/card/id/job/bridge_staff
	l_hand = /obj/item/gun/energy/e_gun/mini/heads

/datum/outfit/solgov/knpc/officer/armor
	name = "Solgov officer(armored) - AEG (KNPC)"
	suit = /obj/item/clothing/suit/armor/bulletproof
	l_hand = /obj/item/gun/energy/e_gun/nuclear/pin

/datum/outfit/solgov/knpc/armored/marine
	name = "Solgov marine - tactical egun (KNPC)"
	uniform = /obj/item/clothing/under/ship/solgov/engsec
	accessory = /obj/item/clothing/accessory/solgov_jacket/engsec
	suit = /obj/item/clothing/suit/space/hardsuit/swat/solgov
	head = /obj/item/clothing/head/helmet/space/hardsuit/swat/solgov
	gloves = /obj/item/clothing/gloves/combat
	id = /obj/item/card/id/job/security_officer
	l_pocket = /obj/item/gun/energy/laser/retro
	r_pocket = /obj/item/gun/energy/laser/retro
	l_hand = /obj/item/gun/energy/e_gun/stun
	can_be_admin_equipped = FALSE // This presents problems

/datum/outfit/solgov/knpc/armored/marine/boss
	name = "Solgov marine - heavy (KNPC)"
	belt = /obj/item/clothing/belt/shielded
//	back = /obj/item/minigunpack
	l_hand = /obj/item/gun/energy/laser/captain/scattershot

