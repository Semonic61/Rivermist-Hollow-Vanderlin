/obj/item/clothing/shirt/maid_dress
	slot_flags = ITEM_SLOT_SHIRT | ITEM_SLOT_ARMOR
	name = "maid dress"
	desc = "A simple yet elegant maid's dress."
	body_parts_covered = CHEST|GROIN|ARMS|VITALS
	icon = 'modular_rmh/icons/clothing/vladegeg/maid.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/vladegeg/onmob/maid.dmi'
	sleeved = 'modular_rmh/icons/clothing/vladegeg/onmob/helpers/maid_sleeves.dmi'
	icon_state = "maid_dress"
	item_state = "maid_dress"
	flags_inv = HIDEBOOB|HIDECROTCH|HIDEBELLY
	r_sleeve_status = SLEEVE_NORMAL
	l_sleeve_status = SLEEVE_NORMAL
	allowed_race = SPECIES_BASE_BODY

/datum/repeatable_crafting_recipe/sewing/maid_dress
	name = "maid dress"
	output = /obj/item/clothing/shirt/maid_dress
	requirements = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	category = "Dress"
