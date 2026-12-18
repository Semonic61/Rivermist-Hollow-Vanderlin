/// Calendar dates follow from the session number and day, cross month ends and festival days, wrap at the year end, and honour the admin offset.
/datum/unit_test/calendar_dates
	var/old_round_id
	var/old_override_enabled
	var/old_override_offset

/datum/unit_test/calendar_dates/New()
	. = ..()
	old_round_id = GLOB.round_id
	old_override_enabled = GLOB.date_override_enabled
	old_override_offset = GLOB.date_override_offset

/datum/unit_test/calendar_dates/Destroy()
	GLOB.round_id = old_round_id
	GLOB.date_override_enabled = old_override_enabled
	GLOB.date_override_offset = old_override_offset
	return ..()

/// Checks that a day of a session falls on the expected day and month.
/datum/unit_test/calendar_dates/proc/check_date(round_id, day_number, expected_day, expected_month)
	GLOB.round_id = "[round_id]"
	var/list/parts = resolve_ic_date_parts(day_number)
	if(parts[1] != expected_day || parts[2] != expected_month)
		TEST_FAIL("Session [round_id] day [day_number] is day [parts[1]] of month [parts[2]], expected day [expected_day] of month [expected_month]")

/datum/unit_test/calendar_dates/Run()
	GLOB.date_override_enabled = FALSE
	GLOB.date_override_offset = 0

	// The year: twelve months of thirty days and five festival days.
	var/days_in_year = 0
	for(var/month in 1 to CALENDAR_MONTHS_PER_YEAR)
		days_in_year += get_days_in_month(month)
	TEST_ASSERT_EQUAL(days_in_year, CALENDAR_DAYS_IN_YEAR, "The months and festival days do not add up to the year")
	TEST_ASSERT_EQUAL(get_day_of_year(1, 1), 1, "1 Hammer is not the first day of the year")
	TEST_ASSERT_EQUAL(get_day_of_year(1, CALENDAR_FESTIVAL_DAY), 31, "Midwinter is not day 31 of the year")
	TEST_ASSERT_EQUAL(get_day_of_year(2, 1), 32, "1 Alturiak does not follow Midwinter")
	TEST_ASSERT_EQUAL(get_day_of_year(12, CALENDAR_DAYS_IN_MONTH), CALENDAR_DAYS_IN_YEAR, "30 Nightal is not the last day of the year")
	for(var/day_of_year in 1 to CALENDAR_DAYS_IN_YEAR)
		var/list/date = get_date_of_year_day(day_of_year)
		if(get_day_of_year(date[2], date[1]) != day_of_year)
			TEST_FAIL("Day [day_of_year] of the year turns into day [date[1]] of month [date[2]], which is day [get_day_of_year(date[2], date[1])]")

	// Sessions: three tendays to a month, and a session for each festival day.
	TEST_ASSERT_EQUAL(length(get_session_start_dates()), 41, "A year does not hold 41 sessions")
	check_date(0, 1, 1, 1)
	check_date(1, 1, 11, 1)
	check_date(2, 1, 21, 1)
	check_date(2, 10, 30, 1)
	check_date(2, 11, CALENDAR_FESTIVAL_DAY, 1)
	check_date(2, 12, 1, 2)
	check_date(3, 1, CALENDAR_FESTIVAL_DAY, 1)
	check_date(3, 2, 1, 2)
	check_date(4, 1, 1, 2)
	check_date(40, 1, 21, 12)
	check_date(40, 10, 30, 12)
	check_date(40, 11, 1, 1)
	check_date(41, 1, 1, 1)

	GLOB.round_id = "0"
	TEST_ASSERT_EQUAL(get_ic_date_short_as_string(1), "1 Hammer [CALENDAR_EPOCH_YEAR] [CALENDAR_ERA_SUFFIX]", "The first day of the year is not written as 1 Hammer")
	GLOB.round_id = "3"
	TEST_ASSERT_EQUAL(get_ic_date_short_as_string(1), "Midwinter [CALENDAR_EPOCH_YEAR] [CALENDAR_ERA_SUFFIX]", "A festival day is not written by its name")

	// The admin offset counts days, forwards and backwards over the year end.
	GLOB.date_override_enabled = TRUE
	GLOB.date_override_offset = 31
	check_date(0, 1, 1, 2)
	GLOB.date_override_offset = -1
	check_date(0, 1, 30, 12)
	GLOB.date_override_enabled = FALSE
	GLOB.date_override_offset = 0

	TEST_ASSERT_EQUAL(get_season_from_month(12), SEASON_WINTER, "Nightal is not winter")
	TEST_ASSERT_EQUAL(get_season_from_month(1), SEASON_WINTER, "Hammer is not winter")
	TEST_ASSERT_EQUAL(get_season_from_month(2), SEASON_WINTER, "Alturiak is not winter")
	TEST_ASSERT_EQUAL(get_season_from_month(3), SEASON_SPRING, "Ches is not spring")
	TEST_ASSERT_EQUAL(get_season_from_month(6), SEASON_SUMMER, "Kythorn is not summer")
	TEST_ASSERT_EQUAL(get_season_from_month(9), SEASON_AUTUMN, "Eleint is not autumn")
	TEST_ASSERT_EQUAL(get_season_from_month(11), SEASON_AUTUMN, "Uktar is not autumn")
	TEST_ASSERT_EQUAL(get_season_phase_from_month(12), SEASON_PHASE_EARLY, "Nightal is not early winter")
	TEST_ASSERT_EQUAL(get_season_phase_from_month(1), SEASON_PHASE_MID, "Hammer is not midwinter")
	TEST_ASSERT_EQUAL(get_season_phase_from_month(2), SEASON_PHASE_LATE, "Alturiak is not late winter")
	TEST_ASSERT_EQUAL(get_season_phase_from_month(3), SEASON_PHASE_EARLY, "Ches is not early spring")

	TEST_ASSERT_EQUAL(get_tenday_of_month(1), 1, "The first day of a month is not in its first tenday")
	TEST_ASSERT_EQUAL(get_tenday_of_month(10), 1, "The tenth day of a month is not in its first tenday")
	TEST_ASSERT_EQUAL(get_tenday_of_month(11), 2, "The eleventh day of a month is not in its second tenday")
	TEST_ASSERT_EQUAL(get_tenday_of_month(CALENDAR_DAYS_IN_MONTH), 3, "The last day of a month is not in its third tenday")
	TEST_ASSERT_EQUAL(get_tenday_of_month(CALENDAR_FESTIVAL_DAY), 0, "A festival day counts as part of a tenday")
