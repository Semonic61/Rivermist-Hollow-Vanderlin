// Which mobs hunt for which family, with which profile; variant registry; boss claims; family-specific moves.

/datum/unit_test/horny_mob_families
	abstract_type = /datum/unit_test/horny_mob_families

/// Every mob listed here hunts: the subtree pair, its family flag, its profile, the boss claim, and a gender a target can match.
/datum/unit_test/horny_mob_families/hunters_are_wired

/datum/unit_test/horny_mob_families/hunters_are_wired/Run()
	// type, family flag, profile type (null takes the family root), claims the fallen
	var/list/hunters = list(
		list(/mob/living/simple_animal/hostile/retaliate/elemental/crawler, HORNY_MOB_TYPE_ELEMENTALS, /datum/horny_family_profile/elementals/crawler, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/elemental/warden, HORNY_MOB_TYPE_ELEMENTALS, null, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/elemental/behemoth, HORNY_MOB_TYPE_ELEMENTALS, null, TRUE),
		list(/mob/living/simple_animal/hostile/retaliate/elemental/collossus, HORNY_MOB_TYPE_ELEMENTALS, null, TRUE),
		list(/mob/living/simple_animal/hostile/retaliate/infernal/fiend, HORNY_MOB_TYPE_INFERNALS, null, TRUE),
		list(/mob/living/simple_animal/hostile/retaliate/infernal/imp, HORNY_MOB_TYPE_INFERNALS, /datum/horny_family_profile/infernals/imp, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/infernal/watcher, HORNY_MOB_TYPE_INFERNALS, /datum/horny_family_profile/infernals/watcher, TRUE),
		list(/mob/living/simple_animal/hostile/retaliate/fae/dryad, HORNY_MOB_TYPE_FAE, null, TRUE),
		list(/mob/living/simple_animal/hostile/retaliate/fae/sylph, HORNY_MOB_TYPE_FAE, null, TRUE),
		list(/mob/living/simple_animal/hostile/retaliate/fae/glimmerwing, HORNY_MOB_TYPE_FAE, /datum/horny_family_profile/fae/small, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/fae/sprite, HORNY_MOB_TYPE_FAE, /datum/horny_family_profile/fae/small, FALSE),
		list(/mob/living/simple_animal/hostile/deepone, HORNY_MOB_TYPE_ABYSSAL, null, FALSE),
		list(/mob/living/simple_animal/hostile/deepone/spit, HORNY_MOB_TYPE_ABYSSAL, null, FALSE),
		list(/mob/living/simple_animal/hostile/deepone/boss, HORNY_MOB_TYPE_ABYSSAL, null, TRUE),
		list(/mob/living/simple_animal/hostile/deepone/wiz/boss, HORNY_MOB_TYPE_ABYSSAL, null, TRUE),
		list(/mob/living/simple_animal/hostile/dreamfiend, HORNY_MOB_TYPE_ABYSSAL, /datum/horny_family_profile/abyssal/dreamfiend, FALSE),
		list(/mob/living/simple_animal/hostile/dreamfiend/ancient, HORNY_MOB_TYPE_ABYSSAL, /datum/horny_family_profile/abyssal/dreamfiend, FALSE),
		list(/mob/living/simple_animal/hostile/boss/fishboss, HORNY_MOB_TYPE_ABYSSAL, null, TRUE),
		list(/mob/living/simple_animal/hostile/kraken_tentacle, HORNY_MOB_TYPE_TENTACLES, /datum/horny_family_profile/tentacles/kraken, TRUE),
		list(/mob/living/simple_animal/hostile/kraken_tentacle/grabber, HORNY_MOB_TYPE_TENTACLES, /datum/horny_family_profile/tentacles/kraken, TRUE),
		list(/mob/living/simple_animal/hostile/haunt, HORNY_MOB_TYPE_UNDEAD, /datum/horny_family_profile/undead/spirit, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/shade, HORNY_MOB_TYPE_UNDEAD, /datum/horny_family_profile/undead/spirit, FALSE),
		list(/mob/living/simple_animal/hostile/dragger, HORNY_MOB_TYPE_UNDEAD, /datum/horny_family_profile/undead/dragger, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/wolf_undead, HORNY_MOB_TYPE_UNDEAD, /datum/horny_family_profile/undead/deadite, FALSE),
		list(/mob/living/simple_animal/hostile/skeleton, HORNY_MOB_TYPE_UNDEAD, null, FALSE),
		list(/mob/living/simple_animal/hostile/skeleton/bow, HORNY_MOB_TYPE_UNDEAD, null, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/wolf/dire, HORNY_MOB_TYPE_BEASTS, null, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/boar, HORNY_MOB_TYPE_BEASTS, /datum/horny_family_profile/beasts/boar, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/direbear, HORNY_MOB_TYPE_BEASTS, /datum/horny_family_profile/beasts/bear, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/bigrat, HORNY_MOB_TYPE_BEASTS, /datum/horny_family_profile/beasts/rat, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/mole, HORNY_MOB_TYPE_BEASTS, /datum/horny_family_profile/beasts/mole, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/infernal/hellhound, HORNY_MOB_TYPE_BEASTS, /datum/horny_family_profile/beasts/hellhound, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/shark, HORNY_MOB_TYPE_BEASTS, /datum/horny_family_profile/beasts/shark, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/bobcat, HORNY_MOB_TYPE_BEASTS, /datum/horny_family_profile/beasts/bobcat, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/ooze_blob, HORNY_MOB_TYPE_BEASTS, /datum/horny_family_profile/beasts/ooze, FALSE),
		list(/mob/living/simple_animal/hostile/dragon_clone, HORNY_MOB_TYPE_LIZARDS, /datum/horny_family_profile/lizards/dragon, FALSE),
		list(/mob/living/simple_animal/hostile/retaliate/voiddragon, HORNY_MOB_TYPE_LIZARDS, /datum/horny_family_profile/lizards/dragon, TRUE),
	)
	for(var/list/entry in hunters)
		var/mob_type = entry[1]
		var/family_flag = entry[2]
		var/datum/horny_family_profile/root = horny_profile_for_flag(family_flag)
		var/profile_type = entry[3] || root.type
		var/claims = entry[4]
		var/mob/living/hunter = allocate(mob_type)
		var/datum/ai_controller/controller = hunter.ai_controller
		if(!controller)
			TEST_FAIL("[mob_type] has no AI controller.")
			continue
		if(!(locate(/datum/ai_planning_subtree/simple_find_horny) in controller.planning_subtrees) || !(locate(/datum/ai_planning_subtree/horny) in controller.planning_subtrees))
			TEST_FAIL("[mob_type] ([controller.type]) lacks the horny subtree pair.")
		if(controller.horny_pref_family_flag != family_flag)
			TEST_FAIL("[mob_type] hunts under family [controller.horny_pref_family_flag], expected [family_flag].")
		var/datum/horny_family_profile/profile = hunter.get_horny_family_profile()
		if(profile.type != profile_type)
			TEST_FAIL("[mob_type] hunts with [profile.type], expected [profile_type].")
		if(profile.family_flag != controller.horny_pref_family_flag)
			TEST_FAIL("[mob_type]'s profile [profile.type] belongs to family [profile.family_flag], its controller to [controller.horny_pref_family_flag].")
		if(controller.horny_claims_fallen != claims)
			TEST_FAIL("[mob_type] claims the fallen: [controller.horny_claims_fallen], expected [claims].")
		if(hunter.gender != MALE && hunter.gender != FEMALE)
			TEST_FAIL("[mob_type] has gender [hunter.gender]; no target's preferences can ever match it.")

	// The mimic never hunts; it keeps its family and profile for the swallow.
	var/mob/living/mimic = allocate(/mob/living/simple_animal/hostile/retaliate/mimic)
	var/datum/ai_controller/mimic_controller = mimic.ai_controller
	if((locate(/datum/ai_planning_subtree/simple_find_horny) in mimic_controller.planning_subtrees) || (locate(/datum/ai_planning_subtree/horny) in mimic_controller.planning_subtrees))
		TEST_FAIL("The mimic must not hunt: its only horny act is the swallow.")
	if(mimic_controller.horny_pref_family_flag != HORNY_MOB_TYPE_BEASTS)
		TEST_FAIL("The mimic swallows under family [mimic_controller.horny_pref_family_flag], expected beasts.")
	var/datum/horny_family_profile/mimic_profile = mimic.get_horny_family_profile()
	if(mimic_profile.type != /datum/horny_family_profile/beasts/mimic)
		TEST_FAIL("The mimic acts with [mimic_profile.type], expected the mimic profile.")

