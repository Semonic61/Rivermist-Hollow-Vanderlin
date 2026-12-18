/// Holiday date spans cover the right days, and the greeting and the markers' decorations come and go with their holiday.
/datum/unit_test/holiday_decor
	var/old_override

/datum/unit_test/holiday_decor/New()
	. = ..()
	old_override = GLOB.holiday_decor_override

/datum/unit_test/holiday_decor/Destroy()
	GLOB.holiday_decor_override = old_override
	// The map's own markers followed the modes this test went through.
	refresh_holiday_decor()
	return ..()

/datum/unit_test/holiday_decor/Run()
	for(var/id in GLOB.decor_holidays)
		var/datum/decor_holiday/holiday = GLOB.decor_holidays[id]
		TEST_ASSERT_EQUAL(holiday.id, id, "[holiday.type] is listed under another id than its own")
		TEST_ASSERT(holiday.name, "[holiday.type] has no name")
		TEST_ASSERT(id != HOLIDAY_DECOR_AUTO && id != HOLIDAY_DECOR_OFF, "[holiday.type] uses a mode word as its id")
		for(var/month in list(holiday.begin_month, holiday.end_month))
			TEST_ASSERT(isnum(month) && month >= 1 && month <= 12, "[holiday.type] has month [month]")
		for(var/day in list(holiday.begin_day, holiday.end_day))
			TEST_ASSERT(isnum(day) && day >= 1 && day <= 31, "[holiday.type] has day [day]")

	// A stretch over the new year.
	var/datum/decor_holiday/winter = GLOB.decor_holidays[DECOR_HOLIDAY_WINTER]
	TEST_ASSERT_NOTNULL(winter, "The winter holidays are missing")
	for(var/list/date as anything in list(list(12, 20), list(12, 25), list(12, 31), list(1, 1), list(1, 7)))
		TEST_ASSERT(winter.covers_date(date[1], date[2]), "The winter holidays leave out day [date[2]] of month [date[1]]")
	for(var/list/date as anything in list(list(12, 19), list(1, 8), list(2, 1), list(7, 1), list(11, 30)))
		TEST_ASSERT(!winter.covers_date(date[1], date[2]), "The winter holidays take in day [date[2]] of month [date[1]]")

	// A stretch inside one year.
	var/datum/decor_holiday/inside = allocate(/datum/decor_holiday)
	inside.begin_month = 6
	inside.begin_day = 10
	inside.end_month = 8
	inside.end_day = 5
	for(var/list/date as anything in list(list(6, 10), list(7, 1), list(8, 5)))
		TEST_ASSERT(inside.covers_date(date[1], date[2]), "A summer stretch leaves out day [date[2]] of month [date[1]]")
	for(var/list/date as anything in list(list(6, 9), list(8, 6), list(12, 25), list(1, 1)))
		TEST_ASSERT(!inside.covers_date(date[1], date[2]), "A summer stretch takes in day [date[2]] of month [date[1]]")

	GLOB.holiday_decor_override = HOLIDAY_DECOR_AUTO
	TEST_ASSERT_EQUAL(!!is_decor_holiday_active(DECOR_HOLIDAY_WINTER), !!winter.covers_date(get_real_month(), get_real_day()), "By the real date, the winter holidays do not follow today's date")

	// The greeting goes with the decorations.
	TEST_ASSERT(winter.greeting, "The winter holidays have no greeting")
	GLOB.holiday_decor_override = DECOR_HOLIDAY_WINTER
	TEST_ASSERT(winter.greeting in get_decor_holiday_greetings(), "The winter greeting is missing while the winter holidays run")
	GLOB.holiday_decor_override = HOLIDAY_DECOR_OFF
	TEST_ASSERT(!length(get_decor_holiday_greetings()), "A holiday greets with holiday decorations turned off")

	var/obj/effect/abstract/holiday_decor/garland/marker = allocate(/obj/effect/abstract/holiday_decor/garland, run_loc_floor_bottom_left)
	TEST_ASSERT_NULL(marker.decoration, "A marker put its decoration up with holiday decorations turned off")
	marker.setDir(EAST)
	marker.pixel_y += 6

	GLOB.holiday_decor_override = DECOR_HOLIDAY_WINTER
	refresh_holiday_decor()
	var/obj/structure/fluff/festive_garlands/garlands = marker.decoration
	TEST_ASSERT(istype(garlands), "A garland marker put up [garlands ? garlands.type : "nothing"] during its holiday")
	TEST_ASSERT_EQUAL(garlands.loc, marker.loc, "The decoration is not on its marker's turf")
	TEST_ASSERT_EQUAL(garlands.dir, EAST, "The decoration does not face the way its marker faces")
	TEST_ASSERT_EQUAL(garlands.pixel_y, initial(garlands.pixel_y) + 6, "The decoration did not move with its marker's pixel offset")
	TEST_ASSERT(!garlands.leaves_materials, "Garlands put up by a marker still leave glass and cloth when torn down")

	// Torn down or burnt by someone: the marker forgets it and puts a new one up on the next pass.
	qdel(garlands)
	garlands = null
	TEST_ASSERT_NULL(marker.decoration, "A marker kept hold of a deleted decoration")
	refresh_holiday_decor()
	TEST_ASSERT_NOTNULL(marker.decoration, "A marker did not replace a lost decoration")

	GLOB.holiday_decor_override = HOLIDAY_DECOR_OFF
	refresh_holiday_decor()
	TEST_ASSERT_NULL(marker.decoration, "A marker kept its decoration after the holiday decorations were turned off")
	TEST_ASSERT(!(locate(/obj/structure/fluff/festive_garlands) in marker.loc), "Garlands stayed on the turf after the holiday decorations were turned off")

	// A marker that goes takes its decoration with it.
	GLOB.holiday_decor_override = DECOR_HOLIDAY_WINTER
	marker.refresh()
	TEST_ASSERT_NOTNULL(marker.decoration, "A marker did not put its decoration up again")
	var/turf/marker_turf = marker.loc
	qdel(marker)
	marker = null
	TEST_ASSERT(!(locate(/obj/structure/fluff/festive_garlands) in marker_turf), "A deleted marker left its decoration behind")

	var/obj/effect/abstract/holiday_decor/fir/fir_marker = allocate(/obj/effect/abstract/holiday_decor/fir, run_loc_floor_bottom_left)
	TEST_ASSERT(istype(fir_marker.decoration, /obj/structure/flora/tree/fir), "A fir marker put up [fir_marker.decoration ? fir_marker.decoration.type : "nothing"] during its holiday")
	TEST_ASSERT_EQUAL(fir_marker.decoration.pixel_x, initial(fir_marker.decoration.pixel_x), "A fir marker that was not moved shifted its fir")
