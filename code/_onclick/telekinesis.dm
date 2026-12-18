/*
 * Telekinesis
 *
 * A telekinetic grab is an abstract item in the user's hand that stands for an object out of reach.
 * Clicking somewhere floats the object there; clicking the object, or using the grab in hand, works it in place.
 */

/// Using something from afar through a telekinetic grab. Returns TRUE if it did anything.
/// Off by default: plain attack_self() often assumes the item sits in the user's hands.
/atom/proc/attack_self_tk(mob/user)
	return FALSE

/// Whether a telekinetic grab can hold this: loose items no bigger than normal, which it can move, or closets, which it can only work.
/proc/can_tk_hold(obj/target)
	if(!istype(target) || QDELETED(target) || target.anchored || !isturf(target.loc))
		return FALSE
	if(isitem(target))
		var/obj/item/item = target
		return item.w_class <= WEIGHT_CLASS_NORMAL && !(item.item_flags & ABSTRACT)
	return istype(target, /obj/structure/closet)

/obj/item/tk_grab
	name = "ghostly hand"
	desc = "A conjured hand, holding something out of reach."
	icon = MAGE_HAND_OVERLAY_ICON
	icon_state = "arcyne_binders"
	item_flags = NOBLUDGEON | ABSTRACT | DROPDEL
	item_weight = 0
	w_class = WEIGHT_CLASS_TINY
	grid_width = 32
	grid_height = 32
	throwforce = 0
	resistance_flags = INDESTRUCTIBLE | FIRE_PROOF | ACID_PROOF | LAVA_PROOF
	/// The object held from afar.
	var/obj/focus
	/// Who holds us. Losing them, or their consciousness, ends the grab.
	var/mob/living/tk_user
	/// How far from the user the focus may be.
	var/max_range = 7
	/// Turf the focus is floating toward, if any.
	var/turf/float_target
	/// The ghostly hand drawn on the focus while it floats.
	var/mutable_appearance/carry_overlay

/obj/item/tk_grab/Initialize(mapload)
	. = ..()
	RegisterSignals(src, list(COMSIG_ITEM_INTERACTING_WITH_ATOM, COMSIG_ITEM_INTERACTING_WITH_ATOM_SECONDARY), PROC_REF(on_interacting))
	START_PROCESSING(SSfastprocess, src)

/obj/item/tk_grab/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	stop_float()
	if(focus)
		REMOVE_TRAIT(focus, TRAIT_TELEKINESIS_CONTROLLED, REF(src))
	focus = null
	tk_user = null
	carry_overlay = null
	return ..()

/obj/item/tk_grab/process()
	if(!check_if_focusable(focus))
		return
	if(float_target)
		float_step()

/// Stops grabs being worn anywhere but the hands.
/obj/item/tk_grab/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(slot & ITEM_SLOT_HANDS)
		return
	qdel(src)

/obj/item/tk_grab/examine(mob/user)
	if(focus)
		return focus.examine(user)
	return ..()

/obj/item/tk_grab/attack_self(mob/user, list/modifiers)
	use_focus(user)

/obj/item/tk_grab/attack(mob/living/M, mob/living/user, list/modifiers)
	return

/// Handles clicks within reach before the clicked atom's own item handling can take the grab.
/obj/item/tk_grab/proc/on_interacting(obj/item/source, mob/living/user, atom/interacting_with, list/modifiers)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(handle_target), interacting_with, user)
	return ITEM_INTERACT_SUCCESS

/obj/item/tk_grab/afterattack(atom/target, mob/living/user, proximity_flag, list/modifiers)
	. = ..()
	handle_target(target, user)

/// Works the focus if it was clicked, otherwise floats it toward what was clicked.
/obj/item/tk_grab/proc/handle_target(atom/target, mob/living/user)
	if(!target || user != tk_user || !check_if_focusable(focus))
		return
	user.changeNext_move(CLICK_CD_MELEE)
	if(target == focus)
		use_focus(user)
		return
	start_float(target)

/obj/item/tk_grab/proc/use_focus(mob/user)
	if(user != tk_user || !check_if_focusable(focus))
		return
	apply_focus_overlay()
	if(!focus.attack_self_tk(user))
		to_chat(user, span_warning("The ghostly hand can't work [focus] from here."))
	update_appearance()

/obj/item/tk_grab/proc/start_float(atom/target)
	var/turf/destination = get_turf(target)
	if(!destination)
		return
	if(!isitem(focus))
		to_chat(tk_user, span_warning("[focus] is too heavy for the ghostly hand to carry."))
		return
	if(get_dist(tk_user, destination) > max_range)
		tk_user.balloon_alert(tk_user, "too far!")
		return
	if(!float_target)
		if(!carry_overlay)
			carry_overlay = mutable_appearance(MAGE_HAND_OVERLAY_ICON, "arcyne_binders")
			carry_overlay.alpha = MAGE_HAND_OVERLAY_ALPHA
			carry_overlay.transform = matrix(0.8, 0, 0, 0, 0.8, 0)
		focus.add_overlay(carry_overlay)
		// Glide one tile per fast-process tick instead of jumping between tiles.
		focus.set_glide_size(DELAY_TO_GLIDE_SIZE(SSfastprocess.wait))
	float_target = destination
	apply_focus_overlay()
	tk_user.log_message("floated [focus] from [AREACOORD(focus)] towards [AREACOORD(destination)] with a ghostly hand.", LOG_GAME)

/// One step toward the float target. Anything that blocks the step ends the float where it is.
/obj/item/tk_grab/proc/float_step()
	if(focus.loc == float_target)
		stop_float()
		return
	var/turf/previous = focus.loc
	step_towards(focus, float_target)
	if(focus.loc == previous)
		stop_float()

/// Ends any float in progress and takes the carrying hand off the focus.
/obj/item/tk_grab/proc/stop_float()
	if(!float_target)
		return
	float_target = null
	if(QDELETED(focus))
		return
	focus.cut_overlay(carry_overlay)
	focus.set_glide_size(initial(focus.glide_size))

/obj/item/tk_grab/proc/focus_object(obj/target)
	if(!can_tk_hold(target) || HAS_TRAIT(target, TRAIT_TELEKINESIS_CONTROLLED))
		return FALSE
	focus = target
	ADD_TRAIT(focus, TRAIT_TELEKINESIS_CONTROLLED, REF(src))
	if(!check_if_focusable(focus))
		return FALSE
	update_appearance()
	apply_focus_overlay()
	return TRUE

/// Ends the grab if its user or focus can no longer keep it.
/obj/item/tk_grab/proc/check_if_focusable(obj/target)
	if(QDELETED(tk_user) || tk_user.stat != CONSCIOUS || !can_tk_hold(target) || get_dist(tk_user, target) > max_range)
		qdel(src)
		return FALSE
	return TRUE

/obj/item/tk_grab/proc/apply_focus_overlay()
	if(!focus)
		return
	new /obj/effect/temp_visual/telekinesis(get_turf(focus))

/obj/item/tk_grab/update_overlays()
	. = ..()
	if(!focus)
		return
	var/mutable_appearance/focus_overlay = new(focus)
	focus_overlay.layer = layer + 0.01
	focus_overlay.plane = ABOVE_HUD_PLANE
	. += focus_overlay
