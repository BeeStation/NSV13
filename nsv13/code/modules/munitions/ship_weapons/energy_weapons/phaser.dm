#define STATE_OVERLOAD 2
#define STATE_VENTING 1
#define STATE_NOTHING 0
#define DELTA 1
#define PHI 2
#define OMEGA 3
//#define STATE(ACTIVE) 1
//#define STATE(INACTIVE) 0 dunno how to adapt somem of these things right now

/obj/machinery/ship_weapon/energy
	name = "burst phaser MK2"
	desc = "A coaxial laser system, capable of firing controlled laser bursts at a target."
	icon ='nsv13/icons/obj/energy_weapons.dmi'
	icon_state = "phase_cannon"
	ammo_type = /obj/item/ship_weapon/ammunition/railgun_ammo
	circuit = /obj/item/circuitboard/machine/burst_phaser
	bound_width = 64
	pixel_x = -32
	pixel_y = -32
	maintainable = FALSE //Laser do shoot good and reliably.
	safety = FALSE //Ready to go right from the start.
	idle_power_usage =  2500
	var/active = FALSE
	var/charge = 0
	var/charge_rate = 400000 //How quickly do we charge?
	var/charge_per_shot = 660000 //How much power per shot do we have to use?
	var/max_charge = 3300000 //5 shots before it has to recharge.
	var/power_modifier = 0 //Power youre inputting into this thing.
	var/power_modifier_cap = 8 //Which means that your guns are spitting bursts that do 120? damage.
	weapon_datum_type = /datum/overmap_ship_weapon/burst_phaser
	var/static_charge = FALSE //Controls whether power and energy cost scale with power modifier. True = no scaling
	var/alignment = 100 //! allignment is a maint stat that acts as a limit that ticks down and increases chances of malfunction until the gun explodes if it reaches zero
	var/freq = 100	//! freqency is a stat that decreases faster the lower your allignment is, leading up to an overload once you reach 0 freqency
	var/max_freq = 100
	var/list/options = list("delta", "omega", "phi")  //! delta, omega, phi; options for the freq minigame code
	var/combo = 1	//! at what point are we in the code. this is generated ingame
	var/list/combo_target = list()	//! the minigame code that the user has to enter. this is generated ingame
	var/combocount = 0 //! how many times to re-show the radial menu for entering the combo.this is generated ingame
	var/overheat_sound = 'sound/effects/smoke.ogg'
	var/list/cooling = list()
	var/cooling_amount = 0	//! the total amount of cooling all coolers provide. this is generated ingame
	var/storage_amount = 0	//! the total amount of storage all heatsinks provide. this is generated ingame
	var/storage_rate = 150	//! the amount that a heatsink increases this weapon's heat capacity
	var/ventnumber = 1		//! the rate at which we discharge heat when venting. this is generated ingame
	// These variables only pertain to energy weapons, but need to be checked later in /proc/fire //I moved these over to the energyweapon basetype. if everything explodes, someone else told me to
	var/heat = 0	//! how much heat we current have. this is generated ingame
	var/heat_per_shot = 150 //! how much heat do we make per shot
	var/heat_rate = 10 //! how fast do we discharge heat per cooler
	var/max_heat = 1000 //! how much heat before ::fun:: happens
	var/overloaded = 0 //! have we triggered an overload by going over max_heat
	maintainable = TRUE
	var/lockout = 0 //! lockout for maintinence
	var/weapon_state = STATE_NOTHING
	max_integrity = 1200 //don't blow up before we're ready
	obj_integrity = 1200
	var/freq_max = 10
	var/thermal = 1
	var/overdrive = 0

/obj/machinery/ship_weapon/energy/get_ammo_list()
	stack_trace("Attempting to get physical ammo of an energy weapon. Check your proc chains.")
	return //Energy weapons have no ammo. You should never be calling this for them.

