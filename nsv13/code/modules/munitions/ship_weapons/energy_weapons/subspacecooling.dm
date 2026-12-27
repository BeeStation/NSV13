/obj/machinery/cooling
	name = "subspace unit"
	desc = "A subspace unit."
	icon = 'nsv13/icons/obj/subspace.dmi'
	icon_state = "cooler"
	bound_width = 32
	pixel_x = 0
	pixel_y = 0
	idle_power_usage =  2000
	var/obj/machinery/ship_weapon/energy/parent
	var/on = FALSE
	density = TRUE
	max_integrity = 200
	integrity_failure = 50

/obj/machinery/cooling/cooler
	name = "subspace cooling unit"
	desc = "A cooling unit that dumps the massive amounts of heat energy weapons generate into subspace."
	circuit = /obj/item/circuitboard/machine/cooling



/obj/machinery/cooling/Destroy()
	if(parent)
		parent.cooling -= src
	. = ..()

/obj/machinery/cooling/on_deconstruction()
	if(parent)
		parent.cooling -= src
	return

/obj/machinery/cooling/attack_hand(mob/user)
	. = ..()
	if(panel_open)
		to_chat(user, "<span class='notice'>You must turn close the panel on [src] before turning it on.</span>")
		return
	to_chat(user, "<span class='notice'>You press [src]'s power button.</span>")
	on = !on
	update_icon()

/obj/machinery/cooling/examine()
	. = ..()
	if(on)
		. += "The power is on"

	if(!on)
		. += "The power is off"

	if(parent)
		. += "The thermal transcever is linked"

	if(!parent)
		. += "The thermal transcever is waiting for pairing"

/*
/obj/machinery/cooling/update_icon()
	cut_overlays()
	if(panel_open)
		icon_state = "smes-o"
	if(on && parent)
		add_overlay("smes-op1")
	if(on)
		add_overlay("smes-oc1")
	else
		add_overlay("smes-op0")
*/

/obj/machinery/cooling/multitool_act(mob/living/user, obj/item/multitool/I)
	if(!multitool_check_buffer(user, I))
		return
	var/obj/item/multitool/muti = I

	if(istype(muti.buffer, /obj/machinery/ship_weapon/energy))
		if(get_area(muti.buffer) != get_area(src))
			to_chat(user, "<font color = #666633>-% Cannot link machines across power zones. %-</font color>")
			return

		if(parent)
			parent.cooling -= src
			parent = null
		parent = muti.buffer
		.=TRUE
		parent.cooling |= src
		to_chat(user, "<font color = #666633>-% Successfully linked [muti.buffer] with [src] %-</font color>")
		if(length(parent.cooling) >= 11)
			var/E = pick(parent.cooling)
			explosion(get_turf(E), 0, 1, 3, 5, flame_range = 4)
			return

		return


/obj/machinery/cooling/storage
	name = "subspace heatsink unit"
	desc = "A cooling unit that stores the massive amounts of heat energy weapons generate in subspace."
	icon_state = "storage"
	circuit = /obj/item/circuitboard/machine/cooling/storage

/obj/machinery/cooling/loader
	name = "High energy Fusebox"
	desc = "temp"
	circuit = /obj/item/circuitboard/machine/cooling/loader
	var/obj/item/ship_weapon/ammunition/fuse/fuse


/obj/machinery/cooling/loader/MouseDrop_T(atom/movable/held, mob/user)
	if(istype(held, /obj/item/ship_weapon/ammunition/fuse))
		var/obj/item/ship_weapon/ammunition/fuse/heldfuse = held
		if(fuse)
			balloon_alert(user, "[src] already has a fuse.")
		else
/*			if(heldfuse.maxcharge < hitcost)
				balloon_alert(user, "[src] requires a higher capacity power cell.")
				return*/
			if(!user.transferItemToLoc(held, src))
				return
			fuse = heldfuse
			balloon_alert(user, "You insert the fuse.")
			update_icon()
	else
		balloon_alert(user, "You need to use a fuse.")
		return ..()


/obj/item/stock_parts/heatsink
	name = "heatsink"
	desc = "A heavy duty heatsink used in certain devices."
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "matter_bin"  //todo
	materials = list(/datum/material/bluespace=2000, /datum/material/copper=30000, /datum/material/iron=1000)
	w_class = WEIGHT_CLASS_BULKY


/obj/item/stock_parts/lens
	name = "Quantum Lens"
	desc = "A fragile advanced quantum entangled lens assembly used in energy weapons."
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "ansible_crystal"  //todo
	materials = list(/datum/material/bluespace=5000)
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 20

