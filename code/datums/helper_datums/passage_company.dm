// Bringing pulled, grab-held and carried movables along through passages that move a mob by forceMove.

/// What comes along when src takes a passage: what it pulls, holds in a grab or carries.
/mob/living/proc/get_passage_company()
	var/list/atom/movable/company = list()
	if(pulling && !QDELETED(pulling))
		company += pulling
	for(var/obj/item/grabbing/grab_item in held_items)
		var/atom/movable/grabbed = grab_item.grabbed
		if(ismovable(grabbed) && !QDELETED(grabbed))
			company |= grabbed
	if(length(buckled_mobs))
		company |= buckled_mobs
	// Whoever rides on a companion comes too.
	var/index = 1
	while(index <= length(company))
		var/atom/movable/companion = company[index]
		index++
		if(length(companion.buckled_mobs))
			company |= companion.buckled_mobs
	company -= src
	for(var/atom/movable/companion as anything in company)
		if(!isturf(companion.loc))
			company -= companion
	return company

/// Moves src with move_self and brings its company along; returns what move_self returned.
/// can_follow(companion) or move_follower(companion, turf) returning FALSE leaves that companion behind, let go.
/// Without move_follower, companions land on src's new turf. Company defaults to get_passage_company().
/mob/living/proc/pass_with_company(datum/callback/move_self, datum/callback/can_follow = null, datum/callback/move_follower = null, list/atom/movable/company = null)
	if(isnull(company))
		company = get_passage_company()
	var/list/atom/movable/followers = list()
	var/list/atom/movable/refused = list()
	for(var/atom/movable/companion as anything in company)
		if(QDELETED(companion) || companion == src)
			continue
		if(can_follow && !can_follow.Invoke(companion))
			refused += companion
			continue
		followers += companion

	// The zMove guard: while flagged, a forced move does not break the pull or the carry.
	var/list/atom/movable/movers = followers + src
	var/list/atom/movable/flagged = list()
	for(var/atom/movable/mover as anything in movers)
		if(!mover.currently_z_moving)
			mover.currently_z_moving = CURRENTLY_Z_MOVING_GENERIC
			flagged += mover

	. = move_self.Invoke()
	if(.)
		var/turf/destination = get_turf(src)
		for(var/atom/movable/follower as anything in followers)
			if(QDELETED(follower))
				continue
			if(!destination)
				refused += follower
				continue
			if(move_follower)
				if(!move_follower.Invoke(follower, destination))
					refused += follower
				continue
			if(follower.loc != destination)
				follower.forceMove(destination)

	for(var/atom/movable/mover as anything in flagged)
		if(!QDELETED(mover))
			mover.set_currently_z_moving(FALSE, forced = TRUE)
	if(!.)
		return
	for(var/atom/movable/left_behind as anything in refused)
		if(!QDELETED(left_behind))
			leave_passage_companion(left_behind)
	for(var/atom/movable/mover as anything in movers)
		if(!QDELETED(mover))
			mover.check_pulling()

/// Lets go of a companion that could not come through a passage.
/mob/living/proc/leave_passage_companion(atom/movable/companion)
	if(ismob(companion) && (companion in buckled_mobs))
		unbuckle_mob(companion, force = TRUE)
	if(pulling == companion)
		stop_pulling()
	to_chat(src, span_warning("I can't bring [companion] through."))
