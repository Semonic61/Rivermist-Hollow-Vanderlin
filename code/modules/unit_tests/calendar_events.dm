/// The festival file loads in full, and festivals report their days and reminders correctly.
/datum/unit_test/calendar_events

/datum/unit_test/calendar_events/Run()
	var/list/events = load_calendar_events()
	TEST_ASSERT_EQUAL(length(events), 31, "The festival file did not load 31 valid festivals with unique ids")

	var/list/by_id = list()
	for(var/datum/calendar_event/event as anything in events)
		TEST_ASSERT(event.is_valid(), "Festival [event.id] is not valid")
		TEST_ASSERT(!by_id[event.id], "Festival id [event.id] is used twice")
		by_id[event.id] = event
		TEST_ASSERT(event.reminder || length(event.reminders) == event.duration_days, "Festival [event.id] has no announcement for every one of its days")

	// One-day festival on the 15th of Ches.
	var/datum/calendar_event/one_day = by_id["first_furrow"]
	TEST_ASSERT_NOTNULL(one_day, "Festival first_furrow is missing")
	TEST_ASSERT(one_day.covers_day(3, 15), "A one-day festival does not cover its day")
	TEST_ASSERT(!one_day.covers_day(3, 14), "A one-day festival covers the day before it")
	TEST_ASSERT(!one_day.covers_day(3, 16), "A one-day festival covers the day after it")
	TEST_ASSERT(!one_day.covers_day(4, 15), "A festival covers its day in another month")
	TEST_ASSERT_EQUAL(one_day.day_index(3, 15), 1, "A one-day festival is not on its first day")
	TEST_ASSERT_EQUAL(one_day.day_index(3, 16), 0, "A day outside the festival has a day index")
	TEST_ASSERT_EQUAL(one_day.get_reminder_for_day(3, 15), one_day.reminder, "A festival without per-day reminders does not use its reminder")
	TEST_ASSERT_NULL(one_day.get_reminder_for_day(3, 16), "A day outside the festival has a reminder")

	// Three-day festival from the 1st to the 3rd of Eleasis, with one reminder per day.
	var/datum/calendar_event/multi_day = by_id["first_harvest"]
	TEST_ASSERT_NOTNULL(multi_day, "Festival first_harvest is missing")
	TEST_ASSERT_EQUAL(length(multi_day.reminders), 3, "Festival first_harvest does not have three reminders")
	TEST_ASSERT(multi_day.covers_day(8, 1), "A multi-day festival does not cover its first day")
	TEST_ASSERT(multi_day.covers_day(8, 3), "A multi-day festival does not cover its last day")
	TEST_ASSERT(!multi_day.covers_day(8, 4), "A multi-day festival covers the day after it")
	TEST_ASSERT(!multi_day.covers_day(7, CALENDAR_FESTIVAL_DAY), "A multi-day festival covers the festival day before its month")
	TEST_ASSERT_EQUAL(multi_day.day_index(8, 1), 1, "The first festival day does not have index 1")
	TEST_ASSERT_EQUAL(multi_day.day_index(8, 3), 3, "The third festival day does not have index 3")
	TEST_ASSERT_EQUAL(multi_day.get_reminder_for_day(8, 1), multi_day.reminders[1], "The first festival day does not use the first reminder")
	TEST_ASSERT_EQUAL(multi_day.get_reminder_for_day(8, 3), multi_day.reminders[3], "The third festival day does not use the third reminder")
	TEST_ASSERT_NOTEQUAL(multi_day.get_reminder_for_day(8, 1), multi_day.get_reminder_for_day(8, 2), "Two festival days have the same reminder")

	// The five festival days between months each have their festival.
	for(var/month in 1 to CALENDAR_MONTHS_PER_YEAR)
		if(!get_festival_day_name(month))
			continue
		var/found = FALSE
		for(var/datum/calendar_event/event as anything in events)
			if(event.covers_day(month, CALENDAR_FESTIVAL_DAY))
				found = TRUE
				break
		TEST_ASSERT(found, "[get_festival_day_name(month)] has no festival in the file")

	// A festival may run onto the festival day after its month, but not past the end of a month that has none.
	var/datum/calendar_event/onto_festival_day = new
	TEST_ASSERT(onto_festival_day.load_from_list(list("id" = "onto_festival_day", "title" = "Onto the festival day", "recur_month" = 1, "recur_day" = CALENDAR_DAYS_IN_MONTH, "duration_days" = 2)), "A festival that ends on the festival day after its month is rejected")
	var/datum/calendar_event/overflowing = new
	TEST_ASSERT(!overflowing.load_from_list(list("id" = "overflowing", "title" = "Overflowing", "recur_month" = 2, "recur_day" = CALENDAR_DAYS_IN_MONTH, "duration_days" = 2)), "A festival that runs past the end of its month is accepted")
	var/datum/calendar_event/no_such_day = new
	TEST_ASSERT(!no_such_day.load_from_list(list("id" = "no_such_day", "title" = "No such day", "recur_month" = 2, "recur_day" = CALENDAR_FESTIVAL_DAY)), "A festival on a festival day that does not exist is accepted")
