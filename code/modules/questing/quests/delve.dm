/// Every generated Delve contract still alive, posted or claimed.
GLOBAL_LIST_EMPTY(delve_contracts)

// Posted by the shared board only; it names one standalone dungeon entrance instead of a quest landmark.
/datum/quest/delve
	quest_type = QUEST_DELVE
	contract_group = QUEST_GROUP_BOUNTIES
	minimum_tier = QUEST_TIER_RISKY
	maximum_tier = QUEST_TIER_DEADLY
	/// The named entrance; never a hard reference.
	var/datum/weakref/entrance_ref
	/// REF text of the named entrance; trophies from its dungeon carry the same key.
	var/entrance_key
	/// Plain text naming the entrance and the area it stands in.
	var/entrance_text = ""
	/// Trophy the dungeon's last guardian drops while this contract is open.
	var/obj/item/delve_trophy/trophy_type
	/// Quest risk value of one guardian, for Clear Out pay.
	var/guardian_risk = 0
	/// Guardians counted for Clear Out pay.
	var/guardian_count = 0
	/// The trophy already dropped for this contract, so one contract yields one trophy at a time.
	var/datum/weakref/trophy_ref

/datum/quest/delve/Destroy()
	GLOB.delve_contracts -= src
	entrance_ref = null
	trophy_ref = null
	return ..()

/datum/quest/delve/picks_own_anchor()
	return TRUE

/datum/quest/delve/pick_contract_anchor(contract_tier)
	var/list/candidates = list()
	for(var/obj/structure/dungeon_entrance/entrance as anything in GLOB.delve_entrances)
		if(entrance.get_delve_tier() == contract_tier && entrance.can_post_delve_contract())
			candidates += entrance
	return length(candidates) ? pick(candidates) : null

/datum/quest/delve/can_generate_for_world()
	var/unclaimed = 0
	for(var/datum/quest/delve/contract as anything in GLOB.delve_contracts)
		if(!contract.quest_receiver_reference && !contract.complete)
			unclaimed++
	if(unclaimed >= QUEST_DELVE_BOARD_MAX)
		return FALSE
	for(var/obj/structure/dungeon_entrance/entrance as anything in GLOB.delve_entrances)
		if(entrance.can_post_delve_contract())
			return TRUE
	return FALSE

/datum/quest/delve/generate(obj/structure/dungeon_entrance/entrance)
	if(!istype(entrance) || !entrance.can_post_delve_contract())
		return FALSE
	entrance_ref = WEAKREF(entrance)
	entrance_key = REF(entrance)
	entrance_text = entrance.get_delve_location_text()
	trophy_type = entrance.delve_trophy_type
	guardian_risk = entrance.delve_guardian_risk
	guardian_count = entrance.delve_guardian_count
	requested_tier = entrance.get_delve_tier()
	threat_tier = requested_tier
	target_spawn_area = get_area_name(entrance)
	// The base proc expects a quest landmark, so the anchor and map modifiers are set here.
	..(null)
	set_target_anchor(entrance)
	apply_map_modifiers(get_turf(entrance))
	var/datum/threat_region/target_region = SSregionthreat?.get_region_for_turf(get_turf(entrance))
	if(target_region)
		threat_region_name = target_region.region_name
	GLOB.delve_contracts += src
	RegisterSignal(entrance, COMSIG_DUNGEON_ENTRANCE_CLEARED, PROC_REF(on_entrance_cleared))
	RegisterSignal(entrance, COMSIG_PARENT_QDELETING, PROC_REF(on_entrance_deleted))
	return TRUE

/datum/quest/delve/get_title()
	if(title)
		return title
	var/obj/structure/dungeon_entrance/entrance = entrance_ref?.resolve()
	return entrance ? "Delve into the [entrance.name]" : "Delve into a lair"

/datum/quest/delve/get_objective_text()
	return "Clear the lair below [entrance_text] and bring back the [initial(trophy_type.name)] with this scroll. Whoever carries both may turn them in."

/datum/quest/delve/get_location_text()
	return entrance_text ? "Below [entrance_text]." : "Location unknown."

/datum/quest/delve/get_risk_score(turf/target_turf)
	return guardian_risk + QUEST_CLEAR_OUT_RISK_BONUS

/// Clear Out scale: guardian risk times guardian count, then the map and distance modifiers.
/datum/quest/delve/calculate_reward(turf/target_turf)
	var/base_total = max(1, guardian_risk) * max(1, guardian_count) * QUEST_CLEAR_OUT_REWARD_MULTIPLIER
	base_total *= map_reward_modifier
	base_total *= (1 + distance_bonus_mult)
	return max(0, ROUND_UP(base_total))