/// A family flag gets its root, a variant keeps its family's flag, and every consent flag has a root profile.
/datum/unit_test/horny_mob_families/variant_registry

/datum/unit_test/horny_mob_families/variant_registry/Run()
	var/datum/horny_family_profile/beasts = horny_profile_for_flag(HORNY_MOB_TYPE_BEASTS)
	TEST_ASSERT_EQUAL(beasts.type, /datum/horny_family_profile/beasts, "The beasts flag maps to the beasts root, not one of its variants.")
	var/datum/horny_family_profile/bear = horny_profile_for_type(/datum/horny_family_profile/beasts/bear)
	TEST_ASSERT_EQUAL(bear?.type, /datum/horny_family_profile/beasts/bear, "A variant type maps to its own singleton.")
	for(var/profile_type in GLOB.horny_profiles_by_type)
		var/datum/horny_family_profile/profile = GLOB.horny_profiles_by_type[profile_type]
		if(profile_type == /datum/horny_family_profile || profile.parent_type == /datum/horny_family_profile)
			continue
		var/datum/horny_family_profile/root = horny_profile_for_flag(profile.family_flag)
		if(!istype(profile, root.type))
			TEST_FAIL("[profile_type] serves family [profile.family_flag], but that family's root is [root.type].")
	var/datum/erp_preference/bitflag/horny_mob_types/pref = new
	for(var/label in pref.flags)
		var/family_flag = pref.flags[label]
		var/datum/horny_family_profile/family_root = horny_profile_for_flag(family_flag)
		if(family_root.family_flag != family_flag)
			TEST_FAIL("The '[label]' consent flag has no family profile of its own.")
		if(!(HORNY_MOB_TYPE_ALL & family_flag))
			TEST_FAIL("The '[label]' consent flag is missing from HORNY_MOB_TYPE_ALL.")
	qdel(pref)

