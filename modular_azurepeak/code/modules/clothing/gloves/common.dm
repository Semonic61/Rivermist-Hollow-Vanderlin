/obj/item/clothing/gloves/cloth/donator_thistle
	name = "underdwelling artificer's gloves"
	desc = "Leather gloves, brass cuffs, and silk padding. That last part's probably not ideal <i>(considering the fact that artificers work quite a lot with incendiary materials)</i>, but the ensuing lack of callouses makes it absolutely worth it."
	icon = 'modular_azurepeak/icons/clothing/donor_clothes.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/onmob/donor_clothes.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	icon_state = "thistlegrippers"
	item_state = "thistlegrippers"
	color = null
	allowed_sex = list(FEMALE)
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/angle/freifechter
	name = "fencing gloves"
	desc = "A pair of hardened leather gloves used by fencers who aren't exactly convinced of losing a finger to a particularly strong feder cut. The inside is padded for extra durability."
	icon = 'modular_azurepeak/icons/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	icon_state = "freigloves"
	item_state = "freigloves"
	max_integrity = ARMOR_INT_SIDE_HARDLEATHER + 30
	color = null
	ported_clothing = TRUE
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/angle/freifechter/loadout
	name = "plain fencing gloves"
	icon = 'modular_azurepeak/icons/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	icon_state = "freigloves"
	item_state = "freigloves"
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/fingerless_leather
	name = "fingerless leather gloves"
	desc = "A pair of protective gloves favored by lockshimmers, laborers, and smokers for maintaining manual dexterity over regular gloves."
	icon = 'modular_azurepeak/icons/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	icon_state = "roguegloves"
	armor_type = /datum/armor/ported/leather
	resistance_flags = FIRE_PROOF
	blocksound = SOFTHIT
	max_integrity = ARMOR_INT_SIDE_CLOTH
	break_sound = 'sound/foley/cloth_rip.ogg'
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	anvilrepair = null
	sewrepair = TRUE
	salvage_result = /obj/item/natural/hide/cured
	ported_clothing = TRUE

/obj/item/clothing/gloves/rosa
	name = "ivory gloves"
	desc = "Finely crafted gloves of silk and leather."
	icon = 'modular_azurepeak/icons/clothing/special/rosewood.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	icon_state = "rosagloves1"
	salvage_result = /obj/item/natural/hide/cured
	ported_clothing = TRUE

/obj/item/clothing/gloves/rosa/eight
	name = "courtly gloves"
	icon = 'modular_azurepeak/icons/clothing/special/rosewood.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	icon_state = "rosagloves8"
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/rosa/five
	name = "sable gloves"
	icon = 'modular_azurepeak/icons/clothing/special/rosewood.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	icon_state = "rosagloves5"
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/rosa/four
	name = "obsidian gloves"
	icon = 'modular_azurepeak/icons/clothing/special/rosewood.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	icon_state = "rosagloves4"
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/rosa/six
	name = "maroon gloves"
	icon = 'modular_azurepeak/icons/clothing/special/rosewood.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	icon_state = "rosagloves6"
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/rosa/ten
	name = "stately gloves"
	icon = 'modular_azurepeak/icons/clothing/special/rosewood.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	icon_state = "rosagloves10"
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/rosa/three
	name = "silvered gloves"
	icon = 'modular_azurepeak/icons/clothing/special/rosewood.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	icon_state = "rosagloves3"
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/rosa/two
	name = "scarlet gloves"
	icon = 'modular_azurepeak/icons/clothing/special/rosewood.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/special/onmob/rosewood.dmi'
	icon_state = "rosagloves2"
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/fingerless/shadowgloves/spymaster
	name = "hand's gloves"
	desc = "Supple silk, cut at the fingertips to ensure absolute precision."
	icon = 'modular_azurepeak/icons/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	icon_state = "handgloves"
	ported_clothing = TRUE
	misc_flags = CRAFTING_TEST_EXCLUDE
	allowed_race = SPECIES_BASE_BODY
