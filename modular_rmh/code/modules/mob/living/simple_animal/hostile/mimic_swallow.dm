// A closed mimic swallows a consenting victim who opens it or walks into it, as the maneater does.

/// Trait source for the AI pause while a mimic swallows.
#define MIMIC_SWALLOW_TRAIT "mimic_swallow"

/mob/living/simple_animal/hostile/retaliate/mimic
	/// Victim the tongue holds while it strips them for the swallow.
	var/datum/weakref/swallow_victim_ref
	var/swallow_timer
	var/strip_timer
	/// Time before the mimic may swallow; it also waits until the victim wears nothing it can take.
	var/swallow_time = 30 SECONDS
	/// How often the tongue takes one garment off.
	var/strip_interval = 3 SECONDS
	/// TRUE once swallow_time has passed; the mimic swallows as soon as nothing is left to strip.
	var/swallow_due = FALSE
	/// Share of max_integrity a removed cloth or leather garment loses.
	var/strip_tear_ratio = 0.15

/mob/living/simple_animal/hostile/retaliate/mimic/Destroy()
	reset_horny_swallow()
	return ..()

/mob/living/simple_animal/hostile/retaliate/mimic/attack_hand(mob/living/carbon/human/user, list/modifiers)
	// Opening the lid by hand springs the trap.
	if(user.used_intent?.type == INTENT_HELP && spring_lid_trap(user))
		return TRUE
	return ..()

/mob/living/simple_animal/hostile/retaliate/mimic/Bumped(atom/movable/AM)
	. = ..()
	if(isliving(AM))
		spring_lid_trap(AM)

/mob/living/simple_animal/hostile/retaliate/mimic/stop_pulling(pulling_broke_free = FALSE)
	var/atom/movable/was_pulling = pulling
	. = ..()
	if(was_pulling && was_pulling == swallow_victim_ref?.resolve())
		reset_horny_swallow()

/// TRUE while the lid is shut and the mimic waits for prey.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/is_lid_closed()
	return stat == CONSCIOUS && icon_state == "mimic" && !swallow_victim_ref

/// Someone opened or bumped the closed chest: a consenting victim is swallowed, anyone else bitten. TRUE when it sprang.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/spring_lid_trap(mob/living/victim)
	if(victim == src || client || !is_lid_closed() || !Adjacent(victim))
		return FALSE
	if(has_status_effect(/datum/status_effect/mob_horny_knockout))
		return FALSE
	var/family_flag = ai_controller?.horny_pref_family_flag
	// Same gates as the maneater's snatch: careful steps, ambush immunity and pacifism protect.
	if(!family_flag || victim.m_intent == MOVE_INTENT_SNEAK || !horny_swallow_can_snatch(victim, family_flag))
		return FALSE
	if(can_swallow(victim, family_flag))
		return begin_horny_swallow(victim)
	return spring_at(victim)

/mob/living/simple_animal/hostile/retaliate/mimic/proc/can_swallow(mob/living/victim, family_flag)
	if(!ishuman(victim) || victim.buckled || victim.GetComponent(/datum/component/kidnap_captivity))
		return FALSE
	return horny_swallow_consents(victim, family_flag)

/// The ordinary ambush: the lid flies open and the mimic takes the victim as its fight target.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/spring_at(mob/living/victim)
	var/datum/ai_controller/controller = ai_controller
	var/datum/targetting_datum/targetting = controller?.blackboard[BB_TARGETTING_DATUM]
	if(!targetting?.can_engage_target(src, victim))
		return FALSE
	controller.set_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET, victim)
	icon_state = "mimicopen"
	face_atom(victim)
	visible_message(span_danger("[src]'s lid flies open on rows of teeth!"))
	controller.recalculate_idle()
	return TRUE