/obj/item/stock_parts/lens/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	if(!.) //if the bottle wasn't caught
		smash(hit_atom, throwingdatum?.thrower)

/obj/item/stock_parts/lens/proc/smash(atom/target, mob/thrower)
	if(QDELING(src) || !target)		//Invalid loc
		return
	playsound(src, "shatter", 70, 1)
	qdel(src)
	target.Bumped()

/obj/item/stock_parts/lens/bullet_act(obj/item/projectile/P)
	. = ..()
	if(!(P.nodamage) && P.damage_type == BRUTE && !QDELETED(src))
		var/atom/T = get_turf(src)
		smash(T)
		return


/obj/item/disk/design_disk/laser_lens
	name = "SolGov Quantum Lens Manufacturing Technology Disk"
	desc = "This disk is the property of SolGov, unlawful use of the data contained on this disk is prohibited."
	icon_state = "datadisk2"
	max_blueprints = 1

/obj/item/disk/design_disk/laser_lens/Initialize(mapload)
	. = ..()
	var/datum/design/laser_lens/A = new
	blueprints[1] = A

/obj/item/ship_weapon/ammunition/fuse
	name = "fuse assembly"
	desc = "temp"
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "matter_bin"
	density = TRUE
	climbable = TRUE //No shenanigans
	w_class = WEIGHT_CLASS_GIGANTIC
	move_resist = MOVE_FORCE_EXTREMELY_STRONG
	interaction_flags_item = 0 // -INTERACT_ITEM_ATTACK_HAND_PICKUP
	var/state = 0
	var/obj/item/stack/sheet/fusemat = null
	var/obj/item/stack/sheet/glass/glass = null


/obj/item/ship_weapon/ammunition/fuse/attackby(obj/item/held, mob/user, params)
	add_fingerprint(user)
	if(istype(held, /obj/item/stack/sheet/glass))
		var/obj/item/stack/sheet/glass/pane = held
		if(state == 0)
			to_chat(user, "<span class='notice'>You start adding [held] to [src]...</span>")
			if(!do_after(user, 2 SECONDS, target=src))
				return
			to_chat(user, "<span class='notice'>You add [held] to [src].</span>")
			glass = held
			state = 1
			update_icon()
			held.forceMove(src)
		return TRUE



/obj/machinery/cooling/obj_break(damage_flag)
	.=..()
	if(!(machine_stat & BROKEN))
		set_machine_stat(machine_stat | BROKEN)
		SEND_SIGNAL(src, COMSIG_MACHINERY_BROKEN, damage_flag)
		update_icon()
		return TRUE



/obj/machinery/cooling/attackby(obj/item/W, mob/user, params)
	if(W.tool_behaviour == TOOL_SCREWDRIVER)
		W.play_tool_sound(src, 100)
		panel_open = !panel_open
		if(panel_open)
			to_chat(user, "<span class='notice'>You open the panel and expose the wiring.</span>")
		else
			to_chat(user, "<span class='notice'>You close the panel.</span>")
	else if(istype(W, /obj/item/stack/cable_coil) && (machine_stat & BROKEN) && panel_open)
		var/obj/item/stack/cable_coil/coil = W
		if (coil.get_amount() < 1)
			to_chat(user, "<span class='warning'>You need one length of cable to repair [src]!</span>")
			return
		to_chat(user, "<span class='notice'>You begin to replace the wires...</span>")
		if(do_after(user, 30, target = src))
			if(coil.get_amount() < 1)
				return
			coil.use(1)
			obj_integrity = max_integrity
			set_machine_stat(machine_stat & ~BROKEN)
			to_chat(user, "<span class='notice'>You repair \the [src].</span>")
			update_icon()

	else if(W.tool_behaviour == TOOL_WRENCH)
		if(!anchored && !isinspace())
			W.play_tool_sound(src, 100)
			to_chat(user, "<span class='notice'>You secure \the [src] to the floor!</span>")
			setAnchored(TRUE)
		else if(anchored)
			W.play_tool_sound(src, 100)
			to_chat(user, "<span class='notice'>You unsecure \the [src] from the floor!</span>")
			if(on)
				to_chat(user, "<span class='notice'>\The [src] shuts off!</span>")
				on = 0
			setAnchored(FALSE)
	else if(W.tool_behaviour == TOOL_CROWBAR)
		return

	else
		return ..()

/obj/machinery/cooling/crowbar_act(mob/living/user, obj/item/tool)
	if(!default_deconstruction_crowbar(tool))
		return ..()
