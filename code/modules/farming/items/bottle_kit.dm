GLOBAL_LIST_INIT(bottle_styles, list(
	"brew_bottle" = list("name" = "Kinda Blue", "icon_state" = "brew_bottle", "empty_state" = "brew_bottle_empty"),
	"brew_red_bottle" = list("name" = "Redish", "icon_state" = "brew_red_bottle", "empty_state" = "brew_red_bottle_empty"),
	"brew_green_bottle" = list("name" = "Green-Adjacent", "icon_state" = "brew_green_bottle", "empty_state" = "brew_green_bottle_empty"),
	"brew_white_bottle" = list("name" = "Scuffed Platinum", "icon_state" = "brew_white_bottle", "empty_state" = "brew_white_bottle_empty"),
	"brew_coal_bottle" = list("name" = "Sorta Coal", "icon_state" = "brew_coal_bottle", "empty_state" = "brew_coal_bottle_empty"),
	"brew_fancy_bottle" = list("name" = "Maybe Bronze", "icon_state" = "brew_fancy_bottle", "empty_state" = "brew_fancy_bottle_empty"),
	"brew_funky_bottle" = list("name" = "Off-Amethyst", "icon_state" = "brew_funky_bottle", "empty_state" = "brew_funky_bottle_empty"),
	"brew_sky_bottle" = list("name" = "Odd Sky Shade", "icon_state" = "brew_sky_bottle", "empty_state" = "brew_sky_bottle_empty"),
	"brew_saint_po_bottle" = list("name" = "Washed Out Brass", "icon_state" = "brew_saint_po_bottle", "empty_state" = "brew_saint_po_bottle_empty"),
	"brew_gold_bottle" = list("name" = "Faded Caramel", "icon_state" = "brew_gold_bottle", "empty_state" = "brew_gold_bottle_empty"),
	"brew_pianowoman_bottle" = list("name" = "Approximate Sea Shore", "icon_state" = "brew_pianowoman_bottle", "empty_state" = "brew_pianowoman_bottle_empty"),
	"brew_noir_bottle" = list("name" = "Faded Dust", "icon_state" = "brew_noir_bottle", "empty_state" = "brew_noir_bottle_empty"),
	"brew_bees_bottle" = list("name" = "Close Honeycomb", "icon_state" = "brew_bees_bottle", "empty_state" = "brew_bees_bottle_empty"),
	"beer_2" = list("name" = "Brown bottle", "icon_state" = "beer_2"),
	"beer" = list("name" = "Green bottle", "icon_state" = "beer"),
	"ale" = list("name" = "Stout ale bottle", "icon_state" = "ale"),
	"red_wine" = list("name" = "Dark wine bottle", "icon_state" = "red_wine"),
	"otavan_red" = list("name" = "Red wine bottle", "icon_state" = "otavan_red"),
	"white_wine" = list("name" = "Green wine bottle", "icon_state" = "white_wine"),
	"elven_red" = list("name" = "Elven ruby bottle", "icon_state" = "elven_red"),
	"valmora_blue" = list("name" = "Blue wine bottle", "icon_state" = "valmora_blue"),
	"plum_wine" = list("name" = "Round bottle", "icon_state" = "plum_wine"),
	"rice_wine" = list("name" = "Wicker bottle", "icon_state" = "rice_wine"),
))

/obj/item/bottle_kit
	name = "bottlin' kit"
	desc = "A parcel of assorted bottles and corks."
	icon = 'icons/obj/brewing.dmi'
	icon_state = "bottler_box"
	w_class = WEIGHT_CLASS_NORMAL
	grid_width = 32
	grid_height = 64
	var/glass_colour = "brew_bottle"

/obj/item/bottle_kit/examine(mob/user)
	. = ..()
	var/list/style = GLOB.bottle_styles[glass_colour]
	. += span_notice("Selected bottle: [style["name"]].")

/obj/item/bottle_kit/attack_self(mob/user, list/modifiers)
	. = ..()
	ui_interact(user)

/obj/item/bottle_kit/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/bottle_kit/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BottleKit", name, 650, 580)
		ui.set_autoupdate(FALSE)
		ui.open()

/obj/item/bottle_kit/ui_static_data(mob/user)
	var/list/styles = list()
	for(var/style_id in GLOB.bottle_styles)
		var/list/style = GLOB.bottle_styles[style_id]
		styles += list(list("id" = style_id, "name" = style["name"], "icon_state" = style["icon_state"]))
	return list(
		"styles" = styles,
		"icon" = "modular_rmh/icons/obj/alcohol.dmi",
		"language" = get_preferred_ui_language(user),
	)

/obj/item/bottle_kit/ui_data(mob/user)
	return list("selected" = glass_colour)

/obj/item/bottle_kit/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(action != "select" || !ui.user.is_holding(src))
		return FALSE
	var/style_id = params["style"]
	if(!istext(style_id) || !(style_id in GLOB.bottle_styles))
		return FALSE
	glass_colour = style_id
	return TRUE

/obj/item/bottle_kit/proc/configure_bottle(obj/item/reagent_containers/glass/bottle/brewing_bottle/bottle)
	bottle.bottle_style = glass_colour
	bottle.cork_icon_state = "[glass_colour]cork"
	bottle.update_appearance()

/obj/item/reagent_containers/glass/bottle/brewing_bottle
	name = "brewer's bottle"
	desc = "A bottle with a special cork. When sealed, it is a valuable commodity for trade."
	icon = 'modular_rmh/icons/obj/alcohol.dmi'
	icon_state = "brew_bottle"
	volume = 50
	custom_icon = TRUE
	fill_icon_thresholds = null
	fancy = TRUE
	cork_icon_state = "brew_bottlecork"
	var/bottle_style = "brew_bottle"

/obj/item/reagent_containers/glass/bottle/brewing_bottle/update_icon_state()
	. = ..()
	var/list/style = GLOB.bottle_styles[bottle_style]
	icon_state = !reagents?.total_volume && style["empty_state"] ? style["empty_state"] : style["icon_state"]

/obj/item/reagent_containers/glass/bottle/brewing_bottle/on_reagent_change(changetype)
	update_icon_state()
	return ..()

/obj/item/reagent_containers/glass/bottle/brewing_bottle/examine(mob/user)
	. = ..()
	if(sellprice)
		. += span_notice("The bottle is sealed and can be sold on the market.")

/obj/item/reagent_containers/glass/bottle/brewing_bottle/toggle_cork(mob/user)
	if(closed && sellprice && reagents?.total_volume)
		to_chat(user, span_boldwarning("You start to unseal [src], ruining its economic value."))
		if(!do_after(user, 5 SECONDS, src))
			return
		if(QDELETED(src) || QDELETED(user) || !closed || !user.is_holding(src))
			return
		sellprice = initial(sellprice)
	. = ..()
