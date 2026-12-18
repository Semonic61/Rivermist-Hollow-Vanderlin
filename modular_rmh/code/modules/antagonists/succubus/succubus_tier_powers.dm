// Powers granted by infernal favor: Shadow Step and Awe at tier 2, Infernal Sight at tier 3, and
// Kneel, Summon and Majesty at tier 4. Awe, Kneel, Summon and Majesty follow the vampire Presence
// powers with lower odds, and pay essence the same way as the other succubus abilities.

/// Atoms in line of sight from the viewer's turf. Walls and closed doors block it, and darkness does not.
/// Infernal Sight lets her see through walls, so her powers use this instead of her own view.
/datum/antagonist/succubus/proc/get_line_of_sight(range, mob/living/viewer)
	viewer ||= owner?.current
	var/turf/origin = get_turf(viewer)
	if(!origin)
		return list()
	return dview(range, origin, viewer.see_invisible)

/datum/antagonist/succubus/proc/has_clear_line_to(atom/target, range)
	var/turf/origin = get_turf(owner?.current)
	if(!origin || !target || get_dist(origin, target) > range)
		return FALSE
	return (target in get_line_of_sight(range))

/// Consecration, a protective ward, mind antimagic or a much keener mind turn the presence powers aside.
/datum/antagonist/succubus/proc/can_presence_sway(mob/living/carbon/human/target, feedback = TRUE)
	var/mob/living/caster = owner?.current
	if(!istype(caster) || !istype(target) || target == caster || target.stat == DEAD || is_linked_retinue(target))
		return FALSE
	if(is_succubus_consecrated(target) || is_succubus_consecrated(caster))
		if(feedback)
			to_chat(caster, span_warning("Consecrated ground scatters my will before it can take hold."))
		return FALSE
	if(HAS_TRAIT(target, TRAIT_PROTECTION_EVIL_GOOD))
		if(feedback)
			to_chat(caster, span_warning("A sacred ward around [target] turns my will aside."))
			to_chat(target, span_notice("My ward flares as something presses against my mind."))
		return FALSE
	if(target.can_block_magic(MAGIC_RESISTANCE_MIND))
		if(feedback)
			to_chat(caster, span_warning("[target]'s mind repels my will."))
		return FALSE
	if(GET_MOB_ATTRIBUTE_VALUE(target, STAT_INTELLIGENCE) - SUCCUBUS_PRESENCE_INT_MARGIN >= GET_MOB_ATTRIBUTE_VALUE(caster, STAT_INTELLIGENCE))
		if(feedback)
			to_chat(caster, span_warning("[target]'s mind is too strong to sway."))
		return FALSE
	return TRUE

// --- Shadow Step: tier 2 short blink --------------------------------------------------------------

/datum/action/cooldown/spell/succubus_shadow_step
	name = "Succubus Shadow Step"
	desc = "Slip through the dark to a spot I can see a few paces away."
	button_icon_state = "jaunt"
	has_visual_effects = FALSE
	antimagic_flags = NONE
	spell_flags = SPELL_IGNORE_SPELLBLOCK
	associated_skill = null
	self_cast_possible = FALSE
	cast_range = SUCCUBUS_SHADOW_STEP_RANGE
	charge_required = FALSE
	cooldown_time = SUCCUBUS_SHADOW_STEP_COOLDOWN
	sound = 'sound/magic/blink.ogg'

