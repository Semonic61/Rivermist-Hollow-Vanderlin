// Shared swallow capture parts: who may be taken, what comes off first, and the drop into a stomach pocket.

/// Mirrors ambushable() minus its post-ambush grace; a pacifist is taken only by a capture they opted into.
/proc/horny_swallow_can_snatch(mob/living/victim, family_flag)
	if(!victim.mind || victim.stat || (victim.status_flags & GODMODE))
		return FALSE
	if(!victim.ambushable || HAS_TRAIT(victim, TRAIT_NOAMBUSH))
		return FALSE
	if(HAS_TRAIT(victim, TRAIT_PACIFISM))
		return !victim.has_status_effect(/datum/status_effect/defeat_knockout) && horny_swallow_consents(victim, family_flag)
	return TRUE

/// TRUE when the victim opted into this mob family and either mob sex; swallowers are treated as sexless.
/proc/horny_swallow_consents(mob/living/victim, family_flag)
	if(!ishuman(victim) || victim.stat == DEAD || victim.status_flags & GODMODE)
		return FALSE
	if(HAS_TRAIT(victim, TRAIT_DEFEAT_REFUSE_ADVANCES))
		return FALSE
	if(!(victim.get_cached_horny_mob_family_flags() & family_flag))
		return FALSE
	return !!victim.get_cached_horny_mob_pref_flags()

/// Worn items a swallower goes for, in order: gear, outer layers, stockings, then underwear.
/proc/horny_swallow_strip_order(mob/living/carbon/human/victim)
	. = list(victim.beltl, victim.beltr, victim.belt, victim.backl, victim.backr, victim.cloak, victim.wear_armor)
	if(horny_swallow_strippable_armour(victim.wear_neck))
		. += victim.wear_neck
	. += victim.head
	if(!istype(victim.wear_mask, /obj/item/clothing/face/spectacles))
		. += victim.wear_mask
	. += victim.gloves
	if(horny_swallow_strippable_armour(victim.wear_wrists))
		. += victim.wear_wrists
	. += list(victim.armsleeves, victim.shoes, victim.wear_shirt, victim.wear_pants, victim.legwear_socks, victim.undershirt, victim.bra, victim.underwear)

/// Neck and wrist pieces come off only when they have an armour class; jewellery and collars stay.
/proc/horny_swallow_strippable_armour(obj/item/clothing/piece)
	return istype(piece) && piece.armor_class > ARMOR_CLASS_NONE

/// Tears a removed sewn garment by tear_ratio, never down to breaking; smithed and storage items are spared.
/proc/horny_swallow_tear_garment(obj/item/garment, tear_ratio)
	if(QDELETED(garment) || garment.obj_broken || istype(garment, /obj/item/storage))
		return FALSE
	if(garment.anvilrepair && !garment.sewrepair)
		return FALSE
	var/break_point = garment.integrity_failure * garment.max_integrity
	var/damage = min(garment.max_integrity * tear_ratio, garment.get_integrity() - break_point - 1)
	if(damage < DAMAGE_PRECISION)
		return FALSE
	return garment.take_damage(damage, BRUTE, "", FALSE) > 0

/// Throws a stripped item to a free turf near center.
/proc/horny_swallow_throw_garment(obj/item/garment, atom/center)
	var/list/landing_turfs = list()
	for(var/turf/open/candidate in orange(2, center))
		if(!candidate.is_blocked_turf(TRUE))
			landing_turfs += candidate
	if(length(landing_turfs))
		garment.throw_at(pick(landing_turfs), 2, 1)

/// Takes the next piece off; returns list(garment, old name, "stockings"/"gear"/"torn"/"pried"), or null when nothing is left.
/proc/horny_swallow_take_garment(mob/living/carbon/human/victim, mob/living/stripper, tear_ratio)
	var/list/gear = list(victim.beltl, victim.beltr, victim.belt, victim.backl, victim.backr)
	for(var/obj/item/garment as anything in horny_swallow_strip_order(victim))
		if(!garment || garment.loc != victim || !garment.canStrip(stripper, victim))
			continue
		// Stockings are torn where they sit and never removed; torn or untearable ones stay.
		if(garment == victim.legwear_socks)
			var/obj/item/clothing/legwears/stockings = garment
			if(!istype(stockings) || stockings.obj_broken)
				continue
			var/stockings_name = stockings.name
			if(!stockings.tear_open())
				continue
			return list(stockings, stockings_name, "stockings")
		var/garment_name = garment.name
		var/is_gear = (garment in gear)
		if(!victim.dropItemToGround(garment))
			continue
		if(is_gear)
			return list(garment, garment_name, "gear")
		if(horny_swallow_tear_garment(garment, tear_ratio))
			return list(garment, garment_name, "torn")
		return list(garment, garment_name, "pried")
	return null

/// Horny defeat knockout, then into the captor's pocket; on failure the added knockout is undone.
/proc/horny_swallow_into_pocket(mob/living/victim, mob/living/captor, profile_type, list/captor_faction, stable_key)
	var/added_knockout = !victim.has_status_effect(/datum/status_effect/defeat_knockout)
	// The swallow is a horny defeat, so the knockout must carry a horny snapshot, not a stale one.
	if(added_knockout && !victim.enter_defeat(DEFEAT_REASON_HORNY, DEFEAT_SEVERITY_NORMAL, captor))
		var/datum/defeat_snapshot/snapshot = new
		if(iscarbon(victim) && snapshot.capture_from(victim, DEFEAT_REASON_HORNY, DEFEAT_SEVERITY_NORMAL, captor))
			victim.last_defeat_snapshot = snapshot
		else
			qdel(snapshot)
		victim.apply_status_effect(/datum/status_effect/defeat_knockout)
	if(victim.kidnap_to_pocket(profile_type, captor, captor_faction, stable_key))
		return TRUE
	if(added_knockout)
		victim.remove_status_effect(/datum/status_effect/defeat_knockout)
	return FALSE
