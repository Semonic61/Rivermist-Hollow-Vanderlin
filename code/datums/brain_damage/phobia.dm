/// Gives its owner a phobia through the phobia holder. The fear's settings come from phobia_preset_shaken().
/datum/brain_trauma/mild/phobia
	name = "Phobia"
	desc = ""
	scan_desc = ""
	gain_text = "<span class='warning'>I start finding default values very unnerving...</span>"
	lose_text = "<span class='notice'>I no longer feel afraid of default values.</span>"
	/// Phobia source id; old ids still work.
	var/phobia_type

/datum/brain_trauma/mild/phobia/New(new_phobia_type)
	if(new_phobia_type)
		phobia_type = new_phobia_type

	if(!phobia_type)
		phobia_type = pick(GLOB.phobia_types)

	var/datum/phobia_source/source = get_phobia_source(phobia_type)
	var/fear_name = source ? LOWER_TEXT(source.name) : phobia_type
	gain_text = span_warning("I start finding [fear_name] very unnerving...")
	lose_text = span_notice("I no longer feel afraid of [fear_name].")
	return ..()

/datum/brain_trauma/mild/phobia/on_clone()
	if(clonable)
		return new type(phobia_type)

/datum/brain_trauma/mild/phobia/on_gain()
	. = ..()
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.add_phobia(phobia_type, phobia_preset_shaken(), phobia_origin())

/datum/brain_trauma/mild/phobia/on_lose(silent)
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.remove_phobias_from(phobia_origin())
	return ..()

/// Origin tag of this trauma's phobia. Text, so the holder keeps no reference to the trauma.
/datum/brain_trauma/mild/phobia/proc/phobia_origin()
	return "trauma_[REF(src)]"

// Defined phobia types for badminry, not included in the RNG trauma pool to avoid diluting.
/datum/brain_trauma/mild/phobia/spiders
	phobia_type = "spiders"
	random_gain = FALSE

/datum/brain_trauma/mild/phobia/lizards
	phobia_type = "lizards"
	random_gain = FALSE

/datum/brain_trauma/mild/phobia/undead
	phobia_type = "undead"
	random_gain = FALSE

/datum/brain_trauma/mild/phobia/snakes
	phobia_type = "snakes"
	random_gain = FALSE

/datum/brain_trauma/mild/phobia/robots
	phobia_type = "constructs"
	random_gain = FALSE

/datum/brain_trauma/mild/phobia/doctors
	phobia_type = "doctors"
	random_gain = FALSE

/datum/brain_trauma/mild/phobia/strangers
	phobia_type = "strangers"
	random_gain = FALSE

/datum/brain_trauma/mild/phobia/birds
	phobia_type = "birds"
	random_gain = FALSE

/datum/brain_trauma/mild/phobia/falling
	phobia_type = "heights"
	random_gain = FALSE

/datum/brain_trauma/mild/phobia/religion
	phobia_type = "religion"
	random_gain = FALSE

/datum/brain_trauma/mild/phobia/jesters
	phobia_type = "jesters"
	random_gain = FALSE
