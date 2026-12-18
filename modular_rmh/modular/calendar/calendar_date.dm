/*
	The Calendar of Harptos: twelve months of thirty days, each made of three tendays, and five festival days
	that belong to no month. A festival day is kept here as day 31 of the month it follows.
	The year does not advance. Each session moves the date on by one tenday, and every festival day
	gets a session of its own, so a year is 41 sessions long.
*/

/// Set by the Set IC Date admin verb; shifts the date by date_override_offset days.
GLOBAL_VAR_INIT(date_override_enabled, FALSE)
/// Days added to the calendar date while date_override_enabled is set.
GLOBAL_VAR_INIT(date_override_offset, 0)

/// The day of this session, starting at 1. Counts every dawn and never wraps.
/proc/get_round_day_number()
	return max(GLOB.payroll_day_number, 1)

/// Name of the festival day that follows the month, or null if the next month follows it at once.
/proc/get_festival_day_name(month_number)
	switch(month_number)
		if(1)
			return "Midwinter"
		if(4)
			return "Greengrass"
		if(7)
			return "Midsummer"
		if(9)
			return "Highharvestide"
		if(11)
			return "The Feast of the Moon"
	return null

/// Days from the first of the month to the first of the next: thirty, and one more where a festival day follows.
/proc/get_days_in_month(month_number)
	return CALENDAR_DAYS_IN_MONTH + (get_festival_day_name(month_number) ? 1 : 0)

/// Day of the year, 1 to 365, of a day of a month.
/proc/get_day_of_year(month_number, day_of_month)
	. = day_of_month
	for(var/earlier_month in 1 to month_number - 1)
		. += get_days_in_month(earlier_month)

/// list(day_of_month, month_number) of a day of the year. Days past the end of the year run on into the next.
/proc/get_date_of_year_day(day_of_year)
	day_of_year = MODULUS(day_of_year - 1, CALENDAR_DAYS_IN_YEAR) + 1
	for(var/month_number in 1 to CALENDAR_MONTHS_PER_YEAR)
		var/days = get_days_in_month(month_number)
		if(day_of_year <= days)
			return list(day_of_year, month_number)
		day_of_year -= days

/// The dates sessions start on through a year, in order: the three tendays of every month and each festival day.
/// Every entry is list(day_of_month, month_number).
/proc/get_session_start_dates()
	var/static/list/start_dates
	if(start_dates)
		return start_dates
	start_dates = list()
	for(var/month_number in 1 to CALENDAR_MONTHS_PER_YEAR)
		for(var/first_day in 1 to CALENDAR_DAYS_IN_MONTH step CALENDAR_DAYS_IN_TENDAY)
			start_dates += list(list(first_day, month_number))
		if(get_festival_day_name(month_number))
			start_dates += list(list(CALENDAR_FESTIVAL_DAY, month_number))
	return start_dates

/// Day of the year for the given day of this session, before any admin offset. May run past the end of the year.
/proc/get_unshifted_day_of_year(day_number)
	var/list/start_dates = get_session_start_dates()
	var/round_id = text2num(GLOB.round_id) || 0
	var/list/start_date = start_dates[MODULUS(round_id, length(start_dates)) + 1]
	return get_day_of_year(start_date[2], start_date[1]) + (day_number - 1)

/// Returns list(day_of_month, month_number, year) for the given day of this session.
/proc/resolve_ic_date_parts(day_number)
	if(!day_number)
		day_number = get_round_day_number()
	var/day_of_year = get_unshifted_day_of_year(day_number)
	if(GLOB.date_override_enabled)
		day_of_year += GLOB.date_override_offset
	var/list/date = get_date_of_year_day(day_of_year)
	return list(date[1], date[2], CALENDAR_EPOCH_YEAR)

/// A day of a month as it is said: "11 Nightal", or the name of the festival day.
/proc/get_day_and_month_text(day_of_month, month_number)
	if(day_of_month > CALENDAR_DAYS_IN_MONTH)
		return get_festival_day_name(month_number)
	return "[day_of_month] [get_month_number_to_text(month_number)]"

/// Short date as spoken in the world, e.g. "11 Nightal 1502 DR" or "Midwinter 1502 DR".
/proc/get_ic_date_short_as_string(day_number)
	var/list/parts = resolve_ic_date_parts(day_number)
	return "[get_day_and_month_text(parts[1], parts[2])] [parts[3]] [CALENDAR_ERA_SUFFIX]"