/datum/action/cooldown/spell/succubus_shadow_step/before_cast(atom/cast_on)
	. = ..()
	if(. & SPELL_CANCEL_CAST)
		return
	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(owner)
	var/mob/living/carbon/human/stepper = owner
	if(!succubus_antag || !istype(stepper) || succubus_antag.get_succubus_contract_tier() < SUCCUBUS_SHADOW_STEP_UNLOCK_TIER)
		return . | SPELL_CANCEL_CAST
	if(succubus_antag.essence < SUCCUBUS_COST_SHADOW_STEP)
		to_chat(owner, span_warning("I lack the essence to step through the dark."))
		return . | SPELL_CANCEL_CAST
	if(stepper.handcuffed || HAS_TRAIT(stepper, TRAIT_RESTRAINED) || stepper.pulledby?.grab_state >= GRAB_AGGRESSIVE)
		to_chat(owner, span_warning("I am held too fast to slip away."))
		return . | SPELL_CANCEL_CAST
	var/turf/destination = get_turf(cast_on)
	if(!destination || destination == get_turf(stepper))
		return . | SPELL_CANCEL_CAST
	if(!isopenturf(destination) || isgroundlessturf(destination) || destination.is_blocked_turf())
		to_chat(owner, span_warning("I need clear, solid ground to step onto."))
		return . | SPELL_CANCEL_CAST
	if(!succubus_antag.has_clear_line_to(destination, cast_range))
		to_chat(owner, span_warning("I can only step to a place I can see."))
		return . | SPELL_CANCEL_CAST
	var/area/origin_area = get_area(stepper)
	var/area/destination_area = get_area(destination)
	if(HAS_TRAIT(stepper, TRAIT_NO_TELEPORT) || (origin_area.area_flags & NO_TELEPORT) || (destination_area.area_flags & NO_TELEPORT))
		to_chat(owner, span_warning("Something in this place pins my flesh where it stands."))
		return . | SPELL_CANCEL_CAST

/datum/action/cooldown/spell/succubus_shadow_step/cast(atom/cast_on)
	. = ..()
	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(owner)
	var/turf/origin = get_turf(owner)
	var/turf/destination = get_turf(cast_on)
	if(!succubus_antag || !origin || !destination || succubus_antag.essence < SUCCUBUS_COST_SHADOW_STEP)
		return
	if(!do_teleport(owner, destination, no_effects = TRUE, channel = TELEPORT_CHANNEL_MAGIC))
		to_chat(owner, span_warning("The dark refuses to carry me there."))
		return
	succubus_antag.adjust_essence(-SUCCUBUS_COST_SHADOW_STEP)
	new /obj/effect/temp_visual/decoy/fading(origin, owner)
	owner.visible_message(
		span_warning("[owner] steps out of the shadows!"),
		span_love("I slip through the dark and out again."),
	)

// --- Infernal Sight: tier 3 X-ray toggle ----------------------------------------------------------

/datum/action/cooldown/spell/undirected/succubus_infernal_sight
	name = "Infernal Sight"
	desc = "Open or close my infernal eyes, which see creatures and objects through walls."
	button_icon_state = "auspex"
	has_visual_effects = FALSE
	antimagic_flags = NONE
	spell_flags = SPELL_IGNORE_SPELLBLOCK
	associated_skill = null
	charge_required = FALSE
	cooldown_time = SUCCUBUS_INFERNAL_SIGHT_COOLDOWN
	sound = null
	var/sight_active = FALSE

/datum/action/cooldown/spell/undirected/succubus_infernal_sight/cast(atom/cast_on)
	. = ..()
	var/mob/living/viewer = owner
	if(!istype(viewer))
		return
	sight_active = !sight_active
	if(sight_active)
		ADD_TRAIT(viewer, TRAIT_XRAY_VISION, SUCCUBUS_INFERNAL_SIGHT_TRAIT)
		to_chat(viewer, span_love("Infernal light fills my eyes, and I see through the walls around me."))
	else
		REMOVE_TRAIT(viewer, TRAIT_XRAY_VISION, SUCCUBUS_INFERNAL_SIGHT_TRAIT)
		to_chat(viewer, span_notice("The infernal light in my eyes dims."))
	viewer.update_sight()

/datum/action/cooldown/spell/undirected/succubus_infernal_sight/is_action_active(atom/movable/screen/movable/action_button/current_button)
	return sight_active

/datum/action/cooldown/spell/undirected/succubus_infernal_sight/Remove(mob/living/remove_from)
	if(remove_from && sight_active)
		REMOVE_TRAIT(remove_from, TRAIT_XRAY_VISION, SUCCUBUS_INFERNAL_SIGHT_TRAIT)
		remove_from.update_sight()
	sight_active = FALSE
	return ..()

