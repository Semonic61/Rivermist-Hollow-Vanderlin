/obj/item/clothing/armor/gambeson/steward/townhall
	name = "rich tailcoat"
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/armor/leather/jacket/gatemaster_jacket/armored/bulwark
	name = "town watch bulwark armor"
	desc = "Steel armor with thick cloth padded coat. A bulky set of excellent armor made for the Town Watch Bulwarks."
	icon_state = "master_coat_cuirass"
	anvilrepair = /datum/attribute/skill/craft/armor_repair
	melt_amount = 75
	melting_material = /datum/material/steel
	equip_delay_self = 4 SECONDS
	unequip_delay_self = 4 SECONDS
	equip_sound = 'sound/foley/equip/equip_armor_plate.ogg'
	pickup_sound = "rustle"
	sellprice = VALUE_STEEL_ARMOR
	clothing_flags = CANT_SLEEP_IN
	//Plate doesn't protect a lot against blunt
	armor_class = AC_HEAVY
	armor_type = /datum/armor/rmh/armor/bulwark
	body_parts_covered = COVERAGE_ALL_BUT_LEGS //Has shoulder guards, and nothing else to suggest leg protection
	prevent_crits = ALL_EXCEPT_BLUNT
	max_integrity = INTEGRITY_STRONGEST
	stand_speed_reduction = 1.2
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/armor/gambeson/colored
	icon_state = "gambesonl"

/obj/item/clothing/armor/gambeson/colored/town_watch
	uses_lord_coloring = LORD_SECONDARY
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/armor/gambeson/heavy/colored/town_watch
	uses_lord_coloring = LORD_SECONDARY

/obj/item/clothing/armor/corset/colored/black
	color = CLOTHING_BLACK

/// The same coat as the sophisticated coat; other colors come from the dye station.
/obj/item/clothing/armor/gambeson/sophisticated_coat/colored
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/armor/gambeson/sophisticated_coat/colored/random/Initialize()
	color = pick_assoc(GLOB.noble_dyes)
	return ..()

// Recipes

/datum/repeatable_crafting_recipe/sewing/colorable_gambeson
	name = "colorable gambeson"
	output = /obj/item/clothing/armor/gambeson/colored
	requirements = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 1)
	craftdiff = 2
	category = "Armor"
