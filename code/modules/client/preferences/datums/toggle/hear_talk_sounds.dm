/// Whether this player hears the short sound other characters make when they talk or whisper.
/datum/preference/toggle/hear_talk_sounds
	savefile_key = "hear_talk_sounds"
	savefile_identifier = PREF_PLAYER
	toggles_menu_category = "Audio"
	toggles_menu_name = "Hear Talk Sounds"
	toggles_menu_desc = "Hear the short sound other characters make when they talk or whisper. Speech barks and moans follow their own settings."
	category = "audio"
	can_randomize = FALSE
	should_update_preview = FALSE
	default_value = TRUE