/obj/machinery/ship_weapon/energy/beam
	name = "phase cannon"
	desc = "An extremely powerful directed energy weapon which is capable of delivering a devastating beam attack."
	icon_state = "ion_cannon"
	weapon_datum_type = /datum/overmap_ship_weapon/phaser
	circuit = /obj/item/circuitboard/machine/phase_cannon
	charge_rate = 700000 // At power level 5, requires 3.5MW per tick to charge
	charge_per_shot = 4000000 // At power level 5, requires 20MW total to fire, takes about 12 seconds to gain 1 charge
	max_charge = 8000000 // Store 2 charges
	power_modifier_cap = 5 //Allows you to do insanely powerful oneshot lasers. Maximum theoretical damage of 500.
	heat_per_shot = 1000 //allows two shots before overheating with two coolers. default for atherwhisp
	heat_rate = 20
	storage_rate = 250
	thermal = 0

/obj/machinery/ship_weapon/energy/lazyload()
	active = TRUE
	power_modifier = 1
	. = ..()
	//Comedy.
	sleep(10)
	charge = max_charge

/obj/machinery/ship_weapon/energy/proc/toggle_active()
	active = !active
	update()

/obj/machinery/ship_weapon/energy/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "EnergyWeapons")
		ui.open()
		ui.set_autoupdate(TRUE)

/obj/machinery/ship_weapon/energy/ui_act(action, params)

	if(..())
		return
	var/value = text2num(params["input"])
	switch(action)
		if("power")
			power_modifier = value
		if("activeToggle")
			toggle_active()
		if("vent")
			vent()
		if("overdrive")
			toggle_overdrive()
	return

/obj/machinery/ship_weapon/energy/proc/toggle_overdrive()
	if(!maintainable)
		return FALSE
	else if(overdrive)
		overdrive = 0
		visible_message("<span class=info>Overdrive disabled, check lens integrity</span>")
	else
		overdrive = 1
		visible_message("<span class=userdanger>Overdrive warning, check lens integrity</span>")
		update()

/obj/machinery/ship_weapon/energy/attack_hand(mob/user)
	if(maint_state == MSTATE_UNBOLTED && !lockout && maintainable)
		combocount = length(combo_target)
		for(combocount, align(user))
			lockout=1
	if(maint_state == MSTATE_CLOSED && lockout)
		lockout = 0
		ui_interact(user)
	else
		ui_interact(user)


/obj/machinery/ship_weapon/energy/attack_ai(mob/user)
	ui_interact(user)

/obj/machinery/ship_weapon/energy/attack_robot(mob/user)
	ui_interact(user)

/obj/machinery/ship_weapon/energy/ui_data(mob/user)
	. = ..()
	var/list/data = list()
	data["progress"] = charge
	data["goal"] = max_charge
	data["alignment"] = alignment
	data["heat"] = heat
	data["maxheat"] = max_heat
	data["frequency"] = freq
	data["chargeRate"] = charge_rate
	data["maxChargeRate"] = initial(charge_rate)*power_modifier_cap
	data["powerAlloc"] = power_modifier
	data["maxPower"] = power_modifier_cap //Hard cap for now. Allow them to increase this via stock parts when??
	data["active"] = active
	data["overdrive"] = overdrive
	return data

/obj/machinery/ship_weapon/energy/update()
	if(!linked_overmap_ship_weapon)
		return
	if(!safety && active)
		linked_overmap_ship_weapon.mark_physical_weapon_loaded(src)
	else
		linked_overmap_ship_weapon.mark_physical_weapon_unloaded(src)