/// Claiming hunters take only the fallen: down, bound, yielded or already held.
/datum/unit_test/horny_mob_families/claims_only_the_fallen

/datum/unit_test/horny_mob_families/claims_only_the_fallen/Run()
	var/mob/living/simple_animal/hostile/retaliate/elemental/collossus/boss = allocate(/mob/living/simple_animal/hostile/retaliate/elemental/collossus)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	TEST_ASSERT(!horny_target_has_fallen(boss, target), "A standing, free target has not fallen.")
	target.set_body_position(LYING_DOWN)
	TEST_ASSERT(horny_target_has_fallen(boss, target), "A target on the ground has fallen.")
	target.set_body_position(STANDING_UP)
	var/datum/targetting_datum/targeting = boss.ai_controller.blackboard[BB_TARGETTING_DATUM]
	TEST_ASSERT(!targeting.is_selected_horny_target(boss, target), "A claiming boss never selects a standing target.")

/// Sprites and glimmerwings tease; nothing they offer goes inside.
/datum/unit_test/horny_mob_families/small_fae_never_penetrate

/datum/unit_test/horny_mob_families/small_fae_never_penetrate/Run()
	var/datum/horny_family_profile/small = horny_profile_for_type(/datum/horny_family_profile/fae/small)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	target.gender = FEMALE
	target.give_genitals()
	var/list/penetrating = list(
		/datum/sex_action/npc/npc_vaginal_sex,
		/datum/sex_action/npc/npc_anal_sex,
		/datum/sex_action/npc/npc_throat_sex,
		/datum/sex_action/npc/npc_vaginal_ride_sex,
		/datum/sex_action/npc/npc_anal_ride_sex,
	)
	for(var/hunter_gender in list(MALE, FEMALE))
		var/mob/living/simple_animal/hostile/retaliate/fae/sprite/sprite = allocate(/mob/living/simple_animal/hostile/retaliate/fae/sprite)
		sprite.gender = hunter_gender
		sprite.give_genitals()
		var/list/choices = list()
		small.add_act_choices(choices, sprite, target)
		TEST_ASSERT(length(choices), "A [hunter_gender] sprite still has something to offer.")
		for(var/act_type in choices)
			for(var/banned in penetrating)
				if(ispath(act_type, banned))
					TEST_FAIL("A [hunter_gender] sprite offers [act_type].")

