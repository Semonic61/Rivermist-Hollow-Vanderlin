/// Comes between an object's own icon state and a holiday id in the name of a holiday state.
#define HOLIDAY_LOOK_INFIX "_holiday_"
/// Ends the name of a holiday state that is laid over the object instead of replacing its state.
#define HOLIDAY_LOOK_OVERLAY_SUFFIX "_over"

/// Objects that carry the holiday look element, to be redrawn when a holiday starts or stops.
GLOBAL_LIST_EMPTY(holiday_look_objects)

/**
 * Gives an object another look while a holiday runs, taken from its own icon file by name.
 *
 * Every object with HOLIDAY_LOOKS in its obj_flags gets this element. For an object whose icon state is "board",
 * during the holiday with the id "winter":
 * - a state named "board_holiday_winter" is shown in place of "board";
 * - a state named "board_holiday_winter_over" is laid over the object.
 * Either, both or neither may exist; a holiday with no such state leaves the object as it is.
 * The look follows the object's own state changes, so "board_full" uses "board_full_holiday_winter".
 *
 * Only the object's own sprite changes; the held and worn sprites of an item stay as they are.
 * An object whose code reads its icon_state back should not carry the flag, as the state changes under it.
 */
/datum/element/holiday_look
	element_flags = ELEMENT_DETACH

/datum/element/holiday_look/Attach(datum/target)
	. = ..()
	if(!isobj(target))
		return ELEMENT_INCOMPATIBLE
	RegisterSignal(target, COMSIG_ATOM_UPDATED_ICON, PROC_REF(on_updated_icon))
	RegisterSignal(target, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(on_update_overlays))
	GLOB.holiday_look_objects += target
	var/obj/dressed = target
	dressed.update_appearance(UPDATE_ICON)

/datum/element/holiday_look/Detach(datum/source)
	. = ..()
	UnregisterSignal(source, list(COMSIG_ATOM_UPDATED_ICON, COMSIG_ATOM_UPDATE_OVERLAYS))
	GLOB.holiday_look_objects -= source

/// The object's own icon state, without the holiday part this element may have put on it.
/datum/element/holiday_look/proc/get_own_state(obj/dressed)
	var/state = dressed.icon_state
	var/cut = findtext(state, HOLIDAY_LOOK_INFIX)
	return cut ? copytext(state, 1, cut) : state

/// The state of a running holiday that the object's icon file holds for own_state, or null.
/datum/element/holiday_look/proc/get_holiday_state(obj/dressed, own_state, suffix = "")
	if(!own_state)
		return null
	for(var/id in GLOB.decor_holidays)
		if(!is_decor_holiday_active(id))
			continue
		var/state = "[own_state][HOLIDAY_LOOK_INFIX][id][suffix]"
		if(icon_exists(dressed.icon, state))
			return state
	return null

/// Runs after the object has set its own icon state, and swaps in the holiday one.
/datum/element/holiday_look/proc/on_updated_icon(obj/source, updates)
	SIGNAL_HANDLER
	var/own_state = get_own_state(source)
	source.icon_state = get_holiday_state(source, own_state) || own_state

/datum/element/holiday_look/proc/on_update_overlays(obj/source, list/overlays)
	SIGNAL_HANDLER
	var/overlay_state = get_holiday_state(source, get_own_state(source), HOLIDAY_LOOK_OVERLAY_SUFFIX)
	if(overlay_state)
		overlays += mutable_appearance(source.icon, overlay_state)

#undef HOLIDAY_LOOK_INFIX
#undef HOLIDAY_LOOK_OVERLAY_SUFFIX
