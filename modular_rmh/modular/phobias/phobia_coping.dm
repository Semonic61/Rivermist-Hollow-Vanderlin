// Coping: substances that dull fear, and the habits they can grow into.

/// Coping id = method.
GLOBAL_LIST_INIT(phobia_coping_methods, init_phobia_coping_methods())

/proc/init_phobia_coping_methods()
	var/list/methods = list()
	for(var/datum/phobia_coping/method_type as anything in subtypesof(/datum/phobia_coping))
		if(IS_ABSTRACT(method_type))
			continue
		var/datum/phobia_coping/method = new method_type()
		methods[method.id] = method
	return methods

/// The strongest coping method acting on [owner] as list(method, chance), or null.
/proc/phobia_active_coping(mob/living/carbon/human/owner)
	var/datum/phobia_coping/best
	var/best_chance = 0
	for(var/coping_id in GLOB.phobia_coping_methods)
		var/datum/phobia_coping/method = GLOB.phobia_coping_methods[coping_id]
		var/chance = method.strength(owner)
		if(chance > best_chance)
			best = method
			best_chance = chance
	return best ? list(best, best_chance) : null

/datum/phobia_coping
	abstract_type = /datum/phobia_coping
	var/id
	/// Vice quirk the habit can turn into.
	var/datum/quirk/vice
	/// Private line when it keeps a scare away.
	var/calm_text
	/// Private line when the habit takes hold.
	var/habit_text

/// Chance, 0 to 100, that it keeps a scare away from [owner] right now.
/datum/phobia_coping/proc/strength(mob/living/carbon/human/owner)
	return 0

/datum/phobia_coping/alcohol
	id = "alcohol"
	vice = /datum/quirk/negative/addiction/alcoholic
	calm_text = "The drink dulls the dread."
	habit_text = "I can't face my fears sober anymore. I need a drink."

/datum/phobia_coping/alcohol/strength(mob/living/carbon/human/owner)
	if(owner.drunkenness >= 41)
		return 100
	if(owner.drunkenness >= 11)
		return 60
	return 0

/datum/phobia_coping/tobacco
	id = "tobacco"
	vice = /datum/quirk/negative/addiction/smoker
	calm_text = "A lungful of smoke steadies my nerves."
	habit_text = "My nerves won't settle without a smoke anymore."

/datum/phobia_coping/tobacco/strength(mob/living/carbon/human/owner)
	return owner.reagents?.has_reagent(/datum/reagent/drug/nicotine) ? 50 : 0

/datum/phobia_coping/drugs
	id = "drugs"
	vice = /datum/quirk/negative/addiction/junkie
	calm_text = "The haze keeps my fear far away."
	habit_text = "Only the haze keeps the fear away now. I need more."

/datum/phobia_coping/drugs/strength(mob/living/carbon/human/owner)
	var/static/list/drug_types = list(
		/datum/reagent/drug/hallucinogen,
		/datum/reagent/drug/hallucinogen_concetrate,
		/datum/reagent/drug/space_drugs,
		/datum/reagent/drug/skum,
	)
	if(!owner.reagents)
		return 0
	for(var/drug_type in drug_types)
		if(owner.reagents.has_reagent(drug_type))
			return 100
	return 0
