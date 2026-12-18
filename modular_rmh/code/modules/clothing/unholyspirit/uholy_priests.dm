/obj/item/clothing/shirt/undershirt/warrior_nun
	slot_flags = ITEM_SLOT_SHIRT | ITEM_SLOT_ARMOR
	name = "warrior priestess top"
	desc = "A tight, thin cloth top worn by warrior nuns, offering full freedom of movement while leaving little to be hidden."
	body_parts_covered = null
	icon = 'modular_rmh/icons/clothing/unholyspirit/warrior_nun.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/unholyspirit/onmob/warrior_nun.dmi'
	icon_state = "body"
	item_state = "body"
	ignore_sleeves_code = TRUE // No sleeves, otherwise arms will be over the sprite
	nodismemsleeves = TRUE
	sleevetype = null
	sleeved = null

/obj/item/clothing/pants/loincloth/warrior_nun
	name = "warrior priestess loincloth"
	desc = "A simple strip of tightly wrapped cloth worn at the waist."
	icon = 'modular_rmh/icons/clothing/unholyspirit/warrior_nun.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/unholyspirit/onmob/warrior_nun.dmi'
	icon_state = "bottom"
	item_state = "bottom"

/obj/item/clothing/head/warrior_nun
	name = "warrior priestess hood"
	desc = "A lightweight cloth hood designed to frame the face without obscuring vision."
	icon = 'modular_rmh/icons/clothing/unholyspirit/warrior_nun.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/unholyspirit/onmob/warrior_nun.dmi'
	flags_inv = HIDEEARS|HIDEHAIR
	icon_state = "hood"
	item_state = "hood"

/obj/item/clothing/shirt/undershirt/tamer_priestess
	slot_flags = ITEM_SLOT_SHIRT | ITEM_SLOT_ARMOR
	name = "priestess top"
	desc = "A tight, thin white cloth top trimmed with fine golden linings. Light as a second skin."
	body_parts_covered = null
	icon = 'modular_rmh/icons/clothing/unholyspirit/priestess.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/unholyspirit/onmob/priestess.dmi'
	icon_state = "body"
	item_state = "body"
	ignore_sleeves_code = TRUE // No sleeves, otherwise arms will be over the sprite
	nodismemsleeves = TRUE
	sleevetype = null
	sleeved = null

/obj/item/clothing/pants/loincloth/tamer_priestess
	name = "priestess loincloth"
	desc = "A white ceremonial loincloth adorned with subtle golden lining."
	icon = 'modular_rmh/icons/clothing/unholyspirit/priestess.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/unholyspirit/onmob/priestess.dmi'
	icon_state = "bottom"
	item_state = "bottom"

/obj/item/clothing/head/tamer_priestess
	name = "priestess hood"
	desc = "A pure white hood edged with delicate golden trim, resting softly around the head."
	icon = 'modular_rmh/icons/clothing/unholyspirit/priestess.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/unholyspirit/onmob/priestess.dmi'
	flags_inv = HIDEEARS|HIDEHAIR
	icon_state = "hood"
	item_state = "hood"

// Recipes

/datum/repeatable_crafting_recipe/sewing/warrior_nun_top
	name = "warrior priestess top"
	output = /obj/item/clothing/shirt/undershirt/warrior_nun
	requirements = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 2
	category = "Undershirt"

/datum/repeatable_crafting_recipe/sewing/warrior_nun_loincloth
	name = "warrior priestess loincloth"
	output = /obj/item/clothing/pants/loincloth/warrior_nun
	requirements = list(/obj/item/natural/cloth = 1)
	craftdiff = 1
	category = "Pants"

/datum/repeatable_crafting_recipe/sewing/warrior_nun_hood
	name = "warrior priestess hood"
	output = /obj/item/clothing/head/warrior_nun
	requirements = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 2
	category = "Hat"

/datum/repeatable_crafting_recipe/sewing/weaving/priestess_top
	name = "priestess top"
	output = /obj/item/clothing/shirt/undershirt/tamer_priestess
	requirements = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/silk = 1)
	craftdiff = 3
	category = "Undershirt"

/datum/repeatable_crafting_recipe/sewing/weaving/priestess_loincloth
	name = "priestess loincloth"
	output = /obj/item/clothing/pants/loincloth/tamer_priestess
	requirements = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/silk = 1)
	craftdiff = 3
	category = "Pants"

/datum/repeatable_crafting_recipe/sewing/weaving/priestess_hood
	name = "priestess hood"
	output = /obj/item/clothing/head/tamer_priestess
	requirements = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/silk = 1)
	craftdiff = 3
	category = "Hat"
