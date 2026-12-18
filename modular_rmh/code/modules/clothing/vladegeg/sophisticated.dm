/obj/item/clothing/armor/gambeson/sophisticated_jacket
	name = "sophisticated jacket"
	desc = "A finely tailored jacket of sophisticated design, favored by those who value refinement, status, and impeccable presentation."
	sleeved = 'icons/roguetown/clothing/special/onmob/steward.dmi'
	icon_state = "jacket"
	item_state = "jacket"
	icon = 'modular_rmh/icons/clothing/vladegeg/sophisticated.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/vladegeg/onmob/sophisticated.dmi'
	sleeved = 'modular_rmh/icons/clothing/vladegeg/onmob/helpers/sophisticated_sleeves.dmi'

/obj/item/clothing/armor/gambeson/sophisticated_coat
	name = "sophisticated coat"
	desc = "A sophisticated coat of fine tailoring and subtle elegance, worn to project refinement, confidence, and social standing."
	icon_state = "coat"
	item_state = "coat"
	icon = 'modular_rmh/icons/clothing/vladegeg/sophisticated.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/vladegeg/onmob/sophisticated.dmi'
	sleeved = 'modular_rmh/icons/clothing/vladegeg/onmob/helpers/sophisticated_sleeves.dmi'
	slot_flags = ITEM_SLOT_ARMOR | ITEM_SLOT_CLOAK

// Recipes

/datum/repeatable_crafting_recipe/sewing/weaving/sophisticated_jacket
	name = "sophisticated jacket"
	output = /obj/item/clothing/armor/gambeson/sophisticated_jacket
	requirements = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/silk = 1)
	craftdiff = 4
	category = "Armor"

/datum/repeatable_crafting_recipe/sewing/weaving/sophisticated_coat
	name = "sophisticated coat"
	output = /obj/item/clothing/armor/gambeson/sophisticated_coat
	requirements = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/silk = 2)
	craftdiff = 4
	category = "Armor"
