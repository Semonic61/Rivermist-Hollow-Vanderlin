/// Every shared lair keeps its own surrender line, so a new lair cannot fall back to the plain default.
/datum/unit_test/defeat_lair_surrender_lines

/datum/unit_test/defeat_lair_surrender_lines/Run()
	var/default_line = get_defeat_surrender_line(/datum/defeat_captivity_profile)
	TEST_ASSERT(length(default_line), "The base captivity profile needs a default surrender line.")
	for(var/profile_type in subtypesof(/datum/defeat_captivity_profile/shared))
		if(findtext("[profile_type]", "unit_test"))
			continue
		var/line = get_defeat_surrender_line(profile_type)
		TEST_ASSERT(length(line), "[profile_type] has no surrender line.")
		TEST_ASSERT(line != default_line, "[profile_type] uses the default surrender line; give the lair its own.")