/mob/living/simple_animal/hostile/retaliate/mimic/proc/begin_horny_swallow(mob/living/carbon/human/victim)
	reset_horny_swallow()
	ADD_TRAIT(src, TRAIT_AI_PAUSED, MIMIC_SWALLOW_TRAIT)
	if(ai_controller)
		ai_controller.CancelActions()
		ai_controller.clear_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET)
		ai_controller.clear_blackboard_key(BB_BASIC_MOB_CURRENT_HORNY_TARGET)
	if(!start_handless_pull(victim, GRAB_PASSIVE, suppress_message = TRUE))
		REMOVE_TRAIT(src, TRAIT_AI_PAUSED, MIMIC_SWALLOW_TRAIT)
		return FALSE
	horny_promote_handless_hold(src, victim)
	swallow_victim_ref = WEAKREF(victim)
	icon_state = "mimicopen"
	face_atom(victim)
	horny_jolt(src, victim)
	visible_message(span_warningbig("[src]'s lid springs open! A long tongue lashes round [victim] and drags [victim.p_them()] against the gaping chest!"))
	to_chat(victim, span_userdanger("The chest is a mimic! Its tongue holds me fast and starts peeling my clothes off, one piece at a time. It will not swallow me while I still wear anything, and not before [DisplayTimeText(swallow_time)] have passed. Break its hold to get free!"))
	start_swallow_act(victim)
	swallow_timer = addtimer(CALLBACK(src, PROC_REF(swallow_time_up)), swallow_time, TIMER_STOPPABLE | TIMER_DELETE_ME)
	strip_timer = addtimer(CALLBACK(src, PROC_REF(strip_next_garment)), strip_interval, TIMER_STOPPABLE | TIMER_DELETE_ME)
	return TRUE

/// TRUE while the tongue still holds this victim beside the chest.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/swallow_hold_intact(mob/living/carbon/human/victim)
	if(!istype(victim) || QDELETED(victim) || stat != CONSCIOUS)
		return FALSE
	return victim.pulledby == src && Adjacent(victim)

/// Starts one of the mimic's own acts on the victim when none runs yet.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/start_swallow_act(mob/living/carbon/human/victim)
	if((gender == MALE && !getorganslot(ORGAN_SLOT_PENIS)) || (gender == FEMALE && !getorganslot(ORGAN_SLOT_VAGINA)))
		give_genitals()
	var/datum/sex_scene_controller/scene_controller = open_sex_scene(victim, FALSE)
	if(!scene_controller || length(scene_controller.get_active_actions()))
		return FALSE
	var/list/weighted_actions = list()
	add_local_horny_ai_actions(weighted_actions, src, victim)
	var/list/valid_actions = list()
	for(var/action_type in weighted_actions)
		var/datum/sex_action_proposal/proposal = scene_controller.create_action_proposal(action_type, "ai")
		if(proposal?.can_start())
			valid_actions += action_type
		qdel(proposal)
	if(!length(valid_actions) || !scene_controller.try_start_action(pick(valid_actions), "ai"))
		return FALSE
	scene_controller.set_current_force(rand(SEX_FORCE_MID, SEX_FORCE_EXTREME))
	scene_controller.set_current_speed(rand(SEX_SPEED_MID, SEX_SPEED_EXTREME))
	victim.note_horny_scene_captor(src)
	return TRUE

/// Ends swallow_time; the mimic swallows now if nothing is left to take, else right after the last garment.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/swallow_time_up()
	swallow_timer = null
	swallow_due = TRUE
	if(!strip_timer)
		strip_next_garment()

/// Takes one piece off the held victim and returns it; swallows once nothing is left and time is up.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/strip_next_garment()
	strip_timer = null
	var/mob/living/carbon/human/victim = swallow_victim_ref?.resolve()
	if(!swallow_hold_intact(victim))
		reset_horny_swallow()
		return FALSE
	var/list/taken = horny_swallow_take_garment(victim, src, strip_tear_ratio)
	if(taken)
		var/obj/item/garment = taken[1]
		var/garment_name = taken[2]
		switch(taken[3])
			if("stockings")
				visible_message(span_danger("[src]'s tongue rakes [victim]'s [garment_name] into ragged ladders!"))
			if("gear")
				visible_message(span_danger("[src]'s tongue hooks [victim]'s [garment_name] loose and flings it aside!"))
			if("torn")
				visible_message(span_danger("[src]'s teeth tear [victim]'s [garment_name] at the seam, and its tongue flings it aside!"))
			else
				visible_message(span_danger("[src]'s tongue peels [victim]'s [garment_name] off and flings it aside!"))
		// Torn stockings stay on; some items delete themselves when they come off.
		if(taken[3] != "stockings" && !QDELETED(garment))
			horny_swallow_throw_garment(garment, src)
		start_swallow_act(victim)
		strip_timer = addtimer(CALLBACK(src, PROC_REF(strip_next_garment)), strip_interval, TIMER_STOPPABLE | TIMER_DELETE_ME)
		return garment
	if(swallow_due)
		complete_horny_swallow()
	return FALSE