// --- Single-target presence powers: Awe, Kneel and Summon -----------------------------------------

/// Shared gates for the single-target presence powers: favor tier, essence, a clear line of sight and the sway check.
/datum/action/cooldown/spell/succubus_presence
	has_visual_effects = FALSE
	antimagic_flags = NONE
	spell_flags = SPELL_IGNORE_SPELLBLOCK
	associated_skill = null
	self_cast_possible = FALSE
	cast_range = SUCCUBUS_PRESENCE_RANGE
	charge_required = FALSE
	var/unlock_tier = SUCCUBUS_PRESENCE_UNLOCK_TIER
	var/essence_cost = 0
	/// Powers that work through desire honor the lust-magic preference.
	var/requires_lust_consent = FALSE

/datum/action/cooldown/spell/succubus_presence/is_valid_target(atom/cast_on)
	. = ..()
	if(!.)
		return FALSE
	return ishuman(cast_on)

/datum/action/cooldown/spell/succubus_presence/before_cast(atom/cast_on)
	. = ..()
	if(. & SPELL_CANCEL_CAST)
		return
	var/mob/living/carbon/human/target = cast_on
	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(owner)
	if(!istype(target) || !succubus_antag || succubus_antag.get_succubus_contract_tier() < unlock_tier)
		return . | SPELL_CANCEL_CAST
	if(target.stat != CONSCIOUS)
		to_chat(owner, span_warning("[target] is in no state to heed me."))
		return . | SPELL_CANCEL_CAST
	if(requires_lust_consent && !succubus_antag.can_target_lewd(target))
		to_chat(owner, span_notice("[target]'s heart is barred against me."))
		return . | SPELL_CANCEL_CAST
	if(succubus_antag.essence < essence_cost)
		to_chat(owner, span_warning("I lack the essence for that."))
		return . | SPELL_CANCEL_CAST
	if(!succubus_antag.has_clear_line_to(target, cast_range))
		to_chat(owner, span_warning("I need [target] in plain sight."))
		return . | SPELL_CANCEL_CAST
	if(!can_affect(target))
		return . | SPELL_CANCEL_CAST
	if(!succubus_antag.can_presence_sway(target))
		return . | SPELL_CANCEL_CAST

/// Power-specific target checks. They run before the sway check, which can spend an antimagic charge.
/datum/action/cooldown/spell/succubus_presence/proc/can_affect(mob/living/carbon/human/target)
	return TRUE

/// Spends the essence cost. Returns FALSE when she no longer has it.
/datum/action/cooldown/spell/succubus_presence/proc/pay_essence()
	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(owner)
	if(!succubus_antag || succubus_antag.essence < essence_cost)
		return FALSE
	succubus_antag.adjust_essence(-essence_cost)
	return TRUE

/datum/action/cooldown/spell/succubus_presence/awe
	name = "Awe"
	desc = "Catch a mortal's eye and draw them to me, step by willing step."
	button_icon_state = "bliss"
	cooldown_time = SUCCUBUS_AWE_COOLDOWN
	unlock_tier = SUCCUBUS_AWE_UNLOCK_TIER
	essence_cost = SUCCUBUS_COST_AWE
	requires_lust_consent = TRUE

/datum/action/cooldown/spell/succubus_presence/awe/can_affect(mob/living/carbon/human/target)
	if(target.walk_to_target)
		to_chat(owner, span_warning("[target]'s steps are already drawn elsewhere."))
		return FALSE
	return TRUE

/datum/action/cooldown/spell/succubus_presence/awe/cast(mob/living/carbon/human/cast_on)
	. = ..()
	if(!istype(cast_on) || !pay_essence())
		return
	cast_on.create_walk_to(SUCCUBUS_AWE_STEPS, owner)
	to_chat(cast_on, span_love("My eyes catch [owner]'s, and my feet carry me toward [owner.p_them()] before I think to stop them."))
	to_chat(owner, span_love("[cast_on]'s gaze softens, and [cast_on.p_they()] come[cast_on.p_s()] to me."))

