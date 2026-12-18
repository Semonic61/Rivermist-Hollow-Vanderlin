/obj/item/clothing/head/helmet/leather/tricorn/treasure_island
	icon = 'modular_rmh/icons/clothing/vladegeg/treasure_island.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/vladegeg/onmob/treasure_island.dmi'
	icon_state = "hat"

/obj/item/clothing/neck/formal
	name = "formal collar"
	desc = ""
	icon = 'modular_rmh/icons/clothing/vladegeg/treasure_island.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/vladegeg/onmob/treasure_island.dmi'
	icon_state = "neck"
	item_state = "neck"

/obj/item/clothing/head/wig
	name = "powdered wig"
	desc = ""
	icon = 'modular_rmh/icons/clothing/vladegeg/treasure_island.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/vladegeg/onmob/treasure_island.dmi'
	icon_state = "wig"
	flags_inv = HIDEHAIR
	fiber_salvage = FALSE
	slot_flags = ITEM_SLOT_HEAD | ITEM_SLOT_MASK

/obj/item/clothing/armor/gambeson/treasure_island
	name = "fancy jacket"
	desc = "A finely tailored jacket of fancy design."
	icon_state = "jacket"
	item_state = "jacket"
	icon = 'modular_rmh/icons/clothing/vladegeg/treasure_island.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/vladegeg/onmob/treasure_island.dmi'
	r_sleeve_status = SLEEVE_NORMAL
	l_sleeve_status = SLEEVE_NORMAL
	detail_tag = "_detail"
	sleevetype = "shirt"
	sleeved = 'modular_rmh/icons/clothing/vladegeg/onmob/helpers/jacket_sleeve.dmi'

/obj/item/clothing/armor/gambeson/treasure_island/blue
	color = COLOR_BLUE
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/armor/gambeson/treasure_island/red
	color = COLOR_RED
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/armor/gambeson/treasure_island/green
	color = COLOR_GREEN
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/armor/gambeson/treasure_island/navigator
	name = "navigator's jacket"
	desc = "A well-cut officer's jacket in deep green, made for a steady hand at the helm rather than a ruler's parade."
	color = CLOTHING_FOREST_GREEN
	misc_flags = CRAFTING_TEST_EXCLUDE

// Recipes

/datum/repeatable_crafting_recipe/leather/officer_tricorn
	name = "tricorn (officer's)"
	output = /obj/item/clothing/head/helmet/leather/tricorn/treasure_island
	requirements = list(/obj/item/natural/hide/cured = 2)
	craftdiff = 2
	category = "Hat"

/datum/repeatable_crafting_recipe/sewing/weaving/formal_collar
	name = "formal collar"
	output = /obj/item/clothing/neck/formal
	requirements = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/silk = 1)
	craftdiff = 3
	category = "Neck"

/datum/repeatable_crafting_recipe/sewing/powdered_wig
	name = "powdered wig"
	output = /obj/item/clothing/head/wig
	requirements = list(/obj/item/natural/fibers = 3,
				/obj/item/natural/cloth = 1)
	craftdiff = 3
	category = "Hat"

/datum/repeatable_crafting_recipe/sewing/weaving/fancy_jacket
	name = "fancy jacket"
	output = /obj/item/clothing/armor/gambeson/treasure_island
	requirements = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/silk = 2)
	craftdiff = 4
	category = "Armor"
