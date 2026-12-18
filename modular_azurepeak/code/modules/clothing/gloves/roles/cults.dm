/obj/item/clothing/gloves/fingerless_leather/muffle_matthios
	name = "gilded fingerless gloves"
	desc = "Those who grasp at Fyre, are bount to be burned."
	icon = 'modular_azurepeak/icons/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	sleeved = 'modular_azurepeak/icons/clothing/onmob/gloves.dmi'
	icon_state = "roguegloves"
	sewrepair = TRUE
	armor_type = /datum/armor/ported/leather
	color = "#fce517"
	var/active_item = FALSE
	misc_flags = CRAFTING_TEST_EXCLUDE

/obj/item/clothing/gloves/fingerless_leather/muffle_matthios/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(obj_broken || active_item)
		return

/obj/item/clothing/gloves/fingerless_leather/muffle_matthios/dropped(mob/user, silent = FALSE)
	. = ..()
	if(!active_item)
		return
	active_item = FALSE
	to_chat(user, span_info("Once again, these hands are supplicant."))
