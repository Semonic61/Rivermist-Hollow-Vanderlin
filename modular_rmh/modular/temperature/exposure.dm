/// How much faster exposure fades than it builds once the body is out of danger.
#define EXPOSURE_RECOVERY_RATE 2
/// A stage holds until exposure falls this far below the point where it started.
#define EXPOSURE_HYSTERESIS (30 SECONDS)
/// Share of normal hunger added each tick while the body is too cold.
#define COLD_HUNGER_FACTOR 0.25

/mob/living/carbon/human
	/// Time spent too cold, toward frostbite.
	var/cold_exposure = 0
	/// Time spent too hot, toward heatstroke.
	var/heat_exposure = 0

/mob/living/carbon
	COOLDOWN_DECLARE(breath_vapour_message_cd)

/// FALSE once the surroundings may no longer hurt us with cold or heat.
/mob/living/carbon/human/proc/can_take_environment_temperature_damage()
	return health > maxHealth * ENVIRONMENT_TEMPERATURE_HEALTH_FLOOR

/// Builds or eases frostbite and heatstroke from the body temperature. Runs every life tick.
/mob/living/carbon/human/proc/handle_temperature_exposure()
	if(stat == DEAD)
		return
	var/is_cold = bodytemperature < BODYTEMP_COLD_DAMAGE_LIMIT && !HAS_TRAIT(src, TRAIT_RESISTCOLD)
	var/is_hot = bodytemperature > BODYTEMP_HEATSTROKE_LIMIT && !HAS_TRAIT(src, TRAIT_RESISTHEAT) && !on_fire
	if(is_cold && !HAS_TRAIT(src, TRAIT_NOHUNGER))
		adjust_nutrition(-HUNGER_FACTOR * COLD_HUNGER_FACTOR)
	update_cold_exposure(is_cold, SSmobs.wait)
	update_heat_exposure(is_hot, SSmobs.wait)

/mob/living/carbon/human/proc/update_cold_exposure(is_cold, delta)
	cold_exposure = step_exposure(cold_exposure, is_cold, delta)
	update_exposure_effect(/datum/status_effect/debuff/temperature_exposure/cold, cold_exposure, delta)

/mob/living/carbon/human/proc/update_heat_exposure(is_hot, delta)
	heat_exposure = step_exposure(heat_exposure, is_hot, delta)
	update_exposure_effect(/datum/status_effect/debuff/temperature_exposure/heat, heat_exposure, delta)

/mob/living/carbon/human/proc/step_exposure(exposure, building, delta)
	if(building)
		return min(exposure + delta, EXPOSURE_MAX)
	return max(exposure - delta * EXPOSURE_RECOVERY_RATE, 0)

/// Applies, restages or removes the exposure effect to match the exposure.
/mob/living/carbon/human/proc/update_exposure_effect(effect_type, exposure, delta)
	var/datum/status_effect/debuff/temperature_exposure/effect = has_status_effect(effect_type)
	var/stage = get_exposure_stage(exposure, effect?.stage)
	if(!stage)
		if(effect)
			remove_status_effect(effect_type)
		return
	if(!effect)
		effect = apply_status_effect(effect_type)
		if(!effect)
			return
	effect.set_stage(stage)
	effect.exposure_tick(delta)

/// Stage for the given exposure. A stage already reached holds a little below its start, so it does not flicker.
/proc/get_exposure_stage(exposure, current_stage = 0)
	var/static/list/thresholds = list(EXPOSURE_STAGE_1, EXPOSURE_STAGE_2, EXPOSURE_STAGE_3)
	. = 0
	for(var/i in 1 to length(thresholds))
		if(exposure >= thresholds[i])
			. = i
	if(current_stage > . && exposure > thresholds[current_stage] - EXPOSURE_HYSTERESIS)
		return current_stage

/datum/status_effect/debuff/temperature_exposure
	id = "temperature_exposure"
	alert_type = null
	tick_interval = STATUS_EFFECT_NO_TICK
	duration = -1
	/// Current stage, from 1 to 3.
	var/stage = 0
	/// Alert for each stage.
	var/list/stage_alerts

/datum/status_effect/debuff/temperature_exposure/on_remove()
	while(stage)
		on_stage_lost(stage)
		stage--
	return ..()

/datum/status_effect/debuff/temperature_exposure/proc/set_stage(new_stage)
	if(new_stage == stage)
		return
	while(stage < new_stage)
		stage++
		on_stage_gained(stage)
	while(stage > new_stage)
		on_stage_lost(stage)
		stage--
	var/atom/movable/screen/alert/status_effect/alert = owner.throw_alert(id, stage_alerts[stage])
	if(alert)
		linked_alert = alert
		alert.attached_effect = src

/datum/status_effect/debuff/temperature_exposure/proc/on_stage_gained(gained_stage)
	return

/datum/status_effect/debuff/temperature_exposure/proc/on_stage_lost(lost_stage)
	return

/// Effects that repeat while the stage lasts, every life tick.
/datum/status_effect/debuff/temperature_exposure/proc/exposure_tick(delta)
	return

/atom/movable/screen/alert/status_effect/debuff/temperature_exposure
	icon_state = "debuff"

// Frostbite

/datum/status_effect/debuff/temperature_exposure/cold
	id = "cold_exposure"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/temperature_exposure/cold
	stage_alerts = list(
		/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/cold,
		/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/cold/numb,
		/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/cold/stiff,
	)
	/// Paralysis trait of the arm that froze stiff.
	var/stiff_arm_trait

/datum/status_effect/debuff/temperature_exposure/cold/nextmove_modifier()
	return stage >= 2 ? 1.25 : 1

