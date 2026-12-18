/datum/ai_controller/orc
	movement_delay = 0.6 SECONDS

	ai_movement = /datum/ai_movement/hybrid_pathing

	blackboard = list(
		BB_TARGETTING_DATUM = new /datum/targetting_datum/basic()
	)

	planning_subtrees = list(
		/datum/ai_planning_subtree/kidnap_defeated_prey,
		/datum/ai_planning_subtree/aggro_find_target,
		/datum/ai_planning_subtree/basic_melee_attack_subtree,
	)

	idle_behavior = /datum/idle_behavior/idle_random_walk

/datum/ai_controller/orc_ranged
	movement_delay = 0.7 SECONDS

	ai_movement = /datum/ai_movement/hybrid_pathing

	blackboard = list(
		BB_TARGETTING_DATUM = new /datum/targetting_datum/basic()
	)

	planning_subtrees = list(
		/datum/ai_planning_subtree/kidnap_defeated_prey,
		/datum/ai_planning_subtree/aggro_find_target,
		/datum/ai_planning_subtree/spacing/ranged,
		/datum/ai_planning_subtree/basic_melee_attack_subtree/opportunistic,
		/datum/ai_planning_subtree/basic_ranged_attack_subtree,
	)

	idle_behavior = /datum/idle_behavior/idle_random_walk

/// Orcs proper hunt willing humanoids; the base lists stay unchanged for the skeletons sharing them.
/datum/ai_controller/orc/greenskin
	horny_pref_family_flag = HORNY_MOB_TYPE_HUMANOIDS

	planning_subtrees = list(
		/datum/ai_planning_subtree/kidnap_defeated_prey,
		/datum/ai_planning_subtree/simple_find_horny,
		/datum/ai_planning_subtree/horny,
		/datum/ai_planning_subtree/aggro_find_target,
		/datum/ai_planning_subtree/basic_melee_attack_subtree,
	)

/datum/ai_controller/orc_ranged/greenskin
	horny_pref_family_flag = HORNY_MOB_TYPE_HUMANOIDS

	planning_subtrees = list(
		/datum/ai_planning_subtree/kidnap_defeated_prey,
		/datum/ai_planning_subtree/simple_find_horny,
		/datum/ai_planning_subtree/horny,
		/datum/ai_planning_subtree/aggro_find_target,
		/datum/ai_planning_subtree/spacing/ranged,
		/datum/ai_planning_subtree/basic_melee_attack_subtree/opportunistic,
		/datum/ai_planning_subtree/basic_ranged_attack_subtree,
	)

/// Skeletons hunt as undead; their bone cock picks the funny-bone acts.
/datum/ai_controller/orc/skeleton
	horny_pref_family_flag = HORNY_MOB_TYPE_UNDEAD

	planning_subtrees = list(
		/datum/ai_planning_subtree/kidnap_defeated_prey,
		/datum/ai_planning_subtree/aggro_find_target,
		/datum/ai_planning_subtree/simple_find_horny,
		/datum/ai_planning_subtree/horny,
		/datum/ai_planning_subtree/basic_melee_attack_subtree,
	)

/datum/ai_controller/orc_ranged/skeleton
	horny_pref_family_flag = HORNY_MOB_TYPE_UNDEAD

	planning_subtrees = list(
		/datum/ai_planning_subtree/kidnap_defeated_prey,
		/datum/ai_planning_subtree/aggro_find_target,
		/datum/ai_planning_subtree/simple_find_horny,
		/datum/ai_planning_subtree/horny,
		/datum/ai_planning_subtree/spacing/ranged,
		/datum/ai_planning_subtree/basic_melee_attack_subtree/opportunistic,
		/datum/ai_planning_subtree/basic_ranged_attack_subtree,
	)
