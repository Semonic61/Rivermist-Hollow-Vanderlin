// Hunting mobs carry the whole hunt pair, and give_genitals leaves a body with one sex's organs.

/// Mapped ambush bums and orcs both find willing targets and hunt them as humanoids.
/datum/unit_test/horny_hunters_have_the_hunt_pair

/datum/unit_test/horny_hunters_have_the_hunt_pair/Run()
	var/list/hunter_types = list(
		/mob/living/carbon/human/species/human/northern/bum/ambush,
		/mob/living/simple_animal/hostile/orc,
		/mob/living/simple_animal/hostile/orc/ranged,
	)
	for(var/hunter_type in hunter_types)
		var/mob/living/hunter = allocate(hunter_type)
		var/datum/ai_controller/controller = hunter.ai_controller
		TEST_ASSERT(controller, "[hunter_type] has no AI controller.")
		TEST_ASSERT(locate(/datum/ai_planning_subtree/simple_find_horny) in controller.planning_subtrees, "[controller.type] hunts but never looks for a willing target.")
		TEST_ASSERT(locate(/datum/ai_planning_subtree/horny) in controller.planning_subtrees, "[controller.type] finds willing targets but never hunts them.")
		TEST_ASSERT_EQUAL(controller.horny_pref_family_flag, HORNY_MOB_TYPE_HUMANOIDS, "[controller.type] should hunt as a humanoid.")

/// A body built male and then made female keeps only female genitals, and the reverse.
/datum/unit_test/give_genitals_matches_gender

/datum/unit_test/give_genitals_matches_gender/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human/species/human/northern)
	// Spawn customizers may roll the penis off, so the male organs are set up here rather than trusted.
	body.gender = MALE
	body.give_genitals()
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_PENIS), "Test setup: a male body should have a penis.")
	body.gender = FEMALE
	body.give_genitals()
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_VAGINA), "A female body should get a vagina.")
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_PENIS), "A female body should lose the penis it spawned with.")
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_TESTICLES), "A female body should lose the testicles it spawned with.")

	body.gender = MALE
	body.give_genitals()
	TEST_ASSERT(body.getorganslot(ORGAN_SLOT_PENIS), "A male body should get a penis.")
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_VAGINA), "A male body should lose the vagina.")
	TEST_ASSERT_NULL(body.getorganslot(ORGAN_SLOT_WOMB), "A male body should lose the womb.")
