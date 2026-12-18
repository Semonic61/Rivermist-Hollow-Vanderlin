/obj/structure/bondage
	name = "restraint"
	desc = "A crude restraint meant to hold someone in place."
	anchored = TRUE
	density = TRUE
	can_buckle = TRUE
	max_buckled_mobs = 1
	buckle_lying = 0
	buckle_prevents_pull = TRUE
	buckleverb = "strap"
	breakoutextra = 10 MINUTES
	attacked_sound = list("sound/combat/hits/onwood/woodimpact (1).ogg", "sound/combat/hits/onwood/woodimpact (2).ogg")
	destroy_sound = "sound/combat/hits/onwood/destroyfurniture.ogg"
	blade_dulling = DULLING_BASHCHOP
	max_integrity = 200
	resistance_flags = NONE

	var/strap_self_time = 2 SECONDS
	var/strap_other_time = 4 SECONDS

	// Latch support
	var/latched = FALSE
	/// Unlatched captive hold: the captive works free in self_escape_time, anyone else frees them in rescue_time.
	var/lair_hold = FALSE
	var/self_escape_time = 45 SECONDS
	var/rescue_time = 5 SECONDS

/obj/structure/bondage/Initialize(mapload)
	. = ..()
	LAZYINITLIST(buckled_mobs)

/obj/structure/bondage/buckle_mob(mob/living/M, force = FALSE, check_loc = TRUE)
	if(!anchored)
		return FALSE

	if(force)
		return ..()

	var/mob/living/user = usr
	if(!user)
		return ..()

	if(!istype(M, /mob/living/carbon/human))
		to_chat(user, span_warning("It doesn't look like [M.p_they()] can fit into this properly!"))
		return FALSE

	if(M != user)
		var/valid_restraint = FALSE
		var/mob/living/carbon/carbon = M
		if(carbon.handcuffed || HAS_TRAIT(M, TRAIT_RESTRAINED))
			valid_restraint = TRUE

		if(!valid_restraint)
			for(var/obj/item/grabbing/G in M.grabbedby)
				if(G.grab_state >= GRAB_AGGRESSIVE)
					valid_restraint = TRUE
					break

		if(!valid_restraint)
			to_chat(user, span_warning("I must grab them more forcefully or restrain them to put them in [src]."))
			return FALSE

		M.visible_message(span_danger("[user] starts strapping [M] into [src]!"),
			span_userdanger("[user] starts strapping you into [src]!"))

		if(!do_after(user, strap_other_time, src))
			return FALSE
	else
		M.visible_message(span_notice("[user] starts positioning [user.p_them()]self into [src]..."),
			span_notice("I start positioning myself into [src]..."))

		if(!do_after(user, strap_self_time, src))
			return FALSE

	return ..(M, force, FALSE)

/obj/structure/bondage/attack_hand_secondary(mob/living/user, list/modifiers)
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	if(!length(buckled_mobs))
		to_chat(user, span_warning("There's nobody inside to latch!"))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	if(user in buckled_mobs)
		to_chat(user, span_warning("I can't reach the latch!"))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	togglelatch(user)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/structure/bondage/proc/togglelatch(mob/living/user, silent = FALSE)
	user.changeNext_move(CLICK_CD_MELEE)
	if(latched)
		latched = FALSE
	else
		latched = TRUE

	if(!silent)
		user.visible_message(
			span_warning("[user] [latched ? "latches" : "unlatches"] \the [src]."),
			span_notice("I [latched ? "latch" : "unlatch"] \the [src].")
		)
	playsound(src, "sound/foley/lock.ogg", 100)

/obj/structure/bondage/user_unbuckle_mob(mob/living/buckled_mob, mob/living/user)
	if(lair_hold && !latched)
		return captive_hold_unbuckle(src, buckled_mob, user, self_escape_time, rescue_time)
	if(latched)
		if(isliving(user) && user.STASTR >= 18)
			if(do_after(user, 2.5 SECONDS))
				user.visible_message(span_warning("[user] breaks [src] open!"))
				unlock()
				latched = FALSE
				return ..()
		else
			to_chat(usr, span_warning("Unlatch it first!"))
			return FALSE
	else
		return ..()
	return ..()

/obj/structure/bondage/chains
	name = "chains"
	desc = "Heavy chains bolted into place."
	icon = 'modular_rmh/icons/obj/structures/bondage.dmi'
	icon_state = "CHAINS"
	density = FALSE
	layer = BELOW_MOB_LAYER
	attacked_sound = list("sound/combat/hits/onmetal/metalimpact (1).ogg", "sound/combat/hits/onmetal/metalimpact (2).ogg")
	destroy_sound = "sound/combat/hits/onwood/destroyfurniture.ogg"
	buckleverb = "chain"

/obj/structure/bondage/chains/post_buckle_mob(mob/living/M)
	. = ..()
	M.set_mob_offsets("bed_buckle", _x = 0, _y = 2)

/// Lair shackles: unlatched, so a captive works free in time and a rescuer frees them fast.
/obj/structure/bondage/chains/lair
	name = "rusted shackles"
	desc = "Pitted iron shackles bolted into the stone, worn smooth by many wrists. A captive can work free of them, given time."
	breakoutextra = 0
	lair_hold = TRUE

