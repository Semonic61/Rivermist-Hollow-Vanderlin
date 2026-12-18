/obj/item/clothing/shirt/undershirt/cerera
	name = "tunic with corset"
	desc = "A tunic exposing much of the shoulders and neck, reinforced with a corset up to breasts. Look at those curves!"
	icon = 'modular_rmh/icons/clothing/cerclothes.dmi'
	icon_state = "cerera"
	item_state = "cerera"
	mob_overlay_icon = 'modular_rmh/icons/clothing/onmob/cerclothes.dmi'
	sleeved = 'modular_rmh/icons/clothing/onmob/helpers/cerclothes.dmi'
	allowed_sex = list(FEMALE)

/datum/repeatable_crafting_recipe/sewing/cerera_tunic
	name = "tunic with corset"
	output = /obj/item/clothing/shirt/undershirt/cerera
	requirements = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/hide/cured = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	category = "Undershirt"
