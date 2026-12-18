/datum/keybinding/living/place_item
	hotkey_keys = list("ShiftZ")
	name = "place_item"
	full_name = "Set Item Down"
	description = "Quietly set the item in your active hand down at your feet."

/datum/keybinding/living/place_item/down(client/user, turf/target, mousepos_x, mousepos_y)
	. = ..()
	var/mob/living/placer = user.mob
	if(!isliving(placer))
		return
	if(placer.atkswinging)
		placer.stop_attack()
	placer.place_item_at_feet(placer.get_active_held_item())
	return TRUE

/// Sets a held item down where a drop would land: centred, silent, without the drop bounce.
/mob/proc/place_item_at_feet(obj/item/held)
	if(!held || (held.item_flags & ABSTRACT) || HAS_TRAIT(held, TRAIT_NODROP))
		return FALSE
	var/atom/feet = drop_location()
	if(!feet)
		return FALSE
	if(!transferItemToLoc(held, feet, silent = TRUE))
		return FALSE
	if(QDELETED(held) || held.loc != feet)
		return TRUE
	// Stops the bounce dropped() starts on the floor.
	animate(held)
	held.pixel_x = held.base_pixel_x
	held.pixel_y = held.base_pixel_y
	held.afterdrop(src)
	return TRUE
