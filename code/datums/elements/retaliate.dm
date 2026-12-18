/**
 * Attached to a mob with an AI controller, passes things which have damaged it to a blackboard.
 * The AI controller is responsible for doing anything with that information.
 */
/datum/element/ai_retaliate

/datum/element/ai_retaliate/Attach(datum/target)
	. = ..()
	if(!ismob(target))
		return ELEMENT_INCOMPATIBLE
	target.AddElement(/datum/element/relay_attackers)
	RegisterSignal(target, COMSIG_ATOM_WAS_ATTACKED, PROC_REF(on_attacked))

/datum/element/ai_retaliate/Detach(datum/source, ...)
	. = ..()
	UnregisterSignal(source, COMSIG_ATOM_WAS_ATTACKED)

/// Add an attacking atom to a blackboard list of things which attacked us
/datum/element/ai_retaliate/proc/on_attacked(mob/victim, atom/attacker)
	SIGNAL_HANDLER
	if (!victim.ai_controller)
		return
	var/datum/targetting_datum/targetting_datum = victim.ai_controller.blackboard[BB_TARGETTING_DATUM]
	if(!horny_ai_counts_partner_hits(victim.ai_controller, attacker))
		targetting_datum?.set_horny_target_hostile(victim, attacker)
	victim.ai_controller.add_blackboard_key_assoc_lazylist(BB_BASIC_MOB_RETALIATE_LIST, attacker, world.time)

/// Marks a player as having harmed victim; packmates of the same sworn faction in view share the grudge.
/proc/record_mob_grudge(mob/living/victim, mob/living/attacker)
	if(!istype(victim) || !istype(attacker) || victim == attacker || !attacker.ckey || !victim.ai_controller)
		return
	victim.ai_controller.add_blackboard_key_assoc_lazylist(BB_MOB_GRUDGES, attacker, world.time)
	for(var/mob/living/packmate in oview(MOB_GRUDGE_PACK_RANGE, victim))
		if(packmate == attacker || packmate.client || !packmate.ai_controller || packmate.stat >= DEAD)
			continue
		if(packmate.ai_targeting_shares_sworn_faction(victim))
			packmate.ai_controller.add_blackboard_key_assoc_lazylist(BB_MOB_GRUDGES, attacker, world.time)

/// On players: spells aimed at hostile mobs count as harm, and a fall near a hunter brings a yield hint.
/datum/element/mob_mercy

/datum/element/mob_mercy/Attach(datum/target)
	. = ..()
	if(!isliving(target))
		return ELEMENT_INCOMPATIBLE
	RegisterSignal(target, COMSIG_MOB_AFTER_SPELL_CAST, PROC_REF(on_spell_cast), override = TRUE)
	RegisterSignal(target, COMSIG_LIVING_SET_BODY_POSITION, PROC_REF(on_body_position), override = TRUE)

/datum/element/mob_mercy/Detach(datum/source, ...)
	. = ..()
	UnregisterSignal(source, list(COMSIG_MOB_AFTER_SPELL_CAST, COMSIG_LIVING_SET_BODY_POSITION))

/// A spell cast on or beside a hostile mob earns that mob's grudge.
/datum/element/mob_mercy/proc/on_spell_cast(mob/living/caster, datum/action/cooldown/spell/spell, atom/cast_on)
	SIGNAL_HANDLER
	if(!caster.ckey || !cast_on || cast_on == caster)
		return
	if(isliving(cast_on))
		caster.harm_hostile_mob_by_spell(cast_on)
		return
	var/turf/aimed_turf = get_turf(cast_on)
	if(!aimed_turf)
		return
	for(var/mob/living/victim in range(1, aimed_turf))
		caster.harm_hostile_mob_by_spell(victim)

/datum/element/mob_mercy/proc/on_body_position(mob/living/source, new_position, old_position)
	SIGNAL_HANDLER
	if(new_position == LYING_DOWN && old_position != LYING_DOWN)
		source.maybe_show_yield_hint()

/// Grudge from a hostile clientless mob hit by src's spell.
/mob/living/proc/harm_hostile_mob_by_spell(mob/living/victim)
	if(victim == src || victim.client || !victim.ai_controller || victim.stat >= DEAD)
		return
	if(victim.ai_targeting_ally_check(src))
		return
	if(rescind_surrender())
		to_chat(src, span_warning("I break my yield."))
	record_mob_grudge(victim, src)

/// One chat line, at most once a minute, when src falls while a mob is after them.
/mob/living/proc/maybe_show_yield_hint()
	if(!ckey || stat || surrendering || !COOLDOWN_FINISHED(src, yield_hint_cooldown))
		return FALSE
	var/hunted = FALSE
	for(var/mob/living/watcher in oview(world.view, src))
		if(watcher.client || watcher.stat >= DEAD || watcher.ai_controller?.blackboard[BB_BASIC_MOB_CURRENT_TARGET] != src)
			continue
		hunted = TRUE
		break
	if(!hunted)
		return FALSE
	COOLDOWN_START(src, yield_hint_cooldown, YIELD_HINT_COOLDOWN)
	to_chat(src, span_notice("You could yield (right-click the combat button) and they may spare you."))
	return TRUE
