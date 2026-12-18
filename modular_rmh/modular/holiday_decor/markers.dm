/**
 * Placed on the map where a holiday decoration belongs.
 *
 * While its holiday runs the marker keeps a decoration on its turf; the rest of the year the spot is bare.
 * The decoration faces the way the marker faces, and moving the marker's pixel_x or pixel_y in the map editor
 * moves the decoration by as much. The marker looks like its decoration in the editor and is never seen in play.
 */
/obj/effect/abstract/holiday_decor
	name = "holiday decoration"
	icon = 'modular_rmh/icons/obj/structures/girliandy.dmi'
	icon_state = "g_1"
	anchored = TRUE
	invisibility = INVISIBILITY_ABSTRACT
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	/// Id of the /datum/decor_holiday this marker belongs to.
	var/holiday = DECOR_HOLIDAY_WINTER
	/// What stands here during the holiday.
	var/decor_type
	/// Stands here instead while the season is winter, if set.
	var/winter_decor_type
	/// The decoration this marker put up, for as long as it stands.
	var/obj/decoration

/obj/effect/abstract/holiday_decor/Initialize(mapload)
	. = ..()
	GLOB.holiday_decor_markers += src
	refresh()

/obj/effect/abstract/holiday_decor/Destroy()
	GLOB.holiday_decor_markers -= src
	take_down()
	return ..()

/// Puts the decoration up or takes it down to match whether the holiday runs.
/obj/effect/abstract/holiday_decor/proc/refresh()
	if(is_decor_holiday_active(holiday))
		put_up()
	else
		take_down()

/obj/effect/abstract/holiday_decor/proc/put_up()
	if(decoration || !decor_type || !isturf(loc))
		return
	var/used_type = decor_type
	if(winter_decor_type && get_current_season() == SEASON_WINTER)
		used_type = winter_decor_type
	decoration = new used_type(loc)
	decoration.setDir(dir)
	// The base offset moves too, so a decoration that settles back onto it stays where the mapper put it.
	decoration.set_base_pixel_x(decoration.base_pixel_x + pixel_x - initial(pixel_x))
	decoration.set_base_pixel_y(decoration.base_pixel_y + pixel_y - initial(pixel_y))
	RegisterSignal(decoration, COMSIG_PARENT_QDELETING, PROC_REF(on_decoration_deleted))

/obj/effect/abstract/holiday_decor/proc/take_down()
	if(!decoration)
		return
	UnregisterSignal(decoration, COMSIG_PARENT_QDELETING)
	QDEL_NULL(decoration)

/// Someone tore the decoration down or it burnt. A later refresh puts a new one up.
/obj/effect/abstract/holiday_decor/proc/on_decoration_deleted(datum/source)
	SIGNAL_HANDLER
	decoration = null

// Garlands: strings of lights along the top of a tile, for windows, doorways and walls.

/obj/effect/abstract/holiday_decor/garland
	name = "holiday garlands"
	decor_type = /obj/structure/fluff/festive_garlands/random

/obj/effect/abstract/holiday_decor/garland/put_up()
	. = ..()
	var/obj/structure/fluff/festive_garlands/garlands = decoration
	if(istype(garlands))
		garlands.leaves_materials = FALSE

/obj/effect/abstract/holiday_decor/garland/red
	icon_state = "g_red"
	decor_type = /obj/structure/fluff/festive_garlands/red

/obj/effect/abstract/holiday_decor/garland/blue
	icon_state = "g_blue"
	decor_type = /obj/structure/fluff/festive_garlands/blue

/obj/effect/abstract/holiday_decor/garland/yellow
	icon_state = "g_yellow"
	decor_type = /obj/structure/fluff/festive_garlands/yellow

/obj/effect/abstract/holiday_decor/garland/green
	icon_state = "g_green"
	decor_type = /obj/structure/fluff/festive_garlands/green

// A decorated fir, snowy while the season is winter.

/obj/effect/abstract/holiday_decor/fir
	name = "holiday fir"
	icon = 'modular_rmh/icons/obj/structures/firs.dmi'
	icon_state = "elka_ng"
	pixel_x = -16
	decor_type = /obj/structure/flora/tree/fir/festive
	winter_decor_type = /obj/structure/flora/tree/fir/festive_snowy
