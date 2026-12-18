/datum/ai_planning_subtree/wave_defense
	operational_datums = list(
		/datum/ai_behavior/wave_attack_point,
		/datum/ai_behavior/wave_attack_target,
		/datum/ai_behavior/wave_occupy_point,
	)

/datum/ai_planning_subtree/wave_defense/SelectBehaviors(datum/ai_controller/controller, delta_time)
	var/datum/wave_defense_coordinator/coordinator = controller.blackboard[BB_WAVE_COORDINATOR]
	if(!coordinator || coordinator.wave_state == WAVE_FAILED || coordinator.wave_state == WAVE_COMPLETE)
		return

	var/atom/wave_attack_target = controller.blackboard[BB_WAVE_ATTACK_TARGET]
	if(wave_attack_target && !QDELETED(wave_attack_target))
		controller.queue_behavior(/datum/ai_behavior/wave_attack_target, BB_WAVE_ATTACK_TARGET)
		return SUBTREE_RETURN_FINISH_PLANNING
	if(wave_attack_target)
		controller.clear_blackboard_key(BB_WAVE_ATTACK_TARGET)

	// Let the participant's native combat subtrees handle ordinary enemies, unless it cannot close in on them.
	var/atom/combat_target = controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET] || controller.blackboard[BB_HIGHEST_THREAT_MOB]
	if(combat_target && !gives_up_on(controller, combat_target))
		return

	var/atom/target_point = coordinator.get_current_point()
	if(!target_point)
		return

	controller.set_blackboard_key(BB_WAVE_TARGET_POINT, target_point)
	switch(coordinator.wave_state)
		if(WAVE_ADVANCING)
			controller.queue_behavior(/datum/ai_behavior/wave_attack_point, BB_WAVE_TARGET_POINT)
		if(WAVE_OCCUPYING)
			controller.queue_behavior(/datum/ai_behavior/wave_occupy_point, BB_WAVE_TARGET_POINT)

	return SUBTREE_RETURN_FINISH_PLANNING

/// TRUE once the pawn chased target for WAVE_DEFENSE_CHASE_GIVE_UP without closing in or being hit.
/// The target is then dropped and ignored for WAVE_DEFENSE_IGNORE_TIME, so a mob behind a locked door cannot hold the wave.
/datum/ai_planning_subtree/wave_defense/proc/gives_up_on(datum/ai_controller/controller, atom/target)
	if(!wave_participant_ignores(controller, target))
		var/distance = get_dist(controller.pawn, target)
		if(controller.blackboard[BB_WAVE_CHASE_TARGET] != target || distance <= 1 || distance < controller.blackboard[BB_WAVE_CHASE_BEST_DISTANCE])
			controller.set_blackboard_key(BB_WAVE_CHASE_TARGET, target)
			controller.set_blackboard_key(BB_WAVE_CHASE_BEST_DISTANCE, distance)
			controller.set_blackboard_key(BB_WAVE_CHASE_PROGRESS_AT, world.time)
			return FALSE
		var/progress_at = max(controller.blackboard[BB_WAVE_CHASE_PROGRESS_AT], controller.blackboard[BB_LAST_ATTACKED_AT])
		if(world.time < progress_at + WAVE_DEFENSE_CHASE_GIVE_UP)
			return FALSE
		controller.set_blackboard_key_assoc_lazylist(BB_WAVE_IGNORED_TARGETS, target, world.time + WAVE_DEFENSE_IGNORE_TIME)

	if(controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET] == target)
		controller.clear_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET)
	if(controller.blackboard[BB_HIGHEST_THREAT_MOB] == target)
		controller.clear_blackboard_key(BB_HIGHEST_THREAT_MOB)
	var/list/aggro_table = controller.blackboard[BB_MOB_AGGRO_TABLE]
	aggro_table?.Remove(target)
	controller.clear_blackboard_key(BB_WAVE_CHASE_TARGET)
	return TRUE

/proc/wave_participant_ignores(datum/ai_controller/controller, atom/target)
	var/list/ignored = controller.blackboard[BB_WAVE_IGNORED_TARGETS]
	return ignored && ignored[target] > world.time