/datum/status_effect/debuff/temperature_exposure/cold/on_stage_gained(gained_stage)
	switch(gained_stage)
		if(1)
			to_chat(owner, span_warning("The cold bites at my fingers and toes."))
		if(2)
			owner.add_actionspeed_modifier(/datum/actionspeed_modifier/numb_hands)
			to_chat(owner, span_danger("My hands have gone numb. Everything I do with them is clumsy."))
		if(3)
			var/list/arm_traits = list()
			if(owner.get_bodypart(BODY_ZONE_L_ARM))
				arm_traits[TRAIT_PARALYSIS_L_ARM] = "left arm"
			if(owner.get_bodypart(BODY_ZONE_R_ARM))
				arm_traits[TRAIT_PARALYSIS_R_ARM] = "right arm"
			if(!length(arm_traits))
				return
			stiff_arm_trait = pick(arm_traits)
			ADD_TRAIT(owner, stiff_arm_trait, "[type]")
			to_chat(owner, span_userdanger("My [arm_traits[stiff_arm_trait]] has frozen stiff. I cannot move it."))

/datum/status_effect/debuff/temperature_exposure/cold/on_stage_lost(lost_stage)
	switch(lost_stage)
		if(1)
			to_chat(owner, span_notice("Warmth creeps back into my fingers and toes."))
		if(2)
			owner.remove_actionspeed_modifier(/datum/actionspeed_modifier/numb_hands)
			to_chat(owner, span_notice("Feeling returns to my hands."))
		if(3)
			if(!stiff_arm_trait)
				return
			REMOVE_TRAIT(owner, stiff_arm_trait, "[type]")
			stiff_arm_trait = null
			to_chat(owner, span_notice("My arm thaws enough to move again."))

/datum/actionspeed_modifier/numb_hands
	multiplicative_slowdown = 0.3

/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/cold
	name = "Frostnip"
	desc = "The cold is biting at my fingers and toes. I need shelter, a fire or warmer clothes."

/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/cold/numb
	name = "Numb Hands"
	desc = "My hands are numb and clumsy. Warmth will bring them back."

/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/cold/stiff
	name = "Frozen Stiff"
	desc = "One of my arms has frozen stiff. It will move again once I warm up."

// Heatstroke

/datum/status_effect/debuff/temperature_exposure/heat
	id = "heat_exposure"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/temperature_exposure/heat
	stage_alerts = list(
		/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/heat,
		/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/heat/dizzy,
		/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/heat/faint,
	)

/datum/status_effect/debuff/temperature_exposure/heat/on_stage_gained(gained_stage)
	switch(gained_stage)
		if(1)
			to_chat(owner, span_warning("Sweat pours off me and my throat is parched."))
		if(2)
			to_chat(owner, span_danger("My head swims in this heat and I tire quickly."))
		if(3)
			to_chat(owner, span_userdanger("The heat is too much. My legs could give out at any moment."))

/datum/status_effect/debuff/temperature_exposure/heat/on_stage_lost(lost_stage)
	switch(lost_stage)
		if(1)
			owner.remove_stress(/datum/stress_event/overheated)
			to_chat(owner, span_notice("The worst of the heat leaves me."))
		if(2)
			to_chat(owner, span_notice("My head clears."))
		if(3)
			to_chat(owner, span_notice("I feel steadier on my feet."))

/datum/status_effect/debuff/temperature_exposure/heat/exposure_tick(delta)
	var/mob/living/carbon/carbon_owner = owner
	if(istype(carbon_owner) && !HAS_TRAIT(carbon_owner, TRAIT_NOHUNGER))
		carbon_owner.adjust_hydration(-THIRST_FACTOR * min(stage, 2))
	owner.add_stress(/datum/stress_event/overheated)
	if(stage < 2)
		return
	slow_stamina_recovery()
	if(prob(8))
		owner.adjust_dizzy_up_to(4 SECONDS, 10 SECONDS)
	if(stage < 3 || owner.body_position == LYING_DOWN || !prob(4))
		return
	owner.visible_message(span_warning("[owner] sways and collapses in the heat!"), span_userdanger("The world tilts and I collapse!"))
	owner.Knockdown(3 SECONDS)

/// Takes back half of the stamina the owner just recovered. The sum follows update_stamina().
/datum/status_effect/debuff/temperature_exposure/heat/proc/slow_stamina_recovery()
	if(HAS_TRAIT(owner, TRAIT_NOSTAMINA) || owner.stamina <= 0 || world.time <= owner.last_fatigued + 2 SECONDS)
		return
	var/recovered = 10 + 40 * max(1, owner.energy) / max(owner.max_energy, 1)
	if(HAS_TRAIT(owner, TRAIT_MISSING_NOSE))
		recovered *= 0.5
	if(HAS_TRAIT(owner, TRAIT_NOENERGY))
		recovered = 50
	owner.stamina = min(owner.stamina + recovered * 0.5, owner.maximum_stamina)

/datum/stress_event/overheated
	desc = "<span class='red'>This heat is wearing me down.</span>"
	timer = 1 MINUTES
	stress_change = 2

/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/heat
	name = "Overheated"
	desc = "I am sweating and parched. Shade, water or lighter clothes would help."

/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/heat/dizzy
	name = "Heat Sickness"
	desc = "My head swims and I tire quickly. I need to cool down."

/atom/movable/screen/alert/status_effect/debuff/temperature_exposure/heat/faint
	name = "Heatstroke"
	desc = "I could collapse at any moment. I must get out of the heat."

#undef EXPOSURE_RECOVERY_RATE
#undef EXPOSURE_HYSTERESIS
#undef COLD_HUNGER_FACTOR