/datum/action/cooldown/spell/succubus_presence/kneel
	name = "Kneel"
	desc = "Bear down on a mortal with my presence until their legs give way."
	button_icon_state = "dominate"
	cooldown_time = SUCCUBUS_KNEEL_COOLDOWN
	essence_cost = SUCCUBUS_COST_KNEEL

/datum/action/cooldown/spell/succubus_presence/kneel/cast(mob/living/carbon/human/cast_on)
	. = ..()
	if(!istype(cast_on) || !pay_essence())
		return
	new /obj/effect/temp_visual/dir_setting/curse(get_turf(cast_on), get_dir(owner, cast_on))
	cast_on.visible_message(
		span_warning("[cast_on] sinks to the ground beneath [owner]'s gaze!"),
		span_userdanger("[owner]'s presence crushes down on me, and my legs fold beneath me!"),
	)
	cast_on.Stun(SUCCUBUS_KNEEL_STUN)
	if(cast_on.body_position == STANDING_UP)
		cast_on.set_body_position(LYING_DOWN)

/datum/action/cooldown/spell/succubus_presence/summon
	name = "Summon"
	desc = "Seize a mortal I can see and pull them through the dark to my side."
	button_icon_state = "dream_summon"
	cooldown_time = SUCCUBUS_SUMMON_COOLDOWN
	essence_cost = SUCCUBUS_COST_SUMMON

/datum/action/cooldown/spell/succubus_presence/summon/can_affect(mob/living/carbon/human/target)
	var/area/target_area = get_area(target)
	var/area/caster_area = get_area(owner)
	if(HAS_TRAIT(target, TRAIT_NO_TELEPORT) || (target_area.area_flags & NO_TELEPORT) || (caster_area.area_flags & NO_TELEPORT))
		to_chat(owner, span_warning("Something in this place holds [target] where [target.p_they()] stand[target.p_s()]."))
		return FALSE
	return TRUE

/datum/action/cooldown/spell/succubus_presence/summon/cast(mob/living/carbon/human/cast_on)
	. = ..()
	if(!istype(cast_on) || !pay_essence())
		return
	cast_on.Immobilize(SUCCUBUS_SUMMON_DELAY)
	new /obj/effect/temp_visual/vamp_summon(get_turf(cast_on))
	new /obj/effect/temp_visual/vamp_summon/end(get_turf(owner))
	to_chat(cast_on, span_userdanger("The dark closes around me and drags me toward [owner]!"))
	to_chat(owner, span_love("I reach for [cast_on] through the dark."))
	addtimer(CALLBACK(src, PROC_REF(finish_summon), WEAKREF(cast_on)), SUCCUBUS_SUMMON_DELAY)

/datum/action/cooldown/spell/succubus_presence/summon/proc/finish_summon(datum/weakref/target_ref)
	var/mob/living/carbon/human/target = target_ref?.resolve()
	var/mob/living/caster = owner
	if(!target || !caster || target.stat == DEAD || caster.stat == DEAD)
		return
	var/turf/caster_turf = get_turf(caster)
	var/turf/origin = get_turf(target)
	if(!caster_turf || !origin || caster_turf.z != origin.z || get_dist(caster_turf, origin) > cast_range * 2)
		to_chat(caster, span_warning("[target] slips from my grasp."))
		return
	var/turf/destination = caster_turf
	for(var/turf/candidate as anything in shuffle(get_adjacent_open_turfs(caster_turf)))
		if(!candidate.is_blocked_turf())
			destination = candidate
			break
	if(!do_teleport(target, destination, no_effects = TRUE, channel = TELEPORT_CHANNEL_MAGIC))
		to_chat(caster, span_warning("[target] slips from my grasp."))
		return
	new /obj/effect/temp_visual/vamp_teleport(origin)
	target.visible_message(
		span_warning("[target] is wrenched out of the dark to [caster]'s side!"),
		span_userdanger("I stumble out of the dark beside [caster]!"),
	)

