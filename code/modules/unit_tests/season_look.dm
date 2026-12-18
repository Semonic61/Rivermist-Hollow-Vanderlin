/// The seasonal floor table pairs both ways, floors under open sky change look and return, and the leaf states exist.
/datum/unit_test/season_look
	/// Test floor turf, its type and its outdoor state before the test.
	var/turf/test_turf
	var/old_turf_type
	var/datum/outdoor_state/old_outdoor_state

/datum/unit_test/season_look/Destroy()
	if(test_turf)
		test_turf.ChangeTurf(old_turf_type, flags = CHANGETURF_INHERIT_AIR)
		test_turf.outdoor_effect = old_outdoor_state
	return ..()

/datum/unit_test/season_look/Run()
	var/list/snowy_types = SSseason.snowy_types
	var/list/bare_types = SSseason.bare_types
	for(var/base_type in snowy_types)
		var/snowy_type = snowy_types[base_type]
		TEST_ASSERT(ispath(base_type, /turf/open/floor), "[base_type] in the snowy table is not a floor type")
		TEST_ASSERT(ispath(snowy_type, /turf/open/floor), "[snowy_type] in the snowy table is not a floor type")
		TEST_ASSERT_NULL(snowy_types[snowy_type], "Snowy type [snowy_type] has a snowy type of its own")
		var/bare_type = bare_types[snowy_type]
		TEST_ASSERT_NOTNULL(bare_type, "Snowy type [snowy_type] has no default green type")
		TEST_ASSERT_EQUAL(snowy_types[bare_type], snowy_type, "The default green type of [snowy_type] does not turn back into it")
	for(var/turf/open/floor/snowy_type as anything in bare_types)
		TEST_ASSERT(ispath(snowy_type, /turf/open/floor), "[snowy_type] in the green table is not a floor type")
		TEST_ASSERT(ispath(bare_types[snowy_type], /turf/open/floor), "The default green type of [snowy_type] is not a floor type")
		var/cleared_type = initial(snowy_type.rmh_snow_cleared_turf)
		// Natural ground snows over again after shovelling; paving stays bare.
		var/two_way = FALSE
		for(var/base_type in snowy_types)
			if(snowy_types[base_type] == snowy_type)
				two_way = TRUE
				break
		if(two_way)
			TEST_ASSERT_EQUAL(snowy_types[cleared_type], snowy_type, "Shovelling [snowy_type] leaves [cleared_type] which does not snow over into it")
		else
			TEST_ASSERT_NULL(snowy_types[cleared_type], "Shovelled paving [cleared_type] snows over again")

	test_turf = run_loc_floor_bottom_left
	old_turf_type = test_turf.type
	old_outdoor_state = test_turf.outdoor_effect
	var/datum/outdoor_state/open_sky = SSoutdoor_effects.get_outdoor_state(SKY_VISIBLE, FALSE)
	var/datum/outdoor_state/roofed = SSoutdoor_effects.get_outdoor_state(SKY_BLOCKED, TRUE)

	// ChangeTurf works out the outdoor state again, so the floor is marked open before every change.
	var/turf/open/floor/ground = test_turf.ChangeTurf(/turf/open/floor/grass/yel, flags = CHANGETURF_INHERIT_AIR)
	var/obj/structure/snow/pile = allocate(/obj/structure/snow, ground, 1)
	ground.outdoor_effect = open_sky
	ground = SSseason.apply_ground_look(ground, TRUE)
	TEST_ASSERT_NOTNULL(ground, "Grass under open sky did not take the snowy look")
	TEST_ASSERT_EQUAL(ground.type, /turf/open/floor/grass/cold/winter, "Grass under open sky took the wrong snowy type")
	TEST_ASSERT_EQUAL(ground.snow, pile, "The floor lost its snow pile when it changed look")
	qdel(pile)

	ground.outdoor_effect = open_sky
	TEST_ASSERT_NULL(SSseason.apply_ground_look(ground, TRUE), "A snowy floor changed for the snowy look")
	ground = SSseason.apply_ground_look(ground, FALSE)
	TEST_ASSERT_NOTNULL(ground, "Snowy grass under open sky did not take the green look")
	TEST_ASSERT_EQUAL(ground.type, /turf/open/floor/grass/yel, "Snowy grass did not return to its own type")

	ground = ground.ChangeTurf(/turf/open/floor/grass/cold/winter, flags = CHANGETURF_INHERIT_AIR)
	ground.outdoor_effect = open_sky
	ground = SSseason.apply_ground_look(ground, FALSE)
	TEST_ASSERT_NOTNULL(ground, "Mapped snowy grass under open sky did not take the green look")
	TEST_ASSERT_EQUAL(ground.type, /turf/open/floor/grass/healthy, "Mapped snowy grass did not take the default green type")

	ground.outdoor_effect = open_sky
	TEST_ASSERT_NULL(SSseason.apply_ground_look(ground, FALSE), "A green floor changed for the green look")
	ground.outdoor_effect = roofed
	TEST_ASSERT_NULL(SSseason.apply_ground_look(ground, TRUE), "A floor under a roof took the snowy look")
	TEST_ASSERT_EQUAL(ground.type, /turf/open/floor/grass/healthy, "A floor under a roof changed type")

	ground = ground.ChangeTurf(/turf/open/floor/cobblerock, flags = CHANGETURF_INHERIT_AIR)
	ground.outdoor_effect = open_sky
	TEST_ASSERT_NULL(SSseason.apply_ground_look(ground, TRUE), "Bare paving under open sky took the snowy look")
	ground = ground.ChangeTurf(/turf/open/floor/cobblerock/snow, flags = CHANGETURF_INHERIT_AIR)
	ground.outdoor_effect = open_sky
	ground = SSseason.apply_ground_look(ground, FALSE)
	TEST_ASSERT_NOTNULL(ground, "Mapped snowy paving under open sky did not take the green look")
	TEST_ASSERT_EQUAL(ground.type, /turf/open/floor/cobblerock, "Mapped snowy paving did not become bare paving")

	ground = ground.ChangeTurf(/turf/open/floor/snow, flags = CHANGETURF_INHERIT_AIR)
	ground.outdoor_effect = open_sky
	TEST_ASSERT_NULL(SSseason.apply_ground_look(ground, FALSE), "Mapped snow took the green look")

	var/list/leaf_appearances = SSseason.leaf_appearances
	for(var/kind in leaf_appearances)
		var/list/looks = leaf_appearances[kind]
		for(var/season in list(SEASON_SPRING, SEASON_SUMMER, SEASON_AUTUMN, SEASON_WINTER))
			var/leaves = SSseason.get_leaf_look(season)
			TEST_ASSERT_NOTNULL(looks[leaves], "Leaf kind [kind] has no art for [season]")
		for(var/leaves in looks)
			var/list/look = looks[leaves]
			TEST_ASSERT(length(look) >= 2, "Leaf kind [kind] in look [leaves] has no icon states")
			for(var/i in 2 to length(look))
				TEST_ASSERT(icon_exists(look[1], look[i]), "Leaf state [look[i]] is missing from [look[1]]")

	var/obj/structure/flora/newleaf/leaf = allocate(/obj/structure/flora/newleaf/snow)
	var/autumn = SSseason.get_leaf_look(SEASON_AUTUMN)
	TEST_ASSERT(leaf.apply_season_leaves(autumn), "Snowy leaves did not take the autumn look")
	var/list/autumn_look = get_season_leaf_appearance("center", autumn)
	TEST_ASSERT_EQUAL(leaf.icon, autumn_look[1], "Autumn leaves use the wrong icon")
	TEST_ASSERT(leaf.icon_state in autumn_look, "Autumn leaves use the state [leaf.icon_state]")
	TEST_ASSERT(!leaf.apply_season_leaves(autumn), "Leaves changed for the look they already show")