/// A captive works free of a captive hold over time; anyone else frees them fast. TRUE when freed.
/proc/captive_hold_unbuckle(obj/structure/hold, mob/living/buckled_mob, mob/living/user, self_time, rescue_time)
	if(!buckled_mob || buckled_mob.buckled != hold || !user || !user.Adjacent(hold))
		return FALSE
	var/is_self = buckled_mob == user
	if(is_self)
		buckled_mob.visible_message(
			span_warning("[buckled_mob] strains against [hold], working to get free!"),
			span_notice("I begin working free of [hold]. I must hold still."),
			span_hear("I hear something creak and strain."),
		)
	else
		buckled_mob.visible_message(
			span_notice("[user] starts working [buckled_mob] free of [hold]!"),
			span_notice("[user] starts working me free of [hold]!"),
			span_hear("I hear something creak and strain."),
		)
	if(!do_after(user, is_self ? self_time : rescue_time, hold, interaction_key = "lair_shackles_escape"))
		return FALSE
	if(QDELETED(hold) || QDELETED(buckled_mob) || buckled_mob.buckled != hold || !user.Adjacent(hold))
		return FALSE
	hold.unbuckle_mob(buckled_mob, force = TRUE)
	buckled_mob.visible_message(
		span_notice("[buckled_mob] slips free of [hold]!"),
		span_notice("I slip free of [hold]!"),
		span_hear("I hear something fall slack."),
	)
	return TRUE

/obj/structure/bondage/x_pillory
	name = "x-pillory"
	desc = "A brutal restraint shaped like a cross."
	icon = 'modular_rmh/icons/obj/structures/bondage.dmi'
	icon_state = "x_pillory"
	layer = BELOW_MOB_LAYER

/obj/structure/bondage/x_pillory/post_buckle_mob(mob/living/M)
	. = ..()
	M.set_mob_offsets("bed_buckle", _x = 0, _y = 2)

/// Lair X-frame: holds captives like the rusted shackles.
/obj/structure/bondage/x_pillory/lair
	name = "lair x-frame"
	desc = "A heavy X-frame of lashed timber, its straps dark with use. A captive can work free of it, given time."
	breakoutextra = 0
	lair_hold = TRUE

/// Roadside X-frame lashed together by captors; it falls apart after a while.
/obj/structure/bondage/x_pillory/roadside
	name = "crude x-frame"
	desc = "Two rough poles lashed into an X and staked into the ground. It will not stand for long. A captive can work free of it, given time."
	breakoutextra = 0
	lair_hold = TRUE
	max_integrity = 80
	var/crumble_timer

/obj/structure/bondage/x_pillory/roadside/Initialize(mapload)
	. = ..()
	crumble_timer = addtimer(CALLBACK(src, PROC_REF(crumble)), KIDNAP_FRAME_CRUMBLE_TIME, TIMER_STOPPABLE)

/obj/structure/bondage/x_pillory/roadside/Destroy()
	deltimer(crumble_timer)
	crumble_timer = null
	return ..()

/obj/structure/bondage/x_pillory/roadside/proc/crumble()
	crumble_timer = null
	visible_message(span_notice("[src] sags, its lashings give, and it falls apart."))
	unbuckle_all_mobs(force = TRUE)
	qdel(src)

/// Lair stocks: holds captives like the rusted shackles, with no lock or latch.
/obj/structure/pillory/lair
	name = "lair stocks"
	desc = "Battered wooden stocks bolted to the floor. A captive can work free of them, given time."
	lock = null
	breakoutextra = 0

/obj/structure/pillory/lair/attack_hand_secondary(mob/living/user, list/modifiers)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/structure/pillory/lair/user_unbuckle_mob(mob/living/buckled_mob, mob/living/user)
	return captive_hold_unbuckle(src, buckled_mob, user, 45 SECONDS, 5 SECONDS)

/obj/structure/pillory/lair/post_unbuckle_mob(mob/living/M)
	. = ..()
	density = TRUE

/// Tentacle lair wall: knotted flesh that holds a captive like the rusted shackles.
/obj/structure/bondage/flesh_wall
	name = "flesh wall"
	desc = "A warm, pulsing knot of flesh grown into the rock. Slick tendrils curl out of it to hold a captive fast. A captive can work free of them, given time."
	icon = 'modular_rmh/icons/obj/structures/flesh_wall.dmi'
	icon_state = "flesh_wall"
	density = FALSE
	layer = BELOW_MOB_LAYER
	buckleverb = "bind"
	breakoutextra = 0
	lair_hold = TRUE
	attacked_sound = list('sound/combat/hits/bladed/genstab (1).ogg')
	destroy_sound = 'sound/combat/hits/bladed/genstab (1).ogg'
	blade_dulling = DULLING_CUT
	max_integrity = 250

/obj/structure/bondage/flesh_wall/post_buckle_mob(mob/living/M)
	. = ..()
	M.set_mob_offsets("bed_buckle", _x = 0, _y = 2)

/obj/structure/bondage/gloryhole
	name = "gloryhole"
	desc = "A wooden partition with a suspicious hole."
	icon = 'modular_rmh/icons/obj/structures/bondage.dmi'
	icon_state = "gloryhole"
	density = TRUE
	layer = ABOVE_MOB_LAYER
	plane = GAME_PLANE_UPPER
	buckleverb = "position"

/obj/structure/bondage/gloryhole/post_buckle_mob(mob/living/M)
	. = ..()
	M.dir = NORTH
