/**
 * What stays on a tile when its turf changes: the snow pile, the puddle, the smell and the warmth of nearby heat sources.
 * ChangeTurf() makes a new turf with fresh vars, so these links are handed over by hand. Returns null when the tile has none.
 */
/turf/proc/save_tile_state()
	if(snow || liquids || temperature_sources)
		return list(snow, liquids, temperature_sources, temperature_modification, null)

/turf/open/save_tile_state()
	if(snow || liquids || temperature_sources || pollution)
		return list(snow, liquids, temperature_sources, temperature_modification, pollution)

/// Takes over what save_tile_state() kept from the turf this one replaced.
/turf/proc/restore_tile_state(list/state)
	if(!state)
		return FALSE
	var/obj/structure/snow/pile = state[1]
	if(!QDELETED(pile))
		// A wall, open air or water leaves the pile nothing to lie on.
		if(isclosedturf(src) || isgroundlessturf(src))
			qdel(pile)
		else
			snow = pile
	// The heat sources still list this tile and will take their share back when they go out.
	temperature_sources = state[3]
	temperature_modification = state[4]
	return TRUE

/turf/open/restore_tile_state(list/state)
	. = ..()
	if(!.)
		return
	var/obj/effect/abstract/liquid_turf/puddle = state[2]
	if(!QDELETED(puddle) && !liquids)
		liquids = puddle
	var/datum/pollution/smell = state[5]
	if(!QDELETED(smell) && !pollution)
		pollution = smell
		// The new turf starts with an empty vis_contents.
		if(smell.managed_overlay)
			vis_contents |= smell.managed_overlay