/mob/living/simple_animal/hostile/retaliate/mimic/proc/complete_horny_swallow()
	var/mob/living/carbon/human/victim = swallow_victim_ref?.resolve()
	if(!swallow_hold_intact(victim))
		reset_horny_swallow()
		return FALSE
	// Cleared first, so letting go of the victim below does not count as a broken hold.
	swallow_victim_ref = null
	stop_swallow_timers()
	sex_scene?.stop_action()
	visible_message(span_userdanger("[src]'s lid gapes wide, and its tongue hauls [victim] inside!"))
	stop_pulling()
	if(!horny_swallow_into_pocket(victim, src, /datum/defeat_captivity_profile/carrier/maneater/mimic, list("mimic", "maneater"), "mimic_stomach"))
		visible_message(span_danger("[src] spits [victim] back out!"))
		close_lid()
		return FALSE
	var/datum/component/kidnap_captivity/captivity = victim.GetComponent(/datum/component/kidnap_captivity)
	var/datum/pocket_dimension/defeat_captivity/maneater/belly = captivity?.resolve_instance()
	belly?.ensure_stomach_guardians(victim)
	playsound(src, 'sound/misc/chestclose.ogg', 100, TRUE)
	to_chat(victim, span_userdanger("The lid slams shut above me. I land in a warm, wet hollow far bigger than any chest, and pale tendrils stir in the dark."))
	close_lid()
	return TRUE

/mob/living/simple_animal/hostile/retaliate/mimic/proc/stop_swallow_timers()
	if(swallow_timer)
		deltimer(swallow_timer)
		swallow_timer = null
	if(strip_timer)
		deltimer(strip_timer)
		strip_timer = null
	swallow_due = FALSE

/// Shuts the lid, forgets every target and lets the AI wait for the next victim.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/close_lid()
	if(stat != DEAD)
		icon_state = "mimic"
	if(ai_controller)
		ai_controller.clear_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET)
		ai_controller.clear_blackboard_key(BB_BASIC_MOB_CURRENT_HORNY_TARGET)
	REMOVE_TRAIT(src, TRAIT_AI_PAUSED, MIMIC_SWALLOW_TRAIT)

/// Drops a swallow in progress: the hold, the acts and the timers; the lid stays open.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/reset_horny_swallow()
	stop_swallow_timers()
	var/mob/living/victim = swallow_victim_ref?.resolve()
	swallow_victim_ref = null
	if(victim)
		sex_scene?.stop_action()
		if(pulling == victim)
			stop_pulling()
	REMOVE_TRAIT(src, TRAIT_AI_PAUSED, MIMIC_SWALLOW_TRAIT)

// The maneater's stomach map and release rules, with the mimic as carrier and climb-out point.

/datum/map_template/pocket/defeat_captivity/maneater/mimic
	name = "Mimic Belly"
	id = "pocket_defeat_captivity_mimic"
	instance_type = /datum/pocket_dimension/defeat_captivity/maneater/mimic

/datum/defeat_captivity_profile/carrier/maneater/mimic
	stable_key = "mimic_stomach"
	display_name = "mimic's belly"
	surrender_line = "The mimic's wet insides close in, warm and slow, and squeeze tight."
	template_type = /datum/map_template/pocket/defeat_captivity/maneater/mimic

/datum/defeat_captivity_profile/carrier/maneater/mimic/get_ejection_anchor(datum/component/kidnap_captivity/captivity)
	var/mob/living/simple_animal/hostile/retaliate/mimic/mimic = captivity?.resolve_captor()
	return istype(mimic) ? mimic : null

/datum/pocket_dimension/defeat_captivity/maneater/mimic

/datum/pocket_dimension/defeat_captivity/maneater/mimic/get_owner_plant()
	return null

/datum/pocket_dimension/defeat_captivity/maneater/mimic/create_exit_object(obj/effect/landmark/pocket_dimension/exit/exit_marker, turf/current_turf)
	var/obj/structure/pocket_dimension_exit/exit_object = ..()
	if(exit_object)
		exit_object.name = "soft gap"
		exit_object.desc = "A narrow gap in the mimic's fleshy inner wall. Push through it to climb back out of the chest."
	return exit_object

#undef MIMIC_SWALLOW_TRAIT
