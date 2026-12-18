/mob/living/simple_animal/hostile/retaliate/saiga/camel
	name = "camel"
	desc = "A tall desert mount with broad padded feet and a thick coat of sandy fur."
	icon = 'modular_ratwood/modular_deserttown/icons/camel.dmi'
	icon_state = "camel"
	icon_living = "camel"
	icon_dead = "camel_dead"
	icon_gib = "camel_dead"
	SET_BASE_PIXEL(0, 0)
	saddle_overlay_state = "saddle-c"
	riding_component_type = /datum/component/riding/creature/saiga/camel

	animal_species = /mob/living/simple_animal/hostile/retaliate/saiga/camel
	faction = list("saiga")
	emote_see = list("looks around.", "chews some leaves.")
	base_strength = 12
	base_constitution = 8
	head_butcher = null
	remains_type = /obj/effect/decal/remains/camel
	genetics = null
	generate_genetics = FALSE
	can_breed = FALSE
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	speak_chance = 1
	see_in_dark = 6
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
	health = 156
	maxHealth = 156
	base_intents = list(/datum/intent/simple/headbutt)
	attack_verb_continuous = "headbutts"
	attack_verb_simple = "headbutt"
	melee_damage_upper = 25
	food_type = list(
		/obj/item/reagent_containers/food/snacks/produce/grain/wheat,
		/obj/item/reagent_containers/food/snacks/produce/grain/oat,
		/obj/item/reagent_containers/food/snacks/produce/fruit/apple,
	)
	botched_butcher_results = list(
		/obj/item/reagent_containers/food/snacks/meat/steak = 2,
		/obj/item/natural/hide = 2,
	)
	butcher_results = list(
		/obj/item/reagent_containers/food/snacks/meat/steak = 3,
		/obj/item/reagent_containers/food/snacks/fat = 2,
		/obj/item/natural/hide = 3,
	)
	perfect_butcher_results = list(
		/obj/item/reagent_containers/food/snacks/meat/steak = 4,
		/obj/item/reagent_containers/food/snacks/fat = 2,
		/obj/item/natural/hide = 3,
		/obj/item/natural/fur = 2,
	)

/obj/effect/decal/remains/camel
	name = "camel remains"
	gender = PLURAL
	icon = 'modular_ratwood/modular_deserttown/icons/camel.dmi'
	icon_state = "camel_dead"

/mob/living/simple_animal/hostile/retaliate/saiga/camel/tamed
	tame = TRUE

/mob/living/simple_animal/hostile/retaliate/saiga/camel/tamed/saddled/Initialize()
	. = ..()
	ssaddle = new /obj/item/natural/saddle(src)
	update_appearance(UPDATE_OVERLAYS)

/datum/component/riding/creature/saiga/camel/get_rider_offsets_and_layers(pass_index, mob/offsetter)
	return list(
		TEXT_NORTH = list(0, 16, 6.1),
		TEXT_SOUTH = list(0, 14, MOB_LAYER),
		TEXT_EAST = list(-4, 15, 6.1),
		TEXT_WEST = list(4, 15, 6.1),
	)