/obj/machinery/ship_weapon/energy/can_fire(atom/target, shots = linked_overmap_ship_weapon.burst_size)
//	if(maint_state != MSTATE_CLOSED) //Are we in maintenance?
//		return FALSE
	if(get_ammo() < shots) //Do we have enough ammo?
		return FALSE
	if(weapon_state == STATE_OVERLOAD) //have we overheated?
		return FALSE
	if(weapon_state == STATE_VENTING) //are we venting heat?)
		return FALSE
	var/obj/item/stock_parts/lens/unfortunatelens = locate() in component_parts
	if(!unfortunatelens)
		playsound(src, malfunction_sound, 100, 1)
		for(var/mob/living/M in range(10, get_turf(src)))
			shake_with_inertia(M, 2, 1)
		visible_message("<span class=userdanger>Lens error detected in [src]! Firing sequence aborted!</span>") //perhaps additional flavour text of a non angry red kind?
		return
	if(freq <=10) //is the frequincy of the weapon high enough to fire?
		for(var/mob/living/M in range(10, get_turf(src)))
			shake_with_inertia(M, 2, 1)
		visible_message("<span class=userdanger>Malfunction detected in [src]! Firing sequence aborted!</span>") //perhaps additional flavour text of a non angry red kind?
		overload()
		return FALSE
	if(alignment == 0)
		playsound(src, malfunction_sound, 100, 1)
		for(var/mob/living/M in get_hearers_in_view(7, src)) //burn out eyes in view
			if(M.stat != DEAD && M.get_eye_protection() < 2) //checks for eye protec
				M.flash_act(10)
				to_chat(M, "<span class='warning'>You have a second to watch the casing of the gun glow a dull red before it erupts in a blinding flash as it self-destructs</span>")   // stealing this from the plasmagun as well
		explosion(get_turf(src), 0, 1, 3, 5, flame_range = 4)
		overload()
		return FALSE
	else
		return TRUE

/obj/machinery/ship_weapon/energy/get_max_ammo()
	return round(max_charge / charge_per_shot)

/obj/machinery/ship_weapon/energy/get_ammo()
	return round(charge / charge_per_shot)

/obj/machinery/ship_weapon/energy/animate_projectile(atom/target)
	var/obj/item/projectile/projectile = ..()
	if(!static_charge)
		projectile.damage *= power_modifier
	if(overdrive)
		projectile.damage += 0.5 * projectile.damage
		projectile.transform *= 10
	if(thermal)
		projectile.damage += projectile.damage * 0.7 * heat/max_heat
		projectile.transform *= 1000*heat/max_heat


/obj/machinery/ship_weapon/energy/process()
	process_heat()
	//return if overloaded or venting
	charge_rate = initial(charge_rate) * power_modifier
	max_charge = initial(max_charge) * power_modifier
	if(!static_charge)
		charge_per_shot = max(initial(charge_per_shot) * power_modifier, 10) //No getting infinite ammo by setting power mod to 0 :))
	if(charge >= max_charge)
		charge = max_charge //Time to fricking ignore thermodynamics gamers!
		idle_power_usage = 0 //No power draw when fully charged
		return
	if(!active)
		idle_power_usage = 0
		return
	else
		idle_power_usage = 1000
	if(idle_power_usage <= 0 || !try_use_power(charge_rate))
		return
	charge += charge_rate

//Well hey! here's this piece of code again...
/obj/machinery/ship_weapon/energy/proc/try_use_power(amount) // Although the machine may physically be powered, it may not have enough power to sustain a shield.
	if(!powered())
		return FALSE
	var/turf/T = get_turf(src)
	var/obj/structure/cable/C = T.get_cable_node()
	if(C)
		if(!C.powernet)
			return FALSE
		var/power_in_net = C.powernet.avail-C.powernet.load

		if(power_in_net && power_in_net >= amount)
			C.powernet.load += amount
			return TRUE
		return FALSE
	return FALSE


/obj/machinery/ship_weapon/energy/beam/admin //ez weapon for quickly testing.
	charge_per_shot = 0


/obj/machinery/ship_weapon/energy/examine(mob/user)
	. = ..()
	if(!maintainable)
		. += "<span class='notice'>This weapon has an autonomic Thermal Managment System and nano-centered beam focuses.</span>"
		return
	. += "<span class='notice'>The Thermal Transceiver is currently at <b>[length(cooling)]0%</b> connection capacity.</span>"
	if(thermal)
		. += "<span class='notice'>The quantum thermal lenses of this weapon allows the beam to absorb power from their own thermal mass </span>"
	if(in_range(user, src) || isobserver(user))
		. += "<span class='notice'>The heatsink display reads <b>[(heat)]</b> out of <b>[(max_heat)]</b>.</span>"
		if(maint_state != MSTATE_CLOSED)
			. +=  "<span class='warning'>[src]'s realignment sequence is: [jointext(combo_target,(", "))].</span>"
		if(weapon_state == STATE_VENTING) //are we venting heat?)
			. +=  "<span class='warning'>[src]'s thermal managment system is in overdrive.</span>"
		if(weapon_state == STATE_OVERLOAD) //have we overheated?
			. +=  "<span class='danger'>[src]'s thermal managment system is in failure recovery mode.</span>"
	if(overdrive)
		. +=  "<span class='danger'>[src]'s systems have been overcharged, boosting the quantum feedback.</span>"

