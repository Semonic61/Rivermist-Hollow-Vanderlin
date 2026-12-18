/// Countdown text: seconds round up, minutes and seconds past a minute, whole minutes when compact.
/datum/unit_test/status_effect_countdown_text/Run()
	TEST_ASSERT_EQUAL(format_countdown(45 SECONDS), "45s", "Under a minute shows seconds")
	TEST_ASSERT_EQUAL(format_countdown(441), "45s", "Part of a second rounds up")
	TEST_ASSERT_EQUAL(format_countdown(1), "1s", "The last moment still shows one second")
	TEST_ASSERT_EQUAL(format_countdown(60 SECONDS), "1:00", "A minute shows as 1:00")
	TEST_ASSERT_EQUAL(format_countdown(125 SECONDS), "2:05", "Seconds past a minute get two digits")
	TEST_ASSERT_EQUAL(format_countdown(27 MINUTES, TRUE), "27m", "Long times show whole minutes when compact")
	TEST_ASSERT_EQUAL(format_countdown(179 SECONDS, TRUE), "2:59", "Below three minutes compact still shows seconds")
	TEST_ASSERT_EQUAL(format_countdown(27 MINUTES), "27:00", "Without compact long times keep seconds")

/// A timed effect shows its time on its alert, and admin retiming redraws it.
/datum/unit_test/status_effect_alert_countdown/Run()
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	var/datum/status_effect/effect = subject.apply_status_effect(/datum/status_effect/phobia_weak_knees)
	TEST_ASSERT_NOTNULL(effect?.linked_alert, "The effect throws its alert")
	TEST_ASSERT_EQUAL(effect.linked_alert.countdown_text, "6s", "The alert shows the time left from the start")
	effect.admin_set_time_left(-1)
	TEST_ASSERT_EQUAL(effect.time_left(), -1, "The effect can be made endless")
	TEST_ASSERT_NULL(effect.linked_alert.countdown_text, "An endless effect shows no time")
	effect.admin_set_time_left(90 SECONDS)
	TEST_ASSERT_EQUAL(effect.linked_alert.countdown_text, "1:30", "A new time shows at once")
	TEST_ASSERT(effect.datum_flags & (SSprocessing.processing_flag | SSstatusprocess.processing_flag), "A timed effect keeps processing so it can end")
	effect = null

/// The admin panel applies, retimes and removes effects, and refuses what is not a status effect.
/datum/unit_test/status_effect_admin_panel/Run()
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	var/datum/admin_status_panel/panel = allocate(/datum/admin_status_panel, null, subject)
	TEST_ASSERT_NULL(resolve_admin_status_effect("/datum/status_effect"), "The base type cannot be applied")
	TEST_ASSERT_NULL(resolve_admin_status_effect("/obj/item"), "Other types cannot be applied")
	var/found = FALSE
	for(var/list/entry as anything in admin_status_effect_catalog())
		if(entry["path"] == "[/datum/status_effect/phobia_weak_knees]")
			found = entry["name"] == "Weak Knees" && entry["duration"] == 6 SECONDS
			break
	TEST_ASSERT(found, "The catalog lists effects by their alert name and default time")

	panel.apply_effect(null, subject, "[/datum/status_effect/phobia_weak_knees]", 20)
	var/datum/status_effect/effect = subject.has_status_effect(/datum/status_effect/phobia_weak_knees)
	TEST_ASSERT_NOTNULL(effect, "Apply adds the effect")
	TEST_ASSERT(effect.time_left() > 19 SECONDS, "Apply uses the given seconds")
	panel.set_effect_time(null, subject, effect, -1)
	TEST_ASSERT_EQUAL(effect.time_left(), -1, "Set time can make it endless")
	panel.add_effect_time(null, subject, effect, 30)
	TEST_ASSERT_EQUAL(effect.time_left(), -1, "Adding time leaves an endless effect alone")
	panel.set_effect_time(null, subject, effect, 10)
	TEST_ASSERT(effect.time_left() > 9 SECONDS && effect.time_left() <= 10 SECONDS, "Set time sets the time left")
	panel.add_effect_time(null, subject, effect, -20)
	TEST_ASSERT(QDELETED(effect), "Taking away more time than is left removes the effect")
	effect = null

	panel.apply_effect(null, subject, "[/datum/status_effect/phobia_weak_knees]", 0)
	TEST_ASSERT_NOTNULL(subject.has_status_effect(/datum/status_effect/phobia_weak_knees), "Apply without seconds uses the default")
	panel.remove_all(null, subject)
	TEST_ASSERT_EQUAL(LAZYLEN(subject.status_effects), 0, "Remove all clears every effect")
