/// The mimic never hunts; its only horny act swallows a consenting victim who opens or bumps it.
/datum/ai_controller/mimic
	horny_profile_type = /datum/horny_family_profile/beasts/mimic
	movement_delay = 0.8 SECONDS

	ai_movement = /datum/ai_movement/hybrid_pathing
	horny_pref_family_flag = HORNY_MOB_TYPE_BEASTS

	blackboard = list(
		BB_TARGETTING_DATUM = new /datum/targetting_datum/basic/allow_items/mimic()

	)

	planning_subtrees = list(
		/datum/ai_planning_subtree/simple_find_target/mimic,
		/datum/ai_planning_subtree/basic_melee_attack_subtree/mimic,

		/datum/ai_planning_subtree/find_dead_bodies/mimic,
		/datum/ai_planning_subtree/eat_dead_body/mimic,
	)

	idle_behavior = /datum/idle_behavior/nothing

/// Leaves consenting players for the swallow instead of biting them.
/datum/targetting_datum/basic/allow_items/mimic

/datum/targetting_datum/basic/allow_items/mimic/should_prioritize_horny_targets(mob/living/living_mob)
	return TRUE

// The mimic is sexless like the maneater: either mob-sex preference counts.
/datum/targetting_datum/basic/allow_items/mimic/is_horny_pref_target(mob/living/living_mob, atom/target)
	var/family_flag = living_mob?.ai_controller?.horny_pref_family_flag
	return family_flag && isliving(target) && horny_swallow_consents(target, family_flag)