/obj/machinery/ship_weapon/energy/proc/vent() //! starsector esq venting that boosts heat dissipation in exchange for disabling your weapons. don't
	if(!maintainable)
		playsound(src, pick('nsv13/sound/effects/computer/error.ogg','nsv13/sound/effects/computer/error2.ogg','nsv13/sound/effects/computer/error3.ogg'), 100, 1)
		return
	if(heat > max_heat*0.25)
		weapon_state = STATE_VENTING
		ventnumber = max_heat*0.25
		playsound(src, 'sound/effects/turbolift/turbolift-close.ogg', 100, 1)
		playsound(src, overheat_sound, 100, 1)
	else
		ventnumber = max_heat
		weapon_state = STATE_VENTING
		playsound(src, 'sound/effects/turbolift/turbolift-close.ogg', 100, 1)
		playsound(src, overheat_sound, 100, 1)



/obj/machinery/ship_weapon/energy/maint_wear()
	if(maintainable)
		heat += heat_per_shot
		handle_alignment()


/obj/machinery/ship_weapon/energy/after_fire()
	if(maintainable)
		linked_overmap_ship_weapon.overheat_hud.updatehud()
//		linked_overmap_ship_weapon.overheat_hud.set_offset((100-(((max_heat-heat)/(max_heat)) *100)))
	if(maint_state != MSTATE_CLOSED) //MSTATE_CLOSED
		tesla_zap(src, 4, 1000) //Munitions Officer definitely had the best uniform
		for(var/mob/living/carbon/C in orange(4, src))
			C.flash_act()
		for(var/mob/living/carbon/C in orange(12, src))
			to_chat(C, "<span class='danger'>Electricity arcs from the exposed firing mechanism.</span>")
	if(overdrive)
		var/obj/item/stock_parts/lens/unfortunatelens = locate() in component_parts
		if(unfortunatelens)
			unfortunatelens.take_damage(5)
			if(unfortunatelens.obj_integrity <= 0)
				visible_message("<span class='danger'>you hear a horrible cracking noise coming from the complex machinery as the lens assembly shatters under the strain!</span>")
				playsound(usr.loc, 'sound/effects/glass_step.ogg', 100, 1, extrarange = 30)
				visible_message("<span class='danger'>[unfortunatelens] shatters!</span>")
				component_parts -= unfortunatelens
				QDEL_NULL(unfortunatelens)
		else
			return
	..()




/obj/machinery/ship_weapon/energy/proc/process_heat()//! heat management. don't push your weapons too hard. actual heat generation is in _ship_weapons.dm
	if(!maintainable)
		return
	if(heat>0)
		linked_overmap_ship_weapon.overheat_hud.updatehud()
//	linked_overmap_ship_weapon.overheat_hud.set_offset((100-(((max_heat-heat)/(max_heat)) *100)))
	if(!linked_overmap_ship_weapon)
		return
	if(weapon_state != STATE_VENTING)
		cooling_amount = 0
		for(var/obj/machinery/cooling/cooler/C in cooling)
			if(!(C.machine_stat & (BROKEN|NOPOWER|MAINT)))
				cooling_amount++
	storage_amount = 0
	for(var/obj/machinery/cooling/storage/C in cooling)
		if(!(C.machine_stat & (BROKEN|NOPOWER|MAINT)))
			storage_amount++
	max_heat = initial(max_heat) + (storage_amount*storage_rate)
	var/H = heat-cooling_amount*heat_rate
	if(heat > 0)
		heat = max((H),0)
	switch(weapon_state)
		if(STATE_OVERLOAD)
			if(heat <= (max_heat/50))
				weapon_state = STATE_NOTHING
				icon_state = initial(icon_state)
//				linked_overmap_ship_weapon.overheat_hud.bar.icon_state = 7
			else
				return
		if(STATE_VENTING)
			if(heat <= ventnumber)
				weapon_state = STATE_NOTHING
			heat = max(heat-(cooling_amount*(heat_rate+(0.5*heat_rate))),0)
			return
	if(heat >= max_heat)
		overload()

