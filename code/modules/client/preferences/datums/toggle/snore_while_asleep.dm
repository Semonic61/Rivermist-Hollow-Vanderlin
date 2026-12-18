/// Whether this character snores on its own while asleep.
/datum/preference/toggle/snore_while_asleep
	savefile_key = "snore_while_asleep"
	savefile_identifier = PREF_CHARACTER
	toggles_menu_category = "Audio"
	toggles_menu_name = "Snore while asleep"
	toggles_menu_desc = "Your character snores now and then while asleep. Saved to the current character."
	category = "character"
	can_randomize = FALSE
	should_update_preview = FALSE
	default_value = TRUE

/datum/preference/toggle/snore_while_asleep/apply_to_human(mob/living/carbon/human/H, value, datum/preferences/prefs)
	H.snore_while_asleep = value

/datum/preference/toggle/snore_while_asleep/toggles_menu_toggle(datum/preferences/prefs)
	. = ..()
	if(!. || !isliving(prefs.parent?.mob))
		return
	var/mob/living/body = prefs.parent.mob
	body.snore_while_asleep = prefs.read_preference(type)
