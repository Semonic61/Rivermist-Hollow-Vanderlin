/proc/defeat_captor_unit_prey(mob/living/victim, mob/living/captor)
	victim.apply_status_effect(/datum/status_effect/defeat_knockout)
	victim.last_defeat_snapshot = new /datum/defeat_snapshot
	victim.last_defeat_snapshot.reason = DEFEAT_REASON_HORNY
	victim.recent_damage_source_attacker_weakref = WEAKREF(captor)

/datum/unit_test/defeat_captor_carry_drops

/datum/unit_test/defeat_captor_carry_drops/Run()
	var/mob/living/carbon/human/captor = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/rescuer = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	defeat_unit_place_adjacent(victim, captor, run_loc_floor_bottom_left)
	captor.kidnap_lair_tag = "unit_test_shared"
	captor.kidnap_captivity_profile = /datum/defeat_captivity_profile/shared/unit_test
	defeat_captor_unit_prey(victim, captor)

	TEST_ASSERT(captor.try_lift_kidnap_prey(victim, null), "Setup: the captor should lift its prey.")
	SEND_SIGNAL(victim, COMSIG_HUMAN_DISARM_HIT, rescuer, BODY_ZONE_CHEST)
	TEST_ASSERT(victim.buckled != captor, "A shove on the carried prey should knock it loose.")
	TEST_ASSERT_NULL(captor.kidnap_carry, "A dropped carry should end.")
	TEST_ASSERT_NULL(victim.get_kidnap_reserver(), "A dropped carry should free the reservation.")
	TEST_ASSERT(!captor.is_kidnap_candidate(victim), "The captor should back off for a moment after a drop.")

	captor.kidnap_lift_after = 0
	TEST_ASSERT(captor.try_lift_kidnap_prey(victim, null), "Setup: the captor should lift its prey again.")
	captor.Knockdown(2 SECONDS)
	TEST_ASSERT(victim.buckled != captor, "Flooring the captor should drop the prey.")
	TEST_ASSERT_NULL(captor.kidnap_carry, "A floored captor's carry should end.")

	// A fresh captor; the floored one would count as a second rescuer and block the lift.
	qdel(captor)
	captor = allocate(/mob/living/carbon/human)
	defeat_unit_place_adjacent(victim, captor, run_loc_floor_bottom_left)
	captor.kidnap_lair_tag = "unit_test_shared"
	captor.kidnap_captivity_profile = /datum/defeat_captivity_profile/shared/unit_test
	victim.recent_damage_source_attacker_weakref = WEAKREF(captor)
	TEST_ASSERT(captor.try_lift_kidnap_prey(victim, null), "Setup: the captor should lift its prey a third time.")
	var/datum/kidnap_carry/carry = captor.kidnap_carry
	for(var/i in 1 to 40)
		carry.next_struggle = 0
		SEND_SIGNAL(victim, COMSIG_LIVING_RESIST, victim)
	TEST_ASSERT_EQUAL(victim.buckled, captor, "Knocked-out prey cannot struggle off.")

	victim.remove_status_effect(/datum/status_effect/defeat_knockout)
	for(var/i in 1 to 60)
		if(QDELETED(carry))
			break
		carry.next_struggle = 0
		SEND_SIGNAL(victim, COMSIG_LIVING_RESIST, victim)
	TEST_ASSERT(victim.buckled != captor, "Awake prey should slip off after enough struggling.")
	TEST_ASSERT_NULL(captor.kidnap_carry, "Slipping off should end the carry.")

/datum/unit_test/defeat_captor_roadside_frame

/datum/unit_test/defeat_captor_roadside_frame/Run()
	var/mob/living/carbon/human/captor = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	defeat_unit_place_adjacent(victim, captor, run_loc_floor_bottom_left)
	captor.kidnap_builds_frames = TRUE
	defeat_captor_unit_prey(victim, captor)

	TEST_ASSERT(captor.is_kidnap_candidate(victim), "A frame builder with no lair still claims its prey.")
	TEST_ASSERT_EQUAL(captor.choose_kidnap_plan(victim), KIDNAP_PLAN_FRAME, "With no lair the pack always builds a frame.")
	TEST_ASSERT(captor.start_kidnap_of(victim, KIDNAP_PLAN_FRAME), "The captor should build a frame for its prey.")
	var/obj/structure/bondage/x_pillory/roadside/frame = victim.buckled
	TEST_ASSERT(istype(frame), "The prey should be bound to a roadside frame.")
	TEST_ASSERT(victim.handcuffed, "The prey should be tied before it is bound.")
	var/datum/component/kidnap_captivity/captivity = victim.GetComponent(/datum/component/kidnap_captivity)
	TEST_ASSERT_NOTNULL(captivity, "The frame should hold the prey in captivity.")
	TEST_ASSERT(captivity.is_physical_anchor(frame), "The frame is the captivity anchor.")
	TEST_ASSERT(frame.lair_hold && frame.self_escape_time == 45 SECONDS && frame.rescue_time == 5 SECONDS, "The frame should hold like the rusted shackles.")
	TEST_ASSERT(frame.crumble_timer, "The frame should be set to crumble.")

	// No pack mob can take a turn, so the session ends at its first check.
	sleep(KIDNAP_SESSION_TICK + 5)
	TEST_ASSERT(victim.kidnap_protected_until > world.time, "The pack leaving should grant grace from horny mobs.")
	TEST_ASSERT_NULL(victim.get_kidnap_reserver(), "The pack leaving should free the reservation.")

	frame.crumble()
	TEST_ASSERT(QDELETED(frame), "A crumbled frame should be gone.")
	TEST_ASSERT_NULL(victim.buckled, "A crumbled frame should drop its captive.")
	TEST_ASSERT_NULL(victim.GetComponent(/datum/component/kidnap_captivity), "A crumbled frame should end captivity.")

/datum/unit_test/defeat_captor_lair_anchor_choice

/datum/unit_test/defeat_captor_lair_anchor_choice/Run()
	var/turf/near = run_loc_floor_bottom_left
	var/turf/far = get_step(get_step(near, EAST), EAST)
	var/obj/structure/bondage/chains/lair/shackles = allocate(/obj/structure/bondage/chains/lair, near)
	var/obj/structure/bondage/x_pillory/lair/frame = allocate(/obj/structure/bondage/x_pillory/lair, far)
	var/list/area_turfs = list(near, get_step(near, EAST), far)
	var/datum/defeat_captivity_profile/shared/greenskin/greenskin = new
	var/datum/defeat_captivity_profile/shared/wolfden/wolfden = new
	TEST_ASSERT_EQUAL(pick_free_captive_anchor(area_turfs, near, greenskin.get_anchor_types()), frame, "The goblin lair prefers its X-frame over nearer shackles.")
	TEST_ASSERT_EQUAL(pick_free_captive_anchor(area_turfs, near, wolfden.get_anchor_types()), shackles, "The wolf den keeps its shackles.")
	qdel(greenskin)
	qdel(wolfden)
