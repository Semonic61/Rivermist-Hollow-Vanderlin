/obj/item/clothing/armor/gambeson/explorer
	name = "explorer's vest"
	slot_flags = ITEM_SLOT_SHIRT | ITEM_SLOT_ARMOR
	desc = "A dashing outfit for an experienced tomb raider."
	armor_type = /datum/armor/rmh/explorer/vest
	icon_state = "vest"
	item_state = "vest"
	icon = 'modular_rmh/icons/clothing/vladegeg/explorer.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/vladegeg/onmob/explorer.dmi'
	sleeved = 'modular_rmh/icons/clothing/vladegeg/onmob/helpers/explorer_sleeves.dmi'
	allowed_race = SPECIES_BASE_BODY
	nodismemsleeves = FALSE

/obj/item/clothing/armor/gambeson/explorer/update_icon()
	. = ..()

/obj/item/clothing/pants/trou/leather/explorer
	icon = 'modular_rmh/icons/clothing/vladegeg/explorer.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/vladegeg/onmob/explorer.dmi'
	sleeved = 'modular_rmh/icons/clothing/vladegeg/onmob/helpers/explorer_sleeves.dmi'
	sleevetype = "leg"
	name = "explorer's trousers"
	desc = "Hardy yet comfortable leather pants, suited even for hardest field work."
	armor_type = /datum/armor/rmh/explorer/trousers
	icon_state = "pants"
	item_state = "pants"
	prevent_crits = list(BCLASS_CUT, BCLASS_BLUNT, BCLASS_TWIST)
	max_integrity = ARMOR_INT_LEG_LEATHER
	resistance_flags = FIRE_PROOF
	salvage_result = /obj/item/natural/hide/cured
	allowed_race = SPECIES_BASE_BODY

/obj/item/clothing/head/explorer
	icon = 'modular_rmh/icons/clothing/vladegeg/explorer.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/vladegeg/onmob/explorer.dmi'
	name = "explorer's hat"
	desc = "The perfect protection both from heat and things falling on your head."
	icon_state = "hat"
	item_state = "hat"
	sewrepair = /datum/attribute/skill/misc/sewing/mending
	armor_type = /datum/armor/rmh/explorer/hat
	color = COLOR_DARK_BROWN
	salvage_result = /obj/item/natural/hide/cured

// Recipes

/datum/repeatable_crafting_recipe/sewing/explorer_vest
	name = "explorer's vest"
	output = /obj/item/clothing/armor/gambeson/explorer
	requirements = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/hide/cured = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	category = "Armor"

/datum/repeatable_crafting_recipe/leather/explorer_trousers
	name = "explorer's trousers"
	output = /obj/item/clothing/pants/trou/leather/explorer
	requirements = list(/obj/item/natural/hide/cured = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	category = "Pants"

/datum/repeatable_crafting_recipe/leather/explorer_hat
	name = "explorer's hat"
	output = /obj/item/clothing/head/explorer
	requirements = list(/obj/item/natural/hide/cured = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 2
	category = "Hat"
