/// Shows "X does not resist" in chat when grabbing, tying or stripping someone in compliance mode.
/datum/preference/toggle/compliance_notices
	savefile_key = "compliance_notices"
	savefile_identifier = PREF_PLAYER
	toggles_menu_category = "Chat"
	toggles_menu_name = "Compliance notices"
	toggles_menu_desc = "Show \"X does not resist\" in chat when you grab, tie or strip someone who is not resisting."
	category = "chat"
	can_randomize = FALSE
	should_update_preview = FALSE
	default_value = TRUE