///obj/machinery/ship_weapon/energy/proc/update_hud
//	linked_overmap_ship_weapon.overheat_hud.set_offset((100-(((max_heat-heat)/(max_heat)) *100)))
/*	linked_overmap_ship_weapon.overheat_hud.cut_overlay()
	var/progress
	switch(((max_heat-heat)/(max_heat) *100))
		if(0 to 10)
		if(11 to 34)
			progress = ("2")
		if(35 to 49)
			progress = ("3")
		if(50 to 64)
			progress = ("4")
		if(65 to 89)
			progress = ("5")
		if(90 to 95)
			progress = ("6")
		if(96 to 100)
			progress = ("7")
	if(overloaded)
		progress = ("8")
	linked_overmap_ship_weapon.overheat_hud.progressbar = mutable_appearance(icon_state = progress)
	linked_overmap_ship_weapon.overheat_hud.add_overlay(progressbar)
*/

/obj/machinery/ship_weapon/energy/proc/overload() //! this is the second worst thing that can happen with an energy weapon - triggers when you go over max_heat, and both dumps hot water vapor into the room and wipes your freq and alignment stats. you really don't want to do this
	var/obj/machinery/cooling/loader/fusebox = locate() in cooling
	if(fusebox?.fuse & fusebox?.fuse?.state == 2)
		qdel(fusebox.fuse)
		explosion(get_turf(fusebox), 0, 0, 1, 8, flame_range = 6, smoke = TRUE)
		if("[initial(icon_state)]_overheat" in icon_state_list)
			icon_state = "[initial(icon_state)]_overheat"
		else
			icon_state = "overheat"
		playsound(src, malfunction_sound, 100, 1)
		playsound(src, overheat_sound, 100, 1)
		do_sparks(4, FALSE, src)
		weapon_state = STATE_OVERLOAD
		say("WARNING! Critical heat density, emergency venting and shutdown initiated!")
		heat = max_heat
		charge = 0
		return
	if("[initial(icon_state)]_overheat" in icon_state_list)
		icon_state = "[initial(icon_state)]_overheat"
	else
		icon_state = "overheat"
	playsound(src, malfunction_sound, 100, 1)
	playsound(src, overheat_sound, 100, 1)
	do_sparks(4, FALSE, src)
	weapon_state = STATE_OVERLOAD
//	linked_overmap_ship_weapon.overheat_hud.bar.icon_state = 8
	alignment = 0
	freq = 0
	say("WARNING! Critical heat density, emergency venting and shutdown initiated!")
	atmos_spawn_air("water_vapor=200;TEMP=1000")
	heat = max_heat
	charge = 0
	return

/obj/machinery/ship_weapon/energy/proc/handle_alignment() //!this is the basic bad stuff that happens, don't fire when your gun is at 0 alignment, or it'll blow itself up
	if(!maintainable)
		return
	var/turf/detonation_turf = get_turf(src)
	if(heat >= (3*(max_heat/4)))
		freq -= rand(1,(freq_max*0.4))
	switch(alignment)
		if(51 to 75)
			if(prob(50))
				do_sparks(4, FALSE, src)
				freq -= rand(1,freq_max)
		if(26 to 50)
			var/roll = roll(1,20)
			switch(roll)
				if(1 to 9)
					do_sparks(4, FALSE, src)
					freq -= rand(1,freq_max)
					playsound(src, malfunction_sound, 100, 1)
				if(10)
					playsound(src, malfunction_sound, 100, 1)
					freq -= rand(1,freq_max)
					explosion(detonation_turf, 0, 0, 2, 3, flame_range = 2)
		if(0 to 25)
			var/roll2 = roll(1,4)
			switch(roll2)
				if(1)
					do_sparks(4, FALSE, src)
					playsound(src, malfunction_sound, 100, 1)
					freq -= rand(1,freq_max)
				if(2)
					playsound(src, malfunction_sound, 100, 1)
					freq -= rand(1,freq_max)
					explosion(detonation_turf, 0, 0, 3, 4, flame_range = 3)
				if(3,4)
					var/list/shootat_turf = RANGE_TURFS(5,detonation_turf) - RANGE_TURFS(4, detonation_turf)
					var/obj/item/projectile/beam/laser/P = new(detonation_turf)
					//Shooting Code:
					P.range = 6
					P.preparePixelProjectile(pick(shootat_turf), detonation_turf)
					P.fire()
					freq -= rand(1,freq_max)
	alignment = max(alignment-(rand(0, 4)),0)


	// dilithium crystal alignment minigame stolen from ds13 - I need to rip this out and rewrite it to not be completely cursed - TODO

