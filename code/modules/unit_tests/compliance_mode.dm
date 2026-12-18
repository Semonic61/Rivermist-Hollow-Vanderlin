/// Grips on a compliant mob always tighten; a compliant grabber lets the held mob slip free at once.
/datum/unit_test/compliance_grab_rules

/datum/unit_test/compliance_grab_rules/Run()
	var/mob/living/carbon/human/grabber = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	victim.set_compliance(TRUE)
	victim.cmode = TRUE
	grabber.start_pulling(victim, suppress_message = TRUE)
	TEST_ASSERT_EQUAL(victim.pulledby, grabber, "Test setup: the grab did not start")
	for(var/attempt in 1 to 15)
		grabber.setGrabState(GRAB_PASSIVE)
		victim.grippedby(grabber)
		TEST_ASSERT_EQUAL(grabber.grab_state, GRAB_AGGRESSIVE, "A grip on a compliant mob failed to tighten on attempt [attempt]")
	grabber.stop_pulling()

	var/mob/living/carbon/human/holder = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/held = allocate(/mob/living/carbon/human)
	holder.set_compliance(TRUE)
	holder.start_pulling(held, suppress_message = TRUE)
	TEST_ASSERT_EQUAL(held.pulledby, holder, "Test setup: the second grab did not start")
	TEST_ASSERT(!held.resist_grab(), "A mob held by a compliant grabber did not break free")
	TEST_ASSERT(isnull(held.pulledby), "A mob held by a compliant grabber is still held")