/// Always the plain share of the reward, never the fixed Deadly deposit.
/datum/quest/delve/calculate_deposit(reward_override)
	var/reward_reference = isnum(reward_override) ? reward_override : reward_amount
	if(reward_reference <= 0)
		reward_reference = calculate_reward(get_target_anchor_turf())
	var/deposit = clamp(ROUND_UP(reward_reference * QUEST_DEPOSIT_RATE), QUEST_MIN_DEPOSIT, QUEST_MAX_DEPOSIT)
	if(deposit >= reward_reference)
		deposit = max(QUEST_MIN_DEPOSIT, ROUND_UP(reward_reference * 0.5))
	return deposit

/// TRUE once someone has claimed this contract and it is not finished.
/datum/quest/delve/proc/is_claimed_and_open()
	return !complete && !being_destroyed && !!quest_receiver_reference

/datum/quest/delve/can_claim(mob/user)
	return !get_delve_contract_held_by(user)

/datum/quest/delve/accepts_bearer_turn_in(mob/user, obj/item/paper/scroll/quest/scroll, turf/input_point)
	if(!scroll || !user)
		return FALSE
	return get(scroll, /mob/living) == user || (input_point && scroll.loc == input_point)

/datum/quest/delve/uses_turn_in_goods()
	return TRUE

/datum/quest/delve/has_turn_in_goods(turf/input_point, mob/user)
	return !!find_matching_trophy(input_point, user)

/datum/quest/delve/try_collect_turn_in_goods(turf/input_point, mob/user)
	var/obj/item/delve_trophy/trophy = find_matching_trophy(input_point, user)
	if(!trophy)
		return FALSE
	qdel(trophy)
	mark_complete()
	return TRUE

/datum/quest/delve/get_turn_in_goods_report(turf/input_point, mob/user)
	var/wanted = "the [initial(trophy_type.name)] from below [entrance_text]"
	var/list/trophies = find_turn_in_goods(input_point, user, /obj/item/delve_trophy)
	if(length(trophies))
		var/obj/item/delve_trophy/wrong_trophy = trophies[1]
		return "The ledger refuses [wrong_trophy]: this contract asks for [wanted]."
	return "The ledger needs [wanted], brought together with this scroll."

/// A trophy on the input turf or carried by the user that came from this contract's dungeon.
/datum/quest/delve/proc/find_matching_trophy(turf/input_point, mob/user)
	if(!entrance_key)
		return null
	for(var/obj/item/delve_trophy/trophy as anything in find_turn_in_goods(input_point, user, /obj/item/delve_trophy))
		if(trophy.entrance_key == entrance_key)
			return trophy
	return null

/// Drops this contract's trophy where the dungeon's last guardian fell.
/datum/quest/delve/proc/on_entrance_cleared(obj/structure/dungeon_entrance/source, datum/pocket_dimension/dungeon/instance, mob/living/last_guardian, list/mob/living/clearers)
	SIGNAL_HANDLER
	if(!is_claimed_and_open() || !last_guardian || !ispath(trophy_type, /obj/item/delve_trophy))
		return
	var/obj/item/delve_trophy/existing = trophy_ref?.resolve()
	if(!QDELETED(existing))
		return
	var/turf/drop_turf = get_turf(last_guardian)
	if(!drop_turf && instance)
		drop_turf = instance.get_drop_turf(null)
	if(!drop_turf)
		return
	var/obj/item/delve_trophy/trophy = new trophy_type(drop_turf)
	trophy.bind_to_entrance(entrance_key, entrance_text)
	trophy_ref = WEAKREF(trophy)
	for(var/mob/living/clearer as anything in clearers)
		to_chat(clearer, span_notice("[last_guardian] leaves behind [trophy]. The guild ledger takes it as proof for a Delve contract."))

/// An unclaimed posting for a vanished entrance is withdrawn; a claimed one keeps its scroll and trophy key.
/datum/quest/delve/proc/on_entrance_deleted(obj/structure/dungeon_entrance/source)
	SIGNAL_HANDLER
	entrance_ref = null
	if(!complete && !quest_receiver_reference && SSquestboard?.is_posted(src))
		expire_posting("its dungeon entrance is gone")

/// The open Delve contract the user claimed, if any.
/proc/get_delve_contract_held_by(mob/user)
	if(!user)
		return null
	for(var/datum/quest/delve/contract as anything in GLOB.delve_contracts)
		if(!contract.complete && contract.quest_receiver_reference?.resolve() == user)
			return contract
	return null