// --- Majesty: tier 4 aura --------------------------------------------------------------------------

/datum/action/cooldown/spell/undirected/succubus_majesty
	name = "Majesty"
	desc = "Unveil a terrible grandeur for a short while. Mortals who see me may drop what they hold, and they often cannot bring themselves to strike me."
	button_icon_state = "presence"
	has_visual_effects = FALSE
	antimagic_flags = NONE
	spell_flags = SPELL_IGNORE_SPELLBLOCK
	associated_skill = null
	charge_required = FALSE
	cooldown_time = SUCCUBUS_MAJESTY_COOLDOWN

/datum/action/cooldown/spell/undirected/succubus_majesty/before_cast(atom/cast_on)
	. = ..()
	if(. & SPELL_CANCEL_CAST)
		return
	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(owner)
	var/mob/living/living_owner = owner
	if(!succubus_antag || !istype(living_owner) || succubus_antag.get_succubus_contract_tier() < SUCCUBUS_PRESENCE_UNLOCK_TIER)
		return . | SPELL_CANCEL_CAST
	if(living_owner.has_status_effect(/datum/status_effect/succubus_majesty))
		to_chat(owner, span_warning("My majesty is already unveiled."))
		return . | SPELL_CANCEL_CAST
	if(succubus_antag.essence < SUCCUBUS_COST_MAJESTY)
		to_chat(owner, span_warning("I lack the essence to unveil my majesty."))
		return . | SPELL_CANCEL_CAST

/datum/action/cooldown/spell/undirected/succubus_majesty/cast(atom/cast_on)
	. = ..()
	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(owner)
	var/mob/living/living_owner = owner
	if(!succubus_antag || !istype(living_owner) || succubus_antag.essence < SUCCUBUS_COST_MAJESTY)
		return
	succubus_antag.adjust_essence(-SUCCUBUS_COST_MAJESTY)
	var/datum/status_effect/succubus_majesty/majesty = living_owner.apply_status_effect(/datum/status_effect/succubus_majesty)
	majesty?.sway_onlookers()

/// Held by the succubus while Majesty lasts. Each second it compels onlookers who have not yet been judged.
/datum/status_effect/succubus_majesty
	id = "succubus_majesty"
	duration = SUCCUBUS_MAJESTY_DURATION
	tick_interval = 1 SECONDS
	alert_type = null
	/// Onlookers who already faced the sway check, so wards and antimagic are tested once per Majesty.
	var/list/datum/weakref/judged_refs = list()
	/// Onlookers under compulsion. Their compulsion ends with this effect.
	var/list/datum/weakref/compelled_refs = list()

/datum/status_effect/succubus_majesty/on_apply()
	. = ..()
	owner.visible_message(
		span_boldwarning("[owner] seems to swell with a terrible, impossible grandeur!"),
		span_love("I let my majesty fill every eye that falls on me."),
	)

/datum/status_effect/succubus_majesty/tick()
	sway_onlookers()

/datum/status_effect/succubus_majesty/on_remove()
	for(var/datum/weakref/onlooker_ref as anything in compelled_refs)
		var/mob/living/onlooker = onlooker_ref.resolve()
		var/datum/status_effect/succubus_majesty_compulsion/compulsion = onlooker?.has_status_effect(/datum/status_effect/succubus_majesty_compulsion)
		if(compulsion?.get_majesty_source() == owner)
			qdel(compulsion)
	compelled_refs = null
	judged_refs = null
	to_chat(owner, span_notice("My majesty ebbs away."))
	return ..()

