//Mimic mob but updated.
/// Roll an examiner must reach to see through the disguise.
#define MIMIC_SPOT_DC 15

/mob/living/simple_animal/hostile/retaliate/mimic
	name = "chest"
	icon = 'icons/roguetown/mob/monster/mimic.dmi'
	icon_state = "mimicopen"
	icon_living = "mimicopen"
	icon_dead = "mimicdead"

	speed = 0
	maxHealth = 450
	health = 450
	gender = PLURAL
	mob_biotypes = NONE
	base_intents = list(/datum/intent/simple/bite)
	butcher_results = list(/obj/item/reagent_containers/food/snacks/meat/steak = 2)
	retreat_distance = 0
	minimum_distance = 0
	aggro_vision_range = 2
	see_in_dark = 6

	damage_coeff = list(BRUTE = 1, BURN = 0, TOX = 0, CLONE = 0, STAMINA = 0, OXY = 0)
	harm_intent_damage = 5
	melee_damage_lower = 24
	melee_damage_upper = 32
	attack_verb_continuous = "bites"
	attack_verb_simple = "bite"
	attack_sound = list('sound/vo/mobs/mimic/mimic_attack1.ogg',
						'sound/vo/mobs/mimic/mimic_attack2.ogg',
						'sound/vo/mobs/mimic/mimic_attack3.ogg')
	emote_taunt = list("howls")
	speak_emote = list("clatters")

	faction = list("mimic", "hostile")
	wander = 0
	stat_attack = UNCONSCIOUS

	food_type = list(/obj/item/reagent_containers/food/snacks/meat, /obj/item/bodypart, /obj/item/organ)

	pooptype = null

	base_constitution = 6
	base_strength = 6
	base_speed = 5

	ai_controller = /datum/ai_controller/mimic
	dendor_taming_chance = DENDOR_TAME_PROB_NONE
	/// The plain chest this mimic passes for on examine.
	var/obj/disguise_type = /obj/structure/closet/crate/chest


/mob/living/simple_animal/hostile/retaliate/mimic/Initialize(mapload)
	. = ..()
	if(mapload)//load objects into chest.
		for(var/obj/item/I in loc)
			I.forceMove(src)
	icon_state = "mimic"
	AddComponent(/datum/component/anti_magic, TRUE, TRUE, TRUE, null, null, FALSE)

/mob/living/simple_animal/hostile/retaliate/mimic/death()
	reset_horny_swallow()
	icon_state = "[initial(icon_state)]dead"
	// Drop loot onto tile; organs stay in the body.
	for(var/obj/O in src)
		if(istype(O, /obj/item/organ))
			continue
		O.forceMove(loc)
	..()

/// TRUE while the mimic still passes for a plain chest: alive, lid shut, not fighting or feeding.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/is_disguised()
	if(!is_lid_closed())
		return FALSE
	var/datum/ai_controller/controller = ai_controller
	return !controller || !(controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET] || controller.blackboard[BB_BASIC_MOB_CURRENT_HORNY_TARGET])

/// d20 + (Perception - 10) against MIMIC_SPOT_DC, rolled anew on every look.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/spot_roll(mob/living/user)
	return rand(1, 20) + (GET_MOB_ATTRIBUTE_VALUE(user, STAT_PERCEPTION) - 10) >= MIMIC_SPOT_DC

/mob/living/simple_animal/hostile/retaliate/mimic/examine(mob/user)
	if(user == src || !isliving(user) || !is_disguised())
		return ..()
	if(spot_roll(user))
		. = list(span_warning("The lid rises and falls ever so slightly, as if the chest were breathing. This is no chest!"))
		. += ..()
		return
	return get_disguise_examine()

/// The examine of the plain chest this mimic copies.
/mob/living/simple_animal/hostile/retaliate/mimic/proc/get_disguise_examine()
	var/obj/disguise = disguise_type
	. = list("That's \a <b>[initial(disguise.name)]</b>.")
	var/disguise_desc = initial(disguise.desc)
	if(disguise_desc)
		. += "<span class='info'>[disguise_desc]</span>"

#undef MIMIC_SPOT_DC

/mob/living/simple_animal/hostile/retaliate/mimic/get_sound(input)
	switch(input)
		if("death")
			return pick('sound/vo/mobs/mimic/mimic_death.ogg')

/mob/living/simple_animal/hostile/retaliate/mimic/simple_limb_hit(zone)
	return ..()

//////
// Landmark
//////

/obj/effect/landmark/chest_or_mimic/Initialize()
	..()
	var/C = pick(/obj/structure/closet/crate/chest,
				/mob/living/simple_animal/hostile/retaliate/mimic)
	new C(loc)
	return INITIALIZE_HINT_QDEL
