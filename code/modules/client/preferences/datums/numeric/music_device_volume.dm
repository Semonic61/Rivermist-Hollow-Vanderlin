/// Personal volume, in percent, of wax music devices and music boxes; applies on top of master volume.
/datum/preference/numeric/music_device_volume
	savefile_key = "music_device_volume"
	savefile_identifier = PREF_PLAYER
	category = "audio"
	can_randomize = FALSE
	should_update_preview = FALSE
	minimum = 0
	maximum = 100
	step = 1

/datum/preference/numeric/music_device_volume/create_default_value(datum/preferences/prefs)
	return 100