/datum/status_effect/succubus_majesty/proc/sway_onlookers()
	var/datum/antagonist/succubus/succubus_antag = IS_SUCCUBUS(owner)
	var/turf/origin = get_turf(owner)
	if(!succubus_antag || !origin || owner.stat != CONSCIOUS)
		return
	for(var/mob/living/carbon/human/onlooker in succubus_antag.get_line_of_sight(SUCCUBUS_PRESENCE_RANGE, owner))
		if(onlooker == owner || onlooker.stat != CONSCIOUS || onlooker.is_blind())
			continue
		var/datum/weakref/onlooker_ref = WEAKREF(onlooker)
		if(onlooker_ref in judged_refs)
			continue
		judged_refs += onlooker_ref
		if(!succubus_antag.can_presence_sway(onlooker, feedback = FALSE))
			continue
		if(onlooker.apply_status_effect(/datum/status_effect/succubus_majesty_compulsion, SUCCUBUS_MAJESTY_DURATION, owner))
			compelled_refs += onlooker_ref

/// Held by an onlooker under Majesty. Melee attacks against the succubus may falter.
/datum/status_effect/succubus_majesty_compulsion
	id = "succubus_majesty_compulsion"
	duration = SUCCUBUS_MAJESTY_DURATION
	tick_interval = STATUS_EFFECT_NO_TICK
	alert_type = /atom/movable/screen/alert/status_effect/succubus_majesty_compulsion
	var/datum/weakref/majesty_source_ref

/datum/status_effect/succubus_majesty_compulsion/on_creation(mob/living/new_owner, duration_override, mob/living/majesty_source)
	majesty_source_ref = WEAKREF(majesty_source)
	return ..()

/datum/status_effect/succubus_majesty_compulsion/proc/get_majesty_source()
	return majesty_source_ref?.resolve()

/datum/status_effect/succubus_majesty_compulsion/on_apply()
	. = ..()
	var/mob/living/majesty_source = get_majesty_source()
	if(!majesty_source)
		return FALSE
	RegisterSignal(owner, COMSIG_HUMAN_EARLY_UNARMED_ATTACK, PROC_REF(on_unarmed_attack))
	RegisterSignal(owner, COMSIG_MOB_ITEM_ATTACK, PROC_REF(on_item_attack))
	to_chat(owner, span_userdanger("[majesty_source]'s grandeur overwhelms me. I can barely think of raising a hand against [majesty_source.p_them()]."))
	if(!prob(SUCCUBUS_MAJESTY_DISARM_CHANCE))
		return
	var/obj/item/held_item = owner.get_active_held_item()
	if(held_item && owner.dropItemToGround(held_item))
		owner.visible_message(span_warning("[owner] lets [held_item] fall, overwhelmed by [majesty_source]'s presence!"))
	owner.stop_pulling()
	if(owner.cmode)
		owner.toggle_cmode()

/datum/status_effect/succubus_majesty_compulsion/on_remove()
	UnregisterSignal(owner, list(COMSIG_HUMAN_EARLY_UNARMED_ATTACK, COMSIG_MOB_ITEM_ATTACK))
	return ..()

/// Rolls the compulsion against an attack on the succubus. Returns TRUE when the attack falters.
/datum/status_effect/succubus_majesty_compulsion/proc/falters_against(atom/target)
	if(target != get_majesty_source() || !prob(SUCCUBUS_MAJESTY_ATTACK_CANCEL_CHANCE))
		return FALSE
	to_chat(owner, span_warning("I cannot bring myself to strike [target]!"))
	owner.changeNext_move(CLICK_CD_MELEE)
	return TRUE

/datum/status_effect/succubus_majesty_compulsion/proc/on_unarmed_attack(mob/living/source, atom/target, proximity)
	SIGNAL_HANDLER
	if(source.used_intent?.type == INTENT_HELP)
		return NONE
	if(falters_against(target))
		return COMPONENT_CANCEL_ATTACK_CHAIN
	return NONE

/datum/status_effect/succubus_majesty_compulsion/proc/on_item_attack(mob/living/source, mob/living/target, obj/item/weapon)
	SIGNAL_HANDLER
	if(!weapon?.force)
		return NONE
	if(falters_against(target))
		return COMPONENT_CANCEL_ATTACK_CHAIN
	return NONE

/atom/movable/screen/alert/status_effect/succubus_majesty_compulsion
	name = "Overwhelming Presence"
	desc = "Someone nearby radiates such grandeur that I can barely bring myself to act against them."
	icon_state = "debuff"
