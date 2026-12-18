// Warm clothes taken from upstream Vanderlin ahead of a merge, with their icon states in
// modular_rmh/icons/clothing/upstream_warm.dmi and onmob/upstream_warm*.dmi.
// Once upstream's own definitions and icons arrive, this file and those icons can go.

/obj/item/clothing/head/gnomecap
	name = "dwarven tallhat"
	desc = "A warm, tall hat, made for colder climates."
	icon = 'modular_rmh/icons/clothing/upstream_warm.dmi'
	icon_state = "gnomecap"
	item_state = "gnomecap"
	mob_overlay_icon = 'modular_rmh/icons/clothing/onmob/upstream_warm_32x48.dmi'
	// The art is 48 tall and stands on the icon's bottom edge, so it is not centred.
	worn_x_dimension = 32
	worn_y_dimension = 32
	max_integrity = INTEGRITY_STANDARD
	allowed_race = list(SPEC_ID_HALFLING, SPEC_ID_DWARF, SPEC_ID_DUERGAR, SPEC_ID_GNOME, SPEC_ID_GNOME_D)
	item_weight = 95 GRAMS

/obj/item/clothing/head/gnomecap/Initialize()
	. = ..()
	AddComponent(/datum/component/storage/concrete/grid/coin_pouch)

/obj/item/clothing/cloak/savage
	name = "savage cloak"
	desc = "A cloak covered in a predatory aura, it seeks to bring about the natural chaos of the wild to you, dripping in gore and bloodied fur."
	icon = 'modular_rmh/icons/clothing/upstream_warm.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/onmob/upstream_warm.dmi'
	icon_state = "savagecloak"
	alternate_worn_layer = CLOAK_BEHIND_LAYER
	slot_flags = ITEM_SLOT_BACK_R|ITEM_SLOT_CLOAK
	sleeved = 'modular_rmh/icons/clothing/onmob/upstream_warm.dmi'
	sleevetype = "shirt"
	nodismemsleeves = TRUE
	sewrepair = /datum/attribute/skill/craft/tanning/patching
	salvage_amount = 1
	salvage_result = /obj/item/natural/hide/cured
	dyeable = TRUE
	sellprice = 0

/obj/item/clothing/armor/gambeson/hunts
	name = "hunting gambeson"
	desc = "A thick, protective, rogueish looking gambeson, fashioned not for those looking to just look fancy- No, this is for a true hunter who knows exactly what they want, and how to get it, a hunter who knows what they need to protect them from stray thorns, and savage beasts."
	icon = 'modular_rmh/icons/clothing/upstream_warm.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/onmob/upstream_warm.dmi'
	sleeved = 'modular_rmh/icons/clothing/onmob/upstream_warm.dmi'
	icon_state = "handhunt"
	item_state = "handhunt"
	armor_type = /datum/armor/padded/good
	detail_tag = "_detail"
	detail_color = CLOTHING_WHITE

// Upstream's recipes, with fur or plain fibers where upstream asks for sinew, which is not an item here.

/datum/repeatable_crafting_recipe/sewing/hide/gnomecap
	name = "dwarven tallhat"
	requirements = list(
		/obj/item/natural/hide = 1,
		/obj/item/natural/fur = 2,
	)
	output = /obj/item/clothing/head/gnomecap
	craftdiff = 1

/datum/repeatable_crafting_recipe/leather/savage_cloak
	name = "savage cloak"
	requirements = list(
		/obj/item/natural/hide/cured = 2,
		/obj/item/natural/fur = 1,
	)
	output = /obj/item/clothing/cloak/savage
	craftdiff = 4

/datum/repeatable_crafting_recipe/leather/standalone/huntergamb
	name = "hunting gambeson"
	output = /obj/item/clothing/armor/gambeson/hunts
	requirements = list(
		/obj/item/natural/hide/cured = 2,
		/obj/item/natural/fibers = 1,
		/obj/item/clothing/armor/gambeson = 1,
	)
	craftdiff = 4
