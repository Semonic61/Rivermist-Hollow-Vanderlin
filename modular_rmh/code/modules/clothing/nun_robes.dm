/obj/item/clothing/shirt/undershirt/sexy_nun_robe
	icon = 'modular_rmh/icons/clothing/nun_robes.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/onmob/nun_robes.dmi'
	sleeved = 'modular_rmh/icons/clothing/onmob/nun_robes_sleeves.dmi'
	slot_flags = ITEM_SLOT_SHIRT|ITEM_SLOT_ARMOR
	name = "nun robe"
	desc = "A sexy nun robe."
	body_parts_covered = CHEST|GROIN|ARMS|VITALS
	icon_state = "sex_nun_robe"
	item_state = "sex_nun_robe"
	boobed = TRUE
	r_sleeve_status = SLEEVE_NORMAL
	l_sleeve_status = SLEEVE_NORMAL
	flags_inv = HIDECROTCH|HIDEBOOB|HIDEBELLY
	allowed_race = SPECIES_BASE_BODY

/obj/item/clothing/head/sexy_nun_hat
	icon = 'modular_rmh/icons/clothing/nun_robes.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/onmob/nun_robes.dmi'
	flags_inv = HIDEEARS|HIDEHAIR
	name = "nun hat"
	desc = "A nun hat."
	icon_state = "nun_hat"
	item_state = "nun_hat"

/obj/item/clothing/shirt/undershirt/sexy_nun_robe_alt
	icon = 'modular_rmh/icons/clothing/nun_robes.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/onmob/nun_robes.dmi'
	sleeved = 'modular_rmh/icons/clothing/onmob/nun_robes_sleeves.dmi'
	slot_flags = ITEM_SLOT_SHIRT|ITEM_SLOT_ARMOR
	name = "nun robe"
	desc = "A sexy nun robe."
	body_parts_covered = CHEST|GROIN|ARMS|VITALS
	icon_state = "sex_nun_robe_alt"
	item_state = "sex_nun_robe"
	boobed = TRUE
	r_sleeve_status = SLEEVE_NORMAL
	l_sleeve_status = SLEEVE_NORMAL
	flags_inv = HIDECROTCH|HIDEBOOB|HIDEBELLY
	allowed_race = SPECIES_BASE_BODY

/obj/item/clothing/head/sexy_nun_hat_alt
	icon = 'modular_rmh/icons/clothing/nun_robes.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/onmob/nun_robes.dmi'
	flags_inv = HIDEEARS|HIDEHAIR
	name = "nun hat"
	desc = "A nun hat."
	icon_state = "nun_hat_alt"
	item_state = "nun_hat_alt"

/obj/item/clothing/shirt/undershirt/witch_cloth
	icon = 'modular_rmh/icons/clothing/nun_robes.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/onmob/nun_robes.dmi'
	sleeved = 'modular_rmh/icons/clothing/onmob/nun_robes_sleeves.dmi'
	slot_flags = ITEM_SLOT_SHIRT|ITEM_SLOT_ARMOR
	name = "witch light cloth"
	desc = "A sexy witch cloth"
	body_parts_covered = GROIN|VITALS
	icon_state = "witch_cloth"
	item_state = "witch_cloth"
	flags_inv = HIDECROTCH|HIDEBOOB
	allowed_race = SPECIES_BASE_BODY

// Recipes

/datum/repeatable_crafting_recipe/sewing/weaving/sexy_nun_robe
	name = "revealing nun robe"
	output = /obj/item/clothing/shirt/undershirt/sexy_nun_robe
	requirements = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/silk = 2)
	craftdiff = 3

/datum/repeatable_crafting_recipe/sewing/weaving/sexy_nun_robe_alt
	name = "revealing nun robe (alt)"
	output = /obj/item/clothing/shirt/undershirt/sexy_nun_robe_alt
	requirements = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/silk = 2)
	craftdiff = 3

/datum/repeatable_crafting_recipe/sewing/weaving/sexy_nun_hat
	name = "nun hat"
	output = /obj/item/clothing/head/sexy_nun_hat
	requirements = list(/obj/item/natural/silk = 1)
	craftdiff = 2
	category = "Hat"

/datum/repeatable_crafting_recipe/sewing/weaving/sexy_nun_hat_alt
	name = "nun hat (alt)"
	output = /obj/item/clothing/head/sexy_nun_hat_alt
	requirements = list(/obj/item/natural/silk = 1)
	craftdiff = 2
	category = "Hat"

/datum/repeatable_crafting_recipe/sewing/witch_cloth
	name = "witch light cloth"
	output = /obj/item/clothing/shirt/undershirt/witch_cloth
	requirements = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 2
	category = "Undershirt"