/** 	if(maint_state == MSTATE_UNBOLTED && !lockout && !maintainable)
		.=TRUE
		lockout = 1
		var/sound/thesound = pick('nsv13/sound/effects/computer/beep.ogg','nsv13/sound/effects/computer/beep2.ogg','nsv13/sound/effects/computer/beep3.ogg','nsv13/sound/effects/computer/beep4.ogg','nsv13/sound/effects/computer/beep5.ogg','nsv13/sound/effects/computer/beep6.ogg','nsv13/sound/effects/computer/beep7.ogg','nsv13/sound/effects/computer/beep8.ogg','nsv13/sound/effects/computer/beep9.ogg','nsv13/sound/effects/computer/beep10.ogg','nsv13/sound/effects/computer/beep11.ogg','nsv13/sound/effects/computer/beep12.ogg',)
		SEND_SOUND(user, thesound)
		var/list/options = letters
		for(var/option in options)
			options[option] = image(icon = 'nsv13/icons/actions/engine_actions.dmi', icon_state = "[option]")
		var/dowhat = show_radial_menu(user,src,options)
		if(!dowhat)
			lockout = 0
			return
		combo += "[dowhat]"
		combocount ++
		to_chat(user, "<span class='warning'>You inputted [dowhat] into the command sequence.</span>")
		playsound(src, 'sound/machines/sm/supermatter3.ogg', 20, 1)
		if(combocount <= 4)
			addtimer(CALLBACK(src, TYPE_PROC_REF(/atom,screwdriver_act), user),2)   // *scream  addtimer(CALLBACK(object|null, GLOBAL_PROC_REF(type/path|procstring), arg1, arg2, ... argn), time, timertype)
		if(combocount >= 5) //Completed the sequence
			if(combo == combo_target)
				to_chat(user, "<span class='warning'>Realignment of weapon energy direction matrix complete.</span>")
				playsound(src, 'sound/machines/sm/supermatter1.ogg', 30, 1)
				freq = max_freq
				combo = null
				combocount = 0
				lockout = 0
			else
				to_chat(user, "<span class='warning'>Realignment failed. Continued failure risks dangerous heat overload. Rotating command sequence.</span>")
				playsound(src, 'nsv13/sound/effects/warpcore/overload.ogg', 100, 1)
				combo_target = "[pick(letters)][pick(letters)][pick(letters)][pick(letters)][pick(letters)]"
				heat = max(heat+(heat_per_shot*4),max_heat) //Penalty for fucking it up. You risk destroying the crystal... //well... actually overheating the gun
				combocount = 0
				combo = null
				lockout = 0
*/

/obj/machinery/ship_weapon/energy/Initialize()
	. = ..()
	for(var/option in options)
		options[option] = image(icon = 'nsv13/icons/actions/engine_actions.dmi', icon_state = "[option]")
	realign()
//	if(maintainable)
//		linked_overmap_ship_weapon.overheat_hud.updatehud()

/obj/machinery/ship_weapon/energy/proc/realign() //! regenerates the alignment code
	var/N=rand(3,8)
	combo_target=list()
	for(var/i,i<=N,i++)  //Randomized sequence for the recalibration minigame.
		combo_target+=(pick(options))

