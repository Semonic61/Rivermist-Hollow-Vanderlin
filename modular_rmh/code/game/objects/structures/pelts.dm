/obj/structure/foxpelt
	name = "Venardpelt"
	desc = "A hide of a slain venard."
	icon = 'modular_rmh/icons/obj/animal_rugs.dmi'
	icon_state = "fox"
	density = FALSE
	anchored = TRUE
	layer = ABOVE_OPEN_TURF_LAYER

/obj/structure/foxpelt/Initialize()
	. = ..()
	AddElement(/datum/element/floor_rug)

/obj/structure/bobcatpelt
	name = "Lynxpelt"
	desc = "A hide of a slain lynx."
	icon = 'modular_rmh/icons/obj/animal_rugs.dmi'
	icon_state = "bobcat"
	density = FALSE
	anchored = TRUE
	layer = ABOVE_OPEN_TURF_LAYER

/obj/structure/bobcatpelt/Initialize()
	. = ..()
	AddElement(/datum/element/floor_rug)

/////item carpets