/// Date with the season, e.g. "11 Nightal 1502 DR (Early Winter)". For the stat panel and admins.
/proc/get_ic_date_as_string(day_number)
	if(!day_number)
		day_number = get_round_day_number()
	var/list/parts = resolve_ic_date_parts(day_number)
	var/month_number = parts[2]
	var/season
	var/season_phase
	if(day_number == get_round_day_number())
		season = get_current_season()
		season_phase = get_current_season_phase()
	else
		season = get_season_from_month(month_number)
		season_phase = get_season_phase_from_month(month_number)
	return "[get_day_and_month_text(parts[1], month_number)] [parts[3]] [CALENDAR_ERA_SUFFIX] ([season_phase] [season])"

/// Month name for a month number from 1 to 12.
/proc/get_month_number_to_text(month_number)
	switch(month_number)
		if(1)
			return "Hammer"
		if(2)
			return "Alturiak"
		if(3)
			return "Ches"
		if(4)
			return "Tarsakh"
		if(5)
			return "Mirtul"
		if(6)
			return "Kythorn"
		if(7)
			return "Flamerule"
		if(8)
			return "Eleasis"
		if(9)
			return "Eleint"
		if(10)
			return "Marpenoth"
		if(11)
			return "Uktar"
		if(12)
			return "Nightal"
	return "Unknown Month ([month_number])"

/// The name common folk give the month, e.g. "Deepwinter" for Hammer.
/proc/get_month_common_name(month_number)
	switch(month_number)
		if(1)
			return "Deepwinter"
		if(2)
			return "The Claw of Winter"
		if(3)
			return "The Claw of Sunsets"
		if(4)
			return "The Claw of Storms"
		if(5)
			return "The Melting"
		if(6)
			return "The Time of Flowers"
		if(7)
			return "Summertide"
		if(8)
			return "Highsun"
		if(9)
			return "The Fading"
		if(10)
			return "Leaffall"
		if(11)
			return "The Rotting"
		if(12)
			return "The Drawing Down"
	return ""

/// Nightal, Hammer and Alturiak are winter; then three months each of spring, summer and autumn.
/proc/get_season_from_month(month_number)
	switch(month_number)
		if(3 to 5)
			return SEASON_SPRING
		if(6 to 8)
			return SEASON_SUMMER
		if(9 to 11)
			return SEASON_AUTUMN
		if(1, 2, 12)
			return SEASON_WINTER
	return "Unknown"

/// First, second and third month of a season are its early, mid and late phase.
/proc/get_season_phase_from_month(month_number)
	switch(MODULUS(month_number, CALENDAR_MONTHS_PER_SEASON))
		if(0)
			return SEASON_PHASE_EARLY
		if(1)
			return SEASON_PHASE_MID
		if(2)
			return SEASON_PHASE_LATE
	return ""

/// The current calendar month, 1 to 12.
/proc/get_current_month()
	var/list/parts = resolve_ic_date_parts(get_round_day_number())
	return parts[2]

/// Which tenday of its month a day falls in, 1 to 3. A festival day is in none and gives 0.
/proc/get_tenday_of_month(day_of_month)
	if(day_of_month > CALENDAR_DAYS_IN_MONTH)
		return 0
	return CEILING(day_of_month / CALENDAR_DAYS_IN_TENDAY, 1)

/// Which day of its tenday a day of the month is, 1 to 10. A festival day is in none and gives 0.
/proc/get_day_of_tenday(day_of_month)
	if(day_of_month > CALENDAR_DAYS_IN_MONTH)
		return 0
	return MODULUS(day_of_month - 1, CALENDAR_DAYS_IN_TENDAY) + 1

/// Today's day of the tenday, 1 to 10, or 0 on a festival day.
/proc/get_current_day_of_tenday()
	var/list/parts = resolve_ic_date_parts(get_round_day_number())
	return get_day_of_tenday(parts[1])

/// What today is called within its tenday, "first-day" to "tenth-day". A festival day goes by its own name.
/proc/get_current_tenday_day_name()
	var/list/parts = resolve_ic_date_parts(get_round_day_number())
	var/day_of_tenday = get_day_of_tenday(parts[1])
	if(!day_of_tenday)
		return get_festival_day_name(parts[2])
	return "[get_event_day_ordinal(day_of_tenday)]-day"
