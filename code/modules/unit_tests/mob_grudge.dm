/// A player lying still is spared; harming a mob ends that shelter with its pack, a yield restores it.
/datum/unit_test/mob_grudge_ends_lying_shelter

/datum/unit_test/mob_grudge_ends_lying_shelter/Run()
	var/datum/targetting_datum/basic/targetting = allocate(/datum/targetting_datum/basic)
	var/mob/living/carbon/human/species/goblin/npc/harmed = allocate(/mob/living/carbon/human/species/goblin/npc, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/species/goblin/npc/packmate = allocate(/mob/living/carbon/human/species/goblin/npc, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/species/goblin/npc/outsider = allocate(/mob/living/carbon/human/species/goblin/npc, run_loc_floor_bottom_left)
	harmed.set_faction(list("grudge_test_pack"))
	packmate.set_faction(list("grudge_test_pack"))
	outsider.set_faction(list("grudge_test_other"))
	var/mob/living/carbon/human/player = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	player.set_faction(list(FACTION_TOWN))
	player.ckey = "mob-grudge-test"
	player.set_body_position(LYING_DOWN)

	TEST_ASSERT(!targetting.can_attack(harmed, player), "Test setup: a lying unarmed player was not spared")
	harmed.ai_controller.on_pawn_attacked(harmed, player, 10)
	TEST_ASSERT(targetting.can_attack(harmed, player), "The harmed mob still spares a lying player who hurt it")
	TEST_ASSERT(targetting.can_attack(packmate, player), "A packmate still spares a lying player who hurt its pack")
	TEST_ASSERT(targetting.can_quickly_engage_target(packmate, player), "A packmate's quick check still spares the lying attacker")
	TEST_ASSERT(!targetting.can_attack(outsider, player), "A mob of another pack lost its mercy too")

	player.surrender()
	TEST_ASSERT(!targetting.can_attack(harmed, player), "A yield did not shield a player who stopped fighting")
	player.harm_hostile_mob_by_spell(harmed)
	TEST_ASSERT(!player.surrendering, "A spell at a mob did not break the yield")
	TEST_ASSERT(targetting.can_attack(harmed, player), "A player who broke their yield with a spell was still spared")
	var/list/grudges = harmed.ai_controller.blackboard[BB_MOB_GRUDGES]
	grudges[player] = world.time - MOB_GRUDGE_DURATION - 1
	TEST_ASSERT(!targetting.can_attack(harmed, player), "The grudge outlasted its time")
	player.ckey = null

/// A player who falls while a mob is after them gets one yield hint, then none for a minute.
/datum/unit_test/mob_grudge_yield_hint

/datum/unit_test/mob_grudge_yield_hint/Run()
	var/mob/living/carbon/human/species/goblin/npc/hunter = allocate(/mob/living/carbon/human/species/goblin/npc, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/player = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	player.ckey = "mob-grudge-hint-test"
	TEST_ASSERT(!player.maybe_show_yield_hint(), "A hint showed with no mob after the player")
	hunter.ai_controller.set_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET, player)
	TEST_ASSERT(player.maybe_show_yield_hint(), "No hint showed while a mob was after the player")
	TEST_ASSERT(!player.maybe_show_yield_hint(), "A second hint showed within the minute")
	hunter.ai_controller.clear_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET)
	player.ckey = null

/// A grudge reaches players with mob prefs, except where the mob wants them; a defeated player is spared.
/datum/unit_test/mob_grudge_prefs_and_defeat

/datum/unit_test/mob_grudge_prefs_and_defeat/Run()
	var/mob/living/carbon/human/species/goblin/npc/goblin = allocate(/mob/living/carbon/human/species/goblin/npc, run_loc_floor_bottom_left)
	goblin.gender = MALE
	goblin.set_faction(list("grudge_test_pack"))
	var/datum/targetting_datum/basic/targetting = allocate(/datum/targetting_datum/basic/unit_test_allow_clientless_horny)
	goblin.ai_controller.set_blackboard_key(BB_TARGETTING_DATUM, targetting)

	var/mob/living/carbon/human/outsider = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	outsider.set_faction(list(FACTION_TOWN))
	outsider.ckey = "mob-grudge-outsider"
	outsider.set_cached_erp_preferences(list(
		/datum/erp_preference/bitflag/horny_mobs = HORNY_MOBS_TAG_MALES,
		/datum/erp_preference/bitflag/horny_mob_types = HORNY_MOB_TYPE_SPIDERS,
		/datum/erp_preference/boolean/nonmatching_horny_mobs_are_nonlethal = TRUE,
	))
	outsider.set_body_position(LYING_DOWN)
	TEST_ASSERT(!targetting.can_attack(goblin, outsider), "Test setup: a player outside the goblin's prefs was not spared")
	record_mob_grudge(goblin, outsider)
	TEST_ASSERT(targetting.can_attack(goblin, outsider), "A player with mob prefs escaped the grudge of a mob outside them")

	var/mob/living/carbon/human/wanted = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	wanted.set_faction(list(FACTION_TOWN))
	wanted.ckey = "mob-grudge-wanted"
	wanted.set_cached_erp_preferences(list(
		/datum/erp_preference/bitflag/horny_mobs = HORNY_MOBS_TAG_MALES,
		/datum/erp_preference/bitflag/horny_mob_types = HORNY_MOB_TYPE_ALL,
	))
	wanted.set_body_position(LYING_DOWN)
	record_mob_grudge(goblin, wanted)
	TEST_ASSERT(!targetting.can_attack(goblin, wanted), "A grudge made the goblin fight a player it should take instead")

	var/mob/living/carbon/human/beaten = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	beaten.set_faction(list(FACTION_TOWN))
	beaten.ckey = "mob-grudge-beaten"
	record_mob_grudge(goblin, beaten)
	goblin.ai_controller.add_blackboard_key_assoc_lazylist(BB_BASIC_MOB_RETALIATE_LIST, beaten, world.time)
	TEST_ASSERT(targetting.can_attack(goblin, beaten), "Test setup: the grudge on the beaten player did not take")
	beaten.apply_status_effect(/datum/status_effect/defeat_knockout)
	TEST_ASSERT(!targetting.can_attack(goblin, beaten), "A defeated player was still a target")
	beaten.remove_status_effect(/datum/status_effect/defeat_knockout)
	outsider.ckey = null
	wanted.ckey = null
	beaten.ckey = null
