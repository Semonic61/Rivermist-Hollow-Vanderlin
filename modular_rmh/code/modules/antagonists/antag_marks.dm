// Opt-in ERP marks that make a player a priority target for gnolls, werewolves and succubi.

/// How long a succubus's list of marked prey names is reused before it is rebuilt.
#define ANTAG_MARK_PREY_REFRESH (10 SECONDS)

/// Whether [person] is a living adult player, defeat-eligible, opted into [pref_type], and not an [antag_type].
/proc/is_antag_mark_target(mob/living/carbon/human/person, pref_type, antag_type)
	if(!istype(person) || !person.mind || person.stat == DEAD || !(person.age in ALL_AGES_LIST))
		return FALSE
	if(antag_type && person.mind.has_antag_datum(antag_type))
		return FALSE
	return person.defeat_system_is_eligible() && person.has_erp_pref(pref_type)

/// Every connected player marked by [pref_type] who is not an [antag_type]. Returns a new list.
/proc/get_antag_mark_targets(pref_type, antag_type)
	. = list()
	for(var/mob/living/carbon/human/person in GLOB.player_list)
		if(is_antag_mark_target(person, pref_type, antag_type))
			. += person

/// A random candidate holding [pref_type] when any do, otherwise any random candidate.
/proc/pick_antag_mark_priority(list/candidates, pref_type)
	if(!length(candidates))
		return null
	var/list/marked = list()
	for(var/mob/living/candidate as anything in candidates)
		if(candidate.has_erp_pref(pref_type))
			marked += candidate
	return pick(length(marked) ? marked : candidates)

/// The mark line [user] sees when examining [examined], or null.
/proc/get_antag_mark_examine_line(mob/living/carbon/human/examined, mob/user)
	if(!istype(examined) || !user)
		return null
	if(user == examined)
		if(!get_gnoll_antag(examined) && examined.has_erp_pref(/datum/erp_preference/boolean/marked_by_gnolls))
			return span_cultsmall("I bear Gorellik's mark. His gnolls will hunt me before any other quarry.")
		return null
	if(!length(user.mind?.antag_datums))
		return null
	if(get_gnoll_antag(user) && is_antag_mark_target(examined, /datum/erp_preference/boolean/marked_by_gnolls, /datum/antagonist/gnoll))
		return span_cultsmall("Gorellik has marked them!")
	if(IS_WEREWOLF(user) && is_antag_mark_target(examined, /datum/erp_preference/boolean/marked_by_werewolves, /datum/antagonist/werewolf))
		return span_cultsmall("The pack knows their scent! They are marked as prey.")
	if(IS_SUCCUBUS(user) && is_antag_mark_target(examined, /datum/erp_preference/boolean/marked_by_succubi, /datum/antagonist/succubus))
		return span_cultsmall("Asmodeus has marked them for my hunger!")
	return null

GLOBAL_DATUM_INIT(antag_mark_examine_hub, /datum/antag_mark_examine_hub, new)

/// Gives every new human the examine element that shows antagonist marks.
/datum/antag_mark_examine_hub

/datum/antag_mark_examine_hub/New()
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_CREATED, PROC_REF(on_mob_created))

/datum/antag_mark_examine_hub/proc/on_mob_created(datum/source, mob/created)
	SIGNAL_HANDLER
	if(ishuman(created))
		created.AddElement(/datum/element/antag_mark_examine)

/// Adds the antagonist mark line to a human's examine text.
/datum/element/antag_mark_examine

/datum/element/antag_mark_examine/Attach(datum/target)
	. = ..()
	if(!ishuman(target))
		return ELEMENT_INCOMPATIBLE
	RegisterSignal(target, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))

/datum/element/antag_mark_examine/Detach(datum/source, ...)
	UnregisterSignal(source, COMSIG_PARENT_EXAMINE)
	return ..()

/datum/element/antag_mark_examine/proc/on_examine(mob/living/carbon/human/source, mob/user, list/examine_sections)
	SIGNAL_HANDLER
	var/line = get_antag_mark_examine_line(source, user)
	if(line)
		LAZYADDASSOCLIST(examine_sections, EXAMINE_SECT_PREGEAR, line)

/datum/antagonist/succubus
	/// Names of marked prey shown on the status tab, rebuilt at most every ANTAG_MARK_PREY_REFRESH.
	var/marked_prey_text
	COOLDOWN_DECLARE(marked_prey_refresh)

/// Names of living players marked for succubi, joined for the status tab; "none" when nobody is.
/datum/antagonist/succubus/proc/get_marked_prey_text()
	if(!isnull(marked_prey_text) && !COOLDOWN_FINISHED(src, marked_prey_refresh))
		return marked_prey_text
	COOLDOWN_START(src, marked_prey_refresh, ANTAG_MARK_PREY_REFRESH)
	var/list/names = list()
	for(var/mob/living/carbon/human/prey as anything in get_antag_mark_targets(/datum/erp_preference/boolean/marked_by_succubi, /datum/antagonist/succubus))
		names += prey.real_name
	marked_prey_text = length(names) ? english_list(names) : "none"
	return marked_prey_text

#undef ANTAG_MARK_PREY_REFRESH