/// Kraken arms are no burrow tentacles: they get the shared acts, which they can actually perform.
/datum/unit_test/horny_mob_families/kraken_arms_use_shared_acts

/datum/unit_test/horny_mob_families/kraken_arms_use_shared_acts/Run()
	var/mob/living/simple_animal/hostile/kraken_tentacle/arm = allocate(/mob/living/simple_animal/hostile/kraken_tentacle)
	arm.gender = MALE
	arm.give_genitals()
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	target.gender = FEMALE
	target.give_genitals()
	var/datum/horny_family_profile/profile = arm.get_horny_family_profile()
	var/list/choices = list()
	profile.add_act_choices(choices, arm, target)
	TEST_ASSERT(length(choices), "A kraken arm has acts to offer.")
	for(var/act_type in choices)
		TEST_ASSERT(!ispath(act_type, /datum/sex_action/npc/npc_vaginal_sex/tentacle) && !ispath(act_type, /datum/sex_action/npc/npc_anal_sex/tentacle) && !ispath(act_type, /datum/sex_action/npc/npc_throat_sex/tentacle), "A kraken arm offers the burrow tentacle act [act_type].")

/// A watcher's stare roots a target a few tiles out, then waits out its cooldown.
/datum/unit_test/horny_mob_families/watcher_gaze_roots_the_target

/datum/unit_test/horny_mob_families/watcher_gaze_roots_the_target/Run()
	var/mob/living/simple_animal/hostile/retaliate/infernal/watcher/watcher = allocate(/mob/living/simple_animal/hostile/retaliate/infernal/watcher)
	var/turf/three_out = get_step(get_step(get_step(get_turf(watcher), EAST), EAST), EAST)
	TEST_ASSERT_NOTNULL(three_out, "Test setup needs a turf three tiles away.")
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human, three_out)
	var/datum/horny_family_profile/profile = watcher.get_horny_family_profile()
	TEST_ASSERT(horny_gaze(watcher, target, watcher.ai_controller, profile), "The gaze lands on a target three tiles out.")
	TEST_ASSERT(target.IsImmobilized(), "The gazed target cannot move.")
	TEST_ASSERT(!horny_gaze(watcher, target, watcher.ai_controller, profile), "The gaze waits out its cooldown.")
	target.SetImmobilized(0)

/// An earthen hunter entombs a floored target's legs once.
/datum/unit_test/horny_mob_families/elementals_entomb_once

/datum/unit_test/horny_mob_families/elementals_entomb_once/Run()
	var/mob/living/simple_animal/hostile/retaliate/elemental/warden/warden = allocate(/mob/living/simple_animal/hostile/retaliate/elemental/warden)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human, get_step(get_turf(warden), EAST))
	target.set_body_position(LYING_DOWN)
	var/datum/horny_family_profile/profile = warden.get_horny_family_profile()
	var/datum/horny_prep_step/entomb = profile.get_prep_step(/datum/horny_prep_step/entomb)
	TEST_ASSERT_NOTNULL(entomb, "Elementals carry the entomb step.")
	TEST_ASSERT(entomb.can_run(warden.ai_controller, warden, target, profile, TRUE), "A floored target next to the hunter can be entombed.")
	TEST_ASSERT(entomb.perform_step(warden.ai_controller, warden, target, profile, TRUE), "The entomb step acts.")
	TEST_ASSERT(target.IsImmobilized(), "The entombed target cannot move.")
	TEST_ASSERT(!entomb.can_run(warden.ai_controller, warden, target, profile, TRUE), "Each target is entombed once.")
	target.SetImmobilized(0)
	target.set_body_position(STANDING_UP)