/obj/machinery/ship_weapon/energy/proc/align(mob/living/user)  //! this is the replacement minigame for the KMCCODE from DS13.. it's still mostly the same. you enter the generated 3-8 long code in via radial menu
	SEND_SOUND(user, pick('nsv13/sound/effects/computer/beep.ogg','nsv13/sound/effects/computer/beep2.ogg','nsv13/sound/effects/computer/beep3.ogg','nsv13/sound/effects/computer/beep4.ogg','nsv13/sound/effects/computer/beep5.ogg','nsv13/sound/effects/computer/beep6.ogg','nsv13/sound/effects/computer/beep7.ogg','nsv13/sound/effects/computer/beep8.ogg','nsv13/sound/effects/computer/beep9.ogg','nsv13/sound/effects/computer/beep10.ogg','nsv13/sound/effects/computer/beep11.ogg','nsv13/sound/effects/computer/beep12.ogg',))
	var/dowhat = show_radial_menu(user,src,options,require_near=TRUE)
	if(!dowhat)
		lockout = 0
		return
	to_chat(user, "<span class='warning'>You inputted [dowhat] into the command sequence.</span>")
	playsound(src, 'sound/machines/sm/supermatter3.ogg', 20, 1)
	if(combo_target[combo]==dowhat)
		lockout = 0
		if(combo==combo_target.len)
			to_chat(user, "<span class='notice'>Realignment of weapon energy direction matrix complete.</span>")
			playsound(src, 'sound/machines/sm/supermatter1.ogg', 30, 1)
			freq = max_freq
			combo = 1
			realign()
			return
		combo++
		return
	else
		to_chat(user, "<span class='warning'>Realignment failed. Continued failure risks dangerous heat overload. Rotating command sequence.</span>")
		playsound(src, 'nsv13/sound/effects/warpcore/overload.ogg', 100, 1)
		realign()
		heat = min(heat+(heat_per_shot*4),max_heat+50) //Penalty for fucking it up. You risk destroying the crystal... //well... actually overheating the gun
		combo = 1
		lockout = 0

/obj/machinery/ship_weapon/energy/multitool_act(mob/living/user, obj/item/multitool/I)
	if(lockout)
		. = ..()
		return TRUE
	if(!maintainable)
		. = ..()	//still comedy
		return
	switch(maint_state)
		if(MSTATE_CLOSED)
			if(istype(I))
				to_chat(user, "<span class='notice'>You log [src] in the multitool's buffer.</span>")
				I.buffer = src
				return TRUE
		if(MSTATE_UNSCREWED)
			to_chat(user, "<span class='notice'>You must <I>unbolt</I> the protective casing before aligning the lenses!</span>")
			return TRUE
		if(MSTATE_UNBOLTED)
			to_chat(user, "<span class='notice'>You being aligning the lenses.</span>")
			lockout = 1
			while(alignment < 100)
				if(!do_after(user, 5, target = src))
					lockout = 0
					return TRUE
				alignment += rand(1,2)
				if(alignment >= 100)
					alignment = 100
					to_chat(user, "<span class='notice'>You finish aligning the lenses.</span>")
					lockout = 0
					return TRUE
			lockout = 0
	return ..()



/obj/machinery/ship_weapon/energy/default_deconstruction_crowbar(obj/item/I, ignore_panel)
	var/obj/item/stock_parts/lens/unfortunatelens = locate() in component_parts
	if((freq < 100| alignment < 100) && unfortunatelens)
		var/confirm = alert("The weapon is not in a good state for deconstruction. if you take it apart now, the fragile quantum bluespace lenses may shatter \
						 Are you sure this is a good idea?", "Deconstruct [src]", "Yes", "No")
		if(confirm == "Yes")
			if(prob(50))
				visible_message("<span class='danger'>you hear a horrible cracking noise coming from the complex machinery as [usr] disassembles it!</span>")
				playsound(usr.loc, 'sound/effects/glass_step.ogg', 100, 1, extrarange = 30)
				visible_message("<span class='danger'>[unfortunatelens] shatters!</span>")
				component_parts -= unfortunatelens
				QDEL_NULL(unfortunatelens)
				.=..()
			else
				visible_message("<span class='notice'>[usr] manage to remove the delicate lenses before removing the main assembly!</span>")
				.=..()
			return
		else
			visible_message("<span class 'notice'>[usr] wisely lowers their crowbar.")
			return
	.=..()

/obj/machinery/ship_weapon/energy/Destroy()
	for(var/obj/machinery/cooling/E in cooling)
		E.parent = null
	. = ..()
