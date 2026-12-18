//----------------- INFAREDBARON/CLOAKS.DM ---------------------

/obj/item/clothing/cloak/guildguard
	name = "guild guard cloak"
	desc = "A dignified cloak trimmed in merchant heraldry. Commonly worn by guild guards to mark their allegiance and authority over trade interests."
	icon = 'modular_rmh/icons/clothing/licensed-infraredbaron/cloaks.dmi'
	mob_overlay_icon = 'modular_rmh/icons/clothing/licensed-infraredbaron/onmob/cloaks.dmi'
	icon_state = "citywatch_cape"
	item_state = "citywatch_cape"

// Recipes

/datum/repeatable_crafting_recipe/sewing/weaving/guildguard_cloak
	name = "guild guard cloak"
	output = /obj/item/clothing/cloak/guildguard
	requirements = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/silk = 1)
	craftdiff = 3
	category = "Cloak"
