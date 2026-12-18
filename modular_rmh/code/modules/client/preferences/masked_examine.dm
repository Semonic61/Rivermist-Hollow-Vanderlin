/// A covered face still shows the job title, OOC language line and examine page to examiners.
/datum/preference/toggle/masked_examine
	savefile_key = "masked_examine"
	savefile_identifier = PREF_PLAYER
	toggles_menu_category = "Gameplay"
	toggles_menu_name = "Show my job and examine page when masked"
	toggles_menu_desc = "While your face is covered, people who examine you still see your job (if they know you), your OOC language, your flavour text and your headshot. Your name stays hidden."
	category = "gameplay"
	can_randomize = FALSE
	should_update_preview = FALSE
	default_value = FALSE
