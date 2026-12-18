/// Returns SEASON_MODE_ROLLING, SEASON_MODE_REAL, or a SEASON_* value when a season is forced.
/proc/get_season_mode()
	switch(LOWER_TEXT(CONFIG_GET(string/season_mode)))
		if(SEASON_MODE_REAL)
			return SEASON_MODE_REAL
		if("spring")
			return SEASON_SPRING
		if("summer")
			return SEASON_SUMMER
		if("autumn")
			return SEASON_AUTUMN
		if("winter")
			return SEASON_WINTER
	return SEASON_MODE_ROLLING

/// The current real-world month, 1 to 12.
/proc/get_real_month()
	return text2num(time2text(world.timeofday, "MM"))

/// The current real-world day of the month, 1 to 31.
/proc/get_real_day()
	return text2num(time2text(world.timeofday, "DD"))

/proc/get_current_season()
	var/mode = get_season_mode()
	switch(mode)
		if(SEASON_MODE_ROLLING)
			return get_season_from_month(get_current_month())
		if(SEASON_MODE_REAL)
			// The months of Harptos lie where the real ones do: Hammer is January.
			return get_season_from_month(get_real_month())
	return mode

/proc/get_current_season_phase()
	switch(get_season_mode())
		if(SEASON_MODE_ROLLING)
			return get_season_phase_from_month(get_current_month())
		if(SEASON_MODE_REAL)
			return get_season_phase_from_month(get_real_month())
	return SEASON_PHASE_MID
