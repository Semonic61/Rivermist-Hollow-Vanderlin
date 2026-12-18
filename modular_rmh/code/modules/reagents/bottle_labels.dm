#define BOTTLE_LABEL_NAME_LENGTH 64
#define BOTTLE_LABEL_DESC_LENGTH 512

/obj/item/bottle_label
	name = "blank bottle label"
	desc = "A small parchment label. Write on it in hand, then stick it onto a bottle."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "label"
	w_class = WEIGHT_CLASS_TINY
	grid_width = 32
	grid_height = 32
	var/label_name = ""
	var/label_desc = ""

/obj/item/bottle_label/attack_self(mob/user, list/modifiers)
	. = ..()
	if(!user.is_literate())
		to_chat(user, span_warning("I do not know how to write."))
		return
	ui_interact(user)

/obj/item/bottle_label/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/bottle_label/ui_interact(mob/user, datum/tgui/ui)
	if(!user.is_literate())
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BottleLabel", "Bottle label", 440, 370)
		ui.set_autoupdate(FALSE)
		ui.open()

/obj/item/bottle_label/ui_data(mob/user)
	return list(
		"name" = label_name,
		"description" = label_desc,
		"max_name" = BOTTLE_LABEL_NAME_LENGTH,
		"max_description" = BOTTLE_LABEL_DESC_LENGTH,
		"language" = get_preferred_ui_language(user),
	)

/obj/item/bottle_label/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	if(action != "save" || !user.is_holding(src) || !user.is_literate())
		return FALSE
	if(!istext(params["name"]) || !istext(params["description"]))
		return FALSE
	var/new_name = trim(params["name"])
	var/new_desc = trim(params["description"])
	if(!length(new_name) || length_char(new_name) > BOTTLE_LABEL_NAME_LENGTH || length_char(new_desc) > BOTTLE_LABEL_DESC_LENGTH)
		return FALSE
	label_name = replacetext(replacetext(new_name, "\n", " "), "\t", " ")
	label_desc = new_desc
	name = "bottle label: [html_encode(label_name)]"
	ui.close()
	return TRUE

/datum/repeatable_crafting_recipe/reading/bottle_label
	name = "blank bottle label"
	output = /obj/item/bottle_label
	craft_time = 2 SECONDS
	subtypes_allowed = FALSE

#undef BOTTLE_LABEL_NAME_LENGTH
#undef BOTTLE_LABEL_DESC_LENGTH
